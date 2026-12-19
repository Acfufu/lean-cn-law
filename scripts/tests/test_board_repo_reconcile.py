#!/usr/bin/env python3
"""Offline tests for the read-only board/repository reconciliation (#1463 stage 2)."""
from __future__ import annotations

from http.client import IncompleteRead
import contextlib
import io
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import board_repo_reconcile as rec  # noqa: E402


SELF = "lean-cn-law/lean-cn-law"


def _linked_entry(item):
    """A linked pull request is either a bare in-repo number or an explicit `(number, url)` pair."""
    if isinstance(item, tuple):
        return {"number": item[0], "url": item[1]}
    return {"number": item, "url": f"https://github.com/{SELF}/pull/{item}"}


def card(item_id, typename, *, title="", body="", number=None, status=rec.STATUS_PROGRESS,
         labels=(), board_labels=(), dept=None, track=None, linked=(), state=None,
         merged=None, head="", merge="", is_draft=False, archived=False, repo=SELF):
    """Build one board node exactly as the GraphQL selection returns it.

    Field shapes and enum spellings follow the live API, not what the code happens to compare:
    `state` is GraphQL `IssueState`/`PullRequestState` (uppercase) and a linked pull request
    carries a browsable URL, which is the only evidence of the repository its number lives in.
    """
    content = {"__typename": typename, "title": title, "body": body,
               "labels": {"totalCount": len(labels), "nodes": [{"name": name} for name in labels]}}
    if number is not None:
        content["number"] = number
    if typename != "DraftIssue":
        owner, name = repo.split("/")
        content["repository"] = {"owner": {"login": owner}, "name": name}
    if typename == "Issue":
        content["state"] = state or "OPEN"
    if typename == "PullRequest":
        content.update({"state": state or "OPEN", "isDraft": is_draft, "merged": bool(merged),
                        "headRefOid": head, "mergeCommit": {"oid": merge} if merge else None})
    linked_nodes = [_linked_entry(item) for item in linked]
    node = {
        "fullDatabaseId": str(item_id),
        "isArchived": archived,
        "updatedAt": "2026-12-13T03:00:00Z",
        "status": {"name": status} if status else {},
        "department": {"name": dept} if dept else {},
        "skillTrack": {"name": track} if track else {},
        "boardLabels": {"labels": {
            "totalCount": len(board_labels), "nodes": [{"name": name} for name in board_labels]}},
        "linkedPullRequests": {"pullRequests": {"totalCount": len(linked_nodes), "nodes": linked_nodes}},
        "content": content,
    }
    return node


def pull(number, *, merged=True, resolved=True, is_pr=True, head="a" * 40, merge="b" * 40, labels=(),
         state="closed"):
    return {"number": number, "resolved": resolved, "pull_request": is_pr, "merged": merged, "state": state,
            "draft": False, "head_sha": head if resolved else "", "merge_sha": merge if resolved else "",
            "labels": list(labels)}


def rows(nodes, pulls, verdict="yes"):
    """`verdict` is either one answer for every commit, or the checker itself."""
    check = verdict if callable(verdict) else (lambda sha: verdict if sha else "no_sha")
    return rec.reconcile(nodes, pulls, check)


def one(node, pulls, verdict="yes"):
    return rows([node], pulls, verdict)[0]


class ParseRefs(unittest.TestCase):
    def test_title_prefix_is_the_declared_pull_request(self):
        got = rec.parse_refs("[PR #1737] 专题合批", "补齐第 1737 号合并")
        self.assertEqual(got["declared"], 1737)
        self.assertEqual(got["refs"], [1737])
        self.assertEqual(got["issues"], [])

    def test_body_prose_citation_is_visible_alongside_the_prefix(self):
        got = rec.parse_refs("[PR #1737] 专题合批", "另见 #1684 的判定")
        self.assertEqual(got["declared"], 1737)
        self.assertEqual(got["refs"], [1684, 1737])
        self.assertEqual(got["issues"], ["multi_pr"])

    def test_missing_prefix_is_flagged_instead_of_guessed(self):
        got = rec.parse_refs("民法典继承编复核", "关联 #1684")
        self.assertIsNone(got["declared"])
        self.assertEqual(got["issues"], ["prefix_absent"])

    def test_citation_free_card_is_fail_closed(self):
        self.assertEqual(rec.parse_refs("路线图条目", "无编号")["issues"], ["no_pr_reference"])

    def test_prefix_that_body_denies_is_a_conflict(self):
        got = rec.parse_refs("[PR #1737] x", "本卡由 #9 与 #1740 共同满足")
        self.assertEqual(got["refs"], [1737, 1740])
        self.assertNotIn(9, got["refs"])

    def test_native_pull_request_number_always_counts_as_a_reference(self):
        got = rec.parse_refs("专题", "", pr_number=1756)
        self.assertEqual(got["declared"], 1756)
        self.assertEqual(got["refs"], [1756])


class FetchGuards(unittest.TestCase):
    def test_inconsistent_or_inaccessible_board_is_rejected(self):
        def page(index, total, more):
            items = {"totalCount": total, "nodes": [card(index, "DraftIssue")],
                     "pageInfo": {"hasNextPage": more, "endCursor": "p2"}}
            return {"data": {"organization": {"projectV2": {"items": items}}}}, {}

        # The final count alone would match both returned cards.
        for responses in ([page(1, 3, True), page(2, 2, False)], [page(1, True, False)],
                          [page(1, 1, None)], [({"data": {"organization": {"projectV2": None}}}, {})]):
            with self.subTest(responses=responses), patch.object(rec, "_gh_request", side_effect=responses):
                with self.assertRaises(ValueError):
                    rec.fetch_board("t")

    def test_main_checks_the_same_snapshot_it_reports(self):
        sha = "a" * 40
        with patch.object(rec, "_resolve_github_token", return_value="t"), \
                patch.object(rec, "resolve_base", return_value=("upstream/main", sha)), \
                patch.object(rec, "_git", return_value="") as git, \
                patch.object(rec, "fetch_board", return_value=[]), \
                patch.object(rec, "ancestry_checker") as checker, contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rec.main([]), 0)
        checker.assert_called_once_with(sha, ".")
        self.assertEqual([call.args[-1] for call in git.call_args_list], [sha, sha + "..HEAD"])

    def test_a_missing_pull_is_not_necessarily_an_issue(self):
        url = f"{rec.API_BASE}/repos/{SELF}/issues/1900"
        missing = RuntimeError("GET failed (404)")
        issue = {"number": 1900, "url": url}
        for response, confirmed in ((missing, False), ((dict(issue, pull_request={}), {}), False),
                                    ((issue, {}), True)):
            with self.subTest(response=response), patch.object(rec, "_gh_request",
                                                                side_effect=[missing, response]) as read:
                cited = rec.fetch_pulls([1900], "t")
                row = one(card(1, "DraftIssue", body="#1756 #1900"), {1756: pull(1756), **cited})
                self.assertEqual(row["recommended_action"], "suggest_done" if confirmed else "manual_review")
                read.assert_called_with("GET", url, "t")

    def test_rest_evidence_must_belong_to_the_requested_pull(self):
        url = f"{rec.API_BASE}/repos/{SELF}/pulls/1756"
        data = {"number": 1756, "url": url, "merged": True, "head": {"sha": "a" * 40}, "labels": []}
        for changes in ({}, {"number": 1900}, {"url": url.replace(SELF, "other/fork")}, {"labels": [None]}):
            with self.subTest(changes=changes), patch.object(rec, "_gh_request", return_value=({**data, **changes}, {})):
                self.assertEqual(rec.fetch_pulls([1756], "t")[1756]["resolved"], not changes)

    def test_board_read_and_pull_read_are_query_only(self):
        calls = []

        def fake(method, url, token, payload=None):
            calls.append((method, url, payload))
            if url.endswith("/graphql"):
                return ({"data": {"organization": {"projectV2": {"items": {
                    "totalCount": 1, "pageInfo": {"hasNextPage": False, "endCursor": None},
                    "nodes": [{"fullDatabaseId": "1", "isArchived": False,
                               "status": None, "department": None, "skillTrack": None,
                               "boardLabels": None, "linkedPullRequests": None,
                               "content": {"__typename": "DraftIssue", "title": "t", "body": ""}}]}}}}}, {})
            return ({}, {})

        original = rec._gh_request
        rec._gh_request = fake
        try:
            self.assertEqual(len(rec.fetch_board("t")), 1)
            self.assertFalse(rec.fetch_pulls([1756], "t")[1756]["resolved"])
        finally:
            rec._gh_request = original
        self.assertTrue(calls)
        for method, url, payload in calls:
            if method == "POST":
                self.assertTrue(url.endswith("/graphql"), url)
                self.assertTrue(payload["query"].lstrip().startswith("query"), "no mutation operation")
                self.assertIn("projectV2(number:", payload["query"])
            else:
                self.assertEqual(method, "GET")

    def test_archived_cards_are_not_reconciled(self):
        seen = []

        def fake(method, url, token, payload=None):
            seen.append(payload["variables"]["cursor"] if payload else None)
            nodes = [card(1, "DraftIssue", title="live"), card(2, "DraftIssue", title="gone", archived=True)]
            if payload["variables"]["cursor"]:
                nodes = []
                total, has_next, end = 2, False, None
            else:
                total, has_next, end = 2, True, "p2"
            return ({"data": {"organization": {"projectV2": {"items": {
                "totalCount": total, "pageInfo": {"hasNextPage": has_next, "endCursor": end},
                "nodes": nodes}}}}}, {})

        original = rec._gh_request
        rec._gh_request = fake
        try:
            nodes = rec.fetch_board("t")
        finally:
            rec._gh_request = original
        self.assertEqual([n["content"]["title"] for n in nodes], ["live"])
        self.assertEqual(seen, [None, "p2"])

    def test_partial_page_is_refused(self):
        def fake(method, url, token, payload=None):
            return ({"data": {"organization": {"projectV2": {"items": {
                "totalCount": 2, "pageInfo": {"hasNextPage": False, "endCursor": None},
                "nodes": [card(1, "DraftIssue", title="a")]}}}}}, {})

        original = rec._gh_request
        rec._gh_request = fake
        try:
            with self.assertRaises(ValueError):
                rec.fetch_board("t")
        finally:
            rec._gh_request = original

    def test_graphql_error_body_is_refused(self):
        def fake(method, url, token, payload=None):
            return ({"errors": [{"message": "Something went wrong"}]}, {})

        original = rec._gh_request
        rec._gh_request = fake
        try:
            with self.assertRaises(ValueError):
                rec.fetch_board("t")
        finally:
            rec._gh_request = original

    def test_unknown_card_type_is_refused(self):
        def fake(method, url, token, payload=None):
            node = {"fullDatabaseId": "1", "isArchived": False, "content": {"__typename": "ChecklistItem"}}
            return ({"data": {"organization": {"projectV2": {"items": {
                "totalCount": 1, "pageInfo": {"hasNextPage": False, "endCursor": None},
                "nodes": [node]}}}}}, {})

        original = rec._gh_request
        rec._gh_request = fake
        try:
            with self.assertRaises(ValueError):
                rec.fetch_board("t")
        finally:
            rec._gh_request = original


    def test_a_transport_error_degrades_instead_of_aborting_the_run(self):
        # `repo_rsi_digest._gh_request` only converts HTTPError and URLError, so a timeout raised
        # while the body is read reaches fetch_pulls as something that is not a RuntimeError.
        for exc in (TimeoutError("The read operation timed out"), ConnectionResetError(54, "reset"),
                    IncompleteRead(b"partial"), json.JSONDecodeError("Expecting value", "<html>", 0)):
            original = rec._gh_request

            def boom(method, url, token, payload=None):
                raise exc

            rec._gh_request = boom
            try:
                got = rec.fetch_pulls([1756], "t")
            finally:
                rec._gh_request = original
            self.assertFalse(got[1756]["resolved"], type(exc).__name__)
            row = one(card(1, "DraftIssue", title="[PR #1756] x", body=""), got)
            self.assertIn("pr_not_resolved", row["why"], type(exc).__name__)
            self.assertEqual(row["recommended_action"], "manual_review", "unreadable is never suggest_done")

    def test_an_unreadable_board_is_a_refused_run_not_an_empty_one(self):
        def boom(method, url, token, payload=None):
            raise ConnectionResetError(54, "reset")

        def anchored(repo_dir, base):
            return "HEAD", "0" * 40

        original = (rec._gh_request, rec._resolve_github_token, rec.resolve_base, rec._git)
        rec._gh_request, rec._resolve_github_token = boom, lambda: "t"
        # A CI checkout may hold no main-like ref at all, which refuses earlier than the board read.
        # Pinning the anchor here keeps this case about the transport refusal instead of git state.
        rec.resolve_base, rec._git = anchored, lambda *args, **kwargs: ""
        captured = io.StringIO()
        try:
            with contextlib.redirect_stderr(captured):
                rc = rec.main(["--repo-dir", str(ROOT)])
        finally:
            rec._gh_request, rec._resolve_github_token = original[0], original[1]
            rec.resolve_base, rec._git = original[2], original[3]
        self.assertEqual(rc, 2)
        self.assertIn("Board read failed", captured.getvalue())

    def test_a_run_without_an_anchor_ref_refuses_before_reading_the_board(self):
        def no_base(repo_dir, base):
            raise ValueError("no base ref among ('upstream/main', 'origin/main', 'main'); fetch first")

        def never(method, url, token, payload=None):
            raise AssertionError("an unresolvable anchor must not reach the network")

        original = (rec._gh_request, rec._resolve_github_token, rec.resolve_base)
        rec._gh_request, rec._resolve_github_token, rec.resolve_base = never, lambda: "t", no_base
        captured = io.StringIO()
        try:
            with contextlib.redirect_stderr(captured):
                rc = rec.main(["--repo-dir", str(ROOT)])
        finally:
            rec._gh_request, rec._resolve_github_token, rec.resolve_base = original
        self.assertEqual(rc, 2)
        self.assertIn("no base ref", captured.getvalue())
        self.assertNotIn("Board read failed", captured.getvalue(), "the anchor refusal comes first")


class ReconcileFailClosed(unittest.TestCase):
    def test_landed_pull_request_in_progress_suggests_done(self):
        row = one(card(1, "DraftIssue", title="[PR #1756] 复核", body=""), {1756: pull(1756)})
        self.assertEqual(row["recommended_action"], "suggest_done")
        self.assertEqual(row["merged_in_main"], "yes")
        self.assertEqual(row["reviewed_commit_sha"], "a" * 40)
        self.assertEqual(row["why"], [])

    def test_absent_commit_is_unproven_not_wrong(self):
        row = one(card(1, "DraftIssue", title="[PR #1756] 复核", body=""), {1756: pull(1756)}, verdict="absent_locally")
        self.assertEqual(row["merged_in_main"], "absent_locally")
        self.assertIn("commit_absent_locally", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_merged_off_main_is_named_as_such(self):
        row = one(card(1, "DraftIssue", title="[PR #1756] 复核", body=""), {1756: pull(1756)}, verdict="no")
        self.assertIn("commit_not_on_main", row["why"])

    def test_squash_merge_is_proven_by_the_merge_commit(self):
        # A squashed pull request leaves its head commit unreachable from main, so the head
        # check alone would call a merged card unlanded.
        checker = lambda sha: "no" if sha == "a" * 40 else "yes"  # noqa: E731
        row = rec.reconcile([card(1, "DraftIssue", title="[PR #1756] 复核", body="")],
                            {1756: pull(1756, head="a" * 40, merge="m" * 40)}, checker)[0]
        self.assertEqual(row["merged_in_main"], "yes")
        self.assertEqual(row["landed_proof"], "merge_commit")
        self.assertEqual(row["recommended_action"], "suggest_done")
        self.assertEqual(row["reviewed_commit_sha"], "a" * 40, "the reviewed head stays visible")

    def test_head_proof_is_preferred_over_the_merge_commit(self):
        row = rec.reconcile([card(1, "DraftIssue", title="[PR #1756] 复核", body="")],
                            {1756: pull(1756)}, lambda sha: "yes")[0]
        self.assertEqual(row["landed_proof"], "head")

    def test_an_issue_cited_in_prose_is_not_a_failed_pull_request_lookup(self):
        node = card(1, "DraftIssue", title="[PR #1756] 复核", body="对应 Issue #1498 的结论")
        row = one(node, {1756: pull(1756), 1498: pull(1498, is_pr=False)})
        self.assertEqual(row["referenced_prs"], [1756])
        self.assertEqual(row["issue_citations"], [1498])
        self.assertEqual(row["recommended_action"], "suggest_done")
        self.assertEqual(row["why"], [])

    def test_a_card_citing_its_own_issue_number_cites_no_pull_request(self):
        node = card(1, "Issue", title="复核请求", body="见 #1023 的讨论", number=1023, status=rec.STATUS_PROGRESS)
        row = one(node, {})
        self.assertEqual(row["referenced_prs"], [])
        self.assertEqual(row["merged_in_main"], "no_pr_reference")
        self.assertEqual(row["recommended_action"], "no_action")

    def test_a_citation_beyond_the_limit_is_never_counted_as_landed(self):
        node = card(1, "DraftIssue", title="[PR #1756] 复核", body="")
        row = one(node, {})
        self.assertEqual(row["merged_in_main"], "not_fetched")
        self.assertIn("pr_not_fetched", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_unreadable_pull_request_cannot_be_counted_as_landed(self):
        row = one(card(1, "DraftIssue", title="[PR #1756] 复核", body=""), {1756: pull(1756, resolved=False)})
        self.assertEqual(row["merged_in_main"], "not_resolved")
        self.assertIn("pr_not_resolved", row["why"])
        self.assertEqual(row["reviewed_commit_sha"], "")

    def test_legal_review_status_holds_the_card(self):
        node = card(1, "DraftIssue", title="[PR #1756] 复核", body="", status=rec.STATUS_LEGAL)
        row = one(node, {1756: pull(1756)})
        self.assertTrue(row["legal_review_open"])
        self.assertEqual(row["hold_reason"], ["card_status_legal_review"])
        self.assertEqual(row["recommended_action"], "no_action")

    def test_needs_legal_review_label_holds_even_if_the_card_moved(self):
        node = card(1, "DraftIssue", title="[PR #1756] 复核", body="", status=rec.STATUS_PROGRESS)
        row = one(node, {1756: pull(1756, labels=[rec.LABEL_LEGAL_REVIEW])})
        self.assertIn("cited_pr_needs_legal_review", row["hold_reason"])
        self.assertEqual(row["recommended_action"], "no_action")

    def test_a_broken_citation_still_reaches_a_human_despite_a_hold(self):
        node = card(1, "DraftIssue", title="[PR #1756] 复核", body="实为 #1684", status=rec.STATUS_DONE)
        row = one(node, {1756: pull(1756, labels=[rec.LABEL_LEGAL_REVIEW]),
                         1684: pull(1684, merged=False, state="open")})
        self.assertTrue(row["legal_review_open"])
        self.assertEqual(row["recommended_action"], "manual_review")
        self.assertIn("multi_pr_unproven", row["why"])

    def test_shared_merge_commit_is_flagged_not_quoted(self):
        pulls = {1737: pull(1737, merge="b" * 40), 1684: pull(1684, merge="b" * 40)}
        got = rows([card(1, "DraftIssue", title="[PR #1737] a", body=""),
                    card(2, "DraftIssue", title="[PR #1684] b", body="")], pulls)
        self.assertTrue(all(row["batch_merge"] for row in got))
        self.assertTrue(all(row["merged_in_main"] == "yes" for row in got))

    def test_unique_merge_commit_is_not_flagged(self):
        row = one(card(1, "DraftIssue", title="[PR #1737] a", body=""), {1737: pull(1737, merge="c" * 40)})
        self.assertFalse(row["batch_merge"])

    def test_native_pull_request_card_is_verified_against_its_own_head(self):
        node = card(1, "PullRequest", title="专题", number=1756, merged=True, head="d" * 40)
        row = one(node, {1756: pull(1756, head="d" * 40, merge="e" * 40)})
        self.assertEqual(row["declared_pr"], 1756)
        self.assertEqual(row["merge_commit_sha"], "e" * 40)

    def test_native_pull_request_card_without_rest_data_falls_back_to_graphql(self):
        node = card(1, "PullRequest", title="专题", number=1756, merged=True, head="d" * 40, merge="e" * 40)
        row = rows([node], {}, "yes")[0]
        self.assertEqual(row["merged_in_main"], "yes")
        self.assertEqual(row["merge_commit_sha"], "e" * 40)
        self.assertEqual(row["reviewed_commit_sha"], "d" * 40)

    def test_unmerged_native_card_stays_quiet(self):
        node = card(1, "PullRequest", title="专题", number=1756, merged=False, state="OPEN")
        row = one(node, {1756: pull(1756, merged=False, state="open")})
        self.assertEqual(row["recommended_action"], "no_action")
        self.assertEqual(row["merged_in_main"], "not_merged")

    def test_issue_number_is_never_read_as_a_pull_request(self):
        node = card(1, "Issue", title="复核请求", body="由 #1779 完成", number=1778, status=rec.STATUS_DONE,
                    state="CLOSED")
        row = one(node, {1779: pull(1779)})
        self.assertEqual(row["declared_pr"], 1779)
        self.assertEqual(row["referenced_prs"], [1779])
        self.assertEqual(row["why"], [])

    def test_closed_card_on_an_open_issue_needs_a_human(self):
        node = card(1, "Issue", title="复核请求", body="由 #1779 完成", number=1778, status=rec.STATUS_DONE,
                    state="OPEN")
        row = one(node, {1779: pull(1779)})
        self.assertIn("issue_still_open", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_citation_free_todo_card_is_left_alone(self):
        node = card(1, "DraftIssue", title="待规划专题", body="", status=rec.STATUS_TODO)
        row = one(node, {})
        self.assertEqual(row["recommended_action"], "no_action")
        self.assertEqual(row["merged_in_main"], "no_pr_reference")
        self.assertEqual(row["why"], [])

    def test_done_card_without_a_landed_commit_is_listed(self):
        node = card(1, "DraftIssue", title="待规划专题", body="", status=rec.STATUS_DONE)
        row = one(node, {})
        self.assertIn("done_without_landed_commit", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_todo_card_for_merged_work_is_listed(self):
        node = card(1, "DraftIssue", title="[PR #1756] 已合并", body="", status=rec.STATUS_TODO)
        row = one(node, {1756: pull(1756)})
        self.assertIn("todo_though_merged", row["why"])

    def test_several_citations_only_need_a_human_when_they_disagree(self):
        node = card(1, "DraftIssue", title="批量专题", body="覆盖 #1737 #1684")
        both = rows([node], {1737: pull(1737, head="a" * 40), 1684: pull(1684, head="c" * 40)}, "yes")[0]
        self.assertEqual(both["merged_in_main"], "yes")
        self.assertEqual(both["recommended_action"], "suggest_done")
        self.assertIsNone(both["declared_pr"], "a batch card names no single commit")
        self.assertEqual(both["reviewed_commit_sha"], "")
        self.assertIn("multi_pr", both["ref_issues"])
        half = rows([node], {1737: pull(1737), 1684: pull(1684, merged=False, state="open")},
                    lambda sha: "yes" if sha == "a" * 40 else "not_merged")[0]
        self.assertEqual(half["merged_in_main"], "mixed")
        self.assertIn("multi_pr_unproven", half["why"])
        self.assertEqual(half["recommended_action"], "manual_review")
        self.assertEqual(half["reviewed_commit_sha"], "")
        self.assertEqual(sorted(half["citation_verdicts"]), ["1684"])

    def test_an_issue_cannot_claim_itself_as_a_landed_pull(self):
        node = card(1, "Issue", number=1756, title="[PR #1756] 复核", body="背景 #1684")
        row = one(node, {1684: pull(1684)})
        self.assertIn("claimed_number_is_no_pull_request", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_declared_prefix_stays_the_claim_under_test(self):
        # A card that names its own pull request in the title is verified against that pull
        # request; an unlanded sibling only matters once the card claims completion.
        pulls = {1756: pull(1756), 1684: pull(1684, merged=False, state="open")}
        progress = rows([card(1, "DraftIssue", title="[PR #1756] 统一入口", body="背景见 #1684")],
                        pulls, lambda sha: "yes" if sha == "a" * 40 else "not_merged")[0]
        self.assertEqual(progress["declared_pr"], 1756)
        self.assertEqual(progress["merged_in_main"], "yes")
        self.assertEqual(progress["recommended_action"], "suggest_done")
        done = rows([card(2, "DraftIssue", title="[PR #1756] 统一入口", body="背景见 #1684",
                          status=rec.STATUS_DONE)],
                    pulls, lambda sha: "yes" if sha == "a" * 40 else "not_merged")[0]
        self.assertEqual(done["recommended_action"], "manual_review")
        self.assertIn("multi_pr_unproven", done["why"])
        self.assertEqual(done["citation_verdicts"], {"1684": "not_merged"})

    def test_an_unreadable_sibling_citation_never_clears_the_card(self):
        # Control: `test_declared_prefix_stays_the_claim_under_test` shows an unlanded sibling (a known
        # fact) still suggests done, so only a sibling whose labels were never read has to stay open.
        node = card(11, "DraftIssue", title="[PR #1756] 统一入口", body="背景见 #1684")
        row = one(node, {1756: pull(1756), 1684: pull(1684, resolved=False)})
        self.assertIn("cited_pr_unreadable", row["why"])
        self.assertEqual(row["merged_in_main"], "yes", "the declared pull request did land")
        self.assertEqual(row["recommended_action"], "manual_review")
        self.assertEqual(row["citation_verdicts"], {"1684": "not_resolved"})

    def test_a_prefix_naming_an_issue_cannot_be_cleared_by_a_sibling_citation(self):
        # Issues and pull requests share one numbering sequence, so `[PR #N]` may name an issue.
        # Checking the one sibling pull request instead is still useful, but never a clean pass.
        node = card(1, "DraftIssue", title="[PR #1757] 认领专题", body="实现见 #1756")
        row = one(node, {1756: pull(1756), 1757: pull(1757, is_pr=False)})
        self.assertEqual(row["claimed_pr"], 1757)
        self.assertEqual(row["declared_pr"], 1756, "the substitute stays visible")
        self.assertEqual(row["issue_citations"], [1757])
        self.assertEqual(row["merged_in_main"], "yes")
        self.assertIn("claimed_number_is_no_pull_request", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_a_missing_head_commit_does_not_hide_where_the_merge_commit_is(self):
        # A squashed branch tip is often absent from the clone while its merge commit is present and
        # simply newer than a stale anchor, so both per-proof answers have to survive in the row.
        checker = lambda sha: "absent_locally" if sha == "a" * 40 else "no"  # noqa: E731
        row = one(card(1, "DraftIssue", title="[PR #1756] 复核", body=""), {1756: pull(1756)}, checker)
        self.assertEqual(row["merged_in_main"], "absent_locally")
        self.assertEqual(row["proof_verdicts"], {"head": "absent_locally", "merge_commit": "no"})
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_board_field_only_cards_still_compare(self):
        node = card(1, "DraftIssue", title="批量专题", body="", linked=[1756])
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["declared_pr"], 1756)
        self.assertEqual(row["recommended_action"], "suggest_done")

    def test_no_status_is_never_silently_treated_as_todo(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", status=None)
        row = one(node, {1756: pull(1756)})
        self.assertIsNone(row["status"])
        self.assertEqual(row["recommended_action"], "no_action")

    def test_reconcile_touches_neither_network_nor_git(self):
        def boom(*args, **kwargs):
            raise AssertionError("reconcile must stay pure")

        original = (rec._gh_request, rec.subprocess)
        try:
            rec._gh_request = boom
            rec.subprocess = type("M", (), {"run": boom})
            rows_out = rec.reconcile([card(1, "DraftIssue", title="[PR #1756] x", body="")],
                                     {1756: pull(1756)}, lambda sha: "yes")
        finally:
            rec._gh_request, rec.subprocess = original
        self.assertEqual(rows_out[0]["recommended_action"], "suggest_done")


class LegalHoldSources(unittest.TestCase):
    """A department label must never outrank a marker that the work is still under review."""

    def test_a_department_label_cannot_shadow_the_cards_own_marker(self):
        node = card(1, "Issue", title="[PR #1756] 刑修复核", body="", number=1490, dept="刑法",
                    labels=(rec.LABEL_LEGAL_REVIEW,), linked=(1756,))
        shadowed = one(node, {1756: pull(1756, labels=["dept:criminal"])})
        self.assertTrue(shadowed["legal_review_open"], "the pull request's labels do not outrank the card")
        self.assertIn("label_needs_legal_review", shadowed["hold_reason"])
        self.assertEqual(shadowed["recommended_action"], "no_action")
        self.assertEqual(shadowed["department_agrees"], "agree", "the axis still reads the pull request")
        bare = one(node, {1756: pull(1756)})
        self.assertEqual(bare["hold_reason"], shadowed["hold_reason"])

    def test_a_sibling_citation_under_review_blocks_the_suggestion(self):
        # Control: `test_several_citations_only_need_a_human_when_they_disagree` shows the same
        # card without the marker does reach suggest_done, so this assertion can not pass by luck.
        node = card(2, "DraftIssue", title="专题合批", body="见 #1756 与 #1684")
        row = one(node, {1756: pull(1756, labels=[rec.LABEL_LEGAL_REVIEW]), 1684: pull(1684)})
        self.assertEqual(row["landed_proof"], "all_citations", "both citations justify the completion claim")
        self.assertIn("cited_pr_needs_legal_review", row["hold_reason"])
        self.assertEqual(row["recommended_action"], "no_action")

    def test_the_board_mirror_can_hold_a_card_but_never_clear_one(self):
        node = card(3, "DraftIssue", title="[PR #1756] x", body="", board_labels=[rec.LABEL_LEGAL_REVIEW])
        row = one(node, {1756: pull(1756)})
        self.assertIn("board_mirror_needs_legal_review", row["hold_reason"])
        self.assertEqual(row["recommended_action"], "no_action")
        self.assertEqual(row["mirrored_labels"], [], "the mirror is not a dept:/track: label")


class NestedConnectionTruncation(unittest.TestCase):
    """First-page slices of nested connections must fail closed instead of hiding evidence."""

    def _cases(self):
        board = card(1, "DraftIssue", title="[PR #1756] 复核", body="",
                     board_labels=["dept:civil-commercial"])
        linked = card(2, "DraftIssue", title="[PR #1756] 复核", body="", linked=[1756])
        issue = card(3, "Issue", number=12, title="[PR #1756] 复核", body="",
                     labels=["dept:civil-commercial"])
        pull_card = card(4, "PullRequest", number=1756, title="复核", body="", merged=True,
                         head="a" * 40, merge="b" * 40, labels=["dept:civil-commercial"])
        return [
            ("board_labels_truncated", board, ("boardLabels", "labels")),
            ("linked_prs_truncated", linked, ("linkedPullRequests", "pullRequests")),
            ("content_labels_truncated", issue, ("content", "labels")),
            ("content_labels_truncated", pull_card, ("content", "labels")),
        ]

    def test_truncated_nested_connections_force_manual_review(self):
        for reason, node, path in self._cases():
            conn = node
            for key in path:
                conn = conn[key]
            conn["totalCount"] = 21
            with self.subTest(reason=reason, card=node["fullDatabaseId"]):
                row = one(node, {1756: pull(1756)})
                self.assertIn(reason, row["why"])
                self.assertEqual(row["recommended_action"], "manual_review")

    def test_complete_nested_connection_counts_keep_the_suggestion(self):
        for reason, node, path in self._cases():
            conn = node
            for key in path:
                conn = conn[key]
            conn["totalCount"] = len(conn["nodes"])
            with self.subTest(reason=reason, card=node["fullDatabaseId"]):
                row = one(node, {1756: pull(1756)})
                self.assertNotIn(reason, row["why"])
                self.assertEqual(row["why"], [])
                self.assertEqual(row["recommended_action"], "suggest_done")

    def test_count_alone_cannot_prove_nested_nodes_are_complete(self):
        for reason, node, path in self._cases():
            conn = node[path[0]][path[1]]
            first = conn["nodes"][0]
            for entries, count in (([None], 1), ([first, first], 2), ([first], 0)):
                with self.subTest(reason=reason, entries=entries, count=count):
                    conn.update(nodes=entries, totalCount=count)
                    row = one(node, {1756: pull(1756)})
                    self.assertIn(reason, row["why"])
                    self.assertEqual(row["recommended_action"], "manual_review")

    def test_a_partial_native_pull_cannot_clear_a_second_card(self):
        native = card(1, "PullRequest", number=1756, merged=True, head="a" * 40)
        other = card(2, "DraftIssue", title="[PR #1756] 复核")
        native["content"]["labels"]["totalCount"] = 1
        for pair in ([native, other], [other, native]):
            # --limit can leave the native GraphQL card as the only evidence.
            self.assertEqual([r["recommended_action"] for r in rows(pair, {}, "yes")],
                             ["manual_review", "manual_review"])
        self.assertEqual(rows([native, other], {1756: pull(1756)}, "yes")[1]["recommended_action"],
                         "suggest_done")

    def test_missing_total_count_is_treated_as_truncated(self):
        node = card(5, "DraftIssue", title="[PR #1756] 复核", body="", linked=[1756])
        del node["linkedPullRequests"]["pullRequests"]["totalCount"]
        row = one(node, {1756: pull(1756)})
        self.assertIn("linked_prs_truncated", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_unset_null_outer_fields_stay_valid_while_missing_or_wrong_types_fail_closed(self):
        def wrap(node):
            return {"data": {"organization": {"projectV2": {"items": {
                "totalCount": 1, "pageInfo": {"hasNextPage": False, "endCursor": None},
                "nodes": [node]}}}}}, {}

        # Legitimate API `null` for unset outer fields must pass both fetch_board and reconcile.
        for field in ("boardLabels", "linkedPullRequests", "department", "skillTrack"):
            node = card(6, "Issue", number=100, title="[PR #1756] 复核", body="", linked=[1756])
            node[field] = None
            with self.subTest(unset_field=field):
                with patch.object(rec, "_gh_request", return_value=wrap(node)):
                    self.assertEqual(len(rec.fetch_board("t")), 1)
                row = one(node, {1756: pull(1756)})
                self.assertEqual(row["why"], [])
                self.assertEqual(row["recommended_action"], "suggest_done")

        # Missing or wrong-type outer connection fields must fail closed in both fetch_board and reconcile
        # without raising AttributeError.
        for field, reason in (("linkedPullRequests", "linked_prs_truncated"),
                              ("boardLabels", "board_labels_truncated")):
            for label, mutate in (("missing", lambda n, k=field: n.pop(k)),
                                  ("bool_true", lambda n, k=field: n.__setitem__(k, True)),
                                  ("list", lambda n, k=field: n.__setitem__(k, [])),
                                  ("string", lambda n, k=field: n.__setitem__(k, "x"))):
                node = card(7, "Issue", number=100, title="[PR #1756] 复核", body="", linked=[1756])
                mutate(node)
                with self.subTest(field=field, anomaly=label):
                    with patch.object(rec, "_gh_request", return_value=wrap(node)):
                        with self.assertRaises(ValueError):
                            rec.fetch_board("t")
                    row = one(node, {1756: pull(1756)})
                    self.assertIn(reason, row["why"])
                    self.assertEqual(row["recommended_action"], "manual_review")

            empty_dict_node = card(8, "Issue", number=100, title="[PR #1756] 复核", body="", linked=[1756])
            empty_dict_node[field] = {}
            with self.subTest(field=field, anomaly="empty_dict"):
                row = one(empty_dict_node, {1756: pull(1756)})
                self.assertIn(reason, row["why"])
                self.assertEqual(row["recommended_action"], "manual_review")

        # Missing or wrong-type outer single-select fields must also fail closed without AttributeError.
        for field in ("status", "department", "skillTrack"):
            for label, mutate in (("missing", lambda n, k=field: n.pop(k)),
                                  ("bool_true", lambda n, k=field: n.__setitem__(k, True)),
                                  ("non_str_name", lambda n, k=field: n.__setitem__(k, {"name": True}))):
                node = card(9, "Issue", number=100, title="[PR #1756] 复核", body="", linked=[1756])
                mutate(node)
                with self.subTest(select_field=field, anomaly=label):
                    with patch.object(rec, "_gh_request", return_value=wrap(node)):
                        with self.assertRaises(ValueError):
                            rec.fetch_board("t")
                    row = one(node, {1756: pull(1756)})
                    self.assertIn("board_field_invalid", row["why"])
                    self.assertEqual(row["recommended_action"], "manual_review")

        # Malformed archived flag must be refused by fetch_board rather than silently dropping a card.
        bad_archived = card(10, "DraftIssue", title="[PR #1756] 复核")
        bad_archived["isArchived"] = "false"
        with patch.object(rec, "_gh_request", return_value=wrap(bad_archived)):
            with self.assertRaises(ValueError):
                rec.fetch_board("t")


class RepositoryIdentity(unittest.TestCase):
    """Issues and pull requests share a numbering sequence per repository, not across repositories."""

    def test_a_linked_pull_request_elsewhere_is_not_resolved_here(self):
        node = card(4, "DraftIssue", title="外部专题",
                    linked=[(231, "https://github.com/other/pull-test/pull/231")])
        row = one(node, {231: pull(231)})
        self.assertEqual(row["referenced_prs"], [], "this repository's #231 is a different object")
        self.assertEqual(row["merged_in_main"], "external_reference")
        self.assertIn("external_reference", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")
        self.assertEqual(rec.wanted_pulls([node]), [], "the foreign number is not even fetched")

    def test_a_native_card_elsewhere_is_not_read_as_this_repository(self):
        node = card(5, "PullRequest", title="fork 专题", number=1756, merged=True, head="d" * 40,
                    merge="e" * 40, repo="Acfufu/lean-cn-law")
        row = one(node, {1756: pull(1756)})
        self.assertIn("external_reference", row["why"])
        self.assertIsNone(row["declared_pr"], "a fork pull request is not proof of anything here")
        self.assertEqual(row["reviewed_commit_sha"], "")
        self.assertEqual(rec.wanted_pulls([node]), [])

    def test_an_unreadable_repository_is_not_assumed_to_be_ours(self):
        node = card(6, "Issue", title="[PR #1756] x", body="", number=1490)
        del node["content"]["repository"]
        row = one(node, {1756: pull(1756)})
        self.assertIn("external_reference", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_a_foreign_url_in_prose_is_never_a_local_citation(self):
        got = rec.parse_refs("专题", "上游改动见 https://github.com/other/road/pull/42")
        self.assertEqual(got["refs"], [])
        self.assertEqual(got["external"], ["other/road#42"])
        node = card(7, "DraftIssue", title="专题", body="上游 https://github.com/other/road/pull/42")
        self.assertIn("external_reference", one(node, {})["why"])

    def test_the_shorthand_for_a_sibling_repository_is_not_our_number(self):
        got = rec.parse_refs("语料专题", "对照 cn-law-files#231 的语料快照")
        self.assertEqual(got["refs"], [], "cn-law-files#231 is not this repository's #231")
        self.assertEqual(got["external"], ["lean-cn-law/cn-law-files#231"])
        node = card(9, "DraftIssue", title="语料专题", body="对照 cn-law-files#231")
        row = one(node, {231: pull(231)})
        self.assertEqual(row["referenced_prs"], [])
        self.assertEqual(row["merged_in_main"], "external_reference")
        self.assertIn("sibling_repo_reference", row["why"])
        self.assertNotIn("external_reference", row["why"], "the org sibling is named, not called foreign")
        self.assertEqual(row["recommended_action"], "manual_review")
        self.assertEqual(rec.wanted_pulls([node]), [], "the sibling number is not even fetched here")

    def test_an_owner_qualified_shorthand_keeps_the_local_citation(self):
        got = rec.parse_refs("专题", "依据 lean-cn-law/cn-law-files#231，本仓见 #1756")
        self.assertEqual(got["refs"], [1756], "masking the sibling must not swallow the local number")
        self.assertEqual(got["external"], ["lean-cn-law/cn-law-files#231"])

    def test_our_own_repository_named_in_shorthand_is_still_local(self):
        got = rec.parse_refs("专题", "见 lean-cn-law/lean-cn-law#1756")
        self.assertEqual(got["refs"], [1756])
        self.assertEqual(got["external"], [])

    def test_one_digit_sibling_shorthand_matches_its_full_url(self):
        bodies = ("上游语料见 https://github.com/lean-cn-law/cn-law-files/pull/2",
                  "上游语料见 cn-law-files#2",
                  "上游语料见 lean-cn-law/cn-law-files/pull/2",
                  "上游语料见 cn-law-files/pull/2")
        for body in bodies:
            with self.subTest(body=body):
                got = rec.parse_refs("[PR #1756] 复核", body)
                self.assertEqual(got["refs"], [1756])
                self.assertEqual(got["external"], ["lean-cn-law/cn-law-files#2"])
        self.assertEqual(rec.parse_refs("专题", "见 other/repo/pull/42")["external"],
                         ["other/repo#42"], "a foreign repository path is equally recognized")
        node = card(1, "Issue", title="[PR #1756] 复核", body=bodies[1], number=1780)
        pulls = {1756: pull(1756), 2: pull(2, merged=False, state="open", merge="")}
        self.assertEqual(rec.wanted_pulls([node]), [1756], "the sibling number is not fetched as our #2")
        row = one(node, pulls)
        self.assertEqual(row["referenced_prs"], [1756], "our same-number pull request is never read")
        self.assertEqual(row["external_refs"], ["lean-cn-law/cn-law-files#2"])
        self.assertIn("sibling_repo_reference", row["why"])
        self.assertEqual(row["recommended_action"], "manual_review")

    def test_one_digit_own_shorthand_keeps_the_cited_legal_review_hold(self):
        bodies = ("关联 https://github.com/lean-cn-law/lean-cn-law/pull/7",
                  "关联 lean-cn-law/lean-cn-law#7",
                  "关联 lean-cn-law/lean-cn-law/pull/7")
        pulls = {1756: pull(1756), 7: pull(7, labels=[rec.LABEL_LEGAL_REVIEW])}
        outcomes = []
        for body in bodies:
            with self.subTest(body=body):
                node = card(2, "DraftIssue", title="[PR #1756] 复核", body=body)
                self.assertEqual(rec.wanted_pulls([node]), [7, 1756])
                row = one(node, pulls)
                self.assertEqual(row["referenced_prs"], [7, 1756])
                self.assertTrue(row["legal_review_open"])
                self.assertIn("cited_pr_needs_legal_review", row["hold_reason"])
                self.assertEqual(row["recommended_action"], "no_action")
                outcomes.append((row["recommended_action"], row["hold_reason"]))
        self.assertEqual(outcomes[0], outcomes[1], "the shorthand must match its full URL")
        self.assertEqual(outcomes[1], outcomes[2],
                         "the repo-qualified path must match its full URL")
        self.assertEqual(rec.parse_refs("专题", "另见 #2 与 #7 的判定")["refs"], [],
                         "bare single-digit numbers in prose remain text")

    def test_a_word_before_a_number_is_not_read_as_a_repository(self):
        for prose in ("PR#1756 已落地", "Fixes#1756", "scripts/x.py#1756", "README.md#1756",
                      "登记入 docs/STATUS.md#1756"):
            with self.subTest(prose=prose):
                got = rec.parse_refs("专题", prose)
                self.assertEqual(got["refs"], [1756], "a citation is never dropped by the shorthand guard")
                self.assertEqual(got["external"], [])

    def test_a_fork_owner_shorthand_is_not_this_repository(self):
        got = rec.parse_refs("专题", "对照 Acfufu/lean-cn-law#1756 的分支")
        self.assertEqual(got["refs"], [], "an uppercase owner is still another repository")
        self.assertEqual(got["external"], ["acfufu/lean-cn-law#1756"])
        node = card(10, "DraftIssue", title="专题", body="对照 Acfufu/lean-cn-law#1756")
        row = one(node, {1756: pull(1756)})
        self.assertIn("external_reference", row["why"], "a fork is not an organization sibling")
        self.assertEqual(rec.wanted_pulls([node]), [])

    def test_prose_or_anchor_before_a_number_stays_a_local_citation(self):
        for prose in ("见仓库#1756", "详见 docs/x.md#1756", "子任务-#1756", "参见 说明#1756"):
            with self.subTest(prose=prose):
                got = rec.parse_refs("专题", prose)
                self.assertEqual(got["refs"], [1756])
                self.assertEqual(got["external"], [])

    def test_a_page_anchor_on_another_site_is_not_a_citation(self):
        got = rec.parse_refs("专题", "条文原文见 https://example.gov.cn/detail#1756")
        self.assertEqual(got["refs"], [], "a fragment inside someone else's page is not our PR number")
        self.assertEqual(got["external"], [])
        node = card(11, "DraftIssue", title="专题", body="条文原文见 https://example.gov.cn/detail#1756")
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["referenced_prs"], [])
        self.assertEqual(row["merged_in_main"], "no_pr_reference")

    def test_a_github_url_fragment_still_resolves_locally(self):
        got = rec.parse_refs("专题", "依据 https://github.com/lean-cn-law/lean-cn-law/pull/1756"
                                    "#issuecomment-99999 的结论")
        self.assertEqual(got["refs"], [1756], "masking foreign anchors must not mask our own work item")
        self.assertEqual(got["external"], [])

    def test_a_github_url_with_a_numeric_fragment_keeps_our_item(self):
        got = rec.parse_refs("专题", "依据 https://github.com/lean-cn-law/lean-cn-law/pull/1756#1757 补正")
        self.assertEqual(got["refs"], [1756], "a URL fragment is not a second PR")

    def test_nonlocal_paths_and_fragments_do_not_prove_a_merge(self):
        for body in ("xlean-cn-law/lean-cn-law/pull/231", "参考cn-law-files#231", "参见Acfufu/lean-cn-law#231",
                     "x#231", "lean-cn-law/lean-cn-law.github.io#231", "lean-cn-law.github.io#231",
                     "https://github.com/lean-cn-law/cn-law-files/blob/main/file.md#231",
                     f"https://elsewhere.org/github.com/{SELF}/pull/231",
                     "https://github.com/Acfufu/lean-cn-law/pull/231#231"):
            with self.subTest(body=body):
                node = card(1, "DraftIssue", body=body)
                self.assertEqual(rec.wanted_pulls([node]), [])
                self.assertNotEqual(one(node, {231: pull(231)})["recommended_action"], "suggest_done")
                self.assertEqual(rec.parse_refs("", body + "，本仓 #1756")["refs"], [1756])

    def test_prose_does_not_hide_the_next_citation(self):
        url = f"https://github.com/{SELF}/pull/1684"
        for body in (f"另见（{url}）", f"另见 {url}的证据", f"\x60{url}\x60", f"{url},#1756"):
            with self.subTest(body=body):
                node = card(1, "DraftIssue", body=body + "，见 #1756")
                self.assertEqual(rec.wanted_pulls([node]), [1684, 1756])
        self.assertEqual(rec.parse_refs("", "参见 #175612")["refs"], [175612])
        self.assertEqual(rec.parse_refs("", f"{url},#1756")["refs"], [1684, 1756])

    def test_linked_number_and_url_have_to_agree(self):
        node = card(1, "DraftIssue", linked=[(1756, f"https://github.com/{SELF}/pull/1900")])
        self.assertEqual(one(node, {1756: pull(1756)})["recommended_action"], "manual_review")
        self.assertEqual(rec.wanted_pulls([node]), [])

    def test_chinese_paths_and_punctuation_have_distinct_boundaries(self):
        for url in ("https://example.gov.cn/法规#1756", "https://example.org:443/条文#1756"):
            with self.subTest(url=url):
                self.assertEqual(rec.parse_refs("", url)["refs"], [])
        link = f"https://github.com/{SELF}/pull/1900"
        for body in (f"#1756 另见 {link}：待核", f"{link}另见#1756", f"#1756 另见 {link}。"):
            with self.subTest(body=body):
                node = card(1, "DraftIssue", body=body)
                self.assertEqual(rec.wanted_pulls([node]), [1756, 1900])
                self.assertEqual(one(node, {1756: pull(1756), 1900: pull(1900, merged=False)})[
                    "recommended_action"], "manual_review")

    def test_mixed_case_url_does_not_drop_an_open_pull(self):
        node = card(1, "DraftIssue", body=f"#1756 https://github.com/{SELF.upper()}/pull/1900")
        self.assertEqual(rec.wanted_pulls([node]), [1756, 1900])
        got = one(node, {1756: pull(1756), 1900: pull(1900, merged=False, state="open")})
        self.assertEqual(got["recommended_action"], "manual_review")

    def test_markdown_formatted_urls_match_plain_urls(self):
        link = f"https://github.com/{SELF}/pull/1900"
        bare = f"github.com/{SELF}/pull/1900"
        pulls = {1756: pull(1756), 1900: pull(1900, labels=[rec.LABEL_LEGAL_REVIEW])}
        plain_row = one(card(1, "DraftIssue", body=f"#1756 {link}"), pulls)
        self.assertEqual(plain_row["recommended_action"], "no_action")
        self.assertIn("cited_pr_needs_legal_review", plain_row["hold_reason"])

        for body in (
            f"#1756 {link}",
            f"#1756 **{link}**",
            f"#1756 *{link}*",
            f"#1756 _{link}_",
            f"#1756 __{link}__",
            f"#1756 ~~{link}~~",
            f"#1756 [{link}]",
            f"#1756 |{link}|",
            f"#1756 '{link}'",
            f"#1756 **{link}/files**",
            f"#1756 **{link}#issuecomment-123**",
            f"#1756 **{bare}**",
            f"#1756 _{bare}_",
            f"**{link}**另见#1756",
            f"**{link}/files**另见#1756",
            f"**{link}**#1756",
            f"**{link}#issuecomment-1**#1756",
        ):
            with self.subTest(body=body):
                node = card(2, "DraftIssue", body=body)
                self.assertEqual(rec.wanted_pulls([node]), [1756, 1900])
                row = one(node, pulls)
                self.assertEqual(row["recommended_action"], plain_row["recommended_action"])
                self.assertEqual(row["hold_reason"], plain_row["hold_reason"])

        # Formatted external references must stay external instead of disappearing or leaking locally.
        for body, expected_external in (
            ("**https://github.com/other/repo/pull/1900**", ["other/repo#1900"]),
            ("_Acfufu/lean-cn-law#231_", ["acfufu/lean-cn-law#231"]),
            ("_cn-law-files#231_", ["lean-cn-law/cn-law-files#231"]),
        ):
            with self.subTest(external_body=body):
                got = rec.parse_refs("", body)
                self.assertEqual(got["refs"], [])
                self.assertEqual(got["external"], expected_external)

        # Malformed PR path suffixes and non-GitHub anchors inside emphasis stay ignored; trailing
        # local citations after an emphasized non-GitHub URL remain visible.
        for bad in (f"{link}foo", f"{link}_foo", f"{link}__foo", f"{link}-foo",
                    f"https://github.com/{SELF}/pull/12345678901",
                    "**https://example.gov.cn/law_detail#1756**"):
            with self.subTest(malformed=bad):
                self.assertEqual(rec.parse_refs("", bad)["refs"], [])
        self.assertEqual(rec.parse_refs("", "*https://example.gov.cn/detail*#1756")["refs"], [1756])

    def test_the_own_repository_still_resolves(self):
        node = card(8, "DraftIssue", title="本仓专题",
                    linked=[(1756, "https://github.com/lean-cn-law/lean-cn-law/pull/1756")])
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["referenced_prs"], [1756])
        self.assertEqual(row["recommended_action"], "suggest_done")


class StateSpelling(unittest.TestCase):
    """GraphQL answers `OPEN`/`CLOSED`/`PENDING` and REST answers lowercase; both are read."""

    def test_the_graphql_enum_closes_a_done_card(self):
        node = card(9, "Issue", title="[PR #1756] x", body="", number=1490, state="CLOSED",
                    status=rec.STATUS_DONE)
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["why"], [], "a closed issue is not still open")
        self.assertEqual(row["recommended_action"], "no_action")

    def test_every_other_state_stays_with_a_human(self):
        for value in ("OPEN", "PENDING"):
            node = card(10, "Issue", title="[PR #1756] x", body="", number=1490, state=value,
                        status=rec.STATUS_DONE)
            row = one(node, {1756: pull(1756)})
            self.assertIn("issue_still_open", row["why"], value)
            self.assertEqual(row["recommended_action"], "manual_review", value)

    def test_rest_lowercase_is_normalised_at_the_same_boundary(self):
        self.assertEqual(rec._pull_state(1, {"number": 1, "state": "closed"})["state"], "CLOSED")
        self.assertEqual(rec._pull_state(1, {"number": 1, "state": "MERGED"})["state"], "MERGED")


class AxisMirror(unittest.TestCase):
    def test_department_matches_repository_label(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", dept="民法商法")
        row = one(node, {1756: pull(1756, labels=["dept:civil-commercial"])})
        self.assertEqual(row["department_agrees"], "agree")

    def test_department_conflict_is_named(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", dept="民法商法")
        row = one(node, {1756: pull(1756, labels=["dept:criminal"])})
        self.assertEqual(row["department_agrees"], "conflict")
        self.assertIn("department: card 民法商法 vs repository dept:criminal", row["axis_conflicts"])

    def test_unlabelled_axis_is_uncomparable_not_agreeing(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", dept="民法商法")
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["department_agrees"], "uncomparable")
        self.assertEqual(row["skill_track_agrees"], "uncomparable")

    def test_a_draft_issue_never_agrees_with_its_own_board_labels(self):
        # The board Labels field mirrors repository labels, but comparing a select to that mirror
        # would only prove the card is internally consistent.
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", dept="民法商法",
                    track="Cross-Disciplinary", board_labels=["dept:civil-commercial",
                                                              "track:cross-disciplinary"])
        row = one(node, {1756: pull(1756)})
        self.assertEqual(row["department_agrees"], "uncomparable")
        self.assertEqual(row["skill_track_agrees"], "uncomparable")
        self.assertEqual(sorted(row["mirrored_labels"]),
                         ["dept:civil-commercial", "track:cross-disciplinary"])

    def test_an_issue_card_is_checked_against_its_own_repository_labels(self):
        node = card(1, "Issue", title="认领", body="", number=1778, dept="刑法", labels=["dept:criminal"])
        self.assertEqual(one(node, {})["department_agrees"], "agree")

    def test_the_resolved_pull_request_label_wins_over_the_issue_label(self):
        # Live shape of the `claim-legacy` 认领 cards: the issue carries no dept label, the cited pull
        # request does, and that is the pair worth checking.
        node = card(1, "Issue", title="认领：核安全法专题", body="实现见 lean-cn-law/lean-cn-law/pull/1265",
                    number=1300, dept="行政法", labels=["claim-legacy"])
        row = one(node, {1265: pull(1265, labels=["dept:administrative"])})
        self.assertEqual(row["declared_pr"], 1265)
        self.assertEqual(row["department_agrees"], "agree")
        node = card(2, "Issue", title="认领：核安全法专题", body="实现见 lean-cn-law/lean-cn-law/pull/1265",
                    number=1300, dept="刑法", labels=["claim-legacy"])
        self.assertEqual(one(node, {1265: pull(1265, labels=["dept:administrative"])})["department_agrees"],
                         "conflict")

    def test_track_uses_the_shared_constants(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", track="Lean Engineering")
        row = one(node, {1756: pull(1756, labels=[rec.TRACK_LEAN])})
        self.assertEqual(row["skill_track_agrees"], "agree")

    def test_a_board_option_without_a_repository_label_is_not_a_conflict(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", track="Domain Lead")
        row = one(node, {1756: pull(1756, labels=[rec.TRACK_LEAN])})
        self.assertEqual(row["skill_track_agrees"], "no_counterpart")
        self.assertEqual(row["skill_track_field"], "Domain Lead")

    def test_pull_request_labels_win_over_the_card_projection(self):
        node = card(1, "DraftIssue", title="[PR #1756] x", body="", dept="刑法")
        row = one(node, {1756: pull(1756, labels=["dept:civil-commercial"])})
        self.assertEqual(row["department_agrees"], "conflict")


class ReportShape(unittest.TestCase):
    def setUp(self):
        self.rows = rows([
            card(1, "DraftIssue", title="[PR #1756] 已落地", body="", status=rec.STATUS_PROGRESS),
            card(2, "DraftIssue", title="[PR #1684] 未合并", body="", status=rec.STATUS_DONE),
            card(3, "Issue", title="待认领", body="", number=1778, status=rec.STATUS_TODO),
            card(4, "DraftIssue", title="[PR #1600] 复核中", body="", status=rec.STATUS_LEGAL),
        ], {1756: pull(1756, merge="f" * 40), 1684: pull(1684, merged=False, state="open", merge=""),
            1600: pull(1600, merge="g" * 40)})

    def test_anomalies_only_by_default(self):
        text = rec.report(self.rows)
        self.assertIn("listed cards: 3", text)
        self.assertIn("[suggest_done]", text)
        self.assertNotIn("待认领", text)
        self.assertIn("actions: suggest_done=1, manual_review=1, no_action=2", text)

    def test_a_held_card_is_locatable_without_the_all_flag(self):
        # The header counts legal holds, so the default view has to name which cards they are.
        text = rec.report(self.rows)
        held = next(ln for ln in text.splitlines() if "复核中" in ln)
        self.assertIn("[no_action]", held)
        self.assertIn("holds=card_status_legal_review", held)
        self.assertIn("legal holds: 1", text)

    def test_all_flag_replays_every_card(self):
        text = rec.report(self.rows, show_all=True)
        self.assertIn("cards reconciled: 4", text)
        self.assertNotIn("anomalies only", text)
        self.assertIn("待认领", text)

    def test_counts_are_self_consistent(self):
        text = rec.report(self.rows, show_all=True, base_anchor="main @ deadbeef")
        self.assertIn("ancestry base: main @ deadbeef", text)
        listed = sum(1 for line in text.splitlines() if line.startswith("  ["))
        self.assertEqual(listed, 4)
        self.assertIn("legal holds: 1", text)

    def test_landed_proof_is_counted_in_the_header(self):
        text = rec.report(self.rows, show_all=True)
        self.assertIn("landed proofs: head=2", text)

    def test_report_text_is_advice_only(self):
        for row in self.rows:
            self.assertIn(row["recommended_action"], rec.ACTIONS)
        self.assertNotIn("move_card", rec.ACTIONS)

    def test_an_axis_conflict_alone_is_listed_and_quoted(self):
        extra = rows([card(5, "DraftIssue", title="[PR #1717] 已落地", body="", status=rec.STATUS_DONE,
                           track="Lean Engineering")],
                     {1717: pull(1717, merge="h" * 40, labels=[rec.TRACK_CROSS])})
        self.assertEqual(extra[0]["recommended_action"], "no_action")
        text = rec.report(self.rows + extra)
        self.assertIn("listed cards: 4", text)
        line = next(ln for ln in text.splitlines() if "#1717" in ln)
        self.assertIn("[no_action]", line)
        self.assertIn("skill_track: card Lean Engineering vs repository track:cross-disciplinary", line)


if __name__ == "__main__":
    unittest.main()
