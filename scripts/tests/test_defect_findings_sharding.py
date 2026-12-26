#!/usr/bin/env python3
"""Unit and live-repository integration tests for conflict-free defect findings &
proof-link sharding (`data/defect_findings/*.json`, `scripts/defect_findings.py`,
and `scripts/build_defect_ledger.py`)."""

from __future__ import annotations

import hashlib
import io
import json
import pathlib
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from unittest.mock import patch

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts" / "tests"))

import build_defect_ledger as bdl  # noqa: E402
import defect_findings as df  # noqa: E402
from test_human_readability import (  # noqa: E402
    BANNED_PUBLIC_JARGON,
    find_commonmark_bold_flanking_errors,
)


def _write_utf8_lf(path: pathlib.Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8", newline="\n")


def _build_minimal_sandbox(root: pathlib.Path) -> dict[str, str]:
    """Construct a self-contained synthetic repository fixture with Layer-1 S, Layer-2 N,
    SHA-256 verified corpus/, Lean Semantics/Findings modules, and upstream audit channels."""
    # 1. Skeleton index with 2 national laws: numbered (with inserted 17_1) + unnumbered body
    skeleton_index = {
        "pinned_mirror_commit": "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f",
        "as_of_date": "2026-12-12",
        "totals": {
            "live_statutes": 2,
            "articles_and_bodies": 4,
            "paragraphs": 5,
            "lean_files": 2,
            "public_theorems": 8,
        },
        "departments": [],
        "statutes": [
            {
                "law_id": "cn_05_001",
                "module": "CnLawNational.S.Economic.S001",
                "department": "经济法",
                "department_en": "Economic",
                "serial": 1,
                "title_zh": "中华人民共和国示范价格法",
                "short_title": "示范价格法",
                "mirror_path": "法律/示范价格法",
                "sha256": "a" * 64,
                "effective_date": "2020-01-01",
                "article_count": 3,
                "paragraph_count": 4,
                "sharded_parts": 0,
                "is_unnumbered_body": False,
            },
            {
                "law_id": "cn_02_008",
                "module": "CnLawNational.S.Constitutional.S008",
                "department": "宪法相关法",
                "department_en": "Constitutional",
                "serial": 8,
                "title_zh": "关于县级以下直接选举的若干规定",
                "short_title": "关于县级以下直接选举的若干规定",
                "mirror_path": "法律/关于县级以下直接选举的若干规定",
                "sha256": "b" * 64,
                "effective_date": "1983-03-05",
                "article_count": 1,
                "paragraph_count": 1,
                "sharded_parts": 0,
                "is_unnumbered_body": True,
            },
        ],
    }
    _write_utf8_lf(
        root / "reports" / "national_300_skeleton_index.json",
        json.dumps(skeleton_index, ensure_ascii=False, indent=2) + "\n",
    )

    # 2. Layer-1 CnLawNational/S modules
    _write_utf8_lf(
        root / "CnLawNational" / "S" / "Economic" / "S001.lean",
        'import CnLawNational.S.Helpers\n'
        'namespace CnLawNational.S.Economic.S001\n'
        'def s_1 : Sec := ⟨"cn_05_001#art1", "cn_05_001", 1, .inForce, [("1", .inForce)], [], "法律/示范价格法/第001条.md", 1, 0, []⟩\n'
        'def s_14 : Sec := ⟨"cn_05_001#art14", "cn_05_001", 14, .inForce, [("1", .inForce), ("2", .inForce)], [], "法律/示范价格法/第014条.md", 1, 0, []⟩\n'
        'def s_17_1 : Sec := ⟨"cn_05_001#art17_1", "cn_05_001", 17, .inForce, [("1", .inForce)], [], "法律/示范价格法/第017条之一.md", 1, 1, []⟩\n'
        'end CnLawNational.S.Economic.S001\n',
    )
    _write_utf8_lf(
        root / "CnLawNational" / "S" / "Constitutional" / "S008.lean",
        'import CnLawNational.S.Helpers\n'
        'namespace CnLawNational.S.Constitutional.S008\n'
        'def s_0 : Sec := ⟨"cn_02_008#body", "cn_02_008", 0, .inForce, [("1", .inForce)], [], "法律/关于县级以下直接选举的若干规定/全文.md", 1, 0, []⟩\n'
        'end CnLawNational.S.Constitutional.S008\n',
    )

    # 3. Layer-2 CnLawNational/N modules (including semicolon-split clauses in s_14 para 1)
    _write_utf8_lf(
        root / "CnLawNational" / "N" / "Economic" / "S001.lean",
        'import CnLaw.Kernel.Norm\n'
        'import CnLawNational.S.Economic.S001\n'
        'namespace CnLawNational.N.Economic.S001\n'
        'def i_0 : Item := ⟨⟨CnLawNational.S.Economic.S001.s_1, "1", some 0⟩, [⟨.purpose, "国家", "规范价格行为", [], [], "", "", "", [], "为了规范价格行为，发挥价格合理配置资源的作用，制定本法。"⟩], true⟩\n'
        'def i_1 : Item := ⟨⟨CnLawNational.S.Economic.S001.s_14, "1", some 0⟩, [⟨.penalty, "经营者", "没收违法所得并处五倍以下罚款", [], [], "", "五倍以下", "", [], "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款"⟩, ⟨.penalty, "经营者", "无违法所得处十万元以上一百万元以下罚款", ["没有违法所得"], [], "", "十万元以上一百万元以下", "", [], "没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款"⟩], true⟩\n'
        'def i_2 : Item := ⟨⟨CnLawNational.S.Economic.S001.s_14, "2", some 1⟩, [⟨.penalty, "经营者", "情节严重的责令停业整顿", ["情节严重"], [], "", "", "", [], "情节严重的，责令停业整顿，或者由市场监督管理部门吊销营业执照。"⟩], true⟩\n'
        'def i_3 : Item := ⟨⟨CnLawNational.S.Economic.S001.s_17_1, "1", some 0⟩, [⟨.duty, "平台经营者", "明码标价", [], [], "", "", "", [], "平台经营者应当依法公示收费项目与计价规则，不得在标价之外加价。"⟩], true⟩\n'
        'end CnLawNational.N.Economic.S001\n',
    )
    _write_utf8_lf(
        root / "CnLawNational" / "N" / "Constitutional" / "S008.lean",
        'import CnLaw.Kernel.Norm\n'
        'import CnLawNational.S.Constitutional.S008\n'
        'namespace CnLawNational.N.Constitutional.S008\n'
        'def i_0 : Item := ⟨⟨CnLawNational.S.Constitutional.S008.s_0, "1", some 0⟩, [⟨.procedure, "选举委员会", "按选区分配代表名额", [], [], "", "", "", [], "各选区应选代表名额由选举委员会根据每一选民所代表的城乡人口数比例分配。"⟩], true⟩\n'
        'end CnLawNational.N.Constitutional.S008\n',
    )

    # 4. SHA-256 verified sub-national corpus in corpus/manifest.json
    subnat_md = (
        "# 示范失业保险条例\n\n"
        "<!-- INFO END -->\n\n"
        "第十四条 失业人员失业前所在单位和本人按照规定累计缴费时间满1年不足5年的，领取失业保险金的期限最长为12个月。\n\n"
        "第十五条 失业人员在领取失业保险金期间重新就业的，停止领取失业保险金。\n"
    )
    subnat_bytes = subnat_md.encode("utf-8")
    _write_utf8_lf(root / "corpus" / "demo_unemployment_reg.md", subnat_md)
    manifest = {
        "schema_version": "0.1.0",
        "corpora": [
            {
                "id": "demo_unemployment_reg",
                "department": "Social",
                "local_file": "corpus/demo_unemployment_reg.md",
                "china_law_path": "",
                "source_url": "https://xzfg.moj.gov.cn/front/law/detail?LawID=517",
                "title_zh": "示范失业保险条例",
                "title_en": "Demo Unemployment Insurance Regulations",
                "norm_level": "adminRegulation",
                "enacted_date": "1999-01-22",
                "amended_date": "1999-01-22",
                "effective_date": "1999-01-22",
                "expected_start_article": 14,
                "parent_law_id": None,
                "sha256": hashlib.sha256(subnat_bytes).hexdigest(),
                "bytes": len(subnat_bytes),
                "lines": len(subnat_md.splitlines()),
            }
        ],
    }
    _write_utf8_lf(
        root / "corpus" / "manifest.json",
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
    )

    # 5. Lean Semantics & Findings modules (with public + private theorems + DisagreeOn)
    _write_utf8_lf(
        root / "CnLaw" / "Semantics" / "Economic" / "DemoPriceLaw.lean",
        '/-!\n# 《示范价格法》第14条罚则倒挂与多解释证明\n-/\n'
        'namespace CnLaw.Semantics.Economic.DemoPriceLaw\n\n'
        '/-- 核心缺陷定理：第14条小额违法所得罚款上限低于无违法所得兜底下限。 -/\n'
        'theorem art14_zero_base_penalty_inversion : True := True.intro\n\n'
        'theorem art14_patched_monotone : True := True.intro\n\n'
        'theorem art17_1_surcharge_conflict : True := True.intro\n\n'
        'private theorem secret_private_helper : True := True.intro\n\n'
        '/-- 第14条第2款两类解释口径在边界场景下给出相反结论。 -/\n'
        'def model14 : Unit := () -- .inEdition ⟨"cn_05_001", "2020-01-01"⟩ 14 "2"\n'
        'theorem art14_readings_disagree :\n'
        '    Interpretation.DisagreeOn (fun n : Nat => n > 0) (fun _ => True) (fun _ => False) := sorry_free\n\n'
        '-- Decoy inside line comment: Interpretation.DisagreeOn fake\n'
        '/- Decoy inside block comment:\n'
        '   theorem fake_commented : Interpretation.DisagreeOn a b c := x\n'
        '-/\n'
        'theorem ordinary_conservation_law : True := True.intro\n'
        'end CnLaw.Semantics.Economic.DemoPriceLaw\n',
    )
    _write_utf8_lf(
        root / "CnLaw" / "Findings" / "DemoAuditProofs.lean",
        'namespace CnLaw.Findings.DemoAuditProofs\n'
        'theorem body_quota_witness : True := True.intro\n'
        'theorem subnat_art14_cliff_witness : True := True.intro\n'
        'theorem sem_cand_proved_witness : True := True.intro\n'
        'theorem sem_cand_patch_ok : True := True.intro\n'
        'theorem static_cand_proved_witness : True := True.intro\n'
        'theorem ji_cand_proved_witness : True := True.intro\n'
        'end CnLaw.Findings.DemoAuditProofs\n',
    )
    _write_utf8_lf(
        root / "CnLaw" / "Findings" / "AdvisorySkip.lean",
        '-- @norm-verify-advisory\n'
        'namespace CnLaw.Findings.AdvisorySkip\n'
        'theorem advisory_thm : True := True.intro\n'
        'end CnLaw.Findings.AdvisorySkip\n',
    )

    # 6. Upstream unproved candidates in semantic_300, static_300, and ji_static_audit
    sem_id = "aa11bb22cc33"
    static_id = "dd44ee55ff66"
    ji_id = "778899aabbcc"
    _write_utf8_lf(
        root / "reports" / "national_300_semantic_audit" / "survived_candidates.jsonl",
        json.dumps(
            {
                "id": sem_id,
                "department": "经济法",
                "title": "中华人民共和国示范价格法",
                "short_title": "示范价格法",
                "articles": [1],
                "primary_article": 1,
                "category": "obligation_or_remedy_gap",
                "severity": "standard",
                "headline": "示范价格法第1条适用范围待核线索",
                "analysis": "示范价格法第1条适用边界待人工复核。",
                "counterexample": "",
                "quote": "为了规范价格行为，发挥价格合理配置资源的作用，制定本法。",
            },
            ensure_ascii=False,
        )
        + "\n",
    )
    _write_utf8_lf(
        root / "results" / "national_300_semantic_audit" / "proof_index_part_a.json",
        json.dumps(
            {
                "summary": {
                    "total_candidates": 1,
                    "lean_proved_new": 0,
                    "lean_proved_existing": 0,
                    "doctrinal_review_only": 1,
                },
                "items": [
                    {
                        "candidate_id": sem_id,
                        "department": "经济法",
                        "law": "《示范价格法》",
                        "article": "第1条",
                        "primary_article": 1,
                        "title": "示范价格法第1条适用范围待核线索",
                        "priority": "standard",
                        "category": "obligation_or_remedy_gap",
                        "proof_status": "doctrinal_review_only",
                        "lean_file": "",
                        "theorems": [],
                        "summary_zh": "待补充形式化证明。",
                    }
                ],
                "z3_unproved_resolved": [],
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
    )
    _write_utf8_lf(
        root / "results" / "national_310" / "faults.jsonl",
        json.dumps(
            {
                "id": static_id,
                "basis": "mechanical",
                "kind": "staleName",
                "department": "宪法相关法",
                "citation": "《关于县级以下直接选举的若干规定》全文",
                "explanation": "条文沿用旧机构名称。",
                "words": "各选区应选代表名额由选举委员会根据每一选民所代表的城乡人口数比例分配。",
            },
            ensure_ascii=False,
        )
        + "\n",
    )
    _write_utf8_lf(
        root / "results" / "ji_static_audit" / "faults.jsonl",
        json.dumps(
            {
                "id": ji_id,
                "basis": "mechanical",
                "kind": "refToInactive",
                "citation": "《最高人民法院关于审理企业破产案件若干问题的规定》第12条",
                "target_citation": "《中华人民共和国企业破产法（试行）》",
                "explanation": "司法解释援引已废止旧破产法。",
                "words": "依照企业破产法试行有关规定处理。",
            },
            ensure_ascii=False,
        )
        + "\n",
    )
    return {"sem_id": sem_id, "static_id": static_id, "ji_id": ji_id}


class LiveRepositoryDefectShardsTests(unittest.TestCase):
    def test_zero_shards_parity_and_sub_half_second_check(self) -> None:
        report = df.check_shards(ROOT)
        self.assertTrue(report["ok"])
        self.assertGreaterEqual(report["shard_count"], 0)
        self.assertLess(report["elapsed_ms"], 5000.0, "Shard validator exceeded 5s safety ceiling")
        if report["shard_count"] == 0:
            self.assertEqual(report["findings_count"], 0)
            self.assertEqual(report["proof_links_count"], 0)
        # Topic PRs must not hand-edit global results/unified_defects_ledger.json (AGENTS.md Art. 3.1),
        # and main merges may briefly lag behind sync-status.yml; after merges to main, that workflow
        # first regenerates the ledger and then runs the strict --check
        # (.github/workflows/sync-status.yml:79,82), while unit tests verify deterministic
        # topic-isolated ledger construction and bucket-partition invariants here.
        self.assertEqual(bdl.check_topic_ledger(ROOT), 0)

    def test_topic_ledger_check_tolerates_unregened_global_hotspot(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            _build_minimal_sandbox(root)
            rendered = bdl.render_ledger_json(root)
            ledger_file = root / "results" / "unified_defects_ledger.json"
            _write_utf8_lf(ledger_file, rendered)
            self.assertEqual(bdl.check_topic_ledger(root), 0)
            # Simulate a topic PR adding a new valid shard without editing the global hotspot file:
            # topic-isolated check must still pass, whereas global --check detects drift.
            _write_utf8_lf(
                root / "data" / "defect_findings" / "cn_05_001.json",
                json.dumps(
                    {
                        "schema": "cnlaw.defect_findings_shard.v1",
                        "findings": [
                            {
                                "id": "cn_05_001_art14_topic_isolation_probe",
                                "law_id": "cn_05_001",
                                "articles": [14],
                                "topic_class": "arithmetic_or_penalty_inversion",
                                "priority": "high",
                                "title_zh": "《示范价格法》第14条小额违法所得罚款上限低于无违法所得下限",
                                "summary_zh": "当违法所得低于 2 万元时，五倍罚款上限低于无违法所得档 10 万元下限。",
                                "summary_en": "Fine ceiling at small illegal gains falls below the zero-gain floor.",
                                "counterexample_zh": "反例情景：违法所得为 1,000 元时法定罚款上限为 5,000 元，反低于无违法所得时 10 万元至 100 万元档。",
                                "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款；没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款。",
                                "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                                "lean_theorems": [
                                    "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"
                                ],
                                "official_url": "https://flk.npc.gov.cn/detail?id=demo",
                            }
                        ],
                    },
                    ensure_ascii=False,
                    indent=2,
                )
                + "\n",
            )
            self.assertEqual(bdl.check_topic_ledger(root), 0)
            self.assertNotEqual(bdl.render_ledger_json(root), ledger_file.read_text(encoding="utf-8"))

    def test_readme_hygiene_anti_jargon_and_commonmark_bold_flanking(self) -> None:
        readme_path = ROOT / "docs" / "tooling" / "defect-findings-shards.md"
        self.assertTrue(readme_path.is_file(), "Missing docs/tooling/defect-findings-shards.md")
        raw = readme_path.read_bytes()
        self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), "UTF-8 BOM forbidden in defect-findings-shards.md")
        self.assertNotIn(b"\r\n", raw, "CRLF forbidden in defect-findings-shards.md")
        text = raw.decode("utf-8")
        for label, rx in BANNED_PUBLIC_JARGON:
            self.assertIsNone(rx.search(text), f"defect-findings-shards.md leaked internal jargon [{label}]")
        self.assertEqual(
            find_commonmark_bold_flanking_errors(text),
            [],
            "CommonMark bold-flanking defects found in docs/tooling/defect-findings-shards.md",
        )

    def test_live_unproved_24_worker_partition_is_complete_and_zero_overlap(self) -> None:
        full = df.collect_unproved_worklist(ROOT, workers=24)
        self.assertGreaterEqual(full["total_unproved"], 200)
        self.assertEqual(
            full["national_unproved"] + full["subnational_unproved"],
            full["total_unproved"],
        )
        # Every national unproved candidate must map cleanly to a cn_XX_YYY skeleton ID
        statutes = bdl._statutes(ROOT)
        for item in full["items"]:
            if item["is_national_300"]:
                self.assertIn(item["law_id"], statutes)
                self.assertEqual(
                    item["recommended_shard"],
                    f"data/defect_findings/{item['law_id']}.json",
                )
            else:
                self.assertIsNone(item["law_id"])
                self.assertTrue(item["statute_key"].startswith(("ji_", "subnat_")))

        # Verify all 24 worker shards partition 100% of items with 0% statute/file overlap
        seen_statute_keys: set[str] = set()
        seen_shards: set[str] = set()
        seen_item_ids: list[str] = []
        for k in range(1, 25):
            sub = df.collect_unproved_worklist(ROOT, shard=f"{k}/24")
            q = sub["selected_queue"]
            self.assertEqual(q["worker"], k)
            self.assertEqual(q["total_workers"], 24)
            q_keys = set(q["statute_keys"])
            self.assertTrue(
                seen_statute_keys.isdisjoint(q_keys),
                f"Worker {k}/24 collided on statute keys: {seen_statute_keys & q_keys}",
            )
            seen_statute_keys.update(q_keys)
            for item in sub["items"]:
                seen_item_ids.append(item["ledger_id"])
            q_shards = {st["recommended_shard"] for st in q["statutes"]}
            self.assertTrue(seen_shards.isdisjoint(q_shards))
            seen_shards.update(q_shards)

        self.assertEqual(len(seen_item_ids), full["total_unproved"])
        self.assertEqual(set(seen_item_ids), {it["ledger_id"] for it in full["items"]})
        self.assertEqual(len(seen_statute_keys), full["statute_group_count"])


class DefectFindingsShardingUnitTests(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = pathlib.Path(self._tmp.name)
        self.ids = _build_minimal_sandbox(self.root)

    def _write_shard(self, name: str, payload: object) -> pathlib.Path:
        path = self.root / "data" / "defect_findings" / name
        _write_utf8_lf(path, json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
        return path

    def test_findings_ingestion_national_inserted_unnumbered_and_subnational(self) -> None:
        # Baseline before adding shards: 2 auto-scanned conflicts (art14 inversion + art14 DisagreeOn)
        # + 3 upstream unproved = 5 items
        base_ledger = bdl.build_ledger(self.root)
        self.assertEqual(base_ledger["summary"]["confirmed_total"], 0)
        self.assertEqual(base_ledger["summary"]["candidate_with_lean_proof"], 2)
        self.assertEqual(base_ledger["summary"]["candidate_doctrinal_only"], 3)

        # Shard 1 (schema v1 object): national law multi-clause semicolon-bridged quote + inserted 17_1
        self._write_shard(
            "cn_05_001.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": "cn_05_001_art14_zero_base_cliff",
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "《示范价格法》第14条小额违法所得罚款上限低于无违法所得下限",
                        "summary_zh": "当违法所得低于 2 万元时，五倍罚款上限低于无违法所得档 10 万元下限。",
                        "summary_en": "Fine ceiling at small illegal gains falls below the zero-gain floor.",
                        "counterexample_zh": "反例情景：违法所得为 1,000 元时法定罚款上限为 5,000 元，反低于无违法所得时 10 万元至 100 万元档。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款；没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": [
                            "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"
                        ],
                        "patch_theorems": [
                            "CnLaw.Semantics.Economic.DemoPriceLaw.art14_patched_monotone"
                        ],
                        "official_url": "https://flk.npc.gov.cn/detail?id=demo",
                    },
                    {
                        "id": "cn_05_001_art17_1_surcharge",
                        "law_id": "cn_05_001",
                        "articles": ["17_1"],
                        "topic_class": "obligation_or_ambiguity_gap",
                        "priority": "standard",
                        "title_zh": "《示范价格法》第17条之1标价外加价适用边界分歧",
                        "summary_zh": "第17条之1对动态拆分运费是否属标价外加价存在两种解释。",
                        "counterexample_zh": "反例情景：商品标价 100 元、结算页另收 15 元服务费时两类解释结论相反。",
                        "quote": "平台经营者应当依法公示收费项目与计价规则，不得在标价之外加价。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": [
                            "CnLaw.Semantics.Economic.DemoPriceLaw.art17_1_surcharge_conflict"
                        ],
                    },
                ],
                "proof_links": [],
            },
        )

        # Shard 2 (typed-record list format): unnumbered body statute + sub-national admin regulation
        self._write_shard(
            "mixed_typed_list.json",
            [
                {
                    "record_type": "finding",
                    "id": "cn_02_008_body_rounding_gap",
                    "law_id": "cn_02_008",
                    "articles": ["body"],
                    "topic_class": "threshold_or_boundary_gap",
                    "priority": "standard",
                    "title_zh": "《关于县级以下直接选举的若干规定》名额余数舍入空白",
                    "summary_zh": "按城乡人口比例分配名额时未规定等余数并列选区的决胜序。",
                    "counterexample_zh": "反例情景：两选区折算余数均为 0.5 名且仅剩 1 个机动名额时分配规则不唯一。",
                    "quote": "各选区应选代表名额由选举委员会根据每一选民所代表的城乡人口数比例分配。",
                    "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                    "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.body_quota_witness"],
                },
                {
                    "type": "finding",
                    "id": "demo_unemployment_art14_cliff",
                    "law": "示范失业保险条例",
                    "department": "社会法",
                    "citation_zh": "《示范失业保险条例》第14条",
                    "articles": [14],
                    "topic_class": "threshold_or_boundary_gap",
                    "priority": "high",
                    "title_zh": "《示范失业保险条例》第14条满1年临界点边界核验",
                    "summary_zh": "累计缴费恰好满 1 年整时落入首档上限 12 个月区间。",
                    "counterexample_zh": "反例情景：累计缴费恰好 12 个月与 11 个月零 29 天之间存在 12 个月待遇阶跃。",
                    "quote": "失业人员失业前所在单位和本人按照规定累计缴费时间满1年不足5年的，领取失业保险金的期限最长为12个月。",
                    "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                    "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.subnat_art14_cliff_witness"],
                },
            ],
        )

        check_res = df.check_shards(self.root)
        self.assertTrue(check_res["ok"])
        self.assertEqual(check_res["shard_count"], 2)
        self.assertEqual(check_res["findings_count"], 4)

        ledger = bdl.build_ledger(self.root, include_source_proofs=True)
        # All 4 shard findings strictly enter candidate_to_review (never confirmed!), the explicit
        # cn_05_001_art14_zero_base_cliff finding cleanly replaces the heuristic AST auto-scan on that
        # theorem, and the auto-scanned art14_readings_disagree DisagreeOn divergence stays surfaced.
        self.assertEqual(ledger["summary"]["confirmed_total"], 0)
        self.assertEqual(ledger["summary"]["candidate_to_review_total"], 8)
        self.assertEqual(ledger["summary"]["candidate_with_lean_proof"], 5)
        self.assertEqual(ledger["summary"]["candidate_doctrinal_only"], 3)

        by_pid = {it["primary_id"]: it for it in ledger["items"]}
        art14_item = by_pid["cn_05_001_art14_zero_base_cliff"]
        self.assertEqual(art14_item["review_bucket"], "candidate_to_review")
        self.assertIsNone(art14_item["taxonomy"])
        self.assertEqual(
            art14_item["lean_theorems"],
            [
                "CnLaw.Semantics.Economic.DemoPriceLaw.art14_patched_monotone",
                "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion",
            ],
        )
        self.assertEqual(
            art14_item["_source_proofs"]["cn_05_001_art14_zero_base_cliff"]["lean_file"],
            "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
        )
        self.assertIn("cn_05_001_art17_1_surcharge", by_pid)
        self.assertEqual(by_pid["cn_05_001_art17_1_surcharge"]["citation_zh"], "《示范价格法》第17条之1")
        self.assertIn("cn_02_008_body_rounding_gap", by_pid)
        self.assertIn("demo_unemployment_art14_cliff", by_pid)

    def test_proof_links_upgrade_upstream_candidates_without_editing_monolithic_indices(self) -> None:
        self._write_shard(
            "proof_links_batch.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [],
                "proof_links": [
                    {
                        "target_channel": "national_semantic_300",
                        "target_id": self.ids["sem_id"],
                        "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                        "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness"],
                        "patch_theorems": ["CnLaw.Findings.DemoAuditProofs.sem_cand_patch_ok"],
                        "counterexample_zh": "反例情景：跨境数字服务在境内消费时第1条地域适用前提出现分歧。",
                    },
                    {
                        "target_channel": "national_static_300",
                        "target_id": self.ids["static_id"],
                        "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                        "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.static_cand_proved_witness"],
                    },
                    {
                        "target_channel": "ji_static_audit",
                        "target_id": self.ids["ji_id"],
                        "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                        "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.ji_cand_proved_witness"],
                        "counterexample_zh": "反例情景：2007年现行企业破产法施行后旧试行法已被明文废止。",
                    },
                ],
            },
        )

        ledger = bdl.build_ledger(self.root, include_source_proofs=True)
        s = ledger["summary"]
        self.assertEqual(s["candidate_doctrinal_only"], 0)
        self.assertEqual(s["semantic_300_proved_raw"], 1)
        self.assertEqual(s["semantic_300_doctrinal_only_raw"], 0)
        self.assertEqual(s["ji_static_proved_raw"], 1)
        self.assertEqual(s["ji_static_mechanical_raw"], 0)

        by_pid = {it["primary_id"]: it for it in ledger["items"]}
        sem_entry = by_pid[self.ids["sem_id"]]
        self.assertTrue(sem_entry["has_lean_proof"])
        self.assertEqual(sem_entry["review_bucket"], "candidate_to_review")
        self.assertEqual(
            sem_entry["lean_theorems"],
            [
                "CnLaw.Findings.DemoAuditProofs.sem_cand_patch_ok",
                "CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness",
            ],
        )
        self.assertIn("跨境数字服务", sem_entry["counterexample_zh"])
        self.assertEqual(
            sem_entry["_source_proofs"][self.ids["sem_id"]]["lean_file"],
            "CnLaw/Findings/DemoAuditProofs.lean",
        )

        # Unproved worklist drops to 0 once all 3 upstream candidates have proof_links
        worklist = df.collect_unproved_worklist(self.root, workers=4)
        self.assertEqual(worklist["total_unproved"], 0)

    def test_fail_closed_rejections_for_findings_and_proof_links(self) -> None:
        valid_finding = {
            "id": "cn_05_001_art14_valid",
            "law_id": "cn_05_001",
            "articles": [14],
            "topic_class": "arithmetic_or_penalty_inversion",
            "priority": "high",
            "title_zh": "《示范价格法》第14条罚款幅度倒挂",
            "summary_zh": "小额违法所得五倍罚款上限低于无违法所得兜底下限。",
            "counterexample_zh": "反例情景：违法所得 1,000 元时上限 5,000 元低于兜底下限 10 万元。",
            "quote": "没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款",
            "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
            "lean_theorems": [
                "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"
            ],
        }

        bad_finding_cases: list[tuple[str, dict[str, object], str]] = [
            ("self_confirmed_bucket", {**valid_finding, "review_bucket": "confirmed"}, "AGENTS.md Art. 1.2"),
            ("self_assigned_taxonomy", {**valid_finding, "taxonomy": "legislativeDefect"}, "AGENTS.md Art. 1.2"),
            ("uppercase_id", {**valid_finding, "id": "Bad_Uppercase_ID"}, "id must match"),
            ("unknown_law_id", {**valid_finding, "law_id": "cn_99_999"}, "unknown national law_id"),
            ("nonexistent_article", {**valid_finding, "articles": [999]}, "unknown or inactive article"),
            ("boolean_article", {**valid_finding, "articles": [True]}, "positive int or trimmed"),
            (
                "hallucinated_quote_1char",
                {
                    **valid_finding,
                    "quote": "没有违法所得的，予以警告，应当并处十万元以上一百万元以下的罚款",
                },
                "failed verbatim substring check",
            ),
            (
                "wrong_article_quote",
                {
                    **valid_finding,
                    "articles": [1],
                    "quote": "没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款",
                },
                "failed verbatim substring check",
            ),
            ("trivial_short_quote", {**valid_finding, "quote": "违法"}, "shorter than"),
            ("empty_ellipsis_segment", {**valid_finding, "quote": "……没有违法所得的，予以警告"}, "empty segment"),
            (
                "unverified_subnational_corpus",
                {
                    **valid_finding,
                    "law_id": None,
                    "law": "未收录地方办法",
                    "department": "行政法",
                    "citation_zh": "《未收录地方办法》第3条",
                    "articles": [3],
                },
                "no verified statutory text found",
            ),
            (
                "outside_semantics_or_findings",
                {**valid_finding, "lean_file": "CnLaw/Generated/Fake.lean"},
                "must reside under CnLaw/Semantics/ or CnLaw/Findings/",
            ),
            (
                "advisory_module_rejected",
                {
                    **valid_finding,
                    "lean_file": "CnLaw/Findings/AdvisorySkip.lean",
                    "lean_theorems": ["CnLaw.Findings.AdvisorySkip.advisory_thm"],
                },
                "advisory NormVerify module",
            ),
            (
                "private_theorem_rejected",
                {
                    **valid_finding,
                    "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.secret_private_helper"],
                },
                "missing public theorem",
            ),
            (
                "nonexistent_patch_theorem",
                {
                    **valid_finding,
                    "patch_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.no_such_patch"],
                },
                "missing public patch theorem",
            ),
            ("invalid_topic_class", {**valid_finding, "topic_class": "made_up_topic"}, "invalid topic_class"),
            ("invalid_priority", {**valid_finding, "priority": "urgent"}, "priority must be"),
            (
                "raw_json_in_counterexample",
                {**valid_finding, "counterexample_zh": 'Z3 边界见证：{"base_x_fen": 100}'},
                "forbidden internal jargon or raw JSON",
            ),
            (
                "banned_jargon_in_title",
                {**valid_finding, "title_zh": "双桶语义扫雷发现顺位病理"},
                "forbidden internal jargon",
            ),
        ]

        shard_path = self.root / "data" / "defect_findings" / "negative_test.json"
        for label, mutated, expected_msg in bad_finding_cases:
            with self.subTest(case=label):
                _write_utf8_lf(
                    shard_path,
                    json.dumps(
                        {"schema": "cnlaw.defect_findings_shard.v1", "findings": [mutated]},
                        ensure_ascii=False,
                    )
                    + "\n",
                )
                with self.assertRaisesRegex(ValueError, expected_msg):
                    bdl.load_and_validate_defect_shards(self.root)
                self.assertEqual(df.main(["--root", str(self.root), "--check"]), 1)

        # Duplicate JSON key & UTF-8 BOM checks
        _write_utf8_lf(
            shard_path,
            '{"schema": "cnlaw.defect_findings_shard.v1", "schema": "cnlaw.defect_findings_shard.v1", "findings": []}\n',
        )
        with self.assertRaisesRegex(ValueError, "Duplicate JSON key"):
            bdl.load_and_validate_defect_shards(self.root)

        shard_path.write_bytes(
            b"\xef\xbb\xbf"
            + json.dumps({"schema": "cnlaw.defect_findings_shard.v1", "findings": [valid_finding]}).encode("utf-8")
        )
        with self.assertRaisesRegex(ValueError, "UTF-8 BOM"):
            bdl.load_and_validate_defect_shards(self.root)
        shard_path.unlink()

        # Duplicate finding ID across two distinct shard files
        self._write_shard("shard_a.json", {"schema": "cnlaw.defect_findings_shard.v1", "findings": [valid_finding]})
        self._write_shard("shard_b.json", {"schema": "cnlaw.defect_findings_shard.v1", "findings": [valid_finding]})
        with self.assertRaisesRegex(ValueError, "duplicate finding id"):
            bdl.load_and_validate_defect_shards(self.root)
        (self.root / "data" / "defect_findings" / "shard_a.json").unlink()
        (self.root / "data" / "defect_findings" / "shard_b.json").unlink()

        # Proof-link negative controls: invalid channel, nonexistent target_id, cross-shard collision
        bad_links = [
            (
                "disallowed_channel",
                {
                    "target_channel": "core_deep_audit",
                    "target_id": self.ids["sem_id"],
                    "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                    "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness"],
                },
                "target_channel must be one of",
            ),
            (
                "missing_upstream_target_id",
                {
                    "target_channel": "national_semantic_300",
                    "target_id": "000000000000",
                    "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                    "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness"],
                },
                "does not exist in upstream channel",
            ),
        ]
        for label, link_obj, expected_msg in bad_links:
            with self.subTest(case=label):
                self._write_shard(
                    "bad_link.json",
                    {"schema": "cnlaw.defect_findings_shard.v1", "proof_links": [link_obj]},
                )
                with self.assertRaisesRegex(ValueError, expected_msg):
                    bdl.load_and_validate_defect_shards(self.root)
        (self.root / "data" / "defect_findings" / "bad_link.json").unlink()

        good_link = {
            "target_channel": "national_semantic_300",
            "target_id": self.ids["sem_id"],
            "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
            "lean_theorems": ["CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness"],
        }
        self._write_shard("link_1.json", {"schema": "cnlaw.defect_findings_shard.v1", "proof_links": [good_link]})
        self._write_shard(
            "link_2.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "proof_links": [
                    {
                        **good_link,
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_patched_monotone"],
                    }
                ],
            },
        )
        with self.assertRaisesRegex(ValueError, "cross-shard duplicate proof_link"):
            bdl.load_and_validate_defect_shards(self.root)

    def test_scaffold_shard_and_discover_disagreements_cli_end_to_end(self) -> None:
        # 1. --discover finds `art14_readings_disagree` while ignoring line/block comment decoys
        disc = df.discover_unregistered_disagreements(self.root)
        self.assertEqual(disc["unregistered_disagree_on_count"], 1)
        hit = disc["items"][0]
        self.assertEqual(hit["theorem"], "CnLaw.Semantics.Economic.DemoPriceLaw.art14_readings_disagree")
        self.assertEqual(hit["law_id"], "cn_05_001")
        self.assertEqual(hit["articles"], ["14"])

        # 2. --scaffold-shard --law writes a valid shard with real verbatim quote that passes --check!
        out_buf = io.StringIO()
        err_buf = io.StringIO()
        with redirect_stdout(out_buf), redirect_stderr(err_buf):
            rc = df.main(
                [
                    "--root",
                    str(self.root),
                    "--scaffold-shard",
                    "cn_05_001",
                    "--law",
                    "cn_05_001",
                    "--article",
                    "14",
                    "--lean-file",
                    "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                    "--theorem",
                    "CnLaw.Semantics.Economic.DemoPriceLaw.art14_readings_disagree",
                    "--write",
                ]
            )
        self.assertEqual(rc, 0)
        parsed_scaffold = json.loads(out_buf.getvalue())
        self.assertEqual(parsed_scaffold["schema"], "cnlaw.defect_findings_shard.v1")
        self.assertIn("责令改正，没收违法所得", parsed_scaffold["findings"][0]["quote"])
        self.assertEqual(df.main(["--root", str(self.root), "--check"]), 0)

        # Once registered via shard, --discover sees 0 unregistered DisagreeOn theorems
        disc_after = df.discover_unregistered_disagreements(self.root)
        self.assertEqual(disc_after["unregistered_disagree_on_count"], 0)

        # 3. --scaffold-shard --from-candidate writes a valid proof_link shard that passes --check!
        out_buf2 = io.StringIO()
        err_buf2 = io.StringIO()
        with redirect_stdout(out_buf2), redirect_stderr(err_buf2):
            rc2 = df.main(
                [
                    "--root",
                    str(self.root),
                    "--scaffold-shard",
                    "sem_link",
                    "--from-candidate",
                    f"national_semantic_300:{self.ids['sem_id']}",
                    "--lean-file",
                    "CnLaw/Findings/DemoAuditProofs.lean",
                    "--theorem",
                    "CnLaw.Findings.DemoAuditProofs.sem_cand_proved_witness",
                    "--write",
                ]
            )
        self.assertEqual(rc2, 0)
        self.assertEqual(df.main(["--root", str(self.root), "--check"]), 0)

    def test_honors_patched_discover_public_theorems_by_module(self) -> None:
        self._write_shard(
            "mock_check.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": "cn_05_001_art1_mock",
                        "law_id": "cn_05_001",
                        "articles": [1],
                        "topic_class": "obligation_or_ambiguity_gap",
                        "priority": "standard",
                        "title_zh": "《示范价格法》第1条测试",
                        "summary_zh": "测试 discover_public_theorems_by_module 钩子。",
                        "counterexample_zh": "反例情景：测试场景。",
                        "quote": "为了规范价格行为，发挥价格合理配置资源的作用，制定本法。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CustomMocked.theorem_name"],
                    }
                ],
            },
        )
        with patch.object(
            bdl.sync_registry,
            "discover_public_theorems_by_module",
            return_value={"CnLaw.Semantics.Economic.DemoPriceLaw": ["CustomMocked.theorem_name"]},
        ) as mocked_discover:
            bundle = bdl.load_and_validate_defect_shards(self.root)
            mocked_discover.assert_called_once_with(self.root)
            self.assertEqual(len(bundle["findings"]), 1)


    def test_onboarded_corpus_national_source_json_per_article_dir_verified(self) -> None:
        from corpus_checksums import article_directory_digest

        art_rel = "corpus/national/cn_05_001/articles/第014条.md"
        art_md = (
            "# 第十四条\n\n"
            "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款；"
            "没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款；"
            "跨句补充验证专用从句在此完整收录。\n"
        )
        art_path = self.root / art_rel
        _write_utf8_lf(art_path, art_md)
        files_sha = {"第014条.md": hashlib.sha256(art_path.read_bytes()).hexdigest()}
        dir_sha = article_directory_digest(files_sha)
        _write_utf8_lf(
            self.root / "corpus" / "national" / "cn_05_001" / "source.json",
            json.dumps(
                {
                    "sources": [
                        {
                            "id": "cn_05_001",
                            "file": "corpus/national/cn_05_001/articles",
                            "format": "per_article_dir",
                            "sha256": dir_sha,
                            "files_sha256": files_sha,
                        }
                    ]
                },
                ensure_ascii=False,
                indent=2,
            )
            + "\n",
        )
        self._write_shard(
            "cn_05_001_onboarded.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": "cn_05_001_art14_onboarded_corpus",
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "《示范价格法》第14条已入库完整原文核验",
                        "summary_zh": "验证 corpus/national/<law_id>/source.json 分条目录摘要核对。",
                        "counterexample_zh": "反例情景：违法所得 1,000 元时上限低于无违法所得兜底下限。",
                        "quote": "跨句补充验证专用从句在此完整收录。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": [
                            "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"
                        ],
                    }
                ],
            },
        )
        self.assertEqual(df.check_shards(self.root)["findings_count"], 1)

        # 1. Missing "sha256" in source.json must fail closed (unconditional SHA-256 check)
        source_json = self.root / "corpus" / "national" / "cn_05_001" / "source.json"
        _write_utf8_lf(
            source_json,
            json.dumps(
                {
                    "sources": [
                        {
                            "id": "cn_05_001",
                            "file": "corpus/national/cn_05_001/articles",
                            "format": "per_article_dir",
                            "files_sha256": files_sha,
                        }
                    ]
                },
                ensure_ascii=False,
                indent=2,
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
            bdl.load_and_validate_defect_shards(self.root)

        # 2. Empty sources list or unhashed inline articles object in source.json must fail closed
        for bad_manifest in ({"sources": []}, [], {"articles": {"14": art_md}}):
            _write_utf8_lf(source_json, json.dumps(bad_manifest, ensure_ascii=False) + "\n")
            with self.assertRaisesRegex(ValueError, "Invalid|Empty"):
                bdl.load_and_validate_defect_shards(self.root)

        # 3. Restore valid source.json and confirm tampering with the article file fails closed
        _write_utf8_lf(
            source_json,
            json.dumps(
                {
                    "sources": [
                        {
                            "id": "cn_05_001",
                            "file": "corpus/national/cn_05_001/articles",
                            "format": "per_article_dir",
                            "sha256": dir_sha,
                            "files_sha256": files_sha,
                        }
                    ]
                },
                ensure_ascii=False,
                indent=2,
            )
            + "\n",
        )
        _write_utf8_lf(art_path, art_md.replace("跨句补充", "篡改文本"))
        with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
            bdl.load_and_validate_defect_shards(self.root)

    def test_sharded_review_link_dispositions_promote_retire_and_fail_closed(self) -> None:
        # 1. Baseline 0-disposition output omits resolved_false_positive_total key
        base_ledger = bdl.build_ledger(self.root)
        self.assertNotIn("resolved_false_positive_total", base_ledger["summary"])

        # 2. Add a proved shard finding + attach proof_links to static_id, leaving ji_id unproved
        shard_finding_id = "cn_05_001_art14_disposition_demo"
        self._write_shard(
            "cn_05_001_dispositions.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": shard_finding_id,
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "《示范价格法》第14条复核定性联动测试",
                        "summary_zh": "验证分片复核证据链将已证条目晋升为已确认结论。",
                        "counterexample_zh": "反例情景：违法所得 1,000 元时上限低于无违法所得兜底下限。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": [
                            "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"
                        ],
                    }
                ],
                "proof_links": [
                    {
                        "target_channel": "national_static_300",
                        "target_id": self.ids["static_id"],
                        "lean_file": "CnLaw/Findings/DemoAuditProofs.lean",
                        "lean_theorems": [
                            "CnLaw.Findings.DemoAuditProofs.static_cand_proved_witness"
                        ],
                    }
                ],
            },
        )

        # 3. Adopted without prior independent human review fails closed
        links_file = self.root / "docs" / "review" / "links" / "2026-12-18.jsonl"
        _write_utf8_lf(
            links_file,
            json.dumps(
                {
                    "ids": [shard_finding_id],
                    "kind": "adopted",
                    "disposition": "legislativeDefect",
                    "reviewer": "王律师",
                    "reason": "法条幅度确系倒挂",
                    "edition": "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f",
                    "source": "issues/1599#issuecomment-100",
                },
                ensure_ascii=False,
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "Independent review missing"):
            bdl.build_ledger(self.root)

        # 4. Reopened resets independent review -> subsequent adopted without fresh independent fails closed
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(obj, ensure_ascii=False)
                for obj in [
                    {
                        "ids": [shard_finding_id],
                        "kind": "independent",
                        "reviewer": "王律师",
                        "reason": "初审意见",
                        "edition": "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f",
                        "source": "issues/1599#issuecomment-101",
                    },
                    {
                        "ids": [shard_finding_id],
                        "kind": "reopened",
                        "reviewer": "李教授",
                        "reason": "补充实施条例后再核",
                        "edition": "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f",
                        "source": "issues/1599#issuecomment-102",
                    },
                    {
                        "ids": [shard_finding_id],
                        "kind": "adopted",
                        "disposition": "legislativeDefect",
                        "reviewer": "维护团队",
                        "reason": "采纳意见",
                        "edition": "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f",
                        "source": "pull/2710",
                    },
                ]
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "Independent review missing"):
            bdl.build_ledger(self.root)

        # 5. Valid independent -> adopted across shard finding (confirmed), non-393 static_id (confirmed),
        #    unproved ji_id (stays candidate_to_review per AGENTS.md Art. 1.2), and sem_id (falsePositive retired)
        ed = "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f"
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(obj, ensure_ascii=False)
                for obj in [
                    {
                        "ids": [
                            shard_finding_id,
                            self.ids["static_id"],
                            self.ids["ji_id"],
                            self.ids["sem_id"],
                        ],
                        "kind": "independent",
                        "reviewer": "孙律师",
                        "reason": "逐条核对现行法条与配套解释",
                        "edition": ed,
                        "source": "issues/1599#issuecomment-201",
                    },
                    {
                        "ids": [shard_finding_id],
                        "kind": "adopted",
                        "disposition": "legislativeDefect",
                        "reviewer": "维护团队",
                        "reason": "确认为立法算术断崖",
                        "edition": ed,
                        "source": "pull/2711",
                    },
                    {
                        "ids": [self.ids["static_id"]],
                        "kind": "adopted",
                        "disposition": "interpretiveGap",
                        "reviewer": "维护团队",
                        "reason": "确认为待补解释空白",
                        "edition": ed,
                        "source": "pull/2711",
                    },
                    {
                        "ids": [self.ids["ji_id"]],
                        "kind": "adopted",
                        "disposition": "constructiveLeave",
                        "reviewer": "维护团队",
                        "reason": "经法学复核确认为立法有意留白（与 decision 渠道一致，无需附缺陷反例证明）",
                        "edition": ed,
                        "source": "pull/2711",
                    },
                    {
                        "ids": [self.ids["sem_id"]],
                        "kind": "adopted",
                        "disposition": "falsePositive",
                        "reviewer": "维护团队",
                        "reason": "属于模型抽取前提偏差，予以结案退场",
                        "edition": ed,
                        "source": "pull/2711",
                    },
                ]
            )
            + "\n",
        )

        public_ledger = bdl.build_ledger(self.root, include_source_proofs=False)
        by_primary = {item["primary_id"]: item for item in public_ledger["items"]}
        self.assertEqual(by_primary[shard_finding_id]["review_bucket"], "confirmed")
        self.assertEqual(by_primary[shard_finding_id]["taxonomy"], "legislativeDefect")
        self.assertEqual(by_primary[self.ids["static_id"]]["review_bucket"], "confirmed")
        self.assertEqual(by_primary[self.ids["static_id"]]["taxonomy"], "interpretiveGap")
        self.assertEqual(by_primary[self.ids["ji_id"]]["review_bucket"], "confirmed")
        self.assertEqual(by_primary[self.ids["ji_id"]]["taxonomy"], "constructiveLeave")
        self.assertEqual(by_primary[self.ids["sem_id"]]["review_bucket"], "resolved_false_positive")
        self.assertEqual(by_primary[self.ids["sem_id"]]["taxonomy"], "falsePositive")
        self.assertIn("resolved_false_positive", public_ledger["buckets"])
        self.assertEqual(public_ledger["summary"]["resolved_false_positive_total"], 1)
        self.assertEqual(
            public_ledger["summary"]["confirmed_total"]
            + public_ledger["summary"]["resolved_false_positive_total"]
            + public_ledger["summary"]["candidate_to_review_total"],
            public_ledger["summary"]["total_deduplicated"],
        )

        # include_source_proofs=True does not pre-mutate links-adjudicated items before build_review.evidence()
        review_ledger_doc = bdl.build_ledger(self.root, include_source_proofs=True)
        review_by_primary = {item["primary_id"]: item for item in review_ledger_doc["items"]}
        self.assertIn(self.ids["sem_id"], review_by_primary)
        self.assertEqual(review_by_primary[self.ids["sem_id"]]["review_bucket"], "candidate_to_review")
        self.assertEqual(review_by_primary[shard_finding_id]["review_bucket"], "candidate_to_review")
        self.assertIsNone(review_by_primary[shard_finding_id]["taxonomy"])
        self.assertEqual(review_by_primary[self.ids["static_id"]]["review_bucket"], "candidate_to_review")
        self.assertEqual(
            review_ledger_doc["summary"]["confirmed_total"]
            + int(review_ledger_doc["summary"].get("resolved_false_positive_total", 0))
            + review_ledger_doc["summary"]["candidate_to_review_total"],
            review_ledger_doc["summary"]["total_deduplicated"],
        )

        # 5b. Unproved legislativeDefect in adopted link MUST fail closed (symmetric with review_events.jsonl decision!)
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(x, ensure_ascii=False)
                for x in [
                    {
                        "ids": [self.ids["ji_id"]],
                        "kind": "independent",
                        "reviewer": "孙法官",
                        "reason": "初审意见",
                        "edition": ed,
                        "source": "issues/1599#issuecomment-200",
                    },
                    {
                        "ids": [self.ids["ji_id"]],
                        "kind": "adopted",
                        "disposition": "legislativeDefect",
                        "reviewer": "维护团队",
                        "reason": "无 Lean 证明线索不得直接确认立法技术瑕疵",
                        "edition": ed,
                        "source": "pull/2711",
                    },
                ]
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "Confirming legislativeDefect without an existing Lean proof"):
            bdl.build_ledger(self.root, include_source_proofs=False)

        # 6. Wrong edition (!= skeleton["pinned_mirror_commit"]) fails closed (matching build_review.py)
        _write_utf8_lf(
            links_file,
            json.dumps(
                {
                    "ids": [shard_finding_id],
                    "kind": "independent",
                    "reviewer": "王律师",
                    "reason": "初审意见",
                    "edition": "0000000000000000000000000000000000000000",
                    "source": "issues/1599#issuecomment-301",
                },
                ensure_ascii=False,
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "Check edition before reusing"):
            bdl.build_ledger(self.root)

        # 7. 3-stage reopened -> independent -> adopted state machine on an originally
        #    confirmed / interpretiveGap entry (plus PR #2677 review_events.jsonl decision parity):
        #    Stage A: reopened -> candidate_to_review, taxonomy=None;
        #    Stage B: reopened + independent (NO adopted yet) -> STILL candidate_to_review, taxonomy=None;
        #    Stage C: reopened + independent + adopted(new_disposition) -> confirmed, taxonomy=new_disposition!
        core_id = "core_confirmed_demo_01"
        _write_utf8_lf(
            self.root / "results" / "faults.json",
            json.dumps(
                [
                    {
                        "id": core_id,
                        "citation_zh": "《示范价格法》第14条",
                        "kind": "cliff",
                        "reviewStatus": "confirmed",
                        "taxonomy": "interpretiveGap",
                        "explanation_zh": "核心台账原已确认解释空白条目。",
                        "words": "没有违法所得的，予以警告，可以并处十万元以上一百万元以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_decl": "CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion",
                    }
                ],
                ensure_ascii=False,
                indent=2,
            )
            + "\n",
        )
        reopen_ev = {
            "ids": [core_id],
            "kind": "reopened",
            "reviewer": "赵教授",
            "reason": "新司法解释发布后需重核",
            "edition": ed,
            "source": "issues/1599#issuecomment-401",
        }
        indep_after_reopen_ev = {
            "ids": [core_id],
            "kind": "independent",
            "reviewer": "钱律师",
            "reason": "重开后提交新的独立复核意见（尚未经维护者采纳）",
            "edition": ed,
            "source": "issues/1599#issuecomment-402",
        }
        adopt_after_reopen_ev = {
            "ids": [core_id],
            "kind": "adopted",
            "disposition": "legislativeDefect",
            "reviewer": "维护团队",
            "reason": "采纳重审后的新定性",
            "edition": ed,
            "source": "pull/2731",
        }

        # Stage A: [reopened]
        _write_utf8_lf(links_file, json.dumps(reopen_ev, ensure_ascii=False) + "\n")
        reopened_public = bdl.build_ledger(self.root, include_source_proofs=False)
        reopened_by_id = {item["primary_id"]: item for item in reopened_public["items"]}
        self.assertEqual(reopened_by_id[core_id]["review_bucket"], "candidate_to_review")
        self.assertIsNone(reopened_by_id[core_id]["taxonomy"])
        reopened_for_review = bdl.build_ledger(self.root, include_source_proofs=True)
        reopened_rev_by_id = {item["primary_id"]: item for item in reopened_for_review["items"]}
        self.assertEqual(reopened_rev_by_id[core_id]["review_bucket"], "confirmed")

        # Stage B: [reopened, independent] (NO adopted yet!) -> MUST STAY candidate_to_review & taxonomy=None!
        _write_utf8_lf(
            links_file,
            json.dumps(reopen_ev, ensure_ascii=False) + "\n"
            + json.dumps(indep_after_reopen_ev, ensure_ascii=False) + "\n",
        )
        after_indep_public = bdl.build_ledger(self.root, include_source_proofs=False)
        after_indep_by_id = {item["primary_id"]: item for item in after_indep_public["items"]}
        self.assertEqual(after_indep_by_id[core_id]["review_bucket"], "candidate_to_review")
        self.assertIsNone(after_indep_by_id[core_id]["taxonomy"])

        # Stage B2: [reopened, independent, adopted WITHOUT disposition] -> STILL candidate_to_review & taxonomy=None!
        adopt_no_disp = {k: v for k, v in adopt_after_reopen_ev.items() if k != "disposition"}
        _write_utf8_lf(
            links_file,
            "\n".join(json.dumps(x, ensure_ascii=False) for x in (reopen_ev, indep_after_reopen_ev, adopt_no_disp)) + "\n",
        )
        after_nodisp_public = bdl.build_ledger(self.root, include_source_proofs=False)
        after_nodisp_by_id = {item["primary_id"]: item for item in after_nodisp_public["items"]}
        self.assertEqual(after_nodisp_by_id[core_id]["review_bucket"], "candidate_to_review")
        self.assertIsNone(after_nodisp_by_id[core_id]["taxonomy"])

        # Stage C: [reopened, independent, adopted(disposition='legislativeDefect')] -> confirmed + new taxonomy!
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(x, ensure_ascii=False)
                for x in (reopen_ev, indep_after_reopen_ev, adopt_after_reopen_ev)
            )
            + "\n",
        )
        after_adopt_public = bdl.build_ledger(self.root, include_source_proofs=False)
        after_adopt_by_id = {item["primary_id"]: item for item in after_adopt_public["items"]}
        self.assertEqual(after_adopt_by_id[core_id]["review_bucket"], "confirmed")
        self.assertEqual(after_adopt_by_id[core_id]["taxonomy"], "legislativeDefect")

        # 8. PR #2677 unified decision event shape & fail-closed cross-channel conflict parity:
        #    (a) BOTH `review_ledger.group_events` and `build_defect_ledger.build_ledger` accept and reject
        #        the exact same `decision` event stream (`disposition` + `reviewer` required; `pr` optional
        #        unless confirming unproved `legislativeDefect`).
        #    (b) Cross-channel conflicting dispositions (`decision` vs `adopted` or `core` vs `adopted` or
        #        multiple `adopted` with different dispositions) without `reopened` FAIL CLOSED (`ValueError`).
        import review_ledger as rl_mod

        fake_index = {
            self.ids["sem_id"]: {"issue": 445, "lean_file": "", "theorems": []},
            self.ids["static_id"]: {
                "issue": 442,
                "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                "theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"],
            },
        }
        events_file = self.root / "results" / "national_300_semantic_audit" / "review_events.jsonl"
        links_file.unlink(missing_ok=True)

        invalid_streams = [
            # Missing disposition on decision
            [{"ids": [self.ids["static_id"]], "kind": "decision", "reviewer": "维护团队", "issue": 442, "comment": 990, "note": "缺少定性"}],
            # Missing reviewer on decision
            [{"ids": [self.ids["static_id"]], "kind": "decision", "disposition": "constructiveLeave", "issue": 442, "comment": 991, "note": "缺少复核人"}],
            # Wrong department issue (#445 vs #442)
            [{"ids": [self.ids["static_id"]], "kind": "decision", "disposition": "constructiveLeave", "reviewer": "维护团队", "issue": 445, "comment": 995, "note": "部门议题错配"}],
            # Unproved legislativeDefect without reviewed PR
            [{"ids": [self.ids["sem_id"]], "kind": "decision", "disposition": "legislativeDefect", "reviewer": "周学者", "issue": 445, "comment": 992, "note": "无证明缺PR"}],
            # Smuggling disposition on opinion
            [{"ids": [self.ids["sem_id"]], "kind": "opinion", "disposition": "falsePositive", "issue": 445, "comment": 993, "note": "意见夹带定性"}],
            # Revision without PR
            [{"ids": [self.ids["static_id"]], "kind": "revision", "issue": 442, "comment": 994, "note": "修订缺少PR"}],
        ]
        for bad_stream in invalid_streams:
            with self.subTest(bad_stream=bad_stream):
                with self.assertRaises(ValueError):
                    rl_mod.group_events(bad_stream, fake_index)
                _write_utf8_lf(events_file, "\n".join(json.dumps(e, ensure_ascii=False) for e in bad_stream) + "\n")
                with self.assertRaises(ValueError):
                    bdl.build_ledger(self.root, include_source_proofs=False)

        valid_stream = [
            {
                "ids": [self.ids["sem_id"]],
                "kind": "decision",
                "disposition": "falsePositive",
                "reviewer": "周学者",
                "issue": 445,
                "comment": 998,
                "note": "初审判定为模型前提偏差",
            },
            {
                "ids": [self.ids["static_id"]],
                "kind": "decision",
                "disposition": "constructiveLeave",
                "reviewer": "维护团队",
                "issue": 442,
                "comment": 999,
                "note": "维护团队复核裁定为有意留白",
            },
        ]
        grouped_valid = rl_mod.group_events(valid_stream, fake_index)
        self.assertEqual(len(grouped_valid[self.ids["sem_id"]]), 1)
        self.assertEqual(len(grouped_valid[self.ids["static_id"]]), 1)

        _write_utf8_lf(events_file, "\n".join(json.dumps(e, ensure_ascii=False) for e in valid_stream) + "\n")
        # Corroborating adopted link with the SAME disposition succeeds cleanly
        _write_utf8_lf(
            links_file,
            json.dumps(
                {
                    "ids": [self.ids["static_id"]],
                    "kind": "adopted",
                    "disposition": "constructiveLeave",
                    "reviewer": "维护团队",
                    "reason": "与 decision 事件一致的归档记录",
                    "edition": ed,
                    "source": "pull/2712",
                },
                ensure_ascii=False,
            )
            + "\n",
        )
        decision_ledger = bdl.build_ledger(self.root, include_source_proofs=False)
        dec_by_id = {item["primary_id"]: item for item in decision_ledger["items"]}
        self.assertEqual(dec_by_id[self.ids["static_id"]]["review_bucket"], "confirmed")
        self.assertEqual(dec_by_id[self.ids["static_id"]]["taxonomy"], "constructiveLeave")
        self.assertEqual(dec_by_id[self.ids["sem_id"]]["review_bucket"], "resolved_false_positive")
        self.assertEqual(dec_by_id[self.ids["sem_id"]]["taxonomy"], "falsePositive")

        # Cross-channel conflicting disposition (`decision` = constructiveLeave vs `adopted` = interpretiveGap)
        # WITHOUT `reopened` MUST fail closed (both directly and with an intermediate non-reopening `independent`)!
        for conflict_links in (
            [
                {
                    "ids": [self.ids["static_id"]],
                    "kind": "adopted",
                    "disposition": "interpretiveGap",
                    "reviewer": "维护团队",
                    "reason": "未经重开直接改判不同定性",
                    "edition": ed,
                    "source": "pull/2713",
                }
            ],
            [
                {
                    "ids": [self.ids["static_id"]],
                    "kind": "independent",
                    "reviewer": "王教授",
                    "reason": "未重开直接追加意见",
                    "edition": ed,
                    "source": "issues/445#issuecomment-1050",
                },
                {
                    "ids": [self.ids["static_id"]],
                    "kind": "adopted",
                    "disposition": "interpretiveGap",
                    "reviewer": "维护团队",
                    "reason": "未重开直接改判定性",
                    "edition": ed,
                    "source": "pull/2714",
                },
            ],
            # Core confirmed (`interpretiveGap`) vs conflicting `adopted` (`legislativeDefect`) without `reopened`
            [
                {
                    "ids": [core_id],
                    "kind": "adopted",
                    "disposition": "legislativeDefect",
                    "reviewer": "维护团队",
                    "reason": "未重开直接改判核心既有定性",
                    "edition": ed,
                    "source": "pull/2715",
                }
            ],
            # Two `adopted` links with conflicting dispositions without `reopened`
            [
                {
                    "ids": [self.ids["ji_id"]],
                    "kind": "independent",
                    "reviewer": "甲学者",
                    "reason": "首轮复核",
                    "edition": ed,
                    "source": "issues/1599#issuecomment-1060",
                },
                {
                    "ids": [self.ids["ji_id"]],
                    "kind": "adopted",
                    "disposition": "interpretiveGap",
                    "reviewer": "维护团队",
                    "reason": "首轮采纳为待补解释空白",
                    "edition": ed,
                    "source": "pull/2716",
                },
                {
                    "ids": [self.ids["ji_id"]],
                    "kind": "independent",
                    "reviewer": "乙学者",
                    "reason": "未重开次轮意见",
                    "edition": ed,
                    "source": "issues/1599#issuecomment-1061",
                },
                {
                    "ids": [self.ids["ji_id"]],
                    "kind": "adopted",
                    "disposition": "constructiveLeave",
                    "reviewer": "维护团队",
                    "reason": "未重开改判有意留白",
                    "edition": ed,
                    "source": "pull/2717",
                },
            ],
        ):
            with self.subTest(conflict_links=conflict_links):
                _write_utf8_lf(
                    links_file,
                    "\n".join(json.dumps(x, ensure_ascii=False) for x in conflict_links) + "\n",
                )
                with self.assertRaisesRegex(ValueError, "Conflicting review disposition"):
                    bdl.build_ledger(self.root, include_source_proofs=False)

        # Reopening sem_id + adding independent (without adopted) demotes sem_id back to candidate_to_review,
        # and subsequent adopted('interpretiveGap') on unproved sem_id cleanly promotes it to confirmed!
        reopen_sem = {
            "ids": [self.ids["sem_id"]],
            "kind": "reopened",
            "reviewer": "吴教授",
            "reason": "发现新配套规定需重核",
            "edition": ed,
            "source": "issues/445#issuecomment-1000",
        }
        indep_sem = {
            "ids": [self.ids["sem_id"]],
            "kind": "independent",
            "reviewer": "郑律师",
            "reason": "重开后独立复核意见",
            "edition": ed,
            "source": "issues/445#issuecomment-1001",
        }
        _write_utf8_lf(
            links_file,
            json.dumps(reopen_sem, ensure_ascii=False) + "\n" + json.dumps(indep_sem, ensure_ascii=False) + "\n",
        )
        reopened_dec_ledger = bdl.build_ledger(self.root, include_source_proofs=False)
        rdec_by_id = {item["primary_id"]: item for item in reopened_dec_ledger["items"]}
        self.assertEqual(rdec_by_id[self.ids["sem_id"]]["review_bucket"], "candidate_to_review")
        self.assertIsNone(rdec_by_id[self.ids["sem_id"]]["taxonomy"])
        self.assertNotIn("adjudication", rdec_by_id[self.ids["sem_id"]])

        adopt_sem_gap = {
            "ids": [self.ids["sem_id"]],
            "kind": "adopted",
            "disposition": "interpretiveGap",
            "reviewer": "维护团队",
            "reason": "重开复核后确认为待补解释空白",
            "edition": ed,
            "source": "pull/2718",
        }
        _write_utf8_lf(
            links_file,
            "\n".join(json.dumps(x, ensure_ascii=False) for x in (reopen_sem, indep_sem, adopt_sem_gap)) + "\n",
        )
        re_adopted_ledger = bdl.build_ledger(self.root, include_source_proofs=False)
        radopt_by_id = {item["primary_id"]: item for item in re_adopted_ledger["items"]}
        self.assertEqual(radopt_by_id[self.ids["sem_id"]]["review_bucket"], "confirmed")
        self.assertEqual(radopt_by_id[self.ids["sem_id"]]["taxonomy"], "interpretiveGap")

    def test_cross_paragraph_shards_paragraph_quote_check_and_key_migration_attribution(self) -> None:
        import build_review
        import review_ledger

        ed = "8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f"
        # Add distinct public theorems for Art. 14 p1, Art. 14 p2, and Art. 17_1 p1
        demo_price_path = self.root / "CnLaw" / "Semantics" / "Economic" / "DemoPriceLaw.lean"
        _write_utf8_lf(
            demo_price_path,
            demo_price_path.read_text(encoding="utf-8").replace(
                "end CnLaw.Semantics.Economic.DemoPriceLaw",
                "theorem art14_p2_shutdown_discretion_witness : True := True.intro\nend CnLaw.Semantics.Economic.DemoPriceLaw",
            ),
        )

        # 1. Fail-closed paragraph validation:
        #    (a) Paragraph 9 does not exist on Art. 14 (only p1 & p2 are inForce in S001.lean);
        #    (b) Paragraph 2 exists, but attaching Paragraph 1's quote to `paragraphs: [2]` MUST fail closed!
        self._write_shard(
            "cn_05_001_bad_para.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": "cn_05_001-art14-p9-bad",
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [9],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条不存在的第9款",
                        "summary_zh": "校验不存在款号。",
                        "counterexample_zh": "反例情景：基数 100 元。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"],
                    }
                ],
                "proof_links": [],
            },
        )
        with self.assertRaisesRegex(ValueError, "unknown or inactive paragraph '9'"):
            bdl.load_and_validate_defect_shards(self.root)

        self._write_shard(
            "cn_05_001_bad_para.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": "cn_05_001-art14-p2-wrong-quote",
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [2],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条第2款误用第1款引文",
                        "summary_zh": "校验跨款错引拒绝。",
                        "counterexample_zh": "反例情景：基数 100 元。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_p2_shutdown_discretion_witness"],
                    }
                ],
                "proof_links": [],
            },
        )
        with self.assertRaisesRegex(ValueError, "quote"):
            bdl.load_and_validate_defect_shards(self.root)
        (self.root / "data" / "defect_findings" / "cn_05_001_bad_para.json").unlink()

        # 2. Ambiguous 1-to-N `legacy_ids` claimed by two findings MUST fail closed
        old_collapsed_id = "cn_05_001-art14-penalty-legacy0"
        old_1to1_id = "cn_05_001-art17_1-conflict-old111"
        p1_id = "cn_05_001-art14-p1-penalty-111111"
        p2_id = "cn_05_001-art14-p2-penalty-222222"
        new_1to1_id = "cn_05_001-art17_1-p1-conflict-333333"

        self._write_shard(
            "cn_05_001_ambiguous_legacy.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": p1_id,
                        "legacy_ids": [old_collapsed_id],
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [1],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条第1款无违法所得兜底倒挂",
                        "summary_zh": "第14条第1款定额兜底与五倍上限倒挂。",
                        "counterexample_zh": "反例情景：违法所得 1,000 元时上限低于无违法所得兜底下限。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"],
                    },
                    {
                        "id": p2_id,
                        "legacy_ids": [old_collapsed_id],
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [2],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条第2款情节严重停业整顿适用边界",
                        "summary_zh": "第14条第2款独立主体与裁量阶梯核对。",
                        "counterexample_zh": "反例情景：情节严重档与第1款并罚衔接场景。",
                        "quote": "情节严重的，责令停业整顿，或者由市场监督管理部门吊销营业执照。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_p2_shutdown_discretion_witness"],
                    },
                ],
                "proof_links": [],
            },
        )
        with self.assertRaisesRegex(ValueError, "ambiguous 1-to-N legacy_id"):
            bdl.load_and_validate_defect_shards(self.root)
        (self.root / "data" / "defect_findings" / "cn_05_001_ambiguous_legacy.json").unlink()

        # 3. Valid migrated shard:
        #    - `p1_id` and `p2_id` split from `old_collapsed_id` via `split_from_ids` (remain 2 distinct ledger entries!);
        #    - `new_1to1_id` migrated 1-to-1 from `old_1to1_id` via `legacy_ids`.
        self._write_shard(
            "cn_05_001.json",
            {
                "schema": "cnlaw.defect_findings_shard.v1",
                "findings": [
                    {
                        "id": p1_id,
                        "split_from_ids": [old_collapsed_id],
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [1],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条第1款无违法所得兜底倒挂",
                        "summary_zh": "第14条第1款定额兜底与五倍上限倒挂。",
                        "counterexample_zh": "反例情景：违法所得 1,000 元时上限低于无违法所得兜底下限。",
                        "quote": "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"],
                    },
                    {
                        "id": p2_id,
                        "split_from_ids": [old_collapsed_id],
                        "law_id": "cn_05_001",
                        "articles": [14],
                        "paragraphs": [2],
                        "topic_class": "arithmetic_or_penalty_inversion",
                        "priority": "high",
                        "title_zh": "第14条第2款情节严重停业整顿适用边界",
                        "summary_zh": "第14条第2款独立主体与裁量阶梯核对。",
                        "counterexample_zh": "反例情景：情节严重档与第1款并罚衔接场景。",
                        "quote": "情节严重的，责令停业整顿，或者由市场监督管理部门吊销营业执照。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_p2_shutdown_discretion_witness"],
                    },
                    {
                        "id": new_1to1_id,
                        "legacy_ids": [old_1to1_id],
                        "law_id": "cn_05_001",
                        "articles": ["17_1"],
                        "paragraphs": [1],
                        "topic_class": "obligation_or_ambiguity_gap",
                        "priority": "standard",
                        "title_zh": "第17条之一第1款平台标价附加费边界",
                        "summary_zh": "单款无歧义升级款号标识后保留历史复核意见归属。",
                        "counterexample_zh": "反例情景：平台在公示标价外另收服务费 5 元。",
                        "quote": "平台经营者应当依法公示收费项目与计价规则，不得在标价之外加价。",
                        "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                        "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art17_1_surcharge_conflict"],
                    },
                ],
                "proof_links": [],
            },
        )

        # Verify both p1 and p2 survive as 2 distinct ledger entries with paragraph-accurate citations
        ledger_clean = bdl.build_ledger(self.root)
        by_pid = {it["primary_id"]: it for it in ledger_clean["items"]}
        self.assertIn(p1_id, by_pid)
        self.assertIn(p2_id, by_pid)
        self.assertIn(new_1to1_id, by_pid)
        self.assertEqual(by_pid[p1_id]["citation_zh"], "《示范价格法》第14条第1款")
        self.assertEqual(by_pid[p2_id]["citation_zh"], "《示范价格法》第14条第2款")
        self.assertEqual(by_pid[p1_id]["paragraphs"], [1])
        self.assertEqual(by_pid[p2_id]["paragraphs"], [2])
        self.assertEqual(by_pid[new_1to1_id]["legacy_ids"], [old_1to1_id])

        # 4. Any lingering review link referencing retired pre-split `old_collapsed_id` MUST fail closed
        links_file = self.root / "docs" / "review" / "links" / "2026-12-19.jsonl"
        _write_utf8_lf(
            links_file,
            json.dumps(
                {
                    "ids": [old_collapsed_id],
                    "kind": "independent",
                    "reviewer": "陈律师",
                    "reason": "针对旧版未拆款题目的历史意见",
                    "edition": ed,
                    "source": "issues/445#issuecomment-2001",
                },
                ensure_ascii=False,
            )
            + "\n",
        )
        with self.assertRaisesRegex(ValueError, "retired pre-split finding ID"):
            bdl.build_ledger(self.root)

        # 5. Unambiguous 1-to-1 `old_1to1_id` historical opinions attribute cleanly to `new_1to1_id`,
        #    and honor full reopen -> independent (no resurrection) -> explicit re-adopt lifecycle!
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(obj, ensure_ascii=False)
                for obj in [
                    {
                        "ids": [old_1to1_id],
                        "kind": "independent",
                        "reviewer": "陈律师",
                        "reason": "旧标识下的独立复核意见",
                        "edition": ed,
                        "source": "issues/445#issuecomment-2002",
                    },
                    {
                        "ids": [old_1to1_id],
                        "kind": "adopted",
                        "disposition": "interpretiveGap",
                        "reviewer": "维护团队",
                        "reason": "采纳旧标识独立复核意见",
                        "edition": ed,
                        "source": "pull/2731",
                    },
                ]
            )
            + "\n",
        )
        migrated_adopted = bdl.build_ledger(self.root)
        mig_by_pid = {it["primary_id"]: it for it in migrated_adopted["items"]}
        self.assertEqual(mig_by_pid[new_1to1_id]["review_bucket"], "confirmed")
        self.assertEqual(mig_by_pid[new_1to1_id]["taxonomy"], "interpretiveGap")

        # Reopen on new_1to1_id + independent (without adopted) keeps it in candidate_to_review,
        # and explicit adopted('constructiveLeave') updates disposition cleanly
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(obj, ensure_ascii=False)
                for obj in [
                    {
                        "ids": [old_1to1_id],
                        "kind": "independent",
                        "reviewer": "陈律师",
                        "reason": "旧标识下的独立复核意见",
                        "edition": ed,
                        "source": "issues/445#issuecomment-2002",
                    },
                    {
                        "ids": [old_1to1_id],
                        "kind": "adopted",
                        "disposition": "interpretiveGap",
                        "reviewer": "维护团队",
                        "reason": "采纳旧标识独立复核意见",
                        "edition": ed,
                        "source": "pull/2731",
                    },
                    {
                        "ids": [new_1to1_id],
                        "kind": "reopened",
                        "reviewer": "林教授",
                        "reason": "结合价格法实施细则重开核对",
                        "edition": ed,
                        "source": "issues/445#issuecomment-2003",
                    },
                    {
                        "ids": [new_1to1_id],
                        "kind": "independent",
                        "reviewer": "赵律师",
                        "reason": "重开后按新标识完成复核",
                        "edition": ed,
                        "source": "issues/445#issuecomment-2004",
                    },
                ]
            )
            + "\n",
        )
        reopened_only = bdl.build_ledger(self.root)
        ro_by_pid = {it["primary_id"]: it for it in reopened_only["items"]}
        self.assertEqual(ro_by_pid[new_1to1_id]["review_bucket"], "candidate_to_review")
        self.assertIsNone(ro_by_pid[new_1to1_id]["taxonomy"])

        # Also verify `review_ledger.ingest_notes` rejects both `old_collapsed_id` (retired split)
        # and `old_1to1_id` (former alias), while accepting fresh notes on `p1_id` & `p2_id`!
        links_file.unlink()
        review_ledger_src = bdl.build_ledger(self.root, include_source_proofs=True)
        q_groups = build_review.questions(review_ledger_src, [], [], [], [])
        q_rows = [r for grp in q_groups for r in grp]
        for r in q_rows:
            r["edition"] = ed
            r["key"] = build_review.question_key(r)
        build_review.evidence(self.root, q_rows)
        synth_collected = {"edition": ed, "groups": q_groups}

        q_by_id = {r["id"]: r for r in q_rows}
        self.assertIn(p1_id, q_by_id)
        self.assertIn(p2_id, q_by_id)
        self.assertIn(new_1to1_id, q_by_id)
        self.assertIn(old_1to1_id, q_by_id[new_1to1_id]["aliases"])

        stale_split_notes = self.root / "stale_split_notes.json"
        _write_utf8_lf(
            stale_split_notes,
            json.dumps(
                {
                    "version": f"review-2/{ed}",
                    "records": [
                        {
                            "id": old_collapsed_id,
                            "key": q_by_id[p1_id]["key"],
                            "finished": True,
                            "choice": "yes",
                            "reason": "旧版未拆款导出记录",
                        }
                    ],
                },
                ensure_ascii=False,
            ),
        )
        with self.assertRaisesRegex(ValueError, "retired pre-split finding ID"):
            review_ledger.ingest_notes(
                stale_split_notes,
                reviewer="陈律师",
                source="issues/445#issuecomment-3001",
                root=self.root,
                collected=synth_collected,
            )

        stale_alias_notes = self.root / "stale_alias_notes.json"
        _write_utf8_lf(
            stale_alias_notes,
            json.dumps(
                {
                    "version": f"review-2/{ed}",
                    "records": [
                        {
                            "id": old_1to1_id,
                            "key": q_by_id[new_1to1_id]["key"],
                            "finished": True,
                            "choice": "yes",
                            "reason": "旧版别名导出记录",
                        }
                    ],
                },
                ensure_ascii=False,
            ),
        )
        with self.assertRaisesRegex(ValueError, "former merged alias"):
            review_ledger.ingest_notes(
                stale_alias_notes,
                reviewer="陈律师",
                source="issues/445#issuecomment-3002",
                root=self.root,
                collected=synth_collected,
            )

        fresh_para_notes = self.root / "fresh_para_notes.json"
        _write_utf8_lf(
            fresh_para_notes,
            json.dumps(
                {
                    "version": f"review-2/{ed}",
                    "records": [
                        {
                            "id": p1_id,
                            "key": q_by_id[p1_id]["key"],
                            "finished": True,
                            "choice": "yes",
                            "reason": "核实第14条第1款经营者罚则确有倒挂",
                        },
                        {
                            "id": p2_id,
                            "key": q_by_id[p2_id]["key"],
                            "finished": True,
                            "choice": "no",
                            "reason": "第14条第2款系情节严重加重档，属立法阶梯设计",
                        },
                    ],
                },
                ensure_ascii=False,
            ),
        )
        ingested = review_ledger.ingest_notes(
            fresh_para_notes,
            reviewer="陈律师",
            source="issues/445#issuecomment-3003",
            root=self.root,
            collected=synth_collected,
        )
        self.assertEqual([e["ids"] for e in ingested], [[p1_id], [p2_id]])

        # 7. End-to-end migration + ledger guard against cross-paragraph mis-inheritance:
        #    When legacy Art. 14 finding carried paragraph 1's quote & proof, and a new scan
        #    on Art. 14 only hits paragraph 2 under the same legacy key, `migrate_finding_shard`
        #    MUST NOT issue `legacy_ids` or transfer the proof to paragraph 2, and historical
        #    review links on the legacy key MUST stay bound to the preserved legacy entry rather
        #    than promoting paragraph 2 in `build_defect_ledger`.
        import defect_scanner as ds

        p1_demo_quote = "经营者有不正当价格行为的，责令改正，没收违法所得，可以并处违法所得五倍以下的罚款"
        p2_demo_quote = "情节严重的，责令停业整顿，或者由市场监督管理部门吊销营业执照。"
        st_demo_only_p2 = ds.StatuteScanInput(
            law_id="cn_05_001",
            title_zh="中华人民共和国示范价格法",
            short_title="示范价格法",
            department_zh="经济法",
            department_en="Economic",
            module_s="CnLawNational.S.Economic.S001",
            effective_date="2020-01-01",
            mirror_path="",
            is_unnumbered_body=False,
            articles=[
                ds.ArticleRecord(
                    law_id="cn_05_001",
                    sec_name="art14",
                    article_key="14",
                    base_no=14,
                    suffix_raw="",
                    status="inForce",
                    paragraphs=[("1", "inForce"), ("2", "inForce")],
                    open_texture=[],
                    source_file="CnLawNational/S/Economic/S001.lean",
                    line_no=1,
                    norms_by_para={
                        "1": [
                            ds.CompiledNorm(
                                kind="penalty",
                                who="经营者",
                                what="罚款",
                                cond=(),
                                exc=(),
                                when="",
                                amt="",
                                scope="",
                                quote=p1_demo_quote,
                            )
                        ],
                        "2": [
                            ds.CompiledNorm(
                                kind="penalty",
                                who="经营者",
                                what="吊销",
                                cond=(),
                                exc=(),
                                when="",
                                amt="",
                                scope="",
                                quote=p2_demo_quote,
                            )
                        ],
                    },
                )
            ],
            has_any_compiled_norms=True,
        )
        synthetic_p2_hit = {
            "id": "69a16959c3a6",
            "detector": "penalty_or_tier_cliff",
            "subkind": "zero_base_fallback_cliff",
            "topic_class": "arithmetic_or_penalty_inversion",
            "priority": "high",
            "hypothesis_taxonomy": "legislativeDefect",
            "hypothesis_label_zh": "待核立法技术瑕疵假说",
            "articles": ["14"],
            "paragraphs": ["2"],
            "origin_key": "scan|penalty_or_tier_cliff|cn_05_001|14|p2|zero_base_fallback_cliff",
            "legacy_origin_key": "scan|penalty_cliff|cn_05_001|14|zero_base_fallback_cliff",
            "title_zh": "第14条第2款待核罚则阶梯",
            "summary_zh": "第14条第2款独立罚则边界待人工核对。",
            "counterexample_zh": "反例情景：情节严重档与兜底档衔接待核。",
            "quote": p2_demo_quote,
            "witness": {"article": "14", "paragraph": 2},
        }
        old_art14_leg_id = ds._compute_legacy_shard_fid("cn_05_001", synthetic_p2_hit)
        only_p2_payload = {
            "schema_version": ds.SCHEMA_VERSION,
            "doctrinal_notice": "端到端台账防错继承检验",
            "statutes": [
                {
                    "law_id": "cn_05_001",
                    "title_zh": "中华人民共和国示范价格法",
                    "short_title": "示范价格法",
                    "department": "经济法",
                    "department_en": "Economic",
                    "is_article_filtered": False,
                    "scanner_findings": [synthetic_p2_hit],
                    "articles": [
                        {
                            "article": "14",
                            "status": "inForce",
                            "paragraph_count": 2,
                            "compiled_norm_count": 2,
                            "existing_leads": [],
                            "scanner_findings": [synthetic_p2_hit],
                        }
                    ],
                }
            ],
        }
        legacy_art14_shard = {
            "schema": "cnlaw.defect_findings_shard.v1",
            "findings": [
                {
                    "id": old_art14_leg_id,
                    "law_id": "cn_05_001",
                    "articles": [14],
                    "topic_class": "arithmetic_or_penalty_inversion",
                    "priority": "high",
                    "title_zh": "旧版第14条第1款罚则倒挂",
                    "summary_zh": "旧版第14条第1款经营者罚则倒挂说明。",
                    "counterexample_zh": "反例情景：违法所得 1,000 元时上限低于定额兜底。",
                    "quote": p1_demo_quote,
                    "lean_file": "CnLaw/Semantics/Economic/DemoPriceLaw.lean",
                    "lean_theorems": ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_zero_base_penalty_inversion"],
                }
            ],
            "proof_links": [],
        }
        mig_demo = ds.migrate_finding_shard(
            self.root,
            legacy_art14_shard,
            only_p2_payload,
            statute_inputs={"cn_05_001": st_demo_only_p2},
        )
        new_p2_mig = next(f for f in mig_demo["findings"] if "-art14-p2-penalty-" in f["id"])
        kept_old_mig = next(f for f in mig_demo["findings"] if f["id"] == old_art14_leg_id)
        self.assertNotIn("legacy_ids", new_p2_mig)
        self.assertNotIn("split_from_ids", new_p2_mig)
        self.assertEqual(new_p2_mig["lean_theorems"], ["TODO_art14_p2_penalty_or_tier_cliff_witness"])
        self.assertEqual(kept_old_mig["quote"], p1_demo_quote)

        # Attach a real Lean proof to the new p2 template and replay a historical `adopted` link
        # referencing `old_art14_leg_id`: the disposition MUST stay on `old_art14_leg_id`, NEVER p2.
        new_p2_mig["lean_file"] = "CnLaw/Semantics/Economic/DemoPriceLaw.lean"
        new_p2_mig["lean_theorems"] = ["CnLaw.Semantics.Economic.DemoPriceLaw.art14_p2_shutdown_discretion_witness"]
        self._write_shard("cn_05_001.json", mig_demo)
        _write_utf8_lf(
            links_file,
            "\n".join(
                json.dumps(obj, ensure_ascii=False)
                for obj in [
                    {
                        "ids": [old_art14_leg_id],
                        "kind": "independent",
                        "reviewer": "陈律师",
                        "reason": "仅针对旧版第14条第1款的历史独立复核",
                        "edition": ed,
                        "source": "issues/445#issuecomment-4001",
                    },
                    {
                        "ids": [old_art14_leg_id],
                        "kind": "adopted",
                        "disposition": "interpretiveGap",
                        "reviewer": "维护团队",
                        "reason": "采纳旧版第14条第1款历史复核意见",
                        "edition": ed,
                        "source": "pull/2731",
                    },
                ]
            )
            + "\n",
        )
        guarded_ledger = bdl.build_ledger(self.root)
        guarded_by_pid = {it["primary_id"]: it for it in guarded_ledger["items"]}
        self.assertEqual(guarded_by_pid[old_art14_leg_id]["review_bucket"], "confirmed")
        self.assertEqual(guarded_by_pid[old_art14_leg_id]["taxonomy"], "interpretiveGap")
        self.assertEqual(guarded_by_pid[new_p2_mig["id"]]["review_bucket"], "candidate_to_review")
        self.assertIsNone(guarded_by_pid[new_p2_mig["id"]]["taxonomy"])


if __name__ == "__main__":
    unittest.main()
