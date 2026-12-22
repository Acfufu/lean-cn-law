#!/usr/bin/env python3
"""One-shot author-side PR preflight checker for lean-cn-law.

Combines the scattered pre-commit and post-commit verification commands into a
single fail-closed entry point so contributors and their AI assistants catch
three-valued proof gaps, tuple-projection leaks, theorem-map binding mistakes,
documentation contradictions, and architecture-gate issues before opening a PR.

Usage:
  python scripts/preflight_pr.py --base origin/main
  python scripts/preflight_pr.py --base origin/main --fast --pr-body-file pr_body.md
"""

from __future__ import annotations

import argparse
import dataclasses
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import semantic_mutation_check as mutation  # noqa: E402
from mapping_semantics import scan_mapping_semantics  # noqa: E402

FORBIDDEN_TOPIC_HOTSPOTS: frozenset[str] = frozenset(
    {
        "CnLaw.lean",
        "CnLaw/AxiomAudit.lean",
        "results/unified_defects_ledger.json",
        "site/assets/defects_ledger.json",
        "site/assets/contributors.json",
        "docs/STATUS.md",
        "docs/en/STATUS.md",
        "docs/legal-mapping.md",
        "docs/en/legal-mapping.md",
        "site/index.html",
        "site/en/index.html",
        "site/docs/dashboard.html",
        "site/en/docs/dashboard.html",
        "site/defects/index.html",
        "site/en/defects/index.html",
        "site/research/phase-3.html",
        "site/en/research/phase-3.html",
    }
)

TEXT_SUFFIXES: frozenset[str] = frozenset(
    {".lean", ".py", ".md", ".json", ".jsonl", ".yml", ".yaml", ".toml", ".html", ".css", ".js", ".txt", ".sh"}
)

_KLEENE_OVERBROAD_ZH_RE = re.compile(
    r"任一[项条个件要件条件事实输入]{0,4}(?:未定|待核|未知|待查)[^。\n]{0,14}(?:整体|均|即|则|都|一律)(?:返回|保持|为|输出)?(?:未定|待核|未知)"
)
_KLEENE_QUALIFIER_ZH_RE = re.compile(r"无(?:明确)?否定|均(?:未|非|不)否定|其余(?:均|皆)?(?:成立|非否)|没有否定|不含否定")
_KLEENE_OVERBROAD_EN_RE = re.compile(
    r"\bany\s+(?:input|fact|condition|field|element|item)\s+is\s+(?:undetermined|unknown)[^.\n]{0,24}(?:returns?|yields?|is|remains?)\s+(?:undetermined|unknown)\b",
    re.I,
)
_KLEENE_QUALIFIER_EN_RE = re.compile(r"\bno\s+(?:explicit\s+)?negat|without\s+negat|none\s+(?:is|are)\s+negat", re.I)

_FACT_ESTABLISHED_IFF_RE = re.compile(r"=\s*(?:FactStatus\.|\.)?established\s*↔")
_FACT_THREE_VALUED_PROOF_RE = re.compile(
    r"=\s*(?:FactStatus\.|\.)?negated\s*↔"
    r"|=\s*(?:FactStatus\.|\.)?undetermined\s*↔"
    r"|and_eq_negated_iff|or_eq_negated_iff|all_eq_negated_iff|any_eq_negated_iff"
    r"|eq_iff_established_and_negated|eq_undetermined_iff"
)
_LEGAL_MODEL_RE = re.compile(r"@\[[^\]]*\blegal_model\b[^\]]*\]")
_LEGAL_AUX_RE = re.compile(r"@\[[^\]]*\blegal_auxiliary\b[^\]]*\]")
_YUAN_PARAM_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*(?:Yuan|yuan)\b")


@dataclasses.dataclass
class CheckResult:
    name: str
    status: str  # PASS | WARN | FAIL | SKIP
    detail: str
    items: list[str] = dataclasses.field(default_factory=list)


def resolve_base_sha(root: Path, base: str) -> str:
    return subprocess.check_output(
        ["git", "rev-parse", "--verify", "--end-of-options", f"{base}^{{commit}}"],
        cwd=root,
        text=True,
    ).strip()


def collect_git_changes(root: Path, base_sha: str) -> dict[str, list[str]]:
    committed = [
        p.strip().replace("\\", "/")
        for p in subprocess.check_output(
            ["git", "diff", "--name-only", "--diff-filter=AM", f"{base_sha}..HEAD"],
            cwd=root,
            text=True,
        ).splitlines()
        if p.strip()
    ]
    unstaged = [
        p.strip().replace("\\", "/")
        for p in subprocess.check_output(
            ["git", "diff", "--name-only", "--diff-filter=AM"],
            cwd=root,
            text=True,
        ).splitlines()
        if p.strip()
    ]
    staged = [
        p.strip().replace("\\", "/")
        for p in subprocess.check_output(
            ["git", "diff", "--cached", "--name-only", "--diff-filter=AM"],
            cwd=root,
            text=True,
        ).splitlines()
        if p.strip()
    ]
    untracked = [
        p.strip().replace("\\", "/")
        for p in subprocess.check_output(
            ["git", "ls-files", "--others", "--exclude-standard"],
            cwd=root,
            text=True,
        ).splitlines()
        if p.strip()
    ]
    # Keep the older gates' endpoint diff. Mapping evidence follows the
    # PR snapshot, including both sides of renames and removed translations.
    def mapping_paths(*args: str) -> set[str]:
        raw = subprocess.check_output(
            ["git", *args, "-z", "--", "docs/mapping", "docs/en/mapping"], cwd=root,
        )
        return set(raw.decode("utf-8").split("\0")) - {""}

    diff = ("diff", "--no-renames", "--name-only")
    from semantic_crosscheck import committed_scope

    _, _, topic = committed_scope(root, base_sha)
    mapping = {path for path in topic if path.startswith(("docs/mapping/", "docs/en/mapping/"))}
    mapping.update(mapping_paths(*diff, "--cached"))
    mapping.update(mapping_paths(*diff))
    mapping.update(mapping_paths("ls-files", "--others", "--exclude-standard"))
    all_changed = sorted(set(committed) | set(unstaged) | set(staged) | set(untracked))
    uncommitted = sorted(set(unstaged) | set(staged) | set(untracked))
    return {
        "committed": sorted(set(committed)),
        "uncommitted": uncommitted,
        "all": all_changed,
        "mapping": sorted(mapping),
    }


def check_hygiene(root: Path, changes: dict[str, list[str]], *, allow_hotspots: bool = False) -> CheckResult:
    errors: list[str] = []
    warnings: list[str] = []
    all_paths = changes["all"]
    uncommitted = set(changes["uncommitted"])

    # 1. Warn/fail when Semantics Lean files are uncommitted (committed-diff gates only read base..HEAD).
    uncommitted_sem = [
        p for p in sorted(uncommitted)
        if p.startswith("CnLaw/Semantics/") and p.endswith(".lean")
    ]
    if uncommitted_sem:
        errors.append(
            "Uncommitted changes under CnLaw/Semantics/ would be silently skipped by "
            "`check_semantics_conformance.py --base` and `build_norm_verify.py --required-base`; "
            f"commit these files to local HEAD first: {uncommitted_sem[:5]}"
        )

    # 2. UTF-8 (no BOM) & LF line ending hygiene on changed text files.
    for rel in all_paths:
        path = root / rel
        if not path.is_file() or path.suffix.lower() not in TEXT_SUFFIXES:
            continue
        raw = path.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            errors.append(f"{rel}: unexpected UTF-8 BOM")
        if b"\r" in raw:
            errors.append(f"{rel}: unexpected CR/CRLF line ending (must be LF)")

    # 3. Forbidden global hotspots in topic PRs.
    if not allow_hotspots:
        touched_hotspots = sorted(p for p in all_paths if p in FORBIDDEN_TOPIC_HOTSPOTS)
        if touched_hotspots:
            errors.append(
                "Topic PR touched global auto-generated hotspot file(s) (restore to base and let "
                f"post-merge sync-status.yml refresh): {touched_hotspots}"
            )

    # 4. Bilingual mapping shard symmetry.
    for rel in all_paths:
        if rel.startswith("docs/mapping/") and rel.endswith(".md") and Path(rel).name != "README.md":
            en_rel = "docs/en/mapping/" + rel.removeprefix("docs/mapping/")
            if not (root / en_rel).is_file():
                errors.append(f"{rel}: missing paired English mapping shard {en_rel}")
        elif rel.startswith("docs/en/mapping/") and rel.endswith(".md") and Path(rel).name != "README.md":
            zh_rel = "docs/mapping/" + rel.removeprefix("docs/en/mapping/")
            if not (root / zh_rel).is_file():
                errors.append(f"{rel}: missing paired Chinese mapping shard {zh_rel}")

    if errors:
        return CheckResult("git_hygiene", "FAIL", f"{len(errors)} hygiene issue(s)", errors)
    if warnings:
        return CheckResult("git_hygiene", "WARN", f"{len(warnings)} hygiene warning(s)", warnings)
    return CheckResult("git_hygiene", "PASS", f"Checked {len(all_paths)} changed path(s): UTF-8/LF, symmetry & hotspot isolation OK")


def scan_static_pitfalls(root: Path, all_paths: list[str]) -> CheckResult:
    """Fast static analysis targeting the highest-frequency PR review rejection patterns."""
    warnings: list[str] = []
    errors: list[str] = []

    changed_lean = [
        p for p in all_paths
        if p.startswith("CnLaw/Semantics/") and p.endswith(".lean") and (root / p).is_file()
    ]
    changed_docs = [
        p for p in all_paths
        if (p.startswith("docs/mapping/") or p.startswith("docs/en/mapping/") or p.startswith("docs/topics/") or p.startswith("docs/en/topics/"))
        and p.endswith(".md")
        and (root / p).is_file()
    ]
    uses_kleene_and = False

    for rel in changed_lean:
        text = (root / rel).read_text(encoding="utf-8", errors="replace")
        has_fact_status = "FactStatus" in text
        if has_fact_status and (".and " in text or "FactStatus.and" in text or "FactStatus.all" in text):
            uses_kleene_and = True

        # A. Check FactStatus modules that only prove `= .established ↔` without negative/3-valued theorems.
        if has_fact_status and _FACT_ESTABLISHED_IFF_RE.search(text) and not _FACT_THREE_VALUED_PROOF_RE.search(text):
            warnings.append(
                f"{rel}: proves `= .established ↔ ...` for FactStatus but lacks `= .negated ↔ ...` or full "
                "three-valued equality (vulnerable to `.undetermined -> .negated` countermodels; see "
                "CnLaw/Kernel/Organization.lean `FactStatus` lemmas such as `and_eq_established_iff` / "
                "`or_eq_negated_iff`, direct `cases ... <;> decide`, and "
                ".agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md)."
            )

        # B. Detect `@[legal_auxiliary]` bypass (many auxiliary tags, zero `@[legal_model]`).
        aux_count = len(_LEGAL_AUX_RE.findall(text))
        model_count = len(_LEGAL_MODEL_RE.findall(text))
        if aux_count >= 3 and model_count == 0:
            errors.append(
                f"{rel}: found {aux_count} `@[legal_auxiliary]` declarations and 0 `@[legal_model]` declarations "
                "(do not use `@[legal_auxiliary]` to bypass LegalModel source binding)."
            )

        # C. Detect integer-Yuan arithmetic instead of integer-Fen.
        if _YUAN_PARAM_RE.search(text) and "Fen" not in text and "fen" not in text:
            warnings.append(
                f"{rel}: detected `*Yuan` identifier without `Fen` (amounts should use exact integer cents/分 `Nat`/`Int` "
                "with 1-cent boundary proofs, not whole Yuan)."
            )

        # D. Detect Kleene conjunction wording contradiction inside Lean comments/scopeNotes.
        if has_fact_status and (".and " in text or "FactStatus.and" in text or "FactStatus.all" in text):
            for lineno, line in enumerate(text.splitlines(), 1):
                if _KLEENE_OVERBROAD_ZH_RE.search(line) and not _KLEENE_QUALIFIER_ZH_RE.search(line):
                    warnings.append(
                        f"{rel}:{lineno}: prose states any undetermined input yields undetermined, which contradicts "
                        "strong Kleene `FactStatus.and`/`all` (negated dominates undetermined); qualify with '无明确否定'."
                    )

    # E. Detect Kleene conjunction wording contradiction in changed mapping/topic docs.
    if uses_kleene_and or any("FactStatus" in (root / p).read_text(encoding="utf-8", errors="replace") for p in changed_docs):
        for rel in changed_docs:
            text = (root / rel).read_text(encoding="utf-8", errors="replace")
            for lineno, line in enumerate(text.splitlines(), 1):
                if _KLEENE_OVERBROAD_ZH_RE.search(line) and not _KLEENE_QUALIFIER_ZH_RE.search(line):
                    warnings.append(
                        f"{rel}:{lineno}: doc states '任一未定即整体未定', contradicting strong Kleene `FactStatus.and` "
                        "(explicit `negated` dominates `undetermined`); clarify '无明确否定且至少一项未定时为未定'."
                    )
                if _KLEENE_OVERBROAD_EN_RE.search(line) and not _KLEENE_QUALIFIER_EN_RE.search(line):
                    warnings.append(
                        f"{rel}:{lineno}: English doc states any undetermined input yields undetermined without "
                        "qualifying 'absent an explicit negation' (strong Kleene conjunction)."
                    )

    # F. Detect duplicate (law_id, article, theorem) across coverage shards.
    changed_cov = [
        p for p in all_paths
        if p.startswith("data/semantic_coverage/") and p.endswith(".json") and (root / p).is_file()
    ]
    if changed_cov:
        existing_pairs: dict[tuple[str, str], set[str]] = {}
        cov_dir = root / "data" / "semantic_coverage"
        for shard in sorted(cov_dir.glob("*.json")):
            rel = shard.relative_to(root).as_posix()
            if rel in changed_cov:
                continue
            try:
                rows = json.loads(shard.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                continue
            if not isinstance(rows, list):
                continue
            for row in rows:
                if isinstance(row, dict) and row.get("law_id") and row.get("article"):
                    existing_pairs.setdefault((str(row["law_id"]), str(row["article"])), set()).add(rel)

        for rel in changed_cov:
            try:
                rows = json.loads((root / rel).read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                continue
            if not isinstance(rows, list):
                continue
            overlaps: list[str] = []
            for row in rows:
                if not isinstance(row, dict):
                    continue
                key = (str(row.get("law_id", "")), str(row.get("article", "")))
                if key in existing_pairs:
                    overlaps.append(f"{key[0]}#{key[1]} (already in {sorted(existing_pairs[key])[:2]})")
            if overlaps:
                dedup = sorted(set(overlaps))
                warnings.append(
                    f"{rel}: {len(dedup)} (law_id, article) pair(s) already exist in main coverage shards "
                    f"(verify non-duplicate contribution & explain incremental value in PR body): {dedup[:6]}"
                )

    if errors:
        return CheckResult("static_pitfalls", "FAIL", f"{len(errors)} error(s), {len(warnings)} warning(s)", errors + warnings)
    if warnings:
        return CheckResult("static_pitfalls", "WARN", f"{len(warnings)} review-risk warning(s)", warnings)
    return CheckResult("static_pitfalls", "PASS", "No static three-valued, Kleene-prose, or bypass pitfalls detected")


def _run_subprocess(cmd: list[str], cwd: Path) -> tuple[int, str]:
    print("+", " ".join(cmd), flush=True)
    proc = subprocess.run(
        cmd,
        cwd=cwd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if proc.stdout:
        print(proc.stdout, end="" if proc.stdout.endswith("\n") else "\n", flush=True)
    return proc.returncode, proc.stdout


def check_mutations(root: Path, modules: list[str], max_mutants: int, jobs: int,
                    fail_on_survived: bool) -> CheckResult:
    errors, warnings = [], []
    with tempfile.TemporaryDirectory() as tmp:
        for index, rel in enumerate(modules):
            output = Path(tmp) / f"{index}.json"
            rc, _ = _run_subprocess([
                sys.executable, "scripts/semantic_mutation_check.py", "--file", rel,
                "--max-mutants-per-module", str(max_mutants), "--jobs", str(jobs),
                "--author-priority", "--check-downstream", "--json-out", str(output),
            ], root)
            if rc:
                errors.append(f"{rel}: mutation check failed (exit {rc})")
                continue
            try:
                result = json.loads(output.read_text(encoding="utf-8"))
                plan = result["downstream_importers"]
                records = result["mutants"]
                count = result["candidates_generated"]
                if (result["module_rel"] != rel or result["baseline_ok"] is not True
                        or not isinstance(plan, list) or result["baseline_downstream_checked"] != plan
                        or len(records) != (min(count, max_mutants) if max_mutants > 0 else count)):
                    raise ValueError("incomplete baseline or sample")
                issues: list[str] = []
                mutation._validate_evidence_list(plan, f"{rel}.downstream_importers", issues)
                for record in records:
                    if record["status"] not in mutation.VALID_STATUSES:
                        raise ValueError("unknown mutant status")
                    mutation._validate_mutant_evidence(record, plan, rel, issues)
                summary = mutation._summarize_records(records)
                if issues or summary != result["summary"]:
                    raise ValueError("; ".join(issues) or "inconsistent counts")
            except (OSError, KeyError, TypeError, ValueError) as exc:
                errors.append(f"{rel}: invalid mutation evidence ({exc})")
                continue
            target = errors if fail_on_survived else warnings
            if not summary["valid_total"]:
                target.append(f"{rel}: no valid samples ({count} candidates, {summary['invalid']} invalid)")
            elif summary["survived"]:
                target.append(f"{rel}: {summary['survived']} survived; review reachable inputs and promised behavior")
            elif summary["invalid"]:
                warnings.append(f"{rel}: {summary['invalid']} invalid samples; coverage incomplete")
    if errors or warnings:
        return CheckResult("semantic_mutation", "FAIL" if errors else "WARN",
                           f"{len(errors)} error(s), {len(warnings)} warning(s)", errors + warnings)
    return CheckResult("semantic_mutation", "PASS", f"All sampled mutants killed across {len(modules)} module(s)")


def check_semantic_evidence(root: Path, base_sha: str, path: Path) -> CheckResult:
    """Optional offline replay. Never load a provider from a contributor's evidence."""
    import semantic_crosscheck as cross

    try:
        # Cover deletions, renames, untracked and non-ASCII names as well as additions.
        dirty = subprocess.check_output(
            ["git", "status", "--porcelain", "-z", "--untracked-files=all", "--",
             "docs/mapping", "docs/en/mapping", "CnLaw/Semantics"], cwd=root,
        )
        if dirty:
            raise ValueError("commit or isolate mapping and semantic changes before replay")
        report = cross.replay(cross.snapshot(root, base_sha), path, "author")
        return CheckResult(**cross.summary(report))
    except (OSError, ValueError, TypeError, LookupError, RecursionError, subprocess.SubprocessError) as exc:
        return CheckResult("semantic_crosscheck_author", "FAIL", f"Cannot replay supplied evidence: {exc}")


def run_preflight(
    root: Path,
    base: str,
    *,
    fast: bool = False,
    skip_mutation: bool = False,
    fail_on_survived: bool = False,
    allow_hotspots: bool = False,
    max_mutants: int = 24,
    jobs: int = 4,
    pr_body_file: Path | None = None,
    semantic_evidence: Path | None = None,
) -> tuple[int, list[CheckResult]]:
    base_sha = resolve_base_sha(root, base)
    changes = collect_git_changes(root, base_sha)
    all_paths = changes["all"]
    committed_sem = [
        p for p in changes["committed"]
        if p.startswith("CnLaw/Semantics/") and p.endswith(".lean") and (root / p).is_file()
    ]
    changed_cov = [
        p for p in all_paths
        if p.startswith("data/semantic_coverage/") and p.endswith(".json") and (root / p).is_file()
    ]

    results: list[CheckResult] = []
    results.append(check_hygiene(root, changes, allow_hotspots=allow_hotspots))
    results.append(scan_static_pitfalls(root, all_paths))
    results.append(CheckResult(**scan_mapping_semantics(root, changes["mapping"])))
    if semantic_evidence is not None:
        results.append(check_semantic_evidence(root, base_sha, semantic_evidence))

    py = sys.executable

    # 3. verify_all (full or fast topic subset)
    if fast:
        rc1, _ = _run_subprocess([py, "scripts/verify_all.py", "--stage", "topic", "--base", base_sha], root)
        rc2, _ = _run_subprocess([py, "scripts/check_time_period_hygiene.py", "--check-topic", "--base", base_sha], root)
        rc = rc1 or rc2
        results.append(
            CheckResult(
                "verify_all_fast",
                "PASS" if rc == 0 else "FAIL",
                "Fast topic & time-period hygiene passed" if rc == 0 else f"Failed (exit {rc})",
            )
        )
    else:
        rc, _ = _run_subprocess([py, "scripts/verify_all.py", "--base", base_sha], root)
        results.append(
            CheckResult(
                "verify_all",
                "PASS" if rc == 0 else "FAIL",
                "Full verify_all.py passed" if rc == 0 else f"verify_all.py failed (exit {rc})",
            )
        )

    # 4. theorem_map_build --check-topic + semantic_coverage
    rc_tm, _ = _run_subprocess([py, "scripts/theorem_map_build.py", "--check-topic", "--base", base_sha], root)
    results.append(
        CheckResult(
            "theorem_map_topic",
            "PASS" if rc_tm == 0 else "FAIL",
            "Mapping scope & theorem bindings verified" if rc_tm == 0 else f"Failed (exit {rc_tm})",
        )
    )
    if changed_cov:
        rc_cov, _ = _run_subprocess([py, "scripts/semantic_coverage.py"], root)
        results.append(
            CheckResult(
                "semantic_coverage",
                "PASS" if rc_cov == 0 else "FAIL",
                "Semantic coverage shards valid" if rc_cov == 0 else f"Failed (exit {rc_cov})",
            )
        )

    # 5. Semantics architecture conformance & NormVerify read-only checks (on committed base..HEAD)
    if committed_sem:
        rc_conf, _ = _run_subprocess([py, "scripts/check_semantics_conformance.py", "--base", base_sha], root)
        results.append(
            CheckResult(
                "semantics_conformance",
                "PASS" if rc_conf == 0 else "FAIL",
                "check_semantics_conformance.py passed" if rc_conf == 0 else f"Failed (exit {rc_conf})",
            )
        )
        nv_rc = 0
        for flags in (
            ["--check"],
            ["--required-base", base_sha],
            ["--require-complete-base", base_sha],
        ):
            step_rc, _ = _run_subprocess([py, "scripts/build_norm_verify.py", *flags], root)
            nv_rc = nv_rc or step_rc
        results.append(
            CheckResult(
                "norm_verify",
                "PASS" if nv_rc == 0 else "FAIL",
                "NormVerify read-only checks passed" if nv_rc == 0 else f"Failed (exit {nv_rc})",
            )
        )
    else:
        results.append(CheckResult("semantics_conformance", "SKIP", "No committed CnLaw/Semantics/*.lean changes"))

    # 6. Human readability & optional PR draft cold-reader linter
    rc_hr, _ = _run_subprocess([py, "-m", "unittest", "scripts.tests.test_human_readability"], root)
    if pr_body_file is not None:
        rc_draft, _ = _run_subprocess(
            [py, "-m", "scripts.tests.test_human_readability", "--check-draft", str(pr_body_file)],
            root,
        )
        rc_hr = rc_hr or rc_draft
    results.append(
        CheckResult(
            "readability",
            "PASS" if rc_hr == 0 else "FAIL",
            "Human readability & cold-reader checks passed" if rc_hr == 0 else f"Failed (exit {rc_hr})",
        )
    )

    # 7. Targeted semantic mutation testing (including fact_status_collapse & tuple_component_corrupt)
    if skip_mutation or not committed_sem:
        reason = "Skipped by --skip-mutation" if skip_mutation else "No committed CnLaw/Semantics/*.lean changes"
        results.append(CheckResult("semantic_mutation", "SKIP", reason))
    else:
        results.append(check_mutations(root, committed_sem, max_mutants, jobs, fail_on_survived))

    failed = any(r.status == "FAIL" for r in results)
    return (1 if failed else 0), results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", default="origin/main", help="Comparison Git commit or ref (default: origin/main)")
    parser.add_argument(
        "--fast",
        action="store_true",
        help="Run topic isolation, mapping binding, conformance, NormVerify, readability and mutation without full national rebuild",
    )
    parser.add_argument("--skip-mutation", action="store_true", help="Skip semantic mutation testing")
    parser.add_argument(
        "--fail-on-survived",
        action="store_true",
        help="Fail if a checked module has no valid samples or has survivors after downstream checks (default: warn)",
    )
    parser.add_argument(
        "--allow-hotspots",
        action="store_true",
        help="Allow edits to global generated hotspot files (for sync/infra PRs only)",
    )
    parser.add_argument("--max-mutants", type=int, default=24, help="Max stratified mutants per module (default: 24)")
    parser.add_argument("--jobs", type=int, default=4, help="Parallel Lean workers for mutation testing (default: 4)")
    parser.add_argument("--semantic-evidence", type=Path, help="Replay author evidence.json offline against HEAD")
    parser.add_argument("--pr-body-file", type=Path, default=None, help="Optional PR description draft for cold-reader check")
    parser.add_argument("--json-out", type=Path, default=None, help="Optional path to write JSON summary")
    args = parser.parse_args(argv)

    try:
        code, results = run_preflight(
            ROOT,
            args.base,
            fast=args.fast,
            skip_mutation=args.skip_mutation,
            fail_on_survived=args.fail_on_survived,
            allow_hotspots=args.allow_hotspots,
            max_mutants=args.max_mutants,
            jobs=args.jobs,
            pr_body_file=args.pr_body_file,
            semantic_evidence=args.semantic_evidence,
        )
    except (subprocess.CalledProcessError, OSError) as exc:
        print(f"Preflight failed to resolve repository state: {exc}", file=sys.stderr)
        return 2

    print("\n=== PR Preflight Summary ===")
    for r in results:
        print(f"  [{r.status:4s}] {r.name}: {r.detail}")
        for item in r.items:
            print(f"         - {item}")

    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(
            json.dumps([dataclasses.asdict(r) for r in results], ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
            newline="\n",
        )

    return code


if __name__ == "__main__":
    raise SystemExit(main())
