#!/usr/bin/env python3
"""Dual-format PRC statutory parser and mechanical auditor.

Supports:
1. single_md: LawRefBook/Laws single markdown files (corpus/*.md)
2. per_article_dir: lexifina/china-law per-article directories (第001条.md, ...)

Follows PRC 《立法技术规范（试行）》 conventions:
- 增设条文保留完整条号，例如“第十七条之一”紧接“第十七条”。
- Paragraphs (款) are top-level prose blocks within an article.
- Numbered items (项: （一） or (一), ...) belong to the immediately preceding paragraph (款).
"""

from __future__ import annotations

import pathlib
import re
from dataclasses import dataclass, field
from itertools import chain
from typing import Dict, Iterator, List, Mapping, Optional, Tuple, Union

from civil_sources import civil_section_headings, civil_self_scopes


CN_DIGITS = {
    "零": 0,
    "〇": 0,
    "一": 1,
    "二": 2,
    "两": 2,
    "三": 3,
    "四": 4,
    "五": 5,
    "六": 6,
    "七": 7,
    "八": 8,
    "九": 9,
}

CN_UNITS = {
    "十": 10,
    "百": 100,
    "千": 1000,
    "万": 10000,
}


def parse_cn_numeral(s: str) -> Optional[int]:
    """Parse Chinese numerals such as 一, 十, 二十, 一百零一, 一千一百一十九."""
    s = s.strip()
    if not s:
        return None
    if s.isdigit():
        return int(s)

    total = 0
    section = 0
    number = 0
    saw_any = False

    for ch in s:
        if ch in CN_DIGITS:
            number = CN_DIGITS[ch]
            saw_any = True
        elif ch in CN_UNITS:
            saw_any = True
            unit = CN_UNITS[ch]
            if unit == 10000:
                section = (section + number) * unit
                total += section
                section = 0
                number = 0
            else:
                if number == 0:
                    number = 1
                section += number * unit
                number = 0
        else:
            return None

    if not saw_any:
        return None
    return total + section + number


@dataclass(frozen=True, order=True)
class ArticleId:
    """Keep the printed dotted component verbatim, including leading zeroes."""
    base: int
    suffix: int = 0
    dot: str = ""

    def __post_init__(self) -> None:
        if self.base <= 0 or self.suffix < 0:
            raise ValueError("条号的基本号须为正数，后缀须为非负数")
        if self.dot and (self.suffix or not re.fullmatch(r"[0-9]+", self.dot)):
            raise ValueError("点号条文不能带增设后缀，点后须为数字")

    def __str__(self) -> str:
        if self.dot:
            return f"{self.base}.{self.dot}"
        return f"{self.base}_{self.suffix}" if self.suffix else str(self.base)


ArticleNumber = Union[int, ArticleId]


def article_parts(number: ArticleNumber) -> tuple[int, int]:
    if isinstance(number, ArticleId):
        if number.dot:
            raise ValueError(f"点号条文不能投影为普通条号：{number}")
        return number.base, number.suffix
    return number, 0


def lean_article_id(number: ArticleNumber) -> str:
    """Emit the unified typed article identity without legacy sentinel syntax."""
    if isinstance(number, ArticleId) and number.dot:
        return f'(.dotted {number.base} "{number.dot}")'
    base, suffix = article_parts(number)
    if base == 0:
        return "ArticleId.body"
    return f"(.inserted {base} {suffix})" if suffix else f"(.ordinary {base})"


def lean_section_components(number: ArticleNumber) -> tuple[int, str, str]:
    """Compatibility Sec fields and a collision-free Lean identifier component.

    Old numbered skeletons retain their exact generated spelling; a dotted
    article uses a typed extension, never the legacy numeric suffix.
    """
    if isinstance(number, ArticleId) and number.dot:
        return number.base, f'(.dotted "{number.dot}" (by decide))', f"{number.base}_dot_{number.dot}"
    base, suffix = article_parts(number)
    return base, str(suffix), f"{base}_{suffix}" if suffix else str(base)


def article_sort_key(number: ArticleNumber) -> tuple[int, int, str]:
    """Stable report ordering only. Never infer adjacency from this key."""
    if isinstance(number, ArticleId):
        return number.base, number.suffix, number.dot
    return number, 0, ""


def article_label(number: ArticleNumber) -> str:
    if isinstance(number, ArticleId) and number.dot:
        return f"第{number}条"
    base, suffix = article_parts(number)
    return f"第{base}条之{suffix}" if suffix else f"第{base}条"


NUMERAL = r"[零〇一二三四五六七八九十百千万两0-9]+"
DOTTED = r"[1-9][0-9]*\.[0-9]+"
ARTICLE_LABEL = rf"第(?:{DOTTED}条(?!之{NUMERAL})|{NUMERAL}条(?:之{NUMERAL})?)"
ARTICLE_LABEL_RE = re.compile(rf"第(?:({NUMERAL})条(?:之({NUMERAL}))?|({DOTTED})条)")
ARTICLE_RE = re.compile(rf"^(?P<label>{ARTICLE_LABEL})(?:\s+(?P<body>.*))?$")
ENUMERATED_PROVISION_RE = re.compile(r"^(?P<label>[一二三四五六七八九十]+)、\s*\S.*$")


def parse_article_identity(label: str) -> ArticleId:
    match = ARTICLE_LABEL_RE.fullmatch(label)
    if not match:
        raise ValueError(f"条号格式无效：{label}")
    if match.group(3):
        part, dot = match.group(3).split(".")
        return ArticleId(int(part), dot=dot)
    base = parse_cn_numeral(match.group(1))
    if not base:
        raise ValueError(f"条号中的基本条号无效：{label}")
    if match.group(2) is None:
        return ArticleId(base)
    suffix = parse_cn_numeral(match.group(2))
    if not suffix:
        raise ValueError(f"条号中的增设后缀无效：{label}")
    return ArticleId(base, suffix)


def parse_article_label(label: str) -> ArticleNumber:
    """Keep ordinary integer keys for callers of the legacy article map."""
    number = parse_article_identity(label)
    return number if number.suffix or number.dot else number.base


ITEM_RE = re.compile(r"^(?:（([一二三四五六七八九十百零]+)）|\(([一二三四五六七八九十百零]+)\))")
SUBITEM_RE = re.compile(r"^(?:\d+[．.](?!\d)|\d+、|（\d+）)")
HEADING_RE = re.compile(r"^#{1,6}\s+")
APPENDIX_STOP_RE = re.compile(r"^(?:#{1,6}\s*)?(?:个人所得税税率表[一二]|附表|附件|附录)(?:[一二三四五六七八九十0-9\s（(：:]|$)")
# Only a single marker after terminal punctuation is unambiguous. Preserve repeated markers.
TRAILING_EDITORIAL_END_RE = re.compile(r"(?<=[。！？])[ \t\u00a0\u3000]*（完）$")
NOT_XIANGDANG_YU_RE = re.compile(r"相当(?!于)")
SECTION_HEADINGS = civil_section_headings()
# Number of unnumbered continuation blocks under a printed item in a pinned edition.
ITEM_CONTINUATION_COUNTS = {
    # Art. 5(i) has four tier blocks. The final month-count sentence applies to both items.
    ("enterprise_pension_survivor_measures", 5, 1, 1): 4,
    # The unnumbered rate schedule belongs to Art. 14(ii), before Art. 14(iii).
    ("litigation_fee_measures", 14, 1, 2): 1,
}


OPEN_TEXTURE_RULES: List[Tuple[str, List[str]]] = [
    ("indeterminateStandard", ["其他情形", "其他人员", "其他原因", "其他合法", "重大误解", "客观情况发生重大变化", "难以确定"]),
    ("discretionaryMay", ["可以", "酌情", "视情况"]),
    ("fairnessOrGoodFaith", ["诚实信用", "公平", "显失公平", "应当遵循合法、公平"]),
    ("severityThreshold", ["情节严重", "情节恶劣", "明显不当", "重大损害", "严重违反", "严重影响", "严重失职", "虐待", "遗弃"]),
    ("reasonableScope", ["合理", "适当", "必要限度", "相当", "及时"]),
    ("publicOrderGoodMorals", ["公序良俗", "社会公共利益", "公共利益", "道德"]),
]


@dataclass
class Paragraph:
    para_no: int  # 1-indexed
    text: str
    items: List[str] = field(default_factory=list)
    line_no: int = 0


@dataclass
class Article:
    law_id: str
    article_no: ArticleNumber
    header_raw: str
    paragraphs: List[Paragraph]
    open_texture: List[str]
    source_file: str
    line_no: int

    @property
    def reserved(self) -> bool:
        return self.full_text == "保留"

    @property
    def full_text(self) -> str:
        parts = []
        for p in self.paragraphs:
            parts.append(p.text)
            parts.extend(p.items)
        return "\n".join(parts)


@dataclass
class ExtractedRef:
    source_law_id: str
    source_article: ArticleNumber
    source_para: int
    target_law_id: str
    target_article: ArticleNumber
    target_para: Optional[int]  # None means whole article
    words: str
    is_external: bool = False
    resolved: bool = True
    resolution_note: str = ""
    occurrence_count: int = 1


def child_paths(article: Article) -> list[list[int]]:
    """Read item and subitem numbers as printed within the paragraph."""
    paths = []
    for para in article.paragraphs:
        for item in para.items:
            lines = item.splitlines()
            label = ITEM_RE.match(lines[0])
            ordinal = parse_cn_numeral(label.group(1) or label.group(2)) if label else None
            if ordinal is None or ordinal < 1:
                raise ValueError(f"Invalid item label in {article.law_id}: {lines[0]}")
            prefix = [para.para_no, ordinal]
            paths.append(prefix)
            for line in lines[1:]:
                sub = SUBITEM_RE.match(line)
                if sub:
                    number = int(re.search(r"\d+", sub.group(0)).group())
                    paths.append([*prefix, number])
    return paths


def detect_open_texture(text: str) -> List[str]:
    """Return lexical review hints; untagged language can also raise borderline cases."""
    tags: List[str] = []
    for tag, keywords in OPEN_TEXTURE_RULES:
        matched = False
        for kw in keywords:
            if kw == "相当":
                if NOT_XIANGDANG_YU_RE.search(text):
                    matched = True
                    break
            elif kw in text:
                matched = True
                break
        if matched:
            tags.append(tag)
    return tags


def strip_trailing_editorial_end_marker(articles: List[Article]) -> List[Article]:
    """Strip non-statutory trailing `（完）` after terminal punctuation on the final article only."""
    if not articles or not articles[-1].paragraphs:
        return articles
    final_art = articles[-1]
    final_para = final_art.paragraphs[-1]
    if final_para.items:
        stripped = TRAILING_EDITORIAL_END_RE.sub("", final_para.items[-1])
        if stripped != final_para.items[-1]:
            final_para.items[-1] = stripped
            final_art.open_texture = detect_open_texture(final_art.full_text)
    else:
        stripped = TRAILING_EDITORIAL_END_RE.sub("", final_para.text)
        if stripped != final_para.text:
            final_para.text = stripped
            final_art.open_texture = detect_open_texture(final_art.full_text)
    return articles


def _section_heading_lines(
    law_id: str,
    documents: List[Tuple[pathlib.Path, List[str]]],
    *,
    require_all: bool,
) -> set[Tuple[pathlib.Path, int]]:
    """Validate exact headings before excluding them from article structure.

    Whole-source Markdown must contain every configured heading. Per-article
    exports may omit document divisions, but any included heading must be unique
    and immediately precede its recorded article, including across file boundaries.
    """
    expected = SECTION_HEADINGS.get(law_id, {})
    if not expected:
        return set()
    targets = {text: parse_article_identity(label) for text, label in expected.items()}
    body = []
    for path, lines in documents:
        start = next((i + 1 for i, line in enumerate(lines) if "<!-- INFO END -->" in line), 0)
        for index in range(start, len(lines)):
            line = lines[index].strip()
            if line:
                printed = line.lstrip("#").strip() if HEADING_RE.match(line) else line
                body.append((path, index, printed))
    excluded = set()
    for text, target in targets.items():
        matches = [i for i, (_, _, printed) in enumerate(body) if printed == text]
        if len(matches) != 1:
            if not matches and not require_all:
                continue
            raise ValueError(f"{law_id}: section heading {text!r} occurs {len(matches)} times")
        at = matches[0]
        following = ARTICLE_RE.fullmatch(body[at + 1][2]) if at + 1 < len(body) else None
        if following is None or parse_article_identity(following["label"]) != target:
            raise ValueError(f"{law_id}: section heading {text!r} must immediately precede {expected[text]}")
        excluded.add(body[at][:2])
    return excluded


def parse_single_markdown(
    law_id: str,
    path: pathlib.Path,
    rel_source: str,
    *,
    source_bytes: bytes | None = None,
    enumerated: bool = False,
) -> List[Article]:
    """Parse numbered provisions, retaining labels like 一、 on enumerated notices."""
    raw = path.read_text(encoding="utf-8") if source_bytes is None else source_bytes.decode("utf-8")
    lines = raw.splitlines()
    section_headings = _section_heading_lines(law_id, [(path, lines)], require_all=True)
    start_idx = 0
    for i, ln in enumerate(lines):
        if "<!-- INFO END -->" in ln:
            start_idx = i + 1
            break

    articles: List[Article] = []
    cur_art: Optional[Article] = None
    cur_para: Optional[Paragraph] = None
    item_continuations = 0

    for idx in range(start_idx, len(lines)):
        line_no = idx + 1
        stripped = lines[idx].strip()
        if not stripped:
            continue
        if item_continuations:
            if not cur_para or ARTICLE_RE.match(stripped) or ITEM_RE.match(stripped):
                raise ValueError(f"{law_id}:{line_no}: missing an item continuation block")
            cur_para.items[-1] += "\n" + stripped
            item_continuations -= 1
            continue
        if (path, idx) in section_headings:
            continue
        if APPENDIX_STOP_RE.match(stripped):
            break
        heading_stripped = stripped.lstrip("#").strip() if HEADING_RE.match(stripped) else stripped
        m = (ENUMERATED_PROVISION_RE if enumerated else ARTICLE_RE).match(heading_stripped)
        if m:
            if enumerated:
                art_no = parse_cn_numeral(m["label"])
                if art_no != len(articles) + (2 if cur_art is not None else 1):
                    raise ValueError(f"{law_id}: nonconsecutive provision at {path}:{line_no}")
            else:
                art_no = parse_article_label(m["label"])
            if cur_art is not None:
                cur_art.open_texture = detect_open_texture(cur_art.full_text)
                articles.append(cur_art)

            first_body = heading_stripped if enumerated else (m["body"] or "").strip()
            # The Measures print a parenthesized caption on every article heading.
            caption = law_id == "shanghai_resident_pension_measures"
            header = m["label"] + "、" if enumerated else m["label"]
            if caption:
                if not re.fullmatch(r"（[^（）]+）", first_body):
                    raise ValueError(f"{law_id}: missing article caption at line {line_no}")
                header, first_body = heading_stripped, ""
            paras: List[Paragraph] = []
            cur_para = None
            if first_body:
                cur_para = Paragraph(para_no=1, text=first_body, line_no=line_no)
                paras.append(cur_para)
            cur_art = Article(
                law_id=law_id,
                article_no=art_no,
                header_raw=header,
                paragraphs=paras,
                open_texture=[],
                source_file=rel_source,
                line_no=line_no,
            )
            continue

        if HEADING_RE.match(stripped):
            continue

        if cur_art is None:
            continue

        if item := ITEM_RE.match(stripped):
            if cur_para is None:
                cur_para = Paragraph(para_no=1, text=stripped, line_no=line_no)
                cur_art.paragraphs.append(cur_para)
            else:
                cur_para.items.append(stripped)
                item_no = parse_cn_numeral(item.group(1) or item.group(2))
                item_continuations = ITEM_CONTINUATION_COUNTS.get(
                    (law_id, cur_art.article_no, cur_para.para_no, item_no), 0
                )
        elif SUBITEM_RE.match(stripped):
            if cur_para is None:
                cur_para = Paragraph(para_no=1, text=stripped, line_no=line_no)
                cur_art.paragraphs.append(cur_para)
            elif cur_para.items:
                cur_para.items[-1] += "\n" + stripped
            else:
                cur_para.text += "\n" + stripped
        else:
            next_para_no = len(cur_art.paragraphs) + 1
            cur_para = Paragraph(para_no=next_para_no, text=stripped, line_no=line_no)
            cur_art.paragraphs.append(cur_para)

    if item_continuations:
        raise ValueError(f"{law_id}: missing item continuation blocks at end of file")
    if cur_art is not None:
        cur_art.open_texture = detect_open_texture(cur_art.full_text)
        articles.append(cur_art)
    if enumerated and not articles:
        raise ValueError(f"{law_id}: no enumerated provisions in {path}")

    return strip_trailing_editorial_end_marker(articles)


def parse_unnumbered_reply(
    law_id: str, path: pathlib.Path, rel_source: str, *, multiline: bool = False,
) -> List[Article]:
    """Keep explicit 一、二、 blocks without fabricating an official article number."""
    return parse_unnumbered_sections(law_id, path, rel_source, notice=False, multiline=multiline)


def parse_unnumbered_notice(law_id: str, path: pathlib.Path, rel_source: str) -> List[Article]:
    """Keep numbered sections and their （一） items under an unnumbered notice body."""
    return parse_unnumbered_sections(law_id, path, rel_source, notice=True, multiline=True)


def parse_unnumbered_signed_notice(law_id: str, path: pathlib.Path, rel_source: str) -> List[Article]:
    """Index numbered parts of a signed notice without assigning statutory article numbers."""
    lines = path.read_text(encoding="utf-8").splitlines()
    markers = [i for i, line in enumerate(lines) if line.strip() == "<!-- INFO END -->"]
    if len(markers) != 1:
        raise ValueError(f"Expected one metadata end marker in {path}")
    body = [(i, line.strip()) for i, line in enumerate(lines, 1)
            if i > markers[0] + 1 and line.strip()]
    if (len(body) < 4 or not re.fullmatch(r"[0-9]{4}年[0-9]{1,2}月[0-9]{1,2}日", body[-1][1])
            or not re.fullmatch(r"[\u4e00-\u9fff]+", body[-2][1])):
        raise ValueError(f"Missing issuer and date at end of notice in {path}")
    paras: List[Paragraph] = []
    for i, line in body[:-2]:
        heading = re.match(r"^([一二三四五六七八九十]+)、", line)
        if heading:
            number = parse_cn_numeral(heading.group(1))
            if number != len(paras) + 1:
                raise ValueError(f"Nonconsecutive notice part in {path}:{i}")
            paras.append(Paragraph(number, line, line_no=i))
        elif paras:
            paras[-1].text += "\n" + line
    if not paras or any("\n" not in p.text for p in paras):
        raise ValueError(f"Missing notice part or body in {path}")
    article = Article(law_id, 0, "通知正文（无条号）", paras, [], rel_source, paras[0].line_no)
    article.open_texture = detect_open_texture(article.full_text)
    return [article]


def parse_unnumbered_sections(
    law_id: str, path: pathlib.Path, rel_source: str, *, notice: bool = False, multiline: bool = False,
) -> List[Article]:
    """Keep explicit 一、二、 blocks without fabricating an official article number.

    Notices can span multiple prose blocks and optional （一） items per section.
    Trailing issuer(s) + date lines (when both match) are omitted from section text.
    """
    lines = path.read_text(encoding="utf-8").splitlines()
    markers = [i for i, line in enumerate(lines) if line.strip() == "<!-- INFO END -->"]
    if len(markers) != 1:
        raise ValueError(f"Expected one metadata end marker in {path}")
    body = [(i, raw.strip()) for i, raw in enumerate(lines[markers[0] + 1:], markers[0] + 2) if raw.strip()]
    if (
        notice
        and len(body) >= 4
        and re.fullmatch(r"[0-9]{4}年[0-9]{1,2}月[0-9]{1,2}日", body[-1][1])
        and re.fullmatch(r"[\u4e00-\u9fff]+", body[-2][1])
    ):
        # The Beijing notice prints its two issuing authorities on separate lines.
        joint = [line for _, line in body[-3:-1]] == ["北京市人力资源和社会保障局", "北京市财政局"]
        body = body[:-3] if joint else body[:-2]
    paras: List[Paragraph] = []
    for i, line in body:
        m = re.match(r"^([一二三四五六七八九十]+)、", line)
        if m:
            number = parse_cn_numeral(m.group(1))
            # The pinned 2018 tax notice is a Part IV excerpt. Keep its original path.
            first = 4 if law_id == "iit_transition_notice" else 1
            if number != first + len(paras):
                raise ValueError(f"Nonconsecutive document section in {path}:{i}")
            paras.append(Paragraph(number, line, line_no=i))
        elif paras:
            if not (notice or multiline):
                raise ValueError(f"Unscoped text after reply sections in {path}:{i}")
            section = paras[-1]
            item = ITEM_RE.match(line) if notice else None
            if item:
                number = parse_cn_numeral(item[1] or item[2])
                if number != len(section.items) + 1:
                    raise ValueError(f"Nonconsecutive notice item in {path}:{i}")
                section.items.append(line)
            elif section.items:
                section.items[-1] += "\n" + line
            else:
                section.text += "\n" + line
        # The named addressee and preamble remain in the source text.
    if not paras:
        raise ValueError(f"No numbered sections in {path}")
    header = "通知正文（无条号）" if notice else ("规范正文（无条号）" if multiline else "批复正文（无条号）")
    article = Article(law_id, 0, header, paras, [], rel_source, paras[0].line_no)
    article.open_texture = detect_open_texture(article.full_text)
    return [article]


def parse_unnumbered_decision(law_id: str, path: pathlib.Path, rel_source: str) -> List[Article]:
    """Index unnumbered decision prose as one body, not invented 第…条 labels."""
    lines = path.read_text(encoding="utf-8").splitlines()
    markers = [i for i, line in enumerate(lines) if line == "<!-- INFO END -->"]
    if len(markers) != 1:
        raise ValueError(f"Expected one metadata end marker in {path}")
    paras = []
    for i, line in enumerate(lines[markers[0] + 1:], markers[0] + 2):
        if APPENDIX_STOP_RE.match(line):
            break
        stripped = line.strip()
        if stripped and not stripped.startswith("#"):
            paras.append(Paragraph(len(paras) + 1, line, line_no=i))
    if not paras:
        raise ValueError(f"No decision body in {path}")
    article = Article(law_id, 0, "决定正文（无条号）", paras, [], rel_source, paras[0].line_no)
    article.open_texture = detect_open_texture(article.full_text)
    return strip_trailing_editorial_end_marker([article])


UNNUMBERED_PARSERS = {
    "unnumbered_reply": parse_unnumbered_reply,
    "unnumbered_sections": lambda lid, p, rel: parse_unnumbered_reply(lid, p, rel, multiline=True),
    "unnumbered_notice": parse_unnumbered_notice,
    "unnumbered_signed_notice": parse_unnumbered_signed_notice,
    "unnumbered_decision": parse_unnumbered_decision,
}


def is_china_law_article_filename(name: str) -> bool:
    """Return True iff top-level relative filename `name` is a lexifina/china-law article file."""
    if "/" in name or "\\" in name or not name.endswith(".md"):
        return False
    stem = name[:-3]
    if not stem.startswith("第") or "条" not in stem:
        return False
    return stem.endswith("条") or bool(ARTICLE_LABEL_RE.fullmatch(stem))


def china_law_article_paths(dir_path: pathlib.Path) -> List[pathlib.Path]:
    """List the article files consumed from a lexifina/china-law directory."""
    return sorted(
        (p for p in dir_path.glob("第*条*.md")
         if p.is_file() and is_china_law_article_filename(p.name)),
        key=lambda p: (0, *article_sort_key(parse_article_label(p.stem)))
        if ARTICLE_LABEL_RE.fullmatch(p.stem) else (1, 0, 0, p.name),
    )


def parse_china_law_dir(
    law_id: str,
    dir_path: pathlib.Path,
    rel_root: Optional[pathlib.Path] = None,
    *,
    verified_bytes: Optional[Mapping[str, bytes]] = None,
) -> List[Article]:
    """Parse a lexifina/china-law per-article directory (第001条.md, ...)."""
    articles = _parse_ordered_articles(law_id, dir_path, rel_root, verified_bytes=verified_bytes)
    return strip_trailing_editorial_end_marker(articles)


def _parse_ordered_articles(
    law_id: str,
    dir_path: pathlib.Path,
    rel_root: Optional[pathlib.Path],
    *,
    verified_bytes: Optional[Mapping[str, bytes]] = None,
) -> List[Article]:
    dir_rel_prefix: Optional[str] = None
    if rel_root is not None and dir_path.is_relative_to(rel_root):
        rel_dir = dir_path.relative_to(rel_root).as_posix()
        dir_rel_prefix = "" if rel_dir == "." else f"{rel_dir}/"

    def _rel_for(art_file: pathlib.Path) -> str:
        if dir_rel_prefix is not None:
            return f"{dir_rel_prefix}{art_file.name}"
        return art_file.as_posix()

    if verified_bytes is not None:
        if not isinstance(verified_bytes, Mapping):
            raise ValueError("verified_bytes must be a mapping of relative path to verified bytes")
        if rel_root is not None and dir_rel_prefix is None:
            raise ValueError(
                f"Verified article directory {dir_path} is not relative to rel_root {rel_root}"
            )
        for candidate in dir_path.glob("第*条*.md"):
            if candidate.is_symlink() and is_china_law_article_filename(candidate.name):
                raise ValueError(
                    f"Symlinked article file not allowed with verified_bytes: {_rel_for(candidate)}"
                )
        article_paths = china_law_article_paths(dir_path)
        enumerated_keys = {_rel_for(p) for p in article_paths}
        verified_keys = set(verified_bytes.keys())
        unverified = sorted(enumerated_keys - verified_keys)
        missing = sorted(verified_keys - enumerated_keys)
        if unverified or missing:
            details = []
            if unverified:
                details.append(f"unverified={unverified[:5]}")
            if missing:
                details.append(f"missing={missing[:5]}")
            raise ValueError(
                f"Verified article snapshot mismatch for {dir_path}: {', '.join(details)}"
            )
        documents = []
        for p in article_paths:
            rel_path = _rel_for(p)
            raw = verified_bytes[rel_path]
            if not isinstance(raw, (bytes, bytearray)):
                raise ValueError(f"verified_bytes[{rel_path!r}] must be bytes")
            documents.append((p, raw.decode("utf-8").splitlines()))
    else:
        documents = [
            (p, p.read_text(encoding="utf-8").splitlines())
            for p in china_law_article_paths(dir_path)
        ]
    section_headings = _section_heading_lines(law_id, documents, require_all=False)

    articles: List[Article] = []
    for art_file, lines in documents:
        rel_path = _rel_for(art_file)
        start_idx = 0
        for idx, ln in enumerate(lines):
            if "<!-- INFO END -->" in ln:
                start_idx = idx + 1
                break

        art_no: Optional[ArticleNumber] = None
        header_raw = ""
        header_line_no = 1
        paras: List[Paragraph] = []
        cur_para: Optional[Paragraph] = None

        for idx in range(start_idx, len(lines)):
            line_no = idx + 1
            stripped = lines[idx].strip()
            if not stripped:
                continue
            if (art_file, idx) in section_headings:
                continue
            if APPENDIX_STOP_RE.match(stripped):
                break
            title = ARTICLE_RE.match(stripped.lstrip("#").strip())
            if title:
                if art_no is not None:
                    raise ValueError(f"{rel_path}:{line_no}: expected one article per Markdown file")
                header_raw = title["label"]
                art_no = parse_article_label(header_raw)
                header_line_no = line_no
                first_body = (title["body"] or "").strip()
                if first_body:
                    cur_para = Paragraph(para_no=1, text=first_body, line_no=line_no)
                    paras.append(cur_para)
                continue

            if art_no is None or HEADING_RE.match(stripped):
                continue

            if ITEM_RE.match(stripped):
                if cur_para is None:
                    cur_para = Paragraph(para_no=1, text=stripped, line_no=line_no)
                    paras.append(cur_para)
                else:
                    cur_para.items.append(stripped)
            elif SUBITEM_RE.match(stripped):
                if cur_para is None:
                    cur_para = Paragraph(para_no=1, text=stripped, line_no=line_no)
                    paras.append(cur_para)
                elif cur_para.items:
                    cur_para.items[-1] += "\n" + stripped
                else:
                    cur_para.text += "\n" + stripped
            else:
                cur_para = Paragraph(para_no=len(paras) + 1, text=stripped, line_no=line_no)
                paras.append(cur_para)

        if art_no is None:
            raise ValueError(f"文件 {art_file} 中缺少条号")
        if ARTICLE_LABEL_RE.fullmatch(art_file.stem) and parse_article_label(art_file.stem) != art_no:
            raise ValueError(f"正文条号 {header_raw} 与文件名 {art_file.name} 不一致")
        art = Article(
            law_id=law_id,
            article_no=art_no,
            header_raw=header_raw,
            paragraphs=paras,
            open_texture=[],
            source_file=rel_path,
            line_no=header_line_no,
        )
        art.open_texture = detect_open_texture(art.full_text)
        articles.append(art)
    return sorted(articles, key=lambda art: article_sort_key(art.article_no))


# Regexes for Chinese statutory cross-references
SELF_SCOPE_MAP = {
    "administrative_penalty_law": "本法",
    "legal_aid_law": "本法",
    "consumer_protection_law": "本法",
    "consumer_protection_impl": "本条例",
    "legislation_law": "本法",
    "labor_law": "本法",
    "labor_contract_law": "本法",
    "labor_contract_law_impl": "本条例",
    "collective_contract_rules": "本规定",
    "labor_dispatch_interim_rules": "本规定",
    "labor_arbitration_law": "本法",
    "migrant_worker_wage_payment_regulation": "本条例",
    "income_tax_law": "本法",
    "income_tax_impl": "本条例",
    "road_traffic_safety_law": "本法",
    "road_traffic_safety_law_impl": "本条例",
    "civil_code_succession_interp1": "本解释",
    "enterprise_bankruptcy_law": "本法",
    "bankruptcy_interp2": "本规定",
    "online_judicial_auction": "本规定",
    "bankruptcy_pending_cases": "本规定",
    "company_law": "本法",
    "criminal_law_general": {"本法", "本编"},
    "labor_dispute_interp1": "本解释",
    "labor_dispute_interp2": "本解释",
    "trade_union_law_interp": "本解释",
    "work_injury_admin_interp": "本规定",
    "public_institution_personnel_interp": "本规定",
    "beneficial_ownership_measures": "本办法",
    "enterprise_annuity_measures": "本办法",
    "investor_suitability_measures": "本办法",
}

SELF_SCOPE_MAP.update(civil_self_scopes())
SELF_SCOPE_WORDS = {"本法", "本条例", "本编", "本解释", "本规定", "本办法"}

CROSS_STATUTE_PREFIXES = {
    "行政处罚法": "administrative_penalty_law",
    "法律援助法": "legal_aid_law",
    "消费者权益保护法": "consumer_protection_law",
    "企业破产法": "enterprise_bankruptcy_law",
    "劳动法": "labor_law",
    "劳动合同法实施条例": "labor_contract_law_impl",
    "劳动合同法": "labor_contract_law",
    "集体合同规定": "collective_contract_rules",
    "劳务派遣暂行规定": "labor_dispatch_interim_rules",
    "劳动争议调解仲裁法": "labor_arbitration_law",
    "调解仲裁法": "labor_arbitration_law",
    "保障农民工工资支付条例": "migrant_worker_wage_payment_regulation",
    "个人所得税法": "income_tax_law",
    "道路交通安全法": "road_traffic_safety_law",
    "道路交通安全法实施条例": "road_traffic_safety_law_impl",
    "公司法": "company_law",
    "民法典": "civil_code",
    "刑法": "criminal_law_general",
    "最高人民法院关于审理劳动争议案件适用法律问题的解释（一）": "labor_dispute_interp1",
    "最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释": "civil_code_security_interp",
    "最高人民法院关于审理人身损害赔偿案件适用法律若干问题的解释": "personal_injury_interp",
}

# Civil Code numbering is global across books. A whole-code citation may reach
# another loaded book, whereas 本编 must remain within the source book. Missing
# books are external coverage, but missing articles in a loaded book are errors.
CIVIL_CODE_BOOK_RANGES = {
    "civil_code_general": (1, 204),
    "civil_code_property": (205, 462),
    "civil_code_contracts": (463, 988),
    "civil_code_personality": (989, 1039),
    "civil_code_family": (1040, 1118),
    "civil_code_succession": (1119, 1163),
    "civil_code_tort": (1164, 1258),
}
SELF_SCOPE_MAP.update({book: {"本编", "本法"} for book in CIVIL_CODE_BOOK_RANGES})
# Articles 1259-1260 are supplementary provisions, outside the seven books.
CIVIL_CODE_SUPPLEMENTARY = "civil_code_supplementary"
SELF_SCOPE_MAP[CIVIL_CODE_SUPPLEMENTARY] = "本法"
CIVIL_CODE_PARTS = {*CIVIL_CODE_BOOK_RANGES, CIVIL_CODE_SUPPLEMENTARY}


def civil_code_target(article_no: int) -> str:
    for book_id, (first, last) in CIVIL_CODE_BOOK_RANGES.items():
        if first <= article_no <= last:
            return book_id
    if 1259 <= article_no <= 1260:
        return CIVIL_CODE_SUPPLEMENTARY
    return "civil_code"


STATUTE_NAMES = "|".join(
    re.escape(name)
    for name in sorted(SELF_SCOPE_WORDS | CROSS_STATUTE_PREFIXES.keys(), key=len, reverse=True)
)
PARAGRAPH_LABEL = rf"第{NUMERAL}款"
CITATION_JOINER = r"(?:、|和|或者|以及|及)"
# Consume item qualifiers so that a following article in the same statutory citation
# remains in scope. The generated reference records its article or explicit paragraph.
ITEM_LABEL = rf"第(?:{NUMERAL}|（{NUMERAL}）|\({NUMERAL}\))项"
ITEM_RANGE = rf"{ITEM_LABEL}(?:至{ITEM_LABEL})?"
ITEM_CHAIN = rf"(?:{ITEM_RANGE}(?:{CITATION_JOINER}{ITEM_RANGE})*)?"
ARTICLE_CLAUSE = rf"{ARTICLE_LABEL}(?:至{ARTICLE_LABEL})?(?:{PARAGRAPH_LABEL})?{ITEM_CHAIN}"
CLAUSE_GROUP_RE = re.compile(
    rf"《?(?:中华人民共和国)?(?P<statute>{STATUTE_NAMES}|本规则(?=第{DOTTED}条))》?(?:（(?P<document_number>法释〔[0-9]{{4}}〕[0-9]+号)）)?"
    rf"(?P<chain>{ARTICLE_CLAUSE}(?:{CITATION_JOINER}(?:{ARTICLE_CLAUSE}|{PARAGRAPH_LABEL}{ITEM_CHAIN}))*)"
)
# The traffic regulation uses unqualified article numbers after these verbs
# when referring to its own registration or junction rules.
TRAFFIC_IMPL_LOCAL_REF_RE = re.compile(rf"(?:按照|遵守)(?P<chain>{ARTICLE_CLAUSE})")
CHAIN_TOKEN_RE = re.compile(
    rf"(?P<start>{ARTICLE_LABEL})(?:至(?P<end>{ARTICLE_LABEL}))?(?:第(?P<para>{NUMERAL})款)?"
    rf"|第(?P<para_only>{NUMERAL})款"
)
THIS_ART_PARA_RE = re.compile(
    rf"本条(第[零〇一二三四五六七八九十]+款(?:{CITATION_JOINER}第[零〇一二三四五六七八九十]+款)*)"
)
PARA_ONLY_RE = re.compile(r"第([零〇一二三四五六七八九十]+)款")
PREV_PARA_RE = re.compile(r"前款")
PREV_PARAS_RE = re.compile(rf"前({NUMERAL})款")
PREV_ART_RE = re.compile(r"前条(?:第([零〇一二三四五六七八九十]+)款)?")


def article_range(
    start: ArticleNumber, end: ArticleNumber, last_suffix: Dict[int, int],
) -> Iterator[ArticleNumber]:
    """按法定顺序列出起止条号和中间的全部条号，包括语料中缺失的条号。"""
    first_base, first_suffix = article_parts(start)
    end_base, end_suffix = article_parts(end)
    if (first_base, first_suffix) > (end_base, end_suffix):
        raise ValueError(f"引用区间的起始条号大于结束条号：{article_label(start)}至{article_label(end)}")
    for base in range(first_base, end_base + 1):
        first = first_suffix if base == first_base else 0
        last = end_suffix if base == end_base else max(first, last_suffix.get(base, 0))
        for suffix in range(first, last + 1):
            yield ArticleId(base, suffix) if suffix else base


@dataclass(frozen=True)
class Coverage:
    """Independently checked heading sequence for one corpus edition and span."""
    corpus: str
    scope: str
    headings: tuple[ArticleNumber, ...]
    unused: frozenset[ArticleNumber] = frozenset()
    inactive: frozenset[ArticleNumber] = frozenset()


class ArticleMap(dict):
    """One source span. Losing the evidence (e.g. by slicing) fails closed."""

    def __init__(self, articles: list[Article], scope: str, coverage: Coverage | None = None,
                 reason: str = "未核验覆盖"):
        super().__init__((a.article_no, a) for a in articles)
        if len(self) != len(articles):
            raise ValueError("同一作用域内条号重复")
        self.scope = scope
        self.coverage = coverage
        self.reason = reason

    def coverage_error(self, corpus: str) -> str:
        evidence = self.coverage
        if evidence is None:
            return self.reason or "未核验覆盖"
        if not corpus or not self.scope or evidence.scope != self.scope or evidence.corpus != corpus:
            return "版本或作用域不符"
        if any(a.law_id != corpus or a.article_no != k for k, a in self.items()):
            return "版本或条号不符"
        if (tuple(self) != evidence.headings or not self.keys().isdisjoint(evidence.unused)
                or not evidence.inactive.issubset(self)):
            return "解析缺口或顺序不符"
        return ""

    def lookup(self, corpus: str, number: ArticleNumber) -> str:
        article = self.get(number)
        if article and article.law_id == corpus:
            return "reserved" if article.reserved else "present"
        if self.coverage and self.coverage.corpus == corpus and self.coverage.scope == self.scope:
            if number in self.coverage.headings:
                return "gap"
        if not self.coverage_error(corpus) and number in self.coverage.unused:
            return "unused"
        return "unknown"

    def predecessors(self, corpus: str, *, live_only: bool = False) -> dict:
        if self.coverage_error(corpus):
            return {}
        result = {}
        previous = None
        for number, article in self.items():
            if previous is not None:
                result[number] = previous
            if not live_only or (article.paragraphs and not article.reserved
                                 and number not in self.coverage.inactive):
                previous = number
        return result


# Existing complete, checksum-pinned single-file editions with relative citations.
# The inventory is an independent import check, not a rule for inferring adjacency.
PINNED_SPANS = {**CIVIL_CODE_BOOK_RANGES, "company_law": (1, 266), "investor_suitability_measures": (1, 43)}


def pinned_article_map(corpus: str, articles: list[Article]) -> dict:
    if corpus not in PINNED_SPANS:
        return {a.article_no: a for a in articles}
    first, last = PINNED_SPANS[corpus]
    return ArticleMap(articles, "body", Coverage(corpus, "body", tuple(range(first, last + 1))))


def extract_refs_for_corpus(
    statute_articles: Dict[str, Dict[ArticleNumber, Article]],
    *,
    preserve_mentions: bool = False,
) -> List[ExtractedRef]:
    """Extract citations, coalescing matching edges unless source wording matters."""
    refs: List[ExtractedRef] = []
    seen_edges: dict[
        tuple[str, ArticleNumber, int, str, ArticleNumber, Optional[int], bool, bool, str],
        ExtractedRef,
    ] = {}
    last_suffix: Dict[str, Dict[int, int]] = {}
    for law_id, art_map in statute_articles.items():
        suffixes = {}
        for number in art_map:
            if isinstance(number, ArticleId) and number.suffix:
                suffixes[number.base] = max(suffixes.get(number.base, 0), number.suffix)
        last_suffix[law_id] = suffixes

    # A whole-code range may cross books, including inserted articles in any loaded book.
    civil_suffixes = {
        base: suffix for book in CIVIL_CODE_PARTS
        for base, suffix in last_suffix.get(book, {}).items()
    }

    def append_ref(ref: ExtractedRef) -> None:
        if preserve_mentions:
            refs.append(ref)
            return
        key = (
            ref.source_law_id,
            ref.source_article,
            ref.source_para,
            ref.target_law_id,
            ref.target_article,
            ref.target_para,
            ref.is_external,
            # The same endpoints can arise from valid wording and an invalid
            # self-scope/relative citation. Keep each distinct diagnosis while
            # still coalescing repeated wording with the same outcome.
            ref.resolved,
            ref.resolution_note,
        )
        if key in seen_edges:
            seen_edges[key].occurrence_count += 1
            return
        seen_edges[key] = ref
        refs.append(ref)

    for law_id, art_map in statute_articles.items():
        span = art_map if isinstance(art_map, ArticleMap) else None
        predecessor = span.predecessors(law_id) if span else {}
        expected_self_kw = SELF_SCOPE_MAP.get(law_id)
        for art_no in sorted(art_map, key=article_sort_key):
            art = art_map[art_no]
            paragraph_numbers = {p.para_no for p in art.paragraphs}
            for para in art.paragraphs:
                para_text = "\n".join([para.text] + para.items)

                # 1. Explicit statute/self-law article & paragraph chains
                implicit_refs = (
                    TRAFFIC_IMPL_LOCAL_REF_RE.finditer(para_text)
                    if law_id == "road_traffic_safety_law_impl" else ()
                )
                for m in chain(CLAUSE_GROUP_RE.finditer(para_text), implicit_refs):
                    statute_kw = m.groupdict().get("statute", "本条例")
                    scope_mismatch = False
                    if statute_kw in SELF_SCOPE_WORDS or statute_kw == "本规则":
                        target_law = law_id
                        permitted = [expected_self_kw] if isinstance(expected_self_kw, str) else expected_self_kw
                        if permitted is not None and statute_kw not in permitted:
                            scope_mismatch = True
                    else:
                        target_law = CROSS_STATUTE_PREFIXES[statute_kw]

                    whole_code = statute_kw == "民法典" or (
                        statute_kw == "本法" and law_id in CIVIL_CODE_PARTS
                    )
                    suffixes = civil_suffixes if whole_code else last_suffix.get(target_law, {})
                    last_art: Optional[ArticleNumber] = None
                    targets: List[Tuple[ArticleNumber, Optional[int]]] = []
                    for sm in CHAIN_TOKEN_RE.finditer(m["chain"]):
                        if sm["start"] is not None:
                            last_art = parse_article_label(sm["start"])
                            t_para = parse_cn_numeral(sm["para"]) if sm["para"] else None
                            if sm["end"] is None:
                                targets.append((last_art, t_para))
                            else:
                                end = parse_article_label(sm["end"])
                                if any(isinstance(n, ArticleId) and n.dot for n in (last_art, end)):
                                    # Retain the printed start as a nominal address for diagnostics.
                                    append_ref(ExtractedRef(
                                        law_id, art_no, para.para_no, target_law, last_art, None,
                                        m.group(0), resolved=False,
                                        resolution_note=f"点号区间待核：{sm.group(0)}",
                                    ))
                                    last_art = end
                                    continue
                                for number in article_range(last_art, end, suffixes):
                                    targets.append((number, t_para if number == end else None))
                                last_art = end
                        elif last_art is not None:
                            targets.append((last_art, parse_cn_numeral(sm["para_only"])))

                    for t_art, t_para in targets:
                        # Dotted addresses never enter ordinary whole-code or external ranges.
                        base = 0 if isinstance(t_art, ArticleId) and t_art.dot else article_parts(t_art)[0]
                        if whole_code:
                            target_law = civil_code_target(base)
                        target_map = statute_articles.get(target_law, {})
                        is_ext = not scope_mismatch and t_art not in target_map and (
                            (whole_code and 1 <= base <= 1260 and target_law not in statute_articles)
                            or (target_law == "criminal_law_general" and 102 <= base <= 452
                                and statute_kw != "本编")
                        )
                        resolved = not scope_mismatch
                        note = (
                            f"Self-reference keyword mismatch: {law_id} used {statute_kw}"
                            if scope_mismatch
                            else ""
                        )
                        if statute_kw == "本编" and law_id in CIVIL_CODE_BOOK_RANGES:
                            first, last = CIVIL_CODE_BOOK_RANGES[law_id]
                            if not first <= base <= last:
                                resolved = False
                                note = f"本编 target {t_art} outside {law_id} ({first}..{last})"
                        if resolved and not is_ext:
                            if t_art not in target_map:
                                resolved = False
                                note = f"Target article {target_law}#{t_art} not found"
                            elif target_map[t_art].reserved:
                                resolved = False
                                note = f"Target article {target_law}#{t_art} reserved"
                            elif t_para is not None and not any(
                                p.para_no == t_para for p in target_map[t_art].paragraphs
                            ):
                                resolved = False
                                note = f"Target paragraph {target_law}#{t_art}p{t_para} not found"

                        append_ref(
                            ExtractedRef(
                                source_law_id=law_id,
                                source_article=art_no,
                                source_para=para.para_no,
                                target_law_id=target_law,
                                target_article=t_art,
                                target_para=t_para,
                                words=m.group(0),
                                is_external=is_ext,
                                resolved=resolved,
                                resolution_note=note,
                            )
                        )

                # 2. "本条第X款" (including chained "本条第一款、第二款")
                for m in THIS_ART_PARA_RE.finditer(para_text):
                    for pm in PARA_ONLY_RE.finditer(m.group(1)):
                        t_para = parse_cn_numeral(pm.group(1))
                        if t_para is None:
                            continue
                        resolved = any(p.para_no == t_para for p in art.paragraphs)
                        append_ref(
                            ExtractedRef(
                                source_law_id=law_id,
                                source_article=art_no,
                                source_para=para.para_no,
                                target_law_id=law_id,
                                target_article=art_no,
                                target_para=t_para,
                                words=m.group(0),
                                is_external=False,
                                resolved=resolved,
                                resolution_note="" if resolved else f"Missing paragraph {t_para} in {law_id}#{art_no}",
                            )
                        )

                # 3. "前两款" / "前三款": the immediately preceding N paragraphs.
                for m in PREV_PARAS_RE.finditer(para_text):
                    count = parse_cn_numeral(m.group(1))
                    targets = []
                    # Bound enumeration by the actual article size, even when a
                    # malformed citation asks for an arbitrarily large count.
                    if count is not None and 0 < count < para.para_no and count <= len(paragraph_numbers):
                        candidates = list(range(para.para_no - count, para.para_no))
                        if all(number in paragraph_numbers for number in candidates):
                            targets = candidates
                    resolved = bool(targets)
                    note = "" if resolved else (
                        f"{m.group(0)} requires {count} consecutive preceding paragraphs "
                        f"before {law_id}#{art_no}p{para.para_no}"
                    )
                    # Zero is an unresolved sentinel, never an alias for a real
                    # paragraph. An invalid range must not become a valid prefix.
                    for target_p in targets or [0]:
                        append_ref(
                            ExtractedRef(
                                source_law_id=law_id,
                                source_article=art_no,
                                source_para=para.para_no,
                                target_law_id=law_id,
                                target_article=art_no,
                                target_para=target_p,
                                words=m.group(0),
                                is_external=False,
                                resolved=resolved,
                                resolution_note=note,
                            )
                        )

                # 4. "前款" (the existing single-paragraph branch)
                for m in PREV_PARA_RE.finditer(para_text):
                    target_p = para.para_no - 1
                    resolved = target_p >= 1 and any(p.para_no == target_p for p in art.paragraphs)
                    append_ref(
                        ExtractedRef(
                            source_law_id=law_id,
                            source_article=art_no,
                            source_para=para.para_no,
                            target_law_id=law_id,
                            target_article=art_no,
                            target_para=max(1, target_p),
                            words=m.group(0),
                            is_external=False,
                            resolved=resolved,
                            resolution_note="" if resolved else f"前款 used in paragraph 1 of {law_id}#{art_no}",
                        )
                    )

                # 5. "前条" (optionally "前条第X款")
                for m in PREV_ART_RE.finditer(para_text):
                    # The first observed article may start mid-document. Zero is the
                    # legacy missing-target sentinel and must never resolve as a prior article.
                    t_art = predecessor.get(art_no, 0)
                    t_para = parse_cn_numeral(m.group(1)) if m.group(1) else None
                    if t_art == 0 or t_art not in art_map:
                        resolved = False
                        reason = span.coverage_error(law_id) if span else "未核验覆盖"
                        note = f"前条待核：{reason or '区段起点'}"
                    elif t_art in span.coverage.inactive:
                        resolved = False
                        note = f"前条待核：{t_art} 不适用"
                    elif art_map[t_art].reserved or not art_map[t_art].paragraphs:
                        resolved = False
                        note = f"前条待核：{t_art} 保留或无正文"
                    elif t_para is not None and not any(p.para_no == t_para for p in art_map[t_art].paragraphs):
                        resolved = False
                        note = f"前条 target paragraph {law_id}#{t_art}p{t_para} not found"
                    else:
                        resolved = True
                        note = ""
                    append_ref(
                        ExtractedRef(
                            source_law_id=law_id,
                            source_article=art_no,
                            source_para=para.para_no,
                            target_law_id=law_id,
                            target_article=t_art,
                            target_para=t_para,
                            words=m.group(0),
                            is_external=False,
                            resolved=resolved,
                            resolution_note=note,
                        )
                    )

    return refs


def check_parentheses_balance(articles: List[Article]) -> List[Dict[str, str]]:
    """Verify balanced （）, (), 《》 inside every article body."""
    issues: List[Dict[str, str]] = []
    pairs = [("（", "）"), ("(", ")"), ("《", "》")]
    for art in articles:
        text = art.full_text
        for left, right in pairs:
            if text.count(left) != text.count(right):
                issues.append(
                    {
                        "law_id": art.law_id,
                        "article": str(art.article_no),
                        "pair": f"{left}{right}",
                        "counts": f"{text.count(left)}/{text.count(right)}",
                    }
                )
    return issues
