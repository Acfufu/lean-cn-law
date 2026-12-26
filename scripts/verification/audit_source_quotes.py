#!/usr/bin/env python3
"""核对 Semantics 与 NormVerify 源码中的全国性法律引文（只读；支持仓内语料离线运行）。

对每处 `.registered "cn_…"` 或 `.inEdition ⟨"cn_…", …⟩` 静态可解析法源定位，检查：
条号与款号存在于 `CnLawNational/S` 骨架；引文逐字出现在对应条、款、项正文中；同一法律
是否使用了多个版别键（可能是真实的不同版本，须人工判断）。

语料与官方文本的关系：镜像与 `corpus/` 都是核对基准，不高于官方文本。与镜像不同但已按官方
来源核实的引文登记在 `OFFICIAL_VARIANTS`。只做静态文本匹配，经变量、`atPosition`、
`fromFamily` 或 `++` 拼接构造的法源不在范围内（不猜测其法源归属，以免误伤）。

三种用法：
1. 仓内离线全量核查（无需外部镜像，自动调用 `resolve_official_articles` 校验 SHA-256 语料，
   只核对版次键等于仓内现行版公布/修正日或施行日的引文）：
   `python3 scripts/verification/audit_source_quotes.py`
   退出码：存在 `quote-mismatch`（引文文字未见于所引本条原文）或 `source-error`（语料解析/一致性异常，fail-closed）时为 1，否则为 0。
   `wrong-position`（引文在本条内但跨款）、`missing-item`、`missing-paragraph`、自定义路径标签等
   在汇总中单独计数提示，不触发离线非零退出（仓库允许跨款引用与非标准路径标签写法）。
2. 增量门禁（已接入 `verify_all.py --stage checks` 与 `scripts/preflight_pr.py`）：只比对
   base 与 HEAD 两侧 `CnLaw/`、`CnLawNormVerify/` 变更 `.lean` 文件中的 `quote-mismatch`
   多重集差集，只拦截本 PR 新增或改写的非逐字引文；存量未改错引文、跨文件移动与行号变化
   不计入新增：
   `python3 scripts/verification/audit_source_quotes.py --check-topic --base <base_sha>`
   （`--check-topic` 未传 `--base` 时自动按 push/main 或 `--no-base` 模式跳过返回 0；
   `--check-new` 保持兼容且省略 `--base` 时默认对比 `origin/main`。）
3. 外部镜像严格模式（保留原有行为）：传入 `--mirror` 时按原规则逐条输出全部待核问题（含
   `wrong-position` 等定位问题），任一问题即退出 1：
   `python3 scripts/verification/audit_source_quotes.py --mirror <lexifina/china-law 检出目录>`
   复验时同时记录本仓提交与镜像提交（基准 8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f）。
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from dataclasses import dataclass
from pathlib import Path
import re
import subprocess
import sys
import unicodedata

ROOT = Path(__file__).resolve().parents[2]

sys.path.insert(0, str(ROOT / "scripts"))
from parsers import ITEM_RE, SUBITEM_RE, parse_cn_numeral
from semantic_mutation_check import mask_lean_source
from topic_base import TopicBaseError, read_base_file, topic_merge_base

# 只接受该版整款与镜像之间已核实的单处替换（均按 normalize 规则做 NFKC 归一后比较）：
# - cn_02_020 第8条第2款：见 docs/mapping/constitutional/treaty-procedure.md。
# - cn_02_018 第22条第2款：固定镜像把网页“附：”标记混入“制作”中间成“制附：作”；官方文本为“制作”。
#   模型 scopeNote（SpecificationsAuthorityAndGovernance.lean）已记录该差异，仓内生成的
#   CnLawNational/N/Constitutional/S018.lean 对应 Item 文本亦作“对国旗的制作和销售实施监督管理”。
OFFICIAL_VARIANTS = {
    ("cn_02_020", "1990-12-28", "8", "2"): ("交存该核准书", "交存核准书"),
    ("cn_02_018", "2021-01-01", "22", "2"): ("制作", "制附：作"),
}

SECTION = re.compile(
    r'^def s_\S+ : Sec := ⟨"[^"]+#art([^"]+)", "([^"]+)", .+?, \.\w+, \[(.*?)\], \[.*?\], "([^"]*)"', re.M)
ARTICLE = (r'(?:\(?\s*(?:ArticleId)?\.ordinary\s+(\d+)\s*\)?|⟨\s*(\d+)\s*,\s*(\d+)\s*⟩'
           r'|\(?\s*(?:ArticleId)?\.inserted\s+(\d+)\s+(\d+)\s*\)?|(\d+))')
CITATIONS = (
    re.compile(r'\.registered\s+"(cn_[^"]+)"\s*,\s*"([^"]+)"\s*,\s*' + ARTICLE + r'\s*,\s*"([^"]*)"\s*⟩'),
    re.compile(r'\.inEdition\s+⟨\s*"(cn_[^"]+)"\s*,\s*"([^"]+)"\s*⟩\s*' + ARTICLE + r'\s*"([^"]*)"'),
)
QUOTATION = re.compile(r'\s*,?\s*(?:quotation\s*:=\s*)?"((?:[^"\\]|\\.)*)"', re.S)
CONCAT = re.compile(r"\s*\+\+")
PATH = re.compile(r"([1-9][0-9]*)(?:\.([1-9][0-9]*))?")


@dataclass(frozen=True)
class Citation:
    line: int
    law: str
    edition: str
    article: str
    paragraph: str
    quotation: str | None


def normalize(text: str) -> str:
    """忽略空白、引号及全半角差异，其余文字与标点逐字比较。"""
    return re.sub(r"[\s\"'“”‘’]", "", unicodedata.normalize("NFKC", text))


def citations(source: str) -> list[Citation]:
    found = []
    active = mask_lean_source(source)
    for pattern in CITATIONS:
        for match in pattern.finditer(source):
            if active[match.start()] != ".":
                continue
            law, edition, ordinary, pair, pair_suffix, inserted, suffix, plain, paragraph = match.groups()
            article = ordinary or pair or inserted or plain
            if (pair_suffix or suffix or "0") != "0":
                article += "_" + (pair_suffix or suffix)
            quoted = QUOTATION.match(source, match.end())
            # 拼接表达式的首段不能单独证明整个引文相符。
            if quoted and CONCAT.match(active, quoted.end()):
                quoted = None
            quotation = re.sub(r"\\\n\s*", "", quoted[1]).replace(r"\n", "\n") if quoted else None
            found.append(Citation(source.count("\n", 0, match.start()) + 1,
                                  law, edition, article, paragraph, quotation))
    return sorted(found, key=lambda c: c.line)


def paragraphs(markdown: str) -> list[list[str]]:
    """按款分组：每组首行是款文，其后各行是该款所列的项。"""
    groups: list[list[str]] = []
    for line in markdown.splitlines():
        line = re.sub(r"^\s*[-*>]*\s*", "", line)
        if not line or line.startswith("#"):
            continue
        if ITEM_RE.match(line) and groups:
            groups[-1].append(line)
        elif SUBITEM_RE.match(line) and groups:
            groups[-1][-1] += line
        else:
            groups.append([line])
    return groups


_CN_DIGITS = "零一二三四五六七八九"


def _cn_numeral(n: int) -> str:
    """1–9999 的常用中文数字写法（与法条标题一致，如 10→十、11→十一、110→一百一十）。"""
    if n <= 0 or n > 9999:
        return ""
    out: list[str] = []
    rem = n
    zero_pending = False
    for val, name in ((1000, "千"), (100, "百"), (10, "十"), (1, "")):
        d, rem = divmod(rem, val)
        if d:
            if zero_pending:
                out.append("零")
                zero_pending = False
            if not (val == 10 and d == 1 and not out):
                out.append(_CN_DIGITS[d])
            out.append(name)
        elif out and rem:
            zero_pending = True
    return "".join(out)


def check(citation: Citation, known: list[str], groups: list[list[str]] | None) -> tuple[str, str]:
    """返回 (状态, 说明)。known 是骨架登记的款号，groups 是镜像正文。"""
    whole_article = citation.paragraph == "0"
    path = None if whole_article else PATH.fullmatch(citation.paragraph)
    if not whole_article and not path:
        return "path-format", f"款项路径 {citation.paragraph!r} 应写作“款”或“款.项”"
    if path and path[1] not in known:
        return "missing-paragraph", f"骨架所列款号为 {known}"
    if citation.quotation is None:
        return "not-compared", "定位之后没有可直接读取的引文"
    if not groups:
        return "missing-source", "镜像中没有该条正文"
    raw_parts = [p for p in re.split(r"…+|\.{3,}", citation.quotation) if normalize(p)]
    if not raw_parts:
        return "not-compared", "省略后没有可核对的文字"

    def evaluate(parts: list[str]) -> tuple[str, str]:
        def matches(text: str) -> bool:
            # 省略号可以跳过文字，但不能倒序或复用同一段原文。
            start = 0
            for part in parts:
                pos = text.find(part, start)
                if pos < 0:
                    return False
                start = pos + len(part)
            return True

        article_text = normalize("".join(line for group in groups for line in group))
        if path:
            if len(groups) != len(known) or known.count(path[1]) != 1:
                return "ambiguous-position", "镜像与骨架款号不能一一对应"
            group = groups[known.index(path[1])]
            if path[2]:
                items = [line for line in group[1:] if (m := ITEM_RE.match(line))
                         and str(parse_cn_numeral(m[1] or m[2])) == path[2]]
                if len(items) != 1:
                    return "missing-item", f"未找到唯一的第{path[2]}项"
                # 后面的项与导语之间隔着其他项，只允许通过显式省略号跨越。
                gap = "" if group[1] == items[0] else "\0"
                scope = normalize(group[0]) + gap + normalize(items[0])
                if matches(normalize(group[0])) and not matches(normalize(items[0])):
                    return "wrong-position", citation.quotation
            else:
                scope = normalize("".join(group))
            variant = OFFICIAL_VARIANTS.get((citation.law, citation.edition, citation.article, citation.paragraph))
            if variant:
                official, mirror = variant
                quote = normalize(citation.quotation)
                if quote.count(normalize(official)) == 1 and quote.replace(normalize(official), normalize(mirror)) == scope:
                    return "official-variant", ""
            if not matches(scope):
                return ("wrong-position" if matches(article_text) else "quote-mismatch"), citation.quotation
        elif not matches(article_text):
            return "quote-mismatch", citation.quotation
        return "ok", ""

    result = evaluate([normalize(p) for p in raw_parts])
    # 回退兼容：部分作者把本条中文条号标题一并抄进引文开头（如“第三十八条 ……”）。
    # 仅当首轮因 quote-mismatch 失败、且前缀恰为本条条号标题时剥离首段标题重试；
    # 写错条号标题或不匹配正文仍返回原结果，绝不把原本 ok 的引文改判失败。
    if result[0] == "quote-mismatch" and re.fullmatch(r"[1-9][0-9]*", citation.article):
        header = f"第{_cn_numeral(int(citation.article))}条"
        first_norm = normalize(raw_parts[0])
        if header != "第条" and first_norm.startswith(header) and len(first_norm) > len(header):
            stripped_parts = [first_norm[len(header):]] + [normalize(p) for p in raw_parts[1:]]
            stripped_parts = [p for p in stripped_parts if p]
            if stripped_parts:
                alt = evaluate(stripped_parts)
                if alt[0] != "quote-mismatch":
                    return alt
    return result


def skeleton(root: Path) -> dict[tuple[str, str], tuple[list[str], str]]:
    sections = {}
    for file in sorted((root / "CnLawNational/S").rglob("*.lean")):
        for article, law, paths, source in SECTION.findall(file.read_text(encoding="utf-8")):
            sections[law, article] = re.findall(r'\("([^"]+)",', paths), source
    return sections


def audit(root: Path, mirror: Path) -> tuple[Counter, list[str], dict[str, Counter]]:
    sections = skeleton(root)
    laws = {law for law, _ in sections}
    counts: Counter = Counter()
    problems: list[str] = []
    editions: dict[str, Counter] = defaultdict(Counter)
    for top in ("CnLaw", "CnLawNormVerify"):
        for file in sorted((root / top).rglob("*.lean")):
            for c in citations(file.read_text(encoding="utf-8")):
                editions[c.law][c.edition] += 1
                where = f"{file.relative_to(root)}:{c.line} {c.law} 第{c.article}条 {c.paragraph}"
                if c.law not in laws:
                    counts["not-compared"] += 1
                    continue
                if (c.law, c.article) not in sections:
                    counts["missing-article"] += 1
                    problems.append(f"[missing-article] {where}")
                    continue
                known, source = sections[c.law, c.article]
                text = mirror / source
                groups = paragraphs(text.read_text(encoding="utf-8")) if text.is_file() else None
                status, detail = check(c, known, groups)
                if status == "missing-source":
                    detail += f"（{source}）"
                counts[status] += 1
                if status not in ("ok", "not-compared", "official-variant"):
                    problems.append(f"[{status}] {where}：{detail}")
    return counts, problems, editions


def _canonical_lookup_key(article: str) -> str | None:
    import normverify_scaffold as ns

    try:
        specs = ns.parse_article_specs([article])
    except Exception:
        return None
    if len(specs) != 1:
        return None
    return ns.canonical_article_key(ns.normalize_article_number(specs[0]))


def evaluate_offline_items(
    root: Path,
    items: list[tuple[str, Citation]],
    sections: dict[tuple[str, str], tuple[list[str], str]] | None = None,
) -> list[tuple[str, Citation, str, str]]:
    """用仓内 SHA-256 验证的现行语料离线核对给定引文，返回 (来源标签, 引文, 状态, 说明) 列表。

    对版次不等于现行版公布/修正日或施行日的引文返回 `other-edition`，对自定义路径标签
    （如 `条文`、`1-4`）及骨架未收条返回 `not-compared`，不强行与现行文本比对；
    语料解析/哈希校验异常或骨架有条而解析语料缺失该条时返回 `source-error`（fail-closed，
    绝不静默放行）；其余严格走 `check`。
    """
    import normverify_scaffold as ns

    if sections is None:
        sections = skeleton(root)
    laws_present = {law for law, _ in sections}
    by_law: dict[str, list[Citation]] = defaultdict(list)
    for _, c in items:
        by_law[c.law].append(c)

    resolved: dict[str, tuple[object | None, str, str, str]] = {}
    for law, cits in by_law.items():
        if law not in laws_present:
            resolved[law] = (None, "", "", "")
            continue
        reqs = []
        for tok in sorted({c.article for c in cits if (c.law, c.article) in sections}):
            try:
                reqs.extend(ns.parse_article_specs([tok]))
            except Exception:
                continue
        if not reqs:
            resolved[law] = (None, "", "", "")
            continue
        try:
            res = ns.resolve_official_articles(law, reqs, edition=None, root=root)
            resolved[law] = (res, res.edition, res.effective_date, "")
        except Exception as exc:
            resolved[law] = (None, "", "", f"{type(exc).__name__}: {' '.join(str(exc).split())[:140]}")

    out: list[tuple[str, Citation, str, str]] = []
    for label, c in items:
        res, snap_ed, eff_ed, err = resolved.get(c.law, (None, "", "", ""))
        if res is None:
            if err:
                out.append((label, c, "source-error", f"固定语料解析/哈希校验失败：{err}"))
            else:
                out.append((label, c, "not-compared", "该法律不在现行骨架或无标准条号定位"))
            continue
        if c.edition not in {snap_ed, eff_ed}:
            out.append((label, c, "other-edition", f"引文版次 {c.edition} 非现行语料版次（{snap_ed} / {eff_ed}）"))
            continue
        if (c.law, c.article) not in sections:
            out.append((label, c, "not-compared", "现行骨架未收该条"))
            continue
        art_key = _canonical_lookup_key(c.article)
        art_obj = res.articles.get(art_key) if art_key is not None else None
        if art_obj is None:
            out.append((label, c, "source-error", f"骨架含第{c.article}条但已验证现行语料未解析出该条"))
            continue
        if c.paragraph != "0" and not PATH.fullmatch(c.paragraph):
            out.append((label, c, "not-compared", f"自定义路径标签 {c.paragraph!r} 不做严格款级定位"))
            continue
        known, _ = sections[(c.law, c.article)]
        groups = [[p.text, *p.items] for p in ns._clean_article_paragraphs(art_obj)]
        st, detail = check(c, known, groups)
        out.append((label, c, st, detail))
    return out


def _collect_citations_in_files(root: Path, rel_paths: list[str]) -> list[tuple[str, Citation]]:
    items: list[tuple[str, Citation]] = []
    for rel in rel_paths:
        path = root / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        for c in citations(text):
            items.append((f"{rel}:{c.line}", c))
    return items


def _count_multi_edition_laws(items: list[tuple[str, Citation]]) -> int:
    editions: dict[str, set[str]] = defaultdict(set)
    for _, c in items:
        editions[c.law].add(c.edition)
    return sum(1 for keys in editions.values() if len(keys) > 1)


def audit_offline(root: Path) -> int:
    sections = skeleton(root)
    rel_paths: list[str] = []
    for top in ("CnLaw", "CnLawNormVerify"):
        rel_paths.extend(p.relative_to(root).as_posix() for p in sorted(root.joinpath(top).rglob("*.lean")))
    items = _collect_citations_in_files(root, rel_paths)
    results = evaluate_offline_items(root, items, sections=sections)
    counts = Counter(st for _, _, st, _ in results)
    if not items or not (counts["ok"] or counts["official-variant"]):
        print("没有可核对的离线现行版引文，请检查骨架与语料解析", file=sys.stderr)
        return 1
    print(f"离线仓内语料核查共 {sum(counts.values())} 处静态可解析引文：" +
          "，".join(f"{k} {v}" for k, v in counts.most_common()))
    print("说明：other-edition（非现行版次）、not-compared（变量/拼接/自定义路径等）与 "
          "wrong-position 等跨款定位提示不计入离线退出码；quote-mismatch 与 source-error（语料解析异常）计硬错误。")
    multi_n = _count_multi_edition_laws(items)
    if multi_n:
        print(f"提示：{multi_n} 部法律出现多个版次键（含公布日与施行日混用及历史版次），属提示项不报错。")
    hard = 0
    for label, c, st, detail in results:
        if st in ("quote-mismatch", "source-error"):
            hard += 1
            preview = " ".join(str(detail).split())[:80]
            print(f"[{st}] {label} {c.law} 第{c.article}条 {c.paragraph}：{preview}")
    return 1 if hard else 0


def check_new_quotes(root: Path, base: str) -> int:
    """拦截变更 .lean 文件新增的 quote-mismatch（返回 1）及语料/基线读取异常（返回 2，fail-closed）。"""
    try:
        merge_base_sha = topic_merge_base(root, base)
        out = subprocess.check_output(
            ["git", "diff", "--name-only", "--no-renames", "-z", merge_base_sha, "HEAD", "--", "CnLaw", "CnLawNormVerify"],
            cwd=root, text=True, encoding="utf-8",
        )
    except (TopicBaseError, OSError, subprocess.CalledProcessError) as exc:
        print(f"无法读取 git 基线变更：{exc}", file=sys.stderr)
        return 2

    rel_paths = sorted({p for p in out.split("\0") if p.endswith(".lean")})
    if not rel_paths:
        print("Offline source-quote check: no committed CnLaw/CnLawNormVerify .lean changes (skip)")
        return 0

    head_items: list[tuple[str, Citation]] = []
    base_items: list[tuple[str, Citation]] = []
    try:
        for rel in rel_paths:
            head_text = read_base_file(root, "HEAD", rel)
            if head_text is not None:
                for c in citations(head_text):
                    head_items.append((f"{rel}:{c.line}", c))
            base_text = read_base_file(root, merge_base_sha, rel)
            if base_text is not None:
                for c in citations(base_text):
                    base_items.append((f"{rel}:{c.line}", c))
    except TopicBaseError as exc:
        print(f"无法读取已提交文件内容：{exc}", file=sys.stderr)
        return 2

    sections = skeleton(root)
    head_results = evaluate_offline_items(root, head_items, sections=sections)
    base_results = evaluate_offline_items(root, base_items, sections=sections)

    def key(c: Citation) -> tuple[str, str, str, str, str | None]:
        return (c.law, c.edition, c.article, c.paragraph, c.quotation)

    base_bad = Counter(key(c) for _, c, st, _ in base_results if st == "quote-mismatch")
    head_bad = Counter(key(c) for _, c, st, _ in head_results if st == "quote-mismatch")
    delta = head_bad - base_bad
    new_total = sum(delta.values())

    ok_count = sum(1 for _, _, st, _ in head_results if st == "ok")
    compared = sum(1 for _, _, st, _ in head_results if st in ("ok", "quote-mismatch", "official-variant"))
    src_errors = [(label, c, detail) for label, c, st, detail in head_results if st == "source-error"]
    print(
        f"Offline source-quote check on {len(rel_paths)} changed .lean file(s): "
        f"{len(head_items)} static citation(s), {compared} compared against current edition "
        f"({ok_count} ok); new quote-mismatch={new_total}, unchanged pre-existing bad={sum(head_bad.values()) - new_total}, "
        f"source-error={len(src_errors)}"
    )
    shown_src: set[str] = set()
    for _, c, detail in src_errors:
        if c.law not in shown_src:
            shown_src.add(c.law)
            print(f"[source-error] {c.law} 固定语料未能通过解析/哈希校验（fail-closed）：{detail[:140]}")
    if delta:
        preview_by_key: dict[tuple[str, str, str, str, str | None], str] = {}
        for label, c, st, _ in head_results:
            if st == "quote-mismatch" and key(c) not in preview_by_key:
                preview_by_key[key(c)] = f"{label} {c.law} 第{c.article}条 {c.paragraph}"
        for k, cnt in delta.most_common():
            where = preview_by_key.get(k, f"{k[0]} 第{k[2]}条 {k[3]}")
            quote_preview = " ".join((k[4] or "").split())[:70]
            print(f"[new-quote-mismatch] ×{cnt} {where}：引文未见于所引本条现行原文（{quote_preview}…）")
    if src_errors:
        return 2
    return 1 if delta else 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--mirror", type=Path, help="固定提交的 lexifina/china-law 检出目录（传入则启用原严格模式）")
    mode.add_argument("--check-new", action="store_true", help="只检查变更 .lean 文件相对 --base 新增的 quote-mismatch（默认基线 origin/main）")
    mode.add_argument(
        "--check-topic",
        action="store_true",
        help="专题/CI 增量门禁：传入 --base 时检查新增 quote-mismatch；未传 --base 时（push/main 或 --no-base 模式）跳过返回 0",
    )
    parser.add_argument(
        "--base",
        default=None,
        help="--check-new / --check-topic 的对比基线 Git 提交或引用（--check-new 省略时默认 origin/main）",
    )
    parser.add_argument("--root", type=Path, default=None, help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    root = args.root if args.root is not None else ROOT
    if args.base is not None and not (args.check_new or args.check_topic):
        parser.error("--base 只能与 --check-new 或 --check-topic 一起使用")
    if args.mirror is not None:
        if not (args.mirror / "法律").is_dir():
            parser.error(f"{args.mirror} 下没有“法律”目录")
        counts, problems, editions = audit(root, args.mirror)
        if not counts or not (counts["ok"] or counts["official-variant"] or problems):
            parser.error("没有可核对的法源，请检查骨架及镜像目录")
        print(f"共 {sum(counts.values())} 处：" + "，".join(f"{k} {v}" for k, v in counts.most_common()))
        for law, keys in sorted(editions.items()):
            if len(keys) > 1:
                print(f"[edition-keys] {law} 使用多个版别键，请核对是否为不同版本：{dict(keys)}")
        print("\n".join(problems))
        return 1 if problems else 0
    if args.check_topic:
        if args.base is None:
            print("Offline source-quote check skipped (no --base provided; push/main mode).")
            return 0
        return check_new_quotes(root, args.base)
    if args.check_new:
        base = "origin/main" if args.base is None else args.base
        return check_new_quotes(root, base)
    return audit_offline(root)


if __name__ == "__main__":
    sys.exit(main())
