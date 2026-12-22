"""Exercise the two scanners' actual Class C value setup, without Z3 or corpus IO."""
import ast
import importlib.util
import json
from fractions import Fraction
from pathlib import Path
import re
import unittest

from scripts import legal_numeric_parse as numeric


ROOT = Path(__file__).resolve().parents[2]


def scanner_setup(filename):
    # The setup lives inside each full sweep. Execute its actual three AST nodes
    # rather than duplicating val_re/_norm_val or loading the mirror and artifacts.
    source = ROOT / "scripts" / filename
    tree = ast.parse(source.read_text(encoding="utf-8"), filename=str(source))
    setups = []
    for node in ast.walk(tree):
        body = getattr(node, "body", None)
        if not isinstance(body, list):
            continue
        for i, stmt in enumerate(body[:-2]):
            if (isinstance(stmt, ast.Assign) and len(stmt.targets) == 1
                    and isinstance(stmt.targets[0], ast.Name)
                    and stmt.targets[0].id == "val_re"
                    and isinstance(body[i + 1], ast.FunctionDef)
                    and body[i + 1].name == "_norm_val"
                    and isinstance(body[i + 2], ast.Assign)
                    and isinstance(body[i + 2].targets[0], ast.Name)
                    and body[i + 2].targets[0].id == "comp_patterns"):
                setups.append(body[i:i + 3])
    if len(setups) != 1:
        raise AssertionError(f"Expected one Class C setup in {filename}: {len(setups)}")
    imports = [node for node in tree.body if isinstance(node, ast.ImportFrom)
               and node.module == "legal_numeric_parse"]
    if len(imports) != 1:
        raise AssertionError(f"Expected one numeric import in {filename}")
    ns = {"re": re, "Fraction": Fraction}
    for alias in imports[0].names:
        ns[alias.asname or alias.name] = getattr(numeric, alias.name)
    exec(compile(ast.Module(body=setups[0], type_ignores=[]), str(source), "exec"), ns)
    return ns["comp_patterns"], ns["_norm_val"]


class ComparisonValuesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.scanners = {name: scanner_setup(name) for name in (
            "national_z3_sweep.py", "admin_regs_z3_sweep.py")}

    def matches(self, name, text):
        patterns, norm = self.scanners[name]
        results = []
        for pattern, op in patterns:
            self.assertEqual(re.compile(pattern).groups, 5)
            for m in re.finditer(pattern, text):
                value = norm(m)
                if value is not None:
                    self.assertEqual(m.group(), text[m.start():m.end()])
                    results.append((m.start(), m.end(), op, *value, m.group(), m.groups()))
        return sorted(results, key=lambda x: (x[0], x[1], x[2]))

    def check(self, text, expected, names=None):
        for name in names or self.scanners:
            with self.subTest(scanner=name, text=text):
                actual = self.matches(name, text)
                wanted = []
                pos = 0
                for quote, op, unit, value in expected:
                    start = text.index(quote, pos)
                    end = start + len(quote)
                    wanted.append((start, end, op, unit, Fraction(value), quote))
                    pos = end
                self.assertEqual([x[:6] for x in actual], wanted)
                for x in actual:
                    self.assertIsInstance(x[4], Fraction)

    def test_cannot_keeps_inclusive_limit_and_original_span(self):
        # Criminal Law, arts. 69, 73, 78. A second, strict match would
        # reverse the bound even if the complete match was also emitted.
        self.check("管制最高不能超过三年，拘役最高不能超过一年", [
            ("不能超过三年", "<=", "年", 3), ("不能超过一年", "<=", "年", 1)])
        self.check("但是不能少于二个月", [("不能少于二个月", ">=", "个月", 2)])
        self.check("判处无期徒刑的，不能少于十三年", [("不能少于十三年", ">=", "年", 13)])
        self.check("不能超过1,500元，超过1,500元；不能低于三分之一，低于三分之一", [
            ("不能超过1,500元", "<=", "yuan", 1500), ("超过1,500元", ">", "yuan", 1500),
            ("不能低于三分之一", ">=", "pct", Fraction(1, 3)),
            ("低于三分之一", "<", "pct", Fraction(1, 3))])

    def test_minimal_false_equal_thresholds(self):
        self.check("金额1．5万元以上适用甲，5万元以下适用乙。", [
            ("1．5万元以上", ">=", "yuan", 15000), ("5万元以下", "<=", "yuan", 50000)])
        self.check("金额1,500元以上适用甲，500元以下适用乙。", [
            ("1,500元以上", ">=", "yuan", 1500), ("500元以下", "<=", "yuan", 500)])

    def test_prefix_suffix_exact_and_original_captures(self):
        for num in ("1．5", "1.5"):
            for text, op, groups in (
                (f"超过{num}万元", ">", (None, None, None, num, "万元")),
                (f"{num}万元以下", "<=", (None, None, None, num, "万元")),
            ):
                self.check("前文：" + text + "。", [(text, op, "yuan", 15000)])
                for name in self.scanners:
                    self.assertEqual(self.matches(name, text)[0][-1], groups)
        self.check("超过1,500元；低于1,500.01元", [
            ("超过1,500元", ">", "yuan", 1500),
            ("低于1,500.01元", "<", "yuan", Fraction(150001, 100))])

    def test_existing_forms_and_five_groups(self):
        for quote, op, unit, value, groups in (
            ("达到百分之十", ">=", "pct", Fraction(1, 10), ("十", None, None, None, None)),
            ("低于三分之一", "<", "pct", Fraction(1, 3), (None, "三", "一", None, None)),
            ("10万元以上", ">=", "yuan", 100000, (None, None, None, "10万", "元")),
            ("不满十日", "<", "day", 10, (None, None, None, "十", "日")),
            ("一点五万元以下", "<=", "yuan", 15000, (None, None, None, "一点五", "万元")),
            ("超过1,000.5%", ">", "pct", Fraction(2001, 200), (None, None, None, "1,000.5", "%")),
        ):
            self.check(quote, [(quote, op, unit, value)])
            for name in self.scanners:
                self.assertEqual(self.matches(name, quote)[0][-1], groups)

    def test_malformed_runs_never_become_tail_values(self):
        for number in ("1,50", "1,,500", "1, 500", "1,  \t500", "1 500", "1.．5",
                       "1..5", "1．.5", "1e3", "-500", "＋500", "1/500", "１5", "一百二",
                       "十,000", "1，50", "壹5", "1.5.6", "1点5"):
            for malformed in (f"{number}元以上", f"超过{number}元"):
                for sep in ("，", "；", "、", ",", "。\n"):
                    self.check(malformed + sep + "500元以下", [("500元以下", "<=", "yuan", 500)])

    def test_bare_fraction_and_percent_no_partial_prefix(self):
        for bad in ("超过百分之1,,500", "超过百分之1.．5", "低于1.5分之2", "高于三分之1.5",
                    "超过零分之一", "1.5分之2以上", "百分之1,50以上"):
            self.check(bad + "；500元以下", [("500元以下", "<=", "yuan", 500)])
        self.check("超过百分之1．5；低于1,000分之1", [
            ("超过百分之1．5", ">", "pct", Fraction(3, 200)),
            ("低于1,000分之1", "<", "pct", Fraction(1, 1000))])

    def test_short_scale_denominators_match_exact_ratios(self):
        for scale, digit, decimal, expected in (
            ("千", "五", "0.5%", Fraction(1, 200)),
            ("万", "五", "0.05%", Fraction(1, 2000)),
            ("千", "零", "0%", Fraction(0)),
        ):
            short = f"{scale}分之{digit}"
            for other in ("一" + short, decimal):
                self.check(f"高于{short}，低于{other}", [
                    ("高于" + short, ">", "pct", expected),
                    ("低于" + other, "<", "pct", expected)])
            self.check(f"不超过{short}；{short}以上", [
                ("不超过" + short, "<=", "pct", expected),
                (short + "以上", ">=", "pct", expected)])
            for name in self.scanners:
                self.assertEqual(self.matches(name, short + "以下")[0][-1],
                                 (None, scale, digit, None, None))
        self.check("千分之五以上千分之十以下", [
            ("千分之五以上", ">=", "pct", Fraction(1, 200)),
            ("千分之十以下", "<=", "pct", Fraction(1, 100))])

    def test_short_scale_is_only_a_denominator(self):
        for scale in ("千", "万"):
            self.assertIsNone(numeric.parse_cn_number(scale))
            for bad in (f"超过{scale}元", f"三分之{scale}以上", f"{scale}分之{scale}以下",
                        f"低于{scale}分之1.5", f"超过{scale}分之五元",
                        f"超过{scale}分之五%", f"超过{scale}分之五‰", f"超过{scale}分之五‱",
                        f"{scale}分之1,50以上", f"超过{scale}分之五分之一"):
                self.check(bad + "；500元以下", [("500元以下", "<=", "yuan", 500)])

    def test_review_regressions_and_neighbor_guards(self):
        for bad in ("1，，500元以上", "1， 500元以上", "1_500元以上",
                    "百分之1,500元以上", "百分之1, 500元以上", "百分之1,,500元以上",
                    "超过百分之1.5%", "超过三分之一元", "超过百分之1，500"):
            self.check(bad + "；500元以下", [("500元以下", "<=", "yuan", 500)])
        self.check("超过百分之10，500元以下；1,234．56万元以上", [
            ("超过百分之10", ">", "pct", Fraction(1, 10)),
            ("500元以下", "<=", "yuan", 500),
            ("1,234．56万元以上", ">=", "yuan", 12345600)])
        for name, (patterns, norm) in self.scanners.items():
            # The actual suffix shape is also used in the adjacent-bound guard.
            suffix = re.compile(next(p for p, op in patterns if op == "<=" and p.endswith("(?:以下|以内)")))
            for tail, expected in (("1,500元以下", ("yuan", Fraction(1500))),
                                   ("1,50元以下", None), ("1．5万元以下", ("yuan", Fraction(15000)))):
                with self.subTest(scanner=name, tail=tail):
                    source = "五元以上" + tail
                    m = suffix.match(source, len("五元以上"))
                    self.assertIsNotNone(m)
                    self.assertEqual(norm(m), expected)
            # A bounded search cannot treat a sliced numeric tail as a new value.
            text = "1,234,567万元以下"
            self.assertIsNone(suffix.search(text, 2))

    def test_points_in_prose_do_not_hide_thresholds(self):
        admin = ["admin_regs_z3_sweep.py"]
        # Verbatim fragments: road_traffic_safety_law_impl.md:381,383.
        for value in (50, 30):
            quote = f"{value}米以内"
            source = f"距离上述地点{quote}的路段"
            self.check(source, [(quote, "<=", "米", value)], admin)
            self.assertEqual(self.matches(admin[0], source)[0][-1],
                             (None, None, None, str(value), "米"))
        for noun in ("场所", "地點", "站点", "起点", "终點", "E点", "地点 "):
            self.check(f"距离上述{noun}50米以内的路段", [("50米以内", "<=", "米", 50)], admin)
        for noun in ("地点", "地點", "站点", "E点", "地点 "):
            self.check(f"上述{noun}500元以下；{noun}超过500元", [
                ("500元以下", "<=", "yuan", 500), ("超过500元", ">", "yuan", 500)])
            self.check(f"上述{noun}百分之五以上；{noun}三分之一以下", [
                ("百分之五以上", ">=", "pct", Fraction(1, 20)),
                ("三分之一以下", "<=", "pct", Fraction(1, 3))])

    def test_numeric_points_never_become_tail_values(self):
        admin = ["admin_regs_z3_sweep.py"]
        for number in ("1点5", "1點5", "1点点5", "1點点5", "1 点5", "1点 5",
                       "1点,5", "1.点5", "1e点5", "一点5", "一點五", "1点．5"):
            self.check(f"{number}米以内；地点50米以内", [("50米以内", "<=", "米", 50)], admin)
            self.check(f"超过{number}元；地点500元以下", [("500元以下", "<=", "yuan", 500)])
        for bad in ("超过百分之1点5", "超过百分之1點5", "超过百分之1点点5",
                    "超过百分之1 点5", "超过百分之1点 5", "百分之1点点500元以上",
                    "点5元以内", "點5元以内", "超过点5元以内", "不满点点5元以下",
                    "百分之点5元以下", "三分之點5元以下", "1，点5元以内"):
            self.check(bad + "；地点500元以下", [("500元以下", "<=", "yuan", 500)])
        self.check("一点五万元以下；超过1点五万元", [
            ("一点五万元以下", "<=", "yuan", 15000), ("超过1点五万元", ">", "yuan", 15000)])
        self.check("站点一点五米以内；超过1点五米", [
            ("一点五米以内", "<=", "米", Fraction(3, 2)),
            ("超过1点五米", ">", "米", Fraction(3, 2))], admin)

    def test_exact_extremes_and_admin_units(self):
        self.check("超过9,007,199,254,740,993元；0．00001元以下", [
            ("超过9,007,199,254,740,993元", ">", "yuan", 9007199254740993),
            ("0．00001元以下", "<=", "yuan", Fraction(1, 100000))])
        self.check("1,500亩以上；2．5公顷以下", [
            ("1,500亩以上", ">=", "亩", 1500),
            ("2．5公顷以下", "<=", "公顷", Fraction(5, 2))], ["admin_regs_z3_sweep.py"])
        self.check("1,500亩以上；2．5公顷以下", [], ["national_z3_sweep.py"])

    def test_independent_neighbors_and_negated_vocabulary(self):
        self.check("超过百分之十，500元以上；不满十日；不得超过1,500元", [
            ("超过百分之十", ">", "pct", Fraction(1, 10)),
            ("500元以上", ">=", "yuan", 500), ("不满十日", "<", "day", 10),
            ("不得超过1,500元", "<=", "yuan", 1500)])
        self.check("不得达到1,500元；1,500元以上500元以下", [
            ("1,500元以上", ">=", "yuan", 1500), ("500元以下", "<=", "yuan", 500)])


@unittest.skipUnless(importlib.util.find_spec("z3") is not None,
                     "install scripts/search-requirements.txt")
class AdminExplicitEqualitySweepTest(unittest.TestCase):
    """Exercise the full administrative sweep, with its real Z3 solver."""

    def test_strict_operand_is_not_an_explicit_equality_guard(self):
        from scripts.tests.test_admin_regs_z3_sweep import (
            Paragraph, XZFY_ANCHOR, XZSS_ANCHOR, _make_reg, az3,
        )

        title = "合成边界等值条例"
        for text, expected in (
            ("超过百分之12.345或者不满百分之12.345的，适用乙。", (1, 0)),
            ("超过百分之12.345适用甲，百分之12.345或者不满百分之12.345的，适用乙。", (0, 1)),
        ):
            with self.subTest(text=text):
                reg = _make_reg(title, {
                    1: (f"行政法规/{title}/第001条.md", [Paragraph(1, text, line_no=3)]),
                })
                result = az3.run_sweep_on_records(
                    [reg], xzfy_art20=XZFY_ANCHOR, xzss_art46=XZSS_ANCHOR,
                )
                gaps = [f for f in result["findings"] if f["kind"] == "boundary-gap"]
                filtered = result["summary"]["explicit_equal_guards_filtered"]
                self.assertEqual((len(gaps), len(filtered)), expected)

    def test_short_denominator_boundary_sweep(self):
        from scripts.tests.test_admin_regs_z3_sweep import (
            Paragraph, XZFY_ANCHOR, XZSS_ANCHOR, _make_reg, az3,
        )

        title = "合成比例边界条例"
        for text, expected in (
            ("高于千分之五适用甲，低于0.5%适用乙。", Fraction(1, 200)),
            ("高于0.05%适用甲，低于万分之五适用乙。", Fraction(1, 2000)),
            ("高于千分之五适用甲，低于万分之五适用乙。", None),
            ("高于0.5%适用甲，千分之五以上适用丙，低于0.5%适用乙。", None),
        ):
            with self.subTest(text=text):
                reg = _make_reg(title, {
                    1: (f"行政法规/{title}/第001条.md", [Paragraph(1, text, line_no=3)]),
                })
                result = az3.run_sweep_on_records(
                    [reg], xzfy_art20=XZFY_ANCHOR, xzss_art46=XZSS_ANCHOR,
                )
                gaps = [f for f in result["findings"] if f["kind"] == "boundary-gap"]
                if expected is None:
                    self.assertEqual(gaps, [])
                else:
                    self.assertEqual(len(gaps), 1)
                    witness = json.loads(gaps[0]["z3_witness"])
                    self.assertEqual(witness["unit"], "pct")
                    self.assertEqual(Fraction(witness["uncovered_value"]), expected)
                    self.assertTrue(witness["patch_gap_free_verified"])

    def check_guard(self, bound, middle, link, *, covered, unit, value):
        from scripts.tests.test_admin_regs_z3_sweep import (
            Paragraph, XZFY_ANCHOR, XZSS_ANCHOR, _make_reg, az3,
        )

        title = "合成边界等值条例"
        text = f"超过{bound}适用甲，{middle}{link}不满{bound}适用乙。"
        reg = _make_reg(title, {
            1: (f"行政法规/{title}/第001条.md", [Paragraph(1, text, line_no=3)]),
        })
        result = az3.run_sweep_on_records(
            [reg], xzfy_art20=XZFY_ANCHOR, xzss_art46=XZSS_ANCHOR,
        )
        gaps = [f for f in result["findings"] if f["kind"] == "boundary-gap"]
        filtered = result["summary"]["explicit_equal_guards_filtered"]
        tokens = [f"超过{bound}", f"不满{bound}"]
        if covered:
            self.assertEqual(gaps, [])
            self.assertEqual(len(filtered), 1)
            self.assertEqual(filtered[0]["reg"], title)
            self.assertEqual(filtered[0]["tokens"], tokens)
        else:
            self.assertEqual(filtered, [])
            self.assertEqual(len(gaps), 1)
            self.assertEqual(gaps[0]["reg_short_title"], title)
            self.assertEqual(gaps[0]["words"], text)
            witness = json.loads(gaps[0]["z3_witness"])
            self.assertEqual(witness["unit"], unit)
            self.assertEqual(Fraction(witness["uncovered_value"]), Fraction(value))
            self.assertEqual(witness["matched_tokens"], tokens)
            self.assertTrue(witness["patch_gap_free_verified"])

    def test_equal_values_cover_boundary(self):
        for bound, middle, link, unit, value in (
            ("千分之五", "0.5%", "或者", "pct", Fraction(1, 200)),
            ("0.05%", "万分之五", "和", "pct", Fraction(1, 2000)),
            ("1,500,000元", "1,500,000元", "或者", "yuan", 1500000),
            ("1,500,000元", "150万元", "或者", "yuan", 1500000),
            ("1．5万元", "15000元", "和", "yuan", 15000),
            ("六个月", "六个月", "和", "个月", 6),
            ("500元", "500元", "以及", "yuan", 500),
            ("500元", "500元", "与", "yuan", 500),
            ("9,007,199,254,740,993元", "9007199254740993元", "或者", "yuan", 9007199254740993),
        ):
            with self.subTest(bound=bound, middle=middle, link=link):
                self.check_guard(bound, middle, link, covered=True, unit=unit, value=value)

    def test_unequal_or_invalid_values_preserve_gap(self):
        for bound, middle, link, value in (
            ("1,500,000元", "500元", "或者", 1500000),
            ("500元", "500日", "或者", 500),
            ("500元", "1500元", "或者", 500),
            ("1,500,000元", "1,,500,000元", "或者", 1500000),
            ("1,500,000元", "1, 500,000元", "或者", 1500000),
            ("500元", "1,,500元", "或者", 500),
            ("500元", "500元", "或", 500),
            ("9,007,199,254,740,993元", "9007199254740992元", "或者", 9007199254740993),
        ):
            with self.subTest(bound=bound, middle=middle, link=link):
                self.check_guard(bound, middle, link, covered=False, unit="yuan", value=value)

    def test_distinct_scales_preserve_gap(self):
        self.check_guard("千分之五", "万分之五", "或者", covered=False,
                         unit="pct", value=Fraction(1, 200))


if __name__ == "__main__":
    unittest.main()
