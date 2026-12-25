#!/usr/bin/env python3
"""Tests for fixed-tree verification coverage, independent-layer evidence, and transitive conformance."""

from __future__ import annotations

import copy
import json
import os
from pathlib import Path
import py_compile
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import check_semantics_conformance  # noqa: E402
import verify_coverage  # noqa: E402


def _git(root: Path, *args: str) -> str:
    return subprocess.check_output(["git", *args], cwd=root, text=True)


def _semantic_runner_contracts(root: Path) -> dict[str, list[Path]]:
    # Match exact Git names before creating Paths. A case-insensitive
    # filesystem may resolve both the old name and the new one.
    tracked = verify_coverage.git_tree_snapshot("HEAD", root).blobs
    by_runner: dict[str, list[Path]] = {}
    for source, runner in verify_coverage.SEMANTIC_RUNNERS.items():
        if source in tracked:
            by_runner.setdefault(runner, []).append(root / source)
    return by_runner


def _copy_local_lean_import_closure(src_root: Path, dst_root: Path, entry_rel: str) -> list[str]:
    """Copy `entry_rel` and all transitively imported local `.lean` files from `src_root` to `dst_root`."""
    queue: list[str] = [Path(entry_rel).as_posix()]
    copied: set[str] = set()
    while queue:
        rel = queue.pop(0)
        if rel in copied:
            continue
        src_path = src_root / rel
        if not src_path.is_file():
            raise FileNotFoundError(f"Expected Lean module missing from {src_root}: {rel}")
        dst_path = dst_root / rel
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src_path, dst_path)
        copied.add(rel)

        cleaned = verify_coverage.strip_lean_comments_and_strings(
            src_path.read_text(encoding="utf-8")
        )
        for mod in verify_coverage.IMPORT_STMT_RE.findall(cleaned):
            candidate_rel = Path(*mod.split(".")).with_suffix(".lean").as_posix()
            if candidate_rel not in copied and (src_root / candidate_rel).is_file():
                queue.append(candidate_rel)
    return sorted(copied)


def _init_mini_repo(root: Path) -> None:
    _git(root, "init", "-q")
    _git(root, "config", "user.email", "test@example.invalid")
    _git(root, "config", "user.name", "test")
    files = {
        ".gitignore": ".lake/\n__pycache__/\n*.pyc\nlake-manifest.json\n",
        "CnLaw.lean": "import CnLaw.Kernel.Sample\n",
        "Main.lean": "def main : IO Unit := pure ()\n",
        "CnLaw/Kernel/Sample.lean": "theorem sample : True := True.intro\n",
        "CnLaw/AxiomAudit.lean": "#print axioms sample\n",
        "CnLawNational.lean": "import CnLawNational.Sample\n",
        "CnLawNational/Sample.lean": "theorem nat_sample : True := True.intro\n",
        "CnLawNational/AxiomAudit.lean": "#print axioms nat_sample\n",
        "CnLawNormVerify.lean": "import CnLawNormVerify.Comparison\n",
        "CnLawNormVerify/Comparison.lean": "theorem cmp_ok : True := True.intro\n",
        "CnLawNormVerify/Pairing.lean": "theorem pair_ok : True := True.intro\n",
        "CnLawNormVerify/NationalTool.lean": "import CnLawNational\ndef nat_tool : Nat := 1\n",
        "CnLaw/Generated/CivilCommercial/NormVerify.lean": (
            "-- @norm-verify-advisory\n"
            "theorem nv_ok : True := True.intro\n"
        ),
        "scripts/judgments/sample_replay.lean": "def main : IO Unit := pure ()\n",
        "results/draft_labor/Replay.lean": "example : True := True.intro\n",
        "results/draft_schedule/Replay.lean": "example : True := True.intro\n",
        "scripts/norm_verify_witnesses.lean": "-- template\n",
        "results/norm_pilot/NormPilotCheck.lean": "example : True := True.intro\n",
        "scripts/tests/test_sample.py": (
            "import unittest\n\n"
            "class SampleTest(unittest.TestCase):\n"
            "    def test_ok(self):\n"
            "        self.assertTrue(True)\n"
        ),
        "scripts/tests/norm_verify_lookup_e2e.py": (
            "import unittest\n\n"
            "class LookupE2E(unittest.TestCase):\n"
            "    def test_ok(self):\n"
            "        self.assertTrue(True)\n"
        ),
        "scripts/tests/review_followup_inputs_e2e.py": (
            "import unittest\n\n"
            "class InputsE2E(unittest.TestCase):\n"
            "    def test_ok(self):\n"
            "        self.assertTrue(True)\n"
        ),
        "scripts/tests/review_declarations_e2e.py": (
            "import unittest\n\n"
            "class ReviewE2E(unittest.TestCase):\n"
            "    def test_ok(self):\n"
            "        self.assertTrue(True)\n"
        ),
    }
    for rel, content in files.items():
        path = root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    _git(root, "add", *sorted(files))
    _git(root, "commit", "-qm", "baseline")



from contextlib import contextmanager


@contextmanager
def _expected_negative_control(label: str):
    """Mark intentional failing E2E output in verify logs as a negative control."""
    print(
        f"[verify negative control] BEGIN {label}: expected failure output follows; "
        "this is an intentional gate self-test, not a live verification failure.",
        flush=True,
    )
    try:
        yield
    finally:
        print(f"[verify negative control] END {label}", flush=True)


class VerificationCoverageClassificationTests(unittest.TestCase):
    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        _init_mini_repo(self.root)

    def _baseline_plan_and_evidence(self):
        snap = verify_coverage.git_tree_snapshot("HEAD", self.root)
        plan = verify_coverage.classify_tree(snap, self.root)
        verify_coverage.assert_all_classified(plan)
        built = {
            mod: {
                "path": path,
                "blob_sha": plan.independent_blobs[mod],
                "layer": plan.independent_layers[mod],
                "status": "passed",
            }
            for mod, path in sorted(plan.independent_norm_verify.items())
        }
        expected_theorems = {
            "cmp_ok": "CnLawNormVerify.Comparison",
            "pair_ok": "CnLawNormVerify.Pairing",
            "nv_ok": "CnLaw.Generated.CivilCommercial.NormVerify",
        }
        audited = {
            name: {
                "module": mod,
                "path": plan.independent_norm_verify[mod],
                "blob_sha": plan.independent_blobs[mod],
                "status": "passed",
            }
            for name, mod in expected_theorems.items()
        }
        explicit = {
            rel: {
                "commit_sha": snap.commit_sha,
                "blob_sha": spec["blob_sha"],
                "trigger_globs": list(spec["trigger_globs"]),
                "matched_paths": [],
                "reason": "trigger paths untouched",
                "status": "not_run",
            }
            for rel, spec in sorted(plan.explicit_e2e_tests.items())
        }
        evidence = verify_coverage.build_evidence_record(
            plan,
            built_targets=built,
            audited_theorems=audited,
            explicit_tests=explicit,
        )
        return plan, expected_theorems, evidence

    def test_classifies_all_buckets_and_rejects_unclassified_files(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        self.assertEqual(
            set(plan.independent_norm_verify),
            {
                "CnLawNormVerify",
                "CnLawNormVerify.Comparison",
                "CnLawNormVerify.Pairing",
                "CnLawNormVerify.NationalTool",
                "CnLaw.Generated.CivilCommercial.NormVerify",
            },
        )
        core_mods = set(plan.independent_modules_for_layer("core"))
        nat_mods = set(plan.independent_modules_for_layer("national"))
        self.assertEqual(core_mods & nat_mods, set())
        self.assertEqual(core_mods | nat_mods, set(plan.independent_norm_verify))
        self.assertEqual(nat_mods, {"CnLawNormVerify.NationalTool"})
        verify_coverage.verify_evidence_record(evidence, plan, expected_theorems)

        # Unclassified .lean files (including unknown tools/ files) fail closed with exact paths.
        sneaky_lean = self.root / "Scratch" / "Unverified.lean"
        sneaky_lean.parent.mkdir(parents=True)
        sneaky_lean.write_text("theorem hidden : True := True.intro\n", encoding="utf-8", newline="\n")
        unknown_tool_lean = self.root / "tools" / "unknown-pilot" / "Sample.lean"
        unknown_tool_lean.parent.mkdir(parents=True)
        unknown_tool_lean.write_text("theorem unverified_tool : True := True.intro\n", encoding="utf-8", newline="\n")
        _git(self.root, "add", "Scratch/Unverified.lean", "tools/unknown-pilot/Sample.lean")
        _git(self.root, "commit", "-qm", "add unclassified lean")
        plan2 = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(
            RuntimeError,
            r"Unclassified \.lean files:[\s\S]*Scratch/Unverified\.lean[\s\S]*tools/unknown-pilot/Sample\.lean",
        ):
            verify_coverage.assert_all_classified(plan2)

        # Unclassified scripts/tests/*.py file also fails closed with exact path.
        sneaky_test = self.root / "scripts" / "tests" / "orphan_e2e.py"
        sneaky_test.write_text("# orphan\n", encoding="utf-8", newline="\n")
        _git(self.root, "rm", "-q", "Scratch/Unverified.lean", "tools/unknown-pilot/Sample.lean")
        _git(self.root, "add", "scripts/tests/orphan_e2e.py")
        _git(self.root, "commit", "-qm", "add unclassified test")
        plan3 = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, r"scripts/tests/orphan_e2e\.py"):
            verify_coverage.assert_all_classified(plan3)

        # Documented main-branch artifacts (NormVerify manifest, standalone test, research package) classify cleanly.
        _git(self.root, "rm", "-q", "scripts/tests/orphan_e2e.py")
        for rel, body in (
            ("CnLawNormVerify/AxiomAudit.lean", "-- generated manifest\n"),
            ("Tests/Semantics/CreditorRevocationDeadline.lean", "example : True := True.intro\n"),
            ("scripts/tests/test_creditor_revocation_deadline.py",
             (self.root / "scripts/tests/test_sample.py").read_text(encoding="utf-8")),
            ("docs/research/interpretation-impact/v1/Audit.lean", "example : True := True.intro\n"),
        ):
            p = self.root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(body, encoding="utf-8", newline="\n")
            _git(self.root, "add", rel)
        _git(self.root, "commit", "-qm", "add documented main artifacts")
        plan4 = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        verify_coverage.assert_all_classified(plan4)
        self.assertNotIn("CnLawNormVerify.AxiomAudit", plan4.independent_norm_verify)
        self.assertIn("CnLawNormVerify/AxiomAudit.lean", plan4.exemptions)
        self.assertIn("Tests/Semantics/CreditorRevocationDeadline.lean", plan4.exemptions)
        self.assertIn("docs/research/interpretation-impact/v1/Audit.lean", plan4.exemptions)

    def test_dirty_checkout_reports_isolation_without_claiming_negative_control(self) -> None:
        from contextlib import redirect_stdout
        from io import StringIO

        snap = verify_coverage.git_tree_snapshot("HEAD", self.root)
        original = (self.root / "CnLaw.lean").read_bytes()
        (self.root / "CnLaw.lean").write_text("-- dirty\n", encoding="utf-8")
        output = StringIO()
        with redirect_stdout(output), verify_coverage.isolated_commit_workspace(snap, self.root) as work:
            self.assertNotEqual(work, self.root)
            self.assertEqual((work / "CnLaw.lean").read_bytes(), original)
        log = output.getvalue()
        self.assertIn("[isolated fixed-tree]", log)
        self.assertIn(snap.commit_sha[:10], log)
        self.assertIn("1 working-tree difference", log)
        self.assertNotIn("negative-control", log)
        self.assertNotIn("self-check", log)

    def test_classification_reads_fixed_git_blob_not_dirty_worktree(self) -> None:
        advisory = self.root / "CnLaw/Generated/CivilCommercial/NormVerify.lean"
        advisory.write_text("-- marker removed only in dirty working tree\n", encoding="utf-8", newline="\n")
        snap = verify_coverage.git_tree_snapshot("HEAD", self.root)
        plan = verify_coverage.classify_tree(snap, self.root)
        self.assertIn("CnLaw.Generated.CivilCommercial.NormVerify", plan.independent_norm_verify)
        with self.assertRaisesRegex(RuntimeError, r"Working tree diverges[\s\S]*CivilCommercial/NormVerify\.lean"):
            verify_coverage.assert_worktree_matches_blobs(
                {"CnLaw/Generated/CivilCommercial/NormVerify.lean": plan.independent_blobs["CnLaw.Generated.CivilCommercial.NormVerify"]},
                root=self.root,
            )

    def test_rejects_misplaced_advisory_marker_outside_generated_norm_verify(self) -> None:
        sneaky = self.root / "CnLaw/Semantics/Sneaky.lean"
        sneaky.parent.mkdir(parents=True, exist_ok=True)
        sneaky.write_text(
            "-- @norm-verify-advisory\ntheorem bypass : True := True.intro\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "CnLaw/Semantics/Sneaky.lean")
        _git(self.root, "commit", "-qm", "add misplaced advisory marker")
        plan = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, r"Unexpected '-- @norm-verify-advisory'[\s\S]*CnLaw/Semantics/Sneaky\.lean"):
            verify_coverage.assert_all_classified(plan)

    def test_evidence_rejects_tampered_counts_or_exemptions(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        bad_counts = copy.deepcopy(evidence)
        bad_counts["counts"]["independent_public_theorems"] = 999
        with self.assertRaisesRegex(RuntimeError, r"Evidence counts mismatch"):
            verify_coverage.verify_evidence_record(bad_counts, plan, expected_theorems)

        bad_exempt = copy.deepcopy(evidence)
        bad_exempt["exemptions"].pop("scripts/norm_verify_witnesses.lean")
        with self.assertRaisesRegex(RuntimeError, r"Evidence exemptions differ"):
            verify_coverage.verify_evidence_record(bad_exempt, plan, expected_theorems)

    def test_review_outputs_requires_its_runner_and_fixed_blob_purity(self) -> None:
        source = "Tests/Semantics/ReviewOutputs.lean"
        runner = "scripts/tests/test_review_outputs.py"
        contract = self.root / source
        contract.parent.mkdir(parents=True, exist_ok=True)
        contract.write_text("example : True := True.intro\n", encoding="utf-8")
        _git(self.root, "add", source)
        _git(self.root, "commit", "-qm", "add contracts without a runner")

        def plan():
            return verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)

        with self.assertRaisesRegex(RuntimeError, runner):
            verify_coverage.assert_all_classified(plan())
        (self.root / runner).write_text(
            "import unittest\nclass Contracts(unittest.TestCase):\n"
            "    def test_contracts(self): self.assertTrue(True)\n", encoding="utf-8",
        )
        _git(self.root, "add", runner)
        _git(self.root, "commit", "-qm", "register contract regression")
        good = plan()
        verify_coverage.assert_all_classified(good)
        self.assertIn(runner, good.exemptions[source]["alternative_check"])
        verify_coverage.check_independent_purity(good, self.root)

        other = "Tests/Semantics/Unregistered.lean"
        (self.root / other).write_text("example : True := True.intro\n", encoding="utf-8")
        _git(self.root, "add", other)
        _git(self.root, "commit", "-qm", "unregistered sibling")
        with self.assertRaisesRegex(RuntimeError, other):
            verify_coverage.assert_all_classified(plan())
        _git(self.root, "rm", "-q", other)
        contract.write_text("example : True := by sorry\n", encoding="utf-8")
        _git(self.root, "add", source)
        _git(self.root, "commit", "-qm", "impure contract")
        contract.write_text("example : True := True.intro\n", encoding="utf-8")
        with self.assertRaisesRegex(RuntimeError, source + ": contains sorry"):
            verify_coverage.check_independent_purity(plan(), self.root)

    def test_migrated_fixed_tree_requires_exact_paths_runners_and_pure_blobs(self) -> None:
        from dataclasses import replace

        moves = {
            "results/draft_labor/Replay.lean": "tests/fixtures/draft-labor/Replay.lean",
            "results/draft_schedule/Replay.lean": "tests/fixtures/draft-schedule/Replay.lean",
            "results/norm_pilot/NormPilotCheck.lean": "tests/fixtures/norm-pilot/NormPilotCheck.lean",
        }
        for old, new in moves.items():
            (self.root / new).parent.mkdir(parents=True, exist_ok=True)
            _git(self.root, "mv", old, new)
        replay = "tests/judgments/PropertyOvercharge.lean"
        contracts = {
            "tests/semantics/ReviewOutputs.lean": "scripts/tests/test_review_outputs.py",
            "tests/semantics/CreditorRevocationDeadline.lean": "scripts/tests/test_creditor_revocation_deadline.py",
            **{
                f"tests/semantics/{name}Evidence.lean": "scripts/tests/test_evidence_boundaries.py"
                for name in ("Donation", "FarmerBurden", "Fisheries", "Relic", "Residents", "Tourism")
            },
        }
        for rel in (replay, *contracts):
            (self.root / rel).parent.mkdir(parents=True, exist_ok=True)
            (self.root / rel).write_text("example : True := True.intro\n", encoding="utf-8")
        runners = sorted(set(contracts.values()))
        for runner in runners:
            shutil.copyfile(self.root / "scripts/tests/test_sample.py", self.root / runner)
        _git(self.root, "add", replay, *contracts, *runners)
        _git(self.root, "commit", "-qm", "move replays and add known regressions")

        plan, expected, evidence = self._baseline_plan_and_evidence()
        verify_coverage.verify_evidence_record(evidence, plan, expected)
        self.assertIn(replay, plan.judgment_replays)
        self.assertEqual(set(plan.draft_replays), {p for p in moves.values() if p.endswith("/Replay.lean")})
        self.assertEqual(evidence["counts"]["judgment_replays"], 2)  # includes the baseline sample
        self.assertEqual(evidence["counts"]["draft_replays"], 2)
        self.assertEqual(evidence["counts"]["default_unit_tests"], 1 + len(runners))
        verify_coverage.check_independent_purity(plan, self.root)

        def classify(blobs):
            return verify_coverage.classify_tree(replace(plan.snapshot, blobs=blobs), self.root)

        # Model a checkout where both spellings resolve to the one tracked
        # file. The expected invocations must use only the recorded spelling.
        from unittest.mock import patch

        with patch.object(Path, "is_file", return_value=True):
            actual = _semantic_runner_contracts(self.root)
        self.assertCountEqual(
            [(runner, path.relative_to(self.root).as_posix()) for runner, paths in actual.items() for path in paths],
            [(runner, source) for source, runner in contracts.items()],
        )
        for old, new in (verify_coverage.CREDITOR_PATHS, verify_coverage.REVIEW_OUTPUT_PATHS):
            with self.subTest(duplicate=old), self.assertRaisesRegex(RuntimeError, "Duplicate migrated paths"):
                verify_coverage.assert_all_classified(classify({**plan.snapshot.blobs, old: plan.snapshot.blobs[new]}))

        for source, runner in contracts.items():
            with self.subTest(source=source):
                self.assertIn(runner, plan.exemptions[source]["alternative_check"])
                blobs = dict(plan.snapshot.blobs)
                del blobs[runner]
                with self.assertRaisesRegex(RuntimeError, runner):
                    verify_coverage.assert_all_classified(classify(blobs))

        # Change only the fixed blob. Clean working files must not obscure it.
        dirty = self.root / "impure.txt"
        dirty.write_text("example : True := by sorry\n", encoding="utf-8")
        impure = _git(self.root, "hash-object", "-w", dirty.name).strip()
        pilot = moves["results/norm_pilot/NormPilotCheck.lean"]
        for source in (*contracts, pilot):
            with self.subTest(source=source), self.assertRaisesRegex(RuntimeError, source + ": contains sorry"):
                verify_coverage.check_independent_purity(classify({**plan.snapshot.blobs, source: impure}), self.root)
        for extra in ("tests/semantics/UnknownEvidence.lean", "tests/judgments/Other.lean",
                      "tests/fixtures/other/Replay.lean", "Tests/Judgments/PropertyOvercharge.lean",
                      "results/draft_labor/Replay.lean"):
            with self.subTest(extra=extra), self.assertRaisesRegex(RuntimeError, extra):
                verify_coverage.assert_all_classified(classify({**plan.snapshot.blobs, extra: impure}))

    def test_registered_semantic_runners_invoke_lean_once_per_contract(self) -> None:
        # Exercise the real suite bodies in either checkout layout. CI runs
        # the same suites separately with Lake, here we inspect the commands.
        from unittest.mock import patch

        from semantic_mutation_check import direct_imports

        def emulate_lean_index(cmd, **kwargs):
            # This command-count test mocks Lean. Supply the side file requested
            # by the real runner, using one import from the contract under test.
            if cmd[:4] != ["lake", "env", "lean", "-i"]:
                return
            source = (Path(kwargs["cwd"]) / cmd[-1]).read_text(encoding="utf-8")
            name = min(m for m in direct_imports(source) if m.startswith("CnLaw.Semantics."))
            key = json.dumps({"c": {"m": name, "n": "example"}})
            index = {
                "directImports": [[name, False, False, False]],
                "references": {key: {"usages": [[1, 0, 1, 7, "_example"]]}},
            }
            with Path(cmd[4]).open("x", encoding="utf-8") as output:
                json.dump(index, output)

        by_runner = _semantic_runner_contracts(ROOT)
        self.assertTrue(by_runner)
        for runner, contracts in by_runner.items():
            with self.subTest(runner=runner):
                suite = unittest.TestLoader().discover(str(ROOT / "scripts/tests"), pattern=Path(runner).name)
                result = unittest.TestResult()
                with patch.object(subprocess, "run", side_effect=emulate_lean_index) as run:
                    suite.run(result)
                self.assertTrue(result.wasSuccessful(), result.errors + result.failures)
                self.assertFalse(result.skipped)
                compiled = [
                    Path(call.kwargs["cwd"]) / call.args[0][-1] for call in run.call_args_list
                    if call.args[0][:3] == ["lake", "env", "lean"] and call.kwargs.get("check")
                ]
                self.assertCountEqual(compiled, contracts)

    def test_evidence_paths_do_not_hide_untracked_or_ignored_sources(self) -> None:
        snapshot = verify_coverage.git_tree_snapshot("HEAD", self.root)
        evidence = self.root / "audit.json"
        evidence.write_text("{}", encoding="utf-8")
        with verify_coverage.isolated_commit_workspace(snapshot, self.root, ignore_paths={evidence}) as work:
            self.assertEqual(work, self.root)
        exclude = self.root / ".git/info/exclude"
        for rel in ("scripts/helper.py", "CnLaw/Helper.lean"):
            with self.subTest(rel=rel):
                source = self.root / rel
                source.write_text("", encoding="utf-8")
                exclude.write_text(f"/{rel}\n", encoding="utf-8")
                try:
                    with verify_coverage.isolated_commit_workspace(
                        snapshot, self.root, ignore_paths={evidence}
                    ) as work:
                        self.assertFalse((work / rel).exists())
                    exclude.write_text("", encoding="utf-8")
                    with self.assertRaisesRegex(RuntimeError, rel):
                        verify_coverage.assert_worktree_matches_commit_cleanly(
                            snapshot.commit_sha, self.root, ignore_paths={source, evidence}
                        )
                finally:
                    exclude.write_text("", encoding="utf-8")
                    source.unlink()

    def test_verify_reads_existing_evidence_before_writing_to_same_file(self) -> None:
        from unittest.mock import patch

        evidence = self.root / "audit.json"
        inventory = {"modules": ["CnLawNormVerify.NationalTool"], "theorems": []}
        args = ["--layer", "national", "--audit-independent", "--no-base", "--write-evidence", str(evidence)]
        with (
            patch.object(verify_coverage, "ROOT", self.root),
            patch.object(verify_coverage, "_run_lake", return_value=json.dumps(inventory)),
        ):
            self.assertEqual(verify_coverage.main(args), 0)
            both = [*args, "--verify-evidence", str(evidence)]
            self.assertEqual(verify_coverage.main(both), 0)
            record = json.loads(evidence.read_text(encoding="utf-8"))
            record["commit_sha"] = "0" * 40
            original = json.dumps(record)
            evidence.write_text(original, encoding="utf-8")
            with self.assertRaisesRegex(RuntimeError, "Stale evidence commit_sha"):
                verify_coverage.main(both)
        self.assertEqual(evidence.read_text(encoding="utf-8"), original)

    def test_evidence_rejects_removed_build_target(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        mutated = copy.deepcopy(evidence)
        del mutated["built_targets"]["CnLawNormVerify.Pairing"]
        with self.assertRaisesRegex(RuntimeError, r"Missing built targets:.*CnLawNormVerify\.Pairing"):
            verify_coverage.verify_evidence_record(mutated, plan, expected_theorems)

    def test_evidence_rejects_removed_zero_theorem_build_target_and_lake_targets_include_it(self) -> None:
        from unittest.mock import patch

        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        # Confirm CnLawNormVerify.NationalTool contributes zero public theorems in baseline.
        self.assertNotIn("CnLawNormVerify.NationalTool", expected_theorems.values())
        mutated = copy.deepcopy(evidence)
        del mutated["built_targets"]["CnLawNormVerify.NationalTool"]
        with self.assertRaisesRegex(
            RuntimeError, r"Missing built targets: \['CnLawNormVerify\.NationalTool'\]"
        ):
            verify_coverage.verify_evidence_record(mutated, plan, expected_theorems)

        # Also assert Lake receives the zero-theorem module in both all and national builds.
        recorded_cmds: list[list[str]] = []

        def fake_run_lake(args: list[str], cwd: Path) -> str:
            recorded_cmds.append(list(args))
            return ""

        with patch.object(verify_coverage, "_run_lake", side_effect=fake_run_lake):
            verify_coverage.build_independent_targets(plan, self.root, layer="all", exec_root=self.root)
            verify_coverage.build_independent_targets(plan, self.root, layer="national", exec_root=self.root)
        self.assertIn("CnLawNormVerify.NationalTool", recorded_cmds[0])
        self.assertEqual(recorded_cmds[1], ["build", "CnLawNormVerify.NationalTool"])

    def test_evidence_from_commit_a_rejected_when_replayed_on_dep_only_commit_b(self) -> None:
        _, expected_theorems, evidence_a = self._baseline_plan_and_evidence()
        # Commit B modifies ONLY a dependency (`CnLaw/Kernel/Sample.lean`); audited independent
        # module blobs and expected theorem map stay identical.
        dep = self.root / "CnLaw/Kernel/Sample.lean"
        dep.write_text("theorem sample : True := True.intro\n-- dep changed\n", encoding="utf-8", newline="\n")
        _git(self.root, "add", "CnLaw/Kernel/Sample.lean")
        _git(self.root, "commit", "-qm", "commit B: dependency-only change")
        plan_b = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        self.assertEqual(
            plan_b.independent_blobs["CnLawNormVerify.Pairing"],
            evidence_a["built_targets"]["CnLawNormVerify.Pairing"]["blob_sha"],
        )
        with self.assertRaisesRegex(
            RuntimeError, r"Stale evidence commit_sha[\s\S]*Stale evidence tree_oid"
        ):
            verify_coverage.verify_evidence_record(evidence_a, plan_b, expected_theorems)

    def test_worktree_dirtiness_and_isolation_detect_index_flags_and_ignored_lean(self) -> None:
        # 1) --assume-unchanged and --skip-worktree hide dirty tracked files from `git status`.
        for flag in ("--assume-unchanged", "--skip-worktree"):
            with self.subTest(flag=flag):
                tmp = tempfile.TemporaryDirectory()
                self.addCleanup(tmp.cleanup)
                repo = Path(tmp.name)
                _init_mini_repo(repo)
                snap = verify_coverage.git_tree_snapshot("HEAD", repo)
                sample = repo / "CnLaw/Kernel/Sample.lean"
                sample.write_text("theorem sample : False := sorry\n", encoding="utf-8", newline="\n")
                _git(repo, "update-index", flag, "CnLaw/Kernel/Sample.lean")
                # Confirm `git status` alone is blind to the index-flagged edit.
                self.assertEqual(_git(repo, "status", "--porcelain=v1", "--untracked-files=all"), "")
                dirtiness = verify_coverage._worktree_dirtiness(snap.commit_sha, repo)
                self.assertTrue(
                    any("CnLaw/Kernel/Sample.lean" in item and "git index flag" in item for item in dirtiness),
                    f"Expected index-flag dirtiness for {flag}, got {dirtiness!r}",
                )
                with self.assertRaisesRegex(RuntimeError, r"Working tree diverges[\s\S]*git index flag"):
                    verify_coverage.assert_worktree_matches_commit_cleanly(snap.commit_sha, repo)
                with verify_coverage.isolated_commit_workspace(snap, repo) as work:
                    self.assertNotEqual(work.resolve(), repo.resolve())
                    self.assertEqual(
                        (work / "CnLaw/Kernel/Sample.lean").read_text(encoding="utf-8"),
                        "theorem sample : True := True.intro\n",
                    )

        # 2) Ignored untracked `.lean` under library roots must also trigger archive isolation.
        tmp_ign = tempfile.TemporaryDirectory()
        self.addCleanup(tmp_ign.cleanup)
        repo_ign = Path(tmp_ign.name)
        _init_mini_repo(repo_ign)
        (repo_ign / ".gitignore").write_text("CnLaw/IgnoredLocal.lean\n", encoding="utf-8", newline="\n")
        _git(repo_ign, "add", ".gitignore")
        _git(repo_ign, "commit", "-qm", "add gitignore")
        snap_ign = verify_coverage.git_tree_snapshot("HEAD", repo_ign)
        (repo_ign / "CnLaw/IgnoredLocal.lean").write_text(
            "theorem ignored_bad : False := sorry\n", encoding="utf-8", newline="\n"
        )
        self.assertEqual(_git(repo_ign, "status", "--porcelain=v1", "--untracked-files=all"), "")
        dirtiness_ign = verify_coverage._worktree_dirtiness(snap_ign.commit_sha, repo_ign)
        self.assertTrue(
            any("CnLaw/IgnoredLocal.lean" in item and "ignored untracked Lean" in item for item in dirtiness_ign),
            f"Expected ignored-lean dirtiness, got {dirtiness_ign!r}",
        )
        with verify_coverage.isolated_commit_workspace(snap_ign, repo_ign) as work:
            self.assertNotEqual(work.resolve(), repo_ign.resolve())
            self.assertFalse((work / "CnLaw/IgnoredLocal.lean").exists())

    def test_evidence_rejects_omitted_audited_theorem(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        mutated = copy.deepcopy(evidence)
        del mutated["audited_theorems"]["pair_ok"]
        with self.assertRaisesRegex(RuntimeError, r"Missing audited theorems:.*pair_ok"):
            verify_coverage.verify_evidence_record(mutated, plan, expected_theorems)

    def test_evidence_rejects_same_count_swapped_target_and_theorem(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        swapped_target = copy.deepcopy(evidence)
        pairing_rec = swapped_target["built_targets"].pop("CnLawNormVerify.Pairing")
        swapped_target["built_targets"]["CnLawNormVerify.Decoy"] = pairing_rec
        self.assertEqual(len(swapped_target["built_targets"]), len(evidence["built_targets"]))
        with self.assertRaisesRegex(
            RuntimeError,
            r"Missing built targets:.*CnLawNormVerify\.Pairing[\s\S]*Unexpected built targets:.*CnLawNormVerify\.Decoy",
        ):
            verify_coverage.verify_evidence_record(swapped_target, plan, expected_theorems)

        swapped_thm = copy.deepcopy(evidence)
        pair_thm_rec = swapped_thm["audited_theorems"].pop("pair_ok")
        swapped_thm["audited_theorems"]["decoy_ok"] = pair_thm_rec
        self.assertEqual(len(swapped_thm["audited_theorems"]), len(evidence["audited_theorems"]))
        with self.assertRaisesRegex(
            RuntimeError,
            r"Missing audited theorems:.*pair_ok[\s\S]*Unexpected audited theorems:.*decoy_ok",
        ):
            verify_coverage.verify_evidence_record(swapped_thm, plan, expected_theorems)

    def test_evidence_rejects_stale_commit_tree_and_blob(self) -> None:
        _, expected_theorems, old_evidence = self._baseline_plan_and_evidence()
        pairing = self.root / "CnLawNormVerify/Pairing.lean"
        pairing.write_text("theorem pair_ok : True := True.intro\n-- edited\n", encoding="utf-8", newline="\n")
        _git(self.root, "add", "CnLawNormVerify/Pairing.lean")
        _git(self.root, "commit", "-qm", "edit pairing")
        new_plan = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(
            RuntimeError,
            r"Stale evidence commit_sha[\s\S]*Stale evidence tree_oid[\s\S]*Stale build target blob_sha for CnLawNormVerify\.Pairing",
        ):
            verify_coverage.verify_evidence_record(old_evidence, new_plan, expected_theorems)

    def test_cli_inventory_requires_unique_theorems_across_batches(self) -> None:
        from unittest.mock import patch

        modules = ["CnLawNormVerify.ReviewDeclarations", "CnLawNormVerify.ReviewProofOrigins"]
        batches = [[{"module": mod, "name": "duplicate", "print_name": "duplicate"}] for mod in modules]
        with patch.object(verify_coverage, "_run_lake"), patch.object(
            verify_coverage, "_collect_inventory_batch", side_effect=batches
        ):
            with self.assertRaisesRegex(RuntimeError, "Duplicate theorem record"):
                verify_coverage.collect_independent_theorems(modules)

    def test_followup_triggers_cover_the_replay_protocol(self) -> None:
        import review_followup

        entry = "scripts/tests/review_followup_inputs_e2e.py"
        expected = {
            *review_followup.RUNNER_FILES, *review_followup.PROTOCOL_FILES,
            *review_followup.BUILD_CONFIG, "scripts/review_bindings.py",
            "scripts/tests/test_review_followup.py", entry,
        }
        configured = verify_coverage.EXPLICIT_E2E_TESTS[entry]["trigger_globs"]
        self.assertEqual(expected - set(configured), set())
        self.assertEqual(len(configured), len(set(configured)))

    def test_followup_inputs_trigger_and_missing_entry(self) -> None:
        plan, expected, evidence = self._baseline_plan_and_evidence()
        entry = "scripts/tests/review_followup_inputs_e2e.py"
        self.assertEqual(plan.explicit_e2e_tests[entry]["blob_sha"], plan.snapshot.blobs[entry])
        for path in (
            entry, "scripts/review_followup.py", "scripts/review_followup_worker.py",
            "scripts/review_inbox.py",
            "scripts/tests/test_review_followup.py", "scripts/review_bindings.py",
            "scripts/review_declarations.py", "CnLawNormVerify/ReviewDeclarations.lean",
            "scripts/sync_registry.py", "lean-toolchain", "lakefile.toml", "lake-manifest.json",
            ".github/workflows/review-evidence-followup.yml",
        ):
            with self.subTest(path=path):
                selected = verify_coverage.select_explicit_e2e_tests(plan, changed_paths=[path])
                self.assertEqual(selected[entry]["matched_paths"], [path])
                self.assertTrue(selected[entry]["should_run"])
        unrelated = verify_coverage.select_explicit_e2e_tests(plan, changed_paths=["docs/STATUS.md"])
        self.assertFalse(unrelated[entry]["should_run"])
        with self.assertRaisesRegex(RuntimeError, "Triggered explicit E2E.*review_followup_inputs"):
            verify_coverage.verify_evidence_record(evidence, plan, expected, required_e2e={entry})
        _git(self.root, "rm", "-q", entry)
        _git(self.root, "commit", "-qm", "remove required entry")
        incomplete = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, "missing from tree:[\\s\\S]*review_followup_inputs"):
            verify_coverage.assert_all_classified(incomplete)

    def test_review_helpers_and_external_suites_are_not_passing_unittests(self) -> None:
        paths = [
            "tests/fixtures/review-proof/CnLaw/Fixture.lean",
            "scripts/tests/proof_version_fixtures.py",
            "scripts/tests/review_binding_followup_example.py",
            "scripts/tests/review_pages_dom.py",
            "scripts/tests/review_progress_e2e.py",
            "scripts/tests/review_proof_e2e.py",
            "scripts/tests/review_proof_public_e2e.py",
        ]
        replay = "Tests/Judgments/PropertyOvercharge.lean"
        for rel in paths:
            target = self.root / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            target.touch()
        _git(self.root, "add", *paths)
        # Preserve both Tests/ and tests/ even on a case-insensitive checkout.
        blob = _git(self.root, "hash-object", "-w", paths[0]).strip()
        _git(self.root, "update-index", "--add", "--cacheinfo", "100644", blob, replay)
        _git(self.root, "commit", "-qm", "review fixtures and replay")
        plan, expected, evidence = self._baseline_plan_and_evidence()
        self.assertIn(replay, plan.judgment_replays)
        for rel in paths:
            with self.subTest(rel=rel):
                self.assertNotIn(rel, plan.default_unit_tests)
                self.assertNotIn(rel, evidence["explicit_tests"])
                meta = evidence["exemptions"][rel]
                self.assertEqual(meta["blob_sha"], plan.snapshot.blobs[rel])
                self.assertTrue(all(meta[key] for key in ("scope", "reason", "alternative_check")))
        evidence["exemptions"] = copy.deepcopy(evidence["exemptions"])
        evidence["exemptions"][paths[-1]]["blob_sha"] = "0" * 40
        with self.assertRaisesRegex(RuntimeError, "Evidence exemptions differ"):
            verify_coverage.verify_evidence_record(evidence, plan, expected)

    def test_explicit_e2e_triggers_and_required_status_enforcement(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        sel_pairing = verify_coverage.select_explicit_e2e_tests(
            plan, changed_paths=["CnLawNormVerify/Pairing.lean"],
        )
        self.assertTrue(sel_pairing["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])
        self.assertFalse(sel_pairing["scripts/tests/review_declarations_e2e.py"]["should_run"])

        sel_review = verify_coverage.select_explicit_e2e_tests(
            plan, changed_paths=["scripts/review_impact.py"],
        )
        self.assertFalse(sel_review["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])
        self.assertTrue(sel_review["scripts/tests/review_declarations_e2e.py"]["should_run"])

        sel_social = verify_coverage.select_explicit_e2e_tests(
            plan, changed_paths=["CnLaw/Findings/NationalAudit/Social.lean"],
        )
        self.assertFalse(sel_social["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])
        self.assertTrue(sel_social["scripts/tests/review_declarations_e2e.py"]["should_run"])

        # Triggered E2E cannot pass validation with status='not_run'.
        with self.assertRaisesRegex(RuntimeError, r"Triggered explicit E2E test must have status 'passed'"):
            verify_coverage.verify_evidence_record(
                evidence,
                plan,
                expected_theorems,
                required_e2e={"scripts/tests/norm_verify_lookup_e2e.py"},
            )
        evidence["explicit_tests"]["scripts/tests/norm_verify_lookup_e2e.py"]["status"] = "passed"
        # 'passed' without structured unskipped execution counts must still be rejected.
        with self.assertRaisesRegex(RuntimeError, r"lacks full unskipped execution counts"):
            verify_coverage.verify_evidence_record(
                evidence,
                plan,
                expected_theorems,
                required_e2e={"scripts/tests/norm_verify_lookup_e2e.py"},
            )
        evidence["explicit_tests"]["scripts/tests/norm_verify_lookup_e2e.py"].update({
            "tests_run": 1,
            "executed": 1,
            "skipped": 0,
            "failures": 0,
            "errors": 0,
            "unexpected_successes": 0,
        })
        verify_coverage.verify_evidence_record(
            evidence,
            plan,
            expected_theorems,
            required_e2e={"scripts/tests/norm_verify_lookup_e2e.py"},
        )

    def test_evidence_rejects_unexpected_successes_and_metadata_tampering(self) -> None:
        plan, expected_theorems, evidence = self._baseline_plan_and_evidence()
        evidence["explicit_tests"]["scripts/tests/norm_verify_lookup_e2e.py"].update({
            "status": "passed",
            "tests_run": 1,
            "executed": 1,
            "skipped": 0,
            "failures": 0,
            "errors": 0,
            "unexpected_successes": 0,
        })
        verify_coverage.verify_evidence_record(evidence, plan, expected_theorems)

        # 1) unexpected_successes = 1 (or bool) must fail closed on replay.
        bad_unexp = copy.deepcopy(evidence)
        bad_unexp["explicit_tests"]["scripts/tests/norm_verify_lookup_e2e.py"]["unexpected_successes"] = 1
        with self.assertRaisesRegex(RuntimeError, r"unexpected_successes=1"):
            verify_coverage.verify_evidence_record(bad_unexp, plan, expected_theorems)

        bad_bool = copy.deepcopy(evidence)
        bad_bool["explicit_tests"]["scripts/tests/norm_verify_lookup_e2e.py"]["unexpected_successes"] = False
        with self.assertRaisesRegex(RuntimeError, r"unexpected_successes=False"):
            verify_coverage.verify_evidence_record(bad_bool, plan, expected_theorems)

        # 2) Tampered built_target path or layer must fail closed.
        bad_build_path = copy.deepcopy(evidence)
        bad_build_path["built_targets"]["CnLawNormVerify.Pairing"]["path"] = "CnLawNormVerify/Other.lean"
        with self.assertRaisesRegex(RuntimeError, r"Build target path mismatch for CnLawNormVerify\.Pairing"):
            verify_coverage.verify_evidence_record(bad_build_path, plan, expected_theorems)

        bad_build_layer = copy.deepcopy(evidence)
        bad_build_layer["built_targets"]["CnLawNormVerify.Pairing"]["layer"] = "national"
        with self.assertRaisesRegex(RuntimeError, r"Build target layer mismatch for CnLawNormVerify\.Pairing"):
            verify_coverage.verify_evidence_record(bad_build_layer, plan, expected_theorems)

        # 3) Tampered audited_theorem path must fail closed.
        bad_thm_path = copy.deepcopy(evidence)
        bad_thm_path["audited_theorems"]["pair_ok"]["path"] = "CnLawNormVerify/Wrong.lean"
        with self.assertRaisesRegex(RuntimeError, r"Audited theorem path mismatch for pair_ok"):
            verify_coverage.verify_evidence_record(bad_thm_path, plan, expected_theorems)

        # 4) Tampered explicit test trigger_globs must fail closed.
        bad_globs = copy.deepcopy(evidence)
        bad_globs["explicit_tests"]["scripts/tests/review_declarations_e2e.py"]["trigger_globs"] = []
        with self.assertRaisesRegex(RuntimeError, r"trigger_globs mismatch"):
            verify_coverage.verify_evidence_record(bad_globs, plan, expected_theorems)

        # 5) Bool masquerading as int in counts must fail closed.
        bad_count_bool = copy.deepcopy(evidence)
        bad_count_bool["counts"]["core_cnlaw"] = True
        with self.assertRaisesRegex(RuntimeError, r"Evidence counts mismatch"):
            verify_coverage.verify_evidence_record(bad_count_bool, plan, expected_theorems)

    def test_shell_lake_launcher_enters_isolated_checkout(self) -> None:
        from unittest.mock import patch

        with (
            patch.object(verify_coverage, "_use_native_lake", return_value=False),
            patch.object(verify_coverage, "lean_file_path", return_value="/mnt/c/isolated tree") as path,
            patch.object(verify_coverage, "lean_cmd", return_value=["wsl", "bash"]) as launcher,
            patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], 0, "")),
        ):
            verify_coverage._run_lake(["env", "lean", "--stdin"], cwd=self.root)
        path.assert_called_once_with(self.root.resolve())
        launcher.assert_called_once_with("cd '/mnt/c/isolated tree' && lake env lean --stdin")

    def test_discovery_and_explicit_tests_ignore_stale_bytecode(self) -> None:
        # A checkout can replace source in the same second without changing its size.
        # Git ignores the old timestamp-based cache, even with a clean worktree.
        paths = ["scripts/tests/test_sample.py", "scripts/tests/review_declarations_e2e.py"]
        stamps: list[tuple[Path, int]] = []
        for rel, before, after in (
            (paths[0], "test_ok", "demo_ok"),
            (paths[1], "(True)", "(0==1)"),
        ):
            path = self.root / rel
            old = path.read_text(encoding="utf-8")
            new = old.replace(before, after)
            self.assertNotEqual(old, new)
            self.assertEqual(len(old), len(new))
            stamp = path.stat().st_mtime_ns
            py_compile.compile(str(path), doraise=True,
                               invalidation_mode=py_compile.PycInvalidationMode.TIMESTAMP)
            path.write_text(new, encoding="utf-8", newline="\n")
            # Ensure Git stages the same-size content reliably across filesystems (e.g. NTFS),
            # then restore the original mtime so the stale .pyc timestamp matches the new file.
            os.utime(path, ns=(stamp + 2_000_000_000, stamp + 2_000_000_000))
            stamps.append((path, stamp))
        _git(self.root, "add", *paths)
        _git(self.root, "commit", "-qm", "replace test sources without changing size or mtime")
        for path, stamp in stamps:
            os.utime(path, ns=(stamp, stamp))
        self.assertEqual(_git(self.root, "status", "--porcelain"), "")
        plan = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, "produced 0 cases"):
            verify_coverage.verify_default_unit_test_discovery(plan, self.root)
        selection = verify_coverage.select_explicit_e2e_tests(plan, changed_paths=paths)
        with _expected_negative_control("ReviewE2E stale bytecode"):
            with self.assertRaisesRegex(RuntimeError, "Explicit E2E test failed"):
                verify_coverage.run_explicit_e2e_tests(plan, selection, self.root)

    def test_e2e_dirty_dependency_is_isolated_and_cannot_forge_pass(self) -> None:
        from unittest.mock import patch

        dep = self.root / "scripts/review_impact.py"
        dep.write_text("VALUE = 'broken'\n", encoding="utf-8", newline="\n")
        e2e = self.root / "scripts/tests/review_declarations_e2e.py"
        e2e.write_text(
            "import sys, unittest\n"
            "from pathlib import Path\n"
            "sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))\n"
            "import review_impact\n\n"
            "class DepCheckE2E(unittest.TestCase):\n"
            "    def test_dep(self):\n"
            "        self.assertEqual(review_impact.VALUE, 'fixed')\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/review_impact.py", "scripts/tests/review_declarations_e2e.py")
        _git(self.root, "commit", "-qm", "commit broken review_impact dep")
        base_before = _git(self.root, "rev-parse", "HEAD~1").strip()

        # Fix ONLY the working tree copy of scripts/review_impact.py without committing.
        dep.write_text("VALUE = 'fixed'\n", encoding="utf-8", newline="\n")

        # 1) Direct runner fails closed because the working tree diverges from HEAD.
        plan = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        sel = verify_coverage.select_explicit_e2e_tests(plan, run_all=True)
        with self.assertRaisesRegex(RuntimeError, r"Working tree diverges[\s\S]*scripts/review_impact\.py"):
            verify_coverage.run_explicit_e2e_tests(plan, sel, self.root)

        # 2) CLI main() materializes an isolated checkout of committed HEAD, so the broken
        #    committed review_impact.py still runs and fails despite the dirty working tree fix.
        with patch.object(verify_coverage, "ROOT", self.root):
            with _expected_negative_control("DepCheckE2E isolated fixed tree"):
                with self.assertRaisesRegex(RuntimeError, r"Explicit E2E test failed[\s\S]*review_declarations_e2e\.py"):
                    verify_coverage.main(["--ref", "HEAD", "--base", base_before, "--run-triggered"])

    def test_explicit_e2e_runner_blocks_skipped_cases_and_dirty_worktree(self) -> None:
        base = _git(self.root, "rev-parse", "HEAD").strip()
        e2e = self.root / "scripts/tests/norm_verify_lookup_e2e.py"
        # 1) A committed test whose only case is skipped must fail closed, never 'passed'.
        e2e.write_text(
            "import unittest\n\n"
            "class SkippedE2E(unittest.TestCase):\n"
            "    @unittest.skip('missing lake')\n"
            "    def test_skipped(self):\n"
            "        self.assertTrue(True)\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/tests/norm_verify_lookup_e2e.py")
        _git(self.root, "commit", "-qm", "skip lookup e2e")
        plan = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        changed = verify_coverage.changed_paths_since(base, "HEAD", self.root)
        sel = verify_coverage.select_explicit_e2e_tests(plan, changed_paths=changed)
        self.assertTrue(sel["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])
        with self.assertRaisesRegex(RuntimeError, r"did not execute all required cases"):
            verify_coverage.run_explicit_e2e_tests(plan, sel, self.root)

        # 2) Editing a committed failing test on disk to pass must fail closed on blob mismatch.
        e2e.write_text(
            "import unittest\n\n"
            "class FailingE2E(unittest.TestCase):\n"
            "    def test_fail(self):\n"
            "        self.fail('committed failure')\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/tests/norm_verify_lookup_e2e.py")
        _git(self.root, "commit", "-qm", "failing lookup e2e")
        plan_fail = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        sel_fail = verify_coverage.select_explicit_e2e_tests(plan_fail, run_all=True)
        e2e.write_text(
            "import unittest\n\n"
            "class TamperedPassE2E(unittest.TestCase):\n"
            "    def test_pass(self):\n"
            "        self.assertTrue(True)\n",
            encoding="utf-8",
            newline="\n",
        )
        with self.assertRaisesRegex(RuntimeError, r"Working tree diverges[\s\S]*norm_verify_lookup_e2e\.py"):
            verify_coverage.run_explicit_e2e_tests(plan_fail, sel_fail, self.root)

        # 3) A clean committed passing test succeeds with exact counts.
        _git(self.root, "add", "scripts/tests/norm_verify_lookup_e2e.py")
        _git(self.root, "commit", "-qm", "passing lookup e2e")
        plan_ok = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        sel_ok = verify_coverage.select_explicit_e2e_tests(plan_ok, changed_paths=["scripts/tests/norm_verify_lookup_e2e.py"])
        res = verify_coverage.run_explicit_e2e_tests(plan_ok, sel_ok, self.root)
        rec = res["scripts/tests/norm_verify_lookup_e2e.py"]
        self.assertEqual(rec["status"], "passed")
        self.assertEqual((rec["tests_run"], rec["executed"], rec["skipped"], rec["failures"], rec["errors"]), (1, 1, 0, 0, 0))

    def test_deleting_or_renaming_pairing_still_triggers_lookup_e2e(self) -> None:
        base = _git(self.root, "rev-parse", "HEAD").strip()
        # Rename Pairing.lean -> PairingV2.lean with identical bytes (100% git rename).
        pairing = self.root / "CnLawNormVerify/Pairing.lean"
        renamed = self.root / "CnLawNormVerify/PairingV2.lean"
        renamed.write_text(pairing.read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
        pairing.unlink()
        _git(self.root, "add", "-u", "CnLawNormVerify/Pairing.lean")
        _git(self.root, "add", "CnLawNormVerify/PairingV2.lean")
        _git(self.root, "commit", "-qm", "rename pairing")

        changed_rename = verify_coverage.changed_paths_since(base, "HEAD", self.root)
        self.assertIn("CnLawNormVerify/Pairing.lean", changed_rename)
        self.assertIn("CnLawNormVerify/PairingV2.lean", changed_rename)
        plan_rename = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        sel_rename = verify_coverage.select_explicit_e2e_tests(plan_rename, changed_paths=changed_rename)
        self.assertTrue(sel_rename["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])

        # Pure deletion of Pairing.lean from baseline also triggers lookup E2E.
        _git(self.root, "checkout", "-q", base)
        (self.root / "CnLawNormVerify/Pairing.lean").unlink()
        _git(self.root, "add", "-u", "CnLawNormVerify/Pairing.lean")
        _git(self.root, "commit", "-qm", "delete pairing")
        changed_del = verify_coverage.changed_paths_since(base, "HEAD", self.root)
        self.assertIn("CnLawNormVerify/Pairing.lean", changed_del)
        plan_del = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        sel_del = verify_coverage.select_explicit_e2e_tests(plan_del, changed_paths=changed_del)
        self.assertTrue(sel_del["scripts/tests/norm_verify_lookup_e2e.py"]["should_run"])

    def test_default_test_classification_and_unittest_discovery_reject_unrunnable_files(self) -> None:
        import json
        from unittest.mock import patch

        # Baseline passes both classification and live unittest discovery parity.
        plan_ok = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        counts = verify_coverage.verify_default_unit_test_discovery(plan_ok, self.root)
        self.assertEqual(counts, {"scripts/tests/test_sample.py": 1})

        # Hyphenated test filename is invisible to unittest discovery and must be rejected.
        hyphen = self.root / "scripts/tests/test_tree-coverage.py"
        hyphen.write_text(
            "import unittest\nclass Hidden(unittest.TestCase):\n    def test_x(self): self.assertTrue(True)\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/tests/test_tree-coverage.py")
        _git(self.root, "commit", "-qm", "add hyphenated test file")
        plan_hyphen = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, r"Unclassified scripts/tests/\*\.py[\s\S]*test_tree-coverage\.py"):
            verify_coverage.assert_all_classified(plan_hyphen)
        hyphen.unlink()
        _git(self.root, "add", "-u", "scripts/tests/test_tree-coverage.py")
        _git(self.root, "commit", "-qm", "remove hyphenated test file")

        # Module-level pytest-style test function has 0 unittest TestCase methods and must be rejected.
        mod_funcs = self.root / "scripts/tests/test_module_functions.py"
        mod_funcs.write_text("def test_plain():\n    assert True\n", encoding="utf-8", newline="\n")
        _git(self.root, "add", "scripts/tests/test_module_functions.py")
        _git(self.root, "commit", "-qm", "add module-level test function")
        plan_zero = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        with self.assertRaisesRegex(RuntimeError, r"0 discoverable unittest TestCase methods[\s\S]*test_module_functions\.py"):
            verify_coverage.assert_all_classified(plan_zero)
        with self.assertRaisesRegex(RuntimeError, r"produced 0 cases under unittest discovery[\s\S]*test_module_functions\.py"):
            verify_coverage.verify_default_unit_test_discovery(plan_zero, self.root)
        with patch.object(verify_coverage, "ROOT", self.root):
            with self.assertRaisesRegex(RuntimeError, r"produced 0 cases under unittest discovery"):
                verify_coverage.main(["--audit-independent", "--layer", "national", "--no-base"])
        mod_funcs.unlink()
        _git(self.root, "add", "-u", "scripts/tests/test_module_functions.py")
        _git(self.root, "commit", "-qm", "remove module-level test function")

        # TestCase implementing only runTest() is genuinely discovered by unittest and must pass.
        runtest_file = self.root / "scripts/tests/test_runtest.py"
        runtest_file.write_text(
            "import unittest\n\n"
            "class RunTestOnly(unittest.TestCase):\n"
            "    def runTest(self):\n"
            "        self.assertTrue(True)\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/tests/test_runtest.py")
        _git(self.root, "commit", "-qm", "add runTest-only unittest file")
        plan_rt = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        verify_coverage.assert_all_classified(plan_rt)
        counts_rt = verify_coverage.verify_default_unit_test_discovery(plan_rt, self.root)
        self.assertEqual(counts_rt["scripts/tests/test_runtest.py"], 1)

        # Inherited TestCase subclass without local def test* is accepted by live unittest discovery.
        helper_base = self.root / "scripts/shared_test_base.py"
        helper_base.write_text(
            "import unittest\n\n"
            "class SharedBase(unittest.TestCase):\n"
            "    def test_inherited(self):\n"
            "        self.assertTrue(True)\n",
            encoding="utf-8",
            newline="\n",
        )
        inherited_file = self.root / "scripts/tests/test_inherited.py"
        inherited_file.write_text(
            "import scripts.shared_test_base as shared_base\n\n"
            "class ChildSuite(shared_base.SharedBase):\n"
            "    pass\n",
            encoding="utf-8",
            newline="\n",
        )
        _git(self.root, "add", "scripts/shared_test_base.py", "scripts/tests/test_inherited.py")
        _git(self.root, "commit", "-qm", "add inherited unittest file")
        plan_inh = verify_coverage.classify_tree(verify_coverage.git_tree_snapshot("HEAD", self.root), self.root)
        counts_inh = verify_coverage.verify_default_unit_test_discovery(plan_inh, self.root)
        self.assertEqual(counts_inh["scripts/tests/test_inherited.py"], 1)

        # National CI does not pass --check-test-discovery. Evidence must count
        # inherited suites and preserve the live discovery result on replay.
        # A separate core-only suite requires a dependency absent from national.
        sample = self.root / "scripts/tests/test_sample.py"
        sample.write_text("import missing_core_dependency\n" + sample.read_text(encoding="utf-8"),
                          encoding="utf-8", newline="\n")
        _git(self.root, "add", "scripts/tests/test_sample.py")
        _git(self.root, "commit", "-qm", "model a core-only test dependency")
        national = ["--layer", "national", "--no-base"]
        evidence = self.root / "coverage.json"
        inventory = {"modules": ["CnLawNormVerify.NationalTool"], "theorems": []}
        with (
            patch.object(verify_coverage, "ROOT", self.root),
            patch.object(verify_coverage, "_run_lake", return_value=json.dumps(inventory)),
        ):
            with self.assertRaisesRegex(RuntimeError, "missing_core_dependency"):
                verify_coverage.main(["--check-test-discovery"])
            self.assertEqual(verify_coverage.main([
                *national, "--audit-independent", "--write-evidence", str(evidence),
            ]), 0)
            self.assertEqual(json.loads(evidence.read_text(encoding="utf-8"))["counts"]["default_unit_tests"], 3)
            self.assertEqual(verify_coverage.main([*national, "--verify-evidence", str(evidence)]), 0)


class IncrementalConformanceSelectionTests(unittest.TestCase):
    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        _git(self.root, "init", "-q")
        _git(self.root, "config", "user.email", "test@example.invalid")
        _git(self.root, "config", "user.name", "test")

    def _write(self, rel: str, content: str) -> None:
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")

    def test_inventory_budget_is_local_and_preserves_structural_imports(self) -> None:
        from unittest.mock import patch

        check = check_semantics_conformance
        self._write("CnLaw/Semantics/Example.lean", "")
        self._write("scripts/norm_verify_registrations.json", '{"sources": [], "groups": []}\n')
        drivers = []

        def capture(cmd, **kwargs):
            if cmd[:3] == ["lake", "env", "lean"]:
                drivers.append(Path(cmd[3]).read_text(encoding="utf-8"))
            return subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")

        with (
            patch.object(check, "ROOT", self.root),
            patch.object(
                check,
                "structural_snapshot_driver_inputs",
                return_value=(["CnLawNational.Sample"], "[]", "", "[]"),
            ),
            patch.object(check, "edition_reverse_dependents", return_value=set()) as dependents,
            patch.object(check, "edition_owner_candidates", return_value=set()),
            patch.object(check, "organization_owner_candidates", return_value=set()),
            patch.object(check, "changed_edition_candidates", return_value=set()),
            patch.object(check, "scripts_lean_violations", return_value=[]),
            patch.object(check, "changed_modules", return_value=["CnLaw.Semantics.Example"]),
            patch.object(check, "detect_pr_number", return_value=None),
            patch.object(subprocess, "run", side_effect=capture),
        ):
            self.assertEqual(check.main(["--inventory"]), 0)
            dependents.assert_not_called()
            self.assertEqual(check.main(["--base", "HEAD"]), 0)
            dependents.assert_called_once()
        inventory, incremental = drivers
        self.assertIn("import CnLawNational.Sample\n", inventory)
        self.assertRegex(inventory, r'set_option maxHeartbeats [1-9]\d* in\n#eval auditSemantics \["CnLaw.Semantics.Example"\] "\." true false')
        self.assertNotIn("maxHeartbeats", incremental)
        self.assertIn('#eval auditSemantics ["CnLaw.Semantics.Example"] "." false false', incremental)

    def test_git_batch_reads_while_writing_and_rejects_incomplete_output(self) -> None:
        from unittest.mock import patch

        first, second = "a" * 40, "b" * 40
        payload = "法\n".encode("utf-8")
        reply = f"{first} blob {len(payload)}\n".encode() + payload + f"\n{second} blob 0\n\n".encode()
        with patch.object(subprocess, "run") as run:
            run.return_value = subprocess.CompletedProcess([], 0, reply, b"")
            self.assertEqual(
                check_semantics_conformance._git_batch_read_blobs([first, first, second], self.root),
                {first: "法\n", second: ""},
            )
            self.assertEqual(run.call_args.kwargs["input"], f"{first}\n{second}\n".encode())
            self.assertTrue(run.call_args.kwargs["capture_output"])
            run.return_value.stdout = reply[:-1]
            with self.assertRaisesRegex(RuntimeError, "truncated blob"):
                check_semantics_conformance._git_batch_read_blobs([first, second], self.root)

    def test_changed_modules_expands_transitive_tagged_dependents_and_skips_legacy(self) -> None:
        self._write("CnLaw/Semantics/Shared/Base.lean", "@[legal_model] def baseRule : Nat := 1\n")
        self._write("CnLaw/Semantics/Shared/Mid.lean", "import CnLaw.Semantics.Shared.Base\ndef mid : Nat := baseRule\n")
        self._write(
            "CnLaw/Semantics/Shared/Top.lean",
            "import CnLaw.Semantics.Shared.Mid\n@[legal_model] def topRule : Nat := mid\n",
        )
        self._write(
            "CnLaw/Semantics/Shared/LegacyUntagged.lean",
            "import CnLaw.Semantics.Shared.Base\ndef legacyVal : Nat := baseRule\n",
        )
        self._write(
            "CnLaw/Semantics/Shared/CommentedOnly.lean",
            "/- import CnLaw.Semantics.Shared.Base -/\n@[legal_model] def independent : Nat := 2\n",
        )
        _git(self.root, "add", "CnLaw/Semantics")
        _git(self.root, "commit", "-qm", "initial semantics")
        base = _git(self.root, "rev-parse", "HEAD").strip()

        self._write("CnLaw/Semantics/Shared/Base.lean", "@[legal_auxiliary \"helper\"] def baseRule : Nat := 1\n")
        _git(self.root, "add", "CnLaw/Semantics/Shared/Base.lean")
        _git(self.root, "commit", "-qm", "modify base only")

        direct = check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=False)
        self.assertEqual(direct, ["CnLaw.Semantics.Shared.Base"])
        expanded = check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True)
        self.assertEqual(
            expanded,
            ["CnLaw.Semantics.Shared.Base", "CnLaw.Semantics.Shared.Top"],
        )

    def test_migrating_untagged_legacy_shared_does_not_pull_in_untouched_importers(self) -> None:
        self._write("CnLaw/Semantics/Shared/LegacyBase.lean", "def legacyFine : Nat := 100\n")
        self._write(
            "CnLaw/Semantics/Shared/PartialImporter.lean",
            "import CnLaw.Semantics.Shared.LegacyBase\n@[legal_model] def importedVal : Nat := legacyFine\n",
        )
        _git(self.root, "add", "CnLaw/Semantics")
        _git(self.root, "commit", "-qm", "legacy base with partial importer")
        base = _git(self.root, "rev-parse", "HEAD").strip()

        self._write("CnLaw/Semantics/Shared/LegacyBase.lean", "@[legal_model] def legacyFine : Nat := 100\n")
        _git(self.root, "add", "CnLaw/Semantics/Shared/LegacyBase.lean")
        _git(self.root, "commit", "-qm", "migrate legacy base")

        self.assertEqual(
            check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True),
            ["CnLaw.Semantics.Shared.LegacyBase"],
        )

    def test_changed_modules_includes_git_type_change_T(self) -> None:
        target_blob = _git(self.root, "hash-object", "-w", "--stdin") if False else subprocess.check_output(
            ["git", "hash-object", "-w", "--stdin"],
            cwd=self.root,
            input="Other.lean",
            text=True,
        ).strip()
        _git(self.root, "update-index", "--add", "--cacheinfo", f"120000,{target_blob},CnLaw/Semantics/TypeSwap.lean")
        _git(self.root, "commit", "-qm", "symlink entry")
        base = _git(self.root, "rev-parse", "HEAD").strip()

        file_blob = subprocess.check_output(
            ["git", "hash-object", "-w", "--stdin"],
            cwd=self.root,
            input="def swapped : Nat := 1\n",
            text=True,
        ).strip()
        _git(self.root, "update-index", "--cacheinfo", f"100644,{file_blob},CnLaw/Semantics/TypeSwap.lean")
        _git(self.root, "commit", "-qm", "replace symlink with regular file")
        status = _git(self.root, "diff", "--name-status", base, "HEAD").strip()
        self.assertTrue(status.startswith("T\t"), f"Expected Git type change T, got: {status!r}")
        self.assertEqual(
            check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=False),
            ["CnLaw.Semantics.TypeSwap"],
        )

    def test_changed_modules_handles_spaced_multi_attrs_and_quoted_imports(self) -> None:
        self._write("CnLaw/Semantics/Shared/Base.lean", "@[inline, legal_model] def baseRule : Nat := 1\n")
        self._write("CnLaw/Semantics/Shared/Mid.lean", "import CnLaw.Semantics.Shared.Base\ndef mid : Nat := baseRule\n")
        self._write(
            "CnLaw/Semantics/Shared/Top.lean",
            "import CnLaw.Semantics.Shared.«Mid»\n@[ legal_source ]\ndef topVal : Nat := mid\n",
        )
        _git(self.root, "add", "CnLaw/Semantics")
        _git(self.root, "commit", "-qm", "quoted import and spaced multi attrs")
        base = _git(self.root, "rev-parse", "HEAD").strip()

        self._write("CnLaw/Semantics/Shared/Base.lean", "@[legal_auxiliary \"helper\"] def baseRule : Nat := 1\n")
        _git(self.root, "add", "CnLaw/Semantics/Shared/Base.lean")
        _git(self.root, "commit", "-qm", "reclassify base")

        # Works via Lean-parsed headers/attributes when Lake is present.
        expanded = check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True)
        self.assertEqual(expanded, ["CnLaw.Semantics.Shared.Base", "CnLaw.Semantics.Shared.Top"])

        # Also works via Python fallback if Lean metadata helper is unavailable.
        from unittest.mock import patch
        with patch.object(check_semantics_conformance, "_lean_parse_imports", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_imports", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_attributes", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_summaries", return_value=None):
            fallback = check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True)
        self.assertEqual(fallback, ["CnLaw.Semantics.Shared.Base", "CnLaw.Semantics.Shared.Top"])

    def test_changed_modules_tracks_proof_only_top_and_renamed_base(self) -> None:
        from unittest.mock import patch

        self._write("CnLaw/Semantics/Shared/Base.lean", "@[legal_model] def baseRule : Nat := 1\n")
        self._write("CnLaw/Semantics/Shared/Mid.lean", "import CnLaw.Semantics.Shared.Base\ndef mid : Nat := baseRule\n")
        self._write(
            "CnLaw/Semantics/Shared/ProofOnlyTop.lean",
            "import CnLaw.Semantics.Shared.Mid\ntheorem topJudgment : baseRule = 1 := rfl\n",
        )
        self._write(
            "CnLaw/Semantics/Shared/TaggedTop.lean",
            "import CnLaw.Semantics.Shared.Mid\n@[legal_source] def topSrc : Nat := 0\ntheorem taggedJudgment : baseRule = 1 := rfl\n",
        )
        _git(self.root, "add", "CnLaw/Semantics")
        _git(self.root, "commit", "-qm", "baseline with proof-only and tagged top")
        base = _git(self.root, "rev-parse", "HEAD").strip()

        # Rename Base -> BaseV2 while reclassifying and updating Mid's import.
        (self.root / "CnLaw/Semantics/Shared/Base.lean").unlink()
        self._write("CnLaw/Semantics/Shared/BaseV2.lean", '@[legal_auxiliary "helper"] def baseRule : Nat := 1\n')
        self._write("CnLaw/Semantics/Shared/Mid.lean", "import CnLaw.Semantics.Shared.BaseV2\ndef mid : Nat := baseRule\n")
        _git(self.root, "add", "-u", "CnLaw/Semantics/Shared/Base.lean")
        _git(self.root, "add", "CnLaw/Semantics/Shared/BaseV2.lean", "CnLaw/Semantics/Shared/Mid.lean")
        _git(self.root, "commit", "-qm", "rename base and update mid")

        expected = [
            "CnLaw.Semantics.Shared.BaseV2",
            "CnLaw.Semantics.Shared.Mid",
            "CnLaw.Semantics.Shared.ProofOnlyTop",
            "CnLaw.Semantics.Shared.TaggedTop",
        ]
        self.assertEqual(
            check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True),
            expected,
        )
        with patch.object(check_semantics_conformance, "_lean_parse_imports", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_imports", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_attributes", return_value=None), \
                patch.object(check_semantics_conformance, "_lean_parse_source_summaries", return_value=None):
            self.assertEqual(
                check_semantics_conformance.changed_modules(base, root=self.root, include_reverse_deps=True),
                expected,
            )

    def test_untagged_reexport_rechecks_mixed_theorem_importer(self) -> None:
        from unittest.mock import patch

        self._write(
            "CnLaw/Semantics/Shared/Base.lean",
            '@[legal_model] def A.rule : Nat := 1\n@[legal_auxiliary "helper"] def B.rule : Nat := 1\n',
        )
        mid = "CnLaw/Semantics/Shared/Mid.lean"
        exports = "import CnLaw.Semantics.Shared.Base\nnamespace API\nexport A (rule)\nend API\n"
        self._write(mid, exports)
        self._write(
            "CnLaw/Semantics/Shared/Top.lean",
            "import CnLaw.Semantics.Shared.Mid\nlocal instance : Inhabited (Fin 5) := ⟨0⟩\n"
            "theorem judgment : API.rule = 1 := rfl\n",
        )
        _git(self.root, "add", "CnLaw/Semantics")
        _git(self.root, "commit", "-qm", "re-export model")
        self._write(mid, exports.replace("export A", "export B"))
        _git(self.root, "add", mid)
        _git(self.root, "commit", "-qm", "redirect the re-export")
        expected = ["CnLaw.Semantics.Shared.Mid", "CnLaw.Semantics.Shared.Top"]
        self.assertEqual(check_semantics_conformance.changed_modules("HEAD^", root=self.root), expected)
        with patch.object(check_semantics_conformance, "_ensure_lean_metadata_tools", return_value=False):
            self.assertEqual(check_semantics_conformance.changed_modules("HEAD^", root=self.root), expected)

    def test_matching_text_in_another_importer_is_not_preexisting_debt(self) -> None:
        extract = check_semantics_conformance._extract_error_lines
        before = extract("ARCHITECTURE REVIEW CnLaw.Semantics.A: 1 issue(s)\nERROR shared\n")
        after = extract("ARCHITECTURE REVIEW CnLaw.Semantics.B: 1 issue(s)\nERROR shared\n")
        self.assertEqual(check_semantics_conformance.filter_new_reverse_dep_errors(after, before), after)

    def test_filter_new_reverse_dep_errors_ignores_preexisting_baseline_errors(self) -> None:
        pre = ["ERROR Legacy.old: pre-existing issue"]
        head = [
            "ERROR Legacy.old: pre-existing issue",
            "ERROR TransitiveProbe.topJudgment: theorem statement has no bound legal model",
        ]
        self.assertEqual(
            check_semantics_conformance.filter_new_reverse_dep_errors(head, pre),
            ["ERROR TransitiveProbe.topJudgment: theorem statement has no bound legal model"],
        )
        self.assertEqual(check_semantics_conformance.filter_new_reverse_dep_errors(pre, pre), [])


@unittest.skipUnless(shutil.which("lake"), "Lake is required for real Lean 3-layer conformance counterexample")
class TransitiveConformanceExperimentTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        subprocess.run(
            ["lake", "build", "CnLawNormVerify.Conformance", "CnLaw.Kernel.LegalModel.Attributes",
             "CnLaw.Semantics.Shared.ActionVocabulary"],
            cwd=ROOT,
            check=True,
        )

    def _run_audit(self, root: Path, modules: list[str]) -> subprocess.CompletedProcess[str]:
        driver = root / "AuditTransitive.lean"
        driver.write_text(
            "".join(f"import {m}\n" for m in modules)
            + "import CnLawNormVerify.Conformance\n"
            + f'\n#eval auditSemantics [{", ".join(f"{m!r}" for m in modules).replace(chr(39), chr(34))}] "{root.as_posix()}"\n',
            encoding="utf-8",
        )
        env = os.environ.copy()
        lean_path = subprocess.check_output(
            ["lake", "env", sys.executable, "-c", "import os; print(os.environ.get('LEAN_PATH', ''))"],
            cwd=ROOT,
            text=True,
        ).strip()
        env["LEAN_PATH"] = str(root) + os.pathsep + lean_path
        return subprocess.run(
            ["lean", str(driver)],
            cwd=ROOT,
            env=env,
            capture_output=True,
            text=True,
            encoding="utf-8",
        )

    def test_three_layer_shared_dependency_regression_escaped_direct_only_check(self) -> None:
        """Empirical #2034 counterexample: changing Base breaks Top even when Base alone passes.

        Uses valid Lean syntax variants (`@[inline, legal_model]`, `@[ legal_source ]`,
        and guillemet-quoted imports `«TransitiveMidFixture»`) and feeds the actual output of
        `check_semantics_conformance.changed_modules()` directly into `auditSemantics`.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _git(root, "init", "-q")
            _git(root, "config", "user.email", "test@example.invalid")
            _git(root, "config", "user.name", "test")
            pkg = root / "CnLaw" / "Semantics" / "Shared"
            pkg.mkdir(parents=True)
            for entry in (ROOT / ".lake/build/lib/lean/CnLaw").iterdir():
                if entry.name != "Semantics":
                    (root / "CnLaw" / entry.name).symlink_to(entry, target_is_directory=entry.is_dir())
            (pkg / "ActionVocabulary.olean").symlink_to(
                ROOT / ".lake/build/lib/lean/CnLaw/Semantics/Shared/ActionVocabulary.olean"
            )

            base_mod = "CnLaw.Semantics.Shared.TransitiveBaseFixture"
            mid_mod = "CnLaw.Semantics.Shared.TransitiveMidFixture"
            top_mod = "CnLaw.Semantics.Shared.TransitiveTopFixture"
            lean_path = subprocess.check_output(
                ["lake", "env", sys.executable, "-c", "import os; print(os.environ.get('LEAN_PATH', ''))"],
                cwd=ROOT,
                text=True,
            ).strip()

            def compile_mod(mod: str, body: str) -> str:
                rel = mod.replace(".", "/") + ".lean"
                src = root / rel
                src.write_text(body, encoding="utf-8", newline="\n")
                env = os.environ.copy()
                env["LEAN_PATH"] = str(root) + os.pathsep + lean_path
                subprocess.run(
                    ["lean", "--root=" + str(root), "-o", str(src.with_suffix(".olean")), str(src)],
                    cwd=ROOT,
                    env=env,
                    check=True,
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                )
                return rel

            base_before = """import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
open CnLaw
namespace TransitiveProbe
@[inline, legal_model] def baseRule : Nat := 1
@[legal_model] def baseBinding : LegalModel Nat :=
  ⟨{ source := ⟨⟨.pending "fixture" "Fixture only", "2025-01-01", (.ordinary 1), "1"⟩, "第一条 基准规则"⟩
     methods := [.literal]
     conclusion := "基准规则结论"
     scopeNote := "对照范围" }, baseRule⟩
end TransitiveProbe
"""
            mid_src = f"""import {base_mod}
namespace TransitiveProbe
def midPassthrough : Nat := baseRule
end TransitiveProbe
"""
            top_src = """import CnLaw.Semantics.Shared.«TransitiveMidFixture»
open CnLaw
namespace TransitiveProbe
@[ legal_source ] def topSource : LawSource.SourceText :=
  ⟨⟨.pending "fixture" "Fixture only", "2025-01-01", (.ordinary 2), "1"⟩, "第二条 引用规则"⟩
theorem topJudgment : baseRule = 1 := rfl
end TransitiveProbe
"""
            base_rel = compile_mod(base_mod, base_before)
            mid_rel = compile_mod(mid_mod, mid_src)
            top_rel = compile_mod(top_mod, top_src)
            _git(root, "add", base_rel, mid_rel, top_rel)
            _git(root, "commit", "-qm", "baseline three-layer fixture")
            base_sha = _git(root, "rev-parse", "HEAD").strip()

            # Baseline: both Base and Top pass conformance.
            baseline = self._run_audit(root, [base_mod, top_mod])
            self.assertEqual(baseline.returncode, 0, baseline.stdout + baseline.stderr)

            # Mutate ONLY Base: drop LegalModel binding and reclassify baseRule as auxiliary.
            base_after = """import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
open CnLaw
namespace TransitiveProbe
@[legal_auxiliary "refactored pure helper"] def baseRule : Nat := 1
end TransitiveProbe
"""
            compile_mod(base_mod, base_after)
            compile_mod(mid_mod, mid_src)
            compile_mod(top_mod, top_src)
            _git(root, "add", base_rel)
            _git(root, "commit", "-qm", "drop base legal_model binding")

            # Direct-only incremental check misses the breakage in untouched Top!
            direct_selected = check_semantics_conformance.changed_modules(
                base_sha, root=root, include_reverse_deps=False
            )
            self.assertEqual(direct_selected, [base_mod])
            direct_only = self._run_audit(root, direct_selected)
            self.assertEqual(direct_only.returncode, 0, direct_only.stdout + direct_only.stderr)

            # Feed the ACTUAL changed_modules() output into auditSemantics to prove end-to-end detection!
            selected = check_semantics_conformance.changed_modules(
                base_sha, root=root, include_reverse_deps=True
            )
            self.assertEqual(selected, [base_mod, top_mod])
            with_reverse_dep = self._run_audit(root, selected)
            self.assertNotEqual(with_reverse_dep.returncode, 0)
            self.assertIn("TransitiveProbe.topJudgment: theorem statement has no bound legal model", with_reverse_dep.stdout)

    def test_collect_module_theorems_accepts_scoped_mutual_and_rejects_macro_and_rec_depth(self) -> None:
        subprocess.run(["lake", "build", "CnLawNormVerify.Inventory"], cwd=ROOT, check=True)
        env = os.environ.copy()
        lean_path = subprocess.check_output(
            ["lake", "env", sys.executable, "-c", "import os; print(os.environ.get('LEAN_PATH', ''))"],
            cwd=ROOT,
            text=True,
        ).strip()
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            env["LEAN_PATH"] = str(root) + os.pathsep + lean_path

            def compile_and_collect(mod: str, body: str) -> subprocess.CompletedProcess[str]:
                src = root / f"{mod}.lean"
                src.write_text(body, encoding="utf-8", newline="\n")
                subprocess.run(
                    ["lean", "--root=" + str(root), "-o", str(src.with_suffix(".olean")), str(src)],
                    cwd=ROOT,
                    env=env,
                    check=True,
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                )
                driver = (
                    f"import {mod}\n"
                    "import CnLawNormVerify.Inventory\n"
                    "open Lean Elab Command\n"
                    f'run_cmd CnLawAudit.collectModuleTheorems "{root.as_posix()}" #[`{mod}]\n'
                )
                return subprocess.run(
                    ["lean", "--stdin"],
                    cwd=ROOT,
                    env=env,
                    input=driver,
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                )

            ok_res = compile_and_collect(
                "ValidLayerProbe",
                "set_option pp.universes true in\ntheorem scoped_ok : True := True.intro\n"
                "mutual\n  theorem mutual_ok : True := True.intro\nend\n"
                "@[simp] theorem attr_ok : True := True.intro\n",
            )
            self.assertEqual(ok_res.returncode, 0, ok_res.stdout + ok_res.stderr)
            for name in ("scoped_ok", "mutual_ok", "attr_ok"):
                self.assertIn(f'"{name}"', ok_res.stdout)

            macro_res = compile_and_collect(
                "MacroBypassProbe",
                'macro "sneaky_thm" : command => `(theorem hidden_public : True := True.intro)\nsneaky_thm\n',
            )
            self.assertNotEqual(macro_res.returncode, 0)
            self.assertIn("Unsupported public theorem declaration", macro_res.stdout + macro_res.stderr)

            rec_res = compile_and_collect(
                "RecDepthProbe",
                "set_option maxRecDepth 4096\ntheorem rec_ok : True := True.intro\n",
            )
            self.assertNotEqual(rec_res.returncode, 0)
            self.assertIn("module-level set_option maxRecDepth is forbidden", rec_res.stdout + rec_res.stderr)

            # Public theorem named `_private.*` carrying sorryAx MUST fail closed (P0).
            private_name_sorry = compile_and_collect(
                "PrivateNameSorryProbe",
                "theorem _private.issue2034 : True := sorryAx True false\n"
                "theorem reviewerVisible : True := True.intro\n",
            )
            self.assertNotEqual(private_name_sorry.returncode, 0)
            self.assertIn("Disallowed axiom 'sorryAx'", private_name_sorry.stdout + private_name_sorry.stderr)

            # Clean public theorem named `_private.*` MUST appear in explicit public inventory.
            private_name_clean = compile_and_collect(
                "PrivateNameCleanProbe",
                "theorem _private.issue2034_clean : True := True.intro\n",
            )
            self.assertEqual(private_name_clean.returncode, 0, private_name_clean.stdout + private_name_clean.stderr)
            self.assertIn('"_private.issue2034_clean"', private_name_clean.stdout)

            # Genuine `private theorem` carrying sorryAx MUST also fail closed via Lean.collectAxioms.
            real_private_sorry = compile_and_collect(
                "RealPrivateSorryProbe",
                "private theorem hidden_sorry : True := sorryAx True false\n"
                "theorem visible_ok : True := True.intro\n",
            )
            self.assertNotEqual(real_private_sorry.returncode, 0)
            self.assertIn("Disallowed axiom 'sorryAx'", real_private_sorry.stdout + real_private_sorry.stderr)

            # `run_cmd`-generated range-less theorem carrying sorryAx MUST fail closed via Lean.collectAxioms.
            rangeless_sorry = compile_and_collect(
                "RangelessSorryProbe",
                "import Lean\n"
                "open Lean Elab Command in\n"
                "run_cmd liftTermElabM do\n"
                "  let decl := Declaration.thmDecl {\n"
                "    name := `rangeless_sneaky\n"
                "    levelParams := []\n"
                "    type := mkConst ``True\n"
                "    value := mkApp2 (mkConst ``sorryAx [Level.zero]) (mkConst ``True) (mkConst ``Bool.false)\n"
                "  }\n"
                "  addDecl decl\n"
                "theorem visible_ok : True := True.intro\n",
            )
            self.assertNotEqual(rangeless_sorry.returncode, 0)
            self.assertIn("Disallowed axiom 'sorryAx'", rangeless_sorry.stdout + rangeless_sorry.stderr)

            # Lean 4 `module` file: implicitly private `theorem x` is excluded from public inventory
            # (so `#print axioms` never fails on internal private names). A local `public section in`
            # exports its nested theorem, including a quoted keyword, but not the next one.
            module_vis_res = compile_and_collect(
                "ModuleVisibilityProbe",
                "module\n"
                "theorem x : True := .intro\n"
                "public theorem y : True := .intro\n"
                "public section\n"
                "theorem z : True := .intro\n"
                "private theorem w : True := .intro\n"
                "end\n"
                "public section in\n"
                "set_option pp.universes true in\n"
                "theorem «end» : True := .intro\n"
                "theorem hidden_after_in : True := .intro\n"
                "public theorem _private.issue2034_mod : True := .intro\n",
            )
            self.assertEqual(module_vis_res.returncode, 0, module_vis_res.stdout + module_vis_res.stderr)
            import json as _json
            mod_payload = _json.loads(module_vis_res.stdout)
            pub_names = sorted(item["name"] for item in mod_payload["theorems"])
            self.assertEqual(pub_names, ["_private.issue2034_mod", "end", "y", "z"])
            self.assertGreaterEqual(mod_payload["kernel_audited_theorem_constants"], 7)
            # Quoted source identifiers must parse and round-trip to the canonical inventory.
            commands = "".join(f"#print axioms {row['print_name']}\n" for row in mod_payload["theorems"])
            audit = subprocess.run(
                ["lean", "--stdin"], cwd=ROOT, env=env,
                input="import ModuleVisibilityProbe\n" + commands,
                capture_output=True, text=True, encoding="utf-8",
            )
            self.assertEqual(audit.returncode, 0, audit.stdout + audit.stderr)
            verify_coverage.verify_axiom_output_allowlist(audit.stdout, set(pub_names))

            # Implicitly private theorem in a `module` file carrying sorryAx MUST still fail closed!
            module_priv_sorry = compile_and_collect(
                "ModuleImplicitPrivateSorryProbe",
                "module\n"
                "theorem hidden_sorry : True := sorryAx True false\n"
                "public theorem y : True := .intro\n",
            )
            self.assertNotEqual(module_priv_sorry.returncode, 0)
            self.assertIn("Disallowed axiom 'sorryAx'", module_priv_sorry.stdout + module_priv_sorry.stderr)

    def test_three_layer_proof_only_top_and_renamed_base_caught_end_to_end(self) -> None:
        """Real Lean E2E regressions for P1-2 (proof-only Top) and P1-3 (renamed Base -> BaseV2)."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _git(root, "init", "-q")
            _git(root, "config", "user.email", "test@example.invalid")
            _git(root, "config", "user.name", "test")
            pkg = root / "CnLaw" / "Semantics" / "Shared"
            pkg.mkdir(parents=True)
            for entry in (ROOT / ".lake/build/lib/lean/CnLaw").iterdir():
                if entry.name != "Semantics":
                    (root / "CnLaw" / entry.name).symlink_to(entry, target_is_directory=entry.is_dir())
            (pkg / "ActionVocabulary.olean").symlink_to(
                ROOT / ".lake/build/lib/lean/CnLaw/Semantics/Shared/ActionVocabulary.olean"
            )

            base_mod = "CnLaw.Semantics.Shared.TransitiveBaseFixture"
            base_v2_mod = "CnLaw.Semantics.Shared.TransitiveBaseFixtureV2"
            mid_mod = "CnLaw.Semantics.Shared.TransitiveMidFixture"
            top_mod = "CnLaw.Semantics.Shared.TransitiveTopFixture"
            lean_path = subprocess.check_output(
                ["lake", "env", sys.executable, "-c", "import os; print(os.environ.get('LEAN_PATH', ''))"],
                cwd=ROOT,
                text=True,
            ).strip()

            def compile_mod(mod: str, body: str) -> str:
                rel = mod.replace(".", "/") + ".lean"
                src = root / rel
                src.write_text(body, encoding="utf-8", newline="\n")
                env = os.environ.copy()
                env["LEAN_PATH"] = str(root) + os.pathsep + lean_path
                subprocess.run(
                    ["lean", "--root=" + str(root), "-o", str(src.with_suffix(".olean")), str(src)],
                    cwd=ROOT,
                    env=env,
                    check=True,
                    capture_output=True,
                    text=True,
                    encoding="utf-8",
                )
                return rel

            base_before = """import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
open CnLaw
namespace TransitiveProbe
@[inline, legal_model] def baseRule : Nat := 1
@[legal_model] def baseBinding : LegalModel Nat :=
  ⟨{ source := ⟨⟨.pending "fixture" "Fixture only", "2025-01-01", (.ordinary 1), "1"⟩, "第一条 基准规则"⟩
     methods := [.literal]
     conclusion := "基准规则结论"
     scopeNote := "对照范围" }, baseRule⟩
end TransitiveProbe
"""
            mid_before = f"import {base_mod}\n"
            # Proof-only Top: NO architecture tags at all, only a theorem depending on baseRule.
            top_proof_only = f"""import {mid_mod}
namespace TransitiveProbe
theorem topJudgment : baseRule = 1 := rfl
end TransitiveProbe
"""
            base_rel = compile_mod(base_mod, base_before)
            mid_rel = compile_mod(mid_mod, mid_before)
            top_rel = compile_mod(top_mod, top_proof_only)
            _git(root, "add", base_rel, mid_rel, top_rel)
            _git(root, "commit", "-qm", "baseline proof-only three-layer")
            base_sha = _git(root, "rev-parse", "HEAD").strip()

            baseline = self._run_audit(root, [base_mod, top_mod])
            self.assertEqual(baseline.returncode, 0, baseline.stdout + baseline.stderr)

            # Case 1 (P1-2): Reclassify Base in place; proof-only Top MUST be selected and fail auditSemantics.
            base_after = """import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Semantics.Shared.ActionVocabulary
open CnLaw
namespace TransitiveProbe
@[legal_auxiliary "refactored pure helper"] def baseRule : Nat := 1
end TransitiveProbe
"""
            compile_mod(base_mod, base_after)
            compile_mod(mid_mod, mid_before)
            compile_mod(top_mod, top_proof_only)
            _git(root, "add", base_rel)
            _git(root, "commit", "-qm", "reclassify base with proof-only top")
            sel_proof = check_semantics_conformance.changed_modules(base_sha, root=root, include_reverse_deps=True)
            self.assertEqual(sel_proof, [base_mod, top_mod])
            audit_proof = self._run_audit(root, sel_proof)
            self.assertNotEqual(audit_proof.returncode, 0)
            self.assertIn("TransitiveProbe.topJudgment: theorem statement has no bound legal model", audit_proof.stdout)

            # Case 2 (P1-3): Rename Base -> BaseV2 while reclassifying and updating Mid's import.
            (root / base_rel).unlink()
            (root / base_rel).with_suffix(".olean").unlink(missing_ok=True)
            base_v2_rel = compile_mod(base_v2_mod, base_after)
            compile_mod(mid_mod, f"import {base_v2_mod}\n")
            compile_mod(top_mod, top_proof_only)
            _git(root, "add", "-u", base_rel)
            _git(root, "add", base_v2_rel, mid_rel)
            _git(root, "commit", "-qm", "rename base to BaseV2 and rewire mid")
            sel_rename = check_semantics_conformance.changed_modules(base_sha, root=root, include_reverse_deps=True)
            self.assertEqual(sel_rename, [base_v2_mod, mid_mod, top_mod])
            audit_rename = self._run_audit(root, sel_rename)
            self.assertNotEqual(audit_rename.returncode, 0)
            self.assertIn("TransitiveProbe.topJudgment: theorem statement has no bound legal model", audit_rename.stdout)

    def test_copy_local_lean_import_closure_handles_transitive_local_imports(self) -> None:
        """Fixture helper must copy transitive local imports (e.g. CnLaw.Syntax.*) and ignore comments/Lean."""
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            src = tmp_path / "src"
            dst = tmp_path / "dst"
            (src / "CnLawNormVerify").mkdir(parents=True)
            (src / "CnLaw" / "Syntax").mkdir(parents=True)
            (src / "CnLawNormVerify" / "Inventory.lean").write_text(
                "import Lean\n"
                "-- import CnLaw.Syntax.CommentedOut\n"
                "import CnLaw.Syntax.Article\n"
                'def note := "import CnLaw.Syntax.InString"\n',
                encoding="utf-8",
                newline="\n",
            )
            (src / "CnLaw" / "Syntax" / "Article.lean").write_text(
                "import CnLaw.Syntax.EditionRegistry\n"
                "def articleTag : Nat := 1\n",
                encoding="utf-8",
                newline="\n",
            )
            (src / "CnLaw" / "Syntax" / "EditionRegistry.lean").write_text(
                "def editionTag : Nat := 1\n",
                encoding="utf-8",
                newline="\n",
            )
            (src / "CnLaw" / "Syntax" / "CommentedOut.lean").write_text(
                "def ignored : Nat := 0\n",
                encoding="utf-8",
                newline="\n",
            )
            (src / "CnLaw" / "Syntax" / "InString.lean").write_text(
                "def ignored2 : Nat := 0\n",
                encoding="utf-8",
                newline="\n",
            )
            copied = _copy_local_lean_import_closure(src, dst, "CnLawNormVerify/Inventory.lean")
            self.assertEqual(
                copied,
                [
                    "CnLaw/Syntax/Article.lean",
                    "CnLaw/Syntax/EditionRegistry.lean",
                    "CnLawNormVerify/Inventory.lean",
                ],
            )
            for rel in copied:
                self.assertTrue((dst / rel).is_file())
            self.assertFalse((dst / "CnLaw/Syntax/CommentedOut.lean").exists())
            self.assertFalse((dst / "CnLaw/Syntax/InString.lean").exists())

    def test_fixed_tree_lean_dependency_isolation_blocks_cross_commit_and_dirty_dep(self) -> None:
        """Real Lean E2E regression for P1-1: cross-commit A/B and uncommitted dependency edits."""
        from unittest.mock import patch

        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            repo = tmp_path / "repo"
            repo.mkdir()
            _init_mini_repo(repo)
            # Populate minimal real Lake project including real CnLawNormVerify/Inventory.lean
            # and its full transitive local import closure so future Inventory imports stay self-contained.
            shutil.copy(ROOT / "lean-toolchain", repo / "lean-toolchain")
            inventory_closure = _copy_local_lean_import_closure(
                ROOT, repo, "CnLawNormVerify/Inventory.lean"
            )
            lib_roots = sorted(
                {"CnLaw", "CnLawNormVerify"}
                | {
                    Path(rel).parts[0] if len(Path(rel).parts) > 1 else Path(rel).stem
                    for rel in inventory_closure
                }
            )
            lakefile_lines = ['name = "CnLaw"']
            for lib in lib_roots:
                lakefile_lines.append(f'[[lean_lib]]\nname = "{lib}"')
            (repo / "lakefile.toml").write_text(
                "\n".join(lakefile_lines) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            (repo / "CnLaw/Support.lean").write_text(
                "def support : Bool := false\n",
                encoding="utf-8",
                newline="\n",
            )
            (repo / "CnLawNormVerify/Pairing.lean").write_text(
                "import CnLaw.Support\n"
                "theorem sample : support = true := rfl\n",
                encoding="utf-8",
                newline="\n",
            )
            # Both real CLI tools export a root-level main. Each fixture also
            # contributes a theorem so the inventory and #print must cover both.
            cli_proofs = {"ReviewDeclarations": "decl_ok", "ReviewProofOrigins": "origins_ok"}
            for module, proof in cli_proofs.items():
                rel = f"CnLawNormVerify/{module}.lean"
                (repo / rel).write_text(
                    f"def main : IO Unit := pure ()\ntheorem {proof} : True := True.intro\n",
                    encoding="utf-8",
                )
                _git(repo, "add", rel)
            _git(
                repo,
                "add",
                "lean-toolchain",
                "lakefile.toml",
                *inventory_closure,
                "CnLaw/Support.lean",
                "CnLawNormVerify/Pairing.lean",
            )
            _git(repo, "commit", "-qm", "commit A: broken support dep")
            commit_a = _git(repo, "rev-parse", "HEAD").strip()

            # Commit B fixes ONLY CnLaw/Support.lean (Pairing.lean itself is unchanged!).
            (repo / "CnLaw/Support.lean").write_text(
                "def support : Bool := true\n",
                encoding="utf-8",
                newline="\n",
            )
            _git(repo, "add", "CnLaw/Support.lean")
            _git(repo, "commit", "-qm", "commit B: fixed support dep")
            commit_b = _git(repo, "rev-parse", "HEAD").strip()

            ev_b = tmp_path / "ev_b.json"
            ev_a = tmp_path / "ev_a.json"
            ev_dirty = tmp_path / "ev_dirty.json"

            with patch.object(verify_coverage, "ROOT", repo):
                # 1) Clean commit B passes and writes/verifies valid evidence.
                rc_b = verify_coverage.main([
                    "--ref", "HEAD", "--layer", "core", "--audit-independent", "--write-evidence", str(ev_b),
                ])
                self.assertEqual(rc_b, 0)
                self.assertTrue(ev_b.is_file())
                audited = json.loads(ev_b.read_text(encoding="utf-8"))["audited_theorems"]
                for module, proof in cli_proofs.items():
                    self.assertEqual(audited[proof]["module"], f"CnLawNormVerify.{module}")
                    self.assertEqual(audited[proof]["status"], "passed")
                rc_b_verify = verify_coverage.main([
                    "--ref", "HEAD", "--layer", "core", "--verify-evidence", str(ev_b),
                ])
                self.assertEqual(rc_b_verify, 0)

                # 2) On clean commit B, auditing `--ref HEAD^` (commit A) MUST build A in isolation and FAIL.
                with self.assertRaisesRegex(RuntimeError, r"Command failed"):
                    verify_coverage.main([
                        "--ref", "HEAD^", "--layer", "core", "--audit-independent", "--write-evidence", str(ev_a),
                    ])
                self.assertFalse(ev_a.exists())

                # 3) On broken commit A with dirty working-tree fix in CnLaw/Support.lean, auditing HEAD MUST FAIL.
                _git(repo, "checkout", "-q", commit_a)
                (repo / "CnLaw/Support.lean").write_text(
                    "def support : Bool := true\n",
                    encoding="utf-8",
                    newline="\n",
                )
                with self.assertRaisesRegex(RuntimeError, r"Command failed"):
                    verify_coverage.main([
                        "--ref", "HEAD", "--layer", "core", "--audit-independent", "--write-evidence", str(ev_dirty),
                    ])
                self.assertFalse(ev_dirty.exists())

                # 4) Commit C changes ONLY CnLaw/Support.lean (valid, Pairing.lean blob & theorems unchanged):
                # replaying commit B's valid evidence against commit C MUST fail as stale.
                _git(repo, "checkout", "-q", "-f", commit_b)
                (repo / "CnLaw/Support.lean").write_text(
                    "def support : Bool := true\n-- comment-only dep change in commit C\n",
                    encoding="utf-8",
                    newline="\n",
                )
                _git(repo, "add", "CnLaw/Support.lean")
                _git(repo, "commit", "-qm", "commit C: valid dep-only change")
                with self.assertRaisesRegex(
                    RuntimeError, r"Stale evidence commit_sha[\s\S]*Stale evidence tree_oid"
                ):
                    verify_coverage.main([
                        "--ref", "HEAD", "--layer", "core", "--verify-evidence", str(ev_b),
                    ])


if __name__ == "__main__":
    unittest.main()
