"""Draft preflight regressions, including complete offline reconstruction of both demos."""

import importlib.util
import io
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import draft_stress as d
import edition_links as ed
from draft_schedule import analyze_schedule


def tier(a=0, b=None, slope=1, offset=0, divisor=1):
    return dict(first=a, stop=b, slope=slope, offset=offset, divisor=divisor)


class TextTests(unittest.TestCase):
    def test_markdown_insertion_and_moves(self):
        old = d.articles("## 第一条\n原文\n\n第三条 新条")
        new = d.articles("第一条 （删去）\n第一条之一 原文\n第二条 新条")
        diff = d.change_set(old, new)
        self.assertEqual(diff["1"]["identical_text_at"], "1-1")
        self.assertEqual(diff["1"]["kind"], "deletion_marker")
        self.assertEqual(diff["3"]["kind"], "missing")
        self.assertEqual(diff["3"]["identical_text_at"], "2")
        self.assertEqual(d.number("第一〇二条之三"), "102-3")

    def test_ambiguous_or_missing_numbers(self):
        for text in ("", "未编号", "第一条", "第一条 A\n第1条 B", "第零条 A", "第一条之零 A", "第一条无空格"):
            with self.subTest(text=text), self.assertRaises(ValueError):
                d.articles(text)

    def test_explicit_references_and_tombstones(self):
        refs = [{"target_article": "1-1", "source_type": "judicial"},
                {"target_article": None, "source_type": "law"},
                {"target_article": "2", "source_type": "regulation"}]
        actual = d.analyze("测试", "第一条之一 原文\n第二条 见本法第一条之一。",
                           "第一条之一 （删去）\n第二条 见本法第一条之一。", refs)
        self.assertEqual([r["effect"] for r in actual["impacted"]], ["deletion_marker", "title_only", "deletion_marker"])
        self.assertEqual(actual["impacted"][-1]["source_type"], "internal")

    def test_internal_chain_preserves_the_full_citation_and_target(self):
        citation = "本法第一条第二款第（一）项、第三条之一以及第4条"
        base = "第一条 甲。\n第三条之一 乙。\n第四条 丙。\n第五条 见" + citation + "。"
        draft = base.replace("乙。", "丁。").replace("丙。", "（删去）")
        hits = d.analyze("测试", base, draft, [])["impacted"]
        self.assertEqual([(r["target_article"], r["effect"]) for r in hits],
                         [("3-1", "edited"), ("4", "deletion_marker")])
        for row in hits:
            self.assertEqual((row["source_article"], row["source_type"], row["quote"]),
                             ("5", "internal", citation))

    def test_internal_range_uses_known_numbers_from_both_versions(self):
        base = "第二条 首。\n第三条 旧。\n第十条 尾。\n第十一条 适用本条例第二条至第十条。"
        draft = base.replace("第三条 旧。", "第二条之一 新。")
        result = d.analyze("测试", base, draft, [])
        self.assertEqual([(r["target_article"], r["effect"], r["basis"]) for r in result["impacted"]],
                         [("2-1", "added", "range"), ("3", "missing", "range")])
        rendered = d.report(dict(result, sha256={}, z3_version="test", claims=0))
        self.assertEqual(rendered.count("区间候选"), 2)

    def test_internal_ranges_do_not_infer_unstated_targets(self):
        for text, expected in (
            ("本法第三条", ["3"]),
            ("本办法第十条至第一条", []),  # reversed
            ("本办法第十条至第三条", ["3"]),
            ("本规定第一条到第九条", ["9"]),  # unknown endpoint
            ("本法第一条、三条", []),  # omitted 第
            ("本法第一、三条", []),  # omitted 条
            ("本法第一条至十条", []),
            ("本法第一条、第三款、第四项", []),
            ("本法第一条。《其他法》第三条", []),
            ("本法第一条、本法第三条", ["3"]),
            ("本法第一条、第三条至第十条", ["3"]),
        ):
            with self.subTest(text=text):
                base = "第一条 首。\n第三条 旧。\n第十条 尾。\n第十一条 见" + text + "。"
                hits = d.analyze("测试", base, base.replace("旧。", "新。"), [])["impacted"]
                self.assertEqual([r["target_article"] for r in hits], expected)

    def test_real_historical_reference_keeps_printed_number(self):
        refs = d.external("《中华人民共和国民事诉讼法》")
        linked = [r for r in refs if r.get("printed_article") == "209" and r.get("aligned_article") == "220"]
        self.assertEqual({(r["basis"], r["target_article"]) for r in linked},
                         {("historical_number_only", "209"), ("historical_text_match", "220")})
        actual = d.analyze("测试", "第二百二十条 原文", "第二百二十条 新稿", linked)
        self.assertTrue(actual["impacted"])
        self.assertTrue(all(r["basis"] == "historical_text_match" for r in actual["impacted"]))

    def test_real_351_reference_retains_both_locations_and_source(self):
        with patch("draft_references.incoming", return_value=[]):
            refs = d.external("民事诉讼法")
        linked = [r for r in refs if r["source_article"].endswith("/第351条.md")
                  and r["printed_article"] == "201"]
        self.assertEqual(len(linked), 2)
        self.assertEqual({(r["basis"], r["target_article"]) for r in linked},
                         {("historical_number_only", "201"), ("historical_text_match", "205")})
        sources = ed.jl.read_rows(ed.jl.SOURCES)
        hit = next(h for h in ed.jl.read_rows(ed.jl.CITATIONS)
                   if h.get("article") == 201 and h["target"] == "cn_09_003"
                   and h["file"] == "第351条.md" and sources[h["source"]]["tip"])
        expected = ed.jl.expand(hit, sources[hit["source"]])
        for row in linked:
            self.assertEqual((row["printed_article"], row["aligned_article"], row["edition_status"]),
                             ("201", "205", "renumbered"))
            for key, original in (("source_article", "source_path"), ("source_url", "url"),
                                  ("source_line", "source_line"), ("quote", "quote"),
                                  ("source_title", "source_title"), ("event_date", "event_date")):
                self.assertEqual(row[key], expected[original])
        # Synthetic draft bodies, with the real retained citation as the input evidence.
        actual = d.analyze("测试", "第二百零五条 原文", "第二百零五条 新稿", linked)
        self.assertEqual([(r["basis"], r["target_article"]) for r in actual["impacted"]],
                         [("historical_text_match", "205")])
        rendered = d.report(dict(actual, sha256={}, z3_version="not run", claims=0))
        self.assertIn("原引第 201 条", rendered)
        self.assertIn("→ 205", rendered)
        self.assertIn(expected["url"], rendered)

    def test_unaligned_references_do_not_suggest_a_location(self):
        for title, outcome in (("刑事诉讼法", "no_window"), ("民事诉讼法", "text_changed")):
            with self.subTest(outcome=outcome), patch("draft_references.incoming", return_value=[]):
                refs = [r for r in d.external(title) if r["edition_status"] == outcome]
                self.assertTrue(refs)
                self.assertTrue(all(r["aligned_article"] is None and r["basis"] == "explicit"
                                    and r["printed_article"] == r["target_article"] for r in refs))

    def test_no_window_forgery_is_rejected_before_draft_display(self):
        rows = ed.jl.read_rows(ed.OUT)
        row = next(r for r in rows if r["law_id"] == "cn_09_001" and r["original"] == [149, 0]
                   and r["outcome"] == "no_window")
        row["current"] = [205, 0]
        with TemporaryDirectory() as tmp:
            out = Path(tmp) / "alignments.jsonl"
            out.write_bytes(ed.jl.jsonl(rows).encode("utf-8"))
            with patch.object(ed, "OUT", out), patch("draft_references.incoming", return_value=[]):
                with self.assertRaisesRegex(ValueError, "no_window"):
                    d.external("刑事诉讼法")

    def test_reject_truncated_compounds_and_expiry(self):
        for text in ("1年6个月以上", "不超过1年6个月", "不低于1元5分", "届满三日后", "期满两年",
                     "不超过一年半", "一年又三个月以内", "1年 6个月以下", "不得少于三元零五角"):
            self.assertEqual(d.extract(text), [], text)
        for text in ("1年6个月以上", "不低于1元5分"):
            self.assertFalse(d.fragments(text))
        self.assertEqual([b["value"] for b in d.extract("每人五百元以上二千元以下")], [50000, 200000])

    def test_grouped_numbers_and_fractional_fen(self):
        for text in ("1,000元以上", "1，000元以上", "1.001元以上", "不超过10元以上"):
            self.assertFalse(d.fragments(text))
        self.assertEqual(d.extract("注册资本不得少于人民币1.25元")[0]["value"], 125)
        self.assertEqual(d.extract("不得低于十人")[0]["op"], "ge")

    def test_age_branches_and_exact_basis_points(self):
        pairs = [("年满16周岁", "ge", 16, "岁"), ("满十八岁", "ge", 18, "岁"),
                 ("未满16周岁", "lt", 16, "岁"), ("不满十八岁", "lt", 18, "岁"),
                 ("已满十六周岁以上", "ge", 16, "岁"), ("百分之五十以上", "ge", 5000, "基点"),
                 ("不超过百分之三点五", "le", 350, "基点"), ("超过1.25%", "gt", 125, "基点"),
                 ("千分之三以下", "le", 30, "基点"), ("万分之五以上", "ge", 5, "基点")]
        for text, op, value, unit in pairs:
            self.assertEqual([(a["op"], a["value"], a["unit"]) for a in d.extract(text)],
                             [(op, value, unit)], text)
        self.assertEqual(d.extract("0.001%以上"), [])

    def test_bad_schedule_shapes(self):
        with self.assertRaises(ValueError):
            d.main(["--schedule", str(ROOT / "corpus/manifest.json"), "--out", "tmp"])
        with self.assertRaises(ValueError):
            json.loads('{"unit":1,"unit":2}', object_pairs_hook=d.unique_keys)


@unittest.skipUnless(importlib.util.find_spec("z3"), "install scripts/search-requirements.txt")
class SolverTests(unittest.TestCase):
    def test_parsed_full_demos(self):
        out, corpus = ROOT / "results/draft_labor", ROOT / "corpus"
        d.main(["--before", str(corpus / "labor_contract_law_2007.md"), "--after", str(corpus / "labor_contract_law.md"),
                "--title", "中华人民共和国劳动合同法", "--out", str(out),
                "--report", str(ROOT / "docs/reports/draft-labor.md"),
                "--replay", str(ROOT / "tests/fixtures/draft-labor/Replay.lean"), "--check"])
        obj = json.loads((out / "result.json").read_bytes())
        self.assertEqual(set(obj["changes"]), {"57", "63", "66", "92"})
        named = [r for r in obj["impacted"] if r["source_type"] == "judicial" and r["basis"] == "named_only"]
        self.assertEqual(len(named), 7)
        self.assertTrue(all(r["target_article"] is None and r["effect"] == "title_only" for r in named))
        self.assertEqual([(c["first"], c["stop"]) for c in obj["comparisons"]],
                         [(50000000, 200000000), (100000, 500000), (500001, 1000001)])
        d.main(["--schedule", str(ROOT / "scripts/tests/fixtures/draft_schedule.json"),
                "--out", str(ROOT / "results/draft_schedule"),
                "--report", str(ROOT / "docs/reports/draft-schedule.md"),
                "--replay", str(ROOT / "tests/fixtures/draft-schedule/Replay.lean"), "--check"])

    def test_migrated_output_paths_cannot_clobber_each_other_or_inputs(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / "schedule.json"
            original = (ROOT / "scripts/tests/fixtures/draft_schedule.json").read_bytes()
            source.write_bytes(original)
            alias = root / "alias"
            alias.hardlink_to(source)
            out = root / "out"
            result = out / "result.json"
            args = ["--schedule", str(source), "--out", str(out)]
            for report, replay in (
                (result, root / "proof"),
                (root / "report", result),
                (root / "same", root / "same"),
                (root / "out" / ".." / "same", root / "same"),
                (alias, root / "proof"),
                (root / "report", source),
                (result / "report", root / "proof"),
            ):
                for mode in ([], ["--check"]):
                    with self.subTest(report=report, replay=replay, mode=mode):
                        with patch("sys.stderr", new_callable=io.StringIO) as err:
                            with self.assertRaises(SystemExit) as exc:
                                d.main(args + ["--report", str(report), "--replay", str(replay)] + mode)
                        self.assertEqual(exc.exception.code, 2)
                        self.assertIn("unsafe output path", err.getvalue())
                        self.assertEqual(source.read_bytes(), original)
                        self.assertEqual(set(root.iterdir()), {source, alias})

    @unittest.skipUnless(sys.platform == "darwin", "macOS output names")
    def test_migrated_output_case_alias_before_creation(self):
        with TemporaryDirectory() as tmp:
            out = Path(tmp) / "new"
            with patch("sys.stderr", new_callable=io.StringIO), self.assertRaises(SystemExit):
                d.main(["--schedule", str(ROOT / "scripts/tests/fixtures/draft_schedule.json"),
                        "--out", str(out), "--report", str(out / "Result.JSON")])
            self.assertFalse(out.exists())

    def test_migrated_output_links_round_trip(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            report = root / "docs" / "report.md"
            args = ["--schedule", str(ROOT / "scripts/tests/fixtures/draft_schedule.json"),
                    "--out", str(root / "my data"), "--report", str(report),
                    "--replay", str(root / "proof#1" / "Replay.lean")]
            d.main(args)
            text = report.read_text(encoding="utf-8")
            self.assertIn("](../my%20data/result.json)", text)
            self.assertIn("](../proof%231/Replay.lean)", text)
            d.main(args + ["--check"])

    def test_unknown_is_not_silently_skipped(self):
        z3 = d.require_z3()
        with patch.object(z3.Optimize, "check", return_value=z3.unknown):
            with self.assertRaisesRegex(RuntimeError, "unknown"):
                analyze_schedule({"unit": "分", "before": [tier()], "after": [tier(slope=2)]})

    def test_strict_rewrite_and_empty_interval(self):
        data = d.analyze("测试", "第一条 金额不低于2元。", "第一条 金额超过2元。另处5元以上4元以下罚款。", [])
        self.assertEqual(data["comparisons"][0]["first"], 200)
        self.assertEqual(data["comparisons"][0]["stop"], 201)
        self.assertEqual(len(data["empty_intervals"]), 1)
        self.assertEqual(len(d.render(data)[1]), 2)

    def test_ambiguous_and_opposite_conditions(self):
        for old, new in [("金额超过1元。金额超过2元。", "金额超过3元。"),
                         ("金额超过1元。", "金额低于2元。"),
                         ("10日内答复。", "10个工作日内答复。")]:
            data = d.analyze("测试", "第一条 " + old, "第一条 " + new, [])
            self.assertFalse(data["comparisons"])
            self.assertTrue(data["unpaired"])

    def test_gap_overlap_and_unbounded_tail(self):
        result = analyze_schedule({"unit": "分", "before": [tier()], "after": [tier(1, 8), tier(7, 10)]})
        errors = result["after"]["partition_errors"]
        self.assertEqual([(e["kind"], e["first"], e["stop"]) for e in errors],
                         [("gap", 0, 1), ("overlap", 7, 8), ("gap", 10, None)])
        self.assertEqual(result["comparison"], "invalid_partition")
        self.assertIsNone(result["after"]["drops"])

    def test_piecewise_minimal_witness_and_rounding(self):
        result = analyze_schedule({"unit": "分", "before": [tier()],
                                   "after": [tier(100, None, 9, 0, 10), tier(0, 100)]})
        self.assertEqual(result["first_difference"]["x"], 100)
        self.assertEqual(result["after"]["drops"][0]["x"], 99)
        result = analyze_schedule({"unit": "分", "before": [tier(slope=-1, offset=7, divisor=5)], "after": [tier()]})
        self.assertEqual(result["before"]["drops"][0]["x"], 2)
        result = analyze_schedule({"unit": "分", "before": [tier()], "after": [tier(slope=5, divisor=5)]})
        self.assertEqual(result["comparison"], "equal")

    def test_reject_empty_tiers_and_inexact_input(self):
        for rows in ([], [tier(True)], [tier(offset=1.0)], [tier(divisor=0)], [tier(1, 1)]):
            with self.assertRaises(ValueError):
                analyze_schedule({"unit": "分", "before": [tier()], "after": rows})
