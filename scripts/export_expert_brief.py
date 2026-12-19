"""Print a read-only expert brief from the same questions as the review portal."""
from __future__ import annotations

import argparse
from collections import Counter
import json
import sys

import build_review
from build_defect_ledger import build_ledger
from practice_portal import matched_verdicts, read_verdicts

QUEUES = {"review": "核对争点", "model": "排查建模", "reference": "核对引用与版本"}
REFERENCES = {"stale_agency_name", "stale_or_broken_ref"}


def candidate(item, practice):
    """Keep independent signals visible even when the primary routing differs."""
    reference = item["topic_class"] in REFERENCES
    signal = practice["slug"] if practice else None
    queue = "model" if signal == "false-positive" else "reference" if reference else "review"
    return dict(
        id=item["id"], department=item["department"], queue=queue,
        title=item["title_zh"], citation=item["citation_zh"], topic=item["topic_class"],
        reference_check=reference, priority=item["priority"], proof=item["has_lean_proof"],
        proof_files=item["lean_files"], theorems=item["lean_theorems"],
        question_url="https://lean-cn-law.com/review.html#" + item["primary_id"],
        practice={key: practice[key] for key in ("status", "as_of", "record", "limits")}
        if practice else None,
        practice_alert=signal in {"risk", "exploited"},
    )


def rank(row):
    return (list(QUEUES).index(row["queue"]), not row["practice_alert"],
            row["priority"] != "high", not row["proof"], row["id"])


def brief(ledger, data, verdicts, department=None, queue=None, limit=100):
    if limit < 0:
        raise ValueError("limit must be nonnegative")
    if department and not any(i["department"] == department for i in ledger["items"]):
        raise ValueError(f"Unknown department: {department}")
    questions = {q["id"]: q for group in data["groups"] for q in group}
    matches = matched_verdicts(ledger, verdicts)
    rows = []
    for item in ledger["items"]:
        key = item["primary_id"]
        if department and item["department"] != department:
            continue
        if build_review.available(questions[key]):
            rows.append(candidate(item, matches.get(key)))
    counts = Counter(row["queue"] for row in rows)
    selected = sorted((r for r in rows if not queue or r["queue"] == queue), key=rank)
    return dict(edition=data["edition"], department=department, queue=queue,
                available=len(rows), counts={k: counts[k] for k in QUEUES},
                matched=len(selected), items=selected[:limit or None])


def render(report):
    counts = "、".join(f"{name} {report['counts'][key]}" for key, name in QUEUES.items())
    yield f"复核简报 · {report['department'] or '全部部门'} · 法源镜像 {report['edition']}"
    yield f"可选 {report['available']} 条（{counts}），筛选后 {report['matched']} 条，列出 {len(report['items'])} 条。"
    yield "实务初筛仅供分流，须独立复核。引用待查不表示规范已废止。Lean 记录不等于法学确认。"
    for row in report["items"]:
        yield ""
        yield f"[{QUEUES[row['queue']]}] {row['department']} · {row['citation']} · {row['id']}"
        yield f"待核主张　{row['title']}"
        proof = "有 Lean 记录" if row["proof"] else "无 Lean 记录"
        yield f"{row['topic']} · {row['priority']} · {proof} · {row['question_url']}"
        if row["reference_check"]:
            yield "核对引用版本、适用时点和替代依据。"
        if p := row["practice"]:
            yield f"实务初筛（{p['as_of']}）{p['status']} · {p['record']}"
            yield f"范围限制　{p['limits']}"
        else:
            yield "未匹配实务初筛记录。"


def main():
    if not sys.stdout.isatty() and hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--department", help="Exact Chinese department name")
    parser.add_argument("--queue", choices=QUEUES)
    parser.add_argument("--limit", type=int, default=100, help="0 for all matching questions")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    if args.limit < 0:
        parser.error("--limit must be nonnegative")
    ledger = build_ledger(include_source_proofs=True)
    data = build_review.collect(ledger=ledger)
    try:
        report = brief(ledger, data, read_verdicts(build_review.ROOT),
                       args.department, args.queue, args.limit)
    except ValueError as exc:
        parser.error(str(exc))
    print(json.dumps(report, ensure_ascii=False) if args.json else "\n".join(render(report)))


if __name__ == "__main__":
    main()
