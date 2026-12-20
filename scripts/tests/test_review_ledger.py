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

    def test_doctrinal_decision_events_and_source_issue_validation(self):
        proved_cid = next(cid for cid, row in self.index.items() if row["lean_file"] and row["theorems"])
        doctrinal_cid = next(cid for cid, row in self.index.items() if not row["lean_file"])
        proved_issue = self.index[proved_cid]["issue"]
        doctrinal_issue = self.index[doctrinal_cid]["issue"]

        # Non-code doctrinal decisions succeed without a code PR, including already-proved legislativeDefect.
        for disposition in ("falsePositive", "constructiveLeave", "interpretiveGap"):
            for cid, issue in ((proved_cid, proved_issue), (doctrinal_cid, doctrinal_issue)):
                ev = {
                    "issue": issue,
                    "comment": 9000000001,
                    "ids": [cid],
                    "kind": "decision",
                    "disposition": disposition,
                    "reviewer": "@lead-reviewer",
                    "note": "经独立法学复核形成定性结论",
                }
                ev["source_url"] = ledger.event_source_url(ev)
                grouped = ledger.group_events([ev], self.index)
                self.assertEqual(len(grouped[cid]), 1)
                rendered = ledger.render({cid: self.index[cid]}, grouped)
                self.assertIn(ledger.DECISION_DISPOSITIONS[disposition], rendered)
                self.assertIn("@lead-reviewer", rendered)
                self.assertNotIn(disposition, rendered)

        proved_defect = {
            "issue": proved_issue,
            "comment": 9000000002,
            "ids": [proved_cid],
            "kind": "decision",
            "disposition": "legislativeDefect",
            "reviewer": "@lead-reviewer",
            "note": "已有 Lean 证明，经复核确认立法技术瑕疵",
        }
        self.assertEqual(len(ledger.group_events([proved_defect], self.index)[proved_cid]), 1)

        # Unproved legislativeDefect still requires a reviewed PR; providing one succeeds.
        unproved_defect = {
            "issue": doctrinal_issue,
            "comment": 9000000003,
            "ids": [doctrinal_cid],
            "kind": "decision",
            "disposition": "legislativeDefect",
            "reviewer": "@lead-reviewer",
            "note": "无证明线索确认立法瑕疵须附审查 PR",
        }
        with self.assertRaises(ValueError):
            ledger.group_events([unproved_defect], self.index)
        self.assertEqual(
            len(ledger.group_events([dict(unproved_defect, pr=3001)], self.index)[doctrinal_cid]),
            1,
        )

        # Fail-closed rejections: missing disposition/reviewer, bad source_url, smuggling on opinion, revision w/o pr.
        for bad in (
            {k: v for k, v in proved_defect.items() if k != "disposition"},
            dict(proved_defect, disposition="unknown"),
            {k: v for k, v in proved_defect.items() if k != "reviewer"},
            dict(proved_defect, reviewer="   "),
            dict(proved_defect, source_url="https://github.com/lean-cn-law/lean-cn-law/issues/443#issuecomment-1"),
            {"issue": proved_issue, "comment": 9000000004, "ids": [proved_cid], "kind": "opinion",
             "note": "普通意见不得夹带定性", "disposition": "falsePositive"},
            {"issue": proved_issue, "comment": 9000000005, "ids": [proved_cid], "kind": "revision",
             "note": "模型修订缺少 PR"},
        ):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                ledger.group_events([bad], self.index)

        # Standalone review issue links via source_issue while enforcing department issue check.
        standalone = {
            "issue": proved_issue,
            "source_issue": 2349,
            "comment": 9000000006,
            "ids": [proved_cid],
            "kind": "opinion",
            "note": "独立复核议题意见",
        }
        grouped = ledger.group_events([standalone], self.index)
        self.assertIn("/issues/2349#issuecomment-9000000006", ledger.render({proved_cid: self.index[proved_cid]}, grouped))
        other_dept_issue = 444 if proved_issue != 444 else 443
        with self.assertRaises(ValueError):
            ledger.group_events([dict(standalone, source_issue=other_dept_issue)], self.index)

    def test_dashboard_rejects_partial_edits(self):
        from tempfile import TemporaryDirectory
        from unittest.mock import patch
        import build_site
        with TemporaryDirectory() as directory, patch.object(
            build_site, "read_base_file", return_value="previous"
        ):
            root = Path(directory)
            page = root / "dashboard.html"
            targets = [(page, "dashboard.html", "current")]
            for body in ("previous", "current", "partial"):
                page.write_text(body, encoding="utf-8")
                errors = build_site.check_isolated_pages(root, targets, "a" * 40)
                self.assertEqual(bool(errors), body == "partial")
