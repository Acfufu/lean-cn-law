#!/usr/bin/env python3
"""Deterministic RSI Governance Digest and Issue/PR Auto-Triage engine for lean-cn-law.

Pure Python 3.12 standard library (zero extra dependencies, zero extra secrets).

Two primary modes:
1. Owner 3-minute RSI Governance Digest (default):
   Inspects open PRs/Issues, recent merged PRs (default last 24h), file-hotspot
   churn across PRs, single-article claim/PR spam ratios, and high-priority
   `needs-decision` / `needs-legal-review` queues to output a concise
   Markdown digest (and optional JSON summary).

   Examples:
     python3 scripts/repo_rsi_digest.py --repo lean-cn-law/lean-cn-law --hours 24
     python3 scripts/repo_rsi_digest.py --input-json snapshot.json --output digest.md
     python3 scripts/repo_rsi_digest.py --baseline previous.json --json-out current.json

2. GitHub Event Auto-Triage (`--triage-event` / `--triage-item`):
   Used by `.github/workflows/triage-and-label.yml` with built-in GITHUB_TOKEN.
   Parses YAML Issue Forms and paginated PR changed-file lists to non-destructively
   apply missing `dept:*`, `kind:*`, `high-impact`, `needs-decision`, and
   `needs-legal-review` labels without ever overwriting manual maintainer edits.

3. PR Governance (`--governance-event` / `--governance-item` / `--merge-gate-backfill` / `--duplicates-backfill`):
   Used by `.github/workflows/pr-governance.yml` with built-in GITHUB_TOKEN.
   Applies the same path-based labels on PR events, keeps the `merge-gate` commit
   status in sync with blocking labels (`needs-legal-review`, `needs-decision`,
   `do-not-merge`, plus fail-closed legacy `needs-owner-decision`) and maintains
   one idempotent warning comment about other open PRs covering the same statute
   or overlapping files.
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from collections.abc import Sequence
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

# Standardized orthogonal work-type labels (`kind:*`)
KIND_CORPUS = "kind:corpus"
KIND_FORMALIZATION = "kind:formalization"
KIND_DEFECT = "kind:defect"
KIND_LEGAL_REVIEW = "kind:legal-review"
KIND_INFRA = "kind:infra"
KIND_BUG = "kind:bug"
KIND_LABELS: tuple[str, ...] = (
    KIND_CORPUS,
    KIND_FORMALIZATION,
    KIND_DEFECT,
    KIND_LEGAL_REVIEW,
    KIND_INFRA,
    KIND_BUG,
)

# High-signal governance, priority, and entry labels
LABEL_DECISION = "needs-decision"
LEGACY_OWNER_DECISION = "needs-owner-decision"
LABEL_OWNER_DECISION = LABEL_DECISION
LABEL_LEGAL_REVIEW = "needs-legal-review"
LABEL_DO_NOT_MERGE = "do-not-merge"
LABEL_HIGH_IMPACT = "high-impact"
LABEL_GOOD_FIRST_REVIEW = "good-first-review"
BLOCKING_LABELS: tuple[str, ...] = (
    LABEL_LEGAL_REVIEW,
    LABEL_DECISION,
    LABEL_DO_NOT_MERGE,
)
# Fail-closed backward compatibility while transitioning from `needs-owner-decision`
LEGACY_BLOCKING_LABELS: tuple[str, ...] = (LEGACY_OWNER_DECISION,)

# Canonical 19-label orthogonal taxonomy (single source of truth for docs & migration)
REPO_LABEL_SPECS: tuple[dict[str, str], ...] = (
    # Axis 1: Blocking gates & priority attention (4)
    {
        "name": LABEL_LEGAL_REVIEW,
        "color": "B60205",
        "description": "硬阻塞：涉及实质法理定性、条文口径分歧或漏洞归类，需法学背景维护者裁断",
    },
    {
        "name": LABEL_DECISION,
        "color": "5319E7",
        "description": "硬阻塞：涉及方向路线、核心门禁、公开定性或兼容承诺，需维护者与负责人团队共决",
    },
    {
        "name": LABEL_DO_NOT_MERGE,
        "color": "D93F0B",
        "description": "硬阻塞：人工明确暂停合入，须解决原帖恢复条件并移除本标签后再合并",
    },
    {
        "name": LABEL_HIGH_IMPACT,
        "color": "FBCA04",
        "description": "高影响基建：改动内核、CI、核心门禁或官方 Skill，须走非作者独立审查并优先合入",
    },
    # Axis 2: Eight PRC legal departments (8)
    {"name": "dept:constitutional", "color": "C5DEF5", "description": "部门法：宪法及宪法相关法"},
    {"name": "dept:civil-commercial", "color": "BFDADC", "description": "部门法：民法商法"},
    {"name": "dept:administrative", "color": "D4C5F9", "description": "部门法：行政法"},
    {"name": "dept:economic", "color": "C2E0C6", "description": "部门法：经济法"},
    {"name": "dept:social", "color": "FEF2C0", "description": "部门法：社会法"},
    {"name": "dept:ecological", "color": "BFE5BF", "description": "部门法：生态环境法"},
    {"name": "dept:criminal", "color": "F9D0C4", "description": "部门法：刑法"},
    {"name": "dept:procedural", "color": "E9D8FD", "description": "部门法：诉讼与非诉讼程序法"},
    # Axis 3: Work type (6)
    {
        "name": KIND_CORPUS,
        "color": "0E8A16",
        "description": "工作类型：官方语料收录、校对与版本索引",
    },
    {
        "name": KIND_FORMALIZATION,
        "color": "1D76DB",
        "description": "工作类型：法条 Lean 4 语义建模、证明与 NormVerify 逐条核验",
    },
    {
        "name": KIND_DEFECT,
        "color": "E11D48",
        "description": "工作类型：高价值法律漏洞反例、跨法冲突与修法建议",
    },
    {
        "name": KIND_LEGAL_REVIEW,
        "color": "006B75",
        "description": "工作类型：零代码法学复核、条文解读与实务案例校准",
    },
    {
        "name": KIND_INFRA,
        "color": "475569",
        "description": "工作类型：Lean 内核、CI 验证引擎、自动化脚本、文档站点与治理基建",
    },
    {
        "name": KIND_BUG,
        "color": "DC2626",
        "description": "工作类型：明确的编译、脚本、CI 或站点工程故障",
    },
    # Axis 4: Contributor entry (1)
    {
        "name": LABEL_GOOD_FIRST_REVIEW,
        "color": "7057FF",
        "description": "新手入口：边界清晰、适合法学或社区新贡献者首次上手的复核任务",
    },
)
MERGE_GATE_CONTEXT = "merge-gate"
DUPLICATE_COMMENT_MARKER = "<!-- pr-governance:duplicates -->"
BATCH_NUDGE_COMMENT_MARKER = "<!-- pr-governance:batch-nudge -->"
BATCH_NUDGE_MIN_BURST = 5
MAX_DUPLICATE_SWEEP_PAGES = 20
MAX_EXTRA_PR_FILE_PAGES = 30
MAX_EXTRA_PAGES_PER_PR = 15
MAX_GITHUB_PR_FILES_CAP = 3000
MAX_COVERAGE_BLOB_FETCHES = 60
MAX_COVERAGE_BLOB_BATCH = 25
MAX_COVERAGE_BLOB_BYTES = 512_000
LARGE_STATUTE_ARTICLE_THRESHOLD = 50
MAX_BROAD_STATUTE_REFS = 5
GOVERNANCE_GATE_ONLY_ACTIONS: frozenset[str] = frozenset({"labeled", "unlabeled"})

# Shared multi-contributor app accounts submit real human-delegated PRs, so
# they stay in duplicate checks and are never collapsed as a single human author.
SHARED_CONTRIBUTOR_BOT_LOGINS: frozenset[str] = frozenset(
    {
        "lean-cn-law-agent",
        "lean-cn-law-agent[bot]",
    }
)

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
STALE_RELAY_HOURS = 6
TRANSITION_EXPIRY_WARNING_DAYS = 7
_HTML_COMMENT_RE = re.compile(r"<!--[\s\S]*?-->")
_NUDGE_MARKER_PREFIX = "<!-- lean-cn-law-draft-nudge:v1"
_BOT_COMMENT_LOGINS: frozenset[str] = IGNORED_BOT_LOGINS | frozenset(
    {
        "dependabot",
        "dependabot[bot]",
        "renovate",
        "renovate[bot]",
    }
)
# Shared with the reminder. Require a live dependency declaration, not just a PR reference.
DRAFT_DEPENDENCY_RE = re.compile(
    r"(?:(?<!不再)(?<!无需)(?<!不用)(?<!不必)(?<!不)(?<!解除)(?:等待(?:\s*(?:前置(?:依赖)?|上游))?|前置依赖)"
    r"|(?<!no longer )(?<!not )\b(?:depends\s+on|blocked\s+by|waiting\s+for)\b)"
    r"\s*(?:PR\s*)?#\d+(?!\d)"
    r"(?![ \t]*(?:(?:合入|合并)[ \t]*)?(?:[,，(（:：-][ \t]*)?"
    r"(?:已(?:合入|合并|解除|解决)|(?:already\s+)?(?:merged|resolved)\b))",
    re.IGNORECASE,
)
_DRAFT_RESERVED_RE = re.compile(
    r"负控|(?<![A-Za-z0-9])negative[\s_-]+control(?![A-Za-z0-9])|请勿接管|勿接管|保留草稿|开发中勿"
    r"|(?<![A-Za-z0-9])do[\s-]+not[\s-]+(?:take[\s-]*over|(?:mark[\s-]+)?ready|merge)(?![A-Za-z0-9])"
    r"|(?<![A-Za-z0-9])keep[\s-]+draft(?![A-Za-z0-9])|(?<![A-Za-z0-9])wip(?![A-Za-z0-9])"
    + "|" + DRAFT_DEPENDENCY_RE.pattern,
    re.IGNORECASE,
)
_AUTHOR_SCHEDULE_RE = re.compile(
    r"明晚|明天|后天|周末|下周|稍后|晚点|晚些|抽空|有空再|我来改|我来修|我会改|我会修|自己改|自己修|自行处理|请勿接管|勿接管"
    r"|(?<![A-Za-z0-9])(?:will\s+(?:fix|update|address|revise)|tomorrow|tonight|this\s+weekend|next\s+week|later\s+today"
    r"|do[\s-]+not[\s-]+take[\s-]*over)(?![A-Za-z0-9])",
    re.IGNORECASE,
)
TRANSITION_WINDOW_FILES: tuple[tuple[str, str], ...] = ()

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
# Kept separate from CONSTITUTIONAL_PATHS so routine infra PRs get `high-impact`
# without auto-spamming `needs-decision`, while remaining auditable for non-author convergence.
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
    r"|needs-decision|needs-owner-decision|owner\s*决策|维护者决策|宪法性|治理架构决策|\[决策\]",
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


def _has_decision_label(labels: set[str] | list[str]) -> bool:
    return LABEL_DECISION in labels or LEGACY_OWNER_DECISION in labels


def _has_pr_legal_escalation(labels: set[str] | list[str]) -> bool:
    # `kind:legal-review` is an orthogonal work-type tag and must not block merge after sign-off.
    return LABEL_LEGAL_REVIEW in labels or "legal-review" in labels


def _has_issue_legal_queue_label(labels: set[str] | list[str]) -> bool:
    return LABEL_LEGAL_REVIEW in labels or KIND_LEGAL_REVIEW in labels or "legal-review" in labels


def classify_issue(
    title: str,
    body: str,
    existing_labels: list[str] | set[str],
) -> list[str]:
    """Compute missing triage labels to ADD to an Issue (non-destructive)."""
    existing = set(existing_labels)
    clean_title = (title or "").strip()
    if _WECHAT_QR_RE.search(clean_title):
        return []

    to_add: set[str] = set()
    sections = parse_issue_form_sections(body or "")
    is_radar = clean_title.startswith(("[RSI Radar]", "[Agent Queue]"))

    # 1. Work Type (`kind:*`) — only add when no kind:* label is already present
    has_kind = any(lbl in KIND_LABELS for lbl in existing)
    if not has_kind:
        if is_radar:
            to_add.add(KIND_INFRA)
        elif (
            "bug" in existing
            or clean_title.startswith("[技术故障]")
            or bool(re.match(r"^(?:fix|bug)(?:\(|:|\s)", clean_title, re.IGNORECASE))
        ):
            to_add.add(KIND_BUG)
        elif "defect-lead" in existing or clean_title.startswith("[漏洞线索]"):
            to_add.add(KIND_DEFECT)
        elif (
            "legal-review" in existing
            or clean_title.startswith("[法学复核")
            or clean_title.startswith("[复核")
        ):
            to_add.add(KIND_LEGAL_REVIEW)
        elif "statute-track" in existing or clean_title.startswith("[专题赛道]"):
            to_add.add(KIND_FORMALIZATION)
        elif "architecture" in existing or clean_title.startswith(
            ("[架构跟踪]", "[工程跟踪]", "[指标与门户]", "[跟踪]", "[研究跟踪]", "[社区讨论]", "[Research Track]", "[M3.")
        ):
            to_add.add(KIND_INFRA)
        else:
            combined = f"{clean_title}\n{body}"
            has_corpus_kw = bool(re.search(r"语料收录|语料校对|语料镜像|\bcorpus/", combined, re.IGNORECASE))
            has_defect_kw = bool(re.search(r"漏洞线索|算术断崖|跨法冲突|修法建议", combined))
            has_legal_kw = bool(re.search(r"法学复核|条文定性|司法解释|指导性案例|实务意见|法理", combined))
            has_form_kw = bool(re.search(r"形式化|专题赛道|成文法|\bNormVerify\b", combined, re.IGNORECASE))
            has_infra_kw = bool(
                re.search(
                    r"\b(?:lean\s*4?|lake|z3|ci|workflow|parser|kernel|axiom|script)\b|内核|编译器|流水线|工作流|路线图|门户|指标",
                    combined,
                    re.IGNORECASE,
                )
            )
            if has_corpus_kw and not has_form_kw:
                to_add.add(KIND_CORPUS)
            elif has_defect_kw:
                to_add.add(KIND_DEFECT)
            elif has_legal_kw:
                to_add.add(KIND_LEGAL_REVIEW)
            elif has_form_kw:
                to_add.add(KIND_FORMALIZATION)
            elif has_infra_kw:
                to_add.add(KIND_INFRA)

    # 2. Department (`dept:*`) — only add when issue does not already carry a manual dept:* label
    effective_labels = existing | to_add
    is_meta_or_infra = is_radar or (
        bool(effective_labels & {KIND_INFRA, KIND_BUG})
        and not bool(effective_labels & {KIND_DEFECT, KIND_LEGAL_REVIEW, KIND_FORMALIZATION, KIND_CORPUS})
    )
    has_dept = any(lbl.startswith("dept:") for lbl in existing)
    if not has_dept and not is_radar:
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
            if target_text:
                inferred = infer_department_from_text(target_text)
            elif is_meta_or_infra:
                # Avoid bogus dept:* from incidental statute examples inside long engineering/meta bodies.
                inferred = infer_department_from_text(clean_title)
            else:
                inferred = infer_department_from_text(f"{clean_title}\n{body}")
            if len(inferred) == 1:
                to_add.add(inferred[0])

    # 3. High-signal escalation labels
    if (
        existing & {KIND_LEGAL_REVIEW, KIND_DEFECT, "legal-review", "defect-lead"}
        and LABEL_GOOD_FIRST_REVIEW not in existing
    ):
        if LABEL_LEGAL_REVIEW not in existing:
            to_add.add(LABEL_LEGAL_REVIEW)
    if not is_radar and _OWNER_DECISION_RE.search(f"{clean_title}\n{body}"):
        if not _has_decision_label(existing):
            to_add.add(LABEL_DECISION)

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

    # 2. Work-type label (`kind:*`): add only when PR has no existing kind:* label
    has_kind = any(lbl in KIND_LABELS for lbl in existing)
    if not has_kind:
        touches_defect = any(
            f.startswith("CnLaw/Findings/")
            or f.startswith("data/defect_findings/")
            or f.startswith("results/by-family/")
            or f in {
                "docs/amendment-proposals.md",
                "docs/en/amendment-proposals.md",
                "results/faults.csv",
                "results/faults.json",
            }
            for f in norm_files
        )
        touches_formalization = any(
            (f.startswith("CnLaw/Semantics/") and not f.startswith("CnLaw/Semantics/Shared/"))
            or f.startswith("CnLawNational/")
            or f.startswith("CnLaw/Examples/")
            or f.startswith("scripts/norm_verify_registrations/")
            or f.startswith("data/semantic_coverage/")
            for f in norm_files
        )
        touches_corpus = any(f.startswith("corpus/") for f in norm_files)
        touches_infra = any(
            f.startswith("CnLaw/Kernel/")
            or f.startswith("CnLawNormVerify/")
            or f.startswith("CnLaw/Semantics/Shared/")
            or f.startswith("CnLaw/Generated/")
            or (f.startswith("scripts/") and not f.startswith("scripts/norm_verify_registrations/"))
            or f.startswith(".github/")
            or f.startswith(".agents/")
            or f.startswith("site/")
            or f in CONSTITUTIONAL_PATHS
            or f in HIGH_IMPACT_INFRA_EXACT
            or f in {
                "lakefile.toml",
                "lean-toolchain",
                "lake-manifest.json",
                "Main.lean",
                "CnLaw.lean",
                "README.md",
                "README_EN.md",
                "CONTRIBUTING.md",
                "CONTRIBUTING_EN.md",
                "CHANGELOG.md",
            }
            for f in norm_files
        )
        touches_legal_review = any(
            f.startswith("reports/national_300_semantic_audit/")
            or f.startswith("reports/expert_review_packets/")
            or f.startswith("docs/review/")
            or f.startswith("docs/en/review/")
            or f.startswith("docs/mapping/")
            or f.startswith("docs/en/mapping/")
            or f.startswith("docs/topics/")
            or f.startswith("docs/en/topics/")
            or f.startswith("reports/")
            or f in {
                "docs/findings-for-public.md",
                "docs/en/findings-for-public.md",
                "docs/legal-mapping.md",
                "docs/en/legal-mapping.md",
                "docs/guiding-case-calibration.md",
                "docs/en/guiding-case-calibration.md",
                "docs/interpretation-crosscheck.md",
                "docs/en/interpretation-crosscheck.md",
            }
            for f in norm_files
        )

        if touches_defect:
            to_add.add(KIND_DEFECT)
        elif touches_formalization:
            to_add.add(KIND_FORMALIZATION)
        elif touches_corpus:
            to_add.add(KIND_CORPUS)
        elif touches_infra:
            to_add.add(KIND_INFRA)
        elif touches_legal_review:
            to_add.add(KIND_LEGAL_REVIEW)
        else:
            to_add.add(KIND_INFRA)

    # 3. Priority & high-signal governance / legal-review escalation labels
    if any(is_high_impact_infra_path(f) for f in norm_files):
        to_add.add(LABEL_HIGH_IMPACT)

    if any(f in CONSTITUTIONAL_PATHS for f in norm_files):
        if not _has_decision_label(existing):
            to_add.add(LABEL_DECISION)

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
    if labels & (
        set(KIND_LABELS)
        | {"legal-review", "defect-lead", "architecture", "statute-track", "bug"}
    ):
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
    if _has_decision_label(labels):
        return "Owner decision"
    if _has_pr_legal_escalation(labels):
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
        if not active_prs and not raw_excluded:
            continue
        normalized.append(
            {
                "name": name_raw.strip() if isinstance(name_raw, str) else "transition",
                "expires_on": expires_raw,
                "expires_date": expires_dt,
                "prs": active_prs,
                "excluded": set(raw_excluded),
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


def _is_bot_comment_actor(actor: Any) -> bool:
    if not isinstance(actor, dict):
        return False
    if str(actor.get("__typename") or "") == "Bot":
        return True
    login = str(actor.get("login") or "").strip().casefold()
    return bool(login) and (login.endswith("[bot]") or login in _BOT_COMMENT_LOGINS)


def _iter_pr_comments(raw_comments: Any) -> tuple[list[dict[str, Any]], bool | None]:
    """Normalize PR comments from GraphQL connection or flat list with completeness flag."""
    if isinstance(raw_comments, dict):
        nodes = raw_comments.get("nodes")
        if not isinstance(nodes, list):
            return [], False
        page = raw_comments.get("pageInfo")
        total = raw_comments.get("totalCount", len(nodes))
        complete = (
            isinstance(page, dict) and page.get("hasPreviousPage") is False
            and page.get("hasNextPage", False) is False
            and type(total) is int and total == len(nodes)
        )
    elif isinstance(raw_comments, list):
        nodes, complete = raw_comments, True
    else:
        return [], None

    comments = []
    for node in nodes:
        if not isinstance(node, dict):
            complete = False
            continue
        if "author" not in node and "user" in node:
            node = {**node, "author": node["user"]}
        if node.get("state") != "PENDING" and not isinstance(node.get("body"), str):
            complete = False
        comments.append(node)
    return comments, complete


def _visible_pr_body(pr: dict[str, Any]) -> str:
    return _HTML_COMMENT_RE.sub(" ", str(pr.get("body") or ""))


def declares_draft_reservation(comment: dict[str, Any]) -> bool:
    """A visible human comment or submitted review can reserve a Draft in both queues."""
    if comment.get("state") == "PENDING" or _is_bot_comment_actor(comment.get("author")):
        return False
    raw_body = comment.get("body")
    if not isinstance(raw_body, str) or _NUDGE_MARKER_PREFIX in raw_body:
        return False
    visible = _HTML_COMMENT_RE.sub(" ", raw_body)
    return bool(_DRAFT_RESERVED_RE.search(visible))


def _author_times_known(
    comments: list[dict[str, Any]], reviews: list[dict[str, Any]], author_login: str | None,
) -> bool:
    """An undated author reply cannot establish more than six hours of silence."""
    key = author_login.strip().casefold() if isinstance(author_login, str) else ""
    for entries, field, alias in ((comments, "createdAt", "created_at"), (reviews, "submittedAt", "submitted_at")):
        for entry in entries:
            actor = entry.get("author")
            if entry.get("state") == "PENDING" or _is_bot_comment_actor(actor):
                continue
            login = actor.get("login") if isinstance(actor, dict) else None
            if not key or not isinstance(login, str) or not login.strip():
                return False
            if login.strip().casefold() == key:
                dt = _parse_iso_dt(entry.get(field) or entry.get(alias))
                if dt is None or dt.tzinfo is None:
                    return False
    return True


def _extract_comment_signals(
    comments: list[dict[str, Any]],
    author_login: str | None,
    *,
    reviews: list[dict[str, Any]] | None = None,
    head_commit_utc: datetime | None = None,
) -> tuple[bool, datetime | None, bool]:
    """Return ``(draft_reserved_in_comments, latest_author_comment_utc, author_schedule_declared)``."""
    draft_reserved = False
    author_times: list[datetime] = []
    schedule_declared = False
    author_key = author_login.strip().casefold() if isinstance(author_login, str) and author_login.strip() else ""

    for comment in comments:
        if declares_draft_reservation(comment):
            draft_reserved = True
        actor = comment.get("author")
        if _is_bot_comment_actor(actor):
            continue
        raw_body = comment.get("body")
        if not isinstance(raw_body, str) or _NUDGE_MARKER_PREFIX in raw_body:
            continue
        login = str(actor.get("login") or "").strip().casefold() if isinstance(actor, dict) else ""
        if not author_key or login != author_key:
            continue
        dt = _parse_iso_dt(comment.get("createdAt") or comment.get("created_at"))
        dt_utc = dt.astimezone(timezone.utc) if dt is not None and dt.tzinfo is not None else None
        if dt_utc is not None:
            author_times.append(dt_utc)
        if head_commit_utc is None or (dt_utc is not None and dt_utc >= head_commit_utc):
            visible = _HTML_COMMENT_RE.sub(" ", raw_body)
            if _AUTHOR_SCHEDULE_RE.search(visible):
                schedule_declared = True

    for review in reviews or ():
        if not isinstance(review, dict) or review.get("state") == "PENDING":
            continue
        # Any human can mark a Draft as reserved. Only the PR author can
        # reset the reply clock or declare their own schedule.
        if declares_draft_reservation(review):
            draft_reserved = True
        actor = review.get("author")
        if _is_bot_comment_actor(actor):
            continue
        login = str(actor.get("login") or "").strip().casefold() if isinstance(actor, dict) else ""
        if not author_key or login != author_key:
            continue
        dt = _parse_iso_dt(review.get("submittedAt") or review.get("submitted_at"))
        dt_utc = dt.astimezone(timezone.utc) if dt is not None and dt.tzinfo is not None else None
        if dt_utc is not None:
            author_times.append(dt_utc)
        raw_body = review.get("body")
        if isinstance(raw_body, str) and _NUDGE_MARKER_PREFIX not in raw_body:
            visible = _HTML_COMMENT_RE.sub(" ", raw_body)
            if head_commit_utc is None or (dt_utc is not None and dt_utc >= head_commit_utc):
                if _AUTHOR_SCHEDULE_RE.search(visible):
                    schedule_declared = True

    latest_author_utc = max(author_times) if author_times else None
    return (draft_reserved, latest_author_utc, schedule_declared)


def _is_reserved_draft(pr: dict[str, Any], excluded_negative_controls: set[int]) -> bool:
    """Return True when a Draft PR is explicitly reserved (title, visible body, labels, or non-bot comments)."""
    num = pr.get("number")
    if type(num) is int and num in excluded_negative_controls:
        return True
    if pr.get("draft_reserved") is True:
        return True
    label_text = "\n".join(_extract_label_names(pr))
    visible_body = _visible_pr_body(pr)
    text = f"{pr.get('title') or ''}\n{visible_body}\n{label_text}"
    if _DRAFT_RESERVED_RE.search(text):
        return True
    comments, _ = _iter_pr_comments(pr.get("comments"))
    return any(declares_draft_reservation(c) for c in comments)


def classify_backlog_triage(
    open_prs: list[dict[str, Any]],
    *,
    ref_now: datetime,
    transition_windows: list[dict[str, Any]] | None = None,
) -> tuple[dict[str, list[int]], list[int], list[dict[str, Any]]]:
    """Fail-closed classification of actionable PR backlog bottlenecks."""
    windows = transition_windows or []
    today = ref_now.date()
    excluded_negative_controls: set[int] = set()
    for window in windows:
        excluded_negative_controls.update(window.get("excluded") or ())

    converged_blocked_by_stale_cr: list[int] = []
    author_revised_waiting_rereview: list[int] = []
    external_fork_awaiting_ci: list[int] = []
    stale_conflicting_prs: list[int] = []
    stale_blocked_ready_for_relay: list[int] = []
    stale_unreserved_draft_for_relay: list[int] = []
    expiring_transition_prs: list[dict[str, Any]] = []

    for index, pr in enumerate(open_prs):
        head_revised_dt = _parse_snapshot_timestamp(
            pr.get("head_revised_at"), f"open_prs[{index}].head_revised_at"
        )
        latest_cr_dt = _parse_snapshot_timestamp(
            pr.get("latest_changes_requested_at"),
            f"open_prs[{index}].latest_changes_requested_at",
        )
        earliest_unanswered_cr_dt = _parse_snapshot_timestamp(
            pr.get("earliest_unanswered_cr_at"),
            f"open_prs[{index}].earliest_unanswered_cr_at",
        )
        ci_failed_dt = _parse_snapshot_timestamp(
            pr.get("ci_failed_at"),
            f"open_prs[{index}].ci_failed_at",
        )
        conflict_observed_dt = _parse_snapshot_timestamp(
            pr.get("conflict_observed_at"),
            f"open_prs[{index}].conflict_observed_at",
        )
        latest_author_comment_dt = _parse_snapshot_timestamp(
            pr.get("latest_author_comment_at"),
            f"open_prs[{index}].latest_author_comment_at",
        )
        updated_dt = _parse_snapshot_timestamp(
            pr.get("updated_at"), f"open_prs[{index}].updated_at"
        )
        created_dt = _parse_snapshot_timestamp(
            pr.get("created_at"), f"open_prs[{index}].created_at"
        )

        # Compact live exports carry the combined flag and derived signals.
        # Raw history, when supplied, can invalidate but never upgrade that flag.
        author_login = pr.get("author") or (pr.get("user") or {}).get("login")
        if isinstance(author_login, dict):
            author_login = author_login.get("login")
        comments, comments_complete = _iter_pr_comments(pr.get("comments"))
        reviews, reviews_complete = _iter_pr_comments(pr.get("reviews"))
        if "comments" not in pr:
            comments_complete = pr.get("comments_complete")
        comments_complete = (
            comments_complete is True and pr.get("comments_complete", True) is True
            and ("reviews" not in pr or reviews_complete is True)
            and pr.get("reviews_complete", True) is True
            and _author_times_known(comments, reviews, author_login)
        )
        inline_reserved, inline_author_comment_dt, inline_schedule = _extract_comment_signals(
            comments, author_login, reviews=reviews, head_commit_utc=head_revised_dt,
        )
        if inline_author_comment_dt is not None and (
            latest_author_comment_dt is None or inline_author_comment_dt > latest_author_comment_dt
        ):
            latest_author_comment_dt = inline_author_comment_dt
        author_schedule_declared = (
            bool(pr.get("author_schedule_declared", False))
            or inline_schedule
            or bool(_AUTHOR_SCHEDULE_RE.search(_visible_pr_body(pr)))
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

        labels = set(_extract_label_names(pr))
        no_escalation_label = not (
            _has_decision_label(labels)
            or _has_pr_legal_escalation(labels)
            or LABEL_DO_NOT_MERGE in labels
        )

        if bool(pr.get("draft", False)):
            draft_activity_dt = max(
                (dt for dt in (head_revised_dt, latest_author_comment_dt, updated_dt) if dt is not None),
                default=created_dt,
            )
            if (
                no_escalation_label
                and comments_complete is True
                and not author_schedule_declared
                and not inline_reserved
                and not _is_reserved_draft(pr, excluded_negative_controls)
                and draft_activity_dt is not None
                and (ref_now - draft_activity_dt) > timedelta(hours=STALE_RELAY_HOURS)
            ):
                stale_unreserved_draft_for_relay.append(num)
            continue

        mergeable = str(pr.get("mergeable", "")).upper()
        mergeable_ok = mergeable in {"MERGEABLE", "TRUE"}
        checks_ok = pr.get("checks") == "SUCCESS"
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
        is_conflicting = mergeable in {"CONFLICTING", "FALSE"}
        if (
            is_conflicting
            and stale_ref_dt is not None
            and (ref_now - stale_ref_dt) > timedelta(hours=STALE_CONFLICT_HOURS)
        ):
            stale_conflicting_prs.append(num)

        # Only changes requested explicitly confirmed as unanswered on the current HEAD
        # qualify for relay timing; never fall back to cross-version `latest_cr_dt`
        # (mixed stale/current CRs, missing commit OIDs, or incomplete review/comment
        # pagination stay for manual inspection).
        stale_cr_flag = pr.get("stale_changes_requested_only") is True
        relay_cr_dt = earliest_unanswered_cr_dt
        author_recently_active = (
            latest_author_comment_dt is not None
            and (ref_now - latest_author_comment_dt) <= timedelta(hours=STALE_RELAY_HOURS)
        )
        unanswered_cr_stale = (
            not has_head_positive
            and pr.get("changes_requested") is True
            and not stale_cr_only
            and not stale_cr_flag
            and relay_cr_dt is not None
            and (head_revised_dt is None or head_revised_dt <= relay_cr_dt)
            and (latest_author_comment_dt is None or latest_author_comment_dt < relay_cr_dt)
            and (ref_now - relay_cr_dt) > timedelta(hours=STALE_RELAY_HOURS)
        )
        # Only unambiguous settled required-check failure (checks_detail == "FAILURE") with an
        # explicit failure completion timestamp counts as failing CI; OTHER/PENDING/QUEUED/RUNNING/
        # CANCELLED/UNKNOWN/MISSING/ACTION_REQUIRED never qualify.
        failing_ci_stale = (
            checks_detail == "FAILURE"
            and ci_failed_dt is not None
            and (head_revised_dt is None or head_revised_dt <= ci_failed_dt)
            and (latest_author_comment_dt is None or latest_author_comment_dt < ci_failed_dt)
            and (ref_now - ci_failed_dt) > timedelta(hours=STALE_RELAY_HOURS)
        )
        # Without an explicit first-observed timestamp bound to the current HEAD, merge conflicts
        # stay in conflict reminders only and never start a 6h relay clock from an older commit time.
        pr_head_sha = pr.get("head_sha")
        obs_head_sha = pr.get("conflict_observed_head_sha")
        conflict_head_matches = (
            isinstance(pr_head_sha, str)
            and _AUDIT_HEAD_SHA.fullmatch(pr_head_sha) is not None
            and pr_head_sha == obs_head_sha
        )
        conflicting_stale = (
            is_conflicting
            and conflict_observed_dt is not None
            and conflict_head_matches
            and (head_revised_dt is None or conflict_observed_dt >= head_revised_dt)
            and (latest_author_comment_dt is None or latest_author_comment_dt < conflict_observed_dt)
            and (ref_now - conflict_observed_dt) > timedelta(hours=STALE_RELAY_HOURS)
        )
        if (
            no_escalation_label
            and comments_complete is True
            and not author_schedule_declared
            and not author_recently_active
            and (unanswered_cr_stale or failing_ci_stale or conflicting_stale)
        ):
            stale_blocked_ready_for_relay.append(num)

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
        "stale_blocked_ready_for_relay": sorted(set(stale_blocked_ready_for_relay)),
        "stale_unreserved_draft_for_relay": sorted(set(stale_unreserved_draft_for_relay)),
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
        if _has_decision_label(labels):
            owner_items.append({"kind": "Issue", **issue})
        if _has_issue_legal_queue_label(labels):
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
        if _has_decision_label(labels):
            owner_items.append({"kind": "PR", **pr})
        if _has_pr_legal_escalation(labels):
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
            f"{len(stale_conflicting_prs)} Ready conflicting PR(s) have been stale >{STALE_CONFLICT_HOURS}h: relay-fix onto latest `main` via `.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md` or notify authors."
        )
    if backlog_triage["stale_blocked_ready_for_relay"]:
        recs.append(
            f"{len(backlog_triage['stale_blocked_ready_for_relay'])} blocked Ready PR(s) have had no author update for >{STALE_RELAY_HOURS}h: maintainers may verify live state, relay-fix and upgrade via `.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md`, then route to independent re-review."
        )
    if backlog_triage["stale_unreserved_draft_for_relay"]:
        recs.append(
            f"{len(backlog_triage['stale_unreserved_draft_for_relay'])} unreserved Draft PR(s) have been idle >{STALE_RELAY_HOURS}h: maintainers may verify live state, relay-fix, mark Ready via `.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md`, and route to independent review."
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
        f"## 2. Shared Maintainer & Lead Decisions (`{LABEL_DECISION}`: {len(metrics.owner_decision_items)})",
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
            f"## 3. High-Priority Legal Review Queue (`{LABEL_LEGAL_REVIEW}` / `{KIND_LEGAL_REVIEW}`: {len(metrics.legal_review_items)})",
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
        "stale_blocked_ready_for_relay": [],
        "stale_unreserved_draft_for_relay": [],
    }
    b1 = triage.get("converged_blocked_by_stale_cr", [])
    b2 = triage.get("author_revised_waiting_rereview", [])
    b3 = triage.get("external_fork_awaiting_ci", [])
    b4 = triage.get("stale_conflicting_or_expiring", [])
    b5 = triage.get("stale_blocked_ready_for_relay", [])
    b6 = triage.get("stale_unreserved_draft_for_relay", [])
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
            f"- **`stale_blocked_ready_for_relay` ({len(b5)})**: Maintainer verification candidates — Ready PRs blocked for > {STALE_RELAY_HOURS}h by current-HEAD unanswered `CHANGES_REQUESTED`, confirmed required-CI failure (`checks_detail=FAILURE`), or a conflict first observed on this HEAD. Requires complete PR conversation comments and review bodies, no subsequent author commit or reply, and no visible author schedule. Check inline replies separately. Excludes `{LABEL_LEGAL_REVIEW}`/`{LABEL_DECISION}`/`{LABEL_DO_NOT_MERGE}`. Verify live state before relaying via `maintainer-finish.md` — {_pr_links(b5)}",
            f"- **`stale_unreserved_draft_for_relay` ({len(b6)})**: Maintainer verification candidates — Unreserved Draft PRs idle > {STALE_RELAY_HOURS}h with complete PR conversation comments and review bodies (`comments_complete=True`, excluding drafts reserved in title, visible body, labels, or non-bot comments, and drafts with missing or paginated comment evidence); check inline replies separately and verify live state before relaying via `maintainer-finish.md` — {_pr_links(b6)}",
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
    added: frozenset[str] = field(default_factory=frozenset)

    @property
    def paths(self) -> list[str]:
        return list(dict.fromkeys((*self.destinations, *self.renamed_from.values())))

    def complete_for(self, expected: object) -> bool:
        return type(expected) is int and expected == self.count == len(set(self.destinations))


def _pr_file_changes(entries: list[Any]) -> PrFileChanges:
    destinations: list[str] = []
    renamed_from: dict[str, str] = {}
    added: set[str] = set()
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        name = entry.get("filename")
        path = _normalize_repo_path(name) if isinstance(name, str) else ""
        status = entry.get("status")
        if status == "renamed":
            old = entry.get("previous_filename")
            previous = _normalize_repo_path(old) if isinstance(old, str) else ""
            if not previous or not path or previous == path:
                raise ValueError("Missing or invalid rename endpoint in PR files")
            renamed_from[path] = previous
        if path:
            destinations.append(path)
            if status == "added":
                added.add(path)
    return PrFileChanges(tuple(destinations), renamed_from, len(entries), frozenset(added))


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
            if set(_extract_label_names(pr)) & set(KIND_LABELS):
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


@cache
def _statute_article_counts() -> dict[str, int]:
    """Map indexed law_id to its official article_count from the skeleton index."""
    index = Path(__file__).resolve().parents[1] / "reports/national_300_skeleton_index.json"
    counts: dict[str, int] = {}
    for law in json.loads(index.read_text(encoding="utf-8"))["statutes"]:
        law_id = str(law.get("law_id") or "")
        art_count = law.get("article_count")
        if law_id and type(art_count) is int and art_count >= 0:
            counts[law_id] = art_count
    return counts


@cache
def _statute_short_titles() -> dict[str, str]:
    """Map indexed law_id to its canonical short_title."""
    index = Path(__file__).resolve().parents[1] / "reports/national_300_skeleton_index.json"
    return {
        str(law["law_id"]): str(law["short_title"])
        for law in json.loads(index.read_text(encoding="utf-8"))["statutes"]
        if law.get("law_id") and law.get("short_title")
    }


_ARTICLE_CLAUSE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇、,，/与和及—–\-~～至到\s]+?)\s*条"
    r"(?:\s*(之\s*[0-9一二两三四五六七八九十]+(?:\s*[、,，/与和及]\s*之\s*[0-9一二两三四五六七八九十]+)*))?"
)
_CROSS_ARTICLE_RANGE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到)\s*第?\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条"
)
_EN_NON_ARTICLE_MASK_RE = re.compile(
    r"\b\d{4}[-/]\d{1,2}[-/]\d{1,2}\b"
    r"|\bv\d+(?:\.\d+)*\b"
    r"|#\d+\b",
    re.IGNORECASE,
)
_EN_ARTICLE_HEAD_PAT = (
    r"(?<![A-Za-z0-9_])(?:[Aa][Rr][Tt][Ii][Cc][Ll][Ee][Ss]?\.?\s+|[Aa][Rr][Tt][Ss]?\.\s*|Arts?\s+)"
)
_EN_TRAILING_NON_ARTICLE_GUARD = (
    r"(?!\s*(?:edition|version|rev(?:ision)?|amendment|year|年|版)\b)(?![A-Za-z0-9])"
)
_EN_CROSS_ARTICLE_RANGE_RE = re.compile(
    _EN_ARTICLE_HEAD_PAT
    + r"([0-9]+)(?![A-Za-z0-9])"
    + r"\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|\b[Tt][Oo]\b)\s*"
    + r"(?:[Aa][Rr][Tt][Ii][Cc][Ll][Ee][Ss]?\.?\s+|[Aa][Rr][Tt][Ss]?\.\s*|Arts?\s+)?"
    + r"([0-9]+)"
    + _EN_TRAILING_NON_ARTICLE_GUARD
)
_EN_ARTICLE_CLAUSE_RE = re.compile(
    _EN_ARTICLE_HEAD_PAT
    + r"([0-9]+(?![A-Za-z0-9])"
    + r"(?:\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|\b[Tt][Oo]\b|,\s*(?:[Aa][Nn][Dd]\b|&)|\b[Aa][Nn][Dd]\b|&|,|/)\s*"
    + r"[0-9]+"
    + _EN_TRAILING_NON_ARTICLE_GUARD
    + r")*)"
)
_CONVENTIONAL_SCOPE_RE = re.compile(r"^[A-Za-z]+\(\s*([^)]+?)\s*\)!?\s*:")
# Verified single-statute conventional-commit scopes -> national law_id.
# Cross-checked against data/semantic_coverage/*.json slugs and
# reports/national_300_skeleton_index.json so pr-governance.yml stays
# self-contained in its 2-file sparse checkout without guessing free text.
_ENGLISH_STATUTE_SCOPE_ALIASES: dict[str, str] = {
    "black-soil": "cn_07_021",            # 黑土地保护法
    "patent": "cn_03_003",                # 专利法
    "electronic-signature": "cn_03_019",  # 电子签名法
    "firearms": "cn_04_030",              # 枪支管理法
    "food-waste": "cn_04_074",            # 反食品浪费法
    "degree": "cn_04_079",                # 学位法
    "environmental-tax": "cn_05_049",     # 环境保护税法
    "rural-revitalization": "cn_05_060",  # 乡村振兴促进法
}
_CHAPTER_OR_WHOLE_LAW_TITLE_RE = re.compile(r"(?:全法|整法|第\s*[0-9一二两三四五六七八九十百千]+\s*[编章节批])")
_MICRO_PR_EXEMPT_TITLE_RE = re.compile(r"^(?:fix|refactor|docs|test|chore|perf)\b|^feat\(\s*findings\s*\)", re.I)
_MICRO_PR_EXEMPT_LABELS: frozenset[str] = frozenset({"kind:defect", "kind:bug", "kind:infra", "kind:legal-review"})
_RSE_CN_DIGIT: dict[str, int] = {
    "零": 0, "〇": 0, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4,
    "五": 5, "六": 6, "七": 7, "八": 8, "九": 9,
}
_RSE_CN_UNIT: dict[str, int] = {"十": 10, "百": 100, "千": 1000}
_MICRO_PR_IGNORED_AUTHORS: frozenset[str] = frozenset(
    login.casefold()
    for login in (SHARED_CONTRIBUTOR_BOT_LOGINS | IGNORED_BOT_LOGINS)
)


def _load_statute_title_matcher(repo_root: Path) -> tuple[re.Pattern[str], dict[str, tuple[str, str]]] | None:
    idx_path = repo_root / "reports" / "national_300_skeleton_index.json"
    if not idx_path.is_file():
        return None
    try:
        data = json.loads(idx_path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    if not isinstance(data, dict):
        return None
    aliases: dict[str, tuple[str, str]] = {}
    for law in data.get("statutes") or []:
        if not isinstance(law, dict):
            continue
        law_id = str(law.get("law_id") or "")
        short_title = str(law.get("short_title") or "")
        title_zh = str(law.get("title_zh") or "")
        if not law_id or not short_title:
            continue
        for name in (title_zh, short_title):
            if name:
                aliases.setdefault(name, (law_id, short_title))
    if not aliases:
        return None
    pattern = re.compile(
        r"(?<![A-Za-z0-9_])(?:" + "|".join(map(re.escape, sorted(aliases, key=len, reverse=True))) + ")"
    )
    return pattern, aliases


def _parse_rse_article_int(token: str) -> int | None:
    cleaned = token.strip()
    if not cleaned:
        return None
    if cleaned.isdigit():
        val = int(cleaned)
        return val if val > 0 else None
    total = 0
    current = 0
    saw = False
    for ch in cleaned:
        if ch in _RSE_CN_DIGIT:
            current = _RSE_CN_DIGIT[ch]
            saw = True
        elif ch in _RSE_CN_UNIT:
            total += (current or 1) * _RSE_CN_UNIT[ch]
            current = 0
            saw = True
        else:
            return None
    if not saw:
        return None
    total += current
    return total if total > 0 else None


def _resolve_scope_statutes(title: str, law_short_titles: dict[str, str]) -> dict[str, str]:
    """Resolve verified single-statute conventional-commit scopes against loaded index law_ids."""
    match = _CONVENTIONAL_SCOPE_RE.match(title.strip())
    if not match:
        return {}
    parts = [p.strip().lower().replace("_", "-") for p in re.split(r"[,/]", match.group(1)) if p.strip()]
    if len(parts) != 1:
        return {}
    law_id = _ENGLISH_STATUTE_SCOPE_ALIASES.get(parts[0])
    if not law_id:
        return {}
    short_title = law_short_titles.get(law_id)
    if not short_title:
        return {}
    return {law_id: short_title}


def _count_explicit_title_articles(title: str) -> int:
    """Count distinct articles explicitly named via `第...条` or English `Art./Article` clauses."""
    articles: set[str] = set()
    # First check cross-clause ranges like "第100条至第120条" / "第一百条至第一百二十条" / "第1条至第250条".
    for m in _CROSS_ARTICLE_RANGE_RE.finditer(title):
        start = _parse_rse_article_int(m.group(1))
        end = _parse_rse_article_int(m.group(2))
        if start is not None and end is not None and start <= end:
            # Cap expansion at 201 entries rather than dropping >200-article ranges.
            articles.update(str(n) for n in range(start, min(end + 1, start + 201)))
    for match in _ARTICLE_CLAUSE_RE.finditer(title):
        bases: list[str] = []
        normalized = re.sub(
            r"\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到)\s*",
            "—",
            match.group(1).strip(),
        )
        for part in re.split(r"[、,，/与和及\s]+", normalized):
            if not part:
                continue
            rm = re.fullmatch(
                r"([0-9一二两三四五六七八九十百千零〇]+)—([0-9一二两三四五六七八九十百千零〇]+)",
                part,
            )
            if rm:
                start = _parse_rse_article_int(rm.group(1))
                end = _parse_rse_article_int(rm.group(2))
                if start is not None and end is not None and start <= end:
                    bases.extend(str(n) for n in range(start, min(end + 1, start + 201)))
                continue
            single = _parse_rse_article_int(part)
            if single is not None:
                bases.append(str(single))
        if not bases:
            continue
        sub_clause = match.group(2)
        if sub_clause and len(bases) == 1:
            subs = [
                _parse_rse_article_int(raw)
                for raw in re.findall(r"之\s*([0-9一二两三四五六七八九十]+)", sub_clause)
            ]
            valid_subs = [s for s in subs if s is not None]
            if valid_subs:
                for s in valid_subs:
                    articles.add(f"{bases[0]}_{s}")
                continue
        articles.update(bases)
    en_title = _EN_NON_ARTICLE_MASK_RE.sub(" ", title)
    for m in _EN_CROSS_ARTICLE_RANGE_RE.finditer(en_title):
        start = _parse_rse_article_int(m.group(1))
        end = _parse_rse_article_int(m.group(2))
        if start is not None and end is not None and start <= end:
            articles.update(str(n) for n in range(start, min(end + 1, start + 201)))
    for match in _EN_ARTICLE_CLAUSE_RE.finditer(en_title):
        en_norm = re.sub(
            r"\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|\b[Tt][Oo]\b)\s*",
            "—",
            match.group(1).strip(),
        )
        for part in re.split(r"(?:,\s*(?:[Aa][Nn][Dd]\b|&)|\b[Aa][Nn][Dd]\b|&|,|/|\s)+", en_norm):
            if not part:
                continue
            rm = re.fullmatch(r"([0-9]+)—([0-9]+)", part)
            if rm:
                start = _parse_rse_article_int(rm.group(1))
                end = _parse_rse_article_int(rm.group(2))
                if start is not None and end is not None:
                    if start <= end:
                        articles.update(str(n) for n in range(start, min(end + 1, start + 201)))
                    else:
                        # Sub-article form such as "Art. 133-1" (第一百三十三条之一).
                        articles.add(f"{start}_{end}")
                continue
            single = _parse_rse_article_int(part)
            if single is not None:
                articles.add(str(single))
    return len(articles)


def _is_narrow_single_statute_micro_pr(title: str, labels: set[str]) -> bool:
    if labels & _MICRO_PR_EXEMPT_LABELS:
        return False
    stripped = title.strip()
    if _MICRO_PR_EXEMPT_TITLE_RE.search(stripped):
        return False
    if _CHAPTER_OR_WHOLE_LAW_TITLE_RE.search(stripped):
        return False
    count = _count_explicit_title_articles(stripped)
    return 1 <= count <= 2


def analyze_micro_pr_bursts(
    open_prs: Sequence[dict[str, Any]],
    *,
    repo_root: Path | None = None,
    min_burst: int = 5,
    statute_matcher: tuple[re.Pattern[str], dict[str, tuple[str, str]]] | None = None,
) -> list[dict[str, Any]]:
    """Detect concentrated same-author single-article micro-PR bursts on one statute.

    Shared by the Agent Self-Evolution queue and the PR Governance batch nudge.
    Exempts Draft PRs, shared app accounts, independent defect proofs, and bug/infra
    fixes per AGENTS.md Art. 4.2.
    """
    matcher = statute_matcher
    if matcher is None:
        matcher = (
            _load_statute_title_matcher(repo_root)
            if repo_root is not None
            else _statute_index()
        )
    if matcher is None:
        return []
    pattern, aliases = matcher
    law_short_titles = {law_id: short_title for law_id, short_title in aliases.values()}
    buckets: dict[tuple[str, str], dict[str, Any]] = {}
    for pr in open_prs:
        if pr.get("isDraft"):
            continue
        head_ref = str(pr.get("headRefName") or "")
        if head_ref.startswith("bot/"):
            continue
        author = str(pr.get("author") or "").strip()
        author_key = author.casefold()
        if not author_key or author_key in _MICRO_PR_IGNORED_AUTHORS:
            continue
        title = str(pr.get("title") or "")
        labels = set(pr.get("labels") or [])
        if not _is_narrow_single_statute_micro_pr(title, labels):
            continue
        masked = title.replace("宪法相关法", " ")
        found_laws: dict[str, str] = {}
        for m in pattern.finditer(masked):
            law_id, short_title = aliases[m.group()]
            found_laws.setdefault(law_id, short_title)
        for law_id, short_title in _resolve_scope_statutes(title, law_short_titles).items():
            found_laws.setdefault(law_id, short_title)
        if len(found_laws) != 1:
            continue
        law_id, short_title = next(iter(found_laws.items()))
        key = (author_key, law_id)
        entry = buckets.setdefault(
            key,
            {"author": author, "law_id": law_id, "law_name": short_title, "pr_numbers": []},
        )
        num = pr.get("number")
        if isinstance(num, int):
            entry["pr_numbers"].append(num)
    bursts: list[dict[str, Any]] = []
    for entry in buckets.values():
        nums = sorted(set(entry["pr_numbers"]))
        if len(nums) >= min_burst:
            bursts.append(
                {
                    "author": entry["author"],
                    "law_id": entry["law_id"],
                    "law_name": entry["law_name"],
                    "count": len(nums),
                    "pr_numbers": nums,
                }
            )
    bursts.sort(key=lambda b: (-b["count"], b["law_id"], b["author"]))
    return bursts


_CN_DIGIT_MAP: dict[str, int] = {
    "零": 0, "〇": 0, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4,
    "五": 5, "六": 6, "七": 7, "八": 8, "九": 9,
}
_CN_UNIT_MAP: dict[str, int] = {"十": 10, "百": 100, "千": 1000}
_SUB_ART_CN = ("", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十")
_TITLE_ARTICLE_CLAUSE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇、,，/与和及—–\-~～至到\s]+?)\s*条"
    r"(?:\s*(之\s*[0-9一二两三四五六七八九十]+(?:\s*[、,，/与和及]\s*之\s*[0-9一二两三四五六七八九十]+)*))?"
)
_CROSS_CLAUSE_ARTICLE_RANGE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到)\s*第?\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条"
)
_BARE_STATUTE_ARTICLES_RE = re.compile(
    r"^\s*([0-9]+(?:\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到|[/、,，])\s*[0-9]+)*)"
)
_BARE_NON_ARTICLE_UNIT_RE = re.compile(r"^\s*(?:年|月|日|版|次|届|部|项|个|篇|章|节|编|编章|款)")
_BARE_TIAO_UNIT_RE = re.compile(r"^\s*条")
_PURE_STATUTE_CONJUNCTION_RE = re.compile(r"^[》」』）)\s]*(?:与|和|及|、)\s*[《「『（(]?$")
_VALID_COVERAGE_LAW_ID_RE = re.compile(r"^[A-Za-z0-9_.-]{1,64}$")
_VALID_COVERAGE_ARTICLE_RE = re.compile(r"^(?:body|[1-9][0-9]{0,4}(?:_[1-9][0-9]{0,2})?)$")
_GENERATED_AGGREGATE_PATHS: frozenset[str] = frozenset(
    {
        "CnLaw.lean",
        "CnLaw/AxiomAudit.lean",
        "CnLaw/Generated/NormVerify.lean",
        "docs/STATUS.md",
        "docs/en/STATUS.md",
        "docs/legal-mapping.md",
        "docs/en/legal-mapping.md",
        "reports/norm_verify_article_conclusions.json",
        "results/unified_defects_ledger.json",
        "site/assets/defects_ledger.json",
        "site/assets/contributors.json",
    }
)
_DEPT_AGGREGATE_NORMVERIFY_RE = re.compile(r"^CnLaw/Generated/[^/]+/NormVerify\.lean$")
_CONTENT_OVERLAP_PREFIXES: tuple[str, ...] = (
    "CnLaw/Semantics/",
    "CnLaw/Findings/",
    "CnLaw/Kernel/",
    "data/semantic_coverage/",
    "scripts/norm_verify_registrations/",
    "corpus/",
)
_SHARD_NORMVERIFY_RE = re.compile(r"^CnLaw/Generated/[^/]+/[^/]+/NormVerify\.lean$")


def _is_duplicate_ignored_actor(head_ref: str, login: str) -> bool:
    if head_ref.startswith("bot/"):
        return True
    cleaned = login.strip()
    lowered = cleaned.casefold()
    if not lowered or lowered in SHARED_CONTRIBUTOR_BOT_LOGINS:
        return False
    return (
        _is_ignored_bot_login(cleaned)
        or lowered in _BOT_COMMENT_LOGINS
        or lowered.endswith("[bot]")
    )


def _same_human_author(author_a: str, author_b: str) -> bool:
    a = author_a.strip().casefold()
    b = author_b.strip().casefold()
    return bool(a and b and a == b and a not in SHARED_CONTRIBUTOR_BOT_LOGINS)


def _classify_overlap_path(path: str) -> str:
    norm = _normalize_repo_path(path)
    if norm in _GENERATED_AGGREGATE_PATHS or _DEPT_AGGREGATE_NORMVERIFY_RE.fullmatch(norm):
        return "generated_aggregate"
    if norm.startswith(_CONTENT_OVERLAP_PREFIXES) or _SHARD_NORMVERIFY_RE.fullmatch(norm):
        return "content"
    return "shared_file"


def _is_ascii_digits(token: str) -> bool:
    return bool(token) and token.isascii() and token.isdigit()


def _parse_article_int(token: str) -> int | None:
    cleaned = token.strip()
    if not cleaned:
        return None
    if _is_ascii_digits(cleaned):
        value = int(cleaned)
        return value if value > 0 else None
    total = 0
    current = 0
    saw_any = False
    for ch in cleaned:
        if ch in _CN_DIGIT_MAP:
            current = _CN_DIGIT_MAP[ch]
            saw_any = True
        elif ch in _CN_UNIT_MAP:
            unit = _CN_UNIT_MAP[ch]
            total += (current or 1) * unit
            current = 0
            saw_any = True
        else:
            return None
    if not saw_any:
        return None
    total += current
    return total if total > 0 else None


def _expand_article_spec(spec: str, *, max_range_span: int = 200) -> list[str]:
    results: list[str] = []
    # Normalize spaced and double-dash range connectors before splitting on whitespace,
    # so "116 至 119", "1 - 21", and "1——21" expand all interior articles.
    normalized = re.sub(
        r"\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到)\s*",
        "—",
        spec.strip(),
    )
    for part in re.split(r"[、,，/与和及\s]+", normalized):
        if not part:
            continue
        range_match = re.fullmatch(
            r"([0-9一二两三四五六七八九十百千零〇]+)—([0-9一二两三四五六七八九十百千零〇]+)",
            part,
        )
        if range_match:
            start = _parse_article_int(range_match.group(1))
            end = _parse_article_int(range_match.group(2))
            if start is not None and end is not None and start <= end and (end - start) <= max_range_span:
                results.extend(str(num) for num in range(start, end + 1))
            continue
        single = _parse_article_int(part)
        if single is not None:
            results.append(str(single))
    return results


def extract_article_refs(text: str) -> set[str]:
    """Extract normalized article keys (e.g. '253', '133_1') from explicit '第...条' clauses."""
    if not text:
        return set()
    found: set[str] = set()
    # Expand cross-clause ranges like "第116条至第119条" / "第289条—第296条".
    for rmatch in _CROSS_CLAUSE_ARTICLE_RANGE_RE.finditer(text):
        start = _parse_article_int(rmatch.group(1))
        end = _parse_article_int(rmatch.group(2))
        if start is not None and end is not None and start <= end and (end - start) <= 200:
            found.update(str(num) for num in range(start, end + 1))
    for match in _TITLE_ARTICLE_CLAUSE_RE.finditer(text):
        bases = _expand_article_spec(match.group(1))
        if not bases:
            continue
        sub_clause = match.group(2)
        if sub_clause:
            subs: list[int] = []
            for sub_raw in re.findall(r"之\s*([0-9一二两三四五六七八九十]+)", sub_clause):
                sub_num = _parse_article_int(sub_raw)
                if sub_num is not None:
                    subs.append(sub_num)
            if subs and len(bases) == 1:
                for sub_num in subs:
                    found.add(f"{bases[0]}_{sub_num}")
                continue
        found.update(bases)
    return found


def extract_title_articles(title: str, statute_ids: dict[str, str] | None = None) -> dict[str, set[str]]:
    """Map law_id -> explicit normalized article keys referenced in a PR title.

    Returns an empty set for statutes mentioned without explicit article numbers
    (for example whole-law or chapter-level PR titles).
    """
    if not title:
        return {}
    statutes = find_statute_ids(title) if statute_ids is None else statute_ids
    if not statutes:
        return {}
    per_law: dict[str, set[str]] = {law_id: set() for law_id in statutes}
    pattern, aliases = _statute_index()
    masked = title.replace("宪法相关法", " ")
    matches = [m for m in pattern.finditer(masked) if aliases[m.group()][0] in per_law]
    if not matches:
        return per_law

    # Group adjacent statutes joined purely by a conjunction (e.g. "《保险法》与《企业破产法》")
    # so a shared trailing clause binds to the coupled group without leaking across
    # separate clauses like "《民法典》第1219条与《医师法》衔接".
    groups: list[list[re.Match[str]]] = [[matches[0]]]
    for idx in range(1, len(matches)):
        prev = matches[idx - 1]
        cur = matches[idx]
        between = masked[prev.end():cur.start()]
        if _PURE_STATUTE_CONJUNCTION_RE.fullmatch(between):
            groups[-1].append(cur)
        else:
            groups.append([cur])

    for g_idx, group in enumerate(groups):
        tail_start = group[-1].end()
        tail_end = groups[g_idx + 1][0].start() if g_idx + 1 < len(groups) else len(masked)
        segment = masked[tail_start:tail_end]
        group_refs: set[str] = set()

        # Check maximal bare numeric spec right after the statute name without regex backtracking.
        after_punct = re.sub(r"^[》」』）)\s]+", "", segment)
        bare = _BARE_STATUTE_ARTICLES_RE.match(after_punct)
        if bare:
            raw_spec = bare.group(1)
            following = after_punct[bare.end():]
            is_non_article_unit = bool(_BARE_NON_ARTICLE_UNIT_RE.match(following))
            is_tiao_unit = bool(_BARE_TIAO_UNIT_RE.match(following))
            has_multi_sep = bool(re.search(r"(?:—|–|-|~|～|至|到|[/、,，])", raw_spec))
            # Reject "1-3章" / "2014 年" / single-number count "65 条"; accept
            # explicit bare lists/ranges like "公司法224/225" or "公司法224-225条".
            if not is_non_article_unit and (not is_tiao_unit or has_multi_sep):
                group_refs.update(
                    art for art in _expand_article_spec(raw_spec)
                    if not (_is_ascii_digits(art) and int(art) >= 1900)
                )

        group_refs.update(extract_article_refs(segment))
        if group_refs:
            for m in group:
                per_law[aliases[m.group()][0]].update(group_refs)

    # Single-statute titles may place "第...条" before the statute name; bind cleanly.
    if len(per_law) == 1:
        only_law = next(iter(per_law))
        per_law[only_law].update(extract_article_refs(title))
    return per_law


def _format_article_label(article: str) -> str:
    cleaned = article.strip()
    if cleaned == "body":
        return "正文"
    if "_" in cleaned:
        base, _, sub = cleaned.partition("_")
        if _is_ascii_digits(base) and _is_ascii_digits(sub):
            sub_int = int(sub)
            sub_zh = _SUB_ART_CN[sub_int] if 1 <= sub_int < len(_SUB_ART_CN) else sub
            return f"第{base}条之{sub_zh}"
    if _is_ascii_digits(cleaned):
        return f"第{cleaned}条"
    return _sanitize_inline(cleaned, limit=32)


def _article_sort_key(article: str) -> tuple[int, int, str]:
    cleaned = article.strip()
    if "_" in cleaned:
        base, _, sub = cleaned.partition("_")
        if _is_ascii_digits(base) and _is_ascii_digits(sub):
            return (int(base), int(sub), cleaned)
    if _is_ascii_digits(cleaned):
        return (int(cleaned), 0, cleaned)
    return (10**9, 0, cleaned)


def _format_statute_articles(statute_name: str, articles: list[str], *, limit: int = 4) -> str:
    ordered = sorted(dict.fromkeys(articles), key=_article_sort_key)
    shown = "、".join(_format_article_label(art) for art in ordered[:limit])
    if len(ordered) > limit:
        return f"《{statute_name}》{shown} 等 {len(ordered)} 条"
    return f"《{statute_name}》{shown}"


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
    blocking = [label for label in (*BLOCKING_LABELS, *LEGACY_BLOCKING_LABELS) if label in present]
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
        title
        isDraft
        headRefName
        headRefOid
        baseRefOid
        author { login }
        changedFiles
        labels(first:20) { nodes { name } }
        files(first:100) {
          totalCount
          pageInfo { hasNextPage endCursor }
          nodes { path changeType }
        }
      }
    }
  }
}
"""

_PR_FILES_PAGE_QUERY = """
query($owner:String!, $name:String!, $number:Int!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequest(number:$number) {
      headRefOid
      changedFiles
      files(first:100, after:$cursor) {
        totalCount
        pageInfo { hasNextPage endCursor }
        nodes { path changeType }
      }
    }
  }
}
"""


@dataclass
class OpenPrFileSweep:
    """Result of sweeping all open PRs (including drafts) for overlap checks."""

    overlaps: dict[int, list[str]]
    pr_meta: dict[int, dict[str, Any]]
    coverage_files_by_pr: dict[int, list[tuple[str, str]]]
    sweep_complete: bool
    truncated_prs: list[int]
    touched_files_by_pr: dict[int, frozenset[str]] = field(default_factory=dict)

    @property
    def complete(self) -> bool:
        return self.sweep_complete and not self.truncated_prs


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


def _paginate_remaining_pr_files(
    owner: str,
    name: str,
    number: int,
    initial_conn: dict[str, Any],
    expected_changed_files: Any,
    token: str,
    budget: int,
    *,
    expected_head_sha: str = "",
) -> tuple[list[dict[str, Any]], bool, int]:
    """Fetch remaining GraphQL file pages for a >100-file PR within a page budget."""
    nodes: list[dict[str, Any]] = [
        entry for entry in (initial_conn.get("nodes") or []) if isinstance(entry, dict)
    ]
    page_info = initial_conn.get("pageInfo") or {}
    if page_info.get("hasNextPage") is False:
        paths = [e["path"] for e in nodes if isinstance(e.get("path"), str) and e["path"]]
        total = initial_conn.get("totalCount")
        complete = (
            type(total) is int and type(expected_changed_files) is int
            and total == expected_changed_files == len(nodes) == len(set(paths))
        )
        return nodes, complete, budget
    # GitHub caps PR file listings at 3,000 files; never burn shared page budget
    # attempting to complete a PR that cannot possibly complete.
    if type(expected_changed_files) is int and expected_changed_files > MAX_GITHUB_PR_FILES_CAP:
        return nodes, False, budget
    cursor = page_info.get("endCursor")
    if page_info.get("hasNextPage") is not True or not isinstance(cursor, str) or not cursor:
        return nodes, False, budget
    seen_cursors: set[str] = {cursor}
    latest_total = initial_conn.get("totalCount")
    latest_changed = expected_changed_files
    per_pr_pages = min(budget, MAX_EXTRA_PAGES_PER_PR)
    while per_pr_pages > 0:
        per_pr_pages -= 1
        budget -= 1
        try:
            data, _ = _gh_request(
                "POST",
                f"{API_BASE}/graphql",
                token,
                {
                    "query": _PR_FILES_PAGE_QUERY,
                    "variables": {
                        "owner": owner,
                        "name": name,
                        "number": number,
                        "cursor": cursor,
                    },
                },
            )
        except RuntimeError as error:
            print(f"Extra file-page lookup unavailable on #{number}: {error}", file=sys.stderr)
            return nodes, False, budget
        if not isinstance(data, dict) or data.get("errors"):
            return nodes, False, budget
        pr_obj = ((data.get("data") or {}).get("repository") or {}).get("pullRequest")
        conn = pr_obj.get("files") if isinstance(pr_obj, dict) else None
        if not isinstance(conn, dict) or not isinstance(conn.get("nodes"), list):
            return nodes, False, budget
        if pr_obj.get("changedFiles") != expected_changed_files:
            return nodes, False, budget
        page_head_sha = str(pr_obj.get("headRefOid") or "")
        if expected_head_sha and page_head_sha and page_head_sha != expected_head_sha:
            return nodes, False, budget
        latest_changed = pr_obj.get("changedFiles")
        latest_total = conn.get("totalCount")
        nodes.extend(entry for entry in conn["nodes"] if isinstance(entry, dict))
        page_info = conn.get("pageInfo") or {}
        if page_info.get("hasNextPage") is False:
            paths = [e["path"] for e in nodes if isinstance(e.get("path"), str) and e["path"]]
            complete = (
                type(latest_total) is int and type(latest_changed) is int
                and latest_total == latest_changed == len(nodes) == len(set(paths))
            )
            return nodes, complete, budget
        next_cursor = page_info.get("endCursor")
        if (
            page_info.get("hasNextPage") is not True
            or not isinstance(next_cursor, str)
            or not next_cursor
            or next_cursor in seen_cursors
        ):
            return nodes, False, budget
        seen_cursors.add(next_cursor)
        cursor = next_cursor
    return nodes, False, budget


def _renamed_sources(repo: str, number: int, paths: set[str], renamed: set[str], token: str) -> set[str]:
    """GraphQL omits the prior name. Require matching REST records before clearing a warning."""
    if len(paths) > 100:
        data: Any = fetch_pr_files(repo, number, token)
    else:
        data, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}/files?per_page=100", token)
    if not isinstance(data, list):
        raise ValueError("Invalid PR file list")
    files = _pr_file_changes(data)
    if (not files.complete_for(len(paths)) or set(files.destinations) != paths
            or set(files.renamed_from) != renamed):
        raise ValueError("PR file list changed during rename lookup")
    return set(files.renamed_from.values())


def _sweep_open_pr_files(
    repo: str,
    current_number: int,
    current_files: set[str],
    excluded: set[int],
    token: str,
) -> OpenPrFileSweep:
    """Sweep all open PRs (including drafts), paginating >100-file PRs within budget."""
    owner, _, name = repo.partition("/")
    if not owner or not name:
        raise ValueError(f"invalid repository: {repo!r}")
    current = {_normalize_repo_path(path) for path in current_files if path}
    overlaps: dict[int, list[str]] = {}
    pr_meta: dict[int, dict[str, Any]] = {}
    coverage_files_by_pr: dict[int, list[tuple[str, str]]] = {}
    touched_files_by_pr: dict[int, frozenset[str]] = {}
    truncated_prs: list[int] = []
    seen_numbers: set[int] = set()
    seen_cursors: set[str] = set()
    sweep_complete = True
    cursor: str | None = None
    rename_budget = MAX_DUPLICATE_SWEEP_PAGES
    extra_file_budget = MAX_EXTRA_PR_FILE_PAGES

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
            sweep_complete = False
            break
        if not isinstance(data, dict) or data.get("errors"):
            print("Path-overlap sweep returned an error response.", file=sys.stderr)
            sweep_complete = False
            break
        connection = ((data.get("data") or {}).get("repository") or {}).get("pullRequests")
        if not isinstance(connection, dict) or not isinstance(connection.get("nodes"), list):
            print("Path-overlap sweep returned an unexpected GraphQL response.", file=sys.stderr)
            sweep_complete = False
            break
        for node in connection["nodes"]:
            if not isinstance(node, dict) or type(node.get("number")) is not int:
                sweep_complete = False
                continue
            number = node["number"]
            if number in seen_numbers:
                sweep_complete = False
            seen_numbers.add(number)
            if number == current_number or number in excluded:
                continue
            author_obj = node.get("author") if isinstance(node.get("author"), dict) else {}
            author_login = str(author_obj.get("login") or "")
            head_ref = str(node.get("headRefName") or "")
            if _is_duplicate_ignored_actor(head_ref, author_login):
                continue
            files_conn = node.get("files")
            paths, files_complete = _sweep_node_files(files_conn, node.get("changedFiles"))
            file_nodes: list[dict[str, Any]] = []
            if isinstance(files_conn, dict) and isinstance(files_conn.get("nodes"), list):
                file_nodes = [e for e in files_conn["nodes"] if isinstance(e, dict)]
                if (
                    not files_complete
                    and (files_conn.get("pageInfo") or {}).get("hasNextPage") is True
                    and isinstance((files_conn.get("pageInfo") or {}).get("endCursor"), str)
                    and (files_conn.get("pageInfo") or {}).get("endCursor")
                ):
                    file_nodes, files_complete, extra_file_budget = _paginate_remaining_pr_files(
                        owner,
                        name,
                        number,
                        files_conn,
                        node.get("changedFiles"),
                        token,
                        extra_file_budget,
                        expected_head_sha=str(node.get("headRefOid") or ""),
                    )
                    paths = [
                        e["path"] for e in file_nodes
                        if isinstance(e.get("path"), str) and e["path"]
                    ]
            touched = {_normalize_repo_path(path) for path in paths}
            if files_complete:
                renamed = {
                    _normalize_repo_path(entry["path"]) for entry in file_nodes
                    if isinstance(entry.get("path"), str) and entry.get("changeType") == "RENAMED"
                }
                if renamed and rename_budget:
                    rename_budget -= 1
                    try:
                        touched.update(_renamed_sources(repo, number, touched, renamed, token))
                    except (RuntimeError, ValueError) as error:
                        print(f"Rename lookup incomplete on #{number}: {error}", file=sys.stderr)
                        files_complete = False
                elif renamed:
                    files_complete = False
            if not files_complete and number not in truncated_prs:
                truncated_prs.append(number)
            labels = [
                str(label["name"])
                for label in ((node.get("labels") or {}).get("nodes") or [])
                if isinstance(label, dict) and label.get("name")
            ]
            pr_meta[number] = {
                "number": number,
                "title": str(node.get("title") or ""),
                "draft": bool(node.get("isDraft")),
                "head_ref": head_ref,
                "head_sha": str(node.get("headRefOid") or ""),
                "base_sha": str(node.get("baseRefOid") or ""),
                "author": author_login,
                "labels": labels,
                "changed_files": node.get("changedFiles"),
                "files_complete": files_complete,
            }
            touched_files_by_pr[number] = touched_files_by_pr.get(number, frozenset()) | frozenset(touched)
            cov_entries: list[tuple[str, str]] = []
            for entry in file_nodes:
                raw_path = entry.get("path")
                if not isinstance(raw_path, str):
                    continue
                norm_path = _normalize_repo_path(raw_path)
                if norm_path.startswith("data/semantic_coverage/") and norm_path.endswith(".json"):
                    change_type = str(entry.get("changeType") or "MODIFIED").upper()
                    if change_type != "DELETED":
                        cov_entries.append((norm_path, change_type))
            if cov_entries:
                coverage_files_by_pr[number] = cov_entries
            if current:
                shared = current & touched
                if shared:
                    overlaps[number] = sorted(shared.union(overlaps.get(number, ())))
        page_info = connection.get("pageInfo") or {}
        if page_info.get("hasNextPage") is False:
            break
        next_cursor = page_info.get("endCursor")
        if (
            page_info.get("hasNextPage") is not True
            or not isinstance(next_cursor, str)
            or not next_cursor
            or next_cursor in seen_cursors
        ):
            sweep_complete = False
            break
        seen_cursors.add(next_cursor)
        cursor = next_cursor
    else:
        print("Path-overlap sweep exceeded its page budget.", file=sys.stderr)
        sweep_complete = False

    return OpenPrFileSweep(
        overlaps=overlaps,
        pr_meta=pr_meta,
        coverage_files_by_pr=coverage_files_by_pr,
        sweep_complete=sweep_complete,
        truncated_prs=sorted(truncated_prs),
        touched_files_by_pr=touched_files_by_pr,
    )


def find_path_overlaps(
    repo: str,
    current_number: int,
    current_files: set[str],
    excluded: set[int],
    token: str,
) -> tuple[dict[int, list[str]], bool]:
    """Find open PRs sharing real changed files and whether the sweep was complete."""
    sweep = _sweep_open_pr_files(repo, current_number, current_files, excluded, token)
    return sweep.overlaps, sweep.complete


_DEFAULT_FIND_PATH_OVERLAPS = find_path_overlaps


def _parse_coverage_blob(text: str) -> dict[tuple[str, str], frozenset[tuple[str, str]]]:
    """Parse data/semantic_coverage/*.json into {(law_id, article): {(module, theorem)}}.

    Strictly validates untrusted fork/PR `law_id` and `article` keys so arbitrary
    text from a fork blob can never reach rendered bot comments.
    """
    try:
        rows = json.loads(text)
    except ValueError:
        return {}
    if not isinstance(rows, list):
        return {}
    grouped: dict[tuple[str, str], set[tuple[str, str]]] = defaultdict(set)
    for row in rows:
        if not isinstance(row, dict):
            continue
        law_id = str(row.get("law_id") or "").strip()
        article = str(row.get("article") or "").strip()
        if not _VALID_COVERAGE_LAW_ID_RE.fullmatch(law_id):
            continue
        if not _VALID_COVERAGE_ARTICLE_RE.fullmatch(article):
            continue
        module = str(row.get("module") or "").strip()
        theorem = str(row.get("theorem") or "").strip()
        grouped[(law_id, article)].add((module, theorem))
    return {key: frozenset(vals) for key, vals in grouped.items()}


def _fetch_git_blobs(
    repo: str,
    expressions: list[str],
    token: str,
) -> dict[str, str | None]:
    """Batch-read text blobs via GraphQL repository.object(expression: ...).

    Reads untrusted fork/PR JSON data strictly as text without checking out or
    executing PR code. Oversized or missing blobs map to None.
    """
    owner, _, name = repo.partition("/")
    if not owner or not name or not expressions:
        return {}
    unique = list(dict.fromkeys(expressions))[:MAX_COVERAGE_BLOB_FETCHES]
    results: dict[str, str | None] = {}
    for start in range(0, len(unique), MAX_COVERAGE_BLOB_BATCH):
        chunk = unique[start:start + MAX_COVERAGE_BLOB_BATCH]
        var_defs = ["$owner:String!", "$name:String!"]
        fields: list[str] = []
        variables: dict[str, Any] = {"owner": owner, "name": name}
        for idx, expr in enumerate(chunk):
            var_name = f"e{idx}"
            var_defs.append(f"${var_name}:String!")
            fields.append(f"f{idx}: object(expression:${var_name}) {{ ... on Blob {{ byteSize text }} }}")
            variables[var_name] = expr
        query = f"query({', '.join(var_defs)}) {{ repository(owner:$owner, name:$name) {{ {' '.join(fields)} }} }}"
        try:
            data, _ = _gh_request("POST", f"{API_BASE}/graphql", token, {"query": query, "variables": variables})
        except RuntimeError as error:
            print(f"Coverage blob batch lookup unavailable: {error}", file=sys.stderr)
            return results
        if not isinstance(data, dict) or data.get("errors"):
            return results
        repo_obj = (data.get("data") or {}).get("repository")
        if not isinstance(repo_obj, dict):
            return results
        for idx, expr in enumerate(chunk):
            blob = repo_obj.get(f"f{idx}")
            if (
                isinstance(blob, dict)
                and isinstance(blob.get("text"), str)
                and (type(blob.get("byteSize")) is not int or blob["byteSize"] <= MAX_COVERAGE_BLOB_BYTES)
            ):
                results[expr] = blob["text"]
            else:
                results[expr] = None
    return results


def _collect_coverage_articles_by_pr(
    repo: str,
    pr_requests: dict[int, tuple[str, str, list[tuple[str, str]]]],
    token: str,
    *,
    blob_cache: dict[str, str | None] | None = None,
) -> dict[int, dict[str, set[str]]]:
    """Resolve touched {law_id: {article, ...}} per PR from its coverage shards.

    pr_requests maps pr_number -> (head_sha, base_sha, [(path, change_type), ...]).
    For ADDED shards every (law_id, article) is counted; for MODIFIED shards
    only (law_id, article) keys whose rows were added or changed relative to
    base_sha are counted.
    """
    expressions: list[str] = []
    seen_exprs: set[str] = set()
    # Emit each shard's (head, base) pair atomically within MAX_COVERAGE_BLOB_FETCHES
    # so a MODIFIED shard is never split across the budget cutoff.
    for _, (head_sha, base_sha, entries) in pr_requests.items():
        if not re.fullmatch(r"[0-9a-f]{40}", head_sha):
            continue
        has_base = bool(re.fullmatch(r"[0-9a-f]{40}", base_sha))
        for path, change_type in entries:
            needed = [f"{head_sha}:{path}"]
            if change_type != "ADDED" and has_base:
                needed.append(f"{base_sha}:{path}")
            unseen = [expr for expr in needed if expr not in seen_exprs]
            if len(expressions) + len(unseen) > MAX_COVERAGE_BLOB_FETCHES:
                break
            for expr in unseen:
                seen_exprs.add(expr)
                expressions.append(expr)
    if not expressions:
        return {}
    if blob_cache is None:
        blobs = _fetch_git_blobs(repo, expressions, token)
    else:
        missing = [expr for expr in expressions if expr not in blob_cache]
        if missing:
            blob_cache.update(_fetch_git_blobs(repo, missing, token))
        blobs = {expr: blob_cache[expr] for expr in expressions if expr in blob_cache}
    per_pr: dict[int, dict[str, set[str]]] = {}
    for pr_num, (head_sha, base_sha, entries) in pr_requests.items():
        if not re.fullmatch(r"[0-9a-f]{40}", head_sha):
            continue
        has_base = bool(re.fullmatch(r"[0-9a-f]{40}", base_sha))
        resolved_all = True
        law_articles: dict[str, set[str]] = defaultdict(set)
        for path, change_type in entries:
            head_expr = f"{head_sha}:{path}"
            if head_expr not in blobs:
                resolved_all = False
                continue
            head_text = blobs[head_expr]
            if head_text is None:
                # A MODIFIED/REMOVED file missing on head but present on base was deleted;
                # skip it without invalidating the PR's other coverage shards.
                base_expr = f"{base_sha}:{path}" if has_base else ""
                if change_type != "ADDED" and base_expr and blobs.get(base_expr) is not None:
                    continue
                resolved_all = False
                continue
            head_map = _parse_coverage_blob(head_text)
            if change_type != "ADDED" and has_base:
                base_expr = f"{base_sha}:{path}"
                # Never conflate an unfetched/failed base lookup with a newly added file:
                # absent key means budget cutoff or GraphQL batch failure.
                if base_expr not in blobs:
                    resolved_all = False
                    continue
                base_text = blobs[base_expr]
                if base_text is not None:
                    base_map = _parse_coverage_blob(base_text)
                    changed_keys = [
                        key for key, rows in head_map.items()
                        if base_map.get(key) != rows
                    ]
                else:
                    changed_keys = list(head_map)
            else:
                changed_keys = list(head_map)
            for law_id, article in changed_keys:
                law_articles[law_id].add(article)
        if resolved_all and law_articles:
            per_pr[pr_num] = dict(law_articles)
    return per_pr


def _sanitize_inline(text: str, limit: int = 80) -> str:
    cleaned = " ".join(str(text).replace("`", "'").split())
    if len(cleaned) <= limit:
        return cleaned
    return cleaned[: limit - 3] + "..."


def _render_match_line(other: int, entry: dict[str, Any]) -> str:
    reasons: list[str] = []
    shared_articles = entry.get("shared_articles") or {}
    if shared_articles:
        parts = [
            _format_statute_articles(statute_name, articles)
            for statute_name, articles in sorted(shared_articles.items())
            if articles
        ]
        if parts:
            reasons.append("同一条文 " + "、".join(parts))
    statutes = entry.get("statutes") or []
    if statutes:
        broad_note = "（未完整标注具体条号，建议核对是否重叠）" if entry.get("broad_statute") else ""
        reasons.append("同一部法律 " + "、".join(f"《{name}》" for name in statutes) + broad_note)
    content_files = entry.get("content_files") or []
    if content_files:
        shown = "、".join(f"`{_sanitize_inline(path)}`" for path in content_files[:3])
        suffix = " 等" if len(content_files) > 3 else ""
        reasons.append(f"同路径修改 {len(content_files)} 个核心文件（{shown}{suffix}）")
    shared_files = entry.get("shared_files") or entry.get("files") or []
    if shared_files:
        shown = "、".join(f"`{_sanitize_inline(path)}`" for path in shared_files[:3])
        suffix = " 等" if len(shared_files) > 3 else ""
        reasons.append(f"同路径修改 {len(shared_files)} 个文件（{shown}{suffix}）")
    tags: list[str] = []
    if entry.get("is_draft"):
        tags.append("[草稿]")
    if entry.get("same_author"):
        tags.append("（同作者）")
    tag_text = (" " + "".join(tags)) if tags else ""
    return f"- #{other}{tag_text}：" + "；".join(reasons)


def render_duplicate_comment(
    matches: dict[int, dict[str, Any]],
    *,
    complete: bool = True,
    sweep_complete: bool | None = None,
    truncated_prs: Sequence[int] = (),
) -> str:
    is_sweep_complete = complete if sweep_complete is None else sweep_complete
    trunc_list = sorted(set(int(n) for n in truncated_prs if type(n) is int and n > 0))
    lines = [DUPLICATE_COMMENT_MARKER, "### 跨 PR 撞题检查", ""]
    if not matches:
        if is_sweep_complete and not trunc_list:
            lines.append("当前没有检测到同一部法律或同路径重叠的其他开放 PR；此提示会随本 PR 更新自动刷新。")
        elif is_sweep_complete and trunc_list:
            listed = "、".join(f"#{n}" for n in trunc_list[:5])
            suffix = " 等" if len(trunc_list) > 5 else ""
            lines.append(
                f"当前没有检测到需要关注的重叠开放 PR；另有 {len(trunc_list)} 个开放 PR（{listed}{suffix}）"
                "的文件列表未能完整展开。"
            )
        else:
            lines.append("本次重叠检索未完整完成，暂未能确认是否存在同一部法律或同路径重叠；后续刷新会重新核对。")
        return "\n".join(lines) + "\n"

    # Support both tiered entries (high / conflict / reference) and simple legacy
    # caller dicts ({statutes, files}) cleanly.
    has_tiered = any("tier" in entry for entry in matches.values())
    lines.extend(
        [
            "此 PR 打开或更新时检测到以下可能重叠的开放 PR（仅作协作提示，不阻塞合并）：",
            "",
        ]
    )
    if not has_tiered:
        for other in sorted(matches):
            lines.append(_render_match_line(other, matches[other]))
    else:
        high = [(n, matches[n]) for n in sorted(matches) if matches[n].get("tier") == "high"]
        conflict = [(n, matches[n]) for n in sorted(matches) if matches[n].get("tier") == "conflict"]
        reference = [(n, matches[n]) for n in sorted(matches) if matches[n].get("tier") == "reference"]
        if high:
            lines.extend(["#### 高置信撞题（同条文或同核心建模文件）", ""])
            for other, entry in high:
                lines.append(_render_match_line(other, entry))
            lines.append("")
        if conflict:
            lines.extend(["#### 同路径并行修改（可能产生合并冲突，未必是选题重复）", ""])
            for other, entry in conflict:
                lines.append(_render_match_line(other, entry))
            lines.append("")
        if reference:
            shown_refs = reference[:MAX_BROAD_STATUTE_REFS]
            omitted = len(reference) - len(shown_refs)
            lines.extend(
                [
                    "<details>",
                    f"<summary>参考提示（同大法未标条号批次或同作者并行修改：{len(reference)} 条）</summary>",
                    "",
                ]
            )
            for other, entry in shown_refs:
                lines.append(_render_match_line(other, entry))
            if omitted > 0:
                lines.append(f"- 其余 {omitted} 条同类参考提示已省略。")
            lines.extend(["", "</details>", ""])
        if lines and lines[-1] == "":
            lines.pop()

    if not is_sweep_complete:
        lines.extend(["", "注意：本次重叠检索未完整完成，以上为已发现的部分结果，其余将在后续刷新中核对。"])
    elif trunc_list:
        listed = "、".join(f"#{n}" for n in trunc_list[:5])
        suffix = " 等" if len(trunc_list) > 5 else ""
        lines.extend(
            [
                "",
                f"注：另有 {len(trunc_list)} 个开放 PR（{listed}{suffix}）的文件列表未能完整展开。",
            ]
        )
    lines.extend(["", "如属重复工作，请先与相关 PR 作者对齐；如各自独立，可忽略本提示。"])
    return "\n".join(lines) + "\n"


def _overlap_snapshot(pr: dict[str, Any]) -> tuple[Any, ...]:
    """Only inputs that can change the PR's title or file comparison."""
    head, base = pr.get("head") or {}, pr.get("base") or {}
    return (pr.get("number"), pr.get("title"), head.get("sha"), head.get("ref"),
            base.get("sha"), base.get("ref"), pr.get("changed_files"))


def _comment_referenced_prs(body: str) -> set[int]:
    return {int(m) for m in re.findall(r"(?m)^- #(\d+)\b", body or "")}


def _is_cleared_duplicate_comment(body: str) -> bool:
    if not body or not body.startswith(DUPLICATE_COMMENT_MARKER):
        return False
    if _comment_referenced_prs(body):
        return False
    return "当前没有检测到" in body or "暂未能确认" in body


def _bot_duplicate_markers(
    comments: Sequence[Any], *, marker: str = DUPLICATE_COMMENT_MARKER
) -> list[dict[str, Any]]:
    markers: list[dict[str, Any]] = []
    for comment in comments:
        if not isinstance(comment, dict):
            continue
        login = str((comment.get("user") or {}).get("login") or "")
        if login.endswith("[bot]") and str(comment.get("body") or "").startswith(marker):
            markers.append(comment)
    return markers


def _delete_extra_duplicate_comments(
    repo: str,
    number: int,
    extras: Sequence[dict[str, Any]],
    token: str,
    *,
    kind: str = "duplicate-work",
) -> None:
    for comment in extras:
        cid = comment.get("id")
        if not isinstance(cid, int):
            continue
        _gh_request("DELETE", f"{API_BASE}/repos/{repo}/issues/comments/{cid}", token)
        print(f"Deleted duplicate {kind} comment {cid} on #{number}")


def sync_duplicate_comment(
    repo: str,
    number: int,
    matches: dict[int, dict[str, Any]],
    token: str,
    *,
    complete: bool = True,
    sweep_complete: bool | None = None,
    truncated_prs: Sequence[int] = (),
    dry_run: bool = False,
    source_pr: dict[str, Any] | None = None,
) -> str:
    """Preserve positive evidence on API failures without freezing on single large PRs."""
    is_sweep_complete = complete if sweep_complete is None else sweep_complete
    trunc_set = {int(n) for n in truncated_prs if type(n) is int and n > 0}
    url = f"{API_BASE}/repos/{repo}/issues/{number}/comments?per_page=100"
    markers = _bot_duplicate_markers(_gh_paginate(url, token))
    existing: dict[str, Any] | None = markers[0] if markers else None
    if not matches and existing is None:
        return "unchanged"
    body = render_duplicate_comment(
        matches,
        complete=complete,
        sweep_complete=is_sweep_complete,
        truncated_prs=sorted(trunc_set),
    )
    if not is_sweep_complete and existing is not None:
        # Outer sweep itself failed (e.g. API error or page budget): preserve existing
        # non-cleared warning fail-closed, while still letting a new partial hit
        # replace any previously cleared comment (with or without truncated-PR notes).
        if not matches or not _is_cleared_duplicate_comment(str(existing.get("body") or "")):
            print(f"Incomplete overlap sweep on #{number}; keeping the existing warning comment.")
            return "unchanged"
    elif is_sweep_complete and trunc_set and existing is not None:
        # Outer sweep succeeded so all closed PRs and all non-truncated open PRs
        # are verified. Only preserve the existing comment if it already flagged
        # a still-open truncated PR whose full file list wasn't checked and that
        # does not survive into the newly rendered comment (accounting for ref caps).
        prev_refs = _comment_referenced_prs(str(existing.get("body") or ""))
        new_rendered_refs = _comment_referenced_prs(body)
        if (prev_refs & trunc_set) - new_rendered_refs:
            print(f"Truncated overlap sweep on #{number} affects prior match; keeping existing warning.")
            return "unchanged"
    if existing is not None:
        comment_id = existing.get("id")
        if str(existing.get("body") or "") == body or not isinstance(comment_id, int):
            if not dry_run and isinstance(comment_id, int) and len(markers) > 1:
                _delete_extra_duplicate_comments(repo, number, markers[1:], token)
            return "unchanged"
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
        # Another writer (e.g. a per-PR event run in a different concurrency group)
        # may have posted the marker after our first listing; reuse it instead of POST.
        recheck_markers = _bot_duplicate_markers(_gh_paginate(url, token))
        if recheck_markers and isinstance(recheck_markers[0].get("id"), int):
            canonical = recheck_markers[0]
            if str(canonical.get("body") or "") != body:
                _gh_request(
                    "PATCH", f"{API_BASE}/repos/{repo}/issues/comments/{canonical['id']}", token, {"body": body}
                )
                _delete_extra_duplicate_comments(repo, number, recheck_markers[1:], token)
                print(f"Updated concurrent duplicate-work comment on #{number}")
                return "updated"
            _delete_extra_duplicate_comments(repo, number, recheck_markers[1:], token)
            return "unchanged"
        _gh_request(
            "POST", f"{API_BASE}/repos/{repo}/issues/{number}/comments", token, {"body": body}
        )
        print(f"Posted duplicate-work warning on #{number}")
        return "created"
    comment_id = existing["id"]
    if dry_run:
        print(f"[dry-run] Would update duplicate-work comment {comment_id} on #{number}")
        return "dry-run"
    _gh_request(
        "PATCH", f"{API_BASE}/repos/{repo}/issues/comments/{comment_id}", token, {"body": body}
    )
    # Remove extras only after the canonical marker comment is up to date, so a failed
    # PATCH never leaves the PR without a warning comment.
    _delete_extra_duplicate_comments(repo, number, markers[1:], token)
    print(f"Updated duplicate-work comment on #{number}")
    return "updated"


def _nudge_entry(
    number: Any,
    title: str,
    author: str,
    labels: Any,
    draft: bool,
    head_ref: str,
) -> dict[str, Any]:
    return {
        "number": number,
        "title": title,
        "author": author,
        "labels": _extract_label_names({"labels": list(labels)}),
        "isDraft": draft,
        "headRefName": head_ref,
    }


def find_micro_pr_burst_for(
    number: int,
    title: str,
    source_pr: dict[str, Any] | None,
    open_pr_meta: dict[int, dict[str, Any]],
) -> dict[str, Any] | None:
    """Return the same-author same-law micro-PR burst containing this PR, if any."""
    author = str(((source_pr or {}).get("user") or {}).get("login") or "").strip()
    if not author:
        return None
    entries = [
        _nudge_entry(
            other,
            str(meta.get("title") or ""),
            str(meta.get("author") or ""),
            meta.get("labels") or (),
            bool(meta.get("draft")),
            str(meta.get("head_ref") or ""),
        )
        for other, meta in open_pr_meta.items()
    ]
    entries.append(
        _nudge_entry(
            number,
            title,
            author,
            (source_pr or {}).get("labels") or (),
            bool((source_pr or {}).get("draft")),
            str(((source_pr or {}).get("head") or {}).get("ref") or ""),
        )
    )
    bursts = analyze_micro_pr_bursts(
        entries, min_burst=BATCH_NUDGE_MIN_BURST, statute_matcher=_statute_index()
    )
    author_key = author.casefold()
    for burst in bursts:
        if number in burst["pr_numbers"] and str(burst.get("author") or "").casefold() == author_key:
            return burst
    return None

def render_batch_nudge_comment(burst: dict[str, Any], number: int) -> str:
    others = [n for n in burst.get("pr_numbers") or [] if n != number]
    listed = "、".join(f"#{n}" for n in others[:8])
    if len(others) > 8:
        others_text = f"另有 {listed} 等共 {len(others)} 个同批 PR"
    elif others:
        others_text = f"另有 {listed} 共 {len(others)} 个同批 PR"
    else:
        others_text = "含本 PR"
    lines = [
        BATCH_NUDGE_COMMENT_MARKER,
        "### 单条微 PR 聚集提示（可合批或改用 Stacked PR）",
        "",
        f"此 PR 打开或更新时，检测到同一作者在《{burst.get('law_name')}》下同时开放了 "
        f"{burst.get('count')} 个单条法条 PR（{others_text}）。",
        "",
        "依据 AGENTS.md 第四条第 2 款与 GOVERNANCE.md「Thematic Batching & Stacked PRs」，"
        "同一部法律的多个条文建议按章、节或专题合批提交，或拆分为主题连贯的 Stacked PR 链"
        "（子 PR 以父 PR 的分支为 base）；独立缺陷精证与定向修补不受此限。",
        "",
        "提示：当前 `pull_request` 触发只匹配 `base = main`，堆叠子 PR 只运行 PR Governance，"
        "不运行完整 `verify` / `verify-national`；父 PR 合入后请将子 PR 的 base 改回 `main` "
        "再等待完整核验。",
        "",
        "此提示仅作协作建议，不阻塞合并；随本 PR 更新自动刷新。",
    ]
    return "\n".join(lines) + "\n"


def sync_batch_nudge_comment(
    repo: str,
    number: int,
    burst: dict[str, Any] | None,
    token: str,
    *,
    dry_run: bool = False,
) -> str:
    if burst is None:
        return "unchanged"
    body = render_batch_nudge_comment(burst, number)
    url = f"{API_BASE}/repos/{repo}/issues/{number}/comments?per_page=100"
    markers = _bot_duplicate_markers(
        _gh_paginate(url, token), marker=BATCH_NUDGE_COMMENT_MARKER
    )
    existing = markers[0] if markers else None
    if existing is not None:
        comment_id = existing.get("id")
        if not isinstance(comment_id, int):
            return "unchanged"
        if str(existing.get("body") or "") == body:
            if not dry_run and len(markers) > 1:
                _delete_extra_duplicate_comments(
                    repo, number, markers[1:], token, kind="batch-nudge"
                )
            return "unchanged"
        if dry_run:
            print(f"[dry-run] Would update batch-nudge comment {comment_id} on #{number}")
            return "dry-run"
        _gh_request(
            "PATCH",
            f"{API_BASE}/repos/{repo}/issues/comments/{comment_id}",
            token,
            {"body": body},
        )
        _delete_extra_duplicate_comments(
            repo, number, markers[1:], token, kind="batch-nudge"
        )
        print(f"Updated batch-nudge comment on #{number}")
        return "updated"
    if dry_run:
        print(f"[dry-run] Would post batch-nudge comment on #{number}")
        return "dry-run"
    _gh_request(
        "POST", f"{API_BASE}/repos/{repo}/issues/{number}/comments", token, {"body": body}
    )
    print(f"Posted batch-nudge comment on #{number}")
    return "created"


def report_batch_nudge(
    repo: str,
    number: int,
    title: str,
    token: str,
    *,
    source_pr: dict[str, Any] | None,
    open_pr_meta: dict[int, dict[str, Any]],
    dry_run: bool = False,
) -> str:
    burst = find_micro_pr_burst_for(number, title, source_pr, open_pr_meta)
    if burst is None:
        return "unchanged"
    return sync_batch_nudge_comment(repo, number, burst, token, dry_run=dry_run)


def report_duplicate_work(
    repo: str,
    number: int,
    title: str,
    files: PrFileChanges,
    token: str,
    *,
    dry_run: bool = False,
    source_pr: dict[str, Any] | None = None,
    precomputed_sweep: OpenPrFileSweep | None = None,
    blob_cache: dict[str, str | None] | None = None,
    batch_nudge: bool = True,
) -> str:
    own_statutes = find_statute_ids(title)
    own_title_articles = extract_title_articles(title, own_statutes)
    current_author = str(((source_pr or {}).get("user") or {}).get("login") or "")
    current_head_sha = str(((source_pr or {}).get("head") or {}).get("sha") or "")
    current_base_sha = str(((source_pr or {}).get("base") or {}).get("sha") or "")
    current_files = set(files.paths)
    excluded: set[int] = {number}

    # Single sweep covers open PR metadata (incl. drafts), real changed files
    # (paginated beyond 100 files), and coverage shard paths.
    sweep: OpenPrFileSweep | None = None
    open_pr_meta: dict[int, dict[str, Any]] = {}
    overlaps: dict[int, list[str]] = {}
    sweep_complete = True
    truncated_prs: list[int] = []

    if precomputed_sweep is not None:
        sweep = precomputed_sweep
        open_pr_meta = {
            other: meta
            for other, meta in sweep.pr_meta.items()
            if other != number
        }
        if current_files:
            for other, touched in sweep.touched_files_by_pr.items():
                if other == number:
                    continue
                shared = current_files & touched
                if shared:
                    overlaps[other] = sorted(shared)
        sweep_complete = sweep.sweep_complete
        truncated_prs = [n for n in sweep.truncated_prs if n != number]
    elif current_files:
        if find_path_overlaps is _DEFAULT_FIND_PATH_OVERLAPS:
            sweep = _sweep_open_pr_files(repo, number, current_files, excluded, token)
            overlaps = sweep.overlaps
            open_pr_meta = sweep.pr_meta
            sweep_complete = sweep.sweep_complete
            truncated_prs = sweep.truncated_prs
        else:
            if own_statutes:
                for pr in fetch_open_pr_metadata(repo, token):
                    other = pr["number"]
                    if other == number:
                        continue
                    if _is_duplicate_ignored_actor(pr["head_ref"], str(pr.get("author") or "")):
                        excluded.add(other)
                        continue
                    open_pr_meta[other] = pr
            overlaps, sweep_complete = find_path_overlaps(
                repo, number, current_files, excluded, token
            )
    elif own_statutes:
        for pr in fetch_open_pr_metadata(repo, token):
            other = pr["number"]
            if other == number or _is_duplicate_ignored_actor(pr["head_ref"], str(pr.get("author") or "")):
                continue
            open_pr_meta[other] = pr

    # Collect exact (law_id, article) coverage shards for current PR and candidate
    # open PRs when coverage shards are involved.
    if precomputed_sweep is not None:
        own_cov_entries: list[tuple[str, str]] = list(
            precomputed_sweep.coverage_files_by_pr.get(number, ())
        )
    else:
        own_cov_entries = [
            (p, "ADDED" if p in files.added else "MODIFIED")
            for p in sorted(dict.fromkeys(files.destinations))
            if p.startswith("data/semantic_coverage/") and p.endswith(".json")
        ]
    short_titles = _statute_short_titles()
    own_all_statutes: dict[str, str] = dict(own_statutes)
    coverage_by_pr: dict[int, dict[str, set[str]]] = {}
    if sweep is not None and (own_cov_entries or own_statutes):
        # When the PR title uses an unindexed abbreviation (e.g. "刑诉法") or omits the
        # statute name, resolve the current PR's own coverage shards first so we know its
        # law_ids for prioritizing candidate open PRs.
        own_resolved_early = False
        if own_cov_entries and not own_statutes and re.fullmatch(r"[0-9a-f]{40}", current_head_sha):
            own_only = _collect_coverage_articles_by_pr(
                repo,
                {number: (current_head_sha, current_base_sha, own_cov_entries)},
                token,
                blob_cache=blob_cache,
            )
            coverage_by_pr.update(own_only)
            own_resolved_early = True
            for law_id in own_only.get(number, {}):
                if law_id in short_titles:
                    own_all_statutes.setdefault(law_id, short_titles[law_id])

        cov_requests: dict[int, tuple[str, str, list[tuple[str, str]]]] = {}
        if not own_resolved_early and own_cov_entries and re.fullmatch(r"[0-9a-f]{40}", current_head_sha):
            cov_requests[number] = (current_head_sha, current_base_sha, own_cov_entries)
        # Prioritize open PRs sharing a statute title, then any open PR with a
        # coverage shard in the same filename prefix family (to catch retitled PRs).
        own_cov_prefixes = {
            Path(p).name.split("-", 1)[0]
            for p, _ in own_cov_entries
            if "-" in Path(p).name
        }
        prioritized: list[tuple[int, int]] = []
        peer_coverage_count = sum(1 for other in sweep.coverage_files_by_pr if other != number)
        for other, entries in sweep.coverage_files_by_pr.items():
            if other == number:
                continue
            meta = open_pr_meta.get(other) or {}
            other_statutes = find_statute_ids(str(meta.get("title") or ""))
            shares_statute = bool(set(own_all_statutes) & set(other_statutes))
            other_prefixes = {
                Path(p).name.split("-", 1)[0]
                for p, _ in entries
                if "-" in Path(p).name
            }
            shares_prefix = bool(own_cov_prefixes & other_prefixes)
            if shares_statute:
                prioritized.append((0, other))
            elif shares_prefix or (own_cov_entries and peer_coverage_count <= 25):
                prioritized.append((1, other))
        for _, other in sorted(prioritized):
            meta = open_pr_meta[other]
            cov_requests[other] = (
                str(meta.get("head_sha") or ""),
                str(meta.get("base_sha") or ""),
                sweep.coverage_files_by_pr[other],
            )
        if cov_requests:
            coverage_by_pr.update(
                _collect_coverage_articles_by_pr(
                    repo, cov_requests, token, blob_cache=blob_cache
                )
            )

    own_cov_articles = coverage_by_pr.get(number, {})
    for law_id in own_cov_articles:
        if law_id not in own_all_statutes and law_id in short_titles:
            own_all_statutes[law_id] = short_titles[law_id]
    article_counts = _statute_article_counts()

    matches: dict[int, dict[str, Any]] = {}
    candidate_numbers = sorted(set(open_pr_meta) | set(overlaps))
    for other in candidate_numbers:
        meta = open_pr_meta.get(other) or {}
        other_author = str(meta.get("author") or "")
        is_same_author = _same_human_author(current_author, other_author)
        is_draft = bool(meta.get("draft"))
        other_title = str(meta.get("title") or "")
        other_statutes = find_statute_ids(other_title)
        other_title_articles = extract_title_articles(other_title, other_statutes)
        other_cov_articles = coverage_by_pr.get(other, {})

        # 1. File overlaps split into core content vs shared scripts/docs,
        # ignoring auto-generated department/global aggregate files.
        raw_shared_files = overlaps.get(other, [])
        content_files = [p for p in raw_shared_files if _classify_overlap_path(p) == "content"]
        shared_files = [p for p in raw_shared_files if _classify_overlap_path(p) == "shared_file"]

        # 2. Statute & article-level comparison across both coverage shards and titles.
        shared_articles: dict[str, list[str]] = {}
        broad_small_statutes: list[str] = []
        broad_large_statutes: list[str] = []

        other_all_law_ids = set(other_statutes) | set(other_cov_articles)
        for law_id in sorted(set(own_all_statutes) & other_all_law_ids):
            law_name = own_all_statutes[law_id]
            own_known = set(own_title_articles.get(law_id, ())) | set(own_cov_articles.get(law_id, ()))
            other_known = set(other_title_articles.get(law_id, ())) | set(other_cov_articles.get(law_id, ()))
            if own_known and other_known:
                common = sorted(own_known & other_known, key=_article_sort_key)
                if common:
                    shared_articles[law_name] = common
                # Both sides have explicit disjoint articles: zero false alarm!
                continue
            # At least one side did not enumerate specific articles.
            # Skip same-author broad-statute matches (normal chapter-batching).
            if is_same_author:
                continue
            art_count = article_counts.get(law_id, 0)
            if art_count >= LARGE_STATUTE_ARTICLE_THRESHOLD:
                broad_large_statutes.append(law_name)
            else:
                broad_small_statutes.append(law_name)

        # Suppress same-author pure statute matches (even if articles overlap slightly
        # in split series, only surface real same-file edits as reference).
        if is_same_author:
            shared_articles = {}
            broad_small_statutes = []
            broad_large_statutes = []

        if not (shared_articles or content_files or shared_files or broad_small_statutes or broad_large_statutes):
            continue

        if shared_articles or content_files:
            tier = "reference" if is_same_author else "high"
        elif shared_files:
            tier = "reference" if is_same_author else "conflict"
        elif broad_small_statutes:
            tier = "high"
        else:
            tier = "reference"

        statutes_list = sorted(dict.fromkeys([*broad_small_statutes, *broad_large_statutes]))
        matches[other] = {
            "tier": tier,
            "is_draft": is_draft,
            "same_author": is_same_author,
            "shared_articles": shared_articles,
            "statutes": statutes_list,
            "broad_statute": bool(broad_large_statutes and not broad_small_statutes),
            "content_files": content_files,
            "shared_files": shared_files,
        }

    # Pure same-author overlaps alone never warrant a new warning comment.
    if matches and all(entry.get("same_author") for entry in matches.values()):
        matches = {}

    if precomputed_sweep is not None:
        own_files_complete = bool(
            (precomputed_sweep.pr_meta.get(number) or {}).get("files_complete")
        )
    else:
        own_files_complete = (
            files.complete_for(source_pr.get("changed_files"))
            if source_pr is not None
            else True
        )
    overall_sweep_complete = sweep_complete and own_files_complete
    overall_complete = overall_sweep_complete and not truncated_prs

    outcome = sync_duplicate_comment(
        repo,
        number,
        matches,
        token,
        complete=overall_complete,
        sweep_complete=overall_sweep_complete,
        truncated_prs=truncated_prs,
        dry_run=dry_run,
        source_pr=source_pr,
    )
    if batch_nudge:
        report_batch_nudge(
            repo,
            number,
            title,
            token,
            source_pr=source_pr,
            open_pr_meta=open_pr_meta,
            dry_run=dry_run,
        )
    return outcome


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


def run_duplicates_backfill(
    repo: str,
    token: str,
    *,
    dry_run: bool = False,
) -> dict[str, int]:
    """Refresh duplicate-work warning comments for all open non-draft pull requests.

    Sweeps all open PRs (including drafts as overlap peers) in one paginated pass
    and fails closed if the outer open-PR sweep is truncated or incomplete.
    """
    sweep = _sweep_open_pr_files(repo, 0, set(), set(), token)
    if not sweep.sweep_complete:
        raise RuntimeError(
            "Open PR sweep was incomplete or truncated during duplicates backfill; "
            "refusing to update or clear duplicate-work comments"
        )
    target_numbers = sorted(
        number
        for number, meta in sweep.pr_meta.items()
        if not meta.get("draft")
    )
    counts: dict[str, int] = {
        "scanned": 0,
        "created": 0,
        "updated": 0,
        "unchanged": 0,
        "dry-run": 0,
        "skipped": 0,
    }
    blob_cache: dict[str, str | None] = {}
    for number in target_numbers:
        meta = sweep.pr_meta[number]
        pr, _ = _gh_request("GET", f"{API_BASE}/repos/{repo}/pulls/{number}", token)
        if not isinstance(pr, dict) or pr.get("state") != "open" or pr.get("draft") is not False:
            print(f"Skipping PR #{number} during duplicates backfill: not an open non-draft PR.")
            counts["skipped"] += 1
            continue
        head = pr.get("head") or {}
        head_ref = str(head.get("ref") or "")
        author_login = str((pr.get("user") or {}).get("login") or "")
        if _is_duplicate_ignored_actor(head_ref, author_login):
            counts["skipped"] += 1
            continue
        live_title = str(pr.get("title") or "")
        live_head_sha = str(head.get("sha") or "")
        live_changed_files = pr.get("changed_files")
        if (
            live_title != meta["title"]
            or (meta["head_sha"] and live_head_sha != meta["head_sha"])
            or (type(meta.get("changed_files")) is int and live_changed_files != meta["changed_files"])
        ):
            print(f"Skipping PR #{number} during duplicates backfill: PR changed since sweep.")
            counts["skipped"] += 1
            continue
        touched = tuple(sorted(sweep.touched_files_by_pr.get(number, ())))
        changed_files = PrFileChanges(destinations=touched, renamed_from={}, count=len(touched))
        outcome = report_duplicate_work(
            repo,
            number,
            live_title,
            changed_files,
            token,
            dry_run=dry_run,
            source_pr=pr,
            precomputed_sweep=sweep,
            blob_cache=blob_cache,
            batch_nudge=False,
        )
        counts["scanned"] += 1
        counts[outcome] = counts.get(outcome, 0) + 1
    print(
        f"duplicates backfill: {counts['scanned']} open non-draft PRs "
        f"(created={counts['created']}, updated={counts['updated']}, "
        f"unchanged={counts['unchanged']}, dry_run={counts['dry-run']}, "
        f"skipped={counts['skipped']})"
    )
    return counts


_OPEN_QUERY = """
query($owner:String!, $name:String!, $cursor:String) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:40, after:$cursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number headRefOid mergeable reviewDecision isCrossRepository maintainerCanModify createdAt updatedAt author { login }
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
        comments(last:50) {
          pageInfo { hasPreviousPage }
          nodes { body createdAt author { login __typename } }
        }
        commits(last:1) { nodes { commit { oid committedDate statusCheckRollup {
          state contexts(first:50) {
            pageInfo { hasNextPage }
            nodes { ... on CheckRun { name conclusion status completedAt } }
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
# An unspaced PASS/FAIL pair enumerates pass-or-fail outcomes rather than asserting a failure.
_AUDIT_PASS_FAIL_ENUM = re.compile(r"(?<![A-Za-z0-9])PASS/FAIL(?![A-Za-z0-9])")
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
_AUDIT_V2_ADVISORY_CATEGORY: dict[str, str] = {
    "**非阻塞后继增强**": "followup",
    "### 非阻塞后继增强": "followup",
    "**仓库自进化建议**": "evolution",
    "### 仓库自进化建议": "evolution",
    "**流程改进建议**": "evolution",
    "### 流程改进建议": "evolution",
    "**Micro-RSI**": "evolution",
    "### Micro-RSI": "evolution",
}
_AUDIT_V2_MICRO_RSI = frozenset(_AUDIT_V2_ADVISORY_CATEGORY)
_AUDIT_CLEAR_UNVERIFIED_RE = re.compile(
    r"(?:补验核销|核销待核|Verified-Unverified)[ \t]*[:：]?[ \t]*@([A-Za-z0-9][A-Za-z0-9-]{0,38})[ \t]*[:：—–\-][ \t]*(.+)"
)
_AUDIT_CLEAR_DENIAL_RE = re.compile(
    r"(?:不予|不能|不可|无法|未予|暂不|拒绝|并非|不是)[ \t]*(?:执行)?[ \t]*(?:补验|核销|解除|通过)|待原作者"
)
_AUDIT_INLINE_BACKTICK_SPAN_RE = re.compile(r"`[^`]*`")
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
    scan_text = _AUDIT_PASS_FAIL_ENUM.sub("STATUS", text)
    if status == "BLOCK" or _AUDIT_CONFLICT.search(scan_text) or (slash and _AUDIT_SLASH_BLOCK.match(lead)):
        return "BLOCK"
    unverified = bool(
        status == "UNVERIFIED" or _AUDIT_UNVERIFIED.search(scan_text)
        or (slash and _AUDIT_SLASH_UNVERIFIED.match(lead))
    )
    # Search only the gap since the last token, even in a long list.
    start = 0
    for match in _AUDIT_ZH_STATUS.finditer(scan_text):
        clause = _AUDIT_ZH_CLAUSE_BREAK.split(scan_text[start:match.start()])[-1]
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


def _has_substantive_clearance_rationale(evidence: str) -> bool:
    without_code = _AUDIT_INLINE_BACKTICK_SPAN_RE.sub("", evidence).strip(" \t\u3000—–-:：。.;,，\x00")
    if len(_AUDIT_RATIONALE_CONTENT.findall(without_code)) < 4:
        return False
    if _AUDIT_CLEAR_DENIAL_RE.search(without_code):
        return False
    return True


def _audit_details(
    body: str,
    head: str,
    *,
    successor_clearances: set[str] | None = None,
) -> tuple[str | None, str | None, bool]:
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
        micro_categories = [_AUDIT_V2_ADVISORY_CATEGORY[body_lines[i].lstrip(" ")] for i in micro_indices]
        invalid = (
            len(set(micro_categories)) != len(micro_categories)
            or any(body_lines[i] != body_lines[i].lstrip(" ") for i in micro_indices)
        )
        if micro_indices:
            audit_lines = body_lines[: micro_indices[0]]
            micro_idx_set = set(micro_indices)
            micro_lines = [
                line for idx, line in enumerate(body_lines[micro_indices[0] + 1 :], start=micro_indices[0] + 1)
                if idx not in micro_idx_set
            ]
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
        explicit_clearances: set[str] = set()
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
                    # Only an explicit directive anchored at the very start of a canonical
                    # PASS rationale counts as a clearance; advisory prose, inline code
                    # examples, HTML-comment splices, and negated sentences never clear.
                    clear = _AUDIT_CLEAR_UNVERIFIED_RE.fullmatch(tail.lstrip(" \t\u3000—–-:："))
                    if clear and _has_substantive_clearance_rationale(clear.group(2)):
                        explicit_clearances.add(clear.group(1).casefold())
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
            if successor_clearances is not None:
                successor_clearances.update(explicit_clearances)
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
    # Split explicit BLOCK objections from UNVERIFIED (missing-evidence) locks:
    # an independent successor reviewer may explicitly clear an absent reviewer's UNVERIFIED
    # via `补验核销 @<login>：<独立实证>` inside a full V2 CONVERGED audit on the same HEAD,
    # while explicit BLOCK objections can still only be cleared by the objecting reviewer.
    unresolved_block: dict[str, bool] = {}
    unresolved_unverified: dict[str, bool] = {}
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
        body_text = review.get("body") or ""
        # Parse an audit independently of the formal approval bit.
        successor_clearances: set[str] = set()
        if state in ("COMMENTED", "APPROVED"):
            verdict, proto, hi_ok = _audit_details(
                body_text, head, successor_clearances=successor_clearances
            )
        else:
            verdict, proto, hi_ok = ("", None, False)
        latest[key] = (state, verdict, proto, hi_ok)
        if verdict == "CHANGES_REQUIRED" or (verdict is None and proto is None):
            needs_v2_hi = unresolved_block.get(key, False) or (proto == "v2" and high_impact_needed is not False)
            unresolved_block[key] = needs_v2_hi
        elif verdict is None:
            needs_v2_hi = unresolved_unverified.get(key, False) or (proto == "v2" and high_impact_needed is not False)
            unresolved_unverified[key] = needs_v2_hi
        elif verdict == "CONVERGED":
            for bucket in (unresolved_block, unresolved_unverified):
                if key not in bucket:
                    continue
                if bucket[key]:
                    if proto == "v2" and (hi_ok or high_impact_needed is False):
                        bucket.pop(key, None)
                elif proto == "v1" or hi_ok or high_impact_needed is False:
                    bucket.pop(key, None)
            if proto == "v2" and unresolved_unverified:
                for target_key in successor_clearances:
                    if target_key == key or target_key not in unresolved_unverified:
                        continue
                    needs_v2_hi = unresolved_unverified[target_key]
                    if not needs_v2_hi or hi_ok or high_impact_needed is False:
                        unresolved_unverified.pop(target_key, None)

    if unresolved_block or unresolved_unverified or any(state == "CHANGES_REQUESTED" for state, _, _, _ in latest.values()):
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


_REQUIRED_CHECKS: frozenset[str] = frozenset({"verify", "verify-national"})


def _extract_unambiguous_required_checks(
    context_nodes: list[dict[str, Any]],
) -> dict[str, dict[str, Any]] | None:
    """Return the single completed record per required check, or None if missing or ambiguous."""
    by_name: dict[str, dict[str, Any]] = {}
    for node in context_nodes:
        if not isinstance(node, dict):
            continue
        name = node.get("name")
        if name not in _REQUIRED_CHECKS:
            continue
        if name in by_name:
            # Duplicate same-name required checks (e.g. SUCCESS + SKIPPED/NEUTRAL or duplicate
            # SUCCESS without unambiguous workflow/attempt resolution) must stay ambiguous.
            return None
        by_name[name] = node
    if set(by_name) != _REQUIRED_CHECKS:
        return None
    if not all(
        run.get("status") == "COMPLETED"
        and isinstance(run.get("conclusion"), str)
        and bool(run["conclusion"])
        for run in by_name.values()
    ):
        return None
    return by_name


def _required_checks_passed(context_nodes: list[dict[str, Any]]) -> bool:
    """Only classify one settled, unambiguous SUCCESS per required check."""
    runs = _extract_unambiguous_required_checks(context_nodes)
    return runs is not None and all(run.get("conclusion") == "SUCCESS" for run in runs.values())


def _required_checks_failed(context_nodes: list[dict[str, Any]]) -> bool:
    """Only classify one settled, unambiguous failure across required checks."""
    runs = _extract_unambiguous_required_checks(context_nodes)
    if runs is None:
        return False
    failures = {"FAILURE", "TIMED_OUT"}
    outcomes = {run.get("conclusion") for run in runs.values()}
    return outcomes <= failures | {"SUCCESS"} and bool(outcomes & failures)


def _extract_ci_failed_at(context_nodes: list[dict[str, Any]]) -> str | None:
    """Return the settled completion timestamp of a confirmed required-check failure, or None."""
    runs = _extract_unambiguous_required_checks(context_nodes)
    if runs is None:
        return None
    completed_times: list[datetime] = []
    for run in runs.values():
        dt = _parse_iso_dt(run.get("completedAt"))
        if dt is None or dt.tzinfo is None:
            return None
        completed_times.append(dt.astimezone(timezone.utc))
    return max(completed_times).replace(microsecond=0).isoformat().replace("+00:00", "Z")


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
    head_oid = node.get("headRefOid")
    valid_head_oid = isinstance(head_oid, str) and _AUDIT_HEAD_SHA.fullmatch(head_oid) is not None
    commits = node["commits"].get("nodes")
    commit_node = commits[-1] if isinstance(commits, list) and commits else None
    commit_obj = commit_node.get("commit") if isinstance(commit_node, dict) else None
    commit_matches_head = valid_head_oid and isinstance(commit_obj, dict) and commit_obj.get("oid") == head_oid
    # Only a current commit can supply CI evidence, including an explicit null rollup.
    rollup_present = commit_matches_head and "statusCheckRollup" in commit_obj
    rollup = commit_obj.get("statusCheckRollup") if rollup_present else None
    contexts = rollup.get("contexts") if isinstance(rollup, dict) else None
    raw_nodes = contexts.get("nodes") if isinstance(contexts, dict) else None
    nodes_valid = isinstance(raw_nodes, list) and all(isinstance(c, dict) for c in raw_nodes)
    context_nodes = (
        raw_nodes
        if nodes_valid
        else ([c for c in raw_nodes if isinstance(c, dict)] if isinstance(raw_nodes, list) else [])
    )
    page_info = contexts.get("pageInfo") if isinstance(contexts, dict) else None
    complete = (
        isinstance(rollup, dict)
        and nodes_valid
        and isinstance(page_info, dict)
        and page_info.get("hasNextPage") is False
    )

    has_action_required = isinstance(rollup, dict) and (
        rollup.get("state") == "ACTION_REQUIRED"
        or any(
            c.get("conclusion") == "ACTION_REQUIRED" or c.get("status") == "ACTION_REQUIRED"
            for c in context_nodes
        )
    )
    if has_action_required:
        checks_detail = "ACTION_REQUIRED"
    elif complete and rollup.get("state") == "SUCCESS" and _required_checks_passed(context_nodes):
        checks_detail = "SUCCESS"
    elif complete and rollup.get("state") == "FAILURE" and _required_checks_failed(context_nodes):
        checks_detail = "FAILURE"
    elif rollup_present and (
        rollup is None
        or (complete and not context_nodes)
    ):
        checks_detail = "MISSING"
    elif rollup_present and isinstance(rollup, dict):
        checks_detail = "OTHER"
    else:
        checks_detail = "UNKNOWN"
    passed = checks_detail == "SUCCESS"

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
    head_commit_utc = (
        head_commit_dt.astimezone(timezone.utc)
        if head_commit_dt is not None and head_commit_dt.tzinfo is not None
        else None
    )
    head_revised_at = (
        head_commit_utc.replace(microsecond=0).isoformat().replace("+00:00", "Z")
        if head_commit_utc is not None
        else None
    )
    ci_failed_at = _extract_ci_failed_at(context_nodes) if checks_detail == "FAILURE" else None

    comment_nodes, comments_complete = _iter_pr_comments(node.get("comments"))
    # Replies and schedules can also be submitted as reviews.
    raw_review_nodes, reviews_complete = _iter_pr_comments(node.get("reviews"))
    comments_complete = (
        comments_complete is True and reviews_complete is True
        and _author_times_known(comment_nodes, raw_review_nodes, author)
    )
    draft_reserved_in_comments, latest_author_comment_utc, author_schedule_declared = (
        _extract_comment_signals(
            comment_nodes,
            author if isinstance(author, str) else None,
            reviews=raw_review_nodes,
            head_commit_utc=head_commit_utc,
        )
    )
    latest_author_comment_at = (
        latest_author_comment_utc.replace(microsecond=0).isoformat().replace("+00:00", "Z")
        if latest_author_comment_utc is not None
        else None
    )
    current_head_cr_reviews = [
        r for r in all_cr_reviews
        if valid_head_oid and (r.get("commit") or {}).get("oid") == head_oid
    ]
    current_head_cr_times: list[datetime] = []
    current_head_cr_times_complete = bool(current_head_cr_reviews)
    for r in current_head_cr_reviews:
        dt = _parse_iso_dt(r.get("submittedAt"))
        if dt is None or dt.tzinfo is None:
            current_head_cr_times_complete = False
            break
        current_head_cr_times.append(dt.astimezone(timezone.utc))

    unanswered_cr_times = [
        dt
        for dt in current_head_cr_times
        if (head_commit_utc is None or dt >= head_commit_utc)
        and (latest_author_comment_utc is None or dt > latest_author_comment_utc)
    ]
    earliest_unanswered_cr_at = (
        min(unanswered_cr_times).replace(microsecond=0).isoformat().replace("+00:00", "Z")
        if opinions_complete
        and comments_complete
        and commit_matches_head
        and current_head_cr_times_complete
        and unanswered_cr_times
        else None
    )

    meta: dict[str, Any] = {
        "mergeable": node["mergeable"],
        "approval_seen": bool(approvals),
        "approved_head": opinions_complete and valid_head_oid and any(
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
    if earliest_unanswered_cr_at is not None:
        meta["earliest_unanswered_cr_at"] = earliest_unanswered_cr_at
    if ci_failed_at is not None:
        meta["ci_failed_at"] = ci_failed_at
    if latest_author_comment_at is not None:
        meta["latest_author_comment_at"] = latest_author_comment_at
    if author_schedule_declared:
        meta["author_schedule_declared"] = True
    if draft_reserved_in_comments:
        meta["draft_reserved"] = True
    meta["comments_complete"] = comments_complete is True
    if valid_head_oid:
        meta["head_sha"] = head_oid
    if head_revised_at is not None:
        meta["head_revised_at"] = head_revised_at
    if isinstance(node.get("isCrossRepository"), bool):
        meta["is_cross_repository"] = node["isCrossRepository"]
    if isinstance(node.get("maintainerCanModify"), bool):
        meta["maintainer_can_modify"] = node["maintainerCanModify"]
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
        head_sha_rest = (pr.get("head") or {}).get("sha")
        node = pr_nodes.get((pr["number"], head_sha_rest))
        meta = (
            _review_metadata(node, files=files, files_complete=files_complete)
            if node is not None
            else {
                "mergeable": "UNKNOWN",
                "comments_complete": False,
                "files": files,
                "files_complete": files_complete,
                **({"head_sha": head_sha_rest} if isinstance(head_sha_rest, str) and head_sha_rest else {}),
            }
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
        if "maintainer_can_modify" not in meta and isinstance(pr.get("maintainer_can_modify"), bool):
            rest_extras["maintainer_can_modify"] = pr["maintainer_can_modify"]
        # Snapshot exports omit the raw PR body. Preserve visible author intent before dropping it.
        visible_body = _visible_pr_body(pr)
        if _AUTHOR_SCHEDULE_RE.search(visible_body):
            rest_extras["author_schedule_declared"] = True
        if bool(pr.get("draft", False)) and _DRAFT_RESERVED_RE.search(visible_body):
            rest_extras["draft_reserved"] = True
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
    parser.add_argument(
        "--duplicates-backfill",
        action="store_true",
        help="Refresh duplicate-work warning comments for all open non-draft pull requests",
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
            or args.duplicates_backfill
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
        args.duplicates_backfill,
    ]
    if any(governance_modes):
        if sum(governance_modes) != 1:
            parser.error(
                "choose only one of --governance-event, --governance-item, "
                "--merge-gate-backfill, --duplicates-backfill"
            )
        if args.triage_event is not None or args.triage_item is not None:
            parser.error("triage and governance modes cannot be combined")
        if args.governance_item is not None and args.governance_item <= 0:
            parser.error("--governance-item must be a positive pull request number")
        token = _resolve_github_token()
        if args.governance_event is not None:
            run_governance_event(args.governance_event, args.repo, token, dry_run=args.dry_run)
        elif args.governance_item is not None:
            run_governance_item(args.repo, args.governance_item, token, dry_run=args.dry_run)
        elif args.merge_gate_backfill:
            run_merge_gate_backfill(args.repo, token, dry_run=args.dry_run)
        else:
            run_duplicates_backfill(args.repo, token, dry_run=args.dry_run)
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
