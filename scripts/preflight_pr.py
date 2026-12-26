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
import datetime as dt
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import article_dedup_index  # noqa: E402
import check_anti_false_negative as afn  # noqa: E402
from generated_hotspots import (  # noqa: E402
    CLASS_A_GENERATED_HOTSPOTS,
    CLASS_A_GENERATOR_SCRIPTS,
    CLASS_B_MARKER_HOTSPOTS,
    CLASS_B_MIXED_HOTSPOTS,
    FORBIDDEN_TOPIC_HOTSPOTS,
    check_generated_hotspot_isolation,
    collect_topic_git_paths,
)
import semantic_mutation_check as mutation  # noqa: E402
from mapping_semantics import scan_mapping_semantics  # noqa: E402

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
_LEGAL_SOURCE_RE = re.compile(r"@\[(?:[^\]]*?,)?\s*legal_source\s*(?:,|\])")
_LEGAL_AUX_RE = re.compile(r"@\[[^\]]*\blegal_auxiliary\b[^\]]*\]")
_YUAN_PARAM_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_]*(?:Yuan|yuan)\b")

_NORMVERIFY_REPORT_DIAG_RE = re.compile(
    r"^(?:ERROR|FAIL|UNREGISTERED|MISSING_EDITION)\b|"
    r"\bunregistered edition\b|\bfamily[- ]required\b|\bmapped=0\b|\bmapped=(\d+)\s*[,/ ]\s*material=(\d+)\b",
    re.I,
)
_BATCH_MAX_STATUTES_WARN = 4
_BATCH_MAX_COVERAGE_ROWS_WARN = 60


def is_normverify_input_path(rel: str) -> bool:
    """Return True when a committed path affects NormVerify discovery, projections, or generated outputs."""
    return (
        (rel.startswith("CnLaw/Semantics/") and rel.endswith(".lean"))
        or (rel.startswith("CnLaw/Generated/") and rel.endswith("/NormVerify.lean"))
        or rel == "CnLaw/Generated/NormVerify.lean"
        or rel == "scripts/norm_verify_registrations.json"
        or (rel.startswith("scripts/norm_verify_registrations/") and rel.endswith(".json"))
        or (rel.startswith("CnLawNormVerify/") and rel.endswith(".lean"))
    )


def parse_norm_verify_report_diagnostics(output: str) -> list[str]:
    """Extract actionable NormVerify report diagnostics so authors fail-fast before pushing.

    Advisory `TEXT COVERAGE` rows explicitly tagged `(not a legal completeness verdict)`
    with `unmapped clauses=0` report models without enumeration-term lists (e.g. FactStatus
    rules) and are non-blocking informational output in CI; do not escalate them to FAIL.
    """
    issues: list[str] = []
    for raw_line in output.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        m = _NORMVERIFY_REPORT_DIAG_RE.search(line)
        if not m:
            continue
        if m.group(1) is not None and m.group(2) is not None:
            if int(m.group(1)) >= int(m.group(2)):
                continue
        body_line = line[2:] if line.startswith("- ") else line
        if body_line.startswith("TEXT COVERAGE ") and "(not a legal completeness verdict)" in body_line:
            um = re.search(r"\bunmapped clauses=(\d+)", body_line)
            if um and int(um.group(1)) == 0:
                continue
        issues.append(line[:220])
    return issues


def check_author_reviewer_parity(root: Path, all_paths: list[str]) -> CheckResult:
    """Surface batch-size risk and exact adversarial self-attack items matching pr-review."""
    warnings: list[str] = []
    changed_cov = [
        p for p in all_paths
        if p.startswith("data/semantic_coverage/") and p.endswith(".json") and (root / p).is_file()
    ]
    statutes: set[str] = set()
    total_rows = 0
    for rel in changed_cov:
        try:
            rows = json.loads((root / rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(rows, list):
            continue
        total_rows += len(rows)
        for row in rows:
            if isinstance(row, dict) and row.get("law_id"):
                statutes.add(str(row["law_id"]))

    if len(statutes) >= _BATCH_MAX_STATUTES_WARN or total_rows >= _BATCH_MAX_COVERAGE_ROWS_WARN:
        warnings.append(
            f"Large modeling batch ({len(statutes)} statute(s), {total_rows} coverage row(s)): "
            "One-Shot sweet spot is 1 statute or 1-2 adjacent chapters (~15-50 articles) to avoid multi-round rework."
        )

    applicable_tracks: list[str] = []
    if any(p.startswith(("scripts/", ".github/workflows/")) for p in all_paths):
        applicable_tracks.append(
            "Engineering/Automation parity: test negative inputs, missing/duplicate keys, reserved/global path-ownership "
            "collisions, and zero-write non-zero exit before pushing."
        )
    if any(p in ("docs/ROADMAP.md", "docs/en/ROADMAP.md") for p in all_paths):
        applicable_tracks.append(
            "Docs/Roadmap parity: keep live volatile stock counts in STATUS.md or dynamic scripts, never hardcode moving snapshots."
        )
    if any(p.startswith(("CnLaw/Semantics/", "CnLaw/Findings/")) and p.endswith(".lean") for p in all_paths):
        applicable_tracks.append(
            "Semantics/Lean parity: verify statutory edition/effective date, positive vs negative witnesses, "
            "date ordering (sent <= received), and FactStatus/tuple locks via --fail-on-survived."
        )

    if warnings:
        return CheckResult(
            "author_reviewer_parity",
            "WARN",
            f"{len(warnings)} batch-scope risk(s); {len(applicable_tracks)} parity track(s) active",
            warnings + applicable_tracks,
        )
    detail = (
        f"Batch scope clean; {len(applicable_tracks)} adversarial self-attack track(s) active"
        if applicable_tracks
        else "Batch scope clean"
    )
    return CheckResult("author_reviewer_parity", "PASS", detail, applicable_tracks)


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
    collected = collect_topic_git_paths(root, base_sha)
    all_changed = collected["all"]
    mapping = sorted(p for p in all_changed if p.startswith(("docs/mapping/", "docs/en/mapping/")))
    return {
        "committed": collected["committed"],
        "uncommitted": collected["uncommitted"],
        "all": all_changed,
        "mapping": mapping,
    }


def check_hygiene(
    root: Path,
    changes: dict[str, list[str]],
    *,
    allow_hotspots: bool = False,
    base_sha: str | None = None,
) -> CheckResult:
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

    # 3. Two-class generated hotspot isolation (Class A pure generated & Class B marker blocks).
    errors.extend(check_generated_hotspot_isolation(root, base_sha, all_paths, allow_hotspots=allow_hotspots))

    # 4. Bilingual mapping shard symmetry (allows joint removal, catches one-sided add or delete).
    checked_mapping_pairs: set[str] = set()
    for rel in all_paths:
        if rel.startswith("docs/mapping/") and rel.endswith(".md") and Path(rel).name != "README.md":
            suffix = rel.removeprefix("docs/mapping/")
        elif rel.startswith("docs/en/mapping/") and rel.endswith(".md") and Path(rel).name != "README.md":
            suffix = rel.removeprefix("docs/en/mapping/")
        else:
            continue
        if suffix in checked_mapping_pairs:
            continue
        checked_mapping_pairs.add(suffix)
        zh_rel = f"docs/mapping/{suffix}"
        en_rel = f"docs/en/mapping/{suffix}"
        zh_exists = (root / zh_rel).is_file()
        en_exists = (root / en_rel).is_file()
        if zh_exists and not en_exists:
            errors.append(f"{zh_rel}: missing paired English mapping shard {en_rel}")
        elif en_exists and not zh_exists:
            errors.append(f"{en_rel}: missing paired Chinese mapping shard {zh_rel}")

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

        # B2 checks declaration presence only. Source binding is verified separately.
        if "legal_source" in text:
            masked = mutation.mask_lean_source(text, referent_docs={})
            if _LEGAL_SOURCE_RE.search(masked) and not any(
                decl.kind == "theorem" for decl in mutation.parse_declarations(text, masked)
            ):
                errors.append(
                    f"{rel}: contains `@[legal_source]` but no top-level theorem. "
                    "Add a theorem or move pure source data to a generated module."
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


def check_article_dedup_and_quality(
    root: Path,
    base_sha: str | None,
    all_paths: list[str],
) -> CheckResult:
    """Check cross-shard duplicate modules, canonical dir ratchet, *Evidence.lean routing, and tautologies."""
    report = article_dedup_index.run_topic_checks(root, base_sha, all_paths)
    blocking_tautologies = [
        item["message"] for item in report["trivial_tautologies"] if item.get("blocking")
    ]
    advisory_tautologies = [
        item["message"] for item in report["trivial_tautologies"] if not item.get("blocking")
    ]
    errors = (
        [item["message"] for item in report["duplicate_articles"]]
        + [item["message"] for item in report["evidence_only_modules"]]
        + [item["message"] for item in report["new_fragmented_directories"]]
        + blocking_tautologies
    )
    warnings = advisory_tautologies
    if errors:
        return CheckResult(
            "article_dedup_and_quality",
            "FAIL",
            f"{len(errors)} dedup/routing/tautology error(s), {len(warnings)} advisory warning(s)",
            errors + warnings,
        )
    if warnings:
        return CheckResult(
            "article_dedup_and_quality",
            "WARN",
            f"{len(warnings)} advisory tautology warning(s)",
            warnings,
        )
    return CheckResult(
        "article_dedup_and_quality",
        "PASS",
        "No duplicate modules, newly fragmented law directories, standalone *Evidence.lean files, or blocking tautologies detected",
    )


def check_anti_false_negative_guard(
    root: Path,
    base_sha: str,
    all_paths: list[str],
) -> CheckResult:
    """Run one-way ratchet anti-false-negative checks (AFN-1/2 blocking, AFN-3/4 advisory)."""
    report = afn.run_topic_check(root, base_sha, changed_paths=all_paths)
    errors = [
        f"{item['rule']} {item['path']}:{item['line']} (`{item['declaration']}`): {item['detail']}"
        for item in report["blocking"]
    ]
    warnings = [
        f"{item['rule']} {item['path']}:{item['line']} (`{item['declaration']}`): {item['detail']}"
        for item in report["advisory"]
    ]
    if errors:
        return CheckResult(
            "anti_false_negative",
            "FAIL",
            f"{len(errors)} blocking threshold-erasure/evasion issue(s), {len(warnings)} advisory notice(s)",
            errors + warnings,
        )
    if warnings:
        return CheckResult(
            "anti_false_negative",
            "WARN",
            f"{len(warnings)} anti-false-negative advisory notice(s) (domain narrowing / known defect leads)",
            warnings,
        )
    return CheckResult(
        "anti_false_negative",
        "PASS",
        f"No opaque statutory threshold erasure or evasion detected ({report['scanned_files']} file(s) scanned)",
    )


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


def check_coverage_classification(root: Path, changes: dict[str, list[str]]) -> CheckResult:
    name = "coverage_classification"
    note = ""
    if any(p.endswith(".lean") for p in changes["uncommitted"]):
        note = ". Uncommitted Lean changes are excluded. Commit them and rerun preflight"

    # Deleted paths and both sides of renames matter even when absent on disk.
    if not any(p.endswith(".lean") for p in changes["committed"]):
        return CheckResult(name, "SKIP", "No committed .lean changes" + note)

    cmd = [sys.executable, "scripts/verify_coverage.py", "--check-classification", "--ref", "HEAD"]
    rc, output = _run_subprocess(cmd, root)
    if rc:
        return CheckResult(
            name, "FAIL",
            f"HEAD classification failed (exit {rc}). Rerun {' '.join(cmd)}" + note,
            output.splitlines()[-12:],
        )
    return CheckResult(name, "PASS", "HEAD verification coverage classified" + note)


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


_PR_BODY_ZH_FILE_COUNT_RES = (
    re.compile(r"(?:共|共计|合计|总计)\s*(?:变更|修改|改动|新增)?\s*(\d+)\s*个文件"),
    re.compile(r"(?:变更|修改|改动)\s*(\d+)\s*个文件"),
)
_PR_BODY_EN_FILE_COUNT_RES = (
    re.compile(r"\b(?:changes?|changed|modified|total(?:\s+of)?)\s+(\d+)\s+files?\b", re.I),
    re.compile(r"\b(\d+)\s+files?\s+(?:changed|modified)\b", re.I),
)


_RECEIPT = "PR-DIFF-RECEIPT "
_RECEIPT_VERSION = "merge-base-files-v1"


def _visible_pr_lines(body: str):
    """Limit declarations to plain lines outside Markdown examples."""
    fence = ""
    html_end = ""
    quoted = False
    for raw in body.splitlines():
        line = raw.lstrip()
        if html_end:
            if html_end in raw.lower():
                html_end = ""
            continue
        if fence:
            marker = line.rstrip()
            if marker.startswith(fence) and not marker.strip(fence[0]):
                fence = ""
            continue
        if not line:
            quoted = False
            continue
        if line.startswith(">"):
            quoted = True
            continue
        if raw.expandtabs(4).startswith("    "):
            continue

        # A list item can open a fence. An inline code span cannot.
        item = re.sub(r"^(?:[-+*]|[0-9]{1,9}[.)])[ \t]+", "", line)
        opening = re.match(r"(`{3,}|~{3,})(.*)", item)
        if opening and not (opening[1][0] == "`" and "`" in opening[2]):
            quoted = False
            fence = opening[1]
            continue
        masked = re.sub(r"(?<!`)(`+)(?!`)(.+?)(?<!`)\1(?!`)", " ", item)
        tag = re.match(r"<(pre|code)(?=[\s>])", masked, re.I)
        if tag:
            quoted = False
            end = f"</{tag[1].lower()}>"
            if end not in masked.lower():
                html_end = end
            continue
        if "<!--" in masked:
            quoted = False
            if masked.rfind("<!--") > masked.rfind("-->"):
                html_end = "-->"
            continue
        if item != line or re.match(r"#{1,6}(?:\s|$)", line):
            quoted = False
        if not quoted:  # A following unmarked line can continue a quote.
            yield raw


def parse_pr_body_total_file_claims(body: str) -> list[tuple[int, str]]:
    """Natural-language counts can be partial or historical. They are advisory."""
    claims = {}
    for line in _visible_pr_lines(body):
        for pattern in (*_PR_BODY_ZH_FILE_COUNT_RES, *_PR_BODY_EN_FILE_COUNT_RES):
            for match in pattern.finditer(line):
                if len(match[1]) <= 12:
                    claims[int(match[1]), match[0].strip()] = None
    return list(claims)


def _pr_diff_receipt(root: Path, base_sha: str) -> dict[str, Any]:
    """Pin both tips and compare only changes on the PR side of the fork."""
    base = resolve_base_sha(root, base_sha)
    head = resolve_base_sha(root, "HEAD")
    bases = subprocess.check_output(
        ["git", "merge-base", "--all", base, head], cwd=root, text=True
    ).split()
    if len(bases) != 1:
        raise ValueError("The PR needs a unique merge base")
    paths = subprocess.check_output(
        ["git", "diff", "--no-ext-diff", "--no-textconv", "--find-renames=50%", "-l0",
         "--name-only", "-z", bases[0], head, "--"], cwd=root
    )
    return dict(version=_RECEIPT_VERSION, base=base, head=head, merge_base=bases[0],
                changed_files=paths.count(b"\0"))


_RECEIPT_KEYS = ("version", "base", "head", "merge_base", "changed_files")


def _receipt_line(value: dict[str, Any]) -> str:
    """A visible Markdown line, compatible with the draft's raw-JSON guard."""
    return _RECEIPT + " ".join(f"{key}={value[key]}" for key in _RECEIPT_KEYS)


def _read_receipt(line: str) -> dict[str, Any] | None:
    """Require one canonical field per key. Reject duplicate and extra fields."""
    fields = line.removeprefix(_RECEIPT).split()
    if len(fields) != len(_RECEIPT_KEYS):
        return None
    data: dict[str, Any] = {}
    for key, field in zip(_RECEIPT_KEYS, fields):
        name, _, value = field.partition("=")
        if name != key or not value:
            return None
        data[key] = value
    if data["version"] != _RECEIPT_VERSION:
        return None
    if not all(re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", data[k])
               for k in ("base", "head", "merge_base")):
        return None
    if not re.fullmatch(r"0|[1-9][0-9]{0,11}", data["changed_files"]):
        return None
    data["changed_files"] = int(data["changed_files"])
    return data


def check_pr_body_file_count(root: Path, base_sha: str, pr_body_file: Path) -> CheckResult:
    """Only an explicit, current machine receipt can contradict the Git result."""
    name = "pr_body_file_count"
    try:
        body = pr_body_file.read_text(encoding="utf-8")
        actual = _pr_diff_receipt(root, base_sha)
    except (OSError, subprocess.SubprocessError, ValueError) as exc:
        return CheckResult(name, "FAIL", f"Cannot read draft or compute PR diff: {exc}")

    items = [_receipt_line(actual)]
    for line in _visible_pr_lines(body):
        line = line.lstrip(" ")  # Four-column code blocks were already excluded.
        if not line.startswith(_RECEIPT):
            continue
        value = _read_receipt(line)
        if value is None:
            items.append("Malformed receipt. Regenerate it from Git.")
        elif (value["base"], value["head"]) != (actual["base"], actual["head"]):
            items.append("Stale receipt. Regenerate it for the current base and head.")
        elif value != actual:
            return CheckResult(name, "FAIL", "Receipt contradicts Git for the same base and head", items)
    count = actual["changed_files"]
    for claimed, phrase in parse_pr_body_total_file_claims(body):
        if claimed != count:
            items.append(f"Check context of '{phrase}' against the PR total of {count}.")
    return CheckResult(name, "WARN" if len(items) > 1 else "PASS", f"PR diff: {count} changed file(s)", items)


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


def _parse_verify_all_source_quote_status(output: str) -> tuple[str | None, list[str]]:
    """Infer audit_source_quotes result from full verify_all output to avoid double execution."""
    lines = output.splitlines()
    sq_items = [
        ln[:220] for ln in lines
        if ln.startswith(("[new-quote-mismatch]", "[source-error]"))
    ]
    if sq_items:
        return "FAIL", sq_items[:12]
    for ln in lines:
        if (
            ln.startswith("Offline source-quote check on ")
            and "new quote-mismatch=0" in ln
            and "source-error=0" in ln
        ) or ln.startswith("Offline source-quote check: no committed "):
            return "PASS", []
    return None, []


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
    committed_nv_inputs = [
        p for p in changes["committed"]
        if is_normverify_input_path(p) and (root / p).is_file()
    ]
    changed_cov = [
        p for p in all_paths
        if p.startswith("data/semantic_coverage/") and p.endswith(".json") and (root / p).is_file()
    ]

    results: list[CheckResult] = []
    results.append(check_hygiene(root, changes, allow_hotspots=allow_hotspots, base_sha=base_sha))
    results.append(check_coverage_classification(root, changes))
    results.append(scan_static_pitfalls(root, all_paths))
    results.append(check_article_dedup_and_quality(root, base_sha, all_paths))
    results.append(check_anti_false_negative_guard(root, base_sha, all_paths))
    results.append(check_author_reviewer_parity(root, all_paths))
    results.append(CheckResult(**scan_mapping_semantics(root, changes["mapping"])))
    if semantic_evidence is not None:
        results.append(check_semantic_evidence(root, base_sha, semantic_evidence))

    py = sys.executable

    # 3. verify_all (full or fast topic subset)
    hotspot_args = ["--allow-hotspots"] if allow_hotspots else []
    verify_all_rc = 0
    verify_all_out = ""
    if fast:
        rc1, _ = _run_subprocess(
            [py, "scripts/verify_all.py", "--stage", "topic", "--base", base_sha, *hotspot_args], root
        )
        rc2, _ = _run_subprocess([py, "scripts/check_time_period_hygiene.py", "--check-topic", "--base", base_sha], root)
        rc3, _ = _run_subprocess([py, "scripts/check_anti_false_negative.py", "--check-topic", "--base", base_sha], root)
        rc = rc1 or rc2 or rc3
        results.append(
            CheckResult(
                "verify_all_fast",
                "PASS" if rc == 0 else "FAIL",
                "Fast topic, time-period & anti-false-negative hygiene passed" if rc == 0 else f"Failed (exit {rc})",
            )
        )
    else:
        verify_all_rc, verify_all_out = _run_subprocess(
            [py, "scripts/verify_all.py", "--base", base_sha, *hotspot_args], root
        )
        results.append(
            CheckResult(
                "verify_all",
                "PASS" if verify_all_rc == 0 else "FAIL",
                "Full verify_all.py passed" if verify_all_rc == 0 else f"verify_all.py failed (exit {verify_all_rc})",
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

    # 5. Semantics architecture conformance & NormVerify read-only parity checks (on committed base..HEAD)
    if committed_sem:
        rc_conf, _ = _run_subprocess([py, "scripts/check_semantics_conformance.py", "--base", base_sha], root)
        results.append(
            CheckResult(
                "semantics_conformance",
                "PASS" if rc_conf == 0 else "FAIL",
                "check_semantics_conformance.py passed" if rc_conf == 0 else f"Failed (exit {rc_conf})",
            )
        )
    else:
        results.append(CheckResult("semantics_conformance", "SKIP", "No committed CnLaw/Semantics/*.lean changes"))

    committed_lean_sources = [
        p for p in changes["committed"]
        if p.endswith(".lean") and p.startswith(("CnLaw/", "CnLawNormVerify/"))
    ]
    if not committed_lean_sources:
        results.append(CheckResult("source_quote_fidelity", "SKIP", "No committed CnLaw/CnLawNormVerify .lean changes"))
    elif not fast and verify_all_rc == 0:
        results.append(
            CheckResult(
                "source_quote_fidelity",
                "PASS",
                "Verified via full verify_all.py checks stage (no newly introduced non-verbatim SourceText quotations)",
            )
        )
    else:
        prior_status, prior_items = (None, []) if fast else _parse_verify_all_source_quote_status(verify_all_out)
        if prior_status == "PASS":
            results.append(
                CheckResult(
                    "source_quote_fidelity",
                    "PASS",
                    "Verified via full verify_all.py checks stage (no newly introduced non-verbatim SourceText quotations)",
                )
            )
        elif prior_status == "FAIL":
            results.append(
                CheckResult(
                    "source_quote_fidelity",
                    "FAIL",
                    f"New non-verbatim quotation(s) or source resolution failure in verify_all.py (exit {verify_all_rc})",
                    prior_items,
                )
            )
        else:
            rc_sq, sq_out = _run_subprocess(
                [py, "scripts/verification/audit_source_quotes.py", "--check-topic", "--base", base_sha], root
            )
            sq_items = [
                ln[:220] for ln in sq_out.splitlines()
                if ln.startswith(("[new-quote-mismatch]", "[source-error]"))
            ]
            results.append(
                CheckResult(
                    "source_quote_fidelity",
                    "PASS" if rc_sq == 0 else "FAIL",
                    "No newly introduced non-verbatim SourceText quotations vs base corpus"
                    if rc_sq == 0
                    else f"New non-verbatim quotation(s) or source resolution failure (exit {rc_sq})",
                    sq_items[:12],
                )
            )

    if committed_nv_inputs:
        nv_rc = 0
        nv_diag_items: list[str] = []
        for flags in (
            ["--check", "--base", base_sha],
            ["--required-base", base_sha],
            ["--require-complete-base", base_sha],
        ):
            step_rc, _ = _run_subprocess([py, "scripts/build_norm_verify.py", *flags], root)
            nv_rc = nv_rc or step_rc
        rep_rc, rep_out = _run_subprocess(
            [py, "scripts/build_norm_verify.py", "--report", "--coverage-base", base_sha],
            root,
        )
        nv_diag_items = parse_norm_verify_report_diagnostics(rep_out)
        nv_rc = nv_rc or rep_rc or (1 if nv_diag_items else 0)
        results.append(
            CheckResult(
                "norm_verify",
                "PASS" if nv_rc == 0 else "FAIL",
                "NormVerify read-only & report diagnostic parity checks passed"
                if nv_rc == 0
                else f"Failed (exit {nv_rc}, {len(nv_diag_items)} report diagnostic(s))",
                nv_diag_items[:12],
            )
        )
    else:
        results.append(CheckResult("norm_verify", "SKIP", "No committed NormVerify input changes"))

    # 6. Human readability & optional PR draft cold-reader linter
    rc_hr, _ = _run_subprocess([py, "-m", "unittest", "scripts.tests.test_human_readability"], root)
    if pr_body_file is not None:
        pr_body_file = root / pr_body_file
        rc_draft, _ = _run_subprocess(
            [py, "-m", "scripts.tests.test_human_readability", "--check-draft", str(pr_body_file)],
            root,
        )
        rc_hr = rc_hr or rc_draft
        results.append(check_pr_body_file_count(root, base_sha, pr_body_file))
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


def collect_local_evolution_cues(root: Path, *, today: dt.date | None = None) -> list[str]:
    """Fast offline scan for local structural debt (e.g. expired transition manifests)."""
    current = today or dt.datetime.now(dt.timezone.utc).date()
    cues: list[str] = []
    ver_dir = root / "scripts" / "verification"
    if not ver_dir.is_dir():
        return cues
    for tf in sorted(ver_dir.glob("*_transition.json")):
        try:
            data = json.loads(tf.read_text(encoding="utf-8"))
            exp_raw = str(data.get("expires_on", "")).strip()
            if not exp_raw:
                continue
            exp_date = dt.date.fromisoformat(exp_raw)
            if current > exp_date:
                overdue = (current - exp_date).days
                rel = tf.relative_to(root).as_posix()
                cues.append(f"expired transition manifest `{rel}` ({overdue}d overdue, expires_on={exp_raw})")
        except (OSError, ValueError, TypeError):
            continue
    return cues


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
            print(item if r.name == "pr_body_file_count" and item.startswith(_RECEIPT) else f"         - {item}")

    local_cues = collect_local_evolution_cues(ROOT)
    if local_cues:
        print(
            f"\n[SELF-EVOLUTION] Local debt detected: {'; '.join(local_cues[:3])}. "
            "Open a separate small fix PR from origin/main (never mix into topic PRs) "
            "or run: python scripts/rsi_self_evolution.py --agent-queue"
        )
    else:
        print(
            "\n[SELF-EVOLUTION] Hit a script/doc/preflight bug during this PR? "
            "Never silently work around it — open a separate small fix PR from origin/main "
            "(or inspect: python scripts/rsi_self_evolution.py --agent-queue)"
        )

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
