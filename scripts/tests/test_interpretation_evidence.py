"""Contract tests and a live Lean check using the local project dependencies."""
from copy import deepcopy
from pathlib import Path
import subprocess
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import interpretation_evidence as evidence


def sample():
    """Small synthetic shape for validation only. Never business proof evidence."""
    window = {"from": 20180101, "until": None}
    anchor = dict(quotation="甲乙", firstToken=1, tokenCount=1, source="law:2004:1:2",
                  recordedWindows=[dict(edition="2018", window=window)])
    edge = dict(baseline="a", proposed="b", term="term", source=anchor["source"])
    models = [dict(anchor, node="n", model=k, proposal=k, comparedWith=["a"],
                   differenceProofs=[edge] if k == "b" else []) for k in "ab"]
    entry = dict(anchor, id="term", term="乙", models=models)
    proof = dict(node="n", left="a", right="b", fragment="fragment")
    index = dict(commit="a"*40, dirty=False, entries=[entry], nodeCompetitionProofs=[proof])

    def basis(k):
        return dict(node="n", id=k, definitionSource=anchor["source"], selectedEdition="2018",
                    recordedEditionWindow=window, requiredContextWindow=None, editionStatus="visible")

    pair = dict(left="a", right="b", proof=dict(node="n", statement="fragment"),
                leftBasis=basis("a"), rightBasis=basis("b"))
    ev = dict(competing=[dict(id=k, title=k) for k in "ab"], pairs=[pair])
    row = dict(source=dict(registration="registered", law="law", edition="2018",
                           articleKey="1", paragraph="2", quotation="甲乙"),
               tree=dict(children=[dict(text="甲"), dict(text="乙", interpretationEvidence=ev)]))
    return index, dict(sourceRef=index["commit"], groups=[dict(syntaxRows=[row])])


class InterpretationEvidenceTests(unittest.TestCase):
    def test_driver_rejects_another_target_with_the_same_answer(self):
        record = evidence.collect()
        self.assertEqual(record["question"]["id"], "719e0f88ce5e")
        self.assertEqual(len(record["sides"]), 2)
        driver = evidence.ROOT / "CnLawNormVerify/ReviewInterpretation.lean"
        source = driver.read_text(encoding="utf-8")
        before = "refusalNoticeAlternative { zeroDayEndpoint with noticePhase := .before } = .yes"
        self.assertEqual(source.count(before), 1)
        wrong = source.replace(before, "refusalNoticeAlternative zeroDayEndpoint = .yes")
        with self.assertRaises(subprocess.CalledProcessError) as failure:
            evidence.run_driver(wrong, record["revision"])
        self.assertIn("wrong target for", failure.exception.stdout + failure.exception.stderr)

    def test_projection_only(self):
        index, work = sample()
        pair, = evidence.inspect_projection(index, work, index["commit"])["pairs"]
        self.assertIsNone(pair["businessProof"])
        self.assertEqual(pair["tokens"], [1, 2])

    def test_projection_mismatch(self):
        for fault, reason in (("reverse", "direction"), ("term", "origin"), ("missing", "direction"),
                              ("duplicate", "model"), ("edition", "edition"),
                              ("wrong node", "node proof"), ("context", "context"),
                              ("version", "revision"), ("ambiguous", "ambiguous syntax span"),
                              ("move", "selection")):
            with self.subTest(fault=fault):
                index, work = sample()
                entry = index["entries"][0]
                model = entry["models"][1]
                row = work["groups"][0]["syntaxRows"][0]
                if fault == "reverse":
                    model["differenceProofs"][0].update(baseline="b", proposed="a")
                elif fault == "term":
                    model["differenceProofs"][0]["term"] = "other"
                elif fault == "missing":
                    model["differenceProofs"] = []
                elif fault == "duplicate":
                    entry["models"].append(deepcopy(model))
                elif fault == "edition":
                    row["source"]["edition"] = "2004"
                elif fault == "wrong node":
                    index["nodeCompetitionProofs"][0]["node"] = "other"
                elif fault == "context":
                    model["requiredWindow"] = {"from": 20190101, "until": None}
                elif fault == "ambiguous":
                    node = row["tree"]["children"][1]
                    node["children"] = [dict(text=node.pop("text"))]
                elif fault == "version":
                    work["sourceRef"] = "b"*40
                else:
                    entry["firstToken"] = 0
                with self.assertRaisesRegex(ValueError, reason):
                    evidence.inspect_projection(index, work, index["commit"])

    def test_exact_paragraph(self):
        path = evidence.ROOT / "corpus/civil_code_contracts.md"
        text = path.read_text(encoding="utf-8")
        quote, = (s for s in text.splitlines() if s.startswith("物业服务期限届满前，物业服务人不同意续聘的"))
        source = dict(registration="registered", law="cn_03_001", edition="2020-05-28",
                      article=947, suffix=0, paragraph="2", quotation=quote)
        start, stop = evidence.locate(source)["utf8"]
        self.assertEqual(path.read_bytes()[start:stop].decode("utf-8"), quote)
        for change in (dict(quotation=quote[:4]), dict(paragraph="1"), dict(edition="2021-01-01"),
                       dict(registration="pending"), dict(article=948)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                evidence.locate(dict(source, **change))
