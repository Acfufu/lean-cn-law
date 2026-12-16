"""Regression tests for topic baselines using real Git commits and objects."""

import io
from contextlib import ExitStack, redirect_stderr, redirect_stdout
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import build_defect_ledger
import build_review
import build_site
import practice_portal
import sync_registry


LEDGER = build_defect_ledger.LEDGER_OUTPUT_REL.as_posix()
PHASE3 = "site/research/phase-3.html"
REGISTRY = "CnLaw.lean"
MAPPING = "docs/legal-mapping.md"
SNAPSHOT = "docs/STATUS.md"
INVALID = "0" * 40


class TopicBaseValidationTests(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.git("init", "--quiet", "--object-format=sha1")
        for rel in ("corpus/manifest.json", "reports/skeleton_audit.json", "results/summary.json"):
            self.write(rel, "{}\n")
        self.write(practice_portal.REPORT, "")
        self.write("site/assets/practice.json", "{}\n")
        for rel, start, end in (
            (SNAPSHOT, sync_registry.STATUS_START, sync_registry.STATUS_END),
            ("docs/en/STATUS.md", sync_registry.STATUS_START, sync_registry.STATUS_END),
            ("README.md", sync_registry.SUMMARY_START, sync_registry.SUMMARY_END),
            ("README_EN.md", sync_registry.SUMMARY_START, sync_registry.SUMMARY_END),
            ("site/index.html", sync_registry.PORTAL_PROGRESS_START, sync_registry.PORTAL_PROGRESS_END),
            ("site/en/index.html", sync_registry.PORTAL_PROGRESS_START, sync_registry.PORTAL_PROGRESS_END),
        ):
            self.write(rel, f"{start}\nbase snapshot\n{end}\n")
        for rel in (MAPPING, "docs/en/legal-mapping.md"):
            self.write(rel, "# Mapping\n")
        self.write("CnLaw/AxiomAudit.lean", "")
        self.fresh = {
            REGISTRY: sync_registry.render_cnlaw_root(self.root),
            LEDGER: build_defect_ledger.render_ledger_json(self.root),
            PHASE3: "<html>fresh zh</html>\n",
        }
        for rel in self.fresh:
            self.write(rel, self.original(rel))
        for rel in ("site/en/research/phase-3.html", "site/docs/dashboard.html",
                    "site/en/docs/dashboard.html", "site/defects/index.html",
                    "site/en/defects/index.html", "site/assets/defects_ledger.json",
                    "site/theorem-map/index.html", "site/en/theorem-map/index.html",
                    "site/assets/theorem-map/progress-data.js",
                    "site/assets/theorem-map/explain-data.js"):
            self.write(rel, f"base {rel}\n")
        self.base = self.commit()

    def original(self, rel):
        return "{}\n" if rel == LEDGER else f"base {rel}\n"

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, text=True).strip()

    def write(self, rel, text):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")

    def commit(self):
        self.git("add", "--", "CnLaw.lean", "CnLaw", "results", "reports",
                 "corpus", "site", "docs", "README.md", "README_EN.md")
        self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                 "-c", "commit.gpgsign=false", "commit", "-qm", "Fixture")
        return self.git("rev-parse", "HEAD")

    def check(self, rel, base, *, ok, message=None):
        args = ["--check-topic"] if base is None else ["--check-topic", "--base", base]
        with ExitStack() as stack:
            stack.enter_context(redirect_stdout(io.StringIO()))
            errors = stack.enter_context(redirect_stderr(io.StringIO()))
            if rel == LEDGER:
                stack.enter_context(patch.object(build_defect_ledger, "ROOT", self.root))
                rc = build_defect_ledger.main(args)
            elif rel == PHASE3:
                stack.enter_context(patch.multiple(
                    build_site, ROOT=self.root, SITE_DIR=self.root / "site",
                    EN_SITE_DIR=self.root / "site/en", ARCHIVE_DIGESTS={},
                    ZH_DOC_SPECS=[], EN_DOC_SPECS=[], REDIRECT_SPECS=[],
                ))
                stack.enter_context(patch.object(build_review, "render_outputs", return_value=[]))
                stack.enter_context(patch.object(build_site, "_load_dashboard_data"))
                stack.enter_context(patch.object(build_site, "render_phase3_research",
                                                side_effect=lambda lang: f"<html>fresh {lang}</html>\n"))
                stack.enter_context(patch.object(build_site, "render_dashboard_page", return_value="fresh\n"))
                stack.enter_context(patch.object(build_site, "render_defects_center_page", return_value="fresh\n"))
                stack.enter_context(patch.object(
                    build_site, "_build_theorem_map",
                    return_value=([(self.root / "site/assets/theorem-map/progress-data.js", "fresh\n"),
                                   (self.root / "site/assets/theorem-map/explain-data.js", "fresh\n")], {}),
                ))
                stack.enter_context(patch.object(build_site, "render_theorem_map_page", return_value="fresh\n"))
                rc = build_site.main(args)
            else:
                check_topic = sync_registry.check_topic
                stack.enter_context(patch.object(sys, "argv", ["sync_registry.py", *args]))
                stack.enter_context(patch.object(sync_registry, "check_topic",
                                                side_effect=lambda **kw: check_topic(self.root, **kw)))
                try:
                    rc = sync_registry.main()
                except ValueError as exc:
                    if message != "Restore base":
                        raise
                    print(exc, file=sys.stderr)
                    rc = 1
        self.assertEqual(rc == 0, ok, errors.getvalue())
        if message:
            self.assertIn(rel, errors.getvalue())
            self.assertIn(message, errors.getvalue())

    def test_invalid_commit_rejects_appended_lf(self):
        for rel in self.fresh:
            with self.subTest(path=rel):
                self.write(rel, self.original(rel) + "\n")
                self.check(rel, INVALID, ok=False, message=INVALID)

    def test_missing_blob_is_a_read_error(self):
        for rel in (*self.fresh, MAPPING, SNAPSHOT):
            with self.subTest(path=rel):
                oid = self.git("rev-parse", f"{self.base}:{rel}")
                obj = self.root / ".git/objects" / oid[:2] / oid[2:]
                with tempfile.TemporaryDirectory(dir=obj.parent) as tmp:
                    parked = Path(tmp) / obj.name
                    obj.rename(parked)
                    try:
                        self.check(rel, self.base, ok=False, message=oid)
                    finally:
                        parked.rename(obj)

    def test_tree_id_cannot_be_used_as_a_commit(self):
        tree = self.git("rev-parse", "HEAD^{tree}")
        for rel in self.fresh:
            with self.subTest(path=rel):
                self.check(rel, tree, ok=False, message=tree)

    def test_unchanged_regenerated_and_partial(self):
        for rel, fresh in self.fresh.items():
            with self.subTest(path=rel):
                self.check(rel, self.base, ok=True)
                self.write(rel, fresh)
                self.check(rel, self.base, ok=True)
                self.write(rel, fresh + "\n")
                self.check(rel, self.base, ok=False, message="Restore base")
                self.check(rel, None, ok=True)
                self.write(rel, self.original(rel))

    def test_new_generated_files_keep_their_existing_policy(self):
        for rel in self.fresh:
            (self.root / rel).unlink()
        base = self.commit()
        for rel in self.fresh:
            self.write(rel, self.original(rel) + "\n")
        for rel in self.fresh:
            self.check(rel, base, ok=True)

    def test_snapshot_still_requires_a_base_file(self):
        path = self.root / SNAPSHOT
        original = path.read_text(encoding="utf-8")
        path.unlink()
        base = self.commit()
        self.write(SNAPSHOT, original)
        self.check(SNAPSHOT, base, ok=False, message="Missing required snapshot")


if __name__ == "__main__":
    unittest.main()
