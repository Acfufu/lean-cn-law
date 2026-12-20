"""Check bilingual reader navigation with and without JavaScript."""
from html import escape, unescape
from html.parser import HTMLParser
from pathlib import Path
import json
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from urllib.parse import urlsplit
from xml.etree import ElementTree


sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build_review
import build_site
from verification import ci_scope

SITE = Path(__file__).resolve().parents[2] / "site"
ORDER = ["index.html", "docs/about-lean.html", "public/index.html", "research/index.html",
         "theorem-map/index.html", "docs/roadmap.html", "docs/dashboard.html", "defects/index.html",
         "docs/contributing.html"]


class Links(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.nav = []
        self.active = []
        self.in_nav = False
        self.local = []
        self.lang = None
        self.feed(path.read_text(encoding="utf-8"))

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "nav":
            self.in_nav = attrs.get("class") == "header-nav"
        if tag != "a" or "href" not in attrs:
            return
        link = urlsplit(attrs["href"])
        if link.scheme or not link.path:
            return
        self.local.append(link)
        if attrs.get("class") == "lang-switch":
            self.lang = link.path
        elif self.in_nav:
            self.nav.append(link.path)
            if attrs.get("aria-current") == "page":
                self.active.append(link.path)

    def handle_endtag(self, tag):
        if tag == "nav":
            self.in_nav = False


class ReaderNavigationTests(unittest.TestCase):
    def test_rendered_dashboard_progress(self):
        # The shared dashboard snapshots may stay at the base revision until the next sync.
        data = build_site._load_dashboard_data()
        for lang in ("zh", "en"):
            page = build_site.render_dashboard_page(lang, data=data)
            overview = page.split('<section id="overview">')[1].split("</section>")[0]
            facts, details = overview.split('<details class="reading-stats">')
            self.assertIn('class="dashboard-facts"', facts)
            self.assertIn('class="progress-ledger"', details)
            self.assertIn('href="../defects/index.html?bucket=candidate_to_review"', page)

    def test_dismissed_is_reviewed_but_not_confirmed(self):
        from unittest.mock import patch
        import sync_registry

        metrics = sync_registry.collect_live_metrics()
        ledger = metrics["defect_ledger"]
        ledger["summary"].update(
            total_deduplicated=5, confirmed_total=3, resolved_false_positive_total=1,
            adjudicated_total=4, candidate_to_review_total=1, candidate_with_lean_proof=1,
            candidate_doctrinal_only=0, confirmed_by_taxonomy={"legislativeDefect": 3},
        )
        dept = ledger["by_department"][0]
        dept.update(total=5, confirmed=3, resolved_false_positive=1,
                    candidate_to_review=1, candidate_with_lean_proof=1)
        ledger["by_department"] = [dept]
        metrics["defect_ledger"] = None
        with (patch.object(sync_registry, "collect_live_metrics", return_value=metrics),
              patch("build_defect_ledger.build_ledger", return_value=ledger)):
            data = build_site._load_dashboard_data()
        for lang, equation, dismissal in (
            ("zh", "已复核 4 + 待人工复核 1 = 5", "排除误报 1"),
            ("en", "4 reviewed + 1 awaiting review = 5", "1 dismissed"),
        ):
            with self.subTest(lang=lang):
                page = build_site.render_dashboard_page(lang, data=data)
                center = build_site.render_defects_center_page(lang, data=data)
                self.assertIn(equation, page)
                self.assertIn(dismissal, page)
                self.assertIn(dismissal, center)
                self.assertIn("80.0% (4 / 5)", center)
                self.assertIn('id="tabCountConfirmed">3<', center)
                self.assertIn('data-bucket="resolved_false_positive"', center)
                self.assertIn('id="tabCountDismissed">1<', center)
                self.assertIn(dismissal, sync_registry.render_portal_progress_html(data["metrics"], lang=lang))

    def test_dashboard_comparisons_and_mobile_labels(self):
        for root in (SITE, SITE / "en"):
            page = (root / "docs/dashboard.html").read_text(encoding="utf-8")
            tables = {}
            for block in page.split('<div class="dashboard-table ')[1:]:
                name, markup = block.split('">', 1)
                table = ElementTree.fromstring(markup.split("</div>", 1)[0])
                headings = [h.text for h in table.findall("thead/tr/th")]
                rows = table.findall("tbody/tr")
                for row in rows:
                    self.assertIsNotNone(row.find('th[@scope="row"]'))
                    labels = [s.text for s in row.findall('td/span[@class="cell-label"]')]
                    self.assertEqual(labels, headings[1:])
                tables[name] = rows
            self.assertEqual(set(tables), {"layers", "coverage", "reviews", "channels", "audit"})
            self.assertEqual([r.findtext("th") for r in tables["coverage"]],
                             [r.findtext("th") for r in tables["reviews"]])
            for row in tables["reviews"][:-1]:
                review, discussion = row.findall(".//a")
                self.assertIn("defects/index.html?dept=", review.get("href"))
                self.assertIn("/issues/", discussion.get("href"))

    def test_shared_navigation_and_language_switch(self):
        # Deployment builds the review pages. Check a fresh copy even if a local build exists.
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        generated = Path(temporary.name)
        build_review.build(destination=generated)
        for root, other in [(SITE, SITE / "en"), (SITE / "en", SITE)]:
            for name in ORDER + ["docs/developer-guide.html", "docs/maintainer-playbook.html",
                                 "docs/audit-log.html", "research/phase-3.html"]:
                with self.subTest(root=root, page=name):
                    page = root / name
                    links = Links(page)
                    destinations = [(page.parent / href).resolve() for href in links.nav]
                    self.assertEqual(destinations, [root / target for target in ORDER])
                    self.assertEqual((page.parent / links.lang).resolve(), other / name)
                    if name in ORDER:
                        self.assertEqual([(page.parent / a).resolve() for a in links.active], [page])
                    if name in ORDER[:5] + ["docs/contributing.html"]:
                        for link in links.local:
                            dest = (page.parent / link.path).resolve()
                            if dest in (root / "review.html", root / "pilot.html"):
                                dest = generated / dest.relative_to(SITE)
                                self.assertIn('id="review-data"', dest.read_text(encoding="utf-8"))
                            self.assertTrue(dest.is_file(), dest)
                            if link.fragment:
                                self.assertIn(f'id="{link.fragment}"', dest.read_text(encoding="utf-8"))

    def test_responsive_navigation_in_browser(self):
        """Exercise the shared assets with real headers, including the frozen report links."""
        if ci_scope.browser_tests_skipped():
            self.skipTest("statute-only change: headless browser probes skipped")
        browser = shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chrome")
        if not browser:
            self.skipTest("Chrome or Chromium not on PATH")
        css = (SITE / "assets/style.css").read_text(encoding="utf-8")
        js = (SITE / "assets/app.js").read_text(encoding="utf-8")
        frames = []
        for name in ("index.html", "en/docs/dashboard.html", "research/phase-1.html", "wechat/index.html"):
            page = SITE / name
            source = page.read_text(encoding="utf-8")
            header = source[source.index('<header class="site-header">'):source.index("</header>") + 9]
            lang = "en" if name.startswith("en/") else "zh-CN"
            # srcdoc keeps all frames same-origin and permits real 320px viewports in headless Chrome.
            fixture = (f'<!doctype html><html lang="{lang}"><base href="{page.as_uri()}">'
                       f'<style>{css}</style>{header}<script>'
                       'const destinations = () => [...document.querySelectorAll("header a")].map(a => a.href).sort().join("|");'
                       'window.original = destinations(); window.destinations = destinations;'
                       f'</script><script>{js}</script></html>')
            for width in (320, 1024):
                frames.append(f'<iframe title="{name}" width="{width}" height="520" srcdoc="{escape(fixture)}"></iframe>')
        probe = """
        window.addEventListener("load", () => {
          for (const frame of document.querySelectorAll("iframe")) {
            const doc = frame.contentDocument, win = frame.contentWindow;
            function check(ok, reason) {
              if (!ok) throw Error(frame.title + " " + frame.width + " " + reason);
            }
            check(win.original === win.destinations(), "changed or duplicate link");
            const nav = doc.querySelector(".header-nav");
            const menu = doc.querySelector(".menu-toggle");
            const theme = doc.querySelector("#themeToggle");
            check(menu && theme && doc.querySelectorAll(".theme-toggle").length === 1, "missing controls");
            const labels = doc.documentElement.lang === "en" ? ["Pneuma", "Ousia"] : ["芒", "荒"];
            for (let i = 0; i < 2; i++) {
              const dark = doc.documentElement.dataset.theme === "ousia";
              const label = labels[Number(dark)];
              check(theme.innerText.trim() === label && theme.getAttribute("aria-label").includes(label),
                    "current reading theme");
              check(theme.querySelector(".arkhe-dot").offsetWidth, "visible theme marker");
              theme.click();
              check((doc.documentElement.dataset.theme === "ousia") !== dark, "theme changed");
            }
            if (frame.width === "320") {
              check(!nav.offsetWidth && menu.offsetWidth, "menu initially closed");
              menu.click();
              check(nav.offsetWidth && menu.getAttribute("aria-expanded") === "true", "open menu");
              check([...nav.querySelectorAll("a")].every(a => a.offsetHeight >= 44), "tap targets");
              nav.querySelector("a").focus();
              doc.activeElement.dispatchEvent(new KeyboardEvent("keydown", {key:"Escape", bubbles:true}));
              check(!nav.offsetWidth && doc.activeElement === menu, "Escape restores focus");
            } else {
              const groups = nav.querySelectorAll("summary");
              check(groups.length === 2 && !menu.offsetWidth, "desktop groups");
              groups[0].click();
              check(groups[0].parentNode.querySelectorAll("a").length === 2, "both reports");
              groups[1].click();
              check(!groups[0].parentNode.open && groups[1].parentNode.open, "one open group");
              doc.body.click();
              check(!nav.querySelector("details[open]"), "dismiss outside");
            }
            check(doc.querySelector(".header-inner").scrollWidth <= win.innerWidth, "overflow");
          }
          document.body.textContent = "passed";
        });
        window.onerror = message => { document.body.textContent = message; };
        """
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "navigation.html")
            path.write_text('<!doctype html><meta charset="utf-8">' + "".join(frames) +
                            f"<script>{probe}</script>", encoding="utf-8")
            # A sibling headless probe stalled 41.4 s on a shared runner (#2680);
            # keep a bounded failure with room for cold starts.
            result = subprocess.run([browser, "--headless", "--disable-background-networking",
                                     f"--user-data-dir={tmp}/profile", "--dump-dom", path.as_uri()],
                                    check=True, capture_output=True, timeout=120)
            self.assertTrue(b"<body>passed</body>" in result.stdout, result.stdout[-500:])

    def test_agent_prompt_copy_button(self):
        pages = [(SITE, "复制一行提示词给 Agent", ""),
                 (SITE / "en", "Copy one-line prompt for an agent", " ")]
        for root, label, sep in pages:
            page = (root / "docs/contributing.html").read_text(encoding="utf-8")
            block = '<div class="prompt-copy">' + page.split('<div class="prompt-copy">', 1)[1].split("</div></div>", 1)[0] + "</div></div>"
            code = unescape(block.split("<pre><code>", 1)[1].split("</code></pre>", 1)[0])
            copied = unescape(block.split('data-copy-line="', 1)[1].split('"', 1)[0])
            self.assertEqual(copied, sep.join(line.strip() for line in code.splitlines()))
            self.assertNotIn("\n", copied)
            self.assertIn(f">{label}</button>", block)
            self.assertIn('class="prompt-copy-status" role="status" aria-live="polite"', block)

    def test_agent_prompt_copy_button_in_browser(self):
        if ci_scope.browser_tests_skipped():
            self.skipTest("statute-only change: headless browser probes skipped")
        browser = shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chrome")
        if not browser:
            self.skipTest("Chrome or Chromium not on PATH")
        css = (SITE / "assets/style.css").read_text(encoding="utf-8")
        js = (SITE / "assets/app.js").read_text(encoding="utf-8")
        targets = [(SITE / "docs" / "contributing.html", "fenced"),
                   (SITE / "index.html", "card"), (SITE / "en" / "index.html", "card")]
        for page, shape in targets:
            with self.subTest(page=page.relative_to(SITE).as_posix()):
                source = page.read_text(encoding="utf-8")
                if shape == "fenced":
                    block = ('<div class="prompt-copy">'
                             + source.split('<div class="prompt-copy">', 1)[1].split("</div></div>", 1)[0]
                             + "</div></div>")
                else:
                    block = re.search(r'<div class="prompt-copy join-prompt">.*?</div>\s*</div>',
                                      source, re.S).group(0)
                copied = unescape(block.split('data-copy-line="', 1)[1].split('"', 1)[0])
                is_en = page.parent.name == "en"
                probe = """
                window.addEventListener("load", async () => {
                  try {
                    const btn = document.querySelector(".prompt-copy-btn");
                    const status = document.querySelector(".prompt-copy-status");
                    if (!btn || !status) throw Error("missing controls");
                    const emptyStyle = getComputedStyle(status);
                    if (emptyStyle.display === "none" || emptyStyle.visibility === "hidden"
                        || status.getClientRects().length === 0)
                      throw Error("live region removed from the a11y tree");
                    btn.click();
                    await new Promise(r => setTimeout(r, 0));
                    if (window.copied !== window.expected || window.copied.includes("\\n"))
                      throw Error("copied text");
                    if (!status.textContent.includes(window.okWord)) throw Error("no copy feedback");
                    window.reject = true;
                    btn.click();
                    await new Promise(r => setTimeout(r, 0));
                    const box = document.querySelector(".prompt-copy-manual");
                    if (!box) throw Error("no manual fallback");
                    const style = getComputedStyle(box);
                    const rect = box.getBoundingClientRect();
                    if (box.hidden || style.display === "none" || style.visibility === "hidden"
                        || rect.height < 8 || rect.width < 8)
                      throw Error("manual fallback not rendered");
                    if (box.value !== window.expected) throw Error("manual fallback text");
                    if (!status.textContent.includes(window.fbWord)) throw Error("no fallback notice");
                    document.body.textContent = "passed";
                  } catch (error) { document.body.textContent = error.message; }
                });
                """
                fixture = (
                    f'<!doctype html><html lang="{("en" if is_en else "zh-CN")}">'
                    f'<base href="{page.as_uri()}">'
                    f"<style>{css}</style>{block}<script>"
                    'window.expected = document.querySelector(".prompt-copy-btn").getAttribute("data-copy-line");'
                    "window.copied = null; window.reject = false;"
                    f"window.okWord = {json.dumps('Copied' if is_en else '已复制')}; "
                    f"window.fbWord = {json.dumps('copy the full text' if is_en else '手动复制')}; "
                    "Object.defineProperty(navigator, 'clipboard', { configurable: true, value: {"
                    "  writeText(text) { window.copied = text;"
                    " return window.reject ? Promise.reject(Error('denied')) : Promise.resolve(); }"
                    "} });"
                    f"</script><script>{js}</script></html>"
                )
                with tempfile.TemporaryDirectory() as tmp:
                    path = Path(tmp, "prompt-copy.html")
                    path.write_text('<!doctype html><meta charset="utf-8">' + fixture
                                    + f"<script>{probe}</script>", encoding="utf-8")
                    # A sibling headless probe stalled 41.4 s on a shared runner (#2680);
                    # keep a bounded failure with room for cold starts.
                    result = subprocess.run([browser, "--headless", "--disable-background-networking",
                                             f"--user-data-dir={tmp}/profile",
                                             "--virtual-time-budget=1000", "--dump-dom", path.as_uri()],
                                            check=True, capture_output=True, timeout=120)
                    self.assertTrue(b"<body>passed</body>" in result.stdout, result.stdout[-500:])

    def test_home_and_participation_guide(self):
        for root in (SITE, SITE / "en"):
            home = (root / "index.html").read_text(encoding="utf-8")
            sections = ["public-reports", "research-reports", "progress", "join", "project"]
            positions = [home.index(f'id="{s}"') for s in sections]
            self.assertEqual(positions, sorted(positions))
            hero = home.split('<section class="portal-hero">')[1].split("</section>")[0]
            title = ("中国法律体系形式化建模与立法验证" if root == SITE else
                     "Formal Modeling and Legislative Verification of Chinese Law")
            self.assertIn(f"<h1>{title}</h1>", hero)
            self.assertIn('class="action-primary" href="public/phase-1.html#tax"', hero)
            self.assertIn('href="docs/about-lean.html"', hero)
            self.assertIn('<span class="hero-art-seal">谕示裁定枢机</span>', hero)
            self.assertEqual(hero.count("<a "), 2)
            main = home.split("<main", 1)[1].split("</main>", 1)[0]
            for target, count in {"docs/about-lean.html": 1, "public/index.html": 1, "research/index.html": 1,
                                  "docs/dashboard.html": 1, "defects/index.html": 1,
                                  "docs/contributing.html": 1}.items():
                self.assertEqual(main.count(f'href="{target}"'), count, target)
            self.assertEqual(main.count('href="defects/index.html?bucket=candidate_to_review"'), 1)
            stats = main.split('<details class="reading-stats">')[1].split("</details>")[0]
            self.assertIn("<!-- portal-progress:start -->", stats)
            self.assertIn("<!-- portal-progress:end -->", stats)
            self.assertNotIn('class="entry-list"', main)
            join = main.split('id="join"', 1)[1].split('id="project"', 1)[0]
            for target in ("defects/index.html?bucket=candidate_to_review", "review.html",
                           "pilot.html", "docs/contributing.html"):
                self.assertIn(f'href="{target}"', join)
            self.assertEqual(join.count('data-copy-line="'), 1)
            prompt_visible = "<pre>" in join
            self.assertTrue(prompt_visible or "<noscript>" in join,
                            "no fallback path for readers without JavaScript")

            center = (root / "defects/index.html").read_text(encoding="utf-8")
            filters = center.split('id="defectsFiltersAnchor"')[1].split("</section>")[0]
            basic, advanced = filters.split('id="moreFilters"')
            for control in ("filterSearch", "filterDept", "filterReset"):
                self.assertIn(f'id="{control}"', basic)
            for control in ("filterProof", "filterChannel", "filterPractice"):
                self.assertIn(f'id="{control}"', advanced)
            for bucket in ("all", "confirmed", "candidate_to_review"):
                self.assertIn(f'data-bucket="{bucket}"', basic)
            guide = (root / "docs/contributing.html").read_text(encoding="utf-8")
            self.assertEqual(join.split('data-copy-line="', 1)[1].split('"', 1)[0],
                             guide.split('data-copy-line="', 1)[1].split('"', 1)[0])
            if not prompt_visible:
                # The card itself renders no prompt text, so the no-JS reader can only be served here.
                self.assertIn("<noscript>", join)
                self.assertIn("<pre><code>", guide)
            for template in ("defect_lead", "legal_review", "statute_track"):
                self.assertIn(f"issues/new?template={template}.yml", guide)
            self.assertIn(".agents/skills/lean-cn-law-start/SKILL.md", guide)
            self.assertIn("AGENTS.md", guide)
            self.assertNotIn("repo-only:", guide)
