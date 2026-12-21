"""Offline regression tests for PR governance: merge-gate, duplicate warning, workflow."""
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
            pg.merge_gate_status(["dept:civil-commercial"]),
            ("success", "No blocking labels"),
        )
        for label in ("needs-legal-review", "needs-owner-decision", "do-not-merge"):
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
        pr = make_pr(ref="bot/sync-status", labels=["track:lean-engineering"])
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
        pr = make_pr(labels=["needs-owner-decision"])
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
            8: {"statutes": ["海商法"], "files": shared},
            12: {"statutes": [], "files": shared},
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
            {12: {"statutes": [], "files": files}},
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
        self.assertRegex(group, r"(?m)^      queue: max[ \t]*$")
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
        self.assertIn('"${args[@]}"', script)
        self.assertNotIn("${{", script)
        self.assertNotIn("github.event", script)
