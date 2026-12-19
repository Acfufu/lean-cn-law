#!/usr/bin/env python3
"""Build the production theorem-map data assets from validated repository sources.

The build is fail-closed: it validates the checked-in statutory article manifest,
the atlas layout, the full axiom-audit name set, coverage records and the
300-statute skeleton before emitting `progress-data.js` and `explain-data.js`.
The generated assets contain all 300 live statutes, all 635 validated statutory
article texts, mapping-derived plain-language sentences only, and honest
placeholders for missing descriptions.
"""

from __future__ import annotations

import argparse
import glob
import json
import math
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from theorem_map_articles import (  # noqa: E402
    ManifestError,
    load_coverage_records,
    load_coverage_snapshot,
    load_skeleton,
    load_validated_manifest,
)

ATLAS_REL = "site/assets/theorem-map/atlas-data.js"
PROGRESS_REL = "site/assets/theorem-map/progress-data.js"
EXPLAIN_REL = "site/assets/theorem-map/explain-data.js"
AXIOM_AUDIT_REL = "CnLaw/AxiomAudit.lean"
MAPPING_DIR = "docs/mapping"

CNLAW = re.compile(r"CnLaw(?:\.[A-Za-z0-9_]+)+")
MODULE_LABEL = r"(?:命名空间|定理前缀|定理位于|模块|\bModule\b|\bNamespace\b)"
MODULE_HEADING = re.compile(MODULE_LABEL + r"[\s*：:]*$", re.I)
SCOPE_LEAD = re.compile(MODULE_LABEL + r"[\s*]*(?:均?为)?\s*[:：]?\s*[`*]*$", re.I)
ROW_SCOPE_LEAD = re.compile(r"(?:[|·]|补登记|\)\s*的)\s*[:：]?\s*[`*]*$")
SCOPE_LIST_SEP = re.compile(r"[\s`*、,，;；/与和]+")
TABLE_SCOPE = re.compile(r"(" + CNLAW.pattern + r")\.\*")
BT = re.compile(r"`([A-Za-z_][A-Za-z0-9_'.]*)`")
LEANLINK = re.compile(r"([A-Za-z_][A-Za-z0-9_]*)\.lean")
SEP = re.compile(r"^[\s、,，;；/|·与和]*$")
COLON = re.compile(r"^\s*`([A-Za-z_][A-Za-z0-9_'.]*)`\s*[：:]\s*(.+)$")
TABLE_SEP = re.compile(r"^\|\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?\s*$")
AXIOM_LINE_RE = re.compile(r"#print axioms\s+(\S+)")
MAP_ASSIGNMENT_RE = re.compile(r"^\s*window\.MAP\s*=\s*(\{.*\})\s*;\s*$", re.S)

NS_PREFIXES = ("CnLaw.Semantics.", "CnLaw.Findings.NationalAudit.")
DEPT_PLACEHOLDER = "基础设施"


class TheoremMapError(ValueError):
    """Raised when any theorem-map source fails a launch-gate invariant."""


def _is_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _is_num(value: Any) -> bool:
    return (_is_int(value) or isinstance(value, float)) and math.isfinite(value)


def _require(condition: bool, message: str) -> None:
    if not condition:
        raise TheoremMapError(message)


def load_atlas(root: Path = ROOT) -> dict[str, Any]:
    path = Path(root) / ATLAS_REL
    try:
        raw = path.read_text(encoding="utf-8")
    except OSError as exc:
        raise TheoremMapError(f"cannot read atlas asset {ATLAS_REL}: {exc}") from exc
    match = MAP_ASSIGNMENT_RE.match(raw)
    if not match:
        raise TheoremMapError(f"{ATLAS_REL}: expected a single window.MAP assignment")
    try:
        atlas = json.loads(match.group(1))
    except ValueError as exc:
        raise TheoremMapError(f"{ATLAS_REL}: invalid JSON payload: {exc}") from exc
    validate_atlas(atlas)
    return atlas


def validate_atlas(atlas: Any) -> None:
    if not isinstance(atlas, dict) or set(atlas) != {"meta", "fields", "routes", "nodes", "edges"}:
        raise TheoremMapError("atlas top-level fields must be meta/fields/routes/nodes/edges")
    meta = atlas["meta"]
    expected_meta = {
        "nodes",
        "audited",
        "defs",
        "extraTheorems",
        "edges",
        "edgesAuditedOnly",
        "fields",
        "routes",
        "world",
        "seed",
    }
    if not isinstance(meta, dict) or set(meta) != expected_meta:
        raise TheoremMapError("atlas meta fields are invalid")
    for key in ("nodes", "audited", "defs", "extraTheorems", "edges", "edgesAuditedOnly", "fields", "routes"):
        if not _is_int(meta[key]) or meta[key] < 0:
            raise TheoremMapError(f"atlas meta.{key} must be a non-negative integer")
    world = meta["world"]
    if not isinstance(world, list) or len(world) != 2 or not all(_is_num(v) and v > 0 for v in world):
        raise TheoremMapError("atlas meta.world must be two positive numbers")
    if not _is_int(meta["seed"]):
        raise TheoremMapError("atlas meta.seed must be an integer")

    fields = atlas["fields"]
    nodes = atlas["nodes"]
    routes = atlas["routes"]
    edges = atlas["edges"]
    if not isinstance(fields, list) or not fields:
        raise TheoremMapError("atlas fields must be a non-empty list")
    if len(fields) != meta["fields"]:
        raise TheoremMapError("atlas meta.fields disagrees with the fields list")
    if not isinstance(nodes, list) or len(nodes) != meta["nodes"]:
        raise TheoremMapError("atlas meta.nodes disagrees with the nodes list")
    if not isinstance(routes, list) or len(routes) != meta["routes"]:
        raise TheoremMapError("atlas meta.routes disagrees with the routes list")
    if not isinstance(edges, list) or len(edges) != meta["edges"]:
        raise TheoremMapError("atlas meta.edges disagrees with the edges list")

    for index, field in enumerate(fields):
        if not isinstance(field, list) or len(field) != 8:
            raise TheoremMapError(f"atlas field {index} has an invalid shape")
        if not isinstance(field[0], str) or not field[0] or not isinstance(field[1], str) or not field[1]:
            raise TheoremMapError(f"atlas field {index} has an invalid id/label")
        if not _is_int(field[2]) or field[2] < 0 or not _is_int(field[3]) or field[3] < 0:
            raise TheoremMapError(f"atlas field {index} has invalid counts")
        if field[3] > field[2] or not all(_is_num(v) for v in field[4:8]):
            raise TheoremMapError(f"atlas field {index} has invalid geometry")

    names: set[str] = set()
    status_counts: Counter[int] = Counter()
    for index, node in enumerate(nodes):
        if not isinstance(node, list) or len(node) != 5:
            raise TheoremMapError(f"atlas node {index} has an invalid shape")
        if not all(_is_num(node[i]) for i in (0, 1, 2)) or not _is_int(node[3]) or node[3] not in (0, 1, 2):
            raise TheoremMapError(f"atlas node {index} has invalid values")
        name = node[4]
        if not isinstance(name, str) or not name:
            raise TheoremMapError(f"atlas node {index} has an invalid name")
        if name in names:
            raise TheoremMapError(f"atlas duplicate node name {name!r}")
        names.add(name)
        status_counts[node[3]] += 1
    expected_counts = {
        0: meta["audited"],
        1: meta["defs"],
        2: meta["extraTheorems"],
    }
    for status, expected in expected_counts.items():
        if status_counts[status] != expected:
            raise TheoremMapError(
                f"atlas status {status} count {status_counts[status]} != meta {expected}"
            )
    if sum(status_counts.values()) != meta["nodes"]:
        raise TheoremMapError("atlas status counts do not sum to meta.nodes")

    field_routes_count = Counter()
    field_audited_count = Counter()
    cursor = 0
    for index, route in enumerate(routes):
        if not isinstance(route, list) or len(route) != 8:
            raise TheoremMapError(f"atlas route {index} has an invalid shape")
        if not _is_int(route[0]) or not (0 <= route[0] < len(fields)):
            raise TheoremMapError(f"atlas route {index} has invalid field index")
        if not isinstance(route[1], str) or not route[1] or not isinstance(route[2], str) or not route[2]:
            raise TheoremMapError(f"atlas route {index} has invalid name/title")
        if not all(_is_num(v) for v in route[3:6]):
            raise TheoremMapError(f"atlas route {index} has invalid geometry")
        if not _is_int(route[6]) or not _is_int(route[7]) or route[6] < 0 or route[7] <= 0:
            raise TheoremMapError(f"atlas route {index} has invalid range")
        if route[6] != cursor or route[6] + route[7] > len(nodes):
            raise TheoremMapError(f"atlas route {index} ranges are not contiguous")
        cursor += route[7]
        field_routes_count[route[0]] += route[7]
        field_audited_count[route[0]] += sum(
            1 for n in nodes[route[6] : route[6] + route[7]] if n[3] == 0
        )
    if cursor != len(nodes):
        raise TheoremMapError("atlas routes do not cover every node")
    for index, field in enumerate(fields):
        if field_routes_count[index] != field[2]:
            raise TheoremMapError(f"atlas field {index} node count disagrees with routes")
        if field_audited_count[index] != field[3]:
            raise TheoremMapError(f"atlas field {index} audited count disagrees with routes")

    seen_edges: set[tuple[int, int]] = set()
    audited_edges = 0
    for index, edge in enumerate(edges):
        if not isinstance(edge, list) or len(edge) != 2:
            raise TheoremMapError(f"atlas edge {index} has an invalid shape")
        a, b = edge
        if not _is_int(a) or not _is_int(b) or not (0 <= a < len(nodes)) or not (0 <= b < len(nodes)):
            raise TheoremMapError(f"atlas edge {index} has out-of-range endpoints")
        if a == b:
            raise TheoremMapError(f"atlas edge {index} is a self-loop")
        pair = (a, b)
        if pair in seen_edges:
            raise TheoremMapError(f"atlas duplicate edge {pair}")
        seen_edges.add(pair)
        if nodes[a][3] == 0 and nodes[b][3] == 0:
            audited_edges += 1
    if audited_edges != meta["edgesAuditedOnly"]:
        raise TheoremMapError(
            f"atlas audited-edge count {audited_edges} != meta {meta['edgesAuditedOnly']}"
        )


def load_axiom_audit_names(root: Path = ROOT) -> set[str]:
    path = Path(root) / AXIOM_AUDIT_REL
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as exc:
        raise TheoremMapError(f"cannot read {AXIOM_AUDIT_REL}: {exc}") from exc
    names: list[str] = []
    for line in text.splitlines():
        match = AXIOM_LINE_RE.match(line)
        if match:
            names.append(match.group(1))
    if not names:
        raise TheoremMapError(f"{AXIOM_AUDIT_REL}: no #print axioms lines found")
    if len(set(names)) != len(names):
        raise TheoremMapError(f"{AXIOM_AUDIT_REL}: duplicate theorem names in axiom audit")
    return set(names)


def _clean_cell(value: str) -> str:
    value = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", value)
    value = value.replace("`", "").replace("**", "")
    return re.sub(r"\s+", " ", value).strip()


def parse_mapping_docs(
    root: Path,
    name_of: list[str],
    by_name: dict[str, int],
    short_to: dict[str, list[int]],
) -> tuple[dict[int, dict[str, str]], int]:
    nslast: dict[str, list[int]] = defaultdict(list)
    for index, name in enumerate(name_of):
        nslast[name.rsplit(".", 1)[0].split(".")[-1]].append(index)

    def ns_of(name: str) -> str:
        return name.rsplit(".", 1)[0]

    def stem_scope(stem: str) -> list[int]:
        return [
            index
            for index in nslast.get(stem, [])
            if ns_of(name_of[index]).startswith(NS_PREFIXES)
        ]

    def declared_scopes(line: str, *, row: bool = False, pending: bool = False) -> tuple[str, ...]:
        # Only declarations and their comma-separated continuations set scope.
        # A prose reference or a fully qualified theorem does not redirect other names.
        scopes: list[str] = []
        previous_end = None
        for match in CNLAW.finditer(line):
            prefix = line[:match.start()]
            if match[0] not in by_name and (
                SCOPE_LEAD.search(prefix)
                or (pending and not prefix.strip(" -*\t`"))
                or (row and ROW_SCOPE_LEAD.search(prefix))
                or (previous_end is not None and SCOPE_LIST_SEP.fullmatch(prefix[previous_end:]))
            ):
                scopes.append(match[0])
                previous_end = match.end()
        return tuple(dict.fromkeys(scopes))

    entries: dict[int, dict[str, str]] = {}
    docs_scanned = 0
    mapping_root = Path(root) / MAPPING_DIR
    for path_str in sorted(glob.glob(str(mapping_root / "**" / "*.md"), recursive=True)):
        path = Path(path_str)
        if path.name == "README.md":
            continue
        rel = path.relative_to(root).as_posix()
        docs_scanned += 1
        text = path.read_text(encoding="utf-8")
        lines = text.splitlines()
        declared: list[str] = []
        pending = False
        for line in lines:
            if not line.strip():
                continue
            # Table rows have their own scope. A module or namespace heading
            # can be followed by a blank line and the name on its own line.
            if not line.startswith("|"):
                declared.extend(declared_scopes(line, pending=pending))
            pending = not line.startswith("|") and bool(MODULE_HEADING.search(line))
        doc_scope = tuple(dict.fromkeys(declared))
        linked: set[int] = set()
        if not doc_scope:
            for stem in set(LEANLINK.findall(text)):
                linked.update(stem_scope(stem))

        def resolve(token: str, row_scope: tuple[str, ...]) -> str | None:
            if token in ("none", "true", "false", "some"):
                return None
            if token.startswith("CnLaw."):
                return token if token in by_name else None
            # Resolve in the most specific declared scope only. Missing and
            # ambiguous names must not borrow a description from another law.
            scope = row_scope or doc_scope
            if scope:
                exact = [prefix + "." + token for prefix in scope if prefix + "." + token in by_name]
                if exact:
                    return exact[0] if len(exact) == 1 else None
                prefixes = tuple(prefix + "." for prefix in scope)
                matches = [name_of[i] for i in short_to.get(token, ()) if name_of[i].startswith(prefixes)]
            else:
                candidates = short_to.get(token, ())
                matches = [name_of[i] for i in candidates if i in linked]
                if not matches and len(candidates) == 1:
                    return name_of[candidates[0]]
            return matches[0] if len(matches) == 1 else None

        line_index = 0
        while line_index < len(lines):
            line = lines[line_index]
            if (
                line.startswith("|")
                and line_index + 1 < len(lines)
                and TABLE_SEP.match(lines[line_index + 1])
            ):
                table_scope = tuple(dict.fromkeys(TABLE_SCOPE.findall(line)))
                row_index = line_index + 2
                trailing_row_ns: tuple[str, ...] = ()
                while row_index < len(lines) and lines[row_index].startswith("|"):
                    row = lines[row_index]
                    row_index += 1
                    explicit_row_ns = declared_scopes(row, row=True)
                    if explicit_row_ns:
                        trailing_row_ns = explicit_row_ns if "下同" in row else ()
                    row_ns = explicit_row_ns or trailing_row_ns or table_scope
                    cells = [cell.strip() for cell in row.strip().strip("|").split("|")]
                    pure: list[tuple[int, list[str]]] = []
                    colon: list[tuple[int, str, str]] = []
                    for cell_index, cell in enumerate(cells):
                        tokens = BT.findall(cell)
                        if tokens:
                            remainder = BT.sub("", cell)
                            if SEP.match(remainder):
                                pure.append((cell_index, tokens))
                            else:
                                match = COLON.match(cell)
                                if match:
                                    colon.append((cell_index, match.group(1), match.group(2)))
                    candidates: list[tuple[int, str, str]] = []
                    desc_by_cell: dict[int, str] = {}
                    used: set[int] = set()
                    if pure:
                        for cell_index, tokens in pure:
                            used.add(cell_index)
                            for token in tokens:
                                resolved = resolve(token, row_ns)
                                if resolved:
                                    candidates.append((cell_index, token, resolved))
                        for cell_index, cell in enumerate(cells):
                            if cell_index not in used:
                                desc_by_cell[cell_index] = cell
                    elif colon:
                        for cell_index, token, rest in colon:
                            used.add(cell_index)
                            resolved = resolve(token, row_ns)
                            if resolved:
                                candidates.append((cell_index, token, resolved))
                                desc_by_cell[cell_index] = rest
                        for cell_index, cell in enumerate(cells):
                            if cell_index not in used:
                                desc_by_cell[cell_index] = cell
                    if not candidates:
                        continue
                    desc_parts: list[str] = []
                    for cell_index in sorted(desc_by_cell):
                        cleaned = _clean_cell(desc_by_cell[cell_index])
                        if not cleaned or cleaned in ("—", "-", "标准", "高优先级", "中优先级", "低优先级"):
                            continue
                        if re.fullmatch(r"[0-9a-f]{8,}", cleaned):
                            continue
                        desc_parts.append(cleaned)
                    desc = "；".join(desc_parts)
                    if not (5 <= len(desc) <= 500):
                        continue
                    for _cell_index, _token, name in candidates:
                        idx = by_name[name]
                        if idx not in entries or len(desc) > len(entries[idx]["desc"]):
                            entries[idx] = {"desc": desc, "doc": rel}
                line_index = row_index
                continue
            line_index += 1
    return entries, docs_scanned


def _validate_skeleton(root: Path) -> tuple[dict[str, Any], dict[str, dict[str, Any]], list[str]]:
    try:
        skeleton = load_skeleton(root)
    except ManifestError as exc:
        raise TheoremMapError(str(exc)) from exc
    statutes_list = skeleton["statutes"]
    if not isinstance(statutes_list, list) or not statutes_list:
        raise TheoremMapError("skeleton statutes must be a non-empty list")
    statutes: dict[str, dict[str, Any]] = {}
    for statute in statutes_list:
        if not isinstance(statute, dict):
            raise TheoremMapError("skeleton contains a non-object statute")
        law_id = statute.get("law_id")
        if not isinstance(law_id, str) or not law_id or law_id in statutes:
            raise TheoremMapError(f"skeleton has an invalid or duplicate law_id {law_id!r}")
        for field in ("title_zh", "short_title", "department", "department_en", "mirror_path"):
            if not isinstance(statute.get(field), str) or not statute[field]:
                raise TheoremMapError(f"skeleton {law_id}: invalid {field}")
        if not _is_int(statute.get("article_count")) or statute["article_count"] < 0:
            raise TheoremMapError(f"skeleton {law_id}: invalid article_count")
        if not _is_int(statute.get("paragraph_count")) or statute["paragraph_count"] < 0:
            raise TheoremMapError(f"skeleton {law_id}: invalid paragraph_count")
        statutes[law_id] = statute
    totals = skeleton.get("totals")
    if not isinstance(totals, dict):
        raise TheoremMapError("skeleton totals must be an object")
    for field in ("live_statutes", "articles_and_bodies", "paragraphs", "lean_files", "public_theorems"):
        if not _is_int(totals.get(field)) or totals[field] < 0:
            raise TheoremMapError(f"skeleton totals.{field} is invalid")
    if totals["live_statutes"] != len(statutes):
        raise TheoremMapError("skeleton totals.live_statutes disagrees with statutes")
    if totals["articles_and_bodies"] != sum(s["article_count"] for s in statutes.values()):
        raise TheoremMapError("skeleton totals.articles_and_bodies disagrees with statute article counts")
    if totals["paragraphs"] != sum(s["paragraph_count"] for s in statutes.values()):
        raise TheoremMapError("skeleton totals.paragraphs disagrees with statute paragraph counts")
    departments = skeleton.get("departments")
    if not isinstance(departments, list) or not departments:
        raise TheoremMapError("skeleton departments must be a non-empty list")
    dept_order: list[str] = []
    dept_by_label: dict[str, dict[str, Any]] = {}
    for department in departments:
        if not isinstance(department, dict):
            raise TheoremMapError("skeleton department entry must be an object")
        label = department.get("department_zh")
        if not isinstance(label, str) or not label or label in dept_by_label:
            raise TheoremMapError(f"skeleton has an invalid or duplicate department {label!r}")
        if not isinstance(department.get("department_en"), str) or not department["department_en"]:
            raise TheoremMapError(f"skeleton department {label}: invalid department_en")
        if not _is_int(department.get("statutes")) or not _is_int(department.get("articles")):
            raise TheoremMapError(f"skeleton department {label}: invalid counts")
        dept_order.append(label)
        dept_by_label[label] = department
    if set(dept_order) != {s["department"] for s in statutes.values()}:
        raise TheoremMapError("skeleton departments do not match statute departments")
    for label, department in dept_by_label.items():
        matching = [s for s in statutes.values() if s["department"] == label]
        if department["statutes"] != len(matching):
            raise TheoremMapError(f"skeleton department {label}: statute count mismatch")
        if department["articles"] != sum(s["article_count"] for s in matching):
            raise TheoremMapError(f"skeleton department {label}: article count mismatch")
    return skeleton, statutes, dept_order


def _validate_coverage(records: list[dict[str, str]]) -> None:
    theorem_names: set[str] = set()
    for record in records:
        name = record["theorem"]
        if name in theorem_names:
            raise TheoremMapError(f"duplicate coverage theorem {name!r}")
        theorem_names.add(name)


def _build_progress(
    atlas: dict[str, Any],
    skeleton: dict[str, Any],
    statutes: dict[str, dict[str, Any]],
    dept_order: list[str],
    dept_by_label: dict[str, dict[str, Any]],
    records: list[dict[str, str]],
    by_name: dict[str, int],
) -> tuple[dict[str, Any], dict[str, Any]]:
    by_dept: dict[str, dict[str, Any]] = {
        label: {"laws": set(), "articles": set(), "theorems": 0} for label in dept_order
    }
    law_records: Counter[str] = Counter()
    by_node: dict[str, list[str]] = {}
    for record in records:
        statute = statutes[record["law_id"]]
        label = statute["department"]
        if label not in by_dept:
            raise TheoremMapError(f"coverage record uses unknown department {label!r}")
        bucket = by_dept[label]
        bucket["laws"].add(record["law_id"])
        bucket["articles"].add((record["law_id"], record["article"]))
        bucket["theorems"] += 1
        law_records[record["law_id"]] += 1
        node_index = by_name.get(record["theorem"])
        if node_index is None:
            raise TheoremMapError(f"coverage theorem absent from atlas: {record['theorem']}")
        if atlas["nodes"][node_index][3] != 0:
            raise TheoremMapError(f"coverage theorem is not audited: {record['theorem']}")
        node_key = str(node_index)
        if node_key in by_node:
            raise TheoremMapError(f"coverage node index collision at {node_index}")
        by_node[node_key] = [statute["short_title"], record["article"]]

    fields: dict[str, Any] = {}
    for label in dept_order:
        bucket = by_dept[label]
        department = dept_by_label[label]
        fields[label] = {
            "laws": len(bucket["laws"]),
            "lawsTotal": department["statutes"],
            "articles": len(bucket["articles"]),
            "articlesTotal": department["articles"],
            "theorems": bucket["theorems"],
        }
    for field in atlas["fields"]:
        label = field[1]
        if label not in fields:
            fields[label] = None
    for label in fields:
        if label == DEPT_PLACEHOLDER and fields[label] is not None:
            raise TheoremMapError("unexpected statute counts for the infrastructure field")

    covered_ids = set(law_records)
    totals = {
        "laws": skeleton["totals"]["live_statutes"],
        "lawsCovered": len(covered_ids),
        "articles": skeleton["totals"]["articles_and_bodies"],
        "articlesCovered": sum(len(bucket["articles"]) for bucket in by_dept.values()),
        "articlesInCoveredLaws": sum(statutes[law_id]["article_count"] for law_id in covered_ids),
        "theorems": len(records),
        "modules": len({record["module"] for record in records}),
    }
    if totals["laws"] != len(statutes):
        raise TheoremMapError("progress totals.laws disagrees with statutes")
    if totals["theorems"] != len(by_node):
        raise TheoremMapError("progress totals.theorems disagrees with mapped nodes")
    progress = {
        "asOf": skeleton.get("as_of_date"),
        "totals": totals,
        "fields": fields,
        "byNode": by_node,
    }
    return progress, totals


def build_theorem_map(root: Path = ROOT) -> tuple[list[tuple[Path, str]], dict[str, Any]]:
    root = Path(root)
    try:
        manifest = load_validated_manifest(root)
        records = load_coverage_snapshot(root)
        live_records = load_coverage_records(root)
    except ManifestError as exc:
        raise TheoremMapError(str(exc)) from exc
    _validate_coverage(records)
    _validate_coverage(live_records)
    live_by_triple = {
        (record["law_id"], record["article"], record["theorem"]): record["module"]
        for record in live_records
    }
    missing_live = sorted(
        (record["law_id"], record["article"], record["theorem"])
        for record in records
        if (record["law_id"], record["article"], record["theorem"]) not in live_by_triple
    )
    if missing_live:
        raise TheoremMapError(f"snapshot coverage records absent from live coverage: {missing_live[:3]}")
    mismatched_modules = sorted(
        record["theorem"]
        for record in records
        if live_by_triple[(record["law_id"], record["article"], record["theorem"])] != record["module"]
    )
    if mismatched_modules:
        raise TheoremMapError(
            f"snapshot coverage module disagrees with live coverage: {mismatched_modules[:3]}"
        )
    skeleton, statutes, dept_order = _validate_skeleton(root)
    dept_by_label = {d["department_zh"]: d for d in skeleton["departments"]}
    atlas = load_atlas(root)

    nodes = atlas["nodes"]
    name_of = [node[4] for node in nodes]
    by_name = {name: index for index, name in enumerate(name_of)}
    _require(len(by_name) == len(name_of), "atlas node names must be unique")

    audit_names = load_axiom_audit_names(root)
    audited_names = {node[4] for node in nodes if node[3] == 0}
    # AxiomAudit grows on every merged PR via sync-status; every audited node
    # placed in the atlas snapshot must still be present in AxiomAudit.lean.
    if not audited_names <= audit_names:
        missing_audit = sorted(audited_names - audit_names)[:3]
        raise TheoremMapError(
            "atlas audited nodes missing from AxiomAudit #print axioms names "
            f"(missing in audit={missing_audit})"
        )

    coverage_keys = {(record["law_id"], record["article"]) for record in records}
    manifest_keys = {(entry["law_id"], entry["article"]) for entry in manifest["articles"]}
    if manifest_keys != coverage_keys:
        raise TheoremMapError("manifest article keys do not equal snapshot coverage article keys")
    if manifest["totals"]["theorems"] != len(records):
        raise TheoremMapError("manifest totals.theorems disagrees with snapshot coverage records")
    missing_laws = sorted({record["law_id"] for record in records} - set(statutes))
    if missing_laws:
        raise TheoremMapError(f"coverage law ids absent from skeleton: {missing_laws[:3]}")
    for record in records:
        node_index = by_name.get(record["theorem"])
        if node_index is None:
            raise TheoremMapError(f"coverage theorem absent from atlas: {record['theorem']}")
        if nodes[node_index][3] != 0:
            raise TheoremMapError(f"coverage theorem is not audited: {record['theorem']}")
        if not record["module"].strip():
            raise TheoremMapError(f"coverage theorem has empty module: {record['theorem']}")

    progress, progress_totals = _build_progress(
        atlas, skeleton, statutes, dept_order, dept_by_label, records, by_name
    )

    short_to: dict[str, list[int]] = defaultdict(list)
    for index, name in enumerate(name_of):
        short_to[name.split(".")[-1]].append(index)
    mapping_entries, docs_scanned = parse_mapping_docs(root, name_of, by_name, short_to)
    glossary: dict[str, dict[str, str]] = {}
    for idx in sorted(mapping_entries):
        entry = mapping_entries[idx]
        glossary[name_of[idx]] = {
            "desc": entry["desc"],
            "src": "mapping",
            "doc": entry["doc"],
        }
    coverage_with_mapping = sum(1 for record in records if record["theorem"] in glossary)

    records_by_law: dict[str, list[dict[str, str]]] = defaultdict(list)
    for record in records:
        records_by_law[record["law_id"]].append(record)
    laws: list[dict[str, Any]] = []
    for statute in skeleton["statutes"]:
        law_id = statute["law_id"]
        law_records = records_by_law.get(law_id, [])
        base = {
            "id": law_id,
            "short": statute["short_title"],
            "title": statute["title_zh"],
            "dept": statute["department"],
            "deptEn": statute["department_en"],
            "effective": statute.get("effective_date"),
            "articleCount": statute["article_count"],
        }
        if not law_records:
            laws.append({**base, "arts": [], "covered": False})
            continue
        grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
        for record in law_records:
            grouped[record["article"]].append(
                {
                    "idx": by_name[record["theorem"]],
                    "name": record["theorem"],
                    "short": record["theorem"].split(".")[-1],
                }
            )
        art_list: list[dict[str, Any]] = []
        for article in sorted(grouped, key=lambda value: (int(value), value)):
            theorems = sorted(grouped[article], key=lambda item: item["name"])
            art_list.append({"n": article, "ths": theorems})
        laws.append({**base, "arts": art_list, "covered": True})

    covered_laws = sum(1 for law in laws if law["covered"])
    if covered_laws != len(records_by_law):
        raise TheoremMapError("coverage law ids were not matched in skeleton order")
    if len(laws) != skeleton["totals"]["live_statutes"]:
        raise TheoremMapError("laws list does not match skeleton live statutes")

    law_text: dict[str, dict[str, Any]] = {}
    for entry in manifest["articles"]:
        key = f"{entry['law_id']}:{entry['article']}"
        law_text[key] = {
            "header": entry["header"],
            "sourceFile": entry["source_file"],
            "sourceLine": entry["source_line"],
            "sourceSha256": entry["source_sha256"],
            "textSha256": entry["text_sha256"],
            "paragraphs": [
                {"no": paragraph["no"], "text": paragraph["text"], "items": list(paragraph["items"])}
                for paragraph in entry["paragraphs"]
            ],
        }
    if set(law_text) != {f"{law_id}:{article}" for law_id, article in coverage_keys}:
        raise TheoremMapError("lawText keys do not equal coverage keys")

    outs: dict[int, list[int]] = defaultdict(list)
    ins: dict[int, list[int]] = defaultdict(list)
    for a, b in atlas["edges"]:
        outs[a].append(b)
        ins[b].append(a)
    related: set[int] = {by_name[record["theorem"]] for record in records}
    queue = list(related)
    head = 0
    while head < len(queue):
        current = queue[head]
        head += 1
        for parent in ins[current]:
            if parent not in related:
                related.add(parent)
                queue.append(parent)
    rel_status = Counter(nodes[index][3] for index in related)

    module_count = len({record["module"] for record in records})
    modules = {
        record["theorem"]: record["module"]
        for record in sorted(records, key=lambda item: item["theorem"])
    }
    stats: dict[str, Any] = {
        "asOf": skeleton.get("as_of_date"),
        "atlasNodes": len(nodes),
        "atlasAudited": atlas["meta"]["audited"],
        "atlasDefs": atlas["meta"]["defs"],
        "atlasExtra": atlas["meta"]["extraTheorems"],
        "atlasEdges": atlas["meta"]["edges"],
        "atlasEdgesAuditedOnly": atlas["meta"]["edgesAuditedOnly"],
        "atlasFields": len(atlas["fields"]),
        "atlasRoutes": len(atlas["routes"]),
        "lawsTotal": progress_totals["laws"],
        "lawsCovered": covered_laws,
        "lawsUnmodeled": len(laws) - covered_laws,
        "articlesTotal": progress_totals["articles"],
        "articlesCovered": len(law_text),
        "theorems": len(records),
        "modules": module_count,
        "glossaryNodes": len(glossary),
        "glossaryMappingNodes": len(glossary),
        "coverageWithMapping": coverage_with_mapping,
        "coverageWithoutDesc": len(records) - coverage_with_mapping,
        "relatedNodes": len(related),
        "relatedDefs": rel_status[1],
        "relatedAudited": rel_status[0],
        "relatedExtra": rel_status[2],
        "mappingDocsScanned": docs_scanned,
        "mappingDocsWithEntries": len({entry["doc"] for entry in mapping_entries.values()}),
        "lawTextEmbedded": len(law_text),
        "paragraphsEmbedded": manifest["totals"]["paragraphs"],
        "itemsEmbedded": manifest["totals"]["items"],
        "pinnedMirrorCommit": manifest["pinned_mirror_commit"],
        "manifestContentSha256": manifest["content_sha256"],
        "coverageSha256": manifest["coverage_sha256"],
        "skeletonSha256": manifest["skeleton_sha256"],
    }
    explain = {
        "asOf": skeleton.get("as_of_date"),
        "stats": stats,
        "modules": modules,
        "glossary": glossary,
        "laws": laws,
        "lawText": law_text,
    }

    progress_text = (
        "/* generated by scripts/theorem_map_build.py — do not hand-edit */\n"
        "window.PROGRESS = "
        + json.dumps(progress, ensure_ascii=False, separators=(",", ":"))
        + ";\n"
    )
    explain_text = (
        "/* generated by scripts/theorem_map_build.py — do not hand-edit */\n"
        "window.EXPLAIN = "
        + json.dumps(explain, ensure_ascii=False, separators=(",", ":"))
        + ";\n"
    )
    outputs = [
        (root / PROGRESS_REL, progress_text),
        (root / EXPLAIN_REL, explain_text),
    ]
    return outputs, stats


_RAW_DEFECT_ENUM_RE = re.compile(
    r"\b(legislativeDefect|interpretiveGap|constructiveLeave|falsePositive)\b"
)
_VERIFY_STAGE_TOPIC_RE = re.compile(r"verify_all\.py[^\n]*--stage\s+topic\b")
_LEAN_NS_RE = re.compile(r"^\s*namespace\s+([A-Za-z_][A-Za-z0-9_.']*)", re.M)


def _extract_doc_declared_scopes(text: str, by_name: dict[str, int]) -> tuple[tuple[str, ...], tuple[str, ...], bool]:
    """Return (doc_scopes, row_scopes, has_theorem_table) using the same rules as `parse_mapping_docs`."""
    def _scopes_on_line(line: str, *, row: bool = False, pending: bool = False) -> tuple[str, ...]:
        scopes: list[str] = []
        previous_end = None
        for match in CNLAW.finditer(line):
            prefix = line[: match.start()]
            if match[0] not in by_name and (
                SCOPE_LEAD.search(prefix)
                or (pending and not prefix.strip(" -*\t`"))
                or (row and ROW_SCOPE_LEAD.search(prefix))
                or (previous_end is not None and SCOPE_LIST_SEP.fullmatch(prefix[previous_end:]))
            ):
                scopes.append(match[0])
                previous_end = match.end()
        return tuple(dict.fromkeys(scopes))

    lines = text.splitlines()
    declared: list[str] = []
    row_declared: list[str] = []
    pending = False
    for line in lines:
        if not line.strip():
            continue
        if not line.startswith("|"):
            declared.extend(_scopes_on_line(line, pending=pending))
        pending = not line.startswith("|") and bool(MODULE_HEADING.search(line))

    has_theorem_table = False
    idx = 0
    while idx < len(lines):
        line = lines[idx]
        if line.startswith("|") and idx + 1 < len(lines) and TABLE_SEP.match(lines[idx + 1]):
            row_declared.extend(TABLE_SCOPE.findall(line))
            row_idx = idx + 2
            while row_idx < len(lines) and lines[row_idx].startswith("|"):
                row = lines[row_idx]
                row_idx += 1
                row_declared.extend(_scopes_on_line(row, row=True))
                cells = [c.strip() for c in row.strip().strip("|").split("|")]
                for cell in cells:
                    tokens = BT.findall(cell)
                    if tokens:
                        rem = BT.sub("", cell)
                        if SEP.match(rem) or COLON.match(cell):
                            if any(t not in ("none", "true", "false", "some") for t in tokens):
                                has_theorem_table = True
            idx = row_idx
            continue
        idx += 1

    return tuple(dict.fromkeys(declared)), tuple(dict.fromkeys(row_declared)), has_theorem_table


def _topic_changed_paths(root: Path, base: str) -> list[str]:
    """List repo-relative added/modified paths from `base` (committed + uncommitted + untracked)."""
    base_sha = subprocess.check_output(
        ["git", "rev-parse", "--verify", "--end-of-options", f"{base}^{{commit}}"],
        cwd=root,
        text=True,
    ).strip()
    committed_and_wt = subprocess.check_output(
        ["git", "diff", "--name-only", "--diff-filter=AM", base_sha],
        cwd=root,
        text=True,
    ).splitlines()
    untracked = subprocess.check_output(
        ["git", "ls-files", "--others", "--exclude-standard"],
        cwd=root,
        text=True,
    ).splitlines()
    paths = sorted({p.strip().replace("\\", "/") for p in (*committed_and_wt, *untracked) if p.strip()})
    return paths


def check_topic_mapping_bindings(
    root: Path,
    base: str,
    *,
    changed_paths: list[str] | None = None,
) -> tuple[list[str], dict[str, Any]]:
    """Fail-closed incremental validation of changed mapping docs & semantic coverage shards.

    Catches the exact post-merge theorem-map defects that bypass regular Lean builds:
    1. Missing `模块 ...` / `命名空间 ...` scope declaration (`SCOPE_LEAD`) in Chinese mapping docs
    2. Zero theorem bindings (e.g., module path != Lean `namespace`, causing 0/N silent loss)
    3. Cross-law theorem binding theft / collision outside declared scope
    4. Changed `data/semantic_coverage/*.json` theorems missing from live Lean declarations or
       dropped by the PR's changed Chinese mapping doc
    5. Mapping hygiene regressions (`verify_all.py --stage topic` missing `--base`, raw English
       defect enum names leaked into Chinese mapping docs)
    """
    import sync_registry  # noqa: E402

    paths = _topic_changed_paths(root, base) if changed_paths is None else sorted(changed_paths)
    zh_mappings = [
        p for p in paths
        if p.startswith("docs/mapping/") and p.endswith(".md") and Path(p).name != "README.md" and (root / p).is_file()
    ]
    en_mappings = [
        p for p in paths
        if p.startswith("docs/en/mapping/") and p.endswith(".md") and Path(p).name != "README.md" and (root / p).is_file()
    ]
    cov_shards = [
        p for p in paths
        if p.startswith("data/semantic_coverage/") and p.endswith(".json") and (root / p).is_file()
    ]
    changed_lean = [
        p for p in paths
        if (p.startswith("CnLaw/Semantics/") or p.startswith("CnLaw/Findings/"))
        and p.endswith(".lean")
        and (root / p).is_file()
    ]

    summary: dict[str, Any] = {
        "zh_mappings_checked": len(zh_mappings),
        "en_mappings_checked": len(en_mappings),
        "coverage_shards_checked": len(cov_shards),
        "bound_by_doc": {},
    }
    if not zh_mappings and not en_mappings and not cov_shards:
        return [], summary

    live_theorems = sorted(set(sync_registry.discover_public_theorems(root)))
    by_name = {name: idx for idx, name in enumerate(live_theorems)}
    short_to: dict[str, list[int]] = defaultdict(list)
    for idx, name in enumerate(live_theorems):
        short_to[name.split(".")[-1]].append(idx)

    entries, _ = parse_mapping_docs(root, live_theorems, by_name, short_to)

    topic_namespaces: set[str] = set()
    for rel in changed_lean:
        src = (root / rel).read_text(encoding="utf-8", errors="replace")
        for ns in _LEAN_NS_RE.findall(src):
            topic_namespaces.add(ns)

    errors: list[str] = []

    for rel in zh_mappings:
        text = (root / rel).read_text(encoding="utf-8")
        doc_scope, row_scope, has_table = _extract_doc_declared_scopes(text, by_name)
        all_scopes = tuple(dict.fromkeys((*doc_scope, *row_scope)))
        bound_names = sorted(live_theorems[idx] for idx, entry in entries.items() if entry["doc"] == rel)
        summary["bound_by_doc"][rel] = len(bound_names)

        if has_table and not all_scopes:
            hint = f" (detected Lean namespaces: {sorted(topic_namespaces)[:4]})" if topic_namespaces else ""
            errors.append(
                f"{rel}: missing explicit scope declaration (`模块 ...` / `命名空间 ...`) required by "
                f"theorem_map_build.py{hint}; add `模块 CnLaw.Semantics.<...>，命名空间 <Namespace>` near the top."
            )

        if has_table and len(bound_names) == 0:
            hint = f"; detected Lean namespaces in PR: {sorted(topic_namespaces)[:4]}" if topic_namespaces else ""
            errors.append(
                f"{rel}: theorem_map_build.py bound 0 theorems (declared scope={list(all_scopes)}{hint}). "
                f"Ensure `命名空间` matches the actual Lean `namespace` enclosing the public theorems."
            )

        if all_scopes and bound_names:
            explicit_full = set(CNLAW.findall(text))
            prefixes = tuple(s + "." for s in all_scopes)
            foreign = [
                n for n in bound_names
                if not n.startswith(prefixes) and n not in explicit_full
            ]
            if foreign:
                errors.append(
                    f"{rel}: bound theorems outside declared scope {list(all_scopes)} "
                    f"(cross-law collision risk): {foreign[:5]}"
                )

    # Hygiene checks across both Chinese and English changed mapping docs
    for rel in (*zh_mappings, *en_mappings):
        text = (root / rel).read_text(encoding="utf-8")
        in_fence = False
        for lineno, line in enumerate(text.splitlines(), 1):
            stripped = line.lstrip()
            if stripped.startswith(("```", "~~~")):
                in_fence = not in_fence
                continue
            if _VERIFY_STAGE_TOPIC_RE.search(line) and not any(
                flag in line for flag in ("--base", "--ci", "--no-base")
            ):
                errors.append(
                    f"{rel}:{lineno}: `verify_all.py --stage topic` is missing `--base origin/main`."
                )
            if not in_fence and rel.startswith("docs/mapping/"):
                m = _RAW_DEFECT_ENUM_RE.search(line)
                if m:
                    errors.append(
                        f"{rel}:{lineno}: raw English defect enum {m.group(1)!r} in Chinese mapping doc; "
                        f"use plain Chinese wording (立法技术瑕疵 / 待补解释空白 / 立法有意留白)."
                    )

    # Check changed coverage shards against live theorems and PR mapping bindings
    bound_set = {live_theorems[idx] for idx in entries}
    for rel in cov_shards:
        try:
            payload = json.loads((root / rel).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"{rel}: invalid JSON: {exc}")
            continue
        if not isinstance(payload, list):
            errors.append(f"{rel}: expected a JSON array of coverage records")
            continue
        missing_live: list[str] = []
        unbound: list[str] = []
        for item in payload:
            if not isinstance(item, dict):
                continue
            thm = item.get("theorem")
            if not isinstance(thm, str) or not thm:
                continue
            if thm not in by_name:
                missing_live.append(thm)
            elif zh_mappings and thm not in bound_set:
                unbound.append(thm)
        if missing_live:
            errors.append(f"{rel}: registered theorems absent from live Lean declarations: {missing_live[:5]}")
        if unbound:
            errors.append(
                f"{rel}: {len(unbound)} registered theorem(s) were not bound by any Chinese mapping doc "
                f"(first 5: {unbound[:5]}); check `模块`/`命名空间` header and table theorem names."
            )

    return errors, summary


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Build or verify the production theorem-map data assets")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="Validate sources and verify generated assets are current")
    mode.add_argument("--write", action="store_true", help="Validate sources and write generated assets")
    mode.add_argument(
        "--check-topic",
        action="store_true",
        help="Incrementally validate changed docs/mapping/ scope headers, theorem bindings, and coverage shards",
    )
    parser.add_argument(
        "--base",
        help="Comparison Git commit or ref (required with --check-topic)",
    )
    args = parser.parse_args(argv)
    if args.check_topic:
        if not args.base:
            parser.error("--check-topic requires --base <commit-or-ref>")
        try:
            errors, summary = check_topic_mapping_bindings(ROOT, args.base)
        except (subprocess.CalledProcessError, OSError, TheoremMapError) as exc:
            print(f"Topic mapping binding check failed: {exc}", file=sys.stderr)
            return 1
        if errors:
            for err in errors:
                print(f"ERROR: {err}", file=sys.stderr)
            return 1
        print(
            f"Topic mapping binding check passed "
            f"(zh_mappings={summary['zh_mappings_checked']}, "
            f"en_mappings={summary['en_mappings_checked']}, "
            f"coverage_shards={summary['coverage_shards_checked']}, "
            f"bound={summary['bound_by_doc']})."
        )
        return 0
    if args.base:
        parser.error("--base is only valid with --check-topic")
    try:
        outputs, stats = build_theorem_map(ROOT)
        if args.write:
            from generation.site_output import write_if_changed

            for path, text in outputs:
                if write_if_changed(path, text):
                    print(f"Wrote {path.relative_to(ROOT)}")
            print(
                f"Theorem map assets written: {stats['lawsCovered']}/{stats['lawsTotal']} laws, "
                f"{stats['articlesCovered']} articles, {stats['theorems']} theorems"
            )
            return 0
        stale = [str(path.relative_to(ROOT)) for path, text in outputs if not path.is_file() or path.read_bytes() != text.encode("utf-8")]
        if stale:
            print("Out-of-date theorem map assets: " + ", ".join(stale), file=sys.stderr)
            return 1
        print(
            f"Theorem map check passed: {stats['lawsCovered']}/{stats['lawsTotal']} laws, "
            f"{stats['articlesCovered']}/{stats['articlesTotal']} article texts, "
            f"{stats['theorems']} theorems, {stats['coverageWithoutDesc']} mapping placeholders"
        )
        return 0
    except TheoremMapError as exc:
        print(f"Theorem map build failed: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
