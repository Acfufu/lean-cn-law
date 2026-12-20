"""Read-only, post-merge evidence check for high-impact self-merges.

Pass PR numbers explicitly. Only public Review evidence is considered. Missing
evidence calls for human verification of exceptions, never an automatic verdict.
"""

from __future__ import annotations

import argparse
import json
import subprocess
from datetime import datetime

import repo_rsi_digest as rsi

QUERY = """
query($number:Int!) {
  repository(owner:"lean-cn-law", name:"lean-cn-law") {
    pullRequest(number:$number) {
      number url mergedAt headRefOid author { login } mergedBy { login }
      files(first:100) { nodes { path } pageInfo { hasNextPage } }
      reviews(last:100) {
        pageInfo { hasPreviousPage }
        nodes {
          author { login __typename } commit { oid } state body submittedAt updatedAt url
        }
      }
    }
  }
}
"""


def timestamp(value: str) -> datetime:
    result = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if result.tzinfo is None:
        raise ValueError("Missing timezone")
    return result


def classify(pr: dict) -> dict:
    """Evaluate the pre-merge subset only, retaining the evidence links for replay."""
    row = {key: pr.get(key) for key in ("number", "url", "headRefOid", "mergedAt")}
    if not pr["mergedAt"]:
        return dict(row, status="NOT_MERGED")
    author = (pr.get("author") or {}).get("login")
    merger = (pr.get("mergedBy") or {}).get("login")
    if not author or not merger or not rsi._AUDIT_HEAD_SHA.fullmatch(pr.get("headRefOid") or ""):
        return dict(row, status="INCOMPLETE")
    if author.casefold() != merger.casefold():
        return dict(row, status="NOT_SELF_MERGED")
    files = pr.get("files") or {}
    nodes = files.get("nodes")
    if not isinstance(nodes, list) or any(
        not isinstance(item, dict) or not isinstance(item.get("path"), str) or not item["path"]
        for item in nodes
    ):
        return dict(row, status="INCOMPLETE")
    paths = [item["path"] for item in nodes]
    matched = [path for path in paths if rsi.is_high_impact_infra_path(path)]
    if not matched:
        complete = paths and files.get("pageInfo", {}).get("hasNextPage") is False
        return dict(row, status="OUT_OF_SCOPE" if complete else "INCOMPLETE")
    row["examplePath"] = matched[0]
    reviews = pr.get("reviews") or {}
    if (reviews.get("pageInfo", {}).get("hasPreviousPage") is not False
            or not isinstance(reviews.get("nodes"), list)):
        return dict(row, status="INCOMPLETE")
    merged = timestamp(pr["mergedAt"])
    before = []
    for review in reviews["nodes"]:
        if not isinstance(review, dict) or not review.get("state"):
            return dict(row, status="INCOMPLETE")
        if review["state"] == "PENDING":
            continue
        if not review.get("submittedAt"):
            return dict(row, status="INCOMPLETE")
        submitted = timestamp(review["submittedAt"])
        if submitted > merged:
            continue
        if (submitted == merged or not review.get("url") or not review.get("updatedAt")
                or timestamp(review["updatedAt"]) >= merged or review["state"] == "DISMISSED"
                or not (review.get("author") or {}).get("login")
                or not (review.get("commit") or {}).get("oid")):
            return dict(row, status="INCOMPLETE")
        before.append(review)
    row["reviewsBeforeMerge"] = [r["url"] for r in before]
    if not before:
        return dict(row, status="NO_PREMERGE_REVIEW")
    node = dict(pr, reviews=dict(reviews, nodes=before))
    audit = rsi._evaluate_head_reviews(node, author, high_impact_needed=True)
    return dict(row, status="EVIDENCE_FOUND" if audit[4] == "VERIFIED" else "CHECK_EVIDENCE")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("numbers", type=int, nargs="+")
    for number in dict.fromkeys(parser.parse_args().numbers):
        response = json.loads(subprocess.check_output(
            ["gh", "api", "graphql", "-f", "query=" + QUERY, "-F", f"number={number}"]))
        if response.get("errors"):
            raise ValueError(f"Incomplete GitHub response for #{number}")
        pr = response["data"]["repository"]["pullRequest"]
        if not pr or pr["number"] != number:
            raise ValueError(f"PR #{number} not found")
        print(json.dumps(classify(pr), ensure_ascii=False))


if __name__ == "__main__":
    main()
