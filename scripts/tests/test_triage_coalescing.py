"""Regression tests for Issue triage coalescing and scheduled reconciliation."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import repo_rsi_digest as rsi  # noqa: E402


def pr(n, ref="topic", draft=False, labels=()):
    return dict(number=n, draft=draft, state="open", head=dict(ref=ref), labels=list(labels))


class TriageCoalescingTests(unittest.TestCase):
    def test_triage_workflow_has_no_verify_request_subscription(self):
        workflow = (ROOT / ".github/workflows/triage-and-label.yml").read_text(encoding="utf-8")
        group = workflow.split("\nconcurrency:\n")[1].split("\njobs:")[0]
        self.assertIn("github.event.issue.number ||", group)
        self.assertIn("format('run-{0}', github.run_id)", group)
        self.assertIn("cancel-in-progress: false", group)
        self.assertNotIn("workflow_run", group)
        self.assertNotIn("workflow_run:", workflow)

    def test_schedule_keeps_independent_reconciliation(self):
        rows = [
            pr(7),
            pr(8),
            pr(9, draft=True),
            pr(10, labels=[{"name": "track:lean-engineering"}]),
        ]
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "event.json"
            path.write_text("{}")
            with patch.object(rsi, "_gh_paginate", return_value=rows) as pages, \
                    patch.object(rsi, "run_triage_item", return_value=[]) as item:
                rsi.run_triage_event(path, "schedule", "o/r", "token", dry_run=True)
                self.assertEqual(
                    pages.call_args.args[0],
                    f"{rsi.API_BASE}/repos/o/r/pulls?state=open&per_page=100",
                )
                self.assertEqual([call.args[1] for call in item.call_args_list], [7, 8])

    def test_legacy_workflow_run_payload_does_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "event.json"
            path.write_text(json.dumps({"workflow_run": {"event": "pull_request"}}))
            with patch.object(rsi, "run_triage_item") as item:
                self.assertEqual(rsi.run_triage_event(path, "workflow_run", "o/r", "token"), [])
                item.assert_not_called()
