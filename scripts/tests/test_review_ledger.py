"""Regression checks for the legal review queue and the generated index."""
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import review_ledger as ledger


class ReviewLedgerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.index = ledger.candidates()
        cls.events = ledger.read_lines(ledger.DATA / "review_events.jsonl")

    def test_generated_ledger_is_current(self):
        grouped = ledger.group_events(self.events, self.index)
        expected = ledger.render(self.index, grouped)
        self.assertEqual(ledger.OUTPUT.read_bytes(), expected.encode("utf-8"))
        self.assertEqual(len(self.index), len({r["location"] for r in self.index.values()}))

    def test_objection_is_visible_alongside_proof(self):
        grouped = ledger.group_events(self.events, self.index)
        key = "db18654231f3"
        self.assertTrue(self.index[key]["theorems"])
        self.assertIn("objection", {e["kind"] for e in grouped[key]})

    def test_proof_scope_is_bound_to_one_candidate_and_theorem(self):
        from tempfile import TemporaryDirectory
        import json

        cid = "896a74238945"
        note = ledger.read_lines(ledger.ROOT / "docs/review/proof-scope.jsonl")
        scope = next(row for row in note if row["id"] == cid)
        with TemporaryDirectory() as directory:
            root = Path(directory)
            file = root / "docs/review/proof-scope.jsonl"
            file.parent.mkdir(parents=True)
            model = root / self.index[cid]["lean_file"]
            model.parent.mkdir(parents=True)
            model.write_text("", encoding="utf-8")
            for rows in ([scope], [scope, scope], [dict(scope, theorem="other")],
                         [dict(scope, id="000000000000")], [dict(scope, summary=" ")],
                         [dict(scope, status="confirmed")]):
                file.write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8")
                with self.assertRaises(ValueError):
                    ledger.apply_proof_scopes(root, self.index)

    def test_invalid_event_is_rejected(self):
        event = self.events[0]
        for changes in ({"issue": 1}, {"kind": "closed"}, {"note": ""}, {"ids": []}):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                ledger.group_events([dict(event, **changes)], self.index)
        with self.assertRaises(ValueError):
            ledger.group_events([event, event], self.index)
        with self.assertRaises(ValueError):
            ledger.group_events([dict(event, kind="decision", pr=None)], self.index)

    def test_dashboard_rejects_partial_edits(self):
        from tempfile import TemporaryDirectory
        from unittest.mock import patch
        import build_site
        with TemporaryDirectory() as directory, patch.object(
            build_site.subprocess, "check_output", return_value=b"previous"
        ):
            root = Path(directory)
            page = root / "dashboard.html"
            targets = [(page, "dashboard.html", "current")]
            for body in ("previous", "current", "partial"):
                page.write_text(body, encoding="utf-8")
                errors = build_site.check_isolated_pages(root, targets, "a" * 40)
                self.assertEqual(bool(errors), body == "partial")
