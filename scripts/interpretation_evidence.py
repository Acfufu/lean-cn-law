"""Trace one typed interpretation disagreement, or inspect a separate syntax projection.

Run python3 scripts/interpretation_evidence.py in a trusted checkout. The default
probe compiles only its dependencies and finds the question by its proof, never
by matching words. +local denotes a working copy, not a released evidence package.
The two unverified readings assume the agreed zero-day term applies. The output
concerns notice timing only, not the validity of that agreement.

With --projection supply both SHA-256 digests from an independent export record.
Only the pairs actually present in the projection are checked, not completeness.
The edge names a term, not a public theorem. Neither mode accepts a review vote.
"""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys

import build_review
from corpus_checksums import read_verified_corpus
from norm_sources import indexed_excerpts
from parsers import article_parts, parse_single_markdown
import review_bindings as bindings

ROOT = Path(__file__).resolve().parents[1]
MODULE = "CnLaw.Semantics.CivilCommercial.Contracts.PropertyRenewal"
NS = "CnLaw.Semantics.PropertyRenewal."
SIDES = ("strictNoticeCandidate", "endpointNoticeCandidate")
PROOFS = [NS + "art947_" + name for name in
          ("endpoint_interpretation_difference", "before_zero_lead", "endpoint_disagreement")]


def require(condition, label):
    if not condition:
        raise ValueError(label)


def one(items, label):
    rows = list(items)
    require(len(rows) == 1, f"{label}: expected one, found {len(rows)}")
    return rows[0]


def locate(source):
    """Match the compiled source against a separately parsed, checksum-verified paragraph."""
    from corpus_manifest import load_corpus_manifest

    manifest = load_corpus_manifest(ROOT)
    entry = one((e for e in manifest["corpora"] if e["id"] == "civil_code_contracts"), "corpus")
    require((source["registration"], source["law"], source["edition"], source["article"],
             source["suffix"], source["paragraph"]) ==
            ("registered", "cn_03_001", entry["amended_date"], 947, 0, "2"), "provision or edition")
    path = entry["local_file"]
    data = read_verified_corpus(ROOT, entry)[path]
    articles = parse_single_markdown(entry["id"], ROOT / path, path, source_bytes=data)
    article = one((a for a in articles if article_parts(a.article_no) == (947, 0)), "article")
    raw = data.decode("utf-8")
    lines = raw.splitlines(keepends=True)
    offsets, pos = [], 0
    for line in lines:
        offsets.append(pos)
        pos += len(line)
    start, stop = one(indexed_excerpts(article, raw, lines, offsets).get((2,), []), "paragraph")
    require(raw[start:stop] == source["quotation"], "quotation differs from whole paragraph")
    return dict(source, path=path, sha256=entry["sha256"], characters=[start, stop],
                utf8=[len(raw[:i].encode("utf-8")) for i in (start, stop)])


def trace(output, revision, groups):
    """Only for the successful output of our local Lean driver, never uploaded JSON."""
    lines = output.splitlines()

    def records(prefix):
        return [bindings._loads(s[len(prefix):]) for s in lines if s.startswith(prefix)]

    discovered = [bindings._loads(s) for s in lines if s.startswith("{")]
    readings = records(bindings.PREFIX)
    targets = records("target:")
    require(one(records("proofs:"), "proofs") == PROOFS, "wrong proof roles")
    observed = one(records("observations:"), "observations")
    require(len(targets) == len(readings) == 2, "expected two targets and readings")
    require(observed == {phase: {"strict": NS + "Evidence." + strict,
                                 "endpoint": NS + "Evidence.yes"}
                         for phase, strict in (("atExpiry", "no"), ("before", "yes"))},
            "different business observations")
    sides = []
    for side, target in zip(SIDES, targets, strict=True):
        name = NS + side + "Binding"
        require(target["declaration"] == name and target["revision"] == revision and
                target["provision"] == "cn_03_001:947" and target["current"] is False,
                "candidate direction, revision or status")
        rows = [r for r in discovered if r["declaration"] == name]
        row = one(bindings._bindings(rows, discovered=True), name)
        require(row["module"] == MODULE and row["kind"] == "value" and
                row["reading"] == "declared" and NS + side in row["models"], "unlinked model")
        detail = one((r for r in readings if r["declaration"] == name), "reading")
        row["readingDetail"] = bindings._detail(detail["readingDetail"], row["supporting"], compiled=True)
        sides.append(dict(target=target, binding=row))
    require(targets[0]["candidate"] != targets[1]["candidate"], "duplicate candidate")
    left, right = [bindings._source(side["binding"], project=True) for side in sides]
    require(left == right, "different sources")
    source = locate(left)
    question = one((q for group in groups for q in group
                    if PROOFS[0] in q.get("evidence", {}).get("theorems", [])), "question")
    # Both PROOFS[0] (concrete witness) and PROOFS[2] (DisagreeOn) prove this exact question.
    require(question["evidence"]["files"] == [MODULE.replace(".", "/") + ".lean"] and
            question["evidence"]["theorems"] == sorted([PROOFS[0], PROOFS[2]]),
            "ambiguous question evidence")
    return dict(revision=revision, source=source, sides=sides, observations=observed,
                fact=NS + "zeroDayEndpoint", domain=NS + "agreedNoticeDomain",
                functions=[NS + "refusalNotice", NS + "refusalNoticeAlternative"],
                question={"id": question["id"], "key": question["key"]},
                atExpiryProof=PROOFS[0], beforeEndpointProof=PROOFS[1], domainProof=PROOFS[2],
                scope="typed witness only; both candidates unverified")


def run_driver(source, revision):
    # Keep the audited module declarative. Check targets in the same Lean
    # environment before emitting any observations. Pass the revision as data.
    source += ("\nrun_cmd Lean.Elab.Command.liftCoreM checkTargets\n"
               "#eval discoverNormVerify\n"
               "def main := emitReview\n")
    return bindings._run(["lake", "env", "lean", "--stdin", "--run", "-", revision],
                         input=source)


def collect():
    before = bindings._git_state()
    revision = before[0] + ("+local" if before[1] else "")
    subprocess.run(["lake", "build", MODULE, "CnLaw.Kernel.InterpretationReview",
                    "CnLawNormVerify.Discovery", "CnLawNormVerify.ReviewReadings"],
                   cwd=ROOT, check=True, stdout=sys.stderr)
    driver = ROOT / "CnLawNormVerify/ReviewInterpretation.lean"
    output = run_driver(driver.read_text(encoding="utf-8"), revision)
    result = trace(output, revision, build_review.collect()["groups"])
    require(before == bindings._git_state(), "checkout changed")
    return result


def spans(tree, tokens, counts):
    """Read the actual token interval of the subtree carrying the pair."""
    start = len(tokens)
    if "children" in tree:
        for child in tree["children"]:
            yield from spans(child, tokens, counts)
    else:
        tokens.append(tree["text"])
    counts[start, len(tokens)] += 1
    for edge in tree.get("interpretationEvidence", {}).get("pairs", []):
        yield tree["interpretationEvidence"]["competing"], edge, start, len(tokens)


def check_pair(index, source, candidates, pair, start, stop, tokens):
    node = pair["proof"]["node"]
    left, right = pair["left"], pair["right"]
    require(node and left and right and left != right, "missing or repeated candidate")
    proof = one((p for p in index["nodeCompetitionProofs"]
                 if (p["node"], p["left"], p["right"]) == (node, left, right)), "directed node proof")
    require(proof["fragment"] and proof["fragment"] == pair["proof"]["statement"], "node fragment")
    entry = one((e for e in index["entries"] if any(m.get("node") == node for m in e["models"])),
                "node owner")
    require(source["registration"] == "registered" and source["quotation"] == entry["quotation"]
            and (entry["firstToken"], entry["tokenCount"]) == (start, stop - start)
            and entry["term"] == "".join(tokens[start:stop]), "source or selection")
    law, defined, article, paragraph = entry["source"].split(":")
    require(defined and entry["id"] and entry["term"], "missing definition")
    edition = source["edition"]
    require((law, article, paragraph) == (source["law"], source["articleKey"], source["paragraph"]),
            "wrong provision")
    window = one((w["window"] for w in entry["recordedWindows"] if w["edition"] == edition), "edition")
    require(window is not None, "missing edition window")
    for direction, name in (("left", left), ("right", right)):
        model = one((m for m in entry["models"] if m["model"] == name), "model")
        candidate = one((c for c in candidates if c["id"] == name), "projected candidate")
        basis = pair[direction + "Basis"]
        require(model["node"] == node and model["proposal"] == candidate["title"] and
                all(model[k] == entry[k] for k in
                    ("source", "quotation", "firstToken", "tokenCount", "recordedWindows")), "model anchor")
        require((basis["node"], basis["id"], basis["definitionSource"], basis["selectedEdition"],
                 basis["recordedEditionWindow"], basis["editionStatus"]) ==
                (node, name, entry["source"], edition, window, "visible"), "edition basis")
        context = model.get("requiredWindow")
        require(basis["requiredContextWindow"] == context and
                (context is None or (context["from"] <= window["from"] and
                 (context["until"] is None or window["from"] < context["until"]))),
                "outside required context")
        if direction == "right":
            edge = dict(baseline=left, proposed=right, term=entry["id"], source=entry["source"])
            require(left in model["comparedWith"] and model["differenceProofs"] == [edge],
                    "differenceProofs direction or origin")
    return dict(node=node, edge=edge, selected=source, window=window, tokens=[start, stop],
                fragment=proof["fragment"], businessProof=None)


def inspect_projection(index, projection, revision):
    require(re.fullmatch("[0-9a-f]{40}", revision) and index["dirty"] is False
            and index["commit"] == projection["sourceRef"] == revision, "projection revision")
    results = []
    seen = set()
    for group in projection["groups"]:
        for row in group["syntaxRows"]:
            tokens = []
            counts = Counter()
            pairs = list(spans(row["tree"], tokens, counts))
            for candidates, pair, start, stop in pairs:
                require(counts[start, stop] == 1, "ambiguous syntax span")
                source = row["source"]
                require("".join(tokens) == source["quotation"], "syntax text")
                item = check_pair(index, source, candidates, pair, start, stop, tokens)
                key = item["node"], source["edition"], pair["left"], pair["right"]
                require(key not in seen, "duplicate projection")
                results.append(item)
                seen.add(key)
    require(results, "no projected pairs")
    return dict(revision=revision, scope="projected pairs only; business proof unknown", pairs=results)


def pinned(path, digest):
    data = Path(path).read_bytes()
    require(sha256(data).hexdigest() == digest, "unexpected artifact digest")
    return bindings._loads(data.decode("utf-8"))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--projection", nargs=5,
                        metavar=("COMMIT", "INDEX", "INDEX_SHA256", "WORK", "WORK_SHA256"),
                        help="inspect pinned public pairs separately, without running external code")
    args = parser.parse_args(argv)
    try:
        if args.projection:
            rev, index, ih, work, wh = args.projection
            result = inspect_projection(pinned(index, ih), pinned(work, wh), rev)
            result.update(indexSha256=ih, projectionSha256=wh)
        else:
            result = collect()
    except subprocess.CalledProcessError as exc:
        sys.exit(exc.stderr or exc.stdout or str(exc))
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
        sys.exit(f"unverified: {exc}")
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
