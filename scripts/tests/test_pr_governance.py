"""Offline regression tests for PR governance: merge-gate, duplicate warning, workflow."""
from contextlib import redirect_stderr
import io
import json
import itertools
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import repo_rsi_digest as pg  # noqa: E402

SHA = "a" * 40
SHA2 = "b" * 40


def file_rows(paths):
    return [{"filename": path} for path in paths]


def changes(paths):
    return pg._pr_file_changes(file_rows(paths))


def law_id(short_title):
    _, aliases = pg._statute_index()
    for _, (law, short) in aliases.items():
        if short == short_title:
            return law
    raise AssertionError(short_title)


def make_pr(number=7, *, draft=False, state="open", labels=(), ref="topic", sha=SHA,
            title="feat: update"):
    return {
        "number": number,
        "state": state,
        "draft": draft,
        "title": title,
        "labels": [{"name": name} for name in labels],
        "head": {"sha": sha, "ref": ref},
    }


def event_path(test, payload):
    folder = tempfile.TemporaryDirectory()
    test.addCleanup(folder.cleanup)
    path = Path(folder.name) / "event.json"
    path.write_text(json.dumps(payload), encoding="utf-8")
    return path


class StatuteExtractionTests(unittest.TestCase):
    def test_short_and_full_titles_map_to_the_same_law(self):
        expected = {law_id("海商法"): "海商法"}
        self.assertEqual(pg.find_statute_ids("核验《海商法》代销与交割"), expected)
        self.assertEqual(pg.find_statute_ids("核验《中华人民共和国海商法》"), expected)

    def test_cjk_suffix_matches_but_department_phrase_is_not_a_statute(self):
        self.assertIn(law_id("药品管理法"), pg.find_statute_ids("药品管理法全部 137 条未认领条款"))
        self.assertIn(law_id("药品管理法"), pg.find_statute_ids("补齐药品管理法其余条款"))
        self.assertIn(law_id("海商法"), pg.find_statute_ids("关于修改海商法的决定"))
        self.assertNotIn(
            law_id("宪法"),
            pg.find_statute_ids("宪法相关法：补齐 5 部涉外与边防单行法逐条机器核验接入"),
        )
        self.assertEqual(
            pg.find_statute_ids("宪法相关法、刑法与程序法 65 部"),
            {law_id("刑法"): "刑法"},
        )

    def test_multiple_statutes_are_recorded(self):
        ids = pg.find_statute_ids("核对《社会保险法》与《法律援助法》")
        self.assertEqual(set(ids), {law_id("社会保险法"), law_id("法律援助法")})
        self.assertEqual(pg.find_statute_ids(""), {})


class MergeGateTests(unittest.TestCase):
    def test_status_depends_only_on_blocking_labels(self):
        self.assertEqual(pg.merge_gate_status([]), ("success", "No blocking labels"))
        self.assertEqual(
            pg.merge_gate_status(["dept:civil-commercial", "kind:legal-review", "high-impact"]),
            ("success", "No blocking labels"),
        )
        for label in ("needs-legal-review", "needs-decision", "needs-owner-decision", "do-not-merge"):
            with self.subTest(label=label):
                self.assertEqual(
                    pg.merge_gate_status([label]),
                    ("failure", f"Blocked by label: {label}"),
                )
        self.assertEqual(
            pg.merge_gate_status(["do-not-merge", "needs-legal-review"]),
            ("failure", "Blocked by label: needs-legal-review, do-not-merge"),
        )

    def test_post_merge_gate_uses_commit_status_api(self):
        with patch.object(pg, "_gh_request") as request:
            pg.post_merge_gate("o/r", SHA, "failure", "Blocked by label: do-not-merge", "token")
        request.assert_called_once_with(
            "POST",
            f"{pg.API_BASE}/repos/o/r/statuses/{SHA}",
            "token",
            {
                "state": "failure",
                "context": "merge-gate",
                "description": "Blocked by label: do-not-merge",
            },
        )

    def test_post_merge_gate_validates_inputs_and_honors_dry_run(self):
        with patch.object(pg, "_gh_request") as request:
            pg.post_merge_gate(
                "o/r", SHA, "success", "No blocking labels", "token", dry_run=True
            )
            with self.assertRaises(ValueError):
                pg.post_merge_gate("o/r", "abc", "success", "ok", "token")
            with self.assertRaises(ValueError):
                pg.post_merge_gate("o/r", SHA, "pending", "ok", "token")
            request.assert_not_called()


class GovernOrchestrationTests(unittest.TestCase):
    def test_labeled_events_only_refresh_gate_from_live_labels(self):
        for action in ("labeled", "unlabeled"):
            with self.subTest(action=action):
                pr = make_pr(labels=["needs-legal-review"])
                with patch.object(pg, "_gh_request", return_value=(pr, {})) as request, \
                        patch.object(pg, "fetch_pr_files") as fetch, \
                        patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                        patch.object(pg, "apply_labels_to_item") as label, \
                        patch.object(pg, "post_merge_gate") as gate, \
                        patch.object(pg, "report_duplicate_work") as dup:
                    added = pg.govern_pr("o/r", 7, "token", action=action)
                self.assertEqual(added, [])
                self.assertEqual(request.call_count, 3)
                for call in request.call_args_list:
                    self.assertEqual(
                        call.args,
                        ("GET", f"{pg.API_BASE}/repos/o/r/pulls/7", "token"),
                    )
                fetch.assert_not_called()
                label.assert_not_called()
                dup.assert_not_called()
                gate.assert_called_once_with(
                    "o/r", SHA, "failure", "Blocked by label: needs-legal-review",
                    "token", dry_run=False,
                )

    def test_queued_full_and_gate_only_events_converge_in_either_order(self):
        # The preceding run is scanning a stale PR. Both waiting events
        # must operate on the new live head, regardless of dispatch order.
        for refresh in pg.GOVERNANCE_GATE_ONLY_ACTIONS:
            for actions in itertools.permutations(("synchronize", refresh)):
                live = dict(
                    make_pr(sha=SHA2, labels=["documentation"]),
                    changed_files=1,
                )

                def apply(repo, number, planned, token, *, dry_run):
                    live["labels"].extend({"name": name} for name in planned)
                    return planned

                with (
                    self.subTest(actions=actions),
                    patch.object(pg, "_gh_request", return_value=(live, {})),
                    patch.object(pg, "fetch_pr_files", return_value=file_rows(["AGENTS.md"])) as files,
                    patch.object(pg, "fetch_open_pull_rows", return_value=[]),
                    patch.object(pg, "apply_labels_to_item", side_effect=apply),
                    patch.object(pg, "post_merge_gate") as gate,
                    patch.object(pg, "report_duplicate_work") as overlap,
                ):
                    for action in actions:
                        path = event_path(self, {"action": action, "number": 7, "pull_request": make_pr()})
                        pg.run_governance_event(path, "o/r", "token")
                    files.assert_called_once()
                    overlap.assert_called_once()
                    self.assertIn(pg.LABEL_OWNER_DECISION, pg._extract_label_names(live))
                    self.assertEqual(gate.call_args.args[1:3], (SHA2, "failure"))

    def test_opened_event_labels_gates_and_warns(self):
        pr = dict(make_pr(title="核验《海商法》"), changed_files=1)
        labeled = make_pr(title="核验《海商法》", labels=["needs-legal-review"])
        files = ["CnLaw/Semantics/CivilCommercial/Sea.lean"]
        path = event_path(self, {"action": "opened", "number": 7, "pull_request": {"number": 7}})
        with patch.object(pg, "_gh_request", side_effect=[
                    (pr, {}), (labeled, {}), (labeled, {}),
                ]), \
                patch.object(pg, "fetch_pr_files", return_value=file_rows(files)), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "apply_labels_to_item", return_value=["needs-legal-review"]) as label, \
                patch.object(pg, "post_merge_gate") as gate, \
                patch.object(pg, "report_duplicate_work", return_value="created") as dup:
            added = pg.run_governance_event(path, "o/r", "token")
        self.assertEqual(added, ["needs-legal-review"])
        self.assertEqual(label.call_args.args[:2], ("o/r", 7))
        self.assertEqual(label.call_args.args[3:], ("token",))
        self.assertEqual(label.call_args.kwargs, {"dry_run": False})
        gate.assert_called_once_with(
            "o/r", SHA, "failure", "Blocked by label: needs-legal-review", "token",
            dry_run=False,
        )
        dup.assert_called_once_with(
            "o/r", 7, "核验《海商法》", changes(files), "token", dry_run=False, source_pr=pr
        )

    def test_rename_and_delete_add_escalate_equally_in_both_directions(self):
        for protected, label in (
            ("GOVERNANCE.md", pg.LABEL_OWNER_DECISION),
            ("docs/en/amendment-proposals.md", pg.LABEL_LEGAL_REVIEW),
        ):
            for old, new in itertools.permutations((protected, "docs/archive/example.md")):
                for entries in (
                    [{"filename": new, "status": "renamed", "previous_filename": old}],
                    [{"filename": new, "status": "added"}, {"filename": old, "status": "removed"}],
                ):
                    pr = dict(make_pr(), changed_files=len(entries))
                    def apply(repo, number, labels, token, *, dry_run):
                        pr["labels"].extend({"name": name} for name in labels)
                        return labels

                    with (
                        self.subTest(entries=entries),
                        patch.object(pg, "_gh_paginate", return_value=entries),
                        patch.object(pg, "_gh_request", return_value=(pr, {})),
                        patch.object(pg, "fetch_open_pull_rows", return_value=[]),
                        patch.object(pg, "apply_labels_to_item", side_effect=apply),
                        patch.object(pg, "post_merge_gate") as gate,
                        patch.object(pg, "find_path_overlaps", return_value=({}, True)) as sweep,
                        patch.object(pg, "sync_duplicate_comment") as sync,
                    ):
                        added = pg.govern_pr("o/r", 7, "token", action="synchronize")
                    self.assertIn(label, added)
                    self.assertEqual(gate.call_args.args[2], "failure")
                    self.assertEqual(sweep.call_args.args[2], {old, new})
                    self.assertTrue(sync.call_args.kwargs["complete"])

    def test_rename_record_count_and_missing_source(self):
        row = {"filename": "b.md", "previous_filename": "a.md", "status": "renamed"}
        chain = pg._pr_file_changes([row, dict(row, filename="c.md", previous_filename="b.md")])
        self.assertEqual(set(chain.paths), {"a.md", "b.md", "c.md"})
        self.assertTrue(chain.complete_for(2))
        self.assertFalse(chain.complete_for(3))
        self.assertFalse(pg._pr_file_changes([row, row]).complete_for(2))
        self.assertEqual(pg._pr_file_changes([dict(row, status="copied")]).paths, ["b.md"])
        with patch.object(pg, "_gh_paginate", return_value=[dict(row, previous_filename=None)]):
            with self.assertRaises(ValueError):
                pg._pr_file_changes(pg.fetch_pr_files("o/r", 7, "token"))

    def test_only_fresh_complete_evidence_can_clear_an_existing_reminder(self):
        initial = dict(make_pr(), changed_files=1, base={"sha": SHA2})
        warning = DuplicateCommentTests.bot_comment(pg.render_duplicate_comment(
            {8: {"statutes": [], "files": ["prior.md"]}}
        ))
        for case, live, paths in (
            ("unchanged", initial, ["a.md"]),
            ("head", {**initial, "head": {"sha": SHA2, "ref": "topic"}}, ["a.md"]),
            ("base", {**initial, "base": {"sha": SHA}}, ["a.md"]),
            ("title", {**initial, "title": "核验《海商法》"}, ["a.md"]),
            ("closed", {**initial, "state": "closed"}, ["a.md"]),
            ("draft", {**initial, "draft": True}, ["a.md"]),
        ):
            start = dict(initial, changed_files=live["changed_files"])
            reads = iter([start])
            writes = []

            def request(method, url, token, payload=None):
                if method == "GET":
                    return next(reads, live), {}
                writes.append((method, payload["body"]))
                return {}, {}

            with (
                self.subTest(case=case),
                patch.object(pg, "_gh_request", side_effect=request),
                patch.object(pg, "fetch_pr_files", return_value=file_rows(paths)),
                patch.object(pg, "apply_labels_to_item", return_value=[]),
                patch.object(pg, "reconcile_merge_gate", return_value="success"),
                patch.object(pg, "find_path_overlaps", return_value=({}, True)),
                patch.object(pg, "_gh_paginate", return_value=[warning]),
            ):
                pg.govern_pr("o/r", 7, "token")
                expected = [("PATCH", pg.render_duplicate_comment({}))] if case == "unchanged" else []
                self.assertEqual(writes, expected)

    def test_incomplete_current_file_list_aborts_before_classification_and_status(self):
        # The files API caps at 3000 records: the 3001st changed file can be
        # an escalation path such as docs/decisions.md.  Any incomplete or
        # duplicate listing must abort before labels, merge-gate or comment
        # sync instead of silently classifying a partial patch.
        for case, expected, paths in (
            ("empty page", 1, []),
            ("truncated", 2, ["a.md"]),
            ("duplicate destinations", 2, ["a.md", "a.md"]),
            ("missing filename", 1, [None]),
        ):
            for dry_run in (False, True):
                pr = dict(make_pr(), changed_files=expected)
                writes = []

                def request(method, url, token, payload=None):
                    if method == "GET":
                        return pr, {}
                    writes.append((method, url, payload))
                    return {}, {}

                rows = [{"filename": name} for name in paths]
                with (
                    self.subTest(case=case, dry_run=dry_run),
                    patch.object(pg, "_gh_request", side_effect=request),
                    patch.object(pg, "fetch_pr_files", return_value=rows),
                    patch.object(pg, "apply_labels_to_item") as label,
                    patch.object(pg, "report_duplicate_work") as dup,
                ):
                    with self.assertRaisesRegex(RuntimeError, "file list is incomplete"):
                        pg.govern_pr("o/r", 7, "token", dry_run=dry_run)
                self.assertEqual(writes, [])
                label.assert_not_called()
                dup.assert_not_called()

    def test_complete_current_file_list_writes_failure_with_final_status_payload(self):
        regular = [{"filename": f"docs/notes/{i}.md"} for i in range(2999)]
        rows = regular + [{"filename": "docs/decisions.md"}]
        pr = dict(make_pr(), changed_files=3000)
        writes = []

        def request(method, url, token, payload=None):
            if method == "GET":
                return pr, {}
            writes.append((method, url, payload))
            return {}, {}

        def apply(repo, number, planned, token, *, dry_run):
            pr["labels"].extend({"name": name} for name in planned)
            return planned

        with (
            patch.object(pg, "_gh_request", side_effect=request),
            patch.object(pg, "fetch_pr_files", return_value=rows),
            patch.object(pg, "fetch_open_pull_rows", return_value=[]),
            patch.object(pg, "apply_labels_to_item", side_effect=apply),
            patch.object(pg, "report_duplicate_work") as dup,
        ):
            added = pg.govern_pr("o/r", 7, "token", action="synchronize")
        self.assertIn(pg.LABEL_OWNER_DECISION, added)
        dup.assert_called_once()
        self.assertEqual(
            writes,
            [("POST", f"{pg.API_BASE}/repos/o/r/statuses/{SHA}", {
                "state": "failure",
                "context": "merge-gate",
                "description": f"Blocked by label: {pg.LABEL_OWNER_DECISION}",
            })],
        )

    def test_malformed_current_file_aborts_and_keeps_existing_evidence(self):
        pr = dict(make_pr(), changed_files=1)
        writes = []

        def request(method, url, token, payload=None):
            if method == "GET":
                return pr, {}
            writes.append((method, url, payload))
            return {}, {}

        with (
            patch.object(pg, "_gh_request", side_effect=request),
            patch.object(pg, "fetch_pr_files", return_value=[{"filename": None}]),
            patch.object(pg, "apply_labels_to_item") as label,
            patch.object(pg, "report_duplicate_work") as dup,
        ):
            with self.assertRaisesRegex(RuntimeError, "file list is incomplete"):
                pg.govern_pr("o/r", 7, "token")
        self.assertEqual(writes, [])
        label.assert_not_called()
        dup.assert_not_called()

    def test_dry_run_propagates_to_writes(self):
        pr = dict(make_pr(), changed_files=1)
        path = event_path(self, {"action": "synchronize", "number": 7, "pull_request": {"number": 7}})
        with patch.object(pg, "_gh_request", return_value=(pr, {})), \
                patch.object(pg, "fetch_pr_files", return_value=file_rows(["docs/x.md"])), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "apply_labels_to_item", return_value=[]) as label, \
                patch.object(pg, "post_merge_gate") as gate, \
                patch.object(pg, "report_duplicate_work", return_value="dry-run") as dup:
            pg.run_governance_event(path, "o/r", "token", dry_run=True)
        self.assertTrue(label.call_args.kwargs["dry_run"])
        self.assertTrue(gate.call_args.kwargs["dry_run"])
        self.assertTrue(dup.call_args.kwargs["dry_run"])

    def test_bot_branch_skips_duplicate_check_and_never_mutates_labels(self):
        pr = make_pr(ref="bot/sync-status", labels=["kind:infra"])
        with patch.object(pg, "_gh_request", return_value=(pr, {})), \
                patch.object(pg, "fetch_pr_files", return_value=file_rows(["scripts/x.py"])), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "apply_labels_to_item", return_value=[]) as label, \
                patch.object(pg, "post_merge_gate") as gate, \
                patch.object(pg, "report_duplicate_work") as dup:
            pg.govern_pr("o/r", 7, "token", action="synchronize")
        self.assertEqual(label.call_args.args[2], [])
        gate.assert_called_once_with(
            "o/r", SHA, "success", "No blocking labels", "token", dry_run=False
        )
        dup.assert_not_called()

    def test_draft_or_closed_pulls_are_skipped_without_writes(self):
        for pr in (make_pr(draft=True), make_pr(state="closed")):
            with self.subTest(pr=pr):
                with patch.object(pg, "_gh_request", return_value=(pr, {})), \
                        patch.object(pg, "fetch_pr_files") as fetch, \
                        patch.object(pg, "post_merge_gate") as gate, \
                        patch.object(pg, "report_duplicate_work") as dup:
                    self.assertEqual(pg.govern_pr("o/r", 7, "token", action="opened"), [])
                fetch.assert_not_called()
                gate.assert_not_called()
                dup.assert_not_called()

    def test_event_without_pull_request_is_ignored(self):
        path = event_path(self, {"action": "opened"})
        with patch.object(pg, "govern_pr") as govern:
            self.assertEqual(pg.run_governance_event(path, "o/r", "token"), [])
            govern.assert_not_called()


class MergeGateBackfillTests(unittest.TestCase):
    def test_backfill_posts_for_open_non_draft_pulls(self):
        rows = [
            make_pr(labels=["needs-legal-review"]),
            make_pr(draft=True),
            make_pr(number=8, sha=SHA2),
            make_pr(number=9, sha="c" * 40),
            make_pr(number=10, state="closed"),
            make_pr(labels=["needs-legal-review"]),
        ]
        live = {
            7: make_pr(labels=["needs-legal-review"]),
            8: make_pr(number=8, sha=SHA2),
            9: make_pr(number=9, sha="bad"),
            10: make_pr(number=10, state="closed"),
        }
        reads = []

        def request(method, url, token, body=None):
            number = int(url.rsplit("/", 1)[1])
            reads.append((method, number))
            return live[number], {}

        with patch.object(pg, "_gh_paginate", return_value=rows) as pages, \
                patch.object(pg, "_gh_request", side_effect=request), \
                patch.object(pg, "post_merge_gate") as gate:
            self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 2)
        self.assertEqual(
            pages.call_args.args[0],
            f"{pg.API_BASE}/repos/o/r/pulls?state=open&per_page=100",
        )
        self.assertEqual(
            [call.args[1:3] for call in gate.call_args_list],
            [(SHA, "failure"), (SHA2, "success")],
        )
        self.assertEqual(
            reads,
            [("GET", 7), ("GET", 7), ("GET", 8), ("GET", 8), ("GET", 9), ("GET", 10)],
        )

    def test_backfill_uses_live_labels_not_the_listing_snapshot(self):
        # The listing snapshot has no blocking label; a label event already
        # added do-not-merge by the time backfill runs. The live read must win.
        rows = [make_pr(labels=[])]
        labeled = make_pr(labels=["do-not-merge"])
        with patch.object(pg, "_gh_paginate", return_value=rows), \
                patch.object(pg, "_gh_request", return_value=(labeled, {})) as request, \
                patch.object(pg, "post_merge_gate") as gate:
            self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 1)
        self.assertEqual(request.call_count, 2)
        self.assertEqual(
            [call.args[1:3] for call in gate.call_args_list],
            [(SHA, "failure")],
        )


class ReconcileMergeGateTests(unittest.TestCase):
    def test_label_added_mid_write_is_reconciled(self):
        sequence = [
            (make_pr(), {}),
            (make_pr(labels=["do-not-merge"]), {}),
            (make_pr(labels=["do-not-merge"]), {}),
        ]
        with patch.object(pg, "_gh_request", side_effect=sequence) as request, \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "post_merge_gate") as gate:
            result = pg.reconcile_merge_gate("o/r", 7, "token")
        self.assertEqual(result, "failure")
        self.assertEqual(request.call_count, 3)
        self.assertEqual(
            [(call.args[1], call.args[2]) for call in gate.call_args_list],
            [(SHA, "success"), (SHA, "failure")],
        )

    def test_label_removed_mid_write_is_reconciled(self):
        sequence = [
            (make_pr(labels=["do-not-merge"]), {}),
            (make_pr(), {}),
            (make_pr(), {}),
        ]
        with patch.object(pg, "_gh_request", side_effect=sequence), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "post_merge_gate") as gate:
            result = pg.reconcile_merge_gate("o/r", 7, "token")
        self.assertEqual(result, "success")
        self.assertEqual(
            [(call.args[1], call.args[2]) for call in gate.call_args_list],
            [(SHA, "failure"), (SHA, "success")],
        )

    def test_head_change_mid_write_is_reconciled(self):
        sequence = [
            (make_pr(sha=SHA), {}),
            (make_pr(sha=SHA2), {}),
            (make_pr(sha=SHA2), {}),
        ]
        with patch.object(pg, "_gh_request", side_effect=sequence), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "post_merge_gate") as gate:
            result = pg.reconcile_merge_gate("o/r", 7, "token")
        self.assertEqual(result, "success")
        self.assertEqual(
            [(call.args[1], call.args[2]) for call in gate.call_args_list],
            [(SHA, "success"), (SHA2, "success")],
        )

    def test_persistent_drift_raises_after_round_budget(self):
        snapshots = itertools.cycle([
            make_pr(),
            make_pr(labels=["do-not-merge"]),
        ])
        with patch.object(
                    pg, "_gh_request", side_effect=lambda *a: (next(snapshots), {})
                ), \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "post_merge_gate") as gate:
            with self.assertRaises(RuntimeError):
                pg.reconcile_merge_gate("o/r", 7, "token")
        self.assertEqual(gate.call_count, pg.MERGE_GATE_RECONCILE_ROUNDS)

    def test_closed_or_draft_pr_is_skipped_without_write(self):
        for pr in (make_pr(state="closed"), make_pr(draft=True)):
            with self.subTest(pr=pr):
                with patch.object(pg, "_gh_request", return_value=(pr, {})), \
                        patch.object(pg, "post_merge_gate") as gate:
                    self.assertIsNone(pg.reconcile_merge_gate("o/r", 7, "token"))
                gate.assert_not_called()

    def test_dry_run_previews_once_without_reread(self):
        pr = make_pr(labels=["needs-decision"])
        with patch.object(pg, "_gh_request", return_value=(pr, {})) as request, \
                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "post_merge_gate") as gate:
            result = pg.reconcile_merge_gate("o/r", 7, "token", dry_run=True)
        self.assertEqual(result, "failure")
        self.assertEqual(request.call_count, 1)
        self.assertTrue(gate.call_args.kwargs["dry_run"])


class SharedCommitScopeTests(unittest.TestCase):
    def test_backfill_rechecks_sibling_labels_in_both_orders(self):
        for order in ((7, 8), (8, 7)):
            for was_blocked in (False, True):
                labels = ["do-not-merge"]
                rows = {7: make_pr(labels=labels if was_blocked else []), 8: make_pr(number=8)}
                live = {7: make_pr(labels=[] if was_blocked else labels), 8: make_pr(number=8)}

                def request(method, url, token):
                    self.assertEqual(method, "GET")
                    return live[int(url.rsplit("/", 1)[1])], {}

                with (
                    self.subTest(order=order, was_blocked=was_blocked),
                    patch.object(pg, "fetch_open_pull_rows", return_value=[rows[i] for i in order]),
                    patch.object(pg, "_gh_request", side_effect=request),
                    patch.object(pg, "post_merge_gate") as post,
                ):
                    self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 2)
                    expected = "success" if was_blocked else "failure"
                    self.assertEqual([c.args[2] for c in post.call_args_list], [expected, expected])

    def test_sibling_label_change_during_write_is_reconciled(self):
        for backfill in (False, True):
            initial = [make_pr(), make_pr(number=8)]
            live = {row["number"]: row for row in initial}
            states = []

            def write(repo, sha, state, *args, **kwargs):
                states.append(state)
                live[8] = make_pr(number=8, labels=["do-not-merge"])

            def request(method, url, token):
                return live[int(url.rsplit("/", 1)[1])], {}

            with (
                self.subTest(backfill=backfill),
                patch.object(pg, "fetch_open_pull_rows", side_effect=lambda *_: list(live.values())),
                patch.object(pg, "_gh_request", side_effect=request),
                patch.object(pg, "post_merge_gate", side_effect=write),
            ):
                pg.reconcile_merge_gate("o/r", 7, "token", scope_rows=initial if backfill else None)
                self.assertEqual(states, ["success", "failure"])

    def test_backfill_rechecks_new_sibling_without_relisting_for_every_pr(self):
        rows = [make_pr(), make_pr(number=8, sha=SHA2)]
        live = {7: rows[0], 8: rows[1], 9: make_pr(number=9, labels=["do-not-merge"])}

        def request(method, url, token):
            return live[int(url.rsplit("/", 1)[1])], {}

        with (
            patch.object(pg, "fetch_open_pull_rows", side_effect=[rows, list(live.values())]) as pages,
            patch.object(pg, "_gh_request", side_effect=request),
            patch.object(pg, "post_merge_gate") as post,
        ):
            self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 2)
            self.assertEqual(pages.call_count, 2)
            self.assertEqual({c.args[1]: c.args[2] for c in post.call_args_list}, {SHA: "failure", SHA2: "success"})

    def test_backfill_reselects_sibling_when_first_member_leaves_shared_commit(self):
        for gone in (make_pr(state="closed"), make_pr(draft=True), make_pr(sha=SHA2)):
            initial = make_pr()
            blocker = make_pr(number=9, labels=["do-not-merge"])
            live = {7: initial, 9: blocker}

            def listing(*args):
                if live[7] is initial:
                    live[7] = dict(initial)
                    return [initial]
                live[7] = gone
                return [initial, blocker]

            def request(method, url, token):
                return live[int(url.rsplit("/", 1)[1])], {}

            with (
                self.subTest(gone=gone),
                patch.object(pg, "fetch_open_pull_rows", side_effect=listing),
                patch.object(pg, "_gh_request", side_effect=request),
                patch.object(pg, "post_merge_gate") as post,
            ):
                self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 1)
                self.assertEqual([c.args[1:3] for c in post.call_args_list], [(SHA, "success"), (SHA, "failure")])

    def _refresh(self, pulls, number, statuses):
        def request(method, url, token, payload=None):
            if method == "GET":
                return dict(pulls[int(url.rsplit("/", 1)[1])]), {}
            statuses.append((url.rsplit("/", 1)[1], payload["state"], payload["description"]))
            return {}, {}

        with patch.object(
                    pg, "fetch_open_pull_rows",
                    side_effect=lambda repo, token: [dict(pull) for pull in pulls.values()],
                ), patch.object(pg, "_gh_request", side_effect=request):
            pg.govern_pr("o/r", number, "token", action="labeled")

    def test_shared_commit_orders_unblock_and_commit_separation(self):
        pulls = {
            7: make_pr(number=7, labels=["do-not-merge"], ref="branch-a"),
            8: make_pr(number=8, labels=[], ref="branch-b"),
        }
        for order in ((7, 8), (8, 7)):
            with self.subTest(phase="shared blocked", order=order):
                statuses = []
                for number in order:
                    self._refresh(pulls, number, statuses)
                self.assertEqual(statuses[-1][1:], ("failure", "Blocked by label: do-not-merge"))

        pulls[7]["labels"] = []
        for order in ((7, 8), (8, 7)):
            with self.subTest(phase="unblocked", order=order):
                statuses = []
                for number in order:
                    self._refresh(pulls, number, statuses)
                self.assertEqual(statuses[-1][1:], ("success", "No blocking labels"))

        pulls[7]["labels"] = [{"name": "do-not-merge"}]
        pulls[8]["head"] = {"sha": SHA2, "ref": "branch-b"}
        for order in ((7, 8), (8, 7)):
            with self.subTest(phase="separated commits", order=order):
                statuses = []
                for number in order:
                    self._refresh(pulls, number, statuses)
                latest = {}
                for sha, state, description in statuses:
                    latest[sha] = (state, description)
                self.assertEqual(latest[SHA], ("failure", "Blocked by label: do-not-merge"))
                self.assertEqual(latest[SHA2], ("success", "No blocking labels"))

    def test_backfill_shared_commit_uses_union_of_blocking_labels(self):
        for order in ((7, 8), (8, 7)):
            pulls = {
                7: make_pr(number=7, labels=["do-not-merge"], ref="branch-a"),
                8: make_pr(number=8, labels=[], ref="branch-b"),
            }
            rows = [dict(pulls[number]) for number in order]
            statuses = []

            def request(method, url, token, payload=None):
                if method == "GET":
                    return pulls[int(url.rsplit("/", 1)[1])], {}
                statuses.append((url.rsplit("/", 1)[1], payload["state"]))
                return {}, {}

            with self.subTest(order=order), \
                    patch.object(pg, "fetch_open_pull_rows", return_value=rows), \
                    patch.object(pg, "_gh_request", side_effect=request):
                self.assertEqual(pg.run_merge_gate_backfill("o/r", "token"), 2)
            self.assertEqual(len(statuses), 2)
            self.assertTrue(all(state == "failure" for _, state in statuses))
            self.assertEqual({sha for sha, _ in statuses}, {SHA})

    def test_target_labels_still_apply_when_listing_lags_behind(self):
        pr = make_pr(number=7, labels=["do-not-merge"])
        statuses = []

        def request(method, url, token, payload=None):
            if method == "GET":
                return pr, {}
            statuses.append((url.rsplit("/", 1)[1], payload["state"]))
            return {}, {}

        with patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                patch.object(pg, "_gh_request", side_effect=request):
            pg.govern_pr("o/r", 7, "token", action="labeled")
        self.assertEqual(statuses, [(SHA, "failure")])


class LabelValidationTests(unittest.TestCase):
    def test_strict_label_names_distinguish_empty_list_from_missing_data(self):
        self.assertEqual(pg._governance_label_names({"labels": []}), [])
        self.assertEqual(
            pg._governance_label_names({"labels": [{"name": "a"}, "b"]}),
            ["a", "b"],
        )
        for bad in (
            {}, {"labels": None}, {"labels": "a"}, {"labels": [{}]},
            {"labels": [{"name": ""}]}, {"labels": [{"name": "  "}]},
            {"labels": [None]}, {"labels": [{"name": None}]},
        ):
            with self.subTest(item=bad):
                with self.assertRaises(RuntimeError):
                    pg._governance_label_names(bad)
        with self.assertRaises(RuntimeError):
            pg._governance_label_names([])

    def test_explicit_empty_and_blocker_labels_still_work_in_event_and_preview(self):
        for labels, state in (([], "success"), (["do-not-merge"], "failure")):
            for dry_run in (False, True):
                pr = dict(make_pr(labels=labels), changed_files=1)
                writes = []

                def request(method, url, token, payload=None):
                    if method == "GET":
                        return pr, {}
                    writes.append((method, url, payload))
                    return {}, {}

                with (
                    self.subTest(labels=labels, dry_run=dry_run),
                    patch.object(pg, "_gh_request", side_effect=request),
                    patch.object(pg, "fetch_pr_files", return_value=file_rows(["docs/x.md"])),
                    patch.object(pg, "fetch_open_pull_rows", return_value=[]),
                    patch.object(pg, "apply_labels_to_item", return_value=[]),
                    patch.object(pg, "report_duplicate_work") as dup,
                ):
                    pg.govern_pr("o/r", 7, "token", dry_run=dry_run)
                status_writes = [
                    write for write in writes if write[1].endswith(f"/statuses/{SHA}")
                ]
                self.assertEqual(len(status_writes), 0 if dry_run else 1)
                if not dry_run:
                    self.assertEqual(status_writes[0][2]["state"], state)
                dup.assert_called_once()

    def test_missing_or_malformed_labels_abort_in_event_gate_only_preview_and_backfill(self):
        variants = {
            "missing": lambda pr: pr.pop("labels"),
            "none": lambda pr: pr.__setitem__("labels", None),
            "empty object": lambda pr: pr.__setitem__("labels", [{}]),
            "empty name": lambda pr: pr.__setitem__("labels", [{"name": ""}]),
            "blank name": lambda pr: pr.__setitem__("labels", [{"name": " "}]),
        }
        for variant, mutate in variants.items():
            for entry in ("event", "gate-only", "preview", "backfill"):
                pr = dict(make_pr(), changed_files=1)
                mutate(pr)
                writes = []

                def request(method, url, token, payload=None):
                    if method == "GET":
                        return pr, {}
                    writes.append((method, url, payload))
                    return {}, {}

                with self.subTest(variant=variant, entry=entry):
                    if entry == "backfill":
                        with patch.object(pg, "_gh_paginate", return_value=[make_pr()]), \
                                patch.object(pg, "_gh_request", side_effect=request), \
                                patch.object(pg, "post_merge_gate") as gate:
                            with self.assertRaises(RuntimeError):
                                pg.run_merge_gate_backfill("o/r", "token")
                        gate.assert_not_called()
                    else:
                        action = "labeled" if entry == "gate-only" else "synchronize"
                        with patch.object(pg, "_gh_request", side_effect=request), \
                                patch.object(pg, "fetch_pr_files",
                                             return_value=file_rows(["docs/x.md"])), \
                                patch.object(pg, "fetch_open_pull_rows", return_value=[]), \
                                patch.object(pg, "apply_labels_to_item") as label, \
                                patch.object(pg, "report_duplicate_work") as dup:
                            with self.assertRaises(RuntimeError):
                                pg.govern_pr(
                                    "o/r", 7, "token", action=action,
                                    dry_run=entry == "preview",
                                )
                        label.assert_not_called()
                        dup.assert_not_called()
                    self.assertEqual(writes, [])

    def test_same_commit_sibling_with_invalid_labels_never_writes_success(self):
        for variant in ("missing", "empty object", "empty name"):
            for dry_run in (False, True):
                pr = dict(make_pr(labels=[]), changed_files=1)
                sibling = make_pr(number=8, labels=["do-not-merge"], ref="other")
                if variant == "missing":
                    sibling.pop("labels")
                elif variant == "empty object":
                    sibling["labels"] = [{}]
                else:
                    sibling["labels"] = [{"name": ""}]
                writes = []

                def request(method, url, token, payload=None):
                    if method == "GET":
                        return pr, {}
                    writes.append((method, url, payload))
                    return {}, {}

                with self.subTest(variant=variant, dry_run=dry_run), \
                        patch.object(pg, "_gh_request", side_effect=request), \
                        patch.object(pg, "fetch_pr_files",
                                     return_value=file_rows(["docs/x.md"])), \
                        patch.object(pg, "fetch_open_pull_rows",
                                     return_value=[pr, sibling]), \
                        patch.object(pg, "apply_labels_to_item", return_value=[]), \
                        patch.object(pg, "report_duplicate_work"):
                    with self.assertRaises(RuntimeError):
                        pg.govern_pr("o/r", 7, "token", action="synchronize",
                                     dry_run=dry_run)
                self.assertEqual(writes, [])

    def test_scope_skips_drafts_closed_and_other_commits_but_fails_on_malformed_rows(self):
        rows = [
            make_pr(number=8, draft=True, labels=["do-not-merge"]),
            make_pr(number=9, state="closed", labels=["do-not-merge"]),
            make_pr(number=10, sha=SHA2, ref="other", labels=["do-not-merge"]),
        ]
        self.assertEqual(
            pg._scope_label_sets("o/r", 7, SHA, ["documentation"], "token", scope_rows=rows),
            [["documentation"]],
        )
        rows.append(make_pr(number=11, labels=["do-not-merge"], ref="sibling"))
        self.assertEqual(
            pg._scope_label_sets("o/r", 7, SHA, ["documentation"], "token", scope_rows=rows),
            [["documentation"], ["do-not-merge"]],
        )
        for bad_row in (
            "not an object",
            {"state": "open", "draft": False, "head": {"sha": SHA}, "labels": []},
            make_pr(number=8, state="weird"),
            {**make_pr(number=8), "draft": "no"},
            make_pr(number=8, sha="bad"),
        ):
            with self.subTest(row=bad_row):
                with self.assertRaises(RuntimeError):
                    pg._scope_label_sets("o/r", 7, SHA, [], "token", scope_rows=[bad_row])


class OpenPrMetadataTests(unittest.TestCase):
    def test_paginates_graphql_and_normalizes_nodes(self):
        pages = [
            ({"data": {"repository": {"pullRequests": {
                "pageInfo": {"hasNextPage": True, "endCursor": "c1"},
                "nodes": [
                    {
                        "number": 7,
                        "title": "t",
                        "isDraft": False,
                        "headRefName": "topic",
                        "labels": {"nodes": [{"name": "dept:civil-commercial"}]},
                        "author": {"login": "alice"},
                    },
                ],
            }}}}, {}),
            ({"data": {"repository": {"pullRequests": {
                "pageInfo": {"hasNextPage": False, "endCursor": None},
                "nodes": [
                    {
                        "number": 8,
                        "title": "u",
                        "isDraft": True,
                        "headRefName": "bot/x",
                        "labels": {"nodes": []},
                        "author": None,
                    },
                ],
            }}}}, {}),
        ]
        with patch.object(pg, "_gh_request", side_effect=pages) as request:
            items = pg.fetch_open_pr_metadata("o/r", "token")
        self.assertEqual([item["number"] for item in items], [7, 8])
        self.assertEqual(items[0]["labels"], ["dept:civil-commercial"])
        self.assertEqual(items[0]["author"], "alice")
        self.assertFalse(items[0]["draft"])
        self.assertTrue(items[1]["draft"])
        first, second = (call.args for call in request.call_args_list)
        self.assertEqual(first[:2], ("POST", f"{pg.API_BASE}/graphql"))
        self.assertNotIn("cursor", first[3]["variables"])
        self.assertEqual(second[3]["variables"]["cursor"], "c1")

    def test_missing_title_page_or_cursor_cannot_certify_no_overlap(self):
        for conn in ({}, {"nodes": [], "pageInfo": {"hasNextPage": True, "endCursor": None}}):
            data = {"data": {"repository": {"pullRequests": conn}}}
            with self.subTest(conn=conn), patch.object(pg, "_gh_request", return_value=(data, {})):
                with self.assertRaises(RuntimeError):
                    pg.fetch_open_pr_metadata("o/r", "token")

    def test_repeated_metadata_pages_do_not_prove_completeness(self):
        def page(number, more):
            return {"data": {"repository": {"pullRequests": {
                "pageInfo": {"hasNextPage": more, "endCursor": "cursor"},
                "nodes": [{"number": number, "title": "topic"}],
            }}}}, {}

        for second in (page(7, False), page(8, True)):
            with self.subTest(second=second), patch.object(
                pg, "_gh_request", side_effect=[page(7, True), second, page(9, False)]
            ):
                with self.assertRaises(RuntimeError):
                    pg.fetch_open_pr_metadata("o/r", "token")

    def test_graphql_errors_raise(self):
        with patch.object(pg, "_gh_request", return_value=({"errors": [{"message": "boom"}]}, {})):
            with self.assertRaises(RuntimeError):
                pg.fetch_open_pr_metadata("o/r", "token")


class DuplicateDetectionTests(unittest.TestCase):
    CURRENT_FILES = {"CnLaw/Semantics/CivilCommercial/Sea.lean", "docs/decisions.md"}

    @staticmethod
    def sweep_node(number, paths, *, head_ref="topic", login="alice", total=None,
                   truncated=False, changed=None):
        return {
            "number": number,
            "headRefName": head_ref,
            "author": {"login": login} if login is not None else None,
            "changedFiles": len(paths) if changed is None else changed,
            "files": {
                "totalCount": len(paths) if total is None else total,
                "pageInfo": {"hasNextPage": truncated},
                "nodes": [{"path": path} for path in paths],
            },
        }

    @staticmethod
    def sweep_page(nodes, *, has_next=False, cursor=None):
        return (
            {"data": {"repository": {"pullRequests": {
                "pageInfo": {"hasNextPage": has_next, "endCursor": cursor},
                "nodes": nodes,
            }}}},
            {},
        )

    def test_sweep_checks_every_open_prs_real_changed_files(self):
        nodes = [
            self.sweep_node(7, ["docs/decisions.md"]),
            self.sweep_node(8, ["docs/decisions.md", "CnLaw/Semantics/CivilCommercial/Sea.lean", "x.md"]),
            self.sweep_node(9, ["elsewhere.md"]),
            self.sweep_node(10, ["./docs/decisions.md"]),
            self.sweep_node(11, ["docs/decisions.md"]),
            self.sweep_node(12, ["docs/decisions.md"], head_ref="bot/sync"),
            self.sweep_node(13, ["docs/decisions.md"], login="dependabot[bot]"),
        ]
        with patch.object(pg, "_gh_request", return_value=self.sweep_page(nodes)) as request, \
                patch.object(pg, "fetch_pr_files") as fetch:
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, {11}, "token")
        self.assertEqual(overlaps, {
            8: ["CnLaw/Semantics/CivilCommercial/Sea.lean", "docs/decisions.md"],
            10: ["docs/decisions.md"],
        })
        self.assertTrue(complete)
        fetch.assert_not_called()
        self.assertEqual(request.call_args.args[:2], ("POST", f"{pg.API_BASE}/graphql"))
        self.assertEqual(request.call_args.args[3]["variables"], {"owner": "o", "name": "r"})

    def test_overlap_with_old_path_on_another_pr_requires_matching_rest_data(self):
        node = self.sweep_node(8, ["new.md"])
        node["files"]["nodes"][0]["changeType"] = "RENAMED"
        row = {"status": "renamed", "filename": "new.md", "previous_filename": "old.md"}
        for response, expected, complete in (
            (([row], {}), {8: ["old.md"]}, True),
            (([dict(row, filename="drift.md")], {}), {}, False),
            (([dict(row, previous_filename=None)], {}), {}, False),
            (([dict(row, status="added")], {}), {}, False),
            (RuntimeError("unavailable"), {}, False),
        ):
            with self.subTest(response=response), patch.object(
                pg, "_gh_request", side_effect=[self.sweep_page([node]), response]
            ) as request:
                result = pg.find_path_overlaps("o/r", 7, {"old.md"}, set(), "token")
                self.assertEqual(result, (expected, complete))
                self.assertIn("changeType", request.call_args_list[0].args[3]["query"])
                self.assertEqual(request.call_args.args[0], "GET")
        with patch.object(pg, "MAX_DUPLICATE_SWEEP_PAGES", 1), patch.object(
            pg, "_gh_request", side_effect=[self.sweep_page([node, dict(node, number=9)]), ([row], {})]
        ):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, {"new.md"}, set(), "token")
            self.assertEqual(overlaps, {8: ["new.md"], 9: ["new.md"]})
            self.assertFalse(complete)

    def test_sweep_paginates_open_prs_and_marks_truncated_file_lists_incomplete(self):
        page1 = self.sweep_page(
            [self.sweep_node(8, ["a.md", "docs/decisions.md"], total=150, truncated=True, changed=150)],
            has_next=True,
            cursor="c1",
        )
        page2 = self.sweep_page([self.sweep_node(9, ["elsewhere.md", "docs/decisions.md"])])
        with patch.object(pg, "_gh_request", side_effect=[page1, page2]) as request:
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        # The listed first page of a truncated file list is still real evidence,
        # but the sweep as a whole cannot certify that nothing was missed.
        self.assertEqual(overlaps, {8: ["docs/decisions.md"], 9: ["docs/decisions.md"]})
        self.assertFalse(complete)
        self.assertEqual(
            request.call_args_list[1].args[3]["variables"],
            {"owner": "o", "name": "r", "cursor": "c1"},
        )

    def test_sweep_failure_degrades_without_crashing(self):
        with patch.object(pg, "_gh_request", side_effect=RuntimeError("rate limited")) as request:
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {})
        self.assertFalse(complete)
        request.assert_called_once()

    def test_sweep_error_payload_or_missing_file_list_is_incomplete(self):
        error_page = ({"errors": [{"message": "boom"}]}, {})
        with patch.object(pg, "_gh_request", return_value=error_page):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {})
        self.assertFalse(complete)
        with patch.object(pg, "_gh_request", return_value=({"data": {"repository": {}}}, {})):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {})
        self.assertFalse(complete)
        missing_files = self.sweep_node(8, ["docs/decisions.md"])
        missing_files["files"] = None
        with patch.object(pg, "_gh_request", return_value=self.sweep_page([missing_files])):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {})
        self.assertFalse(complete)

    def test_missing_page_evidence_is_not_a_clean_sweep(self):
        empty = self.sweep_node(8, [])
        for page in (
            {"nodes": [empty]},
            {"nodes": [None], "pageInfo": {"hasNextPage": False}},
            {"nodes": [{**empty, "files": {}}], "pageInfo": {"hasNextPage": False}},
            {"nodes": [{**empty, "changedFiles": 1, "files": {
                "totalCount": 1, "nodes": [{"path": "a.md"}, {"path": "a.md"}],
                "pageInfo": {"hasNextPage": False},
            }}], "pageInfo": {"hasNextPage": False}},
        ):
            response = {"data": {"repository": {"pullRequests": page}}}
            with self.subTest(page=page), patch.object(pg, "_gh_request", return_value=(response, {})):
                _, complete = pg.find_path_overlaps("o/r", 7, {"b.md"}, set(), "token")
                self.assertFalse(complete)

    def test_repeated_pr_in_path_sweep_keeps_hits_but_cannot_clear(self):
        pages = [
            self.sweep_page([self.sweep_node(8, ["x.md"])], has_next=True, cursor="c1"),
            self.sweep_page([self.sweep_node(8, ["y.md"])]),
        ]
        with patch.object(pg, "_gh_request", side_effect=pages):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, {"x.md"}, set(), "token")
        self.assertFalse(complete)
        self.assertEqual(overlaps, {8: ["x.md"]})

    def test_sweep_page_budget_and_changed_files_mismatch_mark_incomplete(self):
        pages = [
            self.sweep_page([self.sweep_node(100 + index, ["x.md"])], has_next=True, cursor=f"c{index}")
            for index in range(pg.MAX_DUPLICATE_SWEEP_PAGES)
        ]
        with patch.object(pg, "_gh_request", side_effect=pages * 2) as request:
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {})
        self.assertFalse(complete)
        self.assertEqual(request.call_count, pg.MAX_DUPLICATE_SWEEP_PAGES)
        # changedFiles larger than the listed paths means the list is truncated
        # even when the connection claims there is no next page.
        mismatch = self.sweep_node(8, ["docs/decisions.md"], changed=150)
        with patch.object(pg, "_gh_request", return_value=self.sweep_page([mismatch])):
            overlaps, complete = pg.find_path_overlaps("o/r", 7, self.CURRENT_FILES, set(), "token")
        self.assertEqual(overlaps, {8: ["docs/decisions.md"]})
        self.assertFalse(complete)

    def test_report_matches_statutes_and_merges_path_overlaps(self):
        open_prs = [
            {"number": 7, "title": "核验《海商法》", "head_ref": "topic", "author": "me",
             "labels": [], "draft": False},
            {"number": 8, "title": "核验《海商法》代销", "head_ref": "a", "author": "alice",
             "labels": [], "draft": False},
            {"number": 9, "title": "docs: update", "head_ref": "b", "author": "bob",
             "labels": [], "draft": False},
            {"number": 10, "title": "核验《证券法》", "head_ref": "bot/sync", "author": "bot",
             "labels": [], "draft": False},
            {"number": 11, "title": "核验《海商法》", "head_ref": "c",
             "author": "dependabot[bot]", "labels": [], "draft": False},
        ]
        files = ["CnLaw/Semantics/CivilCommercial/Sea.lean"]
        shared = ["CnLaw/Semantics/CivilCommercial/Sea.lean"]
        with patch.object(pg, "fetch_open_pr_metadata", return_value=open_prs), \
                patch.object(pg, "find_path_overlaps",
                             return_value=({8: shared, 12: shared}, True)) as path, \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            result = pg.report_duplicate_work("o/r", 7, "核验《海商法》", changes(files), "token")
        self.assertEqual(result, "created")
        self.assertEqual(sync.call_args.args[2], {
            8: {
                "tier": "high",
                "is_draft": False,
                "same_author": False,
                "shared_articles": {},
                "statutes": ["海商法"],
                "broad_statute": True,
                "content_files": shared,
                "shared_files": [],
            },
            12: {
                "tier": "high",
                "is_draft": False,
                "same_author": False,
                "shared_articles": {},
                "statutes": [],
                "broad_statute": False,
                "content_files": shared,
                "shared_files": [],
            },
        })
        self.assertIs(sync.call_args.kwargs["complete"], True)
        self.assertEqual(path.call_args.args[3], {7, 10, 11})

    def test_path_only_report_skips_open_pr_listing(self):
        files = ["docs/decisions.md"]
        with patch.object(pg, "fetch_open_pr_metadata") as metadata, \
                patch.object(pg, "find_path_overlaps", return_value=({12: files}, False)), \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            result = pg.report_duplicate_work("o/r", 7, "docs: update", changes(files), "token")
        self.assertEqual(result, "created")
        metadata.assert_not_called()
        self.assertEqual(
            sync.call_args.args[2],
            {
                12: {
                    "tier": "conflict",
                    "is_draft": False,
                    "same_author": False,
                    "shared_articles": {},
                    "statutes": [],
                    "broad_statute": False,
                    "content_files": [],
                    "shared_files": files,
                }
            },
        )
        self.assertIs(sync.call_args.kwargs["complete"], False)

    def test_existing_reminder_survives_while_real_files_still_overlap(self):
        # Regression: a text search returning zero hits for a shared path must
        # not clear the warning while another open PR's real changed files
        # still include that path.
        existing = {
            "id": 42,
            "user": {"login": "github-actions[bot]"},
            "body": pg.DUPLICATE_COMMENT_MARKER + "\nold warning",
        }
        nodes = [self.sweep_node(8, ["docs/decisions.md", "extra.md"])]
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request", return_value=self.sweep_page(nodes)) as request:
            result = pg.report_duplicate_work(
                "o/r", 7, "docs: update", changes(["docs/decisions.md"]), "token"
            )
        self.assertEqual(result, "updated")
        patch_call = request.call_args_list[-1]
        self.assertEqual(patch_call.args[0], "PATCH")
        body = patch_call.args[3]["body"]
        self.assertIn("- #8：同路径修改 1 个文件（`docs/decisions.md`）", body)
        self.assertNotIn("当前没有检测到", body)

    def test_reminder_cleared_only_after_complete_sweep_confirms_no_overlap(self):
        existing = {
            "id": 42,
            "user": {"login": "github-actions[bot]"},
            "body": pg.DUPLICATE_COMMENT_MARKER + "\nold warning",
        }
        nodes = [self.sweep_node(8, ["elsewhere.md"])]
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request", return_value=self.sweep_page(nodes)) as request:
            result = pg.report_duplicate_work(
                "o/r", 7, "docs: update", changes(["docs/decisions.md"]), "token"
            )
        self.assertEqual(result, "updated")
        body = request.call_args_list[-1].args[3]["body"]
        self.assertIn("当前没有检测到", body)
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request", side_effect=RuntimeError("rate limited")) as request:
            result = pg.report_duplicate_work(
                "o/r", 7, "docs: update", changes(["docs/decisions.md"]), "token"
            )
        self.assertEqual(result, "unchanged")
        request.assert_called_once()



class DuplicateCommentTests(unittest.TestCase):
    @staticmethod
    def bot_comment(body, comment_id=42, login="github-actions[bot]"):
        return {"id": comment_id, "user": {"login": login}, "body": body}

    def test_render_warning_and_cleared_bodies(self):
        body = pg.render_duplicate_comment({
            7: {"statutes": ["海商法"], "files": []},
            8: {"statutes": [], "files": ["a`b\nc.lean", "d.md"]},
            9: {"statutes": ["证券法"], "files": ["x", "y", "z", "w"]},
        })
        self.assertTrue(body.startswith(pg.DUPLICATE_COMMENT_MARKER + "\n"))
        self.assertIn("- #7：同一部法律 《海商法》", body)
        self.assertIn("- #8：同路径修改 2 个文件（`a'b c.lean`、`d.md`）", body)
        self.assertIn("- #9：同一部法律 《证券法》；同路径修改 4 个文件（`x`、`y`、`z` 等）", body)
        self.assertNotIn("未完整完成", body)
        partial = pg.render_duplicate_comment(
            {7: {"statutes": ["海商法"], "files": []}}, complete=False
        )
        self.assertIn("- #7：同一部法律 《海商法》", partial)
        self.assertIn("本次重叠检索未完整完成", partial)
        incomplete = pg.render_duplicate_comment({}, complete=False)
        self.assertNotIn("当前没有检测到", incomplete)
        self.assertIn("暂未能确认", incomplete)
        cleared = pg.render_duplicate_comment({})
        self.assertTrue(cleared.startswith(pg.DUPLICATE_COMMENT_MARKER + "\n"))
        self.assertIn("当前没有检测到", cleared)
        self.assertNotIn("- #", cleared)

    def test_creates_comment_once_without_touching_human_comments(self):
        matches = {8: {"statutes": ["海商法"], "files": []}}
        comments = [
            self.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nold", login="alice"),
            self.bot_comment("ordinary bot comment", login="github-actions[bot]"),
        ]
        with patch.object(pg, "_gh_paginate", return_value=comments), \
                patch.object(pg, "_gh_request") as request:
            result = pg.sync_duplicate_comment("o/r", 7, matches, "token")
        self.assertEqual(result, "created")
        request.assert_called_once_with(
            "POST",
            f"{pg.API_BASE}/repos/o/r/issues/7/comments",
            "token",
            {"body": pg.render_duplicate_comment(matches)},
        )

    def test_unchanged_body_needs_no_write(self):
        matches = {8: {"statutes": ["海商法"], "files": []}}
        comments = [self.bot_comment(pg.render_duplicate_comment(matches))]
        with patch.object(pg, "_gh_paginate", return_value=comments), \
                patch.object(pg, "_gh_request") as request:
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, matches, "token"), "unchanged")
            request.assert_not_called()

    def test_updates_existing_bot_comment_and_clears_when_resolved(self):
        matches = {8: {"statutes": ["海商法"], "files": []}}
        existing = self.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nstale")
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request") as request:
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, matches, "token"), "updated")
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, {}, "token"), "updated")
        self.assertEqual(
            [(call.args[0], call.args[1], call.args[3]["body"])
             for call in request.call_args_list],
            [
                ("PATCH", f"{pg.API_BASE}/repos/o/r/issues/comments/42",
                 pg.render_duplicate_comment(matches)),
                ("PATCH", f"{pg.API_BASE}/repos/o/r/issues/comments/42",
                 pg.render_duplicate_comment({})),
            ],
        )

    def test_incomplete_search_keeps_existing_warning_until_cleared(self):
        # Replay: existing warning -> rate-limited search -> recovered no-overlap.
        existing = self.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nold warning")
        partial_matches = {8: {"statutes": ["海商法"], "files": []}}
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request") as request:
            self.assertEqual(
                pg.sync_duplicate_comment("o/r", 7, {}, "token", complete=False),
                "unchanged",
            )
            self.assertEqual(
                pg.sync_duplicate_comment(
                    "o/r", 7, partial_matches, "token", complete=False
                ),
                "unchanged",
            )
            request.assert_not_called()
            self.assertEqual(
                pg.sync_duplicate_comment("o/r", 7, {}, "token", complete=True),
                "updated",
            )
        self.assertEqual(
            [(call.args[0], call.args[1], call.args[3]["body"])
             for call in request.call_args_list],
            [("PATCH", f"{pg.API_BASE}/repos/o/r/issues/comments/42",
              pg.render_duplicate_comment({}))],
        )

    def test_partial_hit_replaces_a_previous_all_clear_then_preserves_evidence(self):
        matches = {8: {"statutes": ["海商法"], "files": []}}
        partial = pg.render_duplicate_comment(matches, complete=False)
        existing = self.bot_comment(pg.render_duplicate_comment({}))
        with patch.object(pg, "_gh_paginate", return_value=[existing]), patch.object(pg, "_gh_request") as request:
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, matches, "token", complete=False), "updated")
            existing["body"] = partial
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, {}, "token", complete=False), "unchanged")
            request.assert_called_once_with(
                "PATCH", f"{pg.API_BASE}/repos/o/r/issues/comments/42", "token", {"body": partial}
            )

    def test_incomplete_search_without_existing_comment_marks_result_partial(self):
        matches = {8: {"statutes": ["海商法"], "files": []}}
        with patch.object(pg, "_gh_paginate", return_value=[]), \
                patch.object(pg, "_gh_request") as request:
            self.assertEqual(
                pg.sync_duplicate_comment("o/r", 7, matches, "token", complete=False),
                "created",
            )
            self.assertEqual(
                pg.sync_duplicate_comment("o/r", 7, {}, "token", complete=False),
                "unchanged",
            )
        request.assert_called_once_with(
            "POST",
            f"{pg.API_BASE}/repos/o/r/issues/7/comments",
            "token",
            {"body": pg.render_duplicate_comment(matches, complete=False)},
        )

    def test_no_match_without_existing_comment_is_silent_and_dry_run_writes_nothing(self):
        with patch.object(pg, "_gh_paginate", return_value=[]), \
                patch.object(pg, "_gh_request") as request:
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, {}, "token"), "unchanged")
            self.assertEqual(
                pg.sync_duplicate_comment(
                    "o/r", 7, {8: {"statutes": ["海商法"], "files": []}}, "token", dry_run=True
                ),
                "dry-run",
            )
            request.assert_not_called()


class DuplicatePrecisionAndPaginationTests(unittest.TestCase):
    @staticmethod
    def rich_node(
        number,
        paths,
        *,
        title="docs: update",
        is_draft=False,
        head_ref="topic",
        login="alice",
        head_sha=SHA,
        base_sha=SHA2,
        total=None,
        has_next=False,
        end_cursor=None,
        changed=None,
        change_type="MODIFIED",
    ):
        return {
            "number": number,
            "title": title,
            "isDraft": is_draft,
            "headRefName": head_ref,
            "headRefOid": head_sha,
            "baseRefOid": base_sha,
            "author": {"login": login} if login is not None else None,
            "changedFiles": len(paths) if changed is None else changed,
            "files": {
                "totalCount": len(paths) if total is None else total,
                "pageInfo": {"hasNextPage": has_next, "endCursor": end_cursor},
                "nodes": [{"path": path, "changeType": change_type} for path in paths],
            },
        }

    def test_extract_article_refs_and_title_articles(self):
        self.assertEqual(
            pg.extract_article_refs("核验刑法第280条之一、之二使用虚假身份证件与冒名顶替罪"),
            {"280_1", "280_2"},
        )
        self.assertEqual(
            pg.extract_article_refs("核验刑法第120条之三、之五、之六宣扬恐怖主义"),
            {"120_3", "120_5", "120_6"},
        )
        self.assertEqual(
            pg.extract_article_refs("核验刑法第116至119条破坏交通工具"),
            {"116", "117", "118", "119"},
        )
        self.assertEqual(
            pg.extract_article_refs("核验《刑法》第264条与第270条封缄物"),
            {"264", "270"},
        )
        self.assertEqual(
            pg.extract_article_refs("企业破产法司法解释（三）第六、七条"),
            {"6", "7"},
        )
        # Article counts and years without '第' must never be parsed as article numbers.
        self.assertEqual(
            pg.extract_title_articles("为《法治宣传教育法》65 条补充逐条核验"),
            {law_id("法治宣传教育法"): set()},
        )
        self.assertEqual(
            pg.extract_title_articles("完成《国务院组织法》全法 20 条逐条机器核验接入"),
            {law_id("国务院组织法"): set()},
        )
        self.assertEqual(
            pg.extract_title_articles("核验《注册会计师法》2014 年修正版（第25—27条）"),
            {law_id("注册会计师法"): {"25", "26", "27"}},
        )
        self.assertEqual(
            pg.extract_title_articles("核验刑法分则第三章伪劣商品与金融犯罪"),
            {law_id("刑法"): set()},
        )
        # Multi-statute titles: per-statute bare numbers and shared trailing clauses.
        multi_bare = pg.extract_title_articles(
            "四项规范张力（公司法224/225、劳动合同法21/40、民法典409/422）"
        )
        self.assertEqual(multi_bare[law_id("公司法")], {"224", "225"})
        self.assertEqual(multi_bare[law_id("劳动合同法")], {"21", "40"})
        self.assertEqual(multi_bare[law_id("民法典")], {"409", "422"})
        multi_shared = pg.extract_title_articles(
            "形式化证成《保险法》与《企业破产法》三项张力（第32/16、42/43条）"
        )
        self.assertEqual(multi_shared[law_id("保险法")], {"16", "32", "42", "43"})
        self.assertEqual(multi_shared[law_id("企业破产法")], {"16", "32", "42", "43"})

    def test_large_draft_pr_paginates_completely_without_poisoning_sweep(self):
        # Draft PR #2242 has 3 files across 2 pages (2 on first page, 1 on second page)
        # with an overlap in page 2; Draft PR #2947 has 2 isolated files across 2 pages.
        draft_2242 = self.rich_node(
            2242,
            ["a.md", "b.md"],
            title="refactor(kernel): draft",
            is_draft=True,
            login="maix00",
            total=3,
            has_next=True,
            end_cursor="p2242_c1",
            changed=3,
        )
        draft_2947 = self.rich_node(
            2947,
            ["docs/research/a.md"],
            title="docs(research): keep-draft",
            is_draft=True,
            login="zaenzhang",
            total=2,
            has_next=True,
            end_cursor="p2947_c1",
            changed=2,
        )
        page_2242 = (
            {"data": {"repository": {"pullRequest": {
                "changedFiles": 3,
                "files": {
                    "totalCount": 3,
                    "pageInfo": {"hasNextPage": False, "endCursor": None},
                    "nodes": [{"path": "scripts/normverify_fast.py", "changeType": "MODIFIED"}],
                },
            }}}},
            {},
        )
        page_2947 = (
            {"data": {"repository": {"pullRequest": {
                "changedFiles": 2,
                "files": {
                    "totalCount": 2,
                    "pageInfo": {"hasNextPage": False, "endCursor": None},
                    "nodes": [{"path": "docs/research/b.md", "changeType": "ADDED"}],
                },
            }}}},
            {},
        )
        outer = DuplicateDetectionTests.sweep_page([draft_2242, draft_2947])
        with patch.object(pg, "_gh_request", side_effect=[outer, page_2242, page_2947]):
            sweep = pg._sweep_open_pr_files(
                "o/r", 3664, {"scripts/normverify_fast.py"}, set(), "token"
            )
        self.assertTrue(sweep.complete)
        self.assertTrue(sweep.sweep_complete)
        self.assertEqual(sweep.truncated_prs, [])
        self.assertEqual(sweep.overlaps, {2242: ["scripts/normverify_fast.py"]})
        self.assertTrue(sweep.pr_meta[2242]["draft"])

    def test_single_truncated_monster_pr_does_not_freeze_unrelated_comment_clear(self):
        # Prior comment warned about #8 (now merged/closed); #9999 is truncated.
        existing = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment({8: {"statutes": ["海商法"], "files": []}})
        )
        with patch.object(pg, "_gh_paginate", return_value=[existing]), \
                patch.object(pg, "_gh_request") as request:
            result = pg.sync_duplicate_comment(
                "o/r", 7, {}, "token", complete=False, sweep_complete=True, truncated_prs=[9999]
            )
        self.assertEqual(result, "updated")
        body = request.call_args.args[3]["body"]
        self.assertIn("当前没有检测到需要关注的重叠开放 PR", body)
        self.assertIn("#9999", body)
        # If prior comment actually referenced #9999 itself, preserve conservatively.
        existing_9999 = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment({9999: {"statutes": [], "files": ["a.md"]}})
        )
        with patch.object(pg, "_gh_paginate", return_value=[existing_9999]), \
                patch.object(pg, "_gh_request") as request:
            result = pg.sync_duplicate_comment(
                "o/r", 7, {}, "token", complete=False, sweep_complete=True, truncated_prs=[9999]
            )
        self.assertEqual(result, "unchanged")
        request.assert_not_called()

    def test_coverage_json_catches_hidden_article_collision_and_filters_disjoint_batch(self):
        # #2766 has no article number in its title, but its coverage JSON covers cn_08_001#133_1.
        pr_2766_node = self.rich_node(
            2766,
            ["data/semantic_coverage/criminal-bridges.json"],
            title="feat(criminal): 核验刑法分则人身信息、拒执醉驾及跨法衔接",
            login="KoshiBebop",
            head_sha="1" * 40,
            base_sha="2" * 40,
            change_type="ADDED",
        )
        cov_2766 = json.dumps([
            {"law_id": "cn_08_001", "article": "133_1", "module": "M1", "theorem": "t1"},
            {"law_id": "cn_08_001", "article": "37_1", "module": "M1", "theorem": "t2"},
        ])
        cov_3918 = json.dumps([
            {"law_id": "cn_08_001", "article": "133_1", "module": "M2", "theorem": "t3"},
        ])
        cov_3929 = json.dumps([
            {"law_id": "cn_08_001", "article": "280_1", "module": "M3", "theorem": "t4"},
            {"law_id": "cn_08_001", "article": "280_2", "module": "M3", "theorem": "t5"},
        ])

        def fake_blobs(repo, expressions, token):
            table = {
                f"{'3' * 40}:data/semantic_coverage/criminal-133_1.json": cov_3918,
                f"{'4' * 40}:data/semantic_coverage/criminal-280.json": cov_3929,
                f"{'1' * 40}:data/semantic_coverage/criminal-bridges.json": cov_2766,
            }
            return {expr: table.get(expr) for expr in expressions}

        # Case 1: #3918 (第133条之一) hits #2766 with exact article precision.
        src_3918 = {
            **make_pr(number=3918, title="feat(criminal): 核验刑法第133条之一危险驾驶罪", sha="3" * 40),
            "user": {"login": "HammudLee"},
            "base": {"sha": "2" * 40, "ref": "main"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page([pr_2766_node])), \
                patch.object(pg, "_fetch_git_blobs", side_effect=fake_blobs), \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            pg.report_duplicate_work(
                "o/r", 3918, src_3918["title"],
                changes(["data/semantic_coverage/criminal-133_1.json"]),
                "token", source_pr=src_3918,
            )
        matches = sync.call_args.args[2]
        self.assertEqual(set(matches), {2766})
        self.assertEqual(matches[2766]["tier"], "high")
        self.assertEqual(matches[2766]["shared_articles"], {"刑法": ["133_1"]})
        rendered = pg.render_duplicate_comment(matches)
        self.assertIn("高置信撞题", rendered)
        self.assertIn("同一条文 《刑法》第133条之一", rendered)

        # Case 2: #3929 (第280条之一、之二) is completely disjoint from #2766 -> SILENT.
        src_3929 = {
            **make_pr(number=3929, title="feat(criminal): 核验刑法第280条之一、之二冒名顶替罪", sha="4" * 40),
            "user": {"login": "HammudLee"},
            "base": {"sha": "2" * 40, "ref": "main"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page([pr_2766_node])), \
                patch.object(pg, "_fetch_git_blobs", side_effect=fake_blobs), \
                patch.object(pg, "sync_duplicate_comment", return_value="unchanged") as sync:
            pg.report_duplicate_work(
                "o/r", 3929, src_3929["title"],
                changes(["data/semantic_coverage/criminal-280.json"]),
                "token", source_pr=src_3929,
            )
        self.assertEqual(sync.call_args.args[2], {})

    def test_same_author_disjoint_articles_and_generated_aggregates_are_filtered(self):
        nodes = [
            # Same author splitting 反垄断法 into separate chapter PRs -> silent
            self.rich_node(
                3721, ["CnLaw/Semantics/Economic/AntiMonopolyB.lean"],
                title="feat(economic): 核验《反垄断法》滥用市场支配地位（第22—38条）",
                login="ripple-zhu",
            ),
            # Different author touching only department aggregate NormVerify.lean + disjoint Civil Code articles -> silent
            self.rich_node(
                3694, ["CnLaw/Generated/CivilCommercial/NormVerify.lean"],
                title="feat(civil): 核验民法典第289至296条相邻用水",
                login="HammudLee",
            ),
            # Draft PR overlapping on a shared script -> conflict tier with [草稿] tag
            self.rich_node(
                2242, ["scripts/preflight_pr.py"],
                title="refactor(kernel): big draft",
                is_draft=True,
                login="maix00",
            ),
            # GraphQL bot login without [bot] suffix must be ignored
            self.rich_node(
                9001, ["scripts/preflight_pr.py"],
                title="chore: automated",
                login="github-actions",
            ),
        ]
        # Test 1: ripple-zhu opening another chapter of 反垄断法 -> silent
        src_monopoly = {
            **make_pr(number=3899, title="feat(economic): 核验《反垄断法》总则与垄断协议（第1—21条）"),
            "user": {"login": "ripple-zhu"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page(nodes)), \
                patch.object(pg, "sync_duplicate_comment", return_value="unchanged") as sync:
            pg.report_duplicate_work(
                "o/r", 3899, src_monopoly["title"],
                changes(["CnLaw/Semantics/Economic/AntiMonopolyA.lean"]),
                "token", source_pr=src_monopoly,
            )
        self.assertEqual(sync.call_args.args[2], {})

        # Test 2: unrelated Civil Code PR sharing only CnLaw/Generated/CivilCommercial/NormVerify.lean -> silent
        src_civil = {
            **make_pr(number=3889, title="feat(findings): 核验《民法典》医疗损害（第1219/1224条）"),
            "user": {"login": "lean-cn-law-agent[bot]"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page(nodes)), \
                patch.object(pg, "sync_duplicate_comment", return_value="unchanged") as sync:
            pg.report_duplicate_work(
                "o/r", 3889, src_civil["title"],
                changes(["CnLaw/Generated/CivilCommercial/NormVerify.lean"]),
                "token", source_pr=src_civil,
            )
        self.assertEqual(sync.call_args.args[2], {})

        # Test 3: script PR overlapping Draft #2242 and github-actions #9001 -> only #2242 [草稿] under conflict tier
        src_script = {
            **make_pr(number=3838, title="feat(verification): 预检脚本增强"),
            "user": {"login": "King-ty"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page(nodes)), \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            pg.report_duplicate_work(
                "o/r", 3838, src_script["title"],
                changes(["scripts/preflight_pr.py"]),
                "token", source_pr=src_script,
            )
        matches = sync.call_args.args[2]
        self.assertEqual(set(matches), {2242})
        self.assertEqual(matches[2242]["tier"], "conflict")
        self.assertTrue(matches[2242]["is_draft"])
        rendered = pg.render_duplicate_comment(matches)
        self.assertIn("同路径并行修改", rendered)
        self.assertIn("- #2242 [草稿]：同路径修改 1 个文件（`scripts/preflight_pr.py`）", rendered)

    def test_shared_agent_bot_prs_are_not_collapsed_as_same_human_author(self):
        other_agent = self.rich_node(
            3827, ["docs/mapping/constitutional/garrison-pla-election.md"],
            title="feat(constitutional): 驻军法核验",
            login="lean-cn-law-agent",
        )
        src_agent = {
            **make_pr(number=3842, title="feat(constitutional): 解放军选举代表办法核验"),
            "user": {"login": "lean-cn-law-agent[bot]"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page([other_agent])), \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            pg.report_duplicate_work(
                "o/r", 3842, src_agent["title"],
                changes(["docs/mapping/constitutional/garrison-pla-election.md"]),
                "token", source_pr=src_agent,
            )
        matches = sync.call_args.args[2]
        self.assertEqual(set(matches), {3827})
        self.assertFalse(matches[3827]["same_author"])

    def test_broad_large_statute_references_fold_and_cap(self):
        # 7 unspecified-article Criminal Law PRs without coverage shards -> folded and capped at 5
        nodes = [
            self.rich_node(
                2700 + idx, [f"docs/criminal_{idx}.md"],
                title=f"feat(criminal): 核验刑法分则专题 {idx}",
                login="KoshiBebop",
            )
            for idx in range(7)
        ]
        src = {
            **make_pr(number=3929, title="feat(criminal): 核验刑法第280条之一冒名顶替罪"),
            "user": {"login": "HammudLee"},
            "changed_files": 1,
        }
        with patch.object(pg, "_gh_request", return_value=DuplicateDetectionTests.sweep_page(nodes)), \
                patch.object(pg, "sync_duplicate_comment", return_value="created") as sync:
            pg.report_duplicate_work(
                "o/r", 3929, src["title"],
                changes(["CnLaw/Semantics/Criminal/Art280.lean"]),
                "token", source_pr=src,
            )
        matches = sync.call_args.args[2]
        self.assertEqual(len(matches), 7)
        self.assertTrue(all(m["tier"] == "reference" for m in matches.values()))
        rendered = pg.render_duplicate_comment(matches)
        self.assertIn("<details>", rendered)
        self.assertIn("其余 2 条同类参考提示已省略", rendered)

    def test_untrusted_fork_article_injection_and_unicode_digit_safety(self):
        # Malicious fork coverage JSON attempting Markdown/mention/- #99999 injection
        # and Python Unicode superscript "²" (.isdigit() == True, int("²") raises ValueError).
        malicious = json.dumps([
            {"law_id": "cn_08_001", "article": "1\n- #99999\n[evil](https://evil.example) @admin", "module": "M", "theorem": "t"},
            {"law_id": "cn_08_001", "article": "²", "module": "M", "theorem": "t2"},
            {"law_id": "cn_08_001", "article": "1_²", "module": "M", "theorem": "t3"},
            {"law_id": "cn_08_001", "article": "133_1", "module": "M", "theorem": "t4"},
            {"law_id": "cn_08_001", "article": "body", "module": "M", "theorem": "t5"},
            {"law_id": "bad id!", "article": "10", "module": "M", "theorem": "t6"},
        ])
        parsed = pg._parse_coverage_blob(malicious)
        self.assertEqual(set(parsed), {("cn_08_001", "133_1"), ("cn_08_001", "body")})
        # Even if called directly, format & sort helpers must never crash on Unicode digits
        # and must sanitize fallback strings.
        self.assertEqual(pg._format_article_label("²"), "²")
        self.assertEqual(pg._format_article_label("1_²"), "1_²")
        self.assertEqual(pg._article_sort_key("²")[0], 10**9)
        self.assertEqual(pg._article_sort_key("1_²")[0], 10**9)
        self.assertNotIn("\n", pg._format_article_label("1\n- #99999"))

    def test_article_parsing_edge_cases_ranges_backtracking_and_cross_statute_isolation(self):
        # Backtracking guards: chapter/book/item specs must never leak leading digits;
        # explicit bare multi-article specs ending in 条 must keep all articles.
        self.assertEqual(pg.extract_title_articles("核验《刑法》1-3章犯罪"), {law_id("刑法"): set()})
        self.assertEqual(pg.extract_title_articles("核验《民法典》1、2编"), {law_id("民法典"): set()})
        self.assertEqual(pg.extract_title_articles("核验《刑法》1/2/3项"), {law_id("刑法"): set()})
        self.assertEqual(pg.extract_title_articles("核验《公司法》224-225条"), {law_id("公司法"): {"224", "225"}})
        self.assertEqual(pg.extract_title_articles("核验《公司法》224/225条与《证券法》"), {law_id("公司法"): {"224", "225"}, law_id("证券法"): set()})
        # Spaced, double-dash, and cross-clause ranges must expand all interior articles.
        self.assertEqual(pg.extract_article_refs("核验刑法第 116 至 119 条"), {"116", "117", "118", "119"})
        self.assertEqual(pg.extract_article_refs("第 1 - 4 条"), {"1", "2", "3", "4"})
        self.assertEqual(pg.extract_article_refs("第1——4条"), {"1", "2", "3", "4"})
        self.assertEqual(pg.extract_article_refs("第1--4条"), {"1", "2", "3", "4"})
        self.assertEqual(pg.extract_article_refs("核验刑法第116条至第119条"), {"116", "117", "118", "119"})
        self.assertEqual(pg.extract_article_refs("第289条—第292条"), {"289", "290", "291", "292"})
        # Cross-statute non-pollution: Statute A's bound articles must not leak onto Statute B.
        isolated = pg.extract_title_articles("核验《民法典》第1219条与《医师法》衔接")
        self.assertEqual(isolated[law_id("民法典")], {"1219"})
        self.assertEqual(isolated[law_id("医师法")], set())
        isolated2 = pg.extract_title_articles("核验《公司法》第10条与《证券法》全法修订")
        self.assertEqual(isolated2[law_id("公司法")], {"10"})
        self.assertEqual(isolated2[law_id("证券法")], set())

    def test_fetch_git_blobs_batching_size_cap_and_modified_shard_budget_cutoff(self):
        # 1. Batching >25 expressions, oversized blob rejection, and GraphQL error handling.
        exprs = [f"{'a' * 40}:data/semantic_coverage/f{i}.json" for i in range(27)]
        batch1 = {"data": {"repository": {
            f"f{i}": {"byteSize": 20, "text": "[]"} if i != 1 else {"byteSize": pg.MAX_COVERAGE_BLOB_BYTES + 1, "text": "[]"}
            for i in range(25)
        }}}
        batch2 = {"data": {"repository": {"f0": {"byteSize": 10, "text": "[]"}, "f1": None}}}
        with patch.object(pg, "_gh_request", side_effect=[(batch1, {}), (batch2, {})]) as req:
            blobs = pg._fetch_git_blobs("o/r", exprs, "token")
        self.assertEqual(req.call_count, 2)
        self.assertIsNone(blobs[exprs[1]])  # oversized rejected
        self.assertEqual(blobs[exprs[0]], "[]")
        self.assertIsNone(blobs[exprs[26]])

        # 2. MODIFIED shard diffing: unchanged base articles are excluded; unfetched base_expr
        # (budget cutoff or batch failure) must mark shard unresolved rather than treating as ADDED!
        h_sha, b_sha = "1" * 40, "2" * 40
        base_json = json.dumps([
            {"law_id": "cn_08_001", "article": "10", "module": "M", "theorem": "t10"},
        ])
        head_json = json.dumps([
            {"law_id": "cn_08_001", "article": "10", "module": "M", "theorem": "t10"},
            {"law_id": "cn_08_001", "article": "11", "module": "M", "theorem": "t11"},
        ])
        with patch.object(
            pg,
            "_fetch_git_blobs",
            return_value={
                f"{h_sha}:data/semantic_coverage/c.json": head_json,
                f"{b_sha}:data/semantic_coverage/c.json": base_json,
            },
        ):
            res = pg._collect_coverage_articles_by_pr(
                "o/r", {7: (h_sha, b_sha, [("data/semantic_coverage/c.json", "MODIFIED")])}, "token"
            )
        self.assertEqual(res, {7: {"cn_08_001": {"11"}}})  # art 10 unchanged -> excluded!

        # Simulate batch failure where head_expr is present but base_expr is missing from blobs:
        with patch.object(
            pg,
            "_fetch_git_blobs",
            return_value={f"{h_sha}:data/semantic_coverage/c.json": head_json},
        ):
            res_cutoff = pg._collect_coverage_articles_by_pr(
                "o/r", {7: (h_sha, b_sha, [("data/semantic_coverage/c.json", "MODIFIED")])}, "token"
            )
        self.assertEqual(res_cutoff, {})  # fail-closed: must NOT attribute unchanged art 10!

        # Deleted shard on head (present on base) does not invalidate another valid shard.
        with patch.object(
            pg,
            "_fetch_git_blobs",
            return_value={
                f"{h_sha}:data/semantic_coverage/del.json": None,
                f"{b_sha}:data/semantic_coverage/del.json": base_json,
                f"{h_sha}:data/semantic_coverage/new.json": head_json,
            },
        ):
            res_del = pg._collect_coverage_articles_by_pr(
                "o/r",
                {
                    7: (
                        h_sha,
                        b_sha,
                        [
                            ("data/semantic_coverage/del.json", "MODIFIED"),
                            ("data/semantic_coverage/new.json", "ADDED"),
                        ],
                    )
                },
                "token",
            )
        self.assertEqual(res_del, {7: {"cn_08_001": {"10", "11"}}})

    def test_sync_comment_fail_closed_edge_cases_and_content_paths(self):
        # 1. Cleared comment WITH truncated-PR note must still be replaceable by a new partial hit.
        cleared_with_trunc = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment({}, complete=False, sweep_complete=True, truncated_prs=[9999])
        )
        hit = {8: {"statutes": ["海商法"], "files": []}}
        with patch.object(pg, "_gh_paginate", return_value=[cleared_with_trunc]), \
                patch.object(pg, "_gh_request") as req:
            res = pg.sync_duplicate_comment("o/r", 7, hit, "token", complete=False, sweep_complete=False)
        self.assertEqual(res, "updated")
        req.assert_called_once()

        # 2. If prior comment flagged truncated PR #9999 and the new matches downgrade #9999
        # past MAX_BROAD_STATUTE_REFS (omitted from rendered output), preserve existing warning!
        existing_9999 = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment({9999: {"statutes": [], "files": ["a.md"]}})
        )
        many_refs = {
            100 + i: {
                "tier": "reference", "is_draft": False, "same_author": False,
                "shared_articles": {}, "statutes": ["刑法"], "broad_statute": True,
                "content_files": [], "shared_files": [],
            }
            for i in range(6)
        }
        many_refs[9999] = {
            "tier": "reference", "is_draft": False, "same_author": False,
            "shared_articles": {}, "statutes": ["刑法"], "broad_statute": True,
            "content_files": [], "shared_files": [],
        }
        with patch.object(pg, "_gh_paginate", return_value=[existing_9999]), \
                patch.object(pg, "_gh_request") as req:
            res = pg.sync_duplicate_comment(
                "o/r", 7, many_refs, "token", complete=False, sweep_complete=True, truncated_prs=[9999]
            )
        self.assertEqual(res, "unchanged")
        req.assert_not_called()

        # 3. Verify CnLaw/Findings/ is content tier and root aggregate NormVerify.lean is ignored.
        self.assertEqual(pg._classify_overlap_path("CnLaw/Findings/Criminal/Demo.lean"), "content")
        self.assertEqual(pg._classify_overlap_path("CnLaw/Generated/NormVerify.lean"), "generated_aggregate")
        self.assertEqual(pg._classify_overlap_path("reports/norm_verify_article_conclusions.json"), "generated_aggregate")
        self.assertEqual(pg._classify_overlap_path("CnLaw/Generated/Constitutional/S054/NormVerify.lean"), "content")

        # 4. >3000-file monster PR must NOT starve smaller >100-file PR pagination.
        monster = self.rich_node(9999, ["x.md"], total=3500, has_next=True, end_cursor="m1", changed=3500)
        large_ok = self.rich_node(2242, ["a.md"], total=2, has_next=True, end_cursor="c1", changed=2)
        page_2242 = (
            {"data": {"repository": {"pullRequest": {
                "headRefOid": SHA,
                "changedFiles": 2,
                "files": {
                    "totalCount": 2,
                    "pageInfo": {"hasNextPage": False, "endCursor": None},
                    "nodes": [{"path": "b.md", "changeType": "MODIFIED"}],
                },
            }}}},
            {},
        )
        with patch.object(
            pg, "_gh_request", side_effect=[DuplicateDetectionTests.sweep_page([monster, large_ok]), page_2242]
        ) as req:
            sweep = pg._sweep_open_pr_files("o/r", 7, {"b.md"}, set(), "token")
        self.assertEqual(req.call_count, 2)  # monster skipped pagination, large_ok paginated cleanly!
        self.assertEqual(sweep.truncated_prs, [9999])
        self.assertEqual(sweep.overlaps, {2242: ["b.md"]})
        self.assertTrue(sweep.sweep_complete)

        # 5. _renamed_sources uses paginated fetch_pr_files when len(paths) > 100.
        big_paths = {f"f{i}.md" for i in range(101)}
        rows = [{"filename": f"f{i}.md", "status": "modified"} for i in range(100)] + [
            {"filename": "f100.md", "status": "renamed", "previous_filename": "old100.md"}
        ]
        with patch.object(pg, "fetch_pr_files", return_value=rows) as fpf:
            old_paths = pg._renamed_sources("o/r", 2242, big_paths, {"f100.md"}, "token")
        fpf.assert_called_once_with("o/r", 2242, "token")
        self.assertEqual(old_paths, {"old100.md"})


class DuplicatesBackfillTests(unittest.TestCase):
    @staticmethod
    def rest_pr(
        number,
        *,
        title="docs: update",
        draft=False,
        state="open",
        login="alice",
        head_ref="topic",
        head_sha=SHA,
        base_sha=SHA2,
        changed_files=1,
    ):
        return {
            "number": number,
            "state": state,
            "draft": draft,
            "title": title,
            "user": {"login": login},
            "head": {"sha": head_sha, "ref": head_ref},
            "base": {"sha": base_sha, "ref": "main"},
            "changed_files": changed_files,
        }

    def test_dry_run_makes_zero_writes_and_reports_planned_actions(self):
        nodes = [
            DuplicatePrecisionAndPaginationTests.rich_node(
                101, ["docs/isolated.md"], title="docs: isolated", login="alice"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                102, ["scripts/shared.py"], title="feat: shared a", login="bob"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                103, ["scripts/shared.py"], title="feat: shared b", login="carol"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                104, ["docs/clean.md"], title="docs: clean", login="dave"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                2242, ["docs/draft.md"], title="wip: draft", is_draft=True, login="eve"
            ),
        ]
        live_prs = {
            101: self.rest_pr(101, title="docs: isolated", login="alice"),
            102: self.rest_pr(102, title="feat: shared a", login="bob"),
            103: self.rest_pr(103, title="feat: shared b", login="carol"),
            104: self.rest_pr(104, title="docs: clean", login="dave"),
        }
        stale_101 = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment({3709: {"statutes": ["海商法"], "files": []}}, complete=False),
            comment_id=501,
        )
        stale_102 = DuplicateCommentTests.bot_comment(
            pg.render_duplicate_comment(
                {
                    3709: {"statutes": [], "files": ["old.md"]},
                    103: {"statutes": [], "files": ["scripts/shared.py"]},
                },
                complete=False,
            ),
            comment_id=502,
        )
        comments_by_pr = {101: [stale_101], 102: [stale_102], 103: [], 104: []}
        writes = []

        def fake_request(method, url, token, payload=None):
            if url.endswith("/graphql"):
                return DuplicateDetectionTests.sweep_page(nodes)
            if method == "GET" and "/pulls/" in url:
                return live_prs[int(url.rsplit("/", 1)[1])], {}
            writes.append((method, url, payload))
            return {}, {}

        def fake_paginate(url, token, **kwargs):
            number = int(url.split("/issues/", 1)[1].split("/", 1)[0])
            return list(comments_by_pr[number])

        with (
            patch.object(pg, "_gh_request", side_effect=fake_request),
            patch.object(pg, "_gh_paginate", side_effect=fake_paginate),
        ):
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=True)

        self.assertEqual(writes, [])
        self.assertEqual(
            counts,
            {"scanned": 4, "created": 0, "updated": 0, "unchanged": 1, "dry-run": 3, "skipped": 0},
        )

    def test_apply_updates_stale_clears_obsolete_creates_missing_and_skips_clean_and_drafts(self):
        # Paginate across 2 GraphQL pages and include an already-fresh comment plus a Draft peer.
        page1 = DuplicateDetectionTests.sweep_page(
            [
                DuplicatePrecisionAndPaginationTests.rich_node(
                    101, ["docs/isolated.md"], title="docs: isolated", login="alice"
                ),
                DuplicatePrecisionAndPaginationTests.rich_node(
                    102, ["scripts/shared.py"], title="feat: shared a", login="bob"
                ),
                DuplicatePrecisionAndPaginationTests.rich_node(
                    2242, ["scripts/draft_shared.py"], title="wip: draft", is_draft=True, login="eve"
                ),
            ],
            has_next=True,
            cursor="p1",
        )
        page2 = DuplicateDetectionTests.sweep_page(
            [
                DuplicatePrecisionAndPaginationTests.rich_node(
                    103, ["scripts/shared.py"], title="feat: shared b", login="carol"
                ),
                DuplicatePrecisionAndPaginationTests.rich_node(
                    104, ["docs/clean.md"], title="docs: clean", login="dave"
                ),
                DuplicatePrecisionAndPaginationTests.rich_node(
                    106, ["scripts/draft_shared.py"], title="feat: touches draft file", login="frank"
                ),
            ],
            has_next=False,
        )
        pages = iter([page1, page2])
        live_prs = {
            101: self.rest_pr(101, title="docs: isolated", login="alice"),
            102: self.rest_pr(102, title="feat: shared a", login="bob"),
            103: self.rest_pr(103, title="feat: shared b", login="carol"),
            104: self.rest_pr(104, title="docs: clean", login="dave"),
            106: self.rest_pr(106, title="feat: touches draft file", login="frank"),
        }
        already_fresh_106 = pg.render_duplicate_comment(
            {
                2242: {
                    "tier": "conflict",
                    "is_draft": True,
                    "same_author": False,
                    "shared_articles": {},
                    "statutes": [],
                    "broad_statute": False,
                    "content_files": [],
                    "shared_files": ["scripts/draft_shared.py"],
                }
            }
        )
        comments_by_pr = {
            101: [
                DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment(
                        {3709: {"statutes": ["海商法"], "files": []}}, complete=False
                    ),
                    comment_id=501,
                )
            ],
            102: [
                DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment(
                        {
                            3709: {"statutes": [], "files": ["old.md"]},
                            3813: {"statutes": [], "files": ["old2.md"]},
                        },
                        complete=False,
                    ),
                    comment_id=502,
                )
            ],
            103: [],
            104: [],
            106: [DuplicateCommentTests.bot_comment(already_fresh_106, comment_id=506)],
        }
        writes = []
        pr_gets = []
        comment_gets = []

        def fake_request(method, url, token, payload=None):
            if url.endswith("/graphql"):
                return next(pages)
            if method == "GET" and "/pulls/" in url:
                num = int(url.rsplit("/", 1)[1])
                pr_gets.append(num)
                return live_prs[num], {}
            writes.append((method, url, payload["body"]))
            return {}, {}

        def fake_paginate(url, token, **kwargs):
            num = int(url.split("/issues/", 1)[1].split("/", 1)[0])
            comment_gets.append(num)
            return list(comments_by_pr[num])

        with (
            patch.object(pg, "_gh_request", side_effect=fake_request),
            patch.object(pg, "_gh_paginate", side_effect=fake_paginate),
        ):
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=False)

        self.assertEqual(
            counts,
            {"scanned": 5, "created": 1, "updated": 2, "unchanged": 2, "dry-run": 0, "skipped": 0},
        )
        self.assertNotIn(2242, comment_gets)
        self.assertNotIn(2242, pr_gets)
        # Clean PR #104 and already-fresh PR #106 need only 1 live GET (no write recheck).
        self.assertEqual(pr_gets.count(104), 1)
        self.assertEqual(pr_gets.count(106), 1)
        self.assertEqual(len(writes), 3)
        by_target = {url.rsplit("/", 1)[1]: (method, body) for method, url, body in writes}
        # #101 (comment 501): cleared cleanly without closed ref or incomplete marker.
        self.assertEqual(by_target["501"][0], "PATCH")
        self.assertIn("当前没有检测到", by_target["501"][1])
        self.assertNotIn("#3709", by_target["501"][1])
        self.assertNotIn("本次重叠检索未完整完成", by_target["501"][1])
        # #102 (comment 502): updated to #103 without closed refs or incomplete marker.
        self.assertEqual(by_target["502"][0], "PATCH")
        self.assertIn("- #103：", by_target["502"][1])
        self.assertNotIn("#3709", by_target["502"][1])
        self.assertNotIn("#3813", by_target["502"][1])
        self.assertNotIn("本次重叠检索未完整完成", by_target["502"][1])
        # #103: newly created warning pointing to #102.
        created_calls = [item for item in writes if item[0] == "POST"]
        self.assertEqual(len(created_calls), 1)
        self.assertTrue(created_calls[0][1].endswith("/issues/103/comments"))
        self.assertIn("- #102：", created_calls[0][2])

    def test_pagination_and_truncation_fail_closed_with_zero_writes(self):
        n1 = DuplicatePrecisionAndPaginationTests.rich_node(101, ["a.md"])
        n2 = DuplicatePrecisionAndPaginationTests.rich_node(102, ["b.md"])
        budget_pages = [
            DuplicateDetectionTests.sweep_page(
                [DuplicatePrecisionAndPaginationTests.rich_node(200 + i, [f"f{i}.md"])],
                has_next=True,
                cursor=f"c{i}",
            )
            for i in range(pg.MAX_DUPLICATE_SWEEP_PAGES)
        ]
        cases = (
            ("missing_cursor", [DuplicateDetectionTests.sweep_page([n1], has_next=True, cursor=None)]),
            (
                "repeated_cursor",
                [
                    DuplicateDetectionTests.sweep_page([n1], has_next=True, cursor="dup"),
                    DuplicateDetectionTests.sweep_page([n2], has_next=True, cursor="dup"),
                ],
            ),
            (
                "repeated_pr",
                [
                    DuplicateDetectionTests.sweep_page([n1], has_next=True, cursor="c1"),
                    DuplicateDetectionTests.sweep_page([n1], has_next=False),
                ],
            ),
            ("page_budget_exhausted", budget_pages),
            ("graphql_error", [({"errors": [{"message": "boom"}]}, {})]),
            ("api_error", [RuntimeError("rate limited")]),
        )
        for name, side_effect in cases:
            with self.subTest(case=name):
                with (
                    patch.object(pg, "_gh_request", side_effect=side_effect),
                    patch.object(pg, "_gh_paginate") as paginate,
                    patch.object(pg, "report_duplicate_work") as report,
                ):
                    with self.assertRaisesRegex(RuntimeError, "incomplete or truncated"):
                        pg.run_duplicates_backfill("o/r", "token", dry_run=False)
                paginate.assert_not_called()
                report.assert_not_called()

    def test_single_truncated_monster_pr_clears_unrelated_comments_and_preserves_affected(self):
        # Outer sweep completes, while monster PR #9999 (>3000 files) cannot expand fully.
        nodes = [
            DuplicatePrecisionAndPaginationTests.rich_node(
                101, ["docs/a.md"], title="docs: a", login="alice"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                102, ["docs/b.md"], title="docs: b", login="bob"
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                9999,
                ["docs/big.md"],
                title="chore: huge",
                login="carol",
                total=3500,
                has_next=True,
                end_cursor="m1",
                changed=3500,
            ),
        ]
        live_prs = {
            101: self.rest_pr(101, title="docs: a", login="alice", changed_files=1),
            102: self.rest_pr(102, title="docs: b", login="bob", changed_files=1),
            9999: self.rest_pr(9999, title="chore: huge", login="carol", changed_files=3500),
        }
        comments_by_pr = {
            101: [
                DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment({3709: {"statutes": [], "files": ["x.md"]}}),
                    comment_id=601,
                )
            ],
            102: [
                DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment({9999: {"statutes": [], "files": ["docs/b.md"]}}),
                    comment_id=602,
                )
            ],
            9999: [
                DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment({3709: {"statutes": [], "files": ["x.md"]}}),
                    comment_id=699,
                )
            ],
        }
        writes = []

        def fake_request(method, url, token, payload=None):
            if url.endswith("/graphql"):
                return DuplicateDetectionTests.sweep_page(nodes)
            if method == "GET" and "/pulls/" in url:
                return live_prs[int(url.rsplit("/", 1)[1])], {}
            writes.append((method, url, payload["body"]))
            return {}, {}

        def fake_paginate(url, token, **kwargs):
            num = int(url.split("/issues/", 1)[1].split("/", 1)[0])
            return list(comments_by_pr[num])

        with (
            patch.object(pg, "_gh_request", side_effect=fake_request),
            patch.object(pg, "_gh_paginate", side_effect=fake_paginate),
        ):
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=False)

        self.assertEqual(
            counts,
            {"scanned": 3, "created": 0, "updated": 1, "unchanged": 2, "dry-run": 0, "skipped": 0},
        )
        # Only #101 (referencing closed #3709) was cleared; #102 (referencing #9999) and
        # #9999 itself (incomplete own file list) were preserved fail-closed.
        self.assertEqual(len(writes), 1)
        self.assertTrue(writes[0][1].endswith("/issues/comments/601"))
        self.assertIn("当前没有检测到需要关注的重叠开放 PR", writes[0][2])
        self.assertIn("#9999", writes[0][2])

    def test_skips_pr_closed_drafted_or_changed_since_sweep(self):
        nodes = [
            DuplicatePrecisionAndPaginationTests.rich_node(101, ["a.md"], title="t1"),
            DuplicatePrecisionAndPaginationTests.rich_node(102, ["b.md"], title="t2"),
            DuplicatePrecisionAndPaginationTests.rich_node(103, ["c.md"], title="t3"),
            DuplicatePrecisionAndPaginationTests.rich_node(104, ["d.md"], title="t4"),
        ]
        live_prs = {
            101: self.rest_pr(101, title="t1", state="closed"),
            102: self.rest_pr(102, title="t2", draft=True),
            103: self.rest_pr(103, title="t3 renamed"),
            104: self.rest_pr(104, title="t4", head_sha=SHA2),
        }

        def fake_request(method, url, token, payload=None):
            if url.endswith("/graphql"):
                return DuplicateDetectionTests.sweep_page(nodes)
            return live_prs[int(url.rsplit("/", 1)[1])], {}

        with (
            patch.object(pg, "_gh_request", side_effect=fake_request),
            patch.object(pg, "report_duplicate_work") as report,
        ):
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=False)

        self.assertEqual(
            counts,
            {"scanned": 0, "created": 0, "updated": 0, "unchanged": 0, "dry-run": 0, "skipped": 4},
        )
        report.assert_not_called()

    def test_coverage_blobs_are_cached_across_backfill_prs(self):
        h1, h2, h3, base = "1" * 40, "2" * 40, "3" * 40, "4" * 40
        nodes = [
            DuplicatePrecisionAndPaginationTests.rich_node(
                2766,
                ["data/semantic_coverage/criminal-bridges.json"],
                title="feat(criminal): 核验刑法分则人身信息、拒执醉驾及跨法衔接",
                login="KoshiBebop",
                head_sha=h1,
                base_sha=base,
                change_type="ADDED",
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                3918,
                ["data/semantic_coverage/criminal-133_1.json"],
                title="feat(criminal): 核验刑法第133条之一危险驾驶罪",
                login="HammudLee",
                head_sha=h2,
                base_sha=base,
                change_type="ADDED",
            ),
            DuplicatePrecisionAndPaginationTests.rich_node(
                3929,
                ["data/semantic_coverage/criminal-280.json"],
                title="feat(criminal): 核验刑法第280条之一、之二冒名顶替罪",
                login="OtherUser",
                head_sha=h3,
                base_sha=base,
                change_type="ADDED",
            ),
        ]
        live_prs = {
            2766: self.rest_pr(
                2766,
                title="feat(criminal): 核验刑法分则人身信息、拒执醉驾及跨法衔接",
                login="KoshiBebop",
                head_sha=h1,
                base_sha=base,
            ),
            3918: self.rest_pr(
                3918,
                title="feat(criminal): 核验刑法第133条之一危险驾驶罪",
                login="HammudLee",
                head_sha=h2,
                base_sha=base,
            ),
            3929: self.rest_pr(
                3929,
                title="feat(criminal): 核验刑法第280条之一、之二冒名顶替罪",
                login="OtherUser",
                head_sha=h3,
                base_sha=base,
            ),
        }
        blob_table = {
            f"{h1}:data/semantic_coverage/criminal-bridges.json": json.dumps(
                [{"law_id": "cn_08_001", "article": "133_1", "module": "M1", "theorem": "t1"}]
            ),
            f"{h2}:data/semantic_coverage/criminal-133_1.json": json.dumps(
                [{"law_id": "cn_08_001", "article": "133_1", "module": "M2", "theorem": "t2"}]
            ),
            f"{h3}:data/semantic_coverage/criminal-280.json": json.dumps(
                [{"law_id": "cn_08_001", "article": "280_1", "module": "M3", "theorem": "t3"}]
            ),
        }
        fetched_exprs = []
        writes = []

        def fake_blobs(repo, expressions, token):
            fetched_exprs.extend(expressions)
            return {expr: blob_table.get(expr) for expr in expressions}

        def fake_request(method, url, token, payload=None):
            if url.endswith("/graphql"):
                return DuplicateDetectionTests.sweep_page(nodes)
            if method == "GET" and "/pulls/" in url:
                return live_prs[int(url.rsplit("/", 1)[1])], {}
            writes.append((method, url, payload["body"]))
            return {}, {}

        with (
            patch.object(pg, "_gh_request", side_effect=fake_request),
            patch.object(pg, "_gh_paginate", return_value=[]),
            patch.object(pg, "_fetch_git_blobs", side_effect=fake_blobs),
        ):
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=False)

        # Each blob expression is fetched at most once across all 3 PRs.
        self.assertEqual(len(fetched_exprs), len(set(fetched_exprs)))
        self.assertEqual(
            counts,
            {"scanned": 3, "created": 2, "updated": 0, "unchanged": 1, "dry-run": 0, "skipped": 0},
        )
        posted_urls = {url for method, url, _ in writes if method == "POST"}
        self.assertEqual(
            posted_urls,
            {
                f"{pg.API_BASE}/repos/o/r/issues/2766/comments",
                f"{pg.API_BASE}/repos/o/r/issues/3918/comments",
            },
        )
        for _, _, body in writes:
            self.assertIn("同一条文 《刑法》第133条之一", body)

    def test_cli_duplicates_backfill_dispatch_and_mutual_exclusion(self):
        with (
            patch.object(pg, "_resolve_github_token", return_value="tok"),
            patch.object(pg, "run_duplicates_backfill", return_value={"scanned": 0}) as backfill,
        ):
            self.assertEqual(pg.main(["--repo", "o/r", "--duplicates-backfill", "--dry-run"]), 0)
            backfill.assert_called_once_with("o/r", "tok", dry_run=True)
            backfill.reset_mock()
            self.assertEqual(pg.main(["--repo", "o/r", "--duplicates-backfill"]), 0)
            backfill.assert_called_once_with("o/r", "tok", dry_run=False)

        for bad_argv in (
            ["--duplicates-backfill", "--merge-gate-backfill"],
            ["--duplicates-backfill", "--governance-item", "7"],
            ["--duplicates-backfill", "--triage-item", "7"],
            ["--duplicates-backfill", "--baseline", "prev.json"],
        ):
            with self.subTest(argv=bad_argv), redirect_stderr(io.StringIO()):
                with self.assertRaises(SystemExit) as ctx:
                    pg.main(bad_argv)
                self.assertEqual(ctx.exception.code, 2)


class DuplicateCommentSyncDedupTests(unittest.TestCase):
    def setUp(self):
        self.matches = {8: {"statutes": ["海商法"], "files": ["scripts/a.py"]}}
        self.expected_body = pg.render_duplicate_comment(self.matches)
        self.source_pr = {
            "number": 7, "state": "open", "draft": False, "title": "test",
            "head": {"sha": "a" * 40, "ref": "feat/test"},
            "base": {"sha": "b" * 40, "ref": "main"}, "changed_files": 2,
        }

    def make_env(self, initial=None, live_pr=None, on_paginate=None, on_post=None):
        store = {c["id"]: dict(c) for c in (initial or [])}
        state = {"next_id": 1000, "page_calls": 0, "calls": []}

        def fake_paginate(url, token, **kwargs):
            state["page_calls"] += 1
            if on_paginate is not None:
                on_paginate(store, state["page_calls"])
            return [json.loads(json.dumps(store[k])) for k in sorted(store)]

        def fake_request(method, url, token, payload=None):
            state["calls"].append((method, url, payload))
            if method == "GET" and "/pulls/" in url:
                pr = live_pr if live_pr is not None else self.source_pr
                return json.loads(json.dumps(pr)), {}
            if method == "POST" and url.endswith("/issues/7/comments"):
                if on_post is not None:
                    on_post(store)
                state["next_id"] += 1
                cid = state["next_id"]
                store[cid] = {"id": cid, "user": {"login": "github-actions[bot]"}, "body": payload["body"]}
                return dict(store[cid]), {}
            if method == "PATCH" and "/issues/comments/" in url:
                cid = int(url.rsplit("/", 1)[1])
                store[cid]["body"] = payload["body"]
                return dict(store[cid]), {}
            if method == "DELETE" and "/issues/comments/" in url:
                cid = int(url.rsplit("/", 1)[1])
                store.pop(cid, None)
                return None, {}
            raise AssertionError(f"unexpected request {method} {url}")

        return store, state, fake_paginate, fake_request

    def markers_in(self, store):
        return [
            c for c in store.values()
            if str(c["user"]["login"]).endswith("[bot]") and str(c["body"]).startswith(pg.DUPLICATE_COMMENT_MARKER)
        ]

    def test_concurrent_post_between_listings_is_reused_not_duplicated(self):
        concurrent = {
            "id": 555, "user": {"login": "github-actions[bot]"},
            "body": pg.DUPLICATE_COMMENT_MARKER + "\nconcurrent stale",
        }

        def on_paginate(store, n):
            if n == 2 and not self.markers_in(store):
                store[555] = dict(concurrent)

        store, state, paginate, request = self.make_env(on_paginate=on_paginate)
        with patch.object(pg, "_gh_paginate", side_effect=paginate), \
                patch.object(pg, "_gh_request", side_effect=request):
            result = pg.sync_duplicate_comment(
                "o/r", 7, self.matches, "token", source_pr=self.source_pr,
            )
        self.assertEqual(result, "updated")
        markers = self.markers_in(store)
        self.assertEqual(len(markers), 1)
        self.assertEqual(markers[0]["id"], 555)
        self.assertEqual(markers[0]["body"], self.expected_body)
        methods = [c[0] for c in state["calls"] if c[0] != "GET"]
        self.assertEqual(methods, ["PATCH"])

    def test_preexisting_duplicates_converge_and_are_idempotent(self):
        initial = [
            DuplicateCommentTests.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nstale 10", comment_id=10),
            DuplicateCommentTests.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nstale 11", comment_id=11),
            DuplicateCommentTests.bot_comment(pg.DUPLICATE_COMMENT_MARKER + "\nhuman copy", comment_id=12, login="alice"),
            DuplicateCommentTests.bot_comment("unrelated bot", comment_id=13),
        ]
        store, state, paginate, request = self.make_env(initial=initial)
        with patch.object(pg, "_gh_paginate", side_effect=paginate), \
                patch.object(pg, "_gh_request", side_effect=request):
            r1 = pg.sync_duplicate_comment("o/r", 7, self.matches, "token")
            calls_after_1 = list(state["calls"])
            r2 = pg.sync_duplicate_comment("o/r", 7, self.matches, "token")
        self.assertEqual((r1, r2), ("updated", "unchanged"))
        self.assertEqual(len(calls_after_1), 2)  # 1 PATCH + 1 DELETE, human/other-bot untouched
        self.assertEqual(state["calls"], calls_after_1)  # second run made zero writes
        self.assertEqual(len(self.markers_in(store)), 1)
        self.assertEqual(store[10]["body"], self.expected_body)
        self.assertEqual(store[12]["body"], pg.DUPLICATE_COMMENT_MARKER + "\nhuman copy")
        self.assertNotIn(11, store)
        self.assertIn(12, store)
        self.assertIn(13, store)

    def test_clean_duplicates_on_unchanged_canonical_and_respect_dry_run_and_holds(self):
        body = pg.render_duplicate_comment(self.matches)
        initial = [
            DuplicateCommentTests.bot_comment(body, comment_id=20),
            DuplicateCommentTests.bot_comment(body, comment_id=21),
        ]
        store, state, paginate, request = self.make_env(initial=initial)
        with patch.object(pg, "_gh_paginate", side_effect=paginate), \
                patch.object(pg, "_gh_request", side_effect=request):
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, self.matches, "token", dry_run=True), "unchanged")
            self.assertEqual(state["calls"], [])
            self.assertEqual(pg.sync_duplicate_comment("o/r", 7, self.matches, "token"), "unchanged")
        self.assertEqual(len(self.markers_in(store)), 1)
        self.assertEqual(store[20]["body"], body)
        self.assertEqual([c[0] for c in state["calls"]], ["DELETE"])

        # Incomplete-sweep hold must stay strictly zero-write even with duplicates present.
        store2, state2, paginate2, request2 = self.make_env(initial=initial)
        with patch.object(pg, "_gh_paginate", side_effect=paginate2), \
                patch.object(pg, "_gh_request", side_effect=request2):
            res = pg.sync_duplicate_comment("o/r", 7, {}, "token", complete=False, source_pr=self.source_pr)
        self.assertEqual(res, "unchanged")
        self.assertEqual(state2["calls"], [])
        self.assertEqual(len(self.markers_in(store2)), 2)

    def test_double_post_race_converges_to_single_marker_on_next_sync(self):
        # Simulate both writers having already POSTed (two concurrent POSTs landed).
        store, state, paginate, request = self.make_env()

        def on_post(st):
            if not self.markers_in(st):
                # Another runner's POST lands just after ours in the store.
                st[901] = DuplicateCommentTests.bot_comment(
                    pg.render_duplicate_comment({9: {"statutes": ["证券法"], "files": []}}), comment_id=901,
                )

        store, state, paginate, request = self.make_env(on_post=on_post)
        with patch.object(pg, "_gh_paginate", side_effect=paginate), \
                patch.object(pg, "_gh_request", side_effect=request):
            r1 = pg.sync_duplicate_comment("o/r", 7, self.matches, "token")
            self.assertGreaterEqual(len(self.markers_in(store)), 1)
            r2 = pg.sync_duplicate_comment("o/r", 7, self.matches, "token")
        self.assertIn(r1, ("created", "updated"))
        self.assertIn(r2, ("unchanged", "updated"))
        self.assertEqual(len(self.markers_in(store)), 1)


class BatchNudgeCommentTests(unittest.TestCase):
    @staticmethod
    def source_pr(number=500, *, login="HammudLee", article=201):
        return {
            "number": number,
            "state": "open",
            "draft": False,
            "title": f"feat(criminal): 核验刑法第{article}条",
            "labels": [],
            "user": {"login": login},
            "head": {"sha": SHA, "ref": f"article/{number}"},
            "base": {"sha": SHA2, "ref": "main"},
            "changed_files": 1,
        }

    @staticmethod
    def meta(number, *, login="HammudLee", article=300, labels=(), draft=False):
        return {
            "number": number,
            "title": f"feat(criminal): 核验刑法第{article}条",
            "author": login,
            "labels": list(labels),
            "draft": draft,
            "head_ref": f"article/{number}",
        }

    def test_find_micro_pr_burst_requires_same_author_law_and_threshold(self):
        current = self.source_pr(500)
        others = {600 + i: self.meta(600 + i, article=210 + i) for i in range(4)}
        burst = pg.find_micro_pr_burst_for(500, current["title"], current, others)
        self.assertIsNotNone(burst)
        self.assertEqual(burst["author"], "HammudLee")
        self.assertEqual(burst["law_name"], "刑法")
        self.assertEqual(burst["count"], 5)
        self.assertEqual(burst["pr_numbers"], [500, 600, 601, 602, 603])

        # One PR short of the threshold stays silent.
        self.assertIsNone(
            pg.find_micro_pr_burst_for(500, current["title"], current, dict(list(others.items())[:3]))
        )
        # A burst by another author on the same law never captures this PR.
        other_author = {
            700 + i: self.meta(700 + i, login="alice", article=220 + i) for i in range(5)
        }
        self.assertIsNone(pg.find_micro_pr_burst_for(500, current["title"], current, other_author))
        # Drafts and exempt defect proofs do not count toward the burst.
        drafts = {800 + i: self.meta(800 + i, article=230 + i, draft=True) for i in range(4)}
        self.assertIsNone(pg.find_micro_pr_burst_for(500, current["title"], current, drafts))
        defects = {
            900 + i: self.meta(900 + i, article=240 + i, labels=["kind:defect"]) for i in range(4)
        }
        self.assertIsNone(pg.find_micro_pr_burst_for(500, current["title"], current, defects))
        # Without a source author snapshot no burst can be attributed.
        self.assertIsNone(pg.find_micro_pr_burst_for(500, current["title"], None, others))

    def test_english_article_counting_and_scope_alias_integrity(self):
        index_path = ROOT / "reports" / "national_300_skeleton_index.json"
        indexed_ids = {
            law["law_id"]
            for law in json.loads(index_path.read_text(encoding="utf-8"))["statutes"]
        }
        for scope, lid in pg._ENGLISH_STATUTE_SCOPE_ALIASES.items():
            with self.subTest(scope=scope):
                self.assertIn(lid, indexed_ids)

        expected_counts = [
            # Live single-article English titles
            ("feat(black-soil): formalize Art. 35 aggravated penalties", 1),
            ("feat(black-soil): formalize Article 35 aggravated penalties", 1),
            ("feat(black-soil): formalize Art.35", 1),
            ("feat(black-soil): formalize Art 35", 1),
            ("feat(black-soil): formalize Art. 35(1)", 1),
            ("feat(black-soil): formalize Art. 133-1", 1),
            ("feat(black-soil): formalize Art. 35, 2022 edition", 1),
            ("feat(black-soil): formalize Art. 35, 2022-08-01", 1),
            ("feat(black-soil): 核验黑土地保护法第35条 (Art. 35)", 1),
            # Ranges and multi-article lists (never miscounted as 1)
            ("feat(black-soil): formalize Art. 35-36", 2),
            ("feat(black-soil): formalize Arts. 35-36", 2),
            ("feat(black-soil): formalize Arts. 35, 36", 2),
            ("feat(black-soil): formalize Art. 35 to Art. 36", 2),
            ("feat(black-soil): formalize Art. 35 and Art. 36", 2),
            ("feat(black-soil): formalize Articles 12–14", 3),
            ("feat(black-soil): batch-formalize remaining Arts. 6, 10, 11 (Chapters 1-2)", 3),
            ("feat(firearms): batch-formalize civilian manufacture/distribution Arts. 16-18, 21, 22, 24", 6),
            ("feat(black-soil): formalize Arts. 1, 2, and 3", 3),
            ("feat(black-soil): formalize Art. 1-250", 201),
            # Non-article false-positive guards
            ("feat(black-soil): update docs for 2026-01-01", 0),
            ("feat(black-soil): bump parser v2.1.0", 0),
            ("feat(black-soil): follow up PR #5333", 0),
            ("feat(criminal): formalize Fa Shi [2017] No. 13 prostitution crimes interpretation", 0),
            ("feat(black-soil): formalize state of the art 2026 guidelines", 0),
            ("feat(black-soil): formalize artifact 35", 0),
        ]
        for title, expected in expected_counts:
            with self.subTest(title=title):
                self.assertEqual(pg._count_explicit_title_articles(title), expected)

    def test_english_micro_pr_burst_live_titles_and_negatives(self):
        black_soil_titles = [
            (5323, "feat(black-soil): formalize Art. 1 legislative purpose"),
            (5324, "feat(black-soil): formalize Art. 38 commencement"),
            (5325, "feat(black-soil): formalize Art. 7 education and commendation"),
            (5326, "feat(black-soil): formalize Art. 8 protection standards"),
            (5327, "feat(black-soil): formalize Art. 3 policy and objectives"),
            (5328, "feat(black-soil): formalize Art. 15 ecological protection"),
            (5329, "feat(black-soil): formalize Art. 23 incentive policy"),
            (5330, "feat(black-soil): formalize Art. 24 cross-regional protection"),
            (5331, "feat(black-soil): formalize Art. 28 reporting and supervision"),
            (5332, "feat(black-soil): formalize Art. 26 accountability assessment"),
            (5334, "feat(black-soil): formalize Art. 36 criminal liability"),
            (5335, "feat(black-soil): formalize Art. 35 aggravated penalties"),
        ]
        open_prs = [
            {
                "number": num,
                "title": title,
                "author": "HammudLee",
                "labels": ["dept:ecological", "kind:formalization"],
                "isDraft": False,
                "headRefName": f"feat/bs-{num}",
            }
            for num, title in black_soil_titles
        ]
        bursts = pg.analyze_micro_pr_bursts(open_prs)
        self.assertEqual(len(bursts), 1)
        self.assertEqual(bursts[0]["law_id"], "cn_07_021")
        self.assertEqual(bursts[0]["law_name"], "黑土地保护法")
        self.assertEqual(bursts[0]["count"], 12)
        self.assertEqual(bursts[0]["pr_numbers"], [num for num, _ in black_soil_titles])

        # Custom injected matcher also detects the burst (reproduces Albert's offline check).
        injected_matcher = (
            re.compile(r"(?<![A-Za-z0-9_])black-soil(?![A-Za-z0-9_])"),
            {"black-soil": ("cn_07_021", "黑土地保护法")},
        )
        self.assertEqual(
            pg.analyze_micro_pr_bursts(open_prs, statute_matcher=injected_matcher), bursts
        )

        # find_micro_pr_burst_for matches live #5335 against the other 11 open PRs.
        current = dict(
            self.source_pr(5335),
            title="feat(black-soil): formalize Art. 35 aggravated penalties",
            labels=[{"name": "dept:ecological"}, {"name": "kind:formalization"}],
        )
        others = {
            num: {
                "number": num,
                "title": title,
                "author": "HammudLee",
                "labels": ["dept:ecological", "kind:formalization"],
                "draft": False,
                "head_ref": f"feat/bs-{num}",
            }
            for num, title in black_soil_titles
            if num != 5335
        }
        found = pg.find_micro_pr_burst_for(5335, current["title"], current, others)
        self.assertEqual(found, bursts[0])

        # Patent English scope burst (live #5318-#5322 titles).
        patent_prs = [
            {
                "number": num,
                "title": title,
                "author": "HammudLee",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "isDraft": False,
                "headRefName": f"feat/pat-{num}",
            }
            for num, title in (
                (5318, "feat(patent): formalize Art. 56 dependent compulsory license"),
                (5319, "feat(patent): formalize Art. 28 filing date"),
                (5320, "feat(patent): formalize Art. 39 grant invention"),
                (5321, "feat(patent): formalize Art. 40 grant utility model design"),
                (5322, "feat(patent): formalize Art. 42 patent term and compensation"),
            )
        ]
        patent_bursts = pg.analyze_micro_pr_bursts(patent_prs)
        self.assertEqual(len(patent_bursts), 1)
        self.assertEqual(patent_bursts[0]["law_id"], "cn_03_003")
        self.assertEqual(patent_bursts[0]["count"], 5)

        # Negative cases: cross-law, multi-article batch, draft, kind:defect, kind:infra, unmapped scope.
        negatives = {
            "cross_law_split": open_prs[:3] + patent_prs[:3],
            "cross_law_multi_scope": [
                {**p, "title": f"feat(black-soil, patent): formalize Art. {i}"}
                for i, p in enumerate(open_prs[:5], 1)
            ],
            "cross_law_zh_body": [
                {**p, "title": f"feat(black-soil): align Art. {i} with 《刑法》第342条"}
                for i, p in enumerate(open_prs[:5], 1)
            ],
            "batch_range_3_plus": [
                {**p, "title": f"feat(black-soil): batch-formalize Arts. {i}-{i + 2}"}
                for i, p in enumerate(open_prs[:5], 1)
            ],
            "live_batch_style": [
                {
                    **p,
                    "title": "feat(black-soil): batch-formalize remaining Arts. 6, 10, 11 (Chapters 1-2)",
                }
                for p in open_prs[:5]
            ],
            "drafts": [{**p, "isDraft": True} for p in open_prs[:5]],
            "kind_defect": [{**p, "labels": ["kind:defect"]} for p in open_prs[:5]],
            "kind_infra": [{**p, "labels": ["kind:infra"]} for p in open_prs[:5]],
            "unmapped_dept_scope": [
                {**p, "title": f"feat(social): formalize Art. {i} general provision"}
                for i, p in enumerate(open_prs[:5], 1)
            ],
        }
        for name, prs in negatives.items():
            with self.subTest(case=name):
                self.assertEqual(pg.analyze_micro_pr_bursts(prs), [])

    def test_sync_batch_nudge_comment_lifecycle(self):
        burst = {
            "author": "HammudLee",
            "law_id": law_id("刑法"),
            "law_name": "刑法",
            "count": 7,
            "pr_numbers": [500, 501, 502, 503, 504, 505, 506],
        }
        body = pg.render_batch_nudge_comment(burst, 500)
        self.assertTrue(body.startswith(pg.BATCH_NUDGE_COMMENT_MARKER))
        self.assertIn("《刑法》", body)
        self.assertIn("7 个单条法条 PR", body)
        self.assertIn("#501", body)
        self.assertIn("base = main", body)
        self.assertIn("不阻塞合并", body)

        store = {}
        calls = []
        next_id = [1000]

        def fake_paginate(url, token, **kwargs):
            return [json.loads(json.dumps(c)) for c in store.values()]

        def fake_request(method, url, token, payload=None):
            calls.append((method, url, payload))
            if method == "POST":
                next_id[0] += 1
                cid = next_id[0]
                store[cid] = {
                    "id": cid,
                    "user": {"login": "github-actions[bot]"},
                    "body": payload["body"],
                }
                return dict(store[cid]), {}
            if method == "PATCH":
                cid = int(url.rsplit("/", 1)[1])
                store[cid]["body"] = payload["body"]
                return dict(store[cid]), {}
            if method == "DELETE":
                store.pop(int(url.rsplit("/", 1)[1]), None)
                return {}, {}
            raise AssertionError((method, url))

        with patch.object(pg, "_gh_paginate", side_effect=fake_paginate), \
                patch.object(pg, "_gh_request", side_effect=fake_request):
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, None, "token"), "unchanged")
            self.assertEqual(calls, [])
            self.assertEqual(
                pg.sync_batch_nudge_comment("o/r", 500, burst, "token", dry_run=True), "dry-run"
            )
            self.assertEqual(calls, [])
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, burst, "token"), "created")
            self.assertEqual(len(calls), 1)
            self.assertEqual(
                calls[0][:2], ("POST", f"{pg.API_BASE}/repos/o/r/issues/500/comments")
            )
            self.assertEqual(calls[0][2]["body"], body)
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, burst, "token"), "unchanged")
            self.assertEqual(len(calls), 1)

            # A human comment quoting the marker never shadows the bot's canonical comment.
            store[4242] = {"id": 4242, "user": {"login": "alice"}, "body": body}
            bigger = {**burst, "count": 8, "pr_numbers": [*burst["pr_numbers"], 507]}
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, bigger, "token"), "updated")
            self.assertEqual(calls[-1][0], "PATCH")
            self.assertEqual(calls[-1][2]["body"], pg.render_batch_nudge_comment(bigger, 500))

            # Extra duplicate bot comments are pruned once the canonical comment is refreshed.
            store[4243] = {
                "id": 4243,
                "user": {"login": "github-actions[bot]"},
                "body": body,
            }
            newest = {**burst, "count": 9, "pr_numbers": [*burst["pr_numbers"], 507, 508]}
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, newest, "token"), "updated")
            self.assertEqual(calls[-1][0], "DELETE")
            bot_bodies = [
                c for c in store.values()
                if c["user"]["login"] == "github-actions[bot]"
                and c["body"].startswith(pg.BATCH_NUDGE_COMMENT_MARKER)
            ]
            self.assertEqual(len(bot_bodies), 1)
            self.assertEqual(bot_bodies[0]["body"], pg.render_batch_nudge_comment(newest, 500))

            # Extras are also pruned when the canonical comment already matches.
            store[4244] = {
                "id": 4244,
                "user": {"login": "github-actions[bot]"},
                "body": pg.render_batch_nudge_comment(newest, 500),
            }
            before = len(calls)
            self.assertEqual(pg.sync_batch_nudge_comment("o/r", 500, newest, "token"), "unchanged")
            self.assertEqual([c[0] for c in calls[before:]], ["DELETE"])
            self.assertEqual(len(store), 2)

    def test_report_duplicate_work_nudges_only_prs_inside_a_burst(self):
        current = self.source_pr(500)
        files = ["data/semantic_coverage/criminal-201.json"]
        others = [
            {
                "number": 600 + i,
                "title": f"feat(criminal): 核验刑法第{210 + i}条",
                "head_ref": f"article/{600 + i}",
                "author": "HammudLee",
                "labels": [],
                "draft": False,
            }
            for i in range(4)
        ]
        with patch.object(pg, "fetch_open_pr_metadata", return_value=others), \
                patch.object(pg, "find_path_overlaps", return_value=({}, True)), \
                patch.object(pg, "sync_duplicate_comment", return_value="created"), \
                patch.object(pg, "_gh_paginate", return_value=[]) as paginate, \
                patch.object(pg, "_gh_request", return_value=({}, {})) as request:
            result = pg.report_duplicate_work(
                "o/r", 500, current["title"], changes(files), "token", source_pr=current
            )
        self.assertEqual(result, "created")
        paginate.assert_called_once_with(
            f"{pg.API_BASE}/repos/o/r/issues/500/comments?per_page=100", "token"
        )
        request.assert_called_once()
        method, url, _token, payload = request.call_args.args
        self.assertEqual(method, "POST")
        self.assertEqual(url, f"{pg.API_BASE}/repos/o/r/issues/500/comments")
        self.assertTrue(payload["body"].startswith(pg.BATCH_NUDGE_COMMENT_MARKER))
        self.assertIn("《刑法》", payload["body"])
        self.assertIn("5 个单条法条 PR", payload["body"])

        # Below the burst threshold the nudge makes zero extra API calls.
        with patch.object(pg, "fetch_open_pr_metadata", return_value=others[:2]), \
                patch.object(pg, "find_path_overlaps", return_value=({}, True)), \
                patch.object(pg, "sync_duplicate_comment", return_value="unchanged"), \
                patch.object(pg, "_gh_paginate") as paginate, \
                patch.object(pg, "_gh_request") as request:
            result = pg.report_duplicate_work(
                "o/r", 500, current["title"], changes(files), "token", source_pr=current
            )
        self.assertEqual(result, "unchanged")
        paginate.assert_not_called()
        request.assert_not_called()

        # batch_nudge=False (used by the scheduled backfill) suppresses the nudge.
        with patch.object(pg, "fetch_open_pr_metadata", return_value=others), \
                patch.object(pg, "find_path_overlaps", return_value=({}, True)), \
                patch.object(pg, "sync_duplicate_comment", return_value="unchanged"), \
                patch.object(pg, "_gh_paginate") as paginate, \
                patch.object(pg, "_gh_request") as request:
            result = pg.report_duplicate_work(
                "o/r", 500, current["title"], changes(files), "token",
                source_pr=current, batch_nudge=False,
            )
        self.assertEqual(result, "unchanged")
        paginate.assert_not_called()
        request.assert_not_called()

    def test_nudge_detector_runs_in_pr_governance_sparse_checkout(self):
        # pr-governance.yml checks out only scripts/repo_rsi_digest.py and the
        # national index; the burst detector must not depend on any other repo file.
        current = self.source_pr(500)
        others = {600 + i: self.meta(600 + i, article=210 + i) for i in range(4)}
        en_current = dict(
            self.source_pr(5335),
            title="feat(black-soil): formalize Art. 35 aggravated penalties",
            labels=[{"name": "dept:ecological"}, {"name": "kind:formalization"}],
        )
        en_others = {
            num: {
                "number": num,
                "title": f"feat(black-soil): formalize Art. {art} rule",
                "author": "HammudLee",
                "labels": ["dept:ecological", "kind:formalization"],
                "draft": False,
                "head_ref": f"feat/bs-{num}",
            }
            for num, art in ((5323, 1), (5324, 38), (5325, 7), (5326, 8))
        }
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "scripts").mkdir()
            (root / "reports").mkdir()
            (root / "scripts" / "repo_rsi_digest.py").write_bytes(
                (ROOT / "scripts" / "repo_rsi_digest.py").read_bytes()
            )
            (root / "reports" / "national_300_skeleton_index.json").write_bytes(
                (ROOT / "reports" / "national_300_skeleton_index.json").read_bytes()
            )
            script = (
                "import json, sys\n"
                "sys.path.insert(0, sys.argv[1])\n"
                "import repo_rsi_digest as pg\n"
                "payload = json.loads(sys.argv[2])\n"
                "others = {int(k): v for k, v in payload['others'].items()}\n"
                "en_others = {int(k): v for k, v in payload['en_others'].items()}\n"
                "burst = pg.find_micro_pr_burst_for(500, payload['title'], payload['pr'], others)\n"
                "en_burst = pg.find_micro_pr_burst_for(5335, payload['en_title'], payload['en_pr'], en_others)\n"
                "print(json.dumps({'zh': burst, 'en': en_burst}, ensure_ascii=False))\n"
            )
            payload = json.dumps(
                {
                    "title": current["title"],
                    "pr": current,
                    "others": {str(k): v for k, v in others.items()},
                    "en_title": en_current["title"],
                    "en_pr": en_current,
                    "en_others": {str(k): v for k, v in en_others.items()},
                }
            )
            proc = subprocess.run(
                [sys.executable, "-I", "-c", script, str(root / "scripts"), payload],
                capture_output=True, text=True, check=True, cwd=td,
            )
        result = json.loads(proc.stdout)
        self.assertEqual(result["zh"]["count"], 5)
        self.assertEqual(result["zh"]["law_name"], "刑法")
        self.assertEqual(result["zh"]["pr_numbers"], [500, 600, 601, 602, 603])
        self.assertEqual(result["en"]["count"], 5)
        self.assertEqual(result["en"]["law_id"], "cn_07_021")
        self.assertEqual(result["en"]["law_name"], "黑土地保护法")
        self.assertEqual(result["en"]["pr_numbers"], [5323, 5324, 5325, 5326, 5335])

    def test_backfill_passes_batch_nudge_false(self):
        meta = {
            500: {
                "number": 500,
                "title": "feat(criminal): 核验刑法第201条",
                "draft": False,
                "head_ref": "article/500",
                "head_sha": SHA,
                "base_sha": SHA2,
                "author": "HammudLee",
                "labels": [],
                "changed_files": 1,
                "files_complete": True,
            }
        }
        sweep = pg.OpenPrFileSweep(
            overlaps={},
            pr_meta=meta,
            coverage_files_by_pr={},
            sweep_complete=True,
            truncated_prs=[],
            touched_files_by_pr={500: frozenset({"a.lean"})},
        )
        live_pr = {
            "number": 500,
            "state": "open",
            "draft": False,
            "title": "feat(criminal): 核验刑法第201条",
            "user": {"login": "HammudLee"},
            "head": {"sha": SHA, "ref": "article/500"},
            "base": {"sha": SHA2, "ref": "main"},
            "changed_files": 1,
        }
        with patch.object(pg, "_sweep_open_pr_files", return_value=sweep), \
                patch.object(pg, "_gh_request", return_value=(live_pr, {})) as request, \
                patch.object(pg, "report_duplicate_work", return_value="dry-run") as report:
            counts = pg.run_duplicates_backfill("o/r", "token", dry_run=True)
        self.assertEqual(counts["dry-run"], 1)
        report.assert_called_once()
        self.assertIs(report.call_args.kwargs["batch_nudge"], False)
        request.assert_called_once_with("GET", f"{pg.API_BASE}/repos/o/r/pulls/500", "token")


class PrGovernanceWorkflowSecurityTests(unittest.TestCase):
    def setUp(self):
        self.path = ROOT / ".github" / "workflows" / "pr-governance.yml"
        self.raw = self.path.read_bytes()
        self.text = self.raw.decode("utf-8")

    def test_utf8_no_bom_and_lf(self):
        self.assertFalse(self.raw.startswith(b"\xef\xbb\xbf"))
        self.assertNotIn(b"\r\n", self.raw)

    def test_trigger_is_pull_request_target_with_open_non_draft_guard(self):
        self.assertIn("pull_request_target:", self.text)
        self.assertNotIn("\n  pull_request:\n", self.text)
        self.assertNotIn("workflow_run:", self.text)
        self.assertIn(
            "types: [opened, synchronize, reopened, ready_for_review, edited, labeled, unlabeled]",
            self.text,
        )
        self.assertIn("github.event_name != 'pull_request_target' ||", self.text)
        self.assertIn("github.event.pull_request.state == 'open' &&", self.text)
        self.assertIn("github.event.pull_request.draft == false", self.text)
        self.assertIn("workflow_dispatch:", self.text)

    def test_label_refresh_cannot_displace_pending_full_governance(self):
        # The default queue replaces the one pending run even when the
        # in-progress job is protected. PR events and normalized single-PR
        # manual dispatches share the same per-PR concurrency group.
        jobs = self.text.split("\njobs:\n", 1)[1]
        self.assertTrue(jobs.startswith("  resolve:\n"))
        resolve, govern = jobs.split("\n  govern:\n", 1)
        self.assertIn("permissions: {}", resolve)
        self.assertIn("scope: ${{ steps.normalize.outputs.scope }}", resolve)
        self.assertIn("needs: resolve", govern)
        # PR events and backfill intentionally skip resolve. Without a
        # status function, Actions implicitly applies success() to govern.
        condition = govern.split("    if: >-", 1)[1].split("    concurrency:", 1)[0].strip()
        self.assertTrue(condition.startswith("!cancelled() &&"))
        self.assertIn(
            "(needs.resolve.result == 'success' || needs.resolve.result == 'skipped')",
            govern,
        )
        group = govern.split("\n    concurrency:\n", 1)[1].split("\n    runs-on:", 1)[0]
        self.assertIn("pr-governance-${{", group)
        self.assertIn("github.event.pull_request.number ||", group)
        self.assertIn("needs.resolve.outputs.scope ||", group)
        self.assertIn("format('dispatch-{0}', github.run_id)", group)
        self.assertNotRegex(group, r"(?m)^[ \t]*queue:")
        self.assertRegex(group, r"(?m)^      cancel-in-progress: false[ \t]*$")

    def test_resolve_normalizes_manual_pr_number_for_the_shared_group(self):
        jobs = self.text.split("\njobs:\n", 1)[1]
        resolve = jobs.split("\n  govern:\n", 1)[0]
        self.assertIn("github.event_name == 'workflow_dispatch' &&", resolve)
        self.assertIn("github.event.inputs.backfill_merge_gate != 'true'", resolve)
        raw_script = resolve.split("        run: |\n", 1)[1]
        code = "\n".join(line[10:] for line in raw_script.splitlines())
        self.assertNotIn("github.event", code)
        self.assertNotIn("${{", code)
        for raw, expected in (
            ("42", "42"),
            ("0042", "42"),
            (" 7 ", "7"),
            ("", ""),
            ("abc", ""),
            ("0", ""),
            ("-5", ""),
            ("7; echo hi", ""),
        ):
            with self.subTest(input=raw), tempfile.TemporaryDirectory() as folder:
                output = Path(folder) / "out"
                output.write_text("", encoding="utf-8")
                env = {
                    "PATH": os.environ["PATH"],
                    "INPUT_PR_NUMBER": raw,
                    "GITHUB_OUTPUT": str(output),
                }
                subprocess.run(["bash", "-c", code], check=True, env=env, timeout=30)
                self.assertEqual(
                    output.read_text(encoding="utf-8"), f"scope={expected}\n"
                )

    def test_checkout_is_trusted_main_and_never_pr_head(self):
        self.assertIn("ref: main", self.text)
        self.assertIn("persist-credentials: false", self.text)
        self.assertIn("actions/checkout@v4", self.text)
        self.assertNotIn("github.event.pull_request.head", self.text)
        self.assertNotIn("refs/pull", self.text)
        self.assertNotIn("pull_request.head", self.text)
        self.assertNotIn("github.event.pull_request.title", self.text)
        self.assertNotIn("github.event.pull_request.body", self.text)
        self.assertIn("/scripts/repo_rsi_digest.py", self.text)
        self.assertIn("/reports/national_300_skeleton_index.json", self.text)

    def test_permissions_and_secrets_are_minimal(self):
        permissions = self.text.split("\npermissions:\n")[1].split("\njobs:\n")[0]
        self.assertEqual(
            [line.strip() for line in permissions.strip().splitlines()],
            [
                "contents: read",
                "issues: write",
                "pull-requests: write",
                "statuses: write",
            ],
        )
        self.assertNotIn("contents: write", self.text)
        self.assertEqual(
            set(re.findall(r"secrets\.([A-Za-z0-9_]+)", self.text)),
            {"GITHUB_TOKEN"},
        )

    def test_run_script_interpolates_no_event_fields(self):
        step = self.text.split(
            "      - name: Label PR, warn on duplicate work and refresh merge-gate\n", 1
        )[1]
        script = step.split("        run: |\n", 1)[1]
        self.assertIn('--governance-event "$GITHUB_EVENT_PATH"', script)
        self.assertIn("--merge-gate-backfill", script)
        self.assertIn("--duplicates-backfill", script)
        self.assertIn('"${args[@]}"', script)
        self.assertNotIn("${{", script)
        self.assertNotIn("github.event", script)

    def test_schedule_and_backfill_duplicates_dispatch_and_concurrency_isolation(self):
        header, jobs = self.text.split("\njobs:\n", 1)
        resolve, govern = jobs.split("\n  govern:\n", 1)
        # Schedule trigger and workflow_dispatch input contract.
        self.assertIn("\n  schedule:\n", header)
        self.assertIn('- cron: "17 */6 * * *"', header)
        self.assertIn("\n      backfill_duplicates:\n", header)
        dispatch_block = header.split("\n      backfill_duplicates:\n", 1)[1].split(
            "\n      dry_run:\n", 1
        )[0]
        self.assertIn(
            'description: "Refresh duplicate-work warning comments for all open non-draft PRs (ignores pr_number)"',
            dispatch_block,
        )
        self.assertIn("default: false", dispatch_block)
        self.assertIn("type: boolean", dispatch_block)
        # Resolve skips on either backfill flag (and on non-dispatch events).
        self.assertIn("github.event.inputs.backfill_merge_gate != 'true'", resolve)
        self.assertIn("github.event.inputs.backfill_duplicates != 'true'", resolve)
        # Schedule runs only on the upstream repository.
        condition = govern.split("    if: >-", 1)[1].split("    concurrency:", 1)[0]
        self.assertIn("github.event_name != 'schedule' ||", condition)
        self.assertIn("github.repository == 'lean-cn-law/lean-cn-law'", condition)
        # Dedicated concurrency group serializes scheduled & manual duplicates backfills.
        group = govern.split("\n    concurrency:\n", 1)[1].split("\n    runs-on:", 1)[0]
        self.assertIn(
            "((github.event_name == 'schedule' || github.event.inputs.backfill_duplicates == 'true') && 'duplicates-backfill') ||",
            group,
        )
        self.assertNotRegex(group, r"(?m)^[ \t]*queue:")
        self.assertRegex(group, r"(?m)^      cancel-in-progress: false[ \t]*$")

    def test_govern_run_script_dispatches_all_events_and_flags(self):
        step = self.text.split(
            "      - name: Label PR, warn on duplicate work and refresh merge-gate\n", 1
        )[1]
        raw_script = step.split("        run: |\n", 1)[1]
        code = "\n".join(line[10:] for line in raw_script.splitlines())
        cases = (
            (
                "schedule_write_enabled",
                {"GITHUB_EVENT_NAME": "schedule"},
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--duplicates-backfill"]],
            ),
            (
                "dispatch_duplicates_dry_run_ignores_pr_number",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_PR_NUMBER": "42",
                    "INPUT_BACKFILL": "false",
                    "INPUT_BACKFILL_DUPLICATES": "true",
                    "INPUT_DRY_RUN": "true",
                },
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--duplicates-backfill", "--dry-run"]],
            ),
            (
                "dispatch_duplicates_apply",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_BACKFILL": "false",
                    "INPUT_BACKFILL_DUPLICATES": "true",
                    "INPUT_DRY_RUN": "false",
                },
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--duplicates-backfill"]],
            ),
            (
                "dispatch_merge_gate_apply",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_BACKFILL": "true",
                    "INPUT_BACKFILL_DUPLICATES": "false",
                    "INPUT_DRY_RUN": "false",
                },
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--merge-gate-backfill"]],
            ),
            (
                "dispatch_both_backfills_dry_run",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_BACKFILL": "true",
                    "INPUT_BACKFILL_DUPLICATES": "true",
                    "INPUT_DRY_RUN": "true",
                },
                [
                    ["scripts/repo_rsi_digest.py", "--repo", "o/r", "--merge-gate-backfill", "--dry-run"],
                    ["scripts/repo_rsi_digest.py", "--repo", "o/r", "--duplicates-backfill", "--dry-run"],
                ],
            ),
            (
                "dispatch_single_pr_dry_run",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_PR_NUMBER": "42",
                    "INPUT_BACKFILL": "false",
                    "INPUT_BACKFILL_DUPLICATES": "false",
                    "INPUT_DRY_RUN": "true",
                },
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--governance-item", "42", "--dry-run"]],
            ),
            (
                "dispatch_noop",
                {
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_PR_NUMBER": "",
                    "INPUT_BACKFILL": "false",
                    "INPUT_BACKFILL_DUPLICATES": "false",
                    "INPUT_DRY_RUN": "true",
                },
                [],
            ),
            (
                "pull_request_target_event",
                {
                    "GITHUB_EVENT_NAME": "pull_request_target",
                    "GITHUB_EVENT_PATH": "/tmp/event.json",
                },
                [["scripts/repo_rsi_digest.py", "--repo", "o/r", "--governance-event", "/tmp/event.json"]],
            ),
        )
        for name, extra_env, expected in cases:
            with self.subTest(case=name), tempfile.TemporaryDirectory() as folder:
                bin_dir = Path(folder) / "bin"
                bin_dir.mkdir()
                log_path = Path(folder) / "calls.jsonl"
                shim = bin_dir / "python3"
                shim.write_text(
                    f"#!{sys.executable}\n"
                    "import json, os, sys\n"
                    "with open(os.environ['CALL_LOG'], 'a', encoding='utf-8') as f:\n"
                    "    f.write(json.dumps(sys.argv[1:]) + '\\n')\n",
                    encoding="utf-8",
                )
                shim.chmod(0o755)
                env = {
                    "PATH": f"{bin_dir}:{os.environ['PATH']}",
                    "CALL_LOG": str(log_path),
                    "GITHUB_REPOSITORY": "o/r",
                    "GITHUB_EVENT_PATH": "",
                    "INPUT_PR_NUMBER": "",
                    "INPUT_BACKFILL": "",
                    "INPUT_BACKFILL_DUPLICATES": "",
                    "INPUT_DRY_RUN": "",
                    **extra_env,
                }
                subprocess.run(["bash", "-euo", "pipefail", "-c", code], check=True, env=env, timeout=30)
                recorded = (
                    [json.loads(line) for line in log_path.read_text(encoding="utf-8").splitlines()]
                    if log_path.exists()
                    else []
                )
                self.assertEqual(recorded, expected)
