#!/usr/bin/env python3
"""Compare Chinese legislative texts and/or exact proposed schedules in a local directory.

By default the three artifacts are written under ``--out`` as ``result.json``,
``report.md`` and ``Replay.lean``; ``--report`` and ``--replay`` override the
report and replay destinations so committed artifacts can live elsewhere.
"""

from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from hashlib import sha256
import json
import operator
import os
from pathlib import Path
import re
import sys
import unicodedata
from urllib.parse import quote

from china_law_mirror import PINNED_COMMIT
from draft_references import CLAUSE, identity, locators
from draft_replay import render, replay
from draft_schedule import analyze_schedule, least
from legal_numeric_parse import CN_N, parse_cn_number
from national_z3_sweep import require_z3
from parsers import ARTICLE_LABEL, ARTICLE_LABEL_RE, NUMERAL

OPS = {"ge": operator.ge, "gt": operator.gt, "le": operator.le, "lt": operator.lt}
LABEL = re.compile(rf"^(?:#{{1,6}}\s+)?(?P<label>{ARTICLE_LABEL})(?:\s+|$)")
SECTION = re.compile(rf"^(?:#{{1,6}}\s+)?第{NUMERAL}[编章节](?:\s+|$)")
REFERENCE = re.compile(
    rf"本(?:法|条例|办法|规定)\s*(?P<chain>{ARTICLE_LABEL}(?:{CLAUSE.pattern}{ARTICLE_LABEL})*)"
)
DELETED = re.compile(r"[（(]?(?:删去|删除)[）)]?。?$")
ITEM = re.compile(rf"^[（(]{NUMERAL}[）)]")
PREFIXES = {
    "不得少于": "ge", "不得低于": "ge", "不少于": "ge", "不低于": "ge", "达到": "ge",
    "不得超过": "le", "不得高于": "le", "不超过": "le", "不高于": "le", "超过": "gt", "高于": "gt",
    "未达到": "lt", "年满": "ge", "已满": "ge", "满": "ge",
    "不满": "lt", "未满": "lt", "少于": "lt", "低于": "lt", "不足": "lt",
}
SUFFIXES = {"以上": "ge", "以下": "le", "以内": "le", "内": "le"}
TIME_UNITS = ("个工作日", "工作日", "个月", "小时", "日", "天", "年")
BOUND = re.compile(
    rf"(?P<pre>{'|'.join(PREFIXES)})?(?P<rmb>人民币)?"
    rf"(?:(?P<rate>百分之|千分之|万分之)(?P<ratio>{CN_N})(?![0-9.点])|"
    rf"(?P<num>{CN_N}(?:万|亿)?)(?P<unit>{'|'.join(TIME_UNITS)}|元|周岁|岁|人|%|％|‰))"
    rf"(?P<post>{'|'.join(SUFFIXES)})?"
)
TERMS = re.compile(r"[^。；\n，]+")
# A lower-order component must never become a comparison on its own.
COMPONENT = r"(?:年|个月|月|周|个工作日|工作日|日|天|小时|分钟|分|秒|元|角|周岁|岁)"
PREVIOUS_COMPONENT = re.compile(rf"(?:{NUMERAL}|[０-９]+)\s*{COMPONENT}\s*(?:又|零|有)?\s*$")
NEXT_COMPONENT = re.compile(rf"\s*(?:又|零|有)?\s*(?:半|(?:{NUMERAL}|[０-９]+)\s*{COMPONENT})")
LEADING_UNSAFE = re.compile(r"(?:[.点负\-第未不]|不得|[0-9０-９][,，]|[０-９]|分之|[0-9一二三四五六七八九十]月)$")


def number(label: str) -> str:
    match = ARTICLE_LABEL_RE.fullmatch(label)
    if not match:
        raise ValueError(f"invalid article label: {label}")
    nums = [parse_cn_number(part) for part in match.groups() if part]
    if any(n is None or n <= 0 or n.denominator != 1 for n in nums):
        raise ValueError(f"invalid article number: {label}")
    return "-".join(map(str, nums))


def articles(text: str) -> dict[str, dict]:
    entries = {}
    current = None
    for line_no, line in enumerate(text.splitlines(), 1):
        line = line.strip()
        if not line:
            continue
        if SECTION.match(line):
            current = None
            continue
        found = LABEL.match(line)
        if found:
            key = number(found["label"])
            if key in entries:
                raise ValueError(f"duplicate article {key} at line {line_no}")
            current = {"line": line_no, "text": line[found.end():]}
            entries[key] = current
        elif re.match(rf"^(?:#{{1,6}}\s+)?{ARTICLE_LABEL}", line):
            raise ValueError(f"missing space after article label or ambiguous line {line_no}")
        elif current is not None:
            current["text"] += ("\n" if current["text"] else "") + line
    if not entries or any(not row["text"] for row in entries.values()):
        raise ValueError("expected a nonempty body for every numbered article")
    return entries


def change_set(before: dict, after: dict) -> dict[str, dict]:
    locations = defaultdict(list)
    old_counts = Counter(article["text"] for article in before.values())
    for key, row in after.items():
        locations[row["text"]].append(key)
    changes = {}
    for key in sorted(before.keys() | after.keys(), key=identity):
        old, new = before.get(key), after.get(key)
        if old and new and old["text"] == new["text"]:
            continue
        change = {"kind": "added" if not old else "missing" if not new else "edited",
                  "before": old, "after": new}
        if new and DELETED.fullmatch(new["text"]):
            change["kind"] = "deletion_marker"
        if old and not DELETED.fullmatch(old["text"]) and old_counts[old["text"]] == 1:
            moved = locations[old["text"]]
            if len(moved) == 1 and moved[0] != key:
                change["identical_text_at"] = moved[0]
        changes[key] = change
    return changes


def extract(text: str) -> list[dict]:
    result = []
    for m in BOUND.finditer(text):
        pre, post, unit = m["pre"], m["post"], m["unit"]
        left, right = text[:m.start()], text[m.end():]
        if pre == "满" and left.rstrip().endswith(("届", "期", "填", "占")):
            continue
        if (not pre and PREVIOUS_COMPONENT.search(left)) or (not post and NEXT_COMPONENT.match(right)):
            continue
        if pre in ("满", "已满", "年满") and post == "以上":
            post = None
        if bool(pre) == bool(post) or LEADING_UNSAFE.search(left):
            continue
        if post in ("内", "以内") and unit not in TIME_UNITS:
            continue
        if m["rmb"] and unit != "元":
            continue
        n = parse_cn_number(m["num"] or m["ratio"])
        if n is None:
            continue
        if unit == "元":
            n *= 100
            unit = "分"
        elif m["rate"] or unit in ("%", "％", "‰"):
            n *= {"百分之": 100, "千分之": 10, "万分之": 1, "%": 100, "％": 100, "‰": 10}[m["rate"] or unit]
            unit = "基点"
        elif unit == "周岁":
            unit = "岁"
        if n.denominator != 1:
            continue
        result.append({"op": PREFIXES[pre] if pre else SUFFIXES[post], "unit": unit,
                       "value": int(n), "start": m.start(), "end": m.end(), "quote": m[0]})
    return result


def fragments(text: str) -> dict:
    """Within one article, align unique local contexts, keeping all source offsets."""
    indexed = defaultdict(list)
    parts_by_offset = extract(text)
    for m in TERMS.finditer(text):
        clause = m[0]
        bounds = [dict(b, start=b["start"] - m.start(), end=b["end"] - m.start())
                  for b in parts_by_offset if m.start() <= b["start"] < m.end()]
        if not bounds:
            continue
        first = ITEM.sub("", clause[:bounds[0]["start"]])
        parts = [first]
        for a, b in zip(bounds, bounds[1:]):
            parts.append(clause[a["end"]:b["start"]])
        parts.append(clause[bounds[-1]["end"]:])
        key = (tuple(parts), tuple(b["unit"] for b in bounds))
        for b in bounds:
            b["start"] += m.start()
            b["end"] += m.start()
        indexed[key].append(bounds)
    return indexed


def compare_bound(old: dict, new: dict) -> dict | None:
    if old["unit"] != new["unit"]:
        raise ValueError("cannot compare distinct units")
    a, b = old["op"], new["op"]
    lo, hi = old["value"], new["value"]
    if (a in ("ge", "gt")) != (b in ("ge", "gt")):
        raise ValueError("comparison direction changed")
    z3 = require_z3()
    x = z3.Int("input")
    first = least(x, OPS[a](x, lo) != OPS[b](x, hi))
    left, right = lo + int(a in ("gt", "le")), hi + int(b in ("gt", "le"))
    if first != (None if left == right else min(left, right)):
        raise ValueError("unexpected threshold witness")
    if first is None:
        return None
    return {"first": first, "stop": max(left, right),
            "old_result": OPS[a](first, lo), "new_result": OPS[b](first, hi)}


def numeric(changes: dict) -> tuple[list, list, list]:
    bands, empty, pending = [], [], []
    for key, change in changes.items():
        groups = {}
        for side in ("before", "after"):
            body = (change[side] or {}).get("text", "")
            groups[side] = fragments(body)
            parts = extract(body)
            for low, high in zip(parts, parts[1:]):
                glue = body[low["end"]:high["start"]]
                if (low["op"] not in ("ge", "gt") or high["op"] not in ("le", "lt") or
                        low["unit"] != high["unit"] or glue not in ("", "、", "，", "且", "并且")):
                    continue
                z3 = require_z3()
                x = z3.Int("quantity")
                if least(x, z3.And(OPS[low["op"]](x, low["value"]), OPS[high["op"]](x, high["value"]))) is None:
                    empty.append({"article": key, "side": side, "low": low, "high": high})
        a, b = groups["before"], groups["after"]
        for shape in sorted(a.keys() | b.keys()):
            left, right = a.get(shape, []), b.get(shape, [])
            if len(left) != 1 or len(right) != 1:
                pending.append({"article": key, "reason": "ambiguous" if left and right else "unpaired",
                                "before": left, "after": right})
                continue
            for old, new in zip(left[0], right[0], strict=True):
                if (old["op"] in ("ge", "gt")) != (new["op"] in ("ge", "gt")):
                    pending.append({"article": key, "reason": "reversed_direction", "before": old, "after": new})
                    continue
                band = compare_bound(old, new)
                if band is not None:
                    bands.append({"article": key, "before": old, "after": new, **band})
    return bands, empty, pending


def external(title: str) -> list[dict]:
    from draft_references import incoming
    from edition_links import references_for
    title = title.strip().removeprefix("《").removesuffix("》").strip()
    refs = list(incoming(title))
    for row in references_for(title):
        target = None
        if row["kind"] != "named_only":
            target = str(row["article"]) + (f"-{row['subarticle']}" if row["subarticle"] else "")
        entry = {"target_article": target, "source_type": "judicial", "source_title": row["source_title"],
                 "source_article": row["source_path"], "source_line": row["source_line"],
                 "source_url": row["url"], "status": row["status"], "quote": row["quote"],
                 "basis": row["kind"], "target_exists": row.get("target_exists"),
                 "event_date": row["event_date"], "edition_status": row.get("edition_status", "not_compared"),
                 "printed_article": target, "aligned_article": row.get("aligned_article")}
        if entry["edition_status"] == "renumbered":
            if not row["aligned_article"] or target == row["aligned_article"]:
                raise ValueError("inconsistent historical renumbering")
            refs.append({**entry, "basis": "historical_number_only"})
            refs.append({**entry, "basis": "historical_text_match", "target_article": row["aligned_article"]})
        else:
            refs.append(entry)
    return refs


def analyze(title: str, old_text: str, new_text: str, refs: list[dict]) -> dict:
    old, new = articles(old_text), articles(new_text)
    changes = change_set(old, new)
    bands, empty, pending = numeric(changes)
    impacted = []
    for row in refs:
        key = row["target_article"]
        if key in changes:
            impacted.append({**row, "effect": changes[key]["kind"]})
        elif key is None and changes:
            impacted.append({**row, "effect": "title_only"})
    # Include withdrawn numbers as well as insertions, without filling numbering gaps.
    available = sorted(old.keys() | new.keys(), key=identity)
    for key, row in new.items():
        for m in REFERENCE.finditer(row["text"]):
            for target, basis in locators(m["chain"], 0, available):
                if target is None:  # Unresolved range. Still check both explicit endpoints.
                    continue
                if target not in new:
                    effect = "missing"
                elif DELETED.fullmatch(new[target]["text"]):
                    effect = "deletion_marker"
                elif target in changes:
                    effect = changes[target]["kind"]
                else:
                    continue
                hit = {"target_article": target, "effect": effect, "quote": m[0],
                       "source_type": "internal", "source_article": key, "source_title": title}
                if basis == "range":
                    hit["basis"] = basis
                impacted.append(hit)
    return {"title": title, "before_count": len(old), "after_count": len(new), "changes": changes,
            "comparisons": bands, "empty_intervals": empty, "unpaired": pending,
            "snapshot": PINNED_COMMIT, "incoming_counts": dict(Counter(r["source_type"] for r in refs)),
            "impacted": impacted}


def report(data: dict, result_link: str = "result.json", replay_link: str = "Replay.lean") -> str:
    lines = [
        "# 立法草案事前压力测试报告", "",
        "本报告在草案正式生效前自动比对新旧文本或分段计算表，定位数值边界变化、潜在反向跌落与受波及的下游引用，并生成可供 Lean 4 独立重放的算术命题。", "",
        "## 输入指纹与求解环境", "", f"- Z3 版本：`{data['z3_version']}`",
    ]
    for key, digest in data["sha256"].items():
        lines.append(f"- `{key}` SHA-256：`{digest}`")
    if "changes" in data:
        lines.extend(["", f"## 《{data['title']}》条文变动对照", "",
                      f"旧稿共 {data['before_count']} 条，新稿共 {data['after_count']} 条，"
                      f"检出 **{len(data['changes'])} 个条号**发生变化：", ""])
        kinds = {"added": "新增条文", "edited": "文字变化", "missing": "新稿未见",
                 "deletion_marker": "删除标记", "title_only": "仅指向法名"}
        for key, change in data["changes"].items():
            move = change.get("identical_text_at")
            suffix = f"（新稿第 {move} 条与原文相同，疑为顺延移位）" if move else ""
            positions = " → ".join(str((change[side] or {}).get("line", "—")) for side in ("before", "after"))
            lines.append(f"- **第 {key} 条**：{kinds[change['kind']]}{suffix}（行号 {positions}）")
        lines.extend(["", "### 数值门槛与边界变化", "",
                      f"共定位 **{len(data['comparisons'])} 处**原子条件边界变化、**{len(data['empty_intervals'])} 处**整数空区间，"
                      f"另有 **{len(data['unpaired'])} 组**识别到的数值条件未能唯一配对（差异区间均为左闭右开 `[下界, 上界)`）：", ""])
        for row in data["comparisons"]:
            outcomes = "满足 → 不满足" if row["old_result"] else "不满足 → 满足"
            lines.append(f"- **第 {row['article']} 条**：`{row['before']['quote']}` → `{row['after']['quote']}`，"
                         f"受影响区间 `[{row['first']:,}, {row['stop']:,})`（单位：{row['before']['unit']}），"
                         f"在最小差异输入处由“{outcomes}”。")
        for row in data["empty_intervals"]:
            lines.append(f"- `{row['side']}` **第 {row['article']} 条**：`{row['low']['quote']}` 与 "
                         f"`{row['high']['quote']}` 在当前整数单位下无可行解。")
        lines.extend(["", "> **边界提示**：本节仅核验同条内局部语境可唯一对齐的单个原子比较；适用主体、构成前提或但书例外可能在同一条其他句段中同步调整，"
                      "未配对项及未识别句式须回读条文原文。比例条件按整数基点比较。", "",
                      "### 受波及的下游引用（待人工复核）", "",
                      f"基于固定上游镜像 `{data['snapshot']}`，按快照条号及司法解释跨版本同文建议位置双向检索"
                      "（同一处发生同文异号的引文可能同时列出原条号与建议新条号两个位置；结果含效力待核页面，"
                      "命中仅提示优先复核，法名级提及单列于后）：", ""])
        types = {"law": "法律", "regulation": "行政法规", "judicial": "司法解释", "internal": "新稿自引"}
        for exact in (True, False):
            refs = [r for r in data["impacted"] if (r["target_article"] is not None) == exact]
            counts = Counter(r["source_type"] for r in refs)
            by_source = "、".join(f"{types[k]} {counts[k]}" for k in types if counts[k])
            detail = f"（{by_source}）" if by_source else ""
            lines.append(("**条号级引用**" if exact else "**法名级提及**") + f"：{len(refs)} 处{detail}。")
            lines.append("")
            for r in refs:
                anchor = r["source_article"]
                if r["source_type"] == "judicial":
                    anchor = anchor.split("/")[-1] + f" 第 {r['source_line']} 行（{r['status']}）"
                source = f"{types[r['source_type']]}《{r['source_title']}》{anchor}"
                if "source_url" in r:
                    source = f"[{source}]({r['source_url']})"
                if r.get("basis") == "historical_text_match":
                    source += f"（原引第 {r['printed_article']} 条，以下为同文异号建议定位）"
                elif r.get("basis") == "historical_number_only":
                    source += f"（仅原条号，同文异号建议另查第 {r['aligned_article']} 条）"
                elif r["source_type"] == "internal" and r.get("basis") == "range":
                    source += "（区间候选）"
                lines.append(f"- {source} → {r['target_article'] or '全法'}（{kinds[r['effect']]}）")
            lines.append("")
    if "schedule" in data:
        table = data["schedule"]
        lines.extend(["", f"## 分段计算表体检 · 单位：{table['unit']}", ""])
        for side in ("before", "after"):
            info = table[side]
            label = "旧表（`before`）" if side == "before" else "新表（`after`）"
            if info["partition_errors"]:
                for issue in info["partition_errors"]:
                    end = issue["stop"] if issue["stop"] is not None else "∞"
                    desc = "覆盖缺口" if issue["kind"] == "gap" else "区间重叠"
                    lines.append(f"- {label}出现{desc} `[{issue['first']}, {end})`，已暂停该表数值求值。")
            elif not info["drops"]:
                lines.append(f"- {label}在全部非负整数输入上保持单调不降，未发现反向跌落。")
            else:
                for drop in info["drops"]:
                    lines.append(f"- **{label}检出反向跌落**：输入从 `{drop['x']:,}` 增至 `{drop['x']+1:,}` 时，"
                                 f"输出反而从 `{drop['at_x']:,}` 降至 `{drop['at_next']:,}`。")
        if "first_difference" in table:
            d = table["first_difference"]
            lines.append(f"- **新旧表首次分叉**：最小差异输入为 `{d['x']:,}`，旧表输出 `{d['before']:,}`，新表输出 `{d['after']:,}`。")
        elif table["comparison"] == "equal":
            lines.append("- 旧表与新表在全部非负整数输入上的输出完全一致。")
    lines.extend(["", f"本次共生成 **{data['claims']} 条**待重放 Lean 4 算术命题，输入摘要、变动位置与证据详见 [result.json]({result_link}) 与 [Replay.lean]({replay_link})。",
                  "提示：仅生成 `Replay.lean` 本身不代表已通过内核校验，请附加 `--verify-lean` 参数完成公理审计与内核重放。"])
    return "\n".join(lines) + "\n"


def unique_keys(pairs):
    out = {}
    for key, value in pairs:
        if key in out:
            raise ValueError(f"duplicate JSON key {key}")
        out[key] = value
    return out


def output_key(path):
    # samefile cannot see aliases of new files on default macOS volumes.
    if sys.platform == "darwin":
        return Path(unicodedata.normalize("NFD", str(path)).casefold())
    return path


def validate_outputs(parser, inputs, outputs):
    # Check before building the dict: equal keys would silently drop an artifact.
    occupied = [path.resolve() for path in inputs]
    for path in outputs:
        dest = path.resolve()
        if path.is_symlink() or (dest.exists() and not dest.is_file()):
            parser.error(f"unsafe output path {path}")
        key = output_key(dest)
        for other in occupied:
            other_key = output_key(other)
            if (key.is_relative_to(other_key) or other_key.is_relative_to(key)
                    or (dest.exists() and other.exists() and dest.samefile(other))):
                parser.error(f"unsafe output path {path} conflicts with {other}")
        occupied.append(dest)


def report_link(target, parent):
    return quote(Path(os.path.relpath(target.resolve(), parent.resolve())).as_posix())


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--before", type=Path, help="UTF-8 numbered earlier text")
    p.add_argument("--after", type=Path, help="UTF-8 numbered proposed text")
    p.add_argument("--title", help="target law for incoming references")
    p.add_argument("--schedule", type=Path, help="optional pair of piecewise integer schedules in JSON")
    p.add_argument("--out", type=Path, required=True,
                   help="directory for the default result.json, report.md and Replay.lean outputs")
    p.add_argument("--report", type=Path, help="report Markdown path (default: <out>/report.md)")
    p.add_argument("--replay", type=Path, help="Lean replay path (default: <out>/Replay.lean)")
    p.add_argument("--verify-lean", action="store_true", help="run Lean and audit all generated theorems")
    p.add_argument("--check", action="store_true", help="recompute and require byte-identical outputs")
    args = p.parse_args(argv)
    if any((args.before, args.after, args.title is not None)) and not (
            args.before and args.after and args.title and args.title.strip()):
        p.error("supply --before, --after and --title together")
    if not args.before and not args.schedule:
        p.error("supply texts or a schedule")
    files = {k: path for k in ("before", "after", "schedule") if (path := getattr(args, k))}
    result_path = args.out / "result.json"
    report_path = args.report if args.report is not None else args.out / "report.md"
    replay_path = args.replay if args.replay is not None else args.out / "Replay.lean"
    validate_outputs(p, files.values(), (result_path, report_path, replay_path))
    raw = {k: path.read_bytes() for k, path in files.items()}
    data = {"comparisons": [], "empty_intervals": []}
    if args.before:
        title = args.title.strip().removeprefix("《").removesuffix("》").strip()
        data = analyze(title, raw["before"].decode("utf-8-sig"), raw["after"].decode("utf-8-sig"), external(title))
    if args.schedule:
        data["schedule"] = analyze_schedule(json.loads(raw["schedule"].decode("utf-8-sig"), object_pairs_hook=unique_keys))
    data["sha256"] = {k: sha256(v).hexdigest() for k, v in raw.items()}
    data["z3_version"] = require_z3().get_version_string()
    certificate, names = render(data)
    data["claims"] = len(names)
    outputs = {
        result_path: json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        report_path: report(data,
                            result_link=report_link(result_path, report_path.parent),
                            replay_link=report_link(replay_path, report_path.parent)),
        replay_path: certificate,
    }
    if args.verify_lean:
        replay(certificate, names)
    for path, text in outputs.items():
        payload = text.encode("utf-8")
        if args.check:
            if path.read_bytes() != payload:
                raise ValueError(f"out of sync: {path}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(payload)
    status = "verified" if args.verify_lean else "generated"
    print(f"{len(data.get('changes', {}))} changed articles, {len(names)} Lean claims {status}, {args.out}")


if __name__ == "__main__":
    main()
