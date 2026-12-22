"""Independent counterexamples: no project rule, external service or recorded PR."""
from itertools import product
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
try:
    from semantic_cases import assess
    from semantic_crosscheck import make_input
finally:
    sys.path.pop(0)


class CaseTests(unittest.TestCase):
    def setUp(self):
        self.src = make_input("start", "end", {
            "docs/mapping/t.md": "允许追补\n逐日计量",
            "docs/en/mapping/t.md": "can be extended",
        })

    def record(self, left, right, kind="truth", **extra):
        return {"question": "Can this be extended?", "facts": "All filings complete on opening day",
                "basis": "Same parties and deadline", "kind": kind, **extra,
                "left": ["zh", 1, 1, "允许", left], "right": ["en", 1, 1, "extended", right]}

    def run_case(self, *args, **kwargs):
        case = self.record(*args, **kwargs)
        rows, _ = assess(self.src, {"cases": [case], "gaps": []})
        return rows[0]["status"] if rows else None

    def test_all_nonempty_reading_sets(self):
        labels = ["no", "unknown", "yes"]

        def alternatives(mask):
            return [["status", s] for i, s in enumerate(labels) if mask & (1 << i)]

        for a, b in product(range(8), repeat=2):
            left, right = alternatives(a), alternatives(b)
            if not a or not b:
                expected = None
            else:
                possible = {x == y for x, y in product(left, right)}
                expected = {frozenset({True}): "same", frozenset({False}): "different"}.get(
                    frozenset(possible), "unknown")
            self.assertEqual(self.run_case(left, right), expected)

    def test_membership_is_at_the_shared_probe_only(self):
        for unit, val, verdict in [("yuan", "1/2", "different"), ("fen", "49", "same"),
                                   ("fen", "51", "same"), ("fen", "1/3", None),
                                   ("year", "20", None)]:
            self.assertEqual(self.run_case([["fen", "<=50"]], [["yuan", "<1/2"]],
                                           "membership", probe=[unit, val]), verdict)
        self.assertIsNone(self.run_case([["age", "(2,3)"]], [["age", ">0"]],
                                        "membership", probe=["age", "2"]))

    def test_exact_scale_and_output_have_different_domains(self):
        self.assertEqual(self.run_case([["kg", "1/4"]], [["gram", "250"]], "scale"), "same")
        self.assertEqual(self.run_case([["kg", "1"]], [["gram", "1"]], "scale"), "different")
        self.assertIsNone(self.run_case([["year", "1"]], [["day", "365"]], "amount"))
        self.assertIsNone(self.run_case([["percent", "10"]], [["multiple", "1/10"]], "amount"))
        self.assertIsNone(self.run_case([["day", "1"]], [["day", "0"]], "scale"))
        self.assertIsNone(self.run_case([["year", "2"]], [["year", "<=2"]], "amount"))
        self.assertEqual(self.run_case([["yuan", "0"]], [["fen", "0"]], "amount"), "same")

    def test_parameter_is_not_a_predicate(self):
        for scalar in ("5", "  5.0", "10/2"):
            self.assertIsNone(self.run_case([["day", scalar]], [["day", "<=5"]],
                                            "membership", probe=["day", "4"]))
        self.assertEqual(self.run_case([["day", "[5,5]"]], [["day", "<=5"]],
                                       "membership", probe=["day", "4"]), "different")

    def test_overlapping_quotes_and_unknown_fields(self):
        base = self.record([["status", "yes"]], [["status", "no"]])
        rows, gaps = assess(self.src, {"cases": [
            {**base, "left_alternatives": [["status", "unknown"]]},
            {**base, "right": ["zh", 1, 1, "许追", [["status", "no"]]]},
            {**base, "right": ["zh", 1, 1, "追补", [["status", "no"]]]},
        ], "gaps": []})
        self.assertEqual(len(gaps), 2)
        self.assertEqual([r["index"] for r in rows], [3])

    def test_never_drop_one_unsupported_reading(self):
        yes, no = ["status", "yes"], ["status", "no"]
        for bad in [["status", "forbidden"], ["status", "maybe"], ["count", "1"], None, [], ["", ""]]:
            self.assertIsNone(self.run_case([yes, bad], [no]))
        self.assertEqual(self.run_case([["status", "required"]], [["status", "optional"]], "modal"),
                         "different")
        self.assertIsNone(self.run_case([yes], [no], probe=["day", "1"]))

    def test_refs_and_incomplete_record_do_not_silently_disappear(self):
        valid = self.record([["status", "unknown"]], [["status", "yes"]])
        invalid = [{**valid, "left": valid["right"]}, {**valid, "facts": ""},
                   {**valid, "left": ["zh", 1, True, "允许", [["status", "no"]]]},
                   {**valid, "left": ["zh", 1, 2, "允许", [["status", "no"]]]}]
        rows, gaps = assess(self.src, {"cases": invalid + [valid], "gaps": ["scope missing"]})
        self.assertEqual([r["index"] for r in rows], [5])
        self.assertEqual(len(gaps), 5)
        self.assertTrue(assess(self.src, {"cases": [], "gaps": []})[1])
        with self.assertRaises(ValueError):
            assess(self.src, {"cases": True, "gaps": []})


if __name__ == "__main__":
    unittest.main()
