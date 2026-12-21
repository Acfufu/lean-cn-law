"""Check interpretation consequences in a trusted checkout, without importing review decisions.

    python3 scripts/interpretation_impact.py
    python3 scripts/interpretation_impact.py --key legacy.waive.16.pair retained

    python3 scripts/interpretation_impact.py --source property_service_interp 2020-12-23 2 2

Always run both modules and check the whole set before selecting a claim.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
DRIVER = Path("CnLawNormVerify/InterpretationImpact.lean")
PROPERTY = "CnLaw.Semantics.CivilCommercial.Contracts.PropertyOvercharge"
LEGACY = "CnLaw.Semantics.CivilCommercial.Succession.LegacyAcceptance"
STANDARD = {"propext", "Classical.choice", "Quot.sound"}


def expectations():
    """Independent business expectations. Neither proof order nor output order is a key."""
    yes_no = ("yes", "no")
    missing = ("unavailable", "unavailable")
    rows = {}

    def add(start, case, **claims):
        scope = 'Fee' if case.startswith('property.') else 'Legacy'
        for index, (claim, pair) in enumerate(claims.items(), start):
            rows[case, claim] = (f'Impact.{scope}.row{index}', list(pair))

    add(1, "property.paid.pair", classification=yes_no, refund=yes_no,
        amount=(100, "unavailable"), available=(True, False))
    add(5, "property.paid.addition", refund=yes_no)
    add(6, "property.paid.same_id", refund=yes_no)
    add(7, "property.paid.equivalent", amount=(100, 100))
    add(8, "property.paid.domain", amount=(100, 100))
    add(9, "property.unpaid.pair", classification=yes_no, defense=yes_no, refund=("no", "no"))
    add(12, "property.unpaid.equivalent", refund=("no", "no"))
    add(13, "property.unpaid.domain", amount=("unavailable", "outside"))
    add(14, "property.unknown.pair", classification=("unknown", "no"),
        refund=("unknown", "no"), amount=missing)
    add(17, "property.outside.pair", classification=("outside", "outside"))
    for start, sample in [(18, "absent"), (21, "zero"), (24, "cent")]:
        add(start, f"property.{sample}.pair", classification=yes_no, refund=yes_no,
            amount=(1, "unavailable") if sample == "cent" else missing)

    join = ("exclude", "joinAsCoPlaintiff")
    add(27, "legacy.accept.75.pair", statementWindow=("late", "within"), step=join,
        retained=(False, True), join=(False, True))
    add(31, "legacy.accept.75.addition", step=join)
    add(32, "legacy.accept.75.same_id", step=join)
    add(33, "legacy.accept.75.equivalent", step=("exclude", "exclude"))
    for start, day, window in [(34, 75, "within"), (38, 15, "late"),
                               (42, 16, "unestablished"), (46, 17, "within")]:
        add(start, f"legacy.waive.{day}.pair", statementWindow=("late", window),
            step=("exclude", "needsEvidence" if day == 16 else "exclude"),
            retained=(False, "unknown" if day == 16 else False), join=(False, False))
    return rows


def direction(case):
    if case.startswith("legacy."):
        return ["caseDeath", "Review.alt" if case.endswith(".equivalent") else "draftNotice"]
    return ["strict", {"equivalent": "Fee.alt", "domain": "strict restricted"}.get(
        case.rsplit(".", 1)[1], "existingTerm")]


def effect(case, claim, values):
    if "outside" in values:
        return "outside"
    if "unavailable" in values:
        return "unavailable" if values[0] == values[1] else "availability_changed"
    if any(v in ("unknown", "unestablished", "needsEvidence") for v in values):
        return "unresolved"
    if values[0] != values[1]:
        return "changed"
    if (case == "property.unpaid.pair" and claim == "refund" or
            case in ("legacy.waive.75.pair", "legacy.waive.17.pair") and claim != "statementWindow"):
        return "absorbed"
    return "same_on_input"

def evidence(case, claim):
    topic, *facts, mode = case.split(".")
    if mode in ("domain", "equivalent"):
        layer = "research_only"
    else:
        layer = "fee_pending" if topic == "property" else "legacy_reading"
    info = {"layer": layer, "scenario": mode}
    if topic == "legacy":
        action, day = facts
        info["inputs"] = {"death": 0, "deathNotice": int(day), "knownBeforeDeath": True, "action": action,
                          "statement": 76, "inquiry": 140, "afterClosing": None,
                          "extension": False, "willing": False}
        info["dependsOn"] = "assessAt" if claim == "statementWindow" else "proceduralStep"
        if claim == "retained":
            info["conversion"] = "research: retained from procedural step"
    else:
        (sample,) = facts
        info["inputs"] = {
            "charge": "scopeExpansion" if sample == "outside" else "rateIncrease",
            "collectiveDecision": {"unknown": "unknown", "outside": "yes"}.get(sample, "no"),
            "contractBreach": sample == "outside",
            "lawBreach": False, "regulationBreach": False, "departmentalRuleBreach": False,
            "otherAdjustmentRequirements": True, "existingTermImplementation": sample != "outside",
            "unpaidDemand": sample == "unpaid", "illegalChargeDefenseRaised": True,
            "collected": sample != "unpaid", "refundRequested": True,
            "fen": {"absent": None, "zero": 0, "cent": 1, "unpaid": None}.get(sample, 100),
        }
        info["dependsOn"] = {
            "classification": "illegalChargeBinding", "defense": "defenseBinding",
            "refund": "refundBinding", "amount": "refundFenBinding",
            "available": "refundFenBinding.isSome",
        }[claim]
    if mode == "domain":
        info["reuse"] = "collected = yes" if sample == "paid" else "blocked: not collected"
    if mode == "equivalent":
        info["reuse"] = ("strict rewrite on rate increases" if topic == "property"
                         else "accept at 76, notice 75, inquiry 140 only")
    return info


def matches_target(row):
    """Lean checks the theorem expression. Also bind its rendering to the emitted case and answers."""
    topic, fact, *days, mode = row["id"].split(".")
    mode = "sameId" if mode == "same_id" else mode
    claim = row["claim"]
    if topic == "property":
        head = f"Fee.Checked Fee.Mode.{mode} Fee.Scenario.{fact} Fee.Claim.{claim}"

        def render(v):
            if v == "outside":
                return "none"
            if claim == "amount":
                return "(some none)" if v == "unavailable" else f"(some (some {v}))"
            if claim == "available":
                return f"(some {str(v).lower()})"
            return f"(some CnLaw.Semantics.PropertyOvercharge.Evidence.{v})"
    else:
        head = f"Legacy.Checked Legacy.Mode.{mode} Legacy.Kind.{fact} {days[0]} Legacy.Claim.{claim}"

        def render(v):
            if claim == "retained":
                return "none" if v == "unknown" else f"(some {str(v).lower()})"
            if claim == "join":
                return str(v).lower()
            result = "Window" if claim == "statementWindow" else "PartyStep"
            return f"CnLaw.Semantics.LegacyAcceptance.{result}.{v}"

    target = row["target"]
    return isinstance(target, str) and " ".join(target.split()) == " ".join(
        [head, *map(render, row["values"])]
    )


def unique_fields(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON field: {key}")
        result[key] = value
    return result


def verify(lines):
    expected = expectations()
    accepted = {}
    for line in lines:
        if not line.startswith("IMPACT "):
            continue
        row = json.loads(line[7:], object_pairs_hook=unique_fields)
        if not isinstance(row, dict) or set(row) != {
            "id", "claim", "direction", "values", "target", "proof", "axioms"
        }:
            raise ValueError("unexpected evidence fields")
        case, claim = key = row["id"], row["claim"]
        if not isinstance(case, str) or not isinstance(claim, str) or key not in expected:
            raise ValueError(f"unknown claim: {key}")
        if key in accepted:
            raise ValueError(f"duplicate claim: {key}")
        proof, values = expected[key]
        if row["direction"] != direction(case):
            raise ValueError(f"wrong direction: {key}")
        # A cent must never compare equal to True, or an unknown value to zero.
        if json.dumps(row["values"]) != json.dumps(values):
            raise ValueError(f"wrong values: {key}")
        if row["proof"] != proof or not matches_target(row):
            raise ValueError(f"wrong proof or target: {key}")
        check_axioms(row["axioms"], key)
        accepted[key] = dict(row, **evidence(case, claim), effect=effect(case, claim, values))
    missing = expected.keys() - accepted.keys()
    if missing:
        raise ValueError(f"missing claims: {sorted(missing)}")
    return [accepted[key] for key in expected]


PAID = ("property.paid.pair", "amount")
CONTROL = "property.contract.control"
NS = "CnLaw.Semantics.PropertyOvercharge."
CORPUS = [Path("corpus/property_service_interp.md"), Path("corpus/civil_code_property.md")]


def catalog():
    """Independent anchors in the two fixed corpus editions, limited to the refund route."""
    def paragraphs(path, title, edition, start, end, digest):
        text = (ROOT / path).read_text(encoding="utf-8")
        header, _, body = text.partition("<!-- INFO END -->")
        if not header.startswith("# " + title + "\n") or edition not in header.splitlines():
            raise ValueError(f"wrong corpus edition: {path}")
        if body.count("\n" + start) != 1 or body.count("\n" + end) != 1:
            raise ValueError(f"wrong article boundaries: {path}")
        article = start + body.split("\n" + start)[1].split("\n" + end)[0].rstrip()
        if hashlib.sha256(article.encode()).hexdigest() != digest:
            raise ValueError(f"wrong article text: {path}")
        return article[len(start):].split("\n\n")

    fee = paragraphs(CORPUS[0], "最高人民法院关于审理物业服务纠纷案件适用法律若干问题的解释",
                     "文号：法释〔2020〕17号（修改决定）；版本日期：2020-12-23；生效日期：2021-01-01。",
                     "第二条 ", "第三条 ",
                     "f17b3a37f15bec9bec565d7b5761a3339121348a70ab6836f4436b6935e7ef95")
    code = paragraphs(CORPUS[1], "中华人民共和国民法典", "2020年5月28日 第十三届全国人民代表大会第三次会议通过",
                      "第二百七十八条 ", "第二百七十九条 ",
                      "b6cd396d7ea38f98bf795505f00fd17dbd1580b81d6eadba2835322a6f702ed7")
    return [
        dict(decl=NS + decl, status=status, law=law, version=version,
             article=article, part=part, quotation=quotation)
        for decl, status, law, version, article, part, quotation in [
            ("art2RefundSource", "pending", "property_service_interp", "2020-12-23", 2, "2", fee[1]),
            ("art2DefenseSource", "pending", "property_service_interp", "2020-12-23", 2, "1", fee[0]),
            ("art278MajorSource", "registered", "cn_03_001", "2020-05-28", 278, "1.9", code[9]),
            ("art278VotingSource", "registered", "cn_03_001", "2020-05-28", 278, "2", code[10]),
        ]
    ]


def require(actual, expected, label):
    # JSON equality with distinct booleans and integers.
    if json.dumps(actual, sort_keys=True) != json.dumps(expected, sort_keys=True):
        raise ValueError(f"wrong {label}")


def fields(obj, names, label):
    if not isinstance(obj, dict) or set(obj) != set(names.split()):
        raise ValueError(f"unexpected {label} fields")


def check_sources(sources, expected, pending):
    groups = {name: [] for name in expected}
    if not isinstance(sources, list):
        raise ValueError("invalid sources")
    for source in sources:
        fields(source, "decl status law version article part quotation", "source")
        name, version = source["decl"], source["version"]
        if not isinstance(name, str) or name not in groups or not isinstance(version, str):
            raise ValueError("unknown source or version")
        require(source, dict(expected[name], version=version), f"source {name}")
        if version in groups[name]:
            raise ValueError(f"duplicate source: {name}")
        groups[name].append(version)
    resolved = []
    for name, versions in groups.items():
        if not versions:
            pending.append(f"{name}: missing source")
        elif expected[name]["version"] not in versions:
            raise ValueError(f"wrong version: {name}")
        elif len(versions) > 1:
            pending.append(f"{name}: ambiguous versions {sorted(versions)}")
        else:
            resolved.append(expected[name])
    return resolved


def check_sides(case, control, pending):
    sides = case["sides"]
    if not isinstance(sides, list):
        raise ValueError("invalid sides")
    reasons = (["contract", "authority"], ["contract"]) if control else (["authority"], [])
    readings = direction(PAID[0])
    seen = set()
    for side in sides:
        fields(side, "reading candidate applies refund amount reasons", "side")
        reading = side["reading"]
        if reading not in readings or reading in seen:
            raise ValueError(f"unknown or duplicate reading: {reading}")
        seen.add(reading)
        i = readings.index(reading)
        candidate = ("property-rate-strict", "property-rate-existing-term")[i]
        require(side, dict(reading=reading, candidate=candidate, applies=True,
                           refund="yes" if reasons[i] else "no",
                           amount=100 if reasons[i] else "unavailable", reasons=reasons[i]),
                f"{case['id']} {reading} interpretation or result")
    for reading in readings:
        if reading not in seen:
            pending.append(f"{case['id']}: missing {reading}")


# Fingerprints of the complete Lean goals, ignoring pretty-printer line wrapping.
def target_digest(target):
    return hashlib.sha256(" ".join(target.split()).encode()).hexdigest()


AUDITS = {
    "linkExact": "ae22457786998ea468b794b61568d896db1e3bbeb960ff25d48666e47b5c471f",
    "sourceRoute": "3361ce213106c1c3496de8c7dd028d577c532e5704c95581ea02379b558e95ca",
    "facts_exact": "9c24fbd497543d5426d22a73f2a048cf9ffec01603f436db7897139297ae8e31",
    "routes_exact": "5ec3f5eebe4637e7dd04ca555c1bebd4d446f32ac309df788c317d89be98954d",
    "applies_iff": "ca7e9ee3ce24d6940720dfbc398831661a5db1df3395036165559bcd45e1091a",
}
CONTROL_TARGET = "6d0d1eef37016899e83ec0a916cff43501e7e5f86b863532ffd2efdd7a19e29b"


def check_proof(item, proof, target):
    require(item["proof"], proof, f"proof for {proof}")
    if not isinstance(item["target"], str) or target_digest(item["target"]) != target:
        raise ValueError(f"wrong target for {proof}")
    check_axioms(item["axioms"], proof)


def fee_link(lines, row, source=None):
    records = [json.loads(line[9:], object_pairs_hook=unique_fields)
               for line in lines if line.startswith("FEE_LINK ")]
    if len(records) != 1:
        raise ValueError("expected one FEE_LINK")
    link = records[0]
    fields(link, "sources bindings cases audits", "link")
    pending = []
    expected = {s["decl"]: s for s in catalog()}
    sources = check_sources(link["sources"], expected, pending)
    require(link["bindings"], [NS + name for name in (
        "rateCandidateBinding", "adjustmentAuthorityBinding", "illegalChargeBinding",
        "refundBinding", "refundFenBinding")], "model bindings")
    audits = link["audits"]
    if not isinstance(audits, list) or len(audits) != len(AUDITS):
        raise ValueError("missing or duplicate link proof")
    for item, name in zip(audits, AUDITS):
        fields(item, "proof target axioms", "audit")
        check_proof(item, "Impact.Fee." + name, AUDITS[name])
    cases = link["cases"]
    if not isinstance(cases, list) or len(cases) != 2:
        raise ValueError("expected paid record and separate control")
    for control, case in enumerate(cases):
        fields(case, "id claim proof target axioms charge remedy sides", "case")
        require([case["id"], case["claim"]], [CONTROL if control else PAID[0], "amount"], "case")
        if control:
            check_proof(case, "Impact.Fee.contractControl", CONTROL_TARGET)
        else:
            check_proof(case, row["proof"], target_digest(row["target"]))
            require(case["axioms"], row["axioms"], "row3 axioms")
        require(case["charge"], ["rateIncrease", "yes" if control else "no", "no", "no",
                                 "no", "no", "yes", "yes"], "charge arguments")
        require(case["remedy"], ["no", "yes", "yes", "yes", 100], "remedy arguments")
        check_sides(case, control, pending)
        case["inputs"] = dict(row["inputs"], contractBreach=bool(control))
    if source:
        def identity(s):
            return [s["law"], s["version"], str(s["article"]), s["part"]]

        if list(source) not in [identity(s) for s in sources]:
            if list(source) not in [identity(s) for s in expected.values()]:
                raise ValueError("unknown source identity or version")
            return dict(status="pending", pending=pending, sources=sources)
    return dict(status="pending" if pending else "linked", pending=pending,
                sources=sources, bindings=link["bindings"], audits=audits,
                observation=cases[0], control=cases[1])


def query(lines, key=None, source=None):
    lines = list(lines)
    rows = verify(lines)
    result = {}
    if source or not key or tuple(key) == PAID:
        row = next(r for r in rows if (r["id"], r["claim"]) == PAID)
        link = result["feeLink"] = fee_link(lines, row, source)
        if source:
            match = link.get("observation")
            if not match:
                return dict(result, rows=[])
            key = match["id"], match["claim"]
    result["rows"] = [r for r in rows if not key or (r["id"], r["claim"]) == tuple(key)]
    return result


def check_axioms(axioms, key):
    if not isinstance(axioms, list) or not all(isinstance(a, str) and a in STANDARD for a in axioms):
        raise ValueError(f"invalid axiom dependencies: {key}")


def run(*cmd, source=None):
    return subprocess.run(cmd, check=True, cwd=ROOT, input=source,
                          stdin=subprocess.DEVNULL if source is None else None,
                          stdout=subprocess.PIPE, encoding="utf-8").stdout


def run_driver():
    """Execute the trusted driver once. Importing the Lean module produces no output."""
    run("lake", "build", PROPERTY, LEGACY)
    source = (ROOT / DRIVER).read_text(encoding="utf-8")
    # Restore the original pretty-printer context for the exact theorem targets.
    source += ("\nnamespace Impact\n"
               "run_cmd Lean.Elab.Command.liftTermElabM do Impact.emitImpact\n"
               "end Impact\n")
    return run("lake", "env", "lean", "--stdin", source=source).splitlines()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument("--source", nargs=4, metavar=("LAW", "EDITION", "ARTICLE", "PART"))
    selection.add_argument("--key", nargs=2, metavar=("ID", "CLAIM"))
    args = parser.parse_args()
    if args.key and tuple(args.key) not in expectations():
        parser.error("unknown ID and claim")
    try:
        selection_result = query(run_driver(), args.key, args.source)
        files = [Path(m.replace(".", "/") + ".lean") for m in (PROPERTY, LEGACY)]
        files += [DRIVER, Path("scripts/interpretation_impact.py")]
        if "feeLink" in selection_result:
            files.extend(CORPUS)
        result = {
            "checkoutHead": run("git", "rev-parse", "HEAD").strip(),
            "localChanges": bool(run("git", "status", "--porcelain")),
            "lean": run("lean", "--version").strip(),
            "sha256": {p.as_posix(): hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in files},
            "scope": "Fixed examples only. No official review, syntax binding or cross-commit event.",
            "limits": {
                "property": "Both readings unreviewed. Article 2 pending registration. Only disputed surcharge in fen. No decision and unknown decision differ.",
                "legacy": "Extrapolation vs draft. needsEvidence is a conservative model step, not a legal requirement.",
            },
            **selection_result,
        }
        print(json.dumps(result, ensure_ascii=False))
    except subprocess.CalledProcessError as error:
        print(error.stdout or "", file=sys.stderr)
        raise SystemExit(str(error)) from error
    except (OSError, ValueError) as error:
        raise SystemExit(str(error)) from error


if __name__ == "__main__":
    main()
