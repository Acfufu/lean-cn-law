#!/usr/bin/env python3
"""Unit tests for repository layout fitness checks and monotonic debt ratchet."""

from __future__ import annotations

import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

from verification import repo_layout as rl  # noqa: E402


def _empty_ratchet(**overrides: list[str]) -> dict[str, list[str]]:
    base = {key: [] for key in rl.RATCHET_KEYS}
    base.update(overrides)
    return base


def _minimal_arch_text() -> str:
    return "\n".join(f"- `{d}/`" for d in sorted(rl.CANONICAL_TOP_LEVEL_DIRS)) + "\n"


def _minimal_paths() -> list[str]:
    return [
        ".agents/skills/README.md",
        ".github/CODEOWNERS",
        ".github/PULL_REQUEST_TEMPLATE.md",
        ".github/workflows/ci.yml",
        "ARCHITECTURE.md",
        "CnLaw/Kernel/Basic.lean",
        "CnLawNational/S/Index.lean",
        "CnLawNormVerify/Inventory.lean",
        "corpus/manifest.json",
        "data/semantic_coverage/sample.json",
        "docs/README.md",
        "docs/en/README.md",
        "docs/reports/audit.md",
        "docs/runbooks/national-z3-replay.md",
        "docs/tooling/model-boundaries.md",
        "results/SCHEMA.md",
        "results/summary.json",
        "scripts/README.md",
        "scripts/tool.py",
        "scripts/tests/test_tool.py",
        "site/index.html",
        "tests/semantics/Example.lean",
    ]


class RepoLayoutLiveTests(unittest.TestCase):
    def test_live_repository_satisfies_layout_contract_and_ratchet(self) -> None:
        arch_path = ROOT / "ARCHITECTURE.md"
        self.assertTrue(arch_path.is_file(), "Missing root ARCHITECTURE.md")
        raw = arch_path.read_bytes()
        self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), "Unexpected BOM in ARCHITECTURE.md")
        self.assertNotIn(b"\r\n", raw, "Unexpected CRLF in ARCHITECTURE.md")
        arch_text = raw.decode("utf-8")
        self.assertLessEqual(
            len(arch_text.splitlines()),
            180,
            "ARCHITECTURE.md must stay a concise bird's-eye contract (<= 180 lines).",
        )

        ratchet_raw = rl.RATCHET_PATH.read_bytes()
        self.assertFalse(ratchet_raw.startswith(b"\xef\xbb\xbf"))
        self.assertNotIn(b"\r\n", ratchet_raw)
        ratchet = rl.load_ratchet(rl.RATCHET_PATH)
        base_ratchet = rl.load_base_ratchet(root=ROOT)

        paths = rl.tracked_paths(ROOT)
        violations = rl.check_layout(paths, arch_text, ratchet, base_ratchet=base_ratchet, root=ROOT)
        self.assertEqual(
            [v.format() for v in violations],
            [],
            "Repository layout violations detected:\n" + "\n".join(v.format() for v in violations),
        )

    def test_relocated_runbook_and_tooling_docs_exist_and_workflow_links_runbook(self) -> None:
        self.assertFalse((ROOT / ".github/national-z3-replay.md").exists())
        for rel in (
            "docs/runbooks/national-z3-replay.md",
            "docs/review/cross-review.md",
            "docs/tooling/model-boundaries.md",
            "docs/tooling/norm-annotation-agreement.md",
            "docs/tooling/norm-blind-sample.md",
        ):
            p = ROOT / rel
            self.assertTrue(p.is_file(), f"Missing relocated doc: {rel}")
            raw = p.read_bytes()
            self.assertFalse(raw.startswith(b"\xef\xbb\xbf"), f"Unexpected BOM in {rel}")
            self.assertNotIn(b"\r\n", raw, f"Unexpected CRLF in {rel}")

        wf = (ROOT / ".github/workflows/national-z3-replay.yml").read_text(encoding="utf-8")
        self.assertIn("docs/runbooks/national-z3-replay.md", wf)


class RepoLayoutSyntheticRuleTests(unittest.TestCase):
    def _rules(self, paths, *, arch=None, ratchet=None, base_ratchet=None, sources=None) -> list[str]:
        violations = rl.check_layout(
            paths,
            _minimal_arch_text() if arch is None else arch,
            _empty_ratchet() if ratchet is None else ratchet,
            base_ratchet=base_ratchet,
            source_reader={} if sources is None else sources,
        )
        return [v.rule for v in violations]

    def test_clean_synthetic_tree_passes(self) -> None:
        self.assertEqual(self._rules(_minimal_paths()), [])

    def test_l1_blocks_case_collisions_and_flags_stale_pending(self) -> None:
        paths = _minimal_paths() + ["Docs/extra.md"]
        rules = self._rules(paths)
        self.assertIn("L1-case-collision", rules)

        nested = _minimal_paths() + ["results/Summary.json"]
        self.assertIn("L1-case-collision", self._rules(nested))

        # Stale pending entry fails once collision is resolved.
        stale_rules = self._rules(_minimal_paths(), ratchet=_empty_ratchet(pending_case_collisions=["Tests"]))
        self.assertEqual(stale_rules, ["L1-case-collision"])

    def test_l2_blocks_undeclared_root_entries_wrong_casing_and_arch_drift(self) -> None:
        self.assertIn("L2-top-level-dir", self._rules(_minimal_paths() + ["scratch/a.txt"]))
        self.assertIn("L2-top-level-file", self._rules(_minimal_paths() + ["RANDOM.md"]))
        broken_arch = _minimal_arch_text().replace("`docs/`", "")
        self.assertIn("L2-architecture-drift", self._rules(_minimal_paths(), arch=broken_arch))
        for d in rl.CANONICAL_TOP_LEVEL_DIRS - rl.LAKE_LIB_DIRS:
            self.assertEqual(d, d.lower(), f"Non-Lake canonical directory must be lowercase: {d}")

    def test_l3_blocks_non_platform_files_under_github(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + [".github/national-z3-replay.md"]),
            ["L3-github-namespace"],
        )

    def test_l4_blocks_stray_markdown_under_scripts(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + ["scripts/notes.md"]),
            ["L4-scripts-markdown"],
        )

    def test_l5_freezes_reports_and_enforces_monotonic_shrinking(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + ["reports/new_audit.md"]),
            ["L5-reports-frozen"],
        )
        ratchet = _empty_ratchet(frozen_reports_files=["reports/old.md"])
        self.assertEqual(self._rules(_minimal_paths() + ["reports/old.md"], ratchet=ratchet), [])
        # Removing reports/old.md without shrinking the ratchet must fail.
        self.assertEqual(self._rules(_minimal_paths(), ratchet=ratchet), ["L5-reports-frozen"])

    def test_l6_restricts_results_file_extensions(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + ["results/report.md", "results/Replay.lean"]),
            ["L6-results-extension", "L6-results-extension"],
        )
        self.assertEqual(
            self._rules(_minimal_paths() + ["results/new.jsonl", "results/new.csv"]),
            [],
        )

    def test_l7_restricts_data_filetypes_and_generated_snapshots(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + ["data/notes.md"]),
            ["L7-data-filetype"],
        )
        self.assertEqual(
            self._rules(_minimal_paths() + ["data/theorem_map_extra.json"]),
            ["L7-data-generated-snapshot"],
        )

    def test_l8_and_l9_guard_docs_lean_subdirs_and_root_flat_files(self) -> None:
        self.assertEqual(
            self._rules(_minimal_paths() + ["docs/research/New.lean"]),
            ["L8-docs-lean"],
        )
        self.assertEqual(
            self._rules(_minimal_paths() + ["docs/misc/note.md"]),
            ["L9-docs-subdir"],
        )
        self.assertEqual(
            self._rules(_minimal_paths() + ["docs/en/misc/note.md"]),
            ["L9-docs-en-subdir"],
        )
        self.assertEqual(
            # docs/ side stays blocked; docs/en/ mirror is allowed because docs/new-flat.md is tracked.
            self._rules(_minimal_paths() + ["docs/new-flat.md", "docs/en/new-flat.md"]),
            ["L9-docs-root-flat"],
        )
        self.assertEqual(
            # Orphan English root file without a tracked docs/<name> counterpart is rejected.
            self._rules(_minimal_paths() + ["docs/en/orphan.md"]),
            ["L9-docs-root-flat"],
        )
        self.assertEqual(
            self._rules(_minimal_paths() + ["docs/en/runbooks/replay.md", "docs/en/reports/audit.md"]),
            [],
        )

    def test_l9_docs_en_pairing_allowance_keeps_grandfathered_mirrors_ratcheted(self) -> None:
        ratchet = _empty_ratchet(legacy_docs_root_files=["docs/norm-verify-pilot.md"])
        paired = _minimal_paths() + ["docs/norm-verify-pilot.md", "docs/en/norm-verify-pilot.md"]
        # zh side is whitelisted by the ratchet; en mirror is allowed via pairing.
        self.assertEqual(self._rules(paired, ratchet=ratchet), [])

        # Grandfathered mirrors already in the ratchet must still be tracked so stale entries fail.
        grandfathered = _empty_ratchet(
            legacy_docs_root_files=["docs/norm-verify-pilot.md", "docs/en/norm-verify-pilot.md"]
        )
        self.assertEqual(self._rules(paired, ratchet=grandfathered), [])
        self.assertEqual(
            self._rules(_minimal_paths() + ["docs/norm-verify-pilot.md"], ratchet=grandfathered),
            ["L9-docs-root-flat"],
        )

    def test_l10_blocks_production_scripts_reading_test_fixtures_but_ignores_docstrings(self) -> None:
        bad_src = 'PATH = "scripts/tests/fixtures/secret.json"\n'
        bad_rel_src = 'PATH = "tests/fixtures/secret.json"\n'
        doc_only_src = '"""See scripts/tests/test_tool.py for sample usage."""\nX = 1\n'
        paths = _minimal_paths() + ["scripts/producer.py", "scripts/producer_rel.py", "scripts/doc_only.py"]
        sources = {
            "scripts/tool.py": "X = 1\n",
            "scripts/producer.py": bad_src,
            "scripts/producer_rel.py": bad_rel_src,
            "scripts/doc_only.py": doc_only_src,
        }
        self.assertEqual(self._rules(paths, sources=sources), ["L10-prod-reads-tests", "L10-prod-reads-tests"])

        # Ratcheting allows existing coupling until migrated; fixing it makes ratchet stale.
        ratchet = _empty_ratchet(production_test_fixture_refs=["scripts/producer.py", "scripts/producer_rel.py"])
        self.assertEqual(self._rules(paths, ratchet=ratchet, sources=sources), [])
        fixed_sources = dict(sources, **{"scripts/producer.py": 'PATH = "data/formal.json"\n'})
        self.assertEqual(
            self._rules(paths, ratchet=ratchet, sources=fixed_sources),
            ["L10-prod-reads-tests"],
        )

    def test_l11_ratchet_may_only_shrink_relative_to_base(self) -> None:
        base = _empty_ratchet(frozen_reports_files=["reports/old.md"])
        kept = _minimal_paths() + ["reports/old.md"]
        self.assertEqual(self._rules(kept, ratchet=base, base_ratchet=base), [])
        # Migrating the file and shrinking the whitelist together passes.
        self.assertEqual(
            self._rules(_minimal_paths(), ratchet=_empty_ratchet(), base_ratchet=base),
            [],
        )
        # Any entry added relative to the base branch fails.
        expanded = _empty_ratchet(frozen_reports_files=["reports/old.md", "reports/new.md"])
        self.assertEqual(
            self._rules(kept + ["reports/new.md"], ratchet=expanded, base_ratchet=base),
            ["L11-ratchet-expansion"],
        )
        collision = _empty_ratchet(pending_case_collisions=["Tests"])
        self.assertEqual(
            self._rules(
                _minimal_paths() + ["Tests/Example.lean"],
                ratchet=collision,
                base_ratchet=_empty_ratchet(),
            ),
            ["L11-ratchet-expansion"],
        )
        # Without a base ratchet (bootstrap commit) only the absolute bucket checks apply.
        self.assertEqual(
            self._rules(
                _minimal_paths() + ["reports/new_audit.md"],
                ratchet=_empty_ratchet(frozen_reports_files=["reports/new_audit.md"]),
            ),
            [],
        )

    def test_counterexamples_new_violation_with_whitelist_entry_and_stale_entry_both_fail(self) -> None:
        # Counterexample 1: a PR adds a new violating file AND adds the whitelist entry in the same change.
        self.assertEqual(
            self._rules(
                _minimal_paths() + ["reports/new_audit.md"],
                ratchet=_empty_ratchet(frozen_reports_files=["reports/new_audit.md"]),
                base_ratchet=_empty_ratchet(),
            ),
            ["L11-ratchet-expansion"],
        )
        # Counterexample 2: a PR migrates a file away but keeps its stale whitelist entry.
        legacy = _empty_ratchet(frozen_reports_files=["reports/old.md"])
        self.assertEqual(
            self._rules(_minimal_paths(), ratchet=legacy, base_ratchet=legacy),
            ["L5-reports-frozen"],
        )

    def test_load_base_ratchet_returns_none_when_rev_or_file_missing(self) -> None:
        self.assertIsNone(rl.load_base_ratchet("ref-that-does-not-exist", root=ROOT))


if __name__ == "__main__":
    unittest.main()
