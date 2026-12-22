"""Exercise the CLI against disposable Git histories only."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "preview_merge.py"
PROOFS = "CnLaw/Generated/SkeletonProofs.lean"
AUDIT = "reports/skeleton_audit.json"


class PreviewMergeTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        self.env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
        self.git("init", "--template=", "-b", "base")
        self.git("config", "user.name", "Fixture")
        self.git("config", "user.email", "fixture@example.org")
        self.save("base", "tracked")

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, env=self.env)

    def save(self, text, *paths):
        for name in paths:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text + "\n", encoding="utf-8")
        self.git("add", "--", *paths)
        self.git("commit", "-qm", text)

    def diverge(self, *paths):
        for branch in ("left", "right"):
            self.git("switch", "-qc", branch, "base")
            self.save(branch, *paths)

    def preview(self, *args, status=1):
        result = subprocess.run([sys.executable, str(SCRIPT), *args], cwd=self.root,
                                env=self.env, capture_output=True, encoding="utf-8")
        self.assertEqual(result.returncode, status, result)
        if status == 2:
            self.assertTrue(result.stderr)
            self.assertFalse(result.stdout)
            self.assertNotIn("Git 报告冲突", result.stderr)
        else:
            self.assertFalse(result.stderr)
        return result.stdout

    def test_clean_despite_both_sides_editing_one_file(self):
        self.save("first\n1\n2\n3\nlast", "tracked")
        self.git("switch", "-qc", "left")
        self.save("left\n1\n2\n3\nlast", "tracked")
        self.git("switch", "-qc", "right", "base")
        self.save("first\n1\n2\n3\nright", "tracked")
        output = self.preview("left", "HEAD", status=0)
        self.assertIn("未报告合并冲突", output)
        self.assertNotIn("python scripts/", output)

    def test_generated_only_groups_commands(self):
        self.diverge(PROOFS, AUDIT, "CnLaw.lean", "CnLaw/Generated/BoundaryWitnesses.lean",
                     "results/unified_defects_ledger.json",
                     "site/en/research/phase-3.html")
        output = self.preview("left", "right")
        self.assertNotIn("人工处理", output)
        self.assertIn(PROOFS, output)
        self.assertIn(AUDIT, output)
        for command in ("build_skeleton.py", "search_boundaries.py",
                        "sync_registry.py --sync-imports",
                        "build_defect_ledger.py",
                        "build_site.py"):
            self.assertEqual(output.count(f"python scripts/{command}\n"), 1)
            self.assertEqual(output.count(f"python scripts/{command} --check\n"), 1)

    def test_sources_and_mixed_pages_stay_manual(self):
        sources = ("corpus/manifest.json", "CnLaw/AxiomAudit.lean", "README.md",
                   "docs/en/STATUS.md", "site/index.html", "scripts/build_skeleton.py")
        self.diverge(*sources, PROOFS, AUDIT)
        manual, generated = self.preview("left", "right").split("生成物（")
        for path in sources:
            self.assertIn(f'"{path}"', manual)
        self.assertNotIn(PROOFS, manual)
        self.assertIn(PROOFS, generated)
        self.assertIn(AUDIT, generated)

    def test_unknown_paths_and_archives_stay_manual(self):
        unknown = ("CnLaw/Generated/New.lean", "reports/待查 file.json",
                   "site/research/phase-1.html", "results/new.csv")
        self.diverge(*unknown)
        output = self.preview("left", "right")
        for path in unknown:
            self.assertIn(f'"{path}"', output)
        self.assertNotIn("python scripts/", output)

    @unittest.skipIf(os.name == "nt", "Windows does not support newlines in filenames")
    def test_newline_in_path_cannot_forge_a_generated_file(self):
        self.diverge("other\n" + AUDIT)
        output = self.preview("left", "right")
        self.assertIn(r"other\nreports/skeleton_audit.json", output)
        self.assertNotIn("python scripts/", output)

    def test_invalid_inputs(self):
        blob = self.git("rev-parse", "HEAD:tracked").decode().strip()
        for args in (("HEAD",), ("missing", "base"), ("--", "--all", "HEAD"),
                     ("^HEAD", "HEAD"), (blob, "HEAD"), ("HEAD", "HEAD:tracked")):
            with self.subTest(args=args):
                self.preview(*args, status=2)

    def test_ambiguous_ref_requires_disambiguation(self):
        self.diverge("tracked")
        self.git("tag", "left", "right")
        self.git("config", "core.warnAmbiguousRefs", "false")
        self.preview("left", "right", status=2)
        self.preview("refs/heads/left", "right")

    def test_unrelated_histories_are_not_a_clean_merge(self):
        self.git("switch", "--orphan", "other", "-q")
        self.save("other", "other")
        self.preview("base", "other", status=2)

    def test_preserves_dirty_tree_index_refs_and_objects_and_ignores_drivers(self):
        self.save("* merge=fixture", ".gitattributes")
        self.diverge("tracked", PROOFS)
        self.git("config", "merge.fixture.driver", "echo ran > driver-ran")
        tracked = self.root / "tracked"
        tracked.write_bytes(b"staged")
        self.git("add", "--", "tracked")
        tracked.write_bytes(b"unstaged")
        (self.root / "untracked").write_bytes(b"keep")

        def snapshot():
            return {p.relative_to(self.root): p.read_bytes() for p in self.root.rglob("*") if p.is_file()}

        before = snapshot()
        self.preview("left", "right")
        self.preview("base", "right", status=0)
        self.preview("missing", "right", status=2)
        self.assertEqual(snapshot(), before)
