"""Sharded NormVerify registration loader, fail-closed full-text verification, and law-closure scoping."""
from __future__ import annotations

from collections.abc import Iterable, Mapping
import copy
from datetime import date
import hashlib
import json
from pathlib import Path
import re
import stat
import urllib.parse

import corpus_checksums
import parsers
import semantic_coverage
import statute_catalog

ROOT = Path(__file__).resolve().parents[1]
REGISTRATIONS = ROOT / "scripts/norm_verify_registrations.json"

LEAN_NAME = re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)+")
LEAN_MODULE_PART = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
LAW_ID_RE = re.compile(r"cn_\d{2}_\d{3}")
HEX64_RE = re.compile(r"[0-9a-f]{64}")
IMPORT_RE = re.compile(
    r"^\s*(?:(?:public|meta)\s+)*import\s+(?:all\s+)?(CnLaw(?:\.[A-Za-z_][A-Za-z0-9_]*)+)\b",
    re.MULTILINE,
)
_UNSUPPORTED_IMPORT_LINE_RE = re.compile(
    r"^\s*(?!import\b)(?:[A-Za-z_][A-Za-z0-9_]*\s+)+import\b[^\n]*\bCnLaw\.[^\n]*",
    re.MULTILINE,
)
IDENT_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
STRING_LITERAL_RE = re.compile(r'"((?:\\.|[^"\\\r\n])*)"')

ALLOWED_SHARD_KEYS = frozenset({
    "law",
    "edition",
    "effective",
    "declaration",
    "owner",
    "items",
    "statute",
    "fingerprint",
    "sha256",
    "complete_text",
    "imports",
    "models",
    "checks",
    "witnesses",
})

OFFICIAL_PRC_DOMAINS = ("gov.cn", "npc.gov.cn", "court.gov.cn", "spp.gov.cn")


def is_official_prc_source_url(url: object) -> bool:
    """Validate that an official-override URL uses HTTPS on an official PRC `.gov.cn` host."""
    if not isinstance(url, str) or not url.strip():
        return False
    parsed = urllib.parse.urlsplit(url.strip())
    if parsed.scheme != "https" or parsed.username or parsed.password or not parsed.hostname:
        return False
    host = parsed.hostname.lower().rstrip(".")
    return any(host == dom or host.endswith("." + dom) for dom in OFFICIAL_PRC_DOMAINS)

_TRAILING_RAW_HEADING_RE = re.compile(
    r"第[〇零一二三四五六七八九十百千]+[章节编][ \t\u00a0\u3000]+[^。！？；\n]+"
)


def _unique_json_object(pairs: list[tuple[str, object]]) -> dict[str, object]:
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("Duplicate JSON key in registration or manifest payload")
    return obj


def _require_lean_name(value: object, field: str, where: str) -> str:
    if not isinstance(value, str) or not LEAN_NAME.fullmatch(value):
        raise ValueError(f"{where}: invalid Lean qualified name for {field}: {value!r}")
    return value


def _require_iso_date(value: object, field: str, where: str) -> str:
    if not isinstance(value, str):
        raise ValueError(f"{where}: {field} must be an ISO YYYY-MM-DD string")
    try:
        parsed = date.fromisoformat(value)
    except ValueError as exc:
        raise ValueError(f"{where}: invalid ISO date for {field}: {value!r}") from exc
    if parsed.isoformat() != value:
        raise ValueError(f"{where}: non-canonical ISO date for {field}: {value!r}")
    return value


def _require_sha256(value: object, field: str, where: str) -> str:
    if not isinstance(value, str) or not HEX64_RE.fullmatch(value):
        raise ValueError(f"{where}: {field} must be a 64-char lowercase hex SHA-256 digest")
    return value


def _load_national_statutes(root: Path) -> dict[str, dict] | None:
    index_path = root / "reports/national_300_skeleton_index.json"
    if not index_path.is_file():
        return None
    data = json.loads(index_path.read_text(encoding="utf-8"), object_pairs_hook=_unique_json_object)
    statutes = {row["law_id"]: row for row in data.get("statutes", [])}
    if len(statutes) != len(data.get("statutes", [])):
        raise ValueError("Duplicate law_id in national_300_skeleton_index.json")
    return statutes


def _extract_dedicated_manifest_rows(payload: object, manifest: Path) -> list[dict]:
    if isinstance(payload, dict) and isinstance(payload.get("sources"), list):
        return payload["sources"]
    if isinstance(payload, dict) and "law_id" in payload:
        return [payload]
    if isinstance(payload, list):
        return payload
    raise ValueError(f"Unsupported complete_text manifest structure: {manifest}")


def _derive_pinned_edition(shard: dict, law: str, root: Path, where: str) -> str:
    """Derive omitted `edition` strictly from pinned corpus/validity anchors — never `effective_date`."""
    ct = shard.get("complete_text")
    if isinstance(ct, dict):
        manifest_rel = ct.get("manifest")
        if manifest_rel == "corpus/manifest.json":
            m_path = root / "corpus/manifest.json"
            if m_path.is_file():
                from corpus_manifest import load_corpus_manifest

                m_data = load_corpus_manifest(root)
                by_id = {e.get("id"): e for e in m_data.get("corpora", [])}
                cids = (
                    [ct["corpus_id"]]
                    if isinstance(ct.get("corpus_id"), str)
                    else ct.get("corpus_ids", [])
                    if isinstance(ct.get("corpus_ids"), list)
                    else []
                )
                editions = {
                    (by_id[cid].get("amended_date") or by_id[cid].get("enacted_date"))
                    for cid in cids
                    if cid in by_id
                }
                editions.discard(None)
                if len(editions) == 1:
                    return _require_iso_date(next(iter(editions)), "edition", where)
        elif isinstance(manifest_rel, str) and manifest_rel.strip():
            m_path = (root / manifest_rel).resolve()
            if m_path.is_file() and m_path.is_relative_to((root / "corpus").resolve()):
                payload = json.loads(m_path.read_text(encoding="utf-8"))
                rows = _extract_dedicated_manifest_rows(payload, m_path)
                if isinstance(ct.get("file"), str):
                    matches = [r for r in rows if isinstance(r, dict) and r.get("file") == ct["file"]]
                else:
                    matches = [r for r in rows if isinstance(r, dict) and r.get("law_id") == law]
                if len(matches) == 1 and isinstance(matches[0].get("edition"), str):
                    return _require_iso_date(matches[0]["edition"], "edition", where)
    cat_sources = root / "corpus/catalog/sources.json"
    if cat_sources.is_file():
        cat_data = json.loads(cat_sources.read_text(encoding="utf-8"))
        cp_editions = {
            row.get("edition")
            for row in cat_data.get("commencement_provisions", [])
            if isinstance(row, dict) and row.get("law_id") == law and isinstance(row.get("edition"), str)
        }
        if len(cp_editions) == 1:
            return _require_iso_date(next(iter(cp_editions)), "edition", where)
    ve_path = root / "CnLaw/Generated/ValidityEvents.lean"
    if ve_path.is_file():
        ve_text = ve_path.read_text(encoding="utf-8")
        ve_editions = set(re.findall(rf"\bdef\s+edition_{re.escape(law)}_(\d{{4}}_\d{{2}}_\d{{2}})\b", ve_text))
        if len(ve_editions) == 1:
            return _require_iso_date(next(iter(ve_editions)).replace("_", "-"), "edition", where)
    raise ValueError(
        f"{where}: 'edition' is required when not uniquely attested by pinned corpus or ValidityEvents anchors"
    )


def validate_and_normalize_shard(
    shard: object,
    *,
    shard_path: Path,
    statutes_by_id: dict[str, dict] | None,
    existing_owner_by_law: dict[str, str],
    root: Path = ROOT,
) -> tuple[dict, dict]:
    """Validate one per-statute registration shard fail-closed and return `(source, group)`."""
    where = shard_path.name
    if not isinstance(shard, dict):
        raise ValueError(f"{where}: registration shard must be a JSON object")
    unknown = sorted(set(shard) - ALLOWED_SHARD_KEYS)
    if unknown:
        raise ValueError(f"{where}: unsupported registration shard field(s): {unknown}")

    law = shard.get("law")
    if not isinstance(law, str) or not LAW_ID_RE.fullmatch(law):
        raise ValueError(f"{where}: 'law' must match 'cn_XX_YYY', got {law!r}")
    if "edition" in shard:
        edition = _require_iso_date(shard.get("edition"), "edition", where)
    elif shard_path.stem == law:
        edition = _derive_pinned_edition(shard, law, root, where)
    else:
        edition = _require_iso_date(shard.get("edition"), "edition", where)

    stem = shard_path.stem
    is_current_stem = stem == law
    is_historical_stem = stem == f"{law}__{edition}"
    if not (is_current_stem or is_historical_stem):
        raise ValueError(
            f"{where}: shard filename stem {stem!r} must equal {law!r} (current snapshot) "
            f"or '{law}__{edition}' (edition-pinned snapshot)"
        )

    meta = statutes_by_id.get(law) if statutes_by_id is not None else None
    if is_current_stem:
        if meta is None:
            if statutes_by_id is None:
                for required in ("effective", "declaration", "owner", "items", "statute", "fingerprint", "sha256"):
                    if required not in shard:
                        raise ValueError(
                            f"{where}: missing national_300_skeleton_index.json to auto-derive {required!r}"
                        )
            else:
                raise ValueError(f"{where}: unknown national catalog law {law!r}")

    if meta is not None:
        dept = meta["department_en"]
        s_mod = meta["module"]
        serial_mod = s_mod.rsplit(".", 1)[1]
        n_mod = f"CnLawNational.N.{dept}.{serial_mod}"
        default_per_statute_owner = f"CnLaw.Generated.{dept}.{serial_mod}.NormVerify"
        allowed_owners = {
            f"CnLaw.Generated.{dept}.NormVerify",
            default_per_statute_owner,
        }
    else:
        s_mod = ""
        n_mod = ""
        default_per_statute_owner = ""
        allowed_owners = set()

    if is_current_stem and meta is not None:
        s_file = root.joinpath(*s_mod.split(".")).with_suffix(".lean")
        n_file = root.joinpath(*n_mod.split(".")).with_suffix(".lean")
        if not s_file.is_file():
            raise ValueError(f"{where}: missing skeleton Lean module {s_file}")
        if not n_file.is_file():
            raise ValueError(f"{where}: missing extracted norm Lean module {n_file}")

        expected_fields = {
            "effective": meta["effective_date"],
            "sha256": meta["sha256"],
            "statute": f"{s_mod}.statute",
            "fingerprint": f"{s_mod}.sha256",
            "items": f"{n_mod}.items",
        }
        resolved: dict[str, object] = {}
        for field, expected_val in expected_fields.items():
            if field in shard:
                if shard[field] != expected_val:
                    raise ValueError(
                        f"{where}: {field} {shard[field]!r} does not match catalog snapshot {expected_val!r}"
                    )
            resolved[field] = expected_val
        declaration = (
            _require_lean_name(shard["declaration"], "declaration", where)
            if "declaration" in shard
            else f"NormSemanticsPilot.snapshot_{law}"
        )
    else:
        for required in ("effective", "sha256", "statute", "fingerprint", "items"):
            if required not in shard:
                raise ValueError(f"{where}: historical or standalone shard requires explicit {required!r}")
        resolved = {
            "effective": _require_iso_date(shard["effective"], "effective", where),
            "sha256": _require_sha256(shard["sha256"], "sha256", where),
            "statute": _require_lean_name(shard["statute"], "statute", where),
            "fingerprint": _require_lean_name(shard["fingerprint"], "fingerprint", where),
            "items": _require_lean_name(shard["items"], "items", where),
        }
        default_decl = (
            f"NormSemanticsPilot.snapshot_{law}"
            if is_current_stem
            else f"NormSemanticsPilot.snapshot_{law}_{edition.replace('-', '_')}"
        )
        declaration = (
            _require_lean_name(shard["declaration"], "declaration", where)
            if "declaration" in shard
            else default_decl
        )

    inherited_owner = existing_owner_by_law.get(law)
    if "owner" in shard:
        owner = _require_lean_name(shard["owner"], "owner", where)
    elif inherited_owner is not None:
        owner = inherited_owner
    elif default_per_statute_owner:
        owner = default_per_statute_owner
    else:
        raise ValueError(f"{where}: explicit 'owner' is required when catalog metadata is unavailable")

    if not (owner.startswith("CnLaw.Generated.") and owner.endswith(".NormVerify")):
        raise ValueError(f"{where}: owner must be under CnLaw.Generated.*.NormVerify, got {owner!r}")
    if allowed_owners and owner not in allowed_owners:
        raise ValueError(f"{where}: owner {owner!r} must be one of {sorted(allowed_owners)}")
    if inherited_owner is not None and owner != inherited_owner:
        raise ValueError(
            f"{where}: all snapshots of {law} must share one owner ({inherited_owner!r} vs {owner!r})"
        )

    imports_raw = shard.get("imports", [])
    models_raw = shard.get("models", [])
    if not isinstance(imports_raw, list) or any(
        not isinstance(i, str) or not LEAN_NAME.fullmatch(i) for i in imports_raw
    ):
        raise ValueError(f"{where}: 'imports' must be a list of valid Lean module names")
    if not isinstance(models_raw, list) or any(
        not isinstance(i, str) or not LEAN_NAME.fullmatch(i) for i in models_raw
    ):
        raise ValueError(f"{where}: 'models' must be a list of valid Lean module names")
    merged_imports = list(dict.fromkeys([*imports_raw, *models_raw]))
    checks_raw = shard.get("checks", [])
    if not isinstance(checks_raw, list) or any(not isinstance(c, dict) for c in checks_raw):
        raise ValueError(f"{where}: 'checks' must be a list of check objects")
    witnesses_raw = shard.get("witnesses", [])
    if not isinstance(witnesses_raw, list) or any(
        not isinstance(w, str) or not (LEAN_NAME.fullmatch(w) or LEAN_MODULE_PART.fullmatch(w))
        for w in witnesses_raw
    ):
        raise ValueError(f"{where}: 'witnesses' must be a list of valid Lean namespace/declaration names")

    source_entry: dict[str, object] = {
        "declaration": declaration,
        "owner": owner,
        "law": law,
        "edition": edition,
        "effective": resolved["effective"],
        "items": resolved["items"],
        "statute": resolved["statute"],
        "fingerprint": resolved["fingerprint"],
        "sha256": resolved["sha256"],
    }
    if "complete_text" in shard:
        if shard["complete_text"] is not None and not isinstance(shard["complete_text"], dict):
            raise ValueError(f"{where}: 'complete_text' must be an object")
        if shard["complete_text"] is not None:
            source_entry["complete_text"] = shard["complete_text"]

    group_entry = {
        "module": owner,
        "imports": merged_imports,
        "checks": copy.deepcopy(checks_raw),
        "witnesses": list(dict.fromkeys(witnesses_raw)),
        "sources": [declaration],
    }
    return source_entry, group_entry


def load_registrations(
    registrations_path: Path | None = None,
    *,
    root: Path = ROOT,
) -> dict:
    """Load base registrations JSON and deterministically merge sibling `<stem>/*.json` shards."""
    reg_path = (
        (Path(root) / "scripts/norm_verify_registrations.json")
        if registrations_path is None
        else Path(registrations_path)
    )
    base = json.loads(reg_path.read_text(encoding="utf-8"), object_pairs_hook=_unique_json_object)
    if not isinstance(base, dict) or set(base) != {"sources", "groups"}:
        raise ValueError(f"{reg_path}: registrations root must have exact keys 'sources' and 'groups'")
    if not isinstance(base["sources"], list) or not isinstance(base["groups"], list):
        raise ValueError(f"{reg_path}: 'sources' and 'groups' must be JSON lists")

    sources = [copy.deepcopy(row) for row in base["sources"]]
    groups: list[dict] = []
    for row in base["groups"]:
        grp = copy.deepcopy(row)
        grp["imports"] = list(grp.get("imports", []))
        grp["checks"] = list(grp.get("checks", []))
        grp.setdefault("witnesses", [])
        grp.setdefault("sources", [])
        groups.append(grp)

    seen_declarations: set[str] = set()
    seen_law_editions: set[tuple[str, str]] = set()
    owner_by_law: dict[str, str] = {}
    for row in sources:
        decl = _require_lean_name(row.get("declaration"), "declaration", reg_path.name)
        if decl in seen_declarations:
            raise ValueError(f"{reg_path.name}: duplicate source declaration {decl!r}")
        seen_declarations.add(decl)
        key = (row["law"], row["edition"])
        if key in seen_law_editions:
            raise ValueError(f"{reg_path.name}: duplicate (law, edition) registration {key!r}")
        seen_law_editions.add(key)
        prev_owner = owner_by_law.get(row["law"])
        if prev_owner is not None and prev_owner != row["owner"]:
            raise ValueError(
                f"{reg_path.name}: law {row['law']} has conflicting owners ({prev_owner!r} vs {row['owner']!r})"
            )
        owner_by_law[row["law"]] = row["owner"]

    groups_by_module: dict[str, dict] = {}
    group_law_owner: dict[str, str | None] = {}
    for grp in groups:
        mod = _require_lean_name(grp["module"], "module", reg_path.name)
        if mod in groups_by_module:
            raise ValueError(f"{reg_path.name}: duplicate group module {mod!r}")
        groups_by_module[mod] = grp
        group_law_owner[mod] = None

    shards_dir = reg_path.with_suffix("")
    if not shards_dir.exists():
        return {"sources": sources, "groups": groups}

    mode = corpus_checksums._plain_mode(shards_dir, shards_dir.name)
    if not stat.S_ISDIR(mode):
        raise ValueError(f"{shards_dir}: expected registration shards path to be a directory")

    shard_files: list[Path] = []
    for entry in sorted(shards_dir.iterdir(), key=lambda p: p.name):
        entry_mode = corpus_checksums._plain_mode(entry, f"{shards_dir.name}/{entry.name}")
        if not stat.S_ISREG(entry_mode) or entry.suffix != ".json":
            raise ValueError(
                f"{shards_dir.name}/{entry.name}: only regular *.json shard files are permitted"
            )
        shard_files.append(entry)

    if not shard_files:
        return {"sources": sources, "groups": groups}

    statutes_by_id = _load_national_statutes(root)
    for shard_path in shard_files:
        raw_shard = json.loads(shard_path.read_text(encoding="utf-8"), object_pairs_hook=_unique_json_object)
        source_entry, group_entry = validate_and_normalize_shard(
            raw_shard,
            shard_path=shard_path,
            statutes_by_id=statutes_by_id,
            existing_owner_by_law=owner_by_law,
            root=root,
        )
        decl = source_entry["declaration"]
        if decl in seen_declarations:
            raise ValueError(f"{shard_path.name}: duplicate source declaration {decl!r}")
        seen_declarations.add(decl)
        key = (source_entry["law"], source_entry["edition"])
        if key in seen_law_editions:
            raise ValueError(f"{shard_path.name}: duplicate (law, edition) registration {key!r}")
        seen_law_editions.add(key)
        owner_by_law[source_entry["law"]] = source_entry["owner"]
        sources.append(source_entry)

        mod = group_entry["module"]
        if mod not in groups_by_module:
            groups_by_module[mod] = group_entry
            group_law_owner[mod] = source_entry["law"]
            groups.append(group_entry)
        else:
            bound_law = group_law_owner.get(mod)
            if bound_law is not None and bound_law != source_entry["law"]:
                raise ValueError(
                    f"{shard_path.name}: per-statute group module {mod!r} already claimed by {bound_law!r}"
                )
            existing_group = groups_by_module[mod]
            existing_imports = set(existing_group["imports"])
            for imp in group_entry["imports"]:
                if imp not in existing_imports:
                    existing_group["imports"].append(imp)
                    existing_imports.add(imp)
            existing_group["checks"].extend(group_entry["checks"])
            existing_witnesses = existing_group.setdefault("witnesses", [])
            seen_witnesses = set(existing_witnesses)
            for wit in group_entry["witnesses"]:
                if wit not in seen_witnesses:
                    existing_witnesses.append(wit)
                    seen_witnesses.add(wit)
            existing_sources_list = existing_group.setdefault("sources", [])
            if decl not in existing_sources_list:
                existing_sources_list.append(decl)

    return {"sources": sources, "groups": groups}


load_norm_verify_registrations = load_registrations


def _article_skeleton_key(number: parsers.ArticleNumber) -> str:
    if isinstance(number, parsers.ArticleId) and number.dot:
        raise ValueError(f"Dotted article identity {number} is not a national skeleton key")
    base, suffix = parsers.article_parts(number)
    if base == 0:
        return "body"
    return f"{base}_{suffix}" if suffix else str(base)


def _verify_national_completeness(
    articles: list[parsers.Article],
    meta: dict,
    root: Path,
    where: str,
) -> None:
    """Fail-closed completeness & structural parity gate against `CnLawNational/S`."""
    live_all = semantic_coverage._live_articles(root, meta)
    if meta.get("is_unnumbered_body", False):
        if live_all != {"body"}:
            raise ValueError(f"{where}: inconsistent unnumbered_body skeleton for {meta['law_id']}")
        if len(articles) != 1 or articles[0].article_no != 0:
            raise ValueError(
                f"{where}: unnumbered_body statute {meta['law_id']} requires exactly one body article"
            )
        actual_paras = len(articles[0].paragraphs)
        if actual_paras != meta["paragraph_count"]:
            raise ValueError(
                f"{where}: paragraph count mismatch for {meta['law_id']} "
                f"(expected {meta['paragraph_count']}, got {actual_paras})"
            )
        return

    live_numbered = live_all - {"body"}
    if not live_numbered:
        raise ValueError(f"{where}: live numbered article set is empty for {meta['law_id']}")
    if not articles:
        raise ValueError(f"{where}: parsed article list is empty for {meta['law_id']}")
    if any(a.article_no == 0 for a in articles):
        raise ValueError(f"{where}: unexpected unnumbered body article in numbered statute {meta['law_id']}")

    parsed_keys: set[str] = set()
    for art in articles:
        key = _article_skeleton_key(art.article_no)
        if key in parsed_keys:
            raise ValueError(f"{where}: duplicate article {key} in {meta['law_id']}")
        parsed_keys.add(key)

    if parsed_keys != live_numbered:
        missing = sorted(live_numbered - parsed_keys)[:5]
        extra = sorted(parsed_keys - live_numbered)[:5]
        raise ValueError(
            f"{where}: incomplete or mismatched article inventory for {meta['law_id']} "
            f"(parsed {len(parsed_keys)} vs live {len(live_numbered)}; "
            f"sample missing={missing}, extra={extra})"
        )

    def _effective_para_count(art: parsers.Article) -> int:
        paras = list(art.paragraphs)
        while (
            paras
            and not paras[-1].items
            and _TRAILING_RAW_HEADING_RE.fullmatch(paras[-1].text)
        ):
            paras.pop()
        return len(paras)

    actual_paras = sum(_effective_para_count(a) for a in articles)
    if actual_paras != meta["paragraph_count"]:
        raise ValueError(
            f"{where}: paragraph count mismatch for {meta['law_id']} "
            f"(expected {meta['paragraph_count']}, got {actual_paras})"
        )


def _load_dedicated_source_articles(
    source: dict,
    text: dict,
    manifest: Path,
    root: Path,
) -> list[parsers.Article]:
    corpus_root = (root / "corpus").resolve()
    corpus_checksums._plain_mode(manifest, manifest.relative_to(root.resolve()).as_posix())
    payload = json.loads(manifest.read_text(encoding="utf-8"), object_pairs_hook=_unique_json_object)
    rows = _extract_dedicated_manifest_rows(payload, manifest)

    if "file" in text:
        matches = [r for r in rows if isinstance(r, dict) and r.get("file") == text["file"]]
        if len(matches) != 1:
            raise ValueError(f"Expected unique complete_text row for {text['file']!r} in {manifest}")
        row = matches[0]
        rel_file = text["file"]
    else:
        matches = [
            r for r in rows
            if isinstance(r, dict)
            and (r.get("law_id"), r.get("edition")) == (source.get("law"), source.get("edition"))
        ]
        if len(matches) != 1:
            by_law = [r for r in rows if isinstance(r, dict) and r.get("law_id") == source.get("law")]
            if len(by_law) == 1:
                matches = by_law
            else:
                raise ValueError(
                    f"Expected unique complete_text row for ({source.get('law')!r}, {source.get('edition')!r}) in {manifest}"
                )
        row = matches[0]
        rel_file = row.get("file")
        if not isinstance(rel_file, str) or not rel_file.strip():
            raise ValueError(f"Missing non-empty 'file' in dedicated complete_text row: {manifest}")
        if rel_file != ".":
            corpus_checksums._relative_path(rel_file, "complete_text.file")

    target = (manifest.parent / rel_file).resolve()
    if not target.is_relative_to(corpus_root):
        raise ValueError("Complete source evidence must be in the corpus")
    if (row.get("law_id"), row.get("edition"), row.get("kind")) != (
        source["law"],
        source["edition"],
        "consolidated_edition",
    ):
        raise ValueError(f"Complete source does not attest the registered law edition: {target}")

    fmt = row.get("format", "single_md")
    statutes_by_id = _load_national_statutes(root) or {}
    meta = statutes_by_id.get(source["law"])
    is_official_override = row.get("official_override", False)
    if not isinstance(is_official_override, bool):
        raise ValueError(f"{target}: official_override must be a JSON boolean")
    if is_official_override:
        src_url = row.get("source")
        if not is_official_prc_source_url(src_url):
            raise ValueError(
                f"{target}: official_override requires an https:// official PRC (*.gov.cn) 'source' URL, got {src_url!r}"
            )
        if row.get("statute_sha256") != source.get("sha256"):
            raise ValueError(
                f"{target}: official_override requires statute_sha256 matching registered snapshot {source.get('sha256')!r}"
            )

    if fmt == "single_md":
        mode = corpus_checksums._plain_mode(target, target.relative_to(root.resolve()).as_posix())
        if not stat.S_ISREG(mode):
            raise ValueError(f"Complete source file is not a regular file: {target}")
        raw = target.read_bytes()
        if hashlib.sha256(raw).hexdigest() != row.get("body_sha256"):
            raise ValueError(f"Complete source digest mismatch: {target}")
        if "statute_sha256" in row and row["statute_sha256"] != source.get("sha256"):
            raise ValueError(f"Complete source statute_sha256 mismatch: {target}")
        rel_source = target.relative_to(root.resolve()).as_posix()
        parser_name = row.get("parser")
        if meta and meta.get("is_unnumbered_body") and source.get("sha256") == meta["sha256"]:
            # The manifest hashes the entire Markdown file. The national catalog
            # independently pins the original bytes after the generated header
            # (or instrument_body_digest([("全文.md", sha256(body))]) for directory-backed 全文.md bodies).
            _, marker, body = raw.partition(b"\n<!-- INFO END -->\n")
            body_sha = hashlib.sha256(body).hexdigest()
            matches_catalog = body_sha == meta["sha256"] or (
                not str(meta.get("mirror_path", "")).endswith(".md")
                and statute_catalog.instrument_body_digest([("全文.md", body_sha)]) == meta["sha256"]
            )
            if parser_name != "unnumbered_decision" or not marker or not matches_catalog:
                raise ValueError(f"{target}: decision body SHA-256 mismatch against pinned catalog")
        if parser_name in parsers.UNNUMBERED_PARSERS:
            articles = parsers.UNNUMBERED_PARSERS[parser_name](source["law"], target, rel_source)
        else:
            articles = parsers.parse_single_markdown(
                source["law"],
                target,
                rel_source,
                source_bytes=raw,
                enumerated=(parser_name == "enumerated_provisions"),
            )
        if meta is not None and source.get("sha256") == meta["sha256"]:
            _verify_national_completeness(articles, meta, root, rel_source)
        return articles

    if fmt == "per_article_dir":
        rel_dir = target.relative_to(root.resolve()).as_posix()
        entry = {
            "local_file": rel_dir,
            "format": "per_article_dir",
            "sha256": row.get("sha256", ""),
            "files_sha256": row.get("files_sha256"),
        }
        resolved_root = root.resolve()
        verified_bytes = corpus_checksums.read_verified_corpus(resolved_root, entry)
        pins = row["files_sha256"]
        body_pairs = [
            (name, pins[name])
            for name in sorted(pins)
            if name not in ("README.md", "目录.md")
        ]
        body_digest = statute_catalog.instrument_body_digest(body_pairs)
        if "statute_sha256" in row and row["statute_sha256"] != source.get("sha256"):
            raise ValueError(f"Complete source statute_sha256 mismatch: {rel_dir}")
        if body_digest != row.get("body_sha256") or (
            not is_official_override and body_digest != source.get("sha256")
        ):
            raise ValueError(f"Complete source instrument body digest mismatch: {rel_dir}")
        articles = parsers.parse_china_law_dir(
            source["law"], target, resolved_root, verified_bytes=verified_bytes
        )
        if meta is not None and source.get("sha256") == meta["sha256"]:
            _verify_national_completeness(articles, meta, root, rel_dir)
        return articles

    raise ValueError(f"Unsupported complete_text format {fmt!r} in {manifest}")


def _load_manifest_corpora_articles(
    source: dict,
    corpus_ids: list[str],
    manifest: Path,
    root: Path,
) -> list[parsers.Article]:
    resolved_root = root.resolve()
    corpus_checksums._plain_mode(manifest, manifest.relative_to(resolved_root).as_posix())
    if not isinstance(corpus_ids, list) or not corpus_ids or any(
        not isinstance(cid, str) or not cid.strip() for cid in corpus_ids
    ):
        raise ValueError("complete_text corpus_ids must be a non-empty list of corpus ID strings")
    if len(set(corpus_ids)) != len(corpus_ids):
        raise ValueError(f"Duplicate corpus_id in complete_text: {corpus_ids!r}")

    statutes_by_id = _load_national_statutes(resolved_root)
    if statutes_by_id is None or source["law"] not in statutes_by_id:
        raise ValueError(
            f"corpus/manifest.json complete_text requires {source['law']!r} in national_300_skeleton_index.json"
        )
    meta = statutes_by_id[source["law"]]
    if source.get("sha256") != meta["sha256"]:
        raise ValueError(
            f"corpus/manifest.json complete_text for {source['law']} requires current snapshot sha256 {meta['sha256']}"
        )

    from corpus_manifest import load_corpus_manifest

    manifest_data = load_corpus_manifest(resolved_root)
    by_id: dict[str, dict] = {}
    for entry in manifest_data.get("corpora", []):
        cid = entry.get("id")
        if cid in by_id:
            raise ValueError(f"Duplicate corpus id in corpus/manifest.json: {cid}")
        by_id[cid] = entry

    entries: list[dict] = []
    for cid in corpus_ids:
        if cid not in by_id:
            raise ValueError(f"Unknown active corpus_id {cid!r} in corpus/manifest.json")
        entries.append(by_id[cid])

    start_articles = [entry.get("expected_start_article", 1) for entry in entries]
    if len(entries) == 1:
        if start_articles[0] != 1:
            raise ValueError(
                f"{corpus_ids[0]}: partial excerpt (expected_start_article={start_articles[0]}) "
                "cannot attest a complete national law"
            )
    elif min(start_articles) != 1:
        raise ValueError(
            f"{source['law']}: multi-part complete_text must start at article 1, got {start_articles}"
        )

    all_articles: list[parsers.Article] = []
    seen_numbers: set[parsers.ArticleNumber] = set()
    for cid, entry in zip(corpus_ids, entries):
        if entry.get("norm_level") != "nationalLaw":
            raise ValueError(f"{cid}: complete_text corpus entry must have norm_level == 'nationalLaw'")
        entry_edition = entry.get("amended_date") or entry.get("enacted_date")
        if entry_edition != source.get("edition"):
            raise ValueError(
                f"{cid}: Complete source does not attest the registered law edition "
                f"(manifest {entry_edition!r} vs registered {source.get('edition')!r})"
            )
        if entry.get("effective_date") != source.get("effective"):
            raise ValueError(
                f"{cid}: Complete source effective_date {entry.get('effective_date')!r} "
                f"does not match registered effective {source.get('effective')!r}"
            )
        verified = corpus_checksums.read_verified_corpus(resolved_root, entry)
        fmt = entry.get("format", "single_md")
        if fmt == "per_article_dir":
            if len(corpus_ids) != 1:
                raise ValueError(f"{cid}: per_article_dir cannot be combined in multi-part corpus_ids")
            pins = entry["files_sha256"]
            body_pairs = [
                (name, pins[name])
                for name in sorted(pins)
                if name not in ("README.md", "目录.md")
            ]
            if statute_catalog.instrument_body_digest(body_pairs) != meta["sha256"]:
                raise ValueError(f"{cid}: per_article_dir instrument_body_digest mismatch against {source['law']}")
            part_articles = parsers.parse_china_law_dir(
                cid,
                resolved_root / entry["local_file"],
                resolved_root,
                verified_bytes=verified,
            )
        elif fmt == "single_md":
            if len(verified) != 1:
                raise ValueError(f"{cid}: expected single verified file for single_md")
            rel_path, raw = next(iter(verified.items()))
            parser_name = entry.get("parser")
            if parser_name in parsers.UNNUMBERED_PARSERS:
                part_articles = parsers.UNNUMBERED_PARSERS[parser_name](
                    cid, resolved_root / rel_path, rel_path
                )
            else:
                part_articles = parsers.parse_single_markdown(
                    cid,
                    resolved_root / rel_path,
                    rel_path,
                    source_bytes=raw,
                    enumerated=(parser_name == "enumerated_provisions"),
                )
        else:
            raise ValueError(f"{cid}: unsupported corpus format {fmt!r}")

        for art in part_articles:
            if art.article_no in seen_numbers:
                raise ValueError(
                    f"{source['law']}: overlapping article {art.article_no!r} across corpus_ids {corpus_ids!r}"
                )
            seen_numbers.add(art.article_no)
            art.law_id = source["law"]
            all_articles.append(art)

    all_articles.sort(key=lambda art: parsers.article_sort_key(art.article_no))
    _verify_national_completeness(all_articles, meta, resolved_root, ",".join(corpus_ids))
    return all_articles


def complete_source_articles(source: dict, root: Path = ROOT) -> list[parsers.Article]:
    """Read independently pinned source articles fail-closed; never use model quotes as authority."""
    text = source.get("complete_text")
    if text is None:
        return []
    if not isinstance(text, dict):
        raise ValueError("complete_text must be a JSON object")
    manifest_rel = text.get("manifest")
    if not isinstance(manifest_rel, str) or not manifest_rel.strip():
        raise ValueError("complete_text requires a non-empty 'manifest' path")
    corpus_checksums._relative_path(manifest_rel, "complete_text.manifest")

    resolved_root = root.resolve()
    corpus_root = (resolved_root / "corpus").resolve()
    manifest = (resolved_root / manifest_rel).resolve()
    if not manifest.is_relative_to(corpus_root) or not manifest.is_file():
        raise ValueError("Complete source evidence must be in the corpus")

    keys = set(text)
    if keys in ({"manifest", "file"}, {"manifest"}) and manifest_rel != "corpus/manifest.json":
        if "file" in text:
            if not isinstance(text["file"], str) or not text["file"].strip():
                raise ValueError("complete_text.file must be a non-empty string")
            if text["file"] != ".":
                corpus_checksums._relative_path(text["file"], "complete_text.file")
        return _load_dedicated_source_articles(source, text, manifest, resolved_root)

    if keys == {"manifest", "corpus_id"} and manifest_rel == "corpus/manifest.json":
        cid = text["corpus_id"]
        if not isinstance(cid, str) or not cid.strip():
            raise ValueError("complete_text.corpus_id must be a non-empty string")
        return _load_manifest_corpora_articles(source, [cid], manifest, resolved_root)

    if keys == {"manifest", "corpus_ids"} and manifest_rel == "corpus/manifest.json":
        return _load_manifest_corpora_articles(source, text["corpus_ids"], manifest, resolved_root)

    raise ValueError(f"Unsupported complete_text specification keys {sorted(keys)} for manifest {manifest_rel!r}")


def _strip_lean_comments_keep_strings(text: str) -> tuple[str, list[str]]:
    """Strip `--` and nested `/- ... -/` comments while preserving string literals verbatim."""
    out: list[str] = []
    literals: list[str] = []
    i = 0
    n = len(text)
    block_depth = 0
    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                i += 2
            else:
                if ch == "\n":
                    out.append("\n")
                i += 1
            continue
        if ch == "/" and nxt == "-":
            block_depth = 1
            out.append(" ")
            i += 2
            continue
        if ch == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if ch == '"':
            start = i
            i += 1
            buf: list[str] = []
            while i < n and text[i] != '"':
                if text[i] == "\\" and i + 1 < n:
                    esc = text[i + 1]
                    buf.append({"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}.get(esc, esc))
                    i += 2
                else:
                    buf.append(text[i])
                    i += 1
            if i < n and text[i] == '"':
                i += 1
            literals.append("".join(buf))
            out.append(text[start:i])
            continue
        out.append(ch)
        i += 1
    return "".join(out), literals


def _build_law_token_map(sources: list[dict], root: Path) -> dict[str, set[str]]:
    """Map registered law IDs, aliases, corpus IDs, and titles to registered `law_id`s."""
    registered_laws = {s["law"] for s in sources if isinstance(s.get("law"), str)}
    token_map: dict[str, set[str]] = {}

    def bind(token: object, law_id: str) -> None:
        if isinstance(token, str) and token.strip() and law_id in registered_laws:
            token_map.setdefault(token.strip(), set()).add(law_id)

    for src in sources:
        lid = src["law"]
        bind(lid, lid)
        for alias in src.get("law_aliases", []):
            bind(alias, lid)
        ct = src.get("complete_text")
        if isinstance(ct, dict):
            bind(ct.get("corpus_id"), lid)
            for cid in ct.get("corpus_ids", []) if isinstance(ct.get("corpus_ids"), list) else []:
                bind(cid, lid)

    statutes_by_id = _load_national_statutes(root) or {}
    law_by_title: dict[str, str] = {}
    for lid, meta in statutes_by_id.items():
        if lid in registered_laws:
            bind(meta.get("title_zh"), lid)
            bind(meta.get("short_title"), lid)
        if isinstance(meta.get("title_zh"), str):
            law_by_title[meta["title_zh"].strip()] = lid

    catalog_sources_path = root / "corpus/catalog/sources.json"
    if catalog_sources_path.is_file():
        cat_data = json.loads(catalog_sources_path.read_text(encoding="utf-8"))
        for link in cat_data.get("law_identity_links", []):
            lid = link.get("national_law_id") or link.get("law_id")
            if lid in registered_laws:
                bind(link.get("corpus_id"), lid)

    manifest_path = root / "corpus/manifest.json"
    if manifest_path.is_file():
        from corpus_manifest import load_corpus_manifest

        m_data = load_corpus_manifest(root)
        for bucket in ("corpora", "historical_editions"):
            for entry in m_data.get(bucket, []):
                cid = entry.get("id")
                title = (entry.get("title_zh") or "").strip()
                parent = entry.get("parent_law_id") or entry.get("historical_edition_of")
                matched_laws: set[str] = set()
                if title in law_by_title and law_by_title[title] in registered_laws:
                    matched_laws.add(law_by_title[title])
                if isinstance(cid, str) and cid.startswith("civil_code_") and entry.get("norm_level") == "nationalLaw":
                    if "cn_03_001" in registered_laws:
                        matched_laws.add("cn_03_001")
                if isinstance(parent, str) and parent in token_map:
                    matched_laws |= token_map[parent]
                for lid in matched_laws:
                    bind(cid, lid)
                    bind(title, lid)

    return token_map


def _parse_generated_symbol_laws(
    generated_modules: set[str],
    token_map: dict[str, set[str]],
    registered_laws: set[str],
    root: Path,
) -> dict[str, set[str]]:
    """Map individual `CnLaw.Generated.*` symbol names to their referenced registered law IDs.

    Never scans the whole generated file unconditionally into a caller's closure (#23 Item 3).
    """
    expanded = set(generated_modules)
    if "CnLaw.Generated.EditionHistory" in expanded:
        expanded.add("CnLaw.Generated.ValidityEvents")

    decl_re = re.compile(r"^\s*(?:private\s+)?(?:abbrev|def)\s+([A-Za-z_][A-Za-z0-9_]*)\b", re.MULTILINE)
    sym_direct: dict[str, set[str]] = {}
    sym_deps: dict[str, set[str]] = {}

    for mod in sorted(expanded):
        path = root.joinpath(*mod.split(".")).with_suffix(".lean")
        if not path.is_file():
            continue
        code, _ = _strip_lean_comments_keep_strings(path.read_text(encoding="utf-8"))
        matches = list(decl_re.finditer(code))
        for idx, match in enumerate(matches):
            sym = match.group(1)
            end = matches[idx + 1].start() if idx + 1 < len(matches) else len(code)
            chunk = code[match.start():end]
            laws: set[str] = set()
            for lid in LAW_ID_RE.findall(chunk):
                if lid in registered_laws:
                    laws.add(lid)
            for lit_match in STRING_LITERAL_RE.finditer(chunk):
                val = lit_match.group(1)
                if val in token_map:
                    laws |= token_map[val]
            sym_direct.setdefault(sym, set()).update(laws)
            refs = {tok for tok in IDENT_RE.findall(chunk) if tok != sym}
            sym_deps.setdefault(sym, set()).update(refs)

    all_syms = set(sym_direct)
    for sym in all_syms:
        sym_deps[sym] &= all_syms

    resolved: dict[str, set[str]] = {}
    for sym in all_syms:
        acc = set(sym_direct[sym])
        stack = list(sym_deps[sym])
        visited = {sym}
        while stack:
            dep = stack.pop()
            if dep in visited:
                continue
            visited.add(dep)
            acc |= sym_direct.get(dep, set())
            stack.extend(sym_deps.get(dep, set()) - visited)
        if acc:
            resolved[sym] = acc
    return resolved


_NON_LITERAL_REGISTERED_PATTERNS = (
    re.compile(r'LawIdentity\.registered\b(?!\s*")'),
    re.compile(r'(?:\blaw\s*:=|\bLawIdentity\s*:=|Provision\.mk|⟨)\s*(?:\(\s*)*\.registered\b(?!\s*")'),
    re.compile(r'(?<![\w.])\.registered\b(?!\s*")[^,⟩:=]*:\s*(?:\w+\.)*LawIdentity\b'),
    re.compile(r'\b(?:Reference|Version|Family)\.mk\b(?!\s*")'),
)
_DOT_REGISTERED_NON_LITERAL_RE = re.compile(r'(?<![\w.])\.registered\b(?!\s*")')
_LOCAL_REGISTERED_CTOR_RE = re.compile(r"(?:^\s*|\binductive\b[^\n]*)\|\s*registered\b", re.MULTILINE)
_LAW_SOURCE_CONTEXT_RE = re.compile(
    r"\b(?:LawIdentity|LawSource|Provision|SourceText|LegalModel|legal_model)\b"
)
# Both scanners have already replaced Lean comments with whitespace. Read
# names and selection lists across that whitespace, stopping before a local
# 'in' body or the next command. Use the same spans to exclude imported names
# from constructor uses.
_OPEN_CLAUSE_RE = re.compile(
    r"(?<![\w.])(?:open|export|namespace)\b"
    r"(?:\s+(?!(?:in|open|export|namespace|section|end|def|abbrev|theorem|lemma|example|"
    r"instance|inductive|structure|class|opaque|axiom|variable|private|protected|noncomputable)\b)"
    r"[\w']+(?:\.[\w']+)*|\s*\([^()]*\))*"
)
_OPEN_LAW_IDENTITY_RE = re.compile(r"(?<![\w.])(?:_root_\.)?(?:(?:CnLaw\.)?LawSource\.)?LawIdentity\b")
_OPEN_EDITION_RE = re.compile(r"(?<![\w.])(?:_root_\.)?(?:CnLaw\.)?Edition\b")
_RENAMING_RE = re.compile(r"\brenaming\b")
_BARE_REGISTERED_NON_LITERAL_RE = re.compile(r'(?<![\w.])registered\b(?!\s*")')
_BARE_MK_NON_LITERAL_RE = re.compile(r'(?<![\w.])mk\b(?!\s*")')
# Scan a declaration once, regardless of the expression that supplies the result.
# A type ascription may follow a constructor. Do not stop at a newline, local
# binding or semicolon, or associate constructors from neighboring declarations.
_DECL_PREFIX = r"[ \t]*(?:@\[[^\n\]]*\][ \t]*)*(?:(?:private|protected|noncomputable|unsafe|partial|public|meta)\s+)*"
_DECL_START_RE = re.compile(
    rf"(?m)^(?={_DECL_PREFIX}(?:def|abbrev|theorem|lemma|example|instance|inductive|structure|class|opaque|axiom)\b)"
)
_PROOF_DECL_RE = re.compile(_DECL_PREFIX + r"(?:theorem|lemma|example)\b")
_PROOF_INTRO_RE = re.compile(r":=\s*(by)\b")
_HAVE_PROOF_RE = re.compile(r"(?m)^[ \t]*have\b[^\n]*?:=\s*(by)\b")
# A member like Edition.Version.stateAt does not ascribe a constructor type.
_EDITION_TYPE = r"(?:Reference|NamedReference|Version|PinnedVersion|Family)(?![\w'.])"
_EDITION_TYPE_RE = re.compile(r"(?<![\w.])(?:_root_\.)?(?:CnLaw\.)?Edition\." + _EDITION_TYPE)
_BARE_EDITION_TYPE_RE = re.compile(r"(?<![\w.])" + _EDITION_TYPE)
_SOURCE_TYPE_RE = re.compile(
    r"(?<![\w.])(?:_root_\.)?(?:(?:CnLaw\.)?LawSource\.)?(?:LawIdentity|Provision|SourceText)"
    r"(?=\.mk\b|[^\w'.]|$)"
)
# Only ordinary proof bodies can ignore types confined to input binders.
# In values a binder can determine a call argument or another branch's type.
_INPUT_BINDER_RE = re.compile(
    r"\(\s*[\w']+\s*:\s*[\w.']+(?:\s+[\w.']+)*\s*\)"
    r"|\bfun\s+[\w']+\s*:\s*[\w.']+(?:\s+[\w.']+)*\s*=>"
)
_SOURCE_FIELD_RE = re.compile(r"(?<![\w.])(?:reading|source|supporting|provision|law)\s*:=")
_FIELD_BOUNDARY_RE = re.compile(r"[⟨({\[]|[⟩)}\]]|,|\n[ \t]*\w+[ \t]*:=")
_TYPE_ALIAS_RE = re.compile(
    r"\b(?:abbrev|def(?=\s+[\w.]+\s*:\s*Type\b))\s+([\w.]+)\s*(?::\s*Type\s*)?:=\s*([^\n;]+)"
)
_TYPE_NAME_RE = re.compile(r"[\w']+(?:\.[\w']+)*")
# Literal contents have been masked. An anonymous constructor needs a complete
# first field, whereas a .mk application takes one atomic argument.
_LITERAL_REF = r'⟨\s*""\s*,\s*(?:""|[\w.]+)\s*⟩'
_LITERAL_FIRST_FIELD = rf'\s*(?:""|{_LITERAL_REF})\s*,'
# Only the wrapper is skipped. Lookahead leaves the nested constructor in
# the stream and requires the whole first field, not a projection or prefix.
_DYNAMIC_ANON_RE = re.compile(rf'⟨(?!{_LITERAL_FIRST_FIELD})|(?<![\w.])\.mk\b(?!\s*(?:""|{_LITERAL_REF}))')
_WRAPPER_MK_RE = re.compile(rf'\b(?:NamedReference|PinnedVersion)\.mk\b(?!\s*{_LITERAL_REF})')
_LOCAL_REF_RE = re.compile(
    rf'\blet\s+(\w+)\s*:\s*(?:(?:CnLaw\.)?Edition\.)?Reference\s*:=\s*{_LITERAL_REF}[ \t]*(?=[;\n])'
)
_FAMILY_LIST_RE = re.compile(r"\b(?:registered|pinnedVersions)\s*:=\s*\[[^\[\]]*\]")
_FAMILY_ENTRY_RE = re.compile(r"(?:\[|,)\s*\(\s*\.?[\w.]+\s*,\s*(⟨)\s*((?:\w+\.)*\w+)\s*,")
# A tactic can construct the result anywhere in a term without a constructor
# token. Only accept transparent literal introductions and ordinary proof
# closers (e.g. the decidable invariants inside a Family record).
_OPAQUE_TACTIC_RE = re.compile(
    r"(?<![\w.'])by(?![\w'])"
    r"(?!\s+(?:decide|rfl)[ \t]*(?:[,)}⟩\n]|$))"
    rf'(?!\s+(?:exact|refine)\s+(?:\(\s*)*(?:⟨{_LITERAL_FIRST_FIELD}'
    r'|\{[^}]*\binstrument\s*:=\s*""\s*[,;}\n]|(?:[\w.]*\.)?mk\s+""))'
)
# An expected LawIdentity can be supplied by a surrounding Provision or
# SourceText. A tactic need not mention the constructor at all. Keep explicit
# literal introductions precise, including nested positional records.
_SOURCE_TACTIC_RE = re.compile(
    r"(?<![\w.'])by(?![\w'])"
    r"(?!\s+(?:decide|rfl)[ \t]*(?:[,)}⟩\n]|$))"
    r'(?!\s+(?:exact|refine)\s+[(⟨\s]*(?:[\w.]*\.)?registered\s*"")'
)
_EDITION_INSTRUMENT_CONTEXT_RE = re.compile(
    r"\b(?:Edition|Reference|Version|Family|legal_edition_family)\b"
)
# Lean permits field shorthand in brace literals, record updates and layout
# blocks. A bare field selects a variable, even when no ":=" occurs.
_INSTRUMENT_PUN_RE = re.compile(
    r"(?:[{,]|\bwith\b|\bwhere\b|\n)[ \t]*instrument[ \t]*(?=[,}\n]|$)"
)
_INSTRUMENT_CONTINUATION_RE = re.compile(r"\n\s*(?:[.+]|\|>)")
_INSTRUMENT_ASSIGN_RE = re.compile(r"\binstrument\s*:=\s*([^,;}\n]+)")
_EXACT_STRING_LITERAL_RE = re.compile(r'"(?:\\.|[^"\\\r\n])*"')


def _inline_source_tactic(decl: str) -> bool:
    """Scan inferred law fields, excluding adjacent proofs and the model's value."""
    end = 0
    for field in _SOURCE_FIELD_RE.finditer(decl):
        if field.start() < end:
            continue  # The enclosing source or support already includes this field.
        depth = 0
        end = len(decl)
        for token in _FIELD_BOUNDARY_RE.finditer(decl, field.end()):
            if token[0] in "⟨({[":
                depth += 1
            elif depth == 0:
                end = token.start()
                break
            elif token[0] in "⟩)}]":
                depth -= 1
        if _SOURCE_TACTIC_RE.search(decl, field.end(), end):
            return True
    return False


def _dynamic_source_constructor(
    code: str, opened: bool, generated: set[str] | None,
) -> bool:
    """Resolve local type aliases in declaration order and inspect constructor contexts."""
    def edition_type(text: str) -> bool:
        return bool(_EDITION_TYPE_RE.search(text) or (opened and _BARE_EDITION_TYPE_RE.search(text)))

    check_source = "by" in code and bool(_LAW_SOURCE_CONTEXT_RE.search(code) or "legal_source" in code)
    if not (check_source or edition_type(code)):
        return False
    edition_aliases: set[str] = set()
    source_aliases: set[str] = set()
    for alias in _TYPE_ALIAS_RE.finditer(code):
        name, target = alias.groups()
        targets = {token.rsplit(".", 1)[-1] for token in _TYPE_NAME_RE.findall(target)}
        if edition_type(target) or targets & edition_aliases:
            edition_aliases.add(name.rsplit(".", 1)[-1])
        if _SOURCE_TYPE_RE.search(target) or targets & source_aliases:
            source_aliases.add(name.rsplit(".", 1)[-1])
    for decl in _DECL_START_RE.split(code):
        names = set()
        if edition_aliases or source_aliases:
            names = {name.rsplit(".", 1)[-1] for name in _TYPE_NAME_RE.findall(decl)}
        if check_source and "by" in decl:
            context = decl
            if _PROOF_DECL_RE.match(decl) and not re.search(r"\bconstructor!", decl):
                # Keep the full context for tactic terms inside the statement
                # or proof. In particular, a lambda can infer an argument type.
                sites = {m.start() for m in _SOURCE_TACTIC_RE.finditer(decl)}
                sites.difference_update(m.start(1) for m in _HAVE_PROOF_RE.finditer(decl))
                if len(sites) == 1 and any(m.start(1) in sites for m in _PROOF_INTRO_RE.finditer(decl)):
                    context = _INPUT_BINDER_RE.sub(" ", decl)
            source_alias = source_aliases and any(
                name.rsplit(".", 1)[-1] in source_aliases for name in _TYPE_NAME_RE.findall(context)
            )
            if (_SOURCE_TYPE_RE.search(context) or source_alias) and _SOURCE_TACTIC_RE.search(decl):
                return True
            if (_LAW_SOURCE_CONTEXT_RE.search(decl) or "legal_source" in decl) and _inline_source_tactic(decl):
                return True
        if not (edition_type(decl) or names & edition_aliases):
            continue
        if _OPAQUE_TACTIC_RE.search(decl):
            return True
        # A family entry wraps a reference, not an instrument string. Restrict
        # this exception to the wrapper position in the two reference lists.
        # Never exempt a direct instrument because it shares a reference name.
        wrappers: set[int] = set()
        if "Family" in decl:
            local_refs = {m[1]: m.end() for m in _LOCAL_REF_RE.finditer(decl)}
            for field in _FAMILY_LIST_RE.finditer(decl):
                for entry in _FAMILY_ENTRY_RE.finditer(decl, field.start(), field.end()):
                    name = entry[2]
                    if ((generated and name.rsplit(".", 1)[-1] in generated)
                            or (name in local_refs and local_refs[name] <= field.start())):
                        wrappers.add(entry.start(1))
        if any(site.start() not in wrappers for site in _DYNAMIC_ANON_RE.finditer(decl)):
            return True
    return False


def has_non_literal_registration(
    code: str,
    known_generated_syms: set[str] | None = None,
) -> bool:
    """Shared fail-closed dynamic law-source detector for base text scans and HEAD closures.

    Returns ``True`` (forcing full registered-source / full-leaf fallback) whenever Lean code
    constructs a registered law identity or edition reference from a
    non-literal expression:
    - Qualified, anonymous, tactic, or dot-notation ``.registered`` without an immediate string
      literal (unless the module declares its own local ``| registered`` domain constructor AND
      contains no law-source types).
    - Opened/exported/namespaced ``LawIdentity`` constructors (e.g. ``open
      CnLaw.LawSource.LawIdentity (registered)`` followed by non-literal ``registered s`` or
      ``renaming``).
    - Explicit ``Edition.{Reference,Version,Family}`` record/``where``/update literals
      (``{ instrument := s, key := k }``) or anonymous/opened constructors with non-literal
      ``instrument`` (allowing only standalone string literals or
      ``<known_generated_sym>.instrument``).
    """
    # Preserve literal boundaries, but never scan examples embedded in strings.
    code = _EXACT_STRING_LITERAL_RE.sub('""', code)
    if any(pattern.search(code) for pattern in _NON_LITERAL_REGISTERED_PATTERNS):
        return True
    if _DOT_REGISTERED_NON_LITERAL_RE.search(code):
        if not _LOCAL_REGISTERED_CTOR_RE.search(code) or _LAW_SOURCE_CONTEXT_RE.search(code):
            return True
    clauses = [m[0] for m in _OPEN_CLAUSE_RE.finditer(code)]
    has_open_edition = any(_OPEN_EDITION_RE.search(c) for c in clauses)
    has_open_identity = any(_OPEN_LAW_IDENTITY_RE.search(c) for c in clauses)
    if has_open_edition or has_open_identity:
        opened_ref = False
        for clause in clauses:
            is_ref = _EDITION_TYPE_RE.search(clause) or (has_open_edition and _BARE_EDITION_TYPE_RE.search(clause))
            if is_ref:
                opened_ref = True
            if _RENAMING_RE.search(clause) and (is_ref or _OPEN_LAW_IDENTITY_RE.search(clause)):
                return True
        if has_open_identity or opened_ref:
            uses = _OPEN_CLAUSE_RE.sub(" ", code)
            if has_open_identity and _BARE_REGISTERED_NON_LITERAL_RE.search(uses):
                return True
            if opened_ref and _BARE_MK_NON_LITERAL_RE.search(uses):
                return True
    if _WRAPPER_MK_RE.search(code) or _dynamic_source_constructor(code, has_open_edition, known_generated_syms):
        return True
    if _EDITION_INSTRUMENT_CONTEXT_RE.search(code):
        if _INSTRUMENT_PUN_RE.search(code):
            return True
        for match in _INSTRUMENT_ASSIGN_RE.finditer(code):
            # A literal prefix on the first line need not be the whole value.
            if _INSTRUMENT_CONTINUATION_RE.match(code, match.end()):
                return True
            rhs = match.group(1).strip()
            if _EXACT_STRING_LITERAL_RE.fullmatch(rhs):
                continue
            if known_generated_syms is not None and rhs.endswith(".instrument"):
                base = rhs[:-len(".instrument")].rsplit(".", 1)[-1]
                if base in known_generated_syms:
                    continue
            return True
    return False


def _has_unresolved_dynamic_law_identity(
    code: str,
    known_generated_syms: set[str],
) -> bool:
    """Detect non-literal `LawIdentity.registered` / `Edition.Reference` / `Family.instrument`."""
    return has_non_literal_registration(code, known_generated_syms)


def referenced_laws_in_closure(
    modules: Iterable[str],
    sources: Iterable[dict] | Mapping[str, dict],
    *,
    root: Path = ROOT,
) -> set[str] | None:
    """Compute registered `law_id`s reachable in the transitive `CnLaw.*` closure of `modules`.

    Returns `None` (fail-closed fallback = load all registered sources) if a checked module file
    is missing or constructs a `LawIdentity.registered` / `Edition.Reference` / `Family.instrument`
    from a non-literal expression that static scanning cannot resolve.
    """
    source_list = list(sources.values()) if isinstance(sources, Mapping) else list(sources)
    registered_laws = {s["law"] for s in source_list if isinstance(s.get("law"), str)}
    if not registered_laws:
        return set()

    seed_modules = [m for m in modules if m]
    if not seed_modules:
        return set()

    token_map = _build_law_token_map(source_list, root)
    visited: set[str] = set()
    queue: list[str] = list(seed_modules)
    closure_texts: list[tuple[str, str, list[str]]] = []
    imported_generated: set[str] = set()

    for seed in seed_modules:
        if not all(LEAN_MODULE_PART.fullmatch(part) for part in seed.split(".")):
            return None
        if not root.joinpath(*seed.split(".")).with_suffix(".lean").is_file():
            return None

    while queue:
        mod = queue.pop()
        if mod in visited:
            continue
        if mod.startswith("CnLawNational."):
            continue
        if mod.startswith("CnLaw.Generated."):
            imported_generated.add(mod)
            continue
        if not mod.startswith("CnLaw."):
            continue
        visited.add(mod)
        path = root.joinpath(*mod.split(".")).with_suffix(".lean")
        if not path.is_file():
            continue
        raw_text = path.read_text(encoding="utf-8")
        code, literals = _strip_lean_comments_keep_strings(raw_text)
        closure_texts.append((mod, code, literals))
        for raw_imp in _UNSUPPORTED_IMPORT_LINE_RE.finditer(code):
            if not IMPORT_RE.match(raw_imp.group(0)):
                return None
        for imp_match in IMPORT_RE.finditer(code):
            imp = imp_match.group(1)
            if imp not in visited:
                queue.append(imp)

    generated_sym_laws = _parse_generated_symbol_laws(
        imported_generated,
        token_map,
        registered_laws,
        root,
    )
    known_all_generated_syms: set[str] = set()
    if imported_generated:
        for gen_mod in imported_generated | (
            {"CnLaw.Generated.ValidityEvents"} if "CnLaw.Generated.EditionHistory" in imported_generated else set()
        ):
            gen_path = root.joinpath(*gen_mod.split(".")).with_suffix(".lean")
            if gen_path.is_file():
                for m in re.finditer(
                    r"^\s*(?:private\s+)?(?:abbrev|def)\s+([A-Za-z_][A-Za-z0-9_]*)\b",
                    gen_path.read_text(encoding="utf-8"),
                    re.MULTILINE,
                ):
                    known_all_generated_syms.add(m.group(1))

    matched_laws: set[str] = set()
    for mod, code, literals in closure_texts:
        is_kernel = mod.startswith("CnLaw.Kernel.")
        if not is_kernel:
            if _has_unresolved_dynamic_law_identity(code, known_all_generated_syms):
                return None
        for lid in LAW_ID_RE.findall(code):
            if lid in registered_laws:
                matched_laws.add(lid)
        if is_kernel:
            continue
        for lit in literals:
            if lit in token_map:
                matched_laws |= token_map[lit]
            for lid in LAW_ID_RE.findall(lit):
                if lid in registered_laws:
                    matched_laws.add(lid)
        if generated_sym_laws:
            for ident in IDENT_RE.findall(code):
                if ident in generated_sym_laws:
                    matched_laws |= generated_sym_laws[ident]

    return matched_laws
