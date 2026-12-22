#!/usr/bin/env python3
"""Offline unit tests for scripts/auto_merge_converged.py and its read-only workflow contract."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import auto_merge_converged as amc  # noqa: E402
import repo_rsi_digest as rsi  # noqa: E402

HEAD_SHA = "a" * 40
OLD_SHA = "b" * 40
BASE_SHA = "c" * 40
WORKFLOW_ID = 446055260
ZERO_DRIFT: dict = {"complete": True, "commits": [], "files": []}


def _v2_converged_body(head: str = HEAD_SHA, *, high_impact: bool = False) -> str:
    hi_lines = "\n**High-Impact**: REQUIRED\n- **High-Impact**: PASS — verified.\n" if high_impact else "\n"
    return (
        f"### Independent PR Audit (`{head}`)\n\n"
        f"**Scope**: K{hi_lines}"
        "- **Intent**: PASS — ok\n"
        "- **System**: PASS — ok\n"
        "- **Safety**: PASS — ok\n"
        "- **K**: PASS — ok\n\n"
        "**VERDICT: CONVERGED**\n"
    )


def _make_run_meta(
    *,
    pr_number: int = 100,
    run_id: int = 50001,
    workflow_id: int = WORKFLOW_ID,
    event: str = "pull_request",
    path: str = amc.CANONICAL_CI_WORKFLOW_PATH,
    head_sha: str = HEAD_SHA,
    base_sha: str = BASE_SHA,
    pull_requests: list[dict] | None = None,
) -> dict:
    if pull_requests is None:
        pull_requests = [
            {
                "number": pr_number,
                "head": {"sha": head_sha},
                "base": {"sha": base_sha},
            }
        ]
    return {
        "id": run_id,
        "run_attempt": 1,
        "status": "completed",
        "conclusion": "success",
        "workflow_id": workflow_id,
        "event": event,
        "path": path,
        "head_sha": head_sha,
        "pull_requests": pull_requests,
    }


def _make_check_run(
    name: str,
    *,
    status: str = "COMPLETED",
    conclusion: str = "SUCCESS",
    run_id: int = 50001,
    run_attempt: int = 1,
    created_at: str = "2026-12-19T08:00:00Z",
    workflow_name: str | None = amc.CANONICAL_CI_WORKFLOW,
    workflow_id: int | None = WORKFLOW_ID,
    event: str = "pull_request",
    include_run_meta: bool = True,
    annotations: list[dict] | None = None,
    annotations_truncated: bool = False,
) -> dict:
    ctx: dict = {
        "__typename": "CheckRun",
        "name": name,
        "status": status,
        "conclusion": conclusion,
        "startedAt": created_at,
        "completedAt": created_at,
        "databaseId": run_id * 10 + run_attempt,
        "annotations": {
            "totalCount": len(annotations or ()),
            "pageInfo": {"hasNextPage": annotations_truncated},
            "nodes": list(annotations or ()),
        },
    }
    if include_run_meta:
        wf_obj: dict = {}
        if workflow_name is not None:
            wf_obj["name"] = workflow_name
        if workflow_id is not None:
            wf_obj["databaseId"] = workflow_id
        ctx["checkSuite"] = {
            "workflowRun": {
                "databaseId": run_id,
                "runNumber": 100,
                "runAttempt": run_attempt,
                "event": event,
                "createdAt": created_at,
                "workflow": wf_obj,
            }
        }
    return ctx


def _make_commit(
    oid: str = HEAD_SHA,
    *,
    author_login: str | None = "contrib1",
    author_email: str = "contrib1@users.noreply.github.com",
    committer_login: str | None = "contrib1",
    committer_name: str = "Contributor",
    committer_email: str = "contrib1@users.noreply.github.com",
    message: str = "feat(demo): add model",
) -> dict:
    return {
        "commit": {
            "oid": oid,
            "author": {
                "user": {"login": author_login} if author_login is not None else None,
                "name": author_login or "Unknown",
                "email": author_email,
            },
            "committer": {
                "user": {"login": committer_login} if committer_login is not None else None,
                "name": committer_name,
                "email": committer_email,
            },
            "message": message,
        }
    }


def _make_pr(
    *,
    number: int = 100,
    author: str = "contrib1",
    state: str = "OPEN",
    is_draft: bool = False,
    base_ref: str = "main",
    base_sha: str = BASE_SHA,
    head_ref: str = "feat/demo",
    head_owner: str = "contrib1",
    head_sha: str = HEAD_SHA,
    mergeable: str = "MERGEABLE",
    merge_state: str = "CLEAN",
    labels: list[str] | None = None,
    files: list[str] | list[dict] | None = None,
    changed_files: int | None = None,
    files_truncated: bool = False,
    unresolved_threads: int = 0,
    threads_truncated: bool = False,
    reviews: list[dict] | None = None,
    reviews_truncated: bool = False,
    commits: list[dict] | None = None,
    commits_truncated: bool = False,
    check_contexts: list[dict] | None = None,
    checks_truncated: bool = False,
    updated_at: str = "2026-12-19T08:00:00Z",
) -> dict:
    if labels is None:
        labels = ["dept:economic", "track:cross-disciplinary"]
    if files is None:
        file_nodes = [{"path": "CnLaw/Semantics/Economic/Demo/Rule.lean", "changeType": "MODIFIED"}]
    else:
        file_nodes = [
            f if isinstance(f, dict) else {"path": f, "changeType": "MODIFIED"}
            for f in files
        ]
    if changed_files is None:
        changed_files = len(file_nodes)
    if reviews is None:
        reviews = [
            {
                "author": {"login": "zaenzhang", "__typename": "User"},
                "authorAssociation": "MEMBER",
                "state": "APPROVED",
                "body": _v2_converged_body(head_sha),
                "submittedAt": "2026-12-19T08:05:00Z",
                "commit": {"oid": head_sha},
            }
        ]
    if commits is None:
        commits = [_make_commit(head_sha, author_login=author, committer_login=author)]
    if check_contexts is None:
        check_contexts = [
            _make_check_run("verify"),
            _make_check_run("verify-national"),
        ]
    return {
        "number": number,
        "title": f"PR #{number}",
        "url": f"https://github.com/lean-cn-law/lean-cn-law/pull/{number}",
        "state": state,
        "isDraft": is_draft,
        "baseRefName": base_ref,
        "baseRefOid": base_sha,
        "headRefName": head_ref,
        "headRefOid": head_sha,
        "changedFiles": changed_files,
        "mergeable": mergeable,
        "mergeStateStatus": merge_state,
        "createdAt": "2026-12-19T07:00:00Z",
        "updatedAt": updated_at,
        "author": {"login": author},
        "headRepositoryOwner": {"login": head_owner},
        "labels": {"pageInfo": {"hasNextPage": False}, "nodes": [{"name": l} for l in labels]},
        "files": {"pageInfo": {"hasNextPage": files_truncated}, "nodes": file_nodes},
        "reviewThreads": {
            "pageInfo": {"hasNextPage": threads_truncated},
            "nodes": [{"isResolved": False} for _ in range(unresolved_threads)],
        },
        "reviews": {"pageInfo": {"hasPreviousPage": reviews_truncated}, "nodes": reviews},
        "commits": {"totalCount": len(commits), "pageInfo": {"hasNextPage": commits_truncated}, "nodes": commits},
        "headCommit": {
            "nodes": [
                {
                    "commit": {
                        "oid": head_sha,
                        "statusCheckRollup": {
                            "contexts": {
                                "pageInfo": {"hasNextPage": checks_truncated, "endCursor": None},
                                "nodes": check_contexts,
                            }
                        },
                    }
                }
            ]
        },
    }


def _eval(pr: dict, **kwargs) -> amc.MergeDecision:
    """Helper supplying matching workflow_run_meta and ZERO_DRIFT by default."""
    kwargs.setdefault("workflow_run_meta", _make_run_meta(pr_number=pr["number"], head_sha=pr["headRefOid"]))
    kwargs.setdefault("main_drift", ZERO_DRIFT)
    return amc.evaluate_pr(pr, **kwargs)


class AutoMergeGateTests(unittest.TestCase):
    def test_objection_requires_later_matching_audit_by_the_same_reviewer(self) -> None:
        vote = _make_pr()["reviews"]["nodes"][0]
        other = dict(vote, author={"login": "peer", "__typename": "User"},
                     body=_v2_converged_body(high_impact=True), submittedAt="2026-12-19T08:15:00Z")
        objection = dict(vote, commit={"oid": OLD_SHA}, state="CHANGES_REQUESTED", body="Revise")
        for minute, allowed in (("00", True), ("05", False), ("10", False)):
            for oid in (OLD_SHA, HEAD_SHA):
                request = dict(objection, submittedAt=f"2026-12-19T08:{minute}:00Z", commit={"oid": oid})
                for reviews in ([request, vote, other], [other, vote, request]):
                    with self.subTest(minute=minute, oid=oid, order=reviews[0]["state"]):
                        self.assertEqual(_eval(_make_pr(reviews=reviews)).eligible, allowed)
        request = dict(objection, submittedAt="2026-12-19T08:00:00Z")
        for high in (False, True):
            audit = dict(vote, body=_v2_converged_body(high_impact=high))
            pr = _make_pr(files=["CnLaw/Kernel/Organization.lean"], reviews=[request, audit, other])
            self.assertEqual(_eval(pr).eligible, high)

    def test_commit_pages_must_cover_known_participants_and_the_head(self) -> None:
        for ids, count in (([HEAD_SHA], 2), ([HEAD_SHA, HEAD_SHA], 2), ([OLD_SHA], 1)):
            inconsistent = _make_pr(commits=[_make_commit(sha) for sha in ids])
            inconsistent["commits"]["totalCount"] = count
            with self.subTest(ids=ids, count=count):
                self.assertEqual(_eval(inconsistent).action, "HOLD_PARTICIPANT_UNKNOWN")
        known = _make_commit(OLD_SHA, author_login="zaenzhang")
        pr = _make_pr(commits=[known], commits_truncated=True)
        pr["commits"]["totalCount"] = 2
        head = _make_commit(HEAD_SHA)
        unseen = _make_commit(BASE_SHA)
        for pages in ([head], [head, head], [unseen, head], [known, unseen]):
            with self.subTest(pages=pages):
                self.assertEqual(_eval(pr, all_commits=pages).action, "HOLD_PARTICIPANT_UNKNOWN")
        self.assertEqual(_eval(pr, all_commits=[known, head]).action, "SKIP")
        # A second source must never erase a first-page participant.
        self.assertFalse(_eval(pr, all_commits=[_make_commit(OLD_SHA), head]).eligible)
        pr["commits"]["nodes"] = [unseen]
        self.assertTrue(_eval(pr, all_commits=[unseen, head]).eligible)

        def rest(sha: str) -> dict:
            return {"sha": sha, "author": {"login": "contrib1"}, "committer": {"login": "contrib1"},
                    "commit": {"message": "sample"}}

        self.assertTrue(_eval(pr, all_commits=[rest(BASE_SHA), rest(HEAD_SHA)]).eligible)
        pr["commits"]["nodes"] = [known]
        self.assertFalse(_eval(pr, all_commits=[rest(OLD_SHA), rest(HEAD_SHA)]).eligible)

    def test_malformed_rest_pages_are_not_silently_dropped(self) -> None:
        for pages in ([[{}], {}], [[{}], []], [[{}, None]]):
            with self.subTest(pages=pages), patch.object(amc.subprocess, "check_output", return_value=json.dumps(pages)):
                self.assertIsNone(amc.fetch_check_run_annotations("owner/repo", 42))
                self.assertIsNone(amc.fetch_all_pr_commits("owner/repo", 100))

    def test_new_workflow_attempt_cannot_reuse_old_green_checks(self) -> None:
        for status, conclusion in (("in_progress", None), ("completed", "failure"), ("completed", "success")):
            with self.subTest(status=status, conclusion=conclusion):
                meta = dict(_make_run_meta(), run_attempt=2, status=status, conclusion=conclusion)
                self.assertEqual(_eval(_make_pr(), workflow_run_meta=meta).action, "HOLD_CI")
        for field in ("run_attempt", "status", "conclusion"):
            meta = _make_run_meta()
            meta.pop(field)
            self.assertFalse(_eval(_make_pr(), workflow_run_meta=meta).eligible)

    def test_annotation_pages_cannot_erase_warnings_or_replace_missing_evidence(self) -> None:
        warning = {"message": "Norm–Semantics verification failed; independent review required."}
        advisory = {"message": "Existing gates remain required."}
        for first, page, eligible in (
            (warning, [], False), (warning, [advisory, advisory], False),
            (warning, [warning, advisory], False), (advisory, [advisory, warning], False),
            (advisory, [advisory], False), (advisory, [advisory, {}], False),
            (advisory, [advisory, advisory], True),
        ):
            with self.subTest(first=first, page=page):
                check = _make_check_run("verify", annotations=[first], annotations_truncated=True)
                check["annotations"]["totalCount"] = 2
                check["databaseId"] = 42
                pr = _make_pr(check_contexts=[check, _make_check_run("verify-national")])
                self.assertEqual(_eval(pr, extra_annotations={42: page}).eligible, eligible)

    def test_abbreviated_flags_never_authorize_writes(self) -> None:
        with (
            patch.object(amc, "fetch_open_prs", return_value=[]),
            patch.object(amc, "execute_squash_merge") as merge,
            patch.object(amc, "_flush_outputs"),
            patch.object(sys, "stderr"),
        ):
            for flag in ("--a", "--app", "--appl"):
                with self.subTest(flag=flag):
                    with self.assertRaises(SystemExit) as error:
                        amc.main([flag])
                    self.assertEqual(error.exception.code, 2)
            merge.assert_not_called()

    def test_live_rechecks_pin_the_initial_head_even_on_retry(self) -> None:
        pr = _make_pr()
        original = _eval(pr)
        changed = _eval(_make_pr(head_sha=OLD_SHA))
        self.assertTrue(original.eligible and changed.eligible)
        for refreshed, expected in (([changed, changed], 0), ([original, changed], 1), ([original, original], 2)):
            with (
                self.subTest(expected=expected),
                patch.object(amc, "fetch_open_prs", return_value=[pr]),
                patch.object(amc, "fetch_single_pr", return_value=pr),
                patch.object(amc, "_hydrate_and_evaluate", return_value=original),
                patch.object(amc, "_refresh_fresh_decision", side_effect=refreshed),
                patch.object(amc, "_flush_outputs") as reports,
                patch.object(amc.time, "sleep"),
                patch.object(amc, "execute_squash_merge", side_effect=[
                    (False, "base branch was modified"), (True, "ok")
                ]) as merge,
            ):
                amc.main(["--pr", "100", "--apply"])
                self.assertEqual(merge.call_count, expected)
                self.assertTrue(all(call.args[2] == HEAD_SHA for call in merge.call_args_list))
                if expected < 2:
                    self.assertFalse(reports.call_args.kwargs["ranked"])
                    self.assertFalse(reports.call_args.kwargs["merged"])

    def test_changed_head_stops_even_while_waiting_for_mergeability(self) -> None:
        pr = _make_pr()
        changed = _make_pr(head_sha=OLD_SHA, mergeable="UNKNOWN", merge_state="BLOCKED")
        with (
            patch.object(amc, "fetch_open_prs", return_value=[pr]),
            patch.object(amc, "fetch_single_pr", side_effect=[pr, changed, pr]) as fetch,
            patch.object(amc, "_hydrate_and_evaluate", side_effect=[_eval(pr), _eval(changed), _eval(pr)]),
            patch.object(amc, "execute_squash_merge", return_value=(True, "ok")) as merge,
            patch.object(amc, "_flush_outputs"),
            patch.object(amc.time, "sleep"),
        ):
            amc.main(["--pr", "100", "--apply"])
            self.assertEqual(fetch.call_count, 2)
            merge.assert_not_called()

    def test_ordinary_pr_requires_parsed_independent_audit_not_bare_lgtm_approval(self) -> None:
        dec_approved = _eval(_make_pr())
        self.assertTrue(dec_approved.eligible, dec_approved)
        self.assertEqual(dec_approved.action, "MERGE")
        self.assertEqual(dec_approved.converged_by, ("zaenzhang",))

        commented_pr = _make_pr(
            reviews=[
                {
                    "author": {"login": "Acfufu", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "COMMENTED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                }
            ]
        )
        dec_commented = _eval(commented_pr)
        self.assertTrue(dec_commented.eligible, dec_commented)
        self.assertEqual(dec_commented.converged_by, ("Acfufu",))

        bare_lgtm = _make_pr(
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": "LGTM",
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                }
            ]
        )
        dec_bare = _eval(bare_lgtm)
        self.assertFalse(dec_bare.eligible)
        self.assertEqual(dec_bare.action, "HOLD_NEEDS_AUDIT")

        superseded = _make_pr(
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "COMMENTED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "COMMENTED",
                    "body": "Hold on, checking one more edge case",
                    "submittedAt": "2026-12-19T08:06:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ]
        )
        self.assertFalse(_eval(superseded).eligible)

    def test_participants_exclude_positive_votes_but_preserve_unresolved_historical_cr(self) -> None:
        # P1-1 regression: reviewer `laazy` filed CR on OLD_SHA, then pushed a follow-up commit
        # (becoming a participant), while `zaenzhang` gave CONVERGED on HEAD_SHA.
        # `laazy`'s historical CR MUST NOT disappear with participant filtering!
        former_cr_became_participant = _make_pr(
            commits=[
                _make_commit(OLD_SHA, author_login="contrib1", committer_login="contrib1"),
                _make_commit(HEAD_SHA, author_login="laazy", committer_login="laazy"),
            ],
            reviews=[
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Check edge case",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": OLD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ],
        )
        dec = _eval(former_cr_became_participant)
        self.assertFalse(dec.eligible)
        self.assertEqual(dec.action, "HOLD_STALE_CROSS_CR")
        self.assertEqual(dec.stale_cross_reviewers, ("laazy",))

        # Even if `laazy` tries to self-approve on HEAD after pushing a commit, they are no longer
        # independent so their earlier CR still requires human resolution.
        self_clear_attempt = _make_pr(
            commits=[
                _make_commit(OLD_SHA, author_login="contrib1", committer_login="contrib1"),
                _make_commit(HEAD_SHA, author_login="laazy", committer_login="laazy"),
            ],
            reviews=[
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Check edge case",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": OLD_SHA},
                },
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T07:30:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ],
        )
        dec_self = _eval(self_clear_attempt)
        self.assertFalse(dec_self.eligible)
        self.assertEqual(dec_self.action, "HOLD_STALE_CROSS_CR")
        self.assertEqual(dec_self.stale_cross_reviewers, ("laazy",))

        # Maintainer who pushed a fix commit cannot supply the sole positive audit.
        pushed_by_reviewer = _make_pr(
            commits=[
                _make_commit(OLD_SHA, author_login="contrib1", committer_login="contrib1"),
                _make_commit(HEAD_SHA, author_login="zaenzhang", committer_login="zaenzhang"),
            ]
        )
        self.assertEqual(_eval(pushed_by_reviewer).action, "SKIP")

        # Co-authored-by via GitHub noreply excludes reviewer.
        coauthored_by_reviewer = _make_pr(
            commits=[
                _make_commit(
                    HEAD_SHA,
                    message="fix: polish\n\nCo-authored-by: zaenzhang <23573175+zaenzhang@users.noreply.github.com>",
                )
            ]
        )
        self.assertFalse(_eval(coauthored_by_reviewer).eligible)

        # Unlinked commit author / unresolved human co-author / truncated commits hold.
        self.assertEqual(
            _eval(_make_pr(commits=[_make_commit(HEAD_SHA, author_login=None, author_email="m@example.com")])).action,
            "HOLD_PARTICIPANT_UNKNOWN",
        )
        self.assertEqual(
            _eval(_make_pr(commits=[_make_commit(HEAD_SHA, message="feat\n\nCo-authored-by: X <x@example.com>")])).action,
            "HOLD_PARTICIPANT_UNKNOWN",
        )
        self.assertEqual(_eval(_make_pr(commits_truncated=True)).action, "HOLD_PARTICIPANT_UNKNOWN")

        # Known AI co-author + GitHub web-flow committer remain eligible.
        ai_and_webflow = _make_pr(
            commits=[
                _make_commit(
                    HEAD_SHA,
                    author_login="contrib1",
                    committer_login=None,
                    committer_name="GitHub",
                    committer_email="noreply@github.com",
                    message="feat: model\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>",
                )
            ]
        )
        self.assertTrue(_eval(ai_and_webflow).eligible)

    def test_checks_pr_scope_binding_annotations_and_order_independence(self) -> None:
        # 1. Truncated check contexts -> HOLD_CI.
        self.assertEqual(_eval(_make_pr(checks_truncated=True)).action, "HOLD_CI")

        # 2. P1-3: workflow_dispatch event (even when both checks succeed) -> HOLD_CI.
        dispatch_checks = [
            _make_check_run("verify", event="workflow_dispatch"),
            _make_check_run("verify-national", event="workflow_dispatch"),
        ]
        self.assertEqual(
            _eval(
                _make_pr(check_contexts=dispatch_checks),
                workflow_run_meta=_make_run_meta(event="workflow_dispatch"),
            ).action,
            "HOLD_CI",
        )

        # 3. P1-3: missing workflow name or missing workflow.databaseId -> HOLD_CI.
        missing_wf_name = [
            _make_check_run("verify", workflow_name=None),
            _make_check_run("verify-national", workflow_name=None),
        ]
        self.assertEqual(_eval(_make_pr(check_contexts=missing_wf_name)).action, "HOLD_CI")
        missing_wf_id = [
            _make_check_run("verify", workflow_id=None),
            _make_check_run("verify-national", workflow_id=None),
        ]
        self.assertEqual(_eval(_make_pr(check_contexts=missing_wf_id)).action, "HOLD_CI")

        # 4. P1-3: missing or mismatched REST workflow_run_meta (wrong PR, wrong workflow_id, wrong base/head, wrong path).
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=None).action, "HOLD_CI")
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=_make_run_meta(pr_number=999)).action, "HOLD_CI")
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=_make_run_meta(workflow_id=12345)).action, "HOLD_CI")
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=_make_run_meta(path=".github/workflows/other.yml")).action, "HOLD_CI")
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=_make_run_meta(head_sha=OLD_SHA)).action, "HOLD_CI")
        self.assertEqual(_eval(_make_pr(), workflow_run_meta=_make_run_meta(base_sha="short")).action, "HOLD_CI")

        # 5. P1-3: Norm-Semantics independent review warning -> HOLD_MANUAL_REVIEW.
        norm_warn_checks = [
            _make_check_run(
                "verify",
                annotations=[
                    {
                        "annotationLevel": "WARNING",
                        "message": "Norm\u2013Semantics verification failed; independent review required.",
                    }
                ],
            ),
            _make_check_run("verify-national"),
        ]
        dec_warn = _eval(_make_pr(check_contexts=norm_warn_checks))
        self.assertFalse(dec_warn.eligible)
        self.assertEqual(dec_warn.action, "HOLD_MANUAL_REVIEW")

        # Truncated annotations also fail closed to HOLD_MANUAL_REVIEW.
        trunc_ann = [
            _make_check_run("verify", annotations_truncated=True),
            _make_check_run("verify-national"),
        ]
        self.assertEqual(_eval(_make_pr(check_contexts=trunc_ann)).action, "HOLD_MANUAL_REVIEW")

        # Ordinary transition-window advisory warnings MUST NOT be treated as failures.
        advisory_checks = [
            _make_check_run("verify"),
            _make_check_run(
                "verify-national",
                annotations=[
                    {
                        "annotationLevel": "WARNING",
                        "message": "PR #123: #2074 new gates are advisory until 2026-12-28; existing gates remain required.",
                    },
                    {
                        "annotationLevel": "WARNING",
                        "message": "#2348 anti-bypass architecture gates advisory until 2026-12-28; existing diagnostics remain strict.",
                    },
                ],
            ),
        ]
        dec_adv = _eval(_make_pr(check_contexts=advisory_checks))
        self.assertTrue(dec_adv.eligible, dec_adv)
        self.assertEqual(dec_adv.action, "MERGE")

        # 6. Same workflowRun re-run order independence (attempt 1 FAIL + attempt 2 PASS -> MERGE in both orders).
        a1_fail = _make_check_run("verify", conclusion="FAILURE", run_id=600, run_attempt=1)
        a2_pass = _make_check_run("verify", conclusion="SUCCESS", run_id=600, run_attempt=2)
        nat_pass = _make_check_run("verify-national", conclusion="SUCCESS", run_id=600, run_attempt=1)
        meta_600 = dict(_make_run_meta(run_id=600), run_attempt=2)
        for order in ([a1_fail, a2_pass, nat_pass], [a2_pass, a1_fail, nat_pass]):
            dec = _eval(_make_pr(check_contexts=order), workflow_run_meta=meta_600)
            self.assertTrue(dec.eligible, dec)

        # Attempt 1 PASS + attempt 2 FAIL -> HOLD_CI in both orders.
        a1_pass = _make_check_run("verify", conclusion="SUCCESS", run_id=600, run_attempt=1)
        a2_fail = _make_check_run("verify", conclusion="FAILURE", run_id=600, run_attempt=2)
        for order in ([a1_pass, a2_fail, nat_pass], [a2_fail, a1_pass, nat_pass]):
            self.assertEqual(_eval(_make_pr(check_contexts=order), workflow_run_meta=meta_600).action, "HOLD_CI")

        # StatusContext spoofing, split runs, in-progress run, duplicate ties -> HOLD_CI.
        spoofed = [{"__typename": "StatusContext", "context": "verify", "state": "SUCCESS"}, _make_check_run("verify-national")]
        self.assertEqual(_eval(_make_pr(check_contexts=spoofed)).action, "HOLD_CI")
        in_prog = [_make_check_run("verify", status="IN_PROGRESS", conclusion=""), _make_check_run("verify-national")]
        self.assertEqual(_eval(_make_pr(check_contexts=in_prog)).action, "HOLD_CI")

    def test_main_drift_catches_cross_directory_imports_and_same_law_id_on_real_files(self) -> None:
        # P1-2 regression using real repo files:
        # PromotionBenefits.lean (DiplomaticService) directly imports RankAuthority.lean (DiplomaticPersonnel),
        # and both model cn_04_054!
        promo_path = "CnLaw/Semantics/Administrative/DiplomaticService/PromotionBenefits.lean"
        rank_path = "CnLaw/Semantics/Administrative/DiplomaticPersonnel/RankAuthority.lean"
        cand_pr = _make_pr(files=[promo_path])

        # Case A: Without dependency_proof, cross-directory drift on another .lean file MUST fail closed.
        drift_no_proof = {
            "complete": True,
            "commits": [{"oid": "d" * 40, "committedDate": "2026-12-19T08:10:00Z"}],
            "files": [rank_path],
        }
        dec_no_proof = _eval(cand_pr, main_drift=drift_no_proof)
        self.assertFalse(dec_no_proof.eligible)
        self.assertEqual(dec_no_proof.action, "HOLD_MAIN_DRIFT")

        # Case B: With live dependency proof computed from the real repository files, BOTH direct import
        # AND shared law_id (cn_04_054) are detected -> HOLD_MAIN_DRIFT.
        real_proof = amc.build_dependency_proof(
            candidate_paths=[promo_path],
            drift_files=[rank_path],
            repo_root=ROOT,
        )
        self.assertTrue(real_proof["verified"], real_proof)
        self.assertIn("CnLaw.Semantics.Administrative.DiplomaticPersonnel.RankAuthority", real_proof["candidate_imports"])
        self.assertIn("cn_04_054", real_proof["candidate_law_ids"])
        self.assertIn("cn_04_054", real_proof["drift_law_ids"])
        drift_with_real_proof = {**drift_no_proof, "dependency_proof": real_proof}
        dec_real = _eval(cand_pr, main_drift=drift_with_real_proof)
        self.assertFalse(dec_real.eligible)
        self.assertEqual(dec_real.action, "HOLD_MAIN_DRIFT")

        # Case C: Shared law_id across different directories even without direct import -> HOLD_MAIN_DRIFT.
        same_law_proof = amc.build_dependency_proof(
            candidate_paths=["CnLaw/Semantics/Administrative/DirA/Part1.lean"],
            drift_files=["CnLaw/Semantics/Administrative/DirB/Part2.lean"],
            candidate_texts={"CnLaw/Kernel/Basic.lean": "",
                             "CnLaw/Semantics/Administrative/DirA/Part1.lean": 'import CnLaw.Kernel.Basic\ndef id1 := "cn_04_054"\n'},
            drift_texts={"CnLaw/Kernel/Basic.lean": "",
                             "CnLaw/Semantics/Administrative/DirB/Part2.lean": 'import CnLaw.Kernel.Basic\ndef id2 := "cn_04_054"\n'},
        )
        dec_same_law = _eval(
            _make_pr(files=["CnLaw/Semantics/Administrative/DirA/Part1.lean"]),
            main_drift={
                "complete": True,
                "commits": [{"oid": "e" * 40, "committedDate": "2026-12-19T08:10:00Z"}],
                "files": ["CnLaw/Semantics/Administrative/DirB/Part2.lean"],
                "dependency_proof": same_law_proof,
            },
        )
        self.assertEqual(dec_same_law.action, "HOLD_MAIN_DRIFT")

        # Case D: Verified disjoint statute (no shared imports, no shared law_id, no infra drift) -> MERGE.
        disjoint_proof = amc.build_dependency_proof(
            candidate_paths=["CnLaw/Semantics/Economic/Demo/Rule.lean"],
            drift_files=["CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean"],
            candidate_texts={"CnLaw/Kernel/Basic.lean": "",
                             "CnLaw/Semantics/Economic/Demo/Rule.lean": 'import CnLaw.Kernel.Basic\ndef id1 := "cn_05_099"\n'},
            drift_texts={"CnLaw/Kernel/Basic.lean": "",
                             "CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean": 'import CnLaw.Kernel.Basic\ndef id2 := "cn_04_017"\n'},
        )
        drift_disjoint = {
            "complete": True,
            "commits": [{"oid": "f" * 40, "committedDate": "2026-12-19T08:10:00Z"}],
            "files": [
                "CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean",
                "README.md",
                "site/index.html",
            ],
            "dependency_proof": disjoint_proof,
        }
        self.assertTrue(_eval(_make_pr(), main_drift=drift_disjoint).eligible)

        # Case E: High-Impact PR + ANY newer main commit (#2053) -> HOLD_MAIN_DRIFT.
        hi_pr = _make_pr(
            files=["scripts/verification/verify_coverage.py"],
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "COMMENTED",
                    "body": _v2_converged_body(high_impact=True),
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                }
            ],
        )
        self.assertEqual(
            _eval(
                hi_pr,
                allow_high_impact=True,
                main_drift={
                    "complete": True,
                    "commits": [{"oid": "c" * 40, "committedDate": "2026-12-19T08:10:00Z"}],
                    "files": ["tests/semantics/ReviewOutputs.lean"],
                },
            ).action,
            "HOLD_MAIN_DRIFT",
        )

    def test_coverage_dependencies_use_real_snapshot_roots(self) -> None:
        coverage = "data/semantic_coverage/civil-servant-discipline.json"
        sanction = "CnLaw/Semantics/Constitutional/PublicOffice/SanctionChoices.lean"
        for candidate, drift in ((coverage, sanction), (sanction, coverage)):
            with self.subTest(candidate=candidate, drift=drift):
                proof = amc.build_dependency_proof(
                    candidate_paths=[candidate], drift_files=[drift], repo_root=ROOT,
                )
                self.assertTrue(proof["verified"], proof)
                self.assertTrue(set(proof["candidate_imports"]) & set(proof["drift_modules"])
                                or set(proof["drift_imports"]) & set(proof["candidate_modules"]))
                change = {"complete": True, "commits": [{}], "files": [drift], "dependency_proof": proof}
                self.assertEqual(_eval(_make_pr(files=[candidate]), main_drift=change).action, "HOLD_MAIN_DRIFT")

    def test_coverage_follows_every_row_and_holds_missing_or_ambiguous_sources(self) -> None:
        shard = "data/semantic_coverage/sample.json"
        changed = "CnLaw/Semantics/Other/Rule.lean"
        rows = [{"law_id": "cn_04_045", "module": "CnLaw.Semantics.First"},
                {"law_id": "cn_04_045", "module": "CnLaw.Findings.Second"}]
        files = {shard: json.dumps(rows), "CnLaw/Semantics/First.lean": "-- cn_04_045",
                 "CnLaw/Findings/Second.lean": "import CnLaw.Shared.Bridge"}
        change = {"complete": True, "commits": [{}], "files": [changed]}

        def evaluate():
            proof = amc.build_dependency_proof(
                candidate_paths=[shard], drift_files=[changed], candidate_texts=files,
                drift_texts={changed: "-- cn_02_046"},
            )
            return _eval(_make_pr(files=[shard]), main_drift={**change, "dependency_proof": proof}).action

        self.assertEqual(evaluate(), "HOLD_MAIN_DRIFT")  # missing intermediate
        files["CnLaw/Shared/Bridge.lean"] = "-- independent"
        self.assertEqual(evaluate(), "MERGE")
        files[changed] = "-- cn_02_046"
        files["CnLaw/Shared/Bridge.lean"] = "import CnLaw.Semantics.Other.Rule"
        self.assertEqual(evaluate(), "HOLD_MAIN_DRIFT")
        files["CnLaw/Shared/Bridge.lean"] = "-- independent"
        files[changed] = "-- cn_04_045"
        files[shard] = json.dumps([dict(rows[0], module="CnLaw.Semantics.Other.Rule")])
        self.assertEqual(evaluate(), "HOLD_MAIN_DRIFT")  # same root, different law IDs
        for invalid in ("[", "[]", "{}", json.dumps(rows + [{}]),
                        json.dumps([dict(rows[0], module="CnLaw.Semantics.../bad")])):
            with self.subTest(invalid=invalid):
                files[shard] = invalid
                self.assertEqual(evaluate(), "HOLD_MAIN_DRIFT")

    def test_read_only_summary_limits_candidates_and_separates_unknown(self) -> None:
        prs = [_make_pr(number=n) for n in (301, 302)]
        prs.append(_make_pr(number=303, mergeable="UNKNOWN", merge_state="BLOCKED"))
        prs.append(_make_pr(number=304, mergeable="UNKNOWN", merge_state="UNKNOWN"))
        with tempfile.TemporaryDirectory() as tmp:
            md, report = Path(tmp) / "summary.md", Path(tmp) / "report.json"
            with (
                patch.object(amc, "fetch_open_prs", return_value=prs),
                patch.object(amc, "fetch_single_pr", side_effect=prs),
                patch.object(amc, "_hydrate_and_evaluate", side_effect=lambda repo, pr, **kw: _eval(pr)),
                patch.object(amc, "execute_squash_merge") as merge,
            ):
                self.assertEqual(amc.main(["--max-merges", "1", "--summary-md", str(md),
                                           "--json-out", str(report)]), 0)
                merge.assert_not_called()
            payload = json.loads(report.read_text(encoding="utf-8"))
            self.assertEqual([d["number"] for d in payload["eligible"]], [301, 302])
            self.assertEqual([d["number"] for d in payload["held"]], [303, 304])
            self.assertTrue(all(not d["eligible"] and d["needs_mergeability_refresh"] for d in payload["held"]))
            summary = md.read_text(encoding="utf-8")
            self.assertEqual(summary.count("[STANDARD]"), 1)
            self.assertIn("#301", summary)
            self.assertIn("#303", summary)
            self.assertIn("#304", summary)

    def test_exact_source_rejects_wrong_path_and_truncated_body(self) -> None:
        path = "CnLaw/Semantics/A/File.lean"
        payload = {"path": path, "encoding": "base64", "size": 3, "content": "YWJj\n"}
        for data, expected in ((payload, "abc"), (dict(payload, path="other"), None),
                               (dict(payload, size=6), None), (dict(payload, content="YWJ!j"), None)):
            with patch.object(amc.subprocess, "check_output", return_value=json.dumps(data)):
                self.assertEqual(amc.fetch_file_text_at_ref(amc.DEFAULT_REPO, path, HEAD_SHA), expected)

    def test_lean_import_header_uses_tokens_not_lines(self) -> None:
        source = (
            "\ufeff/- outer /- import Fake.Hidden -/ -/module\r\nprelude\n"
            "public/-a-/meta\nimport -- note\n CnLaw.Shared.One "
            "import all /- b -/ CnLaw.Shared.Two\n"
            "public import Init\n"
            '-- import Fake.Comment\ndef s := "import Fake.String"\n'
            'def raw := r#"\nimport Fake.Raw\n"#\n-- import Fake.End'
        )
        self.assertEqual(amc.extract_lean_imports_and_law_ids(source)[0],
                         {"CnLaw.Shared.One", "CnLaw.Shared.Two", "Init"})

    def test_main_drift_lean_imports_in_both_snapshot_directions(self) -> None:
        rule = "CnLaw/Semantics/Economic/Demo/Rule.lean"
        response = "CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean"
        helper = "CnLaw/Semantics/Shared/Bridge.lean"
        roots = {rule: 'def a := "cn_05_099"\n', response: 'def b := "cn_04_017"\n'}
        pr = _make_pr(files=[rule])

        def evaluate(origin, prefix, bridge=""):
            snapshot = {**roots, origin: prefix + roots[origin], helper: bridge}
            proof = amc.build_dependency_proof(
                candidate_paths=[rule], drift_files=[response],
                candidate_texts=snapshot if origin == rule else roots,
                drift_texts=snapshot if origin == response else roots,
            )
            drift = {
                "complete": True, "files": [response], "dependency_proof": proof,
                "commits": [{"oid": "d" * 40, "committedDate": "2026-12-19T08:10:00Z"}],
            }
            return _eval(pr, main_drift=drift)

        for origin, other, reason in ((rule, response, "candidate imports"),
                                      (response, rule, "imports candidate")):
            module = other[:-5].replace("/", ".")
            for prefix in ("import ", "import /- shared -/ ", "/- shared -/ import ",
                           "module\npublic meta import\n", "module\nimport all ",
                           "import/- nested /- note -/ -/-- trailing\r\n  "):
                clause = prefix + module + "\n"
                for indirect in (False, True):
                    with self.subTest(origin=origin, prefix=prefix, indirect=indirect):
                        dec = (evaluate(origin, "import /- via -/ CnLaw.Semantics.Shared.Bridge\n", clause)
                               if indirect else evaluate(origin, clause))
                        self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)
                        self.assertIn(reason, str(dec.reasons))
            # Comments, literals, and unrelated imports must not create dependencies.
            clean = f'import Init\n/- import {module} -/\ndef note := "import {module}"\n'
            self.assertEqual(evaluate(origin, clean).action, "MERGE")
            for unknown in ("import /- open", "import\n", "import CnLaw..Missing\n",
                            "import «CnLaw».Shared.Bridge\n", "import CnLaw\n",
                            "private import CnLaw.Shared.Bridge\n"):
                with self.subTest(origin=origin, unknown=unknown):
                    dec = evaluate(origin, "import CnLaw.Semantics.Shared.Bridge\n", unknown)
                    self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)
                    self.assertIn(helper, str(dec.reasons))
                    self.assertIn("dependency analysis", str(dec.reasons))

    def test_auto_sync_lean_drift_requires_complete_two_way_dependency_evidence(self) -> None:
        rule = "CnLaw/Semantics/Economic/Demo/Rule.lean"
        bridge = "CnLaw/Semantics/Shared/Bridge.lean"
        generated = "CnLaw/Generated/Administrative/Synthetic.lean"
        page = "site/docs/example.html"
        main = "d" * 40
        candidate = 'def a := "cn_05_099"\n'
        separate = 'def b := "cn_04_017"\n'
        history = {"data": {"repository": {"defaultBranchRef": {
            "target": {"oid": main, "history": {"nodes": [{"oid": main}]}},
        }}}}

        def evaluate(files, sources):
            compare = {"status": "ahead", "ahead_by": 1, "files": files}
            with (
                patch.object(amc, "_gh_graphql", return_value=history),
                patch.object(amc.subprocess, "check_output", return_value=json.dumps(compare)),
                patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta()),
                patch.object(amc, "fetch_file_text_at_ref", side_effect=lambda repo, p, ref: sources.get((ref, p))),
            ):
                return amc._hydrate_and_evaluate(
                    amc.DEFAULT_REPO, _make_pr(files=[rule]),
                    open_non_main_bases=set(), repo_owner="lean-cn-law", allow_high_impact=False,
                    repo_root=None, drift_cache={},
                )

        def imports(path):
            return "import " + path[:-5].replace("/", ".") + "\n"

        files = [{"filename": generated}]
        clean = {(HEAD_SHA, rule): candidate, (main, generated): separate}
        self.assertEqual(evaluate(files, clean).action, "MERGE")
        self.assertEqual(evaluate([{"filename": page}], {}).action, "MERGE")
        for path in (generated, "CnLaw/Generated/CorpusDigests.lean", "CnLaw/AxiomAudit.lean"):
            for origin, target, ref, reason in (
                (rule, path, HEAD_SHA, "candidate imports"),
                (path, rule, main, "imports candidate"),
            ):
                for indirect in (False, True):
                    with self.subTest(path=path, origin=origin, indirect=indirect):
                        blobs = {(HEAD_SHA, rule): candidate, (main, path): separate}
                        blobs[ref, origin] = imports(bridge if indirect else target) + blobs[ref, origin]
                        blobs[ref, target] = "def previous := 1\n"
                        if indirect:
                            blobs[ref, bridge] = imports(target)
                        dec = evaluate([{"filename": path}], blobs)
                        self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)
                        self.assertIn(reason, str(dec.reasons))

        for missing in clean:
            dec = evaluate(files, {k: v for k, v in clean.items() if k != missing})
            self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)
            self.assertIn(missing[1], str(dec.reasons))
        self.assertEqual(evaluate(files, {**clean, (main, generated): "def b := 1"}).action, "HOLD_MAIN_DRIFT")
        for changed in (
            {"filename": "CnLaw.lean"}, {"filename": "reports/Generated.lean"},
            {"filename": page, "status": "renamed", "previous_filename": generated},
            {"filename": page, "status": "renamed"},
            {"filename": generated, "status": "renamed", "previous_filename": page},
        ):
            with self.subTest(change=changed):
                self.assertEqual(evaluate([changed], {}).action, "HOLD_MAIN_DRIFT")

        # A partial proof for another drift root must not cover an added generated file.
        partial = amc.build_dependency_proof(
            candidate_paths=[rule], drift_files=[bridge],
            candidate_texts={rule: candidate}, drift_texts={bridge: separate},
        )
        drift = {"complete": True, "commits": [{"oid": main}], "files": [bridge, generated]}
        for proof in (None, partial):
            dec = _eval(_make_pr(files=[rule]), main_drift={**drift, "dependency_proof": proof})
            self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)

    def test_exact_source_required_for_each_side_and_transitive_imports(self) -> None:
        rule = "CnLaw/Semantics/Economic/Demo/Rule.lean"
        response = "CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean"
        helper = "CnLaw/Semantics/Economic/Shared/Helper.lean"
        main = "d" * 40
        newer = "e" * 40
        distinct = 'def a := "cn_05_099"\n'
        unrelated = 'def b := "cn_04_017"\n'
        direct = "import CnLaw.Semantics.Administrative.InfectiousDisease.Response\n"
        sources = {
            (HEAD_SHA, rule): distinct,
            (OLD_SHA, rule): direct + distinct,
            (OLD_SHA, response): unrelated,
            (main, response): unrelated,
            (newer, response): distinct,
        }

        def evaluate(root, head=HEAD_SHA, tip=main, cache=None):
            target = {"oid": tip, "history": {"nodes": [{"oid": tip}]}}
            history = {"data": {"repository": {"defaultBranchRef": {"target": target}}}}
            compare = {"status": "ahead", "ahead_by": 1, "files": [{"filename": response}]}
            with (
                patch.object(amc, "_gh_graphql", return_value=history),
                patch.object(amc.subprocess, "check_output", return_value=json.dumps(compare)),
                patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(head_sha=head)),
                patch.object(amc, "fetch_file_text_at_ref", side_effect=lambda repo, p, ref: sources.get((ref, p))),
            ):
                return amc._hydrate_and_evaluate(
                    amc.DEFAULT_REPO, _make_pr(head_sha=head, files=[rule]),
                    open_non_main_bases=set(), repo_owner="lean-cn-law", allow_high_impact=False,
                    repo_root=root, drift_cache=cache,
                )

        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            for path, text in ((rule, distinct), (response, unrelated), (helper, distinct)):
                (root / path).parent.mkdir(parents=True, exist_ok=True)
                (root / path).write_text(text, encoding="utf-8")

            # Same CI base and same paths, different PR heads in either order.
            for heads in ((HEAD_SHA, OLD_SHA), (OLD_SHA, HEAD_SHA)):
                cache = {}
                for head in heads:
                    dec = evaluate(root, head, cache=cache)
                    self.assertEqual(dec.action, "MERGE" if head == HEAD_SHA else "HOLD_MAIN_DRIFT", dec)
                # Same candidate, different main SHA with a common law ID.
                self.assertEqual(evaluate(root, tip=newer, cache=cache).action, "HOLD_MAIN_DRIFT")

            for key in ((HEAD_SHA, rule), (main, response)):
                text = sources.pop(key)
                dec = evaluate(root)
                self.assertEqual(dec.action, "HOLD_MAIN_DRIFT", dec)
                self.assertIn(key[1], str(dec.reasons))
                sources[key] = text

            via_helper = "import CnLaw.Semantics.Economic.Shared.Helper\n"
            sources[HEAD_SHA, rule] = via_helper + distinct
            self.assertIn(helper, str(evaluate(root).reasons))
            sources[HEAD_SHA, helper] = direct + distinct
            sources[HEAD_SHA, response] = unrelated
            self.assertIn("candidate imports", str(evaluate(root).reasons))
            sources[HEAD_SHA, helper] = distinct
            self.assertTrue(evaluate(root).eligible)

            # Same helper path, different snapshots. Reverse dependencies must
            # use the main version, even if the PR version is unrelated.
            sources[main, response] = via_helper + unrelated
            self.assertIn(helper, str(evaluate(root).reasons))
            sources[main, helper] = "import CnLaw.Semantics.Economic.Demo.Rule\n"
            sources[main, rule] = distinct
            self.assertIn("imports candidate", str(evaluate(root).reasons))
            sources[main, helper] = unrelated
            self.assertTrue(evaluate(root).eligible)

    def test_rename_preserves_previous_filename_and_verifies_complete_file_count(self) -> None:
        # P1-4 regression: renaming `scripts/check_foo.py` (high-impact) -> `scripts/tool.py` (ordinary)
        # MUST keep High-Impact classification!
        renamed_out = _make_pr(
            files=[{"path": "scripts/tool.py", "changeType": "RENAMED"}],
            changed_files=1,
        )
        # GraphQL alone lacks previous_filename -> fail-closed HOLD_FILES_INCOMPLETE.
        dec_gql_only = _eval(renamed_out, allow_high_impact=False)
        self.assertFalse(dec_gql_only.eligible)
        self.assertEqual(dec_gql_only.action, "HOLD_FILES_INCOMPLETE")

        # With REST entries including previous_filename -> high_impact=True -> HOLD_HIGH_IMPACT!
        dec_rest = _eval(
            renamed_out,
            allow_high_impact=False,
            all_file_entries=[
                {"path": "scripts/tool.py", "previous_filename": "scripts/check_foo.py", "status": "renamed"}
            ],
        )
        self.assertFalse(dec_rest.eligible)
        self.assertTrue(dec_rest.high_impact)
        self.assertEqual(dec_rest.action, "HOLD_HIGH_IMPACT")

        # File count mismatch (changedFiles=2 but only 1 entry) -> HOLD_FILES_INCOMPLETE.
        count_mismatch = _make_pr(files=["scripts/tool.py"], changed_files=2)
        self.assertEqual(
            _eval(count_mismatch, all_file_entries=[{"path": "scripts/tool.py", "status": "modified"}]).action,
            "HOLD_FILES_INCOMPLETE",
        )

        # Positive control: ordinary non-renamed `scripts/tool.py` with exact count -> eligible.
        ordinary_tool = _make_pr(files=["scripts/tool.py"], changed_files=1)
        dec_ok = _eval(ordinary_tool, allow_high_impact=False)
        self.assertTrue(dec_ok.eligible, dec_ok)
        self.assertFalse(dec_ok.high_impact)

    def test_same_reviewer_stale_cr_cleared_and_cross_reviewer_holds(self) -> None:
        same_rev = _make_pr(
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Fix proof",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": OLD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ]
        )
        self.assertTrue(_eval(same_rev).eligible)

        cross_rev = _make_pr(
            reviews=[
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Check edge case",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": OLD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ]
        )
        dec = _eval(cross_rev)
        self.assertEqual(dec.action, "HOLD_STALE_CROSS_CR")
        self.assertEqual(dec.stale_cross_reviewers, ("laazy",))

        # Item 5: Same non-participant reviewer re-reviewing the SAME head SHA with a complete
        # VERDICT: CONVERGED (APPROVED or COMMENTED) clears their own earlier CHANGES_REQUESTED.
        for follow_state in ("APPROVED", "COMMENTED"):
            with self.subTest(same_sha_follow_state=follow_state):
                same_sha_cleared = _make_pr(
                    reviews=[
                        {
                            "author": {"login": "zaenzhang", "__typename": "User"},
                            "authorAssociation": "MEMBER",
                            "state": "CHANGES_REQUESTED",
                            "body": "Fix PR body",
                            "submittedAt": "2026-12-19T07:00:00Z",
                            "commit": {"oid": HEAD_SHA},
                        },
                        {
                            "author": {"login": "zaenzhang", "__typename": "User"},
                            "authorAssociation": "MEMBER",
                            "state": follow_state,
                            "body": _v2_converged_body(),
                            "submittedAt": "2026-12-19T08:00:00Z",
                            "commit": {"oid": HEAD_SHA},
                        },
                    ]
                )
                dec_ok = _eval(same_sha_cleared)
                self.assertTrue(dec_ok.eligible, dec_ok)
                self.assertEqual(dec_ok.action, "MERGE")

        # Negative control 1: another reviewer approving on HEAD_SHA cannot clear zaenzhang's CR.
        other_approves = _make_pr(
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Fix PR body",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ]
        )
        self.assertEqual(_eval(other_approves).action, "SKIP")

        # Negative control 2: same reviewer leaving a plain comment or bare APPROVED ("LGTM")
        # without a parsed VERDICT: CONVERGED does NOT clear their CR (even if another approves).
        for plain_state, plain_body in (("COMMENTED", "Thanks"), ("APPROVED", "LGTM")):
            with self.subTest(plain_followup=plain_state):
                plain_followup = _make_pr(
                    reviews=[
                        {
                            "author": {"login": "zaenzhang", "__typename": "User"},
                            "authorAssociation": "MEMBER",
                            "state": "CHANGES_REQUESTED",
                            "body": "Fix PR body",
                            "submittedAt": "2026-12-19T07:00:00Z",
                            "commit": {"oid": HEAD_SHA},
                        },
                        {
                            "author": {"login": "zaenzhang", "__typename": "User"},
                            "authorAssociation": "MEMBER",
                            "state": plain_state,
                            "body": plain_body,
                            "submittedAt": "2026-12-19T08:00:00Z",
                            "commit": {"oid": HEAD_SHA},
                        },
                        {
                            "author": {"login": "laazy", "__typename": "User"},
                            "authorAssociation": "OWNER",
                            "state": "APPROVED",
                            "body": _v2_converged_body(),
                            "submittedAt": "2026-12-19T08:05:00Z",
                            "commit": {"oid": HEAD_SHA},
                        },
                    ]
                )
                self.assertEqual(_eval(plain_followup).action, "SKIP")

        # Negative control 3: reviewer who participated in PR commits cannot self-clear their CR.
        participant_self_clear = _make_pr(
            commits=[_make_commit(oid=HEAD_SHA, author_login="zaenzhang", committer_login="zaenzhang")],
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "CHANGES_REQUESTED",
                    "body": "Needs fix",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(),
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ],
        )
        self.assertEqual(_eval(participant_self_clear).action, "SKIP")

        # Negative control 4: high-impact PR cannot be cleared on HEAD_SHA by an audit omitting High-Impact.
        hi_downgrade = _make_pr(
            files=["scripts/verification/verify_coverage.py"],
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "CHANGES_REQUESTED",
                    "body": "High-impact blocker",
                    "submittedAt": "2026-12-19T07:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(high_impact=False),
                    "submittedAt": "2026-12-19T08:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
                {
                    "author": {"login": "laazy", "__typename": "User"},
                    "authorAssociation": "OWNER",
                    "state": "APPROVED",
                    "body": _v2_converged_body(high_impact=True),
                    "submittedAt": "2026-12-19T08:05:00Z",
                    "commit": {"oid": HEAD_SHA},
                },
            ],
        )
        self.assertEqual(_eval(hi_downgrade, allow_high_impact=True).action, "SKIP")

    def test_main_drift_strict_ref_binding_no_disk_fallback_and_head_scoped_cache(self) -> None:
        # Item 4 regression: candidate and main drift texts must strictly bind to head_sha and
        # main_oid (NEVER falling back to stale local working tree files), and drift_cache MUST
        # isolate distinct head_sha values sharing the same ci_base_sha and candidate paths.
        cand_path = "CnLaw/Semantics/Economic/Demo/Rule.lean"
        drift_path = "CnLaw/Semantics/Administrative/InfectiousDisease/Response.lean"
        base_oid = "4" * 40
        main_oid = "5" * 40
        head_clean = "6" * 40
        head_importing = "7" * 40

        clean_rule = 'import CnLaw.Kernel.Basic\ndef id1 := "cn_05_099"\n'
        importing_rule = (
            "import CnLaw.Kernel.Basic\n"
            "import CnLaw.Semantics.Administrative.InfectiousDisease.Response\n"
            'def id1 := "cn_05_099"\n'
        )
        drift_response = 'import CnLaw.Kernel.Basic\ndef id2 := "cn_04_017"\n'

        main_hist_payload = {
            "data": {
                "repository": {
                    "defaultBranchRef": {
                        "target": {
                            "oid": main_oid,
                            "history": {
                                "nodes": [
                                    {
                                        "oid": main_oid,
                                        "committedDate": "2026-12-19T08:10:00Z",
                                        "parents": {"nodes": [{"oid": base_oid}]},
                                    }
                                ]
                            },
                        }
                    }
                }
            }
        }
        compare_payload = json.dumps(
            {
                "status": "ahead",
                "ahead_by": 1,
                "commits": [{"sha": main_oid, "commit": {"committer": {"date": "2026-12-19T08:10:00Z"}}}],
                "files": [{"filename": drift_path}],
            }
        )

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / cand_path).parent.mkdir(parents=True, exist_ok=True)
            (tmp_root / drift_path).parent.mkdir(parents=True, exist_ok=True)
            # Local working tree has stale clean files (without the PR head's cross-dir import).
            (tmp_root / cand_path).write_text(clean_rule, encoding="utf-8")
            (tmp_root / drift_path).write_text(drift_response, encoding="utf-8")

            # Each immutable snapshot must also supply the imported modules.
            imports = {
                ("CnLaw/Kernel/Basic.lean", ref): "" for ref in (head_clean, head_importing, main_oid)
            }
            imports[(drift_path, head_importing)] = drift_response

            def run_fetch(file_map: dict[tuple[str, str], str | None], head: str) -> dict:
                with (
                    patch.object(amc, "_gh_graphql", return_value=main_hist_payload),
                    patch.object(amc.subprocess, "check_output", return_value=compare_payload),
                    patch.object(
                        amc,
                        "fetch_file_text_at_ref",
                        side_effect=lambda r, p, ref: file_map.get((p, ref), imports.get((p, ref))),
                    ),
                ):
                    return amc.fetch_main_drift(
                        amc.DEFAULT_REPO,
                        "2026-12-19T08:00:00Z",
                        ci_base_sha=base_oid,
                        candidate_paths=[cand_path],
                        head_sha=head,
                        repo_root=tmp_root,
                    )

            # 1. Positive control: both head_sha and main_oid fetched and disjoint -> MERGE.
            drift_ok = run_fetch(
                {(cand_path, head_clean): clean_rule, (drift_path, main_oid): drift_response},
                head_clean,
            )
            self.assertTrue(drift_ok["dependency_proof"]["verified"])
            dec_ok = _eval(_make_pr(head_sha=head_clean, files=[cand_path]), main_drift=drift_ok)
            self.assertTrue(dec_ok.eligible, dec_ok)
            self.assertEqual(dec_ok.action, "MERGE")

            # 2. PR head adds cross-directory import -> HOLD_MAIN_DRIFT.
            drift_imp = run_fetch(
                {(cand_path, head_importing): importing_rule, (drift_path, main_oid): drift_response},
                head_importing,
            )
            self.assertTrue(drift_imp["dependency_proof"]["verified"])
            dec_imp = _eval(_make_pr(head_sha=head_importing, files=[cand_path]), main_drift=drift_imp)
            self.assertFalse(dec_imp.eligible)
            self.assertEqual(dec_imp.action, "HOLD_MAIN_DRIFT")

            # 3. Candidate fetch fails (returns None) -> MUST NOT fall back to local disk Rule.lean!
            drift_miss_cand = run_fetch(
                {(cand_path, head_importing): None, (drift_path, main_oid): drift_response},
                head_importing,
            )
            self.assertFalse(drift_miss_cand["dependency_proof"]["verified"])
            dec_miss_cand = _eval(
                _make_pr(head_sha=head_importing, files=[cand_path]),
                main_drift=drift_miss_cand,
            )
            self.assertFalse(dec_miss_cand.eligible)
            self.assertEqual(dec_miss_cand.action, "HOLD_MAIN_DRIFT")

            # 4. Reverse direction: drift fetch at main_oid fails (returns None) -> MUST NOT read local disk!
            drift_miss_main = run_fetch(
                {(cand_path, head_clean): clean_rule, (drift_path, main_oid): None},
                head_clean,
            )
            self.assertFalse(drift_miss_main["dependency_proof"]["verified"])
            dec_miss_main = _eval(
                _make_pr(head_sha=head_clean, files=[cand_path]),
                main_drift=drift_miss_main,
            )
            self.assertFalse(dec_miss_main.eligible)
            self.assertEqual(dec_miss_main.action, "HOLD_MAIN_DRIFT")

            # 5. Cache key version isolation: two PRs share identical ci_base_sha & candidate_paths
            #    but different head_sha; test BOTH evaluation orders with one shared drift_cache.
            pr_clean = _make_pr(
                number=501,
                head_sha=head_clean,
                files=[cand_path],
                check_contexts=[_make_check_run("verify", run_id=50501), _make_check_run("verify-national", run_id=50501)],
            )
            pr_importing = _make_pr(
                number=502,
                head_sha=head_importing,
                files=[cand_path],
                check_contexts=[_make_check_run("verify", run_id=50502), _make_check_run("verify-national", run_id=50502)],
            )
            run_metas = {
                50501: _make_run_meta(pr_number=501, run_id=50501, head_sha=head_clean, base_sha=base_oid),
                50502: _make_run_meta(pr_number=502, run_id=50502, head_sha=head_importing, base_sha=base_oid),
            }
            ref_texts = {
                **imports,
                (cand_path, head_clean): clean_rule,
                (cand_path, head_importing): importing_rule,
                (drift_path, main_oid): drift_response,
            }
            for order in ((pr_clean, pr_importing), (pr_importing, pr_clean)):
                with self.subTest(cache_order=[p["number"] for p in order]):
                    shared_cache: amc.SourceCache = {}
                    decisions_by_num: dict[int, amc.MergeDecision] = {}
                    with (
                        patch.object(amc, "_gh_graphql", return_value=main_hist_payload),
                        patch.object(amc.subprocess, "check_output", return_value=compare_payload),
                        patch.object(amc, "fetch_workflow_run_meta", side_effect=lambda r, rid: run_metas[rid]),
                        patch.object(
                            amc,
                            "fetch_file_text_at_ref",
                            side_effect=lambda r, p, ref: ref_texts.get((p, ref)),
                        ),
                    ):
                        for pr_item in order:
                            decisions_by_num[pr_item["number"]] = amc._hydrate_and_evaluate(
                                amc.DEFAULT_REPO,
                                pr_item,
                                open_non_main_bases=frozenset(),
                                repo_owner="lean-cn-law",
                                allow_high_impact=False,
                                drift_cache=shared_cache,
                                repo_root=tmp_root,
                            )
                    self.assertTrue(shared_cache)
                    self.assertTrue(decisions_by_num[501].eligible)
                    self.assertEqual(decisions_by_num[501].action, "MERGE")
                    self.assertFalse(decisions_by_num[502].eligible)
                    self.assertEqual(decisions_by_num[502].action, "HOLD_MAIN_DRIFT")

    def test_blocks_draft_non_main_blocking_labels_and_unresolved_threads(self) -> None:
        self.assertFalse(_eval(_make_pr(is_draft=True)).eligible)
        self.assertFalse(_eval(_make_pr(base_ref="feat/parent")).eligible)
        for lbl in ("needs-legal-review", "needs-owner-decision", "do-not-merge"):
            self.assertFalse(_eval(_make_pr(labels=[lbl])).eligible, lbl)
        self.assertFalse(_eval(_make_pr(unresolved_threads=1)).eligible)
        self.assertFalse(_eval(_make_pr(threads_truncated=True)).eligible)
        self.assertFalse(_eval(_make_pr(reviews_truncated=True)).eligible)
        self.assertEqual(_eval(_make_pr(files_truncated=True)).action, "HOLD_FILES_INCOMPLETE")

    def test_high_impact_gate_and_dynamic_delegation_for_3040_and_3246(self) -> None:
        bare_hi = _make_pr(number=201, files=["CnLaw/Kernel/Organization.lean"])
        dec_bare = _eval(bare_hi)
        self.assertFalse(dec_bare.eligible)
        self.assertTrue(dec_bare.high_impact)
        self.assertEqual(dec_bare.action, "HOLD_HIGH_IMPACT")

        # Main already contains #3246 (`scripts/audit_high_impact_merges.py` is high-impact).
        audit_script_pr = _make_pr(number=203, files=["scripts/audit_high_impact_merges.py"])
        dec_3246 = _eval(audit_script_pr, allow_high_impact=False)
        self.assertTrue(dec_3246.high_impact)
        self.assertEqual(dec_3246.action, "HOLD_HIGH_IMPACT")

        # Main already contains #3040 (Chinese V2 audit heading).
        bilingual_pr = _make_pr(
            number=204,
            reviews=[
                {
                    "author": {"login": "zaenzhang", "__typename": "User"},
                    "authorAssociation": "MEMBER",
                    "state": "COMMENTED",
                    "body": (
                        f"### 独立 PR 审查（`{HEAD_SHA}`）\n\n"
                        "**审查范围**：Lean 内核\n"
                        "- **意图对齐**：通过 — 已核。\n"
                        "- **全系统对齐**：通过 — 已核。\n"
                        "- **安全底线**：通过 — 已核。\n"
                        "- **Lean 内核**：通过 — 已核。\n\n"
                        "**VERDICT: CONVERGED**\n"
                    ),
                    "submittedAt": "2026-12-19T09:00:00Z",
                    "commit": {"oid": HEAD_SHA},
                }
            ],
        )
        self.assertTrue(_eval(bilingual_pr).eligible)

    def test_apply_mode_flushes_merged_count_on_mid_batch_exception_and_live_rechecks(self) -> None:
        # P2-5 regression: 2 eligible candidates; #1 merges cleanly, #2 raises during live re-check.
        # Exception MUST propagate (keep failed exit status), while `--github-output` MUST record `merged_count=1`!
        pr1 = _make_pr(
            number=401,
            updated_at="2026-12-19T08:00:00Z",
            check_contexts=[_make_check_run("verify", run_id=50401), _make_check_run("verify-national", run_id=50401)],
        )
        pr2 = _make_pr(
            number=402,
            updated_at="2026-12-19T08:01:00Z",
            check_contexts=[_make_check_run("verify", run_id=50402), _make_check_run("verify-national", run_id=50402)],
        )
        merged_calls: list[int] = []
        run_meta_by_id = {
            50401: _make_run_meta(pr_number=401, run_id=50401),
            50402: _make_run_meta(pr_number=402, run_id=50402),
        }

        def fetch_single_side_effect(repo: str, number: int) -> dict:
            fetch_single_side_effect.calls.append(number)
            # Initial scan: 401, 402; live pre-merge: 401 succeeds, 402 raises!
            if len(fetch_single_side_effect.calls) == 4 and number == 402:
                raise RuntimeError("simulated GitHub API outage mid-batch")
            return pr1 if number == 401 else pr2

        fetch_single_side_effect.calls = []  # type: ignore[attr-defined]

        with tempfile.TemporaryDirectory() as tmp:
            gh_out = Path(tmp) / "github_output.txt"
            with (
                patch.object(amc, "fetch_open_prs", return_value=[pr1, pr2]),
                patch.object(amc, "fetch_single_pr", side_effect=fetch_single_side_effect),
                patch.object(amc, "fetch_workflow_run_meta", side_effect=lambda r, rid: run_meta_by_id[rid]),
                patch.object(amc, "fetch_stacked_child_prs", return_value=[]),
                patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
                patch.object(amc, "execute_squash_merge", side_effect=lambda r, n, s: (merged_calls.append(n) or True, "ok")),
            ):
                with self.assertRaises(RuntimeError):
                    amc.main(["--apply", "--no-high-impact", "--max-merges", "5", "--github-output", str(gh_out)])
            self.assertEqual(merged_calls, [401])
            self.assertTrue(gh_out.is_file(), "GITHUB_OUTPUT must be written even when batch aborts mid-way")
            self.assertEqual(gh_out.read_text(encoding="utf-8").splitlines(), ["merged_count=1"])

        # Hydrate regression: GraphQL RENAMED node triggers REST fetch_all_pr_file_entries to recover previous_filename.
        renamed_pr = _make_pr(
            number=403,
            files=[{"path": "scripts/tool.py", "changeType": "RENAMED"}],
            changed_files=1,
        )
        with (
            patch.object(
                amc,
                "fetch_all_pr_file_entries",
                return_value=[{"path": "scripts/tool.py", "previous_filename": "scripts/check_foo.py", "status": "renamed"}],
            ) as mock_rest_files,
            patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(pr_number=403)),
            patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
        ):
            dec_hydrated = amc._hydrate_and_evaluate(
                amc.DEFAULT_REPO,
                renamed_pr,
                open_non_main_bases=frozenset(),
                repo_owner="lean-cn-law",
                allow_high_impact=False,
            )
        mock_rest_files.assert_called_once_with(amc.DEFAULT_REPO, 403)
        self.assertTrue(dec_hydrated.high_impact)
        self.assertEqual(dec_hydrated.action, "HOLD_HIGH_IMPACT")

        # Live stacked child PR opened before merge -> aborts merge.
        pr_parent = _make_pr(number=301, head_owner="lean-cn-law", head_ref="feat/parent-live")
        stack_calls: list[int] = []
        with (
            patch.object(amc, "fetch_open_prs", return_value=[pr_parent]),
            patch.object(amc, "fetch_single_pr", return_value=pr_parent),
            patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(pr_number=301)),
            patch.object(amc, "fetch_stacked_child_prs", return_value=[999]),
            patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
            patch.object(amc, "execute_squash_merge", side_effect=lambda r, n, s: (stack_calls.append(n) or True, "ok")),
        ):
            rc = amc.main(["--apply", "--no-high-impact", "--max-merges", "5"])
        self.assertEqual(rc, 0)
        self.assertEqual(stack_calls, [])

        # Happy transient retry -> succeeds and writes merged_count=1 once.
        pr_ok = _make_pr(number=303, mergeable="MERGEABLE", merge_state="CLEAN")
        pr_unk = _make_pr(number=303, mergeable="UNKNOWN", merge_state="UNKNOWN")
        attempts: list[int] = []

        def flake_once(repo: str, number: int, sha: str) -> tuple[bool, str]:
            attempts.append(number)
            if len(attempts) == 1:
                return False, "GraphQL: Base branch was modified. Review and try the merge again."
            return True, "merged"

        with tempfile.TemporaryDirectory() as tmp:
            gh_out = Path(tmp) / "github_output.txt"
            with (
                patch.object(amc, "fetch_open_prs", return_value=[pr_unk]),
                patch.object(amc, "fetch_single_pr", side_effect=[pr_unk, pr_unk, pr_ok, pr_ok]),
                patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(pr_number=303)),
                patch.object(amc, "fetch_stacked_child_prs", return_value=[]),
                patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
                patch.object(amc, "execute_squash_merge", side_effect=flake_once),
                patch.object(amc.time, "sleep", return_value=None),
            ):
                md, report = Path(tmp) / "summary.md", Path(tmp) / "report.json"
                rc = amc.main(["--apply", "--no-high-impact", "--max-merges", "5", "--github-output", str(gh_out),
                               "--summary-md", str(md), "--json-out", str(report)])
            self.assertEqual(rc, 0)
            self.assertEqual(attempts, [303, 303])
            payload = json.loads(report.read_text(encoding="utf-8"))
            self.assertEqual([d["number"] for d in payload["merged"]], [303])
            self.assertEqual(payload["held"], [])
            self.assertNotIn("Held for Mergeability Recalculation", md.read_text(encoding="utf-8"))
            self.assertEqual(gh_out.read_text(encoding="utf-8").splitlines(), ["merged_count=1"])

        # Item 6: Actual --apply write failure returning (False, "merge failed") MUST exit non-zero
        # while still flushing summary and merged_count=0; dry-run stays 0.
        pr_fail = _make_pr(number=304, mergeable="MERGEABLE", merge_state="CLEAN")
        with tempfile.TemporaryDirectory() as tmp:
            gh_out = Path(tmp) / "github_output.txt"
            summary_out = Path(tmp) / "summary.md"
            with (
                patch.object(amc, "fetch_open_prs", return_value=[pr_fail]),
                patch.object(amc, "fetch_single_pr", return_value=pr_fail),
                patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(pr_number=304)),
                patch.object(amc, "fetch_stacked_child_prs", return_value=[]),
                patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
                patch.object(amc, "execute_squash_merge", return_value=(False, "merge failed")),
            ):
                rc_fail = amc.main(
                    [
                        "--apply",
                        "--no-high-impact",
                        "--max-merges",
                        "5",
                        "--github-output",
                        str(gh_out),
                        "--summary-md",
                        str(summary_out),
                    ]
                )
            self.assertEqual(rc_fail, 1)
            self.assertEqual(gh_out.read_text(encoding="utf-8").splitlines(), ["merged_count=0"])
            self.assertIn("#304", summary_out.read_text(encoding="utf-8"))
            self.assertIn("merge failed", summary_out.read_text(encoding="utf-8"))

            # Pure read-only dry-run still exits 0 and never calls execute_squash_merge.
            with (
                patch.object(amc, "fetch_open_prs", return_value=[pr_fail]),
                patch.object(amc, "fetch_single_pr", return_value=pr_fail),
                patch.object(amc, "fetch_workflow_run_meta", return_value=_make_run_meta(pr_number=304)),
                patch.object(amc, "fetch_main_drift", return_value=ZERO_DRIFT),
                patch.object(amc, "execute_squash_merge", side_effect=AssertionError("dry-run must not merge")),
            ):
                rc_dry = amc.main(["--no-high-impact", "--max-merges", "5"])
            self.assertEqual(rc_dry, 0)

    def test_workflow_is_strictly_read_only_candidate_reporter(self) -> None:
        wf = (ROOT / ".github/workflows/converged-pr-automerge.yml").read_text(encoding="utf-8")
        self.assertNotIn("pull_request_target", wf)
        self.assertNotIn("pull_request:", wf)
        self.assertIn("schedule:", wf)
        self.assertIn("workflow_dispatch:", wf)
        self.assertIn("ref: main", wf)
        self.assertIn("persist-credentials: false", wf)
        self.assertIn("scripts/auto_merge_converged.py", wf)
        self.assertIn("--no-high-impact", wf)
        # Strictly read-only workflow: no write scopes, no --apply, no gh workflow run, no --delete-branch.
        self.assertNotIn(": write", wf)
        self.assertNotIn("--apply", wf)
        self.assertNotIn("gh workflow run", wf)
        self.assertNotIn("--delete-branch", wf)


if __name__ == "__main__":
    unittest.main()
