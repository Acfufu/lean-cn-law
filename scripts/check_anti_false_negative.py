#!/usr/bin/env python3
"""Anti-false-negative static guardrail for lean-cn-law semantic models.

Complements `scripts/check_time_period_hygiene.py` (anti-false-positive fixed-day
approximation guard) by enforcing the opposite boundary of the No-Hiding Rule:
preventing defensive over-abstraction that silently erases concrete statutory
thresholds, deadlines, fine bands, multipliers, or voting ratios into opaque
`FactStatus` / `Bool` switches incapable of exposing statutory conflicts.

Rules (one-way incremental ratchet under `--check-topic --base <ref>`):
  - AFN-1 (`opaque_threshold_erasure`, BLOCKING):
      A `@[legal_model]` rule evaluator whose signature and `expected` body are
      purely opaque `FactStatus`/`Bool` (zero numeric/temporal types, zero domain
      value outputs like `SanctionBand`, and no quantitative sibling model in the
      same file covering the same article or consuming this helper), while its
      quoted statutory source contains concrete quantitative thresholds (statutory
      days/months/years deadlines, age limits, monetary amounts/fines, multipliers,
      or percentages/voting ratios) and no `-- anti-false-negative-ok: <reason>`
      waiver is present.
  - AFN-2 (`explicit_threshold_evasion`, BLOCKING):
      A declaration's own docstring or body explicitly states defensive evasion
      (e.g. "不硬编码天数/金额/比例", "不运算罚款档次", "不计算罚款") on a
      non-quantitative opaque model whose statutory clause contains quantitative
      terms, without an explicit `-- anti-false-negative-ok: <reason>` waiver.
  - AFN-3 (`undocumented_domain_narrowing`, ADVISORY):
      A public positive/monotonicity theorem in a quantitative module adds a
      non-trivial domain-narrowing hypothesis (e.g. `2 ≤ seats`, `6 ≤ months`,
      `10000 ≤ gain`) that excludes boundary points (0, 1, or threshold) without
      a companion boundary/counterexample/divergence theorem in the same module.
  - AFN-4 (`known_ledger_lead_notice`, ADVISORY):
      Cross-checks `(law_id, article)` pairs touched by changed `CnLaw/Semantics/`
      or `data/semantic_coverage/` files against `results/unified_defects_ledger.json`
      so authors immediately see known statutory conflict leads before modeling.

Usage:
  python scripts/check_anti_false_negative.py --check-topic --base origin/main
  python scripts/check_anti_false_negative.py --inventory
  python scripts/check_anti_false_negative.py --files CnLaw/Semantics/.../Foo.lean
"""

from __future__ import annotations

import argparse
from collections import defaultdict
from collections.abc import Sequence
from dataclasses import asdict, dataclass
import json
from pathlib import Path
import re
import subprocess
import sys
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import article_dedup_index as adi  # noqa: E402
from generated_hotspots import collect_topic_git_paths  # noqa: E402
from sync_registry import is_advisory_norm_module, strip_lean_comments_and_strings  # noqa: E402
from topic_base import TopicBaseError, read_base_file  # noqa: E402

WAIVER_MARKER_RE = re.compile(r"--\s*anti-false-negative-ok\s*:\s*(\S.*)")

# Strip structural / promulgation / enumeration numerals before scanning for quantitative thresholds.
_STRIP_STRUCTURAL_NUM_RE = re.compile(
    r"(?:第[一二三四五六七八九十百千万零〇两\d]+[编章节目条款项]"
    r"|\d{4}\s*年(?:\s*\d{1,2}\s*月(?:\s*\d{1,2}\s*日)?)?"
    r"|[一二三四五六七八九十〇零]{4}年"
    r"|下列(?:情形|行为|事项|条件|人员|文件|内容|职权|职责)?之一"
    r"|有下列[^，。；]{0,12}之一"
    r"|符合下列[^，。；]{0,12}之一"
    r"|前款(?:规定)?(?:的)?第?[一二三四五六七八九十\d]*项?"
    r"|(?<![一二三四五六七八九十\d])一(?:并|致|律|体|般|方|定|切|旦|经|次性|直|同|如|概|方面))"
)

_NUM = r"(?:[一二三四五六七八九十百千万亿两]+|\d+(?:\.\d+)?)"
QUANTITATIVE_CLAUSE_RULES: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("statutory_deadline_days", re.compile(rf"{_NUM}(?:个)?(?:工作)?[日天](?:以[上下内前后]|内|前|后)")),
    ("statutory_deadline_months_years", re.compile(rf"{_NUM}(?:个?月|年)(?:以[上下内前后]|内|前|后)")),
    ("statutory_age", re.compile(rf"{_NUM}周岁")),
    ("statutory_money_or_fine", re.compile(rf"{_NUM}(?:亿元|万元|千元|百元|元)")),
    ("statutory_multiplier", re.compile(rf"{_NUM}倍(?:以[上下内])?")),
    (
        "statutory_ratio_or_pct",
        re.compile(
            rf"(?:百分之{_NUM}|{_NUM}%|(?<!之)[二三四五六七八九十\d]+分之[一二三四五六七八九十\d]+|过半数|半数以上)"
        ),
    ),
)

# Explicit defensive threshold-evasion statements inside a declaration's own doc/body.
# Deliberately excludes legitimate TimePeriod notes like "不硬编码90天近似" when the declaration
# actually uses Ymd/TimePeriod/Nat (guarded by `not has_quant_code`).
EXPLICIT_EVASION_RE = re.compile(
    r"不硬编码(?:[^，。；\n]{0,10})(?:天数|日数|期限|金额|罚款|倍数|比例|数额|数值)"
    r"|不(?:运算|计算|建模|处理)罚款(?:档次|幅度|数额|倍数)?"
    r"|(?:天数|日数|金额|罚款倍数|比例)(?:均)?由外部核定(?:，|,)不硬编码"
)

# Non-quantitative opaque types permitted inside an opaque boolean/FactStatus evaluator signature.
_OPAQUE_BASE_TYPES: frozenset[str] = frozenset(
    {"FactStatus", "Bool", "Option", "Prod", "CnLaw", "Organization", "LegalModel"}
)

# Indicators of real quantitative/temporal logic in a declaration's signature or expected body.
_QUANT_CODE_RE = re.compile(
    r"\b(?:Nat|Int|Rat|Ymd|PeriodSpec|ExcessRatioBand|Allocation|Money|Fen|Yuan|"
    r"addMonths|addYears|subMonths|computePeriodEnd|distance|minExcess|maxExcess|"
    r"atLeast|atMost|between|withinDays|withinMonths|withinYears|FineBand|FineRange|SanctionBand)\b"
    r"|[≤≥+*/]"
    r"|(?<![=-])>(?!=)"
    r"|<(?!-)"
    r"|(?<![A-Za-z0-9_.])\d+(?![A-Za-z0-9_])"
)

_ENUM_OR_META_TYPE_RE = re.compile(
    r"LegalModel\.EnumerationMapping|OrganizationReferences|\bList\s+[A-Z]|"
    r"@\[[^\]]*legal_(?:non_action|action|edition_family|validity_event|provision_change)"
)

_LEGAL_MODEL_DEF_RE = re.compile(
    r"(?m)^[ \t]*(?:@\[[^\]]*\blegal_model\b[^\]]*\][ \t]*(?:\n[ \t]*@\[[^\]]*\][ \t]*)*\n?[ \t]*)"
    r"(?:(?:private|protected|public|noncomputable|unsafe|partial)\s+)*"
    r"(?:def|abbrev)\s+([A-Za-z_][A-Za-z0-9_']*)"
)

_STRUCT_BLOCK_RE = re.compile(
    r"(?m)^[ \t]*(?:@\[[^\]]*\]\s*)*(?:private\s+|protected\s+)?structure\s+([A-Za-z_][A-Za-z0-9_']*)"
    r"([\s\S]*?)(?=^[ \t]*(?:@\[|(?:private\s+|protected\s+)?(?:def|abbrev|theorem|lemma|structure|inductive|class|instance|end|section|namespace)\b)|\Z)"
)

_ARTICLE_ID_IN_SOURCE_RE = re.compile(
    r"(?:inEdition\s+⟨[^⟩]+⟩|fromFamily\s+\S+\s+\S+|\.source\s+\S+|provision\s*:=\s*⟨[^,]+,[^,]+,)"
    r"\s*(?:\(?(?:(?:ArticleId)?\.)?(?:ordinary|inserted)\s+)?(\d+)"
)
_SOURCE_DELEGATE_RE = re.compile(r"\bsource\s*:=\s*([A-Za-z_][A-Za-z0-9_']*)\.reading\.source\b")
_STRING_LIT_RE = re.compile(r'"((?:[^"\\]|\\.)*)"')
_CN_CHAR_RE = re.compile(r"[\u4e00-\u9fff]")

# AFN-3: positive/monotonicity theorem adding suspicious domain-narrowing lower-bound hypothesis.
_THEOREM_START_RE = re.compile(
    r"(?m)^[ \t]*(?:@\[[^\]]*\]\s*)*(?:protected\s+)?(?:theorem|lemma)\s+([A-Za-z_][A-Za-z0-9_']*)"
)
_POSITIVE_THM_NAME_RE = re.compile(
    r"(?:monotone|non_decreasing|no_conflict|no_inversion|no_gap|no_overlap|consistent|valid|sound|safe|ceiling|fine|rate|tax|quorum|threshold)",
    re.I,
)
_NARROWING_HYP_RE = re.compile(
    r"\(\s*[A-Za-z_][A-Za-z0-9_']*\s*:\s*"
    r"(?:(?:[2-9]|\d{2,})\s*(?:≤|<=|<)\s*[A-Za-z_][A-Za-z0-9_']*"
    r"|[A-Za-z_][A-Za-z0-9_']*\s*(?:≥|>=|>)\s*(?:[1-9]\d*))"
    r"\s*\)"
)
_COMPANION_PROBE_RE = re.compile(
    r"(?:DisagreeOn|inversion|cliff|gap|overlap|unsat|deadlock|conflict|contradict|counterexample|disagree|diverg|boundary|edge|zero|empty|cannot_reduce|no_window)",
    re.I,
)


@dataclass(frozen=True)
class Finding:
    rule: str  # AFN-1 | AFN-2 | AFN-3 | AFN-4
    code: str
    blocking: bool
    path: str
    line: int
    declaration: str
    detail: str
    waived_reason: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)


def _strip_outer_parens(text: str) -> str:
    return adi._strip_outer_parens(text)


def _is_pure_opaque_signature(sig: str, opaque_structs: set[str]) -> bool:
    """Return True iff `sig` represents a function evaluator using ONLY opaque `FactStatus`/`Bool`
    types (and local pure-`FactStatus`/`Bool` structures), with zero numeric/temporal/domain-value types."""
    # Require a function arrow (`→` or `->`) or explicit binder parameters so constant tags like
    # `LegalModel MyEnum` or `LegalModel (List X)` are never flagged.
    lm_m = adi._LEGAL_MODEL_WRAP_RE.search(sig)
    inner = _strip_outer_parens(lm_m.group(1)) if lm_m else _strip_outer_parens(sig)
    if "→" not in inner and "->" not in inner and ":" not in sig.split("LegalModel")[0]:
        return False

    # Inspect all type tokens in binders and LegalModel argument.
    normalized = inner.replace("->", "→")
    parts = adi._split_top_level(normalized, "→")
    if len(parts) < 2 and "(" not in sig.split("LegalModel")[0]:
        return False

    # Any String / Nat / Int / Rat / Ymd / domain value struct immediately disqualifies opaque classification.
    allowed = _OPAQUE_BASE_TYPES | opaque_structs
    type_idents = re.findall(r"\b[A-Z][A-Za-z0-9_']*\b", sig)
    if not type_idents:
        return False
    return all(tok in allowed for tok in type_idents)


def _classify_local_structs(file_cleaned: str) -> tuple[set[str], set[str]]:
    """Partition local `structure` names into (opaque_factstatus_structs, quantitative_structs)."""
    opaque_structs: set[str] = set()
    quant_structs: set[str] = set()
    for sm in _STRUCT_BLOCK_RE.finditer(file_cleaned):
        sname, sbody = sm.group(1), sm.group(2)
        if _QUANT_CODE_RE.search(sbody):
            quant_structs.add(sname)
            continue
        field_types = re.findall(r":\s*([^\n:=]+)", sbody)
        if not field_types:
            continue
        all_type_idents = [tok for ft in field_types for tok in re.findall(r"\b[A-Z][A-Za-z0-9_']*\b", ft)]
        if all_type_idents and all(tok in _OPAQUE_BASE_TYPES for tok in all_type_idents):
            opaque_structs.add(sname)
    return opaque_structs, quant_structs


def _extract_primary_source_quotes(chunk: str) -> list[str]:
    """Extract statutory source quotation string(s) attached to this `@[legal_model]` declaration."""
    m = re.search(
        r"\bsource\s*:=(.*?)(?:\bmethods\s*:=|\bconclusion\s*:=|\bsupporting\s*:=|\bscopeNote\s*:=|\bexternalFacts\s*:=|\Z)",
        chunk,
        re.S,
    )
    if m:
        seg = m.group(1)
    else:
        m2 = re.search(r"LegalModel\.(?:literal|systematic)\s*\((.*?)\)", chunk, re.S)
        seg = m2.group(1) if m2 else ""
    if not seg:
        return []
    quotes: list[str] = []
    for sm in _STRING_LIT_RE.finditer(seg):
        val = sm.group(1)
        if len(_CN_CHAR_RE.findall(val)) >= 6:
            quotes.append(val)
    return quotes


def _extract_sig_and_expected(chunk_cleaned: str) -> tuple[str, str]:
    dm = adi._DEF_HEAD_RE.match(chunk_cleaned)
    if not dm:
        return "", ""
    rest = chunk_cleaned[dm.end() :]
    idx = adi._find_top_level(rest, ":=")
    if idx == -1:
        return rest.strip(), ""
    sig = rest[:idx].strip()
    body = rest[idx + 2 :].strip()
    is_lm = bool(adi._LEGAL_MODEL_WRAP_RE.search(sig))
    exp = adi._extract_expected_expr(body, is_lm)
    return sig, exp


def _find_waiver(raw: str, decl_start: int, decl_end: int) -> str | None:
    """Check lines immediately preceding the declaration (up to 4 non-blank comment lines) or inside it."""
    prefix_start = max(0, decl_start - 400)
    prefix_lines = raw[prefix_start:decl_start].splitlines()[-5:]
    for ln in reversed(prefix_lines):
        wm = WAIVER_MARKER_RE.search(ln)
        if wm:
            return wm.group(1).strip()
        stripped = ln.strip()
        if stripped and not stripped.startswith(("--", "/--", "/-", "@[", "*")) and not stripped.endswith("-/"):
            break
    for ln in raw[decl_start:decl_end].splitlines():
        wm = WAIVER_MARKER_RE.search(ln)
        if wm:
            return wm.group(1).strip()
    return None


def _extract_own_doc(raw: str, decl_start: int) -> str:
    """Extract only the immediate `/-- ... -/` docstring directly before a declaration (never module `/-! ... -/`)."""
    prefix = raw[max(0, decl_start - 800) : decl_start].rstrip()
    if not prefix.endswith("-/"):
        return ""
    open_idx = prefix.rfind("/--")
    if open_idx == -1:
        return ""
    # Ensure no unrelated declaration sits between `/-- ... -/` and `decl_start`.
    between = prefix[prefix.rfind("-/") + 2 :].strip()
    if between:
        return ""
    return prefix[open_idx:]


def _match_quantitative_threshold(quotes: Sequence[str]) -> tuple[str, str] | None:
    for q in quotes:
        cleaned = _STRIP_STRUCTURAL_NUM_RE.sub("", q)
        for kind, rx in QUANTITATIVE_CLAUSE_RULES:
            hm = rx.search(cleaned)
            if hm:
                return kind, hm.group(0)
    return None


def scan_source(rel_path: str, raw_source: str, *, include_advisory: bool = True) -> list[Finding]:
    """Scan a single `CnLaw/Semantics/**/*.lean` source string for AFN-1, AFN-2, and AFN-3."""
    raw = raw_source.replace("\r\n", "\n")
    file_cleaned = strip_lean_comments_and_strings(raw)
    opaque_structs, quant_structs = _classify_local_structs(file_cleaned)

    matches = list(_LEGAL_MODEL_DEF_RE.finditer(raw))
    decl_records: list[dict[str, Any]] = []
    art_has_quant: set[str] = set()
    consumed_by_quant: set[str] = set()

    for idx, m in enumerate(matches):
        start = m.start()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(raw)
        chunk = raw[start:end]
        stop_m = re.search(
            r"(?m)^[ \t]*(?:theorem|lemma|example|structure|inductive|class|instance|end\s|section\s|namespace\s)\b",
            chunk,
        )
        if stop_m:
            end = start + stop_m.start()
            chunk = raw[start:end]

        decl_name = m.group(1)
        line = raw.count("\n", 0, start) + 1
        code_only = strip_lean_comments_and_strings(chunk)
        if _ENUM_OR_META_TYPE_RE.search(code_only) or "withExpected" in code_only or "mapSingleExplicit" in code_only:
            continue

        sig, exp = _extract_sig_and_expected(code_only)
        refs_quant_struct = any(re.search(rf"\b{re.escape(sn)}\b", sig) for sn in quant_structs)
        has_quant_code = bool(
            _QUANT_CODE_RE.search(sig) or _QUANT_CODE_RE.search(exp) or refs_quant_struct
        )
        is_opaque = (not has_quant_code) and _is_pure_opaque_signature(sig, opaque_structs)
        arts = set(_ARTICLE_ID_IN_SOURCE_RE.findall(chunk))
        source_delegates = set(_SOURCE_DELEGATE_RE.findall(chunk))
        quotes = _extract_primary_source_quotes(chunk)
        own_doc = _extract_own_doc(raw, start)
        waiver = _find_waiver(raw, start, end)

        if has_quant_code:
            art_has_quant.update(arts)
            consumed_by_quant.update(source_delegates)
            for ref_name in re.findall(r"\b([A-Za-z_][A-Za-z0-9_']*)\.expected\b", exp):
                consumed_by_quant.add(ref_name)

        decl_records.append(
            {
                "name": decl_name,
                "line": line,
                "arts": arts,
                "quotes": quotes,
                "own_doc": own_doc,
                "chunk": chunk,
                "has_quant_code": has_quant_code,
                "is_opaque": is_opaque,
                "waiver": waiver,
            }
        )

    findings: list[Finding] = []
    for rec in decl_records:
        decl_name = rec["name"]
        line = rec["line"]
        waiver = rec["waiver"]
        quant_match = _match_quantitative_threshold(rec["quotes"])

        # AFN-2: explicit defensive threshold-evasion phrase inside declaration's own doc/body.
        evasion_m = EXPLICIT_EVASION_RE.search(rec["own_doc"] + "\n" + rec["chunk"])
        if evasion_m and not rec["has_quant_code"] and (quant_match is not None or "罚款" in evasion_m.group(0)):
            findings.append(
                Finding(
                    rule="AFN-2",
                    code="explicit_threshold_evasion",
                    blocking=waiver is None,
                    path=rel_path,
                    line=line,
                    declaration=decl_name,
                    detail=(
                        f"declaration explicitly waives concrete statutory thresholds (`{evasion_m.group(0)}`) "
                        "without quantitative modeling; `check_time_period_hygiene.py` only forbids "
                        "approximating calendar months/years as 90/180/365 days, never literal days/amounts/multiples"
                    ),
                    waived_reason=waiver,
                )
            )
            continue

        # AFN-1: opaque FactStatus/Bool erasure of concrete statutory thresholds.
        if not rec["is_opaque"] or quant_match is None:
            continue
        if decl_name in consumed_by_quant:
            continue
        if rec["arts"] and (rec["arts"] & art_has_quant):
            continue
        q_kind, q_phrase = quant_match
        findings.append(
            Finding(
                rule="AFN-1",
                code="opaque_threshold_erasure",
                blocking=waiver is None,
                path=rel_path,
                line=line,
                declaration=decl_name,
                detail=(
                    f"quoted statutory text contains concrete threshold `{q_phrase}` ({q_kind}), "
                    "but this `@[legal_model]` (and all sibling models for the same article in this file) "
                    "collapses it into an opaque `FactStatus`/`Bool` switch with zero numeric/date types"
                ),
                waived_reason=waiver,
            )
        )

    # AFN-3 (advisory): suspicious domain-narrowing hypotheses on positive theorems without companion probes.
    if include_advisory and _QUANT_CODE_RE.search(file_cleaned):
        has_companion_probe = bool(_COMPANION_PROBE_RE.search(file_cleaned))
        if not has_companion_probe:
            cleaned_lines = file_cleaned.split("\n")
            thm_matches = list(_THEOREM_START_RE.finditer(file_cleaned))
            for idx, tm in enumerate(thm_matches):
                tname = tm.group(1)
                if not _POSITIVE_THM_NAME_RE.search(tname):
                    continue
                tline = file_cleaned.count("\n", 0, tm.start()) + 1
                next_pos = thm_matches[idx + 1].start() if idx + 1 < len(thm_matches) else len(file_cleaned)
                stmt_head = file_cleaned[tm.start() : min(next_pos, tm.start() + 600)].split(":=", 1)[0]
                hm = _NARROWING_HYP_RE.search(stmt_head)
                if hm:
                    findings.append(
                        Finding(
                            rule="AFN-3",
                            code="undocumented_domain_narrowing",
                            blocking=False,
                            path=rel_path,
                            line=tline,
                            declaration=tname,
                            detail=(
                                f"positive theorem restricts input domain via `{hm.group(0)}` with no "
                                "companion boundary/counterexample/divergence theorem in this module; "
                                "verify excluded boundary points (0, 1, or threshold) do not hide a statutory conflict"
                            ),
                        )
                    )
                    break  # at most 1 advisory per file to keep signal crisp

    return findings


def _load_ledger_index_by_law_article(root: Path) -> dict[tuple[str, int], list[dict[str, Any]]]:
    """Build `(law_id, article_int) -> list[ledger_item]` from the committed unified ledger & skeleton index."""
    ledger_path = root / "results" / "unified_defects_ledger.json"
    skel_path = root / "reports" / "national_300_skeleton_index.json"
    if not ledger_path.is_file() or not skel_path.is_file():
        return {}
    try:
        skel = json.loads(skel_path.read_text(encoding="utf-8"))
        ledger = json.loads(ledger_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return {}

    name_to_id: dict[str, str] = {}
    for st in skel.get("statutes", []):
        lid = str(st.get("law_id") or "").strip()
        if not lid:
            continue
        for key in ("short_title", "title_zh"):
            raw_nm = str(st.get(key) or "").strip()
            if raw_nm:
                norm = re.sub(r"^中华人民共和国", "", raw_nm.strip("《》")).strip()
                name_to_id[norm] = lid

    by_pair: dict[tuple[str, int], list[dict[str, Any]]] = defaultdict(list)
    for item in ledger.get("items", []):
        if item.get("review_bucket") == "resolved_false_positive":
            continue
        raw_law = str(item.get("law") or "").strip()
        norm_law = re.sub(r"^中华人民共和国", "", raw_law.strip("《》")).strip()
        lid = name_to_id.get(norm_law)
        if not lid:
            continue
        for art in item.get("articles") or []:
            try:
                anum = int(art)
            except (TypeError, ValueError):
                continue
            by_pair[(lid, anum)].append(
                {
                    "id": str(item.get("id") or ""),
                    "citation_zh": str(item.get("citation_zh") or ""),
                    "topic_class": str(item.get("topic_class") or ""),
                    "title_zh": str(item.get("title_zh") or ""),
                    "review_bucket": str(item.get("review_bucket") or ""),
                }
            )
    return dict(by_pair)


def lookup_known_defect_leads(
    root: Path,
    law_id: str,
    article: str | None = None,
) -> list[dict[str, Any]]:
    """Return known defect ledger leads for a `law_id` (optionally filtered to one `article`)."""
    index = _load_ledger_index_by_law_article(root)
    if not index:
        return []
    lid = law_id.strip()
    art_num: int | None = None
    if article is not None and str(article).strip():
        m = re.search(r"(\d+)", str(article))
        if m:
            art_num = int(m.group(1))

    seen: set[str] = set()
    out: list[dict[str, Any]] = []
    for (k_lid, k_art), leads in sorted(index.items()):
        if k_lid != lid:
            continue
        if art_num is not None and k_art != art_num:
            continue
        for lead in leads:
            if lead["id"] in seen:
                continue
            seen.add(lead["id"])
            out.append({"article": k_art, **lead})
    return out


def find_known_ledger_leads_for_paths(root: Path, changed_paths: Sequence[str]) -> list[Finding]:
    """AFN-4 (advisory): surface known defect ledger leads overlapping changed Semantics/coverage articles."""
    index = _load_ledger_index_by_law_article(root)
    if not index:
        return []

    touched_pairs: dict[tuple[str, int], str] = {}
    for raw_rel in sorted({p.strip().replace("\\", "/") for p in changed_paths}):
        target = root / raw_rel
        if not target.is_file():
            continue
        if raw_rel.startswith("data/semantic_coverage/") and raw_rel.endswith(".json"):
            try:
                rows = json.loads(target.read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError):
                continue
            if not isinstance(rows, list):
                continue
            for row in rows:
                if not isinstance(row, dict):
                    continue
                lid = str(row.get("law_id") or "").strip()
                m = re.search(r"(\d+)", str(row.get("article") or ""))
                if lid and m:
                    touched_pairs.setdefault((lid, int(m.group(1))), raw_rel)
        elif raw_rel.startswith("CnLaw/Semantics/") and raw_rel.endswith(".lean"):
            text = target.read_text(encoding="utf-8", errors="replace")
            for m in re.finditer(
                r'\.inEdition\s+⟨"(cn_\d{2}_\d{3})",\s*"[^"]+"⟩\s+(?:\(?(?:(?:ArticleId)?\.)?(?:ordinary|inserted)\s+)?(\d+)',
                text,
            ):
                touched_pairs.setdefault((m.group(1), int(m.group(2))), raw_rel)

    findings: list[Finding] = []
    seen_ids: set[str] = set()
    for (lid, anum), rel_path in sorted(touched_pairs.items()):
        for lead in index.get((lid, anum), []):
            if lead["id"] in seen_ids:
                continue
            seen_ids.add(lead["id"])
            findings.append(
                Finding(
                    rule="AFN-4",
                    code="known_ledger_lead_notice",
                    blocking=False,
                    path=rel_path,
                    line=1,
                    declaration=f"{lid}#art{anum}",
                    detail=(
                        f"existing defect-ledger lead `{lead['id']}` ({lead['citation_zh']}): "
                        f"{lead['title_zh']} — verify the model faithfully captures this boundary/conflict "
                        "instead of abstracting it away"
                    ),
                )
            )
    return findings


def _resolve_base_sha(root: Path, base: str) -> str:
    return subprocess.check_output(
        ["git", "rev-parse", "--verify", "--end-of-options", f"{base}^{{commit}}"],
        cwd=root,
        text=True,
    ).strip()


def run_topic_check(
    root: Path,
    base_sha: str,
    *,
    changed_paths: Sequence[str] | None = None,
) -> dict[str, Any]:
    """Run one-way ratchet anti-false-negative checks on changed files relative to `base_sha`."""
    paths = list(changed_paths) if changed_paths is not None else collect_topic_git_paths(root, base_sha)["all"]
    sem_paths = sorted(
        {
            p.strip().replace("\\", "/")
            for p in paths
            if p.strip().replace("\\", "/").startswith("CnLaw/Semantics/")
            and p.strip().replace("\\", "/").endswith(".lean")
            and (root / p.strip().replace("\\", "/")).is_file()
        }
    )

    findings: list[Finding] = []
    for rel in sem_paths:
        full = root / rel
        if is_advisory_norm_module(full):
            continue
        head_text = full.read_text(encoding="utf-8", errors="replace")
        head_findings = scan_source(rel, head_text)
        if not head_findings:
            continue

        base_text: str | None = None
        try:
            base_text = read_base_file(root, base_sha, rel)
        except TopicBaseError:
            base_text = None

        if base_text is not None:
            base_findings = scan_source(rel, base_text)
            base_keys = {(f.rule, f.declaration) for f in base_findings}
            head_findings = [f for f in head_findings if (f.rule, f.declaration) not in base_keys]

        findings.extend(head_findings)

    findings.extend(find_known_ledger_leads_for_paths(root, paths))

    blocking = [f for f in findings if f.blocking]
    waived = [f for f in findings if f.waived_reason is not None]
    advisory = [f for f in findings if not f.blocking and f.waived_reason is None]
    return {
        "scanned_files": len(sem_paths),
        "blocking": [f.to_dict() for f in blocking],
        "advisory": [f.to_dict() for f in advisory],
        "waived": [f.to_dict() for f in waived],
    }


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument(
        "--check-topic",
        action="store_true",
        help="fail on newly introduced opaque-threshold erasure / explicit evasion vs --base (no-op without --base)",
    )
    mode.add_argument(
        "--inventory",
        action="store_true",
        help="advisory full-repo diagnostic scan across all CnLaw/Semantics/**/*.lean",
    )
    mode.add_argument(
        "--files",
        nargs="+",
        help="check specific Lean files (fails on unwaived blocking AFN-1/AFN-2 findings)",
    )
    parser.add_argument("--base", help="Git base commit/ref for --check-topic")
    parser.add_argument("--strict", action="store_true", help="Also fail on advisory AFN-3/AFN-4 findings")
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON output")
    args = parser.parse_args(argv)

    if args.check_topic:
        if not args.base:
            payload = {"skipped": True, "reason": "no --base provided (push/main mode)"}
            if args.json:
                print(json.dumps(payload, ensure_ascii=False, indent=2))
            else:
                print("Anti-false-negative check skipped (no --base provided; push/main mode).")
            return 0
        base_sha = _resolve_base_sha(ROOT, args.base)
        report = run_topic_check(ROOT, base_sha)
        if args.json:
            print(json.dumps(report, ensure_ascii=False, indent=2))
        else:
            for item in report["waived"]:
                print(f"WAIVED {item['rule']} {item['path']}:{item['line']} ({item['declaration']}): {item['waived_reason']}")
            for item in report["advisory"]:
                print(f"ADVISORY {item['rule']} {item['path']}:{item['line']} ({item['declaration']}): {item['detail']}")
            for item in report["blocking"]:
                print(f"ERROR {item['rule']} {item['path']}:{item['line']} ({item['declaration']}): {item['detail']}")
            if report["blocking"]:
                print(
                    f"\nAnti-false-negative check FAILED: {len(report['blocking'])} blocking issue(s) across "
                    f"{report['scanned_files']} file(s).\n"
                    "Fix: model statutory deadlines/amounts/multiples/ratios with exact Nat/Int/Rat/Ymd/TimePeriod "
                    "types instead of opaque FactStatus switches, or document a justified non-quantitative slice "
                    "with `-- anti-false-negative-ok: <specific reason>` (see docs/tooling/anti-false-negative.md)."
                )
            else:
                print(
                    f"Anti-false-negative check passed ({report['scanned_files']} file(s) scanned, "
                    f"0 blocking, {len(report['advisory'])} advisory, {len(report['waived'])} waived)."
                )
        has_fail = bool(report["blocking"]) or (args.strict and bool(report["advisory"]))
        return 1 if has_fail else 0

    all_findings: list[Finding] = []
    scanned = 0
    if args.inventory:
        for full in sorted((ROOT / "CnLaw/Semantics").rglob("*.lean")):
            if is_advisory_norm_module(full):
                continue
            rel = full.relative_to(ROOT).as_posix()
            scanned += 1
            all_findings.extend(scan_source(rel, full.read_text(encoding="utf-8", errors="replace")))
    else:
        for raw_p in args.files:
            p = Path(raw_p)
            if not p.is_absolute():
                p = ROOT / p
            if not p.is_file():
                raise FileNotFoundError(f"File not found: {raw_p}")
            rel = p.resolve().relative_to(ROOT.resolve()).as_posix()
            scanned += 1
            all_findings.extend(scan_source(rel, p.read_text(encoding="utf-8", errors="replace")))

    blocking = [f for f in all_findings if f.blocking]
    waived = [f for f in all_findings if f.waived_reason is not None]
    advisory = [f for f in all_findings if not f.blocking and f.waived_reason is None]
    report = {
        "scanned_files": scanned,
        "blocking": [f.to_dict() for f in blocking],
        "advisory": [f.to_dict() for f in advisory],
        "waived": [f.to_dict() for f in waived],
    }
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        tag = "DEBT" if args.inventory else "ERROR"
        for f in waived:
            print(f"WAIVED {f.rule} {f.path}:{f.line} ({f.declaration}): {f.waived_reason}")
        for f in advisory:
            print(f"ADVISORY {f.rule} {f.path}:{f.line} ({f.declaration}): {f.detail}")
        for f in blocking:
            print(f"{tag} {f.rule} {f.path}:{f.line} ({f.declaration}): {f.detail}")
        print(
            f"Anti-false-negative {'inventory' if args.inventory else 'file check'}: "
            f"{scanned} file(s) scanned, {len(blocking)} "
            f"{'legacy debt item(s)' if args.inventory else 'blocking issue(s)'}, "
            f"{len(advisory)} advisory, {len(waived)} waived."
        )

    if args.inventory:
        return 0
    has_fail = bool(blocking) or (args.strict and bool(advisory))
    return 1 if has_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())
