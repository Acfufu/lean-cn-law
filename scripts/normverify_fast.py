#!/usr/bin/env python3
"""Fast single-shot targeted Semantics conformance + NormVerify edit-verify loop.

Supports 24-way lock-free concurrent swarm execution via `--worker-overlay <dir>`,
compiling only the edited `.lean` module into `<dir>/<ModPath>.olean` and prepending
`<dir>` ahead of `.lake/build/lib/lean` on `LEAN_PATH` before running ONE combined
temporary Lean driver executing:
  (a) `auditSemantics [target_mod]` with scoped `SourceStructure`, scoped
      `CompleteSourceEvidence`, and full `registeredCatalog` (#2348 anti-bypass),
  (b) `discoverNormVerifyFor` scoped discovery, and
  (c) `enumerationProjectionRegressions` / `organizationActorRegressions` +
      `articleRecordCoverage` -> `full_article_conclusion`.
"""
from __future__ import annotations

import argparse
from copy import deepcopy
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import corpus_checksums  # noqa: E402
from generation import build_norm_verify  # noqa: E402
from parsers import (  # noqa: E402
    ARTICLE_LABEL_RE,
    DOTTED,
    ITEM_RE,
    Article,
    ArticleId,
    article_parts,
    child_paths,
    lean_article_id,
    parse_article_identity,
    parse_china_law_dir,
    parse_cn_numeral,
    parse_single_markdown,
)
import semantic_coverage  # noqa: E402
import statute_catalog  # noqa: E402
from verification import check_semantics_conformance  # noqa: E402

LAW_ID_RE = re.compile(r"\bcn_\d{2}_\d{3}\b")
IMPORT_RE = re.compile(r"^import\s+([A-Za-z_][A-Za-z0-9_.]*)", re.MULTILINE)
QUOTED_STR_RE = re.compile(r'"((?:[^"\\]|\\.)*)"')
PART_MOD_RE = re.compile(r"^CnLawNational\.[SN]\.[A-Za-z0-9_.]+\.Part\d{3}$")
LEGAL_ORG_OWNER_RE = re.compile(r"\blegal_organization(?:_distinction)?\b")
LEGAL_EDITION_OWNER_RE = re.compile(r"\blegal_edition_family\b")
INT_LITERAL_RE = re.compile(r"\b([1-9][0-9]*)\b")
DOTTED_LITERAL_RE = re.compile(r"\b([1-9][0-9]*\.[0-9]+)\b")
VALIDITY_SYMBOL_RE = re.compile(
    r"\b(?:ValidityEvents|EditionHistory)\.([A-Za-z_][A-Za-z0-9_']*)\b"
)

ALLOWED_SHARD_KEYS = frozenset({
    "law",
    "edition",
    "effective",
    "sha256",
    "statute",
    "fingerprint",
    "items",
    "declaration",
    "owner",
    "imports",
    "checks",
    "complete_text",
    "models",
})


def normalize_module_name(value: str, root: Path = ROOT) -> str:
    """Normalize a Lean module name or relative/absolute `.lean` path under `CnLaw.Semantics.`."""
    cleaned = value.strip()
    if not cleaned:
        raise ValueError("Module name must not be empty")
    if cleaned.endswith(".lean") or "/" in cleaned or "\\" in cleaned:
        candidate = Path(cleaned)
        if candidate.is_absolute():
            resolved = candidate.resolve()
            root_resolved = root.resolve()
            if not resolved.is_relative_to(root_resolved):
                raise ValueError(f"Module path is outside repository root: {value}")
            rel = resolved.relative_to(root_resolved)
        else:
            rel = Path(cleaned.replace("\\", "/"))
        if rel.suffix == ".lean":
            rel = rel.with_suffix("")
        cleaned = ".".join(rel.parts)
    if not cleaned.startswith("CnLaw.Semantics."):
        raise ValueError(f"Target module must belong to CnLaw.Semantics.*: {cleaned}")
    if not all(part.isidentifier() for part in cleaned.split(".")):
        raise ValueError(f"Invalid Lean module identifier: {cleaned}")
    lean_file = root.joinpath(*cleaned.split(".")).with_suffix(".lean")
    if not lean_file.is_file():
        raise ValueError(f"Target Lean file does not exist: {lean_file}")
    return cleaned


def parse_article_filters(raw_tokens: list[str] | None) -> set[tuple[int | str, int]] | None:
    """Parse CLI `--articles` tokens into `(article, suffix)` pairs matching Discovery JSON."""
    if not raw_tokens:
        return None
    parsed: set[tuple[int | str, int]] = set()
    for raw in raw_tokens:
        for token in raw.split(","):
            piece = token.strip()
            if not piece:
                continue
            if piece in {"0", "body"}:
                parsed.add((0, 0))
            elif piece.startswith("第"):
                label = piece if piece.endswith("条") or "条之" in piece else f"{piece}条"
                art_id = parse_article_identity(label)
                if art_id.dot:
                    parsed.add((f"{art_id.base}.{art_id.dot}", 0))
                else:
                    parsed.add((art_id.base, art_id.suffix))
            elif re.fullmatch(DOTTED, piece):
                parsed.add((piece, 0))
            elif m := re.fullmatch(r"([1-9][0-9]*)_([0-9]+)", piece):
                parsed.add((int(m.group(1)), int(m.group(2))))
            elif re.fullmatch(r"[1-9][0-9]*", piece):
                parsed.add((int(piece), 0))
            else:
                raise ValueError(f"Invalid --articles specifier: {piece!r}")
    return parsed or None


def _article_live_key(article_no: int | ArticleId) -> str:
    if article_no == 0:
        return "body"
    if isinstance(article_no, ArticleId) and article_no.dot:
        return f"{article_no.base}_dot_{article_no.dot}"
    base, suffix = article_parts(article_no)
    return f"{base}_{suffix}" if suffix else str(base)


def _article_base_tag(article_no: int | ArticleId) -> int | str:
    if article_no == 0:
        return 0
    if isinstance(article_no, ArticleId) and article_no.dot:
        return f"{article_no.base}.{article_no.dot}"
    base, _ = article_parts(article_no)
    return base


def _load_national_catalog(root: Path = ROOT) -> dict[str, dict]:
    data = json.loads((root / "reports/national_300_skeleton_index.json").read_text(encoding="utf-8"))
    return {row["law_id"]: row for row in data["statutes"]}


def _load_manifest_data(root: Path = ROOT) -> dict:
    from corpus_manifest import load_corpus_manifest

    return load_corpus_manifest(root)


def _load_identity_links(root: Path = ROOT) -> list[dict]:
    catalog_sources = root / "corpus/catalog/sources.json"
    if not catalog_sources.is_file():
        return []
    return json.loads(catalog_sources.read_text(encoding="utf-8")).get("law_identity_links", [])


def _attach_verified_law_aliases(
    sources: dict[str, dict],
    *,
    root: Path = ROOT,
    national_by_id: dict[str, dict] | None = None,
) -> dict[str, dict]:
    """Attach reviewed `law_identity_links` aliases using `read_verified_corpus` (supports per_article_dir)."""
    corpora = _load_manifest_data(root).get("corpora", [])
    links = _load_identity_links(root)
    national_map = _load_national_catalog(root) if national_by_id is None else national_by_id
    result = {name: {**row, "law_aliases": list(row.get("law_aliases", []))} for name, row in sources.items()}
    proposals: dict[tuple[str, str], set[tuple[str, str]]] = {}
    for link in links:
        if not link.get("source") or not link.get("corpus_id") or not link.get("national_law_id"):
            raise ValueError("Incomplete reviewed law identity link")
        if any(
            lid == link["corpus_id"] and lid != link["national_law_id"]
            for lid in national_map
        ):
            raise ValueError("Reviewed corpus alias collides with a different registered law")
        texts = [row for row in corpora if row["id"] == link["corpus_id"]]
        meta = national_map.get(link["national_law_id"])
        if len(texts) != 1 or meta is None:
            continue
        text = texts[0]
        edition = text.get("amended_date") or text.get("enacted_date")
        effective = text.get("effective_date")
        if not edition or not effective or effective != meta.get("effective_date") or text.get("title_zh") != meta.get("title_zh"):
            continue
        corpus_checksums.read_verified_corpus(root, text)
        for name, source in result.items():
            if (source["law"], source["edition"], source["effective"], source["sha256"]) == (
                meta["law_id"],
                edition,
                effective,
                meta["sha256"],
            ):
                proposals.setdefault((text["id"], edition), set()).add((name, text["sha256"]))
    for (alias, _), candidates in proposals.items():
        if len(candidates) == 1:
            name, _ = next(iter(candidates))
            if alias != result[name]["law"] and alias not in result[name]["law_aliases"]:
                result[name]["law_aliases"].append(alias)
    return result


def _merge_registration_shards(
    base_registrations: dict,
    registrations_path: Path,
    root: Path,
    national_by_id: dict[str, dict],
) -> dict:
    """Load base registrations plus optional `scripts/norm_verify_registrations/*.json` shards."""
    try:
        import norm_verify_registrations as nvr_mod  # type: ignore[import-not-found]
    except ImportError:
        nvr_mod = None
    loader = (
        getattr(nvr_mod, "load_norm_verify_registrations", getattr(nvr_mod, "load_registrations", None))
        if nvr_mod is not None
        else None
    )
    if loader is not None:
        return loader(registrations_path=registrations_path, root=root)

    data = deepcopy(base_registrations)
    shards_dir = registrations_path.with_suffix("")
    if not shards_dir.is_dir():
        return data

    groups_by_mod = {g["module"]: g for g in data.get("groups", [])}
    seen_decls = {s["declaration"] for s in data.get("sources", [])}
    seen_law_editions = {(s["law"], s["edition"]) for s in data.get("sources", [])}
    existing_law_owners: dict[str, str] = {}
    for s in data.get("sources", []):
        existing_law_owners.setdefault(s["law"], s["owner"])

    for shard_path in sorted(shards_dir.glob("*.json")):
        shard = json.loads(shard_path.read_text(encoding="utf-8"))
        if not isinstance(shard, dict):
            raise ValueError(f"Registration shard must be a JSON object: {shard_path}")
        unknown = set(shard) - ALLOWED_SHARD_KEYS
        if unknown:
            raise ValueError(f"Unknown keys in registration shard {shard_path}: {sorted(unknown)}")
        law = shard.get("law")
        edition = shard.get("edition")
        if not isinstance(law, str) or not law.strip():
            raise ValueError(f"Registration shard missing 'law': {shard_path}")
        stem = shard_path.stem
        is_historical = stem.startswith(f"{law}__")
        if stem != law and not is_historical:
            raise ValueError(f"Shard filename stem {stem!r} must match law {law!r} or '{law}__<edition>'")
        meta = national_by_id.get(law)
        if not isinstance(edition, str) or not edition.strip():
            raise ValueError(f"Registration shard missing 'edition': {shard_path}")
        if meta is not None and not is_historical:
            s_mod = meta["module"]
            n_mod = s_mod.replace("CnLawNational.S.", "CnLawNational.N.", 1)
            if not root.joinpath(*n_mod.split(".")).with_suffix(".lean").is_file():
                raise ValueError(f"Missing national Norm module {n_mod} for shard {shard_path}")
            serial_mod = s_mod.rsplit(".", 1)[-1]
            default_owner = existing_law_owners.get(
                law, f"CnLaw.Generated.{meta['department_en']}.{serial_mod}.NormVerify"
            )
            default_decl = f"NormSemanticsPilot.snapshot_{law}"
            effective = shard.get("effective", meta["effective_date"])
            sha256 = shard.get("sha256", meta["sha256"])
            statute_decl = shard.get("statute", f"{s_mod}.statute")
            fingerprint_decl = shard.get("fingerprint", f"{s_mod}.sha256")
            items_decl = shard.get("items", f"{n_mod}.items")
            if (effective, sha256, statute_decl, fingerprint_decl, items_decl) != (
                meta["effective_date"],
                meta["sha256"],
                f"{s_mod}.statute",
                f"{s_mod}.sha256",
                f"{n_mod}.items",
            ):
                raise ValueError(f"Shard metadata disagrees with national skeleton index: {shard_path}")
        else:
            if meta is not None:
                serial_mod = meta["module"].rsplit(".", 1)[-1]
                default_owner = existing_law_owners.get(
                    law, f"CnLaw.Generated.{meta['department_en']}.{serial_mod}.NormVerify"
                )
            else:
                default_owner = shard.get("owner", "")
            default_decl = f"NormSemanticsPilot.snapshot_{law}_{edition.replace('-', '_')}"
            effective = shard["effective"]
            sha256 = shard["sha256"]
            statute_decl = shard["statute"]
            fingerprint_decl = shard["fingerprint"]
            items_decl = shard["items"]

        decl = shard.get("declaration", default_decl)
        owner = shard.get("owner", default_owner)
        build_norm_verify.lean_name(decl)
        build_norm_verify.lean_name(owner)
        if decl in seen_decls or (law, edition) in seen_law_editions:
            raise ValueError(f"Duplicate registration declaration or (law, edition) in shard: {shard_path}")
        seen_decls.add(decl)
        seen_law_editions.add((law, edition))
        existing_law_owners.setdefault(law, owner)

        source_entry: dict[str, Any] = {
            "declaration": decl,
            "owner": owner,
            "law": law,
            "edition": edition,
            "effective": effective,
            "items": items_decl,
            "statute": statute_decl,
            "fingerprint": fingerprint_decl,
            "sha256": sha256,
        }
        if "complete_text" in shard:
            source_entry["complete_text"] = shard["complete_text"]
        data.setdefault("sources", []).append(source_entry)
        if owner not in groups_by_mod:
            group = {
                "module": owner,
                "imports": list(shard.get("imports", [])),
                "checks": list(shard.get("checks", [])),
                "witnesses": [],
                "sources": [decl],
            }
            groups_by_mod[owner] = group
            data.setdefault("groups", []).append(group)
        else:
            if decl not in groups_by_mod[owner].setdefault("sources", []):
                groups_by_mod[owner]["sources"].append(decl)
    return data


def _autodiscover_manifest_sources(
    sources: dict[str, dict],
    *,
    root: Path,
    national_by_id: dict[str, dict],
) -> dict[str, dict]:
    """Synthesize in-memory snapshot entries for verified corpus national laws not yet in registrations."""
    existing_laws = {s["law"] for s in sources.values()}
    result = dict(sources)
    manifest_corpora = [
        e for e in _load_manifest_data(root).get("corpora", [])
        if e.get("norm_level") == "nationalLaw"
    ]
    links = _load_identity_links(root)
    link_by_law = {row["national_law_id"]: row["corpus_id"] for row in links if "national_law_id" in row and "corpus_id" in row}

    for law_id, meta in sorted(national_by_id.items()):
        if law_id in existing_laws:
            continue
        s_mod = meta["module"]
        n_mod = s_mod.replace("CnLawNational.S.", "CnLawNational.N.", 1)
        if not root.joinpath(*n_mod.split(".")).with_suffix(".lean").is_file():
            continue

        shard_source = root / "corpus/national" / law_id / "source.json"
        if shard_source.is_file():
            raw_loaded = json.loads(shard_source.read_text(encoding="utf-8"))
            if isinstance(raw_loaded, list) and len(raw_loaded) == 1 and isinstance(raw_loaded[0], dict):
                raw_meta = raw_loaded[0]
            elif (
                isinstance(raw_loaded, dict)
                and isinstance(raw_loaded.get("sources"), list)
                and len(raw_loaded["sources"]) == 1
                and isinstance(raw_loaded["sources"][0], dict)
            ):
                raw_meta = raw_loaded["sources"][0]
            elif isinstance(raw_loaded, dict):
                raw_meta = raw_loaded
            else:
                raw_meta = None
            if isinstance(raw_meta, dict) and raw_meta.get("law_id") == law_id and raw_meta.get("kind") == "consolidated_edition":
                edition = raw_meta.get("edition", "")
                effective = raw_meta.get("effective_date", meta["effective_date"])
                if edition and effective == meta["effective_date"]:
                    decl = f"NormSemanticsPilot.snapshot_{law_id}"
                    serial_mod = s_mod.rsplit(".", 1)[-1]
                    ct_spec: dict[str, Any] = {"manifest": f"corpus/national/{law_id}/source.json"}
                    if isinstance(raw_meta.get("file"), str) and raw_meta["file"]:
                        ct_spec["file"] = raw_meta["file"]
                    result[decl] = {
                        "declaration": decl,
                        "owner": f"CnLaw.Generated.{meta['department_en']}.{serial_mod}.NormVerify",
                        "law": law_id,
                        "edition": edition,
                        "effective": effective,
                        "items": f"{n_mod}.items",
                        "statute": f"{s_mod}.statute",
                        "fingerprint": f"{s_mod}.sha256",
                        "sha256": meta["sha256"],
                        "complete_text": ct_spec,
                        "law_aliases": [],
                        "_autodiscovered": True,
                    }
                    continue

        matched_entries = _find_matching_manifest_entries(law_id, meta, manifest_corpora, link_by_law)
        if not matched_entries:
            continue
        editions = {e.get("amended_date") or e.get("enacted_date") for e in matched_entries}
        effectives = {e.get("effective_date") for e in matched_entries}
        if len(editions) != 1 or None in editions or effectives != {meta["effective_date"]}:
            continue
        edition = next(iter(editions))
        assert isinstance(edition, str)
        decl = f"NormSemanticsPilot.snapshot_{law_id}"
        serial_mod = s_mod.rsplit(".", 1)[-1]
        candidate_source: dict[str, Any] = {
            "declaration": decl,
            "owner": f"CnLaw.Generated.{meta['department_en']}.{serial_mod}.NormVerify",
            "law": law_id,
            "edition": edition,
            "effective": meta["effective_date"],
            "items": f"{n_mod}.items",
            "statute": f"{s_mod}.statute",
            "fingerprint": f"{s_mod}.sha256",
            "sha256": meta["sha256"],
            "complete_text": (
                {"manifest": "corpus/manifest.json", "corpus_id": matched_entries[0]["id"]}
                if len(matched_entries) == 1
                else {"manifest": "corpus/manifest.json", "corpus_ids": [e["id"] for e in matched_entries]}
            ),
            "law_aliases": [],
            "_autodiscovered": True,
        }
        result[decl] = candidate_source
    return result


def _find_matching_manifest_entries(
    law_id: str,
    meta: dict,
    manifest_corpora: list[dict],
    link_by_law: dict[str, str],
) -> list[dict]:
    linked_id = link_by_law.get(law_id)
    exact = [
        e for e in manifest_corpora
        if e.get("effective_date") == meta["effective_date"]
        and (
            (linked_id and e.get("id") == linked_id)
            or e.get("title_zh") == meta["title_zh"]
            or (meta.get("mirror_path") and e.get("china_law_path") == meta["mirror_path"])
        )
    ]
    if len(exact) == 1:
        return exact
    multi_book = [
        e for e in manifest_corpora
        if e.get("effective_date") == meta["effective_date"]
        and isinstance(e.get("title_zh"), str)
        and e["title_zh"].startswith(f"{meta['title_zh']}（")
    ]
    return multi_book if len(multi_book) > 1 else []


def load_fast_registrations(
    root: Path = ROOT,
    registrations_path: Path | None = None,
    *,
    autodiscover_manifest: bool = True,
) -> tuple[dict, dict[str, dict]]:
    """Load registrations + shards + fail-closed verified corpus national snapshots."""
    reg_file = (root / "scripts/norm_verify_registrations.json") if registrations_path is None else Path(registrations_path)
    national_by_id = _load_national_catalog(root)
    base_raw = json.loads(reg_file.read_text(encoding="utf-8"))
    merged = _merge_registration_shards(base_raw, reg_file, root, national_by_id)
    merged = build_norm_verify.with_validity_snapshots(merged)
    sources = {}
    for source in merged["sources"]:
        name = build_norm_verify.lean_name(source["declaration"])
        if name in sources:
            raise ValueError(f"Duplicate snapshot declaration: {name}")
        for key in ("items", "statute", "fingerprint"):
            decl = build_norm_verify.lean_name(source[key])
            mod = decl.rsplit(".", 1)[0]
            if not mod.startswith("CnLawNational.") or not root.joinpath(*mod.split(".")).with_suffix(".lean").is_file():
                raise ValueError(f"Missing national source module: {mod}")
        if not re.fullmatch(r"[0-9a-f]{64}", source["sha256"]) or not source["law"] or not source["edition"] or not source["effective"]:
            raise ValueError(f"Incomplete source identity: {name}")
        sources[name] = dict(source)
    sources = _attach_verified_law_aliases(sources, root=root, national_by_id=national_by_id)
    if autodiscover_manifest:
        sources = _autodiscover_manifest_sources(sources, root=root, national_by_id=national_by_id)
        sources = _attach_verified_law_aliases(sources, root=root, national_by_id=national_by_id)
    return merged, sources


def _parse_verified_manifest_entry(
    entry: dict,
    source: dict,
    meta: dict,
    root: Path,
    *,
    allow_multi_book_prefix: bool,
    linked_corpus_ids: set[str],
) -> list[Article]:
    if entry.get("norm_level") != "nationalLaw":
        raise ValueError(f"{entry.get('id')}: expected norm_level == 'nationalLaw'")
    entry_edition = entry.get("amended_date") or entry.get("enacted_date")
    if entry_edition != source["edition"] or entry.get("effective_date") != source["effective"]:
        raise ValueError(
            f"{entry.get('id')}: edition/effective ({entry_edition}, {entry.get('effective_date')}) "
            f"does not match ({source['edition']}, {source['effective']})"
        )
    if not allow_multi_book_prefix and entry.get("expected_start_article", 1) != 1:
        raise ValueError(f"{entry.get('id')}: partial corpus start article {entry.get('expected_start_article')}")

    title_matches = entry.get("title_zh") == meta["title_zh"] or (
        allow_multi_book_prefix
        and isinstance(entry.get("title_zh"), str)
        and entry["title_zh"].startswith(f"{meta['title_zh']}（")
    )
    mirror_matches = bool(meta.get("mirror_path")) and entry.get("china_law_path") == meta.get("mirror_path")
    link_matches = entry.get("id") in linked_corpus_ids
    if not (title_matches or mirror_matches or link_matches):
        raise ValueError(f"{entry.get('id')}: corpus identity does not match {source['law']} ({meta['title_zh']})")

    resolved_root = root.resolve()
    verified_bytes = corpus_checksums.read_verified_corpus(resolved_root, entry)
    if entry.get("format") == "per_article_dir":
        pins = entry["files_sha256"]
        body_pairs = [
            (name, pins[name])
            for name in sorted(pins)
            if name not in ("README.md", "目录.md")
        ]
        actual_body_digest = statute_catalog.instrument_body_digest(body_pairs)
        if actual_body_digest != source["sha256"]:
            raise ValueError(
                f"{entry.get('id')}: per_article_dir body digest {actual_body_digest} != {source['sha256']}"
            )
        parsed = parse_china_law_dir(
            entry["id"],
            resolved_root / entry["local_file"],
            rel_root=resolved_root,
            verified_bytes=verified_bytes,
        )
    else:
        rel_file = entry["local_file"]
        raw = verified_bytes[rel_file]
        parsed = parse_single_markdown(entry["id"], resolved_root / rel_file, rel_file, source_bytes=raw)
    for art in parsed:
        art.law_id = source["law"]
    return parsed


def _verify_live_completeness(
    articles: list[Article],
    source: dict,
    meta: dict,
    root: Path,
) -> None:
    live_keys = semantic_coverage._live_articles(root, meta)
    expected_numbered = live_keys - {"body"}
    seen_numbered: set[str] = set()
    non_reserved = [a for a in articles if not a.reserved]
    if meta.get("is_unnumbered_body") or (live_keys == {"body"} and not expected_numbered):
        if len(non_reserved) != 1 or non_reserved[0].article_no != 0:
            raise ValueError(f"{source['law']}: unnumbered body completeness check failed")
        return
    if not expected_numbered:
        raise ValueError(f"{source['law']}: skeleton has zero numbered live articles")
    for art in articles:
        key = _article_live_key(art.article_no)
        if key != "body" and key in seen_numbered:
            raise ValueError(f"{source['law']}: duplicate article {key} across corpus parts")
        if not art.reserved and key != "body":
            seen_numbered.add(key)
    if seen_numbered != expected_numbered:
        missing = sorted(expected_numbered - seen_numbered)[:5]
        extra = sorted(seen_numbered - expected_numbered)[:5]
        raise ValueError(
            f"{source['law']}: incomplete or mismatched corpus articles "
            f"(parsed {len(seen_numbered)} vs skeleton {len(expected_numbered)}; "
            f"missing={missing}, extra={extra})"
        )


def verified_complete_articles(
    source: dict,
    root: Path = ROOT,
    *,
    national_by_id: dict[str, dict] | None = None,
    allow_manifest_autodiscover: bool = True,
) -> list[Article]:
    """Read independently pinned full-text articles fail-closed via SHA-256 & completeness checks."""
    corpus_root = (root / "corpus").resolve()
    national_map = _load_national_catalog(root) if national_by_id is None else national_by_id
    meta = national_map.get(source["law"])
    text = source.get("complete_text")

    if text is None:
        if not allow_manifest_autodiscover or meta is None:
            return []
        shard_manifest = root / "corpus/national" / source["law"] / "source.json"
        if shard_manifest.is_file():
            return verified_complete_articles(
                {**source, "complete_text": {"manifest": f"corpus/national/{source['law']}/source.json"}},
                root=root,
                national_by_id=national_map,
                allow_manifest_autodiscover=False,
            )
        manifest_corpora = [
            e for e in _load_manifest_data(root).get("corpora", [])
            if e.get("norm_level") == "nationalLaw"
        ]
        links = _load_identity_links(root)
        link_by_law = {
            row["national_law_id"]: row["corpus_id"]
            for row in links
            if "national_law_id" in row and "corpus_id" in row
        }
        matched = _find_matching_manifest_entries(source["law"], meta, manifest_corpora, link_by_law)
        if not matched:
            return []
        spec = (
            {"manifest": "corpus/manifest.json", "corpus_id": matched[0]["id"]}
            if len(matched) == 1
            else {"manifest": "corpus/manifest.json", "corpus_ids": [e["id"] for e in matched]}
        )
        try:
            return verified_complete_articles(
                {**source, "complete_text": spec},
                root=root,
                national_by_id=national_map,
                allow_manifest_autodiscover=False,
            )
        except ValueError:
            return []

    if not isinstance(text, dict) or not isinstance(text.get("manifest"), str):
        raise ValueError(f"Invalid complete_text registration on {source.get('law')}")
    try:
        import norm_verify_registrations as nvr_mod  # type: ignore[import-not-found]
    except ImportError:
        nvr_mod = None
    if nvr_mod is not None and hasattr(nvr_mod, "complete_source_articles"):
        return nvr_mod.complete_source_articles(source, root=root)

    manifest_rel = text["manifest"]
    manifest_path = (root / manifest_rel).resolve()
    if not manifest_path.is_relative_to(corpus_root) or not manifest_path.is_file():
        raise ValueError(f"Complete source manifest must reside inside corpus/: {manifest_rel}")

    if "corpus_id" in text or "corpus_ids" in text:
        if "corpus_id" in text and "corpus_ids" in text:
            raise ValueError("Specify either corpus_id or corpus_ids in complete_text, not both")
        if meta is None:
            raise ValueError(f"Law {source['law']} not found in national skeleton index")
        corpus_ids = [text["corpus_id"]] if "corpus_id" in text else list(text["corpus_ids"])
        if not corpus_ids or not all(isinstance(cid, str) and cid.strip() for cid in corpus_ids):
            raise ValueError("complete_text corpus_ids must be non-empty strings")
        if len(set(corpus_ids)) != len(corpus_ids):
            raise ValueError(f"Duplicate corpus_ids in complete_text: {corpus_ids}")
        manifest_obj = json.loads(manifest_path.read_text(encoding="utf-8"))
        by_id = {row["id"]: row for row in manifest_obj.get("corpora", [])}
        linked_ids = {
            row["corpus_id"]
            for row in _load_identity_links(root)
            if row.get("national_law_id") == source["law"] and isinstance(row.get("corpus_id"), str)
        }
        all_articles: list[Article] = []
        for cid in corpus_ids:
            if cid not in by_id:
                raise ValueError(f"Unknown corpus_id in complete_text: {cid}")
            all_articles.extend(
                _parse_verified_manifest_entry(
                    by_id[cid],
                    source,
                    meta,
                    root,
                    allow_multi_book_prefix=len(corpus_ids) > 1,
                    linked_corpus_ids=linked_ids,
                )
            )
        _verify_live_completeness(all_articles, source, meta, root)
        return sorted(
            all_articles,
            key=lambda a: (0, 0, "") if a.article_no == 0 else (
                (a.article_no.base, a.article_no.suffix, a.article_no.dot)
                if isinstance(a.article_no, ArticleId)
                else (a.article_no, 0, "")
            ),
        )

    raw_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    rows_list: list[dict] | None = None
    if isinstance(raw_manifest, list):
        rows_list = [r for r in raw_manifest if isinstance(r, dict)]
    elif isinstance(raw_manifest, dict) and isinstance(raw_manifest.get("sources"), list):
        rows_list = [r for r in raw_manifest["sources"] if isinstance(r, dict)]

    if rows_list is not None:
        if "file" in text:
            matches = [r for r in rows_list if r.get("file") == text.get("file")]
        else:
            matches = [
                r for r in rows_list
                if r.get("law_id") == source["law"] and r.get("edition") == source["edition"]
            ]
        if len(matches) != 1:
            raise ValueError(f"Unique source entry {text.get('file')!r} not found in {manifest_rel}")
        row = matches[0]
    elif isinstance(raw_manifest, dict):
        row = raw_manifest
    else:
        raise ValueError(f"Unsupported complete_text manifest structure: {manifest_rel}")

    if (row.get("law_id"), row.get("edition"), row.get("kind")) != (
        source["law"],
        source["edition"],
        "consolidated_edition",
    ):
        raise ValueError(f"Complete source does not attest registered law edition: {manifest_rel}")

    if row.get("format") == "per_article_dir":
        if row.get("local_file"):
            rel_dir = row["local_file"]
        else:
            dir_sub = text.get("file") or row.get("file") or "."
            dir_target = (manifest_path.parent / dir_sub).resolve()
            if not dir_target.is_relative_to(corpus_root):
                raise ValueError("Complete per_article_dir source must reside inside corpus/")
            rel_dir = dir_target.relative_to(root.resolve()).as_posix()
        synth_entry = {
            "local_file": rel_dir,
            "format": "per_article_dir",
            "files_sha256": row.get("files_sha256"),
            "sha256": row.get("directory_sha256") or row.get("sha256", ""),
        }
        resolved_root = root.resolve()
        verified_bytes = corpus_checksums.read_verified_corpus(resolved_root, synth_entry)
        pins = row["files_sha256"]
        body_pairs = [
            (name, pins[name])
            for name in sorted(pins)
            if name not in ("README.md", "目录.md")
        ]
        actual_body_digest = statute_catalog.instrument_body_digest(body_pairs)
        if actual_body_digest != source["sha256"]:
            raise ValueError(
                f"per_article_dir mirror body digest {actual_body_digest} != {source['sha256']}"
            )
        if row.get("body_sha256") and actual_body_digest != row["body_sha256"]:
            raise ValueError(
                f"per_article_dir body_sha256 {actual_body_digest} != {row['body_sha256']}"
            )
        parsed = parse_china_law_dir(
            source["law"],
            resolved_root / rel_dir,
            rel_root=resolved_root,
            verified_bytes=verified_bytes,
        )
        if meta is not None:
            _verify_live_completeness(parsed, source, meta, root)
        return parsed

    target_rel_name = text.get("file") or row.get("file")
    if not isinstance(target_rel_name, str) or not target_rel_name:
        raise ValueError(f"Missing 'file' in dedicated complete_text manifest: {manifest_rel}")
    file_path = (manifest_path.parent / target_rel_name).resolve()
    if not file_path.is_relative_to(corpus_root):
        raise ValueError("Complete source file must reside inside corpus/")
    rel_file = file_path.relative_to(root.resolve()).as_posix()
    expected_sha = row.get("body_sha256") or row.get("sha256", "")
    verified_bytes = corpus_checksums.read_verified_corpus(
        root,
        {"local_file": rel_file, "sha256": expected_sha},
    )
    raw = verified_bytes[rel_file]
    if meta is not None and meta.get("is_unnumbered_body"):
        from parsers import parse_unnumbered_decision
        return parse_unnumbered_decision(source["law"], file_path, rel_file)
    parsed = parse_single_markdown(source["law"], file_path, rel_file, source_bytes=raw)
    return parsed


def complete_source_rows_for_articles(
    source: dict,
    articles: list[Article],
    candidate_bases: set[int | str] | None = None,
) -> list[str]:
    """Render Lean `CompleteSourceEvidence` tuples, optionally scoped to candidate article numbers."""
    q = lambda x: json.dumps(x, ensure_ascii=False)
    result: list[str] = []
    for article in articles:
        if candidate_bases is not None and _article_base_tag(article.article_no) not in candidate_bases:
            continue
        article_id = "ArticleId.body" if article.article_no == 0 else lean_article_id(article.article_no)
        paragraphs = "[" + ", ".join(q(str(p.para_no)) for p in article.paragraphs) + "]"
        children = json.dumps(child_paths(article))

        def add(path: str, quote: str) -> None:
            if quote.strip():
                result.append(
                    f"⟨⟨⟨.registered {q(source['law'])}, {q(source['edition'])}, "
                    f"{article_id}, {q(path)}⟩, {q(quote)}⟩, {paragraphs}, {children}⟩"
                )

        add("0", article.full_text)
        for para in article.paragraphs:
            add(str(para.para_no), "\n".join([para.text, *para.items]))
            for item in para.items:
                label = ITEM_RE.match(item)
                if label:
                    n = parse_cn_numeral(label.group(1) or label.group(2))
                    add(f"{para.para_no}.{n}", item)
    return result


def _render_chunked_list(items: list[str], chunk_size: int = 64) -> str:
    if not items:
        return "[]"
    chunks = ["[" + ",\n".join(items[i:i + chunk_size]) + "]" for i in range(0, len(items), chunk_size)]
    return "(List.flatten [" + ",\n".join(chunks) + "])"


def _is_candidate_org_term(token: str) -> bool:
    s = token.strip()
    if len(s) < 2:
        return False
    if re.fullmatch(r"[0-9._-]+|cn_\d+_\d+|[0-9]{4}-[0-9]{2}-[0-9]{2}", s):
        return False
    return any(ch.isalpha() for ch in s)


def _extract_org_owner_terms(body: str) -> set[str]:
    """Extract plausible organization labels from a `@[legal_organization]` module."""
    terms: set[str] = set()
    for block in re.finditer(r"IdentityNames\b[^\n]*(?:\n[^\n]*){0,6}", body):
        for token in QUOTED_STR_RE.findall(block.group(0)):
            if _is_candidate_org_term(token):
                terms.add(token)
    return terms
def _scan_semantics_lean_files(semantics_dir: Path, root: Path) -> dict[str, tuple[Path, int, int]]:
    """Fast `os.scandir` traversal returning `{module_name: (path, mtime_ns, size)}` without opening files."""
    found: dict[str, tuple[Path, int, int]] = {}
    if not semantics_dir.is_dir():
        return found
    stack = [semantics_dir]
    while stack:
        current = stack.pop()
        with os.scandir(current) as it:
            for entry in it:
                if entry.is_dir(follow_symlinks=False):
                    stack.append(Path(entry.path))
                elif entry.is_file(follow_symlinks=False) and entry.name.endswith(".lean"):
                    p = Path(entry.path)
                    st = entry.stat(follow_symlinks=False)
                    mod = ".".join(p.relative_to(root).with_suffix("").parts)
                    found[mod] = (p, st.st_mtime_ns, st.st_size)
    return found


_FAST_REGISTERED_PROV_RE = re.compile(
    r'\.registered\s+"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>[^"]*)"\s*,\s*'
    r"(?:\.ordinary\s+(?P<ord>\d+)|\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)|"
    r"(?:ArticleId\.)?body\b|(?P<plain>\d+))"
)
_FAST_IN_EDITION_PROV_RE = re.compile(
    r'\binEdition\s*⟨\s*"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>[^"]*)"\s*⟩\s*'
    r"(?:\(\s*\.ordinary\s+(?P<ord>\d+)\s*\)|\.ordinary\s+(?P<ord2>\d+)|"
    r"\(\s*\.inserted\s+(?P<ins_b>\d+)\s+(?P<ins_s>\d+)\s*\)|\.inserted\s+(?P<ins_b2>\d+)\s+(?P<ins_s2>\d+)|"
    r"\(\s*(?:ArticleId\.)?body\s*\)|(?:ArticleId\.)?body\b|(?P<plain>\d+))"
)
_FAST_EDITION_PAIR_RE = re.compile(r'⟨\s*"(?P<law>cn_\d+_\d+)"\s*,\s*"(?P<ed>\d{4}-\d{2}-\d{2})"\s*⟩')
_FAST_LEGAL_MODEL_RE = re.compile(r"@\[[^\]]*\blegal_(?:versioned_)?model\b[^\]]*\]")
_FAST_NORM_PROJ_RE = re.compile(r"@\[[^\]]*\bnorm_projection\b[^\]]*\]")
_FAST_TEXT_MAPPING_PREFIX = "-- @norm-verify-text-mapping "


def _extract_module_law_bindings(body: str) -> tuple[dict[str, list[str]], list[list[str]], bool, bool, bool]:
    """Comment-safe extraction of `(editions_by_law, bound_articles, migrated, has_proj, has_enum_map)`."""
    from semantic_mutation_check import mask_lean_source
    from verification.verify import strip_lean_comments_and_strings

    clean = strip_lean_comments_and_strings(body)
    migrated = bool(_FAST_LEGAL_MODEL_RE.search(clean))
    has_proj = bool(_FAST_NORM_PROJ_RE.search(clean))
    has_enum_map = "EnumerationMapping" in clean

    editions_by_law: dict[str, set[str]] = {}
    bound_pairs: set[tuple[str, str]] = set()
    if ".registered" in clean or "inEdition" in clean or "cn_" in body:
        masked = mask_lean_source(body)
        for rm in _FAST_REGISTERED_PROV_RE.finditer(body):
            if masked[rm.start() : rm.start() + 11] != ".registered":
                continue
            lid = rm["law"]
            if rm["ed"]:
                editions_by_law.setdefault(lid, set()).add(rm["ed"])
            if rm["ord"]:
                akey = str(int(rm["ord"]))
            elif rm["ins_b"]:
                akey = f"{int(rm['ins_b'])}_{int(rm['ins_s'])}"
            elif rm["plain"]:
                akey = str(int(rm["plain"]))
            else:
                akey = "body"
            bound_pairs.add((lid, akey))
        for im in _FAST_IN_EDITION_PROV_RE.finditer(body):
            if masked[im.start() : im.start() + 9] != "inEdition":
                continue
            lid = im["law"]
            if im["ed"]:
                editions_by_law.setdefault(lid, set()).add(im["ed"])
            ord_v = im["ord"] or im["ord2"] or im["plain"]
            ins_b = im["ins_b"] or im["ins_b2"]
            ins_s = im["ins_s"] or im["ins_s2"]
            if ord_v:
                akey = str(int(ord_v))
            elif ins_b and ins_s:
                akey = f"{int(ins_b)}_{int(ins_s)}"
            else:
                akey = "body"
            bound_pairs.add((lid, akey))
        for pm in _FAST_EDITION_PAIR_RE.finditer(body):
            if masked[pm.start()] == "⟨":
                editions_by_law.setdefault(pm["law"], set()).add(pm["ed"])

    return (
        {k: sorted(v) for k, v in editions_by_law.items()},
        sorted([lid, ak] for lid, ak in bound_pairs),
        migrated,
        has_proj,
        has_enum_map,
    )


def _semantics_owner_index(root: Path) -> dict[str, dict[str, Any]]:
    """Return per-module `{is_ed, is_org, laws, org_terms, migrated, ...}` backed by an exact `(mtime_ns, size)` cache."""
    semantics_dir = root / "CnLaw/Semantics"
    files = _scan_semantics_lean_files(semantics_dir, root)
    if not files:
        return {}
    root_key = hashlib.sha256(str(root.resolve()).encode("utf-8")).hexdigest()[:16]
    cache_path = Path(tempfile.gettempdir()) / f"cnlaw_fast_owner_idx_v2_{root_key}.json"
    cached: dict[str, dict[str, Any]] = {}
    if cache_path.is_file():
        try:
            raw = json.loads(cache_path.read_text(encoding="utf-8"))
            if isinstance(raw, dict):
                cached = raw
        except (OSError, ValueError):
            cached = {}

    updated = False
    result: dict[str, dict[str, Any]] = {}
    for mod, (lean_path, mtime_ns, size) in files.items():
        prev = cached.get(mod)
        if (
            isinstance(prev, dict)
            and prev.get("mtime_ns") == mtime_ns
            and prev.get("size") == size
            and "editions_by_law" in prev
        ):
            result[mod] = prev
            continue
        body = lean_path.read_text(encoding="utf-8")
        is_ed = lean_path.name == "Editions.lean" or bool(LEGAL_EDITION_OWNER_RE.search(body))
        is_org = bool(LEGAL_ORG_OWNER_RE.search(body))
        editions_by_law, bound_articles, migrated, has_proj, has_enum_map = _extract_module_law_bindings(body)
        laws_found = sorted(set(LAW_ID_RE.findall(body)) | set(editions_by_law.keys()))
        entry = {
            "mtime_ns": mtime_ns,
            "size": size,
            "is_ed": is_ed,
            "is_org": is_org,
            "laws": laws_found,
            "org_terms": sorted(_extract_org_owner_terms(body)) if is_org else [],
            "migrated": migrated,
            "has_norm_projection": has_proj,
            "has_enumeration_mapping": has_enum_map,
            "editions_by_law": editions_by_law,
            "bound_articles": bound_articles,
        }
        result[mod] = entry
        updated = True

    if updated or len(result) != len(cached):
        try:
            tmp_cache = cache_path.with_suffix(f".{os.getpid()}.tmp")
            tmp_cache.write_text(json.dumps(result, ensure_ascii=False), encoding="utf-8")
            tmp_cache.replace(cache_path)
        except OSError:
            pass
    return result


_FAST_TYPED_PROJECTION_PREFIX = "-- @norm-verify-typed-projection "


def _validate_leaf_marker_record(
    line: str,
    rel: str,
    line_no: int,
) -> tuple[str | None, dict[str, Any] | None, dict[str, Any] | None]:
    """Validate a generated leaf `@norm-verify-text-mapping` or `@norm-verify-typed-projection` line.

    Returns `(marker_kind, parsed_obj, diagnostic)` where `marker_kind` is None for non-marker lines.
    Malformed or incomplete records return `(marker_kind, None, diagnostic)` instead of being silently skipped.
    """
    if line.startswith(_FAST_TEXT_MAPPING_PREFIX):
        marker_kind = "text_mapping"
        raw_payload = line[len(_FAST_TEXT_MAPPING_PREFIX) :]
    elif line.startswith(_FAST_TYPED_PROJECTION_PREFIX):
        marker_kind = "typed_projection"
        raw_payload = line[len(_FAST_TYPED_PROJECTION_PREFIX) :]
    else:
        return None, None, None

    def _diag(code: str, detail: str, lid: str | None = None) -> dict[str, Any]:
        return {
            "file": rel,
            "line": line_no,
            "marker": marker_kind,
            "law_id": lid,
            "code": code,
            "message": f"{rel}:{line_no}: malformed {marker_kind} record ({detail})",
        }

    try:
        obj = json.loads(raw_payload)
    except ValueError as exc:
        return marker_kind, None, _diag("malformed_json", f"invalid JSON: {exc}")
    if not isinstance(obj, dict):
        return marker_kind, None, _diag("malformed_record", "expected JSON object")

    key = obj.get("key")
    expected_len = 6 if marker_kind == "text_mapping" else 8
    lid_hint = key[0] if isinstance(key, list) and key and isinstance(key[0], str) and key[0].strip() else None
    if not isinstance(key, list) or len(key) != expected_len:
        return marker_kind, None, _diag("malformed_key", f"expected key list of length {expected_len}", lid_hint)
    if (
        not all(isinstance(key[i], str) for i in (0, 1, 4, 5))
        or not key[0].strip()
        or not key[1].strip()
        or type(key[3]) is not int
        or not (
            (type(key[2]) is int and key[2] >= 0)
            or (isinstance(key[2], str) and bool(key[2].strip()))
        )
    ):
        return marker_kind, None, _diag("malformed_key", "invalid key field types or empty law/edition", lid_hint)

    if marker_kind == "text_mapping":
        owners = obj.get("owners")
        if not isinstance(owners, list) or not owners or not all(isinstance(o, str) and o.strip() for o in owners):
            return marker_kind, None, _diag(
                "missing_or_invalid_owners",
                "text-mapping requires a non-empty `owners` list of module names",
                lid_hint,
            )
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
            return marker_kind, None, _diag(
                "missing_or_empty_spans",
                "text-mapping requires non-empty valid `[start, end]` spans",
                lid_hint,
            )
        return marker_kind, obj, None

    # typed_projection
    if not (isinstance(key[6], str) and key[6].strip() and isinstance(key[7], str) and key[7].strip()):
        return marker_kind, None, _diag(
            "malformed_projection_key",
            "typed-projection requires non-empty type and kind metadata in key[6..7]",
            lid_hint,
        )
    owner = obj.get("owner")
    if not isinstance(owner, str) or not owner.strip():
        return marker_kind, None, _diag(
            "missing_or_invalid_owner",
            "typed-projection requires a non-empty string `owner`",
            lid_hint,
        )
    return marker_kind, obj, None


def _scan_generated_leaf_diagnostics(root: Path, *, law_id: str | None = None) -> list[dict[str, Any]]:
    """Inspect `CnLaw/Generated/**/NormVerify.lean` markers and return explicit diagnostics for malformed records."""
    diags: list[dict[str, Any]] = []
    gen_dir = root / "CnLaw/Generated"
    if not gen_dir.is_dir():
        return diags
    for leaf in sorted(gen_dir.rglob("NormVerify.lean")):
        if leaf == gen_dir / "NormVerify.lean":
            continue
        rel = leaf.relative_to(root).as_posix()
        try:
            text = leaf.read_text(encoding="utf-8")
        except OSError as exc:
            diags.append(
                {
                    "file": rel,
                    "line": 0,
                    "marker": "generated_leaf",
                    "law_id": None,
                    "code": "unreadable_leaf",
                    "message": f"{rel}: failed to read generated leaf ({exc})",
                }
            )
            continue
        for line_no, line in enumerate(text.splitlines(), 1):
            _, _, diag = _validate_leaf_marker_record(line, rel, line_no)
            if diag is not None and (law_id is None or diag["law_id"] in (None, law_id)):
                diags.append(diag)
    return diags


def _load_coverage_article_index(
    root: Path,
    *,
    diagnostics: list[dict[str, Any]] | None = None,
) -> tuple[dict[str, set[tuple[str, str]]], dict[tuple[str, str], set[str]], dict[str, set[str]]]:
    """Scan `data/semantic_coverage/*.json` -> `(mod_to_pairs, pair_to_mods, law_to_mods)`."""
    mod_to_pairs: dict[str, set[tuple[str, str]]] = {}
    pair_to_mods: dict[tuple[str, str], set[str]] = {}
    law_to_mods: dict[str, set[str]] = {}
    cov_dir = root / "data/semantic_coverage"
    if not cov_dir.is_dir():
        return mod_to_pairs, pair_to_mods, law_to_mods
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
                pair = (lid, str(art))
                mod_to_pairs.setdefault(mod, set()).add(pair)
                pair_to_mods.setdefault(pair, set()).add(mod)
                law_to_mods.setdefault(lid, set()).add(mod)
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
    return mod_to_pairs, pair_to_mods, law_to_mods


def _co_owners_from_conclusions(
    target_mod: str,
    root: Path = ROOT,
    *,
    diagnostics: list[dict[str, Any]] | None = None,
) -> set[str]:
    """Discover article co-owners across conclusions.json, generated leaves, semantic_coverage, and Semantics bindings."""
    co_owners: set[str] = set()

    def _add_if_exists(other: str) -> None:
        if other and other != target_mod and root.joinpath(*other.split(".")).with_suffix(".lean").is_file():
            co_owners.add(other)

    # 1. conclusions.json (historical baseline)
    conclusions_path = root / "reports/norm_verify_article_conclusions.json"
    if conclusions_path.is_file():
        try:
            rows = json.loads(conclusions_path.read_text(encoding="utf-8")).get("articles", [])
        except (OSError, ValueError):
            rows = []
        for row in rows:
            owners = row.get("owners", [])
            if target_mod in owners:
                for other in owners:
                    _add_if_exists(other)

    # 2. Live generated leaves (`CnLaw/Generated/**/NormVerify.lean`)
    gen_dir = root / "CnLaw/Generated"
    if gen_dir.is_dir():
        for leaf in sorted(gen_dir.rglob("NormVerify.lean")):
            if leaf == gen_dir / "NormVerify.lean":
                continue
            rel = leaf.relative_to(root).as_posix()
            try:
                text = leaf.read_text(encoding="utf-8")
            except OSError as exc:
                if diagnostics is not None:
                    diagnostics.append(
                        {
                            "file": rel,
                            "line": 0,
                            "marker": "generated_leaf",
                            "law_id": None,
                            "code": "unreadable_leaf",
                            "message": f"{rel}: failed to read generated leaf ({exc})",
                        }
                    )
                continue
            for line_no, line in enumerate(text.splitlines(), 1):
                marker_kind, obj, diag = _validate_leaf_marker_record(line, rel, line_no)
                if marker_kind is None:
                    continue
                if diag is not None:
                    if diagnostics is not None:
                        diagnostics.append(diag)
                    continue
                if marker_kind == "text_mapping" and obj is not None:
                    owners = obj["owners"]
                    if target_mod in owners:
                        for other in owners:
                            _add_if_exists(other)

    # 3. `data/semantic_coverage/*.json` shared `(law_id, article)` pairs
    mod_to_pairs, pair_to_mods, _ = _load_coverage_article_index(root, diagnostics=diagnostics)
    for pair in mod_to_pairs.get(target_mod, set()):
        for other in pair_to_mods.get(pair, set()):
            _add_if_exists(other)

    # 4. `_semantics_owner_index` shared `(law_id, article)` bindings across migrated modules
    owner_idx = _semantics_owner_index(root)
    target_info = owner_idx.get(target_mod)
    if target_info and target_info.get("bound_articles"):
        target_pairs = {(row[0], row[1]) for row in target_info["bound_articles"]}
        for mod, info in owner_idx.items():
            if mod == target_mod or not info.get("migrated") or not info.get("bound_articles"):
                continue
            mod_pairs = {(row[0], row[1]) for row in info["bound_articles"]}
            if target_pairs & mod_pairs:
                _add_if_exists(mod)

    return co_owners


def _candidate_article_bases(
    text: str, filters: set[tuple[int | str, int]] | None,
) -> set[int | str] | None:
    """Only prune literal article IDs. Missing evidence weakens conformance checks."""
    if re.search(r"\bArticleId\.mk\b|\bbase\s*:=|,\s*\.(?:plain|inserted|dotted)\b", text):
        return None
    for match in re.finditer(r"\b(ordinary|inserted|dotted)\b", text):
        args = text[match.end():]
        # A dotted ID has a separate digit string. Never treat its base
        # alone (or the operands of a computed ID) as the complete ID.
        if match[1] == "dotted" or not re.match(r"\s+[1-9][0-9]*\b", args):
            return None
    bases: set[int | str] = {int(n) for n in INT_LITERAL_RE.findall(text)}
    bases.update(DOTTED_LITERAL_RE.findall(text))
    if ".body" in text or '"0"' in text:
        bases.add(0)
    bases.update(base for base, _ in filters or ())
    return bases


def discover_module_scope(
    target_mod: str,
    sources: dict[str, dict],
    root: Path = ROOT,
    *,
    include_co_owners: bool = True,
    article_filters: set[tuple[int | str, int]] | None = None,
) -> dict[str, Any]:
    """Compute minimal transitive closure, relevant laws, direct edition/org owners, and article candidates."""
    evidence_diagnostics: list[dict[str, Any]] = []
    if include_co_owners:
        co_owners = _co_owners_from_conclusions(target_mod, root, diagnostics=evidence_diagnostics)
    else:
        co_owners = set()
        evidence_diagnostics.extend(_scan_generated_leaf_diagnostics(root))
    seeds = [target_mod, *sorted(co_owners)]

    closure: set[str] = set()
    queue = list(seeds)
    generated_symbols: set[str] = set()
    closure_texts: dict[str, str] = {}

    while queue:
        mod = queue.pop()
        if mod in closure or PART_MOD_RE.match(mod):
            continue
        if mod in {"CnLaw.Generated.ValidityEvents", "CnLaw.Generated.EditionHistory"}:
            closure.add(mod)
            continue
        path = root.joinpath(*mod.split(".")).with_suffix(".lean")
        if not path.is_file():
            continue
        closure.add(mod)
        text = path.read_text(encoding="utf-8")
        closure_texts[mod] = text
        for sym in VALIDITY_SYMBOL_RE.findall(text):
            generated_symbols.add(sym)
        for imp in IMPORT_RE.findall(text):
            if imp.startswith("CnLaw.") and imp not in closure:
                queue.append(imp)

    alias_to_laws: dict[str, set[str]] = {}
    for src in sources.values():
        law = src["law"]
        alias_to_laws.setdefault(law, set()).add(law)
        for alias in src.get("law_aliases", []):
            alias_to_laws.setdefault(alias, set()).add(law)
    for link in _load_identity_links(root):
        cid, lid = link.get("corpus_id"), link.get("national_law_id")
        if isinstance(cid, str) and isinstance(lid, str):
            alias_to_laws.setdefault(cid, set()).add(lid)
    manifest_corpora = _load_manifest_data(root).get("corpora", [])
    national_map = _load_national_catalog(root)
    title_to_law = {meta["title_zh"]: lid for lid, meta in national_map.items()}
    for entry in manifest_corpora:
        if entry.get("norm_level") == "nationalLaw":
            lid = title_to_law.get(entry.get("title_zh", ""))
            if lid:
                alias_to_laws.setdefault(entry["id"], set()).add(lid)

    relevant_laws: set[str] = set()
    for text in closure_texts.values():
        for lid in LAW_ID_RE.findall(text):
            if lid in alias_to_laws:
                relevant_laws.update(alias_to_laws[lid])
        for token in QUOTED_STR_RE.findall(text):
            if token in alias_to_laws:
                relevant_laws.update(alias_to_laws[token])
    for sym in generated_symbols:
        for lid in LAW_ID_RE.findall(sym):
            if lid in alias_to_laws:
                relevant_laws.update(alias_to_laws[lid])
        for alias, lids in alias_to_laws.items():
            if alias in sym:
                relevant_laws.update(lids)

    target_text = closure_texts.get(target_mod, "")
    from verification.verify import strip_lean_comments_and_strings
    stripped_target = strip_lean_comments_and_strings(target_text)
    # Fail-closed fallback (#23, #26, #41): if target_mod applies `LawIdentity.registered` dynamically
    # to a non-string expression (ignoring nested block comments & domain constructors like `.registered time`)
    # and we found no static law literal, include all registered sources.
    if (
        re.search(
            r"(?:LawIdentity\.registered|Provision\.mk\s*\(\s*\.registered|⟨\s*\.registered)\s+(?!\")",
            stripped_target,
        )
        and not relevant_laws
    ):
        relevant_laws = {s["law"] for s in sources.values()}

    target_defines_edition = target_mod.endswith(".Editions") or bool(LEGAL_EDITION_OWNER_RE.search(target_text))
    target_defines_org = bool(LEGAL_ORG_OWNER_RE.search(target_text)) or (
        "OrgId.mk" in target_text or "OrgType.mk" in target_text
    )
    target_strings = {s for s in QUOTED_STR_RE.findall(target_text) if _is_candidate_org_term(s)}

    direct_edition_owners: set[str] = set()
    direct_org_owners: set[str] = set()
    law_sibling_modules: set[str] = set()
    owner_idx = _semantics_owner_index(root)
    _, _, cov_law_to_mods = _load_coverage_article_index(
        root, diagnostics=None if include_co_owners else evidence_diagnostics
    )
    for lid in relevant_laws:
        for other in cov_law_to_mods.get(lid, set()):
            if other != target_mod and root.joinpath(*other.split(".")).with_suffix(".lean").is_file():
                law_sibling_modules.add(other)
    for mod, info in owner_idx.items():
        if mod == target_mod:
            continue
        mod_laws = set(info["laws"])
        if relevant_laws & mod_laws:
            law_sibling_modules.add(mod)
        if info["is_ed"]:
            if target_defines_edition or mod in closure or bool(relevant_laws & mod_laws):
                direct_edition_owners.add(mod)
        if info["is_org"]:
            if (
                target_defines_org
                or mod in closure
                or bool(target_strings & set(info["org_terms"]))
            ):
                direct_org_owners.add(mod)

    if target_defines_edition:
        direct_edition_owners |= check_semantics_conformance.edition_reverse_dependents({target_mod}, root=root)

    candidate_bases = _candidate_article_bases(target_text, article_filters)

    return {
        "closure_modules": sorted(closure),
        "relevant_laws": sorted(relevant_laws),
        "direct_edition_owners": sorted(direct_edition_owners),
        "direct_org_owners": sorted(direct_org_owners),
        "co_owners": sorted(co_owners),
        "law_sibling_modules": sorted(law_sibling_modules),
        "candidate_article_bases": candidate_bases,
        "evidenceDiagnostics": evidence_diagnostics,
    }


def resolve_lake_env(
    root: Path = ROOT,
    worker_overlay: Path | None = None,
    base_env: dict[str, str] | None = None,
) -> tuple[str, dict[str, str]]:
    """Query `lake env` once and prepend `worker_overlay` ahead of `.lake/build/lib/lean` on `LEAN_PATH`."""
    run_env = dict(os.environ if base_env is None else base_env)
    proc = subprocess.run(
        ["lake", "env", sys.executable, "-c", "import json, os; print(json.dumps(dict(os.environ)))"],
        cwd=root,
        env=run_env,
        check=True,
        text=True,
        capture_output=True,
        encoding="utf-8",
    )
    lake_env: dict[str, str] = json.loads(proc.stdout)
    lean_bin = lake_env.get("LEAN") or "lean"
    if worker_overlay is not None:
        overlay_abs = str(Path(worker_overlay).resolve())
        existing_lean_path = lake_env.get("LEAN_PATH", "")
        overlay = Path(overlay_abs)
        roots = [root.resolve() / ".lake/build/lib/lean"]
        roots.extend((root / p).resolve() for p in existing_lean_path.split(os.pathsep) if p)
        if any(overlay == lib or overlay in lib.parents or lib in overlay.parents for lib in roots):
            raise ValueError("worker overlay must be separate from the original Lean search paths")
        parts = [overlay_abs]
        if existing_lean_path:
            parts.extend(p for p in existing_lean_path.split(os.pathsep) if p and p != overlay_abs)
        lake_env["LEAN_PATH"] = os.pathsep.join(parts)
    return lean_bin, lake_env


def _overlay_dependencies(target: str, dependencies: list[str], root: Path) -> list[str]:
    """Refresh dependencies through Lake without building the target into the shared tree."""
    from semantic_mutation_check import direct_imports

    def imports(module: str) -> set[str]:
        path = root.joinpath(*module.split(".")).with_suffix(".lean")
        if not path.is_file():
            return set()
        source = path.read_text(encoding="utf-8")
        if "import" not in source:
            return set()
        return {name for name in direct_imports(source)
                if name.startswith(("CnLaw.", "CnLawNational.", "CnLawNormVerify."))
                and all(part.isidentifier() for part in name.split("."))}

    targets = (set(dependencies) | imports(target)) - {target}
    # An Editions owner can pull in its own reverse dependents. Building a
    # consumer would silently rebuild the target in .lake before the overlay.
    pending = list(targets)
    seen: set[str] = set()
    while pending:
        module = pending.pop()
        if module == target:
            raise ValueError(f"Overlay dependency imports {target}. Use a regular build for this target.")
        # The verifier itself can also import a Semantics module.
        if module in seen:
            continue
        seen.add(module)
        pending.extend(imports(module))
    return sorted(targets)


def _link_overlay_entry(src: Path, dst: Path) -> None:
    """Create a read-only symlink (or hardlink/copy fallback on unprivileged Windows) in overlay."""
    if dst.exists() or dst.is_symlink():
        return
    try:
        os.symlink(src, dst, target_is_directory=src.is_dir())
        return
    except OSError:
        pass
    if src.is_file():
        try:
            os.link(src, dst)
            return
        except OSError:
            import shutil
            shutil.copy2(src, dst)
    elif src.is_dir():
        dst.mkdir(parents=True, exist_ok=True)
        for child in src.iterdir():
            _link_overlay_entry(child, dst / child.name)


def prepare_worker_overlay_spine(
    target_mod: str,
    overlay_dir: Path,
    base_lean_path: str,
) -> Path:
    """Populate a CoW symlink spine in `overlay_dir` for `target_mod`'s root package.

    Lean 4's `SearchPath.findWithExt` resolves all modules of root package `CnLaw` inside
    the first `LEAN_PATH` entry where `<entry>/CnLaw` exists as a directory. Materializing
    only the ancestor directories along `target_mod`'s spine and linking untouched sibling
    subtrees to `.lake/build/lib/lean` takes ~2ms, writes zero bytes to `.lake`, supports
    multiple overlaid modules in one `overlay_dir`, and guarantees `target_mod.olean` is a
    standalone file inside `overlay_dir` (never mutating `.lake` through a link).
    """
    overlay_abs = Path(overlay_dir).resolve()
    parts = target_mod.split(".")
    pkg_root = parts[0]
    base_roots = [
        Path(entry).resolve()
        for entry in base_lean_path.split(os.pathsep)
        if entry and Path(entry).resolve() != overlay_abs and (Path(entry) / pkg_root).is_dir()
    ]

    cur_rel = Path()
    for seg in parts[:-1]:
        cur_rel = cur_rel / seg
        dst_dir = overlay_abs / cur_rel
        if dst_dir.is_symlink():
            dst_dir.unlink()
        was_existing_dir = dst_dir.is_dir()
        dst_dir.mkdir(parents=True, exist_ok=True)
        if not was_existing_dir:
            for base_root in base_roots:
                src_dir = base_root / cur_rel
                if src_dir.is_dir():
                    for child in src_dir.iterdir():
                        _link_overlay_entry(child, dst_dir / child.name)

    olean_out = overlay_abs.joinpath(*parts).with_suffix(".olean")
    for ext in (".olean", ".olean.server", ".olean.private", ".ilean", ".ir"):
        candidate = olean_out.with_name(parts[-1] + ext)
        if candidate.is_symlink() or candidate.is_file():
            candidate.unlink()
    return olean_out


def compile_worker_overlay_module(
    target_mod: str,
    overlay_dir: Path,
    root: Path = ROOT,
    *,
    lean_bin: str,
    env: dict[str, str],
) -> subprocess.CompletedProcess[str]:
    """Compile `target_mod` directly into `<overlay_dir>/<ModPath>.olean` without touching `.lake`."""
    olean_out = prepare_worker_overlay_spine(target_mod, overlay_dir, env.get("LEAN_PATH", ""))
    rel_src = Path(*target_mod.split(".")).with_suffix(".lean").as_posix()
    return subprocess.run(
        [lean_bin, "--root=.", "-o", str(olean_out), rel_src],
        cwd=root,
        env=env,
        check=False,
        text=True,
        capture_output=True,
        encoding="utf-8",
    )


def render_combined_fast_driver(
    *,
    target_mod: str,
    eval_modules: list[str],
    driver_imports: list[str],
    selected_sources: list[dict],
    structures_lean: str,
    complete_sources_lean: str,
    registered_catalog_lean: str,
    article_filters: set[tuple[int | str, int]] | None = None,
    source_root: str = ".",
) -> str:
    """Render ONE combined Lean driver executing Conformance + Scoped Discovery + Projections/Coverage."""
    q = lambda s: json.dumps(s, ensure_ascii=False)
    unique_imports = list(dict.fromkeys([
        *driver_imports,
        "CnLawNormVerify.Conformance",
        "CnLawNormVerify.Discovery",
        "CnLawNormVerify.Adapter",
    ]))
    lines = [f"import {build_norm_verify.lean_name(m)}" for m in unique_imports]
    lines.extend(["", "open Lean CnLaw CnLaw.LawSource CnLaw.LegalModel", ""])

    snap_entries: list[str] = []
    for idx, src in enumerate(selected_sources):
        aliases = src.get("law_aliases", [])
        alias_field = f", lawAliases := {q(aliases)}" if aliases else ""
        lines.extend([
            f"private def fastSnap_{idx} : CnLawNormVerify.Snapshot :=",
            f"  {{ law := {q(src['law'])}, edition := {q(src['edition'])}, items := {src['items']}{alias_field} }}",
            f"private def fastSnapOk_{idx} : Bool × Bool :=",
            f"  (CnLawNormVerify.snapshotMatchesSource fastSnap_{idx} {src['statute']} {q(src['effective'])},",
            f"   {src['fingerprint']} == {q(src['sha256'])})",
        ])
        snap_entries.append(
            f"  ⟨{q(src['declaration'])}, ``fastSnap_{idx}, fastSnap_{idx}, fastSnapOk_{idx}.1, fastSnapOk_{idx}.2⟩"
        )

    lines.extend([
        "",
        "private structure FastSnapMeta where",
        "  declName : String",
        "  constName : Lean.Name",
        "  snapshot : CnLawNormVerify.Snapshot",
        "  matchesSource : Bool",
        "  matchesDigest : Bool",
        "",
        "private def fastSnapList : List FastSnapMeta := [" + (
            "\n" + ",\n".join(snap_entries) + "\n]" if snap_entries else "]"
        ),
    ])

    if article_filters is None:
        filter_lean = "(none : Option (List (Lean.Json × Lean.Json)))"
    else:
        pairs = []
        for base, suffix in sorted(article_filters, key=lambda x: (str(x[0]), x[1])):
            base_json = f"Lean.toJson {base}" if isinstance(base, int) else f"Lean.toJson {q(base)}"
            pairs.append(f"({base_json}, Lean.toJson {suffix})")
        filter_lean = f"(some [{', '.join(pairs)}] : Option (List (Lean.Json × Lean.Json)))"

    eval_mods_lean = "[" + ", ".join(q(m) for m in eval_modules) + "]"

    lines.extend([
        "",
        "#eval show Lean.MetaM Unit from do",
        '  IO.println "=== FAST_STAGE:CONFORMANCE ==="',
        "  try",
        f"    auditSemantics [{q(target_mod)}] {q(source_root)} (advisory := false) (strictValidity := false)",
        f"      (structures := {structures_lean})",
        f"      (completeSources := {complete_sources_lean})",
        "      (newGateAdvisory := false)",
        f"      (registeredCatalog := {registered_catalog_lean})",
        "      (antiBypassAdvisory := false)",
        "  catch e =>",
        '    IO.println ("CONFORMANCE_THROW " ++ (← e.toMessageData.toString))',
        "",
        '  IO.println "=== FAST_STAGE:DISCOVERY ==="',
        f"  let evalModules : List String := {eval_mods_lean}",
        "  discoverNormVerifyFor evalModules",
        "",
        '  IO.println "=== FAST_STAGE:COVERAGE ==="',
        "  for entry in fastSnapList do",
        "    if !entry.matchesSource || !entry.matchesDigest then",
        '      IO.println ("SNAPSHOT_ERROR " ++ (Lean.Json.mkObj [',
        '        ("declaration", Lean.toJson entry.declName),',
        '        ("law", Lean.toJson entry.snapshot.law),',
        '        ("edition", Lean.toJson entry.snapshot.edition),',
        '        ("matchesSource", Lean.toJson entry.matchesSource),',
        '        ("matchesDigest", Lean.toJson entry.matchesDigest)',
        "      ]).compress)",
        "",
        "  let env ← Lean.getEnv",
        f"  let targetModule : String := {q(target_mod)}",
        f"  let allowedArticles := {filter_lean}",
        "  let matchesFilter (art : ArticleId) : Bool :=",
        "    match allowedArticles with",
        "    | none => true",
        "    | some pairs => pairs.contains (articleJson art, articleSuffixJson art)",
        "",
        "  let mut directModels : Array (String × Lean.Name × Provision) := #[]",
        "  let mut projections : Array (String × Lean.Name × Lean.Name) := #[]",
        "  let mut orgActors : Array (String × Lean.Name × Lean.Name) := #[]",
        "  for i in [:env.header.moduleNames.size] do",
        "    let modName := env.header.moduleNames[i]!.toString",
        "    unless evalModules.contains modName do continue",
        "    for decl in modelTag.ext.getModuleEntries env i do",
        "      let info ← Lean.getConstInfo decl",
        "      let ty ← Lean.Meta.whnf info.type",
        "      if ty.isAppOf ``CnLaw.LegalModel then",
        "        let p ← Lean.Meta.evalExpr Provision",
        "          (Lean.mkConst ``Provision)",
        "          (← Lean.Meta.mkAppM ``CnLaw.LegalModel.provision #[Lean.mkConst decl])",
        "        directModels := directModels.push (modName, decl, p)",
        "    for decl in projectionTag.ext.getModuleEntries env i do",
        "      let ty ← Lean.Meta.whnf (← Lean.getConstInfo decl).type",
        "      if ty.isAppOf ``CnLaw.LegalModel.EnumerationProjection then",
        "        if let some target := ty.getAppArgs.back?.bind Lean.Expr.constName? then",
        "          projections := projections.push (modName, target, decl)",
        "    for decl in organizationTag.ext.getModuleEntries env i do",
        "      let ty ← Lean.Meta.whnf (← Lean.getConstInfo decl).type",
        "      if ty.isAppOf ``CnLaw.Organization.IdentityNames then",
        "        if let some target := ty.getAppArgs.back?.bind Lean.Expr.constName? then",
        "          let actor ← Lean.Meta.evalExpr Bool (Lean.mkConst ``Bool)",
        "            (← Lean.Meta.mkAppM ``CnLaw.Organization.IdentityNames.sourceSubject #[Lean.mkConst decl])",
        "          if actor then",
        "            orgActors := orgActors.push (modName, target, decl)",
        "",
        "  let mut touchedKeys : List (String × String × ArticleId) := []",
        "  for (modName, decl, p) in directModels do",
        "    if modName == targetModule && matchesFilter p.article then",
        "      match p.law with",
        "      | .pending key _ =>",
        '        IO.println ("PENDING_SNAPSHOT " ++ (Lean.Json.mkObj [',
        '          ("declaration", Lean.toJson decl.toString),',
        '          ("law", Lean.toJson key),',
        '          ("edition", Lean.toJson p.edition),',
        '          ("article", articleJson p.article),',
        '          ("suffix", articleSuffixJson p.article)',
        "        ]).compress)",
        "      | .registered lawId =>",
        "        let candidates := fastSnapList.filter (fun s =>",
        "          s.snapshot.edition == p.edition && s.snapshot.acceptsLaw lawId)",
        "        match candidates with",
        "        | [snapMeta] =>",
        "          let k := (snapMeta.snapshot.law, snapMeta.snapshot.edition, p.article)",
        "          unless touchedKeys.contains k do",
        "            touchedKeys := touchedKeys ++ [k]",
        "        | _ =>",
        '          IO.println ("PENDING_SNAPSHOT " ++ (Lean.Json.mkObj [',
        '            ("declaration", Lean.toJson decl.toString),',
        '            ("law", Lean.toJson lawId),',
        '            ("edition", Lean.toJson p.edition),',
        '            ("article", articleJson p.article),',
        '            ("suffix", articleSuffixJson p.article)',
        "          ]).compress)",
        "",
        "  for (canonLaw, edition, article) in touchedKeys do",
        "    let some snapMeta := fastSnapList.find? (fun s =>",
        "      s.snapshot.law == canonLaw && s.snapshot.edition == edition) | continue",
        "    let snapExpr := Lean.mkConst snapMeta.constName",
        "    let mut claims : List CnLawNormVerify.RecordEvidence := []",
        "    let mut verifiedModels : List (String × Bool) := []",
        "    let mut verifiedIntros : List (String × Bool) := []",
        "    for (modName, modelDecl, p) in directModels do",
        "      let matchesArticle : Bool := match p.law with",
        "        | .registered lid => snapMeta.snapshot.acceptsLaw lid && p.edition == edition && p.article == article",
        "        | .pending .. => false",
        "      unless matchesArticle do continue",
        "      let modelExpr := Lean.mkConst modelDecl",
        "      let readingExpr ← Lean.Meta.mkAppM ``CnLaw.LegalModel.reading #[modelExpr]",
        "      let srcExpr ← Lean.Meta.mkAppM ``CnLaw.Interpretation.Reading.source #[readingExpr]",
        "      let qEv ← Lean.Meta.evalExpr (List CnLawNormVerify.RecordEvidence)",
        "        (Lean.mkApp (Lean.mkConst ``List [0]) (Lean.mkConst ``CnLawNormVerify.RecordEvidence))",
        "        (← Lean.Meta.mkAppM ``CnLawNormVerify.quotationEvidence #[srcExpr, snapExpr])",
        "      claims := claims ++ qEv",
        "      for (projMod, target, projDecl) in projections do",
        "        if target == modelDecl then",
        "          let projExpr := Lean.mkConst projDecl",
        "          let regResults ← Lean.Meta.evalExpr (List Bool)",
        "            (Lean.mkApp (Lean.mkConst ``List [0]) (Lean.mkConst ``Bool))",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.enumerationProjectionRegressions #[modelExpr, projExpr, snapExpr])",
        "          let diag ← Lean.Meta.evalExpr CnLawNormVerify.ProjectionDiagnosis",
        "            (Lean.mkConst ``CnLawNormVerify.ProjectionDiagnosis)",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.enumerationDiagnosis #[modelExpr, projExpr, snapExpr])",
        "          let enumEv ← Lean.Meta.evalExpr (List CnLawNormVerify.RecordEvidence)",
        "            (Lean.mkApp (Lean.mkConst ``List [0]) (Lean.mkConst ``CnLawNormVerify.RecordEvidence))",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.enumerationEvidence #[modelExpr, projExpr, snapExpr])",
        "          let introOk ← Lean.Meta.evalExpr Bool (Lean.mkConst ``Bool)",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.introductionVerified #[modelExpr, projExpr, snapExpr])",
        "          claims := claims ++ enumEv",
        "          verifiedIntros := verifiedIntros ++ [(modelDecl.toString, introOk)]",
        "          verifiedModels := verifiedModels ++ [(modelDecl.toString, !enumEv.isEmpty || introOk)]",
        "          if projMod == targetModule || modName == targetModule then",
        "            let passed := !regResults.isEmpty && regResults.all id",
        '            IO.println ("PROJECTION_RESULT " ++ (Lean.Json.mkObj [',
        '              ("module", Lean.toJson projMod),',
        '              ("model", Lean.toJson modelDecl.toString),',
        '              ("projection", Lean.toJson projDecl.toString),',
        '              ("kind", Lean.toJson "enumeration"),',
        '              ("law", Lean.toJson canonLaw),',
        '              ("edition", Lean.toJson edition),',
        '              ("article", articleJson article),',
        '              ("suffix", articleSuffixJson article),',
        '              ("passed", Lean.toJson passed),',
        '              ("checksTotal", Lean.toJson regResults.length),',
        '              ("checksPassed", Lean.toJson (regResults.filter id).length),',
        '              ("diagnosis", Lean.toJson (reprStr diag))',
        "            ]).compress)",
        "      for (orgMod, target, orgDecl) in orgActors do",
        "        if target == modelDecl then",
        "          let orgExpr := Lean.mkConst orgDecl",
        "          let regResults ← Lean.Meta.evalExpr (List Bool)",
        "            (Lean.mkApp (Lean.mkConst ``List [0]) (Lean.mkConst ``Bool))",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.organizationActorRegressions #[modelExpr, orgExpr, snapExpr])",
        "          let diag ← Lean.Meta.evalExpr CnLawNormVerify.ProjectionDiagnosis",
        "            (Lean.mkConst ``CnLawNormVerify.ProjectionDiagnosis)",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.subjectDiagnosis #[modelExpr, orgExpr, snapExpr])",
        "          let subjEv ← Lean.Meta.evalExpr (List CnLawNormVerify.RecordEvidence)",
        "            (Lean.mkApp (Lean.mkConst ``List [0]) (Lean.mkConst ``CnLawNormVerify.RecordEvidence))",
        "            (← Lean.Meta.mkAppM ``CnLawNormVerify.subjectEvidence #[modelExpr, orgExpr, snapExpr])",
        "          claims := claims ++ subjEv",
        "          verifiedModels := verifiedModels ++ [(modelDecl.toString, !subjEv.isEmpty)]",
        "          if orgMod == targetModule || modName == targetModule then",
        "            let passed := !regResults.isEmpty && regResults.all id",
        '            IO.println ("PROJECTION_RESULT " ++ (Lean.Json.mkObj [',
        '              ("module", Lean.toJson orgMod),',
        '              ("model", Lean.toJson modelDecl.toString),',
        '              ("projection", Lean.toJson orgDecl.toString),',
        '              ("kind", Lean.toJson "organization_actor"),',
        '              ("law", Lean.toJson canonLaw),',
        '              ("edition", Lean.toJson edition),',
        '              ("article", articleJson article),',
        '              ("suffix", articleSuffixJson article),',
        '              ("passed", Lean.toJson passed),',
        '              ("checksTotal", Lean.toJson regResults.length),',
        '              ("checksPassed", Lean.toJson (regResults.filter id).length),',
        '              ("diagnosis", Lean.toJson (reprStr diag))',
        "            ]).compress)",
        "    let rows := CnLawNormVerify.articleRecordCoverage snapMeta.snapshot article claims",
        "    let keyJson := Lean.Json.arr #[Lean.toJson canonLaw, Lean.toJson edition, articleJson article, articleSuffixJson article]",
        "    let records := rows.map fun (row : CnLawNormVerify.RecordCoverageRow) =>",
        "      let actual := row.structuredEvidence? snapMeta.snapshot article",
        "      let fields := match actual with",
        "        | none => Lean.Json.null",
        "        | some r => Lean.Json.mkObj [",
        '            ("kind", Lean.toJson (reprStr r.kind)),',
        '            ("who", Lean.toJson r.who),',
        '            ("what", Lean.toJson r.what),',
        '            ("cond", Lean.toJson r.cond),',
        '            ("exc", Lean.toJson r.exc),',
        '            ("when", Lean.toJson r.when),',
        '            ("amt", Lean.toJson r.amt),',
        '            ("scope", Lean.toJson r.scope),',
        '            ("refs", Lean.toJson (r.refs.map reprStr))',
        "          ]",
        "      Lean.Json.mkObj [",
        '        ("path", Lean.toJson row.path),',
        '        ("quote", Lean.toJson row.quote),',
        '        ("coverage", Lean.toJson (reprStr row.coverage)),',
        '        ("verified", Lean.toJson (row.coverage == CnLawNormVerify.RecordCoverage.enumerationProjection)),',
        '        ("structured", fields)',
        "      ]",
        '    IO.println ("ARTICLE RECORD RESULT " ++ (Lean.Json.mkObj [',
        '      ("key", keyJson),',
        '      ("summary", Lean.toJson (CnLawNormVerify.recordCoverageSummary rows)),',
        '      ("records", Lean.toJson records),',
        '      ("verifiedModels", Lean.toJson verifiedModels),',
        '      ("verifiedIntroductions", Lean.toJson verifiedIntros)',
        "    ]).compress)",
        "",
    ])
    return "\n".join(lines)


def _check_duplicate_discovered_bindings(bindings: list[dict]) -> list[str]:
    errors: list[str] = []
    seen: dict[tuple, list[set[str]]] = {}
    for b in bindings:
        key = tuple(
            b[k] for k in (
                "registration",
                "law",
                "title",
                "edition",
                "article",
                "suffix",
                "paragraph",
                "kind",
                "quotation",
            )
        ) + (b.get("meaningType"),)
        models = set(b.get("models", []))
        for prior in seen.get(key, []):
            if not models or not prior or (models & prior):
                errors.append(f"Duplicate or overlapping discovered binding: {b['declaration']}")
                break
        seen.setdefault(key, []).append(models)
    return errors


def _parse_combined_driver_output(
    stdout: str,
    *,
    target_mod: str,
    sources_by_identity: dict[tuple[str, str], dict],
    pinned_articles_by_identity: dict[tuple[str, str], list[Article]],
    national_by_id: dict[str, dict],
    article_filters: set[tuple[int | str, int]] | None = None,
) -> dict[str, Any]:
    stage = ""
    conformance_errors: list[str] = []
    conformance_reviews: list[str] = []
    discovery_records: list[dict] = []
    projections: list[dict] = []
    snapshot_errors: list[dict] = []
    pending_snapshots: list[dict] = []
    raw_article_rows: list[dict] = []

    for line in stdout.splitlines():
        if line.startswith("=== FAST_STAGE:") and line.endswith(" ==="):
            stage = line[len("=== FAST_STAGE:"):-len(" ===")]
            continue
        if stage == "CONFORMANCE":
            if line.startswith("ERROR "):
                conformance_errors.append(line.removeprefix("ERROR "))
            elif line.startswith("CONFORMANCE_THROW "):
                msg = line.removeprefix("CONFORMANCE_THROW ")
                if not conformance_errors or not msg.endswith("structural conformance errors"):
                    conformance_errors.append(msg)
            elif line.startswith("REVIEW "):
                conformance_reviews.append(line.removeprefix("REVIEW "))
        elif stage == "DISCOVERY":
            stripped = line.strip()
            if stripped.startswith("{"):
                discovery_records.append(json.loads(stripped))
        elif stage == "COVERAGE":
            if line.startswith("SNAPSHOT_ERROR "):
                snapshot_errors.append(json.loads(line.removeprefix("SNAPSHOT_ERROR ")))
            elif line.startswith("PENDING_SNAPSHOT "):
                pending_snapshots.append(json.loads(line.removeprefix("PENDING_SNAPSHOT ")))
            elif line.startswith("PROJECTION_RESULT "):
                projections.append(json.loads(line.removeprefix("PROJECTION_RESULT ")))
            elif line.startswith("ARTICLE RECORD RESULT "):
                raw_article_rows.append(json.loads(line.removeprefix("ARTICLE RECORD RESULT ")))

    bindings = [r for r in discovery_records if r.get("kind") in {"scope", "value"}]
    conformance_errors.extend(_check_duplicate_discovered_bindings(bindings))

    mappings = build_norm_verify.text_mapping_inventory(bindings, include_terms=True)
    articles_out: list[dict] = []
    for row in raw_article_rows:
        key = row["key"]  # [law, edition, article, suffix]
        identity = (key[0], key[1])
        source = sources_by_identity[identity]
        parsed_arts = pinned_articles_by_identity.get(identity, [])
        units = build_norm_verify.independently_pinned_units(source, key[2], key[3], parsed_arts)

        by_model: dict[str, list[bool]] = {}
        for model_name, passed in row.get("verifiedModels", []):
            by_model.setdefault(model_name, []).append(bool(passed))
        verified_set = {m for m, flags in by_model.items() if flags and all(flags)}
        verified_mappings = build_norm_verify.text_mapping_inventory(
            [b for b in bindings if b.get("declaration") in verified_set]
        )
        intro_set = {
            m for m, passed in row.get("verifiedIntroductions", [])
            if passed and m in verified_set
        }
        intro_mappings = build_norm_verify.text_mapping_inventory(
            [b for b in bindings if b.get("declaration") in intro_set]
        )
        verdict = build_norm_verify.full_article_conclusion(
            units,
            [r for r in mappings if r["key"][:4] == key],
            row["records"],
            [r for r in verified_mappings if r["key"][:4] == key],
            [r for r in intro_mappings if r["key"][:4] == key],
        )
        meta = national_by_id.get(key[0])
        current = bool(
            meta
            and source["sha256"] == meta["sha256"]
            and source["statute"] == meta["module"] + ".statute"
            and source["effective"] == meta["effective_date"]
        )
        owners = sorted({
            b["module"]
            for b in bindings
            if b.get("directModel") and [b["law"], b["edition"], b["article"], b["suffix"]] == key
        })
        articles_out.append({
            "law": key[0],
            "edition": key[1],
            "article": key[2],
            "suffix": key[3],
            "snapshotSha256": source["sha256"],
            "currentSnapshot": current,
            "owners": owners,
            "recordSummary": row.get("summary", ""),
            **verdict,
        })

    articles_out.sort(key=lambda a: (a["law"], a["edition"], str(a["article"]), a["suffix"]))
    complete_errors = build_norm_verify.complete_article_errors([], articles_out, {target_mod}, {target_mod})
    projection_failures = [p for p in projections if not p.get("passed")]
    for snap_err in snapshot_errors:
        conformance_errors.append(
            f"Snapshot integrity failure for {snap_err['declaration']} ({snap_err['law']} {snap_err['edition']}): "
            f"matchesSource={snap_err['matchesSource']}, matchesDigest={snap_err['matchesDigest']}"
        )

    unmapped_spans: list[dict] = []
    ambiguous_spans: list[dict] = []
    unverified_spans: list[dict] = []
    extraction_reviews: list[dict] = []
    unchecked_records: list[dict] = []
    for art in articles_out:
        art_tag = {"law": art["law"], "edition": art["edition"], "article": art["article"], "suffix": art["suffix"]}
        for span in art.get("unmappedSourceSpans", []):
            unmapped_spans.append({**art_tag, **span})
        for span in art.get("ambiguousSourceSpans", []):
            ambiguous_spans.append({**art_tag, **span})
        for span in art.get("unverifiedSourceSpans", []):
            unverified_spans.append({**art_tag, **span})
        for rev in art.get("normExtractionReview", []):
            extraction_reviews.append({**art_tag, **rev})
        for rec in art.get("uncheckedRecords", []):
            unchecked_records.append({**art_tag, **rec})

    examined = {(a["article"], a["suffix"]) for a in articles_out}
    missing = sorted((article_filters or set()) - examined, key=lambda pair: (str(pair[0]), pair[1]))
    if conformance_errors or projection_failures:
        top_status = "failed"
    elif pending_snapshots or missing:
        top_status = "partial"
    elif not articles_out:
        top_status = "pass"
    elif all(a["status"] == "complete" for a in articles_out):
        top_status = "complete"
    elif any(a["status"] == "sourceUnavailable" for a in articles_out) and not any(
        a["status"] == "partial" for a in articles_out
    ):
        top_status = "sourceUnavailable"
    else:
        top_status = "partial"

    return {
        "module": target_mod,
        "status": top_status,
        "conformanceErrors": conformance_errors,
        "conformanceReviews": conformance_reviews,
        "projections": projections,
        "projectionFailures": projection_failures,
        "pendingSnapshots": pending_snapshots,
        "missingArticles": [list(pair) for pair in missing],
        "unmappedSourceSpans": unmapped_spans,
        "ambiguousSourceSpans": ambiguous_spans,
        "unverifiedSourceSpans": unverified_spans,
        "normExtractionReview": extraction_reviews,
        "uncheckedRecords": unchecked_records,
        "completeArticleErrors": complete_errors,
        "articles": articles_out,
        "discoveredBindings": len(bindings),
    }


def run_fast_verification(
    target_mod: str,
    *,
    root: Path = ROOT,
    registrations_path: Path | None = None,
    articles: list[str] | None = None,
    no_build: bool = False,
    worker_overlay: Path | None = None,
    include_co_owners: bool = True,
) -> dict[str, Any]:
    """Execute single-shot targeted verification (with optional lock-free `--worker-overlay`)."""
    t0 = time.perf_counter()
    norm_mod = normalize_module_name(target_mod, root=root)
    article_filters = parse_article_filters(articles)
    national_by_id = _load_national_catalog(root)
    _, sources = load_fast_registrations(root=root, registrations_path=registrations_path)

    scope = discover_module_scope(
        norm_mod,
        sources,
        root=root,
        include_co_owners=include_co_owners,
        article_filters=article_filters,
    )
    relevant_laws = set(scope["relevant_laws"])
    selected_sources = [
        s for s in sources.values()
        if s["law"] in relevant_laws
    ]
    selected_sources.sort(key=lambda s: (s["law"], s["edition"], s["declaration"]))

    sources_by_identity: dict[tuple[str, str], dict] = {}
    pinned_articles_by_identity: dict[tuple[str, str], list[Article]] = {}
    structure_values: list[str] = []
    complete_rows: list[str] = []
    statute_s_n_mods: set[str] = set()

    verified_selected_sources: list[dict] = []
    for src in selected_sources:
        try:
            parsed_arts = verified_complete_articles(src, root=root, national_by_id=national_by_id)
        except ValueError:
            if src.get("_autodiscovered"):
                continue
            raise
        verified_selected_sources.append(src)
        identity = (src["law"], src["edition"])
        sources_by_identity[identity] = src
        for key in ("items", "statute", "fingerprint"):
            statute_s_n_mods.add(src[key].rsplit(".", 1)[0])
        q_key = lambda k, s=src: json.dumps(s[k], ensure_ascii=False)
        structure_values.append(
            f"⟨⟨{q_key('law')}, {q_key('edition')}⟩, {src['statute']}, "
            f"{q_key('effective')}, {src['fingerprint']}, {q_key('sha256')}⟩"
        )
        pinned_articles_by_identity[identity] = parsed_arts
        complete_rows.extend(
            complete_source_rows_for_articles(src, parsed_arts, scope["candidate_article_bases"])
        )
    selected_sources = verified_selected_sources

    structures_lean = "[" + ", ".join(structure_values) + "]"
    complete_sources_lean = _render_chunked_list(complete_rows)
    registered_catalog_lean = check_semantics_conformance.registered_law_catalog_inputs(root=root)

    eval_modules = [norm_mod, *scope["co_owners"]]
    dep_modules = sorted(
        set(scope["direct_edition_owners"])
        | set(scope["direct_org_owners"])
        | set(scope["co_owners"])
        | statute_s_n_mods
        | {
            "CnLawNormVerify.Conformance",
            "CnLawNormVerify.Discovery",
            "CnLawNormVerify.Adapter",
        }
    )

    lean_bin, lake_env = resolve_lake_env(root=root, worker_overlay=worker_overlay)

    if worker_overlay is not None:
        if not no_build:
            # Existence alone says nothing about the version of an .olean.
            # Only --no-build explicitly opts into pre-warmed dependencies.
            dependencies = _overlay_dependencies(norm_mod, dep_modules, root)
            for batch in check_semantics_conformance.module_build_batches(dependencies):
                subprocess.run(["lake", "build", *batch], cwd=root, check=True)
        compile_proc = compile_worker_overlay_module(
            norm_mod,
            Path(worker_overlay),
            root=root,
            lean_bin=lean_bin,
            env=lake_env,
        )
        if compile_proc.returncode != 0:
            err_text = (compile_proc.stdout + "\n" + compile_proc.stderr).strip()
            err_lines = [ln for ln in err_text.splitlines() if ln.strip()] or [
                f"Overlay compilation failed with exit code {compile_proc.returncode}"
            ]
            return {
                "module": norm_mod,
                "status": "failed",
                "conformanceErrors": err_lines,
                "conformanceReviews": [],
                "projections": [],
                "projectionFailures": [],
                "pendingSnapshots": [],
                "unmappedSourceSpans": [],
                "ambiguousSourceSpans": [],
                "unverifiedSourceSpans": [],
                "normExtractionReview": [],
                "uncheckedRecords": [],
                "completeArticleErrors": [],
                "articles": [],
                "discoveredBindings": 0,
                "evidenceDiagnostics": scope.get("evidenceDiagnostics", []),
                "workerOverlay": str(Path(worker_overlay).resolve()),
                "elapsedSeconds": round(time.perf_counter() - t0, 3),
            }
    elif not no_build:
        build_targets = sorted(set(dep_modules) | {norm_mod})
        for batch in check_semantics_conformance.module_build_batches(build_targets):
            subprocess.run(["lake", "build", *batch], cwd=root, check=True)

    driver_imports = [
        norm_mod,
        *scope["co_owners"],
        *scope["direct_edition_owners"],
        *scope["direct_org_owners"],
        *sorted(statute_s_n_mods),
    ]
    driver_src = render_combined_fast_driver(
        target_mod=norm_mod,
        eval_modules=eval_modules,
        driver_imports=driver_imports,
        selected_sources=selected_sources,
        structures_lean=structures_lean,
        complete_sources_lean=complete_sources_lean,
        registered_catalog_lean=registered_catalog_lean,
        article_filters=article_filters,
    )

    with tempfile.TemporaryDirectory() as tmp:
        driver_path = Path(tmp) / "FastVerifyDriver.lean"
        driver_path.write_text(driver_src, encoding="utf-8", newline="\n")
        driver_proc = subprocess.run(
            [lean_bin, "--root=.", str(driver_path)],
            cwd=root,
            env=lake_env,
            check=False,
            text=True,
            capture_output=True,
            encoding="utf-8",
        )

    if driver_proc.returncode != 0 and "=== FAST_STAGE:CONFORMANCE ===" not in driver_proc.stdout:
        err_text = (driver_proc.stdout + "\n" + driver_proc.stderr).strip()
        err_lines = [ln for ln in err_text.splitlines() if ln.strip()] or [
            f"Combined Lean driver failed with exit code {driver_proc.returncode}"
        ]
        return {
            "module": norm_mod,
            "status": "failed",
            "conformanceErrors": err_lines,
            "conformanceReviews": [],
            "projections": [],
            "projectionFailures": [],
            "pendingSnapshots": [],
            "unmappedSourceSpans": [],
            "ambiguousSourceSpans": [],
            "unverifiedSourceSpans": [],
            "normExtractionReview": [],
            "uncheckedRecords": [],
            "completeArticleErrors": [],
            "articles": [],
            "discoveredBindings": 0,
            "evidenceDiagnostics": scope.get("evidenceDiagnostics", []),
            "elapsedSeconds": round(time.perf_counter() - t0, 3),
        }

    report = _parse_combined_driver_output(
        driver_proc.stdout,
        target_mod=norm_mod,
        sources_by_identity=sources_by_identity,
        pinned_articles_by_identity=pinned_articles_by_identity,
        national_by_id=national_by_id,
        article_filters=article_filters,
    )
    if driver_proc.returncode != 0 and not report["conformanceErrors"] and not report["projectionFailures"]:
        err_text = (driver_proc.stderr or driver_proc.stdout).strip()
        report["conformanceErrors"].append(err_text or f"Lean exited with code {driver_proc.returncode}")
        report["status"] = "failed"
    scope_evid_diags = scope.get("evidenceDiagnostics", [])
    report["evidenceDiagnostics"] = scope_evid_diags
    if scope_evid_diags:
        for diag in scope_evid_diags:
            report["conformanceErrors"].append(f"Coverage/leaf evidence error: {diag['message']}")
        report["status"] = "failed"
    if worker_overlay is not None:
        report["workerOverlay"] = str(Path(worker_overlay).resolve())
    report["elapsedSeconds"] = round(time.perf_counter() - t0, 3)
    return report


def format_human_report(report: dict[str, Any]) -> str:
    """Format a concise, actionable human-readable report for edit-verify iteration."""
    lines = [
        f"Module:  {report['module']}",
        f"Status:  {report['status']} ({report.get('elapsedSeconds', 0.0):.2f}s)",
    ]
    if report.get("workerOverlay"):
        lines.append(f"Overlay: {report['workerOverlay']}")

    for pending in report.get("pendingSnapshots", []):
        lines.append(f"Pending snapshot: {pending['declaration']} ({pending['law']} {pending['edition']})")
    for article, suffix in report.get("missingArticles", []):
        label = f"{article}_{suffix}" if suffix else str(article)
        lines.append(f"Requested article not verified: {label}")

    if report.get("evidenceDiagnostics"):
        lines.append(f"\nCoverage/Leaf Evidence Diagnostics ({len(report['evidenceDiagnostics'])}):")
        for diag in report["evidenceDiagnostics"]:
            lines.append(f"  DIAG: {diag['message']}")

    if report["conformanceErrors"]:
        lines.append(f"\nConformance Errors ({len(report['conformanceErrors'])}):")
        for err in report["conformanceErrors"]:
            lines.append(f"  ERROR: {err}")

    if report["projectionFailures"]:
        lines.append(f"\nProjection Regression Failures ({len(report['projectionFailures'])}):")
        for pf in report["projectionFailures"]:
            art_str = f"{pf['article']}.{pf['suffix']}" if pf.get("suffix") else str(pf["article"])
            lines.append(
                f"  FAIL: {pf['projection']} -> {pf['model']} ({pf['law']} art {art_str}): "
                f"{pf['checksPassed']}/{pf['checksTotal']} checks passed, diagnosis={pf['diagnosis']}"
            )
    elif report["projections"]:
        lines.append(f"Projections: {len(report['projections'])}/{len(report['projections'])} passed")

    for art in report["articles"]:
        art_label = f"{art['article']}_{art['suffix']}" if art["suffix"] else str(art["article"])
        lines.append(
            f"\nArticle {art['law']} ({art['edition']}) #{art_label}: {art['status']} "
            f"[mapped={art['mapped']}/{art['material']}, extracted={art['extracted']}/{art['material']}]"
        )
        if art.get("recordSummary"):
            lines.append(f"  Records: {art['recordSummary']}")
        for span in art.get("unmappedSourceSpans", []):
            lines.append(f"  Unmapped [{span['start']}:{span['end']}]: {span['text']!r}")
        for span in art.get("unverifiedSourceSpans", []):
            lines.append(f"  Unverified [{span['start']}:{span['end']}]: {span['text']!r}")
        for rec in art.get("uncheckedRecords", []):
            lines.append(f"  Unchecked record ({rec['path']}): {rec['quote']!r}")
        for rev in art.get("normExtractionReview", []):
            lines.append(
                f"  Norm extraction review ({rev['path']}, term={rev['sourceTerm']!r}): {rev['category']}"
            )
    return "\n".join(lines)


def _verify_corpus_body_target(
    law_id: str,
    target: Path,
    rel_label: str,
    corpus_root: Path,
    *,
    fmt: str | None = None,
    pins: Any = None,
) -> None:
    """Verify a resolved corpus file or per-article directory stays inside `corpus/` and holds non-empty text."""
    if not target.is_relative_to(corpus_root):
        raise ValueError(f"corpus body path escapes corpus/ for {law_id}: {rel_label!r}")

    eff_fmt = fmt
    if eff_fmt is None:
        if isinstance(pins, dict):
            eff_fmt = "per_article_dir"
        elif target.is_dir():
            eff_fmt = "per_article_dir"
        else:
            eff_fmt = "single_md"

    if eff_fmt == "per_article_dir":
        if not target.is_dir():
            raise ValueError(f"missing corpus body directory for {law_id}: {rel_label!r}")
        if pins is not None:
            if not isinstance(pins, dict) or not pins:
                raise ValueError(f"empty or invalid files_sha256 map for {law_id}")
            pinned_body_files = [
                name for name in sorted(pins) if name not in ("README.md", "目录.md")
            ]
            if not pinned_body_files:
                raise ValueError(f"missing corpus body files in files_sha256 for {law_id}")
            for name in pinned_body_files:
                fp = (target / name).resolve()
                if not fp.is_relative_to(target) or not fp.is_file():
                    raise ValueError(f"missing pinned corpus body file for {law_id}: {rel_label}/{name}")
                if fp.stat().st_size == 0 or not fp.read_text(encoding="utf-8").strip():
                    raise ValueError(f"empty pinned corpus body file for {law_id}: {rel_label}/{name}")
        body_files = [
            p
            for p in sorted(target.iterdir())
            if p.is_file()
            and p.suffix in {".md", ".txt"}
            and p.name not in ("README.md", "目录.md")
            and p.stat().st_size > 0
            and p.read_text(encoding="utf-8").strip()
        ]
        if not body_files:
            raise ValueError(
                f"missing corpus body text for {law_id}: directory {rel_label!r} contains no non-empty article files"
            )
    else:
        if not target.is_file():
            raise ValueError(f"missing corpus body file for {law_id}: {rel_label!r}")
        if target.stat().st_size == 0 or not target.read_text(encoding="utf-8").strip():
            raise ValueError(f"empty corpus body file for {law_id}: {rel_label!r}")


def _verify_complete_text_spec(law_id: str, complete_text: Any, root: Path) -> None:
    """Verify a registration `complete_text` descriptor resolves to an existing manifest and non-empty corpus body."""
    if not isinstance(complete_text, dict) or not complete_text:
        raise ValueError(f"empty or invalid complete_text descriptor for {law_id}")
    manifest_rel = complete_text.get("manifest")
    if not isinstance(manifest_rel, str) or not manifest_rel.strip():
        raise ValueError(f"complete_text missing manifest path for {law_id}")

    corpus_root = (root / "corpus").resolve()
    manifest_path = (root / manifest_rel).resolve()
    if not manifest_path.is_relative_to(corpus_root):
        raise ValueError(f"complete_text manifest escapes corpus/ for {law_id}: {manifest_rel!r}")
    if not manifest_path.is_file():
        raise ValueError(f"complete_text manifest not found for {law_id}: {manifest_rel!r}")

    # Case 1: corpus/manifest.json with corpus_id / corpus_ids
    corpus_ids: list[str] = []
    if isinstance(complete_text.get("corpus_id"), str) and complete_text["corpus_id"].strip():
        corpus_ids.append(complete_text["corpus_id"].strip())
    if isinstance(complete_text.get("corpus_ids"), list):
        for cid in complete_text["corpus_ids"]:
            if not isinstance(cid, str) or not cid.strip():
                raise ValueError(f"invalid corpus_ids entry in complete_text for {law_id}")
            corpus_ids.append(cid.strip())

    if corpus_ids:
        corpora = _load_manifest_data(root).get("corpora", [])
        by_id = {str(row.get("id")): row for row in corpora if isinstance(row, dict) and row.get("id")}
        for cid in corpus_ids:
            entry = by_id.get(cid)
            if entry is None:
                raise ValueError(f"complete_text corpus_id {cid!r} not found in {manifest_rel!r} for {law_id}")
            rel_file = entry.get("local_file") or entry.get("file") or entry.get("path")
            if not isinstance(rel_file, str) or not rel_file.strip():
                raise ValueError(f"complete_text corpus_id {cid!r} missing file path for {law_id}")
            target = (root / rel_file).resolve()
            if not target.exists() and not rel_file.startswith("corpus/"):
                target = (manifest_path.parent / rel_file).resolve()
            _verify_corpus_body_target(
                law_id,
                target,
                rel_file,
                corpus_root,
                fmt=entry.get("format"),
                pins=entry.get("files_sha256"),
            )
        return

    # Case 2: source manifest (e.g. corpus/national/<id>/source.json or corpus/constitution-history/sources.json)
    raw = json.loads(manifest_path.read_text(encoding="utf-8"))
    rows = raw.get("sources", [raw]) if isinstance(raw, dict) else raw
    matched_row: dict[str, Any] | None = None
    if isinstance(rows, list):
        exact = [r for r in rows if isinstance(r, dict) and r.get("law_id") == law_id]
        if len(exact) == 1:
            matched_row = exact[0]
        elif len(rows) == 1 and isinstance(rows[0], dict):
            matched_row = rows[0]

    rel_file = complete_text.get("file")
    if rel_file is None and matched_row is not None:
        rel_file = matched_row.get("file")
    if not isinstance(rel_file, str) or not rel_file.strip():
        raise ValueError(f"complete_text missing corpus body path (`file`) for {law_id} in {manifest_rel!r}")

    target = (manifest_path.parent / rel_file).resolve()
    if not target.exists() and rel_file.startswith("corpus/"):
        target = (root / rel_file).resolve()
    fmt = matched_row.get("format") if matched_row is not None else None
    pins = matched_row.get("files_sha256") if matched_row is not None else None
    _verify_corpus_body_target(law_id, target, rel_file, corpus_root, fmt=fmt, pins=pins)


def _load_corpus_national_source_meta(law_id: str, root: Path) -> dict[str, Any] | None:
    """Read `corpus/national/<law_id>/source.json` and verify physical corpus body files exist and are non-empty."""
    sp = root / "corpus/national" / law_id / "source.json"
    if not sp.is_file():
        return None
    raw = json.loads(sp.read_text(encoding="utf-8"))
    rows = raw.get("sources", [raw]) if isinstance(raw, dict) else raw
    if not isinstance(rows, list) or not all(isinstance(row, dict) for row in rows):
        raise ValueError("expected a source record or a list of records")
    matches = [row for row in rows if row.get("law_id") == law_id]
    if len(matches) != 1 or matches[0].get("kind") != "consolidated_edition":
        raise ValueError(f"expected one consolidated edition for {law_id}")
    row = matches[0]
    effective = row.get("effective", row.get("effective_date"))
    if not isinstance(effective, str) or not effective.strip() or effective != row.get("effective_date", effective):
        raise ValueError(f"missing or conflicting effective dates for {law_id}")
    if not isinstance(row.get("edition"), str) or not row["edition"].strip():
        raise ValueError(f"missing edition for {law_id}")

    rel_file = row.get("file")
    if not isinstance(rel_file, str) or not rel_file.strip():
        raise ValueError(f"missing corpus body path (`file`) for {law_id}")
    corpus_root = (root / "corpus").resolve()
    target = (sp.parent / rel_file).resolve()
    fmt = row.get("format") or ("per_article_dir" if isinstance(row.get("files_sha256"), dict) else "single_md")
    _verify_corpus_body_target(law_id, target, rel_file, corpus_root, fmt=fmt, pins=row.get("files_sha256"))

    return {**row, "effective_date": effective}


def _collect_family_editions_for_law(law_id: str, owner_idx: dict[str, dict[str, Any]], root: Path) -> dict[str, dict[str, str]]:
    """Map `family_name -> {ctor: edition}` for `@[legal_edition_family]` declarations belonging to `law_id`."""
    families: dict[str, dict[str, str]] = {}
    fam_re = re.compile(
        r"@\[[^\]]*legal_edition_family[^\]]*\]\s*def\s+([A-Za-z_][A-Za-z0-9_']*)\b([\s\S]{0,1600}?)(?=\n(?:@\[|def |abbrev |inductive |structure |theorem |example |end )|\Z)"
    )
    pair_re = re.compile(
        r"\(\.([A-Za-z_][A-Za-z0-9_]*)\s*,\s*⟨\s*(?:⟨\s*(?:\"([^\"]+)\"|[A-Za-z_][A-Za-z0-9_]*)\s*,\s*\"(\d{4}-\d{2}-\d{2})\"\s*⟩|([A-Za-z_][A-Za-z0-9_]*))"
    )
    ref_re = re.compile(
        r"let\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::[^:=]+)?\s*:=\s*⟨\s*\"([^\"]+)\"\s*,\s*\"(\d{4}-\d{2}-\d{2})\"\s*⟩"
    )
    for mod, info in owner_idx.items():
        if not info.get("is_ed") or law_id not in info.get("laws", []):
            continue
        p = root.joinpath(*mod.split(".")).with_suffix(".lean")
        if not p.is_file():
            continue
        body = p.read_text(encoding="utf-8")
        for fm in fam_re.finditer(body):
            fname, fbody = fm.group(1), fm.group(2)
            if f'"{law_id}"' not in fbody:
                continue
            local_refs = {m.group(1): (m.group(2), m.group(3)) for m in ref_re.finditer(fbody)}
            ctor_map: dict[str, str] = {}
            for pm in pair_re.finditer(fbody):
                if pm.group(3):
                    c_law = pm.group(2) or law_id
                    if c_law == law_id:
                        ctor_map[pm.group(1)] = pm.group(3)
                elif pm.group(4) and pm.group(4) in local_refs:
                    c_law, c_ed = local_refs[pm.group(4)]
                    if c_law == law_id:
                        ctor_map[pm.group(1)] = c_ed
            if ctor_map:
                families[fname] = ctor_map
    return families


def run_law_preflight(
    law_id: str,
    *,
    root: Path = ROOT,
    registrations_path: Path | None = None,
) -> dict[str, Any]:
    """Whole-law preflight: check uniform edition, corpus source, and ALL sibling Semantics modules/articles for `law_id`."""
    national_by_id = _load_national_catalog(root)
    meta = national_by_id.get(law_id)
    if meta is None:
        raise ValueError(f"Unknown national law_id: {law_id!r}")

    _, reg_sources = load_fast_registrations(
        root=root,
        registrations_path=registrations_path,
        autodiscover_manifest=False,
    )
    reg_for_law = [s for s in reg_sources.values() if s["law"] == law_id]
    registered = bool(reg_for_law)
    registered_editions = sorted({s["edition"] for s in reg_for_law})
    registration_owners = sorted({s["owner"] for s in reg_for_law})

    errors: list[str] = []
    warnings: list[str] = []

    corpus_meta: dict[str, Any] | None = None
    try:
        corpus_meta = _load_corpus_national_source_meta(law_id, root)
    except (OSError, ValueError) as exc:
        errors.append(f"Failed to parse corpus/national/{law_id}/source.json: {exc}")

    corpus_edition: str | None = None
    corpus_effective: str | None = None
    corpus_source_present = False
    if corpus_meta is not None:
        corpus_source_present = True
        corpus_edition = corpus_meta.get("edition")
        corpus_effective = corpus_meta["effective_date"]
        if corpus_effective != meta.get("effective_date"):
            errors.append(
                f"corpus/national/{law_id}/source.json effective_date {corpus_effective!r} "
                f"disagrees with national skeleton index {meta.get('effective_date')!r}"
            )
    elif not errors and registered and any(s.get("complete_text") for s in reg_for_law):
        ct_errors: list[str] = []
        for s in reg_for_law:
            if not s.get("complete_text"):
                continue
            try:
                _verify_complete_text_spec(law_id, s["complete_text"], root)
                corpus_source_present = True
                corpus_edition = s["edition"]
                break
            except (OSError, ValueError, json.JSONDecodeError) as exc:
                ct_errors.append(str(exc))
        if not corpus_source_present:
            errors.append(
                f"Missing verified corpus source for {law_id}: registration complete_text reference failed validation "
                f"({'; '.join(ct_errors)})"
            )
    elif not errors:
        # Check whether manifest autodiscovery has a verified full-text entry (fail closed if missing)
        _, all_sources = load_fast_registrations(
            root=root,
            registrations_path=registrations_path,
            autodiscover_manifest=True,
        )
        auto_for_law = [s for s in all_sources.values() if s["law"] == law_id and s.get("complete_text")]
        ct_errors = []
        for s in auto_for_law:
            try:
                _verify_complete_text_spec(law_id, s["complete_text"], root)
                corpus_source_present = True
                corpus_edition = s["edition"]
                break
            except (OSError, ValueError, json.JSONDecodeError) as exc:
                ct_errors.append(str(exc))
        if not corpus_source_present:
            detail = f" ({'; '.join(ct_errors)})" if ct_errors else ""
            errors.append(
                f"Missing verified corpus source for {law_id}: corpus/national/{law_id}/source.json not found "
                f"and no verified complete_text corpus body exists{detail}"
            )

    if registered and corpus_edition and corpus_edition not in registered_editions:
        errors.append(
            f"Registration shard edition(s) {registered_editions} disagree with "
            f"corpus/national/{law_id}/source.json edition {corpus_edition!r}"
        )

    authoritative_edition = corpus_edition if corpus_meta is not None else None
    inferred_edition = registered_editions[0] if len(registered_editions) == 1 else corpus_edition
    expected_edition = authoritative_edition or inferred_edition
    if authoritative_edition and registered and authoritative_edition not in registered_editions:
        allowed_editions = {authoritative_edition}
    else:
        allowed_editions = set(registered_editions)
        if corpus_edition:
            allowed_editions.add(corpus_edition)

    owner_idx = _semantics_owner_index(root)
    cov_diags: list[dict[str, Any]] = []
    mod_to_cov_pairs, _, cov_law_to_mods = _load_coverage_article_index(root, diagnostics=cov_diags)
    evidence_diagnostics: list[dict[str, Any]] = [
        d for d in cov_diags if d["law_id"] in (None, law_id)
    ]
    evidence_diagnostics.extend(_scan_generated_leaf_diagnostics(root, law_id=law_id))
    for diag in evidence_diagnostics:
        errors.append(f"Coverage/leaf evidence error: {diag['message']}")
    family_editions = _collect_family_editions_for_law(law_id, owner_idx, root)
    family_known_editions: set[str] = {
        ed for ctor_map in family_editions.values() for ed in ctor_map.values()
    }
    if expected_edition and expected_edition in family_known_editions:
        allowed_editions.update(family_known_editions)

    candidate_mods: set[str] = set(cov_law_to_mods.get(law_id, set()))
    for mod, info in owner_idx.items():
        if law_id in info.get("laws", []):
            candidate_mods.add(mod)

    # Also detect modules using a `@[legal_edition_family]` belonging to `law_id` without mentioning `law_id` directly.
    if family_editions:
        fam_call_re = re.compile(
            r"\b(" + "|".join(re.escape(fn) for fn in family_editions) + r")(?:\.source|\s+[\s\S]{0,400}?\.at)\s+\.([A-Za-z_][A-Za-z0-9_']*)"
        )
        for mod in owner_idx:
            if mod in candidate_mods:
                continue
            p = root.joinpath(*mod.split(".")).with_suffix(".lean")
            if not p.is_file():
                continue
            txt = p.read_text(encoding="utf-8")
            if any(fn in txt for fn in family_editions) and fam_call_re.search(txt):
                candidate_mods.add(mod)

    sibling_modules: list[dict[str, Any]] = []
    observed_editions: set[str] = set()
    scope_articles: set[str] = set()

    for mod in sorted(candidate_mods):
        info = owner_idx.get(mod)
        if info is None:
            continue
        p = root.joinpath(*mod.split(".")).with_suffix(".lean")
        mod_eds = set(info.get("editions_by_law", {}).get(law_id, []))
        mod_arts = {ak for lid, ak in info.get("bound_articles", []) if lid == law_id}
        for lid, ak in mod_to_cov_pairs.get(mod, set()):
            if lid == law_id:
                mod_arts.add(ak)
        if family_editions and p.is_file():
            txt = p.read_text(encoding="utf-8")
            for fn, ctor_map in family_editions.items():
                if fn not in txt:
                    continue
                for cm in re.finditer(rf"\b{re.escape(fn)}\.source\s+\.([A-Za-z_][A-Za-z0-9_']*)", txt):
                    if cm.group(1) in ctor_map:
                        mod_eds.add(ctor_map[cm.group(1)])
        sorted_eds = sorted(mod_eds)
        sorted_arts = sorted(mod_arts, key=lambda k: (0, 0) if k == "body" else tuple(int(x) if x.isdigit() else 999999 for x in k.split("_")))
        observed_editions.update(sorted_eds)
        scope_articles.update(sorted_arts)
        ed_mismatch = [e for e in sorted_eds if allowed_editions and e not in allowed_editions]
        if ed_mismatch:
            errors.append(
                f"Edition mismatch in {mod}: uses {ed_mismatch}, expected {sorted(allowed_editions)}"
            )
        if info.get("migrated") and not info.get("has_norm_projection"):
            warnings.append(
                f"Migrated sibling module {mod} lacks `@[norm_projection]` "
                "(will enter `--require-complete-base` scope upon registration)"
            )
        sibling_modules.append(
            {
                "module": mod,
                "path": p.relative_to(root).as_posix() if p.is_file() else mod.replace(".", "/") + ".lean",
                "migrated": bool(info.get("migrated")),
                "hasNormProjection": bool(info.get("has_norm_projection")),
                "hasEnumerationMapping": bool(info.get("has_enumeration_mapping")),
                "editions": sorted_eds,
                "articles": sorted_arts,
            }
        )

    if len(observed_editions) > 1 and not (allowed_editions and observed_editions.issubset(allowed_editions)):
        errors.append(
            f"Mixed editions across CnLaw/Semantics modules for {law_id}: {sorted(observed_editions)}"
        )

    edition_consistent = not any("Edition mismatch" in e or "Mixed editions" in e or "disagree" in e for e in errors)
    return {
        "mode": "law_preflight",
        "lawId": law_id,
        "titleZh": meta["title_zh"],
        "department": meta["department_en"],
        "effectiveDate": meta["effective_date"],
        "status": "failed" if errors else "ok",
        "registered": registered,
        "registeredEditions": registered_editions,
        "registrationOwners": registration_owners,
        "corpusSourcePresent": corpus_source_present,
        "corpusEdition": corpus_edition,
        "authoritativeEdition": authoritative_edition,
        "inferredEdition": inferred_edition,
        "expectedEdition": expected_edition,
        "observedEditions": sorted(observed_editions),
        "editionConsistent": edition_consistent,
        "siblingModules": sibling_modules,
        "scopeArticles": sorted(scope_articles, key=lambda k: (0, 0) if k == "body" else tuple(int(x) if x.isdigit() else 999999 for x in k.split("_"))),
        "evidenceDiagnostics": evidence_diagnostics,
        "errors": errors,
        "warnings": warnings,
    }


def format_law_preflight_human(report: dict[str, Any]) -> str:
    lines = [
        f"=== Law Preflight: {report['lawId']} 《{report['titleZh']}》 ({report['department']}, effective={report['effectiveDate']}) ===",
        f"Status:          {report['status']}",
        f"Registered:      {report['registered']} (editions={report['registeredEditions'] or ['unregistered']})",
        f"Corpus source:   present={report['corpusSourcePresent']}, edition={report['corpusEdition'] or 'none'}",
        f"Observed eds:    {report['observedEditions'] or ['none']} (consistent={report['editionConsistent']})",
        f"Sibling modules: {len(report['siblingModules'])} ({len(report['scopeArticles'])} distinct articles in scope)",
    ]
    for sm in report["siblingModules"]:
        tags = []
        if sm["migrated"]:
            tags.append("migrated")
        else:
            tags.append("legacy")
        if sm["hasNormProjection"]:
            tags.append("proj")
        elif sm["hasEnumerationMapping"]:
            tags.append("enum_map")
        lines.append(
            f"  - {sm['module']} [{'+'.join(tags)}] eds={sm['editions'] or ['-']} arts={len(sm['articles'])}"
        )
    if report["errors"]:
        lines.append(f"\nBlocking Errors ({len(report['errors'])}):")
        for err in report["errors"]:
            lines.append(f"  ERROR: {err}")
    if report["warnings"]:
        lines.append(f"\nScope Warnings ({len(report['warnings'])}):")
        for w in report["warnings"]:
            lines.append(f"  WARN:  {w}")
    return "\n".join(lines)


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    target = parser.add_mutually_exclusive_group(required=True)
    target.add_argument(
        "--module",
        help="Target Semantics module name (e.g. CnLaw.Semantics.Constitution....) or .lean file path",
    )
    target.add_argument(
        "--law-preflight",
        dest="law_preflight",
        metavar="LAW_ID",
        help="Whole-law preflight: inspect every CnLaw/Semantics module for LAW_ID (edition uniformity, corpus source, scope)",
    )
    parser.add_argument(
        "--articles",
        nargs="*",
        default=None,
        help="Optional article filter(s), space- or comma-separated (e.g. 65 66 or 65,66 or 17_1 or 第65条)",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        dest="as_json",
        help="Emit machine-readable JSON verdict",
    )
    parser.add_argument(
        "--no-build",
        action="store_true",
        help="Skip `lake build` of pre-warmed dependencies / target module",
    )
    parser.add_argument(
        "--worker-overlay",
        type=Path,
        default=None,
        help="24-way lock-free overlay dir: compile target .olean into <dir> and prepend to LEAN_PATH",
    )
    parser.add_argument(
        "--require-complete",
        action="store_true",
        help="Exit non-zero unless all requested articles and target snapshots are present and complete",
    )
    parser.add_argument(
        "--isolated-module",
        action="store_true",
        help="Evaluate only --module without loading known co-owners of shared articles",
    )
    parser.add_argument(
        "--registrations",
        type=Path,
        default=None,
        help=argparse.SUPPRESS,
    )
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)
    if args.law_preflight:
        try:
            report = run_law_preflight(
                args.law_preflight,
                root=ROOT,
                registrations_path=args.registrations,
            )
        except Exception as exc:
            if args.as_json:
                print(json.dumps({"mode": "law_preflight", "lawId": args.law_preflight, "status": "failed", "errors": [str(exc)]}, ensure_ascii=False, indent=2))
                return 1
            print(f"ERROR: {exc}", file=sys.stderr)
            return 1
        if args.as_json:
            print(json.dumps(report, ensure_ascii=False, indent=2))
        else:
            print(format_law_preflight_human(report))
        return 0 if report["status"] == "ok" else 1

    try:
        report = run_fast_verification(
            args.module,
            root=ROOT,
            registrations_path=args.registrations,
            articles=args.articles,
            no_build=args.no_build,
            worker_overlay=args.worker_overlay,
            include_co_owners=not args.isolated_module,
        )
    except Exception as exc:
        if args.as_json:
            err_payload = {
                "module": args.module,
                "status": "failed",
                "conformanceErrors": [str(exc)],
                "unmappedSourceSpans": [],
                "unverifiedSourceSpans": [],
                "normExtractionReview": [],
                "uncheckedRecords": [],
                "articles": [],
            }
            print(json.dumps(err_payload, ensure_ascii=False, indent=2))
            return 1
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    if args.as_json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(format_human_report(report))

    if report["status"] == "failed":
        return 1
    if args.require_complete and report["status"] != "complete":
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
