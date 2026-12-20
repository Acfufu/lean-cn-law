#!/usr/bin/env python3
"""Extract and validate the 635 statutory article texts shown by the theorem map.

The checked-in manifest is the offline launch gate: `validate_manifest` recomputes
every digest and cross-checks coverage records, skeleton metadata and the pinned
corpus commit without needing the multi-gigabyte mirror. Rebuilding the manifest
requires the pinned china-law mirror and uses the repository's statutory parser.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path, PurePosixPath
from typing import Any, Iterable

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from china_law_mirror import PINNED_COMMIT, verify_pinned_mirror  # noqa: E402
from parsers import (  # noqa: E402
    ARTICLE_LABEL_RE,
    parse_article_identity,
    parse_article_label,
    parse_china_law_dir,
)

SCHEMA = "theorem-map-article-texts/v1"
SNAPSHOT_SCHEMA = "theorem-map-coverage-snapshot/v1"
MANIFEST_REL = "results/theorem_map_article_texts.json"
SNAPSHOT_REL = "results/theorem_map_coverage_snapshot.json"
COVERAGE_REL = "data/semantic_coverage"
SKELETON_REL = "reports/national_300_skeleton_index.json"
SHA256_RE = re.compile(r"[0-9a-f]{64}")
COMMIT_RE = re.compile(r"[0-9a-f]{40}")
DATE_RE = re.compile(r"\d{4}-\d{2}-\d{2}")
ARTICLE_RE = re.compile(r"[0-9]+")
COVERAGE_ARTICLE_RE = re.compile(r"(?:[0-9]+(?:_[0-9]+)?|body)")
COVERAGE_FIELDS = ("law_id", "article", "module", "theorem")

TOP_KEYS = {
    "schema",
    "pinned_mirror_commit",
    "as_of_date",
    "coverage_sha256",
    "skeleton_sha256",
    "totals",
    "content_sha256",
    "articles",
}
SNAPSHOT_TOP_KEYS = {"schema", "coverage_sha256", "totals", "records"}
ENTRY_KEYS = {
    "law_id",
    "article",
    "law_title",
    "law_short",
    "department",
    "effective_date",
    "header",
    "source_file",
    "source_line",
    "source_sha256",
    "text_sha256",
    "paragraphs",
}
PARA_KEYS = {"no", "text", "items"}


class ManifestError(ValueError):
    """Raised when the checked-in article manifest fails a hard validation rule."""


def _sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _canonical_json(value: Any) -> str:
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def _load_json(path: Path) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise ManifestError(f"Cannot read JSON {path}: {exc}") from exc


def load_skeleton(root: Path = ROOT) -> dict[str, Any]:
    skeleton = _load_json(Path(root) / SKELETON_REL)
    if not isinstance(skeleton, dict) or not isinstance(skeleton.get("statutes"), list):
        raise ManifestError(f"{SKELETON_REL}: missing statutes list")
    return skeleton


def _record_sort_key(record: dict[str, str]) -> tuple[str, int, int, str, str, str]:
    article = record["article"]
    if ARTICLE_RE.fullmatch(article):
        return (record["law_id"], 0, int(article), article, record["theorem"], record["module"])
    return (record["law_id"], 1, 0, article, record["theorem"], record["module"])


def _normalize_coverage_record(record: dict[str, str]) -> dict[str, str]:
    return {field: record[field] for field in COVERAGE_FIELDS}


def _ensure_unique_theorems(records: list[dict[str, str]], *, source: str) -> None:
    seen_theorems: set[str] = set()
    for record in records:
        theorem = record["theorem"]
        if theorem in seen_theorems:
            raise ManifestError(f"{source}: duplicate theorem {theorem!r}")
        seen_theorems.add(theorem)


def _parse_coverage_records(
    data: Any,
    *,
    source: str,
    article_re: re.Pattern[str],
    require_unique_theorems: bool = False,
    exact_keys: bool = False,
) -> list[dict[str, str]]:
    if not isinstance(data, list):
        raise ManifestError(f"{source}: expected a list of coverage records")
    records: list[dict[str, str]] = []
    for index, record in enumerate(data):
        if not isinstance(record, dict):
            raise ManifestError(f"{source}[{index}]: record must be an object")
        if exact_keys and set(record) != set(COVERAGE_FIELDS):
            raise ManifestError(f"{source}[{index}]: unexpected record fields")
        for field in COVERAGE_FIELDS:
            value = record.get(field)
            if not isinstance(value, str) or not value.strip():
                raise ManifestError(f"{source}[{index}]: invalid {field}")
        if not article_re.fullmatch(record["article"]) or (
            article_re is ARTICLE_RE and int(record["article"]) < 1
        ):
            raise ManifestError(
                f"{source}[{index}]: invalid article key {record['article']!r}"
            )
        records.append(_normalize_coverage_record(record))
    if require_unique_theorems:
        _ensure_unique_theorems(records, source=source)
    return records


def load_coverage_records(root: Path = ROOT) -> list[dict[str, str]]:
    coverage_dir = Path(root) / COVERAGE_REL
    paths = sorted(coverage_dir.glob("*.json"))
    if not paths:
        raise ManifestError(f"{COVERAGE_REL}: no coverage shards found")
    records: list[dict[str, str]] = []
    for path in paths:
        data = _load_json(path)
        records.extend(
            _parse_coverage_records(
                data,
                source=path.relative_to(root).as_posix(),
                article_re=COVERAGE_ARTICLE_RE,
            )
        )
    _ensure_unique_theorems(records, source=COVERAGE_REL)
    if len({(r["law_id"], r["article"]) for r in records}) < 1:
        raise ManifestError(f"{COVERAGE_REL}: empty coverage")
    return records


def coverage_digest(records: Iterable[dict[str, str]]) -> str:
    """Digest the exact canonical coverage record list for a theorem-map snapshot."""
    ordered = sorted((_normalize_coverage_record(r) for r in records), key=_record_sort_key)
    return _sha256(_canonical_json(ordered).encode("utf-8"))


def validate_coverage_snapshot(
    snapshot: Any,
    *,
    source: str = SNAPSHOT_REL,
) -> list[dict[str, str]]:
    """Validate the checked-in coverage snapshot baseline fail-closed."""
    if not isinstance(snapshot, dict) or set(snapshot) != SNAPSHOT_TOP_KEYS:
        raise ManifestError(f"{source}: top-level fields do not match the v1 snapshot schema")
    if snapshot["schema"] != SNAPSHOT_SCHEMA:
        raise ManifestError(f"{source}: unsupported snapshot schema {snapshot['schema']!r}")
    records = _parse_coverage_records(
        snapshot["records"],
        source=source,
        article_re=ARTICLE_RE,
        require_unique_theorems=True,
        exact_keys=True,
    )
    if not records:
        raise ManifestError(f"{source}: snapshot has no coverage records")
    if records != sorted(records, key=_record_sort_key):
        raise ManifestError(f"{source}: snapshot records are not deterministically ordered")
    totals = snapshot["totals"]
    if not isinstance(totals, dict) or set(totals) != {"laws", "articles", "theorems"}:
        raise ManifestError(f"{source}: invalid snapshot totals fields")
    for field in ("laws", "articles", "theorems"):
        if not isinstance(totals[field], int) or isinstance(totals[field], bool):
            raise ManifestError(f"{source}: invalid snapshot total {field!r}")
    expected_totals = {
        "laws": len({r["law_id"] for r in records}),
        "articles": len({(r["law_id"], r["article"]) for r in records}),
        "theorems": len(records),
    }
    if totals != expected_totals:
        raise ManifestError(
            f"{source}: snapshot totals {totals!r} do not match computed {expected_totals!r}"
        )
    digest = snapshot["coverage_sha256"]
    if not isinstance(digest, str) or not SHA256_RE.fullmatch(digest):
        raise ManifestError(f"{source}: invalid coverage_sha256")
    if digest != coverage_digest(records):
        raise ManifestError(f"{source}: coverage_sha256 does not match snapshot records")
    return records


def load_coverage_snapshot(
    root: Path = ROOT,
    snapshot_path: Path | None = None,
) -> list[dict[str, str]]:
    path = Path(snapshot_path) if snapshot_path is not None else Path(root) / SNAPSHOT_REL
    return validate_coverage_snapshot(_load_json(path), source=SNAPSHOT_REL)


def build_coverage_snapshot(records: Iterable[dict[str, str]]) -> dict[str, Any]:
    ordered = sorted((_normalize_coverage_record(r) for r in records), key=_record_sort_key)
    snapshot = {
        "schema": SNAPSHOT_SCHEMA,
        "coverage_sha256": coverage_digest(ordered),
        "totals": {
            "laws": len({r["law_id"] for r in ordered}),
            "articles": len({(r["law_id"], r["article"]) for r in ordered}),
            "theorems": len(ordered),
        },
        "records": ordered,
    }
    validate_coverage_snapshot(snapshot)
    return snapshot


def _skeleton_metadata(statutes: dict[str, dict[str, Any]]) -> list[dict[str, Any]]:
    fields = (
        "law_id",
        "title_zh",
        "short_title",
        "department",
        "effective_date",
        "mirror_path",
        "article_count",
        "is_unnumbered_body",
    )
    return [
        {field: statutes[law_id].get(field) for field in fields}
        for law_id in sorted(statutes)
    ]


def skeleton_digest(skeleton: dict[str, Any]) -> str:
    statutes = _statutes_by_id(skeleton)
    return _sha256(_canonical_json(_skeleton_metadata(statutes)).encode("utf-8"))


def _statutes_by_id(skeleton: dict[str, Any]) -> dict[str, dict[str, Any]]:
    statutes: dict[str, dict[str, Any]] = {}
    for statute in skeleton["statutes"]:
        if not isinstance(statute, dict) or not isinstance(statute.get("law_id"), str):
            raise ManifestError(f"{SKELETON_REL}: invalid statute entry")
        if statute["law_id"] in statutes:
            raise ManifestError(f"{SKELETON_REL}: duplicate law_id {statute['law_id']}")
        statutes[statute["law_id"]] = statute
    return statutes


def _text_from_paragraphs(paragraphs: list[dict[str, Any]]) -> str:
    parts: list[str] = []
    for paragraph in paragraphs:
        parts.append(paragraph["text"])
        parts.extend(paragraph["items"])
    return "\n".join(parts)


# Two pinned editions print 款/项 in layouts the shared statutory parser reads as
# extra 款. The official structure is restored here, at extraction time, so the
# map's 款/项 numbers match the statute. The same split still reaches
# reports/national_300_skeleton_index.json through scripts/parsers.py; fixing the
# shared parser would ripple into the national skeleton and Lean generation.
EDITION_STRUCTURE_FIXES = {
    # 国歌法第4条：the 政协 sentence is printed on its own unnumbered line right
    # after item（一）, of which it is a continuation (9 items, one 款).
    ("cn_02_042", 4): "item-continuation",
    # 户口登记条例第18条：the two items are printed as “一、…/二、…” lines, which
    # parse as separate 款; officially it is one 款 with two 项.
    ("cn_04_001", 18): "cn-numeral-items",
}
CN_NUMERAL_ITEM_RE = re.compile(r"[一二三四五六七八九十百零]+、")


def _normalize_edition_structure(law_id: str, articles: list[Any]) -> None:
    for article in articles:
        mode = EDITION_STRUCTURE_FIXES.get((law_id, article.article_no))
        if mode is None:
            continue
        if len(article.paragraphs) < 2:
            raise ManifestError(
                f"{law_id}:{article.article_no}: edition layout changed; expected split 款"
            )
        first, rest = article.paragraphs[0], article.paragraphs[1:]
        if mode == "item-continuation":
            if not first.items or len(rest) != 1 or not rest[0].text:
                raise ManifestError(
                    f"{law_id}:{article.article_no}: edition layout changed; expected one continuation line"
                )
            first.items[0] += "\n" + rest[0].text
            first.items.extend(rest[0].items)
        else:
            for paragraph in rest:
                if paragraph.items or not CN_NUMERAL_ITEM_RE.match(paragraph.text):
                    raise ManifestError(
                        f"{law_id}:{article.article_no}: edition layout changed; expected 一、项 lines"
                    )
                first.items.append(paragraph.text)
        article.paragraphs = [first]


def _validate_source_file(source_file: Any, mirror_path: str) -> str:
    if not isinstance(source_file, str) or not source_file:
        raise ManifestError("article source_file must be a non-empty string")
    if "\\" in source_file or "\x00" in source_file or source_file.startswith("/"):
        raise ManifestError(f"unsafe source_file path {source_file!r}")
    path = PurePosixPath(source_file)
    if any(part in ("", ".", "..") for part in path.parts):
        raise ManifestError(f"unsafe source_file path {source_file!r}")
    if path.parent.as_posix() != mirror_path.rstrip("/"):
        raise ManifestError(
            f"source_file {source_file!r} is outside law mirror_path {mirror_path!r}"
        )
    if path.suffix != ".md" or not ARTICLE_LABEL_RE.fullmatch(path.stem):
        raise ManifestError(f"source_file {source_file!r} is not a statutory article markdown file")
    return path.as_posix()


def _validate_entry(
    entry: Any,
    statute: dict[str, Any],
    expected_article: str,
) -> None:
    if not isinstance(entry, dict) or set(entry) != ENTRY_KEYS:
        raise ManifestError(f"{statute['law_id']}:{expected_article}: unexpected entry fields")
    if entry["law_id"] != statute["law_id"] or entry["article"] != expected_article:
        raise ManifestError(f"entry key mismatch for {statute['law_id']}:{expected_article}")
    if not ARTICLE_RE.fullmatch(expected_article) or int(expected_article) < 1:
        raise ManifestError(f"{statute['law_id']}:{expected_article}: invalid article number")
    expected_meta = {
        "law_title": statute.get("title_zh"),
        "law_short": statute.get("short_title"),
        "department": statute.get("department"),
        "effective_date": statute.get("effective_date"),
    }
    for field, expected in expected_meta.items():
        if entry[field] != expected:
            raise ManifestError(
                f"{statute['law_id']}:{expected_article}: {field} does not match skeleton"
            )

    header = entry["header"]
    if not isinstance(header, str) or not header:
        raise ManifestError(f"{statute['law_id']}:{expected_article}: missing article header")
    try:
        header_no = parse_article_identity(header)
    except ValueError as exc:
        raise ManifestError(
            f"{statute['law_id']}:{expected_article}: invalid header {header!r}"
        ) from exc
    if str(header_no) != expected_article:
        raise ManifestError(
            f"{statute['law_id']}:{expected_article}: header {header!r} disagrees with article key"
        )

    source_file = _validate_source_file(entry["source_file"], statute["mirror_path"])
    if str(parse_article_label(PurePosixPath(source_file).stem)) != str(header_no):
        raise ManifestError(
            f"{statute['law_id']}:{expected_article}: filename label disagrees with header"
        )
    source_line = entry["source_line"]
    if not isinstance(source_line, int) or isinstance(source_line, bool) or source_line < 1:
        raise ManifestError(f"{statute['law_id']}:{expected_article}: invalid source_line")
    if not isinstance(entry["source_sha256"], str) or not SHA256_RE.fullmatch(entry["source_sha256"]):
        raise ManifestError(f"{statute['law_id']}:{expected_article}: invalid source_sha256")

    paragraphs = entry["paragraphs"]
    if not isinstance(paragraphs, list) or not paragraphs:
        raise ManifestError(f"{statute['law_id']}:{expected_article}: empty paragraphs")
    for index, paragraph in enumerate(paragraphs, 1):
        if not isinstance(paragraph, dict) or set(paragraph) != PARA_KEYS:
            raise ManifestError(
                f"{statute['law_id']}:{expected_article}: malformed paragraph {index}"
            )
        if paragraph["no"] != index or isinstance(paragraph["no"], bool):
            raise ManifestError(
                f"{statute['law_id']}:{expected_article}: non-sequential paragraph {index}"
            )
        text = paragraph["text"]
        if not isinstance(text, str) or not text.strip() or "\r" in text or "\x00" in text:
            raise ManifestError(f"{statute['law_id']}:{expected_article}: empty paragraph {index}")
        items = paragraph["items"]
        if not isinstance(items, list):
            raise ManifestError(f"{statute['law_id']}:{expected_article}: paragraph {index} items must be a list")
        for item in items:
            if not isinstance(item, str) or not item.strip() or "\r" in item or "\x00" in item:
                raise ManifestError(f"{statute['law_id']}:{expected_article}: invalid item in paragraph {index}")

    full_text = _text_from_paragraphs(paragraphs)
    if not full_text.strip():
        raise ManifestError(f"{statute['law_id']}:{expected_article}: empty statutory text")
    digest = _sha256(full_text.encode("utf-8"))
    if entry["text_sha256"] != digest or not SHA256_RE.fullmatch(entry["text_sha256"]):
        raise ManifestError(f"{statute['law_id']}:{expected_article}: text_sha256 mismatch")


def _content_digest(manifest: dict[str, Any]) -> str:
    body = {key: value for key, value in manifest.items() if key != "content_sha256"}
    return _sha256(_canonical_json(body).encode("utf-8"))


def validate_manifest(
    manifest: Any,
    root: Path = ROOT,
    *,
    expected_pinned_commit: str | None = None,
    snapshot_records: list[dict[str, str]] | None = None,
) -> dict[str, Any]:
    """Fail-closed offline validation of the article manifest."""
    if not isinstance(manifest, dict) or set(manifest) != TOP_KEYS:
        raise ManifestError("manifest top-level fields do not match the v1 schema")
    if manifest["schema"] != SCHEMA:
        raise ManifestError(f"unsupported manifest schema {manifest['schema']!r}")

    skeleton = load_skeleton(root)
    records = load_coverage_records(root)
    _ensure_unique_theorems(records, source=COVERAGE_REL)
    if snapshot_records is None:
        snapshot_records = load_coverage_snapshot(root)
    else:
        snapshot_records = _parse_coverage_records(
            snapshot_records,
            source=SNAPSHOT_REL,
            article_re=ARTICLE_RE,
            require_unique_theorems=True,
            exact_keys=True,
        )
        if not snapshot_records:
            raise ManifestError(f"{SNAPSHOT_REL}: snapshot has no coverage records")
    statutes = _statutes_by_id(skeleton)
    expected_commit = expected_pinned_commit or PINNED_COMMIT
    if not isinstance(expected_commit, str) or not COMMIT_RE.fullmatch(expected_commit):
        raise ManifestError("expected pinned commit must be a full git commit SHA")
    if skeleton.get("pinned_mirror_commit") != expected_commit:
        raise ManifestError("skeleton pinned_mirror_commit does not match the expected pinned commit")
    if manifest["pinned_mirror_commit"] != expected_commit:
        raise ManifestError("manifest pinned_mirror_commit does not match the expected pinned commit")
    if manifest["as_of_date"] != skeleton.get("as_of_date") or not DATE_RE.fullmatch(
        str(manifest["as_of_date"])
    ):
        raise ManifestError("manifest as_of_date does not match the skeleton")
    if manifest["skeleton_sha256"] != skeleton_digest(skeleton):
        raise ManifestError("skeleton_sha256 does not match the 300-statute skeleton")

    articles = manifest["articles"]
    if not isinstance(articles, list) or not articles:
        raise ManifestError("manifest has no article entries")
    if not isinstance(manifest["totals"], dict) or set(manifest["totals"]) != {
        "laws", "articles", "theorems", "paragraphs", "items"
    }:
        raise ManifestError("manifest totals fields are invalid")

    coverage_laws = {record["law_id"] for record in records}
    if not coverage_laws.issubset(statutes):
        missing_laws = sorted(coverage_laws - set(statutes))
        raise ManifestError(f"coverage law ids absent from skeleton: {missing_laws[:3]}")

    live_by_triple = {
        (record["law_id"], record["article"], record["theorem"]): record["module"]
        for record in records
    }
    missing_snapshot = sorted(
        (record["law_id"], record["article"], record["theorem"])
        for record in snapshot_records
        if (record["law_id"], record["article"], record["theorem"]) not in live_by_triple
    )
    if missing_snapshot:
        raise ManifestError(
            f"snapshot coverage records absent from data/semantic_coverage: {missing_snapshot[:3]}"
        )
    mismatched_snapshot = sorted(
        record["theorem"]
        for record in snapshot_records
        if live_by_triple[(record["law_id"], record["article"], record["theorem"])]
        != record["module"]
    )
    if mismatched_snapshot:
        raise ManifestError(
            f"snapshot coverage module differs in data/semantic_coverage: {mismatched_snapshot[:3]}"
        )

    snapshot_keys = {(record["law_id"], record["article"]) for record in snapshot_records}
    snapshot_laws = {record["law_id"] for record in snapshot_records}
    if manifest["coverage_sha256"] != coverage_digest(snapshot_records):
        raise ManifestError("coverage_sha256 does not match the coverage snapshot")

    seen: set[tuple[str, str]] = set()
    entry_laws: set[str] = set()
    paragraph_total = 0
    item_total = 0
    ordered_keys: list[tuple[str, int]] = []
    for entry in articles:
        if not isinstance(entry, dict) or set(entry) != ENTRY_KEYS:
            raise ManifestError("manifest article entry has unexpected fields")
        law_id = entry["law_id"]
        article = entry["article"]
        if not isinstance(law_id, str) or not isinstance(article, str):
            raise ManifestError("manifest article entry key types are invalid")
        if law_id not in statutes:
            raise ManifestError(f"manifest law_id absent from skeleton: {law_id!r}")
        if not ARTICLE_RE.fullmatch(article):
            raise ManifestError(f"{law_id}:{article}: article number must be numeric")
        key = (law_id, article)
        if key in seen:
            raise ManifestError(f"duplicate manifest entry {law_id}:{article}")
        seen.add(key)
        entry_laws.add(law_id)
        ordered_keys.append((law_id, int(article)))
        _validate_entry(entry, statutes[law_id], article)
        paragraph_total += len(entry["paragraphs"])
        item_total += sum(len(p["items"]) for p in entry["paragraphs"])

    if ordered_keys != sorted(ordered_keys):
        raise ManifestError("manifest articles are not deterministically ordered")
    if seen != snapshot_keys:
        missing = sorted(snapshot_keys - seen)[:3]
        extra = sorted(seen - snapshot_keys)[:3]
        raise ManifestError(
            f"manifest article keys must equal coverage snapshot keys (missing={missing}, extra={extra})"
        )
    if entry_laws != snapshot_laws:
        missing = sorted(snapshot_laws - entry_laws)
        extra = sorted(entry_laws - snapshot_laws)
        raise ManifestError(
            f"manifest law ids differ from coverage snapshot (missing={missing}, extra={extra})"
        )
    expected_totals = {
        "laws": len(entry_laws),
        "articles": len(seen),
        "theorems": len(snapshot_records),
        "paragraphs": paragraph_total,
        "items": item_total,
    }
    if manifest["totals"] != expected_totals:
        raise ManifestError(
            f"manifest totals {manifest['totals']!r} do not match computed {expected_totals!r}"
        )
    if manifest["content_sha256"] != _content_digest(manifest):
        raise ManifestError("manifest content_sha256 does not match its contents")
    return manifest


def _paragraph_payload(article: Any) -> list[dict[str, Any]]:
    return [
        {
            "no": paragraph.para_no,
            "text": paragraph.text,
            "items": list(paragraph.items),
        }
        for paragraph in article.paragraphs
    ]


def _extract_manifest_and_records(
    root: Path = ROOT,
    mirror: Path | None = None,
    *,
    expected_pinned_commit: str | None = None,
) -> tuple[dict[str, Any], list[dict[str, str]]]:
    """Extract all covered numeric statutory texts and snapshot records from the pinned mirror."""
    root = Path(root)
    mirror = Path(mirror) if mirror is not None else root / ".cache" / "china-law"
    skeleton = load_skeleton(root)
    records = [
        record
        for record in load_coverage_records(root)
        if ARTICLE_RE.fullmatch(record["article"])
    ]
    _ensure_unique_theorems(records, source=COVERAGE_REL)
    statutes = _statutes_by_id(skeleton)
    commit = expected_pinned_commit or PINNED_COMMIT
    if skeleton.get("pinned_mirror_commit") != commit:
        raise ManifestError("skeleton pinned_mirror_commit does not match the requested commit")

    coverage_keys = {(record["law_id"], record["article"]) for record in records}
    coverage_laws = {record["law_id"] for record in records}
    if not coverage_laws.issubset(statutes):
        raise ManifestError("coverage law ids absent from skeleton")
    mirror = mirror.resolve()
    if not mirror.is_dir():
        raise ManifestError(f"china-law mirror not found: {mirror}")
    scopes = sorted(
        {statutes[law_id]["mirror_path"].split("/")[0] for law_id in coverage_laws}
    )
    verify_pinned_mirror(mirror, scopes=tuple(scopes), commit=commit)

    articles: list[dict[str, Any]] = []
    for law_id in sorted(coverage_laws):
        statute = statutes[law_id]
        mirror_path = statute["mirror_path"]
        law_dir = mirror / mirror_path
        resolved_dir = law_dir.resolve()
        if not resolved_dir.is_relative_to(mirror) or not resolved_dir.is_dir():
            raise ManifestError(f"{law_id}: law directory missing or escapes mirror: {mirror_path}")
        if law_dir.is_symlink():
            raise ManifestError(f"{law_id}: law directory must not be a symlink")
        parsed = parse_china_law_dir(law_id, resolved_dir, rel_root=mirror)
        _normalize_edition_structure(law_id, parsed)
        by_article: dict[str, Any] = {}
        for article in parsed:
            key = str(article.article_no)
            if key in by_article:
                raise ManifestError(f"{law_id}: duplicate parsed article {key}")
            by_article[key] = article
        wanted = sorted(
            {record["article"] for record in records if record["law_id"] == law_id},
            key=int,
        )
        for wanted_article in wanted:
            if (law_id, wanted_article) not in coverage_keys:
                continue
            article = by_article.get(wanted_article)
            if article is None:
                raise ManifestError(f"{law_id}:{wanted_article}: article missing from pinned mirror")
            source_file = _validate_source_file(article.source_file, mirror_path)
            source_path = mirror / source_file
            if source_path.is_symlink() or not source_path.is_file():
                raise ManifestError(f"{law_id}:{wanted_article}: invalid source file {source_file}")
            if not source_path.resolve().is_relative_to(resolved_dir):
                raise ManifestError(f"{law_id}:{wanted_article}: source file escapes law directory")
            raw_bytes = source_path.read_bytes()
            paragraphs = _paragraph_payload(article)
            full_text = _text_from_paragraphs(paragraphs)
            entry = {
                "law_id": law_id,
                "article": wanted_article,
                "law_title": statute.get("title_zh"),
                "law_short": statute.get("short_title"),
                "department": statute.get("department"),
                "effective_date": statute.get("effective_date"),
                "header": article.header_raw,
                "source_file": source_file,
                "source_line": article.line_no,
                "source_sha256": _sha256(raw_bytes),
                "text_sha256": _sha256(full_text.encode("utf-8")),
                "paragraphs": paragraphs,
            }
            _validate_entry(entry, statute, wanted_article)
            articles.append(entry)

    articles.sort(key=lambda entry: (entry["law_id"], int(entry["article"])))
    manifest: dict[str, Any] = {
        "schema": SCHEMA,
        "pinned_mirror_commit": commit,
        "as_of_date": skeleton.get("as_of_date"),
        "coverage_sha256": coverage_digest(records),
        "skeleton_sha256": skeleton_digest(skeleton),
        "totals": {
            "laws": len({entry["law_id"] for entry in articles}),
            "articles": len(articles),
            "theorems": len(records),
            "paragraphs": sum(len(entry["paragraphs"]) for entry in articles),
            "items": sum(len(p["items"]) for entry in articles for p in entry["paragraphs"]),
        },
        "articles": articles,
    }
    manifest["content_sha256"] = _content_digest(manifest)
    validate_manifest(manifest, root, expected_pinned_commit=commit, snapshot_records=records)
    return manifest, records


def extract_manifest(
    root: Path = ROOT,
    mirror: Path | None = None,
    *,
    expected_pinned_commit: str | None = None,
) -> dict[str, Any]:
    """Extract all covered statutory texts from the pinned china-law mirror."""
    manifest, _records = _extract_manifest_and_records(
        root, mirror, expected_pinned_commit=expected_pinned_commit
    )
    return manifest


def load_validated_manifest(
    root: Path = ROOT,
    *,
    expected_pinned_commit: str | None = None,
) -> dict[str, Any]:
    manifest = _load_json(Path(root) / MANIFEST_REL)
    return validate_manifest(manifest, root, expected_pinned_commit=expected_pinned_commit)


def serialize_manifest(manifest: dict[str, Any]) -> str:
    return json.dumps(manifest, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def _same_path(left: Path, right: Path) -> bool:
    """Compare resolved paths before creation and recognize aliases of existing files."""
    if left == right:
        return True
    try:
        return left.samefile(right)
    except FileNotFoundError:
        return False


def _snapshot_for_write(manifest: Path, snapshot: Path | None) -> Path | None:
    if snapshot is None and _same_path(manifest, (ROOT / MANIFEST_REL).resolve()):
        snapshot = (ROOT / SNAPSHOT_REL).resolve()
    if snapshot is not None and _same_path(snapshot, manifest):
        raise ManifestError("manifest and coverage snapshot must use different paths")
    return snapshot


def _write_if_changed(path: Path, text: str) -> None:
    root = ROOT.resolve()
    path.parent.mkdir(parents=True, exist_ok=True)
    label = path.relative_to(root) if path.is_relative_to(root) else path
    if path.is_file() and path.read_text(encoding="utf-8") == text:
        print(f"Unchanged {label}")
    else:
        path.write_text(text, encoding="utf-8")
        print(f"Wrote {label}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Extract or validate theorem-map statutory texts")
    parser.add_argument(
        "--mirror",
        type=Path,
        default=ROOT / ".cache" / "china-law",
        help="Pinned lexifina/china-law mirror checkout",
    )
    parser.add_argument(
        "--manifest",
        type=Path,
        default=ROOT / MANIFEST_REL,
        help="Checked-in manifest path",
    )
    parser.add_argument(
        "--snapshot",
        type=Path,
        default=None,
        help="Checked-in coverage snapshot baseline path",
    )
    parser.add_argument("--write", action="store_true", help="Rebuild and write the manifest from the mirror")
    parser.add_argument("--check", action="store_true", help="Validate the manifest (and mirror extraction when present)")
    args = parser.parse_args(argv)
    if args.write and args.check:
        parser.error("choose either --write or --check")

    try:
        # Compare, create and open the same paths, including aliases such as tmp/../data.
        manifest_path = args.manifest.resolve()
        snapshot_path = args.snapshot.resolve() if args.snapshot is not None else None
        if args.write:
            snapshot_path = _snapshot_for_write(manifest_path, snapshot_path)
            manifest, records = _extract_manifest_and_records(ROOT, args.mirror)
            _write_if_changed(manifest_path, serialize_manifest(manifest))
            # On case-insensitive volumes, two new names can first become aliases on creation.
            snapshot_path = _snapshot_for_write(manifest_path, snapshot_path)
            if snapshot_path is not None:
                _write_if_changed(snapshot_path, serialize_manifest(build_coverage_snapshot(records)))
            totals = manifest["totals"]
            print(
                f"Validated {totals['articles']} articles / {totals['laws']} laws / "
                f"{totals['paragraphs']} paragraphs / {totals['items']} items "
                f"at {manifest['pinned_mirror_commit']}"
            )
            return 0

        if manifest_path.is_file():
            stored = manifest_path.read_text(encoding="utf-8")
            manifest = json.loads(stored)
        else:
            manifest = _load_json(manifest_path)
        if snapshot_path is not None:
            snapshot_records = load_coverage_snapshot(ROOT, snapshot_path)
            validate_manifest(manifest, ROOT, snapshot_records=snapshot_records)
        else:
            validate_manifest(manifest, ROOT)
        if args.mirror.is_dir():
            extracted = extract_manifest(ROOT, args.mirror)
            fresh_by_key = {
                (entry["law_id"], entry["article"]): entry
                for entry in extracted["articles"]
            }
            missing = sorted(
                {(entry["law_id"], entry["article"]) for entry in manifest["articles"]}
                - set(fresh_by_key)
            )
            if missing:
                raise ManifestError(
                    f"manifest articles absent from a fresh extraction of the pinned mirror: {missing[:3]}"
                )
            for entry in manifest["articles"]:
                key = (entry["law_id"], entry["article"])
                if entry != fresh_by_key[key]:
                    raise ManifestError(
                        f"{key[0]}:{key[1]}: manifest article differs from a fresh "
                        "extraction of the pinned mirror"
                    )
        totals = manifest["totals"]
        print(
            f"Manifest valid: {totals['articles']} articles / {totals['laws']} laws / "
            f"{totals['theorems']} theorems; pinned commit {manifest['pinned_mirror_commit']}"
        )
        return 0
    except (ManifestError, ValueError, OSError) as exc:
        print(f"theorem-map article validation failed: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
