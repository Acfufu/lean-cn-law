#!/usr/bin/env python3
"""Fast offline NormVerify readiness & extraction-gap triage scanner across 300 PRC national laws.

Pure-Python (<2s across all 300 national statutes, zero `lake` invocation) CLI that inspects:
  1. `reports/national_300_skeleton_index.json` & `CnLawNational/S/` (live articles, paragraphs, item `childPaths`)
  2. `CnLawNational/N/` (compiled Layer-2 Hohfeldian `Item`/`Norm` records, quotes, and structured fields)
  3. `corpus/manifest.json`, `corpus/**/sources.json`, `corpus/national/*/source.json`, and
     `scripts/norm_verify_registrations.json` (+ optional `scripts/norm_verify_registrations/*.json` shards)
     with fail-closed SHA-256 verification
  4. `reports/norm_verify_article_conclusions.json` (current `complete` / `partial` / `sourceUnavailable` verdicts)
  5. `CnLaw/Semantics/**/*.lean` & `data/semantic_coverage/*.json` (migrated `@[legal_model]` vs legacy unmigrated modules)

Usage:
  python scripts/normverify_triage.py [--summary] [--json]
  python scripts/normverify_triage.py --high-yield [--department <Dept>] [--top N] [--json]
  python scripts/normverify_triage.py --law-id <cn_XX_YYY> [--articles START END] [--json]
  python scripts/normverify_triage.py --unmigrated-semantics [--department <Dept>] [--top N] [--json]
  python scripts/normverify_triage.py --unregistered-ready [--department <Dept>] [--top N] [--json]
  python scripts/normverify_triage.py --deepen-registered [--department <Dept>] [--top N] [--json]
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import hashlib
import inspect
import json
from pathlib import Path
import re
import sys
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS_DIR = Path(__file__).resolve().parent
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

import corpus_checksums  # noqa: E402
from generation import build_norm_verify as bnv  # noqa: E402
import parsers  # noqa: E402
from semantic_mutation_check import mask_lean_source  # noqa: E402
import statute_catalog  # noqa: E402
import sync_registry  # noqa: E402
from verification.verify import strip_lean_comments_and_strings  # noqa: E402

NON_MATERIAL_CHARS = frozenset("，。；：、！？（）,.!?;:")
CLAUSE_SEGMENT_SPLIT_RE = re.compile(r"[；;。！？!?\n，,]+")

FAST_SEC_RE = re.compile(
    r'^def (?P<sname>s_\w+) : Sec := ⟨"(?P<law>cn_\d+_\d+)#(?:art(?P<art>\d+(?:_\d+)?)|(?P<body>body))", '
    r'"(?P=law)", \d+, \.(?P<status>\w+), \[(?P<subs>[^\]]*)\], \[[^\]]*\], "(?P<src>[^"]*)", \d+, [^,]+, \[(?P<cpaths>.*)\]⟩[ \t]*(?:--[^\r\n]*)?\r?$',
    re.MULTILINE,
)
SUB_INFORCE_RE = re.compile(r'\("(\d+)",\s*\.inForce\)')
CPATH_RE = re.compile(r"\[(\d+(?:,\s*\d+)+)\]")

_STR_LIT = r'"(?:[^"\\]|\\.)*"'
_STR_LIST = rf"\[(?:{_STR_LIT}(?:,\s*{_STR_LIT})*)?\]"
FAST_ITEM_RE = re.compile(
    r'^def i_\d+ : Item := ⟨⟨[A-Za-z0-9_.]+\.(?P<sname>s_\w+), "(?P<path>[^"]+)", (?:some \d+|none)⟩, '
    r"\[(?P<rules>.*)\], (?P<read>true|false)⟩[ \t]*\r?$",
    re.MULTILINE,
)
FAST_NORM_RE = re.compile(
    rf"⟨\.(?P<kind>\w+),\s*(?P<who>{_STR_LIT}),\s*(?P<what>{_STR_LIT}),\s*"
    rf"(?P<cond>{_STR_LIST}),\s*(?P<exc>{_STR_LIST}),\s*"
    rf"(?P<when>{_STR_LIT}),\s*(?P<amt>{_STR_LIT}),\s*(?P<scope>{_STR_LIT}),\s*"
    rf"\[[^\]]*\],\s*(?P<quote>{_STR_LIT})⟩"
)
LIST_STR_RE = re.compile(_STR_LIT)

LEGAL_MODEL_ATTR_RE = re.compile(
    r"(?:@\[[^\]]*\blegal_(?:versioned_)?model\b[^\]]*\]|"
    r"\battribute\s*\[[^\]]*\blegal_(?:versioned_)?model\b[^\]]*\])"
)
NORM_PROJECTION_ATTR_RE = re.compile(
    r"(?:@\[[^\]]*\bnorm_projection\b[^\]]*\]|"
    r"\battribute\s*\[[^\]]*\bnorm_projection\b[^\]]*\])"
)
SUPPORT_LEGAL_ATTR_RE = re.compile(
    r"(?:@\[[^\]]*\b(?:legal_auxiliary|legal_edition_family|legal_organization|"
    r"legal_organization_use|legal_organization_distinction|legal_validity_event|"
    r"legal_provision_change|legal_source|edition_selection)\b[^\]]*\]|"
    r"\battribute\s*\[[^\]]*\b(?:legal_auxiliary|legal_edition_family|legal_organization|"
    r"legal_organization_use|legal_organization_distinction|legal_validity_event|"
    r"legal_provision_change|legal_source|edition_selection)\b[^\]]*\])"
)
ENUM_MAPPING_TOKEN_RE = re.compile(r"\bEnumerationMapping\b")
EDITION_FAMILY_DEF_RE = re.compile(
    r"@\[[^\]]*\blegal_edition_family\b[^\]]*\]\s*def\s+([A-Za-z_][A-Za-z0-9_']*)\b([\s\S]{0,1200}?)(?=\n(?:@\[|def |theorem |example |inductive |structure |end )|\Z)"
)
REGISTERED_PROVISION_RE = re.compile(
    r'\.registered\s+"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>[^"]*)"\s*,\s*'
    r"(?:\.ordinary\s+(?P<ord>\d+)|\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)|"
    r"(?:ArticleId\.)?body\b|(?P<plain>\d+))"
)
IN_EDITION_PROVISION_RE = re.compile(
    r'\binEdition\s*⟨\s*"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>[^"]*)"\s*⟩\s*'
    r"(?:\(\s*\.ordinary\s+(?P<ord>\d+)\s*\)|\.ordinary\s+(?P<ord2>\d+)|"
    r"\(\s*\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)\s*\)|\.inserted\s+(?P<ins_b2>\d+)\s+(?P<ins_s2>\d+)|"
    r"\(\s*(?:ArticleId\.)?body\s*\)|(?:ArticleId\.)?body\b|(?P<plain>\d+))"
)
EDITION_REF_TUPLE_RE = re.compile(
    r'⟨\s*"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>\d{4}-\d{2}-\d{2})"\s*⟩'
)
FAMILY_SOURCE_CALL_RE = re.compile(
    r"\b(?P<fam>[A-Za-z_][A-Za-z0-9_']*)\.source\s+\.(?P<ed_ctor>[A-Za-z0-9_']+)\s+"
    r"(?:\(\s*\.ordinary\s+(?P<ord>\d+)\s*\)|\.ordinary\s+(?P<ord2>\d+)|"
    r"\(\s*\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)\s*\)|\.inserted\s+(?P<ins_b2>\d+)\s+(?P<ins_s2>\d+)|"
    r"(?P<plain>\d+))"
)
VERSIONED_AT_CALL_RE = re.compile(
    r"\bfromEditions\s+(?P<fam>[A-Za-z_][A-Za-z0-9_']*)[\s\S]{0,1600}?"
    r"(?=\n(?:@\[|def |abbrev |theorem |example |end )|\Z)"
)
AT_ARTICLE_RE = re.compile(
    r"\.at\s+\.(?P<ed_ctor>[A-Za-z0-9_']+)\s+"
    r"(?:\(\s*\.ordinary\s+(?P<ord>\d+)\s*\)|\.ordinary\s+(?P<ord2>\d+)|"
    r"\(\s*\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)\s*\)|\.inserted\s+(?P<ins_b2>\d+)\s+(?P<ins_s2>\d+)|"
    r"(?P<plain>\d+))"
)
DOC_ARTICLE_SPAN_RE = re.compile(
    rf"第(?P<a1>{parsers.NUMERAL})条(?:之(?P<s1>{parsers.NUMERAL}))?"
    rf"(?:[—–\-~～至](?:第)?(?P<a2>{parsers.NUMERAL})(?:条(?:之(?P<s2>{parsers.NUMERAL}))?)?)?"
)
BOOK_HEADING_RE = re.compile(r"^(?:#{1,6}\s*)?(第[零〇一二三四五六七八九十百]+编(?:\s+\S.*)?)$")
CHAPTER_HEADING_RE = re.compile(r"^(?:#{1,6}\s*)?(第[零〇一二三四五六七八九十百]+章(?:\s+\S.*)?)$")


def _unescape_lean_str(lit: str) -> str:
    inner = lit[1:-1]
    if "\\" not in inner:
        return inner
    return json.loads(lit)


def _unescape_lean_str_list(raw_list: str) -> list[str]:
    if raw_list == "[]":
        return []
    return [_unescape_lean_str(m) for m in LIST_STR_RE.findall(raw_list)]


def _article_sort_key(key: str) -> tuple[int, ...]:
    if key == "body":
        return ()
    return tuple(int(part) for part in key.split("_"))


def _article_key_from_parts(base: int, suffix: int = 0) -> str:
    if base == 0:
        return "body"
    return f"{base}_{suffix}" if suffix else str(base)


def _cn_item_markers(n: int) -> tuple[str, ...]:
    if not (0 < n < 100):
        return ()
    digits = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
    if n < 10:
        label = digits[n]
    else:
        tens, ones = digits[n // 10], digits[n % 10]
        label = ("" if n // 10 == 1 else tens) + "十" + ones
    return (f"（{label}）", f"({label})")


def _material_text(text: str) -> str:
    return "".join(ch for ch in text if not ch.isspace() and ch not in NON_MATERIAL_CHARS)


def _load_statutes(root: Path) -> list[dict[str, Any]]:
    index_path = root / "reports/national_300_skeleton_index.json"
    catalog = json.loads(index_path.read_text(encoding="utf-8"))
    statutes = catalog["statutes"]
    expected_total = catalog.get("totals", {}).get("live_statutes", len(statutes))
    if not statutes or len({row["law_id"] for row in statutes}) != len(statutes) or len(statutes) != expected_total:
        raise ValueError("National statute index has duplicate IDs or an inconsistent total")
    return statutes


def _load_conclusions(root: Path) -> dict[str, Any]:
    path = root / "reports/norm_verify_article_conclusions.json"
    if not path.is_file():
        return {"schema": 1, "articles": [], "summary": {"covered": 0, "total": 0, "observedConclusions": 0}}
    return json.loads(path.read_text(encoding="utf-8"))


def _load_registration_sources(root: Path) -> list[dict[str, Any]]:
    reg_path = root / "scripts/norm_verify_registrations.json"
    shards_dir = root / "scripts/norm_verify_registrations"
    if not reg_path.is_file() and not shards_dir.is_dir():
        return []
    try:
        import norm_verify_registrations as nvr  # type: ignore[import-not-found]
    except ImportError:
        nvr = None
    loader = (
        getattr(nvr, "load_norm_verify_registrations", getattr(nvr, "load_registrations", None))
        if nvr is not None
        else None
    )
    if loader is not None and reg_path.is_file():
        sig = inspect.signature(loader)
        data: Any = None
        if "registrations_path" in sig.parameters and "root" in sig.parameters:
            data = loader(reg_path, root=root)
        elif "root" in sig.parameters:
            data = loader(root=root)
        elif root.resolve() == ROOT.resolve():
            data = loader()
        if data is not None:
            return list(data.get("sources", [])) if isinstance(data, dict) else list(data)

    sources: list[dict[str, Any]] = []
    if reg_path.is_file():
        data = json.loads(reg_path.read_text(encoding="utf-8"))
        sources.extend(data.get("sources", []))
    if shards_dir.is_dir():
        for shard_file in sorted(shards_dir.glob("*.json")):
            row = json.loads(shard_file.read_text(encoding="utf-8"))
            if isinstance(row, dict):
                if isinstance(row.get("sources"), list):
                    sources.extend(r for r in row["sources"] if isinstance(r, dict) and "law" in r)
                elif isinstance(row.get("source"), dict) and "law" in row["source"]:
                    sources.append(row["source"])
                elif "law" in row:
                    sources.append(row)
            elif isinstance(row, list):
                sources.extend(r for r in row if isinstance(r, dict) and "law" in r)
    return sources


_TEXT_MAPPING_PREFIX = "-- @norm-verify-text-mapping "
_TYPED_PROJECTION_PREFIX = "-- @norm-verify-typed-projection "


def _key_article_to_akey(art_val: Any, suffix_val: Any) -> str | None:
    if type(art_val) is int:
        if art_val == 0:
            return "body"
        if art_val > 0:
            return _article_key_from_parts(art_val, int(suffix_val or 0))
        return None
    if isinstance(art_val, str) and art_val:
        return art_val
    return None


def _scan_live_normverify_ground_truth(
    root: Path,
    by_law_meta: dict[str, dict[str, Any]],
    live_keys_by_law: dict[str, set[str]],
) -> dict[str, Any]:
    """Merge live registration shards and `CnLaw/Generated/**/NormVerify.lean` leaves."""
    reg_sources = _load_registration_sources(root)
    registered_laws: set[str] = set()
    registered_editions_by_law: dict[str, set[str]] = defaultdict(set)
    current_editions: dict[str, set[str]] = defaultdict(set)
    for src in reg_sources:
        lid = src.get("law")
        if isinstance(lid, str) and lid:
            registered_laws.add(lid)
            ed = src.get("edition")
            if isinstance(ed, str) and ed:
                registered_editions_by_law[lid].add(ed)
                effective = src.get("effective") or src.get("effective_date")
                if not effective or effective == by_law_meta.get(lid, {}).get("effective_date"):
                    current_editions[lid].add(ed)

    # A national manifest, when present, must agree with the registration.
    # Without one, multiple indistinguishable editions cannot establish current coverage.
    for lid, meta in by_law_meta.items():
        if lid in current_editions and (root / "corpus/national" / lid / "source.json").is_file():
            current_editions[lid].intersection_update({_national_edition(root, meta)})

    shards_dir = root / "scripts/norm_verify_registrations"
    shard_count = len(list(shards_dir.glob("*.json"))) if shards_dir.is_dir() else 0

    text_mapping_rows_by_law: Counter[str] = Counter()
    typed_projection_rows_by_law: Counter[str] = Counter()
    mapped_articles_by_law: dict[str, set[str]] = defaultdict(set)
    projected_articles_by_law: dict[str, set[str]] = defaultdict(set)
    unmapped_clause_articles_by_law: dict[str, set[str]] = defaultdict(set)
    owners_by_law_article: dict[tuple[str, str], set[str]] = defaultdict(set)
    projected_modules_by_law: dict[str, set[str]] = defaultdict(set)
    mapped_modules_by_law: dict[str, set[str]] = defaultdict(set)
    leaf_diagnostics: list[dict[str, Any]] = []
    leaf_diagnostics_by_law: dict[str, list[dict[str, Any]]] = defaultdict(list)
    leaf_files: list[str] = []

    def _record_leaf_diag(
        rel_path: str,
        line_no: int,
        marker: str,
        code: str,
        detail: str,
        lid_hint: str | None = None,
        akey_hint: str | None = None,
    ) -> None:
        diag = {
            "file": rel_path,
            "line": line_no,
            "marker": marker,
            "law_id": lid_hint,
            "article": akey_hint,
            "code": code,
            "message": f"{rel_path}:{line_no}: malformed {marker} record ({detail})",
        }
        leaf_diagnostics.append(diag)
        if lid_hint:
            leaf_diagnostics_by_law[lid_hint].append(diag)

    gen_dir = root / "CnLaw/Generated"
    if gen_dir.is_dir():
        for leaf in sorted(gen_dir.rglob("NormVerify.lean")):
            rel = leaf.relative_to(root).as_posix()
            if rel == "CnLaw/Generated/NormVerify.lean":
                continue
            leaf_files.append(rel)
            try:
                text = leaf.read_text(encoding="utf-8")
            except OSError as exc:
                _record_leaf_diag(rel, 0, "generated_leaf", "unreadable_leaf", str(exc))
                continue
            # A projection may precede its mapping. Join within this leaf on the
            # full text key (including edition, paragraph and quotation) and owner.
            mappings: set[tuple[Any, ...]] = set()
            projections: list[tuple[tuple[Any, ...], str, str]] = []
            for line_no, line in enumerate(text.splitlines(), 1):
                if line.startswith(_TEXT_MAPPING_PREFIX):
                    prefix = _TEXT_MAPPING_PREFIX
                    marker = "text_mapping"
                elif line.startswith(_TYPED_PROJECTION_PREFIX):
                    prefix = _TYPED_PROJECTION_PREFIX
                    marker = "typed_projection"
                else:
                    continue
                is_mapping = prefix == _TEXT_MAPPING_PREFIX
                try:
                    obj = json.loads(line[len(prefix) :])
                except ValueError as exc:
                    _record_leaf_diag(rel, line_no, marker, "malformed_json", f"invalid JSON: {exc}")
                    continue
                if not isinstance(obj, dict):
                    _record_leaf_diag(rel, line_no, marker, "malformed_record", "expected JSON object")
                    continue
                key = obj.get("key")
                expected_len = 6 if is_mapping else 8
                lid_hint = key[0] if isinstance(key, list) and key and isinstance(key[0], str) and key[0].strip() else None
                if not isinstance(key, list) or len(key) != expected_len:
                    _record_leaf_diag(
                        rel, line_no, marker, "malformed_key", f"expected key list of length {expected_len}", lid_hint
                    )
                    continue
                if (
                    not all(isinstance(key[i], str) for i in (0, 1, 4, 5))
                    or not key[0].strip()
                    or not key[1].strip()
                    or type(key[3]) is not int
                ):
                    _record_leaf_diag(
                        rel, line_no, marker, "malformed_key", "invalid key field types or empty law/edition", lid_hint
                    )
                    continue
                lid, edition = key[:2]
                akey = _key_article_to_akey(key[2], key[3])
                if akey is None:
                    _record_leaf_diag(
                        rel, line_no, marker, "malformed_key", "invalid article field in key[2]", lid
                    )
                    continue
                if is_mapping:
                    owners = obj.get("owners")
                    valid_owners = (
                        isinstance(owners, list)
                        and len(owners) > 0
                        and all(isinstance(o, str) and o.strip() for o in owners)
                    )
                    if not valid_owners:
                        _record_leaf_diag(
                            rel,
                            line_no,
                            marker,
                            "missing_or_invalid_owners",
                            "text-mapping requires non-empty `owners` list of module names",
                            lid,
                            akey,
                        )
                        continue
                    spans = obj.get("spans")
                    valid_spans = (
                        isinstance(spans, list)
                        and len(spans) > 0
                        and all(
                            isinstance(s, list)
                            and len(s) == 2
                            and type(s[0]) is int
                            and type(s[1]) is int
                            and 0 <= s[0] < s[1]
                            for s in spans
                        )
                    )
                    if not valid_spans:
                        _record_leaf_diag(
                            rel,
                            line_no,
                            marker,
                            "missing_or_empty_spans",
                            "text-mapping requires non-empty valid `[start, end]` spans",
                            lid,
                            akey,
                        )
                        continue
                else:
                    if not (isinstance(key[6], str) and key[6].strip() and isinstance(key[7], str) and key[7].strip()):
                        _record_leaf_diag(
                            rel,
                            line_no,
                            marker,
                            "malformed_projection_key",
                            "typed-projection requires non-empty type and kind metadata in key[6..7]",
                            lid,
                            akey,
                        )
                        continue
                    owner = obj.get("owner")
                    if not isinstance(owner, str) or not owner.strip():
                        _record_leaf_diag(
                            rel,
                            line_no,
                            marker,
                            "missing_or_invalid_owner",
                            "typed-projection requires a non-empty string `owner`",
                            lid,
                            akey,
                        )
                        continue

                if lid not in by_law_meta or current_editions.get(lid) != {edition}:
                    continue
                if akey is None or akey == "body" or akey not in live_keys_by_law.get(lid, set()):
                    continue
                if is_mapping:
                    text_mapping_rows_by_law[lid] += 1
                    mapped_articles_by_law[lid].add(akey)
                    if obj.get("unmappedClauses"):
                        unmapped_clause_articles_by_law[lid].add(akey)
                    for owner in obj["owners"]:
                        owners_by_law_article[(lid, akey)].add(owner)
                        mapped_modules_by_law[lid].add(owner)
                        mappings.add((*key, owner))
                else:
                    projections.append((tuple(key[:6]), akey, obj["owner"]))

            for text_key, akey, owner in projections:
                if (*text_key, owner) not in mappings:
                    continue
                lid = text_key[0]
                typed_projection_rows_by_law[lid] += 1
                projected_articles_by_law[lid].add(akey)
                projected_modules_by_law[lid].add(owner)

    projected_clean_articles_by_law: dict[str, set[str]] = {
        lid: (arts - unmapped_clause_articles_by_law.get(lid, set()))
        for lid, arts in projected_articles_by_law.items()
    }
    return {
        "registered_laws": registered_laws,
        "registered_editions_by_law": {k: sorted(v) for k, v in registered_editions_by_law.items()},
        "shard_count": shard_count,
        "leaf_files": leaf_files,
        "text_mapping_rows_by_law": text_mapping_rows_by_law,
        "typed_projection_rows_by_law": typed_projection_rows_by_law,
        "mapped_articles_by_law": mapped_articles_by_law,
        "projected_articles_by_law": projected_articles_by_law,
        "projected_clean_articles_by_law": projected_clean_articles_by_law,
        "owners_by_law_article": owners_by_law_article,
        "projected_modules_by_law": projected_modules_by_law,
        "mapped_modules_by_law": mapped_modules_by_law,
        "leaf_diagnostics": leaf_diagnostics,
        "leaf_diagnostics_by_law": dict(leaf_diagnostics_by_law),
    }


def _national_edition(root: Path, statute: dict[str, Any]) -> str | None:
    lid = statute["law_id"]
    sp = root / "corpus/national" / lid / "source.json"
    if not sp.is_file():
        return None
    try:
        rows = _extract_manifest_rows(json.loads(sp.read_text(encoding="utf-8")), sp.relative_to(root).as_posix())
    except (OSError, ValueError):
        return None
    matches = [row for row in rows if row.get("law_id") == lid]
    if len(matches) != 1 or matches[0].get("kind") != "consolidated_edition":
        return None
    row = matches[0]
    effective = row.get("effective", row.get("effective_date"))
    if not effective or effective != row.get("effective_date", effective) or effective != statute.get("effective_date"):
        return None
    edition = row.get("edition")
    return edition if isinstance(edition, str) and edition.strip() else None


def _load_expected_editions_by_law(root: Path, statutes: list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    """Fast metadata-only lookup of expected edition & corpus availability per law (zero full SHA-256 hashing)."""
    expected: dict[str, dict[str, Any]] = {}
    for st in statutes:
        edition = _national_edition(root, st)
        if edition:
            expected[st["law_id"]] = {
                "edition": edition,
                "effective_date": st.get("effective_date", ""),
                "source_kind": "corpus_national_source_json",
            }

    # Supplement from registration sources (e.g. corpus/constitution-history/sources.json)
    for src in _load_registration_sources(root):
        lid = src.get("law")
        ed = src.get("edition")
        if isinstance(lid, str) and isinstance(ed, str) and lid not in expected:
            expected[lid] = {
                "edition": ed,
                "effective_date": str(src.get("effective", "")),
                "source_kind": "norm_verify_registration",
            }
    return expected


def _scan_skeleton_statute(root: Path, statute: dict[str, Any]) -> dict[str, dict[str, Any]]:
    """Return sname -> {article, live_paragraphs, child_paths, source_file} for in-force sections."""
    lid = statute["law_id"]
    mod_path = root.joinpath(*statute["module"].split("."))
    part_files = sorted(mod_path.glob("Part*.lean")) if mod_path.is_dir() else []
    files = part_files if part_files else ([mod_path.with_suffix(".lean")] if mod_path.with_suffix(".lean").is_file() else [])
    if not files:
        raise ValueError(f"Missing national skeleton module for {lid}: {statute['module']}")

    sections: dict[str, dict[str, Any]] = {}
    # Fallback to semantic_coverage._live_articles if synthetic test uses short 5-field Sec syntax
    saw_fast_match = False
    for path in files:
        txt = path.read_text(encoding="utf-8")
        for match in FAST_SEC_RE.finditer(txt):
            saw_fast_match = True
            if match["law"] != lid or match["status"] != "inForce":
                continue
            akey = match["art"] if match["art"] is not None else "body"
            paras = SUB_INFORCE_RE.findall(match["subs"])
            cpaths = [[int(x) for x in cm.group(1).split(",")] for cm in CPATH_RE.finditer(match["cpaths"])]
            sections[match["sname"]] = {
                "article": akey,
                "live_paragraphs": paras,
                "child_paths": cpaths,
                "source_file": match["src"],
            }
    if not saw_fast_match:
        import semantic_coverage as sc
        short_re = re.compile(
            r'^def (?P<sname>s_\w+) : Sec := ⟨"(?P<law>cn_\d+_\d+)#(?:art(?P<art>\d+(?:_\d+)?)|body)", '
            r'"(?P=law)", \d+, \.inForce, \[(?P<subs>[^\]]*)\]',
            re.MULTILINE,
        )
        live_keys = sc._live_articles(root, statute)
        for path in files:
            txt = path.read_text(encoding="utf-8")
            for match in short_re.finditer(txt):
                akey = match["art"] or "body"
                if match["law"] == lid and akey in live_keys:
                    sections[match["sname"]] = {
                        "article": akey,
                        "live_paragraphs": SUB_INFORCE_RE.findall(match["subs"]),
                        "child_paths": [],
                        "source_file": "",
                    }
    return sections


def _scan_norm_statute(
    root: Path,
    statute: dict[str, Any],
    sections: dict[str, dict[str, Any]],
    *,
    include_structured_lists: bool = False,
) -> dict[str, list[dict[str, Any]]]:
    """Return article_key -> list of {path, read, rules} from CnLawNational/N/."""
    n_mod = statute["module"].replace("CnLawNational.S.", "CnLawNational.N.", 1)
    mod_path = root.joinpath(*n_mod.split("."))
    part_files = sorted(mod_path.glob("Part*.lean")) if mod_path.is_dir() else []
    main_file = mod_path.with_suffix(".lean")
    files = part_files if part_files else ([main_file] if main_file.is_file() else [])

    by_article: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for path in files:
        txt = path.read_text(encoding="utf-8")
        for im in FAST_ITEM_RE.finditer(txt):
            sname = im["sname"]
            sec = sections.get(sname)
            if sec is None:
                continue
            akey = sec["article"]
            item_path = im["path"]
            is_read = im["read"] == "true"
            rules_raw = im["rules"]
            rules: list[dict[str, Any]] = []
            for nm in FAST_NORM_RE.finditer(rules_raw):
                rule: dict[str, Any] = {
                    "path": item_path,
                    "kind": nm["kind"],
                    "who": _unescape_lean_str(nm["who"]),
                    "what": _unescape_lean_str(nm["what"]),
                    "when": _unescape_lean_str(nm["when"]),
                    "amt": _unescape_lean_str(nm["amt"]),
                    "scope": _unescape_lean_str(nm["scope"]),
                    "quote": _unescape_lean_str(nm["quote"]),
                }
                if include_structured_lists:
                    rule["cond"] = _unescape_lean_str_list(nm["cond"])
                    rule["exc"] = _unescape_lean_str_list(nm["exc"])
                else:
                    rule["cond_raw"] = nm["cond"]
                    rule["exc_raw"] = nm["exc"]
                rules.append(rule)
            by_article[akey].append({"path": item_path, "read": is_read, "rules": rules})
    return by_article


def _extract_manifest_rows(raw_manifest: Any, manifest_rel: str) -> list[dict[str, Any]]:
    if isinstance(raw_manifest, list):
        return [r for r in raw_manifest if isinstance(r, dict)]
    if isinstance(raw_manifest, dict):
        if isinstance(raw_manifest.get("sources"), list):
            return [r for r in raw_manifest["sources"] if isinstance(r, dict)]
        if any(k in raw_manifest for k in ("law_id", "law", "file", "files_sha256")):
            return [raw_manifest]
    raise ValueError(f"Unsupported consolidated source manifest schema: {manifest_rel}")


def _verify_and_load_source_row(
    root: Path,
    manifest_path: Path,
    row: dict[str, Any],
    law_id: str,
    *,
    require_body_sha256: bool = True,
) -> tuple[list[parsers.Article], Path, list[dict[str, Any]]]:
    corpus_root = (root / "corpus").resolve()
    rel_file = row.get("file", ".")
    if not isinstance(rel_file, str) or not rel_file:
        raise ValueError(f"Missing source file path in {manifest_path}")
    target = (manifest_path.parent / rel_file).resolve()
    if not target.is_relative_to(corpus_root):
        raise ValueError(f"Consolidated source target must reside inside corpus/: {target}")

    fmt = row.get("format") or ("per_article_dir" if isinstance(row.get("files_sha256"), dict) else "single_md")
    if fmt == "per_article_dir":
        if not target.is_dir():
            raise ValueError(f"Consolidated per_article_dir target is not a directory: {target}")
        pins = row.get("files_sha256")
        if not isinstance(pins, dict) or not pins:
            raise ValueError(f"per_article_dir requires a nonempty files_sha256 map: {target}")
        local_file = target.relative_to(root).as_posix()
        dir_sha256 = row.get("sha256") or row.get("directory_sha256") or ""
        verified_bytes = corpus_checksums.read_verified_corpus(
            root,
            {
                "local_file": local_file,
                "format": "per_article_dir",
                "sha256": dir_sha256,
                "files_sha256": pins,
            },
        )
        body_pairs = [
            (name, digest)
            for name, digest in sorted(pins.items())
            if name not in ("README.md", "目录.md")
        ]
        computed_body_sha256 = statute_catalog.instrument_body_digest(body_pairs)
        if require_body_sha256 or "body_sha256" in row:
            if not row.get("body_sha256") or computed_body_sha256 != row.get("body_sha256"):
                raise ValueError(
                    f"Consolidated source SHA-256 mismatch for {local_file}: "
                    f"expected {row.get('body_sha256')}, got {computed_body_sha256}"
                )
        parsed = parsers.parse_china_law_dir(law_id, target, root, verified_bytes=verified_bytes)
        return parsed, target, []

    if not target.is_file():
        raise ValueError(f"Consolidated source file must reside inside corpus/: {target}")
    rel_posix = target.relative_to(root).as_posix()
    corpus_checksums._plain_mode(target, rel_posix)
    raw_bytes = target.read_bytes()
    expected_digest = row.get("body_sha256") if (require_body_sha256 or "body_sha256" in row) else row.get("sha256")
    if not expected_digest or hashlib.sha256(raw_bytes).hexdigest() != expected_digest:
        raise ValueError(f"Consolidated source SHA-256 mismatch: {target}")
    if fmt in parsers.UNNUMBERED_PARSERS:
        parsed = parsers.UNNUMBERED_PARSERS[fmt](law_id, target, rel_posix)
        chapters: list[dict[str, Any]] = []
    else:
        parsed = parsers.parse_single_markdown(
            law_id,
            target,
            rel_posix,
            source_bytes=raw_bytes,
            enumerated=(fmt == "enumerated_md"),
        )
        chapters = _extract_chapters_from_markdown(parsed, raw_bytes.decode("utf-8"))
    return parsed, target, chapters


def _verify_and_load_consolidated_file(
    root: Path,
    manifest_rel: str,
    file_name: str,
    law_id: str,
    edition: str | None,
) -> tuple[list[parsers.Article], Path, list[dict[str, Any]]]:
    corpus_root = (root / "corpus").resolve()
    manifest_path = (root / manifest_rel).resolve()
    if not manifest_path.is_relative_to(corpus_root) or not manifest_path.is_file():
        raise ValueError(f"Consolidated source manifest must reside inside corpus/: {manifest_rel}")
    corpus_checksums._plain_mode(manifest_path, manifest_path.relative_to(root).as_posix())
    raw_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    rows = _extract_manifest_rows(raw_manifest, manifest_rel)
    matches = [
        r for r in rows
        if r.get("file", ".") == file_name
        and r.get("law_id", r.get("law")) == law_id
        and r.get("kind") == "consolidated_edition"
        and (edition is None or r.get("edition") == edition)
    ]
    if len(matches) != 1:
        raise ValueError(f"Missing unique consolidated_edition entry for {law_id} in {manifest_rel}")
    return _verify_and_load_source_row(root, manifest_path, matches[0], law_id, require_body_sha256=True)


def _extract_chapters_from_markdown(
    articles_in_doc: list[parsers.Article],
    raw_text: str,
    fallback_title: str = "",
) -> list[dict[str, Any]]:
    """Group parsed articles into official book/chapter spans when headings exist."""
    if not articles_in_doc:
        return []
    lines = raw_text.splitlines()
    start_idx = 0
    for idx, ln in enumerate(lines):
        if "<!-- INFO END -->" in ln:
            start_idx = idx + 1
            break

    heading_events: list[tuple[int, str, str]] = []
    cur_book = ""
    for idx in range(start_idx, len(lines)):
        line_no = idx + 1
        stripped = lines[idx].strip()
        if not stripped:
            continue
        if parsers.APPENDIX_STOP_RE.match(stripped):
            break
        bm = BOOK_HEADING_RE.match(stripped)
        if bm and not parsers.ARTICLE_RE.match(stripped.lstrip("#").strip()):
            cur_book = bm.group(1).strip()
            continue
        cm = CHAPTER_HEADING_RE.match(stripped)
        if cm and not parsers.ARTICLE_RE.match(stripped.lstrip("#").strip()):
            chap = cm.group(1).strip()
            full_heading = f"{cur_book} · {chap}" if cur_book else chap
            heading_events.append((line_no, cur_book, full_heading))

    if not heading_events:
        if fallback_title:
            keys = []
            for art in articles_in_doc:
                if not art.reserved:
                    b, sfx = parsers.article_parts(art.article_no)
                    keys.append(_article_key_from_parts(b, sfx))
            if keys:
                return [{"chapter": fallback_title, "article_keys": keys}]
        return []

    groups: list[dict[str, Any]] = []
    h_idx = 0
    current_label = fallback_title or "总则/导言"
    for art in articles_in_doc:
        if art.reserved:
            continue
        while h_idx < len(heading_events) and heading_events[h_idx][0] <= art.line_no:
            current_label = heading_events[h_idx][2]
            h_idx += 1
        b, sfx = parsers.article_parts(art.article_no)
        akey = _article_key_from_parts(b, sfx)
        if not groups or groups[-1]["chapter"] != current_label:
            groups.append({"chapter": current_label, "article_keys": [akey]})
        else:
            groups[-1]["article_keys"].append(akey)
    return groups


def _discover_verified_corpora(
    root: Path,
    statutes: list[dict[str, Any]],
    live_keys_by_law: dict[str, set[str]],
    *,
    only_law_id: str | None = None,
) -> dict[str, dict[str, Any]]:
    """Discover and SHA-256-verify corpus texts matching live national laws (fail-closed)."""
    # Use the same physical root as the resolved manifests and article directories.
    root = root.resolve()
    by_law_id = {s["law_id"]: s for s in statutes}
    by_mirror_path = {s["mirror_path"]: s for s in statutes if s.get("mirror_path")}
    by_title_zh = {s["title_zh"]: s for s in statutes if s.get("title_zh")}

    links: dict[str, str] = {}
    cat_sources_path = root / "corpus/catalog/sources.json"
    if cat_sources_path.is_file():
        cat_data = json.loads(cat_sources_path.read_text(encoding="utf-8"))
        for row in cat_data.get("law_identity_links", []):
            if row.get("corpus_id") and row.get("national_law_id"):
                links[row["corpus_id"]] = row["national_law_id"]

    result: dict[str, dict[str, Any]] = {}

    # 1. Check registered complete_text sources & corpus/**/source*.json consolidated editions
    try:
        import norm_verify_registrations as nvr  # type: ignore[import-not-found]
    except ImportError:
        nvr = None

    reg_sources = _load_registration_sources(root)
    for src in reg_sources:
        lid = src.get("law")
        if not lid or lid not in by_law_id or (only_law_id and lid != only_law_id):
            continue
        meta = by_law_id[lid]
        if src.get("effective") and src["effective"] != meta["effective_date"]:
            continue
        ct = src.get("complete_text")
        if not isinstance(ct, dict):
            continue
        if ct.get("manifest") == "corpus/manifest.json" or "corpus_id" in ct or "corpus_ids" in ct:
            cids = [ct["corpus_id"]] if isinstance(ct.get("corpus_id"), str) else list(ct.get("corpus_ids", []))
            for cid in cids:
                if isinstance(cid, str) and cid:
                    links[cid] = lid
            continue
        if "file" in ct and "manifest" in ct:
            parsed: list[parsers.Article] | None = None
            chapters: list[dict[str, Any]] = []
            if nvr is not None and hasattr(nvr, "complete_source_articles"):
                sig = inspect.signature(nvr.complete_source_articles)
                if "root" in sig.parameters:
                    parsed = nvr.complete_source_articles(src, root=root)
                elif len(sig.parameters) >= 2:
                    parsed = nvr.complete_source_articles(src, root)
                elif root.resolve() == ROOT.resolve():
                    parsed = nvr.complete_source_articles(src)
                if parsed is not None:
                    target_cand = ((root / ct["manifest"]).resolve().parent / ct["file"]).resolve()
                    if target_cand.is_file():
                        chapters = _extract_chapters_from_markdown(parsed, target_cand.read_text(encoding="utf-8"))
            if parsed is None:
                parsed, _, chapters = _verify_and_load_consolidated_file(
                    root, ct["manifest"], ct["file"], lid, src.get("edition")
                )
            live_numbered = live_keys_by_law[lid] - {"body"}
            art_map: dict[str, parsers.Article] = {}
            for art in parsed:
                if art.reserved:
                    continue
                if art.article_no == 0:
                    akey = "body"
                else:
                    b, sfx = parsers.article_parts(art.article_no)
                    akey = _article_key_from_parts(b, sfx)
                if akey in art_map:
                    raise ValueError(f"Duplicate article {akey} in consolidated corpus for {lid}")
                art_map[akey] = art
            parsed_numbered_cons = set(art_map) - {"body"}
            is_full_cons = (bool(live_numbered) and parsed_numbered_cons == live_numbered) or (
                not live_numbered and "body" in live_keys_by_law[lid] and "body" in art_map
            )
            status = "full_consolidated" if is_full_cons else "partial_consolidated"
            result[lid] = {
                "status": status,
                "source_kind": "consolidated_sources",
                "corpus_ids": [f"{ct['manifest']}:{ct['file']}"],
                "edition": src.get("edition", ""),
                "articles": art_map,
                "chapters": chapters,
            }

    # 1b. Also check sharded corpus/national/<law_id>/source.json if present without registration yet
    national_corpus_dir = root / "corpus/national"
    if national_corpus_dir.is_dir():
        target_ids = [only_law_id] if (only_law_id and only_law_id in by_law_id) else sorted(by_law_id)
        for lid in target_ids:
            if lid in result:
                continue
            shard_manifest = (national_corpus_dir / lid / "source.json").resolve()
            if not shard_manifest.is_file():
                continue
            shard_rel = shard_manifest.relative_to(root).as_posix()
            corpus_checksums._plain_mode(shard_manifest, shard_rel)
            meta = by_law_id[lid]
            raw_spec = json.loads(shard_manifest.read_text(encoding="utf-8"))
            rows = _extract_manifest_rows(raw_spec, shard_rel)
            matching_rows = [
                r for r in rows
                if r.get("law_id", r.get("law")) == lid
                and r.get("kind", "consolidated_edition") == "consolidated_edition"
                and (not r.get("effective_date") or r.get("effective_date") == meta["effective_date"])
            ]
            if len(matching_rows) != 1:
                continue
            spec = matching_rows[0]
            parsed, _, chapters = _verify_and_load_source_row(
                root,
                shard_manifest,
                spec,
                lid,
                require_body_sha256=("body_sha256" in spec or spec.get("kind") == "consolidated_edition"),
            )
            art_map = {}
            for art in parsed:
                if art.reserved:
                    continue
                if art.article_no == 0:
                    akey = "body"
                else:
                    b, sfx = parsers.article_parts(art.article_no)
                    akey = _article_key_from_parts(b, sfx)
                if akey in art_map:
                    raise ValueError(f"Duplicate article {akey} in national corpus shard for {lid}")
                art_map[akey] = art
            live_numbered = live_keys_by_law[lid] - {"body"}
            parsed_numbered_shard = set(art_map) - {"body"}
            is_full_shard = (bool(live_numbered) and parsed_numbered_shard == live_numbered) or (
                not live_numbered and "body" in live_keys_by_law[lid] and "body" in art_map
            )
            result[lid] = {
                "status": "full_consolidated" if is_full_shard else "partial_consolidated",
                "source_kind": "national_shard",
                "corpus_ids": [shard_rel],
                "edition": spec.get("edition", ""),
                "articles": art_map,
                "chapters": chapters,
            }

    # 2. Check corpus/manifest.json entries
    manifest_path = root / "corpus/manifest.json"
    if manifest_path.is_file():
        manifest_corpora = json.loads(manifest_path.read_text(encoding="utf-8")).get("corpora", [])
        grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
        for entry in manifest_corpora:
            if entry.get("norm_level") not in ("nationalLaw", "constitution"):
                continue
            cid = entry["id"]
            target_lid: str | None = None
            if cid in links:
                target_lid = links[cid]
            elif entry.get("china_law_path") and entry["china_law_path"] in by_mirror_path:
                target_lid = by_mirror_path[entry["china_law_path"]]["law_id"]
            elif entry.get("title_zh") in by_title_zh:
                target_lid = by_title_zh[entry["title_zh"]]["law_id"]
            if not target_lid or target_lid not in by_law_id:
                continue
            if only_law_id and target_lid != only_law_id:
                continue
            if entry.get("effective_date") != by_law_id[target_lid]["effective_date"]:
                continue
            grouped[target_lid].append(entry)

        for lid, entries in sorted(grouped.items()):
            if lid in result and result[lid]["status"].startswith("full_"):
                continue
            entries_sorted = sorted(entries, key=lambda e: (e.get("expected_start_article", 0), e["id"]))
            art_map = {}
            chapters_all: list[dict[str, Any]] = []
            editions = {e.get("amended_date") or e.get("enacted_date") or "" for e in entries_sorted}
            edition_str = next(iter(editions)) if len(editions) == 1 else ""
            for entry in entries_sorted:
                verified = corpus_checksums.read_verified_corpus(root, entry)
                fmt = entry.get("format", "single_md")
                if fmt == "per_article_dir":
                    parsed = parsers.parse_china_law_dir(
                        entry["id"], root / entry["local_file"], root, verified_bytes=verified
                    )
                    toc_path = root / entry["local_file"] / "目录.md"
                    if toc_path.is_file():
                        # Per-article directories without inline chapter headers stay statute-scoped
                        pass
                elif fmt in parsers.UNNUMBERED_PARSERS:
                    parsed = parsers.UNNUMBERED_PARSERS[fmt](entry["id"], root / entry["local_file"], entry["local_file"])
                else:
                    rel, raw_bytes = next(iter(verified.items()))
                    parsed = parsers.parse_single_markdown(
                        entry["id"],
                        root / rel,
                        rel,
                        source_bytes=raw_bytes,
                        enumerated=(fmt == "enumerated_md"),
                    )
                    fallback = entry.get("title_zh", "") if len(entries_sorted) > 1 else ""
                    chapters_all.extend(_extract_chapters_from_markdown(parsed, raw_bytes.decode("utf-8"), fallback))
                for art in parsed:
                    if art.reserved:
                        continue
                    if art.article_no == 0:
                        akey = "body"
                    else:
                        b, sfx = parsers.article_parts(art.article_no)
                        akey = _article_key_from_parts(b, sfx)
                    if akey in art_map:
                        raise ValueError(f"Duplicate article {akey} across corpus/manifest.json entries for {lid}")
                    art_map[akey] = art

            live_numbered = live_keys_by_law[lid] - {"body"}
            parsed_numbered = set(art_map) - {"body"}
            is_full = bool(live_numbered) and parsed_numbered == live_numbered
            if not live_numbered and "body" in live_keys_by_law[lid] and "body" in art_map:
                is_full = True
            result[lid] = {
                "status": "full_manifest" if is_full else "partial_manifest",
                "source_kind": "corpus_manifest",
                "corpus_ids": [e["id"] for e in entries_sorted],
                "edition": edition_str,
                "articles": art_map,
                "chapters": chapters_all,
            }

    return result


def evaluate_article_quote_coverage(
    article_obj: parsers.Article,
    item_rows: list[dict[str, Any]],
) -> dict[str, Any]:
    """Check character-level material quote coverage against a verified corpus Article.

    Mirrors `build_norm_verify.independently_pinned_units` and `full_article_conclusion`
    offset/material rules without trusting model quotations.
    """
    if article_obj.article_no == 0 or article_obj.reserved:
        return {
            "corpus_available": False,
            "material_chars": 0,
            "quote_covered_chars": 0,
            "coverage_ratio": 0.0,
            "quote_gap_chars": 0,
            "unlocated_quotes": 0,
            "uncovered_spans": [],
        }

    base, suffix = parsers.article_parts(article_obj.article_no)
    units = bnv.independently_pinned_units({}, base, suffix, [article_obj])
    if not units or "0" not in units:
        return {
            "corpus_available": False,
            "material_chars": 0,
            "quote_covered_chars": 0,
            "coverage_ratio": 0.0,
            "quote_gap_chars": 0,
            "unlocated_quotes": 0,
            "uncovered_spans": [],
        }

    whole = units["0"]
    material = {i for i, ch in enumerate(whole) if not ch.isspace() and ch not in NON_MATERIAL_CHARS}
    unit_offsets: dict[str, int] = {"0": 0}
    paragraphs = [p for p in units if p != "0" and "." not in p]
    ordered = [str(i) for i in range(1, len(paragraphs) + 1)]
    if set(paragraphs) == set(ordered) and "\n".join(units[p] for p in ordered) == whole:
        offset = 0
        for path in ordered:
            unit = units[path]
            unit_offsets[path] = offset
            items = []
            cursor = 0
            for line in unit.split("\n"):
                label = parsers.ITEM_RE.match(line) if cursor else None
                if label:
                    number = parsers.parse_cn_numeral(label.group(1) or label.group(2))
                    items.append((number, cursor, label.end()))
                cursor += len(line) + 1
            counts = Counter(number for number, _, _ in items)
            for idx, (number, start, prefix) in enumerate(items):
                end = items[idx + 1][1] - 1 if idx + 1 < len(items) else len(unit)
                child = f"{path}.{number}"
                if number and counts[number] == 1 and units.get(child) == unit[start:end]:
                    unit_offsets[child] = offset + start
                    material.difference_update(range(offset + start, offset + start + prefix))
                    for sub_a, sub_b in bnv._subitem_prefixes(units[child]):
                        material.difference_update(range(offset + start + sub_a, offset + start + sub_b))
            offset += len(unit) + 1

    def locate_quote(path: str, quote: str) -> set[int]:
        unit = units.get(path)
        start = unit_offsets.get(path)
        if start is None or not quote or not unit:
            return set()
        if "\n" in unit and unit.replace("\n", "") == quote:
            original = [i for i, ch in enumerate(unit) if ch != "\n"]
            return {start + original[i] for i in range(len(original))}
        if quote not in unit or unit.find(quote) != unit.rfind(quote):
            return set()
        pos = start + unit.index(quote)
        return set(range(pos, pos + len(quote)))

    quote_covered: set[int] = set()
    unlocated_quotes = 0
    read_rules = [rule for row in item_rows if row["read"] for rule in row["rules"]]
    for rule in read_rules:
        located = locate_quote(rule["path"], rule["quote"])
        if not located:
            unlocated_quotes += 1
        quote_covered |= located

    # Account for verified list-introduction prefixes ending in "：" before printed items
    for path in ordered:
        parent = units.get(path, "")
        children = [text for child, text in units.items() if child.startswith(path + ".")]
        if children and "\n" in parent:
            first_line = parent.split("\n", 1)[0]
            if first_line.endswith("：") and any(parent[len(first_line) + 1 :].startswith(c) for c in children):
                # Credit introduction prefix only if at least one child item in that paragraph was extracted
                if any((locate_quote(path, r["quote"]) & material) for r in read_rules if r["path"] == path):
                    quote_covered |= locate_quote(path, first_line)

    covered_material = material & quote_covered
    uncovered = sorted(material - quote_covered)
    runs: list[list[int]] = []
    for idx in uncovered:
        if runs and runs[-1][1] == idx:
            runs[-1][1] += 1
        else:
            runs.append([idx, idx + 1])
    spans = [{"start": a, "end": b, "text": whole[a:b]} for a, b in runs]
    total_mat = len(material)
    cov_mat = len(covered_material)
    return {
        "corpus_available": True,
        "material_chars": total_mat,
        "quote_covered_chars": cov_mat,
        "coverage_ratio": round(cov_mat / total_mat, 4) if total_mat else 1.0,
        "quote_gap_chars": len(uncovered),
        "unlocated_quotes": unlocated_quotes,
        "uncovered_spans": spans,
    }


def _detect_suspected_clause_omissions(item_rows: list[dict[str, Any]]) -> list[dict[str, str]]:
    """Flag hard clauses in Norm.quote whose material chars do not appear in any structured field."""
    omissions: list[dict[str, str]] = []
    by_para: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in item_rows:
        if row["read"]:
            by_para[row["path"]].extend(row["rules"])

    for path, rules in sorted(by_para.items()):
        field_parts: list[str] = []
        for rule in rules:
            field_parts.extend([rule["who"], rule["what"], rule["when"], rule["amt"], rule["scope"]])
            if "cond" in rule:
                field_parts.extend(rule["cond"])
                field_parts.extend(rule["exc"])
            else:
                field_parts.extend(_unescape_lean_str_list(rule.get("cond_raw", "[]")))
                field_parts.extend(_unescape_lean_str_list(rule.get("exc_raw", "[]")))
        combined_fields_mat = _material_text(" ".join(field_parts))
        seen_clauses: set[str] = set()
        for rule in rules:
            clauses = [c.strip() for c in CLAUSE_SEGMENT_SPLIT_RE.split(rule["quote"]) if _material_text(c)]
            if len(clauses) < 2:
                continue
            for clause in clauses:
                c_mat = _material_text(clause)
                if len(c_mat) < 6 or clause in seen_clauses:
                    continue
                # Check whether at least half of the clause's 3-grams appear in structured fields
                trigrams = [c_mat[i : i + 3] for i in range(len(c_mat) - 2)]
                matched_trigrams = sum(1 for tg in trigrams if tg in combined_fields_mat)
                has_overlap = c_mat in combined_fields_mat or (
                    bool(trigrams) and matched_trigrams * 2 >= len(trigrams)
                )
                if not has_overlap:
                    seen_clauses.add(clause)
                    omissions.append({"path": path, "clause": clause})
    return omissions


def _triage_single_article(
    sec: dict[str, Any],
    item_rows: list[dict[str, Any]],
    corpus_art: parsers.Article | None = None,
    *,
    check_clause_omissions: bool = False,
) -> dict[str, Any]:
    live_paras: list[str] = sec["live_paragraphs"]
    cpaths: list[list[int]] = sec["child_paths"]

    readable_by_para = {
        row["path"]
        for row in item_rows
        if row["read"] and row["rules"] and all(bool(r["quote"].strip()) for r in row["rules"])
    }
    missing_paras = [p for p in live_paras if p not in readable_by_para]
    has_unread = any(not row["read"] for row in item_rows)
    has_empty_rules = any(not row["rules"] for row in item_rows)
    has_readable_records = bool(item_rows) and not missing_paras and not has_unread and not has_empty_rules

    expected_items_by_para: dict[str, list[int]] = defaultdict(list)
    for cp in cpaths:
        if len(cp) == 2:
            expected_items_by_para[str(cp[0])].append(cp[1])

    truncated_items: list[str] = []
    for para_str, ordinals in sorted(expected_items_by_para.items()):
        p_quotes = "\n".join(
            r["quote"] for row in item_rows if row["path"] == para_str and row["read"] for r in row["rules"]
        )
        for ord_n in sorted(set(ordinals)):
            markers = _cn_item_markers(ord_n)
            if markers and not any(mk in p_quotes for mk in markers):
                truncated_items.append(f"{para_str}.{ord_n}")

    duplicate_quotes = any(
        len([r["quote"] for r in row["rules"]]) != len({r["quote"] for r in row["rules"]})
        for row in item_rows
    )
    all_rules = [r for row in item_rows if row["read"] for r in row["rules"]]
    nkinds = sorted({r["kind"] for r in all_rules})
    has_penalty_or_effect = any(r["kind"] in ("penalty", "effect") for r in all_rules)
    non_verbatim_who = any(r["who"] not in r["quote"] for r in all_rules)
    non_verbatim_what = any(r["what"] not in r["quote"] for r in all_rules)

    quote_cov = evaluate_article_quote_coverage(corpus_art, item_rows) if corpus_art is not None else None
    has_corpus_quote_gap = bool(
        quote_cov and quote_cov["corpus_available"] and (quote_cov["quote_gap_chars"] > 0 or quote_cov["unlocated_quotes"] > 0)
    )

    needs_reextraction = bool(
        not has_readable_records or truncated_items or duplicate_quotes or has_corpus_quote_gap
    )
    if needs_reextraction:
        tier = "tier_d_needs_reextraction"
    elif has_penalty_or_effect:
        tier = "tier_b_penalty_or_effect"
    elif not non_verbatim_who and not non_verbatim_what:
        tier = "tier_a_strict_clean"
    else:
        tier = "tier_a_combinator_clean"

    result: dict[str, Any] = {
        "article": sec["article"],
        "live": True,
        "live_paragraphs": len(live_paras),
        "item_child_paths": len(expected_items_by_para) and sum(len(v) for v in expected_items_by_para.values()),
        "has_readable_records": has_readable_records,
        "record_count": len(all_rules),
        "nkinds": nkinds,
        "triage_tier": tier,
        "missing_paragraphs": missing_paras,
        "truncated_items": truncated_items,
        "duplicate_quotes": duplicate_quotes,
        "has_penalty_or_effect": has_penalty_or_effect,
        "non_verbatim_who": non_verbatim_who,
        "non_verbatim_what": non_verbatim_what,
        "corpus_quote_coverage": quote_cov,
    }
    if check_clause_omissions:
        result["suspected_clause_omissions"] = _detect_suspected_clause_omissions(item_rows)
    return result


def _load_semantic_coverage_links(
    root: Path,
    *,
    diagnostics: list[dict[str, Any]] | None = None,
) -> tuple[dict[str, set[str]], dict[tuple[str, str], list[str]]]:
    """Return (module -> set of law_ids, (law_id, article) -> sorted list of modules)."""
    mod_to_laws: dict[str, set[str]] = defaultdict(set)
    art_to_mods: dict[tuple[str, str], set[str]] = defaultdict(set)
    cov_dir = root / "data/semantic_coverage"
    if cov_dir.is_dir():
        for shard in sorted(cov_dir.glob("*.json")):
            rel = shard.relative_to(root).as_posix()
            try:
                rows = json.loads(shard.read_text(encoding="utf-8"))
            except (OSError, ValueError) as exc:
                if diagnostics is not None:
                    diagnostics.append(
                        {
                            "file": rel,
                            "line": 0,
                            "marker": "semantic_coverage",
                            "law_id": None,
                            "code": "malformed_coverage_json",
                            "message": f"{rel}: failed to parse coverage shard JSON ({exc})",
                        }
                    )
                continue
            if not isinstance(rows, list):
                if diagnostics is not None:
                    diagnostics.append(
                        {
                            "file": rel,
                            "line": 0,
                            "marker": "semantic_coverage",
                            "law_id": None,
                            "code": "malformed_coverage_shard",
                            "message": f"{rel}: expected JSON list of coverage records",
                        }
                    )
                continue
            for idx, row in enumerate(rows):
                if not isinstance(row, dict):
                    if diagnostics is not None:
                        diagnostics.append(
                            {
                                "file": rel,
                                "line": idx + 1,
                                "marker": "semantic_coverage",
                                "law_id": None,
                                "code": "malformed_coverage_record",
                                "message": f"{rel}[{idx}]: expected coverage record object",
                            }
                        )
                    continue
                lid, art, mod = row.get("law_id"), row.get("article"), row.get("module")
                if (
                    isinstance(lid, str)
                    and lid.strip()
                    and art is not None
                    and str(art).strip()
                    and isinstance(mod, str)
                    and mod.strip()
                ):
                    mod_to_laws[mod].add(lid)
                    art_to_mods[(lid, str(art))].add(mod)
                elif diagnostics is not None:
                    lid_hint = lid.strip() if isinstance(lid, str) and lid.strip() else None
                    diagnostics.append(
                        {
                            "file": rel,
                            "line": idx + 1,
                            "marker": "semantic_coverage",
                            "law_id": lid_hint,
                            "code": "incomplete_coverage_record",
                            "message": (
                                f"{rel}[{idx}]: incomplete coverage record "
                                "(requires non-empty `law_id`, `article`, and `module`)"
                            ),
                        }
                    )
    return mod_to_laws, {k: sorted(v) for k, v in art_to_mods.items()}


def _raw_mentions_statute(raw: str, dept: str, statute: dict[str, Any], linked_laws: set[str] | list[str]) -> bool:
    lid = statute["law_id"]
    if lid in raw or lid in linked_laws:
        return True
    title_zh = statute.get("title_zh", "")
    short_title = statute.get("short_title", "")
    if title_zh and title_zh in raw:
        return True
    if short_title and len(short_title) >= 2:
        if f"《{short_title}》" in raw:
            return True
        if len(short_title) >= 4 and short_title in raw:
            return True
        if short_title == "宪法" and dept == "Constitution":
            return True
        if short_title == "民法典" and "民法典" in raw:
            return True
        if short_title == "刑法" and dept == "Criminal" and "刑法" in raw:
            return True
    return False


def _scan_semantics_modules(
    root: Path,
    statutes: list[dict[str, Any]],
    mod_to_laws: dict[str, set[str]],
    *,
    include_bindings: bool = True,
    only_statute: dict[str, Any] | None = None,
) -> tuple[list[dict[str, Any]], dict[str, str]]:
    """Scan all non-advisory CnLaw/Semantics/**/*.lean modules quickly in pure Python."""
    sem_dir = root / "CnLaw/Semantics"
    if not sem_dir.is_dir():
        return [], {}

    by_title_zh = {s["title_zh"]: s["law_id"] for s in statutes if s.get("title_zh")}
    # Map corpus_id -> national law_id for EditionHistory references like editionRef_legislation_law
    corpus_to_national: dict[str, str] = {}
    cat_path = root / "corpus/catalog/sources.json"
    if cat_path.is_file():
        for row in json.loads(cat_path.read_text(encoding="utf-8")).get("law_identity_links", []):
            if row.get("corpus_id") and row.get("national_law_id"):
                corpus_to_national[row["corpus_id"]] = row["national_law_id"]
    manifest_path = root / "corpus/manifest.json"
    by_mirror_path = {s["mirror_path"]: s["law_id"] for s in statutes if s.get("mirror_path")}
    if manifest_path.is_file():
        for entry in json.loads(manifest_path.read_text(encoding="utf-8")).get("corpora", []):
            cid = entry.get("id")
            if not cid:
                continue
            if entry.get("china_law_path") in by_mirror_path:
                corpus_to_national[cid] = by_mirror_path[entry["china_law_path"]]
            elif entry.get("title_zh") in by_title_zh:
                corpus_to_national[cid] = by_title_zh[entry["title_zh"]]

    raw_cache: list[tuple[Path, str, str, str, str | None, str | None]] = []
    family_to_law: dict[str, str] = {}
    family_ctor_editions: dict[str, dict[str, tuple[str, str]]] = {}

    for path in sorted(sem_dir.rglob("*.lean")):
        rel_sem = path.relative_to(sem_dir)
        if len(rel_sem.parts) < 2:
            continue
        raw = path.read_text(encoding="utf-8")
        if raw.partition("\n")[0].strip() == "-- @norm-verify-advisory":
            continue
        dept = rel_sem.parts[0]
        mod_name = ".".join(path.relative_to(root).with_suffix("").parts)
        if only_statute is not None and "legal_edition_family" not in raw:
            if not _raw_mentions_statute(raw, dept, only_statute, mod_to_laws.get(mod_name, set())):
                if ".source" not in raw and "fromEditions" not in raw:
                    continue
        has_attr_syntax = ("@[" in raw) or ("attribute" in raw)
        needs_clean = (
            (has_attr_syntax and (("legal_" in raw) or ("norm_projection" in raw) or ("edition_selection" in raw)))
            or ("EnumerationMapping" in raw)
            or (
                include_bindings
                and ((".registered" in raw) or ("inEdition" in raw) or (".source" in raw) or ("fromEditions" in raw))
            )
        )
        clean = strip_lean_comments_and_strings(raw) if needs_clean else None
        needs_mask = bool(
            include_bindings
            and clean
            and (
                (".registered" in clean and REGISTERED_PROVISION_RE.search(raw) is not None)
                or ("inEdition" in clean and IN_EDITION_PROVISION_RE.search(raw) is not None)
                or ("legal_edition_family" in clean and EDITION_FAMILY_DEF_RE.search(raw) is not None)
            )
        )
        masked = mask_lean_source(raw) if needs_mask else None
        raw_cache.append((path, dept, mod_name, raw, clean, masked))

        if include_bindings and clean and masked and "legal_edition_family" in clean:
            for fm in EDITION_FAMILY_DEF_RE.finditer(raw):
                if masked[fm.start()] != "@":
                    continue
                fname, body = fm.group(1), fm.group(2)
                resolved_lid: str | None = None
                cn_match = re.search(r'"(cn_\d+_\d+)"', body)
                if cn_match:
                    resolved_lid = cn_match.group(1)
                else:
                    ref_match = re.search(r"\beditionRef_([A-Za-z0-9_]+)\.instrument\b", body)
                    if ref_match and ref_match.group(1) in corpus_to_national:
                        resolved_lid = corpus_to_national[ref_match.group(1)]
                    else:
                        for title, lid in by_title_zh.items():
                            if f'"{title}"' in body:
                                resolved_lid = lid
                                break
                if resolved_lid:
                    family_to_law[fname] = resolved_lid
                # Also extract ctor -> (law_id, edition) pairs from the edition family body
                local_refs = {
                    m.group(1): (m.group(2), m.group(3))
                    for m in re.finditer(
                        r"let\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::[^:=]+)?\s*:=\s*⟨\s*\"([^\"]+)\"\s*,\s*\"(\d{4}-\d{2}-\d{2})\"\s*⟩",
                        body,
                    )
                }
                ctor_map: dict[str, tuple[str, str]] = {}
                for pm in re.finditer(
                    r"\(\.([A-Za-z_][A-Za-z0-9_]*)\s*,\s*⟨\s*(?:⟨\s*(?:\"([^\"]+)\"|[A-Za-z_][A-Za-z0-9_]*)\s*,\s*\"(\d{4}-\d{2}-\d{2})\"\s*⟩|([A-Za-z_][A-Za-z0-9_]*))",
                    body,
                ):
                    if pm.group(3):
                        c_law = pm.group(2) or resolved_lid
                        if c_law:
                            ctor_map[pm.group(1)] = (c_law, pm.group(3))
                    elif pm.group(4) and pm.group(4) in local_refs:
                        ctor_map[pm.group(1)] = local_refs[pm.group(4)]
                if ctor_map:
                    family_ctor_editions[fname] = ctor_map

    modules: list[dict[str, Any]] = []
    for path, dept, mod_name, raw, clean, masked in raw_cache:
        has_legal_model = bool(clean and LEGAL_MODEL_ATTR_RE.search(clean))
        has_norm_projection = bool(clean and NORM_PROJECTION_ATTR_RE.search(clean))
        has_support_attr = bool(clean and SUPPORT_LEGAL_ATTR_RE.search(clean))
        has_enum_mapping = bool(clean and ENUM_MAPPING_TOKEN_RE.search(clean))

        bound_articles: dict[str, set[str]] = defaultdict(set)
        bound_editions: dict[str, set[str]] = defaultdict(set)
        if include_bindings and clean:
            if masked and ".registered" in clean:
                for rm in REGISTERED_PROVISION_RE.finditer(raw):
                    if masked[rm.start() : rm.start() + 11] != ".registered":
                        continue
                    rlaw = rm["law"]
                    if rm["ed"]:
                        bound_editions[rlaw].add(rm["ed"])
                    if rm["ord"]:
                        bound_articles[rlaw].add(_article_key_from_parts(int(rm["ord"])))
                    elif rm["ins_b"]:
                        bound_articles[rlaw].add(_article_key_from_parts(int(rm["ins_b"]), int(rm["ins_s"])))
                    elif rm["plain"]:
                        bound_articles[rlaw].add(_article_key_from_parts(int(rm["plain"])))
                    else:
                        bound_articles[rlaw].add("body")
            if masked and "inEdition" in clean:
                for im in IN_EDITION_PROVISION_RE.finditer(raw):
                    if masked[im.start() : im.start() + 9] != "inEdition":
                        continue
                    ilaw = im["law"]
                    if im["ed"]:
                        bound_editions[ilaw].add(im["ed"])
                    ord_v = im["ord"] or im["ord2"] or im["plain"]
                    ins_b = im["ins_b"] or im["ins_b2"]
                    ins_s = im["ins_s"] or im["ins_s2"]
                    if ord_v:
                        bound_articles[ilaw].add(_article_key_from_parts(int(ord_v)))
                    elif ins_b and ins_s:
                        bound_articles[ilaw].add(_article_key_from_parts(int(ins_b), int(ins_s)))
                    else:
                        bound_articles[ilaw].add("body")
            if masked and "cn_" in raw:
                for em in EDITION_REF_TUPLE_RE.finditer(raw):
                    if masked[em.start()] == "⟨":
                        bound_editions[em["law"]].add(em["ed"])
            if family_to_law:
                for fm in FAMILY_SOURCE_CALL_RE.finditer(clean):
                    fname = fm["fam"]
                    flaw = family_to_law.get(fname)
                    if not flaw:
                        continue
                    ed_info = family_ctor_editions.get(fname, {}).get(fm["ed_ctor"])
                    if ed_info:
                        bound_editions[ed_info[0]].add(ed_info[1])
                    ord_v = fm["ord"] or fm["ord2"] or fm["plain"]
                    ins_b = fm["ins_b"] or fm["ins_b2"]
                    ins_s = fm["ins_s"] or fm["ins_s2"]
                    if ord_v:
                        bound_articles[flaw].add(_article_key_from_parts(int(ord_v)))
                    elif ins_b and ins_s:
                        bound_articles[flaw].add(_article_key_from_parts(int(ins_b), int(ins_s)))
                for vm in VERSIONED_AT_CALL_RE.finditer(clean):
                    fname = vm["fam"]
                    flaw = family_to_law.get(fname)
                    if not flaw:
                        continue
                    for am in AT_ARTICLE_RE.finditer(vm.group(0)):
                        ed_info = family_ctor_editions.get(fname, {}).get(am["ed_ctor"])
                        if ed_info:
                            bound_editions[ed_info[0]].add(ed_info[1])
                        ord_v = am["ord"] or am["ord2"] or am["plain"]
                        ins_b = am["ins_b"] or am["ins_b2"]
                        ins_s = am["ins_s"] or am["ins_s2"]
                        if ord_v:
                            bound_articles[flaw].add(_article_key_from_parts(int(ord_v)))
                        elif ins_b and ins_s:
                            bound_articles[flaw].add(_article_key_from_parts(int(ins_b), int(ins_s)))

        linked_laws = sorted(
            set(mod_to_laws.get(mod_name, set())) | set(bound_articles.keys()) | set(bound_editions.keys())
        )
        modules.append({
            "module": mod_name,
            "path": path.relative_to(root).as_posix(),
            "department": dept,
            "migrated": has_legal_model,
            "has_norm_projection": has_norm_projection,
            "has_enumeration_mapping": has_enum_mapping,
            "support_only": (not has_legal_model) and has_support_attr,
            "linked_laws": linked_laws,
            "bound_articles": {k: sorted(v, key=_article_sort_key) for k, v in bound_articles.items()},
            "bound_editions": {k: sorted(v) for k, v in bound_editions.items()},
            "_raw": raw,
        })

    return modules, family_to_law


def _extract_mentioned_articles_from_text(raw: str, live_keys: set[str]) -> set[str]:
    """Extract live article keys mentioned in docblocks/comments of a file for a matched statute."""
    mentioned: set[str] = set()
    for match in DOC_ARTICLE_SPAN_RE.finditer(raw):
        a1 = parsers.parse_cn_numeral(match["a1"])
        if not a1:
            continue
        s1 = parsers.parse_cn_numeral(match["s1"]) if match["s1"] else 0
        if match["a2"]:
            a2 = parsers.parse_cn_numeral(match["a2"])
            s2 = parsers.parse_cn_numeral(match["s2"]) if match["s2"] else 0
            if a2 and a1 <= a2 and (a2 - a1) <= 120 and s1 == 0 and s2 == 0:
                for num in range(a1, a2 + 1):
                    key = str(num)
                    if key in live_keys:
                        mentioned.add(key)
                continue
        key = _article_key_from_parts(a1, s1 or 0)
        if key in live_keys:
            mentioned.add(key)
    return mentioned


def _file_mentions_statute(mod: dict[str, Any], statute: dict[str, Any]) -> bool:
    return _raw_mentions_statute(mod["_raw"], mod["department"], statute, mod["linked_laws"])


def scan_summary(*, root: Path = ROOT) -> dict[str, Any]:
    """Compute full national NormVerify readiness summary across all 300 statutes."""
    statutes = _load_statutes(root)
    conclusions_doc = _load_conclusions(root)
    conclusion_rows = conclusions_doc.get("articles", [])

    sections_by_law: dict[str, dict[str, dict[str, Any]]] = {}
    live_keys_by_law: dict[str, set[str]] = {}
    for st in statutes:
        secs = _scan_skeleton_statute(root, st)
        sections_by_law[st["law_id"]] = secs
        live_keys_by_law[st["law_id"]] = {v["article"] for v in secs.values()}

    verified_corpora = _discover_verified_corpora(root, statutes, live_keys_by_law)
    cov_diags: list[dict[str, Any]] = []
    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root, diagnostics=cov_diags)
    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws, include_bindings=False)

    # Current conclusions breakdown (merged with live registration shards & generated leaves)
    by_law_meta = {s["law_id"]: s for s in statutes}
    live_gt = _scan_live_normverify_ground_truth(root, by_law_meta, live_keys_by_law)
    complete_numbered: set[tuple[str, str]] = set()
    partial_numbered: set[tuple[str, str]] = set()
    source_unavail_numbered: set[tuple[str, str]] = set()
    status_counter = Counter()
    for row in conclusion_rows:
        st_name = row.get("status", "unknown")
        status_counter[st_name] += 1
        law = row.get("law")
        meta = by_law_meta.get(law)
        if not meta or not row.get("currentSnapshot") or row.get("snapshotSha256") != meta.get("sha256"):
            continue
        if type(row.get("article")) is not int or row["article"] <= 0:
            continue
        akey = _article_key_from_parts(row["article"], int(row.get("suffix", 0)))
        if akey not in (live_keys_by_law.get(law, set()) - {"body"}):
            continue
        if st_name == "complete":
            complete_numbered.add((law, akey))
        elif st_name == "partial":
            partial_numbered.add((law, akey))
        elif st_name == "sourceUnavailable":
            source_unavail_numbered.add((law, akey))

    # Leaf inventories report mappings and projections, not verified records
    # or all material positions required by full_article_conclusion().
    for lid, akeys in live_gt["mapped_articles_by_law"].items():
        for akey in akeys:
            if (lid, akey) not in complete_numbered and (lid, akey) not in source_unavail_numbered:
                partial_numbered.add((lid, akey))

    # Extraction stats across all 300 laws
    extraction_totals = Counter()
    total_compiled_norms = 0
    corpus_quote_stats = Counter()

    for st in statutes:
        lid = st["law_id"]
        secs = sections_by_law[lid]
        norms_by_art = _scan_norm_statute(root, st, secs, include_structured_lists=False)
        corpus_info = verified_corpora.get(lid)
        is_full_corpus = bool(corpus_info and corpus_info["status"].startswith("full_"))

        for sec in secs.values():
            akey = sec["article"]
            item_rows = norms_by_art.get(akey, [])
            total_compiled_norms += sum(len(r["rules"]) for r in item_rows if r["read"])
            if akey == "body":
                extraction_totals["unnumbered_bodies"] += 1
                continue
            extraction_totals["numbered_live_articles"] += 1
            c_art = corpus_info["articles"].get(akey) if corpus_info else None
            tri = _triage_single_article(sec, item_rows, c_art)
            if tri["has_readable_records"]:
                extraction_totals["articles_with_readable_records"] += 1
            if tri["missing_paragraphs"]:
                extraction_totals["missing_paragraph_articles"] += 1
            if tri["truncated_items"]:
                extraction_totals["truncated_item_articles"] += 1
            if tri["duplicate_quotes"]:
                extraction_totals["duplicate_quote_articles"] += 1
            if tri["has_penalty_or_effect"]:
                extraction_totals["penalty_or_effect_articles"] += 1
            if tri["non_verbatim_who"]:
                extraction_totals["non_verbatim_who_articles"] += 1
            if tri["non_verbatim_what"]:
                extraction_totals["non_verbatim_what_articles"] += 1
            extraction_totals[tri["triage_tier"]] += 1

            if is_full_corpus and tri["corpus_quote_coverage"] and tri["corpus_quote_coverage"]["corpus_available"]:
                qc = tri["corpus_quote_coverage"]
                corpus_quote_stats["verified_full_corpus_articles"] += 1
                if qc["quote_gap_chars"] == 0 and qc["unlocated_quotes"] == 0:
                    corpus_quote_stats["quote_clean_articles"] += 1
                else:
                    corpus_quote_stats["quote_gap_articles"] += 1
                    if qc["unlocated_quotes"] > 0:
                        corpus_quote_stats["unlocated_quote_articles"] += 1

    # Corpus law counts
    full_manifest_laws = sorted(lid for lid, info in verified_corpora.items() if info["status"] == "full_manifest")
    full_consolidated_laws = sorted(lid for lid, info in verified_corpora.items() if info["status"] == "full_consolidated")
    partial_manifest_laws = sorted(lid for lid, info in verified_corpora.items() if info["status"].startswith("partial_"))
    all_full_corpus_laws = sorted(set(full_manifest_laws) | set(full_consolidated_laws))

    # Semantics module breakdown by department
    all_depts = sorted({s["department_en"] for s in statutes} | {m["department"] for m in semantics_modules})
    sem_by_dept: dict[str, dict[str, int]] = {}
    for dept in all_depts:
        d_mods = [m for m in semantics_modules if m["department"] == dept]
        if not d_mods and dept not in {s["department_en"] for s in statutes}:
            continue
        migrated = sum(1 for m in d_mods if m["migrated"])
        with_proj = sum(1 for m in d_mods if m["migrated"] and m["has_norm_projection"])
        without_proj = sum(1 for m in d_mods if m["migrated"] and not m["has_norm_projection"])
        without_proj_with_map = sum(
            1 for m in d_mods if m["migrated"] and not m["has_norm_projection"] and m["has_enumeration_mapping"]
        )
        unmigrated = sum(1 for m in d_mods if not m["migrated"])
        support_only = sum(1 for m in d_mods if m["support_only"])
        sem_by_dept[dept] = {
            "total": len(d_mods),
            "migrated": migrated,
            "migrated_with_projection": with_proj,
            "migrated_without_projection": without_proj,
            "migrated_without_projection_with_mapping": without_proj_with_map,
            "unmigrated": unmigrated,
            "actionable_unmigrated": unmigrated - support_only,
            "support_only": support_only,
        }

    total_numbered = extraction_totals["numbered_live_articles"]
    covered_count = len(complete_numbered)
    reg_laws_in_catalog = live_gt["registered_laws"] & set(by_law_meta.keys())

    return {
        "national_totals": {
            "live_statutes": len(statutes),
            "numbered_live_articles": total_numbered,
            "unnumbered_bodies": extraction_totals["unnumbered_bodies"],
            "compiled_norms": total_compiled_norms,
            "registered_semantic_coverage_articles": len(art_to_cov_mods),
        },
        "live_registrations": {
            "registered_statutes": len(reg_laws_in_catalog),
            "unregistered_statutes": len(statutes) - len(reg_laws_in_catalog),
            "registration_shards": live_gt["shard_count"],
            "generated_leaf_files": len(live_gt["leaf_files"]),
            "text_mapping_rows": sum(live_gt["text_mapping_rows_by_law"].values()),
            "typed_projection_rows": sum(live_gt["typed_projection_rows_by_law"].values()),
            "projected_articles": sum(len(v) for v in live_gt["projected_articles_by_law"].values()),
            "projected_clean_articles": sum(len(v) for v in live_gt["projected_clean_articles_by_law"].values()),
            "malformed_leaf_records": len(live_gt["leaf_diagnostics"]),
            "leaf_diagnostics": live_gt["leaf_diagnostics"],
            "malformed_coverage_records": len(cov_diags),
            "coverage_diagnostics": cov_diags,
        },
        "conclusions": {
            "complete": covered_count,
            "coverage_pct": round((covered_count / total_numbered * 100.0), 4) if total_numbered else 0.0,
            "partial": len(partial_numbered),
            "sourceUnavailable": status_counter.get("sourceUnavailable", 0),
            "sourceUnavailable_numbered": len(source_unavail_numbered),
            "observed_conclusions": len(conclusion_rows),
        },
        "corpus_full_texts": {
            "total_full_text_laws": len(all_full_corpus_laws),
            "total_full_text_articles": sum(len(live_keys_by_law[lid] - {"body"}) for lid in all_full_corpus_laws),
            "manifest_full_text_laws": len(full_manifest_laws),
            "manifest_full_text_law_ids": full_manifest_laws,
            "consolidated_full_text_laws": len(full_consolidated_laws),
            "consolidated_full_text_law_ids": full_consolidated_laws,
            "partial_corpus_laws": len(partial_manifest_laws),
            "partial_corpus_law_ids": partial_manifest_laws,
        },
        "extraction_cleanliness": {
            "articles_with_readable_records": extraction_totals["articles_with_readable_records"],
            "missing_paragraph_articles": extraction_totals["missing_paragraph_articles"],
            "truncated_item_articles": extraction_totals["truncated_item_articles"],
            "duplicate_quote_articles": extraction_totals["duplicate_quote_articles"],
            "penalty_or_effect_articles": extraction_totals["penalty_or_effect_articles"],
            "non_verbatim_who_articles": extraction_totals["non_verbatim_who_articles"],
            "non_verbatim_what_articles": extraction_totals["non_verbatim_what_articles"],
            "tier_a_strict_clean": extraction_totals["tier_a_strict_clean"],
            "tier_a_combinator_clean": extraction_totals["tier_a_combinator_clean"],
            "tier_b_penalty_or_effect": extraction_totals["tier_b_penalty_or_effect"],
            "tier_d_needs_reextraction": extraction_totals["tier_d_needs_reextraction"],
            "verified_full_corpus_articles": corpus_quote_stats["verified_full_corpus_articles"],
            "verified_corpus_quote_clean_articles": corpus_quote_stats["quote_clean_articles"],
            "verified_corpus_quote_gap_articles": corpus_quote_stats["quote_gap_articles"],
            "verified_corpus_unlocated_quote_articles": corpus_quote_stats["unlocated_quote_articles"],
        },
        "semantics_modules": {
            "total": len(semantics_modules),
            "migrated": sum(v["migrated"] for v in sem_by_dept.values()),
            "migrated_with_projection": sum(v["migrated_with_projection"] for v in sem_by_dept.values()),
            "migrated_without_projection": sum(v["migrated_without_projection"] for v in sem_by_dept.values()),
            "migrated_without_projection_with_mapping": sum(
                v["migrated_without_projection_with_mapping"] for v in sem_by_dept.values()
            ),
            "unmigrated": sum(v["unmigrated"] for v in sem_by_dept.values()),
            "actionable_unmigrated": sum(v["actionable_unmigrated"] for v in sem_by_dept.values()),
            "support_only": sum(v["support_only"] for v in sem_by_dept.values()),
            "by_department": sem_by_dept,
        },
    }


def rank_high_yield(
    *,
    department: str | None = None,
    top: int = 25,
    root: Path = ROOT,
) -> dict[str, Any]:
    """Rank statutes and verified-corpus chapters best suited for immediate parallel verification."""
    statutes = _load_statutes(root)
    valid_depts = sorted({s["department_en"] for s in statutes})
    if department and department not in valid_depts:
        raise ValueError(f"Unknown --department {department!r}; choose from {', '.join(valid_depts)}")
    if top < 0:
        raise ValueError("--top must be >= 0")

    conclusions_doc = _load_conclusions(root)
    by_law_meta = {s["law_id"]: s for s in statutes}

    target_statutes = [s for s in statutes if not department or s["department_en"] == department]
    sections_by_law: dict[str, dict[str, dict[str, Any]]] = {}
    live_keys_by_law: dict[str, set[str]] = {}
    for st in target_statutes:
        secs = _scan_skeleton_statute(root, st)
        sections_by_law[st["law_id"]] = secs
        live_keys_by_law[st["law_id"]] = {v["article"] for v in secs.values()}

    verified_corpora = _discover_verified_corpora(root, target_statutes, live_keys_by_law)
    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root)
    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws)

    complete_by_law: dict[str, set[str]] = defaultdict(set)
    source_unavail_by_law: dict[str, set[str]] = defaultdict(set)
    partial_by_law: dict[str, set[str]] = defaultdict(set)
    live_gt = _scan_live_normverify_ground_truth(root, by_law_meta, live_keys_by_law)
    for row in conclusions_doc.get("articles", []):
        law = row.get("law")
        meta = by_law_meta.get(law)
        if not meta or not row.get("currentSnapshot") or row.get("snapshotSha256") != meta.get("sha256"):
            continue
        if type(row.get("article")) is not int or row["article"] <= 0:
            continue
        akey = _article_key_from_parts(row["article"], int(row.get("suffix", 0)))
        if akey not in (live_keys_by_law.get(law, set()) - {"body"}):
            continue
        if row.get("status") == "complete":
            complete_by_law[law].add(akey)
        elif row.get("status") == "sourceUnavailable":
            source_unavail_by_law[law].add(akey)
        elif row.get("status") == "partial":
            partial_by_law[law].add(akey)

    for lid, akeys in live_gt["mapped_articles_by_law"].items():
        partial_by_law[lid].update(akeys - complete_by_law[lid] - source_unavail_by_law[lid])

    migrated_mods_by_law: dict[str, int] = Counter()
    unmigrated_mods_by_law: dict[str, int] = Counter()
    for mod in semantics_modules:
        for lid in mod["linked_laws"]:
            if mod["migrated"]:
                migrated_mods_by_law[lid] += 1
            elif not mod["support_only"]:
                unmigrated_mods_by_law[lid] += 1

    statute_rows: list[dict[str, Any]] = []
    chapter_rows: list[dict[str, Any]] = []

    for st in statutes:
        if department and st["department_en"] != department:
            continue
        lid = st["law_id"]
        secs = sections_by_law[lid]
        live_numbered = sorted(live_keys_by_law[lid] - {"body"}, key=_article_sort_key)
        if not live_numbered:
            continue

        norms_by_art = _scan_norm_statute(root, st, secs, include_structured_lists=False)
        corpus_info = verified_corpora.get(lid)
        corpus_status = corpus_info["status"] if corpus_info else "none"
        corpus_articles = corpus_info["articles"] if corpus_info else {}

        sec_by_akey = {v["article"]: v for v in secs.values() if v["article"] != "body"}
        art_triage: dict[str, dict[str, Any]] = {}
        extracted_records = 0
        strict_clean = 0
        combinator_clean = 0
        penalty_effect_clean = 0
        needs_reextract = 0
        truncated_count = 0
        dup_quote_count = 0
        missing_para_count = 0
        corpus_clean_count = 0
        corpus_gap_count = 0
        corpus_unlocated_count = 0

        for akey in live_numbered:
            sec = sec_by_akey[akey]
            c_art = corpus_articles.get(akey)
            tri = _triage_single_article(sec, norms_by_art.get(akey, []), c_art)
            art_triage[akey] = tri
            extracted_records += tri["record_count"]
            if tri["missing_paragraphs"]:
                missing_para_count += 1
            if tri["truncated_items"]:
                truncated_count += 1
            if tri["duplicate_quotes"]:
                dup_quote_count += 1
            if tri["triage_tier"] == "tier_a_strict_clean":
                strict_clean += 1
            elif tri["triage_tier"] == "tier_a_combinator_clean":
                combinator_clean += 1
            elif tri["triage_tier"] == "tier_b_penalty_or_effect":
                penalty_effect_clean += 1
            else:
                needs_reextract += 1

            qc = tri["corpus_quote_coverage"]
            if qc and qc["corpus_available"]:
                if qc["quote_gap_chars"] == 0 and qc["unlocated_quotes"] == 0:
                    corpus_clean_count += 1
                else:
                    corpus_gap_count += 1
                    if qc["unlocated_quotes"] > 0:
                        corpus_unlocated_count += 1

        complete_set = complete_by_law[lid]
        ready_today_keys = [
            k for k in live_numbered
            if k not in complete_set and art_triage[k]["triage_tier"] in ("tier_a_strict_clean", "tier_a_combinator_clean")
        ]
        ready_with_pe_keys = [
            k for k in live_numbered
            if k not in complete_set and art_triage[k]["triage_tier"] == "tier_b_penalty_or_effect"
        ]
        reg_cov_count = sum(1 for k in live_numbered if (lid, k) in art_to_cov_mods)
        clean_ratio = round((strict_clean + combinator_clean) / len(live_numbered), 4)

        is_full_corpus = corpus_status.startswith("full_")
        is_partial_corpus = corpus_status.startswith("partial_")
        # Priority score: full corpus with remaining ready articles first, then existing migrated models,
        # then partial corpus, then high clean-ratio laws
        corpus_tier = (
            3 if (is_full_corpus and (ready_today_keys or ready_with_pe_keys))
            else 2 if (is_partial_corpus and ready_today_keys)
            else 1 if (not is_full_corpus and (migrated_mods_by_law[lid] > 0 or len(source_unavail_by_law[lid]) > 0))
            else 0
        )

        row_obj = {
            "law_id": lid,
            "short_title": st["short_title"],
            "title_zh": st["title_zh"],
            "department_en": st["department_en"],
            "effective_date": st["effective_date"],
            "corpus_status": corpus_status,
            "corpus_ids": corpus_info["corpus_ids"] if corpus_info else [],
            "live_numbered_articles": len(live_numbered),
            "extracted_record_count": extracted_records,
            "already_complete_articles": len(complete_set),
            "source_unavailable_articles": len(source_unavail_by_law[lid]),
            "partial_articles": len(partial_by_law[lid]),
            "remaining_ready_today_articles": len(ready_today_keys),
            "remaining_penalty_or_effect_articles": len(ready_with_pe_keys),
            "strict_clean_articles": strict_clean,
            "combinator_clean_articles": combinator_clean,
            "needs_reextraction_articles": needs_reextract,
            "truncated_item_articles": truncated_count,
            "duplicate_quote_articles": dup_quote_count,
            "missing_paragraph_articles": missing_para_count,
            "clean_ratio": clean_ratio,
            "corpus_quote_clean_articles": corpus_clean_count if corpus_info else None,
            "corpus_quote_gap_articles": corpus_gap_count if corpus_info else None,
            "corpus_unlocated_quote_articles": corpus_unlocated_count if corpus_info else None,
            "migrated_semantics_modules": migrated_mods_by_law[lid],
            "unmigrated_semantics_modules": unmigrated_mods_by_law[lid],
            "registered_coverage_articles": reg_cov_count,
            "is_registered": lid in live_gt["registered_laws"],
            "live_text_mapping_rows": live_gt["text_mapping_rows_by_law"].get(lid, 0),
            "live_typed_projection_rows": live_gt["typed_projection_rows_by_law"].get(lid, 0),
            "live_projected_articles": len(live_gt["projected_articles_by_law"].get(lid, set())),
            "_sort_key": (
                -corpus_tier,
                -(1 if len(source_unavail_by_law[lid]) > 0 else 0),
                -migrated_mods_by_law[lid],
                -clean_ratio,
                -len(ready_today_keys),
                lid,
            ),
        }
        statute_rows.append(row_obj)

        if corpus_info and corpus_info["chapters"]:
            for chap in corpus_info["chapters"]:
                ckeys = [k for k in chap["article_keys"] if k in art_triage]
                if not ckeys:
                    continue
                c_ready = sum(
                    1 for k in ckeys
                    if k not in complete_set
                    and art_triage[k]["triage_tier"] in ("tier_a_strict_clean", "tier_a_combinator_clean")
                )
                c_complete = sum(1 for k in ckeys if k in complete_set)
                c_gaps = sum(
                    1 for k in ckeys
                    if art_triage[k]["corpus_quote_coverage"]
                    and (
                        art_triage[k]["corpus_quote_coverage"]["quote_gap_chars"] > 0
                        or art_triage[k]["corpus_quote_coverage"]["unlocated_quotes"] > 0
                    )
                )
                c_recs = sum(art_triage[k]["record_count"] for k in ckeys)
                if c_ready == 0 and c_complete == len(ckeys):
                    continue
                c_clean_ratio = round((len(ckeys) - c_gaps) / len(ckeys), 4)
                chapter_rows.append({
                    "law_id": lid,
                    "short_title": st["short_title"],
                    "department_en": st["department_en"],
                    "chapter": chap["chapter"],
                    "start_article": ckeys[0],
                    "end_article": ckeys[-1],
                    "live_numbered_articles": len(ckeys),
                    "extracted_record_count": c_recs,
                    "already_complete_articles": c_complete,
                    "remaining_ready_today_articles": c_ready,
                    "quote_gap_articles": c_gaps,
                    "clean_ratio": c_clean_ratio,
                    "_sort_key": (
                        -(1 if is_full_corpus else 0),
                        -c_clean_ratio,
                        -c_ready,
                        lid,
                        _article_sort_key(ckeys[0]),
                    ),
                })

    statute_rows.sort(key=lambda r: r["_sort_key"])
    chapter_rows.sort(key=lambda r: r["_sort_key"])

    for idx, row in enumerate(statute_rows, 1):
        row.pop("_sort_key", None)
        row["rank"] = idx
    for idx, row in enumerate(chapter_rows, 1):
        row.pop("_sort_key", None)
        row["rank"] = idx

    if top > 0:
        statute_rows = statute_rows[:top]
        chapter_rows = chapter_rows[:top]

    return {
        "department_filter": department,
        "top": top,
        "ranked_statutes": statute_rows,
        "ranked_chapters": chapter_rows,
    }


def law_readiness_report(
    law_id: str,
    bounds: list[str] | None = None,
    *,
    root: Path = ROOT,
) -> dict[str, Any]:
    """Return per-article NormVerify readiness breakdown for a single national statute."""
    statutes = _load_statutes(root)
    by_law_id = {s["law_id"]: s for s in statutes}
    statute = by_law_id.get(law_id)
    if statute is None:
        raise ValueError(f"Unknown national law {law_id}")

    secs = _scan_skeleton_statute(root, statute)
    sec_by_akey = {v["article"]: v for v in secs.values()}
    ordered_keys = sorted(sec_by_akey.keys(), key=_article_sort_key)
    if not ordered_keys:
        raise ValueError(f"No live articles found for {law_id}")

    if bounds:
        first, last = bounds
        for endpoint in bounds:
            if endpoint not in sec_by_akey:
                raise ValueError(f"Unknown live article {law_id} / {endpoint}")
        start_i, end_i = ordered_keys.index(first), ordered_keys.index(last)
        if start_i > end_i:
            raise ValueError("Article range is reversed")
        selected_keys = ordered_keys[start_i : end_i + 1]
    else:
        selected_keys = ordered_keys

    live_keys_by_law = {law_id: set(ordered_keys)}
    verified_corpora = _discover_verified_corpora(root, [statute], live_keys_by_law, only_law_id=law_id)
    corpus_info = verified_corpora.get(law_id)
    corpus_articles = corpus_info["articles"] if corpus_info else {}

    norms_by_art = _scan_norm_statute(root, statute, secs, include_structured_lists=True)

    # Current conclusions map for this law (merged with live registration shards & generated leaves)
    conclusions_doc = _load_conclusions(root)
    live_gt = _scan_live_normverify_ground_truth(root, {law_id: statute}, live_keys_by_law)
    conclusions_by_akey: dict[str, dict[str, Any]] = {}
    for row in conclusions_doc.get("articles", []):
        if row.get("law") != law_id:
            continue
        if not row.get("currentSnapshot") or row.get("snapshotSha256") != statute.get("sha256"):
            continue
        art_no = row.get("article")
        if type(art_no) is int:
            akey = _article_key_from_parts(art_no, int(row.get("suffix", 0)))
            conclusions_by_akey[akey] = row

    live_mapped_set = live_gt["mapped_articles_by_law"].get(law_id, set())
    if law_id in live_gt["registered_laws"]:
        for akey in live_mapped_set:
            leaf_owners = sorted(live_gt["owners_by_law_article"].get((law_id, akey), set()))
            if not leaf_owners:
                continue
            existing = conclusions_by_akey.get(akey)
            if existing is None:
                conclusions_by_akey[akey] = {
                    "law": law_id,
                    "status": "partial",
                    "owners": leaf_owners,
                    "source": "generated_leaf",
                }
            else:
                merged_owners = sorted(set(existing.get("owners", [])) | set(leaf_owners))
                # Preserve explicit current-snapshot verdicts (`partial` / `sourceUnavailable`) from conclusions.json
                conclusions_by_akey[akey] = {**existing, "owners": merged_owners}

    # Candidate CnLaw/Semantics files covering or mentioning articles of this law
    cov_diags: list[dict[str, Any]] = []
    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root, diagnostics=cov_diags)
    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws, only_statute=statute)
    all_live_set = set(ordered_keys)

    candidates_by_akey: dict[str, dict[str, dict[str, Any]]] = defaultdict(dict)
    statute_level_candidates: list[dict[str, Any]] = []

    for mod in semantics_modules:
        mname = mod["module"]
        bound_for_law = set(mod["bound_articles"].get(law_id, []))
        mentions_law = _file_mentions_statute(mod, statute)
        if not bound_for_law and not mentions_law and law_id not in mod["linked_laws"]:
            continue

        mentioned_arts = _extract_mentioned_articles_from_text(mod["_raw"], all_live_set) if mentions_law else set()

        def register_candidate(akey: str, reason: str) -> None:
            entry = candidates_by_akey[akey].setdefault(
                mname,
                {
                    "module": mname,
                    "path": mod["path"],
                    "migrated": mod["migrated"],
                    "has_norm_projection": mod["has_norm_projection"],
                    "evidence": [],
                },
            )
            if reason not in entry["evidence"]:
                entry["evidence"].append(reason)

        for akey in bound_for_law:
            if akey in sec_by_akey:
                register_candidate(akey, "source_binding")
        for akey in mentioned_arts:
            register_candidate(akey, "title_article_mention")

        if mentions_law and not bound_for_law and not mentioned_arts and not mod["support_only"]:
            statute_level_candidates.append({
                "module": mname,
                "path": mod["path"],
                "migrated": mod["migrated"],
                "has_norm_projection": mod["has_norm_projection"],
            })

    for akey in selected_keys:
        for mname in art_to_cov_mods.get((law_id, akey), []):
            mod_match = next((m for m in semantics_modules if m["module"] == mname), None)
            entry = candidates_by_akey[akey].setdefault(
                mname,
                {
                    "module": mname,
                    "path": mod_match["path"] if mod_match else mname.replace(".", "/") + ".lean",
                    "migrated": mod_match["migrated"] if mod_match else False,
                    "has_norm_projection": mod_match["has_norm_projection"] if mod_match else False,
                    "evidence": [],
                },
            )
            if "semantic_coverage" not in entry["evidence"]:
                entry["evidence"].append("semantic_coverage")

        conc = conclusions_by_akey.get(akey)
        if conc:
            for owner in conc.get("owners", []):
                mod_match = next((m for m in semantics_modules if m["module"] == owner), None)
                entry = candidates_by_akey[akey].setdefault(
                    owner,
                    {
                        "module": owner,
                        "path": mod_match["path"] if mod_match else owner.replace(".", "/") + ".lean",
                        "migrated": mod_match["migrated"] if mod_match else True,
                        "has_norm_projection": mod_match["has_norm_projection"] if mod_match else False,
                        "evidence": [],
                    },
                )
                if "norm_verify_owner" not in entry["evidence"]:
                    entry["evidence"].append("norm_verify_owner")

    articles_out: list[dict[str, Any]] = []
    tier_counts = Counter()
    conclusion_counts = Counter()

    for akey in selected_keys:
        sec = sec_by_akey[akey]
        c_art = corpus_articles.get(akey)
        tri = _triage_single_article(sec, norms_by_art.get(akey, []), c_art, check_clause_omissions=True)
        conc = conclusions_by_akey.get(akey)
        c_status = conc["status"] if conc else "unobserved"
        tri["current_conclusion"] = c_status
        tri["conclusion_owners"] = conc.get("owners", []) if conc else []
        cands = sorted(
            candidates_by_akey.get(akey, {}).values(),
            key=lambda c: (not c["migrated"], not c["has_norm_projection"], c["module"]),
        )
        tri["semantics_candidates"] = cands
        tier_counts[tri["triage_tier"]] += 1
        conclusion_counts[c_status] += 1
        articles_out.append(tri)

    return {
        "law_id": law_id,
        "short_title": statute["short_title"],
        "title_zh": statute["title_zh"],
        "department_en": statute["department_en"],
        "effective_date": statute["effective_date"],
        "corpus_status": corpus_info["status"] if corpus_info else "none",
        "corpus_ids": corpus_info["corpus_ids"] if corpus_info else [],
        "is_registered": law_id in live_gt["registered_laws"],
        "registered_editions": live_gt["registered_editions_by_law"].get(law_id, []),
        "live_text_mapping_rows": live_gt["text_mapping_rows_by_law"].get(law_id, 0),
        "live_typed_projection_rows": live_gt["typed_projection_rows_by_law"].get(law_id, 0),
        "leaf_diagnostics": [
            d for d in live_gt["leaf_diagnostics"] if d["law_id"] in (None, law_id)
        ],
        "coverage_diagnostics": [
            d for d in cov_diags if d["law_id"] in (None, law_id)
        ],
        "selected_article_count": len(articles_out),
        "tier_summary": dict(sorted(tier_counts.items())),
        "conclusion_summary": dict(sorted(conclusion_counts.items())),
        "statute_level_semantics_candidates": statute_level_candidates,
        "articles": articles_out,
    }


def list_unmigrated_semantics(
    *,
    department: str | None = None,
    top: int = 0,
    root: Path = ROOT,
) -> dict[str, Any]:
    """List CnLaw/Semantics/**/*.lean modules lacking `@[legal_model]` bindings."""
    statutes = _load_statutes(root)
    sections_by_law = {s["law_id"]: _scan_skeleton_statute(root, s) for s in statutes}
    live_keys_by_law = {lid: {v["article"] for v in secs.values()} for lid, secs in sections_by_law.items()}
    verified_corpora = _discover_verified_corpora(root, statutes, live_keys_by_law)
    full_corpus_laws = {lid for lid, info in verified_corpora.items() if info["status"].startswith("full_")}

    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root)
    cov_art_counts: dict[str, int] = Counter()
    for (_, _), mods in art_to_cov_mods.items():
        for mname in mods:
            cov_art_counts[mname] += 1

    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws)
    valid_depts = sorted({s["department_en"] for s in statutes} | set(sync_registry.SEMANTICS_DEPARTMENTS) | {m["department"] for m in semantics_modules})
    if department and department not in valid_depts:
        raise ValueError(f"Unknown --department {department!r}; choose from {', '.join(valid_depts)}")
    if top < 0:
        raise ValueError("--top must be >= 0")

    rows: list[dict[str, Any]] = []
    for mod in semantics_modules:
        if mod["migrated"]:
            continue
        if department and mod["department"] != department:
            continue
        # Detect any mentioned national statutes even if not yet in data/semantic_coverage/
        mentioned_laws = set(mod["linked_laws"])
        if not mentioned_laws and not mod["support_only"]:
            for st in statutes:
                if _file_mentions_statute(mod, st):
                    mentioned_laws.add(st["law_id"])
        sorted_laws = sorted(mentioned_laws)
        corpus_ready = any(lid in full_corpus_laws for lid in sorted_laws)
        kind = "support_only" if mod["support_only"] else "legacy_unmigrated"
        rows.append({
            "module": mod["module"],
            "path": mod["path"],
            "department": mod["department"],
            "kind": kind,
            "registered_laws": sorted(mod["linked_laws"]),
            "candidate_laws": sorted_laws,
            "registered_article_count": cov_art_counts[mod["module"]],
            "corpus_full_text_ready": corpus_ready,
        })

    rows.sort(
        key=lambda r: (
            1 if r["kind"] == "support_only" else 0,
            not r["corpus_full_text_ready"],
            -r["registered_article_count"],
            r["path"],
        )
    )
    total_unmigrated = len(rows)
    actionable_count = sum(1 for r in rows if r["kind"] == "legacy_unmigrated")
    support_count = sum(1 for r in rows if r["kind"] == "support_only")
    corpus_ready_count = sum(1 for r in rows if r["kind"] == "legacy_unmigrated" and r["corpus_full_text_ready"])

    if top > 0:
        rows = rows[:top]

    return {
        "department_filter": department,
        "total_unmigrated": total_unmigrated,
        "actionable_unmigrated": actionable_count,
        "support_only": support_count,
        "corpus_full_text_ready_modules": corpus_ready_count,
        "modules": rows,
    }


def _check_law_editions_consistency(
    law_id: str,
    law_mods: list[dict[str, Any]],
    expected_edition: str | None,
    registered_editions: list[str] | None = None,
    *,
    authoritative_edition: str | None = None,
) -> tuple[list[str], bool, list[dict[str, Any]]]:
    """Check whether all `CnLaw/Semantics/` modules and registrations for `law_id` agree with the authoritative edition."""
    observed_set: set[str] = set()
    by_mod: list[tuple[str, list[str]]] = []
    for mod in law_mods:
        eds = mod.get("bound_editions", {}).get(law_id, [])
        if eds:
            observed_set.update(eds)
            by_mod.append((mod["module"], eds))
    observed = sorted(observed_set)
    reg_list = list(registered_editions or [])

    warnings: list[dict[str, Any]] = []
    if authoritative_edition and reg_list and authoritative_edition not in reg_list:
        warnings.append(
            {
                "code": "edition_drift_vs_authoritative",
                "authoritative_edition": authoritative_edition,
                "registered_editions": reg_list,
                "message": (
                    f"Registered edition(s) {reg_list} for {law_id} disagree with "
                    f"authoritative edition {authoritative_edition!r}"
                ),
            }
        )
        allowed_set = {authoritative_edition}
        target_edition = authoritative_edition
    else:
        allowed_set = set(reg_list)
        target_edition = authoritative_edition or expected_edition
        if target_edition:
            allowed_set.add(target_edition)

    if len(observed) > 1 and not (allowed_set and set(observed).issubset(allowed_set)):
        warnings.append(
            {
                "code": "mixed_editions",
                "editions": observed,
                "modules": [{"module": m, "editions": eds} for m, eds in by_mod],
                "message": f"Mixed editions detected across Semantics modules for {law_id}: {observed}",
            }
        )
    if target_edition and observed:
        mismatched = [
            {"module": m, "editions": [e for e in eds if e not in allowed_set]}
            for m, eds in by_mod
            if any(e not in allowed_set for e in eds)
        ]
        if mismatched:
            warnings.append(
                {
                    "code": "edition_mismatch_vs_corpus",
                    "expected_edition": target_edition,
                    "authoritative_edition": authoritative_edition,
                    "observed_editions": observed,
                    "mismatched_modules": mismatched,
                    "message": (
                        f"Semantics edition(s) {observed} disagree with expected edition {target_edition!r} "
                        f"in {len(mismatched)} module(s)"
                    ),
                }
            )
    return observed, (len(warnings) == 0), warnings


def list_unregistered_ready(
    *,
    department: str | None = None,
    top: int = 25,
    root: Path = ROOT,
) -> dict[str, Any]:
    """Rank unregistered national laws that have migrated `@[legal_model]` modules, with per-law edition checks."""
    statutes = _load_statutes(root)
    valid_depts = sorted({s["department_en"] for s in statutes})
    if department and department not in valid_depts:
        raise ValueError(f"Unknown --department {department!r}; choose from {', '.join(valid_depts)}")
    if top < 0:
        raise ValueError("--top must be >= 0")

    by_law_meta = {s["law_id"]: s for s in statutes}
    live_keys_by_law: dict[str, set[str]] = {}
    for st in statutes:
        secs = _scan_skeleton_statute(root, st)
        live_keys_by_law[st["law_id"]] = {v["article"] for v in secs.values()}

    live_gt = _scan_live_normverify_ground_truth(root, by_law_meta, live_keys_by_law)
    expected_editions = _load_expected_editions_by_law(root, statutes)
    cov_diags: list[dict[str, Any]] = []
    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root, diagnostics=cov_diags)
    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws, include_bindings=True)

    mods_by_law: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for mod in semantics_modules:
        for lid in mod["linked_laws"]:
            if lid in by_law_meta:
                mods_by_law[lid].append(mod)

    cov_articles_by_law: Counter[str] = Counter()
    for (lid, akey) in art_to_cov_mods:
        if lid in by_law_meta and akey in (live_keys_by_law.get(lid, set()) - {"body"}):
            cov_articles_by_law[lid] += 1

    rows: list[dict[str, Any]] = []
    unregistered_total = 0
    legacy_only_count = 0
    zero_semantics_count = 0

    for st in statutes:
        lid = st["law_id"]
        if department and st["department_en"] != department:
            continue
        if lid in live_gt["registered_laws"]:
            continue
        unregistered_total += 1
        law_mods = mods_by_law.get(lid, [])
        migrated_mods = [m for m in law_mods if m["migrated"]]
        unmigrated_mods = [m for m in law_mods if not m["migrated"] and not m["support_only"]]
        if not migrated_mods:
            if unmigrated_mods:
                legacy_only_count += 1
            else:
                zero_semantics_count += 1
            continue

        exp_info = expected_editions.get(lid)
        exp_ed = exp_info["edition"] if exp_info else None
        obs_eds, ed_consistent, ed_warnings = _check_law_editions_consistency(lid, law_mods, exp_ed)
        migrated_with_map = sum(1 for m in migrated_mods if m["has_enumeration_mapping"])
        migrated_with_proj = sum(1 for m in migrated_mods if m["has_norm_projection"])
        live_numbered_cnt = len(live_keys_by_law[lid] - {"body"})

        rows.append(
            {
                "law_id": lid,
                "short_title": st["short_title"],
                "title_zh": st["title_zh"],
                "department_en": st["department_en"],
                "effective_date": st["effective_date"],
                "expected_edition": exp_ed,
                "corpus_source_ready": exp_info is not None,
                "live_numbered_articles": live_numbered_cnt,
                "migrated_modules_count": len(migrated_mods),
                "migrated_with_projection_count": migrated_with_proj,
                "migrated_without_projection_count": len(migrated_mods) - migrated_with_proj,
                "migrated_with_enum_mapping_count": migrated_with_map,
                "unmigrated_modules_count": len(unmigrated_mods),
                "registered_coverage_articles": cov_articles_by_law[lid],
                "editions_in_semantics": obs_eds,
                "edition_consistent": ed_consistent,
                "edition_warnings": ed_warnings,
                "migrated_modules": sorted(m["module"] for m in migrated_mods),
                "_sort_key": (
                    0 if ed_consistent else 1,
                    0 if exp_info is not None else 1,
                    -len(migrated_mods),
                    -cov_articles_by_law[lid],
                    -migrated_with_map,
                    lid,
                ),
            }
        )

    rows.sort(key=lambda r: r["_sort_key"])
    total_ready = len(rows)
    mixed_edition_count = sum(1 for r in rows if not r["edition_consistent"])
    for idx, row in enumerate(rows, 1):
        row.pop("_sort_key", None)
        row["rank"] = idx
    if top > 0:
        rows = rows[:top]

    return {
        "department_filter": department,
        "top": top,
        "total_unregistered_laws": unregistered_total,
        "total_unregistered_ready_laws": total_ready,
        "mixed_or_mismatched_edition_laws": mixed_edition_count,
        "unregistered_legacy_only_laws": legacy_only_count,
        "unregistered_zero_semantics_laws": zero_semantics_count,
        "malformed_coverage_records": len(cov_diags),
        "coverage_diagnostics": cov_diags,
        "laws": rows,
    }


def list_deepen_registered(
    *,
    department: str | None = None,
    top: int = 25,
    root: Path = ROOT,
) -> dict[str, Any]:
    """List already-registered national laws that still have unprojected migrated `CnLaw/Semantics/` modules."""
    statutes = _load_statutes(root)
    valid_depts = sorted({s["department_en"] for s in statutes})
    if department and department not in valid_depts:
        raise ValueError(f"Unknown --department {department!r}; choose from {', '.join(valid_depts)}")
    if top < 0:
        raise ValueError("--top must be >= 0")

    by_law_meta = {s["law_id"]: s for s in statutes}
    live_keys_by_law: dict[str, set[str]] = {}
    for st in statutes:
        secs = _scan_skeleton_statute(root, st)
        live_keys_by_law[st["law_id"]] = {v["article"] for v in secs.values()}

    live_gt = _scan_live_normverify_ground_truth(root, by_law_meta, live_keys_by_law)
    expected_editions = _load_expected_editions_by_law(root, statutes)
    cov_diags: list[dict[str, Any]] = []
    mod_to_laws, art_to_cov_mods = _load_semantic_coverage_links(root, diagnostics=cov_diags)
    semantics_modules, _ = _scan_semantics_modules(root, statutes, mod_to_laws, include_bindings=True)

    mods_by_law: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for mod in semantics_modules:
        for lid in mod["linked_laws"]:
            if lid in by_law_meta:
                mods_by_law[lid].append(mod)

    cov_articles_by_law: Counter[str] = Counter()
    for (lid, akey) in art_to_cov_mods:
        if lid in by_law_meta and akey in (live_keys_by_law.get(lid, set()) - {"body"}):
            cov_articles_by_law[lid] += 1

    rows: list[dict[str, Any]] = []
    registered_total = 0

    for st in statutes:
        lid = st["law_id"]
        if department and st["department_en"] != department:
            continue
        if lid not in live_gt["registered_laws"]:
            continue
        registered_total += 1
        law_mods = mods_by_law.get(lid, [])
        migrated_mods = [m for m in law_mods if m["migrated"]]
        leaf_proj_mods = live_gt["projected_modules_by_law"].get(lid, set())
        unprojected_mods = [
            m for m in migrated_mods
            if not m["has_norm_projection"] and m["module"] not in leaf_proj_mods
        ]
        if not unprojected_mods:
            continue

        reg_eds = live_gt["registered_editions_by_law"].get(lid, [])
        exp_info = expected_editions.get(lid)
        authoritative_ed = (
            exp_info["edition"]
            if exp_info and exp_info.get("source_kind") == "corpus_national_source_json"
            else None
        )
        inferred_ed = reg_eds[0] if len(reg_eds) == 1 else (exp_info["edition"] if exp_info else None)
        exp_ed = authoritative_ed or inferred_ed
        obs_eds, ed_consistent, ed_warnings = _check_law_editions_consistency(
            lid,
            law_mods,
            exp_ed,
            registered_editions=reg_eds,
            authoritative_edition=authoritative_ed,
        )
        rows.append(
            {
                "law_id": lid,
                "short_title": st["short_title"],
                "title_zh": st["title_zh"],
                "department_en": st["department_en"],
                "authoritative_edition": authoritative_ed,
                "inferred_edition": inferred_ed,
                "expected_edition": exp_ed,
                "registered_editions": reg_eds,
                "live_numbered_articles": len(live_keys_by_law[lid] - {"body"}),
                "live_text_mapping_rows": live_gt["text_mapping_rows_by_law"].get(lid, 0),
                "live_typed_projection_rows": live_gt["typed_projection_rows_by_law"].get(lid, 0),
                "live_projected_articles": len(live_gt["projected_articles_by_law"].get(lid, set())),
                "migrated_modules_count": len(migrated_mods),
                "projected_modules_count": len(migrated_mods) - len(unprojected_mods),
                "unprojected_migrated_modules_count": len(unprojected_mods),
                "unprojected_with_enum_mapping_count": sum(1 for m in unprojected_mods if m["has_enumeration_mapping"]),
                "registered_coverage_articles": cov_articles_by_law[lid],
                "editions_in_semantics": obs_eds,
                "edition_consistent": ed_consistent,
                "edition_warnings": ed_warnings,
                "unprojected_migrated_modules": sorted(m["module"] for m in unprojected_mods),
                "_sort_key": (
                    -len(unprojected_mods),
                    -cov_articles_by_law[lid],
                    lid,
                ),
            }
        )

    rows.sort(key=lambda r: r["_sort_key"])
    total_deepen = len(rows)
    for idx, row in enumerate(rows, 1):
        row.pop("_sort_key", None)
        row["rank"] = idx
    if top > 0:
        rows = rows[:top]

    return {
        "department_filter": department,
        "top": top,
        "total_registered_laws": registered_total,
        "total_laws_needing_deepening": total_deepen,
        "malformed_leaf_records": len(live_gt["leaf_diagnostics"]),
        "leaf_diagnostics": live_gt["leaf_diagnostics"],
        "malformed_coverage_records": len(cov_diags),
        "coverage_diagnostics": cov_diags,
        "laws": rows,
    }


def _print_evidence_diagnostic_warnings(
    leaf_diags: list[dict[str, Any]] | None = None,
    cov_diags: list[dict[str, Any]] | None = None,
) -> None:
    if leaf_diags:
        print(f"WARNING: {len(leaf_diags)} malformed generated leaf marker record(s) skipped:")
        for diag in leaf_diags[:10]:
            print(f"  - {diag['message']}")
    if cov_diags:
        print(f"WARNING: {len(cov_diags)} malformed semantic coverage shard record(s) skipped:")
        for diag in cov_diags[:10]:
            print(f"  - {diag['message']}")


def _print_summary_text(data: dict[str, Any]) -> None:
    nt = data["national_totals"]
    conc = data["conclusions"]
    cf = data["corpus_full_texts"]
    ex = data["extraction_cleanliness"]
    sem = data["semantics_modules"]

    print("=== NormVerify 300-Statute Offline Readiness Summary ===")
    print(
        f"National catalog: {nt['live_statutes']} live statutes | "
        f"{nt['numbered_live_articles']} numbered live articles (+{nt['unnumbered_bodies']} unnumbered bodies) | "
        f"{nt['compiled_norms']} compiled CnLawNational.N norms"
    )
    print(
        f"NormVerify conclusions: {conc['complete']}/{nt['numbered_live_articles']} complete ({conc['coverage_pct']:.2f}%) | "
        f"partial={conc['partial']} | sourceUnavailable={conc['sourceUnavailable']} "
        f"({conc['sourceUnavailable_numbered']} numbered) | observed={conc['observed_conclusions']}"
    )
    if "live_registrations" in data:
        lr = data["live_registrations"]
        print(
            f"Live NormVerify registrations: {lr['registered_statutes']}/{nt['live_statutes']} registered "
            f"({lr['registration_shards']} shards, {lr['generated_leaf_files']} generated leaves, "
            f"{lr['text_mapping_rows']} text-mapping rows, {lr['typed_projection_rows']} typed-projection rows, "
            f"{lr['projected_articles']} projected articles; {lr['unregistered_statutes']} unregistered)"
        )
        _print_evidence_diagnostic_warnings(lr.get("leaf_diagnostics"), lr.get("coverage_diagnostics"))
    print(
        f"Verified corpus full texts: {cf['total_full_text_laws']}/{nt['live_statutes']} laws "
        f"({cf['total_full_text_articles']} numbered articles) — "
        f"{cf['manifest_full_text_laws']} in corpus/manifest.json + "
        f"{cf['consolidated_full_text_laws']} in consolidated sources.json "
        f"(+{cf['partial_corpus_laws']} partial/excerpt laws excluded from full-text count)"
    )
    print(
        f"CnLawNational.N extraction readiness (across {nt['numbered_live_articles']} numbered articles):\n"
        f"  readable={ex['articles_with_readable_records']} | missing_paragraphs={ex['missing_paragraph_articles']} | "
        f"truncated_items={ex['truncated_item_articles']} | duplicate_quotes={ex['duplicate_quote_articles']}\n"
        f"  tier_a_strict_clean={ex['tier_a_strict_clean']} | "
        f"tier_a_combinator_clean={ex['tier_a_combinator_clean']} | "
        f"tier_b_penalty_or_effect={ex['tier_b_penalty_or_effect']} | "
        f"tier_d_needs_reextraction={ex['tier_d_needs_reextraction']}"
    )
    if ex["verified_full_corpus_articles"]:
        print(
            f"Verified full-corpus quote check ({ex['verified_full_corpus_articles']} articles across {cf['total_full_text_laws']} laws): "
            f"quote_clean={ex['verified_corpus_quote_clean_articles']} | "
            f"quote_gaps={ex['verified_corpus_quote_gap_articles']} "
            f"(unlocated_quotes={ex['verified_corpus_unlocated_quote_articles']})"
        )
    print(
        f"\nCnLaw/Semantics modules ({sem['total']} total): "
        f"migrated={sem['migrated']} (with_projection={sem['migrated_with_projection']}, "
        f"without_projection={sem['migrated_without_projection']} [with_mapping={sem['migrated_without_projection_with_mapping']}]) | "
        f"unmigrated={sem['unmigrated']} (actionable={sem['actionable_unmigrated']}, support_only={sem['support_only']})"
    )
    print("department\ttotal\tmigrated\twith_proj\tno_proj\tunmigrated\tactionable_unmig\tsupport_only")
    for dept, counts in sem["by_department"].items():
        print(
            f"{dept}\t{counts['total']}\t{counts['migrated']}\t{counts['migrated_with_projection']}\t"
            f"{counts['migrated_without_projection']}\t{counts['unmigrated']}\t"
            f"{counts['actionable_unmigrated']}\t{counts['support_only']}"
        )


def _print_high_yield_text(data: dict[str, Any]) -> None:
    dept_note = f" (department={data['department_filter']})" if data["department_filter"] else ""
    print(f"=== High-Yield Statutes for Parallel NormVerify{dept_note} ===")
    print("rank\tlaw_id\tdept\tcorpus\tlive_arts\tnorms\tdone\tready_now\tpe_ready\tquote_gaps\tclean%\ttitle")
    for row in data["ranked_statutes"]:
        qgap = (
            str(row["corpus_quote_gap_articles"])
            if row["corpus_quote_gap_articles"] is not None
            else f"trunc:{row['truncated_item_articles']}"
        )
        print(
            f"{row['rank']}\t{row['law_id']}\t{row['department_en']}\t{row['corpus_status']}\t"
            f"{row['live_numbered_articles']}\t{row['extracted_record_count']}\t"
            f"{row['already_complete_articles']}\t{row['remaining_ready_today_articles']}\t"
            f"{row['remaining_penalty_or_effect_articles']}\t{qgap}\t"
            f"{row['clean_ratio'] * 100:.1f}%\t{row['short_title']}"
        )
    if data["ranked_chapters"]:
        print(f"\n=== High-Yield Verified-Corpus Chapters{dept_note} ===")
        print("rank\tlaw_id\tarticles\tlive_arts\tnorms\tdone\tready_now\tquote_gaps\tchapter")
        for crow in data["ranked_chapters"]:
            span = f"{crow['start_article']}..{crow['end_article']}"
            print(
                f"{crow['rank']}\t{crow['law_id']}\t{span}\t{crow['live_numbered_articles']}\t"
                f"{crow['extracted_record_count']}\t{crow['already_complete_articles']}\t"
                f"{crow['remaining_ready_today_articles']}\t{crow['quote_gap_articles']}\t"
                f"{crow['short_title']} · {crow['chapter']}"
            )


def _print_law_report_text(data: dict[str, Any]) -> None:
    print(
        f"=== {data['law_id']} {data['title_zh']} ({data['department_en']}, effective {data['effective_date']}) ===\n"
        f"Corpus status: {data['corpus_status']} ({', '.join(data['corpus_ids']) or 'no local pinned full text'})\n"
        f"Selected live articles: {data['selected_article_count']} | "
        f"Tiers: {data['tier_summary']} | Conclusions: {data['conclusion_summary']}"
    )
    _print_evidence_diagnostic_warnings(data.get("leaf_diagnostics"), data.get("coverage_diagnostics"))
    print("article\treadable\trecords\ttier\tquote_cov\tconclusion\tcandidates")
    for art in data["articles"]:
        qc = art["corpus_quote_coverage"]
        if qc and qc["corpus_available"]:
            q_str = f"{qc['quote_covered_chars']}/{qc['material_chars']}"
            if qc["unlocated_quotes"]:
                q_str += f"(!{qc['unlocated_quotes']})"
        else:
            q_str = "n/a"
        cands = ",".join(c["path"] for c in art["semantics_candidates"][:3])
        if len(art["semantics_candidates"]) > 3:
            cands += f"(+{len(art['semantics_candidates']) - 3})"
        tier_display = art["triage_tier"]
        if art.get("suspected_clause_omissions"):
            tier_display += f"(+clause_gap:{len(art['suspected_clause_omissions'])})"
        print(
            f"{art['article']}\t{'yes' if art['has_readable_records'] else 'NO'}\t"
            f"{art['record_count']}\t{tier_display}\t{q_str}\t"
            f"{art['current_conclusion']}\t{cands}"
        )


def _print_unmigrated_text(data: dict[str, Any]) -> None:
    dept_note = f" (department={data['department_filter']})" if data["department_filter"] else ""
    print(
        f"=== Unmigrated CnLaw/Semantics Modules Lacking @[legal_model]{dept_note} ===\n"
        f"Total lacking @[legal_model]: {data['total_unmigrated']} "
        f"(actionable_legacy={data['actionable_unmigrated']}, "
        f"corpus_full_text_ready={data['corpus_full_text_ready_modules']}, "
        f"support_only={data['support_only']})"
    )
    print("department\tkind\tcorpus_ready\treg_arts\tlaws\tpath")
    for row in data["modules"]:
        laws = ",".join(row["candidate_laws"]) or "-"
        print(
            f"{row['department']}\t{row['kind']}\t"
            f"{'yes' if row['corpus_full_text_ready'] else 'no'}\t"
            f"{row['registered_article_count']}\t{laws}\t{row['path']}"
        )


def _print_unregistered_ready_text(data: dict[str, Any]) -> None:
    dept_note = f" (department={data['department_filter']})" if data["department_filter"] else ""
    print(
        f"=== Unregistered National Laws Ready for NormVerify Onboarding{dept_note} ===\n"
        f"Unregistered total: {data['total_unregistered_laws']} | "
        f"migrated_ready={data['total_unregistered_ready_laws']} "
        f"(mixed/mismatched_editions={data['mixed_or_mismatched_edition_laws']}) | "
        f"legacy_only={data['unregistered_legacy_only_laws']} | "
        f"zero_semantics={data['unregistered_zero_semantics_laws']}"
    )
    _print_evidence_diagnostic_warnings(cov_diags=data.get("coverage_diagnostics"))
    print("rank\tlaw_id\tdept\tedition\ted_ok\tmig_mods\tmap_mods\tcov_arts\tlive_arts\ttitle")
    for row in data["laws"]:
        ed_str = row["expected_edition"] or ",".join(row["editions_in_semantics"]) or "-"
        ed_ok = "ok" if row["edition_consistent"] else f"WARN({','.join(row['editions_in_semantics'])})"
        print(
            f"{row['rank']}\t{row['law_id']}\t{row['department_en']}\t{ed_str}\t{ed_ok}\t"
            f"{row['migrated_modules_count']}\t{row['migrated_with_enum_mapping_count']}\t"
            f"{row['registered_coverage_articles']}\t{row['live_numbered_articles']}\t{row['short_title']}"
        )


def _print_deepen_registered_text(data: dict[str, Any]) -> None:
    dept_note = f" (department={data['department_filter']})" if data["department_filter"] else ""
    print(
        f"=== Registered National Laws With Unprojected Migrated Semantics Modules{dept_note} ===\n"
        f"Registered total: {data['total_registered_laws']} | "
        f"needing_deepening={data['total_laws_needing_deepening']}"
    )
    _print_evidence_diagnostic_warnings(data.get("leaf_diagnostics"), data.get("coverage_diagnostics"))
    print("rank\tlaw_id\tdept\tunproj_mods\tproj_mods\tleaf_proj_arts\tcov_arts\tauth_ed\tinferred_ed\ted_ok\ttitle")
    for row in data["laws"]:
        auth_ed = row.get("authoritative_edition") or "-"
        inf_ed = row.get("inferred_edition") or "-"
        ed_ok = "ok" if row["edition_consistent"] else f"DRIFT({','.join(row['editions_in_semantics']) or ','.join(row['registered_editions'])})"
        print(
            f"{row['rank']}\t{row['law_id']}\t{row['department_en']}\t"
            f"{row['unprojected_migrated_modules_count']}\t{row['projected_modules_count']}\t"
            f"{row['live_projected_articles']}\t{row['registered_coverage_articles']}\t"
            f"{auth_ed}\t{inf_ed}\t{ed_ok}\t{row['short_title']}"
        )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--summary", action="store_true", help="National totals across all 300 laws (default)")
    mode.add_argument("--high-yield", action="store_true", help="Rank statutes and chapters for immediate verification")
    mode.add_argument("--law-id", help="Per-article readiness breakdown for one national law, e.g. cn_03_001")
    mode.add_argument(
        "--unmigrated-semantics",
        action="store_true",
        help="List existing CnLaw/Semantics/**/*.lean modules lacking @[legal_model] bindings",
    )
    mode.add_argument(
        "--unregistered-ready",
        action="store_true",
        help="Rank unregistered national laws that have migrated @[legal_model] modules, with edition consistency checks",
    )
    mode.add_argument(
        "--deepen-registered",
        action="store_true",
        help="List already-registered laws that have additional unprojected migrated CnLaw/Semantics modules",
    )
    parser.add_argument("--department", help="Filter by department, e.g. CivilCommercial, Economic, Social")
    parser.add_argument("--top", type=int, default=None, help="Maximum ranked entries to display (0 for all)")
    parser.add_argument(
        "--articles",
        nargs=2,
        metavar=("START", "END"),
        help="Inclusive live article keys for --law-id, e.g. 937 950",
    )
    parser.add_argument("--json", action="store_true", help="Emit deterministic UTF-8 JSON")
    return parser


def main(argv: list[str] | None = None, *, root: Path = ROOT) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        try:
            sys.stdout.reconfigure(encoding="utf-8")
        except (AttributeError, ValueError):
            pass

    parser = build_parser()
    args = parser.parse_args(argv)

    if args.articles and not args.law_id:
        parser.error("--articles requires --law-id")
    if args.law_id and (args.department or args.top is not None):
        parser.error("--law-id cannot be combined with --department or --top")
    if not (
        args.high_yield
        or args.law_id
        or args.unmigrated_semantics
        or args.unregistered_ready
        or args.deepen_registered
    ):
        if args.department or args.top is not None:
            parser.error(
                "--department and --top require --high-yield, --unmigrated-semantics, "
                "--unregistered-ready, or --deepen-registered"
            )

    try:
        if args.law_id:
            payload = law_readiness_report(args.law_id, args.articles, root=root)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
            else:
                _print_law_report_text(payload)
            return 0

        if args.high_yield:
            top = 25 if args.top is None else args.top
            payload = rank_high_yield(department=args.department, top=top, root=root)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
            else:
                _print_high_yield_text(payload)
            return 0

        if args.unmigrated_semantics:
            top = 0 if args.top is None else args.top
            payload = list_unmigrated_semantics(department=args.department, top=top, root=root)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
            else:
                _print_unmigrated_text(payload)
            return 0

        if args.unregistered_ready:
            top = 25 if args.top is None else args.top
            payload = list_unregistered_ready(department=args.department, top=top, root=root)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
            else:
                _print_unregistered_ready_text(payload)
            return 0

        if args.deepen_registered:
            top = 25 if args.top is None else args.top
            payload = list_deepen_registered(department=args.department, top=top, root=root)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
            else:
                _print_deepen_registered_text(payload)
            return 0

        payload = scan_summary(root=root)
        if args.json:
            print(json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False))
        else:
            _print_summary_text(payload)
        return 0
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    raise SystemExit(main())
