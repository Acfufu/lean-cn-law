#!/usr/bin/env python3
"""Unit tests for CODEOWNERS anti-flood policy, triage workflow security, and RSI digest."""

from __future__ import annotations

import contextlib
from datetime import datetime, timezone
from http.client import IncompleteRead, InvalidURL, RemoteDisconnected
import io
import json
from pathlib import Path
import re
import socket
import ssl
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from urllib.error import HTTPError, URLError

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import repo_rsi_digest as rsi  # noqa: E402


class CodeownersPolicyTests(unittest.TestCase):
    def setUp(self) -> None:
        self.path = ROOT / ".github" / "CODEOWNERS"
        self.raw = self.path.read_bytes()
        self.text = self.raw.decode("utf-8")
        self.rules: list[tuple[str, list[str]]] = []
        for line in self.text.splitlines():
            stripped = line.strip()
            if not stripped or stripped.startswith("#"):
                continue
            parts = stripped.split()
            self.rules.append((parts[0], parts[1:]))

    def test_utf8_no_bom_and_lf(self) -> None:
        self.assertFalse(self.raw.startswith(b"\xef\xbb\xbf"))
        self.assertNotIn(b"\r\n", self.raw)

    def test_no_global_wildcard(self) -> None:
        patterns = [pattern for pattern, _ in self.rules]
        self.assertNotIn("*", patterns)

    def test_team_routing_table_locked(self) -> None:
        rules = dict(self.rules)
        self.assertEqual(
            rules,
            {
                "/CnLaw/Kernel/": ["@lean-cn-law/kernel-and-ci"],
                "/scripts/": ["@lean-cn-law/kernel-and-ci"],
                "/scripts/norm_verify_registrations/*.json": [],
                "/.agents/skills/": ["@lean-cn-law/governance"],
                "/site/": ["@lean-cn-law/site-and-docs"],
                "/site/assets/wechat-group-qr.png": ["@lean-cn-law/site-and-docs", "@crazywoola"],
                "/site/wechat/uplocal/qrcode.png": ["@lean-cn-law/site-and-docs", "@crazywoola"],
                "/AGENTS.md": ["@lean-cn-law/governance"],
                "/ARCHITECTURE.md": ["@lean-cn-law/governance"],
                "/GOVERNANCE.md": ["@lean-cn-law/governance"],
                "/LICENSE": ["@lean-cn-law/governance"],
                "/docs/decisions.md": ["@lean-cn-law/governance"],
                "/docs/ROADMAP.md": ["@lean-cn-law/governance"],
                "/docs/en/ROADMAP.md": ["@lean-cn-law/governance"],
                "/.github/": ["@lean-cn-law/governance"],
                "/.github/workflows/": ["@lean-cn-law/kernel-and-ci"],
                "/.github/actions/": ["@lean-cn-law/kernel-and-ci"],
            },
        )

    def test_only_write_teams_and_qr_community_lead_are_owners(self) -> None:
        gate_teams = {
            "@lean-cn-law/kernel-and-ci",
            "@lean-cn-law/governance",
            "@lean-cn-law/site-and-docs",
        }
        qr_images = {
            "/site/assets/wechat-group-qr.png",
            "/site/wechat/uplocal/qrcode.png",
        }
        unowned_overrides = {
            "/scripts/norm_verify_registrations/*.json",
        }
        for pattern, owners in self.rules:
            if not owners:
                self.assertIn(pattern, unowned_overrides, f"Unexpected unowned rule on {pattern}")
                continue
            for owner in owners:
                if "/" in owner:
                    self.assertIn(owner, gate_teams, f"Unexpected team {owner} on {pattern}")
                else:
                    self.assertEqual(owner, "@crazywoola", f"Unexpected individual {owner} on {pattern}")
                    self.assertIn(pattern, qr_images)

    def test_override_routes_follow_parent_rules(self) -> None:
        patterns = [pattern for pattern, _ in self.rules]
        self.assertGreater(
            patterns.index("/scripts/norm_verify_registrations/*.json"),
            patterns.index("/scripts/"),
        )
        for route in ("/.github/workflows/", "/.github/actions/"):
            self.assertGreater(patterns.index(route), patterns.index("/.github/"))
        for image in ("/site/assets/wechat-group-qr.png", "/site/wechat/uplocal/qrcode.png"):
            self.assertGreater(patterns.index(image), patterns.index("/site/"))

    def test_routine_paths_stay_out_of_codeowners(self) -> None:
        governance_files = {
            "/docs/decisions.md",
            "/docs/ROADMAP.md",
            "/docs/en/ROADMAP.md",
        }
        for pattern, _ in self.rules:
            for prefix in (
                "/CnLaw/Semantics/",
                "/CnLaw/Generated/",
                "/CnLaw/Examples/",
                "/CnLaw/Findings/",
                "/corpus/",
                "/docs/",
                "/reports/",
            ):
                if prefix == "/docs/" and pattern in governance_files:
                    continue
                self.assertFalse(pattern.startswith(prefix), f"Routine path routed: {pattern}")


class TriageWorkflowSecurityTests(unittest.TestCase):
    def setUp(self) -> None:
        self.path = ROOT / ".github" / "workflows" / "triage-and-label.yml"
        self.raw = self.path.read_bytes()
        self.text = self.raw.decode("utf-8")

    def test_utf8_no_bom_and_lf(self) -> None:
        self.assertFalse(self.raw.startswith(b"\xef\xbb\xbf"))
        self.assertNotIn(b"\r\n", self.raw)

    def test_only_archive_job_uses_project_token(self) -> None:
        triage, marker, archive = self.text.partition("\n  archive-done:\n")
        self.assertTrue(marker)
        pattern = r"secrets\.([A-Za-z0-9_]+)"
        self.assertEqual(set(re.findall(pattern, triage)), {"GITHUB_TOKEN"})
        self.assertEqual(set(re.findall(pattern, archive)), {"PROJECT_ARCHIVE_TOKEN"})

    def test_fork_safety_guards_present(self) -> None:
        self.assertIn("ref: main", self.text)
        self.assertIn("persist-credentials: false", self.text)
        self.assertNotIn("pull_request_target:", self.text)
        self.assertNotIn("workflow_run:", self.text)
        self.assertIn("schedule:", self.text)
        self.assertNotIn("pull_request.head", self.text)
        self.assertNotIn("github.event.issue.title", self.text)
        self.assertNotIn("github.event.issue.body", self.text)
        self.assertNotIn("github.event.pull_request.title", self.text)
        self.assertNotIn("github.event.pull_request.body", self.text)
        self.assertIn("contents: read", self.text)
        self.assertIn("issues: write", self.text)
        self.assertIn("pull-requests: write", self.text)
        self.assertNotIn("contents: write", self.text)


class IssueAndPrTriageLogicTests(unittest.TestCase):
    def test_issue_form_department_dropdown_all_eight_departments(self) -> None:
        cases = [
            ("宪法与宪法相关法（Constitutional）", "dept:constitutional"),
            ("民法商法（Civil & Commercial）", "dept:civil-commercial"),
            ("行政法（Administrative）", "dept:administrative"),
            ("经济法（Economic）", "dept:economic"),
            ("社会法（Social）", "dept:social"),
            ("生态环境法（Ecological）", "dept:ecological"),
            ("刑法（Criminal）", "dept:criminal"),
            ("诉讼与非诉讼程序法（Procedural）", "dept:procedural"),
        ]
        for option, expected_dept in cases:
            body = (
                "### 所属法律部门 / Legal Department\n\n"
                f"{option}\n\n"
                "### 涉及的官方成文法条文与版本 / Official Statutory Text & Edition\n\n"
                "测试条文\n"
            )
            added = rsi.classify_issue("[漏洞线索] 示例", body, [rsi.KIND_DEFECT])
            self.assertIn(expected_dept, added, f"Failed mapping for {option}")
            self.assertIn(rsi.LABEL_LEGAL_REVIEW, added)
            self.assertFalse(any(lbl in rsi.KIND_LABELS for lbl in added))

    def test_issue_legal_review_infers_dept_from_path_without_false_positive(self) -> None:
        body = (
            "### 涉及的文件路径、发现编号或定理名 / Target File, Finding ID, or Theorem\n\n"
            "CnLaw/Semantics/Economic/Taxation/Basic.lean\n\n"
            "### 详细法学说明与权威依据 / Doctrinal Analysis & Authoritative Sources\n\n"
            "相关行政法规已有规定。\n"
        )
        added = rsi.classify_issue("[法学复核] 税法条款核对", body, [rsi.KIND_LEGAL_REVIEW])
        self.assertIn("dept:economic", added)
        self.assertNotIn("dept:administrative", added)
        self.assertIn(rsi.LABEL_LEGAL_REVIEW, added)

    def test_live_issue_template_headings_and_dropdowns_match_triage(self) -> None:
        legal_tpl = (ROOT / ".github/ISSUE_TEMPLATE/legal_review.yml").read_text(encoding="utf-8")
        labels = re.findall(r'^\s*label:\s*"([^"]+)"', legal_tpl, flags=re.MULTILINE)
        self.assertGreaterEqual(len(labels), 3)
        target_heading = labels[0]
        analysis_heading = labels[2]
        body = (
            f"### {target_heading}\n\n"
            "《公司法》第252条\n\n"
            f"### {analysis_heading}\n\n"
            "另参《行政处罚法》相关条款。\n"
        )
        added = rsi.classify_issue("[法学复核] 公司法条款核对", body, [rsi.KIND_LEGAL_REVIEW])
        self.assertIn("dept:civil-commercial", added)
        self.assertNotIn("dept:administrative", added)
        self.assertIn(rsi.LABEL_LEGAL_REVIEW, added)

        statute_tpl = (ROOT / ".github/ISSUE_TEMPLATE/statute_track.yml").read_text(encoding="utf-8")
        cross_opts = [
            m.group(1)
            for m in re.finditer(r'^\s*-\s*"([^"]*(?:跨省市|Cross-Province)[^"]*)"', statute_tpl, flags=re.MULTILINE)
        ]
        self.assertTrue(cross_opts, "Expected cross-province dropdown option in statute_track.yml")
        for opt in cross_opts:
            self.assertTrue(rsi._is_cross_dept_dropdown(opt), f"Not recognized as cross-dept: {opt}")

    def test_review_targets_route_full_and_short_titles_by_index_department(self) -> None:
        index = ROOT / "reports/national_300_skeleton_index.json"
        statutes = json.loads(index.read_text(encoding="utf-8"))["statutes"]
        departments = {
            "宪法": "dept:constitutional",
            "宪法相关法": "dept:constitutional",
            "民法商法": "dept:civil-commercial",
            "行政法": "dept:administrative",
            "经济法": "dept:economic",
            "社会法": "dept:social",
            "生态环境法": "dept:ecological",
            "刑法": "dept:criminal",
            "诉讼与非诉讼程序法": "dept:procedural",
        }
        self.assertEqual({law["department"] for law in statutes}, set(departments))
        heading = "### 涉及的文件路径、发现编号或定理名 / Target File, Finding ID, or Theorem\n\n"
        for law in statutes:
            expected = departments[law["department"]]
            for field in ("title_zh", "short_title"):
                target = f"《{law[field]}》"
                with self.subTest(target=target, field=field):
                    added = rsi.classify_issue("[法学复核] 示例", heading + target, [rsi.KIND_LEGAL_REVIEW])
                    self.assertEqual(added, [expected, rsi.LABEL_LEGAL_REVIEW])

    def test_statute_names_do_not_hide_other_references(self) -> None:
        self.assertEqual(rsi.infer_department_from_text("社会保险法第十条"), ["dept:social"])
        self.assertEqual(rsi.infer_department_from_text("《军人保险法》与《社会保险法》"), ["dept:social"])
        for text in ("《社会保险法》与《保险法》", "《社会保险法》与合同编"):
            with self.subTest(text=text):
                self.assertEqual(rsi.infer_department_from_text(text), ["dept:civil-commercial", "dept:social"])
                added = rsi.classify_issue("[法学复核] 示例", text, [rsi.KIND_LEGAL_REVIEW])
                self.assertFalse(any(label.startswith("dept:") for label in added))
        self.assertEqual(rsi.infer_department_from_text("减刑法定条件"), [])

    def test_indexed_title_yields_to_path_dropdown_and_manual_department(self) -> None:
        target = "《社会保险法》 CnLaw/Semantics/Economic/Taxation/Basic.lean"
        self.assertEqual(rsi.infer_department_from_text(target), ["dept:economic"])
        body = "### 所属法律部门 / Legal Department\n\n刑法（Criminal）\n\n### 涉及的官方成文法\n\n《社会保险法》"
        added = rsi.classify_issue("[漏洞线索] 示例", body, [rsi.KIND_DEFECT])
        self.assertEqual([label for label in added if label.startswith("dept:")], ["dept:criminal"])
        added = rsi.classify_issue("[法学复核] 示例", "《社会保险法》", [rsi.KIND_LEGAL_REVIEW, "dept:economic"])
        self.assertFalse(any(label.startswith("dept:") for label in added))

    def test_issue_architecture_and_radar_routing(self) -> None:
        # Bug report opened without template labels gets kind:bug; template labels are preserved cleanly.
        self.assertEqual(
            rsi.classify_issue("[技术故障] lake build timeout", "### 受影响子系统\n\nCI", []),
            [rsi.KIND_BUG],
        )
        self.assertEqual(
            rsi.classify_issue("[技术故障] lake build timeout", "### 受影响子系统\n\nCI", [rsi.KIND_BUG, rsi.KIND_INFRA]),
            [],
        )
        # Engineering/meta issue citing an example statute only in body must not get a bogus dept:* label.
        self.assertEqual(
            rsi.classify_issue("[工程跟踪] 门户指标升级", "例如《民法典》第100条展示。", []),
            [rsi.KIND_INFRA],
        )
        # [RSI Radar] and [Agent Queue] never acquire bogus dept:* or needs-decision from quoted PR titles or AGENTS.md mentions.
        self.assertEqual(
            rsi.classify_issue("[RSI Radar] 仓库全景自进化总台", "涉及《刑法》示例与 AGENTS.md 讨论。", []),
            [rsi.KIND_INFRA],
        )
        self.assertEqual(
            rsi.classify_issue("[Agent Queue] 仓库自进化任务池", "涉及《刑法》示例与 AGENTS.md 讨论。", []),
            [rsi.KIND_INFRA],
        )
        # Good-first-review umbrella legal review index issues are not auto-escalated to needs-legal-review.
        self.assertEqual(
            rsi.classify_issue("[法学复核认领] 刑法", "分部门线索总帖", [rsi.KIND_LEGAL_REVIEW, "dept:criminal", rsi.LABEL_GOOD_FIRST_REVIEW]),
            [],
        )

    def test_issue_non_destructive_respects_manual_labels(self) -> None:
        body = "### 所属法律部门 / Legal Department\n\n刑法（Criminal）\n"
        added = rsi.classify_issue(
            "[漏洞线索] 刑民交叉",
            body,
            [rsi.KIND_DEFECT, "dept:civil-commercial", rsi.LABEL_LEGAL_REVIEW],
        )
        self.assertEqual(added, [])

    def test_issue_cross_department_skips_single_dept_fallback(self) -> None:
        body = (
            "### 所属法律部门 / Legal Department\n\n"
            "跨部门 / 多法冲突（Cross-Department）\n\n"
            "### 涉及的官方成文法条文与版本 / Official Statutory Text & Edition\n\n"
            "《中华人民共和国刑法》与行政规范交叉情形。\n"
        )
        added = rsi.classify_issue("[漏洞线索] 跨部门衔接", body, [rsi.KIND_DEFECT])
        self.assertFalse(any(lbl.startswith("dept:") for lbl in added))
        self.assertIn(rsi.LABEL_LEGAL_REVIEW, added)

    def test_issue_wechat_qr_ignored(self) -> None:
        added = rsi.classify_issue("社区微信群二维码失效，请更新", "二维码已失效", [])
        self.assertEqual(added, [])

    def test_canonical_19_label_specs_complete_and_orthogonal(self) -> None:
        names = [spec["name"] for spec in rsi.REPO_LABEL_SPECS]
        self.assertEqual(len(names), 19)
        self.assertEqual(len(set(names)), 19)
        expected = (
            set(rsi.BLOCKING_LABELS)
            | {rsi.LABEL_HIGH_IMPACT, rsi.LABEL_GOOD_FIRST_REVIEW}
            | set(rsi.DEPT_LABELS)
            | set(rsi.KIND_LABELS)
        )
        self.assertEqual(set(names), expected)
        for spec in rsi.REPO_LABEL_SPECS:
            self.assertRegex(spec["color"], r"^[0-9A-Fa-f]{6}$")
            self.assertTrue(spec["description"].strip())

    def test_pr_constitution_semantics_path(self) -> None:
        for path in (
            "CnLaw/Semantics/Constitution/StateInstitutions/InstitutionalPowers.lean",
            "CnLaw/Semantics/Constitutional/Organization/Authority.lean",
        ):
            with self.subTest(path=path):
                self.assertEqual(rsi.classify_pr([path], []), ["dept:constitutional", rsi.KIND_FORMALIZATION])

    def test_pr_constitution_generated_path(self) -> None:
        for path in (
            "CnLaw/Generated/Constitution/NormVerify.lean",
            "CnLaw/Generated/Constitutional/NormVerify.lean",
        ):
            with self.subTest(path=path):
                self.assertEqual(rsi.classify_pr([path], []), ["dept:constitutional", rsi.KIND_INFRA])

    def test_pr_classification_departments_kinds_high_impact_and_escalations(self) -> None:
        # Pure economic semantics PR
        added_econ = rsi.classify_pr(
            [
                "CnLaw/Semantics/Economic/Taxation/Basic.lean",
                "docs/mapping/economic/taxation.md",
                "docs/findings-for-public.md",
            ],
            [],
        )
        self.assertEqual(added_econ, ["dept:economic", rsi.KIND_FORMALIZATION])
        self.assertNotIn(rsi.LABEL_LEGAL_REVIEW, added_econ)
        self.assertNotIn(rsi.LABEL_HIGH_IMPACT, added_econ)

        # Backfilling semantic coverage evidence maps to kind:formalization.
        self.assertEqual(rsi.classify_pr(["data/semantic_coverage/duties.json"], []), [rsi.KIND_FORMALIZATION])

        # Pure kernel/tooling PR triggers high-impact + kind:infra.
        added_eng = rsi.classify_pr(
            ["CnLaw/Kernel/TimePeriod.lean", "scripts/repo_rsi_digest.py"],
            [],
        )
        self.assertEqual(added_eng, [rsi.LABEL_HIGH_IMPACT, rsi.KIND_INFRA])

        # Routine non-high-impact script PR gets kind:infra without high-impact.
        self.assertEqual(rsi.classify_pr(["scripts/repo_rsi_digest.py"], []), [rsi.KIND_INFRA])

        # High-signal finding PR triggers kind:defect + needs-legal-review
        added_finding = rsi.classify_pr(
            ["CnLaw/Findings/CriminalCliff.lean", "docs/amendment-proposals.md"],
            [],
        )
        self.assertEqual(added_finding, [rsi.KIND_DEFECT, rsi.LABEL_LEGAL_REVIEW])

        # Sharded defect_findings PR triggers dept:* + kind:defect + needs-legal-review
        added_shard_finding = rsi.classify_pr(
            ["data/defect_findings/cn_05_001_price.json"],
            [],
        )
        self.assertEqual(
            added_shard_finding,
            ["dept:economic", rsi.KIND_DEFECT, rsi.LABEL_LEGAL_REVIEW],
        )

        # Sharded registrations, corpus/national, and semantic_coverage route cn_01..cn_09 cleanly
        for shard_path, expected_dept, expected_kind in (
            ("scripts/norm_verify_registrations/cn_01_001.json", "dept:constitutional", rsi.KIND_FORMALIZATION),
            ("corpus/national/cn_02_035/source.json", "dept:constitutional", rsi.KIND_CORPUS),
            ("scripts/norm_verify_registrations/cn_03_007.json", "dept:civil-commercial", rsi.KIND_FORMALIZATION),
            ("corpus/national/cn_04_026/source.json", "dept:administrative", rsi.KIND_CORPUS),
            ("data/semantic_coverage/cn_05_002_anti_monopoly.json", "dept:economic", rsi.KIND_FORMALIZATION),
            ("scripts/norm_verify_registrations/cn_06_018.json", "dept:social", rsi.KIND_FORMALIZATION),
            ("data/semantic_coverage/cn_07_001_env.json", "dept:ecological", rsi.KIND_FORMALIZATION),
            ("corpus/national/cn_08_001/source.json", "dept:criminal", rsi.KIND_CORPUS),
            ("scripts/norm_verify_registrations/cn_09_007.json", "dept:procedural", rsi.KIND_FORMALIZATION),
        ):
            with self.subTest(shard_path=shard_path):
                self.assertEqual(rsi.classify_pr([shard_path], []), [expected_dept, expected_kind])

        # Pure doctrinal report review PR
        added_report = rsi.classify_pr(
            ["reports/national_300_semantic_audit/04_administrative.md"],
            [],
        )
        self.assertEqual(
            added_report,
            ["dept:administrative", rsi.KIND_LEGAL_REVIEW, rsi.LABEL_LEGAL_REVIEW],
        )

        # Constitutional edit triggers needs-decision; workflow/skill/kernel edits trigger high-impact
        self.assertEqual(
            rsi.classify_pr([".github/CODEOWNERS"], []),
            [rsi.KIND_INFRA, rsi.LABEL_DECISION],
        )
        self.assertEqual(
            rsi.classify_pr(["./.github/workflows/triage-and-label.yml"], []),
            [rsi.LABEL_HIGH_IMPACT, rsi.KIND_INFRA],
        )
        self.assertEqual(
            rsi.classify_pr([".agents/skills/lean-cn-law-pr-review/SKILL.md"], []),
            [rsi.LABEL_HIGH_IMPACT, rsi.KIND_INFRA],
        )
        added_const = rsi.classify_pr([".github/CODEOWNERS", "AGENTS.md"], [])
        self.assertIn(rsi.LABEL_DECISION, added_const)

        # Shared / cross-department does not assign single dept; bot PRs skipped
        self.assertEqual(rsi.classify_pr(["CnLaw/Semantics/Shared/Money.lean"], []), [rsi.KIND_INFRA])
        self.assertEqual(rsi.classify_pr(["README.md"], [], head_ref="bot/sync-status"), [])

        # Repo-wide sweep touching >3 departments avoids noisy 8-dept flooding
        wide_added = rsi.classify_pr(
            [
                "CnLaw/Semantics/Constitutional/A.lean",
                "CnLaw/Semantics/CivilCommercial/B.lean",
                "CnLaw/Semantics/Administrative/C.lean",
                "CnLaw/Semantics/Economic/D.lean",
            ],
            [],
        )
        self.assertEqual(wide_added, [rsi.KIND_FORMALIZATION])


class RSIComparisonTests(unittest.TestCase):
    def setUp(self):
        self.previous = {
            "generated_at": "2026-12-12T08:00:00+08:00",
            "open_prs": [{"number": 8, "draft": False, "labels": []},
                         {"number": 4, "draft": True, "labels": []},
                         {"number": 3, "draft": False, "labels": []}],
            "open_issues": [{"number": 11, "labels": ["needs-owner-decision"]},
                            {"number": 1, "labels": ["legal-review"]}],
        }
        self.current = {
            "generated_at": "2026-12-12T01:00:00Z",
            "open_prs": [{"number": 8, "draft": True, "labels": []}, {"number": 4, "draft": False, "labels": []},
                         {"number": 3, "draft": False, "mergeable": "CONFLICTING", "labels": ["needs-owner-decision"]}],
            "open_issues": [{"number": 11, "labels": [{"name": "needs-legal-review"}]},
                            {"number": 1, "labels": ["legal-review", "needs-legal-review"]}],
        }

    def test_cli_compares_membership_including_draft_and_label_changes(self):
        with TemporaryDirectory() as tmp:
            raw, md, first, second = [Path(tmp) / name for name in ("raw.json", "digest.md", "a.json", "b.json")]
            args = ["--input-json", str(raw), "--output", str(md)]
            raw.write_text(json.dumps(self.previous), encoding="utf-8")
            rsi.main(args + ["--json-out", str(first)])
            raw.write_text(json.dumps(self.current), encoding="utf-8")
            rsi.main(args + ["--hours", "168", "--baseline", str(first), "--json-out", str(second)])
            changes = json.loads(second.read_text(encoding="utf-8"))["queue_changes"]
            self.assertEqual(changes["generated_at"], "2026-12-12T00:00:00Z")
            self.assertEqual(changes["queues"], {
                "ready_prs": {"entered": [4], "both": [3], "left": [8]},
                "owner_decisions": {"entered": [3], "both": [], "left": [11]},
                "legal_review": {"entered": [11], "both": [1], "left": []},
            })
            report = md.read_text(encoding="utf-8")
            self.assertIn("Merge windows differ (24h vs 168h)", report)
            self.assertIn("does not prove resolution", report)
            self.assertIn(f"[#8](https://github.com/{rsi.DEFAULT_REPO}/pull/8)", report)
            with patch("sys.stderr"), self.assertRaises(SystemExit):
                rsi.main(["--input-json", str(second), "--baseline", str(first)])

    def test_first_json_export_validates_offline_and_live_before_recording_ready(self):
        bad = {"number": 1, "isDraft": True, "labels": []}
        with TemporaryDirectory() as tmp, patch("sys.stderr"):
            raw, md, first = [Path(tmp) / name for name in ("raw.json", "digest.md", "first.json")]
            raw.write_text(json.dumps(dict(self.previous, open_prs=[bad], open_issues=[])), encoding="utf-8")
            args = ["--input-json", str(raw), "--output", str(md)]
            with self.assertRaises(SystemExit):
                rsi.main(args + ["--json-out", str(first)])
            with patch.object(rsi, "_resolve_github_token", return_value="token"), patch.object(
                rsi, "_gh_paginate", side_effect=[[bad], []]
            ), self.assertRaises(SystemExit):
                rsi.main(["--json-out", str(first)])
            self.assertFalse(first.exists())
            self.assertFalse(md.exists())
            self.assertEqual(rsi.main(args), 0)  # Legacy display-only snapshots still work.

    def test_comparison_refuses_bad_raw_items_and_preserves_baseline(self):
        with TemporaryDirectory() as tmp, patch("sys.stderr"):
            raw, baseline, out = [Path(tmp) / name for name in ("raw.json", "old.json", "new.md")]
            original = json.dumps(vars(rsi.compute_rsi_metrics(self.previous)))
            baseline.write_text(original, encoding="utf-8")
            args = ["--input-json", str(raw), "--baseline", str(baseline)]
            pr = {"number": 9, "draft": False, "labels": []}
            for override in ({"open_prs": [dict(pr, number=True)]}, {"open_prs": [pr, pr]},
                             {"open_prs": [dict(pr, number=11)]}, {"open_prs": [dict(pr, draft="false")]},
                             {"open_prs": [{"number": 9, "labels": [], "isDraft": True}]},
                             {"open_issues": [{"number": 1}]}, {"open_issues": [{"number": 1, "labels": [{}]}]}):
                raw.write_text(json.dumps(self.current | override), encoding="utf-8")
                with self.subTest(override=override), self.assertRaises(SystemExit):
                    rsi.main(args + ["--output", str(out)])
                self.assertFalse(out.exists())
            raw.write_text(json.dumps(self.current), encoding="utf-8")
            for flag in ("--output", "--json-out"):
                with self.subTest(flag=flag), self.assertRaises(SystemExit):
                    rsi.main(args + [flag, str(baseline)])
                self.assertEqual(baseline.read_text(encoding="utf-8"), original)

    def test_live_comparison_checks_fields_before_normalization(self):
        with patch.object(rsi, "_gh_paginate", side_effect=[[{"number": 9, "draft": False}], []]):
            with self.assertRaisesRegex(ValueError, "labels"):
                rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "token", validate_queues=True)

    def test_legacy_digest_omits_unavailable_ready_ids(self):
        previous = vars(rsi.compute_rsi_metrics(self.previous))
        del previous["review_queue"]
        current = rsi.compute_rsi_metrics(self.current)
        current.queue_changes = rsi.compare_queues(current, previous)
        self.assertEqual(set(current.queue_changes["queues"]), {"owner_decisions", "legal_review"})
        self.assertIn("Ready PR comparison unavailable", rsi.render_rsi_markdown(current))

    def test_reject_unrelated_future_or_incomplete_baselines(self):
        previous = vars(rsi.compute_rsi_metrics(self.previous))
        current = rsi.compute_rsi_metrics(self.current)
        for override in ({"repo": "other/repo"}, {"generated_at": current.generated_at},
                         {"generated_at": "2026-12-14T00:00:00Z"}, {"generated_at": "invalid"},
                         {"review_queue": {}}, {"owner_decision_items": [{"number": True}]},
                         {"legal_review_items": None}):
            with self.subTest(override=override), self.assertRaises(ValueError):
                rsi.compare_queues(current, previous | override)


class RSIDigestTests(unittest.TestCase):
    @staticmethod
    def _graphql_page(nodes, cursor=None):
        return {
            "data": {"repository": {"pullRequests": {
                "nodes": nodes,
                "pageInfo": {"hasNextPage": cursor is not None, "endCursor": cursor},
            }}},
        }, {}

    def test_live_mergeability_paginated(self) -> None:
        prs = [{"number": n, "head": {"sha": f"sha-{n}"}, "labels": ["track:lean"]}
               for n in range(1, 12)]
        prs[-1].pop("head")
        nodes = [{"number": n, "headRefOid": f"sha-{n}", "mergeable": "CONFLICTING"}
                 for n in range(1, 6)]
        nodes += [
            {"number": 6, "headRefOid": "sha-6", "mergeable": "MERGEABLE"},
            {"number": 7, "headRefOid": "sha-7", "mergeable": "UNKNOWN"},
            {"number": 9, "headRefOid": "changed", "mergeable": "CONFLICTING"},
            {"number": 10, "headRefOid": "sha-10"},
            {"number": 11, "headRefOid": "sha-11", "mergeable": "CONFLICTING"},
            {"number": 99, "headRefOid": "sha-99", "mergeable": "CONFLICTING"},
        ]
        with patch.object(rsi, "_gh_request", side_effect=[
            (prs, {}), ([], {}), ([], {}),
            self._graphql_page(nodes[:3], "page-2"),
            self._graphql_page(nodes[3:]),
        ]) as request:
            snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=0)
        self.assertEqual(request.call_count, 5)
        for call, cursor in zip(request.call_args_list[3:], (None, "page-2")):
            method, url, token, payload = call.args
            self.assertEqual((method, url, token), ("POST", f"{rsi.API_BASE}/graphql", "test-token"))
            self.assertEqual(payload["variables"], {
                "owner": "lean-cn-law", "name": "lean-cn-law", "cursor": cursor,
            })
            self.assertIn("first:40", payload["query"])
            self.assertIn("number headRefOid mergeable", payload["query"])
        self.assertEqual([pr["mergeable"] for pr in snapshot["open_prs"]],
                         ["CONFLICTING"] * 5 + ["MERGEABLE"] + ["UNKNOWN"] * 5)
        metrics = rsi.compute_rsi_metrics(snapshot)
        self.assertEqual(metrics.open_prs_total, 11)
        self.assertEqual(metrics.open_prs_conflicting, 5)
        self.assertEqual(metrics.open_prs_mergeability_unknown, 5)
        markdown = rsi.render_rsi_markdown(metrics)
        self.assertIn("Conflicting: 5, Mergeability unknown: 5", markdown)
        self.assertIn("5 open PRs report merge conflicts", markdown)

    def test_live_mergeability_partial_failure(self) -> None:
        prs = [{"number": n, "head": {"sha": f"sha-{n}"}} for n in (1, 2)]
        first = self._graphql_page(
            [{"number": 1, "headRefOid": "sha-1", "mergeable": "CONFLICTING"}], "next",
        )
        for failure in (
            RuntimeError("API unavailable"), ValueError("invalid JSON"), OSError("timeout"),
            ({"errors": [{"message": "denied"}], "data": None}, {}),
            ({"data": {"repository": None}}, {}),
            (None, {}),
        ):
            with self.subTest(failure=failure), patch.object(rsi, "_gh_request", side_effect=[
                (prs, {}), ([], {}), ([], {}), first, failure,
            ]) as request:
                snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=0)
                self.assertEqual(request.call_count, 5)
                metrics = rsi.compute_rsi_metrics(snapshot)
                self.assertEqual(metrics.open_prs_conflicting, 1)
                self.assertEqual(metrics.open_prs_mergeability_unknown, 1)

    def test_mergeability_unavailable_or_bad_cursor(self) -> None:
        with patch.object(rsi, "_gh_request") as request:
            self.assertEqual(rsi._fetch_open_pr_mergeability(rsi.DEFAULT_REPO, ""), {})
            request.assert_not_called()
        for response in (
            RuntimeError("denied"),
            ({"data": {"repository": {"pullRequests": {"nodes": []}}}}, {}),
            self._graphql_page([], ""),
        ):
            with self.subTest(response=response), patch.object(rsi, "_gh_request", side_effect=[response]) as request:
                self.assertEqual(rsi._fetch_open_pr_mergeability(rsi.DEFAULT_REPO, "test-token"), {})
                self.assertEqual(request.call_count, 1)
        repeated = self._graphql_page([], "same")
        with patch.object(rsi, "_gh_request", side_effect=[repeated, repeated]) as request:
            self.assertEqual(rsi._fetch_open_pr_mergeability(rsi.DEFAULT_REPO, "test-token"), {})
            self.assertEqual(request.call_count, 2)

    def test_offline_mergeability_and_conflict_threshold(self) -> None:
        values = [False, "false", "CONFLICTING", "conflicting",
                  True, "true", "MERGEABLE", "mergeable", None, "UNKNOWN", "invalid"]
        prs = [{"mergeable": value, "labels": ["track:lean"]} for value in values]
        prs.append({"labels": ["track:lean"]})
        for count in (4, 5):
            with self.subTest(count=count):
                metrics = rsi.compute_rsi_metrics({"open_prs": prs})
                self.assertEqual(metrics.open_prs_conflicting, count)
                self.assertEqual(metrics.open_prs_mergeability_unknown, 4)
                self.assertEqual(any("report merge conflicts" in rec for rec in metrics.recommendations), count >= 5)
                self.assertTrue(any("conflict count is incomplete" in rec for rec in metrics.recommendations))
                self.assertNotIn("Repository flow looks healthy", rsi.render_rsi_markdown(metrics))
            prs.append({"mergeable": False, "labels": ["track:lean"]})


    def test_queue_precedence_and_stale_head(self):
        pr = {"mergeable": "MERGEABLE", "checks": "SUCCESS", "approval_seen": True}
        self.assertEqual(rsi.review_stage(pr), "Re-review updated head")
        pr["approved_head"] = True
        self.assertEqual(rsi.review_stage(pr), "Recheck before merge")
        for label, stage in [
            ("needs-legal-review", "Legal review"),
            ("legal-review", "Legal review"),
            ("needs-decision", "Owner decision"),
            ("needs-owner-decision", "Owner decision"),
            ("kind:legal-review", "Recheck before merge"),
        ]:
            self.assertEqual(rsi.review_stage(dict(pr, labels=[label])), stage)
        self.assertEqual(rsi.review_stage(dict(pr, mergeable=False)), "Conflict after approval")
        self.assertEqual(rsi.review_stage(dict(pr, draft=True)), "Draft")
        self.assertEqual(rsi.review_stage(dict(pr, changes_requested=True)), "Changes requested")

    def test_fourth_closed_page_and_cutoff(self):
        pages = [([{"updated_at": f"2026-01-0{day}T00:00:00Z"}],
                  {"link": f'<https://api.github.com/{day}>; rel="next"'}) for day in (5,4,3,2)]
        with patch.object(rsi, "_gh_request", side_effect=pages):
            rows = rsi._gh_paginate("start", "token", updated_since=datetime(2026,1,3,tzinfo=timezone.utc))
        self.assertEqual(len(rows), 4)

    def test_legacy_workflow_run_events_are_ignored(self):
        with TemporaryDirectory() as directory:
            path = Path(directory) / "event.json"
            path.write_text(json.dumps({"workflow_run": {"event": "pull_request"}}))
            with patch.object(rsi, "run_triage_item") as item:
                self.assertEqual(rsi.run_triage_event(path, "workflow_run", "o/r", "token"), [])
                item.assert_not_called()

    def test_live_merged_window_before_file_budget(self):
        now = datetime(2026, 12, 12, 22, 35, 27, 900000, tzinfo=timezone.utc)
        cutoff = "2026-12-11T22:35:27Z"
        upper = "2026-12-12T22:35:27Z"
        rows = [
            {"number": n, "merged_at": stamp, "user": {"login": author}}
            for n, stamp, author in [
                (1725, "2026-12-12T22:35:28Z", "future"),
                (1723, "2026-12-12T22:35:29Z", "future"),
                (1720, "2026-12-12T22:35:30Z", "future"),
                (100, "2026-12-11T22:35:26Z", "old"),
                (101, None, "closed"),
                (1, upper, "upper"),
                *((n, cutoff, "lower") for n in range(2, 21)),
            ]
        ]
        with patch.object(rsi, "datetime", wraps=datetime) as clock, patch.object(
            rsi, "_gh_paginate", side_effect=[[], [], rows]
        ) as paginate, patch.object(rsi, "fetch_pr_files", return_value=[{"filename": "CnLaw.lean"}]) as files:
            clock.now.return_value = now
            snapshot = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "token", max_pr_file_fetches=0)
        self.assertEqual(paginate.call_args.kwargs["updated_since"],
                         datetime(2026, 12, 11, 22, 35, 27, tzinfo=timezone.utc))
        self.assertEqual(snapshot["generated_at"], upper)
        self.assertEqual([pr["number"] for pr in snapshot["merged_prs"]], list(range(1, 21)))
        self.assertEqual([call.args[1] for call in files.call_args_list], list(range(1, 21)))
        metrics = rsi.compute_rsi_metrics(snapshot)
        self.assertEqual(metrics.merged_prs_window, 20)
        self.assertEqual(metrics.merged_pr_authors, ["lower", "upper"])
        self.assertEqual(metrics.known_hotspot_hits, 20)

    def test_offline_merged_window_and_legacy_missing_time(self):
        now = datetime(2026, 12, 12, 22, 35, 27, 900000, tzinfo=timezone.utc)
        upper = "2026-12-12T22:35:27Z"
        snapshot = {"generated_at": upper, "merged_prs": [
            {"author": "before", "merged_at": "2026-12-11T22:35:26.999999Z", "files": ["CnLaw.lean"]},
            {"author": "lower", "merged_at": "2026-12-11T22:35:27Z", "files": ["README.md"]},
            {"author": "upper", "merged_at": upper, "files": ["README.md"]},
            {"author": "after", "merged_at": "2026-12-12T22:35:27.000001Z", "files": ["CnLaw.lean"]},
            {"author": "missing"},
            {"author": "null", "merged_at": None},
        ]}
        with patch.object(rsi, "datetime", wraps=datetime) as clock:
            clock.now.return_value = now
            for metrics in (rsi.compute_rsi_metrics(snapshot),
                            rsi.compute_rsi_metrics(snapshot, now=now),
                            rsi.compute_rsi_metrics({"merged_prs": snapshot["merged_prs"]})):
                self.assertEqual(metrics.generated_at, upper)
                self.assertEqual(metrics.merged_prs_window, 4)
                self.assertEqual(metrics.merged_pr_authors, ["lower", "missing", "null", "upper"])
                self.assertEqual(metrics.top_hotspots, [("README.md", 2, True)])
                self.assertEqual(metrics.known_hotspot_hits, 2)

    def test_compute_metrics_and_render_markdown(self) -> None:
        now = datetime(2026, 12, 13, 6, 0, 0, tzinfo=timezone.utc)
        snapshot = {
            "repo": "lean-cn-law/lean-cn-law",
            "generated_at": "2026-12-13T06:00:00Z",
            "open_prs": [
                {
                    "number": 101,
                    "title": "feat(economic): 个人所得税法第3条",
                    "draft": False,
                    "mergeable": "MERGEABLE",
                    "author": "alice",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/pull/101",
                    "labels": [],
                    "files": [
                        "CnLaw/Semantics/Economic/Tax3.lean",
                        "CnLaw.lean",
                    ],
                },
                {
                    "number": 102,
                    "title": "chore(gov): update AGENTS.md rule",
                    "draft": False,
                    "mergeable": "CONFLICTING",
                    "author": "bob",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/pull/102",
                    "labels": ["needs-owner-decision"],
                    "files": ["AGENTS.md", "CnLaw.lean"],
                },
                {
                    "number": 103,
                    "title": "wip: draft findings",
                    "draft": True,
                    "mergeable": "MERGEABLE",
                    "author": "carol",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/pull/103",
                    "labels": ["needs-legal-review"],
                    "files": ["CnLaw/Findings/Test.lean", "docs/STATUS.md"],
                },
            ],
            "open_issues": [
                {
                    "number": 201,
                    "title": "[认领] 民法典第500条",
                    "author": "dave",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/issues/201",
                    "labels": ["claim-legacy"],
                },
                {
                    "number": 202,
                    "title": "[法学复核] 行政处罚法追责期限",
                    "author": "erin",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/issues/202",
                    "labels": ["legal-review", "needs-legal-review"],
                },
                {
                    "number": 203,
                    "title": "Governance decision on license",
                    "author": "frank",
                    "url": "https://github.com/lean-cn-law/lean-cn-law/issues/203",
                    "labels": ["needs-owner-decision"],
                },
            ],
            "merged_prs": [
                {
                    "number": 99,
                    "title": "feat: recent merge",
                    "merged_at": "2026-12-13T01:00:00Z",
                    "author": "grace",
                    "files": ["CnLaw.lean"],
                },
                {
                    "number": 80,
                    "title": "feat: old merge outside 24h",
                    "merged_at": "2026-12-10T01:00:00Z",
                    "author": "heidi",
                    "files": ["README.md"],
                },
            ],
        }

        metrics = rsi.compute_rsi_metrics(snapshot, now=now, window_hours=24)
        self.assertEqual(metrics.open_prs_total, 3)
        self.assertEqual(metrics.open_prs_ready, 2)
        self.assertEqual(metrics.open_prs_draft, 1)
        self.assertEqual(metrics.open_prs_unlabeled, 1)
        self.assertEqual(metrics.open_prs_conflicting, 1)
        self.assertEqual(metrics.merged_prs_window, 1)
        self.assertEqual(metrics.merged_pr_authors, ["grace"])
        self.assertEqual(metrics.single_article_issue_count, 1)
        self.assertEqual(metrics.single_article_pr_count, 1)
        self.assertEqual(metrics.known_hotspot_hits, 4)  # CnLaw.lean x3 + docs/STATUS.md x1
        self.assertEqual(metrics.top_hotspots[0], ("CnLaw.lean", 3, True))
        self.assertEqual(len(metrics.owner_decision_items), 2)
        self.assertEqual(len(metrics.legal_review_items), 2)

        md = rsi.render_rsi_markdown(metrics)
        self.assertIn("Maintainer & Lead Governance Digest", md)
        self.assertIn("PR #102", md)
        self.assertIn("Issue #203", md)
        self.assertIn("`CnLaw.lean`", md)
        self.assertIn("Global hotspot churn detected", md)

        # CLI end-to-end offline test
        with TemporaryDirectory() as tmp:
            in_path = Path(tmp) / "snap.json"
            out_md = Path(tmp) / "digest.md"
            out_json = Path(tmp) / "digest.json"
            in_path.write_text(json.dumps(snapshot), encoding="utf-8")
            rc = rsi.main(
                [
                    "--input-json",
                    str(in_path),
                    "--output",
                    str(out_md),
                    "--json-out",
                    str(out_json),
                    "--hours",
                    "24",
                ]
            )
            self.assertEqual(rc, 0)
            self.assertIn("PR #102", out_md.read_text(encoding="utf-8"))
            parsed = json.loads(out_json.read_text(encoding="utf-8"))
            self.assertEqual(parsed["merged_prs_window"], 1)
            self.assertEqual(parsed["open_prs_mergeability_unknown"], 0)

    def test_known_hotspots_and_high_impact_infra_scope(self) -> None:
        for rel in (
            "CnLaw/Generated/NormVerify.lean",
            "reports/norm_verify_article_conclusions.json",
            "scripts/norm_verify_registrations.json",
            "results/faults.json",
            "results/national_300_semantic_audit/proof_index_part_a.json",
            "results/national_300_semantic_audit/proof_index_part_b.json",
            "results/unified_defects_ledger.json",
            "site/assets/defects_ledger.json",
            "site/docs/dashboard.html",
            "site/en/docs/dashboard.html",
            "site/defects/index.html",
            "site/en/defects/index.html",
            "site/theorem-map/index.html",
            "site/en/theorem-map/index.html",
            "site/assets/theorem-map/progress-data.js",
            "site/assets/theorem-map/explain-data.js",
        ):
            self.assertIn(rel, rsi.KNOWN_HOTSPOT_FILES)

        for path in (
            "ARCHITECTURE.md",
            ".github/workflows/ci.yml",
            "./.github/workflows/ci.yml",
            "scripts/verify_all.py",
            "scripts/check_semantics_conformance.py",
            "scripts/verification/verify.py",
            "scripts/sync_registry.py",
            "./scripts/sync_registry.py",
            "scripts/generation/build_norm_verify.py",
            "scripts/build_norm_verify.py",
            "scripts/norm_verify_registrations.py",
            "scripts/onboard_national_source.py",
            "scripts/build_defect_ledger.py",
            "scripts/defect_findings.py",
            "CnLaw/Kernel/TemporalValidity.lean",
            r".\CnLaw\Kernel\Norm.lean",
            "CnLawNormVerify.lean",
            "CnLawNormVerify/Adapter.lean",
            ".agents/skills/lean-cn-law-pr-review/SKILL.md",
        ):
            self.assertTrue(rsi.is_high_impact_infra_path(path), path)
            self.assertNotIn(path, rsi.CONSTITUTIONAL_PATHS)
            self.assertNotIn(rsi.LABEL_OWNER_DECISION, rsi.classify_pr([path], []))

        for path in (
            "CnLaw/Semantics/Social/Labor.lean",
            "scripts/contribution_brief.py",
            "docs/mapping/social/labor.md",
        ):
            self.assertFalse(rsi.is_high_impact_infra_path(path), path)


class RSIBacklogTriageTests(unittest.TestCase):
    def test_four_backlog_triage_buckets_boundaries_and_author_concentration(self) -> None:
        now = datetime(2026, 12, 16, 23, 0, 0, tzinfo=timezone.utc)
        snapshot = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T23:00:00Z",
            "transition_windows": [
                {
                    "name": "semantics_conformance_transition",
                    "expires_on": "2026-12-20",
                    "excluded_negative_controls": [1856],
                    "grandfathered_prs": [101, 1856, 301],
                },
                {
                    "name": "far_future_transition",
                    "expires_on": "2026-12-28",
                    "grandfathered_prs": [302],
                },
                {
                    "name": "already_expired_transition",
                    "expires_on": "2026-12-15",
                    "grandfathered_prs": [303],
                },
            ],
            "open_prs": [
                # 101: Ready GREEN MERGEABLE stale CR + current-HEAD converged + in expiring transition -> Bucket 1 & 4
                {
                    "number": 101,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "current_head_audit_converged": True,
                    "unresolved_review_threads": 0,
                    "review_threads_complete": True,
                    "head_revised_at": "2026-12-15T10:00:00Z",
                    "latest_changes_requested_at": "2026-12-14T10:00:00Z",
                    "labels": [],
                },
                # 102: Bucket 1 negative — has needs-legal-review escalation label
                {
                    "number": 102,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "approved_head": True,
                    "unresolved_review_threads": 0,
                    "review_threads_complete": True,
                    "labels": ["needs-legal-review"],
                },
                # 103: Bucket 1 negative — Draft PR
                {
                    "number": 103,
                    "draft": True,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "approved_head": True,
                    "unresolved_review_threads": 0,
                    "review_threads_complete": True,
                    "labels": [],
                },
                # 201: Bucket 2 positive — author committed after CR, waiting 12h00m01s (>12h)
                {
                    "number": 201,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "head_revised_at": "2026-12-16T10:59:59Z",
                    "latest_changes_requested_at": "2026-12-16T09:00:00Z",
                    "labels": [],
                },
                # 202: Bucket 2 boundary negative — waiting exactly 12h00m00s (not >12h)
                {
                    "number": 202,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "head_revised_at": "2026-12-16T11:00:00Z",
                    "latest_changes_requested_at": "2026-12-16T09:00:00Z",
                    "labels": [],
                },
                # 203: Bucket 2 negative — head_revised_at <= latest_changes_requested_at
                {
                    "number": 203,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "head_revised_at": "2026-12-15T08:00:00Z",
                    "latest_changes_requested_at": "2026-12-15T09:00:00Z",
                    "labels": [],
                },
                # 204: Bucket 2 negative — missing head_revised_at (fail-closed)
                {
                    "number": 204,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "latest_changes_requested_at": "2026-12-15T09:00:00Z",
                    "labels": [],
                },
                # 251: Bucket 3 positive — Ready cross-repo ACTION_REQUIRED (even with UNKNOWN mergeable)
                {
                    "number": 251,
                    "draft": False,
                    "author": "bob",
                    "is_cross_repository": True,
                    "mergeable": "UNKNOWN",
                    "checks": "RECHECK",
                    "checks_detail": "ACTION_REQUIRED",
                    "labels": [],
                },
                # 252: Bucket 3 positive — Ready cross-repo MERGEABLE with MISSING check runs
                {
                    "number": 252,
                    "draft": False,
                    "author": "bob",
                    "is_cross_repository": True,
                    "mergeable": "MERGEABLE",
                    "checks": "RECHECK",
                    "checks_detail": "MISSING",
                    "labels": [],
                },
                # 253: Bucket 3 negative — cross-repo CONFLICTING with MISSING checks (GitHub skips merge commit)
                {
                    "number": 253,
                    "draft": False,
                    "author": "bob",
                    "is_cross_repository": True,
                    "mergeable": "CONFLICTING",
                    "checks": "RECHECK",
                    "checks_detail": "MISSING",
                    "head_revised_at": "2026-12-15T22:59:59Z",  # >24h -> Bucket 4 only!
                    "labels": [],
                },
                # 254: Bucket 3 negative — same-repo PR with MISSING checks
                {
                    "number": 254,
                    "draft": False,
                    "author": "alice",
                    "is_cross_repository": False,
                    "mergeable": "MERGEABLE",
                    "checks": "RECHECK",
                    "checks_detail": "MISSING",
                    "labels": [],
                },
                # 255: Bucket 3 negative — is_cross_repository unknown (fail-closed)
                {
                    "number": 255,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "RECHECK",
                    "checks_detail": "ACTION_REQUIRED",
                    "labels": [],
                },
                # 256: Bucket 3 negative — Draft cross-repo with ACTION_REQUIRED
                {
                    "number": 256,
                    "draft": True,
                    "author": "bob",
                    "is_cross_repository": True,
                    "mergeable": "MERGEABLE",
                    "checks": "RECHECK",
                    "checks_detail": "ACTION_REQUIRED",
                    "labels": [],
                },
                # 257: Bucket 3 negative — cross-repo with OTHER (already running/failed CI)
                {
                    "number": 257,
                    "draft": False,
                    "author": "alice",
                    "is_cross_repository": True,
                    "mergeable": "MERGEABLE",
                    "checks": "RECHECK",
                    "checks_detail": "OTHER",
                    "labels": [],
                },
                # 301: Bucket 4 expiring (4d left), Draft still warned on transition expiry, NOT stale conflicting
                {
                    "number": 301,
                    "draft": True,
                    "author": "carol",
                    "mergeable": "CONFLICTING",
                    "updated_at": "2026-12-10T00:00:00Z",
                    "labels": [],
                },
                # 1856: Negative control in excluded_negative_controls -> must NOT appear in expiring!
                {
                    "number": 1856,
                    "draft": False,
                    "author": "carol",
                    "mergeable": "MERGEABLE",
                    "labels": [],
                },
                # 302: Far-future transition (12d > 7d) + conflicting exactly 24h00m00s -> NOT in Bucket 4
                {
                    "number": 302,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "CONFLICTING",
                    "head_revised_at": "2026-12-15T23:00:00Z",
                    "labels": [],
                },
                # 303: Already expired transition (-1d) -> Bucket 4!
                {
                    "number": 303,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "labels": [],
                },
                # 304: Conflicting fallback to updated_at > 24h -> Bucket 4
                {
                    "number": 304,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "CONFLICTING",
                    "updated_at": "2026-12-15T20:00:00Z",
                    "labels": [],
                },
                # 305: Conflicting created > 48h ago, but author pushed rebase 1h ago -> NOT stale
                {
                    "number": 305,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "CONFLICTING",
                    "created_at": "2026-12-14T00:00:00Z",
                    "head_revised_at": "2026-12-16T22:00:00Z",
                    "labels": [],
                },
            ],
            "open_issues": [],
            "merged_prs": [],
        }

        metrics = rsi.compute_rsi_metrics(snapshot, now=now)
        self.assertEqual(
            metrics.backlog_triage,
            {
                "converged_blocked_by_stale_cr": [101],
                "author_revised_waiting_rereview": [201],
                "external_fork_awaiting_ci": [251, 252],
                "stale_conflicting_or_expiring": [101, 253, 301, 303, 304],
                "stale_blocked_ready_for_relay": [],
                "stale_unreserved_draft_for_relay": [],
            },
        )
        self.assertEqual(metrics.stale_conflicting_prs, [253, 304])
        self.assertEqual(
            [(row["number"], row["days_remaining"]) for row in metrics.expiring_transition_prs],
            [(303, -1), (101, 4), (301, 4)],
        )
        # Ready authors: alice=13, bob=3, carol=1 (Draft PRs 103, 256, 301 excluded)
        self.assertEqual(metrics.ready_prs_by_author, [("alice", 13), ("bob", 3), ("carol", 1)])
        self.assertTrue(any("Ready PR concentration: `@alice`" in r for r in metrics.recommendations))
        self.assertTrue(any("blocked solely by stale old-SHA" in r for r in metrics.recommendations))
        self.assertTrue(any("waiting >12h for re-review" in r for r in metrics.recommendations))
        self.assertTrue(any("await security diff review and CI approval" in r for r in metrics.recommendations))
        self.assertTrue(any("approaching expiry" in r for r in metrics.recommendations))
        self.assertFalse(any("blocked Ready PR(s)" in r for r in metrics.recommendations))
        self.assertFalse(any("unreserved Draft PR(s)" in r for r in metrics.recommendations))

        md = rsi.render_rsi_markdown(metrics)
        self.assertIn("## 6. Actionable PR Backlog Triage", md)
        self.assertIn("`converged_blocked_by_stale_cr` (1)", md)
        self.assertIn("`author_revised_waiting_rereview` (1)", md)
        self.assertIn("`external_fork_awaiting_ci` (2)", md)
        self.assertIn("`stale_conflicting_or_expiring` (5)", md)
        self.assertIn("`stale_blocked_ready_for_relay` (0)", md)
        self.assertIn("`stale_unreserved_draft_for_relay` (0)", md)
        self.assertIn("expired 1d ago", md)
        self.assertIn("4d left", md)
        self.assertIn("### Ready PR Concentration by Author", md)
        self.assertIn("| `@alice` | 13 | 76.5% |", md)

    def test_default_repo_loads_checked_in_active_transition_manifests(self) -> None:
        now = datetime(2026, 12, 25, 0, 0, 0, tzinfo=timezone.utc)
        # #2066 is grandfathered in scripts/verification/normverify_transition.json (expires 2026-12-28);
        # #1856 is explicitly in excluded_negative_controls.
        snap_default = {
            "repo": rsi.DEFAULT_REPO,
            "generated_at": "2026-12-25T00:00:00Z",
            "open_prs": [
                {"number": 2066, "draft": False, "author": "alice", "mergeable": "MERGEABLE", "labels": []},
                {"number": 1856, "draft": False, "author": "alice", "mergeable": "MERGEABLE", "labels": []},
            ],
        }
        m_default = rsi.compute_rsi_metrics(snap_default, now=now)
        self.assertEqual(m_default.backlog_triage["stale_conflicting_or_expiring"], [2066])
        self.assertEqual(len(m_default.expiring_transition_prs), 1)
        self.assertEqual(m_default.expiring_transition_prs[0]["window"], "normverify_transition")
        self.assertEqual(m_default.expiring_transition_prs[0]["expires_on"], "2026-12-28")
        self.assertEqual(m_default.expiring_transition_prs[0]["days_remaining"], 3)

        # Unrelated repositories must not inherit lean-cn-law's checked-in PR numbers.
        m_other = rsi.compute_rsi_metrics({**snap_default, "repo": "someone/other"}, now=now)
        self.assertEqual(m_other.expiring_transition_prs, [])
        self.assertEqual(m_other.backlog_triage["stale_conflicting_or_expiring"], [])

    def test_live_snapshot_extracts_graphql_and_rest_triage_metadata(self) -> None:
        head = "b" * 40
        old = "1" * 40
        rest_prs = [
            {
                "number": 501,
                "draft": False,
                "title": "fork missing checks",
                "user": {"login": "ext1"},
                "head": {"sha": head, "repo": {"full_name": "ext1/lean-cn-law"}},
                "created_at": "2026-12-16T01:00:00Z",
                "updated_at": "2026-12-16T02:00:00Z",
                "labels": [],
            },
            {
                "number": 502,
                "draft": False,
                "title": "fork action required",
                "user": {"login": "ext2"},
                "head": {"sha": head, "repo": None},  # Deleted fork -> cross-repo
                "created_at": "2026-12-16T01:00:00Z",
                "updated_at": "2026-12-16T02:00:00Z",
                "labels": [],
            },
            {
                "number": 503,
                "draft": False,
                "title": "author revised after stale CR",
                "user": {"login": "dev1"},
                "head": {"sha": head, "repo": {"full_name": rsi.DEFAULT_REPO}},
                "created_at": "2026-12-14T01:00:00Z",
                "updated_at": "2026-12-15T05:00:00Z",
                "labels": [],
            },
        ]
        gql_nodes = [
            {
                "number": 501,
                "headRefOid": head,
                "mergeable": "MERGEABLE",
                "reviewDecision": None,
                "isCrossRepository": True,
                "maintainerCanModify": True,
                "createdAt": "2026-12-16T01:00:00Z",
                "updatedAt": "2026-12-16T02:00:00Z",
                "author": {"login": "ext1"},
                "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": []},
                "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                "commits": {"nodes": [{"commit": {
                    "oid": head,
                    "committedDate": "2026-12-16T01:30:00Z",
                    "statusCheckRollup": None,
                }}]},
            },
            {
                "number": 502,
                "headRefOid": head,
                "mergeable": "UNKNOWN",
                "reviewDecision": None,
                "isCrossRepository": True,
                "maintainerCanModify": True,
                "createdAt": "2026-12-16T01:00:00Z",
                "updatedAt": "2026-12-16T02:00:00Z",
                "author": {"login": "ext2"},
                "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": []},
                "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                "commits": {"nodes": [{"commit": {
                    "oid": head,
                    "committedDate": "2026-12-16T01:30:00Z",
                    "statusCheckRollup": {
                        "state": "FAILURE",
                        "contexts": {
                            "pageInfo": {"hasNextPage": False},
                            "nodes": [{"name": "verify", "status": "COMPLETED", "conclusion": "ACTION_REQUIRED"}],
                        },
                    },
                }}]},
            },
            {
                "number": 503,
                "headRefOid": head,
                "mergeable": "MERGEABLE",
                "reviewDecision": "CHANGES_REQUESTED",
                "isCrossRepository": False,
                "createdAt": "2026-12-14T01:00:00Z",
                "updatedAt": "2026-12-15T05:00:00Z",
                "author": {"login": "dev1"},
                "latestOpinionatedReviews": {
                    "pageInfo": {"hasNextPage": False},
                    "nodes": [{
                        "state": "CHANGES_REQUESTED",
                        "submittedAt": "2026-12-14T12:00:00Z",
                        "author": {"login": "rev1", "__typename": "User"},
                        "commit": {"oid": old},
                    }],
                },
                "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": []},
                "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                "commits": {"nodes": [{"commit": {
                    "oid": head,
                    "committedDate": "2026-12-15T04:00:00Z",
                    "statusCheckRollup": {
                        "state": "SUCCESS",
                        "contexts": {
                            "pageInfo": {"hasNextPage": False},
                            "nodes": [
                                {"name": "verify", "status": "COMPLETED", "conclusion": "SUCCESS"},
                                {"name": "verify-national", "status": "COMPLETED", "conclusion": "SUCCESS"},
                            ],
                        },
                    },
                }}]},
            },
        ]
        graphql_resp = {"data": {"repository": {"pullRequests": {
            "nodes": gql_nodes, "pageInfo": {"hasNextPage": False},
        }}}}
        fixed_now = datetime(2026, 12, 16, 20, 0, 0, tzinfo=timezone.utc)
        self.assertNotIn("pushedDate", rsi._OPEN_QUERY)
        with patch.object(rsi, "datetime", wraps=datetime) as clock, patch.object(
            rsi, "_gh_paginate", side_effect=[rest_prs, [], []]
        ), patch.object(rsi, "_gh_request", return_value=(graphql_resp, {})):
            clock.now.return_value = fixed_now
            snap = rsi.fetch_live_snapshot(rsi.DEFAULT_REPO, "test-token", max_pr_file_fetches=0)
        by_num = {pr["number"]: pr for pr in snap["open_prs"]}
        self.assertEqual(by_num[501]["checks_detail"], "MISSING")
        self.assertTrue(by_num[501]["maintainer_can_modify"])
        self.assertEqual(by_num[502]["checks_detail"], "ACTION_REQUIRED")
        self.assertEqual(by_num[503]["head_revised_at"], "2026-12-15T04:00:00Z")
        self.assertTrue(by_num[503]["stale_changes_requested_only"])
        metrics = rsi.compute_rsi_metrics(snap, now=fixed_now)
        self.assertEqual(metrics.backlog_triage["external_fork_awaiting_ci"], [501, 502])
        self.assertEqual(metrics.backlog_triage["author_revised_waiting_rereview"], [503])

    def test_bucket2_rejects_equal_commit_and_cr_timestamps(self) -> None:
        now = datetime(2026, 12, 16, 23, 0, 0, tzinfo=timezone.utc)
        snap = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T23:00:00Z",
            "open_prs": [
                {
                    "number": 205,
                    "draft": False,
                    "author": "alice",
                    "mergeable": "MERGEABLE",
                    "checks": "SUCCESS",
                    "changes_requested": True,
                    "stale_changes_requested_only": True,
                    "has_current_head_objection": False,
                    "head_revised_at": "2026-12-15T09:00:00Z",
                    "latest_changes_requested_at": "2026-12-15T09:00:00Z",
                    "labels": [],
                }
            ],
        }
        metrics = rsi.compute_rsi_metrics(snap, now=now)
        self.assertEqual(metrics.backlog_triage["author_revised_waiting_rereview"], [])

    def test_missing_author_renders_without_at_unknown(self) -> None:
        now = datetime(2026, 12, 16, 23, 0, 0, tzinfo=timezone.utc)
        snap = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T23:00:00Z",
            "open_prs": [
                {"number": i, "draft": False, "mergeable": "MERGEABLE", "labels": []}
                for i in range(1, 12)
            ],
        }
        metrics = rsi.compute_rsi_metrics(snap, now=now)
        self.assertEqual(metrics.ready_prs_by_author, [("unknown", 11)])
        self.assertFalse(any("Ready PR concentration" in rec for rec in metrics.recommendations))
        md = rsi.render_rsi_markdown(metrics)
        self.assertIn("| 未知作者 | 11 | 100.0% |", md)
        self.assertNotIn("@unknown", md)

    def test_transition_manifests_fail_closed_on_missing_corrupt_or_invalid_entries(self) -> None:
        base_snap = {
            "repo": rsi.DEFAULT_REPO,
            "generated_at": "2026-12-17T00:00:00Z",
            "open_prs": [{"number": 1070, "draft": False, "author": "alice", "mergeable": "MERGEABLE", "labels": []}],
        }
        # 1. Missing checked-in transition manifest file
        with patch.object(
            rsi, "TRANSITION_WINDOW_FILES", (("missing_manifest", "scripts/verification/does_not_exist.json"),)
        ):
            with self.assertRaises(rsi.TransitionWindowError) as raised:
                rsi.compute_rsi_metrics(base_snap)
            self.assertIn("missing", str(raised.exception))

        with TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            # 2. Unreadable checked-in transition manifest file (OSError)
            unreadable_file = tmp / "unreadable.json"
            unreadable_file.write_text("{}", encoding="utf-8")
            with patch.object(rsi, "TRANSITION_WINDOW_FILES", (("unreadable_manifest", str(unreadable_file)),)), patch.object(
                Path, "read_text", side_effect=OSError("permission denied")
            ):
                with self.assertRaises(rsi.TransitionWindowError) as raised:
                    rsi.compute_rsi_metrics(base_snap)
                self.assertIn("unreadable", str(raised.exception))

            # 3. Corrupt JSON in checked-in transition manifest file
            corrupt_file = tmp / "corrupt.json"
            corrupt_file.write_text("{not valid json", encoding="utf-8")
            with patch.object(rsi, "TRANSITION_WINDOW_FILES", (("corrupt_manifest", str(corrupt_file)),)):
                with self.assertRaises(rsi.TransitionWindowError) as raised:
                    rsi.compute_rsi_metrics(base_snap)
                self.assertIn("invalid JSON", str(raised.exception))

            # 3. Non-object JSON in checked-in transition manifest file
            list_file = tmp / "list.json"
            list_file.write_text("[1, 2, 3]", encoding="utf-8")
            with patch.object(rsi, "TRANSITION_WINDOW_FILES", (("list_manifest", str(list_file)),)):
                with self.assertRaises(rsi.TransitionWindowError) as raised:
                    rsi.compute_rsi_metrics(base_snap)
                self.assertIn("JSON object", str(raised.exception))

            # 4. Malformed expires_on in checked-in transition manifest file
            bad_date_file = tmp / "bad_date.json"
            bad_date_file.write_text(
                json.dumps({"expires_on": "2026-13-45", "grandfathered_prs": [1070]}),
                encoding="utf-8",
            )
            with patch.object(rsi, "TRANSITION_WINDOW_FILES", (("bad_date_manifest", str(bad_date_file)),)):
                with self.assertRaises(rsi.TransitionWindowError) as raised:
                    rsi.compute_rsi_metrics(base_snap)
                self.assertIn("expires_on", str(raised.exception))

            # 5. CLI main() fails closed with non-zero exit on invalid transition_windows
            snap_file = tmp / "bad_snap.json"
            snap_file.write_text(
                json.dumps(
                    {
                        "repo": "other/repo",
                        "generated_at": "2026-12-17T00:00:00Z",
                        "transition_windows": [{"name": "bad", "expires_on": "not-a-date", "grandfathered_prs": [1]}],
                        "open_prs": [],
                    }
                ),
                encoding="utf-8",
            )
            with contextlib.redirect_stderr(io.StringIO()) as err:
                with self.assertRaises(SystemExit) as exited:
                    rsi.main(["--input-json", str(snap_file)])
            self.assertEqual(exited.exception.code, 2)
            self.assertIn("expires_on", err.getvalue())

        # 6. Snapshot override rejects non-list, non-object entry, missing/invalid expires_on, and bad PR lists
        invalid_overrides = [
            None,
            {"expires_on": "2026-12-20", "grandfathered_prs": [1]},
            ["not-a-dict"],
            [{"name": "bad", "expires_on": "2026/12/20", "grandfathered_prs": [1]}],
            [{"name": "bad", "grandfathered_prs": [1]}],
            [{"name": "bad", "expires_on": "2026-12-20"}],
            [{"name": "bad", "expires_on": "2026-12-20", "grandfathered_prs": [True]}],
            [{"name": "bad", "expires_on": "2026-12-20", "grandfathered_prs": [1], "excluded_negative_controls": ["1"]}],
        ]
        for override in invalid_overrides:
            with self.subTest(transition_windows=override):
                with self.assertRaises(rsi.TransitionWindowError):
                    rsi.compute_rsi_metrics(
                        {
                            "repo": "other/repo",
                            "generated_at": "2026-12-17T00:00:00Z",
                            "transition_windows": override,
                            "open_prs": [],
                        }
                    )

    def test_six_hour_maintainer_relay_buckets_and_draft_reservations(self) -> None:
        now = datetime(2026, 12, 19, 12, 0, 0, tzinfo=timezone.utc)
        snap = {
            "repo": "other/repo",
            "generated_at": "2026-12-19T12:00:00Z",
            "transition_windows": [
                {
                    "name": "test_window",
                    "expires_on": "2026-12-30",
                    "grandfathered_prs": [900],
                    "excluded_negative_controls": [410],
                }
            ],
            "open_prs": [
                # 401: Ready current-HEAD CR 6h00m01s (strictly > 6h) -> positive
                {
                    "number": 401, "draft": False, "author": "newcomer1", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "earliest_unanswered_cr_at": "2026-12-19T05:59:59Z",
                    "latest_changes_requested_at": "2026-12-19T05:59:59Z", "labels": [],
                },
                # 402: Ready current-HEAD CR exact 6h00m00s (not strictly > 6h) -> boundary negative
                {
                    "number": 402, "draft": False, "author": "newcomer2", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "earliest_unanswered_cr_at": "2026-12-19T06:00:00Z",
                    "latest_changes_requested_at": "2026-12-19T06:00:00Z", "labels": [],
                },
                # 403: Ready confirmed required-CI FAILURE settled > 6h ago even after approval -> positive
                {
                    "number": 403, "draft": False, "author": "newcomer3", "mergeable": "MERGEABLE",
                    "checks": "RECHECK", "checks_detail": "FAILURE", "approved_head": True,
                    "head_revised_at": "2026-12-19T04:00:00Z",
                    "ci_failed_at": "2026-12-19T05:00:00Z", "labels": [],
                },
                # 404: Ready unanswered CR > 6h with needs-legal-review -> excluded
                {
                    "number": 404, "draft": False, "author": "newcomer4", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "earliest_unanswered_cr_at": "2026-12-18T12:00:00Z",
                    "latest_changes_requested_at": "2026-12-18T12:00:00Z", "labels": ["needs-legal-review"],
                },
                # 405: Unreserved Draft idle 6h00m01s (strictly > 6h) with complete empty comments -> positive
                {
                    "number": 405, "draft": True, "author": "newcomer5",
                    "title": "feat(labor): 核验试用期工资边界",
                    "updated_at": "2026-12-19T05:59:59Z", "comments": [], "labels": [],
                },
                # 406: Unreserved Draft idle exact 6h00m00s (not strictly > 6h) -> boundary negative
                {
                    "number": 406, "draft": True, "author": "newcomer6",
                    "title": "feat(labor): 核验加班工资",
                    "updated_at": "2026-12-19T06:00:00Z", "comments": [], "labels": [],
                },
                # 407: Draft reserved via Chinese title marker (负控) -> negative
                {
                    "number": 407, "draft": True, "author": "maint1",
                    "title": "test: 负控验证门禁行为",
                    "updated_at": "2026-12-18T00:00:00Z", "labels": [],
                },
                # 408: Draft reserved via English WIP marker -> negative
                {
                    "number": 408, "draft": True, "author": "maint2",
                    "title": "WIP: refactor semantics pipeline",
                    "updated_at": "2026-12-18T00:00:00Z", "labels": [],
                },
                # 409: Draft reserved via body flag (draft_reserved=True) -> negative
                {
                    "number": 409, "draft": True, "author": "maint3",
                    "title": "feat(tax): 增值税专题", "draft_reserved": True,
                    "updated_at": "2026-12-18T00:00:00Z", "labels": [],
                },
                # 410: Draft in transition manifest excluded_negative_controls -> negative
                {
                    "number": 410, "draft": True, "author": "maint4",
                    "title": "test(gate): control sample",
                    "updated_at": "2026-12-18T00:00:00Z", "labels": [],
                },
                # 411: Draft with old head commit (>24h) but recent comment/update (1h ago) -> negative
                {
                    "number": 411, "draft": True, "author": "newcomer7",
                    "title": "feat(civil): 担保顺位",
                    "head_revised_at": "2026-12-18T00:00:00Z",
                    "updated_at": "2026-12-19T11:00:00Z", "labels": [],
                },
                # 412: Second reviewer re-requested changes 1h ago on same old commit whose first CR was 20h ago -> positive!
                {
                    "number": 412, "draft": False, "author": "newcomer8", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "head_revised_at": "2026-12-18T10:00:00Z",
                    "earliest_unanswered_cr_at": "2026-12-18T16:00:00Z",
                    "latest_changes_requested_at": "2026-12-19T11:00:00Z", "labels": [],
                },
                # 415: Ready with running/queued CI (checks_detail=OTHER), commit 7h ago -> MUST NOT enter relay!
                {
                    "number": 415, "draft": False, "author": "newcomer9", "mergeable": "MERGEABLE",
                    "checks": "RECHECK", "checks_detail": "OTHER",
                    "head_revised_at": "2026-12-19T05:00:00Z", "labels": [],
                },
                # 416: Ready confirmed CI FAILURE, commit 10h ago but CI queued 8h and failed only 2h ago -> negative!
                {
                    "number": 416, "draft": False, "author": "newcomer10", "mergeable": "MERGEABLE",
                    "checks": "RECHECK", "checks_detail": "FAILURE",
                    "head_revised_at": "2026-12-19T02:00:00Z",
                    "ci_failed_at": "2026-12-19T10:00:00Z", "labels": [],
                },
                # 417: Ready confirmed CI FAILURE missing ci_failed_at -> fail-closed negative!
                {
                    "number": 417, "draft": False, "author": "newcomer11", "mergeable": "MERGEABLE",
                    "checks": "RECHECK", "checks_detail": "FAILURE",
                    "head_revised_at": "2026-12-19T02:00:00Z", "labels": [],
                },
                # 418: Ready CR 10h ago, author replied 1h ago with schedule -> negative!
                {
                    "number": 418, "draft": False, "author": "newcomer12", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "head_revised_at": "2026-12-19T00:00:00Z",
                    "earliest_unanswered_cr_at": "2026-12-19T02:00:00Z",
                    "latest_changes_requested_at": "2026-12-19T02:00:00Z",
                    "latest_author_comment_at": "2026-12-19T11:00:00Z",
                    "author_schedule_declared": True, "labels": [],
                },
                # 419: Ready CR 12h ago, author replied 8h ago after CR (waiting on reviewer) -> negative!
                {
                    "number": 419, "draft": False, "author": "newcomer13", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "head_revised_at": "2026-12-18T22:00:00Z",
                    "earliest_unanswered_cr_at": "2026-12-19T00:00:00Z",
                    "latest_changes_requested_at": "2026-12-19T00:00:00Z",
                    "latest_author_comment_at": "2026-12-19T04:00:00Z", "labels": [],
                },
                # 4191: Ready CR with only cross-version latest_changes_requested_at (no earliest_unanswered_cr_at) -> negative!
                {
                    "number": 4191, "draft": False, "author": "newcomer13b", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "changes_requested": True, "stale_changes_requested_only": False,
                    "head_revised_at": "2026-12-18T22:00:00Z",
                    "latest_changes_requested_at": "2026-12-19T05:00:00Z", "labels": [],
                },
                # 420: Ready conflicting with first-observed >6h but author replied 2h ago -> negative!
                {
                    "number": 420, "draft": False, "author": "newcomer14", "mergeable": "CONFLICTING",
                    "checks": "SUCCESS", "head_revised_at": "2026-12-19T02:00:00Z",
                    "conflict_observed_at": "2026-12-19T03:00:00Z",
                    "head_sha": "1" * 40, "conflict_observed_head_sha": "1" * 40,
                    "latest_author_comment_at": "2026-12-19T10:00:00Z", "labels": [],
                },
                # 421: Ready conflicting, head 12h ago (00:00) and conflict arose 1m ago (updated 11:59),
                # NO conflict_observed_at -> MUST stay in conflict reminder only, NOT relay!
                {
                    "number": 421, "draft": False, "author": "newcomer15", "mergeable": "CONFLICTING",
                    "checks": "SUCCESS", "head_revised_at": "2026-12-19T00:00:00Z",
                    "updated_at": "2026-12-19T11:59:00Z", "labels": [],
                },
                # 4211: Ready conflicting with explicit conflict_observed_at >6h matching current HEAD -> positive!
                {
                    "number": 4211, "draft": False, "author": "newcomer15b", "mergeable": "CONFLICTING",
                    "checks": "SUCCESS", "head_sha": "1" * 40, "head_revised_at": "2026-12-19T00:00:00Z",
                    "conflict_observed_at": "2026-12-19T05:00:00Z",
                    "conflict_observed_head_sha": "1" * 40, "labels": [],
                },
                # 4212: Ready conflicting whose conflict_observed_head_sha belonged to an OLD commit -> negative!
                {
                    "number": 4212, "draft": False, "author": "newcomer15c", "mergeable": "CONFLICTING",
                    "checks": "SUCCESS", "head_sha": "2" * 40, "head_revised_at": "2026-12-19T00:00:00Z",
                    "conflict_observed_at": "2026-12-19T05:00:00Z",
                    "conflict_observed_head_sha": "1" * 40, "labels": [],
                },
                # 422: Draft idle 10d, ONLY reserved in a human comment -> negative!
                {
                    "number": 422, "draft": True, "author": "maint5",
                    "title": "feat(env): 水污染防治法",
                    "updated_at": "2026-12-09T00:00:00Z",
                    "comments": [
                        {
                            "body": "本 PR 仍在重构中，请勿接管。",
                            "createdAt": "2026-12-09T00:00:00Z",
                            "author": {"login": "maint5", "__typename": "User"},
                        }
                    ],
                    "labels": [],
                },
                # 423: Draft idle 10h, only comment is bot nudge quoting opt-out keywords -> MUST NOT self-exempt (positive)!
                {
                    "number": 423, "draft": True, "author": "newcomer16",
                    "title": "feat(env): 大气污染防治法",
                    "updated_at": "2026-12-19T02:00:00Z",
                    "comments": [
                        {
                            "body": (
                                "<!-- lean-cn-law-draft-nudge:v1 sha=deadbeef -->\n"
                                "只需注明 `保留草稿`、`请勿接管`、`WIP`、`DO NOT MERGE` 即可。"
                            ),
                            "createdAt": "2026-12-19T02:00:00Z",
                            "author": {"login": "github-actions", "__typename": "Bot"},
                        }
                    ],
                    "labels": [],
                },
                # 424: Draft idle 10h with truncated comment history (comments_complete=False) -> fail-closed negative!
                {
                    "number": 424, "draft": True, "author": "newcomer17",
                    "title": "feat(env): 噪声污染防治法",
                    "updated_at": "2026-12-19T02:00:00Z",
                    "comments_complete": False,
                    "labels": [],
                },
                # 425: Draft idle 10h with MISSING comments node (comments_complete=None / REST fallback) -> fail-closed negative!
                {
                    "number": 425, "draft": True, "author": "newcomer18",
                    "title": "feat(env): 海洋环境保护法",
                    "updated_at": "2026-12-19T02:00:00Z",
                    "labels": [],
                },
            ],
        }
        # These Ready fixtures isolate blocker timing from missing comment evidence.
        for pr in snap["open_prs"]:
            if not pr["draft"]:
                pr["comments"] = []
        metrics = rsi.compute_rsi_metrics(snap, now=now)
        self.assertEqual(metrics.backlog_triage["stale_blocked_ready_for_relay"], [401, 403, 412, 4211])
        self.assertEqual(metrics.backlog_triage["stale_unreserved_draft_for_relay"], [405, 423])
        self.assertTrue(any("blocked Ready PR(s) have had no author update for >6h" in r for r in metrics.recommendations))
        self.assertTrue(any("unreserved Draft PR(s) have been idle >6h" in r for r in metrics.recommendations))
        md_relay = rsi.render_rsi_markdown(metrics)
        self.assertIn("`stale_blocked_ready_for_relay` (4)", md_relay)
        self.assertIn("`stale_unreserved_draft_for_relay` (2)", md_relay)
        self.assertIn("blocked for > 6h", md_relay)
        self.assertIn("idle > 6h", md_relay)
        template_body = (Path(__file__).resolve().parents[2] / ".github" / "PULL_REQUEST_TEMPLATE.md").read_text(encoding="utf-8")
        self.assertFalse(
            rsi._is_reserved_draft({"number": 413, "title": "feat: normal topic PR", "body": template_body}, set()),
            "PULL_REQUEST_TEMPLATE.md must not trigger _is_reserved_draft via visible keywords",
        )
        self.assertTrue(
            rsi._is_reserved_draft({"number": 414, "title": "feat: normal topic PR", "body": "", "labels": ["keep-draft"]}, set()),
            "Label-marked keep-draft PRs (string list) must be treated as reserved drafts",
        )
        self.assertTrue(
            rsi._is_reserved_draft(
                {"number": 414, "title": "feat: normal topic PR", "body": "", "labels": [{"name": "keep-draft"}]},
                set(),
            ),
            "Label-marked keep-draft PRs (object list) must be treated as reserved drafts",
        )

    def test_snapshot_review_history_protects_relay_candidates(self) -> None:
        now = datetime(2026, 12, 19, 12, tzinfo=timezone.utc)
        original = {
            "author": "alice", "comments": [], "comments_complete": True,
            "updated_at": "2026-12-19T05:59:59Z", "head_revised_at": "2026-12-19T02:00:00Z",
        }
        review = {
            "author": {"login": "bob"}, "state": "COMMENTED",
            "body": "请勿接管", "submittedAt": "2026-12-19T04:00:00Z",
        }
        reply = dict(review, author={"login": "Alice"}, body="收到", submittedAt="2026-12-19T11:00:00Z")
        for extra, drafts, ready in (
            ({}, [405], [500]),
            ({"reviews": []}, [405], [500]),
            ({"reviews": [review]}, [], [500]),
            ({"reviews": [dict(review, state="PENDING")]}, [405], [500]),
            ({"reviews": [dict(review, author={"__typename": "Bot"})]}, [405], [500]),
            ({"reviews": [dict(review, body="<!-- 请勿接管 -->")]}, [405], [500]),
            ({"reviews": [dict(review, body="明晚我来改")]}, [405], [500]),
            ({"reviews": [reply]}, [], []),
            ({"reviews": [{"user": {"login": "alice"}, "body": "收到", "state": "COMMENTED",
                           "submitted_at": "2026-12-19T11:00:00Z"}]}, [], []),
            ({"reviews": [{"user": {"login": "worker[bot]"}, "body": "请勿接管",
                           "state": "COMMENTED"}]}, [405], [500]),
            ({"reviews": [dict(reply, body="明晚我来改", submittedAt="2026-12-19T03:00:00Z")]}, [], []),
            ({"reviews": [dict(reply, body="明晚我来改", submittedAt="2026-12-19T01:00:00Z")]}, [405], [500]),
            ({"reviews": {"nodes": [review], "pageInfo": {"hasPreviousPage": False}}}, [], [500]),
            ({"reviews": {"nodes": [], "pageInfo": {"hasPreviousPage": True}}}, [], []),
            ({"reviews": {"nodes": [], "pageInfo": {"hasPreviousPage": False}, "totalCount": 1}}, [], []),
            ({"reviews": None}, [], []),
            ({"reviews_complete": False, "reviews": []}, [], []),
            ({"reviews": {"nodes": [], "pageInfo": {"hasPreviousPage": False, "hasNextPage": True}}}, [], []),
            ({"reviews": [{}]}, [], []),
            ({"comments": [{}]}, [], []),
            ({"reviews": [dict(reply, submittedAt=None)]}, [], []),
            ({"comments": [{"author": {"login": "alice"}, "body": "明晚我来改"}]}, [], []),
            ({"comments_complete": False, "reviews": []}, [], []),
        ):
            with self.subTest(extra=extra):
                fields = {**original, **extra}
                pulls = [
                    dict(fields, number=405, draft=True),
                    dict(fields, number=500, draft=False, checks_detail="FAILURE",
                         ci_failed_at="2026-12-19T05:00:00Z"),
                ]
                triage, _, _ = rsi.classify_backlog_triage(pulls, ref_now=now)
                self.assertEqual(triage["stale_unreserved_draft_for_relay"], drafts)
                self.assertEqual(triage["stale_blocked_ready_for_relay"], ready)

    def test_ready_relay_requires_complete_comments_and_a_bound_conflict(self) -> None:
        now = datetime(2026, 12, 19, 12, tzinfo=timezone.utc)
        start = "2026-12-19T05:59:59Z"
        exact_6h = "2026-12-19T06:00:00Z"
        sha = "a" * 40
        conflict = {"mergeable": "CONFLICTING", "head_sha": sha, "conflict_observed_at": start}

        def candidates(fields: dict) -> list[int]:
            triage, _, _ = rsi.classify_backlog_triage([{"number": 600, **fields}], ref_now=now)
            return triage["stale_blocked_ready_for_relay"]

        for blocker, exact_blocker in (
            (
                {"changes_requested": True, "earliest_unanswered_cr_at": start},
                {"changes_requested": True, "earliest_unanswered_cr_at": exact_6h},
            ),
            (
                {"checks_detail": "FAILURE", "ci_failed_at": start},
                {"checks_detail": "FAILURE", "ci_failed_at": exact_6h},
            ),
            (
                {**conflict, "conflict_observed_head_sha": sha},
                {"mergeable": "CONFLICTING", "head_sha": sha, "conflict_observed_at": exact_6h, "conflict_observed_head_sha": sha},
            ),
        ):
            with self.subTest(blocker=blocker):
                complete = {**blocker, "comments": []}
                self.assertEqual(candidates(complete), [600])
                self.assertEqual(candidates({**exact_blocker, "comments": []}), [])
                self.assertEqual(candidates(blocker), [])
                self.assertEqual(candidates({**complete, "comments_complete": False}), [])
                self.assertEqual(candidates({**complete, "body": "明晚我来改"}), [])
                self.assertEqual(candidates({**complete, "body": "<!-- 明晚我来改 -->"}), [600])
                self.assertEqual(candidates({**complete, "labels": ["needs-decision"]}), [])
                self.assertEqual(candidates({**complete, "labels": ["needs-owner-decision"]}), [])
                self.assertEqual(candidates({**complete, "labels": ["do-not-merge"]}), [])
                self.assertEqual(candidates({**complete, "labels": ["kind:legal-review"]}), [600])
                self.assertEqual(candidates({**blocker, "comments": {"pageInfo": {"hasPreviousPage": False}}}), [])
        # Author comment at exact 6h (06:00:00Z) is still within <= 6h active window, so NOT eligible
        self.assertEqual(
            candidates({
                "checks_detail": "FAILURE", "ci_failed_at": "2026-12-19T04:00:00Z",
                "latest_author_comment_at": exact_6h, "comments": [],
            }),
            [],
        )
        self.assertEqual(candidates({**conflict, "comments": []}), [])
        self.assertEqual(candidates({**conflict, "comments": [], "head_sha": "abc", "conflict_observed_head_sha": "abc"}), [])

    def test_relay_checks_detail_completeness_and_review_metadata_comments(self) -> None:
        now = datetime(2026, 12, 19, 12, 0, 0, tzinfo=timezone.utc)
        all_details = (
            "SUCCESS", "FAILURE", "ACTION_REQUIRED", "MISSING", "OTHER", "UNKNOWN",
            "PENDING", "QUEUED", "IN_PROGRESS", "RUNNING", "CANCELLED", "TIMED_OUT", "ERROR", "",
        )
        for detail in all_details:
            with self.subTest(checks_detail=detail):
                snap = {
                    "repo": "other/repo",
                    "generated_at": "2026-12-19T12:00:00Z",
                    "open_prs": [
                        {
                            "number": 500, "draft": False, "author": "alice", "mergeable": "MERGEABLE", "comments": [],
                            "checks": "SUCCESS" if detail == "SUCCESS" else "RECHECK",
                            "checks_detail": detail,
                            "head_revised_at": "2026-12-19T02:00:00Z",
                            "ci_failed_at": "2026-12-19T05:00:00Z",
                            "labels": [],
                        }
                    ],
                }
                metrics = rsi.compute_rsi_metrics(snap, now=now)
                expected = [500] if detail == "FAILURE" else []
                self.assertEqual(metrics.backlog_triage["stale_blocked_ready_for_relay"], expected)

        # End-to-end _review_metadata extraction: ci_failed_at, comment reservation, bot exclusion,
        # author schedule, and CR -> author reply -> newer CR clock reset.
        head = "a" * 40
        node = {
            "number": 501,
            "headRefOid": head,
            "mergeable": "MERGEABLE",
            "reviewDecision": "CHANGES_REQUESTED",
            "isCrossRepository": True,
            "maintainerCanModify": True,
            "createdAt": "2026-12-18T00:00:00Z",
            "updatedAt": "2026-12-19T10:00:00Z",
            "author": {"login": "alice"},
            "latestOpinionatedReviews": {
                "pageInfo": {"hasNextPage": False},
                "nodes": [
                    {
                        "state": "CHANGES_REQUESTED",
                        "submittedAt": "2026-12-18T10:00:00Z",
                        "author": {"login": "rev1", "__typename": "User"},
                        "commit": {"oid": head},
                    },
                    {
                        "state": "CHANGES_REQUESTED",
                        "submittedAt": "2026-12-19T10:00:00Z",
                        "author": {"login": "rev2", "__typename": "User"},
                        "commit": {"oid": head},
                    },
                ],
            },
            "reviews": {
                "pageInfo": {"hasPreviousPage": False},
                "nodes": [
                    {
                        "state": "CHANGES_REQUESTED",
                        "body": "fix proof",
                        "submittedAt": "2026-12-18T10:00:00Z",
                        "author": {"login": "rev1", "__typename": "User"},
                        "commit": {"oid": head},
                    },
                    {
                        "state": "CHANGES_REQUESTED",
                        "body": "still needs boundary",
                        "submittedAt": "2026-12-19T10:00:00Z",
                        "author": {"login": "rev2", "__typename": "User"},
                        "commit": {"oid": head},
                    },
                ],
            },
            "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
            "comments": {
                "pageInfo": {"hasPreviousPage": False},
                "nodes": [
                    {
                        "body": "<!-- lean-cn-law-draft-nudge:v1 sha=aaaaaaaa -->\n保留草稿 请勿接管 WIP",
                        "createdAt": "2026-12-18T12:00:00Z",
                        "author": {"login": "github-actions", "__typename": "Bot"},
                    },
                    {
                        "body": "收到，我明晚继续修改，暂请勿接管。",
                        "createdAt": "2026-12-19T04:00:00Z",
                        "author": {"login": "alice", "__typename": "User"},
                    },
                ],
            },
            "commits": {
                "nodes": [
                    {
                        "commit": {
                            "oid": head,
                            "committedDate": "2026-12-18T08:00:00Z",
                            "statusCheckRollup": {
                                "state": "FAILURE",
                                "contexts": {
                                    "pageInfo": {"hasNextPage": False},
                                    "nodes": [
                                        {
                                            "name": "verify",
                                            "status": "COMPLETED",
                                            "conclusion": "SUCCESS",
                                            "completedAt": "2026-12-19T05:00:00Z",
                                        },
                                        {
                                            "name": "verify-national",
                                            "status": "COMPLETED",
                                            "conclusion": "FAILURE",
                                            "completedAt": "2026-12-19T05:05:00Z",
                                        },
                                    ],
                                },
                            },
                        }
                    }
                ]
            },
        }
        meta = rsi._review_metadata(node, files=[], files_complete=True)
        self.assertEqual(meta["checks_detail"], "FAILURE")
        self.assertEqual(meta["ci_failed_at"], "2026-12-19T05:05:00Z")
        self.assertEqual(meta["latest_author_comment_at"], "2026-12-19T04:00:00Z")
        self.assertEqual(meta["earliest_unanswered_cr_at"], "2026-12-19T10:00:00Z")
        self.assertTrue(meta["author_schedule_declared"])
        self.assertTrue(meta["draft_reserved"])
        self.assertTrue(meta["comments_complete"])

        # A compact live export must not certify silence when an author reply is undated.
        for field, clock in (("comments", "createdAt"), ("reviews", "submittedAt")):
            partial = json.loads(json.dumps(node))
            partial["comments"]["nodes"] = []
            partial[field]["nodes"].append({
                "author": {"login": "alice", "__typename": "User"}, "body": "收到",
                "state": "COMMENTED", clock: "2026-12-19T11:00:00",
            })
            incomplete = rsi._review_metadata(partial, files=[], files_complete=True)
            self.assertFalse(incomplete["comments_complete"])
            self.assertNotIn("earliest_unanswered_cr_at", incomplete)

        # A truncated reply history can hide a schedule even for a settled CI failure.
        for field in ("comments", "reviews"):
            partial = json.loads(json.dumps(node))
            partial["comments"]["nodes"] = []
            partial[field]["pageInfo"]["hasPreviousPage"] = True
            incomplete = rsi._review_metadata(partial, files=[], files_complete=True)
            self.assertFalse(incomplete["comments_complete"])
            self.assertEqual(incomplete["checks_detail"], "FAILURE")
            triage, _, _ = rsi.classify_backlog_triage([{"number": 501, **incomplete}], ref_now=now)
            self.assertEqual(triage["stale_blocked_ready_for_relay"], [])

        # Stale-SHA CR vs current-HEAD CR attribution controls:
        # Commit B pushed at 00:00, late CR against OLD commit A arrives at 05:00, replayed at 12:00.
        old_sha = "b" * 40
        new_sha = "c" * 40
        stale_cr_node = {
            "number": 502,
            "headRefOid": new_sha,
            "mergeable": "MERGEABLE",
            "reviewDecision": "CHANGES_REQUESTED",
            "createdAt": "2026-12-18T00:00:00Z",
            "updatedAt": "2026-12-19T05:00:00Z",
            "author": {"login": "alice"},
            "latestOpinionatedReviews": {
                "pageInfo": {"hasNextPage": False},
                "nodes": [
                    {
                        "state": "CHANGES_REQUESTED",
                        "submittedAt": "2026-12-19T05:00:00Z",
                        "author": {"login": "rev1", "__typename": "User"},
                        "commit": {"oid": old_sha},
                    }
                ],
            },
            "reviews": {
                "pageInfo": {"hasPreviousPage": False},
                "nodes": [
                    {
                        "state": "CHANGES_REQUESTED",
                        "body": "old commit feedback",
                        "submittedAt": "2026-12-19T05:00:00Z",
                        "author": {"login": "rev1", "__typename": "User"},
                        "commit": {"oid": old_sha},
                    }
                ],
            },
            "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
            "comments": {"pageInfo": {"hasPreviousPage": False}, "nodes": []},
            "commits": {
                "nodes": [
                    {
                        "commit": {
                            "oid": new_sha,
                            "committedDate": "2026-12-19T00:00:00Z",
                            "statusCheckRollup": {
                                "state": "SUCCESS",
                                "contexts": {
                                    "pageInfo": {"hasNextPage": False},
                                    "nodes": [
                                        {"name": "verify", "status": "COMPLETED", "conclusion": "SUCCESS"},
                                        {"name": "verify-national", "status": "COMPLETED", "conclusion": "SUCCESS"},
                                    ],
                                },
                            },
                        }
                    }
                ]
            },
        }
        stale_meta = rsi._review_metadata(stale_cr_node, files=[], files_complete=True)
        self.assertTrue(stale_meta["stale_changes_requested_only"])
        self.assertNotIn("earliest_unanswered_cr_at", stale_meta)
        stale_metrics = rsi.compute_rsi_metrics(
            {
                "repo": "other/repo",
                "generated_at": "2026-12-19T12:00:00Z",
                "open_prs": [{"number": 502, "draft": False, "author": "alice", "labels": [], **stale_meta}],
            },
            now=now,
        )
        self.assertEqual(stale_metrics.backlog_triage["stale_blocked_ready_for_relay"], [])

        # Same 05:00 CR bound to current commit B -> enters relay at 12:00 (7h > 6h)!
        current_cr_node = json.loads(json.dumps(stale_cr_node))
        current_cr_node["number"] = 503
        current_cr_node["latestOpinionatedReviews"]["nodes"][0]["commit"]["oid"] = new_sha
        current_cr_node["reviews"]["nodes"][0]["commit"]["oid"] = new_sha
        current_meta = rsi._review_metadata(current_cr_node, files=[], files_complete=True)
        self.assertFalse(current_meta["stale_changes_requested_only"])
        self.assertEqual(current_meta["earliest_unanswered_cr_at"], "2026-12-19T05:00:00Z")
        current_metrics = rsi.compute_rsi_metrics(
            {
                "repo": "other/repo",
                "generated_at": "2026-12-19T12:00:00Z",
                "open_prs": [{"number": 503, "draft": False, "author": "alice", "labels": [], **current_meta}],
            },
            now=now,
        )
        self.assertEqual(current_metrics.backlog_triage["stale_blocked_ready_for_relay"], [503])

        # Missing comments node in _review_metadata MUST emit comments_complete=False and stay out of Draft relay.
        no_comments_node = json.loads(json.dumps(stale_cr_node))
        no_comments_node.pop("comments")
        no_comments_meta = rsi._review_metadata(no_comments_node, files=[], files_complete=True)
        self.assertFalse(no_comments_meta["comments_complete"])
        draft_no_comments = rsi.compute_rsi_metrics(
            {
                "repo": "other/repo",
                "generated_at": "2026-12-19T12:00:00Z",
                "open_prs": [
                    {
                        "number": 504,
                        "draft": True,
                        "author": "alice",
                        "title": "feat: unverified draft",
                        "labels": [],
                        **no_comments_meta,
                    }
                ],
            },
            now=now,
        )
        self.assertEqual(draft_no_comments.backlog_triage["stale_unreserved_draft_for_relay"], [])

        # Mixed old-SHA CR (01:00) + current-HEAD CR (10:00) at 12:00: only current-HEAD CR (2h < 6h) is timed.
        mixed_node = json.loads(json.dumps(current_cr_node))
        mixed_node["number"] = 505
        mixed_node["latestOpinionatedReviews"]["nodes"] = [
            {
                "state": "CHANGES_REQUESTED",
                "submittedAt": "2026-12-19T01:00:00Z",
                "author": {"login": "rev1", "__typename": "User"},
                "commit": {"oid": old_sha},
            },
            {
                "state": "CHANGES_REQUESTED",
                "submittedAt": "2026-12-19T10:00:00Z",
                "author": {"login": "rev2", "__typename": "User"},
                "commit": {"oid": new_sha},
            },
        ]
        mixed_meta = rsi._review_metadata(mixed_node, files=[], files_complete=True)
        self.assertEqual(mixed_meta["earliest_unanswered_cr_at"], "2026-12-19T10:00:00Z")
        mixed_metrics = rsi.compute_rsi_metrics(
            {
                "repo": "other/repo",
                "generated_at": "2026-12-19T12:00:00Z",
                "open_prs": [{"number": 505, "draft": False, "author": "alice", "labels": [], **mixed_meta}],
            },
            now=now,
        )
        self.assertEqual(mixed_metrics.backlog_triage["stale_blocked_ready_for_relay"], [])

        # Mixed answered current-HEAD CR (01:00, answered by author at 03:00) + newer stale-SHA CR (05:00):
        # MUST NOT fall back to cross-version `latest_changes_requested_at` via fetch_live_snapshot -> classify!
        def _live_node_from(num: int, gql_node: dict, body: str = "") -> dict:
            rest_pr = {
                "number": num,
                "title": f"feat: pr {num}",
                "draft": False,
                "body": body,
                "created_at": "2026-12-18T00:00:00Z",
                "updated_at": "2026-12-19T05:00:00Z",
                "user": {"login": "alice"},
                "html_url": f"https://github.com/other/repo/pull/{num}",
                "labels": [],
                "head": {"sha": new_sha, "repo": {"full_name": "other/repo"}},
            }
            with (
                patch.object(rsi, "_gh_paginate", side_effect=[[rest_pr], [], []]),
                patch.object(rsi, "_fetch_open_pr_nodes", return_value={(num, new_sha): gql_node}),
                patch.object(rsi, "fetch_pr_files", return_value=[]),
            ):
                snap = rsi.fetch_live_snapshot("other/repo", "")
            snap["generated_at"] = "2026-12-19T12:00:00Z"
            return snap

        # A visible schedule must survive the live snapshot without retaining raw body text.
        for body, expected in (("明晚我来改", []), ("<!-- 明晚我来改 -->", [503])):
            live = _live_node_from(503, current_cr_node, body)
            item = live["open_prs"][0]
            self.assertNotIn("body", item)
            self.assertEqual(item["earliest_unanswered_cr_at"], "2026-12-19T05:00:00Z")
            self.assertEqual(rsi.compute_rsi_metrics(live, now=now).backlog_triage["stale_blocked_ready_for_relay"], expected)

        # 507: baseline — Commit B at 00:00, Reviewer 1 CR on B at 01:00, Author reply at 03:00 -> NOT in relay
        answered_cur_node = json.loads(json.dumps(current_cr_node))
        answered_cur_node["number"] = 507
        answered_cur_node["latestOpinionatedReviews"]["nodes"] = [
            {
                "state": "CHANGES_REQUESTED",
                "submittedAt": "2026-12-19T01:00:00Z",
                "author": {"login": "rev1", "__typename": "User"},
                "commit": {"oid": new_sha},
            }
        ]
        answered_cur_node["reviews"]["nodes"] = [
            {
                "state": "CHANGES_REQUESTED",
                "body": "current head CR",
                "submittedAt": "2026-12-19T01:00:00Z",
                "author": {"login": "rev1", "__typename": "User"},
                "commit": {"oid": new_sha},
            }
        ]
        answered_cur_node["comments"]["nodes"] = [
            {
                "body": "已回复并说明处理方案",
                "createdAt": "2026-12-19T03:00:00Z",
                "author": {"login": "alice", "__typename": "User"},
            }
        ]
        snap_507 = _live_node_from(507, answered_cur_node)
        self.assertNotIn("earliest_unanswered_cr_at", snap_507["open_prs"][0])
        self.assertEqual(rsi.compute_rsi_metrics(snap_507, now=now).backlog_triage["stale_blocked_ready_for_relay"], [])

        # 508: add Reviewer 2 CR on old Commit A at 05:00 -> STILL NOT in relay (must not fall back to 05:00!)
        mixed_answered_node = json.loads(json.dumps(answered_cur_node))
        mixed_answered_node["number"] = 508
        mixed_answered_node["latestOpinionatedReviews"]["nodes"].append(
            {
                "state": "CHANGES_REQUESTED",
                "submittedAt": "2026-12-19T05:00:00Z",
                "author": {"login": "rev2", "__typename": "User"},
                "commit": {"oid": old_sha},
            }
        )
        mixed_answered_node["reviews"]["nodes"].append(
            {
                "state": "CHANGES_REQUESTED",
                "body": "late review on old commit A",
                "submittedAt": "2026-12-19T05:00:00Z",
                "author": {"login": "rev2", "__typename": "User"},
                "commit": {"oid": old_sha},
            }
        )
        snap_508 = _live_node_from(508, mixed_answered_node)
        self.assertFalse(snap_508["open_prs"][0].get("stale_changes_requested_only", False))
        self.assertNotIn("earliest_unanswered_cr_at", snap_508["open_prs"][0])
        self.assertEqual(rsi.compute_rsi_metrics(snap_508, now=now).backlog_triage["stale_blocked_ready_for_relay"], [])

        # 509: CR missing commit OID -> cannot confirm current HEAD attribution -> NOT in relay
        missing_oid_node = json.loads(json.dumps(current_cr_node))
        missing_oid_node["number"] = 509
        missing_oid_node["latestOpinionatedReviews"]["nodes"][0]["commit"] = None
        missing_oid_node["reviews"]["nodes"][0]["commit"] = None
        snap_509 = _live_node_from(509, missing_oid_node)
        self.assertNotIn("earliest_unanswered_cr_at", snap_509["open_prs"][0])
        self.assertEqual(rsi.compute_rsi_metrics(snap_509, now=now).backlog_triage["stale_blocked_ready_for_relay"], [])

        # 510: only stale-SHA CR visible AND reviews pagination incomplete -> NOT in relay
        trunc_reviews_node = json.loads(json.dumps(stale_cr_node))
        trunc_reviews_node["number"] = 510
        trunc_reviews_node["latestOpinionatedReviews"]["pageInfo"]["hasNextPage"] = True
        snap_510 = _live_node_from(510, trunc_reviews_node)
        self.assertNotIn("earliest_unanswered_cr_at", snap_510["open_prs"][0])
        self.assertEqual(rsi.compute_rsi_metrics(snap_510, now=now).backlog_triage["stale_blocked_ready_for_relay"], [])

        # 511: current-HEAD CR > 6h but comments page truncated -> author reply may be hidden -> NOT in relay
        trunc_comments_node = json.loads(json.dumps(current_cr_node))
        trunc_comments_node["number"] = 511
        trunc_comments_node["comments"]["pageInfo"]["hasPreviousPage"] = True
        snap_511 = _live_node_from(511, trunc_comments_node)
        self.assertNotIn("earliest_unanswered_cr_at", snap_511["open_prs"][0])
        self.assertEqual(rsi.compute_rsi_metrics(snap_511, now=now).backlog_triage["stale_blocked_ready_for_relay"], [])

        # REST fallback (no GraphQL node / missing token) MUST emit comments_complete=False
        # and keep unverified Drafts out of stale_unreserved_draft_for_relay.
        rest_open_prs = [
            {
                "number": 506,
                "title": "feat: draft without graphql node",
                "draft": True,
                "body": "",
                "created_at": "2026-12-18T00:00:00Z",
                "updated_at": "2026-12-18T01:00:00Z",
                "user": {"login": "alice"},
                "html_url": "https://github.com/other/repo/pull/506",
                "labels": [],
                "head": {"sha": new_sha, "repo": {"full_name": "other/repo"}},
            }
        ]
        with (
            patch.object(rsi, "_gh_paginate", side_effect=[rest_open_prs, [], []]),
            patch.object(rsi, "_fetch_open_pr_nodes", return_value={}),
            patch.object(rsi, "fetch_pr_files", return_value=[]),
        ):
            live_snap = rsi.fetch_live_snapshot("other/repo", "")
        self.assertEqual(len(live_snap["open_prs"]), 1)
        self.assertIs(live_snap["open_prs"][0]["comments_complete"], False)
        live_metrics = rsi.compute_rsi_metrics(live_snap, now=now)
        self.assertEqual(live_metrics.backlog_triage["stale_unreserved_draft_for_relay"], [])

    def test_live_draft_reservations_are_independent_of_author_activity(self) -> None:
        now = datetime(2026, 12, 19, 12, tzinfo=timezone.utc)
        sha = "a" * 40
        at = "2026-12-19T04:00:00Z"
        rest = {
            "number": 42, "title": "feat: topic", "draft": True, "labels": [],
            "user": {"login": "alice"}, "updated_at": at, "created_at": at,
            "head": {"sha": sha, "repo": {"full_name": "other/repo"}},
            "html_url": "https://github.com/other/repo/pull/42",
        }
        human = {"login": "bob", "__typename": "User"}
        bot = {"login": "bot", "__typename": "Bot"}
        author = {"login": "Alice", "__typename": "User"}
        for actor, state, body, reserved, scheduled in (
            (human, "COMMENTED", "请勿接管", True, False),
            (human, "CHANGES_REQUESTED", "keep-draft", True, False),
            (human, "COMMENTED", "明晚我来改", False, False),
            (human, "PENDING", "请勿接管", False, False),
            (human, "COMMENTED", "<!-- 请勿接管 -->", False, False),
            (human, "COMMENTED", "<!-- lean-cn-law-draft-nudge:v1 sha=abc --> WIP", False, False),
            (bot, "COMMENTED", "请勿接管", False, False),
            (author, "COMMENTED", "明晚我来改", False, True),
            (author, "COMMENTED", "请勿接管", True, True),
        ):
            with self.subTest(actor=actor, state=state, body=body):
                review = {"author": actor, "state": state, "body": body, "submittedAt": at,
                          "commit": {"oid": sha}}
                node = {
                    "author": rest["user"], "headRefOid": sha, "mergeable": "MERGEABLE",
                    "reviewDecision": None,
                    "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                    "comments": {"pageInfo": {"hasPreviousPage": False}, "nodes": []},
                    "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": [review]},
                    "reviewThreads": {"pageInfo": {"hasNextPage": False}, "nodes": []},
                    "commits": {"nodes": [{"commit": {"oid": sha, "committedDate": at}}]},
                }
                with (
                    patch.object(rsi, "_gh_paginate", side_effect=[[rest], [], []]),
                    patch.object(rsi, "_fetch_open_pr_nodes", return_value={(42, sha): node}),
                    patch.object(rsi, "fetch_pr_files", return_value=[]),
                ):
                    snap = rsi.fetch_live_snapshot("other/repo", "")
                snap["generated_at"] = "2026-12-19T12:00:00Z"
                item = snap["open_prs"][0]
                self.assertTrue(item["comments_complete"])
                self.assertEqual(item.get("draft_reserved", False), reserved)
                self.assertEqual(item.get("author_schedule_declared", False), scheduled)
                self.assertEqual(item.get("latest_author_comment_at"), at if actor == author else None)
                triage = rsi.compute_rsi_metrics(snap, now=now).backlog_triage
                self.assertEqual(triage["stale_unreserved_draft_for_relay"], [] if reserved or scheduled else [42])

    def test_invalid_pr_triage_timestamps_fail_closed(self) -> None:
        for field in (
            "head_revised_at",
            "latest_changes_requested_at",
            "earliest_unanswered_cr_at",
            "ci_failed_at",
            "conflict_observed_at",
            "latest_author_comment_at",
            "updated_at",
            "created_at",
        ):
            with self.subTest(field=field):
                snap = {
                    "repo": "other/repo",
                    "generated_at": "2026-12-16T23:00:00Z",
                    "open_prs": [{"number": 1, "draft": False, field: "not-a-timestamp", "labels": []}],
                }
                with self.assertRaises(rsi.SnapshotTimestampError) as raised:
                    rsi.compute_rsi_metrics(snap)
                self.assertIn(f"open_prs[0].{field}", str(raised.exception))

    def test_all_three_checked_in_transition_manifests_load_and_trigger_7_day_expiry_warning(self) -> None:
        root = Path(__file__).resolve().parents[2]
        self.assertFalse((root / "scripts/verification/semantics_conformance_transition.json").exists())
        registered = {rel for _, rel in rsi.TRANSITION_WINDOW_FILES}
        self.assertEqual(
            registered,
            {
                "scripts/verification/normverify_transition.json",
                "scripts/verification/complete_text_transition.json",
                "scripts/verification/anti_bypass_transition.json",
            },
        )

        windows = rsi._load_transition_windows({}, rsi.DEFAULT_REPO)
        by_name = {w["name"]: w for w in windows}
        self.assertEqual(
            set(by_name),
            {"normverify_transition", "complete_text_transition", "anti_bypass_transition"},
        )
        self.assertEqual(by_name["complete_text_transition"]["expires_on"], "2026-12-28")
        self.assertEqual(len(by_name["complete_text_transition"]["prs"]), 22)
        for neg_ctrl in (1856, 2074, 2348):
            self.assertNotIn(neg_ctrl, by_name["complete_text_transition"]["prs"])

        open_prs = [
            {"number": 2066, "draft": False, "author": "b", "mergeable": "MERGEABLE", "labels": []},
            {"number": 2663, "draft": False, "author": "c", "mergeable": "MERGEABLE", "labels": []},
            {"number": 2533, "draft": False, "author": "g", "mergeable": "MERGEABLE", "labels": []},
            {"number": 1856, "draft": False, "author": "d", "mergeable": "MERGEABLE", "labels": []},
            {"number": 2074, "draft": False, "author": "e", "mergeable": "MERGEABLE", "labels": []},
            {"number": 2348, "draft": False, "author": "f", "mergeable": "MERGEABLE", "labels": []},
        ]
        # On 2026-12-20: all three active 2026-12-28 windows have 8 days left (>7d, no warn).
        m_dec20 = rsi.compute_rsi_metrics(
            {"repo": rsi.DEFAULT_REPO, "generated_at": "2026-12-20T12:00:00Z", "open_prs": open_prs},
            now=datetime(2026, 12, 20, 12, 0, tzinfo=timezone.utc),
        )
        self.assertEqual(m_dec20.expiring_transition_prs, [])

        # On 2026-12-21: all three active 2026-12-28 windows enter the 7-day warning window.
        m_dec21 = rsi.compute_rsi_metrics(
            {"repo": rsi.DEFAULT_REPO, "generated_at": "2026-12-21T12:00:00Z", "open_prs": open_prs},
            now=datetime(2026, 12, 21, 12, 0, tzinfo=timezone.utc),
        )
        self.assertEqual(
            [(row["number"], row["window"], row["days_remaining"]) for row in m_dec21.expiring_transition_prs],
            [
                (2066, "normverify_transition", 7),
                (2533, "anti_bypass_transition", 7),
                (2663, "complete_text_transition", 7),
            ],
        )

        # Negative control: missing required fields in complete_text_transition fails closed with TransitionWindowError
        raw_complete = json.loads((root / "scripts/verification/complete_text_transition.json").read_text(encoding="utf-8"))
        with TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            for missing_field in ("expires_on", "grandfathered_prs"):
                incomplete = {k: v for k, v in raw_complete.items() if k != missing_field}
                bad_path = tmp / f"no_{missing_field}.json"
                bad_path.write_text(json.dumps(incomplete), encoding="utf-8")
                with patch.object(rsi, "TRANSITION_WINDOW_FILES", (("complete_text_transition", str(bad_path)),)):
                    with self.assertRaises(rsi.TransitionWindowError):
                        rsi._load_transition_windows({}, rsi.DEFAULT_REPO)


class _FakeResponse:
    def __init__(self, payload: bytes, headers: dict[str, str] | None = None):
        self._payload = payload
        self.headers = headers or {"Content-Type": "application/json"}

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def read(self):
        return self._payload


class _ReadEOFResponse(_FakeResponse):
    def read(self):
        raise ssl.SSLEOFError(8, "EOF occurred in violation of protocol")


class RSIGitHubRetryAndBotFilterTests(unittest.TestCase):
    URL = "https://api.github.com/repos/lean-cn-law/lean-cn-law/pulls"

    def test_gh_request_retries_tls_drops_with_exponential_backoff(self) -> None:
        eof = URLError(ssl.SSLEOFError(8, "EOF occurred in violation of protocol"))
        with patch.object(
            rsi, "urlopen", side_effect=[eof, IncompleteRead(b"partial"), _ReadEOFResponse(b""), _FakeResponse(b'{"ok": true}', {"X-Test": "1"})]
        ) as urlopen, patch.object(rsi.time, "sleep") as sleep:
            payload, headers = rsi._gh_request("GET", self.URL, "token")
        self.assertEqual(payload, {"ok": True})
        self.assertEqual(headers, {"x-test": "1"})
        self.assertEqual(urlopen.call_count, 4)
        self.assertEqual([c.args[0] for c in sleep.call_args_list], [1.0, 2.0, 4.0])

    def test_gh_request_retries_are_bounded_and_keep_network_error_message(self) -> None:
        eof = URLError(ssl.SSLEOFError(8, "EOF occurred in violation of protocol"))
        with patch.object(rsi, "urlopen", side_effect=eof) as urlopen, \
             patch.object(rsi.time, "sleep") as sleep:
            with self.assertRaisesRegex(RuntimeError, f"network error on {self.URL}"):
                rsi._gh_request("GET", self.URL, "")
        self.assertEqual(urlopen.call_count, 4)
        self.assertEqual([c.args[0] for c in sleep.call_args_list], [1.0, 2.0, 4.0])

    def test_lost_write_response_is_not_a_reason_to_write_again(self) -> None:
        for url, payload in (
            (self.URL.replace("/pulls", "/issues/12/labels"), {"labels": ["track:lean"]}),
            (f"{rsi.API_BASE}/graphql", {"query": "mutation { change }"}),
        ):
            with self.subTest(url=url), patch.object(
                rsi, "urlopen", side_effect=[_ReadEOFResponse(b""), _FakeResponse(b"{}")]
            ) as send, patch.object(rsi.time, "sleep") as sleep:
                with self.assertRaisesRegex(RuntimeError, "network error"):
                    rsi._gh_request("POST", url, "", payload)
                self.assertEqual(send.call_count, 1)
                sleep.assert_not_called()

    def test_graphql_reads_still_retry(self) -> None:
        with patch.object(rsi, "urlopen", side_effect=[_ReadEOFResponse(b""), _FakeResponse(b"{}")]) as send, \
             patch.object(rsi.time, "sleep") as sleep:
            rsi._gh_request("POST", f"{rsi.API_BASE}/graphql", "", {"query": rsi._OPEN_QUERY})
        self.assertEqual(send.call_count, 2)
        sleep.assert_called_once_with(1.0)

    def test_gh_request_does_not_retry_http_errors(self) -> None:
        error = HTTPError(self.URL, 403, "Forbidden", {}, io.BytesIO(b"denied"))
        with patch.object(rsi, "urlopen", side_effect=error) as urlopen, \
             patch.object(rsi.time, "sleep") as sleep:
            with self.assertRaisesRegex(RuntimeError, r"failed \(403\): denied"):
                rsi._gh_request("GET", self.URL, "")
        self.assertEqual(urlopen.call_count, 1)
        sleep.assert_not_called()

    def test_gh_request_does_not_retry_cert_verification_or_config_errors(self) -> None:
        cert_err = ssl.SSLCertVerificationError(1, "certificate verify failed")
        cases: list[tuple[str, Exception, type[Exception]]] = [
            ("wrapped_cert_error", URLError(cert_err), RuntimeError),
            ("direct_cert_error", cert_err, ssl.SSLCertVerificationError),
            ("invalid_url", InvalidURL("nonnumeric port: 'badport'"), InvalidURL),
            ("unknown_url_type", URLError("unknown url type: ftp"), RuntimeError),
            ("local_file_error", FileNotFoundError(2, "missing ca bundle"), FileNotFoundError),
        ]
        if hasattr(socket, "EAI_NONAME"):
            cases.append(("nonexistent_host", URLError(socket.gaierror(socket.EAI_NONAME, "not known")), RuntimeError))
        for label, exc, expected_exc in cases:
            with self.subTest(case=label), \
                 patch.object(rsi, "urlopen", side_effect=exc) as urlopen, \
                 patch.object(rsi.time, "sleep") as sleep:
                with self.assertRaises(expected_exc):
                    rsi._gh_request("GET", self.URL, "")
                self.assertEqual(urlopen.call_count, 1)
                sleep.assert_not_called()

    def test_gh_request_retries_transient_connection_drops(self) -> None:
        transient_errors: list[Exception] = [
            RemoteDisconnected("Remote end closed connection without response"),
            URLError(ConnectionResetError(54, "Connection reset by peer")),
            TimeoutError("timed out"),
        ]
        if hasattr(socket, "EAI_AGAIN"):
            transient_errors.append(URLError(socket.gaierror(socket.EAI_AGAIN, "temporary DNS failure")))
        for exc in transient_errors:
            with self.subTest(error=type(exc).__name__), \
                 patch.object(rsi, "urlopen", side_effect=[exc, _FakeResponse(b'{"ok": true}')]) as urlopen, \
                 patch.object(rsi.time, "sleep") as sleep:
                payload, _ = rsi._gh_request("GET", self.URL, "")
                self.assertEqual(payload, {"ok": True})
                self.assertEqual(urlopen.call_count, 2)
                sleep.assert_called_once_with(1.0)

    def test_ignored_bot_logins(self) -> None:
        for login in (
            "copilot-pull-request-reviewer",
            "copilot-pull-request-reviewer[bot]",
            "github-actions",
            "github-actions[bot]",
            "GitHub-Actions[bot]",
        ):
            self.assertTrue(rsi._is_ignored_bot_login(login), login)
        for login in ("alice", "", None, "human-copilot"):
            self.assertFalse(rsi._is_ignored_bot_login(login), login)

    def _review_node(self, *reviews, opinions=()):
        head = "c" * 40
        node = {
            "number": 700,
            "headRefOid": head,
            "mergeable": "MERGEABLE",
            "reviewDecision": None,
            "author": {"login": "sample-author"},
            "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": list(reviews)},
            "latestOpinionatedReviews": {"pageInfo": {"hasNextPage": False}, "nodes": list(opinions)},
            "commits": {"nodes": [{"commit": {
                "oid": head,
                "committedDate": "2026-12-15T00:00:00Z",
                "statusCheckRollup": {
                    "state": "SUCCESS",
                    "contexts": {"pageInfo": {"hasNextPage": False}, "nodes": [
                        {"name": name, "status": "COMPLETED", "conclusion": "SUCCESS"}
                        for name in ("verify", "verify-national")
                    ]},
                },
            }}]},
        }
        return head, node

    def test_review_queue_ignores_rollups_without_the_current_commit(self) -> None:
        head, _ = self._review_node()
        for result in ("SUCCESS", "ACTION_REQUIRED", "MISSING"):
            for pr_oid, commit_oid in (
                (head, head), (head, "d" * 40), (head, None), (head, head[:7]), (head[:7], head[:7]),
            ):
                with self.subTest(result=result, pr_oid=pr_oid, commit_oid=commit_oid):
                    _, node = self._review_node()
                    node.update(headRefOid=pr_oid, isCrossRepository=True)
                    commit = node["commits"]["nodes"][0]["commit"]
                    if commit_oid is None:
                        commit.pop("oid")
                    else:
                        commit["oid"] = commit_oid
                    if result == "MISSING":
                        commit["statusCheckRollup"] = None
                    elif result == "ACTION_REQUIRED":
                        rollup = commit["statusCheckRollup"]
                        rollup["state"] = "FAILURE"
                        rollup["contexts"]["nodes"][0]["conclusion"] = result
                    meta = rsi._review_metadata(node)
                    current = pr_oid == commit_oid == head
                    green = current and result == "SUCCESS"
                    self.assertEqual(meta["checks_detail"], result if current else "UNKNOWN")
                    self.assertEqual(meta["checks"], "SUCCESS" if green else "RECHECK")
                    self.assertEqual(rsi.review_stage(meta), "Independent review" if green else "Check CI")
                    self.assertEqual("head_revised_at" in meta, current)
                    buckets, _, _ = rsi.classify_backlog_triage(
                        [{"number": 700, "draft": False, **meta}],
                        ref_now=datetime(2026, 12, 16, tzinfo=timezone.utc),
                    )
                    self.assertEqual(buckets["external_fork_awaiting_ci"], [700] if current and not green else [])

    def test_approval_without_a_full_head_oid_is_historical_only(self) -> None:
        for oid in (None, "c" * 7, "c" * 40):
            with self.subTest(oid=oid):
                _, node = self._review_node(opinions=[{
                    "state": "APPROVED", "author": {"__typename": "User", "login": "reviewer"},
                    "commit": {"oid": oid},
                }])
                node["headRefOid"] = oid
                meta = rsi._review_metadata(node)
                self.assertTrue(meta["approval_seen"])
                self.assertEqual(meta["approved_head"], oid == "c" * 40)

    def test_required_failure_needs_unambiguous_current_head_checks(self) -> None:
        for case in ("failure", "timeout", "queued", "running", "missing", "unknown",
                     "duplicate", "truncated", "optional", "stale", "pending", "approval"):
            with self.subTest(case=case):
                _, node = self._review_node()
                commit = node["commits"]["nodes"][0]["commit"]
                rollup = commit["statusCheckRollup"]
                rollup["state"] = "FAILURE"
                contexts = rollup["contexts"]
                first, second = contexts["nodes"]
                first["conclusion"] = "FAILURE"
                if case == "timeout":
                    first["conclusion"] = "TIMED_OUT"
                elif case in ("queued", "running"):
                    second.update(status="QUEUED" if case == "queued" else "IN_PROGRESS", conclusion=None)
                elif case == "missing":
                    contexts["nodes"].pop()
                elif case == "unknown":
                    second["conclusion"] = None
                elif case == "duplicate":
                    contexts["nodes"].append(dict(first, conclusion="SUCCESS"))
                elif case == "truncated":
                    contexts["pageInfo"]["hasNextPage"] = True
                elif case == "optional":
                    contexts["nodes"].append(dict(first, name="optional"))
                    first["conclusion"] = "SUCCESS"
                elif case == "stale":
                    commit["oid"] = "d" * 40
                elif case == "pending":
                    rollup["state"] = "PENDING"
                elif case == "approval":
                    second["conclusion"] = "ACTION_REQUIRED"
                meta = rsi._review_metadata(node)
                self.assertEqual(meta["checks"], "RECHECK")
                expected = "FAILURE" if case in ("failure", "timeout") else "OTHER"
                if case == "stale":
                    expected = "UNKNOWN"
                self.assertEqual(meta["checks_detail"], "ACTION_REQUIRED" if case == "approval" else expected)

    def test_required_success_needs_unambiguous_current_head_checks(self) -> None:
        # Clean single completed SUCCESS per required check passes, even with duplicate optional checks.
        _, clean = self._review_node()
        clean["commits"]["nodes"][0]["commit"]["statusCheckRollup"]["contexts"]["nodes"].extend(
            [
                {"name": "optional", "status": "COMPLETED", "conclusion": "SUCCESS"},
                {"name": "optional", "status": "COMPLETED", "conclusion": "SKIPPED"},
            ]
        )
        clean_meta = rsi._review_metadata(clean)
        self.assertEqual(clean_meta["checks"], "SUCCESS")
        self.assertEqual(clean_meta["checks_detail"], "SUCCESS")
        self.assertEqual(rsi.review_stage(clean_meta), "Independent review")

        # Duplicate or ambiguous required checks must NEVER classify as SUCCESS or advance review_stage.
        duplicate_cases = (
            ("verify", {"name": "verify", "status": "COMPLETED", "conclusion": "SKIPPED"}),
            ("verify", {"name": "verify", "status": "COMPLETED", "conclusion": "NEUTRAL"}),
            ("verify", {"name": "verify", "status": "COMPLETED", "conclusion": "SUCCESS"}),
            ("verify", {"name": "verify", "status": "IN_PROGRESS", "conclusion": None}),
            ("verify", {"name": "verify", "status": "QUEUED", "conclusion": None}),
            ("verify", {"name": "verify", "status": "COMPLETED", "conclusion": "FAILURE"}),
            ("verify-national", {"name": "verify-national", "status": "COMPLETED", "conclusion": "SKIPPED"}),
            ("verify-national", {"name": "verify-national", "status": "COMPLETED", "conclusion": "NEUTRAL"}),
            ("verify-national", {"name": "verify-national", "status": "COMPLETED", "conclusion": "SUCCESS"}),
        )
        for target_name, extra in duplicate_cases:
            with self.subTest(target=target_name, extra=extra):
                _, node = self._review_node()
                contexts = node["commits"]["nodes"][0]["commit"]["statusCheckRollup"]["contexts"]
                contexts["nodes"].append(extra)
                self.assertIsNone(rsi._extract_unambiguous_required_checks(contexts["nodes"]))
                self.assertFalse(rsi._required_checks_passed(contexts["nodes"]))
                self.assertFalse(rsi._required_checks_failed(contexts["nodes"]))
                meta = rsi._review_metadata(node)
                self.assertEqual(meta["checks"], "RECHECK")
                self.assertEqual(meta["checks_detail"], "OTHER")
                self.assertEqual(rsi.review_stage(meta), "Check CI")

        # Non-duplicate malformed/incomplete/non-success/action-required cases also fail closed.
        for case in ("missing", "skipped", "neutral", "truncated", "null_node", "optional_action_required"):
            with self.subTest(case=case):
                _, node = self._review_node()
                contexts = node["commits"]["nodes"][0]["commit"]["statusCheckRollup"]["contexts"]
                if case == "missing":
                    contexts["nodes"].pop()
                elif case == "skipped":
                    contexts["nodes"][0]["conclusion"] = "SKIPPED"
                elif case == "neutral":
                    contexts["nodes"][1]["conclusion"] = "NEUTRAL"
                elif case == "truncated":
                    contexts["pageInfo"]["hasNextPage"] = True
                elif case == "null_node":
                    contexts["nodes"].append(None)
                elif case == "optional_action_required":
                    contexts["nodes"].append({"name": "optional", "status": "COMPLETED", "conclusion": "ACTION_REQUIRED"})
                meta = rsi._review_metadata(node)
                self.assertEqual(meta["checks"], "RECHECK")
                expected = "ACTION_REQUIRED" if case == "optional_action_required" else "OTHER"
                self.assertEqual(meta["checks_detail"], expected)
                self.assertEqual(rsi.review_stage(meta), "Check CI")

    def test_ignored_bot_reviews_are_excluded_from_human_review_statistics(self) -> None:
        head, _ = self._review_node()
        audit_body = (
            f"### Independent 3-Track Audit (`{head}`)\n\n"
            "- **Track 1 法源与条件** PASS　核对示例条文。\n"
            "- **Track 2 工程与内核** PASS　核对示例测试。\n"
            "- **Track 3 双语与链接** PASS　核对示例链接。\n\n"
            "**VERDICT: CONVERGED**\n\n"
            "<sub>示例署名</sub>"
        )
        bot_converged = {"author": {"login": "copilot-pull-request-reviewer", "__typename": "User"},
                         "state": "COMMENTED", "commit": {"oid": head}, "body": audit_body}
        bot_cr = {"author": {"login": "github-actions[bot]", "__typename": "Bot"},
                  "state": "CHANGES_REQUESTED", "commit": {"oid": head},
                  "submittedAt": "2026-12-16T00:00:00Z", "body": ""}
        bot_opinion = {"author": {"login": "copilot-pull-request-reviewer", "__typename": "User"},
                       "state": "APPROVED", "commit": {"oid": head}, "body": ""}
        bot_cr_opinion = {"author": {"login": "copilot-pull-request-reviewer", "__typename": "User"},
                          "state": "CHANGES_REQUESTED", "commit": {"oid": head},
                          "submittedAt": "2026-12-16T00:00:00Z", "body": ""}
        _, node = self._review_node(bot_converged, bot_cr, opinions=[bot_opinion, bot_cr_opinion])
        meta = rsi._review_metadata(node)
        self.assertFalse(meta["approval_seen"])
        self.assertFalse(meta["approved_head"])
        self.assertFalse(meta["changes_requested"])
        self.assertFalse(meta["independent_converged_head"])
        self.assertFalse(meta["has_current_head_objection"])
        self.assertNotIn("latest_changes_requested_at", meta)

    def test_ignored_bot_accounts_excluded_from_wip_and_merged_statistics(self) -> None:
        now = datetime(2026, 12, 16, 12, 0, 0, tzinfo=timezone.utc)
        snapshot = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [
                {"number": 1, "draft": False, "author": "github-actions[bot]", "labels": []},
                {"number": 2, "draft": True, "author": "github-actions", "labels": []},
                {"number": 3, "draft": False, "author": "alice", "labels": []},
            ],
            "open_issues": [],
            "merged_prs": [
                {"number": 9, "merged_at": "2026-12-16T06:00:00Z", "author": "github-actions[bot]", "files": []},
                {"number": 8, "merged_at": "2026-12-16T05:00:00Z", "author": "bob", "files": []},
            ],
        }
        metrics = rsi.compute_rsi_metrics(snapshot, now=now)
        self.assertEqual(metrics.open_prs_total, 3)
        self.assertEqual(metrics.open_prs_ready, 2)
        self.assertEqual(metrics.open_prs_draft, 1)
        self.assertEqual(metrics.ready_prs_by_author, [("alice", 1)])
        self.assertEqual(metrics.merged_pr_authors, ["bob"])
        self.assertEqual(metrics.wip_prs_by_author, [("alice", 1, 0)])
        self.assertEqual(metrics.automation_prs_excluded, 2)
        self.assertEqual([entry["number"] for entry in metrics.fair_queue], [3])
        md = rsi.render_rsi_markdown(metrics)
        self.assertNotIn("@github-actions", md)
        self.assertIn("Excludes 2 open PR(s) authored by automation accounts.", md)
        self.assertIn("### WIP Exposure by Author (Ready + Draft)", md)
        self.assertIn("| `@alice` | 1 | 0 | 1 | 33.3% |", md)

        bots_only = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [{"number": 5, "draft": False, "author": "github-actions[bot]", "labels": []}],
            "open_issues": [],
            "merged_prs": [],
        }
        bots_metrics = rsi.compute_rsi_metrics(bots_only, now=now)
        self.assertEqual(bots_metrics.wip_prs_by_author, [])
        bots_md = rsi.render_rsi_markdown(bots_metrics)
        self.assertIn("- No human-authored open PRs right now.", bots_md)
        self.assertNotIn("- No open PRs right now.", bots_md)
        self.assertNotIn("- No Ready open PRs right now.", bots_md)
        self.assertNotIn("- No Ready PRs right now.", bots_md)
        self.assertIn("Excludes 1 open PR(s) authored by automation accounts.", bots_md)

    def test_first_review_advice_omits_already_reviewed_and_blocked_prs(self) -> None:
        now = datetime(2026, 12, 16, 12, 0, tzinfo=timezone.utc)
        def ready(number, **changes):
            return {"number": number, "author": f"author{number}", "mergeable": "MERGEABLE",
                    "checks": "SUCCESS", "files": [], "files_complete": True, **changes}

        head = "d" * 40
        commented_objection = {
            "author": {"login": "reviewer1", "__typename": "User"},
            "state": "COMMENTED",
            "commit": {"oid": head},
            "body": (
                f"### Independent PR Audit (`{head}`)\n\n"
                "**Scope**: E\n\n"
                "- **Intent**: BLOCK — missing regression case.\n\n"
                "**VERDICT: CHANGES_REQUIRED**"
            ),
        }
        _, objected_node = self._review_node(commented_objection)
        objected_node["headRefOid"] = head
        objected_node["commits"]["nodes"][0]["commit"]["oid"] = head
        objected_meta = rsi._review_metadata(objected_node, files=["scripts/foo.py"], files_complete=True)
        self.assertTrue(objected_meta["has_current_head_objection"])
        self.assertFalse(objected_meta["changes_requested"])
        self.assertEqual(rsi.review_stage({"draft": False, "labels": [], **objected_meta}), "Independent review")

        metrics = rsi.compute_rsi_metrics({
            "open_prs": [ready(11, approved_head=True), ready(12, checks="PENDING"),
                         ready(13, changes_requested=True), ready(14, independent_converged_head=True),
                         ready(15), ready(16, approval_seen=True), ready(17),
                         ready(18, **objected_meta)],
            "merged_prs": [{"author": "author17", "merged_at": "2026-12-16T06:00:00Z", "files": []}],
            "open_issues": [],
        }, now=now)
        self.assertEqual(len(metrics.fair_queue), 8)
        advice = next(rec for rec in metrics.recommendations if "prioritize their first review" in rec)
        self.assertEqual(re.findall(r"#\d+", advice), ["#15"])

        only_objected_newcomer = rsi.compute_rsi_metrics({
            "open_prs": [ready(18, **objected_meta), ready(17)],
            "merged_prs": [{"author": "author17", "merged_at": "2026-12-16T06:00:00Z", "files": []}],
            "open_issues": [],
        }, now=now)
        self.assertFalse(any(
            "lead the Fair Queueing first-review order" in rec or "prioritize their first review" in rec
            for rec in only_objected_newcomer.recommendations
        ))

    def test_author_case_variants_unify_wip_and_keep_stable_display_name(self) -> None:
        now = datetime(2026, 12, 16, 12, 0, tzinfo=timezone.utc)
        alice_ready = {
            "number": 201,
            "draft": False,
            "author": "Alice",
            "mergeable": "MERGEABLE",
            "checks": "SUCCESS",
            "created_at": "2026-12-10T00:00:00Z",
            "labels": [],
            "files": [],
            "files_complete": True,
        }
        alice_draft = {
            "number": 202,
            "draft": True,
            "author": "alice",
            "mergeable": "MERGEABLE",
            "checks": "SUCCESS",
            "created_at": "2026-12-11T00:00:00Z",
            "labels": [],
            "files": [],
            "files_complete": True,
        }
        bob_ready = {
            "number": 203,
            "draft": False,
            "author": "bob",
            "mergeable": "MERGEABLE",
            "checks": "SUCCESS",
            "created_at": "2026-12-12T00:00:00Z",
            "labels": [],
            "files": [],
            "files_complete": True,
        }

        for order_name, open_prs in (
            ("upper_first", [alice_ready, alice_draft, bob_ready]),
            ("lower_first", [alice_draft, alice_ready, bob_ready]),
        ):
            with self.subTest(order=order_name):
                metrics = rsi.compute_rsi_metrics(
                    {
                        "repo": "other/repo",
                        "generated_at": "2026-12-16T12:00:00Z",
                        "open_prs": open_prs,
                        "open_issues": [],
                        "merged_prs": [
                            {"number": 90, "merged_at": "2026-12-16T06:00:00Z", "author": "carol", "files": []},
                            {"number": 91, "merged_at": "2026-12-16T07:00:00Z", "author": "Carol", "files": []},
                        ],
                    },
                    now=now,
                )
                self.assertEqual(metrics.ready_prs_by_author, [("Alice", 1), ("bob", 1)])
                self.assertEqual(metrics.wip_prs_by_author, [("Alice", 1, 1), ("bob", 1, 0)])
                self.assertEqual(metrics.merged_pr_authors, ["Carol"])
                self.assertEqual(
                    [(entry["number"], entry["author"], entry["author_wip"]) for entry in metrics.fair_queue],
                    [(203, "bob", 1), (201, "Alice", 2)],
                )

    def test_wip_exposure_and_fair_queueing_order(self) -> None:
        now = datetime(2026, 12, 16, 12, 0, 0, tzinfo=timezone.utc)

        def pr(number, author, *, draft=False, created="2026-12-10T00:00:00Z"):
            return {
                "number": number,
                "draft": draft,
                "author": author,
                "mergeable": "MERGEABLE",
                "checks": "SUCCESS",
                "created_at": created,
                "labels": [],
                "files": [],
                "files_complete": True,
            }

        snapshot = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [
                pr(21, "newbie", created="2026-12-10T00:00:00Z"),
                pr(22, "lowwip", created="2026-12-11T00:00:00Z"),
                pr(23, "newbie2", created="2026-12-09T00:00:00Z"),
                pr(24, "newbie2", draft=True),
                pr(25, "busy", created="2026-12-08T00:00:00Z"),
                pr(26, "vet", created="2026-12-07T00:00:00Z"),
                pr(27, "github-actions[bot]", created="2026-01-01T00:00:00Z"),
                pr(28, "newbie"),
            ],
            "open_issues": [],
            "merged_prs": [
                {"number": 91, "merged_at": "2026-12-16T06:00:00Z", "author": "busy", "files": []},
                {"number": 92, "merged_at": "2026-12-16T06:00:00Z", "author": "vet", "files": []},
            ],
        }
        metrics = rsi.compute_rsi_metrics(snapshot, now=now)
        self.assertEqual(
            metrics.wip_prs_by_author,
            [("newbie", 2, 0), ("newbie2", 1, 1), ("busy", 1, 0), ("lowwip", 1, 0), ("vet", 1, 0)],
        )
        # Newcomers first (no merged PR in window), then low WIP, then oldest first.
        self.assertEqual([entry["number"] for entry in metrics.fair_queue], [22, 23, 21, 28, 26, 25])
        self.assertEqual(
            metrics.fair_queue[0],
            {
                "number": 22,
                "author": "lowwip",
                "newcomer": True,
                "author_wip": 1,
                "stage": "Independent review",
                "created_at": "2026-12-11T00:00:00Z",
            },
        )
        self.assertFalse(metrics.fair_queue[-1]["newcomer"])
        self.assertTrue(any(
            "4 Ready PR(s) from newcomer authors (no merged PR in the last 24h) lead the Fair Queueing first-review order" in rec
            for rec in metrics.recommendations
        ))
        md = rsi.render_rsi_markdown(metrics)
        self.assertIn("### WIP Exposure by Author (Ready + Draft)", md)
        self.assertIn("| `@newbie` | 2 | 0 | 2 | 25.0% |", md)
        self.assertIn("### Fair Queueing Review Order (newcomer & low-WIP first)", md)
        self.assertIn(
            "| 1 | [#22](https://github.com/other/repo/pull/22) | `@lowwip` | YES | 1 | "
            "2026-12-11T00:00:00Z | Independent review |",
            md,
        )
        self.assertNotIn("@github-actions", md)

        solo = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [pr(31, "solo", created="2026-12-10T00:00:00Z")],
            "open_issues": [],
            "merged_prs": [{"number": 93, "merged_at": "2026-12-16T06:00:00Z", "author": " padded ", "files": []}],
        }
        solo_metrics = rsi.compute_rsi_metrics(solo, now=now)
        self.assertEqual(solo_metrics.merged_pr_authors, ["padded"])
        self.assertTrue(solo_metrics.fair_queue[0]["newcomer"])
        self.assertFalse(any(
            "lead the Fair Queueing first-review order" in rec or "prioritize their first review" in rec
            for rec in solo_metrics.recommendations
        ))

        unknown = {
            "repo": "other/repo",
            "generated_at": "2026-12-16T12:00:00Z",
            "open_prs": [pr(32, "")],
            "open_issues": [],
            "merged_prs": [],
        }
        unknown_metrics = rsi.compute_rsi_metrics(unknown, now=now)
        self.assertEqual(unknown_metrics.wip_prs_by_author, [("unknown", 1, 0)])
        self.assertFalse(unknown_metrics.fair_queue[0]["newcomer"])
        self.assertIn("| 未知作者 | 1 | 0 | 1 | 100.0% |", rsi.render_rsi_markdown(unknown_metrics))


if __name__ == "__main__":
    unittest.main()
