"""检验增设条号在语料导入、索引及引用解析中保持一致。"""
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

from parsers import Article, ArticleId, ArticleMap, Coverage, Paragraph, extract_refs_for_corpus, parse_china_law_dir, parse_single_markdown
from build_skeleton import (
    check_article_numbering,
    check_criminal_general_inventory,
    render_skeleton_proofs,
    render_statute_module,
)


class ArticleIdTests(unittest.TestCase):
    def test_official_inventory_detects_a_missing_inserted_or_final_article(self):
        path = ROOT / "corpus" / "criminal_law_general.md"
        articles = parse_single_markdown("criminal_law_general", path, path.name)
        check_criminal_general_inventory(articles)
        for missing in (ArticleId(17, 1), ArticleId(37, 1), 101):
            with self.subTest(missing=missing), self.assertRaisesRegex(ValueError, "官方文本的 103 个条号"):
                check_criminal_general_inventory([a for a in articles if a.article_no != missing])

    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)

    def parse(self, text, law_id="criminal_law_general"):
        path = self.directory / f"{law_id}.md"
        path.write_text(text, encoding="utf-8")
        return {a.article_no: a for a in parse_single_markdown(law_id, path, path.name)}

    def test_shanghai_resident_pension_captions_are_not_paragraphs(self):
        law_id = "shanghai_resident_pension_measures"
        path = ROOT / "corpus" / f"{law_id}.md"
        law = {a.article_no: a for a in parse_single_markdown(law_id, path, path.name)}
        self.assertEqual(len(law), 28)
        self.assertEqual([p.line_no for p in law[16].paragraphs], [93, 95, 97])
        self.assertEqual(len(law[20].paragraphs[0].items), 3)
        self.assertEqual([p.line_no for p in law[28].paragraphs], [179])
        with self.assertRaisesRegex(ValueError, "missing article caption"):
            self.parse("第一条 （条名）正文。", law_id)

    def test_inserted_headings_and_named_paragraph_references(self):
        law = self.parse(
            "第十七条 基本条。\n## 第十七条之一\n增设条第一款。\n增设条第二款。\n"
            "第十八条 参见《中华人民共和国刑法》第十七条之一第一款、第二款和第十七条之二。"
        )
        inserted = ArticleId(17, 1)
        self.assertEqual(list(law), [17, inserted, 18])
        self.assertEqual(law[17].full_text, "基本条。")
        self.assertEqual(law[inserted].header_raw, "第十七条之一")
        refs = extract_refs_for_corpus({"criminal_law_general": law})
        self.assertEqual(
            [(r.target_article, r.target_para, r.resolved) for r in refs],
            [(inserted, 1, True), (inserted, 2, True), (ArticleId(17, 2), None, False)],
        )
        self.assertEqual(refs[0].words, "《中华人民共和国刑法》第十七条之一第一款、第二款和第十七条之二")

    def test_inserted_articles_in_ranges_and_relative_citations(self):
        law = self.parse(
            "第十七条 参见本法第十七条至第十八条。\n"
            "第十七条之一 参见前条。\n参见本条第一款。\n"
            "第十七条之二 参见前条第二款。\n"
            "第十八条 参见前条和本法第十七条之一至第十七条之二。"
        )
        one, two = ArticleId(17, 1), ArticleId(17, 2)
        evidence = Coverage("criminal_law_general", "fixture", (17, one, two, 18))
        refs = extract_refs_for_corpus({"criminal_law_general": ArticleMap(list(law.values()), "fixture", evidence)})
        self.assertEqual([r.target_article for r in refs if r.source_article == 17], [17, one, two, 18])
        self.assertEqual([(r.target_article, r.target_para) for r in refs if r.source_article == one], [(17, None), (one, 1)])
        self.assertEqual([(r.target_article, r.target_para) for r in refs if r.source_article == two], [(one, 2)])
        self.assertEqual({r.target_article for r in refs if r.source_article == 18}, {one, two})
        self.assertTrue(all(r.resolved for r in refs))

    def test_preceding_article_at_incomplete_boundaries(self):
        law = self.parse("第十七条 参见前条。\n第十九条 参见前条。\n第十九条之二 参见前条。")
        refs = extract_refs_for_corpus({"criminal_law_general": law})
        self.assertEqual([r.source_article for r in refs], [17, 19, ArticleId(19, 2)])
        self.assertTrue(all(not r.resolved for r in refs))

    def test_out_of_scope_and_unresolved_are_distinct(self):
        law = self.parse(
            "第十七条 参见本法第一百二十条之一、本法第十七条之一。\n"
            "第十八条 参见本编第一百二十条之一。"
        )
        refs = extract_refs_for_corpus({"criminal_law_general": law})
        self.assertEqual(
            [(r.target_article, r.is_external, r.resolved) for r in refs],
            [(ArticleId(120, 1), True, True), (ArticleId(17, 1), False, False),
             (ArticleId(120, 1), False, False)],
        )

    def test_directory_parser_sorts_numeric_suffixes_and_preserves_heading(self):
        for label in ("第018条", "第017条之十", "第017条之二", "第017条", "第017条之一"):
            (self.directory / f"{label}.md").write_text(f"# {label}\n测试正文。\n", encoding="utf-8")
        articles = parse_china_law_dir("test", self.directory)
        self.assertEqual(
            [a.article_no for a in articles],
            [17, ArticleId(17, 1), ArticleId(17, 2), ArticleId(17, 10), 18],
        )
        self.assertEqual(articles[1].header_raw, "第017条之一")

    def test_directory_parser_preserves_distinct_dotted_articles(self):
        for label in ("第91.3条", "第91条之三", "第91.03条", "第91条"):
            (self.directory / f"{label}.md").write_text(f"# {label}\n测试正文。\n", encoding="utf-8")
        articles = parse_china_law_dir("test", self.directory)
        self.assertEqual(
            [a.article_no for a in articles],
            [91, ArticleId(91, dot="03"), ArticleId(91, dot="3"), ArticleId(91, 3)],
        )

    def test_first_article_inserted_suffix_is_flagged_as_numbering_issue(self):
        arts = [
            Article(
                law_id="slice",
                article_no=ArticleId(1118, 1),
                header_raw="第一千一百一十八条之一",
                paragraphs=[Paragraph(para_no=1, text="首条错误增设条。")],
                open_texture=[],
                source_file="slice.md",
                line_no=1,
            ),
            Article(
                law_id="slice",
                article_no=1119,
                header_raw="第一千一百一十九条",
                paragraphs=[Paragraph(para_no=1, text="正常起始条。")],
                open_texture=[],
                source_file="slice.md",
                line_no=2,
            ),
        ]
        issues = check_article_numbering("slice", arts, expected_start_article=1119)
        self.assertEqual(
            issues,
            [{"law_id": "slice", "expected": "1119", "actual": "1118_1"}],
        )

    def test_chunked_skeleton_proofs_support_inserted_article_at_chunk_boundary(self):
        # 构造超过 150 条的合成法典，并在第 64 条（chunk 0 末尾，索引 63）放置增设条号 ArticleId(63, 1)。
        article_ids = [*(range(1, 64)), ArticleId(63, 1), *(range(64, 155))]
        arts = [
            Article(
                law_id="synthetic_large",
                article_no=aid,
                header_raw=f"第{aid}条",
                paragraphs=[Paragraph(para_no=1, text="测试条文。")],
                open_texture=[],
                source_file="synthetic_large.md",
                line_no=i + 1,
            )
            for i, aid in enumerate(article_ids)
        ]
        import json
        manifest = json.loads((ROOT / "corpus" / "manifest.json").read_text(encoding="utf-8"))
        corpus_meta = next(c for c in manifest["corpora"] if c["id"] == "criminal_law_general")
        mod_src = render_statute_module(corpus_meta, arts)
        self.assertIn("articleSuffix := 1", mod_src)
        proofs_src = render_skeleton_proofs(
            [corpus_meta],
            {"criminal_law_general": {a.article_no: a for a in arts}},
            {"criminal_law_general": arts},
            [],
            [],
        )
        self.assertIn("getLast?.map Sec.articleId = some ⟨63, 1⟩", proofs_src)
        self.assertIn("articlesContiguousFrom.go ⟨63, 1⟩", proofs_src)
