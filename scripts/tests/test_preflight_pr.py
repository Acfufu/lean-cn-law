"""Offline unit tests for scripts/preflight_pr.py."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import preflight_pr  # noqa: E402


class PreflightHygieneTests(unittest.TestCase):
    def test_uncommitted_semantics_file_fails_hygiene(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text("theorem ok : True := trivial\n", encoding="utf-8", newline="\n")
            res = preflight_pr.check_hygiene(
                root,
                {
                    "committed": [],
                    "uncommitted": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
                    "all": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
                },
            )
            self.assertEqual(res.status, "FAIL")
            self.assertTrue(any("Uncommitted changes under CnLaw/Semantics/" in item for item in res.items))

    def test_bom_crlf_hotspot_and_missing_bilingual_pair_fail(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            p1 = root / "docs/mapping/social/demo.md"
            p1.parent.mkdir(parents=True, exist_ok=True)
            p1.write_bytes(b"\xef\xbb\xbf# Demo\r\n")
            p2 = root / "CnLaw.lean"
            p2.write_text("import CnLaw.Kernel.Basic\n", encoding="utf-8", newline="\n")
            res = preflight_pr.check_hygiene(
                root,
                {
                    "committed": ["docs/mapping/social/demo.md", "CnLaw.lean"],
                    "uncommitted": [],
                    "all": ["docs/mapping/social/demo.md", "CnLaw.lean"],
                },
            )
            self.assertEqual(res.status, "FAIL")
            joined = "\n".join(res.items)
            self.assertIn("UTF-8 BOM", joined)
            self.assertIn("CRLF", joined)
            self.assertIn("hotspot", joined)
            self.assertIn("docs/en/mapping/social/demo.md", joined)

    def test_clean_bilingual_committed_changes_pass_hygiene(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for rel in (
                "CnLaw/Semantics/Social/Demo/Rule.lean",
                "docs/mapping/social/demo.md",
                "docs/en/mapping/social/demo.md",
            ):
                p = root / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text("ok\n", encoding="utf-8", newline="\n")
            res = preflight_pr.check_hygiene(
                root,
                {
                    "committed": [
                        "CnLaw/Semantics/Social/Demo/Rule.lean",
                        "docs/mapping/social/demo.md",
                        "docs/en/mapping/social/demo.md",
                    ],
                    "uncommitted": [],
                    "all": [
                        "CnLaw/Semantics/Social/Demo/Rule.lean",
                        "docs/mapping/social/demo.md",
                        "docs/en/mapping/social/demo.md",
                    ],
                },
            )
            self.assertEqual(res.status, "PASS")


class StaticPitfallScannerTests(unittest.TestCase):
    def test_warns_on_established_only_factstatus_and_kleene_prose_contradiction(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text(
                "open CnLaw.Organization\n"
                "@[legal_model] def rule (a b : FactStatus) : FactStatus := a.and b\n"
                "theorem rule_iff (a b : FactStatus) : rule a b = .established ↔ a = .established ∧ b = .established := by\n"
                "  cases a <;> cases b <;> decide\n",
                encoding="utf-8",
                newline="\n",
            )
            doc = root / "docs/mapping/social/demo.md"
            doc.parent.mkdir(parents=True, exist_ok=True)
            doc.write_text(
                "# Demo\n\n任一项未定则整体返回未定。\n",
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(
                root, ["CnLaw/Semantics/Social/Demo/Rule.lean", "docs/mapping/social/demo.md"]
            )
            self.assertEqual(res.status, "WARN")
            joined = "\n".join(res.items)
            self.assertIn("= .negated ↔", joined)
            self.assertIn("strong Kleene", joined)

    def test_complete_three_valued_proof_and_qualified_prose_pass(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text(
                "open CnLaw.Organization\n"
                "@[legal_model] def rule (a b : FactStatus) : FactStatus := a.and b\n"
                "theorem rule_iff (a b : FactStatus) : rule a b = .established ↔ a = .established ∧ b = .established := by\n"
                "  exact FactStatus.and_eq_established_iff a b\n"
                "theorem rule_negated_iff (a b : FactStatus) : rule a b = .negated ↔ a = .negated ∨ b = .negated := by\n"
                "  exact FactStatus.and_eq_negated_iff a b\n",
                encoding="utf-8",
                newline="\n",
            )
            doc = root / "docs/mapping/social/demo.md"
            doc.parent.mkdir(parents=True, exist_ok=True)
            doc.write_text(
                "# Demo\n\n无明确否定且任一项未定时整体保持未定。\n",
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(
                root, ["CnLaw/Semantics/Social/Demo/Rule.lean", "docs/mapping/social/demo.md"]
            )
            self.assertEqual(res.status, "PASS", res.items)

    def test_legal_source_requires_top_level_theorem(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/SourceOnly.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            rel = "CnLaw/Semantics/Social/Demo/SourceOnly.lean"
            lean.write_text(
                '@[legal_source] def demoSource : LawSource.SourceText := by sorry\n',
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(root, [rel])
            self.assertEqual(res.status, "FAIL")
            self.assertTrue(any("@[legal_source]" in item for item in res.items))

            lean.write_text(
                '@[legal_source] def demoSource : LawSource.SourceText := by sorry\n'
                'theorem demo_check : True := True.intro\n',
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(root, [rel])
            self.assertNotEqual(res.status, "FAIL", res.items)

    def test_legal_source_ignores_inactive_declarations(self) -> None:
        source = "@[legal_source] def src := 1\n"
        proof = "theorem ok : True := True.intro\n"
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            rel = "CnLaw/Semantics/Social/Demo.lean"
            lean = root / rel
            lean.parent.mkdir(parents=True)
            for code, expected in [
                (source + "/- TODO:\n" + proof + "-/\n", "FAIL"),
                (source + "/- outer /- nested -/\n" + proof + "-/\n", "FAIL"),
                (source + 'def s := r#"\n' + proof + '"#\n', "FAIL"),
                (source + "-- " + proof, "FAIL"),
                (source + 'def s := "note\n' + proof + '"\n', "FAIL"),
                (source + "def theoremLike := 2\n", "FAIL"),
                ("/- outer /- nested -/\n" + source + "-/\n", "PASS"),
                ("-- " + source, "PASS"),
                ('def s := "@[legal_source] def fake := 1"\n', "PASS"),
                ("@[legal_source, inline]\ndef src := 1\n", "FAIL"),
                ("@[inline] @[legal_source]\ndef src := 1\n@[simp] private " + proof, "PASS"),
                (source + "/- example -/ " + proof, "PASS"),
            ]:
                with self.subTest(code=code):
                    lean.write_text(code, encoding="utf-8", newline="\n")
                    result = preflight_pr.scan_static_pitfalls(root, [rel])
                    self.assertEqual(result.status, expected, result.items)

    def test_legal_auxiliary_bypass_fails_static_scan(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Bypass.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text(
                '@[legal_auxiliary "a"] def f1 : Nat := 1\n'
                '@[legal_auxiliary "b"] def f2 : Nat := 2\n'
                '@[legal_auxiliary "c"] def f3 : Nat := 3\n',
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(root, ["CnLaw/Semantics/Social/Demo/Bypass.lean"])
            self.assertEqual(res.status, "FAIL")
            self.assertTrue(any("0 `@[legal_model]`" in item for item in res.items))

    def test_coverage_overlap_warning_against_existing_shards(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            cov = root / "data/semantic_coverage"
            cov.mkdir(parents=True, exist_ok=True)
            (cov / "existing.json").write_text(
                json.dumps([{"law_id": "cn_04_026", "article": "68", "module": "M", "theorem": "t1"}]) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            (cov / "new_pr.json").write_text(
                json.dumps([{"law_id": "cn_04_026", "article": "68", "module": "M2", "theorem": "t2"}]) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            res = preflight_pr.scan_static_pitfalls(root, ["data/semantic_coverage/new_pr.json"])
            self.assertEqual(res.status, "WARN")
            self.assertTrue(any("cn_04_026#68" in item for item in res.items))


class PreflightOrchestrationTests(unittest.TestCase):
    def write_mutation(self, cmd, records, *, plan=None):
        self.assertIn("--check-downstream", cmd)
        if plan is None:
            plan = ["CnLaw/Consumer.lean"]
        report = dict(module_rel=cmd[cmd.index("--file") + 1], baseline_ok=True,
                      downstream_importers=plan, baseline_downstream_checked=plan,
                      candidates_generated=len(records), mutants=records,
                      summary=preflight_pr.mutation._summarize_records(records))
        Path(cmd[cmd.index("--json-out") + 1]).write_text(json.dumps(report), encoding="utf-8")

    def test_mutation_evidence_and_downstream(self):
        consumer = "CnLaw/Consumer.lean"
        survivor = dict(status="SURVIVED", kill_stage="none", reason_category="all_theorems_passed",
                        downstream_checked=[consumer], killed_by_declarations=[])
        invalid = dict(status="INVALID", kill_stage="none", reason_category="timeout",
                       downstream_checked=[], killed_by_declarations=[])
        killed = dict(status="KILLED", kill_stage="downstream", reason_category="downstream_proof_rejected",
                      downstream_checked=[consumer], killed_by_module=consumer, killed_by_declarations=["guard"])
        for records, strict, expected in [
            ([], False, "WARN"), ([invalid, invalid], False, "WARN"),
            ([], True, "FAIL"), ([invalid, invalid], True, "FAIL"),
            ([killed], False, "PASS"), ([killed, invalid], False, "WARN"),
            ([killed], True, "PASS"), ([killed, invalid], True, "WARN"),
            ([survivor], False, "WARN"), ([survivor], True, "FAIL"),
            ([dict(survivor, downstream_checked=[])], False, "FAIL"),
            ([dict(killed, killed_by_declarations=[])], False, "FAIL"),
            ([dict(killed, killed_by_declarations=[])], True, "FAIL"),
        ]:
            def fake_run(cmd, cwd):
                self.write_mutation(cmd, records)
                return 0, "survived=0"

            with self.subTest(records=records, strict=strict), \
                    patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run):
                result = preflight_pr.check_mutations(ROOT, ["Rule.lean"], 24, 2, strict)
                self.assertEqual(result.status, expected, result)

    def test_invalid_downstream_plan_fails_even_without_mutants(self):
        for plan in ([" "], ["A.lean", "A.lean"]):
            def fake_run(cmd, cwd):
                self.write_mutation(cmd, [], plan=plan)
                return 0, ""

            with self.subTest(plan=plan), patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run):
                result = preflight_pr.check_mutations(ROOT, ["Rule.lean"], 24, 2, False)
                self.assertEqual(result.status, "FAIL", result)
                self.assertIn("downstream_importers", result.items[0])

    def test_missing_mutation_report_or_failed_command_is_not_a_warning(self):
        for rc in (0, 1):
            with patch.object(preflight_pr, "_run_subprocess", return_value=(rc, "survived=0")):
                result = preflight_pr.check_mutations(ROOT, ["Rule.lean"], 24, 2, False)
                self.assertEqual(result.status, "FAIL")

    def test_bilingual_contrast_is_visible_but_non_blocking(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            paths = ["docs/mapping/topic/demo.md", "docs/en/mapping/topic/demo.md"]
            for rel, text in zip(paths, ["结果待核", "Result is negated."]):
                target = root / rel
                target.parent.mkdir(parents=True)
                header = "个人罚款(元)" if rel == paths[0] else "Individual fine (CNY)"
                target.write_text(f"| Article | Rule | {header} |\n|---|---|---|\n"
                                  f"| Art. 2 | {text} | 1–3 |\n", encoding="utf-8", newline="\n")
            changes = {"all": paths, "mapping": paths, "committed": paths, "uncommitted": []}
            with (
                patch.object(preflight_pr, "resolve_base_sha", return_value="a" * 40),
                patch.object(preflight_pr, "collect_git_changes", return_value=changes),
                patch.object(preflight_pr, "_run_subprocess", return_value=(0, "")),
            ):
                code, results = preflight_pr.run_preflight(root, "origin/main", fast=True, fail_on_survived=True)
            self.assertEqual(code, 0, results)
            check = next(r for r in results if r.name == "mapping_semantics")
            self.assertEqual(check.status, "WARN")
            self.assertIn("outcome", check.items[0])

    def test_head_classification_in_fast_and_full_preflight(self) -> None:
        path = "tests/semantics/ImpactAssessment.lean"
        example = "CnLaw/Examples/Agreement.lean"
        command = [sys.executable, "scripts/verify_coverage.py", "--check-classification", "--ref", "HEAD"]
        for fast in (False, True):
            for committed, dirty, rc, status in (
                ([path], [], 1, "FAIL"),
                ([example], [], 0, "PASS"),
                (["deleted.lean"], [], 0, "PASS"),
                (["old.lean", "new.txt"], [], 0, "PASS"),
                (["old.txt", path], [path], 2, "FAIL"),
                ([example], [path], 0, "PASS"),
                ([], [path], 0, "SKIP"),
                (["docs/notes.md"], [path], 0, "SKIP"),
                (["docs/notes.md"], [], 0, "SKIP"),
            ):
                with self.subTest(fast=fast, committed=committed, dirty=dirty), tempfile.TemporaryDirectory() as tmp:
                    root = Path(tmp)
                    if path in committed and not dirty:
                        target = root / path
                        target.parent.mkdir(parents=True)
                        target.write_text("example : True := trivial\n", encoding="utf-8")
                    changes = {
                        "committed": committed, "uncommitted": dirty,
                        "all": sorted(set(committed + dirty)), "mapping": [],
                    }

                    def run(cmd, cwd):
                        if "scripts/verify_coverage.py" in cmd:
                            self.assertEqual(cwd, root)
                            return rc, f"RuntimeError: Unclassified .lean files:\n  {path}\n" if rc else ""
                        return 0, ""

                    with (
                        patch.object(preflight_pr, "resolve_base_sha", return_value="a" * 40),
                        patch.object(preflight_pr, "collect_git_changes", return_value=changes),
                        patch.object(preflight_pr, "_run_subprocess", side_effect=run) as runner,
                    ):
                        code, results = preflight_pr.run_preflight(root, "main", fast=fast)
                    calls = [c.args[0] for c in runner.call_args_list]
                    coverage = [cmd for cmd in calls if "scripts/verify_coverage.py" in cmd]
                    self.assertEqual(coverage, [] if status == "SKIP" else [command])
                    verify = next(cmd for cmd in calls if "scripts/verify_all.py" in cmd)
                    self.assertEqual("--stage" in verify, fast)
                    check = next(r for r in results if r.name == "coverage_classification")
                    self.assertEqual(check.status, status)
                    self.assertEqual(code, 1 if rc else 0, results)
                    if dirty:
                        self.assertIn("Uncommitted Lean changes are excluded", check.detail)
                    if rc:
                        self.assertIn(f"exit {rc}", check.detail)
                        self.assertIn(path, "\n".join(check.items))

    def test_source_quote_fidelity_check_pass_fail_and_skip(self) -> None:
        base_changes = {
            "mapping": [],
            "committed": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
            "uncommitted": [],
            "all": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
        }
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text("@[legal_model] def ok : Nat := 1\n", encoding="utf-8", newline="\n")

            for rc, out, expected_status in (
                (0, "Offline source-quote check ... new quote-mismatch=0\n", "PASS"),
                (1, "[new-quote-mismatch] ×1 Demo 第1条 1：引文未见于所引本条现行原文（错句…）\n", "FAIL"),
                (2, "[source-error] cn_02_043 固定语料未能通过解析/哈希校验（fail-closed）：sha256 mismatch\n", "FAIL"),
            ):
                seen_cmds: list[list[str]] = []

                def fake_run(cmd: list[str], cwd: Path, _rc: int = rc, _out: str = out) -> tuple[int, str]:
                    seen_cmds.append(cmd)
                    if "audit_source_quotes.py" in " ".join(cmd):
                        return _rc, _out
                    if "--json-out" in cmd:
                        self.write_mutation(cmd, [])
                    return 0, "survived=0\n"

                with (
                    patch.object(preflight_pr, "resolve_base_sha", return_value="b" * 40),
                    patch.object(preflight_pr, "collect_git_changes", return_value=base_changes),
                    patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run),
                ):
                    _, results = preflight_pr.run_preflight(root, "origin/main", fast=True)
                sq_calls = [c for c in seen_cmds if "audit_source_quotes.py" in " ".join(c)]
                self.assertEqual(len(sq_calls), 1)
                self.assertIn("--check-topic", sq_calls[0])
                self.assertEqual(sq_calls[0][-2:], ["--base", "b" * 40])
                check = next(r for r in results if r.name == "source_quote_fidelity")
                self.assertEqual(check.status, expected_status)
                if expected_status == "FAIL":
                    self.assertTrue(
                        check.items
                        and (check.items[0].startswith("[new-quote-mismatch]") or check.items[0].startswith("[source-error]"))
                    )

            non_lean_changes = dict(base_changes, committed=["docs/ROADMAP.md"], all=["docs/ROADMAP.md"])
            with (
                patch.object(preflight_pr, "resolve_base_sha", return_value="b" * 40),
                patch.object(preflight_pr, "collect_git_changes", return_value=non_lean_changes),
                patch.object(preflight_pr, "_run_subprocess") as sub,
            ):
                sub.return_value = (0, "")
                _, results = preflight_pr.run_preflight(root, "origin/main", fast=True)
            sq_check = next(r for r in results if r.name == "source_quote_fidelity")
            self.assertEqual(sq_check.status, "SKIP")
            for call_args in sub.call_args_list:
                self.assertNotIn("audit_source_quotes.py", " ".join(call_args.args[0]))

    def test_source_quote_fidelity_fast_vs_full_deduplication_and_parity(self) -> None:
        base_changes = {
            "mapping": [],
            "committed": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
            "uncommitted": [],
            "all": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
        }
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text("@[legal_model] def ok : Nat := 1\n", encoding="utf-8", newline="\n")

            cases = [
                (
                    "full_verify_all_passes_no_double_exec",
                    False,
                    0,
                    "",
                    0,
                    "",
                    0,
                    "PASS",
                    0,
                ),
                (
                    "full_verify_all_fails_inside_quote_check_no_double_exec",
                    False,
                    1,
                    "Offline source-quote check on 1 changed .lean file(s): 1 static citation(s), 1 compared against current edition (0 ok); new quote-mismatch=1, unchanged pre-existing bad=0, source-error=0\n"
                    "[new-quote-mismatch] ×1 Rule.lean:1 cn_02_043 第23条 1：引文未见于所引本条现行原文（错句…）\n",
                    0,
                    "",
                    0,
                    "FAIL",
                    1,
                ),
                (
                    "full_verify_all_passes_quote_check_then_fails_later_no_double_exec",
                    False,
                    1,
                    "Offline source-quote check on 1 changed .lean file(s): 1 static citation(s), 1 compared against current edition (1 ok); new quote-mismatch=0, unchanged pre-existing bad=0, source-error=0\n"
                    "verify.py failed later\n",
                    0,
                    "",
                    0,
                    "PASS",
                    1,
                ),
                (
                    "full_verify_all_fails_before_checks_falls_back_to_direct_quote_check",
                    False,
                    1,
                    "sync_registry.py failed in topic stage\n",
                    1,
                    "[new-quote-mismatch] ×1 Rule.lean:1 cn_02_043 第23条 1：引文未见于所引本条现行原文（错句…）\n",
                    1,
                    "FAIL",
                    1,
                ),
                (
                    "fast_mode_invokes_quote_check_directly",
                    True,
                    0,
                    "",
                    0,
                    "Offline source-quote check on 1 changed .lean file(s): 1 static citation(s), 1 compared against current edition (1 ok); new quote-mismatch=0, unchanged pre-existing bad=0, source-error=0\n",
                    1,
                    "PASS",
                    0,
                ),
            ]

            for (
                label,
                fast,
                va_rc,
                va_out,
                direct_rc,
                direct_out,
                expected_direct_calls,
                expected_sq_status,
                expected_code,
            ) in cases:
                with self.subTest(case=label):
                    seen_cmds: list[list[str]] = []

                    def fake_run(
                        cmd: list[str],
                        cwd: Path,
                        _va_rc: int = va_rc,
                        _va_out: str = va_out,
                        _d_rc: int = direct_rc,
                        _d_out: str = direct_out,
                    ) -> tuple[int, str]:
                        seen_cmds.append(cmd)
                        joined = " ".join(cmd)
                        if "scripts/verify_all.py" in joined:
                            return _va_rc, _va_out
                        if "audit_source_quotes.py" in joined:
                            return _d_rc, _d_out
                        if "--json-out" in cmd:
                            self.write_mutation(cmd, [])
                        return 0, "survived=0\n"

                    with (
                        patch.object(preflight_pr, "resolve_base_sha", return_value="b" * 40),
                        patch.object(preflight_pr, "collect_git_changes", return_value=base_changes),
                        patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run),
                    ):
                        code, results = preflight_pr.run_preflight(
                            root, "origin/main", fast=fast, skip_mutation=True
                        )

                    sq_calls = [c for c in seen_cmds if "audit_source_quotes.py" in " ".join(c)]
                    self.assertEqual(len(sq_calls), expected_direct_calls, seen_cmds)
                    if expected_direct_calls:
                        self.assertEqual(
                            sq_calls[0][1:],
                            ["scripts/verification/audit_source_quotes.py", "--check-topic", "--base", "b" * 40],
                        )
                    sq_check = next(r for r in results if r.name == "source_quote_fidelity")
                    self.assertEqual(sq_check.status, expected_sq_status, sq_check)
                    self.assertEqual(code, expected_code, results)
                    if expected_sq_status == "FAIL":
                        self.assertTrue(
                            sq_check.items and sq_check.items[0].startswith("[new-quote-mismatch]"),
                            sq_check.items,
                        )

            # Full mode with non-Lean changes skips source_quote_fidelity with zero direct calls.
            non_lean_changes = dict(base_changes, committed=["docs/ROADMAP.md"], all=["docs/ROADMAP.md"])
            with (
                patch.object(preflight_pr, "resolve_base_sha", return_value="b" * 40),
                patch.object(preflight_pr, "collect_git_changes", return_value=non_lean_changes),
                patch.object(preflight_pr, "_run_subprocess", return_value=(0, "")) as sub,
            ):
                code, results = preflight_pr.run_preflight(root, "origin/main", fast=False, skip_mutation=True)
            self.assertEqual(code, 0, results)
            sq_check = next(r for r in results if r.name == "source_quote_fidelity")
            self.assertEqual(sq_check.status, "SKIP")
            for call_args in sub.call_args_list:
                self.assertNotIn("audit_source_quotes.py", " ".join(call_args.args[0]))

    def test_run_preflight_fast_chains_all_expected_checks(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lean = root / "CnLaw/Semantics/Social/Demo/Rule.lean"
            lean.parent.mkdir(parents=True, exist_ok=True)
            lean.write_text("@[legal_model] def ok : Nat := 1\n", encoding="utf-8", newline="\n")
            seen_cmds: list[list[str]] = []

            def fake_run(cmd: list[str], cwd: Path) -> tuple[int, str]:
                seen_cmds.append(cmd)
                if "--json-out" in cmd:
                    self.write_mutation(cmd, [])
                return 0, "survived=0\n"

            with (
                patch.object(preflight_pr, "resolve_base_sha", return_value="a" * 40),
                patch.object(
                    preflight_pr,
                    "collect_git_changes",
                    return_value={
                        "mapping": [],
                        "committed": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
                        "uncommitted": [],
                        "all": ["CnLaw/Semantics/Social/Demo/Rule.lean"],
                    },
                ),
                patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run),
            ):
                code, results = preflight_pr.run_preflight(root, "origin/main", fast=True)

            self.assertEqual(code, 0, results)
            self.assertIn(("mapping_semantics", "SKIP"), [(r.name, r.status) for r in results])
            self.assertTrue(any("--author-priority" in cmd and "--check-downstream" in cmd for cmd in seen_cmds))
            joined_cmds = [" ".join(c) for c in seen_cmds]
            self.assertTrue(any("verify_all.py --stage topic --base" in c for c in joined_cmds))
            self.assertTrue(any("check_anti_false_negative.py --check-topic --base" in c for c in joined_cmds))
            self.assertTrue(any("theorem_map_build.py --check-topic --base" in c for c in joined_cmds))
            self.assertTrue(any("check_semantics_conformance.py --base" in c for c in joined_cmds))
            self.assertTrue(any(f"build_norm_verify.py --check --base {'a' * 40}" in c for c in joined_cmds))
            self.assertTrue(any("build_norm_verify.py --required-base" in c for c in joined_cmds))
            self.assertTrue(any("scripts.tests.test_human_readability" in c for c in joined_cmds))
            self.assertTrue(any("semantic_mutation_check.py --file CnLaw/Semantics/Social/Demo/Rule.lean" in c for c in joined_cmds))

    def test_norm_verify_triggers_on_shard_registration_and_generated_leaf_with_base(self) -> None:
        base_sha = "b" * 40
        for rel in (
            "scripts/norm_verify_registrations/cn_04_004.json",
            "CnLaw/Generated/Administrative/S004/NormVerify.lean",
        ):
            with self.subTest(changed_path=rel), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                target = root / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text("{}\n" if rel.endswith(".json") else "-- @norm-verify-advisory\n", encoding="utf-8", newline="\n")
                seen_cmds: list[list[str]] = []

                def fake_run(cmd: list[str], cwd: Path) -> tuple[int, str]:
                    seen_cmds.append(cmd)
                    return 0, ""

                with (
                    patch.object(preflight_pr, "resolve_base_sha", return_value=base_sha),
                    patch.object(
                        preflight_pr,
                        "collect_git_changes",
                        return_value={
                            "mapping": [],
                            "committed": [rel],
                            "uncommitted": [],
                            "all": [rel],
                        },
                    ),
                    patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run),
                ):
                    code, results = preflight_pr.run_preflight(root, "origin/main", fast=True)

                self.assertEqual(code, 0, results)
                statuses = {r.name: r.status for r in results}
                self.assertEqual(statuses["semantics_conformance"], "SKIP")
                self.assertEqual(statuses["norm_verify"], "PASS")
                joined_cmds = [" ".join(c) for c in seen_cmds]
                self.assertTrue(
                    any(f"build_norm_verify.py --check --base {base_sha}" in c for c in joined_cmds),
                    joined_cmds,
                )
                self.assertTrue(
                    any(f"build_norm_verify.py --required-base {base_sha}" in c for c in joined_cmds),
                    joined_cmds,
                )
                self.assertTrue(
                    any(f"build_norm_verify.py --require-complete-base {base_sha}" in c for c in joined_cmds),
                    joined_cmds,
                )

    def test_unrelated_doc_change_skips_norm_verify(self) -> None:
        base_sha = "c" * 40
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            doc = root / "docs/notes.md"
            doc.parent.mkdir(parents=True, exist_ok=True)
            doc.write_text("# Notes\n", encoding="utf-8", newline="\n")
            seen_cmds: list[list[str]] = []

            def fake_run(cmd: list[str], cwd: Path) -> tuple[int, str]:
                seen_cmds.append(cmd)
                return 0, ""

            with (
                patch.object(preflight_pr, "resolve_base_sha", return_value=base_sha),
                patch.object(
                    preflight_pr,
                    "collect_git_changes",
                    return_value={
                        "mapping": [],
                        "committed": ["docs/notes.md"],
                        "uncommitted": [],
                        "all": ["docs/notes.md"],
                    },
                ),
                patch.object(preflight_pr, "_run_subprocess", side_effect=fake_run),
            ):
                code, results = preflight_pr.run_preflight(root, "origin/main", fast=True)

            self.assertEqual(code, 0, results)
            statuses = {r.name: r.status for r in results}
            self.assertEqual(statuses["norm_verify"], "SKIP")
            self.assertFalse(any("build_norm_verify.py" in " ".join(c) for c in seen_cmds))

    def test_pr_receipt_current_prose_and_examples(self) -> None:
        receipt = dict(version="merge-base-files-v1", base="a" * 40, head="b" * 40,
                       merge_base="c" * 40, changed_files=7)
        line = preflight_pr._receipt_line
        wrong = line(dict(receipt, changed_files=9))
        with tempfile.TemporaryDirectory() as tmp, patch.object(
            preflight_pr, "_pr_diff_receipt", return_value=receipt
        ):
            root = Path(tmp)
            body = root / "body.md"
            for text, expected in (
                ("本次共变更 7 个文件，新增 6 个文件。", "PASS"),
                ("上一版共变更 9 个文件，本版共变更 7 个文件", "WARN"),
                ("语义层修改 2 个文件，另有 5 个测试文件", "WARN"),
                ("并非变更 9 个文件，而是实际变更 7 个文件", "WARN"),
                (line(receipt), "PASS"),
                (wrong, "FAIL"),
                (line(dict(receipt, merge_base="d" * 40)), "FAIL"),
                (line(receipt) + "\n" + wrong, "FAIL"),
                (line(dict(receipt, head="d" * 40, changed_files=9)), "WARN"),
                (line(dict(receipt, base="d" * 40, changed_files=9)), "WARN"),
                (line(dict(receipt, changed_files=True)), "WARN"),
                (line(dict(receipt, changed_files=-1)), "WARN"),
                (wrong + " changed_files=12", "WARN"),
                (wrong + " extra=1", "WARN"),
                (wrong.replace("changed_files=9", "changed_files=09"), "WARN"),
                (wrong.replace("head=", "base="), "WARN"),
                (wrong.replace("b" * 40, "g" * 40), "WARN"),
                (" " + wrong, "FAIL"),
                ("  " + wrong, "FAIL"),
                ("   " + wrong, "FAIL"),
                ("PR-DIFF-RECEIPT {", "WARN"),
                ("> " + wrong, "PASS"),
                ("    " + wrong, "PASS"),
                ("~~~text\n" + wrong + "\n~~~", "PASS"),
                ("````json\n" + wrong + "\n```\n" + wrong + "\n````", "PASS"),
                ("<!--\n" + wrong + "\n    -->", "PASS"),
                ("<pre>\n" + wrong + "\n</pre>", "PASS"),
                ("<CODE class=\"json\">\n" + wrong + "\n</CODE>", "PASS"),
                ("> 示例\n" + wrong, "PASS"),
                ("> 示例\n\n" + wrong, "FAIL"),
                ("```git diff```\n\n" + wrong, "FAIL"),
                ("注释形如 `<!--`\n\n" + wrong, "FAIL"),
                ("- ```text\n  example\n  ```\n\n" + wrong, "FAIL"),
                ("1. ~~~text\n  " + wrong + "\n  ~~~", "PASS"),
                ("<!-- example -->\n" + wrong, "FAIL"),
            ):
                with self.subTest(text=text):
                    body.write_text(text, encoding="utf-8")
                    result = preflight_pr.check_pr_body_file_count(root, receipt["base"], body)
                    self.assertEqual(result.status, expected, result)
                    self.assertEqual(result.items[0], line(receipt))

    def test_pr_receipt_counts_only_topic_files_and_pins_rename_detection(self) -> None:
        import subprocess

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)

            def git(*args):
                return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

            git("init", "-q", "-b", "main")
            git("config", "user.name", "PR count fixture")
            git("config", "user.email", "fixture@example.invalid")
            git("config", "commit.gpgsign", "false")
            git("config", "diff.renames", "false")
            (root / "first").write_bytes(b"unchanged content for rename")
            git("add", ".")
            git("commit", "-qm", "base")
            fork = git("rev-parse", "HEAD")
            git("switch", "-qc", "branch")
            git("mv", "first", "renamed")
            (root / "文件\nname").write_bytes(b"new")
            git("add", ".")
            git("commit", "-qm", "topic")
            head = git("rev-parse", "HEAD")
            git("switch", "-q", "main")
            (root / "upstream-only").write_bytes(b"independent")
            git("add", ".")
            git("commit", "-qm", "upstream")
            base = git("rev-parse", "HEAD")
            git("switch", "-q", "branch")
            self.assertEqual(git("diff", "--name-only", "-z", base + "..HEAD").count("\0"), 4)
            receipt = preflight_pr._pr_diff_receipt(root, base)
            self.assertEqual(receipt, dict(version="merge-base-files-v1", base=base, head=head,
                                           merge_base=fork, changed_files=2))
            body = root / "body.md"
            changes = dict(committed=[], uncommitted=[], all=[], mapping=[])
            with patch.object(preflight_pr, "collect_git_changes", return_value=changes), \
                    patch.object(preflight_pr, "_run_subprocess", return_value=(0, "")):
                for text, code, status in (
                    ("上一版共变更 99 个文件，本次共变更 2 个文件。", 0, "WARN"),
                    (preflight_pr._receipt_line(receipt), 0, "PASS"),
                    (preflight_pr._receipt_line(dict(receipt, changed_files=99)), 1, "FAIL"),
                ):
                    body.write_text(text, encoding="utf-8")
                    rc, results = preflight_pr.run_preflight(root, base, fast=True, pr_body_file=body)
                    self.assertEqual(rc, code, results)
                    self.assertIn(("pr_body_file_count", status), [(r.name, r.status) for r in results])

                # Run outside the fixture: both checks must still read the same draft.
                with patch.object(preflight_pr, "_run_subprocess", return_value=(0, "")) as run:
                    rc, results = preflight_pr.run_preflight(
                        root, base, fast=True, pr_body_file=Path("body.md")
                    )
                    result = next(r for r in results if r.name == "pr_body_file_count")
                    self.assertEqual(rc, 1)
                    self.assertIn("contradicts", result.detail)
                    drafts = [args.args[0][-1] for args in run.call_args_list
                              if "--check-draft" in args.args[0]]
                    self.assertEqual(drafts, [str(body)])

    def test_receipt_and_real_draft_readability_together(self):
        # Do not stub the reader or Git. Exercise both checks on exactly the same bytes.
        import subprocess

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            subprocess.run(["git", "-c", "user.name=Test", "-c", "user.email=test@example.org",
                            "commit", "-q", "--allow-empty", "-m", "base"], cwd=root, check=True)
            receipt = preflight_pr._pr_diff_receipt(root, "HEAD")
            line = preflight_pr._receipt_line(receipt)
            wrong = preflight_pr._receipt_line(dict(receipt, changed_files=1))
            draft = root / "body.md"
            for text, readable, status in (
                (line, True, "PASS"),
                (wrong, True, "FAIL"),
                ("   " + wrong, True, "FAIL"),
                ("```text\n" + wrong + "\n```", True, "PASS"),
                (line + '\n{"example":1}', False, "PASS"),
            ):
                with self.subTest(text=text):
                    draft.write_text(text, encoding="utf-8")
                    rc, log = preflight_pr._run_subprocess(
                        [sys.executable, "-m", "scripts.tests.test_human_readability",
                         "--check-draft", str(draft)], ROOT
                    )
                    self.assertEqual(rc, 0 if readable else 1, log)
                    result = preflight_pr.check_pr_body_file_count(root, "HEAD", draft)
                    self.assertEqual(result.status, status, result)

    def test_receipt_does_not_guess_an_ambiguous_merge_base(self):
        with tempfile.TemporaryDirectory() as tmp:
            body = Path(tmp) / "body.md"
            body.write_text("No claim", encoding="utf-8")
            with patch.object(preflight_pr, "resolve_base_sha", return_value="a" * 40), \
                    patch.object(preflight_pr.subprocess, "check_output", return_value="one\ntwo\n"):
                result = preflight_pr.check_pr_body_file_count(Path(tmp), "main", body)
            self.assertEqual(result.status, "FAIL")
            self.assertIn("unique merge base", result.detail)

    def test_pr_body_file_count_ignores_unrelated_numbers_and_code_fences(self) -> None:
        self.assertEqual(preflight_pr.parse_pr_body_total_file_claims("覆盖 4 条法条，新增 6 个文件。"), [])
        self.assertEqual(
            preflight_pr.parse_pr_body_total_file_claims("```\n共变更 99 个文件\n```\n"),
            [],
        )
        self.assertEqual(
            preflight_pr.parse_pr_body_total_file_claims("changed 3 files; total of 4 files\n"),
            [(3, "changed 3 files"), (4, "total of 4 files")],
        )

    def test_collect_local_evolution_cues_detects_only_expired_manifests(self) -> None:
        import datetime as dt

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            ver = root / "scripts" / "verification"
            ver.mkdir(parents=True)
            (ver / "old_transition.json").write_text(
                json.dumps({"expires_on": "2026-12-20", "grandfathered_prs": [1]}),
                encoding="utf-8",
            )
            (ver / "active_transition.json").write_text(
                json.dumps({"expires_on": "2026-12-28", "grandfathered_prs": [2]}),
                encoding="utf-8",
            )
            cues = preflight_pr.collect_local_evolution_cues(root, today=dt.date(2026, 12, 24))
            self.assertEqual(len(cues), 1)
            self.assertIn("old_transition.json", cues[0])
            self.assertIn("4d overdue", cues[0])

    def test_check_anti_false_negative_guard_reports_fail_and_pass(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            bad = root / "CnLaw/Semantics/Economic/Demo/Bad.lean"
            bad.parent.mkdir(parents=True)
            bad.write_text(
                'open CnLaw CnLaw.Organization\n'
                '@[legal_model] def opaque15 : LegalModel (FactStatus → FactStatus) :=\n'
                '  ⟨{ source := .inEdition ⟨"cn_05_017", "2014-08-31"⟩ (.ordinary 41) "1"\n'
                '       "可以在接到处罚通知之日起十五日内申请复议。"\n'
                '     methods := [.literal]\n'
                '     conclusion := "复议。"\n'
                '     scopeNote := "本模块不硬编码天数。" },\n'
                '   fun x => x⟩\n',
                encoding="utf-8",
                newline="\n",
            )
            with patch.object(preflight_pr.afn, "read_base_file", side_effect=preflight_pr.afn.TopicBaseError("new")):
                res = preflight_pr.check_anti_false_negative_guard(
                    root, "a" * 40, ["CnLaw/Semantics/Economic/Demo/Bad.lean"]
                )
            self.assertEqual(res.status, "FAIL")
            self.assertTrue(any("AFN-2" in item for item in res.items))


if __name__ == "__main__":
    unittest.main()
