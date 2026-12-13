#!/usr/bin/env python3
"""Reconcile Project #1 cards against the repository. Read-only by construction.

Discussion #1463 stage 2 asked for a fail-closed diff list rather than automatic
write-back, so this module issues GraphQL queries and GET requests only and exposes no
mutation path: `recommended_action` is advice for a human reviewer. "Suggest the next
check only. Never authorize a merge." also means never authorize a card move.

    python3 scripts/board_repo_reconcile.py --dry-run          # anomalies only
    python3 scripts/board_repo_reconcile.py --all --json /tmp/cards.json
"""
from __future__ import annotations

import argparse
from collections import Counter
import json
import re
import subprocess
import sys
from typing import Any, Callable

from repo_rsi_digest import (
    API_BASE,
    DEFAULT_REPO,
    DEPT_LABELS,
    LABEL_LEGAL_REVIEW,
    TRACK_CROSS,
    TRACK_LABELS,
    TRACK_LEAN,
    TRACK_LEGAL,
    _gh_request,
    _resolve_github_token,
)

BOARD_NUMBER = 1
STATUS_TODO = "Todo / 待认领"
STATUS_PROGRESS = "In Progress / 进行中"
STATUS_DONE = "Done / 已完成"
STATUS_LEGAL = "Legal Review / 待法学复核"

CARD_TYPE = {"Issue": "ISSUE", "DraftIssue": "DRAFT_ISSUE", "PullRequest": "PULL_REQUEST"}
ACTIONS = ("suggest_done", "manual_review", "no_action")
AXIS_PREFIXES = ("dept:", "track:")
UNKNOWN_COMMIT = ("not_resolved", "not_fetched", "absent_locally", "no", "no_sha", "mixed")

# Board cards cite issues and pull requests from the repository's shared numbering
# sequence; 1 and a stray "#12" in prose are treated as text, not as a citable work item.
MIN_REF_NUMBER = 2
_TITLE_PR_RE = re.compile(r"^\[PR #(\d+)\]")
_REF_RE = re.compile(r"(?:lean-cn-law/lean-cn-law/(?:pull|issues)/|#)(\d{2,5})")

# Keys are live Project #1 option texts. The board writes 宪法及宪法相关法 where
# sync_registry.MAPPING_DEPARTMENTS writes 宪法与宪法相关法, so this is not that table.
_DEPT_CN = {
    "宪法及宪法相关法": "dept:constitutional",
    "民法商法": "dept:civil-commercial",
    "行政法": "dept:administrative",
    "经济法": "dept:economic",
    "社会法": "dept:social",
    "生态环境法": "dept:ecological",
    "刑法": "dept:criminal",
    "诉讼与非诉讼程序法": "dept:procedural",
}
_SKILL_CN = {
    "Lean Engineering": TRACK_LEAN,
    "Legal Review": TRACK_LEGAL,
    "Cross-Disciplinary": TRACK_CROSS,
}

# A renamed repository label must not silently read as "the card and the repository agree".
_DRIFT = (set(_DEPT_CN.values()) - set(DEPT_LABELS)) | (set(_SKILL_CN.values()) - set(TRACK_LABELS))
if _DRIFT:
    raise ValueError(f"department/track tables drifted from repo_rsi_digest: {sorted(_DRIFT)}")

_QUERY = """query($owner:String!, $board:Int!, $cursor:String) {
  organization(login: $owner) {
    projectV2(number: $board) {
      items(first: 100, after: $cursor) {
        totalCount
        pageInfo { hasNextPage endCursor }
        nodes {
          fullDatabaseId
          isArchived
          updatedAt
          status: fieldValueByName(name: "Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
          department: fieldValueByName(name: "Department") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
          skillTrack: fieldValueByName(name: "Skill Track") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
          boardLabels: fieldValueByName(name: "Labels") { ... on ProjectV2ItemFieldLabelValue {
            labels(first: 20) { nodes { name } }
          } }
          linkedPullRequests: fieldValueByName(name: "Linked pull requests") { ... on ProjectV2ItemFieldPullRequestValue {
            pullRequests(first: 20) { nodes { url number } }
          } }
          content {
            __typename
            ... on Issue { number title body state labels(first: 20) { nodes { name } } }
            ... on DraftIssue { title body }
            ... on PullRequest { number title state isDraft merged headRefOid
              mergeCommit { oid } labels(first: 20) { nodes { name } } }
          }
        }
      }
    }
  }
}"""


def _label_names(raw: Any) -> list[str]:
    """Read label names from either the REST list or the GraphQL `{ nodes: [...] }` shape."""
    if isinstance(raw, dict):
        raw = raw.get("nodes")
    return [str(x["name"]) for x in raw or [] if isinstance(x, dict) and x.get("name")]


def _names(node: dict[str, Any], key: str) -> list[str]:
    """Read one aliased board field, tolerating an unset or unsupported selection."""
    value = node.get(key) or {}
    if key == "boardLabels":
        return _label_names(value.get("labels"))
    if key == "linkedPullRequests":
        return [str(x["number"]) for x in (value.get("pullRequests") or {}).get("nodes") or [] if x.get("number")]
    name = value.get("name")
    return [str(name)] if name else []


def _one(node: dict[str, Any], key: str) -> str | None:
    values = _names(node, key)
    return values[0] if values else None


def parse_refs(title: str, body: str, *, pr_number: int | None = None) -> dict[str, Any]:
    """Collect cited pull requests and flag every ambiguity so a card cannot pass by accident."""
    text = f"{title or ''}\n{body or ''}"
    found = {int(x) for x in _REF_RE.findall(text) if int(x) >= MIN_REF_NUMBER}
    if pr_number is not None:
        found.add(pr_number)
    prefix = _TITLE_PR_RE.match(title or "")
    declared = int(prefix.group(1)) if prefix else pr_number
    issues: list[str] = []
    if len(found) > 1:
        issues.append("multi_pr")
    if declared is None:
        issues.append("prefix_absent" if found else "no_pr_reference")
    elif found and declared not in found:
        issues.append("prefix_conflicts_with_body")
    return {"declared": declared, "refs": sorted(found), "issues": issues}


def fetch_board(token: str, *, owner: str = DEFAULT_REPO.split("/")[0],
                board: int = BOARD_NUMBER) -> list[dict[str, Any]]:
    """Page through every visible card, and refuse to reconcile a partial read."""
    nodes, seen, page, items = [], set(), None, {}
    while True:
        result, _ = _gh_request("POST", f"{API_BASE}/graphql", token,
                                {"query": _QUERY, "variables": {"owner": owner, "board": board, "cursor": page}})
        items = ((result.get("data") or {}).get("organization") or {}).get("projectV2", {}).get("items") or {}
        chunk = items.get("nodes")
        if result.get("errors") or chunk is None:
            raise ValueError("incomplete GraphQL response")
        nodes.extend(chunk)
        info = items.get("pageInfo") or {}
        if not info.get("hasNextPage"):
            break
        page = info.get("endCursor")
        if not page or page in seen:
            raise ValueError("invalid pagination")
        seen.add(page)
    ids = [node.get("fullDatabaseId") for node in nodes]
    if len(set(ids)) != len(ids) or len(nodes) != items.get("totalCount"):
        raise ValueError("queue changed during scan")
    for node in nodes:
        if not node.get("fullDatabaseId") or (node.get("content") or {}).get("__typename") not in CARD_TYPE:
            raise ValueError("inaccessible card")
    return [node for node in nodes if not node.get("isArchived")]


def _pull_state(number: int, data: dict[str, Any]) -> dict[str, Any]:
    """Normalize a REST pull request or the GraphQL `content` of a pull-request card."""
    return {
        "number": number, "resolved": True, "pull_request": True, "merged": bool(data.get("merged")),
        "state": str(data.get("state") or ""), "draft": bool(data.get("draft") or data.get("isDraft")),
        "head_sha": str((data.get("head") or {}).get("sha") or data.get("headRefOid") or ""),
        "merge_sha": str(data.get("merge_commit_sha") or (data.get("mergeCommit") or {}).get("oid") or ""),
        "labels": _label_names(data.get("labels")),
    }


def _unreadable(number: int) -> dict[str, Any]:
    return {"number": number, "resolved": False, "pull_request": True, "merged": False, "state": "",
            "draft": False, "head_sha": "", "merge_sha": "", "labels": []}


def _not_a_pull_request(number: int) -> dict[str, Any]:
    """`pulls/{n}` answers 404 for an issue, and issues and pull requests share one sequence."""
    return {"number": number, "resolved": True, "pull_request": False, "merged": False, "state": "",
            "draft": False, "head_sha": "", "merge_sha": "", "labels": []}


_STATUS_RE = re.compile(r"failed \((\d{3})\)")


def _status_of(exc: BaseException) -> int:
    found = _STATUS_RE.search(str(exc))
    return int(found.group(1)) if found else 0


def fetch_pulls(numbers: list[int], token: str) -> dict[int, dict[str, Any]]:
    """GET each cited number once; a read failure stays fail-closed instead of becoming a verdict."""
    out: dict[int, dict[str, Any]] = {}
    for number in sorted(set(numbers)):
        try:
            data, _ = _gh_request("GET", f"{API_BASE}/repos/{DEFAULT_REPO}/pulls/{number}", token)
        except RuntimeError as exc:
            out[number] = _not_a_pull_request(number) if _status_of(exc) == 404 else _unreadable(number)
            continue
        out[number] = _pull_state(number, data) if isinstance(data, dict) and data.get("number") \
            else _unreadable(number)
    return out


def _git(repo_dir: str, *args: str) -> str:
    done = subprocess.run(["git", "-C", repo_dir, *args], capture_output=True, text=True)
    return done.stdout.strip() if done.returncode == 0 else ""


BASE_CANDIDATES = ("upstream/main", "origin/main", "main")


def resolve_base(repo_dir: str, requested: str = "auto") -> tuple[str, str]:
    """Pick the ref the landed check runs against, and never reconcile against a missing one."""
    for name in BASE_CANDIDATES if requested == "auto" else (requested,):
        sha = _git(repo_dir, "rev-parse", "--verify", "--quiet", f"{name}^{{commit}}")
        if sha:
            return name, sha
    raise ValueError(f"no base ref among {BASE_CANDIDATES if requested == 'auto' else [requested]}; fetch first")


def ancestry_checker(base_ref: str, repo_dir: str = ".") -> Callable[[str], str]:
    """Classify a commit against `base_ref`, keeping "unknown to this clone" apart from "absent"."""
    cache: dict[str, str] = {}

    def check(sha: str) -> str:
        if not sha:
            return "no_sha"
        if sha not in cache:
            known = subprocess.run(["git", "-C", repo_dir, "cat-file", "-e", f"{sha}^{{commit}}"],
                                   capture_output=True).returncode == 0
            if not known:
                cache[sha] = "absent_locally"
            else:
                rc = subprocess.run(["git", "-C", repo_dir, "merge-base", "--is-ancestor", sha, base_ref],
                                    capture_output=True).returncode
                cache[sha] = "yes" if rc == 0 else "no"
        return cache[sha]

    return check


def _verdict(pr: dict[str, Any], check: Callable[[str], str]) -> tuple[str, str]:
    """Return (landed?, which commit proves it). A squash merge leaves only the merge commit."""
    if not pr.get("resolved"):
        return "not_resolved", ""
    if not pr.get("pull_request", True):
        return "not_a_pull", ""
    if not pr["merged"]:
        return "not_merged", ""
    proofs = (("head", pr.get("head_sha") or ""), ("merge_commit", pr.get("merge_sha") or ""))
    for proof, sha in proofs:
        if sha and check(sha) == "yes":
            return "yes", proof
    seen = [check(sha) for _, sha in proofs if sha]
    if not seen:
        return "no_sha", ""
    for unknown in ("absent_locally", "no"):
        if unknown in seen:
            return unknown, ""
    return seen[0], ""


def _agreement(card_value: str | None, labels: list[str], table: dict[str, str], prefix: str) -> str:
    """Compare one board single-select against the repository labels on the same axis."""
    present = {lbl for lbl in labels if lbl.startswith(prefix)}
    if not card_value or not present:
        return "uncomparable"
    expected = table.get(card_value)
    if expected is None:
        return "no_counterpart"  # a board option the repository has no label for, e.g. Domain Lead
    return "agree" if expected in present else "conflict"


def _axis_fields(node: dict[str, Any], repo_labels: list[str]) -> dict[str, Any]:
    """Board single-selects against the repository labels on the same axis, with the mismatch quoted.

    `repo_labels` is only ever labels read from GitHub; a card with no repository-side label on an
    axis is `uncomparable` rather than silently agreeing with itself.
    """
    out: dict[str, Any] = {"axis_conflicts": []}
    for axis, field, table, prefix in (("department", "department", _DEPT_CN, "dept:"),
                                       ("skill_track", "skillTrack", _SKILL_CN, "track:")):
        value = _one(node, field)
        out[f"{axis}_field"] = value
        out[f"{axis}_agrees"] = _agreement(value, repo_labels, table, prefix)
        if out[f"{axis}_agrees"] == "conflict":
            on_repo = ",".join(sorted(lbl for lbl in repo_labels if lbl.startswith(prefix)))
            out["axis_conflicts"].append(f"{axis}: card {value} vs repository {on_repo}")
    return out


def reconcile(nodes: list[dict[str, Any]], pulls: dict[int, dict[str, Any]],
              check: Callable[[str], str]) -> list[dict[str, Any]]:
    """Build one fail-closed row per card. Pure: no network, no git, no writes."""
    state = dict(pulls)
    views: list[dict[str, Any]] = []
    for node in nodes:
        content = node["content"]
        card_type = CARD_TYPE[content["__typename"]]
        number = content.get("number")
        own = int(number) if number and card_type != "DRAFT_ISSUE" else None
        if card_type == "PULL_REQUEST" and own is not None:
            state.setdefault(own, _pull_state(own, content))
        refs = parse_refs(str(content.get("title") or ""), str(content.get("body") or ""),
                          pr_number=own if card_type == "PULL_REQUEST" else None)
        linked = {int(x) for x in _names(node, "linkedPullRequests") if int(x) >= MIN_REF_NUMBER}
        cited = set(refs["refs"]) | linked
        if card_type == "ISSUE" and own is not None:
            cited.discard(own)  # a card citing its own issue number is not citing a pull request
        views.append({"node": node, "card_type": card_type, "own": own, "refs": refs,
                      "cited": sorted(cited)})

    # A batch merge (see #1737) gives dozens of pull requests the same merge commit, so a
    # shared value is flagged rather than quoted as proof that this card landed.
    merge_users: Counter[str] = Counter(
        pr["merge_sha"] for pr in state.values() if pr.get("merge_sha"))

    rows: list[dict[str, Any]] = []
    for view in views:
        node, content = view["node"], view["node"]["content"]
        card_type, own, refs = view["card_type"], view["own"], view["refs"]
        status = _one(node, "status")
        title = str(content.get("title") or "")
        verdicts = {number: (_verdict(state[number], check) if number in state else ("not_fetched", ""))
                    for number in view["cited"]}
        issues_cited = [number for number, (verdict, _) in verdicts.items() if verdict == "not_a_pull"]
        candidates = [number for number in view["cited"] if number not in issues_cited]
        # A native pull-request card is always about its own pull request; otherwise the card's
        # own `[PR #N]` declaration is the claim under test, and a card that declares nothing is
        # only resolved when exactly one pull request is cited.
        declared = refs["declared"]
        if card_type == "PULL_REQUEST" and own is not None:
            target = own
        elif declared in candidates:
            target = declared
        else:
            target = candidates[0] if len(candidates) == 1 else None
        pr = state.get(target) if target is not None else None
        from_pull = bool(pr and pr.get("pull_request") and pr.get("resolved"))
        # The axis counterpart is always a repository label: the resolved pull request first, because
        # that is where the triage bot writes dept:/track:, then the card's own issue or pull-request
        # labels. A DraftIssue fetches no labels and the board Labels field is deliberately excluded
        # (it is reported as `mirrored_labels`), so no card can ever agree with itself.
        own_labels = _label_names(content.get("labels")) if content["__typename"] in ("Issue", "PullRequest") else []
        repo_labels = (list(pr.get("labels") or []) if from_pull else []) or own_labels  # type: ignore[union-attr]
        board_labels = [str(x) for x in _names(node, "boardLabels")]
        all_landed = bool(candidates) and {verdicts[n][0] for n in candidates} == {"yes"}

        if not candidates:
            in_main, proof = "no_pr_reference", ""
        elif target is not None:
            in_main, proof = verdicts[target]
        elif all_landed:
            in_main, proof = "yes", "all_citations"
        else:
            in_main, proof = "mixed", ""
        landed = in_main == "yes"

        holds: list[str] = []
        if status == STATUS_LEGAL:
            holds.append("card_status_legal_review")
        if LABEL_LEGAL_REVIEW in repo_labels:
            holds.append("label_needs_legal_review")

        why: list[str] = []
        if "prefix_conflicts_with_body" in refs["issues"]:
            why.append("prefix_conflicts_with_body")
        if declared in issues_cited:
            # The card claims a number that resolves to an issue, so whatever else was checked below
            # is not the claim under test. Never let the substitute pass it.
            why.append("claimed_number_is_no_pull_request")
        if in_main == "not_resolved":
            why.append("pr_not_resolved")
        elif in_main == "not_fetched":
            why.append("pr_not_fetched")
        elif in_main == "absent_locally":
            why.append("commit_absent_locally")
        elif in_main == "no_sha":
            why.append("commit_missing")
        elif in_main == "no":
            why.append("commit_not_on_main")
        elif in_main == "mixed":
            why.append("multi_pr_unproven")
        if len(candidates) > 1 and status == STATUS_DONE and not all_landed and "multi_pr_unproven" not in why:
            why.append("multi_pr_unproven")  # the card claims completion while a sibling citation is open
        if card_type == "ISSUE" and status == STATUS_DONE and str(content.get("state") or "") != "closed":
            why.append("issue_still_open")
        if status == STATUS_DONE and not landed:
            why.append("done_without_landed_commit")
        elif status == STATUS_TODO and landed:
            why.append("todo_though_merged")

        # A legal hold blocks a Done suggestion, never a human's look at a broken citation.
        if why:
            action = "manual_review"
        elif status == STATUS_PROGRESS and landed:
            action = "no_action" if holds else "suggest_done"
        else:
            action = "no_action"

        rows.append({
            "item_id": str(node["fullDatabaseId"]),
            "card_type": card_type,
            "status": status,
            "title": title,
            "referenced_prs": candidates,
            "issue_citations": issues_cited,
            "citation_verdicts": {str(num): verdict for num, (verdict, _) in verdicts.items() if verdict != "yes"},
            "declared_pr": target,
            "claimed_pr": refs["declared"],
            "ref_issues": refs["issues"],
            "reviewed_commit_sha": ((pr or {}).get("head_sha") or "") if target is not None else "",
            "merge_commit_sha": (pr or {}).get("merge_sha") or "",
            "proof_verdicts": {label: check(sha) for label, sha in
                               (("head", (pr or {}).get("head_sha") or ""),
                                ("merge_commit", (pr or {}).get("merge_sha") or "")) if sha} if pr else {},
            "batch_merge": merge_users.get((pr or {}).get("merge_sha") or "", 0) > 1,
            "merged_in_main": in_main,
            "landed_proof": proof,
            "legal_review_open": bool(holds),
            "hold_reason": holds,
            "mirrored_labels": [lbl for lbl in board_labels if lbl.startswith(AXIS_PREFIXES)],
            **_axis_fields(node, repo_labels),
            "why": why,
            "recommended_action": action,
        })
    return rows


def report(rows: list[dict[str, Any]], *, show_all: bool = False, base_anchor: str = "") -> str:
    actions = Counter(row["recommended_action"] for row in rows)
    cards = Counter(row["card_type"] for row in rows)
    unprovable = sum(1 for row in rows if row["merged_in_main"] in UNKNOWN_COMMIT)
    prefixes = Counter(code for row in rows for code in row["ref_issues"])
    proofs = Counter(row["landed_proof"] or "none" for row in rows if row["merged_in_main"] == "yes")
    held = sum(1 for row in rows if row["legal_review_open"])
    mirrored = sum(1 for row in rows if row["mirrored_labels"])
    lines = [
        f"ancestry base: {base_anchor or 'not resolved'}",
        f"cards reconciled: {len(rows)} ({', '.join(f'{k} {v}' for k, v in sorted(cards.items()))})",
        f"actions: {', '.join(f'{k}={actions.get(k, 0)}' for k in ACTIONS)}",
        f"landed proofs: {', '.join(f'{k}={v}' for k, v in sorted(proofs.items())) or 'none'}",
        f"legal holds: {held} | commits this tool could not prove: {unprovable}",
        f"ref citations: prefix_absent={prefixes.get('prefix_absent', 0)}"
        f" no_pr_reference={prefixes.get('no_pr_reference', 0)}"
        f" multi_pr={prefixes.get('multi_pr', 0)}"
        f" prefix_conflicts_with_body={prefixes.get('prefix_conflicts_with_body', 0)}",
        f"cards mirroring a dept:/track: label on the board itself: {mirrored}",
    ]
    for axis, key in (("Department", "department_agrees"), ("Skill Track", "skill_track_agrees")):
        counts = Counter(row[key] for row in rows)
        lines.append(f"{axis}: agree={counts.get('agree', 0)} conflict={counts.get('conflict', 0)}"
                     f" no_counterpart={counts.get('no_counterpart', 0)}"
                     f" uncomparable={counts.get('uncomparable', 0)}")
    shown = rows if show_all else [row for row in rows
                                   if row["recommended_action"] != "no_action" or row["axis_conflicts"]
                                   or row["legal_review_open"]]
    lines.append(f"listed cards: {len(shown)}"
                 + ("" if show_all else " (anomalies, legal holds and axis conflicts;"
                    " pass --all for the full replay)"))
    for row in shown:
        pr = f"#{row['declared_pr']}" if row["declared_pr"] else "-"
        marks = f"main={row['merged_in_main']}"
        if row["landed_proof"]:
            marks += f" via {row['landed_proof']}"
        if row["issue_citations"]:
            marks += " | cites issues " + ",".join(f"#{n}" for n in row["issue_citations"])
        axis = " | " + "; ".join(row["axis_conflicts"]) if row["axis_conflicts"] else ""
        lines.append(f"  [{row['recommended_action']}] {row['card_type']} {pr} {row['status'] or '-'}"
                     f" | {marks} | {','.join(row['why']) or '-'}{axis}"
                     f" | {(row['title'] or '')[:48]}"
                     + (" | batch-merge" if row["batch_merge"] else "")
                     + (f" | holds={','.join(row['hold_reason'])}" if row["hold_reason"] else ""))
    return "\n".join(lines)


def wanted_pulls(nodes: list[dict[str, Any]]) -> list[int]:
    """Every pull request the board cites, for the read-only REST pass."""
    numbers: set[int] = set()
    for node in nodes:
        content = node["content"]
        number = content.get("number")
        if content["__typename"] == "PullRequest" and number:
            numbers.add(int(number))
        numbers |= {int(x) for x in _REF_RE.findall(
            f"{content.get('title') or ''}\n{content.get('body') or ''}") if int(x) >= MIN_REF_NUMBER}
        numbers |= {int(x) for x in _names(node, "linkedPullRequests")}
    return sorted(numbers)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("--dry-run", action="store_true",
                        help="accepted for parity with the triage CLI; this tool never writes either way")
    parser.add_argument("--base", default="auto",
                        help="'auto', or the git ref the landed check runs against")
    parser.add_argument("--repo-dir", default=".", help="repository used for ancestry lookups")
    parser.add_argument("--json", dest="json_out", help="write the full row set to this local path")
    parser.add_argument("--all", action="store_true", help="list every card, not only anomalies")
    parser.add_argument("--limit", type=int, default=0, help="resolve at most N cited pull requests")
    args = parser.parse_args(argv)

    token = _resolve_github_token()
    if not token:
        print("No GitHub token available; board #1 is not readable anonymously.", file=sys.stderr)
        return 2
    try:
        base, base_sha = resolve_base(args.repo_dir, args.base)
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    anchor = f"{base} @ {base_sha[:8]} ({_git(args.repo_dir, 'log', '-1', '--format=%cI', base)})"
    newer = _git(args.repo_dir, "rev-list", "--count", f"{base}..HEAD")
    if newer not in ("", "0"):
        anchor += (f"; {newer} local commits are already newer than this anchor, so a"
                   f" not-landed verdict may only mean the anchor is stale (fetch, or pass --base)")

    try:
        nodes = fetch_board(token)
    except (RuntimeError, ValueError) as exc:
        print(f"Board read failed: {exc}", file=sys.stderr)
        return 2

    numbers = wanted_pulls(nodes)
    pulls = fetch_pulls(numbers[:args.limit] if args.limit else numbers, token)
    rows = reconcile(nodes, pulls, ancestry_checker(base, args.repo_dir))
    print(report(rows, show_all=args.all, base_anchor=anchor))
    if args.json_out:
        with open(args.json_out, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(rows, handle, ensure_ascii=False, indent=1)
        print(f"wrote {len(rows)} rows to {args.json_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
