"""Cross-view contracts on synthetic inputs, including multiple models."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
try:
    import semantic_crosscheck as cross
    from semantic_pairing import identities
finally:
    sys.path.pop(0)


class PairTests(unittest.TestCase):
    def setUp(self):
        self.src = cross.make_input("base", "head", {
            "docs/mapping/first.md": "first a fact",
            "docs/mapping/second.md": "second a fact 2 days",
            "docs/en/mapping/b.md": "other fact 3 days",
        })
        self.answers = {
            "zh": {"claims": [[1, 1, "first", "A result", "status", "yes"],
                              [2, 1, "second", "B result", "status", "no"]], "gaps": []},
            "en": {"claims": [[1, 1, "other", "B result", "status", "unknown"]], "gaps": []},
            "lean": {"claims": [], "gaps": []},
        }
        self.group = [2, 1, 0, "truth", "Does B apply on that input?"]
        self.challenge = {"cases": [], "gaps": []}

    def report(self, group=None):
        def ask(req):
            if req["view"] == "cases":
                return self.challenge
            return {"groups": [self.group if group is None else group]}
        ev = cross.bind(self.src, "author", self.answers, ask)
        return cross.evaluate(self.src, ev, "author")

    def pair(self, kind, a, b, unit="day"):
        self.group[3] = kind
        self.answers["zh"]["claims"][1][-2:] = [unit, a]
        self.answers["en"]["claims"][0][-2:] = [unit, b]
        return self.report()["pairs"][0]

    def test_multiple_models_blind_to_values(self):
        def data():
            return identities(cross._inspect(self.src, self.answers)[0])
        before = data()
        self.assertIn("second.md", before["zh"][1][1])
        self.assertEqual(before["zh"][1][2:], ["truth", "B result"])
        self.assertNotIn("other", str(before))
        self.answers["en"]["claims"][0][-1] = "yes"
        self.assertEqual(data(), before)
        report = self.report()
        self.assertIn("second.md", report["pairs"][0]["left"][2])
        self.assertTrue(any("first.md" in p for p in report["pending"]))

    def test_unknown_is_a_result_and_meta_questions_stay_visible(self):
        for kind in ("scope", "evidence"):
            p = self.pair(kind, "no", "unknown", "status")
            self.assertEqual(p["status"], "unknown")
            self.assertEqual(p["projection"]["status"], "different")
            self.assertTrue(any("pair 1" in p for p in self.report()["pending"]))
        self.assertEqual(self.pair("truth", "no", "unknown", "status")["status"], "different")
        self.assertTrue(any("pair 1" in i for i in cross.summary(self.report())["items"]))

    def test_untagged_or_missing_questions_rejected(self):
        for g in ([2, 1, 0], [2, 1, 0, "other", "question"], [2, 1, 0, "truth", " "],
                  [2, 1, 0, [], "question"], [2, 1, 0, "truth", "question", "extra"]):
            with self.assertRaises(ValueError):
                self.report(g)

    def test_negative_only_and_mixed_domains(self):
        for kind, status in (("interval", "unknown"), ("signed", "different")):
            p = self.pair(kind, "<=6", "[0,6]")
            self.assertEqual(p["status"], status)
            self.assertIn("-1 day", p.get("projection", p)["witness"])
        p = self.pair("interval", "<=6", "[1,6]")
        self.assertEqual(p["status"], "different")
        self.assertIn("input=0 day", p["witness"])
        self.assertEqual(self.pair("scalar", "-4", "-5")["status"], "different")
        self.assertEqual(self.pair("interval", "[0,6]", "[0,6)")["status"], "different")

    def test_never_treat_parameter_as_interval_even_for_same_projection(self):
        for a, b in (("4", "[4,inf)"), ("4", "[4,4]")):
            for kind in ("interval", "scalar"):
                item = self.pair(kind, a, b)
                self.assertEqual(item["status"], "unknown")
                self.assertIn("projection", item)
        self.assertEqual(self.pair("modal", "yes", "yes", "status")["status"], "unknown")

    def test_correlated_inputs_are_not_votes(self):
        case = dict(kind="truth", question="B?", facts="one", basis="hypothesis",
                    left=["en", 1, 1, "other fact", [["status", "unknown"]]],
                    right=["zh", 2, 1, "second", [["status", "no"]]])
        self.challenge["cases"] = [case]
        p = self.report()["pairs"][0]
        self.assertEqual(p["related_cases"], [1])
        for bad in ([1, 1, "first"], [2, 1, "fact"]):
            case["right"][1:4] = bad
            self.assertEqual(self.report()["pairs"][0]["related_cases"], [])
        case["right"][1:4] = [2, 1, "second"]
        case["right"][4] = [["status", "unknown"]]
        p = self.report()["pairs"][0]
        self.assertEqual(p["related_cases"], [])
        self.assertEqual(p["status"], "different")

    def test_same_row_different_output_not_linked(self):
        self.answers["zh"]["claims"][1][2] = "second a fact 2 days"
        self.answers["en"]["claims"][0][2] = "other fact 3 days"
        case = dict(kind="amount", question="how long?", facts="one", basis="hypothesis",
                    left=["en", 1, 1, "3 days", [["day", "3"]]],
                    right=["zh", 2, 1, "2 days", [["day", "2"]]])
        self.challenge["cases"] = [case]
        self.assertEqual(self.report()["pairs"][0]["related_cases"], [])
        self.assertEqual(self.pair("scalar", "2", "3")["related_cases"], [1])
        self.assertEqual(self.pair("scalar", "2", "3", "year")["related_cases"], [])
        self.assertEqual(self.pair("scalar", "2", "4")["related_cases"], [])

    def test_extract_isolated_files_then_align_and_recheck_whole_input(self):
        requests = []

        def ask(req):
            requests.append(req)
            if req["view"] == "align":
                return {"groups": [self.group]}
            if req["view"] == "cases":
                return self.challenge
            doc, = req["data"]
            term = doc["text"].split()[1]
            return {"claims": [[1, 1, term, "Test " + term, "status", "yes"]], "gaps": []}

        ev = cross.extract(self.src, "reviewer", ask)
        self.assertEqual([q["view"] for q in requests], ["zh", "zh", "en", "align", "cases"])
        self.assertEqual(len(requests[-1]["data"]["zh"]), 2)
        self.assertEqual([r[0] for r in ev["answers"]["zh"]["claims"]], [1, 2])
        right = cross.evaluate(self.src, ev, "reviewer")["pairs"][0]["left"]
        self.assertIn("second.md:1", right[2])
        self.assertEqual(right[3], "Test second")

    def test_local_references_cannot_borrow_a_different_file(self):
        with self.assertRaisesRegex(ValueError, "invalid file"):
            cross.collect(self.src, "zh", "author", lambda r: self.answers["zh"])

    def test_only_well_typed_interval_pairs_can_link_to_membership(self):
        self.challenge["cases"] = [
            dict(kind="membership", question="at least?", facts="one", basis="hypothesis",
                 probe=["day", "4"],
                 left=["zh", 2, 1, "second", [["day", ">=4"]]],
                 right=["en", 1, 1, "other", [["day", ">=5"]]])]
        for a, b in (("4", "5"), (">=4", "5"), ("4", ">=5")):
            item = self.pair("interval", a, b)
            self.assertEqual(item["status"], "unknown")
            self.assertIn("projection", item)
            self.assertEqual(item["related_cases"], [])
        self.assertEqual(self.pair("interval", ">=4", ">=5")["related_cases"], [1])

    def test_same_gap_in_distinct_files_has_distinct_evidence(self):
        for index, name in enumerate(("first.md", "second.md"), 1):
            def ask(req):
                doc, = req["data"]
                return {"claims": [], "gaps": ["x" * 2000] if doc["path"].endswith(name) else []}
            self.answers["zh"] = cross.collect(self.src, "zh", "author", ask)
            self.assertEqual(self.answers["zh"]["gaps"], [[index, "x" * 2000]])
            pending = cross._inspect(self.src, self.answers)[1]
            self.assertIn(f"zh gap: docs/mapping/{name}: " + "x" * 2000, pending)
        for bad in ([0, "missing"], [True, "missing"], [3, "missing"], [1, ""], "missing"):
            self.answers["zh"]["gaps"] = [bad]
            with self.assertRaises(ValueError):
                cross._inspect(self.src, self.answers)
