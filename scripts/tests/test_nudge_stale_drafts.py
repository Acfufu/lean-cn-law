#!/usr/bin/env python3
"""Offline unit tests for scripts/nudge_stale_drafts.py and its workflow/template contracts."""

from __future__ import annotations

from datetime import datetime, timedelta, timezone
import io
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts" / "tests"))

import nudge_stale_drafts as nudge  # noqa: E402
import repo_rsi_digest as rsi  # noqa: E402
import test_human_readability as readability  # noqa: E402

NOW = datetime(2026, 12, 17, 14, 0, 0, tzinfo=timezone.utc)


def _iso(dt: datetime) -> str:
    return dt.astimezone(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def _make_pr(
    number: int = 1001,
    *,
    state: str = "OPEN",
    is_draft: bool = True,
    title: str = "feat(civil): formal model update",
    body: str = "Detailed summary.",
    author: str | None = "contributor1",
    author_type: str = "User",
    labels: list[str] | None = None,
    labels_has_next: bool = False,
    head_oid: str = "a1b2c3d4e5f60718293a4b5c6d7e8f9012345678",
    commit_oid: str | None = None,
    hours_ago: float = 6.0,
    created_hours_ago: float | None = None,
    pushed_hours_ago: float | None = None,
    ci_state: str | None = "SUCCESS",
    mergeable: str = "MERGEABLE",
    comments: list[dict[str, object]] | None = None,
    comments_has_prev: bool = False,
    reviews: list[dict[str, object]] | None = None,
    reviews_has_prev: bool = False,
) -> dict[str, object]:
    committed_at = NOW - timedelta(hours=hours_ago)
    created_at = NOW - timedelta(hours=created_hours_ago if created_hours_ago is not None else hours_ago + 1.0)
    pushed_at = _iso(NOW - timedelta(hours=pushed_hours_ago)) if pushed_hours_ago is not None else None
    rollup = {"state": ci_state} if ci_state is not None else None
    return {
        "number": number,
        "state": state,
        "title": title,
        "body": body,
        "url": f"https://github.com/{nudge.DEFAULT_REPO}/pull/{number}",
        "isDraft": is_draft,
        "createdAt": _iso(created_at),
        "updatedAt": _iso(committed_at),
        "headRefOid": head_oid,
        "mergeable": mergeable,
        "author": ({"login": author, "__typename": author_type} if author is not None else None),
        "labels": {
            "pageInfo": {"hasNextPage": labels_has_next},
            "nodes": [{"name": lbl} for lbl in (labels or [])],
        },
        "commits": {
            "nodes": [
                {
                    "commit": {
                        "oid": commit_oid if commit_oid is not None else head_oid,
                        "committedDate": _iso(committed_at),
                        "pushedDate": pushed_at,
                        "statusCheckRollup": rollup,
                    }
                }
            ]
        },
        "reviews": {
            "pageInfo": {"hasPreviousPage": reviews_has_prev},
            "nodes": list(reviews or []),
        },
        "comments": {
            "pageInfo": {"hasPreviousPage": comments_has_prev},
            "nodes": list(comments or []),
        },
    }


def _nudge_comment(sha8: str, hours_ago: float) -> dict[str, object]:
    return {
        "body": f"<!-- lean-cn-law-draft-nudge:v1 sha={sha8} -->\nReminder body",
        "createdAt": _iso(NOW - timedelta(hours=hours_ago)),
        "author": {"login": "github-actions", "__typename": "Bot"},
    }


class OptOutGuardTests(unittest.TestCase):
    def test_opt_out_keywords_in_title_body_and_labels(self) -> None:
        cases = [
            ("DO NOT MERGE: experimental refactor", "", []),
            ("feat: [wip] draft parser", "", []),
            ("test: negative control for CI", "", []),
            ("docs: keep-draft until discussion ends", "", []),
            ("normal title", "Please DO NOT MERGE yet.", []),
            ("normal title", "Currently WIP, still editing.", []),
            ("normal title", "This PR is a Negative-Control run.", []),
            ("normal title", "Marking keep draft for now.", []),
            ("normal title", "", ["do-not-merge"]),
            ("normal title", "", ["WIP"]),
            ("normal title", "", ["negative control"]),
            ("normal title", "", ["keep-draft"]),
            ("WIP草稿：等待法学复核", "", []),
            ("test: 负控验证门禁行为", "", []),
            ("normal title", "正在修改中，请勿接管。", []),
            ("normal title", "本 PR 保留草稿用于对照测试。", []),
            ("保留草稿，等待复核", "", []),
            ("normal title", "请勿接管，作者自行处理", []),
            ("normal title", "", ["do-not-take-over"]),
            ("normal title", "", ["负控"]),
            ("normal title", "Do not mark ready", []),
        ]
        for title, body, labels in cases:
            with self.subTest(title=title, body=body, labels=labels):
                pr = _make_pr(title=title, body=body, labels=labels, hours_ago=48.0, ci_state="SUCCESS")
                decision = nudge.evaluate_draft_pr(pr, now=NOW)
                self.assertEqual(decision.action, "skip")
                self.assertEqual(decision.reason, "opt_out")

    def test_dependency_holds_match_in_reminders_and_relay(self) -> None:
        for text, held in (
            ("等待前置 PR #123 合入", True),
            ("前置依赖 #234", True),
            ("Depends on #123", True),
            ("Blocked by PR #456", True),
            ("参考 PR #123", False),
            ("无需等待前置 PR #123 合入", False),
            ("等待前置 PR #123 合入（已解除）", False),
            ("前置依赖 #123 已解除", False),
            ("Depends on #123 (merged)", False),
            ("No longer depends on #123", False),
        ):
            for fields in ({"body": text}, {"title": text}, {"labels": [text]},
                           {"comments": [{"body": text, "author": {"login": "alice"}}]}):
                with self.subTest(fields=fields):
                    decision = nudge.evaluate_draft_pr(_make_pr(hours_ago=48, **fields), now=NOW)
                    self.assertEqual(decision.action, "skip" if held else "nudge")
                    self.assertEqual(rsi._is_reserved_draft({"number": 1234, **fields}, set()), held)

    def test_reminder_describes_elapsed_time_without_inferring_author_silence(self) -> None:
        pr = _make_pr(hours_ago=24, ci_state="PENDING")
        pr["updatedAt"] = _iso(NOW)
        decision = nudge.evaluate_draft_pr(pr, now=NOW)
        self.assertEqual(decision.action, "nudge")
        body = decision.comment_body or ""
        self.assertIn("24 小时", body)
        self.assertIn("进行中", body)
        self.assertNotIn("静默", body)
        self.assertIn("不授权接管", body)
        self.assertIn("连续超过 **6 小时**", body)
        self.assertNotIn("连续满 **6 小时**", body)

    def test_non_bot_comment_opt_out_and_bot_nudge_non_self_exemption(self) -> None:
        # Human comment declaring hold suppresses nudging.
        for comment_body in ("请勿接管，周末我自己改完", "本草稿保留草稿做对照", "WIP, waiting for upstream"):
            with self.subTest(comment_body=comment_body):
                pr = _make_pr(
                    hours_ago=48.0,
                    ci_state="SUCCESS",
                    comments=[
                        {
                            "body": comment_body,
                            "createdAt": _iso(NOW - timedelta(hours=20)),
                            "author": {"login": "alice", "__typename": "User"},
                        }
                    ],
                )
                decision = nudge.evaluate_draft_pr(pr, now=NOW)
                self.assertEqual(decision.action, "skip")
                self.assertEqual(decision.reason, "opt_out")
                self.assertIn("comment:", decision.detail)

        # Actual bot reminder comment quotes opt-out keywords and MUST NOT self-exempt the PR.
        reminder_body = nudge.build_nudge_comment(
            repo=nudge.DEFAULT_REPO,
            number=101,
            author="alice",
            head_sha8="deadbeef",
            trigger="stale",
            age_hours=6.0,
            ci_state="PENDING",
            mergeable="MERGEABLE",
        )
        self.assertIn("保留草稿", reminder_body)
        self.assertIn("请勿接管", reminder_body)
        for actor in (
            {"login": "github-actions", "__typename": "Bot"},
            {"login": "maint-pat", "__typename": "User"},
        ):
            with self.subTest(actor=actor["login"]):
                pr = _make_pr(
                    head_oid="cafebabe" + "1" * 32,
                    hours_ago=6.0,
                    created_hours_ago=100.0,
                    ci_state="SUCCESS",
                    comments=[
                        {
                            "body": reminder_body,
                            "createdAt": _iso(NOW - timedelta(hours=80)),
                            "author": actor,
                        }
                    ],
                )
                decision = nudge.evaluate_draft_pr(pr, now=NOW)
                self.assertEqual(decision.action, "nudge")
                self.assertEqual(decision.reason, "ci_green_forgotten")

    def test_draft_review_reservations_match_rsi_without_borrowing_author_activity(self) -> None:
        author = {"login": "contributor1", "__typename": "User"}
        reviewer = {"login": "peer", "__typename": "User"}
        for actor, state, body, held in (
            (author, "COMMENTED", "请勿接管", True),
            (reviewer, "COMMENTED", "保留草稿", True),
            (reviewer, "CHANGES_REQUESTED", "keep-draft", True),
            (reviewer, "PENDING", "请勿接管", False),
            (reviewer, "COMMENTED", "<!-- WIP -->", False),
            (reviewer, "COMMENTED", "明晚我来改", False),
            ({"login": "app", "__typename": "Bot"}, "COMMENTED", "负控", False),
            ({"login": "copilot-pull-request-reviewer"}, "COMMENTED", "WIP", False),
            (reviewer, "COMMENTED", "<!-- lean-cn-law-draft-nudge:v1 sha=a1b2c3d4 --> WIP", False),
        ):
            with self.subTest(actor=actor, state=state, body=body):
                pr = _make_pr(hours_ago=10)
                review = {"author": actor, "state": state, "body": body, "submittedAt": _iso(NOW)}
                pr["reviews"] = {"pageInfo": {"hasPreviousPage": False}, "nodes": [review]}
                decision = nudge.evaluate_draft_pr(pr, now=NOW)
                self.assertEqual(decision.reason, "opt_out" if held else "ci_green_forgotten")
                reserved, reply, scheduled = rsi._extract_comment_signals([], author["login"], reviews=[review])
                self.assertEqual(reserved, held)
                if actor != author:
                    self.assertIsNone(reply)
                    self.assertFalse(scheduled)

    def test_incomplete_review_or_comment_history_cannot_trigger_a_reminder(self) -> None:
        for field in ("comments", "reviews"):
            for history in (None, {"nodes": []}, {"pageInfo": {"hasPreviousPage": True}, "nodes": []},
                            {"pageInfo": {"hasPreviousPage": False}, "nodes": [None]}):
                with self.subTest(field=field, history=history):
                    pr = _make_pr(hours_ago=10)
                    pr[field] = history
                    decision = nudge.evaluate_draft_pr(pr, now=NOW)
                    self.assertEqual((decision.action, decision.reason), ("skip", "incomplete_history"))

    def test_word_boundaries_and_html_comments_do_not_false_opt_out(self) -> None:
        # Words containing 'wip' as substring and HTML template comments must not opt out.
        pr = _make_pr(
            title="fix: swipe gesture and wiping stale cache",
            body="<!-- internal comment mentioning WIP and DO NOT MERGE -->\nActual ready summary.",
            hours_ago=6.0,
            ci_state="SUCCESS",
        )
        decision = nudge.evaluate_draft_pr(pr, now=NOW)
        self.assertEqual(decision.action, "nudge")
        self.assertEqual(decision.trigger, "ci_green")

    def test_repo_pr_template_does_not_trigger_opt_out_and_passes_gfm_bold(self) -> None:
        template_path = ROOT / ".github" / "PULL_REQUEST_TEMPLATE.md"
        text = template_path.read_text(encoding="utf-8")
        self.assertIsNone(
            nudge.detect_opt_out("feat: normal title", text, []),
            "PULL_REQUEST_TEMPLATE.md must not contain visible opt-out keywords",
        )
        self.assertEqual(
            readability.find_commonmark_bold_flanking_errors(text),
            [],
            "PULL_REQUEST_TEMPLATE.md has CommonMark bold-flanking defects",
        )


class TriggerAndDedupTests(unittest.TestCase):
    def test_trigger_a_ci_green_threshold_boundaries(self) -> None:
        # Active < 4h skipped
        under = _make_pr(hours_ago=3.9, ci_state="SUCCESS")
        d_under = nudge.evaluate_draft_pr(under, now=NOW)
        self.assertEqual((d_under.action, d_under.reason), ("skip", "active_draft"))

        # Exact 4.0h triggers ci_green
        at_edge = _make_pr(hours_ago=4.0, ci_state="SUCCESS")
        d_edge = nudge.evaluate_draft_pr(at_edge, now=NOW)
        self.assertEqual((d_edge.action, d_edge.reason, d_edge.trigger), ("nudge", "ci_green_forgotten", "ci_green"))

        # Freshly opened PR (created 0.5h ago) with older local commit (6h ago) must NOT nudge
        just_opened = _make_pr(hours_ago=6.0, created_hours_ago=0.5, ci_state="SUCCESS")
        d_new = nudge.evaluate_draft_pr(just_opened, now=NOW)
        self.assertEqual((d_new.action, d_new.reason), ("skip", "active_draft"))

    def test_both_triggers_require_current_head_and_clock_evidence(self) -> None:
        for hours, ci in ((5.0, "SUCCESS"), (6.0, "FAILURE")):
            for case in ("old_commit", "no_head", "no_oid", "short_oid", "empty_list",
                         "no_time", "bad_push_time", "no_created"):
                with self.subTest(hours=hours, case=case):
                    pr = _make_pr(hours_ago=hours, ci_state=ci)
                    commit = pr["commits"]["nodes"][0]["commit"]
                    if case == "old_commit":
                        commit["oid"] = "b" * 40
                    elif case == "no_head":
                        del pr["headRefOid"]
                    elif case == "no_oid":
                        del commit["oid"]
                    elif case == "short_oid":
                        pr["headRefOid"] = commit["oid"] = "1234abcd"
                    elif case == "empty_list":
                        pr["commits"]["nodes"] = []
                    elif case == "no_time":
                        del commit["committedDate"]
                    elif case == "bad_push_time":
                        commit["pushedDate"] = "not-a-time"
                    elif case == "no_created":
                        del pr["createdAt"]
                    d = nudge.evaluate_draft_pr(pr, now=NOW)
                    self.assertEqual((d.action, d.reason), ("skip", "missing_commit_metadata"))
                    self.assertIsNone(d.age_hours)
                    self.assertIsNone(d.comment_body)

    def test_latest_push_takes_precedence_over_old_commit(self) -> None:
        pr = _make_pr(hours_ago=24, pushed_hours_ago=1.0)
        decision = nudge.evaluate_draft_pr(pr, now=NOW)
        self.assertEqual((decision.reason, decision.age_hours), ("active_draft", 1.0))
        pr["commits"]["nodes"][0]["commit"]["pushedDate"] = None
        self.assertEqual(nudge.evaluate_draft_pr(pr, now=NOW).trigger, "ci_green")

    def test_trigger_b_stale_silent_threshold_boundaries(self) -> None:
        for ci_state in ("FAILURE", "ERROR", "PENDING", None):
            with self.subTest(ci_state=ci_state):
                under = _make_pr(hours_ago=5.9, ci_state=ci_state)
                d_under = nudge.evaluate_draft_pr(under, now=NOW)
                self.assertEqual((d_under.action, d_under.reason), ("skip", "active_draft"))

                at_edge = _make_pr(hours_ago=6.0, ci_state=ci_state)
                d_edge = nudge.evaluate_draft_pr(at_edge, now=NOW)
                self.assertEqual((d_edge.action, d_edge.reason, d_edge.trigger), ("nudge", "stale_silent", "stale"))

    def test_non_draft_and_bot_prs_are_skipped(self) -> None:
        ready = _make_pr(is_draft=False, hours_ago=100.0, ci_state="SUCCESS")
        self.assertEqual(nudge.evaluate_draft_pr(ready, now=NOW).reason, "not_draft")

        bot1 = _make_pr(author="dependabot", author_type="Bot", hours_ago=100.0, ci_state="SUCCESS")
        self.assertEqual(nudge.evaluate_draft_pr(bot1, now=NOW).reason, "bot_author")

        bot2 = _make_pr(author="renovate[bot]", author_type="User", hours_ago=100.0, ci_state="SUCCESS")
        self.assertEqual(nudge.evaluate_draft_pr(bot2, now=NOW).reason, "bot_author")

    def test_idempotent_dedup_same_sha_never_renudges(self) -> None:
        head = "deadbeef" + "0" * 32
        pr = _make_pr(
            head_oid=head,
            hours_ago=200.0,
            ci_state="SUCCESS",
            comments=[_nudge_comment("deadbeef", hours_ago=180.0)],
        )
        decision = nudge.evaluate_draft_pr(pr, now=NOW)
        self.assertEqual((decision.action, decision.reason), ("skip", "already_nudged_same_sha"))

        # Marker without sha= also fails closed (never spams)
        untagged = _make_pr(
            head_oid=head,
            hours_ago=200.0,
            ci_state="SUCCESS",
            comments=[{"body": "<!-- lean-cn-law-draft-nudge:v1 -->\nold", "createdAt": _iso(NOW - timedelta(hours=180))}],
        )
        self.assertEqual(nudge.evaluate_draft_pr(untagged, now=NOW).reason, "already_nudged_same_sha")

    def test_renudge_cooldown_on_new_sha(self) -> None:
        new_head = "cafebabe" + "1" * 32
        # New SHA pushed 6h ago, but previous nudge was only 71.5h ago -> cooldown skip
        in_cooldown = _make_pr(
            head_oid=new_head,
            hours_ago=6.0,
            created_hours_ago=100.0,
            ci_state="SUCCESS",
            comments=[_nudge_comment("deadbeef", hours_ago=71.5)],
        )
        d_cool = nudge.evaluate_draft_pr(in_cooldown, now=NOW)
        self.assertEqual((d_cool.action, d_cool.reason), ("skip", "renudge_cooldown"))

        # Multiple historical nudges: newest is 10h ago -> still in cooldown
        multi = _make_pr(
            head_oid=new_head,
            hours_ago=6.0,
            created_hours_ago=200.0,
            ci_state="SUCCESS",
            comments=[
                _nudge_comment("11111111", hours_ago=150.0),
                _nudge_comment("22222222", hours_ago=10.0),
            ],
        )
        self.assertEqual(nudge.evaluate_draft_pr(multi, now=NOW).reason, "renudge_cooldown")

        # Previous nudge >= 72h ago AND new commit idle >= 4h CI-green -> re-nudges!
        eligible = _make_pr(
            head_oid=new_head,
            hours_ago=6.0,
            created_hours_ago=100.0,
            ci_state="SUCCESS",
            comments=[_nudge_comment("deadbeef", hours_ago=72.0)],
        )
        d_ok = nudge.evaluate_draft_pr(eligible, now=NOW)
        self.assertEqual((d_ok.action, d_ok.reason, d_ok.head_sha8), ("nudge", "ci_green_forgotten", "cafebabe"))
        self.assertIn("<!-- lean-cn-law-draft-nudge:v1 sha=cafebabe -->", d_ok.comment_body or "")

        # Previous nudge >= 72h ago, but new commit is only 1h old -> active_draft skip
        fresh_commit = _make_pr(
            head_oid=new_head,
            hours_ago=1.0,
            created_hours_ago=100.0,
            ci_state="SUCCESS",
            comments=[_nudge_comment("deadbeef", hours_ago=90.0)],
        )
        self.assertEqual(nudge.evaluate_draft_pr(fresh_commit, now=NOW).reason, "active_draft")

        # Prior nudge missing timestamp -> fail-closed cooldown skip
        bad_ts = _make_pr(
            head_oid=new_head,
            hours_ago=6.0,
            created_hours_ago=100.0,
            ci_state="SUCCESS",
            comments=[{"body": "<!-- lean-cn-law-draft-nudge:v1 sha=deadbeef -->", "createdAt": None}],
        )
        self.assertEqual(nudge.evaluate_draft_pr(bad_ts, now=NOW).reason, "renudge_cooldown")


class CapAndCommentHygieneTests(unittest.TestCase):
    def test_max_comments_cap_and_ci_green_priority(self) -> None:
        prs = [
            # 3 stale-only PRs (very old)
            _make_pr(10, hours_ago=80.0, ci_state="FAILURE"),
            _make_pr(11, hours_ago=60.0, ci_state=None),
            _make_pr(12, hours_ago=40.0, ci_state="PENDING"),
            # 3 CI-green PRs (should be prioritized ahead of stale-only PRs)
            _make_pr(20, hours_ago=5.0, ci_state="SUCCESS"),
            _make_pr(21, hours_ago=12.0, ci_state="SUCCESS"),
            _make_pr(22, hours_ago=8.0, ci_state="SUCCESS"),
        ]
        decisions = nudge.plan_draft_nudges(prs, now=NOW, max_comments=4)
        nudged = [d for d in decisions if d.action == "nudge"]
        capped = [d for d in decisions if d.reason == "capped_by_max_comments"]

        self.assertEqual([d.number for d in nudged], [21, 22, 20, 10])
        self.assertEqual([d.number for d in capped], [11, 12])
        for d in capped:
            self.assertIsNone(d.comment_body)

        zero_cap = nudge.plan_draft_nudges(prs, now=NOW, max_comments=0)
        self.assertEqual([d for d in zero_cap if d.action == "nudge"], [])
        self.assertEqual(len([d for d in zero_cap if d.reason == "capped_by_max_comments"]), 6)

    def test_diagnostic_comment_variants_pass_gfm_and_anti_jargon_checks(self) -> None:
        for trigger in ("ci_green", "stale"):
            for ci_state in ("SUCCESS", "FAILURE", "ERROR", "PENDING", "NONE"):
                for mergeable in ("MERGEABLE", "CONFLICTING", "UNKNOWN"):
                    with self.subTest(trigger=trigger, ci_state=ci_state, mergeable=mergeable):
                        body = nudge.build_nudge_comment(
                            repo=nudge.DEFAULT_REPO,
                            number=2684,
                            author="ripple-zhu",
                            head_sha8="ca90c128",
                            trigger=trigger,
                            age_hours=28.5 if trigger == "stale" else 5.2,
                            ci_state=ci_state,
                            mergeable=mergeable,
                            renudge_hours=72.0,
                        )
                        self.assertTrue(body.startswith("<!-- lean-cn-law-draft-nudge:v1 sha=ca90c128 -->\n"))
                        self.assertIn("@ripple-zhu", body)
                        self.assertIn("gh pr ready 2684", body)
                        self.assertIn("Ready for review", body)
                        self.assertIn("AGENTS.md", body)
                        self.assertIn("maintainer-finish.md", body)
                        self.assertIn("连续超过 **6 小时**", body)
                        self.assertIn("WIP", body)
                        self.assertIn("DO NOT MERGE", body)
                        if mergeable == "CONFLICTING":
                            self.assertIn("git rebase origin/main", body)
                        if ci_state in {"FAILURE", "ERROR"}:
                            self.assertIn("未通过", body)
                        # Zero CommonMark/GFM bold-flanking defects (no exposed raw **)
                        self.assertEqual(
                            readability.find_commonmark_bold_flanking_errors(body),
                            [],
                            f"Bold flanking error in comment:\n{body}",
                        )
                        # Zero banned internal AI jargon
                        for label, rx in readability.BANNED_PUBLIC_JARGON:
                            self.assertIsNone(rx.search(body), f"Leaked {label} in comment")

    def test_missing_or_invalid_author_omits_at_mention(self) -> None:
        body = nudge.build_nudge_comment(
            repo=nudge.DEFAULT_REPO,
            number=99,
            author="",
            head_sha8="12345678",
            trigger="stale",
            age_hours=30.0,
            ci_state="NONE",
            mergeable="UNKNOWN",
        )
        self.assertNotIn("@", body)
        self.assertIn("您好，这是一条草稿 PR 温和提醒", body)
        # format_hours never rounds upward past actual elapsed time
        self.assertEqual(nudge.format_hours(8.59), "8.5")
        self.assertEqual(nudge.format_hours(4.0), "4")
        self.assertEqual(nudge.format_hours(51.98), "51")


class ApiPaginationAndApplyTests(unittest.TestCase):
    @staticmethod
    def _gql_page(nodes: list[dict[str, object]], cursor: str | None = None) -> dict[str, object]:
        return {
            "repository": {
                "pullRequests": {
                    "pageInfo": {"hasNextPage": cursor is not None, "endCursor": cursor},
                    "nodes": nodes,
                }
            }
        }

    def test_fetch_open_draft_prs_paginates_and_backfills_long_comment_threads(self) -> None:
        ready = _make_pr(1, is_draft=False)
        draft_long = _make_pr(2, is_draft=True, comments_has_prev=True, comments=[])
        draft_short = _make_pr(3, is_draft=True, comments_has_prev=False, comments=[])

        rest_comments = [
            {
                "body": "<!-- lean-cn-law-draft-nudge:v1 sha=a1b2c3d4 -->\nEarlier nudge",
                "created_at": _iso(NOW - timedelta(hours=10)),
                "user": {"login": "github-actions[bot]", "type": "Bot"},
            }
        ]
        with patch.object(
            nudge,
            "_gh_graphql",
            side_effect=[self._gql_page([ready, draft_long], "cursor-2"), self._gql_page([draft_short], None)],
        ) as gql, patch.object(nudge, "_gh_request", return_value=(rest_comments, {})) as rest:
            drafts = nudge.fetch_open_draft_prs(nudge.DEFAULT_REPO, "tok")

        self.assertEqual(gql.call_count, 2)
        self.assertEqual([d["number"] for d in drafts], [2, 3])
        rest.assert_called_once()
        # Backfilled marker on #2 suppresses re-posting
        decisions = nudge.plan_draft_nudges(drafts, now=NOW)
        by_num = {d.number: d for d in decisions}
        self.assertEqual(by_num[2].reason, "already_nudged_same_sha")
        self.assertEqual(by_num[3].action, "nudge")

    @staticmethod
    def _gql_live_pr(pr: dict[str, object] | None) -> dict[str, object]:
        return {"repository": {"pullRequest": pr}}

    def test_apply_skips_reserved_or_unknown_review_history_across_pr_pages(self) -> None:
        held, partial, missing, eligible = [_make_pr(n, hours_ago=10) for n in range(1, 5)]
        held["reviews"] = {"pageInfo": {"hasPreviousPage": False}, "nodes": [
            {"author": {"login": "peer", "__typename": "User"}, "state": "COMMENTED", "body": "请勿接管"},
        ]}
        partial["reviews"] = {"pageInfo": {"hasPreviousPage": True}, "nodes": []}
        del missing["reviews"]
        pages = [
            self._gql_page([partial, eligible], "next"),
            self._gql_page([held, missing]),
            self._gql_live_pr(eligible),
        ]
        with (
            patch.object(nudge, "_gh_graphql", side_effect=pages) as fetch,
            patch.object(nudge, "post_pr_comment", return_value="mock") as post,
        ):
            summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=True, now=NOW)
        for call in fetch.call_args_list:
            query = " ".join(call.args[0].split())
            self.assertRegex(query, r"reviews\(last: \d+\) \{ pageInfo \{ hasPreviousPage \} "
                                    r"nodes \{ state body author \{ login __typename \}")
        self.assertEqual(rc, 0)
        self.assertEqual(summary["skip_reasons"], {"opt_out": 1, "incomplete_history": 2})
        post.assert_called_once()
        self.assertEqual(post.call_args.args[1], 4)

    def test_fetch_fails_closed_on_repeated_cursor(self) -> None:
        loop_page = self._gql_page([], "same-cursor")
        with patch.object(nudge, "_gh_graphql", side_effect=[loop_page, loop_page]):
            with self.assertRaisesRegex(RuntimeError, "cursor"):
                nudge.fetch_open_draft_prs(nudge.DEFAULT_REPO, "tok")

    def test_dry_run_never_posts_and_apply_rechecks_live_pr_state(self) -> None:
        pr_still_draft = _make_pr(501, hours_ago=6.0, ci_state="SUCCESS", head_oid="aaaa1111" + "0" * 32)
        pr_just_readied = _make_pr(502, hours_ago=8.0, ci_state="SUCCESS", head_oid="bbbb2222" + "0" * 32)

        with patch.object(nudge, "fetch_open_draft_prs", return_value=[pr_still_draft, pr_just_readied]), patch.object(
            nudge, "post_pr_comment"
        ) as post_mock:
            summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=False, now=NOW)
            self.assertEqual(rc, 0)
            self.assertEqual(summary["mode"], "dry-run")
            self.assertEqual(summary["planned_nudges"], 2)
            self.assertEqual(summary["posted_count"], 0)
            post_mock.assert_not_called()

        # In apply mode: #502 is re-checked first (older: 8h > 6h) and turns out Ready -> skipped;
        # #501 is still Draft with matching SHA and live mergeable update -> freshly rendered body posted!
        live_502 = _make_pr(502, is_draft=False, hours_ago=8.0, ci_state="SUCCESS", head_oid="bbbb2222" + "0" * 32)
        live_501 = _make_pr(
            501,
            is_draft=True,
            hours_ago=6.0,
            ci_state="SUCCESS",
            mergeable="CONFLICTING",
            head_oid="aaaa1111" + "0" * 32,
        )

        def fake_request(method: str, url: str, token: str, payload=None):
            if method == "POST" and url.endswith("/graphql"):
                number = payload["variables"]["number"]
                if number == 502:
                    return {"data": self._gql_live_pr(live_502)}, {}
                if number == 501:
                    return {"data": self._gql_live_pr(live_501)}, {}
            if method == "POST" and url.endswith("/issues/501/comments"):
                self.assertIn("CONFLICTING", payload["body"])
                return {"html_url": "https://github.com/lean-cn-law/lean-cn-law/pull/501#issuecomment-1"}, {}
            raise AssertionError(f"Unexpected call: {method} {url} {payload!r}")

        with patch.object(nudge, "fetch_open_draft_prs", return_value=[pr_still_draft, pr_just_readied]), patch.object(
            nudge, "_gh_request", side_effect=fake_request
        ):
            summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=True, now=NOW)
            self.assertEqual(rc, 0)
            self.assertEqual(summary["posted_count"], 1)
            self.assertEqual(summary["posted"][0]["number"], 501)
            self.assertEqual(len(summary["skipped_at_apply"]), 1)
            self.assertEqual(summary["skipped_at_apply"][0]["number"], 502)
            self.assertEqual(summary["skipped_at_apply"][0]["reason"], "state_changed_before_post")

    def test_apply_rechecks_full_head_and_skips_unverified_age(self) -> None:
        head = "abcd1234" + "0" * 32
        stale = _make_pr(503, head_oid=head, commit_oid="a" * 40, hours_ago=12)
        moved = _make_pr(504, head_oid=head, hours_ago=8)
        live_moved = _make_pr(504, head_oid=head[:8] + "1" * 32, hours_ago=8)
        with (
            patch.object(nudge, "fetch_open_draft_prs", return_value=[stale, moved]),
            patch.object(nudge, "_gh_graphql", return_value=self._gql_live_pr(live_moved)) as fetch,
            patch.object(nudge, "post_pr_comment") as post,
        ):
            summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=True, now=NOW)
        self.assertEqual(rc, 0)
        post.assert_not_called()
        fetch.assert_called_once()
        self.assertEqual(fetch.call_args.args[1]["number"], 504)
        self.assertEqual(summary["skip_reasons"], {"missing_commit_metadata": 1})
        self.assertEqual(summary["skipped_at_apply"][0]["number"], 504)
        self.assertEqual(summary["skipped_at_apply"][0]["reason"], "state_changed_before_post")
        self.assertEqual(summary["nudges"][0]["head_sha8"], head[:8])
        self.assertNotIn(head, json.dumps(summary))

    def test_live_recheck_blocks_same_sha_opt_outs_and_cooldown(self) -> None:
        head = "eeee5555" + "0" * 32
        scanned = _make_pr(601, head_oid=head, hours_ago=8.0, ci_state="SUCCESS")
        cases: list[tuple[str, dict[str, object], str]] = [
            ("title_wip", _make_pr(601, head_oid=head, hours_ago=8.0, title="WIP: still refactoring"), "opt_out"),
            ("body_do_not_take_over", _make_pr(601, head_oid=head, hours_ago=8.0, body="还在修改，请勿接管。"), "opt_out"),
            ("label_keep_draft", _make_pr(601, head_oid=head, hours_ago=8.0, labels=["keep-draft"]), "opt_out"),
            (
                "comment_reservation",
                _make_pr(
                    601,
                    head_oid=head,
                    hours_ago=8.0,
                    comments=[
                        {
                            "body": "保留草稿，等我补充完再送审。",
                            "createdAt": _iso(NOW - timedelta(minutes=2)),
                            "author": {"login": "contributor1", "__typename": "User"},
                        }
                    ],
                ),
                "opt_out",
            ),
            (
                "review_reservation",
                _make_pr(
                    601,
                    head_oid=head,
                    hours_ago=8.0,
                    reviews=[
                        {
                            "state": "COMMENTED",
                            "body": "请勿接管，先等待讨论结论。",
                            "author": {"login": "peer", "__typename": "User"},
                        }
                    ],
                ),
                "opt_out",
            ),
            (
                "concurrent_same_sha_nudge",
                _make_pr(
                    601,
                    head_oid=head,
                    hours_ago=8.0,
                    comments=[_nudge_comment(head[:8], hours_ago=0.1)],
                ),
                "already_nudged_same_sha",
            ),
            (
                "recent_prior_nudge_cooldown",
                _make_pr(
                    601,
                    head_oid=head,
                    hours_ago=8.0,
                    created_hours_ago=100.0,
                    comments=[_nudge_comment("11112222", hours_ago=12.0)],
                ),
                "renudge_cooldown",
            ),
            (
                "closed_pr",
                _make_pr(601, state="CLOSED", head_oid=head, hours_ago=8.0),
                "state_changed_before_post",
            ),
            (
                "ci_flipped_before_stale_threshold",
                _make_pr(601, head_oid=head, hours_ago=4.5, ci_state="FAILURE"),
                "active_draft",
            ),
        ]
        for label, live_pr, expected_reason in cases:
            with self.subTest(case=label):
                with (
                    patch.object(nudge, "fetch_open_draft_prs", return_value=[scanned]),
                    patch.object(nudge, "_gh_graphql", return_value=self._gql_live_pr(live_pr)),
                    patch.object(nudge, "post_pr_comment") as post,
                ):
                    summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=True, now=NOW)
                self.assertEqual(rc, 0)
                post.assert_not_called()
                self.assertEqual(summary["posted_count"], 0)
                self.assertEqual(len(summary["skipped_at_apply"]), 1)
                self.assertEqual(summary["skipped_at_apply"][0]["reason"], expected_reason)
                with patch.object(nudge, "_gh_graphql", return_value=self._gql_live_pr(live_pr)):
                    self.assertFalse(
                        nudge.confirm_still_matching_draft(nudge.DEFAULT_REPO, 601, head, "tok", now=NOW)
                    )

    def test_live_recheck_fails_closed_on_incomplete_or_truncated_history(self) -> None:
        head = "ffff6666" + "0" * 32
        scanned = _make_pr(602, head_oid=head, hours_ago=8.0, ci_state="SUCCESS")
        bad_histories: list[tuple[str, dict[str, object]]] = []

        for field in ("comments", "reviews"):
            for variant_name, bad_value in (
                ("truncated", {"pageInfo": {"hasPreviousPage": True}, "nodes": []}),
                ("missing_page_info", {"nodes": []}),
                ("null_connection", None),
                ("null_node", {"pageInfo": {"hasPreviousPage": False}, "nodes": [None]}),
                (
                    "missing_body",
                    {
                        "pageInfo": {"hasPreviousPage": False},
                        "nodes": [{"state": "COMMENTED", "body": None, "author": {"login": "alice", "__typename": "User"}}],
                    },
                ),
                ("raw_list_without_pagination", []),
            ):
                pr = _make_pr(602, head_oid=head, hours_ago=8.0, ci_state="SUCCESS")
                pr[field] = bad_value
                bad_histories.append((f"{field}:{variant_name}", pr))

        for variant_name, bad_labels in (
            ("truncated", {"pageInfo": {"hasNextPage": True}, "nodes": []}),
            ("missing_page_info", {"nodes": []}),
            ("null_labels", None),
            ("null_label_node", {"pageInfo": {"hasNextPage": False}, "nodes": [None]}),
        ):
            pr = _make_pr(602, head_oid=head, hours_ago=8.0, ci_state="SUCCESS")
            pr["labels"] = bad_labels
            bad_histories.append((f"labels:{variant_name}", pr))

        for field in ("title", "body"):
            pr = _make_pr(602, head_oid=head, hours_ago=8.0, ci_state="SUCCESS")
            pr[field] = None
            bad_histories.append((f"{field}:null", pr))

        for label, live_pr in bad_histories:
            with self.subTest(case=label):
                with (
                    patch.object(nudge, "fetch_open_draft_prs", return_value=[scanned]),
                    patch.object(nudge, "_gh_graphql", return_value=self._gql_live_pr(live_pr)),
                    patch.object(nudge, "post_pr_comment") as post,
                ):
                    summary, rc = nudge.execute_nudge_run(repo=nudge.DEFAULT_REPO, token="tok", apply=True, now=NOW)
                self.assertEqual(rc, 0)
                post.assert_not_called()
                self.assertEqual(summary["posted_count"], 0)
                self.assertEqual(len(summary["skipped_at_apply"]), 1)
                self.assertEqual(summary["skipped_at_apply"][0]["reason"], "incomplete_history")
                with patch.object(nudge, "_gh_graphql", return_value=self._gql_live_pr(live_pr)):
                    self.assertFalse(
                        nudge.confirm_still_matching_draft(nudge.DEFAULT_REPO, 602, head, "tok", now=NOW)
                    )

    def test_cli_json_output_and_flag_validation(self) -> None:
        sample = _make_pr(777, hours_ago=5.0, ci_state="SUCCESS")
        buf = io.StringIO()
        with patch.object(nudge, "_resolve_github_token", return_value="tok"), patch.object(
            nudge, "fetch_open_draft_prs", return_value=[sample]
        ), patch("sys.stdout", buf):
            rc = nudge.main(["--dry-run", "--max-comments-per-run", "5", "--json"])
        self.assertEqual(rc, 0)
        parsed = json.loads(buf.getvalue())
        self.assertEqual(parsed["mode"], "dry-run")
        self.assertEqual(parsed["thresholds"]["max_comments"], 5)
        self.assertEqual(parsed["planned_nudges"], 1)

        with patch("sys.stderr", io.StringIO()):
            for bad_argv in (
                ["--repo", "not-a-repo"],
                ["--green-hours", "0"],
                ["--stale-hours", "-1"],
                ["--renudge-hours", "-5"],
                ["--max-comments", "-1"],
                ["--dry-run", "--apply"],
            ):
                with self.subTest(bad_argv=bad_argv), self.assertRaises(SystemExit):
                    nudge.main(bad_argv)


class WorkflowContractTests(unittest.TestCase):
    def test_triage_workflow_nudge_job_is_fork_safe_and_isolated(self) -> None:
        text = (ROOT / ".github" / "workflows" / "triage-and-label.yml").read_text(encoding="utf-8")
        self.assertIn("\n  nudge-stale-drafts:\n", text)
        before_archive, archive = text.split("\n  archive-done:\n")
        _, nudge_job = before_archive.split("\n  nudge-stale-drafts:\n")

        self.assertIn("if: github.event_name == 'schedule' && github.repository == 'lean-cn-law/lean-cn-law'", nudge_job)
        self.assertIn("contents: read", nudge_job)
        self.assertIn("issues: write", nudge_job)
        self.assertIn("pull-requests: write", nudge_job)
        self.assertNotIn("contents: write", nudge_job)
        self.assertIn("group: nudge-stale-drafts", nudge_job)
        self.assertIn("cancel-in-progress: false", nudge_job)
        self.assertIn("ref: main", nudge_job)
        self.assertIn("persist-credentials: false", nudge_job)
        self.assertIn("GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}", nudge_job)
        self.assertNotIn("PROJECT_ARCHIVE_TOKEN", nudge_job)
        self.assertIn('python3 scripts/nudge_stale_drafts.py --repo "$GITHUB_REPOSITORY" --apply', nudge_job)
        self.assertNotIn("nudge_stale_drafts.py", archive)


if __name__ == "__main__":
    unittest.main()
