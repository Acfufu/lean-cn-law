#!/usr/bin/env python3
"""Offline tests for the read-only board/repository reconciliation (#1463 stage 2)."""
from __future__ import annotations

from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import board_repo_reconcile as rec  # noqa: E402


def card(item_id, typename, *, title="", body="", number=None, status=rec.STATUS_PROGRESS,
         labels=(), board_labels=(), dept=None, track=None, linked=(), state=None,
         merged=None, head="", merge="", is_draft=False, archived=False):
    """Build one board node exactly as the GraphQL selection returns it."""
    content = {"__typename": typename, "title": title, "body": body,
               "labels": {"nodes": [{"name": name} for name in labels]}}
    if number is not None:
        content["number"] = number
    if typename == "Issue":
        content["state"] = state or "open"
    if typename == "PullRequest":
        content.update({"state": state or "open", "isDraft": is_draft, "merged": bool(merged),
                        "headRefOid": head, "mergeCommit": {"oid": merge} if merge else None})
    node = {
        "fullDatabaseId": str(item_id),
        "isArchived": archived,
        "updatedAt": "2026-12-13T03:00:00Z",
        "status": {"name": status} if status else {},
        "department": {"name": dept} if dept else {},
        "skillTrack": {"name": track} if track else {},
        "boardLabels": {"labels": {"nodes": [{"name": name} for name in board_labels]}},
        "linkedPullRequests": {"pullRequests": {"nodes": [{"number": n, "url": f"u{n}"} for n in linked]}},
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
    def test_board_read_and_pull_read_are_query_only(self):
        calls = []

        def fake(method, url, token, payload=None):
            calls.append((method, url, payload))
            if url.endswith("/graphql"):
                return ({"data": {"organization": {"projectV2": {"items": {
                    "totalCount": 1, "pageInfo": {"hasNextPage": False, "endCursor": None},
                    "nodes": [{"fullDatabaseId": "1", "isArchived": False,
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
        self.assertIn("label_needs_legal_review", row["hold_reason"])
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
        node = card(1, "PullRequest", title="专题", number=1756, merged=False, state="open")
        row = one(node, {1756: pull(1756, merged=False, state="open")})
        self.assertEqual(row["recommended_action"], "no_action")
        self.assertEqual(row["merged_in_main"], "not_merged")

    def test_issue_number_is_never_read_as_a_pull_request(self):
        node = card(1, "Issue", title="复核请求", body="由 #1779 完成", number=1778, status=rec.STATUS_DONE,
                    state="closed")
        row = one(node, {1779: pull(1779)})
        self.assertEqual(row["declared_pr"], 1779)
        self.assertEqual(row["referenced_prs"], [1779])
        self.assertEqual(row["why"], [])

    def test_closed_card_on_an_open_issue_needs_a_human(self):
        node = card(1, "Issue", title="复核请求", body="由 #1779 完成", number=1778, status=rec.STATUS_DONE,
                    state="open")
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
