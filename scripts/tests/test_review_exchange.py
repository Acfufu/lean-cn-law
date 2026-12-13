"""An external retrieval result can only become an unfinished, unattributed note."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import review_exchange as ex


class ExchangeTests(unittest.TestCase):
    def setUp(self):
        def row(i, **kwargs):
            return dict(id=str(i), key=f"k{i}", dep="示例", title="测试法", edition="v1", **kwargs)
        self.data = dict(edition="v1", groups=[
            [row(1, aliases=["old"]), row(3, status="confirmed"), row(4, claimed=True)],
            [row(2, sides=[{"quote": "a"}, {"quote": "b"}], claimed=True, status="reopened")], [], []])
        self.batch = list(ex.packets(self.data))
        self.results = [dict(id="1", key="k1", assessment="depends", reason="check", sources=["ref v2"]),
                        dict(id="2", key="k2", assessment="unknown", reason="question", sources=[])]

    def prepare(self, answers, batch=None):
        return ex.prepare(self.data, map(json.dumps, self.batch if batch is None else batch),
                          map(json.dumps, answers), "test")

    def test_only_available_canonical_questions(self):
        self.assertEqual([p["id"] for p in self.batch], ["1", "2"])
        self.assertEqual(list(ex.packets(self.data, "old")), self.batch[:1])
        self.assertEqual(list(ex.packets(self.data, "测试法", "pairs")), self.batch[1:])

    def test_reordered_results_do_not_select_or_finish(self):
        notes = self.prepare(reversed(self.results))
        self.assertEqual(notes["version"], "review-2/v1")
        self.assertEqual([r["id"] for r in notes["records"]], ["1", "2"])
        for note in notes["records"]:
            self.assertEqual((note["choice"], note["reason"], note["finished"]), ("", "", False))
            self.assertIn("【AI 待核】test", note["preparation"])
            self.assertIn("review.html#" + note["id"], note["preparation"])
        self.assertIn("ref v2", notes["records"][0]["preparation"])
        self.assertIn("question", notes["records"][1]["preparation"])

    def test_one_markdown_fence_but_no_extra_prose(self):
        lines = ["```json", *map(json.dumps, self.results), "```"]
        self.assertEqual(ex.prepare(self.data, map(json.dumps, self.batch), lines, "test"),
                         self.prepare(self.results))
        for broken in [lines[:-1], lines + ["done"]]:
            with self.assertRaises(ValueError):
                ex.prepare(self.data, map(json.dumps, self.batch), broken, "test")

    def test_reject_partial_or_spoofed_batches(self):
        a, b = self.results
        for answers in [[], [a], [b, b], [a, b, dict(a, id="z")], [dict(a, id="old"), b]]:
            with self.assertRaises(ValueError):
                self.prepare(answers)
        with self.assertRaises(ValueError):
            ex.indexed(['{"id":"A","id":"B"}'], "test")

    def test_reject_changed_questions_and_stale_results(self):
        a, b = self.batch
        for change in [dict(edition="v0"), dict(key="late"), dict(title="other")]:
            with self.assertRaises(ValueError):
                self.prepare(self.results, [dict(a, **change), b])
        for change in [dict(status="adopted"), dict(claimed=True), dict(key="revised")]:
            self.data["groups"][0][0] = dict(id="1", key="k1", dep="示例", title="测试法",
                                             edition="v1", aliases=["old"]) | change
            with self.assertRaises(ValueError):
                self.prepare(self.results)

    def test_validate_evidence_and_block_attribution(self):
        a, b = self.results
        for change in [dict(assessment="conflict"), dict(reason=" "), dict(sources=[]), dict(sources=[1]),
                       dict(reason="😀"*5000), dict(key="wrong"), dict(finished=True), dict(reviewer="person")]:
            with self.assertRaises(ValueError):
                self.prepare([dict(a, **change), b])
        with self.assertRaises(ValueError):
            self.prepare([a, dict(b, assessment="yes", sources=["ref"])])

    def test_cli_round_trip_and_no_output_on_partial_failure(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(ex.build_review, "collect", return_value=self.data):
            q, a, draft = [Path(folder, name) for name in ("q", "a", "draft")]
            with patch.object(sys, "argv", ["cmd", "export", "--offset", "1", "--limit", "1", "-o", str(q)]):
                ex.main()
            args = ["cmd", "import", str(q), str(a), "--tool", "test", "-o", str(draft)]
            with patch.object(sys, "argv", args), patch("sys.stderr"):
                a.write_text(json.dumps(self.results[0]), encoding="utf-8")
                with self.assertRaises(SystemExit):
                    ex.main()
                self.assertFalse(draft.exists())
                a.write_text(json.dumps(self.results[1]), encoding="utf-8-sig")
                ex.main()
                self.assertEqual(json.loads(draft.read_text(encoding="utf-8"))["records"][0]["id"], "2")
                with self.assertRaises(SystemExit):
                    ex.main()
