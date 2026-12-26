"""Regression tests for the shared local and CI verification commands."""

import contextlib
import io
import os
import subprocess
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest.mock import call, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import verify_all  # noqa: E402
from verification import audit_source_quotes, repo_layout  # noqa: E402


class VerifyAllTests(unittest.TestCase):
    def setUp(self) -> None:
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        stack.enter_context(contextlib.redirect_stdout(io.StringIO()))
        self.run = stack.enter_context(patch.object(verify_all.subprocess, "run"))
        self.run.return_value.returncode = 0
        self.git = stack.enter_context(patch.object(verify_all.subprocess, "check_output"))

    def commands(self) -> list[tuple[str, ...]]:
        for invocation in self.run.call_args_list:
            self.assertEqual(invocation.args[0][0], sys.executable)
            self.assertEqual(invocation.kwargs["cwd"], verify_all.ROOT)
        return [tuple(invocation.args[0][1:]) for invocation in self.run.call_args_list]

    def test_local_matches_ci_verification_stages(self) -> None:
        self.assertEqual(verify_all.main(["--no-base"]), 0)
        local = self.commands()
        self.assertEqual(local, [
            ("scripts/sync_registry.py", "--check-topic"),
            ("scripts/build_skeleton.py", "--check-topic"),
            ("scripts/defect_findings.py", "--check"),
            ("scripts/build_defect_ledger.py", "--check-topic"),
            ("scripts/verification/repo_layout.py", "--check", "--base", ""),
            ("scripts/generated_hotspots.py", "--check-topic"),
            ("scripts/article_dedup_index.py", "--check-topic"),
            ("scripts/build_site.py", "--check-topic", "--check-links"),
            ("scripts/check_time_period_hygiene.py", "--check-topic"),
            ("scripts/check_anti_false_negative.py", "--check-topic"),
            ("scripts/verification/audit_source_quotes.py", "--check-topic"),
            ("scripts/search_boundaries.py", "--check"),
            ("scripts/sync_contributors.py", "--check"),
            ("scripts/check_department_builds.py",),
            ("scripts/verify.py",),
            ("scripts/verify_national.py",),
            ("scripts/verify_norm_verify_audit.py",),
        ])
        self.run.reset_mock()
        # Push CI keeps the layout ratchet against HEAD^1, unlike local --no-base.
        push_topic = local[:4] + [("scripts/verification/repo_layout.py", "--check")] + local[5:7]
        workflow = (verify_all.ROOT / ".github/workflows/ci.yml").read_text(encoding="utf-8")
        for light in (True, False):
            self.run.reset_mock()
            with patch.dict(os.environ, GITHUB_EVENT_NAME="push"):
                for step in workflow.split("      - name:"):
                    if "steps.changes.outputs.docs_only == 'true'" in step and not light:
                        continue
                    if "steps.changes.outputs.docs_only != 'true'" in step and light:
                        continue
                    for line in step.splitlines():
                        _, found, args = line.partition("python3 scripts/verify_all.py ")
                        if found:
                            self.assertEqual(verify_all.main(args.split()), 0)
            generated = [
                ("scripts/build_skeleton.py", "--exclude-global"),
                ("scripts/build_site.py", "--exclude-phase3"),
            ]
            observed = self.commands()
            if light:
                self.assertCountEqual(observed[:7], push_topic)
                self.assertEqual(observed[7:9], generated)
                self.assertCountEqual(observed[9:], local[7:13])
            else:
                self.assertEqual(observed[:2], generated)
                self.assertCountEqual(observed[2:9], push_topic)
                self.assertCountEqual(observed[9:15], local[7:13])
                self.assertEqual(observed[15:], local[13:-3] + [
                    ("scripts/verify.py", "--external-regressions"),
                    ("scripts/verify_national.py",),
                    ("scripts/verify_norm_verify_audit.py",),
                ])
        self.git.assert_not_called()

    def test_local_base_is_explicit_and_forwarded_only_to_topic_checks(self) -> None:
        self.git.return_value = "a" * 40 + "\n"
        self.assertEqual(verify_all.main(["--base", "origin/main"]), 0)
        self.git.assert_called_once_with(
            ["git", "rev-parse", "--verify", "--end-of-options", "origin/main^{commit}"],
            cwd=verify_all.ROOT, text=True,
        )
        self.assertEqual([cmd[0] for cmd in self.commands() if "--base" in cmd],
                         ["scripts/sync_registry.py", "scripts/build_skeleton.py",
                          "scripts/build_defect_ledger.py",
                          "scripts/verification/repo_layout.py",
                          "scripts/generated_hotspots.py", "scripts/article_dedup_index.py",
                          "scripts/build_site.py", "scripts/check_time_period_hygiene.py",
                          "scripts/check_anti_false_negative.py",
                          "scripts/verification/audit_source_quotes.py"])
        for cmd in self.commands():
            if "--check-topic" in cmd:
                self.assertEqual(cmd[-2:], ("--base", "a" * 40))
        self.assertEqual(
            [cmd for cmd in self.commands() if cmd[0] == "scripts/verification/repo_layout.py"],
            [("scripts/verification/repo_layout.py", "--check", "--base", "a" * 40)],
        )
        self.run.reset_mock()
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as missing:
            verify_all.main([])
        self.assertEqual(missing.exception.code, 2)
        self.run.assert_not_called()

    def test_pr_stages_use_the_actual_merge_first_parent(self) -> None:
        self.git.side_effect = ["b" * 40 + "\n", "a" * 40 + "\n"] * 2
        with patch.dict(os.environ, GITHUB_EVENT_NAME="pull_request"):
            for stage in ("topic", "checks"):
                self.assertEqual(verify_all.main(["--stage", stage, "--ci"]), 0)
        self.assertEqual(self.git.call_args_list, [
            call(["git", "rev-parse", "--verify", "--end-of-options", f"HEAD^{n}^{{commit}}"],
                 cwd=verify_all.ROOT, text=True)
            for n in (2, 1, 2, 1)
        ])
        self.assertCountEqual(self.commands()[:7], [
            ("scripts/sync_registry.py", "--check-topic", "--base", "a" * 40),
            ("scripts/build_skeleton.py", "--check-topic", "--base", "a" * 40),
            ("scripts/defect_findings.py", "--check"),
            ("scripts/build_defect_ledger.py", "--check-topic", "--base", "a" * 40),
            ("scripts/verification/repo_layout.py", "--check", "--base", "a" * 40),
            ("scripts/generated_hotspots.py", "--check-topic", "--base", "a" * 40, "--ci"),
            ("scripts/article_dedup_index.py", "--check-topic", "--base", "a" * 40),
        ])
        self.assertCountEqual(self.commands()[7:], [
            ("scripts/build_site.py", "--check-topic", "--check-links", "--base", "a" * 40),
            ("scripts/check_time_period_hygiene.py", "--check-topic", "--base", "a" * 40),
            ("scripts/check_anti_false_negative.py", "--check-topic", "--base", "a" * 40),
            ("scripts/verification/audit_source_quotes.py", "--check-topic", "--base", "a" * 40),
            ("scripts/search_boundaries.py", "--check"),
            ("scripts/sync_contributors.py", "--check"),
        ])

    def test_parallel_ci_checks_require_every_result(self):
        with patch.dict(os.environ, GITHUB_EVENT_NAME="push"):
            for stage in ("topic", "checks"):
                commands = verify_all.STAGES[stage]
                for failed, *_ in commands:
                    self.run.reset_mock()
                    def run(cmd, cwd):
                        return subprocess.CompletedProcess(cmd, 7 if cmd[1] == f"scripts/{failed}" else 0)
                    self.run.side_effect = run
                    self.assertEqual(verify_all.main(["--ci", "--stage", stage]), 7)
                    self.assertEqual(self.run.call_count, len(commands))

    def test_local_hotspot_exception_is_narrow_and_unavailable_in_ci(self) -> None:
        self.git.return_value = "a" * 40 + "\n"
        self.assertEqual(verify_all.main(["--base", "main", "--allow-hotspots"]), 0)
        commands = [cmd[0] for cmd in self.commands()]
        self.assertEqual([cmd for cmd in self.commands() if "--allow-hotspots" in cmd], [
            ("scripts/generated_hotspots.py", "--check-topic", "--base", "a" * 40, "--allow-hotspots")
        ])
        self.assertIn("scripts/article_dedup_index.py", commands)
        self.assertIn("scripts/verification/repo_layout.py", commands)
        self.assertIn("scripts/verify.py", commands)
        for mode in ("--ci", "--no-base"):
            with self.subTest(mode=mode), contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
                verify_all.main([mode, "--allow-hotspots"])

    def test_dispatched_wall_check_uses_single_parent(self) -> None:
        self.git.return_value = "c" * 40 + "\n"
        with patch.dict(os.environ, GITHUB_EVENT_NAME="workflow_dispatch"):
            self.assertEqual(verify_all.main(["--stage", "topic", "--ci"]), 0)
        self.git.assert_called_once_with(
            ["git", "rev-parse", "--verify", "--end-of-options", "HEAD^1^{commit}"],
            cwd=verify_all.ROOT, text=True,
        )
        self.assertCountEqual(self.commands(), [
            ("scripts/sync_registry.py", "--check-topic", "--base", "c" * 40),
            ("scripts/build_skeleton.py", "--check-topic", "--base", "c" * 40),
            ("scripts/defect_findings.py", "--check"),
            ("scripts/build_defect_ledger.py", "--check-topic", "--base", "c" * 40),
            ("scripts/verification/repo_layout.py", "--check", "--base", "c" * 40),
            ("scripts/generated_hotspots.py", "--check-topic", "--base", "c" * 40, "--ci"),
            ("scripts/article_dedup_index.py", "--check-topic", "--base", "c" * 40),
        ])

    def test_no_base_skips_parent_lookup_but_keeps_layout_check(self) -> None:
        self.assertEqual(verify_all.main(["--stage", "topic", "--no-base"]), 0)
        self.git.assert_not_called()
        layout = next(cmd for cmd in self.commands() if cmd[0] == "scripts/verification/repo_layout.py")
        self.assertIn("--check", layout)
        with patch.object(repo_layout, "tracked_paths", return_value=[]), \
                patch.object(repo_layout, "load_base_ratchet") as load, \
                patch.object(repo_layout, "check_layout", return_value=[]) as check:
            self.assertEqual(repo_layout.main(layout[1:]), 0)
        load.assert_not_called()
        check.assert_called_once()
        self.assertIsNone(check.call_args.kwargs["base_ratchet"])

    def test_push_topic_layout_check_relies_on_default_base(self) -> None:
        with patch.dict(os.environ, GITHUB_EVENT_NAME="push"):
            self.assertEqual(verify_all.main(["--stage", "topic", "--ci"]), 0)
        self.git.assert_not_called()
        self.assertCountEqual(self.commands(), [
            ("scripts/sync_registry.py", "--check-topic"),
            ("scripts/build_skeleton.py", "--check-topic"),
            ("scripts/defect_findings.py", "--check"),
            ("scripts/build_defect_ledger.py", "--check-topic"),
            ("scripts/verification/repo_layout.py", "--check"),
            ("scripts/generated_hotspots.py", "--check-topic"),
            ("scripts/article_dedup_index.py", "--check-topic"),
        ])
        self.assertEqual([cmd for cmd in self.commands() if "--base" in cmd], [])

    def test_pr_without_merge_checkout_fails_before_checks(self) -> None:
        self.git.side_effect = subprocess.CalledProcessError(128, "git")
        with patch.dict(os.environ, GITHUB_EVENT_NAME="pull_request"):
            with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as invalid:
                verify_all.main(["--stage", "topic", "--ci"])
        self.assertEqual(invalid.exception.code, 2)
        self.run.assert_not_called()

    def test_child_failure_is_returned_and_stops_later_commands(self) -> None:
        self.run.side_effect = [subprocess.CompletedProcess([], 0), subprocess.CompletedProcess([], 7)]
        self.assertEqual(verify_all.main(["--no-base"]), 7)
        self.assertEqual(self.commands(), [
            ("scripts/sync_registry.py", "--check-topic"),
            ("scripts/build_skeleton.py", "--check-topic"),
        ])


class VerifyAllSourceQuotesIntegrationTests(unittest.TestCase):
    def test_stage_checks_real_subprocess_runs_audit_source_quotes_in_no_base_push_and_base_modes(self) -> None:
        self.assertIn(("verification/audit_source_quotes.py", "--check-topic"), verify_all.STAGES["checks"])
        real_run = subprocess.run

        for label, env, argv in (
            ("local_no_base", {}, ["--stage", "checks", "--no-base"]),
            ("ci_push", {"GITHUB_EVENT_NAME": "push"}, ["--stage", "checks", "--ci"]),
            ("local_base_head", {}, ["--stage", "checks", "--base", "HEAD"]),
        ):
            with self.subTest(mode=label):
                executed: list[tuple[list[str], int, str]] = []

                def dispatch(cmd, cwd=None, **kwargs):
                    if cmd[0] == sys.executable and len(cmd) > 1:
                        if cmd[1] == "scripts/verification/audit_source_quotes.py":
                            proc = real_run(cmd, cwd=cwd, capture_output=True, text=True, encoding="utf-8")
                            executed.append((cmd, proc.returncode, proc.stdout + proc.stderr))
                            return proc
                        return subprocess.CompletedProcess(cmd, 0)
                    return real_run(cmd, cwd=cwd, **kwargs)

                with (
                    patch.dict(os.environ, env, clear=False),
                    patch.object(verify_all.subprocess, "run", side_effect=dispatch),
                    contextlib.redirect_stdout(io.StringIO()),
                ):
                    rc = verify_all.main(argv)

                self.assertEqual(rc, 0)
                self.assertEqual(len(executed), 1)
                cmd, child_rc, output = executed[0]
                self.assertEqual(child_rc, 0, output)
                if label == "local_base_head":
                    self.assertIn("--base", cmd)
                    self.assertIn("no committed CnLaw/CnLawNormVerify .lean changes (skip)", output)
                else:
                    self.assertNotIn("--base", cmd)
                    self.assertIn("skipped (no --base provided; push/main mode)", output)

    def test_stage_checks_propagates_pass_and_fail_from_audit_source_quotes_on_real_git_pr(self) -> None:
        import normverify_scaffold as ns

        sections = {("cn_02_043", "23"): (["1", "2"], "法律/监察法/第023条.md")}
        p1 = types.SimpleNamespace(text="第一款原文内容。", items=[])
        p2 = types.SimpleNamespace(text="第二款原文内容。", items=[])
        art = types.SimpleNamespace(paragraphs=[p1, p2], article_no="23")
        fake_res = types.SimpleNamespace(edition="2024-12-25", effective_date="2025-06-01", articles={"23": art})
        good_line = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "第一款原文内容。"'
        legacy_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "1"⟩, "存量旧错引文"'
        new_bad = '⟨.registered "cn_02_043", "2025-06-01", 23, "2"⟩, "本PR新增错引文"'

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)

            def git(*args: str) -> str:
                return subprocess.check_output(
                    [
                        "git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                        "-c", "commit.gpgSign=false", *args,
                    ],
                    cwd=root, text=True,
                ).strip()

            git("init", "-q", "-b", "main")
            (root / "CnLaw/Semantics").mkdir(parents=True)
            (root / "CnLaw/Semantics/Legacy.lean").write_text(legacy_bad + "\n", encoding="utf-8", newline="\n")
            (root / "CnLaw/Semantics/Topic.lean").write_text(good_line + "\n", encoding="utf-8", newline="\n")
            git("add", ".")
            git("commit", "-qm", "base")
            base_sha = git("rev-parse", "HEAD")

            def make_pr_merge(topic_text: str) -> None:
                git("checkout", "-q", "-B", "topic", base_sha)
                (root / "CnLaw/Semantics/Topic.lean").write_text(topic_text, encoding="utf-8", newline="\n")
                git("add", "CnLaw/Semantics/Topic.lean")
                git("commit", "-qm", "topic")
                pr_head = git("rev-parse", "HEAD")
                tree = git("rev-parse", "HEAD^{tree}")
                merge_sha = git("commit-tree", tree, "-p", base_sha, "-p", pr_head, "-m", "merge")
                git("checkout", "-q", "--detach", merge_sha)

            real_run = subprocess.run

            def run_stage(argv: list[str], env: dict[str, str]) -> tuple[int, str]:
                captured = io.StringIO()

                def dispatch(cmd, cwd=None, **kwargs):
                    if cmd[0] == sys.executable and len(cmd) > 1:
                        if cmd[1] == "scripts/verification/audit_source_quotes.py":
                            with contextlib.redirect_stdout(captured), contextlib.redirect_stderr(captured):
                                code = audit_source_quotes.main([*cmd[2:], "--root", str(root)])
                            return subprocess.CompletedProcess(cmd, code)
                        return subprocess.CompletedProcess(cmd, 0)
                    return real_run(cmd, cwd=cwd, **kwargs)

                with (
                    patch.object(verify_all, "ROOT", root),
                    patch.object(audit_source_quotes, "skeleton", return_value=sections),
                    patch.object(ns, "resolve_official_articles", return_value=fake_res),
                    patch.object(verify_all.subprocess, "run", side_effect=dispatch),
                    patch.dict(os.environ, env, clear=False),
                    contextlib.redirect_stdout(io.StringIO()),
                ):
                    rc = verify_all.main(argv)
                return rc, captured.getvalue()

            # 1) Clean PR merge commit (grandfathered legacy_bad untouched) -> CI PR checks pass (0)
            make_pr_merge("-- clean edit\n" + good_line + "\n")
            rc_clean, out_clean = run_stage(["--stage", "checks", "--ci"], {"GITHUB_EVENT_NAME": "pull_request"})
            self.assertEqual(rc_clean, 0, out_clean)
            self.assertIn("new quote-mismatch=0", out_clean)

            # 2) PR merge introducing new bad quote -> CI PR checks fail closed (1)
            make_pr_merge(good_line + "\n" + new_bad + "\n")
            rc_bad, out_bad = run_stage(["--stage", "checks", "--ci"], {"GITHUB_EVENT_NAME": "pull_request"})
            self.assertEqual(rc_bad, 1, out_bad)
            self.assertIn("[new-quote-mismatch]", out_bad)

            # 3) Local --base main on same bad commit -> fail closed (1)
            rc_local_bad, out_local_bad = run_stage(["--stage", "checks", "--base", base_sha], {})
            self.assertEqual(rc_local_bad, 1, out_local_bad)
            self.assertIn("[new-quote-mismatch]", out_local_bad)

            # 4) Push CI mode & local --no-base skip gracefully (0) even with pre-existing bad quotes
            rc_push, out_push = run_stage(["--stage", "checks", "--ci"], {"GITHUB_EVENT_NAME": "push"})
            self.assertEqual(rc_push, 0, out_push)
            self.assertIn("skipped (no --base provided; push/main mode)", out_push)
            rc_nobase, out_nobase = run_stage(["--stage", "checks", "--no-base"], {})
            self.assertEqual(rc_nobase, 0, out_nobase)
            self.assertIn("skipped (no --base provided; push/main mode)", out_nobase)
