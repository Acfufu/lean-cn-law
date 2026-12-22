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
    from numeric_rule_trace import source_lines

    locations = {}
    pattern = re.compile(r'^def s_([\d_]+) : Sec := ⟨"[^"]+", "(cn_\d+_\d+)", .*?, "([^"]+)", (\d+), \d+, \[')
    for path in (root / "CnLawNational/S").rglob("*.lean"):
        for line in source_lines(path):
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
            link_issue = event.get("source_issue", event["issue"])
            link = dict(kind=kind, note=event["note"],
                        source=f"issues/{link_issue}#issuecomment-{event['comment']}")
            if event.get("pr"):
                link["pr"] = event["pr"]
            links = row.setdefault("links", [])
            if link not in links:
                links.append(link)
            if kind == "decision":
                row["status"] = "decision"
                if "disposition" in event:
                    row["disposition"] = event["disposition"]
            elif kind == "claim":
                row["claimed"] = True


DISPOSITIONS = frozenset({"legislativeDefect", "interpretiveGap", "constructiveLeave", "falsePositive"})


def evidence(root, records, events=None, *, retired_split_ids=None):
    """Only explicit, individually attributable evidence can advance legal review."""
    retired_map = retired_split_ids
    if retired_map is None:
        shards_dir = root / "data/defect_findings"
        if shards_dir.is_dir() and any(shards_dir.glob("*.json")):
            from build_defect_ledger import load_and_validate_defect_shards
            retired_map = load_and_validate_defect_shards(root).get("retired_split_ids", {})
        else:
            retired_map = {}
    by_id = {}
    for row in records:
        for rid in [row["id"], *row.get("aliases", [])]:
            if rid in by_id:
                raise ValueError(f"Duplicate record identifier {rid}")
            by_id[rid] = row
    attach_events(by_id, events or {})
    links_dir = root / "docs/review/links"
    for path in sorted(links_dir.glob("*.jsonl")) if links_dir.is_dir() else ():
        for link in rows(path):
            kind = link["kind"]
            if not link.get("ids") or len(set(link["ids"])) != len(link["ids"]):
                raise ValueError(f"Missing or duplicate review IDs in {path}")
            if kind not in {"work", "opinion", "self", "independent", "adopted", "reopened"}:
                raise ValueError(f"Unknown evidence type in {path}")
            if not re.fullmatch(r"(?:issues|pull|discussions)/[1-9]\d*(?:#[\w-]+)?", link["source"]):
                raise ValueError(f"Invalid evidence URL in {path}")
            if "disposition" in link:
                disposition = link["disposition"]
                if kind != "adopted" or not isinstance(disposition, str) or disposition not in DISPOSITIONS:
                    raise ValueError(f"Invalid disposition in {path}")
            for rid in link["ids"]:
                if rid in retired_map:
                    raise ValueError(
                        f"Review link in {path} references retired pre-split finding ID {rid!r} "
                        f"(split across paragraphs into {retired_map[rid]}); "
                        "re-attribute or reopen/re-adopt on the specific paragraph ID(s)"
                    )
            matched = {by_id[rid]["id"]: by_id[rid] for rid in link["ids"]}
            for rid, row in matched.items():
                if kind in {"independent", "adopted", "reopened"}:
                    if not all(isinstance(link.get(k), str) and link.get(k, "").strip()
                               for k in ("reviewer", "reason", "edition")):
                        raise ValueError(f"Missing legal review evidence: {rid}")
                    if link["edition"] != row["edition"]:
                        raise ValueError(f"Check edition before reusing {rid}")
                    if kind == "adopted" and row.get("status") not in {"independent", "confirmed", "decision"}:
                        raise ValueError(f"Independent review missing for {rid}")
                    row["status"] = kind
                    if kind == "adopted":
                        if "disposition" in link:
                            if row.get("disposition") is not None and row["disposition"] != link["disposition"]:
                                raise ValueError(
                                    f"Conflicting review disposition for {rid}: "
                                    f"{row['disposition']!r} vs {link['disposition']!r}"
                                )
                            row["disposition"] = link["disposition"]
                        elif row.get("status") != "adopted":
                            row.pop("disposition", None)
                    elif kind == "reopened":
                        row.pop("disposition", None)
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


def questions(ledger, semantic, pairs, numeric, texts):
    """Use the portal's live deduplication and preserve every source as evidence."""
    groups = [[], pairs, [], []]
    sources = {r["id"]: r for r in semantic + numeric + texts}
    if len(sources) != len(semantic + numeric + texts):
        raise ValueError("Duplicate scan ID")
    for item in ledger["items"]:
        ids = [s["id"] for s in item["source_ids"]]
        primary = item["primary_id"]
        if primary not in ids or item["review_bucket"] not in {"confirmed", "candidate_to_review", "resolved_false_positive"}:
            raise ValueError(f"Unknown ledger entry {primary}")
        parts = [sources.pop(rid) for rid in ids if rid in sources]
        # Put each question in one place even if it appears in several scans.
        channels = item["source_channels"]
        group = 2 if ("national_z3_300" in channels or "admin_regs_z3" in channels) else (
            3 if (item["id"].startswith("national_static_300:") or item["id"].startswith("ji_static_audit:")) else 0)
        row = next((r.copy() for r in parts if r["id"] == primary), None)
        if not row:
            row = dict(title=item["citation_zh"], headline=item["title_zh"],
                       quote=item["quote"], example=item["counterexample_zh"],
                       summary=item["summary_zh"], url=item["official_url"],
                       proof=item["_source_proofs"][primary]["lean_file"])
        extra_legacy = [
            lid for lid in (item.get("legacy_ids") or ())
            if lid != primary and lid not in ids
        ]
        row.update(id=primary, aliases=[*(rid for rid in ids if rid != primary), *extra_legacy],
                   dep=item["department"], high=item["priority"] == "high",
                   other=[r for r in parts if r["id"] != primary])
        # Preserve source associations before the public unions hide shared proofs.
        # Semantic cards already carry the ordered, scope-corrected proof index.
        cards = {r["id"]: r for r in [row, *row["other"]]}
        extra = []
        for source in item["source_ids"]:
            if source["channel"] == "national_semantic_300":
                continue
            rid = source["id"]
            binding = item["_source_proofs"][rid]
            card = cards.get(rid)
            if card is None:
                # Evidence only. Do not invent a separate display card.
                card = dict(id=rid)
                extra.append(card)
            if not card.get("proof") and binding["lean_file"]:
                card["supportFile"] = binding["lean_file"]
            support = sorted(set(binding["lean_theorems"]) - set(card.get("theorems", [])))
            if support:
                card["support"] = support
        row["evidence"] = dict(files=sorted(set(item["lean_files"])),
                               theorems=sorted(set(item["lean_theorems"])),
                               sources=sorted([s["channel"], s["id"]] for s in item["source_ids"]))
        if extra:
            row["evidence"]["extra"] = extra
        if item["review_bucket"] == "confirmed":
            row["status"] = "confirmed"
        elif item["review_bucket"] == "resolved_false_positive":
            row["status"] = "decision"
        groups[group].append(row)
    for row in sources.values():
        if row["dep"] != "行政法规":
            raise ValueError(f"Missing from ledger: {row['id']}")
        groups[3].append(row)
    return groups


def source_material(source):
    """Keep the proof selected by review_ledger first. Other references form a set."""
    names = source.get("theorems", [])
    first = names[0] if names else None
    # Numbered entries link to the report. Other links identify the legal source.
    url = "" if "number" in source else source.get("url") or ""
    base, _, fragment = url.partition("#")
    if re.fullmatch(r"L\d+(?:-L?\d+)?", fragment):
        url = base
    fields = ("id", "date", "title", "headline", "quote", "example", "summary", "objection", "kind", "proof")
    material = {k: source.get(k) for k in fields}
    if not material["proof"] and source.get("supportFile"):
        material["proof"] = source["supportFile"]
    # The ledger prints a JSON witness in the example. Key order is not evidence.
    prefix = "Z3 边界见证："
    example = material["example"] or ""
    if example.startswith(prefix + "{"):
        try:
            material["example"] = prefix + canonical(json.loads(example[len(prefix):]))
        except json.JSONDecodeError:
            pass  # The ledger also accepts free-form witness text.
    return dict(material, url=url, related=sorted(set(source.get("related", []))),
                theorem=first, support=sorted((set(names) - {first}) | set(source.get("support", []))))


def review_changes(row):
    return [x for x in row.get("links", []) if x["kind"] in {"reopened", "revision"}]


def evidence_material(row):
    """Canonical evidence for one unified ledger question, independent of navigation and display."""
    evidence = row["evidence"]
    # Preserve the sequence of review requests, not the order of IDs in a batch.
    changes = [dict(x, ids=sorted(x["ids"])) if "ids" in x else x for x in review_changes(row)]
    other = [*row["other"], *evidence.get("extra", [])]
    return dict(edition=row["edition"], sources=sorted(evidence["sources"]),
                files=sorted(set(evidence["files"])), theorems=sorted(set(evidence["theorems"])),
                primary=source_material(row), aliases=sorted(row["aliases"]),
                other=sorted(map(source_material, other), key=lambda source: source["id"]),
                changes=changes)


def question_key(row):
    if "evidence" in row:
        material = evidence_material(row)
    else:
        # Preserve the existing key format for pairs and non-ledger static questions.
        fields = ("id", "edition", "title", "headline", "actor", "sides", "quote", "example",
                  "summary", "objection", "other")
        material = [[row.get(k) for k in fields], review_changes(row)]
    return digest(canonical(material))[:24]


def scan_inputs(root, edition):
    """Keep the one edition advertised by the page and the offline exchange consistent."""
    results = root / "results"
    for folder in ("national_310", "ji_static_audit", "admin_regs"):
        if json.loads(read(results / folder / "summary.json"))["pinned_mirror_commit"] != edition:
            raise ValueError(f"Review the {folder} scan edition")
    scans = {}
    for folder in ("national_300_z3", "admin_regs_z3"):
        doc = json.loads(read(results / folder / "z3_findings.json"))
        if doc["summary"]["pinned_mirror_commit"] != edition:
            raise ValueError(f"Review the {folder} scan edition")
        scans[folder] = doc["findings"]
    return scans


def scope_question(root):
    """Offer one audited model comparison for review, outside the defect ledger.

    The curated card pins the compiled reading and witness. Never carry it forward
    to edited sources automatically. No theorem, approval or reviewer is inferred.
    """
    card = root / "docs/review/standing-committee-scope.json"
    if not card.is_file():
        return None
    spec = json.loads(read(card))
    binding = spec["binding"]
    declaration = "CnLaw.Semantics.Constitution.LocalOrgans.standingCommitteeScope"
    module = "CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Establishment"
    model = module.replace(".", "/") + ".lean"
    witness = "scripts/norm_verify_witnesses.lean"
    generated = "CnLaw/Generated/Constitution/NormVerify.lean"
    registry = "scripts/norm_verify_registrations.json"
    regressions = "data/norm_verify_required_regressions.json"
    if not all((root / p).is_file() for p in (model, witness, generated, registry, regressions)):
        return None
    # Exact reading projection from Discovery + ReviewReadings, reviewed separately
    # from the question wording. A different reading needs a new reviewed mapping.
    if digest(canonical(binding)) != "fd96a1b017945fc2232256e99fee2b0898b54ee0d531731e424feec89a1c1470":
        return None
    # Keep the reviewed edition separate from the portal's corpus-wide edition.
    corpus = root / "corpus/constitution-history"
    text = corpus / "edition-2018.txt"
    if not text.is_file() or not (corpus / "sources.json").is_file():
        return None
    editions = [e for e in json.loads(read(corpus / "sources.json")) if e["file"] == text.name]
    body = read(text)
    if (len(editions) != 1 or editions[0]["edition"] != binding["edition"] or
            editions[0]["law_id"] != binding["law"] or editions[0]["source"] != spec["url"] or
            editions[0]["body_sha256"] != "68431ae41b965d0f9c2c06588f0933873c91c6b7e8de1987f865a63485804cdb" or
            digest(body) != editions[0]["body_sha256"] or binding["quotation"] not in body.splitlines()):
        return None
    registrations = json.loads(read(root / registry))
    sources = [s for s in registrations["sources"]
               if s["law"] == binding["law"] and s["edition"] == binding["edition"]]
    if (len(sources) != 1 or sources[0]["declaration"] != "NormSemanticsPilot.constitution" or
            digest(canonical(sources[0])) != spec["sourceDigest"]):
        return None
    snapshot = sources[0]["declaration"]
    owners = [g for g in registrations["groups"] if g["module"] == sources[0]["owner"]]
    if (len(owners) != 1 or module not in owners[0]["imports"] or
            snapshot not in owners[0].get("sources", [])):
        return None
    # The generated guard alone can survive a removed or replaced snapshot.
    # Pin its compiled N and S inputs, including the imported parts, as a unit.
    leaves = [root / "CnLawNational" / layer / "Constitution/S001.lean" for layer in ("N", "S")]
    files = [f for leaf in leaves for f in (leaf, *sorted(leaf.with_suffix("").glob("Part*.lean")))]
    if not all(f.is_file() for f in files):
        return None
    snapshot_digest = digest(canonical([read(f) for f in files]))
    if snapshot_digest != "7c1ae5f2227ceeb0810d10cdb3a5d61b5694e479faf043e5b5decef00d13d33e":
        return None
    function = declaration + "Review"
    check = dict(function=function, arguments=[dict(declaration=declaration), dict(declaration=snapshot)])
    checks = json.loads(read(root / regressions))
    if [c for c in checks if c["function"] == function] != [check]:
        return None

    owner = read(root / generated)
    call = f"({function}\n    {declaration}\n    {snapshot})"
    guard = "#guard (fun results : List Bool => !results.isEmpty && results.all id)\n  " + call
    # Compare the exact source and its active lines at the same position.
    # A copied guard inside a comment must not validate a different live guard.
    from sync_registry import strip_lean_comments_and_strings

    def active_blocks(text, blocks):
        lines = strip_lean_comments_and_strings(text).splitlines()
        for block in blocks:
            target = "\n" + block + "\n"
            if text.count(target) != 1:
                return False
            start = text.count("\n", 0, text.index(target) + 1)
            expected = strip_lean_comments_and_strings(block).splitlines()
            if lines[start:start + len(expected)] != expected:
                return False
        return True

    def matches(text, first, last, expected):
        if text.count(first) != 1 or text.count(last) != 1:
            return False
        fragment = text[text.index(first):text.index(last)].strip()
        return digest(fragment) == expected and active_blocks(text, [fragment])

    source = sources[0]
    snapshot_block = (
        f"def {snapshot} : CnLawNormVerify.Snapshot :=\n"
        f'  {{ law := "{source["law"]}", edition := "{source["edition"]}", items := {source["items"]} }}\n'
        f'#guard CnLawNormVerify.snapshotMatchesSource {snapshot} {source["statute"]} "{source["effective"]}"\n'
        f'#guard {source["fingerprint"]} == "{source["sha256"]}"'
    )
    entry = root / "CnLaw/Generated/NormVerify.lean"
    if (not entry.is_file() or not active_blocks(read(entry), ["import " + source["owner"]]) or
            not active_blocks(owner, ["import " + module, "import CnLawNational.N.Constitution.S001",
                                      "import CnLawNational.S.Constitution.S001", snapshot_block, guard]) or
            not matches(read(root / model), "@[legal_model] def requiresStandingCommittee ",
                        "@[legal_model] def standingCommitteeScopeMapping ", spec["modelDigest"]) or
            not all(matches(text, "private def standingTemplate : Norm", "def compareRoles ",
                            spec["reviewDigest"]) for text in (read(root / witness), owner))):
        return None
    rid = digest("norm-review/" + declaration)[:12]
    fields = {k: spec[k] for k in ("title", "headline", "example", "objection", "url")}
    if (any(not isinstance(v, str) or not v.strip() for v in fields.values()) or
            fields["url"] != "https://www.cac.gov.cn/2018-03/22/c_1122572643.htm"):
        return None
    return dict(**fields, id=rid, dep="宪法", date=binding["edition"], quote=binding["quotation"],
                summary=f"仅核对层级范围。{binding['readingDetail']['scopeNote']} "
                        f"{function}({declaration}, {snapshot})",
                proof=model, aliases=[], other=[], high=False, theorems=[],
                kind="norm_verify/" + digest(canonical([spec, check, snapshot_digest])),
                evidence=dict(sources=[["norm_verify", rid]], files=[model, witness, generated], theorems=[]))


def collect(root=ROOT, *, ledger=None):
    skeleton = json.loads(read(root / "reports/national_300_skeleton_index.json"))
    edition = skeleton["pinned_mirror_commit"]
    pairs = pair_records(root, skeleton)
    semantic, zlinks, events = semantic_records(root, edition)
    scans = scan_inputs(root, edition)
    dates = {x["law_id"]: x["effective_date"] for x in skeleton["statutes"]}
    admin_dates = {x["id"]: x["effective_date"] for x in scans["admin_regs_z3"]}
    # An explicit declaration can be shared by multiple sources in the same ledger item.
    z3 = [dict(id=x["id"], dep=x["department"], title=x["citation_zh"], quote=x["words"],
               date=dates[x["law_id"]], theorems=[x["lean_decl"]] if x["lean_decl"] else [],
               headline=x["inversion_or_conflict_band"], example=x["explanation_zh"], url=x["official_url"],
               proof=x["lean_file"], related=zlinks.get(x["id"], []), overlap=x["in_semantic_audit"])
          for x in scans["national_300_z3"]]
    if set(zlinks) - {x["id"] for x in z3}:
        raise ValueError("Stale numeric links")
    static = [dict(id=x["id"], dep=x["department"], title=x["citation"], quote=x["words"],
                   headline=x["target_citation"], example=x["explanation"], kind=x["kind"], url=x["official_url"])
              for folder in ("national_310", "admin_regs") for x in rows(root / f"results/{folder}/faults.jsonl")]
    if ledger is None:
        from build_defect_ledger import build_ledger
        ledger = build_ledger(root, include_source_proofs=True)
    groups = questions(ledger, semantic, pairs, z3, static)
    scope = scope_question(root)
    if scope is not None:
        groups[0].append(scope)
    records = [r for group in groups for r in group]
    for r in records:
        for part in [r, *r.get("other", [])]:
            if part["id"] in admin_dates:
                part["date"] = admin_dates[part["id"]]
        r["edition"] = edition
        r["issue"] = ISSUE.get(r["dep"], 1599)
        if r.get("proof") and not (root / r["proof"]).is_file():
            raise ValueError(f"Missing proof file {r['proof']}")
    evidence(root, records, events)
    for row in records:
        row["key"] = question_key(row)
    return dict(groups=groups, pilot=sample(pairs), date=skeleton["as_of_date"], repo=REPO, edition=edition)


def render(root, data, lang, pilot, portable=False, *, verdicts=None):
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
    if not pilot:
        payload["verdicts"] = verdicts or {}
    center = "defects/index.html"
    payload["reviewCenter"] = ("https://lean-cn-law.com/" + ("en/" if en else "") + center
                               if portable else center)
    payload["pilot"] = [x["id"] for x in data["pilot"]]
    raw = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    styles, scripts = "", ""
    for sheet, script in (("style", "app"), ("review", "review")):
        if script == "review" and not pilot:
            if portable:
                scripts += "<script>" + read(site / "assets/practice.js") + "</script>\n"
            else:
                scripts += f'<script src="{prefix}assets/practice.js"></script>\n'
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


def render_outputs(root=ROOT, destination=None, *, cross_source=None):
    """Yield all review pages and, for the live site, their shared revision last."""
    import build_cross_review
    from build_defect_ledger import build_ledger
    from practice_portal import matched_verdicts, read_verdicts

    ledger = build_ledger(root, include_source_proofs=True)
    data = collect(root, ledger=ledger)
    yield from build_cross_review.render_outputs(root, data, destination, cross_source)
    # Keep evidence outside the review fingerprint and the blind pilot.
    verdicts = matched_verdicts(ledger, read_verdicts(root))
    data["revision"] = digest(canonical(data))
    for lang in ("zh", "en"):
        directory = (destination or root / "site") / ("en" if lang == "en" else "")
        for pilot in (False, True):
            page = render(root, data, lang, pilot, portable=destination is not None, verdicts=verdicts)
            yield directory / ("pilot.html" if pilot else "review.html"), page
    if destination is None:
        yield root / "site/review-version.json", canonical(data["revision"]) + "\n"


def build(root=ROOT, destination=None, check=False, *, cross_source=None):
    from generation.site_output import write_if_changed
    from sync_registry import reuse_theorem_scans

    # The community website and portable exports run this entry point directly.
    with reuse_theorem_scans():
        for path, content in render_outputs(root, destination, cross_source=cross_source):
            if not check:
                write_if_changed(path, content)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--portable", type=Path, help="Write self-contained pages outside the site")
    cli.add_argument("--cross-source", help="Portable cross-review replay source as OWNER/REPO@COMMIT")
    cli.add_argument("--check", action="store_true", help="Validate without writing pages")
    args = cli.parse_args()
    try:
        build(destination=args.portable, check=args.check, cross_source=args.cross_source)
    except ValueError as exc:
        cli.error(str(exc))
