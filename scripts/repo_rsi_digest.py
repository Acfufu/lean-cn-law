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

3. PR Governance (`--governance-event` / `--governance-item` / `--merge-gate-backfill`):
   Used by `.github/workflows/pr-governance.yml` with built-in GITHUB_TOKEN.
   Applies the same path-based labels on PR events, keeps the `merge-gate` commit
   status in sync with blocking labels (`needs-legal-review`, `needs-owner-decision`,
   `do-not-merge`) and maintains one idempotent warning comment about other open
   PRs covering the same statute or overlapping files.
"""

from __future__ import annotations

import argparse
from collections import Counter
from dataclasses import dataclass, field
from datetime import date, datetime, timedelta, timezone
import errno
from functools import cache
from http.client import BadStatusLine, HTTPException, IncompleteRead
import json
import os
from pathlib import Path
import re
import socket
import ssl
import subprocess
import sys
import time
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

DEFAULT_REPO = "lean-cn-law/lean-cn-law"
API_BASE = "https://api.github.com"

# The national index separates the Constitution from related statutes.
INDEX_DEPT_LABELS = {
    "Constitution": "dept:constitutional",
    "Constitutional": "dept:constitutional",
    "CivilCommercial": "dept:civil-commercial",
    "Administrative": "dept:administrative",
    "Economic": "dept:economic",
    "Social": "dept:social",
    "Ecology": "dept:ecological",
    "Criminal": "dept:criminal",
    "Procedural": "dept:procedural",
}
DEPT_LABELS: tuple[str, ...] = tuple(dict.fromkeys(INDEX_DEPT_LABELS.values()))

# Standardized specialty tracks (#1616)
TRACK_LEAN = "track:lean-engineering"
TRACK_LEGAL = "track:legal-review"
TRACK_CROSS = "track:cross-disciplinary"
TRACK_LABELS: tuple[str, ...] = (TRACK_LEAN, TRACK_LEGAL, TRACK_CROSS)

# High-signal governance / triage labels
LABEL_OWNER_DECISION = "needs-owner-decision"
LABEL_LEGAL_REVIEW = "needs-legal-review"
LABEL_GOOD_FIRST_REVIEW = "good-first-review"
LABEL_DO_NOT_MERGE = "do-not-merge"
BLOCKING_LABELS: tuple[str, ...] = (
    LABEL_LEGAL_REVIEW,
    LABEL_OWNER_DECISION,
    LABEL_DO_NOT_MERGE,
)
MERGE_GATE_CONTEXT = "merge-gate"
DUPLICATE_COMMENT_MARKER = "<!-- pr-governance:duplicates -->"
MAX_DUPLICATE_SWEEP_PAGES = 20
GOVERNANCE_GATE_ONLY_ACTIONS: frozenset[str] = frozenset({"labeled", "unlabeled"})

# Automation accounts excluded from human review, author and WIP statistics.
# GraphQL can report bot logins without the REST `[bot]` suffix.
IGNORED_BOT_LOGINS: frozenset[str] = frozenset(
    {
        "copilot-pull-request-reviewer",
        "copilot-pull-request-reviewer[bot]",
        "github-actions",
        "github-actions[bot]",
    }
)


def _is_ignored_bot_login(login: Any) -> bool:
    return isinstance(login, str) and login.strip().casefold() in IGNORED_BOT_LOGINS


def _normalize_author_login(item: dict[str, Any]) -> tuple[str, str]:
    """Return ``(casefold_key, display_candidate)`` for an issue/PR author."""
    raw_author = item.get("author") or (item.get("user") or {}).get("login")
    author = raw_author.strip() if isinstance(raw_author, str) and raw_author.strip() else "unknown"
    key = author.casefold()
    if key == "unknown":
        return "unknown", "unknown"
    return key, author


def _record_author_display(display_map: dict[str, str], key: str, candidate: str) -> None:
    """Keep a deterministic display spelling independent of snapshot item order."""
    prev = display_map.get(key)
    if prev is None or candidate < prev:
        display_map[key] = candidate

# Actionable PR backlog triage thresholds and transition-window manifests
REREVIEW_WAIT_HOURS = 12
STALE_CONFLICT_HOURS = 24
TRANSITION_EXPIRY_WARNING_DAYS = 7
TRANSITION_WINDOW_FILES: tuple[tuple[str, str], ...] = (
    ("semantics_conformance_transition", "scripts/verification/semantics_conformance_transition.json"),
    ("normverify_transition", "scripts/verification/normverify_transition.json"),
    ("complete_text_transition", "scripts/verification/complete_text_transition.json"),
)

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

# High-impact infrastructure paths governed by Governance Symmetry (#1999)
# Kept separate from CONSTITUTIONAL_PATHS so routine infra PRs do not auto-spam
# `needs-owner-decision` while remaining auditable for non-author convergence.
HIGH_IMPACT_INFRA_EXACT: frozenset[str] = frozenset(
    {
        "ARCHITECTURE.md",
        "CnLawNormVerify.lean",
        "scripts/sync_registry.py",
        "scripts/audit_high_impact_merges.py",
        "scripts/generation/build_norm_verify.py",
        "scripts/build_norm_verify.py",
        "scripts/norm_verify_registrations.py",
        "scripts/onboard_national_source.py",
        "scripts/build_defect_ledger.py",
        "scripts/defect_findings.py",
    }
)
HIGH_IMPACT_INFRA_PREFIXES: tuple[str, ...] = (
    ".github/workflows/",
    "scripts/verify",
    "scripts/check_",
    "scripts/verification/",
    "CnLaw/Kernel/",
    "CnLawNormVerify/",
    ".agents/skills/",
)


def is_high_impact_infra_path(path: str) -> bool:
    """Return True when path falls under #1999 Governance Symmetry scope."""
    norm = _normalize_repo_path(path)
    return norm in HIGH_IMPACT_INFRA_EXACT or any(
        norm.startswith(prefix) for prefix in HIGH_IMPACT_INFRA_PREFIXES
    )


# Known global merge-conflict hotspot files tracked by RSI digest
KNOWN_HOTSPOT_FILES: frozenset[str] = frozenset(
    {
        "CnLaw.lean",
        "CnLaw/AxiomAudit.lean",
        "CnLaw/Generated/NormVerify.lean",
        "reports/norm_verify_article_conclusions.json",
        "scripts/norm_verify_registrations.json",
        "results/faults.json",
        "results/national_300_semantic_audit/proof_index_part_a.json",
        "results/national_300_semantic_audit/proof_index_part_b.json",
        "results/unified_defects_ledger.json",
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
        "site/docs/dashboard.html",
        "site/en/docs/dashboard.html",
        "site/defects/index.html",
        "site/en/defects/index.html",
        "site/theorem-map/index.html",
        "site/en/theorem-map/index.html",
        "site/assets/theorem-map/progress-data.js",
        "site/assets/theorem-map/explain-data.js",
        "site/research/phase-3.html",
        "site/en/research/phase-3.html",
        "site/assets/contributors.json",
        "site/assets/defects_ledger.json",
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
    ("CnLaw/Semantics/Constitution/", "dept:constitutional"),
    ("CnLaw/Generated/Constitution/", "dept:constitutional"),
    ("CnLaw/Semantics/Constitutional/", "dept:constitutional"),
    ("CnLaw/Generated/Constitutional/", "dept:constitutional"),
    ("docs/mapping/constitutional/", "dept:constitutional"),
    ("docs/en/mapping/constitutional/", "dept:constitutional"),
    ("docs/topics/constitutional/", "dept:constitutional"),
    ("docs/en/topics/constitutional/", "dept:constitutional"),
    ("reports/national_300_semantic_audit/01_", "dept:constitutional"),
    ("reports/national_300_semantic_audit/02_", "dept:constitutional"),
    ("scripts/norm_verify_registrations/cn_01_", "dept:constitutional"),
    ("scripts/norm_verify_registrations/cn_02_", "dept:constitutional"),
    ("corpus/national/cn_01_", "dept:constitutional"),
    ("corpus/national/cn_02_", "dept:constitutional"),
    ("data/defect_findings/cn_01_", "dept:constitutional"),
    ("data/defect_findings/cn_02_", "dept:constitutional"),
    ("data/semantic_coverage/cn_01_", "dept:constitutional"),
    ("data/semantic_coverage/cn_02_", "dept:constitutional"),
    ("CnLaw/Semantics/CivilCommercial/", "dept:civil-commercial"),
    ("CnLaw/Generated/CivilCommercial/", "dept:civil-commercial"),
    ("docs/mapping/civil-commercial/", "dept:civil-commercial"),
    ("docs/en/mapping/civil-commercial/", "dept:civil-commercial"),
    ("docs/topics/civil-commercial/", "dept:civil-commercial"),
    ("docs/en/topics/civil-commercial/", "dept:civil-commercial"),
    ("reports/national_300_semantic_audit/03_", "dept:civil-commercial"),
    ("scripts/norm_verify_registrations/cn_03_", "dept:civil-commercial"),
    ("corpus/national/cn_03_", "dept:civil-commercial"),
    ("data/defect_findings/cn_03_", "dept:civil-commercial"),
    ("data/semantic_coverage/cn_03_", "dept:civil-commercial"),
    ("CnLaw/Semantics/Administrative/", "dept:administrative"),
    ("CnLaw/Generated/Administrative/", "dept:administrative"),
    ("docs/mapping/administrative/", "dept:administrative"),
    ("docs/en/mapping/administrative/", "dept:administrative"),
    ("docs/topics/administrative/", "dept:administrative"),
    ("docs/en/topics/administrative/", "dept:administrative"),
    ("reports/national_300_semantic_audit/04_", "dept:administrative"),
    ("scripts/norm_verify_registrations/cn_04_", "dept:administrative"),
    ("corpus/national/cn_04_", "dept:administrative"),
    ("data/defect_findings/cn_04_", "dept:administrative"),
    ("data/semantic_coverage/cn_04_", "dept:administrative"),
    ("CnLaw/Semantics/Economic/", "dept:economic"),
    ("CnLaw/Generated/Economic/", "dept:economic"),
    ("docs/mapping/economic/", "dept:economic"),
    ("docs/en/mapping/economic/", "dept:economic"),
    ("docs/topics/economic/", "dept:economic"),
    ("docs/en/topics/economic/", "dept:economic"),
    ("reports/national_300_semantic_audit/05_", "dept:economic"),
    ("scripts/norm_verify_registrations/cn_05_", "dept:economic"),
    ("corpus/national/cn_05_", "dept:economic"),
    ("data/defect_findings/cn_05_", "dept:economic"),
    ("data/semantic_coverage/cn_05_", "dept:economic"),
    ("CnLaw/Semantics/Social/", "dept:social"),
    ("CnLaw/Generated/Social/", "dept:social"),
    ("docs/mapping/social/", "dept:social"),
    ("docs/en/mapping/social/", "dept:social"),
    ("docs/topics/social/", "dept:social"),
    ("docs/en/topics/social/", "dept:social"),
    ("reports/national_300_semantic_audit/06_", "dept:social"),
    ("scripts/norm_verify_registrations/cn_06_", "dept:social"),
    ("corpus/national/cn_06_", "dept:social"),
    ("data/defect_findings/cn_06_", "dept:social"),
    ("data/semantic_coverage/cn_06_", "dept:social"),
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
    ("scripts/norm_verify_registrations/cn_07_", "dept:ecological"),
    ("corpus/national/cn_07_", "dept:ecological"),
    ("data/defect_findings/cn_07_", "dept:ecological"),
    ("data/semantic_coverage/cn_07_", "dept:ecological"),
    ("CnLaw/Semantics/Criminal/", "dept:criminal"),
    ("CnLaw/Generated/Criminal/", "dept:criminal"),
    ("docs/mapping/criminal/", "dept:criminal"),
    ("docs/en/mapping/criminal/", "dept:criminal"),
    ("docs/topics/criminal/", "dept:criminal"),
    ("docs/en/topics/criminal/", "dept:criminal"),
    ("reports/national_300_semantic_audit/08_", "dept:criminal"),
    ("scripts/norm_verify_registrations/cn_08_", "dept:criminal"),
    ("corpus/national/cn_08_", "dept:criminal"),
    ("data/defect_findings/cn_08_", "dept:criminal"),
    ("data/semantic_coverage/cn_08_", "dept:criminal"),
    ("CnLaw/Semantics/Procedural/", "dept:procedural"),
    ("CnLaw/Generated/Procedural/", "dept:procedural"),
    ("docs/mapping/procedural/", "dept:procedural"),
    ("docs/en/mapping/procedural/", "dept:procedural"),
    ("docs/topics/procedural/", "dept:procedural"),
    ("docs/en/topics/procedural/", "dept:procedural"),
    ("reports/national_300_semantic_audit/09_", "dept:procedural"),
    ("scripts/norm_verify_registrations/cn_09_", "dept:procedural"),
    ("corpus/national/cn_09_", "dept:procedural"),
    ("data/defect_findings/cn_09_", "dept:procedural"),
    ("data/semantic_coverage/cn_09_", "dept:procedural"),
)

# High-signal doctrinal paths requiring substantive legal review (#1463 precision guard:
# explicitly excludes docs/findings-for-public.md which ~90% of routine PRs touch).
HIGH_SIGNAL_LEGAL_PREFIXES: tuple[str, ...] = (
    "CnLaw/Findings/",
    "data/defect_findings/",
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
    return "跨部门" in value or "cross-department" in low or "跨省市" in value or "cross-province" in low or "m3.6" in low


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


@cache
def _statute_titles() -> tuple[re.Pattern[str], dict[str, set[str]]]:
    """Load the checked-in index only when triaging text without an explicit path."""
    index = Path(__file__).resolve().parents[1] / "reports/national_300_skeleton_index.json"
    titles: dict[str, set[str]] = {}
    for law in json.loads(index.read_text(encoding="utf-8"))["statutes"]:
        label = INDEX_DEPT_LABELS[law["department_en"]]
        for title in (law["title_zh"], law["short_title"]):
            titles.setdefault(title, set()).add(label)
    # Match delimited names and bare citations like 社会保险法第十条.
    # Boundaries keep short names such as 刑法 out of unrelated words.
    names = "|".join(map(re.escape, sorted(titles, key=len, reverse=True)))
    return re.compile(rf"(?<!\w)(?:{names})(?=第|\W|$)"), titles


def infer_department_from_text(text: str) -> list[str]:
    """Prefer paths, then indexed titles, with hints for the remaining text."""
    if not text:
        return []
    # 1. Explicit repo paths inside text have highest precision
    path_hits: set[str] = set()
    for prefix, label in PATH_DEPT_RULES:
        if prefix in text:
            path_hits.add(label)
    if path_hits:
        return sorted(path_hits)

    # Consume whole titles so 保险法 inside 社会保险法 cannot add a second label.
    # Keep independent references (including hints like 合同编) for conflict detection.
    title_pattern, titles = _statute_titles()
    keyword_hits: set[str] = set()

    def record_title(match: re.Match[str]) -> str:
        keyword_hits.update(titles[match.group()])
        return " "

    text = title_pattern.sub(record_title, text)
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
                if (
                    "涉及的法律名称与条号" in heading
                    or "Law & Article" in heading
                    or "涉及的文件路径" in heading
                    or "Target File" in heading
                    or "涉及的官方成文法" in heading
                ):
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
            or f.startswith("data/defect_findings/")
            or f.startswith("data/semantic_coverage/")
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


def _governance_label_names(item: Any, *, context: str = "PR") -> list[str]:
    """Validate label data for merge-gate decisions instead of defaulting to empty.

    ``_extract_label_names`` is lenient for digest statistics. Governance must
    tell "confirmed no labels" (an explicit empty list) apart from missing or
    malformed label data, which can never justify a ``merge-gate`` success.
    """
    if not isinstance(item, dict):
        raise RuntimeError(f"{context}: metadata is not an object")
    labels = item.get("labels")
    if not isinstance(labels, list):
        raise RuntimeError(f"{context}: missing or invalid labels list")
    names: list[str] = []
    for entry in labels:
        if isinstance(entry, str):
            name = entry
        elif isinstance(entry, dict):
            name = entry.get("name")
        else:
            name = None
        if not isinstance(name, str) or not name.strip():
            raise RuntimeError(f"{context}: invalid label entry {entry!r}")
        names.append(name)
    return names


def _parse_iso_dt(value: str | None) -> datetime | None:
    if not isinstance(value, str) or not value:
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None


class SnapshotTimestampError(ValueError):
    """A snapshot timestamp cannot be used to compute the merge window."""


class TransitionWindowError(ValueError):
    """A transition-window manifest is missing, unreadable, or invalid."""


_SNAPSHOT_TIMESTAMP_FORMAT = (
    "YYYY-MM-DDTHH:MM:SS[.fraction] (T or space, 1 to 6 fractional digits if present) "
    "with a whole-minute UTC offset (Z, ±HH, ±HHMM, or ±HH:MM)"
)
_SNAPSHOT_TIMESTAMP_RE = re.compile(
    r"([0-9]{4}-[0-9]{2}-[0-9]{2})[T ]([0-9]{2}:[0-9]{2}:[0-9]{2})"
    r"(?:\.([0-9]{1,6}))?(?:Z|([+-](?:[01][0-9]|2[0-3]))(?::?([0-5][0-9]))?)"
)


def _parse_snapshot_timestamp(value: object, field: str) -> datetime | None:
    if value is None:
        return None
    match = _SNAPSHOT_TIMESTAMP_RE.fullmatch(value) if isinstance(value, str) else None
    if match is None:
        raise SnapshotTimestampError(f"{field}: expected {_SNAPSHOT_TIMESTAMP_FORMAT}, got {value!r}")

    date, time, fraction, hours, minutes = match.groups()
    # Canonicalize to the extended form supported by Python 3.10.
    microseconds = (fraction or "").ljust(6, "0")
    parsed = _parse_iso_dt(f"{date}T{time}.{microseconds}{hours or '+00'}:{minutes or '00'}")
    if parsed is None:
        raise SnapshotTimestampError(f"{field}: invalid calendar date or clock time in {value!r}")
    try:
        return parsed.astimezone(timezone.utc)
    except OverflowError as exc:
        raise SnapshotTimestampError(f"{field}: timestamp is out of UTC range: {value!r}") from exc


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
    backlog_triage: dict[str, list[int]] = field(default_factory=dict)
    stale_conflicting_prs: list[int] = field(default_factory=list)
    expiring_transition_prs: list[dict[str, Any]] = field(default_factory=list)
    ready_prs_by_author: list[tuple[str, int]] = field(default_factory=list)
    wip_prs_by_author: list[tuple[str, int, int]] = field(default_factory=list)
    automation_prs_excluded: int = 0
    fair_queue: list[dict[str, Any]] = field(default_factory=list)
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
    before = _parse_snapshot_timestamp(stamp, "generated_at")
    after = _parse_snapshot_timestamp(metrics.generated_at, "current generated_at")
    if before is None or after is None or before >= after:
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
    hi_state = pr.get("high_impact_audit") or evaluate_high_impact_audit(pr)
    if hi_state == "MISSING":
        return "High-impact audit required"
    if hi_state == "UNKNOWN":
        return "High-impact audit unknown"
    if pr.get("independent_converged_head") is True:
        return "Independent audit converged"
    if pr.get("approval_seen"):
        return "Re-review updated head"
    return "Independent review"


def _parse_iso_date(value: Any) -> date | None:
    if not isinstance(value, str) or not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", value):
        return None
    try:
        return date.fromisoformat(value)
    except ValueError:
        return None


def _normalize_transition_windows(
    raw_windows: list[Any],
    *,
    source: str = "transition_windows",
) -> list[dict[str, Any]]:
    normalized: list[dict[str, Any]] = []
    for index, entry in enumerate(raw_windows):
        if not isinstance(entry, dict):
            raise TransitionWindowError(f"{source}[{index}]: expected a JSON object")
        entry_source = str(entry.get("_source") or f"{source}[{index}]")
        name_raw = entry.get("name")
        if name_raw is not None and (not isinstance(name_raw, str) or not name_raw.strip()):
            raise TransitionWindowError(f"{entry_source}: invalid window name {name_raw!r}")
        expires_raw = entry.get("expires_on")
        expires_dt = _parse_iso_date(expires_raw)
        if expires_dt is None:
            raise TransitionWindowError(
                f"{entry_source}: expected expires_on in YYYY-MM-DD format, got {expires_raw!r}"
            )
        if "grandfathered_prs" not in entry:
            raise TransitionWindowError(f"{entry_source}: missing required grandfathered_prs list")
        raw_grandfathered = entry.get("grandfathered_prs")
        if not isinstance(raw_grandfathered, list) or any(
            type(n) is not int or n <= 0 for n in raw_grandfathered
        ):
            raise TransitionWindowError(
                f"{entry_source}: grandfathered_prs must be a list of positive integers"
            )
        raw_excluded = entry.get("excluded_negative_controls", [])
        if not isinstance(raw_excluded, list) or any(
            type(n) is not int or n <= 0 for n in raw_excluded
        ):
            raise TransitionWindowError(
                f"{entry_source}: excluded_negative_controls must be a list of positive integers"
            )
        active_prs = set(raw_grandfathered) - set(raw_excluded)
        if not active_prs:
            continue
        normalized.append(
            {
                "name": name_raw.strip() if isinstance(name_raw, str) else "transition",
                "expires_on": expires_raw,
                "expires_date": expires_dt,
                "prs": active_prs,
            }
        )
    return normalized


def _load_transition_windows(snapshot: dict[str, Any], repo: str) -> list[dict[str, Any]]:
    """Load bounded transition-window manifests (explicit snapshot override or repo defaults)."""
    if "transition_windows" in snapshot:
        raw = snapshot.get("transition_windows")
        if not isinstance(raw, list):
            raise TransitionWindowError("transition_windows: expected a list")
        return _normalize_transition_windows(raw, source="transition_windows")
    if repo != DEFAULT_REPO:
        return []
    root = Path(__file__).resolve().parents[1]
    loaded: list[dict[str, Any]] = []
    for name, rel_path in TRANSITION_WINDOW_FILES:
        path = root / rel_path
        if not path.is_file():
            raise TransitionWindowError(f"transition manifest missing: {rel_path}")
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            raise TransitionWindowError(
                f"transition manifest unreadable or invalid JSON ({rel_path}): {exc}"
            ) from exc
        if not isinstance(data, dict):
            raise TransitionWindowError(f"transition manifest must be a JSON object: {rel_path}")
        loaded.append({**data, "name": name, "_source": str(rel_path)})
    return _normalize_transition_windows(loaded)


def classify_backlog_triage(
    open_prs: list[dict[str, Any]],
    *,
    ref_now: datetime,
    transition_windows: list[dict[str, Any]] | None = None,
) -> tuple[dict[str, list[int]], list[int], list[dict[str, Any]]]:
    """Fail-closed classification of actionable PR backlog bottlenecks."""
    windows = transition_windows or []
    today = ref_now.date()

    converged_blocked_by_stale_cr: list[int] = []
    author_revised_waiting_rereview: list[int] = []
    external_fork_awaiting_ci: list[int] = []
    stale_conflicting_prs: list[int] = []
    expiring_transition_prs: list[dict[str, Any]] = []

    for index, pr in enumerate(open_prs):
        head_revised_dt = _parse_snapshot_timestamp(
            pr.get("head_revised_at"), f"open_prs[{index}].head_revised_at"
        )
        latest_cr_dt = _parse_snapshot_timestamp(
            pr.get("latest_changes_requested_at"),
            f"open_prs[{index}].latest_changes_requested_at",
        )
        updated_dt = _parse_snapshot_timestamp(
            pr.get("updated_at"), f"open_prs[{index}].updated_at"
        )
        created_dt = _parse_snapshot_timestamp(
            pr.get("created_at"), f"open_prs[{index}].created_at"
        )

        num = pr.get("number")
        if type(num) is not int or num <= 0:
            continue

        for window in windows:
            if num not in window["prs"]:
                continue
            days_remaining = (window["expires_date"] - today).days
            if days_remaining <= TRANSITION_EXPIRY_WARNING_DAYS:
                expiring_transition_prs.append(
                    {
                        "number": num,
                        "window": window["name"],
                        "expires_on": window["expires_on"],
                        "days_remaining": days_remaining,
                    }
                )

        if bool(pr.get("draft", False)):
            continue

        mergeable = str(pr.get("mergeable", "")).upper()
        mergeable_ok = mergeable in {"MERGEABLE", "TRUE"}
        checks_ok = pr.get("checks") == "SUCCESS"
        labels = set(_extract_label_names(pr))
        no_escalation_label = not (
            LABEL_OWNER_DECISION in labels
            or LABEL_LEGAL_REVIEW in labels
            or "legal-review" in labels
        )
        # Unknown or partial evidence cannot establish that only an old review blocks this PR.
        threads_ok = (
            pr.get("review_threads_complete") is True
            and type(pr.get("unresolved_review_threads")) is int
            and pr["unresolved_review_threads"] == 0
        )
        # Formal APPROVED follows existing review_stage semantics; V2 audit convergence
        # enforces High-Impact checks on the audit-verdict path.
        has_head_positive = (
            pr.get("approved_head") is True
            or pr.get("current_head_audit_converged") is True
            or pr.get("independent_converged_head") is True
        )
        stale_cr_only = (
            pr.get("changes_requested") is True
            and pr.get("stale_changes_requested_only") is True
            and pr.get("has_current_head_objection") is False
        )

        if (
            mergeable_ok
            and checks_ok
            and threads_ok
            and no_escalation_label
            and stale_cr_only
            and has_head_positive
        ):
            converged_blocked_by_stale_cr.append(num)

        if (
            stale_cr_only
            and not has_head_positive
            and head_revised_dt is not None
            and latest_cr_dt is not None
            and head_revised_dt > latest_cr_dt
            and (ref_now - head_revised_dt) > timedelta(hours=REREVIEW_WAIT_HOURS)
        ):
            author_revised_waiting_rereview.append(num)

        checks_detail = str(pr.get("checks_detail") or "").upper()
        checks_upper = str(pr.get("checks") or "").upper()
        is_action_required = (
            checks_detail == "ACTION_REQUIRED" or checks_upper == "ACTION_REQUIRED"
        )
        is_missing_checks = checks_detail == "MISSING" or checks_upper in {
            "MISSING",
            "NO_CHECKS",
        }
        if pr.get("is_cross_repository") is True and (
            is_action_required or (is_missing_checks and mergeable_ok)
        ):
            external_fork_awaiting_ci.append(num)

        stale_ref_dt = head_revised_dt or updated_dt or created_dt
        if (
            mergeable in {"CONFLICTING", "FALSE"}
            and stale_ref_dt is not None
            and (ref_now - stale_ref_dt) > timedelta(hours=STALE_CONFLICT_HOURS)
        ):
            stale_conflicting_prs.append(num)

    expiring_transition_prs.sort(
        key=lambda row: (row["days_remaining"], row["number"], row["window"])
    )
    stale_conflicting_sorted = sorted(set(stale_conflicting_prs))
    expiring_nums = {row["number"] for row in expiring_transition_prs}
    triage = {
        "converged_blocked_by_stale_cr": sorted(set(converged_blocked_by_stale_cr)),
        "author_revised_waiting_rereview": sorted(set(author_revised_waiting_rereview)),
        "external_fork_awaiting_ci": sorted(set(external_fork_awaiting_ci)),
        "stale_conflicting_or_expiring": sorted(set(stale_conflicting_sorted) | expiring_nums),
    }
    return triage, stale_conflicting_sorted, expiring_transition_prs


def compute_rsi_metrics(
    snapshot: dict[str, Any],
    *,
    now: datetime | None = None,
    window_hours: int = 24,
) -> RSIMetrics:
    """Compute deterministic RSI governance metrics from a repo snapshot dict."""
    if now is None:
        now = _parse_snapshot_timestamp(snapshot.get("generated_at"), "generated_at")
        if now is None:
            now = datetime.now(timezone.utc)
    if now.utcoffset() is None:
        raise SnapshotTimestampError("now: expected a timezone-aware datetime")
    try:
        ref_now = now.astimezone(timezone.utc).replace(microsecond=0)
        cutoff = ref_now - timedelta(hours=window_hours)
    except OverflowError as exc:
        raise SnapshotTimestampError(
            f"Merge window is out of range for reference time {now.isoformat()} and {window_hours} hours"
        ) from exc

    open_prs: list[dict[str, Any]] = list(snapshot.get("open_prs", []))
    open_issues: list[dict[str, Any]] = list(snapshot.get("open_issues", []))
    merged_prs_all: list[dict[str, Any]] = list(snapshot.get("merged_prs", []))

    merged_recent = []
    for index, pr in enumerate(merged_prs_all):
        merged_dt = _parse_snapshot_timestamp(pr.get("merged_at"), f"merged_prs[{index}].merged_at")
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
    ready_author_counter: Counter[str] = Counter()
    draft_author_counter: Counter[str] = Counter()
    author_display: dict[str, str] = {}
    automation_prs_excluded = 0
    ready_records: list[tuple[int, str, str, datetime | None, bool]] = []

    for index, pr in enumerate(open_prs):
        is_draft = bool(pr.get("draft", False))
        if is_draft:
            draft_count += 1
        else:
            ready_count += 1
        author_key, pr_author = _normalize_author_login(pr)
        if _is_ignored_bot_login(pr_author):
            automation_prs_excluded += 1
        else:
            _record_author_display(author_display, author_key, pr_author)
            if is_draft:
                draft_author_counter[author_key] += 1
            else:
                ready_author_counter[author_key] += 1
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
            stage = review_stage(pr)
            queue.setdefault(stage, []).append(int(pr["number"]))
            if not is_draft and not _is_ignored_bot_login(pr_author):
                created_dt = _parse_snapshot_timestamp(
                    pr.get("created_at"), f"open_prs[{index}].created_at"
                )
                has_head_review_block = bool(
                    pr.get("has_current_head_objection") or pr.get("current_head_audit_converged")
                )
                ready_records.append(
                    (int(pr["number"]), author_key, stage, created_dt, has_head_review_block)
                )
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

    merged_author_display: dict[str, str] = {}
    for pr in merged_recent:
        merged_key, merged_author = _normalize_author_login(pr)
        if _is_ignored_bot_login(merged_author):
            continue
        _record_author_display(merged_author_display, merged_key, merged_author)
    merged_authors = sorted(
        merged_author_display.values(),
        key=lambda name: (name.casefold(), name),
    )

    repo_name = str(snapshot.get("repo", DEFAULT_REPO))
    transition_windows = _load_transition_windows(snapshot, repo_name)
    backlog_triage, stale_conflicting_prs, expiring_transition_prs = classify_backlog_triage(
        open_prs,
        ref_now=ref_now,
        transition_windows=transition_windows,
    )
    ready_prs_by_author = sorted(
        ((author_display[key], count) for key, count in ready_author_counter.items()),
        key=lambda item: (-item[1], item[0].casefold(), item[0]),
    )
    wip_prs_by_author = sorted(
        (
            (author_display[key], ready_author_counter.get(key, 0), draft_author_counter.get(key, 0))
            for key in set(ready_author_counter) | set(draft_author_counter)
        ),
        key=lambda row: (-(row[1] + row[2]), -row[1], row[0].casefold(), row[0]),
    )
    wip_totals = {
        key: ready_author_counter.get(key, 0) + draft_author_counter.get(key, 0)
        for key in set(ready_author_counter) | set(draft_author_counter)
    }
    merged_author_keys = set(merged_author_display)
    fair_queue_rows = []
    for number, author_key, stage, created_dt, has_head_review_block in ready_records:
        # Newcomer: a known author with no merged PR in the lookback window.
        newcomer = author_key != "unknown" and author_key not in merged_author_keys
        fair_queue_rows.append(
            (
                0 if newcomer else 1,
                wip_totals[author_key],
                created_dt or datetime.max.replace(tzinfo=timezone.utc),
                number,
                author_display[author_key],
                newcomer,
                wip_totals[author_key],
                stage,
                created_dt,
                has_head_review_block,
            )
        )
    fair_queue_rows.sort(key=lambda row: row[:4])
    fair_queue = [
        {
            "number": number,
            "author": author,
            "newcomer": newcomer,
            "author_wip": author_wip,
            "stage": stage,
            "created_at": created_dt.isoformat().replace("+00:00", "Z") if created_dt else None,
        }
        for _, _, _, number, author, newcomer, author_wip, stage, created_dt, _ in fair_queue_rows
    ]

    issue_ratio = (single_issue_count / len(open_issues)) if open_issues else 0.0
    pr_ratio = (single_pr_count / len(open_prs)) if open_prs else 0.0

    recs: list[str] = []
    if owner_items:
        recs.append(
            f"{len(owner_items)} item(s) carry `{LABEL_OWNER_DECISION}`: review constitutional/governance decisions first."
        )
    if backlog_triage["converged_blocked_by_stale_cr"]:
        recs.append(
            f"{len(backlog_triage['converged_blocked_by_stale_cr'])} Ready GREEN PR(s) already have a current-HEAD non-author formal `APPROVED` (following `review_stage` semantics) or valid `VERDICT: CONVERGED` (with V2 High-Impact verification) but remain blocked solely by stale old-SHA `CHANGES_REQUESTED` reviews: re-verify latest HEAD, clear stale blocks, and merge."
        )
    if backlog_triage["author_revised_waiting_rereview"]:
        recs.append(
            f"{len(backlog_triage['author_revised_waiting_rereview'])} `CHANGES_REQUESTED` PR(s) have a newer author commit waiting >{REREVIEW_WAIT_HOURS}h for re-review: prioritize cross-author re-review."
        )
    if backlog_triage["external_fork_awaiting_ci"]:
        recs.append(
            f"{len(backlog_triage['external_fork_awaiting_ci'])} Ready cross-repo PR(s) await security diff review and CI approval (`action_required` or missing check runs)."
        )
    if expiring_transition_prs:
        expiring_unique = len({row["number"] for row in expiring_transition_prs})
        recs.append(
            f"{expiring_unique} open PR(s) in transition exemption window(s) are approaching expiry (<={TRANSITION_EXPIRY_WARNING_DAYS}d): prioritize review or rebase before strict gates resume."
        )
    if stale_conflicting_prs:
        recs.append(
            f"{len(stale_conflicting_prs)} Ready conflicting PR(s) have been stale >{STALE_CONFLICT_HOURS}h: notify authors to rebase onto latest `main`."
        )
    known_ready_authors = [
        (author, count) for author, count in ready_prs_by_author if author != "unknown"
    ]
    if (
        ready_count >= 10
        and known_ready_authors
        and known_ready_authors[0][1] >= 10
        and (known_ready_authors[0][1] / ready_count) >= 0.30
    ):
        top_author, top_count = known_ready_authors[0]
        recs.append(
            f"Ready PR concentration: `@{top_author}` holds {top_count}/{ready_count} ({top_count / ready_count:.0%}) Ready PRs; encourage per-department batching and cross-author review before submitting new batches."
        )
    # The full queue shows all stages. First-review advice is actionable only
    # for PRs that do not already have a review, an uncleared current-HEAD
    # objection (including COMMENTED verdicts), or another prerequisite.
    awaiting_review = [
        entry
        for entry, row in zip(fair_queue, fair_queue_rows)
        if entry["stage"] == "Independent review" and not row[-1]
    ]
    newcomer_queue = [entry for entry in awaiting_review if entry["newcomer"]]
    if newcomer_queue and len(newcomer_queue) < len(awaiting_review):
        lead = ", ".join(f"#{entry['number']}" for entry in newcomer_queue[:5])
        recs.append(
            f"{len(newcomer_queue)} Ready PR(s) from newcomer authors (no merged PR in the last {window_hours}h) lead the Fair Queueing first-review order ({lead}): prioritize their first review."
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
            f"{unlabeled_prs}/{len(open_prs)} open PRs lack labels: verify `pr-governance.yml` / `triage-and-label.yml` and backfill legacy PRs."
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
        repo=repo_name,
        generated_at=ref_now.isoformat(timespec="seconds").replace("+00:00", "Z"),
        window_hours=window_hours,
        open_prs_total=len(open_prs),
        open_prs_ready=ready_count,
        open_prs_draft=draft_count,
        open_prs_unlabeled=unlabeled_prs,
        open_prs_conflicting=conflicting_prs,
        review_queue=queue,
        open_prs_mergeability_unknown=unknown,
        backlog_triage=backlog_triage,
        stale_conflicting_prs=stale_conflicting_prs,
        expiring_transition_prs=expiring_transition_prs,
        ready_prs_by_author=ready_prs_by_author,
        wip_prs_by_author=wip_prs_by_author,
        automation_prs_excluded=automation_prs_excluded,
        fair_queue=fair_queue,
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
    """Render a crisp 3-minute Maintainer & Lead Governance Digest (RSI) in Markdown."""
    lines: list[str] = [
        f"# Lean CN Law — Maintainer & Lead Governance Digest (RSI) (`{metrics.repo}`)",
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
        f"## 2. Shared Maintainer & Lead Decisions (`{LABEL_OWNER_DECISION}`: {len(metrics.owner_decision_items)})",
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

    def _pr_links(numbers: list[int], limit: int = 25) -> str:
        if not numbers:
            return "None."
        links = [f"[#{n}](https://github.com/{metrics.repo}/pull/{n})" for n in numbers[:limit]]
        if len(numbers) > limit:
            links.append(f"… (+{len(numbers) - limit} more)")
        return ", ".join(links)

    triage = metrics.backlog_triage or {
        "converged_blocked_by_stale_cr": [],
        "author_revised_waiting_rereview": [],
        "external_fork_awaiting_ci": [],
        "stale_conflicting_or_expiring": [],
    }
    b1 = triage.get("converged_blocked_by_stale_cr", [])
    b2 = triage.get("author_revised_waiting_rereview", [])
    b3 = triage.get("external_fork_awaiting_ci", [])
    b4 = triage.get("stale_conflicting_or_expiring", [])
    expiring_unique_count = len({row["number"] for row in metrics.expiring_transition_prs})
    lines.extend(
        [
            "",
            "## 6. Actionable PR Backlog Triage",
            "",
            f"- **`converged_blocked_by_stale_cr` ({len(b1)})**: Ready + GREEN + MERGEABLE + 0 unresolved threads with current-HEAD formal `APPROVED` (following `review_stage` semantics) or valid non-author `VERDICT: CONVERGED` (with V2 High-Impact verification), blocked solely by stale old-SHA `CHANGES_REQUESTED` — {_pr_links(b1)}",
            f"- **`author_revised_waiting_rereview` ({len(b2)})**: Ready `CHANGES_REQUESTED` PRs with a newer HEAD commit (`committedDate`) waiting >{REREVIEW_WAIT_HOURS}h for re-review — {_pr_links(b2)}",
            f"- **`external_fork_awaiting_ci` ({len(b3)})**: Ready cross-repo PRs with `action_required` or missing check runs awaiting security diff review and CI approval — {_pr_links(b3)}",
            f"- **`stale_conflicting_or_expiring` ({len(b4)})**: Ready conflicting PRs stale >{STALE_CONFLICT_HOURS}h since latest commit/update ({len(metrics.stale_conflicting_prs)}) and transition-window PRs expiring within {TRANSITION_EXPIRY_WARNING_DAYS}d ({expiring_unique_count}) — {_pr_links(b4)}",
        ]
    )
    if metrics.expiring_transition_prs:
        alerts = []
        for row in metrics.expiring_transition_prs[:15]:
            days_left = row["days_remaining"]
            timing = f"{days_left}d left" if days_left >= 0 else f"expired {-days_left}d ago"
            alerts.append(
                f"[#{row['number']}](https://github.com/{metrics.repo}/pull/{row['number']}) (`{row['window']}`, expires `{row['expires_on']}`, {timing})"
            )
        if len(metrics.expiring_transition_prs) > 15:
            alerts.append(f"… (+{len(metrics.expiring_transition_prs) - 15} more)")
        lines.append("  - Transition-window expiry alerts: " + ", ".join(alerts))

    lines.extend(["", "### Ready PR Concentration by Author", ""])
    if metrics.ready_prs_by_author and metrics.open_prs_ready > 0:
        lines.append("| Author | Ready PRs | Share of Ready Queue |")
        lines.append("| --- | ---: | ---: |")
        for author, count in metrics.ready_prs_by_author[:10]:
            share = count / metrics.open_prs_ready
            author_cell = "未知作者" if author == "unknown" else f"`@{author}`"
            lines.append(f"| {author_cell} | {count} | {share:.1%} |")
        if len(metrics.ready_prs_by_author) > 10:
            others_authors = len(metrics.ready_prs_by_author) - 10
            others_prs = sum(count for _, count in metrics.ready_prs_by_author[10:])
            lines.append(
                f"| _{others_authors} other author(s)_ | {others_prs} | {others_prs / metrics.open_prs_ready:.1%} |"
            )
    elif metrics.open_prs_ready:
        lines.append("- No human-authored Ready PRs right now.")
    else:
        lines.append("- No Ready open PRs right now.")

    lines.extend(["", "### WIP Exposure by Author (Ready + Draft)", ""])
    if metrics.wip_prs_by_author and metrics.open_prs_total > 0:
        lines.append("| Author | Ready PRs | Draft PRs | Total WIP | Share of Open PRs |")
        lines.append("| --- | ---: | ---: | ---: | ---: |")
        for author, ready, draft in metrics.wip_prs_by_author[:10]:
            total = ready + draft
            share = total / metrics.open_prs_total
            author_cell = "未知作者" if author == "unknown" else f"`@{author}`"
            lines.append(f"| {author_cell} | {ready} | {draft} | {total} | {share:.1%} |")
        if len(metrics.wip_prs_by_author) > 10:
            others_authors = len(metrics.wip_prs_by_author) - 10
            others_total = sum(ready + draft for _, ready, draft in metrics.wip_prs_by_author[10:])
            lines.append(
                f"| _{others_authors} other author(s)_ | | | {others_total} | {others_total / metrics.open_prs_total:.1%} |"
            )
        if metrics.automation_prs_excluded:
            lines.append("")
            lines.append(
                f"Excludes {metrics.automation_prs_excluded} open PR(s) authored by automation accounts."
            )
    elif metrics.open_prs_total > 0:
        lines.append("- No human-authored open PRs right now.")
        if metrics.automation_prs_excluded:
            lines.append(
                f"Excludes {metrics.automation_prs_excluded} open PR(s) authored by automation accounts."
            )
    else:
        lines.append("- No open PRs right now.")

    lines.extend(["", "### Fair Queueing Review Order (newcomer & low-WIP first)", ""])
    if metrics.fair_queue:
        lines.append("| # | PR | Author | Newcomer | Author WIP | Created (UTC) | Stage |")
        lines.append("| ---: | --- | --- | :---: | ---: | --- | --- |")
        for rank, entry in enumerate(metrics.fair_queue[:15], start=1):
            num = entry["number"]
            author = entry["author"]
            author_cell = "未知作者" if author == "unknown" else f"`@{author}`"
            newcomer = "YES" if entry.get("newcomer") else "no"
            created = entry.get("created_at") or "unknown"
            lines.append(
                f"| {rank} | [#{num}](https://github.com/{metrics.repo}/pull/{num}) | {author_cell} | "
                f"{newcomer} | {entry.get('author_wip', 0)} | {created} | {entry.get('stage', '')} |"
            )
        if len(metrics.fair_queue) > 15:
            lines.append(f"… (+{len(metrics.fair_queue) - 15} more Ready PR(s) in the same order.)")
    elif metrics.open_prs_ready:
        lines.append("- No human-authored Ready PRs right now.")
    else:
        lines.append("- No Ready PRs right now.")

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


_GH_REQUEST_TIMEOUT_SECONDS = 30
_GH_RETRY_ATTEMPTS = 4
_GH_RETRY_BASE_SECONDS = 1.0
_TRANSIENT_SSL_ERRORS: tuple[type[BaseException], ...] = (
    ssl.SSLEOFError,
    ssl.SSLSyscallError,
    ssl.SSLZeroReturnError,
    ssl.SSLWantReadError,
    ssl.SSLWantWriteError,
)
_TRANSIENT_HTTP_ERRORS: tuple[type[BaseException], ...] = (
    IncompleteRead,
    BadStatusLine,
)
_TRANSIENT_ERRNOS: frozenset[int] = frozenset(
    code
    for name in ("EHOSTUNREACH", "ENETUNREACH", "ENETDOWN")
    if (code := getattr(errno, name, None)) is not None
)
_EAI_AGAIN: int | None = getattr(socket, "EAI_AGAIN", None)


def _is_transient_network_error(exc: BaseException) -> bool:
    """Return True only for transient connection/TLS drops worth retrying.

    Deterministic configuration or TLS verification failures (such as
    ``ssl.SSLCertVerificationError``, ``http.client.InvalidURL``, or
    string-reason ``URLError`` like ``unknown url type``) return False.
    """
    seen: set[int] = set()
    cur: BaseException = exc
    while isinstance(cur, URLError):
        if isinstance(cur, HTTPError) or id(cur) in seen:
            return False
        seen.add(id(cur))
        reason = cur.reason
        if not isinstance(reason, BaseException):
            return False
        cur = reason
    if isinstance(cur, ssl.SSLError):
        return isinstance(cur, _TRANSIENT_SSL_ERRORS)
    if isinstance(cur, (ConnectionError, TimeoutError)):
        return True
    if isinstance(cur, _TRANSIENT_HTTP_ERRORS):
        return True
    if isinstance(cur, socket.gaierror):
        return _EAI_AGAIN is not None and cur.errno == _EAI_AGAIN
    if isinstance(cur, OSError):
        return cur.errno in _TRANSIENT_ERRNOS
    return False


def _gh_request(
    method: str,
    url: str,
    token: str,
    payload: dict[str, Any] | None = None,
) -> tuple[Any, dict[str, str]]:
    """Send a GitHub REST/GraphQL request with bounded retries on transient drops.

    ``_GH_REQUEST_TIMEOUT_SECONDS`` (30s) is a per-attempt socket timeout, not an
    overall request deadline. Retryable reads (``GET`` and read-only GraphQL
    queries) may run up to ``_GH_RETRY_ATTEMPTS`` (4) attempts with 1s/2s/4s
    backoff (worst-case wall-clock 4 * 30s + 7s = 127s). Write requests run once.
    """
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

    # A write may have succeeded even if its response never arrived. A second
    # label POST could undo a maintainer's intervening removal.
    query = (payload or {}).get("query")
    graphql_read = (
        method == "POST" and url == f"{API_BASE}/graphql"
        and isinstance(query, str) and re.match(r"\s*query\b", query)
        and "operationName" not in (payload or {})
    )
    attempts = _GH_RETRY_ATTEMPTS if method == "GET" or graphql_read else 1
    last_error: Exception | None = None
    for attempt in range(1, attempts + 1):
        req = Request(url, data=data, headers=headers, method=method)
        try:
            # Per-attempt socket timeout (30s); cumulative retry duration can reach
            # attempts * _GH_REQUEST_TIMEOUT_SECONDS + sum(backoff delays).
            with urlopen(req, timeout=_GH_REQUEST_TIMEOUT_SECONDS) as resp:
                raw = resp.read().decode("utf-8")
                resp_headers = {k.lower(): v for k, v in resp.headers.items()}
                return (json.loads(raw) if raw else None), resp_headers
        except HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            raise RuntimeError(f"GitHub API {method} {url} failed ({exc.code}): {body}") from exc
        except (URLError, OSError, HTTPException) as exc:
            if not _is_transient_network_error(exc):
                if isinstance(exc, URLError):
                    raise RuntimeError(f"GitHub API network error on {url}: {exc}") from exc
                raise
            # Transient TLS/network drops (e.g. ssl.SSLEOFError, IncompleteRead) are
            # retried with exponential backoff before reporting the request as failed.
            last_error = exc
            if attempt == attempts:
                break
            delay = _GH_RETRY_BASE_SECONDS * (2 ** (attempt - 1))
            print(
                f"GitHub API {method} {url} transient error (attempt {attempt}/{attempts}): "
                f"{exc}; retrying in {delay:g}s",
                file=sys.stderr,
            )
            time.sleep(delay)
    raise RuntimeError(f"GitHub API network error on {url}: {last_error}") from last_error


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


@dataclass(frozen=True)
class PrFileChanges:
    """One destination per REST file record, plus the paths removed by renames."""

    destinations: tuple[str, ...]
    renamed_from: dict[str, str]
    count: int

    @property
    def paths(self) -> list[str]:
        return list(dict.fromkeys((*self.destinations, *self.renamed_from.values())))

    def complete_for(self, expected: object) -> bool:
        return type(expected) is int and expected == self.count == len(set(self.destinations))


def _pr_file_changes(entries: list[Any]) -> PrFileChanges:
    destinations: list[str] = []
    renamed_from: dict[str, str] = {}
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        name = entry.get("filename")
        path = _normalize_repo_path(name) if isinstance(name, str) else ""
        if entry.get("status") == "renamed":
            old = entry.get("previous_filename")
            previous = _normalize_repo_path(old) if isinstance(old, str) else ""
            if not previous or not path or previous == path:
                raise ValueError("Missing or invalid rename endpoint in PR files")
            renamed_from[path] = previous
        if path:
            destinations.append(path)
    return PrFileChanges(tuple(destinations), renamed_from, len(entries))


def fetch_pr_files(repo: str, number: int, token: str) -> list[Any]:
    """Fetch one REST record per file. A rename can contribute two affected paths."""
    url = f"{API_BASE}/repos/{repo}/pulls/{number}/files?per_page=100"
    return _gh_paginate(url, token)


def fetch_repo_labels(repo: str, token: str) -> set[str]:
    url = f"{API_BASE}/repos/{repo}/labels?per_page=100"
    entries = _gh_paginate(url, token)
    return {str(entry["name"]) for entry in entries if isinstance(entry, dict) and "name" in entry}


def fetch_open_pull_rows(repo: str, token: str) -> list[Any]:
    """List open pull requests. Used for backfill candidates and shared-commit scope."""
    return _gh_paginate(f"{API_BASE}/repos/{repo}/pulls?state=open&per_page=100", token)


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

    if event_name == "schedule":
        # Read only trusted GitHub metadata. No PR checkout, caches or artifacts.
        prs = _gh_paginate(
            f"{API_BASE}/repos/{repo}/pulls?{urlencode({'state': 'open', 'per_page': 100})}",
            token,
        )
        added: list[str] = []
        for pr in prs:
            if pr.get("draft"):
                continue
            if set(_extract_label_names(pr)) & set(TRACK_LABELS):
                continue
            added.extend(run_triage_item(repo, int(pr["number"]), token, dry_run=dry_run))
        return added

    if event_name == "pull_request":
        pr = payload.get("pull_request") or {}
        number = int(pr["number"])
        existing = _extract_label_names(pr)
        head_ref = str((pr.get("head") or {}).get("ref", ""))
        changed_files = _pr_file_changes(fetch_pr_files(repo, number, token))
        planned = classify_pr(changed_files.paths, existing, head_ref=head_ref)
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
        changed_files = _pr_file_changes(fetch_pr_files(repo, item_number, token))
        planned = classify_pr(changed_files.paths, existing, head_ref=head_ref)
    else:
        planned = classify_issue(str(item.get("title", "")), str(item.get("body") or ""), existing)
    return apply_labels_to_item(repo, item_number, planned, token, dry_run=dry_run)


# ---------------------------------------------------------------------------
# PR Governance: merge-gate status, duplicate-work warning and event dispatch
# ---------------------------------------------------------------------------


@cache
def _statute_index() -> tuple[re.Pattern[str], dict[str, tuple[str, str]]]:
    """Map indexed statute names to (law_id, short_title) for title overlap checks."""
    index = Path(__file__).resolve().parents[1] / "reports/national_300_skeleton_index.json"
    aliases: dict[str, tuple[str, str]] = {}
    for law in json.loads(index.read_text(encoding="utf-8"))["statutes"]:
        entry = (str(law["law_id"]), str(law["short_title"]))
        for title in (law["title_zh"], law["short_title"]):
            aliases.setdefault(str(title), entry)
    names = "|".join(map(re.escape, sorted(aliases, key=len, reverse=True)))
    # Statute names run directly against neighboring CJK text on both sides
    # (e.g. 修订药品管理法 / 药品管理法全部), so only ASCII word chars block a
    # match. 宪法相关法 names a department, not 宪法.
    return re.compile(rf"(?<![A-Za-z0-9_])(?:{names})"), aliases


def find_statute_ids(text: str) -> dict[str, str]:
    """Return {law_id: short_title} for statutes named in free text."""
    if not text:
        return {}
    pattern, aliases = _statute_index()
    masked = text.replace("宪法相关法", " ")
    found: dict[str, str] = {}

    def record(match: re.Match[str]) -> str:
        law_id, short_title = aliases[match.group()]
        found.setdefault(law_id, short_title)
        return " "

    pattern.sub(record, masked)
    return found


def merge_gate_status(labels: list[str] | set[str]) -> tuple[str, str]:
    present = set(labels)
    blocking = [label for label in BLOCKING_LABELS if label in present]
    if blocking:
        return "failure", "Blocked by label: " + ", ".join(blocking)
    return "success", "No blocking labels"


def post_merge_gate(
    repo: str,
    sha: str,
    state: str,
    description: str,
    token: str,
    *,
    dry_run: bool = False,
) -> None:
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise ValueError(f"invalid head commit sha: {sha!r}")
    if state not in {"success", "failure"}:
        raise ValueError(f"invalid merge-gate state: {state!r}")
    if dry_run:
        print(f"[dry-run] Would set {MERGE_GATE_CONTEXT}={state} on {sha[:12]}: {description}")
        return
    payload = {
        "state": state,
        "context": MERGE_GATE_CONTEXT,
        "description": description[:140],
    }
    _gh_request("POST", f"{API_BASE}/repos/{repo}/statuses/{sha}", token, payload)
    print(f"Set {MERGE_GATE_CONTEXT}={state} on {sha[:12]}: {description}")


MERGE_GATE_RECONCILE_ROUNDS = 3


def _scope_label_sets(
    repo: str,
    number: int,
    head_sha: str,
    target_labels: list[str],
    token: str,
    *,
    scope_rows: list[Any] | None = None,
) -> list[list[str]]:
    """Label sets of every open non-draft PR whose head commit is ``head_sha``.

    GitHub commit statuses attach to the commit SHA, so all PRs pointing at
    that commit share one ``merge-gate`` context.  A success decision must
    account for blocking labels on every one of them, not only the PR being
    processed; any malformed row fails loudly instead of being skipped.
    """
    label_sets = [target_labels]
    rows = fetch_open_pull_rows(repo, token) if scope_rows is None else scope_rows
    for row in rows:
        if not isinstance(row, dict):
            raise RuntimeError("Open PR listing entry is not an object")
        other = row.get("number")
        if type(other) is not int or other <= 0:
            raise RuntimeError("Open PR listing entry has no valid number")
        if other == number:
            continue
        state = row.get("state")
        draft = row.get("draft")
        if state in {"closed", "merged"}:
            continue
        if state != "open" or draft not in (True, False):
            raise RuntimeError(f"Open PR listing entry #{other} has invalid state or draft")
        if draft:
            continue
        head = row.get("head")
        row_sha = head.get("sha") if isinstance(head, dict) else None
        if not isinstance(row_sha, str) or not re.fullmatch(r"[0-9a-f]{40}", row_sha):
            raise RuntimeError(f"Open PR listing entry #{other} has no valid head sha")
        if row_sha != head_sha:
            continue
        label_sets.append(_governance_label_names(row, context=f"Open PR #{other}"))
    return label_sets


def _live_backfill_scope(
    repo: str, number: int, head_sha: str, token: str, rows: list[Any]
) -> list[Any]:
    """Use the bulk listing for discovery only, never as live sibling labels."""
    refreshed = []
    for row in rows:
        other = row.get("number") if isinstance(row, dict) else None
        head = row.get("head") if isinstance(row, dict) else None
        if (
            type(other) is int and other > 0 and other != number
            and isinstance(head, dict) and head.get("sha") == head_sha
        ):
            row, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{other}", token)
            if not isinstance(row, dict) or row.get("number") != other:
                raise RuntimeError(f"Cannot confirm shared commit scope for PR #{other}")
        # Keep every row for the same strict validation as the event path.
        refreshed.append(row)
    return refreshed


def _merge_gate_snapshot(
    repo: str,
    number: int,
    pr: Any,
    token: str,
    *,
    labels: list[str] | None = None,
    scope_rows: list[Any] | None = None,
) -> tuple[str, str, str] | None:
    """Return ``(head_sha, state, description)`` for an open non-draft PR.

    A PR that already carries a blocking label is ``failure`` on its own;
    otherwise blocking labels of every open non-draft PR sharing its head
    commit are merged in (see ``_scope_label_sets``).
    """
    if not isinstance(pr, dict) or pr.get("state") != "open" or pr.get("draft"):
        return None
    head_sha = str(((pr.get("head") or {}).get("sha")) or "")
    if labels is None:
        labels = _governance_label_names(pr, context=f"PR #{number}")
    state, description = merge_gate_status(labels)
    if state == "failure":
        return head_sha, state, description
    if scope_rows is not None:
        scope_rows = _live_backfill_scope(repo, number, head_sha, token, scope_rows)
    combined: list[str] = []
    for label_set in _scope_label_sets(
        repo, number, head_sha, labels, token, scope_rows=scope_rows
    ):
        combined.extend(label_set)
    state, description = merge_gate_status(combined)
    return head_sha, state, description


def reconcile_merge_gate(
    repo: str,
    number: int,
    token: str,
    *,
    dry_run: bool = False,
    max_rounds: int = MERGE_GATE_RECONCILE_ROUNDS,
    scope_rows: list[Any] | None = None,
    expected_head: str | None = None,
) -> str | None:
    """Write merge-gate from live PR state, then re-read and repair any drift.

    Every writer (PR event and manual backfill) goes through this single
    read-write-recheck loop, so a stale snapshot can never leave the last word:
    if the head commit or the labels changed during the write, the next round
    re-reads them and writes again. Event runs refresh the open list before
    and after a write. Backfill refreshes only same-commit siblings from its
    listing. A target with blocking labels needs no sibling lookups. When
    reconciling a particular commit, return None if its representative left.
    Dry runs only preview from one live read and never write or re-check.
    """
    pr, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}", token)
    for _ in range(max_rounds):
        if not isinstance(pr, dict) or pr.get("state") != "open" or pr.get("draft"):
            print(f"Skipping merge-gate for PR #{number}: not an open non-draft pull request.")
            return None
        head_sha = str(((pr.get("head") or {}).get("sha")) or "")
        if not re.fullmatch(r"[0-9a-f]{40}", head_sha):
            print(f"Skipping merge-gate for PR #{number}: invalid head sha", file=sys.stderr)
            return None
        if expected_head is not None and head_sha != expected_head:
            return None
        pending = _merge_gate_snapshot(repo, number, pr, token, scope_rows=scope_rows)
        head_sha, state, description = pending
        post_merge_gate(repo, head_sha, state, description, token, dry_run=dry_run)
        if dry_run:
            return state
        pr, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}", token)
        after = _merge_gate_snapshot(repo, number, pr, token, scope_rows=scope_rows)
        if expected_head is not None and (after is None or after[0] != expected_head):
            return None
        if after == pending or after is None:
            return state
    raise RuntimeError(
        f"merge-gate for PR #{number} kept drifting after {max_rounds} writes"
    )


_OPEN_PR_METADATA_QUERY = """
query($owner:String!, $name:String!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:100, after:$cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number
        title
        isDraft
        headRefName
        labels(first:30) { nodes { name } }
        author { login }
      }
    }
  }
}
"""


def fetch_open_pr_metadata(repo: str, token: str) -> list[dict[str, Any]]:
    """List open PR numbers, titles, labels and branches without their bodies."""
    owner, _, name = repo.partition("/")
    if not owner or not name:
        raise ValueError(f"invalid repository: {repo!r}")
    items: list[dict[str, Any]] = []
    seen_numbers: set[int] = set()
    cursors: set[str] = set()
    cursor: str | None = None
    while True:
        variables: dict[str, Any] = {"owner": owner, "name": name}
        if cursor:
            variables["cursor"] = cursor
        data, _ = _gh_request(
            "POST",
            f"{API_BASE}/graphql",
            token,
            {"query": _OPEN_PR_METADATA_QUERY, "variables": variables},
        )
        if not isinstance(data, dict):
            raise RuntimeError("Unexpected GraphQL response while listing open PRs")
        if data.get("errors"):
            raise RuntimeError(f"GitHub GraphQL error while listing open PRs: {data['errors']}")
        connection = ((data.get("data") or {}).get("repository") or {}).get("pullRequests")
        if not isinstance(connection, dict) or not isinstance(connection.get("nodes"), list):
            raise RuntimeError("Missing open PR metadata page")
        for node in connection["nodes"]:
            if (not isinstance(node, dict) or type(node.get("number")) is not int
                    or not isinstance(node.get("title"), str)):
                raise RuntimeError("Incomplete open PR metadata")
            number = node["number"]
            if number in seen_numbers:
                raise RuntimeError("Repeated PR in open PR metadata")
            seen_numbers.add(number)
            labels = [
                str(label["name"])
                for label in ((node.get("labels") or {}).get("nodes") or [])
                if isinstance(label, dict) and label.get("name")
            ]
            items.append(
                {
                    "number": number,
                    "title": str(node.get("title") or ""),
                    "draft": bool(node.get("isDraft")),
                    "head_ref": str(node.get("headRefName") or ""),
                    "labels": labels,
                    "author": str((node.get("author") or {}).get("login") or ""),
                }
            )
        page_info = connection.get("pageInfo") or {}
        if page_info.get("hasNextPage") is False:
            break
        cursor = page_info.get("endCursor")
        if page_info.get("hasNextPage") is not True or not isinstance(cursor, str) or not cursor:
            raise RuntimeError("Incomplete open PR metadata pagination")
        if cursor in cursors:
            raise RuntimeError("Repeated cursor in open PR metadata")
        cursors.add(cursor)
    return items


_OPEN_PR_FILES_QUERY = """
query($owner:String!, $name:String!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:100, after:$cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number
        headRefName
        author { login }
        changedFiles
        files(first:100) {
          totalCount
          pageInfo { hasNextPage }
          nodes { path changeType }
        }
      }
    }
  }
}
"""


def _sweep_node_files(files_conn: Any, changed_files: Any) -> tuple[list[str], bool]:
    """Return one open PR's listed changed paths and whether the list is complete."""
    if not isinstance(files_conn, dict) or not isinstance(files_conn.get("nodes"), list):
        return [], False
    nodes = files_conn["nodes"]
    paths = [
        entry["path"] for entry in nodes
        if isinstance(entry, dict) and isinstance(entry.get("path"), str) and entry["path"]
    ]
    total = files_conn.get("totalCount")
    complete = (
        (files_conn.get("pageInfo") or {}).get("hasNextPage") is False
        and type(total) is int and type(changed_files) is int
        and total == changed_files == len(nodes) == len(set(paths))
    )
    return paths, complete


def _renamed_sources(repo: str, number: int, paths: set[str], renamed: set[str], token: str) -> set[str]:
    """GraphQL omits the prior name. Require matching REST records before clearing a warning."""
    data, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}/files?per_page=100", token)
    if not isinstance(data, list):
        raise ValueError("Invalid PR file list")
    files = _pr_file_changes(data)
    if (not files.complete_for(len(paths)) or set(files.destinations) != paths
            or set(files.renamed_from) != renamed):
        raise ValueError("PR file list changed during rename lookup")
    return set(files.renamed_from.values())


def find_path_overlaps(
    repo: str,
    current_number: int,
    current_files: set[str],
    excluded: set[int],
    token: str,
) -> tuple[dict[int, list[str]], bool]:
    """Find open PRs sharing real changed files and whether the sweep was complete.

    GitHub issue search indexes title/body/comments only, never changed files,
    so overlaps are checked against every open PR's real changed files (GraphQL
    ``files`` connection).  ``complete`` is False when the sweep raised, hit its
    page budget, or met a PR whose changed-file list was truncated (GitHub
    returns at most 100 files per page); only the listed files of a truncated
    PR are used as partial evidence.  Callers must keep an existing warning
    instead of clearing it from an incomplete sweep.
    """
    owner, _, name = repo.partition("/")
    if not owner or not name:
        raise ValueError(f"invalid repository: {repo!r}")
    current = {_normalize_repo_path(path) for path in current_files if path}
    overlaps: dict[int, list[str]] = {}
    seen_numbers: set[int] = set()
    complete = True
    cursor: str | None = None
    # Bound extra REST calls separately. No per-PR requests for ordinary changes.
    rename_budget = MAX_DUPLICATE_SWEEP_PAGES
    for _ in range(MAX_DUPLICATE_SWEEP_PAGES):
        variables: dict[str, Any] = {"owner": owner, "name": name}
        if cursor:
            variables["cursor"] = cursor
        try:
            data, _ = _gh_request(
                "POST",
                f"{API_BASE}/graphql",
                token,
                {"query": _OPEN_PR_FILES_QUERY, "variables": variables},
            )
        except RuntimeError as error:
            print(f"Path-overlap sweep unavailable: {error}", file=sys.stderr)
            complete = False
            break
        if not isinstance(data, dict) or data.get("errors"):
            print("Path-overlap sweep returned an error response.", file=sys.stderr)
            complete = False
            break
        connection = ((data.get("data") or {}).get("repository") or {}).get("pullRequests")
        if not isinstance(connection, dict) or not isinstance(connection.get("nodes"), list):
            print("Path-overlap sweep returned an unexpected GraphQL response.", file=sys.stderr)
            complete = False
            break
        for node in connection["nodes"]:
            if not isinstance(node, dict) or type(node.get("number")) is not int:
                complete = False
                continue
            number = node["number"]
            if number in seen_numbers:
                complete = False
            seen_numbers.add(number)
            if number == current_number or number in excluded:
                continue
            author = node.get("author") if isinstance(node.get("author"), dict) else {}
            if str(node.get("headRefName") or "").startswith("bot/") or str(
                author.get("login") or ""
            ).endswith("[bot]"):
                continue
            paths, files_complete = _sweep_node_files(node.get("files"), node.get("changedFiles"))
            if not files_complete:
                complete = False
            touched = {_normalize_repo_path(path) for path in paths}
            if files_complete:
                renamed = {
                    _normalize_repo_path(entry["path"]) for entry in node["files"]["nodes"]
                    if entry.get("changeType") == "RENAMED"
                }
                if renamed and rename_budget:
                    rename_budget -= 1
                    try:
                        touched.update(_renamed_sources(repo, number, touched, renamed, token))
                    except (RuntimeError, ValueError) as error:
                        print(f"Rename lookup incomplete on #{number}: {error}", file=sys.stderr)
                        complete = False
                elif renamed:
                    complete = False
            shared = current & touched
            if shared:
                overlaps[number] = sorted(shared.union(overlaps.get(number, ())))
        page_info = connection.get("pageInfo") or {}
        if page_info.get("hasNextPage") is False:
            break
        next_cursor = page_info.get("endCursor")
        if page_info.get("hasNextPage") is not True or not isinstance(next_cursor, str) or not next_cursor:
            complete = False
            break
        cursor = next_cursor
    else:
        print("Path-overlap sweep exceeded its page budget.", file=sys.stderr)
        complete = False
    return overlaps, complete


def _sanitize_inline(text: str, limit: int = 80) -> str:
    cleaned = " ".join(str(text).replace("`", "'").split())
    if len(cleaned) <= limit:
        return cleaned
    return cleaned[: limit - 3] + "..."


def render_duplicate_comment(
    matches: dict[int, dict[str, Any]],
    *,
    complete: bool = True,
) -> str:
    lines = [DUPLICATE_COMMENT_MARKER, "### 跨 PR 撞题检查", ""]
    if not matches:
        if complete:
            lines.append("当前没有检测到同一部法律或同路径重叠的其他开放 PR；此提示会随本 PR 更新自动刷新。")
        else:
            lines.append("本次重叠检索未完整完成，暂未能确认是否存在同一部法律或同路径重叠；后续刷新会重新核对。")
        return "\n".join(lines) + "\n"
    lines.extend(
        [
            "此 PR 打开或更新时检测到以下可能重叠的开放 PR（仅作协作提示，不阻塞合并）：",
            "",
        ]
    )
    for other in sorted(matches):
        entry = matches[other]
        reasons: list[str] = []
        statutes = entry.get("statutes") or []
        if statutes:
            reasons.append("同一部法律 " + "、".join(f"《{name}》" for name in statutes))
        shared_files = entry.get("files") or []
        if shared_files:
            shown = "、".join(f"`{_sanitize_inline(path)}`" for path in shared_files[:3])
            suffix = " 等" if len(shared_files) > 3 else ""
            reasons.append(f"同路径修改 {len(shared_files)} 个文件（{shown}{suffix}）")
        lines.append(f"- #{other}：" + "；".join(reasons))
    if not complete:
        lines.extend(["", "注意：本次重叠检索未完整完成，以上为已发现的部分结果，其余将在后续刷新中核对。"])
    lines.extend(["", "如属重复工作，请先与相关 PR 作者对齐；如各自独立，可忽略本提示。"])
    return "\n".join(lines) + "\n"


def _overlap_snapshot(pr: dict[str, Any]) -> tuple[Any, ...]:
    """Only inputs that can change the PR's title or file comparison."""
    head, base = pr.get("head") or {}, pr.get("base") or {}
    return (pr.get("number"), pr.get("title"), head.get("sha"), head.get("ref"),
            base.get("sha"), base.get("ref"), pr.get("changed_files"))


def sync_duplicate_comment(
    repo: str,
    number: int,
    matches: dict[int, dict[str, Any]],
    token: str,
    *,
    complete: bool = True,
    dry_run: bool = False,
    source_pr: dict[str, Any] | None = None,
) -> str:
    """Preserve positive evidence on incomplete sweeps and reject stale writes."""
    url = f"{API_BASE}/repos/{repo}/issues/{number}/comments?per_page=100"
    comments = _gh_paginate(url, token)
    existing: dict[str, Any] | None = None
    for comment in comments:
        if not isinstance(comment, dict):
            continue
        login = str((comment.get("user") or {}).get("login") or "")
        body = str(comment.get("body") or "")
        if login.endswith("[bot]") and body.startswith(DUPLICATE_COMMENT_MARKER):
            existing = comment
            break
    if not matches and existing is None:
        return "unchanged"
    if not complete and existing is not None:
        # A previously cleared comment contains no positive evidence to preserve.
        if not matches or existing.get("body") != render_duplicate_comment({}):
            print(f"Incomplete overlap sweep on #{number}; keeping the existing warning comment.")
            return "unchanged"
    body = render_duplicate_comment(matches, complete=complete)
    if source_pr is not None and not dry_run:
        # Manual and event jobs can overlap. Recheck after both the sweep and
        # comment pagination, before creating or replacing any reminder.
        live, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}", token)
        if (not isinstance(live, dict) or live.get("state") != "open" or live.get("draft")
                or _overlap_snapshot(live) != _overlap_snapshot(source_pr)):
            print(f"Skipping stale overlap report for #{number}.")
            return "unchanged"
    if existing is None:
        if dry_run:
            print(f"[dry-run] Would post duplicate-work warning on #{number}")
            return "dry-run"
        _gh_request(
            "POST", f"{API_BASE}/repos/{repo}/issues/{number}/comments", token, {"body": body}
        )
        print(f"Posted duplicate-work warning on #{number}")
        return "created"
    comment_id = existing.get("id")
    if str(existing.get("body") or "") == body or not isinstance(comment_id, int):
        return "unchanged"
    if dry_run:
        print(f"[dry-run] Would update duplicate-work comment {comment_id} on #{number}")
        return "dry-run"
    _gh_request(
        "PATCH", f"{API_BASE}/repos/{repo}/issues/comments/{comment_id}", token, {"body": body}
    )
    print(f"Updated duplicate-work comment on #{number}")
    return "updated"


def report_duplicate_work(
    repo: str,
    number: int,
    title: str,
    files: PrFileChanges,
    token: str,
    *,
    dry_run: bool = False,
    source_pr: dict[str, Any] | None = None,
) -> str:
    own_statutes = find_statute_ids(title)
    matches: dict[int, dict[str, Any]] = {}
    excluded: set[int] = {number}
    if own_statutes:
        for pr in fetch_open_pr_metadata(repo, token):
            other = pr["number"]
            if other == number:
                continue
            if pr["head_ref"].startswith("bot/") or str(pr.get("author") or "").endswith("[bot]"):
                excluded.add(other)
                continue
            shared = set(own_statutes) & set(find_statute_ids(pr["title"]))
            if shared:
                matches[other] = {
                    "statutes": sorted(own_statutes[law_id] for law_id in shared),
                    "files": [],
                }
    current_files = set(files.paths)
    complete = True
    if current_files:
        overlaps, complete = find_path_overlaps(
            repo, number, current_files, excluded, token
        )
        for other, shared_files in overlaps.items():
            entry = matches.setdefault(other, {"statutes": [], "files": []})
            entry["files"] = shared_files
    if source_pr is not None:
        # The current PR is excluded from the GraphQL sweep. Its own REST
        # listing can also be truncated or repeat paths across pages.
        complete = complete and files.complete_for(source_pr.get("changed_files"))
    return sync_duplicate_comment(
        repo, number, matches, token, complete=complete, dry_run=dry_run, source_pr=source_pr
    )


def govern_pr(
    repo: str,
    number: int,
    token: str,
    *,
    action: str = "",
    dry_run: bool = False,
) -> list[str]:
    """Run auto-labeling, merge-gate refresh and duplicate warning for one PR."""
    pr, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}", token)
    if not isinstance(pr, dict) or pr.get("state") != "open" or pr.get("draft"):
        print(f"Skipping PR #{number}: not an open non-draft pull request.")
        return []
    head = pr.get("head") or {}
    head_ref = str(head.get("ref") or "")
    title = str(pr.get("title") or "")
    existing = _governance_label_names(pr, context=f"PR #{number}")
    added: list[str] = []
    gate_only = action in GOVERNANCE_GATE_ONLY_ACTIONS
    if not gate_only:
        changed_files = _pr_file_changes(fetch_pr_files(repo, number, token))
        if not head_ref.startswith("bot/") and not changed_files.complete_for(
            pr.get("changed_files")
        ):
            raise RuntimeError(
                f"PR #{number} file list is incomplete: {changed_files.count} record(s), "
                f"{len(set(changed_files.destinations))} unique destination(s), "
                f"changed_files={pr.get('changed_files')!r}; refusing to classify "
                "or write merge-gate"
            )
        planned = classify_pr(changed_files.paths, existing, head_ref=head_ref)
        added = apply_labels_to_item(repo, number, planned, token, dry_run=dry_run)
    if dry_run:
        # Preview from the labels that would exist after this run without writing.
        snapshot = _merge_gate_snapshot(
            repo, number, pr, token, labels=[*existing, *added]
        )
        if snapshot is not None:
            head_sha, state, description = snapshot
            post_merge_gate(repo, head_sha, state, description, token, dry_run=True)
    else:
        reconcile_merge_gate(repo, number, token)
    if not gate_only and not head_ref.startswith("bot/"):
        report_duplicate_work(repo, number, title, changed_files, token, dry_run=dry_run, source_pr=pr)
    return added


def run_governance_event(
    event_path: Path,
    repo: str,
    token: str,
    *,
    dry_run: bool = False,
) -> list[str]:
    """Run PR governance for a pull_request_target payload file."""
    payload = json.loads(event_path.read_text(encoding="utf-8"))
    pr = payload.get("pull_request")
    number = payload.get("number")
    if not isinstance(pr, dict) or type(number) is not int or number <= 0:
        print("Event payload has no pull request; no action taken.")
        return []
    action = str(payload.get("action") or "")
    return govern_pr(repo, number, token, action=action, dry_run=dry_run)


def run_governance_item(
    repo: str,
    item_number: int,
    token: str,
    *,
    dry_run: bool = False,
) -> list[str]:
    """Run full PR governance for one pull request number."""
    return govern_pr(repo, item_number, token, action="", dry_run=dry_run)


def _backfill_members(rows: list[Any]) -> dict[str, set[int]]:
    """Group the active PR numbers by the commit whose status they share."""
    members: dict[str, set[int]] = {}
    for row in rows:
        if not isinstance(row, dict):
            raise RuntimeError("Invalid PR entry in shared-commit backfill")
        if row.get("state") in {"closed", "merged"}:
            continue
        if row.get("state") != "open" or type(row.get("draft")) is not bool:
            raise RuntimeError("Invalid PR state in shared-commit backfill")
        if row["draft"]:
            continue
        number = row.get("number")
        head = row.get("head")
        sha = head.get("sha") if isinstance(head, dict) else None
        if type(number) is not int or number <= 0 or not isinstance(sha, str) or not re.fullmatch(r"[0-9a-f]{40}", sha):
            raise RuntimeError("Invalid PR identity in shared-commit backfill")
        members.setdefault(sha, set()).add(number)
    return members


def run_merge_gate_backfill(repo: str, token: str, *, dry_run: bool = False) -> int:
    """Refresh merge-gate statuses for all open non-draft pull requests.

    Re-read siblings around each write. A second listing detects PRs that
    joined or left a shared commit during the sweep without paginating all
    open PRs for every candidate.
    """
    prs = fetch_open_pull_rows(repo, token)
    numbers: list[int] = []
    for pr in prs:
        number = pr.get("number") if isinstance(pr, dict) else None
        if type(number) is int and number > 0 and number not in numbers:
            numbers.append(number)
    count = 0
    for number in numbers:
        if reconcile_merge_gate(
            repo, number, token, dry_run=dry_run, scope_rows=prs
        ) is not None:
            count += 1
    if not dry_run and count:
        before = _backfill_members(prs)
        latest = fetch_open_pull_rows(repo, token)
        for sha, members in _backfill_members(latest).items():
            previous = before.get(sha, set())
            if previous == members or not (previous or members.intersection(numbers)):
                continue
            for number in sorted(members):
                if reconcile_merge_gate(
                    repo, number, token, scope_rows=latest, expected_head=sha
                ) is not None:
                    break
    print(f"merge-gate backfill: {count} open PRs")
    return count


_OPEN_QUERY = """
query($owner:String!, $name:String!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:40, after:$cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number headRefOid mergeable reviewDecision isCrossRepository createdAt updatedAt author { login }
        latestOpinionatedReviews(first:50) {
          pageInfo { hasNextPage }
          nodes { state submittedAt author { login __typename } commit { oid } }
        }
        reviews(last:50) {
          pageInfo { hasPreviousPage }
          nodes { state body submittedAt author { login __typename } commit { oid } }
        }
        reviewThreads(first:50) {
          pageInfo { hasNextPage }
          nodes { isResolved }
        }
        commits(last:1) { nodes { commit { oid committedDate statusCheckRollup {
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


_AUDIT_TRACK = re.compile(
    r"^- \*\*Track ([123]) [^*]+\*\*:?[ \t]+PASS"
    r"((?:[ \t\u3000。\x00]+(?![ \t\u3000。\x00/／|｜]).*)?)$"
)
_AUDIT_SIGNATURE = re.compile(r"<sub>[^<>]*</sub>")
_AUDIT_VERDICT = re.compile(r"^ {0,3}(?:\*\*|__)?VERDICT:")
_AUDIT_CONVERGED = {
    "VERDICT: CONVERGED", "**VERDICT: CONVERGED**", "__VERDICT: CONVERGED__",
    "VERDICT: **CONVERGED**", "VERDICT: __CONVERGED__",
}
# Markdown emphasis uses underscores, which are outside the status word.
_AUDIT_CONFLICT = re.compile(r"(?<![A-Z0-9a-z])(?:BLOCK|FAIL|CHANGES_REQUIRED)(?![A-Z0-9a-z])")
_AUDIT_UNVERIFIED = re.compile(r"(?<![A-Z0-9a-z])UNVERIFIED(?![A-Z0-9a-z])")
_AUDIT_ANY_CONFLICT = re.compile(r"(?<![A-Z0-9a-z])(?:BLOCK|FAIL|CHANGES_REQUIRED|UNVERIFIED)(?![A-Z0-9a-z])")
_AUDIT_TOP_BULLET = re.compile(r"^- \*\*([^*]+)\*\*(?:：[ \t]*|:[ \t]+|[ \t]+)(.*)$")
# Scan the entire suffix for objections, even when the separator isn't
# recognized by the item grammar. Only _AUDIT_TOP_BULLET can supply a pass.
_AUDIT_BOLD_KEY = re.compile(
    r"^[ \t]*(?:[-*+]|\d+[.)])[ \t]+(?:\*\*[^*]+\*\*|__(?:(?!__).)+__)"
)
# A formatted key followed by a separator is an item, even if it cannot
# supply a positive audit. Keep ordinary emphasized prose out of this rule.
_AUDIT_ANY_BULLET = re.compile(_AUDIT_BOLD_KEY.pattern + r"(?=[\W_]).*")
_AUDIT_LIST_START = re.compile(r"^ {0,3}(?:[-*+]|\d+[.)])[ \t]+(.*)$")
_V2_STATUS_MAP: dict[str, str] = {
    "PASS": "PASS",
    "通过": "PASS",
    "BLOCK": "BLOCK",
    "阻塞": "BLOCK",
    "UNVERIFIED": "UNVERIFIED",
    "未核实": "UNVERIFIED",
}
_AUDIT_V2_STATUS = re.compile(
    r"^(?:\*\*|__)?(PASS|BLOCK|UNVERIFIED|通过|阻塞|未核实)(?:\*\*|__)?(?:([ \t\u3000—–\-:：。，,/／|｜（(\x00].*)|)$"
)
_AUDIT_SLASH_BLOCK = re.compile(
    r"^[/／|｜ \t\u3000\x00]*(?:\*\*|__)?(?:BLOCK|FAIL|CHANGES_REQUIRED|阻塞)(?:\*\*|__)?(?![A-Za-z0-9])"
)
_AUDIT_SLASH_UNVERIFIED = re.compile(
    r"^[/／|｜ \t\u3000\x00]*(?:\*\*|__)?(?:UNVERIFIED|未核实)(?:\*\*|__)?(?![A-Za-z0-9])"
)
# Markdown emphasis delimits a status even when adjacent to other words.
# Only suppress a token after a clear local denial, never across clauses.
_AUDIT_ZH_STATUS = re.compile(r"(?<![^\W_])(阻塞|未核实)(?![^\W_])")
_AUDIT_ZH_DENIAL = re.compile(r"(?:不存在|未发现|没有|已排除|(?<!有)无|非)$")
# Quotes and inline filenames do not end a clause. Split before removing
# spaces so sentence-final periods and dots inside a name stay distinct.
_AUDIT_ZH_CLAUSE_BREAK = re.compile(r"[，。；！？,;!?]|\.(?![a-zA-Z0-9])")
# Modal phrases scope over the clause, regardless of the verification verb.
# A lone negative character needs a local predicate: it can also be part
# of an unrelated word (不同, 疑点) elsewhere in an affirmative rationale.
_AUDIT_ZH_QUALIFIER = re.compile(
    r"无法|无从|没法|不能|未能|尚未|并未|未曾|难以|未必|不敢|不可|不足以|是否|存疑|尚待|有待"
    r"|(?:[非不未没难否]|不是|没有)(?:确认|核实|验证|认定|断言|确定|证明|证实|说明|保证|判定)?$"
)
_AUDIT_V2_SCOPE = re.compile(r"^\*\*(?:Scope|审查范围)\*\*[:：][ \t]*(.*)$")
_AUDIT_V2_SCOPE_SPLIT = re.compile(r"[,，、]")
_AUDIT_V2_HIGH_IMPACT = re.compile(r"^\*\*(?:High-Impact|高影响基建)\*\*[:：][ \t]*(.*)$")
_AUDIT_V2_MICRO_RSI = frozenset({"**Micro-RSI**", "### Micro-RSI", "**流程改进建议**", "### 流程改进建议"})
_V2_SCOPE_PREFIXES = ("**Scope**", "**审查范围**")
_V2_HIGH_IMPACT_PREFIXES = ("**High-Impact**", "**高影响基建**")
_V2_HIGH_IMPACT_REQUIRED_VALUES = frozenset({"REQUIRED", "必查"})
_V2_DISALLOWED_HEADERS = ("**Blocking Findings**", "**阻塞项**")
_V2_CORE = frozenset({"Intent", "System", "Safety"})
_V2_TRACKS = frozenset({"S", "K", "E", "W", "G"})
_V2_HIGH_IMPACT_KEY = "High-Impact"
_V2_ALL_KEYS = _V2_CORE | _V2_TRACKS | {_V2_HIGH_IMPACT_KEY}
_V2_CORE_ALIASES: dict[str, str] = {
    "Intent": "Intent",
    "意图对齐": "Intent",
    "System": "System",
    "全系统对齐": "System",
    "Safety": "Safety",
    "安全底线": "Safety",
}
_V2_TRACK_ALIASES: dict[str, str] = {
    "S": "S",
    "法律语义": "S",
    "K": "K",
    "Lean 内核": "K",
    "Lean内核": "K",
    "E": "E",
    "工程与自动化": "E",
    "W": "W",
    "文档与站点": "W",
    "G": "G",
    "治理与协作": "G",
}
_V2_HIGH_IMPACT_ALIASES: dict[str, str] = {
    "High-Impact": _V2_HIGH_IMPACT_KEY,
    "高影响基建": _V2_HIGH_IMPACT_KEY,
}
_V2_KEY_ALIASES: dict[str, str] = {
    **_V2_CORE_ALIASES,
    **_V2_TRACK_ALIASES,
    **_V2_HIGH_IMPACT_ALIASES,
}
_AUDIT_RATIONALE_CONTENT = re.compile(r"[0-9A-Za-z\u4e00-\u9fff]")
_AUDIT_HEAD_SHA = re.compile(r"[0-9a-f]{40}")
_AUDIT_HIDDEN = re.compile(
    r"^(?: {0,3}| {0,3}(?:[-*+]|\d+[.)])[ \t]+)(?P<fence>(?P<mark>[`~])(?P=mark){2,})[^\n]*(?:\n|\Z)"
    r"[\s\S]*?(?P<fence_end>^[ \t]*(?P=fence)(?P=mark)*[ \t]*$|\Z)"
    r"|^(?: {0,3}| {0,3}(?:[-*+]|\d+[.)])[ \t]+)(?i:<(?P<code>pre|code)(?=[\s>])[^>]*>[\s\S]*?"
    r"(?P<code_end></(?P=code)[ \t]*>|\Z))[^\n]*"
    r"|(?P<comment><!--[\s\S]*?)(?P<comment_end>-->|\Z)"
    r"|^(?: {0,3}| {0,3}(?:[-*+]|\d+[.)])[ \t]+)>[^\n]*(?:\n(?![ \t]*$| {0,3}#{1,6}(?:[ \t]|$)| {0,3}(?:[-*+]|\d+[.)])[ \t]+| {0,3}[`~]{3})[^\n]+)*",
    re.MULTILINE,
)
_AUDIT_HTML_LINE = re.compile(r"^[ \t]*(?:(?:[-*+]|\d+[.)])[ \t]+)?<")
_AUDIT_INLINE_CODE_TAG = re.compile(r"(?i)<(?:pre|code)(?=[\s>])")


def _has_disallowed_html(lines: list[str]) -> bool:
    return any(_AUDIT_HTML_LINE.match(line) or _AUDIT_INLINE_CODE_TAG.search(line) for line in lines)


def _strip_list_nested_hidden(text: str) -> tuple[str, bool, bool]:
    """Detect and strip blockquotes or fenced code blocks indented inside list continuations.

    Top-level 4-space indented lines outside list context remain untouched so standalone
    indented code blocks (e.g. ``    VERDICT: CHANGES_REQUIRED``) keep non-verdict semantics.
    """
    out: list[str] = []
    in_list = False
    in_quote = False
    fence_char = ""
    fence_len = 0
    html_tag = ""
    has_example = False
    incomplete = False
    for line in text.split("\n"):
        if fence_char:
            stripped = line.strip()
            if stripped and set(stripped) == {fence_char} and len(stripped) >= fence_len:
                fence_char = ""
                fence_len = 0
            continue
        if html_tag:
            if re.search(rf"(?i)</{html_tag}[ \t]*>", line):
                html_tag = ""
            continue
        if in_quote:
            if (
                not line.strip()
                or re.match(r"^ {0,3}#{1,6}(?:[ \t]|$)", line)
                or _AUDIT_LIST_START.match(line)
                or re.match(r"^ {0,3}[`~]{3}", line)
            ):
                in_quote = False
            elif line[:1] in {" ", "\t"} or line.lstrip(" \t").startswith(">"):
                continue
            else:
                in_quote = False
        if _AUDIT_LIST_START.match(line):
            in_list = True
            out.append(line)
            continue
        if in_list:
            if not line.strip():
                out.append(line)
                continue
            if line[:1] in {" ", "\t"}:
                stripped = line.lstrip(" \t")
                fm = re.match(r"^([`~]{3,})", stripped)
                if fm:
                    has_example = True
                    fence_char = fm.group(1)[0]
                    fence_len = len(fm.group(1))
                    continue
                hm = re.match(r"(?i)^<(pre|code)(?=[\s>])[^>]*>", stripped)
                if hm:
                    has_example = True
                    tag = hm.group(1).lower()
                    if not re.search(rf"(?i)</{tag}[ \t]*>", stripped):
                        html_tag = tag
                    continue
                if stripped.startswith(">"):
                    has_example = True
                    in_quote = True
                    continue
                out.append(line)
                continue
            in_list = False
        out.append(line)
    if fence_char or html_tag:
        incomplete = True
    return ("\n".join(out), has_example, incomplete)


def _bullet_objection(text: str) -> str | None:
    """Scan all visible status tokens. A denial applies to one token only."""
    ms = _AUDIT_V2_STATUS.match(text)
    status = _V2_STATUS_MAP[ms.group(1)] if ms else None
    lead = (ms.group(2) or "").lstrip(" \t\u3000\x00") if ms else ""
    slash = status == "PASS" and lead[:1] in {"/", "／", "|", "｜"}
    if status == "BLOCK" or _AUDIT_CONFLICT.search(text) or (slash and _AUDIT_SLASH_BLOCK.match(lead)):
        return "BLOCK"
    unverified = bool(
        status == "UNVERIFIED" or _AUDIT_UNVERIFIED.search(text)
        or (slash and _AUDIT_SLASH_UNVERIFIED.match(lead))
    )
    # Search only the gap since the last token, even in a long list.
    start = 0
    for match in _AUDIT_ZH_STATUS.finditer(text):
        clause = _AUDIT_ZH_CLAUSE_BREAK.split(text[start:match.start()])[-1]
        prefix = re.sub(r"[\s*_]+", "", clause)
        start = match.end()
        denial = _AUDIT_ZH_DENIAL.search(prefix)
        if denial:
            context = prefix[:denial.start()].rstrip("：“‘「『（【《:('\"[")
            if not _AUDIT_ZH_QUALIFIER.search(context):
                continue
        if match.group(1) == "阻塞":
            return "BLOCK"
        unverified = True
    return "UNVERIFIED" if unverified else None


_AUDIT_NEXT_BLOCK = re.compile(r"^(?:(?:[-*+]|\d+[.)]|#{1,6})(?:[ \t]|$)|>|\|.*\|)")


def _bullet_text(lines: list[str], index: int, rest: str, content_indent: int) -> str:
    """Join visible prose for objections only. Positive evidence stays line-based."""
    parts = [rest]
    blank = False
    for i in range(index + 1, len(lines)):
        line = lines[i].expandtabs(4)
        text = line.lstrip(" ")
        if not text:
            blank = True
            continue
        if (
            _AUDIT_NEXT_BLOCK.match(text) or _AUDIT_VERDICT.match(text) or _AUDIT_SIGNATURE.fullmatch(text)
            or text in _AUDIT_V2_MICRO_RSI or text.startswith(_V2_SCOPE_PREFIXES + _V2_HIGH_IMPACT_PREFIXES)
        ):
            break
        if blank:
            # After a blank, lazy continuation ends. A new paragraph must
            # belong to this item and not be an indented code example.
            if not content_indent <= len(line) - len(text) < content_indent + 4:
                break
            parts.append("。")
            blank = False
        parts.append(text)
    return " ".join(parts).lstrip(" \t\u3000:：")


def _scan_visible_bullet_objections(lines: list[str]) -> tuple[bool, bool, bool]:
    """Return (block, unverified, noncanonical) independently of positive evidence."""
    has_block = has_unverified = has_noncanonical = False
    # A blank followed by four extra spaces starts code at the current
    # list depth. Ignore even bold-looking keys until the code ends.
    indents = [0]
    after_blank_or_code = False
    for index, line in enumerate(lines):
        expanded = line.expandtabs(4)
        text = expanded.lstrip(" ")
        if not text:
            after_blank_or_code = True
            continue
        indent = len(expanded) - len(text)
        # Less-indented prose can still continue the same list paragraph.
        if after_blank_or_code or _AUDIT_NEXT_BLOCK.match(text):
            while indent < indents[-1]:
                indents.pop()
        if after_blank_or_code and indent >= indents[-1] + 4:
            continue
        after_blank_or_code = False
        marker = _AUDIT_LIST_START.match(text)
        if not marker:
            continue
        indents.append(indent + marker.start(1))
        key = _AUDIT_BOLD_KEY.match(line)
        if not key:
            continue
        rest = _bullet_text(lines, index, line[key.end():], indents[-1])
        objection = _bullet_objection(rest)
        has_block |= objection == "BLOCK"
        has_unverified |= objection == "UNVERIFIED"
        if _AUDIT_ANY_BULLET.fullmatch(line) and not _AUDIT_TOP_BULLET.fullmatch(line):
            has_noncanonical = True
    return (has_block, has_unverified, has_noncanonical)


def _has_non_empty_rationale(tail: str) -> bool:
    stripped = tail.strip(" \t\u3000—–-:：。.;,，\x00")
    return bool(stripped and _AUDIT_RATIONALE_CONTENT.search(stripped))


def _audit_details(body: str, head: str) -> tuple[str | None, str | None, bool]:
    """Parse V1 (3-Track) and V2 (Core + Scope + optional High-Impact) audits.

    Returns ``(verdict, protocol, high_impact_verified)`` where ``verdict`` is:
    - ``"CONVERGED"`` when the full text contract passes (requires 40-hex ``head``),
    - ``"CHANGES_REQUIRED"`` on explicit blocking verdicts or BLOCK items,
    - ``None`` on incomplete hidden blocks or UNVERIFIED findings (unresolved),
    - ``""`` otherwise.
    """
    body = body.replace("\r\n", "\n").strip("\n")
    valid_head = bool(isinstance(head, str) and _AUDIT_HEAD_SHA.fullmatch(head))
    incomplete = has_example = False

    def hide(match: re.Match[str]) -> str:
        nonlocal incomplete, has_example
        if match["comment"]:
            incomplete |= not match["comment_end"]
            # Keep a boundary so visible fragments cannot form a marker across a comment.
            return "\x00" + "\n" * match[0].count("\n") + "\x00"
        has_example = True
        if match["fence"]:
            incomplete |= not match["fence_end"]
        elif match["code"]:
            incomplete |= not match["code_end"]
        return ""

    visible = _AUDIT_HIDDEN.sub(hide, body)
    visible, nested_example, nested_incomplete = _strip_list_nested_hidden(visible)
    has_example |= nested_example
    incomplete |= nested_incomplete
    heading = visible.partition("\n")[0].rstrip(" \t\x00")
    expected_v1 = f"### Independent 3-Track Audit (`{head}`)" if valid_head else ""
    expected_v2_headings = (
        {
            f"### Independent PR Audit (`{head}`)",
            f"### 独立 PR 审查（`{head}`）",
            f"### 独立 PR 审查 (`{head}`)",
        }
        if valid_head
        else set()
    )
    if heading.startswith("### Independent 3-Track Audit") and heading != expected_v1:
        return ("", None, False)
    if (
        heading.startswith("### Independent PR Audit")
        or heading.startswith("### 独立 PR 审查")
    ) and heading not in expected_v2_headings:
        return ("", None, False)
    if incomplete:
        return (None, None, False)

    visible_lines = [line.lstrip("\x00").rstrip(" \t\x00") for line in visible.split("\n")]
    lines = [line for line in visible_lines if line.strip()]
    if lines and _AUDIT_SIGNATURE.fullmatch(lines[-1]):
        lines.pop()
    verdicts = [line for line in lines if _AUDIT_VERDICT.match(line)]
    proto = (
        "v2"
        if (valid_head and heading in expected_v2_headings)
        else ("v1" if (valid_head and heading == expected_v1) else None)
    )
    if any(_AUDIT_CONFLICT.search(line) for line in verdicts):
        return ("CHANGES_REQUIRED", proto, False)
    if any(_AUDIT_UNVERIFIED.search(line) for line in verdicts):
        return (None, proto, False)

    if proto == "v2":
        body_lines = lines[1:-1] if (len(lines) >= 2 and lines[-1] in verdicts) else lines[1:]
        micro_indices = [i for i, line in enumerate(body_lines) if line.lstrip(" ") in _AUDIT_V2_MICRO_RSI]
        invalid = len(micro_indices) > 1 or any(body_lines[i] != body_lines[i].lstrip(" ") for i in micro_indices)
        if micro_indices:
            audit_lines = body_lines[: micro_indices[0]]
            micro_lines = body_lines[micro_indices[0] + 1 :]
        else:
            audit_lines = body_lines
            micro_lines = []

        # Check both sections before interpreting any item as positive evidence.
        has_block, has_unverified, _ = _scan_visible_bullet_objections(visible_lines)
        duplicate_item = bad_pass = False
        for line in micro_lines:
            stripped = line.lstrip(" \t")
            if (stripped.startswith(_V2_SCOPE_PREFIXES) or stripped.startswith(_V2_HIGH_IMPACT_PREFIXES)
                    or _AUDIT_ANY_BULLET.fullmatch(line)):
                invalid = True

        scope_values: list[str] = []
        hi_values: list[str] = []
        items: dict[str, str] = {}
        for line in audit_lines:
            stripped = line.lstrip(" \t")
            if stripped.startswith(_V2_SCOPE_PREFIXES):
                ms = _AUDIT_V2_SCOPE.fullmatch(line)
                if ms:
                    scope_values.append(ms.group(1).strip())
                else:
                    invalid = True
            elif stripped.startswith(_V2_HIGH_IMPACT_PREFIXES):
                mh = _AUDIT_V2_HIGH_IMPACT.fullmatch(line)
                if mh:
                    hi_values.append(mh.group(1).strip())
                else:
                    invalid = True
            elif stripped.startswith(_V2_DISALLOWED_HEADERS):
                invalid = True
            elif _AUDIT_ANY_BULLET.fullmatch(line) or stripped.startswith(("- **", "* **", "+ **")):
                mb_top = _AUDIT_TOP_BULLET.fullmatch(line)
                if not mb_top:
                    # Explicit objections on noncanonical items were scanned above.
                    # Preserve the fallback for malformed or unclosed bold labels.
                    if not _AUDIT_BOLD_KEY.match(line):
                        objection = _bullet_objection(stripped)
                        has_block |= objection == "BLOCK"
                        has_unverified |= objection == "UNVERIFIED"
                    invalid = True
                    continue
                key = _V2_KEY_ALIASES.get(mb_top.group(1).strip())
                rest = mb_top.group(2).strip()
                ms = _AUDIT_V2_STATUS.match(rest)
                if not ms:
                    invalid = True
                    continue
                status = _V2_STATUS_MAP[ms.group(1)]
                if status == "PASS":
                    tail = ms.group(2) or ""
                    lead = tail.lstrip(" \t\u3000\x00")
                    if lead[:1] in {"/", "／", "|", "｜"} or not _has_non_empty_rationale(tail):
                        bad_pass = True
                if key is None:
                    invalid = True
                elif key in items:
                    duplicate_item = True
                else:
                    items[key] = status

        if has_block:
            return ("CHANGES_REQUIRED", "v2", False)
        if has_unverified:
            return (None, "v2", False)
        if (
            not valid_head
            or has_example
            or invalid
            or duplicate_item
            or bad_pass
            or len(verdicts) != 1
            or verdicts[0] not in _AUDIT_CONVERGED
            or lines[-1] != verdicts[0]
            or _has_disallowed_html(lines)
            or len(scope_values) != 1
            or len(hi_values) > 1
        ):
            return ("", "v2", False)

        raw_tokens = [tok.strip() for tok in _AUDIT_V2_SCOPE_SPLIT.split(scope_values[0])]
        norm_tokens = [_V2_TRACK_ALIASES.get(tok) for tok in raw_tokens]
        if (
            not norm_tokens
            or any(tok is None for tok in norm_tokens)
            or len(norm_tokens) != len(set(norm_tokens))
        ):
            return ("", "v2", False)
        declared_scope = {tok for tok in norm_tokens if tok is not None}

        hi_declared = False
        if hi_values:
            if hi_values[0] not in _V2_HIGH_IMPACT_REQUIRED_VALUES:
                return ("", "v2", False)
            hi_declared = True

        expected_keys = set(_V2_CORE) | declared_scope | ({_V2_HIGH_IMPACT_KEY} if hi_declared else set())
        if set(items.keys()) == expected_keys and all(st == "PASS" for st in items.values()):
            return ("CONVERGED", "v2", hi_declared)
        return ("", "v2", False)

    if proto == "v1":
        v1_has_block, v1_has_unverified, v1_has_noncanonical_bullet = _scan_visible_bullet_objections(visible_lines)
        if v1_has_block:
            return ("CHANGES_REQUIRED", "v1", False)
        if v1_has_unverified:
            return (None, "v1", False)
        if (
            not valid_head
            or has_example
            or v1_has_noncanonical_bullet
            or len(verdicts) != 1
            or verdicts[0] not in _AUDIT_CONVERGED
            or lines[-1] != verdicts[0]
            or _has_disallowed_html(lines)
        ):
            return ("", "v1", False)
        tracks = [line for line in lines[1:-1] if line.startswith("- **Track ")]
        if len(tracks) == 3 and all(
            (match := _AUDIT_TRACK.fullmatch(line)) and match[1] == str(track)
            and not _AUDIT_ANY_CONFLICT.search(match[2])
            for track, line in enumerate(tracks, 1)
        ):
            return ("CONVERGED", "v1", False)
        return ("", "v1", False)

    return ("", None, False)


def _audit_verdict(body: str, head: str) -> str | None:
    """Recognize a full-SHA V1 or V2 independent audit and return its verdict."""
    return _audit_details(body, head)[0]


def _high_impact_needed(files: list[str] | None, files_complete: bool | None) -> bool | None:
    """Return True if any path is high-impact, False if complete and none match, else None."""
    if files and any(is_high_impact_infra_path(path) for path in files):
        return True
    if files is not None and files_complete is True:
        return False
    return None


def evaluate_high_impact_audit(pr: dict[str, Any]) -> str:
    """Verify V2 High-Impact coverage against PR paths while preserving unknown state."""
    if pr.get("high_impact_audit"):
        return str(pr["high_impact_audit"])
    text_converged = pr.get("independent_audit_text_converged")
    if text_converged is None:
        text_converged = pr.get("independent_converged_head") is True
    if pr.get("independent_audit_protocol") != "v2" or not text_converged:
        return "NOT_APPLICABLE"
    if pr.get("independent_audit_high_impact_verified") is True:
        return "VERIFIED"
    needed = _high_impact_needed(pr.get("files"), pr.get("files_complete"))
    if needed is True:
        return "MISSING"
    if needed is False:
        return "NOT_REQUIRED"
    return "UNKNOWN"


def _evaluate_head_reviews(
    node: dict[str, Any],
    author: str | None,
    *,
    high_impact_needed: bool | None = None,
) -> tuple[bool, bool, str | None, bool, str, bool]:
    """Evaluate per-reviewer head audits with High-Impact applicability and objection tracking.

    Returns ``(converged, text_converged, protocol, high_impact_verified, high_impact_audit, has_objection)``.
    ``has_objection`` is fail-closed (True) whenever review history is incomplete or any
    non-author reviewer has an uncleared objection / CHANGES_REQUESTED on the current HEAD.
    """
    reviews = node.get("reviews") or {}
    head = node.get("headRefOid")
    if (
        not author or not isinstance(head, str) or not _AUDIT_HEAD_SHA.fullmatch(head)
        or (reviews.get("pageInfo") or {}).get("hasPreviousPage") is not False
        or not isinstance(reviews.get("nodes"), list)
        or not all(isinstance(r, dict) and r.get("state") for r in reviews["nodes"])
    ):
        return (False, False, None, False, "NOT_APPLICABLE", True)

    # Ordinary follow-ups supersede old positive evidence but leave explicit objections active.
    latest: dict[str, tuple[str, str | None, str | None, bool]] = {}
    # Maps unresolved reviewer key -> True when a V2 High-Impact review is required to clear it.
    unresolved: dict[str, bool] = {}
    for review in reviews.get("nodes", []):
        reviewer = review.get("author") or {}
        login = reviewer.get("login")
        state = review["state"]
        if (
            reviewer.get("__typename") != "User" or not login or login.casefold() == author.casefold()
            or _is_ignored_bot_login(login)
            or state == "PENDING" or (review.get("commit") or {}).get("oid") != head
        ):
            continue
        key = login.casefold()
        # Parse an audit independently of the formal approval bit.
        if state in ("COMMENTED", "APPROVED"):
            verdict, proto, hi_ok = _audit_details(review.get("body") or "", head)
        else:
            verdict, proto, hi_ok = ("", None, False)
        latest[key] = (state, verdict, proto, hi_ok)
        if verdict is None or verdict == "CHANGES_REQUIRED":
            needs_v2_hi = unresolved.get(key, False) or (proto == "v2" and high_impact_needed is not False)
            unresolved[key] = needs_v2_hi
        elif verdict == "CONVERGED":
            needs_v2_hi = unresolved.get(key, False)
            if needs_v2_hi:
                # A V2 objection on a high-impact or unknown-files PR cannot be downgraded/cleared
                # by V1 or by a V2 audit omitting High-Impact.
                if proto == "v2" and (hi_ok or high_impact_needed is False):
                    unresolved.pop(key, None)
            elif proto == "v1" or hi_ok or high_impact_needed is False:
                unresolved.pop(key, None)

    if unresolved or any(state == "CHANGES_REQUESTED" for state, _, _, _ in latest.values()):
        return (False, False, None, False, "NOT_APPLICABLE", True)

    converged_entries = [(proto, hi_ok) for _, verdict, proto, hi_ok in latest.values() if verdict == "CONVERGED"]
    if not converged_entries:
        return (False, False, None, False, "NOT_APPLICABLE", False)

    # A legacy audit from another reviewer cannot erase verified high-impact evidence.
    if any(hi_ok for _, hi_ok in converged_entries):
        return (True, True, "v2", True, "VERIFIED", False)
    if any(proto == "v1" for proto, _ in converged_entries):
        return (True, True, "v1", False, "NOT_APPLICABLE", False)
    if high_impact_needed is False:
        return (True, True, "v2", False, "NOT_REQUIRED", False)
    if high_impact_needed is True:
        return (False, True, "v2", False, "MISSING", False)
    return (False, True, "v2", False, "UNKNOWN", False)


def _independent_audit_state(
    node: dict[str, Any],
    author: str | None,
    *,
    high_impact_needed: bool | None = None,
) -> tuple[bool, bool, str | None, bool, str]:
    """Evaluate per-reviewer head audits with High-Impact applicability."""
    return _evaluate_head_reviews(node, author, high_impact_needed=high_impact_needed)[:5]


def _independent_converged_head(
    node: dict[str, Any],
    author: str | None,
    *,
    high_impact_needed: bool | None = None,
) -> bool:
    return _independent_audit_state(node, author, high_impact_needed=high_impact_needed)[0]


def _required_checks_failed(context_nodes: list[dict[str, Any]]) -> bool:
    """Only classify one settled, unambiguous result per required check."""
    required = {"verify", "verify-national"}
    runs = [c for c in context_nodes if c.get("name") in required]
    if len(runs) != len(required) or {c["name"] for c in runs} != required:
        return False
    failures = {"FAILURE", "TIMED_OUT"}
    outcomes = {c.get("conclusion") for c in runs}
    return (
        all(c.get("status") == "COMPLETED" for c in runs)
        and outcomes <= failures | {"SUCCESS"}
        and bool(outcomes & failures)
    )


def _review_metadata(
    node: dict[str, Any],
    *,
    files: list[str] | None = None,
    files_complete: bool | None = None,
) -> dict[str, Any]:
    if not node.get("latestOpinionatedReviews") or not node.get("commits"):
        minimal: dict[str, Any] = {"mergeable": node["mergeable"]}
        if isinstance(node.get("isCrossRepository"), bool):
            minimal["is_cross_repository"] = node["isCrossRepository"]
        if isinstance(node.get("createdAt"), str):
            minimal["created_at"] = node["createdAt"]
        if isinstance(node.get("updatedAt"), str):
            minimal["updated_at"] = node["updatedAt"]
        return minimal
    reviews = node["latestOpinionatedReviews"]
    author = (node.get("author") or {}).get("login")
    opinions = [
        r for r in reviews["nodes"]
        if r.get("author")
        and r["author"]["__typename"] == "User"
        and not _is_ignored_bot_login(r["author"].get("login"))
        and (not author or r["author"]["login"].casefold() != author.casefold())
    ]
    approvals = [r for r in opinions if r["state"] == "APPROVED"]
    commits = node["commits"]["nodes"]
    commit_obj = (commits[-1].get("commit") if commits and isinstance(commits[-1], dict) else None) or {}
    rollup_present = "statusCheckRollup" in commit_obj
    rollup = commit_obj.get("statusCheckRollup") if rollup_present else None
    contexts = (rollup or {}).get("contexts", {}) if isinstance(rollup, dict) else {}
    context_nodes = [c for c in contexts.get("nodes", []) if isinstance(c, dict)]
    checks = {
        c["name"] for c in context_nodes
        if c.get("status") == "COMPLETED" and c.get("conclusion") == "SUCCESS" and "name" in c
    }
    complete = isinstance(rollup, dict) and (contexts.get("pageInfo") or {}).get("hasNextPage") is False
    passed = complete and {"verify", "verify-national"} <= checks and rollup.get("state") == "SUCCESS"

    has_action_required = isinstance(rollup, dict) and (
        rollup.get("state") == "ACTION_REQUIRED"
        or any(
            c.get("conclusion") == "ACTION_REQUIRED" or c.get("status") == "ACTION_REQUIRED"
            for c in context_nodes
        )
    )
    head_oid = node.get("headRefOid")
    valid_head_oid = isinstance(head_oid, str) and bool(head_oid)
    commit_matches_head = valid_head_oid and commit_obj.get("oid") == head_oid
    if has_action_required:
        checks_detail = "ACTION_REQUIRED"
    elif passed:
        checks_detail = "SUCCESS"
    elif (complete and commit_matches_head and _AUDIT_HEAD_SHA.fullmatch(head_oid)
          and rollup.get("state") == "FAILURE" and _required_checks_failed(context_nodes)):
        checks_detail = "FAILURE"
    elif rollup_present and (
        rollup is None
        or (
            isinstance(rollup, dict)
            and not context_nodes
            and contexts.get("pageInfo", {}).get("hasNextPage") is False
        )
    ):
        checks_detail = "MISSING"
    elif rollup_present and isinstance(rollup, dict):
        checks_detail = "OTHER"
    else:
        checks_detail = "UNKNOWN"

    changes_requested = node["reviewDecision"] == "CHANGES_REQUESTED" or any(
        r["state"] == "CHANGES_REQUESTED" for r in opinions
    )
    resolved_files_complete = (True if files_complete is None else bool(files_complete)) if files is not None else files_complete
    hi_needed = _high_impact_needed(files, resolved_files_complete)
    opinions_complete = reviews.get("pageInfo", {}).get("hasNextPage") is False

    head_converged, head_text_converged, head_proto, head_hi_verified, head_hi_state, head_has_objection = (
        _evaluate_head_reviews(node, author, high_impact_needed=hi_needed)
    )
    if not changes_requested and opinions_complete:
        converged, text_converged, proto, hi_verified, hi_state = (
            head_converged, head_text_converged, head_proto, head_hi_verified, head_hi_state
        )
    else:
        converged, text_converged, proto, hi_verified, hi_state = (False, False, None, False, "NOT_APPLICABLE")

    all_cr_reviews = [
        r for r in reviews["nodes"]
        if r.get("state") == "CHANGES_REQUESTED"
        and not _is_ignored_bot_login((r.get("author") or {}).get("login"))
    ]
    cr_all_stale_sha = (
        opinions_complete
        and valid_head_oid
        and bool(all_cr_reviews)
        and all(
            isinstance((r.get("commit") or {}).get("oid"), str)
            and _AUDIT_HEAD_SHA.fullmatch(r["commit"]["oid"])
            and (r.get("commit") or {}).get("oid") != head_oid
            for r in all_cr_reviews
        )
    )
    # Bind the new triage buckets to the commit supplying both the CI rollup and
    # revision time, without changing the existing review_stage contract.
    stale_changes_requested_only = bool(
        changes_requested and cr_all_stale_sha and not head_has_objection and commit_matches_head
    )

    cr_times: list[datetime] = []
    cr_times_complete = bool(all_cr_reviews)
    for r in all_cr_reviews:
        dt = _parse_iso_dt(r.get("submittedAt"))
        if dt is None or dt.tzinfo is None:
            cr_times_complete = False
            break
        cr_times.append(dt.astimezone(timezone.utc))
    latest_cr_at = (
        max(cr_times).replace(microsecond=0).isoformat().replace("+00:00", "Z")
        if cr_times_complete and cr_times
        else None
    )

    head_commit_dt = _parse_iso_dt(commit_obj.get("committedDate")) if commit_matches_head else None
    head_revised_at = (
        head_commit_dt.astimezone(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
        if head_commit_dt is not None and head_commit_dt.tzinfo is not None
        else None
    )

    meta: dict[str, Any] = {
        "mergeable": node["mergeable"],
        "approval_seen": bool(approvals),
        "approved_head": opinions_complete and any(
            (r.get("commit") or {}).get("oid") == head_oid for r in approvals
        ),
        "changes_requested": changes_requested,
        "stale_changes_requested_only": stale_changes_requested_only,
        "has_current_head_objection": head_has_objection,
        "current_head_audit_converged": head_converged,
        "independent_converged_head": converged,
        "independent_audit_text_converged": text_converged,
        "independent_audit_protocol": proto,
        "independent_audit_high_impact_verified": hi_verified,
        "checks": "SUCCESS" if passed else "RECHECK",
        "checks_detail": checks_detail,
    }
    if latest_cr_at is not None:
        meta["latest_changes_requested_at"] = latest_cr_at
    if head_revised_at is not None:
        meta["head_revised_at"] = head_revised_at
    if isinstance(node.get("isCrossRepository"), bool):
        meta["is_cross_repository"] = node["isCrossRepository"]
    if isinstance(node.get("createdAt"), str):
        meta["created_at"] = node["createdAt"]
    if isinstance(node.get("updatedAt"), str):
        meta["updated_at"] = node["updatedAt"]
    if "reviewThreads" in node:
        rt = node.get("reviewThreads")
        if (
            isinstance(rt, dict)
            and (rt.get("pageInfo") or {}).get("hasNextPage") is False
            and isinstance(rt.get("nodes"), list)
            and all(isinstance(t, dict) and type(t.get("isResolved")) is bool for t in rt["nodes"])
        ):
            meta["unresolved_review_threads"] = sum(
                1 for t in rt["nodes"] if not t["isResolved"]
            )
            meta["review_threads_complete"] = True
        else:
            meta["unresolved_review_threads"] = None
            meta["review_threads_complete"] = False
    if hi_state != "NOT_APPLICABLE":
        meta["high_impact_audit"] = hi_state
    if files is not None:
        meta["files"] = list(files)
        meta["files_complete"] = bool(resolved_files_complete)
    return meta


def _fetch_open_pr_nodes(repo: str, token: str) -> dict[tuple[int, str], dict[str, Any]]:
    """Read raw open PR GraphQL nodes in batches, keyed by PR number and head SHA."""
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
                result[(number, head)] = node
        if page_info.get("hasNextPage") is not True:
            break
        cursor = page_info.get("endCursor")
        if not isinstance(cursor, str) or not cursor or cursor in seen_cursors:
            break
        seen_cursors.add(cursor)
    return result


def _fetch_open_pr_mergeability(repo: str, token: str) -> dict[tuple[int, str], dict[str, Any]]:
    """Read known mergeability in batches, keyed by PR number and head SHA."""
    return {key: _review_metadata(node) for key, node in _fetch_open_pr_nodes(repo, token).items()}


def _infer_rest_cross_repository(pr: dict[str, Any], repo: str) -> bool | None:
    head = pr.get("head")
    if not isinstance(head, dict) or "repo" not in head:
        return None
    head_repo = head.get("repo")
    if head_repo is None:
        return True
    if isinstance(head_repo, dict) and isinstance(head_repo.get("full_name"), str) and head_repo["full_name"]:
        return head_repo["full_name"].casefold() != repo.casefold()
    return None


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

    pr_nodes = _fetch_open_pr_nodes(repo, token) if raw_open_prs else {}
    file_fetches = 0
    open_prs_out: list[dict[str, Any]] = []
    for pr in {p["number"]: p for p in raw_open_prs}.values():
        files: list[str] = []
        files_complete = False
        if file_fetches < max_pr_file_fetches:
            changes = _pr_file_changes(fetch_pr_files(repo, int(pr["number"]), token))
            files = changes.paths
            # REST caps records, not the number of paths touched by renames.
            expected = pr.get("changed_files", changes.count)
            files_complete = changes.count < 3000 and changes.complete_for(expected)
            file_fetches += 1
        node = pr_nodes.get((pr["number"], (pr.get("head") or {}).get("sha")))
        meta = (
            _review_metadata(node, files=files, files_complete=files_complete)
            if node is not None
            else {"mergeable": "UNKNOWN", "files": files, "files_complete": files_complete}
        )
        rest_extras: dict[str, Any] = {}
        if "created_at" not in meta and isinstance(pr.get("created_at"), str):
            rest_extras["created_at"] = pr["created_at"]
        if "updated_at" not in meta and isinstance(pr.get("updated_at"), str):
            rest_extras["updated_at"] = pr["updated_at"]
        if "is_cross_repository" not in meta:
            cross_repo = _infer_rest_cross_repository(pr, repo)
            if cross_repo is not None:
                rest_extras["is_cross_repository"] = cross_repo
        open_prs_out.append(
            {
                "number": pr["number"],
                "title": pr.get("title", ""),
                "draft": bool(pr.get("draft", False)),
                **rest_extras,
                **meta,
                "author": (pr.get("user") or {}).get("login") or "unknown",
                "url": pr.get("html_url", ""),
                "labels": _extract_label_names(pr),
                "files": files,
                "files_complete": files_complete,
            }
        )

    merged_out: list[dict[str, Any]] = []
    for pr in merged_recent:
        files = []
        if file_fetches < max_pr_file_fetches + 20:
            files = _pr_file_changes(fetch_pr_files(repo, int(pr["number"]), token)).paths
            file_fetches += 1
        merged_out.append(
            {
                "number": pr["number"],
                "title": pr.get("title", ""),
                "merged_at": pr.get("merged_at"),
                "author": (pr.get("user") or {}).get("login") or "unknown",
                "url": pr.get("html_url", ""),
                "labels": _extract_label_names(pr),
                "files": files,
            }
        )

    open_issues_out = [
        {
            "number": issue["number"],
            "title": issue.get("title", ""),
            "author": (issue.get("user") or {}).get("login") or "unknown",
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
    parser.add_argument(
        "--input-json", type=Path,
        help=f"Read snapshot JSON offline. Timestamp format: {_SNAPSHOT_TIMESTAMP_FORMAT}.",
    )
    parser.add_argument("--output", type=Path, help="Write Markdown digest to path (defaults to stdout)")
    parser.add_argument("--json-out", type=Path, help="Optionally write structured metrics JSON")
    parser.add_argument("--baseline", type=Path, help="Compare queues with an earlier --json-out for the same repository")
    parser.add_argument("--max-pr-file-fetches", type=int, default=40, help="Cap live PR file-list API fetches")
    parser.add_argument("--triage-event", type=Path, help="Run GitHub Actions event triage from GITHUB_EVENT_PATH")
    parser.add_argument("--event-name", default="", help="GitHub Actions event name (issues / schedule)")
    parser.add_argument("--triage-item", type=int, help="Run triage on a single Issue or PR number")
    parser.add_argument("--governance-event", type=Path, help="Run PR governance from a GITHUB_EVENT_PATH payload")
    parser.add_argument("--governance-item", type=int, help="Run PR governance for one pull request number")
    parser.add_argument(
        "--merge-gate-backfill",
        action="store_true",
        help="Refresh merge-gate statuses for all open non-draft pull requests",
    )
    parser.add_argument("--dry-run", action="store_true", help="Do not mutate GitHub labels, comments or statuses")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)

    if args.baseline:
        if (
            args.triage_event is not None
            or args.triage_item is not None
            or args.governance_event is not None
            or args.governance_item is not None
            or args.merge_gate_backfill
        ):
            parser.error("--baseline is for digest mode only")
        try:
            for output in (args.output, args.json_out):
                if output and output.exists() and output.samefile(args.baseline):
                    parser.error("write --output and --json-out separately from --baseline")
            previous = json.loads(args.baseline.read_text(encoding="utf-8"))
        except (OSError, ValueError) as error:
            parser.error(f"--baseline: {error}")

    governance_modes = [
        args.governance_event is not None,
        args.governance_item is not None,
        args.merge_gate_backfill,
    ]
    if any(governance_modes):
        if sum(governance_modes) != 1:
            parser.error("choose only one of --governance-event, --governance-item, --merge-gate-backfill")
        if args.triage_event is not None or args.triage_item is not None:
            parser.error("triage and governance modes cannot be combined")
        if args.governance_item is not None and args.governance_item <= 0:
            parser.error("--governance-item must be a positive pull request number")
        token = _resolve_github_token()
        if args.governance_event is not None:
            run_governance_event(args.governance_event, args.repo, token, dry_run=args.dry_run)
        elif args.governance_item is not None:
            run_governance_item(args.repo, args.governance_item, token, dry_run=args.dry_run)
        else:
            run_merge_gate_backfill(args.repo, token, dry_run=args.dry_run)
        return 0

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
            try:
                if _parse_snapshot_timestamp(snapshot.get("generated_at"), "generated_at") is None:
                    raise ValueError("queue snapshot needs generated_at with timezone")
                _validate_open_items(snapshot.get("open_prs"), snapshot.get("open_issues"))
            except ValueError as error:
                parser.error(f"--input-json {args.input_json}: {error}")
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

    try:
        metrics = compute_rsi_metrics(snapshot, window_hours=args.hours)
    except (SnapshotTimestampError, TransitionWindowError) as exc:
        parser.error(f"{args.input_json}: {exc}" if args.input_json else str(exc))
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
