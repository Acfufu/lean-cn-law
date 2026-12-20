"""Run the trusted driver once, then perturb its public output in memory."""
import copy
import json
import unittest

from scripts import interpretation_impact as impact


class ImpactTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lines = impact.run_driver()
        cls.observed = {(r["id"], r["claim"]): r for r in (
            json.loads(line[7:]) for line in cls.lines if line.startswith("IMPACT ")
        )}

    def test_complete_and_reordered(self):
        rows = impact.verify(self.lines)
        self.assertEqual(rows, impact.verify(reversed(self.lines)))
        self.assertEqual(len(rows), 49)
        self.assertEqual(sum(r["layer"] == "research_only" for r in rows), 5)
        index = {(r["id"], r["claim"]): r for r in rows}
        case = "legacy.waive.16.pair"
        self.assertEqual(index[case, "step"]["effect"], "unresolved")
        self.assertEqual(index[case, "retained"]["values"], [False, "unknown"])
        self.assertEqual(index[case, "join"]["values"], [False, False])
        self.assertEqual(index["property.unpaid.pair", "refund"]["effect"], "absorbed")
        self.assertEqual(index["property.unpaid.domain", "amount"]["effect"], "outside")
        self.assertEqual(index["property.paid.domain", "amount"]["reuse"], "collected = yes")

    def test_exact_coverage(self):
        lines = [line for line in self.lines if line.startswith("IMPACT ")]
        with self.assertRaisesRegex(ValueError, "missing claims"):
            impact.verify(lines[1:])
        with self.assertRaisesRegex(ValueError, "duplicate claim"):
            impact.verify(lines[1:] + lines[1:2])

    def test_misplaced_evidence(self):
        paid = "property.paid.pair"
        day = "legacy.waive.16.pair"
        classification = self.observed[paid, "classification"]
        for key, field, wrong, reason in [
            ((paid, "refund"), "proof", classification["proof"], "proof"),
            ((paid, "refund"), "target", classification["target"], "target"),
            ((day, "join"), "target", self.observed["legacy.waive.17.pair", "join"]["target"], "target"),
            ((day, "retained"), "values", [False, False], "values"),
            ((day, "step"), "direction", ["draftNotice", "caseDeath"], "direction"),
            (("property.cent.pair", "amount"), "values", [True, "unavailable"], "values"),
            (("property.zero.pair", "amount"), "values", [0, "unavailable"], "values"),
            (("property.unpaid.domain", "amount"), "values", ["unavailable"] * 2, "values"),
            ((paid, "refund"), "registered", True, "fields"),
            ((paid, "refund"), "axioms", ["unsupported"], "axiom"),
        ]:
            with self.subTest(key=key, field=field):
                data = copy.deepcopy(self.observed)
                data[key][field] = wrong
                with self.assertRaisesRegex(ValueError, reason):
                    impact.verify("IMPACT " + json.dumps(r) for r in data.values())

    def modified(self, change):
        lines = list(self.lines)
        index = next(i for i, line in enumerate(lines) if line.startswith("FEE_LINK "))
        link = json.loads(lines[index][9:])
        change(link)
        lines[index] = "FEE_LINK " + json.dumps(link)
        return lines

    def linked(self, change):
        return impact.query(self.modified(change), key=impact.PAID)["feeLink"]

    def test_round_trip(self):
        forward = impact.query(self.lines, key=impact.PAID)
        self.assertEqual(len(forward["rows"]), 1)
        self.assertEqual(len(impact.query(self.lines)["rows"]), 49)
        link = forward["feeLink"]
        self.assertEqual(link["status"], "linked")
        self.assertEqual(len(link["sources"]), 4)
        for source in link["sources"]:
            key = [source["law"], source["version"], str(source["article"]), source["part"]]
            self.assertEqual(impact.query(reversed(self.lines), source=key), forward)
        self.assertEqual(link["sources"][0]["status"], "pending")
        paid, control = link["observation"], link["control"]
        self.assertEqual(paid["inputs"], forward["rows"][0]["inputs"])
        self.assertEqual(control["inputs"], dict(paid["inputs"], contractBreach=True))
        self.assertEqual([s["amount"] for s in paid["sides"]], [100, "unavailable"])
        self.assertEqual([s["amount"] for s in control["sides"]], [100, 100])
        self.assertEqual([s["reasons"] for s in control["sides"]],
                         [["contract", "authority"], ["contract"]])
        with self.assertRaisesRegex(ValueError, "source identity"):
            impact.query(self.lines, source=["property_service_interp", "2021-01-01", "2", "2"])

    def test_query_requires_full_table_and_unique_link(self):
        rows = [line for line in self.lines if line.startswith("IMPACT ")]
        links = [line for line in self.lines if line.startswith("FEE_LINK ")]
        self.assertEqual(len(impact.verify(rows)), 49)
        for lines in (rows, rows + links * 2):
            with self.assertRaisesRegex(ValueError, "one FEE_LINK"):
                impact.query(lines, key=impact.PAID)
        with self.assertRaisesRegex(ValueError, "missing claims"):
            impact.query(rows[:-1] + links, source=["property_service_interp", "2020-12-23", "2", "2"])

    def test_same_amount_wrong_case(self):
        for mode in ("equivalent", "domain"):
            other = self.observed[f"property.paid.{mode}", "amount"]
            with self.assertRaisesRegex(ValueError, "proof"):
                self.linked(lambda link: link["cases"][1].update(
                    proof=other["proof"], target=other["target"]))
            with self.assertRaisesRegex(ValueError, "proof"):
                self.linked(lambda link: link["cases"][0].update(
                    proof=other["proof"], target=other["target"]))

    def test_reject_substitution(self):
        for change, reason in [
            (lambda x: x.update(reviewed=True), "fields"),
            (lambda x: x["sources"][0].update(status="registered"), "source"),
            (lambda x: x["sources"][0].update(version="2021-01-01"), "version"),
            (lambda x: x["sources"][0].update(part="1"), "source"),
            (lambda x: x["sources"][0].update(quotation=x["sources"][1]["quotation"]), "source"),
            (lambda x: x["bindings"].reverse(), "bindings"),
            (lambda x: x["cases"][0]["charge"].__setitem__(1, "yes"), "charge"),
            (lambda x: x["cases"][1]["remedy"].__setitem__(4, 100.0), "remedy"),
            (lambda x: x["cases"][0]["sides"][1].update(amount=0), "result"),
            (lambda x: x["cases"][1]["sides"][1].update(reasons=["authority"]), "result"),
            (lambda x: x["cases"][0].update(target=x["cases"][1]["target"]), "target"),
            (lambda x: x["audits"][0].update(target=x["audits"][1]["target"]), "target"),
            (lambda x: x["audits"][0].update(axioms=["unsupported"]), "axiom"),
        ]:
            with self.subTest(reason=reason), self.assertRaisesRegex(ValueError, reason):
                self.linked(change)

    def test_pending_per_item(self):
        def incomplete(link):
            link["sources"].append(dict(link["sources"][0], version="2021-01-01"))
            link["sources"].pop(1)
            link["cases"][0]["sides"].pop()
            link["cases"][1]["sides"].pop(0)

        link = self.linked(incomplete)
        self.assertEqual(link["status"], "pending")
        self.assertEqual(len(link["sources"]), 2)
        self.assertEqual(len(link["pending"]), 4)
        for issue in ("ambiguous versions", "missing source", "missing existingTerm", "missing strict"):
            self.assertTrue(any(issue in item for item in link["pending"]))
        reverse = impact.query(self.modified(incomplete),
                               source=["property_service_interp", "2020-12-23", "2", "2"])
        self.assertEqual(reverse["rows"], [])
        self.assertEqual(reverse["feeLink"]["pending"], link["pending"])
        self.assertNotIn("observation", reverse["feeLink"])
