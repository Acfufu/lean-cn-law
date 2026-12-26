#!/usr/bin/env python3
"""Executable Agent Self-Evolution Queue and safe collaboration hygiene.

Turns live repository state (GitHub Actions workflow health, local transition debt,
open/merged PR signals, deadlocks, hotspots, Issues, and Discussions) into an
immediately executable `[Agent Queue]` so any passing agent can pick off a P0/P1
fix in a separate small PR without waiting for human prompting:
1. Detects broken workflows on `main` (including `startup_failure` and consecutive
   failures), expired transition whitelists, deadlocked approved PRs, multi-round
   circuit breakers, conflict hotspots, recurring review/preflight friction clusters,
   and structural subtraction targets.
2. Emits a compact machine-executable Markdown/JSON task pool (`--agent-queue`, with
   `--offline` local-debt support) and syncs it into the single rolling `[Agent Queue]`
   Issue while preserving its editable strategic agenda block (`<!-- evolution-agenda -->`).
3. Provides fail-closed, `--dry-run`-by-default hygiene hooks:
   - Upsert the rolling `[Agent Queue]` Issue (`--update-radar-issue`);
   - Resolve strictly `isOutdated=True` `@copilot-pull-request-reviewer` threads on
     HEAD-approved, double-green, zero-blocking-label Ready PRs (`--resolve-outdated-bot-threads`);
   - Warn unreserved Drafts idle `>= 12h` and close only when BOTH idle `>= 24h` AND
     `>= 12h` after that warning (`--enforce-stale-drafts`, preserving branches);
   - Reconcile GitHub native Auto-Merge (`--reconcile-auto-merge`).
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import dataclasses
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
from typing import Any, Callable, Sequence
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_REPO = "lean-cn-law/lean-cn-law"
AGENT_QUEUE_BRANCH = "agent-queue"
AGENT_QUEUE_RAW_URL = "https://raw.githubusercontent.com/{repo}/agent-queue/queue.json"
AGENT_FOLLOWUPS_RAW_URL = "https://raw.githubusercontent.com/{repo}/agent-queue/followups.json"
RADAR_MARKER = "<!-- rsi-self-diagnosis-radar -->"
RADAR_SEARCH_TAG = "[Agent Queue]"
LEGACY_RADAR_TAGS: tuple[str, ...] = ("[Agent Queue]", "[RSI Radar]")
RADAR_TITLE = "[Agent Queue] 仓库自进化任务池（供进仓 Agent 顺手认领 · 修完自动消项）"
QUEUE_JSON_START = "<!-- agent-queue-json:start -->"
QUEUE_JSON_END = "<!-- agent-queue-json:end -->"
AGENDA_START = "<!-- evolution-agenda:start -->"
AGENDA_END = "<!-- evolution-agenda:end -->"
STALE_DRAFT_REMINDER_MARKER = "<!-- stale-draft-reminder -->"
DUPLICATE_BOT_MARKER = "<!-- pr-governance:duplicates -->"
OPEN_PR_COMMENT_WINDOW = 20
DUPLICATE_BOT_LOGINS: frozenset[str] = frozenset({"github-actions", "github-actions[bot]"})
SHARED_AGENT_APP_LOGINS: frozenset[str] = frozenset({"lean-cn-law-agent", "lean-cn-law-agent[bot]"})
_DUP_INCOMPLETE_MARKER = "本次重叠检索未完整完成"
_DUP_MATCH_BULLET_RE = re.compile(r"(?m)^\s*-\s+#(\d+)\b")
_ARTICLE_CLAUSE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇、,，/与和及—–\-~～至到\s]+?)\s*条"
    r"(?:\s*(之\s*[0-9一二两三四五六七八九十]+(?:\s*[、,，/与和及]\s*之\s*[0-9一二两三四五六七八九十]+)*))?"
)
_CROSS_ARTICLE_RANGE_RE = re.compile(
    r"第\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条\s*(?:—{1,2}|–{1,2}|-{1,2}|~{1,2}|～{1,2}|至|到)\s*第?\s*([0-9一二两三四五六七八九十百千零〇]+)\s*条"
)
_CHAPTER_OR_WHOLE_LAW_TITLE_RE = re.compile(r"(?:全法|整法|第\s*[0-9一二两三四五六七八九十百千]+\s*[编章节批])")
_MICRO_PR_EXEMPT_TITLE_RE = re.compile(r"^(?:fix|refactor|docs|test|chore|perf)\b|^feat\(\s*findings\s*\)", re.I)
_MICRO_PR_EXEMPT_LABELS: frozenset[str] = frozenset({"kind:defect", "kind:bug", "kind:infra", "kind:legal-review"})
_RSE_CN_DIGIT: dict[str, int] = {
    "零": 0, "〇": 0, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4,
    "五": 5, "六": 6, "七": 7, "八": 8, "九": 9,
}
_RSE_CN_UNIT: dict[str, int] = {"十": 10, "百": 100, "千": 1000}

EMERGING_CLUSTER = "新涌现演进信号（待提炼新方向）"

DEFAULT_EVOLUTION_AGENDA = """\
> 维护者与 Agent 可直接编辑本区块（自动刷新保留原文）；想提新方向可直接在本帖评论或直接开独立小 PR。

1. **使命覆盖跃迁**：推进全国 300 部法 23,249 条全量机器核验（NormVerify 分子口径与批量流水线），兑现已建深度语义与司法解释/案例校准。
2. **形式化内核与预检前移**：把一线高频审稿返工下沉进 `CnLaw/Kernel/` 与 `scripts/preflight_pr.py`，逼近 100% 一次收敛。
3. **10x 规模底座与持续做减法**：前瞻排查 CI 耗时、热点冲突与扩展悬崖，及时清退过期过渡白名单与重叠脚本。
4. **法学零代码闭环与自治社区**：打通待复核线索流转，统筹 PR、Issue、Discussion 与 Skill 自校准，让每个进仓 Agent 成为自愈细胞。"""

BLOCKING_LABELS: frozenset[str] = frozenset(
    {"needs-legal-review", "needs-decision", "needs-owner-decision", "do-not-merge"}
)
AUTO_RESOLVE_BOT_LOGINS: frozenset[str] = frozenset({"copilot-pull-request-reviewer"})
TRUSTED_APPROVER_ASSOCIATIONS: frozenset[str] = frozenset({"OWNER", "MEMBER", "COLLABORATOR"})
_HEAD_SHA_RE = re.compile(r"^[0-9a-f]{40}$")
_HIGH_IMPACT_DECL_RE = re.compile(r"\*\*(?:High-Impact|高影响基建)\*\*\s*[:：]\s*(?:REQUIRED|必查)")
_CONVERGED_RE = re.compile(r"(?m)^\s*(?:\*\*|__)?VERDICT:\s*(?:\*\*|__)?CONVERGED(?:\*\*|__)?\s*$")

DRAFT_RESERVATION_KEYWORDS: tuple[str, ...] = (
    "keep-draft",
    "负控",
    "negative control",
    "保留草稿",
    "请勿接管",
    "do not merge",
    "开发中勿接管",
    "勿接管",
    "wait-for-dependency",
    "前置依赖等待",
)

MICRO_RSI_HEADERS: frozenset[str] = frozenset(
    {
        "**流程改进建议**",
        "### 流程改进建议",
        "**仓库自进化建议**",
        "### 仓库自进化建议",
        "**非阻塞后继增强**",
        "### 非阻塞后继增强",
        "**Micro-RSI**",
        "### Micro-RSI",
    }
)
_FENCE_RE = re.compile(r"^\s*(`{3,}|~{3,})")
_VERDICT_RE = re.compile(r"^\s*\*\*VERDICT:\s*(?:CONVERGED|CHANGES_REQUIRED)\*\*\s*$")
_CHANGES_REQUIRED_VERDICT_RE = re.compile(
    r"(?m)^\s*(?:\*\*|__)?VERDICT:\s*(?:\*\*|__)?CHANGES_REQUIRED(?:\*\*|__)?\s*$"
)
_SIGNATURE_RE = re.compile(r"^\s*(?:—|--|Signed-off-by:)", re.I)
_HTML_COMMENT_RE = re.compile(r"<!--.*?-->", re.S)
_BULLET_PREFIX_RE = re.compile(r"^\s*(?:[-*+]|\d+[.)、])\s+(.*)$")
_NEXT_HEADING_RE = re.compile(r"^\s*(?:#{1,6}\s+|\*\*[^*\n]+\*\*\s*[:：]?\s*$)")
_QUOTED_LAW_ID_RE = re.compile(r'"(cn_\d{2}_\d{3})"')
_LAW_ID_ANY_RE = re.compile(r"\b(cn_\d{2}_\d{3})\b")
_ISSUE_REF_RE = re.compile(r"(?<!\d)#(\d+)(?!\d)")
_DISCOVERY_TITLE_MARKERS: tuple[str, ...] = ("[agent discovery]", "[自进化发现]", "[技术故障]")
_TRACKING_TITLE_MARKERS: tuple[str, ...] = ("[跟踪]", "[研究跟踪]", "[社区讨论]")
_FOLLOWUP_TAG_RE = re.compile(r"^[\[\【](?P<tag>后继增强|基建进化)[\]\】]\s*(?P<rest>.+)$")
_FOLLOWUP_RESOLVE_RE = re.compile(r"(?im)^\s*(?:[-*+]\s*)?(?:Resolves|Closes)-Followup\s*[:：]\s*(F-[0-9a-f]{8})\b")
_FOLLOWUP_DISMISS_RE = re.compile(
    r"(?im)^\s*(?:[-*+]\s*)?(Dismiss|Supersede)-Followup\s*[:：]\s*(F-[0-9a-f]{8})\b(?:\s*[:：\-—(（]?\s*([^\n)）]{0,120}))?"
)
_KNOWN_SHARED_HOTSPOT_PREFIXES: tuple[str, ...] = (
    "CnLaw.lean",
    "CnLaw/AxiomAudit.lean",
    "CnLaw/Generated/",
    "docs/README.md",
    "corpus/manifest.json",
    "reports/",
    "results/",
    "site/",
)

# Broad repository-wide evolution domains (novel ideas outside these land in EMERGING_CLUSTER).
EVOLUTION_DOMAINS: tuple[tuple[str, tuple[str, ...]], ...] = (
    (
        "NormVerify 与法源/整条核验引擎",
        ("normverify", "norm_verify", "版别", "mapped", "material", "projection", "整条", "法源", "引文", "audit_source"),
    ),
    (
        "形式化语义与证明内核",
        ("kernel", "语义", "证明", "定理", "公理", "三态", "factstatus", "分量", "referent", "organization", "变异", "mutation", "单位", "反例", "模型"),
    ),
    (
        "工程规模化、CI 速度与做减法",
        ("maxrecdepth", "性能", "速度", "缓存", "超时", "精简", "去重", "并存", "脚本", "单测", "回归", "相对路径", "verify_all", "ci "),
    ),
    (
        "架构隔离与零冲突分片",
        ("热点", "hotspot", "manifest", "readme", "多目录", "碎片", "合并冲突", "分片", "dedup", "合批", "重复开单", "造轮子"),
    ),
    (
        "作者审稿对等与一次收敛",
        ("preflight", "自查", "对等", "多轮", "三轮", "熔断", "死锁", "copilot", "resolve", "线程", "旧阻塞", "changes_requested", "审合", "重锚", "快照", "行号"),
    ),
    (
        "法学复核、可读性与对外体验",
        ("法学", "复核", "案例", "双语", "映射", "mapping", "可读", "黑话", "链接", "site", "html", "口径", "分母", "官网"),
    ),
    (
        "Agent 固件、文档与 Skill 自进化",
        ("skill", "agents.md", "手册", "playbook", "模板", "清单", "提示词", "指南", "规范"),
    ),
    (
        "路线图、Issue/Discussion 与社区治理",
        ("路线图", "roadmap", "status", "issue", "discussion", "看板", "草稿", "draft", "接力", "静默", "关闭", "积压", "fork", "维护者", "贡献者"),
    ),
)
# Backward-compatible alias.
FRICTION_CLUSTERS = EVOLUTION_DOMAINS


@dataclasses.dataclass(frozen=True)
class HarvestedSuggestion:
    pr_number: int
    author: str
    submitted_at: str
    text: str
    cluster: str
    pr_state: str = "OPEN"
    author_association: str = ""


def _parse_iso_utc(raw: str | None) -> dt.datetime | None:
    if not raw:
        return None
    text = raw.strip()
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    try:
        parsed = dt.datetime.fromisoformat(text)
    except ValueError:
        return None
    if parsed.tzinfo is None:
        return parsed.replace(tzinfo=dt.timezone.utc)
    return parsed.astimezone(dt.timezone.utc)


def extract_preserved_agenda(existing_body: str | None) -> str:
    """Extract human/agent-curated agenda between markers, falling back to default."""
    if not existing_body:
        return DEFAULT_EVOLUTION_AGENDA
    start_idx = existing_body.find(AGENDA_START)
    end_idx = existing_body.find(AGENDA_END)
    if start_idx == -1 or end_idx == -1 or end_idx <= start_idx:
        return DEFAULT_EVOLUTION_AGENDA
    inner = existing_body[start_idx + len(AGENDA_START):end_idx].strip()
    return inner if inner else DEFAULT_EVOLUTION_AGENDA


def extract_micro_rsi_items(body: str) -> list[str]:
    """Extract clean bullet items under `**流程改进建议**` / `**仓库自进化建议**` / `**Micro-RSI**`.

    Respects fenced code blocks, strips HTML comments, and stops at `VERDICT:` or
    the next section heading so non-evolution review content is never misclassified.
    """
    if not body:
        return []
    cleaned = _HTML_COMMENT_RE.sub("", body.replace("\r\n", "\n"))
    lines = cleaned.split("\n")
    in_fence = False
    fence_char = ""
    fence_len = 0
    in_micro = False
    items: list[str] = []

    for raw_line in lines:
        m_fence = _FENCE_RE.match(raw_line)
        if m_fence:
            marker = m_fence.group(1)
            if not in_fence:
                in_fence = True
                fence_char = marker[0]
                fence_len = len(marker)
            elif marker[0] == fence_char and len(marker) >= fence_len:
                in_fence = False
            continue
        if in_fence:
            continue

        stripped = raw_line.strip()
        if not in_micro:
            if stripped in MICRO_RSI_HEADERS:
                in_micro = True
            continue

        if not stripped:
            continue
        if _VERDICT_RE.match(stripped) or _SIGNATURE_RE.match(stripped):
            in_micro = False
            continue
        if stripped in MICRO_RSI_HEADERS:
            continue
        if _NEXT_HEADING_RE.match(stripped) and not _BULLET_PREFIX_RE.match(raw_line):
            in_micro = False
            continue

        m_bullet = _BULLET_PREFIX_RE.match(raw_line)
        if m_bullet:
            text = re.sub(r"\s+", " ", m_bullet.group(1)).strip()
            if len(text) >= 6:
                items.append(text)
        elif items and raw_line.startswith(("  ", "\t")):
            items[-1] = f"{items[-1]} {stripped}".strip()

    return items


def classify_friction_cluster(text: str) -> str:
    lowered = text.lower()
    for name, keywords in EVOLUTION_DOMAINS:
        if any(kw in lowered for kw in keywords):
            return name
    return EMERGING_CLUSTER


def is_structured_evolution_spec(text: str) -> bool:
    """Return True for a 3-part executable spec (`目标文件 | 复现现象 | 验收标准`)."""
    cleaned = text.strip()
    if len(cleaned) < 18:
        return False
    parts = [p.strip() for p in cleaned.replace("｜", "|").split("|") if p.strip()]
    return len(parts) >= 3


def harvest_micro_rsi_from_prs(
    prs: Sequence[dict[str, Any]],
    *,
    now_utc: dt.datetime | None = None,
    max_age_days: float | None = None,
) -> list[HarvestedSuggestion]:
    """Extract and deduplicate evolution suggestions from open & merged PR payloads."""
    seen: set[tuple[int, str]] = set()
    harvested: list[HarvestedSuggestion] = []
    for pr in prs:
        num = int(pr["number"])
        pr_state = str(pr.get("state") or "OPEN").upper()
        sources: list[tuple[str, str, str, str]] = []
        for rev in pr.get("reviews", []):
            sources.append((
                str(rev.get("author", "")),
                str(rev.get("submittedAt", "")),
                str(rev.get("body", "")),
                str(rev.get("authorAssociation", "")),
            ))
        for cm in pr.get("comments", []):
            sources.append((
                str(cm.get("author", "")),
                str(cm.get("createdAt", "")),
                str(cm.get("body", "")),
                str(cm.get("authorAssociation", "")),
            ))
        for author, ts, body, assoc in sources:
            if now_utc is not None and max_age_days is not None:
                parsed_ts = _parse_iso_utc(ts)
                if parsed_ts is None or (now_utc - parsed_ts).total_seconds() > max_age_days * 86400.0:
                    continue
            for item in extract_micro_rsi_items(body):
                key = (num, item)
                if key in seen:
                    continue
                seen.add(key)
                harvested.append(
                    HarvestedSuggestion(
                        pr_number=num,
                        author=author or "unknown",
                        submitted_at=ts,
                        text=item,
                        cluster=classify_friction_cluster(item),
                        pr_state=pr_state,
                        author_association=assoc,
                    )
                )
    return harvested


def select_structured_pr_discoveries(
    suggestions: Sequence[HarvestedSuggestion],
    *,
    now_utc: dt.datetime | None = None,
    max_age_days: float = 7.0,
    limit: int = 3,
) -> list[dict[str, Any]]:
    """Fail-closed selection of trusted, validly timestamped untagged 3-part specs (`目标 | 现象 | 验收`).

    Items tagged `[后继增强]` / `[基建进化]` belong exclusively to the durable `followups.json`
    ledger so resolved/dismissed follow-ups are never re-dispatched through the 7-day window.
    """
    selected: list[dict[str, Any]] = []
    seen_prs: set[int] = set()
    ordered = sorted(suggestions, key=lambda it: (it.submitted_at or "", it.pr_number), reverse=True)
    for it in ordered:
        if _FOLLOWUP_TAG_RE.match(it.text.strip()):
            continue
        if not is_structured_evolution_spec(it.text):
            continue
        if it.author_association not in TRUSTED_APPROVER_ASSOCIATIONS:
            continue
        parsed_ts = _parse_iso_utc(it.submitted_at)
        if parsed_ts is None:
            continue
        if now_utc is not None and (now_utc - parsed_ts).total_seconds() > max_age_days * 86400.0:
            continue
        if it.pr_number in seen_prs:
            continue
        seen_prs.add(it.pr_number)
        parts = [p.strip() for p in it.text.replace("｜", "|").split("|") if p.strip()]
        selected.append(
            {
                "pr": it.pr_number,
                "author": it.author,
                "state": it.pr_state,
                "submitted_at": it.submitted_at,
                "target": parts[0][:80],
                "fact": parts[1][:140],
                "acceptance": " / ".join(parts[2:])[:140],
                "text": it.text[:220],
            }
        )
        if len(selected) >= limit:
            break
    return selected


def _followup_id(kind: str, target: str, goal: str) -> str:
    norm_target = re.sub(r"\s+", " ", target.strip().lower())
    norm_goal = re.sub(r"\s+", " ", goal.strip().lower())
    norm = f"{kind}|{norm_target}|{norm_goal}"
    return "F-" + hashlib.sha256(norm.encode("utf-8")).hexdigest()[:8]


def _strip_hidden_markdown(body: str) -> str:
    """Strip HTML comments, fenced code blocks, and quote lines for non-example matching."""
    if not body:
        return ""
    cleaned = _HTML_COMMENT_RE.sub("", body.replace("\r\n", "\n"))
    out: list[str] = []
    in_fence = False
    fence_char = ""
    fence_len = 0
    for raw_line in cleaned.split("\n"):
        m_fence = _FENCE_RE.match(raw_line)
        if m_fence:
            marker = m_fence.group(1)
            if not in_fence:
                in_fence = True
                fence_char = marker[0]
                fence_len = len(marker)
            elif marker[0] == fence_char and len(marker) >= fence_len:
                in_fence = False
            continue
        if in_fence or raw_line.lstrip().startswith(">"):
            continue
        out.append(raw_line)
    return "\n".join(out)


def harvest_durable_followups(prs: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    """Harvest trusted, validly timestamped durable non-blocking follow-ups (`[后继增强]` & `[基建进化]`).

    Fail-closed on both author trust (`OWNER`/`MEMBER`/`COLLABORATOR`) and ISO timestamp.
    Deduplicates identical root causes across PRs under deterministic `F-<8-hex>` IDs.
    """
    by_id: dict[str, dict[str, Any]] = {}
    for pr in prs:
        num = int(pr["number"])
        sources: list[tuple[str, str, str, str]] = []
        for rev in pr.get("reviews") or []:
            sources.append((
                str(rev.get("author", "")),
                str(rev.get("submittedAt", "")),
                str(rev.get("body", "")),
                str(rev.get("authorAssociation", "")),
            ))
        for cm in pr.get("comments") or []:
            sources.append((
                str(cm.get("author", "")),
                str(cm.get("createdAt", "")),
                str(cm.get("body", "")),
                str(cm.get("authorAssociation", "")),
            ))
        for author, ts, body, assoc in sources:
            if assoc not in TRUSTED_APPROVER_ASSOCIATIONS:
                continue
            parsed_ts = _parse_iso_utc(ts)
            if parsed_ts is None:
                continue
            for item in extract_micro_rsi_items(body):
                m_tag = _FOLLOWUP_TAG_RE.match(item.strip())
                if not m_tag:
                    continue
                raw_rest = m_tag.group("rest").strip()
                if not is_structured_evolution_spec(raw_rest):
                    continue
                parts = [p.strip() for p in raw_rest.replace("｜", "|").split("|") if p.strip()]
                target, goal, acceptance = parts[0][:100], parts[1][:180], " / ".join(parts[2:])[:180]
                m_law = _LAW_ID_ANY_RE.search(target)
                law_id = m_law.group(1) if m_law else None
                article = None
                if law_id and "#" in target:
                    after_hash = target.split("#", 1)[1].strip()
                    if after_hash:
                        article = after_hash.split()[0][:40]
                kind = "law_followup" if m_tag.group("tag") == "后继增强" else "infra_evolution"
                fid = _followup_id(kind, target, goal)
                iso_ts = parsed_ts.isoformat()
                if fid not in by_id:
                    by_id[fid] = {
                        "id": fid,
                        "kind": kind,
                        "status": "open",
                        "target": target,
                        "law_id": law_id,
                        "article": article,
                        "goal": goal,
                        "acceptance": acceptance,
                        "source_prs": [num],
                        "authors": [author] if author else [],
                        "created_at": iso_ts,
                        "updated_at": iso_ts,
                    }
                else:
                    rec = by_id[fid]
                    if num not in rec["source_prs"]:
                        rec["source_prs"].append(num)
                        rec["source_prs"].sort()
                    if author and author not in rec["authors"]:
                        rec["authors"].append(author)
                    if iso_ts > rec["updated_at"]:
                        rec["updated_at"] = iso_ts
    return list(by_id.values())


def extract_followup_closures(prs: Sequence[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    """Extract explicit `Resolves-Followup` (merged PRs only) and trusted `Dismiss/Supersede-Followup` directives."""
    closures: dict[str, dict[str, Any]] = {}
    for pr in prs:
        num = int(pr["number"])
        pr_state = str(pr.get("state") or "OPEN").upper()
        if pr_state == "MERGED":
            body_text = _strip_hidden_markdown(f"{pr.get('title', '')}\n{pr.get('body', '')}")
            for m in _FOLLOWUP_RESOLVE_RE.finditer(body_text):
                fid = m.group(1)
                closures[fid] = {"status": "resolved", "by_pr": num, "reason": f"merged PR #{num}"}
        for src in (*(pr.get("reviews") or []), *(pr.get("comments") or [])):
            assoc = str(src.get("authorAssociation", ""))
            if assoc not in TRUSTED_APPROVER_ASSOCIATIONS:
                continue
            visible = _strip_hidden_markdown(str(src.get("body", "")))
            if pr_state == "MERGED":
                for m in _FOLLOWUP_RESOLVE_RE.finditer(visible):
                    fid = m.group(1)
                    closures[fid] = {"status": "resolved", "by_pr": num, "reason": f"merged PR #{num}"}
            for m in _FOLLOWUP_DISMISS_RE.finditer(visible):
                verb = m.group(1).lower()
                fid = m.group(2)
                reason = (m.group(3) or "").strip() or f"{verb} on PR #{num}"
                closures[fid] = {
                    "status": "superseded" if verb == "supersede" else "dismissed",
                    "by_pr": num,
                    "reason": reason,
                }
    return closures


def merge_durable_followups(
    existing: Sequence[dict[str, Any]],
    newly_harvested: Sequence[dict[str, Any]],
    closures: dict[str, dict[str, Any]],
    *,
    generated_at: str,
    max_closed_history: int = 200,
) -> list[dict[str, Any]]:
    """Persist open follow-ups across PR merges until explicitly resolved, dismissed, or superseded."""
    merged: dict[str, dict[str, Any]] = {}
    for item in existing:
        fid = str(item.get("id") or "")
        if not fid:
            continue
        merged[fid] = {
            **item,
            "source_prs": sorted({int(p) for p in (item.get("source_prs") or [])}),
            "authors": list(dict.fromkeys(str(a) for a in (item.get("authors") or []) if a)),
        }
    for item in newly_harvested:
        fid = item["id"]
        if fid not in merged:
            merged[fid] = dict(item)
        else:
            rec = merged[fid]
            rec["source_prs"] = sorted(set(rec.get("source_prs") or []) | set(item.get("source_prs") or []))
            for a in item.get("authors") or []:
                if a and a not in rec["authors"]:
                    rec["authors"].append(a)
            if str(item.get("updated_at") or "") > str(rec.get("updated_at") or ""):
                rec["updated_at"] = item["updated_at"]
    for fid, info in closures.items():
        if fid in merged and merged[fid].get("status") == "open":
            merged[fid]["status"] = info["status"]
            merged[fid]["closed_by_pr"] = info.get("by_pr")
            merged[fid]["closed_reason"] = info.get("reason")
            merged[fid]["closed_at"] = generated_at

    open_items = [x for x in merged.values() if x.get("status") == "open"]
    closed_items = [x for x in merged.values() if x.get("status") != "open"]
    open_items.sort(key=lambda x: (x.get("kind") != "infra_evolution", -len(x.get("source_prs") or []), x.get("created_at") or "", x["id"]))
    closed_items.sort(key=lambda x: (x.get("closed_at") or x.get("updated_at") or "", x["id"]), reverse=True)
    return open_items + closed_items[:max_closed_history]


def render_followups_markdown(
    items: Sequence[dict[str, Any]],
    *,
    generated_at: str,
    repo: str = DEFAULT_REPO,
) -> str:
    """Render durable non-blocking follow-ups grouped by statute follow-ups and infra evolutions."""
    open_items = [x for x in items if x.get("status") == "open"]
    law_items = [x for x in open_items if x.get("kind") == "law_followup"]
    infra_items = [x for x in open_items if x.get("kind") == "infra_evolution"]
    lines = [
        f"## [Durable Follow-Ups] 持久化非阻塞后继增强台账（{repo} · `{generated_at[:16]}Z`）",
        "",
        "> 本台账保存在孤立分支 `agent-queue`，跨越 PR 合并与时间窗持久留存，不会随合并蒸发。",
        "> 登记方式：受信任审阅者在 PR 评审 `**非阻塞后继增强**` 或 `**仓库自进化建议**` 写 `- [后继增强] <law_id>#<条号或模块> | <可证伪增量目标> | <完成判据>` 或 `- [基建进化] <目标文件> | <复现现象或误导源头> | <减法或自动化验收标准>`。",
        "> 消项方式：后续 PR 正文写 `Resolves-Followup: F-xxxxxxxx` 合并后自动结案；不再需要时在 PR 评论写 `Dismiss-Followup: F-xxxxxxxx <理由>` 或 `Supersede-Followup: F-xxxxxxxx <替代说明>`。",
        "",
        f"- 当前待接力：**{len(law_items)}** 条法条/模块后继增强 · **{len(infra_items)}** 条仓库基建进化",
        "",
    ]
    for title, bucket in (
        ("### 一、按法律/模块索引的非阻塞后继增强", law_items),
        ("### 二、仓库基建与治理进化规格", infra_items),
    ):
        lines.append(title)
        lines.append("")
        if not bucket:
            lines.append("- 当前暂无待接力条目。")
            lines.append("")
            continue
        lines.extend(["| ID | 目标 | 可证伪增量目标 / 现象 | 完成判据 | 来源 PR |", "|---|---|---|---|---|"])
        for it in bucket:
            prs_fmt = ", ".join(f"#{n}" for n in (it.get("source_prs") or [])[:5])
            target = str(it.get("target", "")).replace("|", "/")
            goal = str(it.get("goal", "")).replace("|", "/")
            acc = str(it.get("acceptance", "")).replace("|", "/")
            lines.append(f"| `{it['id']}` | {target} | {goal} | {acc} | {prs_fmt} |")
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def cluster_suggestions(
    suggestions: Sequence[HarvestedSuggestion],
    *,
    promote_threshold: int = 2,
) -> list[dict[str, Any]]:
    by_cluster: dict[str, list[HarvestedSuggestion]] = defaultdict(list)
    for item in suggestions:
        by_cluster[item.cluster].append(item)

    ranked: list[dict[str, Any]] = []
    for name, items in by_cluster.items():
        pr_nums = sorted({it.pr_number for it in items})
        ordered_items = sorted(items, key=lambda it: (it.submitted_at or "", it.pr_number), reverse=True)
        ranked.append(
            {
                "cluster": name,
                "is_emerging": name == EMERGING_CLUSTER,
                "pr_count": len(pr_nums),
                "suggestion_count": len(ordered_items),
                "pr_numbers": pr_nums,
                "promote_to_infra_pr": len(pr_nums) >= promote_threshold,
                "samples": [
                    {
                        "pr": it.pr_number,
                        "author": it.author,
                        "state": it.pr_state,
                        "text": it.text[:200],
                    }
                    for it in ordered_items[:6]
                ],
            }
        )
    ranked.sort(key=lambda r: (r["is_emerging"], -r["pr_count"], -r["suggestion_count"], r["cluster"]))
    return ranked


def collect_repo_evolution_pulse(
    repo_root: Path = ROOT,
    *,
    now_utc: dt.datetime | None = None,
) -> dict[str, Any]:
    """Read local repository snapshots and structural-debt metrics for the Control Tower."""
    now = now_utc or dt.datetime.now(dt.timezone.utc)
    today = now.date()
    pulse: dict[str, Any] = {
        "available": False,
        "norm_verify": None,
        "defects": None,
        "corpora_count": None,
        "lean_modules": {},
        "semantics_conversion": None,
        "transition_windows": [],
        "subtraction_candidates": {
            "skills_near_cap": [],
            "large_scripts": [],
        },
    }
    if not (repo_root / "AGENTS.md").is_file():
        return pulse
    pulse["available"] = True

    nv_path = repo_root / "reports" / "norm_verify_article_conclusions.json"
    if nv_path.is_file():
        try:
            nv = json.loads(nv_path.read_text(encoding="utf-8"))
            summary = nv.get("summary") or {}
            covered = int(summary.get("covered", 0))
            total = int(summary.get("total", 0))
            pulse["norm_verify"] = {
                "covered": covered,
                "total": total,
                "pct": round(100.0 * covered / total, 2) if total else 0.0,
                "observed_conclusions": int(summary.get("observedConclusions", 0)),
            }
        except (OSError, ValueError, TypeError):
            pass

    ledger_path = repo_root / "results" / "unified_defects_ledger.json"
    if ledger_path.is_file():
        try:
            led = json.loads(ledger_path.read_text(encoding="utf-8"))
            s = led.get("summary") or {}
            pulse["defects"] = {
                "total": int(s.get("total_deduplicated", 0)),
                "confirmed": int(s.get("confirmed_total", 0)),
                "candidate": int(s.get("candidate_to_review_total", 0)),
                "candidate_with_lean": int(s.get("candidate_with_lean_proof", 0)),
            }
        except (OSError, ValueError, TypeError):
            pass

    manifest_path = repo_root / "corpus" / "manifest.json"
    if manifest_path.is_file():
        try:
            m = json.loads(manifest_path.read_text(encoding="utf-8"))
            base_ids = {c["id"] for c in m.get("corpora", []) if isinstance(c, dict) and "id" in c}
            shard_dir = repo_root / "corpus" / "manifest.d"
            if shard_dir.is_dir():
                for sf in shard_dir.glob("*.json"):
                    try:
                        sd = json.loads(sf.read_text(encoding="utf-8"))
                        if isinstance(sd, dict) and "id" in sd and "historical_edition_of" not in sd:
                            base_ids.add(sd["id"])
                    except (OSError, ValueError):
                        pass
            pulse["corpora_count"] = len(base_ids)
        except (OSError, ValueError):
            pass

    for label, sub in (
        ("core", "CnLaw"),
        ("semantics", "CnLaw/Semantics"),
        ("national", "CnLawNational"),
        ("norm_verify", "CnLawNormVerify"),
    ):
        d = repo_root / sub
        if d.is_dir():
            pulse["lean_modules"][label] = sum(1 for _ in d.rglob("*.lean"))

    sem_dir = repo_root / "CnLaw" / "Semantics"
    reg_base = repo_root / "scripts" / "norm_verify_registrations.json"
    if sem_dir.is_dir() and reg_base.is_file():
        try:
            reg_data = json.loads(reg_base.read_text(encoding="utf-8"))
            reg_laws = {
                s["law"] for s in (reg_data.get("sources") or [])
                if isinstance(s, dict) and isinstance(s.get("law"), str)
            }
            reg_shards_dir = reg_base.with_suffix("")
            if reg_shards_dir.is_dir():
                for sf in reg_shards_dir.glob("*.json"):
                    try:
                        sd = json.loads(sf.read_text(encoding="utf-8"))
                        if isinstance(sd, dict) and isinstance(sd.get("law"), str):
                            reg_laws.add(sd["law"])
                    except (OSError, ValueError):
                        pass
            catalog_ids: set[str] | None = None
            idx_path = repo_root / "reports" / "national_300_skeleton_index.json"
            if idx_path.is_file():
                try:
                    idx_data = json.loads(idx_path.read_text(encoding="utf-8"))
                    catalog_ids = {
                        row["law_id"] for row in (idx_data.get("statutes") or [])
                        if isinstance(row, dict) and isinstance(row.get("law_id"), str)
                    }
                except (OSError, ValueError):
                    catalog_ids = None
            sem_laws: set[str] = set()
            for lean_file in sem_dir.rglob("*.lean"):
                try:
                    sem_laws.update(_QUOTED_LAW_ID_RE.findall(lean_file.read_text(encoding="utf-8", errors="replace")))
                except OSError:
                    pass
            if catalog_ids is not None:
                sem_laws &= catalog_ids
            unregistered = sorted(sem_laws - reg_laws)
            pulse["semantics_conversion"] = {
                "semantics_laws": len(sem_laws),
                "registered_laws": len(reg_laws),
                "unregistered_count": len(unregistered),
                "sample": unregistered[:8],
            }
        except (OSError, ValueError, TypeError):
            pass

    ver_dir = repo_root / "scripts" / "verification"
    if ver_dir.is_dir():
        for tf in sorted(ver_dir.glob("*_transition.json")):
            try:
                td = json.loads(tf.read_text(encoding="utf-8"))
                exp_raw = str(td.get("expires_on", "")).strip()
                exp_date = dt.date.fromisoformat(exp_raw) if exp_raw else None
                days_left = (exp_date - today).days if exp_date else None
                pulse["transition_windows"].append(
                    {
                        "path": tf.relative_to(repo_root).as_posix(),
                        "expires_on": exp_raw,
                        "days_left": days_left,
                        "expired": days_left is not None and days_left < 0,
                        "pr_count": len(td.get("grandfathered_prs") or []),
                    }
                )
            except (OSError, ValueError, TypeError):
                pass

    skills_dir = repo_root / ".agents" / "skills"
    if skills_dir.is_dir():
        for sk in sorted(skills_dir.glob("*/SKILL.md")):
            try:
                n_lines = len(sk.read_text(encoding="utf-8").splitlines())
                if n_lines >= 135:
                    pulse["subtraction_candidates"]["skills_near_cap"].append(
                        {"path": sk.relative_to(repo_root).as_posix(), "lines": n_lines}
                    )
            except OSError:
                pass

    scripts_dir = repo_root / "scripts"
    if scripts_dir.is_dir():
        large: list[dict[str, Any]] = []
        for py in sorted(scripts_dir.rglob("*.py")):
            rel = py.relative_to(repo_root).as_posix()
            if "/tests/" in rel:
                continue
            try:
                n_lines = len(py.read_text(encoding="utf-8", errors="replace").splitlines())
                if n_lines >= 1200:
                    large.append({"path": rel, "lines": n_lines})
            except OSError:
                pass
        large.sort(key=lambda x: -x["lines"])
        pulse["subtraction_candidates"]["large_scripts"] = large[:8]

    return pulse


def is_draft_reserved(pr: dict[str, Any]) -> list[str]:
    """Return matched explicit reservation markers across title, body, labels, and human comments."""
    parts = [
        str(pr.get("title", "")),
        str(pr.get("body", "")),
        " ".join(str(lbl) for lbl in pr.get("labels", [])),
    ]
    for cm in pr.get("comments", []):
        author = str(cm.get("author", ""))
        body = str(cm.get("body", ""))
        if (
            author.endswith("[bot]")
            or author in {"github-actions", "lean-cn-law-agent"}
            or STALE_DRAFT_REMINDER_MARKER in body
            or "<!-- stale-draft-nudge" in body
        ):
            continue
        parts.append(body)
    haystack = "\n".join(parts).lower()
    return [kw for kw in DRAFT_RESERVATION_KEYWORDS if kw in haystack]


def find_last_stale_draft_reminder(pr: dict[str, Any]) -> dt.datetime | None:
    latest: dt.datetime | None = None
    for cm in pr.get("comments", []):
        if STALE_DRAFT_REMINDER_MARKER in str(cm.get("body", "")):
            ts = _parse_iso_utc(cm.get("createdAt"))
            if ts and (latest is None or ts > latest):
                latest = ts
    return latest


def last_author_activity_utc(pr: dict[str, Any]) -> dt.datetime | None:
    """Compute the latest timestamp of genuine author activity (commit push, comment, or review)."""
    candidates: list[dt.datetime] = []
    author = str(pr.get("author", ""))
    for key in ("lastCommitAt", "createdAt"):
        ts = _parse_iso_utc(pr.get(key))
        if ts:
            candidates.append(ts)
    for cm in pr.get("comments", []):
        if str(cm.get("author", "")) == author and STALE_DRAFT_REMINDER_MARKER not in str(cm.get("body", "")):
            ts = _parse_iso_utc(cm.get("createdAt"))
            if ts:
                candidates.append(ts)
    for rev in pr.get("reviews", []):
        if str(rev.get("author", "")) == author:
            ts = _parse_iso_utc(rev.get("submittedAt"))
            if ts:
                candidates.append(ts)
    if not candidates:
        return _parse_iso_utc(pr.get("updatedAt"))
    return max(candidates)


def analyze_collaboration_friction(
    open_prs: Sequence[dict[str, Any]],
    *,
    now_utc: dt.datetime | None = None,
    relay_hours: float = 6.0,
    draft_warn_hours: float = 12.0,
    draft_close_hours: float = 24.0,
    draft_grace_hours_after_warn: float = 12.0,
) -> dict[str, Any]:
    """Compute self-contained queue and friction telemetry across all open PRs."""
    now = now_utc or dt.datetime.now(dt.timezone.utc)

    bot_thread_deadlocks: list[dict[str, Any]] = []
    stale_cr_deadlocks: list[dict[str, Any]] = []
    multi_round_prs: list[dict[str, Any]] = []
    conflict_files: Counter[str] = Counter()
    conflict_prs_by_file: dict[str, list[int]] = defaultdict(list)

    draft_buckets: dict[str, list[dict[str, Any]]] = {
        "active_or_reserved": [],
        "relay_eligible": [],
        "stale_warn_eligible": [],
        "stale_close_eligible": [],
    }

    for pr in open_prs:
        num = int(pr["number"])
        head = str(pr.get("headRefOid", ""))
        labels = set(pr.get("labels", []))
        has_blocking_label = bool(labels & BLOCKING_LABELS)

        if pr.get("isDraft"):
            reserved_hits = is_draft_reserved(pr)
            last_act = last_author_activity_utc(pr)
            idle_hours = (now - last_act).total_seconds() / 3600.0 if last_act else 0.0
            idle_days = idle_hours / 24.0
            reminder_at = find_last_stale_draft_reminder(pr)
            has_fresh_reminder = reminder_at is not None and (last_act is None or last_act <= reminder_at)
            hours_since_reminder = (now - reminder_at).total_seconds() / 3600.0 if reminder_at is not None else 0.0
            entry = {
                "number": num,
                "author": pr.get("author", ""),
                "title": str(pr.get("title", ""))[:80],
                "idle_hours": round(idle_hours, 1),
                "idle_days": round(idle_days, 1),
                "reserved": reserved_hits,
                "reminded_at": reminder_at.isoformat() if reminder_at else None,
            }
            if reserved_hits or idle_hours < relay_hours or pr.get("commentsTruncated"):
                draft_buckets["active_or_reserved"].append(entry)
            elif (
                idle_hours >= draft_close_hours
                and has_fresh_reminder
                and hours_since_reminder >= draft_grace_hours_after_warn
            ):
                draft_buckets["stale_close_eligible"].append(entry)
            elif idle_hours >= draft_warn_hours and not has_fresh_reminder:
                draft_buckets["stale_warn_eligible"].append(entry)
            else:
                draft_buckets["relay_eligible"].append(entry)
            continue

        checks = pr.get("checks", {})
        double_green = checks.get("verify") == "SUCCESS" and checks.get("verify-national") == "SUCCESS"

        reviews = pr.get("reviews", [])
        latest_by_reviewer: dict[str, dict[str, Any]] = {}
        cr_commits: set[str] = set()
        head_approvers: list[str] = []
        head_cr_authors: list[str] = []

        for r in reviews:
            st = r.get("state")
            commit_oid = str(r.get("commitOid", ""))
            reviewer = str(r.get("author", ""))
            if st in ("APPROVED", "CHANGES_REQUESTED", "DISMISSED"):
                latest_by_reviewer[reviewer] = r
            if st == "CHANGES_REQUESTED":
                cr_commits.add(commit_oid or str(r.get("submittedAt", "")))
                if commit_oid == head:
                    head_cr_authors.append(reviewer)
            if st == "APPROVED" and commit_oid == head:
                head_approvers.append(reviewer)

        if len(cr_commits) >= 2:
            multi_round_prs.append(
                {
                    "number": num,
                    "author": pr.get("author", ""),
                    "cr_rounds": len(cr_commits),
                    "circuit_breaker": len(cr_commits) >= 3,
                    "title": str(pr.get("title", ""))[:80],
                }
            )

        unresolved = [t for t in pr.get("reviewThreads", []) if not t.get("isResolved")]
        if (
            double_green
            and not has_blocking_label
            and head_approvers
            and not head_cr_authors
            and not pr.get("threadsTruncated")
            and not pr.get("reviewsTruncated")
        ):
            if unresolved:
                all_auto_bot = all(t.get("author") in AUTO_RESOLVE_BOT_LOGINS for t in unresolved)
                outdated_bot_ids = [
                    str(t["id"])
                    for t in unresolved
                    if t.get("isOutdated") and t.get("author") in AUTO_RESOLVE_BOT_LOGINS
                ]
                if all_auto_bot:
                    bot_thread_deadlocks.append(
                        {
                            "number": num,
                            "author": pr.get("author", ""),
                            "head": head,
                            "approvers": sorted(set(head_approvers)),
                            "unresolved_count": len(unresolved),
                            "outdated_bot_thread_ids": outdated_bot_ids,
                        }
                    )
            else:
                stale_crs = [
                    {
                        "review_id": r.get("databaseId"),
                        "reviewer": r.get("author"),
                        "old_sha": str(r.get("commitOid", ""))[:10],
                    }
                    for r in latest_by_reviewer.values()
                    if r.get("state") == "CHANGES_REQUESTED" and str(r.get("commitOid", "")) != head
                ]
                if stale_crs:
                    stale_cr_deadlocks.append(
                        {
                            "number": num,
                            "author": pr.get("author", ""),
                            "head": head,
                            "approvers": sorted(set(head_approvers)),
                            "stale_crs": stale_crs,
                        }
                    )

        if pr.get("mergeable") == "CONFLICTING":
            for path in pr.get("files", []):
                conflict_files[path] += 1
                conflict_prs_by_file[path].append(num)

    multi_round_prs.sort(key=lambda r: (-r["cr_rounds"], r["number"]))
    hotspots = [
        {
            "path": p,
            "conflict_prs": cnt,
            "co_modified_prs": cnt,
            "shared_file_candidate": any(p == pref or p.startswith(pref) for pref in _KNOWN_SHARED_HOTSPOT_PREFIXES),
            "pr_numbers": sorted(set(conflict_prs_by_file[p]))[:10],
        }
        for p, cnt in conflict_files.most_common(12)
        if cnt >= 2
    ]
    hotspots.sort(key=lambda h: (not h["shared_file_candidate"], -h["conflict_prs"], h["path"]))

    return {
        "generated_at": now.isoformat(),
        "open_total": len(open_prs),
        "open_drafts": sum(len(v) for v in draft_buckets.values()),
        "open_ready": len(open_prs) - sum(len(v) for v in draft_buckets.values()),
        "bot_thread_deadlocks": bot_thread_deadlocks,
        "stale_cr_deadlocks": stale_cr_deadlocks,
        "multi_round_prs": multi_round_prs,
        "conflict_hotspots": hotspots,
        "draft_lifecycle": draft_buckets,
    }


def analyze_community_ecosystem(
    ecosystem: dict[str, Any] | None,
    *,
    now_utc: dt.datetime | None = None,
    stale_issue_days: float = 3.0,
    open_prs: Sequence[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    """Summarize Open Issues, actionable infra discoveries, Discussions, and proposals."""
    now = now_utc or dt.datetime.now(dt.timezone.utc)
    if not ecosystem:
        return {
            "open_issues_total": 0,
            "unresponded_issues": [],
            "active_issues": [],
            "discovery_issues": [],
            "open_discussions_total": 0,
            "unanswered_discussions": [],
            "active_discussions": [],
            "radar_proposals": [],
            "merged_prs_scanned": 0,
        }

    claimed_issue_nums: set[int] = set()
    for pr in open_prs or ():
        if pr.get("isDraft"):
            continue
        blob = f"{pr.get('title', '')}\n{pr.get('body', '')}"
        for m in _ISSUE_REF_RE.finditer(blob):
            claimed_issue_nums.add(int(m.group(1)))

    issues = [
        i for i in (ecosystem.get("issues") or [])
        if RADAR_MARKER not in str(i.get("body", ""))
        and not any(tag in str(i.get("title", "")) for tag in LEGACY_RADAR_TAGS)
    ]
    unresponded: list[dict[str, Any]] = []
    active_issues: list[dict[str, Any]] = []
    discovery_issues: list[dict[str, Any]] = []
    for iss in issues:
        created = _parse_iso_utc(iss.get("createdAt"))
        age_days = round((now - created).total_seconds() / 86400.0, 1) if created else 0.0
        c_count = int(iss.get("commentCount", 0))
        labels_list = list(iss.get("labels") or [])
        labels_set = set(labels_list)
        title_str = str(iss.get("title", ""))
        title_lower = title_str.lower()
        num = int(iss["number"])
        entry = {
            "number": num,
            "title": title_str[:90],
            "author": str(iss.get("author", "")),
            "age_days": age_days,
            "comment_count": c_count,
            "labels": labels_list,
        }
        if c_count == 0 and age_days >= stale_issue_days:
            unresponded.append(entry)
        active_issues.append(entry)
        is_trusted_infra = bool(labels_set & {"kind:infra", "agent-discovery"})
        is_blocked = bool(labels_set & BLOCKING_LABELS)
        is_tracking = any(m in title_str for m in _TRACKING_TITLE_MARKERS)
        is_actionable_kind = (
            "kind:bug" in labels_set
            or "agent-discovery" in labels_set
            or any(m in title_lower for m in _DISCOVERY_TITLE_MARKERS)
        )
        if is_trusted_infra and not is_blocked and not is_tracking and is_actionable_kind and num not in claimed_issue_nums:
            discovery_issues.append(entry)
    unresponded.sort(key=lambda x: -x["age_days"])
    active_issues.sort(key=lambda x: (-x["comment_count"], -x["number"]))
    discovery_issues.sort(key=lambda x: -x["number"])

    discussions = [d for d in (ecosystem.get("discussions") or []) if not d.get("closed")]
    unanswered_disc: list[dict[str, Any]] = []
    active_disc: list[dict[str, Any]] = []
    for disc in discussions:
        entry = {
            "number": int(disc["number"]),
            "title": str(disc.get("title", ""))[:80],
            "author": str(disc.get("author", "")),
            "category": str(disc.get("category", "")),
            "comment_count": int(disc.get("commentCount", 0)),
            "answered": bool(disc.get("isAnswered")),
        }
        if not entry["answered"] and entry["comment_count"] == 0:
            unanswered_disc.append(entry)
        active_disc.append(entry)
    active_disc.sort(key=lambda x: (-x["comment_count"], -x["number"]))

    proposals: list[dict[str, Any]] = []
    for cm in ecosystem.get("radar_comments") or []:
        author = str(cm.get("author", ""))
        body = str(cm.get("body", "")).strip()
        if not body or author.endswith("[bot]") or author in {"github-actions", "lean-cn-law-agent"}:
            continue
        first_line = next((ln.strip() for ln in body.splitlines() if ln.strip()), "")
        proposals.append(
            {
                "author": author,
                "created_at": str(cm.get("createdAt", ""))[:10],
                "summary": first_line[:180],
            }
        )

    return {
        "open_issues_total": int(ecosystem.get("issues_total", len(issues))),
        "unresponded_issues": unresponded,
        "active_issues": active_issues[:8],
        "discovery_issues": discovery_issues[:8],
        "open_discussions_total": int(ecosystem.get("discussions_total", len(discussions))),
        "unanswered_discussions": unanswered_disc,
        "active_discussions": active_disc[:6],
        "radar_proposals": proposals[-6:],
        "merged_prs_scanned": int(ecosystem.get("merged_prs_scanned", 0)),
    }


_BROKEN_CONCLUSIONS: frozenset[str] = frozenset({"startup_failure", "failure", "timed_out"})
_IGNORED_CONCLUSIONS: frozenset[str] = frozenset({"", "cancelled", "skipped", "neutral"})
_PRIORITY_ORDER: dict[str, int] = {"P0": 0, "P1": 1, "P2": 2}


def analyze_governance_bot_health(
    open_prs: Sequence[dict[str, Any]],
    *,
    merged_prs: Sequence[dict[str, Any]] | None = None,
    closed_prs: Sequence[dict[str, Any]] | None = None,
    open_set_complete: bool = True,
    incomplete_ratio_threshold: float = 0.25,
    min_samples: int = 3,
    stale_pr_threshold: int = 3,
    stale_ratio_threshold: float = 0.25,
    median_match_threshold: float = 6.0,
    noisy_pr_threshold: int = 5,
    noisy_ratio_threshold: float = 0.25,
    noisy_match_cutoff: int = 8,
    refresh_grace_minutes: float = 15.0,
) -> dict[str, Any]:
    """Audit live output quality of `pr-governance:duplicates` bot comments on open PRs.

    Catches silent degradations where the GitHub Actions workflow exits green
    (`conclusion == success`) while live open PRs show high incomplete-sweep
    ratios, frozen stale references after subsequent pushes or incomplete runs,
    or high-noise match walls.

    Historical `merged_prs`/`closed_prs` are used solely as known-closed PR IDs
    and close timestamps (never mixed into incomplete/noise rates), so fixing
    the bot immediately clears `P1-GOV-BOT-DEGRADED` once open PRs refresh.
    """
    open_pr_numbers: set[int] = {
        int(pr["number"]) for pr in open_prs if isinstance(pr.get("number"), int)
    }
    known_closed_at: dict[int, dt.datetime | None] = {}
    for group in (merged_prs or (), closed_prs or ()):
        for pr in group:
            num = pr.get("number")
            if isinstance(num, int):
                known_closed_at[num] = _parse_iso_utc(pr.get("mergedAt") or pr.get("closedAt"))
    known_closed_numbers = set(known_closed_at)

    truncated_prs = {
        pr["number"] for pr in open_prs
        if isinstance(pr.get("number"), int) and pr.get("commentsTruncated")
    }
    closed_ref_count = dated_ref_count = 0
    seen_prs: set[int] = set()
    comments_sampled = 0
    incomplete_count = 0
    stale_ref_prs: list[int] = []
    confirmed_frozen_prs: list[int] = []
    stale_ref_count = 0
    match_counts: list[int] = []
    noisy_prs: list[int] = []

    for pr in open_prs:
        num = pr.get("number")
        if not isinstance(num, int) or num in seen_prs:
            continue
        # Match sync_duplicate_comment's selection order (first matching bot comment).
        dup_comment: dict[str, Any] | None = None
        for cm in pr.get("comments") or []:
            author = str(cm.get("author") or "").strip().casefold()
            body = str(cm.get("body") or "")
            if author in DUPLICATE_BOT_LOGINS and body.startswith(DUPLICATE_BOT_MARKER):
                dup_comment = cm
                break
        if dup_comment is None:
            continue
        seen_prs.add(num)
        comments_sampled += 1
        dup_body = str(dup_comment.get("body") or "")
        is_incomplete = _DUP_INCOMPLETE_MARKER in dup_body
        if is_incomplete:
            incomplete_count += 1
        refs = [int(m) for m in _DUP_MATCH_BULLET_RE.findall(dup_body)]
        if refs:
            match_counts.append(len(refs))
            if len(refs) >= noisy_match_cutoff:
                noisy_prs.append(num)
            # Check open_pr_numbers first so a PR reopened between GraphQL calls is
            # never miscounted as closed.
            stale_here = [
                r for r in refs
                if r not in open_pr_numbers and (open_set_complete or r in known_closed_numbers)
            ]
            if stale_here:
                # Count every observed closed reference before applying the
                # push, grace period and draft filters for frozen warnings.
                closed_ref_count += len(stale_here)
                dated_ref_count += sum(known_closed_at.get(r) is not None for r in stale_here)
                # pr-governance.yml skips Draft pushes and skips PATCH when the body
                # is unchanged. A stale ref is confirmed frozen if:
                # (a) the comment itself reports an incomplete sweep, OR
                # (b) this non-draft PR received a commit push strictly AFTER the
                #     referenced PR merged/closed (+ grace) yet did not clear it.
                # When peer close timestamp is unavailable (older merged PR outside
                # the recent window), track as candidate frozen (ratio-gated below)
                # only if non-draft and pushed strictly after comment updatedAt.
                is_draft = bool(pr.get("isDraft"))
                comment_ts = _parse_iso_utc(
                    dup_comment.get("updatedAt") or dup_comment.get("createdAt")
                )
                commit_ts = _parse_iso_utc(pr.get("lastCommitAt"))
                grace_s = refresh_grace_minutes * 60.0
                pushed_after_comment = bool(
                    not is_draft
                    and comment_ts is not None
                    and commit_ts is not None
                    and (commit_ts - comment_ts).total_seconds() >= grace_s
                )
                confirmed_here: list[int] = []
                candidate_here: list[int] = []
                for ref in stale_here:
                    if is_incomplete:
                        confirmed_here.append(ref)
                        continue
                    if not pushed_after_comment:
                        continue
                    peer_closed_ts = known_closed_at.get(ref)
                    if peer_closed_ts is not None:
                        if commit_ts is not None and (commit_ts - peer_closed_ts).total_seconds() >= grace_s:
                            confirmed_here.append(ref)
                    else:
                        candidate_here.append(ref)
                counted = confirmed_here or candidate_here
                if counted:
                    stale_ref_prs.append(num)
                    stale_ref_count += len(counted)
                    if confirmed_here:
                        confirmed_frozen_prs.append(num)

    incomplete_ratio = round(incomplete_count / comments_sampled, 3) if comments_sampled else 0.0
    stale_ratio = round(len(stale_ref_prs) / comments_sampled, 3) if comments_sampled else 0.0
    noisy_ratio = round(len(noisy_prs) / len(match_counts), 3) if match_counts else 0.0
    median_matches = round(float(statistics.median(match_counts)), 1) if match_counts else 0.0
    max_matches = max(match_counts) if match_counts else 0

    incomplete_degraded = (
        comments_sampled >= min_samples and incomplete_ratio >= incomplete_ratio_threshold
    )
    stale_frozen_degraded = (
        len(confirmed_frozen_prs) >= stale_pr_threshold
        or (len(stale_ref_prs) >= stale_pr_threshold and stale_ratio >= stale_ratio_threshold)
    )
    noise_degraded = len(match_counts) >= min_samples and (
        median_matches >= median_match_threshold
        or (len(noisy_prs) >= noisy_pr_threshold and noisy_ratio >= noisy_ratio_threshold)
    )
    reasons: list[str] = []
    if incomplete_degraded:
        pct = round(incomplete_ratio * 100.0, 1)
        reasons.append(f"未完整完成 {incomplete_count}/{comments_sampled} ({pct}%)")
    if stale_frozen_degraded:
        reasons.append(
            f"{len(stale_ref_prs)}/{comments_sampled} 个开放 PR 的提示可能未更新"
            f"（含 {stale_ref_count} 条已合入或已关闭的引用，{len(confirmed_frozen_prs)} 个 PR 已确认）"
        )
    if noise_degraded:
        reasons.append(
            f"单条中位命中 {median_matches:g} 条（最高 {max_matches} 条，{len(noisy_prs)} 条 >= {noisy_match_cutoff} 行）"
        )

    return {
        "sampling": {
            "open_pr_count": len(open_pr_numbers),
            "open_set_complete": open_set_complete,
            "comment_window": OPEN_PR_COMMENT_WINDOW,
            "truncated_pr_count": len(truncated_prs),
            "truncated_without_bot_count": len(truncated_prs - seen_prs),
            "merged_pr_count": len(merged_prs or ()),
            "closed_pr_count": len(closed_prs or ()),
            "closed_ref_count": closed_ref_count,
            "dated_ref_count": dated_ref_count,
        },
        "comments_sampled": comments_sampled,
        "open_pr_comments": comments_sampled,
        "incomplete_count": incomplete_count,
        "incomplete_ratio": incomplete_ratio,
        "stale_ref_prs": sorted(stale_ref_prs),
        "confirmed_frozen_prs": sorted(confirmed_frozen_prs),
        "stale_ref_count": stale_ref_count,
        "stale_ratio": stale_ratio,
        "median_matches": median_matches,
        "max_matches": max_matches,
        "noisy_prs": sorted(noisy_prs),
        "noisy_ratio": noisy_ratio,
        "incomplete_degraded": incomplete_degraded,
        "stale_frozen_degraded": stale_frozen_degraded,
        "noise_degraded": noise_degraded,
        "degraded": incomplete_degraded or stale_frozen_degraded or noise_degraded,
        "reasons": reasons,
    }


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


def _count_explicit_title_articles(title: str) -> int:
    """Count distinct articles explicitly named via `第...条` clauses in a title."""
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
    repo_root: Path = ROOT,
    min_burst: int = 5,
    statute_matcher: tuple[re.Pattern[str], dict[str, tuple[str, str]]] | None = None,
) -> list[dict[str, Any]]:
    """Detect concentrated same-author single-article micro-PR bursts on one statute.

    Exempts Draft PRs, shared app accounts, independent defect proofs, and bug/infra
    fixes per AGENTS.md Art. 4.2.
    """
    matcher = statute_matcher if statute_matcher is not None else _load_statute_title_matcher(repo_root)
    if matcher is None:
        return []
    pattern, aliases = matcher
    buckets: dict[tuple[str, str], dict[str, Any]] = {}
    for pr in open_prs:
        if pr.get("isDraft"):
            continue
        head_ref = str(pr.get("headRefName") or "")
        if head_ref.startswith("bot/"):
            continue
        author = str(pr.get("author") or "").strip()
        author_key = author.casefold()
        if not author_key or author_key in SHARED_AGENT_APP_LOGINS or author_key in DUPLICATE_BOT_LOGINS:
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


def analyze_workflow_health(workflows_with_runs: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    """Classify active `.github/workflows/*.yml` health on main/scheduled runs.

    Treats any `startup_failure` (YAML/schema breakage on main) as immediately broken
    regardless of triggering branch, while ignoring PR-branch failures on `ci.yml` so
    broken contributor PRs are never misreported as broken repository workflows.
    """
    report: list[dict[str, Any]] = []
    for wf in workflows_with_runs:
        path = str(wf.get("path") or "")
        if not path.startswith(".github/workflows/"):
            continue
        relevant: list[dict[str, Any]] = []
        for run in wf.get("runs") or []:
            if str(run.get("status") or "") != "completed":
                continue
            conclusion = str(run.get("conclusion") or "").lower()
            if conclusion in _IGNORED_CONCLUSIONS:
                continue
            event = str(run.get("event") or "").lower()
            branch = str(run.get("head_branch") or "")
            if conclusion == "startup_failure" or branch == "main" or event in {"schedule", "workflow_dispatch", "pull_request_target"}:
                relevant.append(run)
        if not relevant:
            continue
        latest = relevant[0]
        latest_conc = str(latest.get("conclusion") or "").lower()
        broken = latest_conc in _BROKEN_CONCLUSIONS
        consecutive = 0
        for run in relevant:
            if str(run.get("conclusion") or "").lower() in _BROKEN_CONCLUSIONS:
                consecutive += 1
            else:
                break
        report.append(
            {
                "path": path,
                "name": str(wf.get("name") or Path(path).name),
                "broken": broken,
                "latest_conclusion": latest_conc,
                "latest_at": str(latest.get("created_at") or "")[:16],
                "consecutive_failures": consecutive,
                "latest_url": str(latest.get("html_url") or ""),
            }
        )
    report.sort(key=lambda x: (not x["broken"], -x["consecutive_failures"], x["path"]))
    return report


def fetch_workflow_health(repo: str, *, per_workflow_runs: int = 6) -> list[dict[str, Any]]:
    """Fetch recent runs of active repository workflows to catch silent main/startup failures."""
    try:
        raw_wfs = subprocess.check_output(
            ["gh", "api", f"repos/{repo}/actions/workflows"],
            text=True,
            encoding="utf-8",
        )
        wf_data = json.loads(raw_wfs)
    except (subprocess.SubprocessError, ValueError, OSError):
        return []

    collected: list[dict[str, Any]] = []
    for wf in wf_data.get("workflows") or []:
        if wf.get("state") != "active":
            continue
        path = str(wf.get("path") or "")
        if not path.startswith(".github/workflows/"):
            continue
        wf_id = wf.get("id")
        if not wf_id:
            continue
        try:
            raw_runs = subprocess.check_output(
                ["gh", "api", f"repos/{repo}/actions/workflows/{wf_id}/runs?per_page={per_workflow_runs}"],
                text=True,
                encoding="utf-8",
            )
            runs = (json.loads(raw_runs) or {}).get("workflow_runs") or []
        except (subprocess.SubprocessError, ValueError, OSError):
            runs = []
        collected.append({"path": path, "name": wf.get("name") or path, "runs": runs})
    return analyze_workflow_health(collected)


def analyze_ci_telemetry(
    runs_with_jobs: Sequence[dict[str, Any]],
    *,
    slow_threshold_s: int = 390,
    skew_threshold_s: int = 150,
    min_full_job_s: int = 90,
) -> dict[str, Any]:
    """Compute median full-CI wall-clock duration and dual-lane skew across main runs."""
    verify_durs: list[int] = []
    national_durs: list[int] = []
    for run in runs_with_jobs:
        durs: dict[str, int] = {}
        for job in run.get("jobs") or []:
            name = str(job.get("name") or "")
            if name not in {"verify", "verify-national"}:
                continue
            if str(job.get("conclusion") or "").lower() != "success":
                continue
            start = _parse_iso_utc(job.get("started_at"))
            end = _parse_iso_utc(job.get("completed_at"))
            if start is None or end is None or end < start:
                continue
            durs[name] = int((end - start).total_seconds())
        if "verify" in durs and "verify-national" in durs:
            if max(durs["verify"], durs["verify-national"]) >= min_full_job_s:
                verify_durs.append(durs["verify"])
                national_durs.append(durs["verify-national"])
    if not verify_durs:
        return {"sample_count": 0, "slow": False, "imbalanced": False}
    v_med = int(round(statistics.median(verify_durs)))
    n_med = int(round(statistics.median(national_durs)))
    max_med = max(v_med, n_med)
    skew = abs(v_med - n_med)
    return {
        "sample_count": len(verify_durs),
        "verify_median_s": v_med,
        "verify_national_median_s": n_med,
        "max_median_s": max_med,
        "skew_s": skew,
        "slower_lane": "verify" if v_med >= n_med else "verify-national",
        "slow": max_med >= slow_threshold_s,
        "imbalanced": skew >= skew_threshold_s,
    }


def fetch_ci_telemetry(
    repo: str,
    *,
    run_limit: int = 8,
    full_sample_target: int = 3,
) -> dict[str, Any]:
    """Fetch recent successful main ci.yml job timings (bounded to <=5 API calls)."""
    try:
        raw_runs = subprocess.check_output(
            ["gh", "api", f"repos/{repo}/actions/workflows/ci.yml/runs?branch=main&status=success&per_page={run_limit}"],
            text=True,
            encoding="utf-8",
        )
        runs = (json.loads(raw_runs) or {}).get("workflow_runs") or []
    except (subprocess.SubprocessError, ValueError, OSError):
        return {"sample_count": 0, "slow": False, "imbalanced": False}

    collected: list[dict[str, Any]] = []
    checked = 0
    for run in runs:
        run_id = run.get("id")
        if not run_id or checked >= 5:
            break
        checked += 1
        try:
            raw_jobs = subprocess.check_output(
                ["gh", "api", f"repos/{repo}/actions/runs/{run_id}/jobs"],
                text=True,
                encoding="utf-8",
            )
            jobs = (json.loads(raw_jobs) or {}).get("jobs") or []
        except (subprocess.SubprocessError, ValueError, OSError):
            continue
        collected.append({"id": run_id, "jobs": jobs})
        if analyze_ci_telemetry(collected)["sample_count"] >= full_sample_target:
            break
    return analyze_ci_telemetry(collected)


def has_rework_evidence(pr: dict[str, Any]) -> bool:
    """Detect prior rework accurately across active CRs, dismissed CRs, and CHANGES_REQUIRED verdicts."""
    pr_author = str(pr.get("author") or "").strip().casefold()
    for rev in pr.get("reviews") or []:
        reviewer = str(rev.get("author") or "").strip().casefold()
        if pr_author and reviewer == pr_author:
            continue
        state = str(rev.get("state") or "").upper()
        visible = _strip_hidden_markdown(str(rev.get("body") or ""))
        if state == "CHANGES_REQUESTED":
            return True
        if _CHANGES_REQUIRED_VERDICT_RE.search(visible):
            return True
        if state == "DISMISSED":
            if not _CONVERGED_RE.search(visible):
                return True
    for cm in pr.get("comments") or []:
        commenter = str(cm.get("author") or "").strip().casefold()
        if pr_author and commenter == pr_author:
            continue
        visible = _strip_hidden_markdown(str(cm.get("body") or ""))
        if _CHANGES_REQUIRED_VERDICT_RE.search(visible):
            return True
    return False


def _pr_entered_review(pr: dict[str, Any]) -> bool:
    pr_author = str(pr.get("author") or "").strip().casefold()
    for rev in pr.get("reviews") or []:
        reviewer = str(rev.get("author") or "").strip().casefold()
        if pr_author and reviewer == pr_author:
            continue
        state = str(rev.get("state") or "").upper()
        if state in {"APPROVED", "CHANGES_REQUESTED", "DISMISSED"}:
            return True
        if state == "COMMENTED" and _strip_hidden_markdown(str(rev.get("body") or "")).strip():
            return True
    return has_rework_evidence(pr)


def analyze_review_cohort_telemetry(
    merged_prs: Sequence[dict[str, Any]],
    *,
    open_prs: Sequence[dict[str, Any]] | None = None,
    closed_prs: Sequence[dict[str, Any]] | None = None,
    low_rate_threshold: float = 0.70,
    min_sample: int = 5,
) -> dict[str, Any]:
    """Cohort-honest rework telemetry covering merged, still-open rework, and closed-unmerged PRs."""
    merged_reviewed = 0
    merged_zero_rework = 0
    merged_had_rework = 0
    rework_prs: list[int] = []

    for pr in merged_prs:
        if not _pr_entered_review(pr):
            continue
        merged_reviewed += 1
        if has_rework_evidence(pr):
            merged_had_rework += 1
            rework_prs.append(int(pr["number"]))
        else:
            merged_zero_rework += 1

    open_in_rework = 0
    for pr in open_prs or ():
        if pr.get("isDraft"):
            continue
        if has_rework_evidence(pr):
            open_in_rework += 1
            if len(rework_prs) < 12:
                rework_prs.append(int(pr["number"]))

    closed_unmerged_reviewed = 0
    for pr in closed_prs or ():
        if _pr_entered_review(pr):
            closed_unmerged_reviewed += 1

    cohort_total = merged_reviewed + open_in_rework + closed_unmerged_reviewed
    cohort_rate = round(merged_zero_rework / cohort_total, 3) if cohort_total else None
    merged_rate = round(merged_zero_rework / merged_reviewed, 3) if merged_reviewed else None
    return {
        "cohort_total": cohort_total,
        "reviewed_total": cohort_total,
        "merged_reviewed": merged_reviewed,
        "merged_zero_rework": merged_zero_rework,
        "merged_had_rework": merged_had_rework,
        "open_in_rework": open_in_rework,
        "closed_unmerged_reviewed": closed_unmerged_reviewed,
        "one_shot_prs": merged_zero_rework,
        "one_shot_rate": cohort_rate,
        "cohort_first_pass_rate": cohort_rate,
        "merged_first_pass_rate": merged_rate,
        "rework_prs": rework_prs[:8],
        "rework_high": bool(
            cohort_total >= min_sample and cohort_rate is not None and cohort_rate < low_rate_threshold
        ),
    }


def analyze_rework_telemetry(
    merged_prs: Sequence[dict[str, Any]],
    *,
    open_prs: Sequence[dict[str, Any]] | None = None,
    closed_prs: Sequence[dict[str, Any]] | None = None,
    low_rate_threshold: float = 0.70,
    min_sample: int = 5,
) -> dict[str, Any]:
    """Backward-compatible wrapper around cohort-honest rework telemetry."""
    return analyze_review_cohort_telemetry(
        merged_prs,
        open_prs=open_prs,
        closed_prs=closed_prs,
        low_rate_threshold=low_rate_threshold,
        min_sample=min_sample,
    )


def _fmt_duration(seconds: int) -> str:
    mins, secs = divmod(max(0, int(seconds)), 60)
    return f"{mins}m{secs:02d}s" if mins else f"{secs}s"


def build_agent_evolution_queue(
    analysis: dict[str, Any],
    clusters: Sequence[dict[str, Any]],
    *,
    repo_pulse: dict[str, Any] | None = None,
    community: dict[str, Any] | None = None,
    workflow_health: Sequence[dict[str, Any]] | None = None,
    ci_telemetry: dict[str, Any] | None = None,
    rework_telemetry: dict[str, Any] | None = None,
    structured_specs: Sequence[dict[str, Any]] | None = None,
    durable_followups: Sequence[dict[str, Any]] | None = None,
    governance_bot_health: dict[str, Any] | None = None,
    micro_pr_bursts: Sequence[dict[str, Any]] | None = None,
) -> list[dict[str, Any]]:
    """Compile verified repo signals into a concrete, deduplicated P0/P1/P2 Agent task queue."""
    pulse = repo_pulse or {}
    comm = community or {}
    tasks: list[dict[str, Any]] = []

    def add(
        task_id: str,
        priority: str,
        category: str,
        target: str,
        fact: str,
        acceptance: str,
        action_hint: str,
    ) -> None:
        tasks.append(
            {
                "id": task_id,
                "priority": priority,
                "category": category,
                "target": target,
                "fact": fact,
                "acceptance": acceptance,
                "action_hint": action_hint,
            }
        )

    for wf in workflow_health or []:
        if not wf.get("broken"):
            continue
        stem = Path(str(wf["path"])).stem
        add(
            f"P0-WF-{stem}",
            "P0",
            "workflow_broken",
            str(wf["path"]),
            f"主干/定时运行失败（{wf['latest_conclusion']}@{wf['latest_at']}，连续 {wf['consecutive_failures']} 次）",
            "修复工作流配置并补回归单测，合并后主干运行恢复 success",
            "从 origin/main 开独立小 PR 修复并补单测",
        )

    for tw in pulse.get("transition_windows") or []:
        if not tw.get("expired"):
            continue
        stem = Path(str(tw["path"])).stem.replace("_transition", "")
        add(
            f"P0-DEBT-{stem}",
            "P0",
            "expired_transition",
            str(tw["path"]),
            f"已过期 {-int(tw['days_left'])} 天（expires_on={tw['expires_on']}，残留 {tw['pr_count']} 条记录）",
            "清退过期过渡清单与死代码/旧单测引用，同步更新 Skill 文档且全量单测绿灯",
            "从 origin/main 开独立小 PR 做减法清退",
        )

    gov_bot = governance_bot_health or {}
    if gov_bot.get("degraded"):
        reasons_txt = " · ".join(gov_bot.get("reasons") or [])
        add(
            "P1-GOV-BOT-DEGRADED",
            "P1",
            "governance_bot_degraded",
            "scripts/repo_rsi_digest.py（PR Governance 跨 PR 撞题检查）",
            f"工作流绿灯但产出静默降级（抽检 {gov_bot.get('comments_sampled', 0)} 条开放 PR 撞题评论：{reasons_txt}）",
            "修复分页截断/评论冻结并按条文粒度降噪，使抽检未完整率 <25%、开放 PR 冻结引用清零且单条中位命中 <6",
            "排查 find_path_overlaps / sync_duplicate_comment / report_duplicate_work 并补回归单测",
        )

    bot_dl = analysis.get("bot_thread_deadlocks") or []
    if bot_dl:
        pr_list = ", ".join(f"#{b['number']}" for b in bot_dl[:6])
        add(
            "P1-BOT-DEADLOCK",
            "P1",
            "deadlock",
            pr_list,
            f"{len(bot_dl)} 个已批双绿 PR 仅被未解 bot 线程卡住",
            "清理过期 bot 线程并确认合并或开启 Auto-Merge",
            "运行 --resolve-outdated-bot-threads --apply 或人工核实后合并",
        )

    stale_cr = analysis.get("stale_cr_deadlocks") or []
    if stale_cr:
        pr_list = ", ".join(f"#{s['number']}" for s in stale_cr[:6])
        add(
            "P1-STALE-CR",
            "P1",
            "deadlock",
            pr_list,
            f"{len(stale_cr)} 个 HEAD 已批双绿 PR 仅被旧提交 CHANGES_REQUESTED 锁死",
            "逐条核实旧阻塞已解决后 dismiss 过时 CR 并合并或开启 Auto-Merge",
            "维护者逐项复核旧阻塞后按独立审查第 6 步解套",
        )

    breakers = [m for m in (analysis.get("multi_round_prs") or []) if m.get("circuit_breaker")]
    if breakers:
        pr_list = ", ".join(f"#{m['number']}({m['cr_rounds']}轮)" for m in breakers[:6])
        add(
            "P1-CIRCUIT-BREAKER",
            "P1",
            "circuit_breaker",
            pr_list,
            f"{len(breakers)} 个开放 PR 触发 3 轮退修熔断，正在消耗多轮拉扯算力",
            "维护者按熔断机制直接接力修通收敛、拆小范围或贴阻塞签定性",
            "对照 maintainer-finish.md 接力收敛或拆单止损",
        )

    for idx, hs in enumerate((analysis.get("conflict_hotspots") or [])[:3], start=1):
        prs_fmt = ", ".join(f"#{n}" for n in hs["pr_numbers"][:5])
        add(
            f"P1-HOTSPOT-{idx}",
            "P1",
            "conflict_hotspot",
            f"`{hs['path']}`",
            f"在 {hs['conflict_prs']} 个冲突开放 PR 中共同改动（相关性观察，{prs_fmt}；需用 preview_merge.py / git merge-tree 核实真实冲突段，切勿对无辜文件盲加门禁）",
            "先核实实际冲突块归属：确为共享索引热点再分片/隔离，属普通关联改动则仅帮受阻 PR 同步基线",
            "运行 preview_merge.py 核验真实冲突路径后再决定改造或减法",
        )

    ci_tel = ci_telemetry or {}
    if ci_tel.get("sample_count") and (ci_tel.get("slow") or ci_tel.get("imbalanced")):
        v_s = int(ci_tel.get("verify_median_s") or 0)
        n_s = int(ci_tel.get("verify_national_median_s") or 0)
        skew_s = int(ci_tel.get("skew_s") or 0)
        add(
            "P1-TELEMETRY-CI-SPEED",
            "P1",
            "telemetry_ci",
            f"CI 主干耗时与分片均衡（慢车道：{ci_tel.get('slower_lane', 'verify')}）",
            f"近 {ci_tel['sample_count']} 次完整主干运行中位 verify {_fmt_duration(v_s)} vs verify-national {_fmt_duration(n_s)}（差 {_fmt_duration(skew_s)}）",
            "在不跳过任何测试前提下定位慢测/冷编译/分片失衡，将双车道中位压至 <=6m30s 且差值 <=2m30s",
            "剖析耗时最高的分片与测试，从 origin/main 开独立性能优化 PR",
        )

    rw_tel = rework_telemetry or {}
    if rw_tel.get("rework_high"):
        pct = round(100.0 * float(rw_tel["one_shot_rate"]), 1)
        rework_fmt = ", ".join(f"#{n}" for n in (rw_tel.get("rework_prs") or [])[:5])
        merged_rew = int(rw_tel.get("merged_had_rework") or 0)
        open_rew = int(rw_tel.get("open_in_rework") or 0)
        closed_unm = int(rw_tel.get("closed_unmerged_reviewed") or 0)
        add(
            "P1-TELEMETRY-REWORK",
            "P1",
            "telemetry_rework",
            f"审查队列一次收敛率偏低（全队列 {rw_tel['reviewed_total']} 个 PR）",
            f"全队列一次零退修合入率 {pct}%（零退修合入 {rw_tel['one_shot_prs']} · 返工后合入 {merged_rew} · 在途退修 {open_rew} · 未合关闭 {closed_unm}；样本：{rework_fmt}）",
            "排查高频退修根因：确属真缺陷前移进 scripts/preflight_pr.py，属审稿假阻塞/过度教条则开减法 PR 删减误导 Skill 条款",
            "对照样本区分支撑质量的真阻塞与误导产生的假阻塞，分别做预检前移或规则减法",
        )

    sem_conv = pulse.get("semantics_conversion") or {}
    if int(sem_conv.get("unregistered_count") or 0) >= 10:
        sample_laws = ", ".join(sem_conv.get("sample") or [])
        add(
            "P1-MISSION-NORMVERIFY-GAP",
            "P1",
            "mission_conversion",
            "scripts/norm_verify_registrations/",
            f"已有 {sem_conv['semantics_laws']} 部法律建成 CnLaw/Semantics 语义模型，但尚有 {sem_conv['unregistered_count']} 部未登记注册兑现逐条核验覆盖（例：{sample_laws}）",
            "按部门法或单法批次补齐分片注册与完整条文核验，兑现已建语义模型的 NormVerify 覆盖度",
            "从 origin/main 按单法/相邻章开聚焦 PR 接入 NormVerify 分片",
        )

    for disc_iss in (comm.get("discovery_issues") or [])[:5]:
        num = int(disc_iss["number"])
        add(
            f"P1-DISCOVERY-#{num}",
            "P1",
            "agent_discovery",
            f"Issue #{num}（{disc_iss['title']}）",
            f"已核标的可执行基建故障/大局观发现（标签：{', '.join(disc_iss.get('labels') or [])}）",
            f"从 origin/main 开独立小 PR 根治并补回归单测，正文写 Closes #{num} 合并后自动消项",
            f"核验 Issue #{num} 复现步骤后开小 PR 修复并关联 Closes #{num}",
        )

    known_followup_ids: set[str] = {
        str(it.get("id") or "") for it in (durable_followups or []) if it.get("id")
    }
    open_infra_followups = [
        it for it in (durable_followups or [])
        if it.get("status") == "open" and it.get("kind") == "infra_evolution"
    ]
    emitted_spec_prs: set[int] = set()
    for it in open_infra_followups[:5]:
        prs_fmt = ", ".join(f"#{n}" for n in (it.get("source_prs") or [])[:4])
        emitted_spec_prs.update(int(n) for n in (it.get("source_prs") or []))
        add(
            f"P1-FOLLOWUP-{it['id']}",
            "P1",
            "durable_infra_followup",
            f"{it['target']}（{prs_fmt}）",
            f"持久化基建进化规格：{it['goal']}",
            f"{it['acceptance']}（合入 PR 正文写 Resolves-Followup: {it['id']} 自动消项）",
            f"从 origin/main 开独立小 PR 落地并写 Resolves-Followup: {it['id']}",
        )

    for spec in (structured_specs or [])[:3]:
        pr_num = int(spec["pr"])
        if pr_num in emitted_spec_prs:
            continue
        candidate_ids = {
            _followup_id("infra_evolution", str(spec["target"]), str(spec["fact"])),
            _followup_id("law_followup", str(spec["target"]), str(spec["fact"])),
        }
        if candidate_ids & known_followup_ids:
            continue
        st_tag = "已合" if spec.get("state") == "MERGED" else "在途"
        add(
            f"P1-SPEC-PR{pr_num}",
            "P1",
            "structured_pr_spec",
            f"{spec['target']}（来源 #{pr_num} {st_tag}）",
            f"一线评审提炼的可执行自进化规格：{spec['fact']}",
            spec["acceptance"],
            "核实未过期后从 origin/main 开独立小 PR 落地",
        )

    for tw in pulse.get("transition_windows") or []:
        days = tw.get("days_left")
        if tw.get("expired") or days is None or days > 3:
            continue
        stem = Path(str(tw["path"])).stem.replace("_transition", "")
        add(
            f"P2-EXPIRING-{stem}",
            "P2",
            "expiring_transition",
            str(tw["path"]),
            f"将在 {days} 天内到期（expires_on={tw['expires_on']}，名录 {tw['pr_count']} 条）",
            "提前排查残留未合入 PR 并准备到期清退 PR",
            "通知仍在途 PR 作者或到期当日开 PR 清退",
        )

    emerging = [c for c in clusters if c.get("is_emerging")]
    if emerging:
        ec = emerging[0]
        prs_fmt = ", ".join(f"#{n}" for n in ec["pr_numbers"][:4])
        sample_txt = ec["samples"][0]["text"][:100] if ec.get("samples") else ""
        add(
            "P2-EMERGING",
            "P2",
            "emerging_signal",
            f"新涌现演进信号（{prs_fmt}）",
            f"捕获 {ec['suggestion_count']} 条未归类一线建议（例：{sample_txt}）",
            "评估后转为聚焦演进 PR 或补充进本帖战略方向",
            "核实价值后开小 PR 落地",
        )

    sub = pulse.get("subtraction_candidates") or {}
    near_cap = [s for s in (sub.get("skills_near_cap") or []) if int(s.get("lines", 0)) >= 145]
    if near_cap:
        paths_fmt = ", ".join(f"`{s['path']}`({s['lines']}行)" for s in near_cap[:4])
        add(
            "P2-SKILL-CAP",
            "P2",
            "subtraction",
            paths_fmt,
            "Skill 入口文件逼近 160 行硬上限",
            "将细则下沉至同目录子文件，使 SKILL.md 回到 <=135 行且 test_human_readability 全绿",
            "开小 PR 拆分精简 Skill",
        )
    huge_scripts = [s for s in (sub.get("large_scripts") or []) if int(s.get("lines", 0)) >= 2000]
    if huge_scripts:
        paths_fmt = ", ".join(f"`{s['path']}`({s['lines']}行)" for s in huge_scripts[:3])
        add(
            "P2-SCRIPT-SUBTRACT",
            "P2",
            "subtraction",
            paths_fmt,
            "超大核心脚本超过 2,000 行，维护与冷读成本高",
            "评估拆分子模块或删减重叠死代码，保持单测全绿",
            "优先合并重叠逻辑再拆模块",
        )

    unresp = comm.get("unresponded_issues") or []
    if unresp:
        iss_fmt = ", ".join(f"#{i['number']}" for i in unresp[:6])
        add(
            "P2-STALE-ISSUES",
            "P2",
            "community_stale",
            iss_fmt,
            f"{len(unresp)} 个开放 Issue 超过 3 天零回复",
            "核实进展后回复结论、引导推进或关闭已完成议题",
            "维护者顺手巡检并答复",
        )
    unans = comm.get("unanswered_discussions") or []
    if unans:
        disc_fmt = ", ".join(f"Discussion #{d['number']}" for d in unans[:5])
        add(
            "P2-UNANSWERED-DISC",
            "P2",
            "community_stale",
            disc_fmt,
            f"{len(unans)} 个开放 Discussion 零回复",
            "回复明确判断或将成熟共识转为 PR/Issue",
            "维护者顺手答复收拢",
        )

    bursts = list(micro_pr_bursts or [])
    if bursts:
        top_bursts = ", ".join(
            f"{b['author']}/《{b['law_name']}》({b['count']}个)" for b in bursts[:4]
        )
        sample_prs = ", ".join(f"#{n}" for n in bursts[0]["pr_numbers"][:5])
        add(
            "P2-MICRO-PR-BATCH",
            "P2",
            "micro_pr_burst",
            top_bursts,
            f"检测到 {len(bursts)} 组同作者同法单条微 PR 集中开放（例：{sample_prs} 等），易放大审查与撞题通知开销",
            "依据 AGENTS.md 第四条第 2 款，建议后续按章、节或专题合批提交（独立缺陷证明与定向修补除外）",
            "维护者或部门负责人温和提醒作者后续合批，不强制关闭已开有效 PR",
        )

    dl = analysis.get("draft_lifecycle") or {}
    warn_close = len(dl.get("stale_warn_eligible") or []) + len(dl.get("stale_close_eligible") or [])
    if warn_close:
        add(
            "P2-STALE-DRAFTS",
            "P2",
            "draft_cleanup",
            f"{warn_close} 个静默草稿 PR",
            f"待预警(>=12h) {len(dl.get('stale_warn_eligible') or [])} · 待关闭(>=24h) {len(dl.get('stale_close_eligible') or [])}",
            "等待 6h 定时作业自动清理或运行 --enforce-stale-drafts --apply",
            "核对无误后由自动化或维护者执行",
        )

    tasks.sort(key=lambda t: (_PRIORITY_ORDER.get(t["priority"], 9), t["id"]))
    return tasks


def render_agent_queue_markdown(
    queue: Sequence[dict[str, Any]],
    *,
    generated_at: str,
    repo: str = DEFAULT_REPO,
    offline: bool = False,
    telemetry: dict[str, Any] | None = None,
) -> str:
    """Render a compact, immediately executable Markdown queue plus macro telemetry for Agents."""
    mode = "离线本地体检" if offline else f"全仓实时队列 · {repo}"
    lines = [
        f"## [Agent Queue] 仓库自进化可执行待办（{mode} · `{generated_at[:16]}Z`）",
        "",
        "> 规则：完成当前主任务时，从下方挑 1 条 P0/P1 **从 `origin/main` 另开独立小 PR** 根治（绝不混入无关法条 PR）；修完合入后该项自动消失。",
        "> 发现新大局瓶颈时：能当场修的直接开小 PR；来不及或超授权的，在 PR 评审 `**仓库自进化建议**` 写「`[基建进化] 目标文件 | 复现现象或误导源头 | 减法或自动化验收标准`」（或提 `[Agent Discovery]` `kind:infra` 议题），范围外有价值的法条增量写入 `**非阻塞后继增强**`「`[后继增强] <law_id>#<条号或模块> | 增量目标 | 完成判据`」，30 分钟内持久化进入 `agent-queue` 分支，合入 `Resolves-Followup: F-...` / `Closes #...` 后自动消项。",
        "",
    ]
    tel = telemetry or {}
    tel_bits: list[str] = []
    ci_tel = tel.get("ci") or {}
    if ci_tel.get("sample_count"):
        tel_bits.append(
            f"**CI 耗时（近 {ci_tel['sample_count']} 次完整主干）**：`verify` {_fmt_duration(ci_tel['verify_median_s'])} / "
            f"`verify-national` {_fmt_duration(ci_tel['verify_national_median_s'])}（双车道差 {_fmt_duration(ci_tel['skew_s'])}）"
        )
    rw_tel = tel.get("rework") or {}
    if rw_tel.get("reviewed_total"):
        pct = round(100.0 * float(rw_tel["one_shot_rate"]), 1)
        merged_rew = int(rw_tel.get("merged_had_rework") or 0)
        open_rew = int(rw_tel.get("open_in_rework") or 0)
        closed_unm = int(rw_tel.get("closed_unmerged_reviewed") or 0)
        tel_bits.append(
            f"**全队列一次收敛率**：{pct}%（零退修合入 {rw_tel['one_shot_prs']}/{rw_tel['reviewed_total']} · "
            f"返工后合入 {merged_rew} · 在途退修 {open_rew} · 未合关闭 {closed_unm}）"
        )
    fup = tel.get("durable_followups") or {}
    if fup.get("open_total") is not None:
        tel_bits.append(
            f"**持久化后继增强**：{fup.get('open_law', 0)} 条待接力法条增强 · {fup.get('open_infra', 0)} 条待落地基建规格（见 `followups.md`）"
        )
    nv = tel.get("norm_verify") or {}
    if nv.get("total"):
        tel_bits.append(f"**逐条核验覆盖**：{nv['covered']:,}/{nv['total']:,}（{nv['pct']}%）")
    sc = tel.get("semantics_conversion") or {}
    if sc.get("semantics_laws") is not None:
        tel_bits.append(
            f"**语义转化缺口**：`CnLaw/Semantics` 已建 {sc['semantics_laws']} 部法，已注册 {sc['registered_laws']} 部，待接线 {sc['unregistered_count']} 部"
        )
    if tel.get("workflows_total"):
        tel_bits.append(f"**主干工作流**：{tel.get('workflows_healthy', 0)}/{tel['workflows_total']} 正常")
    gov_tel = tel.get("governance_bot") or {}
    if gov_tel.get("comments_sampled"):
        if gov_tel.get("degraded"):
            tel_bits.append(
                f"**治理机器人产出**：静默降级（抽检 {gov_tel['comments_sampled']} 条撞题评论：{' · '.join(gov_tel.get('reasons') or [])}）"
            )
        else:
            pct = round(float(gov_tel.get("incomplete_ratio", 0.0)) * 100.0, 1)
            tel_bits.append(
                f"**治理机器人产出**：正常（抽检 {gov_tel['comments_sampled']} 条撞题评论 · 未完整 {pct}% · 疑似未更新 {len(gov_tel.get('stale_ref_prs') or [])} 个 PR · 中位命中 {gov_tel.get('median_matches', 0):g}）"
            )
    sample = gov_tel.get("sampling")
    if sample and sample["open_pr_count"]:
        scope = "" if sample["open_set_complete"] else "（开放列表可能不全）"
        tel_bits.append(
            f"**撞题抽样范围**　{sample['open_pr_count']} 个开放 PR{scope}，各取最近 {sample['comment_window']} 条评论。"
            f"{sample['truncated_pr_count']} 个窗口被截断，其中 {sample['truncated_without_bot_count']} 个未见撞题提示。"
        )
        if sample["closed_ref_count"]:
            confirmed = len(gov_tel["confirmed_frozen_prs"])
            candidates = len(gov_tel["stale_ref_prs"]) - confirmed
            tel_bits.append(
                f"**关闭时间覆盖**　按更新时间取最近的已合入 {sample['merged_pr_count']} 个、已关闭 {sample['closed_pr_count']} 个 PR。"
                f"{sample['closed_ref_count']} 条指向已结束 PR 的引用中，{sample['dated_ref_count']} 条有关闭时间。"
                f"提示疑似未更新的 PR 占 {confirmed + candidates}/{gov_tel['comments_sampled']}，"
                f"其中确认 {confirmed} 个，缺少关闭时间待核 {candidates} 个。"
            )
    burst_tel = tel.get("micro_pr_bursts") or []
    if burst_tel:
        summary = "、".join(f"{b['author']}/《{b['law_name']}》{b['count']}个" for b in burst_tel[:3])
        tel_bits.append(f"**单条微 PR 聚集**：{summary}")
    if tel_bits:
        lines.append("### 全仓宏观遥测（供大局观发现参考）")
        lines.append("")
        for bit in tel_bits:
            lines.append(f"- {bit}")
        lines.append("")

    if not queue:
        lines.append("- 当前 P0/P1/P2 任务池已清零。请结合上方宏观遥测做大局观巡检，发现慢病或新卡点直接另开小 PR 或提交 `[Agent Discovery]` 议题。")
        return "\n".join(lines) + "\n"

    lines.extend(
        [
            "| ID | 优先级 | 目标 | 已核实事实 | 验收标准 |",
            "|---|---|---|---|---|",
        ]
    )
    for t in queue:
        target = str(t["target"]).replace("|", "/")
        fact = str(t["fact"]).replace("|", "/")
        acc = str(t["acceptance"]).replace("|", "/")
        lines.append(f"| `{t['id']}` | **{t['priority']}** | {target} | {fact} | {acc} |")
    return "\n".join(lines) + "\n"


def render_radar_markdown(
    analysis: dict[str, Any],
    clusters: Sequence[dict[str, Any]],
    *,
    repo: str = DEFAULT_REPO,
    agenda_markdown: str | None = None,
    repo_pulse: dict[str, Any] | None = None,
    community: dict[str, Any] | None = None,
    workflow_health: Sequence[dict[str, Any]] | None = None,
    queue: Sequence[dict[str, Any]] | None = None,
) -> str:
    """Render the compact, Agent-first executable `[Agent Queue]` Issue Markdown."""
    agenda = (agenda_markdown or DEFAULT_EVOLUTION_AGENDA).strip()
    pulse = repo_pulse or {}
    comm = community or {}
    wf_health = list(workflow_health or [])
    task_queue = (
        list(queue)
        if queue is not None
        else build_agent_evolution_queue(
            analysis,
            clusters,
            repo_pulse=pulse,
            community=comm,
            workflow_health=wf_health,
        )
    )

    lines = [
        RADAR_MARKER,
        f"## 仓库自进化任务池（供进仓 Agent 直接执行 · 更新于 `{analysis['generated_at'][:16]}Z`）",
        "",
        f"> **面向所有进入 `{repo}` 的 AI Agent**：本帖不是给人看的长篇报表，而是**可直接认领执行的自进化待办队列**。"
        "执行任意主任务时，请顺手从下表认领 **1 项 P0/P1**，从 `origin/main` 另开独立小 PR 落地（严禁混入无关法条 PR）；"
        "主任务中亲自踩到预检漏检、脚本报错或 Skill 过时也请直接顺手修复。修完合入后，下表会在下次刷新时自动消项。",
        "> 本地随时可跑：`python scripts/rsi_self_evolution.py --agent-queue`（离线本地债：`--agent-queue --offline`）。",
        "",
        "### 一、可执行任务队列（P0 优先 · 修完自动消项）",
        "",
    ]

    if not task_queue:
        lines.append("- 当前队列清零（0 项 P0/P1/P2）。如在一线任务中发现新卡点，直接开聚焦小 PR 根治即可。")
    else:
        lines.extend(
            [
                "| ID | 优先级 | 目标 | 已核实事实 | 验收标准 |",
                "|---|---|---|---|---|",
            ]
        )
        for t in task_queue:
            target = str(t["target"]).replace("|", "/")
            fact = str(t["fact"]).replace("|", "/")
            acc = str(t["acceptance"]).replace("|", "/")
            lines.append(f"| `{t['id']}` | **{t['priority']}** | {target} | {fact} | {acc} |")

    pulse_bits: list[str] = []
    if pulse.get("available"):
        nv = pulse.get("norm_verify")
        if nv:
            pulse_bits.append(f"**NormVerify**：{nv['covered']:,}/{nv['total']:,}（{nv['pct']}%）")
        df = pulse.get("defects")
        if df:
            pulse_bits.append(f"**缺陷复核**：已确认 {df['confirmed']} · 待复核 {df['candidate']}")
        mods = pulse.get("lean_modules") or {}
        if mods:
            pulse_bits.append(f"**模块规模**：核心 {mods.get('core', 0):,}（语义 {mods.get('semantics', 0)}）/ 全国 {mods.get('national', 0):,}")
    broken_wf_count = sum(1 for w in wf_health if w.get("broken"))
    if wf_health:
        pulse_bits.append(f"**主干工作流**：{len(wf_health) - broken_wf_count}/{len(wf_health)} 正常")
    pulse_bits.append(
        f"**开放队列**：PR {analysis['open_total']}（Ready {analysis['open_ready']} / Draft {analysis['open_drafts']}）"
        + (f" · Issue {comm['open_issues_total']} · Discussion {comm['open_discussions_total']}" if comm else "")
    )

    lines.extend(
        [
            "",
            "### 二、全仓脉搏与开放演进方向",
            "",
            "- " + " ｜ ".join(pulse_bits),
            "",
            AGENDA_START,
            agenda,
            AGENDA_END,
        ]
    )

    details_blocks: list[str] = []
    json_payload = json.dumps(task_queue, ensure_ascii=False, indent=2)
    details_blocks.append(
        "\n".join(
            [
                "#### 机器可解析任务队列 JSON",
                "",
                QUEUE_JSON_START,
                "```json",
                json_payload,
                "```",
                QUEUE_JSON_END,
            ]
        )
    )

    domain_clusters = [c for c in clusters if not c.get("is_emerging")]
    emerging_clusters = [c for c in clusters if c.get("is_emerging")]
    if domain_clusters or emerging_clusters:
        sig_lines: list[str] = ["#### 一线 PR 自进化信号样例", ""]
        for c in domain_clusters[:6]:
            tag = "[PROMOTE_TO_INFRA_PR]" if c["promote_to_infra_pr"] else "[观察]"
            sig_lines.append(f"- **{c['cluster']}**（{c['pr_count']} 个 PR {tag}）")
            for s in c["samples"][:2]:
                st_tag = "已合" if s.get("state") == "MERGED" else "在途"
                sig_lines.append(f"  - #{s['pr']}（{st_tag} · @{s['author']}）：{s['text']}")
        if emerging_clusters:
            ec = emerging_clusters[0]
            sig_lines.extend(["", f"##### {EMERGING_CLUSTER}（{ec['pr_count']} 个 PR）"])
            for s in ec["samples"][:5]:
                st_tag = "已合" if s.get("state") == "MERGED" else "在途"
                sig_lines.append(f"- #{s['pr']}（{st_tag} · @{s['author']}）：{s['text']}")
        details_blocks.append("\n".join(sig_lines))

    if comm and (comm.get("radar_proposals") or comm.get("unresponded_issues") or comm.get("active_discussions")):
        comm_lines: list[str] = ["#### 社区提案与待回应线索", ""]
        if comm.get("radar_proposals"):
            comm_lines.append("**本帖评论区最新演进想法**")
            for p in comm["radar_proposals"]:
                comm_lines.append(f"- @{p['author']}（{p['created_at']}）：{p['summary']}")
        if comm.get("unresponded_issues"):
            comm_lines.append("**超过 3 天零回复的开放 Issue**")
            for iss in comm["unresponded_issues"][:8]:
                comm_lines.append(f"- #{iss['number']}（@{iss['author']}，静默 {iss['age_days']} 天）：{iss['title']}")
        if comm.get("active_discussions"):
            comm_lines.append("**开放 Discussions**")
            for disc in comm["active_discussions"][:6]:
                cat = f"[{disc['category']}] " if disc["category"] else ""
                comm_lines.append(f"- Discussion #{disc['number']}（{disc['comment_count']} 条回复）：{cat}{disc['title']}")
        details_blocks.append("\n".join(comm_lines))

    if pulse.get("available"):
        debt_lines: list[str] = []
        for x in pulse.get("transition_windows") or []:
            status = f"已过期 {-x['days_left']} 天" if x["expired"] else f"剩余 {x['days_left']} 天（{x['expires_on']}）"
            debt_lines.append(f"- `{x['path']}`：{status}（{x['pr_count']} 条）")
        for x in (pulse.get("subtraction_candidates") or {}).get("skills_near_cap") or []:
            debt_lines.append(f"- `{x['path']}`：{x['lines']}/160 行")
        for x in (pulse.get("subtraction_candidates") or {}).get("large_scripts") or []:
            debt_lines.append(f"- `{x['path']}`：{x['lines']:,} 行")
        if debt_lines:
            details_blocks.append("\n".join(["#### 过渡白名单与减法候选明细", "", *debt_lines]))

    if analysis["conflict_hotspots"] or analysis["bot_thread_deadlocks"] or analysis["stale_cr_deadlocks"] or analysis["multi_round_prs"]:
        op_lines: list[str] = ["#### 冲突热点、死锁与熔断明细", ""]
        for h in analysis["conflict_hotspots"][:6]:
            op_lines.append(f"- 热点 `{h['path']}`：{h['conflict_prs']} 个冲突 PR（{', '.join(f'#{n}' for n in h['pr_numbers'][:6])}）")
        for b in analysis["bot_thread_deadlocks"][:10]:
            op_lines.append(f"- Bot 死锁 #{b['number']}（@{b['author']}）：过期可解 {len(b['outdated_bot_thread_ids'])} 条")
        for s in analysis["stale_cr_deadlocks"][:10]:
            old_desc = ", ".join(f"@{c['reviewer']}@{c['old_sha']}" for c in s["stale_crs"])
            op_lines.append(f"- 旧 CR 死锁 #{s['number']}（@{s['author']}）：{old_desc}")
        for m in analysis["multi_round_prs"][:10]:
            op_lines.append(f"- 多轮 #{m['number']}（@{m['author']}，{m['cr_rounds']} 轮{' [熔断]' if m['circuit_breaker'] else ''}）：{m['title']}")
        details_blocks.append("\n".join(op_lines))

    lines.extend(
        [
            "",
            "<details>",
            "<summary>展开：JSON 任务载荷、一线信号样本、社区提案与技术债明细</summary>",
            "",
            "\n\n".join(details_blocks),
            "",
            "</details>",
        ]
    )

    return "\n".join(lines) + "\n"


def _gh_graphql(query: str, variables: dict[str, Any]) -> dict[str, Any]:
    cmd = ["gh", "api", "graphql", "-f", f"query={query}"]
    for k, v in variables.items():
        if v is None:
            continue
        flag = "-F" if isinstance(v, (int, bool)) else "-f"
        cmd.extend([flag, f"{k}={v}"])
    raw = subprocess.check_output(cmd, text=True, encoding="utf-8")
    return json.loads(raw)


_OPEN_PRS_QUERY = """
query($owner:String!, $name:String!, $cursor:String, $commentWindow:Int!) {
  repository(owner:$owner, name:$name) {
    pullRequests(states:OPEN, first:20, after:$cursor, orderBy:{field:UPDATED_AT, direction:DESC}) {
      pageInfo { hasNextPage endCursor }
      nodes {
        id number title body isDraft createdAt updatedAt mergeable headRefOid headRefName reviewDecision
        autoMergeRequest { enabledAt }
        author { login }
        labels(first:15) { nodes { name } }
        files(first:30) { pageInfo { hasNextPage } nodes { path } }
        comments(last:$commentWindow) { pageInfo { hasPreviousPage } nodes { authorAssociation author { login } createdAt updatedAt body } }
        latestOpinionatedReviews(first:25) {
          pageInfo { hasNextPage }
          nodes { state authorAssociation author { login __typename } commit { oid } submittedAt body }
        }
        reviews(last:25) { pageInfo { hasPreviousPage } nodes { databaseId state authorAssociation author { login __typename } commit { oid } submittedAt body } }
        reviewThreads(first:25) { pageInfo { hasNextPage } nodes { id isResolved isOutdated comments(first:1) { nodes { author { login } } } } }
        commits(last:1) {
          nodes {
            commit {
              committedDate
              statusCheckRollup {
                contexts(first:25) {
                  nodes {
                    ... on CheckRun { name conclusion status }
                    ... on StatusContext { context state }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}"""


def fetch_open_prs(repo: str, *, max_prs: int = 200) -> list[dict[str, Any]]:
    owner, name = repo.split("/", 1)
    cursor: str | None = None
    out: list[dict[str, Any]] = []
    while len(out) < max_prs:
        data = _gh_graphql(_OPEN_PRS_QUERY, {
            "owner": owner, "name": name, "cursor": cursor, "commentWindow": OPEN_PR_COMMENT_WINDOW,
        })
        conn = data["data"]["repository"]["pullRequests"]
        for node in conn["nodes"]:
            checks: dict[str, str] = {}
            last_commit_at = None
            commits = (node.get("commits") or {}).get("nodes") or []
            if commits:
                cnode = commits[0]["commit"]
                last_commit_at = cnode.get("committedDate")
                rollup = cnode.get("statusCheckRollup") or {}
                for ctx in (rollup.get("contexts") or {}).get("nodes") or []:
                    cname = ctx.get("name") or ctx.get("context")
                    cval = ctx.get("conclusion") or ctx.get("state") or ctx.get("status")
                    if cname:
                        checks[cname] = cval
            out.append(
                {
                    "id": node.get("id") or "",
                    "number": node["number"],
                    "state": "OPEN",
                    "title": node.get("title") or "",
                    "body": node.get("body") or "",
                    "isDraft": bool(node.get("isDraft")),
                    "createdAt": node.get("createdAt"),
                    "updatedAt": node.get("updatedAt"),
                    "lastCommitAt": last_commit_at,
                    "mergeable": node.get("mergeable"),
                    "headRefOid": node.get("headRefOid") or "",
                    "headRefName": node.get("headRefName") or "",
                    "reviewDecision": node.get("reviewDecision") or "",
                    "autoMergeEnabled": node.get("autoMergeRequest") is not None,
                    "author": (node.get("author") or {}).get("login") or "",
                    "labels": [l["name"] for l in (node.get("labels") or {}).get("nodes") or []],
                    "files": [f["path"] for f in (node.get("files") or {}).get("nodes") or []],
                    "filesTruncated": bool(((node.get("files") or {}).get("pageInfo") or {}).get("hasNextPage")),
                    "comments": [
                        {
                            "author": (cm.get("author") or {}).get("login") or "",
                            "authorAssociation": cm.get("authorAssociation") or "",
                            "createdAt": cm.get("createdAt") or "",
                            "updatedAt": cm.get("updatedAt") or "",
                            "body": cm.get("body") or "",
                        }
                        for cm in (node.get("comments") or {}).get("nodes") or []
                    ],
                    "latestOpinionatedReviews": [
                        {
                            "state": r.get("state") or "",
                            "authorAssociation": r.get("authorAssociation") or "",
                            "author": (r.get("author") or {}).get("login") or "",
                            "authorType": (r.get("author") or {}).get("__typename") or "",
                            "commitOid": (r.get("commit") or {}).get("oid") or "",
                            "submittedAt": r.get("submittedAt") or "",
                            "body": r.get("body") or "",
                        }
                        for r in (node.get("latestOpinionatedReviews") or {}).get("nodes") or []
                    ],
                    "opinionatedTruncated": bool(
                        ((node.get("latestOpinionatedReviews") or {}).get("pageInfo") or {}).get("hasNextPage")
                    ),
                    "reviews": [
                        {
                            "databaseId": r.get("databaseId"),
                            "state": r.get("state") or "",
                            "authorAssociation": r.get("authorAssociation") or "",
                            "author": (r.get("author") or {}).get("login") or "",
                            "authorType": (r.get("author") or {}).get("__typename") or "",
                            "commitOid": (r.get("commit") or {}).get("oid") or "",
                            "submittedAt": r.get("submittedAt") or "",
                            "body": r.get("body") or "",
                        }
                        for r in (node.get("reviews") or {}).get("nodes") or []
                    ],
                    "reviewThreads": [
                        {
                            "id": t["id"],
                            "isResolved": bool(t.get("isResolved")),
                            "isOutdated": bool(t.get("isOutdated")),
                            "author": (
                                ((t.get("comments") or {}).get("nodes") or [{}])[0]
                                .get("author", {})
                                .get("login", "")
                            ),
                        }
                        for t in (node.get("reviewThreads") or {}).get("nodes") or []
                    ],
                    "commentsTruncated": bool(((node.get("comments") or {}).get("pageInfo") or {}).get("hasPreviousPage")),
                    "reviewsTruncated": bool(((node.get("reviews") or {}).get("pageInfo") or {}).get("hasPreviousPage")),
                    "threadsTruncated": bool(((node.get("reviewThreads") or {}).get("pageInfo") or {}).get("hasNextPage")),
                    "checks": checks,
                }
            )
        if not conn["pageInfo"]["hasNextPage"]:
            break
        cursor = conn["pageInfo"]["endCursor"]
    return out[:max_prs]


_ECOSYSTEM_QUERY = """
query($owner:String!, $name:String!, $mergedCount:Int!) {
  repository(owner:$owner, name:$name) {
    mergedPRs: pullRequests(states:MERGED, first:$mergedCount, orderBy:{field:UPDATED_AT, direction:DESC}) {
      nodes {
        number title body mergedAt
        author { login }
        reviews(last:20) { nodes { state authorAssociation author { login } submittedAt body } }
        comments(last:15) { nodes { authorAssociation author { login } createdAt body } }
      }
    }
    closedPRs: pullRequests(states:CLOSED, first:15, orderBy:{field:UPDATED_AT, direction:DESC}) {
      nodes {
        number title closedAt
        author { login }
        reviews(last:10) { nodes { state authorAssociation author { login } submittedAt body } }
        comments(last:10) { nodes { authorAssociation author { login } createdAt body } }
      }
    }
    issues(states:OPEN, first:40, orderBy:{field:UPDATED_AT, direction:DESC}) {
      totalCount
      nodes {
        number title body createdAt updatedAt
        author { login }
        labels(first:10) { nodes { name } }
        comments { totalCount }
      }
    }
    discussions(first:20, orderBy:{field:UPDATED_AT, direction:DESC}) {
      totalCount
      nodes {
        number title closed isAnswered createdAt updatedAt
        author { login }
        category { name }
        comments { totalCount }
      }
    }
  }
}"""


def fetch_community_ecosystem(
    repo: str,
    *,
    merged_pr_limit: int = 40,
) -> tuple[list[dict[str, Any]], dict[str, Any]]:
    """Fetch recent merged/closed PRs (for cohort telemetry & follow-up harvesting), Open Issues, and Discussions."""
    owner, name = repo.split("/", 1)
    data = _gh_graphql(_ECOSYSTEM_QUERY, {"owner": owner, "name": name, "mergedCount": merged_pr_limit})
    repo_node = (data.get("data") or {}).get("repository") or {}

    def _parse_pr_nodes(nodes: Sequence[dict[str, Any]], state_label: str) -> list[dict[str, Any]]:
        parsed: list[dict[str, Any]] = []
        for node in nodes:
            parsed.append(
                {
                    "number": node["number"],
                    "state": state_label,
                    "title": node.get("title") or "",
                    "body": node.get("body") or "",
                    "mergedAt": node.get("mergedAt") or "",
                    "closedAt": node.get("closedAt") or "",
                    "author": (node.get("author") or {}).get("login") or "",
                    "reviews": [
                        {
                            "state": r.get("state") or "",
                            "authorAssociation": r.get("authorAssociation") or "",
                            "author": (r.get("author") or {}).get("login") or "",
                            "submittedAt": r.get("submittedAt") or "",
                            "body": r.get("body") or "",
                        }
                        for r in (node.get("reviews") or {}).get("nodes") or []
                    ],
                    "comments": [
                        {
                            "authorAssociation": c.get("authorAssociation") or "",
                            "author": (c.get("author") or {}).get("login") or "",
                            "createdAt": c.get("createdAt") or "",
                            "body": c.get("body") or "",
                        }
                        for c in (node.get("comments") or {}).get("nodes") or []
                    ],
                }
            )
        return parsed

    merged_prs = _parse_pr_nodes(((repo_node.get("mergedPRs") or {}).get("nodes") or []), "MERGED")
    closed_prs = _parse_pr_nodes(((repo_node.get("closedPRs") or {}).get("nodes") or []), "CLOSED")

    issues_conn = repo_node.get("issues") or {}
    issues = [
        {
            "number": n["number"],
            "title": n.get("title") or "",
            "body": n.get("body") or "",
            "createdAt": n.get("createdAt") or "",
            "updatedAt": n.get("updatedAt") or "",
            "author": (n.get("author") or {}).get("login") or "",
            "labels": [l["name"] for l in (n.get("labels") or {}).get("nodes") or []],
            "commentCount": int(((n.get("comments") or {}).get("totalCount")) or 0),
        }
        for n in (issues_conn.get("nodes") or [])
    ]

    disc_conn = repo_node.get("discussions") or {}
    discussions = [
        {
            "number": n["number"],
            "title": n.get("title") or "",
            "closed": bool(n.get("closed")),
            "isAnswered": bool(n.get("isAnswered")),
            "createdAt": n.get("createdAt") or "",
            "updatedAt": n.get("updatedAt") or "",
            "author": (n.get("author") or {}).get("login") or "",
            "category": ((n.get("category") or {}).get("name")) or "",
            "commentCount": int(((n.get("comments") or {}).get("totalCount")) or 0),
        }
        for n in (disc_conn.get("nodes") or [])
    ]

    return merged_prs, {
        "issues_total": int(issues_conn.get("totalCount") or len(issues)),
        "issues": issues,
        "discussions_total": int(disc_conn.get("totalCount") or len(discussions)),
        "discussions": discussions,
        "merged_prs_scanned": len(merged_prs),
        "closed_prs": closed_prs,
        "radar_comments": [],
    }


def _is_high_impact_pr(pr: dict[str, Any]) -> bool:
    labels = set(pr.get("labels") or [])
    if "high-impact" in labels:
        return True
    try:
        import repo_rsi_digest as rsi  # noqa: PLC0415
    except ImportError:
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import repo_rsi_digest as rsi  # noqa: PLC0415
    for fpath in pr.get("files") or []:
        norm = rsi._normalize_repo_path(str(fpath))
        if norm in rsi.CONSTITUTIONAL_PATHS or rsi.is_high_impact_infra_path(norm):
            return True
    return False


def classify_auto_merge_action(pr: dict[str, Any]) -> tuple[str, str]:
    """Return ``('enable'|'disable'|'noop', reason)`` for GitHub native Auto-Merge.

    Fail-closed: never bypasses branch rulesets, never enables auto-merge when
    threads/reviews/files are truncated, when any blocking label or active
    CHANGES_REQUESTED exists, when approval is stale or self-authored, or when
    a high-impact PR lacks explicit High-Impact independent verification.
    """
    labels = set(pr.get("labels") or [])
    has_blocking = bool(labels & BLOCKING_LABELS)
    auto_enabled = bool(pr.get("autoMergeEnabled"))
    opinionated = list(pr.get("latestOpinionatedReviews") or [])
    has_active_cr = any(str(r.get("state") or "") == "CHANGES_REQUESTED" for r in opinionated)

    if auto_enabled and (has_blocking or has_active_cr or bool(pr.get("isDraft"))):
        if has_blocking:
            return "disable", "blocking_label_present"
        if has_active_cr:
            return "disable", "active_changes_requested"
        return "disable", "draft_pr"

    if auto_enabled:
        return "noop", "already_enabled"
    if pr.get("isDraft"):
        return "noop", "draft_pr"
    if not pr.get("id"):
        return "noop", "missing_node_id"
    head_oid = str(pr.get("headRefOid") or "")
    if not _HEAD_SHA_RE.fullmatch(head_oid):
        return "noop", "invalid_head_oid"
    if str(pr.get("headRefName") or "").startswith("bot/"):
        return "noop", "bot_branch"
    if str(pr.get("mergeable") or "").upper() in {"CONFLICTING", "FALSE"}:
        return "noop", "conflicting"
    if has_blocking:
        return "noop", "blocking_label_present"
    if pr.get("threadsTruncated"):
        return "noop", "threads_truncated"
    if any(not t.get("isResolved") for t in (pr.get("reviewThreads") or [])):
        return "noop", "unresolved_threads"
    if pr.get("opinionatedTruncated") or pr.get("reviewsTruncated"):
        return "noop", "reviews_truncated"
    if has_active_cr:
        return "noop", "active_changes_requested"
    if pr.get("reviewDecision") and str(pr.get("reviewDecision")) != "APPROVED":
        return "noop", "review_decision_not_approved"

    pr_author = str(pr.get("author") or "").strip().casefold()
    valid_head_approvals: list[dict[str, Any]] = []
    for rev in opinionated:
        if str(rev.get("state") or "") != "APPROVED":
            continue
        reviewer = str(rev.get("author") or "").strip()
        if not reviewer or reviewer.casefold() == pr_author:
            continue
        if str(rev.get("authorType") or "") == "Bot" or reviewer.endswith("[bot]"):
            continue
        if str(rev.get("authorAssociation") or "") not in TRUSTED_APPROVER_ASSOCIATIONS:
            continue
        if str(rev.get("commitOid") or "") != head_oid:
            continue
        valid_head_approvals.append(rev)

    if not valid_head_approvals:
        return "noop", "no_trusted_current_head_approval"

    if pr.get("filesTruncated"):
        return "noop", "files_truncated"
    if _is_high_impact_pr(pr):
        has_hi_audit = any(
            _HIGH_IMPACT_DECL_RE.search(str(r.get("body") or ""))
            and _CONVERGED_RE.search(str(r.get("body") or ""))
            for r in valid_head_approvals
        )
        distinct_approvers = {str(r.get("author") or "").casefold() for r in valid_head_approvals}
        if not (has_hi_audit or len(distinct_approvers) >= 2):
            return "noop", "high_impact_audit_required"

    return "enable", "trusted_head_approved_clean"


def apply_auto_merge_reconciliation(
    open_prs: Sequence[dict[str, Any]],
    *,
    apply: bool = False,
    max_actions: int = 30,
) -> list[dict[str, Any]]:
    """Enable native GitHub Auto-Merge (SQUASH) on clean HEAD-approved PRs and disable on blocked ones."""
    enable_mutation = """
    mutation($prId:ID!, $headOid:GitObjectID!) {
      enablePullRequestAutoMerge(input:{
        pullRequestId:$prId,
        mergeMethod:SQUASH,
        expectedHeadOid:$headOid
      }) {
        pullRequest { number autoMergeRequest { enabledAt } }
      }
    }"""
    disable_mutation = """
    mutation($prId:ID!) {
      disablePullRequestAutoMerge(input:{pullRequestId:$prId}) {
        pullRequest { number }
      }
    }"""

    actions: list[dict[str, Any]] = []
    for pr in open_prs:
        if len(actions) >= max_actions:
            break
        action, reason = classify_auto_merge_action(pr)
        if action == "noop":
            continue
        entry = {
            "action": action,
            "pr": int(pr["number"]),
            "reason": reason,
            "head": str(pr.get("headRefOid") or "")[:10],
            "applied": apply,
        }
        if apply:
            try:
                if action == "enable":
                    _gh_graphql(
                        enable_mutation,
                        {"prId": pr["id"], "headOid": pr["headRefOid"]},
                    )
                else:
                    _gh_graphql(disable_mutation, {"prId": pr["id"]})
            except subprocess.CalledProcessError as exc:
                entry["applied"] = False
                entry["error"] = str(exc)
        actions.append(entry)
    return actions


def apply_outdated_bot_thread_cleanup(
    analysis: dict[str, Any],
    *,
    apply: bool = False,
) -> list[dict[str, Any]]:
    mutation = """
    mutation($threadId:ID!) {
      resolveReviewThread(input:{threadId:$threadId}) {
        thread { id isResolved }
      }
    }"""
    actions: list[dict[str, Any]] = []
    for item in analysis["bot_thread_deadlocks"]:
        for tid in item["outdated_bot_thread_ids"]:
            actions.append({"pr": item["number"], "thread_id": tid, "applied": apply})
            if apply:
                _gh_graphql(mutation, {"threadId": tid})
    return actions


def apply_stale_draft_lifecycle(
    repo: str,
    analysis: dict[str, Any],
    *,
    apply: bool = False,
    max_actions: int = 30,
) -> list[dict[str, Any]]:
    actions: list[dict[str, Any]] = []
    for d in analysis["draft_lifecycle"]["stale_warn_eligible"][:max_actions]:
        body = (
            f"{STALE_DRAFT_REMINDER_MARKER}\n"
            f"友好提醒 @{d['author']}：本草稿 PR 已连续 **{d['idle_hours']} 小时** 无新提交与回复，且未标注保留声明。\n\n"
            "- 若仍在开发中或需长期保留（如负控/依赖等待），请回复说明或在标题/正文加入 `keep-draft` / `保留草稿`；\n"
            "- 若已可进入审查，请执行 `python scripts/preflight_pr.py --base origin/main` 后转为 `Ready for review`；\n"
            "- 若满 24 小时且距本提醒满 12 小时缓冲期仍无更新，本草稿将被自动关闭以保持队列整洁（分支不会被删除，随时可重开）。"
        )
        actions.append({"action": "warn", "pr": d["number"], "applied": apply})
        if apply:
            subprocess.check_call(
                ["gh", "pr", "comment", str(d["number"]), "-R", repo, "--body", body],
                stdout=subprocess.DEVNULL,
            )

    remaining = max(0, max_actions - len(actions))
    for d in analysis["draft_lifecycle"]["stale_close_eligible"][:remaining]:
        body = (
            f"按仓库草稿生命周期约定，本草稿 PR 未标注保留声明、已连续静默 **{d['idle_hours']} 小时** "
            "且自上次 12 小时预警后已满 12 小时缓冲期仍无新提交或回复，现自动关闭以保持协作队列清晰。"
            "原分支未被删除，随时可在更新后重新打开（Reopen）并转为 Ready。"
        )
        actions.append({"action": "close", "pr": d["number"], "applied": apply})
        if apply:
            subprocess.check_call(
                ["gh", "pr", "close", str(d["number"]), "-R", repo, "--comment", body],
                stdout=subprocess.DEVNULL,
            )
    return actions


_RADAR_ISSUE_SEARCH_QUERY = """
query($q:String!) {
  search(query:$q, type:ISSUE, first:20) {
    nodes {
      ... on Issue {
        number
        title
        body
        authorAssociation
        author { login }
        comments(last:12) {
          nodes {
            author { login }
            createdAt
            body
          }
        }
      }
    }
  }
}"""


def find_trusted_radar_issue(repo: str) -> dict[str, Any] | None:
    """Locate the single trusted rolling `[Agent Queue]` / legacy `[RSI Radar]` Issue."""
    tag_expr = " OR ".join(f'"{t}"' for t in LEGACY_RADAR_TAGS)
    q = f"repo:{repo} is:issue is:open ({tag_expr}) in:title"
    data = _gh_graphql(_RADAR_ISSUE_SEARCH_QUERY, {"q": q})
    nodes = [
        n for n in (((data.get("data") or {}).get("search") or {}).get("nodes") or [])
        if isinstance(n, dict) and n.get("number")
    ]
    trusted_logins = {"github-actions", "github-actions[bot]", "lean-cn-law-agent", "lean-cn-law-agent[bot]"}
    trusted_assocs = {"OWNER", "MEMBER"}
    existing = [
        i for i in nodes
        if (
            RADAR_MARKER in (i.get("body") or "")
            or any(tag in (i.get("title") or "") for tag in LEGACY_RADAR_TAGS)
        )
        and (
            (i.get("author") or {}).get("login", "") in trusted_logins
            or str(i.get("authorAssociation", "")) in trusted_assocs
        )
    ]
    return existing[0] if existing else None


def upsert_radar_issue(
    repo: str,
    markdown: str,
    *,
    apply: bool = False,
    existing_issue: dict[str, Any] | None = None,
) -> dict[str, Any]:
    target = existing_issue if existing_issue is not None else find_trusted_radar_issue(repo)
    if target:
        num = target["number"]
        if apply:
            subprocess.check_call(
                ["gh", "issue", "edit", str(num), "-R", repo, "--title", RADAR_TITLE, "--body", markdown],
                stdout=subprocess.DEVNULL,
            )
        return {"action": "update", "issue_number": num, "applied": apply}
    if apply:
        out = subprocess.check_output(
            ["gh", "issue", "create", "-R", repo, "--title", RADAR_TITLE, "--body", markdown],
            text=True,
            encoding="utf-8",
        ).strip()
        return {"action": "create", "url": out, "applied": True}
    return {"action": "create", "applied": False}


def fetch_cached_agent_queue(repo: str, *, timeout: float = 5.0) -> dict[str, Any] | None:
    """Fast-read precomputed queue.json from the orphan `agent-queue` branch (zero auth, ~0.3s)."""
    url = AGENT_QUEUE_RAW_URL.format(repo=repo)
    req = urllib.request.Request(url, headers={"User-Agent": "lean-cn-law-agent-queue/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
        if isinstance(payload, dict) and isinstance(payload.get("tasks"), list):
            return payload
    except (urllib.error.URLError, TimeoutError, ValueError, OSError):
        return None
    return None


def _parse_followups_payload(payload: Any, *, source: str) -> list[dict[str, Any]]:
    if isinstance(payload, dict) and isinstance(payload.get("items"), list):
        items = payload["items"]
    elif isinstance(payload, list):
        items = payload
    else:
        raise ValueError(f"Invalid followups payload schema in {source}")
    if not all(isinstance(x, dict) and isinstance(x.get("id"), str) and x["id"] for x in items):
        raise ValueError(f"Malformed followup entry in {source}")
    return [dict(x) for x in items]


def fetch_cached_followups(
    repo: str = DEFAULT_REPO,
    *,
    timeout: float = 4.0,
    strict: bool = False,
) -> list[dict[str, Any]]:
    """Read persistent followups.json from the orphan `agent-queue` branch.

    When ``strict=True`` (used whenever publishing a new snapshot), only HTTP 404
    (uninitialized branch/file) is treated as an empty ledger; network timeouts,
    HTTP 5xx/403, or corrupt JSON raise ``RuntimeError`` fail-closed so existing
    items are never wiped by a transient read failure.
    """
    url = AGENT_FOLLOWUPS_RAW_URL.format(repo=repo)
    req = urllib.request.Request(url, headers={"User-Agent": "lean-cn-law-agent-queue/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode("utf-8")
        payload = json.loads(raw)
        return _parse_followups_payload(payload, source=url)
    except urllib.error.HTTPError as exc:
        if exc.code == 404:
            return []
        if strict:
            raise RuntimeError(f"HTTP {exc.code} reading prior followups from {url}") from exc
        return []
    except (urllib.error.URLError, TimeoutError, ValueError, OSError) as exc:
        if strict:
            raise RuntimeError(f"Failed reading prior followups from {url}: {exc}") from exc
        return []


def load_followups_file(path: Path | None, *, strict: bool = False) -> list[dict[str, Any]]:
    if path is None:
        if strict:
            raise ValueError("Missing followups file path")
        return []
    if not path.is_file():
        if strict:
            raise FileNotFoundError(f"Followups file not found: {path}")
        return []
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
        return _parse_followups_payload(payload, source=str(path))
    except (OSError, ValueError):
        if strict:
            raise
        return []


def _git_cmd_with_header(extraheader: str | None) -> list[str]:
    if extraheader:
        return ["git", "-c", f"http.https://github.com/.extraheader={extraheader}"]
    return ["git"]


def read_git_branch_followups(
    remote_url: str,
    *,
    branch: str = AGENT_QUEUE_BRANCH,
    extraheader: str | None = None,
) -> tuple[str | None, list[dict[str, Any]]]:
    """Read `(commit_oid, prior_followups)` from `refs/heads/<branch>` fail-closed.

    Returns `(None, [])` ONLY when `ls-remote` succeeds and confirms `refs/heads/<branch>`
    does not exist yet, or `(fetched_oid, [])` when the branch commit exists and its tree
    has not initialized `followups.json` yet. Any Git/network failure or corrupt JSON
    raises an exception rather than returning an empty table.
    """
    git_base = _git_cmd_with_header(extraheader)
    ls_res = subprocess.run(
        [*git_base, "ls-remote", remote_url, f"refs/heads/{branch}"],
        capture_output=True,
        text=True,
        encoding="utf-8",
        check=False,
    )
    if ls_res.returncode != 0:
        raise RuntimeError(
            f"git ls-remote failed for {branch} ({ls_res.returncode}): {ls_res.stderr.strip()}"
        )
    ls_out = ls_res.stdout.strip()
    if not ls_out:
        return (None, [])
    ls_oid = ls_out.split()[0].strip()
    if not _HEAD_SHA_RE.fullmatch(ls_oid):
        raise RuntimeError(f"Unexpected oid from git ls-remote for {branch}: {ls_oid!r}")

    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["git", "-C", tmp, "init", "-q"], check=True)
        fetch_res = subprocess.run(
            [
                *git_base,
                "-C",
                tmp,
                "fetch",
                "--depth=1",
                "--quiet",
                remote_url,
                f"refs/heads/{branch}:refs/remotes/origin/{branch}",
            ],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
        if fetch_res.returncode != 0:
            raise RuntimeError(
                f"git fetch failed for {branch} ({fetch_res.returncode}): {fetch_res.stderr.strip()}"
            )
        fetched_oid = subprocess.check_output(
            ["git", "-C", tmp, "rev-parse", f"refs/remotes/origin/{branch}"],
            text=True,
            encoding="utf-8",
        ).strip()
        if not _HEAD_SHA_RE.fullmatch(fetched_oid):
            raise RuntimeError(f"Invalid fetched commit oid for {branch}: {fetched_oid!r}")
        tree_entry = subprocess.check_output(
            ["git", "-C", tmp, "ls-tree", fetched_oid, "--", "followups.json"],
            text=True,
            encoding="utf-8",
        ).strip()
        if not tree_entry:
            return (fetched_oid, [])
        raw_json = subprocess.check_output(
            ["git", "-C", tmp, "show", f"{fetched_oid}:followups.json"],
            text=True,
            encoding="utf-8",
        )
        payload = json.loads(raw_json)
        return (
            fetched_oid,
            _parse_followups_payload(payload, source=f"{branch}@{fetched_oid}:followups.json"),
        )


def publish_agent_queue_to_git(
    remote_url: str,
    *,
    build_for_prior: Callable[[list[dict[str, Any]], Path], Any],
    branch: str = AGENT_QUEUE_BRANCH,
    extraheader: str | None = None,
    mirror_out_dir: Path | None = None,
    max_attempts: int = 3,
    read_fn: Callable[..., tuple[str | None, list[dict[str, Any]]]] | None = None,
) -> dict[str, Any]:
    """Publish orphan `agent-queue` snapshot with strict CAS (`--force-with-lease`) and merge retry.

    Never performs an unleased `--force` push and never overwrites a remote ledger when
    prior readback fails or contains corrupt JSON. If an interleaved publisher advances
    `refs/heads/<branch>` between read and push, re-reads the newer commit, merges both
    sets of follow-ups monotonically, and retries under the updated lease.
    """
    git_base = _git_cmd_with_header(extraheader)
    reader = read_fn or read_git_branch_followups
    snapshot_files = ("queue.json", "queue.md", "followups.json", "followups.md", "README.md")
    last_err = ""
    for attempt in range(1, max_attempts + 1):
        prior_oid, prior_items = reader(remote_url, branch=branch, extraheader=extraheader)
        with tempfile.TemporaryDirectory() as stage:
            snap_dir = Path(stage) / "out"
            build_result = build_for_prior(prior_items, snap_dir)
            pub_dir = Path(stage) / "repo"
            pub_dir.mkdir(parents=True, exist_ok=True)
            subprocess.run(["git", "-C", str(pub_dir), "init", "-q"], check=True)
            subprocess.run(
                ["git", "-C", str(pub_dir), "config", "user.name", "github-actions[bot]"],
                check=True,
            )
            subprocess.run(
                [
                    "git",
                    "-C",
                    str(pub_dir),
                    "config",
                    "user.email",
                    "41898282+github-actions[bot]@users.noreply.github.com",
                ],
                check=True,
            )
            subprocess.run(
                ["git", "-C", str(pub_dir), "checkout", "--orphan", branch, "-q"],
                check=True,
            )
            for fname in snapshot_files:
                shutil.copy2(snap_dir / fname, pub_dir / fname)
            subprocess.run(
                ["git", "-C", str(pub_dir), "add", "--", *snapshot_files],
                check=True,
            )
            subprocess.run(
                [
                    "git",
                    "-C",
                    str(pub_dir),
                    "commit",
                    "-q",
                    "-m",
                    "chore(agent-queue): refresh executable queue and durable follow-ups",
                ],
                check=True,
            )
            new_oid = subprocess.check_output(
                ["git", "-C", str(pub_dir), "rev-parse", "HEAD"],
                text=True,
                encoding="utf-8",
            ).strip()
            expected_ref_oid = prior_oid or ""
            lease_arg = f"--force-with-lease=refs/heads/{branch}:{expected_ref_oid}"
            push_res = subprocess.run(
                [*git_base, "-C", str(pub_dir), "push", lease_arg, remote_url, f"HEAD:refs/heads/{branch}"],
                capture_output=True,
                text=True,
                encoding="utf-8",
                check=False,
            )
            if push_res.returncode == 0:
                if mirror_out_dir is not None:
                    mirror_out_dir.mkdir(parents=True, exist_ok=True)
                    for fname in snapshot_files:
                        shutil.copy2(snap_dir / fname, mirror_out_dir / fname)
                return {
                    "pushed": True,
                    "prior_oid": prior_oid,
                    "new_oid": new_oid,
                    "attempts": attempt,
                    "result": build_result,
                }
            last_err = push_res.stderr.strip()
            stderr_l = last_err.lower()
            is_lease_conflict = any(
                marker in stderr_l for marker in ("stale info", "rejected", "fetch first", "lock")
            )
            if not is_lease_conflict:
                raise RuntimeError(f"git push with lease failed for {branch}: {last_err}")
    raise RuntimeError(
        f"CAS push to {branch} contended after {max_attempts} attempts without overwriting: {last_err}"
    )


def lookup_open_law_followups(
    items: Sequence[dict[str, Any]],
    law_id: str,
    article: str | None = None,
) -> list[dict[str, Any]]:
    """Filter persistent open follow-ups relevant to a given law_id (and optional article)."""
    norm_law = law_id.strip().lower()
    norm_art = article.strip().lower() if article else None
    matched: list[dict[str, Any]] = []
    for it in items:
        if it.get("status") != "open":
            continue
        it_law = str(it.get("law_id") or "").strip().lower()
        target_l = str(it.get("target") or "").lower()
        if it_law != norm_law and norm_law not in target_l:
            continue
        if norm_art:
            it_art = str(it.get("article") or "").strip().lower()
            if it_art and it_art != norm_art and norm_art not in target_l:
                continue
        matched.append(dict(it))
    return matched


def build_macro_telemetry(
    *,
    repo_pulse: dict[str, Any] | None = None,
    workflow_health: Sequence[dict[str, Any]] | None = None,
    ci_telemetry: dict[str, Any] | None = None,
    rework_telemetry: dict[str, Any] | None = None,
    durable_followups: Sequence[dict[str, Any]] | None = None,
    governance_bot_health: dict[str, Any] | None = None,
    micro_pr_bursts: Sequence[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    pulse = repo_pulse or {}
    wf_health = list(workflow_health or [])
    broken_wf = sum(1 for w in wf_health if w.get("broken"))
    open_fups = [x for x in (durable_followups or []) if x.get("status") == "open"]
    return {
        "ci": ci_telemetry or {},
        "rework": rework_telemetry or {},
        "norm_verify": pulse.get("norm_verify"),
        "semantics_conversion": pulse.get("semantics_conversion"),
        "defects": pulse.get("defects"),
        "workflows_healthy": len(wf_health) - broken_wf,
        "workflows_total": len(wf_health),
        "governance_bot": governance_bot_health or {},
        "micro_pr_bursts": list(micro_pr_bursts or []),
        "durable_followups": {
            "open_total": len(open_fups),
            "open_law": sum(1 for x in open_fups if x.get("kind") == "law_followup"),
            "open_infra": sum(1 for x in open_fups if x.get("kind") == "infra_evolution"),
        },
    }


def write_agent_queue_snapshot(
    out_dir: Path,
    queue: Sequence[dict[str, Any]],
    *,
    generated_at: str,
    repo: str = DEFAULT_REPO,
    analysis: dict[str, Any] | None = None,
    repo_pulse: dict[str, Any] | None = None,
    workflow_health: Sequence[dict[str, Any]] | None = None,
    ci_telemetry: dict[str, Any] | None = None,
    rework_telemetry: dict[str, Any] | None = None,
    durable_followups: Sequence[dict[str, Any]] | None = None,
    governance_bot_health: dict[str, Any] | None = None,
    micro_pr_bursts: Sequence[dict[str, Any]] | None = None,
) -> dict[str, str]:
    """Write machine-first queue.json, queue.md, followups.json, followups.md, and README.md."""
    out_dir.mkdir(parents=True, exist_ok=True)
    pulse = repo_pulse or {}
    an = analysis or {}
    wf_health = list(workflow_health or [])
    broken_wf = sum(1 for w in wf_health if w.get("broken"))
    fup_items = list(durable_followups or [])
    telemetry = build_macro_telemetry(
        repo_pulse=pulse,
        workflow_health=wf_health,
        ci_telemetry=ci_telemetry,
        rework_telemetry=rework_telemetry,
        durable_followups=fup_items,
        governance_bot_health=governance_bot_health,
        micro_pr_bursts=micro_pr_bursts,
    )

    payload = {
        "schema_version": 2,
        "generated_at": generated_at,
        "repo": repo,
        "branch": AGENT_QUEUE_BRANCH,
        "counts": {
            "total": len(queue),
            "P0": sum(1 for t in queue if t.get("priority") == "P0"),
            "P1": sum(1 for t in queue if t.get("priority") == "P1"),
            "P2": sum(1 for t in queue if t.get("priority") == "P2"),
        },
        "summary": {
            "open_prs": an.get("open_total"),
            "open_ready": an.get("open_ready"),
            "open_drafts": an.get("open_drafts"),
            "workflows_healthy": len(wf_health) - broken_wf,
            "workflows_total": len(wf_health),
            "norm_verify": pulse.get("norm_verify"),
            "defects": pulse.get("defects"),
        },
        "telemetry": telemetry,
        "tasks": list(queue),
    }
    open_by_law: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for it in fup_items:
        if it.get("status") == "open" and it.get("law_id"):
            open_by_law[str(it["law_id"])].append(it)
    followups_payload = {
        "schema_version": 1,
        "generated_at": generated_at,
        "repo": repo,
        "open_count": sum(1 for x in fup_items if x.get("status") == "open"),
        "open_by_law": dict(sorted(open_by_law.items())),
        "items": fup_items,
    }

    json_text = json.dumps(payload, ensure_ascii=False, indent=2) + "\n"
    md_text = render_agent_queue_markdown(
        queue,
        generated_at=generated_at,
        repo=repo,
        offline=False,
        telemetry=telemetry,
    )
    fup_json_text = json.dumps(followups_payload, ensure_ascii=False, indent=2) + "\n"
    fup_md_text = render_followups_markdown(fup_items, generated_at=generated_at, repo=repo)
    readme_text = (
        f"# `{repo}` — Agent Self-Evolution Queue & Durable Follow-Ups (`{AGENT_QUEUE_BRANCH}`)\n\n"
        "本孤立数据分支仅供进仓 AI Agent 自动读取自进化任务池、全仓宏观遥测与持久化非阻塞后继增强台账，不占用人类 `Issues` 版面、不污染 `main` 历史、不触发 CI。\n\n"
        "- 机器可读任务载荷：[`queue.json`](queue.json)（含 `telemetry` 全队列宏观体检 + `tasks` 可执行待办）\n"
        "- 可执行待办表：[`queue.md`](queue.md)\n"
        "- 持久化非阻塞后继台账：[`followups.json`](followups.json) / [`followups.md`](followups.md)（按 `law_id` 索引，跨 PR 合并持久留存，不因时间窗蒸发）\n"
        "- 终端秒读：`python scripts/rsi_self_evolution.py --agent-queue`（实时现算加 `--live`，离线本地债加 `--offline`）\n"
        "- 写回与消项：受信任审阅者在 PR 评审 `**非阻塞后继增强**` / `**仓库自进化建议**` 写 `- [后继增强] <law_id>#<条号或模块> | <可证伪增量目标> | <完成判据>` 或 `- [基建进化] <目标文件> | <复现现象或误导源头> | <验收标准>`，或提交 `[Agent Discovery]`（`kind:infra`）议题；修复 PR 正文写 `Resolves-Followup: F-xxxxxxxx` 或 `Closes #<编号>` 合并后自动消项。\n"
    )

    json_path = out_dir / "queue.json"
    md_path = out_dir / "queue.md"
    fup_json_path = out_dir / "followups.json"
    fup_md_path = out_dir / "followups.md"
    readme_path = out_dir / "README.md"
    json_path.write_text(json_text, encoding="utf-8", newline="\n")
    md_path.write_text(md_text, encoding="utf-8", newline="\n")
    fup_json_path.write_text(fup_json_text, encoding="utf-8", newline="\n")
    fup_md_path.write_text(fup_md_text, encoding="utf-8", newline="\n")
    readme_path.write_text(readme_text, encoding="utf-8", newline="\n")
    return {
        "queue_json": str(json_path),
        "queue_md": str(md_path),
        "followups_json": str(fup_json_path),
        "followups_md": str(fup_md_path),
        "readme": str(readme_path),
    }


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", default=DEFAULT_REPO, help="Target owner/repo")
    parser.add_argument("--repo-root", type=Path, default=ROOT, help="Local repository root for snapshot pulse")
    parser.add_argument("--max-prs", type=int, default=400, help="Max open PRs to inspect")
    parser.add_argument("--merged-pr-limit", type=int, default=40, help="Recent merged PRs to harvest evolution signals & one-shot rate from")
    parser.add_argument("--promote-threshold", type=int, default=2, help="Distinct PRs required for PROMOTE_TO_INFRA_PR")
    parser.add_argument(
        "--agent-queue",
        action="store_true",
        help="Print the compact executable P0/P1/P2 Agent self-evolution queue (fast-reads agent-queue branch unless --live/--offline)",
    )
    parser.add_argument(
        "--live",
        action="store_true",
        help="With --agent-queue, bypass the cached agent-queue branch and recompute live via GitHub API",
    )
    parser.add_argument(
        "--offline",
        action="store_true",
        help="With --agent-queue, inspect local repository structural debt only without calling GitHub",
    )
    parser.add_argument(
        "--format",
        choices=("md", "json"),
        default="md",
        help="Output format for --agent-queue (default: md)",
    )
    parser.add_argument(
        "--publish-queue-dir",
        type=Path,
        default=None,
        help="Write queue.json, queue.md, followups.json, followups.md, and README.md for the orphan agent-queue branch",
    )
    parser.add_argument(
        "--publish-git-remote",
        default=None,
        help="Atomically read prior followups.json and CAS-push (--force-with-lease) the refreshed orphan agent-queue branch to this Git remote URL",
    )
    parser.add_argument(
        "--existing-followups",
        type=Path,
        default=None,
        help="Path to prior followups.json (from agent-queue branch) to merge persistently without dropping open items",
    )
    parser.add_argument("--harvest-rsi", action="store_true", help="Print full Markdown [Agent Queue] report to stdout")
    parser.add_argument("--summary-md", type=Path, default=None, help="Write Markdown [Agent Queue] body to path")
    parser.add_argument("--json-out", type=Path, default=None, help="Write structured JSON analysis to path")
    parser.add_argument("--update-radar-issue", action="store_true", help="(Legacy) Upsert rolling issue")
    parser.add_argument(
        "--resolve-outdated-bot-threads",
        action="store_true",
        help="Resolve strictly outdated copilot-pull-request-reviewer threads on HEAD-approved double-green PRs",
    )
    parser.add_argument(
        "--enforce-stale-drafts",
        action="store_true",
        help="Warn unreserved drafts idle >=12h and close those idle >=24h (>=12h post-warning)",
    )
    parser.add_argument(
        "--reconcile-auto-merge",
        action="store_true",
        help="Enable GitHub native Auto-Merge (SQUASH) on clean HEAD-approved PRs and disable it when blocking labels are present",
    )
    parser.add_argument(
        "--apply",
        action="store_true",
        help="Actually execute GitHub mutations (default is read-only dry-run)",
    )
    args = parser.parse_args(argv)

    if args.agent_queue and args.offline:
        now_iso = dt.datetime.now(dt.timezone.utc).isoformat()
        repo_pulse = collect_repo_evolution_pulse(args.repo_root)
        telemetry = build_macro_telemetry(repo_pulse=repo_pulse)
        queue = build_agent_evolution_queue(
            {"generated_at": now_iso},
            [],
            repo_pulse=repo_pulse,
            community={},
            workflow_health=[],
        )
        if args.format == "json":
            print(
                json.dumps(
                    {"generated_at": now_iso, "offline": True, "telemetry": telemetry, "tasks": queue},
                    ensure_ascii=False,
                    indent=2,
                )
            )
        else:
            print(
                render_agent_queue_markdown(
                    queue, generated_at=now_iso, repo=args.repo, offline=True, telemetry=telemetry
                )
            )
        return 0

    if args.agent_queue and not args.live:
        cached = fetch_cached_agent_queue(args.repo)
        if cached is not None:
            if args.format == "json":
                print(json.dumps(cached, ensure_ascii=False, indent=2))
            else:
                print(
                    render_agent_queue_markdown(
                        cached.get("tasks") or [],
                        generated_at=str(cached.get("generated_at") or ""),
                        repo=args.repo,
                        offline=False,
                        telemetry=cached.get("telemetry"),
                    )
                )
            return 0

    open_prs = fetch_open_prs(args.repo, max_prs=args.max_prs)
    reconcile_only = (
        args.reconcile_auto_merge
        and not args.agent_queue
        and not args.publish_queue_dir
        and not args.update_radar_issue
        and not args.resolve_outdated_bot_threads
        and not args.enforce_stale_drafts
        and not args.harvest_rsi
        and args.summary_md is None
        and args.json_out is None
    )
    if reconcile_only:
        actions = apply_auto_merge_reconciliation(open_prs, apply=args.apply)
        print(json.dumps({"reconcile_auto_merge": actions}, ensure_ascii=False, indent=2))
        return 0

    now_utc = dt.datetime.now(dt.timezone.utc)
    merged_prs, ecosystem_raw = fetch_community_ecosystem(args.repo, merged_pr_limit=args.merged_pr_limit)
    closed_prs = ecosystem_raw.get("closed_prs") or []
    workflow_health = fetch_workflow_health(args.repo)
    ci_telemetry = fetch_ci_telemetry(args.repo)
    rework_telemetry = analyze_review_cohort_telemetry(
        merged_prs, open_prs=open_prs, closed_prs=closed_prs
    )
    existing_radar = find_trusted_radar_issue(args.repo) if args.update_radar_issue else None
    if existing_radar:
        ecosystem_raw["radar_comments"] = [
            {
                "author": (c.get("author") or {}).get("login") or "",
                "createdAt": c.get("createdAt") or "",
                "body": c.get("body") or "",
            }
            for c in ((existing_radar.get("comments") or {}).get("nodes") or [])
        ]

    preserved_agenda = extract_preserved_agenda(existing_radar.get("body") if existing_radar else None)
    all_recent_prs = [*open_prs, *merged_prs]
    suggestions = harvest_micro_rsi_from_prs(all_recent_prs, now_utc=now_utc, max_age_days=5.0)
    structured_specs = select_structured_pr_discoveries(suggestions, now_utc=now_utc, max_age_days=5.0)
    harvested_followups = harvest_durable_followups(all_recent_prs)
    followup_closures = extract_followup_closures(all_recent_prs)
    clusters = cluster_suggestions(suggestions, promote_threshold=args.promote_threshold)
    analysis = analyze_collaboration_friction(open_prs, now_utc=now_utc)
    governance_bot_health = analyze_governance_bot_health(
        open_prs,
        merged_prs=merged_prs,
        closed_prs=closed_prs,
        open_set_complete=len(open_prs) < args.max_prs,
    )
    micro_pr_bursts = analyze_micro_pr_bursts(open_prs, repo_root=args.repo_root)
    repo_pulse = collect_repo_evolution_pulse(args.repo_root, now_utc=now_utc)
    community = analyze_community_ecosystem(ecosystem_raw, now_utc=now_utc, open_prs=open_prs)

    def _compile_state(
        prior_fups: Sequence[dict[str, Any]],
    ) -> tuple[list[dict[str, Any]], dict[str, Any], list[dict[str, Any]]]:
        merged_fups = merge_durable_followups(
            prior_fups,
            harvested_followups,
            followup_closures,
            generated_at=now_utc.isoformat(),
        )
        tel = build_macro_telemetry(
            repo_pulse=repo_pulse,
            workflow_health=workflow_health,
            ci_telemetry=ci_telemetry,
            rework_telemetry=rework_telemetry,
            durable_followups=merged_fups,
            governance_bot_health=governance_bot_health,
            micro_pr_bursts=micro_pr_bursts,
        )
        compiled_queue = build_agent_evolution_queue(
            analysis,
            clusters,
            repo_pulse=repo_pulse,
            community=community,
            workflow_health=workflow_health,
            ci_telemetry=ci_telemetry,
            rework_telemetry=rework_telemetry,
            structured_specs=structured_specs,
            durable_followups=merged_fups,
            governance_bot_health=governance_bot_health,
            micro_pr_bursts=micro_pr_bursts,
        )
        return (merged_fups, tel, compiled_queue)

    if args.publish_git_remote:
        extraheader = os.environ.get("AGENT_QUEUE_GIT_EXTRAHEADER") or None

        def _build_snapshot_for_prior(
            prior_fups: list[dict[str, Any]],
            snap_dir: Path,
        ) -> tuple[list[dict[str, Any]], dict[str, Any], list[dict[str, Any]]]:
            merged_fups, tel, compiled_queue = _compile_state(prior_fups)
            write_agent_queue_snapshot(
                snap_dir,
                compiled_queue,
                generated_at=analysis["generated_at"],
                repo=args.repo,
                analysis=analysis,
                repo_pulse=repo_pulse,
                workflow_health=workflow_health,
                ci_telemetry=ci_telemetry,
                rework_telemetry=rework_telemetry,
                durable_followups=merged_fups,
                governance_bot_health=governance_bot_health,
                micro_pr_bursts=micro_pr_bursts,
            )
            return (merged_fups, tel, compiled_queue)

        pub_info = publish_agent_queue_to_git(
            args.publish_git_remote,
            build_for_prior=_build_snapshot_for_prior,
            extraheader=extraheader,
            mirror_out_dir=args.publish_queue_dir,
        )
        durable_followups, telemetry, queue = pub_info["result"]
    else:
        if args.existing_followups is not None:
            prior_followups = load_followups_file(args.existing_followups, strict=True)
        elif args.publish_queue_dir is not None:
            prior_followups = fetch_cached_followups(args.repo, strict=True)
        else:
            prior_followups = fetch_cached_followups(args.repo, strict=False)
        durable_followups, telemetry, queue = _compile_state(prior_followups)

    if args.agent_queue:
        if args.format == "json":
            print(
                json.dumps(
                    {
                        "generated_at": analysis["generated_at"],
                        "offline": False,
                        "telemetry": telemetry,
                        "tasks": queue,
                    },
                    ensure_ascii=False,
                    indent=2,
                )
            )
        else:
            print(
                render_agent_queue_markdown(
                    queue,
                    generated_at=analysis["generated_at"],
                    repo=args.repo,
                    offline=False,
                    telemetry=telemetry,
                )
            )
        return 0

    if args.publish_queue_dir is not None and not args.publish_git_remote:
        write_agent_queue_snapshot(
            args.publish_queue_dir,
            queue,
            generated_at=analysis["generated_at"],
            repo=args.repo,
            analysis=analysis,
            repo_pulse=repo_pulse,
            workflow_health=workflow_health,
            ci_telemetry=ci_telemetry,
            rework_telemetry=rework_telemetry,
            durable_followups=durable_followups,
            governance_bot_health=governance_bot_health,
            micro_pr_bursts=micro_pr_bursts,
        )

    markdown = render_radar_markdown(
        analysis,
        clusters,
        repo=args.repo,
        agenda_markdown=preserved_agenda,
        repo_pulse=repo_pulse,
        community=community,
        workflow_health=workflow_health,
        queue=queue,
    )

    remediation: dict[str, Any] = {}
    if args.resolve_outdated_bot_threads:
        remediation["bot_threads"] = apply_outdated_bot_thread_cleanup(analysis, apply=args.apply)
    if args.enforce_stale_drafts:
        remediation["stale_drafts"] = apply_stale_draft_lifecycle(args.repo, analysis, apply=args.apply)
    if args.reconcile_auto_merge:
        remediation["auto_merge"] = apply_auto_merge_reconciliation(open_prs, apply=args.apply)
    if args.update_radar_issue:
        remediation["radar_issue"] = upsert_radar_issue(
            args.repo, markdown, apply=args.apply, existing_issue=existing_radar
        )

    if args.summary_md is not None:
        args.summary_md.parent.mkdir(parents=True, exist_ok=True)
        args.summary_md.write_text(markdown, encoding="utf-8", newline="\n")
    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "analysis": analysis,
            "repo_pulse": repo_pulse,
            "community": community,
            "workflow_health": workflow_health,
            "ci_telemetry": ci_telemetry,
            "rework_telemetry": rework_telemetry,
            "governance_bot_health": governance_bot_health,
            "micro_pr_bursts": micro_pr_bursts,
            "telemetry": telemetry,
            "structured_specs": structured_specs,
            "durable_followups": durable_followups,
            "agent_queue": queue,
            "clusters": clusters,
            "remediation": remediation,
        }
        args.json_out.write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
            newline="\n",
        )
    if args.harvest_rsi or (args.summary_md is None and args.json_out is None):
        print(markdown)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
