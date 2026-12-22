"""Synthetic tests for the aligned-value comparator. Run directly or with unittest."""

from fractions import Fraction
from itertools import product
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
try:
    from semantic_witness import compare
finally:
    sys.path.pop(0)


class WitnessTests(unittest.TestCase):
    def check(self, expected, unit, a, b, other=None):
        other = unit if other is None else other
        for args in ((unit, a, other, b), (other, b, unit, a)):
            result = compare(*args)
            self.assertEqual(result["status"], expected, (args, result))
            self.assertTrue(result["reason"].strip())
            if expected == "different":
                self.assertRegex(result["witness"], r"input=.+, left=.+, right=.+")
            else:
                self.assertNotIn("witness", result)
        return compare(unit, a, other, b).get("witness")

    def test_exact_conversions(self):
        self.check("same", "wan_yuan", "50", "50000000", "fen")
        self.check("same", "yi_yuan", "1/2", "5000", "wan_yuan")
        self.check("same", "yuan", "[.01, .05)", "[1,4]", "fen")
        self.check("same", "percent", "100/3", "1/3", "ratio")
        self.check("same", "kg", "0.00001", "0.01", "gram")
        self.check("different", "yi_yuan", "1", "10000000001", "fen")
        self.check("different", "percent", "33.33333333333333", "1/3", "ratio")
        self.check("different", "multiple", "1.1", "1.1000000000000000001")
        self.check("same", "fen", "99999999999999999999", "999999999999999999.99", "yuan")

    def test_endpoints_and_half_lines(self):
        for x, y in ((">=1", "[1,inf)"), ("> 1", "(1,inf)"), ("<=3", "(-inf,3]"),
                     ("<3", "(-inf,3)"), ("[1, 1]", "1"), ("-1/4", "-0.25")):
            self.check("same", "ratio", x, y)
        self.assertEqual(self.check("different", "day", "[1,3)", "(1,3]"),
                         "input=1 day, left=True, right=False")
        self.assertEqual(self.check("different", "percent", ">=25", ">1/4", "ratio"),
                         "input=1/4 ratio, left=True, right=False")
        self.check("same", "ratio", "(-inf,inf)", "(-inf, inf)")
        self.check("different", "ratio", "(-inf,inf)", ">=0")
        self.check("different", "ratio", "(-inf,0)", "[0,inf)")
        self.check("different", "ratio", "(0,1)", "(1,2)")

    def test_domain_grids(self):
        for unit in ("year", "month", "day", "working_day", "hour", "minute",
                     "person", "count", "age", "fen"):
            self.check("same", unit, "(1,3)", "2")
            self.check("same", unit, ">=-1.6", ">-2")
            self.check("unknown", unit, "(0,1)", "0")
            self.check("unknown", unit, "1/2", "1/2")
        self.check("same", "yuan", ">0.001", ">=1", "fen")
        self.check("unknown", "yuan", "[0.001,0.009]", "0", "fen")
        self.check("different", "ratio", "(1,3)", "2")

    def test_exhaustive_small_integer_intervals(self):
        # Independent finite specification, including negative values and empty sets.
        samples = {}
        for a, b, l, r in product(("-1", "-0.5", "1"), ("0", "1/2", "2"), "[(", "])"):
            samples[f"{l}{a},{b}{r}"] = {
                x for x in range(-1, 3)
                if (Fraction(a) < x or (l == "[" and Fraction(a) == x))
                and (x < Fraction(b) or (r == "]" and x == Fraction(b)))
            }
        for a, b in product(samples, repeat=2):
            left, right = samples[a], samples[b]
            expected = "unknown" if not left or not right else "same" if left == right else "different"
            answer = compare("fen", a, "fen", b)
            self.assertEqual(answer["status"], expected, (a, b, answer))
            if expected == "different":
                x = int(answer["witness"].split()[0].split("=")[1])
                self.assertIn(x, left ^ right)
                self.assertEqual(answer["witness"], f"input={x} fen, left={x in left}, right={x in right}")

    def test_do_not_align_unlike_units(self):
        for u, v in (("day", "working_day"), ("year", "month"), ("hour", "day"),
                     ("minute", "hour"), ("age", "year"), ("count", "person"),
                     ("ratio", "multiple"), ("count", "fen"), ("Yuan", "yuan"),
                     ("logic", "status"), ("g", "gram"), ("bad", "bad")):
            self.check("unknown", u, "1", "1", v)

    def test_bad_values_are_never_equal(self):
        for x in ("", " ", "inf", "NaN", "1e9", "1/0", "1/-2", "0.1/2", "2 4",
                  "1,000", "１", "≥1", "1\n", "[]", "=>1", ">=", "[-inf,1)",
                  "(0,inf]", "(inf,1)", "(1,-inf)", "[1,1)", "[1,0]", "[,5]",
                  "(.1,.2,.3)", "(0 1)", "[1, 2", "1" * 65, " " * 160 + "1",
                  None, True, 1, [], {}):
            self.check("unknown", "ratio", x, x)
        self.check("unknown", [], "1", "1")

    def test_status_families(self):
        for family in (("yes", "no", "unknown"), ("required", "optional", "forbidden")):
            for a, b in product(family, repeat=2):
                self.check("same" if a == b else "different", "status", a, b)
        self.check("unknown", "status", "yes", "required")
        self.check("unknown", "status", "unknown", "forbidden")
        self.check("unknown", "status", "maybe", "maybe")

    def test_kleene_logic(self):
        self.check("same", "logic", "!(a | b)", "!b & !a")
        self.check("same", "logic", "!!a | b & !c", "a | (b & (!c))")
        self.check("same", "logic", "(a|a)&a", "a")
        self.check("different", "logic", "on & off", "on | off")
        witness = self.check("different", "logic", "a & (b | !b)", "a | (a & b)")
        self.assertEqual(witness, "input=(a=yes, b=unknown), left=unknown, right=yes")
        self.check("unknown", "logic", "a | (a & b)", "a")

    def test_logic_limits_and_syntax(self):
        self.check("same", "logic", "a&b&c&d&e&f", "b&c&d&e&f&a")
        for value in ("", " ", "a  b", "a)", "(a", "(a|)", "()", "!", "&a", "a&&b",
                      "a||b", "A", "a == b", "a()", "__import__('os')", "a\nb",
                      "a|b|c|d|e|f|g", "!" * 48 + "a", "a" * 161):
            self.check("unknown", "logic", value, value)


if __name__ == "__main__":
    unittest.main()
