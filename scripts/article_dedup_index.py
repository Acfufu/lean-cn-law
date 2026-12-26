#!/usr/bin/env python3
"""Cross-file (law_id, article) dedup index, test-routing guard, and anti-tautology scanner.

Pure-stdlib deterministic tooling implementing the core guards of Issue #3468:
  1. O(1) `(law_id, article)` index over `data/semantic_coverage/*.json` plus
     canonical-directory fragmentation summary per `law_id`.
  2. Cross-shard duplicate-module detection against `base_sha` coverage (flags
     registering an already-covered `(law_id, article)` in a different module
     without importing/extending an existing module).
  3. Test-routing guard flagging newly added `*Evidence.lean` or zero-definition
     (theorem-only) files under `CnLaw/Semantics/` so boundary/negation tests
     go to the dedicated semantic test directory instead of creating new
     production modules and mapping shards.
  4. Conservative static anti-tautology scan for newly added/modified
     `@[legal_model]` definitions whose signature is pure `FactStatus` arrows/
     products and whose body mechanically echoes inputs.

Usage:
  python scripts/article_dedup_index.py --lookup cn_03_013 137
  python scripts/article_dedup_index.py --check-topic --base origin/main
  python scripts/article_dedup_index.py --fragmentation-report
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from collections.abc import Sequence
import json
from pathlib import Path
import re
import subprocess
import sys
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

from generated_hotspots import collect_topic_git_paths  # noqa: E402
from sync_registry import strip_lean_comments_and_strings  # noqa: E402
from topic_base import TopicBaseError, read_base_file  # noqa: E402

_IMPORT_LINE_RE = re.compile(
    r"^\s*(?:(?:public|private|meta)\s+)*import\s+(?:all\s+)?([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\b",
    re.MULTILINE,
)
_MODEL_DEF_RE = re.compile(
    r"(?m)^\s*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|public|noncomputable|unsafe|partial)\s+)*"
    r"(?:def|abbrev|structure|inductive|class|opaque)\b"
)
_THEOREM_DECL_RE = re.compile(
    r"(?m)^\s*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|public|noncomputable|unsafe|partial)\s+)*"
    r"(?:theorem|lemma|example)\b"
)
_LEGAL_MODEL_ATTR_RE = re.compile(r"@\[[^\]]*\blegal_model\b[^\]]*\]")
_NEXT_TOP_DECL_RE = re.compile(
    r"\n(?:"
    r"@\["
    r"|(?:(?:private|protected|public|noncomputable|unsafe|partial)\s+)*"
    r"(?:def|abbrev|theorem|lemma|structure|inductive|class|opaque|example|attribute)\b"
    r"|end\b|section\b|namespace\b"
    r")"
)
_DEF_HEAD_RE = re.compile(
    r"(?:\s*@\[[^\]]*\])*\s*"
    r"(?:(?:private|protected|public|noncomputable|unsafe|partial)\s+)*"
    r"(def|abbrev)\s+([A-Za-z_][\w.]*)"
)
_IDENT_RE = re.compile(r"\b[A-Za-z_][A-Za-z0-9_']*\b")
_NONTRIVIAL_CONTROL_RE = re.compile(r"\b(?:if|match|decide|compare)\b|[≤≥<>+\-*/]")
_LEGAL_MODEL_WRAP_RE = re.compile(r"\b(?:CnLaw\.)?LegalModel\b\s*([\s\S]+)$")
_FACTSTATUS_COMBINATORS: frozenset[str] = frozenset(
    {"FactStatus", "Organization", "CnLaw", "and", "or", "not", "all", "any", "ofBool"}
)
_SEMANTIC_TESTS_DIR = "tests/semantics"


def _normalize_rel(path: str) -> str:
    return path.strip().replace("\\", "/")


def _module_directory(module: str) -> str:
    parts = [p for p in module.split(".") if p]
    if len(parts) > 1:
        return "/".join(parts[:-1])
    return module


def _theorem_namespace(module: str, theorem: str) -> str:
    if "." in theorem:
        return theorem.rsplit(".", 1)[0]
    return module


def _normalize_article_query(article: str) -> str:
    cleaned = article.strip()
    if cleaned.lower().startswith("art") and len(cleaned) > 3 and cleaned[3:4].isdigit():
        return cleaned[3:]
    m = re.fullmatch(r"第\s*(\d+(?:_\d+)?)\s*条", cleaned)
    if m:
        return m.group(1)
    return cleaned


def _index_rows(rows_by_shard: Sequence[tuple[str, list[Any]]]) -> dict[str, Any]:
    by_article: dict[tuple[str, str], list[dict[str, str]]] = defaultdict(list)
    by_law: dict[str, list[dict[str, str]]] = defaultdict(list)
    law_dirs: dict[str, Counter[str]] = defaultdict(Counter)
    law_modules: dict[str, set[str]] = defaultdict(set)
    law_shards: dict[str, set[str]] = defaultdict(set)
    law_articles: dict[str, set[str]] = defaultdict(set)

    for rel, rows in rows_by_shard:
        for row in rows:
            if not isinstance(row, dict):
                continue
            law_id = str(row.get("law_id", "")).strip()
            article = str(row.get("article", "")).strip()
            module = str(row.get("module", "")).strip()
            theorem = str(row.get("theorem", "")).strip()
            if not law_id or not article:
                continue
            entry = {
                "shard": rel,
                "module": module,
                "theorem": theorem,
                "namespace": _theorem_namespace(module, theorem),
            }
            by_article[(law_id, article)].append(entry)
            by_law[law_id].append({"article": article, **entry})
            if module:
                law_dirs[law_id][_module_directory(module)] += 1
                law_modules[law_id].add(module)
            law_shards[law_id].add(rel)
            law_articles[law_id].add(article)

    fragmentation: dict[str, dict[str, Any]] = {}
    for law_id in sorted(law_articles):
        dir_counts = law_dirs[law_id]
        sorted_dirs = sorted(dir_counts)
        canonical_dir = (
            min(dir_counts, key=lambda d: (-dir_counts[d], d))
            if dir_counts
            else ""
        )
        fragmentation[law_id] = {
            "law_id": law_id,
            "directories": sorted_dirs,
            "directory_count": len(sorted_dirs),
            "canonical_directory": canonical_dir,
            "modules": sorted(law_modules[law_id]),
            "module_count": len(law_modules[law_id]),
            "shards": sorted(law_shards[law_id]),
            "shard_count": len(law_shards[law_id]),
            "article_count": len(law_articles[law_id]),
            "fragmented": len(sorted_dirs) > 1,
        }

    return {
        "by_article": dict(by_article),
        "by_law": dict(by_law),
        "fragmentation": fragmentation,
    }


def build_article_index(root: Path = ROOT) -> dict[str, Any]:
    """Scan `data/semantic_coverage/*.json` into an O(1) `(law_id, article)` index + fragmentation summary."""
    cov_dir = root / "data" / "semantic_coverage"
    rows_by_shard: list[tuple[str, list[Any]]] = []
    if cov_dir.is_dir():
        for shard in sorted(cov_dir.glob("*.json")):
            rel = shard.relative_to(root).as_posix()
            try:
                payload = json.loads(shard.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                continue
            if isinstance(payload, list):
                rows_by_shard.append((rel, payload))
    return _index_rows(rows_by_shard)


def lookup_article(
    index: dict[str, Any],
    law_id: str,
    article: str | None = None,
) -> dict[str, Any]:
    """Look up all registered modules/shards for a `law_id` or `(law_id, article)` pair."""
    lid = law_id.strip()
    frag = index.get("fragmentation", {}).get(lid)
    if article is not None and str(article).strip():
        art_key = _normalize_article_query(str(article))
        entries = list(index.get("by_article", {}).get((lid, art_key), []))
        return {
            "law_id": lid,
            "article": art_key,
            "entries": entries,
            "modules": sorted({e["module"] for e in entries if e.get("module")}),
            "shards": sorted({e["shard"] for e in entries if e.get("shard")}),
            "fragmentation": frag,
        }
    law_entries = list(index.get("by_law", {}).get(lid, []))
    return {
        "law_id": lid,
        "article": None,
        "entries": law_entries,
        "modules": sorted({e["module"] for e in law_entries if e.get("module")}),
        "shards": sorted({e["shard"] for e in law_entries if e.get("shard")}),
        "fragmentation": frag,
    }


def _load_base_coverage_shards(root: Path, base_sha: str) -> list[tuple[str, list[Any]]] | None:
    """Read all `data/semantic_coverage/*.json` blobs at `base_sha` using a single git cat-file batch."""
    try:
        listing = subprocess.run(
            [
                "git",
                "--literal-pathspecs",
                "ls-tree",
                "-r",
                "-z",
                "--end-of-options",
                f"{base_sha}^{{commit}}",
                "--",
                "data/semantic_coverage",
            ],
            cwd=root,
            check=True,
            capture_output=True,
        ).stdout
    except (OSError, subprocess.SubprocessError):
        return None

    blob_specs: list[tuple[str, str]] = []
    for raw_entry in listing.split(b"\0"):
        if not raw_entry:
            continue
        meta, _, path_bytes = raw_entry.partition(b"\t")
        parts = meta.split()
        if len(parts) < 3 or parts[1] != b"blob":
            continue
        rel = path_bytes.decode("utf-8", errors="replace").replace("\\", "/")
        if rel.endswith(".json"):
            blob_specs.append((parts[2].decode("ascii"), rel))

    if not blob_specs:
        return []

    batch_input = "".join(f"{oid}\n" for oid, _ in blob_specs).encode("ascii")
    try:
        proc = subprocess.run(
            ["git", "cat-file", "--batch"],
            cwd=root,
            input=batch_input,
            check=True,
            capture_output=True,
        )
    except (OSError, subprocess.SubprocessError):
        return None

    raw = proc.stdout
    pos = 0
    rows_by_shard: list[tuple[str, list[Any]]] = []
    for _, rel in blob_specs:
        nl = raw.find(b"\n", pos)
        if nl == -1:
            break
        header = raw[pos:nl].decode("ascii", errors="replace").split()
        pos = nl + 1
        if len(header) < 3 or header[1] != "blob":
            continue
        size = int(header[2])
        content = raw[pos : pos + size]
        pos += size + 1  # trailing LF emitted by git cat-file --batch
        try:
            payload = json.loads(content.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            continue
        if isinstance(payload, list):
            rows_by_shard.append((rel, payload))
    return rows_by_shard


def _module_imports(root: Path, module: str) -> set[str]:
    if not module:
        return set()
    rel = Path(*module.split(".")).with_suffix(".lean")
    lean_path = root / rel
    if not lean_path.is_file():
        return set()
    text = strip_lean_comments_and_strings(lean_path.read_text(encoding="utf-8", errors="replace"))
    return set(_IMPORT_LINE_RE.findall(text))


def find_duplicate_article_registrations(
    root: Path,
    base_sha: str | None,
    changed_paths: Sequence[str],
) -> list[dict[str, Any]]:
    """Flag changed coverage shards registering `(law_id, article)` in a different non-importing module."""
    changed_cov = sorted(
        {
            _normalize_rel(p)
            for p in changed_paths
            if _normalize_rel(p).startswith("data/semantic_coverage/")
            and _normalize_rel(p).endswith(".json")
            and (root / _normalize_rel(p)).is_file()
        }
    )
    if not changed_cov:
        return []

    base_rows = _load_base_coverage_shards(root, base_sha) if base_sha else None
    if base_rows is not None:
        base_index = _index_rows(base_rows)
    else:
        # Offline/non-git fallback (e.g. unit-test temp directories): compare against other shards on disk.
        cov_dir = root / "data" / "semantic_coverage"
        other_rows: list[tuple[str, list[Any]]] = []
        changed_set = set(changed_cov)
        if cov_dir.is_dir():
            for shard in sorted(cov_dir.glob("*.json")):
                rel = shard.relative_to(root).as_posix()
                if rel in changed_set:
                    continue
                try:
                    payload = json.loads(shard.read_text(encoding="utf-8"))
                except (OSError, json.JSONDecodeError):
                    continue
                if isinstance(payload, list):
                    other_rows.append((rel, payload))
        base_index = _index_rows(other_rows)

    base_by_article: dict[tuple[str, str], list[dict[str, str]]] = base_index["by_article"]
    import_cache: dict[str, set[str]] = {}
    findings: list[dict[str, Any]] = []
    seen_keys: set[tuple[str, str, str, str]] = set()

    for rel in changed_cov:
        try:
            rows = json.loads((root / rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(rows, list):
            continue
        for row in rows:
            if not isinstance(row, dict):
                continue
            law_id = str(row.get("law_id", "")).strip()
            article = str(row.get("article", "")).strip()
            module = str(row.get("module", "")).strip()
            if not law_id or not article or not module:
                continue
            existing = base_by_article.get((law_id, article))
            if not existing:
                continue
            existing_modules = {e["module"] for e in existing if e.get("module")}
            existing_shards = sorted({e["shard"] for e in existing if e.get("shard")})
            if module in existing_modules:
                # Same module evolving in place: allowed.
                continue
            if module not in import_cache:
                import_cache[module] = _module_imports(root, module)
            if import_cache[module] & existing_modules:
                # New module explicitly imports/extends an existing module for this article: allowed.
                continue
            dedup_key = (rel, law_id, article, module)
            if dedup_key in seen_keys:
                continue
            seen_keys.add(dedup_key)
            sorted_existing_mods = sorted(existing_modules)
            findings.append(
                {
                    "shard": rel,
                    "law_id": law_id,
                    "article": article,
                    "module": module,
                    "existing_modules": sorted_existing_mods,
                    "existing_shards": existing_shards,
                    "message": (
                        f"{rel}: registers ({law_id}#{article}) in new module `{module}`, "
                        f"which duplicates already-covered module(s) {sorted_existing_mods} "
                        f"(in {existing_shards[:2]}) without importing/extending them; "
                        "consolidate into the existing module or explicitly import it."
                    ),
                }
            )

    findings.sort(key=lambda item: (item["shard"], item["law_id"], item["article"], item["module"]))
    return findings


def find_new_fragmented_law_directories(
    root: Path,
    base_sha: str | None,
    changed_paths: Sequence[str],
) -> list[dict[str, Any]]:
    """One-way ratchet blocking newly invented `CnLaw/Semantics/<Dept>/<NewDir>` folders for an already-indexed law."""
    changed_cov = sorted(
        {
            _normalize_rel(p)
            for p in changed_paths
            if _normalize_rel(p).startswith("data/semantic_coverage/")
            and _normalize_rel(p).endswith(".json")
            and (root / _normalize_rel(p)).is_file()
        }
    )
    if not changed_cov:
        return []

    base_rows = _load_base_coverage_shards(root, base_sha) if base_sha else None
    if base_rows is not None:
        base_index = _index_rows(base_rows)
    else:
        cov_dir = root / "data" / "semantic_coverage"
        other_rows: list[tuple[str, list[Any]]] = []
        changed_set = set(changed_cov)
        if cov_dir.is_dir():
            for shard in sorted(cov_dir.glob("*.json")):
                rel = shard.relative_to(root).as_posix()
                if rel in changed_set:
                    continue
                try:
                    payload = json.loads(shard.read_text(encoding="utf-8"))
                except (OSError, json.JSONDecodeError):
                    continue
                if isinstance(payload, list):
                    other_rows.append((rel, payload))
        base_index = _index_rows(other_rows)

    base_frag = base_index["fragmentation"]
    findings: list[dict[str, Any]] = []
    seen: set[tuple[str, str, str]] = set()

    for rel in changed_cov:
        try:
            rows = json.loads((root / rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(rows, list):
            continue
        for row in rows:
            if not isinstance(row, dict):
                continue
            law_id = str(row.get("law_id", "")).strip()
            module = str(row.get("module", "")).strip()
            if not law_id or not module:
                continue
            if not module.startswith("CnLaw.Semantics.") or module.startswith("CnLaw.Semantics.Shared."):
                continue
            info = base_frag.get(law_id)
            if not info:
                continue
            existing_sem_dirs = [
                d for d in info.get("directories", [])
                if d.startswith("CnLaw/Semantics/") and not d.startswith("CnLaw/Semantics/Shared")
            ]
            if not existing_sem_dirs:
                continue
            mod_dir = _module_directory(module)
            if mod_dir in existing_sem_dirs:
                continue
            key = (rel, law_id, mod_dir)
            if key in seen:
                continue
            seen.add(key)
            canonical = info.get("canonical_directory", existing_sem_dirs[0])
            if not canonical.startswith("CnLaw/Semantics/") or canonical.startswith("CnLaw/Semantics/Shared"):
                canonical = existing_sem_dirs[0]
            findings.append(
                {
                    "shard": rel,
                    "law_id": law_id,
                    "module": module,
                    "directory": mod_dir,
                    "canonical_directory": canonical,
                    "existing_directories": existing_sem_dirs,
                    "message": (
                        f"{rel}: law `{law_id}` already has canonical directory `{canonical}` "
                        f"(existing: {existing_sem_dirs[:3]}); do not create a new fragmented directory "
                        f"`{mod_dir}` for `{module}`. Place the module inside `{canonical}` instead."
                    ),
                }
            )

    findings.sort(key=lambda item: (item["shard"], item["law_id"], item["directory"]))
    return findings


def _existed_in_base(root: Path, base_sha: str | None, rel: str) -> bool:
    if not base_sha:
        return False
    try:
        return read_base_file(root, base_sha, rel) is not None
    except TopicBaseError:
        return False


def find_evidence_only_semantics_modules(
    root: Path,
    changed_paths: Sequence[str],
    *,
    base_sha: str | None = None,
) -> list[dict[str, Any]]:
    """Flag newly added `*Evidence.lean` or zero-definition theorem-only files under `CnLaw/Semantics/`."""
    findings: list[dict[str, Any]] = []
    for raw_rel in sorted({_normalize_rel(p) for p in changed_paths}):
        if not (raw_rel.startswith("CnLaw/Semantics/") and raw_rel.endswith(".lean")):
            continue
        target = root / raw_rel
        if not target.is_file():
            continue
        # Only flag newly added modules when base_sha confirms the file already existed on base.
        if _existed_in_base(root, base_sha, raw_rel):
            continue

        is_evidence_name = Path(raw_rel).name.endswith("Evidence.lean")
        text = target.read_text(encoding="utf-8", errors="replace")
        cleaned = strip_lean_comments_and_strings(text)
        has_model_def = bool(_MODEL_DEF_RE.search(cleaned))
        has_theorem = bool(_THEOREM_DECL_RE.search(cleaned))
        is_zero_def_theorem_only = (not has_model_def) and has_theorem

        if not (is_evidence_name or is_zero_def_theorem_only):
            continue

        reasons: list[str] = []
        if is_evidence_name:
            reasons.append("filename ends with `*Evidence.lean`")
        if is_zero_def_theorem_only:
            reasons.append("zero model definitions (theorem-only: no def/structure/inductive)")
        reason_text = " and ".join(reasons)
        findings.append(
            {
                "path": raw_rel,
                "is_evidence_name": is_evidence_name,
                "is_zero_def": is_zero_def_theorem_only,
                "message": (
                    f"{raw_rel}: newly added production module under CnLaw/Semantics/ ({reason_text}); "
                    f"place boundary/negation tests under `{_SEMANTIC_TESTS_DIR}` (or keep proofs inside "
                    "the primary model module) instead of creating standalone `*Evidence.lean` modules and mapping shards."
                ),
            }
        )
    return findings


def _split_top_level(text: str, sep: str) -> list[str]:
    parts: list[str] = []
    depth = 0
    start = 0
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch in "([{⟨":
            depth += 1
        elif ch in ")]}⟩":
            depth = max(0, depth - 1)
        elif depth == 0 and text.startswith(sep, i):
            parts.append(text[start:i])
            i += len(sep)
            start = i
            continue
        i += 1
    parts.append(text[start:])
    return parts


def _find_top_level(text: str, token: str) -> int:
    depth = 0
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch in "([{⟨":
            depth += 1
        elif ch in ")]}⟩":
            depth = max(0, depth - 1)
        elif depth == 0 and text.startswith(token, i):
            return i
        i += 1
    return -1


def _strip_outer_parens(expr: str) -> str:
    s = expr.strip()
    while len(s) >= 2 and s[0] == "(" and s[-1] == ")":
        depth = 0
        wraps_all = True
        for i, ch in enumerate(s):
            if ch in "([{⟨":
                depth += 1
            elif ch in ")]}⟩":
                depth -= 1
                if depth == 0 and i < len(s) - 1:
                    wraps_all = False
                    break
        if wraps_all and depth == 0:
            s = s[1:-1].strip()
        else:
            break
    return s


def _is_pure_factstatus_type(type_expr: str) -> tuple[bool, bool]:
    """Return (is_pure_factstatus_only, has_product) for a Lean type expression."""
    cleaned = type_expr.strip()
    if "FactStatus" not in cleaned:
        return False, False
    # Strip named binder prefixes inside parens like `(a b : FactStatus)` -> `FactStatus`.
    def _strip_binder_names(m: re.Match[str]) -> str:
        inner = m.group(1)
        if ":" in inner:
            _, rhs = inner.split(":", 1)
            return f"({rhs})"
        return m.group(0)

    normalized = re.sub(r"\(([^()]+)\)", _strip_binder_names, cleaned)
    has_product = ("×" in normalized) or bool(re.search(r"\bProd\b", normalized))
    rem = re.sub(r"\b(?:CnLaw\.)?(?:Organization\.)?FactStatus\b", "", normalized)
    rem = re.sub(r"\bProd\b", "", rem)
    rem = re.sub(r"->|[→×(),\s]", "", rem)
    return (rem == ""), has_product


def _parse_signature(sig: str) -> tuple[bool, bool, list[str]]:
    """Parse a `@[legal_model]` signature into (is_pure_factstatus, is_tuple_return, binder_params)."""
    colon_idx = _find_top_level(sig, ":")
    if colon_idx == -1:
        return False, False, []
    binders_str = sig[:colon_idx].strip()
    ret_str = sig[colon_idx + 1 :].strip()

    params: list[str] = []
    binder_types: list[str] = []
    if binders_str:
        # Parse explicit `(a b : T)` / `{a : T}` binder groups.
        for m in re.finditer(r"[\({]([^(){}]+)[\)}]", binders_str):
            inner = m.group(1)
            if ":" not in inner:
                return False, False, []
            names_part, ty_part = inner.split(":", 1)
            params.extend(_IDENT_RE.findall(names_part))
            binder_types.append(ty_part.strip())
        # Reject unannotated or unsupported binder forms conservatively.
        leftover = re.sub(r"[\({][^(){}]+[\)}]", "", binders_str).strip()
        if leftover:
            return False, False, []

    lm_match = _LEGAL_MODEL_WRAP_RE.match(ret_str)
    if lm_match:
        ret_type = _strip_outer_parens(lm_match.group(1))
    else:
        ret_type = _strip_outer_parens(ret_str)

    all_types = binder_types + [ret_type]
    if not all_types:
        return False, False, []

    any_prod = False
    for ty in all_types:
        pure, has_prod = _is_pure_factstatus_type(ty)
        if not pure:
            return False, False, []
        any_prod = any_prod or has_prod

    # Check whether the final return type (after final top-level arrow) is a product.
    arrows = _split_top_level(ret_type.replace("->", "→"), "→")
    final_ret = arrows[-1] if arrows else ret_type
    final_is_prod = ("×" in final_ret) or bool(re.search(r"\bProd\b", final_ret))
    return True, (final_is_prod or any_prod), params


def _extract_expected_expr(body: str, is_legal_model: bool) -> str:
    expr = _strip_outer_parens(body)
    if not is_legal_model:
        return expr

    # Case 1: record literal `{ ..., expected := <expr> }`
    exp_m = re.search(r"\bexpected\s*:=", expr)
    if exp_m:
        tail = expr[exp_m.end() :].strip()
        # Trim trailing closing brace of enclosing struct literal.
        depth = 0
        for i, ch in enumerate(tail):
            if ch in "([{⟨":
                depth += 1
            elif ch in ")]}⟩":
                if depth == 0:
                    return tail[:i].strip()
                depth -= 1
        return tail

    # Case 2: anonymous constructor `⟨reading, expected⟩`
    if expr.startswith("⟨") and expr.endswith("⟩"):
        inner = expr[1:-1]
        parts = _split_top_level(inner, ",")
        if len(parts) >= 2:
            return parts[-1].strip()

    # Case 3: helper call such as `LegalModel.literal ... (fun ... => ...)`
    fun_idx = expr.rfind("fun ")
    if fun_idx != -1:
        candidate = expr[fun_idx:]
        # Trim trailing unmatched closing parens/brackets from outer call arguments.
        depth = 0
        end_idx = len(candidate)
        for i, ch in enumerate(candidate):
            if ch in "([{⟨":
                depth += 1
            elif ch in ")]}⟩":
                if depth == 0:
                    end_idx = i
                    break
                depth -= 1
        return candidate[:end_idx].strip()

    return expr


def _unwrap_lambdas_and_lets(expr: str, initial_params: list[str]) -> tuple[list[str], set[str], str] | None:
    """Peel leading `fun ... =>` and pure FactStatus `let` bindings; return (params, allowed_vars, core_expr)."""
    params = list(initial_params)
    cur = _strip_outer_parens(expr)

    while True:
        m = re.match(r"^fun\s+([\s\S]+?)\s*=>\s*([\s\S]+)$", cur)
        if not m:
            break
        raw_binders = m.group(1)
        # Handle both `fun a b =>` and `fun (a b : FactStatus) =>`
        cleaned_binders = re.sub(r":[^)]+", "", raw_binders)
        params.extend(_IDENT_RE.findall(cleaned_binders))
        cur = _strip_outer_parens(m.group(2))

    allowed_vars = set(params)
    # Peel leading simple `let x := rhs` bindings whose rhs uses only FactStatus combinators.
    while cur.startswith("let "):
        m = re.match(r"^let\s+([A-Za-z_][A-Za-z0-9_']*)\s*(?::[^:=]+)?\s*:=\s*", cur)
        if not m:
            break
        var_name = m.group(1)
        rest = cur[m.end() :]
        nl = rest.find("\n")
        semi = _find_top_level(rest, ";")
        in_m = re.search(r"\bin\b", rest)
        in_pos = in_m.start() if in_m else -1
        candidates = [(pos, skip) for pos, skip in ((nl, 1), (semi, 1), (in_pos, 2)) if pos != -1]
        if not candidates:
            break
        cut, skip = min(candidates, key=lambda pair: pair[0])
        rhs = rest[:cut].strip()
        if _NONTRIVIAL_CONTROL_RE.search(rhs) or not _is_pure_factstatus_combinator_expr(rhs, allowed_vars):
            return None
        allowed_vars.add(var_name)
        cur = _strip_outer_parens(rest[cut + skip :])

    return params, allowed_vars, cur


def _is_pure_factstatus_combinator_expr(expr: str, allowed_vars: set[str]) -> bool:
    if _NONTRIVIAL_CONTROL_RE.search(expr):
        return False
    tokens = _IDENT_RE.findall(expr)
    if not tokens:
        return False
    allowed = allowed_vars | _FACTSTATUS_COMBINATORS
    return all(tok in allowed for tok in tokens)


def _extract_tuple_components(expr: str) -> list[str] | None:
    s = expr.strip()
    if len(s) >= 2 and ((s[0] == "⟨" and s[-1] == "⟩") or (s[0] == "(" and s[-1] == ")")):
        # Ensure opening delimiter matches the final closing delimiter.
        close_map = {"⟨": "⟩", "(": ")"}
        target_close = close_map[s[0]]
        depth = 0
        for i, ch in enumerate(s):
            if ch in "([{⟨":
                depth += 1
            elif ch in ")]}⟩":
                depth -= 1
                if depth == 0:
                    if i != len(s) - 1 or ch != target_close:
                        return None
                    break
        parts = [p.strip() for p in _split_top_level(s[1:-1], ",")]
        if len(parts) >= 2 and all(parts):
            return parts
    return None


def _scan_tautologies_in_text(raw_rel: str, raw_text: str) -> tuple[int, list[dict[str, Any]]]:
    if "legal_model" not in raw_text or "FactStatus" not in raw_text:
        return 0, []
    cleaned = strip_lean_comments_and_strings(raw_text.replace("\r\n", "\n"))
    total_lm_defs = 0
    file_findings: list[dict[str, Any]] = []
    for attr_m in _LEGAL_MODEL_ATTR_RE.finditer(cleaned):
        tail = cleaned[attr_m.end() :]
        dm = _DEF_HEAD_RE.match(tail)
        if not dm:
            continue
        total_lm_defs += 1
        decl_name = dm.group(2)
        start_abs = attr_m.end() + dm.end()
        next_m = _NEXT_TOP_DECL_RE.search(cleaned, start_abs)
        end_abs = next_m.start() if next_m else len(cleaned)
        decl_tail = cleaned[start_abs:end_abs]

        assign_idx = _find_top_level(decl_tail, ":=")
        if assign_idx == -1:
            continue
        sig = decl_tail[:assign_idx].strip()
        body = decl_tail[assign_idx + 2 :].strip()

        is_pure_fs, is_tuple_return, binder_params = _parse_signature(sig)
        if not is_pure_fs:
            continue

        is_lm = bool(_LEGAL_MODEL_WRAP_RE.search(sig))
        expected_expr = _extract_expected_expr(body, is_lm)
        unwrapped = _unwrap_lambdas_and_lets(expected_expr, binder_params)
        if unwrapped is None:
            continue
        params, allowed_vars, core_expr = unwrapped
        if not core_expr or _NONTRIVIAL_CONTROL_RE.search(core_expr):
            continue

        param_set = set(params)
        kind: str | None = None
        reason: str = ""

        # Pattern 1: direct identity / projection echo (`fun x => x`, `fun a b => a`, `id`).
        stripped_core = _strip_outer_parens(core_expr)
        if stripped_core in param_set or stripped_core == "id":
            kind = "identity_echo"
            reason = f"body `{stripped_core}` mechanically echoes a raw FactStatus input"
        # Pattern 2: pure FactStatus tuple/product mechanically echoing inputs (`⟨a.and b, a, b, a.or b⟩`).
        elif is_tuple_return:
            components = _extract_tuple_components(core_expr)
            if components and all(_is_pure_factstatus_combinator_expr(c, allowed_vars) for c in components):
                echoed = [_strip_outer_parens(c) for c in components if _strip_outer_parens(c) in param_set]
                if echoed:
                    kind = "tuple_echo"
                    reason = (
                        f"pure FactStatus tuple `{core_expr[:90]}` mechanically echoes raw input(s) "
                        f"{sorted(set(echoed))} without domain types or conditional gating"
                    )

        if kind is not None:
            line = cleaned.count("\n", 0, attr_m.start()) + 1
            file_findings.append(
                {
                    "path": raw_rel,
                    "line": line,
                    "declaration": decl_name,
                    "kind": kind,
                    "blocking": kind == "tuple_echo",
                    "message": (
                        f"{raw_rel}:{line} (`{decl_name}`): suspected trivial FactStatus tautology "
                        f"({reason}); model concrete statutory thresholds, dates, structures, or "
                        "branching conditions instead of echoing opaque FactStatus inputs."
                    ),
                }
            )
    return total_lm_defs, file_findings


def find_trivial_tautology_models(
    root: Path,
    changed_paths: Sequence[str],
    *,
    base_sha: str | None = None,
) -> list[dict[str, Any]]:
    """Conservatively detect pure `FactStatus`-only echo/tuple tautologies with one-way ratchet against base.

    Marks `tuple_echo` (`⟨a.and b, a, b, a.or b⟩`) and newly added files where >= 50% of
    `@[legal_model]` defs are trivial echoes as `blocking=True` (CI FAIL); isolated single
    identity helpers inside rich multi-rule files remain `blocking=False` (advisory WARN).
    """
    findings: list[dict[str, Any]] = []
    for raw_rel in sorted({_normalize_rel(p) for p in changed_paths}):
        if not (raw_rel.startswith("CnLaw/Semantics/") and raw_rel.endswith(".lean")):
            continue
        target = root / raw_rel
        if not target.is_file():
            continue
        raw_text = target.read_text(encoding="utf-8", errors="replace")
        total_lm_defs, file_findings = _scan_tautologies_in_text(raw_rel, raw_text)
        if not file_findings:
            continue

        base_text: str | None = None
        if base_sha:
            try:
                base_text = read_base_file(root, base_sha, raw_rel)
            except TopicBaseError:
                base_text = None

        if base_text is not None:
            _, base_findings = _scan_tautologies_in_text(raw_rel, base_text)
            base_decls = {(f["declaration"], f["kind"]) for f in base_findings}
            file_findings = [
                f for f in file_findings if (f["declaration"], f["kind"]) not in base_decls
            ]
        else:
            if total_lm_defs > 0 and len(file_findings) * 2 >= total_lm_defs:
                for f in file_findings:
                    f["blocking"] = True

        findings.extend(file_findings)

    return findings


def _collect_topic_changed_paths(root: Path, base_sha: str) -> list[str]:
    return collect_topic_git_paths(root, base_sha)["all"]


def _resolve_base_sha(root: Path, base: str) -> str:
    return subprocess.check_output(
        ["git", "rev-parse", "--verify", "--end-of-options", f"{base}^{{commit}}"],
        cwd=root,
        text=True,
    ).strip()


def run_topic_checks(
    root: Path,
    base_sha: str | None,
    changed_paths: Sequence[str],
) -> dict[str, list[dict[str, Any]]]:
    """Run all Issue #3468 semantic dedup, directory ratchet, test-routing, and anti-tautology checks."""
    return {
        "duplicate_articles": find_duplicate_article_registrations(root, base_sha, changed_paths),
        "evidence_only_modules": find_evidence_only_semantics_modules(
            root, changed_paths, base_sha=base_sha
        ),
        "new_fragmented_directories": find_new_fragmented_law_directories(root, base_sha, changed_paths),
        "trivial_tautologies": find_trivial_tautology_models(root, changed_paths, base_sha=base_sha),
    }


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--lookup",
        nargs="+",
        metavar=("LAW_ID", "ARTICLE"),
        help="Look up existing modules/shards for LAW_ID [ARTICLE], e.g. --lookup cn_03_013 137",
    )
    parser.add_argument(
        "--check-topic",
        action="store_true",
        help="Check changed files against base for duplicate modules, fragmented dirs, *Evidence.lean, and tautologies",
    )
    parser.add_argument(
        "--base",
        default=None,
        help="Comparison Git commit or ref for --check-topic (when omitted, topic diff check exits 0)",
    )
    parser.add_argument(
        "--fragmentation-report",
        action="store_true",
        help="Print canonical-directory fragmentation summary per law_id",
    )
    parser.add_argument("--top", type=int, default=20, help="Max fragmented laws to show (default: 20)")
    parser.add_argument("--with-followups", action="store_true", help="With --lookup, also fetch pending durable follow-ups from agent-queue")
    parser.add_argument("--followups-file", type=Path, default=None, help="With --lookup, read durable follow-ups from a local JSON file")
    parser.add_argument("--strict", action="store_true", help="Also exit non-zero on non-blocking tautology warnings")
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON output")
    args = parser.parse_args(argv)

    modes = sum(bool(x) for x in (args.lookup, args.check_topic, args.fragmentation_report))
    if modes != 1:
        parser.error("Specify exactly one of --lookup, --check-topic, or --fragmentation-report")

    if args.lookup:
        if len(args.lookup) > 2:
            parser.error("--lookup accepts at most two arguments: LAW_ID [ARTICLE]")
        law_id = args.lookup[0]
        article = args.lookup[1] if len(args.lookup) == 2 else None
        index = build_article_index(ROOT)
        result = lookup_article(index, law_id, article)
        known_leads: list[dict[str, Any]] = []
        try:
            import check_anti_false_negative as afn  # noqa: PLC0415

            known_leads = afn.lookup_known_defect_leads(ROOT, result["law_id"], result.get("article"))
            if known_leads:
                result["known_defect_leads"] = known_leads
        except Exception:
            known_leads = []
        pending_fups: list[dict] = []
        if args.followups_file is not None or args.with_followups:
            import rsi_self_evolution as rse  # noqa: PLC0415

            items = (
                rse.load_followups_file(args.followups_file)
                if args.followups_file is not None
                else rse.fetch_cached_followups()
            )
            pending_fups = rse.lookup_open_law_followups(items, result["law_id"], result.get("article"))
            if pending_fups:
                result["pending_followups"] = pending_fups
        if args.json:
            print(json.dumps(result, ensure_ascii=False, indent=2))
        else:
            label = f"{result['law_id']}#{result['article']}" if result["article"] else result["law_id"]
            print(f"Lookup {label}: {len(result['entries'])} registration(s) across {len(result['modules'])} module(s)")
            for mod in result["modules"]:
                shards = sorted({e["shard"] for e in result["entries"] if e["module"] == mod})
                print(f"  - {mod} ({', '.join(shards)})")
            frag = result.get("fragmentation")
            if frag:
                print(
                    f"  Canonical directory: {frag['canonical_directory']} "
                    f"({frag['directory_count']} dir(s), {frag['module_count']} module(s), {frag['article_count']} article(s))"
                )
            if known_leads:
                print(f"  Known defect-ledger leads ({len(known_leads)}) — verify model does not erase these boundaries:")
                for lead in known_leads[:8]:
                    print(f"    - [{lead['id']}] {lead['citation_zh']}: {lead['title_zh']}")
            if pending_fups:
                print(f"  Pending durable follow-ups ({len(pending_fups)}):")
                for fup in pending_fups[:8]:
                    print(f"    - [{fup['id']}] {fup['target']}: {fup['goal']} (acceptance: {fup['acceptance']})")
        return 0

    if args.fragmentation_report:
        index = build_article_index(ROOT)
        frags = [
            info
            for info in index["fragmentation"].values()
            if info["fragmented"]
        ]
        frags.sort(key=lambda x: (-x["directory_count"], -x["module_count"], x["law_id"]))
        payload = {
            "total_laws_indexed": len(index["fragmentation"]),
            "fragmented_laws": len(frags),
            "top": frags[: max(0, args.top)],
        }
        if args.json:
            print(json.dumps(payload, ensure_ascii=False, indent=2))
        else:
            print(
                f"Fragmentation report: {payload['fragmented_laws']} / {payload['total_laws_indexed']} "
                "laws span >1 module directory"
            )
            for item in payload["top"]:
                print(
                    f"  - {item['law_id']}: {item['directory_count']} dirs / {item['module_count']} modules "
                    f"(canonical: {item['canonical_directory']})"
                )
        return 0

    if not args.base:
        if args.json:
            print(json.dumps({"skipped": True, "reason": "no --base specified"}, ensure_ascii=False))
        else:
            print("article_dedup_index: no --base specified; skipping topic diff check.")
        return 0

    base_sha = _resolve_base_sha(ROOT, args.base)
    changed_paths = _collect_topic_changed_paths(ROOT, base_sha)
    report = run_topic_checks(ROOT, base_sha, changed_paths)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        for category, items in report.items():
            print(f"{category}: {len(items)}")
            for item in items:
                print(f"  - {item['message']}")
    blocking_tautologies = [item for item in report["trivial_tautologies"] if item.get("blocking")]
    has_fail = bool(
        report["duplicate_articles"]
        or report["evidence_only_modules"]
        or report["new_fragmented_directories"]
        or blocking_tautologies
    )
    if args.strict and report["trivial_tautologies"]:
        has_fail = True
    return 1 if has_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())
