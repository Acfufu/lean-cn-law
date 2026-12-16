#!/usr/bin/env python3
"""Deterministic CI guardrails for human-facing readability, anti-jargon hygiene,
progressive disclosure, and CommonMark bold-flanking integrity.

Protects outward-facing site pages, legal-review forms/skills, root entry docs,
and the unified defect ledger against regression into AI-coined internal jargon,
raw JSON witness payloads, stale hardcoded skill counts, or malformed GFM bold.
"""

from __future__ import annotations

import json
import re
import unicodedata
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# Internal AI/engineering shorthand forbidden in public-facing display layers.
# Intentionally does NOT ban informal human phrasing such as "实锤".
BANNED_PUBLIC_JARGON: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("双桶/桶一/桶二/2-Bucket", re.compile(r"双桶|桶一|桶二|2-[Bb]ucket|Bucket\s*[12]")),
    ("语义扫雷/扫雷", re.compile(r"扫雷")),
    ("七通道/7-channel", re.compile(r"七通道|7-[Cc]hannel|seven\s+(?:discovery\s+)?channels")),
    ("Part A/B", re.compile(r"\bPart\s+[AB]\b")),
    ("顺位病理", re.compile(r"顺位病理|priority\s+patholog")),
    ("Owner RSI", re.compile(r"Owner\s+RSI|Priority\s+Owner\s+Decisions")),
    (
        "stale hardcoded 6-skill count",
        re.compile(r"六个官方|官方\s*6\s*[大模]|six\s+official\s+skills|Official\s+6(?:-Module)?\s+Agent", re.I),
    ),
    ("Option A", re.compile(r"\bOption\s+A\b")),
)

BANNED_LEDGER_TEXT: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("raw JSON witness", re.compile(r'Z3\s*边界见证：\{|\{"[a-z_]+":')),
    ("双桶/桶一/桶二/2-Bucket", re.compile(r"双桶|桶一|桶二|2-[Bb]ucket|Bucket\s*[12]")),
    ("扫雷", re.compile(r"扫雷")),
    ("七通道/7-channel", re.compile(r"七通道|7-[Cc]hannel|seven\s+(?:discovery\s+)?channels")),
    ("顺位病理", re.compile(r"顺位病理|priority\s+patholog")),
)

RAW_CODE_ENUMS: tuple[str, ...] = (
    "legislativeDefect",
    "interpretiveGap",
    "constructiveLeave",
    "falsePositive",
)

PUBLIC_AND_ENTRY_SURFACES: tuple[str, ...] = (
    "README.md",
    "README_EN.md",
    "CONTRIBUTING.md",
    "CONTRIBUTING_EN.md",
    "docs/README.md",
    "docs/en/README.md",
    "docs/ROADMAP.md",
    "docs/en/ROADMAP.md",
    "docs/STATUS.md",
    "docs/en/STATUS.md",
    "site/index.html",
    "site/en/index.html",
    "site/defects/index.html",
    "site/en/defects/index.html",
    "site/theorem-map/index.html",
    "site/en/theorem-map/index.html",
    "site/assets/theorem-map/engine-app.js",
    "site/assets/theorem-map/theorem-map.js",
    "site/docs/dashboard.html",
    "site/en/docs/dashboard.html",
    "site/docs/about-lean.html",
    "site/en/docs/about-lean.html",
    "site/docs/contributing.html",
    "site/en/docs/contributing.html",
    "site/docs/roadmap.html",
    "site/en/docs/roadmap.html",
    "site/docs/developer-guide.html",
    "site/en/docs/developer-guide.html",
    "site/docs/maintainer-playbook.html",
    "site/en/docs/maintainer-playbook.html",
    "site/public/index.html",
    "site/en/public/index.html",
    "site/research/index.html",
    "site/en/research/index.html",
    "site/assets/review.js",
    "site/assets/defects.js",
)

MAX_SKILL_ENTRY_LINES = 160


def _is_punct(ch: str) -> bool:
    return unicodedata.category(ch).startswith(("P", "S"))


def _is_word(ch: str) -> bool:
    return not ch.isspace() and not _is_punct(ch)


FENCE_OPEN_RE = re.compile(r"^[ \t]*(?:>[ \t]*)*(`{3,}|~{3,})(.*)$")
CODE_SPAN_RE = re.compile(r"(?<!`)(`+)(?!`)(.+?)(?<!`)\1(?!`)")
BOLD_RE = re.compile(r"(?<!\*)\*\*(?!\*)(?!\s)(.+?)(?<!\s)(?<!\*)\*\*(?!\*)")


def find_commonmark_bold_flanking_errors(text: str) -> list[tuple[int, str, str]]:
    """Detect **...** spans that fail CommonMark 0.31.2 flanking rules (e.g. `）**与`, `为**（...`, or `中文**`foo`**中文`)."""
    errors: list[tuple[int, str, str]] = []
    fence_char: str | None = None
    fence_len = 0
    for lineno, line in enumerate(text.splitlines(), 1):
        if fence_char is not None:
            if re.match(rf"^[ \t]*(?:>[ \t]*)*{re.escape(fence_char)}{{{fence_len},}}[ \t]*$", line):
                fence_char = None
                fence_len = 0
            continue
        fm = FENCE_OPEN_RE.match(line)
        if fm:
            marker, info = fm.group(1), fm.group(2)
            # CommonMark 4.5: backtick fence info strings may not contain backticks (so single-line ```...``` is a code span).
            if not (marker[0] == "`" and "`" in info):
                fence_char = marker[0]
                fence_len = len(marker)
                continue
        # Preserve boundary backticks as punctuation while hiding code-span interiors at identical width.
        masked = CODE_SPAN_RE.sub(lambda m: "`" + "X" * (len(m.group(0)) - 2) + "`", line)
        for m in BOLD_RE.finditer(masked):
            s, e = m.start(), m.end()
            inner = m.group(1)
            prev_c = masked[s - 1] if s > 0 else " "
            next_c = masked[e] if e < len(masked) else " "
            if _is_punct(inner[0]) and _is_word(prev_c):
                errors.append((lineno, "open", line[max(0, s - 8) : min(len(line), e + 8)]))
            if _is_punct(inner[-1]) and _is_word(next_c):
                errors.append((lineno, "close", line[max(0, s - 8) : min(len(line), e + 8)]))
    return errors


class HumanReadabilityGuardTests(unittest.TestCase):
    def test_defect_ledger_has_zero_raw_json_or_internal_jargon(self) -> None:
        for rel in ("results/unified_defects_ledger.json", "site/assets/defects_ledger.json"):
            data = json.loads((ROOT / rel).read_text(encoding="utf-8"))
            buckets = data.get("buckets", {})
            channels = data.get("channels", {})
            items = data.get("items", [])
            self.assertTrue(buckets, f"{rel} has empty buckets metadata")
            self.assertTrue(channels, f"{rel} has empty channels metadata")
            self.assertTrue(items, f"{rel} has empty items list")
            for bucket_id, bucket_meta in buckets.items():
                for key in ("label_zh", "label_en"):
                    val = str(bucket_meta.get(key, ""))
                    for label, rx in BANNED_LEDGER_TEXT:
                        self.assertIsNone(
                            rx.search(val),
                            f"{rel} bucket {bucket_id}.{key} leaked {label}: {val}",
                        )
            for ch_id, ch_meta in channels.items():
                for lang in ("zh", "en"):
                    val = str(ch_meta.get(lang, ""))
                    for label, rx in BANNED_LEDGER_TEXT:
                        self.assertIsNone(
                            rx.search(val),
                            f"{rel} channel {ch_id}.{lang} leaked {label}: {val}",
                        )
            for item in items:
                for field in ("title_zh", "summary_zh", "counterexample_zh"):
                    val = str(item.get(field) or "")
                    for label, rx in BANNED_LEDGER_TEXT:
                        self.assertIsNone(
                            rx.search(val),
                            f"{rel} item {item.get('id')} {field} leaked {label}: {val[:120]}",
                        )

    def test_public_site_and_entry_docs_free_of_internal_jargon(self) -> None:
        violations: list[str] = []
        for rel in PUBLIC_AND_ENTRY_SURFACES:
            path = ROOT / rel
            self.assertTrue(path.is_file(), f"Missing monitored surface: {rel}")
            for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                for label, rx in BANNED_PUBLIC_JARGON:
                    if rx.search(line):
                        violations.append(f"{rel}:{lineno} [{label}] {line.strip()[:100]}")
        self.assertEqual(violations, [], "Internal jargon leaked into public/entry surfaces:\n" + "\n".join(violations))

    def test_legal_review_forms_and_skill_hide_code_jargon(self) -> None:
        # GitHub legal-facing issue templates must not expose raw camelCase enums or internal sprint jargon
        for rel in (".github/ISSUE_TEMPLATE/legal_review.yml", ".github/ISSUE_TEMPLATE/statute_track.yml"):
            text = (ROOT / rel).read_text(encoding="utf-8")
            for enum_tok in RAW_CODE_ENUMS:
                self.assertNotIn(enum_tok, text, f"Raw code enum {enum_tok!r} exposed in {rel}")
            for bad in ("扫雷", "双桶", "桶一", "桶二", "M3.", "Stacked PR"):
                self.assertNotIn(bad, text, f"Internal jargon {bad!r} exposed in {rel}")

        # Section 4 of lean-cn-law-legal-review/SKILL.md defines the lawyer-facing response format
        legal_skill = (ROOT / ".agents/skills/lean-cn-law-legal-review/SKILL.md").read_text(encoding="utf-8")
        self.assertIn("## 四、", legal_skill)
        self.assertIn("## 五、", legal_skill)
        sec4 = legal_skill.split("## 四、", 1)[1].split("## 五、", 1)[0]
        for enum_tok in RAW_CODE_ENUMS:
            self.assertNotIn(enum_tok, sec4, f"Raw code enum {enum_tok!r} exposed in legal-review Section 4")

    def test_skill_index_covers_every_skill_directory_dynamically(self) -> None:
        readme = (ROOT / ".agents/skills/README.md").read_text(encoding="utf-8")
        skill_dirs = sorted(p.parent.name for p in (ROOT / ".agents/skills").glob("*/SKILL.md"))
        self.assertGreaterEqual(len(skill_dirs), 7)
        for name in skill_dirs:
            self.assertIn(f"{name}/SKILL.md", readme, f"Skill {name} missing from .agents/skills/README.md")

    def test_progressive_disclosure_skill_entry_size_budget(self) -> None:
        oversized: list[str] = []
        for skill_md in sorted((ROOT / ".agents/skills").glob("*/SKILL.md")):
            count = len(skill_md.read_text(encoding="utf-8").splitlines())
            if count > MAX_SKILL_ENTRY_LINES:
                oversized.append(f"{skill_md.relative_to(ROOT)} ({count} lines > {MAX_SKILL_ENTRY_LINES})")
        self.assertEqual(
            oversized,
            [],
            "Entry SKILL.md exceeded progressive-disclosure budget; split detailed rules into sub-docs:\n"
            + "\n".join(oversized),
        )

    def test_commonmark_bold_flanking_in_core_docs_and_skills(self) -> None:
        # Self-check the detector on known-bad and known-good CommonMark/GFM samples
        self.assertTrue(find_commonmark_bold_flanking_errors("严守**反隐藏冲突铁律（No-Hiding Rule）**与规则"))
        self.assertTrue(find_commonmark_bold_flanking_errors("支持**（括号开头）**说明"))
        self.assertTrue(find_commonmark_bold_flanking_errors("中文**`foo`**中文"))
        self.assertTrue(find_commonmark_bold_flanking_errors("中文**[foo](https://example.com)**中文"))
        self.assertEqual(find_commonmark_bold_flanking_errors("严守**反隐藏冲突铁律**（No-Hiding Rule）与规则"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("位列 **第 3**（仅次于前两名）"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("中文***重点***中文"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("用`code`**（说明）**"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("**（说明）**`code`用"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("参考``**（说明）**``与`a`"), [])
        self.assertEqual(find_commonmark_bold_flanking_errors("[**foo（bar）**](https://example.com)"), [])
        # Nested 4-backtick fence, tilde fence, and single-line triple-backtick inline code span
        nested_fence = "````markdown\n```\n中文**（示例）**中文\n```\n````\n"
        self.assertEqual(find_commonmark_bold_flanking_errors(nested_fence), [])
        tilde_fence = "~~~text\n中文**（示例）**中文\n~~~\n"
        self.assertEqual(find_commonmark_bold_flanking_errors(tilde_fence), [])
        single_line_triple = "```中文**（示例）**中文```\n后续行中文**（真错误）**中文\n"
        self.assertEqual([e[0] for e in find_commonmark_bold_flanking_errors(single_line_triple)], [2, 2])

        core_docs = [
            ROOT / p
            for p in (
                "README.md",
                "README_EN.md",
                "CONTRIBUTING.md",
                "CONTRIBUTING_EN.md",
                "AGENTS.md",
                "GOVERNANCE.md",
                "docs/README.md",
                "docs/en/README.md",
                "docs/ROADMAP.md",
                "docs/en/ROADMAP.md",
                "docs/STATUS.md",
                "docs/en/STATUS.md",
                "docs/developer-guide.md",
                "docs/en/developer-guide.md",
                "docs/maintainer-playbook.md",
                "docs/en/maintainer-playbook.md",
                "docs/decisions.md",
            )
        ]
        for path in core_docs:
            self.assertTrue(path.is_file(), f"Missing monitored core doc: {path.relative_to(ROOT)}")

        targets = core_docs + sorted((ROOT / ".agents/skills").rglob("*.md")) + sorted((ROOT / "docs/review").glob("*.md"))

        findings: list[str] = []
        for path in targets:
            for lineno, side, snippet in find_commonmark_bold_flanking_errors(path.read_text(encoding="utf-8")):
                findings.append(f"{path.relative_to(ROOT)}:{lineno} ({side}): {snippet}")
        self.assertEqual(
            findings,
            [],
            "CommonMark/GFM bold flanking defects found (move punctuation outside **...**):\n" + "\n".join(findings),
        )


if __name__ == "__main__":
    unittest.main()
