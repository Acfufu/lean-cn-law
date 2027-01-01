"""Offline adversarial unit tests for scripts/rsi_self_evolution.py and preflight parity upgrades."""

from __future__ import annotations

import datetime as dt
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import preflight_pr  # noqa: E402
import rsi_self_evolution as rse  # noqa: E402


NOW = dt.datetime(2026, 12, 23, 0, 0, tzinfo=dt.timezone.utc)


def _iso_days_ago(days: float) -> str:
    return (NOW - dt.timedelta(days=days)).isoformat().replace("+00:00", "Z")


def _base_ready_pr(
    number: int = 100,
    *,
    head: str = "a" * 40,
    checks: dict[str, str] | None = None,
    labels: list[str] | None = None,
    reviews: list[dict] | None = None,
    threads: list[dict] | None = None,
    mergeable: str = "MERGEABLE",
    files: list[str] | None = None,
    threads_truncated: bool = False,
    reviews_truncated: bool = False,
) -> dict:
    return {
        "number": number,
        "title": f"feat: PR #{number}",
        "body": "",
        "isDraft": False,
        "createdAt": _iso_days_ago(3),
        "updatedAt": _iso_days_ago(1),
        "lastCommitAt": _iso_days_ago(1),
        "mergeable": mergeable,
        "headRefOid": head,
        "author": "alice",
        "labels": labels or [],
        "files": files or [],
        "comments": [],
        "reviews": reviews or [],
        "reviewThreads": threads or [],
        "commentsTruncated": False,
        "reviewsTruncated": reviews_truncated,
        "threadsTruncated": threads_truncated,
        "checks": checks if checks is not None else {"verify": "SUCCESS", "verify-national": "SUCCESS"},
    }


class MicroRsiExtractionTests(unittest.TestCase):
    def test_extracts_chinese_and_legacy_bullets_ignoring_fences_and_verdict(self) -> None:
        body = (
            "### 独立 PR 审查（`aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa`）\n\n"
            "```markdown\n"
            "**流程改进建议**\n"
            "- 示例代码块内的假建议不应被提取。\n"
            "```\n\n"
            "<!-- **Micro-RSI**\n- HTML 注释里的假建议不应被提取。\n-->\n\n"
            "**流程改进建议**\n"
            "- 把 build_norm_verify.py --report 版别诊断接入 preflight_pr.py 拦截。\n"
            "- 建议把单 PR 规模控制在单法或 1-2 章，避免多轮往返。\n\n"
            "**VERDICT: CONVERGED**\n"
            "- 结论之后的杂项不应被提取。\n"
        )
        items = rse.extract_micro_rsi_items(body)
        self.assertEqual(len(items), 2)
        self.assertIn("build_norm_verify.py", items[0])
        self.assertIn("多轮往返", items[1])

    def test_promotion_requires_distinct_prs(self) -> None:
        prs = [
            {
                "number": 10,
                "reviews": [
                    {
                        "author": "rev1",
                        "submittedAt": _iso_days_ago(1),
                        "body": "**Micro-RSI**\n- 将 NormVerify 版别键诊断接入本地预检。\n- 补充 mapped=0 的报错提示。\n",
                    }
                ],
                "comments": [],
            },
            {
                "number": 11,
                "reviews": [
                    {
                        "author": "rev2",
                        "submittedAt": _iso_days_ago(0.5),
                        "body": "**流程改进建议**\n- 建议在 preflight 检查 NormVerify 整条覆盖。\n",
                    }
                ],
                "comments": [],
            },
        ]
        harvested = rse.harvest_micro_rsi_from_prs(prs)
        clusters = rse.cluster_suggestions(harvested, promote_threshold=2)
        self.assertEqual(len(clusters), 1)
        self.assertTrue(clusters[0]["promote_to_infra_pr"])
        self.assertEqual(clusters[0]["pr_numbers"], [10, 11])

        # Two bullets in only ONE PR must NOT trigger PROMOTE_TO_INFRA_PR.
        single_pr_clusters = rse.cluster_suggestions(
            rse.harvest_micro_rsi_from_prs(prs[:1]),
            promote_threshold=2,
        )
        self.assertFalse(single_pr_clusters[0]["promote_to_infra_pr"])


class DeadlockAndDraftLifecycleTests(unittest.TestCase):
    def test_bot_thread_deadlock_fail_closed_boundaries(self) -> None:
        head = "1" * 40
        approved = [{"databaseId": 1, "state": "APPROVED", "author": "zaenzhang", "commitOid": head, "submittedAt": _iso_days_ago(1), "body": ""}]

        # Positive case: outdated + active copilot threads only -> only outdated ID eligible for auto-resolve.
        pr_ok = _base_ready_pr(
            101,
            head=head,
            reviews=approved,
            threads=[
                {"id": "T_OLD", "isResolved": False, "isOutdated": True, "author": "copilot-pull-request-reviewer"},
                {"id": "T_NEW", "isResolved": False, "isOutdated": False, "author": "copilot-pull-request-reviewer"},
            ],
        )
        # Negative 1: human unresolved thread present -> must NOT enter bot_thread_deadlocks.
        pr_human = _base_ready_pr(
            102,
            head=head,
            reviews=approved,
            threads=[
                {"id": "T_OLD", "isResolved": False, "isOutdated": True, "author": "copilot-pull-request-reviewer"},
                {"id": "T_HUM", "isResolved": False, "isOutdated": True, "author": "reviewer1"},
            ],
        )
        # Negative 2: blocking label present (including needs-decision) -> fail closed.
        pr_blocked_lbl = _base_ready_pr(
            103,
            head=head,
            labels=["needs-legal-review"],
            reviews=approved,
            threads=[{"id": "T_OLD", "isResolved": False, "isOutdated": True, "author": "copilot-pull-request-reviewer"}],
        )
        pr_blocked_dec = _base_ready_pr(
            105,
            head=head,
            labels=["needs-decision"],
            reviews=approved,
            threads=[{"id": "T_OLD", "isResolved": False, "isOutdated": True, "author": "copilot-pull-request-reviewer"}],
        )
        # Negative 3: reviewThreads truncated -> fail closed.
        pr_trunc = _base_ready_pr(
            104,
            head=head,
            reviews=approved,
            threads=[{"id": "T_OLD", "isResolved": False, "isOutdated": True, "author": "copilot-pull-request-reviewer"}],
            threads_truncated=True,
        )

        analysis = rse.analyze_collaboration_friction([pr_ok, pr_human, pr_blocked_lbl, pr_blocked_dec, pr_trunc], now_utc=NOW)
        self.assertEqual([x["number"] for x in analysis["bot_thread_deadlocks"]], [101])
        self.assertEqual(analysis["bot_thread_deadlocks"][0]["outdated_bot_thread_ids"], ["T_OLD"])

    def test_stale_cr_and_multi_round_and_hotspots(self) -> None:
        head = "2" * 40
        pr_stale = _base_ready_pr(
            201,
            head=head,
            reviews=[
                {"databaseId": 10, "state": "CHANGES_REQUESTED", "author": "revA", "commitOid": "0" * 40, "submittedAt": _iso_days_ago(4), "body": ""},
                {"databaseId": 11, "state": "CHANGES_REQUESTED", "author": "revB", "commitOid": "1" * 40, "submittedAt": _iso_days_ago(3), "body": ""},
                {"databaseId": 12, "state": "CHANGES_REQUESTED", "author": "revB", "commitOid": "3" * 40, "submittedAt": _iso_days_ago(2), "body": ""},
                {"databaseId": 13, "state": "APPROVED", "author": "revB", "commitOid": head, "submittedAt": _iso_days_ago(1), "body": ""},
            ],
            mergeable="CONFLICTING",
            files=["corpus/manifest.json", "docs/README.md"],
        )
        pr_conf2 = _base_ready_pr(202, mergeable="CONFLICTING", files=["docs/README.md"])

        analysis = rse.analyze_collaboration_friction([pr_stale, pr_conf2], now_utc=NOW)
        self.assertEqual([x["number"] for x in analysis["stale_cr_deadlocks"]], [201])
        self.assertEqual(analysis["stale_cr_deadlocks"][0]["stale_crs"][0]["reviewer"], "revA")
        self.assertEqual(analysis["multi_round_prs"][0]["cr_rounds"], 3)
        self.assertTrue(analysis["multi_round_prs"][0]["circuit_breaker"])
        self.assertEqual(analysis["conflict_hotspots"][0]["path"], "docs/README.md")
        self.assertEqual(analysis["conflict_hotspots"][0]["conflict_prs"], 2)

    def test_stale_draft_lifecycle_protection_warning_and_grace_close(self) -> None:
        def _iso_hours_ago(hours: float) -> str:
            return (NOW - dt.timedelta(hours=hours)).isoformat().replace("+00:00", "Z")

        def make_draft(num: int, hours_idle: float, *, title: str = "wip", comments: list[dict] | None = None, truncated: bool = False) -> dict:
            return {
                "number": num,
                "title": title,
                "body": "",
                "isDraft": True,
                "createdAt": _iso_hours_ago(hours_idle + 2),
                "updatedAt": _iso_hours_ago(hours_idle),
                "lastCommitAt": _iso_hours_ago(hours_idle),
                "mergeable": "MERGEABLE",
                "headRefOid": "f" * 40,
                "author": "bob",
                "labels": [],
                "files": [],
                "comments": comments or [],
                "reviews": [],
                "reviewThreads": [],
                "commentsTruncated": truncated,
                "reviewsTruncated": False,
                "threadsTruncated": False,
                "checks": {},
            }

        # 1. Reserved keep-draft idle 72h -> protected.
        d_reserved = make_draft(301, 72, title="docs: research keep-draft")
        # 2. Idle 14h without warning -> warn eligible (>= 12h).
        d_warn = make_draft(302, 14, title="feat: unreserved draft")
        # 3. Idle 28h with warning only 6h ago -> 12h grace period NOT elapsed, must NOT close yet.
        d_grace = make_draft(
            303,
            28,
            comments=[{"author": "github-actions[bot]", "createdAt": _iso_hours_ago(6), "body": rse.STALE_DRAFT_REMINDER_MARKER}],
        )
        # 4. Idle 28h with warning 13h ago and no subsequent author activity -> close eligible (>= 24h idle & >= 12h grace).
        d_close = make_draft(
            304,
            28,
            comments=[{"author": "github-actions[bot]", "createdAt": _iso_hours_ago(13), "body": rse.STALE_DRAFT_REMINDER_MARKER}],
        )
        # 5. Idle 30h with warning 14h ago BUT author commented 8h ago -> relay only (6h..12h idle), NOT close.
        d_replied = make_draft(
            305,
            30,
            comments=[
                {"author": "github-actions[bot]", "createdAt": _iso_hours_ago(14), "body": rse.STALE_DRAFT_REMINDER_MARKER},
                {"author": "bob", "createdAt": _iso_hours_ago(8), "body": "还在整理补充材料"},
            ],
        )
        # 6. Warning 30h ago, author commented 14h ago, then silent again >= 12h -> fresh warning (NOT immediate close).
        d_replied_then_stale = make_draft(
            306,
            32,
            comments=[
                {"author": "github-actions[bot]", "createdAt": _iso_hours_ago(30), "body": rse.STALE_DRAFT_REMINDER_MARKER},
                {"author": "bob", "createdAt": _iso_hours_ago(14), "body": "已收到"},
            ],
        )
        # 7. Reminder posted by a human maintainer containing instruction words ('keep-draft'/'保留草稿'/'负控')
        #    must NOT self-exempt the draft once 12h grace elapses.
        d_human_warn_close = make_draft(
            307,
            30,
            comments=[
                {
                    "author": "YinkaiYu",
                    "createdAt": _iso_hours_ago(13),
                    "body": (
                        f"{rse.STALE_DRAFT_REMINDER_MARKER}\n"
                        "如负控/依赖等待，请加入 keep-draft / 保留草稿"
                    ),
                }
            ],
        )
        # 8. Truncated comments -> fail closed (protected).
        d_trunc = make_draft(308, 72, truncated=True)

        analysis = rse.analyze_collaboration_friction(
            [d_reserved, d_warn, d_grace, d_close, d_replied, d_replied_then_stale, d_human_warn_close, d_trunc],
            now_utc=NOW,
        )
        dl = analysis["draft_lifecycle"]
        self.assertEqual([x["number"] for x in dl["active_or_reserved"]], [301, 308])
        self.assertEqual([x["number"] for x in dl["stale_warn_eligible"]], [302, 306])
        self.assertEqual([x["number"] for x in dl["stale_close_eligible"]], [304, 307])
        self.assertEqual(sorted(x["number"] for x in dl["relay_eligible"]), [303, 305])


class PreflightParityAndWorkflowSafetyTests(unittest.TestCase):
    def test_normverify_input_paths_include_registrations_and_generated(self) -> None:
        self.assertTrue(preflight_pr.is_normverify_input_path("scripts/norm_verify_registrations/cn_05_045.json"))
        self.assertTrue(preflight_pr.is_normverify_input_path("CnLaw/Generated/Economic/S045/NormVerify.lean"))
        self.assertTrue(preflight_pr.is_normverify_input_path("CnLaw/Semantics/Economic/Tourism/ComplaintHandling.lean"))
        self.assertFalse(preflight_pr.is_normverify_input_path("docs/ROADMAP.md"))

    def test_normverify_report_diagnostics_parser(self) -> None:
        sample = (
            "MATCHED cn_05_045 art 1 mapped=12 material=12\n"
            "REVIEW cn_06_019 art 26 mapped=22 material=53\n"
            "TEXT COVERAGE cn_05_045 art 94 mapped=0 material=40\n"
            "ERROR: unregistered edition 2006-08-27 for Partnership\n"
        )
        issues = preflight_pr.parse_norm_verify_report_diagnostics(sample)
        self.assertEqual(len(issues), 3)
        self.assertFalse(any("art 1" in x for x in issues))

    def test_normverify_report_diagnostics_skips_non_verdict_text_coverage_rows(self) -> None:
        sample = (
            "TEXT COVERAGE ['cn_02_043', '2025-06-01', 23, 0, '1'] mapped=0/220 gaps=1; unmapped clauses=0; ambiguous=0; mapped terms outside primary=0 (not a legal completeness verdict)\n"
            "- TEXT COVERAGE ['cn_04_023', '2013-01-01', 9, 0, '1'] mapped=0/8 gaps=1; unmapped clauses=0; ambiguous=0; mapped terms outside primary=4 (not a legal completeness verdict)\n"
            "TEXT COVERAGE ['cn_02_043', '2025-06-01', 23, 0, '1'] mapped=0/220 gaps=1; unmapped clauses=2; ambiguous=0 (not a legal completeness verdict)\n"
            "ERROR [lost mapped source span] sample lost span\n"
            "REVIEW cn_06_019 art 26 mapped=22 material=53\n"
        )
        issues = preflight_pr.parse_norm_verify_report_diagnostics(sample)
        self.assertEqual(len(issues), 3)
        self.assertFalse(any("unmapped clauses=0;" in x for x in issues))

    def test_batch_size_and_parity_tracks(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            cov = root / "data" / "semantic_coverage" / "mega.json"
            cov.parent.mkdir(parents=True)
            rows = [{"law_id": f"cn_05_00{i}", "article": "1"} for i in range(5)]
            cov.write_text(json.dumps(rows), encoding="utf-8")
            res = preflight_pr.check_author_reviewer_parity(
                root,
                ["data/semantic_coverage/mega.json", "scripts/build_skeleton.py", "docs/ROADMAP.md"],
            )
            self.assertEqual(res.status, "WARN")
            self.assertTrue(any("5 statute(s)" in item for item in res.items))
            self.assertTrue(any("Engineering/Automation parity" in item for item in res.items))
            self.assertTrue(any("Docs/Roadmap parity" in item for item in res.items))

    def test_rsi_workflow_fork_safety_contract(self) -> None:
        wf = (ROOT / ".github" / "workflows" / "rsi-self-diagnosis.yml").read_text(encoding="utf-8")
        self.assertIn("ref: main", wf)
        self.assertIn("persist-credentials: false", wf)
        self.assertIn("group: rsi-self-diagnosis-agent-queue", wf)
        self.assertIn("cancel-in-progress: false", wf)
        self.assertNotIn("pull_request_target", wf)
        self.assertIn("default: false", wf)
        self.assertIn("--publish-queue-dir", wf)
        self.assertIn("--publish-git-remote", wf)
        self.assertNotIn("push --force ", wf)
        self.assertNotIn("--update-radar-issue", wf)
        self.assertIn("paths:", wf)
        self.assertIn("refs/heads/agent-queue", wf)

    def test_upsert_radar_issue_ignores_untrusted_author_spoofing(self) -> None:
        fake_response = {
            "data": {
                "search": {
                    "nodes": [
                        {
                            "number": 9999,
                            "title": rse.RADAR_TITLE,
                            "body": rse.RADAR_MARKER,
                            "author": {"login": "random-external-user"},
                            "authorAssociation": "NONE",
                        }
                    ]
                }
            }
        }
        with patch.object(rse, "_gh_graphql", return_value=fake_response):
            res = rse.upsert_radar_issue("lean-cn-law/lean-cn-law", "# test", apply=False)
        self.assertEqual(res["action"], "create")

        trusted_response = {
            "data": {
                "search": {
                    "nodes": [
                        {
                            "number": 4242,
                            "title": rse.RADAR_TITLE,
                            "body": rse.RADAR_MARKER,
                            "author": {"login": "github-actions"},
                            "authorAssociation": "NONE",
                        }
                    ]
                }
            }
        }
        with patch.object(rse, "_gh_graphql", return_value=trusted_response):
            res2 = rse.upsert_radar_issue("lean-cn-law/lean-cn-law", "# test", apply=False)
        self.assertEqual(res2, {"action": "update", "issue_number": 4242, "applied": False})

    def test_preserved_agenda_roundtrip_and_default_fallback(self) -> None:
        self.assertEqual(rse.extract_preserved_agenda(None), rse.DEFAULT_EVOLUTION_AGENDA)
        self.assertEqual(rse.extract_preserved_agenda("old body without markers"), rse.DEFAULT_EVOLUTION_AGENDA)
        custom_agenda = "1. **构建全国法自动形式化编译器**：面向 23,249 条推进新一代批量验证引擎。"
        body = f"header\n{rse.AGENDA_START}\n{custom_agenda}\n{rse.AGENDA_END}\nfooter\n"
        self.assertEqual(rse.extract_preserved_agenda(body), custom_agenda)

    def test_emerging_signals_and_evolution_header_and_full_control_tower_render(self) -> None:
        body = (
            "**仓库自进化建议**\n"
            "- 探索把跨省市地方性法规的冲突图谱做成交互式网页时间轴。\n"
        )
        items = rse.extract_micro_rsi_items(body)
        self.assertEqual(len(items), 1)
        self.assertEqual(rse.classify_friction_cluster(items[0]), rse.EMERGING_CLUSTER)

        harvested = rse.harvest_micro_rsi_from_prs(
            [{"number": 500, "state": "MERGED", "reviews": [{"author": "rev", "submittedAt": _iso_days_ago(1), "body": body}], "comments": []}]
        )
        clusters = rse.cluster_suggestions(harvested, promote_threshold=2)
        self.assertTrue(clusters[0]["is_emerging"])

        pulse = rse.collect_repo_evolution_pulse(ROOT, now_utc=NOW)
        self.assertTrue(pulse["available"])
        self.assertIsNotNone(pulse["norm_verify"])
        self.assertIsNotNone(pulse["defects"])
        self.assertGreater(pulse["lean_modules"].get("core", 0), 100)

        comm = rse.analyze_community_ecosystem(
            {
                "issues_total": 12,
                "issues": [
                    {"number": 900, "title": "长期未答议题", "body": "", "createdAt": _iso_days_ago(5), "author": "u1", "labels": ["roadmap"], "commentCount": 0},
                    {"number": 3670, "title": rse.RADAR_TITLE, "body": rse.RADAR_MARKER, "createdAt": _iso_days_ago(10), "author": "YinkaiYu", "labels": [], "commentCount": 0},
                ],
                "discussions_total": 4,
                "discussions": [
                    {"number": 88, "title": "路线图大讨论", "closed": False, "isAnswered": False, "author": "u2", "category": "Ideas", "commentCount": 3},
                ],
                "radar_comments": [
                    {"author": "alice", "createdAt": _iso_days_ago(0.2), "body": "建议把形式化内核进一步抽成跨法通用模块。\n补充说明"},
                    {"author": "github-actions[bot]", "createdAt": _iso_days_ago(0.1), "body": "bot noise"},
                ],
                "merged_prs_scanned": 25,
            },
            now_utc=NOW,
        )
        self.assertEqual(len(comm["unresponded_issues"]), 1)
        self.assertEqual(comm["unresponded_issues"][0]["number"], 900)
        self.assertEqual(len(comm["radar_proposals"]), 1)
        self.assertIn("形式化内核", comm["radar_proposals"][0]["summary"])

        md = rse.render_radar_markdown(
            rse.analyze_collaboration_friction([], now_utc=NOW),
            clusters,
            agenda_markdown="1. **自定义战略方向**：保留不被覆盖。",
            repo_pulse=pulse,
            community=comm,
        )
        self.assertIn(rse.AGENDA_START, md)
        self.assertIn("自定义战略方向", md)
        self.assertIn(rse.EMERGING_CLUSTER, md)
        self.assertIn("本帖评论区最新演进想法", md)
        self.assertIn("Discussion #88", md)
        self.assertIn("<details>", md)

    def test_auto_merge_reconciliation_fail_closed_matrix(self) -> None:
        head = "a" * 40
        old_head = "b" * 40
        clean_pr = {
            "id": "PR_node_1",
            "number": 901,
            "isDraft": False,
            "headRefOid": head,
            "headRefName": "feat/civil-art-40",
            "mergeable": "MERGEABLE",
            "reviewDecision": "APPROVED",
            "autoMergeEnabled": False,
            "author": "alice",
            "labels": ["dept:civil-commercial", "kind:formalization"],
            "files": ["CnLaw/Semantics/CivilCommercial/Art40.lean"],
            "filesTruncated": False,
            "reviewThreads": [{"id": "T1", "isResolved": True, "isOutdated": False, "author": "rev"}],
            "threadsTruncated": False,
            "opinionatedTruncated": False,
            "reviewsTruncated": False,
            "latestOpinionatedReviews": [
                {
                    "state": "APPROVED",
                    "authorAssociation": "COLLABORATOR",
                    "author": "zaenzhang",
                    "authorType": "User",
                    "commitOid": head,
                    "body": "### 独立 PR 审查\n**VERDICT: CONVERGED**",
                }
            ],
        }
        # Clean HEAD-approved PR enables auto-merge
        self.assertEqual(rse.classify_auto_merge_action(clean_pr), ("enable", "trusted_head_approved_clean"))

        # Already enabled -> noop; blocked while enabled -> disable
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "autoMergeEnabled": True}), ("noop", "already_enabled"))
        self.assertEqual(
            rse.classify_auto_merge_action({**clean_pr, "autoMergeEnabled": True, "labels": ["needs-legal-review"]}),
            ("disable", "blocking_label_present"),
        )
        self.assertEqual(
            rse.classify_auto_merge_action({**clean_pr, "autoMergeEnabled": True, "labels": ["do-not-merge"]}),
            ("disable", "blocking_label_present"),
        )

        # Negative fail-closed cases must NOT enable
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "isDraft": True})[0], "noop")
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "headRefName": "bot/sync-status"})[0], "noop")
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "mergeable": "CONFLICTING"})[0], "noop")
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "labels": ["needs-decision"]})[0], "noop")
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "threadsTruncated": True})[0], "noop")
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "filesTruncated": True})[0], "noop")
        self.assertEqual(
            rse.classify_auto_merge_action({**clean_pr, "reviewThreads": [{"id": "T2", "isResolved": False}]})[0],
            "noop",
        )
        # Stale-head approval or untrusted/self approval must NOT enable
        stale_rev = [{**clean_pr["latestOpinionatedReviews"][0], "commitOid": old_head}]
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "latestOpinionatedReviews": stale_rev})[0], "noop")
        self_rev = [{**clean_pr["latestOpinionatedReviews"][0], "author": "alice"}]
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "latestOpinionatedReviews": self_rev})[0], "noop")
        external_rev = [{**clean_pr["latestOpinionatedReviews"][0], "authorAssociation": "CONTRIBUTOR"}]
        self.assertEqual(rse.classify_auto_merge_action({**clean_pr, "latestOpinionatedReviews": external_rev})[0], "noop")

        # High-impact PR requires explicit High-Impact declaration (or 2 distinct trusted approvers)
        hi_pr = {**clean_pr, "files": [".github/workflows/ci.yml"], "labels": ["high-impact", "kind:infra"]}
        self.assertEqual(rse.classify_auto_merge_action(hi_pr), ("noop", "high_impact_audit_required"))
        hi_rev = [{
            **clean_pr["latestOpinionatedReviews"][0],
            "body": "**高影响基建**：必查\n\n**VERDICT: CONVERGED**",
        }]
        self.assertEqual(
            rse.classify_auto_merge_action({**hi_pr, "latestOpinionatedReviews": hi_rev}),
            ("enable", "trusted_head_approved_clean"),
        )

    def test_workflow_health_detects_startup_and_main_failures_ignoring_pr_ci(self) -> None:
        sample = [
            {
                "path": ".github/workflows/pr-governance.yml",
                "name": "PR Governance",
                "runs": [
                    {"status": "completed", "conclusion": "startup_failure", "event": "pull_request_target", "head_branch": "feat/x", "created_at": "2026-12-23T10:00:00Z"},
                    {"status": "completed", "conclusion": "startup_failure", "event": "pull_request_target", "head_branch": "feat/y", "created_at": "2026-12-23T09:00:00Z"},
                ],
            },
            {
                "path": ".github/workflows/ci.yml",
                "name": "Verify",
                "runs": [
                    {"status": "completed", "conclusion": "failure", "event": "pull_request", "head_branch": "feat/broken-contrib", "created_at": "2026-12-23T10:00:00Z"},
                    {"status": "completed", "conclusion": "cancelled", "event": "push", "head_branch": "main", "created_at": "2026-12-23T09:30:00Z"},
                    {"status": "completed", "conclusion": "success", "event": "push", "head_branch": "main", "created_at": "2026-12-23T09:00:00Z"},
                ],
            },
            {
                "path": ".github/workflows/national-z3-replay.yml",
                "name": "National Z3 replay",
                "runs": [
                    {"status": "completed", "conclusion": "failure", "event": "schedule", "head_branch": "main", "created_at": "2026-12-23T08:00:00Z"},
                    {"status": "completed", "conclusion": "success", "event": "schedule", "head_branch": "main", "created_at": "2026-12-22T08:00:00Z"},
                ],
            },
        ]
        health = rse.analyze_workflow_health(sample)
        by_path = {h["path"]: h for h in health}
        self.assertTrue(by_path[".github/workflows/pr-governance.yml"]["broken"])
        self.assertEqual(by_path[".github/workflows/pr-governance.yml"]["consecutive_failures"], 2)
        self.assertFalse(by_path[".github/workflows/ci.yml"]["broken"])
        self.assertTrue(by_path[".github/workflows/national-z3-replay.yml"]["broken"])
        self.assertEqual(by_path[".github/workflows/national-z3-replay.yml"]["consecutive_failures"], 1)

        # Once a newer pull_request_target run succeeds (runs main workflow), recovery must clear broken=True.
        recovered = [
            {
                "path": ".github/workflows/pr-governance.yml",
                "name": "PR Governance",
                "runs": [
                    {"status": "completed", "conclusion": "success", "event": "pull_request_target", "head_branch": "feat/any-pr", "created_at": "2026-12-23T21:37:00Z"},
                    {"status": "completed", "conclusion": "startup_failure", "event": "pull_request_target", "head_branch": "feat/old", "created_at": "2026-12-23T21:29:00Z"},
                ],
            }
        ]
        rec_health = rse.analyze_workflow_health(recovered)
        self.assertFalse(rec_health[0]["broken"])
        self.assertEqual(rec_health[0]["consecutive_failures"], 0)

    def test_build_agent_evolution_queue_prioritizes_and_embeds_parseable_json(self) -> None:
        analysis = {
            "generated_at": NOW.isoformat(),
            "open_total": 10,
            "open_ready": 8,
            "open_drafts": 2,
            "bot_thread_deadlocks": [{"number": 401, "author": "a", "outdated_bot_thread_ids": ["T1"]}],
            "stale_cr_deadlocks": [{"number": 402, "author": "b", "stale_crs": [{"reviewer": "r", "old_sha": "abc"}]}],
            "multi_round_prs": [{"number": 403, "author": "c", "cr_rounds": 3, "circuit_breaker": True, "title": "stuck"}],
            "conflict_hotspots": [{"path": "docs/README.md", "conflict_prs": 3, "pr_numbers": [404, 405, 406]}],
            "draft_lifecycle": {"active_or_reserved": [], "relay_eligible": [], "stale_warn_eligible": [{"number": 407}], "stale_close_eligible": []},
        }
        pulse = {
            "available": True,
            "transition_windows": [
                {"path": "scripts/verification/semantics_conformance_transition.json", "expires_on": "2026-12-20", "days_left": -3, "expired": True, "pr_count": 25},
                {"path": "scripts/verification/normverify_transition.json", "expires_on": "2026-12-25", "days_left": 2, "expired": False, "pr_count": 10},
            ],
            "subtraction_candidates": {
                "skills_near_cap": [{"path": ".agents/skills/demo/SKILL.md", "lines": 152}],
                "large_scripts": [{"path": "scripts/giant.py", "lines": 2500}],
            },
        }
        wf_health = [
            {"path": ".github/workflows/pr-governance.yml", "name": "PR Governance", "broken": True, "latest_conclusion": "startup_failure", "latest_at": "2026-12-23T10:00", "consecutive_failures": 3, "latest_url": ""}
        ]
        clusters = [
            {"cluster": "作者审稿对等与一次收敛", "is_emerging": False, "pr_count": 3, "suggestion_count": 3, "pr_numbers": [1, 2, 3], "promote_to_infra_pr": True, "samples": [{"pr": 1, "author": "r", "state": "OPEN", "text": "预检漏检某项"}]},
            {"cluster": rse.EMERGING_CLUSTER, "is_emerging": True, "pr_count": 1, "suggestion_count": 1, "pr_numbers": [4], "promote_to_infra_pr": False, "samples": [{"pr": 4, "author": "r", "state": "MERGED", "text": "新创意方向"}]},
        ]
        comm = {
            "open_issues_total": 5,
            "unresponded_issues": [{"number": 900, "author": "u", "age_days": 4.0, "title": "无人回复"}],
            "open_discussions_total": 2,
            "unanswered_discussions": [{"number": 88, "title": "讨论"}],
            "active_discussions": [{"number": 88, "title": "讨论", "category": "Ideas", "comment_count": 0}],
            "radar_proposals": [],
        }

        queue = rse.build_agent_evolution_queue(
            analysis, clusters, repo_pulse=pulse, community=comm, workflow_health=wf_health
        )
        ids = [t["id"] for t in queue]
        self.assertEqual(queue[0]["priority"], "P0")
        self.assertEqual(queue[1]["priority"], "P0")
        self.assertIn("P0-WF-pr-governance", ids)
        self.assertIn("P0-DEBT-semantics_conformance", ids)
        self.assertIn("P1-BOT-DEADLOCK", ids)
        self.assertIn("P1-STALE-CR", ids)
        self.assertIn("P1-CIRCUIT-BREAKER", ids)
        self.assertIn("P1-HOTSPOT-1", ids)
        # Loose keyword prose clusters must NO LONGER inflate into noisy P1-EVOL-* tasks.
        self.assertNotIn("P1-EVOL-1", ids)
        self.assertIn("P2-EXPIRING-normverify", ids)
        self.assertIn("P2-SKILL-CAP", ids)
        self.assertIn("P2-SCRIPT-SUBTRACT", ids)

        md = rse.render_radar_markdown(
            analysis, clusters, repo_pulse=pulse, community=comm, workflow_health=wf_health, queue=queue
        )
        self.assertIn(rse.QUEUE_JSON_START, md)
        self.assertIn(rse.QUEUE_JSON_END, md)
        start = md.index(rse.QUEUE_JSON_START) + len(rse.QUEUE_JSON_START)
        end = md.index(rse.QUEUE_JSON_END)
        fenced = md[start:end].strip()
        raw_json = fenced.removeprefix("```json").removesuffix("```").strip()
        parsed = json.loads(raw_json)
        self.assertEqual([t["id"] for t in parsed], ids)

        compact = rse.render_agent_queue_markdown(queue, generated_at=NOW.isoformat(), offline=False)
        self.assertIn("P0-WF-pr-governance", compact)

    def test_agent_queue_offline_cli_runs_without_github_calls(self) -> None:
        import io
        from contextlib import redirect_stdout

        buf = io.StringIO()
        with patch.object(rse, "_gh_graphql", side_effect=AssertionError("must not call GitHub")):
            with redirect_stdout(buf):
                rc = rse.main(["--agent-queue", "--offline", "--format", "json", "--repo-root", str(ROOT)])
        self.assertEqual(rc, 0)
        payload = json.loads(buf.getvalue())
        self.assertTrue(payload["offline"])
        self.assertIsInstance(payload["tasks"], list)

    def test_write_agent_queue_snapshot_and_cached_fast_read(self) -> None:
        import io
        from contextlib import redirect_stdout

        tasks = [
            {
                "id": "P1-HOTSPOT-1",
                "priority": "P1",
                "category": "conflict_hotspot",
                "target": "`CnLaw.lean`",
                "fact": "2 conflicting PRs",
                "acceptance": "isolate hotspot",
                "action_hint": "fix",
            }
        ]
        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "pub"
            paths = rse.write_agent_queue_snapshot(
                out,
                tasks,
                generated_at=NOW.isoformat(),
                analysis={"open_total": 10, "open_ready": 8, "open_drafts": 2},
                workflow_health=[{"path": ".github/workflows/ci.yml", "broken": False}],
            )
            data = json.loads(Path(paths["queue_json"]).read_text(encoding="utf-8"))
            self.assertEqual(data["counts"], {"total": 1, "P0": 0, "P1": 1, "P2": 0})
            self.assertEqual(data["branch"], "agent-queue")
            self.assertIn("P1-HOTSPOT-1", Path(paths["queue_md"]).read_text(encoding="utf-8"))
            self.assertIn("queue.json", Path(paths["readme"]).read_text(encoding="utf-8"))

            # Cached --agent-queue must NOT call GraphQL when agent-queue branch snapshot is available.
            buf = io.StringIO()
            with (
                patch.object(rse, "fetch_cached_agent_queue", return_value=data),
                patch.object(rse, "_gh_graphql", side_effect=AssertionError("must use cached queue")),
            ):
                with redirect_stdout(buf):
                    rc = rse.main(["--agent-queue", "--format", "json"])
            self.assertEqual(rc, 0)
            self.assertEqual(json.loads(buf.getvalue())["tasks"][0]["id"], "P1-HOTSPOT-1")

    def test_ci_telemetry_rework_rate_and_semantics_conversion(self) -> None:
        # Lightweight docs-only runs (<90s) must be ignored; full runs flag slow & imbalanced.
        runs = [
            {
                "id": 1,
                "jobs": [
                    {"name": "verify", "conclusion": "success", "started_at": "2026-12-23T01:00:00Z", "completed_at": "2026-12-23T01:00:40Z"},
                    {"name": "verify-national", "conclusion": "success", "started_at": "2026-12-23T01:00:00Z", "completed_at": "2026-12-23T01:00:35Z"},
                ],
            },
            {
                "id": 2,
                "jobs": [
                    {"name": "verify", "conclusion": "success", "started_at": "2026-12-23T02:00:00Z", "completed_at": "2026-12-23T02:08:30Z"},
                    {"name": "verify-national", "conclusion": "success", "started_at": "2026-12-23T02:00:00Z", "completed_at": "2026-12-23T02:03:40Z"},
                ],
            },
            {
                "id": 3,
                "jobs": [
                    {"name": "verify", "conclusion": "success", "started_at": "2026-12-23T03:00:00Z", "completed_at": "2026-12-23T03:07:00Z"},
                    {"name": "verify-national", "conclusion": "success", "started_at": "2026-12-23T03:00:00Z", "completed_at": "2026-12-23T03:04:00Z"},
                ],
            },
        ]
        ci_tel = rse.analyze_ci_telemetry(runs)
        self.assertEqual(ci_tel["sample_count"], 2)
        self.assertEqual(ci_tel["verify_median_s"], 465)
        self.assertEqual(ci_tel["verify_national_median_s"], 230)
        self.assertTrue(ci_tel["slow"])
        self.assertTrue(ci_tel["imbalanced"])
        self.assertEqual(ci_tel["slower_lane"], "verify")

        # Healthy fast balanced runs clear both flags.
        fast_runs = [
            {
                "id": 4,
                "jobs": [
                    {"name": "verify", "conclusion": "success", "started_at": "2026-12-23T04:00:00Z", "completed_at": "2026-12-23T04:04:20Z"},
                    {"name": "verify-national", "conclusion": "success", "started_at": "2026-12-23T04:00:00Z", "completed_at": "2026-12-23T04:04:45Z"},
                ],
            }
        ]
        fast_tel = rse.analyze_ci_telemetry(fast_runs)
        self.assertFalse(fast_tel["slow"])
        self.assertFalse(fast_tel["imbalanced"])

        # Rework telemetry ignores unreviewed bot sync PRs and catches DISMISSED / VERDICT: CHANGES_REQUIRED (#2745 replay).
        pr_2745_replay = {
            "number": 2745,
            "author": "contrib",
            "reviews": [
                {"author": "rev1", "state": "DISMISSED", "body": "### 独立 PR 审查\n**VERDICT: CHANGES_REQUIRED**"},
                {"author": "rev2", "state": "DISMISSED", "body": "旧版存在法源缺口"},
                {"author": "rev3", "state": "COMMENTED", "body": "### 独立 PR 审查\n**VERDICT: CHANGES_REQUIRED**"},
                {"author": "rev4", "state": "APPROVED", "body": "### 独立 PR 审查\n**VERDICT: CONVERGED**"},
            ],
            "comments": [],
        }
        self.assertTrue(rse.has_rework_evidence(pr_2745_replay))
        single_2745 = rse.analyze_review_cohort_telemetry([pr_2745_replay])
        self.assertEqual(single_2745["merged_had_rework"], 1)
        self.assertEqual(single_2745["merged_zero_rework"], 0)
        self.assertEqual(single_2745["one_shot_rate"], 0.0)

        merged_prs = [
            {"number": 1, "reviews": []},  # bot sync without review -> ignored
            {"number": 2, "reviews": [{"author": "r", "state": "APPROVED", "body": "**VERDICT: CONVERGED**"}]},
            {"number": 3, "reviews": [{"author": "r", "state": "APPROVED", "body": "**VERDICT: CONVERGED**"}]},
            pr_2745_replay,
        ]
        open_prs_cohort = [
            {"number": 4, "isDraft": False, "author": "a", "reviews": [{"author": "r", "state": "CHANGES_REQUESTED", "body": ""}]},
            {"number": 5, "isDraft": True, "author": "b", "reviews": [{"author": "r", "state": "CHANGES_REQUESTED", "body": ""}]},
        ]
        closed_prs_cohort = [
            {"number": 6, "author": "c", "reviews": [{"author": "r", "state": "CHANGES_REQUESTED", "body": ""}]},
        ]
        rw = rse.analyze_review_cohort_telemetry(merged_prs, open_prs=open_prs_cohort, closed_prs=closed_prs_cohort)
        self.assertEqual(rw["cohort_total"], 5)
        self.assertEqual(rw["merged_zero_rework"], 2)
        self.assertEqual(rw["merged_had_rework"], 1)
        self.assertEqual(rw["open_in_rework"], 1)
        self.assertEqual(rw["closed_unmerged_reviewed"], 1)
        self.assertAlmostEqual(rw["one_shot_rate"], 0.4)
        self.assertTrue(rw["rework_high"])

        # Live repo pulse computes semantics_conversion without GitHub calls.
        pulse = rse.collect_repo_evolution_pulse(ROOT, now_utc=NOW)
        sc = pulse.get("semantics_conversion") or {}
        self.assertGreater(sc.get("semantics_laws", 0), 0)
        self.assertGreater(sc.get("registered_laws", 0), 0)

    def test_freshness_window_fail_closed_trust_and_durable_followups_lifecycle(self) -> None:
        prs = [
            {
                "number": 700,
                "state": "OPEN",
                "reviews": [
                    {
                        "author": "old-rev",
                        "authorAssociation": "MEMBER",
                        "submittedAt": _iso_days_ago(30),
                        "body": "**流程改进建议**\n- scripts/old.py | 30天前的陈旧评论不应再滞留时间窗 | 应被时间窗淘汰\n",
                    }
                ],
                "comments": [],
            },
            {
                "number": 701,
                "state": "MERGED",
                "reviews": [
                    {
                        "author": "trusted-rev",
                        "authorAssociation": "COLLABORATOR",
                        "submittedAt": _iso_days_ago(1),
                        "body": (
                            "**非阻塞后继增强**\n"
                            "- [后继增强] cn_08_001#86 | 接续建模撤销假释与数罪并罚衔接 | 新增全称定理与边界反例并通过 NormVerify\n\n"
                            "**仓库自进化建议**\n"
                            "- [基建进化] scripts/verification/run_ci_workers.py | core 车道漏预热 tests/semantics 浪费 185s | 预热传递依赖且全量单测绿灯\n"
                        ),
                    },
                    # Fail-closed negative 1: empty authorAssociation MUST be rejected.
                    {
                        "author": "ghost",
                        "authorAssociation": "",
                        "submittedAt": _iso_days_ago(0.5),
                        "body": "**仓库自进化建议**\n- scripts/evil.py | empty association fail-open probe | must reject\n",
                    },
                    # Fail-closed negative 2: trusted author with unparseable timestamp MUST be rejected.
                    {
                        "author": "trusted-rev",
                        "authorAssociation": "MEMBER",
                        "submittedAt": "not-a-timestamp",
                        "body": "**仓库自进化建议**\n- scripts/badts.py | invalid timestamp fail-open probe | must reject\n",
                    },
                ],
                "comments": [
                    # Fail-closed negative 3: untrusted external user MUST be rejected.
                    {
                        "author": "external-user",
                        "authorAssociation": "NONE",
                        "createdAt": _iso_days_ago(0.5),
                        "body": "**仓库自进化建议**\n- .github/workflows/ci.yml | untrusted external injection | must be ignored\n",
                    }
                ],
            },
            {
                "number": 702,
                "state": "MERGED",
                "reviews": [
                    {
                        "author": "other-maint",
                        "authorAssociation": "OWNER",
                        "submittedAt": _iso_days_ago(0.2),
                        "body": (
                            "**非阻塞后继增强**\n"
                            "- [后继增强] cn_08_001#86 | 接续建模撤销假释与数罪并罚衔接 | 新增全称定理与边界反例并通过 NormVerify\n"
                        ),
                    }
                ],
                "comments": [],
            },
        ]
        fresh = rse.harvest_micro_rsi_from_prs(prs, now_utc=NOW, max_age_days=14.0)
        self.assertTrue(all(it.pr_number in {701, 702} for it in fresh))

        specs = rse.select_structured_pr_discoveries(fresh, now_utc=NOW, max_age_days=7.0)
        self.assertTrue(all(s["target"] not in {"scripts/evil.py", "scripts/badts.py", ".github/workflows/ci.yml"} for s in specs))

        # Durable follow-ups: fail-closed trust/ts, cross-PR dedup, persistence across empty refresh, explicit close.
        harvested = rse.harvest_durable_followups(prs)
        self.assertEqual(len(harvested), 2)
        law_fup = next(x for x in harvested if x["kind"] == "law_followup")
        infra_fup = next(x for x in harvested if x["kind"] == "infra_evolution")
        self.assertEqual(law_fup["law_id"], "cn_08_001")
        self.assertEqual(law_fup["article"], "86")
        self.assertEqual(law_fup["source_prs"], [701, 702])

        # Persists even when subsequent refresh scans zero new PRs; unmerged OPEN PR cannot resolve it.
        open_fake_resolve = rse.extract_followup_closures([
            {"number": 799, "state": "OPEN", "title": "wip", "body": f"Resolves-Followup: {law_fup['id']}", "reviews": [], "comments": []}
        ])
        still_open = rse.merge_durable_followups(harvested, [], open_fake_resolve, generated_at=NOW.isoformat())
        self.assertEqual(sum(1 for x in still_open if x["status"] == "open"), 2)

        # Merged PR body Resolves-Followup resolves law_fup; trusted Dismiss-Followup dismisses infra_fup.
        real_closures = rse.extract_followup_closures([
            {"number": 800, "state": "MERGED", "title": "feat", "body": f"Resolves-Followup: {law_fup['id']}", "reviews": [], "comments": []},
            {
                "number": 801,
                "state": "OPEN",
                "title": "note",
                "body": "",
                "reviews": [],
                "comments": [{"author": "m", "authorAssociation": "MEMBER", "body": f"Dismiss-Followup: {infra_fup['id']} already handled by #3702"}],
            },
        ])
        closed_state = rse.merge_durable_followups(still_open, [], real_closures, generated_at=NOW.isoformat())
        by_id = {x["id"]: x for x in closed_state}
        self.assertEqual(by_id[law_fup["id"]]["status"], "resolved")
        self.assertEqual(by_id[infra_fup["id"]]["status"], "dismissed")

        # Hotspot wording must NOT falsely claim causation on co-modified files.
        an_hs = rse.analyze_collaboration_friction([
            _base_ready_pr(910, mergeable="CONFLICTING", files=["CnLaw.lean", "docs/innocent.md"]),
            _base_ready_pr(911, mergeable="CONFLICTING", files=["CnLaw.lean", "docs/innocent.md"]),
        ], now_utc=NOW)
        self.assertEqual(an_hs["conflict_hotspots"][0]["path"], "CnLaw.lean")
        self.assertTrue(an_hs["conflict_hotspots"][0]["shared_file_candidate"])
        self.assertFalse(an_hs["conflict_hotspots"][1]["shared_file_candidate"])
        q_hs = rse.build_agent_evolution_queue(an_hs, [], durable_followups=still_open)
        hs_task = next(t for t in q_hs if t["id"] == "P1-HOTSPOT-1")
        self.assertIn("相关性观察", hs_task["fact"])
        self.assertNotIn("导致", hs_task["fact"])
        self.assertIn(f"P1-FOLLOWUP-{infra_fup['id']}", [t["id"] for t in q_hs])

        # Durable followups snapshot + lookup integration with contribution_brief & article_dedup_index.
        with tempfile.TemporaryDirectory() as td:
            paths = rse.write_agent_queue_snapshot(
                Path(td) / "pub",
                q_hs,
                generated_at=NOW.isoformat(),
                analysis=an_hs,
                durable_followups=still_open,
            )
            fup_json = Path(paths["followups_json"])
            fup_data = json.loads(fup_json.read_text(encoding="utf-8"))
            self.assertEqual(fup_data["open_count"], 2)
            self.assertIn("cn_08_001", fup_data["open_by_law"])
            self.assertIn(law_fup["id"], Path(paths["followups_md"]).read_text(encoding="utf-8"))
            found = rse.lookup_open_law_followups(rse.load_followups_file(fup_json), "cn_08_001", "86")
            self.assertEqual([x["id"] for x in found], [law_fup["id"]])
            cb_out = subprocess.check_output(
                [sys.executable, str(ROOT / "scripts" / "contribution_brief.py"), "--law-id", "cn_08_001", "--article", "86", "--followups-file", str(fup_json), "--json"],
                text=True,
                encoding="utf-8",
                cwd=str(ROOT),
            )
            cb_data = json.loads(cb_out)
            self.assertEqual([x["id"] for x in cb_data.get("pending_followups") or []], [law_fup["id"]])
            dedup_out = subprocess.check_output(
                [sys.executable, str(ROOT / "scripts" / "article_dedup_index.py"), "--lookup", "cn_08_001", "86", "--followups-file", str(fup_json), "--json"],
                text=True,
                encoding="utf-8",
                cwd=str(ROOT),
            )
            dedup_data = json.loads(dedup_out)
            self.assertEqual([x["id"] for x in dedup_data.get("pending_followups") or []], [law_fup["id"]])

        comm = rse.analyze_community_ecosystem(
            {
                "issues_total": 6,
                "issues": [
                    {"number": 801, "title": "[Agent Discovery] 清理无效工作流字段", "body": "", "createdAt": _iso_days_ago(1), "author": "m1", "labels": ["kind:infra"], "commentCount": 0},
                    {"number": 802, "title": "[技术故障] CRLF 绕过约定", "body": "", "createdAt": _iso_days_ago(2), "author": "m2", "labels": ["kind:bug", "kind:infra"], "commentCount": 1},
                    {"number": 803, "title": "[Agent Discovery] 已被开放 PR 认领修复", "body": "", "createdAt": _iso_days_ago(1), "author": "m3", "labels": ["kind:infra"], "commentCount": 0},
                    {"number": 804, "title": "[Agent Discovery] 需人类拍板", "body": "", "createdAt": _iso_days_ago(1), "author": "m4", "labels": ["kind:infra", "needs-decision"], "commentCount": 0},
                    {"number": 805, "title": "[跟踪] 长期观察汇总", "body": "", "createdAt": _iso_days_ago(1), "author": "m5", "labels": ["kind:infra"], "commentCount": 2},
                    {"number": 806, "title": "[Agent Discovery] 无可信标签不可入池", "body": "", "createdAt": _iso_days_ago(1), "author": "ext", "labels": ["kind:question"], "commentCount": 0},
                ],
                "discussions": [],
            },
            now_utc=NOW,
            open_prs=[
                {"number": 950, "isDraft": False, "title": "fix: resolve #803", "body": "Closes #803"},
                {"number": 951, "isDraft": True, "title": "wip: draft for #802", "body": "Mentions #802"},
            ],
        )
        self.assertEqual([i["number"] for i in comm["discovery_issues"]], [802, 801])

    def test_closed_followups_never_redispatch_and_legacy_untagged_still_works(self) -> None:
        prs = [
            {
                "number": 701,
                "state": "MERGED",
                "reviews": [
                    {
                        "author": "trusted-rev",
                        "authorAssociation": "MEMBER",
                        "submittedAt": _iso_days_ago(1),
                        "body": (
                            "**仓库自进化建议**\n"
                            "- [基建进化] scripts/foo.py | 复现单次抖动现象 | 补齐回归单测并全绿\n"
                        ),
                    }
                ],
                "comments": [],
            },
            {
                "number": 709,
                "state": "MERGED",
                "reviews": [
                    {
                        "author": "trusted-rev",
                        "authorAssociation": "MEMBER",
                        "submittedAt": _iso_days_ago(1),
                        "body": (
                            "**流程改进建议**\n"
                            "- scripts/legacy_untagged.py | 旧格式未标签三段式建议仍应保留兼容 | 7天窗口内正常派单\n"
                        ),
                    }
                ],
                "comments": [],
            },
        ]
        suggestions = rse.harvest_micro_rsi_from_prs(prs, now_utc=NOW, max_age_days=5.0)
        specs = rse.select_structured_pr_discoveries(suggestions, now_utc=NOW, max_age_days=5.0)
        # Tagged `[基建进化]` item must NOT enter legacy structured_specs; untagged #709 still does.
        self.assertEqual([s["pr"] for s in specs], [709])

        harvested = rse.harvest_durable_followups(prs)
        self.assertEqual(len(harvested), 1)
        fid = harvested[0]["id"]
        an = rse.analyze_collaboration_friction([], now_utc=NOW)

        # Open state: emits P1-FOLLOWUP-<fid> + P1-SPEC-PR709 (no duplicate P1-SPEC-PR701).
        open_state = rse.merge_durable_followups([], harvested, {}, generated_at=NOW.isoformat())
        q_open = rse.build_agent_evolution_queue(an, [], structured_specs=specs, durable_followups=open_state)
        open_ids = [t["id"] for t in q_open]
        self.assertIn(f"P1-FOLLOWUP-{fid}", open_ids)
        self.assertNotIn("P1-SPEC-PR701", open_ids)
        self.assertIn("P1-SPEC-PR709", open_ids)

        # Resolved, dismissed, and superseded states: NEVER re-dispatched as P1-FOLLOWUP or P1-SPEC-PR701,
        # even if an untagged duplicate with identical (target, goal) appeared on another PR.
        dup_spec = [*specs, {"pr": 710, "state": "MERGED", "target": "scripts/foo.py", "fact": "复现单次抖动现象", "acceptance": "补齐回归单测并全绿"}]
        for directive, expected_status in (
            (f"Resolves-Followup: {fid}", "resolved"),
            (f"Dismiss-Followup: {fid} obsolete", "dismissed"),
            (f"Supersede-Followup: {fid} replaced by #3717", "superseded"),
        ):
            closure_prs = [
                {
                    "number": 810,
                    "state": "MERGED",
                    "title": "close",
                    "body": directive if expected_status == "resolved" else "",
                    "reviews": [],
                    "comments": (
                        []
                        if expected_status == "resolved"
                        else [{"author": "m", "authorAssociation": "OWNER", "body": directive}]
                    ),
                }
            ]
            closures = rse.extract_followup_closures(closure_prs)
            closed_fups = rse.merge_durable_followups(open_state, harvested, closures, generated_at=NOW.isoformat())
            self.assertEqual(closed_fups[0]["status"], expected_status)
            q_closed = rse.build_agent_evolution_queue(an, [], structured_specs=dup_spec, durable_followups=closed_fups)
            closed_ids = [t["id"] for t in q_closed]
            self.assertNotIn(f"P1-FOLLOWUP-{fid}", closed_ids)
            self.assertNotIn("P1-SPEC-PR701", closed_ids)
            self.assertNotIn("P1-SPEC-PR710", closed_ids)
            self.assertIn("P1-SPEC-PR709", closed_ids)

    def test_git_cas_publish_bootstrap_corrupt_abort_and_interleaved_merge(self) -> None:
        import io
        import urllib.error

        def _make_item(target: str, goal: str, pr_num: int) -> dict[str, object]:
            return {
                "id": rse._followup_id("infra_evolution", target, goal),
                "kind": "infra_evolution",
                "status": "open",
                "target": target,
                "law_id": None,
                "article": None,
                "goal": goal,
                "acceptance": "单测全绿",
                "source_prs": [pr_num],
                "authors": ["maint"],
                "created_at": NOW.isoformat(),
                "updated_at": NOW.isoformat(),
            }

        item_a = _make_item("scripts/a.py", "保留历史项 A", 601)
        item_b = _make_item("scripts/b.py", "并发新增项 B", 602)
        item_c = _make_item("scripts/c.py", "本轮新增项 C", 603)
        an = rse.analyze_collaboration_friction([], now_utc=NOW)

        with tempfile.TemporaryDirectory() as td:
            root_tmp = Path(td)
            # 1. Strict file & HTTP readback fail-closed checks
            missing_file = root_tmp / "missing.json"
            with self.assertRaises(FileNotFoundError):
                rse.load_followups_file(missing_file, strict=True)
            corrupt_file = root_tmp / "corrupt.json"
            corrupt_file.write_text("{not-valid-json", encoding="utf-8")
            with self.assertRaises(ValueError):
                rse.load_followups_file(corrupt_file, strict=True)

            http_404 = urllib.error.HTTPError("https://example/followups.json", 404, "Not Found", {}, io.BytesIO(b""))
            with patch("urllib.request.urlopen", side_effect=http_404):
                self.assertEqual(rse.fetch_cached_followups(strict=True), [])
            http_500 = urllib.error.HTTPError("https://example/followups.json", 500, "Server Error", {}, io.BytesIO(b""))
            with patch("urllib.request.urlopen", side_effect=http_500):
                with self.assertRaises(RuntimeError):
                    rse.fetch_cached_followups(strict=True)
            with patch("urllib.request.urlopen", side_effect=urllib.error.URLError("DNS timeout")):
                with self.assertRaises(RuntimeError):
                    rse.fetch_cached_followups(strict=True)

            # 2. First-time bootstrap onto an empty bare Git repo
            bare = root_tmp / "remote.git"
            subprocess.run(["git", "init", "--bare", "-q", str(bare)], check=True)

            def _builder_for(new_items: list[dict[str, object]]):
                def _build(prior: list[dict[str, object]], snap_dir: Path) -> list[dict[str, object]]:
                    merged = rse.merge_durable_followups(prior, new_items, {}, generated_at=NOW.isoformat())
                    q = rse.build_agent_evolution_queue(an, [], durable_followups=merged)
                    rse.write_agent_queue_snapshot(
                        snap_dir, q, generated_at=NOW.isoformat(), analysis=an, durable_followups=merged
                    )
                    return merged
                return _build

            boot = rse.publish_agent_queue_to_git(str(bare), build_for_prior=_builder_for([item_a]))
            self.assertTrue(boot["pushed"])
            self.assertIsNone(boot["prior_oid"])
            oid_1 = boot["new_oid"]
            oid_read, items_read = rse.read_git_branch_followups(str(bare))
            self.assertEqual(oid_read, oid_1)
            self.assertEqual([x["id"] for x in items_read], [item_a["id"]])

            # 3. Subsequent refresh with ZERO newly harvested items preserves item_a across time windows
            keep = rse.publish_agent_queue_to_git(str(bare), build_for_prior=_builder_for([]))
            oid_keep = keep["new_oid"]
            _, kept_items = rse.read_git_branch_followups(str(bare))
            self.assertEqual([x["id"] for x in kept_items], [item_a["id"]])

            # 4. Corrupt remote followups.json MUST abort fail-closed without overwriting remote HEAD
            bad_repo = root_tmp / "bad_push"
            bad_repo.mkdir()
            subprocess.run(["git", "-C", str(bad_repo), "init", "-q"], check=True)
            subprocess.run(["git", "-C", str(bad_repo), "config", "user.name", "t"], check=True)
            subprocess.run(["git", "-C", str(bad_repo), "config", "user.email", "t@example.com"], check=True)
            subprocess.run(["git", "-C", str(bad_repo), "checkout", "--orphan", "agent-queue", "-q"], check=True)
            (bad_repo / "followups.json").write_text("{corrupt", encoding="utf-8")
            subprocess.run(["git", "-C", str(bad_repo), "add", "--", "followups.json"], check=True)
            subprocess.run(["git", "-C", str(bad_repo), "commit", "-q", "-m", "corrupt"], check=True)
            subprocess.run(
                ["git", "-C", str(bad_repo), "push", "--force", str(bare), "HEAD:refs/heads/agent-queue"],
                check=True,
                capture_output=True,
            )
            corrupt_oid = subprocess.check_output(
                ["git", "--git-dir", str(bare), "rev-parse", "refs/heads/agent-queue"], text=True
            ).strip()
            with self.assertRaises(ValueError):
                rse.publish_agent_queue_to_git(str(bare), build_for_prior=_builder_for([item_b]))
            after_abort_oid = subprocess.check_output(
                ["git", "--git-dir", str(bare), "rev-parse", "refs/heads/agent-queue"], text=True
            ).strip()
            self.assertEqual(after_abort_oid, corrupt_oid)

            # Restore valid oid_keep ([item_a]) and test interleaved concurrent publisher race:
            # Publisher 1 advances remote to [item_a, item_b] AFTER Publisher 2 read stale (oid_keep, [item_a]).
            subprocess.run(
                ["git", "--git-dir", str(bare), "update-ref", "refs/heads/agent-queue", oid_keep],
                check=True,
            )
            pub1 = rse.publish_agent_queue_to_git(str(bare), build_for_prior=_builder_for([item_b]))
            oid_after_pub1 = pub1["new_oid"]
            self.assertNotEqual(oid_after_pub1, oid_keep)

            calls = {"n": 0}

            def _stale_first_reader(remote_url: str, *, branch: str = rse.AGENT_QUEUE_BRANCH, extraheader: str | None = None):
                calls["n"] += 1
                if calls["n"] == 1:
                    return (oid_keep, [dict(item_a)])
                return rse.read_git_branch_followups(remote_url, branch=branch, extraheader=extraheader)

            pub2 = rse.publish_agent_queue_to_git(
                str(bare),
                build_for_prior=_builder_for([item_c]),
                read_fn=_stale_first_reader,
            )
            self.assertEqual(pub2["attempts"], 2)
            _, final_items = rse.read_git_branch_followups(str(bare))
            self.assertEqual(
                {x["id"] for x in final_items},
                {item_a["id"], item_b["id"], item_c["id"]},
            )

    def test_governance_bot_health_detects_silent_degradation_and_clears_when_healthy(self) -> None:
        noisy_lines = "\n".join(f"- #{2000 + i}：同一部法律 《刑法》" for i in range(9))
        degraded_body = (
            f"{rse.DUPLICATE_BOT_MARKER}\n### 跨 PR 撞题检查\n\n"
            f"{noisy_lines}\n\n"
            "注意：本次重叠检索未完整完成，以上为已发现的部分结果。\n"
        )
        open_prs = [
            {
                "number": 3900 + i,
                "isDraft": False,
                "author": "alice",
                "title": f"feat(criminal): 核验刑法第{250 + i}条",
                "lastCommitAt": "2026-12-25T20:00:00Z",
                "comments": [
                    {
                        "author": "github-actions",
                        "createdAt": "2026-12-25T18:00:00Z",
                        "updatedAt": "2026-12-25T18:00:00Z",
                        "body": degraded_body,
                    }
                ],
            }
            for i in range(5)
        ]
        health = rse.analyze_governance_bot_health(open_prs, open_set_complete=True)
        self.assertTrue(health["degraded"])
        self.assertTrue(health["incomplete_degraded"])
        self.assertTrue(health["stale_frozen_degraded"])
        self.assertTrue(health["noise_degraded"])
        self.assertEqual(health["comments_sampled"], 5)
        self.assertEqual(health["incomplete_ratio"], 1.0)
        self.assertEqual(len(health["stale_ref_prs"]), 5)
        self.assertEqual(health["median_matches"], 9.0)

        # Fail-closed stale check when open_set_complete=False: unknown PRs are NOT
        # flagged as stale unless explicitly present in merged_prs/closed_prs.
        health_partial = rse.analyze_governance_bot_health(
            open_prs, merged_prs=[{"number": 2000, "comments": []}], open_set_complete=False
        )
        self.assertEqual(health_partial["stale_ref_count"], 5)
        health_partial_none = rse.analyze_governance_bot_health(open_prs, open_set_complete=False)
        self.assertEqual(health_partial_none["stale_ref_count"], 0)
        self.assertFalse(health_partial_none["stale_frozen_degraded"])

        # Reopened PR present in both open_prs and closed_prs must NOT be flagged stale.
        reopened_open = [
            {
                "number": 5000,
                "lastCommitAt": "2026-12-25T20:00:00Z",
                "comments": [
                    {
                        "author": "github-actions",
                        "updatedAt": "2026-12-25T18:00:00Z",
                        "body": f"{rse.DUPLICATE_BOT_MARKER}\n\n- #5001：同路径\n",
                    }
                ],
            },
            {"number": 5001, "comments": []},
        ]
        reopened_h = rse.analyze_governance_bot_health(
            reopened_open, closed_prs=[{"number": 5001, "comments": []}], open_set_complete=True
        )
        self.assertEqual(reopened_h["stale_ref_count"], 0)

        # Normal event-driven peer merge (no new push on waiting open PRs, complete comments)
        # must NOT falsely trigger stale_frozen_degraded.
        waiting_after_peer_merge = [
            {
                "number": 7001 + i,
                "lastCommitAt": "2026-12-25T18:00:00Z",
                "comments": [
                    {
                        "author": "github-actions",
                        "createdAt": "2026-12-25T18:01:00Z",
                        "updatedAt": "2026-12-25T18:01:00Z",
                        "body": f"{rse.DUPLICATE_BOT_MARKER}\n\n- #7000：同路径修改 1 个文件\n",
                    }
                ],
            }
            for i in range(4)
        ]
        peer_merge_h = rse.analyze_governance_bot_health(
            waiting_after_peer_merge,
            merged_prs=[{"number": 7000, "comments": []}],
            open_set_complete=True,
        )
        self.assertFalse(peer_merge_h["stale_frozen_degraded"])
        self.assertFalse(peer_merge_h["degraded"])

        # Same PRs AFTER receiving a review-fix push BEFORE #7000 merged must NOT false-positive!
        pushed_before_peer_merge = [
            {**pr, "isDraft": False, "lastCommitAt": "2026-12-25T19:00:00Z"}
            for pr in waiting_after_peer_merge
        ]
        pre_merge_push_h = rse.analyze_governance_bot_health(
            pushed_before_peer_merge,
            merged_prs=[{"number": 7000, "mergedAt": "2026-12-25T20:00:00Z", "comments": []}],
            open_set_complete=True,
        )
        self.assertFalse(pre_merge_push_h["stale_frozen_degraded"])
        self.assertEqual(pre_merge_push_h["stale_ref_count"], 0)

        # Converted-to-Draft PR pushed AFTER peer merge must also NOT false-positive (workflow skips drafts).
        draft_pushed_after = [
            {**pr, "isDraft": True, "lastCommitAt": "2026-12-25T21:00:00Z"}
            for pr in waiting_after_peer_merge
        ]
        draft_after_h = rse.analyze_governance_bot_health(
            draft_pushed_after,
            merged_prs=[{"number": 7000, "mergedAt": "2026-12-25T20:00:00Z", "comments": []}],
            open_set_complete=True,
        )
        self.assertFalse(draft_after_h["stale_frozen_degraded"])

        # Non-draft PRs pushed strictly AFTER #7000 merged (+ grace) without refreshing -> confirmed frozen!
        pushed_without_refresh = [
            {**pr, "isDraft": False, "lastCommitAt": "2026-12-25T21:00:00Z"}
            for pr in waiting_after_peer_merge
        ]
        frozen_h = rse.analyze_governance_bot_health(
            pushed_without_refresh,
            merged_prs=[{"number": 7000, "mergedAt": "2026-12-25T20:00:00Z", "comments": []}],
            open_set_complete=True,
        )
        self.assertTrue(frozen_h["stale_frozen_degraded"])
        self.assertEqual(len(frozen_h["confirmed_frozen_prs"]), 4)
        self.assertTrue(frozen_h["degraded"])

        # Historical degraded merged/closed PRs MUST NOT lock P1-GOV-BOT-DEGRADED on
        # once live open PRs are healthy (and non-bot spoofing is ignored).
        healthy_open = [
            {
                "number": 4000 + i,
                "isDraft": False,
                "author": "bob",
                "title": "docs: update",
                "lastCommitAt": "2026-12-25T18:00:00Z",
                "comments": [
                    {"author": "spoof-user", "body": degraded_body},
                    {
                        "author": "github-actions[bot]",
                        "updatedAt": "2026-12-25T18:01:00Z",
                        "body": f"{rse.DUPLICATE_BOT_MARKER}\n### 跨 PR 撞题检查\n\n- #{4000 + ((i + 1) % 4)}：同路径修改 1 个文件\n",
                    },
                ],
            }
            for i in range(4)
        ]
        old_closed = [
            {"number": 1000 + i, "comments": [{"author": "github-actions", "body": degraded_body}]}
            for i in range(8)
        ]
        healthy = rse.analyze_governance_bot_health(
            healthy_open, merged_prs=old_closed[:4], closed_prs=old_closed[4:], open_set_complete=True
        )
        self.assertFalse(healthy["degraded"])
        self.assertEqual(healthy["comments_sampled"], 4)
        self.assertEqual(healthy["incomplete_count"], 0)
        self.assertEqual(healthy["median_matches"], 1.0)

        # Queue & telemetry rendering (both degraded and healthy states)
        an = rse.analyze_collaboration_friction([], now_utc=NOW)
        q_bad = rse.build_agent_evolution_queue(an, [], governance_bot_health=health)
        self.assertIn("P1-GOV-BOT-DEGRADED", [t["id"] for t in q_bad])
        md_bad = rse.render_agent_queue_markdown(
            q_bad, generated_at=NOW.isoformat(), telemetry=rse.build_macro_telemetry(governance_bot_health=health)
        )
        self.assertIn("静默降级", md_bad)
        q_ok = rse.build_agent_evolution_queue(an, [], governance_bot_health=healthy)
        self.assertNotIn("P1-GOV-BOT-DEGRADED", [t["id"] for t in q_ok])
        md_ok = rse.render_agent_queue_markdown(
            q_ok, generated_at=NOW.isoformat(), telemetry=rse.build_macro_telemetry(governance_bot_health=healthy)
        )
        self.assertIn("治理机器人产出**：正常", md_ok)

    def test_duplicate_sampling_reports_truncated_windows_even_without_visible_bot(self) -> None:
        comments = {"pageInfo": {"hasPreviousPage": True}, "nodes": [
            {"author": {"login": "human"}, "body": rse.DUPLICATE_BOT_MARKER},
        ]}
        response = {"data": {"repository": {"pullRequests": {
            "pageInfo": {"hasNextPage": False}, "nodes": [{"number": 10, "comments": comments}],
        }}}}
        with patch.object(rse, "_gh_graphql", return_value=response) as query:
            prs = rse.fetch_open_prs("owner/repo")
        self.assertTrue(prs[0]["commentsTruncated"])
        health = rse.analyze_governance_bot_health(prs + prs, open_set_complete=False)
        self.assertEqual(health["comments_sampled"], 0)
        self.assertFalse(health["degraded"])
        sample = health["sampling"]
        self.assertEqual(sample["comment_window"], query.call_args.args[1]["commentWindow"])
        self.assertIn("comments(last:$commentWindow)", query.call_args.args[0])
        self.assertEqual(sample["open_pr_count"], 1)
        self.assertEqual(sample["truncated_pr_count"], 1)
        self.assertEqual(sample["truncated_without_bot_count"], 1)
        md = rse.render_agent_queue_markdown(
            [], generated_at=NOW.isoformat(), telemetry=rse.build_macro_telemetry(governance_bot_health=health)
        )
        self.assertIn("最近 20 条评论", md)
        self.assertIn("1 个窗口被截断，其中 1 个未见撞题提示", md)
        self.assertIn("开放列表可能不全", md)
        self.assertNotIn("治理机器人产出**：正常", md)
        self.assertNotIn("0/0", md)

    def test_duplicate_sampling_separates_timestamp_coverage_from_frozen_decisions(self) -> None:
        def source(num: int, *refs: int, draft: bool = False) -> dict:
            return {
                "number": num, "isDraft": draft, "commentsTruncated": True,
                "lastCommitAt": "2026-12-25T22:00:00Z",
                "comments": [{
                    "author": "github-actions", "updatedAt": "2026-12-25T19:00:00Z",
                    "body": rse.DUPLICATE_BOT_MARKER + "".join(f"\n- #{r}：同路径" for r in refs),
                }],
            }

        # Reopened #3 is never closed. #21 closed after the last push, so it
        # counts toward timestamp coverage but cannot prove a frozen warning.
        prs = [source(1, 3, 20, 99), source(2, 21, 22), source(3, 99, draft=True)]
        merged = [{"number": 20, "mergedAt": "2026-12-25T20:00:00Z"}]
        closed = [{"number": 3}, {"number": 21, "closedAt": "2026-12-25T23:00:00Z"},
                  {"number": 22, "closedAt": "invalid"}]
        health = rse.analyze_governance_bot_health(prs, merged_prs=merged, closed_prs=closed)
        sample = health["sampling"]
        self.assertEqual(sample["closed_ref_count"], 5)
        self.assertEqual(sample["dated_ref_count"], 2)
        self.assertEqual(sample["truncated_without_bot_count"], 0)
        self.assertEqual(health["comments_sampled"], 3)
        self.assertEqual(health["confirmed_frozen_prs"], [1])
        self.assertEqual(health["stale_ref_prs"], [1, 2])
        self.assertEqual(health["stale_ref_count"], 2)
        self.assertEqual(health["stale_ratio"], 0.667)
        self.assertFalse(health["degraded"])
        md = rse.render_agent_queue_markdown(
            [], generated_at=NOW.isoformat(), telemetry=rse.build_macro_telemetry(governance_bot_health=health)
        )
        self.assertIn("已合入 1 个、已关闭 3 个", md)
        self.assertIn("5 条指向已结束 PR 的引用中，2 条有关闭时间", md)
        self.assertIn("疑似未更新的 PR 占 2/3", md)
        self.assertIn("确认 1 个，缺少关闭时间待核 1 个", md)
        partial = rse.analyze_governance_bot_health(
            prs, merged_prs=merged, closed_prs=closed, open_set_complete=False,
        )
        self.assertEqual(partial["sampling"]["closed_ref_count"], 3)
        self.assertEqual(partial["sampling"]["dated_ref_count"], 2)
        self.assertEqual(partial["stale_ref_prs"], [1, 2])

    def test_duplicate_sampling_keeps_undated_candidates_out_of_confirmed_count(self) -> None:
        prs = [{
            "number": n, "lastCommitAt": "2026-12-25T22:00:00Z",
            "comments": [{"author": "github-actions", "updatedAt": "2026-12-25T19:00:00Z",
                          "body": f"{rse.DUPLICATE_BOT_MARKER}\n- #99：同路径"}],
        } for n in (1, 2, 3)]
        health = rse.analyze_governance_bot_health(prs)
        self.assertTrue(health["stale_frozen_degraded"])
        self.assertEqual(health["confirmed_frozen_prs"], [])
        self.assertEqual(health["sampling"]["dated_ref_count"], 0)
        md = rse.render_agent_queue_markdown(
            [], generated_at=NOW.isoformat(), telemetry={"governance_bot": health}
        )
        self.assertIn("确认 0 个，缺少关闭时间待核 3 个", md)
        self.assertNotIn("冻结挂死", md)
        # Reports built from stored pre-upgrade telemetry still render.
        del health["sampling"]
        old = rse.render_agent_queue_markdown(
            [], generated_at=NOW.isoformat(), telemetry={"governance_bot": health}
        )
        self.assertIn("静默降级", old)
        self.assertNotIn("撞题抽样范围", old)

    def test_micro_pr_burst_detection_respects_exemptions_and_batches(self) -> None:
        # 5 single-article Criminal Law PRs by one human author -> burst detected.
        # Below-threshold (4 PRs), Drafts, chapter titles, multi-article lists/ranges,
        # defect labels/titles, bot/ branches, department phrases, and shared app account -> exempt.
        open_prs = [
            {
                "number": 3910 + i,
                "isDraft": False,
                "author": "alice",
                "headRefName": f"feat/crim-{i}",
                "labels": ["dept:criminal", "kind:formalization"],
                "title": f"feat(criminal): 核验刑法第{250 + i}条某罪",
            }
            for i in range(5)
        ] + [
            # Below threshold (4 PRs -> must not trigger)
            {
                "number": 3920 + i,
                "isDraft": False,
                "author": "below4",
                "headRefName": f"feat/b4-{i}",
                "labels": ["dept:criminal", "kind:formalization"],
                "title": f"feat(criminal): 核验刑法第{260 + i}条",
            }
            for i in range(4)
        ] + [
            # Draft PRs (must be skipped)
            {
                "number": 3930 + i,
                "isDraft": True,
                "author": "drafter",
                "headRefName": f"draft/crim-{i}",
                "labels": ["dept:criminal", "kind:formalization"],
                "title": f"feat(criminal): 核验刑法第{270 + i}条",
            }
            for i in range(5)
        ] + [
            # Legitimate chapter / multi-article batches in diverse formats (must NEVER trigger)
            {
                "number": 3940,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c1",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第1章一般规定",
            },
            {
                "number": 3941,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c2",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第100条至第120条",
            },
            {
                "number": 3942,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c3",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》（第38、40至42条）",
            },
            {
                "number": 3943,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c4",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》（第8、16、17、20、21条）",
            },
            {
                "number": 3944,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c5",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第100条、第101条、第102条",
            },
            {
                "number": 3945,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c6",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第 100 至 120 条",
            },
            {
                "number": 3946,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c7",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第1条至第250条",
            },
            {
                "number": 3947,
                "isDraft": False,
                "author": "batcher",
                "headRefName": "feat/c8",
                "labels": ["dept:civil-commercial", "kind:formalization"],
                "title": "feat(civil): 核验《民法典》第一百条至第一百二十条",
            },
        ] + [
            # Label-only defect exemption
            {
                "number": 3960 + i,
                "isDraft": False,
                "author": "carol_label",
                "headRefName": f"feat/def-{i}",
                "labels": ["dept:criminal", "kind:defect"],
                "title": f"feat(criminal): 核验刑法第{100 + i}条冲突",
            }
            for i in range(5)
        ] + [
            # Title-only fix exemption
            {
                "number": 3965 + i,
                "isDraft": False,
                "author": "carol_title",
                "headRefName": f"fix/art-{i}",
                "labels": ["dept:criminal"],
                "title": f"fix(criminal): 修正刑法第{110 + i}条边界",
            }
            for i in range(5)
        ] + [
            # Shared multi-contributor app account & bot/ branches
            {
                "number": 3970 + i,
                "isDraft": False,
                "author": "lean-cn-law-agent",
                "headRefName": f"agent/crim-{i}",
                "labels": ["dept:criminal", "kind:formalization"],
                "title": f"feat(criminal): 核验刑法第{300 + i}条",
            }
            for i in range(5)
        ] + [
            {
                "number": 3980 + i,
                "isDraft": False,
                "author": "botuser",
                "headRefName": f"bot/sync-{i}",
                "labels": ["dept:criminal"],
                "title": f"feat(criminal): 核验刑法第{310 + i}条",
            }
            for i in range(5)
        ]
        bursts = rse.analyze_micro_pr_bursts(open_prs)
        self.assertEqual(len(bursts), 1)
        self.assertEqual(bursts[0]["author"], "alice")
        self.assertEqual(bursts[0]["law_name"], "刑法")
        self.assertEqual(bursts[0]["count"], 5)

        # Non-dict skeleton index JSON must degrade cleanly to [] rather than raising.
        with tempfile.TemporaryDirectory() as td:
            bad_root = Path(td)
            (bad_root / "reports").mkdir()
            (bad_root / "reports" / "national_300_skeleton_index.json").write_text("[]", encoding="utf-8")
            self.assertEqual(rse.analyze_micro_pr_bursts(open_prs, repo_root=bad_root), [])

        an = rse.analyze_collaboration_friction([], now_utc=NOW)
        q = rse.build_agent_evolution_queue(an, [], micro_pr_bursts=bursts)
        self.assertIn("P1-MICRO-PR-BATCH", [t["id"] for t in q])
        micro_item = next(t for t in q if t["id"] == "P1-MICRO-PR-BATCH")
        self.assertEqual(micro_item["priority"], "P1")
        tel = rse.build_macro_telemetry(micro_pr_bursts=bursts)
        md = rse.render_agent_queue_markdown(q, generated_at=NOW.isoformat(), telemetry=tel)
        self.assertIn("单条微 PR 聚集", md)
        self.assertIn("alice/《刑法》5个", md)


class WorkflowHealthTests(unittest.TestCase):
    wf = {"id": 7, "state": "active", "path": ".github/workflows/pr-governance.yml"}

    def _run(self, n: int, conclusion: str | None = "startup_failure", event: str = "schedule", **kw) -> dict:
        return {
            "id": n, "workflow_id": self.wf["id"], "path": self.wf["path"],
            "event": event, "head_branch": "main", "status": "completed", "conclusion": conclusion,
            "created_at": f"2026-12-23T{n:02d}:00:00Z", "run_attempt": 1,
            "html_url": f"https://github.com/org/repo/actions/runs/{n}", **kw,
        }

    def _fetch(self, recent, scheduled) -> list[dict]:
        responses = {
            "workflows": {"workflows": [
                self.wf, {**self.wf, "state": "disabled_manually", "id": 8},
            ]},
            "workflows/7/runs?per_page=6": {"workflow_runs": recent},
            "runs?event=schedule&per_page=100": scheduled,
        }

        def api(cmd, **kwargs):
            self.assertEqual(cmd[:2], ["gh", "api"])
            payload = responses.pop(cmd[2].removeprefix("repos/org/repo/actions/"))
            if isinstance(payload, Exception):
                raise payload
            return json.dumps(payload)

        with patch.object(rse.subprocess, "check_output", side_effect=api):
            health = rse.fetch_workflow_health("org/repo")
        self.assertFalse(responses)
        return health

    def test_schedule_survives_a_full_window_of_ordinary_successes(self) -> None:
        recent = [self._run(i, "success", "pull_request_target") for i in range(9, 3, -1)]
        no_path = self._run(1)
        del no_path["path"]
        sample = {"workflow_runs": [
            self._run(12, "success", workflow_id=8), self._run(11, "success", path=".github/workflows/other.yml"),
            self._run(10, "success", workflow_id=None), self._run(9, "failure", "push"),
            self._run(8, "failure", ""), self._run(7, "success", created_at="bad"), None,
            self._run(6, "success", created_at="0001-01-01T00:00:00+03:00"),
            self._run(5, "success", id=True), self._run(4, "success", run_attempt=[]),
            no_path, self._run(2), self._run(3),
        ]}
        # In the next poll one scheduled run appears in both windows. Count it once.
        for mixed in (recent, [self._run(3), *recent[:5]]):
            (wf,) = self._fetch(mixed, sample)
            self.assertTrue(wf["broken"])
            self.assertEqual(wf["consecutive_failures"], 3)
            self.assertEqual(wf["latest_at"], "2026-12-23T03:00")
            self.assertEqual(wf["latest_url"], self._run(3)["html_url"])
            self.assertEqual(wf["latest_event"], "schedule")

    def test_only_decisive_retries_replace_the_same_run(self) -> None:
        failed = self._run(1, updated_at="2026-12-23T12:00:00Z")
        retry = self._run(1, "success", run_attempt=2, updated_at="2026-12-23T10:00:00Z")
        for first, second in ((failed, retry), (retry, failed)):
            (wf,) = self._fetch([first], {"workflow_runs": [second]})
            self.assertFalse(wf["broken"])
        # Rerunning 1 well after 2 has finished cannot clear the failure of 2.
        later = self._run(2, "timed_out")
        (wf,) = self._fetch([retry], {"workflow_runs": [failed, later]})
        self.assertEqual(wf["latest_url"], later["html_url"])
        self.assertEqual(wf["consecutive_failures"], 1)
        updated = {**failed, "conclusion": "success", "updated_at": "2026-12-23T13:00:00Z"}
        (wf,) = self._fetch([failed], {"workflow_runs": [updated]})
        self.assertFalse(wf["broken"])

    def test_successful_topic_retry_supersedes_only_its_own_startup_failure(self) -> None:
        failed = self._run(2, event="pull_request", head_branch="topic")
        retry = {**failed, "run_attempt": 2, "conclusion": "success"}
        earlier = self._run(1, "failure", "push")
        for pair in ([failed, retry], [retry, failed]):
            # A successful topic CI run cannot attest to the health of main.
            self.assertEqual(rse.analyze_workflow_health([{**self.wf, "runs": pair}]), [])
            (wf,) = rse.analyze_workflow_health([{**self.wf, "runs": [earlier, *pair]}])
            self.assertTrue(wf["broken"])
            self.assertEqual(wf["latest_url"], earlier["html_url"])

    def test_run_order_uses_utc_then_run_number_even_without_a_catalog_id(self) -> None:
        latest = self._run(1, run_number=3)
        prior = self._run(2, "success", run_number=2, created_at="2026-12-23T09:00:00+08:00")
        old = self._run(3, "success", run_number=1, created_at="2026-12-23T08:30:00+08:00")
        (wf,) = rse.analyze_workflow_health([{"path": self.wf["path"], "runs": [old, prior, latest]}])
        self.assertTrue(wf["broken"])
        self.assertEqual(wf["latest_url"], latest["html_url"])
        self.assertEqual(wf["consecutive_failures"], 1)

    def test_unknown_or_pending_results_do_not_prove_recovery(self) -> None:
        unknown = [self._run(i, c) for i, c in enumerate(
            ("skipped", "cancelled", "neutral", None, "unexpected"), start=2
        )]
        unknown.append(self._run(1, "success", run_attempt=2, status="in_progress"))
        self.assertEqual(rse.analyze_workflow_health([{**self.wf, "runs": unknown}]), [])
        (wf,) = rse.analyze_workflow_health([{**self.wf, "runs": [*unknown, self._run(1)]}])
        self.assertTrue(wf["broken"])
        self.assertEqual(wf["latest_url"], self._run(1)["html_url"])

    def test_each_group_recovers_independently_with_one_workflow_task(self) -> None:
        scheduled = self._run(3, run_attempt=2, updated_at="2026-12-24T12:00:00Z")
        ordinary = self._run(2, "failure", "push")
        runs = [ordinary, self._run(1, "failure", "push"), scheduled]
        both = rse.analyze_workflow_health([{**self.wf, "runs": runs}])
        telemetry = rse.build_macro_telemetry(workflow_health=both)
        self.assertEqual((telemetry["workflows_healthy"], telemetry["workflows_total"]), (0, 1))
        tasks = rse.build_agent_evolution_queue({}, [], workflow_health=both)
        (task,) = [t for t in tasks if t["category"] == "workflow_broken"]
        self.assertEqual(task["id"], "P0-WF-pr-governance")
        for run in (scheduled, ordinary):
            self.assertIn(run["event"], task["fact"])
            self.assertIn(run["html_url"], task["fact"])
        self.assertIn("创建于 2026-12-23T03:00 UTC", task["fact"])
        self.assertEqual(both[0]["consecutive_failures"], 1)
        runs.append(self._run(4, "success"))
        (wf,) = rse.analyze_workflow_health([{**self.wf, "runs": runs}])
        self.assertTrue(wf["broken"])
        self.assertEqual(wf["latest_url"], ordinary["html_url"])
        self.assertEqual(wf["consecutive_failures"], 2)
        runs.append(self._run(5, "success", "push"))
        (wf,) = rse.analyze_workflow_health([{**self.wf, "runs": runs}])
        self.assertFalse(wf["broken"])
        self.assertEqual(wf["consecutive_failures"], 0)

    def test_partial_api_failure_keeps_available_evidence(self) -> None:
        catalog = {"workflows": [None, {**self.wf, "id": "bad"}, {**self.wf, "state": "deleted"}]}
        with patch.object(rse.subprocess, "check_output", return_value=json.dumps(catalog)) as api:
            self.assertEqual(rse.fetch_workflow_health("org/repo"), [])
            api.assert_called_once()
        for bad in (subprocess.CalledProcessError(1, "gh"), [], {"workflow_runs": {}}):
            with self.subTest(bad=bad), patch("sys.stderr") as stderr:
                (wf,) = self._fetch([self._run(1, "failure", "push")], bad)
                self.assertTrue(wf["broken"])
                stderr.write.assert_called()
        with patch("sys.stderr"):
            (wf,) = self._fetch(None, {"workflow_runs": [self._run(1)]})
        self.assertTrue(wf["broken"])

    def test_comment_samples_do_not_establish_workflow_success(self) -> None:
        bot = {"degraded": True, "comments_sampled": 20, "reasons": ["未完整完成 8/20"]}
        (broken,) = rse.analyze_workflow_health([{**self.wf, "runs": [self._run(1)]}])
        for sample in ([], [broken], [{**broken, "path": ".github/workflows/other.yml"}]):
            tasks = rse.build_agent_evolution_queue({}, [], workflow_health=sample, governance_bot_health=bot)
            (fact,) = [t["fact"] for t in tasks if t["id"] == "P1-GOV-BOT-DEGRADED"]
            self.assertIn("8/20", fact)
            self.assertNotIn("绿灯", fact)


if __name__ == "__main__":
    unittest.main()
