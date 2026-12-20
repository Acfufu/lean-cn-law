#!/usr/bin/env python3
"""Build synchronized bilingual (ZH / EN) HTML pages for the LEAN-CHINA-LAW online reader portal.

Site architecture (two serialized publication tracks + cross-phase project pages in ZH & EN):
  Chinese (site/):
    - site/index.html                Portal homepage (hand-authored)
    - site/public/phase-1.html       Phase-1 Public Report (hand-authored)
    - site/docs/about-lean.html      Interactive Lean 4 Primer (hand-authored)
    - site/research/phase-1.html     Phase-1 Research Report (auto-composed from docs/*.md)
    - site/research/phase-2.html     Phase-2 Research Report (published archive)
    - site/research/phase-3.html     Phase-3 Research Report (v0.3 increments from docs/*.md)
    - site/docs/{dashboard,roadmap,contributing,audit-log,developer-guide,maintainer-playbook,labor-judicial-interpretations,civil-judicial-interpretations}.html (auto-rendered)
    - site/defects/index.html        Interactive 2-bucket Defect Review Center (auto-rendered + assets/defects_ledger.json)
    - site/theorem-map/index.html    Interactive proof network and 300-statute browser (auto-rendered)
  English (site/en/):
    - site/en/index.html             English Portal homepage (hand-authored)
    - site/en/public/phase-1.html    English Phase-1 Public Report (hand-authored)
    - site/en/docs/about-lean.html   English Interactive Lean 4 Primer (hand-authored)
    - site/en/research/phase-1.html  English Phase-1 Research Report (auto-composed from docs/en/*.md)
    - site/en/research/phase-2.html  English Phase-2 Research Report (published archive)
    - site/en/research/phase-3.html  English Phase-3 Research Report (v0.3 increments from docs/en/*.md)
    - site/en/docs/{dashboard,roadmap,contributing,audit-log,developer-guide,maintainer-playbook,labor-judicial-interpretations,civil-judicial-interpretations}.html (auto-rendered)
    - site/en/defects/index.html     English Interactive 2-bucket Defect Review Center (auto-rendered)
    - site/en/theorem-map/index.html English Interactive proof network and 300-statute browser (auto-rendered)
  Plus legacy compatibility redirects for earlier URLs.
"""

from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import sys
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from generation.site_output import check_site, stage_site, write_if_changed  # noqa: E402
from topic_base import TopicBaseError, read_base_file  # noqa: E402

SITE_DIR = ROOT / "site"
EN_SITE_DIR = SITE_DIR / "en"
GITHUB_BLOB = "https://github.com/lean-cn-law/lean-cn-law/blob/main"
SITE_URL = "https://lean-cn-law.com/"
COMMUNITY_AUTHOR_ZH = "中国法律形式化开源社区（Lean CN Law）"
COMMUNITY_AUTHOR_EN = "Lean CN Law Community"

# Each bilingual article supplies the heading and qualified abstract for both
# the Phase-3 report and its own page. Paths are public citation identifiers.
RESEARCH_TOPICS = {
    "cases/legacy-acceptance-60-days.html": 172,
    "research/legal-rule-mutation-testing.html": 2252,
}

ZH_DOC_SPECS = [
    {
        "src": ROOT / "docs" / "civil-judicial-interpretations.md",
        "out": SITE_DIR / "docs" / "civil-judicial-interpretations.html",
        "nav": "research",
        "lang": "zh",
        "lang_switch_href": "../en/docs/civil-judicial-interpretations.html",
        "page_title": "民法典配套及相关司法解释",
        "description": "二十六件官方司法解释、版本登记与有限的 Lean 核验规则。",
    },
    {
        "src": ROOT / "docs" / "labor-judicial-interpretations.md",
        "out": SITE_DIR / "docs" / "labor-judicial-interpretations.html",
        "nav": "research",
        "lang": "zh",
        "lang_switch_href": "../en/docs/labor-judicial-interpretations.html",
        "page_title": "劳动与人事争议：司法解释增补",
        "description": "六份司法解释的官方原文、版本边界与可核验的适用条件。",
    },
    {
        "src": ROOT / "docs" / "ROADMAP.md",
        "out": SITE_DIR / "docs" / "roadmap.html",
        "nav": "roadmap",
        "lang": "zh",
        "lang_switch_href": "../en/docs/roadmap.html",
        "page_title": "中国法律体系形式化演进路线图",
        "description": "从三部民生法第一期闭环出发，走向《民法典》全编、商刑主干、历次修订全景追溯，直至立法草案事前压力测试与可信法律 AI 规范底座。",
    },
    {
        "src": ROOT / "CONTRIBUTING.md",
        "out": SITE_DIR / "docs" / "contributing.html",
        "nav": "contributing",
        "lang": "zh",
        "lang_switch_href": "../en/docs/contributing.html",
        "page_title": "参与共建与线索提交指南",
        "description": "向 LEAN-CHINA-LAW 提交疑似法条漏洞线索、法学复核意见、提名新法规或借助 AI 助手参与共建的方式。",
    },
    {
        "src": ROOT / "docs" / "audit-log.md",
        "out": SITE_DIR / "docs" / "audit-log.html",
        "nav": "research",
        "lang": "zh",
        "lang_switch_href": "../en/docs/audit-log.html",
        "page_title": "多轮独立复核与收敛记录",
        "description": "围绕法条原文忠实度、Lean 4 形式化与工程严谨性、立法技术规范开展的多轮独立核验与修订归档。",
    },
    {
        "src": ROOT / "docs" / "developer-guide.md",
        "out": SITE_DIR / "docs" / "developer-guide.html",
        "nav": "contributing",
        "lang": "zh",
        "lang_switch_href": "../en/docs/developer-guide.html",
        "page_title": "仓库架构与开发者指南",
        "description": "面向开发与形式化贡献者的目录结构、Lean 4.36.0 环境配置、一键校验流水线与新增中国法律 5 步指南。",
    },
    {
        "src": ROOT / "docs" / "maintainer-playbook.md",
        "out": SITE_DIR / "docs" / "maintainer-playbook.html",
        "nav": "contributing",
        "lang": "zh",
        "lang_switch_href": "../en/docs/maintainer-playbook.html",
        "page_title": "维护者手册",
        "description": "面向仓库维护者与 AI 协作代理的 PR 分流、独立审查与项目决策、Fork CI 核准、合并发版与自动化治理手册。",
    },
]

EN_DOC_SPECS = [
    {
        "src": ROOT / "docs" / "en" / "civil-judicial-interpretations.md",
        "out": EN_SITE_DIR / "docs" / "civil-judicial-interpretations.html",
        "nav": "research",
        "lang": "en",
        "lang_switch_href": "../../docs/civil-judicial-interpretations.html",
        "page_title": "Civil Code and Related Judicial Interpretations",
        "description": "Edition register and bounded Lean checks for twenty-six official judicial interpretations.",
    },
    {
        "src": ROOT / "docs" / "en" / "labor-judicial-interpretations.md",
        "out": EN_SITE_DIR / "docs" / "labor-judicial-interpretations.html",
        "nav": "research",
        "lang": "en",
        "lang_switch_href": "../../docs/labor-judicial-interpretations.html",
        "page_title": "Labor and Public-Institution Disputes: Additional Judicial Interpretations",
        "description": "Official sources, version boundaries and bounded formal rules for six judicial interpretations.",
    },
    {
        "src": ROOT / "docs" / "en" / "ROADMAP.md",
        "out": EN_SITE_DIR / "docs" / "roadmap.html",
        "nav": "roadmap",
        "lang": "en",
        "lang_switch_href": "../../docs/roadmap.html",
        "page_title": "Evolution Roadmap for Formalizing PRC Law",
        "description": "From the Phase-1 pilot across three everyday statutes to the full Civil Code, corporate and criminal pillars, historical amendment tracing, Legislative Pre-Flight Verification, and deterministic Legal AI.",
    },
    {
        "src": ROOT / "CONTRIBUTING_EN.md",
        "out": EN_SITE_DIR / "docs" / "contributing.html",
        "nav": "contributing",
        "lang": "en",
        "lang_switch_href": "../../docs/contributing.html",
        "page_title": "Contributing Guide & Legal Lead Submissions",
        "description": "How legal scholars, practitioners, and interested readers can submit statutory loophole leads, doctrinal reviews, new statute proposals, or contribute with an AI assistant.",
    },
    {
        "src": ROOT / "docs" / "en" / "audit-log.md",
        "out": EN_SITE_DIR / "docs" / "audit-log.html",
        "nav": "research",
        "lang": "en",
        "lang_switch_href": "../../docs/audit-log.html",
        "page_title": "Multi-Round Independent Audit & Convergence Log",
        "description": "Complete record of independent cross-audits across statutory fidelity, Lean 4 formal rigor, and legislative drafting standards.",
    },
    {
        "src": ROOT / "docs" / "en" / "developer-guide.md",
        "out": EN_SITE_DIR / "docs" / "developer-guide.html",
        "nav": "contributing",
        "lang": "en",
        "lang_switch_href": "../../docs/developer-guide.html",
        "page_title": "Repository Architecture & Developer Guide",
        "description": "Directory boundaries, pinned Lean 4.36.0 toolchain, end-to-end verification pipeline, and the 5-step recipe for formalizing new PRC statutes.",
    },
    {
        "src": ROOT / "docs" / "en" / "maintainer-playbook.md",
        "out": EN_SITE_DIR / "docs" / "maintainer-playbook.html",
        "nav": "contributing",
        "lang": "en",
        "lang_switch_href": "../../docs/maintainer-playbook.html",
        "page_title": "Maintainer Playbook",
        "description": "Standard operating playbook for repository maintainers and AI agents covering PR triage, independent review and project decisions, fork CI approval, and automated contributor governance.",
    },
]

REDIRECT_SPECS = [
    (SITE_DIR / "reports" / "phase-1.html", "../public/phase-1.html", "第一期公众报告"),
    (SITE_DIR / "docs" / "findings.html", "../research/phase-1.html#findings", "第一期研究报告：核心发现"),
    (SITE_DIR / "docs" / "amendments.html", "../research/phase-1.html#amendments", "第一期研究报告：修法与司法解释建议草案"),
    (SITE_DIR / "docs" / "legal-mapping.html", "../research/phase-1.html#mapping", "第一期研究报告：法条与形式化声明映射"),
]

BRAND_SVG = """<svg class="brand-emblem" viewBox="0 0 32 32" aria-hidden="true">
  <rect class="em-ink em-pillar-l" x="5.5" y="7" width="2.4" height="18" rx="0.5"/>
  <rect class="em-ink em-pillar-r" x="24.1" y="7" width="2.4" height="18" rx="0.5"/>
  <rect class="em-cobalt em-beam" x="6.5" y="14.8" width="19" height="2.4" rx="0.5"/>
  <rect class="em-cyan em-axis" x="15" y="4" width="2" height="24" rx="0.5"/>
  <polygon class="em-gold em-fulcrum" points="16,12.2 19.8,16 16,19.8 12.2,16"/>
</svg>
<span class="brand-morph" aria-hidden="true"><span class="bm-solid">LEAN<span class="bm-dash">-</span></span><span class="bm-accent">C</span><span class="bm-fold bm-accent">HI</span><span class="bm-accent">N</span><span class="bm-fold bm-accent">A</span><span class="bm-solid"><span class="bm-dash">-</span>LAW</span></span>"""

EPIGRAPH_CREST = """<svg class="epigraph-crest" viewBox="0 0 24 24" aria-hidden="true">
  <path d="M12 2 L14.8 9.2 L22 12 L14.8 14.8 L12 22 L9.2 14.8 L2 12 L9.2 9.2 Z" fill="none" stroke="currentColor" stroke-width="1.4"/>
  <circle cx="12" cy="12" r="2.2" fill="currentColor"/>
</svg>"""


def rewrite_href(href: str, src_path: Path, lang: str, in_research_page: bool = False) -> str:
    if href.startswith(("http://", "https://", "#", "mailto:")):
        return href
    clean = href.split("#")[0]
    frag = "#" + href.split("#", 1)[1] if "#" in href else ""

    if in_research_page:
        research_map = {
            "labor-judicial-interpretations.md": "../docs/labor-judicial-interpretations.html",
            "docs/labor-judicial-interpretations.md": "../docs/labor-judicial-interpretations.html",
            "docs/en/labor-judicial-interpretations.md": "../docs/labor-judicial-interpretations.html",
            "civil-judicial-interpretations.md": "../docs/civil-judicial-interpretations.html",
            "docs/civil-judicial-interpretations.md": "../docs/civil-judicial-interpretations.html",
            "docs/en/civil-judicial-interpretations.md": "../docs/civil-judicial-interpretations.html",
            "amendment-proposals.md": "#amendments",
            "docs/amendment-proposals.md": "#amendments",
            "docs/en/amendment-proposals.md": "#amendments",
            "findings-for-public.md": "#findings",
            "docs/findings-for-public.md": "#findings",
            "docs/en/findings-for-public.md": "#findings",
            "legal-mapping.md": "#mapping",
            "docs/legal-mapping.md": "#mapping",
            "docs/en/legal-mapping.md": "#mapping",
            "rule-pairs.md": "https://github.com/lean-cn-law/lean-cn-law/blob/main/"
                             + ("docs/en/rule-pairs.md" if lang == "en" else "docs/rule-pairs.md"),
            "audit-log.md": "../docs/audit-log.html",
            "docs/audit-log.md": "../docs/audit-log.html",
            "docs/en/audit-log.md": "../docs/audit-log.html",
            "developer-guide.md": "../docs/developer-guide.html",
            "docs/developer-guide.md": "../docs/developer-guide.html",
            "docs/en/developer-guide.md": "../docs/developer-guide.html",
            "maintainer-playbook.md": "../docs/maintainer-playbook.html",
            "docs/maintainer-playbook.md": "../docs/maintainer-playbook.html",
            "docs/en/maintainer-playbook.md": "../docs/maintainer-playbook.html",
            "ROADMAP.md": "../docs/roadmap.html",
            "docs/ROADMAP.md": "../docs/roadmap.html",
            "docs/en/ROADMAP.md": "../docs/roadmap.html",
            "CONTRIBUTING.md": "../docs/contributing.html",
            "CONTRIBUTING_EN.md": "../docs/contributing.html",
        }
        if clean in research_map:
            return research_map[clean] + (frag if not research_map[clean].startswith("#") else "")
    else:
        doc_map = {
            "labor-judicial-interpretations.md": "labor-judicial-interpretations.html",
            "docs/labor-judicial-interpretations.md": "labor-judicial-interpretations.html",
            "docs/en/labor-judicial-interpretations.md": "labor-judicial-interpretations.html",
            "civil-judicial-interpretations.md": "civil-judicial-interpretations.html",
            "docs/civil-judicial-interpretations.md": "civil-judicial-interpretations.html",
            "docs/en/civil-judicial-interpretations.md": "civil-judicial-interpretations.html",
            "amendment-proposals.md": "../research/phase-1.html#amendments",
            "docs/amendment-proposals.md": "../research/phase-1.html#amendments",
            "docs/en/amendment-proposals.md": "../research/phase-1.html#amendments",
            "findings-for-public.md": "../research/phase-1.html#findings",
            "docs/findings-for-public.md": "../research/phase-1.html#findings",
            "docs/en/findings-for-public.md": "../research/phase-1.html#findings",
            "legal-mapping.md": "../research/phase-1.html#mapping",
            "docs/legal-mapping.md": "../research/phase-1.html#mapping",
            "docs/en/legal-mapping.md": "../research/phase-1.html#mapping",
            "audit-log.md": "audit-log.html",
            "docs/audit-log.md": "audit-log.html",
            "docs/en/audit-log.md": "audit-log.html",
            "developer-guide.md": "developer-guide.html",
            "docs/developer-guide.md": "developer-guide.html",
            "docs/en/developer-guide.md": "developer-guide.html",
            "maintainer-playbook.md": "maintainer-playbook.html",
            "docs/maintainer-playbook.md": "maintainer-playbook.html",
            "docs/en/maintainer-playbook.md": "maintainer-playbook.html",
            "ROADMAP.md": "roadmap.html",
            "docs/ROADMAP.md": "roadmap.html",
            "docs/en/ROADMAP.md": "roadmap.html",
            "CONTRIBUTING.md": "contributing.html",
            "CONTRIBUTING_EN.md": "contributing.html",
        }
        if clean in doc_map:
            return doc_map[clean] + (frag if "#" not in doc_map[clean] else "")

    resolved = (src_path.parent / clean).resolve()
    if resolved in {ROOT / "CONTRIBUTING.md", ROOT / "CONTRIBUTING_EN.md"}:
        return ("../docs/contributing.html" if in_research_page else "contributing.html") + frag

    # Resolve paths inside site/ relative to the output page directory
    out_dir = (EN_SITE_DIR if lang == "en" else SITE_DIR) / ("research" if in_research_page else "docs")
    try:
        resolved.relative_to(SITE_DIR)
        rel_out = Path(
            *([".."] * len(out_dir.relative_to(SITE_DIR).parts))
        ) / resolved.relative_to(SITE_DIR)
        return rel_out.as_posix() + frag
    except ValueError:
        pass

    try:
        rel = resolved.relative_to(ROOT).as_posix()
        return f"{GITHUB_BLOB}/{rel}{frag}"
    except ValueError:
        return href


def render_inline(text: str, src_path: Path, lang: str, in_research_page: bool = False) -> str:
    code_tokens: list[str] = []

    def stash_code(m: re.Match[str]) -> str:
        code_tokens.append(f"<code>{html.escape(m.group(1))}</code>")
        return f"\x00CODE{len(code_tokens) - 1}\x00"

    text = re.sub(r"`([^`]+)`", stash_code, text)
    text = text.replace("<br>", "\x00BR\x00").replace("<br/>", "\x00BR\x00")
    text = text.replace("💡 ", "").replace("✅ ", "")
    text = html.escape(text, quote=False)

    link_opens: list[str] = []

    def repl_link(m: re.Match[str]) -> str:
        label = m.group(1)
        href = rewrite_href(m.group(2), src_path, lang=lang, in_research_page=in_research_page)
        ext = ' target="_blank" rel="noopener"' if href.startswith("http") else ""
        link_opens.append(f'<a href="{html.escape(href, quote=True)}"{ext}>')
        return f"\x00AOPEN{len(link_opens) - 1}\x00{label}\x00ACLOSE\x00"

    text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", repl_link, text)
    text = re.sub(r"\*\*((?:(?!\*\*).)+)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"<em>\1</em>", text)
    text = re.sub(r"(?<![A-Za-z0-9_])_([^_\n]+)_(?![A-Za-z0-9_])", r"<em>\1</em>", text)
    for idx, tag in enumerate(link_opens):
        text = text.replace(f"\x00AOPEN{idx}\x00", tag)
    text = text.replace("\x00ACLOSE\x00", "</a>")
    text = text.replace("\x00BR\x00", "<br>")
    for idx, tok in enumerate(code_tokens):
        text = text.replace(f"\x00CODE{idx}\x00", tok)
    return text


def split_table_row(line: str) -> list[str]:
    stripped = line.strip()
    if stripped.startswith("|"):
        stripped = stripped[1:]
    if stripped.endswith("|"):
        stripped = stripped[:-1]
    return [cell.strip() for cell in stripped.split("|")]


def is_table_sep(line: str) -> bool:
    cells = split_table_row(line)
    return bool(cells) and all(re.fullmatch(r":?-{3,}:?", c) for c in cells)


def parse_alignments(sep_line: str) -> list[str]:
    aligns: list[str] = []
    for cell in split_table_row(sep_line):
        if cell.startswith(":") and cell.endswith(":"):
            aligns.append("center")
        elif cell.endswith(":"):
            aligns.append("num")
        else:
            aligns.append("")
    return aligns


def _one_line_prompt(code_lines: list[str]) -> str:
    """Join a prompt block into one line without altering its wording."""
    text = ""
    for part in (line.strip() for line in code_lines if line.strip()):
        if text and text[-1] not in "。！？":
            text += " "
        text += part
    return text


def markdown_to_html(
    md: str,
    src_path: Path,
    lang: str,
    heading_shift: int = 0,
    in_research_page: bool = False,
    id_prefix: str = "sec",
) -> tuple[str, str, list[tuple[str, str]]]:
    lines = md.splitlines()
    i = 0
    h1_title = ""
    toc: list[tuple[str, str]] = []
    out: list[str] = []
    sec_idx = 0
    asset_root = "../../" if lang == "en" else "../"
    copy_next = False

    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if re.fullmatch(r"<!--\s*copy-line-prompt\s*-->", stripped):
            copy_next = True
            i += 1
            continue

        if not stripped or re.fullmatch(r"<!--.*?-->", stripped):
            i += 1
            continue

        if copy_next and not stripped.startswith("```"):
            print(f"build_site: {src_path}: copy-line-prompt marker is not "
                  "immediately followed by a fenced block; copy button skipped",
                  file=sys.stderr)
            copy_next = False

        if re.fullmatch(r"-{3,}", stripped):
            out.append("<hr>")
            i += 1
            continue

        if stripped.startswith("```"):
            i += 1
            code_lines: list[str] = []
            while i < len(lines) and not lines[i].strip().startswith("```"):
                code_lines.append(lines[i])
                i += 1
            if i < len(lines):
                i += 1
            code = html.escape(chr(10).join(code_lines))
            if copy_next:
                copy_next = False
                label = "Copy one-line prompt for an agent" if lang == "en" else "复制一行提示词给 Agent"
                copied = html.escape(_one_line_prompt(code_lines), quote=True)
                out.append(
                    f'<div class="prompt-copy"><pre><code>{code}</code></pre>'
                    '<div class="prompt-copy-bar">'
                    f'<button class="prompt-copy-btn" type="button" data-copy-line="{copied}">{label}</button>'
                    '<span class="prompt-copy-status" role="status" aria-live="polite"></span>'
                    "</div></div>"
                )
            else:
                out.append(f"<pre><code>{code}</code></pre>")
            continue

        hm = re.match(r"^(#{1,4})\s+(.+)$", stripped)
        if hm:
            raw_level = len(hm.group(1))
            raw_title = hm.group(2).strip()
            if raw_level == 1 and not h1_title:
                h1_title = raw_title
                i += 1
                continue
            level = min(4, raw_level + heading_shift)
            rendered = render_inline(raw_title, src_path, lang=lang, in_research_page=in_research_page)
            if level == 2:
                sec_idx += 1
                sec_id = f"{id_prefix}-{sec_idx}"
                plain = html.unescape(re.sub(r"<[^>]+>", "", rendered))
                toc.append((sec_id, plain))
                out.append(f'<h2 id="{sec_id}">{rendered}</h2>')
            else:
                out.append(f"<h{level}>{rendered}</h{level}>")
            i += 1
            continue

        if stripped.startswith(">"):
            bq_lines: list[str] = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                bq_lines.append(lines[i].strip()[1:].lstrip())
                i += 1
            paras: list[str] = []
            buf: list[str] = []
            for bl in bq_lines:
                if not bl:
                    if buf:
                        paras.append(
                            "<br>".join(render_inline(x, src_path, lang, in_research_page) for x in buf)
                        )
                        buf = []
                else:
                    buf.append(bl)
            if buf:
                paras.append("<br>".join(render_inline(x, src_path, lang, in_research_page) for x in buf))
            inner = "".join(f"<p>{p}</p>" for p in paras)
            out.append(f"<blockquote>{inner}</blockquote>")
            continue

        if "|" in stripped and i + 1 < len(lines) and is_table_sep(lines[i + 1]):
            headers = split_table_row(line)
            aligns = parse_alignments(lines[i + 1])
            i += 2
            rows: list[list[str]] = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append(split_table_row(lines[i]))
                i += 1
            thead = "".join(
                f'<th{f" class=\"{aligns[idx]}\"" if idx < len(aligns) and aligns[idx] == "num" else ""}>'
                f"{render_inline(cell, src_path, lang, in_research_page)}</th>"
                for idx, cell in enumerate(headers)
            )
            tbody_rows: list[str] = []
            for row in rows:
                tds = "".join(
                    f'<td{f" class=\"{aligns[idx]}\"" if idx < len(aligns) and aligns[idx] == "num" else ""}>'
                    f"{render_inline(cell, src_path, lang, in_research_page)}</td>"
                    for idx, cell in enumerate(row)
                )
                tbody_rows.append(f"<tr>{tds}</tr>")
            out.append(
                '<div class="table-scroll"><table>'
                f"<thead><tr>{thead}</tr></thead>"
                f'<tbody>{"".join(tbody_rows)}</tbody>'
                "</table></div>"
            )
            continue

        if re.match(r"^(\s*)([-*]|\d+\.)\s+", line):
            list_html, i = parse_list(lines, i, src_path, lang, in_research_page)
            out.append(list_html)
            continue

        img_m = re.fullmatch(r"!\[([^\]]*)\]\(([^)]+)\)", stripped)
        if img_m:
            alt = img_m.group(1)
            raw_src = img_m.group(2).strip()
            resolved = (src_path.parent / raw_src).resolve()
            try:
                rel_site = resolved.relative_to(SITE_DIR).as_posix()
                web_src = asset_root + rel_site
            except ValueError:
                web_src = raw_src
            if web_src.lower().endswith((".jpg", ".jpeg", ".png", ".webp")):
                out.append(
                    '<div class="editorial-plate">'
                    f'<img src="{html.escape(web_src, quote=True)}" alt="{html.escape(alt, quote=True)}" loading="lazy">'
                    "</div>"
                )
            else:
                cap = f'<figcaption class="figure-caption">{html.escape(alt)}</figcaption>' if alt else ""
                out.append(
                    '<figure class="figure-block">'
                    f'<img src="{html.escape(web_src, quote=True)}" alt="{html.escape(alt, quote=True)}">'
                    f"{cap}</figure>"
                )
            i += 1
            continue

        para_lines: list[str] = []
        while i < len(lines):
            cur = lines[i]
            s = cur.strip()
            if (
                not s
                or re.fullmatch(r"<!--.*?-->", s)
                or re.fullmatch(r"-{3,}", s)
                or re.fullmatch(r"!\[([^\]]*)\]\(([^)]+)\)", s)
                or s.startswith(("```", "#", ">"))
                or re.match(r"^(\s*)([-*]|\d+\.)\s+", cur)
                or ("|" in s and i + 1 < len(lines) and is_table_sep(lines[i + 1]))
            ):
                break
            para_lines.append(s)
            i += 1
        joined = "<br>".join(render_inline(x, src_path, lang, in_research_page) for x in para_lines)
        out.append(f"<p>{joined}</p>")

    if copy_next:
        print(f"build_site: {src_path}: copy-line-prompt marker has no fenced block "
              "after it; copy button skipped", file=sys.stderr)

    return h1_title, "\n".join(out), toc


def parse_list(
    lines: list[str], start: int, src_path: Path, lang: str, in_research_page: bool = False
) -> tuple[str, int]:
    first_m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", lines[start])
    assert first_m is not None
    base_indent = len(first_m.group(1))
    ordered = first_m.group(2).endswith(".")
    tag = "ol" if ordered else "ul"
    items: list[str] = []
    i = start

    while i < len(lines):
        line = lines[i]
        if not line.strip():
            break
        m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", line)
        if not m or len(m.group(1)) < base_indent:
            break
        if len(m.group(1)) > base_indent:
            sub_html, i = parse_list(lines, i, src_path, lang, in_research_page)
            if items:
                items[-1] = items[-1][:-5] + sub_html + "</li>"
            continue
        if m.group(2).endswith(".") != ordered:
            break

        item_text = m.group(3).strip()
        if item_text.startswith(("[x] ", "[X] ")):
            item_text = ("Completed: " if lang == "en" else "已完成：") + item_text[4:]
        elif item_text.startswith("[ ] "):
            item_text = ("Planned: " if lang == "en" else "规划中：") + item_text[4:]

        parts = [render_inline(item_text, src_path, lang, in_research_page)]
        i += 1

        while i < len(lines):
            nxt = lines[i]
            if not nxt.strip():
                j = i + 1
                while j < len(lines) and not lines[j].strip():
                    j += 1
                if j < len(lines) and (len(lines[j]) - len(lines[j].lstrip())) > base_indent:
                    i += 1
                    continue
                break
            nxt_indent = len(nxt) - len(nxt.lstrip())
            if nxt_indent <= base_indent:
                break
            if re.match(r"^(\s*)([-*]|\d+\.)\s+", nxt):
                sub_html, i = parse_list(lines, i, src_path, lang, in_research_page)
                parts.append(sub_html)
            elif nxt.strip().startswith(">"):
                q_text = nxt.strip()[1:].lstrip()
                parts.append(
                    f"<blockquote><p>{render_inline(q_text, src_path, lang, in_research_page)}</p></blockquote>"
                )
                i += 1
            else:
                parts.append("<br>" + render_inline(nxt.strip(), src_path, lang, in_research_page))
                i += 1

        items.append("<li>" + "".join(parts) + "</li>")

    return f"<{tag}>" + "".join(items) + f"</{tag}>", i


# The navigation test also checks the hand-authored landing pages.
# Mobile navigation clones the header, preserving keyboard and reading order.
NAVIGATION = (
    ("home", "index.html", "门户", "Portal"),
    ("lean", "docs/about-lean.html", "认识 Lean", "About Lean"),
    ("public", "public/index.html", "公众报告", "Public Reports"),
    ("research", "research/index.html", "研究报告", "Research Reports"),
    ("theorem-map", "theorem-map/index.html", "定理地图", "Theorem Map"),
    ("roadmap", "docs/roadmap.html", "演进路线", "Roadmap"),
    ("dashboard", "docs/dashboard.html", "进度仪表盘", "Dashboard"),
    ("defects", "defects/index.html", "复核中心", "Defects"),
    ("contributing", "docs/contributing.html", "参与共建", "Contribute"),
)


def navigation(lang: str, active: str) -> str:
    links = []
    for key, path, zh, en in NAVIGATION:
        current = ' aria-current="page"' if active == key else ""
        links.append(f'<a href="../{path}"{current}>{en if lang == "en" else zh}</a>')
    return "\n        ".join(links)


def render_shell(
    *,
    lang: str,
    title: str,
    description: str,
    canonical_rel: str,
    nav_active: str,
    lang_switch_href: str,
    h1: str,
    lead_html: str,
    meta_items: list[str],
    toc: list[tuple[str, str]],
    body_html: str,
    author_meta: str | None = None,
    bilingual_path: str | None = None,
) -> str:
    is_en = lang == "en"
    asset_root = "../../" if is_en else "../"
    html_lang = "en" if is_en else "zh-CN"
    author_meta = author_meta or (COMMUNITY_AUTHOR_EN if is_en else COMMUNITY_AUTHOR_ZH)
    alternates = ""
    if bilingual_path:
        alternates = "".join(
            f'\n  <link rel="alternate" hreflang="{code}" href="{SITE_URL}{prefix}{bilingual_path}">'
            for code, prefix in (("zh-CN", ""), ("en", "en/"))
        )

    toc_items = "\n".join(
        f'          <li><a href="#{sec_id}">{html.escape(label)}</a></li>'
        for sec_id, label in toc
    )
    meta_html = (
        '\n        <div class="article-meta-line">'
        + "".join(f"<span>{item}</span>" for item in meta_items)
        + "</div>"
        if meta_items
        else ""
    )

    if is_en:
        lang_btn = f'<a class="lang-switch" href="{html.escape(lang_switch_href, quote=True)}" aria-label="切换中文">中文</a>'
        theme_label = "Pneuma"
        theme_aria = "Toggle reading theme"
        back_label = "← Back to Portal"
        toc_heading = "Contents"
        footer_note = (
            "<p><strong>Contributors</strong>: Co-built equally by the open-source community, with sincere thanks to every contributor.</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="Contributors">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">All contributors →</a>\n'
            "        </div>\n"
            "        <p>Published for legislative research and public discussion; not formal legal advice.</p>"
        )
        epigraph_default = "As water flows, so justice holds its balance."
        epigraph_title = "Cycle epigraph and tribute"
        footer_links = (
            '<a href="../index.html">Portal</a>'
            '<a href="../public/index.html">Public Reports</a>'
            '<a href="../research/index.html">Research Reports</a>'
            '<a href="../docs/dashboard.html">Dashboard</a>'
            '<a href="../defects/index.html">Defect Review</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )
        brand_aria = "Back to LEAN-CHINA-LAW Portal"
    else:
        lang_btn = f'<a class="lang-switch" href="{html.escape(lang_switch_href, quote=True)}" aria-label="Switch to English">EN</a>'
        theme_label = "芒"
        theme_aria = "切换阅读主题"
        back_label = "← 返回门户首页"
        toc_heading = "目录"
        footer_note = (
            "<p><strong>共建贡献者</strong>：本项目由开源社区平等共建，衷心感谢每一位参与者的支持与贡献。</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="共建贡献者">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">全部贡献者 →</a>\n'
            "        </div>\n"
            "        <p>内容用于立法技术研究与公共讨论，不构成个案法律意见。</p>"
        )
        epigraph_default = "水之流转，法之衡平。"
        epigraph_title = "点击切换题记与彩蛋"
        footer_links = (
            '<a href="../index.html">门户首页</a>'
            '<a href="../public/index.html">公众报告</a>'
            '<a href="../research/index.html">研究报告</a>'
            '<a href="../docs/dashboard.html">进度仪表盘</a>'
            '<a href="../defects/index.html">复核中心</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub 仓库</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )
        brand_aria = "返回 LEAN-CHINA-LAW 门户首页"

    return f"""<!DOCTYPE html>
<html lang="{html_lang}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{html.escape(title)} — LEAN-CHINA-LAW</title>
  <meta name="author" content="{html.escape(author_meta, quote=True)}">
  <meta name="description" content="{html.escape(description, quote=True)}">
  <link rel="canonical" href="{SITE_URL}{canonical_rel}">{alternates}
  <link rel="icon" href="{asset_root}assets/favicon.svg" type="image/svg+xml">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600;700&family=Noto+Serif+SC:wght@400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="{asset_root}assets/style.css?v=20261213reader">
</head>
<body>
  <div class="progress-bar" id="progressBar"></div>

  <header class="site-header">
    <div class="header-inner">
      <a class="brand-link" href="../index.html" aria-label="{brand_aria}">
        {BRAND_SVG}
      </a>
      <nav class="header-nav" aria-label="Main navigation">
        {navigation(lang, nav_active)}
        {lang_btn}
        <button class="theme-toggle" id="themeToggle" type="button" aria-label="{theme_aria}">
          <span class="arkhe-dot"></span>
          <span class="arkhe-label">{theme_label}</span>
        </button>
      </nav>
    </div>
  </header>

  <main class="article-shell">
    <aside class="article-toc" aria-label="{toc_heading}">
      <a class="toc-back" href="../index.html">{back_label}</a>
      <div class="toc-heading">{toc_heading}</div>
      <ul class="toc-list">
{toc_items}
      </ul>
    </aside>

    <article class="article-body">
      <header class="article-header">
        <h1>{html.escape(h1)}</h1>
        {lead_html}{meta_html}
      </header>
      {body_html}
    </article>
  </main>

  <footer class="site-footer">
    <div class="footer-inner">
      <div>
        {footer_note}
        <button class="epigraph-trigger" id="epigraphTrigger" data-root="{asset_root}" type="button" title="{epigraph_title}">
          {EPIGRAPH_CREST}
          <span class="epigraph-text">{epigraph_default}</span>
        </button>
      </div>
      <div class="footer-links">
        {footer_links}
      </div>
    </div>
  </footer>

  <script src="{asset_root}assets/app.js?v=20261210a"></script>
</body>
</html>
"""


def strip_leading_blockquotes(md: str) -> str:
    lines = md.splitlines()
    i = 0
    while i < len(lines):
        s = lines[i].strip()
        if not s or s.startswith("# ") or s.startswith(">") or re.fullmatch(r"-{3,}", s):
            i += 1
        else:
            break
    return "\n".join(lines[i:])


def strip_trailing_next_step(md: str) -> str:
    return re.sub(r"\r?\n---\s*\r?\n\*\*(?:下一步阅读|Next Step|Next Reading|Further Reading)\*\*.*$", "", md, flags=re.S)


def split_by_phase(md: str, marker: str = "<!-- phase:v0.2 -->") -> tuple[str, str]:
    """Split a Markdown document into Phase-1 and v0.2-incremental sections at `marker`."""
    if marker not in md:
        return md.strip(), ""
    p1, p2 = md.split(marker, 1)
    p1 = re.sub(r"(?:\r?\n---\s*)+$", "", p1).strip()
    p2 = re.sub(r"^(?:\s*---\r?\n)+", "", p2).strip()
    return p1, p2


def strip_leading_section_number(md: str) -> str:
    """Strip standalone Markdown section numbers (e.g. '四、' or 'IV. ') from top-level '## ' headings for embedded rendering."""
    return re.sub(r"^##\s+(?:[一二三四五六七八九十]+、|[IVX]+\.\s+)", "## ", md, flags=re.M)


def split_findings_two_parts(md: str) -> tuple[str, str]:
    """Split findings-for-public.md at its second top-level '## ' heading."""
    matches = list(re.finditer(r"^## .+$", md, flags=re.M))
    assert len(matches) >= 2, "Expected at least two '##' headings in findings document"
    part1 = md[matches[0].end() : matches[1].start()].strip()
    part2 = md[matches[1].end() :].strip()
    return part1, part2


def render_phase1_research_zh() -> str:
    findings_src = ROOT / "docs" / "findings-for-public.md"
    amendments_src = ROOT / "docs" / "amendment-proposals.md"
    mapping_src = ROOT / "docs" / "legal-mapping.md"

    findings_md, _ = split_by_phase(strip_leading_blockquotes(findings_src.read_text(encoding="utf-8")))
    findings_md = strip_trailing_next_step(findings_md)
    amendments_md, _ = split_by_phase(strip_leading_blockquotes(amendments_src.read_text(encoding="utf-8")))
    mapping_md, _ = split_by_phase(strip_leading_blockquotes(mapping_src.read_text(encoding="utf-8")))

    part1_md, part2_md = split_findings_two_parts(findings_md)
    _, html_skeleton, _ = markdown_to_html(part1_md, findings_src, "zh", heading_shift=1, in_research_page=True, id_prefix="sk")
    _, html_findings, _ = markdown_to_html(part2_md, findings_src, "zh", heading_shift=0, in_research_page=True, id_prefix="fd")
    _, html_amendments, _ = markdown_to_html(amendments_md, amendments_src, "zh", heading_shift=1, in_research_page=True, id_prefix="am")
    _, html_mapping, _ = markdown_to_html(mapping_md, mapping_src, "zh", heading_shift=1, in_research_page=True, id_prefix="mp")
    html_findings = re.sub(r"^\s*<hr>\s*", "", html_findings)

    toc = [
        ("skeleton", "一、语料覆盖与结构静态核验"),
        ("findings", "二、十一项经 Lean 4 证明的核心发现"),
        ("amendments", "三、修法与司法解释建议草案对照表"),
        ("mapping", "四、法条与 Lean 4 形式化声明映射"),
        ("audit", "五、公理审计与四轮独立复核"),
        ("significance", "六、范式意义、规模潜力与长远影响"),
    ]

    body_html = f"""
      <section id="skeleton">
        <h2>一、语料覆盖与结构静态核验</h2>
        {html_skeleton}
      </section>

      <section id="findings">
        <h2>二、十一项经 Lean 4 证明的核心发现与法学甄别</h2>
        {html_findings}
      </section>

      <section id="amendments">
        <h2>三、修法与司法解释建议草案对照表</h2>
        <div class="editorial-note">
          <p><strong>研究草案声明：</strong>以下条文草案均系面向立法与司法研究机关的学术与立法技术建议稿，不具有现行法律效力。对具备明确算术公式或序结构的缺陷，均已在 Lean 4 中完成形式化重写与全称无漏洞补丁证明；对涉及价值权衡与体系衔接的条款，并列呈现不同政策选项及其财政与分配影响。</p>
        </div>
        {html_amendments}
      </section>

      <section id="mapping">
        <h2>四、法条与 Lean 4 形式化声明双向映射</h2>
        {html_mapping}
      </section>

      <section id="audit">
        <h2>五、纯内核公理审计与四轮独立复核</h2>
        <p>
          本研究报告对应的全部 <strong>91 条公开定理</strong>均在纯 <strong>Lean 4.36.0</strong>（无外部数学库依赖）下完成编译与类型检查，17 个形式化源码文件实现零 <code>sorry</code>、零 <code>admit</code>、零自定义 <code>axiom</code>；经 <code>CnLaw/AxiomAudit.lean</code> 全量审计，所有定理的公理依赖严格限定于标准逻辑公理集合 <code>{{propext, Classical.choice, Quot.sound}}</code>。全部 6 份官方语料在校验流水线中执行 SHA-256 指纹核对，所有货币计算采用整数“分”表达，继承份额采用正分母有理数表达，消除浮点舍入误差。
        </p>
        <p>
          发布前，项目围绕法条原文忠实度、形式化与软件工程严谨性、全国人大《立法技术规范》与公共可读性三个独立维度开展了四轮交叉核验与闭环修订，并在多方视角达成一致收敛。完整的修订明细与各轮审查意见见<a href="../docs/audit-log.html">《多轮独立复核与收敛记录》</a>；面向更广泛公众的通俗图文版请参阅<a href="../public/phase-1.html">《第一期公众报告》</a>。
        </p>
      </section>

      <section id="significance">
        <h2>六、范式意义、规模潜力与长远影响</h2>
        <p>
          第一期针对三部民生法领域的 284 条试点，其意义远不止于检出若干具体漏洞，而在于验证了一条可复制、可扩展的<strong>成文法形式化验证新范式</strong>，在立法科学化、司法统一适用与可信法律人工智能三个层面均具有深远潜力：
        </p>
        <ol>
          <li><strong>推动立法技术从“事后司法补救”迈向“事前形式化预检”</strong>：在传统立法流程中，条文阈值耦合、规则盲区或跨法冲突往往要在施行数年、酿成大批争议乃至形成南北裁判口径分裂后，才由最高人民法院司法解释或全国人大修法予以事后修补。本项目验证的“原文解析—算式与序结构建模—定理证明—草案补丁单调性复验”闭环，使立法草案在审议与征求意见阶段即可接受确定性压力测试（Legislative CI/CD），从源头提升立法的精密性与体系一致性。</li>
          <li><strong>面向全中国法律体系的规模化基础设施潜力</strong>：底层内核已按我国《立法法》完整建模规范位阶（<code>NormLevel</code>）、严格遵循《立法技术规范》的“条—款—项”隶属结构，并通过开放纹理标记（<code>OpenTextureTag</code>）清晰划定机器验证与法官自由裁量的宪法性边界；同时双格式解析引擎兼容主流中文法律开源语料与按条拆分的 Git 历史仓。该套基础设施可直接平滑扩展至《民法典》全部 7 编 1,260 条、《公司法》《企业破产法》《社会保险法》与《刑法》总则，并在后续阶段实现跨法典冲突扫描与历史修正案精准溯源（详见<a href="../docs/roadmap.html">演进路线图</a>）。</li>
          <li><strong>构建高可信法律人工智能的确定性规范底座</strong>：大语言模型具备强大的自然语言理解与检索能力，但在精密税率计算、继承顺位递归、多重优先权竞合等零容错任务中存在难以根除的概率性幻觉。将国家现行成文法沉淀为纯内核验证的 Lean 4 形式化底座，可为未来的智能法律咨询、企业合规引擎与智慧法院辅助裁判提供可审计、可证明、零幻觉的确定性推理核，产生广泛的产业与社会溢出效应。</li>
          <li><strong>开源公共产品与国际计算法学影响</strong>：本项目以完全开放的方式同时向立法研究机关、司法实务界、高校法学院及全球计算法学社区开放权威语料校验链、形式化证明代码与双轨报告体系，填补了中国现行法律体系在交互式定理证明器（Lean 4）形式化核验领域的空白，也为法学与计算机科学的深度交叉研究提供了可持续共建的公共基准。</li>
        </ol>
      </section>
    """

    lead_html = (
        '<p class="article-lead">本报告为 LEAN-CHINA-LAW 第一期完整研究成果，面向法学研究者、立法与司法实务工作者及财税人力专业人士。作为构建覆盖中国完整法律体系形式化验证基础设施的奠基性实践，全文基于国家法律法规数据库现行逐字文本（6 部法规与司法解释、284 条、410 款、199 项），系统呈现全量条文结构核验、11 项经 Lean 4.36.0 严格证明的重点发现、逐条修法与司法解释建议草案对照、政策权衡分析、全量法条声明映射，以及成文法事前形式化预检的范式意义与长远前景。</p>'
        '<p class="article-lead">如希望以更直观易懂的方式配合生活算例与插画阅读核心结论，请转至<a href="../public/phase-1.html">第一期公众报告 →</a>。</p>'
    )

    return render_shell(
        lang="zh",
        title="第一期研究报告：三部民生法律及配套规范的形式化验证与立法建议",
        description="LEAN-CHINA-LAW 第一期完整研究报告：覆盖《劳动合同法》《个人所得税法》《民法典》继承编及配套规定共 284 条的结构核验、11 项 Lean 4 定理证明、修法草案对照与法条映射索引。",
        canonical_rel="research/phase-1.html",
        nav_active="research",
        lang_switch_href="../en/research/phase-1.html",
        h1="第一期研究报告：劳动合同法、个人所得税法与民法典继承编的形式化验证与立法建议",
        lead_html=lead_html,
        meta_items=[
            "作者：余荫铠（Yin-Kai Yu）",
            "研究报告系列 第一期（v0.1）",
            "2026年12月",
            "6 部文本 / 284 条 / 90 处互引 / 91 条定理（零 sorry）",
        ],
        toc=toc,
        body_html=body_html,
        author_meta="余荫铠 (Yin-Kai Yu)",
    )


def render_phase1_research_en() -> str:
    findings_src = ROOT / "docs" / "en" / "findings-for-public.md"
    amendments_src = ROOT / "docs" / "en" / "amendment-proposals.md"
    mapping_src = ROOT / "docs" / "en" / "legal-mapping.md"

    findings_md, _ = split_by_phase(strip_leading_blockquotes(findings_src.read_text(encoding="utf-8")))
    findings_md = strip_trailing_next_step(findings_md)
    amendments_md, _ = split_by_phase(strip_leading_blockquotes(amendments_src.read_text(encoding="utf-8")))
    mapping_md, _ = split_by_phase(strip_leading_blockquotes(mapping_src.read_text(encoding="utf-8")))

    part1_md, part2_md = split_findings_two_parts(findings_md)
    _, html_skeleton, _ = markdown_to_html(part1_md, findings_src, "en", heading_shift=1, in_research_page=True, id_prefix="sk")
    _, html_findings, _ = markdown_to_html(part2_md, findings_src, "en", heading_shift=0, in_research_page=True, id_prefix="fd")
    _, html_amendments, _ = markdown_to_html(amendments_md, amendments_src, "en", heading_shift=1, in_research_page=True, id_prefix="am")
    _, html_mapping, _ = markdown_to_html(mapping_md, mapping_src, "en", heading_shift=1, in_research_page=True, id_prefix="mp")
    html_findings = re.sub(r"^\s*<hr>\s*", "", html_findings)

    toc = [
        ("skeleton", "I. Corpus Coverage & Structural Audit"),
        ("findings", "II. Eleven Formally Proved Findings"),
        ("amendments", "III. Legislative Amendment Proposals"),
        ("mapping", "IV. Statute-to-Theorem Mapping Index"),
        ("audit", "V. Kernel Axiom Audit & Independent Reviews"),
        ("significance", "VI. Paradigm Significance & Long-Term Impact"),
    ]

    body_html = f"""
      <section id="skeleton">
        <h2>I. Corpus Coverage &amp; Structural Static Audit</h2>
        {html_skeleton}
      </section>

      <section id="findings">
        <h2>II. Eleven Formally Proved Findings &amp; Legal Taxonomy</h2>
        {html_findings}
      </section>

      <section id="amendments">
        <h2>III. Legislative &amp; Judicial Amendment Proposals</h2>
        <div class="editorial-note">
          <p><strong>Academic Draft Notice:</strong> All proposed statutory and judicial wording below represents scholarly legislative-drafting proposals and carries no binding legal force. Every arithmetic formula or ordering defect is paired with a universally quantified Lean 4 patch proof eliminating the discontinuity or deadlock; where value judgments and fiscal redistribution are involved, competing legislative options are compared side by side.</p>
        </div>
        {html_amendments}
      </section>

      <section id="mapping">
        <h2>IV. Bidirectional Statute-to-Theorem Mapping Index</h2>
        {html_mapping}
      </section>

      <section id="audit">
        <h2>V. Pure Kernel Axiom Audit &amp; Four-Round Independent Reviews</h2>
        <p>
          All <strong>91 public theorems</strong> underlying this report compile cleanly under pure <strong>Lean 4.36.0</strong> with zero external library dependencies, zero <code>sorry</code>, zero <code>admit</code>, and zero custom <code>axiom</code> declarations across all 17 Lean modules. Verified via <code>CnLaw/AxiomAudit.lean</code>, axiom dependencies are strictly bounded to the standard logical axioms <code>{{propext, Classical.choice, Quot.sound}}</code>. Every statutory corpus file is verified against SHA-256 digests prior to every build; all currency arithmetic uses exact integer cents (fen) and all inheritance shares use exact positive-denominator rationals, eliminating floating-point rounding artifacts.
        </p>
        <p>
          Prior to public release, four independent review rounds converged across three perspectives—statutory text fidelity, formal and software engineering rigor, and PRC legislative drafting standards. See the complete <a href="../docs/audit-log.html">Multi-Round Audit &amp; Convergence Log</a>, or read the illustrated <a href="../public/phase-1.html">Phase-1 Public Report</a>.
        </p>
      </section>

      <section id="significance">
        <h2>VI. Paradigm Significance, Scalability &amp; Long-Term Impact</h2>
        <p>
          Beyond uncovering specific statutory cliffs and deadlocks across 284 articles, this Phase-1 pilot establishes a replicable, scalable paradigm for <strong>machine-verified statutory jurisprudence</strong> with far-reaching impact across legislation, judicial coherence, and trustworthy legal AI:
        </p>
        <ol>
          <li><strong>Shifting from Post-Hoc Judicial Patching to Pre-Enactment Formal Verification</strong>: Under traditional workflows, threshold couplings, textual blind spots, and cross-statute ambiguities surface only after years of litigation and regional divergence. Our end-to-end pipeline—verbatim corpus parsing, executable arithmetic and order modeling, theorem proving, and universal patch verification—enables <em>Legislative Pre-Flight Verification</em> (Legislative CI/CD) before bills and regulations take effect.</li>
          <li><strong>Scalable Infrastructure for the Entire PRC Legal System</strong>: The kernel encodes China's statutory hierarchy under the Legislation Law (<code>NormLevel</code>), models exact Article–Paragraph–Item hierarchies, explicitly preserves judicial discretion via <code>OpenTextureTag</code>, and natively supports both single-file and per-article historical Git corpora. The architecture scales seamlessly to all seven books of the Civil Code (1,260 articles), the Company Law, Enterprise Bankruptcy Law, and General Part of the Criminal Law (see the <a href="../docs/roadmap.html">Evolution Roadmap</a>).</li>
          <li><strong>Deterministic Foundation for Zero-Hallucination Legal AI</strong>: Large language models excel at reading facts and retrieving context, yet remain prone to probabilistic errors on zero-tolerance statutory calculations, recursive subrogation trees, and priority competitions. Grounding future legal AI assistants and compliance engines in a pure, kernel-checked Lean 4 statutory layer combines natural-language fluency with mathematically provable reliability.</li>
          <li><strong>Open Public Infrastructure for Computational Law</strong>: Released openly under Apache 2.0 (with public-domain official statutory texts), this repository fills the formal-verification gap for PRC statutory law and offers an auditable international benchmark for lawmakers, courts, legal scholars, and formal-methods researchers alike.</li>
        </ol>
      </section>
    """

    lead_html = (
        '<p class="article-lead">This report presents the complete Phase-1 research output of LEAN-CHINA-LAW for legal scholars, legislative drafters, judges, lawyers, and tax/HR professionals. Built directly on verbatim official texts from China\'s National Laws and Regulations Database (6 texts, 284 articles, 410 paragraphs, 199 items), it brings together structural static auditing, 11 findings proved in Lean 4.36.0, side-by-side legislative amendment proposals with policy trade-offs, full article-to-theorem mapping, and the broader paradigm of pre-enactment formal verification.</p>'
        '<p class="article-lead">For an illustrated, example-driven narrative tailored to general readers, see the <a href="../public/phase-1.html">Phase-1 Public Report →</a>.</p>'
    )

    return render_shell(
        lang="en",
        title="Phase-1 Research Report: Formal Verification and Legislative Proposals for Three Everyday PRC Statutes",
        description="Complete Phase-1 research report of LEAN-CHINA-LAW covering 284 articles across PRC Labor Contract Law, Individual Income Tax Law, and Civil Code Book VI (Succession), with 91 Lean 4 theorems and verified amendment drafts.",
        canonical_rel="en/research/phase-1.html",
        nav_active="research",
        lang_switch_href="../../research/phase-1.html",
        h1="Phase-1 Research Report: Formal Verification and Legislative Proposals for the Labor Contract Law, Individual Income Tax Law, and Civil Code (Succession)",
        lead_html=lead_html,
        meta_items=[
            "Author: Yin-Kai Yu (余荫铠)",
            "Research Reports Series — Phase 1 (v0.1)",
            "December 2026",
            "6 Texts / 284 Articles / 90 Refs / 91 Theorems (0 sorry)",
        ],
        toc=toc,
        body_html=body_html,
        author_meta="Yin-Kai Yu (余荫铠)",
    )


PHASE1_CORPORA = 6
PHASE1_ARTICLES = 284
PHASE1_REFS = 90
PHASE1_THEOREMS = 91


def compute_repo_metrics() -> dict[str, int]:
    """Compute live repository coverage and theorem statistics from single-source files."""
    audit_json = json.loads((ROOT / "reports" / "skeleton_audit.json").read_text(encoding="utf-8"))
    totals = audit_json.get("totals", {})

    total_corpora = int(totals.get("corpora_count", 0))
    total_articles = int(totals.get("articles", 0))
    total_unnumbered = int(totals.get("unnumbered_sections", 0))
    live_refs = int(totals.get("in_scope_resolved_refs", totals.get("resolved_refs", 0)))
    historical_refs = int(totals.get("located_historical_refs", 0))
    external_refs = int(totals.get("external_refs", 0))

    audit_text = (ROOT / "CnLaw" / "AxiomAudit.lean").read_text(encoding="utf-8")
    audited_decls = re.findall(r"^\s*#print\s+axioms\s+(\S+)", audit_text, flags=re.MULTILINE)
    total_theorems = len(audited_decls)
    bankruptcy_semantic = sum(1 for d in audited_decls if d.startswith("CnLaw.Semantics.Bankruptcy."))
    bankruptcy_stems = ("enterprise_bankruptcy_law", "bankruptcy_interp2", "bankruptcy_pending_cases")
    bankruptcy_structure = sum(
        f"CnLaw.Generated.{stem}_{suffix}" in audited_decls
        for stem in bankruptcy_stems for suffix in ("numbering_ok", "increasing_ok")
    )
    labor_semantic = sum(1 for d in audited_decls if d.startswith("CnLaw.Semantics.LaborDispute."))
    civil_semantic = sum(
        1 for d in audited_decls if d.startswith("CnLaw.Semantics.CivilProcedureAndCompensation.")
    )
    voting_semantic = sum(d.startswith("CnLaw.Semantics.OwnersVoting.") for d in audited_decls)
    mortgage_semantic = sum(d.startswith("CnLaw.Semantics.MortgagePriority.") for d in audited_decls)
    deposit_semantic = sum(d.startswith("CnLaw.Semantics.ContractDeposit.") for d in audited_decls)
    company_semantic = sum(1 for d in audited_decls if d.startswith("CnLaw.Semantics.CompanyLaw."))
    criminal_articles = next(c["articles"] for c in audit_json["corpora"] if c["id"] == "criminal_law_general")
    criminal_semantic = sum(d.startswith((
        "CnLaw.Semantics.CriminalLaw.", "CnLaw.Semantics.CriminalSentenceMerge.",
        "CnLaw.Semantics.CriminalCommutationParole.", "CnLaw.Semantics.CriminalApplicability.",
        "CnLaw.Semantics.CriminalPenaltyCombination.",
    )) for d in audited_decls)
    dated_labor_semantic = sum(
        1 for d in audited_decls if d.startswith("CnLaw.Semantics.DatedLaborReference.")
    )
    probation_wage = sum(d.startswith("CnLaw.Semantics.LaborContract.probation_wage_") for d in audited_decls)
    art10_renewal = sum(d.startswith("CnLaw.Semantics.LaborContract.art10_") for d in audited_decls)
    lean_files = len(sorted((ROOT / "CnLaw").rglob("*.lean"))) + 2  # + CnLaw.lean + Main.lean

    return {
        "total_corpora": total_corpora,
        "total_articles": total_articles,
        "total_unnumbered": total_unnumbered,
        "live_refs": live_refs,
        "historical_refs": historical_refs,
        "external_refs": external_refs,
        "v02_corpora": total_corpora - PHASE1_CORPORA,
        "v02_articles": total_articles - PHASE1_ARTICLES,
        "v02_refs": live_refs - PHASE1_REFS,
        "total_theorems": total_theorems,
        "v02_theorems": total_theorems - PHASE1_THEOREMS,
        "bankruptcy_semantic": bankruptcy_semantic,
        "bankruptcy_total": bankruptcy_semantic + bankruptcy_structure,
        "bankruptcy_structure": bankruptcy_structure,
        "labor_semantic": labor_semantic,
        "civil_semantic": civil_semantic,
        "civil_total": civil_semantic + 52,
        "voting_semantic": voting_semantic,
        "mortgage_semantic": mortgage_semantic,
        "deposit_semantic": deposit_semantic,
        "payment_semantic": sum(d.startswith(("CnLaw.Semantics.ContractDebtAllocation.",
                                              "CnLaw.Semantics.ContractPayment.")) for d in audited_decls),
        "company_semantic": company_semantic,
        "company_total": company_semantic + 2,
        "criminal_articles": criminal_articles,
        "criminal_semantic": criminal_semantic,
        "criminal_total": criminal_semantic + 2,
        "dated_labor_semantic": dated_labor_semantic,
        "probation_wage": probation_wage,
        "art10_renewal": art10_renewal,
        "income_tax_v02": sum(1 for d in audited_decls if d.startswith("CnLaw.Semantics.IncomeTax.")) - 16,
        "lean_files": lean_files,
    }


@dataclass(frozen=True)
class ResearchTopic:
    path: str
    issue: int
    src: Path
    title: str
    summary: str
    body: str

    @property
    def anchor(self) -> str:
        return Path(self.path).stem

    @property
    def issue_url(self) -> str:
        return f"https://github.com/lean-cn-law/lean-cn-law/issues/{self.issue}"


def research_topics(lang: str) -> list[ResearchTopic]:
    directory = ROOT / "docs" / ("en" if lang == "en" else "") / "research"
    topics = []
    for path, issue in RESEARCH_TOPICS.items():
        src = directory / Path(path).with_suffix(".md").name
        # The first paragraph also appears verbatim in the search description.
        parts = src.read_text(encoding="utf-8").split("\n\n", 2)
        if len(parts) != 3 or not re.fullmatch(r"# \S.*", parts[0]) or not all(p.strip() for p in parts):
            raise ValueError(f"{src}: expected a title, plain-text abstract and article")
        heading, summary, body = parts
        topics.append(ResearchTopic(path, issue, src, heading[2:], summary, body))
    return topics


def render_topic_page(topic: ResearchTopic, lang: str) -> str:
    zh = lang == "zh"
    _, content, toc = markdown_to_html(topic.body, topic.src, lang=lang)
    back = "第三期研究报告中的摘要" if zh else "Abstract in the Phase-3 report"
    discuss = "在 GitHub 参与讨论" if zh else "Join the discussion on GitHub"
    return render_shell(
        lang=lang, title=topic.title, description=topic.summary,
        canonical_rel=("" if zh else "en/") + topic.path,
        bilingual_path=topic.path, nav_active="research",
        lang_switch_href=("../en/" if zh else "../../") + topic.path,
        h1=topic.title, lead_html=f'<p class="article-lead">{html.escape(topic.summary)}</p>',
        meta_items=[
            f'<a href="../research/phase-3.html#{topic.anchor}">{back}</a>',
            f'<a href="{topic.issue_url}">{discuss}</a>',
        ],
        toc=toc, body_html=f"<section>{content}</section>",
    )


def render_sitemap() -> str:
    # Publish canonical destinations only. Never enumerate local files or redirects.
    paths = {spec["out"].relative_to(SITE_DIR).as_posix() for spec in ZH_DOC_SPECS + EN_DOC_SPECS}
    for prefix in ("", "en/"):
        paths.update(prefix + ("" if key == "home" else path) for key, path, *_ in NAVIGATION)
        paths.update(prefix + path for path in (
            *RESEARCH_TOPICS, "research/phase-3.html", "review.html", "pilot.html",
        ))
    urls = "".join(f"  <url><loc>{SITE_URL}{html.escape(path)}</loc></url>\n" for path in sorted(paths))
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
            f'{urls}</urlset>\n')


def render_phase3_research(lang: str) -> str:
    import sync_registry

    zh = lang == "zh"
    doc_dir = ROOT / "docs" if zh else ROOT / "docs" / "en"
    sections = [
        ("findings", "findings-for-public.md", "研究发现与复核" if zh else "Findings and review"),
        ("amendments", "amendment-proposals.md", "修法建议" if zh else "Amendment proposals"),
        ("mapping", "legal-mapping.md", "法条与证明映射" if zh else "Provisions and proofs"),
    ]
    body = []
    toc = []
    label = "算例与验证实验" if zh else "Worked examples and experiments"
    toc.append(("topics", label))
    body.append(f'<section id="topics"><h2>{label}</h2>')
    discussion = "参与讨论" if zh else "Join the discussion"
    for topic in research_topics(lang):
        body.append(
            f'<h3 id="{topic.anchor}"><a href="../{topic.path}">{html.escape(topic.title)}</a></h3>'
            f'<p>{html.escape(topic.summary)} '
            f'<a href="{topic.issue_url}">{discussion}</a></p>'
        )
    body.append("</section>")
    for anchor, filename, label in sections:
        src = doc_dir / filename
        if filename == "legal-mapping.md":
            raw_md = sync_registry.render_legal_mapping(ROOT, lang=lang)
        else:
            raw_md = src.read_text(encoding="utf-8")
        _, md = split_by_phase(raw_md, "<!-- phase:v0.3 -->")
        if md:
            _, content, _ = markdown_to_html(
                md, src, lang=lang, in_research_page=True,
                heading_shift=1, id_prefix=anchor,
            )
        else:
            content = "<p>本分区暂无条目。</p>" if zh else "<p>No entries in this section yet.</p>"
        body.append(f'<section id="{anchor}"><h2>{label}</h2>{content}</section>')
        toc.append((anchor, label))
    title = "第三期研究报告（进行中）" if zh else "Phase-3 Research Report (In Progress)"
    description = (
        "记录第三阶段的研究发现、法学复核、修法建议和 Lean 证明。"
        if zh else "Findings, legal review, amendment proposals, and Lean proofs from Stage III."
    )
    archive_label = "第二期研究报告（v0.2.0 归档）" if zh else "Phase-2 Research Report (v0.2.0 archive)"
    return render_shell(
        lang=lang,
        title=title,
        description=description,
        canonical_rel="research/phase-3.html" if zh else "en/research/phase-3.html",
        nav_active="research",
        lang_switch_href="../en/research/phase-3.html" if zh else "../../research/phase-3.html",
        h1=title,
        lead_html=f'<p class="article-lead">{description} <a href="phase-2.html">{archive_label}</a></p>',
        meta_items=[],
        toc=toc,
        body_html="\n".join(body),
    )


def render_doc_page(spec: dict) -> str:
    src: Path = spec["src"]
    lang: str = spec["lang"]
    md = src.read_text(encoding="utf-8")
    h1_raw, body_html, toc = markdown_to_html(md, src, lang=lang)
    h1_display = spec["page_title"] or h1_raw
    rel_out = spec["out"].relative_to(SITE_DIR).as_posix()
    return render_shell(
        lang=lang,
        title=h1_display,
        description=spec["description"],
        canonical_rel=rel_out,
        nav_active=spec["nav"],
        lang_switch_href=spec["lang_switch_href"],
        h1=h1_display,
        lead_html=f'<p class="article-lead">{html.escape(spec["description"])}</p>',
        meta_items=[],
        toc=toc,
        body_html=body_html,
    )


def _load_dashboard_data(root: Path = ROOT) -> dict:
    """Gather live single-source metrics for the bilingual Progress Dashboard and Defect Review Center."""
    import sync_registry

    metrics = sync_registry.collect_live_metrics(root)
    ledger = metrics.get("defect_ledger")
    if ledger is None:
        import build_defect_ledger

        ledger = build_defect_ledger.build_ledger(root)
        metrics["defect_ledger"] = ledger
    pub = sync_registry._public_ledger_metrics(metrics)

    theorem_lines: dict[str, int] = {}
    for module in sorted({r["module"] for r in metrics["semantic_coverage"]["records"]}):
        source = root.joinpath(*module.split(".")).with_suffix(".lean").read_text(encoding="utf-8")
        sync_registry.scan_public_theorems_in_source(source, lines=theorem_lines)

    norm_by_dept: dict[str, dict] = {}
    nnorm = metrics.get("national_norms") or {}
    for row in nnorm.get("by_department", []):
        norm_by_dept[str(row.get("department_zh", ""))] = row

    return {
        "metrics": metrics,
        "pub": pub,
        "ledger": ledger,
        "theorem_lines": theorem_lines,
        "norm_by_dept": norm_by_dept,
    }


def dashboard_table(headers, rows, *, numeric=(), caption="", layout=""):
    """Render a semantic table with the same headings beside narrow-screen values.

    Labels are plain text. Cell contents are HTML assembled by the dashboard.
    """
    headings = [html.escape(label) for label in headers]
    parts = [f'<div class="dashboard-table {layout}"><table>']
    if caption:
        parts.append(f"<caption>{html.escape(caption)}</caption>")
    parts.append("<thead><tr>")
    for col, label in enumerate(headings):
        align = ' class="num"' if col in numeric else ""
        parts.append(f'<th scope="col"{align}>{label}</th>')
    parts.append("</tr></thead>\n<tbody>")
    for row in rows:
        if len(row) != len(headers):
            raise ValueError(f"Wrong cell count in dashboard row {row[0]}")
        parts.append(f'<tr><th scope="row">{row[0]}</th>')
        for col, value in enumerate(row[1:], 1):
            align = ' class="num"' if col in numeric else ""
            parts.append(f'<td{align}><span class="cell-label" aria-hidden="true">{headings[col]}</span>'
                         f'<span class="cell-value">{value}</span></td>')
        parts.append("</tr>\n")
    parts.append("</tbody></table></div>")
    return "".join(parts)


def semantic_evidence(coverage: dict, lines: dict[str, int], zh: bool) -> str:
    """Keep the national tally compact, with one expandable source link per law."""
    from urllib.parse import quote

    titles = {row["law_id"]: row["short_title"] for row in coverage["statutes"]}
    examples = {}
    for record in coverage["records"]:
        examples.setdefault(record["law_id"], record)
    summary = "按法律查看代表条文和 Lean 证明" if zh else "Browse one article and Lean proof per law (Chinese short titles)"
    rows = []
    for law, row in sorted(examples.items()):
        name = html.escape(titles[law])
        article = row["article"]
        if article == "body":
            location = "无条号正文" if zh else "unnumbered text"
        elif zh:
            location = "第 " + article.replace("_", " 条之") + ("" if "_" in article else " 条")
        else:
            location = "Art. " + article.replace("_", "-")
        src = quote(row["module"].replace(".", "/"))
        line = lines[row["theorem"]]
        theorem = html.escape(row["theorem"].split(".")[-1])
        rows.append(
            f'<li><span lang="zh">{name}</span> · {location}<br>'
            f'<a href="{GITHUB_BLOB}/{src}.lean#L{line}" target="_blank" rel="noopener">{theorem}</a></li>'
        )
    return f'<details class="evidence-drawer"><summary>{summary}</summary><ul>' + "".join(rows) + "</ul></details>"


def _dismissals(count: int, zh: bool) -> str:
    if not count:
        return ""
    return f"、排除误报 {count} 项" if zh else f", {count} dismissed as false positives"


def render_dashboard_page(lang: str, root: Path = ROOT, *, data: dict | None = None) -> str:
    """Render minimalist book-editorial Progress Dashboard (site/{,en/}docs/dashboard.html)."""
    from urllib.parse import quote as url_quote
    from sync_registry import semantic_detail

    zh = lang == "zh"
    data = data if data is not None else _load_dashboard_data(root)
    m = data["metrics"]
    p = data["pub"]
    ledger = data["ledger"]
    ls = ledger["summary"]
    admr = m.get("admin_regs") or {}
    az3 = (m.get("admin_regs_z3") or {}).get("summary", {})
    ji_st = m.get("ji_static") or {}
    nskel = (m.get("national_skeleton") or {}).get("totals", {})
    nnorm = (m.get("national_norms") or {}).get("totals", {})

    conf_tax = ls.get("confirmed_by_taxonomy", {})
    dismissed = ls.get("resolved_false_positive_total", 0)
    reviewed = ls["confirmed_total"] + dismissed
    raw_ch = ls.get("raw_channel_counts", {})
    dedup_ch = ls.get("channel_dedup_presence", {})
    core_items = [
        item for item in ledger.get("items", [])
        if "core_deep_audit" in item.get("source_channels", [])
    ]
    core_confirmed_items = [item for item in core_items if item.get("review_bucket") == "confirmed"]
    core_conf_total = len(core_confirmed_items) if core_items else int(m.get("confirmed_findings", ls["confirmed_total"]))
    core_conf_tax = Counter(item.get("taxonomy") for item in core_confirmed_items if item.get("taxonomy")) if core_items else conf_tax
    core_dismissed = sum(item["review_bucket"] == "resolved_false_positive" for item in core_items)
    core_reviewed = core_conf_total + core_dismissed
    core_under_review = max(0, raw_ch.get("core_deep_audit", 0) - core_reviewed)
    deep_width = max(0.0, min(100.0, p["deep_nat_pct"]))
    coverage = m["semantic_coverage"]
    evidence = semantic_evidence(coverage, data["theorem_lines"], zh)
    review_width = max(3.0, min(100.0, p["review_pct"]))

    # Build 8-department + Constitution coverage matrix rows
    coverage_rows = []
    review_rows = []
    for d in ledger["by_department"]:
        d_zh = d["department"]
        d_label = d_zh if zh else d["department_en"]
        nrow = data["norm_by_dept"].get(d_zh, {})
        nat_laws = int(nrow.get("statutes", 0))
        nat_arts = int(nrow.get("articles_covered", 0))
        nat_norms = int(nrow.get("norms_compiled", 0))
        deep_nat = coverage["by_department"][d_zh]
        filter_href = f"../defects/index.html?dept={url_quote(d_zh, safe='')}"
        issue_num = d["issue_number"]
        label = html.escape(d_label)
        review_link = f"筛选 {d['total']} 条" if zh else f"Filter {d['total']}"
        links = (
            f'<a href="{filter_href}">{review_link}</a> '
            f'<a href="{html.escape(d["issue_url"], quote=True)}" target="_blank" rel="noopener">#{issue_num}</a>'
        )
        coverage_rows.append((label, f"{nat_laws} / {nat_laws}", f"{nat_arts:,}", f"{nat_norms:,}",
                              deep_nat, nat_laws - deep_nat))
        review_rows.append((label, d["confirmed"] + d.get("resolved_false_positive", 0), d["candidate_to_review"],
                            d["candidate_with_lean_proof"], links))

    total = "全国性法律合计" if zh else "National total"
    coverage_rows.append((total, f"{p['baseline_laws_done']} / {p['baseline_laws_total']}",
                          f"{p['baseline_articles_done']:,}", f"{p['baseline_rules']:,}",
                          coverage["covered"], coverage["uncovered"]))
    review_center = "复核中心" if zh else "Review center"
    review_rows.append((total, reviewed, ls["candidate_to_review_total"],
                        ls["candidate_with_lean_proof"], f'<a href="../defects/index.html">{review_center} →</a>'))
    from sync_registry import normverify_article_detail
    normverify_article_html = ("<p><strong>" +
        ("逐条原文—规则机器核验覆盖率（NormVerify）" if zh else "Article-level verbatim machine check coverage (NormVerify)") + "</strong> · " +
        html.escape(normverify_article_detail(m,"zh" if zh else "en").replace("**","")) + "</p>")
    coverage_table = dashboard_table(
        ("法律部门", "基础覆盖 / 总数", "条文", "规则", "已登记专题的法律", "待登记的法律") if zh else
        ("Field of law", "Baseline / total", "Articles", "Rules", "Laws with topics", "Laws unregistered"),
        coverage_rows, numeric=(1, 2, 3, 4, 5), layout="coverage",
        caption="各部门法律覆盖与深度建模" if zh else "Coverage and modeling by field",
    )
    review_table = dashboard_table(
        ("法律部门", "已复核", "待复核", "待核且附证明", "复核与讨论") if zh else
        ("Field of law", "Reviewed", "Pending", "Pending with proof", "Review and discussion"),
        review_rows, numeric=(1, 2, 3), layout="reviews",
        caption="各部门法学复核进度" if zh else "Legal review by field",
    )
    admin_regs_n = int(admr.get("live_admin_regs_scanned", 0))
    admin_arts_n = int(admr.get("total_articles_scanned", 0))
    admin_faults_n = int(admr.get("total_faults", 0))
    admin_proved_n = int(admr.get("fault_counts_by_basis", {}).get("proved", 0))
    ji_dirs_n = int(ji_st.get("mirror_directories_total", 727))
    ji_live_n = int(ji_st.get("live_jis_scanned", 576))
    az3_regs_n = int(az3.get("distinct_regulations_with_findings", 50))
    az3_thms_n = int(m.get("admin_z3_lean_theorems", 62))

    if zh:
        toc = [
            ("overview", "一、核验进度概览"),
            ("two-layers", "二、我们怎样检查法律？"),
            ("departments", "三、各法律部门的覆盖情况"),
            ("funnel", "四、复核线索从哪里来？"),
            ("kernel-audit", "五、证明用到了哪些公理？"),
        ]
        layers_table = dashboard_table(
            ('层次', '核心目标', '实时核验覆盖规模', '输出形态'),
            [
                (
                    '基础形式化与全网体检',
                    '全国现行法律 100% 广度体检、跨法失效引用扫描、双模型盲审与 Z3 数值求解',
                    f"<strong>{p['baseline_laws_done']} / {p['baseline_laws_total']} 部</strong>全国法律（{p['baseline_articles_done']:,} 条实质条文、{p['baseline_rules']:,} 条原文核验规则、{int(nnorm.get('numeric_penalty_rules', 0)):,} 条数值/罚则目录）+ <strong>{admin_regs_n} 部</strong>国务院行政法规（静态体检 {admin_faults_n} 处 + Z3 求解 {raw_ch.get('admin_regs_z3', 0)} 处）+ <strong>{ji_dirs_n} 件</strong>两高司法解释目录（{ji_live_n} 件现行静态体检 {raw_ch.get('ji_static_audit', 0)} 处）",
                    '独立骨架库、原文核验规范集、静态与 Z3 缺陷清单',
                ),
                (
                    '深度语义建模（Lean 4）',
                    '针对重点法规与司法解释编写无浮点、多解释、恪守法律术语相对性的可执行语义模型与反例/补丁定理',
                    f"<strong>{p['deep_laws']} / {p['deep_total']} 部</strong>全国性法律有专题证明。"
                    f"核心库收录 {m['corpora_count']:,} 份现行语料，解析了 {m['resolved_refs']:,} 处库内法条互引，"
                    f"共有 {m['audited_theorems']:,} 条公开定理通过 Lean 内核验证。",
                    '可执行 Lean 4 语义模块、反例与全称补丁定理、双语映射与公众/研究报告',
                ),
            ], numeric=(), layout="layers",
        )
        channels_table = dashboard_table(
            ('检出通道', '原始检出', '去重后关联数', '说明与证明链接'),
            [
                (
                    '1. 重点法规深度形式化复核',
                    f"{raw_ch.get('core_deep_audit', 0)}",
                    f"{dedup_ch.get('core_deep_audit', 0)}",
                    f"{core_reviewed} 项已复核（立法技术瑕疵 {core_conf_tax.get('legislativeDefect', 0)}、解释空白 {core_conf_tax.get('interpretiveGap', 0)}、有意留白 {core_conf_tax.get('constructiveLeave', 0)}{_dismissals(core_dismissed, zh)}）+ {core_under_review} 项复核纠偏中，全部附纯内核证明",
                ),
                (
                    '2. 300 部法律双模型语义对照排查',
                    f"{raw_ch.get('national_semantic_300', 0)}",
                    f"{dedup_ch.get('national_semantic_300', 0)}",
                    f"关联两批语义证明索引（211 项 + 182 项）：<strong>{ls.get('semantic_300_proved_raw', 0)} 项已附 Lean 4 证明</strong>（高优先 148/148 全覆盖）、{ls.get('semantic_300_doctrinal_only_raw', 0)} 项纯法理待核",
                ),
                (
                    '3. 300 部法律数值与边界自动求解',
                    f"{raw_ch.get('national_z3_300', 0)}",
                    f"{dedup_ch.get('national_z3_300', 0)}",
                    f"使用自动约束求解器（Z3）排查数值与期限边界，关联既有语义证明后 <strong>{ls.get('z3_300_proved_raw', 0)} / {raw_ch.get('national_z3_300', 0)} 全部附 Lean 4 证明</strong>（含 6 项常规大模型排查未发现的独家线索）",
                ),
                (
                    '4. 300 部法律文本与引用核查',
                    f"{raw_ch.get('national_static_300', 0)}",
                    f"{dedup_ch.get('national_static_300', 0)}",
                    '覆盖过时机构名称、已废止旧法引用、标点失衡与跨法定义分歧（24 项确定性 Lean 证成 + 113 项机械检出）',
                ),
                (
                    '5. 专题建模发现的规范冲突',
                    f"{raw_ch.get('deep_semantics_exposed', 0)}",
                    f"{dedup_ch.get('deep_semantics_exposed', 0)}",
                    f"扫描全部正面语义建模模块，过滤守恒律与补丁定理后<strong>新浮出 {ls.get('deep_semantics_exposed_new_unique', 0)} 项独立法定冲突</strong>（含《民法典》动产担保五类顺位冲突情形、《公司法》第 250/253 条罚则倒挂、偶数董事会僵局与《刑法》第 70/71 条并罚上限倒挂），其余自动与既有条目去重合并",
                ),
                (
                    f'6. {admin_regs_n} 部行政法规数值与边界求解',
                    f"{raw_ch.get('admin_regs_z3', 0)}",
                    f"{dedup_ch.get('admin_regs_z3', 0)}",
                    f"横跨 {az3_regs_n} 部现行国务院行政法规，覆盖罚则倒挂、边界真空/重叠与复议/起诉期冲突，<strong>{ls.get('admin_regs_z3_proved_raw', 0)} / {raw_ch.get('admin_regs_z3', 0)} 全部附 Lean 4 证明</strong>（{az3_thms_n} 条定理，<a href=\"{GITHUB_BLOB}/CnLaw/Findings/AdminRegsZ3Discoveries.lean\" target=\"_blank\" rel=\"noopener\">AdminRegsZ3Discoveries ↗</a>）",
                ),
                (
                    f'7. {ji_dirs_n} 件两高司法解释文本与引用核查',
                    f"{raw_ch.get('ji_static_audit', 0)}",
                    f"{dedup_ch.get('ji_static_audit', 0)}",
                    f"覆盖 {ji_live_n} 件现行两高司法解释的跨层级失效款项、已废止上位法引用、标点失衡与机构旧称（<strong>{ls.get('ji_static_proved_raw', 0)} 项 Lean 证成</strong> + {ls.get('ji_static_mechanical_raw', 0)} 项机械旧称，<a href=\"{GITHUB_BLOB}/CnLaw/Generated/JudicialInterpAudit.lean\" target=\"_blank\" rel=\"noopener\">JudicialInterpAudit ↗</a>）",
                ),
                (
                    '跨来源合并去重总计',
                    f"<strong>{ls['raw_total_before_dedup']}</strong>",
                    f"<strong>{ls['total_deduplicated']}</strong>",
                    f"精确去重合并 {ls['deduplicated_merged_count']} 项重复线索 → <strong>已复核 {reviewed} + 待人工复核 {ls['candidate_to_review_total']} = {ls['total_deduplicated']} 项</strong>（总计 <strong>{ls['total_with_lean_proof']} 项</strong>附 Lean 4 数学证明）",
                ),
            ], numeric=(1, 2), layout="channels",
        )
        audit_table = dashboard_table(
            ('验证库', 'Lean 源文件', '公理审计公开定理', '公理依赖红线'),
            [
                (
                    '精证核心库（<code>CnLaw</code>）',
                    f"{m['lean_files']:,}",
                    f"{m['audited_theorems']:,}",
                    '严格限定于标准逻辑公理 <code>&#123;propext, Classical.choice, Quot.sound&#125;</code>',
                ),
                (
                    '300 部全国法律库（<code>CnLawNational</code>）',
                    f"{int(nskel.get('lean_files', 0)) + int(m.get('national_norm_lean_files', 0)):,}",
                    f"{m['national_audited_theorems']:,}",
                    f"骨架 {int(nskel.get('public_theorems', 0)):,} 条 + 原文规范 {m['national_norm_audited_theorems']:,} 条，全部零 <code>sorry</code> 零自定义公理",
                ),
                (
                    '全仓合计',
                    f"<strong>{m['lean_files'] + int(nskel.get('lean_files', 0)) + int(m.get('national_norm_lean_files', 0)):,}</strong>",
                    f"<strong>{m['audited_theorems'] + m['national_audited_theorems']:,}</strong>",
                    f"""<a href="{GITHUB_BLOB}/CnLaw/AxiomAudit.lean" target="_blank" rel="noopener">查看核心公理审计清单 ↗</a> · <a href="{GITHUB_BLOB}/CnLawNational/AxiomAudit.lean" target="_blank" rel="noopener">查看全国库审计清单 ↗</a>""",
                ),
            ], numeric=(1, 2), layout="audit",
        )
        body_html = f"""
      <section id="overview">
        <h2>一、核验进度概览</h2>
        <div class="dashboard-facts">
          <div>
            <div class="dashboard-fact-value is-accent">{p['baseline_laws_done']} / {p['baseline_laws_total']}</div>
            <div class="dashboard-fact-label">全国性法律基础形式化<br>另检查 {admin_regs_n} 部行政法规</div>
          </div>
          <div>
            <div class="dashboard-fact-value is-teal">{p['deep_laws']} / {p['deep_total']}</div>
            <div class="dashboard-fact-label">全国性法律深度语义建模<br>每部法律至少登记一个专题</div>
          </div>
          <div>
            <div class="dashboard-fact-value is-crimson">{reviewed} / {ls['total_deduplicated']}</div>
            <div class="dashboard-fact-label">已复核 / 去重后总数<br>待复核 {ls['candidate_to_review_total']} 项，其中 {ls['candidate_with_lean_proof']} 项附证明</div>
          </div>
          <div>
            <div class="dashboard-fact-value">{m['audited_theorems'] + m['national_audited_theorems']:,}</div>
            <div class="dashboard-fact-label">通过公理审计的定理<br>无跳步占位（0 sorry）· 零外部数学库</div>
          </div>
        </div>
        <details class="reading-stats">
          <summary>查看各项进度的统计口径和明细</summary>
          <div class="progress-ledger">
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">全国 {p['live_laws']} 部法律基础形式化</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill" style="width:100.0%"></span></div>
                <span class="progress-ledger-pct">100%</span>
              </div>
              <p class="progress-ledger-detail">全部 {p['baseline_laws_done']} / {p['baseline_laws_total']} 部现行全国性法律完成基础形式化（{p['baseline_articles_done']:,} 条实质条文、{p['baseline_rules']:,} 条逐字核验规则）以及文本引用、双模型语义与数值边界排查，并完成 {admin_regs_n} 部现行国务院行政法规文本与引用核查基线。</p>
            </div>
          </div>
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">深度语义建模（Lean 4）</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill is-teal" style="width:{deep_width}%"></span></div>
                <span class="progress-ledger-pct">{p['deep_nat_pct']:.1f}%（全国法律）</span>
              </div>
              <p class="progress-ledger-detail">{semantic_detail(p, lang=lang)}</p>
            </div>
          </div>
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">线索与人工复核</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill is-crimson" style="width:{review_width}%"></span></div>
                <span class="progress-ledger-pct">{p['review_pct']:.1f}%</span>
              </div>
              <p class="progress-ledger-detail">跨来源去重后总计 {ls['total_deduplicated']} 项：已复核 {reviewed} 项（立法技术瑕疵 {conf_tax.get('legislativeDefect', 0)}、解释空白 {conf_tax.get('interpretiveGap', 0)}、有意留白 {conf_tax.get('constructiveLeave', 0)}{_dismissals(dismissed, zh)}）；机器筛出待人工复核 {ls['candidate_to_review_total']} 项，其中 {ls['candidate_with_lean_proof']} 项已附 Lean 4 数学证明。</p>
            </div>
          </div>
          </div>
        </details>
      </section>

      <section id="two-layers">
        <h2>二、我们怎样检查法律？</h2>
        <p>
          基础形式化检查法律的条文结构、引用和规则。深度语义建模进一步验证具体问题，例如加班时长怎样计算、表决达到什么条件才能通过。进度条表示已有专题证明的法律占比，不能据此推算已完成建模的条文比例。
        </p>
        {layers_table}
        {evidence}
      </section>

      <section id="departments">
        <h2>三、各法律部门的覆盖情况</h2>
        <p>
          下表按<a href="{GITHUB_BLOB}/reports/national_300_skeleton_index.json" target="_blank" rel="noopener">全国法律目录</a>分部门统计。选题时请先查看已有模型和进行中的工作。有些标为“待登记”的法律可能已有证明，欢迎补充登记。
        </p>
        {normverify_article_html}
        {coverage_table}
        {review_table}
        <p><strong>国务院行政法规</strong>　已检查 {admin_regs_n} / {admin_regs_n} 部，共 {admin_arts_n:,} 条，其中 {m['distinct_admin_reg_count']} 部收录在精证语料库。文本与引用核查发现 {admin_faults_n} 处线索，其中 {admin_proved_n} 项已附证明。<a href="{GITHUB_BLOB}/results/admin_regs/summary.json" target="_blank" rel="noopener">查看行政法规核查统计 ↗</a></p>
      </section>

      <section id="funnel">
        <h2>四、复核线索从哪里来？</h2>
        <p>同一个问题可能由多种检查方法发现。我们把重复线索合并，每条只计一次。<strong>待复核</strong>表示机器发现了值得核对的情形。<strong>已复核</strong>表示有人核对了条文和模型，结果可能是立法技术瑕疵、解释空白或有意留白。</p>
        <p>统计还包括在编写规则模型时发现的问题。每次更新都会检查 <code>CnLaw/Semantics/**/*.lean</code>，把罚则倒挂、表决死锁等线索计入复核进度。</p>
        {channels_table}
        <div class="editorial-note">
          <p>想参与复核？打开<a href="../defects/index.html?bucket=candidate_to_review">待复核列表</a>，选择熟悉的法律领域，对照条文和相关解释，点击「核对这条线索」分享判断。无需编程。</p>
        </div>
      </section>

      <section id="kernel-audit">
        <h2>五、证明用到了哪些公理？</h2>
        <p>
          仓库全部形式化证明严格运行于锁定的纯 <strong>Lean 4.36.0</strong> 环境，不引入 Mathlib 等庞大外部数学库，杜绝 <code>sorry</code>、<code>admit</code>、<code>native_decide</code>、自定义 <code>axiom</code> 及模块顶层放宽递归上限。每次合并均经原生定理清单对账与全量公理依赖审计。
        </p>
        {audit_table}
      </section>
        """
        return render_shell(
            lang="zh",
            title="详细进度仪表盘",
            description="按法律领域查看条文检查、专题证明、人工复核和 Lean 公理审计进度。",
            canonical_rel="docs/dashboard.html",
            nav_active="dashboard",
            lang_switch_href="../en/docs/dashboard.html",
            h1="详细进度仪表盘",
            lead_html='<p class="article-lead">先看哪些法律已经检查过，再按法律领域查找证明和待复核的问题。这里的数字来自项目的自动核验记录。</p>',
            meta_items=[],
            toc=toc,
            body_html=body_html,
        )

    toc_en = [
        ("overview", "1. Verification progress"),
        ("two-layers", "2. How do we check laws?"),
        ("departments", "3. Coverage by field of law"),
        ("funnel", "4. Where do the questions come from?"),
        ("kernel-audit", "5. Which axioms do the proofs use?"),
    ]
    layers_table = dashboard_table(
        ('Layer', 'Purpose', 'Live Verified Scale', 'Deliverables'),
        [
            (
                'Baseline Formalization &amp; Sweeps',
                '100% nationwide breadth, stale citation detection, dual-LLM blind screening, and Z3 boundary solving',
                f"<strong>{p['baseline_laws_done']} / {p['baseline_laws_total']}</strong> national laws ({p['baseline_articles_done']:,} substantive articles, {p['baseline_rules']:,} verbatim-verified rules, {int(nnorm.get('numeric_penalty_rules', 0)):,} numeric rules) + <strong>{admin_regs_n}</strong> State Council admin regulations ({admin_faults_n} static leads + {raw_ch.get('admin_regs_z3', 0)} Z3 findings) + <strong>{ji_dirs_n}</strong> SPC/SPP JI directories ({ji_live_n} active, {raw_ch.get('ji_static_audit', 0)} static findings)",
                'Skeleton proof library, verbatim rule IR, static &amp; Z3 defect queues',
            ),
            (
                'Topic-level Semantic Modeling',
                'Exact integer/rational executable models, competing doctrinal readings, No-Hiding conflict proofs, and amendment patches',
                f"<strong>{p['deep_laws']} / {p['deep_total']}</strong> national laws have a registered topic. "
                f"The core library has {m['corpora_count']:,} current corpus entries, {m['resolved_refs']:,} resolved internal article references "
                f"and {m['audited_theorems']:,} public theorems checked by the Lean kernel.",
                'Executable Lean 4 semantic modules, counterexample &amp; patch proofs, bilingual mappings &amp; reports',
            ),
        ], numeric=(), layout="layers",
    )
    channels_table = dashboard_table(
        ('Discovery Channel', 'Raw Findings', 'Deduplicated Links', 'Coverage & Proof Linkage'),
        [
            (
                '1. Core Statute Deep Audit',
                f"{raw_ch.get('core_deep_audit', 0)}",
                f"{dedup_ch.get('core_deep_audit', 0)}",
                f"{core_reviewed} reviewed ({core_conf_tax.get('legislativeDefect', 0)} drafting defects, {core_conf_tax.get('interpretiveGap', 0)} interpretive gaps, {core_conf_tax.get('constructiveLeave', 0)} deliberate policy choices{_dismissals(core_dismissed, zh)}) + {core_under_review} under recalibration; all Lean-proved",
            ),
            (
                '2. 300-Law Dual-LLM Semantic Screening',
                f"{raw_ch.get('national_semantic_300', 0)}",
                f"{dedup_ch.get('national_semantic_300', 0)}",
                f"Joined with both semantic proof batches (211 + 182): <strong>{ls.get('semantic_300_proved_raw', 0)} Lean-4-proved</strong> (148/148 high-priority covered), {ls.get('semantic_300_doctrinal_only_raw', 0)} doctrinal-review-only",
            ),
            (
                '3. 300-Law Numeric &amp; Boundary Solver (Z3)',
                f"{raw_ch.get('national_z3_300', 0)}",
                f"{dedup_ch.get('national_z3_300', 0)}",
                f"<strong>{ls.get('z3_300_proved_raw', 0)} / {raw_ch.get('national_z3_300', 0)} Lean-4-proved</strong> when joined with semantic proof indices (including 6 solver-exclusive findings missed by LLM screening)",
            ),
            (
                '4. 300-Law Text &amp; Reference Check',
                f"{raw_ch.get('national_static_300', 0)}",
                f"{dedup_ch.get('national_static_300', 0)}",
                'Outdated agency names, citations to repealed statutes, punctuation mismatches, and cross-statute definition divergences (24 proved + 113 mechanical)',
            ),
            (
                '5. Conflicts Surfaced During Modeling',
                f"{raw_ch.get('deep_semantics_exposed', 0)}",
                f"{dedup_ch.get('deep_semantics_exposed', 0)}",
                f"Scans all positive semantic modules while filtering conservation/patch proofs, surfacing <strong>{ls.get('deep_semantics_exposed_new_unique', 0)} newly exposed unique statutory conflicts</strong> (five Civil Code movable-security priority conflicts, Company Law Arts. 250/253 inversions &amp; board deadlock, Criminal Law Arts. 70/71 merge inversion)",
            ),
            (
                f'6. {admin_regs_n} Admin Regs Numeric Solver (Z3)',
                f"{raw_ch.get('admin_regs_z3', 0)}",
                f"{dedup_ch.get('admin_regs_z3', 0)}",
                f"Across {az3_regs_n} active State Council regulations (penalty inversions, boundary gaps/overlaps, reconsideration/litigation deadline clashes): <strong>{ls.get('admin_regs_z3_proved_raw', 0)} / {raw_ch.get('admin_regs_z3', 0)} Lean-4-proved</strong> ({az3_thms_n} theorems, <a href=\"{GITHUB_BLOB}/CnLaw/Findings/AdminRegsZ3Discoveries.lean\" target=\"_blank\" rel=\"noopener\">AdminRegsZ3Discoveries ↗</a>)",
            ),
            (
                f'7. {ji_dirs_n} Judicial Interpretations Reference Check',
                f"{raw_ch.get('ji_static_audit', 0)}",
                f"{dedup_ch.get('ji_static_audit', 0)}",
                f"Across {ji_live_n} active SPC/SPP judicial interpretations (dangling upper-law paragraphs, repealed parent laws, punctuation, stale agencies): <strong>{ls.get('ji_static_proved_raw', 0)} Lean-4-proved</strong> + {ls.get('ji_static_mechanical_raw', 0)} mechanical (<a href=\"{GITHUB_BLOB}/CnLaw/Generated/JudicialInterpAudit.lean\" target=\"_blank\" rel=\"noopener\">JudicialInterpAudit ↗</a>)",
            ),
            (
                'Deduplicated Total Across All Sources',
                f"<strong>{ls['raw_total_before_dedup']}</strong>",
                f"<strong>{ls['total_deduplicated']}</strong>",
                f"{ls['deduplicated_merged_count']} cross-source duplicates merged cleanly → <strong>{reviewed} reviewed + {ls['candidate_to_review_total']} awaiting review = {ls['total_deduplicated']}</strong> (<strong>{ls['total_with_lean_proof']}</strong> backed by Lean 4 proofs)",
            ),
        ], numeric=(1, 2), layout="channels",
    )
    audit_table = dashboard_table(
        ('Library', 'Lean Source Files', 'Axiom-Audited Theorems', 'Axiom Boundary'),
        [
            (
                'Core Deep Library (<code>CnLaw</code>)',
                f"{m['lean_files']:,}",
                f"{m['audited_theorems']:,}",
                'Strictly bounded to standard logical axioms <code>&#123;propext, Classical.choice, Quot.sound&#125;</code>',
            ),
            (
                '300-Statute National Library (<code>CnLawNational</code>)',
                f"{int(nskel.get('lean_files', 0)) + int(m.get('national_norm_lean_files', 0)):,}",
                f"{m['national_audited_theorems']:,}",
                f"{int(nskel.get('public_theorems', 0)):,} skeleton + {m['national_norm_audited_theorems']:,} verbatim-norm theorems; zero <code>sorry</code>",
            ),
            (
                'Repository Total',
                f"<strong>{m['lean_files'] + int(nskel.get('lean_files', 0)) + int(m.get('national_norm_lean_files', 0)):,}</strong>",
                f"<strong>{m['audited_theorems'] + m['national_audited_theorems']:,}</strong>",
                f"""<a href="{GITHUB_BLOB}/CnLaw/AxiomAudit.lean" target="_blank" rel="noopener">Core Axiom Audit ↗</a> · <a href="{GITHUB_BLOB}/CnLawNational/AxiomAudit.lean" target="_blank" rel="noopener">National Axiom Audit ↗</a>""",
            ),
        ], numeric=(1, 2), layout="audit",
    )
    body_en = f"""
      <section id="overview">
        <h2>1. Verification progress</h2>
        <div class="dashboard-facts">
          <div>
            <div class="dashboard-fact-value is-accent">{p['baseline_laws_done']} / {p['baseline_laws_total']}</div>
            <div class="dashboard-fact-label">Active National Laws: Baseline (100%)<br>Plus {admin_regs_n} State Council Admin Regs</div>
          </div>
          <div>
            <div class="dashboard-fact-value is-teal">{p['deep_laws']} / {p['deep_total']}</div>
            <div class="dashboard-fact-label">National laws with a model<br>At least one registered topic per law</div>
          </div>
          <div>
            <div class="dashboard-fact-value is-crimson">{reviewed} / {ls['total_deduplicated']}</div>
            <div class="dashboard-fact-label">Reviewed / total<br>{ls['candidate_to_review_total']} awaiting review ({ls['candidate_with_lean_proof']} Lean-proved)</div>
          </div>
          <div>
            <div class="dashboard-fact-value">{m['audited_theorems'] + m['national_audited_theorems']:,}</div>
            <div class="dashboard-fact-label">Axiom-Audited Pure Lean Theorems<br>No skipped steps (0 sorry) · zero external math library</div>
          </div>
        </div>
        <details class="reading-stats">
          <summary>See how we count coverage and reviews</summary>
          <div class="progress-ledger">
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">{p['live_laws']} National Laws: Baseline</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill" style="width:100.0%"></span></div>
                <span class="progress-ledger-pct">100%</span>
              </div>
              <p class="progress-ledger-detail">All {p['baseline_laws_done']} / {p['baseline_laws_total']} active national laws completed baseline formalization ({p['baseline_articles_done']:,} substantive articles, {p['baseline_rules']:,} verbatim-verified rules) across text/reference, dual-model semantic, and Z3 numeric checks, plus the text &amp; reference baseline across {admin_regs_n} active State Council administrative regulations.</p>
            </div>
          </div>
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">Topic-level Semantic Modeling</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill is-teal" style="width:{deep_width}%"></span></div>
                <span class="progress-ledger-pct">{p['deep_nat_pct']:.1f}% (national laws)</span>
              </div>
              <p class="progress-ledger-detail">{semantic_detail(p, lang=lang)}</p>
            </div>
          </div>
          <div class="progress-ledger-row">
            <div class="progress-ledger-label">Defect Discovery &amp; Legal Review</div>
            <div class="progress-ledger-body">
              <div class="progress-ledger-meter">
                <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill is-crimson" style="width:{review_width}%"></span></div>
                <span class="progress-ledger-pct">{p['review_pct']:.1f}%</span>
              </div>
              <p class="progress-ledger-detail">{ls['total_deduplicated']} deduplicated entries across all automated sources: {reviewed} reviewed ({conf_tax.get('legislativeDefect', 0)} legislative defects, {conf_tax.get('interpretiveGap', 0)} interpretive gaps, {conf_tax.get('constructiveLeave', 0)} deliberate policy choices{_dismissals(dismissed, zh)}) and {ls['candidate_to_review_total']} machine-screened candidates awaiting human legal review ({ls['candidate_with_lean_proof']} backed by Lean 4 mathematical proofs).</p>
            </div>
          </div>
          </div>
        </details>
      </section>

      <section id="two-layers">
        <h2>2. How do we check laws?</h2>
        <p>
          Baseline checks cover the structure, references, and rules of a law. Topic-level modeling tests specific questions, such as how to calculate overtime or when a vote passes. The percentage tracks laws with at least one registered proof. It does not measure the share of all articles modeled.
        </p>
        {layers_table}
        {evidence}
      </section>

      <section id="departments">
        <h2>3. Coverage by field of law</h2>
        <p>
          The table groups laws by field using the <a href="{GITHUB_BLOB}/reports/national_300_skeleton_index.json" target="_blank" rel="noopener">national statute index</a>. Before choosing a topic, check existing models and work in progress. Some unregistered laws may already have proofs you can help document.
        </p>
        {normverify_article_html}
        {coverage_table}
        {review_table}
        <p><strong>State Council regulations</strong> · {admin_regs_n} / {admin_regs_n} regulations screened ({admin_arts_n:,} articles), {m['distinct_admin_reg_count']} listed in the core corpus. Text &amp; reference checks flagged {admin_faults_n} leads, including {admin_proved_n} with proofs. <a href="{GITHUB_BLOB}/results/admin_regs/summary.json" target="_blank" rel="noopener">Admin regs summary ↗</a></p>
      </section>

      <section id="funnel">
        <h2>4. Where do the questions come from?</h2>
        <p>Several checks can flag the same question. We combine duplicates and count each question once. <strong>Awaiting review</strong> means a check flagged a possible issue. <strong>Reviewed</strong> means someone compared the model with the law. The result may be a drafting defect, a question of interpretation or a deliberate policy choice.</p>
        <p>Each update also scans <code>CnLaw/Semantics/**/*.lean</code> for questions raised while modeling the rules, such as inconsistent penalties or voting deadlocks.</p>
        {channels_table}
        <div class="editorial-note">
          <p>To help, open the <a href="../defects/index.html?bucket=candidate_to_review">questions awaiting review</a>, choose a field and check the text and relevant interpretations. Select “Review this question” to share your view. No coding required.</p>
        </div>
      </section>

      <section id="kernel-audit">
        <h2>5. Which axioms do the proofs use?</h2>
        <p>
          All formalizations compile under pinned pure <strong>Lean 4.36.0</strong> with zero external math libraries (no Mathlib), zero <code>sorry</code>, zero <code>admit</code>, zero <code>native_decide</code>, and zero custom axioms. Every merge verifies native theorem inventory parity and runs complete axiom auditing.
        </p>
        {audit_table}
      </section>
    """
    return render_shell(
        lang="en",
        title="Progress Dashboard",
        description="Explore coverage by field of law, proofs, human review and the Lean axiom audit.",
        canonical_rel="en/docs/dashboard.html",
        nav_active="dashboard",
        lang_switch_href="../../docs/dashboard.html",
        h1="Progress Dashboard",
        lead_html='<p class="article-lead">See which laws we have checked, then browse proofs and open questions by field of law. The figures come from the project’s automated checks.</p>',
        meta_items=[],
        toc=toc_en,
        body_html=body_en,
    )


def render_defects_center_page(lang: str, root: Path = ROOT, *, data: dict | None = None) -> str:
    """Render minimalist interactive Defect Review Center (site/{,en/}defects/index.html)."""
    zh = lang == "zh"
    is_en = not zh
    asset_root = "../../" if is_en else "../"
    html_lang = "en" if is_en else "zh-CN"
    from practice_portal import LABELS

    practice_options = "".join(
        f'<option value="{slug}">{label if zh else english}</option>'
        for label, (slug, english) in LABELS.items()
    )
    canonical_rel = "en/defects/index.html" if is_en else "defects/index.html"
    lang_switch_href = "../../defects/index.html" if is_en else "../en/defects/index.html"

    data = data if data is not None else _load_dashboard_data(root)
    ls = data["ledger"]["summary"]
    p = data["pub"]
    review_width = max(3.0, min(100.0, p["review_pct"]))
    conf_tax = ls.get("confirmed_by_taxonomy", {})
    dismissed = ls.get("resolved_false_positive_total", 0)
    reviewed = ls["confirmed_total"] + dismissed

    if zh:
        title = "疑似漏洞复核中心"
        description = "按关键词或法律领域查找问题，对照条文、算例和人工复核意见。"
        lang_btn = f'<a class="lang-switch" href="{lang_switch_href}" aria-label="Switch to English">EN</a>'
        theme_label, theme_aria = "芒", "切换阅读主题"
        brand_aria = "返回 LEAN-CHINA-LAW 门户首页"
        h1 = "疑似漏洞复核中心"
        lead = (
            "试试搜索“工资”或“继承”。<strong>待复核</strong>的是机器筛出的线索，即使有数学证明，仍需人来核对法条。"
            "<strong>已复核</strong>的条目会说明判断结果，也可能是法律有意留下的选择空间。"
        )
        progress_label = "人工复核进度"
        progress_detail = (
            f"已复核 <strong>{reviewed} 项</strong>"
            f"（立法技术瑕疵 {conf_tax.get('legislativeDefect', 0)} · 需要进一步解释 {conf_tax.get('interpretiveGap', 0)} · 有意留白 {conf_tax.get('constructiveLeave', 0)}{_dismissals(dismissed, zh)}）。"
            f"待复核 <strong>{ls['candidate_to_review_total']} 项</strong>，其中 {ls['candidate_with_lean_proof']} 项已附数学证明，"
            f"{ls['candidate_doctrinal_only']} 项未附证明。"
            '<a href="../docs/dashboard.html">查看完整进度 →</a>'
            f' · <a href="{GITHUB_BLOB}/reports/national_300_semantic_audit/review-ledger.md">查看复核记录 ↗</a>'
        )
        tab_all, tab_conf, tab_cand = "全部", "已复核", "待复核"
        lbl_dept, opt_dept_all = "法律领域", "全部领域"
        lbl_proof, opt_proof_all, opt_proof_yes, opt_proof_no = (
            "数学证明", "不限", "已附 Lean 证明", "未附 Lean 证明",
        )
        lbl_chan, opt_chan_all = "线索来源", "全部来源"
        lbl_search, ph_search, lbl_reset = "搜索问题", "输入关键词、法律名称或条号", "重置筛选"
        loading_msg = "正在加载条目…"
        footer_note = (
            "<p><strong>共建贡献者</strong>：本项目由开源社区平等共建，衷心感谢每一位参与者的支持与贡献。</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="共建贡献者">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">全部贡献者 →</a>\n'
            "        </div>\n"
            "        <p>内容用于立法技术研究与公共讨论，不构成个案法律意见。</p>"
        )
        epigraph_default, epigraph_title = "水之流转，法之衡平。", "点击切换题记与彩蛋"
        footer_links = (
            '<a href="../index.html">门户首页</a>'
            '<a href="../public/index.html">公众报告</a>'
            '<a href="../research/index.html">研究报告</a>'
            '<a href="../docs/dashboard.html">进度仪表盘</a>'
            '<a href="index.html">复核中心</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub 仓库</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )
    else:
        title = "Defect Review Center"
        description = "Search by keyword or area of law and compare provisions, examples and human reviews."
        lang_btn = f'<a class="lang-switch" href="{lang_switch_href}" aria-label="切换中文">中文</a>'
        theme_label, theme_aria = "Pneuma", "Toggle reading theme"
        brand_aria = "Back to LEAN-CHINA-LAW Portal"
        h1 = "Defect Review Center"
        lead = (
            "Try “civil” or a Chinese keyword such as 工资 (pay). "
            "<strong>Awaiting review</strong> means someone still needs to check the software’s interpretation against the law. "
            "<strong>Reviewed</strong> entries explain the finding, which may be a deliberate choice to leave room for judgment."
        )
        progress_label = "Human review progress"
        progress_detail = (
            f"<strong>{reviewed}</strong> reviewed "
            f"({conf_tax.get('legislativeDefect', 0)} drafting defects · {conf_tax.get('interpretiveGap', 0)} gaps in interpretation · "
            f"{conf_tax.get('constructiveLeave', 0)} cases of intentional discretion{_dismissals(dismissed, zh)}). "
            f"Of the <strong>{ls['candidate_to_review_total']}</strong> awaiting review, "
            f"{ls['candidate_with_lean_proof']} have a mathematical proof and {ls['candidate_doctrinal_only']} do not. "
            '<a href="../docs/dashboard.html">View progress →</a>'
            f' · <a href="{GITHUB_BLOB}/reports/national_300_semantic_audit/review-ledger.md">Review history ↗</a>'
        )
        tab_all, tab_conf, tab_cand = "All", "Reviewed", "Awaiting review"
        lbl_dept, opt_dept_all = "Area of law", "All areas"
        lbl_proof, opt_proof_all, opt_proof_yes, opt_proof_no = (
            "Mathematical proof", "Any", "With a Lean proof", "Without a Lean proof",
        )
        lbl_chan, opt_chan_all = "Source", "All sources"
        lbl_search, ph_search, lbl_reset = "Search", "Keyword, law or article number", "Reset"
        loading_msg = "Loading entries…"
        footer_note = (
            "<p><strong>Contributors</strong>: Co-built equally by the open-source community, with sincere thanks to every contributor.</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="Contributors">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">All contributors →</a>\n'
            "        </div>\n"
            "        <p>Published for legislative research and public discussion; not formal legal advice.</p>"
        )
        epigraph_default, epigraph_title = "As water flows, so justice holds its balance.", "Cycle epigraph and tribute"
        footer_links = (
            '<a href="../index.html">Portal</a>'
            '<a href="../public/index.html">Public Reports</a>'
            '<a href="../research/index.html">Research Reports</a>'
            '<a href="../docs/dashboard.html">Dashboard</a>'
            '<a href="index.html">Defect Review</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )

    dismissed_tab = ""
    if dismissed:
        tab_conf = "已确认" if zh else "Confirmed"
        label = "已排除误报" if zh else "Dismissed"
        dismissed_tab = f"""
        <button class="defects-tab" type="button" aria-pressed="false" data-bucket="resolved_false_positive">
          <span>{label}</span>
          <span class="defects-tab-count" id="tabCountDismissed">{dismissed}</span>
        </button>"""

    review_callout = (
        '<div class="review-callout">'
        '<span class="review-callout-copy"><strong>想帮忙核对？</strong>可以先试三道题，也可以自己选问题。</span>'
        '<span class="review-callout-links">'
        '<a href="../pilot.html">试三道题 →</a>'
        '<a href="../review.html">自己选问题 →</a>'
        '</span></div>'
        if zh
        else '<div class="review-callout">'
        '<span class="review-callout-copy"><strong>Want to help?</strong> Try a short review or choose a question.</span>'
        '<span class="review-callout-links">'
        '<a href="../pilot.html">Try 3 questions →</a>'
        '<a href="../review.html">Browse by question →</a>'
        '</span></div>'
    )
    return f"""<!DOCTYPE html>
<html lang="{html_lang}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{html.escape(title)} — LEAN-CHINA-LAW</title>
  <meta name="author" content="{html.escape(COMMUNITY_AUTHOR_ZH if zh else COMMUNITY_AUTHOR_EN, quote=True)}">
  <meta name="description" content="{html.escape(description, quote=True)}">
  <link rel="canonical" href="https://lean-cn-law.com/{canonical_rel}">
  <link rel="icon" href="{asset_root}assets/favicon.svg" type="image/svg+xml">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600;700&family=Noto+Serif+SC:wght@400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="{asset_root}assets/style.css?v=20261213reader">
</head>
<body>
  <div class="progress-bar" id="progressBar"></div>

  <header class="site-header">
    <div class="header-inner">
      <a class="brand-link" href="../index.html" aria-label="{brand_aria}">
        {BRAND_SVG}
      </a>
      <nav class="header-nav" aria-label="Main navigation">
        {navigation(lang, "defects")}
        {lang_btn}
        <button class="theme-toggle" id="themeToggle" type="button" aria-label="{theme_aria}">
          <span class="arkhe-dot"></span>
          <span class="arkhe-label">{theme_label}</span>
        </button>
      </nav>
    </div>
  </header>

  <main class="defects-shell" id="defectsApp" data-ledger-url="{asset_root}assets/defects_ledger.json">
    <header class="defects-header">
      <h1>{html.escape(h1)}</h1>
      <p class="defects-lead">{lead}</p>
      <details class="defects-summary-strip">
        <summary>{"查看复核进度和分类统计" if zh else "View review progress and counts by category"}</summary>
        <div class="progress-ledger-row" style="border-bottom:none;padding:6px 0 0">
          <div class="progress-ledger-label">{progress_label}</div>
          <div class="progress-ledger-body">
            <div class="progress-ledger-meter">
              <div class="progress-ledger-track" aria-hidden="true"><span class="progress-ledger-fill is-crimson" style="width:{review_width}%"></span></div>
              <span class="progress-ledger-pct">{p['review_pct']:.1f}% ({reviewed} / {ls['total_deduplicated']})</span>
            </div>
            <p class="progress-ledger-detail">{progress_detail}</p>
          </div>
        </div>
      </details>
    </header>

    {review_callout}
    <section id="defectsFiltersAnchor" aria-label="{"筛选问题" if zh else "Filter entries"}">
      <div class="defects-tabs" role="group" aria-label="{"复核状态" if zh else "Review status"}">
        <button class="defects-tab is-active" type="button" aria-pressed="true" data-bucket="all">
          <span>{tab_all}</span>
          <span class="defects-tab-count" id="tabCountAll">{ls['total_deduplicated']}</span>
        </button>
        <button class="defects-tab" type="button" aria-pressed="false" data-bucket="confirmed">
          <span>{tab_conf}</span>
          <span class="defects-tab-count" id="tabCountConfirmed">{ls['confirmed_total']}</span>
        </button>{dismissed_tab}
        <button class="defects-tab" type="button" aria-pressed="false" data-bucket="candidate_to_review">
          <span>{tab_cand}</span>
          <span class="defects-tab-count" id="tabCountCandidate">{ls['candidate_to_review_total']}</span>
        </button>
      </div>

      <div class="defects-filters">
        <div class="defects-field">
          <label for="filterSearch">{lbl_search}</label>
          <input id="filterSearch" class="defects-search" type="search" placeholder="{html.escape(ph_search, quote=True)}" autocomplete="off">
        </div>
        <div class="defects-field">
          <label for="filterDept">{lbl_dept}</label>
          <select id="filterDept" class="defects-select">
            <option value="all">{opt_dept_all}</option>
          </select>
        </div>
        <button id="filterReset" class="defects-reset" type="button">{lbl_reset}</button>
      </div>
      <details class="more-filters" id="moreFilters">
        <summary>{"更多筛选条件" if zh else "More filters"}<span id="activeFilters"></span></summary>
        <div class="defects-filters">
          <div class="defects-field">
            <label for="filterProof">{lbl_proof}</label>
            <select id="filterProof" class="defects-select">
              <option value="all">{opt_proof_all}</option>
              <option value="proved">{opt_proof_yes}</option>
              <option value="doctrinal">{opt_proof_no}</option>
            </select>
          </div>
          <div class="defects-field">
            <label for="filterChannel">{lbl_chan}</label>
            <select id="filterChannel" class="defects-select">
              <option value="all">{opt_chan_all}</option>
            </select>
          </div>
          <div class="defects-field">
            <label for="filterPractice">{"实务判定 · AI 辅助" if zh else "Practice · AI-assisted"}</label>
            <select id="filterPractice" class="defects-select">
              <option value="all">{"全部判定" if zh else "All assessments"}</option>
              {practice_options}
              <option value="missing">{"暂无记录" if zh else "No record"}</option>
            </select>
          </div>
        </div>
      </details>

      <div class="defects-status-bar">
        <span id="defectsStatusText">{loading_msg}</span>
        <span><a class="defect-secondary-link" href="{asset_root}assets/defects_ledger.json" target="_blank" rel="noopener">JSON</a></span>
      </div>
    </section>

    <section class="defects-list" id="defectsList" aria-live="polite">
      <p class="defects-empty">{loading_msg}</p>
    </section>

    <nav class="defects-pagination" id="defectsPagination" aria-label="Pagination"></nav>
  </main>

  <footer class="site-footer">
    <div class="footer-inner">
      <div>
        {footer_note}
        <button class="epigraph-trigger" id="epigraphTrigger" data-root="{asset_root}" type="button" title="{epigraph_title}">
          {EPIGRAPH_CREST}
          <span class="epigraph-text">{epigraph_default}</span>
        </button>
      </div>
      <div class="footer-links">
        {footer_links}
      </div>
    </div>
  </footer>

  <script src="{asset_root}assets/app.js?v=20261210a"></script>
  <script src="{asset_root}assets/practice.js"></script>
  <script src="{asset_root}assets/defects.js?v=20261214"></script>
</body>
</html>
"""


def _build_theorem_map(root: Path = ROOT):
    """Validate every theorem-map launch gate and render its data assets."""
    from theorem_map_build import build_theorem_map

    return build_theorem_map(root)


def render_theorem_map_page(lang: str, stats: dict, root: Path = ROOT) -> str:
    """Render the standalone interactive theorem-map entry (site/{,en/}theorem-map/index.html)."""
    zh = lang == "zh"
    is_en = not zh
    asset_root = "../../" if is_en else "../"
    html_lang = "en" if is_en else "zh-CN"
    canonical_rel = "en/theorem-map/index.html" if is_en else "theorem-map/index.html"
    lang_switch_href = "../../theorem-map/index.html" if is_en else "../en/theorem-map/index.html"

    laws, covered, unmodeled = stats["lawsTotal"], stats["lawsCovered"], stats["lawsUnmodeled"]
    articles, articles_total = stats["articlesCovered"], stats["articlesTotal"]
    theorems = stats["theorems"]
    with_mapping, without_desc = stats["coverageWithMapping"], stats["coverageWithoutDesc"]
    nodes, audited = stats["atlasNodes"], stats["atlasAudited"]
    defs, extra, edges = stats["atlasDefs"], stats["atlasExtra"], stats["atlasEdges"]
    paragraphs, items = stats["paragraphsEmbedded"], stats["itemsEmbedded"]
    glossary = stats["glossaryMappingNodes"]
    docs_scanned, docs_with = stats["mappingDocsScanned"], stats["mappingDocsWithEntries"]
    modules = stats["modules"]
    as_of = stats.get("asOf") or ""
    commit = str(stats["pinnedMirrorCommit"])[:12]
    law_pct = f"{covered / laws * 100:.1f}%" if laws else "0.0%"
    mapping_pct = f"{with_mapping / theorems * 100:.1f}%" if theorems else "0.0%"

    if zh:
        title = "定理地图：证明网络与法条入口"
        description = (
            "默认打开定理证明网络，悬停查看白话卡片；按法条浏览全部 300 部现行法律、635 条已建模法条原文与证明零件。"
        )
        lang_btn = f'<a class="lang-switch" href="{lang_switch_href}" aria-label="Switch to English">EN</a>'
        theme_label, theme_aria = "芒", "切换阅读主题"
        brand_aria = "返回 LEAN-CHINA-LAW 门户首页"
        h1 = "定理地图：证明网络与法条入口"
        lead = (
            "默认打开「证明网络」：每个点是一条 Lean 声明，悬停或单击可看白话卡片；也可以切到「按法条看」，"
            "在 300 部现行法律中查找已建模法条原文、白话结论与证明零件。"
        )
        facts = (
            f'<div class="theorem-map-fact"><b>{covered} / {laws}</b><span>部现行法律已有深度语义模型（{law_pct}）；{unmodeled} 部暂无模型，仅作占位</span></div>'
            f'<div class="theorem-map-fact"><b>{articles} / {articles_total:,}</b><span>条法条已建模；已建模原文全部内嵌并逐条校验</span></div>'
            f'<div class="theorem-map-fact"><b>{theorems:,}</b><span>条深度建模定理；可切换 {nodes:,} 节点全图或 {audited:,} 条公理审计定理</span></div>'
            f'<div class="theorem-map-fact"><b>{with_mapping:,} / {theorems:,}</b><span>条定理有映射文档白话释义（{mapping_pct}）；{without_desc} 条待补占位</span></div>'
        )
        note = (
            '<strong>口径说明：</strong>全部 '
            f"{laws} 部现行法律都列出：{covered} 部已有深度语义模型，其余 {unmodeled} 部暂无模型，"
            "只显示进度占位，不编造原文与释义。"
            f"{articles} 条已建模法条原文全部从固定语料镜像（china-law 提交 <code>{commit}</code>）抽取并逐条校验"
            f"（{paragraphs:,} 款、{items} 项）；未建模法条不展示、不编造。"
            "白话释义只取自仓库映射文档中的人工映射句"
            f"（扫描 {docs_scanned} 份文档，{docs_with} 份有条目，覆盖图上 {glossary:,} 个节点），"
            f"{without_desc} 条深度建模定理暂无释义并如实显示占位。"
            f"图上共 {nodes:,} 个声明（{defs:,} 个定义/类型、{extra} 条额外定理）与 {edges:,} 条依赖边；"
            f"其中 {theorems:,} 条深度建模定理分布在 {modules} 个 Lean 模块；数据截至 {as_of}。映射句不等于法律意见。"
        )
        noscript = "证明网络与按法条看需要启用 JavaScript；上方覆盖数字为静态生成。"
        tab_network = f"证明网络 · 默认定理全图 {nodes:,} 个声明"
        tab_browse = "按法条看"
        tabs_aria = "视图"
        scope_aria = "口径"
        scope_all, scope_audited, scope_deep = "定理全图", "公理审计", "深度建模"
        search_ph, search_aria = "搜索声明名或模块路径…", "搜索声明"
        caption_network = (
            f"口径：默认「定理全图」点亮 {nodes:,} 个声明（含 {defs:,} 个定义/类型与 {extra} 条额外定理），共 {edges:,} 条依赖边；"
            f"「公理审计」为 {audited:,} 条定理；「深度建模」点亮 {theorems:,} 条定理。",
            "颜色：已审计定理（蓝）、定义与类型（青）、未审计定理（金）；连线表示 Lean 常量依赖，不是法条前提。",
            "操作：悬停查看白话卡片，单击固定并聚焦上下游，双击放大，拖动画布，滚轮缩放；搜索匹配 Lean 声明名或模块路径，按 / 聚焦。",
            f"白话释义只取自仓库映射文档的人工映射句；未覆盖的 {without_desc} 条深度建模定理显示「待补」占位，不自动生成释义。",
        )
        law_search_ph, law_search_aria, dept_aria = "搜法律名（如 民法典 / 防沙治沙法）", "搜索法律", "部门筛选"
        caption_browse = (
            f"按法条看列出全部 {laws} 部现行法律：{covered} 部有深度语义模型，{unmodeled} 部暂无模型（灰色标签与占位详情）。",
            "条文原文与来源校验信息来自固定语料镜像；法律名称与法条原文保持官方中文表述。",
            "定理卡片的白话释义只来自人工映射文档；未覆盖的定理标注「待补」。",
        )
        footer_note = (
            "<p><strong>共建贡献者</strong>：本项目由开源社区平等共建，衷心感谢每一位参与者的支持与贡献。</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="共建贡献者">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">全部贡献者 →</a>\n'
            "        </div>\n"
            "        <p>内容用于立法技术研究与公共讨论，不构成个案法律意见。</p>"
        )
        epigraph_default, epigraph_title = "水之流转，法之衡平。", "点击切换题记与彩蛋"
        footer_links = (
            '<a href="../index.html">门户首页</a>'
            '<a href="../public/index.html">公众报告</a>'
            '<a href="../research/index.html">研究报告</a>'
            '<a href="index.html">定理地图</a>'
            '<a href="../docs/dashboard.html">进度仪表盘</a>'
            '<a href="../defects/index.html">复核中心</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub 仓库</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )
    else:
        title = "Theorem Map: Proof Network and By-Statute Browser"
        description = (
            "Open the theorem proof network by default, hover for plain-language cards, and browse all 300 live statutes, "
            "635 modeled article texts and proof parts by statute."
        )
        lang_btn = f'<a class="lang-switch" href="{lang_switch_href}" aria-label="切换中文">中文</a>'
        theme_label, theme_aria = "Pneuma", "Toggle reading theme"
        brand_aria = "Back to LEAN-CHINA-LAW Portal"
        h1 = "Theorem Map: Proof Network and By-Statute Browser"
        lead = (
            "The proof network opens by default: each point is a Lean declaration, and hovering or clicking shows a plain-language card. "
            "Switch to “By statute” to browse modeled article texts, plain-language conclusions and proof parts across all 300 live statutes."
        )
        facts = (
            f'<div class="theorem-map-fact"><b>{covered} / {laws}</b><span>live statutes have deep semantic models ({law_pct}); {unmodeled} have none and are placeholders only</span></div>'
            f'<div class="theorem-map-fact"><b>{articles} / {articles_total:,}</b><span>articles modeled; all modeled texts are embedded and validated one by one</span></div>'
            f'<div class="theorem-map-fact"><b>{theorems:,}</b><span>deep-modeling theorems; switch to the {nodes:,}-node full map or {audited:,} axiom-audited theorems</span></div>'
            f'<div class="theorem-map-fact"><b>{with_mapping:,} / {theorems:,}</b><span>theorems have a mapping-doc description ({mapping_pct}); {without_desc} are pending placeholders</span></div>'
        )
        note = (
            '<strong>Scope and coverage:</strong> all '
            f"{laws} live statutes are listed: {covered} have deep semantic models and the other {unmodeled} are progress placeholders "
            "with no fabricated text or explanations. "
            f"All {articles} modeled article texts were extracted from the pinned china-law corpus mirror (commit <code>{commit}</code>) "
            f"and validated article by article ({paragraphs:,} paragraphs, {items} items); unmodeled articles are neither shown nor invented. "
            "Plain-language descriptions come only from human-written mapping entries in the repository "
            f"({docs_scanned} mapping docs scanned, {docs_with} with entries, {glossary:,} atlas nodes covered); "
            f"{without_desc} modeled theorems have no description yet and are honestly labeled as pending. "
            f"The full map has {nodes:,} declarations ({defs:,} definitions/types and {extra} extra theorems) and {edges:,} dependency edges; "
            f"the {theorems:,} deep-modeling theorems span {modules} Lean modules. Data as of {as_of}. Mapping sentences are not legal advice."
        )
        noscript = "The proof network and by-statute browser require JavaScript; the coverage figures above are statically generated."
        tab_network = f"Proof network · {nodes:,} declarations by default"
        tab_browse = "By statute"
        tabs_aria = "Views"
        scope_aria = "Scope"
        scope_all, scope_audited, scope_deep = "All declarations", "Axiom-audited", "Deep modeling"
        search_ph, search_aria = "Search declaration or module path…", "Search declarations"
        caption_network = (
            f"Scope: the default All declarations view shows all {nodes:,} declarations ({defs:,} definitions/types and {extra} extra theorems) with {edges:,} dependency edges; "
            f"Axiom-audited shows {audited:,} theorems; Deep modeling highlights {theorems:,} theorems.",
            "Colors: audited theorem (blue), definition/type (teal), remaining theorem (gold); edges are Lean constant dependencies, not statutory premises.",
            "Controls: hover for a plain-language card, click to pin and focus upstream/downstream, double-click to zoom, drag to pan, scroll to zoom; search matches Lean declaration names or module paths, press / to focus.",
            f"Plain-language descriptions come only from human mapping sentences; the {without_desc} modeled theorems without one show a pending placeholder and are never auto-generated.",
        )
        law_search_ph, law_search_aria, dept_aria = "Search law names (e.g. 民法典 / 防沙治沙法)", "Search laws", "Filter by area of law"
        caption_browse = (
            f"By statute lists all {laws} live statutes: {covered} have deep semantic models and {unmodeled} are placeholders (muted label and placeholder detail only).",
            "Article texts and provenance fields come from the pinned corpus mirror. Law titles and statutory texts are kept in their official Chinese wording; interface labels are in English.",
            "Plain-language theorem descriptions come from human mapping entries only; uncovered theorems are marked pending.",
        )
        footer_note = (
            "<p><strong>Contributors</strong>: Co-built equally by the open-source community, with sincere thanks to every contributor.</p>\n"
            f'        <div class="footer-contributors" data-contributors-root="{asset_root}" aria-label="Contributors">\n'
            '          <a class="contributor-all" href="https://github.com/lean-cn-law/lean-cn-law/graphs/contributors" target="_blank" rel="noopener">All contributors →</a>\n'
            "        </div>\n"
            "        <p>Published for legislative research and public discussion; not formal legal advice.</p>"
        )
        epigraph_default, epigraph_title = "As water flows, so justice holds its balance.", "Cycle epigraph and tribute"
        footer_links = (
            '<a href="../index.html">Portal</a>'
            '<a href="../public/index.html">Public Reports</a>'
            '<a href="../research/index.html">Research Reports</a>'
            '<a href="index.html">Theorem Map</a>'
            '<a href="../docs/dashboard.html">Dashboard</a>'
            '<a href="../defects/index.html">Defect Review</a>'
            '<a href="https://github.com/lean-cn-law/lean-cn-law" target="_blank" rel="noopener">GitHub</a>'
            '<a href="mailto:hello@lean-cn-law.com">hello@lean-cn-law.com</a>'
            '<a href="mailto:partners@lean-cn-law.com">partners@lean-cn-law.com</a>'
        )

    search_svg = (
        '<svg width="13" height="13" viewBox="0 0 16 16" aria-hidden="true">'
        '<circle cx="7" cy="7" r="4.5" fill="none" stroke="currentColor" stroke-width="1.5"/>'
        '<path d="M10.5 10.5 14 14" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/></svg>'
    )
    cap_network = "".join(f"<li>{item}</li>" for item in caption_network)
    cap_browse = "".join(f"<li>{item}</li>" for item in caption_browse)
    return f"""<!DOCTYPE html>
<html lang="{html_lang}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{html.escape(title)} — LEAN-CHINA-LAW</title>
  <meta name="author" content="{html.escape(COMMUNITY_AUTHOR_ZH if zh else COMMUNITY_AUTHOR_EN, quote=True)}">
  <meta name="description" content="{html.escape(description, quote=True)}">
  <link rel="canonical" href="https://lean-cn-law.com/{canonical_rel}">
  <link rel="icon" href="{asset_root}assets/favicon.svg" type="image/svg+xml">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600;700&family=Noto+Serif+SC:wght@400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="{asset_root}assets/style.css?v=20261213reader">
  <link rel="stylesheet" href="{asset_root}assets/theorem-map/theorem-map.css?v=20261217">
</head>
<body>
  <div class="progress-bar" id="progressBar"></div>

  <header class="site-header">
    <div class="header-inner">
      <a class="brand-link" href="../index.html" aria-label="{brand_aria}">
        {BRAND_SVG}
      </a>
      <nav class="header-nav" aria-label="Main navigation">
        {navigation(lang, "theorem-map")}
        {lang_btn}
        <button class="theme-toggle" id="themeToggle" type="button" aria-label="{theme_aria}">
          <span class="arkhe-dot"></span>
          <span class="arkhe-label">{theme_label}</span>
        </button>
      </nav>
    </div>
  </header>

  <main class="theorem-map-shell theorem-map" id="theoremMap" data-theorem-map>
    <header class="theorem-map-header">
      <h1>{html.escape(h1)}</h1>
      <p class="theorem-map-lead">{lead}</p>
      <div class="theorem-map-facts">
        {facts}
      </div>
      <p class="theorem-map-note">{note}</p>
      <noscript><p class="theorem-map-note">{noscript}</p></noscript>
    </header>

    <div class="theorem-map-tabs rm-views" role="group" aria-label="{tabs_aria}">
      <button type="button" data-lawtab="network" aria-pressed="true">{tab_network}</button>
      <button type="button" data-lawtab="browse" aria-pressed="false">{tab_browse}</button>
    </div>

    <div data-lawtab-panel="network">
      <div class="rm-tools">
        <div class="rm-views" role="group" aria-label="{scope_aria}">
          <button type="button" data-scope="all" aria-pressed="true">{scope_all}</button>
          <button type="button" data-scope="audited" aria-pressed="false">{scope_audited}</button>
          <button type="button" data-scope="deep" aria-pressed="false">{scope_deep}</button>
        </div>
        <label class="rm-find">{search_svg}<input type="search" data-q placeholder="{search_ph}" aria-label="{search_aria}"><kbd>/</kbd></label>
      </div>
      <div class="atlas" data-atlas></div>
      <ol class="tm-cap">{cap_network}</ol>
    </div>

    <div data-lawtab-panel="browse" hidden>
      <div class="lawbrowse">
        <aside class="lawlist">
          <label class="rm-find lawfind">{search_svg}<input type="search" data-lawq placeholder="{law_search_ph}" aria-label="{law_search_aria}"></label>
          <div class="lawdepts" data-lawdepts role="group" aria-label="{dept_aria}"></div>
          <div class="lawlist-meta" data-lawcount></div>
          <ul class="lawlist-ul" data-lawlist></ul>
        </aside>
        <section class="lawdetail" data-lawdetail></section>
      </div>
      <ol class="tm-cap">{cap_browse}</ol>
    </div>
  </main>

  <footer class="site-footer">
    <div class="footer-inner">
      <div>
        {footer_note}
        <button class="epigraph-trigger" id="epigraphTrigger" data-root="{asset_root}" type="button" title="{epigraph_title}">
          {EPIGRAPH_CREST}
          <span class="epigraph-text">{epigraph_default}</span>
        </button>
      </div>
      <div class="footer-links">
        {footer_links}
      </div>
    </div>
  </footer>

  <script src="{asset_root}assets/app.js?v=20261210a"></script>
  <script src="{asset_root}assets/theorem-map/atlas-data.js"></script>
  <script src="{asset_root}assets/theorem-map/progress-data.js"></script>
  <script src="{asset_root}assets/theorem-map/explain-data.js"></script>
  <script src="{asset_root}assets/theorem-map/engine-core.js?v=20261217"></script>
  <script src="{asset_root}assets/theorem-map/engine-app.js?v=20261217"></script>
  <script src="{asset_root}assets/theorem-map/theorem-map.js"></script>
</body>
</html>
"""


def render_redirect(target: str, label: str) -> str:
    return f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta http-equiv="refresh" content="0; url={html.escape(target, quote=True)}">
  <title>正在前往{html.escape(label)} — LEAN-CHINA-LAW</title>
  <link rel="canonical" href="{html.escape(target, quote=True)}">
</head>
<body>
  <p>页面已迁移至 <a href="{html.escape(target, quote=True)}">{html.escape(label)}</a>。</p>
</body>
</html>
"""


def phase1_archive_urls(page: str) -> str:
    """Reproduce the URLs embedded in the published v0.1 snapshot."""
    return page.replace(
        "https://github.com/lean-cn-law/lean-cn-law",
        "https://github.com/YinkaiYu/lean-cn-law",
    ).replace(
        "https://lean-cn-law.com/",
        "https://www.yykspace.com/lean-cn-law/",
    )


# SHA-256 of the published research pages at v0.2.0.
ARCHIVE_DIGESTS = {
    "site/research/phase-1.html": "b324c79bca60b376238fcd2a821e649a6ae9d52deb3c3699ba44c787a9b8b72b",
    "site/research/phase-2.html": "f7b9e8d74ba42f7019aa7266fd95a4c391a7573ad8d78a8ce624d5b431fbe917",
    "site/en/research/phase-1.html": "27114f2538984c285f7c90654351e0437b6377a1b750a578436113b9ba080fa1",
    "site/en/research/phase-2.html": "c77c6a4113ac2ff68e8d45feb0739e2f7e5cd019720bfb05e2fa2c5d0eae1d5c",
}


def check_phase3_isolated(root: Path = ROOT, *, base: str | None = None) -> list[str]:
    """Render Phase-3 research pages in isolation and reject stale partial edits against base."""
    phase3_targets = [
        (root / "site" / "research" / "phase-3.html", "site/research/phase-3.html", render_phase3_research("zh")),
        (root / "site" / "en" / "research" / "phase-3.html", "site/en/research/phase-3.html", render_phase3_research("en")),
    ]
    return check_isolated_pages(root, phase3_targets, base)


def check_isolated_pages(root: Path, targets: list[tuple[Path, str, str]], base: str | None) -> list[str]:
    """Allow an untouched base page or the exact regenerated output."""
    errors: list[str] = []
    for path, rel, rendered in targets:
        if not path.is_file():
            errors.append(f"Missing {rel}")
            continue
        if base is not None:
            try:
                prev = read_base_file(root, base, rel)
            except TopicBaseError as exc:
                errors.append(str(exc))
                break
            if prev is not None:
                cur = path.read_text(encoding="utf-8").replace("\r\n", "\n")
                prev_norm = prev.replace("\r\n", "\n")
                if cur != prev_norm and cur != rendered:
                    errors.append(
                        f"Restore base {rel} or regenerate the complete page with scripts/build_site.py"
                    )
    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Build synchronized bilingual site pages (ZH & EN)")
    parser.add_argument("--check", action="store_true", help="Verify generated HTML files are up to date")
    parser.add_argument(
        "--exclude-phase3",
        action="store_true",
        help="Render only bilingual documentation and redirects, skipping shared and deployment-only pages",
    )
    parser.add_argument(
        "--tracked-only", action="store_true",
        help="Refresh tracked pages and the ledger without building deployment-only review bundles",
    )
    parser.add_argument(
        "--output-dir", type=Path,
        help="Assemble a complete site in a new or empty directory outside site/ (Git checkout required)",
    )
    parser.add_argument(
        "--check-topic",
        action="store_true",
        help="Check archives and docs on disk, and render global and deployment-only pages in isolation",
    )
    parser.add_argument(
        "--check-links", action="store_true",
        help="Check local page and asset targets and the four live review pages",
    )
    parser.add_argument(
        "--base",
        help="Base commit SHA for detecting partial edits to site/{,en/}research/phase-3.html in PRs",
    )
    args = parser.parse_args(argv)

    if args.base is not None and (not args.check_topic or not re.fullmatch(r"[a-f0-9]{40}", args.base)):
        parser.error("--base requires --check-topic and a full commit SHA")
    if args.check_topic and (args.check or args.exclude_phase3):
        parser.error("--check-topic cannot be combined with --check or --exclude-phase3")
    if args.tracked_only and (args.check_topic or args.exclude_phase3):
        parser.error("--tracked-only cannot be combined with --check-topic or --exclude-phase3")
    if args.output_dir and (args.check or args.check_topic or args.exclude_phase3 or args.tracked_only):
        parser.error("--output-dir requires a complete site build")
    if args.check_links and (args.exclude_phase3 or args.tracked_only):
        parser.error("--check-links requires a complete site render")

    archives_changed = []
    for rel, expected in ARCHIVE_DIGESTS.items():
        archive = ROOT / rel
        if not archive.is_file() or hashlib.sha256(archive.read_bytes()).hexdigest() != expected:
            archives_changed.append(rel)
    if archives_changed:
        print("Published archives differ from v0.2.0:", ", ".join(archives_changed), file=sys.stderr)
        return 1

    outputs: list[tuple[Path, str]] = []
    for spec in ZH_DOC_SPECS + EN_DOC_SPECS:
        outputs.append((spec["out"], render_doc_page(spec)))
    for lang, directory in (("zh", SITE_DIR), ("en", EN_SITE_DIR)):
        for topic in research_topics(lang):
            outputs.append((directory / topic.path, render_topic_page(topic, lang)))
    outputs.append((SITE_DIR / "sitemap.xml", render_sitemap()))
    for out_path, target, label in REDIRECT_SPECS:
        outputs.append((out_path, render_redirect(target, label)))

    volatile_outputs: list[tuple[Path, str]] = []
    review_outputs: list[tuple[Path, str]] = []
    if not args.exclude_phase3:
        import build_review
        import sync_registry
        from practice_portal import read_verdicts

        try:
            theorem_map_assets, theorem_map_stats = _build_theorem_map(ROOT)
        except Exception as exc:
            print(f"Theorem map build failed: {exc}", file=sys.stderr)
            return 1

        verdicts = json.dumps(read_verdicts(ROOT), ensure_ascii=False, indent=2)
        outputs.append((SITE_DIR / "assets" / "practice.json", verdicts + "\n"))

        # The review queue, defect ledger and dashboard inspect many of the same modules.
        with sync_registry.reuse_theorem_scans():
            if not args.tracked_only:
                review_outputs = list(build_review.render_outputs(ROOT))
            dashboard_data = _load_dashboard_data(ROOT)
        volatile_outputs.extend(
            [
                (SITE_DIR / "research" / "phase-3.html", render_phase3_research("zh")),
                (EN_SITE_DIR / "research" / "phase-3.html", render_phase3_research("en")),
                (SITE_DIR / "docs" / "dashboard.html", render_dashboard_page("zh", ROOT, data=dashboard_data)),
                (EN_SITE_DIR / "docs" / "dashboard.html", render_dashboard_page("en", ROOT, data=dashboard_data)),
                (SITE_DIR / "defects" / "index.html", render_defects_center_page("zh", ROOT, data=dashboard_data)),
                (EN_SITE_DIR / "defects" / "index.html", render_defects_center_page("en", ROOT, data=dashboard_data)),
                (SITE_DIR / "theorem-map" / "index.html", render_theorem_map_page("zh", theorem_map_stats, ROOT)),
                (EN_SITE_DIR / "theorem-map" / "index.html", render_theorem_map_page("en", theorem_map_stats, ROOT)),
            ]
        )
        volatile_outputs.extend(theorem_map_assets)
        ledger_src = ROOT / "results" / "unified_defects_ledger.json"
        if (args.check_links or args.output_dir) and not ledger_src.is_file():
            print("Missing results/unified_defects_ledger.json", file=sys.stderr)
            return 1
        if ledger_src.is_file():
            volatile_outputs.append(
                (
                    SITE_DIR / "assets" / "defects_ledger.json",
                    ledger_src.read_text(encoding="utf-8").replace("\r\n", "\n"),
                )
            )

    # Topic PRs may carry the base version of volatile files. Review bundles
    # are deployment-only; neither check mode requires them in the checkout.
    if args.check_topic:
        isolated_targets = [
            (path, path.relative_to(ROOT).as_posix(), text) for path, text in volatile_outputs
        ]
        errors = check_isolated_pages(ROOT, isolated_targets, args.base)
        if errors:
            print(*errors, sep="\n", file=sys.stderr)
            return 1

    tracked = volatile_outputs + outputs
    generated = tracked + review_outputs
    checking = args.check or args.check_topic
    if checking:
        required = outputs if args.check_topic else tracked
        mismatches = [
            str(path.relative_to(ROOT))
            for path, rendered in required
            if not path.is_file() or path.read_bytes() != rendered.encode("utf-8")
        ]
        if mismatches:
            print("Out-of-date generated site pages:", ", ".join(mismatches), file=sys.stderr)
            return 1
    elif args.output_dir:
        try:
            stage_site(SITE_DIR, args.output_dir, dict(generated))
        except (ValueError, OSError) as exc:
            print(exc, file=sys.stderr)
            return 1
        print(f"Staged site in {args.output_dir}.")
    else:
        changed = 0
        for path, rendered in generated:
            if write_if_changed(path, rendered):
                changed += 1
                print(f"Wrote {path.relative_to(ROOT)}")
        print(f"Updated {changed} of {len(generated)} site files.")

    if args.check_links:
        errors = check_site(args.output_dir or SITE_DIR, dict(generated) if checking else None)
        if errors:
            print(*errors, sep="\n", file=sys.stderr)
            return 1
        print("Local links and bilingual review bundles verified.")
    if args.check_topic:
        print(
            f"Topic bilingual site check passed ({len(outputs)} doc/redirect pages synced; "
            f"{len(volatile_outputs)} volatile global pages verified in isolation)."
        )
    elif args.check:
        print(f"Bilingual site sync check passed ({len(tracked)} generated pages up to date).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
