#!/usr/bin/env python3
"""Deterministic CI guardrails for human-facing readability, anti-jargon hygiene,
progressive disclosure, and CommonMark bold-flanking integrity.

Protects outward-facing site pages, legal-review forms/skills, root entry docs,
and the unified defect ledger against regression into AI-coined internal jargon,
raw JSON witness payloads, stale hardcoded skill counts, or malformed GFM bold.
"""

from __future__ import annotations

import argparse
from contextlib import redirect_stderr, redirect_stdout
import io
import json
import re
import sys
import tempfile
import unicodedata
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))

import build_defect_ledger  # noqa: E402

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
    (
        "中文孤立私聊菜单代号",
        re.compile(r"(?:方案|选项)\s*[A-Da-d1-4](?![0-9A-Za-z])|变体\s*[1-4][A-Da-d]?(?![0-9A-Za-z])"),
    ),
    (
        "私聊会话指示词",
        re.compile(r"刚才|上轮讨论|上一轮聊|本轮对话|按你的要求|按你说的|按你推荐"),
    ),
)

DRAFT_CHAT_DEICTICS = re.compile(
    r"刚才|上轮讨论|上一轮聊|本轮对话|按你的要求|按你说的|按你推荐|你刚刚|前面提到的方案|as discussed above|as we just discussed",
    re.I,
)

# Match a label boundary, not the first character of 一致、一律 or a longer numeral.
_CN_OPTION_NUMBER = (
    r"([一二三四])(?=$|\W|[和与或及](?:方案|选项)"
    r"|为准|即可|改为|采用|保留|对比|比较|是)"
)

ORPHAN_OPTION_FAMILIES: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("方案[A-D]", re.compile(r"方案\s*([A-Da-d])(?![0-9A-Za-z])")),
    ("方案[一至四]", re.compile(r"方案\s*" + _CN_OPTION_NUMBER)),
    ("方案[1-4]", re.compile(r"方案\s*([1-4])(?![0-9A-Za-z])")),
    ("选项[A-D]", re.compile(r"选项\s*([A-Da-d])(?![0-9A-Za-z])")),
    ("选项[一至四]", re.compile(r"选项\s*" + _CN_OPTION_NUMBER)),
    ("选项[1-4]", re.compile(r"选项\s*([1-4])(?![0-9A-Za-z])")),
    ("Option [A-D]", re.compile(r"\bOption\s+([A-D])\b")),
    ("Option [1-4]", re.compile(r"\bOption\s+([1-4])\b")),
    ("变体", re.compile(r"变体\s*([1-4][A-Da-d]?)(?![0-9A-Za-z])")),
)

DECISION_HEADING_ORPHAN_RE = re.compile(
    r"(?:方案|选项)\s*[A-Da-d1-4](?![0-9A-Za-z])|\bOption\s+[A-D1-4]\b"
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


def _iter_non_fenced_lines(text: str) -> list[tuple[int, str]]:
    """Return (1-based lineno, line) pairs outside fenced code blocks."""
    out: list[tuple[int, str]] = []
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
            if not (marker[0] == "`" and "`" in info):
                fence_char = marker[0]
                fence_len = len(marker)
                continue
        out.append((lineno, line))
    return out


def find_draft_readability_issues(text: str) -> list[str]:
    """Cold-reader pre-publish linter for PR titles/bodies, Issues, comments, and docs."""
    issues: list[str] = []
    plain_lines = _iter_non_fenced_lines(text)

    # 1. Orphan option labels (e.g. '方案 A' without contrasting '方案 B' in the same draft)
    for fam_label, rx in ORPHAN_OPTION_FAMILIES:
        hits: list[tuple[int, str, str]] = []
        distinct: set[str] = set()
        for lineno, line in plain_lines:
            masked = CODE_SPAN_RE.sub("", line)
            for m in rx.finditer(masked):
                tok = m.group(1).upper()
                distinct.add(tok)
                hits.append((lineno, m.group(0), line.strip()[:100]))
        if len(distinct) == 1:
            for lineno, matched, snippet in hits:
                issues.append(f"L{lineno} [孤立私聊方案代号 {fam_label}: {matched}] {snippet}")

    # 2. Chat-session deictics, banned internal jargon, and raw JSON witness payloads
    draft_jargon = tuple(
        (label, rx)
        for label, rx in BANNED_PUBLIC_JARGON
        if label not in {"Option A", "中文孤立私聊菜单代号", "私聊会话指示词"}
    )
    for lineno, line in plain_lines:
        masked = CODE_SPAN_RE.sub("", line)
        if DRAFT_CHAT_DEICTICS.search(masked):
            issues.append(f"L{lineno} [私聊会话指示词] {line.strip()[:100]}")
        for label, rx in draft_jargon:
            if rx.search(masked):
                issues.append(f"L{lineno} [内部黑话 {label}] {line.strip()[:100]}")
        if re.search(r'Z3\s*边界见证：\{|\{"[a-z_]+":', line):
            issues.append(f"L{lineno} [原始 JSON 算例] {line.strip()[:100]}")

    # 3. CommonMark bold flanking errors
    for lineno, side, snippet in find_commonmark_bold_flanking_errors(text):
        issues.append(f"L{lineno} [CommonMark 粗体粘连 ({side})] {snippet}")

    return issues


class HumanReadabilityGuardTests(unittest.TestCase):
    def test_defect_ledger_has_zero_raw_json_or_internal_jargon(self) -> None:
        surfaces = [
            ("live build_defect_ledger.build_ledger(ROOT)", build_defect_ledger.build_ledger(ROOT)),
            *(
                (rel, json.loads((ROOT / rel).read_text(encoding="utf-8")))
                for rel in ("results/unified_defects_ledger.json", "site/assets/defects_ledger.json")
            ),
        ]
        for rel, data in surfaces:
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

    def test_decisions_headings_and_clear_writing_contract(self) -> None:
        decisions = (ROOT / "docs/decisions.md").read_text(encoding="utf-8")
        bad_headings = [
            f"docs/decisions.md:{lineno}: {line}"
            for lineno, line in enumerate(decisions.splitlines(), 1)
            if line.startswith("## ") and DECISION_HEADING_ORPHAN_RE.search(line)
        ]
        self.assertEqual(
            bad_headings,
            [],
            "docs/decisions.md headings must be self-contained without orphan option labels:\n"
            + "\n".join(bad_headings),
        )

        clear_skill = (ROOT / ".agents/skills/lean-cn-law-clear-writing/SKILL.md").read_text(encoding="utf-8")
        self.assertIn("私聊语境防火墙", clear_skill)
        self.assertIn("--check-draft", clear_skill)

        pr_tpl = (ROOT / ".github/PULL_REQUEST_TEMPLATE.md").read_text(encoding="utf-8")
        self.assertIn("方案 A / 方案 1", pr_tpl)

        # Standard PR review output template must use self-explanatory Chinese labels,
        # not bare single-letter track codes (S/K/E/W/G) or unexplained English headers.
        pr_protocol = (ROOT / ".agents/skills/lean-cn-law-pr-review/protocol.md").read_text(encoding="utf-8")
        sec1 = pr_protocol.split("## 一、", 1)[1].split("## 二、", 1)[0]
        for expected in (
            "### 独立 PR 审查（`<40位小写十六进制HEAD SHA>`）",
            "**审查范围**：",
            "**高影响基建**：必查",
            "- **意图对齐**：通过",
            "- **全系统对齐**：通过",
            "- **安全底线**：通过",
            "- **工程与自动化**：通过",
            "- **治理与协作**：通过",
            "- **高影响基建**：通过",
            "**流程改进建议**",
        ):
            self.assertIn(expected, sec1, f"Missing Chinese review label {expected!r} in protocol.md Section 1")
        for forbidden in ("**Scope**:", "**High-Impact**:", "**Micro-RSI**", "- **S**:", "- **K**:", "- **E**:", "- **W**:", "- **G**:"):
            self.assertNotIn(forbidden, sec1, f"Cryptic shorthand {forbidden!r} leaked back into protocol.md Section 1")

    def test_draft_numbered_options_and_ordinary_chinese(self) -> None:
        for draft in (
            "改用选项一。", "以方案三为准。", "改用选项一即可。", "采用方案二：合并登记。",
            "选项 a：保留旧入口", "方案 b",
        ):
            with self.subTest(draft=draft):
                self.assertTrue(any("孤立" in issue for issue in find_draft_readability_issues(draft)))
        for draft in (
            "选项一：保留旧入口。\n选项二：合并登记。",
            "方案一与方案二：分别列示两种处理方式。",
            "方案一改为按月，方案二：改为按周。",
            "选项一与选项二对比。",
            "方案 a：保留旧入口。方案 B：合并登记。",
            "各地方案一致，每个选项一行。方案一律公开，选项一共四个。",
            "编号为方案十一、选项二十。", "示例：`选项一`。",
            "```text\n方案一\n```",
        ):
            with self.subTest(draft=draft):
                self.assertEqual(find_draft_readability_issues(draft), [])

    def test_draft_readability_linter_catches_chat_context_leaks(self) -> None:
        # Exact regression sample: leaking private chat labels '方案 A' and '方案 1' into a PR body
        leaky_pr = (
            "## 变更摘要\n"
            "1. **官网页脚（方案 A：全员圆形头像墙）**\n"
            "2. **GitHub README（方案 1：流式头像墙）**\n"
            "按你推荐的来改，刚才讨论的细节已补齐。\n"
        )
        found = find_draft_readability_issues(leaky_pr)
        self.assertTrue(any("方案 A" in item for item in found), found)
        self.assertTrue(any("方案 1" in item for item in found), found)
        self.assertTrue(any("私聊会话指示词" in item for item in found), found)

        # Negative control 1: genuine self-contained side-by-side comparison in the same document
        side_by_side = (
            "## 备选修法对照\n"
            "- 方案 A：解除 12 年年限限制。\n"
            "- 方案 B：统一 36 倍社平总额封顶。\n"
            "See Option 1 and Option 2 below.\n"
        )
        self.assertEqual(find_draft_readability_issues(side_by_side), [])

        # Negative control 2: clean self-contained PR body passes via --check-draft helper
        clean_pr = (
            "## 变更摘要\n"
            "1. **官网全站页脚（通栏圆形头像墙 + 一键展开姓名胶囊）**\n"
            "2. **GitHub 双语 README（流式头像墙 + 原生折叠字母名录）**\n"
        )
        self.assertEqual(find_draft_readability_issues(clean_pr), [])
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "draft.md"
            p.write_text(clean_pr, encoding="utf-8", newline="\n")
            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                self.assertEqual(_cli_check_draft(p), 0)
            p.write_text(leaky_pr, encoding="utf-8", newline="\n")
            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                self.assertEqual(_cli_check_draft(p), 1)


def _cli_check_draft(path: Path) -> int:
    text = path.read_text(encoding="utf-8")
    issues = find_draft_readability_issues(text)
    if issues:
        print(f"Readability / context-leak issues in {path}:", file=sys.stderr)
        for item in issues:
            print(f"  - {item}", file=sys.stderr)
        return 1
    print(f"Draft readability check passed: {path}")
    return 0


if __name__ == "__main__":
    if "--check-draft" in sys.argv:
        parser = argparse.ArgumentParser(description="Pre-publish cold-reader readability check for a Markdown draft.")
        parser.add_argument("--check-draft", type=Path, required=True, help="Path to a PR/Issue/comment Markdown draft.")
        parsed = parser.parse_args()
        raise SystemExit(_cli_check_draft(parsed.check_draft))
    unittest.main()
