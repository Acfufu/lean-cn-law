"""Check national law → article → Lean theorem evidence and list coverage gaps.

Each shard is a JSON list of {law_id, article, module, theorem}. Article keys
follow the national skeleton (e.g. "17_1" for article 17-1, "body" if unnumbered).
This checks references; reviewers assess the substance of each proof.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIELDS = {"law_id", "article", "module", "theorem"}
SECTION = re.compile(
    r'^def s_\w+ : Sec := ⟨"(?P<law>cn_\d+_\d+)#(?:art(?P<number>\d+(?:_\d+)?)|body)", '
    r'"(?P=law)", \d+, \.inForce,', re.MULTILINE
)
_MODULE_NAME = r"[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*"
_GENERATED_LINE = re.compile(
    rf'^(?:import (?P<module>{_MODULE_NAME})|namespace {_MODULE_NAME}|'
    rf'open {_MODULE_NAME}(?: {_MODULE_NAME})*|def s_\w+ : Sec := ⟨(?:'
    r'(?<![\w#])"[^"\\\r\n]*(?:\\[^\r\n][^"\\\r\n]*)*"|'
    r'[\w \t.,:()\[\]{}⟨⟩#])*⟩)[ \t]*(?:--[^\r\n]*)?\r?$',
    re.MULTILINE,
)
_PREFIX_TRIVIA = re.compile(r"\s+|--[^\n]*|/-")
_COMMENT_TOKEN = re.compile(r"/-|-/")
_PART_SUFFIX = re.compile(r"\.Part(?:00[1-9]|0[1-9][0-9]|[1-9][0-9]{2,})\Z")
_LEAN_OUTER_TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|--[^\n]*|/-')
_IMPORT_LINE_RE = re.compile(r"^\s*import\s+([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)", re.MULTILINE)
_EDITION_REF_RE = re.compile(
    r'\bdef\s+([A-Za-z_]\w*)\s*:\s*(?:CnLaw\.)?Edition\.(?:Version|Reference)\s*:=\s*⟨\s*"([^"]+)"'
)
_FAMILY_DECL_RE = re.compile(
    r"@\[legal_edition_family\]\s*def\s+([A-Za-z_]\w*)\b([\s\S]*?)"
    r"(?=\n@\[|\ndef\s|\ntheorem\s|\ninductive\s|\nstructure\s|\nend\s|\Z)"
)
_ARTICLE_EXPR = (
    r"(?:"
    r"\(?\s*(?:ArticleId\.)?\.?ordinary\s+(\d+)\s*\)?"
    r"|\(?\s*(?:ArticleId\.)?\.?inserted\s+(\d+)\s+(\d+)(?:\s+[^),\s]+)?\s*\)?"
    r'|\(?\s*(?:ArticleId\.)?\.?dotted\s+(\d+)\s+"(\d+)"(?:\s+[^),\s]+)?\s*\)?'
    r"|\(?\s*(?:ArticleId\.)?\.?body\b\s*\)?"
    r"|⟨\s*(\d+)\s*,\s*(?:\.plain|0)\s*⟩"
    r"|⟨\s*(\d+)\s*,\s*(?:\.inserted\s+)?([1-9]\d*)(?:\s+[^⟩]+)?\s*⟩"
    r"|(\d+)"
    r")"
)
_EXPLICIT_ART_RE = re.compile(
    r"(?:ArticleId\.|\.)?(?:\bordinary\s+(\d+)|\binserted\s+(\d+)\s+(\d+)|\bdotted\s+(\d+)\s+\"(\d+)\"|\bbody\b)"
)
_REG_TUPLE_RE = re.compile(rf'\bregistered\s+"([^"]+)"\s*,\s*"[^"]*"\s*,\s*{_ARTICLE_EXPR}')
_REG_STRUCT_FWD_RE = re.compile(
    rf'law\s*:=\s*(?:LawIdentity\.)?\.?registered\s+"([^"]+)"[^{{}}]{{0,200}}?article\s*:=\s*{_ARTICLE_EXPR}'
)
_REG_STRUCT_REV_RE = re.compile(
    rf'article\s*:=\s*{_ARTICLE_EXPR}[^{{}}]{{0,200}}?law\s*:=\s*(?:LawIdentity\.)?\.?registered\s+"([^"]+)"'
)
_IN_EDITION_LIT_RE = re.compile(
    rf'\binEdition\s+⟨\s*"([^"]+)"\s*,\s*"[^"]*"\s*⟩\s+{_ARTICLE_EXPR}'
)
_IN_EDITION_REF_RE = re.compile(
    rf"\binEdition\s+([A-Za-z_][\w.]*)\s+{_ARTICLE_EXPR}"
)
_FROM_FAMILY_RE = re.compile(
    rf"\bfromFamily\s+([A-Za-z_][\w.]*)\s+\S+\s+{_ARTICLE_EXPR}"
)
_FAMILY_SOURCE_RE = re.compile(
    rf"\b([A-Za-z_][\w.]*)\.(?:source|provision)\s+\S+\s+{_ARTICLE_EXPR}"
)
_TOP_DECL_SPLIT_RE = re.compile(
    r"\n(?=@\[|(?:private\s+|protected\s+)?(?:def|abbrev|theorem|inductive|structure|example)\b|end\s)"
)
_DEF_NAME_RE = re.compile(r"\bdef\s+([A-Za-z_]\w*)\b")
_AT_POSITION_RE = re.compile(rf"\.atPosition\s+{_ARTICLE_EXPR}")
_AT_POS_CALL_RE = re.compile(rf"\b([A-Za-z_]\w*)\.atPosition\s+{_ARTICLE_EXPR}")
_ATTR_HEAD_RE = re.compile(r"^\s*@\[[^\]]*\b(?:legal_source|legal_model)\b[^\]]*\]")
_REG_LAW_ONLY_RE = re.compile(r'\bregistered\s+"([^"]+)"')
_SUPPORTING_HEAD_RE = re.compile(r"\bsupporting\s*:=\s*\[")


def _article_sort_key(key: str) -> tuple:
    if key == "body":
        return (0, (), "")
    if "." in key:
        head, tail = key.split(".", 1)
        if head.isdigit():
            return (2, (int(head),), tail)
    parts = key.split("_")
    if all(p.isdigit() for p in parts):
        return (1, tuple(int(p) for p in parts), "")
    return (3, (), key)


def _generated_lines(source: str):
    """Stop at the first line outside the generator's restricted format."""
    pos = 0
    imports = True
    while pos < len(source):
        trivia = _PREFIX_TRIVIA.match(source, pos)
        if trivia is not None:
            pos = trivia.end()
            if trivia[0] == "/-":
                depth = 1
                while depth:
                    end = _COMMENT_TOKEN.search(source, pos)
                    if end is None:
                        return
                    depth += 1 if end[0] == "/-" else -1
                    pos = end.end()
            continue
        line = _GENERATED_LINE.match(source, pos)
        if line is None or (line["module"] is not None and not imports):
            return
        if line["module"] is None:
            imports = False
        yield line
        pos = line.end()


def _live_articles(root: Path, statute: dict) -> set[str]:
    """Use actual live article IDs, including insertions, never 1..article_count."""
    module = root.joinpath(*statute["module"].split("."))
    lines = list(_generated_lines(module.with_suffix(".lean").read_text(encoding="utf-8")))
    imports = {
        line["module"] for line in lines
        if line["module"] and line["module"].rsplit(".", 1)[0] == statute["module"]
        and _PART_SUFFIX.search(line["module"])
    }
    for name in sorted(imports):
        path = root.joinpath(*name.split(".")).with_suffix(".lean")
        lines.extend(_generated_lines(path.read_text(encoding="utf-8")))
    return {
        match["number"] or "body"
        for line in lines
        for match in SECTION.finditer(line[0])
        if match["law"] == statute["law_id"]
    }


def _statutes(root: Path) -> dict[str, dict]:
    catalog = json.loads((root / "reports/national_300_skeleton_index.json").read_text(encoding="utf-8"))
    statutes = {row["law_id"]: row for row in catalog["statutes"]}
    if not statutes or len(statutes) != len(catalog["statutes"]) or len(statutes) != catalog["totals"]["live_statutes"]:
        raise ValueError("National statute index has duplicate IDs or an inconsistent total")
    return statutes


def _load_sync_registry_helpers():
    if __package__:
        from .sync_registry import (
            discover_public_theorems_by_module,
            is_advisory_norm_module,
            scan_public_theorems_in_source,
        )
    else:
        from sync_registry import (
            discover_public_theorems_by_module,
            is_advisory_norm_module,
            scan_public_theorems_in_source,
        )
    return discover_public_theorems_by_module, is_advisory_norm_module, scan_public_theorems_in_source


def _discover_theorems_for_modules(root: Path, modules: set[str]) -> dict[str, list[str]]:
    _, is_advisory_norm_module, scan_public_theorems_in_source = _load_sync_registry_helpers()
    by_module: dict[str, list[str]] = {}
    for mod in sorted(modules):
        if not mod.startswith(("CnLaw.Semantics.", "CnLaw.Findings.")):
            continue
        parts = mod.split(".")
        if not all(part.isidentifier() for part in parts):
            continue
        path = root.joinpath(*parts).with_suffix(".lean")
        if not path.is_file() or path == root / "CnLaw" / "AxiomAudit.lean" or is_advisory_norm_module(path):
            continue
        found = scan_public_theorems_in_source(path.read_text(encoding="utf-8"))
        if found:
            by_module[mod] = sorted(found)
    return by_module


def collect_coverage(
    root: Path = ROOT,
    *,
    theorems: dict[str, list[str]] | None = None,
    live_map: dict[str, set[str]] | None = None,
) -> dict:
    """Derive the numerator and denominator from the same national statute catalog."""
    statutes = _statutes(root)
    shards = sorted((root / "data/semantic_coverage").glob("*.json"))
    parsed_shards: list[tuple[Path, list]] = []
    referenced_modules: set[str] = set()
    for shard in shards:
        rows = json.loads(shard.read_text(encoding="utf-8"))
        if not isinstance(rows, list) or not rows:
            raise ValueError(f"{shard.name}: expected a non-empty JSON array")
        parsed_shards.append((shard, rows))
        for row in rows:
            if isinstance(row, dict) and isinstance(row.get("module"), str):
                referenced_modules.add(row["module"])

    if theorems is None:
        # As in --check-topic, inspect sources even before global registries are refreshed.
        theorems = _discover_theorems_for_modules(root, referenced_modules)

    records = []
    articles: dict[str, set[str]] = dict(live_map) if live_map is not None else {}
    covered_by_law: dict[str, set[str]] = {}
    witnesses: dict[tuple[str, str], str] = {}
    for shard, rows in parsed_shards:
        for i, row in enumerate(rows, 1):
            where = f"{shard.name} row {i}"
            if not isinstance(row, dict) or set(row) != FIELDS or not all(
                isinstance(v, str) and v and v == v.strip() for v in row.values()
            ):
                raise ValueError(f"{where}: expected non-empty strings for {sorted(FIELDS)}")
            law, article = row["law_id"], row["article"]
            module, theorem = row["module"], row["theorem"]
            if law not in statutes:
                raise ValueError(f"{where}: unknown national law {law}")
            if law not in articles:
                articles[law] = _live_articles(root, statutes[law])
            if article not in articles[law]:
                raise ValueError(f"{where}: unknown live article {law} / {article}")
            if not module.startswith(("CnLaw.Semantics.", "CnLaw.Findings.")) or theorem not in theorems.get(module, []):
                raise ValueError(f"{where}: missing public semantic or findings theorem {theorem} in {module}")
            key = module, theorem
            if key in witnesses:
                raise ValueError(f"{where}: duplicate theorem {theorem} already used at {witnesses[key]}")
            witnesses[key] = where
            covered_by_law.setdefault(law, set()).add(article)
            records.append(row)
    if not records:
        raise ValueError("No evidence shards found in data/semantic_coverage/")

    all_live: dict[str, set[str]] = {}
    for law, row in statutes.items():
        all_live[law] = articles[law] if law in articles else _live_articles(root, row)

    total_live_articles = sum(len(v) for v in all_live.values())
    covered_articles = sum(len(v) for v in covered_by_law.values())
    uncovered_articles = total_live_articles - covered_articles
    article_coverage_pct = round(100.0 * covered_articles / total_live_articles, 2) if total_live_articles else 0.0

    counts: dict[str, int] = {}
    queue = []
    for law, row in sorted(statutes.items()):
        dept = row["department"]
        is_covered = law in covered_by_law
        counts[dept] = counts.get(dept, 0) + int(is_covered)
        live_count = len(all_live[law])
        cov_art_count = len(covered_by_law.get(law, ()))
        uncov_art_count = live_count - cov_art_count
        law_art_pct = round(100.0 * cov_art_count / live_count, 2) if live_count else 0.0
        queue.append({
            "law_id": law,
            "short_title": row["short_title"],
            "department_en": row["department_en"],
            "article_count": row["article_count"],
            "live_article_count": live_count,
            "covered": is_covered,
            "covered_article_count": cov_art_count,
            "uncovered_article_count": uncov_art_count,
            "article_coverage_pct": law_art_pct,
        })
    return {
        "total": len(statutes),
        "covered": len(covered_by_law),
        "uncovered": len(statutes) - len(covered_by_law),
        "total_live_articles": total_live_articles,
        "covered_articles": covered_articles,
        "uncovered_articles": uncovered_articles,
        "article_coverage_pct": article_coverage_pct,
        "by_department": counts,
        "law_ids": sorted(covered_by_law),
        "statutes": queue,
        "records": records,
    }


def _strip_lean_comments(source: str) -> str:
    """Remove `--` and nested `/- ... -/` comments while preserving string literals outside comments."""
    out: list[str] = []
    pos = 0
    n = len(source)
    while pos < n:
        match = _LEAN_OUTER_TOKEN.search(source, pos)
        if match is None:
            out.append(source[pos:])
            break
        tok = match.group(0)
        if tok == "/-":
            out.append(source[pos:match.start()])
            pos = match.end()
            depth = 1
            while depth > 0:
                end = _COMMENT_TOKEN.search(source, pos)
                if end is None:
                    pos = n
                    break
                depth += 1 if end.group(0) == "/-" else -1
                pos = end.end()
            out.append(" ")
        elif tok.startswith("--"):
            out.append(source[pos:match.start()])
            pos = match.end()
        else:
            # Valid string literal outside comments: preserve verbatim and advance past it
            out.append(source[pos:match.end()])
            pos = match.end()
    return "".join(out)


def _strip_supporting_blocks(cleaned: str) -> str:
    """Blank `supporting := [...]` lists so background cross-references do not masquerade as primary models."""
    if "supporting" not in cleaned:
        return cleaned
    chars = list(cleaned)
    idx = 0
    n = len(cleaned)
    while True:
        match = _SUPPORTING_HEAD_RE.search(cleaned, idx)
        if match is None:
            break
        start = match.start()
        pos = match.end()
        depth = 1
        in_str = False
        esc = False
        while pos < n and depth > 0:
            ch = cleaned[pos]
            if in_str:
                if esc:
                    esc = False
                elif ch == "\\":
                    esc = True
                elif ch == '"':
                    in_str = False
            else:
                if ch == '"':
                    in_str = True
                elif ch == "[":
                    depth += 1
                elif ch == "]":
                    depth -= 1
            pos += 1
        for k in range(start, pos):
            if chars[k] != "\n":
                chars[k] = " "
        idx = pos
    return "".join(chars)


def _decode_article_groups(groups: tuple[str | None, ...]) -> str:
    if len(groups) == 5:
        ord_n, ins_n, ins_s, dot_n, dot_d = groups
        if ord_n is not None:
            n = int(ord_n)
            return "body" if n == 0 else str(n)
        if ins_n is not None and ins_s is not None:
            return f"{int(ins_n)}_{int(ins_s)}"
        if dot_n is not None and dot_d is not None:
            return f"{int(dot_n)}.{dot_d}"
        return "body"
    ord_n, ins_n, ins_s, dot_n, dot_d, tup_n, tup_ins_n, tup_ins_s, bare_n = groups
    if ord_n is not None:
        n = int(ord_n)
        return "body" if n == 0 else str(n)
    if ins_n is not None and ins_s is not None:
        return f"{int(ins_n)}_{int(ins_s)}"
    if dot_n is not None and dot_d is not None:
        return f"{int(dot_n)}.{dot_d}"
    if tup_n is not None:
        n = int(tup_n)
        return "body" if n == 0 else str(n)
    if tup_ins_n is not None and tup_ins_s is not None:
        return f"{int(tup_ins_n)}_{int(tup_ins_s)}"
    if bare_n is not None:
        n = int(bare_n)
        return "body" if n == 0 else str(n)
    return "body"


def _national_law_aliases(root: Path, statutes: dict[str, dict]) -> dict[str, str]:
    aliases: dict[str, str] = {}
    by_mirror: dict[str, str] = {}
    for lid, row in statutes.items():
        aliases[lid] = lid
        if row.get("title_zh"):
            aliases[row["title_zh"]] = lid
        if row.get("mirror_path"):
            by_mirror[row["mirror_path"]] = lid
    manifest_path = root / "corpus/manifest.json"
    if manifest_path.is_file():
        try:
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            manifest = {}
        for entry in manifest.get("corpora", []):
            if not isinstance(entry, dict):
                continue
            if entry.get("norm_level") in ("nationalLaw", "constitution"):
                lid = (
                    entry.get("law_id")
                    or by_mirror.get(entry.get("china_law_path", ""))
                    or aliases.get(entry.get("title_zh", ""))
                )
                if not lid and isinstance(entry.get("title_zh"), str):
                    prefix = entry["title_zh"].split("（", 1)[0]
                    lid = aliases.get(prefix)
                if lid in statutes and isinstance(entry.get("id"), str):
                    aliases[entry["id"]] = lid
    catalog_sources = root / "corpus/catalog/sources.json"
    if catalog_sources.is_file():
        try:
            links = json.loads(catalog_sources.read_text(encoding="utf-8")).get("law_identity_links", [])
        except (OSError, ValueError):
            links = []
        for link in links:
            if isinstance(link, dict) and link.get("national_law_id") in statutes and isinstance(link.get("corpus_id"), str):
                aliases[link["corpus_id"]] = link["national_law_id"]
    return aliases


def scan_modeled_articles(
    root: Path = ROOT,
    *,
    statutes: dict[str, dict] | None = None,
    live_map: dict[str, set[str]] | None = None,
    theorems: dict[str, list[str]] | None = None,
    cleaned_sources: dict[str, str] | None = None,
    require_theorems: bool = True,
) -> dict[tuple[str, str], list[str]]:
    """Scan CnLaw/Semantics and CnLaw/Findings for (law_id, article) bindings in modules with public theorems."""
    if statutes is None:
        statutes = _statutes(root)
    if live_map is None:
        live_map = {lid: _live_articles(root, row) for lid, row in statutes.items()}
    if require_theorems and theorems is None:
        discover_public_theorems_by_module, _, _ = _load_sync_registry_helpers()
        theorems = discover_public_theorems_by_module(root)

    aliases = _national_law_aliases(root, statutes)
    if cleaned_sources is None:
        _, is_advisory_norm_module, _ = _load_sync_registry_helpers()
        cleaned_sources = {}
        for sub in ("CnLaw/Semantics", "CnLaw/Findings"):
            folder = root / sub
            if not folder.is_dir():
                continue
            for path in sorted(folder.rglob("*.lean")):
                if is_advisory_norm_module(path):
                    continue
                mod = ".".join(path.relative_to(root).with_suffix("").parts)
                cleaned_sources[mod] = _strip_lean_comments(path.read_text(encoding="utf-8"))

    imports_by_mod: dict[str, list[str]] = {}
    ed_refs_by_mod: dict[str, dict[str, str]] = {}
    families_by_mod: dict[str, dict[str, str]] = {}
    for mod, clean in cleaned_sources.items():
        if "import " in clean:
            imports_by_mod[mod] = _IMPORT_LINE_RE.findall(clean)
        ed_refs: dict[str, str] = {}
        if "Edition." in clean:
            for match in _EDITION_REF_RE.finditer(clean):
                lid = aliases.get(match.group(2))
                if lid:
                    ed_refs[match.group(1)] = lid
            if ed_refs:
                ed_refs_by_mod[mod] = ed_refs
        if "legal_edition_family" in clean:
            fams: dict[str, str] = {}
            for match in _FAMILY_DECL_RE.finditer(clean):
                fname, fbody = match.group(1), match.group(2)
                lid = None
                for literal in re.findall(r'"([^"]+)"', fbody):
                    if literal in aliases:
                        lid = aliases[literal]
                        break
                if not lid:
                    for ref_name, ref_lid in ed_refs.items():
                        if re.search(rf"\b{re.escape(ref_name)}\b", fbody):
                            lid = ref_lid
                            break
                if lid:
                    fams[fname] = lid
            if fams:
                families_by_mod[mod] = fams

    discovered: dict[tuple[str, str], list[str]] = {}
    for mod in sorted(cleaned_sources):
        if not mod.startswith(("CnLaw.Semantics.", "CnLaw.Findings.")):
            continue
        if require_theorems and (theorems is None or not theorems.get(mod)):
            continue
        raw_clean = cleaned_sources[mod]
        has_reg = "registered" in raw_clean
        has_ined = "inEdition" in raw_clean
        has_from_fam = "fromFamily" in raw_clean
        has_src_call = ".source" in raw_clean or ".provision" in raw_clean
        if not (has_reg or has_ined or has_from_fam or has_src_call):
            continue

        avail_fams = dict(families_by_mod.get(mod, {}))
        avail_refs = dict(ed_refs_by_mod.get(mod, {}))
        for imp in imports_by_mod.get(mod, ()):
            for fname, flid in families_by_mod.get(imp, {}).items():
                avail_fams.setdefault(fname, flid)
                avail_fams[f"{imp.rsplit('.', 1)[-1]}.{fname}"] = flid
            for rname, rlid in ed_refs_by_mod.get(imp, {}).items():
                avail_refs.setdefault(rname, rlid)
                avail_refs[f"{imp.rsplit('.', 1)[-1]}.{rname}"] = rlid

        if not (has_reg or has_ined or avail_fams or avail_refs):
            continue

        primary = _strip_supporting_blocks(raw_clean)
        pairs_in_mod: set[tuple[str, str]] = set()
        if has_reg:
            for match in _REG_TUPLE_RE.finditer(primary):
                lid = aliases.get(match.group(1))
                art = _decode_article_groups(match.groups()[1:])
                if lid and art in live_map.get(lid, ()):
                    pairs_in_mod.add((lid, art))
            if "law :=" in primary and "article :=" in primary:
                for match in _REG_STRUCT_FWD_RE.finditer(primary):
                    lid = aliases.get(match.group(1))
                    art = _decode_article_groups(match.groups()[1:])
                    if lid and art in live_map.get(lid, ()):
                        pairs_in_mod.add((lid, art))
                for match in _REG_STRUCT_REV_RE.finditer(primary):
                    groups = match.groups()
                    lid = aliases.get(groups[-1])
                    art = _decode_article_groups(groups[:-1])
                    if lid and art in live_map.get(lid, ()):
                        pairs_in_mod.add((lid, art))
        if has_ined:
            for match in _IN_EDITION_LIT_RE.finditer(primary):
                lid = aliases.get(match.group(1))
                art = _decode_article_groups(match.groups()[1:])
                if lid and art in live_map.get(lid, ()):
                    pairs_in_mod.add((lid, art))
            if avail_refs:
                for match in _IN_EDITION_REF_RE.finditer(primary):
                    ref_tok = match.group(1)
                    lid = avail_refs.get(ref_tok) or avail_refs.get(ref_tok.rsplit(".", 1)[-1])
                    art = _decode_article_groups(match.groups()[1:])
                    if lid and art in live_map.get(lid, ()):
                        pairs_in_mod.add((lid, art))
        if avail_fams:
            if has_from_fam:
                for match in _FROM_FAMILY_RE.finditer(primary):
                    fam_tok = match.group(1)
                    lid = avail_fams.get(fam_tok) or avail_fams.get(fam_tok.rsplit(".", 1)[-1])
                    art = _decode_article_groups(match.groups()[1:])
                    if lid and art in live_map.get(lid, ()):
                        pairs_in_mod.add((lid, art))
            if has_src_call:
                fam_union = "|".join(re.escape(k) for k in sorted(avail_fams, key=len, reverse=True))
                fam_src_re = re.compile(rf"(?:^|[^\w.])({fam_union})\.(?:source|provision)\s+\S+\s+{_ARTICLE_EXPR}")
                for match in fam_src_re.finditer(primary):
                    fam_tok = match.group(1)
                    lid = avail_fams.get(fam_tok) or avail_fams.get(fam_tok.rsplit(".", 1)[-1])
                    art = _decode_article_groups(match.groups()[1:])
                    if lid and art in live_map.get(lid, ()):
                        pairs_in_mod.add((lid, art))

        has_explicit_art = any(k in primary for k in ("ordinary", "inserted", "dotted", ".body"))
        need_blocks = (".atPosition" in primary) or (
            has_reg and has_explicit_art and ("legal_source" in primary or "legal_model" in primary)
        )
        blocks = _TOP_DECL_SPLIT_RE.split("\n" + primary) if need_blocks else []

        if ".atPosition" in primary:
            src_var_laws: dict[str, str] = {}
            for block in blocks:
                dm = _DEF_NAME_RE.search(block)
                if dm is None:
                    continue
                vname = dm.group(1)
                for literal in re.findall(r'"([^"]+)"', block):
                    if literal in aliases:
                        src_var_laws[vname] = aliases[literal]
                        break
                if vname not in src_var_laws:
                    for fk, flid in avail_fams.items():
                        if fk in block and re.search(rf"\b{re.escape(fk)}\b", block):
                            src_var_laws[vname] = flid
                            break
            for match in _AT_POS_CALL_RE.finditer(primary):
                lid = src_var_laws.get(match.group(1))
                art = _decode_article_groups(match.groups()[1:])
                if lid and art in live_map.get(lid, ()):
                    pairs_in_mod.add((lid, art))

        if has_reg and has_explicit_art and ("legal_source" in primary or "legal_model" in primary):
            for block in blocks:
                if "registered" not in block or not _ATTR_HEAD_RE.match(block):
                    continue
                laws_in_block = {aliases[m.group(1)] for m in _REG_LAW_ONLY_RE.finditer(block) if m.group(1) in aliases}
                if len(laws_in_block) == 1:
                    [lid] = list(laws_in_block)
                    for am in _EXPLICIT_ART_RE.finditer(block):
                        art = _decode_article_groups(am.groups())
                        if art in live_map.get(lid, ()):
                            pairs_in_mod.add((lid, art))

        for pair in sorted(pairs_in_mod):
            discovered.setdefault(pair, []).append(mod)
    return discovered


_OTHER_ART_IN_THM_RE = re.compile(r"(?:^|[._])art(?:icle)?_?0*([1-9]\d*(?:_\d+)?)(?:$|[._A-Z])", re.IGNORECASE)


def _pick_theorem_witness(
    article: str,
    candidates: list[str],
    used_witnesses: set[tuple[str, str]],
    mod: str,
    *,
    exact_only: bool = False,
) -> str | None:
    unused = [thm for thm in candidates if (mod, thm) not in used_witnesses]
    if not unused:
        return None
    art_pat = re.compile(rf"(?:^|[._])art(?:icle)?_?0*{re.escape(article)}(?:$|[._A-Z])", re.IGNORECASE)
    num_pat = re.compile(rf"(?:^|[._]){re.escape(article)}(?:$|[._])")
    for rx in (art_pat, num_pat):
        for thm in unused:
            if rx.search(thm):
                return thm
    if exact_only:
        return None
    neutral = [
        thm for thm in unused
        if not any(m.group(1) != article for m in _OTHER_ART_IN_THM_RE.finditer(thm))
    ]
    return neutral[0] if neutral else unused[0]


def discover_unregistered(
    root: Path = ROOT,
    *,
    theorems: dict[str, list[str]] | None = None,
    coverage: dict | None = None,
    department: str | None = None,
    law_id: str | None = None,
) -> dict:
    """Find (law_id, article) pairs already modeled in Lean with public theorems but absent from coverage shards."""
    statutes = _statutes(root)
    if law_id is not None and law_id not in statutes:
        raise ValueError(f"Unknown national law {law_id}")
    departments = sorted({row["department_en"] for row in statutes.values()})
    if department is not None and department not in departments:
        raise ValueError("Choose --department from " + ", ".join(departments))

    if theorems is None:
        discover_public_theorems_by_module, _, _ = _load_sync_registry_helpers()
        theorems = discover_public_theorems_by_module(root)
    if coverage is None:
        coverage = collect_coverage(root, theorems=theorems)

    live_map = {lid: _live_articles(root, row) for lid, row in statutes.items()}
    registered_pairs = {(r["law_id"], r["article"]) for r in coverage["records"]}
    used_witnesses = {(r["module"], r["theorem"]) for r in coverage["records"]}

    modeled = scan_modeled_articles(root, statutes=statutes, live_map=live_map, theorems=theorems)
    items = []
    ready_shard_records = []
    assigned_witnesses = set(used_witnesses)

    sorted_pairs = sorted(
        (pair for pair in modeled if pair not in registered_pairs),
        key=lambda pair: (pair[0], _article_sort_key(pair[1])),
    )
    filtered_pairs: list[tuple[str, str]] = []
    for lid, art in sorted_pairs:
        meta = statutes[lid]
        if law_id is not None and lid != law_id:
            continue
        if department is not None and meta["department_en"] != department:
            continue
        filtered_pairs.append((lid, art))

    # Pass 1: lock exact article-named theorem witnesses first so art89 claims art89* before art31
    preassigned: dict[tuple[str, str], tuple[str, str]] = {}
    for lid, art in filtered_pairs:
        for mod in modeled[(lid, art)]:
            pick = _pick_theorem_witness(art, theorems.get(mod, []), assigned_witnesses, mod, exact_only=True)
            if pick is not None:
                preassigned[(lid, art)] = (mod, pick)
                assigned_witnesses.add((mod, pick))
                break

    for lid, art in filtered_pairs:
        meta = statutes[lid]
        mods = modeled[(lid, art)]
        chosen_mod, chosen_thm = preassigned.get((lid, art), (None, None))
        if chosen_thm is None:
            for mod in mods:
                pick = _pick_theorem_witness(art, theorems.get(mod, []), assigned_witnesses, mod)
                if pick is not None:
                    chosen_mod = mod
                    chosen_thm = pick
                    assigned_witnesses.add((chosen_mod, chosen_thm))
                    break
        available_by_mod: list[dict] = []
        for mod in mods:
            mod_thms = theorems.get(mod, [])
            unused = [t for t in mod_thms if (mod, t) not in assigned_witnesses]
            if chosen_mod == mod and chosen_thm is not None:
                unused = [chosen_thm, *unused]
            available_by_mod.append({
                "module": mod,
                "public_theorem_count": len(mod_thms),
                "unused_theorems": unused[:10],
            })
        if chosen_mod is not None and chosen_thm is not None:
            ready_shard_records.append({
                "law_id": lid,
                "article": art,
                "module": chosen_mod,
                "theorem": chosen_thm,
            })
        items.append({
            "law_id": lid,
            "short_title": meta["short_title"],
            "department_en": meta["department_en"],
            "article": art,
            "modules": mods,
            "suggested_module": chosen_mod,
            "suggested_theorem": chosen_thm,
            "ready_to_register": chosen_thm is not None,
            "module_candidates": available_by_mod,
        })

    distinct_laws = sorted({row["law_id"] for row in items})
    newly_covered_laws = sorted({lid for lid in distinct_laws if lid not in set(coverage["law_ids"])})
    return {
        "unregistered_modeled_articles": len(items),
        "ready_to_backfill_articles": len(ready_shard_records),
        "distinct_laws": len(distinct_laws),
        "newly_covered_laws": newly_covered_laws,
        "articles": items,
        "ready_shard_records": ready_shard_records,
        "note": (
            "Static AST discovery only. Verify that each suggested theorem substantively models the target "
            "article (no shallow placeholders) and passes semantic_mutation_check.py before registering."
        ),
    }


def article_report(law_id: str, bounds: list[str] | None = None, *, root: Path = ROOT) -> dict:
    """List actual live addresses, including those without a registered witness."""
    statute = _statutes(root).get(law_id)
    if statute is None:
        raise ValueError(f"Unknown national law {law_id}")
    keys = sorted(_live_articles(root, statute), key=_article_sort_key)
    if not keys:
        raise ValueError(f"No live articles found for {law_id}")
    if bounds:
        first, last = bounds
        for key in bounds:
            if key not in keys:
                raise ValueError(f"Unknown live article {law_id} / {key}")
        keys = keys[keys.index(first):keys.index(last) + 1]
        if not keys:
            raise ValueError("Article range is reversed")

    data = collect_coverage(root)
    witnesses = {key: [] for key in keys}
    for record in data["records"]:
        if record["law_id"] == law_id and record["article"] in witnesses:
            witnesses[record["article"]].append({
                "path": record["module"].replace(".", "/") + ".lean",
                "theorem": record["theorem"],
            })
    return {
        "law_id": law_id,
        "short_title": statute["short_title"],
        "national_registered_laws": data["covered"],
        "national_laws": data["total"],
        "national_registered_articles": data["covered_articles"],
        "national_live_articles": data["total_live_articles"],
        "registered_in_selection": sum(bool(items) for items in witnesses.values()),
        "unregistered_in_selection": sum(not items for items in witnesses.values()),
        "articles": [{"article": key, "witnesses": items} for key, items in witnesses.items()],
        "note": "Local registrations only. Check source, PRs and Projects separately. Claim status unknown.",
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--uncovered", action="store_true", help="List laws without registered proofs")
    parser.add_argument(
        "--uncovered-articles",
        action="store_true",
        help="List statutes sorted by uncovered live article count (or only unregistered articles for --law-id)",
    )
    parser.add_argument(
        "--discover-unregistered",
        action="store_true",
        help="Scan CnLaw/Semantics and CnLaw/Findings for public-theorem modules referencing unregistered articles",
    )
    parser.add_argument(
        "--write-shard",
        metavar="PATH",
        help="Write non-colliding candidate coverage records from --discover-unregistered to PATH",
    )
    parser.add_argument("--department", help="Filter the statute list by national department ID, e.g. Economic")
    parser.add_argument("--law-id", help="List live articles and registered proofs for one national law")
    parser.add_argument("--articles", nargs=2, metavar=("FIRST", "LAST"),
                        help="Inclusive live article keys for --law-id, e.g. 937 950")
    parser.add_argument("--json", action="store_true", help="Print full national totals and filtered statute list")
    args = parser.parse_args()
    if args.write_shard and not args.discover_unregistered:
        parser.error("--write-shard requires --discover-unregistered")
    if args.articles and not args.law_id:
        parser.error("--articles requires --law-id")
    if args.discover_unregistered and (args.uncovered or args.uncovered_articles or args.articles):
        parser.error("--discover-unregistered cannot be combined with --uncovered, --uncovered-articles, or --articles")
    if args.law_id and not args.discover_unregistered and (args.uncovered or args.department):
        parser.error("--law-id cannot be combined with statute list filters")
    try:
        if args.discover_unregistered:
            discovery = discover_unregistered(ROOT, department=args.department, law_id=args.law_id)
            if args.write_shard:
                records = discovery["ready_shard_records"]
                if not records:
                    raise ValueError("No ready-to-backfill coverage records with unused public theorem witnesses")
                out_path = Path(args.write_shard)
                out_path.parent.mkdir(parents=True, exist_ok=True)
                out_path.write_text(
                    json.dumps(records, ensure_ascii=False, indent=2) + "\n",
                    encoding="utf-8",
                    newline="\n",
                )
            if args.json:
                print(json.dumps(discovery, ensure_ascii=False, indent=2))
                return
            print(
                f"Unregistered modeled articles discovered: {discovery['unregistered_modeled_articles']} "
                f"across {discovery['distinct_laws']} laws "
                f"({discovery['ready_to_backfill_articles']} with distinct unused public theorem witnesses)"
            )
            if discovery["newly_covered_laws"]:
                print("Uncovered laws with existing modeled articles: " + ", ".join(discovery["newly_covered_laws"]))
            if args.write_shard:
                print(f"Wrote {len(discovery['ready_shard_records'])} candidate shard records to {args.write_shard}")
            print(discovery["note"])
            print("law_id\tdepartment\tarticle\tstatus\tsuggested_module\tsuggested_theorem\ttitle")
            for row in discovery["articles"]:
                state = "ready" if row["ready_to_register"] else "needs_distinct_theorem"
                mod = row["suggested_module"] or ",".join(row["modules"])
                thm = row["suggested_theorem"] or "-"
                print(
                    f"{row['law_id']}\t{row['department_en']}\t{row['article']}\t"
                    f"{state}\t{mod}\t{thm}\t{row['short_title']}"
                )
            return

        if args.law_id:
            report = article_report(args.law_id, args.articles, root=ROOT)
            total_selected = len(report["articles"])
            if args.uncovered_articles:
                report["articles"] = [row for row in report["articles"] if not row["witnesses"]]
            if args.json:
                print(json.dumps(report, ensure_ascii=False, indent=2))
                return
            print(f"National registrations: {report['national_registered_laws']}/{report['national_laws']} laws, "
                  f"{report['national_registered_articles']}/{report['national_live_articles']} distinct article keys")
            print(f"{args.law_id} {report['short_title']}: "
                  f"{report['registered_in_selection']}/{total_selected} selected keys registered "
                  f"({report['unregistered_in_selection']} unregistered)")
            print(report["note"])
            print("article\tregistration\tproofs")
            for row in report["articles"]:
                proofs = " | ".join(f"{w['path']} {w['theorem']}" for w in row["witnesses"])
                state = "registered" if proofs else "unregistered"
                print(f"{row['article']}\t{state}\t{proofs}")
            return

        data = collect_coverage(ROOT)
    except (ValueError, OSError) as error:
        parser.error(str(error))
    departments = sorted({r["department_en"] for r in data["statutes"]})
    if args.department and args.department not in departments:
        parser.error("Choose --department from " + ", ".join(departments))
    data["statutes"] = [
        row for row in data["statutes"]
        if (not args.uncovered or not row["covered"])
        and (not args.uncovered_articles or row["uncovered_article_count"] > 0)
        and (not args.department or args.department == row["department_en"])
    ]
    if args.uncovered_articles:
        data["statutes"].sort(key=lambda row: (-row["uncovered_article_count"], row["law_id"]))
    if args.json:
        print(json.dumps(data, ensure_ascii=False, indent=2))
        return
    done, total = data["covered"], data["total"]
    cov_art, tot_art = data["covered_articles"], data["total_live_articles"]
    print(f"National laws with registered Lean topics: {done}/{total} ({done / total:.1%})")
    print(
        f"National live articles with registered Lean proofs: "
        f"{cov_art}/{tot_art} ({data['article_coverage_pct']:.2f}%, {data['uncovered_articles']} uncovered)"
    )
    if args.uncovered_articles:
        print("law_id\tdepartment\tcovered_articles\tlive_articles\tuncovered_articles\tcoverage_pct\ttitle")
        for row in data["statutes"]:
            print(
                f"{row['law_id']}\t{row['department_en']}\t{row['covered_article_count']}\t"
                f"{row['live_article_count']}\t{row['uncovered_article_count']}\t"
                f"{row['article_coverage_pct']:.2f}%\t{row['short_title']}"
            )
    elif args.uncovered or args.department:
        print("law_id\tdepartment\tregistration\tarticles\ttitle")
        for row in data["statutes"]:
            state = "registered" if row["covered"] else "unregistered"
            print(f"{row['law_id']}\t{row['department_en']}\t{state}\t{row['article_count']}\t{row['short_title']}")


if __name__ == "__main__":
    main()
