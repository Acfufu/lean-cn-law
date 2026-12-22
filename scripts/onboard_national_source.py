"""Fail-closed onboarding of pinned national statute full texts into `corpus/national/`."""
from __future__ import annotations

import argparse
from collections.abc import Callable, Mapping, Sequence
import hashlib
from io import BytesIO
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import sys
import tempfile
import urllib.parse
import urllib.request

import corpus_checksums
import norm_verify_registrations
import parsers
import statute_catalog

ROOT = Path(__file__).resolve().parents[1]
COMMIT = statute_catalog.COMMIT
RAW_BASE_URL = f"https://raw.githubusercontent.com/lexifina/china-law/{COMMIT}"

_SEC_RE = re.compile(
    r'^def s_\w+ : Sec := ⟨"(?P<law>cn_\d+_\d+)#(?P<addr>art\d+(?:_\d+)?|body)", '
    r'"(?P=law)", \d+, \.inForce, \[(?P<paras>[^\]]*)\], \[[^\]]*\], '
    r'"(?P<mirror_file>[^"]+)", \d+, [^,]+, (?P<children>\[.*\])⟩\s*$',
    re.MULTILINE,
)
_PARA_ENTRY_RE = re.compile(r'\("(\d+)",\s*\.inForce\)')


def _json_bytes(payload: object) -> bytes:
    return (json.dumps(payload, ensure_ascii=False, indent=2) + "\n").encode("utf-8")


def _validate_lf_bytes(path: Path | str, data: bytes) -> None:
    try:
        decoded = data.decode("utf-8")
    except UnicodeDecodeError as exc:
        raise ValueError(f"{path}: content is not valid UTF-8") from exc
    if data.startswith(b"\xef\xbb\xbf"):
        raise ValueError(f"{path}: UTF-8 BOM is not permitted")
    if "\r" in decoded:
        raise ValueError(f"{path}: CRLF/CR line endings are not permitted; expected LF")


def _atomic_replace_raw_bytes(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path: Path | None = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="wb",
            dir=path.parent,
            prefix=f".{path.name}.",
            suffix=".tmp",
            delete=False,
        ) as fh:
            tmp_path = Path(fh.name)
            fh.write(data)
            fh.flush()
        os.replace(tmp_path, path)
        tmp_path = None
    finally:
        if tmp_path is not None and tmp_path.exists():
            try:
                tmp_path.unlink()
            except OSError:
                pass


def _write_lf_bytes(path: Path, data: bytes) -> None:
    _validate_lf_bytes(path, data)
    if path.exists() or path.is_symlink():
        mode = corpus_checksums._plain_mode(path, str(path))
        if not stat.S_ISREG(mode):
            raise ValueError(f"{path}: refusing to overwrite non-regular file")
    _atomic_replace_raw_bytes(path, data)


def skeleton_expectations(root: Path, meta: dict) -> dict[str, dict]:
    """Extract expected mirror file paths, paragraph counts, and `child_paths` from `CnLawNational/S`."""
    mod_base = root.joinpath(*meta["module"].split("."))
    lean_files = [mod_base.with_suffix(".lean")]
    if mod_base.is_dir():
        lean_files.extend(sorted(mod_base.glob("Part*.lean")))
    expectations: dict[str, dict] = {}
    for lean_file in lean_files:
        if not lean_file.is_file():
            raise ValueError(f"Missing skeleton file: {lean_file}")
        text = lean_file.read_text(encoding="utf-8")
        for match in _SEC_RE.finditer(text):
            if match["law"] != meta["law_id"]:
                continue
            addr = match["addr"]
            art_key = "body" if addr == "body" else addr.removeprefix("art")
            paras = _PARA_ENTRY_RE.findall(match["paras"])
            children = json.loads(match["children"])
            if art_key in expectations:
                raise ValueError(f"{meta['law_id']}: duplicate skeleton section {art_key}")
            expectations[art_key] = {
                "mirror_file": match["mirror_file"],
                "paragraph_count": len(paras),
                "child_paths": children,
            }
    if len(expectations) != meta["article_count"]:
        raise ValueError(
            f"{meta['law_id']}: skeleton section count {len(expectations)} "
            f"differs from index article_count {meta['article_count']}"
        )
    return expectations


def _read_from_git_mirror(mirror: Path, mirror_path: str, is_unnumbered: bool) -> dict[str, bytes]:
    """Read immutable blobs at pinned commit `8cfb75c...` from a local `china-law` Git repo."""
    git = ["git", "-C", str(mirror.resolve())]
    env = {**os.environ, "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1"}
    head = subprocess.check_output([*git, "rev-parse", "HEAD"], env=env).decode("ascii").strip()
    if head != COMMIT:
        raise ValueError(f"Expected china-law commit {COMMIT}, found {head}")

    if is_unnumbered:
        blob = subprocess.check_output([*git, "show", f"{COMMIT}:{mirror_path}"], env=env)
        return {Path(mirror_path).name: blob}

    tree = subprocess.check_output([*git, "ls-tree", "-z", f"{COMMIT}:{mirror_path}"], env=env)
    objects: dict[str, bytes] = {}
    for record in tree.rstrip(b"\x00").split(b"\x00") if tree else []:
        header, raw_name = record.split(b"\t", 1)
        mode, kind, oid = header.split()
        name = raw_name.decode("utf-8")
        if mode not in {b"100644", b"100755"} or kind != b"blob":
            raise ValueError(f"{mirror_path}: unsupported Git tree entry {name!r}")
        if name == "目录.md":
            continue
        if name != "README.md" and not statute_catalog.ARTICLE.fullmatch(name):
            raise ValueError(f"{mirror_path}: unexpected mirror member {name!r}")
        if name in objects:
            raise ValueError(f"{mirror_path}: duplicate mirror member {name!r}")
        objects[name] = oid

    stream = BytesIO(
        subprocess.check_output(
            [*git, "cat-file", "--batch"],
            input=b"".join(oid + b"\n" for oid in objects.values()),
            env=env,
        )
    )
    files: dict[str, bytes] = {}
    for name, oid in objects.items():
        header = stream.readline().split()
        if len(header) != 3 or header[:2] != [oid, b"blob"]:
            raise ValueError(f"{mirror_path}: missing Git blob for {name}")
        files[name] = stream.read(int(header[2]))
        if stream.read(1) != b"\n":
            raise ValueError(f"{mirror_path}: incomplete Git blob read for {name}")
    return dict(sorted(files.items()))


def _read_from_input_path(input_path: Path, is_unnumbered: bool) -> dict[str, bytes]:
    if is_unnumbered:
        if not input_path.is_file() or input_path.is_symlink():
            raise ValueError(f"Expected regular file for unnumbered decision: {input_path}")
        return {input_path.name: input_path.read_bytes()}
    if not input_path.is_dir() or input_path.is_symlink():
        raise ValueError(f"Expected directory of per-article Markdown files: {input_path}")
    files: dict[str, bytes] = {}
    for entry in sorted(input_path.iterdir(), key=lambda p: p.name):
        if entry.is_symlink() or not entry.is_file():
            raise ValueError(f"Unsupported non-regular file in input directory: {entry}")
        if entry.name == "目录.md":
            continue
        if entry.name != "README.md" and not statute_catalog.ARTICLE.fullmatch(entry.name):
            raise ValueError(f"Unexpected file in input directory: {entry.name}")
        files[entry.name] = entry.read_bytes()
    return files


def default_http_fetcher(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "lean-cn-law-onboard/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def _read_from_pinned_fetch(
    meta: dict,
    expectations: dict[str, dict],
    *,
    fetcher: Callable[[str], bytes] = default_http_fetcher,
    cache_dir: Path | None = None,
) -> dict[str, bytes]:
    """Fetch exact immutable blobs from `raw.githubusercontent.com/lexifina/china-law/<COMMIT>/...`."""
    rel_paths = sorted({row["mirror_file"] for row in expectations.values()})

    def fetch_one(rel_path: str, *, optional: bool = False) -> bytes | None:
        if cache_dir is not None:
            cached = cache_dir / rel_path
            if cached.is_file():
                return cached.read_bytes()
        quoted = "/".join(urllib.parse.quote(part, safe="") for part in rel_path.split("/"))
        url = f"{RAW_BASE_URL}/{quoted}"
        try:
            data = fetcher(url)
        except Exception:
            if optional:
                return None
            raise
        if cache_dir is not None:
            cached = cache_dir / rel_path
            cached.parent.mkdir(parents=True, exist_ok=True)
            cached.write_bytes(data)
        return data

    if meta.get("is_unnumbered_body", False):
        if len(rel_paths) != 1:
            raise ValueError(f"{meta['law_id']}: expected single decision mirror path, got {rel_paths}")
        data = fetch_one(rel_paths[0])
        assert data is not None
        return {Path(rel_paths[0]).name: data}

    files: dict[str, bytes] = {}
    readme_data = fetch_one(f"{meta['mirror_path']}/README.md", optional=True)
    if readme_data is not None:
        files["README.md"] = readme_data
    for rel_path in rel_paths:
        name = Path(rel_path).name
        data = fetch_one(rel_path)
        assert data is not None
        files[name] = data
    return dict(sorted(files.items()))


def _load_mirror_lock(root: Path) -> dict[str, dict]:
    mirror_file = root / "corpus/catalog/mirror_8cfb75c.json"
    lock_file = root / "corpus/catalog/sources.json"
    if not mirror_file.is_file():
        return {}
    raw = mirror_file.read_bytes()
    if lock_file.is_file():
        lock = json.loads(lock_file.read_text(encoding="utf-8"))
        expected_sha = lock.get("sha256", {}).get(mirror_file.name)
        if expected_sha and hashlib.sha256(raw).hexdigest() != expected_sha:
            raise ValueError("Snapshot checksum mismatch for corpus/catalog/mirror_8cfb75c.json")
    payload = json.loads(raw.decode("utf-8"))
    if payload.get("commit") != COMMIT:
        raise ValueError(f"Unexpected mirror_8cfb75c.json commit {payload.get('commit')!r}")
    return {row["path"]: row for row in payload.get("instruments", [])}


def verify_corpus_national_tree(root: Path = ROOT) -> int:
    """Verify every onboarded `corpus/national/<law_id>/source.json` (or `<law_id>.json`) fail-closed."""
    nat_dir = root / "corpus/national"
    if not nat_dir.exists():
        return 0
    mode = corpus_checksums._plain_mode(nat_dir, "corpus/national")
    if not stat.S_ISDIR(mode):
        raise ValueError("corpus/national must be a regular directory")

    statutes_by_id = norm_verify_registrations._load_national_statutes(root) or {}
    manifests: list[tuple[str, Path]] = []
    subdirs_with_top_json: set[str] = set()
    all_subdirs: list[Path] = []
    for entry in sorted(nat_dir.iterdir(), key=lambda p: p.name):
        rel = entry.relative_to(root).as_posix()
        entry_mode = corpus_checksums._plain_mode(entry, rel)
        if stat.S_ISREG(entry_mode) and entry.suffix == ".json":
            if not norm_verify_registrations.LAW_ID_RE.fullmatch(entry.stem):
                raise ValueError(f"Unexpected JSON filename in corpus/national: {entry.name}")
            manifests.append((entry.stem, entry))
            subdirs_with_top_json.add(entry.stem)
        elif stat.S_ISDIR(entry_mode):
            if not norm_verify_registrations.LAW_ID_RE.fullmatch(entry.name):
                raise ValueError(f"Unexpected directory name in corpus/national: {entry.name}")
            all_subdirs.append(entry)
        else:
            raise ValueError(f"Unexpected file in corpus/national: {rel}")

    for subdir in all_subdirs:
        law_id = subdir.name
        source_json = subdir / "source.json"
        if source_json.exists():
            sj_mode = corpus_checksums._plain_mode(source_json, source_json.relative_to(root).as_posix())
            if not stat.S_ISREG(sj_mode):
                raise ValueError(f"Expected regular file: {source_json}")
            if law_id in subdirs_with_top_json:
                raise ValueError(f"Duplicate manifest layout for {law_id} in corpus/national")
            manifests.append((law_id, source_json))
        elif law_id not in subdirs_with_top_json:
            raise ValueError(f"Orphan directory in corpus/national without source.json: {law_id}")

    for law_id, manifest_path in manifests:
        if law_id not in statutes_by_id:
            raise ValueError(f"{manifest_path}: unknown national catalog law {law_id}")
        meta = statutes_by_id[law_id]
        payload = json.loads(manifest_path.read_text(encoding="utf-8"))
        rows = norm_verify_registrations._extract_dedicated_manifest_rows(payload, manifest_path)
        if not isinstance(rows, list) or not rows:
            raise ValueError(f"{manifest_path}: expected non-empty JSON list or {{'sources': [...]}}")
        if manifest_path.name == "source.json":
            allowed_siblings = {"source.json"} | {Path(r["file"]).parts[0] for r in rows if isinstance(r, dict) and "file" in r}
            for child in sorted(manifest_path.parent.iterdir(), key=lambda p: p.name):
                corpus_checksums._plain_mode(child, child.relative_to(root).as_posix())
                if child.name not in allowed_siblings:
                    raise ValueError(f"Unexpected unpinned entry in corpus/national/{law_id}: {child.name}")
        for row in rows:
            synth_source = {
                "law": law_id,
                "edition": row["edition"],
                "effective": row.get("effective", meta["effective_date"]),
                "sha256": meta["sha256"],
                "complete_text": {
                    "manifest": manifest_path.relative_to(root).as_posix(),
                    "file": row["file"],
                },
            }
            articles = norm_verify_registrations.complete_source_articles(synth_source, root=root)
            expectations = skeleton_expectations(root, meta)
            for art in articles:
                key = norm_verify_registrations._article_skeleton_key(art.article_no)
                exp = expectations.get(key)
                if exp is None:
                    raise ValueError(f"{law_id}: unexpected article {key}")
                if len(art.paragraphs) != exp["paragraph_count"]:
                    raise ValueError(
                        f"{law_id}#{key}: paragraph count {len(art.paragraphs)} != {exp['paragraph_count']}"
                    )
                if parsers.child_paths(art) != exp["child_paths"]:
                    raise ValueError(
                        f"{law_id}#{key}: child_paths {parsers.child_paths(art)} != {exp['child_paths']}"
                    )
    return len(manifests)


def _derive_pinned_onboarding_edition(
    law_id: str,
    meta: dict,
    existing_sources: list[dict],
    root: Path,
    editions_map: dict[str, str] | None = None,
) -> str:
    """Resolve `edition` strictly from explicit map or pinned repository anchors — never `effective_date`."""
    if editions_map and law_id in editions_map:
        return norm_verify_registrations._require_iso_date(editions_map[law_id], "edition", law_id)

    existing_editions = {s["edition"] for s in existing_sources if isinstance(s.get("edition"), str)}
    if len(existing_editions) == 1:
        return norm_verify_registrations._require_iso_date(next(iter(existing_editions)), "edition", law_id)

    cat_sources = root / "corpus/catalog/sources.json"
    linked_corpus_ids: set[str] = set()
    if cat_sources.is_file():
        cat_data = json.loads(cat_sources.read_text(encoding="utf-8"))
        cp_editions = {
            row.get("edition")
            for row in cat_data.get("commencement_provisions", [])
            if isinstance(row, dict) and row.get("law_id") == law_id and isinstance(row.get("edition"), str)
        }
        if len(cp_editions) == 1:
            return norm_verify_registrations._require_iso_date(next(iter(cp_editions)), "edition", law_id)
        for link in cat_data.get("law_identity_links", []):
            if (link.get("national_law_id") or link.get("law_id")) == law_id and isinstance(link.get("corpus_id"), str):
                linked_corpus_ids.add(link["corpus_id"])

    m_path = root / "corpus/manifest.json"
    if m_path.is_file():
        m_data = json.loads(m_path.read_text(encoding="utf-8"))
        m_editions: set[str] = set()
        for entry in m_data.get("corpora", []):
            if entry.get("norm_level") != "nationalLaw":
                continue
            if (
                entry.get("id") in linked_corpus_ids
                or (
                    entry.get("title_zh") == meta.get("title_zh")
                    and entry.get("effective_date") == meta.get("effective_date")
                )
            ):
                ed = entry.get("amended_date") or entry.get("enacted_date")
                if isinstance(ed, str):
                    m_editions.add(ed)
        if len(m_editions) == 1:
            return norm_verify_registrations._require_iso_date(next(iter(m_editions)), "edition", law_id)

    ve_path = root / "CnLaw/Generated/ValidityEvents.lean"
    if ve_path.is_file():
        ve_text = ve_path.read_text(encoding="utf-8")
        ve_editions = {
            e.replace("_", "-")
            for e in re.findall(rf"\bdef\s+edition_{re.escape(law_id)}_(\d{{4}}_\d{{2}}_\d{{2}})\b", ve_text)
        }
        ve_editions.update(
            re.findall(
                rf'id\s*:=\s*"{re.escape(law_id)}"[^\n}}]*?\benactedDate\s*:=\s*"(\d{{4}}-\d{{2}}-\d{{2}})"',
                ve_text,
            )
        )
        if len(ve_editions) == 1:
            return norm_verify_registrations._require_iso_date(next(iter(ve_editions)), "edition", law_id)

    raise ValueError(
        f"{law_id}: explicit --edition YYYY-MM-DD (or --editions-json) is required; "
        "edition is never inferred from effective_date"
    )


def _inspect_target_law_dir(
    resolved_root: Path,
    law_id: str,
    *,
    is_unnumbered: bool,
    verify_existing_digests: bool = False,
) -> tuple[bool, bool, set[Path], dict[Path, bytes], list[dict] | None]:
    """Verify existing `corpus/national/<law_id>` owns every on-disk file via `source.json` before writing.

    When ``verify_existing_digests`` is True and ``source.json`` already exists, also verify that
    every file pinned by the existing manifest is present on disk with matching SHA-256 digest so
    pre-existing local edits are never silently clobbered without ``--force``.
    """
    nat_dir = resolved_root / "corpus/national"
    nat_dir_existed = False
    if nat_dir.exists() or nat_dir.is_symlink():
        nat_mode = corpus_checksums._plain_mode(nat_dir, "corpus/national")
        if not stat.S_ISDIR(nat_mode):
            raise ValueError("corpus/national must be a regular directory")
        nat_dir_existed = True
        top_json = nat_dir / f"{law_id}.json"
        if top_json.exists() or top_json.is_symlink():
            raise ValueError(f"Duplicate manifest layout for {law_id} in corpus/national: {top_json.name}")

    law_dir = nat_dir / law_id
    if not (law_dir.exists() or law_dir.is_symlink()):
        return nat_dir_existed, False, set(), {}, None

    law_mode = corpus_checksums._plain_mode(law_dir, f"corpus/national/{law_id}")
    if not stat.S_ISDIR(law_mode):
        raise ValueError(f"Expected regular directory: corpus/national/{law_id}")

    manifest_path = law_dir / "source.json"
    replaceable_files: set[Path] = set()
    allowed_subdirs: set[Path] = set()
    expected_digests: dict[Path, str] = {}
    existing_manifest_rows: list[dict] | None = None
    if manifest_path.exists() or manifest_path.is_symlink():
        mj_mode = corpus_checksums._plain_mode(manifest_path, f"corpus/national/{law_id}/source.json")
        if not stat.S_ISREG(mj_mode):
            raise ValueError(f"Expected regular file: {manifest_path}")
        payload = json.loads(
            manifest_path.read_text(encoding="utf-8"),
            object_pairs_hook=norm_verify_registrations._unique_json_object,
        )
        rows = norm_verify_registrations._extract_dedicated_manifest_rows(payload, manifest_path)
        if not isinstance(rows, list) or not rows:
            raise ValueError(f"{manifest_path}: expected non-empty JSON list or {{'sources': [...]}}")
        existing_manifest_rows = rows
        replaceable_files.add(Path("source.json"))
        for row in rows:
            if not isinstance(row, dict):
                raise ValueError(f"{manifest_path}: manifest entry must be a JSON object")
            if row.get("law_id") != law_id:
                raise ValueError(f"{manifest_path}: row law_id {row.get('law_id')!r} != {law_id!r}")
            rel_posix = corpus_checksums._relative_path(row.get("file"), f"{manifest_path}/file")
            fmt = row.get("format", "single_md")
            if fmt == "per_article_dir":
                pins = row.get("files_sha256")
                if not isinstance(pins, dict) or not pins:
                    raise ValueError(f"{manifest_path}: per_article_dir requires non-empty files_sha256")
                cur = Path()
                for part in rel_posix.parts:
                    cur = cur / part
                    allowed_subdirs.add(cur)
                for member_name, digest in pins.items():
                    member_posix = corpus_checksums._relative_path(
                        member_name, f"{manifest_path}/files_sha256"
                    )
                    norm_verify_registrations._require_sha256(digest, "files_sha256", str(manifest_path))
                    full_rel = Path(*rel_posix.parts, *member_posix.parts)
                    parent = full_rel.parent
                    while parent != Path("."):
                        allowed_subdirs.add(parent)
                        parent = parent.parent
                    replaceable_files.add(full_rel)
                    expected_digests[full_rel] = digest
            elif fmt == "single_md":
                full_rel = Path(*rel_posix.parts)
                parent = full_rel.parent
                while parent != Path("."):
                    allowed_subdirs.add(parent)
                    parent = parent.parent
                replaceable_files.add(full_rel)
                if verify_existing_digests:
                    body_digest = norm_verify_registrations._require_sha256(
                        row.get("body_sha256"), "body_sha256", str(manifest_path)
                    )
                    expected_digests[full_rel] = body_digest
            else:
                raise ValueError(f"{manifest_path}: unsupported complete_text format {fmt!r}")
    elif not is_unnumbered:
        # Allow a pre-created empty `articles/` directory on initial onboarding, while
        # keeping `replaceable_files` strictly empty so any file inside is rejected.
        allowed_subdirs.add(Path("articles"))

    existing_subdirs: set[Path] = set()
    prior_law_files: dict[Path, bytes] = {}
    pending = [law_dir]
    while pending:
        current_dir = pending.pop()
        for entry in sorted(current_dir.iterdir(), key=lambda p: p.name):
            rel_root = entry.relative_to(resolved_root).as_posix()
            entry_mode = corpus_checksums._plain_mode(entry, rel_root)
            rel_law = entry.relative_to(law_dir)
            if stat.S_ISDIR(entry_mode):
                if rel_law not in allowed_subdirs:
                    raise ValueError(
                        f"Refusing to onboard {law_id}: unexpected directory {rel_root}"
                    )
                existing_subdirs.add(rel_law)
                pending.append(entry)
            elif stat.S_ISREG(entry_mode):
                if rel_law not in replaceable_files:
                    raise ValueError(
                        f"Refusing to onboard {law_id}: unregistered file {rel_root} "
                        "is outside replaceable manifest set"
                    )
                prior_law_files[rel_law] = entry.read_bytes()
            else:
                raise ValueError(f"Unsupported corpus file type: {rel_root}")

    if verify_existing_digests and existing_manifest_rows is not None:
        for rel_law, expected_sha in sorted(expected_digests.items()):
            rel_display = (Path("corpus/national") / law_id / rel_law).as_posix()
            if rel_law not in prior_law_files:
                raise ValueError(
                    f"Refusing to onboard {law_id} without --force: existing manifest entry "
                    f"{rel_display} is missing on disk"
                )
            actual_sha = hashlib.sha256(prior_law_files[rel_law]).hexdigest()
            if actual_sha != expected_sha:
                raise ValueError(
                    f"Refusing to overwrite locally modified corpus file {rel_display} without --force "
                    f"(existing source.json sha256={expected_sha}, on-disk sha256={actual_sha})"
                )

    return nat_dir_existed, True, existing_subdirs, prior_law_files, existing_manifest_rows


def _prepare_registry_write(
    *,
    resolved_root: Path,
    reg_path: Path,
    law_id: str,
    resolved_edition: str,
    meta: dict,
    complete_ref: dict[str, str],
    force: bool,
) -> tuple[Path, bytes, bytes | None]:
    base_reg_rel = Path("scripts/norm_verify_registrations.json")
    reg_mode = corpus_checksums._plain_mode(reg_path, base_reg_rel.as_posix())
    if not stat.S_ISREG(reg_mode):
        raise ValueError(f"Expected regular registration file: {base_reg_rel.as_posix()}")
    raw_base_reg = reg_path.read_bytes()
    base_regs = json.loads(
        raw_base_reg.decode("utf-8"),
        object_pairs_hook=norm_verify_registrations._unique_json_object,
    )
    in_base = [row for row in base_regs["sources"] if row["law"] == law_id]
    if in_base:
        matched = [row for row in in_base if row["edition"] == resolved_edition]
        if matched:
            for row in matched:
                row["complete_text"] = complete_ref
        elif force and len(in_base) == 1:
            in_base[0]["edition"] = resolved_edition
            in_base[0]["effective"] = meta["effective_date"]
            in_base[0]["sha256"] = meta["sha256"]
            in_base[0]["complete_text"] = complete_ref
        else:
            raise ValueError(
                f"{law_id}: edition {resolved_edition} does not match existing base registration(s) "
                f"{[r.get('edition') for r in in_base]}"
            )
        return base_reg_rel, _json_bytes(base_regs), raw_base_reg

    shard_rel = Path(f"scripts/norm_verify_registrations/{law_id}.json")
    shard_path = resolved_root / shard_rel
    prior_shard_bytes: bytes | None = None
    if shard_path.exists() or shard_path.is_symlink():
        shard_mode = corpus_checksums._plain_mode(shard_path, shard_rel.as_posix())
        if not stat.S_ISREG(shard_mode):
            raise ValueError(f"Expected regular registration shard file: {shard_rel.as_posix()}")
        prior_shard_bytes = shard_path.read_bytes()
        existing_shard = json.loads(
            prior_shard_bytes.decode("utf-8"),
            object_pairs_hook=norm_verify_registrations._unique_json_object,
        )
        if not isinstance(existing_shard, dict):
            raise ValueError(f"{shard_rel.as_posix()}: registration shard must be a JSON object")
        shard_payload = dict(existing_shard)
        if "effective" in shard_payload:
            shard_payload["effective"] = meta["effective_date"]
        if "sha256" in shard_payload:
            shard_payload["sha256"] = meta["sha256"]
        shard_payload["law"] = law_id
        shard_payload["edition"] = resolved_edition
        shard_payload["complete_text"] = complete_ref
    else:
        shard_payload = {
            "law": law_id,
            "edition": resolved_edition,
            "complete_text": complete_ref,
        }
    return shard_rel, _json_bytes(shard_payload), prior_shard_bytes


def _stage_and_verify_onboarding(
    *,
    resolved_root: Path,
    law_id: str,
    resolved_edition: str,
    meta: dict,
    files_to_write: dict[Path, bytes],
    new_manifest_bytes: bytes,
    reg_target_rel: Path,
    new_reg_bytes: bytes,
    expected_article_count: int,
) -> None:
    """Stage new corpus files, `source.json`, and registry update in a temporary dir and reload-verify."""
    for rel_out, payload_bytes in sorted(files_to_write.items()):
        _validate_lf_bytes(rel_out, payload_bytes)
    _validate_lf_bytes(f"corpus/national/{law_id}/source.json", new_manifest_bytes)
    _validate_lf_bytes(reg_target_rel, new_reg_bytes)

    with tempfile.TemporaryDirectory() as tmp_stage:
        stage_root = Path(tmp_stage) / "repo"
        for rel_out, payload_bytes in sorted(files_to_write.items()):
            _atomic_replace_raw_bytes(stage_root / rel_out, payload_bytes)
        _atomic_replace_raw_bytes(
            stage_root / f"corpus/national/{law_id}/source.json",
            new_manifest_bytes,
        )

        index_rel = Path("reports/national_300_skeleton_index.json")
        _atomic_replace_raw_bytes(
            stage_root / index_rel,
            (resolved_root / index_rel).read_bytes(),
        )
        mod_base_rel = Path(*meta["module"].split("."))
        s_files = [mod_base_rel.with_suffix(".lean")]
        if (resolved_root / mod_base_rel).is_dir():
            s_files.extend(
                p.relative_to(resolved_root)
                for p in sorted((resolved_root / mod_base_rel).glob("Part*.lean"))
            )
        for sf in s_files:
            _atomic_replace_raw_bytes(stage_root / sf, (resolved_root / sf).read_bytes())
        dept = meta["department_en"]
        serial_mod = meta["module"].rsplit(".", 1)[1]
        nf = Path("CnLawNational", "N", dept, f"{serial_mod}.lean")
        if (resolved_root / nf).is_file():
            _atomic_replace_raw_bytes(stage_root / nf, (resolved_root / nf).read_bytes())

        base_reg_rel = Path("scripts/norm_verify_registrations.json")
        _atomic_replace_raw_bytes(
            stage_root / base_reg_rel,
            (resolved_root / base_reg_rel).read_bytes(),
        )
        live_shards_dir = resolved_root / "scripts/norm_verify_registrations"
        if live_shards_dir.exists() or live_shards_dir.is_symlink():
            shards_mode = corpus_checksums._plain_mode(
                live_shards_dir, "scripts/norm_verify_registrations"
            )
            if not stat.S_ISDIR(shards_mode):
                raise ValueError("scripts/norm_verify_registrations must be a regular directory")
            for entry in sorted(live_shards_dir.iterdir(), key=lambda p: p.name):
                em = corpus_checksums._plain_mode(
                    entry, f"scripts/norm_verify_registrations/{entry.name}"
                )
                if not stat.S_ISREG(em) or entry.suffix != ".json":
                    raise ValueError(
                        f"scripts/norm_verify_registrations/{entry.name}: "
                        "only regular *.json shard files are permitted"
                    )
                _atomic_replace_raw_bytes(
                    stage_root / "scripts/norm_verify_registrations" / entry.name,
                    entry.read_bytes(),
                )
        _atomic_replace_raw_bytes(stage_root / reg_target_rel, new_reg_bytes)

        if verify_corpus_national_tree(stage_root) != 1:
            raise ValueError(f"{law_id}: staged corpus verification count mismatch")
        staged_regs = norm_verify_registrations.load_registrations(
            stage_root / base_reg_rel,
            root=resolved_root,
        )
        staged_src = next(
            (s for s in staged_regs["sources"] if (s["law"], s["edition"]) == (law_id, resolved_edition)),
            None,
        )
        if staged_src is None:
            raise ValueError(
                f"{law_id}: staged registration reload missing ({law_id}, {resolved_edition})"
            )
        staged_articles = norm_verify_registrations.complete_source_articles(
            staged_src,
            root=stage_root,
        )
        if len(staged_articles) != expected_article_count:
            raise ValueError(f"{law_id}: staged verification article count mismatch")


class OnboardingRollbackConflictError(RuntimeError, ValueError):
    """Raised when concurrent external filesystem changes conflict with onboarding or rollback."""


def _rel_display(path: Path, resolved_root: Path) -> str:
    try:
        return path.relative_to(resolved_root).as_posix()
    except ValueError:
        return path.as_posix()


def _has_reparse_attribute(path: Path) -> bool:
    try:
        info = path.lstat()
    except OSError:
        return False
    return bool(getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT)


class _OnboardingJournal:
    """Exact record of filesystem mutations performed by a single `onboard_statute` run."""

    def __init__(self) -> None:
        self.created_files: dict[Path, bytes] = {}
        self.overwritten_files: dict[Path, tuple[bytes, bytes]] = {}
        self.deleted_files: dict[Path, bytes] = {}
        self.created_dirs: list[Path] = []
        self.removed_dirs: list[Path] = []


def _mkdir_parents_tracked(
    parent_dir: Path,
    *,
    stop_at: Path,
    journal: _OnboardingJournal,
) -> None:
    ancestors: list[Path] = []
    cur = parent_dir
    while cur != stop_at and cur.is_relative_to(stop_at):
        ancestors.append(cur)
        cur = cur.parent
    for dpath in reversed(ancestors):
        if dpath.is_symlink() or _has_reparse_attribute(dpath):
            raise ValueError(f"Links and reparse points are not allowed in corpus paths: {dpath}")
        if dpath.exists():
            if not dpath.is_dir():
                raise ValueError(f"Expected directory path, found non-directory: {dpath}")
            continue
        try:
            dpath.mkdir(parents=False, exist_ok=False)
        except FileExistsError:
            if dpath.is_symlink() or _has_reparse_attribute(dpath) or not dpath.is_dir():
                raise ValueError(f"Concurrent non-directory created at: {dpath}") from None
        else:
            journal.created_dirs.append(dpath)


def _commit_tracked_write(
    target: Path,
    data: bytes,
    *,
    prior_bytes: bytes | None,
    resolved_root: Path,
    journal: _OnboardingJournal,
) -> None:
    rel = _rel_display(target, resolved_root)
    if prior_bytes is None:
        if target.is_symlink() or _has_reparse_attribute(target) or target.exists():
            raise OnboardingRollbackConflictError(
                f"{rel}: refusing to overwrite entry created concurrently after preflight inspection"
            )
    else:
        if (
            target.is_symlink()
            or _has_reparse_attribute(target)
            or not target.is_file()
            or target.read_bytes() != prior_bytes
        ):
            raise OnboardingRollbackConflictError(
                f"{rel}: refusing to overwrite file modified concurrently after preflight inspection"
            )
    _mkdir_parents_tracked(target.parent, stop_at=resolved_root, journal=journal)
    _write_lf_bytes(target, data)
    if prior_bytes is None:
        journal.created_files[target] = data
    else:
        journal.overwritten_files[target] = (prior_bytes, data)


def _commit_tracked_unlink(
    target: Path,
    *,
    prior_bytes: bytes,
    resolved_root: Path,
    journal: _OnboardingJournal,
) -> None:
    rel = _rel_display(target, resolved_root)
    if (
        target.is_symlink()
        or _has_reparse_attribute(target)
        or not target.is_file()
        or target.read_bytes() != prior_bytes
    ):
        raise OnboardingRollbackConflictError(
            f"{rel}: refusing to delete file modified concurrently after preflight inspection"
        )
    target.unlink()
    journal.deleted_files[target] = prior_bytes


def _rollback_onboarding_state(
    *,
    resolved_root: Path,
    created_files: Mapping[Path, bytes],
    overwritten_files: Mapping[Path, tuple[bytes, bytes]] | None = None,
    deleted_files: Mapping[Path, bytes] | None = None,
    created_dirs: Sequence[Path] = (),
    removed_dirs: Sequence[Path] = (),
) -> list[str]:
    """Undo only mutations performed by this run whose on-disk bytes still match our writes.

    Never scans directories to delete unknown files. Any pre-existing or post-preflight
    external file, or any tracked path concurrently modified by another process after our
    write, is strictly preserved on disk and reported in the returned conflict list.
    """
    overwritten_map = dict(overwritten_files or {})
    deleted_map = dict(deleted_files or {})
    conflicts: list[str] = []

    for target, written_bytes in sorted(created_files.items()):
        rel = _rel_display(target, resolved_root)
        if target.is_symlink() or _has_reparse_attribute(target):
            conflicts.append(
                f"{rel}: concurrent non-regular replacement preserved during rollback"
            )
            continue
        if not target.exists():
            continue
        if not target.is_file():
            conflicts.append(
                f"{rel}: concurrent directory/special replacement preserved during rollback"
            )
            continue
        try:
            current_bytes = target.read_bytes()
        except OSError as exc:
            conflicts.append(f"{rel}: unable to verify written bytes during rollback ({exc})")
            continue
        if current_bytes != written_bytes:
            written_sha = hashlib.sha256(written_bytes).hexdigest()
            current_sha = hashlib.sha256(current_bytes).hexdigest()
            conflicts.append(
                f"{rel}: concurrent external modification preserved during rollback "
                f"(expected written sha256 {written_sha}, found {current_sha})"
            )
            continue
        try:
            target.unlink()
        except OSError as exc:
            conflicts.append(f"{rel}: failed to unlink newly written file during rollback ({exc})")

    for dpath in sorted(set(removed_dirs), key=lambda p: len(p.parts)):
        rel = _rel_display(dpath, resolved_root)
        if dpath.is_symlink() or _has_reparse_attribute(dpath):
            conflicts.append(
                f"{rel}: concurrent link/reparse entry prevented directory restore during rollback"
            )
            continue
        if dpath.exists():
            if not dpath.is_dir():
                conflicts.append(
                    f"{rel}: concurrent non-directory entry prevented directory restore during rollback"
                )
            continue
        try:
            dpath.mkdir(parents=True, exist_ok=True)
        except OSError as exc:
            conflicts.append(f"{rel}: failed to restore directory during rollback ({exc})")

    for target, (prior_bytes, written_bytes) in sorted(overwritten_map.items()):
        rel = _rel_display(target, resolved_root)
        if target.is_symlink() or _has_reparse_attribute(target):
            conflicts.append(
                f"{rel}: concurrent non-regular replacement preserved during rollback"
            )
            continue
        if not target.exists():
            conflicts.append(f"{rel}: file was externally removed before rollback")
            continue
        if not target.is_file():
            conflicts.append(
                f"{rel}: concurrent non-regular replacement preserved during rollback"
            )
            continue
        try:
            current_bytes = target.read_bytes()
        except OSError as exc:
            conflicts.append(f"{rel}: unable to verify overwritten bytes during rollback ({exc})")
            continue
        if current_bytes == prior_bytes:
            continue
        if current_bytes != written_bytes:
            written_sha = hashlib.sha256(written_bytes).hexdigest()
            current_sha = hashlib.sha256(current_bytes).hexdigest()
            conflicts.append(
                f"{rel}: concurrent external modification preserved during rollback "
                f"(expected written sha256 {written_sha}, found {current_sha})"
            )
            continue
        try:
            _atomic_replace_raw_bytes(target, prior_bytes)
        except OSError as exc:
            conflicts.append(f"{rel}: failed to restore overwritten file during rollback ({exc})")

    for target, prior_bytes in sorted(deleted_map.items()):
        rel = _rel_display(target, resolved_root)
        if target.is_symlink() or _has_reparse_attribute(target):
            conflicts.append(
                f"{rel}: concurrent link/reparse creation at deleted path preserved during rollback"
            )
            continue
        if target.exists():
            if target.is_file():
                try:
                    if target.read_bytes() == prior_bytes:
                        continue
                except OSError:
                    pass
            conflicts.append(
                f"{rel}: concurrent external creation at deleted path preserved during rollback"
            )
            continue
        parent = target.parent
        if parent.is_symlink() or _has_reparse_attribute(parent) or (parent.exists() and not parent.is_dir()):
            conflicts.append(
                f"{rel}: concurrent non-directory parent prevented file restore during rollback"
            )
            continue
        try:
            _atomic_replace_raw_bytes(target, prior_bytes)
        except OSError as exc:
            conflicts.append(f"{rel}: failed to restore deleted file during rollback ({exc})")

    for dpath in sorted(set(created_dirs), key=lambda p: len(p.parts), reverse=True):
        if dpath.is_symlink() or _has_reparse_attribute(dpath):
            continue
        if dpath.is_dir() and not any(dpath.iterdir()):
            try:
                dpath.rmdir()
            except OSError:
                pass

    return conflicts


def onboard_statute(
    law_id: str,
    *,
    root: Path = ROOT,
    mirror: Path | None = None,
    input_path: Path | None = None,
    fetch_pinned: bool = False,
    fetcher: Callable[[str], bytes] = default_http_fetcher,
    cache_dir: Path | None = None,
    edition: str | None = None,
    editions_map: dict[str, str] | None = None,
    source_url: str | None = None,
    official_override: bool = False,
    dry_run: bool = False,
    force: bool = False,
) -> dict:
    """Verify and onboard one national statute into `corpus/national/<law_id>/source.json` + shard."""
    resolved_root = root.resolve()
    if source_url is not None and (not isinstance(source_url, str) or not source_url.startswith("https://")):
        raise ValueError(f"--source-url must be an https:// URL, got {source_url!r}")
    if official_override:
        if input_path is None:
            raise ValueError("--official-override is only permitted with --input")
        if not norm_verify_registrations.is_official_prc_source_url(source_url):
            raise ValueError(
                "--official-override requires an explicit --source-url on an official PRC https://*.gov.cn host"
            )
        if edition is None and not (editions_map and law_id in editions_map):
            raise ValueError("--official-override requires an explicit --edition YYYY-MM-DD")

    statutes_by_id = norm_verify_registrations._load_national_statutes(resolved_root)
    if statutes_by_id is None or law_id not in statutes_by_id:
        raise ValueError(f"Unknown national catalog law_id: {law_id!r}")
    meta = statutes_by_id[law_id]

    mirror_lock = _load_mirror_lock(resolved_root)
    if mirror_lock:
        locked = mirror_lock.get(meta["mirror_path"])
        if locked is None or locked.get("sha256") != meta["sha256"]:
            raise ValueError(
                f"{law_id}: mirror_8cfb75c.json digest mismatch for {meta['mirror_path']!r}"
            )

    reg_path = resolved_root / "scripts/norm_verify_registrations.json"
    current_regs = norm_verify_registrations.load_registrations(reg_path, root=resolved_root)
    existing_sources = [s for s in current_regs["sources"] if s["law"] == law_id]
    if any(s.get("complete_text") for s in existing_sources) and not force:
        return {"law_id": law_id, "status": "skipped_already_complete"}
    for s in existing_sources:
        ct = s.get("complete_text")
        if isinstance(ct, dict) and ct.get("manifest") in {
            "corpus/manifest.json",
            "corpus/constitution-history/sources.json",
        }:
            return {"law_id": law_id, "status": "skipped_existing_manifest"}

    resolved_edition = (
        norm_verify_registrations._require_iso_date(edition, "edition", law_id)
        if edition is not None
        else _derive_pinned_onboarding_edition(
            law_id,
            meta,
            existing_sources,
            resolved_root,
            editions_map=editions_map,
        )
    )

    expectations = skeleton_expectations(resolved_root, meta)
    is_unnumbered = bool(meta.get("is_unnumbered_body", False))

    modes = sum((mirror is not None, input_path is not None, bool(fetch_pinned)))
    if modes != 1:
        raise ValueError("Specify exactly one of --mirror/--mirror-dir, --input, or --fetch-pinned")

    if mirror is not None:
        raw_files = _read_from_git_mirror(mirror, meta["mirror_path"], is_unnumbered)
    elif input_path is not None:
        raw_files = _read_from_input_path(input_path, is_unnumbered)
    else:
        raw_files = _read_from_pinned_fetch(meta, expectations, fetcher=fetcher, cache_dir=cache_dir)

    for name, data in raw_files.items():
        try:
            decoded = data.decode("utf-8")
        except UnicodeDecodeError as exc:
            raise ValueError(f"{law_id}/{name}: file is not valid UTF-8") from exc
        if data.startswith(b"\xef\xbb\xbf"):
            raise ValueError(f"{law_id}/{name}: UTF-8 BOM is not permitted")
        if "\r" in decoded:
            raise ValueError(f"{law_id}/{name}: CRLF/CR line endings are not permitted")

    if is_unnumbered:
        if len(raw_files) != 1:
            raise ValueError(f"{law_id}: expected single decision file, got {sorted(raw_files)}")
        _, raw_blob = next(iter(raw_files.items()))
        opening, sep, remainder = raw_blob.partition(b"\n")
        _, end_marker, body = remainder.partition(b"\n---\n")
        if opening == b"---" and sep and end_marker:
            decision_body = body
        else:
            _, info_sep, after_info = raw_blob.partition(b"<!-- INFO END -->\n")
            decision_body = after_info if info_sep else raw_blob
        if hashlib.sha256(decision_body).hexdigest() != meta["sha256"]:
            raise ValueError(
                f"{law_id}: decision body SHA-256 mismatch against pinned catalog {meta['sha256']}"
            )
        canonical_md = (
            f"# {meta['title_zh']}\n\n<!-- INFO END -->\n".encode("utf-8") + decision_body
        )
        with tempfile.TemporaryDirectory() as tmp:
            tmp_md = Path(tmp) / f"{law_id}.md"
            tmp_md.write_bytes(canonical_md)
            articles = parsers.parse_unnumbered_decision(law_id, tmp_md, f"corpus/national/{law_id}/{law_id}.md")
        norm_verify_registrations._verify_national_completeness(articles, meta, resolved_root, law_id)
        if parsers.child_paths(articles[0]) != expectations["body"]["child_paths"]:
            raise ValueError(f"{law_id}#body: child_paths mismatch against CnLawNational/S")

        rel_file = f"{law_id}.md"
        manifest_rel = f"corpus/national/{law_id}/source.json"
        manifest_row: dict[str, object] = {
            "file": rel_file,
            "format": "single_md",
            "parser": "unnumbered_decision",
            "law_id": law_id,
            "title_zh": meta["title_zh"],
            "edition": resolved_edition,
            "effective": meta["effective_date"],
            "kind": "consolidated_edition",
            "mirror_commit": COMMIT,
            "mirror_path": meta["mirror_path"],
            "body_sha256": hashlib.sha256(canonical_md).hexdigest(),
            "statute_sha256": meta["sha256"],
        }
        if source_url:
            manifest_row["source"] = source_url
        files_to_write = {Path(f"corpus/national/{law_id}/{rel_file}"): canonical_md}
        complete_ref = {"manifest": manifest_rel, "file": rel_file}
    else:
        pins = {name: hashlib.sha256(data).hexdigest() for name, data in sorted(raw_files.items())}
        body_pairs = [(name, pins[name]) for name in sorted(pins) if name != "README.md"]
        if len(body_pairs) != meta["article_count"]:
            raise ValueError(
                f"{law_id}: article file count {len(body_pairs)} != catalog {meta['article_count']}"
            )
        actual_digest = statute_catalog.instrument_body_digest(body_pairs)
        if not official_override and actual_digest != meta["sha256"]:
            raise ValueError(
                f"{law_id}: instrument_body_digest mismatch (expected {meta['sha256']}, got {actual_digest})"
            )

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp) / law_id
            tmp_dir.mkdir(parents=True, exist_ok=True)
            for name, data in raw_files.items():
                (tmp_dir / name).write_bytes(data)
            articles = parsers.parse_china_law_dir(law_id, tmp_dir, Path(tmp))

        norm_verify_registrations._verify_national_completeness(
            articles,
            meta,
            resolved_root,
            law_id,
        )
        for art in articles:
            key = norm_verify_registrations._article_skeleton_key(art.article_no)
            exp = expectations.get(key)
            if exp is None:
                raise ValueError(f"{law_id}: parsed unexpected article {key}")
            if len(art.paragraphs) != exp["paragraph_count"]:
                raise ValueError(
                    f"{law_id}#{key}: paragraph count {len(art.paragraphs)} != skeleton {exp['paragraph_count']}"
                )
            if parsers.child_paths(art) != exp["child_paths"]:
                raise ValueError(
                    f"{law_id}#{key}: child_paths {parsers.child_paths(art)} != skeleton {exp['child_paths']}"
                )

        dir_digest = corpus_checksums.article_directory_digest(pins)
        manifest_rel = f"corpus/national/{law_id}/source.json"
        manifest_row = {
            "file": "articles",
            "format": "per_article_dir",
            "law_id": law_id,
            "title_zh": meta["title_zh"],
            "edition": resolved_edition,
            "effective": meta["effective_date"],
            "kind": "consolidated_edition",
            "mirror_commit": COMMIT,
            "mirror_path": meta["mirror_path"],
            "body_sha256": actual_digest if official_override else meta["sha256"],
            "statute_sha256": meta["sha256"],
            "sha256": dir_digest,
            "files_sha256": pins,
        }
        if official_override:
            manifest_row["official_override"] = True
        if source_url:
            manifest_row["source"] = source_url
        files_to_write = {
            Path(f"corpus/national/{law_id}/articles/{name}"): data
            for name, data in sorted(raw_files.items())
        }
        complete_ref = {"manifest": manifest_rel, "file": "articles"}

    nat_dir_existed, law_dir_existed, existing_subdirs, prior_law_files, existing_manifest_rows = (
        _inspect_target_law_dir(
            resolved_root,
            law_id,
            is_unnumbered=is_unnumbered,
            verify_existing_digests=not force,
        )
    )
    new_manifest_bytes = _json_bytes([manifest_row])
    register_existing_only = False
    if existing_manifest_rows is not None and not force:
        existing_body_files = {k: v for k, v in prior_law_files.items() if k != Path("source.json")}
        incoming_body_files = {
            rel_out.relative_to(Path("corpus/national") / law_id): data
            for rel_out, data in files_to_write.items()
        }
        if incoming_body_files != existing_body_files:
            raise ValueError(
                f"Refusing to replace existing corpus files for {law_id} without --force; "
                "input differs from existing on-disk corpus"
            )
        if len(existing_manifest_rows) != 1 or (
            existing_manifest_rows[0].get("edition") != resolved_edition
            or existing_manifest_rows[0].get("format", "single_md") != manifest_row["format"]
            or existing_manifest_rows[0].get("file") != manifest_row["file"]
        ):
            raise ValueError(
                f"Refusing to replace existing corpus/national/{law_id}/source.json without --force; "
                "manifest metadata differs from requested registration"
            )
        register_existing_only = True
        staged_manifest_bytes = prior_law_files[Path("source.json")]
    else:
        staged_manifest_bytes = new_manifest_bytes

    reg_target_rel, new_reg_bytes, prior_reg_bytes = _prepare_registry_write(
        resolved_root=resolved_root,
        reg_path=reg_path,
        law_id=law_id,
        resolved_edition=resolved_edition,
        meta=meta,
        complete_ref=complete_ref,
        force=force,
    )
    _stage_and_verify_onboarding(
        resolved_root=resolved_root,
        law_id=law_id,
        resolved_edition=resolved_edition,
        meta=meta,
        files_to_write=files_to_write,
        new_manifest_bytes=staged_manifest_bytes,
        reg_target_rel=reg_target_rel,
        new_reg_bytes=new_reg_bytes,
        expected_article_count=len(articles),
    )

    if dry_run:
        return {
            "law_id": law_id,
            "status": "verified_dry_run",
            "articles": len(articles),
            "edition": resolved_edition,
            "register_existing_only": register_existing_only,
        }

    law_dir = resolved_root / "corpus/national" / law_id
    new_law_rel_files = {
        rel_out.relative_to(Path("corpus/national") / law_id) for rel_out in files_to_write
    } | {Path("source.json")}
    expected_law_subdirs: set[Path] = set()
    for rel_law_file in new_law_rel_files:
        parent = rel_law_file.parent
        while parent != Path("."):
            expected_law_subdirs.add(parent)
            parent = parent.parent

    reg_target = resolved_root / reg_target_rel
    journal = _OnboardingJournal()

    try:
        if register_existing_only:
            # Backfill registration only: verify existing corpus files and source.json remain
            # untouched since preflight inspection, and write ONLY the registration entry.
            for rel_law, prior_bytes in sorted(prior_law_files.items()):
                target = law_dir / rel_law
                rel = _rel_display(target, resolved_root)
                if (
                    target.is_symlink()
                    or _has_reparse_attribute(target)
                    or not target.is_file()
                    or target.read_bytes() != prior_bytes
                ):
                    raise OnboardingRollbackConflictError(
                        f"{rel}: refusing to register corpus modified concurrently after preflight inspection"
                    )
        else:
            for rel_out, payload_bytes in sorted(files_to_write.items()):
                rel_law = rel_out.relative_to(Path("corpus/national") / law_id)
                _commit_tracked_write(
                    resolved_root / rel_out,
                    payload_bytes,
                    prior_bytes=prior_law_files.get(rel_law),
                    resolved_root=resolved_root,
                    journal=journal,
                )
            for old_rel in sorted(set(prior_law_files) - new_law_rel_files):
                _commit_tracked_unlink(
                    law_dir / old_rel,
                    prior_bytes=prior_law_files[old_rel],
                    resolved_root=resolved_root,
                    journal=journal,
                )
            for old_sub in sorted(existing_subdirs - expected_law_subdirs, key=lambda p: len(p.parts), reverse=True):
                sub_path = law_dir / old_sub
                if (
                    not sub_path.is_symlink()
                    and not _has_reparse_attribute(sub_path)
                    and sub_path.is_dir()
                    and not any(sub_path.iterdir())
                ):
                    sub_path.rmdir()
                    journal.removed_dirs.append(sub_path)
            _commit_tracked_write(
                law_dir / "source.json",
                new_manifest_bytes,
                prior_bytes=prior_law_files.get(Path("source.json")),
                resolved_root=resolved_root,
                journal=journal,
            )
        _commit_tracked_write(
            reg_target,
            new_reg_bytes,
            prior_bytes=prior_reg_bytes,
            resolved_root=resolved_root,
            journal=journal,
        )

        allowed_siblings = {"source.json", Path(str(manifest_row["file"])).parts[0]}
        for child in sorted(law_dir.iterdir(), key=lambda p: p.name):
            corpus_checksums._plain_mode(child, child.relative_to(resolved_root).as_posix())
            if child.name not in allowed_siblings:
                raise ValueError(f"Unexpected unpinned entry in corpus/national/{law_id}: {child.name}")
        pending_dirs = [law_dir]
        while pending_dirs:
            cur_dir = pending_dirs.pop()
            for entry in sorted(cur_dir.iterdir(), key=lambda p: p.name):
                rel_root = entry.relative_to(resolved_root).as_posix()
                entry_mode = corpus_checksums._plain_mode(entry, rel_root)
                if stat.S_ISDIR(entry_mode):
                    rel_sub = entry.relative_to(law_dir)
                    if rel_sub not in expected_law_subdirs:
                        raise ValueError(
                            f"Unexpected unpinned directory in corpus/national/{law_id}: {rel_root}"
                        )
                    pending_dirs.append(entry)
        reloaded = norm_verify_registrations.load_registrations(reg_path, root=resolved_root)
        loaded_src = next(
            (s for s in reloaded["sources"] if (s["law"], s["edition"]) == (law_id, resolved_edition)),
            None,
        )
        if loaded_src is None:
            raise ValueError(
                f"{law_id}: post-write registration reload missing ({law_id}, {resolved_edition})"
            )
        verified_articles = norm_verify_registrations.complete_source_articles(
            loaded_src,
            root=resolved_root,
        )
        if len(verified_articles) != len(articles):
            raise ValueError(f"{law_id}: post-write verification article count mismatch")
    except BaseException as exc:
        conflicts = _rollback_onboarding_state(
            resolved_root=resolved_root,
            created_files=journal.created_files,
            overwritten_files=journal.overwritten_files,
            deleted_files=journal.deleted_files,
            created_dirs=journal.created_dirs,
            removed_dirs=journal.removed_dirs,
        )
        if conflicts:
            conflict_summary = "; ".join(conflicts)
            raise OnboardingRollbackConflictError(
                f"{law_id}: rollback preserved concurrent external modification(s) "
                f"[{conflict_summary}] after error: {exc}"
            ) from exc
        raise

    return {
        "law_id": law_id,
        "status": "registered_existing" if register_existing_only else "onboarded",
        "articles": len(verified_articles),
        "edition": resolved_edition,
        "manifest": complete_ref["manifest"],
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--law", action="append", help="national law_id (e.g. cn_02_001); repeatable")
    parser.add_argument("--department", help="onboard all remaining laws in department_en (e.g. Administrative)")
    parser.add_argument("--all", action="store_true", help="onboard all remaining laws across all 300 statutes")
    parser.add_argument("--check", "--verify-existing", dest="verify_existing", action="store_true", help="verify all existing corpus/national/* entries")

    src_group = parser.add_mutually_exclusive_group()
    src_group.add_argument("--mirror", "--mirror-dir", dest="mirror", type=Path,
                           help="path to local lexifina/china-law Git checkout at pinned commit 8cfb75c")
    src_group.add_argument("--input", dest="input_path", type=Path,
                           help="path to local per-article directory or single decision file (single --law only)")
    src_group.add_argument("--fetch-pinned", action="store_true",
                           help="fetch from immutable raw.githubusercontent.com/lexifina/china-law/8cfb75c... and verify SHA-256")

    parser.add_argument("--cache-dir", type=Path, default=None, help="optional local cache directory for --fetch-pinned")
    parser.add_argument("--edition", default=None, help="explicit edition YYYY-MM-DD (single --law only)")
    parser.add_argument("--editions-json", type=Path, default=None,
                        help="JSON object mapping law_id -> YYYY-MM-DD edition for batch onboarding")
    parser.add_argument("--source-url", default=None, help="official https:// provenance URL")
    parser.add_argument("--official-override", action="store_true",
                        help="allow authoritative official NPC/gov source text via --input to override mirror errata")
    parser.add_argument("--root", type=Path, default=ROOT, help="repository root")
    parser.add_argument("--dry-run", action="store_true", help="verify digests & structure without writing files")
    parser.add_argument("--force", action="store_true", help="re-write existing corpus/national/<law_id> entries")
    args = parser.parse_args(argv)

    root = args.root.resolve()
    if args.verify_existing:
        count = verify_corpus_national_tree(root)
        print(f"Verified {count} corpus/national statute(s).")
        return 0

    statutes_by_id = norm_verify_registrations._load_national_statutes(root)
    if statutes_by_id is None:
        parser.error(f"Missing reports/national_300_skeleton_index.json under {root}")

    selected: list[str] = []
    if args.law:
        for item in args.law:
            for lid in item.split(","):
                lid = lid.strip()
                if lid:
                    selected.append(lid)
    if args.department:
        dept_laws = [
            lid for lid, meta in sorted(statutes_by_id.items())
            if meta.get("department_en") == args.department
        ]
        if not dept_laws:
            parser.error(f"Unknown or empty department_en: {args.department!r}")
        selected.extend(dept_laws)
    if args.all:
        selected.extend(sorted(statutes_by_id))

    selected = list(dict.fromkeys(selected))
    if not selected:
        parser.error("Specify --law <cn_XX_YYY>, --department <DeptEn>, --all, or --verify-existing")
    if (args.input_path is not None or args.edition is not None) and len(selected) > 1:
        parser.error("--input and --edition can only be used with a single --law")
    if not (args.mirror or args.input_path or args.fetch_pinned):
        parser.error("Specify one of --mirror/--mirror-dir, --input, or --fetch-pinned")

    editions_map: dict[str, str] | None = None
    if args.editions_json is not None:
        loaded_editions = json.loads(args.editions_json.read_text(encoding="utf-8"))
        if not isinstance(loaded_editions, dict):
            parser.error("--editions-json must be a JSON object mapping law_id -> YYYY-MM-DD")
        editions_map = loaded_editions

    results = []
    for lid in selected:
        res = onboard_statute(
            lid,
            root=root,
            mirror=args.mirror,
            input_path=args.input_path,
            fetch_pinned=args.fetch_pinned,
            cache_dir=args.cache_dir,
            edition=args.edition,
            editions_map=editions_map,
            source_url=args.source_url,
            official_override=args.official_override,
            dry_run=args.dry_run,
            force=args.force,
        )
        results.append(res)
        print(json.dumps(res, ensure_ascii=False))

    onboarded = sum(
        1 for r in results if r["status"] in {"onboarded", "registered_existing", "verified_dry_run"}
    )
    skipped = len(results) - onboarded
    print(f"Summary: {onboarded} processed, {skipped} skipped (already complete).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
