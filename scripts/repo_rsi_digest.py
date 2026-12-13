#!/usr/bin/env python3
"""Deterministic RSI Governance Digest and Issue/PR Auto-Triage engine for lean-cn-law.

Pure Python 3.12 standard library (zero extra dependencies, zero extra secrets).

Two primary modes:
1. Owner 3-minute RSI Governance Digest (default):
   Inspects open PRs/Issues, recent merged PRs (default last 24h), file-hotspot
   churn across PRs, single-article claim/PR spam ratios, and high-priority
   `needs-owner-decision` / `needs-legal-review` queues to output a concise
   Markdown digest (and optional JSON summary).

   Examples:
     python3 scripts/repo_rsi_digest.py --repo lean-cn-law/lean-cn-law --hours 24
     python3 scripts/repo_rsi_digest.py --input-json snapshot.json --output digest.md
     python3 scripts/repo_rsi_digest.py --baseline previous.json --json-out current.json

2. GitHub Event Auto-Triage (`--triage-event` / `--triage-item`):
   Used by `.github/workflows/triage-and-label.yml` with built-in GITHUB_TOKEN.
   Parses YAML Issue Forms and paginated PR changed-file lists to non-destructively
   apply missing `dept:*`, `track:*`, `needs-owner-decision`, and `needs-legal-review`
   labels without ever overwriting manual maintainer edits.
"""

from __future__ import annotations

import argparse
from collections import Counter
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

DEFAULT_REPO = "lean-cn-law/lean-cn-law"
API_BASE = "https://api.github.com"

# 8 canonical PRC legal department labels
DEPT_LABELS: tuple[str, ...] = (
    "dept:constitutional",
    "dept:civil-commercial",
    "dept:administrative",
    "dept:economic",
    "dept:social",
    "dept:ecological",
    "dept:criminal",
    "dept:procedural",
)

# Standardized specialty tracks (#1616)
TRACK_LEAN = "track:lean-engineering"
TRACK_LEGAL = "track:legal-review"
TRACK_CROSS = "track:cross-disciplinary"
TRACK_LABELS: tuple[str, ...] = (TRACK_LEAN, TRACK_LEGAL, TRACK_CROSS)

# High-signal governance / triage labels
LABEL_OWNER_DECISION = "needs-owner-decision"
LABEL_LEGAL_REVIEW = "needs-legal-review"
LABEL_GOOD_FIRST_REVIEW = "good-first-review"

# Constitutional / governance paths that require owner attention
CONSTITUTIONAL_PATHS: frozenset[str] = frozenset(
    {
        "AGENTS.md",
        "GOVERNANCE.md",
        "LICENSE",
        "docs/decisions.md",
        "docs/ROADMAP.md",
        "docs/en/ROADMAP.md",
        ".github/CODEOWNERS",
    }
)

# Known global merge-conflict hotspot files tracked by RSI digest
KNOWN_HOTSPOT_FILES: frozenset[str] = frozenset(
    {
        "CnLaw.lean",
        "CnLaw/AxiomAudit.lean",
        "docs/legal-mapping.md",
        "docs/en/legal-mapping.md",
        "docs/STATUS.md",
        "docs/en/STATUS.md",
        "docs/findings-for-public.md",
        "docs/en/findings-for-public.md",
        "docs/audit-log.md",
        "README.md",
        "README_EN.md",
        "site/index.html",
        "site/en/index.html",
        "site/research/phase-3.html",
        "site/en/research/phase-3.html",
        "site/assets/contributors.json",
    }
)

# YAML Issue Form dropdown values -> dept:* label
ISSUE_DEPT_DROPDOWN_MAP: tuple[tuple[tuple[str, ...], str], ...] = (
    (("宪法与宪法相关法", "constitutional"), "dept:constitutional"),
    (("民法商法", "civil & commercial", "civil-commercial"), "dept:civil-commercial"),
    (("行政法", "administrative"), "dept:administrative"),
    (("经济法", "economic"), "dept:economic"),
    (("社会法", "social"), "dept:social"),
    (("生态环境法", "ecological", "ecology"), "dept:ecological"),
    (("刑法", "criminal"), "dept:criminal"),
    (("诉讼与非诉讼程序法", "procedural"), "dept:procedural"),
)

# Path prefix rules -> dept:* label (excludes Shared/ and cross-department/)
PATH_DEPT_RULES: tuple[tuple[str, str], ...] = (
    ("CnLaw/Semantics/Constitutional/", "dept:constitutional"),
    ("CnLaw/Generated/Constitutional/", "dept:constitutional"),
    ("docs/mapping/constitutional/", "dept:constitutional"),
    ("docs/en/mapping/constitutional/", "dept:constitutional"),
    ("docs/topics/constitutional/", "dept:constitutional"),
    ("docs/en/topics/constitutional/", "dept:constitutional"),
    ("reports/national_300_semantic_audit/01_", "dept:constitutional"),
    ("reports/national_300_semantic_audit/02_", "dept:constitutional"),
    ("CnLaw/Semantics/CivilCommercial/", "dept:civil-commercial"),
    ("CnLaw/Generated/CivilCommercial/", "dept:civil-commercial"),
    ("docs/mapping/civil-commercial/", "dept:civil-commercial"),
    ("docs/en/mapping/civil-commercial/", "dept:civil-commercial"),
    ("docs/topics/civil-commercial/", "dept:civil-commercial"),
    ("docs/en/topics/civil-commercial/", "dept:civil-commercial"),
    ("reports/national_300_semantic_audit/03_", "dept:civil-commercial"),
    ("CnLaw/Semantics/Administrative/", "dept:administrative"),
    ("CnLaw/Generated/Administrative/", "dept:administrative"),
    ("docs/mapping/administrative/", "dept:administrative"),
    ("docs/en/mapping/administrative/", "dept:administrative"),
    ("docs/topics/administrative/", "dept:administrative"),
    ("docs/en/topics/administrative/", "dept:administrative"),
    ("reports/national_300_semantic_audit/04_", "dept:administrative"),
    ("CnLaw/Semantics/Economic/", "dept:economic"),
    ("CnLaw/Generated/Economic/", "dept:economic"),
    ("docs/mapping/economic/", "dept:economic"),
    ("docs/en/mapping/economic/", "dept:economic"),
    ("docs/topics/economic/", "dept:economic"),
    ("docs/en/topics/economic/", "dept:economic"),
    ("reports/national_300_semantic_audit/05_", "dept:economic"),
    ("CnLaw/Semantics/Social/", "dept:social"),
    ("CnLaw/Generated/Social/", "dept:social"),
    ("docs/mapping/social/", "dept:social"),
    ("docs/en/mapping/social/", "dept:social"),
    ("docs/topics/social/", "dept:social"),
    ("docs/en/topics/social/", "dept:social"),
    ("reports/national_300_semantic_audit/06_", "dept:social"),
    ("CnLaw/Semantics/Ecology/", "dept:ecological"),
    ("CnLaw/Semantics/Ecological/", "dept:ecological"),
    ("CnLaw/Generated/Ecology/", "dept:ecological"),
    ("docs/mapping/ecology/", "dept:ecological"),
    ("docs/en/mapping/ecology/", "dept:ecological"),
    ("docs/mapping/ecological/", "dept:ecological"),
    ("docs/en/mapping/ecological/", "dept:ecological"),
    ("docs/topics/ecology/", "dept:ecological"),
    ("docs/en/topics/ecology/", "dept:ecological"),
    ("reports/national_300_semantic_audit/07_", "dept:ecological"),
    ("CnLaw/Semantics/Criminal/", "dept:criminal"),
    ("CnLaw/Generated/Criminal/", "dept:criminal"),
    ("docs/mapping/criminal/", "dept:criminal"),
    ("docs/en/mapping/criminal/", "dept:criminal"),
    ("docs/topics/criminal/", "dept:criminal"),
    ("docs/en/topics/criminal/", "dept:criminal"),
    ("reports/national_300_semantic_audit/08_", "dept:criminal"),
    ("CnLaw/Semantics/Procedural/", "dept:procedural"),
    ("CnLaw/Generated/Procedural/", "dept:procedural"),
    ("docs/mapping/procedural/", "dept:procedural"),
    ("docs/en/mapping/procedural/", "dept:procedural"),
    ("docs/topics/procedural/", "dept:procedural"),
    ("docs/en/topics/procedural/", "dept:procedural"),
    ("reports/national_300_semantic_audit/09_", "dept:procedural"),
)

# High-signal doctrinal paths requiring substantive legal review (#1463 precision guard:
# explicitly excludes docs/findings-for-public.md which ~90% of routine PRs touch).
HIGH_SIGNAL_LEGAL_PREFIXES: tuple[str, ...] = (
    "CnLaw/Findings/",
    "results/by-family/",
    "reports/national_300_semantic_audit/",
    "reports/expert_review_packets/",
)
HIGH_SIGNAL_LEGAL_EXACT: frozenset[str] = frozenset(
    {
        "docs/amendment-proposals.md",
        "docs/en/amendment-proposals.md",
        "results/faults.csv",
        "results/faults.json",
        "results/summary.json",
        "results/summary.md",
    }
)

# Safe statute-keyword hints for legal_review.yml target lines (with false-positive guards)
STATUTE_KEYWORD_DEPT_HINTS: tuple[tuple[re.Pattern[str], str], ...] = (
    (re.compile(r"宪法|立法法|组织法|选举法|香港基本法|澳门基本法|国家安全法"), "dept:constitutional"),
    (re.compile(r"民法典|公司法|破产法|合同编|物权编|婚姻家庭编|继承编|侵权责任编|证券法|票据法|保险法|海商法|信托法|合伙企业法|著作权法|专利法|商标法"), "dept:civil-commercial"),
    (re.compile(r"行政处罚法|行政许可法|行政强制法|行政复议法|公务员法|治安管理处罚法|国家赔偿法|政府信息公开"), "dept:administrative"),
    (re.compile(r"个人所得税法|企业所得税法|增值税法|税收征收管理法|反垄断法|反不正当竞争法|消费者权益保护法|价格法|预算法|商业银行法|中国人民银行法|招标投标法"), "dept:economic"),
    (re.compile(r"劳动法|劳动合同法|社会保险法|工会法|安全生产法|职业病防治法|未成年人保护法|妇女权益保障法|老年人权益保障法|无障碍环境建设法"), "dept:social"),
    (re.compile(r"环境保护法|水污染防治法|大气污染防治法|固体废物污染环境防治法|噪声污染防治法|土壤污染防治法|长江保护法|黄河保护法|森林法|草原法|野生动物保护法|生态环境法典"), "dept:ecological"),
    (re.compile(r"《(?:中华人民共和国)?刑法》|刑法(?:第|修正案)|死刑|缓刑|假释|追诉时效|量刑"), "dept:criminal"),
    (re.compile(r"民事诉讼法|刑事诉讼法|行政诉讼法|仲裁法(?<!调解仲裁法)|公证法|人民调解法|律师法|法律援助法|民事强制执行"), "dept:procedural"),
)

_FORM_HEADING_RE = re.compile(r"^###\s+(.+?)\s*$", re.MULTILINE)
_SINGLE_ARTICLE_CLAIM_RE = re.compile(
    r"(?:认领|claim|formalize).{0,24}第\s*[一二三四五六七八九十百千万0-9]+\s*条"
    r"|^\[?(?:认领|Claim)\]?\s*《?[^》\n]{1,30}》?\s*第\s*[一二三四五六七八九十百千万0-9]+\s*条",
    re.IGNORECASE,
)
_BATCH_SCOPE_RE = re.compile(
    r"整部|全章|全编|合批|批量|专题|stacked|batch|chapter|系列|多条|第\s*\d+\s*[-–—~至到]\s*\d+\s*条|M3\.\d",
    re.IGNORECASE,
)
_SINGLE_ARTICLE_PR_TITLE_RE = re.compile(
    r"第\s*[一二三四五六七八九十百千万0-9]+\s*条(?![-–—~至到、,，及和与])"
    r"|\bArt(?:icle)?\.?\s*\d+\b(?!\s*[-–—~])",
    re.IGNORECASE,
)
_DEFECT_OR_INFRA_TITLE_RE = re.compile(
    r"defect|fault|bug|fix|漏洞|缺陷|冲突|断崖|倒挂|kernel|ci|workflow|script|docs|site|audit|z3|norm|refactor|chore",
    re.IGNORECASE,
)
_OWNER_DECISION_RE = re.compile(
    r"\b(?:AGENTS\.md|GOVERNANCE\.md|CODEOWNERS|docs/decisions\.md|docs/(?:en/)?ROADMAP\.md|LICENSE)\b"
    r"|needs-owner-decision|owner\s*决策|维护者决策|宪法性|治理架构决策|\[决策\]",
    re.IGNORECASE,
)
_WECHAT_QR_RE = re.compile(r"微信群二维码|WeChat\s*QR", re.IGNORECASE)
_LINK_NEXT_RE = re.compile(r'<([^>]+)>;\s*rel="next"')


def parse_issue_form_sections(body: str) -> dict[str, str]:
    """Parse GitHub YAML Issue Form markdown body into {heading: content}."""
    if not body:
        return {}
    normalized = body.replace("\r\n", "\n")
    matches = list(_FORM_HEADING_RE.finditer(normalized))
    sections: dict[str, str] = {}
    for idx, match in enumerate(matches):
        heading = match.group(1).strip()
        start = match.end()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(normalized)
        value = normalized[start:end].strip()
        if value == "_No response_":
            value = ""
        sections[heading] = value
    return sections


def _normalize_repo_path(path: str) -> str:
    """Normalize repo-relative paths without stripping leading dot-directories (e.g. `.github/`)."""
    norm = path.replace("\\", "/")
    while norm.startswith("./") or norm.startswith("/"):
        if norm.startswith("./"):
            norm = norm[2:]
        else:
            norm = norm[1:]
    return norm


def _is_cross_dept_dropdown(value: str) -> bool:
    if not value:
        return False
    low = value.lower().strip()
    return "跨部门" in value or "cross-department" in low or "跨省市" in value or "m3.6" in low


def _match_department_from_dropdown(value: str) -> str | None:
    if not value or _is_cross_dept_dropdown(value):
        return None
    low = value.lower().strip()
    for tokens, label in ISSUE_DEPT_DROPDOWN_MAP:
        if any(tok in value or tok in low for tok in tokens):
            return label
    return None


def infer_departments_from_paths(paths: list[str]) -> list[str]:
    """Deterministically infer unique sorted `dept:*` labels from repo-relative paths."""
    found: set[str] = set()
    for raw in paths:
        norm = _normalize_repo_path(raw)
        if norm.startswith("CnLaw/Semantics/Shared/") or norm.startswith("docs/mapping/cross-department/"):
            continue
        for prefix, label in PATH_DEPT_RULES:
            if norm.startswith(prefix):
                found.add(label)
                break
    return sorted(found)


def infer_department_from_text(text: str) -> list[str]:
    """Infer department label(s) from embedded paths or guarded statute names."""
    if not text:
        return []
    # 1. Explicit repo paths inside text have highest precision
    path_hits: set[str] = set()
    for prefix, label in PATH_DEPT_RULES:
        if prefix in text:
            path_hits.add(label)
    if path_hits:
        return sorted(path_hits)

    # 2. Guarded statute keywords (specifically avoids matching generic "行政法规" as 行政法)
    keyword_hits: set[str] = set()
    for pattern, label in STATUTE_KEYWORD_DEPT_HINTS:
        if pattern.search(text):
            keyword_hits.add(label)
    return sorted(keyword_hits)


def classify_issue(
    title: str,
    body: str,
    existing_labels: list[str] | set[str],
) -> list[str]:
    """Compute missing triage labels to ADD to an Issue (non-destructive)."""
    existing = set(existing_labels)
    if _WECHAT_QR_RE.search(title or ""):
        return []

    to_add: set[str] = set()
    sections = parse_issue_form_sections(body or "")

    # 1. Department (`dept:*`) — only add when issue does not already carry a manual dept:* label
    has_dept = any(lbl.startswith("dept:") for lbl in existing)
    if not has_dept:
        dept_field = ""
        for heading, val in sections.items():
            if "所属法律部门" in heading or "Legal Department" in heading:
                dept_field = val
                break
        matched_dept = _match_department_from_dropdown(dept_field)
        if matched_dept:
            to_add.add(matched_dept)
        elif not _is_cross_dept_dropdown(dept_field):
            # Check target path field (legal_review.yml) or title/citation
            target_text = ""
            for heading, val in sections.items():
                if "涉及的文件路径" in heading or "Target File" in heading or "涉及的官方成文法" in heading:
                    target_text += "\n" + val
            inferred = infer_department_from_text(target_text or f"{title}\n{body}")
            if len(inferred) == 1:
                to_add.add(inferred[0])

    # 2. Specialty Track (`track:*`) — only add if no track:* label is already present
    has_track = any(lbl in TRACK_LABELS for lbl in existing)
    if not has_track:
        if "architecture" in existing or "bug" in existing or (title or "").startswith("[技术故障]"):
            to_add.add(TRACK_LEAN)
        elif "legal-review" in existing or (title or "").startswith("[法学复核]"):
            to_add.add(TRACK_LEGAL)
        elif (
            "defect-lead" in existing
            or "statute-track" in existing
            or (title or "").startswith("[漏洞线索]")
            or (title or "").startswith("[专题赛道]")
        ):
            to_add.add(TRACK_CROSS)
        else:
            combined = f"{title}\n{body}"
            has_lean_kw = bool(
                re.search(r"\b(?:lean\s*4?|lake|z3|ci|workflow|parser|kernel|axiom|script)\b|内核|编译器|流水线|工作流", combined, re.IGNORECASE)
            )
            has_legal_kw = bool(
                re.search(r"法学复核|条文定性|司法解释|指导性案例|实务意见|法理|修法建议|漏洞线索|成文法", combined)
            )
            if has_lean_kw and has_legal_kw:
                to_add.add(TRACK_CROSS)
            elif has_lean_kw:
                to_add.add(TRACK_LEAN)
            elif has_legal_kw:
                to_add.add(TRACK_LEGAL)

    # 3. High-signal escalation labels
    if "legal-review" in existing or "defect-lead" in existing:
        if LABEL_LEGAL_REVIEW not in existing:
            to_add.add(LABEL_LEGAL_REVIEW)
    if _OWNER_DECISION_RE.search(f"{title}\n{body}"):
        if LABEL_OWNER_DECISION not in existing:
            to_add.add(LABEL_OWNER_DECISION)

    return sorted(to_add - existing)


def classify_pr(
    changed_files: list[str],
    existing_labels: list[str] | set[str],
    *,
    head_ref: str = "",
) -> list[str]:
    """Compute missing triage labels to ADD to a Pull Request from its changed files."""
    existing = set(existing_labels)
    if head_ref.startswith("bot/"):
        return []

    norm_files = [_normalize_repo_path(f) for f in changed_files if f]
    if not norm_files:
        return []

    to_add: set[str] = set()

    # 1. Department labels (`dept:*`): add only when PR has no manual dept:* and touches 1..3 depts
    has_dept = any(lbl.startswith("dept:") for lbl in existing)
    if not has_dept:
        depts = infer_departments_from_paths(norm_files)
        if 1 <= len(depts) <= 3:
            to_add.update(depts)

    # 2. Track label (`track:*`): add only when PR has no existing track:* label
    has_track = any(lbl in TRACK_LABELS for lbl in existing)
    if not has_track:
        touches_semantics_or_findings = any(
            (f.startswith("CnLaw/Semantics/") and not f.startswith("CnLaw/Semantics/Shared/"))
            or f.startswith("CnLaw/Findings/")
            or f.startswith("CnLawNational/")
            or f.startswith("corpus/")
            for f in norm_files
        )
        touches_engineering = any(
            f.startswith("CnLaw/Kernel/")
            or f.startswith("CnLaw/Semantics/Shared/")
            or f.startswith("CnLaw/Generated/")
            or f.startswith("CnLaw/Examples/")
            or f.startswith("scripts/")
            or f.startswith(".github/")
            or f.startswith("site/")
            or f in {"lakefile.toml", "lean-toolchain", "lake-manifest.json", "Main.lean", "CnLaw.lean"}
            or f.endswith(".lean")
            for f in norm_files
        )
        touches_legal_docs = any(
            f.startswith("reports/")
            or f.startswith("docs/mapping/")
            or f.startswith("docs/en/mapping/")
            or f.startswith("docs/topics/")
            or f.startswith("docs/en/topics/")
            or f in {
                "docs/amendment-proposals.md",
                "docs/en/amendment-proposals.md",
                "docs/findings-for-public.md",
                "docs/en/findings-for-public.md",
                "docs/legal-mapping.md",
                "docs/en/legal-mapping.md",
            }
            for f in norm_files
        )

        if touches_semantics_or_findings or (touches_engineering and touches_legal_docs):
            to_add.add(TRACK_CROSS)
        elif touches_engineering:
            to_add.add(TRACK_LEAN)
        elif touches_legal_docs or any(f.startswith("docs/") for f in norm_files):
            to_add.add(TRACK_LEGAL)

    # 3. High-signal governance / legal-review escalation labels
    if any(f in CONSTITUTIONAL_PATHS for f in norm_files):
        to_add.add(LABEL_OWNER_DECISION)

    if any(
        f in HIGH_SIGNAL_LEGAL_EXACT
        or any(f.startswith(prefix) for prefix in HIGH_SIGNAL_LEGAL_PREFIXES)
        for f in norm_files
    ):
        to_add.add(LABEL_LEGAL_REVIEW)

    return sorted(to_add - existing)


# ---------------------------------------------------------------------------
# RSI Governance Digest Analysis & Rendering
# ---------------------------------------------------------------------------


def is_single_article_claim_issue(issue: dict[str, Any]) -> bool:
    """Detect legacy or newly opened single-article claim placeholder issues."""
    labels = {
        lbl["name"] if isinstance(lbl, dict) else str(lbl)
        for lbl in issue.get("labels", [])
    }
    if "claim-legacy" in labels:
        return True
    if labels & {"legal-review", "defect-lead", "architecture", "statute-track", "bug"}:
        return False
    title = str(issue.get("title", ""))
    if _BATCH_SCOPE_RE.search(title):
        return False
    return bool(_SINGLE_ARTICLE_CLAIM_RE.search(title))


def is_single_article_pr(pr: dict[str, Any]) -> bool:
    """Detect narrow single-article routine PRs (excluding defect proofs and infra fixes)."""
    title = str(pr.get("title", ""))
    if _BATCH_SCOPE_RE.search(title) or _DEFECT_OR_INFRA_TITLE_RE.search(title):
        return False
    files = pr.get("files", [])
    semantic_lean = [
        f for f in files
        if f.startswith("CnLaw/Semantics/") and not f.startswith("CnLaw/Semantics/Shared/") and f.endswith(".lean")
    ]
    if semantic_lean and len(semantic_lean) == 1 and _SINGLE_ARTICLE_PR_TITLE_RE.search(title):
        return True
    return bool(_SINGLE_ARTICLE_PR_TITLE_RE.search(title) and not files)


def _extract_label_names(item: dict[str, Any]) -> list[str]:
    out: list[str] = []
    for lbl in item.get("labels", []):
        if isinstance(lbl, dict) and "name" in lbl:
            out.append(str(lbl["name"]))
        elif isinstance(lbl, str):
            out.append(lbl)
    return out


def _parse_iso_dt(value: str | None) -> datetime | None:
    if not isinstance(value, str) or not value:
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None


@dataclass
class RSIMetrics:
    repo: str
    generated_at: str
    window_hours: int
    open_prs_total: int = 0
    open_prs_ready: int = 0
    open_prs_draft: int = 0
    open_prs_unlabeled: int = 0
    open_prs_conflicting: int = 0
    open_issues_total: int = 0
    merged_prs_window: int = 0
    merged_pr_authors: list[str] = field(default_factory=list)
    issue_label_counts: dict[str, int] = field(default_factory=dict)
    pr_label_counts: dict[str, int] = field(default_factory=dict)
    top_hotspots: list[tuple[str, int, bool]] = field(default_factory=list)
    known_hotspot_hits: int = 0
    single_article_issue_count: int = 0
    single_article_issue_ratio: float = 0.0
    single_article_pr_count: int = 0
    single_article_pr_ratio: float = 0.0
    owner_decision_items: list[dict[str, Any]] = field(default_factory=list)
    legal_review_items: list[dict[str, Any]] = field(default_factory=list)
    review_queue: dict[str, list[int]] = field(default_factory=dict)
    open_prs_mergeability_unknown: int = 0
    recommendations: list[str] = field(default_factory=list)
    queue_changes: dict[str, Any] = field(default_factory=dict)


def _validate_open_items(prs: Any, issues: Any) -> None:
    """Validate queue evidence before any bool/int coercion or label filtering."""
    seen: set[int] = set()
    for kind, rows in (("PR", prs), ("Issue", issues)):
        if not isinstance(rows, list):
            raise ValueError("expected open_prs and open_issues lists")
        for row in rows:
            number = row.get("number") if isinstance(row, dict) else None
            if type(number) is not int or number <= 0 or number in seen:
                raise ValueError("expected unique positive numbers across open PRs and Issues")
            seen.add(number)
            if "isDraft" in row or (kind == "PR" and type(row.get("draft")) is not bool):
                raise ValueError(f"expected a boolean draft field on PRs only (#{number})")
            if kind == "Issue" and ("draft" in row or "pull_request" in row):
                raise ValueError(f"unexpected PR fields on Issue #{number}")
            labels = row.get("labels")
            if not isinstance(labels, list):
                raise ValueError(f"expected a labels list on #{number}")
            for label in labels:
                name = label.get("name") if isinstance(label, dict) else label
                if not isinstance(name, str) or not name.strip():
                    raise ValueError(f"invalid label on #{number}")


def _queue_ids(data: dict[str, Any]) -> dict[str, set[int]]:
    """Issues and PRs share one number space within a GitHub repository."""
    def checked(numbers: list[int]) -> set[int]:
        if any(type(n) is not int or n <= 0 for n in numbers) or len(set(numbers)) != len(numbers):
            raise ValueError("expected unique positive GitHub numbers per queue")
        return set(numbers)

    queues = {}
    for key, field_name in (("owner_decisions", "owner_decision_items"), ("legal_review", "legal_review_items")):
        rows = data.get(field_name)
        if not isinstance(rows, list) or not all(isinstance(row, dict) for row in rows):
            raise ValueError(f"expected {field_name} from --json-out")
        queues[key] = checked([row.get("number") for row in rows])

    # Older digests have only Ready/Draft counts. Never infer membership from counts.
    if "review_queue" in data:
        stages = data["review_queue"]
        if not isinstance(stages, dict) or not all(isinstance(ids, list) for ids in stages.values()):
            raise ValueError("invalid review_queue")
        ready = checked([n for stage, ids in stages.items() if stage != "Draft" for n in ids])
        drafts = checked(stages.get("Draft", []))
        if ready & drafts or len(ready) != data.get("open_prs_ready") or len(drafts) != data.get("open_prs_draft"):
            raise ValueError("inconsistent Ready or Draft PR identifiers")
        queues["ready_prs"] = ready
    return queues


def compare_queues(metrics: RSIMetrics, previous: dict[str, Any]) -> dict[str, Any]:
    """Compare membership at two instants, independently of merge lookback windows."""
    if not isinstance(previous, dict) or previous.get("repo") != metrics.repo:
        raise ValueError("expected --json-out for the same repository")
    stamp = previous.get("generated_at")
    before = _parse_iso_dt(stamp)
    after = _parse_iso_dt(metrics.generated_at)
    if before is None or before.tzinfo is None or after is None or after.tzinfo is None or before >= after:
        raise ValueError("expected an earlier --json-out timestamp with timezone")
    if type(previous.get("window_hours")) is not int:
        raise ValueError("expected window_hours from --json-out")
    current = _queue_ids(vars(metrics))
    queues = {}
    for name, old in _queue_ids(previous).items():
        new = current[name]
        queues[name] = {"entered": sorted(new - old), "both": sorted(old & new), "left": sorted(old - new)}
    return {"generated_at": stamp, "window_hours": previous["window_hours"], "queues": queues}


def review_stage(pr: dict[str, Any]) -> str:
    """Suggest the next check only. Never authorize a merge."""
    if pr.get("draft"):
        return "Draft"
    state = str(pr.get("mergeable")).upper()
    if state in {"CONFLICTING", "FALSE"}:
        return "Conflict after approval" if pr.get("approval_seen") else "Conflict"
    if state not in {"MERGEABLE", "TRUE"}:
        return "Merge state unknown"
    if pr.get("changes_requested"):
        return "Changes requested"
    if pr.get("checks") != "SUCCESS":
        return "Check CI"
    labels = _extract_label_names(pr)
    if LABEL_OWNER_DECISION in labels:
        return "Owner decision"
    if LABEL_LEGAL_REVIEW in labels or "legal-review" in labels:
        return "Legal review"
    if pr.get("approved_head"):
        return "Recheck before merge"
    if pr.get("approval_seen"):
        return "Re-review updated head"
    return "Independent review"


def compute_rsi_metrics(
    snapshot: dict[str, Any],
    *,
    now: datetime | None = None,
    window_hours: int = 24,
) -> RSIMetrics:
    """Compute deterministic RSI governance metrics from a repo snapshot dict."""
    ref_now = now or _parse_iso_dt(snapshot.get("generated_at")) or datetime.now(timezone.utc)
    if ref_now.tzinfo is not None:
        ref_now = ref_now.astimezone(timezone.utc)
    ref_now = ref_now.replace(microsecond=0)
    cutoff = ref_now - timedelta(hours=window_hours)

    open_prs: list[dict[str, Any]] = list(snapshot.get("open_prs", []))
    open_issues: list[dict[str, Any]] = list(snapshot.get("open_issues", []))
    merged_prs_all: list[dict[str, Any]] = list(snapshot.get("merged_prs", []))

    merged_recent = []
    for pr in merged_prs_all:
        merged_dt = _parse_iso_dt(pr.get("merged_at"))
        if merged_dt is None or cutoff <= merged_dt <= ref_now:
            merged_recent.append(pr)

    issue_label_counter: Counter[str] = Counter()
    pr_label_counter: Counter[str] = Counter()
    hotspot_counter: Counter[str] = Counter()

    owner_items: list[dict[str, Any]] = []
    legal_items: list[dict[str, Any]] = []

    single_issue_count = 0
    for issue in open_issues:
        labels = _extract_label_names(issue)
        for lbl in labels:
            issue_label_counter[lbl] += 1
        if is_single_article_claim_issue(issue):
            single_issue_count += 1
        if LABEL_OWNER_DECISION in labels:
            owner_items.append({"kind": "Issue", **issue})
        if LABEL_LEGAL_REVIEW in labels or "legal-review" in labels:
            legal_items.append({"kind": "Issue", **issue})

    ready_count = 0
    draft_count = 0
    unlabeled_prs = 0
    conflicting_prs = 0
    queue: dict[str, list[int]] = {}
    unknown = 0
    single_pr_count = 0

    for pr in open_prs:
        is_draft = bool(pr.get("draft", False))
        if is_draft:
            draft_count += 1
        else:
            ready_count += 1
        labels = _extract_label_names(pr)
        if not labels:
            unlabeled_prs += 1
        for lbl in labels:
            pr_label_counter[lbl] += 1
        mergeable = str(pr.get("mergeable", "")).upper()
        if mergeable in {"CONFLICTING", "FALSE"}:
            conflicting_prs += 1
        if mergeable not in {"CONFLICTING", "FALSE", "MERGEABLE", "TRUE"}:
            unknown += 1
        if "number" in pr:
            queue.setdefault(review_stage(pr), []).append(int(pr["number"]))
        if is_single_article_pr(pr):
            single_pr_count += 1
        for fpath in pr.get("files", []):
            hotspot_counter[fpath] += 1
        if LABEL_OWNER_DECISION in labels:
            owner_items.append({"kind": "PR", **pr})
        if LABEL_LEGAL_REVIEW in labels or "legal-review" in labels:
            legal_items.append({"kind": "PR", **pr})

    for pr in merged_recent:
        for fpath in pr.get("files", []):
            hotspot_counter[fpath] += 1

    top_hotspots = [
        (path, count, path in KNOWN_HOTSPOT_FILES)
        for path, count in hotspot_counter.most_common(10)
    ]
    known_hits = sum(count for path, count in hotspot_counter.items() if path in KNOWN_HOTSPOT_FILES)

    merged_authors = sorted(
        {
            str(pr.get("author") or (pr.get("user") or {}).get("login") or "unknown")
            for pr in merged_recent
        }
    )

    issue_ratio = (single_issue_count / len(open_issues)) if open_issues else 0.0
    pr_ratio = (single_pr_count / len(open_prs)) if open_prs else 0.0

    recs: list[str] = []
    if owner_items:
        recs.append(
            f"{len(owner_items)} item(s) carry `{LABEL_OWNER_DECISION}`: review constitutional/governance decisions first."
        )
    if known_hits >= 3:
        recs.append(
            f"Global hotspot churn detected ({known_hits} touches across known hotspot files): verify `--check-topic` isolation and guide PRs to sharded paths."
        )
    if issue_ratio >= 0.20 and single_issue_count >= 3:
        recs.append(
            f"Single-article claim issues represent {issue_ratio:.0%} ({single_issue_count}/{len(open_issues)}) of open Issues: migrate placeholders to Org Project #1."
        )
    if pr_ratio >= 0.25 and single_pr_count >= 3:
        recs.append(
            f"Single-article routine PR ratio is {pr_ratio:.0%} ({single_pr_count}/{len(open_prs)}): encourage chapter/statute batching or Stacked PRs."
        )
    if open_prs and (unlabeled_prs / len(open_prs)) >= 0.30:
        recs.append(
            f"{unlabeled_prs}/{len(open_prs)} open PRs lack labels: verify `triage-and-label.yml` and backfill legacy PRs."
        )
    if conflicting_prs >= 5:
        recs.append(
            f"{conflicting_prs} open PRs report merge conflicts: notify authors to rebase onto latest `main`."
        )
    if unknown:
        recs.append(f"Mergeability unknown for {unknown} open PRs: the reported conflict count is incomplete.")
    if not recs:
        recs.append("Repository flow looks healthy: zero hotspot storms, low spam ratio, and no blocking owner decisions.")

    owner_items.sort(key=lambda x: int(x.get("number", 0)))
    legal_items.sort(key=lambda x: int(x.get("number", 0)))

    return RSIMetrics(
        repo=str(snapshot.get("repo", DEFAULT_REPO)),
        generated_at=ref_now.strftime("%Y-%m-%dT%H:%M:%SZ"),
        window_hours=window_hours,
        open_prs_total=len(open_prs),
        open_prs_ready=ready_count,
        open_prs_draft=draft_count,
        open_prs_unlabeled=unlabeled_prs,
        open_prs_conflicting=conflicting_prs,
        review_queue=queue,
        open_prs_mergeability_unknown=unknown,
        open_issues_total=len(open_issues),
        merged_prs_window=len(merged_recent),
        merged_pr_authors=merged_authors,
        issue_label_counts=dict(sorted(issue_label_counter.items())),
        pr_label_counts=dict(sorted(pr_label_counter.items())),
        top_hotspots=top_hotspots,
        known_hotspot_hits=known_hits,
        single_article_issue_count=single_issue_count,
        single_article_issue_ratio=issue_ratio,
        single_article_pr_count=single_pr_count,
        single_article_pr_ratio=pr_ratio,
        owner_decision_items=owner_items,
        legal_review_items=legal_items,
        recommendations=recs,
    )


def render_rsi_markdown(metrics: RSIMetrics) -> str:
    """Render a crisp 3-minute Owner RSI Governance Digest in Markdown."""
    lines: list[str] = [
        f"# Lean CN Law — Owner RSI Governance Digest (`{metrics.repo}`)",
        "",
        f"- **Generated (UTC)**: `{metrics.generated_at}` | **Merge Window**: last `{metrics.window_hours}h`",
        "",
        "## 1. Flow Snapshot",
        "",
        "| Metric | Count | Signal |",
        "| --- | ---: | --- |",
        f"| Open PRs (Ready / Draft) | {metrics.open_prs_total} ({metrics.open_prs_ready} / {metrics.open_prs_draft}) | Conflicting: {metrics.open_prs_conflicting}, Mergeability unknown: {metrics.open_prs_mergeability_unknown}, Unlabeled: {metrics.open_prs_unlabeled} |",
        f"| Open Issues | {metrics.open_issues_total} | Single-article claim ratio: {metrics.single_article_issue_ratio:.1%} ({metrics.single_article_issue_count}/{metrics.open_issues_total}) |",
        f"| Merged PRs ({metrics.window_hours}h) | {metrics.merged_prs_window} | Unique authors: {len(metrics.merged_pr_authors)} |",
        f"| Single-Article PR Ratio | {metrics.single_article_pr_count}/{metrics.open_prs_total} | {metrics.single_article_pr_ratio:.1%} |",
        f"| Known Hotspot Touches | {metrics.known_hotspot_hits} | Sampled files across open + {metrics.window_hours}h merged PRs |",
        "",
        f"## 2. Priority Owner Decisions (`{LABEL_OWNER_DECISION}`: {len(metrics.owner_decision_items)})",
        "",
    ]

    if metrics.owner_decision_items:
        for item in metrics.owner_decision_items[:15]:
            num = item.get("number", "?")
            kind = item.get("kind", "Item")
            title = item.get("title", "")
            author = item.get("author") or (item.get("user") or {}).get("login") or "unknown"
            url = item.get("url", item.get("html_url", ""))
            ref = f"[{kind} #{num}]({url})" if url else f"{kind} #{num}"
            lines.append(f"- {ref} — {title} (`@{author}`)")
    else:
        lines.append("- None open right now.")

    lines.extend(
        [
            "",
            f"## 3. High-Priority Legal Review Queue (`{LABEL_LEGAL_REVIEW}` / `legal-review`: {len(metrics.legal_review_items)})",
            "",
        ]
    )
    if metrics.legal_review_items:
        for item in metrics.legal_review_items[:15]:
            num = item.get("number", "?")
            kind = item.get("kind", "Item")
            title = item.get("title", "")
            author = item.get("author") or (item.get("user") or {}).get("login") or "unknown"
            url = item.get("url", item.get("html_url", ""))
            ref = f"[{kind} #{num}]({url})" if url else f"{kind} #{num}"
            lines.append(f"- {ref} — {title} (`@{author}`)")
    else:
        lines.append("- None open right now.")

    lines.extend(["", "## 4. Top Modified File Hotspots", ""])
    if metrics.top_hotspots:
        lines.append("| File Path | PR Touches | Known Global Hotspot |")
        lines.append("| --- | ---: | :---: |")
        for path, count, is_known in metrics.top_hotspots:
            flag = "YES" if is_known else "no"
            lines.append(f"| `{path}` | {count} | {flag} |")
    else:
        lines.append("- No PR file diffs recorded in snapshot.")

    lines.extend(["", "## 5. Structural RSI Recommendations", ""])
    for rec in metrics.recommendations:
        lines.append(f"- {rec}")

    lines.append("")
    lines.extend(["## Review queue", "", "Refresh CI, threads and head SHA before merging.", ""])
    for stage, numbers in sorted(metrics.review_queue.items()):
        links = [f"[#{n}](https://github.com/{metrics.repo}/pull/{n})" for n in sorted(numbers)]
        lines.append(f"- **{stage} ({len(numbers)})** " + ", ".join(links))
    if changes := metrics.queue_changes:
        lines.extend([
            "", f"## Queue changes since `{changes['generated_at']}`", "",
            "Two observations only. Items in both may have progressed. Leaving a queue does not prove resolution.",
            "Ready covers all non-draft PRs. Label queues include Issues and PRs, including standing review threads.",
        ])
        if changes["window_hours"] != metrics.window_hours:
            lines.append(f"Merge windows differ ({changes['window_hours']}h vs {metrics.window_hours}h). Throughput is excluded.")
        if "ready_prs" not in changes["queues"]:
            lines.append("Ready PR comparison unavailable. The baseline lacks review queue identifiers.")
        lines.extend(["", "| Queue | Entered | In both | Left |", "| --- | --- | --- | --- |"])
        names = {"owner_decisions": "Owner decisions", "legal_review": "Legal review", "ready_prs": "Ready PRs"}
        for name, delta in changes["queues"].items():
            cells = [names[name]]
            path = "pull" if name == "ready_prs" else "issues"
            for key in ("entered", "both", "left"):
                ids = delta[key]
                links = [f"[#{n}](https://github.com/{metrics.repo}/{path}/{n})" for n in ids[:5]]
                if len(ids) > len(links):
                    links.append("…")
                cells.append(f"{len(ids)} {', '.join(links)}".rstrip())
            lines.append("| " + " | ".join(cells) + " |")
    lines.append("")
    return "\n".join(lines)


# ---------------------------------------------------------------------------
# GitHub REST API Helpers (pure urllib, zero external dependencies)
# ---------------------------------------------------------------------------


def _resolve_github_token() -> str:
    for env_key in ("GITHUB_TOKEN", "GH_TOKEN"):
        val = os.environ.get(env_key, "").strip()
        if val:
            return val
    try:
        proc = subprocess.run(
            ["gh", "auth", "token"],
            check=False,
            capture_output=True,
            text=True,
            timeout=10,
        )
        if proc.returncode == 0 and proc.stdout.strip():
            return proc.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        pass
    return ""


def _gh_request(
    method: str,
    url: str,
    token: str,
    payload: dict[str, Any] | None = None,
) -> tuple[Any, dict[str, str]]:
    headers = {
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "lean-cn-law-rsi-triage",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    data = None
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json; charset=utf-8"

    req = Request(url, data=data, headers=headers, method=method)
    try:
        with urlopen(req, timeout=30) as resp:
            raw = resp.read().decode("utf-8")
            resp_headers = {k.lower(): v for k, v in resp.headers.items()}
            return (json.loads(raw) if raw else None), resp_headers
    except HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"GitHub API {method} {url} failed ({exc.code}): {body}") from exc
    except URLError as exc:
        raise RuntimeError(f"GitHub API network error on {url}: {exc}") from exc


def _gh_paginate(url: str, token: str, *, updated_since: datetime | None = None) -> list[Any]:
    items: list[Any] = []
    next_url: str | None = url
    while next_url:
        data, headers = _gh_request("GET", next_url, token)
        if isinstance(data, list):
            items.extend(data)
        else:
            raise ValueError("Expected a list from GitHub pagination")
        # Closed PRs are sorted by updated_at descending. A merge updates the PR.
        if updated_since and data:
            oldest = _parse_iso_dt(data[-1].get("updated_at"))
            if oldest and oldest < updated_since:
                break
        link_header = headers.get("link", "")
        match = _LINK_NEXT_RE.search(link_header)
        next_url = match.group(1) if match else None
    return items


def fetch_pr_files(repo: str, number: int, token: str) -> list[str]:
    url = f"{API_BASE}/repos/{repo}/pulls/{number}/files?per_page=100"
    entries = _gh_paginate(url, token)
    return [str(entry["filename"]) for entry in entries if isinstance(entry, dict) and "filename" in entry]


def fetch_repo_labels(repo: str, token: str) -> set[str]:
    url = f"{API_BASE}/repos/{repo}/labels?per_page=100"
    entries = _gh_paginate(url, token)
    return {str(entry["name"]) for entry in entries if isinstance(entry, dict) and "name" in entry}


def apply_labels_to_item(
    repo: str,
    number: int,
    labels: list[str],
    token: str,
    *,
    dry_run: bool = False,
) -> list[str]:
    if not labels:
        return []
    known_labels = fetch_repo_labels(repo, token)
    valid_labels = [lbl for lbl in labels if lbl in known_labels]
    skipped = sorted(set(labels) - set(valid_labels))
    if skipped:
        print(f"Skipping undefined repository labels: {', '.join(skipped)}", file=sys.stderr)
    if not valid_labels:
        return []
    if dry_run:
        print(f"[dry-run] Would add labels to #{number}: {', '.join(valid_labels)}")
        return valid_labels
    url = f"{API_BASE}/repos/{repo}/issues/{number}/labels"
    _gh_request("POST", url, token, {"labels": valid_labels})
    print(f"Added labels to #{number}: {', '.join(valid_labels)}")
    return valid_labels


def run_triage_event(
    event_path: Path,
    event_name: str,
    repo: str,
    token: str,
    *,
    dry_run: bool = False,
) -> list[str]:
    """Execute deterministic triage for a GitHub Actions event payload file."""
    payload = json.loads(event_path.read_text(encoding="utf-8"))
    if event_name == "issues":
        issue = payload.get("issue") or {}
        number = int(issue["number"])
        title = str(issue.get("title", ""))
        body = str(issue.get("body") or "")
        existing = _extract_label_names(issue)
        planned = classify_issue(title, body, existing)
        return apply_labels_to_item(repo, number, planned, token, dry_run=dry_run)

    if event_name in {"workflow_run", "schedule"}:
        # Read only trusted GitHub metadata. No PR checkout, caches or artifacts.
        run = payload.get("workflow_run", {})
        scheduled = event_name == "schedule"
        if not scheduled and (run.get("event") != "pull_request" or not run.get("head_sha")):
            return []
        prs = _gh_paginate(f"{API_BASE}/repos/{repo}/pulls?state=open&per_page=100", token)
        added: list[str] = []
        for pr in prs:
            if pr["draft"]:
                continue
            if scheduled:
                if set(_extract_label_names(pr)) & set(TRACK_LABELS):
                    continue
            elif pr["head"]["sha"] != run["head_sha"]:
                continue
            added.extend(run_triage_item(repo, int(pr["number"]), token, dry_run=dry_run))
        return added

    if event_name == "pull_request":
        pr = payload.get("pull_request") or {}
        number = int(pr["number"])
        existing = _extract_label_names(pr)
        head_ref = str((pr.get("head") or {}).get("ref", ""))
        changed_files = fetch_pr_files(repo, number, token)
        planned = classify_pr(changed_files, existing, head_ref=head_ref)
        return apply_labels_to_item(repo, number, planned, token, dry_run=dry_run)

    print(f"Event {event_name!r} is not handled by triage; no action taken.")
    return []


def run_triage_item(
    repo: str,
    item_number: int,
    token: str,
    *,
    dry_run: bool = False,
) -> list[str]:
    """Classify and optionally label a single existing Issue or PR by number."""
    item, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/issues/{item_number}", token)
    if item.get("state") == "closed" or item.get("draft"):
        return []
    existing = _extract_label_names(item)
    if "pull_request" in item:
        pr_meta, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{item_number}", token)
        if pr_meta.get("draft") or pr_meta.get("state") == "closed":
            return []
        head_ref = str((pr_meta.get("head") or {}).get("ref", ""))
        changed_files = fetch_pr_files(repo, item_number, token)
        planned = classify_pr(changed_files, existing, head_ref=head_ref)
    else:
        planned = classify_issue(str(item.get("title", "")), str(item.get("body") or ""), existing)
    return apply_labels_to_item(repo, item_number, planned, token, dry_run=dry_run)


_OPEN_QUERY = """
query($owner:String!, $name:String!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:40, after:$cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number headRefOid mergeable reviewDecision author { login }
        latestOpinionatedReviews(first:50) {
          pageInfo { hasNextPage }
          nodes { state author { login __typename } commit { oid } }
        }
        commits(last:1) { nodes { commit { statusCheckRollup {
          state contexts(first:50) {
            pageInfo { hasNextPage }
            nodes { ... on CheckRun { name conclusion status } }
          }
        } } } }
      }
    }
  }
}
"""


def _review_metadata(node: dict[str, Any]) -> dict[str, Any]:
    if not node.get("latestOpinionatedReviews") or not node.get("commits"):
        return {"mergeable": node["mergeable"]}
    reviews = node["latestOpinionatedReviews"]
    author = (node.get("author") or {}).get("login")
    opinions = [r for r in reviews["nodes"] if r.get("author")
                and r["author"]["__typename"] == "User" and r["author"]["login"] != author]
    approvals = [r for r in opinions if r["state"] == "APPROVED"]
    commits = node["commits"]["nodes"]
    rollup = (commits[-1]["commit"]["statusCheckRollup"] if commits else None) or {}
    contexts = rollup.get("contexts", {})
    checks = {c["name"] for c in contexts.get("nodes", [])
              if c.get("status") == "COMPLETED" and c.get("conclusion") == "SUCCESS"}
    complete = not contexts.get("pageInfo", {}).get("hasNextPage")
    passed = complete and {"verify", "verify-national"} <= checks and rollup.get("state") == "SUCCESS"
    return {
        "mergeable": node["mergeable"],
        "approval_seen": bool(approvals),
        "approved_head": not reviews["pageInfo"]["hasNextPage"] and any(
            (r.get("commit") or {}).get("oid") == node["headRefOid"] for r in approvals
        ),
        "changes_requested": node["reviewDecision"] == "CHANGES_REQUESTED" or any(
            r["state"] == "CHANGES_REQUESTED" for r in opinions
        ),
        "checks": "SUCCESS" if passed else "RECHECK",
    }


def _fetch_open_pr_mergeability(repo: str, token: str) -> dict[tuple[int, str], dict[str, Any]]:
    """Read known mergeability in batches, keyed by PR number and head SHA."""
    if not token:
        return {}
    owner, name = repo.split("/", 1)
    query = _OPEN_QUERY
    result: dict[tuple[int, str], dict[str, Any]] = {}
    cursor: str | None = None
    seen_cursors: set[str] = set()
    while True:
        try:
            data, _ = _gh_request(
                "POST", f"{API_BASE}/graphql", token,
                {"query": query, "variables": {"owner": owner, "name": name, "cursor": cursor}},
            )
            if not isinstance(data, dict) or data.get("errors"):
                break
            connection = data["data"]["repository"]["pullRequests"]
            nodes = connection["nodes"]
            page_info = connection["pageInfo"]
        except (RuntimeError, OSError, ValueError, KeyError, TypeError):
            # Preserve successful earlier pages; absent entries remain unknown.
            break
        if not isinstance(nodes, list) or not isinstance(page_info, dict):
            break
        for node in nodes:
            if not isinstance(node, dict):
                continue
            number, head, status = node.get("number"), node.get("headRefOid"), node.get("mergeable")
            if type(number) is int and isinstance(head, str) and head and status in ("MERGEABLE", "CONFLICTING", "UNKNOWN"):
                result[(number, head)] = _review_metadata(node)
        if page_info.get("hasNextPage") is not True:
            break
        cursor = page_info.get("endCursor")
        if not isinstance(cursor, str) or not cursor or cursor in seen_cursors:
            break
        seen_cursors.add(cursor)
    return result


def fetch_live_snapshot(
    repo: str,
    token: str,
    *,
    window_hours: int = 24,
    max_pr_file_fetches: int = 40,
    validate_queues: bool = False,
) -> dict[str, Any]:
    """Fetch live open PRs, open Issues, and recently merged PRs from GitHub REST API."""
    now = datetime.now(timezone.utc).replace(microsecond=0)
    cutoff = now - timedelta(hours=window_hours)

    raw_open_prs = _gh_paginate(
        f"{API_BASE}/repos/{repo}/pulls?{urlencode({'state': 'open', 'per_page': 100})}",
        token,
    )
    raw_open_issues_all = _gh_paginate(
        f"{API_BASE}/repos/{repo}/issues?{urlencode({'state': 'open', 'per_page': 100})}",
        token,
    )
    raw_open_issues = [item for item in raw_open_issues_all if "pull_request" not in item]
    if validate_queues:
        _validate_open_items(raw_open_prs, raw_open_issues)

    raw_closed_prs = _gh_paginate(
        f"{API_BASE}/repos/{repo}/pulls?{urlencode({'state': 'closed', 'sort': 'updated', 'direction': 'desc', 'per_page': 100})}",
        token,
        updated_since=cutoff,
    )

    merged_recent: list[dict[str, Any]] = []
    for pr in {p["number"]: p for p in raw_closed_prs}.values():
        merged_dt = _parse_iso_dt(pr.get("merged_at"))
        if merged_dt and cutoff <= merged_dt <= now:
            merged_recent.append(pr)

    metadata = _fetch_open_pr_mergeability(repo, token) if raw_open_prs else {}
    file_fetches = 0
    open_prs_out: list[dict[str, Any]] = []
    for pr in {p["number"]: p for p in raw_open_prs}.values():
        files: list[str] = []
        if file_fetches < max_pr_file_fetches:
            files = fetch_pr_files(repo, int(pr["number"]), token)
            file_fetches += 1
        open_prs_out.append(
            {
                "number": pr["number"],
                "title": pr.get("title", ""),
                "draft": bool(pr.get("draft", False)),
                **metadata.get((pr["number"], (pr.get("head") or {}).get("sha")), {"mergeable": "UNKNOWN"}),
                "author": (pr.get("user") or {}).get("login", "unknown"),
                "url": pr.get("html_url", ""),
                "labels": _extract_label_names(pr),
                "files": files,
            }
        )

    merged_out: list[dict[str, Any]] = []
    for pr in merged_recent:
        files = []
        if file_fetches < max_pr_file_fetches + 20:
            files = fetch_pr_files(repo, int(pr["number"]), token)
            file_fetches += 1
        merged_out.append(
            {
                "number": pr["number"],
                "title": pr.get("title", ""),
                "merged_at": pr.get("merged_at"),
                "author": (pr.get("user") or {}).get("login", "unknown"),
                "url": pr.get("html_url", ""),
                "labels": _extract_label_names(pr),
                "files": files,
            }
        )

    open_issues_out = [
        {
            "number": issue["number"],
            "title": issue.get("title", ""),
            "author": (issue.get("user") or {}).get("login", "unknown"),
            "url": issue.get("html_url", ""),
            "labels": _extract_label_names(issue),
        }
        for issue in raw_open_issues
    ]

    return {
        "repo": repo,
        "generated_at": now.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "open_prs": open_prs_out,
        "open_issues": open_issues_out,
        "merged_prs": merged_out,
    }


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Lean CN Law RSI Governance Digest & Issue/PR Triage CLI"
    )
    parser.add_argument("--repo", default=DEFAULT_REPO, help="Target owner/repo")
    parser.add_argument("--hours", type=int, default=24, help="Lookback window in hours for merged PRs")
    parser.add_argument("--input-json", type=Path, help="Read snapshot JSON offline instead of calling GitHub API")
    parser.add_argument("--output", type=Path, help="Write Markdown digest to path (defaults to stdout)")
    parser.add_argument("--json-out", type=Path, help="Optionally write structured metrics JSON")
    parser.add_argument("--baseline", type=Path, help="Compare queues with an earlier --json-out for the same repository")
    parser.add_argument("--max-pr-file-fetches", type=int, default=40, help="Cap live PR file-list API fetches")
    parser.add_argument("--triage-event", type=Path, help="Run GitHub Actions event triage from GITHUB_EVENT_PATH")
    parser.add_argument("--event-name", default="", help="GitHub Actions event name (issues / workflow_run / schedule)")
    parser.add_argument("--triage-item", type=int, help="Run triage on a single Issue or PR number")
    parser.add_argument("--dry-run", action="store_true", help="Do not mutate GitHub labels")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)

    if args.baseline:
        if args.triage_event is not None or args.triage_item is not None:
            parser.error("--baseline is for digest mode only")
        try:
            for output in (args.output, args.json_out):
                if output and output.exists() and output.samefile(args.baseline):
                    parser.error("write --output and --json-out separately from --baseline")
            previous = json.loads(args.baseline.read_text(encoding="utf-8"))
        except (OSError, ValueError) as error:
            parser.error(f"--baseline: {error}")

    if args.triage_event is not None:
        token = _resolve_github_token()
        event_name = args.event_name or os.environ.get("GITHUB_EVENT_NAME", "")
        run_triage_event(args.triage_event, event_name, args.repo, token, dry_run=args.dry_run)
        return 0

    if args.triage_item is not None:
        token = _resolve_github_token()
        run_triage_item(args.repo, args.triage_item, token, dry_run=args.dry_run)
        return 0

    # A first --json-out becomes the baseline for the next observation.
    validate_queues = bool(args.baseline or args.json_out)
    if args.input_json is not None:
        snapshot = json.loads(args.input_json.read_text(encoding="utf-8"))
        if not isinstance(snapshot, dict) or ("open_prs_total" in snapshot and "open_prs" not in snapshot):
            parser.error("--input-json needs a raw snapshot. Pass prior --json-out metrics to --baseline")
        if validate_queues:
            current = _parse_iso_dt(snapshot.get("generated_at"))
            if current is None or current.tzinfo is None:
                parser.error("queue snapshot needs generated_at with timezone")
            try:
                _validate_open_items(snapshot.get("open_prs"), snapshot.get("open_issues"))
            except ValueError as error:
                parser.error(f"--input-json: {error}")
    else:
        token = _resolve_github_token()
        try:
            snapshot = fetch_live_snapshot(
                args.repo,
                token,
                window_hours=args.hours,
                max_pr_file_fetches=args.max_pr_file_fetches,
                validate_queues=validate_queues,
            )
        except ValueError as error:
            parser.error(f"GitHub snapshot: {error}")

    metrics = compute_rsi_metrics(snapshot, window_hours=args.hours)
    if args.baseline:
        try:
            metrics.queue_changes = compare_queues(metrics, previous)
        except ValueError as error:
            parser.error(f"--baseline: {error}")
    markdown = render_rsi_markdown(metrics)

    if args.output is not None:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(markdown, encoding="utf-8", newline="\n")
    else:
        sys.stdout.write(markdown)

    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(
            json.dumps(metrics.__dict__, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
            newline="\n",
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
