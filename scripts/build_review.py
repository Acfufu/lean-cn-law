"""Build a bilingual, static review queue from the same inputs as the audits."""
from __future__ import annotations

import argparse
import base64
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
REPO = "https://github.com/lean-cn-law/lean-cn-law/"
MIRROR = "https://github.com/lexifina/china-law/blob/"
ISSUE = {"宪法": 442, "宪法相关法": 442, "民法商法": 443, "行政法": 444, "经济法": 445,
         "社会法": 446, "生态环境法": 447, "刑法": 448, "诉讼与非诉讼程序法": 449}
SEED = "pilot-20261213|"


def read(path):
    return path.read_text(encoding="utf-8")


def rows(path):
    return [json.loads(line) for line in read(path).splitlines() if line.strip()]


def digest(text):
    return sha256(text.encode("utf-8")).hexdigest()


def canonical(obj):
    return json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(",", ":"), allow_nan=False)


def source_locations(root):
    """Use actual paths from S, never guess mirror names from article numbers."""
    locations = {}
    pattern = re.compile(r'^def s_([\d_]+) : Sec := ⟨"[^"]+", "(cn_\d+_\d+)", .*?, "([^"]+)", (\d+), \d+, \[')
    for path in (root / "CnLawNational/S").rglob("*.lean"):
        for line in read(path).splitlines():
            if match := pattern.match(line):
                article, law, file, number = match.groups()
                key = law, article
                if key in locations:
                    raise ValueError(f"Ambiguous source {key}")
                locations[key] = f"{file}#L{number}"
    return locations


def conditions(root, modules):
    """Offline lookup over the generator's one-line Item format. Never execute Lean input."""
    index = defaultdict(list)
    pattern = re.compile(r'^def i_\d+ : Item := ⟨⟨(CnLawNational\.S\.\w+\.S\d+)\.s_([\d_]+), '
                         r'"(\d+)", some \d+⟩, \[⟨(.*)⟩\], true⟩$')
    for path in (root / "CnLawNational/N").rglob("*.lean"):
        for line in read(path).splitlines():
            if not line.startswith("def i_"):
                continue
            match = pattern.fullmatch(line)
            if not match:
                raise ValueError(f"Unexpected compiled rule in {path}")
            module, article, para, rules = match.groups()
            for rule in rules.split("⟩, ⟨"):
                kind, values = rule.split(", ", 1)
                who, what, cond, exc, when, amt, scope, refs, quote = json.loads("[" + values + "]")
                key = (modules[module], article, int(para), re.sub(r"\s+", "", who),
                       kind.removeprefix("."), what, quote)
                index[key].append([cond, exc, when, amt, scope])
    return index


def pair_records(root, skeleton):
    laws = {x["law_id"]: x for x in skeleton["statutes"]}
    index = conditions(root, {v["module"]: k for k, v in laws.items()})
    paths = source_locations(root)
    mirror = MIRROR + skeleton["pinned_mirror_commit"] + "/"
    pairs = []
    for row in rows(root / "results/national_300_norms/norm_tension_candidates.jsonl"):
        law = row["law_id"]
        meta = laws[law]
        if any(row[k] != meta[k] for k in ["title_zh", "department"]):
            raise ValueError(f"Mismatched law {law}")
        sides = []
        for side in ("norm_a", "norm_b"):
            x = row[side]
            key = (law, x["article"], int(x["para"]), row["actor"], x["kind"], x["what"], x["quote"])
            hits = index[key]
            label = "第" + x["article"].replace("_", "条之")
            if "_" not in x["article"]:
                label += "条"
            label += f"第{x['para']}款"
            sides.append(dict(label=label, kind=x["kind"], quote=x["quote"], matches=hits,
                              url=mirror + paths[law, x["article"]]))
        # Same identity as the evidence/conditions tools in #1487 and #1492.
        raw = canonical(row)
        pairs.append(dict(id=digest(raw), dep=row["department"], title=row["title_zh"],
                          date=meta["effective_date"], actor=row["actor"], sides=sides,
                          sampleKey=digest(SEED + raw), band=row["overlap_score"] >= 5))
    return pairs


def is_open(row):
    return row.get("status") not in {"confirmed", "independent", "adopted", "decision"}


GROUP_NAMES = ("premises", "pairs", "arithmetic", "references")


def available(row, focus=""):
    """Select unclaimed questions using the same status rules as the public queue."""
    if not is_open(row) or (row.get("claimed") and row.get("status") != "reopened"):
        return False
    return not focus or any(focus in field for field in (row["dep"], row["title"], row["id"], *row.get("aliases", [])))


def sample(pairs):
    buckets = defaultdict(list)
    for row in pairs:
        if is_open(row):
            buckets[row["dep"], row["band"]].append(row)
    def key(row):
        return row["sampleKey"]

    return sorted((x for b in buckets.values() for x in sorted(b, key=key)[:5]), key=key)


def attach_events(by_id, events):
    """Use the shared public history, including decisions on merged source IDs."""
    for rid, history in events.items():
        row = by_id[rid]
        for event in history:
            kind = event["kind"]
            link = dict(kind=kind, note=event["note"],
                        source=f"issues/{event['issue']}#issuecomment-{event['comment']}")
            if event.get("pr"):
                link["pr"] = event["pr"]
            links = row.setdefault("links", [])
            if link not in links:
                links.append(link)
            if kind == "decision":
                row["status"] = "decision"
            elif kind == "claim":
                row["claimed"] = True


def evidence(root, records, events=None):
    """Only explicit, individually attributable evidence can advance legal review."""
    by_id = {}
    for row in records:
        for rid in [row["id"], *row.get("aliases", [])]:
            if rid in by_id:
                raise ValueError(f"Duplicate record identifier {rid}")
            by_id[rid] = row
    attach_events(by_id, events or {})
    for path in sorted((root / "docs/review/links").glob("*.jsonl")):
        for link in rows(path):
            kind = link["kind"]
            if not link.get("ids") or len(set(link["ids"])) != len(link["ids"]):
                raise ValueError(f"Missing or duplicate review IDs in {path}")
            if kind not in {"work", "opinion", "self", "independent", "adopted", "reopened"}:
                raise ValueError(f"Unknown evidence type in {path}")
            if not re.fullmatch(r"(?:issues|pull|discussions)/[1-9]\d*(?:#[\w-]+)?", link["source"]):
                raise ValueError(f"Invalid evidence URL in {path}")
            matched = {by_id[rid]["id"]: by_id[rid] for rid in link["ids"]}
            for rid, row in matched.items():
                if kind in {"independent", "adopted", "reopened"}:
                    if not all(link.get(k, "").strip() for k in ("reviewer", "reason", "edition")):
                        raise ValueError(f"Missing legal review evidence: {rid}")
                    if link["edition"] != row["edition"]:
                        raise ValueError(f"Check edition before reusing {rid}")
                    if kind == "adopted" and row.get("status") not in {"independent", "confirmed", "decision"}:
                        raise ValueError(f"Independent review missing for {rid}")
                    row["status"] = kind
                row.setdefault("links", []).append(link)


def semantic_records(root, edition):
    folder = root / "reports/national_300_semantic_audit"
    candidates = rows(folder / "survived_candidates.jsonl")
    if json.loads(read(folder / "summary.json"))["pinned_mirror_commit"] != edition:
        raise ValueError("Review the semantic scan edition")
    import review_ledger
    proof = review_ledger.candidates()
    events = review_ledger.group_events(rows(root / "results/national_300_semantic_audit/review_events.jsonl"), proof)
    zlinks = defaultdict(list)
    result = []
    for x in candidates:
        p = proof[x["id"]]
        title = p.get("scope_title") or x["refined_title"] or x["headline"]
        for zid in p.get("z3_finding_ids", []) + ([p["z3_finding_id"]] if p.get("z3_finding_id") else []):
            zlinks[zid].append(x["id"])
        name, line, num = p["location"]
        path = (folder / name).relative_to(root).as_posix()
        result.append(dict(id=x["id"], dep=x["department"], date=x["effective"], title="《"+x["short_title"]+"》"+p["article"],
                           headline=title, number=int(num), url=REPO+f"blob/main/{path}#L{line}",
                           quote=x["quote"], example=x["counterexample"], objection=x["skeptic_reason"],
                           high=x["verdict"] == "CONFIRMED_HIGH", proof=p["lean_file"], line=p.get("proof_line"), summary=p["summary_zh"],
                           theorems=p["theorems"]))
    return sorted(result, key=lambda r: (ISSUE[r["dep"]], r["dep"], r["number"])), zlinks, events


def questions(root, semantic, pairs, numeric, texts):
    """Use the portal's live deduplication and preserve every source as evidence."""
    from build_defect_ledger import build_ledger

    groups = [[], pairs, [], []]
    sources = {r["id"]: r for r in semantic + numeric + texts}
    if len(sources) != len(semantic + numeric + texts):
        raise ValueError("Duplicate scan ID")
    for item in build_ledger(root)["items"]:
        ids = [s["id"] for s in item["source_ids"]]
        primary = item["primary_id"]
        if primary not in ids or item["review_bucket"] not in {"confirmed", "candidate_to_review"}:
            raise ValueError(f"Unknown ledger entry {primary}")
        parts = [sources.pop(rid) for rid in ids if rid in sources]
        # Put each question in one place even if it appears in several scans.
        channels = item["source_channels"]
        group = 2 if "national_z3_300" in channels else (
            3 if item["id"].startswith("national_static_300:") else 0)
        row = next((r.copy() for r in parts if r["id"] == primary), None)
        if not row:
            row = dict(title=item["citation_zh"], headline=item["title_zh"],
                       quote=item["quote"], example=item["counterexample_zh"],
                       summary=item["summary_zh"], url=item["official_url"], proof=item["lean_file"])
        row.update(id=primary, aliases=[rid for rid in ids if rid != primary],
                   dep=item["department"], high=item["priority"] == "high",
                   other=[r for r in parts if r["id"] != primary])
        if item["review_bucket"] == "confirmed":
            row["status"] = "confirmed"
        groups[group].append(row)
    for row in sources.values():
        if row["dep"] != "行政法规":
            raise ValueError(f"Missing from ledger: {row['id']}")
        groups[3].append(row)
    return groups


def collect(root=ROOT):
    skeleton = json.loads(read(root / "reports/national_300_skeleton_index.json"))
    edition = skeleton["pinned_mirror_commit"]
    pairs = pair_records(root, skeleton)
    semantic, zlinks, events = semantic_records(root, edition)
    numeric = json.loads(read(root / "results/national_300_z3/z3_findings.json"))
    if numeric["summary"]["pinned_mirror_commit"] != edition:
        raise ValueError("Review the numeric scan edition")
    z3 = [dict(id=x["id"], dep=x["department"], title=x["citation_zh"], quote=x["words"],
               headline=x["inversion_or_conflict_band"], example=x["explanation_zh"], url=x["official_url"],
               proof=x["lean_file"], related=zlinks.get(x["id"], []), overlap=x["in_semantic_audit"])
          for x in numeric["findings"]]
    if set(zlinks) - {x["id"] for x in z3}:
        raise ValueError("Stale numeric links")
    static = [dict(id=x["id"], dep=x["department"], title=x["citation"], quote=x["words"],
                   headline=x["target_citation"], example=x["explanation"], kind=x["kind"], url=x["official_url"])
              for folder in ("national_310", "admin_regs") for x in rows(root / f"results/{folder}/faults.jsonl")]
    groups = questions(root, semantic, pairs, z3, static)
    records = [r for group in groups for r in group]
    for r in records:
        r["edition"] = edition
        r["issue"] = ISSUE.get(r["dep"], 1599)
        if r.get("proof") and not (root / r["proof"]).is_file():
            raise ValueError(f"Missing proof file {r['proof']}")
    evidence(root, records, events)
    for row in records:
        # A new source version or a request for another review invalidates local completion.
        changes = [x for x in row.get("links", []) if x["kind"] in {"reopened", "revision"}]
        material = [row.get(k) for k in ("id", "edition", "title", "headline", "actor", "sides",
                                          "quote", "example", "summary", "objection", "other")]
        row["key"] = digest(canonical([material, changes]))[:24]
    return dict(groups=groups, pilot=sample(pairs), date=skeleton["as_of_date"], repo=REPO, edition=edition)


def render(root, data, lang, pilot, portable=False):
    site = root / "site"
    en = lang == "en"
    name = "pilot.html" if pilot else "review.html"
    title = (("Three-Question Review Pilot" if en else "三题一轮 · 条款复核试点") if pilot else
             ("Review Provisions by Question" if en else "按问题复核法条"))
    home = read(site / ("en" if en else "") / "index.html")
    header = home[home.index('<div class="progress-bar"'):home.index("<main")]
    header = header.replace(' aria-current="page"', '')
    switch = ("../" if en else "en/") + name
    header = re.sub(r'(class="lang-switch" href=")[^"]+', r"\g<1>" + switch, header)
    footer = home[home.index('<footer class="site-footer"'):home.index("</footer>")+9]
    footer = '<footer class="site-footer"><div class="footer-inner">' + footer[footer.index('<div class="footer-links">'):]
    prefix = "../" if en else ""
    if portable:
        # Keep local review/pilot and language links. The rest of the portal lives online.
        def online(m):
            url = m[1]
            if url == switch or ":" in url or url.startswith("#"):
                return m[0]
            return 'href="https://lean-cn-law.com/' + ("en/" if en else "") + url + '"'
        header = re.sub(r'href="([^"]+)"', online, header)
        footer = re.sub(r'href="([^"]+)"', online, footer)
    payload = dict(data)
    payload["practice"] = pilot
    center = "defects/index.html"
    payload["reviewCenter"] = ("https://lean-cn-law.com/" + ("en/" if en else "") + center
                               if portable else center)
    payload["pilot"] = [x["id"] for x in data["pilot"]]
    raw = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    styles, scripts = "", ""
    for sheet, script in (("style", "app"), ("review", "review")):
        if portable:
            css = read(site / f"assets/{sheet}.css")
            for name in ("neuvillette-silhouette-light.png", "neuvillette-silhouette-dark.png"):
                image = base64.b64encode((site / "figures" / name).read_bytes()).decode("ascii")
                css = css.replace("../figures/" + name, "data:image/png;base64," + image)
            css = css.replace('url("../figures/neuvillette-crest.png")', "none")
            styles += f"<style>{css}</style>\n"
            scripts += "<script>" + read(site / f"assets/{script}.js") + "</script>\n"
        else:
            styles += f'<link rel="stylesheet" href="{prefix}assets/{sheet}.css">\n'
            scripts += f'<script src="{prefix}assets/{script}.js"></script>\n'
    head_links = "" if portable else "\n".join(line for line in home.splitlines()
                                               if "fonts.googleapis.com/css" in line or 'rel="icon"' in line)
    return f"""<!doctype html>
<html lang="{'en' if en else 'zh-CN'}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · LEAN-CHINA-LAW</title>
{head_links}
{styles}</head>
<body>
{header}
<main class="portal-shell review" id="review">
<noscript>{'Please enable JavaScript to browse the records.' if en else '请启用 JavaScript 浏览复核记录。'}</noscript>
</main>
{footer}
<script type="application/json" id="review-data">{raw}</script>
{scripts}</body></html>
"""


def build(root=ROOT, destination=None, check=False):
    data = collect(root)
    data["revision"] = digest(canonical(data))
    if not check and not destination:
        (root / "site/review-version.json").write_bytes((canonical(data["revision"]) + "\n").encode())
    for lang in ("zh", "en"):
        directory = (destination or root / "site") / ("en" if lang == "en" else "")
        for pilot in (False, True):
            page = render(root, data, lang, pilot, portable=destination is not None)
            if not check:
                directory.mkdir(exist_ok=True, parents=True)
                (directory / ("pilot.html" if pilot else "review.html")).write_text(
                    page, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--portable", type=Path, help="Write self-contained pages outside the site")
    build(destination=cli.parse_args().portable)
