"""Offline replay checks for the copy/paste entry and read-only work brief."""
from pathlib import Path
import re
import sys
import tempfile
import unittest
from unittest.mock import patch
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import contribution_brief as brief


def _gfm_heading_slugs(markdown_text: str) -> set[str]:
    """Compute GitHub-style heading anchor slugs (with duplicate -1/-2 suffixes)."""
    cleaned = re.sub(r"```[\s\S]*?```", "", markdown_text)
    slugs: set[str] = set()
    counts: dict[str, int] = {}
    for line in cleaned.splitlines():
        m = re.match(r"^ {0,3}#{1,6}[ \t]+(.+?)[ \t]*#*[ \t]*$", line)
        if not m:
            continue
        title = re.sub(r"`([^`]*)`", r"\1", m.group(1))
        title = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", title)
        title = title.strip().lower()
        # Keep word chars (Unicode letters/digits), spaces, and hyphens; drop punctuation.
        slug = re.sub(r"[^\w\s-]", "", title)
        slug = re.sub(r"[ \t]+", "-", slug)
        idx = counts.get(slug, 0)
        counts[slug] = idx + 1
        slugs.add(slug if idx == 0 else f"{slug}-{idx}")
    return slugs


_SELF_REPO_BLOB_PREFIX = "https://github.com/lean-cn-law/lean-cn-law/blob/main/"


def _validate_markdown_hygiene_and_links(doc: Path, root: Path) -> list[str]:
    """Return a list of encoding, line-ending, or repo-relative / self-repo link errors."""
    errors: list[str] = []
    raw = doc.read_bytes()
    label = doc.relative_to(root).as_posix()
    if raw.startswith(b"\xef\xbb\xbf"):
        errors.append(f"{label}: unexpected UTF-8 BOM")
    if b"\r" in raw:
        errors.append(f"{label}: unexpected CR byte")
    text = re.sub(r"```[\s\S]*?```", "", raw.decode("utf-8"))

    # Collect inline links ](target "optional title") and reference definitions [id]: target "optional title".
    targets: list[str] = []
    for m in re.finditer(r"\]\(\s*(?:<([^>\n]+)>|([^\s)\n]+))(?:\s+(?:\"[^\"]*\"|'[^']*'|\([^)]*\)))?\s*\)", text):
        targets.append(m.group(1) or m.group(2))
    for m in re.finditer(r"(?m)^ {0,3}\[[^\]]+\]:[ \t]*(?:<([^>\n]+)>|([^\s\n]+))", text):
        targets.append(m.group(1) or m.group(2))

    slug_cache: dict[Path, set[str]] = {}
    for target in targets:
        if target.startswith(_SELF_REPO_BLOB_PREFIX):
            repo_rel = target.removeprefix(_SELF_REPO_BLOB_PREFIX)
            rel_part, has_hash, anchor = repo_rel.partition("#")
            resolved = (root / rel_part).resolve()
        elif target.startswith(("http://", "https://", "mailto:")):
            continue
        else:
            rel_part, has_hash, anchor = target.partition("#")
            resolved = doc.resolve() if not rel_part else (doc.parent / rel_part).resolve()
        if not resolved.exists() or root.resolve() not in (resolved, *resolved.parents):
            errors.append(f"{label}: broken link target {target!r}")
            continue
        if has_hash and anchor and resolved.is_file() and resolved.suffix.lower() == ".md":
            # GitHub line links (#L10 or #L10-L20) are not heading anchors.
            if re.fullmatch(r"L\d+(?:-L\d+)?", anchor):
                continue
            if resolved not in slug_cache:
                slug_cache[resolved] = _gfm_heading_slugs(resolved.read_text(encoding="utf-8"))
            decoded_anchor = unquote(anchor).lower()
            if decoded_anchor not in slug_cache[resolved]:
                errors.append(f"{label}: broken anchor {target!r}")
    return errors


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
        # Validate every repo-relative Markdown link, anchor, and byte hygiene across skills & PR template.
        skill_docs = sorted(skills.rglob("*.md"))
        self.assertGreaterEqual(len(skill_docs), 14)
        checked_docs = [*skill_docs, ROOT / ".github/PULL_REQUEST_TEMPLATE.md"]
        errors = []
        for doc in checked_docs:
            errors.extend(_validate_markdown_hygiene_and_links(doc, ROOT))
        self.assertEqual(errors, [])

    def test_markdown_link_validator_negative_controls(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            target = root / "target.md"
            target.write_text("# Valid Heading\n\nBody.\n", encoding="utf-8", newline="\n")
            good = root / "good.md"
            good.write_text(
                '[ok](target.md#valid-heading "title")\n\n[ref]: target.md "ref title"\n',
                encoding="utf-8",
                newline="\n",
            )
            self.assertEqual(_validate_markdown_hygiene_and_links(good, root), [])

            broken_link = root / "broken_link.md"
            broken_link.write_text("[missing](nope.md)\n", encoding="utf-8", newline="\n")
            self.assertTrue(_validate_markdown_hygiene_and_links(broken_link, root))

            broken_anchor = root / "broken_anchor.md"
            broken_anchor.write_text("[bad](target.md#no-such-heading)\n", encoding="utf-8", newline="\n")
            self.assertTrue(_validate_markdown_hygiene_and_links(broken_anchor, root))

            bare_cr = root / "bare_cr.md"
            bare_cr.write_bytes(b"line1\rline2\n")
            self.assertTrue(_validate_markdown_hygiene_and_links(bare_cr, root))

            bad_blob = root / "bad_blob.md"
            bad_blob.write_text(
                f"[broken blob]({_SELF_REPO_BLOB_PREFIX}missing/file.md)\n",
                encoding="utf-8",
                newline="\n",
            )
            self.assertTrue(_validate_markdown_hygiene_and_links(bad_blob, root))

            good_blob = root / "good_blob.md"
            good_blob.write_text(
                f"[ok blob]({_SELF_REPO_BLOB_PREFIX}target.md#valid-heading)\n",
                encoding="utf-8",
                newline="\n",
            )
            self.assertEqual(_validate_markdown_hygiene_and_links(good_blob, root), [])

    def test_roadmap_uses_open_tasks_only_and_resets_scope(self):
        text = (
            "#### M3.5（v1）\n- [x] **done**\n- [ ] **next** more\n"
            "## Later\n- [ ] another\n"
            "### 第四阶段快速落地与并行论文发表通道\n- [x] **shipped**\n- [ ] **paper** draft\n"
            "### Stage IV Rapid Prototypes\n- [ ] **mcp** repo\n"
            "### Stage IVX Invalid\n- [ ] **skip** wrong heading\n"
            "## Closing\n- [ ] ignored"
        )
        self.assertEqual(
            list(brief.milestones(text)),
            [
                {"milestone": "M3.5", "line": 3, "task": "next"},
                {"milestone": "第四阶段", "line": 8, "task": "paper"},
                {"milestone": "Stage IV", "line": 10, "task": "mcp"},
            ],
        )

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
