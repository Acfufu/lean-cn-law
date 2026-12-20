"""Join semantic candidates, Lean proof references and curated public review events."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "reports/national_300_semantic_audit"
DATA = ROOT / "results/national_300_semantic_audit"
OUTPUT = REPORT / "review-ledger.md"
REPO = "https://github.com/lean-cn-law/lean-cn-law"
STAGES = {"claim": "认领", "opinion": "意见", "objection": "异议",
          "revision": "模型修订", "decision": "复核处置"}
DECISION_DISPOSITIONS = {
    "legislativeDefect": "立法技术瑕疵",
    "interpretiveGap": "待补解释空白",
    "constructiveLeave": "立法有意留白",
    "falsePositive": "模型前提偏差或误报",
}
DEPT_ISSUES = frozenset(range(442, 450))


def event_source_url(event):
    link_issue = event.get("source_issue", event["issue"])
    return f"{REPO}/issues/{link_issue}#issuecomment-{event['comment']}"


def validate_event_shape(event):
    if not isinstance(event, dict):
        raise ValueError(f"Invalid event {event}")
    kind = event.get("kind")
    ids = event.get("ids")
    note = event.get("note")
    if (kind not in STAGES or not isinstance(ids, list) or not ids
            or not all(isinstance(cid, str) and cid.strip() for cid in ids)
            or len(set(ids)) != len(ids)
            or not isinstance(note, str) or not note.strip()):
        raise ValueError(f"Invalid event {event}")
    for key in ("issue", "comment", "pr", "source_issue"):
        if key in ("issue", "comment") or key in event:
            if type(event.get(key)) is not int or event[key] <= 0:
                raise ValueError(f"Invalid {key}")
    if "source_issue" in event and event["source_issue"] in DEPT_ISSUES and event["source_issue"] != event["issue"]:
        raise ValueError(f"Wrong department source_issue {event['source_issue']}")
    if kind == "revision" and not event.get("pr"):
        raise ValueError("Model revisions require a reviewed PR")
    if kind != "decision" and any(k in event for k in ("disposition", "reviewer", "source_url")):
        raise ValueError(f"Only decision events may declare disposition, reviewer or source_url: {event}")
    if kind == "decision":
        disposition = event.get("disposition")
        if not isinstance(disposition, str) or disposition not in DECISION_DISPOSITIONS:
            raise ValueError(f"Decision requires valid disposition: {event}")
        reviewer = event.get("reviewer")
        if not isinstance(reviewer, str) or not reviewer.strip():
            raise ValueError(f"Decision requires reviewer attribution: {event}")
        source_url = event.get("source_url")
        if source_url is not None:
            if not isinstance(source_url, str) or source_url != event_source_url(event):
                raise ValueError(f"Decision source_url mismatch: {source_url!r}")


def read_lines(path):
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def unique(rows, key):
    result = {}
    for row in rows:
        cid = row[key]
        if not re.fullmatch("[a-f0-9]{12}", cid) or cid in result:
            raise ValueError(f"Invalid or duplicate candidate {cid}")
        result[cid] = row
    return result


def apply_proof_scopes(root, index):
    """Clarify what the linked proof shows without rewriting the original screening run."""
    from sync_registry import scan_public_theorems_in_source

    path = root / "docs/review/proof-scope.jsonl"
    if not path.exists():
        return
    scopes = unique(read_lines(path), "id")
    for cid, note in scopes.items():
        if (set(note) != {"id", "theorem", "proof", "title", "summary"}
                or not all(isinstance(v, str) and v.strip() for v in note.values())
                or note["theorem"] not in index.get(cid, {}).get("theorems", [])):
            raise ValueError(f"Check proof scope and theorem for {cid}")
        item = index[cid]
        file = item["lean_file"]
        proof = note["proof"]
        if (not file.startswith("CnLaw/") or ".." in Path(file).parts
                or proof not in scan_public_theorems_in_source((root / file).read_text(encoding="utf-8"))):
            raise ValueError(f"Unknown supporting theorem for {cid}")
        item.update(scope_title=note["title"], summary_zh=note["summary"],
                    theorems=[proof, *(t for t in item["theorems"] if t != proof)])


def candidates():
    original = unique(read_lines(REPORT / "survived_candidates.jsonl"), "id")
    indexed = []
    for part, key in (("a", "items"), ("b", "candidates")):
        doc = json.loads((DATA / f"proof_index_part_{part}.json").read_text(encoding="utf-8"))
        entries = doc[key]
        stats = Counter(row["proof_status"] for row in entries)
        summary = doc["summary"]
        if len(entries) != summary["total_candidates"] or any(
            stats[key] != summary[key] for key in
            ("lean_proved_new", "lean_proved_existing", "doctrinal_review_only")
        ):
            raise ValueError(f"Proof index {part} totals disagree")
        indexed.extend(entries)
    index = unique(indexed, "candidate_id")
    if original.keys() != index.keys():
        raise ValueError(f"Proof index differs from candidates: {original.keys() ^ index.keys()}")

    apply_proof_scopes(ROOT, index)
    headings = {}
    for path in sorted(REPORT.glob("[0-9][0-9]_*.md")):
        lines = path.read_text(encoding="utf-8").splitlines()
        dept = re.search(r"【(.+?)】", lines[0])[1]
        for lineno, line in enumerate(lines, 1):
            match = re.match(r"### (\d+)\. .*?：(.*)", line)
            if match:
                k = (dept, match[2])
                if k in headings:
                    raise ValueError(f"Ambiguous report heading {k}")
                headings[k] = (path.name, lineno, int(match[1]))
    from sync_registry import discover_public_theorems_by_module
    declarations = discover_public_theorems_by_module(ROOT)
    files = {}
    for cid, row in index.items():
        source = original[cid]
        if row["title"] not in (source["headline"], source.get("refined_title")):
            raise ValueError(f"Wrong candidate title {cid}")
        name, line, number = headings.pop((row["department"], row["title"]))
        row["location"] = (name, line, number)
        row["issue"] = 440 + max(2, int(name[:2]))
        file = row["lean_file"]
        if row["proof_status"] == "doctrinal_review_only":
            if file or row["theorems"]:
                raise ValueError(f"Unexpected theorem for {cid}")
            continue
        if not file.startswith("CnLaw/") or ".." in Path(file).parts or not row["theorems"]:
            raise ValueError(f"Missing proof for {cid}")
        if file not in files:
            files[file] = (ROOT / file).read_text(encoding="utf-8")
        for theorem in row["theorems"]:
            module = file.removesuffix(".lean").replace("/", ".")
            if theorem not in declarations[module]:
                raise ValueError(f"Wrong declaration {cid}: {theorem}")
            ident = theorem.split(".")[-1]
            match = re.search(r"\btheorem\s+" + re.escape(ident) + r"(?![\w'])", files[file])
            if not match:
                raise ValueError(f"Broken theorem link {cid}: {theorem}")
            row.setdefault("proof_line", files[file].count("\n", 0, match.start()) + 1)
    if headings:
        raise ValueError("Report contains unindexed candidates")
    return index


def group_events(rows, index):
    grouped = defaultdict(list)
    seen = set()
    for event in rows:
        validate_event_shape(event)
        kind = event["kind"]
        if kind == "decision" and event["disposition"] == "legislativeDefect" and not event.get("pr"):
            for cid in event["ids"]:
                row = index.get(cid)
                if row is not None and not (row.get("lean_file") and row.get("theorems")):
                    raise ValueError(
                        f"Confirming legislativeDefect without an existing Lean proof requires a reviewed PR: {cid}"
                    )
        for cid in event["ids"]:
            key = (cid, event["comment"], kind, event.get("pr"))
            if cid not in index or index[cid]["issue"] != event["issue"] or key in seen:
                raise ValueError(f"Wrong department or duplicate {key}")
            seen.add(key)
            grouped[cid].append(event)
    return grouped


def render(index, grouped):
    counts = Counter(r["proof_status"] for r in index.values())
    proved_total = counts["lean_proved_new"] + counts["lean_proved_existing"]
    out = [
        "# 全国 300 部法律语义体检 · 法学复核追踪台账 / Legal Review Ledger", "",
        f"本追踪台账汇总了全国 300 部现行法律双模型语义体检筛出的 **{len(index)} 项**候选线索"
        f"（其中 **{proved_total} 项**已关联 Lean 4 证明：新增证明 {counts['lean_proved_new']} 项、既有证明 "
        f"{counts['lean_proved_existing']} 项；另有 **{counts['doctrinal_review_only']} 项**单列为法学判断待核线索），"
        f"目前已有 **{len(grouped)} 项**关联社区认领或复核意见。", "",
        "**无需看代码即可参与复核**：欢迎直接打开在线 "
        "[**《疑似漏洞复核中心》**](https://lean-cn-law.com/defects/index.html) 按部门与证明状态筛选，"
        "或前往 [**按问题参与复核（`review.html`）**](https://lean-cn-law.com/review.html) 体验三题一轮的轻量核对。", "",
        "**阅读与口径说明**：Lean 4 证明严格针对模型写明的前提条件，认领与讨论意见本身不直接确立法律漏洞结论，"
        "最终定性以链接中的独立法学复核记录为准。下表「意见与进度」留白表示本台账暂无关联记录，认领前请核对项目看板和相关讨论。"
        "点击分册序号可直达对应候选正文，点击「证明」可定位首条 Lean 定理，"
        "如需查阅某编号关联的全部定理，可按候选编号检索 "
        "[A 组证明索引](../../results/national_300_semantic_audit/proof_index_part_a.json) 或 "
        "[B 组证明索引](../../results/national_300_semantic_audit/proof_index_part_b.json)。", "",
        f"> **English**: This ledger tracks all **{len(index)}** candidates from the 300-statute semantic audit "
        f"({proved_total} linked to Lean 4 proofs, {counts['doctrinal_review_only']} flagged for doctrinal review, "
        f"{len(grouped)} with recorded community claims or comments). "
        "Browse interactively in the online [**Defect Review Center**](https://lean-cn-law.com/en/defects/index.html) "
        "or [**Review by Question (`review.html`)**](https://lean-cn-law.com/en/review.html). "
        "Proof links verify logical consequences under explicit model assumptions; claims and comments do not establish "
        "final legal conclusions. A blank cell indicates no linked record here. Check the project board and discussions before claiming a task.", "",
        "台账生成与事件登记规范见 [维护手册](../../docs/maintainer-playbook.md) · "
        "[Maintainer Playbook](../../docs/en/maintainer-playbook.md)。", "",
    ]
    last = None
    for cid, row in sorted(index.items(), key=lambda pair: pair[1]["location"]):
        if row["department"] != last:
            if last:
                out.append("")
            last = row["department"]
            out.extend([f"## {last} · [讨论 #{row['issue']}]({REPO}/issues/{row['issue']})", "",
                        "| 分册 | 候选编号 | 法条 | 模型 | 意见与进度 |",
                        "|---|---|---|---|---|"])
        name, line, number = row["location"]
        ref = "单列法学判断"
        if row["lean_file"]:
            ref = f"[证明](../../{row['lean_file']}#L{row['proof_line']})"
        history = []
        for e in grouped.get(cid, []):
            url = event_source_url(e)
            disp = f"〔{DECISION_DISPOSITIONS[e['disposition']]}〕" if e["kind"] == "decision" else ""
            reviewer = f"（{e['reviewer'].strip()}）" if e["kind"] == "decision" else ""
            link = f" [PR #{e['pr']}]({REPO}/pull/{e['pr']})" if "pr" in e else ""
            history.append(f"[{STAGES[e['kind']]}]({url}){disp}{reviewer} {e['note']}{link}")
        law = row["law"].strip("《》")
        out.append(f"| [{number}]({name}?plain=1#L{line}) | `{cid}` | {law}{row['article']} | {ref} | "
                   + " / ".join(history).replace("|", "\\|") + " |")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--pending", action="store_true", help="List public comments awaiting linkage")
    args = parser.parse_args()
    index = candidates()
    events = read_lines(DATA / "review_events.jsonl")
    result = render(index, group_events(events, index))
    if args.pending:
        from repo_rsi_digest import API_BASE, DEFAULT_REPO, _gh_paginate, _resolve_github_token
        token = _resolve_github_token()
        linked = {e["comment"] for e in events}
        for issue in sorted({r["issue"] for r in index.values()}):
            url = f"{API_BASE}/repos/{DEFAULT_REPO}/issues/{issue}/comments?per_page=100"
            for comment in _gh_paginate(url, token):
                if comment["id"] not in linked:
                    print(comment["html_url"])
    elif args.check:
        if OUTPUT.read_bytes() != result.encode("utf-8"):
            raise SystemExit("Run python scripts/review_ledger.py to refresh the ledger")
    else:
        OUTPUT.write_text(result, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
