#!/usr/bin/env python3
"""Read-only work brief from the roadmap, review portal and optional GitHub queues."""
from __future__ import annotations

import argparse
from collections import defaultdict
import json
import re
import secrets
import sys

import build_review
from repo_rsi_digest import API_BASE, DEFAULT_REPO, _gh_request, _resolve_github_token

ROOT = build_review.ROOT
BOARD = "https://github.com/orgs/lean-cn-law/projects/1"


def milestones(text):
    """Keep the roadmap as the source of open milestone work."""
    section = None
    for line, raw in enumerate(text.splitlines(), 1):
        if raw.startswith("#"):
            heading = re.match(r"^#### (M\d+\.\d+)", raw)
            section = heading[1] if heading else None
        if section and raw.startswith("- [ ] "):
            yield {"milestone": section, "line": line, "task": raw[6:].strip("*").split("**")[0]}


def priority(row):
    kinds = {link["kind"] for link in row.get("links", [])}
    return (row.get("status") == "reopened", "objection" in kinds, bool(row.get("high")))


def batches(groups, seed, focus=""):
    """One shortlist per question type. Never infer a legal conclusion or a vacant task."""
    for kind, rows in zip(build_review.GROUP_NAMES, groups, strict=True):
        by_law = defaultdict(list)
        for row in rows:
            if not build_review.available(row, focus):
                continue
            law = row["title"].split("》", 1)[0].lstrip("《")
            by_law[law].append(row)
        if not by_law:
            continue
        # Vary equally suitable batches across simultaneous sessions. Keep related
        # objections together and preserve the same choice when replaying a seed.
        def rank(law):
            items = by_law[law]
            reopened, objection, high = max(map(priority, items))
            return reopened, objection, len(items) > 1, high, build_review.digest(seed + law)

        law = max(by_law, key=rank)
        items = sorted(by_law[law], key=priority, reverse=True)
        examples = []
        for row in items[:3]:
            title = row["title"]
            if row.get("sides"):
                title += " " + " / ".join(side["label"] for side in row["sides"])
            proofs = sorted({part["proof"] for part in [row, *row.get("other", [])] if part.get("proof")})
            examples.append({
                "title": title, "id": row["id"], "status": row.get("status", "pending"),
                "proof_files": proofs, "history": [f"{link['kind']} {link['source']}" for link in row.get("links", [])],
                "url": f"https://lean-cn-law.com/review.html#{row['id']}",
            })
        yield {"kind": kind, "law": law, "count": len(items), "examples": examples}


# Read links and routing metadata only. Retrieve the full selected thread separately.
_OWNER, _NAME = DEFAULT_REPO.split("/")
_REPOSITORY = f'repository(owner:"{_OWNER}", name:"{_NAME}")'
_PROJECT = f'organization(login:"{_OWNER}") {{ projectV2(number:1)'
_QUERIES = {
    "issues": ("issues(states:OPEN,", "assignees { totalCount } labels(first:20) { nodes { name } }"),
    "prs": ("pullRequests(states:OPEN,", """isDraft headRefOid
        reviews(last:1, states:[CHANGES_REQUESTED]) { nodes { url } }"""),
    "discussions": ("discussions(orderBy:{field:UPDATED_AT,direction:DESC},", "closed isAnswered"),
    "project": ("items(", """
        fullDatabaseId isArchived updatedAt
        status: fieldValueByName(name:"Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
        track: fieldValueByName(name:"Track") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
        content {
          __typename
          ... on Issue { title url state assignees { totalCount } }
          ... on DraftIssue { title assignees { totalCount } }
          ... on PullRequest { title url state isDraft }
        }
    """),
}


def fetch_queue(source, token):
    project = source == "project"
    connection, fields = _QUERIES[source]
    if not project:
        fields += " title url updatedAt comments(last:1) { totalCount nodes { url } }"
    query = "query($cursor:String) { " + (_PROJECT if project else _REPOSITORY) + " { items: " + connection + """
      first:50, after:$cursor) {
        totalCount pageInfo { hasNextPage endCursor }
        nodes { """ + fields + """ }
      }
    } }""" + ("}" if project else "")
    nodes, seen = [], set()
    cursor = None
    while True:
        result, _ = _gh_request("POST", f"{API_BASE}/graphql", token,
                                {"query": query, "variables": {"cursor": cursor}})
        if result.get("errors"):
            raise ValueError("incomplete GraphQL response")
        data = result["data"]
        page = (data["organization"]["projectV2"] if project else data["repository"])["items"]
        nodes.extend(page["nodes"])
        info = page["pageInfo"]
        if not info["hasNextPage"]:
            break
        cursor = info["endCursor"]
        if not cursor or cursor in seen:
            raise ValueError("invalid pagination")
        seen.add(cursor)
    key = "fullDatabaseId" if project else "url"
    if len({node[key] for node in nodes}) != len(nodes) or len(nodes) != page["totalCount"]:
        raise ValueError("queue changed during scan")
    return nodes


def summarize(source, nodes):
    active = []
    for node in nodes:
        if source == "project":
            item = node["content"]
            status = (node["status"] or {}).get("name")
            if not item or item["__typename"] == "REDACTED" or not node["fullDatabaseId"]:
                raise ValueError("inaccessible card")
            if node["isArchived"] or status == "Done / 已完成":
                continue
            active.append({**item, "status": status, "track": (node["track"] or {}).get("name"),
                           "updatedAt": node["updatedAt"], "card": f"{BOARD}?pane=issue&itemId={node['fullDatabaseId']}"})
        elif not node.get("closed"):
            active.append(node)
    return {"scanned": len(nodes), "active": active}


def community(token):
    queues = {}
    for source in _QUERIES:
        try:
            if not token:
                raise ValueError("authentication unavailable")
            queues[source] = summarize(source, fetch_queue(source, token))
        except (RuntimeError, OSError, ValueError, KeyError, TypeError, AttributeError):
            queues[source] = {"unavailable": True}
    return queues


def concise(brief, focus):
    yield f"docs/ROADMAP.md • seed {brief['seed']}"
    for item in brief["roadmap"]:
        yield f"L{item['line']} {item['milestone']} {item['task']}"
    for batch in brief["batches"]:
        yield f"{batch['kind']} · {batch['law']} ({batch['count']})"
        for item in batch["examples"]:
            yield "  " + " ".join([item["title"], item["url"], *item["proof_files"], *item["history"]])
    if brief["github"] == "offline":
        yield "GitHub offline"
    else:
        for source, feed in brief["github"].items():
            if feed.get("unavailable"):
                yield f"{source} unavailable"
                continue
            rows = feed["active"]
            hits = [r for r in rows if focus.casefold() in r["title"].casefold()]
            yield f"{source} • {feed['scanned']} scanned / {len(rows)} active / {len(hits)} shown"
            for row in hits:
                line = [row.get("card") or row["url"], row["title"]]
                if row.get("isDraft"):
                    line.append("Draft PR")
                if row.get("status"):
                    line.append(row["status"])
                if row.get("assignees", {}).get("totalCount"):
                    line.append("assigned")
                if row.get("reviews", {}).get("nodes"):
                    line.append("past change request " + row["reviews"]["nodes"][0]["url"])
                yield "  " + " · ".join(line)
    yield brief["next"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--live", action="store_true", help="Also read Projects, Discussions, issues and PRs")
    parser.add_argument("--json", action="store_true", help="Include full queue metadata, regardless of title filter")
    parser.add_argument("--focus", default="", help="Filter examples by department/title/ID and GitHub rows by title")
    parser.add_argument("--seed", help="Replay a selection on the same inputs")
    args = parser.parse_args()
    seed = args.seed or secrets.token_hex(4)
    data = build_review.collect()
    brief = {
        "roadmap": list(milestones((ROOT / "docs/ROADMAP.md").read_text(encoding="utf-8"))),
        "seed": seed, "batches": list(batches(data["groups"], seed, args.focus)),
        "github": community(_resolve_github_token()) if args.live else "offline",
        "next": "Check scope, current claims, replies, PR diffs and main before choosing. Missing data is unknown.",
    }
    text = json.dumps(brief, ensure_ascii=False) if args.json else "\n".join(concise(brief, args.focus))
    sys.stdout.buffer.write((text + "\n").encode("utf-8"))


if __name__ == "__main__":
    main()
