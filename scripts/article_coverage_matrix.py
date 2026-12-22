#!/usr/bin/env python3
"""Unified 300-statute article-level 4-layer coverage matrix and zero-collision Swarm partitioner.

Joins four live dimensions for every in-force article (law_id, article) across all 300 national laws:
  1. Corpus layer: onboarded vs needs_mirror_onboard
  2. Deep Semantic Modeling layer: registered | modeled_unregistered | unmodeled
     (enriched with CnLawNational/N rule density & CnLawNational/S discretionary markers)
  3. NormVerify Alignment layer: complete | partial | sourceUnavailable | unverified
  4. Suspected Finding & Review layer:
     reviewed_confirmed (with separate 3-way taxonomy: legislativeDefect / interpretiveGap / constructiveLeave) |
     proved_defect_candidate | unproved_defect_lead |
     deep_modeled_no_open_lead | unscreened_by_deep_model
"""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import heapq
import json
from pathlib import Path
import re
import sys
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import semantic_coverage as sc  # noqa: E402
import sync_registry  # noqa: E402

_SKELETON_SEC_RE = re.compile(
    r'^def s_\w+ : Sec := ⟨"(?P<law>cn_\d+_\d+)#(?:art(?P<number>\d+(?:_\d+)?)|body)", '
    r'"(?P=law)", \d+, \.inForce, \[(?P<subs>[^\]]*)\], \[(?P<tags>[^\]]*)\]',
    re.MULTILINE,
)
_SKELETON_PART_RE = re.compile(r"^\s*import\s+(CnLawNational\.S\.[A-Za-z_]\w*\.S\d+\.Part\d+)\b", re.MULTILINE)
_NORM_PART_RE = re.compile(r"^\s*import\s+(CnLawNational\.N\.[A-Za-z_]\w*\.S\d+\.Part\d+)\b", re.MULTILINE)
_NORM_ITEM_RE = re.compile(
    r"^def i_\d+ : Item := ⟨⟨CnLawNational\.S\.[A-Za-z_]\w*\.S\d+\.s_(?P<sec>\w+),[^\n]*?⟩,\s*\[(?P<norms>.*)\],\s*(?:true|false)⟩",
    re.MULTILINE,
)
_NORM_KIND_RE = re.compile(
    r"⟨\.(duty|prohibition|permission|power|right|penalty|procedure|effect|definition|principle|other)\b"
)
_OPEN_TAG_RE = re.compile(r"\.([A-Za-z_]\w*)")
_SUB_INFORCE_RE = re.compile(r'"[^"]+",\s*\.inForce\b')
_SHARD_SPEC_RE = re.compile(r"^(\d+)/(\d+)\Z")

ACTIONABLE_NORM_KINDS = frozenset({
    "duty",
    "prohibition",
    "permission",
    "power",
    "right",
    "penalty",
    "procedure",
    "effect",
})

FOCUS_CHOICES = ("all", "deep-and-defects", "unproved-defects", "normverify")


def _read_utf8_batch(paths: list[Path]) -> dict[Path, str]:
    unique = list(dict.fromkeys(paths))
    if len(unique) <= 24:
        return {p: p.read_text(encoding="utf-8") for p in unique}

    def _read_one(path: Path) -> tuple[Path, str]:
        return path, path.read_text(encoding="utf-8")

    with ThreadPoolExecutor(max_workers=12) as pool:
        return dict(pool.map(_read_one, unique))


def _normalize_article_key(raw: Any, live_set: set[str]) -> str | None:
    if isinstance(raw, bool) or raw is None:
        return None
    if isinstance(raw, int):
        if raw == 0:
            return "body" if "body" in live_set else None
        key = str(raw)
        return key if key in live_set else None
    text = str(raw).strip()
    if not text:
        return None
    if text in ("0", "body"):
        return "body" if "body" in live_set else None
    if text.startswith("art"):
        text = text[3:]
    text = text.replace("-", "_")
    return text if text in live_set else None


def _sec_token_to_article_key(sec_tok: str) -> str:
    if sec_tok == "body":
        return "body"
    if sec_tok.startswith("art"):
        return sec_tok[3:]
    return sec_tok


def _load_skeleton_and_norm_enrichment(
    root: Path,
    statutes: dict[str, dict[str, Any]],
) -> tuple[
    dict[str, set[str]],
    dict[tuple[str, str], dict[str, Any]],
    dict[str, str],
    dict[str, list[str]],
]:
    """Load S skeletons, N norm densities, and Semantics/Findings sources in one fast parallel I/O batch."""
    s_entry_paths: dict[str, Path] = {}
    n_entry_paths: dict[str, Path] = {}
    for lid, row in statutes.items():
        s_path = root.joinpath(*row["module"].split(".")).with_suffix(".lean")
        if s_path.is_file():
            s_entry_paths[lid] = s_path
        n_mod = row["module"].replace("CnLawNational.S.", "CnLawNational.N.", 1)
        n_path = root.joinpath(*n_mod.split(".")).with_suffix(".lean")
        if n_path.is_file():
            n_entry_paths[lid] = n_path

    sem_paths: list[Path] = []
    for sub in ("CnLaw/Semantics", "CnLaw/Findings"):
        folder = root / sub
        if folder.is_dir():
            for path in sorted(folder.rglob("*.lean")):
                if not sync_registry.is_advisory_norm_module(path):
                    sem_paths.append(path)

    first_batch = _read_utf8_batch(list(s_entry_paths.values()) + list(n_entry_paths.values()) + sem_paths)

    part_paths: list[Path] = []
    s_parts_by_law: dict[str, list[Path]] = {}
    n_parts_by_law: dict[str, list[Path]] = {}
    for lid, s_path in s_entry_paths.items():
        parts = [
            root.joinpath(*m.split(".")).with_suffix(".lean")
            for m in _SKELETON_PART_RE.findall(first_batch[s_path])
        ]
        valid_parts = [p for p in parts if p.is_file()]
        s_parts_by_law[lid] = valid_parts
        part_paths.extend(valid_parts)

    for lid, n_path in n_entry_paths.items():
        parts = [
            root.joinpath(*m.split(".")).with_suffix(".lean")
            for m in _NORM_PART_RE.findall(first_batch[n_path])
        ]
        valid_parts = [p for p in parts if p.is_file()]
        n_parts_by_law[lid] = valid_parts
        part_paths.extend(valid_parts)

    second_batch = _read_utf8_batch(part_paths) if part_paths else {}
    all_texts = {**first_batch, **second_batch}

    live_map: dict[str, set[str]] = {}
    enrichment: dict[tuple[str, str], dict[str, Any]] = {}

    for lid, row in statutes.items():
        s_sources: list[str] = []
        if lid in s_entry_paths:
            s_sources.append(all_texts[s_entry_paths[lid]])
            for p in s_parts_by_law.get(lid, []):
                s_sources.append(all_texts[p])

        art_set: set[str] = set()
        for src in s_sources:
            for gen_line in sc._generated_lines(src):
                line_text = gen_line[0]
                for sm in _SKELETON_SEC_RE.finditer(line_text):
                    if sm.group("law") != lid:
                        continue
                    art_key = sm.group("number") or "body"
                    art_set.add(art_key)
                    tags = sorted(set(_OPEN_TAG_RE.findall(sm.group("tags"))))
                    para_count = len(_SUB_INFORCE_RE.findall(sm.group("subs")))
                    enrichment[(lid, art_key)] = {
                        "paragraph_count": para_count,
                        "discretionary_markers": tags,
                        "has_discretionary_markers": bool(tags),
                        "norm_rule_count": 0,
                        "actionable_norm_count": 0,
                        "norm_kinds": [],
                        "numeric_penalty_rule_count": 0,
                    }
                for fb in sc.SECTION.finditer(line_text):
                    if fb["law"] == lid:
                        art_key = fb["number"] or "body"
                        if art_key not in art_set:
                            art_set.add(art_key)
                            enrichment[(lid, art_key)] = {
                                "paragraph_count": 0,
                                "discretionary_markers": [],
                                "has_discretionary_markers": False,
                                "norm_rule_count": 0,
                                "actionable_norm_count": 0,
                                "norm_kinds": [],
                                "numeric_penalty_rule_count": 0,
                            }
        live_map[lid] = art_set

        n_sources: list[str] = []
        if lid in n_entry_paths:
            if n_parts_by_law.get(lid):
                n_sources.extend(all_texts[p] for p in n_parts_by_law[lid])
            else:
                n_sources.append(all_texts[n_entry_paths[lid]])

        kinds_by_art: dict[str, set[str]] = {}
        for n_src in n_sources:
            for im in _NORM_ITEM_RE.finditer(n_src):
                art_key = _sec_token_to_article_key(im.group("sec"))
                if art_key not in art_set:
                    continue
                kinds = _NORM_KIND_RE.findall(im.group("norms"))
                info = enrichment[(lid, art_key)]
                info["norm_rule_count"] += len(kinds)
                info["actionable_norm_count"] += sum(1 for k in kinds if k in ACTIONABLE_NORM_KINDS)
                if kinds:
                    kinds_by_art.setdefault(art_key, set()).update(kinds)
        for art_key, kset in kinds_by_art.items():
            enrichment[(lid, art_key)]["norm_kinds"] = sorted(kset)

    # Enrich with numeric_penalty_catalog / numeric_penalty_rules if present
    norms_dir = root / "results/national_300_norms"
    for fname in ("numeric_penalty_catalog.jsonl", "numeric_penalty_rules.jsonl", "numeric_penalty_rules.json"):
        fpath = norms_dir / fname
        if not fpath.is_file():
            continue
        raw_text = fpath.read_text(encoding="utf-8").strip()
        if not raw_text:
            continue
        rows = (
            json.loads(raw_text)
            if fname.endswith(".json")
            else [json.loads(line) for line in raw_text.splitlines() if line.strip()]
        )
        for row in rows:
            if not isinstance(row, dict):
                continue
            lid = row.get("law_id")
            if lid not in live_map:
                continue
            art_key = _normalize_article_key(row.get("article"), live_map[lid])
            if art_key and (lid, art_key) in enrichment:
                enrichment[(lid, art_key)]["numeric_penalty_rule_count"] += 1
        break

    for info in enrichment.values():
        has_compute = info["numeric_penalty_rule_count"] > 0 or info["actionable_norm_count"] > 0
        if has_compute and not info["has_discretionary_markers"]:
            info["rule_profile"] = "hard_computable"
        elif has_compute and info["has_discretionary_markers"]:
            info["rule_profile"] = "computable_with_discretion"
        else:
            info["rule_profile"] = "declaratory_or_discretionary"

    raw_sources: dict[str, str] = {}
    cleaned_sources: dict[str, str] = {}
    for path in sem_paths:
        mod = ".".join(path.relative_to(root).with_suffix("").parts)
        raw = all_texts[path]
        raw_sources[mod] = raw
        if any(tok in raw for tok in ("registered", "inEdition", "fromFamily", ".source", ".provision", "Edition.", "legal_edition_family")):
            cleaned_sources[mod] = sc._strip_lean_comments(raw)

    return live_map, enrichment, cleaned_sources, raw_sources


def _verify_national_source_shard(
    root: Path,
    shard_path: Path,
    lid: str,
    statute: dict[str, Any],
    live_set: set[str],
) -> bool:
    """Fail-closed SHA-256 and live-article completeness check for corpus/national/<law_id> shards."""
    from corpus_checksums import read_verified_corpus
    from parsers import parse_china_law_dir, parse_single_markdown

    try:
        payload = json.loads(shard_path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return False
    if isinstance(payload, dict) and isinstance(payload.get("sources"), list):
        rows = payload["sources"]
    elif isinstance(payload, list):
        rows = payload
    elif isinstance(payload, dict):
        rows = [payload]
    else:
        return False

    expected_numbered = live_set - {"body"}
    for row in rows:
        if not isinstance(row, dict):
            continue
        row_lid = row.get("law_id") or row.get("id")
        if row_lid != lid or row.get("kind", "consolidated_edition") != "consolidated_edition":
            continue
        raw_rel = row.get("local_file") or row.get("file")
        if not isinstance(raw_rel, str) or not raw_rel.strip():
            continue
        rel_clean = raw_rel.strip()
        cand_path = (root / rel_clean) if rel_clean.startswith("corpus/") else (shard_path.parent / rel_clean)
        try:
            resolved = cand_path.resolve()
            if not resolved.is_relative_to((root / "corpus").resolve()):
                continue
            norm_rel = cand_path.relative_to(root).as_posix()
        except ValueError:
            continue
        fmt = row.get("format") or ("per_article_dir" if cand_path.is_dir() else "single_md")
        sha = row.get("sha256") or (
            row.get("directory_sha256") if fmt == "per_article_dir" else row.get("body_sha256")
        ) or ""
        verify_entry = {
            **row,
            "local_file": norm_rel,
            "format": fmt,
            "sha256": sha,
        }
        try:
            verified_bytes = read_verified_corpus(root, verify_entry)
            if fmt == "per_article_dir":
                arts = parse_china_law_dir(lid, root / norm_rel, rel_root=root)
            else:
                arts = parse_single_markdown(
                    lid,
                    root / norm_rel,
                    norm_rel,
                    source_bytes=verified_bytes[norm_rel],
                )
        except Exception:
            continue

        if statute.get("sha256") and not row.get("official_override"):
            body_sha = row.get("body_sha256") or row.get("mirror_body_sha256")
            if isinstance(body_sha, str) and body_sha and body_sha != statute["sha256"]:
                continue

        parsed_keys = {_parsed_art_no_to_key(a.article_no) for a in arts}
        if expected_numbered and parsed_keys == expected_numbered:
            return True
        if not expected_numbered and "body" in live_set:
            return True
    return False


def _detect_onboarded_laws(
    root: Path,
    statutes: dict[str, dict[str, Any]],
    live_map: dict[str, set[str]],
) -> set[str]:
    """Identify national laws with complete SHA-256-verified full texts onboarded in corpus/."""
    from corpus_checksums import read_verified_corpus

    onboarded: set[str] = set()

    # 1. Sharded corpus/national/<law_id>/source.json or corpus/national/<law_id>.json (fail-closed SHA-256 verified)
    nat_dir = root / "corpus/national"
    if nat_dir.is_dir():
        for lid, meta in statutes.items():
            for cand in (nat_dir / lid / "source.json", nat_dir / f"{lid}.json"):
                if cand.is_file() and _verify_national_source_shard(root, cand, lid, meta, live_map[lid]):
                    onboarded.add(lid)
                    break

    # 2. Consolidated editions in corpus/**/sources.json (e.g. corpus/constitution-history/sources.json)
    corpus_dir = root / "corpus"
    if corpus_dir.is_dir():
        for src_json in sorted(corpus_dir.glob("*/sources.json")):
            if src_json.parent.name == "catalog":
                continue
            try:
                rows = json.loads(src_json.read_text(encoding="utf-8"))
            except (OSError, ValueError):
                continue
            if not isinstance(rows, list):
                continue
            for row in rows:
                if not isinstance(row, dict):
                    continue
                lid = row.get("law_id")
                fname = row.get("file")
                expected_sha = row.get("body_sha256")
                if (
                    lid in statutes
                    and row.get("kind") == "consolidated_edition"
                    and isinstance(fname, str)
                    and isinstance(expected_sha, str)
                    and len(expected_sha) == 64
                ):
                    target = src_json.parent / fname
                    if not target.is_file():
                        continue
                    if statutes[lid].get("effective_date") and row.get("edition") != statutes[lid].get("effective_date"):
                        continue
                    if hashlib.sha256(target.read_bytes()).hexdigest() == expected_sha:
                        onboarded.add(lid)

    # 3. Complete statute mappings in corpus/manifest.json (single-file, per-article dir, or multi-book union)
    manifest_path = corpus_dir / "manifest.json"
    if manifest_path.is_file():
        try:
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            manifest = {}

        identity_links: dict[str, str] = {}
        cat_sources = corpus_dir / "catalog/sources.json"
        if cat_sources.is_file():
            try:
                for link in json.loads(cat_sources.read_text(encoding="utf-8")).get("law_identity_links", []):
                    if isinstance(link, dict) and link.get("national_law_id") in statutes and isinstance(link.get("corpus_id"), str):
                        identity_links[link["corpus_id"]] = link["national_law_id"]
            except (OSError, ValueError):
                pass

        by_mirror = {row["mirror_path"]: lid for lid, row in statutes.items() if row.get("mirror_path")}
        by_title = {row["title_zh"]: lid for lid, row in statutes.items() if row.get("title_zh")}

        entries_by_law: dict[str, list[dict[str, Any]]] = {}
        for entry in manifest.get("corpora", []):
            if not isinstance(entry, dict):
                continue
            if entry.get("norm_level") not in ("nationalLaw", "constitution", None):
                continue
            lid = entry.get("law_id") or identity_links.get(entry.get("id", ""))
            if not lid and entry.get("norm_level") in ("nationalLaw", "constitution"):
                clp = entry.get("china_law_path", "")
                title = entry.get("title_zh", "")
                lid = by_mirror.get(clp) or by_title.get(title)
                if not lid and isinstance(title, str) and "（" in title:
                    lid = by_title.get(title.split("（", 1)[0])
            if lid not in statutes or lid in onboarded:
                continue
            expected_eff = statutes[lid].get("effective_date")
            entry_eff = entry.get("effective_date")
            if expected_eff and entry_eff and expected_eff != entry_eff:
                continue
            entries_by_law.setdefault(lid, []).append(entry)

        if entries_by_law:
            from parsers import parse_china_law_dir, parse_single_markdown

            for lid, entries in entries_by_law.items():
                expected_numbered = live_map[lid] - {"body"}
                parsed_keys: set[str] = set()
                ok = True
                for entry in entries:
                    local_rel = entry.get("local_file")
                    if not isinstance(local_rel, str) or not local_rel.strip():
                        ok = False
                        break
                    try:
                        verified_bytes = read_verified_corpus(root, entry)
                        local_path = root / local_rel
                        if entry.get("format") == "per_article_dir":
                            arts = parse_china_law_dir(lid, local_path, rel_root=root)
                        else:
                            arts = parse_single_markdown(
                                lid,
                                local_path,
                                local_rel,
                                source_bytes=verified_bytes[local_rel],
                            )
                    except Exception:
                        ok = False
                        break
                    for art in arts:
                        key = _parsed_art_no_to_key(art.article_no)
                        if key in parsed_keys:
                            ok = False
                            break
                        parsed_keys.add(key)
                    if not ok:
                        break
                if not ok:
                    continue
                if expected_numbered and parsed_keys == expected_numbered:
                    onboarded.add(lid)
                elif not expected_numbered and "body" in live_map[lid] and entries:
                    onboarded.add(lid)

    return onboarded


def _parsed_art_no_to_key(article_no: Any) -> str:
    if isinstance(article_no, int):
        return "body" if article_no == 0 else str(article_no)
    text = str(article_no).strip()
    if text in ("0", "body"):
        return "body"
    return text.replace("-", "_")


def _load_normverify_conclusions(
    root: Path,
    statutes: dict[str, dict[str, Any]],
    live_map: dict[str, set[str]],
) -> dict[tuple[str, str], str]:
    path = root / "reports/norm_verify_article_conclusions.json"
    if not path.is_file():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    rank = {"complete": 3, "partial": 2, "sourceUnavailable": 1}
    result: dict[tuple[str, str], str] = {}
    for row in data.get("articles", []):
        if not isinstance(row, dict) or not row.get("currentSnapshot", True):
            continue
        lid = row.get("law")
        if lid not in statutes:
            continue
        status = row.get("status")
        if status not in rank:
            continue
        art_no = row.get("article")
        suffix = row.get("suffix", 0) or 0
        if isinstance(art_no, str):
            art_key = _normalize_article_key(art_no, live_map[lid])
        elif isinstance(art_no, int):
            if art_no == 0 and suffix == 0:
                art_key = "body" if "body" in live_map[lid] else None
            elif art_no > 0:
                cand = f"{art_no}_{suffix}" if suffix > 0 else str(art_no)
                art_key = cand if cand in live_map[lid] else None
            else:
                art_key = None
        else:
            art_key = None
        if art_key is None:
            continue
        prev = result.get((lid, art_key))
        if prev is None or rank[status] > rank[prev]:
            result[(lid, art_key)] = status
    return result


def _build_law_title_lookup(statutes: dict[str, dict[str, Any]]) -> dict[str, str]:
    lookup: dict[str, str] = {}
    for lid, row in statutes.items():
        lookup[lid] = lid
        for key in ("title_zh", "short_title"):
            val = row.get(key)
            if isinstance(val, str) and val.strip():
                clean = val.strip()
                lookup[clean] = lid
                if clean.startswith("中华人民共和国"):
                    lookup.setdefault(clean[len("中华人民共和国"):], lid)
    return lookup


def _resolve_statute_id(raw_law_id: Any, raw_law_name: Any, lookup: dict[str, str]) -> str | None:
    if isinstance(raw_law_id, str) and raw_law_id.strip() in lookup:
        return lookup[raw_law_id.strip()]
    if isinstance(raw_law_name, str) and raw_law_name.strip():
        cleaned = re.sub(r"^[《「『]|[》」』]$", "", raw_law_name.strip()).strip()
        if cleaned in lookup:
            return lookup[cleaned]
    return None


CONFIRMED_TAXONOMIES: tuple[str, ...] = (
    "legislativeDefect",
    "interpretiveGap",
    "constructiveLeave",
)


def _empty_taxonomy_counts() -> dict[str, int]:
    return {t: 0 for t in CONFIRMED_TAXONOMIES}


def _format_confirmed_entry_counts(by_tax_sets: dict[str, set[str]] | None) -> dict[str, Any]:
    if not by_tax_sets:
        return {"total": 0, "by_taxonomy": _empty_taxonomy_counts()}
    all_ids: set[str] = set()
    by_tax: dict[str, int] = {}
    for tax in CONFIRMED_TAXONOMIES:
        ids = by_tax_sets.get(tax, set())
        by_tax[tax] = len(ids)
        all_ids.update(ids)
    return {"total": len(all_ids), "by_taxonomy": by_tax}


def _load_defect_audit_layer(
    root: Path,
    statutes: dict[str, dict[str, Any]],
    live_map: dict[str, set[str]],
) -> tuple[dict[tuple[str, str], dict[str, Any]], dict[str, Any]]:
    """Join unified_defects_ledger.json, data/defect_findings/*.json, and norm_tension_candidates."""
    lookup = _build_law_title_lookup(statutes)
    by_article: dict[tuple[str, str], dict[str, Any]] = {}
    national_confirmed_sets: dict[str, set[str]] = {t: set() for t in CONFIRMED_TAXONOMIES}
    statute_confirmed_sets: dict[str, dict[str, set[str]]] = {}
    dept_confirmed_sets: dict[str, dict[str, set[str]]] = {}
    dismissed_fp_ids: set[str] = set()

    def _bucket(pair: tuple[str, str]) -> dict[str, Any]:
        if pair not in by_article:
            by_article[pair] = {
                "confirmed": [],
                "confirmed_by_taxonomy": {t: [] for t in CONFIRMED_TAXONOMIES},
                "proved": [],
                "unproved_ledger": [],
                "tension": [],
                "dismissed_false_positive": [],
            }
        return by_article[pair]

    # 1. Read conflict-free shards in data/defect_findings/*.json first so proof_links can upgrade ledger leads
    upgraded_keys: set[str] = set()
    upgraded_channel_ids: set[tuple[str, str]] = set()
    shards_dir = root / "data/defect_findings"
    shard_findings: list[dict[str, Any]] = []
    if shards_dir.is_dir():
        for shard_path in sorted(shards_dir.glob("*.json")):
            raw_shard = json.loads(shard_path.read_text(encoding="utf-8"))
            if isinstance(raw_shard, dict):
                findings_list = raw_shard.get("findings", [])
                proof_links = raw_shard.get("proof_links", [])
            elif isinstance(raw_shard, list):
                findings_list = [r for r in raw_shard if isinstance(r, dict) and "target_id" not in r]
                proof_links = [r for r in raw_shard if isinstance(r, dict) and "target_id" in r]
            else:
                continue
            for link in proof_links:
                if not isinstance(link, dict) or not link.get("lean_theorems"):
                    continue
                ch = str(link.get("target_channel") or "").strip()
                tid = str(link.get("target_id") or "").strip()
                if tid:
                    if ch:
                        upgraded_keys.add(f"{ch}:{tid}")
                        upgraded_channel_ids.add((ch, tid))
                    else:
                        upgraded_keys.add(tid)
            for finding in findings_list:
                if isinstance(finding, dict):
                    shard_findings.append(finding)

    # 2. Ingest results/unified_defects_ledger.json (all 7 channels)
    ledger_path = root / "results/unified_defects_ledger.json"
    if ledger_path.is_file():
        ledger = json.loads(ledger_path.read_text(encoding="utf-8"))
        for item in ledger.get("items", []):
            if not isinstance(item, dict):
                continue
            item_id = str(item.get("id") or item.get("primary_id") or "ledger_item")
            rev_bucket = item.get("review_bucket")
            raw_taxonomy = item.get("taxonomy")

            # Dismissed false positives (e.g. PR #2677 / adopted falsePositive) never count as open or confirmed findings
            if rev_bucket == "resolved_false_positive" or raw_taxonomy == "falsePositive":
                dismissed_fp_ids.add(item_id)
                lid_fp = _resolve_statute_id(item.get("law_id"), item.get("law"), lookup)
                if lid_fp is not None:
                    for raw_art in item.get("articles", []):
                        art_key = _normalize_article_key(raw_art, live_map[lid_fp])
                        if art_key is not None:
                            b_fp = _bucket((lid_fp, art_key))
                            if item_id not in b_fp["dismissed_false_positive"]:
                                b_fp["dismissed_false_positive"].append(item_id)
                continue

            is_confirmed = rev_bucket == "confirmed"
            confirmed_tax: str | None = None
            if is_confirmed:
                if not isinstance(raw_taxonomy, str) or raw_taxonomy not in CONFIRMED_TAXONOMIES:
                    raise ValueError(
                        f"Confirmed ledger entry {item_id} missing valid 3-way taxonomy "
                        f"(expected one of {CONFIRMED_TAXONOMIES}, got {raw_taxonomy!r})"
                    )
                confirmed_tax = raw_taxonomy
                national_confirmed_sets[confirmed_tax].add(item_id)

            lid = _resolve_statute_id(item.get("law_id"), item.get("law"), lookup)
            if lid is None:
                continue
            primary_id = str(item.get("primary_id") or "")
            channels = [str(c) for c in item.get("source_channels", [])]
            source_pairs: list[tuple[str, str]] = []
            plain_source_ids: list[str] = []
            for raw_src in item.get("source_ids", []):
                if isinstance(raw_src, dict):
                    s_ch = str(raw_src.get("channel") or "").strip()
                    s_id = str(raw_src.get("id") or "").strip()
                    if s_id:
                        plain_source_ids.append(s_id)
                        if s_ch:
                            source_pairs.append((s_ch, s_id))
                            plain_source_ids.append(f"{s_ch}:{s_id}")
                        else:
                            for ch in channels:
                                source_pairs.append((ch, s_id))
                elif isinstance(raw_src, str) and raw_src.strip():
                    s_id = raw_src.strip()
                    plain_source_ids.append(s_id)
                    for ch in channels:
                        source_pairs.append((ch, s_id))
            if primary_id:
                for ch in channels:
                    source_pairs.append((ch, primary_id))
            is_upgraded = (
                item_id in upgraded_keys
                or (primary_id and primary_id in upgraded_keys)
                or any(sid in upgraded_keys for sid in plain_source_ids)
                or any(pair in upgraded_channel_ids for pair in source_pairs)
            )
            has_proof = bool(item.get("has_lean_proof")) or is_upgraded

            matched_any_live_art = False
            for raw_art in item.get("articles", []):
                art_key = _normalize_article_key(raw_art, live_map[lid])
                if art_key is None:
                    continue
                matched_any_live_art = True
                b = _bucket((lid, art_key))
                if is_confirmed and confirmed_tax is not None:
                    if item_id not in b["confirmed"]:
                        b["confirmed"].append(item_id)
                    if item_id not in b["confirmed_by_taxonomy"][confirmed_tax]:
                        b["confirmed_by_taxonomy"][confirmed_tax].append(item_id)
                elif has_proof:
                    if item_id not in b["proved"]:
                        b["proved"].append(item_id)
                else:
                    if item_id not in b["unproved_ledger"]:
                        b["unproved_ledger"].append(item_id)

            if is_confirmed and confirmed_tax is not None and matched_any_live_art:
                statute_confirmed_sets.setdefault(
                    lid, {t: set() for t in CONFIRMED_TAXONOMIES}
                )[confirmed_tax].add(item_id)
                dept_en = statutes[lid]["department_en"]
                dept_confirmed_sets.setdefault(
                    dept_en, {t: set() for t in CONFIRMED_TAXONOMIES}
                )[confirmed_tax].add(item_id)

    # 3. Ingest shard findings (always candidate_to_review per AGENTS.md Art. 1.2)
    for finding in shard_findings:
        lid = _resolve_statute_id(finding.get("law_id"), finding.get("law"), lookup)
        if lid is None:
            continue
        fid = f"defect_findings:{finding.get('id', 'shard_item')}"
        has_proof = bool(finding.get("lean_theorems"))
        for raw_art in finding.get("articles", []):
            art_key = _normalize_article_key(raw_art, live_map[lid])
            if art_key is None:
                continue
            b = _bucket((lid, art_key))
            target = "proved" if has_proof else "unproved_ledger"
            if fid not in b[target]:
                b[target].append(fid)

    # 4. Ingest results/national_300_norms/norm_tension_candidates.{jsonl,json} if present
    norms_dir = root / "results/national_300_norms"
    for fname in ("norm_tension_candidates.jsonl", "norm_tension_candidates.json"):
        fpath = norms_dir / fname
        if not fpath.is_file():
            continue
        raw_text = fpath.read_text(encoding="utf-8").strip()
        if not raw_text:
            continue
        rows = (
            json.loads(raw_text)
            if fname.endswith(".json")
            else [json.loads(line) for line in raw_text.splitlines() if line.strip()]
        )
        for row in rows:
            if not isinstance(row, dict):
                continue
            lid = _resolve_statute_id(row.get("law_id"), row.get("title_zh"), lookup)
            if lid is None:
                continue
            art_a = _normalize_article_key((row.get("norm_a") or {}).get("article"), live_map[lid])
            art_b = _normalize_article_key((row.get("norm_b") or {}).get("article"), live_map[lid])
            pair_label = f"norm_tension:{lid}:{art_a or '?'}x{art_b or '?'}"
            for art_key in (art_a, art_b):
                if art_key is not None:
                    b = _bucket((lid, art_key))
                    if pair_label not in b["tension"]:
                        b["tension"].append(pair_label)
        break

    entry_stats = {
        "national_confirmed_entries": _format_confirmed_entry_counts(national_confirmed_sets),
        "national_dismissed_false_positive_entries": len(dismissed_fp_ids),
        "statute_confirmed_sets": statute_confirmed_sets,
        "dept_confirmed_sets": dept_confirmed_sets,
    }
    return by_article, entry_stats


def _recommend_next_command(
    law_id: str,
    article: str,
    corpus_status: str,
    deep_status: str,
    normverify_status: str,
    defect_status: str,
    candidate_modules: list[str],
    has_unproved_ledger_lead: bool,
    root: Path = ROOT,
) -> str:
    if has_unproved_ledger_lead or defect_status == "unproved_defect_lead":
        return (
            f"python scripts/defect_scanner.py --law {law_id} --articles {article} {article} --emit-obligations"
        )
    if deep_status == "modeled_unregistered":
        if candidate_modules:
            lean_rel = candidate_modules[0].replace(".", "/") + ".lean"
            return (
                f"python scripts/semantic_mutation_check.py --file {lean_rel} --check-downstream && "
                f"python scripts/semantic_coverage.py --discover-unregistered --law-id {law_id}"
            )
        return f"python scripts/semantic_coverage.py --discover-unregistered --law-id {law_id}"
    if deep_status == "unmodeled":
        return (
            f"python scripts/defect_scanner.py --law {law_id} --articles {article} {article}"
        )
    if corpus_status == "needs_mirror_onboard":
        if (root / "scripts/onboard_national_source.py").is_file():
            return f"python scripts/onboard_national_source.py --law {law_id} --fetch-pinned"
        return f"onboard complete official full text for {law_id} under corpus/ (SHA-256 verified)"
    if normverify_status != "complete":
        art_arg = "0" if article == "body" else article
        if (root / "scripts/normverify_scaffold.py").is_file():
            return f"python scripts/normverify_scaffold.py inspect --law-id {law_id} --articles {art_arg}"
        return "python scripts/build_norm_verify.py --check"
    return "complete (verified across corpus, deep semantics, NormVerify, and defect audit)"


def _load_registered_coverage_fast(
    root: Path,
    statutes: dict[str, dict[str, Any]],
    live_map: dict[str, set[str]],
) -> tuple[dict[tuple[str, str], list[str]], set[str]]:
    """Read coverage shards with structural validation in <10ms for fast 300-law matrix assembly."""
    shards = sorted((root / "data/semantic_coverage").glob("*.json"))
    if not shards:
        raise ValueError("No evidence shards found in data/semantic_coverage/")
    registered_by_pair: dict[tuple[str, str], list[str]] = {}
    covered_laws: set[str] = set()
    witnesses: dict[tuple[str, str], str] = {}
    for shard in shards:
        rows = json.loads(shard.read_text(encoding="utf-8"))
        if not isinstance(rows, list) or not rows:
            raise ValueError(f"{shard.name}: expected a non-empty JSON array")
        for i, row in enumerate(rows, 1):
            where = f"{shard.name} row {i}"
            if not isinstance(row, dict) or set(row) != sc.FIELDS or not all(
                isinstance(v, str) and v and v == v.strip() for v in row.values()
            ):
                raise ValueError(f"{where}: expected non-empty strings for {sorted(sc.FIELDS)}")
            law, article = row["law_id"], row["article"]
            module, theorem = row["module"], row["theorem"]
            if law not in statutes:
                raise ValueError(f"{where}: unknown national law {law}")
            if article not in live_map.get(law, ()):
                raise ValueError(f"{where}: unknown live article {law} / {article}")
            if not module.startswith(("CnLaw.Semantics.", "CnLaw.Findings.")):
                raise ValueError(f"{where}: invalid module {module}")
            key = (module, theorem)
            if key in witnesses:
                raise ValueError(f"{where}: duplicate theorem {theorem} already used at {witnesses[key]}")
            witnesses[key] = where
            covered_laws.add(law)
            registered_by_pair.setdefault((law, article), []).append(f"{module}:{theorem}")
    return registered_by_pair, covered_laws


def build_coverage_matrix(root: Path = ROOT) -> dict[str, Any]:
    """Build the full 300-statute, ~23,258-article 4-layer coverage matrix in <2s pure Python."""
    statutes = sc._statutes(root)
    live_map, enrichment, cleaned_sources, raw_sources = _load_skeleton_and_norm_enrichment(root, statutes)
    registered_by_pair, covered_laws = _load_registered_coverage_fast(root, statutes, live_map)

    raw_modeled = sc.scan_modeled_articles(
        root,
        statutes=statutes,
        live_map=live_map,
        cleaned_sources=cleaned_sources,
        require_theorems=False,
    )
    unreg_candidate_mods: set[str] = {
        mod
        for pair, mods in raw_modeled.items()
        if pair not in registered_by_pair
        for mod in mods
    }
    theorems_by_mod: dict[str, list[str]] = {}
    for mod in unreg_candidate_mods:
        raw = raw_sources.get(mod)
        if raw is not None:
            thms = sync_registry.scan_public_theorems_in_source(raw)
            if thms:
                theorems_by_mod[mod] = sorted(thms)

    modeled_by_pair: dict[tuple[str, str], list[str]] = {}
    for pair, mods in raw_modeled.items():
        if pair in registered_by_pair:
            modeled_by_pair[pair] = mods
        else:
            with_thms = [m for m in mods if theorems_by_mod.get(m)]
            if with_thms:
                modeled_by_pair[pair] = with_thms
    onboarded_laws = _detect_onboarded_laws(root, statutes, live_map)
    nv_by_pair = _load_normverify_conclusions(root, statutes, live_map)
    defects_by_pair, defect_entry_stats = _load_defect_audit_layer(root, statutes, live_map)

    articles_by_law: dict[str, list[dict[str, Any]]] = {}
    statute_summaries: list[dict[str, Any]] = []

    national_counts = {
        "total_laws": len(statutes),
        "total_live_articles": 0,
        "corpus": {
            "onboarded_laws": len(onboarded_laws),
            "needs_mirror_onboard_laws": len(statutes) - len(onboarded_laws),
            "onboarded": 0,
            "needs_mirror_onboard": 0,
        },
        "deep_semantics": {
            "registered_laws": len(covered_laws),
            "registered": 0,
            "modeled_unregistered": 0,
            "unmodeled": 0,
            "by_rule_profile": {
                "hard_computable": {"total": 0, "registered": 0, "modeled_unregistered": 0, "unmodeled": 0},
                "computable_with_discretion": {"total": 0, "registered": 0, "modeled_unregistered": 0, "unmodeled": 0},
                "declaratory_or_discretionary": {"total": 0, "registered": 0, "modeled_unregistered": 0, "unmodeled": 0},
            },
        },
        "normverify": {
            "complete": 0,
            "partial": 0,
            "sourceUnavailable": 0,
            "unverified": 0,
        },
        "defect_audit": {
            "reviewed_confirmed": 0,
            "confirmed_ledger_entries": defect_entry_stats["national_confirmed_entries"],
            "confirmed_articles_by_taxonomy": _empty_taxonomy_counts(),
            "dismissed_false_positive_entries": defect_entry_stats["national_dismissed_false_positive_entries"],
            "proved_defect_candidate": 0,
            "unproved_defect_lead": 0,
            "open_defect_lead_articles": 0,
            "unproved_ledger_lead_articles": 0,
            "unproved_tension_only_articles": 0,
            "deep_modeled_no_open_lead": 0,
            "unscreened_by_deep_model": 0,
        },
    }

    by_department: dict[str, dict[str, Any]] = {}

    for lid in sorted(statutes):
        meta = statutes[lid]
        dept_en = meta["department_en"]
        dept_zh = meta["department"]
        if dept_en not in by_department:
            by_department[dept_en] = {
                "department_en": dept_en,
                "department": dept_zh,
                "laws": 0,
                "onboarded_laws": 0,
                "registered_laws": 0,
                "live_articles": 0,
                "corpus_onboarded_articles": 0,
                "deep_registered_articles": 0,
                "modeled_unregistered_articles": 0,
                "deep_unmodeled_articles": 0,
                "normverify_complete_articles": 0,
                "normverify_partial_articles": 0,
                "normverify_source_unavailable_articles": 0,
                "reviewed_confirmed_articles": 0,
                "confirmed_ledger_entries": _format_confirmed_entry_counts(
                    defect_entry_stats["dept_confirmed_sets"].get(dept_en)
                ),
                "confirmed_articles_by_taxonomy": _empty_taxonomy_counts(),
                "proved_defect_candidate_articles": 0,
                "primary_unproved_defect_lead_articles": 0,
                "unproved_defect_lead_articles": 0,
                "unproved_ledger_lead_articles": 0,
                "deep_modeled_no_open_lead_articles": 0,
                "unscreened_by_deep_model_articles": 0,
            }
        d_agg = by_department[dept_en]
        d_agg["laws"] += 1

        corpus_status = "onboarded" if lid in onboarded_laws else "needs_mirror_onboard"
        if corpus_status == "onboarded":
            d_agg["onboarded_laws"] += 1

        sorted_keys = sorted(live_map[lid], key=sc._article_sort_key)
        law_rows: list[dict[str, Any]] = []

        law_reg = 0
        law_mod_unreg = 0
        law_unmod = 0
        law_nv_complete = 0
        law_nv_partial = 0
        law_nv_unavail = 0
        law_reviewed_confirmed = 0
        law_confirmed_articles_by_tax = _empty_taxonomy_counts()
        law_proved = 0
        law_primary_unproved_lead = 0
        law_open_lead_articles = 0
        law_unproved_ledger = 0
        law_clean_modeled = 0
        law_unscreened = 0

        for art_key in sorted_keys:
            pair = (lid, art_key)
            reg_thms = registered_by_pair.get(pair, [])
            cand_mods = modeled_by_pair.get(pair, [])
            if reg_thms:
                deep_status = "registered"
                law_reg += 1
            elif cand_mods:
                deep_status = "modeled_unregistered"
                law_mod_unreg += 1
            else:
                deep_status = "unmodeled"
                law_unmod += 1

            nv_status = nv_by_pair.get(pair, "unverified")
            if nv_status == "complete":
                law_nv_complete += 1
            elif nv_status == "partial":
                law_nv_partial += 1
            elif nv_status == "sourceUnavailable":
                law_nv_unavail += 1

            d_info = defects_by_pair.get(pair)
            confirmed_ids = list(d_info["confirmed"]) if d_info else []
            confirmed_by_tax = (
                {
                    tax: list(d_info["confirmed_by_taxonomy"][tax])
                    for tax in CONFIRMED_TAXONOMIES
                    if d_info["confirmed_by_taxonomy"][tax]
                }
                if d_info
                else {}
            )
            confirmed_taxonomies = list(confirmed_by_tax.keys())
            proved_ids = list(d_info["proved"]) if d_info else []
            unproved_ledger_ids = list(d_info["unproved_ledger"]) if d_info else []
            tension_ids = list(d_info["tension"]) if d_info else []
            dismissed_fp_ids = list(d_info["dismissed_false_positive"]) if d_info else []

            # Open leads: unproved ledger leads are always open until proved; raw bigram tension leads
            # are open when the article still lacks any registered Lean 4 semantic/refutation theorem.
            open_leads = list(unproved_ledger_ids)
            if deep_status != "registered" and not confirmed_ids and not proved_ids:
                open_leads.extend(tension_ids)
            has_open_lead = bool(open_leads)

            # Primary 5-way mutually exclusive display status (partitions total_live_articles).
            if confirmed_ids:
                defect_status = "reviewed_confirmed"
                law_reviewed_confirmed += 1
                for tax in confirmed_taxonomies:
                    law_confirmed_articles_by_tax[tax] += 1
                    national_counts["defect_audit"]["confirmed_articles_by_taxonomy"][tax] += 1
            elif proved_ids:
                defect_status = "proved_defect_candidate"
                law_proved += 1
            elif has_open_lead:
                defect_status = "unproved_defect_lead"
                law_primary_unproved_lead += 1
            elif deep_status == "registered":
                defect_status = "deep_modeled_no_open_lead"
                law_clean_modeled += 1
            else:
                defect_status = "unscreened_by_deep_model"
                law_unscreened += 1

            # Decoupled open-lead article counts: an article carrying a proved/confirmed item AND
            # a distinct unproved lead (e.g. Grassland Law Art. 67) still counts as 1 open-lead article!
            if has_open_lead:
                law_open_lead_articles += 1
                national_counts["defect_audit"]["open_defect_lead_articles"] += 1
                if unproved_ledger_ids:
                    law_unproved_ledger += 1
                    national_counts["defect_audit"]["unproved_ledger_lead_articles"] += 1
                else:
                    national_counts["defect_audit"]["unproved_tension_only_articles"] += 1

            enrich = enrichment.get(pair, {
                "paragraph_count": 0,
                "discretionary_markers": [],
                "has_discretionary_markers": False,
                "norm_rule_count": 0,
                "actionable_norm_count": 0,
                "norm_kinds": [],
                "numeric_penalty_rule_count": 0,
                "rule_profile": "declaratory_or_discretionary",
            })
            profile = enrich["rule_profile"]

            national_counts["total_live_articles"] += 1
            national_counts["corpus"][corpus_status] += 1
            national_counts["deep_semantics"][deep_status] += 1
            national_counts["deep_semantics"]["by_rule_profile"][profile]["total"] += 1
            national_counts["deep_semantics"]["by_rule_profile"][profile][deep_status] += 1
            national_counts["normverify"][nv_status] += 1
            national_counts["defect_audit"][defect_status] += 1

            next_cmd = _recommend_next_command(
                lid,
                art_key,
                corpus_status,
                deep_status,
                nv_status,
                defect_status,
                cand_mods,
                has_open_lead,
                root=root,
            )

            law_rows.append({
                "article": art_key,
                "corpus_status": corpus_status,
                "deep_semantic_status": deep_status,
                "registered_theorems": reg_thms,
                "candidate_modules": cand_mods,
                "paragraph_count": enrich["paragraph_count"],
                "norm_rule_count": enrich["norm_rule_count"],
                "actionable_norm_count": enrich["actionable_norm_count"],
                "numeric_penalty_rule_count": enrich["numeric_penalty_rule_count"],
                "discretionary_markers": enrich["discretionary_markers"],
                "rule_profile": profile,
                "normverify_status": nv_status,
                "defect_audit_status": defect_status,
                "confirmed_finding_ids": confirmed_ids,
                "confirmed_taxonomies": confirmed_taxonomies,
                "confirmed_by_taxonomy": confirmed_by_tax,
                "proved_defect_ids": proved_ids,
                "has_open_defect_lead": has_open_lead,
                "open_defect_lead_ids": open_leads,
                "unproved_ledger_lead_ids": unproved_ledger_ids,
                "dismissed_false_positive_ids": dismissed_fp_ids,
                "tension_candidate_count": len(tension_ids),
                "next_recommended_command": next_cmd,
            })

        articles_by_law[lid] = law_rows
        live_total = len(law_rows)
        if law_reg > 0:
            d_agg["registered_laws"] += 1
        d_agg["live_articles"] += live_total
        if corpus_status == "onboarded":
            d_agg["corpus_onboarded_articles"] += live_total
        d_agg["deep_registered_articles"] += law_reg
        d_agg["modeled_unregistered_articles"] += law_mod_unreg
        d_agg["deep_unmodeled_articles"] += law_unmod
        d_agg["normverify_complete_articles"] += law_nv_complete
        d_agg["normverify_partial_articles"] += law_nv_partial
        d_agg["normverify_source_unavailable_articles"] += law_nv_unavail
        d_agg["reviewed_confirmed_articles"] += law_reviewed_confirmed
        for tax in CONFIRMED_TAXONOMIES:
            d_agg["confirmed_articles_by_taxonomy"][tax] += law_confirmed_articles_by_tax[tax]
        d_agg["proved_defect_candidate_articles"] += law_proved
        d_agg["primary_unproved_defect_lead_articles"] += law_primary_unproved_lead
        d_agg["unproved_defect_lead_articles"] += law_open_lead_articles
        d_agg["unproved_ledger_lead_articles"] += law_unproved_ledger
        d_agg["deep_modeled_no_open_lead_articles"] += law_clean_modeled
        d_agg["unscreened_by_deep_model_articles"] += law_unscreened

        mod_parts = meta["module"].split(".")
        s_dept = mod_parts[2] if len(mod_parts) >= 4 else dept_en
        s_code = mod_parts[3] if len(mod_parts) >= 4 else lid
        uncovered_art = live_total - law_reg

        statute_summaries.append({
            "law_id": lid,
            "title_zh": meta.get("title_zh", meta["short_title"]),
            "short_title": meta["short_title"],
            "department": dept_zh,
            "department_en": dept_en,
            "skeleton_module": meta["module"],
            "live_articles": live_total,
            "corpus_status": corpus_status,
            "registered_articles": law_reg,
            "modeled_unregistered_articles": law_mod_unreg,
            "unmodeled_articles": law_unmod,
            "uncovered_articles": uncovered_art,
            "deep_coverage_pct": round(100.0 * law_reg / live_total, 2) if live_total else 0.0,
            "normverify_complete_articles": law_nv_complete,
            "normverify_partial_articles": law_nv_partial,
            "normverify_source_unavailable_articles": law_nv_unavail,
            "normverify_incomplete_articles": live_total - law_nv_complete,
            "reviewed_confirmed_articles": law_reviewed_confirmed,
            "confirmed_ledger_entries": _format_confirmed_entry_counts(
                defect_entry_stats["statute_confirmed_sets"].get(lid)
            ),
            "confirmed_articles_by_taxonomy": law_confirmed_articles_by_tax,
            "proved_defect_candidate_articles": law_proved,
            "primary_unproved_defect_lead_articles": law_primary_unproved_lead,
            "unproved_defect_leads": law_open_lead_articles,
            "unproved_ledger_leads": law_unproved_ledger,
            "deep_modeled_no_open_lead_articles": law_clean_modeled,
            "unscreened_by_deep_model_articles": law_unscreened,
            "exclusive_paths": {
                "semantics_dir": f"CnLaw/Semantics/{s_dept}/{lid}/",
                "semantic_coverage_shard": f"data/semantic_coverage/{lid}.json",
                "defect_findings_shard": f"data/defect_findings/{lid}.json",
                "normverify_registration_shard": f"scripts/norm_verify_registrations/{lid}.json",
                "generated_normverify_leaf": f"CnLaw/Generated/{s_dept}/{s_code}/NormVerify.lean",
                "corpus_national_shard": f"corpus/national/{lid}/source.json",
            },
        })

    tot = national_counts["total_live_articles"]
    defect_screened = (
        national_counts["defect_audit"]["reviewed_confirmed"]
        + national_counts["defect_audit"]["proved_defect_candidate"]
        + national_counts["defect_audit"]["deep_modeled_no_open_lead"]
    )
    national_counts["percentages"] = {
        "corpus_article_pct": round(100.0 * national_counts["corpus"]["onboarded"] / tot, 2) if tot else 0.0,
        "deep_semantics_article_pct": round(100.0 * national_counts["deep_semantics"]["registered"] / tot, 2) if tot else 0.0,
        "normverify_complete_article_pct": round(100.0 * national_counts["normverify"]["complete"] / tot, 2) if tot else 0.0,
        "defect_verified_or_modeled_pct": round(100.0 * defect_screened / tot, 2) if tot else 0.0,
    }
    national_counts["defect_audit"]["verified_or_deep_screened_total"] = defect_screened

    ordered_depts = [by_department[k] for k in sorted(by_department)]
    return {
        "national": national_counts,
        "departments": ordered_depts,
        "statutes": statute_summaries,
        "articles_by_law": articles_by_law,
    }


def summary_payload(matrix: dict[str, Any]) -> dict[str, Any]:
    return {
        "national": matrix["national"],
        "departments": matrix["departments"],
    }


def law_payload(matrix: dict[str, Any], law_id: str) -> dict[str, Any]:
    by_id = {row["law_id"]: row for row in matrix["statutes"]}
    if law_id not in by_id:
        raise ValueError(f"Unknown national law {law_id}")
    return {
        "statute": by_id[law_id],
        "articles": matrix["articles_by_law"][law_id],
    }


def _statute_work_weight(row: dict[str, Any], focus: str) -> int:
    uncov = row["uncovered_articles"]
    leads = row["unproved_defect_leads"]
    nv_rem = row["normverify_incomplete_articles"]
    base_lpt = uncov + 3 * leads
    if focus == "all":
        if uncov == 0 and leads == 0 and nv_rem == 0:
            return 0
        return base_lpt if base_lpt > 0 else nv_rem
    if focus == "deep-and-defects":
        if uncov == 0 and leads == 0:
            return 0
        return base_lpt
    if focus == "unproved-defects":
        if leads == 0:
            return 0
        return base_lpt
    if focus == "normverify":
        if nv_rem == 0:
            return 0
        return base_lpt if base_lpt > 0 else nv_rem
    raise ValueError(f"Unsupported focus {focus!r}")


def build_swarm_plan(
    matrix: dict[str, Any],
    *,
    workers: int = 24,
    focus: str = "all",
    department: str | None = None,
    shard: tuple[int, int] | None = None,
) -> dict[str, Any]:
    """Partition remaining statute work across N workers using greedy LPT along whole-statute law_id boundaries."""
    if workers < 1:
        raise ValueError("--workers must be >= 1")
    if focus not in FOCUS_CHOICES:
        raise ValueError(f"--focus must be one of {', '.join(FOCUS_CHOICES)}")
    valid_depts = sorted({row["department_en"] for row in matrix["statutes"]})
    if department is not None and department not in valid_depts:
        raise ValueError("Choose --department from " + ", ".join(valid_depts))
    if shard is not None:
        k, n = shard
        if n < 1 or k < 1 or k > n:
            raise ValueError(f"Invalid --shard {k}/{n}: expected 1 <= K <= N")
        if workers != n:
            raise ValueError(f"--workers {workers} does not match --shard {k}/{n}")

    candidates: list[tuple[int, dict[str, Any]]] = []
    for row in matrix["statutes"]:
        if department is not None and row["department_en"] != department:
            continue
        weight = _statute_work_weight(row, focus)
        if weight > 0:
            candidates.append((weight, row))

    # Deterministic LPT ordering: heaviest weight first, then unproved leads, uncovered articles, law_id
    candidates.sort(
        key=lambda item: (
            -item[0],
            -item[1]["unproved_defect_leads"],
            -item[1]["uncovered_articles"],
            item[1]["law_id"],
        )
    )

    buckets: dict[int, dict[str, Any]] = {
        wid: {
            "worker_id": wid,
            "total_weight": 0,
            "statute_count": 0,
            "uncovered_articles": 0,
            "modeled_unregistered_articles": 0,
            "unproved_defect_leads": 0,
            "unproved_ledger_leads": 0,
            "normverify_incomplete_articles": 0,
            "law_ids": [],
            "owned_paths": [],
            "statutes": [],
        }
        for wid in range(1, workers + 1)
    }
    heap: list[tuple[int, int, int]] = [(0, 0, wid) for wid in range(1, workers + 1)]
    heapq.heapify(heap)

    for weight, row in candidates:
        cur_weight, cur_count, wid = heapq.heappop(heap)
        b = buckets[wid]
        b["total_weight"] = cur_weight + weight
        b["statute_count"] = cur_count + 1
        b["uncovered_articles"] += row["uncovered_articles"]
        b["modeled_unregistered_articles"] += row["modeled_unregistered_articles"]
        b["unproved_defect_leads"] += row["unproved_defect_leads"]
        b["unproved_ledger_leads"] += row["unproved_ledger_leads"]
        b["normverify_incomplete_articles"] += row["normverify_incomplete_articles"]
        b["law_ids"].append(row["law_id"])
        paths = list(row["exclusive_paths"].values())
        b["owned_paths"].extend(paths)
        b["statutes"].append({
            "law_id": row["law_id"],
            "short_title": row["short_title"],
            "department_en": row["department_en"],
            "weight": weight,
            "live_articles": row["live_articles"],
            "uncovered_articles": row["uncovered_articles"],
            "modeled_unregistered_articles": row["modeled_unregistered_articles"],
            "unproved_defect_leads": row["unproved_defect_leads"],
            "unproved_ledger_leads": row["unproved_ledger_leads"],
            "normverify_incomplete_articles": row["normverify_incomplete_articles"],
            "corpus_status": row["corpus_status"],
            "exclusive_paths": row["exclusive_paths"],
        })
        heapq.heappush(heap, (b["total_weight"], b["statute_count"], wid))

    # Self-verify 0% law_id and file-path collision across all N workers
    seen_laws: set[str] = set()
    seen_paths: set[str] = set()
    for wid in range(1, workers + 1):
        b = buckets[wid]
        for lid in b["law_ids"]:
            if lid in seen_laws:
                raise AssertionError(f"Duplicate law_id {lid} across Swarm workers")
            seen_laws.add(lid)
        for p in b["owned_paths"]:
            if p in seen_paths:
                raise AssertionError(f"Colliding owned path {p} across Swarm workers")
            seen_paths.add(p)

    all_weights = [buckets[wid]["total_weight"] for wid in range(1, workers + 1)]
    non_empty_weights = [w for w in all_weights if w > 0]
    worker_list = [buckets[shard[0]]] if shard is not None else [buckets[wid] for wid in range(1, workers + 1)]

    return {
        "workers_total": workers,
        "focus": focus,
        "department_filter": department,
        "selected_shard": f"{shard[0]}/{shard[1]}" if shard is not None else None,
        "weight_formula": "uncovered_articles + 3 * unproved_defect_leads",
        "partition_boundary": "whole_statute_law_id",
        "zero_collision_verified": True,
        "assigned_statutes_total": len(candidates),
        "total_work_weight": sum(all_weights),
        "max_worker_weight": max(all_weights) if all_weights else 0,
        "min_active_worker_weight": min(non_empty_weights) if non_empty_weights else 0,
        "workers": worker_list,
    }


def _print_summary(payload: dict[str, Any]) -> None:
    nat = payload["national"]
    tot = nat["total_live_articles"]
    pct = nat["percentages"]
    corp = nat["corpus"]
    deep = nat["deep_semantics"]
    nv = nat["normverify"]
    dfa = nat["defect_audit"]

    print(
        f"=== National 300-Statute 4-Layer Article Coverage Matrix "
        f"({nat['total_laws']} laws / {tot:,} in-force articles) ==="
    )
    print(
        f"1. Corpus Full-Text Layer      : {corp['onboarded']:,}/{tot:,} articles ({pct['corpus_article_pct']:.2f}%) "
        f"across {corp['onboarded_laws']}/{nat['total_laws']} onboarded laws "
        f"({corp['needs_mirror_onboard_laws']} laws / {corp['needs_mirror_onboard']:,} articles need mirror onboarding)"
    )
    print(
        f"2. Deep Semantic Modeling Layer: {deep['registered']:,}/{tot:,} registered articles "
        f"({pct['deep_semantics_article_pct']:.2f}%) across {deep['registered_laws']}/{nat['total_laws']} laws | "
        f"modeled_unregistered (ready to backfill): {deep['modeled_unregistered']:,} | "
        f"unmodeled: {deep['unmodeled']:,}"
    )
    prof = deep["by_rule_profile"]
    print(
        f"   Rule Density & Discretion   : "
        f"hard_computable={prof['hard_computable']['registered']:,}/{prof['hard_computable']['total']:,} reg, "
        f"computable_with_discretion={prof['computable_with_discretion']['registered']:,}/{prof['computable_with_discretion']['total']:,} reg, "
        f"declaratory_or_discretionary={prof['declaratory_or_discretionary']['registered']:,}/{prof['declaratory_or_discretionary']['total']:,} reg"
    )
    print(
        f"3. NormVerify Alignment Layer  : {nv['complete']:,}/{tot:,} complete ({pct['normverify_complete_article_pct']:.2f}%) | "
        f"partial: {nv['partial']:,} | sourceUnavailable: {nv['sourceUnavailable']:,} | unverified: {nv['unverified']:,}"
    )
    ce = dfa["confirmed_ledger_entries"]
    cet = ce["by_taxonomy"]
    cat = dfa["confirmed_articles_by_taxonomy"]
    print(
        f"4. Suspected Finding & Review  : {dfa['verified_or_deep_screened_total']:,}/{tot:,} proved/modeled "
        f"({pct['defect_verified_or_modeled_pct']:.2f}%) | "
        f"reviewed_confirmed_articles: {dfa['reviewed_confirmed']:,} | "
        f"proved_defect_candidate: {dfa['proved_defect_candidate']:,} | "
        f"unproved_defect_lead (primary): {dfa['unproved_defect_lead']:,} | "
        f"open_defect_lead_articles (all): {dfa['open_defect_lead_articles']:,} "
        f"(ledger={dfa['unproved_ledger_lead_articles']:,}, tension={dfa['unproved_tension_only_articles']:,}) | "
        f"deep_modeled_no_open_lead: {dfa['deep_modeled_no_open_lead']:,} | "
        f"unscreened_by_deep_model: {dfa['unscreened_by_deep_model']:,}"
    )
    print(
        f"   Reviewed Confirmed Taxonomy : "
        f"ledger_entries={ce['total']} "
        f"(legislativeDefect/立法技术瑕疵={cet['legislativeDefect']}, "
        f"interpretiveGap/待补解释空白={cet['interpretiveGap']}, "
        f"constructiveLeave/立法有意留白={cet['constructiveLeave']}) | "
        f"involved_articles={dfa['reviewed_confirmed']} "
        f"(legislativeDefect={cat['legislativeDefect']}, "
        f"interpretiveGap={cat['interpretiveGap']}, "
        f"constructiveLeave={cat['constructiveLeave']})"
    )
    print()
    print(
        "department_en\tlaws\tlive_articles\tcorpus_onboarded\tdeep_registered\t"
        "modeled_unreg\tnormverify_complete\tconfirmed_entries(D/G/L)\treviewed_or_proved_articles\topen_unproved_lead_articles"
    )
    for dept in payload["departments"]:
        proved_sum = dept["reviewed_confirmed_articles"] + dept["proved_defect_candidate_articles"]
        dce = dept["confirmed_ledger_entries"]
        dcet = dce["by_taxonomy"]
        ce_str = f"{dce['total']}({dcet['legislativeDefect']}/{dcet['interpretiveGap']}/{dcet['constructiveLeave']})"
        print(
            f"{dept['department_en']}\t{dept['laws']}\t{dept['live_articles']}\t"
            f"{dept['corpus_onboarded_articles']}\t{dept['deep_registered_articles']}\t"
            f"{dept['modeled_unregistered_articles']}\t{dept['normverify_complete_articles']}\t"
            f"{ce_str}\t{proved_sum}\t{dept['unproved_defect_lead_articles']}"
        )


def _print_law_report(payload: dict[str, Any]) -> None:
    st = payload["statute"]
    sce = st["confirmed_ledger_entries"]
    scet = sce["by_taxonomy"]
    scat = st["confirmed_articles_by_taxonomy"]
    print(
        f"=== {st['law_id']} {st['title_zh']} ({st['department_en']} / {st['department']}) — "
        f"{st['live_articles']} live articles ==="
    )
    print(
        f"Corpus: {st['corpus_status']} | "
        f"Deep Semantics: {st['registered_articles']}/{st['live_articles']} registered "
        f"({st['deep_coverage_pct']:.2f}%), {st['modeled_unregistered_articles']} modeled_unregistered | "
        f"NormVerify: {st['normverify_complete_articles']} complete, {st['normverify_partial_articles']} partial, "
        f"{st['normverify_source_unavailable_articles']} sourceUnavailable"
    )
    print(
        f"Review & Findings: reviewed_confirmed={sce['total']} ledger entries "
        f"(legislativeDefect={scet['legislativeDefect']}, interpretiveGap={scet['interpretiveGap']}, "
        f"constructiveLeave={scet['constructiveLeave']}) across {st['reviewed_confirmed_articles']} articles "
        f"(legislativeDefect={scat['legislativeDefect']}, interpretiveGap={scat['interpretiveGap']}, "
        f"constructiveLeave={scat['constructiveLeave']}) | "
        f"proved_candidates={st['proved_defect_candidate_articles']} articles | "
        f"open_unproved_leads={st['unproved_defect_leads']} articles (ledger={st['unproved_ledger_leads']})"
    )
    print("article\tcorpus\tdeep_semantics\trule_profile\tnormverify\tdefect_audit\topen_leads\tnext_recommended_command")
    for row in payload["articles"]:
        disc = ",".join(row["discretionary_markers"]) if row["discretionary_markers"] else "-"
        prof = f"{row['rule_profile']}(norms={row['norm_rule_count']},num={row['numeric_penalty_rule_count']},disc={disc})"
        leads = ",".join(row["open_defect_lead_ids"]) if row["open_defect_lead_ids"] else "-"
        status_cell = row["defect_audit_status"]
        if row["confirmed_taxonomies"]:
            status_cell = f"{status_cell}[{','.join(row['confirmed_taxonomies'])}]"
        if row["has_open_defect_lead"] and row["defect_audit_status"] != "unproved_defect_lead":
            status_cell = f"{status_cell}[+open_lead]"
        print(
            f"{row['article']}\t{row['corpus_status']}\t{row['deep_semantic_status']}\t"
            f"{prof}\t{row['normverify_status']}\t{status_cell}\t"
            f"{leads}\t{row['next_recommended_command']}"
        )


def _print_swarm_plan(plan: dict[str, Any]) -> None:
    print(
        f"=== Zero-Collision Swarm Partition Plan (workers={plan['workers_total']}, focus={plan['focus']}, "
        f"assigned_statutes={plan['assigned_statutes_total']}, total_weight={plan['total_work_weight']:,}, "
        f"weight_range={plan['min_active_worker_weight']:,}..{plan['max_worker_weight']:,}, "
        f"zero_collision_verified={plan['zero_collision_verified']}) ==="
    )
    print("worker\tstatutes\tweight\tuncovered_articles\tmodeled_unreg\tunproved_leads\tnormverify_rem\tlaw_ids")
    for w in plan["workers"]:
        laws_str = ",".join(w["law_ids"]) if w["law_ids"] else "-"
        print(
            f"worker-{w['worker_id']:02d}\t{w['statute_count']}\t{w['total_weight']}\t"
            f"{w['uncovered_articles']}\t{w['modeled_unregistered_articles']}\t"
            f"{w['unproved_defect_leads']}\t{w['normverify_incomplete_articles']}\t{laws_str}"
        )


def _parse_shard_arg(raw: str) -> tuple[int, int]:
    match = _SHARD_SPEC_RE.match(raw.strip())
    if not match:
        raise ValueError(f"Invalid --shard {raw!r}: expected K/N such as 1/24")
    k, n = int(match.group(1)), int(match.group(2))
    if n < 1 or k < 1 or k > n:
        raise ValueError(f"Invalid --shard {raw!r}: require 1 <= K <= N")
    return k, n


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--summary", action="store_true", help="Print national & 9-department 4-layer progress matrix")
    parser.add_argument("--law", metavar="CN_XX_YYY", help="Print complete article-by-article 4-layer table for one law")
    parser.add_argument("--swarm-plan", action="store_true", help="Partition remaining work into disjoint whole-statute shards")
    parser.add_argument("--workers", type=int, default=None, help="Number of parallel Swarm workers (default: 24)")
    parser.add_argument("--focus", choices=FOCUS_CHOICES, default="all", help="Work focus for --swarm-plan")
    parser.add_argument("--department", help="Filter --swarm-plan by English department ID, e.g. Economic")
    parser.add_argument("--shard", metavar="K/N", help="Select single worker shard K of N in --swarm-plan")
    parser.add_argument("--json", action="store_true", help="Emit deterministic JSON output")
    args = parser.parse_args(argv)

    modes = sum(bool(x) for x in (args.summary, args.law, args.swarm_plan))
    if modes > 1:
        parser.error("Choose at most one mode from --summary, --law, or --swarm-plan")
    if not args.swarm_plan and (args.workers is not None or args.shard is not None or args.department is not None or args.focus != "all"):
        parser.error("--workers, --focus, --department, and --shard require --swarm-plan")

    try:
        shard_tuple = _parse_shard_arg(args.shard) if args.shard else None
        workers = args.workers if args.workers is not None else (shard_tuple[1] if shard_tuple else 24)
        matrix = build_coverage_matrix(ROOT)
        if args.law:
            payload = law_payload(matrix, args.law)
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2))
            else:
                _print_law_report(payload)
            return
        if args.swarm_plan:
            plan = build_swarm_plan(
                matrix,
                workers=workers,
                focus=args.focus,
                department=args.department,
                shard=shard_tuple,
            )
            if args.json:
                print(json.dumps(plan, ensure_ascii=False, indent=2))
            else:
                _print_swarm_plan(plan)
            return
        payload = summary_payload(matrix)
        if args.json:
            print(json.dumps(payload, ensure_ascii=False, indent=2))
        else:
            _print_summary(payload)
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
