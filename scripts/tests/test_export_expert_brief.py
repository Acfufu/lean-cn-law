"""Exercise expert routing independently of multi-year ledger snapshots."""
from copy import deepcopy
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import export_expert_brief as brief  # noqa: E402


def item(key, topic="gap", **kw):
    return {**dict(id=f"source:{key}", primary_id=key, department="刑法", topic_class=topic,
                   title_zh="待核问题", citation_zh="示例", priority="standard",
                   has_lean_proof=False, lean_files=[], lean_theorems=[]), **kw}


def data(*rows):
    return dict(edition="a" * 40, groups=[list(rows)])


def signal(key, slug):
    return dict(id=f"source:{key}", slug=slug, status="示例", as_of="2026-01-01",
                limits="仅示例", record="https://example.org/")


class ExpertBriefTests(unittest.TestCase):
    def test_only_available_without_writing_dispositions(self):
        ledger = dict(items=[item(k) for k in "abcdef"])
        portal = data(dict(id="a", status="decision"), dict(id="b", claimed=True),
                      dict(id="c", claimed=True, status="reopened"), dict(id="d", status="adopted"),
                      dict(id="e", status="independent"), dict(id="f", status="confirmed"))
        original = deepcopy((ledger, portal))
        result = brief.brief(ledger, portal, {"a": signal("a", "risk")})
        self.assertEqual([r["id"] for r in result["items"]], ["source:c"])
        self.assertEqual((ledger, portal), original)

    def test_reference_not_repeal_and_mismatched_snapshot(self):
        ledger = dict(items=[item("a", "stale_agency_name"), item("b", "stale_or_broken_ref"),
                             item("c", "stale_or_broken_ref"), item("d", department="经济法")])
        portal = data(*(dict(id=k) for k in "abcd"))
        signals = {"a": signal("a", "closed"), "b": signal("b", "false-positive"),
                   "c": dict(signal("c", "false-positive"), id="unrelated:c")}
        result = brief.brief(ledger, portal, signals, "刑法", limit=0)
        self.assertEqual(result["counts"], dict(review=0, model=1, reference=2))
        self.assertEqual([r["id"] for r in result["items"]], ["source:b", "source:a", "source:c"])
        self.assertTrue(all(r["reference_check"] for r in result["items"]))
        self.assertIsNone(result["items"][-1]["practice"])
        self.assertIn("引用待查不表示规范已废止", "\n".join(brief.render(result)))
        filtered = brief.brief(ledger, portal, signals, "刑法", "reference", 1)
        self.assertEqual((filtered["available"], filtered["matched"], len(filtered["items"])), (3, 2, 1))
        self.assertEqual(filtered["items"][0]["id"], "source:a")

    def test_priority_and_stable_tie_break(self):
        items = [item("e"), item("d"), item("c", has_lean_proof=True),
                 item("b", priority="high"), item("a")]
        portal = data(*(dict(id=k) for k in "abcde"))
        for order in (items, list(reversed(items))):
            report = brief.brief(dict(items=order), portal, {"a": signal("a", "risk")})
            self.assertEqual([r["id"] for r in report["items"]], [f"source:{k}" for k in "abcde"])
        for args in (dict(limit=-1), dict(department="unknown")):
            with self.assertRaises(ValueError):
                brief.brief(dict(items=items), portal, {}, **args)
