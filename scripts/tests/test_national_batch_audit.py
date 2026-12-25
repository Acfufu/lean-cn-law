"""Unit tests for scripts/national_batch_audit.py anti-FP filters and detectors."""

from __future__ import annotations

import pathlib
import sys
import unittest
from itertools import permutations
from unittest.mock import patch

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import national_batch_audit as nba  # noqa: E402
from parsers import Article, Paragraph  # noqa: E402


def _make_statute(short: str, texts: dict[int, str], dept: str = "民法商法") -> nba.StatuteRecord:
    arts = {
        n: Article(
            law_id=short,
            article_no=n,
            header_raw=f"第{n}条",
            paragraphs=[Paragraph(para_no=1, text=t, line_no=1)],
            open_texture=[],
            source_file=f"法律/{short}/第{n:03d}条.md",
            line_no=1,
        )
        for n, t in texts.items()
    }
    return nba.StatuteRecord(
        serial=1,
        department=dept,
        title=f"中华人民共和国{short}",
        short_title=short,
        mirror_path=f"法律/{short}",
        catalog_effective="2025-01-01",
        catalog_repeal="",
        mirror_effective="2025-01-01",
        date_source="readme",
        repealed_in_mirror=False,
        sha256="0" * 64,
        articles=arts,
    )


class DefinitionAuditTests(unittest.TestCase):
    def test_full_body_comparison_for_paragraphs_and_items(self) -> None:
        prefix = "共同" * 120
        for item in (False, True):
            for other, divergent in (
                (prefix + "乙。", True),
                ("共　同 " + prefix[2:] + "甲。", False),
                (prefix + "甲", True),  # Punctuation remains significant.
            ):
                with self.subTest(item=item, divergent=divergent, ending=other[-2:]):
                    laws = []
                    for name, body in (("甲法", prefix + "甲。"), ("乙法", other)):
                        text = f"本法所称“样本”，是指{body}"
                        law = _make_statute(name, {1: "定义如下。" if item else text})
                        if item:
                            law.articles[1].paragraphs[0].items.append(f"（一）样本，是指{body}")
                        laws.append(law)
                    rows, stats = nba.audit_statutes(laws)
                    hits = [r for r in rows if r["kind"] == "conflictingDefinition"]
                    self.assertEqual(stats["total_definitions_extracted"], 2)
                    self.assertEqual(stats["cross_statute_divergent_terms"], int(divergent))
                    self.assertEqual(len(hits), int(divergent))
                    if divergent:
                        suffix = "第1条第1款" + ("项" if item else "")
                        self.assertEqual(hits[0]["citation"], "《甲法》" + suffix)
                        self.assertEqual(hits[0]["target_citation"], "《乙法》" + suffix)
                        self.assertEqual(hits[0]["words"], "「样本」(甲法)：" + prefix[:120])
                        self.assertEqual(hits[0]["id"], nba.stable_fault_id("def-conflict:样本"))

    def test_first_divergent_pair_in_scan_order(self) -> None:
        for bodies in (
            {"甲法": ["红", "蓝"], "乙法": ["红"]},
            {"甲法": ["红色", "蓝色"], "乙法": ["红 色"], "丙法": ["绿色"]},
            {"甲法": ["红"], "乙法": ["红"], "丙法": ["蓝"]},
        ):
            for order in permutations(bodies):
                with self.subTest(bodies=bodies, order=order):
                    laws = [_make_statute(name, {
                        n: f"本法所称样本，是指{body}。" for n, body in enumerate(bodies[name], 1)
                    }, dept=name + "部门") for name in order]
                    entries = [(law, n, body) for law in laws
                               for n, body in enumerate(bodies[law.short_title], 1)]
                    # Independent reference: first qualifying pair in nested-loop order.
                    (left, i, text), (right, j, _) = next(
                        (a, b) for pos, a in enumerate(entries) for b in entries[pos + 1:]
                        if a[0] is not b[0] and "".join(a[2].split()) != "".join(b[2].split())
                    )
                    rows, stats = nba.audit_statutes(laws)
                    hit, = [r for r in rows if r["kind"] == "conflictingDefinition"]
                    self.assertEqual(stats["cross_statute_divergent_terms"], 1)
                    self.assertEqual(hit["citation"], f"《{left.short_title}》第{i}条第1款")
                    self.assertEqual(hit["target_citation"], f"《{right.short_title}》第{j}条第1款")
                    self.assertEqual(hit["source_file"], left.articles[i].source_file)
                    self.assertEqual(hit["department"], left.department)
                    self.assertEqual(hit["words"], f"「样本」({left.short_title})：{text}。")
                    self.assertEqual(hit["basis"], "mechanical")
                    self.assertEqual(hit["id"], nba.stable_fault_id("def-conflict:样本"))

    def test_same_statute_or_different_terms_do_not_form_a_pair(self) -> None:
        rows, stats = nba.audit_statutes([
            _make_statute("甲法", {1: "本法所称样本，是指红。", 2: "本法所称样本，是指蓝。"}),
            _make_statute("乙法", {1: "本法所称标本，是指绿。"}),
        ])
        self.assertEqual(stats["total_definitions_extracted"], 3)
        self.assertEqual(stats["cross_statute_divergent_terms"], 0)
        self.assertFalse(any(r["kind"] == "conflictingDefinition" for r in rows))


class NationalBatchAuditTests(unittest.TestCase):
    def test_repeal_clause_and_labor_contract_law_not_false_positives(self) -> None:
        s = _make_statute(
            "测试法",
            {
                1: "本法自2021年1月1日起施行。《中华人民共和国合同法》同时废止。",
                2: "用人单位应当依照劳动合同法第四十六条履行义务。",
                3: "本法施行前依照《中华人民共和国继承法》订立的协议继续有效。",
                4: "依据香港法例《婚姻法律程序与财产条例》作出的命令。",
            },
        )
        faults, stats = nba.audit_statutes([s])
        self.assertEqual([f for f in faults if f["kind"] == "refToInactive"], [])
        self.assertGreaterEqual(stats["filter_stats"].get("repeal_declaration_filtered", 0), 1)
        self.assertGreaterEqual(stats["filter_stats"].get("transitional_ref_filtered", 0), 1)

    def test_live_repealed_citation_and_mixed_parens_coalesced(self) -> None:
        s = _make_statute(
            "示例法",
            {
                1: "政府采购合同适用合同法。",
                2: "（一)违反本法第九十九条规定的，由工商行政管理部门处罚。",
            },
        )
        faults, _ = nba.audit_statutes([s])
        kinds = [f["kind"] for f in faults]
        self.assertEqual(kinds.count("refToInactive"), 1)
        self.assertEqual(kinds.count("punctuation"), 1)  # coalesced, not double-counted
        self.assertEqual(kinds.count("danglingRef"), 1)
        self.assertEqual(kinds.count("staleName"), 1)

    def test_cli_rejects_proved_rows_missing_from_generated_certificate(self) -> None:
        for texts, proof_type in (
            ({1: "本条第二款。"}, "dangling_para"),
            ({3: "示例。"}, "start_gap"),
        ):
            statute = _make_statute("示例法", texts)
            (row,), _ = nba.audit_statutes([statute])
            self.assertEqual(row["proof_meta"]["type"], proof_type)
            self.assertEqual(row["basis"], "proved")
            with (
                self.subTest(proof_type=proof_type),
                patch.object(sys, "argv", ["national_batch_audit.py", "--mirror", "unused"]),
                patch.object(nba, "load_national_310", return_value=([statute], [])),
                patch.object(nba, "run_seeded_mutation_benchmark", return_value={}),
                patch("builtins.print") as output,
            ):
                with self.assertRaisesRegex(ValueError, row["id"]):
                    nba.main()
                output.assert_not_called()

    def test_certificate_covers_normal_dangling_article_and_internal_gap(self) -> None:
        statute = _make_statute("示例法", {1: "依照本法第九十九条。", 3: "示例。"})
        rows, stats = nba.audit_statutes([statute])
        self.assertEqual({row["proof_meta"]["type"] for row in rows}, {"dangling_art", "gap"})
        coverage = nba.static_witness_ids(nba.generate_lean_certificate([statute], rows, stats))
        for row in rows:
            self.assertEqual(row["basis"], "proved")
            self.assertIn(row["id"], coverage[row["kind"]])

    def test_stale_institution_boundary_guards_and_eco_repeals(self) -> None:
        self.assertIn("清洁生产促进法", nba.REPEALED_STATUTES)
        self.assertIn("放射性污染防治法", nba.REPEALED_STATUTES)
        # Current 2026 wording must NOT trigger abolished ministry "环境保护部"
        self.assertIsNone(nba.match_stale_institution("军队生态环境保护部门依法负责军队生态环境保护工作。"))
        self.assertIsNone(nba.match_stale_institution("县级以上地方人民政府环境保护部门负责监督管理。"))
        # Genuine abolished ministry reference MUST still trigger
        hit = nba.match_stale_institution("环境保护部会同国务院有关部门制定国家标准。")
        self.assertIsNotNone(hit)
        assert hit is not None
        self.assertEqual(hit[0], "环境保护部")


class MutationBenchmarkTests(unittest.TestCase):
    def setUp(self) -> None:
        self.laws = [
            _make_statute(f"测试法{i}", dict.fromkeys(range(1, 21), "示例。"))
            for i in range(50)
        ]

    def test_fifty_findings_in_one_statute_only_match_one_seed(self) -> None:
        # Keep one genuine hit and 49 different dangling targets at the same location.
        law = self.laws[0]
        para = law.articles[6].paragraphs[0]
        para.text = "本法第9999条。" + "".join(f"本法第{i}条。" for i in range(100, 149))
        rows, _ = nba.audit_statutes([law])
        self.assertEqual(len(rows), 50)
        para.text = "示例。"
        with patch.object(nba, "audit_statutes", side_effect=[([], {}), (rows, {})]):
            result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["by_kind"]["danglingRef"], {"seeded": 50, "caught": 1, "recall": 0.02})
        self.assertEqual(result["total_caught"], 1)

    def test_duplicate_and_mislocated_findings(self) -> None:
        law = self.laws[0]
        para = law.articles[8].paragraphs[0]
        para.text = "由工商行政管理部门依法查处。"
        (hit,), _ = nba.audit_statutes([law])
        para.text = "示例。"
        for field in ("statute", "short_title", "source_file", "line", "citation", "kind", "id"):
            with self.subTest(field=field):
                wrong = dict(hit, **{field: 2 if field == "line" else "other"})
                with patch.object(nba, "audit_statutes", side_effect=[([], {}), ([wrong], {})]):
                    self.assertEqual(nba.run_seeded_mutation_benchmark(self.laws)["total_caught"], 0)
        with patch.object(nba, "audit_statutes", side_effect=[([], {}), ([hit, hit], {})]):
            self.assertEqual(nba.run_seeded_mutation_benchmark(self.laws)["total_caught"], 1)

    def test_baseline_and_collateral_dangling_reference(self) -> None:
        # Removing article 10 introduces a new fault, but the seeded target already existed.
        self.laws[0].articles[6].paragraphs[0].text = "本法第9999条。本法第十条。"
        result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["by_kind"]["danglingRef"]["caught"], 49)
        self.assertEqual(result["total_caught"], 249)

    def test_skipped_seeds_and_zero_denominator(self) -> None:
        for law in self.laws:
            del law.articles[10]
            law.articles.update(_make_statute(law.short_title, {21: "示例。"}).articles)
        self.laws[0].articles[6].paragraphs.clear()
        result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["by_kind"]["designationGap"], {"seeded": 0, "caught": 0, "recall": 0.0})
        self.assertEqual(result["total_seeded"], 198)
        self.assertEqual(result["total_caught"], 198)

    def test_mixed_parentheses_are_a_single_hit(self) -> None:
        # A bare ASCII list marker is ignored until the injected full-width opener.
        self.laws[0].articles[7].paragraphs[0].text = "1)示例。"
        result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["by_kind"]["punctuation"]["caught"], 50)

    def test_shared_short_title_does_not_overwrite_first_source(self) -> None:
        # The scanner emits only the first row for each shared stable ID.
        self.laws[1].short_title = self.laws[0].short_title
        result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["total_seeded"], 250)
        self.assertEqual(result["total_caught"], 245)

    def test_deleted_target_and_existing_article_9999_are_skipped(self) -> None:
        self.laws[0] = _make_statute("稀疏法", dict.fromkeys(range(5, 25), "示例。"))
        self.laws[1].articles.update(_make_statute(self.laws[1].short_title, {9999: "示例。"}).articles)
        result = nba.run_seeded_mutation_benchmark(self.laws)
        self.assertEqual(result["by_kind"]["refToInactive"]["seeded"], 49)
        self.assertEqual(result["by_kind"]["danglingRef"]["seeded"], 48)
        self.assertEqual(result["total_seeded"], 247)
        self.assertEqual(result["total_caught"], 247)

    def test_real_scanner_full_recall_and_input_unchanged(self) -> None:
        expected = {"seeded": 50, "caught": 50, "recall": 1.0}
        kinds = ("refToInactive", "danglingRef", "designationGap", "punctuation", "staleName")
        self.assertEqual(nba.run_seeded_mutation_benchmark(self.laws), {
            "total_seeded": 250,
            "total_caught": 250,
            "overall_recall": 1.0,
            "by_kind": dict.fromkeys(kinds, expected),
        })
        for law in self.laws:
            self.assertIn(10, law.articles)
            for i in (6, 7, 8):
                self.assertEqual(law.articles[i].full_text, "示例。")


if __name__ == "__main__":
    unittest.main()
