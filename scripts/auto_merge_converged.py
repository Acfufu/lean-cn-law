#!/usr/bin/env python3
"""Audited converged-PR gate evaluator and read-only candidate reporter for lean-cn-law.

Enforces every Step-6 merge precondition from `.agents/skills/lean-cn-law-pr-review/SKILL.md`
fail-closed (default mode is read-only candidate reporting; `--apply` executes atomic
`gh pr merge --squash --match-head-commit <40-char-sha>` only when explicitly requested):

1. Open, non-Draft PR targeting `main` with valid 40-char `headRefOid`.
2. Zero blocking labels (`needs-legal-review`, `needs-owner-decision`, `do-not-merge`).
3. Complete changed-file inventory including rename old paths (`previous_filename`) and
   exact count verification against `changedFiles`; fails closed (`HOLD_FILES_INCOMPLETE`)
   if truncated, mismatched, or missing rename origins.
4. Complete PR commit participant audit: excludes PR author, all commit authors,
   committers, and GitHub-noreply `Co-authored-by` logins from acting as independent
   reviewers; fails closed (`HOLD_PARTICIPANT_UNKNOWN`) on unlinked identities.
5. Complete review history (`hasPreviousPage == false`) separating:
   - independent positive votes (trusted non-participant human reviewer giving parsed
     `VERDICT: CONVERGED` on exact `headRefOid`; bare `APPROVED` holds as `HOLD_NEEDS_AUDIT`),
   - active and historical objections across ALL trusted human reviewers (excluding only
     the PR author): if a former reviewer later pushed a commit, their historical
     `CHANGES_REQUESTED` is NEVER dropped by participant filtering and remains
     `HOLD_STALE_CROSS_CR` until cleared by human review.
6. High-Impact PRs (per `repo_rsi_digest.is_high_impact_infra_path` on BOTH new and old
   rename paths) require an explicit V2 `High-Impact` VERIFIED audit on `headRefOid`
   (and are held when `--no-high-impact` is set).
7. Zero unresolved review threads (fail-closed if paginated/incomplete).
8. Complete, order-independent, PR-bound CI check verification: fails closed on truncated
   contexts, `StatusContext` spoofing, missing/non-canonical workflow name or ID, non-
   `pull_request` events (`workflow_dispatch`, `push`), missing/mismatched PR binding
   (`workflow_id`, `path`, `pr_number`, `head_sha`, `base_sha`), or incomplete/ambiguous
   runs; routes Norm-Semantics independent-review warnings to `HOLD_MANUAL_REVIEW` while
   allowing ordinary transition-window advisory warnings.
9. Main-branch drift verification anchored on the exact checked base commit (`base_sha`
   from the authoritative PR workflow run): fails closed (`HOLD_MAIN_DRIFT`) whenever
   `main` moved on High-Impact PRs, infra/gate/kernel/test files, overlapping directories,
   direct/transitive Lean `import` dependencies, shared `law_id` (`cn_XX_YYY`), or when
   dependency isolation cannot be verified.
10. Live stacked-PR check right before EVERY merge and retry (`HOLD_STACKED`).
11. Atomic merge with `--squash --match-head-commit <sha>` (never `--delete-branch`)
    and crash-safe `finally` output flushing so partial batch progress is never lost.
"""

from __future__ import annotations

import argparse
import base64
from collections import Counter
import dataclasses
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any, Callable, Sequence
from urllib.parse import quote

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

import repo_rsi_digest as rsi  # noqa: E402
from semantic_mutation_check import mask_lean_source  # noqa: E402

DEFAULT_REPO = "lean-cn-law/lean-cn-law"
CANONICAL_CI_WORKFLOW = "Verify Lean 4 Formalization & Corpus Sync"
CANONICAL_CI_WORKFLOW_PATH = ".github/workflows/ci.yml"
BLOCKING_LABELS: frozenset[str] = frozenset(
    {
        "needs-legal-review",
        "needs-owner-decision",
        "do-not-merge",
    }
)
TRUSTED_ASSOCIATIONS: frozenset[str] = frozenset({"OWNER", "MEMBER", "COLLABORATOR"})
REQUIRED_CHECKS: tuple[str, ...] = ("verify", "verify-national")
MERGEABLE_STATES: frozenset[str] = frozenset({"CLEAN", "HAS_HOOKS"})
TRANSIENT_MERGE_ERRORS: tuple[str, ...] = (
    "base branch was modified",
    "mergeability is still being calculated",
    "try again",
)

NON_HUMAN_COAUTHOR_EMAILS: frozenset[str] = frozenset(
    {
        "noreply@anthropic.com",
        "noreply@openai.com",
        "noreply@github.com",
        "noreply@google.com",
        "codex@openai.com",
        "copilot@github.com",
        "gemini@google.com",
    }
)
_COAUTHOR_RE = re.compile(r"(?im)^Co-authored-by:\s*(.+?)\s*<([^>]+)>\s*$")
_GH_NOREPLY_RE = re.compile(
    r"^(?:\d+\+)?([a-z0-9](?:[a-z0-9-]*[a-z0-9])?)@users\.noreply\.github\.com$",
    re.IGNORECASE,
)
# Lean.Parser.Module.header, after masking comments. Match whole names only:
# accepting a prefix of an escaped or malformed target can hide a local import.
_LEAN_MODULE_NAME = re.compile(r"[^\W\d][\w'!?]*(?:\.[^\W\d][\w'!?]*)*")
_LEAN_IMPORT = re.compile(r"(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?(\S+)\s*")
_LAW_ID_RE = re.compile(r"\bcn_\d{2}_\d{3}\b")

MAIN_DRIFT_SAFETY_WINDOW_SECONDS = 60
MAX_MAIN_DRIFT_COMMITS = 30
COMPARE_FILES_LIMIT = 300
REST_FILES_LIMIT = 3000

ISOLATED_STATUTE_PREFIXES: tuple[str, ...] = (
    "CnLaw/Semantics/",
    "data/semantic_coverage/",
    "docs/mapping/",
    "docs/en/mapping/",
    "docs/topics/",
    "docs/en/topics/",
)
DEPENDENCY_SENSITIVE_PREFIXES: tuple[str, ...] = (
    "CnLaw/Semantics/",
    "data/semantic_coverage/",
)
AUTO_SYNC_GENERATED_PREFIXES: tuple[str, ...] = (
    "site/",
    "CnLaw/Generated/",
    "results/",
    "reports/",
)
AUTO_SYNC_GENERATED_EXACT: frozenset[str] = frozenset(
    {
        "README.md",
        "README_EN.md",
        "CnLaw.lean",
        "CnLaw/AxiomAudit.lean",
    }
)
DRIFT_BLOCKING_TOP_DIRS: frozenset[str] = frozenset(
    {
        "scripts",
        ".github",
        ".agents",
        "Tests",
        "tests",
        "CnLawNational",
        "CnLawNormVerify",
        "corpus",
    }
)
DRIFT_BLOCKING_PREFIXES: tuple[str, ...] = (
    "CnLaw/Kernel/",
    "CnLaw/Shared/",
    "CnLaw/Core/",
    "CnLaw/Foundations/",
    "CnLaw/National/",
)
DRIFT_BLOCKING_EXACT: frozenset[str] = frozenset(
    {
        "ARCHITECTURE.md",
        "CLAUDE.md",
        "Main.lean",
        "lakefile.lean",
        "lakefile.toml",
        "lean-toolchain",
    }
)

_CHECK_CONTEXT_NODES = """
__typename
... on CheckRun {
  name status conclusion startedAt completedAt databaseId
  annotations(first: 20) {
    totalCount
    pageInfo { hasNextPage }
    nodes { annotationLevel message }
  }
  checkSuite {
    workflowRun {
      databaseId runNumber runAttempt event createdAt
      workflow { name databaseId }
    }
  }
}
... on StatusContext { context state createdAt }
"""

_PR_FIELDS = f"""
number title url state isDraft baseRefName baseRefOid headRefName headRefOid
changedFiles mergeable mergeStateStatus createdAt updatedAt
author {{ login }}
headRepositoryOwner {{ login }}
labels(first: 25) {{
  pageInfo {{ hasNextPage }}
  nodes {{ name }}
}}
files(first: 100) {{
  pageInfo {{ hasNextPage }}
  nodes {{ path changeType }}
}}
reviewThreads(first: 50) {{
  pageInfo {{ hasNextPage }}
  nodes {{ isResolved }}
}}
reviews(last: 100) {{
  pageInfo {{ hasPreviousPage }}
  nodes {{
    author {{ login __typename }}
    authorAssociation
    state
    body
    submittedAt
    commit {{ oid }}
  }}
}}
commits(first: 100) {{
  totalCount
  pageInfo {{ hasNextPage }}
  nodes {{
    commit {{
      oid
      author {{ user {{ login }} name email }}
      committer {{ user {{ login }} name email }}
      message
    }}
  }}
}}
headCommit: commits(last: 1) {{
  nodes {{
    commit {{
      oid
      statusCheckRollup {{
        contexts(first: 100) {{
          pageInfo {{ hasNextPage endCursor }}
          nodes {{ {_CHECK_CONTEXT_NODES} }}
        }}
      }}
    }}
  }}
}}
"""

_LIGHTWEIGHT_PR_FIELDS = """
number title url state isDraft baseRefName headRefName headRefOid updatedAt
author { login }
headRepositoryOwner { login }
labels(first: 25) {
  pageInfo { hasNextPage }
  nodes { name }
}
reviews(last: 30) {
  pageInfo { hasPreviousPage }
  nodes {
    author { login __typename }
    authorAssociation
    state
    body
    commit { oid }
  }
}
"""

LIST_OPEN_PRS_QUERY = f"""
query($owner: String!, $name: String!, $cursor: String) {{
  repository(owner: $owner, name: $name) {{
    pullRequests(states: OPEN, first: 100, after: $cursor, orderBy: {{field: UPDATED_AT, direction: DESC}}) {{
      pageInfo {{ hasNextPage endCursor }}
      nodes {{ {_LIGHTWEIGHT_PR_FIELDS} }}
    }}
  }}
}}
"""

SINGLE_PR_QUERY = f"""
query($owner: String!, $name: String!, $number: Int!) {{
  repository(owner: $owner, name: $name) {{
    pullRequest(number: $number) {{ {_PR_FIELDS} }}
  }}
}}
"""

COMMIT_CHECK_CONTEXTS_QUERY = f"""
query($owner: String!, $name: String!, $oid: GitObjectID!, $cursor: String) {{
  repository(owner: $owner, name: $name) {{
    object(oid: $oid) {{
      ... on Commit {{
        oid
        statusCheckRollup {{
          contexts(first: 100, after: $cursor) {{
            pageInfo {{ hasNextPage endCursor }}
            nodes {{ {_CHECK_CONTEXT_NODES} }}
          }}
        }}
      }}
    }}
  }}
}}
"""

CHECK_STACKED_CHILD_PRS_QUERY = """
query($owner: String!, $name: String!, $baseRef: String!) {
  repository(owner: $owner, name: $name) {
    pullRequests(states: OPEN, baseRefName: $baseRef, first: 5) {
      totalCount
      nodes { number }
    }
  }
}
"""

MAIN_HISTORY_QUERY = """
query($owner: String!, $name: String!) {
  repository(owner: $owner, name: $name) {
    defaultBranchRef {
      target {
        ... on Commit {
          oid
          committedDate
          history(first: 35) {
            pageInfo { hasNextPage }
            nodes {
              oid
              committedDate
              messageHeadline
              parents(first: 1) { nodes { oid } }
            }
          }
        }
      }
    }
  }
}
"""


@dataclasses.dataclass(frozen=True)
class MergeDecision:
    number: int
    title: str
    url: str
    author: str
    head_sha: str
    updated_at: str
    eligible: bool
    high_impact: bool
    # MERGE | HOLD_CI | HOLD_MANUAL_REVIEW | HOLD_MAIN_DRIFT | HOLD_FILES_INCOMPLETE
    # | HOLD_NEEDS_AUDIT | HOLD_PARTICIPANT_UNKNOWN | HOLD_STALE_CROSS_CR
    # | HOLD_STACKED | HOLD_HIGH_IMPACT | HOLD_HEAD_CHANGED | SKIP
    action: str
    reasons: tuple[str, ...]
    converged_by: tuple[str, ...]
    stale_cross_reviewers: tuple[str, ...]
    needs_mergeability_refresh: bool = False
    ci_created_at: str | None = None
    ci_workflow_run_id: int | None = None
    ci_base_sha: str | None = None


def _parse_iso(ts: str | None) -> datetime | None:
    if not isinstance(ts, str) or not ts.strip():
        return None
    try:
        dt = datetime.fromisoformat(ts.strip().replace("Z", "+00:00"))
    except ValueError:
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def _normalize_warning_text(msg: str) -> str:
    norm = msg.replace("\u2013", "-").replace("\u2014", "-")
    norm = re.sub(r"\s+", " ", norm).strip().casefold()
    return norm


def _is_manual_review_warning(message: str) -> bool:
    """Return True only for explicit Norm-Semantics independent-review warnings."""
    norm = _normalize_warning_text(message)
    return (
        "norm-semantics verification failed" in norm
        and "independent review required" in norm
    )


def lean_path_to_module(path: str) -> str | None:
    norm = path.strip().lstrip("/")
    if not norm.endswith(".lean"):
        return None
    return norm[:-5].replace("/", ".")


def module_to_lean_path(module: str) -> str:
    return module.strip().replace(".", "/") + ".lean"


def extract_lean_imports_and_law_ids(source: str) -> tuple[set[str], set[str]]:
    """Extract top-level Lean `import` targets and `cn_XX_YYY` statute IDs."""
    # The final marker survives a trailing line comment but not an open
    # block comment. Never certify an empty header on a truncated snapshot.
    masked = mask_lean_source(source.removeprefix("\ufeff") + "\n#")
    if not masked.endswith("#"):
        raise ValueError("unterminated Lean comment or literal")
    header = masked[:-1].lstrip()
    pos = re.match(r"(?:module\s+)?(?:prelude\s+)?", header).end()
    imports: set[str] = set()
    while clause := _LEAN_IMPORT.match(header, pos):
        target = clause[1]
        if not _LEAN_MODULE_NAME.fullmatch(target) or target in {
            "all", "import", "public", "meta", "module", "prelude", "def", "theorem", "namespace",
        }:
            raise ValueError("missing or unsupported Lean import target")
        if target == "CnLaw":
            raise ValueError("aggregate Lean import cannot establish dependency isolation")
        imports.add(target)
        pos = clause.end()
    # Do not silently stop at an unfamiliar modifier or a split module path.
    if header.startswith(".", pos) or re.search(r"(?<![\w.'])import\b", header[pos:]):
        raise ValueError("unparsed Lean import in dependency snapshot")
    law_ids = set(_LAW_ID_RE.findall(source))
    return imports, law_ids


def extract_coverage_refs(source: str) -> tuple[set[str], set[str]]:
    """Use the non-empty shard arrays read by semantic_coverage.py."""
    rows = json.loads(source)
    if not isinstance(rows, list) or not rows:
        raise ValueError("expected a non-empty semantic coverage array")
    modules, law_ids = set(), set()
    for row in rows:
        if not isinstance(row, dict):
            raise ValueError("invalid semantic coverage row")
        module, law = row.get("module"), row.get("law_id")
        if not (isinstance(module, str) and module.startswith(("CnLaw.Semantics.", "CnLaw.Findings."))
                and _LEAN_MODULE_NAME.fullmatch(module)
                and isinstance(law, str) and _LAW_ID_RE.fullmatch(law)):
            raise ValueError("invalid semantic coverage module or law_id")
        modules.add(module)
        law_ids.add(law)
    return modules, law_ids


SourceReader = Callable[[str], str | None]
SourceCache = dict[tuple[str, str, str], str]


def _dependency_root(path: str) -> bool:
    # Auto-sync describes ownership, not whether a file can affect compilation.
    return path.endswith(".lean") or path.startswith(DEPENDENCY_SENSITIVE_PREFIXES)


def _needs_dependency_proof(candidate: Sequence[str], drift: Sequence[str]) -> bool:
    return any(map(_dependency_root, candidate)) and any(map(_dependency_root, drift))


def _dependency_scope(
    paths: Sequence[str],
    read: SourceReader,
    side: str,
) -> tuple[set[str], set[str], set[str]]:
    """Read each side's roots and import closure from the same immutable snapshot."""
    modules: set[str] = set()
    imports: set[str] = set()
    law_ids: set[str] = set()
    todo = [p for p in paths if _dependency_root(p)]
    # Only CnLaw.* imports are traversed below. A root outside that graph
    # (including the aggregate CnLaw.lean) cannot be certified as isolated.
    for path in todo:
        if path.endswith(".lean") and not path.startswith("CnLaw/"):
            raise ValueError(f"unsupported {side} Lean dependency root ({path})")
    visited: set[str] = set()
    while todo:
        path = todo.pop()
        if path in visited:
            continue
        visited.add(path)
        text = read(path)
        if text is None:
            raise ValueError(f"missing {side} source text for dependency analysis ({path})")
        if path.startswith("data/semantic_coverage/"):
            mods, lids = extract_coverage_refs(text)
            modules.update(mods)
            law_ids.update(lids)
            # Coverage rows select Lean roots. Resolve their imports on the same side.
            todo.extend(module_to_lean_path(mod) for mod in mods)
        elif path.endswith(".lean"):
            if path in paths and (module := lean_path_to_module(path)):
                modules.add(module)
            try:
                imps, lids = extract_lean_imports_and_law_ids(text)
            except ValueError as exc:
                raise ValueError(f"{side} dependency analysis ({path}): {exc}") from exc
            if path in paths or path.startswith("CnLaw/Semantics/"):
                law_ids.update(lids)
            todo.extend(module_to_lean_path(mod) for mod in imps - imports if mod.startswith("CnLaw."))
            imports.update(imps)
    return modules, imports, law_ids


def build_dependency_proof(
    *,
    candidate_paths: Sequence[str],
    drift_files: Sequence[str],
    candidate_texts: dict[str, str] | None = None,
    drift_texts: dict[str, str] | None = None,
    repo_root: Path | None = None,
    read_candidate: SourceReader | None = None,
    read_drift: SourceReader | None = None,
) -> dict[str, Any]:
    """Build isolation evidence. Offline fixtures may supply a single complete snapshot."""
    def offline(texts: dict[str, str] | None) -> SourceReader:
        if texts is not None:
            return texts.get
        return lambda path: (repo_root / path).read_text(encoding="utf-8") if repo_root else None

    try:
        cand_modules, cand_imports, cand_law_ids = _dependency_scope(
            candidate_paths, read_candidate or offline(candidate_texts), "candidate",
        )
        drift_modules, drift_imports, drift_law_ids = _dependency_scope(
            drift_files, read_drift or offline(drift_texts), "main drift",
        )
    except (OSError, ValueError) as exc:
        return {"verified": False, "reason": str(exc)}

    return {
        "verified": True,
        "candidate_modules": sorted(cand_modules),
        "candidate_imports": sorted(cand_imports),
        "candidate_law_ids": sorted(cand_law_ids),
        "drift_modules": sorted(drift_modules),
        "drift_imports": sorted(drift_imports),
        "drift_law_ids": sorted(drift_law_ids),
    }


def _extract_file_paths(
    pr: dict[str, Any],
    *,
    all_file_entries: Sequence[dict[str, Any]] | None = None,
    all_file_paths: Sequence[str] | None = None,
) -> tuple[list[str], bool, str]:
    """Collect both new and previous (rename) file paths and verify count completeness."""
    expected_count = pr.get("changedFiles")
    has_expected = isinstance(expected_count, int) and not isinstance(expected_count, bool) and expected_count >= 0

    paths: list[str] = []
    if all_file_entries is not None:
        entries = list(all_file_entries)
        if not entries or len(entries) >= REST_FILES_LIMIT:
            return [], False, "empty or REST-capped PR file list"
        if has_expected and len(entries) != expected_count:
            return [], False, f"changed files count mismatch ({len(entries)} fetched != {expected_count} expected)"
        for item in entries:
            if not isinstance(item, dict):
                return [], False, "malformed file entry"
            new_path = str(item.get("path") or item.get("filename") or "").strip()
            prev_path = str(item.get("previous_filename") or item.get("previousPath") or "").strip()
            status = str(item.get("status") or item.get("changeType") or "").strip().upper()
            if not new_path:
                return [], False, "file entry missing path"
            if status in {"RENAMED", "COPIED"} and not prev_path:
                return [], False, f"renamed file `{new_path}` missing previous_filename"
            paths.append(new_path)
            if prev_path:
                paths.append(prev_path)
        return sorted(set(paths)), True, ""

    if all_file_paths is not None:
        raw_paths = [str(p).strip() for p in all_file_paths if str(p).strip()]
        if not raw_paths:
            return [], False, "empty changed files list"
        if has_expected and len(raw_paths) < expected_count:
            return [], False, f"changed files count mismatch ({len(raw_paths)} provided < {expected_count} expected)"
        return sorted(set(raw_paths)), True, ""

    files_conn = pr.get("files") or {}
    if (files_conn.get("pageInfo") or {}).get("hasNextPage") is not False:
        return [], False, "truncated PR files list"
    nodes = list(files_conn.get("nodes") or [])
    if not nodes:
        return [], False, "empty PR files list"
    if has_expected and len(nodes) != expected_count:
        return [], False, f"changed files count mismatch ({len(nodes)} in GraphQL != {expected_count} expected)"
    for item in nodes:
        if not isinstance(item, dict):
            return [], False, "malformed GraphQL file node"
        new_path = str(item.get("path") or item.get("filename") or "").strip()
        prev_path = str(item.get("previous_filename") or item.get("previousPath") or "").strip()
        change_type = str(item.get("changeType") or item.get("status") or "").strip().upper()
        if not new_path:
            return [], False, "GraphQL file node missing path"
        if change_type in {"RENAMED", "COPIED"} and not prev_path:
            return [], False, f"renamed file `{new_path}` lacks previous_filename (REST file list required)"
        paths.append(new_path)
        if prev_path:
            paths.append(prev_path)
    return sorted(set(paths)), True, ""


def _extract_pr_participants(
    pr: dict[str, Any],
    *,
    all_commits: Sequence[dict[str, Any]] | None = None,
) -> tuple[frozenset[str], bool, str]:
    """Collect all PR authors/committers/co-authors; fail closed on incomplete identity."""
    author = str((pr.get("author") or {}).get("login") or "").strip()
    if not author:
        return frozenset(), True, "missing PR author login"
    participants: set[str] = {author.casefold()}

    def commit_id(node: Any) -> str:
        if not isinstance(node, dict):
            return ""
        commit = node.get("commit")
        return str(node.get("sha") or (commit.get("oid") if isinstance(commit, dict) else "") or "")

    conn = pr.get("commits") or {}
    first = list(conn.get("nodes") or [])
    more = (conn.get("pageInfo") or {}).get("hasNextPage")
    count = conn.get("totalCount")
    known = [commit_id(node) for node in first]
    commit_nodes = list(all_commits) if all_commits is not None else first
    fetched = [commit_id(node) for node in commit_nodes]
    if (
        type(count) is not int or type(more) is not bool or not known or not fetched
        or more != (len(known) < count) or count != len(fetched)
        or len(set(fetched)) != count or len(set(known)) != len(known)
        or not set(known).issubset(fetched)
        or not all(rsi._AUDIT_HEAD_SHA.fullmatch(sha) for sha in fetched)
        or fetched[-1] != pr.get("headRefOid")
    ):
        return frozenset(participants), True, "incomplete or conflicting PR commit pages"

    # Preserve known identities even if the REST user links have changed.
    if all_commits is not None:
        commit_nodes.extend(first)
    for node in commit_nodes:
        if not isinstance(node, dict):
            return frozenset(participants), True, "malformed commit node"
        c = node.get("commit") if isinstance(node.get("commit"), dict) else node
        oid_short = str(c.get("oid") or node.get("sha") or "")[:8] or "unknown"

        c_author = c.get("author") if isinstance(c.get("author"), dict) else {}
        a_user = ((c_author.get("user") or {}) if isinstance(c_author.get("user"), dict) else {}).get("login")
        if not a_user and isinstance(node.get("author"), dict):
            a_user = node["author"].get("login")
        if not isinstance(a_user, str) or not a_user.strip():
            return frozenset(participants), True, f"commit {oid_short} has unlinked author identity"
        participants.add(a_user.strip().casefold())
        author_email_cf = str(c_author.get("email") or "").strip().casefold()

        c_committer = c.get("committer") if isinstance(c.get("committer"), dict) else {}
        cm_user = ((c_committer.get("user") or {}) if isinstance(c_committer.get("user"), dict) else {}).get("login")
        if not cm_user and isinstance(node.get("committer"), dict):
            cm_user = node["committer"].get("login")
        if isinstance(cm_user, str) and cm_user.strip():
            participants.add(cm_user.strip().casefold())
        else:
            cm_name = str(c_committer.get("name") or "").strip()
            cm_email_cf = str(c_committer.get("email") or "").strip().casefold()
            if not (cm_name == "GitHub" and cm_email_cf == "noreply@github.com"):
                return frozenset(participants), True, f"commit {oid_short} has unlinked committer identity"

        msg = str(c.get("message") or "")
        for _co_name, co_email in _COAUTHOR_RE.findall(msg):
            email_cf = co_email.strip().casefold()
            m_noreply = _GH_NOREPLY_RE.fullmatch(email_cf)
            if m_noreply:
                participants.add(m_noreply.group(1).casefold())
            elif email_cf in NON_HUMAN_COAUTHOR_EMAILS:
                continue
            elif author_email_cf and email_cf == author_email_cf:
                continue
            else:
                return (
                    frozenset(participants),
                    True,
                    f"commit {oid_short} has unresolved Co-authored-by identity ({email_cf})",
                )

    return frozenset(participants), False, ""


def _filter_trusted_reviews(
    reviews_nodes: Sequence[dict[str, Any]],
    excluded_logins: frozenset[str],
) -> list[dict[str, Any]]:
    """Keep trusted repository human reviews, excluding `excluded_logins` and bots."""
    out: list[dict[str, Any]] = []
    for review in reviews_nodes:
        if not isinstance(review, dict):
            continue
        reviewer = review.get("author") or {}
        login = reviewer.get("login")
        if (
            reviewer.get("__typename") != "User"
            or not login
            or login.casefold() in excluded_logins
            or rsi._is_ignored_bot_login(login)
            or review.get("state") in {"PENDING", "DISMISSED"}
        ):
            continue
        assoc = str(review.get("authorAssociation") or "").upper()
        if assoc not in TRUSTED_ASSOCIATIONS:
            continue
        out.append(review)
    return out


def _inspect_check_run_annotations(
    ctx: dict[str, Any],
    *,
    extra_annotations: dict[int, list[dict[str, Any]]] | None = None,
) -> tuple[bool, str]:
    """Return ``(ok, reason)``; False when Norm-Semantics independent review warning is present or truncated."""
    ann = ctx.get("annotations")
    if isinstance(ann, list):
        ann = {"nodes": ann, "pageInfo": {"hasNextPage": False}, "totalCount": len(ann)}
    if not isinstance(ann, dict) or not isinstance(ann.get("nodes"), list):
        return False, "malformed check-run annotations payload"

    first = ann["nodes"]
    more = (ann.get("pageInfo") or {}).get("hasNextPage")
    count = ann.get("totalCount")
    check_id = ctx.get("databaseId")
    fetched = (extra_annotations or {}).get(check_id) if more is True and type(check_id) is int else None
    # Inspect the first page even if the supplemental request lost a warning.
    messages: list[str] = []
    for note in first + (fetched if isinstance(fetched, list) else []):
        msg = note.get("message") if isinstance(note, dict) else None
        if not isinstance(msg, str) or not msg.strip():
            return False, "malformed check-run annotation"
        if _is_manual_review_warning(msg):
            return False, f"check `{ctx.get('name')}` emitted Norm-Semantics independent-review warning"
        messages.append(msg)

    if type(count) is not int or type(more) is not bool:
        return False, "missing check-run annotation count or pagination"
    if more:
        # REST returns the full list, possibly in a different order.
        known, full = messages[:len(first)], messages[len(first):]
        if not known or len(full) != count or count <= len(known) or Counter(known) - Counter(full):
            return False, "incomplete or conflicting check-run annotation pages"
    elif count != len(first):
        return False, "incomplete check-run annotations"
    return True, ""


def _verify_workflow_run_binding(
    *,
    pr_number: int,
    head_sha: str,
    run_id: int,
    workflow_id: int,
    workflow_run_meta: dict[str, Any] | None,
    expected_workflow_path: str = CANONICAL_CI_WORKFLOW_PATH,
) -> tuple[bool, str, str | None]:
    """Verify the selected workflow run is bound to this PR's `pull_request` event and extract `base_sha`."""
    if not isinstance(workflow_run_meta, dict):
        return False, f"missing workflow run PR-binding metadata for run {run_id}", None

    if workflow_run_meta.get("id") != run_id:
        return False, f"workflow run metadata id mismatch ({workflow_run_meta.get('id')} != {run_id})", None
    if str(workflow_run_meta.get("event") or "") != "pull_request":
        return False, f"workflow run {run_id} event is `{workflow_run_meta.get('event')}`, expected `pull_request`", None
    if expected_workflow_path and str(workflow_run_meta.get("path") or "") != expected_workflow_path:
        return (
            False,
            f"workflow run {run_id} path `{workflow_run_meta.get('path')}` != `{expected_workflow_path}`",
            None,
        )
    meta_wf_id = workflow_run_meta.get("workflow_id")
    if not isinstance(meta_wf_id, int) or isinstance(meta_wf_id, bool) or meta_wf_id != workflow_id:
        return False, f"workflow run {run_id} workflow_id mismatch ({meta_wf_id} != {workflow_id})", None
    if str(workflow_run_meta.get("head_sha") or "") != head_sha:
        return False, f"workflow run {run_id} head_sha does not match PR headRefOid", None

    bound_prs = workflow_run_meta.get("pull_requests")
    if not isinstance(bound_prs, list) or not bound_prs:
        return False, f"workflow run {run_id} is not associated with PR #{pr_number}", None

    matched = None
    for entry in bound_prs:
        if isinstance(entry, dict) and entry.get("number") == pr_number:
            matched = entry
            break
    if matched is None:
        return False, f"workflow run {run_id} does not reference PR #{pr_number}", None

    entry_head = str((matched.get("head") or {}).get("sha") or "")
    entry_base = str((matched.get("base") or {}).get("sha") or "")
    if entry_head != head_sha:
        return False, f"workflow run {run_id} PR #{pr_number} head SHA mismatch", None
    if not rsi._AUDIT_HEAD_SHA.fullmatch(entry_base):
        return False, f"workflow run {run_id} PR #{pr_number} missing valid 40-char base SHA", None

    return True, "", entry_base


def _evaluate_required_checks(
    pr: dict[str, Any],
    head_sha: str,
    *,
    required_checks: Sequence[str] = REQUIRED_CHECKS,
    all_check_contexts: Sequence[dict[str, Any]] | None = None,
    expected_workflow_name: str = CANONICAL_CI_WORKFLOW,
    workflow_run_meta: dict[str, Any] | None = None,
    extra_annotations: dict[int, list[dict[str, Any]]] | None = None,
    require_run_binding: bool = True,
) -> tuple[bool, str, str, str | None, int | None, str | None]:
    """Order-independent, pagination-complete, PR-bound single-run check verification.

    Returns ``(ok, hold_action, reason, ci_created_at, workflow_run_id, ci_base_sha)``.
    """
    req_set = set(required_checks)
    pr_number = int(pr.get("number") or 0)

    if all_check_contexts is not None:
        contexts = list(all_check_contexts)
        complete = True
    else:
        head_conn = pr.get("headCommit") or pr.get("commits") or {}
        nodes = head_conn.get("nodes") or []
        if not nodes:
            return False, "HOLD_CI", "missing head commit check rollup", None, None, None
        commit_obj = nodes[-1].get("commit") or {}
        if commit_obj.get("oid") != head_sha:
            return False, "HOLD_CI", "headCommit oid does not match headRefOid", None, None, None
        rollup = commit_obj.get("statusCheckRollup")
        if not rollup:
            return False, "HOLD_CI", "missing statusCheckRollup on HEAD", None, None, None
        ctx_conn = rollup.get("contexts") or {}
        complete = (ctx_conn.get("pageInfo") or {}).get("hasNextPage") is False
        contexts = list(ctx_conn.get("nodes") or [])

    if not complete:
        return False, "HOLD_CI", "truncated statusCheckRollup contexts", None, None, None

    runs_meta: dict[int, tuple[datetime, str, int]] = {}
    runs_checks: dict[int, dict[str, list[tuple[int, str, str, dict[str, Any]]]]] = {}

    for ctx in contexts:
        if not isinstance(ctx, dict):
            continue
        typename = str(ctx.get("__typename") or "")
        if "context" in ctx and ctx.get("context") in req_set:
            return (
                False,
                "HOLD_CI",
                f"StatusContext `{ctx['context']}` cannot satisfy canonical workflow check",
                None,
                None,
                None,
            )
        name = str(ctx.get("name") or "")
        if name not in req_set:
            continue
        if typename and typename != "CheckRun":
            return False, "HOLD_CI", f"non-CheckRun context `{name}` ({typename}) rejected", None, None, None

        status = str(ctx.get("status") or "")
        conclusion = str(ctx.get("conclusion") or "")
        if status != "COMPLETED":
            return (
                False,
                "HOLD_CI",
                f"required check `{name}` not completed (status={status or 'UNKNOWN'})",
                None,
                None,
                None,
            )

        suite = ctx.get("checkSuite") if isinstance(ctx.get("checkSuite"), dict) else {}
        wf_run = suite.get("workflowRun") if isinstance(suite.get("workflowRun"), dict) else {}
        wf_obj = wf_run.get("workflow") if isinstance(wf_run.get("workflow"), dict) else {}
        wf_name = str(wf_obj.get("name") or "").strip()
        wf_id = wf_obj.get("databaseId")
        wf_event = str(wf_run.get("event") or "").strip()

        if expected_workflow_name and wf_name != expected_workflow_name:
            return (
                False,
                "HOLD_CI",
                f"missing or non-canonical workflow `{wf_name or 'MISSING'}` emitted `{name}`",
                None,
                None,
                None,
            )
        if not isinstance(wf_id, int) or isinstance(wf_id, bool) or wf_id <= 0:
            return False, "HOLD_CI", f"required check `{name}` lacks valid workflow.databaseId", None, None, None
        if wf_event != "pull_request":
            return (
                False,
                "HOLD_CI",
                f"required check `{name}` ran on event `{wf_event or 'MISSING'}`, expected `pull_request`",
                None,
                None,
                None,
            )

        run_id = wf_run.get("databaseId")
        run_attempt = wf_run.get("runAttempt")
        run_created_str = wf_run.get("createdAt")
        run_created_dt = _parse_iso(run_created_str)
        if (
            not isinstance(run_id, int)
            or isinstance(run_id, bool)
            or not isinstance(run_attempt, int)
            or isinstance(run_attempt, bool)
            or run_attempt < 1
            or run_created_dt is None
        ):
            return (
                False,
                "HOLD_CI",
                f"required check `{name}` lacks unique workflowRun identity/attempt/timestamp",
                None,
                None,
                None,
            )

        prev_meta = runs_meta.get(run_id)
        if prev_meta is not None and (prev_meta[0] != run_created_dt or prev_meta[2] != wf_id):
            return False, "HOLD_CI", f"inconsistent workflowRun metadata inside run {run_id}", None, None, None
        runs_meta[run_id] = (run_created_dt, str(run_created_str), wf_id)
        runs_checks.setdefault(run_id, {}).setdefault(name, []).append((run_attempt, status, conclusion, ctx))

    if not runs_meta:
        return False, "HOLD_CI", "required checks missing on HEAD", None, None, None

    ordered_runs = sorted(runs_meta.items(), key=lambda item: (item[1][0], item[0]), reverse=True)
    if len(ordered_runs) >= 2 and ordered_runs[0][1][0] == ordered_runs[1][1][0]:
        return False, "HOLD_CI", "ambiguous concurrent workflowRuns with identical createdAt", None, None, None

    latest_run_id, (_latest_dt, latest_created_str, latest_wf_id) = ordered_runs[0]
    latest_map = runs_checks.get(latest_run_id, {})

    missing_or_failed: list[str] = []
    selected_ctxs: list[dict[str, Any]] = []
    for req in required_checks:
        entries = latest_map.get(req)
        if not entries:
            missing_or_failed.append(f"{req}=missing_in_run_{latest_run_id}")
            continue
        max_attempt = max(att for att, _, _, _ in entries)
        top_entries = [e for e in entries if e[0] == max_attempt]
        if len(top_entries) != 1:
            return (
                False,
                "HOLD_CI",
                f"ambiguous duplicate `{req}` entries at workflowRun {latest_run_id} attempt {max_attempt}",
                None,
                None,
                None,
            )
        _, st, concl, ctx_obj = top_entries[0]
        if (st, concl) != ("COMPLETED", "SUCCESS"):
            missing_or_failed.append(f"{req}={st}/{concl}(run={latest_run_id},attempt={max_attempt})")
        else:
            selected_ctxs.append(ctx_obj)

    if missing_or_failed:
        return (
            False,
            "HOLD_CI",
            "latest workflow run failed or incomplete: " + ", ".join(missing_or_failed),
            None,
            None,
            None,
        )

    ci_base_sha: str | None = None
    if require_run_binding:
        bind_ok, bind_reason, ci_base_sha = _verify_workflow_run_binding(
            pr_number=pr_number,
            head_sha=head_sha,
            run_id=latest_run_id,
            workflow_id=latest_wf_id,
            workflow_run_meta=workflow_run_meta,
        )
        if not bind_ok:
            return False, "HOLD_CI", bind_reason, latest_created_str, latest_run_id, None
        # A failed-jobs-only rerun can keep a successful job from an earlier
        # attempt. At least one required job must reflect the latest attempt.
        attempt = (workflow_run_meta or {}).get("run_attempt")
        if (
            type(attempt) is not int
            or attempt != max(entry[0] for name in required_checks for entry in latest_map[name])
            or workflow_run_meta.get("status") != "completed"
            or workflow_run_meta.get("conclusion") != "success"
        ):
            return False, "HOLD_CI", "workflow attempt is stale or incomplete", latest_created_str, latest_run_id, None

    for ctx_obj in selected_ctxs:
        ann_ok, ann_reason = _inspect_check_run_annotations(ctx_obj, extra_annotations=extra_annotations)
        if not ann_ok:
            return False, "HOLD_MANUAL_REVIEW", ann_reason, latest_created_str, latest_run_id, ci_base_sha

    return True, "", "", latest_created_str, latest_run_id, ci_base_sha


def _statute_scope_keys(paths: Sequence[str]) -> set[str]:
    """Return coarse statute-level scope keys to detect same-directory overlap on main."""
    keys: set[str] = set()
    for p in paths:
        norm = p.strip().lstrip("/")
        if not norm:
            continue
        keys.add(norm)
        parts = norm.split("/")
        if len(parts) >= 4 and parts[0] == "CnLaw" and parts[1] == "Semantics":
            keys.add("/".join(parts[:4]))
    return keys


def _is_blocking_drift_path(path: str) -> bool:
    top_dir = path.split("/", 1)[0]
    return (
        rsi.is_high_impact_infra_path(path)
        or path in DRIFT_BLOCKING_EXACT
        or top_dir in DRIFT_BLOCKING_TOP_DIRS
        or path.startswith(DRIFT_BLOCKING_PREFIXES)
    )


def _evaluate_main_drift(
    main_drift: dict[str, Any] | None,
    *,
    high_impact: bool,
    candidate_paths: Sequence[str],
) -> tuple[bool, str]:
    """Verify commits landed on `main` since checked base cannot invalidate the PR's checks."""
    if main_drift is None or main_drift.get("complete") is not True:
        reason = str((main_drift or {}).get("reason") or "missing or truncated main drift check")
        return False, reason

    commits = main_drift.get("commits") or []
    if not commits:
        return True, ""

    if high_impact:
        return False, f"high-impact PR requires CI on current main ({len(commits)} newer main commit(s))"

    drift_files = [str(f) for f in (main_drift.get("files") or []) if f]
    if not drift_files:
        return False, "main advanced after checked base but changed file list is unavailable"

    blocking_paths = sorted(p for p in drift_files if _is_blocking_drift_path(p))
    if blocking_paths:
        sample = ", ".join(blocking_paths[:3])
        return False, f"main changed infra/gate/kernel/test files after checked base ({sample})"

    non_statute_candidate = sorted(p for p in candidate_paths if not p.startswith(ISOLATED_STATUTE_PREFIXES))
    if non_statute_candidate:
        return (
            False,
            f"non-statute PR requires CI on current main ({len(commits)} newer main commit(s), e.g. {non_statute_candidate[0]})",
        )

    unclassified_drift = sorted(
        p
        for p in drift_files
        if not p.startswith(ISOLATED_STATUTE_PREFIXES)
        and not p.startswith(AUTO_SYNC_GENERATED_PREFIXES)
        and p not in AUTO_SYNC_GENERATED_EXACT
    )
    if unclassified_drift:
        return False, f"main changed unclassified path after checked base ({unclassified_drift[0]})"

    overlap = sorted(_statute_scope_keys(drift_files) & _statute_scope_keys(candidate_paths))
    if overlap:
        return False, f"main changed overlapping statute scope after checked base ({overlap[0]})"

    # Cross-directory Lean imports and shared-statute (`cn_XX_YYY`) dependency isolation check.
    # Directory disjointness alone NEVER proves isolation; fail closed unless verified.
    if _needs_dependency_proof(candidate_paths, drift_files):
        dep = main_drift.get("dependency_proof")
        if not isinstance(dep, dict) or dep.get("verified") is not True:
            reason = str((dep or {}).get("reason") if isinstance(dep, dict) else "") or (
                "cannot prove cross-directory Lean import and statute-ID isolation after main advanced"
            )
            return False, reason

        cand_mods = set(dep.get("candidate_modules") or ())
        cand_imps = set(dep.get("candidate_imports") or ())
        cand_lids = set(dep.get("candidate_law_ids") or ())
        drift_mods = set(dep.get("drift_modules") or ())
        drift_imps = set(dep.get("drift_imports") or ())
        drift_lids = set(dep.get("drift_law_ids") or ())

        for paths, modules in ((candidate_paths, cand_mods), (drift_files, drift_mods)):
            for path in paths:
                if path.endswith(".lean") and lean_path_to_module(path) not in modules:
                    return False, f"dependency proof missing changed Lean module ({path})"

        if not cand_lids or not drift_lids:
            return False, "cannot verify statute-ID isolation (missing law_id in candidate or main drift files)"

        shared_roots = sorted(cand_mods & drift_mods)
        if shared_roots:
            return False, f"candidate and main drift reference the same Lean module ({shared_roots[0]})"

        cand_uses_drift = sorted(cand_imps & drift_mods)
        if cand_uses_drift:
            return False, f"candidate imports main-modified Lean module ({cand_uses_drift[0]})"

        drift_uses_cand = sorted(drift_imps & cand_mods)
        if drift_uses_cand:
            return False, f"main-modified Lean module imports candidate module ({drift_uses_cand[0]})"

        shared_laws = sorted(cand_lids & drift_lids)
        if shared_laws:
            return False, f"main changed another module for the same statute ({shared_laws[0]})"

    return True, ""


def _collect_open_same_repo_bases(prs: Sequence[dict[str, Any]], repo_owner: str) -> set[str]:
    """Return branch names currently targeted as baseRefName by any open PR (excluding main)."""
    bases: set[str] = set()
    for pr in prs:
        base = str(pr.get("baseRefName") or "")
        if base and base != "main":
            bases.add(base)
    return bases


def evaluate_pr(
    pr: dict[str, Any],
    *,
    open_non_main_bases: set[str] | frozenset[str] = frozenset(),
    has_live_child_prs: bool | None = None,
    repo_owner: str = "lean-cn-law",
    required_checks: Sequence[str] = REQUIRED_CHECKS,
    allow_high_impact: bool = True,
    all_file_entries: Sequence[dict[str, Any]] | None = None,
    all_file_paths: Sequence[str] | None = None,
    all_commits: Sequence[dict[str, Any]] | None = None,
    all_check_contexts: Sequence[dict[str, Any]] | None = None,
    workflow_run_meta: dict[str, Any] | None = None,
    extra_annotations: dict[int, list[dict[str, Any]]] | None = None,
    main_drift: dict[str, Any] | None = None,
) -> MergeDecision:
    """Deterministically evaluate whether a PR satisfies every constitutional merge gate."""
    number = int(pr.get("number") or 0)
    title = str(pr.get("title") or "")
    url = str(pr.get("url") or "")
    author = str((pr.get("author") or {}).get("login") or "")
    head_sha = str(pr.get("headRefOid") or "")
    updated_at = str(pr.get("updatedAt") or "")
    reasons: list[str] = []

    def decide(
        *,
        eligible: bool,
        high_impact: bool,
        action: str,
        converged_by: Sequence[str] = (),
        stale_cross: Sequence[str] = (),
        needs_refresh: bool = False,
        ci_created_at: str | None = None,
        ci_run_id: int | None = None,
        ci_base_sha: str | None = None,
    ) -> MergeDecision:
        return MergeDecision(
            number=number,
            title=title,
            url=url,
            author=author,
            head_sha=head_sha,
            updated_at=updated_at,
            eligible=eligible,
            high_impact=high_impact,
            action=action,
            reasons=tuple(reasons),
            converged_by=tuple(sorted(set(converged_by))),
            stale_cross_reviewers=tuple(sorted(set(stale_cross))),
            needs_mergeability_refresh=needs_refresh,
            ci_created_at=ci_created_at,
            ci_workflow_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )

    # Gate 1: Open, non-Draft, targeting main, valid 40-char SHA.
    if pr.get("state") != "OPEN":
        reasons.append(f"state={pr.get('state')}")
        return decide(eligible=False, high_impact=False, action="SKIP")
    if pr.get("isDraft"):
        reasons.append("draft PR")
        return decide(eligible=False, high_impact=False, action="SKIP")
    if pr.get("baseRefName") != "main":
        reasons.append(f"baseRefName={pr.get('baseRefName')} != main")
        return decide(eligible=False, high_impact=False, action="SKIP")
    if not author or not rsi._AUDIT_HEAD_SHA.fullmatch(head_sha):
        reasons.append("missing author or invalid 40-char headRefOid")
        return decide(eligible=False, high_impact=False, action="SKIP")

    # Gate 2: Labels complete & no blocking labels.
    labels_conn = pr.get("labels") or {}
    if (labels_conn.get("pageInfo") or {}).get("hasNextPage") is not False:
        reasons.append("truncated labels list")
        return decide(eligible=False, high_impact=False, action="SKIP")
    labels = {str(item.get("name") or "") for item in labels_conn.get("nodes") or []}
    blocked_labels = sorted(labels & BLOCKING_LABELS)
    if blocked_labels:
        reasons.append(f"blocking labels: {', '.join(blocked_labels)}")
        return decide(eligible=False, high_impact=False, action="SKIP")

    # Gate 3: Complete file inventory (including rename previous_filename) & High-Impact classification.
    paths, files_complete, files_reason = _extract_file_paths(
        pr,
        all_file_entries=all_file_entries,
        all_file_paths=all_file_paths,
    )
    if not files_complete or not paths:
        reasons.append(files_reason or "incomplete or empty changed files list")
        return decide(eligible=False, high_impact=True, action="HOLD_FILES_INCOMPLETE")
    high_impact = any(rsi.is_high_impact_infra_path(p) for p in paths)

    # Gate 4: Complete PR participant identity audit (exclude all commit authors/committers/co-authors).
    participants, incomplete_identity, identity_reason = _extract_pr_participants(pr, all_commits=all_commits)
    if incomplete_identity:
        reasons.append(f"incomplete participant identity: {identity_reason}")
        return decide(eligible=False, high_impact=high_impact, action="HOLD_PARTICIPANT_UNKNOWN")

    # Gate 5: Separate independent positive votes from historical/active objection tracking.
    reviews_conn = pr.get("reviews") or {}
    if (reviews_conn.get("pageInfo") or {}).get("hasPreviousPage") is not False:
        reasons.append("truncated reviews history")
        return decide(eligible=False, high_impact=high_impact, action="SKIP")
    raw_reviews = reviews_conn.get("nodes") or []

    # Use submission time, not API order. Only a strictly later qualified
    # audit of this HEAD by the objector can clear their request.
    timeline: list[tuple[datetime, dict[str, Any]]] = []
    for rev in _filter_trusted_reviews(raw_reviews, frozenset({author.casefold()})):
        submitted = _parse_iso(rev.get("submittedAt"))
        if submitted is None:
            reasons.append("missing or invalid review submission time")
            return decide(eligible=False, high_impact=high_impact, action="SKIP")
        timeline.append((submitted, rev))

    independent_reviews = []
    head_converged_by: set[str] = set()
    head_bare_approved_by: set[str] = set()
    head_requests: dict[str, datetime] = {}
    historical_requests: dict[str, datetime] = {}
    for submitted, rev in sorted(timeline, key=lambda item: item[0]):
        login = rev["author"]["login"]
        key = login.casefold()
        state = rev.get("state")
        oid = str((rev.get("commit") or {}).get("oid") or "")
        verdict, _, hi_ok = rsi._audit_details(str(rev.get("body") or ""), oid)
        blocked = state == "CHANGES_REQUESTED" or verdict in {"CHANGES_REQUIRED", None}
        if blocked:
            requests = head_requests if oid == head_sha else historical_requests
            requests[key] = submitted
        # Keep objections from reviewers who later contributed, but never
        # count their endorsements or allow them to clear their own requests.
        if key in participants or oid != head_sha:
            continue
        independent_reviews.append(rev)
        head_converged_by.discard(login)
        head_bare_approved_by.discard(login)
        if blocked:
            continue
        if verdict == "CONVERGED":
            head_converged_by.add(login)
            if not high_impact or hi_ok:
                for requests in (head_requests, historical_requests):
                    if key in requests and requests[key] < submitted:
                        del requests[key]
        elif state == "APPROVED":
            head_bare_approved_by.add(login)

    # Cross-check against canonical repo_rsi_digest._evaluate_head_reviews on the
    # participant-filtered trusted review subset (automatically inherits #3214 & #3040).
    trusted_node = {
        "headRefOid": head_sha,
        "reviews": {"pageInfo": {"hasPreviousPage": False}, "nodes": independent_reviews},
    }
    rsi_converged, text_converged, _, hi_verified, hi_status, has_objection = rsi._evaluate_head_reviews(
        trusted_node,
        author,
        high_impact_needed=high_impact,
    )

    if head_requests or has_objection:
        reasons.append("active trusted reviewer objection or CHANGES_REQUESTED on HEAD")
        return decide(eligible=False, high_impact=high_impact, action="SKIP")

    if high_impact and not allow_high_impact:
        reasons.append("high-impact auto-merge disabled by flag")
        return decide(
            eligible=False,
            high_impact=True,
            action="HOLD_HIGH_IMPACT",
            converged_by=sorted(head_converged_by),
        )

    if not rsi_converged:
        if high_impact and text_converged and not (hi_verified and hi_status == "VERIFIED"):
            reasons.append(f"high-impact PR requires explicit V2 High-Impact VERIFIED audit (got {hi_status})")
            return decide(
                eligible=False,
                high_impact=True,
                action="HOLD_HIGH_IMPACT",
                converged_by=sorted(head_converged_by),
            )
        if head_bare_approved_by:
            reasons.append(
                f"formal APPROVED by {', '.join(sorted(head_bare_approved_by))} lacks parsed independent VERDICT: CONVERGED on HEAD"
            )
            return decide(eligible=False, high_impact=high_impact, action="HOLD_NEEDS_AUDIT")
        reasons.append("no trusted non-participant parsed VERDICT: CONVERGED on HEAD")
        return decide(eligible=False, high_impact=high_impact, action="SKIP")

    all_positive = sorted(head_converged_by)
    if not all_positive:
        reasons.append("no trusted non-participant parsed VERDICT: CONVERGED on HEAD")
        return decide(eligible=False, high_impact=high_impact, action="SKIP")

    if high_impact and not (hi_verified and hi_status == "VERIFIED"):
        reasons.append(f"high-impact PR requires explicit V2 High-Impact VERIFIED audit (got {hi_status})")
        return decide(eligible=False, high_impact=True, action="HOLD_HIGH_IMPACT", converged_by=all_positive)

    # Gate 6: Unresolved historical CHANGES_REQUESTED safety (including reviewers who later participated).
    stale_cross = sorted(historical_requests)
    if stale_cross:
        reasons.append(f"uncleared historical CHANGES_REQUESTED by reviewer(s): {', '.join(stale_cross)}")
        return decide(
            eligible=False,
            high_impact=high_impact,
            action="HOLD_STALE_CROSS_CR",
            converged_by=all_positive,
            stale_cross=stale_cross,
        )

    # Gate 7: Stacked-PR safety (same-repo branch targeted by another open PR).
    head_owner = str((pr.get("headRepositoryOwner") or {}).get("login") or "")
    head_ref = str(pr.get("headRefName") or "")
    if head_owner.casefold() == repo_owner.casefold():
        if has_live_child_prs is True or head_ref in open_non_main_bases:
            reasons.append(f"stacked child PR targets branch `{head_ref}`")
            return decide(eligible=False, high_impact=high_impact, action="HOLD_STACKED", converged_by=all_positive)

    # Gate 8: Zero unresolved review threads.
    threads_conn = pr.get("reviewThreads") or {}
    if (threads_conn.get("pageInfo") or {}).get("hasNextPage") is not False:
        reasons.append("truncated reviewThreads list")
        return decide(eligible=False, high_impact=high_impact, action="SKIP", converged_by=all_positive)
    unresolved_count = sum(1 for t in threads_conn.get("nodes") or [] if not t.get("isResolved"))
    if unresolved_count > 0:
        reasons.append(f"{unresolved_count} unresolved review thread(s)")
        return decide(eligible=False, high_impact=high_impact, action="SKIP", converged_by=all_positive)

    # Gate 9: Order-independent, pagination-complete, PR-bound required CI checks + Norm-Semantics warning check.
    ci_ok, ci_action, ci_reason, ci_created_at, ci_run_id, ci_base_sha = _evaluate_required_checks(
        pr,
        head_sha,
        required_checks=required_checks,
        all_check_contexts=all_check_contexts,
        workflow_run_meta=workflow_run_meta,
        extra_annotations=extra_annotations,
        require_run_binding=True,
    )
    if not ci_ok:
        reasons.append(ci_reason)
        return decide(
            eligible=False,
            high_impact=high_impact,
            action=ci_action or "HOLD_CI",
            converged_by=all_positive,
            ci_created_at=ci_created_at,
            ci_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )

    # Gate 10: Main-branch drift check since authoritative CI run's checked base.
    drift_ok, drift_reason = _evaluate_main_drift(
        main_drift,
        high_impact=high_impact,
        candidate_paths=paths,
    )
    if not drift_ok:
        reasons.append(drift_reason)
        return decide(
            eligible=False,
            high_impact=high_impact,
            action="HOLD_MAIN_DRIFT",
            converged_by=all_positive,
            ci_created_at=ci_created_at,
            ci_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )

    # Gate 11: Mergeability.
    mergeable = str(pr.get("mergeable") or "UNKNOWN")
    merge_state = str(pr.get("mergeStateStatus") or "UNKNOWN")
    if mergeable == "CONFLICTING" or merge_state == "DIRTY":
        reasons.append(f"merge conflict ({mergeable}/{merge_state})")
        return decide(
            eligible=False,
            high_impact=high_impact,
            action="SKIP",
            converged_by=all_positive,
            ci_created_at=ci_created_at,
            ci_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )
    if mergeable == "UNKNOWN" or merge_state == "UNKNOWN":
        reasons.append(f"mergeability pending recalculation ({mergeable}/{merge_state})")
        return decide(
            eligible=False,
            high_impact=high_impact,
            action="HOLD_MERGEABILITY",
            converged_by=all_positive,
            needs_refresh=True,
            ci_created_at=ci_created_at,
            ci_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )
    if mergeable != "MERGEABLE" or merge_state not in MERGEABLE_STATES:
        reasons.append(f"not cleanly mergeable ({mergeable}/{merge_state})")
        return decide(
            eligible=False,
            high_impact=high_impact,
            action="SKIP",
            converged_by=all_positive,
            ci_created_at=ci_created_at,
            ci_run_id=ci_run_id,
            ci_base_sha=ci_base_sha,
        )

    return decide(
        eligible=True,
        high_impact=high_impact,
        action="MERGE",
        converged_by=all_positive,
        ci_created_at=ci_created_at,
        ci_run_id=ci_run_id,
        ci_base_sha=ci_base_sha,
    )


def rank_candidates(decisions: Sequence[MergeDecision], *, include_pending: bool = False) -> list[MergeDecision]:
    """Fast-track High-Impact converged PRs first, then oldest-updated FIFO."""
    eligible = [d for d in decisions if d.eligible or (include_pending and d.needs_mergeability_refresh)]
    return sorted(eligible, key=lambda d: (0 if d.high_impact else 1, d.updated_at, d.number))


def _is_pre_screen_candidate(pr: dict[str, Any]) -> bool:
    """Fast Stage-1 pre-filter before fetching full commits/files/threads/checks."""
    if pr.get("state") != "OPEN" or pr.get("isDraft") or pr.get("baseRefName") != "main":
        return False
    author = str((pr.get("author") or {}).get("login") or "")
    head_sha = str(pr.get("headRefOid") or "")
    if not author or not rsi._AUDIT_HEAD_SHA.fullmatch(head_sha):
        return False
    labels_conn = pr.get("labels") or {}
    if (labels_conn.get("pageInfo") or {}).get("hasNextPage") is not False:
        return False
    labels = {str(item.get("name") or "") for item in labels_conn.get("nodes") or []}
    if labels & BLOCKING_LABELS:
        return False
    reviews_conn = pr.get("reviews") or {}
    trusted = _filter_trusted_reviews(reviews_conn.get("nodes") or [], frozenset({author.casefold()}))
    if (reviews_conn.get("pageInfo") or {}).get("hasPreviousPage") is True:
        return bool(trusted)
    for rev in trusted:
        if (rev.get("commit") or {}).get("oid") != head_sha:
            continue
        st = str(rev.get("state") or "")
        if st in {"COMMENTED", "APPROVED"}:
            verdict, _, _ = rsi._audit_details(str(rev.get("body") or ""), head_sha)
            if verdict == "CONVERGED" or st == "APPROVED":
                return True
    return False


def _gh_graphql(query: str, variables: dict[str, Any], *, retries: int = 3) -> dict[str, Any]:
    cmd = ["gh", "api", "graphql", "-f", f"query={query}"]
    for k, v in variables.items():
        if v is None:
            continue
        if isinstance(v, int):
            cmd += ["-F", f"{k}={v}"]
        else:
            cmd += ["-f", f"{k}={v}"]
    last_exc: Exception | None = None
    for attempt in range(retries):
        try:
            raw = subprocess.check_output(cmd, text=True, encoding="utf-8", stderr=subprocess.PIPE)
            payload = json.loads(raw)
            if payload.get("errors"):
                raise RuntimeError(f"GraphQL error: {payload['errors']}")
            return payload
        except (subprocess.CalledProcessError, json.JSONDecodeError, RuntimeError) as exc:
            last_exc = exc
            if attempt + 1 < retries:
                time.sleep(1.5 * (attempt + 1))
    assert last_exc is not None
    raise last_exc


def fetch_open_prs(repo: str, max_pages: int = 20) -> list[dict[str, Any]]:
    owner, name = repo.split("/", 1)
    prs: list[dict[str, Any]] = []
    cursor: str | None = None
    for _ in range(max_pages):
        data = _gh_graphql(LIST_OPEN_PRS_QUERY, {"owner": owner, "name": name, "cursor": cursor})
        conn = data["data"]["repository"]["pullRequests"]
        prs.extend(conn["nodes"])
        if not conn["pageInfo"]["hasNextPage"]:
            break
        cursor = conn["pageInfo"]["endCursor"]
    return prs


def fetch_single_pr(repo: str, number: int) -> dict[str, Any]:
    owner, name = repo.split("/", 1)
    data = _gh_graphql(SINGLE_PR_QUERY, {"owner": owner, "name": name, "number": number})
    pr = data["data"]["repository"]["pullRequest"]
    if not pr:
        raise ValueError(f"PR #{number} not found in {repo}")
    return pr


def fetch_all_pr_file_entries(repo: str, number: int) -> list[dict[str, Any]] | None:
    """Fetch complete REST PR file entries including `previous_filename`; None at 3000-file cap."""
    raw = subprocess.check_output(
        ["gh", "api", "--paginate", "--slurp", f"repos/{repo}/pulls/{number}/files"],
        text=True,
        encoding="utf-8",
    )
    pages = json.loads(raw)
    entries: list[dict[str, Any]] = []
    for page in pages:
        if isinstance(page, list):
            for item in page:
                if isinstance(item, dict):
                    entries.append(
                        {
                            "path": str(item.get("filename") or ""),
                            "previous_filename": str(item.get("previous_filename") or ""),
                            "status": str(item.get("status") or ""),
                        }
                    )
    if len(entries) >= REST_FILES_LIMIT:
        return None
    return entries


def fetch_all_pr_file_paths(repo: str, number: int) -> list[str]:
    """Compatibility helper returning both current and previous rename paths."""
    entries = fetch_all_pr_file_entries(repo, number)
    if not entries:
        return []
    paths: set[str] = set()
    for item in entries:
        if item.get("path"):
            paths.add(str(item["path"]))
        if item.get("previous_filename"):
            paths.add(str(item["previous_filename"]))
    return sorted(paths)


def fetch_all_pr_commits(repo: str, number: int) -> list[dict[str, Any]] | None:
    raw = subprocess.check_output(
        ["gh", "api", "--paginate", "--slurp", f"repos/{repo}/pulls/{number}/commits"],
        text=True,
        encoding="utf-8",
    )
    pages = json.loads(raw)
    commits: list[dict[str, Any]] = []
    if not isinstance(pages, list):
        return None
    for page in pages:
        if not isinstance(page, list) or not page or not all(isinstance(item, dict) for item in page):
            return None
        commits.extend(page)
    if len(commits) >= 250:
        return None
    return commits


def fetch_all_head_check_contexts(repo: str, head_sha: str, max_pages: int = 10) -> list[dict[str, Any]] | None:
    """Paginate all statusCheckRollup contexts for a commit via GraphQL; None if truncated."""
    owner, name = repo.split("/", 1)
    contexts: list[dict[str, Any]] = []
    cursor: str | None = None
    for _ in range(max_pages):
        data = _gh_graphql(
            COMMIT_CHECK_CONTEXTS_QUERY,
            {"owner": owner, "name": name, "oid": head_sha, "cursor": cursor},
        )
        obj = data["data"]["repository"]["object"]
        if not obj or obj.get("oid") != head_sha:
            return None
        rollup = obj.get("statusCheckRollup") or {}
        conn = rollup.get("contexts") or {}
        contexts.extend(conn.get("nodes") or [])
        if not (conn.get("pageInfo") or {}).get("hasNextPage"):
            return contexts
        cursor = (conn.get("pageInfo") or {}).get("endCursor")
    return None


def fetch_workflow_run_meta(repo: str, run_id: int) -> dict[str, Any] | None:
    """Fetch REST Actions workflow run metadata for strict PR binding verification."""
    try:
        raw = subprocess.check_output(
            ["gh", "api", f"repos/{repo}/actions/runs/{run_id}"],
            text=True,
            encoding="utf-8",
            stderr=subprocess.PIPE,
        )
        payload = json.loads(raw)
        return payload if isinstance(payload, dict) else None
    except Exception:
        return None


def fetch_check_run_annotations(repo: str, check_run_id: int) -> list[dict[str, Any]] | None:
    """Fetch complete REST check-run annotations when GraphQL annotations are truncated."""
    try:
        raw = subprocess.check_output(
            ["gh", "api", "--paginate", "--slurp", f"repos/{repo}/check-runs/{check_run_id}/annotations"],
            text=True,
            encoding="utf-8",
            stderr=subprocess.PIPE,
        )
        pages = json.loads(raw)
        notes: list[dict[str, Any]] = []
        if not isinstance(pages, list):
            return None
        for page in pages:
            if not isinstance(page, list) or not page or not all(isinstance(item, dict) for item in page):
                return None
            notes.extend(page)
        return notes
    except Exception:
        return None


def fetch_file_text_at_ref(repo: str, path: str, ref: str) -> str | None:
    """Fetch UTF-8 text of a file at an exact commit SHA via GitHub Contents API."""
    try:
        raw = subprocess.check_output(
            ["gh", "api", f"repos/{repo}/contents/{quote(path)}?ref={ref}"],
            text=True,
            encoding="utf-8",
            stderr=subprocess.PIPE,
        )
        payload = json.loads(raw)
        if (not isinstance(payload, dict) or payload.get("encoding") != "base64"
                or payload.get("path") != path or not isinstance(payload.get("content"), str)):
            return None
        content = base64.b64decode("".join(payload["content"].split()), validate=True)
        if len(content) != payload.get("size"):
            return None
        return content.decode("utf-8")
    except Exception:
        return None


def fetch_stacked_child_prs(repo: str, base_ref: str) -> list[int]:
    """Live targeted check for open PRs targeting `base_ref` right before merge."""
    owner, name = repo.split("/", 1)
    data = _gh_graphql(
        CHECK_STACKED_CHILD_PRS_QUERY,
        {"owner": owner, "name": name, "baseRef": base_ref},
    )
    conn = data["data"]["repository"]["pullRequests"]
    nums = [int(n["number"]) for n in (conn.get("nodes") or []) if isinstance(n, dict) and n.get("number")]
    if int(conn.get("totalCount") or 0) > len(nums):
        nums.append(-1)
    return nums


def fetch_main_drift(
    repo: str,
    ci_created_at: str | None,
    *,
    ci_base_sha: str | None = None,
    candidate_paths: Sequence[str] = (),
    head_sha: str | None = None,
    repo_root: Path | None = None,
    source_cache: SourceCache | None = None,
) -> dict[str, Any]:
    """Fetch commits, files, and dependency isolation evidence on `main` since checked base."""
    owner, name = repo.split("/", 1)
    try:
        data = _gh_graphql(MAIN_HISTORY_QUERY, {"owner": owner, "name": name})
        target = (data["data"]["repository"].get("defaultBranchRef") or {}).get("target") or {}
        main_oid = str(target.get("oid") or "")
        history = target.get("history") or {}
        nodes = list(history.get("nodes") or [])
    except Exception as exc:
        return {"complete": False, "reason": f"failed to query main history: {exc}", "commits": [], "files": []}

    if not rsi._AUDIT_HEAD_SHA.fullmatch(main_oid) or not nodes:
        return {"complete": False, "reason": "empty main history response", "commits": [], "files": []}

    base_oid = ""
    drift_commits: list[dict[str, Any]] = []
    if ci_base_sha and rsi._AUDIT_HEAD_SHA.fullmatch(ci_base_sha):
        if ci_base_sha == main_oid:
            return {"complete": True, "commits": [], "files": [], "base_oid": ci_base_sha, "main_oid": main_oid}
        base_oid = ci_base_sha
    else:
        ci_dt = _parse_iso(ci_created_at)
        if ci_dt is None:
            return {
                "complete": False,
                "reason": "missing both CI base SHA and workflowRun createdAt",
                "commits": [],
                "files": [],
            }
        cutoff = ci_dt - timedelta(seconds=MAIN_DRIFT_SAFETY_WINDOW_SECONDS)
        reached_before_cutoff = False
        for node in nodes:
            dt = _parse_iso(node.get("committedDate"))
            if dt is None:
                return {"complete": False, "reason": "main commit missing committedDate", "commits": [], "files": []}
            if dt >= cutoff:
                drift_commits.append(node)
            else:
                reached_before_cutoff = True
                break
        if not drift_commits:
            return {"complete": True, "commits": [], "files": [], "main_oid": main_oid}
        if not reached_before_cutoff or len(drift_commits) > MAX_MAIN_DRIFT_COMMITS:
            return {
                "complete": False,
                "reason": f"main advanced by >{MAX_MAIN_DRIFT_COMMITS} commits since CI",
                "commits": drift_commits,
                "files": [],
                "main_oid": main_oid,
            }
        oldest = drift_commits[-1]
        parents = ((oldest.get("parents") or {}).get("nodes")) or []
        base_oid = str((parents[0] or {}).get("oid") or "") if parents else ""
        if not base_oid:
            return {
                "complete": False,
                "reason": "oldest main drift commit has no parent",
                "commits": drift_commits,
                "files": [],
            }

    try:
        raw = subprocess.check_output(
            ["gh", "api", f"repos/{repo}/compare/{base_oid}...{main_oid}"],
            text=True,
            encoding="utf-8",
            stderr=subprocess.PIPE,
        )
        cmp_data = json.loads(raw)
    except Exception as exc:
        return {"complete": False, "reason": f"compare API failed for main drift: {exc}", "commits": [], "files": []}

    status = str(cmp_data.get("status") or "")
    ahead_by = int(cmp_data.get("ahead_by") or 0)
    if status == "identical" and ahead_by == 0:
        return {"complete": True, "commits": [], "files": [], "base_oid": base_oid, "main_oid": main_oid}
    if status != "ahead" or not 0 < ahead_by <= MAX_MAIN_DRIFT_COMMITS:
        return {
            "complete": False,
            "reason": f"main drift compare status={status} ahead_by={ahead_by} exceeds safe limit",
            "commits": [],
            "files": [],
            "base_oid": base_oid,
            "main_oid": main_oid,
        }

    files_list = cmp_data.get("files")
    if not isinstance(files_list, list) or len(files_list) >= COMPARE_FILES_LIMIT:
        return {
            "complete": False,
            "reason": f"main drift compare file list missing or hit {COMPARE_FILES_LIMIT}-file cap",
            "commits": [],
            "files": [],
            "base_oid": base_oid,
            "main_oid": main_oid,
        }

    file_set: set[str] = set()
    for item in files_list:
        if not isinstance(item, dict) or not item.get("filename"):
            return {"complete": False, "reason": "missing main drift filename", "commits": [], "files": []}
        previous = item.get("previous_filename")
        if str(item.get("status")).upper() in {"RENAMED", "COPIED"} and not previous:
            return {"complete": False, "reason": "missing main drift previous_filename", "commits": [], "files": []}
        file_set.add(str(item["filename"]))
        if previous:
            file_set.add(str(previous))

    cmp_commits = [
        {
            "oid": str(c.get("sha") or ""),
            "committedDate": str(((c.get("commit") or {}).get("committer") or {}).get("date") or ""),
        }
        for c in (cmp_data.get("commits") or [])
        if isinstance(c, dict)
    ]
    sorted_files = sorted(file_set)

    dep_proof: dict[str, Any] | None = None
    if _needs_dependency_proof(candidate_paths, sorted_files):
        # Re-read main on every evaluation. Only immutable source blobs are
        # reusable across PRs. Neither checkout contents nor a previous proof
        # are evidence for a new (head, main) pair.
        cache = source_cache if source_cache is not None else {}

        def read_at(ref: str, path: str) -> str | None:
            key = (repo, ref, path)
            if key not in cache:
                text = None
                if repo_root and (repo_root / ".git").exists():
                    # Use only blobs identified by the requested commit, even in a shallow checkout.
                    # Never fall back to the working tree, even on a fetch failure.
                    blob = subprocess.run(
                        ["git", "--no-replace-objects", "cat-file", "blob", f"{ref}:{path}"],
                        cwd=repo_root, capture_output=True, env={**os.environ, "GIT_NO_LAZY_FETCH": "1"},
                    )
                    if blob.returncode == 0:
                        text = blob.stdout.decode("utf-8")
                if text is None:
                    text = fetch_file_text_at_ref(repo, path, ref)
                if text is None:
                    return None
                cache[key] = text
            return cache[key]

        if not head_sha or not rsi._AUDIT_HEAD_SHA.fullmatch(head_sha):
            dep_proof = {"verified": False, "reason": "missing candidate head SHA"}
        else:
            dep_proof = build_dependency_proof(
                candidate_paths=candidate_paths,
                drift_files=sorted_files,
                read_candidate=lambda path: read_at(head_sha, path),
                read_drift=lambda path: read_at(main_oid, path),
            )

    return {
        "complete": True,
        "commits": cmp_commits or [{"oid": main_oid, "committedDate": ""}],
        "files": sorted_files,
        "base_oid": base_oid,
        "main_oid": main_oid,
        "dependency_proof": dep_proof,
    }


def _hydrate_and_evaluate(
    repo: str,
    pr: dict[str, Any],
    *,
    open_non_main_bases: set[str] | frozenset[str],
    repo_owner: str,
    allow_high_impact: bool,
    live_child_check: bool = False,
    drift_cache: SourceCache | None = None,
    run_meta_cache: dict[int, dict[str, Any] | None] | None = None,
    repo_root: Path | None = ROOT,
) -> MergeDecision:
    """Hydrate paginated files/commits/checks/annotations, run binding, live child PRs, and main drift."""
    number = int(pr.get("number") or 0)
    head_sha = str(pr.get("headRefOid") or "")

    files_conn = pr.get("files") or {}
    gql_nodes = list(files_conn.get("nodes") or [])
    expected_files = pr.get("changedFiles")
    needs_rest_files = (
        (files_conn.get("pageInfo") or {}).get("hasNextPage") is not False
        or (isinstance(expected_files, int) and len(gql_nodes) != expected_files)
        or any(
            str((n or {}).get("changeType") or "").upper() in {"", "RENAMED", "COPIED"}
            for n in gql_nodes
        )
    )
    extra_file_entries: list[dict[str, Any]] | None = None
    if needs_rest_files:
        fetched_entries = fetch_all_pr_file_entries(repo, number)
        extra_file_entries = fetched_entries if fetched_entries is not None else []

    commits_conn = pr.get("commits") or {}
    extra_commits = (
        fetch_all_pr_commits(repo, number)
        if (commits_conn.get("pageInfo") or {}).get("hasNextPage")
        else None
    )

    extra_checks: list[dict[str, Any]] | None = None
    head_nodes = (pr.get("headCommit") or {}).get("nodes") or []
    if head_nodes:
        rollup = (head_nodes[-1].get("commit") or {}).get("statusCheckRollup") or {}
        if ((rollup.get("contexts") or {}).get("pageInfo") or {}).get("hasNextPage"):
            extra_checks = fetch_all_head_check_contexts(repo, head_sha)

    has_live_child: bool | None = None
    if live_child_check:
        head_owner = str((pr.get("headRepositoryOwner") or {}).get("login") or "")
        head_ref = str(pr.get("headRefName") or "")
        if head_owner.casefold() == repo_owner.casefold() and head_ref:
            try:
                child_nums = fetch_stacked_child_prs(repo, head_ref)
                has_live_child = bool(child_nums)
            except Exception:
                has_live_child = True

    # First locate the uniquely newest canonical PR workflow run so we can verify PR binding and annotations.
    prelim_ok, _, _, ci_created_at, ci_run_id, _ = _evaluate_required_checks(
        pr,
        head_sha,
        all_check_contexts=extra_checks,
        require_run_binding=False,
    )
    workflow_run_meta: dict[str, Any] | None = None
    if ci_run_id is not None:
        if run_meta_cache is not None and ci_run_id in run_meta_cache:
            workflow_run_meta = run_meta_cache[ci_run_id]
        else:
            workflow_run_meta = fetch_workflow_run_meta(repo, ci_run_id)
            if run_meta_cache is not None:
                run_meta_cache[ci_run_id] = workflow_run_meta

    # Hydrate any truncated annotations on required check runs in the latest run.
    extra_annotations: dict[int, list[dict[str, Any]]] = {}
    all_ctx_list = extra_checks
    if all_ctx_list is None and head_nodes:
        rollup = (head_nodes[-1].get("commit") or {}).get("statusCheckRollup") or {}
        all_ctx_list = list((rollup.get("contexts") or {}).get("nodes") or [])
    for ctx in all_ctx_list or ():
        if not isinstance(ctx, dict) or ctx.get("name") not in REQUIRED_CHECKS:
            continue
        ann = ctx.get("annotations")
        if isinstance(ann, dict) and (ann.get("pageInfo") or {}).get("hasNextPage") is True:
            cid = ctx.get("databaseId")
            if isinstance(cid, int) and not isinstance(cid, bool):
                notes = fetch_check_run_annotations(repo, cid)
                if notes is not None:
                    extra_annotations[cid] = notes

    ci_ok, _, _, _, _, ci_base_sha = _evaluate_required_checks(
        pr,
        head_sha,
        all_check_contexts=extra_checks,
        workflow_run_meta=workflow_run_meta,
        extra_annotations=extra_annotations or None,
        require_run_binding=True,
    )

    candidate_paths, files_ok, _ = _extract_file_paths(pr, all_file_entries=extra_file_entries)

    main_drift: dict[str, Any] | None = None
    if (ci_ok or prelim_ok) and (ci_base_sha or ci_created_at):
        main_drift = fetch_main_drift(
            repo,
            ci_created_at,
            ci_base_sha=ci_base_sha,
            candidate_paths=candidate_paths if files_ok else (),
            head_sha=head_sha,
            repo_root=repo_root,
            source_cache=drift_cache,
        )

    return evaluate_pr(
        pr,
        open_non_main_bases=open_non_main_bases,
        has_live_child_prs=has_live_child,
        repo_owner=repo_owner,
        allow_high_impact=allow_high_impact,
        all_file_entries=extra_file_entries,
        all_commits=extra_commits,
        all_check_contexts=extra_checks,
        workflow_run_meta=workflow_run_meta,
        extra_annotations=extra_annotations or None,
        main_drift=main_drift,
    )


def _refresh_fresh_decision(
    repo: str,
    number: int,
    *,
    expected_head: str,
    open_non_main_bases: set[str] | frozenset[str],
    repo_owner: str,
    allow_high_impact: bool,
    attempts: int = 4,
    sleep_fn: Any = None,
) -> MergeDecision:
    """Re-fetch PR, live child PRs, run binding, and live main drift right before merge/retry."""
    decision: MergeDecision | None = None
    sleeper = sleep_fn or time.sleep
    for attempt in range(attempts):
        fresh_pr = fetch_single_pr(repo, number)
        decision = _hydrate_and_evaluate(
            repo,
            fresh_pr,
            open_non_main_bases=open_non_main_bases,
            repo_owner=repo_owner,
            allow_high_impact=allow_high_impact,
            live_child_check=True,
            drift_cache=None,
            run_meta_cache=None,
        )
        if decision.head_sha != expected_head or decision.number != number or not decision.needs_mergeability_refresh:
            return decision
        if attempt + 1 < attempts:
            sleeper(1.5 + attempt)
    assert decision is not None
    return decision


def _is_transient_merge_error(msg: str) -> bool:
    low = msg.casefold()
    return any(tok in low for tok in TRANSIENT_MERGE_ERRORS)


def execute_squash_merge(repo: str, number: int, head_sha: str) -> tuple[bool, str]:
    proc = subprocess.run(
        [
            "gh",
            "pr",
            "merge",
            str(number),
            "-R",
            repo,
            "--squash",
            "--match-head-commit",
            head_sha,
        ],
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    msg = (proc.stdout + "\n" + proc.stderr).strip()
    return proc.returncode == 0, msg


def render_markdown_summary(
    *,
    repo: str,
    dry_run: bool,
    scanned: int,
    decisions: Sequence[MergeDecision],
    merged: Sequence[tuple[int, str]],
    failed: Sequence[tuple[int, str]],
    summary_limit: int = 25,
) -> str:
    ranked = rank_candidates(decisions)
    held_ci = [d for d in decisions if d.action == "HOLD_CI"]
    pending = [d for d in decisions if d.needs_mergeability_refresh]
    held_manual = [d for d in decisions if d.action == "HOLD_MANUAL_REVIEW"]
    held_drift = [d for d in decisions if d.action == "HOLD_MAIN_DRIFT"]
    held_files = [d for d in decisions if d.action == "HOLD_FILES_INCOMPLETE"]
    held_audit = [d for d in decisions if d.action == "HOLD_NEEDS_AUDIT"]
    held_part = [d for d in decisions if d.action == "HOLD_PARTICIPANT_UNKNOWN"]
    held_cross = [d for d in decisions if d.action == "HOLD_STALE_CROSS_CR"]
    held_hi = [d for d in decisions if d.action == "HOLD_HIGH_IMPACT"]
    held_stack = [d for d in decisions if d.action == "HOLD_STACKED"]

    lines = [
        f"## Converged PR Candidate Summary ({repo})",
        "",
        f"- Mode: **{'READ-ONLY REPORT' if dry_run else 'APPLY'}**",
        f"- Open PRs scanned: **{scanned}**",
        f"- Eligible converged PRs (fast-track first): **{len(ranked)}**",
        f"- Merged this run: **{len(merged)}** (failed/skipped on live re-check: {len(failed)})",
        (
            f"- Held — CI: {len(held_ci)} | mergeability: {len(pending)} | manual review warning: {len(held_manual)} | "
            f"main drift: {len(held_drift)} | files incomplete: {len(held_files)} | "
            f"needs parsed audit: {len(held_audit)} | participant identity: {len(held_part)} | "
            f"historical CR: {len(held_cross)} | high-impact: {len(held_hi)} | stacked: {len(held_stack)}"
        ),
        "",
    ]
    if merged:
        lines.append("### Merged PRs")
        for num, sha in merged:
            lines.append(f"- #{num} (`{sha[:10]}`)")
        lines.append("")
    if failed:
        lines.append("### Merge Failures / Re-check Holds")
        for num, err in failed:
            lines.append(f"- #{num}: {err[:220]}")
        lines.append("")
    if ranked and dry_run and summary_limit > 0:
        lines.append(f"### Eligible Queue (Top {summary_limit})")
        for d in ranked[:summary_limit]:
            tag = "[FAST-TRACK HIGH-IMPACT]" if d.high_impact else "[STANDARD]"
            lines.append(
                f"- {tag} #{d.number} (`{d.head_sha[:8]}`) by `@{d.author}`, converged by {', '.join(d.converged_by)} — {d.title}"
            )
        lines.append("")
    for heading, bucket in (
        ("Held for Mergeability Recalculation", pending),
        ("Held for High-Impact Maintainer Merge", held_hi),
        ("Held for Norm-Semantics Independent Review Warning", held_manual),
        ("Held for Main-Branch Drift / Dependency Re-Verification", held_drift),
        ("Held for Incomplete File or Rename Inventory", held_files),
        ("Held for Structured Independent Audit", held_audit),
        ("Held for Incomplete Participant Identity", held_part),
        ("Held for Unresolved Historical CR Verification", held_cross),
    ):
        if bucket:
            lines.append(f"### {heading}")
            for d in bucket[:20]:
                reason = "; ".join(d.reasons)
                lines.append(f"- #{d.number} (`{d.head_sha[:8]}`): {reason}")
            lines.append("")
    return "\n".join(lines)


def _flush_outputs(
    *,
    repo: str,
    dry_run: bool,
    scanned_count: int,
    candidate_count: int,
    decisions: Sequence[MergeDecision],
    ranked: Sequence[MergeDecision],
    merged: Sequence[tuple[int, str]],
    failed: Sequence[tuple[int, str]],
    summary_md: Path | None,
    github_output: Path | None,
    json_out: Path | None,
    print_stdout: bool = True,
    summary_limit: int = 25,
) -> None:
    md = render_markdown_summary(
        repo=repo,
        dry_run=dry_run,
        scanned=scanned_count,
        decisions=decisions,
        merged=merged,
        failed=failed,
        summary_limit=summary_limit,
    )
    if print_stdout:
        print(md)
    if summary_md:
        summary_md.parent.mkdir(parents=True, exist_ok=True)
        summary_md.write_text(md + "\n", encoding="utf-8", newline="\n")
    if github_output:
        github_output.parent.mkdir(parents=True, exist_ok=True)
        with github_output.open("a", encoding="utf-8", newline="\n") as fh:
            fh.write(f"merged_count={len(merged)}\n")
    if json_out:
        json_out.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "repo": repo,
            "dry_run": dry_run,
            "scanned": scanned_count,
            "prescreened": candidate_count,
            "merged": [{"number": n, "head_sha": s} for n, s in merged],
            "failed": [{"number": n, "error": e} for n, e in failed],
            "eligible": [dataclasses.asdict(d) for d in ranked],
            "held": [dataclasses.asdict(d) for d in decisions if d.action.startswith("HOLD_")],
        }
        json_out.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")


def _pin_candidate(candidate: MergeDecision, refreshed: MergeDecision) -> MergeDecision:
    if (candidate.number, candidate.head_sha) == (refreshed.number, refreshed.head_sha):
        return refreshed
    return dataclasses.replace(
        refreshed, eligible=False, needs_mergeability_refresh=False, action="HOLD_HEAD_CHANGED",
        reasons=("PR or HEAD changed since initial selection; rescan required",),
    )


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("--repo", default=DEFAULT_REPO, help=f"Target owner/repo (default: {DEFAULT_REPO})")
    parser.add_argument("--pr", type=int, default=None, help="Inspect or merge one specific PR number")
    parser.add_argument("--apply", action="store_true", help="Actually execute squash merges (default is read-only)")
    parser.add_argument("--max-merges", type=int,
                        help="Maximum PRs to merge (default: 10) or highlight in a read-only summary (default: 25)")
    parser.add_argument("--no-high-impact", action="store_true", help="Hold High-Impact PRs instead of auto-merging them")
    parser.add_argument("--json-out", type=Path, default=None, help="Optional JSON report path")
    parser.add_argument("--summary-md", type=Path, default=None, help="Optional Markdown summary path")
    parser.add_argument("--github-output", type=Path, default=None, help="Optional GITHUB_OUTPUT path to emit merged_count")
    args = parser.parse_args(argv)
    if args.max_merges is None:
        args.max_merges = 10 if args.apply else 25

    repo_owner = args.repo.split("/", 1)[0]
    all_open = fetch_open_prs(args.repo)
    open_non_main_bases = _collect_open_same_repo_bases(all_open, repo_owner)

    if args.pr is not None:
        candidate_nums = [args.pr]
        scanned_count = 1
    else:
        candidate_nums = [int(pr["number"]) for pr in all_open if _is_pre_screen_candidate(pr)]
        scanned_count = len(all_open)

    drift_cache: SourceCache = {}
    run_meta_cache: dict[int, dict[str, Any] | None] = {}
    decisions: list[MergeDecision] = []
    for num in candidate_nums:
        pr = fetch_single_pr(args.repo, num)
        decisions.append(
            _hydrate_and_evaluate(
                args.repo,
                pr,
                open_non_main_bases=open_non_main_bases,
                repo_owner=repo_owner,
                allow_high_impact=not args.no_high_impact,
                live_child_check=False,
                drift_cache=drift_cache,
                run_meta_cache=run_meta_cache,
            )
        )

    latest = {d.number: d for d in decisions}
    merged: list[tuple[int, str]] = []
    failed: list[tuple[int, str]] = []
    write_failures = 0

    try:
        if args.apply:
            # Only the live recheck may promote a pending candidate.
            for cand in rank_candidates(decisions, include_pending=True):
                if len(merged) >= args.max_merges:
                    break
                fresh_dec = _refresh_fresh_decision(
                    args.repo,
                    cand.number,
                    expected_head=cand.head_sha,
                    open_non_main_bases=open_non_main_bases,
                    repo_owner=repo_owner,
                    allow_high_impact=not args.no_high_impact,
                )
                fresh_dec = _pin_candidate(cand, fresh_dec)
                latest[cand.number] = fresh_dec
                if not fresh_dec.eligible or fresh_dec.needs_mergeability_refresh:
                    failed.append(
                        (cand.number, f"skipped on live re-check ({fresh_dec.action}): {', '.join(fresh_dec.reasons)}")
                    )
                    continue
                ok, msg = execute_squash_merge(args.repo, cand.number, cand.head_sha)
                if not ok and _is_transient_merge_error(msg):
                    time.sleep(2.0)
                    fresh_dec = _refresh_fresh_decision(
                        args.repo,
                        cand.number,
                        expected_head=cand.head_sha,
                        open_non_main_bases=open_non_main_bases,
                        repo_owner=repo_owner,
                        allow_high_impact=not args.no_high_impact,
                    )
                    fresh_dec = _pin_candidate(cand, fresh_dec)
                    latest[cand.number] = fresh_dec
                    if fresh_dec.eligible and not fresh_dec.needs_mergeability_refresh:
                        ok, msg = execute_squash_merge(args.repo, cand.number, cand.head_sha)
                    else:
                        ok = False
                        msg = f"aborted on retry re-check ({fresh_dec.action}): {', '.join(fresh_dec.reasons)}"
                if ok:
                    merged.append((fresh_dec.number, fresh_dec.head_sha))
                else:
                    failed.append((fresh_dec.number, msg))
                    write_failures += 1
    finally:
        # Always flush merged_count and reports even if a later candidate raises mid-batch.
        decisions = list(latest.values())
        _flush_outputs(
            repo=args.repo,
            dry_run=not args.apply,
            scanned_count=scanned_count,
            candidate_count=len(candidate_nums),
            decisions=decisions,
            ranked=rank_candidates(decisions),
            merged=merged,
            failed=failed,
            summary_md=args.summary_md,
            github_output=args.github_output,
            json_out=args.json_out,
            print_stdout=True,
            summary_limit=args.max_merges,
        )
    return 1 if write_failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
