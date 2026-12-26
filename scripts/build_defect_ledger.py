#!/usr/bin/env python3
"""Deterministic unified defect ledger engine for LEAN-CHINA-LAW.

Ingests and deduplicates all 7 defect discovery channels into two initial
review buckets. A review decision can move an entry into a third bucket:
  1. `confirmed`            (已人工复核实锤 — doctrinally adjudicated items)
  2. `candidate_to_review`  (机器筛出待人工复核 — deduplicated machine-screened
                             candidates awaiting human legal review, each tagged
                             with `has_lean_proof`, exact Lean module/theorems,
                             department, verbatim quote, and review links)
  3. `resolved_false_positive` (已排除误报 — reviewed and dismissed)

The 7 ingested channels are:
  1. `core_deep_audit`        — results/faults.json (results/summary.json)
  2. `national_static_300`    — results/national_310/faults.jsonl
  3. `national_semantic_300`  — reports/national_300_semantic_audit/survived_candidates.jsonl
                                joined with results/national_300_semantic_audit/proof_index_part_{a,b}.json
  4. `national_z3_300`        — results/national_300_z3/z3_findings.json
                                joined with Part A/B proof indices & deep semantics
  5. `deep_semantics_exposed` — deterministic AST/docstring scanner over CnLaw/Semantics/**/*.lean
                                enforcing the No-Hiding Rule for conflicts exposed during
                                positive deep semantic formalization
  6. `admin_regs_z3`          — results/admin_regs_z3/z3_findings.json (584 State Council admin
                                regulations Z3 sweep linked to CnLaw/Findings/AdminRegsZ3Discoveries.lean)
  7. `ji_static_audit`        — results/ji_static_audit/faults.jsonl (727 SPC/SPP judicial
                                interpretations static audit linked to CnLaw/Generated/JudicialInterpAudit.lean)

Usage:
  python scripts/build_defect_ledger.py
  python scripts/build_defect_ledger.py --check
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from fractions import Fraction
from functools import lru_cache
from pathlib import Path
from typing import Any
from urllib.parse import quote as url_quote

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import sync_registry  # noqa: E402
from corpus_checksums import read_verified_corpus  # noqa: E402
from national_batch_audit import (  # noqa: E402
    STATIC_CERTIFICATE, STATIC_DECLS, require_static_witness, static_witness_ids,
)
from parsers import (  # noqa: E402
    UNNUMBERED_PARSERS, parse_china_law_dir, parse_single_markdown,
)
from semantic_coverage import _live_articles, _statutes  # noqa: E402
from topic_base import TopicBaseError, read_base_file  # noqa: E402

SCHEMA_VERSION = "cnlaw.unified_defect_ledger.v1"
DEFECT_SHARD_SCHEMA = "cnlaw.defect_findings_shard.v1"
DEFECT_SHARDS_REL = Path("data") / "defect_findings"
ALLOWED_PROOF_LINK_CHANNELS: tuple[str, ...] = (
    "national_semantic_300",
    "national_z3_300",
    "national_static_300",
    "admin_regs_z3",
    "ji_static_audit",
)
FINDING_ID_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{2,63}$")
SHARD_FILENAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*\.json$")
REVIEW_LINK_KINDS: frozenset[str] = frozenset(
    {"work", "opinion", "self", "independent", "adopted", "reopened"}
)
REVIEW_LINK_DISPOSITIONS: frozenset[str] = frozenset(
    {"legislativeDefect", "interpretiveGap", "constructiveLeave", "falsePositive"}
)
REVIEW_LINK_SOURCE_RE = re.compile(r"(?:issues|pull|discussions)/[1-9]\d*(?:#[\w-]+)?")
_ORIG_DISCOVER_PUBLIC_THEOREMS = sync_registry.discover_public_theorems_by_module
GITHUB_REPO = "https://github.com/lean-cn-law/lean-cn-law"
GITHUB_BLOB = f"{GITHUB_REPO}/blob/main"
LEDGER_OUTPUT_REL = Path("results") / "unified_defects_ledger.json"

# Official PRC 8 legal departments + Constitution (aligned to NPC 306-statute taxonomy)
DEPARTMENT_ORDER: tuple[str, ...] = (
    "宪法",
    "宪法相关法",
    "民法商法",
    "行政法",
    "经济法",
    "社会法",
    "生态环境法",
    "刑法",
    "诉讼与非诉讼程序法",
)

DEPARTMENT_META: dict[str, dict[str, Any]] = {
    "宪法": {
        "slug": "constitution",
        "en": "Constitution",
        "issue_number": 442,
    },
    "宪法相关法": {
        "slug": "constitutional-related",
        "en": "Constitutional-Related Law",
        "issue_number": 442,
    },
    "民法商法": {
        "slug": "civil-commercial",
        "en": "Civil & Commercial Law",
        "issue_number": 443,
    },
    "行政法": {
        "slug": "administrative",
        "en": "Administrative Law",
        "issue_number": 444,
    },
    "经济法": {
        "slug": "economic",
        "en": "Economic Law",
        "issue_number": 445,
    },
    "社会法": {
        "slug": "social",
        "en": "Social Law",
        "issue_number": 446,
    },
    "生态环境法": {
        "slug": "ecological-environment",
        "en": "Ecological & Environmental Law",
        "issue_number": 447,
    },
    "刑法": {
        "slug": "criminal",
        "en": "Criminal Law",
        "issue_number": 448,
    },
    "诉讼与非诉讼程序法": {
        "slug": "procedural",
        "en": "Procedural Law",
        "issue_number": 449,
    },
}

SEMANTICS_DIR_TO_DEPT: dict[str, str] = {
    "Constitutional": "宪法相关法",
    "CivilCommercial": "民法商法",
    "Administrative": "行政法",
    "Economic": "经济法",
    "Social": "社会法",
    "Ecology": "生态环境法",
    "Criminal": "刑法",
    "Procedural": "诉讼与非诉讼程序法",
}

CHANNEL_ORDER: tuple[str, ...] = (
    "core_deep_audit",
    "national_semantic_300",
    "national_z3_300",
    "national_static_300",
    "deep_semantics_exposed",
    "admin_regs_z3",
    "ji_static_audit",
)

CHANNEL_LABELS: dict[str, dict[str, str]] = {
    "core_deep_audit": {"zh": "重点法规深度形式化复核", "en": "Core Statute Deep Audit"},
    "national_semantic_300": {"zh": "300 部法律语义对照排查", "en": "300-Law Semantic Screening"},
    "national_z3_300": {"zh": "300 部法律数值与边界自动求解", "en": "300-Law Numeric & Boundary Solver"},
    "national_static_300": {"zh": "300 部法律文本与引用核查", "en": "300-Law Text & Reference Check"},
    "deep_semantics_exposed": {"zh": "专题建模发现的规范冲突", "en": "Conflicts Surfaced During Modeling"},
    "admin_regs_z3": {"zh": "584 部行政法规数值与边界求解", "en": "584 Admin Regs Numeric Solver"},
    "ji_static_audit": {"zh": "727 件司法解释文本与引用核查", "en": "727 Judicial Interpretations Reference Check"},
}


def _fmt_exact_yuan(yuan: Fraction) -> str:
    if yuan == 0:
        return "0 元"
    if yuan >= 10000:
        wan = yuan / 10000
        if wan.denominator == 1:
            return f"{int(wan):,} 万元"
        if (wan * 10).denominator == 1:
            return f"{float(wan):,.1f} 万元"
        if (wan * 100).denominator == 1:
            return f"{float(wan):,.2f} 万元"
    if yuan.denominator == 1:
        return f"{int(yuan):,} 元"
    if (yuan * 100).denominator == 1:
        return f"{float(yuan):,.2f} 元"
    return f"{float(yuan):,.2f} 元（精确值 {yuan.numerator}/{yuan.denominator} 元）"


def _fmt_fen(val: Any) -> str:
    return _fmt_exact_yuan(Fraction(str(val).strip()) / 100)


def _fmt_unit_value(val: Any, unit: str) -> str:
    s = str(val).strip()
    if unit == "pct":
        frac = Fraction(s) * 100
        if frac.denominator == 1:
            return f"{int(frac)}%"
        return f"{float(frac):.2f}".rstrip("0").rstrip(".") + "%"
    if unit == "yuan":
        return _fmt_exact_yuan(Fraction(s))
    return f"{s} {unit}".strip()


def _parse_z3_witness(raw: Any) -> Any:
    if isinstance(raw, dict) and raw:
        return raw
    if isinstance(raw, str) and raw.strip():
        try:
            parsed = json.loads(raw)
        except json.JSONDecodeError:
            return raw.strip()
        return parsed
    return None


def _format_z3_witness_zh(witness: dict[str, Any], raw_kind: str = "") -> str:
    """Translate structured Z3 solver witnesses into intuitive Chinese legal scenarios."""
    if not isinstance(witness, dict) or not witness:
        return ""

    if "base_x_fen" in witness and "lighter_or_low_ceil_fen" in witness:
        base = _fmt_fen(witness["base_x_fen"])
        lo_lo = _fmt_fen(witness["lighter_or_low_floor_fen"])
        lo_hi = _fmt_fen(witness["lighter_or_low_ceil_fen"])
        hi_lo = _fmt_fen(witness["heavier_or_high_floor_fen"])
        hi_hi = _fmt_fen(witness["heavier_or_high_ceil_fen"])
        subkind = str(witness.get("subkind", ""))
        if witness.get("complete_interval_inversion"):
            inv_note = "（区间整体倒挂：高档或较重档上限反低于低档或较轻档下限）"
        elif witness.get("ceiling_inversion") and witness.get("floor_inversion"):
            inv_note = "（法定罚款上限与下限同时倒挂）"
        elif witness.get("ceiling_inversion"):
            inv_note = "（法定罚款上限倒挂）"
        elif witness.get("floor_inversion"):
            inv_note = "（法定罚款下限倒挂）"
        else:
            inv_note = ""
        if subkind == "zero_fallback_inversion":
            text = (
                f"反例情景：无基数（0 元）时兜底定额档法定罚款幅度为 {lo_lo}至 {lo_hi}，"
                f"而计算基数仅为 {base}时，按比例/倍数计罚档反为 {hi_lo}至 {hi_hi}{inv_note}。"
            )
        elif subkind == "severity_tier_inversion":
            text = (
                f"反例情景：取计算基数 {base}时，较轻情形档法定罚款幅度为 {lo_lo}至 {lo_hi}，"
                f"而较重情形档法定罚款幅度反为 {hi_lo}至 {hi_hi}{inv_note}。"
            )
        else:
            text = (
                f"反例情景：基数低于 {base}时的低档法定罚款幅度为 {lo_lo}至 {lo_hi}，"
                f"而基数增至 {base}时切换为高档，法定罚款幅度反为 {hi_lo}至 {hi_hi}{inv_note}。"
            )
        aggr = witness.get("aggravated_zero_fallback")
        if isinstance(aggr, list) and aggr:
            raws = [str(x.get("fix_raw", "")).strip() for x in aggr if isinstance(x, dict) and x.get("fix_raw")]
            if raws:
                text += f"同条加重情形的无基数兜底另规定为“{'；'.join(raws)}”。"
        return text

    if "admin_reconsideration_law_days" in witness:
        law_d = witness["admin_reconsideration_law_days"]
        is_admin_reg = "special_reg_days" in witness or witness.get("norm_level") == "adminRegulation"
        spec_d = witness.get("special_reg_days", witness.get("special_law_days"))
        mn = witness["min_conflict_day"]
        mx = witness["max_conflict_day"]
        win = witness["conflict_window_days"]
        ref_law = "上位法" if is_admin_reg else "《行政复议法》"
        return (
            f"反例情景：本条复议期限为 {spec_d} 日，而《行政复议法》基准期限为 {law_d} 日；"
            f"当事人在第 {mn} 至第 {mx} 日（共 {win} 天窗口期）申请复议时，本条判定已超期，{ref_law}仍允许受理。"
        )

    if "admin_litigation_law_floor_days" in witness:
        law_d = witness["admin_litigation_law_floor_days"]
        is_admin_reg = "special_reg_days" in witness or witness.get("norm_level") == "adminRegulation"
        spec_d = witness.get("special_reg_days", witness.get("special_law_days"))
        mn = witness["min_conflict_day"]
        mx = witness["max_conflict_day"]
        win = witness["conflict_window_days"]
        ref_law = "上位法" if is_admin_reg else "《行政诉讼法》"
        return (
            f"反例情景：本条直接起诉期限为 {spec_d} 日，而《行政诉讼法》法定起诉期限为 6 个月（保守按 {law_d} 日计）；"
            f"当事人在第 {mn} 至第 {mx} 日（共 {win} 天窗口期）起诉时，本条判定已超期，{ref_law}判定有效。"
        )

    if isinstance(witness.get("overlaps"), list) and witness["overlaps"]:
        metric_labels = {
            "deaths": ("死亡人数", "人"),
            "direct_loss_wan": ("直接经济损失", "万元"),
        }
        parts = []
        for ov in witness["overlaps"]:
            if not isinstance(ov, dict):
                continue
            m_name, m_unit = metric_labels.get(str(ov.get("metric", "")), (str(ov.get("metric", "")), ""))
            tiers = " / ".join(str(t) for t in (ov.get("tiers") or []))
            parts.append(f"{m_name} {ov.get('value')} {m_unit}（{tiers}）".strip())
        cnt = witness.get("overlap_count", len(parts))
        return f"反例情景：共有 {cnt} 处分级临界点同时落入相邻两档：{'；'.join(parts)}。"

    if "overlap_value" in witness:
        unit = str(witness.get("unit", ""))
        val_str = _fmt_unit_value(witness["overlap_value"], unit)
        tokens = list(dict.fromkeys(str(t) for t in (witness.get("matched_tokens") or []) if str(t).strip()))
        tok_str = "”与“".join(tokens) if tokens else str(val_str)
        mod_map = {"mandatory": "必处", "discretionary": "可处"}
        mods = [mod_map.get(str(m), str(m)) for m in (witness.get("branch_modalities") or [])]
        detail_parts = []
        if len(mods) == 2 and mods[0] != mods[1]:
            detail_parts.append(f"处罚性质分别为“{mods[0]}”与“{mods[1]}”")
        if "hi_floor_yuan" in witness and "lo_floor_yuan" in witness:
            hi_fl = _fmt_exact_yuan(Fraction(str(witness["hi_floor_yuan"])))
            lo_fl = _fmt_exact_yuan(Fraction(str(witness["lo_floor_yuan"])))
            if "hi_ceil_yuan" in witness and "lo_ceil_yuan" in witness:
                hi_cl = _fmt_exact_yuan(Fraction(str(witness["hi_ceil_yuan"])))
                lo_cl = _fmt_exact_yuan(Fraction(str(witness["lo_ceil_yuan"])))
                detail_parts.append(f"高档罚款幅度为 {hi_fl}至 {hi_cl}，低档为 {lo_fl}至 {lo_cl}")
            else:
                detail_parts.append(f"高档罚款下限为 {hi_fl}，低档罚款下限为 {lo_fl}")
        tail = f"；两档口径冲突（{'，'.join(detail_parts)}）" if detail_parts else "；两档适用结果冲突"
        sp = "" if val_str and ord(val_str[-1]) >= 0x4E00 else " "
        return f"反例情景：当数值恰好等于临界点 {val_str}{sp}时，条文中的“{tok_str}”同时命中{tail}。"

    if "uncovered_value" in witness:
        unit = str(witness.get("unit", ""))
        val_str = _fmt_unit_value(witness["uncovered_value"], unit)
        tokens = list(dict.fromkeys(str(t) for t in (witness.get("matched_tokens") or []) if str(t).strip()))
        tok_str = "”与“".join(tokens) if tokens else "高低两档"
        sp = "" if val_str and ord(val_str[-1]) >= 0x4E00 else " "
        return f"反例情景：当数值恰好等于临界点 {val_str}{sp}时，条文中的“{tok_str}”均未覆盖该点，落入字面规则空白。"

    if "matched_phrase" in witness and "min_threshold" in witness:
        return (
            f"反例情景：按字面“{witness['matched_phrase']}”，当实际募集份额恰好等于法定最低门槛"
            f"（均为 {witness['min_threshold']} 单位）时，反不满足严格大于条件。"
        )

    if "unsat_seats_n" in witness:
        seats = "、".join(str(x) for x in witness["unsat_seats_n"])
        return (
            f"反例情景：按法定差额比例 {witness.get('ratio_lo')} 至 {witness.get('ratio_hi')}，"
            f"当应选名额为 {seats} 人时，不存在满足条件的整数差额人数"
            f"（最小有解名额为 {witness.get('smallest_solvable_n')} 人，对应差额 {witness.get('smallest_solvable_excess_d')} 人）。"
        )

    if "unsat_months" in witness:
        months = "、".join(str(x) for x in witness["unsat_months"])
        return (
            f"反例情景：条文要求提前 {witness.get('lead_months')} 个月办理"
            f"（期限上限 {witness.get('cap_months')} 个月），当实际期限为 {months} 个月时，法定期限约束无解。"
        )

    if "overlap_age_years" in witness and isinstance(witness.get("eligibility_range"), list):
        lo, hi = witness["eligibility_range"][:2]
        return (
            f"反例情景：任职年龄区间为 {lo} 至 {hi} 周岁，而免职门槛同时为 {witness.get('dismissal_threshold')} 周岁；"
            f"在恰好 {witness['overlap_age_years']} 周岁时同时命中任职资格与免职条件。"
        )

    if "first_post_submit_objection_day" in witness:
        return (
            f"反例情景：送审期限为 {witness.get('submit_days')} 日、异议期为 {witness.get('objection_days')} 日；"
            f"自第 {witness['first_post_submit_objection_day']} 日起仍在法定异议期内，但送审节点已过，存在程序衔接空档。"
        )

    pairs = [f"{k}={v}" for k, v in sorted(witness.items()) if not str(k).startswith("patch_")]
    return f"反例情景：自动求解器给出的边界参数为 {'；'.join(pairs)}。"

TOPIC_LABELS: dict[str, dict[str, str]] = {
    "arithmetic_or_penalty_inversion": {"zh": "罚则/税费/量刑数值倒挂或断崖", "en": "Arithmetic / Penalty Inversion or Cliff"},
    "threshold_or_boundary_gap": {"zh": "临界点真空或边界重叠", "en": "Threshold Gap or Overlap"},
    "deadlock_or_contradiction": {"zh": "逻辑矛盾、程序死锁或顺位循环", "en": "Logical Contradiction, Deadlock, or Cycle"},
    "stale_or_broken_ref": {"zh": "援引已废止旧法或失效条号", "en": "Stale or Broken Statutory Reference"},
    "stale_agency_name": {"zh": "机构改革旧称沿用", "en": "Outdated Agency Name"},
    "punctuation_error": {"zh": "法条标点与括号失衡", "en": "Statutory Punctuation Mismatch"},
    "conflicting_definition": {"zh": "跨法法定定义口径分歧", "en": "Cross-Statute Definition Divergence"},
    "procedure_or_limitation_clash": {"zh": "程序期限或救济衔接冲突", "en": "Procedural / Limitation Clash"},
    "obligation_or_ambiguity_gap": {"zh": "权利义务、解释口径或救济空白", "en": "Obligation, Ambiguity, or Remedy Gap"},
    "cross_statute_clash": {"zh": "跨法或上下位法规范冲突", "en": "Cross-Statute / Hierarchy Clash"},
}

# Aggregate or shared multi-statute theorems that must NEVER cause cross-statute merging on theorem equality alone
SHARED_GENERIC_THEOREMS: frozenset[str] = frozenset(
    {
        "CnLaw.Generated.NationalAudit310.all_repealed_citations_verified",
        "CnLaw.Generated.NationalAudit310.all_punctuation_imbalances_verified",
        "CnLaw.Generated.JudicialInterpAudit.all_dangling_para_verified",
        "CnLaw.Generated.JudicialInterpAudit.all_repealed_citations_verified",
        "CnLaw.Generated.JudicialInterpAudit.all_punctuation_imbalances_verified",
        "CnLaw.Semantics.NationalZ3Discoveries.reconsideration_15day_clashes_with_art20",
        "CnLaw.Findings.AdminRegsZ3Discoveries.adminReg_reconsideration_15day_clashes_with_art20",
        "CnLaw.Findings.AdminRegsZ3Discoveries.adminReg_direct_litigation_15day_clashes_with_art46",
        "CnLaw.Findings.AdminRegsZ3Discoveries.financialPenalty_zero_fallback_complete_inversion",
        "CnLaw.Findings.AdminRegsZ3Discoveries.wildlifeReg_zero_catch_inversion",
        "CnLaw.Findings.AdminRegsZ3Discoveries.internetInfo_art19_telecom_art69_ceiling_inversion",
        "CnLaw.Findings.AdminRegsZ3Discoveries.copyrightReg_art36_networkReg_art18_art19_floor_overlap_at_50k",
        "CnLaw.Findings.NationalAudit.Ecological.zeroFallback_inversion_band",
        "CnLaw.Findings.NationalAudit.Ecological.zeroFallback_patched_monotone",
        "CnLaw.Semantics.MovableSecurityPriority.k_cycle_waterfall_impossibility",
        "CnLaw.Semantics.MovableSecurityPriority.cycle3_waterfall_impossibility",
    }
)

_CN_DIGITS: dict[str, int] = {
    "零": 0,
    "〇": 0,
    "一": 1,
    "二": 2,
    "两": 2,
    "三": 3,
    "四": 4,
    "五": 5,
    "六": 6,
    "七": 7,
    "八": 8,
    "九": 9,
}

# Other declarations consume an immediate docstring even if the registry does
# not return them as public theorems.
_DOC_CONSUMER_RE = re.compile(
    r"^(?:(?:open|set_option|attribute|variable|universe)\b[^\n]*?\bin\s+)*"
    r"(?:@\[[^\]]*\]\s*|(?:protected|noncomputable|unsafe|partial)\s+)*"
    r"(?:private|def|abbrev|structure|inductive|class|instance|example|lemma|axiom|opaque|"
    r"namespace|section|end)\b"
)
_BLOCK_COMMENT_DELIMITER = re.compile(r"/-|-/")

# Positive / conservation / patch / safety theorem name filters (strictly excluded)
# Note: guard `agree` against matching `disagree` / `disagreement` / `disagreeOn`.
_SEM_SAFE_NAME_RE = re.compile(
    r"(?:"
    r"no_conflict|no_clash|no_gap|no_inversion|no_cliff|no_deadlock|no_divergence|"
    r"no_disagree|no_disagreement|not_disagree|"
    r"no_overlap|no_mismatch|no_contradiction|no_trap|no_paradox|no_drop|no_double|"
    r"no_false_conflict|no_half_gap|no_k_cycle|no_3cycle|no_cycle|acyclic|not_robust|"
    r"(?<![a-z])agrees?(?![a-z])|(?<![a-z])agree_|patched|repaired|fixed|(?<!non_)monotone|non_decreasing|"
    r"conserve|conservation|consistent|consistency|sound|complete|partition_ok|valid_ok|"
    r"within_bounds|bounded|well_formed|disjoint_ok|eliminates|eliminated|resolves|resolved|"
    r"prevents|prevented|free_of|avoids|safe|preserve|invariant|"
    r"inverted_window_never_active|burden_inversion|proof_inversion|burdens_inversion|"
    r"slpa_fidelity|slpa_strict|slpa_total|slpa_irrefl|slpa_trans|slpa_asymm|"
    r"art415_acyclic_closure"
    r")",
    re.I,
)

# Unmistakable statutory defect/conflict theorem name signals
_SEM_DEFECT_NAME_RE = re.compile(
    r"(?:"
    r"non_monotone|penalty_inversion|ceiling_inversion|double_inversion|"
    r"strictly_below_art\d+_inversion|concrete_\w*_inversion|(?:^|_)inversion_iff$|"
    r"deadlock|pathology\d|3cycle|mutual_priority|pmsi_pledge_conflict|"
    r"simultaneous_timestamp_gap|unregistered_mortgage_gap|"
    r"art403_art414_contradiction|no_asymmetric_union|"
    r"unsat|unsolvable|ceiling_below_\w*_floor|ceiling_drop|ceiling_lower|"
    r"minFine_jump|false_record_gap|false_record_collapses|"
    r"readings_diverge|interpretation_divergence|base_divergence|scope_divergence|"
    r"amount_divergence|dispatch_vs_receipt_asymmetry|hierarchy_downgrade|"
    r"negative_base_trap|empty_eligible_impossible|backfill_empty_others_impossible|"
    r"dilutes_below|zero_quorum|exceeds_actual_debt|same_day_wills_no_unique|"
    r"avoidance_lost|silence_asymmetry|subrogation_depth_asymmetry|"
    r"outdated|stale_ref|shifted_ref|paradox|loophole|bonus_all_six_cliffs|"
    r"probation_cliff_at_36_months|severance_cliff_concrete|tenfold_cliff|"
    r"literal_conflict|age_intersection|preliminary_cannot_reduce|^no_window$"
    r")",
    re.I,
)

# Positive `Interpretation.DisagreeOn` type-signature detection (excluding negated forms)
_DISAGREE_ON_TOKEN_RE = re.compile(r"\b(?:Interpretation\.)?DisagreeOn\b")
_NEGATED_DISAGREE_ON_RE = re.compile(
    r"(?:¬|Not)\s*\(?\s*(?:CnLaw\.)?(?:Interpretation\.)?DisagreeOn\b"
    r"|\b(?:CnLaw\.)?(?:Interpretation\.)?DisagreeOn\b[^\n]*?→\s*False\b"
)
_SEM_IN_EDITION_ANCHOR_RE = re.compile(
    r'\.inEdition\s+⟨"(cn_\d{2}_\d{3})",\s*"[^"]+"⟩\s+(?:\(?(?:(?:ArticleId)?\.)?(?:ordinary|inserted)\s+)?(\d+)'
)
_SEM_REGISTERED_LAW_RE = re.compile(r'(?:LawIdentity\.registered|\.registered)\s+"(cn_\d{2}_\d{3})"')
_SEM_ARTICLE_ORD_RE = re.compile(r"(?:(?:ArticleId)?\.)?ordinary\s+(\d+)")

# Explicit statutory defect/conflict prose inside a theorem's `/-- ... -/` docstring
_SEM_DEFECT_DOC_RE = re.compile(
    r"(?:"
    r"核心缺陷定理|漏洞证明|罚则倒挂|双倒挂|主从倒挂|跨条轻重倒挂|上界倒挂|"
    r"算术断崖|顺位病理|病理\s*[IVX0-9]+|偶数董事会对半僵局|程序死锁|减资死锁|"
    r"基数落空|基数归零|口径分歧|解释分歧|逻辑分歧|字面矛盾|文本冲突|"
    r"文本真空|定义域空白|legislativeDefect|interpretiveGap|无公司罚款依据|"
    r"3-循环|循环优先|双向互优|无法构成非对称"
    r")",
    re.I,
)

# Explicit non-defect disclaimers inside a theorem docstring (respect author annotations)
_SEM_DOC_DISCLAIMER_RE = re.compile(
    r"(?:"
    r"不作为[^。]*入库|不是立法漏洞|非立法漏洞|防误报|守恒定理|"
    r"消除倒挂|消除断崖|消除死锁|无倒挂|无冲突|不触发倒挂|消除病理"
    r")",
    re.I,
)


def cn_to_int(raw: str) -> int:
    s = raw.strip()
    if s.isdigit():
        return int(s)
    total = 0
    cur = 0
    for ch in s:
        if ch in _CN_DIGITS:
            cur = _CN_DIGITS[ch]
        elif ch == "千":
            total += (cur or 1) * 1000
            cur = 0
        elif ch == "百":
            total += (cur or 1) * 100
            cur = 0
        elif ch == "十":
            total += (cur or 1) * 10
            cur = 0
    return total + cur


def normalize_law_name(name: str) -> str:
    clean = name.strip().strip("《》")
    clean = re.sub(r"^中华人民共和国", "", clean)
    return clean.strip()


def parse_primary_law_and_articles(text: str) -> tuple[str, list[int]]:
    # Prefer official PRC statutory titles (avoid matching cited academic paper titles in 《...》)
    statute_laws = re.findall(
        r"《([^》]{2,42}(?:法|法典|条例|规定|办法|解释|规则|决定|通知|公告|宪法))》",
        text,
    )
    law = normalize_law_name(statute_laws[0]) if statute_laws else ""
    if not law:
        # Handle headings like "# 刑法总则：..." or "Civil Code Arts. ..." before generic 《...》 fallback
        if re.search(r"刑法总则|刑法第", text):
            law = "刑法"
        elif re.search(r"民法典|Civil Code", text):
            law = "民法典"
        elif re.search(r"劳动合同法|劳务派遣", text):
            law = "劳动合同法"
        else:
            generic = re.findall(r"《([^》]+)》", text)
            law = normalize_law_name(generic[0]) if generic else ""
    primary_seg = re.split(r"\s*×\s*《|与《|联动《|（结合", text)[0]
    arts = [
        cn_to_int(m)
        for m in re.findall(r"第\s*([0-9一二三四五六七八九十百千零〇两]+)\s*条", primary_seg)
    ]
    if not arts:
        arts = [
            cn_to_int(m)
            for m in re.findall(r"第\s*([0-9一二三四五六七八九十百千零〇两]+)\s*条", text)
        ]
    return law, sorted({a for a in arts if a > 0})


def canonical_department(raw: str, *, lean_file: str = "", law: str = "") -> str:
    dept = (raw or "").strip()
    if dept in DEPARTMENT_META:
        return dept
    if dept in SEMANTICS_DIR_TO_DEPT:
        return SEMANTICS_DIR_TO_DEPT[dept]
    if lean_file:
        m = re.match(r"CnLaw/Semantics/([^/]+)/", lean_file.replace("\\", "/"))
        if m and m.group(1) in SEMANTICS_DIR_TO_DEPT:
            return SEMANTICS_DIR_TO_DEPT[m.group(1)]
    law_norm = normalize_law_name(law)
    if law_norm == "宪法":
        return "宪法"
    if any(k in law_norm for k in ("劳动", "工会", "社会保险", "矿山安全", "母婴保健")):
        return "社会法"
    if any(k in law_norm for k in ("个人所得税", "税收", "商业银行", "反垄断", "出口管制", "价格", "公路")):
        return "经济法"
    if any(k in law_norm for k in ("刑法",)):
        return "刑法"
    if any(k in law_norm for k in ("诉讼", "仲裁", "引渡", "海事诉讼")):
        return "诉讼与非诉讼程序法"
    if any(k in law_norm for k in ("民法典", "公司法", "企业破产法", "证券", "保险", "票据", "海商")):
        return "民法商法"
    if any(k in law_norm for k in ("生态", "环境", "森林", "草原", "水土", "野生动物", "湿地", "矿产")):
        return "生态环境法"
    if any(k in law_norm for k in ("立法法", "选举", "组织法", "国家赔偿")):
        return "宪法相关法"
    return "行政法"


def _classify_admin_reg_department(domain: str, reg_short_title: str) -> str:
    """Map an active State Council administrative regulation into the official 8-department taxonomy."""
    title = normalize_law_name(reg_short_title)
    dom = (domain or "").strip()
    if any(k in title for k in ("证券", "著作权", "信息网络传播权", "特殊标志", "世界博览会标志")):
        return "民法商法"
    if any(k in title for k in ("野生动物", "野生药材", "海洋倾废", "污染环境", "危险废物", "风景名胜区")):
        return "生态环境法"
    if any(k in title for k in ("尘肺病", "劳动", "社会保险", "工伤")):
        return "社会法"
    if dom in {"金融与货币监管", "出口管制与宏观经济", "市场秩序与价格监管"}:
        return "经济法"
    return "行政法"


def _classify_ji_department(citation: str, target_citation: str, words: str = "") -> str:
    """Map an SPC/SPP judicial interpretation finding into the official 8-department taxonomy."""
    m = re.match(r"^《([^》]+)》", citation)
    title = m.group(1) if m else citation
    target = target_citation or ""
    if any(k in title for k in ("劳动争议",)):
        return "社会法"
    if any(k in title for k in ("环境侵权", "生态环境", "矿业权")):
        return "生态环境法"
    if any(k in title for k in ("农村集体土地行政", "国际贸易行政", "行政审判庭")):
        return "行政法"
    if any(
        k in title
        for k in (
            "民事诉讼",
            "刑事诉讼",
            "行政诉讼",
            "仲裁",
            "执行异议",
            "执行案件",
            "债权文书执行",
            "案件管辖",
            "审查起诉期间",
            "综合治理类司法建议",
        )
    ):
        return "诉讼与非诉讼程序法"
    if any(k in title for k in ("毒品", "嫖宿", "拐卖", "刑法")):
        return "刑法"
    if any(k in title for k in ("反不正当竞争", "商业秘密")):
        return "经济法"
    if any(
        k in title
        for k in (
            "公司法",
            "企业破产",
            "专利",
            "知识产权",
            "房屋登记",
            "会计师事务所",
            "船舶碰撞",
            "财产保全错误",
            "脱钩企业",
            "民事",
        )
    ):
        return "民法商法"
    if any(k in target for k in ("民事诉讼法", "刑事诉讼法", "行政诉讼法", "仲裁法")):
        return "诉讼与非诉讼程序法"
    if "刑法" in target:
        return "刑法"
    if any(k in target for k in ("生态环境法典", "环境保护法", "污染防治法")):
        return "生态环境法"
    if any(k in target for k in ("民法典", "民法通则", "物权法", "公司法", "专利法", "海商法")):
        return "民法商法"
    if any(k in target for k in ("反不正当竞争法",)):
        return "经济法"
    return "行政法"


def _parse_ji_citation(citation: str) -> tuple[str, list[int]]:
    """Extract (normalized_title, article_numbers) from a JI citation without capturing numbers inside the title."""
    m = re.match(r"^《([^》]+)》(.*)$", citation.strip())
    if m:
        law = normalize_law_name(m.group(1))
        suffix = m.group(2)
        arts = [
            cn_to_int(x)
            for x in re.findall(r"第\s*([0-9一二三四五六七八九十百千零〇两]+)\s*条", suffix)
        ]
        return law, sorted({a for a in arts if a > 0})
    return parse_primary_law_and_articles(citation)


def map_topic_class(raw_kind: str) -> str:
    k = (raw_kind or "").strip()
    if k in {
        "non-monotone-cliff",
        "penalty-inversion",
        "step-jump",
        "arithmetic_cliff_or_inversion",
        "fine-inversion",
        "fine-cliff",
    }:
        return "arithmetic_or_penalty_inversion"
    if k in {
        "boundary-gap",
        "boundary-overlap",
        "age-boundary-overlap",
        "integer-unsat",
        "threshold_gap_or_overlap",
        "threshold-gap",
        "threshold-overlap",
    }:
        return "threshold_or_boundary_gap"
    if k in {
        "partial-order-deadlock",
        "logical_contradiction_or_deadlock",
        "priority-pathology",
        "deadlock",
    }:
        return "deadlock_or_contradiction"
    if k in {"refToInactive", "danglingRef", "substantive_stale_or_broken_link"}:
        return "stale_or_broken_ref"
    if k == "staleName":
        return "stale_agency_name"
    if k == "punctuation":
        return "punctuation_error"
    if k == "conflictingDefinition":
        return "conflicting_definition"
    if k in {
        "procedure_or_limitation_clash",
        "period-limitation-clash",
        "litigation-limitation-clash",
        "deadline-ordering-gap",
        "deadline-unsat",
    }:
        return "procedure_or_limitation_clash"
    if k in {
        "obligation_or_remedy_gap",
        "ambiguity-or-gap",
        "option-trap",
        "asymmetric-default",
    }:
        return "obligation_or_ambiguity_gap"
    if k in {"cross_statute_or_hierarchy_clash"}:
        return "cross_statute_clash"
    return "obligation_or_ambiguity_gap"


def _make_review_urls(department: str, citation: str, item_id: str, review_bucket: str) -> dict[str, str]:
    issue_num = DEPARTMENT_META.get(department, {}).get("issue_number", 443)
    dept_issue_url = f"{GITHUB_REPO}/issues/{issue_num}"
    title_param = url_quote(f"[法学复核] {citation} ({item_id})", safe="")
    form_url = f"{GITHUB_REPO}/issues/new?template=legal_review.yml&title={title_param}"
    primary = form_url if review_bucket in {"confirmed", "resolved_false_positive"} else dept_issue_url
    return {
        "review_url": primary,
        "department_issue_url": dept_issue_url,
        "review_form_url": form_url,
    }


def _lean_file_priority(lean_file: str) -> int:
    if not lean_file:
        return 99
    if lean_file.startswith("CnLaw/Semantics/"):
        return 1
    if lean_file.startswith("CnLaw/Findings/NationalAudit/"):
        return 2
    if lean_file.startswith("CnLaw/Findings/"):
        return 3
    if lean_file.startswith("CnLaw/Generated/"):
        return 4
    return 5


def _format_articles_zh(articles: list[int]) -> str:
    if not articles:
        return ""
    if len(articles) == 1:
        return f"第{articles[0]}条"
    return "、".join(f"第{a}条" for a in articles)


def _clean_doc_text(raw: str) -> str:
    text = raw.strip()
    text = re.sub(r"\[反空洞锚定理\s*#?\d+[^\]]*\]\s*", "", text)
    text = re.sub(r"\*\*([^*]+)\*\*", r"\1", text)
    text = re.sub(r"`([^`]+)`", r"\1", text)
    # Sanitize legacy internal shorthand inside Lean docstrings before exposing in human ledger fields
    text = text.replace("语义扫雷", "语义排查").replace("扫雷", "排查")
    text = text.replace("顺位病理", "顺位冲突情形")
    text = re.sub(r"双桶|桶一|桶二", "复核队列", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text


def _read_block_comment(lines: list[str], index: int, part: str) -> tuple[int, str, str]:
    """Return the block text and the remaining code on its closing line."""
    depth = 1
    body = []
    while True:
        for token in _BLOCK_COMMENT_DELIMITER.finditer(part):
            depth += 1 if token[0] == "/-" else -1
            if depth == 0:
                body.append(part[:token.start()])
                return index, "\n".join(body).strip(), part[token.end():].lstrip()
        body.append(part)
        if index + 1 == len(lines):
            return index, "\n".join(body).strip(), ""
        index += 1
        part = lines[index]


def _extract_theorem_blocks(source: str) -> list[tuple[str, str, str, str]]:
    """Return list of (canonical_name, short_name, immediate_docstring, nearest_section_doc) for public theorems."""
    return list(_theorem_blocks(source.replace("\r\n", "\n")))


# A renderer can assemble multiple independent ledgers in the same process.
# Key on the entire source (including comments) and keep only immutable rows.
@lru_cache(maxsize=2048)
def _theorem_blocks(normalized: str) -> tuple[tuple[str, str, str, str], ...]:
    declarations: dict[str, int] = {}
    continued_lines: dict[int, int | None] = {}
    sync_registry.scan_public_theorems_in_source(normalized, lines=declarations, continued_lines=continued_lines)
    if not declarations:
        return ()
    names_by_line = {line: name for name, line in declarations.items()}

    documents: dict[str, tuple[str, str]] = {}
    lines = normalized.split("\n")
    i = 0
    pending_doc: str = ""
    current_section: str = ""
    while i < len(lines):
        code_start = continued_lines.get(i + 1, 0)
        if code_start is None:
            i += 1
            continue
        s = lines[i][code_start:].strip()
        blank = code_start == 0 and not s
        while s.startswith("/-"):
            marker = s[:3]
            i, text, s = _read_block_comment(lines, i, s[3:] if marker in ("/-!", "/--") else s[2:])
            pending_doc = text if marker == "/--" else ""
            if marker == "/-!" and text:
                current_section = text
        full = names_by_line.get(i + 1)
        if full is not None:
            documents[full] = (pending_doc, current_section)
            pending_doc = ""
        elif blank or _DOC_CONSUMER_RE.match(s):
            pending_doc = ""
        i += 1
    return tuple(
        (name, name.rsplit(".", 1)[-1], *documents.get(name, ("", "")))
        for name in declarations
    )


def _deep_semantics_topic_group(
    short_name: str, doc: str, section_doc: str = ""
) -> tuple[str, list[int], str, bool]:
    """Derive deterministic (group_key, article_numbers, topic_class, articles_explicit) for an exposed semantics theorem."""
    # Check numbered MovableSecurityPriority pathologies first (pathology1..pathology5)
    pm = re.match(r"^pathology(\d)[a-z]?_", short_name, re.I)
    if pm:
        pnum = pm.group(1)
        arts = [int(a) for a in re.findall(r"art(\d+)", short_name, re.I)]
        if pnum == "1" and not arts:
            arts = [403, 414]
        elif pnum == "2" and not arts:
            arts = [403]
        elif pnum == "3" and not arts:
            arts = [415]
        elif pnum == "4" and not arts:
            arts = [416]
        elif pnum == "5" and not arts:
            arts = [414, 415]
        return f"pathology{pnum}", sorted(set(arts)), "deadlock_or_contradiction", True

    if short_name == "no_asymmetric_union_art403_art414":
        return "pathology1", [403, 414], "deadlock_or_contradiction", True
    if "subordination_flip_induces_3cycle" in short_name:
        return "pathology2", [403, 409], "deadlock_or_contradiction", True

    # Extract article numbers from theorem name -> docstring -> nearest section heading (excluding broad multi-article module header)
    arts = [int(a) for a in re.findall(r"art(\d+)", short_name, re.I)]
    explicit = bool(arts)
    if not arts:
        # Exclude secondary interpretation references like "解释第 57 条"
        doc_primary = re.sub(r"解释第\s*[0-9一二三四五六七八九十百千零〇两]+\s*条", "", doc)
        arts = [cn_to_int(a) for a in re.findall(r"第\s*([0-9一二三四五六七八九十百千零〇两]+)\s*条", doc_primary)]
        explicit = bool(arts)
    if not arts and section_doc:
        sec_arts = [cn_to_int(a) for a in re.findall(r"第\s*([0-9一二三四五六七八九十百千零〇两]+)\s*条", section_doc)]
        sec_arts = sorted({a for a in sec_arts if a > 0})
        arts = sec_arts
        # Only treat section header articles as narrow explicit targets when <= 3 articles
        explicit = 0 < len(sec_arts) <= 3
    arts = sorted({a for a in arts if a > 0})

    # Classify topic cleanly
    combined = f"{short_name} {doc}"
    if re.search(r"(?:inversion|cliff|minFine_jump|ceiling_below|ceiling_drop|ceiling_lower|non_monotone|倒挂|断崖)", combined, re.I):
        tcls = "arithmetic_or_penalty_inversion"
    elif re.search(r"(?:deadlock|contradiction|3cycle|cycle|paradox|pathology|impossible|死锁|僵局|矛盾|循环)", combined, re.I):
        tcls = "deadlock_or_contradiction"
    elif re.search(r"(?:dispatch_vs_receipt|deadline|limitation|period|起算|期间)", combined, re.I):
        tcls = "procedure_or_limitation_clash"
    elif re.search(r"(?:outdated|stale_ref|shifted|废止|失效引用)", combined, re.I):
        tcls = "stale_or_broken_ref"
    elif re.search(r"(?:gap|vacuum|boundary|基数落空|空白|真空|无公司罚款依据)", combined, re.I):
        tcls = "threshold_or_boundary_gap"
    else:
        tcls = "obligation_or_ambiguity_gap"

    if arts:
        if set(arts) & {70, 71} and "inversion" in short_name.lower():
            return "art70_71_inversion", [70, 71], tcls, True
        if 253 in arts and ("art252" in short_name.lower() or "withdrawal" in short_name.lower() or "shareholder" in short_name.lower()):
            return "art253_inversion", [253], tcls, True
        if 250 in arts:
            return "art250_inversion", [250], tcls, True
        if 256 in arts:
            return "art256_gap", [256], "arithmetic_or_penalty_inversion", True
        return f"art{'_'.join(str(a) for a in arts[:2])}_{tcls}", arts, tcls, explicit
    return f"topic_{tcls}", arts, tcls, False


def _extract_positive_disagree_on_theorems(source: str) -> dict[str, int]:
    """Return `{canonical_theorem_name: 1-based line}` for public theorems whose statement head
    asserts a positive `Interpretation.DisagreeOn` divergence (excluding negated forms)."""
    if "DisagreeOn" not in source:
        return {}
    cleaned = sync_registry.strip_lean_comments_and_strings(source)
    if not _DISAGREE_ON_TOKEN_RE.search(cleaned):
        return {}
    decl_lines: dict[str, int] = {}
    sync_registry.scan_public_theorems_in_source(source, lines=decl_lines)
    if not decl_lines:
        return {}
    cleaned_lines = cleaned.split("\n")
    sorted_decls = sorted(decl_lines.items(), key=lambda kv: kv[1])
    hits: dict[str, int] = {}
    for idx, (full_name, start_line) in enumerate(sorted_decls):
        next_line = sorted_decls[idx + 1][1] if idx + 1 < len(sorted_decls) else len(cleaned_lines) + 1
        stmt_window = "\n".join(cleaned_lines[start_line - 1 : min(next_line - 1, start_line + 30)])
        stmt_head = stmt_window.split(":=", 1)[0]
        if not _DISAGREE_ON_TOKEN_RE.search(stmt_head):
            continue
        if _NEGATED_DISAGREE_ON_RE.search(stmt_head):
            continue
        hits[full_name] = start_line
    return hits


def _index_source_anchors(source: str) -> tuple[list[tuple[int, str, int]], list[tuple[int, str]], list[tuple[int, int]]]:
    in_ed: list[tuple[int, str, int]] = []
    reg_law: list[tuple[int, str]] = []
    art_ord: list[tuple[int, int]] = []
    for lineno, rline in enumerate(source.split("\n"), 1):
        for m in _SEM_IN_EDITION_ANCHOR_RE.finditer(rline):
            art_i = int(m.group(2))
            if art_i > 0:
                in_ed.append((lineno, m.group(1), art_i))
        for m in _SEM_REGISTERED_LAW_RE.finditer(rline):
            reg_law.append((lineno, m.group(1)))
        for m in _SEM_ARTICLE_ORD_RE.finditer(rline):
            art_i = int(m.group(1))
            if art_i > 0:
                art_ord.append((lineno, art_i))
    return in_ed, reg_law, art_ord


_DEEP_SEM_ENUM_CODE_RE = re.compile(
    r"\s*(?:[，,、]\s*)?(?<![A-Za-z0-9_])(?:legislativeDefect|interpretiveGap|constructiveLeave|falsePositive)(?![A-Za-z0-9_])(?:\s*(?:线索|候选))?"
)


def _clean_unreviewed_enum_codes(text: str) -> str:
    """Strip internal classification enum codes from scanner display text (never a legal label)."""
    if not text:
        return text or ""
    cleaned = _DEEP_SEM_ENUM_CODE_RE.sub("", text)
    cleaned = re.sub(r"（\s*[，,、;；]\s*", "（", cleaned)
    cleaned = re.sub(r"\(\s*[，,、;；]\s*", "(", cleaned)
    cleaned = re.sub(r"\s*[，,、;；]\s*）", "）", cleaned)
    cleaned = re.sub(r"\s*[，,、;；]\s*\)", ")", cleaned)
    cleaned = re.sub(r"\s*(?:（\s*）|\(\s*\))", "", cleaned)
    cleaned = re.sub(r"\s+([：；。，）)])", r"\1", cleaned)
    cleaned = re.sub(r"([（(])\s+", r"\1", cleaned)
    cleaned = re.sub(r"[ \t]{2,}", " ", cleaned)
    return cleaned.strip()


def _verified_deep_semantics_quote(
    root: Path,
    law: str,
    arts: list[int],
    candidates: list[str],
    *,
    statutes_cache: dict[str, dict[str, Any]],
    manifest_cache: list[dict[str, Any]] | None = None,
    parsed_corpus_cache: dict[str, dict[str, str]],
    official_cache: dict[tuple[str, tuple[int, ...]], tuple[str, ...]],
) -> str:
    """Return a candidate quote only when verbatim in a single verified article of the cited law/articles.

    Never surface module-header shorthand, code-symbol joins, cross-article splices, or unrelated
    law quotes as statutory text. Fails closed to "" when law/article anchors or verified corpus
    files are unavailable.
    """
    if not candidates or not arts:
        return ""
    norm_law = normalize_law_name(law)
    if not norm_law:
        return ""
    key = (law, tuple(arts))
    if key not in official_cache:
        lid = None
        for cand_id, st in statutes_cache.items():
            names = {
                normalize_law_name(str(st.get("short_title") or "")),
                normalize_law_name(str(st.get("title_zh") or "")),
            } - {""}
            if norm_law in names:
                lid = cand_id
                break
        try:
            res = extract_verified_article_texts(
                root,
                law_id=lid,
                law=None if lid else law,
                article_keys=[str(a) for a in arts],
                statutes_cache=statutes_cache or None,
                manifest_cache=manifest_cache,
                parsed_corpus_cache=parsed_corpus_cache,
            )
            full_norms = tuple(
                _norm_ws(str(t)) for t in (res.get("full_texts") or []) if _norm_ws(str(t))
            )
        except (FileNotFoundError, OSError):
            full_norms = ()
        official_cache[key] = full_norms
    full_norms = official_cache[key]
    if not full_norms:
        return ""
    max_source_len = max(len(fn) for fn in full_norms)
    min_len = min(6, max_source_len) if max_source_len > 0 else 6
    for cand in candidates:
        c = (cand or "").strip()
        c_norm = _norm_ws(c)
        if c and len(c_norm) >= min_len and any(c_norm in fn for fn in full_norms):
            return c
    return ""


def scan_deep_semantics_conflicts(root: Path = ROOT) -> list[dict[str, Any]]:
    """Deterministically scan CnLaw/Semantics/**/*.lean for exposed statutory conflict theorems.

    Enforces the No-Hiding Rule: statutory conflicts, inversions, deadlocks, priority cycles,
    and positive `Interpretation.DisagreeOn` interpretive divergences proved during positive
    deep semantic formalization are surfaced automatically, while positive conservation/
    monotonicity/patch/agreement theorems, negated `DisagreeOn`, and author-annotated
    non-defect observations are filtered out.
    """
    sem_root = root / "CnLaw" / "Semantics"
    if not sem_root.is_dir():
        return []


    findings: list[dict[str, Any]] = []
    try:
        statutes_cache = _statutes(root)
    except (FileNotFoundError, OSError):
        statutes_cache = {}
    manifest_cache: list[dict[str, Any]] | None = None
    manifest_path = root / "corpus" / "manifest.json"
    if manifest_path.is_file():
        from corpus_manifest import load_corpus_manifest

        manifest_cache = list(load_corpus_manifest(root).get("corpora", []))
    parsed_corpus_cache: dict[str, dict[str, str]] = {}
    official_cache: dict[tuple[str, tuple[int, ...]], tuple[str, ...]] = {}
    for path in sorted(sem_root.rglob("*.lean")):
        if sync_registry.is_advisory_norm_module(path):
            continue
        rel = path.relative_to(root).as_posix()
        source = path.read_text(encoding="utf-8").replace("\r\n", "\n")

        # Extract module header docstring for law name & fallback articles
        hdr_m = re.search(r"/-!(.*?)-/", source, re.S)
        hdr = hdr_m.group(1) if hdr_m else ""
        hdr_law, hdr_arts = parse_primary_law_and_articles(hdr)
        dept = canonical_department("", lean_file=rel, law=hdr_law)

        # Extract any quoted official text from module header if present
        hdr_quote = ""
        qm = re.search(r"“([^”]{12,260})”", hdr)
        if qm:
            hdr_quote = qm.group(1).strip()

        disagree_lines = _extract_positive_disagree_on_theorems(source)
        in_ed_anchors: list[tuple[int, str, int]] = []
        reg_law_anchors: list[tuple[int, str]] = []
        art_ord_anchors: list[tuple[int, int]] = []
        if disagree_lines:
            in_ed_anchors, reg_law_anchors, art_ord_anchors = _index_source_anchors(source)

        grouped: dict[tuple[str, str], dict[str, Any]] = {}
        for full_name, short_name, doc, section_doc in _extract_theorem_blocks(source):
            if _SEM_SAFE_NAME_RE.search(short_name):
                continue
            if doc and _SEM_DOC_DISCLAIMER_RE.search(doc):
                continue

            name_hit = bool(_SEM_DEFECT_NAME_RE.search(short_name))
            doc_hit = bool(doc and _SEM_DEFECT_DOC_RE.search(doc))
            disagree_line = disagree_lines.get(full_name)
            disagree_hit = disagree_line is not None
            if not (name_hit or doc_hit or disagree_hit):
                continue

            # Exclude generic multi-statute/impossibility lemmas from creating standalone items
            if full_name in SHARED_GENERIC_THEOREMS:
                continue

            gkey, arts, tcls, explicit = _deep_semantics_topic_group(short_name, doc, section_doc)
            law_for_thm = hdr_law
            dept_for_thm = dept

            if disagree_hit and disagree_line is not None:
                anchor_law_id: str | None = None
                anchor_art: int | None = None
                prev_in_ed = [a for a in in_ed_anchors if a[0] <= disagree_line]
                if prev_in_ed:
                    _, anchor_law_id, anchor_art = prev_in_ed[-1]
                else:
                    prev_laws = [a for a in reg_law_anchors if a[0] <= disagree_line]
                    if prev_laws:
                        anchor_law_id = prev_laws[-1][1]
                    elif reg_law_anchors:
                        anchor_law_id = reg_law_anchors[0][1]
                    prev_arts = [a for a in art_ord_anchors if a[0] <= disagree_line]
                    if prev_arts:
                        anchor_art = prev_arts[-1][1]
                if not arts and anchor_art is not None:
                    arts = [anchor_art]
                    explicit = True
                    gkey = f"art{anchor_art}_{tcls}"
                if anchor_law_id and anchor_law_id in statutes_cache:
                    st = statutes_cache[anchor_law_id]
                    if not law_for_thm:
                        law_for_thm = normalize_law_name(str(st.get("short_title") or ""))
                    dept_for_thm = str(st.get("department") or dept_for_thm)

            if not arts:
                arts = hdr_arts
                explicit = 0 < len(hdr_arts) <= 3
            if not law_for_thm:
                law_for_thm, _ = parse_primary_law_and_articles(doc)
            if not law_for_thm:
                law_for_thm = path.stem

            # A broad header can cover unrelated theorems with the same topic.
            # Resolve them individually instead of letting a single match claim the group.
            discriminator = full_name if arts and not explicit else ""
            if discriminator:
                arts = []
            grp = grouped.setdefault(
                (gkey, discriminator),
                {
                    "law": law_for_thm,
                    "department": dept_for_thm,
                    "articles": set(),
                    "articles_explicit": explicit,
                    "topic_class": tcls,
                    "lean_file": rel,
                    "theorems": [],
                    "docs": [],
                    "doc_quotes": [],
                    "has_disagree_on": False,
                },
            )
            grp["articles"].update(arts)
            grp["articles_explicit"] = grp["articles_explicit"] or explicit
            grp["has_disagree_on"] = grp["has_disagree_on"] or disagree_hit
            if full_name not in grp["theorems"]:
                grp["theorems"].append(full_name)
            if doc:
                cleaned_doc = _clean_doc_text(doc)
                if cleaned_doc and cleaned_doc not in grp["docs"]:
                    grp["docs"].append(cleaned_doc)
                    for dq in re.findall(r"“([^”]{12,260})”", cleaned_doc):
                        dq_clean = dq.strip()
                        if dq_clean and dq_clean not in grp["doc_quotes"]:
                            grp["doc_quotes"].append(dq_clean)

        # Keep existing source IDs for unambiguous groups, including singleton
        # findings referenced by past review records.
        group_counts = Counter(key for key, _ in grouped)
        for (gkey, discriminator), grp in sorted(grouped.items()):
            if discriminator and group_counts[gkey] > 1:
                gkey = f"{gkey}|{discriminator}"
            arts_sorted = sorted(grp["articles"])
            law = grp["law"]
            art_label = _format_articles_zh(arts_sorted)
            citation_zh = f"《{law}》{art_label}" if art_label else f"《{law}》"
            default_summary = (
                f"{citation_zh}存在经多解释内核（DisagreeOn）证成的不同法定读法分歧。"
                if grp["has_disagree_on"]
                else f"{citation_zh}存在形式化证成的规则冲突或数值边界问题。"
            )
            clean_docs = [_clean_unreviewed_enum_codes(d) for d in grp["docs"]]
            clean_docs = [d for d in clean_docs if d]
            summary_zh = clean_docs[0] if clean_docs else default_summary
            quote_text = _verified_deep_semantics_quote(
                root,
                law,
                arts_sorted,
                [*grp["doc_quotes"], hdr_quote] if hdr_quote else grp["doc_quotes"],
                statutes_cache=statutes_cache,
                manifest_cache=manifest_cache,
                parsed_corpus_cache=parsed_corpus_cache,
                official_cache=official_cache,
            )
            # Keep title crisp (<= 90 chars)
            title_zh = summary_zh.split("。")[0].strip()
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"
            uid_src = f"deep_semantics_exposed|{rel}|{gkey}"
            uid = hashlib.sha256(uid_src.encode("utf-8")).hexdigest()[:12]
            findings.append(
                {
                    "source_channel": "deep_semantics_exposed",
                    "source_id": uid,
                    "law": law,
                    "articles": arts_sorted,
                    "citation_zh": citation_zh,
                    "department": grp["department"],
                    "topic_class": grp["topic_class"],
                    "raw_kind": grp["topic_class"],
                    "priority": "high",
                    "title_zh": title_zh,
                    "summary_zh": " ".join(clean_docs[:2]) if clean_docs else summary_zh,
                    "summary_en": "",
                    "counterexample_zh": "",
                    "quote": quote_text,
                    "official_url": "",
                    "has_lean_proof": True,
                    "lean_file": rel,
                    "lean_theorems": sorted(grp["theorems"]),
                    "review_bucket": "candidate_to_review",
                    "taxonomy": None,
                    "_articles_explicit": grp["articles_explicit"],
                }
            )

    return findings


def _load_proof_indices(root: Path) -> tuple[dict[str, dict[str, Any]], dict[str, dict[str, Any]]]:
    """Load Part A (211) & Part B (182) proof indices and Z3 resolved map."""
    base = root / "results" / "national_300_semantic_audit"
    by_candidate: dict[str, dict[str, Any]] = {}
    z3_resolved: dict[str, dict[str, Any]] = {}

    part_a_path = base / "proof_index_part_a.json"
    if part_a_path.exists():
        pa = json.loads(part_a_path.read_text(encoding="utf-8"))
        for item in pa.get("items", []):
            cid = str(item.get("candidate_id", "")).strip()
            if cid:
                by_candidate[cid] = item
        for z in pa.get("z3_unproved_resolved", []):
            zid = str(z.get("z3_finding_id", "")).strip()
            if zid:
                z3_resolved[zid] = z

    part_b_path = base / "proof_index_part_b.json"
    if part_b_path.exists():
        pb = json.loads(part_b_path.read_text(encoding="utf-8"))
        for item in pb.get("candidates", []):
            cid = str(item.get("candidate_id", "")).strip()
            if cid:
                by_candidate[cid] = item

    return by_candidate, z3_resolved


def _specific_theorems(theorems: list[str]) -> set[str]:
    return {t for t in theorems if t and t not in SHARED_GENERIC_THEOREMS}


def _entry_stable_key(entry: dict[str, Any]) -> tuple[str, str]:
    return (str(entry.get("primary_id", "")), str(entry.get("id", "")))


def _pick_exact_theorem_match(
    entries: list[dict[str, Any]], inc: dict[str, Any], eligible
) -> dict[str, Any] | None:
    wanted = _specific_theorems(inc.get("lean_theorems") or [])
    if not wanted:
        return None
    candidates: list[tuple[int, dict[str, Any]]] = []
    for entry in entries:
        if not eligible(entry):
            continue
        overlap = len(wanted & _specific_theorems(entry.get("lean_theorems") or []))
        if overlap:
            candidates.append((overlap, entry))
    if not candidates:
        return None
    return min(candidates, key=lambda item: (-item[0], _entry_stable_key(item[1])))[1]


def _pick_article_match(
    entries: list[dict[str, Any]], inc: dict[str, Any], eligible
) -> dict[str, Any] | None:
    if not inc.get("_articles_explicit", True):
        return None
    inc_arts = set(inc.get("articles") or [])
    if not inc_arts:
        return None
    candidates: list[tuple[int, int, dict[str, Any]]] = []
    for entry in entries:
        if not eligible(entry):
            continue
        entry_arts = set(entry.get("articles") or [])
        overlap = len(inc_arts & entry_arts)
        if overlap:
            candidates.append((overlap, len(entry_arts), entry))
    if not candidates:
        return None
    return min(
        candidates,
        key=lambda item: (-item[0], item[1], _entry_stable_key(item[2])),
    )[2]


def _topics_compatible_for_merge(ch_a: str, topic_a: str, ch_b: str, topic_b: str, raw_a: str = "", raw_b: str = "") -> bool:
    if topic_a == topic_b:
        return True
    pair = {topic_a, topic_b}
    # Never merge stale agency names, punctuation errors, or conflicting definitions into semantic logic defects
    isolated = {"stale_agency_name", "punctuation_error", "conflicting_definition"}
    if topic_a in isolated or topic_b in isolated:
        return False
    # Z3 integer-unsat / boundary-gap vs semantic logical_contradiction_or_deadlock
    if pair == {"threshold_or_boundary_gap", "deadlock_or_contradiction"}:
        return True
    # Core art15 guarantee deadlock (`ambiguity-or-gap`) vs semantic `logical_contradiction_or_deadlock`
    if pair == {"obligation_or_ambiguity_gap", "deadlock_or_contradiction"}:
        if "core_deep_audit" in {ch_a, ch_b}:
            return True
    # Z3 penalty-inversion vs semantic arithmetic / obligation gap on the same article
    if "national_z3_300" in {ch_a, ch_b}:
        if pair == {"arithmetic_or_penalty_inversion", "obligation_or_ambiguity_gap"}:
            return True
        if pair == {"threshold_or_boundary_gap", "procedure_or_limitation_clash"} and raw_b in {"deadline-unsat", "deadline-ordering-gap"}:
            return True
    return False


def _core_semantic_incompatible(core_entry: dict[str, Any], sem_entry: dict[str, Any]) -> bool:
    """Guard distinct legal issues that happen to touch the same article in Core vs Semantic."""
    core_id = core_entry["source_ids"][0]["id"] if core_entry.get("source_ids") else ""
    sem_id = sem_entry.get("source_id", "")
    # Civil Code Art. 1121: `64564114a634` is 3-person confirmed heir-scope divergence;
    # `a74b04053355` is 2-person underReview simultaneous-death model (`sem 23513c342968` matches a74b04053355, NOT 64564114a634).
    if core_id == "64564114a634" and sem_id == "23513c342968":
        return True
    # Individual Income Tax Law Art. 2/3/6: core items concern annual bonus cliffs & deduction traps;
    # sem `532aaf0e8b05` concerns non-resident comprehensive income tax rate.
    if core_entry["law"] == "个人所得税法" and sem_id == "532aaf0e8b05":
        return True
    # Company Law Art. 52: core `98879a7ec5f6` is Art. 52/66 capital-reduction voting denominator;
    # sem `172b0dcf4a85` is dispatch-vs-receipt timing, and `7762c6e95365` is one-person backfill.
    if core_id == "98879a7ec5f6" and sem_id in {"172b0dcf4a85", "7762c6e95365"}:
        return True
    return False


def _merge_into(target: dict[str, Any], inc: dict[str, Any]) -> None:
    """Deterministically merge an incoming channel record into an existing ledger entry."""
    ch = inc["source_channel"]
    if ch not in target["source_channels"]:
        target["source_channels"].append(ch)
        target["source_channels"].sort(key=lambda c: CHANNEL_ORDER.index(c) if c in CHANNEL_ORDER else 99)

    sid_rec = {"channel": ch, "id": inc["source_id"]}
    if sid_rec not in target["source_ids"]:
        target["source_ids"].append(sid_rec)

    # A matching proof does not confirm every article in its documentation.
    # In particular, a comparison may also cite a different statute or regulation.
    automatic = ch == "deep_semantics_exposed" and "shard" not in inc
    if not automatic or (inc.get("_articles_explicit", True) and target["review_bucket"] != "confirmed"):
        target["articles"] = sorted(set(target["articles"]) | set(inc["articles"]))

    # Merge Lean proofs (never lose an existing proof; prefer deeper lean_file as primary)
    if inc.get("has_lean_proof"):
        target["has_lean_proof"] = True
    inc_file = (inc.get("lean_file") or "").strip()
    inc_files = [str(f).strip() for f in (inc.get("lean_files") or []) if str(f).strip()]
    if inc_file and inc_file not in inc_files:
        inc_files.append(inc_file)
    if inc_files:
        for lf in inc_files:
            if lf not in target["lean_files"]:
                target["lean_files"].append(lf)
        target["lean_files"].sort(key=lambda f: (_lean_file_priority(f), f))
        target["lean_file"] = target["lean_files"][0]
    for thm in inc.get("lean_theorems") or []:
        if thm and thm not in target["lean_theorems"]:
            target["lean_theorems"].append(thm)
    target["lean_theorems"].sort()

    # Fill missing descriptive fields without overwriting higher-priority authoritative text
    if not target.get("quote") and inc.get("quote"):
        target["quote"] = inc["quote"]
    if not target.get("counterexample_zh") and inc.get("counterexample_zh"):
        target["counterexample_zh"] = inc["counterexample_zh"]
    if not target.get("skeptic_reason_zh") and inc.get("skeptic_reason_zh"):
        target["skeptic_reason_zh"] = inc["skeptic_reason_zh"]
    if not target.get("summary_en") and inc.get("summary_en"):
        target["summary_en"] = inc["summary_en"]
    if not target.get("official_url") and inc.get("official_url"):
        target["official_url"] = inc["official_url"]
    if inc.get("priority") == "high":
        target["priority"] = "high"


_SHARD_BANNED_TEXT_RULES: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("raw JSON witness", re.compile(r'Z3\s*边界见证：\{|\{"[a-z_]+":')),
    ("双桶/桶一/桶二/2-Bucket", re.compile(r"双桶|桶一|桶二|2-[Bb]ucket|Bucket\s*[12]")),
    ("扫雷", re.compile(r"扫雷")),
    ("七通道/7-channel", re.compile(r"七通道|7-[Cc]hannel|seven\s+(?:discovery\s+)?channels")),
    ("顺位病理", re.compile(r"顺位病理|priority\s+patholog")),
)
_NORM_ITEM_RE = re.compile(
    r'^def i_\d+ : Item := ⟨⟨[A-Za-z0-9_.]+\.s_(\w+), "([^"]+)", [^\n]+?⟩, \[(.*)\], (?:true|false)⟩$',
    re.M,
)
_NORM_QUOTE_TAIL_RE = re.compile(r', \[\], "((?:[^"\\]|\\.)*)"⟩')
_BRIDGE_PUNCT_CHARS = frozenset("，、；：。！？“”‘’（）《》")
_ELLIPSIS_SPLIT_RE = re.compile(r"……|\.\.\.")
_SUBNATIONAL_ARTICLE_KEY_RE = re.compile(r"^(?:body|[1-9]\d*(?:_[1-9]\d*|\.\d+)?)$")


def _unique_json_object(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    obj: dict[str, Any] = {}
    for key, val in pairs:
        if key in obj:
            raise ValueError(f"Duplicate JSON key: {key!r}")
        obj[key] = val
    return obj


def _norm_ws(text: str) -> str:
    return re.sub(r"[\s\u3000\u00a0\u200b]+", "", text or "")


def _unescape_lean_string(raw: str) -> str:
    def _rep(m: re.Match[str]) -> str:
        tok = m.group(1)
        if tok == "n":
            return "\n"
        if tok == "r":
            return "\r"
        if tok == "t":
            return "\t"
        if tok in ('"', "\\"):
            return tok
        if tok.startswith("x") and len(tok) == 3:
            return chr(int(tok[1:], 16))
        return tok

    return re.sub(r"\\(x[0-9a-fA-F]{2}|.)", _rep, raw)


def _validate_human_text_field(value: Any, *, field_name: str, where: str, allow_empty: bool = False) -> str:
    if not isinstance(value, str):
        raise ValueError(f"{where}: {field_name} must be a string")
    if any(0xD800 <= ord(ch) <= 0xDFFF for ch in value):
        raise ValueError(f"{where}: {field_name} contains invalid Unicode surrogate")
    cleaned = value.strip()
    if not cleaned and not allow_empty:
        raise ValueError(f"{where}: {field_name} must be non-empty")
    for label, rx in _SHARD_BANNED_TEXT_RULES:
        if rx.search(cleaned):
            raise ValueError(f"{where}: {field_name} contains forbidden internal jargon or raw JSON ({label})")
    return cleaned


def _normalize_article_keys(
    raw_articles: Any,
    *,
    where: str,
    live_keys: set[str] | None = None,
) -> tuple[list[str], list[int]]:
    if not isinstance(raw_articles, list) or not raw_articles:
        raise ValueError(f"{where}: articles must be a non-empty list")
    keys: list[str] = []
    seen: set[str] = set()
    base_ints: set[int] = set()
    for idx, item in enumerate(raw_articles):
        if type(item) is int:
            if item <= 0:
                raise ValueError(f"{where}: articles[{idx}] must be a positive integer (got {item!r})")
            key = str(item)
        elif isinstance(item, str) and item and item == item.strip():
            key = item
        else:
            raise ValueError(f"{where}: articles[{idx}] must be a positive int or trimmed article key string")
        if live_keys is not None:
            if key not in live_keys:
                raise ValueError(f"{where}: unknown or inactive article {key!r} (not in live skeleton)")
        else:
            if not _SUBNATIONAL_ARTICLE_KEY_RE.fullmatch(key):
                raise ValueError(f"{where}: invalid article key {key!r}")
        if key in seen:
            raise ValueError(f"{where}: duplicate article {key!r} in articles")
        seen.add(key)
        keys.append(key)
        if key != "body":
            base_part = re.split(r"[_.]", key, maxsplit=1)[0]
            if base_part.isdigit() and int(base_part) > 0:
                base_ints.add(int(base_part))
    return keys, sorted(base_ints)


def _format_article_keys_zh(
    article_keys: list[str],
    paragraph_keys: list[str] | None = None,
) -> str:
    labels: list[str] = []
    for key in article_keys:
        if key == "body":
            continue
        if "_" in key:
            base, suffix = key.split("_", 1)
            labels.append(f"第{base}条之{suffix}")
        else:
            labels.append(f"第{key}条")
    art_str = "、".join(labels)
    if art_str and paragraph_keys and len(article_keys) == 1 and article_keys[0] != "body":
        para_str = f"第{paragraph_keys[0]}款" if len(paragraph_keys) == 1 else f"第{'、'.join(paragraph_keys)}款"
        return f"{art_str}{para_str}"
    return art_str


_SEC_SUBS_LINE_RE = re.compile(
    r'^def\s+s_\S+\s*:\s*Sec\s*:=\s*⟨"([^"]+)",\s*"([^"]+)",\s*\d+,\s*\.([A-Za-z]+),\s*\[(.*?)\],'
)
_SEC_SUB_PAIR_RE = re.compile(r'\("([^"]+)",\s*\.([A-Za-z]+)\)')


def _live_article_paragraphs(root: Path, statute: dict[str, Any]) -> dict[str, set[str]]:
    """Return `{article_key: {inForce_para_no, ...}}` from `CnLawNational/S`."""
    mod_base = root.joinpath(*str(statute["module"]).split("."))
    sources: list[Path] = []
    main_lean = mod_base.with_suffix(".lean")
    if main_lean.is_file():
        sources.append(main_lean)
    if mod_base.is_dir():
        sources.extend(sorted(mod_base.glob("Part*.lean")))
    out: dict[str, set[str]] = {}
    for src in sources:
        for line in src.read_text(encoding="utf-8").splitlines():
            if not line.startswith("def s_"):
                continue
            m = _SEC_SUBS_LINE_RE.match(line)
            if m is None:
                continue
            sec_id, lid, art_status, subs_raw = m.groups()
            if lid != statute["law_id"] or art_status != "inForce":
                continue
            akey = sec_id.split("#art", 1)[1] if "#art" in sec_id else "body"
            live_p = {pno for pno, pst in _SEC_SUB_PAIR_RE.findall(subs_raw) if pst == "inForce"}
            out.setdefault(akey, set()).update(live_p)
    return out


def _normalize_paragraph_keys(
    raw_paragraphs: Any,
    *,
    where: str,
    article_keys: list[str],
    live_paras_for_article: set[str] | None = None,
) -> tuple[list[str], list[int]]:
    if not isinstance(raw_paragraphs, list) or not raw_paragraphs:
        raise ValueError(f"{where}: paragraphs must be a non-empty list when provided")
    if len(article_keys) != 1 or article_keys[0] == "body":
        raise ValueError(
            f"{where}: paragraphs requires a single numbered target article (got articles={article_keys!r})"
        )
    pkeys: list[str] = []
    pints: list[int] = []
    seen: set[str] = set()
    for idx, item in enumerate(raw_paragraphs):
        if type(item) is int:
            if item <= 0:
                raise ValueError(f"{where}: paragraphs[{idx}] must be a positive integer (got {item!r})")
            pkey = str(item)
            pint = item
        elif isinstance(item, str) and item.isdigit() and int(item) > 0 and item == str(int(item)):
            pkey = item
            pint = int(item)
        else:
            raise ValueError(f"{where}: paragraphs[{idx}] must be a positive integer (got {item!r})")
        if pkey in seen:
            raise ValueError(f"{where}: duplicate paragraph {pkey!r} in paragraphs")
        if live_paras_for_article is not None and pkey not in live_paras_for_article:
            raise ValueError(
                f"{where}: unknown or inactive paragraph {pkey!r} on article {article_keys[0]!r} "
                f"(live paragraphs: {sorted(live_paras_for_article)})"
            )
        seen.add(pkey)
        pkeys.append(pkey)
        pints.append(pint)
    return pkeys, pints


def _article_obj_to_text(article: Any, wanted_paras: set[str] | None = None) -> str:
    blocks: list[str] = []
    for idx, para in enumerate(getattr(article, "paragraphs", ()), 1):
        pno = str(getattr(para, "para_no", idx))
        if wanted_paras is not None and pno not in wanted_paras:
            continue
        if getattr(para, "text", ""):
            blocks.append(para.text)
        for item in getattr(para, "items", ()):
            if item:
                blocks.append(item)
    return "\n".join(blocks)


def _parse_corpus_entry_articles(
    root: Path,
    entry: dict[str, Any],
    *,
    wanted_paras: set[str] | None = None,
) -> dict[str, str]:
    local_file = str(entry.get("local_file") or entry.get("file") or "").strip()
    if not local_file:
        raise ValueError("Corpus entry missing local_file/file path")
    path = root / local_file
    kind = str(entry.get("format") or ("per_article_dir" if path.is_dir() else "single_md"))
    entry_for_verify = dict(entry)
    entry_for_verify["local_file"] = local_file
    entry_for_verify["format"] = kind
    verified = read_verified_corpus(root, entry_for_verify)
    cid = str(entry.get("id") or entry.get("law_id") or path.stem)
    if kind == "per_article_dir":
        articles = parse_china_law_dir(cid, path, rel_root=root)
    elif kind in ("single_md", "enumerated_md"):
        parser_name = str(entry.get("parser") or "").strip()
        if parser_name in UNNUMBERED_PARSERS:
            articles = UNNUMBERED_PARSERS[parser_name](cid, path, local_file)
        else:
            articles = parse_single_markdown(
                cid,
                path,
                local_file,
                source_bytes=verified[local_file],
                enumerated=(kind == "enumerated_md"),
            )
    elif kind in UNNUMBERED_PARSERS:
        articles = UNNUMBERED_PARSERS[kind](cid, path, local_file)
    else:
        raise ValueError(f"Unsupported corpus format {kind!r} for {local_file}")
    out: dict[str, str] = {}
    for art in articles:
        akey = "body" if art.article_no == 0 else str(art.article_no)
        txt = _article_obj_to_text(art, wanted_paras=wanted_paras)
        if txt:
            out[akey] = (out[akey] + "\n" + txt) if akey in out else txt
    return out


def _load_national_norm_quotes_for_articles(
    root: Path,
    statute: dict[str, Any],
    wanted_keys: set[str],
    *,
    wanted_paras: set[str] | None = None,
) -> dict[str, list[str]]:
    n_mod = str(statute["module"]).replace(".S.", ".N.", 1)
    mod_path = root.joinpath(*n_mod.split("."))
    main_lean = mod_path.with_suffix(".lean")
    sources: list[Path] = []
    if mod_path.is_dir():
        sources.extend(sorted(mod_path.glob("Part*.lean")))
    if main_lean.is_file():
        sources.append(main_lean)
    sec_to_key = {("0" if k == "body" else k): k for k in wanted_keys}
    by_article: dict[str, list[str]] = {k: [] for k in wanted_keys}
    for src_path in sources:
        text = src_path.read_text(encoding="utf-8")
        for sec_name, para_no, norms_blob in _NORM_ITEM_RE.findall(text):
            akey = sec_to_key.get(sec_name)
            if akey is None:
                continue
            if wanted_paras is not None and para_no not in wanted_paras:
                continue
            for raw_q in _NORM_QUOTE_TAIL_RE.findall(norms_blob):
                unesc = _unescape_lean_string(raw_q)
                if unesc:
                    by_article[akey].append(unesc)
    return by_article


def extract_verified_article_texts(
    root: Path,
    *,
    law_id: str | None = None,
    law: str | None = None,
    article_keys: list[str] | tuple[str, ...],
    paragraph_keys: list[str] | tuple[str, ...] | None = None,
    statutes_cache: dict[str, dict[str, Any]] | None = None,
    manifest_cache: list[dict[str, Any]] | None = None,
    parsed_corpus_cache: dict[str, dict[str, str]] | None = None,
) -> dict[str, Any]:
    """Collect verified verbatim statutory text & Layer-2 norm quotes strictly for (law_id/law, article_keys[, paragraph_keys])."""
    wanted = list(article_keys)
    wanted_set = set(wanted)
    wanted_para_set = set(paragraph_keys) if paragraph_keys else None
    para_cache_suffix = f":p={','.join(sorted(wanted_para_set))}" if wanted_para_set else ""
    full_texts: list[str] = []
    norm_quotes_by_article: dict[str, list[str]] = {k: [] for k in wanted}

    statute: dict[str, Any] | None = None
    if law_id:
        statutes = statutes_cache if statutes_cache is not None else _statutes(root)
        statute = statutes.get(law_id)
        if statute is None:
            raise ValueError(f"Unknown national law_id: {law_id!r}")

        # 1a. Optional SHA-256-pinned onboarded corpus/national/<law_id>/source.json
        nat_source_path = root / "corpus" / "national" / law_id / "source.json"
        if nat_source_path.is_file():
            doc = json.loads(nat_source_path.read_text(encoding="utf-8"), object_pairs_hook=_unique_json_object)
            source_rows: list[dict[str, Any]] = []
            if isinstance(doc, list):
                if not doc or not all(isinstance(r, dict) for r in doc):
                    raise ValueError(f"Invalid corpus source manifest: {nat_source_path}")
                source_rows = list(doc)
            elif isinstance(doc, dict):
                if "sources" in doc:
                    raw_sources = doc["sources"]
                    if not isinstance(raw_sources, list) or not raw_sources or not all(
                        isinstance(r, dict) for r in raw_sources
                    ):
                        raise ValueError(f"Invalid sources list in corpus manifest: {nat_source_path}")
                    source_rows = list(raw_sources)
                elif "local_file" in doc or "file" in doc:
                    source_rows = [doc]
                else:
                    raise ValueError(f"Invalid corpus source manifest (missing sources/file): {nat_source_path}")
            else:
                raise ValueError(f"Invalid corpus source manifest: {nat_source_path}")
            if not source_rows:
                raise ValueError(f"Empty corpus source manifest: {nat_source_path}")
            corpus_root_resolved = (root / "corpus").resolve()
            for srow in source_rows:
                raw_rel = srow.get("local_file") or srow.get("file")
                if not isinstance(raw_rel, str) or not raw_rel.strip():
                    raise ValueError(f"Corpus entry missing local_file/file path: {nat_source_path}")
                rel_clean = raw_rel.strip()
                if Path(rel_clean).is_absolute():
                    raise ValueError(f"Corpus entry path must be relative: {rel_clean!r} ({nat_source_path})")
                cand_path = (
                    (root / rel_clean) if rel_clean.startswith("corpus/") else (nat_source_path.parent / rel_clean)
                )
                resolved = cand_path.resolve()
                if not resolved.is_relative_to(corpus_root_resolved):
                    raise ValueError(f"Corpus entry escapes corpus/ boundary: {rel_clean!r} ({nat_source_path})")
                norm_rel = cand_path.relative_to(root).as_posix()
                fmt = str(srow.get("format") or ("per_article_dir" if cand_path.is_dir() else "single_md"))
                sha = str(
                    srow.get("sha256")
                    or (srow.get("directory_sha256") if fmt == "per_article_dir" else srow.get("body_sha256"))
                    or ""
                ).strip()
                verify_entry = {
                    **srow,
                    "local_file": norm_rel,
                    "format": fmt,
                    "sha256": sha,
                }
                cache_key = f"nat_src:{nat_source_path.as_posix()}:{norm_rel}{para_cache_suffix}"
                if parsed_corpus_cache is not None and cache_key in parsed_corpus_cache:
                    art_map = parsed_corpus_cache[cache_key]
                else:
                    art_map = _parse_corpus_entry_articles(root, verify_entry, wanted_paras=wanted_para_set)
                    if parsed_corpus_cache is not None:
                        parsed_corpus_cache[cache_key] = art_map
                for k in wanted:
                    if k in art_map:
                        full_texts.append(art_map[k])

        # 1b. Constitution consolidated edition (corpus/constitution-history/sources.json)
        if law_id == "cn_01_001":
            ch_sources = root / "corpus" / "constitution-history" / "sources.json"
            if ch_sources.is_file():
                rows = json.loads(ch_sources.read_text(encoding="utf-8"))
                eff = statute.get("effective_date", "")
                for row in rows:
                    if row.get("law_id") == "cn_01_001" and row.get("edition") == eff and row.get("file"):
                        rel_f = f"corpus/constitution-history/{row['file']}"
                        expected_sha = str(row.get("body_sha256") or "").strip()
                        if not re.fullmatch(r"[0-9a-f]{64}", expected_sha):
                            raise ValueError(f"Constitution corpus missing valid body_sha256: {rel_f}")
                        art_map = _parse_corpus_entry_articles(
                            root,
                            {
                                "id": "cn_01_001",
                                "local_file": rel_f,
                                "format": "single_md",
                                "sha256": expected_sha,
                            },
                            wanted_paras=wanted_para_set,
                        )
                        for k in wanted:
                            if k in art_map:
                                full_texts.append(art_map[k])

        # 1c. Layer-2 CnLawNational/N verbatim compiled norm quotes
        norm_quotes_by_article = _load_national_norm_quotes_for_articles(
            root, statute, wanted_set, wanted_paras=wanted_para_set
        )

    # 2. Check corpus/manifest.json (+ corpus/manifest.d/*.json) entries (for both national laws & sub-national regulations/interpretations)
    if manifest_cache is None:
        manifest_path = root / "corpus" / "manifest.json"
        if manifest_path.is_file():
            from corpus_manifest import load_corpus_manifest

            m_doc = load_corpus_manifest(root)
            manifest_entries = list(m_doc.get("corpora", []))
        else:
            manifest_entries = []
    else:
        manifest_entries = manifest_cache

    target_norm_names: set[str] = set()
    mirror_path = ""
    if statute is not None:
        mirror_path = str(statute.get("mirror_path") or "").strip()
        target_norm_names.add(normalize_law_name(statute["short_title"]))
        target_norm_names.add(normalize_law_name(statute["title_zh"]))
    elif law:
        target_norm_names.add(normalize_law_name(law))

    for entry in manifest_entries:
        norm_level = str(entry.get("norm_level") or "")
        entry_title_norm = normalize_law_name(str(entry.get("title_zh") or ""))
        entry_base_norm = re.sub(r"[（(][^（）()]*[）)]$", "", entry_title_norm).strip()
        matched_entry = False
        if statute is not None:
            if norm_level in {"nationalLaw", "constitution"}:
                if mirror_path and entry.get("china_law_path") == mirror_path:
                    matched_entry = True
                elif entry_title_norm in target_norm_names or entry_base_norm in target_norm_names:
                    matched_entry = True
                elif law_id == "cn_03_001" and entry_title_norm.startswith("民法典"):
                    matched_entry = True
        else:
            if entry_title_norm in target_norm_names or entry_base_norm in target_norm_names:
                matched_entry = True
        if not matched_entry:
            continue
        cid = f"{entry.get('id') or entry.get('local_file')}{para_cache_suffix}"
        if parsed_corpus_cache is not None and cid in parsed_corpus_cache:
            art_map = parsed_corpus_cache[cid]
        else:
            art_map = _parse_corpus_entry_articles(root, entry, wanted_paras=wanted_para_set)
            if parsed_corpus_cache is not None:
                parsed_corpus_cache[cid] = art_map
        for k in wanted:
            if k in art_map:
                full_texts.append(art_map[k])

    sample_quote = ""
    for txt in full_texts:
        first_line = next((ln.strip() for ln in txt.splitlines() if ln.strip()), "")
        if first_line:
            sample_quote = first_line
            break
    if not sample_quote:
        for k in wanted:
            if norm_quotes_by_article.get(k):
                sample_quote = norm_quotes_by_article[k][0]
                break

    return {
        "full_texts": full_texts,
        "norm_quotes_by_article": norm_quotes_by_article,
        "sample_quote": sample_quote,
    }


def _covered_by_ordered_norm_quotes(seg_norm: str, norm_quotes: list[str]) -> bool:
    """Verify seg_norm is covered strictly in order by verbatim norm quotes of one article,
    allowing at most 2 standard Chinese punctuation marks at clause boundaries."""
    nquotes = [_norm_ws(q) for q in norm_quotes if _norm_ws(q)]
    if not nquotes:
        return False
    for nq in nquotes:
        if seg_norm in nq:
            return True

    n = len(seg_norm)
    memo: dict[tuple[int, int], bool] = {}

    def _skip_bridge(pos: int, max_skip: int = 2) -> list[int]:
        positions = [pos]
        cur = pos
        steps = 0
        while cur < n and steps < max_skip and seg_norm[cur] in _BRIDGE_PUNCT_CHARS:
            cur += 1
            steps += 1
            positions.append(cur)
        return positions

    def _dfs(pos: int, start_idx: int) -> bool:
        for p_end in _skip_bridge(pos):
            if p_end == n:
                return True
        state = (pos, start_idx)
        if state in memo:
            return memo[state]
        for p in _skip_bridge(pos):
            rem = n - p
            for idx in range(start_idx, len(nquotes)):
                nq = nquotes[idx]
                # Full norm quote match at current position
                if seg_norm.startswith(nq, p):
                    if _dfs(p + len(nq), idx + 1):
                        memo[state] = True
                        return True
                # Terminal prefix of nquotes[idx] (at least 4 chars) reaching end of seg_norm
                for tail_punct in (0, 1, 2):
                    take = rem - tail_punct
                    if take >= 4 and take <= len(nq):
                        if all(ch in _BRIDGE_PUNCT_CHARS for ch in seg_norm[p + take : n]):
                            if seg_norm[p : p + take] == nq[:take]:
                                memo[state] = True
                                return True
        memo[state] = False
        return False

    # Start either at full nquotes[i] or at a suffix (>= 4 chars) of nquotes[i]
    for i, nq in enumerate(nquotes):
        if _dfs(0, i):
            return True
        max_suf = min(len(nq), n)
        for slen in range(4, max_suf):
            if seg_norm.startswith(nq[-slen:]) and _dfs(slen, i + 1):
                return True
    return False


def verify_verbatim_quote(quote: str, verified_pool: dict[str, Any], *, where: str) -> str:
    """Fail-closed verbatim statutory quote validator against verified corpus/ or CnLawNational/N."""
    if not isinstance(quote, str) or any(0xD800 <= ord(ch) <= 0xDFFF for ch in quote):
        raise ValueError(f"{where}: quote must be a valid UTF-8 string")
    cleaned = quote.strip()
    q_norm = _norm_ws(cleaned)
    if not q_norm:
        raise ValueError(f"{where}: quote must be non-empty")

    full_norms = [_norm_ws(t) for t in verified_pool.get("full_texts", []) if _norm_ws(t)]
    norm_by_art: dict[str, list[str]] = verified_pool.get("norm_quotes_by_article", {})
    has_any_source = bool(full_norms) or any(bool(v) for v in norm_by_art.values())
    if not has_any_source:
        raise ValueError(
            f"{where}: no verified statutory text found in corpus/ or CnLawNational/N for cited law/articles"
        )

    max_source_len = max(
        [len(t) for t in full_norms]
        + [sum(len(_norm_ws(x)) for x in qs) for qs in norm_by_art.values() if qs]
        + [0]
    )
    min_seg_len = min(6, max_source_len) if max_source_len > 0 else 6

    # Split on explicit ellipsis or line breaks; every segment must be non-empty and >= min_seg_len
    raw_ellipsis_parts = _ELLIPSIS_SPLIT_RE.split(cleaned)
    segments: list[str] = []
    for part in raw_ellipsis_parts:
        if not _norm_ws(part):
            raise ValueError(f"{where}: quote contains empty segment around ellipsis")
        line_parts = [ln for ln in part.splitlines() if _norm_ws(ln)]
        segments.extend(line_parts)

    if not segments:
        raise ValueError(f"{where}: quote has no verifiable statutory text segments")

    for seg in segments:
        seg_norm = _norm_ws(seg)
        if len(seg_norm) < min_seg_len:
            raise ValueError(
                f"{where}: quote segment {seg.strip()!r} is shorter than {min_seg_len} characters"
            )
        if any(seg_norm in fn for fn in full_norms):
            continue
        if any(_covered_by_ordered_norm_quotes(seg_norm, qs) for qs in norm_by_art.values() if qs):
            continue
        raise ValueError(
            f"{where}: quote segment failed verbatim substring check against verified corpus/ or "
            f"CnLawNational/N for cited article(s): {seg.strip()[:80]!r}"
        )
    return cleaned


def _collect_upstream_channel_ids(root: Path, channel: str) -> set[str]:
    if channel == "national_semantic_300":
        p = root / "reports" / "national_300_semantic_audit" / "survived_candidates.jsonl"
        if not p.is_file():
            return set()
        return {
            str(json.loads(line).get("id", "")).strip()
            for line in p.read_text(encoding="utf-8").splitlines()
            if line.strip()
        } - {""}
    if channel == "national_z3_300":
        p = root / "results" / "national_300_z3" / "z3_findings.json"
        if not p.is_file():
            return set()
        doc = json.loads(p.read_text(encoding="utf-8"))
        return {str(r.get("id", "")).strip() for r in doc.get("findings", [])} - {""}
    if channel == "national_static_300":
        p = root / "results" / "national_310" / "faults.jsonl"
        if not p.is_file():
            return set()
        return {
            str(json.loads(line).get("id", "")).strip()
            for line in p.read_text(encoding="utf-8").splitlines()
            if line.strip()
        } - {""}
    if channel == "admin_regs_z3":
        p = root / "results" / "admin_regs_z3" / "z3_findings.json"
        if not p.is_file():
            return set()
        doc = json.loads(p.read_text(encoding="utf-8"))
        return {str(r.get("id", "")).strip() for r in doc.get("findings", [])} - {""}
    if channel == "ji_static_audit":
        p = root / "results" / "ji_static_audit" / "faults.jsonl"
        if not p.is_file():
            return set()
        return {
            str(json.loads(line).get("id", "")).strip()
            for line in p.read_text(encoding="utf-8").splitlines()
            if line.strip()
        } - {""}
    return set()


def _validate_lean_proof_ref(
    root: Path,
    obj: dict[str, Any],
    *,
    where: str,
    get_module_theorems: Any,
) -> tuple[str, list[str], list[str]]:
    lean_file = obj.get("lean_file")
    if not isinstance(lean_file, str) or not lean_file.strip() or lean_file != lean_file.strip():
        raise ValueError(f"{where}: lean_file must be a non-empty trimmed path string")
    if "\\" in lean_file or lean_file.startswith("/") or ".." in Path(lean_file).parts:
        raise ValueError(f"{where}: lean_file must be a clean POSIX relative path: {lean_file!r}")
    if not lean_file.endswith(".lean") or not (
        lean_file.startswith("CnLaw/Semantics/") or lean_file.startswith("CnLaw/Findings/")
    ):
        raise ValueError(
            f"{where}: lean_file must reside under CnLaw/Semantics/ or CnLaw/Findings/ (got {lean_file!r})"
        )
    lean_abs = root / lean_file
    if not lean_abs.is_file() or lean_abs.is_symlink():
        raise ValueError(f"{where}: lean_file does not exist on disk: {lean_file}")
    if sync_registry.is_advisory_norm_module(lean_abs):
        raise ValueError(f"{where}: lean_file cannot be an advisory NormVerify module: {lean_file}")

    module_name = lean_file.removesuffix(".lean").replace("/", ".")
    public_theorems: set[str] = get_module_theorems(module_name, lean_abs)

    raw_thms = obj.get("lean_theorems")
    if not isinstance(raw_thms, list) or not raw_thms:
        raise ValueError(f"{where}: lean_theorems must be a non-empty list of public theorem names")
    lean_theorems: list[str] = []
    seen_thms: set[str] = set()
    for idx, t in enumerate(raw_thms):
        if not isinstance(t, str) or not t.strip() or t != t.strip():
            raise ValueError(f"{where}: lean_theorems[{idx}] must be a non-empty trimmed string")
        if t in seen_thms:
            raise ValueError(f"{where}: duplicate theorem {t!r} in lean_theorems")
        if t not in public_theorems:
            raise ValueError(f"{where}: missing public theorem {t!r} in {lean_file} ({module_name})")
        seen_thms.add(t)
        lean_theorems.append(t)

    patch_theorems: list[str] = []
    if "patch_theorems" in obj and obj["patch_theorems"] is not None:
        raw_patches = obj["patch_theorems"]
        if not isinstance(raw_patches, list):
            raise ValueError(f"{where}: patch_theorems must be a list of public theorem names")
        for idx, pt in enumerate(raw_patches):
            if not isinstance(pt, str) or not pt.strip() or pt != pt.strip():
                raise ValueError(f"{where}: patch_theorems[{idx}] must be a non-empty trimmed string")
            if pt in seen_thms:
                raise ValueError(f"{where}: duplicate theorem {pt!r} across lean_theorems/patch_theorems")
            if pt not in public_theorems:
                raise ValueError(f"{where}: missing public patch theorem {pt!r} in {lean_file} ({module_name})")
            seen_thms.add(pt)
            patch_theorems.append(pt)

    return lean_file, lean_theorems, patch_theorems


def load_and_validate_defect_shards(
    root: Path = ROOT,
    *,
    theorems_by_module: dict[str, list[str]] | None = None,
) -> dict[str, Any]:
    """Fail-closed validator & loader for conflict-free `data/defect_findings/*.json` shards."""
    shards_dir = root / DEFECT_SHARDS_REL
    if not shards_dir.exists():
        return {"shards": [], "findings": [], "proof_links": [], "proof_links_by_target": {}, "retired_split_ids": {}}
    if shards_dir.is_symlink() or not shards_dir.is_dir():
        raise ValueError(f"Invalid defect findings directory: {DEFECT_SHARDS_REL}")

    shard_paths = sorted(shards_dir.glob("*.json"))
    if not shard_paths:
        return {"shards": [], "findings": [], "proof_links": [], "proof_links_by_target": {}, "retired_split_ids": {}}

    eager_theorems: dict[str, list[str]] | None = theorems_by_module
    if eager_theorems is None and sync_registry.discover_public_theorems_by_module is not _ORIG_DISCOVER_PUBLIC_THEOREMS:
        eager_theorems = sync_registry.discover_public_theorems_by_module(root)

    scanned_module_cache: dict[str, set[str]] = {}

    def _get_module_theorems(module_name: str, lean_abs: Path) -> set[str]:
        if eager_theorems is not None:
            return set(eager_theorems.get(module_name, ()))
        if module_name not in scanned_module_cache:
            scanned_module_cache[module_name] = set(
                sync_registry.scan_public_theorems_in_source(lean_abs.read_text(encoding="utf-8"))
            )
        return scanned_module_cache[module_name]

    statutes_cache: dict[str, dict[str, Any]] | None = None
    live_articles_cache: dict[str, set[str]] = {}
    live_paragraphs_cache: dict[str, dict[str, set[str]]] = {}
    manifest_cache: list[dict[str, Any]] | None = None
    parsed_corpus_cache: dict[str, dict[str, str]] = {}
    upstream_ids_cache: dict[str, set[str]] = {}

    def _get_statutes() -> dict[str, dict[str, Any]]:
        nonlocal statutes_cache
        if statutes_cache is None:
            statutes_cache = _statutes(root)
        return statutes_cache

    def _get_manifest() -> list[dict[str, Any]]:
        nonlocal manifest_cache
        if manifest_cache is None:
            mpath = root / "corpus" / "manifest.json"
            if mpath.is_file():
                from corpus_manifest import load_corpus_manifest

                manifest_cache = list(load_corpus_manifest(root).get("corpora", []))
            else:
                manifest_cache = []
        return manifest_cache

    seen_finding_ids: dict[str, str] = {}
    seen_legacy_ids: dict[str, tuple[str, str]] = {}
    retired_split_ids: dict[str, list[str]] = {}
    seen_proof_targets_shard: dict[tuple[str, str], str] = {}
    seen_proof_target_files: set[tuple[str, str, str]] = set()

    validated_findings: list[dict[str, Any]] = []
    validated_proof_links: list[dict[str, Any]] = []
    proof_links_by_target: dict[tuple[str, str], list[dict[str, Any]]] = {}
    shard_names: list[str] = []

    finding_allowed_keys = {
        "id",
        "legacy_ids",
        "split_from_ids",
        "law_id",
        "law",
        "department",
        "citation_zh",
        "articles",
        "paragraphs",
        "topic_class",
        "priority",
        "title_zh",
        "summary_zh",
        "summary_en",
        "counterexample_zh",
        "quote",
        "lean_file",
        "lean_theorems",
        "patch_theorems",
        "target_citation",
        "official_url",
        "review_bucket",
        "taxonomy",
        "reviewStatus",
    }
    proof_link_allowed_keys = {
        "target_channel",
        "target_id",
        "lean_file",
        "lean_theorems",
        "patch_theorems",
        "counterexample_zh",
    }

    for shard_path in shard_paths:
        if shard_path.is_symlink() or not shard_path.is_file():
            raise ValueError(f"{shard_path.name}: shard must be a regular file")
        if not SHARD_FILENAME_RE.fullmatch(shard_path.name):
            raise ValueError(f"{shard_path.name}: invalid shard filename")
        raw_bytes = shard_path.read_bytes()
        if raw_bytes.startswith(b"\xef\xbb\xbf"):
            raise ValueError(f"{shard_path.name}: UTF-8 BOM is forbidden")
        raw_text = raw_bytes.decode("utf-8")
        try:
            doc = json.loads(raw_text, object_pairs_hook=_unique_json_object)
        except ValueError as exc:
            raise ValueError(f"{shard_path.name}: invalid JSON ({exc})") from exc

        raw_findings: list[Any] = []
        raw_links: list[Any] = []
        if isinstance(doc, dict):
            unknown_top = sorted(set(doc.keys()) - {"schema", "findings", "proof_links"})
            if unknown_top:
                raise ValueError(f"{shard_path.name}: unknown top-level field {unknown_top[0]!r}")
            if doc.get("schema") != DEFECT_SHARD_SCHEMA:
                raise ValueError(
                    f"{shard_path.name}: expected schema {DEFECT_SHARD_SCHEMA!r}, got {doc.get('schema')!r}"
                )
            if "findings" in doc:
                if not isinstance(doc["findings"], list):
                    raise ValueError(f"{shard_path.name}: findings must be a JSON array")
                raw_findings = doc["findings"]
            if "proof_links" in doc:
                if not isinstance(doc["proof_links"], list):
                    raise ValueError(f"{shard_path.name}: proof_links must be a JSON array")
                raw_links = doc["proof_links"]
        elif isinstance(doc, list):
            for idx, entry in enumerate(doc, 1):
                where_item = f"{shard_path.name} item {idx}"
                if not isinstance(entry, dict):
                    raise ValueError(f"{where_item}: expected JSON object")
                rtype = entry.get("record_type") if "record_type" in entry else entry.get("type")
                stripped = {k: v for k, v in entry.items() if k not in {"record_type", "type"}}
                if rtype == "finding":
                    raw_findings.append(stripped)
                elif rtype == "proof_link":
                    raw_links.append(stripped)
                else:
                    raise ValueError(
                        f"{where_item}: list-format shard records require type/record_type in {{'finding', 'proof_link'}}"
                    )
        else:
            raise ValueError(f"{shard_path.name}: expected schema v1 JSON object or typed record array")

        if not raw_findings and not raw_links:
            raise ValueError(f"{shard_path.name}: shard must contain at least one finding or proof_link")

        shard_names.append(shard_path.name)

        # Validate Record Type A: findings
        for idx, fobj in enumerate(raw_findings, 1):
            where = f"{shard_path.name} findings[{idx}]"
            if not isinstance(fobj, dict):
                raise ValueError(f"{where}: expected JSON object")

            # Enforce AGENTS.md Art. 1.2 doctrinal boundary BEFORE generic unknown-key check
            if "review_bucket" in fobj and fobj["review_bucket"] != "candidate_to_review":
                raise ValueError(
                    f"{where}: shard findings cannot self-mark review_bucket={fobj['review_bucket']!r} "
                    "(AGENTS.md Art. 1.2 requires human legal review)"
                )
            if fobj.get("taxonomy") is not None or fobj.get("reviewStatus") is not None:
                raise ValueError(
                    f"{where}: shard findings cannot self-assign taxonomy or reviewStatus "
                    "(AGENTS.md Art. 1.2 requires human legal review)"
                )

            unknown = sorted(set(fobj.keys()) - finding_allowed_keys)
            if unknown:
                raise ValueError(f"{where}: unknown field {unknown[0]!r}")

            fid = fobj.get("id")
            if not isinstance(fid, str) or not FINDING_ID_RE.fullmatch(fid):
                raise ValueError(
                    f"{where}: id must match {FINDING_ID_RE.pattern!r} (got {fid!r})"
                )
            if fid in seen_finding_ids:
                raise ValueError(f"{where}: duplicate finding id {fid!r} (already defined in {seen_finding_ids[fid]})")
            if fid in seen_legacy_ids:
                raise ValueError(
                    f"{where}: finding id {fid!r} collides with legacy_ids entry on {seen_legacy_ids[fid][0]} ({seen_legacy_ids[fid][1]})"
                )
            if fid in retired_split_ids:
                raise ValueError(
                    f"{where}: finding id {fid!r} collides with retired split_from_ids entry (split into {retired_split_ids[fid]})"
                )
            seen_finding_ids[fid] = where

            legacy_ids_out: list[str] = []
            if "legacy_ids" in fobj and fobj["legacy_ids"] is not None:
                raw_leg = fobj["legacy_ids"]
                if not isinstance(raw_leg, list):
                    raise ValueError(f"{where}: legacy_ids must be a list of finding ID strings")
                for l_idx, lid_old in enumerate(raw_leg):
                    if not isinstance(lid_old, str) or not FINDING_ID_RE.fullmatch(lid_old):
                        raise ValueError(
                            f"{where}: legacy_ids[{l_idx}] must match {FINDING_ID_RE.pattern!r} (got {lid_old!r})"
                        )
                    if lid_old == fid:
                        raise ValueError(f"{where}: legacy_ids[{l_idx}] cannot equal active finding id {fid!r}")
                    if lid_old in legacy_ids_out:
                        raise ValueError(f"{where}: duplicate legacy_id {lid_old!r} in legacy_ids")
                    if lid_old in seen_finding_ids:
                        raise ValueError(
                            f"{where}: legacy_id {lid_old!r} collides with active finding id in {seen_finding_ids[lid_old]}"
                        )
                    if lid_old in seen_legacy_ids:
                        raise ValueError(
                            f"{where}: ambiguous 1-to-N legacy_id {lid_old!r} already claimed by "
                            f"{seen_legacy_ids[lid_old][0]} ({seen_legacy_ids[lid_old][1]}); use split_from_ids for cross-paragraph splits"
                        )
                    if lid_old in retired_split_ids:
                        raise ValueError(
                            f"{where}: legacy_id {lid_old!r} conflicts with retired split_from_ids entry"
                        )
                    seen_legacy_ids[lid_old] = (fid, where)
                    legacy_ids_out.append(lid_old)

            split_from_out: list[str] = []
            if "split_from_ids" in fobj and fobj["split_from_ids"] is not None:
                raw_split = fobj["split_from_ids"]
                if not isinstance(raw_split, list):
                    raise ValueError(f"{where}: split_from_ids must be a list of retired finding ID strings")
                for s_idx, sid_old in enumerate(raw_split):
                    if not isinstance(sid_old, str) or not FINDING_ID_RE.fullmatch(sid_old):
                        raise ValueError(
                            f"{where}: split_from_ids[{s_idx}] must match {FINDING_ID_RE.pattern!r} (got {sid_old!r})"
                        )
                    if sid_old == fid:
                        raise ValueError(f"{where}: split_from_ids[{s_idx}] cannot equal active finding id {fid!r}")
                    if sid_old in split_from_out:
                        raise ValueError(f"{where}: duplicate split_from_id {sid_old!r} in split_from_ids")
                    if sid_old in seen_finding_ids:
                        raise ValueError(
                            f"{where}: split_from_id {sid_old!r} collides with active finding id in {seen_finding_ids[sid_old]}"
                        )
                    if sid_old in seen_legacy_ids:
                        raise ValueError(
                            f"{where}: split_from_id {sid_old!r} conflicts with 1-to-1 legacy_ids entry on {seen_legacy_ids[sid_old][0]}"
                        )
                    split_from_out.append(sid_old)
                    repls = retired_split_ids.setdefault(sid_old, [])
                    if fid not in repls:
                        repls.append(fid)

            topic_class = fobj.get("topic_class")
            if not isinstance(topic_class, str) or topic_class not in TOPIC_LABELS:
                raise ValueError(f"{where}: invalid topic_class {topic_class!r}")

            priority = fobj.get("priority")
            if priority not in {"high", "standard"}:
                raise ValueError(f"{where}: priority must be 'high' or 'standard' (got {priority!r})")

            title_zh = _validate_human_text_field(fobj.get("title_zh"), field_name="title_zh", where=where)
            summary_zh = _validate_human_text_field(fobj.get("summary_zh"), field_name="summary_zh", where=where)
            counterexample_zh = _validate_human_text_field(
                fobj.get("counterexample_zh"), field_name="counterexample_zh", where=where
            )
            summary_en = _validate_human_text_field(
                fobj.get("summary_en", ""), field_name="summary_en", where=where, allow_empty=True
            )
            target_citation = _validate_human_text_field(
                fobj.get("target_citation", ""), field_name="target_citation", where=where, allow_empty=True
            )
            official_url = str(fobj.get("official_url", "") or "").strip()
            if official_url and not official_url.startswith(("https://", "http://")):
                raise ValueError(f"{where}: official_url must start with https:// or http://")

            raw_law_id = fobj.get("law_id")
            law_id: str | None = None
            paragraph_keys: list[str] = []
            paragraph_ints: list[int] = []
            if raw_law_id is not None and raw_law_id != "":
                if not isinstance(raw_law_id, str) or raw_law_id != raw_law_id.strip():
                    raise ValueError(f"{where}: law_id must be a trimmed string")
                statutes = _get_statutes()
                if raw_law_id not in statutes:
                    raise ValueError(f"{where}: unknown national law_id {raw_law_id!r}")
                law_id = raw_law_id
                statute = statutes[law_id]
                if law_id not in live_articles_cache:
                    live_articles_cache[law_id] = _live_articles(root, statute)
                article_keys, article_ints = _normalize_article_keys(
                    fobj.get("articles"), where=where, live_keys=live_articles_cache[law_id]
                )
                if "paragraphs" in fobj and fobj["paragraphs"] is not None:
                    if law_id not in live_paragraphs_cache:
                        live_paragraphs_cache[law_id] = _live_article_paragraphs(root, statute)
                    live_p_for_art = (
                        live_paragraphs_cache[law_id].get(article_keys[0])
                        if len(article_keys) == 1
                        else None
                    )
                    paragraph_keys, paragraph_ints = _normalize_paragraph_keys(
                        fobj["paragraphs"],
                        where=where,
                        article_keys=article_keys,
                        live_paras_for_article=live_p_for_art,
                    )
                canonical_law = normalize_law_name(statute["short_title"])
                canonical_full = normalize_law_name(statute["title_zh"])
                if "law" in fobj and fobj["law"] is not None:
                    given_law = normalize_law_name(str(fobj["law"]))
                    if given_law not in {canonical_law, canonical_full}:
                        raise ValueError(
                            f"{where}: law {fobj['law']!r} disagrees with {law_id} ({statute['short_title']!r})"
                        )
                dept = statute["department"]
                if "department" in fobj and fobj["department"] is not None:
                    raw_dept = str(fobj["department"]).strip()
                    expected_depts = {dept, statute["department_en"]}
                    if raw_dept not in expected_depts:
                        raise ValueError(f"{where}: department {raw_dept!r} disagrees with {law_id} ({dept!r})")
                if "citation_zh" in fobj and fobj["citation_zh"]:
                    citation_zh = _validate_human_text_field(
                        fobj["citation_zh"], field_name="citation_zh", where=where
                    )
                    if canonical_law not in normalize_law_name(citation_zh) and canonical_full not in normalize_law_name(citation_zh):
                        raise ValueError(f"{where}: citation_zh {citation_zh!r} must reference {statute['short_title']!r}")
                else:
                    art_zh = _format_article_keys_zh(article_keys, paragraph_keys or None)
                    citation_zh = f"《{canonical_law}》{art_zh}" if art_zh else f"《{canonical_law}》"
                law_name = canonical_law
            else:
                # Sub-national statute mode: requires explicit law, department, citation_zh
                raw_law = _validate_human_text_field(fobj.get("law"), field_name="law", where=where)
                law_name = normalize_law_name(raw_law) or raw_law
                raw_dept = fobj.get("department")
                if not isinstance(raw_dept, str) or not raw_dept.strip():
                    raise ValueError(f"{where}: sub-national finding requires explicit department")
                raw_dept_clean = raw_dept.strip()
                if raw_dept_clean in DEPARTMENT_META:
                    dept = raw_dept_clean
                elif raw_dept_clean == "Constitution":
                    dept = "宪法"
                elif raw_dept_clean in SEMANTICS_DIR_TO_DEPT:
                    dept = SEMANTICS_DIR_TO_DEPT[raw_dept_clean]
                else:
                    raise ValueError(f"{where}: unknown department {raw_dept_clean!r}")
                citation_zh = _validate_human_text_field(
                    fobj.get("citation_zh"), field_name="citation_zh", where=where
                )
                article_keys, article_ints = _normalize_article_keys(
                    fobj.get("articles"), where=where, live_keys=None
                )
                if "paragraphs" in fobj and fobj["paragraphs"] is not None:
                    paragraph_keys, paragraph_ints = _normalize_paragraph_keys(
                        fobj["paragraphs"],
                        where=where,
                        article_keys=article_keys,
                        live_paras_for_article=None,
                    )

            verified_pool = extract_verified_article_texts(
                root,
                law_id=law_id,
                law=law_name,
                article_keys=article_keys,
                paragraph_keys=paragraph_keys or None,
                statutes_cache=statutes_cache,
                manifest_cache=_get_manifest(),
                parsed_corpus_cache=parsed_corpus_cache,
            )
            quote = verify_verbatim_quote(fobj.get("quote"), verified_pool, where=where)
            lean_file, lean_theorems, patch_theorems = _validate_lean_proof_ref(
                root, fobj, where=where, get_module_theorems=_get_module_theorems
            )
            all_theorems = list(dict.fromkeys(lean_theorems + patch_theorems))

            validated_findings.append(
                {
                    "shard": shard_path.name,
                    "source_channel": "deep_semantics_exposed",
                    "source_id": fid,
                    "id": fid,
                    "legacy_ids": legacy_ids_out,
                    "split_from_ids": split_from_out,
                    "law_id": law_id,
                    "law": law_name,
                    "articles": article_ints,
                    "article_keys": article_keys,
                    "paragraphs": paragraph_ints,
                    "paragraph_keys": paragraph_keys,
                    "citation_zh": citation_zh,
                    "department": dept,
                    "topic_class": topic_class,
                    "raw_kind": topic_class,
                    "priority": priority,
                    "title_zh": title_zh,
                    "summary_zh": summary_zh,
                    "summary_en": summary_en,
                    "counterexample_zh": counterexample_zh,
                    "quote": quote,
                    "target_citation": target_citation,
                    "official_url": official_url,
                    "has_lean_proof": True,
                    "lean_file": lean_file,
                    "lean_files": [lean_file],
                    "lean_theorems": all_theorems,
                    "counterexample_theorems": lean_theorems,
                    "patch_theorems": patch_theorems,
                    "review_bucket": "candidate_to_review",
                    "taxonomy": None,
                    "_articles_explicit": bool(article_ints),
                }
            )

        # Validate Record Type B: proof_links
        for idx, pobj in enumerate(raw_links, 1):
            where = f"{shard_path.name} proof_links[{idx}]"
            if not isinstance(pobj, dict):
                raise ValueError(f"{where}: expected JSON object")
            unknown = sorted(set(pobj.keys()) - proof_link_allowed_keys)
            if unknown:
                raise ValueError(f"{where}: unknown field {unknown[0]!r}")

            target_channel = pobj.get("target_channel")
            if not isinstance(target_channel, str) or target_channel not in ALLOWED_PROOF_LINK_CHANNELS:
                raise ValueError(
                    f"{where}: target_channel must be one of {list(ALLOWED_PROOF_LINK_CHANNELS)} "
                    f"(got {target_channel!r})"
                )
            target_id = pobj.get("target_id")
            if not isinstance(target_id, str) or not target_id.strip() or target_id != target_id.strip():
                raise ValueError(f"{where}: target_id must be a non-empty trimmed string")
            if target_channel not in upstream_ids_cache:
                upstream_ids_cache[target_channel] = _collect_upstream_channel_ids(root, target_channel)
            if target_id not in upstream_ids_cache[target_channel]:
                raise ValueError(
                    f"{where}: target_id {target_id!r} does not exist in upstream channel {target_channel!r}"
                )

            target_pair = (target_channel, target_id)
            prev_shard = seen_proof_targets_shard.get(target_pair)
            if prev_shard is not None and prev_shard != shard_path.name:
                raise ValueError(
                    f"{where}: cross-shard duplicate proof_link for {target_channel}:{target_id} "
                    f"(already linked in {prev_shard})"
                )
            seen_proof_targets_shard[target_pair] = shard_path.name

            lean_file, lean_theorems, patch_theorems = _validate_lean_proof_ref(
                root, pobj, where=where, get_module_theorems=_get_module_theorems
            )
            file_triple = (target_channel, target_id, lean_file)
            if file_triple in seen_proof_target_files:
                raise ValueError(
                    f"{where}: duplicate proof_link for {target_channel}:{target_id} with {lean_file}"
                )
            seen_proof_target_files.add(file_triple)

            counterexample_zh = ""
            if "counterexample_zh" in pobj and pobj["counterexample_zh"] is not None:
                counterexample_zh = _validate_human_text_field(
                    pobj["counterexample_zh"], field_name="counterexample_zh", where=where
                )

            link_rec = {
                "shard": shard_path.name,
                "target_channel": target_channel,
                "target_id": target_id,
                "lean_file": lean_file,
                "lean_theorems": lean_theorems,
                "patch_theorems": patch_theorems,
                "all_theorems": list(dict.fromkeys(lean_theorems + patch_theorems)),
                "counterexample_zh": counterexample_zh,
            }
            validated_proof_links.append(link_rec)
            proof_links_by_target.setdefault(target_pair, []).append(link_rec)

    return {
        "shards": shard_names,
        "findings": validated_findings,
        "proof_links": validated_proof_links,
        "proof_links_by_target": proof_links_by_target,
        "retired_split_ids": {k: sorted(v) for k, v in retired_split_ids.items()},
    }


def _apply_proof_links_to_inc(
    inc: dict[str, Any],
    proof_links_by_target: dict[tuple[str, str], list[dict[str, Any]]],
) -> bool:
    """Attach shard `proof_links` onto an upstream channel record before deduplication.

    Returns True iff this record transitioned from unproved (`has_lean_proof == False`) to proved.
    """
    links = proof_links_by_target.get((inc["source_channel"], inc["source_id"]))
    if not links:
        return False
    was_proved = bool(inc.get("has_lean_proof"))
    files: list[str] = []
    base_file = (inc.get("lean_file") or "").strip()
    if base_file:
        files.append(base_file)
    for extra_f in inc.get("lean_files") or []:
        if extra_f and extra_f not in files:
            files.append(extra_f)
    thms: list[str] = list(inc.get("lean_theorems") or [])
    for lk in links:
        lf = lk["lean_file"]
        if lf not in files:
            files.append(lf)
        for t in lk["all_theorems"]:
            if t not in thms:
                thms.append(t)
        if lk.get("counterexample_zh"):
            inc["counterexample_zh"] = lk["counterexample_zh"]
    files.sort(key=lambda f: (_lean_file_priority(f), f))
    inc["lean_files"] = files
    inc["lean_file"] = files[0] if files else ""
    inc["lean_theorems"] = sorted(set(thms))
    inc["has_lean_proof"] = bool(inc["lean_file"] and inc["lean_theorems"])
    return (not was_proved) and inc["has_lean_proof"]


def _apply_review_link_dispositions(
    root: Path,
    entries: list[dict[str, Any]],
    *,
    include_source_proofs: bool = False,
    retired_split_ids: dict[str, list[str]] | None = None,
) -> tuple[list[dict[str, Any]], int]:
    """Replay sharded `docs/review/links/*.jsonl` dispositions on top of adjudicated entries.

    Maintains persistent prior-disposition invalidation across event replay: once an
    entry is ``reopened``, its prior ``confirmed`` / ``resolved_false_positive``
    status and ``taxonomy`` stay invalidated through subsequent ``independent``
    reviews and can only be restored by a subsequent ``adopted`` event carrying a
    valid new ``disposition``. Conflicting dispositions across channels without an
    intervening ``reopened`` event fail closed with ``ValueError``.
    """
    retired_map = retired_split_ids or {}
    by_id: dict[str, dict[str, Any]] = {}
    state: dict[str, str] = {}
    active_disp: dict[str, str] = {}
    for entry in entries:
        ekey = entry["id"]
        if entry["review_bucket"] == "confirmed":
            state[ekey] = "decision" if "adjudication" in entry else "confirmed"
            if isinstance(entry.get("taxonomy"), str) and entry["taxonomy"]:
                active_disp[ekey] = entry["taxonomy"]
        elif entry["review_bucket"] == "resolved_false_positive":
            state[ekey] = "decision"
            active_disp[ekey] = "falsePositive"
        for rid in dict.fromkeys(
            [
                entry["primary_id"],
                *(s["id"] for s in entry["source_ids"]),
                *(entry.get("legacy_ids") or ()),
            ]
        ):
            if rid:
                by_id[rid] = entry

    links_dir = root / "docs" / "review" / "links"
    link_files = sorted(links_dir.glob("*.jsonl")) if links_dir.is_dir() else []
    if not link_files:
        resolved_fp_seed = sum(1 for e in entries if e["review_bucket"] == "resolved_false_positive")
        return entries, resolved_fp_seed

    expected_edition = ""
    skeleton_index_path = root / "reports" / "national_300_skeleton_index.json"
    if skeleton_index_path.is_file():
        skeleton_meta = json.loads(skeleton_index_path.read_text(encoding="utf-8"))
        if isinstance(skeleton_meta, dict) and isinstance(skeleton_meta.get("pinned_mirror_commit"), str):
            expected_edition = skeleton_meta["pinned_mirror_commit"].strip()

    dispositions: dict[str, str] = {}
    adopted_meta: dict[str, dict[str, str]] = {}
    invalidated_prior: set[str] = set()

    for path in link_files:
        for line_no, raw_line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if not raw_line.strip():
                continue
            link = json.loads(raw_line)
            if not isinstance(link, dict):
                raise ValueError(f"{path}:{line_no}: expected JSON object")
            kind = link.get("kind")
            ids = link.get("ids")
            source = link.get("source")
            if (
                not isinstance(ids, list)
                or not ids
                or any(not isinstance(x, str) or not x for x in ids)
                or len(set(ids)) != len(ids)
            ):
                raise ValueError(f"Missing or duplicate review IDs in {path}")
            if not isinstance(kind, str) or kind not in REVIEW_LINK_KINDS:
                raise ValueError(f"Unknown evidence type in {path}")
            if not isinstance(source, str) or not REVIEW_LINK_SOURCE_RE.fullmatch(source):
                raise ValueError(f"Invalid evidence URL in {path}")
            if "disposition" in link:
                disp = link["disposition"]
                if kind != "adopted" or not isinstance(disp, str) or disp not in REVIEW_LINK_DISPOSITIONS:
                    raise ValueError(f"Invalid disposition in {path}")
            if kind in {"independent", "adopted", "reopened"}:
                if not all(
                    isinstance(link.get(k), str) and link.get(k, "").strip()
                    for k in ("reviewer", "reason", "edition")
                ):
                    raise ValueError(f"Missing legal review evidence in {path}")
            matched_entries: dict[str, tuple[str, dict[str, Any]]] = {}
            for rid in ids:
                if rid in retired_map:
                    raise ValueError(
                        f"Review link in {path} references retired pre-split finding ID {rid!r} "
                        f"(split across paragraphs into {retired_map[rid]}); "
                        "re-attribute or reopen/re-adopt on the specific paragraph ID(s)"
                    )
                if rid in by_id:
                    ent = by_id[rid]
                    matched_entries.setdefault(ent["id"], (rid, ent))
            for ekey, (rid, ent) in matched_entries.items():
                if (
                    kind in {"independent", "adopted", "reopened"}
                    and expected_edition
                    and link["edition"] != expected_edition
                ):
                    raise ValueError(f"Check edition before reusing {rid}")
                if kind == "independent":
                    state[ekey] = "independent"
                    # Do NOT clear `invalidated_prior` (an independent review after `reopened`
                    # must not resurrect an earlier taxonomy before `adopted`), and do NOT clear
                    # `active_disp` if the entry was NOT reopened (cross-channel conflict check).
                elif kind == "reopened":
                    state[ekey] = "reopened"
                    active_disp.pop(ekey, None)
                    dispositions.pop(ekey, None)
                    adopted_meta.pop(ekey, None)
                    invalidated_prior.add(ekey)
                elif kind == "adopted":
                    if state.get(ekey) not in {"independent", "confirmed", "decision"}:
                        raise ValueError(f"Independent review missing for {rid}")
                    state[ekey] = "adopted"
                    if "disposition" in link:
                        disp = link["disposition"]
                        prev_active = active_disp.get(ekey)
                        if prev_active is not None and prev_active != disp:
                            raise ValueError(
                                f"Conflicting review disposition for {ekey}: "
                                f"{prev_active!r} vs {disp!r} (reopen first)"
                            )
                        if disp == "legislativeDefect" and not ent["has_lean_proof"]:
                            raise ValueError(
                                f"Confirming legislativeDefect without an existing Lean proof "
                                f"requires a Lean proof link: {rid}"
                            )
                        active_disp[ekey] = disp
                        dispositions[ekey] = disp
                        adopted_meta[ekey] = {
                            "disposition": disp,
                            "reviewer": link["reviewer"].strip(),
                            "note": link["reason"].strip(),
                            "source_url": f"{GITHUB_REPO}/{source}",
                        }
                    else:
                        dispositions.pop(ekey, None)
                        adopted_meta.pop(ekey, None)

    if not dispositions and not invalidated_prior:
        resolved_fp_seed = sum(1 for e in entries if e["review_bucket"] == "resolved_false_positive")
        return entries, resolved_fp_seed

    resolved_false_positive_total = 0
    for entry in entries:
        ekey = entry["id"]
        disp = dispositions.get(ekey)
        if disp == "falsePositive":
            resolved_false_positive_total += 1
            if not include_source_proofs:
                entry["review_bucket"] = "resolved_false_positive"
                entry["taxonomy"] = "falsePositive"
                if ekey in adopted_meta:
                    entry["adjudication"] = dict(adopted_meta[ekey])
        elif disp is not None:
            if not include_source_proofs:
                entry["review_bucket"] = "confirmed"
                entry["taxonomy"] = disp
                if ekey in adopted_meta:
                    entry["adjudication"] = dict(adopted_meta[ekey])
        elif not include_source_proofs:
            if ekey in invalidated_prior and entry["review_bucket"] in {"confirmed", "resolved_false_positive"}:
                entry["review_bucket"] = "candidate_to_review"
                entry["taxonomy"] = None
                entry.pop("adjudication", None)
            elif entry["review_bucket"] == "resolved_false_positive":
                resolved_false_positive_total += 1
        else:
            if entry["review_bucket"] == "resolved_false_positive" and ekey not in invalidated_prior:
                resolved_false_positive_total += 1
    return entries, resolved_false_positive_total


def _make_entry(inc: dict[str, Any]) -> dict[str, Any]:
    lean_file = (inc.get("lean_file") or "").strip()
    raw_files = [str(f).strip() for f in (inc.get("lean_files") or []) if str(f).strip()]
    if lean_file and lean_file not in raw_files:
        raw_files.append(lean_file)
    lean_files = sorted(set(raw_files), key=lambda f: (_lean_file_priority(f), f))
    primary_lean_file = lean_files[0] if lean_files else ""
    lean_theorems = sorted({t for t in (inc.get("lean_theorems") or []) if t})
    has_proof = bool(inc.get("has_lean_proof") and (primary_lean_file or lean_theorems))
    out_entry: dict[str, Any] = {
        "id": f"{inc['source_channel']}:{inc['source_id']}",
        "primary_id": inc["source_id"],
        "review_bucket": inc["review_bucket"],
        "taxonomy": inc.get("taxonomy"),
        "law": inc["law"],
        "articles": sorted({a for a in inc.get("articles", []) if a > 0}),
        "citation_zh": inc["citation_zh"],
        "department": inc["department"],
        "department_en": DEPARTMENT_META.get(inc["department"], {}).get("en", inc["department"]),
        "topic_class": inc["topic_class"],
        "topic_label_zh": TOPIC_LABELS.get(inc["topic_class"], {}).get("zh", inc["topic_class"]),
        "topic_label_en": TOPIC_LABELS.get(inc["topic_class"], {}).get("en", inc["topic_class"]),
        "priority": inc.get("priority", "standard"),
        "title_zh": inc["title_zh"],
        "summary_zh": inc["summary_zh"],
        "summary_en": inc.get("summary_en", ""),
        "counterexample_zh": inc.get("counterexample_zh", ""),
        "skeptic_reason_zh": str(inc.get("skeptic_reason_zh") or "").strip(),
        "quote": inc.get("quote", ""),
        "official_url": inc.get("official_url", ""),
        "has_lean_proof": has_proof,
        "lean_file": primary_lean_file,
        "lean_files": lean_files,
        "lean_theorems": lean_theorems,
        "source_channels": [inc["source_channel"]],
        "source_ids": [{"channel": inc["source_channel"], "id": inc["source_id"]}],
        "_raw_kind": inc.get("raw_kind", ""),
    }
    if inc.get("paragraphs"):
        out_entry["paragraphs"] = list(inc["paragraphs"])
    if inc.get("legacy_ids"):
        out_entry["legacy_ids"] = list(inc["legacy_ids"])
    return out_entry


BUCKET_SORT_RANK: dict[str, int] = {
    "confirmed": 0,
    "candidate_to_review": 1,
    "resolved_false_positive": 2,
}


def _apply_review_decisions(root: Path, entries: list[dict[str, Any]]) -> None:
    """Apply validated human legal-review decision events from review_events.jsonl.

    Offline checks validate the fields, not the identity or authority of the
    reviewer. Maintainers must check attribution against the source comment.
    Only explicit ``kind == "decision"`` events with a named reviewer,
    source comment reference, rationale, and valid 4-way
    ``disposition`` advance ledger buckets. Opinions, claims, objections, and
    revisions never change adjudication status.
    """
    from review_ledger import event_source_url, read_lines, validate_event_shape

    events_path = root / "results" / "national_300_semantic_audit" / "review_events.jsonl"
    if not events_path.is_file():
        return
    events = read_lines(events_path)
    decisions: list[dict[str, Any]] = []
    for event in events:
        validate_event_shape(event)
        if event["kind"] == "decision":
            decisions.append(event)
    if not decisions:
        return

    sem_by_id: dict[str, dict[str, Any]] = {}
    primary_by_id: dict[str, dict[str, Any]] = {}
    for entry in entries:
        primary_by_id[entry["primary_id"]] = entry
        for sid in entry["source_ids"]:
            if sid["channel"] == "national_semantic_300":
                sem_by_id[sid["id"]] = entry

    seen_event_keys: set[tuple[str, int, int | None]] = set()
    decided_by_entry: dict[str, str] = {}
    for event in decisions:
        disposition = event["disposition"]
        for cid in event["ids"]:
            dedup_key = (cid, event["comment"], event.get("pr"))
            if dedup_key in seen_event_keys:
                raise ValueError(f"Duplicate decision event: {dedup_key}")
            seen_event_keys.add(dedup_key)

            entry = sem_by_id.get(cid) or primary_by_id.get(cid)
            if entry is None:
                raise ValueError(f"Decision event references unknown ledger candidate: {cid}")

            expected_issue = DEPARTMENT_META.get(entry["department"], {}).get("issue_number")
            if expected_issue != event["issue"]:
                raise ValueError(
                    f"Decision event issue #{event['issue']} does not match department {entry['department']} "
                    f"(#{expected_issue}) for {cid}"
                )

            if disposition == "legislativeDefect" and not event.get("pr") and not entry["has_lean_proof"]:
                raise ValueError(
                    f"Confirming legislativeDefect without an existing Lean proof requires a reviewed PR: {cid}"
                )

            if entry["review_bucket"] == "confirmed" and "adjudication" not in entry:
                if entry.get("taxonomy") != disposition:
                    raise ValueError(
                        f"Decision disposition {disposition!r} conflicts with confirmed core taxonomy "
                        f"{entry.get('taxonomy')!r} for {entry['id']}"
                    )

            prev_disposition = decided_by_entry.get(entry["id"])
            if prev_disposition is not None and prev_disposition != disposition:
                raise ValueError(
                    f"Conflicting decision dispositions for {entry['id']}: "
                    f"{prev_disposition!r} vs {disposition!r}"
                )
            decided_by_entry[entry["id"]] = disposition

            if disposition == "falsePositive":
                entry["review_bucket"] = "resolved_false_positive"
                entry["taxonomy"] = "falsePositive"
            else:
                entry["review_bucket"] = "confirmed"
                entry["taxonomy"] = disposition

            adjudication: dict[str, Any] = {
                "disposition": disposition,
                "reviewer": event["reviewer"].strip(),
                "note": event["note"].strip(),
                "source_url": event_source_url(event),
            }
            if "pr" in event:
                adjudication["pr"] = event["pr"]
            entry["adjudication"] = adjudication


def build_ledger(root: Path = ROOT, *, include_source_proofs: bool = False) -> dict[str, Any]:
    """Build the complete deduplicated defect ledger deterministically."""
    from review_ledger import apply_proof_scopes, apply_screening_errata, load_screening_errata

    shard_bundle = load_and_validate_defect_shards(root)
    shard_findings: list[dict[str, Any]] = shard_bundle["findings"]
    proof_links_by_target: dict[tuple[str, str], list[dict[str, Any]]] = shard_bundle["proof_links_by_target"]
    retired_split_ids: dict[str, list[str]] = shard_bundle.get("retired_split_ids", {})

    proof_by_cand, z3_resolved_a = _load_proof_indices(root)
    apply_proof_scopes(root, proof_by_cand)
    screening_errata = load_screening_errata(root)

    # Raw channel counters for funnel transparency
    channel_raw_counts: dict[str, int] = {ch: 0 for ch in CHANNEL_ORDER}
    # Match against the original evidence of each primary record. Source links
    # may select a target explicitly, but only the final fold may expand its
    # theorems, articles or files. Otherwise one row can redirect the next.
    entries: list[dict[str, Any]] = []
    pending_merges: list[tuple[dict[str, Any], dict[str, Any]]] = []

    def add_source(inc: dict[str, Any], matched: dict[str, Any] | None = None) -> dict[str, Any]:
        if matched is None:
            matched = _make_entry(inc)
            entries.append(matched)
        else:
            pending_merges.append((matched, inc))
        if include_source_proofs:
            # The public unions lose which source supplied a shared reference.
            matched.setdefault("_source_proofs", {})[inc["source_id"]] = {
                "lean_file": inc["lean_file"],
                "lean_theorems": sorted(set(inc["lean_theorems"])),
            }
        return matched

    # ------------------------------------------------------------------
    # Channel 1: Core deep audit (results/faults.json)
    # ------------------------------------------------------------------
    faults_path = root / "results" / "faults.json"
    if faults_path.exists():
        raw_faults = json.loads(faults_path.read_text(encoding="utf-8"))
        core_rows = raw_faults if isinstance(raw_faults, list) else raw_faults.get("faults", [])
        channel_raw_counts["core_deep_audit"] = len(core_rows)
        for row in core_rows:
            cit = str(row.get("citation_zh", "")).strip()
            law, arts = parse_primary_law_and_articles(cit)
            lean_file = str(row.get("lean_file", "")).strip()
            lean_decl = str(row.get("lean_decl", "")).strip()
            dept = canonical_department("", lean_file=lean_file, law=law)
            review_status = str(row.get("reviewStatus", "")).strip()
            bucket = "confirmed" if review_status == "confirmed" else "candidate_to_review"
            expl_zh = str(row.get("explanation_zh", "")).strip()
            title_zh = expl_zh.split("。")[0].strip() if expl_zh else cit
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"
            inc = {
                "source_channel": "core_deep_audit",
                "source_id": str(row.get("id", "")).strip(),
                "law": law or cit,
                "articles": arts,
                "citation_zh": cit,
                "department": dept,
                "topic_class": map_topic_class(str(row.get("kind", ""))),
                "raw_kind": str(row.get("kind", "")),
                "priority": "high",
                "title_zh": title_zh,
                "summary_zh": expl_zh,
                "summary_en": str(row.get("explanation_en", "")).strip(),
                "counterexample_zh": "",
                "quote": str(row.get("words", "")).strip(),
                "official_url": "",
                "has_lean_proof": bool(lean_file and lean_decl),
                "lean_file": lean_file,
                "lean_theorems": [lean_decl] if lean_decl else [],
                "review_bucket": bucket,
                "taxonomy": str(row.get("taxonomy", "")).strip() if bucket == "confirmed" else None,
            }
            add_source(inc)

    # ------------------------------------------------------------------
    # Channel 3: National 300-statute dual-LLM semantic audit + Part A/B proofs
    # (Ingested right after Core so Z3 & Static & Deep-Semantics can join cleanly onto rich semantic entries)
    # ------------------------------------------------------------------
    sem_path = root / "reports" / "national_300_semantic_audit" / "survived_candidates.jsonl"
    sem_entry_by_cand_id: dict[str, dict[str, Any]] = {}
    sem_proved_raw = 0
    sem_doctrinal_raw = 0
    if sem_path.exists():
        sem_rows = [
            json.loads(line)
            for line in sem_path.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
        channel_raw_counts["national_semantic_300"] = len(sem_rows)
        for row in sorted(sem_rows, key=lambda r: str(r.get("id", "")).strip()):
            cid = str(row.get("id", "")).strip()
            pinfo = proof_by_cand.get(cid, {})
            pstatus = str(pinfo.get("proof_status", "")).strip()
            has_proof = pstatus.startswith("lean_proved") and bool(pinfo.get("lean_file"))
            if has_proof:
                sem_proved_raw += 1
            else:
                sem_doctrinal_raw += 1
            law = normalize_law_name(str(row.get("short_title") or row.get("title") or ""))
            arts = [int(a) for a in (row.get("articles") or []) if isinstance(a, int) and a > 0]
            if not arts and isinstance(row.get("primary_article"), int) and row["primary_article"] > 0:
                arts = [row["primary_article"]]
            arts = sorted(set(arts))
            art_label = _format_articles_zh(arts)
            citation_zh = f"《{law}》{art_label}" if art_label else f"《{law}》"
            dept = canonical_department(str(row.get("department", "")), law=law)
            tcls = map_topic_class(str(row.get("category", "")))
            title_zh = str(row.get("refined_title") or row.get("headline") or citation_zh).strip()
            analysis_zh = apply_screening_errata(
                screening_errata,
                "reports/national_300_semantic_audit/survived_candidates.jsonl",
                cid,
                "analysis",
                str(row.get("analysis") or ""),
            ).strip()
            skeptic_reason_zh = str(row.get("skeptic_reason") or "").strip()
            summary_zh = analysis_zh or skeptic_reason_zh or title_zh
            if "scope_title" in pinfo:
                title_zh, summary_zh = pinfo["scope_title"], pinfo["summary_zh"]
            priority = "high" if str(row.get("severity", "")).lower() == "high" or str(pinfo.get("priority", "")).lower() == "high" else "standard"

            inc = {
                "source_channel": "national_semantic_300",
                "source_id": cid,
                "law": law,
                "articles": arts,
                "citation_zh": citation_zh,
                "department": dept,
                "topic_class": tcls,
                "raw_kind": str(row.get("category", "")),
                "priority": priority,
                "title_zh": title_zh,
                "summary_zh": summary_zh,
                "summary_en": "",
                "counterexample_zh": str(row.get("counterexample", "")).strip(),
                "skeptic_reason_zh": skeptic_reason_zh,
                "quote": str(row.get("quote", "")).strip(),
                "official_url": "",
                "has_lean_proof": has_proof,
                "lean_file": str(pinfo.get("lean_file", "")).strip() if has_proof else "",
                "lean_theorems": list(pinfo.get("theorems") or []) if has_proof else [],
                "review_bucket": "candidate_to_review",
                "taxonomy": None,
            }
            if _apply_proof_links_to_inc(inc, proof_links_by_target):
                sem_proved_raw += 1
                sem_doctrinal_raw -= 1

            # Deduplicate ONLY against Core entries (distinct survived_candidates rows are already deduplicated upstream)
            def sem_eligible(existing: dict[str, Any]) -> bool:
                return (
                    "core_deep_audit" in existing["source_channels"]
                    and existing["law"] == inc["law"]
                    and not _core_semantic_incompatible(existing, inc)
                )

            matched = _pick_exact_theorem_match(entries, inc, sem_eligible)
            if matched is None:
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: sem_eligible(existing)
                    and _topics_compatible_for_merge(
                        "core_deep_audit",
                        existing["topic_class"],
                        "national_semantic_300",
                        inc["topic_class"],
                        existing.get("_raw_kind", ""),
                        inc["raw_kind"],
                    ),
                )
            sem_entry_by_cand_id[cid] = add_source(inc, matched)

    # ------------------------------------------------------------------
    # Channel 4: National 300-statute M3.4 Z3 solver (results/national_300_z3/z3_findings.json)
    # ------------------------------------------------------------------
    z3_path = root / "results" / "national_300_z3" / "z3_findings.json"
    z3_proved_raw = 0
    if z3_path.exists():
        z3_obj = json.loads(z3_path.read_text(encoding="utf-8"))
        z3_rows = z3_obj.get("findings", [])
        channel_raw_counts["national_z3_300"] = len(z3_rows)
        for row in sorted(z3_rows, key=lambda r: str(r.get("id", "")).strip()):
            zid = str(row.get("id", "")).strip()
            cit = str(row.get("citation_zh", "")).strip()
            law, arts = parse_primary_law_and_articles(cit)
            dept = canonical_department(str(row.get("department", "")), law=law)
            raw_kind = str(row.get("kind", "")).strip()
            tcls = map_topic_class(raw_kind)
            lean_file = str(row.get("lean_file", "")).strip()
            lean_decl = str(row.get("lean_decl", "")).strip()
            lean_thms = [lean_decl] if lean_decl else []

            # Enrich Z3 items resolved in Part A / Part B / LaborDispatchFine so 36/36 link to exact proofs
            explicit_sem_cid = ""
            if zid in z3_resolved_a:
                zr = z3_resolved_a[zid]
                explicit_sem_cid = str(zr.get("semantic_candidate_id", "")).strip()
                if not lean_file:
                    lean_file = str(zr.get("lean_file", "")).strip()
                for t in zr.get("theorems") or []:
                    if t and t not in lean_thms:
                        lean_thms.append(t)

            if not lean_file:
                # Match against proved Part A/B semantic records on same (law, article)
                for cid, pinfo in proof_by_cand.items():
                    if not str(pinfo.get("proof_status", "")).startswith("lean_proved"):
                        continue
                    plaw = normalize_law_name(str(pinfo.get("law", "")))
                    parts = [cn_to_int(m) for m in re.findall(r"第([0-9一二三四五六七八九十百千零〇两]+)条", str(pinfo.get("article", "")))]
                    if plaw == law and (set(arts) & set(parts)):
                        lean_file = str(pinfo.get("lean_file", "")).strip()
                        lean_thms = list(pinfo.get("theorems") or [])
                        explicit_sem_cid = cid
                        break

            has_proof = bool(lean_file and lean_thms)
            if has_proof:
                z3_proved_raw += 1

            expl_zh = str(row.get("explanation_zh", "")).strip()
            title_zh = expl_zh.split("。")[0].strip() if expl_zh else cit
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"
            witness_obj = _parse_z3_witness(row.get("z3_witness"))
            counter_zh = ""
            if isinstance(witness_obj, dict) and witness_obj:
                counter_zh = _format_z3_witness_zh(witness_obj, raw_kind)
            elif isinstance(witness_obj, str) and witness_obj:
                counter_zh = f"反例情景：{witness_obj}"

            inc = {
                "source_channel": "national_z3_300",
                "source_id": zid,
                "law": law or cit,
                "articles": arts,
                "citation_zh": cit,
                "department": dept,
                "topic_class": tcls,
                "raw_kind": raw_kind,
                "priority": "high",
                "title_zh": title_zh,
                "summary_zh": expl_zh,
                "summary_en": str(row.get("explanation_en", "")).strip(),
                "counterexample_zh": counter_zh,
                "quote": str(row.get("words", "")).strip(),
                "official_url": str(row.get("official_url", "")).strip(),
                "has_lean_proof": has_proof,
                "lean_file": lean_file,
                "lean_theorems": lean_thms,
                "review_bucket": "candidate_to_review",
                "taxonomy": None,
            }
            if _apply_proof_links_to_inc(inc, proof_links_by_target):
                z3_proved_raw += 1
            lean_thms = inc["lean_theorems"]

            matched: dict[str, Any] | None = None
            if explicit_sem_cid and explicit_sem_cid in sem_entry_by_cand_id:
                matched = sem_entry_by_cand_id[explicit_sem_cid]
            else:
                def z3_eligible(existing: dict[str, Any]) -> bool:
                    return existing["law"] == inc["law"]

                matched = _pick_exact_theorem_match(entries, inc, z3_eligible)
                if matched is None and row.get("in_semantic_audit"):
                    matched = _pick_article_match(
                        entries,
                        inc,
                        lambda existing: z3_eligible(existing)
                        and _topics_compatible_for_merge(
                            existing["source_channels"][0],
                            existing["topic_class"],
                            "national_z3_300",
                            inc["topic_class"],
                            existing.get("_raw_kind", ""),
                            raw_kind,
                        ),
                    )
            add_source(inc, matched)

    # ------------------------------------------------------------------
    # Channel 2: National 300-statute static audit (results/national_310/faults.jsonl)
    # ------------------------------------------------------------------
    static_path = root / "results" / "national_310" / "faults.jsonl"
    if static_path.exists():
        static_rows = [
            json.loads(line)
            for line in static_path.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
        channel_raw_counts["national_static_300"] = len(static_rows)
        static_lean_file = STATIC_CERTIFICATE
        static_theorems = None
        static_witnesses = {}
        # Multiple obsolete references in one provision share a static
        # record. Use the referenced statute, then its stable source ID.
        for row in sorted(static_rows, key=lambda r: (str(r.get("target_citation", "")), str(r.get("id", "")))):
            sid = str(row.get("id", "")).strip()
            cit = str(row.get("citation", "")).strip()
            law, arts = parse_primary_law_and_articles(cit)
            dept = canonical_department(str(row.get("department", "")), law=law)
            raw_kind = str(row.get("kind", "")).strip()
            tcls = map_topic_class(raw_kind)
            is_proved = str(row.get("basis", "")).strip() == "proved"
            raw_decl = row.get("lean_decl")
            lean_decl = "" if raw_decl is None else str(raw_decl).strip()
            label = f"national_static_300 {sid}"
            if is_proved:
                if lean_decl != STATIC_DECLS.get(raw_kind):
                    raise ValueError(f"{label}: invalid {raw_kind} declaration: {lean_decl!r}")
                if static_theorems is None:
                    lean_abs = root / static_lean_file
                    if not lean_abs.is_file():
                        raise ValueError(f"{label}: missing {static_lean_file}")
                    source = lean_abs.read_text(encoding="utf-8")
                    static_theorems = set(sync_registry.scan_public_theorems_in_source(source))
                    static_witnesses = static_witness_ids(source)
                if lean_decl not in static_theorems:
                    raise ValueError(f"{label}: missing theorem {lean_decl}")
                require_static_witness(static_witnesses, raw_kind, row.get("id"))
            elif lean_decl:
                raise ValueError(f"{label}: non-proved declaration")
            expl_zh = str(row.get("explanation", "")).strip()
            title_zh = expl_zh.split("。")[0].strip() if expl_zh else cit
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"

            inc = {
                "source_channel": "national_static_300",
                "source_id": sid,
                "law": law or cit,
                "articles": arts,
                "citation_zh": cit,
                "department": dept,
                "topic_class": tcls,
                "raw_kind": raw_kind,
                "priority": "high" if is_proved else "standard",
                "title_zh": title_zh,
                "summary_zh": expl_zh,
                "summary_en": "",
                "counterexample_zh": "",
                "quote": str(row.get("words", "")).strip(),
                "official_url": str(row.get("official_url", "")).strip(),
                "has_lean_proof": is_proved,
                "lean_file": static_lean_file if is_proved else "",
                "lean_theorems": [lean_decl] if lean_decl else [],
                "review_bucket": "candidate_to_review",
                "taxonomy": None,
            }
            _apply_proof_links_to_inc(inc, proof_links_by_target)

            # Merge refToInactive static hits into matching stale_or_broken_ref semantic/static entries on same (law, article)
            matched = None
            if tcls == "stale_or_broken_ref" and arts:
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: (
                        existing["law"] == inc["law"]
                        and existing["topic_class"] == "stale_or_broken_ref"
                    ),
                )
            add_source(inc, matched)

    # ------------------------------------------------------------------
    # Channel 6: State Council 584 Admin-Reg M3.4 Z3 Sweep (results/admin_regs_z3/z3_findings.json)
    # ------------------------------------------------------------------
    admin_z3_path = root / "results" / "admin_regs_z3" / "z3_findings.json"
    admin_z3_proved_raw = 0
    if admin_z3_path.exists():
        admin_z3_obj = json.loads(admin_z3_path.read_text(encoding="utf-8"))
        admin_z3_rows = admin_z3_obj.get("findings", [])
        channel_raw_counts["admin_regs_z3"] = len(admin_z3_rows)
        verified_file_theorems: dict[str, set[str]] = {}
        seen_admin_z3_ids: set[str] = set()
        for row in sorted(admin_z3_rows, key=lambda r: str(r.get("id", "")).strip()):
            azid = str(row.get("id", "")).strip()
            if not azid or azid in seen_admin_z3_ids:
                raise ValueError(f"Missing or duplicate admin_regs_z3 id: {azid!r}")
            seen_admin_z3_ids.add(azid)

            cit = str(row.get("citation_zh", "")).strip()
            parsed_law, arts = parse_primary_law_and_articles(cit)
            law = normalize_law_name(str(row.get("reg_short_title") or "")) or parsed_law or cit
            dept = _classify_admin_reg_department(str(row.get("domain", "")), law)
            raw_kind = str(row.get("kind", "")).strip()
            tcls = map_topic_class(raw_kind)

            is_proved = str(row.get("basis", "")).strip() == "proved"
            lean_file = str(row.get("lean_file", "")).strip() if is_proved else ""
            lean_decl = str(row.get("lean_decl", "")).strip() if is_proved else ""
            if is_proved:
                if not lean_file or not lean_decl:
                    raise ValueError(f"admin_regs_z3 proved finding {azid} missing lean_file or lean_decl")
                lean_abs = root / lean_file
                if not lean_abs.is_file():
                    raise ValueError(f"admin_regs_z3 finding {azid} points to missing Lean file: {lean_file}")
                if lean_file not in verified_file_theorems:
                    verified_file_theorems[lean_file] = set(
                        sync_registry.scan_public_theorems_in_source(lean_abs.read_text(encoding="utf-8"))
                    )
                if lean_decl not in verified_file_theorems[lean_file]:
                    raise ValueError(
                        f"admin_regs_z3 finding {azid} references unverified Lean theorem {lean_decl} in {lean_file}"
                    )
                admin_z3_proved_raw += 1

            expl_zh = str(row.get("explanation_zh", "")).strip()
            title_zh = expl_zh.split("。")[0].strip() if expl_zh else cit
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"

            witness_obj = _parse_z3_witness(row.get("z3_witness"))
            counter_zh = ""
            if isinstance(witness_obj, dict) and witness_obj:
                counter_zh = _format_z3_witness_zh(witness_obj, raw_kind)
            elif isinstance(witness_obj, str) and witness_obj:
                counter_zh = f"反例情景：{witness_obj}"

            inc = {
                "source_channel": "admin_regs_z3",
                "source_id": azid,
                "law": law,
                "articles": arts,
                "citation_zh": cit,
                "department": dept,
                "topic_class": tcls,
                "raw_kind": raw_kind,
                "priority": "high" if is_proved else "standard",
                "title_zh": title_zh,
                "summary_zh": expl_zh,
                "summary_en": str(row.get("explanation_en", "")).strip(),
                "counterexample_zh": counter_zh,
                "quote": str(row.get("words", "")).strip(),
                "official_url": str(row.get("official_url", "")).strip(),
                "has_lean_proof": is_proved,
                "lean_file": lean_file,
                "lean_theorems": [lean_decl] if lean_decl else [],
                "review_bucket": "candidate_to_review",
                "taxonomy": None,
            }
            if _apply_proof_links_to_inc(inc, proof_links_by_target):
                admin_z3_proved_raw += 1

            def admin_eligible(existing: dict[str, Any]) -> bool:
                return (
                    existing["source_channels"] != ["admin_regs_z3"]
                    and existing["law"] == inc["law"]
                )

            matched = _pick_exact_theorem_match(entries, inc, admin_eligible)
            if matched is None:
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: admin_eligible(existing)
                    and _topics_compatible_for_merge(
                        existing["source_channels"][0],
                        existing["topic_class"],
                        "admin_regs_z3",
                        inc["topic_class"],
                        existing.get("_raw_kind", ""),
                        raw_kind,
                    ),
                )
            add_source(inc, matched)

    # ------------------------------------------------------------------
    # Channel 7: 727 SPC/SPP Judicial Interpretations Static Audit (results/ji_static_audit/faults.jsonl)
    # ------------------------------------------------------------------
    ji_static_path = root / "results" / "ji_static_audit" / "faults.jsonl"
    ji_static_proved_raw = 0
    ji_static_mechanical_raw = 0
    if ji_static_path.exists():
        ji_rows = [
            json.loads(line)
            for line in ji_static_path.read_text(encoding="utf-8").splitlines()
            if line.strip()
        ]
        channel_raw_counts["ji_static_audit"] = len(ji_rows)
        ji_lean_file = "CnLaw/Generated/JudicialInterpAudit.lean"
        ji_lean_abs = root / ji_lean_file
        ji_verified_thms: set[str] = set()
        if ji_lean_abs.is_file():
            ji_verified_thms = set(
                sync_registry.scan_public_theorems_in_source(ji_lean_abs.read_text(encoding="utf-8"))
            )
        seen_ji_ids: set[str] = set()
        for row in sorted(ji_rows, key=lambda r: str(r.get("id", "")).strip()):
            jid = str(row.get("id", "")).strip()
            if not jid or jid in seen_ji_ids:
                raise ValueError(f"Missing or duplicate ji_static_audit id: {jid!r}")
            seen_ji_ids.add(jid)

            cit = str(row.get("citation", "")).strip()
            law, arts = _parse_ji_citation(cit)
            target_cit = str(row.get("target_citation", "")).strip()
            words = str(row.get("words", "")).strip()
            dept = _classify_ji_department(cit, target_cit, words)
            raw_kind = str(row.get("kind", "")).strip()
            tcls = map_topic_class(raw_kind)

            basis = str(row.get("basis", "")).strip()
            is_proved = basis == "proved"
            lean_decl = str(row.get("lean_decl", "")).strip() if is_proved else ""
            if is_proved:
                if not ji_lean_abs.is_file():
                    raise ValueError(f"ji_static_audit proved finding {jid} missing Lean file: {ji_lean_file}")
                if not lean_decl or lean_decl not in ji_verified_thms:
                    raise ValueError(
                        f"ji_static_audit proved finding {jid} references unverified Lean theorem {lean_decl!r} in {ji_lean_file}"
                    )
                ji_static_proved_raw += 1
            else:
                ji_static_mechanical_raw += 1

            expl_zh = str(row.get("explanation", "")).strip()
            title_zh = expl_zh.split("。")[0].strip() if expl_zh else cit
            if len(title_zh) > 88:
                title_zh = title_zh[:85].rstrip("，、：；") + "…"

            inc = {
                "source_channel": "ji_static_audit",
                "source_id": jid,
                "law": law or cit,
                "articles": arts,
                "citation_zh": cit,
                "department": dept,
                "topic_class": tcls,
                "raw_kind": raw_kind,
                "priority": "high" if is_proved else "standard",
                "title_zh": title_zh,
                "summary_zh": expl_zh,
                "summary_en": "",
                "counterexample_zh": "",
                "quote": words,
                "official_url": str(row.get("official_url", "")).strip(),
                "has_lean_proof": is_proved,
                "lean_file": ji_lean_file if is_proved else "",
                "lean_theorems": [lean_decl] if lean_decl else [],
                "review_bucket": "candidate_to_review",
                "taxonomy": None,
            }
            if _apply_proof_links_to_inc(inc, proof_links_by_target):
                ji_static_proved_raw += 1
                ji_static_mechanical_raw -= 1

            matched = None
            if tcls == "stale_or_broken_ref" and arts:
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: (
                        existing["source_channels"] != ["ji_static_audit"]
                        and existing["law"] == inc["law"]
                        and existing["topic_class"] == "stale_or_broken_ref"
                    ),
                )
            add_source(inc, matched)

    # ------------------------------------------------------------------
    # Channel 5: Deep-Semantics Exposed Conflicts Scanner + Sharded Defect Findings
    # ------------------------------------------------------------------
    raw_deep_exposed = scan_deep_semantics_conflicts(root)
    if shard_findings:
        claimed_by_file: dict[str, set[str]] = {}
        shard_ids = {f["source_id"] for f in shard_findings}
        for sf in shard_findings:
            claimed_by_file.setdefault(sf["lean_file"], set()).update(sf["lean_theorems"])
        deep_exposed = []
        for auto_inc in raw_deep_exposed:
            if auto_inc["source_id"] in shard_ids:
                raise ValueError(
                    f"Shard finding id {auto_inc['source_id']!r} collides with auto-scanned deep_semantics_exposed id"
                )
            claimed_in_file = claimed_by_file.get(auto_inc["lean_file"], set())
            auto_thms = set(auto_inc["lean_theorems"])
            if claimed_in_file and auto_thms and (auto_thms <= claimed_in_file or bool(_specific_theorems(list(auto_thms)) & claimed_in_file)):
                # Explicit shard finding already provides structured metadata for this theorem group
                continue
            deep_exposed.append(auto_inc)
    else:
        deep_exposed = raw_deep_exposed

    multi_shard_group_counts: Counter[tuple[str, tuple[int, ...], str]] = Counter(
        (sf["law"], tuple(sorted(set(sf.get("articles") or ()))), sf["topic_class"])
        for sf in shard_findings
    )
    # A scanner hit may repeat a specific proof supplied by a secondary
    # source. Index each original source separately, never the union of all
    # proofs on its owner. Do not use one scanner hit to route another.
    secondary = [(_make_entry(source), owner) for owner, source in pending_merges]
    secondary_owners = {source["id"]: owner for source, owner in secondary}
    secondary_sources = [source for source, _ in secondary]
    combined_deep_records = list(deep_exposed) + list(shard_findings)
    channel_raw_counts["deep_semantics_exposed"] = len(combined_deep_records)
    deep_exposed_new_unique = 0
    # Keep scanner groups before curated findings. A curated primary can
    # claim only one upstream slot, so arbitrate by stable source ID.
    for inc in sorted(combined_deep_records, key=lambda r: ("shard" in r, r["source_id"])):
        is_explicit_shard_finding = "shard" in inc
        has_sibling_shard_findings = (
            is_explicit_shard_finding
            and multi_shard_group_counts[
                (inc["law"], tuple(sorted(set(inc.get("articles") or ()))), inc["topic_class"])
            ]
            > 1
        )
        def deep_eligible(existing: dict[str, Any]) -> bool:
            # Never collapse two distinct deep_semantics_exposed groups or shard findings into each other
            if existing["source_channels"] == ["deep_semantics_exposed"]:
                return False
            if is_explicit_shard_finding and existing.get("_has_explicit_shard_finding"):
                return False
            return existing["law"] == inc["law"]

        matched = _pick_exact_theorem_match(entries, inc, deep_eligible)
        if matched is None and not is_explicit_shard_finding:
            # Retain exact provenance for an unnumbered proof (e.g. the
            # severance example). An explicit article must be compatible.
            def secondary_eligible(source: dict[str, Any]) -> bool:
                owner = secondary_owners[source["id"]]
                return (deep_eligible(owner) and source["law"] == inc["law"]
                        and (not inc.get("_articles_explicit", True)
                             or bool(set(inc["articles"]) & set(source["articles"]) & set(owner["articles"]))))

            origin = _pick_exact_theorem_match(secondary_sources, inc, secondary_eligible)
            if origin is not None:
                matched = secondary_owners[origin["id"]]
        if matched is None and not has_sibling_shard_findings:
            # Explicit shard findings carry author-curated problem identity; only merge on non-theorem
            # heuristics when they match an upstream candidate without collapsing distinct defects.
            if not is_explicit_shard_finding and inc.get("_articles_explicit", True):
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: deep_eligible(existing)
                    and inc["lean_file"] in existing["lean_files"],
                )
            # Same (law, article) + compatible topic class (only when articles are explicitly scoped, not a broad module header)
            if matched is None:
                matched = _pick_article_match(
                    entries,
                    inc,
                    lambda existing: deep_eligible(existing)
                    and not (
                        existing["source_ids"]
                        and existing["source_ids"][0]["id"] == "98879a7ec5f6"
                    )
                    and _topics_compatible_for_merge(
                        existing["source_channels"][0],
                        existing["topic_class"],
                        "deep_semantics_exposed",
                        inc["topic_class"],
                        existing.get("_raw_kind", ""),
                        inc["raw_kind"],
                    ),
                )
        target_entry = add_source(inc, matched)
        if is_explicit_shard_finding:
            target_entry["_has_explicit_shard_finding"] = True
            if inc.get("legacy_ids"):
                prev_leg = list(target_entry.get("legacy_ids") or [])
                target_entry["legacy_ids"] = list(dict.fromkeys([*prev_leg, *inc["legacy_ids"]]))
        if matched is None:
            deep_exposed_new_unique += 1

    # ------------------------------------------------------------------
    # All targets are fixed, including any explicit semantic-to-Z3 links.
    for target, incoming in pending_merges:
        _merge_into(target, incoming)

    # Apply verified human legal-review decision events (fail-closed)
    # ------------------------------------------------------------------
    _apply_review_decisions(root, entries)

    # ------------------------------------------------------------------
    # Finalize entries: attach review URLs, Lean GitHub URLs, strip internal fields, sort deterministically
    # ------------------------------------------------------------------
    entries, resolved_false_positive_total = _apply_review_link_dispositions(
        root,
        entries,
        include_source_proofs=include_source_proofs,
        retired_split_ids=retired_split_ids,
    )
    dept_rank = {d: i for i, d in enumerate(DEPARTMENT_ORDER)}
    for e in entries:
        e.pop("_raw_kind", None)
        e.pop("_has_explicit_shard_finding", None)
        urls = _make_review_urls(e["department"], e["citation_zh"], e["primary_id"], e["review_bucket"])
        e.update(urls)
        e["lean_file_url"] = f"{GITHUB_BLOB}/{e['lean_file']}" if e["lean_file"] else ""
        e["source_ids"].sort(key=lambda x: (CHANNEL_ORDER.index(x["channel"]) if x["channel"] in CHANNEL_ORDER else 99, x["id"]))

    entries.sort(
        key=lambda e: (
            BUCKET_SORT_RANK.get(e["review_bucket"], 9),
            0 if e["has_lean_proof"] else 1,
            0 if e["priority"] == "high" else 1,
            dept_rank.get(e["department"], 99),
            e["law"],
            e["articles"][0] if e["articles"] else 999999,
            e["id"],
        )
    )

    confirmed = [e for e in entries if e["review_bucket"] == "confirmed"]
    resolved_fp = [e for e in entries if e["review_bucket"] == "resolved_false_positive"]
    candidates = [e for e in entries if e["review_bucket"] == "candidate_to_review"]

    confirmed_by_taxonomy = Counter(e["taxonomy"] for e in confirmed if e.get("taxonomy"))
    candidates_with_lean = sum(1 for e in candidates if e["has_lean_proof"])
    candidates_doctrinal_only = len(candidates) - candidates_with_lean
    total_with_lean = sum(1 for e in entries if e["has_lean_proof"])

    by_department: list[dict[str, Any]] = []
    for dept in DEPARTMENT_ORDER:
        d_entries = [e for e in entries if e["department"] == dept]
        d_conf = sum(1 for e in d_entries if e["review_bucket"] == "confirmed")
        d_fp = sum(1 for e in d_entries if e["review_bucket"] == "resolved_false_positive")
        d_cand = sum(1 for e in d_entries if e["review_bucket"] == "candidate_to_review")
        d_cand_proved = sum(1 for e in d_entries if e["review_bucket"] == "candidate_to_review" and e["has_lean_proof"])
        meta = DEPARTMENT_META[dept]
        dept_row: dict[str, Any] = {
            "department": dept,
            "department_en": meta["en"],
            "slug": meta["slug"],
            "issue_number": meta["issue_number"],
            "issue_url": f"{GITHUB_REPO}/issues/{meta['issue_number']}",
            "total": len(d_entries),
            "confirmed": d_conf,
            "candidate_to_review": d_cand,
            "candidate_with_lean_proof": d_cand_proved,
            "candidate_doctrinal_only": d_cand - d_cand_proved,
        }
        if resolved_fp:
            dept_row["resolved_false_positive"] = d_fp
        by_department.append(dept_row)

    channel_dedup_counts = {
        ch: sum(1 for e in entries if ch in e["source_channels"]) for ch in CHANNEL_ORDER
    }

    total_raw = sum(channel_raw_counts.values())
    total_dedup = len(entries)
    adjudicated_total = len(confirmed) + len(resolved_fp)
    review_progress_pct = round((adjudicated_total / max(1, total_dedup)) * 100.0, 2)

    buckets: dict[str, dict[str, str]] = {
        "confirmed": {
            "label_zh": "已人工复核确认",
            "label_en": "Confirmed & Doctrinally Adjudicated",
        },
        "candidate_to_review": {
            "label_zh": "机器筛出待人工复核",
            "label_en": "Machine-Screened Candidates Awaiting Review",
        },
    }
    if resolved_fp:
        buckets["resolved_false_positive"] = {
            "label_zh": "已复核排除（误报/前提偏差）",
            "label_en": "Reviewed & Dismissed (False Positive)",
        }

    summary: dict[str, Any] = {
        "total_deduplicated": total_dedup,
        "confirmed_total": len(confirmed),
        "confirmed_by_taxonomy": {
            "legislativeDefect": int(confirmed_by_taxonomy.get("legislativeDefect", 0)),
            "interpretiveGap": int(confirmed_by_taxonomy.get("interpretiveGap", 0)),
            "constructiveLeave": int(confirmed_by_taxonomy.get("constructiveLeave", 0)),
        },
        "candidate_to_review_total": len(candidates),
        "candidate_with_lean_proof": candidates_with_lean,
        "candidate_doctrinal_only": candidates_doctrinal_only,
        "total_with_lean_proof": total_with_lean,
        "review_progress_pct": review_progress_pct,
        "raw_channel_counts": channel_raw_counts,
        "raw_total_before_dedup": total_raw,
        "deduplicated_merged_count": total_raw - total_dedup,
        "channel_dedup_presence": channel_dedup_counts,
        "semantic_300_proved_raw": sem_proved_raw,
        "semantic_300_doctrinal_only_raw": sem_doctrinal_raw,
        "z3_300_proved_raw": z3_proved_raw,
        "admin_regs_z3_proved_raw": admin_z3_proved_raw,
        "ji_static_proved_raw": ji_static_proved_raw,
        "ji_static_mechanical_raw": ji_static_mechanical_raw,
        "deep_semantics_exposed_scanned": channel_raw_counts["deep_semantics_exposed"],
        "deep_semantics_exposed_new_unique": deep_exposed_new_unique,
    }
    if resolved_fp:
        summary["resolved_false_positive_total"] = len(resolved_fp)
        summary["adjudicated_total"] = adjudicated_total

    return {
        "schema_version": SCHEMA_VERSION,
        "buckets": buckets,
        "summary": summary,
        "by_department": by_department,
        "channels": CHANNEL_LABELS,
        "topics": TOPIC_LABELS,
        "items": entries,
    }


def render_ledger_json(root: Path = ROOT) -> str:
    return json.dumps(build_ledger(root), ensure_ascii=False, indent=2) + "\n"


def check_topic_ledger(root: Path = ROOT, *, base: str | None = None) -> int:
    """Validate unified ledger generation deterministically in isolation.

    Topic PRs do not need to edit ``results/unified_defects_ledger.json`` (post-merge
    ``sync-status.yml`` refreshes it centrally). Always verifies deterministic build and
    the partition into confirmed, pending, and dismissed entries; when ``base`` is given, rejects stale partial
    edits to ``results/unified_defects_ledger.json``.
    """
    out_path = root / LEDGER_OUTPUT_REL
    if not out_path.is_file():
        print(f"MISSING: {LEDGER_OUTPUT_REL}", file=sys.stderr)
        return 1
    rendered = render_ledger_json(root)
    if render_ledger_json(root) != rendered:
        print("Non-deterministic unified defect ledger generation", file=sys.stderr)
        return 1
    ledger = json.loads(rendered)
    s = ledger["summary"]
    resolved_fp = int(s.get("resolved_false_positive_total", 0))
    if s["confirmed_total"] + resolved_fp + s["candidate_to_review_total"] != s["total_deduplicated"]:
        print("Unified defect ledger bucket partition invariant violated", file=sys.stderr)
        return 1
    if base is not None:
        rel = LEDGER_OUTPUT_REL.as_posix()
        try:
            prev = read_base_file(root, base, rel)
        except TopicBaseError as exc:
            print(exc, file=sys.stderr)
            return 1
        if prev is not None:
            cur = out_path.read_text(encoding="utf-8").replace("\r\n", "\n")
            prev_norm = prev.replace("\r\n", "\n")
            if cur != prev_norm and cur != rendered:
                print(
                    f"Restore base {rel} or regenerate the complete ledger with scripts/build_defect_ledger.py",
                    file=sys.stderr,
                )
                return 1
    print(
        f"Topic unified defect ledger check passed in isolation "
        f"(total={s['total_deduplicated']}, confirmed={s['confirmed_total']}, "
        f"candidate_to_review={s['candidate_to_review_total']})."
    )
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify results/unified_defects_ledger.json is up to date without writing",
    )
    parser.add_argument(
        "--check-topic",
        action="store_true",
        help="Validate unified defect ledger deterministically in isolation for topic PRs",
    )
    parser.add_argument(
        "--base",
        help="Base commit SHA for detecting partial edits to results/unified_defects_ledger.json in PRs",
    )
    args = parser.parse_args(argv)

    if args.base is not None and (not args.check_topic or not re.fullmatch(r"[a-f0-9]{40}", args.base)):
        parser.error("--base requires --check-topic and a full commit SHA")
    if args.check_topic and args.check:
        parser.error("--check-topic cannot be combined with --check")

    if args.check_topic:
        return check_topic_ledger(ROOT, base=args.base)

    out_path = ROOT / LEDGER_OUTPUT_REL
    rendered = render_ledger_json(ROOT)
    if args.check:
        if not out_path.exists():
            print(f"MISSING: {LEDGER_OUTPUT_REL}", file=sys.stderr)
            return 1
        current = out_path.read_text(encoding="utf-8").replace("\r\n", "\n")
        if current != rendered:
            print(f"OUT OF SYNC: {LEDGER_OUTPUT_REL}", file=sys.stderr)
            return 1
        ledger = json.loads(rendered)
        s = ledger["summary"]
        print(
            f"Unified 2-bucket defect ledger check passed "
            f"(total={s['total_deduplicated']}, confirmed={s['confirmed_total']}, "
            f"candidate_to_review={s['candidate_to_review_total']}, "
            f"candidate_with_lean_proof={s['candidate_with_lean_proof']})."
        )
        return 0

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(rendered, encoding="utf-8", newline="\n")
    ledger = json.loads(rendered)
    s = ledger["summary"]
    print(
        f"Wrote {LEDGER_OUTPUT_REL}: total={s['total_deduplicated']} "
        f"(confirmed={s['confirmed_total']}, candidate_to_review={s['candidate_to_review_total']}, "
        f"candidate_with_lean_proof={s['candidate_with_lean_proof']}, "
        f"deep_semantics_exposed_new_unique={s['deep_semantics_exposed_new_unique']})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
