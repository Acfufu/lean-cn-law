"""Offline regressions for documentation builds and the deployed Pages tree."""

from contextlib import redirect_stderr, redirect_stdout
from datetime import date, timedelta
from fnmatch import fnmatchcase
import html
import io
import json
import os
from pathlib import Path
import posixpath
import re
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import build_review
import practice_portal
import build_site
import sync_registry
from generation import site_output


class BuildTests(unittest.TestCase):
    def setUp(self):
        self.enterContext(patch.object(build_site, "RESEARCH_TOPICS", {}))

    def test_docs_only_and_check_never_refresh_deployment_bundles(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            target = root / "site/docs/old.html"
            with (
                patch.multiple(build_site, ROOT=root, SITE_DIR=root / "site", ARCHIVE_DIGESTS={},
                               ZH_DOC_SPECS=[], EN_DOC_SPECS=[], REDIRECT_SPECS=[(target, "new.html", "新")]),
                patch.object(build_review, "render_outputs") as review,
                patch.object(build_site, "_load_dashboard_data") as dashboard,
                patch.object(build_site, "_build_theorem_map") as theorem_map,
                redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()),
            ):
                self.assertEqual(build_site.main(["--exclude-phase3", "--check"]), 1)
                self.assertFalse(target.parent.exists())
                self.assertEqual(build_site.main(["--exclude-phase3"]), 0)
                os.utime(target, (100, 100))
                before = target.stat().st_mtime_ns
                self.assertEqual(build_site.main(["--exclude-phase3"]), 0)
                self.assertEqual(target.stat().st_mtime_ns, before)
                target.write_bytes(target.read_bytes().replace(b"\n", b"\r\n"))
                self.assertEqual(build_site.main(["--exclude-phase3", "--check"]), 1)
                self.assertEqual(build_site.main(["--exclude-phase3"]), 0)
                self.assertEqual(target.read_bytes(), build_site.render_redirect("new.html", "新").encode())
                review.assert_not_called()
                dashboard.assert_not_called()
                theorem_map.assert_not_called()

    def test_status_sync_refreshes_tracked_pages_and_checks_the_full_site_once(self):
        workflow = (ROOT / ".github/workflows/sync-status.yml").read_text(encoding="utf-8")
        self.assertEqual(re.findall(r"python3 scripts/build_site.py (.*)", workflow),
                         ["--tracked-only", "--check --check-links"])
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            site = root / "site"
            site_output.write_if_changed(root / practice_portal.REPORT, "")
            site_output.write_if_changed(root / "results/unified_defects_ledger.json", '{"items":[]}')
            with (
                patch.multiple(build_site, ROOT=root, SITE_DIR=site, EN_SITE_DIR=site / "en",
                               ARCHIVE_DIGESTS={}, ZH_DOC_SPECS=[], EN_DOC_SPECS=[], REDIRECT_SPECS=[]),
                patch.object(build_site, "_load_dashboard_data"),
                patch.object(build_site, "render_phase3_research", return_value="research"),
                patch.object(build_site, "render_dashboard_page", return_value="dashboard"),
                patch.object(build_site, "render_defects_center_page", return_value="defects"),
                patch.object(build_site, "_build_theorem_map",
                             return_value=([(site / "assets/theorem-map/progress-data.js", "const p = 1;\n"),
                                            (site / "assets/theorem-map/explain-data.js", "const e = 1;\n")], {})),
                patch.object(build_site, "render_theorem_map_page", return_value="theorem"),
                patch.object(build_review, "render_outputs") as review,
                redirect_stdout(io.StringIO()),
            ):
                self.assertEqual(build_site.main(["--tracked-only"]), 0)
                review.assert_not_called()
                self.assertEqual((site / "en/docs/dashboard.html").read_text(), "dashboard")
                self.assertEqual((site / "assets/defects_ledger.json").read_text(), '{"items":[]}')
                self.assertEqual((site / "theorem-map/index.html").read_text(), "theorem")
                self.assertEqual((site / "en/theorem-map/index.html").read_text(), "theorem")
                self.assertEqual((site / "assets/theorem-map/progress-data.js").read_text(), "const p = 1;\n")
                self.assertEqual(build_site.main(["--check"]), 0)
                review.assert_called_once_with(root)

    def test_theorem_map_failure_blocks_publish(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            with (
                patch.multiple(build_site, ROOT=root, SITE_DIR=root / "site", ARCHIVE_DIGESTS={},
                               ZH_DOC_SPECS=[], EN_DOC_SPECS=[], REDIRECT_SPECS=[]),
                patch.object(build_site, "_build_theorem_map", side_effect=ValueError("manifest tampered")),
                redirect_stderr(io.StringIO()) as err,
            ):
                self.assertEqual(build_site.main(["--tracked-only"]), 1)
            self.assertIn("Theorem map build failed", err.getvalue())
            self.assertIn("manifest tampered", err.getvalue())

    def test_partial_builds_cannot_stage_or_validate_an_incomplete_site(self):
        for partial in ("--exclude-phase3", "--tracked-only"):
            for option in (["--output-dir", "build/site"], ["--check-links"], ["--check-topic"]):
                with self.subTest(partial=partial, option=option), redirect_stderr(io.StringIO()):
                    with self.assertRaises(SystemExit):
                        build_site.main([partial, *option])

    def test_scans_share_only_identical_sources_within_one_build(self):
        scan = sync_registry.scan_public_theorems_in_source
        source = "namespace A\ntheorem proof : True := trivial\nend A\n"
        with patch.object(sync_registry, "strip_lean_comments_and_strings",
                          wraps=sync_registry.strip_lean_comments_and_strings) as strip:
            with self.assertRaisesRegex(ValueError, "aborted"), sync_registry.reuse_theorem_scans():
                scan(source).clear()
                self.assertEqual(scan(source), ["A.proof"])
                self.assertEqual(strip.call_count, 1)
                self.assertEqual(scan(source.replace("proof", "nextProof")), ["A.nextProof"])
                lines = {}
                scan(source, lines=lines)
                self.assertEqual(lines, {"A.proof": 2})
                raise ValueError("aborted")
            scan(source)
            self.assertEqual(strip.call_count, 4)

    def test_cached_names_do_not_hide_multiline_comment_or_string_boundaries(self):
        scan = sync_registry.scan_public_theorems_in_source
        source = '/- note\nmore -/ theorem foo : True := trivial\ndef s := "a\nb"\n'
        with sync_registry.reuse_theorem_scans():
            self.assertEqual(scan(source), ["foo"])
            continued = {}
            self.assertEqual(scan(source, continued_lines=continued), ["foo"])
            self.assertEqual(continued, {2: 7, 4: 2})
            lines = {}
            continued.clear()
            scan(source, lines=lines, continued_lines=continued)
            self.assertEqual(lines, {"foo": 2})
            self.assertEqual(continued, {2: 7, 4: 2})

    def test_standalone_review_build_writes_version_last_and_only_for_live_pages(self):
        with (
            tempfile.TemporaryDirectory() as tmp,
            patch("build_cross_review.render_outputs", return_value=()),
            patch("build_defect_ledger.build_ledger", return_value={"items": []}),
            patch.object(practice_portal, "read_verdicts", return_value={}),
            patch.object(build_review, "collect", side_effect=lambda _, **kwargs: {}),
            patch.object(build_review, "render", return_value="<html></html>"),
            patch.object(site_output, "write_if_changed") as write,
        ):
            root = Path(tmp)
            build_review.build(root, check=True)
            write.assert_not_called()
            build_review.build(root)
            pages = ["review.html", "pilot.html", "en/review.html", "en/pilot.html"]
            written = [call.args[0] for call in write.call_args_list]
            self.assertEqual(written[-1], root / "site/review-version.json")
            self.assertCountEqual(written[:-1], [root / "site" / name for name in pages])
            write.reset_mock()
            build_review.build(root, destination=root / "portable")
            self.assertCountEqual([call.args[0] for call in write.call_args_list],
                                  [root / "portable" / name for name in pages])

    def test_pages_watches_inputs_and_checks_before_upload(self):
        workflow = (ROOT / ".github/workflows/pages.yml").read_text(encoding="utf-8")
        paths = re.findall(r'^      - "([^"]+)"$', workflow.split("  workflow_run:")[0], re.M)
        for source in (
            "scripts/build_site.py", "scripts/generation/site_output.py", "scripts/build_review.py",
            "scripts/generation/__init__.py", "scripts/practice_portal.py", practice_portal.REPORT,
            "scripts/build_cross_review.py", "scripts/cross_review.py", "scripts/review_exchange.py",
            "scripts/numeric_rule_trace.py", "scripts/build_national_skeleton.py",
            "scripts/dated_references.py", "scripts/norm_batch.py", "scripts/norm_sources.py",
            "scripts/build_skeleton.py", "scripts/citation_index.py", "scripts/civil_structure.py",
            "scripts/corpus_checksums.py", "scripts/pension_payment_schedule.py",
            "scripts/build_defect_ledger.py", "scripts/sync_registry.py", "scripts/semantic_coverage.py",
            "scripts/law_departments.py", "scripts/national_batch_audit.py", "scripts/topic_base.py",
            "scripts/china_law_mirror.py", "scripts/parsers.py", "scripts/civil_sources.py",
            "scripts/court_sources.py", "scripts/civil_source_specs.json",
            "scripts/review_ledger.py", "reports/skeleton_audit.json", "reports/national_310_benchmarks.json",
            "data/semantic_coverage/example.json", "corpus/manifest.json", "CnLaw/Kernel/Basic.lean",
            "data/norm_verify_required_regressions.json",
            "CnLaw.lean", "Main.lean", "CnLawNational/S/Index.lean", "docs/review/links/example.jsonl",
            "site/assets/review.js", "results/unified_defects_ledger.json",
            "docs/research/legacy-acceptance-60-days.md", "docs/en/research/legal-rule-mutation-testing.md",
            "site/sitemap.xml", "site/robots.txt",
            "scripts/theorem_map_articles.py", "scripts/theorem_map_build.py",
            "results/theorem_map_article_texts.json",
            "results/theorem_map_coverage_snapshot.json",
        ):
            self.assertTrue(any(fnmatchcase(source, p) for p in paths), source)
        self.assertIn("github.event.workflow_run.head_sha != github.sha", workflow)
        self.assertIn("persist-credentials: false", workflow)
        build, deploy = workflow.split("\n  deploy:\n")
        self.assertIn("scripts/build_site.py --check-links --output-dir build/site", build)
        self.assertIn("path: build/site", build)
        self.assertNotIn("touch site/", build)
        self.assertNotIn(": write", build)
        self.assertIn("needs: build", deploy)
        self.assertIn("pages: write", deploy)
        self.assertIn("id-token: write", deploy)
        self.assertNotIn("actions/checkout", deploy)
        order = ["configure-pages", "scripts/build_site.py --check-links", "upload-pages-artifact",
                 "sleep 3", "deploy-pages"]
        self.assertEqual(sorted(order, key=workflow.index), order)


class ResearchTopicTests(unittest.TestCase):
    def test_static_articles_match_report_and_link_both_ways(self):
        site = ROOT / "site"
        sitemap = ET.fromstring(build_site.render_sitemap())
        urls = [node.text for node in sitemap.findall("{*}url/{*}loc")]
        self.assertIn("Sitemap: https://lean-cn-law.com/sitemap.xml", (site / "robots.txt").read_text())
        titles = set()
        for lang, prefix in (("zh", ""), ("en", "en/")):
            report = build_site.render_phase3_research(lang)
            index = (site / prefix / "research/index.html").read_text(encoding="utf-8")
            for topic in build_site.research_topics(lang):
                with self.subTest(lang=lang, path=topic.path):
                    page = build_site.render_topic_page(topic, lang)
                    title = html.escape(topic.title)
                    abstract = html.escape(topic.summary)
                    url = f"https://lean-cn-law.com/{prefix}{topic.path}"
                    self.assertEqual(urls.count(url), 1)
                    self.assertEqual(re.findall(r'<link rel="canonical" href="([^"]+)"', page), [url])
                    self.assertIn(f"<title>{title} — LEAN-CHINA-LAW</title>", page)
                    self.assertNotIn(title, titles)
                    titles.add(title)
                    for code, base in (("zh-CN", ""), ("en", "en/")):
                        self.assertIn(f'hreflang="{code}" href="https://lean-cn-law.com/{base}{topic.path}"', page)
                    switch = ("../en/" if lang == "zh" else "../../") + topic.path
                    self.assertIn(f'class="lang-switch" href="{switch}"', page)
                    index_href = posixpath.relpath(topic.path, "research")
                    self.assertIn(f'href="{index_href}"', index)
                    self.assertIn(f'id="{topic.anchor}"><a href="../{topic.path}">{title}</a>', report)
                    self.assertIn(f'href="../research/phase-3.html#{topic.anchor}"', page)
                    self.assertIn(f'<p>{abstract} <a href="{topic.issue_url}"', report)
                    self.assertIn(f'name="description" content="{abstract}"', page)
                    article = page.split('<article class="article-body">')[1].split("</article>")[0]
                    for fragment in (f"<h1>{title}</h1>", f'class="article-lead">{abstract}</p>',
                                     "<table>", "<pre><code>", topic.issue_url, "/issues/2147", "2026-12-16"):
                        self.assertIn(fragment, article)
                    self.assertNotIn("<script", article)
        self.assertEqual(len(titles), 4)

    def test_legacy_deadlines_and_unsettled_status(self):
        death = date(2026, 1, 10)
        notice = death + timedelta(days=75)
        declaration = notice + timedelta(days=1)
        for lang, qualifiers in (("zh", ("假设", "待复核", "征求意见稿")),
                                 ("en", ("hypothetical", "legal review", "draft"))):
            case = next(t for t in build_site.research_topics(lang) if t.issue == 172)
            for qualifier in qualifiers:
                self.assertIn(qualifier, case.summary)
            self.assertIn("516691.html", case.body)
            self.assertIn("7818576.shtml", case.body)
            self.assertIn("1124", case.body)
            self.assertIn("LegacyAcceptance.lean#L31-L38", case.body)
            rows = [line for line in case.body.splitlines() if line.startswith("| ")][2:]
            self.assertEqual(len(rows), 2)
            for row, trigger in zip(rows, (death, notice)):
                last = trigger + timedelta(days=60)
                day = (declaration - trigger).days
                cells = build_site.split_table_row(row)
                if lang == "zh":
                    self.assertEqual(cells[2], f"{last.month} 月 {last.day} 日")
                    outcome = "逾期" if declaration > last else "期内"
                    self.assertEqual(cells[3], f"第 {day} 日，{outcome}")
                else:
                    month = {3: "March", 5: "May"}[last.month]
                    self.assertEqual(cells[2], f"{last.day} {month}")
                    outcome = "late" if declaration > last else "timely"
                    self.assertEqual(cells[3], f"Day {day}, {outcome}")

    def test_mutation_counts_are_limited_to_the_pinned_sample(self):
        for lang, limit in (("zh", "仅限"), ("en", "only three")):
            study = next(t for t in build_site.research_topics(lang) if t.issue == 2252)
            for term in (limit, "0/3", "3/3"):
                self.assertIn(term, study.summary)
            for evidence in ("591eae8afd59029d085d9ee37f1c4b4937f2f6ff", "a83ddadbe5418735a3fd7fd201bff6bd0ce4d3e6",
                             "#issuecomment-7736075726", "#issuecomment-7736077034", "/issues/2000",
                             "WrongSubject", "WrongCoordinate", "WrongAction", "functionActions.expected"):
                self.assertIn(evidence, study.body)


class CopyLinePromptTests(unittest.TestCase):
    def test_one_line_prompt_join_rules(self):
        join = build_site._one_line_prompt
        self.assertEqual(join(["请读 A。", "结合 B。", "需要我判断时再问。"]),
                         "请读 A。结合 B。需要我判断时再问。")
        self.assertEqual(join(["Read A.", "Check B.", "Ask me."]), "Read A. Check B. Ask me.")
        self.assertEqual(join(["第一行！", "第二行？", "第三行"]), "第一行！第二行？第三行")
        self.assertEqual(join(["A。", "", "   ", "B。"]), "A。B。")
        self.assertEqual(join(["末项无标点", "第二行"]), "末项无标点 第二行")

    def test_marker_only_binds_the_adjacent_fence(self):
        malformed = {
            "prose": "请复制：\n\n<!-- copy-line-prompt -->\n\n段落文字。\n\n```bash\npython3 x.py\n```\n",
            "heading": "<!-- copy-line-prompt -->\n\n## 标题\n\n```bash\npython3 x.py\n```\n",
            "thematic_break": "<!-- copy-line-prompt -->\n\n---\n\n```bash\npython3 x.py\n```\n",
            "no_fence": "文字\n\n<!-- copy-line-prompt -->\n\n结尾段落。\n",
            "eof_marker": "文字\n\n<!-- copy-line-prompt -->\n",
            "eof_blank": "文字\n\n<!-- copy-line-prompt -->\n\n",
        }
        for name, md in malformed.items():
            err = io.StringIO()
            with redirect_stderr(err):
                _title, body, _toc = build_site.markdown_to_html(md, Path("CONTRIBUTING.md"), "zh")
            with self.subTest(case=name):
                self.assertNotIn("data-copy-line", body)
                self.assertIn("copy-line-prompt marker", err.getvalue())
        for name, md in {
            "adjacent": "<!-- copy-line-prompt -->\n\n```text\nA。\nB。\n```\n",
            "comment_between": "<!-- copy-line-prompt -->\n\n<!-- 分隔 -->\n\n```text\nA。\nB。\n```\n",
            "blank_runs": "<!-- copy-line-prompt -->\n\n\n<!-- 分隔 -->\n\n\n```text\nA。\nB。\n```\n",
        }.items():
            err = io.StringIO()
            with redirect_stderr(err):
                _title, body, _toc = build_site.markdown_to_html(md, Path("CONTRIBUTING.md"), "zh")
            with self.subTest(case=name):
                self.assertIn('data-copy-line="A。B。"', body)
                self.assertNotIn("copy-line-prompt marker", err.getvalue())


class SiteOutputTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.site = Path(directory.name)
        self.revision = "a" * 64
        self.overlay = {
            self.site / "assets/contributors.json": '{"contributors":[]}',
            self.site / "assets/defects_ledger.json": '{"items":[]}',
            self.site / "review-version.json": json.dumps(self.revision),
        }
        for prefix in ("", "en"):
            for name in ("review.html", "pilot.html"):
                payload = json.dumps({"revision": self.revision, "practice": name == "pilot.html"})
                self.overlay[self.site / prefix / name] = f'<script id="review-data">{payload}</script>'

    def test_stage_uses_tracked_assets_and_fresh_pages_without_mutating_the_checkout(self):
        root = self.site
        site = root / "site"
        out = root / "build/site"
        subprocess.run(["git", "init", "-q"], cwd=root, check=True)
        site_output.write_if_changed(site / "index.html", "old")
        site_output.write_if_changed(site / "assets/a b.js", "tracked")
        subprocess.run(["git", "add", "--", "site/index.html", "site/assets/a b.js"], cwd=root, check=True)
        site_output.write_if_changed(site / "assets/a b.js", "preview")
        site_output.write_if_changed(site / "draft.html", "private")
        rendered = {site / "index.html": "new", site / "en/review.html": "review"}
        site_output.stage_site(site, out, rendered)
        self.assertEqual((out / "index.html").read_text(), "new")
        self.assertEqual((out / "assets/a b.js").read_text(), "preview")
        self.assertEqual((out / "en/review.html").read_text(), "review")
        self.assertTrue((out / ".nojekyll").is_file())
        self.assertFalse((out / "draft.html").exists())
        self.assertEqual((site / "index.html").read_text(), "old")
        self.assertFalse((site / "en/review.html").exists())
        self.assertFalse((site / ".nojekyll").exists())
        for unsafe in (out, site, site / "nested"):
            with self.assertRaises(ValueError):
                site_output.stage_site(site, unsafe, rendered)

    def test_overlay_and_written_files_resolve_the_same_local_links(self):
        (self.site / "index.html").write_text(
            '<a href="en/pilot.html?from=home#first">pilot</a><a href="/en/">English</a>'
            '<img src="assets/a%20b.png"><a href="//example.org/">external</a>'
            '<a href="https://example.org/">external</a><a href="#local">here</a>', encoding="utf-8")
        self.overlay[self.site / "assets/a b.png"] = "image"
        self.overlay[self.site / "en/index.html"] = '<div data-ledger-url="../assets/defects_ledger.json"></div>'
        self.assertEqual(site_output.check_site(self.site, self.overlay), [])
        self.assertFalse((self.site / "review.html").exists())
        for path, text in self.overlay.items():
            site_output.write_if_changed(path, text)
        self.assertEqual(site_output.check_site(self.site), [])
        (self.site / "assets/a b.png").unlink()
        self.assertIn("index.html:1: missing local target assets/a%20b.png", site_output.check_site(self.site))

    def test_rejects_missing_or_mismatched_review_and_dynamic_assets(self):
        page = self.site / "en/pilot.html"
        for value in ("", self.overlay[self.site / "review.html"], self.overlay[page].replace(self.revision, "b" * 64)):
            with self.subTest(value=value):
                errors = site_output.check_site(self.site, {**self.overlay, page: value})
                self.assertTrue(any("en/pilot.html" in e for e in errors))
        del self.overlay[page]
        self.overlay[self.site / "assets/contributors.json"] = "{}"
        self.overlay[self.site / "index.html"] = '<script src="missing.js"></script>'
        errors = site_output.check_site(self.site, self.overlay)
        for path in ("en/pilot.html", "assets/contributors.json", "missing.js"):
            self.assertTrue(any(path in e for e in errors))
