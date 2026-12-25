"""Unit tests for M3.4 Deterministic Z3 National Numeric & Boundary Sweep Engine."""

from __future__ import annotations

import importlib.util
import json
import sys
import unittest
from fractions import Fraction
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import national_z3_sweep as z3s  # noqa: E402

HAS_Z3 = importlib.util.find_spec("z3") is not None


class PureParserAndArtifactTests(unittest.TestCase):
    """Tests that run unconditionally (with or without z3-solver installed)."""

    def test_personal_fine_stays_with_its_actor(self) -> None:
        # Synthetic controls: a unit fine can also be the basis of a personal fine.
        for clause in (
            "主要负责人处罚款",
            "主管人员没收违法所得，并处不少于五万元的罚款",
            "主管人员处五日以上十日以下拘留，并处不少于五万元的罚款",
            "主管人员给予记过处分，并处不少于五万元的罚款",
            "直接责任人予以罚款",
            "主管人员，情节严重的，处不少于五万元的罚款",
            "直接责任人员处罚金",
            "主管人员处以不少于50,000元的罚款",
            "主管人员处以警告并处不少于五万元的罚款",
            "主管人员依法处以警告或者五万元以下罚款",
            "主管人员可以处以警告并处罚款",
            "主管人员处与违法所得相对应且不少于五万元的罚款",
            "其他责任人员处对单位罚款数额百分之五以上百分之十以下的罚款",
            "直接责任人员处单位罚款数额百分之五的罚款",
            "直接责任人员可以处上一年度从本企业事业单位取得收入百分之五十以下的罚款",
        ):
            with self.subTest(clause=clause):
                self.assertIsNotNone(z3s.PERSONAL_FINE_RE.fullmatch(clause))
        for clause in (
            "主要负责人处罚均不免除对单位罚款",
            "主要负责人处罚不影响罚款",
            "主管人员处以警告不影响对该单位的罚款",
            "主管人员处以警告不影响单位罚款",
            "主管人员处以警告不影响单位应缴罚款",
            "主要负责人处分不影响单位应缴罚款",
            "主管人员处以警告或者通报批评不影响单位应缴罚款",
            "主要负责人处以行政拘留不影响该单位应缴罚款",
        ):
            with self.subTest(clause=clause):
                self.assertIsNone(z3s.PERSONAL_FINE_RE.search(clause))
        personal = "对个人处每平方米二元以下的罚款"
        match = z3s.PERSONAL_FINE_RE.search(personal + "、对单位处每平方米十元以下的罚款")
        self.assertIsNotNone(match)
        self.assertEqual(match.group(), personal)

    def test_strict_low_amount_matches_whole_operator_and_preserves_groups(self) -> None:
        for prefix in ("不足", "不满", "低于", "未达到"):
            with self.subTest(prefix=prefix):
                text = f"违法所得{prefix}五万元的"
                match = z3s.STRICT_LOW_AMOUNT_RE.search(text)
                self.assertIsNotNone(match)
                self.assertEqual(match.group(0), prefix + "五万元")
                self.assertEqual(z3s.parse_yuan_fen(*match.groups()), 5_000_000)
        for prefix in ("不低于", "不得低于", "未低于", "不少于", "不得少于"):
            with self.subTest(prefix=prefix):
                text = f"违法所得{prefix}五万元的"
                self.assertIsNone(z3s.STRICT_LOW_AMOUNT_RE.search(text))
                match = z3s.STRICT_LOW_AMOUNT_RE.search(text + "；货值不足一万元的")
                self.assertEqual(match.group(0), "不足一万元")

    def test_grouped_fines_preserve_exact_values_and_source_offsets(self) -> None:
        for extract, clause, bounds in (
            (z3s.extract_fixed_fines, "1,000.01元以上2,500元以下罚款", (100001, 250000)),
            (z3s.extract_fixed_fines, "1,234,567万元以下罚金", (0, 1234567000000)),
            (z3s.extract_prop_fines, "1,200%以上2,300%以下罚款", (12, 23)),
            (z3s.extract_prop_fines, "1,000.5倍以下罚款", (0, Fraction(2001, 2))),
        ):
            with self.subTest(clause=clause):
                self.assertEqual(extract("处" + clause + "。"), [(*bounds, 1, 1 + len(clause), clause)])
        self.assertIsNone(z3s.parse_yuan_fen("1,000.001", "元"))
        self.assertIsNone(z3s.parse_rate_token("1,23%"))

    def test_rejected_ranges_do_not_fabricate_suffix_fines(self) -> None:
        for extract, bad, good in (
            (z3s.extract_fixed_fines, "0.001元以上123元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "0.001元至 123元以下罚款", "1,200元以下罚款"),
            (z3s.extract_fixed_fines, "1,,234元以上2,500元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "1,,234元以上、2,500元以下罚款", "1,200元以下罚款"),
            (z3s.extract_fixed_fines, "0.001元至、 123元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "十,000元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "1, 234元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "0.001元以上，123元以下罚款", "五元以下罚款"),
            (z3s.extract_prop_fines, "1,,200%以下罚款", "五倍以下罚款"),
            (z3s.extract_prop_fines, "1,,234%以上2,500%以下罚款", "五倍以下罚款"),
            (z3s.extract_prop_fines, "1,,234%以上、2,500%以下罚款", "1,200%以下罚款"),
            (z3s.extract_fixed_fines, "12,34元以下罚款", "五元以下罚款"),
            (z3s.extract_fixed_fines, "1,00元以上123元以下罚款", "五元以下罚款"),
            (z3s.extract_prop_fines, "12,34倍以下罚款", "百分之十以下罚款"),
            (z3s.extract_prop_fines, "1,00%至 123%以下罚款", "五倍以下罚款"),
        ):
            with self.subTest(bad=bad):
                self.assertEqual(extract(bad), [])
                lo, hi, *_ = extract(good)[0]
                for sep in ("，另处", "，", "、"):
                    prefix = "处" + bad + sep
                    self.assertEqual(extract(prefix + good), [(lo, hi, len(prefix), len(prefix + good), good)])

    def test_class_a_inclusive_threshold_skips_unrepresentable_amounts(self) -> None:
        prefix = "处违法所得一倍以下罚款；"
        suffix = "处五元以下罚款。"
        for bad in ("1,000.001", "0.001", "在0.001", "在1,000.001", "1, 200", "在1,,200"):
            with self.subTest(bad=bad), patch.object(
                z3s, "z3_solve_penalty_inversion", return_value={"has_inversion": False}
            ) as solve:
                self.assertEqual(z3s.scan_class_a_sentence(prefix + bad + "元以下，" + suffix), ([], 0, 0))
                solve.assert_not_called()
            for good in ("1,500", "在1,500"):
                with self.subTest(bad=bad, good=good), patch.object(
                    z3s, "z3_solve_penalty_inversion", return_value={"has_inversion": False}
                ) as solve:
                    sent = prefix + bad + "元以下，" + good + "元以下，" + suffix
                    self.assertEqual(z3s.scan_class_a_sentence(sent), ([], 1, 0))
                    solve.assert_called_once_with(
                        mode="threshold_lt", threshold_fen=150100, fix_lo_fen=0, fix_hi_fen=500,
                        prop_lo=Fraction(0), prop_hi=Fraction(1),
                    )

    def test_class_a_inclusive_threshold_valid_candidate_priority(self) -> None:
        prefix = "处违法所得一倍以下罚款；"
        suffix = "处五元以下罚款。"
        for thresholds, expected in (
            ("1,500元以下，在2,000.01元以下，在3,000元以下，", 200101),
            ("在0元以下，在1,500元以下，", 100),
            ("0.001元以下，0元以下，1,500元以下，", 100),
            ("1,500.01元以下，2,000元以下，", 150101),
            ("在0.001元以下，1,500元以下，在2,000元以下，", 200100),
            ("不足800元的，在1,500元以下，", 80000),
        ):
            with self.subTest(thresholds=thresholds), patch.object(
                z3s, "z3_solve_penalty_inversion", return_value={"has_inversion": False}
            ) as solve:
                self.assertEqual(z3s.scan_class_a_sentence(prefix + thresholds + suffix), ([], 1, 0))
                solve.assert_called_once_with(
                    mode="threshold_lt", threshold_fen=expected, fix_lo_fen=0, fix_hi_fen=500,
                    prop_lo=Fraction(0), prop_hi=Fraction(1),
                )

    def test_class_a_inclusive_threshold_rejects_numeric_fragments(self) -> None:
        prefix = "处违法所得一倍以下罚款；"
        suffix = "处五元以下罚款。"
        for bad in ("1, 200", "1,,200", "十,200", "1,,234元以上、2,500"):
            with self.subTest(bad=bad), patch.object(
                z3s, "z3_solve_penalty_inversion", return_value={"has_inversion": False}
            ) as solve:
                self.assertEqual(z3s.scan_class_a_sentence(prefix + bad + "元以下，" + suffix), ([], 0, 0))
                solve.assert_not_called()
                self.assertEqual(
                    z3s.scan_class_a_sentence(prefix + bad + "元以下，1,500元以下，" + suffix), ([], 1, 0)
                )
                solve.assert_called_once_with(
                    mode="threshold_lt", threshold_fen=150100, fix_lo_fen=0, fix_hi_fen=500,
                    prop_lo=Fraction(0), prop_hi=Fraction(1),
                )
        for threshold in ("1,500", "在1,500"):
            with self.subTest(threshold=threshold), patch.object(
                z3s, "z3_solve_penalty_inversion", return_value={"has_inversion": False}
            ) as solve:
                self.assertEqual(z3s.scan_class_a_sentence(prefix + threshold + "元以下，" + suffix), ([], 1, 0))
                solve.assert_called_once_with(
                    mode="threshold_lt", threshold_fen=150100, fix_lo_fen=0, fix_hi_fen=500,
                    prop_lo=Fraction(0), prop_hi=Fraction(1),
                )

    def test_witness_amounts_never_round_through_binary_floats(self) -> None:
        self.assertEqual(z3s.format_yuan_zh(2**53 + 1), "90,071,992,547,409.93元")
        self.assertEqual(z3s.format_yuan_zh(-1), "-0.01元")
        self.assertEqual(z3s.format_frac_yuan_zh(Fraction(1000000)), "1万元")
        self.assertEqual(z3s.format_frac_yuan_zh(Fraction(1, 2)), "0.00元（精确值 1/200 元）")
        self.assertEqual(z3s.format_frac_yuan_zh(Fraction(199, 2)), "1.00元（精确值 199/200 元）")
        self.assertIsNone(z3s.parse_yuan_fen("1.005", "元"))

    def test_chinese_numeral_and_yuan_parsing(self) -> None:
        self.assertEqual(z3s.parse_cn_number("五"), Fraction(5))
        self.assertEqual(z3s.parse_cn_number("十五"), Fraction(15))
        self.assertEqual(z3s.parse_cn_number("两千"), Fraction(2000))
        self.assertEqual(z3s.parse_cn_number("二千"), Fraction(2000))
        self.assertEqual(z3s.parse_cn_number("六十五"), Fraction(65))
        self.assertEqual(z3s.parse_cn_number("一点五"), Fraction(3, 2))
        self.assertEqual(z3s.parse_yuan_fen("五", "万元"), 5_000_000)
        self.assertEqual(z3s.parse_yuan_fen("五千", "元"), 500_000)
        self.assertEqual(z3s.parse_yuan_fen("一", "亿元"), 10_000_000_000)
        self.assertIsNone(z3s.parse_cn_number("非数字"))

    def test_rate_and_fraction_parsing(self) -> None:
        self.assertEqual(z3s.parse_rate_token("五倍"), Fraction(5))
        self.assertEqual(z3s.parse_rate_token("百分之十"), Fraction(1, 10))
        self.assertEqual(z3s.parse_rate_token("百分之一"), Fraction(1, 100))
        self.assertEqual(z3s.parse_rate_token("千分之五"), Fraction(5, 1000))
        self.assertEqual(z3s.parse_fraction_groups("十", "一", None), Fraction(1, 10))
        self.assertEqual(z3s.parse_fraction_groups("五", "一", None), Fraction(1, 5))
        self.assertEqual(z3s.parse_fraction_groups(None, None, "一"), Fraction(1))

    def test_canonical_id_is_deterministic_12_hex(self) -> None:
        a = z3s.canonical_finding_id("seed-1")
        b = z3s.canonical_finding_id("seed-1")
        c = z3s.canonical_finding_id("seed-2")
        self.assertEqual(a, b)
        self.assertNotEqual(a, c)
        self.assertEqual(len(a), 12)

    def test_committed_z3_outputs_valid_and_synced(self) -> None:
        errors = z3s.check_committed_outputs()
        self.assertEqual(errors, [], f"Committed M3.4 Z3 artifacts failed checks: {errors}")

        payload = json.loads(z3s.OUT_JSON.read_text(encoding="utf-8"))
        summary = payload["summary"]
        findings = payload["findings"]
        self.assertEqual(summary["live_statutes_scanned"], 300)
        self.assertEqual(summary["benchmark_recall"]["reproduced"], 5)
        self.assertEqual(summary["benchmark_recall"]["expected"], 5)
        self.assertGreaterEqual(summary["z3_only_missed_by_dual_llm"], 5)
        self.assertGreaterEqual(len(findings), 30)

        # Every Lean-proved finding must reference an existing declaration in the repo.
        for f in findings:
            if f["basis"] == "proved":
                self.assertTrue(f["lean_decl"], f"Missing lean_decl on proved finding {f['id']}")
                self.assertTrue(f["lean_file"], f"Missing lean_file on proved finding {f['id']}")
                lean_path = ROOT / f["lean_file"]
                self.assertTrue(lean_path.is_file(), f"Missing Lean file {f['lean_file']}")
                short_name = f["lean_decl"].split(".")[-1]
                self.assertIn(
                    f"theorem {short_name}",
                    lean_path.read_text(encoding="utf-8"),
                    f"Missing theorem {short_name} in {f['lean_file']}",
                )


@unittest.skipUnless(HAS_Z3, "install scripts/search-requirements.txt")
class Z3SolverEngineTests(unittest.TestCase):
    """Exact Z3 solver tests covering all 4 defect classes and anti-false-positive gates."""

    def test_class_a_negated_low_threshold_is_not_a_low_tier(self) -> None:
        # Synthetic monotone schedule: below 50,000 the cap is x; at/above it
        # the cap is 100,000. Matching inside the negation reverses these tiers.
        for prefix in ("不低于", "不得低于", "未低于", "不少于", "不得少于"):
            clauses = ("违法所得低于五万元的，处违法所得一倍以下罚款",
                       f"违法所得{prefix}五万元的，处十万元以下罚款")
            for order in (clauses, clauses[::-1]):
                with self.subTest(prefix=prefix, order=order):
                    # Unsupported direction is not a verified monotone result.
                    self.assertEqual(z3s.scan_class_a_sentence("；".join(order) + "。"), ([], 0, 0))

    def test_class_a_strict_low_thresholds_keep_inversions_and_monotone_controls(self) -> None:
        for prefix in ("不足", "不满", "低于", "未达到"):
            for cap, count in (("十万元", 1), ("一万元", 0)):
                with self.subTest(prefix=prefix, cap=cap):
                    sentence = (
                        "违法所得五万元以上的，处违法所得一倍以下罚款；"
                        f"违法所得{prefix}五万元的，处{cap}以下罚款。"
                    )
                    findings, monotone, clamped = z3s.scan_class_a_sentence(sentence)
                    self.assertEqual((len(findings), monotone, clamped), (count, 1 - count, 0))
                    if findings:
                        self.assertEqual(findings[0]["mode"], "threshold_lt")
                        self.assertEqual(findings[0]["z3"]["witness_x_fen"], 5_000_000)

    def test_class_a_own_threshold_uses_the_same_strict_vocabulary(self) -> None:
        for prefix in ("不足", "不满", "低于", "未达到"):
            with self.subTest(prefix=prefix):
                sentence = (
                    "处十万元以下罚款；情节严重的，处违法所得一倍以下罚款，"
                    f"违法所得{prefix}五万元的，处十万元以下罚款。"
                )
                findings, monotone, clamped = z3s.scan_class_a_sentence(sentence)
                # The severe branch has its own fixed fallback; do not also
                # compare the unconstrained proportional fine to the first tier.
                self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                self.assertEqual(findings[0]["mode"], "threshold_lt")
                self.assertEqual(findings[0]["z3"]["witness_x_fen"], 5_000_000)

    def test_class_a_unmodeled_fine_floor_stays_unverified(self) -> None:
        for prefix in ("不低于", "不得低于", "未低于", "不少于", "不得少于"):
            for continuation in ("，但罚款", "；但罚款", "；罚款", "；其罚款", "，但"):
                with self.subTest(prefix=prefix, continuation=continuation):
                    sentence = (
                        "处十万元以下罚款；情节严重的，处违法所得一倍以下罚款"
                        f"{continuation}{prefix}十万元。"
                    )
                    # The floor prevents the putative inversion. This scanner
                    # does not model it, so no inversion or monotonicity proof.
                    self.assertEqual(z3s.scan_class_a_sentence(sentence), ([], 0, 0))

    def test_class_a_later_fine_floor_does_not_hide_an_independent_inversion(self) -> None:
        for separator in ("；", "，"):
            with self.subTest(separator=separator):
                sentence = (
                    "违法所得五万元以上的，处违法所得一倍以下罚款；"
                    "违法所得不足五万元的，处十万元以下罚款；"
                    "另一行为处十万元以下罚款；情节严重的，处货值金额一倍以下罚款"
                    f"{separator}但罚款不得低于十万元。"
                )
                findings, monotone, clamped = z3s.scan_class_a_sentence(sentence)
                self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                self.assertEqual(findings[0]["mode"], "threshold_lt")
                self.assertEqual(findings[0]["z3"]["witness_x_fen"], 5_000_000)

    def test_admin_class_a_keeps_the_shared_negation_boundary(self) -> None:
        from admin_regs_z3_sweep import scan_admin_class_a_sentence

        for scan in (z3s.scan_class_a_sentence, scan_admin_class_a_sentence):
            with self.subTest(scan=scan.__name__):
                self.assertEqual(scan(
                    "违法所得低于五万元的，处违法所得一倍以下罚款；"
                    "违法所得不低于五万元的，处十万元以下罚款。"
                ), ([], 0, 0))
                findings, monotone, clamped = scan(
                    "违法所得五万元以上的，处违法所得一倍以下罚款；"
                    "违法所得不足五万元的，处十万元以下罚款。"
                )
                self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                self.assertEqual(findings[0]["z3"]["witness_x_fen"], 5_000_000)

    def test_class_a_minimum_requires_a_fine_subject_and_respects_negation(self) -> None:
        from admin_regs_z3_sweep import scan_admin_class_a_sentence

        base = "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款"
        for scan in (z3s.scan_class_a_sentence, scan_admin_class_a_sentence):
            for modal in ("不能", "不可", "不应", "不应当"):
                with self.subTest(scan=scan.__name__, modal=modal):
                    self.assertEqual(scan(
                        "违法所得低于五万元的，处违法所得一倍以下罚款；"
                        f"违法所得{modal}低于五万元的，处十万元以下罚款。"
                    ), ([], 0, 0))
                    self.assertEqual(scan(base + f"，但罚款{modal}少于十万元。"), ([], 0, 0))
                    self.assertEqual(scan(base + f"，但{modal}低于十万元。"), ([], 0, 0))
            for sentence in (
                base + "；违法所得不少于五十万元的，吊销许可证。",
                base + "，但营业额不低于五十万元的，吊销许可证。",
                "对单位处十万元以下罚款；情节严重的，对主管人员处以警告或者通报批评"
                "不免除单位应缴罚款，处违法所得一倍以下罚款。",
                "对单位处十万元以下罚款；情节严重的，对主要负责人处以行政拘留"
                "不影响该单位应缴罚款，处违法所得一倍以下罚款。",
            ):
                with self.subTest(scan=scan.__name__, sentence=sentence):
                    findings, monotone, clamped = scan(sentence)
                    self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                    self.assertEqual(findings[0]["mode"], "severity_prop_vs_fixed")
                    self.assertEqual(findings[0]["z3"]["witness_x_fen"], 100)

    def test_class_a_conjoined_and_modal_minimum_stays_with_its_fine(self) -> None:
        from admin_regs_z3_sweep import scan_admin_class_a_sentence

        base = "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款"
        for scan in (z3s.scan_class_a_sentence, scan_admin_class_a_sentence):
            for tail in (
                "，且不得低于十万元。",
                "，罚款应当不低于十万元。",
                ",并且不能少于人民币十万元。",
                "，并且应当不低于十万元。",
                "；罚款数额应当不少于十万元。",
                "；其罚款最低不得少于十万元。",
                "，并且罚款金额不得低于十万元。",
                "，但罚款的最低数额不得低于十万元。",
                "；罚款最低金额应当不少于十万元。",
                "，但罚款数额最低不得低于十万元。",
                "，造成严重后果的，罚款应当不低于十万元。",
                "，其罚款不得低于十万元。",
                "，但其罚款不得低于十万元。",
                "，但最低罚款不得低于十万元。",
                "，但所处罚款不得低于十万元。",
                "，但对其处以的罚款不得低于十万元。",
                "，但该罚款不得低于十万元。",
                "，但所处的罚款不得低于十万元。",
                "，但对单位所处的罚款不得低于十万元。",
                "，但对主管人员处以警告不影响该单位应缴罚款应当不低于十万元。",
            ):
                with self.subTest(scan=scan.__name__, tail=tail):
                    self.assertEqual(scan(base + tail), ([], 0, 0))
            for tail in (
                "，且违法所得不得低于十万元的，吊销许可证。",
                "；对主要负责人予以罚款，罚款应当不低于十万元。",
                "；且不得低于十万元。",
                "；对主管人员予以警告，并处罚款，罚款应当不低于十万元。",
                "；对直接负责的主管人员给予罚款，罚款应当不低于五千元。",
                "；对责任人处以罚款，罚款应当不低于五千元。",
                "；对责任人处以罚款，罚款不得少于五千元。",
                "；对船长处以罚款，罚款不得少于五千元。",
                "；对船长处以罚款，罚款的最低数额不得低于五千元。",
                "，对船长处以罚款的，罚款不得少于五千元。",
                "；对负有责任的领导人员处以罚款，罚款不得少于五千元。",
                "；个人罚款应当不低于十万元。",
                "；对主管人员处警告和罚款，罚款应当不低于五千元。",
            ):
                with self.subTest(scan=scan.__name__, tail=tail):
                    findings, monotone, clamped = scan(base + tail)
                    self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                    self.assertEqual(findings[0]["mode"], "severity_prop_vs_fixed")
                    self.assertEqual(findings[0]["z3"]["witness_x_fen"], 100)

    def test_class_a_cross_actor_minimum_does_not_mask_unit_severity_inversion(self) -> None:
        from admin_regs_z3_sweep import scan_admin_class_a_sentence

        # Synthetic regression controls: a separate personal-actor fine floor
        # does not alter the unit's penalty range, whereas an immediate floor
        # on the unit's own proportional fine stays conservatively unverified.
        base = "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款"
        actor_tails = (
            "；对直接负责的主管人员没收违法所得，并处不少于五万元的罚款。",
            "；对直接负责的主管人员处五日以上十日以下拘留，并处不少于五万元的罚款。",
            "；对直接负责的主管人员给予记过处分，并处不少于五万元的罚款。",
            "；对其主要负责人或者直接责任人员予以罚款，罚款不得少于五万元。",
            "；对直接责任人予以罚款，罚款不得少于五万元。",
            "；对直接责任人员处人民币五万元以下罚款。",
            "；对直接负责的主管人员，情节严重的，处不少于五万元的罚款。",
            "；对直接负责的主管人员处不少于五万元的罚款。",
            "，对直接负责的主管人员处不少于五万元的罚款。",
            "；对其他直接责任人员处不得低于五万元的罚款。",
            "；对直接责任人员处不少于五万元的罚款。",
            "；对主管人员处不少于五万元的罚款。",
            "；对主管人员处不少于50,000元的罚款。",
            "；对主要负责人处罚款不得少于五万元。",
            "；对主管人员处以不少于50,000元的罚款。",
            "；对主管人员处以警告并处不少于五万元的罚款。",
            "；对主管人员处与违法所得相对应且不少于五万元的罚款。",
            "；对其主管人员，处以不少于五万元的罚款。",
            "；对直接负责的主管人员，可处不少于五万元的罚款。",
            "；对主管人员给予警告，并处不少于五万元的罚款。",
            "；对法定代表人的罚款不得少于五万元。",
            "；对法定代表人、主要负责人处不少于五万元的罚款。",
            "；对个人处不少于五万元的罚款。",
            "；对个人可以处不少于五万元的罚款。",
            "；对个人可处不少于五万元的罚款。",
        )
        for scan in (z3s.scan_class_a_sentence, scan_admin_class_a_sentence):
            with self.subTest(scan=scan.__name__, case="unit_only"):
                findings, monotone, clamped = scan(base + "。")
                self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                self.assertEqual(findings[0]["mode"], "severity_prop_vs_fixed")
                self.assertEqual(findings[0]["z3"]["witness_x_fen"], 100)

            for tail in actor_tails:
                with self.subTest(scan=scan.__name__, tail=tail):
                    findings, monotone, clamped = scan(base + tail)
                    self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                    self.assertEqual(findings[0]["mode"], "severity_prop_vs_fixed")
                    self.assertEqual(findings[0]["z3"]["witness_x_fen"], 100)

            for same_actor_tail in (
                "，但对主管人员处以警告或者通报批评不影响单位应缴罚款不得低于十万元。",
                "，但对主要负责人处以行政拘留不影响该单位应缴罚款不得低于十万元。",
                "，但罚款不得少于十万元。",
                "，但罚款额不得低于十万元。",
                "；罚款的数额不得低于人民币十万元。",
                "，但罚款不得少于十万元；对直接负责的主管人员处不少于五万元的罚款。",
                "，对个人信息造成损害的，罚款不得少于十万元。",
                "，但单位拒不办理法定代表人变更登记的，对该单位的罚款不得低于十万元。",
                "，但无论是否追究其主要负责人的责任，对单位的罚款不得低于十万元。",
                "，但无论是否对主要负责人处罚，对单位的罚款不得低于十万元。",
                "，但无论是否对主要负责人处罚,对单位的罚款不得低于十万元。",
                "，但无论是否对主要负责人处罚均不免除对单位罚款不得低于十万元的要求。",
                "，但对主管人员处以警告不影响对该单位的罚款不得低于十万元的要求。",
                "，但对主管人员处以警告不影响单位应缴罚款不得低于十万元的要求。",
                "，但对主管人员处以警告并不影响单位应缴罚款不得低于十万元的要求。",
                "，但无论是否对法定代表人给予警告，对单位的罚款不得低于十万元。",
            ):
                with self.subTest(scan=scan.__name__, same_actor_tail=same_actor_tail):
                    self.assertEqual(scan(base + same_actor_tail), ([], 0, 0))

    def test_class_a_lookahead_stops_at_actor_switch_and_next_prop_fine(self) -> None:
        from admin_regs_z3_sweep import scan_admin_class_a_sentence

        # Synthetic controls: neither a personal actor's low threshold nor a
        # subsequent proportional fine's floor masks the earlier unit tier.
        cases = (
            (
                "personal_low_threshold",
                "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款；"
                "对直接负责的主管人员，违法所得不足五万元的，处五万元以下罚款。",
            ),
            (
                "controller_low_threshold",
                "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款；"
                "对实际控制人，违法所得不足五万元的，处十万元以下罚款。",
            ),
            (
                "grouped_controller_threshold",
                "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款；"
                "对实际控制人,违法所得不足50,000元的,处十万元以下罚款。",
            ),
            (
                "next_prop_floor",
                "对单位处十万元以下罚款；情节严重的，处违法所得一倍以下罚款；"
                "另一行为处货值金额一倍以上三倍以下罚款，但罚款不得少于十万元。",
            ),
        )
        for scan in (z3s.scan_class_a_sentence, scan_admin_class_a_sentence):
            for label, sentence in cases:
                with self.subTest(scan=scan.__name__, case=label):
                    findings, monotone, clamped = scan(sentence)
                    self.assertEqual((len(findings), monotone, clamped), (1, 0, 0))
                    self.assertEqual(findings[0]["mode"], "severity_prop_vs_fixed")
                    self.assertEqual(findings[0]["z3"]["witness_x_fen"], 100)

    def test_threshold_floor_only_report(self) -> None:
        # Synthetic sentences. Only the mirror and its index are substituted.
        def sentence(rate: str, threshold: str = "一万", fixed: str = "三万元以上六万") -> str:
            return (f"处违法所得{rate}以下罚款；没有违法所得或者违法所得不足{threshold}元的，"
                    f"处{fixed}元以下罚款。")

        sentences = [
            sentence("二倍以上十倍"),
            sentence("二倍以上六倍"),  # equal ceilings
            sentence("百分之三以上十倍", "1.01", "1元以上6"),
            sentence("十倍"),  # no explicit proportional minimum
            sentence("二倍以上五倍"),  # both invert
            sentence("三倍以上五倍"),  # ceiling only
            sentence("三倍以上六倍"),  # neither
        ]
        article = SimpleNamespace(
            source_file="法律/合成样本/第001条.md",
            paragraphs=[SimpleNamespace(para_no=i, text=s) for i, s in enumerate(sentences, 1)],
        )
        law = SimpleNamespace(short_title="合成样本", department="测试", articles={1: article})
        index = {"合成样本": {"law_id": "test", "effective_date": "2000-01-01"}}
        with patch("build_national_skeleton.load_live_300_complete", return_value=[law]), patch.object(
            z3s, "load_index_map", return_value=index
        ):
            rows = z3s.run_national_z3_sweep(Path("unused"))["findings"]
        by_sentence = {r["words"]: r for r in rows}
        self.assertCountEqual([r["words"] for r in rows], sentences[:-1])
        row = by_sentence[sentences[0]]
        witness = json.loads(row["z3_witness"])
        self.assertEqual(witness["base_x_fen"], 1_000_000)
        self.assertEqual(witness["lighter_or_low_floor_fen"], 3_000_000)
        self.assertEqual(witness["heavier_or_high_floor_fen"], "2000000")
        self.assertEqual(witness["lighter_or_low_ceil_fen"], 6_000_000)
        self.assertEqual(witness["heavier_or_high_ceil_fen"], "10000000")
        self.assertEqual(row["id"], z3s.canonical_finding_id(
            "z3|class_a|test|art1|p1|threshold_ceiling_inversion|1000000|6000000|10"
        ))
        for s in sentences[:2]:
            with self.subTest(sentence=s):
                r = by_sentence[s]
                band = "[1万元, 15,000元)"
                self.assertEqual(r["inversion_or_conflict_band"], band)
                self.assertIn("下限由3万元降至2万元", r["explanation_zh"])
                self.assertIn("降幅为1万元", r["explanation_zh"])
                self.assertIn("minimum fine drops from 3万元 to 2万元.", r["explanation_en"])
                self.assertIn(band, r["explanation_en"])
                self.assertIn("下限", r["amendment_hint_zh"])
                self.assertNotIn("上限", r["amendment_hint_zh"])
        fractional = by_sentence[sentences[2]]
        self.assertEqual(fractional["inversion_or_conflict_band"], "[1.01元, 100/3 元)")
        self.assertIn("303/10000 元", fractional["explanation_en"])
        self.assertIn("9697/10000 元", fractional["explanation_zh"])
        self.assertEqual(by_sentence[sentences[3]]["inversion_or_conflict_band"], "[1万元, +∞)")
        for s in sentences[4:6]:
            self.assertEqual(by_sentence[s]["inversion_or_conflict_band"], "[1万元, 12,000元)")
            self.assertIn("Threshold ceiling inversion", by_sentence[s]["explanation_en"])

    def test_class_a_threshold_ceiling_inversion_and_monotone_filter(self) -> None:
        # Commercial Bank Law Art. 73(2): <5w -> [5w, 50w], >=5w -> 1-5x => inversion at 50,000 RMB
        sent_bad = (
            "违法所得五万元以上的，并处违法所得一倍以上五倍以下罚款；"
            "没有违法所得或者违法所得不足五万元的，处五万元以上五十万元以下罚款。"
        )
        invs, mono, clamped = z3s.scan_class_a_sentence(sent_bad)
        self.assertEqual(len(invs), 1)
        self.assertEqual(mono, 0)
        self.assertEqual(clamped, 0)
        self.assertTrue(invs[0]["z3"]["ceiling_inversion"])
        self.assertFalse(invs[0]["z3"]["floor_inversion"])
        self.assertEqual(invs[0]["z3"]["witness_x_fen"], 5_000_000)
        self.assertTrue(invs[0]["z3"]["patch_monotone_verified"])

        # Securities Law Art. 181(2): <2000w -> [200w, 2000w], >=2000w -> 10%-1x => monotone!
        sent_good = (
            "并处以违法所得百分之十以上一倍以下的罚款；"
            "没有违法所得或者违法所得不足二千万元的，处以二百万元以上二千万元以下的罚款。"
        )
        invs_ok, mono_ok, clamped_ok = z3s.scan_class_a_sentence(sent_good)
        self.assertEqual(invs_ok, [])
        self.assertEqual(mono_ok, 1)
        self.assertEqual(clamped_ok, 0)

        # Drug Admin Law Art. 117 floor-clamped clause -> zero false positives!
        sent_clamped = (
            "并处违法生产、销售的药品货值金额十倍以上二十倍以下的罚款；"
            "违法生产、批发的药品货值金额不足十万元的，按十万元计算。"
        )
        invs_c, _, clamped_c = z3s.scan_class_a_sentence(sent_clamped)
        self.assertEqual(invs_c, [])
        self.assertEqual(clamped_c, 1)

        # Advertising Law Art. 58 safety valve ("明显偏低") -> zero false positives!
        sent_ad = (
            "处广告费用一倍以上三倍以下的罚款，广告费用无法计算或者明显偏低的，处十万元以上二十万元以下的罚款；"
            "情节严重的，处广告费用三倍以上五倍以下的罚款，广告费用无法计算或者明显偏低的，处二十万元以上一百万元以下的罚款。"
        )
        invs_ad, mono_ad, _ = z3s.scan_class_a_sentence(sent_ad)
        self.assertEqual(invs_ad, [])
        self.assertEqual(mono_ad, 1)

    def test_class_a_severity_complete_interval_inversion(self) -> None:
        # Company Law Art. 252: general [5w, 20w] vs severe [5%, 15%]
        sent = (
            "可以处以五万元以上二十万元以下的罚款；"
            "情节严重的，处以虚假出资或者未出资金额百分之五以上百分之十五以下的罚款；"
            "对直接负责的主管人员和其他直接责任人员处以一万元以上十万元以下的罚款。"
        )
        invs, _, _ = z3s.scan_class_a_sentence(sent)
        self.assertEqual(len(invs), 1)
        zr = invs[0]["z3"]
        self.assertTrue(zr["ceiling_inversion"])
        self.assertTrue(zr["floor_inversion"])
        self.assertTrue(zr["complete_interval_inversion"])
        self.assertEqual(zr["ceiling_band_upper_fen"], Fraction(400_000_000, 3))
        self.assertEqual(zr["complete_band_upper_fen"], Fraction(100_000_000, 3))

    def test_class_a_antimonopoly_art58_zero_sales_allowed(self) -> None:
        sent = (
            "经营者违反本法规定实施集中，且具有或者可能具有排除、限制竞争效果的，"
            "处上一年度销售额百分之十以下的罚款；不具有排除、限制竞争效果的，处五百万元以下的罚款。"
        )
        invs, _, _ = z3s.scan_class_a_sentence(sent)
        self.assertEqual(len(invs), 1)
        self.assertEqual(invs[0]["mode"], "severity_zero_allowed")
        self.assertEqual(invs[0]["z3"]["witness_x_fen"], 0)
        self.assertEqual(invs[0]["z3"]["ceiling_band_upper_fen"], Fraction(5_000_000_000))

    def test_class_b_integer_ratio_unsat(self) -> None:
        # Local Organic Law Art. 27(1) x Art. 29(3): 1/10 .. 1/5 => UNSAT for n = 1, 2, 3, 4
        res_org = z3s.z3_solve_ratio_unsat(Fraction(1, 10), Fraction(1, 5), max_n=12)
        self.assertEqual(res_org["unsat_ns"], [1, 2, 3, 4])
        self.assertEqual(res_org["first_sat_n"], 5)
        self.assertEqual(res_org["first_sat_d"], 1)
        self.assertTrue(res_org["patch_all_sat"])

        # Election Law Art. 31(2) & PLA Election Measures Art. 19(2): 1/5 .. 1/2 => UNSAT for n = 1
        res_el = z3s.z3_solve_ratio_unsat(Fraction(1, 5), Fraction(1, 2), max_n=10)
        self.assertEqual(res_el["unsat_ns"], [1])
        self.assertEqual(res_el["first_sat_n"], 2)
        self.assertTrue(res_el["patch_all_sat"])

        # Direct election 1/3 .. 1: always solvable for all n >= 1!
        res_dir = z3s.z3_solve_ratio_unsat(Fraction(1, 3), Fraction(1, 1), max_n=10)
        self.assertEqual(res_dir["unsat_ns"], [])

    def test_class_c_boundary_gap_and_overlap_filtering(self) -> None:
        # Company Law Art. 265(2): >50% and <50% leaves exact 1/2 uncovered
        gap = z3s.z3_solve_boundary_gap(Fraction(1, 2))
        self.assertTrue(gap["gap_sat"])
        self.assertEqual(gap["witness"], "1/2")
        self.assertTrue(gap["patch_verified"])

        # Public Culture Law Art. 62(1): >=5000 mandatory vs <=5000 discretionary => substantive conflict
        ovl_bad = z3s.z3_solve_boundary_overlap(
            Fraction(5000),
            lo_val_at_thr=Fraction(10000),
            hi_val_at_thr=Fraction(25000),
            lo_modality="discretionary",
            hi_modality="mandatory",
        )
        self.assertTrue(ovl_bad["overlap_sat"])
        self.assertTrue(ovl_bad["substantive_conflict"])
        self.assertTrue(ovl_bad["patch_verified"])

        # IIT Law Art. 6(4): <=4000 (deduct 800 -> 3200) vs >=4000 (deduct 20% -> 3200) => continuous!
        ovl_ok = z3s.z3_solve_boundary_overlap(
            Fraction(4000),
            lo_val_at_thr=Fraction(3200),
            hi_val_at_thr=Fraction(3200),
            lo_modality="mandatory",
            hi_modality="mandatory",
        )
        self.assertTrue(ovl_ok["overlap_sat"])
        self.assertTrue(ovl_ok["continuous_harmless"])
        self.assertFalse(ovl_ok["substantive_conflict"])

    def test_class_d_age_leadtime_and_reconsideration_solvers(self) -> None:
        # Notary Law Art. 18(2) x Art. 24(2): age 65 overlap
        age_res = z3s.z3_solve_age_overlap(25, 65, 65)
        self.assertTrue(age_res["overlap_sat"])
        self.assertEqual(age_res["witness_age"], 65)
        self.assertTrue(age_res["patch_verified"])

        # Legislation Law Art. 13: cap 60m, lead 6m => T in {1..5} UNSAT
        lead_res = z3s.z3_solve_leadtime_unsat(60, 6)
        self.assertEqual(lead_res["unsat_months"], [1, 2, 3, 4, 5])

        # Admin Reconsideration Law Art. 20 (60d) vs 15d special law => 45-day conflict window [16, 60]
        rec_clash = z3s.z3_solve_reconsideration_clash(15, 60)
        self.assertTrue(rec_clash["clash_sat"])
        self.assertEqual(rec_clash["min_conflict_day"], 16)
        self.assertEqual(rec_clash["max_conflict_day"], 60)
        self.assertEqual(rec_clash["conflict_window_days"], 45)
        # 90d special law satisfies "> 60d" exception => no clash!
        self.assertFalse(z3s.z3_solve_reconsideration_clash(90, 60)["clash_sat"])

        # Extradition Law Art. 25: 7d submit < 10d objection => day 8 witness
        ord_res = z3s.z3_solve_deadline_order_clash(7, 10)
        self.assertTrue(ord_res["clash_sat"])
        self.assertEqual(ord_res["first_post_submit_objection_day"], 8)


if __name__ == "__main__":
    unittest.main()
