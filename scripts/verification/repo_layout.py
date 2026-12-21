#!/usr/bin/env python3
"""Repository layout fitness check and monotonic debt ratchet.

Enforces the directory contract and architectural invariants documented in
``ARCHITECTURE.md`` against Git-tracked paths (``git ls-files``), working
identically across case-sensitive (Linux) and case-insensitive (macOS/Windows)
filesystems.
"""

from __future__ import annotations

import argparse
import ast
import dataclasses
import json
import pathlib
import subprocess
import sys
from typing import Mapping, Sequence

ROOT = pathlib.Path(__file__).resolve().parents[2]
RATCHET_PATH = pathlib.Path(__file__).resolve().with_name("repo_layout_ratchet.json")
RATCHET_REL = RATCHET_PATH.relative_to(ROOT).as_posix()

# Lake Lean 4 libraries declared in lakefile.toml — the ONLY top-level
# directories permitted to use PascalCase.
LAKE_LIB_DIRS: frozenset[str] = frozenset({
    "CnLaw",
    "CnLawNational",
    "CnLawNormVerify",
})

# Canonical top-level directories (all non-Lake directories must be lowercase).
CANONICAL_TOP_LEVEL_DIRS: frozenset[str] = LAKE_LIB_DIRS | frozenset({
    ".agents",
    ".github",
    "corpus",
    "data",
    "docs",
    "reports",  # Frozen transitional bucket; retired after Phase 4 burn-down.
    "results",
    "scripts",
    "site",
    "tests",
})

CANONICAL_TOP_LEVEL_FILES: frozenset[str] = frozenset({
    ".gitattributes",
    ".gitignore",
    "AGENTS.md",
    "ARCHITECTURE.md",
    "CITATION.cff",
    "CLAUDE.md",
    "CONTRIBUTING.md",
    "CONTRIBUTING_EN.md",
    "CnLaw.lean",
    "CnLawNational.lean",
    "CnLawNormVerify.lean",
    "GOVERNANCE.md",
    "LICENSE",
    "Main.lean",
    "NOTICE",
    "README.md",
    "README_EN.md",
    "lake-manifest.json",
    "lakefile.toml",
    "lean-toolchain",
})

ALLOWED_GITHUB_TOP_ENTRIES: frozenset[str] = frozenset({
    ".github/CODEOWNERS",
    ".github/ISSUE_TEMPLATE",
    ".github/PULL_REQUEST_TEMPLATE.md",
    ".github/actions",
    ".github/workflows",
})

ALLOWED_DOCS_SUBDIRS: frozenset[str] = frozenset({
    "en",
    "mapping",
    "reports",
    "research",
    "review",
    "runbooks",
    "tooling",
    "topics",
})

ALLOWED_DOCS_EN_SUBDIRS: frozenset[str] = ALLOWED_DOCS_SUBDIRS - {"en"}

# Core repository-level manuals/indexes permanently allowed at docs/ & docs/en/ root.
CANONICAL_DOCS_ROOT_FILES: frozenset[str] = frozenset({
    "README.md",
    "ROADMAP.md",
    "STATUS.md",
    "amendment-proposals.md",
    "architecture.md",
    "audit-log.md",
    "corpus-and-kernel-internals.md",
    "decisions.md",
    "developer-guide.md",
    "external-identifiers.md",
    "findings-for-public.md",
    "legal-mapping.md",
    "maintainer-playbook.md",
    "public-report-phase-2.md",
})

ALLOWED_RESULTS_EXTENSIONS: frozenset[str] = frozenset({".json", ".jsonl", ".csv"})
ALLOWED_RESULTS_SPECIAL: frozenset[str] = frozenset({"results/SCHEMA.md"})

# Substrings in production script AST string literals that indicate coupling to
# test-only fixture trees (which release/sync workflows deliberately ignore).
FORBIDDEN_TEST_PATH_TOKENS: tuple[str, ...] = (
    "scripts/tests/",
    "tests/fixtures/",
    "tests/semantics/",
    "tests/judgments/",
    "Tests/Fixtures/",
    "Tests/",
)

RATCHET_KEYS: tuple[str, ...] = (
    "pending_case_collisions",
    "frozen_reports_files",
    "results_non_data_files",
    "data_generated_snapshots",
    "docs_lean_files",
    "legacy_docs_root_files",
    "production_test_fixture_refs",
)


@dataclasses.dataclass(frozen=True)
class Violation:
    rule: str
    path: str
    message: str

    def format(self) -> str:
        return f"[{self.rule}] {self.path}: {self.message}"


def tracked_paths(root: pathlib.Path = ROOT) -> list[str]:
    """Return sorted Git-tracked paths (index + HEAD) using NUL-delimited output."""
    raw = subprocess.check_output(["git", "ls-files", "-z"], cwd=root)
    return sorted(p for p in raw.decode("utf-8", "surrogateescape").split("\0") if p)


def _parse_ratchet(data: object, source: str) -> dict[str, tuple[str, ...]]:
    if not isinstance(data, dict):
        raise ValueError(f"Ratchet file {source} must be a JSON object.")
    out: dict[str, tuple[str, ...]] = {}
    for key in RATCHET_KEYS:
        raw_list = data.get(key)
        if not isinstance(raw_list, list) or not all(isinstance(item, str) for item in raw_list):
            raise ValueError(f"Ratchet key {key!r} must be a list of strings.")
        if len(raw_list) != len(set(raw_list)):
            raise ValueError(f"Ratchet key {key!r} contains duplicate entries.")
        if raw_list != sorted(raw_list):
            raise ValueError(f"Ratchet key {key!r} must stay sorted alphabetically.")
        out[key] = tuple(raw_list)
    unknown = sorted(set(data) - set(RATCHET_KEYS) - {"_comment"})
    if unknown:
        raise ValueError(f"Unknown keys in ratchet file {source}: {unknown}")
    return out


def load_ratchet(path: pathlib.Path = RATCHET_PATH) -> dict[str, tuple[str, ...]]:
    return _parse_ratchet(json.loads(path.read_text(encoding="utf-8")), str(path))


def load_base_ratchet(rev: str = "HEAD^1", *, root: pathlib.Path = ROOT) -> dict[str, tuple[str, ...]] | None:
    """Load the ratchet at the base revision; None when the rev or file is absent (bootstrap)."""
    proc = subprocess.run(
        ["git", "show", f"{rev}:{RATCHET_REL}"],
        cwd=root,
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        return None
    return _parse_ratchet(json.loads(proc.stdout), f"{rev}:{RATCHET_REL}")


def _is_production_script(rel: str) -> bool:
    """Return True for non-test, non-verification Python scripts under scripts/."""
    if not rel.startswith("scripts/") or not rel.endswith(".py"):
        return False
    if rel.startswith(("scripts/tests/", "scripts/verification/")):
        return False
    parts = pathlib.PurePosixPath(rel).parts
    if len(parts) == 2 and parts[1].startswith("test_"):
        return False
    return True


def _docstring_node_ids(tree: ast.AST) -> set[int]:
    ids: set[int] = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.body and isinstance(node.body[0], ast.Expr):
                val = node.body[0].value
                if isinstance(val, ast.Constant) and isinstance(val.value, str):
                    ids.add(id(val))
    return ids


def find_production_test_fixture_refs(
    paths: Sequence[str],
    source_reader: Mapping[str, str] | None = None,
    root: pathlib.Path = ROOT,
) -> list[str]:
    """Return sorted production scripts whose non-docstring string literals reference test paths."""
    offenders: list[str] = []
    for rel in sorted(paths):
        if not _is_production_script(rel):
            continue
        if source_reader is not None:
            if rel not in source_reader:
                continue
            source = source_reader[rel]
        else:
            full = root / rel
            if not full.is_file():
                continue
            source = full.read_text(encoding="utf-8")
        try:
            tree = ast.parse(source, filename=rel)
        except SyntaxError:
            continue
        doc_ids = _docstring_node_ids(tree)
        matched = False
        for node in ast.walk(tree):
            if isinstance(node, ast.Constant) and isinstance(node.value, str):
                if id(node) in doc_ids:
                    continue
                if any(token in node.value for token in FORBIDDEN_TEST_PATH_TOKENS):
                    matched = True
                    break
        if matched:
            offenders.append(rel)
    return offenders


def _check_ratchet_bucket(
    rule: str,
    actual: set[str],
    allowed: set[str],
    new_msg: str,
    stale_msg: str,
) -> list[Violation]:
    violations: list[Violation] = []
    for rel in sorted(actual - allowed):
        violations.append(Violation(rule, rel, new_msg))
    for rel in sorted(allowed - actual):
        violations.append(Violation(rule, rel, stale_msg))
    return violations


def check_layout(
    paths: Sequence[str],
    architecture_text: str,
    ratchet: Mapping[str, Sequence[str]],
    *,
    base_ratchet: Mapping[str, Sequence[str]] | None = None,
    source_reader: Mapping[str, str] | None = None,
    root: pathlib.Path = ROOT,
) -> list[Violation]:
    """Validate all L1-L11 layout invariants and monotonic ratchet buckets."""
    violations: list[Violation] = []
    pending_case = set(ratchet["pending_case_collisions"])
    tracked = set(paths)

    # L1: Zero case-folding collisions across all tracked paths & directory prefixes.
    seen_prefixes: dict[str, set[str]] = {}
    for rel in paths:
        parts = rel.split("/")
        for end in range(1, len(parts) + 1):
            prefix = "/".join(parts[:end])
            seen_prefixes.setdefault(prefix.casefold(), set()).add(prefix)

    colliding_extra: set[str] = set()
    for variants in seen_prefixes.values():
        if len(variants) <= 1:
            continue
        ordered = sorted(variants)
        # Treat canonical lowercase spelling (if present) as primary; non-canonical
        # variants are checked against pending_case_collisions.
        canonical = next((v for v in ordered if v == v.lower()), ordered[0])
        for other in ordered:
            if other != canonical:
                colliding_extra.add(other)
    violations.extend(
        _check_ratchet_bucket(
            "L1-case-collision",
            colliding_extra,
            pending_case,
            "Path collides in case-insensitive filesystems (macOS/Windows); unify casing.",
            "Stale entry in pending_case_collisions — collision is resolved; remove from ratchet.",
        )
    )

    # L2: Top-level directory & file allowlist, casing rule, and ARCHITECTURE.md sync.
    top_dirs = {p.split("/", 1)[0] for p in paths if "/" in p}
    top_files = {p for p in paths if "/" not in p}
    allowed_top_dirs = CANONICAL_TOP_LEVEL_DIRS | pending_case

    for d in sorted(top_dirs):
        if d not in allowed_top_dirs:
            violations.append(
                Violation(
                    "L2-top-level-dir",
                    d,
                    "Undeclared top-level directory; place under an existing canonical directory or update ARCHITECTURE.md + repo_layout.py.",
                )
            )
        elif d not in LAKE_LIB_DIRS and d not in pending_case and d != d.lower():
            violations.append(
                Violation(
                    "L2-top-level-casing",
                    d,
                    "Only Lake libraries in lakefile.toml may use PascalCase; top-level directories must be lowercase.",
                )
            )

    for f in sorted(top_files - CANONICAL_TOP_LEVEL_FILES):
        violations.append(
            Violation(
                "L2-top-level-file",
                f,
                "Undeclared root file; move into docs/ or scripts/ or declare it in ARCHITECTURE.md + repo_layout.py.",
            )
        )

    for d in sorted(CANONICAL_TOP_LEVEL_DIRS):
        if f"`{d}/`" not in architecture_text:
            violations.append(
                Violation(
                    "L2-architecture-drift",
                    "ARCHITECTURE.md",
                    f"Missing documentation for canonical top-level directory `{d}/`.",
                )
            )

    # L3: .github/ platform namespace allowlist.
    github_entries = {"/".join(p.split("/")[:2]) for p in paths if p.startswith(".github/")}
    for entry in sorted(github_entries - ALLOWED_GITHUB_TOP_ENTRIES):
        violations.append(
            Violation(
                "L3-github-namespace",
                entry,
                "Non-platform file under .github/; move operational runbooks to docs/runbooks/.",
            )
        )

    # L4: scripts/ no stray markdown beyond scripts/README.md.
    for rel in sorted(paths):
        if rel.startswith("scripts/") and rel.endswith(".md") and rel != "scripts/README.md":
            violations.append(
                Violation(
                    "L4-scripts-markdown",
                    rel,
                    "Stray Markdown inside scripts/; move tooling specs to docs/tooling/ or runbooks to docs/runbooks/.",
                )
            )

    # L5: reports/ frozen transitional directory (no new files; stale ratchet entries fail).
    reports_files = {p for p in paths if p.startswith("reports/")}
    violations.extend(
        _check_ratchet_bucket(
            "L5-reports-frozen",
            reports_files,
            set(ratchet["frozen_reports_files"]),
            "Top-level reports/ is frozen; place new audit Markdown under docs/reports/ and machine JSON/CSV under results/.",
            "Stale entry in frozen_reports_files — file was migrated/removed; delete from ratchet to lock in cleanup.",
        )
    )

    # L6: results/ restricted to JSON/JSONL/CSV + SCHEMA.md.
    results_non_data = {
        p
        for p in paths
        if p.startswith("results/")
        and p not in ALLOWED_RESULTS_SPECIAL
        and pathlib.PurePosixPath(p).suffix.lower() not in ALLOWED_RESULTS_EXTENSIONS
    }
    violations.extend(
        _check_ratchet_bucket(
            "L6-results-extension",
            results_non_data,
            set(ratchet["results_non_data_files"]),
            "results/ only allows .json/.jsonl/.csv (and results/SCHEMA.md); place Markdown reports in docs/reports/ and Lean tests in tests/.",
            "Stale entry in results_non_data_files — remove from ratchet.",
        )
    )

    # L7: data/ holds hand-curated inputs, not Markdown/Lean or generated snapshots.
    data_snapshots: set[str] = set()
    for rel in sorted(paths):
        if not rel.startswith("data/"):
            continue
        suffix = pathlib.PurePosixPath(rel).suffix.lower()
        if suffix in {".md", ".lean"}:
            violations.append(
                Violation(
                    "L7-data-filetype",
                    rel,
                    "data/ only stores structured inputs (.json/.csv); move prose to docs/ and Lean code to CnLaw/ or tests/.",
                )
            )
        if pathlib.PurePosixPath(rel).name.startswith("theorem_map_"):
            data_snapshots.add(rel)
    violations.extend(
        _check_ratchet_bucket(
            "L7-data-generated-snapshot",
            data_snapshots,
            set(ratchet["data_generated_snapshots"]),
            "Generated snapshots belong in results/ or site/assets/, not data/.",
            "Stale entry in data_generated_snapshots — remove from ratchet.",
        )
    )

    # L8 & L9: docs/ no new .lean files, canonical subdirs only, and flat root .md ratchet.
    docs_lean: set[str] = set()
    legacy_docs_root: set[str] = set()
    grandfathered_root = set(ratchet["legacy_docs_root_files"])
    for rel in sorted(paths):
        if not rel.startswith("docs/"):
            continue
        if rel.endswith(".lean"):
            docs_lean.add(rel)
        parts = rel.split("/")
        if len(parts) == 2:
            if parts[1] not in CANONICAL_DOCS_ROOT_FILES:
                legacy_docs_root.add(rel)
        elif len(parts) >= 3:
            sub = parts[1]
            if sub not in ALLOWED_DOCS_SUBDIRS:
                violations.append(
                    Violation(
                        "L9-docs-subdir",
                        rel,
                        f"Undeclared docs/ subdirectory `{sub}/`; use one of {sorted(ALLOWED_DOCS_SUBDIRS)}.",
                    )
                )
            elif sub == "en":
                if len(parts) == 3:
                    if parts[2] not in CANONICAL_DOCS_ROOT_FILES:
                        # Pairing allowance: a new English mirror docs/en/<name> is
                        # allowed when its Chinese source docs/<name> is already
                        # tracked; grandfathered mirrors stay in the ratchet bucket.
                        if f"docs/{parts[2]}" not in tracked or rel in grandfathered_root:
                            legacy_docs_root.add(rel)
                elif parts[2] not in ALLOWED_DOCS_EN_SUBDIRS:
                    violations.append(
                        Violation(
                            "L9-docs-en-subdir",
                            rel,
                            f"Undeclared docs/en/ subdirectory `{parts[2]}/`; use one of {sorted(ALLOWED_DOCS_EN_SUBDIRS)}.",
                        )
                    )

    violations.extend(
        _check_ratchet_bucket(
            "L8-docs-lean",
            docs_lean,
            set(ratchet["docs_lean_files"]),
            "Do not add .lean sources under docs/; place Lean modules in CnLaw/ or tests/.",
            "Stale entry in docs_lean_files — remove from ratchet.",
        )
    )
    violations.extend(
        _check_ratchet_bucket(
            "L9-docs-root-flat",
            legacy_docs_root,
            set(ratchet["legacy_docs_root_files"]),
            "Do not add new flat files at docs/ or docs/en/ root (an English mirror docs/en/<name> paired with an existing docs/<name> is allowed); place under docs/{runbooks,tooling,review,reports,mapping,topics,research}/.",
            "Stale entry in legacy_docs_root_files — remove from ratchet.",
        )
    )

    # L10: Production scripts must not read test fixture trees.
    prod_refs = set(find_production_test_fixture_refs(paths, source_reader=source_reader, root=root))
    violations.extend(
        _check_ratchet_bucket(
            "L10-prod-reads-tests",
            prod_refs,
            set(ratchet["production_test_fixture_refs"]),
            "Production scripts must not read from scripts/tests/ or tests/ (release workflows ignore test dirs); place formal inputs under data/.",
            "Stale entry in production_test_fixture_refs — coupling resolved; remove from ratchet.",
        )
    )

    # L11: Ratchet exception sets may only shrink relative to the base branch.
    if base_ratchet is not None:
        for key in RATCHET_KEYS:
            for rel in sorted(set(ratchet[key]) - set(base_ratchet[key])):
                violations.append(
                    Violation(
                        "L11-ratchet-expansion",
                        rel,
                        f"Ratchet bucket `{key}` may only shrink relative to the base branch; "
                        "do not add new exceptions (migrate the file or fix the violation instead).",
                    )
                )

    return violations


def render_report(ratchet: Mapping[str, Sequence[str]], violations: Sequence[Violation]) -> str:
    lines = ["Repository layout fitness report:"]
    for key in RATCHET_KEYS:
        lines.append(f"  ratchet.{key}: {len(ratchet[key])}")
    lines.append(f"  violations: {len(violations)}")
    for v in violations:
        lines.append(f"  FAIL {v.format()}")
    return "\n".join(lines)


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="exit nonzero on any layout or ratchet violation")
    parser.add_argument("--report", action="store_true", help="print ratchet counts and violations")
    parser.add_argument(
        "--base",
        default="HEAD^1",
        help="git rev of the target branch for the ratchet no-expansion check (default: HEAD^1; pass '' to disable)",
    )
    args = parser.parse_args(argv)

    paths = tracked_paths(ROOT)
    arch_path = ROOT / "ARCHITECTURE.md"
    if not arch_path.is_file():
        print("FAIL [L2-architecture-drift] ARCHITECTURE.md: file is missing.", file=sys.stderr)
        return 1
    arch_text = arch_path.read_text(encoding="utf-8")
    ratchet = load_ratchet(RATCHET_PATH)
    base_ratchet = load_base_ratchet(args.base, root=ROOT) if args.base else None
    violations = check_layout(paths, arch_text, ratchet, base_ratchet=base_ratchet, root=ROOT)

    if args.report or not args.check:
        print(render_report(ratchet, violations))
    if violations:
        if args.check and not args.report:
            for v in violations:
                print(v.format(), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
