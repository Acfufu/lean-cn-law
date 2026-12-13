"""Offline replay checks for the copy/paste entry and read-only work brief."""
from pathlib import Path
import re
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import contribution_brief as brief


class EntryTests(unittest.TestCase):
    def test_public_prompts_and_routes_stay_in_sync(self):
        def prompts(path):
            text = (ROOT / path).read_text(encoding="utf-8")
            return [block for block in re.findall(r"\x60{3}text\n(.*?)\n\x60{3}", text, re.S)
                    if "lean-cn-law-start/SKILL.md" in block]

        skills = ROOT / ".agents/skills"
        index = prompts(skills / "README.md")
        self.assertEqual(len(index), 2)
        for suffix, canonical in zip(("", "_EN"), index):
            for name in ("README", "CONTRIBUTING"):
                self.assertEqual(prompts(f"{name}{suffix}.md"), [canonical])
        entry = (skills / "lean-cn-law-start/SKILL.md").read_text(encoding="utf-8")
        for path in skills.glob("lean-cn-law-*/SKILL.md"):
            if path.parent.name != "lean-cn-law-start":
                self.assertIn(f"../{path.parent.name}/SKILL.md", entry)
            for link in re.findall(r"\]\((\.\./[^)#]+)", path.read_text(encoding="utf-8")):
                self.assertTrue((path.parent / link).exists(), (path.name, link))

    def test_roadmap_uses_open_tasks_only_and_resets_scope(self):
        text = "#### M3.5（v1）\n- [x] **done**\n- [ ] **next** more\n## Later\n- [ ] another"
        self.assertEqual(list(brief.milestones(text)), [{"milestone": "M3.5", "line": 3, "task": "next"}])

    def test_reopening_claims_and_merged_evidence(self):
        def row(i, **opts):
            return {"title": f"《示例法》第{i}条", "id": str(i), "dep": "test", **opts}

        rows = [row(1, status="confirmed"), row(2, status="independent"), row(3, status="decision"),
                row(4, claimed=True), row(5, status="adopted"), row(6, claimed=True, status="reopened"),
                row(7, aliases=["old"], other=[{"proof": "shared.lean"}],
                    links=[{"kind": "objection", "source": "issues/1#issuecomment-1"}]), row(8), row(9)]
        groups = [rows, [], [], []]
        batch, = brief.batches(groups, "fixed")
        self.assertEqual(batch["count"], 4)
        self.assertEqual([x["id"] for x in batch["examples"]], ["6", "7", "8"])
        filtered, = brief.batches(groups, "fixed", "old")
        sample, = filtered["examples"]
        self.assertEqual(sample["proof_files"], ["shared.lean"])
        self.assertEqual(sample["history"], ["objection issues/1#issuecomment-1"])
        self.assertEqual(list(brief.batches(groups, "fixed", "missing")), [])

    def test_seed_replays_and_spreads_equivalent_batches(self):
        rows = [{"id": str(i), "title": f"法{i}", "dep": "测试"} for i in range(12)]
        groups = [[], rows, [], []]
        def pick(seed):
            return next(brief.batches(groups, seed))["law"]
        self.assertEqual(pick("abc"), pick("abc"))
        self.assertGreater(len({pick(str(i)) for i in range(8)}), 1)


class QueueTests(unittest.TestCase):
    def test_board_keeps_pending_legal_work_separate_from_pr_state(self):
        def card(number, status, **opts):
            return {"fullDatabaseId": str(number), "updatedAt": "now", "isArchived": False,
                    "content": {"__typename": "DraftIssue", "title": "task"},
                    "track": None, "status": {"name": status}, **opts}
        cards = [card(1, "Legal Review / 待法学复核"), card(2, "In Progress / 进行中"),
                 card(3, "Done / 已完成"), card(4, "Todo / 待认领", isArchived=True)]
        feed = brief.summarize("project", cards)
        self.assertEqual(feed["scanned"], 4)
        self.assertEqual([r["status"] for r in feed["active"]], ["Legal Review / 待法学复核", "In Progress / 进行中"])
        self.assertTrue(feed["active"][0]["card"].endswith("itemId=1"))
        with self.assertRaises(ValueError):
            brief.summarize("project", [card(5, "Todo", content=None)])

    @patch.object(brief, "_gh_request")
    def test_partial_visibility_is_not_an_empty_queue(self, request):
        def page(url, cursor):
            data = {"totalCount": 2, "nodes": [{"url": url}],
                    "pageInfo": {"hasNextPage": bool(cursor), "endCursor": cursor}}
            return {"data": {"repository": {"items": data}}}, {}
        request.side_effect = [page("one", "next"), page("two", None)]
        self.assertEqual(len(brief.fetch_queue("issues", "test")), 2)
        self.assertEqual(request.call_args.args[3]["variables"]["cursor"], "next")
        for pages in ([page("one", None)], [page("one", "next"), page("one", None)],
                      [page("one", "next"), page("two", "next")], [({"errors": ["denied"]}, {})]):
            request.side_effect = pages
            with self.assertRaises(ValueError):
                brief.fetch_queue("issues", "test")
        request.reset_mock()
        self.assertTrue(all(feed.get("unavailable") for feed in brief.community("").values()))
        request.assert_not_called()

    @patch.object(brief, "fetch_queue")
    def test_separate_feeds_and_focused_titles_preserve_context(self, fetch):
        fetch.side_effect = [[], [{"title": "Shift A", "url": "pr1", "isDraft": True},
                                  {"title": "B", "url": "pr2"}],
                             [{"title": "Closed", "url": "d", "closed": True}], OSError()]
        feeds = brief.community("test")
        self.assertTrue(feeds["project"]["unavailable"])
        self.assertEqual(feeds["discussions"]["active"], [])
        data = {"github": feeds, "roadmap": [], "batches": [], "seed": "test", "next": ""}
        text = "\n".join(brief.concise(data, "shift"))
        self.assertIn("2 active / 1 shown", text)
        self.assertIn("Draft PR", text)
        self.assertNotIn("pr2", text)
        self.assertIn("project unavailable", text)
