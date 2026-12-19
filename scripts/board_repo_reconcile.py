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
from http.client import HTTPException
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
UNKNOWN_COMMIT = ("not_resolved", "not_fetched", "absent_locally", "no", "no_sha", "mixed",
                  "external_reference")
# `repo_rsi_digest._gh_request` only converts HTTPError and URLError into RuntimeError, so a socket
# timeout or a truncated body raised while the response is being read arrives as something else.
# Every one of those has to become an unreadable row rather than abort the reconciliation.
TRANSPORT_ERRORS = (RuntimeError, OSError, HTTPException, json.JSONDecodeError)

# Board cards cite issues and pull requests from the repository's shared numbering
# sequence. A bare single-digit `#N` in prose stays text, and `#1` is below the floor
# everywhere; a reference that names its repository — a work-item URL, an
# `owner/repo/pull/N` (or `repo/pull/N`) path, or `repo#N` shorthand — shares the URL's
# one-digit range.
MIN_REF_NUMBER = 2
_TITLE_PR_RE = re.compile(r"^\[PR #(\d+)\]")
# Bare `#N` in prose needs two digits so a stray `#7` stays text.
_REF_RE = re.compile(r"#(\d{2,10})(?!\d)")
# Consume the whole URL before scanning prose: neither fragments nor paths on other hosts are PRs.
# Stop before Markdown containers, emphasis (`*`, `~~`), and line-break backslashes so formatted URLs stay readable.
_URL_RE = re.compile(
    r'(?:https?://|(?<![A-Za-z0-9./-])(?<![A-Za-z0-9]_)(?:www\.)?github\.com/)'
    r'(?:(?!~~)[^\s()\[\]{}<>"|*\\，。；：、！？（）【】「」《》“”‘’〔〕—…\x60,;!])+',
    re.I,
)
_GH_URL_RE = re.compile(
    r"(?:https?://)?(?:www\.)?github\.com/([\w.-]+)/([\w.-]+)(?:/(?:pull|issues)/|#)(\d{1,10})"
    r"(?:[/?#](?:[A-Za-z0-9.:/?&=%+@-]|_(?![_#]))*(?:#[A-Za-z0-9._:/?&=%+@-]*)?"
    r"|(?![A-Za-z0-9-]|_+[A-Za-z0-9]))",
    re.I,
)
_SELF = "/".join(x.lower() for x in DEFAULT_REPO.split("/", 1))
_ORG_OWNER = _SELF.split("/")[0]
# GitHub also renders a work item in another repository as `owner/repo#123`, or `repo#123` when the
# owner is the current organization; without the `github.com/` host, an `owner/repo/pull/123` (or
# `/issues/123`) path names a repository the same way. None of these forms contains a URL, so the
# bare `#123` branch in `_REF_RE` would read the number as a citation of *this* repository and
# prove landing from the wrong object. An ASCII boundary also recognizes an owner immediately after
# Chinese prose or Markdown emphasis. Naming a repository lifts the bare-`#N` two-digit floor, so a
# one-digit number resolves here just as it does in a full work-item URL.
_XREF_RE = re.compile(
    r"(?<![A-Za-z0-9./#-])(?<![A-Za-z0-9]_)"
    r"(?:(?P<owner>[A-Za-z0-9][A-Za-z0-9._-]{0,38})/(?P<owned_repo>[A-Za-z0-9_.-]{1,100})"
    r"|(?P<repo>[A-Za-z0-9.-][A-Za-z0-9_.-]{0,99}))"
    r"(?:#|/(?:pull|issues)/)(?P<num>\d{1,10})(?!\d)",
    re.I,
)
_XREF_NOT_A_REPO = {"pr", "prs", "pull", "pulls", "issue", "issues", "fix", "fixes", "fixed", "close",
                    "closes", "closed", "see", "ref", "refs", "todo", "vs", "e.g", "i.e", "etc"}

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
            labels(first: 20) { totalCount nodes { name } }
          } }
          linkedPullRequests: fieldValueByName(name: "Linked pull requests") { ... on ProjectV2ItemFieldPullRequestValue {
            pullRequests(first: 20) { totalCount nodes { url number } }
          } }
          content {
            __typename
            ... on Issue { number title body state labels(first: 20) { totalCount nodes { name } }
              repository { owner { login } name } }
            ... on DraftIssue { title body }
            ... on PullRequest { number title state isDraft merged headRefOid
              mergeCommit { oid } labels(first: 20) { totalCount nodes { name } }
              repository { owner { login } name } }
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
    if not isinstance(raw, list):
        return []
    return [x["name"] for x in raw if isinstance(x, dict)
            and isinstance(x.get("name"), str) and x["name"].strip()]


def _truncated(raw: Any, *, linked: bool = False) -> bool:
    """Every counted entry must identify a distinct label or linked pull request."""
    if not isinstance(raw, dict):
        return True
    total = raw.get("totalCount")
    nodes = raw.get("nodes")
    if type(total) is not int or not isinstance(nodes, list) or total != len(nodes):
        return True
    if linked:
        return len({(number, slug.lower()) for number, slug in _linked_entries(raw) if slug}) != total
    return len(set(_label_names(nodes))) != total


_SELECT_FIELDS = ("status", "department", "skillTrack")
_CONNECTION_FIELDS = (
    ("boardLabels", "labels", False, "board_labels_truncated"),
    ("linkedPullRequests", "pullRequests", True, "linked_prs_truncated"),
)


def _outer_select_invalid(node: dict[str, Any], key: str) -> bool:
    """True when a queried single-select field is absent or carries a non-schema value."""
    if key not in node:
        return True
    value = node[key]
    if value is None:
        return False
    if not isinstance(value, dict):
        return True
    name = value.get("name")
    return name is not None and not isinstance(name, str)


def _outer_connection_invalid(node: dict[str, Any], key: str, conn_key: str, *, linked: bool = False) -> bool:
    """True unless a queried connection field is legitimately unset (`null`) or complete."""
    if key not in node:
        return True
    value = node[key]
    if value is None:
        return False
    if not isinstance(value, dict):
        return True
    return _truncated(value.get(conn_key), linked=linked)


def _outer_field_shape_valid(node: dict[str, Any]) -> bool:
    """Validate outer GraphQL selections: accept legitimate `null` unset values, reject missing/wrong types."""
    if any(_outer_select_invalid(node, key) for key in _SELECT_FIELDS):
        return False
    for key, _conn_key, _linked, _reason in _CONNECTION_FIELDS:
        if key not in node:
            return False
        value = node[key]
        if value is not None and not isinstance(value, dict):
            return False
    return True


def _norm_state(value: Any) -> str:
    """Upper-case a state so GraphQL's `OPEN`/`CLOSED`/`MERGED` and REST's lowercase agree."""
    return str(value or "").strip().upper()


def _repo_slug(raw: Any) -> str:
    """Read an `owner/name` out of a GraphQL `repository` object, or say it is unknown."""
    if not isinstance(raw, dict):
        return ""
    owner_obj = raw.get("owner")
    owner = owner_obj.get("login") if isinstance(owner_obj, dict) else ""
    name = raw.get("name")
    return f"{owner}/{name}" if isinstance(owner, str) and isinstance(name, str) and owner and name else ""


def _repo_of_url(url: Any, number: int) -> str:
    """Only a canonical linked PR URL can establish the repository for this number."""
    found = re.fullmatch(r"https://github\.com/([\w.-]+)/([\w.-]+)/pull/(\d+)/?", str(url or ""), re.I)
    if found and found.group(3) == str(number):
        return f"{found.group(1)}/{found.group(2)}"
    return ""


def _foreign(slug: str) -> bool:
    """True when a repository slug is known not to be the repository being audited."""
    return bool(slug) and slug.lower() != _SELF


def _sibling(entry: str) -> bool:
    """True for a repository inside the same organization, which still is not where this board lands."""
    return entry.lower().startswith(_ORG_OWNER + "/")


def _mask(text: str, spans: list[tuple[int, int]]) -> str:
    """Blank claimed spans so a cross-repository number cannot also be read as a citation of ours."""
    chars = list(text)
    for start, end in spans:
        for i in range(start, end):
            chars[i] = " "
    return "".join(chars)


def _names(node: dict[str, Any], key: str) -> list[str]:
    """Read one aliased board field, tolerating an unset or unsupported selection."""
    value = node.get(key)
    if not isinstance(value, dict):
        return []
    if key == "boardLabels":
        return _label_names(value.get("labels"))
    if key == "linkedPullRequests":
        return [str(number) for number, _url in _linked(node)]
    name = value.get("name")
    return [name] if isinstance(name, str) and name.strip() else []


def _linked(node: dict[str, Any]) -> list[tuple[int, str]]:
    """The board's Linked pull requests field as `(number, repository slug)` pairs.

    The URL is the only evidence of which repository a linked number lives in, and the shared
    numbering sequence makes a same-number hit in this repository look like proof of landing.
    """
    field = node.get("linkedPullRequests")
    return _linked_entries(field.get("pullRequests")) if isinstance(field, dict) else []


def _linked_entries(raw: Any) -> list[tuple[int, str]]:
    if not isinstance(raw, dict) or not isinstance(raw.get("nodes"), list):
        return []
    return [(item["number"], _repo_of_url(item.get("url"), item["number"])) for item in raw["nodes"]
            if isinstance(item, dict) and type(item.get("number")) is int and item["number"] > 0]


def _one(node: dict[str, Any], key: str) -> str | None:
    values = _names(node, key)
    return values[0] if values else None


def parse_refs(title: str, body: str, *, pr_number: int | None = None) -> dict[str, Any]:
    """Collect cited pull requests and flag every ambiguity so a card cannot pass by accident."""
    text = f"{title or ''}\n{body or ''}"
    # A citation that names another repository — as a work-item URL or as `repo#N` shorthand — is
    # never resolved here: numbering is per repository, so this repository's same-number PR is a
    # different object. Shorthand is claimed first, before the bare `#N` branch can steal the number.
    external, claimed, found = set(), [], set()
    urls = []
    for url in _URL_RE.finditer(text):
        m = _GH_URL_RE.match(url.group())
        # Chinese text can start immediately after a PR number, but can also be part of
        # another site's path. Preserve trailing prose only after a recognized work item.
        urls.append((url.start(), url.start() + m.end()) if m else url.span())
        if m and int(m.group(3)) >= MIN_REF_NUMBER:
            slug = f"{m.group(1)}/{m.group(2)}".lower()
            if _foreign(slug):
                external.add(f"{slug}#{m.group(3)}")
            else:
                found.add(int(m.group(3)))
    text = _mask(text, urls)
    for m in _XREF_RE.finditer(text):
        number = int(m.group("num"))
        repo = (m.group("owned_repo") or m.group("repo") or "").lower()
        if (number < MIN_REF_NUMBER or not repo.strip(".-")
                or (not m.group("owner") and repo in _XREF_NOT_A_REPO)
                or (m.group("owner") in (None, "scripts", "docs") and repo.endswith((".md", ".py")))):
            continue
        owner = (m.group("owner") or _ORG_OWNER).lower()
        claimed.append(m.span())
        if f"{owner}/{repo}" == _SELF:
            found.add(number)
        else:
            external.add(f"{owner}/{repo}#{number}")
    found.update(int(x) for x in _REF_RE.findall(_mask(text, claimed)) if int(x) >= MIN_REF_NUMBER)
    if pr_number is not None:
        found.add(pr_number)
    prefix = _TITLE_PR_RE.match(title or "")
    declared = int(prefix.group(1)) if prefix else pr_number
    issues: list[str] = []
    if len(found) > 1:
        issues.append("multi_pr")
    if declared is None:
        issues.append("prefix_absent" if found or external else "no_pr_reference")
    elif found and declared not in found:
        issues.append("prefix_conflicts_with_body")
    return {"declared": declared, "refs": sorted(found), "issues": issues, "external": sorted(external)}


def fetch_board(token: str, *, owner: str = DEFAULT_REPO.split("/")[0],
                board: int = BOARD_NUMBER) -> list[dict[str, Any]]:
    """Page through every visible card, and refuse to reconcile a partial read."""
    nodes, seen, page, total = [], set(), None, None
    while True:
        result, _ = _gh_request("POST", f"{API_BASE}/graphql", token,
                                {"query": _QUERY, "variables": {"owner": owner, "board": board, "cursor": page}})
        items = result
        for key in ("data", "organization", "projectV2", "items"):
            if not isinstance(items, dict) or not isinstance(items.get(key), dict):
                raise ValueError("incomplete GraphQL response")
            items = items[key]
        chunk, info, count = items.get("nodes"), items.get("pageInfo"), items.get("totalCount")
        if (result.get("errors") or not isinstance(chunk, list) or type(count) is not int
                or not isinstance(info, dict) or not isinstance(info.get("hasNextPage"), bool)):
            raise ValueError("incomplete GraphQL response")
        if total is not None and count != total:
            raise ValueError("queue changed during scan")
        total = count
        nodes.extend(chunk)
        if not info["hasNextPage"]:
            break
        page = info.get("endCursor")
        if not isinstance(page, str) or not page or page in seen:
            raise ValueError("invalid pagination")
        seen.add(page)
    for node in nodes:
        if not isinstance(node, dict):
            raise ValueError("inaccessible card")
        fid = node.get("fullDatabaseId")
        content = node.get("content")
        if (not isinstance(fid, (str, int)) or isinstance(fid, bool) or not str(fid).strip()
                or not isinstance(node.get("isArchived"), bool)
                or not isinstance(content, dict) or content.get("__typename") not in CARD_TYPE):
            raise ValueError("inaccessible card")
        if not _outer_field_shape_valid(node):
            raise ValueError("incomplete GraphQL response")
        if (content["__typename"] in ("Issue", "PullRequest")
                and (type(content.get("number")) is not int or content["number"] <= 0)):
            raise ValueError("incomplete GraphQL response")
    if len({str(node["fullDatabaseId"]) for node in nodes}) != len(nodes) or len(nodes) != total:
        raise ValueError("queue changed during scan")
    return [node for node in nodes if not node["isArchived"]]


def _pull_state(number: int, data: dict[str, Any]) -> dict[str, Any]:
    """Normalize a REST pull request or the GraphQL `content` of a pull-request card."""
    head = data.get("head")
    merge_commit = data.get("mergeCommit")
    head_sha = (head.get("sha") if isinstance(head, dict) else None) or data.get("headRefOid")
    merge_sha = data.get("merge_commit_sha") or (merge_commit.get("oid") if isinstance(merge_commit, dict) else None)
    return {
        "number": number, "resolved": True, "pull_request": True, "merged": data.get("merged") is True,
        "state": _norm_state(data.get("state")),
        "draft": data.get("draft") is True or data.get("isDraft") is True,
        "head_sha": head_sha if isinstance(head_sha, str) else "",
        "merge_sha": merge_sha if isinstance(merge_sha, str) else "",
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
    """GET each cited number once; no read failure may become a verdict, whatever it raises."""
    out: dict[int, dict[str, Any]] = {}
    for number in sorted(set(numbers)):
        url = f"{API_BASE}/repos/{DEFAULT_REPO}/pulls/{number}"
        out[number] = _unreadable(number)
        try:
            data, _ = _gh_request("GET", url, token)
        except TRANSPORT_ERRORS as exc:
            # Missing and inaccessible PRs can also return 404. Only exclude a confirmed issue.
            if _status_of(exc) == 404:
                issue_url = f"{API_BASE}/repos/{DEFAULT_REPO}/issues/{number}"
                try:
                    item, _ = _gh_request("GET", issue_url, token)
                except TRANSPORT_ERRORS:
                    continue
                if (isinstance(item, dict) and type(item.get("number")) is int and item["number"] == number
                        and item.get("url") == issue_url and "pull_request" not in item):
                    out[number] = _not_a_pull_request(number)
            continue
        if (isinstance(data, dict) and type(data.get("number")) is int and data["number"] == number
                and data.get("url") == url
                and isinstance(data.get("merged"), bool) and isinstance(data.get("head"), dict)
                and isinstance(data.get("labels"), list) and len(_label_names(data["labels"])) == len(data["labels"])):
            out[number] = _pull_state(number, data)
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
        own = number if type(number) is int and number > 0 and card_type != "DRAFT_ISSUE" else None
        # Nothing about a card from another repository can be proven by this repository's same number,
        # and a missing `repository` selection is just as unprovable as a foreign one.
        native_slug = _repo_slug(content.get("repository"))
        foreign_card = card_type != "DRAFT_ISSUE" and own is not None and (
            _foreign(native_slug) or not native_slug)
        # A native card can supply evidence to other cards when --limit skips its REST lookup.
        if (card_type == "PULL_REQUEST" and own is not None and not foreign_card
                and isinstance(content.get("merged"), bool)
                and not _truncated(content.get("labels"))):
            state.setdefault(own, _pull_state(own, content))
        refs = parse_refs(str(content.get("title") or ""), str(content.get("body") or ""),
                          pr_number=own if card_type == "PULL_REQUEST" and not foreign_card else None)
        if foreign_card:
            refs["external"] = sorted(set(refs["external"]) | {f"{native_slug or 'unknown'}#{own}"})
        linked = [(n, slug) for n, slug in _linked(node) if n >= MIN_REF_NUMBER]
        external = list(refs["external"]) + [
            f"{slug or 'unknown'}#{n}" for n, slug in linked if _foreign(slug) or not slug]
        cited = set(refs["refs"]) | {n for n, slug in linked if slug.lower() == _SELF}
        if card_type == "ISSUE" and own is not None:
            cited.discard(own)  # a card citing its own issue number is not citing a pull request
        views.append({"node": node, "card_type": card_type, "own": own, "refs": refs,
                      "external": sorted(set(external)), "foreign_card": foreign_card,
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
        if card_type == "PULL_REQUEST" and own is not None and not view["foreign_card"]:
            target = own
        elif declared in candidates:
            target = declared
        else:
            target = candidates[0] if len(candidates) == 1 else None
        pr = state.get(target) if target is not None else None
        from_pull = bool(pr and pr.get("pull_request") and pr.get("resolved"))
        # Two questions, two label sources. Axis agreement needs one authoritative repository label per
        # axis, so the resolved pull request comes first (that is where the triage bot writes dept:/track:)
        # and the card's own labels only stand in when the pull request carries none.
        own_labels = _label_names(content.get("labels")) if content["__typename"] in ("Issue", "PullRequest") else []
        repo_labels = (list(pr.get("labels") or []) if from_pull else []) or own_labels  # type: ignore[union-attr]
        board_labels = [str(x) for x in _names(node, "boardLabels")]
        # A first-page slice or a missing/malformed outer field can hide a linked pull request that
        # is still open or a legal-review label, so every incomplete field must fail closed.
        truncated: list[str] = []
        for field_key, conn_key, is_linked, reason in _CONNECTION_FIELDS:
            if _outer_connection_invalid(node, field_key, conn_key, linked=is_linked):
                truncated.append(reason)
        if content["__typename"] in ("Issue", "PullRequest") and _truncated(content.get("labels")):
            truncated.append("content_labels_truncated")
        if any(_outer_select_invalid(node, key) for key in _SELECT_FIELDS) or (
                card_type != "DRAFT_ISSUE" and own is None):
            truncated.append("board_field_invalid")
        # A legal review hold is the opposite: the union of every marker the completion claim rests on,
        # because a department label on the pull request says nothing about the card's own issue still
        # awaiting review, and a card cleared by several citations is only done when none of them is open.
        cited_labels = [lbl for n in candidates for lbl in ((state.get(n) or {}).get("labels") or [])]
        all_landed = bool(candidates) and {verdicts[n][0] for n in candidates} == {"yes"}

        if not candidates:
            in_main, proof = ("external_reference", "") if view["external"] else ("no_pr_reference", "")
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
        if LABEL_LEGAL_REVIEW in own_labels:
            holds.append("label_needs_legal_review")
        if LABEL_LEGAL_REVIEW in cited_labels:
            holds.append("cited_pr_needs_legal_review")
        if LABEL_LEGAL_REVIEW in board_labels:
            # Deliberately a hold and not an axis counterpart: a stale mirror can only ever add
            # a human look, whereas agreeing with a mirror would prove nothing.
            holds.append("board_mirror_needs_legal_review")

        why: list[str] = list(truncated)
        if view["external"]:
            # A sibling repository of the same organization is an expected citation whose landing just
            # has to be checked somewhere else; an unknown owner is a different kind of surprise.
            why.append("sibling_repo_reference" if any(_sibling(x) for x in view["external"])
                       else "external_reference")
        # An unlanded sibling is a known fact and only matters once the card claims completion, but an
        # unreadable one is an unknown: its labels were never seen, so it cannot clear the card either.
        if any(n != target and not (state.get(n) or {}).get("resolved") for n in candidates):
            why.append("cited_pr_unreadable")
        if "prefix_conflicts_with_body" in refs["issues"]:
            why.append("prefix_conflicts_with_body")
        if declared in issues_cited or (card_type == "ISSUE" and declared is not None and declared == own):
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
        if card_type == "ISSUE" and status == STATUS_DONE and _norm_state(content.get("state")) != "CLOSED":
            # GraphQL's IssueState is `OPEN`/`CLOSED`/`PENDING`; anything but CLOSED stays with a human.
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
            "external_refs": view["external"],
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


def report(rows: list[dict[str, Any]], *, show_all: bool = False, base_anchor: str = "",
           pulls_read: tuple[int, int] | None = None) -> str:
    actions = Counter(row["recommended_action"] for row in rows)
    cards = Counter(row["card_type"] for row in rows)
    unprovable = sum(1 for row in rows if row["merged_in_main"] in UNKNOWN_COMMIT)
    prefixes = Counter(code for row in rows for code in row["ref_issues"])
    proofs = Counter(row["landed_proof"] or "none" for row in rows if row["merged_in_main"] == "yes")
    held = sum(1 for row in rows if row["legal_review_open"])
    mirrored = sum(1 for row in rows if row["mirrored_labels"])
    external = sum(1 for row in rows if row["external_refs"])
    lines = [
        f"ancestry base: {base_anchor or 'not resolved'}",
        f"cards reconciled: {len(rows)} ({', '.join(f'{k} {v}' for k, v in sorted(cards.items()))})",
        f"actions: {', '.join(f'{k}={actions.get(k, 0)}' for k in ACTIONS)}",
        f"landed proofs: {', '.join(f'{k}={v}' for k, v in sorted(proofs.items())) or 'none'}",
        f"legal holds: {held} | commits this tool could not prove: {unprovable}",
        # A card cleared on a citation whose labels were never read is not a clean pass, so a
        # truncated run has to say so on the same line as its counts.
        f"pull requests read: {f'{pulls_read[0]}/{pulls_read[1]}' if pulls_read else 'all cited'}"
        f" | cards citing another repository: {external}",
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
        if row["external_refs"]:
            marks += " | outside this repository " + ",".join(row["external_refs"][:3])
        axis = " | " + "; ".join(row["axis_conflicts"]) if row["axis_conflicts"] else ""
        lines.append(f"  [{row['recommended_action']}] {row['card_type']} {pr} {row['status'] or '-'}"
                     f" | {marks} | {','.join(row['why']) or '-'}{axis}"
                     f" | {(row['title'] or '')[:48]}"
                     + (" | batch-merge" if row["batch_merge"] else "")
                     + (f" | holds={','.join(row['hold_reason'])}" if row["hold_reason"] else ""))
    return "\n".join(lines)


def wanted_pulls(nodes: list[dict[str, Any]]) -> list[int]:
    """Every pull request the board cites inside this repository, for the read-only REST pass."""
    numbers: set[int] = set()
    for node in nodes:
        content = node["content"]
        number = content.get("number")
        slug = _repo_slug(content.get("repository"))
        if content["__typename"] == "PullRequest" and type(number) is int and number > 0 and slug and not _foreign(slug):
            numbers.add(number)
        # One definition of "cites this repository": the same claim order `reconcile` uses, so a
        # `repo#N` shorthand never causes a fetch of this repository's unrelated same-number PR.
        numbers |= set(parse_refs(str(content.get("title") or ""), str(content.get("body") or ""))["refs"])
        numbers |= {n for n, linked_slug in _linked(node) if n >= MIN_REF_NUMBER and linked_slug.lower() == _SELF}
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
    anchor = f"{base} @ {base_sha[:8]} ({_git(args.repo_dir, 'log', '-1', '--format=%cI', base_sha)})"
    newer = _git(args.repo_dir, "rev-list", "--count", f"{base_sha}..HEAD")
    if newer not in ("", "0"):
        anchor += (f"; {newer} local commits are already newer than this anchor, so a"
                   f" not-landed verdict may only mean the anchor is stale (fetch, or pass --base)")

    try:
        nodes = fetch_board(token)
    except TRANSPORT_ERRORS + (ValueError,) as exc:
        print(f"Board read failed: {exc}", file=sys.stderr)
        return 2

    numbers = wanted_pulls(nodes)
    fetched = numbers[:args.limit] if args.limit else numbers
    pulls = fetch_pulls(fetched, token)
    rows = reconcile(nodes, pulls, ancestry_checker(base_sha, args.repo_dir))
    print(report(rows, show_all=args.all, base_anchor=anchor, pulls_read=(len(pulls), len(numbers))))
    if args.json_out:
        with open(args.json_out, "w", encoding="utf-8", newline="\n") as handle:
            json.dump(rows, handle, ensure_ascii=False, indent=1)
        print(f"wrote {len(rows)} rows to {args.json_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
