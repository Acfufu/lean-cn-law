"""Offline contracts. No external model or network required."""
from contextlib import contextmanager
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
try:
    import semantic_crosscheck as cross
    import preflight_pr
finally:
    sys.path.pop(0)


ZH = "docs/mapping/demo.md"
EN = "docs/en/mapping/demo.md"
MODEL = "CnLaw/Semantics/Demo.lean"
FILES = {ZH: "甲的下限为八元", EN: "A: at least 8 yuan", MODEL: "def limitFen := 801"}
RESPONSES = {
    "zh": {"claims": [[1, 1, "八元", "A floor", "yuan", ">=8"]], "gaps": []},
    "en": {"claims": [[1, 1, "8 yuan", "A floor", "yuan", ">=8"]], "gaps": []},
    "lean": {"claims": [[1, 1, "801", "A floor", "fen", ">=801"]], "gaps": []},
    "cases": {"cases": [], "gaps": []},
    "align": {"groups": [[1, 1, 1, "interval", "A floor?"]]},
}


def answer(packet):
    return json.loads(json.dumps(RESPONSES[packet["view"]]))


class CrossCheckTests(unittest.TestCase):
    def setUp(self):
        self.src = cross.make_input("base", "head", FILES)
        self.ev = cross.extract(self.src, "author", answer)

    def test_isolation_and_witness(self):
        requests = []
        ev = cross.extract(self.src, "author", lambda r: requests.append(r) or answer(r))
        self.assertEqual([r["view"] for r in requests], [*cross.VIEWS, "align", "cases"])
        for request, name in zip(requests, FILES):
            self.assertEqual(request["data"], [{"path": name, "text": "1 " + FILES[name]}])
        self.assertEqual(requests[-1]["data"], {v: r["data"] for v, r in zip(cross.VIEWS, requests)})
        self.assertEqual(requests[-2]["data"], {v: [[1, f, "interval", "A floor"]]
                                                for v, f in zip(cross.VIEWS, FILES)})
        report = cross.evaluate(self.src, ev, "author")
        self.assertEqual([p["status"] for p in report["pairs"]], ["same", "different", "different"])
        self.assertIn("800 fen", report["pairs"][1]["witness"])
        self.assertEqual(cross.summary(report)["status"], "WARN")

    def test_stale_hostile_and_duplicate(self):
        for key in ("snapshot", "head", "base", "version", "role"):
            with self.assertRaises(ValueError):
                cross.evaluate(self.src, {**self.ev, key: "wrong"}, "author")
        with self.assertRaises(ValueError):
            cross.evaluate(cross.make_input("base", "head", {**FILES, ZH: "变更"}), self.ev, "author")
        with self.assertRaises(ValueError):
            cross._json('{"groups": [], "groups": []}')
        for bad in ([[1, 1, 1], [1, 1, 0]], [[True, 1, 1]], [[0, 0, 1]], [[1, 1, -1]]):
            self.ev["alignment"]["groups"] = [g + ["interval", "A floor?"] for g in bad]
            with self.assertRaises(ValueError):
                cross.evaluate(self.src, self.ev, "author")

    def test_no_silent_repair_of_fabricated_quote(self):
        self.ev["answers"]["zh"]["claims"][0][2] = "九元"
        with self.assertRaises(ValueError):
            cross.evaluate(self.src, self.ev, "author")
        self.ev["alignment"]["groups"] = [[0, 1, 1, "interval", "A floor?"]]
        report = cross.evaluate(self.src, self.ev, "author")
        self.assertEqual(len(report["pairs"]), 1)
        self.assertTrue(any("no matching quote" in item for item in report["pending"]))

    def test_unknown_empty_and_partial(self):
        for files in ({}, {EN: FILES[EN]}):
            src = cross.make_input("b", "h", files, [ZH])
            ev = cross.extract(src, "author", lambda r: {"groups": []} if r["view"] == "align" else answer(r))
            report = cross.evaluate(src, ev, "author")
            self.assertEqual(cross.summary(report)["status"], "WARN")
            self.assertIn("missing: " + ZH, report["pending"])
        self.ev["answers"]["en"]["claims"][0][4] = "day"
        self.ev["alignment"]["groups"] = [[1, 1, 0, "interval", "A floor?"]]
        report = cross.evaluate(self.src, self.ev, "author")
        self.assertEqual(report["pairs"][0]["status"], "unknown")
        self.assertTrue(any("unmatched lean" in item for item in report["pending"]))

    def test_uncovered_document_within_a_nonempty_view(self):
        for text in ("", "untested rule"):
            src = cross.make_input("b", "h", {**FILES, "docs/mapping/extra.md": text})
            ev = cross.extract(src, "author", answer)
            report = cross.evaluate(src, ev, "author")
            self.assertIn("no grounded claims in docs/mapping/extra.md", report["pending"])
            self.assertEqual(len(report["pairs"]), 3)

    def test_quote_lines_follow_git_lf_only(self):
        src = cross.make_input("b", "h", {**FILES, ZH: "标题\u2028八元\n九元\n"})
        self.assertEqual(len(src["documents"]["zh"][0]["lines"]), 2)
        zh = answer({"view": "zh"})
        zh["claims"][0][1] = 2
        self.assertFalse(cross._checked(src, "zh", zh)[0])
        zh["claims"][0][2] = "九元"
        self.assertTrue(cross._checked(src, "zh", zh)[0])

    def test_comparison_does_not_vote(self):
        a = cross.evaluate(self.src, self.ev, "author")
        ev = cross.extract(self.src, "reviewer", answer)
        ev["alignment"]["groups"] = [[1, 1, 0, "interval", "A floor?"]]
        b = cross.evaluate(self.src, ev, "reviewer")
        result = cross.cross_review(b, a)
        self.assertEqual(len(result["by_location"]), 3)
        self.assertEqual(sum(not entry["reviewer"] for entry in result["by_location"]), 2)
        for other in (a, {**b, "head": "stale"}):
            with self.assertRaises(ValueError):
                cross.cross_review(a, other)

    @contextmanager
    def topic_repo(self):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        with tempfile.TemporaryDirectory() as work, patch.dict(os.environ, env, clear=True):
            folder = Path(work).resolve()
            root = folder / "test-repo"
            root.mkdir()

            def git(*args):
                return subprocess.check_output(
                    ["git", "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                     "-c", "commit.gpgsign=false", *args], cwd=root,
                ).decode().strip()

            git("init", "--quiet")
            for path, text in FILES.items():
                target = root / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(text.encode())
            yield folder, root, git

    def test_mapping_paths_and_invalid_replay_in_real_repository(self):
        with self.topic_repo() as (folder, root, git):
            git("add", "--", ZH, EN, MODEL)
            git("commit", "-qm", "base")
            base = git("rev-parse", "HEAD")
            renamed = "docs/en/mapping/新 名.md"
            git("mv", EN, renamed)
            git("commit", "-qm", "translated")
            self.assertEqual(preflight_pr.collect_git_changes(root, base)["mapping"], [EN, renamed])
            for error in (TypeError("bad type"), IndexError("bad index"), KeyError("missing")):
                with patch.object(cross, "replay", side_effect=error):
                    result = preflight_pr.check_semantic_evidence(root, base, folder / "evidence.json")
                    self.assertEqual(result.status, "FAIL")
                    self.assertIn(str(error), result.detail)
            (root / ZH).unlink()
            local = "docs/mapping/新.md"
            (root / local).write_bytes(b"local")
            self.assertEqual(preflight_pr.collect_git_changes(root, base)["mapping"],
                             sorted([EN, renamed, ZH, local]))

    def test_mapping_scope_on_diverged_branches(self):
        with self.topic_repo() as (folder, root, git):
            git("add", "--", ZH, EN)
            git("commit", "-qm", "common mapping")
            initial = git("rev-parse", "HEAD")
            (root / EN).write_bytes(b"upstream only")
            git("commit", "-qam", "main")
            base = git("rev-parse", "HEAD")
            git("checkout", "-q", "--detach", initial)
            git("commit", "--allow-empty", "-qm", "topic")

            def check(shards, committed):
                with patch.object(preflight_pr, "_run_subprocess", return_value=(0, "")):
                    _, results = preflight_pr.run_preflight(root, base, fast=True)
                advisory = next(r for r in results if r.name == "mapping_semantics")
                self.assertIn(f" {shards} shard(s),", advisory.detail)
                docs = cross.snapshot(root, base)["documents"]
                self.assertEqual([len(docs[v]) for v in ("zh", "en")], [committed] * 2)

            check(0, 0)
            (root / EN).write_bytes(b"upstream only")
            check(1, 0)
            git("add", "--", EN)
            check(1, 0)
            git("commit", "-qm", "same edit independently")
            check(1, 1)
            (root / "docs/mapping/本地.md").write_bytes(b"local only")
            check(2, 1)
            git("mv", EN, "docs/en/mapping/other.md")
            check(3, 1)
            (root / "docs/en/mapping/other.md").unlink()
            check(3, 1)

    def test_explicit_adapter_then_offline_peer_and_preflight(self):
        with self.topic_repo() as (folder, root, git):
            git("add", "--", EN)
            git("commit", "-qm", "base translation")
            base = git("rev-parse", "HEAD")
            git("add", "--", ZH, MODEL)
            git("commit", "-qm", "topic")
            adapter = folder / "trusted.py"
            adapter.write_bytes(("import sys, json\nresponses = " + ascii(RESPONSES) +
                                 "\nprint(json.dumps(responses[json.load(sys.stdin)['view']]))\n").encode())
            cmd = [sys.executable, cross.__file__, "--base", base]
            for role in cross.ROLES:
                subprocess.run([*cmd, "--role", role, "--out", str(folder / role),
                                "--adapter", str(adapter)], cwd=root, check=True, capture_output=True)
            author, peer = [folder / r / "evidence.json" for r in cross.ROLES]
            adapter.unlink()
            dest = folder / "both"
            replay = [*cmd, "--role", "reviewer", "--out", str(dest),
                      "--evidence", str(peer), "--peer", str(author)]
            subprocess.run(replay, cwd=root, check=True, capture_output=True)
            self.assertEqual(len(json.loads((dest / "cross-review.json").read_bytes())["by_location"]), 3)
            self.assertEqual(subprocess.run(replay, cwd=root, capture_output=True).returncode, 2)
            check = preflight_pr.check_semantic_evidence
            self.assertEqual(check(root, base, author).status, "WARN")
            self.assertEqual(check(root, base, peer).status, "FAIL")
            (root / EN).unlink()
            self.assertEqual(check(root, base, author).status, "FAIL")
            git("commit", "-qm", "removed", "--", EN)
            self.assertEqual(check(root, base, author).status, "FAIL")


if __name__ == "__main__":
    unittest.main()
