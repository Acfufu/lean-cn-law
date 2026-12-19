#!/usr/bin/env python3
"""Reconcile two submitted Norm annotations against an explicit position manifest.

This offline comparison reports coverage and exact content disagreements for human
adjudication. It establishes neither legal correctness nor annotator independence.
See docs/tooling/norm-annotation-agreement.md for the input contract and counting rules.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import sys

from dated_references import day_key
from norm_batch import (LIST_FIELDS, QUALIFIERS, TEXT_FIELDS, array, check, fields,
                        position, string, unique_object)
from norm_sources import CorpusIndex, Rejection

MANIFEST_SCHEMA = "cnlaw.norm.annotation-manifest.v1"
ANNOTATION_SCHEMA = "cnlaw.norm.annotation.v1"
REPORT_SCHEMA = "cnlaw.norm.annotation-agreement.v1"
STATUSES = {"unannotated", "no_rules", "rules"}
MAX_INPUT_DEPTH = 32


def source_dict(p):
    """Use the existing source contract, making the optional zero suffix explicit."""
    return dict(corpus=p.corpus, sha256=p.digest, article=p.article,
                suffix=p.suffix, path=list(p.path))


def rule_key(rule):
    """Exact content identity, excluding only model/prompt provenance.

    The outer rule collection is a set. Lists *inside* a rule retain order and
    multiplicity; no logical or linguistic equivalence is inferred.
    """
    return (position(rule["source"], "source"), rule["as_of"], rule["kind"],
            *(rule[key] for key in TEXT_FIELDS),
            *(rule.get(key, "") for key in QUALIFIERS),
            *(tuple(rule.get(key, [])) for key in LIST_FIELDS),
            tuple(position(ref, "refs") for ref in rule["refs"]))


def envelope(doc, schema, collection):
    fields(doc, ("schema", "as_of", collection), (), "document")
    if doc["schema"] != schema:
        raise Rejection("unsupported_schema", "schema")
    value = string(doc["as_of"], "as_of")
    try:
        day = day_key(value)
    except ValueError as exc:
        raise Rejection("invalid_date", "as_of") from exc
    return day, array(doc[collection], collection)


def diagnostic(label, exc, prefix="", **context):
    return dict(input=label, code=exc.code, field=prefix + exc.field, **context)


def validate_manifest(doc, index, errors):
    try:
        day, sources = envelope(doc, MANIFEST_SCHEMA, "positions")
    except Rejection as exc:
        errors.append(diagnostic("manifest", exc))
        return []
    positions, seen = [], {}
    for number, source in enumerate(sources):
        try:
            p = position(source, "source")
            basis = index.evidence(p, day, "source")
            if p in seen:
                errors.append(dict(input="manifest", code="duplicate_position",
                                   field=f"positions[{number}]", position_index=number,
                                   first_position_index=seen[p], record=source))
                continue
            seen[p] = number
            positions.append((p, number, basis))
        except Rejection as exc:
            errors.append(diagnostic("manifest", exc, f"positions[{number}].",
                                     position_index=number, record=source))
    return positions


def validate_annotation(doc, label, as_of, selected, index, errors):
    try:
        day, records = envelope(doc, ANNOTATION_SCHEMA, "records")
        if doc["as_of"] != as_of:
            raise Rejection("date_mismatch", "as_of")
    except Rejection as exc:
        errors.append(diagnostic(label, exc))
        return {}
    result, seen = {}, {}
    for number, record in enumerate(records):
        prefix = f"records[{number}]."
        try:
            fields(record, ("source", "status", "rules"), (), "record")
            p = position(record["source"], "source")
            basis = index.evidence(p, day, "source")
            if p not in selected:
                raise Rejection("out_of_manifest", "source")
            if p in seen:
                errors.append(dict(input=label, code="duplicate_record",
                                   field=f"records[{number}]", record_index=number,
                                   first_record_index=seen[p], record=record))
                continue
            seen[p] = number
            status = string(record["status"], "status")
            if status not in STATUSES:
                raise Rejection("unknown_status", "status")
            rules = array(record["rules"], "rules")
            if (status == "rules") != bool(rules):
                raise Rejection("status_rules_mismatch", "rules")
        except Rejection as exc:
            errors.append(diagnostic(label, exc, prefix, record_index=number,
                                     record=record))
            continue

        keys, rule_bases = {}, []
        for rule_number, rule in enumerate(rules):
            try:
                bases = check(rule, index)
                if rule["as_of"] != as_of:
                    raise Rejection("date_mismatch", "as_of")
                if position(rule["source"], "source") != p:
                    raise Rejection("source_mismatch", "source")
                key = rule_key(rule)
                if key in keys:
                    errors.append(dict(input=label, code="duplicate_rule",
                                       field=f"{prefix}rules[{rule_number}]",
                                       record_index=number, rule_index=rule_number,
                                       first_rule_index=keys[key], record=record))
                    continue
                keys[key] = rule_number
                rule_bases.append(bases)
            except Rejection as exc:
                errors.append(diagnostic(label, exc, f"{prefix}rules[{rule_number}].",
                                         record_index=number, rule_index=rule_number,
                                         record=record))
        result[p] = dict(record_index=number, status=status, record=record,
                         validity_basis=basis, rule_validity_bases=rule_bases,
                         keys=keys)
    return result


def source_spans(p, index):
    """Return literal pinned text and one-based source lines, without rewriting it."""
    article = index.articles[(p.corpus, p.article, p.suffix)]
    raw = index.raw[article.source_file]
    return [dict(file=article.source_file, start_line=raw.count("\n", 0, start) + 1,
                 end_line=raw.count("\n", 0, stop - 1) + 1, text=raw[start:stop])
            for start, stop in index.locate(p, "source")]


def submitted_record(entry):
    if entry is None:
        return dict(status="unannotated", record_index=None, record=None,
                    origin="missing")
    return {**{key: value for key, value in entry.items() if key != "keys"},
            "origin": "submitted"}


def empty_report():
    return dict(schema=REPORT_SCHEMA, valid_inputs=False, as_of=None,
                summary=None, positions=[], diagnostics=[],
                interpretation="Submitted content comparison only; legal correctness, "
                "annotator independence and gold-standard completion are not established.")


def reconcile(manifest, left, right, index):
    """Validate the entire submission before producing any agreement statistics."""
    report = empty_report()
    errors = report["diagnostics"]
    positions = validate_manifest(manifest, index, errors)
    if errors:
        return report
    as_of = report["as_of"] = manifest["as_of"]
    selected = {p for p, _, _ in positions}
    sides = [validate_annotation(doc, label, as_of, selected, index, errors)
             for label, doc in (("left", left), ("right", right))]
    if errors:
        return report

    counts = Counter()
    for p, number, basis in positions:
        a, b = (side.get(p) for side in sides)
        completed = [entry is not None and entry["status"] != "unannotated"
                     for entry in (a, b)]
        counts["left_completed"] += completed[0]
        counts["right_completed"] += completed[1]
        row = dict(manifest_index=number, source=source_dict(p), validity_basis=basis,
                   source_spans=source_spans(p, index), left=submitted_record(a),
                   right=submitted_record(b), rule_comparison=None)
        if all(completed):
            ak, bk = a["keys"], b["keys"]
            row["outcome"] = "agree" if ak.keys() == bk.keys() else "disagree"
            row["rule_comparison"] = dict(
                common_rule_count=len(ak.keys() & bk.keys()),
                only_left=[dict(rule_index=i, rule=a["record"]["rules"][i])
                           for key, i in ak.items() if key not in bk],
                only_right=[dict(rule_index=i, rule=b["record"]["rules"][i])
                            for key, i in bk.items() if key not in ak])
        else:
            row["outcome"] = "incomplete"
            missing = ("both" if not any(completed)
                       else "left" if not completed[0] else "right")
            row["unannotated_side"] = missing
            counts[missing + "_unannotated"] += 1
        counts[row["outcome"]] += 1
        report["positions"].append(row)

    comparable = counts["agree"] + counts["disagree"]
    report["summary"] = dict(
        manifest_positions=len(positions), comparable_positions=comparable,
        agreed_positions=counts["agree"], disagreed_positions=counts["disagree"],
        incomplete_positions=counts["incomplete"],
        left_completed_positions=counts["left_completed"],
        right_completed_positions=counts["right_completed"],
        left_only_unannotated_positions=counts["left_unannotated"],
        right_only_unannotated_positions=counts["right_unannotated"],
        both_unannotated_positions=counts["both_unannotated"],
        agreement_rate=(dict(numerator=counts["agree"], denominator=comparable)
                        if comparable else None))
    report["valid_inputs"] = True
    return report


def reject_constant(_value):
    raise Rejection("invalid_json", "document")


def reject_float(_value):
    # This schema has only integer positions and textual rule fields. Rejecting
    # floats at the parser also prevents an overflowing exponent from becoming
    # infinity and breaking serialization of an invalid-record diagnostic.
    raise Rejection("invalid_number", "document")


def parse_document(data):
    """Reject duplicate keys, non-JSON numbers, invalid UTF-8 and excessive nesting."""
    try:
        document = json.loads(data.decode("utf-8"), object_pairs_hook=unique_object,
                              parse_constant=reject_constant, parse_float=reject_float)
    except Rejection:
        raise
    except (UnicodeDecodeError, ValueError, RecursionError) as exc:
        raise Rejection("invalid_json", "document") from exc
    # Valid Norm documents need at most eight nested containers. A malformed
    # record must not consume the encoder's recursion budget when it is embedded
    # in a diagnostic. Check iteratively before retaining any such record.
    pending = [(document, 1)]
    while pending:
        value, depth = pending.pop()
        if not isinstance(value, (dict, list)):
            continue
        if depth > MAX_INPUT_DEPTH:
            raise Rejection("input_too_deep", "document")
        children = value.values() if isinstance(value, dict) else value
        pending.extend((child, depth + 1) for child in children)
    return document


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path, help="explicit source positions and as_of")
    parser.add_argument("left", type=Path, help="first submitted annotation JSON document")
    parser.add_argument("right", type=Path, help="second submitted annotation JSON document")
    args = parser.parse_args(argv)
    report, documents, inputs = empty_report(), {}, {}
    for label in ("manifest", "left", "right"):
        path = getattr(args, label)
        inputs[label] = dict(file=str(path))
        try:
            data = path.read_bytes()
            inputs[label]["sha256"] = hashlib.sha256(data).hexdigest()
            documents[label] = parse_document(data)
        except OSError:
            report["diagnostics"].append(dict(input=label, code="io_error", field="file"))
        except Rejection as exc:
            report["diagnostics"].append(diagnostic(label, exc))
    if not report["diagnostics"]:
        try:
            index = CorpusIndex()
        except (OSError, ValueError) as exc:
            report["diagnostics"].append(dict(input="corpus", code="invalid_corpus",
                                               field="index", detail=str(exc)))
        else:
            report = reconcile(documents["manifest"], documents["left"],
                               documents["right"], index)
    report["inputs"] = inputs
    # ASCII escaping also keeps diagnostics containing rejected Unicode surrogates
    # serializable as UTF-8. The parsed strings, including quoted text, are unchanged.
    print(json.dumps(report, ensure_ascii=True, indent=2, sort_keys=True, allow_nan=False))
    return 0 if report["valid_inputs"] else 2


if __name__ == "__main__":
    raise SystemExit(main())
