#!/usr/bin/env python3
"""Unit and live-repository benchmark tests for `scripts/defect_scanner.py`."""

from __future__ import annotations

import io
import json
import re
import sys
import tempfile
import time
import unittest
from contextlib import redirect_stderr, redirect_stdout
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import defect_scanner as ds  # noqa: E402
from build_defect_ledger import TOPIC_LABELS  # noqa: E402
from tests.test_human_readability import BANNED_LEDGER_TEXT, BANNED_PUBLIC_JARGON  # noqa: E402


def _make_norm(
    quote: str,
    *,
    kind: str = "duty",
    who: str = "当事人",
    what: str = "履行法定义务",
    cond: tuple[str, ...] = (),
    exc: tuple[str, ...] = (),
    when: str = "",
    amt: str = "",
    scope: str = "",
) -> ds.CompiledNorm:
    return ds.CompiledNorm(
        kind=kind,
        who=who,
        what=what,
        cond=cond,
        exc=exc,
        when=when,
        amt=amt,
        scope=scope,
        quote=quote,
    )


def _make_article(
    article_key: str,
    paras_to_norms: dict[str, list[ds.CompiledNorm]],
    *,
    law_id: str = "cn_99_001",
    status: str = "inForce",
    paragraphs: list[tuple[str, str]] | None = None,
    child_paths: list[tuple[int, ...]] | None = None,
    open_texture: list[str] | None = None,
) -> ds.ArticleRecord:
    base_no = int(article_key.split("_")[0].split(".")[0]) if article_key != "body" else 0
    if paragraphs is None:
        pkeys = sorted(paras_to_norms.keys(), key=lambda x: int(x) if x.isdigit() else 0) or ["1"]
        paragraphs = [(pk, "inForce") for pk in pkeys]
    return ds.ArticleRecord(
        law_id=law_id,
        sec_name=f"s_{article_key}",
        article_key=article_key,
        base_no=base_no,
        suffix_raw="0",
        status=status,
        paragraphs=paragraphs,
        open_texture=open_texture or [],
        source_file=f"法律/测试法/第{base_no:03d}条.md",
        line_no=1,
        child_paths=child_paths or [],
        norms_by_para=paras_to_norms,
    )


def _make_statute(
    articles: list[ds.ArticleRecord],
    *,
    law_id: str = "cn_99_001",
    short_title: str = "测试法",
    department_zh: str = "民法商法",
    department_en: str = "CivilCommercial",
) -> ds.StatuteScanInput:
    has_norms = any(bool(a.norms_by_para) for a in articles)
    return ds.StatuteScanInput(
        law_id=law_id,
        title_zh=f"中华人民共和国{short_title}",
        short_title=short_title,
        department_zh=department_zh,
        department_en=department_en,
        module_s=f"CnLawNational.S.{department_en}.S001",
        effective_date="2025-01-01",
        mirror_path=f"法律/{short_title}",
        is_unnumbered_body=False,
        articles=articles,
        has_any_compiled_norms=has_norms,
    )


class CompiledNormParserTests(unittest.TestCase):
    def test_string_whitespace_is_independent_of_escapes(self):
        for quoted, expected in (('"甲"', "甲"), ('"甲\\n"', "甲\n")):
            with self.subTest(quoted=quoted):
                expr = f'⟨.duty, {quoted}\t, "履行", ["材料"\t,\n"记录"], [], "", "", "", [], "条文"⟩'
                rule, = ds.parse_compiled_norms_expr(expr)
                self.assertEqual(rule.who, expected)
                self.assertEqual(rule.cond, ("材料", "记录"))

    def test_truncated_string_list_raises_a_parse_error(self):
        for expr in ('["甲",', '["甲",   ', '[   '):
            with self.subTest(expr=expr), self.assertRaises(ValueError):
                ds._parse_lean_str_list(expr, 0)


class DefectScannerDetectorsTests(unittest.TestCase):
    def test_expiry_does_not_add_a_second_comparison(self) -> None:
        # Keep the actual elapsed-period condition in the same paragraph.
        text = "有效期届满三十日前提出申请，工作满六个月。"
        article = _make_article("50", {"1": [_make_norm(text)]})
        seen = ds._extract_article_comparisons(article)
        self.assertEqual([(x["op"], x["token"], x["start"]) for x in seen],
                         [(">=", "满六个月", text.index("满六个月"))])


    """Test all 6 deterministic detectors on both positive anomalies (with exact witnesses) and clean rules."""

    def test_detector1_boundary_collision_and_gaps_and_unit_conversions(self) -> None:
        # Positive A: inclusive `以上` + `以下` collision at 5,000 RMB & unit-converted 1公里 vs 1000米
        # Positive B: strict `>` vs `<` gap at 50%
        # Positive C: discrete integer vacuum `十人以下` vs `十二人以上` at 11 persons
        # Positive D: intra-statute qualification `六十五周岁以下` vs dismissal `年满六十五周岁` at 65
        st_pos = _make_statute(
            [
                _make_article(
                    "1",
                    {
                        "1": [
                            _make_norm(
                                "违法所得五千元以上的，并处两倍以上五倍以下罚款；违法所得五千元以下的，可以处一万元以下的罚款。",
                                kind="penalty",
                            )
                        ]
                    },
                ),
                _make_article(
                    "2",
                    {
                        "1": [
                            _make_norm(
                                "持股比例超过百分之五十的，适用甲类披露；持股比例低于百分之五十的，适用乙类披露。",
                                kind="duty",
                            )
                        ]
                    },
                ),
                _make_article(
                    "3",
                    {
                        "1": [
                            _make_norm(
                                "从业人员十人以下的，设兼职安全员；从业人员十二人以上的，应当设置专职安全管理机构。",
                                kind="duty",
                            )
                        ]
                    },
                ),
                _make_article(
                    "4",
                    {
                        "1": [
                            _make_norm(
                                "防护距离一公里以上的，实行二级备案；防护距离一千米以下的，实行一级审批。",
                                kind="procedure",
                            )
                        ]
                    },
                ),
                _make_article(
                    "18",
                    {"1": [_make_norm("担任公证员，应当具备下列条件：年龄二十五周岁以上六十五周岁以下。", kind="duty")]},
                ),
                _make_article(
                    "24",
                    {"1": [_make_norm("公证员年满六十五周岁的，予以免职。", kind="procedure")]},
                ),
            ]
        )
        hits = ds.detect_boundary_collision_or_gap(st_pos)
        by_art = {tuple(h["articles"]): h for h in hits}

        self.assertIn(("1",), by_art)
        self.assertEqual(by_art[("1",)]["subkind"], "inclusive_endpoint_collision")
        self.assertEqual(by_art[("1",)]["witness"]["x_star"], "5000")

        self.assertIn(("2",), by_art)
        self.assertEqual(by_art[("2",)]["subkind"], "strict_point_vacuum")
        self.assertEqual(by_art[("2",)]["witness"]["x_star"], "1/2")

        self.assertIn(("3",), by_art)
        self.assertEqual(by_art[("3",)]["subkind"], "discrete_integer_vacuum")
        self.assertEqual(by_art[("3",)]["witness"]["x_star"], "11")

        self.assertIn(("4",), by_art)
        self.assertEqual(by_art[("4",)]["witness"]["unit"], "meter")
        self.assertEqual(by_art[("4",)]["witness"]["x_star"], "1000")

        self.assertIn(("18", "24"), by_art)
        self.assertEqual(by_art[("18", "24")]["subkind"], "qualification_vs_dismissal_age_collision")
        self.assertEqual(by_art[("18", "24")]["witness"]["x_star"], "65")

        # Negative clean controls:
        # 1) Exact partition (`五千元以上` vs `不足五千元`)
        # 2) Continuous IIT Art. 6(4) stitch (`不超过四千元减除费用八百元` vs `四千元以上减除百分之二十的费用`)
        # 3) Distinct criminal custodial types (`六个月以下拘役` vs `六个月以上有期徒刑`)
        st_clean = _make_statute(
            [
                _make_article(
                    "1",
                    {"1": [_make_norm("违法所得五千元以上的，处二倍罚款；违法所得不足五千元的，处五千元以下罚款。", kind="penalty")]},
                ),
                _make_article(
                    "2",
                    {"1": [_make_norm("每次收入不超过四千元的，减除费用八百元；四千元以上的，减除百分之二十的费用。", kind="duty")]},
                ),
                _make_article(
                    "3",
                    {"1": [_make_norm("情节较轻的，处六个月以下拘役；情节较重的，处六个月以上有期徒刑。", kind="penalty")]},
                ),
            ]
        )
        self.assertEqual(ds.detect_boundary_collision_or_gap(st_clean), [])

    def test_detector2_penalty_or_tier_cliff_and_paragraph_dedup(self) -> None:
        # Positive: p1 has zero-base fallback complete inversion; p2 has threshold ceiling inversion (both must survive!)
        st_pos = _make_statute(
            [
                _make_article(
                    "10",
                    {
                        "1": [
                            _make_norm(
                                "有违法所得的，处违法所得一倍以上五倍以下的罚款；没有违法所得的，处十万元以上五十万元以下的罚款。",
                                kind="penalty",
                            )
                        ],
                        "2": [
                            _make_norm(
                                "违法经营额五万元以上的，并处违法经营额一倍以上三倍以下的罚款；违法经营额不足五万元的，并处五万元以上二十万元以下的罚款。",
                                kind="penalty",
                            )
                        ],
                    },
                )
            ]
        )
        hits = ds.detect_penalty_or_tier_cliff(st_pos)
        self.assertEqual(len(hits), 2)
        subkinds = {h["subkind"]: h for h in hits}
        self.assertIn("zero_base_fallback_cliff", subkinds)
        w_zero = subkinds["zero_base_fallback_cliff"]["witness"]
        self.assertEqual(w_zero["base_x_fen"], 100)
        self.assertTrue(w_zero["complete_interval_inversion"])

        self.assertIn("threshold_tier_cliff", subkinds)
        w_thr = subkinds["threshold_tier_cliff"]["witness"]
        self.assertEqual(w_thr["base_x_fen"], 5000000)
        self.assertTrue(w_thr["ceiling_inversion"])

        # Cross-paragraph same-parameter regression (PR #2731 review minimal counterexample):
        # Art. 10 p1 ("甲单位") and p2 ("乙单位") share identical zero-base fallback penalty parameters,
        # while p1 also carries a duplicate same-paragraph norm. Same-paragraph duplicate MUST deduplicate
        # to 1, whereas p1 and p2 MUST produce 2 distinct stable keys end-to-end through
        # `scan_statute` -> `build_finding_shard_template` with distinct verbatim quotes and locations.
        shared_tail = "有违法所得的，处违法所得一倍以上五倍以下的罚款；没有违法所得的，处十万元以上五十万元以下的罚款。"
        p1_quote = f"甲单位{shared_tail}"
        p2_quote = f"乙单位{shared_tail}"
        st_same_params = _make_statute(
            [
                _make_article(
                    "10",
                    {
                        "1": [
                            _make_norm(p1_quote, kind="penalty", who="甲单位"),
                            _make_norm(p1_quote, kind="penalty", who="甲单位"),  # same-paragraph duplicate
                        ],
                        "2": [
                            _make_norm(p2_quote, kind="penalty", who="乙单位"),
                        ],
                    },
                ),
                _make_article(
                    "11",
                    {
                        "1": [
                            _make_norm(
                                f"丙单位{shared_tail}",
                                kind="penalty",
                                who="丙单位",
                            )
                        ],
                    },
                ),
            ]
        )
        statute_report_a = ds.scan_statute(st_same_params, detectors=("penalty_or_tier_cliff",))
        statute_report_b = ds.scan_statute(st_same_params, detectors=("penalty_or_tier_cliff",))
        art10_scan_hits = [f for f in statute_report_a["scanner_findings"] if f["articles"] == ["10"]]
        self.assertEqual(len(art10_scan_hits), 2)
        self.assertEqual(
            [f["id"] for f in statute_report_a["scanner_findings"]],
            [f["id"] for f in statute_report_b["scanner_findings"]],
        )
        self.assertNotEqual(art10_scan_hits[0]["id"], art10_scan_hits[1]["id"])
        self.assertEqual(art10_scan_hits[0]["paragraphs"], ["1"])
        self.assertEqual(art10_scan_hits[1]["paragraphs"], ["2"])
        self.assertEqual(art10_scan_hits[0]["witness"]["paragraph"], 1)
        self.assertEqual(art10_scan_hits[1]["witness"]["paragraph"], 2)
        self.assertEqual(art10_scan_hits[0]["quote"], p1_quote)
        self.assertEqual(art10_scan_hits[1]["quote"], p2_quote)
        self.assertIn("第10条第1款", art10_scan_hits[0]["title_zh"])
        self.assertIn("第10条第2款", art10_scan_hits[1]["title_zh"])

        payload_same_params = {
            "schema_version": ds.SCHEMA_VERSION,
            "doctrinal_notice": "测试初筛线索",
            "statutes": [statute_report_a],
        }
        shard_tpl_a = ds.build_finding_shard_template(ROOT, payload_same_params)
        shard_tpl_b = ds.build_finding_shard_template(ROOT, payload_same_params)
        self.assertEqual(shard_tpl_a, shard_tpl_b)
        art10_shard_entries = [f for f in shard_tpl_a["findings"] if f["articles"] == [10]]
        self.assertEqual(len(art10_shard_entries), 2)
        self.assertNotEqual(art10_shard_entries[0]["id"], art10_shard_entries[1]["id"])
        self.assertIn("-art10-p1-penalty-", art10_shard_entries[0]["id"])
        self.assertIn("-art10-p2-penalty-", art10_shard_entries[1]["id"])
        self.assertEqual(art10_shard_entries[0]["paragraphs"], [1])
        self.assertEqual(art10_shard_entries[1]["paragraphs"], [2])
        self.assertEqual(art10_shard_entries[0]["quote"], p1_quote)
        self.assertEqual(art10_shard_entries[1]["quote"], p2_quote)
        self.assertEqual(
            art10_shard_entries[0]["lean_theorems"],
            ["TODO_art10_p1_penalty_or_tier_cliff_witness"],
        )
        self.assertEqual(
            art10_shard_entries[1]["lean_theorems"],
            ["TODO_art10_p2_penalty_or_tier_cliff_witness"],
        )

        # Short-hash / finding-ID collision guard:
        # 1) Same-origin duplicate in `scanner_findings` still deduplicates to 1;
        # 2) Two distinct origins sharing an identical 6-char prefix (or even full 12-char `id`!)
        #    MUST both survive with distinct schema-valid IDs and NEVER be silently dropped.
        forced_uid = "69a16959c3a6"
        f_origin_1 = {
            **art10_scan_hits[0],
            "id": forced_uid,
            "paragraphs": ["1"],
            "origin_key": "forced|collision|origin_1",
        }
        f_origin_1_dup = dict(f_origin_1)
        f_origin_2 = {
            **art10_scan_hits[1],
            "id": forced_uid,
            "paragraphs": ["1"],  # even if paragraph slug & 12-char uid both collide!
            "origin_key": "forced|collision|origin_2",
        }
        colliding_payload = {
            "schema_version": ds.SCHEMA_VERSION,
            "doctrinal_notice": "短标识冲突保全测试",
            "statutes": [
                {
                    **statute_report_a,
                    "scanner_findings": [f_origin_1, f_origin_1_dup, f_origin_2],
                }
            ],
        }
        colliding_shard = ds.build_finding_shard_template(ROOT, colliding_payload)
        self.assertEqual(len(colliding_shard["findings"]), 2)
        c_ids = [f["id"] for f in colliding_shard["findings"]]
        self.assertEqual(len(set(c_ids)), 2)
        for cid in c_ids:
            self.assertRegex(cid, r"^[a-z0-9][a-z0-9_-]{2,63}$")
        self.assertEqual([f["quote"] for f in colliding_shard["findings"]], [p1_quote, p2_quote])

        # Also verify `_allocate_unique_finding_id` expands hex prefix on 12-char SHA-1 collision
        seed_x = "scan|synthetic|seed_x"
        full_x = ds._full_digest(seed_x)
        seen_id_map: dict[str, str] = {full_x[:12]: "scan|synthetic|already_taken_other_seed"}
        expanded_id = ds._allocate_unique_finding_id(seed_x, seen_id_map)
        self.assertEqual(expanded_id, full_x[:16])
        self.assertEqual(ds._allocate_unique_finding_id(seed_x, seen_id_map), full_x[:16])

        # Legacy shard migration (`migrate_finding_shard`):
        # - Old collapsed Art. 10 key (`cn_99_001-art10-penalty-69a169`) splits 1-to-2 into p1 & p2 with `split_from_ids`;
        # - Old single-paragraph Art. 11 key migrates 1-to-1 with `legacy_ids`, preserving curated proof metadata.
        art11_hit = next(f for f in statute_report_a["scanner_findings"] if f["articles"] == ["11"])
        old_art10_collapsed_id = ds._compute_legacy_shard_fid("cn_99_001", art10_scan_hits[0])
        self.assertEqual(old_art10_collapsed_id, "cn_99_001-art10-penalty-69a169")
        old_art11_single_id = ds._compute_legacy_shard_fid("cn_99_001", art11_hit)
        legacy_shard_doc = {
            "schema": ds.SHARD_SCHEMA_VERSION,
            "findings": [
                {
                    "id": old_art10_collapsed_id,
                    "law_id": "cn_99_001",
                    "articles": [10],
                    "topic_class": "arithmetic_or_penalty_inversion",
                    "priority": "high",
                    "title_zh": "旧版合并第10条线索",
                    "summary_zh": "旧版丢款号导致第二款漏收。",
                    "counterexample_zh": "反例情景：基数 1 元倒挂。",
                    "quote": p1_quote,
                    "lean_file": "CnLaw/Semantics/CivilCommercial/Cn99001/DeepModel.lean",
                    "lean_theorems": ["CnLaw.Semantics.CivilCommercial.Cn99001.art10_old_witness"],
                },
                {
                    "id": old_art11_single_id,
                    "law_id": "cn_99_001",
                    "articles": [11],
                    "topic_class": "arithmetic_or_penalty_inversion",
                    "priority": "high",
                    "title_zh": "旧版单款第11条线索",
                    "summary_zh": "单款无歧义升级款号标识。",
                    "counterexample_zh": "反例情景：基数 1 元倒挂。",
                    "quote": f"丙单位{shared_tail}",
                    "lean_file": "CnLaw/Semantics/CivilCommercial/Cn99001/CustomProof.lean",
                    "lean_theorems": ["CnLaw.Semantics.CivilCommercial.Cn99001.art11_proved_witness"],
                },
            ],
            "proof_links": [],
        }
        migrated_shard = ds.migrate_finding_shard(ROOT, legacy_shard_doc, payload_same_params)
        mig_art10 = [f for f in migrated_shard["findings"] if f["articles"] == [10]]
        mig_art11 = [f for f in migrated_shard["findings"] if f["articles"] == [11]]
        self.assertEqual(len(mig_art10), 2)
        for mf in mig_art10:
            self.assertEqual(mf.get("split_from_ids"), [old_art10_collapsed_id])
            self.assertNotIn("legacy_ids", mf)
        self.assertEqual(len(mig_art11), 1)
        self.assertEqual(mig_art11[0].get("legacy_ids"), [old_art11_single_id])
        self.assertEqual(
            mig_art11[0]["lean_file"],
            "CnLaw/Semantics/CivilCommercial/Cn99001/CustomProof.lean",
        )
        self.assertEqual(
            mig_art11[0]["lean_theorems"],
            ["CnLaw.Semantics.CivilCommercial.Cn99001.art11_proved_witness"],
        )

        # Negative control 1 (same-parameter cross-paragraph mis-inheritance guard):
        # Art. 10 still has the same law/article/thresholds/ratios, but paragraph 1 (甲单位)
        # no longer hits (e.g. amended with a floor clamp) while only paragraph 2 (乙单位) hits.
        # Even though `len(mapped_new_ids) == 1` under legacy key `cn_99_001-art10-penalty-69a169`,
        # paragraph 2 MUST NOT inherit 甲单位's `art10_old_witness` or `legacy_ids`; the old entry
        # MUST be preserved verbatim for manual review while Art. 11 still migrates 1-to-1 cleanly.
        p1_amended_no_hit = "甲单位有违法所得的，处违法所得一倍以上五倍以下的罚款，违法所得不足十万元的，按十万元计算。"
        st_only_p2 = _make_statute(
            [
                _make_article(
                    "10",
                    {
                        "1": [_make_norm(p1_amended_no_hit, kind="penalty", who="甲单位")],
                        "2": [_make_norm(p2_quote, kind="penalty", who="乙单位")],
                    },
                ),
                _make_article(
                    "11",
                    {
                        "1": [_make_norm(f"丙单位{shared_tail}", kind="penalty", who="丙单位")],
                    },
                ),
            ]
        )
        report_only_p2 = ds.scan_statute(st_only_p2, detectors=("penalty_or_tier_cliff",))
        only_p2_art10_hits = [f for f in report_only_p2["scanner_findings"] if f["articles"] == ["10"]]
        self.assertEqual(len(only_p2_art10_hits), 1)
        self.assertEqual(only_p2_art10_hits[0]["paragraphs"], ["2"])
        self.assertEqual(
            ds._compute_legacy_shard_fid("cn_99_001", only_p2_art10_hits[0]),
            old_art10_collapsed_id,
        )
        payload_only_p2 = {
            "schema_version": ds.SCHEMA_VERSION,
            "doctrinal_notice": "仅余乙款反控测试",
            "statutes": [report_only_p2],
        }
        legacy_doc_distinct_file = json.loads(json.dumps(legacy_shard_doc, ensure_ascii=False))
        legacy_doc_distinct_file["findings"][0]["lean_file"] = (
            "CnLaw/Semantics/CivilCommercial/Cn99001/Art10OldProof.lean"
        )
        for st_inputs_opt in (None, {"cn_99_001": st_only_p2}):
            mig_only_p2 = ds.migrate_finding_shard(
                ROOT,
                legacy_doc_distinct_file,
                payload_only_p2,
                statute_inputs=st_inputs_opt,
            )
            art10_rows = [f for f in mig_only_p2["findings"] if f["articles"] == [10]]
            self.assertEqual(len(art10_rows), 2)
            new_p2_row = next(f for f in art10_rows if "-art10-p2-penalty-" in f["id"])
            kept_old_row = next(f for f in art10_rows if f["id"] == old_art10_collapsed_id)
            self.assertNotIn("legacy_ids", new_p2_row)
            self.assertNotIn("split_from_ids", new_p2_row)
            self.assertEqual(new_p2_row["quote"], p2_quote)
            self.assertEqual(
                new_p2_row["lean_theorems"],
                ["TODO_art10_p2_penalty_or_tier_cliff_witness"],
            )
            self.assertNotEqual(
                new_p2_row["lean_file"],
                "CnLaw/Semantics/CivilCommercial/Cn99001/Art10OldProof.lean",
            )
            self.assertEqual(kept_old_row["quote"], p1_quote)
            self.assertEqual(
                kept_old_row["lean_theorems"],
                ["CnLaw.Semantics.CivilCommercial.Cn99001.art10_old_witness"],
            )
            # Art. 11 single-paragraph positive control still migrates cleanly in the same pass
            art11_rows = [f for f in mig_only_p2["findings"] if f["articles"] == [11]]
            self.assertEqual(len(art11_rows), 1)
            self.assertEqual(art11_rows[0].get("legacy_ids"), [old_art11_single_id])
            self.assertEqual(
                art11_rows[0]["lean_theorems"],
                ["CnLaw.Semantics.CivilCommercial.Cn99001.art11_proved_witness"],
            )

        # Negative control 2 (ambiguous shared-tail quote on multi-paragraph article):
        # Even if `old_f["quote"]` is a substring of `p2_quote`, when it also appears in p1
        # (`有违法所得的，处违法所得一倍以上五倍以下的罚款`), it cannot uniquely locate p2.
        ambig_shared_doc = json.loads(json.dumps(legacy_doc_distinct_file, ensure_ascii=False))
        ambig_shared_doc["findings"][0]["quote"] = "有违法所得的，处违法所得一倍以上五倍以下的罚款"
        mig_ambig_shared = ds.migrate_finding_shard(
            ROOT,
            ambig_shared_doc,
            payload_only_p2,
            statute_inputs={"cn_99_001": st_only_p2},
        )
        ambig_p2 = next(f for f in mig_ambig_shared["findings"] if "-art10-p2-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", ambig_p2)
        self.assertEqual(ambig_p2["lean_theorems"], ["TODO_art10_p2_penalty_or_tier_cliff_witness"])
        self.assertTrue(any(f["id"] == old_art10_collapsed_id for f in mig_ambig_shared["findings"]))

        # Negative control 2b (amended paragraph 1 reworded so shared fragment now appears ONLY in p2):
        # Change p1 from "甲单位有违法所得的..." to "甲单位取得违法收入的..." so current text matches the
        # short legacy fragment ONLY in p2. Because the legacy fragment does not cover p2's full quote
        # and originally belonged to both paragraphs, migration MUST STILL hold for manual review
        # (both without prior_statute_inputs AND with prior_statute_inputs=st_same_params)!
        p1_reworded_no_shared = "甲单位取得违法收入的，处违法所得一倍以上五倍以下的罚款，违法所得不足十万元的，按十万元计算。"
        st_only_p2_reworded = _make_statute(
            [
                _make_article(
                    "10",
                    {
                        "1": [_make_norm(p1_reworded_no_shared, kind="penalty", who="甲单位")],
                        "2": [_make_norm(p2_quote, kind="penalty", who="乙单位")],
                    },
                ),
                _make_article(
                    "11",
                    {
                        "1": [_make_norm(f"丙单位{shared_tail}", kind="penalty", who="丙单位")],
                    },
                ),
            ]
        )
        report_reworded = ds.scan_statute(st_only_p2_reworded, detectors=("penalty_or_tier_cliff",))
        payload_reworded = {
            "schema_version": ds.SCHEMA_VERSION,
            "doctrinal_notice": "旧共同短句在新版仅剩乙款保留反控",
            "statutes": [report_reworded],
        }
        for prior_opt in (None, {"cn_99_001": st_same_params}):
            mig_reworded = ds.migrate_finding_shard(
                ROOT,
                ambig_shared_doc,
                payload_reworded,
                statute_inputs={"cn_99_001": st_only_p2_reworded},
                prior_statute_inputs=prior_opt,
            )
            reworded_p2 = next(f for f in mig_reworded["findings"] if "-art10-p2-penalty-" in f["id"])
            self.assertNotIn("legacy_ids", reworded_p2)
            self.assertEqual(reworded_p2["lean_theorems"], ["TODO_art10_p2_penalty_or_tier_cliff_witness"])
            self.assertTrue(any(f["id"] == old_art10_collapsed_id for f in mig_reworded["findings"]))

        # Positive contrast for `prior_statute_inputs`: a fragment that uniquely named "乙单位" in BOTH
        # the prior edition and current edition passes when `prior_statute_inputs` is explicitly supplied,
        # yet still holds for manual review when `prior_statute_inputs` is omitted.
        p2_partial_doc = json.loads(json.dumps(legacy_doc_distinct_file, ensure_ascii=False))
        p2_partial_doc["findings"][0]["quote"] = "乙单位有违法所得的，处违法所得一倍以上五倍以下的罚款"
        mig_p2_partial_no_prior = ds.migrate_finding_shard(
            ROOT,
            p2_partial_doc,
            payload_reworded,
            statute_inputs={"cn_99_001": st_only_p2_reworded},
        )
        p2_part_held = next(f for f in mig_p2_partial_no_prior["findings"] if "-art10-p2-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", p2_part_held)
        self.assertEqual(p2_part_held["lean_theorems"], ["TODO_art10_p2_penalty_or_tier_cliff_witness"])
        mig_p2_partial_with_prior = ds.migrate_finding_shard(
            ROOT,
            p2_partial_doc,
            payload_reworded,
            statute_inputs={"cn_99_001": st_only_p2_reworded},
            prior_statute_inputs={"cn_99_001": st_same_params},
        )
        p2_part_ok = [f for f in mig_p2_partial_with_prior["findings"] if f["articles"] == [10]]
        self.assertEqual(len(p2_part_ok), 1)
        self.assertEqual(p2_part_ok[0].get("legacy_ids"), [old_art10_collapsed_id])
        self.assertEqual(
            p2_part_ok[0]["lean_theorems"],
            ["CnLaw.Semantics.CivilCommercial.Cn99001.art10_old_witness"],
        )

        # Contrast control: when `old_f["quote"]` uniquely identifies p2 (`乙单位...`) AND full
        # statute text is available, 1-to-1 inheritance succeeds; WITHOUT full statute text on a
        # multi-paragraph article (`paragraph_count == 2`), unknown sibling text holds it for review.
        p2_owned_doc = json.loads(json.dumps(legacy_doc_distinct_file, ensure_ascii=False))
        p2_owned_doc["findings"][0]["quote"] = p2_quote
        mig_p2_verified = ds.migrate_finding_shard(
            ROOT,
            p2_owned_doc,
            payload_only_p2,
            statute_inputs={"cn_99_001": st_only_p2},
        )
        verified_p2_rows = [f for f in mig_p2_verified["findings"] if f["articles"] == [10]]
        self.assertEqual(len(verified_p2_rows), 1)
        self.assertEqual(verified_p2_rows[0].get("legacy_ids"), [old_art10_collapsed_id])
        self.assertEqual(
            verified_p2_rows[0]["lean_theorems"],
            ["CnLaw.Semantics.CivilCommercial.Cn99001.art10_old_witness"],
        )
        mig_p2_no_source = ds.migrate_finding_shard(ROOT, p2_owned_doc, payload_only_p2)
        no_src_p2 = next(f for f in mig_p2_no_source["findings"] if "-art10-p2-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", no_src_p2)
        self.assertEqual(no_src_p2["lean_theorems"], ["TODO_art10_p2_penalty_or_tier_cliff_witness"])
        self.assertTrue(any(f["id"] == old_art10_collapsed_id for f in mig_p2_no_source["findings"]))

        # Negative control 3 (empty quote, filtered scan, missing article scope metadata):
        # All must hold Art. 11 for manual review with no `legacy_ids` and no proof transfer.
        empty_quote_doc = json.loads(json.dumps(legacy_shard_doc, ensure_ascii=False))
        empty_quote_doc["findings"][1]["quote"] = ""
        mig_empty_q = ds.migrate_finding_shard(ROOT, empty_quote_doc, payload_same_params)
        art11_empty_new = next(f for f in mig_empty_q["findings"] if "-art11-p1-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", art11_empty_new)
        self.assertEqual(art11_empty_new["lean_theorems"], ["TODO_art11_p1_penalty_or_tier_cliff_witness"])
        self.assertTrue(any(f["id"] == old_art11_single_id for f in mig_empty_q["findings"]))

        filtered_report = ds.scan_statute(
            st_same_params, detectors=("penalty_or_tier_cliff",), single_article="11"
        )
        self.assertTrue(filtered_report["is_article_filtered"])
        mig_filtered = ds.migrate_finding_shard(
            ROOT,
            legacy_shard_doc,
            {"schema_version": ds.SCHEMA_VERSION, "doctrinal_notice": "过滤范围反控", "statutes": [filtered_report]},
        )
        art11_filt_new = next(f for f in mig_filtered["findings"] if "-art11-p1-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", art11_filt_new)
        self.assertEqual(art11_filt_new["lean_theorems"], ["TODO_art11_p1_penalty_or_tier_cliff_witness"])
        self.assertTrue(any(f["id"] == old_art11_single_id for f in mig_filtered["findings"]))

        no_scope_report = {**statute_report_a, "articles": []}
        mig_no_scope = ds.migrate_finding_shard(
            ROOT,
            legacy_shard_doc,
            {"schema_version": ds.SCHEMA_VERSION, "doctrinal_notice": "缺范围反控", "statutes": [no_scope_report]},
        )
        art11_noscope_new = next(f for f in mig_no_scope["findings"] if "-art11-p1-penalty-" in f["id"])
        self.assertNotIn("legacy_ids", art11_noscope_new)
        self.assertEqual(art11_noscope_new["lean_theorems"], ["TODO_art11_p1_penalty_or_tier_cliff_witness"])
        self.assertTrue(any(f["id"] == old_art11_single_id for f in mig_no_scope["findings"]))

        # Negative control 4 (refuse re-migrating already-migrated / new-format shards):
        with self.assertRaisesRegex(ValueError, "Refusing to re-migrate shard"):
            ds.migrate_finding_shard(ROOT, migrated_shard, payload_same_params)
        stripped_new_shard = {
            "schema": ds.SHARD_SCHEMA_VERSION,
            "findings": [
                {
                    k: v
                    for k, v in mig_art11[0].items()
                    if k not in {"paragraphs", "legacy_ids", "split_from_ids"}
                }
            ],
            "proof_links": [],
        }
        with self.assertRaisesRegex(ValueError, "Refusing to re-migrate shard"):
            ds.migrate_finding_shard(ROOT, stripped_new_shard, payload_same_params)

        # CLI `--migrate-shard` scope & re-migration guardrails
        with tempfile.TemporaryDirectory() as tmp_cli:
            tmp_p = Path(tmp_cli)
            migrated_path = tmp_p / "migrated.json"
            migrated_path.write_text(json.dumps(migrated_shard, ensure_ascii=False), encoding="utf-8")
            with redirect_stderr(io.StringIO()):
                with self.assertRaises(SystemExit) as cm_art:
                    ds.main(["--law", "cn_03_007", "--article", "1", "--migrate-shard", str(migrated_path)])
                self.assertEqual(cm_art.exception.code, 2)
                with self.assertRaises(SystemExit) as cm_det:
                    ds.main(
                        [
                            "--law",
                            "cn_03_007",
                            "--detector",
                            "penalty_or_tier_cliff",
                            "--migrate-shard",
                            str(migrated_path),
                        ]
                    )
                self.assertEqual(cm_det.exception.code, 2)
            err_scope = io.StringIO()
            with redirect_stderr(err_scope):
                rc_scope = ds.main(["--law", "cn_03_007", "--migrate-shard", str(migrated_path)])
            self.assertEqual(rc_scope, 2)
            self.assertIn("missing statute(s) referenced in shard", err_scope.getvalue())
            re_mig_doc = {
                "schema": ds.SHARD_SCHEMA_VERSION,
                "findings": [{**mig_art11[0], "law_id": "cn_03_007"}],
                "proof_links": [],
            }
            re_mig_path = tmp_p / "re_mig_cn_03_007.json"
            re_mig_path.write_text(json.dumps(re_mig_doc, ensure_ascii=False), encoding="utf-8")
            err_remig = io.StringIO()
            with redirect_stderr(err_remig):
                rc_remig = ds.main(["--law", "cn_03_007", "--migrate-shard", str(re_mig_path)])
            self.assertEqual(rc_remig, 2)
            self.assertIn("Refusing to re-migrate shard", err_remig.getvalue())

        # Negative clean controls: floor-clamped `不足X按X计算`, monotone tier, personal-actor fine
        st_clean = _make_statute(
            [
                _make_article(
                    "11",
                    {
                        "1": [
                            _make_norm(
                                "处违法经营额一倍以上五倍以下的罚款，违法经营额不足一万元的，按一万元计算。",
                                kind="penalty",
                            )
                        ],
                        "2": [
                            _make_norm(
                                "货值金额不足一万元的，处五千元以上一万元以下罚款；货值金额一万元以上的，处货值金额一倍以上五倍以下罚款；对直接负责的主管人员处二万元以上十万元以下罚款。",
                                kind="penalty",
                            )
                        ],
                    },
                )
            ]
        )
        self.assertEqual(ds.detect_penalty_or_tier_cliff(st_clean), [])

    def test_detector3_deontic_tension(self) -> None:
        # Positive: same subject + same governing action verb with duty vs prohibition and no exception marker;
        # machine-screened modal pairs MUST stay conservatively classified as interpretiveGap + standard priority!
        st_pos = _make_statute(
            [
                _make_article(
                    "5",
                    {
                        "1": [_make_norm("托管机构应当向社会公开托管年度审计报告。", kind="duty", who="托管机构", what="向社会公开托管年度审计报告")],
                        "2": [_make_norm("托管机构不得公开托管年度审计报告。", kind="prohibition", who="托管机构", what="公开托管年度审计报告")],
                    },
                )
            ]
        )
        hits = ds.detect_deontic_tension(st_pos)
        self.assertEqual(len(hits), 1)
        self.assertEqual(hits[0]["subkind"], "must_vs_prohibited")
        self.assertEqual(hits[0]["hypothesis_taxonomy"], "interpretiveGap")
        self.assertEqual(hits[0]["priority"], "standard")
        self.assertEqual(hits[0]["witness"]["subject"], "托管机构")

        # Negative clean controls:
        # 1) Explicit `前款`/`但...除外` exception
        # 2) Complementary `符合条件` vs `不符合条件` & internal negation (`法律明文规定...` vs `法律没有明文规定...`)
        # 3) Shared noun object with distinct verbs (`不得取得` vs `应当处分`)
        # 4) Complementary positive duty + negative harm/refusal prohibition (`应当保护...不得破坏`, `必须招收...不得拒绝招收`)
        st_clean = _make_statute(
            [
                _make_article(
                    "6",
                    {
                        "1": [_make_norm("托管机构应当公开托管报告。", kind="duty", who="托管机构", what="公开托管报告")],
                        "2": [
                            _make_norm(
                                "涉及商业秘密的，除前款规定外，托管机构不得公开托管报告。",
                                kind="prohibition",
                                who="托管机构",
                                what="公开托管报告",
                                exc=("前款规定",),
                            )
                        ],
                    },
                ),
                _make_article(
                    "7",
                    {
                        "1": [_make_norm("符合法定条件的，登记机关应当予以登记。", kind="duty", who="登记机关", what="予以登记", cond=("符合法定条件",))],
                        "2": [_make_norm("不符合法定条件的，登记机关不得予以登记。", kind="prohibition", who="登记机关", what="予以登记", cond=("不符合法定条件",))],
                    },
                ),
                _make_article(
                    "8",
                    {
                        "1": [_make_norm("控股子公司不得取得该上市公司的股份。", kind="prohibition", who="控股子公司", what="取得该上市公司的股份")],
                        "2": [_make_norm("控股子公司应当及时处分该上市公司的股份。", kind="duty", who="控股子公司", what="及时处分该上市公司的股份")],
                    },
                ),
                _make_article(
                    "9",
                    {
                        "1": [
                            _make_norm("公民和组织应当保护国防设施，不得破坏、危害国防设施。", kind="duty", who="公民和组织", what="保护国防设施"),
                            _make_norm("不得破坏、危害国防设施。", kind="prohibition", who="公民和组织", what="不得破坏、危害国防设施"),
                        ]
                    },
                ),
                _make_article(
                    "10",
                    {
                        "1": [
                            _make_norm(
                                "法律明文规定为犯罪行为的，依照法律定罪处刑",
                                kind="duty",
                                who="司法机关",
                                what="对法律明文规定为犯罪行为的，依照法律定罪处刑",
                                cond=("法律明文规定为犯罪行为",),
                            ),
                            _make_norm(
                                "法律没有明文规定为犯罪行为的，不得定罪处刑。",
                                kind="prohibition",
                                who="司法机关",
                                what="不得对法律没有明文规定为犯罪行为的定罪处刑",
                                cond=("法律没有明文规定为犯罪行为",),
                            ),
                        ]
                    },
                ),
            ]
        )
        self.assertEqual(ds.detect_deontic_tension(st_clean), [])

        # Quote guard: _pick_verbatim_quote NEVER silently returns an unrelated first sentence when needle is absent
        art_unmatched = _make_article(
            "63",
            {"1": [_make_norm("股东会会议由董事会召集，董事长主持。", kind="procedure")]},
        )
        self.assertEqual(ds._pick_verbatim_quote(art_unmatched, "不存在的检索词"), "")

    def test_detector4_voting_denominator_ambiguity(self) -> None:
        # Positive A: resolution passing clause genuinely leaves denominator (`全体` vs `出席/到会`) unspecified
        # Positive B: single resolution passing clause mixes contradictory `出席` and `全体` denominators on the same metric
        st_pos = _make_statute(
            [
                _make_article(
                    "120",
                    {"1": [_make_norm("与审议事项有关联关系的委员，不得参与表决。", kind="prohibition", who="委员", what="不得参与表决")]},
                ),
                _make_article(
                    "121",
                    {
                        "1": [
                            _make_norm(
                                "审计委员会作出决议，应当经审计委员会成员的过半数通过。",
                                kind="procedure",
                                who="审计委员会",
                                what="作出决议应当经审计委员会成员的过半数通过",
                            )
                        ]
                    },
                ),
                _make_article(
                    "122",
                    {
                        "1": [
                            _make_norm(
                                "评审委员会作出决议，应当经出席会议的全体委员三分之二以上通过。",
                                kind="procedure",
                                who="评审委员会",
                                what="作出决议应当经出席会议的全体委员三分之二以上通过",
                            )
                        ]
                    },
                ),
            ]
        )
        hits = ds.detect_voting_denominator_ambiguity(st_pos)
        by_art = {tuple(h["articles"]): h for h in hits}
        self.assertIn(("121",), by_art)
        self.assertEqual(by_art[("121",)]["subkind"], "unspecified_voting_denominator")
        self.assertIn("120", by_art[("121",)]["related_articles"])
        w = by_art[("121",)]["witness"]
        self.assertTrue(w["passes_under_sub_pool"])
        self.assertFalse(w["passes_under_total_pool"])
        self.assertGreater(Fraction(w["yes_votes"], w["sub_pool"]), Fraction(1, 2))
        self.assertLessEqual(Fraction(w["yes_votes"], w["total_pool"]), Fraction(1, 2))

        self.assertIn(("122",), by_art)
        self.assertEqual(by_art[("122",)]["subkind"], "contradictory_voting_denominator")

        # Negative clean controls:
        # 1) Dual-threshold Bankruptcy Law Art. 64 formula explicitly specifying both denominators
        # 2) Separate quorum (`过半数出席方可举行`) + explicit passing denominator (`全体董事的过半数通过`)
        # 3) Explicit denominator + separate signature sentence mentioning `出席会议的监事...签名`
        # 4) Interim presiding-director selection (`由过半数的董事共同推举一名董事主持`) + non-voting procedural rule
        st_clean = _make_statute(
            [
                _make_article(
                    "59",
                    {"1": [_make_norm("债权尚未确定的债权人，不得行使表决权。", kind="prohibition", who="债权人", what="不得行使表决权")]},
                ),
                _make_article(
                    "64",
                    {
                        "1": [
                            _make_norm(
                                "债权人会议的决议，由出席会议的有表决权的债权人过半数通过，并且其所代表的债权额占无财产担保债权总额的二分之一以上。",
                                kind="procedure",
                            )
                        ]
                    },
                ),
                _make_article(
                    "73",
                    {"1": [_make_norm("董事会会议应当有过半数的董事出席方可举行。董事会作出决议，应当经全体董事的过半数通过。", kind="procedure")]},
                ),
                _make_article(
                    "81",
                    {
                        "1": [_make_norm("监事会决议应当经全体监事的过半数通过。", kind="procedure")],
                        "2": [_make_norm("监事会应当对所议事项的决定作成会议记录，出席会议的监事应当在会议记录上签名。", kind="duty")],
                    },
                ),
                _make_article(
                    "63",
                    {"1": [_make_norm("副董事长不能履行职务或者不履行职务的，由过半数的董事共同推举一名董事主持。", kind="procedure")]},
                ),
                _make_article("1", {"1": [_make_norm("评审小组由五名专家组成，独立发表书面评审意见。", kind="procedure")]}),
            ]
        )
        self.assertEqual(ds.detect_voting_denominator_ambiguity(st_clean), [])

    def test_detector5_deadline_or_hierarchy_window(self) -> None:
        st_pos = _make_statute(
            [
                _make_article(
                    "1",
                    {"1": [_make_norm("当事人对处罚决定不服的，可以在接到处罚通知之日起十五日内申请行政复议。", kind="right")]},
                ),
                _make_article(
                    "2",
                    {"1": [_make_norm("当事人对行政处罚决定不服的，可以在收到决定书之日起十五日内直接向人民法院起诉。", kind="right")]},
                ),
                _make_article(
                    "3",
                    {"1": [_make_norm("授权决定的期限不得超过五年，被授权机关应当在授权期限届满前六个月以前向授权机关报告实施情况。", kind="duty")]},
                ),
                _make_article(
                    "4",
                    {"1": [_make_norm("审查办结期限不得超过二十日。受理机关应当自收到材料之日起十五日内完成初审，并自初审完成后十日内作出书面决定。", kind="procedure")]},
                ),
            ],
            short_title="专项管理法",
            department_zh="行政法",
            department_en="Administrative",
        )
        hits = ds.detect_deadline_or_hierarchy_window(st_pos)
        subkinds = {h["subkind"]: h for h in hits}
        self.assertIn("special_admin_reconsideration_lt_60d", subkinds)
        self.assertEqual(subkinds["special_admin_reconsideration_lt_60d"]["witness"]["conflict_window_days"], 45)
        self.assertIn("special_admin_litigation_lt_6m", subkinds)
        self.assertIn("advance_lead_exceeds_short_outer_duration", subkinds)
        self.assertEqual(
            subkinds["advance_lead_exceeds_short_outer_duration"]["witness"]["unsat_outer_durations"],
            [1, 2, 3, 4, 5],
        )
        self.assertIn("sub_deadlines_sum_exceeds_outer_cap", subkinds)
        self.assertEqual(subkinds["sub_deadlines_sum_exceeds_outer_cap"]["witness"]["overflow_days"], 5)

        # Clean controls: 60-day reconsideration, post-reconsideration 15-day suit, court-ruling reconsideration
        st_clean = _make_statute(
            [
                _make_article(
                    "1",
                    {
                        "1": [
                            _make_norm(
                                "当事人对行政处罚决定不服的，可以自收到决定书之日起六十日内申请行政复议；对复议决定不服的，可以自收到复议决定书之日起十五日内向人民法院提起诉讼。",
                                kind="right",
                            )
                        ],
                        "2": [_make_norm("当事人对人民法院保全裁定不服的，可以自收到裁定书之日起五日内向作出裁定的人民法院申请复议一次。", kind="right")],
                    },
                )
            ]
        )
        self.assertEqual(ds.detect_deadline_or_hierarchy_window(st_clean), [])

    def test_detector6_dangling_internal_referral(self) -> None:
        # Article 2 is deleted (`（删去）` / empty norms in N while statute has norms)
        st_pos = _make_statute(
            [
                _make_article(
                    "1",
                    {"1": [_make_norm("违反前款规定的，依照本法第九十九条处罚。", kind="penalty")]},
                ),
                _make_article("2", {}, paragraphs=[("1", "inForce")]),  # Deleted placeholder in S (0 norms in N)
                _make_article(
                    "3",
                    {
                        "1": [_make_norm("适用前条规定的，从其规定。", kind="other")],
                        "2": [_make_norm("违反前三款或者依照第二条规定处理的，予以纠正。", kind="duty")],
                    },
                ),
            ]
        )
        self.assertIn("2", st_pos.deleted_keys)
        hits = ds.detect_dangling_internal_referral(st_pos)
        subkinds = {h["subkind"] for h in hits}
        self.assertIn("prev_para_in_paragraph_1", subkinds)
        self.assertIn("ref_to_nonexistent_article", subkinds)
        self.assertIn("dangling_previous_article", subkinds)
        self.assertIn("prev_n_paras_insufficient", subkinds)
        self.assertIn("ref_to_deleted_article", subkinds)

        # Negative clean control: external citation `《中华人民共和国民法典》第一千条` + valid `前款` in p2 + valid `前三款` in p4
        st_clean = _make_statute(
            [
                _make_article(
                    "1",
                    {
                        "1": [_make_norm("当事人享有民事权利，依照《中华人民共和国民法典》第一千条执行。", kind="right")],
                        "2": [_make_norm("前款规定的权利受法律保护。", kind="effect")],
                        "3": [_make_norm("有关部门应当依法履行职责。", kind="duty")],
                        "4": [_make_norm("前三款规定自公布之日起施行。", kind="effect")],
                    },
                )
            ]
        )
        self.assertEqual(ds.detect_dangling_internal_referral(st_clean), [])

    def test_legacy_truncation_guard_detection(self) -> None:
        long_quote = "甲" * 220
        six_conds = ("条件一", "条件二", "条件三", "条件四", "条件五", "条件六")
        eight_child_paths = [(1, i) for i in range(1, 9)]
        art = _make_article(
            "99",
            {"1": [_make_norm(long_quote, cond=six_conds)]},
            child_paths=eight_child_paths,
        )
        warns = ds.detect_article_truncation_warnings(art)
        kinds = {w["kind"] for w in warns}
        self.assertIn("legacy_char_cap_220", kinds)
        self.assertIn("legacy_list_len_cap_6", kinds)

    def test_legacy_character_caps_are_exact(self) -> None:
        # Old slices cannot produce over-limit values. Equality only flags a review.
        caps = {"who": 160, "what": 300, "when": 120, "amt": 180, "scope": 120, "quote": 220}
        for delta in (-1, 0, 1):
            with self.subTest(delta=delta):
                fields = {name: "甲" * (cap + delta) for name, cap in caps.items()}
                item = ("乙" * (180 + delta),)
                norm = _make_norm(**fields, cond=item, exc=item)
                art = _make_article("99", {"1": [norm]})
                warnings = ds.detect_article_truncation_warnings(art)
                expected = {**caps, "cond": 180, "exc": 180} if delta == 0 else {}
                self.assertCountEqual(
                    [(w["field"], w["length"]) for w in warnings], expected.items()
                )

    def test_longer_value_does_not_mask_an_exact_hit_in_the_same_paragraph(self) -> None:
        longer = _make_norm("超出旧长度", amt="甲" * 181, cond=("乙" * 181,))
        match = _make_norm("恰好等长", amt="丙" * 180, cond=("丁" * 180,))
        for group in ([longer, match], [match, longer]):
            with self.subTest(longer_first=group[0] is longer):
                art = _make_article("99", {"1": group})
                warnings = ds.detect_article_truncation_warnings(art)
                self.assertCountEqual(
                    [(w["field"], w["length"], w["tail_preview"]) for w in warnings],
                    [("amt", 180, "丙" * 24), ("cond", 180, "丁" * 24)],
                )

    def test_legacy_caps_match_the_mirror_audit(self) -> None:
        import national_norm_limits as limits

        item_cap = ds.LEGACY_LIST_ITEM_CHAR_CAP
        self.assertEqual({**ds.LEGACY_NORM_FIELD_CAPS, "cond": item_cap, "exc": item_cap}, limits.LIMITS)
        self.assertEqual(ds.LEGACY_LIST_LEN_CAP, limits.LIST_LIMIT)

    def test_legacy_caps_keep_distinct_amount_and_quote_signals(self) -> None:
        # Criminal Law art. 140 (1), #2638. Preserve the two observed cut points
        # without requiring the generated catalog to remain truncated.
        def ending(length: int, tail: str) -> str:
            return "甲" * (length - len(tail)) + tail

        norm = _make_norm(
            ending(220, "或者无期"), kind="penalty", amt=ending(180, "二倍以下罚"),
            what="罚金或者没收财产",
        )
        art = _make_article("140", {"1": [norm]}, law_id="cn_08_001")
        warnings = ds.detect_article_truncation_warnings(art)
        self.assertCountEqual(
            [(w["field"], w["kind"]) for w in warnings],
            [("amt", "legacy_char_cap_180"), ("quote", "legacy_char_cap_220")],
        )

    def test_sharded_national_corpus_source_json_verified_and_tamper_rejected(self) -> None:
        import hashlib
        from corpus_checksums import article_directory_digest

        with tempfile.TemporaryDirectory() as tmp:
            troot = Path(tmp)
            art_dir = troot / "corpus" / "national" / "cn_99_001" / "articles"
            art_dir.mkdir(parents=True)
            art1_bytes = "第一条 违法所得五千元以上的，处二倍罚款；违法所得五千元以下的，处一万元以下罚款。\n".encode("utf-8")
            (art_dir / "第001条.md").write_bytes(art1_bytes)
            art1_sha = hashlib.sha256(art1_bytes).hexdigest()
            files_sha = {"第001条.md": art1_sha}
            src_manifest = troot / "corpus" / "national" / "cn_99_001" / "source.json"
            src_manifest.write_text(
                json.dumps(
                    {
                        "sources": [
                            {
                                "id": "cn_99_001",
                                "format": "per_article_dir",
                                "local_file": "corpus/national/cn_99_001/articles",
                                "files_sha256": files_sha,
                                "sha256": article_directory_digest(files_sha),
                            }
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            rec = _make_article("1", {})
            ds._attach_local_corpus(troot, {"law_id": "cn_99_001"}, {"1": rec}, {})
            self.assertIn("违法所得五千元以上", rec.corpus_text)

            # Tamper with file bytes -> fail-closed ValueError!
            (art_dir / "第001条.md").write_bytes("第一条 篡改文本。\n".encode("utf-8"))
            rec2 = _make_article("1", {})
            with self.assertRaises(ValueError):
                ds._attach_local_corpus(troot, {"law_id": "cn_99_001"}, {"1": rec2}, {})


class DefectScannerLiveRepoAndCLITests(unittest.TestCase):
    """Live-repository smoke, obligation/template schema, hygiene, and performance tests."""

    def test_live_benchmark_statutes_and_deleted_article_detection(self) -> None:
        # 1) Bankruptcy Law (`cn_03_020`): fast CPU (<2s); explicit dual-threshold Art. 64/84/97 MUST NOT false-positive!
        t0, cpu0 = time.perf_counter(), time.process_time()
        res_bk = ds.scan_repository(ROOT, law_id="cn_03_020")
        self.assertLess(time.process_time() - cpu0, 2.0)
        self.assertLess(time.perf_counter() - t0, 15.0)
        st_bk = res_bk["statutes"][0]
        self.assertEqual(st_bk["articles_scanned"], 136)
        bk_voting_arts = {
            a for fn in st_bk["scanner_findings"] if fn["detector"] == "voting_denominator_ambiguity" for a in fn["articles"]
        }
        self.assertTrue(bk_voting_arts.isdisjoint({"64", "84", "97"}))

        # 2) Company Law (`cn_03_007`): fast CPU (<2s) + Art. 252 penalty cliff + Art. 265 50% boundary gap +
        #    Art. 121 genuinely unspecified audit-committee voting denominator (contrasting with Art. 137 `全体成员`),
        #    while ALL explicit-denominator articles (15, 63, 66, 73, 81, 104, 116, 124, 135, 146) MUST NOT trigger!
        t0, cpu0 = time.perf_counter(), time.process_time()
        res_co = ds.scan_repository(ROOT, law_id="cn_03_007")
        self.assertLess(time.process_time() - cpu0, 2.0)
        self.assertLess(time.perf_counter() - t0, 15.0)
        st_co = res_co["statutes"][0]
        self.assertEqual(st_co["articles_scanned"], 266)
        co_by_det = {(fn["detector"], tuple(fn["articles"])) for fn in st_co["scanner_findings"]}
        self.assertIn(("penalty_or_tier_cliff", ("252",)), co_by_det)
        self.assertIn(("boundary_collision_or_gap", ("265",)), co_by_det)
        self.assertIn(("voting_denominator_ambiguity", ("121",)), co_by_det)
        for clean_co_art in ("15", "63", "66", "73", "81", "104", "116", "124", "135", "146"):
            self.assertNotIn(("voting_denominator_ambiguity", (clean_co_art,)), co_by_det)
        self.assertNotIn(("deontic_tension", ("63",)), co_by_det)

        # 3) Administrative Penalty Law (`cn_04_026`): fast CPU (<2s) + aggregates existing leads
        t0, cpu0 = time.perf_counter(), time.process_time()
        res_ap = ds.scan_repository(ROOT, law_id="cn_04_026")
        self.assertLess(time.process_time() - cpu0, 2.0)
        self.assertLess(time.perf_counter() - t0, 15.0)
        st_ap = res_ap["statutes"][0]
        self.assertEqual(st_ap["articles_scanned"], 86)
        self.assertGreater(st_ap["existing_leads_summary"]["total"], 0)

        # 4) Criminal Law (`cn_08_001`): detects deleted Art. 199 (`（删去）`) from S vs N
        res_cr = ds.scan_repository(ROOT, law_id="cn_08_001", art_start=198, art_end=200)
        self.assertIn("199", res_cr["statutes"][0]["deleted_articles"])

    def test_live_negative_controls_for_voting_and_deontic_detectors(self) -> None:
        # Academic Degrees Law (`cn_04_079`) Art. 10 explicitly states `全体组成人员的三分之二以上出席` and `全体组成人员的过半数通过`
        res_deg = ds.scan_repository(ROOT, law_id="cn_04_079", single_article="10")
        deg_voting = [f for f in res_deg["statutes"][0]["scanner_findings"] if f["detector"] == "voting_denominator_ambiguity"]
        self.assertEqual(deg_voting, [])

        # Live negative controls for complementary duties / mutually exclusive conditions in `detect_deontic_tension`:
        # - National Defense Law (`cn_02_031`) Art. 55 (`应当保护国防设施，不得破坏、危害国防设施`)
        # - Criminal Law (`cn_08_001`) Art. 3 (`法律明文规定...定罪处刑；法律没有明文规定...不得定罪处刑`)
        # - Commercial Bank Law (`cn_03_008`) Art. 33 & Art. 52 (`应当保证...支付，不得拖延、拒绝支付` / `应当遵守...违反...`)
        # - Higher Education Law (`cn_04_035`) Art. 9 (`必须招收...残疾学生入学，不得因其残疾而拒绝招收`)
        # - Company Law (`cn_03_007`) Art. 63
        self.assertEqual(res_deg["statutes"][0]["articles_scanned"], 1)
        for law_id, art_no in (
            ("cn_02_031", "55"),
            ("cn_08_001", "3"),
            ("cn_03_008", "33"),
            ("cn_03_008", "52"),
            ("cn_04_035", "9"),
            ("cn_03_007", "63"),
        ):
            with self.subTest(law_id=law_id, article=art_no):
                res = ds.scan_repository(ROOT, law_id=law_id, single_article=art_no)
                self.assertEqual(
                    res["statutes"][0]["articles_scanned"],
                    1,
                    f"negative control {law_id} Art. {art_no} must scan the actual target article",
                )
                deontic_hits = [
                    f for f in res["statutes"][0]["scanner_findings"] if f["detector"] == "deontic_tension"
                ]
                self.assertEqual(deontic_hits, [])

    def test_cli_emit_obligations_and_finding_template_hygiene(self) -> None:
        # 1a) `--emit-obligations` on Company Law Art. 121 (unspecified voting denominator -> Interpretation.Reading track)
        out_buf = io.StringIO()
        rc = 0
        with redirect_stdout(out_buf):
            rc = ds.main(["--law", "cn_03_007", "--article", "121", "--emit-obligations"])
        self.assertEqual(rc, 0)
        md = out_buf.getvalue()
        self.assertIn("非实锤法律缺陷结论", md)
        self.assertIn("semantic_mutation_check.py", md)
        self.assertIn("Interpretation.lean", md)
        self.assertIn("DisagreeOn", md)
        for label, rx in BANNED_PUBLIC_JARGON:
            self.assertIsNone(rx.search(md), f"--emit-obligations leaked banned jargon {label}")

        # 1b) `--emit-obligations` on Bankruptcy Law Art. 64 (explicit dual-threshold -> clean positive formalization track)
        bk_buf = io.StringIO()
        with redirect_stdout(bk_buf):
            self.assertEqual(ds.main(["--law", "cn_03_020", "--article", "64", "--emit-obligations"]), 0)
        self.assertIn("常规正面深度建模条文", bk_buf.getvalue())

        # 2) `--emit-finding-template` on Company Law Art. 252
        tpl_buf = io.StringIO()
        with redirect_stdout(tpl_buf):
            rc = ds.main(["--law", "cn_03_007", "--article", "252", "--emit-finding-template"])
        self.assertEqual(rc, 0)
        shard = json.loads(tpl_buf.getvalue())
        self.assertEqual(shard["schema"], "cnlaw.defect_findings_shard.v1")
        self.assertTrue(shard["findings"])
        f0 = shard["findings"][0]
        self.assertRegex(f0["id"], r"^[a-z0-9][a-z0-9_-]{2,63}$")
        self.assertEqual(f0["law_id"], "cn_03_007")
        self.assertEqual(f0["articles"], [252])
        self.assertIn(f0["topic_class"], TOPIC_LABELS)
        self.assertNotIn("review_bucket", f0)
        self.assertIn("五万元以上二十万元以下", f0["quote"])
        for field_name in ("title_zh", "summary_zh", "counterexample_zh"):
            for label, rx in BANNED_LEDGER_TEXT:
                self.assertIsNone(rx.search(f0[field_name]), f"Template {field_name} leaked {label}")

        # Verify emitted quote is a 100% verbatim substring of CnLawNational/N or corpus/
        st_map = ds._statutes(ROOT)
        co_inp = ds.load_statute_scan_input(ROOT, st_map["cn_03_007"], ds._build_corpus_lookup(ROOT))
        art252_quotes = co_inp.by_key["252"].verbatim_quotes()
        self.assertTrue(any(f0["quote"] in q for q in art252_quotes))

    def test_fast_parser_cache_and_comparison_guards_preserve_exact_semantics(self) -> None:
        # 1) Fast-path Lean string/list parser matches escaped Lean literals & empty lists
        expr = (
            '⟨.duty, "用人单位（\\"甲方\\"）", "支付\\n经济补偿", ["工作满一年", "非\\"过失\\"解除"], '
            '[], "解除时", "一倍", "本法\\t第四十七条", [1, 2], "原文\\x21引用"⟩'
        )
        parsed = ds.parse_compiled_norms_expr(expr)
        self.assertEqual(len(parsed), 1)
        n0 = parsed[0]
        self.assertEqual(n0.who, '用人单位（"甲方"）')
        self.assertEqual(n0.what, "支付\n经济补偿")
        self.assertEqual(n0.cond, ("工作满一年", '非"过失"解除'))
        self.assertEqual(n0.exc, ())
        self.assertEqual(n0.scope, "本法\t第四十七条")
        self.assertEqual(n0.quote, "原文!引用")

        # 2) Frozen ArticleRecord cache returns exact parity with dynamic evaluation
        art = ds.ArticleRecord(
            law_id="cn_03_007",
            sec_name="s_1",
            article_key="1",
            base_no=1,
            suffix_raw="",
            status="inForce",
            paragraphs=[("1", "inForce"), ("2", "inForce")],
            open_texture=[],
            source_file="test.md",
            line_no=1,
            norms_by_para={"1": [n0], "99": [n0]},
            corpus_paras={"2": "第二款正文。"},
        )
        dyn_deleted = art.is_deleted_or_inactive
        dyn_norms = art.all_norms()
        dyn_p1 = art.paragraph_text("1")
        dyn_p2 = art.paragraph_text("2")
        dyn_full = art.full_text()
        art.freeze_scan_cache()
        self.assertEqual(art.is_deleted_or_inactive, dyn_deleted)
        self.assertEqual(art.all_norms(), dyn_norms)
        self.assertEqual(art.paragraph_text("1"), dyn_p1)
        self.assertEqual(art.paragraph_text("2"), dyn_p2)
        self.assertEqual(art.full_text(), dyn_full)

        # 3) Precompiled comparison guard tokens never drop matches across all comparison operators
        samples = [
            "违法所得五万元以上的，处十万元以下罚款；超过二十万元的，吊销许可证。",
            "违法所得不足五万元的，或者不满三十日、未满十八周岁、低于百分之二十的，从轻处罚。",
            "代表不低于十分之三表决权且不超过五十人、年满六十周岁、达到一百万元的，适用本款。",
        ]
        for sample in samples:
            self.assertIsNotNone(ds._COMP_FAST_GUARD_RE.search(sample))
            for pat_re, _op, guard_tokens in ds._COMPILED_COMP_PATTERNS:
                raw_matches = [m.span() for m in pat_re.finditer(sample)]
                if raw_matches:
                    self.assertTrue(
                        any(tok in sample for tok in guard_tokens),
                        f"Guard tokens {guard_tokens} missed matches in {sample!r}",
                    )

    def test_full_300_statute_scan_under_10_seconds(self) -> None:
        t0 = time.perf_counter()
        cpu_t0 = time.process_time()
        payload = ds.scan_repository(ROOT, scan_all=True)
        cpu_elapsed = time.process_time() - cpu_t0
        elapsed = time.perf_counter() - t0
        self.assertLess(cpu_elapsed, 8.0, f"Full 300-law scan CPU time {cpu_elapsed:.2f}s (must be <8s)")
        self.assertLess(elapsed, 45.0, f"Full 300-law scan wall time {elapsed:.2f}s (must be <45s under parallel CI load)")
        s = payload["summary"]
        self.assertEqual(s["statutes_scanned"], 300)
        self.assertEqual(s["compiled_norms_scanned"], 48546)
        self.assertGreater(s["scanner_findings_total"], 50)
        self.assertGreater(s["truncation_warnings_total"], 100)
        for st in payload["statutes"]:
            for fn in st["scanner_findings"]:
                self.assertTrue(fn["quote"], f"Empty quote in {st['law_id']} {fn['id']}")
                if fn["detector"] == "deontic_tension":
                    self.assertEqual(fn["hypothesis_taxonomy"], "interpretiveGap")
                    self.assertEqual(fn["priority"], "standard")


if __name__ == "__main__":
    unittest.main()
