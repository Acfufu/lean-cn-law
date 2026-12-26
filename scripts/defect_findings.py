#!/usr/bin/env python3
"""Conflict-free defect findings & proof-link shard validator, Swarm worklist partitioner,
and verbatim-quote shard scaffolder for LEAN-CHINA-LAW.

Eliminates merge hotspots on `results/faults.json`, `results/national_300_semantic_audit/proof_index_part_{a,b}.json`,
and `results/unified_defects_ledger.json` by letting concurrent contributors and multi-worker Swarms
register newly discovered statutory conflicts (`findings`) and attach Lean 4 counterexample/patch
proofs (`proof_links`) in isolated per-statute shards under `data/defect_findings/<shard>.json`.

CLI modes:
  1. Fast fail-closed shard check (<0.5s pure Python):
       python scripts/defect_findings.py --check [--root <dir>] [--json]
  2. Disjoint statute-grouped unproved defect worklist & N-worker Swarm partitioner:
       python scripts/defect_findings.py --unproved [--department <dept>] [--law <cn_XX_YYY>] [--shard K/N] [--json]
  3. Verbatim-quote pre-filled shard skeleton generator:
       python scripts/defect_findings.py --scaffold-shard <name> --from-candidate <channel>:<id> [--write]
       python scripts/defect_findings.py --scaffold-shard <name> --law <cn_XX_YYY> --article <key> [--write]
  4. Unregistered `Interpretation.DisagreeOn` divergence theorem discovery helper:
       python scripts/defect_findings.py --discover [--department <dept>] [--law <cn_XX_YYY>] [--json]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import build_defect_ledger as bdl  # noqa: E402
import sync_registry  # noqa: E402
from build_defect_ledger import (  # noqa: E402
    ALLOWED_PROOF_LINK_CHANNELS,
    DEFECT_SHARD_SCHEMA,
    DEFECT_SHARDS_REL,
    DEPARTMENT_META,
    DEPARTMENT_ORDER,
    FINDING_ID_RE,
    LEDGER_OUTPUT_REL,
    SHARD_FILENAME_RE,
    TOPIC_LABELS,
    _format_article_keys_zh,
    _live_articles,
    _normalize_article_keys,
    _statutes,
    extract_verified_article_texts,
    load_and_validate_defect_shards,
    normalize_law_name,
)

SHARD_SPEC_RE = re.compile(r"^([1-9]\d*)/([1-9]\d*)$")

DEPT_EN_SHORT_TO_ZH: dict[str, str] = {
    "Constitution": "宪法",
    "Constitutional": "宪法相关法",
    "CivilCommercial": "民法商法",
    "Administrative": "行政法",
    "Economic": "经济法",
    "Social": "社会法",
    "Ecology": "生态环境法",
    "Criminal": "刑法",
    "Procedural": "诉讼与非诉讼程序法",
}
ZH_TO_DEPT_EN_SHORT: dict[str, str] = {v: k for k, v in DEPT_EN_SHORT_TO_ZH.items()}


def resolve_department_filter(raw_dept: str) -> str:
    """Resolve English short ID, English label, slug, or Chinese department name to canonical Chinese department."""
    cleaned = (raw_dept or "").strip()
    if cleaned in DEPARTMENT_META:
        return cleaned
    if cleaned in DEPT_EN_SHORT_TO_ZH:
        return DEPT_EN_SHORT_TO_ZH[cleaned]
    lowered = cleaned.lower()
    for zh, meta in DEPARTMENT_META.items():
        if lowered in {str(meta["slug"]).lower(), str(meta["en"]).lower()}:
            return zh
    for en_short, zh in DEPT_EN_SHORT_TO_ZH.items():
        if lowered == en_short.lower():
            return zh
    valid_opts = sorted(list(DEPT_EN_SHORT_TO_ZH.keys()) + list(DEPARTMENT_ORDER))
    raise ValueError(f"Unknown department {raw_dept!r}; choose from {', '.join(valid_opts)}")


def parse_shard_spec(spec: str) -> tuple[int, int]:
    m = SHARD_SPEC_RE.fullmatch((spec or "").strip())
    if not m:
        raise ValueError(f"Invalid --shard {spec!r}; expected K/N with 1 <= K <= N (e.g. 1/24)")
    k, n = int(m.group(1)), int(m.group(2))
    if k < 1 or k > n:
        raise ValueError(f"Invalid --shard {spec!r}; worker index K={k} must satisfy 1 <= K <= N={n}")
    return k, n


def check_shards(root: Path = ROOT) -> dict[str, Any]:
    """Validate all `data/defect_findings/*.json` shards fail-closed and return summary metrics."""
    t0 = time.perf_counter()
    bundle = load_and_validate_defect_shards(root)
    elapsed_ms = round((time.perf_counter() - t0) * 1000.0, 2)
    return {
        "ok": True,
        "schema": DEFECT_SHARD_SCHEMA,
        "shards_dir": DEFECT_SHARDS_REL.as_posix(),
        "shard_count": len(bundle["shards"]),
        "shards": bundle["shards"],
        "findings_count": len(bundle["findings"]),
        "proof_links_count": len(bundle["proof_links"]),
        "elapsed_ms": elapsed_ms,
    }


def _load_active_ledger(root: Path) -> dict[str, Any]:
    shards_dir = root / DEFECT_SHARDS_REL
    has_shards = shards_dir.is_dir() and any(shards_dir.glob("*.json"))
    ledger_path = root / LEDGER_OUTPUT_REL
    if not has_shards and ledger_path.is_file():
        return json.loads(ledger_path.read_text(encoding="utf-8"))
    return bdl.build_ledger(root)


def _build_statute_title_index(statutes: dict[str, dict[str, Any]]) -> dict[str, dict[str, Any]]:
    by_norm_title: dict[str, dict[str, Any]] = {}
    for row in statutes.values():
        by_norm_title[normalize_law_name(row["short_title"])] = row
        by_norm_title[normalize_law_name(row["title_zh"])] = row
    return by_norm_title


def collect_unproved_worklist(
    root: Path = ROOT,
    *,
    department: str | None = None,
    law_id: str | None = None,
    shard: str | tuple[int, int] | None = None,
    workers: int = 24,
) -> dict[str, Any]:
    """Extract all unproved `candidate_to_review` items, map national laws to `cn_XX_YYY`,
    and partition deterministically into `N` disjoint statute-grouped worker queues."""
    statutes = _statutes(root)
    by_norm_title = _build_statute_title_index(statutes)

    dept_zh_filter: str | None = None
    if department:
        dept_zh_filter = resolve_department_filter(department)
    if law_id:
        if law_id not in statutes:
            raise ValueError(f"Unknown national law_id {law_id!r}")

    selected_worker: int | None = None
    total_workers = workers
    if shard is not None:
        if isinstance(shard, str):
            selected_worker, total_workers = parse_shard_spec(shard)
        else:
            selected_worker, total_workers = shard
            if selected_worker < 1 or selected_worker > total_workers:
                raise ValueError(f"Invalid shard tuple {shard!r}")
    if total_workers < 1:
        raise ValueError(f"workers must be >= 1 (got {total_workers})")

    ledger = _load_active_ledger(root)
    unproved_items: list[dict[str, Any]] = []
    for item in ledger.get("items", []):
        if item.get("review_bucket") != "candidate_to_review" or item.get("has_lean_proof"):
            continue
        channels = list(item.get("source_channels") or [])
        is_subnational_only = bool(channels) and set(channels) <= {"ji_static_audit", "admin_regs_z3"}
        norm_law = normalize_law_name(str(item.get("law") or ""))
        matched_statute = None if is_subnational_only else by_norm_title.get(norm_law)

        item_dept_zh = matched_statute["department"] if matched_statute else str(item.get("department") or "")
        item_dept_en = (
            matched_statute["department_en"]
            if matched_statute
            else ZH_TO_DEPT_EN_SHORT.get(item_dept_zh, str(item.get("department_en") or ""))
        )
        mapped_law_id = matched_statute["law_id"] if matched_statute else None

        if dept_zh_filter and item_dept_zh != dept_zh_filter:
            continue
        if law_id and mapped_law_id != law_id:
            continue

        if mapped_law_id:
            statute_group_key = mapped_law_id
        else:
            digest = hashlib.sha256(norm_law.encode("utf-8")).hexdigest()[:8]
            prefix = "ji" if "ji_static_audit" in channels else "subnat"
            statute_group_key = f"{prefix}_{digest}"

        # Choose primary linkable upstream (channel, id) for proof_links
        linkable = [
            s for s in (item.get("source_ids") or []) if s.get("channel") in ALLOWED_PROOF_LINK_CHANNELS
        ]
        primary_src = linkable[0] if linkable else (item.get("source_ids") or [{"channel": "", "id": item["primary_id"]}])[0]
        target_channel = str(primary_src.get("channel") or "")
        target_id = str(primary_src.get("id") or item["primary_id"])

        unproved_items.append(
            {
                "ledger_id": item["id"],
                "primary_id": item["primary_id"],
                "target_channel": target_channel,
                "target_id": target_id,
                "candidate_ref": f"{target_channel}:{target_id}" if target_channel else target_id,
                "statute_key": statute_group_key,
                "law_id": mapped_law_id,
                "is_national_300": mapped_law_id is not None,
                "law": item["law"],
                "articles": list(item.get("articles") or []),
                "citation_zh": item["citation_zh"],
                "department": item_dept_zh,
                "department_en": item_dept_en,
                "topic_class": item["topic_class"],
                "priority": item.get("priority", "standard"),
                "title_zh": item["title_zh"],
                "quote": item.get("quote", ""),
                "recommended_shard": f"data/defect_findings/{statute_group_key}.json",
            }
        )

    # Group strictly along whole-statute boundaries for 0% file collision across workers
    groups_map: dict[str, dict[str, Any]] = {}
    for rec in unproved_items:
        sk = rec["statute_key"]
        grp = groups_map.setdefault(
            sk,
            {
                "statute_key": sk,
                "law_id": rec["law_id"],
                "is_national_300": rec["is_national_300"],
                "law": rec["law"],
                "department": rec["department"],
                "department_en": rec["department_en"],
                "recommended_shard": rec["recommended_shard"],
                "item_count": 0,
                "high_priority_count": 0,
                "items": [],
            },
        )
        grp["items"].append(rec)
        grp["item_count"] += 1
        if rec["priority"] == "high":
            grp["high_priority_count"] += 1

    for grp in groups_map.values():
        grp["items"].sort(
            key=lambda r: (
                0 if r["priority"] == "high" else 1,
                r["articles"][0] if r["articles"] else 999999,
                r["candidate_ref"],
            )
        )

    # Greedy LPT load balancing across 1..total_workers keeping whole statutes intact
    ordered_groups = sorted(
        groups_map.values(),
        key=lambda g: (-g["item_count"], -g["high_priority_count"], g["statute_key"]),
    )
    buckets: list[dict[str, Any]] = [
        {
            "worker": w,
            "total_workers": total_workers,
            "item_count": 0,
            "statute_count": 0,
            "statute_keys": [],
            "law_ids": [],
            "statutes": [],
        }
        for w in range(1, total_workers + 1)
    ]
    for grp in ordered_groups:
        target_bucket = min(
            buckets,
            key=lambda b: (b["item_count"], b["statute_count"], b["worker"]),
        )
        target_bucket["statutes"].append(grp)
        target_bucket["statute_keys"].append(grp["statute_key"])
        if grp["law_id"]:
            target_bucket["law_ids"].append(grp["law_id"])
        target_bucket["item_count"] += grp["item_count"]
        target_bucket["statute_count"] += 1

    national_count = sum(1 for r in unproved_items if r["is_national_300"])
    subnational_count = len(unproved_items) - national_count

    payload: dict[str, Any] = {
        "total_unproved": len(unproved_items),
        "national_unproved": national_count,
        "subnational_unproved": subnational_count,
        "statute_group_count": len(ordered_groups),
        "total_workers": total_workers,
        "filters": {
            "department": dept_zh_filter,
            "law_id": law_id,
            "shard": f"{selected_worker}/{total_workers}" if selected_worker is not None else None,
        },
    }
    if selected_worker is not None:
        chosen = buckets[selected_worker - 1]
        payload["selected_queue"] = chosen
        payload["items"] = [it for st in chosen["statutes"] for it in st["items"]]
    else:
        payload["worker_queues"] = buckets
        payload["items"] = unproved_items
    return payload


def _resolve_shard_output_path(root: Path, shard_name: str) -> Path:
    cleaned = (shard_name or "").strip().replace("\\", "/")
    if not cleaned:
        raise ValueError("Shard name must be non-empty")
    p = Path(cleaned)
    if p.is_absolute():
        out = p if p.suffix == ".json" else p.with_suffix(".json")
    elif "/" in cleaned:
        rel = p if p.suffix == ".json" else p.with_suffix(".json")
        out = root / rel
    else:
        fname = cleaned if cleaned.endswith(".json") else f"{cleaned}.json"
        if not SHARD_FILENAME_RE.fullmatch(fname):
            raise ValueError(f"Invalid shard name {shard_name!r}")
        out = root / DEFECT_SHARDS_REL / fname
    if not SHARD_FILENAME_RE.fullmatch(out.name):
        raise ValueError(f"Invalid shard filename {out.name!r}")
    return out


def _lookup_upstream_candidate(root: Path, channel: str, target_id: str) -> dict[str, Any]:
    if channel not in ALLOWED_PROOF_LINK_CHANNELS:
        raise ValueError(
            f"Unsupported candidate channel {channel!r}; expected one of {list(ALLOWED_PROOF_LINK_CHANNELS)}"
        )
    if channel == "national_semantic_300":
        p = root / "reports" / "national_300_semantic_audit" / "survived_candidates.jsonl"
        if p.is_file():
            for line in p.read_text(encoding="utf-8").splitlines():
                if not line.strip():
                    continue
                row = json.loads(line)
                if str(row.get("id", "")).strip() == target_id:
                    law = normalize_law_name(str(row.get("short_title") or row.get("title") or ""))
                    dept = bdl.canonical_department(str(row.get("department", "")), law=law)
                    return {
                        "channel": channel,
                        "id": target_id,
                        "law": law,
                        "department": dept,
                        "quote": str(row.get("quote") or "").strip(),
                        "counterexample_zh": str(row.get("counterexample") or "").strip(),
                    }
    elif channel in {"national_z3_300", "admin_regs_z3"}:
        rel = (
            Path("results") / "national_300_z3" / "z3_findings.json"
            if channel == "national_z3_300"
            else Path("results") / "admin_regs_z3" / "z3_findings.json"
        )
        p = root / rel
        if p.is_file():
            doc = json.loads(p.read_text(encoding="utf-8"))
            for row in doc.get("findings", []):
                if str(row.get("id", "")).strip() == target_id:
                    cit = str(row.get("citation_zh", "")).strip()
                    law, _ = bdl.parse_primary_law_and_articles(cit)
                    dept = bdl.canonical_department(str(row.get("department", "")), law=law)
                    return {
                        "channel": channel,
                        "id": target_id,
                        "law": law,
                        "department": dept,
                        "quote": str(row.get("words") or "").strip(),
                        "counterexample_zh": "",
                    }
    elif channel in {"national_static_300", "ji_static_audit"}:
        rel = (
            Path("results") / "national_310" / "faults.jsonl"
            if channel == "national_static_300"
            else Path("results") / "ji_static_audit" / "faults.jsonl"
        )
        p = root / rel
        if p.is_file():
            for line in p.read_text(encoding="utf-8").splitlines():
                if not line.strip():
                    continue
                row = json.loads(line)
                if str(row.get("id", "")).strip() == target_id:
                    cit = str(row.get("citation", "")).strip()
                    law, _ = bdl.parse_primary_law_and_articles(cit)
                    dept = bdl.canonical_department(str(row.get("department", "")), law=law)
                    return {
                        "channel": channel,
                        "id": target_id,
                        "law": law,
                        "department": dept,
                        "quote": str(row.get("words") or "").strip(),
                        "counterexample_zh": "",
                    }
    raise ValueError(f"Candidate {channel}:{target_id} not found in upstream dataset")


def scaffold_shard(
    root: Path = ROOT,
    *,
    shard_name: str,
    from_candidate: str | None = None,
    law_id: str | None = None,
    articles: list[str] | None = None,
    lean_file: str | None = None,
    theorems: list[str] | None = None,
    patch_theorems: list[str] | None = None,
    topic_class: str = "obligation_or_ambiguity_gap",
    priority: str = "standard",
    write: bool = False,
) -> tuple[dict[str, Any], Path]:
    """Build (and optionally write) a pre-populated Schema v1 shard skeleton with verbatim quote."""
    if bool(from_candidate) == bool(law_id):
        raise ValueError("Specify exactly one of --from-candidate <channel>:<id> or --law <cn_XX_YYY> --article <n>")

    out_path = _resolve_shard_output_path(root, shard_name)
    stem_slug = re.sub(r"[^a-z0-9_-]+", "_", out_path.stem.lower()).strip("_") or "finding_shard"

    if from_candidate:
        if ":" not in from_candidate:
            raise ValueError(
                f"Invalid --from-candidate {from_candidate!r}; expected <channel>:<id> (e.g. national_semantic_300:abc123def456)"
            )
        ch, tid = from_candidate.split(":", 1)
        cand = _lookup_upstream_candidate(root, ch.strip(), tid.strip())
        dept_en = ZH_TO_DEPT_EN_SHORT.get(cand["department"], "Administrative")
        default_file = f"CnLaw/Findings/NationalAudit/{dept_en}.lean"
        chosen_file = lean_file or default_file
        mod_prefix = chosen_file.removesuffix(".lean").replace("/", ".")
        chosen_thms = list(theorems) if theorems else [f"{mod_prefix}.cand_{cand['id']}_witness"]
        quote_hint = cand["quote"]
        counter_zh = cand["counterexample_zh"] or (
            f"反例情景：针对条文“{quote_hint[:40]}”的具体冲突或边界算例（请替换为与定理一致的中文场景）。"
            if quote_hint
            else "反例情景：请填写与形式化定理一致的具体中文算例或事实场景。"
        )
        link_entry: dict[str, Any] = {
            "target_channel": cand["channel"],
            "target_id": cand["id"],
            "lean_file": chosen_file,
            "lean_theorems": chosen_thms,
            "counterexample_zh": counter_zh,
        }
        if patch_theorems:
            link_entry["patch_theorems"] = list(patch_theorems)
        doc = {
            "schema": DEFECT_SHARD_SCHEMA,
            "findings": [],
            "proof_links": [link_entry],
        }
    else:
        assert law_id is not None
        statutes = _statutes(root)
        statute = statutes.get(law_id)
        if statute is None:
            raise ValueError(f"Unknown national law_id {law_id!r}")
        if not articles:
            raise ValueError("--law requires at least one --article <key>")
        live = _live_articles(root, statute)
        art_keys, _ = _normalize_article_keys(articles, where="--article", live_keys=live)
        verified_pool = extract_verified_article_texts(root, law_id=law_id, article_keys=art_keys, statutes_cache=statutes)
        verbatim_quote = verified_pool["sample_quote"]
        if not verbatim_quote:
            raise ValueError(f"No verbatim statutory quote found for {law_id} article(s) {art_keys}")
        if topic_class not in TOPIC_LABELS:
            raise ValueError(f"Invalid topic_class {topic_class!r}")
        if priority not in {"high", "standard"}:
            raise ValueError(f"Invalid priority {priority!r}")

        dept_en = statute["department_en"]
        art_slug = "_".join(art_keys)
        suffix_slug = "finding" if stem_slug == law_id.lower() else stem_slug
        raw_id = f"{law_id}_art{art_slug}_{suffix_slug}"
        raw_id = re.sub(r"[^a-z0-9_-]+", "_", raw_id.lower()).strip("_-")
        if len(raw_id) < 3:
            raw_id = f"{raw_id}_finding"
        raw_id = raw_id[:64].rstrip("_-")
        if not FINDING_ID_RE.fullmatch(raw_id):
            raw_id = f"finding_{law_id}_art{art_slug}"[:64]

        chosen_file = lean_file or f"CnLaw/Semantics/{dept_en}/{law_id.upper()}/Conflict.lean"
        mod_prefix = chosen_file.removesuffix(".lean").replace("/", ".")
        chosen_thms = list(theorems) if theorems else [f"{mod_prefix}.art{art_keys[0]}_conflict_witness"]

        short_title = normalize_law_name(statute["short_title"])
        art_label = _format_article_keys_zh(art_keys)
        cit = f"《{short_title}》{art_label}" if art_label else f"《{short_title}》"
        json_articles: list[int | str] = [int(k) if k.isdigit() else k for k in art_keys]

        finding_entry: dict[str, Any] = {
            "id": raw_id,
            "law_id": law_id,
            "articles": json_articles,
            "topic_class": topic_class,
            "priority": priority,
            "title_zh": f"{cit}规范边界或规则冲突待核线索",
            "summary_zh": f"基于{cit}法定原文建模暴露的边界冲突或解释分歧（请替换为具体法律逻辑说明）。",
            "counterexample_zh": "反例情景：请填写与形式化反例定理完全对应的具体金额、期限或事实场景。",
            "quote": verbatim_quote,
            "lean_file": chosen_file,
            "lean_theorems": chosen_thms,
        }
        if patch_theorems:
            finding_entry["patch_theorems"] = list(patch_theorems)
        doc = {
            "schema": DEFECT_SHARD_SCHEMA,
            "findings": [finding_entry],
            "proof_links": [],
        }

    if write:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        rendered = json.dumps(doc, ensure_ascii=False, indent=2) + "\n"
        out_path.write_text(rendered, encoding="utf-8", newline="\n")
    return doc, out_path


_DISAGREE_ON_TOKEN_RE = re.compile(r"\b(?:Interpretation\.)?DisagreeOn\b")
_IN_EDITION_ANCHOR_RE = re.compile(
    r'\.inEdition\s+⟨"(cn_\d{2}_\d{3})",\s*"[^"]+"⟩\s+(\d+)'
)
_REGISTERED_LAW_RE = re.compile(r'(?:LawIdentity\.registered|\.registered)\s+"(cn_\d{2}_\d{3})"')
_ARTICLE_ID_ORD_RE = re.compile(r"(?:ArticleId\.)?ordinary\s+(\d+)")
_ARTICLE_ID_INS_RE = re.compile(r"(?:ArticleId\.)?inserted\s+(\d+)\s+(\d+)")


def discover_unregistered_disagreements(
    root: Path = ROOT,
    *,
    department: str | None = None,
    law_id: str | None = None,
) -> dict[str, Any]:
    """Scan `CnLaw/Semantics/**/*.lean` for public `Interpretation.DisagreeOn` theorems not yet in the ledger."""
    statutes = _statutes(root)
    dept_zh_filter = resolve_department_filter(department) if department else None
    if law_id and law_id not in statutes:
        raise ValueError(f"Unknown national law_id {law_id!r}")

    ledger = _load_active_ledger(root)
    # Count theorems backed by curated/upstream channels or explicit `data/defect_findings/*.json`
    # shards (not solely heuristic deep_semantics_exposed auto-scan) so `--discover` surfaces
    # `DisagreeOn` theorems that still benefit from curated shards with verbatim quotes/counterexamples.
    curated_theorems: set[str] = set()
    for item in ledger.get("items", []):
        channels = set(item.get("source_channels") or [])
        if channels - {"deep_semantics_exposed"}:
            curated_theorems.update(item.get("lean_theorems") or [])
    try:
        shard_bundle = load_and_validate_defect_shards(root)
        for rec in shard_bundle.get("findings") or []:
            curated_theorems.update(rec.get("lean_theorems") or [])
            curated_theorems.update(rec.get("patch_theorems") or [])
        for link in shard_bundle.get("proof_links") or []:
            curated_theorems.update(link.get("lean_theorems") or [])
            curated_theorems.update(link.get("patch_theorems") or [])
    except Exception:
        pass
    registered_theorems = curated_theorems

    sem_root = root / "CnLaw" / "Semantics"
    discovered: list[dict[str, Any]] = []
    if sem_root.is_dir():
        for path in sorted(sem_root.rglob("*.lean")):
            if sync_registry.is_advisory_norm_module(path):
                continue
            raw_source = path.read_text(encoding="utf-8").replace("\r\n", "\n")
            if "DisagreeOn" not in raw_source:
                continue
            cleaned = sync_registry.strip_lean_comments_and_strings(raw_source)
            if not _DISAGREE_ON_TOKEN_RE.search(cleaned):
                continue

            decl_lines: dict[str, int] = {}
            sync_registry.scan_public_theorems_in_source(raw_source, lines=decl_lines)
            if not decl_lines:
                continue
            doc_by_name = {
                full_name: (doc, sec_doc)
                for full_name, _short, doc, sec_doc in bdl._extract_theorem_blocks(raw_source)
            }
            cleaned_lines = cleaned.split("\n")
            raw_lines = raw_source.split("\n")
            rel_posix = path.relative_to(root).as_posix()

            # Pre-index source anchors by 1-based line number in raw_source
            in_ed_anchors: list[tuple[int, str, str]] = []
            reg_law_anchors: list[tuple[int, str]] = []
            art_anchors: list[tuple[int, str]] = []
            for idx, rline in enumerate(raw_lines, 1):
                for m in _IN_EDITION_ANCHOR_RE.finditer(rline):
                    in_ed_anchors.append((idx, m.group(1), m.group(2)))
                for m in _REGISTERED_LAW_RE.finditer(rline):
                    reg_law_anchors.append((idx, m.group(1)))
                for m in _ARTICLE_ID_INS_RE.finditer(rline):
                    art_anchors.append((idx, f"{m.group(1)}_{m.group(2)}"))
                for m in _ARTICLE_ID_ORD_RE.finditer(rline):
                    art_anchors.append((idx, m.group(1)))

            sorted_decls = sorted(decl_lines.items(), key=lambda kv: kv[1])
            for pos_idx, (full_name, start_line) in enumerate(sorted_decls):
                if full_name in registered_theorems:
                    continue
                next_line = sorted_decls[pos_idx + 1][1] if pos_idx + 1 < len(sorted_decls) else len(cleaned_lines) + 1
                stmt_window = "\n".join(cleaned_lines[start_line - 1 : min(next_line - 1, start_line + 30)])
                stmt_head = stmt_window.split(":=", 1)[0]
                if not _DISAGREE_ON_TOKEN_RE.search(stmt_head):
                    continue
                if bdl._NEGATED_DISAGREE_ON_RE.search(stmt_head):
                    continue

                # Nearest preceding statutory source anchor
                inferred_law_id: str | None = None
                inferred_articles: list[str] = []
                prev_in_ed = [a for a in in_ed_anchors if a[0] <= start_line]
                if prev_in_ed:
                    _, inferred_law_id, art_k = prev_in_ed[-1]
                    inferred_articles = [art_k]
                else:
                    prev_laws = [a for a in reg_law_anchors if a[0] <= start_line]
                    if prev_laws:
                        inferred_law_id = prev_laws[-1][1]
                    elif reg_law_anchors:
                        inferred_law_id = reg_law_anchors[0][1]
                    prev_arts = [a for a in art_anchors if a[0] <= start_line]
                    if prev_arts:
                        inferred_articles = [prev_arts[-1][1]]
                if not inferred_articles:
                    short_thm = full_name.rsplit(".", 1)[-1]
                    name_arts = [str(int(a)) for a in re.findall(r"art(\d+)", short_thm, re.I) if int(a) > 0]
                    if name_arts:
                        inferred_articles = list(dict.fromkeys(name_arts))

                if inferred_law_id and inferred_law_id in statutes:
                    st = statutes[inferred_law_id]
                    dept_zh = st["department"]
                    dept_en = st["department_en"]
                    law_title = normalize_law_name(st["short_title"])
                else:
                    inferred_law_id = None
                    hdr_m = re.search(r"/-!(.*?)-/", raw_source, re.S)
                    hdr_law, hdr_arts = bdl.parse_primary_law_and_articles(hdr_m.group(1) if hdr_m else "")
                    law_title = hdr_law or path.stem
                    dept_zh = bdl.canonical_department("", lean_file=rel_posix, law=law_title)
                    dept_en = ZH_TO_DEPT_EN_SHORT.get(dept_zh, "Administrative")
                    if not inferred_articles and hdr_arts:
                        inferred_articles = [str(a) for a in hdr_arts[:3]]

                if dept_zh_filter and dept_zh != dept_zh_filter:
                    continue
                if law_id and inferred_law_id != law_id:
                    continue

                doc_text, _ = doc_by_name.get(full_name, ("", ""))
                discovered.append(
                    {
                        "lean_file": rel_posix,
                        "line": start_line,
                        "theorem": full_name,
                        "law_id": inferred_law_id,
                        "law": law_title,
                        "articles": inferred_articles,
                        "department": dept_zh,
                        "department_en": dept_en,
                        "docstring": bdl._clean_doc_text(doc_text) if doc_text else "",
                        "recommended_shard": (
                            f"data/defect_findings/{inferred_law_id}.json"
                            if inferred_law_id
                            else f"data/defect_findings/{path.stem.lower()}.json"
                        ),
                    }
                )

    return {
        "unregistered_disagree_on_count": len(discovered),
        "module_count": len({r["lean_file"] for r in discovered}),
        "law_count": len({r["law_id"] or r["law"] for r in discovered}),
        "items": discovered,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=str(ROOT), help="Repository root directory")
    parser.add_argument(
        "--check",
        action="store_true",
        help="Validate all data/defect_findings/*.json shards fail-closed (<0.5s)",
    )
    parser.add_argument(
        "--unproved",
        action="store_true",
        help="List unproved candidate_to_review defect leads partitioned by whole statute",
    )
    parser.add_argument(
        "--scaffold-shard",
        metavar="NAME",
        help="Generate a pre-populated defect findings shard JSON skeleton with verbatim quote",
    )
    parser.add_argument(
        "--discover",
        action="store_true",
        help="Scan CnLaw/Semantics/ for unregistered Interpretation.DisagreeOn divergence theorems",
    )
    parser.add_argument("--department", help="Filter --unproved by department (e.g. Economic or 经济法)")
    parser.add_argument("--law", help="National statute ID (cn_XX_YYY) for --unproved or --scaffold-shard")
    parser.add_argument(
        "--article",
        "--articles",
        dest="articles",
        nargs="+",
        help="Live article number(s)/key(s) for --scaffold-shard --law (e.g. 12 or 17_1 or body)",
    )
    parser.add_argument(
        "--from-candidate",
        metavar="CHANNEL:ID",
        help="Upstream unproved candidate reference for --scaffold-shard (e.g. national_semantic_300:abc123def456)",
    )
    parser.add_argument("--shard", metavar="K/N", help="Select worker K of N disjoint statute-grouped queues (e.g. 1/24)")
    parser.add_argument("--workers", type=int, default=24, help="Total worker count for --unproved partitioning (default: 24)")
    parser.add_argument("--lean-file", help="Optional Lean module path to pre-fill in --scaffold-shard")
    parser.add_argument("--theorem", dest="theorems", action="append", help="Optional public theorem name(s) for --scaffold-shard")
    parser.add_argument("--patch-theorem", dest="patch_theorems", action="append", help="Optional patch theorem name(s) for --scaffold-shard")
    parser.add_argument("--topic-class", default="obligation_or_ambiguity_gap", help="Topic class for --scaffold-shard --law")
    parser.add_argument("--priority", default="standard", choices=("high", "standard"), help="Priority for --scaffold-shard --law")
    parser.add_argument("--write", action="store_true", help="Write --scaffold-shard output to data/defect_findings/<name>.json")
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON output")
    args = parser.parse_args(argv)

    modes = (
        int(bool(args.check))
        + int(bool(args.unproved))
        + int(bool(args.scaffold_shard))
        + int(bool(args.discover))
    )
    if modes != 1:
        parser.error("Choose exactly one action: --check, --unproved, --discover, or --scaffold-shard <name>")

    root = Path(args.root).resolve()

    try:
        if args.check:
            report = check_shards(root)
            if args.json:
                print(json.dumps(report, ensure_ascii=False, indent=2))
            else:
                print(
                    f"Defect findings shard check passed: {report['shard_count']} shard(s) "
                    f"({report['findings_count']} findings, {report['proof_links_count']} proof_links) "
                    f"in {report['elapsed_ms']:.2f}ms."
                )
            return 0

        if args.unproved:
            worklist = collect_unproved_worklist(
                root,
                department=args.department,
                law_id=args.law,
                shard=args.shard,
                workers=args.workers,
            )
            if args.json:
                print(json.dumps(worklist, ensure_ascii=False, indent=2))
                return 0
            print(
                f"Unproved defect candidates: {worklist['total_unproved']} total "
                f"({worklist['national_unproved']} national 300-law, {worklist['subnational_unproved']} sub-national) "
                f"across {worklist['statute_group_count']} disjoint statute group(s)."
            )
            if "selected_queue" in worklist:
                q = worklist["selected_queue"]
                print(
                    f"Worker shard {q['worker']}/{q['total_workers']}: "
                    f"{q['item_count']} candidate(s) across {q['statute_count']} statute(s) -> zero file overlap."
                )
                statutes_to_print = q["statutes"]
            else:
                statutes_to_print = [st for b in worklist["worker_queues"] for st in b["statutes"]]
                statutes_to_print.sort(key=lambda g: (-g["item_count"], g["statute_key"]))
            if statutes_to_print:
                print("statute_key\tdepartment\tcandidate_ref\tcitation\ttitle")
                for st in statutes_to_print:
                    for it in st["items"]:
                        print(
                            f"{it['statute_key']}\t{it['department_en']}\t{it['candidate_ref']}\t"
                            f"{it['citation_zh']}\t{it['title_zh']}"
                        )
            return 0

        if args.discover:
            found = discover_unregistered_disagreements(
                root,
                department=args.department,
                law_id=args.law,
            )
            if args.json:
                print(json.dumps(found, ensure_ascii=False, indent=2))
                return 0
            print(
                f"Unregistered Interpretation.DisagreeOn theorems: {found['unregistered_disagree_on_count']} "
                f"across {found['module_count']} module(s) and {found['law_count']} statute(s)."
            )
            if found["items"]:
                print("law_id\tarticles\tlean_file\ttheorem")
                for row in found["items"]:
                    arts_s = ",".join(row["articles"]) or "-"
                    print(f"{row['law_id'] or '-'}\t{arts_s}\t{row['lean_file']}:{row['line']}\t{row['theorem']}")
            return 0

        doc, out_path = scaffold_shard(
            root,
            shard_name=args.scaffold_shard,
            from_candidate=args.from_candidate,
            law_id=args.law,
            articles=args.articles,
            lean_file=args.lean_file,
            theorems=args.theorems,
            patch_theorems=args.patch_theorems,
            topic_class=args.topic_class,
            priority=args.priority,
            write=args.write,
        )
        rendered = json.dumps(doc, ensure_ascii=False, indent=2)
        print(rendered)
        if args.write:
            print(f"Wrote shard skeleton to {out_path}", file=sys.stderr)
        return 0
    except (ValueError, OSError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
