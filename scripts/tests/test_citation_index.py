"""Exercise reverse citation lookup against the parser and the pinned corpus."""
from collections import Counter, defaultdict
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

from citation_index import INDEX_PATH, query, query_outgoing, render_citation_index
from dated_references import collect_repeal_rows
from norm_sources import CorpusIndex
from parsers import Article, Paragraph, extract_refs_for_corpus


class CitationIndexTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.index = json.loads((ROOT / INDEX_PATH).read_text(encoding="utf-8"))

    def test_every_index_entry_matches_a_parser_record(self):
        corpus = CorpusIndex(ROOT)
        current = {key: articles for key, articles in corpus.parsed.items()
                   if "historical_edition_of" not in corpus.meta[key]}
        refs = extract_refs_for_corpus(current)
        editions = list(corpus.meta.values())
        _, repealed = collect_repeal_rows(editions, corpus.parsed, current.keys())
        expected = defaultdict(Counter)
        for ref in refs:
            source = current[ref.source_law_id][ref.source_article]
            paragraph = next(p for p in source.paragraphs if p.para_no == ref.source_para)
            target_number = str(ref.target_article)
            if ref.target_article == 0:
                target_number = "missing" if ref.words.startswith("前条") else "unnumbered"
            address = (ref.target_law_id, target_number, ref.target_para)
            source_ep = (ref.source_law_id, ref.source_article, ref.source_para)
            target_ep = (ref.target_law_id, ref.target_article, ref.target_para)
            target = current.get(ref.target_law_id, {}).get(ref.target_article)
            known = ref.resolved and target is not None and (
                ref.target_para is None or any(p.para_no == ref.target_para for p in target.paragraphs)
            )
            state = "external" if ref.is_external else ("resolved" if ref.resolved else "unresolved")
            expected[address][(
                ref.source_law_id, str(ref.source_article) if ref.source_article else "unnumbered",
                ref.source_para, source.source_file, paragraph.line_no, ref.words, state,
                ref.resolution_note, source_ep in repealed, target_ep in repealed if known else None,
            )] += 1
            self.assertIn(ref.words, "\n".join([paragraph.text, *paragraph.items]))

        observed = {}
        for corpus_id, targets in self.index["incoming"].items():
            for key in targets:
                article, sep, paragraph = key.partition(":")
                para = int(paragraph) if sep else None
                rows = query(self.index, corpus_id, article, para)["references"]
                observed[corpus_id, article, para] = Counter(
                    (row["source"]["corpus"], row["source"]["article"], row["source"]["paragraph"],
                     row["source"]["file"], row["source"]["line"], row["words"], row["status"],
                     row["resolution_note"], row["source_historical"], row["target_historical"])
                    for row in rows
                )

        self.assertEqual(observed, expected)
        self.assertEqual(
            render_citation_index(list(reversed(editions)), corpus.parsed, reversed(refs), repealed).encode("utf-8"),
            (ROOT / INDEX_PATH).read_bytes(),
        )

    def test_cli_finds_the_two_consumer_protection_paragraphs(self):
        proc = self.cli("consumer_protection_law", "55", "--paragraph", "1")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        exact = json.loads(proc.stdout)
        rows = exact["references"]
        hits = [row for row in rows if row["source"]["corpus"] == "consumer_protection_impl"]
        self.assertEqual(
            [(row["source"]["article"], row["source"]["paragraph"], row["source"]["line"]) for row in hits],
            [("49", 1, 167), ("49", 2, 169)],
        )
        for row in hits:
            source = row["source"]
            text = (ROOT / source["file"]).read_text(encoding="utf-8").splitlines()[source["line"] - 1]
            self.assertIn(row["words"], text)
        whole_article = query(self.index, "consumer_protection_law", "55", None)["references"]
        self.assertEqual(whole_article, [])
        self.assertEqual(len(rows), 2)
        self.assertTrue(all("target" not in row for row in rows))
        combined = self.cli("consumer_protection_law", "55", "--include-paragraphs")
        self.assertEqual(combined.returncode, 0, combined.stderr)
        result = json.loads(combined.stdout)
        self.assertEqual(result["target"], query(self.index, "consumer_protection_law", "55", None)["target"])
        self.assertEqual(result["references"], [{**row, "target": exact["target"]} for row in rows])

    def test_article_union_matches_exact_queries_without_mutating_the_index(self):
        row = query(self.index, "consumer_protection_law", "55", 1)["references"][0]
        diagnostic = {**row, "status": "unresolved", "resolution_note": "unknown", "target_historical": None}
        index = {
            "corpora": {
                "law": {"law_id": "law", "articles": {"5": [2, 10], "5_1": [2]}},
                "old": {"law_id": "law", "articles": {"5": [2]}},
            },
            "incoming": {
                "law": {"5:10": [row], "5_1:2": [row], "50": [row], "5:2": [diagnostic, row],
                        "5": [row], "5:0": [diagnostic], "5:99": [diagnostic]},
                "old": {"5:2": [{**row, "target_historical": True}]},
                "external": {"5:1": [{**diagnostic, "status": "external"}]},
            },
        }
        before = json.dumps(index)
        for corpus, article, paragraphs in (
            ("law", "5", [None, 0, 2, 10, 99]), ("law", "5_1", [2]),
            ("old", "5", [2]), ("external", "5", [1]),
        ):
            with self.subTest(corpus=corpus, article=article):
                expected = []
                for para in paragraphs:
                    exact = query(index, corpus, article, para)
                    expected.extend({**r, "target": exact["target"]} for r in exact["references"])
                result = query(index, corpus, article, None, include_paragraphs=True)
                self.assertEqual(result["references"], expected)
                self.assertEqual(result["target"]["known"], corpus != "external")
        self.assertEqual(json.dumps(index), before)
        with self.assertRaises(ValueError):
            query(index, "law", "5", 0, include_paragraphs=True)
        with self.assertRaisesRegex(ValueError, "unknown target"):
            query(index, "external", "5", None)

    def test_outgoing_cli_follows_the_previous_paragraph(self):
        proc = self.cli("civil_code_personality", "1000", "--paragraph", "2", "--outgoing")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        result = json.loads(proc.stdout)
        self.assertEqual(result["source"], {
            "corpus": "civil_code_personality", "law_id": "civil_code", "article": "1000",
            "paragraph": 2, "known": True,
        })
        row, = result["references"]
        self.assertEqual(row["target"], {**result["source"], "paragraph": 1})
        self.assertEqual((row["words"], row["status"], row["source"]["line"]), ("前款", "resolved", 39))
        self.assertEqual(query_outgoing(self.index, "civil_code_personality", "1000", 1)["references"], [])

    def test_outgoing_returns_the_same_evidence_as_each_incoming_record(self):
        expected = defaultdict(list)
        for corpus, targets in self.index["incoming"].items():
            for address in targets:
                article, sep, suffix = address.partition(":")
                bucket = query(self.index, corpus, article, int(suffix) if sep else None)
                for row in bucket["references"]:
                    source = row["source"]
                    expected[source["corpus"], source["article"]].append({**row, "target": bucket["target"]})
        for (corpus, article), rows in expected.items():
            with self.subTest(corpus=corpus, article=article):
                result = query_outgoing(self.index, corpus, article, None)
                self.assertEqual(result["references"], sorted(rows, key=lambda row: row["source"]["paragraph"]))

    def test_real_targets_keep_book_inserted_and_unnumbered_identity(self):
        civil = query(self.index, "civil_code_general", "137", None)
        self.assertEqual(civil["target"]["law_id"], "civil_code")
        self.assertIn("civil_code_contracts", {r["source"]["corpus"] for r in civil["references"]})
        inserted = query(self.index, "criminal_law_general", "37_1", 1)
        self.assertEqual(inserted["target"]["law_id"], "criminal_law")
        self.assertTrue(any(r["source"]["article"] == "37_1" for r in inserted["references"]))
        excerpt = query(self.index, "insurance_law_2015_article_56", "56", None)
        self.assertEqual(excerpt["target"]["law_id"], "insurance_law")
        unnumbered = query(self.index, "labor_contract_law", "22", None)["references"]
        self.assertTrue(any(r["source"]["article"] == "unnumbered" for r in unnumbered))

    def test_historical_target_and_external_target_have_distinct_evidence(self):
        dated = query(self.index, "labor_dispute_interp1", "32", 1)["references"]
        self.assertTrue(any(r["target_historical"] and not r["source_historical"] for r in dated))
        external = query(self.index, "criminal_law_general", "313", None)
        self.assertFalse(external["target"]["known"])
        self.assertEqual({row["status"] for row in external["references"]}, {"external"})
        self.assertTrue(all(row["target_historical"] is None for row in external["references"]))

    def test_aggregate_rejects_paragraph_key_as_article(self):
        with self.assertRaisesRegex(ValueError, "invalid article"):
            query(self.index, "consumer_protection_law", "55:1", None, include_paragraphs=True)

    def test_known_empty_results_and_invalid_queries(self):
        legacy = query(self.index, "labor_contract_law_2007", "1", None)
        self.assertTrue(legacy["target"]["known"])
        self.assertEqual(legacy["target"]["law_id"], "labor_contract_law")
        self.assertEqual(legacy["references"], [])
        self.assertEqual(query(self.index, "labor_contract_law_2007", "1", None, include_paragraphs=True), legacy)
        for args, message in (
            (("civil_code_personality", "1000", "--outgoing", "--include-paragraphs"), b"for incoming queries"),
            (("civil_code_personality", "1000", "--outgoing", "--paragraph", "3"), b"unknown source"),
            (("unknown_corpus", "1", "--outgoing"), b"unknown corpus ID"),
            (("consumer_protection_law", "55", "--paragraph", "0", "--include-paragraphs"), b"not allowed"),
            (("unknown_corpus", "1", "--include-paragraphs"), b"unknown corpus ID"),
            (("consumer_protection_law", "999", "--include-paragraphs"), b"unknown target"),
            (("unknown_corpus", "1"), b"unknown corpus ID"),
            (("consumer_protection_law", "55", "--paragraph", "999"), b"unknown target"),
            (("consumer_protection_law", "55_0"), b"article must"),
            (("consumer_protection_law", "55", "--paragraph", "-1"), b"paragraph must"),
        ):
            with self.subTest(args=args):
                proc = self.cli(*args)
                self.assertEqual(proc.returncode, 2)
                self.assertIn(message, proc.stderr)

    def test_same_destination_distinct_diagnoses_and_both_historical_ends(self):
        corpus = "labor_contract_law"
        statutes = {
            corpus: {
                1: Article(corpus, 1, "第1条", [
                    Paragraph(1, "本法第二条第一款、本条例第二条第一款及本法第二条第一款。", line_no=2),
                ], [], "synthetic.md", 1),
                2: Article(corpus, 2, "第2条", [Paragraph(1, "测试内容。", line_no=5)], [], "synthetic.md", 4),
            }
        }
        refs = extract_refs_for_corpus(statutes)
        editions = [{"id": corpus, "title_zh": "测试语料"}]
        source = (corpus, 1, 1)
        target = (corpus, 2, 1)
        for repealed, flags in (({source}, (True, False)), ({target}, (False, True)),
                                ({source, target}, (True, True))):
            index = json.loads(render_citation_index(editions, statutes, refs, repealed))
            rows = query(index, corpus, "2", 1)["references"]
            self.assertEqual(len(rows), 2)
            diagnostics = {r["status"]: r["resolution_note"] for r in rows}
            self.assertEqual(diagnostics["resolved"], "")
            self.assertIn("keyword mismatch", diagnostics["unresolved"])
            by_status = {r["status"]: (r["source_historical"], r["target_historical"]) for r in rows}
            self.assertEqual(by_status, {"resolved": flags, "unresolved": (flags[0], None)})

    def test_illegal_previous_paragraph_keeps_diagnostic_without_inheriting_repeal(self):
        corpus = "labor_contract_law"
        article = Article(corpus, 1, "第1条", [
            Paragraph(1, "依照前款和本条第一款。", line_no=2),
        ], [], "synthetic.md", 1)
        statutes = {corpus: {1: article}}
        refs = extract_refs_for_corpus(statutes)
        index = json.loads(render_citation_index(
            [{"id": corpus, "title_zh": "测试语料"}], statutes, refs, {(corpus, 1, 1)},
        ))
        result = query(index, corpus, "1", 1)
        self.assertTrue(result["target"]["known"])
        self.assertEqual({r["words"]: r["target_historical"] for r in result["references"]},
                         {"本条第一款": True, "前款": None})

    def test_unknown_relative_article_cannot_alias_unnumbered_body(self):
        corpus = "test_reply"
        article = Article(corpus, 0, "无条号", [
            Paragraph(1, "前条第一款及本条第一款、第二款。前两款。", line_no=1),
        ], [], "synthetic.md", 1)
        statutes = {corpus: {0: article}}
        refs = extract_refs_for_corpus(statutes)
        index = json.loads(render_citation_index([{"id": corpus, "title_zh": "测试语料"}], statutes, refs, set()))
        result = query(index, corpus, "missing", 1)
        self.assertFalse(result["target"]["known"])
        self.assertIsNone(result["references"][0]["target_historical"])
        self.assertEqual(result["references"][0]["status"], "unresolved")
        unnumbered = query(index, corpus, "unnumbered", 1)
        self.assertTrue(unnumbered["target"]["known"])
        self.assertEqual([r["status"] for r in unnumbered["references"]], ["resolved"])
        for key, expected in (("missing", [1]), ("unnumbered", [0, 1, 2])):
            rows = query(index, corpus, key, None, include_paragraphs=True)["references"]
            self.assertEqual([(r["target"]["article"], r["target"]["paragraph"]) for r in rows],
                             [(key, para) for para in expected])
        for paragraph in (0, 2):
            result = query(index, corpus, "unnumbered", paragraph)
            self.assertFalse(result["target"]["known"])
            self.assertEqual([r["status"] for r in result["references"]], ["unresolved"])
        outgoing = query_outgoing(index, corpus, "unnumbered", 1)["references"]
        self.assertCountEqual([(r["target"]["article"], r["target"]["paragraph"], r["status"]) for r in outgoing], [
            ("unnumbered", 0, "unresolved"), ("missing", 1, "unresolved"),
            ("unnumbered", 1, "resolved"), ("unnumbered", 2, "unresolved"),
        ])

    @staticmethod
    def cli(*args):
        return subprocess.run(
            [sys.executable, str(ROOT / "scripts/citation_index.py"), *args],
            cwd=ROOT.parent, capture_output=True, check=False,
        )
