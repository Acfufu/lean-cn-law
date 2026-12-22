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


UMBRELLA_ISSUES = frozenset({*range(442, 450), 1599})
LINK_SOURCE_RE = re.compile(r"(?:issues|pull|discussions)/[1-9]\d*(?:#[\w-]+)?\Z")
INGEST_KINDS = ("independent", "opinion")
SINGLE_NOTE_CHOICES = frozenset({"yes", "no", "depends", "unknown"})
PAIR_NOTE_CHOICES = frozenset({
    "duty", "exception", "separate", "compatible", "priority", "conflict", "model", "unknown",
})
NOTE_CHOICES = frozenset({"", *SINGLE_NOTE_CHOICES, *PAIR_NOTE_CHOICES})
NOTE_TEXT_LIMIT = 10_000
CLOSED_REVIEW_STATUSES = frozenset({"confirmed", "independent", "adopted", "decision"})


def _strip_note_text(value):
    """Reject blank fields under both Python's strip and the browser's trim (BOM)."""
    return value.strip() if value.replace("\ufeff", "").strip() else ""


def _valid_note_text(value):
    """Match the JavaScript string.length limit in site/assets/review.js (UTF-16 units)."""
    return (isinstance(value, str) and len(value) <= NOTE_TEXT_LIMIT
            and len(value.encode("utf-16-le")) <= 2 * NOTE_TEXT_LIMIT)


def _unique_json_pairs(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("Duplicate JSON member in exported notes")
    return obj


def normalize_link_source(source):
    if not isinstance(source, str):
        raise ValueError("Review source must be a string")
    cleaned = source.strip()
    prefix = REPO + "/"
    if cleaned.startswith(prefix):
        cleaned = cleaned[len(prefix):]
    if not LINK_SOURCE_RE.fullmatch(cleaned):
        raise ValueError(f"Invalid review source reference: {source!r}")
    return cleaned


def recorded_review_targets(root=ROOT, events=None):
    """Return (linked_sources, linked_comments) across review_events.jsonl and docs/review/links/*.jsonl."""
    if events is None:
        events = read_lines(root / "results/national_300_semantic_audit/review_events.jsonl")
    linked_sources = set()
    linked_comments = set()
    for event in events:
        cid = event["comment"]
        linked_comments.add(cid)
        linked_sources.add(f"issues/{event['issue']}#issuecomment-{cid}")
        if "source_issue" in event:
            linked_sources.add(f"issues/{event['source_issue']}#issuecomment-{cid}")
    links_dir = root / "docs/review/links"
    if links_dir.is_dir():
        for path in sorted(links_dir.glob("*.jsonl")):
            for link in read_lines(path):
                src = link.get("source", "")
                if isinstance(src, str) and src:
                    linked_sources.add(src)
                    if match := re.fullmatch(r"issues/[1-9]\d*#issuecomment-(\d+)", src):
                        linked_comments.add(int(match[1]))
    return linked_sources, linked_comments


def is_standalone_legal_review_issue(issue, umbrella_issues=UMBRELLA_ISSUES):
    if not isinstance(issue, dict) or "pull_request" in issue:
        return False
    number = issue.get("number")
    if type(number) is not int or number <= 0 or number in umbrella_issues:
        return False
    labels = {
        (lbl.get("name", "") if isinstance(lbl, dict) else str(lbl)).strip().lower()
        for lbl in (issue.get("labels") or [])
    }
    if "legal-review" in labels:
        return True
    title = str(issue.get("title") or "").lstrip()
    return title.startswith("[法学复核]")


def collect_pending_urls(index, events, paginate, *, root=ROOT, api_base="https://api.github.com",
                         repo="lean-cn-law/lean-cn-law", token=""):
    """Find unlinked review comments on #442-#449 & #1599 plus standalone legal-review issues."""
    linked_sources, linked_comments = recorded_review_targets(root, events)
    umbrella_issues = sorted({*(r["issue"] for r in index.values()), *UMBRELLA_ISSUES})
    umbrella_set = set(umbrella_issues)
    pending = []
    seen = set()

    def add(url):
        if isinstance(url, str) and url and url not in seen:
            seen.add(url)
            pending.append(url)

    for issue_num in umbrella_issues:
        url = f"{api_base}/repos/{repo}/issues/{issue_num}/comments?per_page=100"
        for comment in paginate(url, token):
            cid = comment["id"]
            ref = f"issues/{issue_num}#issuecomment-{cid}"
            if cid not in linked_comments and ref not in linked_sources:
                add(comment["html_url"])

    issues_url = f"{api_base}/repos/{repo}/issues?state=open&per_page=100"
    open_issues = [item for item in paginate(issues_url, token)
                   if is_standalone_legal_review_issue(item, umbrella_set)]
    for item in sorted(open_issues, key=lambda x: x["number"]):
        issue_num = item["number"]
        if f"issues/{issue_num}" not in linked_sources:
            add(item["html_url"])
        if item.get("comments", 0) != 0:
            comments_url = f"{api_base}/repos/{repo}/issues/{issue_num}/comments?per_page=100"
            for comment in paginate(comments_url, token):
                cid = comment["id"]
                ref = f"issues/{issue_num}#issuecomment-{cid}"
                if cid not in linked_comments and ref not in linked_sources:
                    add(comment["html_url"])
    return pending


def format_link_line(entry):
    # Keep Unicode text readable without breaking splitlines() in JSONL readers.
    line = json.dumps(entry, ensure_ascii=False, sort_keys=True, allow_nan=False)
    return line.replace("\x85", "\\u0085").replace("\u2028", "\\u2028").replace("\u2029", "\\u2029")


def _is_hex(value, length):
    return isinstance(value, str) and len(value) == length and re.fullmatch(rf"[0-9a-f]{{{length}}}", value) is not None


def _needs_proof(row):
    ev = row.get("evidence") if isinstance(row.get("evidence"), dict) else {}
    parts = [row, *(row.get("other") or []), *(ev.get("extra") or [])]
    return bool(
        ev.get("files")
        or ev.get("theorems")
        or any(
            isinstance(p, dict)
            and (p.get("proof") or p.get("supportFile") or p.get("theorems") or p.get("support"))
            for p in parts
        )
    )


def _attributed_proof(row):
    ev = row.get("evidence")
    if not isinstance(ev, dict):
        return False
    theorems = ev.get("theorems")
    files = ev.get("files")
    if not isinstance(theorems, list) or not isinstance(files, list):
        return False
    roots = set()
    part_files = set()
    for part in [row, *(row.get("other") or []), *(ev.get("extra") or [])]:
        if not isinstance(part, dict):
            return False
        file_name = part.get("proof") or part.get("supportFile")
        names = [*(part.get("theorems") or []), *(part.get("support") or [])]
        if not file_name and not names:
            continue
        if not file_name or not names:
            return False
        part_files.add(file_name)
        roots.update(names)
    return bool(roots) and all(t in roots for t in theorems) and all(f in part_files for f in files)


def _row_basis(row, expected_edition):
    v = row.get("proofVersion")
    needs = _needs_proof(row)
    known = (
        needs
        and isinstance(v, dict)
        and v.get("schema") == "review-proof/2"
        and v.get("state") == "known"
        and all(_is_hex(v.get(k), 64) for k in ("digest", "observedDigest", "graphDigest"))
        and v["digest"] == v["observedDigest"]
        and v.get("gaps") == []
        and isinstance(v.get("coverage"), dict)
        and all(v["coverage"].get(k) == "verified" for k in ("graph", "files", "sources"))
        and _attributed_proof(row)
    )
    return {
        "id": row["id"],
        "key": row["key"],
        "edition": row.get("edition", expected_edition),
        "state": ("known" if known else "unknown") if needs else "none",
        "proof": v["digest"] if known else None,
    }


def _valid_basis(b):
    return (
        isinstance(b, dict)
        and set(b) == {"edition", "id", "key", "proof", "state"}
        and isinstance(b["id"], str) and bool(b["id"])
        and _is_hex(b["key"], 24)
        and isinstance(b["edition"], str) and bool(b["edition"])
        and (
            (b["state"] == "known" and _is_hex(b["proof"], 64))
            or (b["state"] in {"none", "unknown"} and b["proof"] is None)
        )
    )


def _same_basis(a, b):
    return (
        _valid_basis(a)
        and _valid_basis(b)
        and all(a[k] == b[k] for k in ("id", "key", "edition", "state", "proof"))
        and a["state"] != "unknown"
    )


def ingest_notes(notes_path, *, reviewer, source, kind="independent", root=ROOT,
                 collected=None, out_path=None):
    """Validate exported review.html/pilot.html JSON notes and emit schema-valid link entries.

    Aligns strictly with ``site/assets/review.js`` (``validRecord``, ``valid``,
    and ``reusable``): ``independent`` review requires matching the current
    question material ``key``, corpus ``edition``, applicable ``proof`` basis
    receipt, and explicit completion (``finished is True``); stale material or
    stale/missing proof basis fails closed prompting recheck, while unfinished
    notes (``finished is False``) are capped at ``opinion``.
    """
    if kind not in INGEST_KINDS:
        raise ValueError(f"Unsupported ingest kind: {kind!r}")
    if not isinstance(reviewer, str) or not reviewer.strip():
        raise ValueError("Reviewer name must be non-empty")
    reviewer_clean = reviewer.strip()
    if "\r" in reviewer_clean or "\n" in reviewer_clean:
        raise ValueError("Reviewer name must be single-line")
    source_clean = normalize_link_source(source)

    raw_text = Path(notes_path).read_text(encoding="utf-8-sig")
    payload = json.loads(raw_text, object_pairs_hook=_unique_json_pairs)
    if (not isinstance(payload, dict) or not isinstance(payload.get("version"), str)
            or not payload["version"].startswith("review-2/")
            or not isinstance(payload.get("records"), list) or not payload["records"]):
        raise ValueError("Invalid exported review notes envelope")
    file_edition = payload["version"][len("review-2/"):]
    if not file_edition:
        raise ValueError("Missing corpus edition in exported notes version")

    if collected is None:
        import build_review
        collected = build_review.collect(root)
    expected_edition = collected["edition"]
    if file_edition != expected_edition:
        raise ValueError(
            f"Notes edition {file_edition!r} does not match current corpus edition {expected_edition!r}; "
            "please recheck current material (语料版本已更新，请按当前版本材料重核)"
        )

    all_rows = [row for group in collected["groups"] for row in group]
    proof_review_enabled = ("proofReview" in collected) or any("proofVersion" in r for r in all_rows)
    follow = collected.get("followUp") if isinstance(collected.get("followUp"), dict) else None
    expected_scope = follow.get("scope") if follow is not None else None

    by_canonical = {}
    by_alias = {}
    for row in all_rows:
        by_canonical[row["id"]] = row
        for alias in row.get("aliases", []):
            by_alias[alias] = row

    retired_split_ids = (
        dict(collected.get("retired_split_ids"))
        if isinstance(collected.get("retired_split_ids"), dict)
        else {}
    )
    if not retired_split_ids:
        shards_dir = Path(root) / "data" / "defect_findings"
        if shards_dir.is_dir() and any(shards_dir.glob("*.json")):
            import build_defect_ledger
            retired_split_ids = build_defect_ledger.load_and_validate_defect_shards(Path(root)).get(
                "retired_split_ids", {}
            )

    seen_raw_ids = set()
    seen_targets = set()
    entries = []
    for record in payload["records"]:
        if not isinstance(record, dict):
            raise ValueError("Each exported review record must be an object")
        rid = record.get("id")
        if not isinstance(rid, str) or not rid or len(rid) > 256 or rid in seen_raw_ids:
            raise ValueError(f"Invalid or duplicate record ID: {rid!r}")
        seen_raw_ids.add(rid)
        if rid not in by_canonical:
            if rid in retired_split_ids:
                raise ValueError(
                    f"Record {rid} references a retired pre-split finding ID split across paragraphs "
                    f"{retired_split_ids[rid]}; please recheck each paragraph's current material "
                    "(原跨款合并线索已按款拆分为独立条目，请按各款当前材料分别重核)"
                )
            if rid in by_alias:
                raise ValueError(
                    f"Record {rid} uses a former merged alias of {by_alias[rid]['id']}; "
                    "please recheck current material (条目已合并更新，请按当前版本材料重核)"
                )
            raise ValueError(f"Unknown review question ID: {rid}")
        row = by_canonical[rid]
        row_edition = row.get("edition", expected_edition)
        if row_edition != expected_edition:
            raise ValueError(f"Question {rid} edition {row_edition!r} disagrees with collection edition {expected_edition!r}")
        if "edition" in record and record["edition"] != expected_edition:
            raise ValueError(
                f"Record {rid} edition mismatch; please recheck current material (版本不一致，请按当前版本材料重核)"
            )
        rec_key = record.get("key")
        if not _is_hex(rec_key, 24):
            raise ValueError(f"Missing or invalid 24-hex material key on record {rid}")
        if "finished" not in record or type(record["finished"]) is not bool:
            raise ValueError(f"Missing or invalid boolean finished flag on record {rid}")
        finished = record["finished"]

        allowed_choices = PAIR_NOTE_CHOICES if row.get("sides") else SINGLE_NOTE_CHOICES
        if "choice" not in record or not isinstance(record["choice"], str):
            raise ValueError(f"Missing or invalid choice string on record {rid}")
        choice = record["choice"]
        if choice != "" and choice not in allowed_choices:
            raise ValueError(f"Invalid choice {choice!r} on record {rid}")

        if not _valid_note_text(record.get("reason")):
            raise ValueError(f"Missing or invalid reason on record {rid}")
        reason_clean = _strip_note_text(record["reason"])

        if "preparation" in record and not _valid_note_text(record["preparation"]):
            raise ValueError(f"Invalid preparation text on record {rid}")
        if "references" in record and not _valid_note_text(record["references"]):
            raise ValueError(f"Invalid references text on record {rid}")
        if "scope" in record and record["scope"] is not None and not _is_hex(record["scope"], 64):
            raise ValueError(f"Invalid 64-hex follow-up scope on record {rid}")
        if "basis" in record and record["basis"] is not None:
            rec_basis = record["basis"]
            if (
                not _valid_basis(rec_basis)
                or rec_basis["id"] != rid
                or rec_basis["key"] != rec_key
                or rec_basis["edition"] != expected_edition
            ):
                raise ValueError(f"Invalid proof basis receipt on record {rid}")

        # Skip pure AI preparation / blank draft rows with no human text, while still
        # enforcing material/proof/completion checks on every row carrying a human reason.
        if not finished and not reason_clean:
            continue

        if record.get("scope") != expected_scope:
            if expected_scope is None and record.get("scope") is not None:
                raise ValueError(
                    f"Follow-up scope mismatch on record {rid}: pass --follow-up BEFORE AFTER BUNDLE "
                    "to verify incremental pilot.html notes (增量复核记录须传入 --follow-up 核对原题包范围，请重核)"
                )
            raise ValueError(
                f"Follow-up scope mismatch on record {rid}; please recheck current batch material (增量复核范围不匹配，请重核)"
            )
        if rec_key != row["key"]:
            raise ValueError(
                f"Stale material key on record {rid} (expected {row['key']}, got {rec_key}); "
                "please recheck current material (旧材料已变更，请按当前版本材料重核)"
            )

        tracks_proof = proof_review_enabled and _needs_proof(row)
        expected_basis = _row_basis(row, expected_edition)
        if "basis" in record and record["basis"] is not None:
            if not _same_basis(record["basis"], expected_basis):
                raise ValueError(
                    f"Proof basis mismatch or unverified proof state on record {rid}; "
                    "please recheck current proof evidence (当期证明依据已变更或未核验，请重核)"
                )
        elif tracks_proof:
            raise ValueError(
                f"Record {rid} is missing required proof basis receipt; "
                "please recheck current proof evidence (缺少当期证明版本凭据，请重核)"
            )

        if finished:
            if not choice or not reason_clean:
                raise ValueError(f"Finished record {rid} requires both a valid choice and non-empty reason")
            if follow is not None and choice != "unknown" and not _strip_note_text(record.get("references", "")):
                raise ValueError(f"Finished follow-up record {rid} requires non-empty public references")
            if kind == "independent" and row.get("status") in CLOSED_REVIEW_STATUSES:
                raise ValueError(
                    f"Question {rid} is already closed ({row.get('status')}); reopen first or use --kind opinion"
                )
        else:
            if kind != "opinion":
                raise ValueError(
                    f"Unfinished record {rid} (finished=false) cannot be registered as {kind}; "
                    "unfinished records can at most be ingested as --kind opinion (未完成记录最多作为意见登记)"
                )

        target_id = row["id"]
        if target_id in seen_targets:
            raise ValueError(f"Duplicate canonical review target ID: {target_id}")
        seen_targets.add(target_id)
        entries.append({
            "edition": expected_edition,
            "ids": [target_id],
            "kind": kind,
            "reason": reason_clean,
            "reviewer": reviewer_clean,
            "source": source_clean,
        })

    if not entries:
        raise ValueError("Exported notes contain no human review reasons to ingest")

    if out_path is not None:
        out_file = Path(out_path)
        existing_raw = []
        existing_keys = set()
        if out_file.exists():
            for raw_line in out_file.read_text(encoding="utf-8").splitlines():
                if not raw_line.strip():
                    continue
                existing_raw.append(raw_line)
                parsed = json.loads(raw_line)
                existing_keys.add((
                    tuple(parsed.get("ids", ())),
                    parsed.get("kind"),
                    parsed.get("source"),
                    parsed.get("reviewer"),
                    parsed.get("reason"),
                    parsed.get("edition"),
                ))
        new_lines = list(existing_raw)
        for entry in entries:
            dedup_key = (
                tuple(entry["ids"]),
                entry["kind"],
                entry["source"],
                entry["reviewer"],
                entry["reason"],
                entry["edition"],
            )
            if dedup_key not in existing_keys:
                existing_keys.add(dedup_key)
                new_lines.append(format_link_line(entry))
        out_file.parent.mkdir(parents=True, exist_ok=True)
        out_file.write_text("\n".join(new_lines) + "\n", encoding="utf-8", newline="\n")
    return entries


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--pending", action="store_true", help="List public comments and issues awaiting linkage")
    parser.add_argument("--ingest-notes", type=Path, metavar="NOTES_JSON",
                        help="Ingest exported review.html / pilot.html JSON notes into docs/review/links JSONL")
    parser.add_argument("--reviewer", help="Reviewer attribution for --ingest-notes")
    parser.add_argument("--source", help="Public evidence source (issues/N#..., discussions/N#..., or pull/N)")
    parser.add_argument("--kind", choices=INGEST_KINDS, default="independent",
                        help="Link evidence kind for --ingest-notes (default: independent)")
    parser.add_argument("--proof-evidence", type=Path, metavar="PROOF_JSON",
                        help="Optional compiled proof-evidence bundle when ingesting proof-tracked notes")
    parser.add_argument("--follow-up", nargs=3, metavar=("BEFORE", "AFTER", "BUNDLE"),
                        help="Verify the original review_desk snapshots and batch for --ingest-notes")
    parser.add_argument("--artifact", type=Path, metavar="DIR",
                        help="Verify a complete publication instead of snapshots. Pass full event SHAs to --follow-up")
    parser.add_argument("--out", type=Path, help="Optional target docs/review/links/YYYY-MM-DD.jsonl file")
    args = parser.parse_args(argv)
    if args.artifact is not None and args.follow_up is None:
        parser.error("--artifact requires --follow-up")
    if args.follow_up is not None and args.ingest_notes is None:
        parser.error("--follow-up requires --ingest-notes")
    if args.ingest_notes is not None:
        if args.check or args.pending:
            parser.error("--ingest-notes cannot be combined with --check or --pending")
        if not args.reviewer or not args.source:
            parser.error("--ingest-notes requires --reviewer and --source")
        try:
            collected_data = None
            if args.follow_up is not None or args.proof_evidence is not None:
                import build_review
                collected_data = build_review.collect(ROOT)
            if args.follow_up is not None:
                import review_desk
                before, after, bundle = args.follow_up
                # Verify the original public packets before attaching per-question proof metadata.
                if args.artifact is not None:
                    collected_data = review_desk.from_artifact(
                        collected_data, args.artifact, before, after, Path(bundle))
                else:
                    import review_impact
                    snapshots = [review_impact.decode(Path(p).read_text(encoding="utf-8"))
                                 for p in (before, after)]
                    collected_data = review_desk.select(collected_data, *snapshots, Path(bundle))
            if args.proof_evidence is not None:
                import review_proof_version
                ev = review_proof_version.read_evidence(args.proof_evidence, root=ROOT)
                collected_data = review_proof_version.attach(collected_data, ev)
                collected_data["proofReview"] = True
            entries = ingest_notes(
                args.ingest_notes,
                reviewer=args.reviewer,
                source=args.source,
                kind=args.kind,
                collected=collected_data,
                out_path=args.out,
            )
        except (OSError, ValueError, TypeError, RuntimeError) as exc:
            parser.error(str(exc))
        if args.out is None:
            for entry in entries:
                print(format_link_line(entry))
        return

    index = candidates()
    events = read_lines(DATA / "review_events.jsonl")
    result = render(index, group_events(events, index))
    if args.pending:
        from repo_rsi_digest import API_BASE, DEFAULT_REPO, _gh_paginate, _resolve_github_token
        token = _resolve_github_token()
        for url in collect_pending_urls(index, events, _gh_paginate, root=ROOT,
                                        api_base=API_BASE, repo=DEFAULT_REPO, token=token):
            print(url)
    elif args.check:
        if OUTPUT.read_bytes() != result.encode("utf-8"):
            raise SystemExit("Run python scripts/review_ledger.py to refresh the ledger")
    else:
        OUTPUT.write_text(result, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
