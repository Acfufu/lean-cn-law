#!/usr/bin/env python3
"""Fork-safe automated reminder for forgotten CI-green or stale Draft PRs.

Pure Python 3.12 standard library (zero extra dependencies, built-in GITHUB_TOKEN).
Never checks out or executes untrusted fork PR code; inspects only GitHub API
metadata and posts an idempotent, rate-limited diagnostic comment to remind
contributors and AI coding agents to mark finished PRs as Ready for review.

Examples:
  python3 scripts/nudge_stale_drafts.py --dry-run
  python3 scripts/nudge_stale_drafts.py --dry-run --json
  python3 scripts/nudge_stale_drafts.py --repo lean-cn-law/lean-cn-law --apply
"""

from __future__ import annotations

import argparse
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
import json
import math
import os
import re
import subprocess
import sys
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

from repo_rsi_digest import DRAFT_DEPENDENCY_RE, _iter_pr_comments, declares_draft_reservation

DEFAULT_REPO = "lean-cn-law/lean-cn-law"
API_BASE = "https://api.github.com"

DEFAULT_GREEN_HOURS = 4.0
DEFAULT_STALE_HOURS = 6.0
DEFAULT_RENUDGE_HOURS = 72.0
DEFAULT_MAX_COMMENTS = 10

MARKER_PREFIX = "<!-- lean-cn-law-draft-nudge:v1"
MARKER_RE = re.compile(
    r"<!--\s*lean-cn-law-draft-nudge:v1(?:\s+sha=([0-9a-fA-F]{7,40}))?\s*-->"
)
HTML_COMMENT_RE = re.compile(r"<!--[\s\S]*?-->")
LINK_NEXT_RE = re.compile(r'<([^>]+)>;\s*rel="next"')
VALID_LOGIN_RE = re.compile(r"^[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?$")
VALID_REPO_RE = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
HEX_SHA_RE = re.compile(r"^[0-9a-fA-F]{40}$")

# Case-insensitive opt-out markers checked across labels, title, visible body, and non-bot comments.
OPT_OUT_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("DO NOT MERGE", re.compile(r"(?<![A-Za-z0-9])do[\s-]+not[\s-]+merge(?![A-Za-z0-9])", re.IGNORECASE)),
    ("do not take over", re.compile(
        r"(?<![A-Za-z0-9])do[\s-]+not[\s-]+(?:take[\s-]*over|(?:mark[\s-]+)?ready)(?![A-Za-z0-9])",
        re.IGNORECASE,
    )),
    ("WIP", re.compile(r"(?<![A-Za-z0-9])wip(?![A-Za-z0-9])", re.IGNORECASE)),
    ("negative control", re.compile(r"(?<![A-Za-z0-9])negative[\s_-]+control(?![A-Za-z0-9])", re.IGNORECASE)),
    ("keep-draft", re.compile(r"(?<![A-Za-z0-9])keep[\s-]+draft(?![A-Za-z0-9])", re.IGNORECASE)),
    ("负控", re.compile(r"负控")),
    ("请勿接管", re.compile(r"(?:请)?勿接管|开发中勿")),
    ("保留草稿", re.compile(r"保留草稿")),
    ("waiting for dependency", DRAFT_DEPENDENCY_RE),
)

BOT_LOGINS: frozenset[str] = frozenset(
    {
        "dependabot",
        "dependabot[bot]",
        "github-actions",
        "github-actions[bot]",
        "renovate",
        "renovate[bot]",
    }
)

_PR_NODE_FIELDS = """
        number
        title
        body
        url
        isDraft
        createdAt
        updatedAt
        headRefOid
        mergeable
        author { login __typename }
        labels(first: 100) {
          pageInfo { hasNextPage }
          nodes { name }
        }
        commits(last: 1) {
          nodes {
            commit {
              oid
              committedDate
              pushedDate
              statusCheckRollup {
                state
              }
            }
          }
        }
        reviews(last: 50) {
          pageInfo { hasPreviousPage }
          nodes { state body author { login __typename } }
        }
        comments(last: 100) {
          pageInfo { hasPreviousPage }
          nodes {
            body
            createdAt
            author { login __typename }
          }
        }"""

OPEN_PRS_QUERY = f"""
query($owner: String!, $name: String!, $cursor: String) {{
  repository(owner: $owner, name: $name) {{
    pullRequests(states: OPEN, first: 50, after: $cursor) {{
      pageInfo {{ hasNextPage endCursor }}
      nodes {{{_PR_NODE_FIELDS}
      }}
    }}
  }}
}}
"""

LIVE_PR_QUERY = f"""
query($owner: String!, $name: String!, $number: Int!) {{
  repository(owner: $owner, name: $name) {{
    pullRequest(number: $number) {{
      state{_PR_NODE_FIELDS}
    }}
  }}
}}
"""


@dataclass(frozen=True)
class DraftNudgeDecision:
    number: int
    url: str
    author: str
    head_sha8: str
    action: str
    reason: str
    detail: str
    trigger: str | None = None
    age_hours: float | None = None
    ci_state: str = "NONE"
    mergeable: str = "UNKNOWN"
    comment_body: str | None = None
    head_oid: str | None = None  # Full OID for the live recheck, never part of public summaries.

    def summary(self) -> dict[str, Any]:
        return {k: v for k, v in asdict(self).items() if k not in {"comment_body", "head_oid"}}


def _parse_iso_dt(value: Any) -> datetime | None:
    if not isinstance(value, str) or not value.strip():
        return None
    try:
        parsed = datetime.fromisoformat(value.strip().replace("Z", "+00:00"))
    except ValueError:
        return None
    if parsed.utcoffset() is None:
        return None
    return parsed.astimezone(timezone.utc)


def _extract_labels_checked(pr: dict[str, Any], *, require_page_info: bool = False) -> tuple[list[str], bool]:
    """Return ``(label_names, complete)``; fails closed on malformed or paginated label lists."""
    raw = pr.get("labels")
    if isinstance(raw, dict):
        nodes = raw.get("nodes")
        if not isinstance(nodes, list):
            return [], False
        page_info = raw.get("pageInfo")
        if page_info is None:
            complete = not require_page_info
        elif isinstance(page_info, dict):
            complete = (
                page_info.get("hasNextPage") is False
                and page_info.get("hasPreviousPage", False) is False
            )
        else:
            complete = False
    elif isinstance(raw, list):
        nodes = raw
        complete = not require_page_info
    else:
        return [], False

    labels: list[str] = []
    for item in nodes:
        if isinstance(item, dict) and isinstance(item.get("name"), str):
            labels.append(item["name"])
        elif isinstance(item, str):
            labels.append(item)
        else:
            complete = False
    return labels, complete


def _extract_labels(pr: dict[str, Any]) -> list[str]:
    return _extract_labels_checked(pr)[0]


def _is_bot_author(author: Any) -> bool:
    if not isinstance(author, dict):
        return False
    typename = str(author.get("__typename") or "")
    login = str(author.get("login") or "").strip().lower()
    if typename == "Bot":
        return True
    if login in BOT_LOGINS or login.endswith("[bot]"):
        return True
    return False


def detect_opt_out(
    title: str,
    body: str,
    labels: list[str],
    comments: list[dict[str, Any]] | None = None,
) -> str | None:
    """Return the first matched opt-out signal across labels, title, visible body, and non-bot comments."""
    for label in labels:
        for rule_name, pattern in OPT_OUT_PATTERNS:
            if pattern.search(label):
                return f"label:{rule_name}"
    for rule_name, pattern in OPT_OUT_PATTERNS:
        if pattern.search(title or ""):
            return f"title:{rule_name}"
    visible_body = HTML_COMMENT_RE.sub(" ", body or "")
    for rule_name, pattern in OPT_OUT_PATTERNS:
        if pattern.search(visible_body):
            return f"body:{rule_name}"
    for comment in comments or ():
        if not isinstance(comment, dict) or not declares_draft_reservation(comment):
            continue
        # Preserve the existing diagnostic names without using them as the gate.
        visible_comment = HTML_COMMENT_RE.sub(" ", comment["body"])
        for rule_name, pattern in OPT_OUT_PATTERNS:
            if pattern.search(visible_comment):
                return f"comment:{rule_name}"
        return "comment:reserved"
    return None


def find_latest_nudge(comments: list[dict[str, Any]]) -> tuple[str, datetime | None] | None:
    """Return ``(sha8_lower, created_at_utc)`` for the newest nudge marker comment, if any."""
    found: list[tuple[int, datetime | None, str]] = []
    for idx, comment in enumerate(comments):
        body = comment.get("body")
        if not isinstance(body, str) or MARKER_PREFIX not in body:
            continue
        match = MARKER_RE.search(body)
        if not match:
            # Fail closed if marker prefix exists in malformed form.
            found.append((idx, _parse_iso_dt(comment.get("createdAt")), ""))
            continue
        raw_sha = (match.group(1) or "").lower()
        sha8 = raw_sha[:8] if len(raw_sha) >= 8 else raw_sha
        found.append((idx, _parse_iso_dt(comment.get("createdAt")), sha8))
    if not found:
        return None
    # Prefer the comment with the newest valid timestamp; if any marker lacks a valid
    # timestamp and appears last, return created_at=None so dedup fails closed.
    dated = [entry for entry in found if entry[1] is not None]
    if dated:
        newest_dated = max(dated, key=lambda item: (item[1], item[0]))
        last_entry = found[-1]
        if last_entry[1] is None and last_entry[0] > newest_dated[0]:
            return (last_entry[2], None)
        return (newest_dated[2], newest_dated[1])
    return (found[-1][2], None)


def extract_latest_commit_info(pr: dict[str, Any]) -> tuple[str, datetime | None, str]:
    """Extract ``(head_sha8, effective_commit_dt, ci_state)`` from a PR GraphQL node."""
    commits_field = pr.get("commits")
    commit_nodes = commits_field.get("nodes") if isinstance(commits_field, dict) else None
    latest_commit: dict[str, Any] = {}
    if isinstance(commit_nodes, list) and commit_nodes:
        last_item = commit_nodes[-1]
        if isinstance(last_item, dict) and isinstance(last_item.get("commit"), dict):
            latest_commit = last_item["commit"]

    head_oid = pr.get("headRefOid")
    if not isinstance(head_oid, str) or not HEX_SHA_RE.fullmatch(head_oid):
        return ("", None, "UNKNOWN")
    head_sha8 = head_oid[:8].lower()
    commit_oid = latest_commit.get("oid")
    if not isinstance(commit_oid, str) or commit_oid.lower() != head_oid.lower():
        # The stale trigger ignores CI, so invalidate the age evidence as well.
        return (head_sha8, None, "UNKNOWN")

    pushed = latest_commit.get("pushedDate")
    commit_dt = _parse_iso_dt(pushed if pushed is not None else latest_commit.get("committedDate"))
    created_dt = _parse_iso_dt(pr.get("createdAt"))
    if commit_dt is None or created_dt is None:
        return (head_sha8, None, "UNKNOWN")

    rollup = latest_commit.get("statusCheckRollup")
    state = rollup.get("state") if isinstance(rollup, dict) else None
    ci_state = state.upper() if isinstance(state, str) and state.strip() else "NONE"
    return (head_sha8, max(commit_dt, created_dt), ci_state)


def format_hours(hours: float) -> str:
    """Format elapsed hours cleanly without ever rounding upward past actual elapsed time."""
    safe = max(0.0, float(hours))
    if safe < 10.0:
        floored = math.floor(safe * 10.0 + 1e-9) / 10.0
        if floored == int(floored):
            return str(int(floored))
        return f"{floored:.1f}"
    return str(int(safe))


def build_nudge_comment(
    *,
    repo: str,
    number: int,
    author: str,
    head_sha8: str,
    trigger: str,
    age_hours: float,
    ci_state: str,
    mergeable: str,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
) -> str:
    """Render a clean, bilingual, GFM-valid diagnostic reminder comment."""
    hours_str = format_hours(age_hours)
    renudge_str = format_hours(renudge_hours)
    greeting = f"@{author} 您好" if VALID_LOGIN_RE.fullmatch(author or "") else "您好"
    agents_url = f"https://github.com/{repo}/blob/main/AGENTS.md"
    relay_url = f"https://github.com/{repo}/blob/main/.agents/skills/lean-cn-law-pr-repair/maintainer-finish.md"

    if trigger == "ci_green":
        reason_line = (
            f"本 PR 当前仍为 `Draft`（草稿）状态，最新提交 `{head_sha8}` 的 CI 汇总状态为 `SUCCESS`，"
            f"且本次提醒计时已达 **{hours_str} 小时**（{hours_str}h）。"
        )
    else:
        reason_line = (
            f"本 PR 仍为 `Draft`（草稿），最新提交为 `{head_sha8}`。本次提醒计时已达 "
            f"**{hours_str} 小时**（{hours_str}h）。"
        )

    ci_norm = (ci_state or "NONE").upper()
    if ci_norm == "SUCCESS":
        ci_text = "CI 检查已通过（`SUCCESS`）"
    elif ci_norm in {"FAILURE", "ERROR"}:
        ci_text = f"CI 检查未通过（`{ci_norm}`，请先查看失败项并修复后再转 Ready）"
    elif ci_norm in {"PENDING", "EXPECTED"}:
        ci_text = f"CI 检查进行中（`{ci_norm}`）"
    else:
        ci_text = "CI 检查尚未运行或暂无记录（如为外部 Fork PR，维护者审阅差异后将核准运行 CI）"

    merge_norm = (mergeable or "UNKNOWN").upper()
    if merge_norm == "MERGEABLE":
        merge_text = "合并状态无冲突（`MERGEABLE`）"
    elif merge_norm == "CONFLICTING":
        merge_text = (
            "合并状态存在冲突（`CONFLICTING`），请先同步最新 `main` 分支并解决冲突"
            "（例如 `git fetch origin main && git rebase origin/main`）"
        )
    else:
        merge_text = "合并状态计算中（`UNKNOWN`）"

    marker = f"{MARKER_PREFIX} sha={head_sha8} -->"
    lines = [
        marker,
        f"{greeting}，这是一条草稿 PR 温和提醒（Draft PR reminder）：",
        "",
        f"- **触发原因 / Why this reminder fired**：{reason_line}",
        f"- **当前状态 / Current status**：{ci_text}；{merge_text}。",
        (
            f"- **下一步操作 / Next step**：依据 [`AGENTS.md`]({agents_url}) 第四条第 2 款，"
            "本提醒仅依据时间与检查状态触发，不表示作者未回复，本身也不授权接管。"
            "若未声明保留且经维护者核实连续超过 **6 小时**无作者提交与回复，"
            f"维护者可按[维护者 6 小时接力代修规范]({relay_url})接力补齐、转为 Ready 并交由未参与代修的独立审查者复审合入（完整保留原作者署名）。"
            "如本次改动已完工、准备自行送审，请点击页面下方的 **Ready for review** 按钮，或在终端执行："
        ),
        "  ```sh",
        f"  gh pr ready {number}",
        "  ```",
        (
            "- **若刻意保留草稿 / Keep as reserved draft**：如果本 PR 仍在开发中或专作负控验证、暂不希望触发提醒或维护者接力，"
            "只需在标题、正文、标签或评论中注明 `保留草稿`、`请勿接管`、`负控`、`WIP`、`DO NOT MERGE` 或 `keep-draft` 即可。"
        ),
        "",
        f"<sub>自动化提醒：同一提交仅发送一次；仅当推送新提交且距上次提醒满 {renudge_str} 小时后才会再次检查。</sub>",
    ]
    return "\n".join(lines) + "\n"


def evaluate_draft_pr(
    pr: dict[str, Any],
    *,
    now: datetime,
    repo: str = DEFAULT_REPO,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
) -> DraftNudgeDecision:
    """Evaluate one PR node and return a deterministic nudge or skip decision."""
    if now.utcoffset() is None:
        raise ValueError("now must be timezone-aware")
    ref_now = now.astimezone(timezone.utc)

    number = int(pr["number"])
    url = str(pr.get("url") or f"https://github.com/{repo}/pull/{number}")
    author_obj = pr.get("author")
    author = str(author_obj.get("login") or "") if isinstance(author_obj, dict) else ""
    mergeable = str(pr.get("mergeable") or "UNKNOWN").upper()

    if pr.get("isDraft") is not True:
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8="",
            action="skip",
            reason="not_draft",
            detail="PR is already Ready for review",
            mergeable=mergeable,
        )

    if _is_bot_author(author_obj):
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8="",
            action="skip",
            reason="bot_author",
            detail=f"Skipping bot-authored draft ({author or 'bot'})",
            mergeable=mergeable,
        )

    title = str(pr.get("title") or "")
    body = str(pr.get("body") or "")
    labels, labels_complete = _extract_labels_checked(pr)
    comments, comments_complete = _iter_pr_comments(pr.get("comments"))
    reviews, reviews_complete = _iter_pr_comments(pr.get("reviews"))
    opt_out = detect_opt_out(title, body, labels, comments=comments)
    # Reviews can reserve a Draft, but are never reminder receipts.
    if opt_out is None and any(declares_draft_reservation(r) for r in reviews):
        opt_out = "review:reserved"
    if opt_out is not None:
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8="",
            action="skip",
            reason="opt_out",
            detail=f"Matched opt-out guard ({opt_out})",
            mergeable=mergeable,
        )

    if comments_complete is not True or reviews_complete is not True or not labels_complete:
        return DraftNudgeDecision(
            number=number, url=url, author=author, head_sha8="", action="skip",
            reason="incomplete_history",
            detail="Cannot rule out a reservation in missing labels, comments, or reviews",
            mergeable=mergeable,
        )

    head_sha8, effective_dt, ci_state = extract_latest_commit_info(pr)
    if not head_sha8 or effective_dt is None:
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8=head_sha8,
            action="skip",
            reason="missing_commit_metadata",
            detail="Cannot verify current head SHA or reminder timestamps",
            ci_state=ci_state,
            mergeable=mergeable,
        )

    age_hours = max(0.0, (ref_now - effective_dt).total_seconds() / 3600.0)
    trigger: str | None = None
    if ci_state == "SUCCESS" and age_hours >= green_hours:
        trigger = "ci_green"
    elif age_hours >= stale_hours:
        trigger = "stale"

    if trigger is None:
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8=head_sha8,
            action="skip",
            reason="active_draft",
            detail=(
                f"Active draft ({format_hours(age_hours)}h old, CI={ci_state}; "
                f"thresholds green={format_hours(green_hours)}h / stale={format_hours(stale_hours)}h)"
            ),
            age_hours=round(age_hours, 2),
            ci_state=ci_state,
            mergeable=mergeable,
        )

    prior_nudge = find_latest_nudge(comments)
    if prior_nudge is not None:
        prev_sha, prev_at = prior_nudge
        if not prev_sha or prev_sha == head_sha8:
            return DraftNudgeDecision(
                number=number,
                url=url,
                author=author,
                head_sha8=head_sha8,
                action="skip",
                reason="already_nudged_same_sha",
                detail=f"Already nudged for commit {prev_sha or '(untagged)'}",
                trigger=trigger,
                age_hours=round(age_hours, 2),
                ci_state=ci_state,
                mergeable=mergeable,
            )
        if prev_at is None:
            return DraftNudgeDecision(
                number=number,
                url=url,
                author=author,
                head_sha8=head_sha8,
                action="skip",
                reason="renudge_cooldown",
                detail="Prior nudge timestamp unavailable (fail-closed)",
                trigger=trigger,
                age_hours=round(age_hours, 2),
                ci_state=ci_state,
                mergeable=mergeable,
            )
        since_nudge_hours = (ref_now - prev_at).total_seconds() / 3600.0
        if since_nudge_hours < renudge_hours:
            return DraftNudgeDecision(
                number=number,
                url=url,
                author=author,
                head_sha8=head_sha8,
                action="skip",
                reason="renudge_cooldown",
                detail=(
                    f"New commit {head_sha8} after {prev_sha}, but last nudge was "
                    f"{format_hours(since_nudge_hours)}h ago (< {format_hours(renudge_hours)}h cooldown)"
                ),
                trigger=trigger,
                age_hours=round(age_hours, 2),
                ci_state=ci_state,
                mergeable=mergeable,
            )

    comment_body = build_nudge_comment(
        repo=repo,
        number=number,
        author=author,
        head_sha8=head_sha8,
        trigger=trigger,
        age_hours=age_hours,
        ci_state=ci_state,
        mergeable=mergeable,
        renudge_hours=renudge_hours,
    )
    reason = "ci_green_forgotten" if trigger == "ci_green" else "stale_silent"
    detail = (
        f"CI-green draft idle for {format_hours(age_hours)}h"
        if trigger == "ci_green"
        else f"Draft reminder age: {format_hours(age_hours)}h (CI={ci_state})"
    )
    return DraftNudgeDecision(
        number=number,
        url=url,
        author=author,
        head_sha8=head_sha8,
        action="nudge",
        reason=reason,
        detail=detail,
        trigger=trigger,
        age_hours=round(age_hours, 2),
        ci_state=ci_state,
        mergeable=mergeable,
        comment_body=comment_body,
        head_oid=pr["headRefOid"],
    )


def plan_draft_nudges(
    prs: list[dict[str, Any]],
    *,
    now: datetime,
    repo: str = DEFAULT_REPO,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
    max_comments: int = DEFAULT_MAX_COMMENTS,
) -> list[DraftNudgeDecision]:
    """Evaluate all PRs, prioritize CI-green forgotten drafts, and enforce per-run cap."""
    nudges: list[DraftNudgeDecision] = []
    skipped: list[DraftNudgeDecision] = []
    for pr in prs:
        decision = evaluate_draft_pr(
            pr,
            now=now,
            repo=repo,
            green_hours=green_hours,
            stale_hours=stale_hours,
            renudge_hours=renudge_hours,
        )
        if decision.action == "nudge":
            nudges.append(decision)
        else:
            skipped.append(decision)

    # Prioritize CI-green forgotten drafts first, then oldest idle first, then PR number.
    nudges.sort(
        key=lambda d: (
            0 if d.trigger == "ci_green" else 1,
            -(d.age_hours or 0.0),
            d.number,
        )
    )

    cap = max(0, int(max_comments))
    selected = nudges[:cap]
    overflow = nudges[cap:]
    for decision in overflow:
        skipped.append(
            DraftNudgeDecision(
                number=decision.number,
                url=decision.url,
                author=decision.author,
                head_sha8=decision.head_sha8,
                action="skip",
                reason="capped_by_max_comments",
                detail=f"Deferred by per-run cap (--max-comments={cap}); original trigger={decision.reason}",
                trigger=decision.trigger,
                age_hours=decision.age_hours,
                ci_state=decision.ci_state,
                mergeable=decision.mergeable,
                comment_body=None,
            )
        )

    skipped.sort(key=lambda d: d.number)
    return selected + skipped


# ---------------------------------------------------------------------------
# GitHub API Client (pure urllib, zero untrusted checkout)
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
        "User-Agent": "lean-cn-law-draft-nudge",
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


def _gh_graphql(query: str, variables: dict[str, Any], token: str) -> dict[str, Any]:
    if not token:
        raise RuntimeError("GitHub GraphQL API requires GITHUB_TOKEN or GH_TOKEN")
    response, _ = _gh_request(
        "POST",
        f"{API_BASE}/graphql",
        token,
        {"query": query, "variables": variables},
    )
    if not isinstance(response, dict):
        raise RuntimeError("Unexpected non-object response from GitHub GraphQL API")
    if response.get("errors"):
        raise RuntimeError(f"GitHub GraphQL API returned errors: {response['errors']}")
    data = response.get("data")
    if not isinstance(data, dict):
        raise RuntimeError("GitHub GraphQL API returned missing data object")
    return data


def fetch_all_pr_comments(repo: str, number: int, token: str) -> list[dict[str, Any]]:
    """Paginate REST issue comments when a Draft PR has more than 100 comments."""
    comments: list[dict[str, Any]] = []
    next_url: str | None = f"{API_BASE}/repos/{repo}/issues/{number}/comments?per_page=100"
    seen_urls: set[str] = set()
    while next_url:
        if next_url in seen_urls:
            raise RuntimeError(f"Repeated pagination URL while fetching comments for #{number}")
        seen_urls.add(next_url)
        rows, headers = _gh_request("GET", next_url, token)
        if not isinstance(rows, list):
            raise RuntimeError(f"Unexpected comment list response for #{number}")
        for row in rows:
            if not isinstance(row, dict):
                raise RuntimeError(f"Unexpected comment entry for #{number}")
            user = row.get("user") if isinstance(row.get("user"), dict) else {}
            comments.append(
                {
                    "body": row.get("body"),
                    "createdAt": row.get("created_at"),
                    "author": {"login": user.get("login") or "", "__typename": user.get("type") or ""},
                }
            )
        match = LINK_NEXT_RE.search(headers.get("link", ""))
        next_url = match.group(1) if match else None
    return comments


def fetch_open_draft_prs(repo: str, token: str) -> list[dict[str, Any]]:
    """Fetch all open Draft PRs in ``repo`` using paginated GraphQL queries."""
    if not VALID_REPO_RE.fullmatch(repo):
        raise ValueError(f"Invalid repository format (expected owner/name): {repo!r}")
    owner, name = repo.split("/", 1)
    drafts: list[dict[str, Any]] = []
    cursor: str | None = None
    seen_cursors: set[str] = set()
    while True:
        data = _gh_graphql(
            OPEN_PRS_QUERY,
            {"owner": owner, "name": name, "cursor": cursor},
            token,
        )
        repo_data = data.get("repository")
        if not isinstance(repo_data, dict) or not isinstance(repo_data.get("pullRequests"), dict):
            raise RuntimeError(f"Repository {repo!r} pullRequests data missing from GraphQL response")
        page = repo_data["pullRequests"]
        nodes = page.get("nodes") or []
        for node in nodes:
            if not isinstance(node, dict) or node.get("isDraft") is not True:
                continue
            comments_field = node.get("comments")
            page_info = comments_field.get("pageInfo") if isinstance(comments_field, dict) else None
            if isinstance(page_info, dict) and page_info.get("hasPreviousPage") is True:
                full_comments = fetch_all_pr_comments(repo, int(node["number"]), token)
                node = dict(node)
                node["comments"] = {"pageInfo": {"hasPreviousPage": False}, "nodes": full_comments}
            drafts.append(node)
        info = page.get("pageInfo") or {}
        if info.get("hasNextPage") is False:
            return drafts
        cursor = info.get("endCursor")
        if not isinstance(cursor, str) or not cursor or cursor in seen_cursors:
            raise RuntimeError("Missing or repeated GraphQL pagination cursor while listing open PRs")
        seen_cursors.add(cursor)


def fetch_live_draft_pr(repo: str, number: int, token: str) -> dict[str, Any] | None:
    """Fetch one PR's live GraphQL metadata immediately before posting a reminder."""
    if not VALID_REPO_RE.fullmatch(repo):
        raise ValueError(f"Invalid repository format (expected owner/name): {repo!r}")
    owner, name = repo.split("/", 1)
    data = _gh_graphql(
        LIVE_PR_QUERY,
        {"owner": owner, "name": name, "number": int(number)},
        token,
    )
    repo_data = data.get("repository")
    if not isinstance(repo_data, dict):
        raise RuntimeError(f"Repository {repo!r} missing from live GraphQL response for #{number}")
    pr = repo_data.get("pullRequest")
    return pr if isinstance(pr, dict) else None


def recheck_live_draft_pr(
    live_pr: dict[str, Any] | None,
    *,
    number: int,
    expected_oid: str | None,
    now: datetime,
    repo: str = DEFAULT_REPO,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
) -> DraftNudgeDecision:
    """Re-evaluate a freshly fetched PR before posting; fails closed on state change, opt-out, or truncation."""
    if now.utcoffset() is None:
        raise ValueError("now must be timezone-aware")
    url = f"https://github.com/{repo}/pull/{number}"

    def _skip(reason: str, detail: str, *, author: str = "", head_sha8: str = "") -> DraftNudgeDecision:
        return DraftNudgeDecision(
            number=number,
            url=url,
            author=author,
            head_sha8=head_sha8,
            action="skip",
            reason=reason,
            detail=detail,
        )

    if not expected_oid or not HEX_SHA_RE.fullmatch(expected_oid):
        return _skip("state_changed_before_post", "Missing or invalid expected head commit OID")
    if not isinstance(live_pr, dict) or type(live_pr.get("number")) is not int or live_pr["number"] != number:
        return _skip("state_changed_before_post", "Live PR record missing or mismatched before posting")
    author_obj = live_pr.get("author")
    author = str(author_obj.get("login") or "") if isinstance(author_obj, dict) else ""
    if live_pr.get("state") != "OPEN" or live_pr.get("isDraft") is not True:
        return _skip(
            "state_changed_before_post",
            "PR left Draft or closed before posting",
            author=author,
        )
    live_oid = live_pr.get("headRefOid")
    if (
        not isinstance(live_oid, str)
        or not HEX_SHA_RE.fullmatch(live_oid)
        or live_oid.lower() != expected_oid.lower()
    ):
        return _skip(
            "state_changed_before_post",
            "PR head commit changed before posting",
            author=author,
        )

    live_decision = evaluate_draft_pr(
        live_pr,
        now=now,
        repo=repo,
        green_hours=green_hours,
        stale_hours=stale_hours,
        renudge_hours=renudge_hours,
    )
    if live_decision.action != "nudge":
        return live_decision

    _, labels_complete = _extract_labels_checked(live_pr, require_page_info=True)
    if (
        not isinstance(live_pr.get("title"), str)
        or not isinstance(live_pr.get("body"), str)
        or not labels_complete
        or not isinstance(live_pr.get("comments"), dict)
        or not isinstance(live_pr.get("reviews"), dict)
    ):
        return _skip(
            "incomplete_history",
            "Cannot verify complete live PR metadata, labels, comments, or reviews before posting",
            author=live_decision.author,
            head_sha8=live_decision.head_sha8,
        )
    return live_decision


def confirm_live_draft_nudge(
    repo: str,
    number: int,
    expected_oid: str | None,
    token: str,
    *,
    now: datetime | None = None,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
) -> DraftNudgeDecision:
    """Re-fetch live PR metadata and re-evaluate eligibility immediately before posting."""
    if now is not None and now.utcoffset() is None:
        raise ValueError("now must be timezone-aware")
    ref_now = (now or datetime.now(timezone.utc)).astimezone(timezone.utc)
    if not expected_oid or not HEX_SHA_RE.fullmatch(expected_oid):
        return DraftNudgeDecision(
            number=number,
            url=f"https://github.com/{repo}/pull/{number}",
            author="",
            head_sha8="",
            action="skip",
            reason="state_changed_before_post",
            detail="Missing or invalid expected head commit OID",
        )
    live_pr = fetch_live_draft_pr(repo, number, token)
    return recheck_live_draft_pr(
        live_pr,
        number=number,
        expected_oid=expected_oid,
        now=ref_now,
        repo=repo,
        green_hours=green_hours,
        stale_hours=stale_hours,
        renudge_hours=renudge_hours,
    )


def confirm_still_matching_draft(
    repo: str,
    number: int,
    expected_oid: str | None,
    token: str,
    *,
    now: datetime | None = None,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
) -> bool:
    """Check live draft state, full head OID, opt-outs, cooldown, and history completeness before posting."""
    return (
        confirm_live_draft_nudge(
            repo,
            number,
            expected_oid,
            token,
            now=now,
            green_hours=green_hours,
            stale_hours=stale_hours,
            renudge_hours=renudge_hours,
        ).action
        == "nudge"
    )


def post_pr_comment(repo: str, number: int, body: str, token: str) -> str:
    """Post a diagnostic comment on PR ``#number`` via GitHub Issues Comments API."""
    response, _ = _gh_request(
        "POST",
        f"{API_BASE}/repos/{repo}/issues/{number}/comments",
        token,
        {"body": body},
    )
    if isinstance(response, dict) and isinstance(response.get("html_url"), str):
        return response["html_url"]
    return f"https://github.com/{repo}/pull/{number}"


def execute_nudge_run(
    *,
    repo: str,
    token: str,
    green_hours: float = DEFAULT_GREEN_HOURS,
    stale_hours: float = DEFAULT_STALE_HOURS,
    renudge_hours: float = DEFAULT_RENUDGE_HOURS,
    max_comments: int = DEFAULT_MAX_COMMENTS,
    apply: bool = False,
    now: datetime | None = None,
) -> tuple[dict[str, Any], int]:
    """Run one full fetch -> evaluate -> optional apply cycle and return ``(summary, exit_code)``."""
    ref_now = (now or datetime.now(timezone.utc)).astimezone(timezone.utc)
    drafts = fetch_open_draft_prs(repo, token)
    decisions = plan_draft_nudges(
        drafts,
        now=ref_now,
        repo=repo,
        green_hours=green_hours,
        stale_hours=stale_hours,
        renudge_hours=renudge_hours,
        max_comments=max_comments,
    )

    planned_nudges = [d for d in decisions if d.action == "nudge"]
    skipped = [d for d in decisions if d.action != "nudge"]
    posted: list[dict[str, Any]] = []
    skipped_at_apply: list[dict[str, Any]] = []
    errors: list[dict[str, Any]] = []

    if apply:
        for decision in planned_nudges:
            try:
                live_now = ref_now if now is not None else datetime.now(timezone.utc)
                live_decision = confirm_live_draft_nudge(
                    repo,
                    decision.number,
                    decision.head_oid,
                    token,
                    now=live_now,
                    green_hours=green_hours,
                    stale_hours=stale_hours,
                    renudge_hours=renudge_hours,
                )
                if live_decision.action != "nudge":
                    skipped_at_apply.append(
                        {
                            "number": decision.number,
                            "reason": live_decision.reason,
                            "detail": live_decision.detail,
                        }
                    )
                    continue
                comment_url = post_pr_comment(repo, live_decision.number, live_decision.comment_body or "", token)
                posted.append(
                    {
                        "number": live_decision.number,
                        "author": live_decision.author,
                        "trigger": live_decision.trigger,
                        "head_sha8": live_decision.head_sha8,
                        "comment_url": comment_url,
                    }
                )
            except (RuntimeError, ValueError, OSError) as exc:
                errors.append({"number": decision.number, "error": str(exc)})

    skip_counts: dict[str, int] = {}
    for d in skipped:
        skip_counts[d.reason] = skip_counts.get(d.reason, 0) + 1

    summary = {
        "repo": repo,
        "evaluated_at": ref_now.replace(microsecond=0).isoformat().replace("+00:00", "Z"),
        "mode": "apply" if apply else "dry-run",
        "thresholds": {
            "green_hours": green_hours,
            "stale_hours": stale_hours,
            "renudge_hours": renudge_hours,
            "max_comments": max_comments,
        },
        "drafts_scanned": len(drafts),
        "planned_nudges": len(planned_nudges),
        "posted_count": len(posted),
        "skipped_count": len(skipped) + len(skipped_at_apply),
        "skip_reasons": skip_counts,
        "nudges": [d.summary() for d in planned_nudges],
        "posted": posted,
        "skipped_at_apply": skipped_at_apply,
        "skipped": [d.summary() for d in skipped],
        "errors": errors,
    }
    return summary, (1 if errors else 0)


def _print_human_summary(summary: dict[str, Any]) -> None:
    mode_tag = "[APPLY]" if summary["mode"] == "apply" else "[DRY-RUN]"
    print(
        f"{mode_tag} {summary['repo']} @ {summary['evaluated_at']} | "
        f"drafts={summary['drafts_scanned']} planned={summary['planned_nudges']} "
        f"posted={summary['posted_count']} skipped={summary['skipped_count']}"
    )
    if summary["skip_reasons"]:
        breakdown = ", ".join(f"{k}={v}" for k, v in sorted(summary["skip_reasons"].items()))
        print(f"  skip breakdown: {breakdown}")
    for item in summary["nudges"]:
        prefix = "  NUDGE" if summary["mode"] == "apply" else "  WOULD NUDGE"
        print(
            f"{prefix} #{item['number']} (@{item['author'] or 'unknown'}, sha={item['head_sha8']}, "
            f"trigger={item['trigger']}, age={item['age_hours']}h, CI={item['ci_state']}, "
            f"mergeable={item['mergeable']}): {item['detail']}"
        )
    for item in summary["posted"]:
        print(f"  POSTED #{item['number']}: {item['comment_url']}")
    for item in summary["skipped_at_apply"]:
        print(f"  SKIPPED-AT-APPLY #{item['number']}: {item['detail']}")
    for err in summary["errors"]:
        print(f"  ERROR #{err['number']}: {err['error']}", file=sys.stderr)


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Remind contributors when CI-green or stale Draft PRs are left unsubmitted."
    )
    parser.add_argument("--repo", default=DEFAULT_REPO, help=f"Target owner/repo (default: {DEFAULT_REPO})")
    parser.add_argument(
        "--green-hours",
        type=float,
        default=DEFAULT_GREEN_HOURS,
        help=f"Hours since latest commit before nudging a CI-green Draft PR (default: {DEFAULT_GREEN_HOURS:g})",
    )
    parser.add_argument(
        "--stale-hours",
        type=float,
        default=DEFAULT_STALE_HOURS,
        help=f"Hours since latest commit before nudging any silent Draft PR (default: {DEFAULT_STALE_HOURS:g})",
    )
    parser.add_argument(
        "--renudge-hours",
        type=float,
        default=DEFAULT_RENUDGE_HOURS,
        help=f"Minimum cooldown hours before re-nudging after a new commit (default: {DEFAULT_RENUDGE_HOURS:g})",
    )
    parser.add_argument(
        "--max-comments",
        "--max-comments-per-run",
        dest="max_comments",
        type=int,
        default=DEFAULT_MAX_COMMENTS,
        help=f"Maximum comments posted in one run (default: {DEFAULT_MAX_COMMENTS})",
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--dry-run",
        action="store_true",
        help="Preview planned reminders without posting comments (default when --apply is omitted)",
    )
    mode.add_argument(
        "--apply",
        action="store_true",
        help="Post reminder comments to GitHub PRs",
    )
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON summary to stdout")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)

    if not VALID_REPO_RE.fullmatch(args.repo):
        parser.error(f"--repo must be in owner/name format, got {args.repo!r}")
    if args.green_hours <= 0:
        parser.error("--green-hours must be > 0")
    if args.stale_hours <= 0:
        parser.error("--stale-hours must be > 0")
    if args.renudge_hours < 0:
        parser.error("--renudge-hours must be >= 0")
    if args.max_comments < 0:
        parser.error("--max-comments must be >= 0")

    token = _resolve_github_token()
    if not token:
        print(
            "Missing GitHub token: set GITHUB_TOKEN / GH_TOKEN or authenticate with `gh auth login`.",
            file=sys.stderr,
        )
        return 1

    try:
        summary, exit_code = execute_nudge_run(
            repo=args.repo,
            token=token,
            green_hours=args.green_hours,
            stale_hours=args.stale_hours,
            renudge_hours=args.renudge_hours,
            max_comments=args.max_comments,
            apply=bool(args.apply),
        )
    except (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError, RuntimeError) as exc:
        print(f"Draft PR nudge failed ({type(exc).__name__}): {exc}", file=sys.stderr)
        return 1

    if args.json:
        print(json.dumps(summary, ensure_ascii=False, indent=2))
    else:
        _print_human_summary(summary)
    return exit_code


if __name__ == "__main__":
    raise SystemExit(main())
