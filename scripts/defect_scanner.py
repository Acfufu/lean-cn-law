#!/usr/bin/env python3
"""Deterministic Article-Level Suspected Legal Defect & Boundary Anomaly Scanner.

Pre-screens PRC national statutes across ``CnLawNational/N`` (48,546 compiled
Hohfeldian norms), ``CnLawNational/S`` (300 structural skeletons), local
verified ``corpus/`` sources, and existing upstream audit datasets to surface
machine-screened formal proof obligations under the No-Hiding Rule
(``AGENTS.md`` Art. 1.2 & Art. 1.3).

All arithmetic uses exact Python ``int`` (in ``fen`` / days / persons) and
``fractions.Fraction`` (with optional ``z3-solver`` cross-verification when
installed; the pure-Python exact solver is always active).

IMPORTANT DOCTRINAL BOUNDARY (``AGENTS.md`` Art. 1.2):
Outputs of this scanner are deterministic machine-screened formal proof leads
and obligations — NEVER confirmed statutory defects prior to Lean 4 kernel
proof and human legal review. Every lead explicitly distinguishes candidate
hypotheses among ``legislativeDefect``, ``interpretiveGap``, and
``constructiveLeave``.

Usage examples:
  python scripts/defect_scanner.py --law cn_03_020
  python scripts/defect_scanner.py --law cn_03_007 --articles 50 70 --json
  python scripts/defect_scanner.py --department CivilCommercial
  python scripts/defect_scanner.py --all --json
  python scripts/defect_scanner.py --law cn_03_020 --article 64 --emit-obligations
  python scripts/defect_scanner.py --law cn_03_007 --article 252 --emit-finding-template
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import sys
import time
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from fractions import Fraction
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

try:
    import z3  # type: ignore[import-untyped]
except ImportError:  # pragma: no cover - pure-Python exact Fraction solver is primary
    z3 = None

from build_defect_ledger import TOPIC_LABELS, _fmt_exact_yuan, _fmt_fen  # noqa: E402
from corpus_checksums import read_verified_corpus  # noqa: E402
from legal_numeric_parse import (  # noqa: E402
    CN_DIG,
    CN_INT_N,
    CN_N,
    CN_UNIT,
    comparison_patterns,
    comparison_value_pattern,
    parse_cn_number,
    parse_comparison_number,
)
from parsers import (  # noqa: E402
    ARTICLE_LABEL,
    ARTICLE_LABEL_RE,
    ArticleId,
    NUMERAL,
    article_parts,
    lean_article_id,
    parse_article_label,
    parse_cn_numeral,
    parse_china_law_dir,
    parse_single_markdown,
)
from screen_logic import DISCRETION_RE, SUNSET_RE, norm_ws  # noqa: E402
from semantic_coverage import _statutes  # noqa: E402

SCHEMA_VERSION = "cnlaw.defect_scanner.v1"
SHARD_SCHEMA_VERSION = "cnlaw.defect_findings_shard.v1"

DETECTOR_NAMES: tuple[str, ...] = (
    "boundary_collision_or_gap",
    "penalty_or_tier_cliff",
    "deontic_tension",
    "voting_denominator_ambiguity",
    "deadline_or_hierarchy_window",
    "dangling_internal_referral",
)

DETECTOR_DEFAULT_TOPIC: dict[str, str] = {
    "boundary_collision_or_gap": "threshold_or_boundary_gap",
    "penalty_or_tier_cliff": "arithmetic_or_penalty_inversion",
    "deontic_tension": "deadlock_or_contradiction",
    "voting_denominator_ambiguity": "obligation_or_ambiguity_gap",
    "deadline_or_hierarchy_window": "procedure_or_limitation_clash",
    "dangling_internal_referral": "stale_or_broken_ref",
}

DEPT_TO_SEMANTICS_DIR: dict[str, str] = {
    "Constitution": "Constitution",
    "Constitutional": "Constitutional",
    "CivilCommercial": "CivilCommercial",
    "Administrative": "Administrative",
    "Economic": "Economic",
    "Social": "Social",
    "Ecology": "Ecology",
    "Criminal": "Criminal",
    "Procedural": "Procedural",
}

HYPOTHESIS_LABELS_ZH: dict[str, str] = {
    "legislativeDefect": "疑似立法技术瑕疵（需 Lean 4 反例证成 + 人工法学复核定性）",
    "interpretiveGap": "疑似解释空白或口径分歧（需多解释 Reading 并列建模 + 法学复核）",
    "constructiveLeave": "疑似立法有意留白或政策阶梯（需核对裁量前提与单调边界）",
}


# ---------------------------------------------------------------------------
# Data Structures for Compiled Layer-1 (S) & Layer-2 (N) Records
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class CompiledNorm:
    kind: str
    who: str
    what: str
    cond: tuple[str, ...]
    exc: tuple[str, ...]
    when: str
    amt: str
    scope: str
    quote: str


_DELETED_ARTICLE_MARKER_RE = re.compile(r"[（(]\s*删去\s*[）)]")


@dataclass
class ArticleRecord:
    law_id: str
    sec_name: str
    article_key: str  # e.g. "1", "17_1", "1.01", "body"
    base_no: int
    suffix_raw: str
    status: str
    paragraphs: list[tuple[str, str]]  # [(para_no_str, status_str), ...]
    open_texture: list[str]
    source_file: str
    line_no: int
    child_paths: list[tuple[int, ...]] = field(default_factory=list)
    norms_by_para: dict[str, list[CompiledNorm]] = field(default_factory=dict)
    corpus_text: str = ""
    corpus_paras: dict[str, str] = field(default_factory=dict)
    _frozen_deleted: bool | None = field(default=None, init=False, repr=False, compare=False)
    _frozen_all_norms: list[tuple[str, CompiledNorm]] | None = field(default=None, init=False, repr=False, compare=False)
    _frozen_para_texts: dict[str, str] | None = field(default=None, init=False, repr=False, compare=False)
    _frozen_full_text: str | None = field(default=None, init=False, repr=False, compare=False)

    def _compute_is_deleted_or_inactive(self) -> bool:
        if self.status != "inForce":
            return True
        if not self.paragraphs or all(st != "inForce" for _, st in self.paragraphs):
            return True
        if self.corpus_text and _DELETED_ARTICLE_MARKER_RE.fullmatch(self.corpus_text.strip()):
            return True
        all_quotes = [n.quote.strip() for ns in self.norms_by_para.values() for n in ns if n.quote.strip()]
        if all_quotes and all(_DELETED_ARTICLE_MARKER_RE.fullmatch(q) for q in all_quotes):
            return True
        return False

    @property
    def is_deleted_or_inactive(self) -> bool:
        if self._frozen_deleted is not None:
            return self._frozen_deleted
        return self._compute_is_deleted_or_inactive()

    def _compute_all_norms(self) -> list[tuple[str, CompiledNorm]]:
        out: list[tuple[str, CompiledNorm]] = []
        known_pnos = {pno for pno, _ in self.paragraphs}
        for pno, _ in self.paragraphs:
            ns = self.norms_by_para.get(pno)
            if ns:
                for n in ns:
                    out.append((pno, n))
        if len(self.norms_by_para) > len(known_pnos) or any(k not in known_pnos for k in self.norms_by_para):
            for pno, ns in sorted(self.norms_by_para.items()):
                if pno not in known_pnos:
                    for n in ns:
                        out.append((pno, n))
        return out

    def all_norms(self) -> list[tuple[str, CompiledNorm]]:
        if self._frozen_all_norms is not None:
            return self._frozen_all_norms
        return self._compute_all_norms()

    def _compute_paragraph_text(self, para_no: str) -> str:
        cp = self.corpus_paras.get(para_no)
        if cp:
            return cp
        norms = self.norms_by_para.get(para_no)
        if not norms:
            return ""
        # Reconstruct deduplicated verbatim quotes in paragraph order without inventing prose
        kept: list[str] = []
        for n in norms:
            q = n.quote.strip()
            if not q:
                continue
            if any(q in existing for existing in kept):
                continue
            kept = [existing for existing in kept if existing not in q]
            kept.append(q)
        return "".join(kept)

    def paragraph_text(self, para_no: str) -> str:
        if self._frozen_para_texts is not None:
            cached = self._frozen_para_texts.get(para_no)
            if cached is not None:
                return cached
            return self._compute_paragraph_text(para_no)
        return self._compute_paragraph_text(para_no)

    def _compute_full_text(self) -> str:
        if self.corpus_text:
            return self.corpus_text
        parts = [self.paragraph_text(pno) for pno, _ in self.paragraphs]
        return "\n".join(p for p in parts if p)

    def full_text(self) -> str:
        if self._frozen_full_text is not None:
            return self._frozen_full_text
        return self._compute_full_text()

    def freeze_scan_cache(self) -> None:
        self._frozen_all_norms = self._compute_all_norms()
        self._frozen_para_texts = {pno: self._compute_paragraph_text(pno) for pno, _ in self.paragraphs}
        self._frozen_full_text = self._compute_full_text()
        self._frozen_deleted = self._compute_is_deleted_or_inactive()

    def verbatim_quotes(self) -> list[str]:
        quotes = [n.quote for _, n in self.all_norms() if n.quote]
        quotes.extend(cp for cp in self.corpus_paras.values() if cp)
        if self.corpus_text:
            quotes.append(self.corpus_text)
        return quotes


@dataclass
class StatuteScanInput:
    law_id: str
    title_zh: str
    short_title: str
    department_zh: str
    department_en: str
    module_s: str
    effective_date: str
    mirror_path: str
    is_unnumbered_body: bool
    articles: list[ArticleRecord]  # in canonical statute order
    has_any_compiled_norms: bool = False

    def __post_init__(self) -> None:
        self.by_key: dict[str, ArticleRecord] = {a.article_key: a for a in self.articles}
        self.deleted_keys: set[str] = set()
        for a in self.articles:
            if a.is_deleted_or_inactive:
                self.deleted_keys.add(a.article_key)
            elif (
                not self.is_unnumbered_body
                and a.article_key != "body"
                and self.has_any_compiled_norms
                and not a.norms_by_para
                and not a.corpus_text
            ):
                # e.g. Criminal Law Art. 199 ("（删去）"): Sec exists in S, 0 compiled items in N
                self.deleted_keys.add(a.article_key)


# ---------------------------------------------------------------------------
# Fast O(N) Parsers for CnLawNational/S and CnLawNational/N
# ---------------------------------------------------------------------------

_SEC_LINE_RE = re.compile(
    r'^def\s+(s_\S+)\s*:\s*Sec\s*:=\s*⟨"([^"]+)",\s*"([^"]+)",\s*(\d+),\s*\.([A-Za-z]+),\s*'
    r'\[(.*?)\],\s*\[(.*?)\],\s*"((?:[^"\\]|\\.)*)",\s*(\d+),\s*(.+?),\s*\[(.*)\]⟩\s*$'
)
_SUB_PAIR_RE = re.compile(r'\("([^"]+)",\s*\.([A-Za-z]+)\)')
_OT_TAG_RE = re.compile(r"\.([A-Za-z]+)")
_CHILD_PATH_ITEM_RE = re.compile(r"\[(\d+(?:,\s*\d+)*)\]")

# Legacy pre-#1213 CnLawNational/N extractor truncation caps (Issue #2638)
LEGACY_NORM_FIELD_CAPS: dict[str, int] = {
    "who": 160,
    "what": 300,
    "amt": 180,
    "quote": 220,
}
LEGACY_LIST_ITEM_CHAR_CAP = 180
LEGACY_LIST_LEN_CAP = 6

_ITEM_LINE_RE = re.compile(
    r'^def\s+i_\d+\s*:\s*Item\s*:=\s*⟨⟨[\w.]+\.(s_\S+),\s*"([^"]+)",\s*(?:some\s+\d+|none)⟩,\s*\[(.*)\],\s*(?:true|false)⟩\s*$'
)
_NORM_HEAD_RE = re.compile(r"\s*(?:,\s*)?⟨\.([a-z]+),\s*")
_LEAN_STR_RE = re.compile(r'"((?:[^"\\]|\\.)*)"\s*')
_COMMA_RE = re.compile(r",\s*")
_ESC_RE = re.compile(r'\\(["\\nrt]|x[0-9a-fA-F]{2})')
_ESC_MAP = {'"': '"', "\\": "\\", "n": "\n", "r": "\r", "t": "\t"}


def _unescape_lean_str(raw: str) -> str:
    if "\\" not in raw:
        return raw
    return _ESC_RE.sub(
        lambda m: _ESC_MAP[m.group(1)] if m.group(1) in _ESC_MAP else chr(int(m.group(1)[1:], 16)),
        raw,
    )


def _read_lean_str(buf: str, pos: int, label: str) -> tuple[str, int]:
    n = len(buf)
    if pos < n and buf[pos] == '"':
        end_q = buf.find('"', pos + 1)
        if end_q != -1 and "\\" not in buf[pos + 1 : end_q]:
            val = buf[pos + 1 : end_q]
            nxt = end_q + 1
            while nxt < n and buf[nxt].isspace():
                nxt += 1
            return val, nxt
    ms = _LEAN_STR_RE.match(buf, pos)
    if ms is None:
        raise ValueError(f"Missing {label} at offset {pos}")
    return _unescape_lean_str(ms.group(1)), ms.end()


def _skip_comma(buf: str, pos: int, label: str) -> int:
    n = len(buf)
    if pos < n and buf[pos] == ",":
        nxt = pos + 1
        while nxt < n and buf[nxt] == " ":
            nxt += 1
        if nxt == n or not buf[nxt].isspace():
            return nxt
    mc = _COMMA_RE.match(buf, pos)
    if mc is None:
        raise ValueError(f"Missing comma after {label} at offset {pos}")
    return mc.end()


def _parse_lean_str_list(buf: str, pos: int) -> tuple[tuple[str, ...], int]:
    n = len(buf)
    if pos >= n or buf[pos] != "[":
        raise ValueError(f"Expected '[' at offset {pos}")
    if pos + 1 < n and buf[pos + 1] == "]":
        return (), pos + 2
    pos += 1
    out: list[str] = []
    while pos < n:
        while pos < n and (buf[pos] == "," or buf[pos].isspace()):
            pos += 1
        if pos == n:
            break
        if buf[pos] == "]":
            return tuple(out), pos + 1
        if buf[pos] == '"':
            end_q = buf.find('"', pos + 1)
            if end_q != -1 and "\\" not in buf[pos + 1 : end_q]:
                out.append(buf[pos + 1 : end_q])
                pos = end_q + 1
                continue
        m = _LEAN_STR_RE.match(buf, pos)
        if m is None:
            raise ValueError(f"Malformed Lean string list at offset {pos}: {buf[pos:pos + 40]!r}")
        out.append(_unescape_lean_str(m.group(1)))
        pos = m.end()
    raise ValueError("Unclosed Lean string list '['")


def _skip_lean_bracket_list(buf: str, pos: int) -> int:
    n = len(buf)
    if pos >= n or buf[pos] != "[":
        raise ValueError(f"Expected '[' for refs list at offset {pos}")
    if pos + 1 < n and buf[pos + 1] == "]":
        return pos + 2
    depth = 0
    in_str = False
    esc = False
    for idx in range(pos, n):
        ch = buf[idx]
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
            continue
        if ch == '"':
            in_str = True
        elif ch == "[":
            depth += 1
        elif ch == "]":
            depth -= 1
            if depth == 0:
                return idx + 1
    raise ValueError("Unclosed refs list '['")


def parse_compiled_norms_expr(buf: str) -> list[CompiledNorm]:
    """Parse the `[⟨.kind, ...⟩, ...]` list inside a `CnLawNational/N` `Item` definition."""
    pos = 0
    n = len(buf)
    rules: list[CompiledNorm] = []
    while pos < n:
        mh = _NORM_HEAD_RE.match(buf, pos)
        if mh is None:
            if not buf[pos:].strip():
                break
            raise ValueError(f"Malformed Norm constructor at offset {pos}: {buf[pos:pos + 50]!r}")
        kind = mh.group(1)
        pos = mh.end()

        who, pos = _read_lean_str(buf, pos, "Norm.who")
        pos = _skip_comma(buf, pos, "Norm.who")

        what, pos = _read_lean_str(buf, pos, "Norm.what")
        pos = _skip_comma(buf, pos, "Norm.what")

        cond, pos = _parse_lean_str_list(buf, pos)
        pos = _skip_comma(buf, pos, "Norm.cond")

        exc, pos = _parse_lean_str_list(buf, pos)
        pos = _skip_comma(buf, pos, "Norm.exc")

        when, pos = _read_lean_str(buf, pos, "Norm.when")
        pos = _skip_comma(buf, pos, "Norm.when")

        amt, pos = _read_lean_str(buf, pos, "Norm.amt")
        pos = _skip_comma(buf, pos, "Norm.amt")

        scope, pos = _read_lean_str(buf, pos, "Norm.scope")
        pos = _skip_comma(buf, pos, "Norm.scope")

        pos = _skip_lean_bracket_list(buf, pos)
        pos = _skip_comma(buf, pos, "Norm.refs")

        quote, pos = _read_lean_str(buf, pos, "Norm.quote")
        if pos >= n or buf[pos] != "⟩":
            raise ValueError(f"Missing closing '⟩' for Norm at offset {pos}")
        pos += 1

        rules.append(
            CompiledNorm(
                kind=kind,
                who=who,
                what=what,
                cond=cond,
                exc=exc,
                when=when,
                amt=amt,
                scope=scope,
                quote=quote,
            )
        )
    return rules


def _module_leaf_files(root: Path, mod_name: str) -> list[Path]:
    mod_base = root.joinpath(*mod_name.split("."))
    if mod_base.is_dir():
        parts = sorted(mod_base.glob("Part*.lean"))
        if parts:
            return parts
    single = mod_base.with_suffix(".lean")
    return [single] if single.is_file() else []


def _build_corpus_lookup(root: Path) -> dict[str, list[dict[str, Any]]]:
    """Index local `corpus/manifest.json` entries by `china_law_path` and `title_zh`."""
    manifest_path = root / "corpus" / "manifest.json"
    if not manifest_path.is_file():
        return {}
    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    by_key: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for entry in data.get("corpora", []):
        if entry.get("norm_level") not in ("nationalLaw", "constitution"):
            continue
        cpath = str(entry.get("china_law_path") or "").strip()
        title = str(entry.get("title_zh") or "").strip()
        if cpath:
            by_key[cpath].append(entry)
        if title:
            by_key[title].append(entry)
    return by_key


def _attach_local_corpus(
    root: Path,
    meta: dict[str, Any],
    articles_by_key: dict[str, ArticleRecord],
    corpus_lookup: dict[str, list[dict[str, Any]]],
) -> None:
    """Attach verbatim article/paragraph text from `corpus/` when locally onboarded."""
    law_id = meta["law_id"]
    # 1) Forward-compatible check for Lane D `corpus/national/<law_id>/source.json` (`per_article_dir` or `single_md`)
    nat_src_manifest = root / "corpus" / "national" / law_id / "source.json"
    if nat_src_manifest.is_file():
        raw_src = json.loads(nat_src_manifest.read_text(encoding="utf-8"))
        rows = (
            raw_src["sources"]
            if isinstance(raw_src, dict) and isinstance(raw_src.get("sources"), list)
            else (raw_src if isinstance(raw_src, list) else ([raw_src] if isinstance(raw_src, dict) else []))
        )
        for row in rows:
            if not isinstance(row, dict) or not row.get("local_file"):
                continue
            read_verified_corpus(root, row)
            rel_file = str(row["local_file"])
            loc = root / rel_file
            cid = str(row.get("id") or law_id)
            parsed_arts = (
                parse_china_law_dir(cid, loc, root)
                if row.get("format") == "per_article_dir" or loc.is_dir()
                else parse_single_markdown(cid, loc, rel_file)
            )
            for pa in parsed_arts:
                akey = "body" if pa.article_no == 0 else str(pa.article_no)
                rec = articles_by_key.get(akey)
                if rec is None:
                    continue
                p_texts = []
                for p in pa.paragraphs:
                    full_p = "\n".join([p.text] + list(getattr(p, "items", []) or [])).strip()
                    if full_p:
                        rec.corpus_paras[str(p.para_no)] = full_p
                        p_texts.append(full_p)
                if p_texts:
                    rec.corpus_text = "\n".join(p_texts)
        return

    # 1b) Forward-compatible check for flat JSON `corpus/national/<law_id>.json`
    nat_json = root / "corpus" / "national" / f"{law_id}.json"
    if nat_json.is_file():
        try:
            payload = json.loads(nat_json.read_text(encoding="utf-8"))
            for art_obj in payload.get("articles", []):
                akey = str(art_obj.get("article") or art_obj.get("article_key") or "")
                rec = articles_by_key.get(akey)
                if rec is None:
                    continue
                paras = art_obj.get("paragraphs") or []
                if isinstance(paras, list) and paras:
                    p_texts: list[str] = []
                    for idx, p in enumerate(paras, 1):
                        if isinstance(p, dict):
                            pno = str(p.get("para") or p.get("para_no") or idx)
                            ptxt = str(p.get("text") or "")
                        else:
                            pno = str(idx)
                            ptxt = str(p)
                        if ptxt:
                            rec.corpus_paras[pno] = ptxt
                            p_texts.append(ptxt)
                    if p_texts:
                        rec.corpus_text = "\n".join(p_texts)
                elif isinstance(art_obj.get("text"), str) and art_obj["text"]:
                    rec.corpus_text = art_obj["text"]
            return
        except (OSError, ValueError, KeyError):
            pass

    # 2) `corpus/manifest.json` markdown files or per-article directories
    entries = corpus_lookup.get(meta.get("mirror_path", ""), []) or corpus_lookup.get(meta.get("title_zh", ""), [])
    seen_files: set[str] = set()
    for entry in entries:
        rel_file = str(entry.get("local_file") or "")
        if not rel_file or rel_file in seen_files:
            continue
        seen_files.add(rel_file)
        loc = root / rel_file
        parsed_arts = []
        try:
            if loc.is_dir():
                parsed_arts = parse_china_law_dir(entry["id"], loc, root)
            elif loc.is_file() and loc.suffix == ".md":
                parsed_arts = parse_single_markdown(entry["id"], loc, rel_file)
        except Exception:
            # Partial excerpts or specialized unnumbered notices fall back cleanly to CnLawNational/N quotes
            continue
        for pa in parsed_arts:
            akey = "body" if pa.article_no == 0 else str(pa.article_no)
            rec = articles_by_key.get(akey)
            if rec is None:
                continue
            p_texts = []
            for p in pa.paragraphs:
                full_p = "\n".join([p.text] + list(getattr(p, "items", []) or [])).strip()
                if full_p:
                    rec.corpus_paras[str(p.para_no)] = full_p
                    p_texts.append(full_p)
            if p_texts:
                rec.corpus_text = "\n".join(p_texts)


def load_statute_scan_input(
    root: Path,
    meta: dict[str, Any],
    corpus_lookup: dict[str, list[dict[str, Any]]] | None = None,
) -> StatuteScanInput:
    """Load compiled `CnLawNational/S` skeleton + `CnLawNational/N` norms for one statute."""
    mod_s = meta["module"]
    mod_n = mod_s.replace(".S.", ".N.", 1)
    s_files = _module_leaf_files(root, mod_s)
    if not s_files:
        raise FileNotFoundError(f"Missing skeleton module files for {meta['law_id']} ({mod_s})")

    articles: list[ArticleRecord] = []
    by_sec_name: dict[str, ArticleRecord] = {}
    for sf in s_files:
        for line in sf.read_text(encoding="utf-8").splitlines():
            if not line.startswith("def s_"):
                continue
            m = _SEC_LINE_RE.match(line)
            if m is None:
                raise ValueError(f"Unrecognized Sec definition in {sf}: {line[:120]}")
            (
                sname,
                sec_id,
                law_id,
                base_str,
                status,
                subs_raw,
                ot_raw,
                src_file,
                line_no_str,
                suffix_raw,
                cpaths_raw,
            ) = m.groups()
            if "#art" in sec_id:
                akey = sec_id.split("#art", 1)[1]
            else:
                akey = "body"
            subs = [] if subs_raw == "[]" else _SUB_PAIR_RE.findall(subs_raw)
            ot_tags = [] if ot_raw == "[]" else _OT_TAG_RE.findall(ot_raw)
            cpaths = (
                []
                if cpaths_raw == "[]"
                else [
                    tuple(int(x.strip()) for x in pm.group(1).split(",") if x.strip())
                    for pm in _CHILD_PATH_ITEM_RE.finditer(cpaths_raw)
                ]
            )
            rec = ArticleRecord(
                law_id=law_id,
                sec_name=sname,
                article_key=akey,
                base_no=int(base_str),
                suffix_raw=suffix_raw.strip(),
                status=status,
                paragraphs=subs,
                open_texture=ot_tags,
                source_file=_unescape_lean_str(src_file),
                line_no=int(line_no_str),
                child_paths=cpaths,
            )
            articles.append(rec)
            by_sec_name[sname] = rec

    n_files = _module_leaf_files(root, mod_n)
    total_norms = 0
    for nf in n_files:
        for line in nf.read_text(encoding="utf-8").splitlines():
            if not line.startswith("def i_"):
                continue
            m = _ITEM_LINE_RE.match(line)
            if m is None:
                raise ValueError(f"Unrecognized Item definition in {nf}: {line[:120]}")
            sname, pno, rules_buf = m.groups()
            rec = by_sec_name.get(sname)
            if rec is None or not rules_buf:
                continue
            norms = parse_compiled_norms_expr(rules_buf)
            if norms:
                rec.norms_by_para.setdefault(pno, []).extend(norms)
                total_norms += len(norms)

    if corpus_lookup is not None:
        _attach_local_corpus(root, meta, {a.article_key: a for a in articles}, corpus_lookup)

    for rec in articles:
        rec.freeze_scan_cache()

    return StatuteScanInput(
        law_id=meta["law_id"],
        title_zh=meta["title_zh"],
        short_title=meta["short_title"],
        department_zh=meta["department"],
        department_en=meta["department_en"],
        module_s=mod_s,
        effective_date=meta.get("effective_date", ""),
        mirror_path=meta.get("mirror_path", ""),
        is_unnumbered_body=bool(meta.get("is_unnumbered_body", False)),
        articles=articles,
        has_any_compiled_norms=total_norms > 0,
    )


# ---------------------------------------------------------------------------
# Upstream Existing Lead Aggregation
# ---------------------------------------------------------------------------


def _normalize_article_token(tok: Any) -> str:
    s = str(tok).strip()
    if not s or s == "0" or s == "全文":
        return "body"
    if s.startswith("第") and "条" in s:
        try:
            return str(parse_article_label(s))
        except ValueError:
            pass
    return s


def load_existing_leads_index(
    root: Path,
    statutes_by_id: dict[str, dict[str, Any]],
) -> dict[str, dict[str, list[dict[str, Any]]]]:
    """Aggregate existing proved/unproved leads per `(law_id, article_key)` across upstream datasets."""
    by_short = {m["short_title"]: lid for lid, m in statutes_by_id.items()}
    by_title = {m["title_zh"]: lid for lid, m in statutes_by_id.items()}
    out: dict[str, dict[str, list[dict[str, Any]]]] = defaultdict(lambda: defaultdict(list))
    seen_source_keys: set[tuple[str, str, str, str]] = set()

    # Map `(channel, source_id)` -> proof/review status from unified_defects_ledger.json when available
    ledger_status: dict[tuple[str, str], dict[str, Any]] = {}
    ledger_path = root / "results" / "unified_defects_ledger.json"
    if ledger_path.is_file():
        ledger_data = json.loads(ledger_path.read_text(encoding="utf-8"))
        for item in ledger_data.get("items", []):
            proof_state = (
                "confirmed"
                if item.get("review_bucket") == "confirmed"
                else ("proved_candidate" if item.get("has_lean_proof") else "unproved_lead")
            )
            info = {
                "proof_status": proof_state,
                "review_bucket": item.get("review_bucket", "candidate_to_review"),
                "has_lean_proof": bool(item.get("has_lean_proof")),
                "lean_file": item.get("lean_file", ""),
                "lean_theorems": list(item.get("lean_theorems") or []),
                "topic_class": item.get("topic_class", ""),
                "ledger_id": item.get("id", ""),
            }
            for sid in item.get("source_ids") or []:
                ch = str(sid.get("channel") or "")
                raw_id = str(sid.get("id") or "")
                if ch and raw_id:
                    ledger_status[(ch, raw_id)] = info

            # Also attach `core_deep_audit` and `deep_semantics_exposed` directly onto national articles
            law_name = str(item.get("law") or "")
            lid = by_short.get(law_name) or by_title.get(law_name)
            if lid:
                src_channels = set(item.get("source_channels") or [])
                if src_channels & {"core_deep_audit", "deep_semantics_exposed"}:
                    ch_primary = "core_deep_audit" if "core_deep_audit" in src_channels else "deep_semantics_exposed"
                    raw_id = str(item.get("primary_id") or item.get("id") or "")
                    for art in item.get("articles") or []:
                        akey = _normalize_article_token(art)
                        sk = (lid, akey, ch_primary, raw_id)
                        if sk in seen_source_keys:
                            continue
                        seen_source_keys.add(sk)
                        out[lid][akey].append(
                            {
                                "channel": ch_primary,
                                "id": raw_id,
                                "proof_status": proof_state,
                                "has_lean_proof": bool(item.get("has_lean_proof")),
                                "topic_class": item.get("topic_class", ""),
                                "headline": item.get("title_zh", ""),
                                "quote": item.get("quote", ""),
                                "lean_file": item.get("lean_file", ""),
                                "lean_theorems": list(item.get("lean_theorems") or []),
                            }
                        )

    # Also check sharded `data/defect_findings/*.json` if present (forward-compatible with Lane H)
    shards_dir = root / "data" / "defect_findings"
    if shards_dir.is_dir():
        for shard_file in sorted(shards_dir.glob("*.json")):
            try:
                shard_obj = json.loads(shard_file.read_text(encoding="utf-8"))
            except (OSError, ValueError):
                continue
            if not isinstance(shard_obj, dict):
                continue
            for pl in shard_obj.get("proof_links") or []:
                if isinstance(pl, dict) and pl.get("target_channel") and pl.get("target_id"):
                    key = (str(pl["target_channel"]), str(pl["target_id"]))
                    prev = ledger_status.get(key, {})
                    ledger_status[key] = {
                        **prev,
                        "proof_status": prev.get("proof_status") if prev.get("proof_status") == "confirmed" else "proved_candidate",
                        "has_lean_proof": True,
                        "lean_file": str(pl.get("lean_file") or prev.get("lean_file") or ""),
                        "lean_theorems": list(pl.get("lean_theorems") or prev.get("lean_theorems") or []),
                    }
            for fn in shard_obj.get("findings") or []:
                if not isinstance(fn, dict):
                    continue
                lid = str(fn.get("law_id") or "")
                fid = str(fn.get("id") or "")
                if lid not in statutes_by_id or not fid:
                    continue
                for art in fn.get("articles") or []:
                    akey = _normalize_article_token(art)
                    sk = (lid, akey, "defect_findings_shard", fid)
                    if sk in seen_source_keys:
                        continue
                    seen_source_keys.add(sk)
                    out[lid][akey].append(
                        {
                            "channel": "defect_findings_shard",
                            "id": fid,
                            "proof_status": "proved_candidate" if fn.get("lean_theorems") else "unproved_lead",
                            "has_lean_proof": bool(fn.get("lean_theorems")),
                            "topic_class": str(fn.get("topic_class") or ""),
                            "headline": str(fn.get("title_zh") or ""),
                            "quote": str(fn.get("quote") or ""),
                            "lean_file": str(fn.get("lean_file") or ""),
                            "lean_theorems": list(fn.get("lean_theorems") or []),
                        }
                    )

    # 1) reports/national_300_semantic_audit/survived_candidates.jsonl
    sem_path = root / "reports" / "national_300_semantic_audit" / "survived_candidates.jsonl"
    if sem_path.is_file():
        for line in sem_path.read_text(encoding="utf-8").splitlines():
            if not line.strip():
                continue
            row = json.loads(line)
            lid = by_short.get(str(row.get("short_title") or "")) or by_title.get(str(row.get("title") or ""))
            if not lid:
                continue
            cid = str(row.get("id") or "")
            linfo = ledger_status.get(("national_semantic_300", cid), {})
            has_proof = bool(linfo.get("has_lean_proof", False))
            pstatus = str(linfo.get("proof_status") or ("proved_candidate" if has_proof else "unproved_lead"))
            arts = row.get("articles") or ([row["primary_article"]] if row.get("primary_article") is not None else [])
            for art in arts:
                akey = _normalize_article_token(art)
                sk = (lid, akey, "national_semantic_300", cid)
                if sk in seen_source_keys:
                    continue
                seen_source_keys.add(sk)
                out[lid][akey].append(
                    {
                        "channel": "national_semantic_300",
                        "id": cid,
                        "proof_status": pstatus,
                        "has_lean_proof": has_proof,
                        "category": str(row.get("category") or ""),
                        "topic_class": str(linfo.get("topic_class") or ""),
                        "headline": str(row.get("headline") or ""),
                        "quote": str(row.get("quote") or ""),
                        "counterexample": str(row.get("counterexample") or ""),
                        "lean_file": str(linfo.get("lean_file") or ""),
                        "lean_theorems": list(linfo.get("lean_theorems") or []),
                    }
                )

    # 2) results/national_300_z3/z3_findings.json
    z3_path = root / "results" / "national_300_z3" / "z3_findings.json"
    if z3_path.is_file():
        z3_data = json.loads(z3_path.read_text(encoding="utf-8"))
        for row in z3_data.get("findings", []):
            lid = str(row.get("law_id") or "")
            if lid not in statutes_by_id:
                continue
            zid = str(row.get("id") or "")
            linfo = ledger_status.get(("national_z3_300", zid), {})
            has_proof = bool(linfo.get("has_lean_proof") or row.get("lean_decl"))
            pstatus = str(
                linfo.get("proof_status")
                or ("confirmed" if row.get("reviewStatus") == "confirmed" and has_proof else ("proved_candidate" if has_proof else "unproved_lead"))
            )
            cit = str(row.get("citation_zh") or "")
            same_law_cit = cit.split("×")[0]
            if "×" in cit and "《" not in cit.split("×", 1)[1]:
                same_law_cit += " " + cit.split("×", 1)[1]
            akeys = [str(parse_article_label(m.group(0))) for m in ARTICLE_LABEL_RE.finditer(same_law_cit)]
            if not akeys:
                m_pid = re.search(r"/art([0-9_]+)", str(row.get("provision_id") or ""))
                akeys = [m_pid.group(1)] if m_pid else ["body"]
            theorems = list(linfo.get("lean_theorems") or ([row["lean_decl"]] if row.get("lean_decl") else []))
            for akey in dict.fromkeys(akeys):
                sk = (lid, akey, "national_z3_300", zid)
                if sk in seen_source_keys:
                    continue
                seen_source_keys.add(sk)
                out[lid][akey].append(
                    {
                        "channel": "national_z3_300",
                        "id": zid,
                        "proof_status": pstatus,
                        "has_lean_proof": has_proof,
                        "kind": str(row.get("kind") or ""),
                        "defect_class": str(row.get("defect_class") or ""),
                        "topic_class": str(linfo.get("topic_class") or ""),
                        "headline": str(row.get("explanation_zh") or ""),
                        "quote": str(row.get("words") or ""),
                        "lean_file": str(linfo.get("lean_file") or row.get("lean_file") or ""),
                        "lean_theorems": theorems,
                    }
                )

    # 3) results/national_310/faults.jsonl
    static_path = root / "results" / "national_310" / "faults.jsonl"
    if static_path.is_file():
        for line in static_path.read_text(encoding="utf-8").splitlines():
            if not line.strip():
                continue
            row = json.loads(line)
            cit = str(row.get("citation") or "")
            m_law = re.match(r"《([^》]+)》", cit)
            lid = by_short.get(m_law.group(1)) if m_law else None
            if not lid:
                continue
            fid = str(row.get("id") or "")
            linfo = ledger_status.get(("national_static_300", fid), {})
            has_proof = bool(linfo.get("has_lean_proof", row.get("basis") == "proved"))
            pstatus = str(linfo.get("proof_status") or ("proved_candidate" if has_proof else "unproved_lead"))
            akeys = [str(parse_article_label(m.group(0))) for m in ARTICLE_LABEL_RE.finditer(cit)] or ["body"]
            for akey in dict.fromkeys(akeys):
                sk = (lid, akey, "national_static_300", fid)
                if sk in seen_source_keys:
                    continue
                seen_source_keys.add(sk)
                out[lid][akey].append(
                    {
                        "channel": "national_static_300",
                        "id": fid,
                        "proof_status": pstatus,
                        "has_lean_proof": has_proof,
                        "kind": str(row.get("kind") or ""),
                        "topic_class": str(linfo.get("topic_class") or ""),
                        "headline": str(row.get("explanation") or ""),
                        "quote": str(row.get("words") or ""),
                        "lean_file": str(linfo.get("lean_file") or ""),
                        "lean_theorems": list(linfo.get("lean_theorems") or []),
                    }
                )

    # 4) results/national_300_norms/{norm_tension_candidates,numeric_penalty_catalog}.jsonl
    tension_path = root / "results" / "national_300_norms" / "norm_tension_candidates.jsonl"
    if tension_path.is_file():
        for idx_line, line in enumerate(tension_path.read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip():
                continue
            row = json.loads(line)
            lid = str(row.get("law_id") or "")
            if lid not in statutes_by_id:
                continue
            na = row.get("norm_a") or {}
            nb = row.get("norm_b") or {}
            art_a = _normalize_article_token(na.get("article", ""))
            art_b = _normalize_article_token(nb.get("article", ""))
            tid = hashlib.sha1(
                f"tension|{lid}|{row.get('actor', '')}|{art_a}:{na.get('para')}|{art_b}:{nb.get('para')}|{idx_line}".encode("utf-8")
            ).hexdigest()[:12]
            summary = (
                f"同主体「{row.get('actor', '')}」规范张力候选：第{art_a}条（{na.get('kind', '')}）"
                f"与第{art_b}条（{nb.get('kind', '')}）"
            )
            for akey, quote in ((art_a, str(na.get("quote") or "")), (art_b, str(nb.get("quote") or ""))):
                sk = (lid, akey, "norm_tension_candidates", tid)
                if sk in seen_source_keys:
                    continue
                seen_source_keys.add(sk)
                out[lid][akey].append(
                    {
                        "channel": "norm_tension_candidates",
                        "id": tid,
                        "proof_status": "unproved_lead",
                        "has_lean_proof": False,
                        "actor": str(row.get("actor") or ""),
                        "paired_articles": sorted(dict.fromkeys([art_a, art_b])),
                        "headline": summary,
                        "quote": quote,
                        "lean_file": "",
                        "lean_theorems": [],
                    }
                )

    return out


def load_numeric_catalog_counts(root: Path) -> dict[tuple[str, str], int]:
    """Count `numeric_penalty_catalog.jsonl` rows per `(law_id, article_key)` if present."""
    counts: dict[tuple[str, str], int] = Counter()
    num_path = root / "results" / "national_300_norms" / "numeric_penalty_catalog.jsonl"
    if not num_path.is_file():
        return counts
    for line in num_path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        lid = str(row.get("law_id") or "")
        akey = _normalize_article_token(row.get("article", ""))
        if lid and akey:
            counts[(lid, akey)] += 1
    return counts


# ---------------------------------------------------------------------------
# Exact Rational / Integer Solvers (+ Optional Z3 Cross-Verification)
# ---------------------------------------------------------------------------


def _frac_str(val: Fraction) -> str:
    return str(val.numerator) if val.denominator == 1 else f"{val.numerator}/{val.denominator}"


def _format_unit_witness(val: Fraction, unit: str) -> str:
    if unit == "yuan":
        return _fmt_exact_yuan(val)
    if unit == "meter":
        if val >= 1000 and (val / 1000).denominator == 1:
            return f"{int(val / 1000)} 公里（{int(val)} 米）"
        return f"{_frac_str(val)} 米"
    if unit == "gram":
        if val >= 1000000 and (val / 1000000).denominator == 1:
            return f"{int(val / 1000000)} 吨（{int(val)} 克）"
        if val >= 1000 and (val / 1000).denominator == 1:
            return f"{int(val / 1000)} 公斤（{int(val)} 克）"
        return f"{_frac_str(val)} 克"
    if unit == "pct":
        pct = val * 100
        if pct.denominator == 1:
            return f"{pct.numerator}%"
        return f"{float(pct):.4f}".rstrip("0").rstrip(".") + f"%（精确比例 {_frac_str(val)}）"
    unit_zh = {
        "day": "日",
        "month": "个月",
        "year": "年",
        "age_year": "周岁",
        "person": "人",
        "multiple": "倍",
    }.get(unit, unit)
    return f"{_frac_str(val)} {unit_zh}".strip()


def solve_boundary_anomaly(
    *,
    anomaly_kind: str,
    threshold_a: Fraction,
    threshold_b: Fraction | None = None,
    integer_domain: bool = False,
) -> dict[str, Any]:
    """Compute exact rational/integer boundary witness `x*` via `Fraction` (+ optional Z3 check)."""
    tb = threshold_a if threshold_b is None else threshold_b
    if anomaly_kind == "boundary_collision":
        if threshold_a != tb:
            return {"sat": False}
        x_star = threshold_a
        z3_verified = False
        if z3 is not None:
            x = z3.Real("x")
            q = z3.Q(int(x_star.numerator), int(x_star.denominator))
            sol = z3.Solver()
            sol.add(x >= q, x <= q)
            z3_verified = sol.check() == z3.sat
        return {
            "sat": True,
            "witness_x": _frac_str(x_star),
            "witness_fraction": x_star,
            "solver": "exact_fraction+z3" if z3_verified else "exact_fraction",
            "z3_verified": z3_verified,
        }

    if anomaly_kind == "boundary_gap":
        if threshold_a == tb:
            x_star = threshold_a
        elif integer_domain and threshold_a.denominator == 1 and tb.denominator == 1 and tb - threshold_a == 2:
            # Discrete integer gap: x <= A vs x >= A + 2 leaves x* = A + 1 uncovered
            x_star = threshold_a + 1
        else:
            return {"sat": False}
        z3_verified = False
        if z3 is not None:
            if threshold_a == tb:
                x = z3.Real("x")
                q = z3.Q(int(x_star.numerator), int(x_star.denominator))
                sol = z3.Solver()
                sol.add(z3.Not(x > q), z3.Not(x < q))
                z3_verified = sol.check() == z3.sat
            else:
                xi = z3.Int("x")
                sol = z3.Solver()
                sol.add(xi > int(threshold_a), xi < int(tb))
                z3_verified = sol.check() == z3.sat
        return {
            "sat": True,
            "witness_x": _frac_str(x_star),
            "witness_fraction": x_star,
            "solver": "exact_fraction+z3" if z3_verified else "exact_fraction",
            "z3_verified": z3_verified,
        }

    return {"sat": False}


def solve_penalty_cliff_fen(
    *,
    mode: str,
    threshold_fen: int,
    fix_lo_fen: int,
    fix_hi_fen: int,
    prop_lo: Fraction,
    prop_hi: Fraction,
) -> dict[str, Any]:
    """Exact integer (`fen`) + `Fraction` solver for proportional vs fixed-amount penalty cliffs.

    Modes:
      - `threshold_lt`: base < threshold_fen -> [fix_lo_fen, fix_hi_fen];
                        base >= threshold_fen -> [prop_lo * base, prop_hi * base].
      - `zero_fallback`: base == 0 -> [fix_lo_fen, fix_hi_fen];
                         base >= 100 (1 RMB = 100 fen, plus 1 fen check) -> [prop_lo * base, prop_hi * base].
      - `severity_prop_vs_fixed`: lighter tier -> [fix_lo_fen, fix_hi_fen];
                                  heavier tier -> [prop_lo * base, prop_hi * base] for base >= 100.
      - `severity_zero_allowed`: heavier tier allows base == 0 without fallback -> x_min = 0.
    """
    if mode == "threshold_lt":
        x_min = max(1, threshold_fen)
    elif mode == "severity_zero_allowed":
        x_min = 0
    else:
        # Use 100 fen (1 RMB) as canonical minimum positive base when 1 RMB inverts;
        # otherwise fall back to 1 fen (0.01 RMB) if inversion only occurs in (0, 1 RMB).
        x_min = 100 if (prop_hi * 100 < fix_hi_fen or (fix_lo_fen > 0 and prop_lo * 100 < fix_lo_fen)) else 1

    # Since prop_hi >= 0 and prop_lo >= 0, p * x is non-decreasing in x >= x_min;
    # thus the minimum integer witness >= x_min satisfying p * x < bound is always x = x_min!
    ceil_inv = prop_hi * x_min < fix_hi_fen
    floor_inv = fix_lo_fen > 0 and (prop_lo * x_min < fix_lo_fen)
    complete_inv = fix_lo_fen > 0 and (prop_hi * x_min < fix_lo_fen)

    ceil_x = x_min if ceil_inv else None
    floor_x = x_min if floor_inv else None
    complete_x = x_min if complete_inv else None
    witness_x = ceil_x if ceil_x is not None else floor_x

    z3_verified = False
    if z3 is not None and witness_x is not None:
        opt = z3.Optimize()
        xv = z3.Int("x_fen")
        if ceil_inv:
            opt.add(xv >= x_min, int(prop_hi.numerator) * xv < fix_hi_fen * int(prop_hi.denominator))
        else:
            opt.add(xv >= x_min, int(prop_lo.numerator) * xv < fix_lo_fen * int(prop_lo.denominator))
        opt.minimize(xv)
        if opt.check() == z3.sat:
            z3_verified = int(opt.model()[xv].as_long()) == witness_x

    ceil_upper_fen = (Fraction(fix_hi_fen) / prop_hi) if prop_hi > 0 else None
    floor_upper_fen = (Fraction(fix_lo_fen) / prop_lo) if (fix_lo_fen > 0 and prop_lo > 0) else None
    complete_upper_fen = (Fraction(fix_lo_fen) / prop_hi) if (fix_lo_fen > 0 and prop_hi > 0) else None

    return {
        "has_inversion": ceil_inv or floor_inv,
        "ceiling_inversion": ceil_inv,
        "floor_inversion": floor_inv,
        "complete_interval_inversion": complete_inv,
        "base_x_fen": witness_x,
        "floor_witness_x_fen": floor_x,
        "complete_witness_x_fen": complete_x,
        "lighter_or_low_floor_fen": fix_lo_fen,
        "lighter_or_low_ceil_fen": fix_hi_fen,
        "heavier_or_high_floor_at_witness_fen": _frac_str(prop_lo * witness_x) if witness_x is not None else None,
        "heavier_or_high_ceil_at_witness_fen": _frac_str(prop_hi * witness_x) if witness_x is not None else None,
        "ceiling_band_upper_fen": _frac_str(ceil_upper_fen) if ceil_upper_fen is not None else None,
        "floor_band_upper_fen": _frac_str(floor_upper_fen) if floor_upper_fen is not None else None,
        "complete_band_upper_fen": _frac_str(complete_upper_fen) if complete_upper_fen is not None else None,
        "solver": "exact_fen+z3" if z3_verified else "exact_fen",
        "z3_verified": z3_verified,
    }


def solve_voting_denominator_witness(ratio: Fraction, *, strict_gt: bool) -> dict[str, Any]:
    """Construct minimal exact integer pools `(total_pool, sub_pool, yes_votes)` where
    `yes_votes / sub_pool` passes the threshold while `yes_votes / total_pool` fails."""
    # Search small clean integer pools so the counterexample is immediately readable in Lean 4
    def passes(yes: int, denom: int) -> bool:
        if denom <= 0:
            return False
        lhs = Fraction(yes, denom)
        return lhs > ratio if strict_gt else lhs >= ratio

    for sub_pool in range(2, 30):
        for yes in range(1, sub_pool + 1):
            if not passes(yes, sub_pool):
                continue
            for total_pool in range(sub_pool + 1, sub_pool + 30):
                if not passes(yes, total_pool):
                    return {
                        "ratio": _frac_str(ratio),
                        "comparator": ">" if strict_gt else ">=",
                        "total_pool": total_pool,
                        "sub_pool": sub_pool,
                        "yes_votes": yes,
                        "sub_pool_share": _frac_str(Fraction(yes, sub_pool)),
                        "total_pool_share": _frac_str(Fraction(yes, total_pool)),
                        "passes_under_sub_pool": True,
                        "passes_under_total_pool": False,
                    }
    # Fallback algebraic witness
    sub_pool = int(ratio.denominator) * 2
    yes = int(ratio.numerator) * 2 + (1 if strict_gt else 0)
    total_pool = sub_pool * 3
    return {
        "ratio": _frac_str(ratio),
        "comparator": ">" if strict_gt else ">=",
        "total_pool": total_pool,
        "sub_pool": sub_pool,
        "yes_votes": yes,
        "sub_pool_share": _frac_str(Fraction(yes, sub_pool)),
        "total_pool_share": _frac_str(Fraction(yes, total_pool)),
        "passes_under_sub_pool": True,
        "passes_under_total_pool": False,
    }


# ---------------------------------------------------------------------------
# SharedDeterministic Regexes for the 6 Detectors
# ---------------------------------------------------------------------------

def _comp_pattern_guard_tokens(pat: str) -> tuple[str, ...]:
    if pat.endswith(")以上"):
        return ("以上",)
    if pat.endswith(")(?:以下|以内)"):
        return ("以下", "以内")
    if "(?:超过|高于|多于|大于)" in pat:
        return ("超过", "高于", "多于", "大于")
    if "低于|少于|小于" in pat:
        return ("低于", "少于", "小于", "满", "不足", "未达到")
    if "(?:达到|年满|已满|" in pat:
        return ("达到", "满")
    return ()


_SCAN_UNITS = "亿元|万元|千元|百元|十元|元|公里|千米|米|吨|公斤|千克|克|周岁|年|个月|月|日|天|人|名|倍|%"
_VAL_PATTERN = comparison_value_pattern(_SCAN_UNITS)
_COMP_PATTERNS = comparison_patterns(_VAL_PATTERN)
_COMPILED_COMP_PATTERNS: tuple[tuple[re.Pattern[str], str, tuple[str, ...]], ...] = tuple(
    (re.compile(pat), op, _comp_pattern_guard_tokens(pat)) for pat, op in _COMP_PATTERNS
)
_COMP_FAST_GUARD_RE = re.compile(r"以上|以下|以内|超过|高于|多于|大于|低于|少于|小于|不足|未达到|达到|满")
_FOLLOWING_UPPER_RE = re.compile(rf"{_VAL_PATTERN}(?:以下|以内)")
_SANCTION_TAIL_RE = re.compile(r"(?:的)?(?:罚款|罚金|有期徒刑|拘役|管制|行政拘留|拘留|没收)")
_NEGATION_PREFIX_RE = re.compile(r"(?:不足|未满|不满|不超过|不得超过|不高于|不多于|低于|少于|未达到)\s*$")
_PRECEDING_GE_TO_RE = re.compile(r"(?:以上|至)$")
_AGE_YEARS_RE = re.compile(rf"(?<![未不])(?:年满|已满)({CN_INT_N})周岁")
_CONSEQ_LEAD_RE = re.compile(r"^的?\s*[，,]\s*")
_AFTER_DE_COMMA_RE = re.compile(r"(?:的)?[，,]")
_AGE_LE_RE = re.compile(rf"({CN_INT_N})周岁以下")
_AGE_GE_RE = re.compile(rf"(?:(?<![未不])(?:年满|已满)({CN_INT_N})周岁|({CN_INT_N})周岁以上(?!{CN_INT_N}周岁以下))")
_QUAL_ROLE_RE = re.compile(r"(?:担任|条件|资格|录用|聘任|任职)")
_DISMISS_ROLE_RE = re.compile(r"(?:免职|退休|终止|辞退|不得担任|解聘)")

_YUAN_U = r"(?:亿元|万元|千元|百元|十元|元)"
_GROUPED_N = r"[0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]+)?"
_GROUPED_N_RE = re.compile(_GROUPED_N)
_FINE_N = rf"(?:{_GROUPED_N}|{CN_N})"
_FINE_START = r"(?<![一二三四五六七八九十百千万亿两零〇0-9点.])(?<![0-9],)"
_AMT_RE = rf"{_FINE_START}({_FINE_N})({_YUAN_U})"
_RATE_TOK = rf"{_FINE_START}(?:百分之{_FINE_N}|千分之{_FINE_N}|万分之{_FINE_N}|{_FINE_N}倍|{_FINE_N}%)"
_DED_SUB_RE = re.compile(rf"减除费用{_AMT_RE}")
_DED_PCT_RE = re.compile(rf"减除百分之({CN_N})的费用")
_RATE_PARSE_RES: tuple[tuple[re.Pattern[str], int], ...] = (
    (re.compile(rf"百分之({_FINE_N})"), 100),
    (re.compile(rf"千分之({_FINE_N})"), 1000),
    (re.compile(rf"万分之({_FINE_N})"), 10000),
    (re.compile(rf"({_FINE_N})%"), 100),
    (re.compile(rf"({_FINE_N})倍"), 1),
)
_SENT_PERIOD_SPLIT_RE = re.compile(r"(?<=。)")
_AMT_GE_RE = re.compile(rf"{_AMT_RE}以上")
_LE_COND_RES: tuple[re.Pattern[str], ...] = (
    re.compile(rf"(?:在|额|得|值|入|款|价){_AMT_RE}以下"),
    re.compile(rf"{_AMT_RE}以下(?:的)?[，,]"),
)
_LIGHT_STAGE_RE = re.compile(r"(?:不具有|尚未实施|尚未发行)")
_HEAVY_STAGE_RE = re.compile(r"(?:情节严重|已经发行|具有或者可能具有|造成严重)")
_SEVERE_STAGE_RE = re.compile(r"(?:情节严重|情节特别严重)")
_PAREN_SPAN_RE = re.compile(r"[（(][^）)]*[）)]")
_ACTOR_SEP_RE = re.compile(r"[\s，,、；;]+")
_NON_CJK_RE = re.compile(r"[^\u4e00-\u9fff]")
_NON_CJK_ALNUM_RE = re.compile(r"[^\u4e00-\u9fff0-9]")
_VOTING_TOTAL_POOL_RE = re.compile(r"(?:总额|全体|代表[^，。；]{0,16}表决权|所持表决权|有表决权)")
_VOTING_CREDITOR_TOTAL_RE = re.compile(r"(?:总额|全体|有表决权的债权人|所持表决权)")
_DEADLINE_EXCL_RE = re.compile(r"(?:不计算在内|扣除|除外)")
_REF_SENT_SPLIT_RE = re.compile(r"(?<=[。；;\n])")
_AMEND_HIST_RE = re.compile(r"(?:修改前|修订前|原第[零〇一二三四五六七八九十百千万0-9]+条)")

_PROP_RANGE_FINE_RE = re.compile(rf"({_RATE_TOK})(?:以上|至)({_RATE_TOK})(?:以下)?(?:的)?(?:罚款|罚金)")
_PROP_SINGLE_FINE_RE = re.compile(rf"({_RATE_TOK})(?:以下)?(?:的)?(?:罚款|罚金)")
_FIX_RANGE_FINE_RE = re.compile(rf"{_AMT_RE}(?:以上|至){_AMT_RE}(?:以下)?(?:的)?(?:罚款|罚金)")
_FIX_SINGLE_FINE_RE = re.compile(rf"{_AMT_RE}以下(?:的)?(?:罚款|罚金)")
_FLOOR_CLAMP_RE = re.compile(r"不足[^，。；]{1,16}的，按[^，。；]{1,16}计算")
_PERSONAL_ACTOR_RE = re.compile(r"(?:直接负责的主管人员|其他直接责任人员|法定代表人|主要负责人|个人责任|对个人处)")
_LT_THRESHOLD_RE = re.compile(rf"(?:不足|不满|低于|未达到){_AMT_RE}")
_ZERO_BASE_RE = re.compile(
    r"(?:没有|无|未取得|无法计算)(?:违法所得|货值金额|违法经营额|销售额|营业额|采出|销售|收入|非法财物|应纳税|所得)"
)

_STRICT_MIN_RE = re.compile(r"(?<!不)(?<!不得)超过[^，。；]{0,20}最低[^，。；]{0,16}")

_EXCEPTION_MARKER_RE = re.compile(
    r"(?:但[^。；]*除外|但是|除[^，。；]{1,35}外|前款|前两款|前三款|前条|"
    r"另有规定|(?:依照|按照|根据|依据)(?:本法)?第[零〇一二三四五六七八九十百千万两0-9]+条)"
)

_VOTING_KEYWORD_RE = re.compile(r"(?:表决|决议|决定|选举|通过|同意|赞成)")
_VOTING_RATIO_ALT = r"过半数|半数以上|二分之一以上|三分之二以上|四分之三以上|五分之四以上"
_VOTING_RATIO_SPECS: tuple[tuple[re.Pattern[str], Fraction, bool, str], ...] = (
    (re.compile(r"过半数"), Fraction(1, 2), True, "过半数"),
    (re.compile(r"半数以上"), Fraction(1, 2), False, "半数以上"),
    (re.compile(r"二分之一以上"), Fraction(1, 2), False, "二分之一以上"),
    (re.compile(r"三分之二以上"), Fraction(2, 3), False, "三分之二以上"),
    (re.compile(r"四分之三以上"), Fraction(3, 4), False, "四分之三以上"),
    (re.compile(r"五分之四以上"), Fraction(4, 5), False, "五分之四以上"),
)
_VOTING_RATIO_MAP: dict[str, tuple[Fraction, bool]] = {
    label: (frac, strict_gt) for _, frac, strict_gt, label in _VOTING_RATIO_SPECS
}
_VOTING_PASS_CLAUSE_RE = re.compile(
    rf"(?P<prefix>[^，。；\n]{{0,48}}?)(?P<ratio>{_VOTING_RATIO_ALT})(?P<mid>[^，。；\n]{{0,18}}?)(?P<verb>通过|同意|赞成|表决通过|选举产生|始得当选|决定)"
)
_VOTING_REVERSE_PASS_CLAUSE_RE = re.compile(
    rf"(?P<verb>通过|同意|赞成|作出决议|作出决定|表决)(?P<mid>[^，。；\n]{{0,16}}?)(?:须|应当|由|经|以)(?P<prefix>[^，。；\n]{{0,24}}?)(?P<ratio>{_VOTING_RATIO_ALT})"
)
_VOTING_NON_PASS_FILTER_RE = re.compile(
    r"(?:出席[^，。；\n]{0,8}(?:方可|始得|才可)|参加[^，。；\n]{0,8}(?:方可|始得)|参与表决|"
    r"推举一名|候选人人数|当选人数|当选代表的人数|不得在公司担任|提议召开|请求召开)"
)
_EXPLICIT_VOTING_DENOM_RE = re.compile(
    r"(?:全体|总数|总额|总人数|总和|全部|实有|应到|"
    r"出席|到会|参加(?:会议|大会|投票|表决)|参与表决|投票(?:人员|的村民|的选民|的代表)|在场|"
    r"(?:代表|持有|占|所持)[^，。；\n]{0,20}(?:表决权|股份|出资|债权|份额|面积)|"
    r"有表决权(?:的)?|无关联关系(?:的)?(?:董事|股东|委员|成员))"
)
_CONFLICTING_SINGLE_CLAUSE_DENOM_RE = re.compile(
    r"(?:(?:出席|到会|在场)[^，。；\n并且]{0,14}(?:全体|总数|总额)|(?:全体|总数|总额)[^，。；\n并且]{0,14}(?:出席|到会|在场))"
)
_VOTING_EXCLUSION_RE = re.compile(
    r"(?:没有表决权|不享有表决权|不得行使表决权|无表决权|表决权受限制|回避表决|不得参与表决|"
    r"无关联关系|丧失其未缴纳出资的股权|丧失的股权|类别股)"
)

_RECONSIDER_RE = re.compile(
    rf"(?:可以|应当)?(?:(?:自|在)[^，。；]{{0,28}}之日起|在)({CN_INT_N})日(?:内|以内)(?:向[^，。；]{{0,32}})?申请(?:行政)?复议"
)
_JUDICIAL_RECONSIDER_FILTER_RE = re.compile(r"(?:人民法院[^。；]{0,20}裁定|裁定[^。；]{0,16}申请复议|向[^，。；]{0,12}人民法院申请复议|赔偿义务机关)")

_ADMIN_LIT_DAYS_RE = re.compile(
    rf"(?:可以|应当)?(?:(?:自|在)[^，。；]{{0,30}}之日起|在)({CN_INT_N})(日|个月)(?:内|以内)"
    r"(?:直接)?向人民法院(?:提起(?:行政)?诉讼|起诉)"
)
_ADMIN_CONTEXT_RE = re.compile(
    r"(?:行政|处罚|罚款|吊销|没收|征收|强制|责令|税务|海关|公安|机关|主管部门|监督管理部门|登记机关)"
)
_CIVIL_OR_POST_RECON_LIT_FILTER_RE = re.compile(
    r"(?:复议决定|复议期满|仲裁裁决|调解书|股东会|董事会|失权|债权人会议|破产|解除劳动合同|专利复审|商标评审)"
)

_CAP_DURATION_RE = re.compile(rf"(?:期限|有效期)(?:不得超过|不超过)({CN_INT_N})(年|个月|日)")
_LEAD_DURATION_RE = re.compile(rf"(?:届满|期满)(?:前|的)({CN_INT_N})(年|个月|日)(?:以前|前)")
_OBJECTION_DAYS_RE = re.compile(rf"({CN_INT_N})日(?:内|以内)[^。]{{0,45}}(?:提出意见|陈述和申辩|提出异议)")
_SUBMIT_REVIEW_DAYS_RE = re.compile(rf"({CN_INT_N})日(?:内|以内)[^。]{{0,45}}(?:报请[^，。；]*复核|报请批准)")
_OUTER_TOTAL_DAYS_RE = re.compile(rf"(?:总期限|办结期限|审查期限|决定期限)(?:不得超过|不超过)({CN_INT_N})日")
_STAGE_DAYS_RE = re.compile(rf"(?:应当|须)?(?:自|在)[^，。；]{{1,22}}(?:之日起|后)({CN_INT_N})日(?:内|以内)")

_PREV_PARA_RE = re.compile(r"前款")
_PREV_N_PARA_RE = re.compile(rf"前({NUMERAL})款")
_THIS_ART_PARA_RE = re.compile(rf"本条第({NUMERAL})款")
_PREV_ART_RE = re.compile(rf"前条(?:第({NUMERAL})款)?")
_SELF_CHAIN_RE = re.compile(
    r"(?:本法典|本法|本条例|本规定|本决定|本办法)(?P<chain>"
    + ARTICLE_LABEL
    + r"(?:(?:、|和|或者|以及|及|至)"
    + ARTICLE_LABEL
    + r")+)"
)
_SELF_CITE_RE = re.compile(
    r"(?:本法典|本法|本条例|本规定|本决定|本办法)(?P<art>"
    + ARTICLE_LABEL
    + r")(?:第(?P<para>"
    + NUMERAL
    + r")款)?"
)
_BARE_INTERNAL_ART_RE = re.compile(
    r"(?<![》法典例定办法则])(?:依照|按照|根据|适用|违反|符合|属于)(?P<art>"
    + ARTICLE_LABEL
    + r")(?:第(?P<para>"
    + NUMERAL
    + r")款)?"
)


def _full_digest(seed: str) -> str:
    return hashlib.sha1(seed.encode("utf-8")).hexdigest()


def _deterministic_id(seed: str) -> str:
    return _full_digest(seed)[:12]


def _allocate_unique_finding_id(seed: str, seen_ids: dict[str, str]) -> str:
    """Allocate a deterministic hex ID for canonical `seed`, expanding prefix length on any hash collision."""
    full = _full_digest(seed)
    for length in (12, 16, 20, 24, 32, 40):
        cand = full[:length]
        prev = seen_ids.get(cand)
        if prev is None or prev == seed:
            seen_ids[cand] = seed
            return cand
    raise ValueError(f"Irreconcilable SHA-1 identity collision between {seed!r} and {seen_ids.get(full)!r}")


def _live_paragraph_texts(article: ArticleRecord) -> list[tuple[str, str]]:
    """Return `(para_no, paragraph_text)` for all active paragraphs, falling back to `("", full_text)`."""
    units: list[tuple[str, str]] = []
    for pno, pst in article.paragraphs:
        if pst != "inForce":
            continue
        ptxt = article.paragraph_text(pno)
        if ptxt:
            units.append((pno, ptxt))
    if not units:
        full = article.full_text()
        if full:
            units.append(("", full))
    return units


def _article_para_label_zh(article: ArticleRecord, paragraphs: list[str] | tuple[str, ...]) -> str:
    cleaned = [str(p).strip() for p in paragraphs if str(p).strip()]
    if cleaned and (len(article.paragraphs) > 1 or len(cleaned) > 1 or cleaned[0] != "1"):
        if len(cleaned) == 1:
            return f"第{article.article_key}条第{cleaned[0]}款"
        return f"第{article.article_key}条第{'、'.join(cleaned)}款"
    return f"第{article.article_key}条"


def _verbatim_sentences(block: str) -> list[str]:
    out: list[str] = []
    for raw in _SENT_PERIOD_SPLIT_RE.split(block):
        s = raw.strip()
        if s and s in block:
            out.append(s)
    return out


def _pick_verbatim_quote(article: ArticleRecord, needle: str = "", para_no: str = "") -> str:
    """Return a 100% verbatim quote from `CnLawNational/N` or `corpus/` containing `needle`.

    When `para_no` is provided and paragraph-scoped norms/corpus exist for `para_no`,
    searches strictly within that paragraph so cross-paragraph findings with shared
    clauses never steal another paragraph's quote.
    When `needle` is provided, NEVER falls back to an unrelated first sentence: returns `""`
    if no verbatim source contains `needle`.
    """
    if para_no:
        para_candidates: list[str] = []
        if para_no in article.norms_by_para:
            para_candidates.extend(n.quote for n in article.norms_by_para[para_no] if n.quote)
        if para_no in article.corpus_paras and article.corpus_paras[para_no]:
            cp = article.corpus_paras[para_no]
            if len(cp) <= 240:
                para_candidates.append(cp)
                para_candidates.extend(_verbatim_sentences(cp))
            else:
                para_candidates.extend(_verbatim_sentences(cp))
                para_candidates.append(cp)
        if para_candidates:
            if needle:
                for q in para_candidates:
                    if needle in q:
                        return q
                return ""
            return para_candidates[0]

    candidates: list[str] = []
    candidates.extend(n.quote for _, n in article.all_norms() if n.quote)
    for cp in article.corpus_paras.values():
        if cp:
            candidates.extend(_verbatim_sentences(cp))
            candidates.append(cp)
    if article.corpus_text:
        candidates.extend(_verbatim_sentences(article.corpus_text))
        candidates.append(article.corpus_text)

    if needle:
        for q in candidates:
            if needle in q:
                return q
        return ""
    return candidates[0] if candidates else ""


# ---------------------------------------------------------------------------
# Detector 1: `boundary_collision_or_gap`
# ---------------------------------------------------------------------------


def _normalize_comp_match(m: re.Match[str]) -> tuple[str, Fraction] | None:
    if m.group(1):
        v = parse_comparison_number(m, 1)
        return ("pct", v / 100) if v is not None else None
    if m.group(2) and m.group(3):
        d = parse_comparison_number(m, 2, integer_only=True)
        n = parse_comparison_number(m, 3, integer_only=True)
        return ("pct", n / d) if (d and n is not None) else None
    v = parse_comparison_number(m, 4)
    u = m.group(5)
    if v is None:
        return None
    yuan_mult = {"元": 1, "十元": 10, "百元": 100, "千元": 1000, "万元": 10000, "亿元": 100000000}
    if u in yuan_mult:
        return ("yuan", v * yuan_mult[u])
    meter_mult = {"米": 1, "千米": 1000, "公里": 1000}
    if u in meter_mult:
        return ("meter", v * meter_mult[u])
    gram_mult = {"克": 1, "千克": 1000, "公斤": 1000, "吨": 1000000}
    if u in gram_mult:
        return ("gram", v * gram_mult[u])
    if u == "%":
        return ("pct", v / 100)
    if u in ("日", "天"):
        return ("day", v)
    if u in ("个月", "月"):
        return ("month", v)
    if u == "年":
        return ("year", v)
    if u == "周岁":
        return ("age_year", v)
    if u in ("人", "名"):
        return ("person", v)
    if u == "倍":
        return ("multiple", v)
    return (u, v)


def _clause_around(text: str, start: int, end: int) -> tuple[int, str]:
    """Return `(clause_index, clause_text)` delimited by `。`, `；`, or newline."""
    left = max(text.rfind("。", 0, start), text.rfind("；", 0, start), text.rfind("\n", 0, start))
    right_candidates = [idx for idx in (text.find("。", end), text.find("；", end), text.find("\n", end)) if idx >= 0]
    right = min(right_candidates) if right_candidates else len(text)
    clause_idx = text[: left + 1].count("。") + text[: left + 1].count("；") + text[: left + 1].count("\n")
    return clause_idx, text[left + 1 : right].strip()


def _is_continuous_deduction_at_boundary(clause_le: str, clause_ge: str, threshold: Fraction) -> bool:
    """Exclude algebraically continuous tax/fee deduction stitches (e.g. IIT Art. 6(4) at 4,000 RMB:
    `4000 - 800 == 4000 * (1 - 20%) == 3200`)."""
    if "减除" not in clause_le or "减除" not in clause_ge:
        return False
    m_sub = _DED_SUB_RE.search(clause_le)
    m_pct = _DED_PCT_RE.search(clause_ge)
    if m_sub and m_pct:
        ded_num = parse_cn_number(m_sub.group(1))
        pct_num = parse_cn_number(m_pct.group(1))
        ym = {"元": 1, "十元": 10, "百元": 100, "千元": 1000, "万元": 10000, "亿元": 100000000}.get(m_sub.group(2))
        if ded_num is not None and pct_num is not None and ym is not None:
            ded_yuan = ded_num * ym
            if threshold - ded_yuan == threshold * (Fraction(1) - pct_num / 100):
                return True
    return False


def _consequence_signature(clause: str, token: str) -> str:
    """Extract the post-condition consequence phrase of a clause to verify divergence."""
    pos = clause.find(token)
    tail = clause[pos + len(token) :] if pos >= 0 else clause
    tail = _CONSEQ_LEAD_RE.sub("", tail).strip()
    return tail


def _custodial_penalty_kind(clause: str) -> str:
    has_juyi = "拘役" in clause
    has_youqi = "有期徒刑" in clause
    if has_juyi and not has_youqi:
        return "juyi"
    if has_youqi and not has_juyi:
        return "youqi"
    return ""


def _extract_article_comparisons(article: ArticleRecord) -> list[dict[str, Any]]:
    full = article.full_text()
    if not full or _COMP_FAST_GUARD_RE.search(full) is None:
        return []
    entries: list[dict[str, Any]] = []
    clause_offset = 0
    for pno, ptxt in _live_paragraph_texts(article):
        if _COMP_FAST_GUARD_RE.search(ptxt) is not None:
            for pat_re, op, guard_tokens in _COMPILED_COMP_PATTERNS:
                if guard_tokens and not any(tok in ptxt for tok in guard_tokens):
                    continue
                for m in pat_re.finditer(ptxt):
                    nv = _normalize_comp_match(m)
                    if nv is None:
                        continue
                    # Guard negation prefixes before positive `>=` / `>` bounds (e.g. `不足五万元以上` / `不超过...`)
                    if op in (">=", ">") and _NEGATION_PREFIX_RE.search(ptxt[max(0, m.start() - 6) : m.start()]):
                        continue
                    after = ptxt[m.end() : m.end() + 14]
                    if _SANCTION_TAIL_RE.match(after):
                        continue
                    if op == ">=":
                        following = _FOLLOWING_UPPER_RE.match(ptxt, m.end())
                        if following is not None and _normalize_comp_match(following) is not None:
                            continue
                    if op == "<=" and _PRECEDING_GE_TO_RE.search(ptxt[max(0, m.start() - 4) : m.start()]):
                        continue
                    c_idx, clause = _clause_around(ptxt, m.start(), m.end())
                    conseq = _consequence_signature(clause, m.group(0))
                    entries.append(
                        {
                            "article_key": article.article_key,
                            "para_no": pno,
                            "para_text": ptxt,
                            "op": op,
                            "unit": nv[0],
                            "val": nv[1],
                            "start": m.start(),
                            "end": m.end(),
                            "token": m.group(0),
                            "clause_idx": clause_offset + c_idx,
                            "clause": clause,
                            "conseq": conseq,
                            "custodial_kind": _custodial_penalty_kind(clause) if nv[0] in ("month", "year") else "",
                        }
                    )
        # Also include `年满X周岁` (`>= X`, guarded against `未满`/`不满`) for age qualification/dismissal collisions
        if "周岁" in ptxt and "满" in ptxt:
            for m in _AGE_YEARS_RE.finditer(ptxt):
                v = parse_cn_number(m.group(1))
                if v is not None and v.denominator == 1:
                    c_idx, clause = _clause_around(ptxt, m.start(), m.end())
                    entries.append(
                        {
                            "article_key": article.article_key,
                            "para_no": pno,
                            "para_text": ptxt,
                            "op": ">=",
                            "unit": "age_year",
                            "val": v,
                            "start": m.start(),
                            "end": m.end(),
                            "token": m.group(0),
                            "clause_idx": clause_offset + c_idx,
                            "clause": clause,
                            "conseq": _consequence_signature(clause, m.group(0)),
                            "custodial_kind": "",
                        }
                    )
        clause_offset += ptxt.count("。") + ptxt.count("；") + ptxt.count("\n") + 1
    return entries


def detect_boundary_collision_or_gap(statute: StatuteScanInput) -> list[dict[str, Any]]:
    findings: list[dict[str, Any]] = []
    seen_seeds: set[str] = set()
    seen_ids: dict[str, str] = {}
    live_articles = [a for a in statute.articles if a.article_key not in statute.deleted_keys]
    comps_by_art: dict[str, list[dict[str, Any]]] = {
        a.article_key: _extract_article_comparisons(a) for a in live_articles
    }

    for idx, art in enumerate(live_articles):
        comps = comps_by_art[art.article_key]
        by_uv: dict[tuple[str, Fraction], list[dict[str, Any]]] = defaultdict(list)
        by_puv: dict[tuple[str, str, Fraction], list[dict[str, Any]]] = defaultdict(list)
        by_unit: dict[str, list[dict[str, Any]]] = defaultdict(list)
        by_punit: dict[tuple[str, str], list[dict[str, Any]]] = defaultdict(list)
        for c in comps:
            by_uv[(c["unit"], c["val"])].append(c)
            by_puv[(c["para_no"], c["unit"], c["val"])].append(c)
            by_unit[c["unit"]].append(c)
            by_punit[(c["para_no"], c["unit"])].append(c)

        # 1A) Same-article strict inequality vacuum (`> V` vs `< V` without `>=` / `<=`)
        #     and inclusive endpoint collision (`>= V` vs `<= V` across distinct divergent clauses).
        #     Evaluate intra-paragraph pairs first so cross-paragraph identical thresholds never swallow each other;
        #     fall back to cross-paragraph pairing within the article only when neither paragraph had an intra-paragraph pair.
        para_matched_gap_uv: set[tuple[str, str, Fraction]] = set()
        para_matched_col_uv: set[tuple[str, str, Fraction]] = set()

        for (pno, unit, val), lst in sorted(by_puv.items(), key=lambda kv: (kv[0][0], kv[0][1], kv[0][2])):
            ops = {c["op"] for c in lst}
            paras = [pno] if pno else []
            para_tag = f"|p{pno}" if pno else ""
            loc_zh = _article_para_label_zh(art, paras)
            if ">" in ops and "<" in ops and ">=" not in ops and "<=" not in ops:
                gt_c = next(c for c in lst if c["op"] == ">")
                lt_c = next(c for c in lst if c["op"] == "<")
                solved = solve_boundary_anomaly(anomaly_kind="boundary_gap", threshold_a=val)
                if solved["sat"]:
                    w_disp = _format_unit_witness(val, unit)
                    seed = f"scan|boundary_gap|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{_frac_str(val)}"
                    legacy_seed = f"scan|boundary_gap|{statute.law_id}|{art.article_key}|{unit}|{_frac_str(val)}"
                    if seed not in seen_seeds:
                        quote = _pick_verbatim_quote(art, gt_c["token"], pno) or _pick_verbatim_quote(art, lt_c["token"], pno)
                        if quote:
                            seen_seeds.add(seed)
                            para_matched_gap_uv.add((pno, unit, val))
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "boundary_collision_or_gap",
                                    "subkind": "strict_point_vacuum",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "threshold_or_boundary_gap",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "unit": unit,
                                        "x_star": solved["witness_x"],
                                        "x_star_display": w_disp,
                                        "tokens": [gt_c["token"], lt_c["token"]],
                                        "solver": solved["solver"],
                                    },
                                    "title_zh": f"{loc_zh}临界值 {w_disp} 双侧均采严格不等号，导致临界点字面落空",
                                    "summary_zh": (
                                        f"同条对同一临界值 {w_disp} 分别使用不含本数的「{gt_c['token']}」与「{lt_c['token']}」，"
                                        f"且无含本数兜底分支，致恰好等于 {w_disp} 时落入字面规则空白。"
                                    ),
                                    "counterexample_zh": (
                                        f"反例情景：取临界值 x* = {w_disp}，该值既不满足「{gt_c['token']}」（严格大于），"
                                        f"也不满足「{lt_c['token']}」（严格小于），两分支均无法适用。"
                                    ),
                                    "quote": quote,
                                }
                            )

            if ">=" in ops and "<=" in ops:
                ge_list = [c for c in lst if c["op"] == ">="]
                le_list = [c for c in lst if c["op"] == "<="]
                for ge_c in ge_list:
                    for le_c in le_list:
                        if ge_c["clause_idx"] == le_c["clause_idx"]:
                            continue
                        if (
                            ge_c.get("custodial_kind")
                            and le_c.get("custodial_kind")
                            and ge_c["custodial_kind"] != le_c["custodial_kind"]
                        ):
                            continue
                        ge_txt = ge_c["para_text"]
                        le_txt = le_c["para_text"]
                        after_ge = ge_txt[ge_c["end"] : ge_c["end"] + 4]
                        after_le = le_txt[le_c["end"] : le_c["end"] + 4]
                        if not (_AFTER_DE_COMMA_RE.match(after_ge) and _AFTER_DE_COMMA_RE.match(after_le)):
                            continue
                        if not ge_c["conseq"] or not le_c["conseq"] or norm_ws(ge_c["conseq"]) == norm_ws(le_c["conseq"]):
                            continue
                        if _is_continuous_deduction_at_boundary(le_c["clause"], ge_c["clause"], val):
                            continue
                        solved = solve_boundary_anomaly(anomaly_kind="boundary_collision", threshold_a=val)
                        if not solved["sat"]:
                            continue
                        w_disp = _format_unit_witness(val, unit)
                        seed = f"scan|boundary_collision|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{_frac_str(val)}"
                        legacy_seed = f"scan|boundary_collision|{statute.law_id}|{art.article_key}|{unit}|{_frac_str(val)}"
                        if seed in seen_seeds:
                            continue
                        quote = _pick_verbatim_quote(art, ge_c["token"], pno) or _pick_verbatim_quote(art, le_c["token"], pno)
                        if not quote:
                            continue
                        seen_seeds.add(seed)
                        para_matched_col_uv.add((pno, unit, val))
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "boundary_collision_or_gap",
                                "subkind": "inclusive_endpoint_collision",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "threshold_or_boundary_gap",
                                "hypothesis_taxonomy": "legislativeDefect",
                                "priority": "high",
                                "witness": {
                                    "unit": unit,
                                    "x_star": solved["witness_x"],
                                    "x_star_display": w_disp,
                                    "tokens": [ge_c["token"], le_c["token"]],
                                    "consequences": [ge_c["conseq"][:60], le_c["conseq"][:60]],
                                    "solver": solved["solver"],
                                },
                                "title_zh": f"{loc_zh}临界值 {w_disp} 双侧均使用含本数「以上/以下」，两档后果在端点重叠冲突",
                                "summary_zh": (
                                    f"依《民法典》第1259条与《刑法》第99条，「以上」「以下」「以内」均包含本数（未使用「不满」「超过」「不足」切分）。"
                                    f"本条对临界值 {w_disp} 同时规定「{ge_c['token']}」与「{le_c['token']}」且对应不同法律后果。"
                                ),
                                "counterexample_zh": (
                                    f"反例情景：当数值恰好等于临界点 x* = {w_disp} 时，同时满足「{ge_c['token']}」"
                                    f"（后果：{ge_c['conseq'][:45]}）与「{le_c['token']}」（后果：{le_c['conseq'][:45]}）。"
                                ),
                                "quote": quote,
                            }
                        )

        # Cross-paragraph within the same article when neither endpoint paragraph already formed an intra-paragraph pair
        for (unit, val), lst in sorted(by_uv.items(), key=lambda kv: (kv[0][0], kv[0][1])):
            rem_gap = [c for c in lst if (c["para_no"], unit, val) not in para_matched_gap_uv]
            ops_gap = {c["op"] for c in rem_gap}
            if ">" in ops_gap and "<" in ops_gap and not ({c["op"] for c in lst} & {">=", "<="}):
                gt_c = next((c for c in rem_gap if c["op"] == ">"), None)
                lt_c = (
                    next((c for c in rem_gap if c["op"] == "<" and c["para_no"] != gt_c["para_no"]), None)
                    if gt_c is not None
                    else None
                )
                solved = (
                    solve_boundary_anomaly(anomaly_kind="boundary_gap", threshold_a=val)
                    if (gt_c is not None and lt_c is not None)
                    else {"sat": False}
                )
                if solved["sat"]:
                    paras = list(dict.fromkeys(p for p in (gt_c["para_no"], lt_c["para_no"]) if p))
                    para_tag = f"|p{'_'.join(paras)}" if paras else ""
                    loc_zh = _article_para_label_zh(art, paras)
                    w_disp = _format_unit_witness(val, unit)
                    seed = f"scan|boundary_gap|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{_frac_str(val)}"
                    legacy_seed = f"scan|boundary_gap|{statute.law_id}|{art.article_key}|{unit}|{_frac_str(val)}"
                    if seed not in seen_seeds:
                        quote = _pick_verbatim_quote(art, gt_c["token"], gt_c["para_no"]) or _pick_verbatim_quote(
                            art, lt_c["token"], lt_c["para_no"]
                        )
                        if quote:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "boundary_collision_or_gap",
                                    "subkind": "strict_point_vacuum",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "threshold_or_boundary_gap",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "unit": unit,
                                        "x_star": solved["witness_x"],
                                        "x_star_display": w_disp,
                                        "tokens": [gt_c["token"], lt_c["token"]],
                                        "solver": solved["solver"],
                                    },
                                    "title_zh": f"{loc_zh}临界值 {w_disp} 双侧均采严格不等号，导致临界点字面落空",
                                    "summary_zh": (
                                        f"同条对同一临界值 {w_disp} 分别使用不含本数的「{gt_c['token']}」与「{lt_c['token']}」，"
                                        f"且无含本数兜底分支，致恰好等于 {w_disp} 时落入字面规则空白。"
                                    ),
                                    "counterexample_zh": (
                                        f"反例情景：取临界值 x* = {w_disp}，该值既不满足「{gt_c['token']}」（严格大于），"
                                        f"也不满足「{lt_c['token']}」（严格小于），两分支均无法适用。"
                                    ),
                                    "quote": quote,
                                }
                            )

            rem_col = [c for c in lst if (c["para_no"], unit, val) not in para_matched_col_uv]
            ge_list = [c for c in rem_col if c["op"] == ">="]
            le_list = [c for c in rem_col if c["op"] == "<="]
            for ge_c in ge_list:
                for le_c in le_list:
                    if ge_c["para_no"] == le_c["para_no"] or ge_c["clause_idx"] == le_c["clause_idx"]:
                        continue
                    if (
                        ge_c.get("custodial_kind")
                        and le_c.get("custodial_kind")
                        and ge_c["custodial_kind"] != le_c["custodial_kind"]
                    ):
                        continue
                    ge_txt = ge_c["para_text"]
                    le_txt = le_c["para_text"]
                    after_ge = ge_txt[ge_c["end"] : ge_c["end"] + 4]
                    after_le = le_txt[le_c["end"] : le_c["end"] + 4]
                    if not (_AFTER_DE_COMMA_RE.match(after_ge) and _AFTER_DE_COMMA_RE.match(after_le)):
                        continue
                    if not ge_c["conseq"] or not le_c["conseq"] or norm_ws(ge_c["conseq"]) == norm_ws(le_c["conseq"]):
                        continue
                    if _is_continuous_deduction_at_boundary(le_c["clause"], ge_c["clause"], val):
                        continue
                    solved = solve_boundary_anomaly(anomaly_kind="boundary_collision", threshold_a=val)
                    if not solved["sat"]:
                        continue
                    paras = list(dict.fromkeys(p for p in (ge_c["para_no"], le_c["para_no"]) if p))
                    para_tag = f"|p{'_'.join(paras)}" if paras else ""
                    loc_zh = _article_para_label_zh(art, paras)
                    w_disp = _format_unit_witness(val, unit)
                    seed = f"scan|boundary_collision|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{_frac_str(val)}"
                    legacy_seed = f"scan|boundary_collision|{statute.law_id}|{art.article_key}|{unit}|{_frac_str(val)}"
                    if seed in seen_seeds:
                        continue
                    quote = _pick_verbatim_quote(art, ge_c["token"], ge_c["para_no"]) or _pick_verbatim_quote(
                        art, le_c["token"], le_c["para_no"]
                    )
                    if not quote:
                        continue
                    seen_seeds.add(seed)
                    findings.append(
                        {
                            "id": _allocate_unique_finding_id(seed, seen_ids),
                            "origin_key": seed,
                            "legacy_origin_key": legacy_seed,
                            "detector": "boundary_collision_or_gap",
                            "subkind": "inclusive_endpoint_collision",
                            "law_id": statute.law_id,
                            "articles": [art.article_key],
                            "paragraphs": paras,
                            "topic_class": "threshold_or_boundary_gap",
                            "hypothesis_taxonomy": "legislativeDefect",
                            "priority": "high",
                            "witness": {
                                "unit": unit,
                                "x_star": solved["witness_x"],
                                "x_star_display": w_disp,
                                "tokens": [ge_c["token"], le_c["token"]],
                                "consequences": [ge_c["conseq"][:60], le_c["conseq"][:60]],
                                "solver": solved["solver"],
                            },
                            "title_zh": f"{loc_zh}临界值 {w_disp} 双侧均使用含本数「以上/以下」，两档后果在端点重叠冲突",
                            "summary_zh": (
                                f"依《民法典》第1259条与《刑法》第99条，「以上」「以下」「以内」均包含本数（未使用「不满」「超过」「不足」切分）。"
                                f"本条对临界值 {w_disp} 同时规定「{ge_c['token']}」与「{le_c['token']}」且对应不同法律后果。"
                            ),
                            "counterexample_zh": (
                                f"反例情景：当数值恰好等于临界点 x* = {w_disp} 时，同时满足「{ge_c['token']}」"
                                f"（后果：{ge_c['conseq'][:45]}）与「{le_c['token']}」（后果：{le_c['conseq'][:45]}）。"
                            ),
                            "quote": quote,
                        }
                    )

        # 1B) Discrete integer gap (`x <= A` vs `x >= A + 2` on integer units `person` / `day` / `age_year`)
        for unit in ("person", "day", "age_year"):
            para_matched_int_gap: set[tuple[str, str]] = set()
            for (pno, u_cur), ulist in sorted(by_punit.items(), key=lambda kv: (kv[0][0], kv[0][1])):
                if u_cur != unit:
                    continue
                le_ints = [c for c in ulist if c["op"] == "<=" and c["val"].denominator == 1]
                ge_ints = [c for c in ulist if c["op"] == ">=" and c["val"].denominator == 1]
                covered_vals = {c["val"] for c in ulist}
                paras = [pno] if pno else []
                para_tag = f"|p{pno}" if pno else ""
                loc_zh = _article_para_label_zh(art, paras)
                for le_c in le_ints:
                    for ge_c in ge_ints:
                        if ge_c["val"] - le_c["val"] == 2 and (le_c["val"] + 1) not in covered_vals:
                            if le_c["clause_idx"] == ge_c["clause_idx"]:
                                continue
                            solved = solve_boundary_anomaly(
                                anomaly_kind="boundary_gap",
                                threshold_a=le_c["val"],
                                threshold_b=ge_c["val"],
                                integer_domain=True,
                            )
                            if solved["sat"]:
                                w_disp = _format_unit_witness(solved["witness_fraction"], unit)
                                seed = f"scan|int_gap|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{solved['witness_x']}"
                                legacy_seed = f"scan|int_gap|{statute.law_id}|{art.article_key}|{unit}|{solved['witness_x']}"
                                if seed not in seen_seeds:
                                    quote = _pick_verbatim_quote(art, le_c["token"], pno) or _pick_verbatim_quote(
                                        art, ge_c["token"], pno
                                    )
                                    if not quote:
                                        continue
                                    seen_seeds.add(seed)
                                    para_matched_int_gap.add((pno, str(solved["witness_x"])))
                                    findings.append(
                                        {
                                            "id": _allocate_unique_finding_id(seed, seen_ids),
                                            "origin_key": seed,
                                            "legacy_origin_key": legacy_seed,
                                            "detector": "boundary_collision_or_gap",
                                            "subkind": "discrete_integer_vacuum",
                                            "law_id": statute.law_id,
                                            "articles": [art.article_key],
                                            "paragraphs": paras,
                                            "topic_class": "threshold_or_boundary_gap",
                                            "hypothesis_taxonomy": "legislativeDefect",
                                            "priority": "high",
                                            "witness": {
                                                "unit": unit,
                                                "x_star": solved["witness_x"],
                                                "x_star_display": w_disp,
                                                "tokens": [le_c["token"], ge_c["token"]],
                                                "solver": solved["solver"],
                                            },
                                            "title_zh": f"{loc_zh}离散分档「{le_c['token']}」与「{ge_c['token']}」之间遗漏整数点 {w_disp}",
                                            "summary_zh": (
                                                f"离散计数单位分档在「{le_c['token']}」与「{ge_c['token']}」之间跳空 1 个整数单位，"
                                                f"导致 {w_disp} 无对应规则覆盖。"
                                            ),
                                            "counterexample_zh": (
                                                f"反例情景：取离散整数值 x* = {w_disp}，既不满足「{le_c['token']}」也不满足「{ge_c['token']}」。"
                                            ),
                                            "quote": quote,
                                        }
                                    )

            ulist_all = by_unit.get(unit, [])
            le_ints_all = [c for c in ulist_all if c["op"] == "<=" and c["val"].denominator == 1]
            ge_ints_all = [c for c in ulist_all if c["op"] == ">=" and c["val"].denominator == 1]
            covered_all = {c["val"] for c in ulist_all}
            for le_c in le_ints_all:
                for ge_c in ge_ints_all:
                    if le_c["para_no"] == ge_c["para_no"]:
                        continue
                    if ge_c["val"] - le_c["val"] == 2 and (le_c["val"] + 1) not in covered_all:
                        wx_s = str(int(le_c["val"] + 1))
                        if (le_c["para_no"], wx_s) in para_matched_int_gap or (ge_c["para_no"], wx_s) in para_matched_int_gap:
                            continue
                        solved = solve_boundary_anomaly(
                            anomaly_kind="boundary_gap",
                            threshold_a=le_c["val"],
                            threshold_b=ge_c["val"],
                            integer_domain=True,
                        )
                        if solved["sat"]:
                            paras = list(dict.fromkeys(p for p in (le_c["para_no"], ge_c["para_no"]) if p))
                            para_tag = f"|p{'_'.join(paras)}" if paras else ""
                            loc_zh = _article_para_label_zh(art, paras)
                            w_disp = _format_unit_witness(solved["witness_fraction"], unit)
                            seed = f"scan|int_gap|{statute.law_id}|{art.article_key}{para_tag}|{unit}|{solved['witness_x']}"
                            legacy_seed = f"scan|int_gap|{statute.law_id}|{art.article_key}|{unit}|{solved['witness_x']}"
                            if seed not in seen_seeds:
                                quote = _pick_verbatim_quote(art, le_c["token"], le_c["para_no"]) or _pick_verbatim_quote(
                                    art, ge_c["token"], ge_c["para_no"]
                                )
                                if not quote:
                                    continue
                                seen_seeds.add(seed)
                                findings.append(
                                    {
                                        "id": _allocate_unique_finding_id(seed, seen_ids),
                                        "origin_key": seed,
                                        "legacy_origin_key": legacy_seed,
                                        "detector": "boundary_collision_or_gap",
                                        "subkind": "discrete_integer_vacuum",
                                        "law_id": statute.law_id,
                                        "articles": [art.article_key],
                                        "paragraphs": paras,
                                        "topic_class": "threshold_or_boundary_gap",
                                        "hypothesis_taxonomy": "legislativeDefect",
                                        "priority": "high",
                                        "witness": {
                                            "unit": unit,
                                            "x_star": solved["witness_x"],
                                            "x_star_display": w_disp,
                                            "tokens": [le_c["token"], ge_c["token"]],
                                            "solver": solved["solver"],
                                        },
                                        "title_zh": f"{loc_zh}离散分档「{le_c['token']}」与「{ge_c['token']}」之间遗漏整数点 {w_disp}",
                                        "summary_zh": (
                                            f"离散计数单位分档在「{le_c['token']}」与「{ge_c['token']}」之间跳空 1 个整数单位，"
                                            f"导致 {w_disp} 无对应规则覆盖。"
                                        ),
                                        "counterexample_zh": (
                                            f"反例情景：取离散整数值 x* = {w_disp}，既不满足「{le_c['token']}」也不满足「{ge_c['token']}」。"
                                        ),
                                        "quote": quote,
                                    }
                                )

        # 1C) Strict `超过` applied to statutory `最低` threshold (per paragraph)
        for pno, ptxt in _live_paragraph_texts(art):
            for m_smin in _STRICT_MIN_RE.finditer(ptxt):
                if "等于或者" in ptxt[max(0, m_smin.start() - 6) : m_smin.start() + 6]:
                    continue
                phrase = m_smin.group(0)
                paras = [pno] if pno else []
                para_tag = f"|p{pno}" if pno else ""
                loc_zh = _article_para_label_zh(art, paras)
                seed = f"scan|strict_min|{statute.law_id}|{art.article_key}{para_tag}|{phrase}"
                legacy_seed = f"scan|strict_min|{statute.law_id}|{art.article_key}|{phrase}"
                if seed not in seen_seeds:
                    quote = _pick_verbatim_quote(art, phrase, pno)
                    if quote:
                        seen_seeds.add(seed)
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "boundary_collision_or_gap",
                                "subkind": "strict_gt_on_minimum_threshold",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "threshold_or_boundary_gap",
                                "hypothesis_taxonomy": "legislativeDefect",
                                "priority": "high",
                                "witness": {
                                    "unit": "statutory_minimum",
                                    "x_star": "min_threshold",
                                    "matched_phrase": phrase,
                                    "solver": "exact_fraction+z3" if z3 is not None else "exact_fraction",
                                },
                                "title_zh": f"{loc_zh}对法定最低门槛使用不含本数的「超过」，导致恰好达标点被排除",
                                "summary_zh": f"条文以严格大于词「{phrase}」界定达标条件，致使实际数额恰好等于法定最低门槛时反不满足字面要件。",
                                "counterexample_zh": f"反例情景：当实际数值 x* 恰好等于法定最低门槛时，满足 x* >= 最低门槛，但不满足严格不等式「{phrase}」。",
                                "quote": quote,
                            }
                        )

        # 1D) Consecutive-article (`art_i` and `art_{i+1}`) boundary collision or strict gap on the same `(unit, val)`
        if idx + 1 < len(live_articles):
            next_art = live_articles[idx + 1]
            next_comps = comps_by_art[next_art.article_key]
            next_by_uv: dict[tuple[str, Fraction], list[dict[str, Any]]] = defaultdict(list)
            for nc in next_comps:
                next_by_uv[(nc["unit"], nc["val"])].append(nc)
            for (unit, val), cur_lst in by_uv.items():
                nxt_lst = next_by_uv.get((unit, val))
                if not nxt_lst:
                    continue
                cur_ops = {c["op"] for c in cur_lst}
                nxt_ops = {c["op"] for c in nxt_lst}
                combined_ops = cur_ops | nxt_ops
                if (">" in cur_ops and "<" in nxt_ops or "<" in cur_ops and ">" in nxt_ops) and not (
                    combined_ops & {">=", "<="}
                ):
                    c_a = next(c for c in cur_lst if c["op"] in (">", "<"))
                    c_b = next(c for c in nxt_lst if c["op"] in (">", "<") and c["op"] != c_a["op"])
                    solved = solve_boundary_anomaly(anomaly_kind="boundary_gap", threshold_a=val)
                    w_disp = _format_unit_witness(val, unit)
                    seed = f"scan|cross_gap|{statute.law_id}|{art.article_key}|{next_art.article_key}|{unit}|{_frac_str(val)}"
                    if solved["sat"] and seed not in seen_seeds:
                        seen_seeds.add(seed)
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": seed,
                                "detector": "boundary_collision_or_gap",
                                "subkind": "consecutive_article_point_vacuum",
                                "law_id": statute.law_id,
                                "articles": [art.article_key, next_art.article_key],
                                "paragraphs": [],
                                "topic_class": "threshold_or_boundary_gap",
                                "hypothesis_taxonomy": "legislativeDefect",
                                "priority": "high",
                                "witness": {
                                    "unit": unit,
                                    "x_star": solved["witness_x"],
                                    "x_star_display": w_disp,
                                    "tokens": [c_a["token"], c_b["token"]],
                                    "solver": solved["solver"],
                                },
                                "title_zh": f"第{art.article_key}条与第{next_art.article_key}条在临界值 {w_disp} 处双侧均不含本数，形成跨条真空",
                                "summary_zh": (
                                    f"相邻两条对同一阈值 {w_disp} 分别采用「{c_a['token']}」与「{c_b['token']}」，"
                                    f"临界点 x* = {w_disp} 均不被两条覆盖。"
                                ),
                                "counterexample_zh": (
                                    f"反例情景：当数值恰好为 x* = {w_disp} 时，既不落入第{art.article_key}条「{c_a['token']}」，"
                                    f"也不落入第{next_art.article_key}条「{c_b['token']}」。"
                                ),
                                "quote": _pick_verbatim_quote(art, c_a["token"]) or _pick_verbatim_quote(next_art, c_b["token"]),
                            }
                        )
                elif ("<=" in cur_ops and ">=" in nxt_ops) or (">=" in cur_ops and "<=" in nxt_ops):
                    c_a = next(c for c in cur_lst if c["op"] in ("<=", ">="))
                    c_b = next(c for c in nxt_lst if c["op"] in ("<=", ">=") and c["op"] != c_a["op"])
                    if c_a["conseq"] and c_b["conseq"] and norm_ws(c_a["conseq"]) != norm_ws(c_b["conseq"]):
                        if (
                            c_a.get("custodial_kind")
                            and c_b.get("custodial_kind")
                            and c_a["custodial_kind"] != c_b["custodial_kind"]
                        ):
                            continue
                        solved = solve_boundary_anomaly(anomaly_kind="boundary_collision", threshold_a=val)
                        w_disp = _format_unit_witness(val, unit)
                        seed = f"scan|cross_col|{statute.law_id}|{art.article_key}|{next_art.article_key}|{unit}|{_frac_str(val)}"
                        if solved["sat"] and seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": seed,
                                    "detector": "boundary_collision_or_gap",
                                    "subkind": "consecutive_article_endpoint_collision",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key, next_art.article_key],
                                    "paragraphs": [],
                                    "topic_class": "threshold_or_boundary_gap",
                                    "hypothesis_taxonomy": "interpretiveGap",
                                    "priority": "standard",
                                    "witness": {
                                        "unit": unit,
                                        "x_star": solved["witness_x"],
                                        "x_star_display": w_disp,
                                        "tokens": [c_a["token"], c_b["token"]],
                                        "solver": solved["solver"],
                                    },
                                    "title_zh": f"第{art.article_key}条与第{next_art.article_key}条在临界值 {w_disp} 处双侧均含本数，跨条边界重叠",
                                    "summary_zh": (
                                        f"相邻两条分别以含本数的「{c_a['token']}」与「{c_b['token']}」划分条件且后果不同，"
                                        f"在端点 x* = {w_disp} 处发生竞合。"
                                    ),
                                    "counterexample_zh": (
                                        f"反例情景：当数值恰好等于 x* = {w_disp} 时，同时满足第{art.article_key}条「{c_a['token']}」"
                                        f"与第{next_art.article_key}条「{c_b['token']}」。"
                                    ),
                                    "quote": _pick_verbatim_quote(art, c_a["token"]) or _pick_verbatim_quote(next_art, c_b["token"]),
                                }
                            )

    # 1E) Intra-statute age eligibility (`<= V周岁`, incl. `A周岁以上B周岁以下`) vs mandatory dismissal (`>= V周岁` / `年满V周岁`)
    age_by_val: dict[Fraction, list[tuple[ArticleRecord, dict[str, Any]]]] = defaultdict(list)
    for art in live_articles:
        ft = art.full_text()
        if "周岁" not in ft:
            continue
        for m_le in _AGE_LE_RE.finditer(ft):
            v_le = parse_cn_number(m_le.group(1))
            if v_le is not None and v_le.denominator == 1:
                age_by_val[v_le].append((art, {"op": "<=", "unit": "age_year", "val": v_le, "token": m_le.group(0)}))
        for m_ge in _AGE_GE_RE.finditer(ft):
            raw_n = m_ge.group(1) or m_ge.group(2)
            v_ge = parse_cn_number(raw_n) if raw_n else None
            if v_ge is not None and v_ge.denominator == 1:
                age_by_val[v_ge].append((art, {"op": ">=", "unit": "age_year", "val": v_ge, "token": m_ge.group(0)}))
    for age_val, alist in sorted(age_by_val.items(), key=lambda kv: kv[0]):
        le_ages = [(a, c) for a, c in alist if c["op"] == "<="]
        ge_ages = [(a, c) for a, c in alist if c["op"] == ">="]
        for art_le, c_le in le_ages:
            txt_le = art_le.full_text()
            if not _QUAL_ROLE_RE.search(txt_le):
                continue
            for art_ge, c_ge in ge_ages:
                if art_le.article_key == art_ge.article_key:
                    continue
                txt_ge = art_ge.full_text()
                if not _DISMISS_ROLE_RE.search(txt_ge):
                    continue
                solved = solve_boundary_anomaly(anomaly_kind="boundary_collision", threshold_a=age_val)
                w_disp = _format_unit_witness(age_val, "age_year")
                seed = f"scan|age_col|{statute.law_id}|{art_le.article_key}|{art_ge.article_key}|{_frac_str(age_val)}"
                if solved["sat"] and seed not in seen_seeds:
                    seen_seeds.add(seed)
                    findings.append(
                        {
                            "id": _allocate_unique_finding_id(seed, seen_ids),
                            "origin_key": seed,
                            "legacy_origin_key": seed,
                            "detector": "boundary_collision_or_gap",
                            "subkind": "qualification_vs_dismissal_age_collision",
                            "law_id": statute.law_id,
                            "articles": [art_le.article_key, art_ge.article_key],
                            "paragraphs": [],
                            "topic_class": "threshold_or_boundary_gap",
                            "hypothesis_taxonomy": "legislativeDefect",
                            "priority": "high",
                            "witness": {
                                "unit": "age_year",
                                "x_star": solved["witness_x"],
                                "x_star_display": w_disp,
                                "tokens": [c_le["token"], c_ge["token"]],
                                "solver": solved["solver"],
                            },
                            "title_zh": f"第{art_le.article_key}条任职年龄上限与第{art_ge.article_key}条免职/退任年龄下限在 {w_disp} 处均含本数重叠",
                            "summary_zh": (
                                f"第{art_le.article_key}条任职条件使用含本数的「{c_le['token']}」，而第{art_ge.article_key}条免职/退任条件使用含本数的「{c_ge['token']}」，"
                                f"在恰好 {w_disp} 时同时满足任职资格与法定免职条件。"
                            ),
                            "counterexample_zh": (
                                f"反例情景：当当事人年龄恰好为 x* = {w_disp} 时，同时命中第{art_le.article_key}条「{c_le['token']}」"
                                f"与第{art_ge.article_key}条「{c_ge['token']}」。"
                            ),
                            "quote": _pick_verbatim_quote(art_le, c_le["token"]) or _pick_verbatim_quote(art_ge, c_ge["token"]),
                        }
                    )

    return [fn for fn in findings if fn.get("quote")]


# ---------------------------------------------------------------------------
# Detector 2: `penalty_or_tier_cliff`
# ---------------------------------------------------------------------------


def _parse_fine_num(text: str) -> Fraction | None:
    s = text.strip()
    if "," in s and _GROUPED_N_RE.fullmatch(s):
        s = s.replace(",", "")
    return parse_cn_number(s)


def _parse_yuan_to_fen(num_str: str, unit_str: str) -> int | None:
    val = _parse_fine_num(num_str)
    if val is None:
        return None
    mult = {"元": 100, "十元": 1000, "百元": 10000, "千元": 100000, "万元": 1000000, "亿元": 10000000000}.get(unit_str)
    if mult is None:
        return None
    res = val * mult
    return int(res.numerator) if res.denominator == 1 else None


def _parse_rate_to_fraction(tok: str) -> Fraction | None:
    for pat_re, denom in _RATE_PARSE_RES:
        m = pat_re.fullmatch(tok)
        if m:
            v = _parse_fine_num(m.group(1))
            return v / denom if v is not None else None
    return None


def _is_fine_fragment(text: str, start: int) -> bool:
    left = text[:start].rstrip()
    if left.endswith(","):
        prev = left.rstrip(", \t\r\n")[-1:]
        if prev.isdigit() or prev in CN_DIG or prev in CN_UNIT:
            return True
    if _NEGATION_PREFIX_RE.search(left):
        return True
    return left.rstrip("，,、 \t\r\n").endswith(("以上", "至"))


def _extract_prop_fines(text: str) -> list[tuple[Fraction, Fraction, int, int, str]]:
    out: list[tuple[Fraction, Fraction, int, int, str]] = []
    for m in _PROP_RANGE_FINE_RE.finditer(text):
        if _is_fine_fragment(text, m.start()):
            continue
        lo = _parse_rate_to_fraction(m.group(1))
        hi = _parse_rate_to_fraction(m.group(2))
        if lo is not None and hi is not None:
            out.append((lo, hi, m.start(), m.end(), m.group(0)))
    for m in _PROP_SINGLE_FINE_RE.finditer(text):
        if _is_fine_fragment(text, m.start()) or any(a <= m.start() < b for _, _, a, b, _ in out):
            continue
        v = _parse_rate_to_fraction(m.group(1))
        if v is not None:
            out.append((Fraction(0) if "以下" in m.group(0) else v, v, m.start(), m.end(), m.group(0)))
    return out


def _extract_fixed_fines(text: str) -> list[tuple[int, int, int, int, str]]:
    out: list[tuple[int, int, int, int, str]] = []
    for m in _FIX_RANGE_FINE_RE.finditer(text):
        if _is_fine_fragment(text, m.start()):
            continue
        lo = _parse_yuan_to_fen(m.group(1), m.group(2))
        hi = _parse_yuan_to_fen(m.group(3), m.group(4))
        if lo is not None and hi is not None:
            out.append((lo, hi, m.start(), m.end(), m.group(0)))
    for m in _FIX_SINGLE_FINE_RE.finditer(text):
        if _is_fine_fragment(text, m.start()) or any(a <= m.start() < b for _, _, a, b, _ in out):
            continue
        hi = _parse_yuan_to_fen(m.group(1), m.group(2))
        if hi is not None:
            out.append((0, hi, m.start(), m.end(), m.group(0)))
    return out


def _clause_prefix_context(sent: str, start: int, raw: str, lookback: int = 95) -> str:
    prev = sent[max(0, start - lookback) : start]
    sep = max(prev.rfind("。"), prev.rfind("；"))
    return prev[sep + 1 :] + raw


def detect_penalty_or_tier_cliff(statute: StatuteScanInput) -> list[dict[str, Any]]:
    findings: list[dict[str, Any]] = []
    seen_ids: dict[str, str] = {}
    for art in statute.articles:
        if art.article_key in statute.deleted_keys:
            continue
        seen_art: set[str] = set()
        # Scan paragraph texts + individual penalty norm quotes so multi-clause & single-norm rules both match
        candidate_units: list[tuple[str, str]] = []
        for pno, _ in art.paragraphs:
            ptxt = art.paragraph_text(pno)
            if ptxt:
                candidate_units.append((pno, ptxt))
            for n in art.norms_by_para.get(pno, ()):
                if n.quote and ("罚款" in n.quote or "罚金" in n.quote):
                    candidate_units.append((pno, n.quote))

        for pno, block in candidate_units:
            if "罚款" not in block and "罚金" not in block:
                continue
            for sent in _SENT_PERIOD_SPLIT_RE.split(block):
                sent = sent.strip()
                if not sent or ("罚款" not in sent and "罚金" not in sent):
                    continue
                if _FLOOR_CLAMP_RE.search(sent) or "明显偏低" in sent:
                    continue
                props = _extract_prop_fines(sent)
                fixes = _extract_fixed_fines(sent)
                if not props or not fixes:
                    continue

                prop_has_own_thr: dict[int, bool] = {}
                for idx_p, (_, _, ps, pe, p_raw) in enumerate(props):
                    pc = _clause_prefix_context(sent, ps, p_raw)
                    after = sent[pe : min(len(sent), pe + 100)]
                    has_pos_ge = any(
                        not _NEGATION_PREFIX_RE.search(pc[max(0, m_ge.start() - 6) : m_ge.start()])
                        for m_ge in _AMT_GE_RE.finditer(pc)
                    )
                    prop_has_own_thr[idx_p] = bool(_LT_THRESHOLD_RE.search(after) or has_pos_ge)

                for f_lo, f_hi, fs, _fe, f_raw in fixes:
                    fc = _clause_prefix_context(sent, fs, f_raw)
                    if _PERSONAL_ACTOR_RE.search(fc):
                        continue
                    unit_props = [
                        (i, pr)
                        for i, pr in enumerate(props)
                        if not _PERSONAL_ACTOR_RE.search(_clause_prefix_context(sent, pr[2], pr[4]))
                    ]
                    if not unit_props:
                        continue
                    p_idx, (p_lo, p_hi, ps, _pe, p_raw) = min(unit_props, key=lambda ip: abs(ip[1][2] - fs))
                    pc = _clause_prefix_context(sent, ps, p_raw)

                    m_lt = _LT_THRESHOLD_RE.search(fc)
                    has_le_cond = any(
                        not _is_fine_fragment(fc, m.start(1))
                        for pat_re in _LE_COND_RES
                        for m in pat_re.finditer(fc)
                    )
                    mode: str | None = None
                    thr_fen: int | None = None
                    subkind = ""
                    if m_lt:
                        thr_fen = _parse_yuan_to_fen(m_lt.group(1), m_lt.group(2))
                        mode = "threshold_lt"
                        subkind = "threshold_tier_cliff"
                    elif has_le_cond:
                        continue
                    elif _ZERO_BASE_RE.search(fc):
                        thr_fen = 0
                        mode = "zero_fallback"
                        subkind = "zero_base_fallback_cliff"
                    elif (
                        _LIGHT_STAGE_RE.search(fc)
                        or (
                            _HEAVY_STAGE_RE.search(pc)
                            and not _SEVERE_STAGE_RE.search(fc)
                            and not prop_has_own_thr[p_idx]
                        )
                    ):
                        thr_fen = 0
                        mode = "severity_zero_allowed" if ("销售额" in pc and "没有销售额" not in sent) else "severity_prop_vs_fixed"
                        subkind = "severity_tier_inversion"
                    else:
                        continue

                    if thr_fen is None or mode is None:
                        continue

                    solved = solve_penalty_cliff_fen(
                        mode=mode,
                        threshold_fen=thr_fen,
                        fix_lo_fen=f_lo,
                        fix_hi_fen=f_hi,
                        prop_lo=p_lo,
                        prop_hi=p_hi,
                    )
                    if not solved["has_inversion"]:
                        continue

                    # Unify dedup key & finding ID seed on `(law_id, article_key, paragraph, subkind, rule_params)`
                    paras = [pno] if pno else []
                    para_tag = f"|p{pno}" if pno else ""
                    seed = (
                        f"scan|penalty_cliff|{statute.law_id}|{art.article_key}{para_tag}|"
                        f"{subkind}|{thr_fen}|{f_lo}|{f_hi}|{_frac_str(p_lo)}|{_frac_str(p_hi)}"
                    )
                    legacy_seed = (
                        f"scan|penalty_cliff|{statute.law_id}|{art.article_key}|"
                        f"{subkind}|{thr_fen}|{f_lo}|{f_hi}|{_frac_str(p_lo)}|{_frac_str(p_hi)}"
                    )
                    if seed in seen_art:
                        continue
                    quote = _pick_verbatim_quote(art, p_raw, pno) or _pick_verbatim_quote(art, f_raw, pno)
                    if not quote:
                        continue
                    seen_art.add(seed)

                    wx_fen = int(solved["base_x_fen"])
                    base_zh = _fmt_fen(wx_fen)
                    fix_lo_zh = _fmt_fen(f_lo)
                    fix_hi_zh = _fmt_fen(f_hi)
                    prop_lo_zh = _fmt_fen(solved["heavier_or_high_floor_at_witness_fen"])
                    prop_hi_zh = _fmt_fen(solved["heavier_or_high_ceil_at_witness_fen"])

                    if solved["complete_interval_inversion"]:
                        inv_tag = "全区间整体倒挂（比例/较重档上限反低于定额/兜底档下限）"
                    elif solved["ceiling_inversion"] and solved["floor_inversion"]:
                        inv_tag = "罚款上下限同时倒挂"
                    elif solved["ceiling_inversion"]:
                        inv_tag = "罚款上限断崖倒挂"
                    else:
                        inv_tag = "罚款下限断崖倒挂"

                    loc_zh = _article_para_label_zh(art, paras)
                    if subkind == "zero_base_fallback_cliff":
                        title_zh = f"{loc_zh}无基数定额兜底与小额比例计罚之间出现{inv_tag}"
                        ce_zh = (
                            f"反例情景：无违法基数（0 元）时适用定额兜底档 {fix_lo_zh}至 {fix_hi_zh}；"
                            f"当计算基数为 {base_zh}（{wx_fen} 分）时，按比例/倍数档计罚反降至 {prop_lo_zh}至 {prop_hi_zh}。"
                        )
                    elif subkind == "severity_tier_inversion":
                        title_zh = f"{loc_zh}较重情形比例罚与一般情形定额罚在低基数区间出现{inv_tag}"
                        ce_zh = (
                            f"反例情景：取计算基数 {base_zh}（{wx_fen} 分）时，较轻/一般情形定额档为 {fix_lo_zh}至 {fix_hi_zh}，"
                            f"而较重情形比例档反为 {prop_lo_zh}至 {prop_hi_zh}。"
                        )
                    else:
                        title_zh = f"{loc_zh}分档门槛 {_fmt_fen(thr_fen)} 处定额罚与倍数罚出现{inv_tag}"
                        ce_zh = (
                            f"反例情景：基数低于 {_fmt_fen(thr_fen)} 时定额档为 {fix_lo_zh}至 {fix_hi_zh}，"
                            f"基数达到 {base_zh}（{wx_fen} 分）进入比例档后反降至 {prop_lo_zh}至 {prop_hi_zh}。"
                        )

                    witness_out: dict[str, Any] = {
                        **solved,
                        "article": art.article_key,
                    }
                    if pno:
                        witness_out["paragraph"] = int(pno) if pno.isdigit() else pno
                    findings.append(
                        {
                            "id": _allocate_unique_finding_id(seed, seen_ids),
                            "origin_key": seed,
                            "legacy_origin_key": legacy_seed,
                            "detector": "penalty_or_tier_cliff",
                            "subkind": subkind,
                            "law_id": statute.law_id,
                            "articles": [art.article_key],
                            "paragraphs": paras,
                            "topic_class": "arithmetic_or_penalty_inversion",
                            "hypothesis_taxonomy": "legislativeDefect",
                            "priority": "high",
                            "witness": witness_out,
                            "title_zh": title_zh,
                            "summary_zh": (
                                f"{loc_zh}将比例/倍数罚款（「{p_raw}」）与定额/兜底罚款（「{f_raw}」）并列而未设保底折算，"
                                f"在基数 x* = {base_zh}（{wx_fen} 分）处触发{inv_tag}。"
                            ),
                            "counterexample_zh": ce_zh,
                            "quote": quote,
                        }
                    )
    return findings


# ---------------------------------------------------------------------------
# Detector 3: `deontic_tension`
# ---------------------------------------------------------------------------

_CONFLICTING_MODALITY_PAIRS: frozenset[tuple[str, str]] = frozenset(
    {
        ("duty", "prohibition"),
        ("prohibition", "duty"),
        ("duty", "permission"),
        ("permission", "duty"),
        ("prohibition", "permission"),
        ("permission", "prohibition"),
    }
)

_GENERIC_ACTORS: frozenset[str] = frozenset({"国家", "本法", "本条例", "全国", "任何单位和个人", "有关机关", "有关部门"})
_ACTION_STOP_RE = re.compile(
    r"(?:应当|必须|不得|禁止|可以|有权|依照本法规定|依照法律规定|按照规定|依法|予以|进行|的|了|或者|以及|及|和)"
)
_COMPLEMENTARY_PROHIBITION_RE = re.compile(
    r"(?:破坏|危害|损害|侵害|侵犯|毁损|损毁|丢失|丢弃|抛弃|遗弃|泄露|隐匿|伪造|篡改|挪用|挪作他用|"
    r"克扣|截留|私分|贪污|侵占|摊派|强行|违法|非法|违规|违反|违背|拒绝|拖延|推诿|怠于|阻碍|妨碍|"
    r"干扰|干涉|隐瞒|谎报|虚报|瞒报|虚假|欺诈|胁迫|体罚|变相体罚|侮辱|虐待|歧视|排斥|加重|"
    r"过度|超标|超过|超出|超越|擅自|越权|滥用|不合理|不正当|不按|未按|不符合|不具备|未经|无证|无故|"
    r"无管辖权|不享有|不得有下列行为|其他行为)"
)
_LEAD_ADV_RE = re.compile(
    r"^(?:依法|依照本法规定|依照法律规定|依照法律的规定|依照本章规定|依照规定|按照规定|或者合同的约定|"
    r"自[^，。；]{1,24}内[，,]?|在[^，。；]{1,24}(?:内|前|后|时|期间)[，,]?|即行|自行|直接|先|及时|立即|予以|进行)+"
)
_INLINE_COND_PREFIX_RE = re.compile(r"^([^，。；]{2,45}?)(?:的|后|时)[，,]")
_INTERNAL_NEG_TOKENS_RE = re.compile(r"(?:没有|未经|不符合|不具备|不能|以外|之外|未|无|不|非)")
_NEG_STEM_RE = re.compile(r"(?:没有|未经|不能|未|不|无|非)([\u4e00-\u9fff]{2,6})")
_SPECIAL_EXCEPTION_COND_RE = re.compile(
    r"(?:没有约定|未约定|约定不明|不同意见|紧急|危急|特殊|损害|违法|违规|违反|未经|不符合|不具备|不能|无力|逃逸|逾期|变更|终止|解除)"
)
_BOILERPLATE_COND_RE = re.compile(r"(?:有违法行为|违反本法规定|违反法律规定|依照本法规定|有下列情形之一)")
_DISTINCT_ACTION_VERBS: tuple[str, ...] = (
    "申请", "批准", "许可", "备案", "登记", "注销", "变更", "撤销", "撤回", "解除", "终止", "中止",
    "公开", "公布", "公告", "公示", "报告", "通知", "告知", "送达", "签发", "出具", "载明", "明示", "宣布",
    "设立", "成立", "建立", "制定", "组织", "选择", "委托", "代理", "设置", "到达", "安置", "采取", "选定", "指定", "审理",
    "解散", "合并", "分立", "清算",
    "取得", "处分", "转让", "出租", "出借", "出售", "收购", "购买", "采购", "销售", "出让", "发包",
    "支付", "赔偿", "补偿", "退票", "退回", "返还", "缴纳", "征收", "收取", "抵免", "提取", "上缴", "挂钩", "减持", "出资", "发给",
    "扣押", "查封", "冻结", "没收", "罚款", "吊销", "拘留", "定罪", "处刑", "处罚",
    "招收", "录用", "聘任", "担任", "辞去", "免职", "退出",
    "检查", "检验", "查验", "考核", "抽查", "调查", "审查", "审议", "听证", "见证", "入账",
    "撤离", "执行", "履行", "实施", "使用", "制造", "配制", "配售", "施工", "投产", "供电", "传输", "收集", "申报",
)


def _normalize_actor(who: str) -> str:
    s = _PAREN_SPAN_RE.sub("", who) if ("（" in who or "(" in who) else who
    return _ACTOR_SEP_RE.sub("", s).strip()


def _extract_effective_conds(n: CompiledNorm) -> tuple[str, ...]:
    out: list[str] = [c.strip() for c in n.cond if c and c.strip()]
    for txt in (n.what, n.quote):
        m = _INLINE_COND_PREFIX_RE.match(txt.strip())
        if m:
            c = m.group(1).strip()
            if c and c not in out:
                out.append(c)
    return tuple(out)


def _extract_governed_action(n: CompiledNorm) -> tuple[str, set[str], set[str]]:
    raw = n.what.strip()
    modal_pat = {
        "duty": r"(?:应当|必须)",
        "prohibition": r"(?:不得|禁止)",
        "permission": r"(?:可以|有权)",
    }.get(n.kind)
    if modal_pat:
        mm = re.search(modal_pat, raw)
        if mm:
            raw = raw[mm.end() :].strip()
    else:
        m = _INLINE_COND_PREFIX_RE.match(raw)
        if m and (n.cond or len(raw) - m.end() >= 4):
            raw = raw[m.end() :].strip()
    m = _INLINE_COND_PREFIX_RE.match(raw)
    if m and len(raw) - m.end() >= 4:
        raw = raw[m.end() :].strip()
    raw = re.split(r"[；。]", raw)[0].strip()
    raw = _LEAD_ADV_RE.sub("", raw).strip()
    cleaned = _NON_CJK_RE.sub("", _ACTION_STOP_RE.sub("", raw))
    verbs = {v for v in _DISTINCT_ACTION_VERBS if v in cleaned}
    if len(cleaned) < 2:
        return cleaned, ({cleaned} if cleaned else set()), verbs
    return cleaned, {cleaned[i : i + 2] for i in range(len(cleaned) - 1)}, verbs


def _conditions_complementary(
    cond_a: tuple[str, ...],
    cond_b: tuple[str, ...],
    *,
    same_article: bool = True,
    exact_same_predicate: bool = False,
) -> bool:
    """Return True if `cond_a` and `cond_b` partition into mutually exclusive or general-vs-special branches."""
    if not cond_a and not cond_b:
        return False
    joined_a = "；".join(cond_a)
    joined_b = "；".join(cond_b)
    if (
        not same_article
        and any(tok in joined_a for tok in ("下列情形", "所列情形", "列举情形"))
        and any(tok in joined_b for tok in ("下列情形", "所列情形", "列举情形"))
    ):
        return True
    for pos_tok, neg_tok in (
        ("前", "后"),
        ("之前", "之后"),
        ("决定前", "决定"),
        ("期满", "提前"),
        ("以内", "以外"),
        ("以上", "不满"),
        ("以上", "不足"),
        ("超过", "以下"),
        ("同意", "不同意"),
        ("批准", "未批准"),
        ("许可", "未经许可"),
        ("有关", "无关"),
        ("有追索权", "无追索权"),
        ("降低", "提高"),
        ("境内", "境外"),
        ("自己", "第三人"),
        ("各自", "共同"),
        ("超收", "结余"),
        ("未发表", "已发表"),
        ("经验收合格", "未经验收"),
        ("故意", "过失"),
        ("表明", "不能确定"),
    ):
        if (pos_tok in joined_a and neg_tok in joined_b) or (neg_tok in joined_a and pos_tok in joined_b):
            return True

    for neg_src, pos_dst in ((joined_a, joined_b), (joined_b, joined_a)):
        for stem in _NEG_STEM_RE.findall(neg_src):
            if stem in pos_dst and not re.search(rf"(?:没有|未经|不能|未|不|无|非){re.escape(stem)}", pos_dst):
                return True

    norm_a = [c for c in (_NON_CJK_ALNUM_RE.sub("", _BOILERPLATE_COND_RE.sub("", x)) for x in cond_a) if c]
    norm_b = [c for c in (_NON_CJK_ALNUM_RE.sub("", _BOILERPLATE_COND_RE.sub("", x)) for x in cond_b) if c]
    for ca in norm_a:
        stem_a = _INTERNAL_NEG_TOKENS_RE.sub("", ca)
        is_neg_a = stem_a != ca
        for cb in norm_b:
            stem_b = _INTERNAL_NEG_TOKENS_RE.sub("", cb)
            is_neg_b = stem_b != cb
            if is_neg_a != is_neg_b and len(stem_a) >= 2 and len(stem_b) >= 2 and (stem_a in stem_b or stem_b in stem_a):
                return True

    if bool(norm_a) != bool(norm_b):
        only_c = "；".join(norm_a or norm_b)
        if not exact_same_predicate or _SPECIAL_EXCEPTION_COND_RE.search(only_c):
            return True
        return False

    if norm_a and norm_b:
        ca_all = "".join(norm_a)
        cb_all = "".join(norm_b)
        bga = {ca_all[i : i + 2] for i in range(len(ca_all) - 1)} if len(ca_all) >= 2 else {ca_all}
        bgb = {cb_all[i : i + 2] for i in range(len(cb_all) - 1)} if len(cb_all) >= 2 else {cb_all}
        if not bga or not bgb or (len(bga & bgb) / min(len(bga), len(bgb))) < 0.35:
            return True
    return False


def _has_explicit_exception_link(n: CompiledNorm) -> bool:
    if n.exc:
        return True
    blob = " ".join([n.quote, n.what, *n.cond])
    return bool(_EXCEPTION_MARKER_RE.search(blob))


def _pick_deontic_pair_quote(
    art_a: ArticleRecord,
    pno_a: str,
    na: CompiledNorm,
    art_b: ArticleRecord,
    pno_b: str,
    nb: CompiledNorm,
) -> str:
    """Extract a verbatim quote covering the matched norm pair, never falling back to an unrelated sentence."""
    qa = na.quote.strip()
    qb = nb.quote.strip()
    if art_a.article_key == art_b.article_key:
        if qa and qb:
            if qb in qa:
                return qa
            if qa in qb:
                return qb
            spans: list[str] = []
            if pno_a == pno_b and pno_a in art_a.corpus_paras and art_a.corpus_paras[pno_a]:
                cp = art_a.corpus_paras[pno_a]
                spans.extend(_verbatim_sentences(cp))
                spans.append(cp)
            if art_a.corpus_text:
                spans.extend(_verbatim_sentences(art_a.corpus_text))
                cp_a = art_a.corpus_paras.get(pno_a, "")
                cp_b = art_a.corpus_paras.get(pno_b, "")
                if cp_a and cp_b and f"{cp_a}\n{cp_b}" in art_a.corpus_text:
                    spans.append(f"{cp_a}\n{cp_b}")
                spans.append(art_a.corpus_text)
            for sp in spans:
                if qa in sp and qb in sp:
                    return sp
        return qa or qb
    return qa or qb


def detect_deontic_tension(statute: StatuteScanInput) -> list[dict[str, Any]]:
    """Detect same-article or intra-statute norm pairs sharing subject & governed positive action predicate
    with differing deontic modalities, excluding complementary positive/negative formulations (`应当保护…不得破坏`,
    `应当招收…不得拒绝`) and partitioned conditional branches (`P` vs `¬P`).

    All machine-screened modal leads are conservatively tagged as `interpretiveGap` with `priority="standard"`
    awaiting human legal review (`AGENTS.md` Art. 1.2).
    """
    findings: list[dict[str, Any]] = []
    by_actor: dict[
        str, list[tuple[ArticleRecord, str, CompiledNorm, str, set[str], set[str], tuple[str, ...]]]
    ] = defaultdict(list)

    for art in statute.articles:
        if art.article_key in statute.deleted_keys:
            continue
        for pno, norm in art.all_norms():
            if norm.kind not in ("duty", "prohibition", "permission"):
                continue
            actor = _normalize_actor(norm.who)
            if len(actor) < 2 or actor in _GENERIC_ACTORS:
                continue
            if _has_explicit_exception_link(norm):
                continue
            if norm.kind == "prohibition" and _COMPLEMENTARY_PROHIBITION_RE.search(f"{norm.what} {norm.quote}"):
                continue
            core_str, bigrams, verbs = _extract_governed_action(norm)
            if len(core_str) < 3 or not bigrams:
                continue
            eff_conds = _extract_effective_conds(norm)
            by_actor[actor].append((art, pno, norm, core_str, bigrams, verbs, eff_conds))

    seen_seeds: set[str] = set()
    seen_ids: dict[str, str] = {}
    modality_zh = {"duty": "义务（应当/必须）", "prohibition": "禁令（不得/禁止）", "permission": "允许（可以）"}

    for actor, bucket in sorted(by_actor.items()):
        if len(bucket) < 2 or len(bucket) > 80:
            continue
        for i in range(len(bucket)):
            art_a, pno_a, na, core_a, bg_a, verbs_a, conds_a = bucket[i]
            for j in range(i + 1, len(bucket)):
                art_b, pno_b, nb, core_b, bg_b, verbs_b, conds_b = bucket[j]
                if (na.kind, nb.kind) not in _CONFLICTING_MODALITY_PAIRS:
                    continue
                if not (verbs_a & verbs_b):
                    continue
                first_va = min(verbs_a, key=lambda v: core_a.find(v))
                first_vb = min(verbs_b, key=lambda v: core_b.find(v))
                if first_va != first_vb:
                    continue
                if ("各自" in na.what and "共同" in nb.what) or ("共同" in na.what and "各自" in nb.what):
                    continue
                if ("提前" in na.what and "提前" not in nb.what) or ("提前" in nb.what and "提前" not in na.what):
                    continue
                shared = bg_a & bg_b
                if len(shared) < 2:
                    continue
                overlap_ratio = len(shared) / min(len(bg_a), len(bg_b))
                same_article = art_a.article_key == art_b.article_key
                min_ratio = 0.65 if same_article else 0.78
                if overlap_ratio < min_ratio:
                    continue
                exact_same_pred = core_a == core_b and len(core_a) >= 6
                if _conditions_complementary(
                    conds_a,
                    conds_b,
                    same_article=same_article,
                    exact_same_predicate=exact_same_pred,
                ):
                    continue

                quote = _pick_deontic_pair_quote(art_a, pno_a, na, art_b, pno_b, nb)
                if not quote:
                    continue

                ep_a = (art_a.article_key, pno_a, na.kind)
                ep_b = (art_b.article_key, pno_b, nb.kind)
                lo_ep, hi_ep = (ep_a, ep_b) if ep_a <= ep_b else (ep_b, ep_a)
                seed = (
                    f"scan|deontic|{statute.law_id}|{actor}|{first_va}|"
                    f"{lo_ep[0]}:{lo_ep[1]}:{lo_ep[2]}|{hi_ep[0]}:{hi_ep[1]}:{hi_ep[2]}"
                )
                legacy_seed = (
                    f"scan|deontic|{statute.law_id}|{actor}|"
                    f"{art_a.article_key}:{pno_a}|{art_b.article_key}:{pno_b}|{na.kind}|{nb.kind}"
                )
                if seed in seen_seeds:
                    continue
                seen_seeds.add(seed)

                shared_kw = "、".join(sorted(shared)[:4])
                is_hard_clash = {na.kind, nb.kind} == {"duty", "prohibition"}
                loc_desc = (
                    f"第{art_a.article_key}条内部（第{pno_a}款与第{pno_b}款）"
                    if same_article
                    else f"第{art_a.article_key}条与第{art_b.article_key}条"
                )
                paras = list(dict.fromkeys(p for p in (pno_a, pno_b) if p)) if same_article else []
                findings.append(
                    {
                        "id": _allocate_unique_finding_id(seed, seen_ids),
                        "origin_key": seed,
                        "legacy_origin_key": legacy_seed,
                        "detector": "deontic_tension",
                        "subkind": "must_vs_prohibited" if is_hard_clash else "mandatory_vs_permissive",
                        "law_id": statute.law_id,
                        "articles": [art_a.article_key] if same_article else [art_a.article_key, art_b.article_key],
                        "paragraphs": paras,
                        "topic_class": "obligation_or_ambiguity_gap",
                        "hypothesis_taxonomy": "interpretiveGap",
                        "priority": "standard",
                        "witness": {
                            "subject": actor,
                            "governing_verb": first_va,
                            "shared_action_bigrams": sorted(shared)[:6],
                            "action_overlap_ratio": round(overlap_ratio, 3),
                            "norm_a": {
                                "article": art_a.article_key,
                                "para": pno_a,
                                "kind": na.kind,
                                "what": na.what,
                                "quote": na.quote,
                            },
                            "norm_b": {
                                "article": art_b.article_key,
                                "para": pno_b,
                                "kind": nb.kind,
                                "what": nb.what,
                                "quote": nb.quote,
                            },
                        },
                        "title_zh": f"{loc_desc}对主体「{actor}」同类行为（{first_va}）分设不同规范模态，待核查适用边界",
                        "summary_zh": (
                            f"{loc_desc}均针对主体「{actor}」围绕「{first_va}」（{shared_kw}）设定规范：一方为{modality_zh[na.kind]}，"
                            f"另一方为{modality_zh[nb.kind]}，且未检索到显式但书或条号转致，需结合一般/特别关系与适用前提核查是否存在解释张力。"
                        ),
                        "counterexample_zh": (
                            f"反例情景：若主体「{actor}」在重叠事实场景下同时触发两处规范，规范甲规定「{na.what[:40]}」（{modality_zh[na.kind]}），"
                            f"规范乙规定「{nb.what[:40]}」（{modality_zh[nb.kind]}），需以作用域划分或多解释分支明确衔接关系。"
                        ),
                        "quote": quote,
                    }
                )

    return findings


# ---------------------------------------------------------------------------
# Detector 4: `voting_denominator_ambiguity`
# ---------------------------------------------------------------------------


def detect_voting_denominator_ambiguity(statute: StatuteScanInput) -> list[dict[str, Any]]:
    """Inspect each voting/resolution-passing threshold clause itself and flag ONLY clauses that
    genuinely omit their denominator pool (`全体/总额/总数` vs `出席/到会/参加/所持表决权`) or mix
    contradictory denominator qualifiers on the SAME single resolution threshold."""
    findings: list[dict[str, Any]] = []
    seen_ids: dict[str, str] = {}
    live_articles = [a for a in statute.articles if a.article_key not in statute.deleted_keys]

    exclusion_articles: list[tuple[str, str]] = []
    for a in live_articles:
        ft = a.full_text()
        m_ex = _VOTING_EXCLUSION_RE.search(ft)
        if m_ex:
            exclusion_articles.append((a.article_key, m_ex.group(0)))

    for art in live_articles:
        full = art.full_text()
        if not full or not _VOTING_KEYWORD_RE.search(full):
            continue
        if not any(rx.search(full) for rx, _, _, _ in _VOTING_RATIO_SPECS):
            continue

        same_art_excl = _VOTING_EXCLUSION_RE.search(full)
        nearby_excl: tuple[str, str] | None = None
        if not same_art_excl and exclusion_articles and art.base_no > 0:
            for ex_key, ex_tok in exclusion_articles:
                ex_rec = statute.by_key.get(ex_key)
                if ex_rec and ex_rec.base_no > 0 and 0 < abs(ex_rec.base_no - art.base_no) <= 16:
                    ex_text = ex_rec.full_text()
                    shared_body = [
                        w for w in ("债权人", "股东", "董事", "监事", "委员", "成员", "代表") if w in full and w in ex_text
                    ]
                    if shared_body:
                        nearby_excl = (ex_key, ex_tok)
                        break

        seen_art: set[str] = set()
        for pno, ptxt in _live_paragraph_texts(art):
            paras = [pno] if pno else []
            para_tag = f"|p{pno}" if pno else ""
            loc_zh = _article_para_label_zh(art, paras)
            for sent in re.split(r"[。；\n]+", ptxt):
                sent = sent.strip()
                if not sent or not any(rx.search(sent) for rx, _, _, _ in _VOTING_RATIO_SPECS):
                    continue
                for clause in re.split(r"[，]+", sent):
                    clause = clause.strip()
                    if not clause or _VOTING_NON_PASS_FILTER_RE.search(clause):
                        continue
                    m = _VOTING_PASS_CLAUSE_RE.search(clause) or _VOTING_REVERSE_PASS_CLAUSE_RE.search(clause)
                    if m is None:
                        continue
                    prefix = m.group("prefix")
                    mid = m.group("mid")
                    if "获得" in prefix and "选票" in (prefix + mid):
                        continue
                    ratio_label = m.group("ratio")
                    ratio, strict_gt = _VOTING_RATIO_MAP[ratio_label]

                    has_conflict = bool(_CONFLICTING_SINGLE_CLAUSE_DENOM_RE.search(clause))
                    has_explicit = bool(_EXPLICIT_VOTING_DENOM_RE.search(clause))
                    if not has_conflict and has_explicit:
                        continue

                    subkind = (
                        "contradictory_voting_denominator"
                        if has_conflict
                        else "unspecified_voting_denominator"
                    )
                    seed = f"scan|voting|{statute.law_id}|{art.article_key}{para_tag}|{ratio_label}|{subkind}"
                    legacy_seed = f"scan|voting|{statute.law_id}|{art.article_key}|{ratio_label}|{subkind}"
                    if seed in seen_art:
                        continue
                    quote = _pick_verbatim_quote(art, clause, pno)
                    if not quote:
                        continue
                    seen_art.add(seed)

                    related_arts = [art.article_key]
                    excl_note = ""
                    if same_art_excl:
                        excl_note = f"（同条并含表决资格规定「{same_art_excl.group(0)}」）"
                    elif nearby_excl:
                        related_arts = sorted(
                            dict.fromkeys([nearby_excl[0], art.article_key]),
                            key=lambda k: statute.by_key[k].base_no,
                        )
                        excl_note = f"（关联第{nearby_excl[0]}条表决资格规定「{nearby_excl[1]}」）"

                    witness = solve_voting_denominator_witness(ratio, strict_gt=strict_gt)
                    if has_conflict:
                        title_zh = f"{loc_zh}表决通过条款「{clause}」在同一门槛内并置出席基数与全体总额分母"
                        summary_zh = (
                            f"表决通过分句「{clause}」在同一决议门槛上同时出现出席/到会限定与全体/总额限定{excl_note}，"
                            f"需通过多解释 `Interpretation.Reading` 明确分母基数。"
                        )
                    else:
                        title_zh = f"{loc_zh}表决通过条款「{clause}」未明示按全体基数抑或出席/到会基数计票"
                        summary_zh = (
                            f"表决通过分句「{clause}」仅规定多数决比例「{ratio_label}」而未明示分母为全体组成人员/全体成员"
                            f"抑或出席/到会并有表决权人员{excl_note}，不同分母口径直接影响决议是否通过。"
                        )

                    witness_out: dict[str, Any] = {
                        **witness,
                        "article": art.article_key,
                        "ratio_phrase": ratio_label,
                        "matched_clause": clause,
                        "has_explicit_denominator": has_explicit,
                        "has_conflicting_denominator": has_conflict,
                        "related_exclusion_articles": related_arts,
                    }
                    if pno:
                        witness_out["paragraph"] = int(pno) if pno.isdigit() else pno
                    findings.append(
                        {
                            "id": _allocate_unique_finding_id(seed, seen_ids),
                            "origin_key": seed,
                            "legacy_origin_key": legacy_seed,
                            "detector": "voting_denominator_ambiguity",
                            "subkind": subkind,
                            "law_id": statute.law_id,
                            "articles": [art.article_key],
                            "paragraphs": paras,
                            "related_articles": related_arts,
                            "topic_class": "obligation_or_ambiguity_gap",
                            "hypothesis_taxonomy": "interpretiveGap",
                            "priority": "standard",
                            "witness": witness_out,
                            "title_zh": title_zh,
                            "summary_zh": summary_zh,
                            "counterexample_zh": (
                                f"反例情景：设全体基数为 {witness['total_pool']}、实际出席/到会有效表决基数为 {witness['sub_pool']}、"
                                f"赞成数为 {witness['yes_votes']}：按出席/到会分母计为 {witness['sub_pool_share']}（满足「{ratio_label}」通过），"
                                f"按全体基数分母计为 {witness['total_pool_share']}（未达「{ratio_label}」否决）。"
                            ),
                            "quote": quote,
                        }
                    )

    return findings


# ---------------------------------------------------------------------------
# Detector 5: `deadline_or_hierarchy_window`
# ---------------------------------------------------------------------------


def _duration_to_days_bounds(num: int, unit: str) -> tuple[int, int]:
    """Return `(min_days, max_days)` conservative calendar bounds for `日` / `个月` / `年`."""
    if unit == "日":
        return num, num
    if unit == "个月":
        return num * 28, num * 31
    if unit == "年":
        return num * 365, num * 366
    return num, num


def detect_deadline_or_hierarchy_window(statute: StatuteScanInput) -> list[dict[str, Any]]:
    """Flag multi-stage procedural deadline chains where sub-deadlines can exceed outer deadlines,
    or special-law administrative reconsideration (< 60d) / direct administrative litigation (< 6m / 180d)
    windows lagging behind general law."""
    findings: list[dict[str, Any]] = []
    seen_seeds: set[str] = set()
    seen_ids: dict[str, str] = {}

    for art in statute.articles:
        if art.article_key in statute.deleted_keys:
            continue
        full = art.full_text()
        if not full:
            continue
        para_units = _live_paragraph_texts(art)

        # 5A) Special-law administrative reconsideration window < 60 days vs 2023 Admin Reconsideration Law Art. 20
        if statute.short_title != "行政复议法" and "复议" in full:
            for pno, ptxt in para_units:
                if "复议" not in ptxt:
                    continue
                paras = [pno] if pno else []
                para_tag = f"|p{pno}" if pno else ""
                loc_zh = _article_para_label_zh(art, paras)
                for sent in _SENT_PERIOD_SPLIT_RE.split(ptxt):
                    if "复议" not in sent or _JUDICIAL_RECONSIDER_FILTER_RE.search(sent):
                        continue
                    if statute.short_title == "集会游行示威法" and art.article_key == "13":
                        continue
                    m_rec = _RECONSIDER_RE.search(sent)
                    if not m_rec:
                        continue
                    nv = parse_cn_number(m_rec.group(1))
                    if nv is None or nv.denominator != 1:
                        continue
                    d_spec = int(nv.numerator)
                    if d_spec >= 60:
                        continue
                    seed = f"scan|reconsider_lt_60|{statute.law_id}|{art.article_key}{para_tag}|{d_spec}"
                    legacy_seed = f"scan|reconsider_lt_60|{statute.law_id}|{art.article_key}|{d_spec}"
                    if seed in seen_seeds:
                        continue
                    quote = _pick_verbatim_quote(art, m_rec.group(0), pno)
                    if not quote:
                        continue
                    seen_seeds.add(seed)
                    findings.append(
                        {
                            "id": _allocate_unique_finding_id(seed, seen_ids),
                            "origin_key": seed,
                            "legacy_origin_key": legacy_seed,
                            "detector": "deadline_or_hierarchy_window",
                            "subkind": "special_admin_reconsideration_lt_60d",
                            "law_id": statute.law_id,
                            "articles": [art.article_key],
                            "paragraphs": paras,
                            "topic_class": "procedure_or_limitation_clash",
                            "hypothesis_taxonomy": "legislativeDefect",
                            "priority": "high",
                            "witness": {
                                "special_law_days": d_spec,
                                "general_law_days": 60,
                                "min_conflict_day": d_spec + 1,
                                "max_conflict_day": 60,
                                "conflict_window_days": 60 - d_spec,
                                "general_law_authority": "《行政复议法》（2023修订）第20条第1款（仅允许法律规定超过60日）",
                            },
                            "title_zh": f"{loc_zh}行政复议申请期限为 {d_spec} 日，低于现行《行政复议法》60 日底线",
                            "summary_zh": (
                                f"2023年修订《行政复议法》第20条第1款确立60日一般复议期限，且但书仅允许「超过六十日」的特别法例外；"
                                f"本条仍保留 {d_spec} 日短期限，形成跨法救济窗口冲突。"
                            ),
                            "counterexample_zh": (
                                f"反例情景：当事人在知道行政行为之日起第 {d_spec + 1} 日至第 60 日（共 {60 - d_spec} 日冲突窗口）申请行政复议，"
                                f"依本条已超期失权，依《行政复议法》第20条仍属法定期限内。"
                            ),
                            "quote": quote,
                        }
                    )

        # 5B) Special-law direct administrative litigation window < 6 months / 180 days vs Admin Litigation Law Art. 46
        if statute.short_title != "行政诉讼法" and ("诉讼" in full or "起诉" in full):
            for pno, ptxt in para_units:
                if "诉讼" not in ptxt and "起诉" not in ptxt:
                    continue
                paras = [pno] if pno else []
                para_tag = f"|p{pno}" if pno else ""
                loc_zh = _article_para_label_zh(art, paras)
                for sent in _SENT_PERIOD_SPLIT_RE.split(ptxt):
                    if ("诉讼" not in sent and "起诉" not in sent) or _CIVIL_OR_POST_RECON_LIT_FILTER_RE.search(sent):
                        continue
                    if not _ADMIN_CONTEXT_RE.search(sent) and not _ADMIN_CONTEXT_RE.search(full):
                        continue
                    for m_lit in _ADMIN_LIT_DAYS_RE.finditer(sent):
                        # Double-check immediate clause before match does not refer to reconsideration decision (`复议决定`)
                        prefix = sent[max(0, m_lit.start() - 35) : m_lit.start()]
                        if "复议决定" in prefix or "复议期满" in prefix or "裁定" in prefix:
                            continue
                        nv = parse_cn_number(m_lit.group(1))
                        unit = m_lit.group(2)
                        if nv is None or nv.denominator != 1:
                            continue
                        val_i = int(nv.numerator)
                        _, max_days = _duration_to_days_bounds(val_i, unit)
                        if (unit == "个月" and val_i >= 6) or max_days >= 180:
                            continue
                        seed = f"scan|admin_lit_lt_180|{statute.law_id}|{art.article_key}{para_tag}|{val_i}|{unit}"
                        legacy_seed = f"scan|admin_lit_lt_180|{statute.law_id}|{art.article_key}|{val_i}|{unit}"
                        if seed in seen_seeds:
                            continue
                        quote = _pick_verbatim_quote(art, m_lit.group(0), pno)
                        if not quote:
                            continue
                        seen_seeds.add(seed)
                        disp = f"{val_i}{unit}"
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "deadline_or_hierarchy_window",
                                "subkind": "special_admin_litigation_lt_6m",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "procedure_or_limitation_clash",
                                "hypothesis_taxonomy": "interpretiveGap",
                                "priority": "standard",
                                "witness": {
                                    "special_law_window": disp,
                                    "special_law_max_days": max_days,
                                    "general_law_floor_days": 180,
                                    "min_conflict_day": max_days + 1,
                                    "max_conflict_day": 180,
                                    "general_law_authority": "《行政诉讼法》第46条第1款（6个月一般直接起诉期限，含「法律另有规定的除外」转致）",
                                },
                                "title_zh": f"{loc_zh}直接提起行政诉讼期限为 {disp}，显著短于《行政诉讼法》6 个月一般期限",
                                "summary_zh": (
                                    f"本条规定的直接起诉窗口为 {disp}（不超过 {max_days} 日），短于现行《行政诉讼法》第46条第1款 6 个月基准"
                                    f"（虽有「法律另有规定的除外」授权，仍须核查是否为旧法未联动修订或立法有意设置短时效）。"
                                ),
                                "counterexample_zh": (
                                    f"反例情景：当事人在第 {max_days + 1} 日至第 180 日间直接向人民法院起诉，"
                                    f"依《行政诉讼法》第46条一般期限尚未届满，但依本条特别短时效已丧失起诉权。"
                                ),
                                "quote": quote,
                            }
                        )

        # 5C) Multi-stage procedural deadline chains:
        #   (i) Upper-bounded validity/authorization cap without floor vs mandatory advance lead time
        m_cap = _CAP_DURATION_RE.search(full)
        m_lead = _LEAD_DURATION_RE.search(full)
        if m_cap and m_lead:
            nc = parse_cn_number(m_cap.group(1))
            nl = parse_cn_number(m_lead.group(1))
            if nc is not None and nl is not None and nc.denominator == 1 and nl.denominator == 1:
                # Normalize to months if both year/month, else days
                if m_cap.group(2) in ("年", "个月") and m_lead.group(2) in ("年", "个月"):
                    cap_u = int(nc.numerator) * (12 if m_cap.group(2) == "年" else 1)
                    lead_u = int(nl.numerator) * (12 if m_lead.group(2) == "年" else 1)
                    u_name = "个月"
                else:
                    cap_u = _duration_to_days_bounds(int(nc.numerator), m_cap.group(2))[1]
                    lead_u = _duration_to_days_bounds(int(nl.numerator), m_lead.group(2))[0]
                    u_name = "日"
                if lead_u >= 1 and cap_u >= 1:
                    unsat_vals = [t for t in range(1, min(cap_u, lead_u - 1) + 1)]
                    if unsat_vals:
                        paras = [
                            pno
                            for pno, ptxt in para_units
                            if pno and (m_cap.group(0) in ptxt or m_lead.group(0) in ptxt)
                        ]
                        para_tag = f"|p{'_'.join(paras)}" if paras else ""
                        seed = f"scan|lead_unsat|{statute.law_id}|{art.article_key}{para_tag}|{cap_u}|{lead_u}|{u_name}"
                        legacy_seed = f"scan|lead_unsat|{statute.law_id}|{art.article_key}|{cap_u}|{lead_u}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "deadline_or_hierarchy_window",
                                    "subkind": "advance_lead_exceeds_short_outer_duration",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "procedure_or_limitation_clash",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "outer_cap": cap_u,
                                        "advance_lead": lead_u,
                                        "unit": u_name,
                                        "unsat_outer_durations": unsat_vals[:10],
                                    },
                                    "title_zh": f"第{art.article_key}条仅设总期限上限（{m_cap.group(0)}）未设下限，短期限下提前 {m_lead.group(0)} 节点无解",
                                    "summary_zh": (
                                        f"条文允许总期限 T 在 (0, {cap_u}] {u_name}内取值，却一律要求在届满前 {lead_u} {u_name}履行前置程序，"
                                        f"当 T < {lead_u} {u_name}时非负履行时点无解。"
                                    ),
                                    "counterexample_zh": (
                                        f"反例情景：取合法总期限 T = {unsat_vals[0]} {u_name}（满足 ≤ {cap_u} {u_name}），"
                                        f"要求满足 r >= 0 且 r + {lead_u} <= {unsat_vals[0]}，该约束在非负时间域无解。"
                                    ),
                                    "quote": _pick_verbatim_quote(art, m_lead.group(0)),
                                }
                            )

        #   (ii) Upward review/submission deadline shorter than party objection/hearing window
        m_op = _OBJECTION_DAYS_RE.search(full)
        m_sub = _SUBMIT_REVIEW_DAYS_RE.search(full)
        if m_op and m_sub:
            no = parse_cn_number(m_op.group(1))
            ns = parse_cn_number(m_sub.group(1))
            if no and ns and no.denominator == 1 and ns.denominator == 1:
                op_d, sub_d = int(no.numerator), int(ns.numerator)
                if sub_d < op_d:
                    paras = [
                        pno
                        for pno, ptxt in para_units
                        if pno and (m_op.group(0) in ptxt or m_sub.group(0) in ptxt)
                    ]
                    para_tag = f"|p{'_'.join(paras)}" if paras else ""
                    seed = f"scan|order_gap|{statute.law_id}|{art.article_key}{para_tag}|{sub_d}|{op_d}"
                    legacy_seed = f"scan|order_gap|{statute.law_id}|{art.article_key}|{sub_d}|{op_d}"
                    if seed not in seen_seeds:
                        seen_seeds.add(seed)
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "deadline_or_hierarchy_window",
                                "subkind": "submission_before_objection_window_closes",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "procedure_or_limitation_clash",
                                "hypothesis_taxonomy": "interpretiveGap",
                                "priority": "high",
                                "witness": {
                                    "submit_days": sub_d,
                                    "objection_days": op_d,
                                    "first_post_submit_objection_day": sub_d + 1,
                                },
                                "title_zh": f"第{art.article_key}条报请复核/批准期限（{sub_d} 日）短于当事人提意见期限（{op_d} 日）",
                                "summary_zh": (
                                    f"报请上级复核/批准节点最迟在第 {sub_d} 日完成，而当事人陈述异议窗口持续至第 {op_d} 日，"
                                    f"未明文规定须待第 {op_d} 日届满后方得作出核准决定。"
                                ),
                                "counterexample_zh": (
                                    f"反例情景：第 {sub_d} 日已报送复核，当事人在第 {sub_d + 1} 日（仍在 {op_d} 日法定期限内）提交异议时，"
                                    f"复核程序已提前启动甚至可能已作出决定。"
                                ),
                                "quote": _pick_verbatim_quote(art, m_op.group(0)),
                            }
                        )

        #   (iii) Sequential sub-deadlines sum exceeding an explicit outer total deadline cap
        m_outer = _OUTER_TOTAL_DAYS_RE.search(full)
        if m_outer and not re.search(r"(?:不计算在内|扣除|除外)", full):
            n_out = parse_cn_number(m_outer.group(1))
            if n_out and n_out.denominator == 1:
                outer_d = int(n_out.numerator)
                stage_days: list[tuple[int, str]] = []
                for ms in _STAGE_DAYS_RE.finditer(full):
                    ns = parse_cn_number(ms.group(1))
                    if ns and ns.denominator == 1:
                        stage_days.append((int(ns.numerator), ms.group(0)))
                total_sub = sum(d for d, _ in stage_days)
                if len(stage_days) >= 2 and total_sub > outer_d:
                    matched_toks = [m_outer.group(0), *(tok for _, tok in stage_days)]
                    paras = [
                        pno
                        for pno, ptxt in para_units
                        if pno and any(tok in ptxt for tok in matched_toks)
                    ]
                    para_tag = f"|p{'_'.join(paras)}" if paras else ""
                    seed = f"scan|sum_exceeds|{statute.law_id}|{art.article_key}{para_tag}|{outer_d}|{total_sub}"
                    legacy_seed = f"scan|sum_exceeds|{statute.law_id}|{art.article_key}|{outer_d}|{total_sub}"
                    if seed not in seen_seeds:
                        seen_seeds.add(seed)
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "deadline_or_hierarchy_window",
                                "subkind": "sub_deadlines_sum_exceeds_outer_cap",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "procedure_or_limitation_clash",
                                "hypothesis_taxonomy": "legislativeDefect",
                                "priority": "high",
                                "witness": {
                                    "outer_cap_days": outer_d,
                                    "sub_stage_days": [d for d, _ in stage_days],
                                    "sum_sub_stage_days": total_sub,
                                    "overflow_days": total_sub - outer_d,
                                },
                                "title_zh": f"第{art.article_key}条各分阶段法定期限之和（{total_sub} 日）超出总期限上限（{outer_d} 日）",
                                "summary_zh": (
                                    f"条文设定总期限上限为 {outer_d} 日，但各串联子阶段期限累计达 {total_sub} 日且无扣除条款，"
                                    f"极端用足各子期限时超出总期限 {total_sub - outer_d} 日。"
                                ),
                                "counterexample_zh": (
                                    f"反例情景：各阶段均在法定上限日（{' + '.join(str(d) for d, _ in stage_days)} = {total_sub} 日）完成，"
                                    f"总耗时 {total_sub} 日 > 总期限上限 {outer_d} 日。"
                                ),
                                "quote": _pick_verbatim_quote(art, m_outer.group(0)),
                            }
                        )

    return [fn for fn in findings if fn.get("quote")]


# ---------------------------------------------------------------------------
# Detector 6: `dangling_internal_referral`
# ---------------------------------------------------------------------------


_EXT_CITATION_MASK_RE = re.compile(r"《[^》]+》(?:" + ARTICLE_LABEL + r")?(?:第" + NUMERAL + r"款)?")


def _mask_external_citations(sent: str) -> str:
    """Blank out `《...》第X条(第Y款)?` spans so cross-statute citations are never misread as self-citations."""
    if "《" not in sent:
        return sent
    return _EXT_CITATION_MASK_RE.sub(
        lambda m: " " * len(m.group(0)),
        sent,
    )


def detect_dangling_internal_referral(statute: StatuteScanInput) -> list[dict[str, Any]]:
    """Check `前款` in paragraph 1 (`p1`), `前N款` in `<= N` paragraphs, `本条第Y款`, `前条`,
    or intra-statute `第X条` references pointing to non-existent or deleted (`（删去）`) live articles in `CnLawNational/S`."""
    if statute.is_unnumbered_body:
        return []
    findings: list[dict[str, Any]] = []
    seen_seeds: set[str] = set()
    seen_ids: dict[str, str] = {}

    numbered_articles = [a for a in statute.articles if a.article_key != "body"]
    predecessor: dict[str, ArticleRecord] = {}
    for prev_a, cur_a in zip(numbered_articles, numbered_articles[1:]):
        predecessor[cur_a.article_key] = prev_a
    max_base = max((a.base_no for a in numbered_articles), default=0)

    for art in numbered_articles:
        if art.article_key in statute.deleted_keys:
            continue
        live_paras = {pno for pno, pst in art.paragraphs if pst == "inForce"}
        total_paras = len(art.paragraphs)

        for pno, pst in art.paragraphs:
            if pst != "inForce":
                continue
            p_int = int(pno) if pno.isdigit() else 0
            ptxt = art.paragraph_text(pno)
            if not ptxt or ("条" not in ptxt and "款" not in ptxt):
                continue
            paras = [pno] if pno else []
            loc_zh = _article_para_label_zh(art, paras)

            for sent in _REF_SENT_SPLIT_RE.split(ptxt):
                sent = sent.strip()
                if not sent or ("条" not in sent and "款" not in sent):
                    continue
                # Skip quoted amendment decisions or explicit historical transitional descriptions
                if _AMEND_HIST_RE.search(sent):
                    continue
                masked = _mask_external_citations(sent)

                # 6A) `前款` in paragraph 1 (`p1`)
                if p_int == 1 and _PREV_PARA_RE.search(masked):
                    seed = f"scan|prev_p1|{statute.law_id}|{art.article_key}|p{pno}"
                    legacy_seed = f"scan|prev_p1|{statute.law_id}|{art.article_key}"
                    if seed not in seen_seeds:
                        seen_seeds.add(seed)
                        findings.append(
                            {
                                "id": _allocate_unique_finding_id(seed, seen_ids),
                                "origin_key": seed,
                                "legacy_origin_key": legacy_seed,
                                "detector": "dangling_internal_referral",
                                "subkind": "prev_para_in_paragraph_1",
                                "law_id": statute.law_id,
                                "articles": [art.article_key],
                                "paragraphs": paras,
                                "topic_class": "stale_or_broken_ref",
                                "hypothesis_taxonomy": "legislativeDefect",
                                "priority": "high",
                                "witness": {"article": art.article_key, "paragraph": 1, "token": "前款", "preceding_paragraphs": 0},
                                "title_zh": f"第{art.article_key}条第1款出现「前款」援引，但首款之前无前款",
                                "summary_zh": f"第{art.article_key}条第1款正文援引「前款」，而第1款之前不存在任何款项，属悬空内部引用。",
                                "counterexample_zh": f"反例情景：定位至第{art.article_key}条第1款（p = 1），前置款数 p - 1 = 0，「前款」指向空集。",
                                "quote": _pick_verbatim_quote(art, "前款", pno),
                            }
                        )

                # 6B) `前N款` where current paragraph `p <= N` (e.g. `前三款` in `<= 3` paragraphs)
                for m_pn in _PREV_N_PARA_RE.finditer(masked):
                    n_req = parse_cn_numeral(m_pn.group(1))
                    if n_req is not None and (p_int <= n_req or total_paras <= n_req):
                        seed = f"scan|prev_n|{statute.law_id}|{art.article_key}|p{pno}|{n_req}"
                        legacy_seed = f"scan|prev_n|{statute.law_id}|{art.article_key}|{pno}|{n_req}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": "prev_n_paras_insufficient",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "article": art.article_key,
                                        "paragraph": p_int,
                                        "total_paragraphs": total_paras,
                                        "required_preceding_paragraphs": n_req,
                                        "available_preceding_paragraphs": max(0, p_int - 1),
                                        "token": m_pn.group(0),
                                    },
                                    "title_zh": f"第{art.article_key}条第{pno}款援引「{m_pn.group(0)}」，但前置款数不足 {n_req} 款",
                                    "summary_zh": (
                                        f"第{art.article_key}条共 {total_paras} 款，第{pno}款之前仅有 {max(0, p_int - 1)} 款，"
                                        f"无法满足「{m_pn.group(0)}」所需的 {n_req} 个前置款项。"
                                    ),
                                    "counterexample_zh": (
                                        f"反例情景：在第{art.article_key}条第{pno}款处解析「{m_pn.group(0)}」，"
                                        f"前置款集合大小为 {max(0, p_int - 1)} < {n_req}。"
                                    ),
                                    "quote": _pick_verbatim_quote(art, m_pn.group(0), pno),
                                }
                            )

                # 6C) `本条第Y款` missing in `art.paragraphs`
                for m_tp in _THIS_ART_PARA_RE.finditer(masked):
                    tp = parse_cn_numeral(m_tp.group(1))
                    if tp is not None and str(tp) not in live_paras:
                        seed = f"scan|this_para|{statute.law_id}|{art.article_key}|p{pno}|{tp}"
                        legacy_seed = f"scan|this_para|{statute.law_id}|{art.article_key}|{pno}|{tp}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": "missing_same_article_paragraph",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "article": art.article_key,
                                        "paragraph": p_int,
                                        "target_paragraph": tp,
                                        "actual_paragraphs": total_paras,
                                        "token": m_tp.group(0),
                                    },
                                    "title_zh": f"第{art.article_key}条第{pno}款援引「{m_tp.group(0)}」，但本条仅有 {total_paras} 款",
                                    "summary_zh": f"条文内部引用第{tp}款超出本条现行有效款数（共 {total_paras} 款）。",
                                    "counterexample_zh": f"反例情景：检索第{art.article_key}条第{tp}款失败（本条有效款号为 {sorted(live_paras)}）。",
                                    "quote": _pick_verbatim_quote(art, m_tp.group(0), pno),
                                }
                            )

                # 6D) `前条` in first article or pointing to deleted predecessor or missing paragraph
                for m_pa in _PREV_ART_RE.finditer(masked):
                    prev_rec = predecessor.get(art.article_key)
                    t_para = parse_cn_numeral(m_pa.group(1)) if m_pa.group(1) else None
                    if prev_rec is None or prev_rec.article_key in statute.deleted_keys:
                        reason = "首条之前不存在前条" if prev_rec is None else f"前条（第{prev_rec.article_key}条）已被删去或失效"
                        seed = f"scan|prev_art|{statute.law_id}|{art.article_key}|p{pno}"
                        legacy_seed = f"scan|prev_art|{statute.law_id}|{art.article_key}|{pno}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": "dangling_previous_article",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "article": art.article_key,
                                        "paragraph": p_int,
                                        "predecessor": prev_rec.article_key if prev_rec else None,
                                        "token": m_pa.group(0),
                                    },
                                    "title_zh": f"{loc_zh}援引「{m_pa.group(0)}」，但{reason}",
                                    "summary_zh": f"第{art.article_key}条第{pno}款援引「{m_pa.group(0)}」，{reason}。",
                                    "counterexample_zh": f"反例情景：解析第{art.article_key}条之「{m_pa.group(0)}」时目标条文不存在或已删去。",
                                    "quote": _pick_verbatim_quote(art, m_pa.group(0), pno),
                                }
                            )
                    elif t_para is not None and not any(p == str(t_para) and st == "inForce" for p, st in prev_rec.paragraphs):
                        seed = f"scan|prev_art_p|{statute.law_id}|{art.article_key}|p{pno}|{t_para}"
                        legacy_seed = f"scan|prev_art_p|{statute.law_id}|{art.article_key}|{pno}|{t_para}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": "missing_previous_article_paragraph",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "article": art.article_key,
                                        "paragraph": p_int,
                                        "predecessor": prev_rec.article_key,
                                        "target_paragraph": t_para,
                                        "actual_paragraphs": len(prev_rec.paragraphs),
                                    },
                                    "title_zh": f"{loc_zh}援引「{m_pa.group(0)}」，但前条（第{prev_rec.article_key}条）仅有 {len(prev_rec.paragraphs)} 款",
                                    "summary_zh": f"对前条第{t_para}款的引用超出第{prev_rec.article_key}条实际款数。",
                                    "counterexample_zh": f"反例情景：第{prev_rec.article_key}条仅含 {len(prev_rec.paragraphs)} 款，不存在第{t_para}款。",
                                    "quote": _pick_verbatim_quote(art, m_pa.group(0), pno),
                                }
                            )

                # 6E) Intra-statute `本法第X条(第Y款)?` (incl. chained references) & unbracketed internal `依照第X条`
                ref_targets: list[tuple[str, int | None, str]] = []
                for cm in _SELF_CHAIN_RE.finditer(masked):
                    for tok in ARTICLE_LABEL_RE.finditer(cm.group("chain")):
                        ref_targets.append((str(parse_article_label(tok.group(0))), None, cm.group(0)))
                for sm in _SELF_CITE_RE.finditer(masked):
                    tp = parse_cn_numeral(sm.group("para")) if sm.group("para") else None
                    ref_targets.append((str(parse_article_label(sm.group("art"))), tp, sm.group(0)))
                for bm in _BARE_INTERNAL_ART_RE.finditer(masked):
                    tp = parse_cn_numeral(bm.group("para")) if bm.group("para") else None
                    ref_targets.append((str(parse_article_label(bm.group("art"))), tp, bm.group(0)))

                for t_key, t_para, raw_tok in ref_targets:
                    target_rec = statute.by_key.get(t_key)
                    if target_rec is None or t_key in statute.deleted_keys:
                        is_del = target_rec is not None and t_key in statute.deleted_keys
                        subk = "ref_to_deleted_article" if is_del else "ref_to_nonexistent_article"
                        reason = f"第{t_key}条已删去/失效" if is_del else f"本法现行骨架（最大第{max_base}条）不存在第{t_key}条"
                        seed = f"scan|{subk}|{statute.law_id}|{art.article_key}|p{pno}|{t_key}"
                        legacy_seed = f"scan|{subk}|{statute.law_id}|{art.article_key}|{t_key}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": subk,
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "source_article": art.article_key,
                                        "source_paragraph": p_int,
                                        "target_article": t_key,
                                        "target_deleted": is_del,
                                        "statute_max_article": max_base,
                                        "token": raw_tok,
                                    },
                                    "title_zh": f"{loc_zh}法内援引「{raw_tok}」指向不存在或已删去的第{t_key}条",
                                    "summary_zh": f"第{art.article_key}条第{pno}款援引「{raw_tok}」，但{reason}。",
                                    "counterexample_zh": f"反例情景：在《{statute.short_title}》现行有效条文集合中解析目标条号 {t_key} 失败（{reason}）。",
                                    "quote": _pick_verbatim_quote(art, raw_tok, pno),
                                }
                            )
                    elif t_para is not None and not any(p == str(t_para) and st == "inForce" for p, st in target_rec.paragraphs):
                        seed = f"scan|ref_para|{statute.law_id}|{art.article_key}|p{pno}|{t_key}|{t_para}"
                        legacy_seed = f"scan|ref_para|{statute.law_id}|{art.article_key}|{t_key}|{t_para}"
                        if seed not in seen_seeds:
                            seen_seeds.add(seed)
                            findings.append(
                                {
                                    "id": _allocate_unique_finding_id(seed, seen_ids),
                                    "origin_key": seed,
                                    "legacy_origin_key": legacy_seed,
                                    "detector": "dangling_internal_referral",
                                    "subkind": "ref_to_nonexistent_paragraph",
                                    "law_id": statute.law_id,
                                    "articles": [art.article_key],
                                    "paragraphs": paras,
                                    "topic_class": "stale_or_broken_ref",
                                    "hypothesis_taxonomy": "legislativeDefect",
                                    "priority": "high",
                                    "witness": {
                                        "source_article": art.article_key,
                                        "source_paragraph": p_int,
                                        "target_article": t_key,
                                        "target_paragraph": t_para,
                                        "actual_paragraphs": len(target_rec.paragraphs),
                                        "token": raw_tok,
                                    },
                                    "title_zh": f"{loc_zh}法内援引「{raw_tok}」，但第{t_key}条仅有 {len(target_rec.paragraphs)} 款",
                                    "summary_zh": f"第{art.article_key}条第{pno}款援引第{t_key}条第{t_para}款，超出目标条文实际款数（{len(target_rec.paragraphs)} 款）。",
                                    "counterexample_zh": f"反例情景：第{t_key}条有效款数为 {len(target_rec.paragraphs)}，目标第{t_para}款不存在。",
                                    "quote": _pick_verbatim_quote(art, raw_tok, pno),
                                }
                            )

    return [fn for fn in findings if fn.get("quote")]


DETECTOR_FUNCS = {
    "boundary_collision_or_gap": detect_boundary_collision_or_gap,
    "penalty_or_tier_cliff": detect_penalty_or_tier_cliff,
    "deontic_tension": detect_deontic_tension,
    "voting_denominator_ambiguity": detect_voting_denominator_ambiguity,
    "deadline_or_hierarchy_window": detect_deadline_or_hierarchy_window,
    "dangling_internal_referral": detect_dangling_internal_referral,
}


# ---------------------------------------------------------------------------
# Statute & Repository Scan Orchestration
# ---------------------------------------------------------------------------


def detect_article_truncation_warnings(art: ArticleRecord) -> list[dict[str, Any]]:
    """Detect legacy pre-#1213 `CnLawNational/N` extractor truncation caps (Issue #2638):
    - String length hitting exact legacy caps (`who=160`, `what=300`, `amt=180`, `quote=220`, `cond/exc item=180`)
    - `len(cond) == 6` or `len(exc) == 6` when `S.childPaths` has `> 6` sub-items."""
    warnings: list[dict[str, Any]] = []
    seen: set[tuple[str, str, str]] = set()
    para_item_counts: dict[str, int] = Counter()
    for cp in art.child_paths:
        if len(cp) == 2:
            para_item_counts[str(cp[0])] += 1
    total_child_items = len(art.child_paths)

    for pno, norm in art.all_norms():
        for fname, cap in LEGACY_NORM_FIELD_CAPS.items():
            val = getattr(norm, fname)
            if len(val) >= cap:
                sig = (pno, fname, f"char_cap_{cap}")
                if sig not in seen:
                    seen.add(sig)
                    warnings.append(
                        {
                            "article": art.article_key,
                            "paragraph": pno,
                            "field": fname,
                            "kind": f"legacy_char_cap_{cap}",
                            "length": len(val),
                            "tail_preview": val[-24:],
                        }
                    )
        for list_field in ("cond", "exc"):
            items: tuple[str, ...] = getattr(norm, list_field)
            for item_s in items:
                if len(item_s) >= LEGACY_LIST_ITEM_CHAR_CAP:
                    sig = (pno, list_field, f"item_char_cap_{LEGACY_LIST_ITEM_CHAR_CAP}")
                    if sig not in seen:
                        seen.add(sig)
                        warnings.append(
                            {
                                "article": art.article_key,
                                "paragraph": pno,
                                "field": list_field,
                                "kind": f"legacy_item_char_cap_{LEGACY_LIST_ITEM_CHAR_CAP}",
                                "length": len(item_s),
                                "tail_preview": item_s[-24:],
                            }
                        )
            if len(items) == LEGACY_LIST_LEN_CAP and (
                para_item_counts.get(pno, 0) > LEGACY_LIST_LEN_CAP or total_child_items > LEGACY_LIST_LEN_CAP
            ):
                sig = (pno, list_field, "list_len_cap_6")
                if sig not in seen:
                    seen.add(sig)
                    warnings.append(
                        {
                            "article": art.article_key,
                            "paragraph": pno,
                            "field": list_field,
                            "kind": "legacy_list_len_cap_6",
                            "skeleton_child_paths": max(para_item_counts.get(pno, 0), total_child_items),
                        }
                    )
    return warnings


def _in_article_filter(art: ArticleRecord, start: int | None, end: int | None, single: str | None) -> bool:
    if single is not None:
        norm_s = _normalize_article_token(single)
        return art.article_key == norm_s or (norm_s.isdigit() and art.base_no == int(norm_s))
    if start is not None and end is not None:
        return start <= art.base_no <= end
    return True


def scan_statute(
    statute: StatuteScanInput,
    *,
    existing_leads_for_law: dict[str, list[dict[str, Any]]] | None = None,
    numeric_counts: dict[tuple[str, str], int] | None = None,
    detectors: tuple[str, ...] = DETECTOR_NAMES,
    art_start: int | None = None,
    art_end: int | None = None,
    single_article: str | None = None,
) -> dict[str, Any]:
    """Run all requested deterministic detectors + upstream lead aggregation on one statute."""
    existing_map = existing_leads_for_law or {}
    num_counts = numeric_counts or {}

    raw_detector_findings: list[dict[str, Any]] = []
    for det_name in detectors:
        raw_detector_findings.extend(DETECTOR_FUNCS[det_name](statute))

    # Filter findings & articles to requested range if `--article` or `--articles` was given
    selected_articles = [
        a for a in statute.articles if _in_article_filter(a, art_start, art_end, single_article)
    ]
    selected_keys = {a.article_key for a in selected_articles}
    truncation_by_art: dict[str, list[dict[str, Any]]] = {
        a.article_key: detect_article_truncation_warnings(a) for a in statute.articles
    }

    filtered_findings: list[dict[str, Any]] = []
    findings_by_art: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for fn in raw_detector_findings:
        if not any(ak in selected_keys for ak in fn["articles"]):
            continue
        # Enrich with doctrinal boundary metadata (`AGENTS.md` Art. 1.2), discretionary markers & truncation guard
        primary_art = statute.by_key.get(fn["articles"][0])
        disc_hits = sorted(set(DISCRETION_RE.findall(fn.get("quote", ""))))
        sunset_hits = sorted(set(SUNSET_RE.findall(fn.get("quote", ""))))
        art_truncs = [w for ak in fn["articles"] for w in truncation_by_art.get(ak, ())]
        has_unverified_trunc = bool(art_truncs) and not (primary_art and primary_art.corpus_text)
        enriched = {
            **fn,
            "verification_status": "machine_screened_unproved_lead",
            "hypothesis_label_zh": HYPOTHESIS_LABELS_ZH.get(fn["hypothesis_taxonomy"], ""),
            "open_texture_tags": list(primary_art.open_texture) if primary_art else [],
            "discretionary_markers": disc_hits,
            "sunset_markers": sunset_hits,
            "has_truncation_warning": has_unverified_trunc,
        }
        filtered_findings.append(enriched)
        for ak in fn["articles"]:
            if ak in selected_keys:
                findings_by_art[ak].append(enriched)

    article_reports: list[dict[str, Any]] = []
    existing_proved_count = 0
    existing_unproved_count = 0
    trunc_warning_total = 0
    trunc_article_count = 0
    for art in selected_articles:
        ex_leads = list(existing_map.get(art.article_key, ()))
        det_leads = findings_by_art.get(art.article_key, [])
        t_warns = truncation_by_art.get(art.article_key, [])
        if t_warns:
            trunc_warning_total += len(t_warns)
            trunc_article_count += 1
        for ld in ex_leads:
            if ld.get("has_lean_proof") or ld.get("proof_status") in ("confirmed", "proved_candidate"):
                existing_proved_count += 1
            else:
                existing_unproved_count += 1
        norm_total = sum(len(ns) for ns in art.norms_by_para.values())
        article_reports.append(
            {
                "article": art.article_key,
                "status": "deleted" if art.article_key in statute.deleted_keys else art.status,
                "paragraph_count": len(art.paragraphs),
                "compiled_norm_count": norm_total,
                "numeric_catalog_rules": num_counts.get((statute.law_id, art.article_key), 0),
                "open_texture_tags": art.open_texture,
                "truncation_warnings": t_warns,
                "existing_leads": ex_leads,
                "scanner_findings": det_leads,
            }
        )

    by_detector = Counter(fn["detector"] for fn in filtered_findings)
    by_hypothesis = Counter(fn["hypothesis_taxonomy"] for fn in filtered_findings)

    return {
        "law_id": statute.law_id,
        "title_zh": statute.title_zh,
        "short_title": statute.short_title,
        "department": statute.department_zh,
        "department_en": statute.department_en,
        "effective_date": statute.effective_date,
        "module_s": statute.module_s,
        "articles_scanned": len(selected_articles),
        "deleted_articles": sorted(statute.deleted_keys & selected_keys),
        "compiled_norms_scanned": sum(r["compiled_norm_count"] for r in article_reports),
        "truncation_warnings_count": trunc_warning_total,
        "truncated_articles_count": trunc_article_count,
        "existing_leads_summary": {
            "proved_or_confirmed": existing_proved_count,
            "unproved": existing_unproved_count,
            "total": existing_proved_count + existing_unproved_count,
        },
        "scanner_findings_count": len(filtered_findings),
        "by_detector": {d: by_detector.get(d, 0) for d in detectors if by_detector.get(d, 0) > 0},
        "by_hypothesis": dict(sorted(by_hypothesis.items())),
        "is_article_filtered": bool(art_start is not None or art_end is not None or single_article is not None),
        "detectors_run": list(detectors),
        "scanner_findings": filtered_findings,
        "articles": article_reports,
    }


def resolve_target_statutes(
    statutes_by_id: dict[str, dict[str, Any]],
    *,
    law_id: str | None = None,
    department: str | None = None,
    scan_all: bool = False,
) -> list[dict[str, Any]]:
    if law_id:
        if law_id not in statutes_by_id:
            raise ValueError(f"Unknown national law_id: {law_id!r}")
        return [statutes_by_id[law_id]]
    if department:
        dept_norm = department.strip().lower()
        matched = [
            m
            for _, m in sorted(statutes_by_id.items())
            if m["department_en"].lower() == dept_norm or m["department"] == department.strip()
        ]
        if not matched:
            valid = sorted({m["department_en"] for m in statutes_by_id.values()})
            raise ValueError(f"Unknown department {department!r}; expected one of {valid}")
        return matched
    if scan_all:
        return [m for _, m in sorted(statutes_by_id.items())]
    raise ValueError("Specify one of --law <cn_XX_YYY>, --department <DeptEn>, or --all")


def scan_repository(
    root: Path = ROOT,
    *,
    law_id: str | None = None,
    department: str | None = None,
    scan_all: bool = False,
    detectors: tuple[str, ...] = DETECTOR_NAMES,
    art_start: int | None = None,
    art_end: int | None = None,
    single_article: str | None = None,
) -> dict[str, Any]:
    t0 = time.perf_counter()
    statutes_by_id = _statutes(root)
    targets = resolve_target_statutes(statutes_by_id, law_id=law_id, department=department, scan_all=scan_all)
    existing_index = load_existing_leads_index(root, statutes_by_id)
    numeric_counts = load_numeric_catalog_counts(root)
    corpus_lookup = _build_corpus_lookup(root)

    statute_results: list[dict[str, Any]] = []
    tot_detector = Counter()
    tot_hypothesis = Counter()
    tot_articles = 0
    tot_norms = 0
    tot_ex_proved = 0
    tot_ex_unproved = 0
    tot_findings = 0
    tot_trunc_warnings = 0
    tot_trunc_articles = 0

    for meta in targets:
        st_input = load_statute_scan_input(root, meta, corpus_lookup=corpus_lookup)
        res = scan_statute(
            st_input,
            existing_leads_for_law=existing_index.get(meta["law_id"]),
            numeric_counts=numeric_counts,
            detectors=detectors,
            art_start=art_start,
            art_end=art_end,
            single_article=single_article,
        )
        statute_results.append(res)
        tot_articles += res["articles_scanned"]
        tot_norms += res["compiled_norms_scanned"]
        tot_ex_proved += res["existing_leads_summary"]["proved_or_confirmed"]
        tot_ex_unproved += res["existing_leads_summary"]["unproved"]
        tot_findings += res["scanner_findings_count"]
        tot_trunc_warnings += res["truncation_warnings_count"]
        tot_trunc_articles += res["truncated_articles_count"]
        tot_detector.update(res["by_detector"])
        tot_hypothesis.update(res["by_hypothesis"])

    elapsed = round(time.perf_counter() - t0, 3)
    return {
        "schema_version": SCHEMA_VERSION,
        "doctrinal_notice": (
            "确定性机器初筛线索与形式化证明义务清单（非实锤法律缺陷结论）："
            "一切候选须经 Lean 4 纯内核证明并由人工法学复核区分 legislativeDefect / interpretiveGap / constructiveLeave。"
        ),
        "solver_backend": f"exact_fraction+z3({z3.get_version_string()})" if z3 is not None else "exact_fraction_pure_python",
        "elapsed_seconds": elapsed,
        "summary": {
            "statutes_scanned": len(statute_results),
            "articles_scanned": tot_articles,
            "compiled_norms_scanned": tot_norms,
            "truncation_warnings_total": tot_trunc_warnings,
            "truncated_articles_total": tot_trunc_articles,
            "existing_leads_proved_or_confirmed": tot_ex_proved,
            "existing_leads_unproved": tot_ex_unproved,
            "scanner_findings_total": tot_findings,
            "by_detector": {d: tot_detector.get(d, 0) for d in detectors},
            "by_hypothesis": dict(sorted(tot_hypothesis.items())),
        },
        "statutes": statute_results,
    }


# ---------------------------------------------------------------------------
# Actionable Proof Obligations (`--emit-obligations`) & Shard Template (`--emit-finding-template`)
# ---------------------------------------------------------------------------


def _lean_article_expr(article_key: str) -> str:
    if article_key == "body":
        return "ArticleId.body"
    if "." in article_key:
        base_s, dot_s = article_key.split(".", 1)
        return lean_article_id(ArticleId(int(base_s), 0, dot_s))
    if "_" in article_key:
        base_s, suf_s = article_key.split("_", 1)
        return lean_article_id(ArticleId(int(base_s), int(suf_s)))
    return lean_article_id(int(article_key))


def _suggested_lean_file(statute_report: dict[str, Any]) -> str:
    dept_dir = DEPT_TO_SEMANTICS_DIR.get(statute_report["department_en"], statute_report["department_en"])
    lid_camel = "".join(part.capitalize() for part in statute_report["law_id"].split("_"))
    return f"CnLaw/Semantics/{dept_dir}/{lid_camel}/DeepModel.lean"


def build_proof_obligations(scan_payload: dict[str, Any]) -> dict[str, Any]:
    """Build structured Lean 4 proof obligation checklists honoring `AGENTS.md` Art. 1.2 & Art. 1.3."""
    statute_obligations: list[dict[str, Any]] = []
    for st in scan_payload["statutes"]:
        lean_path = _suggested_lean_file(st)
        art_obs: list[dict[str, Any]] = []
        for art in st["articles"]:
            akey = art["article"]
            if art["status"] == "deleted":
                continue
            art_expr = _lean_article_expr(akey)
            unproved_ex = [ld for ld in art["existing_leads"] if not ld.get("has_lean_proof")]
            proved_ex = [ld for ld in art["existing_leads"] if ld.get("has_lean_proof")]
            det_leads = art["scanner_findings"]

            if unproved_ex or det_leads:
                obligations: list[dict[str, Any]] = []
                for ld in unproved_ex:
                    obligations.append(
                        {
                            "source": f"{ld['channel']}:{ld['id']}",
                            "mode": "no_hiding_counterexample_or_refutation",
                            "hypothesis_taxonomy": "interpretiveGap",
                            "headline": ld.get("headline", ""),
                            "required_theorems": [
                                f"art{akey}_verbatim_rule_counterexample_or_divergence (若确有冲突/空白：严禁私加前置条件掩盖，须用纯内核证成实质反例或 Interpretation.Reading 分歧定理，并登记 data/defect_findings/{st['law_id']}.json proof_links)",
                                f"art{akey}_totality_and_monotonicity_refutation (若精读全法及配套司法解释确认无冲突：证成全称单调性/完备互斥定理以严谨证伪初筛线索)",
                            ],
                        }
                    )
                for fn in det_leads:
                    hyp = fn["hypothesis_taxonomy"]
                    det = fn["detector"]
                    fn_paras = [str(p).strip() for p in (fn.get("paragraphs") or ()) if str(p).strip()]
                    thm_loc = (
                        f"art{akey}_p{'_'.join(fn_paras)}"
                        if fn_paras and (art.get("paragraph_count", 0) > 1 or len(fn_paras) > 1 or fn_paras[0] != "1")
                        else f"art{akey}"
                    )
                    if hyp == "interpretiveGap" or det in ("voting_denominator_ambiguity", "deontic_tension"):
                        req = [
                            f"{thm_loc}_{det}_readings_diverge : 用 CnLaw/Kernel/Interpretation.lean 并列建立候选合法解释分支（Reading），在纯内核证明见证场景（{fn['counterexample_zh']}）下结论严格分歧；若存在 n >= 3 种解释，须证齐全部 C(n,2) 对 Interpretation.DisagreeOn 定理",
                            f"{thm_loc}_reading_well_formed : 绑定 @[legal_model] + LawIdentity.registered \"{st['law_id']}\" + {art_expr}（缺失事实输入须保留 Option.none，不得静默坍缩为 false；自然月/年期间须用 CnLaw.Kernel.TimePeriod）",
                        ]
                    else:
                        req = [
                            f"{thm_loc}_{det}_witness : 按法定原文忠实建立可执行规则（反隐藏冲突铁律：严禁收窄输入域或弱化结论），证成具体见证反例（{fn['counterexample_zh']}）",
                            f"{thm_loc}_{det}_patched_monotone_or_partition : （可选修法对照）证成候选修法补丁在全定义域消除倒挂/真空/悬空引用",
                        ]
                    obligations.append(
                        {
                            "source": f"defect_scanner:{fn['detector']}:{fn['id']}",
                            "mode": "no_hiding_rule_obligation",
                            "hypothesis_taxonomy": hyp,
                            "hypothesis_label_zh": fn["hypothesis_label_zh"],
                            "headline": fn["title_zh"],
                            "witness": fn["witness"],
                            "required_theorems": req,
                        }
                    )
                art_obs.append(
                    {
                        "article": akey,
                        "article_id_lean": art_expr,
                        "track": "suspected_anomaly_no_hiding_track",
                        "truncation_warnings": art.get("truncation_warnings", []),
                        "already_proved_leads": [f"{p['channel']}:{p['id']}" for p in proved_ex],
                        "obligations": obligations,
                        "mutation_gate_cmd": f"python scripts/semantic_mutation_check.py --file {lean_path} --check-downstream",
                    }
                )
            elif art["compiled_norm_count"] > 0:
                art_obs.append(
                    {
                        "article": akey,
                        "article_id_lean": art_expr,
                        "track": "clean_positive_formalization_track",
                        "truncation_warnings": art.get("truncation_warnings", []),
                        "already_proved_leads": [f"{p['channel']}:{p['id']}" for p in proved_ex],
                        "obligations": [
                            {
                                "source": f"CnLawNational.N:{st['law_id']}#art{akey}",
                                "mode": "positive_deep_semantics",
                                "hypothesis_taxonomy": "constructiveLeave" if art["open_texture_tags"] else "clean",
                                "headline": f"第{akey}条正面可执行规则与完备边界全称定理（共 {art['compiled_norm_count']} 条编译规范）",
                                "required_theorems": [
                                    f"art{akey}_partition_total_and_disjoint : 证成各分支覆盖法定输入域且两两互斥（含临界点 0、1 分、门槛值及门槛 ±1；自然月/年须用 CnLaw.Kernel.TimePeriod）",
                                    f"art{akey}_monotone_or_fail_closed_none : 证成数值/期限单调性及 Option.none 缺失事实防御分支的非空真全称定理（严禁将 none 坍缩为 false 或仅用单点算例充数）",
                                ],
                            }
                        ],
                        "mutation_gate_cmd": f"python scripts/semantic_mutation_check.py --file {lean_path} --check-downstream",
                    }
                )

        statute_obligations.append(
            {
                "law_id": st["law_id"],
                "title_zh": st["title_zh"],
                "short_title": st["short_title"],
                "suggested_lean_file": lean_path,
                "suggested_defect_shard": f"data/defect_findings/{st['law_id']}.json",
                "suggested_coverage_shard": f"data/semantic_coverage/{st['law_id']}.json",
                "articles": art_obs,
            }
        )

    return {
        "schema_version": "cnlaw.proof_obligations.v1",
        "doctrinal_notice": scan_payload["doctrinal_notice"],
        "statutes": statute_obligations,
    }


def render_obligations_markdown(ob_payload: dict[str, Any], root: Path = ROOT) -> str:
    lines: list[str] = [
        "# 条文级形式化证明义务清单（确定性机器初筛线索 · 严守反隐藏冲突铁律）",
        "",
        f"> **证据分层声明（`AGENTS.md` 第一条第 2 款）**：{ob_payload['doctrinal_notice']}",
        "",
    ]
    kernel_helper = (
        "CnLaw/Kernel/LegalModel/Builders.lean"
        if (root / "CnLaw/Kernel/LegalModel/Builders.lean").is_file()
        else "CnLaw/Kernel/LegalModel.lean"
    )
    corpus_hint = (
        "通过 `onboard_national_source.py` 核对完整官方原文"
        if (root / "scripts/onboard_national_source.py").is_file()
        else "在 `corpus/` 下接入并核对 SHA-256 校验的完整官方原文"
    )
    for st in ob_payload["statutes"]:
        lines.append(f"## 《{st['short_title']}》（`{st['law_id']}`）")
        lines.append(f"- 建议语义模块：`{st['suggested_lean_file']}`（复用 `{kernel_helper}`）")
        lines.append(f"- 零冲突缺陷分片：`{st['suggested_defect_shard']}` · 覆盖率分片：`{st['suggested_coverage_shard']}`")
        lines.append("")
        anomaly_arts = [a for a in st["articles"] if a["track"] == "suspected_anomaly_no_hiding_track"]
        clean_arts = [a for a in st["articles"] if a["track"] == "clean_positive_formalization_track"]
        if anomaly_arts:
            lines.append(f"### 一、命中待核查线索条文（共 {len(anomaly_arts)} 条，须执行反隐藏冲突铁律）")
            lines.append("")
            for a in anomaly_arts:
                lines.append(f"#### 第 {a['article']} 条（`{a['article_id_lean']}`）")
                if a.get("truncation_warnings"):
                    lines.append(
                        f"- **原文截断预警**：`CnLawNational/N` 在本条命中 {len(a['truncation_warnings'])} 处历史长度/项数上限，"
                        f"建模或证成反例前须先{corpus_hint}！"
                    )
                for ob in a["obligations"]:
                    hyp_note = ob.get("hypothesis_label_zh") or HYPOTHESIS_LABELS_ZH.get(ob["hypothesis_taxonomy"], "")
                    lines.append(f"- **线索来源** `{ob['source']}`（初筛假说：`{ob['hypothesis_taxonomy']}` — {hyp_note}）：{ob['headline']}")
                    for thm in ob["required_theorems"]:
                        lines.append(f"  - [ ] `{thm}`")
                lines.append(f"- **算子与边界变异门禁**：`{a['mutation_gate_cmd']}`")
                lines.append("")
        if clean_arts:
            lines.append(f"### 二、常规正面深度建模条文（共 {len(clean_arts)} 条，须通过变异测试门禁）")
            lines.append("")
            preview = clean_arts[:12]
            for a in preview:
                ob0 = a["obligations"][0]
                lines.append(f"- **第 {a['article']} 条**（`{a['article_id_lean']}`）：{ob0['headline']}")
                for thm in ob0["required_theorems"]:
                    lines.append(f"  - [ ] `{thm}`")
            if len(clean_arts) > len(preview):
                lines.append(f"- ……其余 {len(clean_arts) - len(preview)} 条同按完备互斥 + 单调/防御性非空真全称定理建模（加 `--json` 查看完整逐条清单）。")
            lines.append(f"- **算子与边界变异门禁**：`python scripts/semantic_mutation_check.py --file {st['suggested_lean_file']} --check-downstream`")
            lines.append("")
    return "\n".join(lines).rstrip() + "\n"


_SHARD_FINDING_ID_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{2,63}$")


def _format_para_slug(paragraphs: list[str] | tuple[str, ...] | None) -> str:
    if not paragraphs:
        return ""
    cleaned = [str(p).strip() for p in paragraphs if str(p).strip()]
    return ("p" + "_".join(cleaned)) if cleaned else ""


def _slugify_finding_id(
    law_id: str,
    article_key: str,
    tag: str,
    uid: str,
    *,
    paragraphs: list[str] | tuple[str, ...] | None = None,
    hash_len: int = 6,
    collision_suffix: str = "",
) -> str:
    para_part = _format_para_slug(paragraphs)
    loc_part = f"art{article_key}-{para_part}" if para_part else f"art{article_key}"
    tail_raw = f"{uid[:hash_len]}-{collision_suffix}" if collision_suffix else uid[:hash_len]
    tail = re.sub(r"[^a-z0-9_-]+", "-", tail_raw.lower()).strip("-")
    head = re.sub(r"[^a-z0-9_-]+", "-", f"{law_id}-{loc_part}-{tag}".lower()).strip("-")
    raw = f"{head}-{tail}" if tail else head
    if len(raw) > 64:
        budget = max(3, 64 - len(tail) - 1)
        raw = f"{head[:budget].rstrip('_-')}-{tail}"[:64]
    cleaned = raw.strip("-")
    if not _SHARD_FINDING_ID_RE.fullmatch(cleaned):
        raise ValueError(f"Generated invalid shard finding id {cleaned!r}")
    return cleaned


def _legacy_slugify_finding_id(law_id: str, article_key: str, tag: str, uid: str) -> str:
    """Pre-paragraph shard slug formula (`{law_id}-art{article_key}-{tag}-{uid[:6]}`) for migration mapping."""
    return _slugify_finding_id(law_id, article_key, tag, uid, paragraphs=None, hash_len=6)


def _finding_origin_signature(law_id: str, fn: dict[str, Any]) -> tuple[Any, ...]:
    """Canonical origin signature used to distinguish genuine duplicate hits from short-ID collisions."""
    arts = tuple(str(a) for a in (fn.get("articles") or ()))
    paras = tuple(str(p) for p in (fn.get("paragraphs") or ()))
    explicit_origin = fn.get("origin_key")
    if isinstance(explicit_origin, str) and explicit_origin:
        return ("origin_key", law_id, arts, paras, str(fn.get("detector") or ""), explicit_origin)
    witness_json = json.dumps(fn.get("witness"), ensure_ascii=False, sort_keys=True)
    return (
        "structural",
        law_id,
        arts,
        paras,
        str(fn.get("detector") or ""),
        str(fn.get("subkind") or ""),
        witness_json,
        str(fn.get("quote") or ""),
    )


def _allocate_shard_finding_id(
    law_id: str,
    article_key: str,
    tag: str,
    uid: str,
    *,
    paragraphs: list[str] | tuple[str, ...] | None,
    origin_sig: tuple[Any, ...],
    seen_fids: dict[str, tuple[Any, ...]],
) -> str | None:
    """Allocate a unique shard finding ID for `origin_sig`.

    Returns `None` iff `origin_sig` is already present (same-origin duplicate deduplicates to 1).
    Never silently drops a distinct `origin_sig` when a short hash prefix collides: expands the
    digest prefix or appends a deterministic origin-digest disambiguator, raising `ValueError`
    if no valid unique ID can be formed.
    """
    candidates: list[str] = []
    for hlen in (6, 8, 10, 12, 16):
        candidates.append(
            _slugify_finding_id(law_id, article_key, tag, uid, paragraphs=paragraphs, hash_len=hlen)
        )
        if hlen >= len(uid):
            break
    origin_digest = hashlib.sha1(repr(origin_sig).encode("utf-8")).hexdigest()
    for sfx_len in (6, 8, 12):
        candidates.append(
            _slugify_finding_id(
                law_id,
                article_key,
                tag,
                uid,
                paragraphs=paragraphs,
                hash_len=6,
                collision_suffix=f"c{origin_digest[:sfx_len]}",
            )
        )
    for counter in range(2, 64):
        candidates.append(
            _slugify_finding_id(
                law_id,
                article_key,
                tag,
                uid,
                paragraphs=paragraphs,
                hash_len=6,
                collision_suffix=f"c{counter}",
            )
        )

    for cand in dict.fromkeys(candidates):
        existing_origin = seen_fids.get(cand)
        if existing_origin is None:
            seen_fids[cand] = origin_sig
            return cand
        if existing_origin == origin_sig:
            return None
    raise ValueError(
        f"Irreconcilable shard finding ID collision for {law_id} art {article_key} ({tag}, uid={uid!r})"
    )


def _article_json_value(article_key: str) -> int | str:
    return int(article_key) if article_key.isdigit() else article_key


def _compute_legacy_shard_fid(law_id: str, fn: dict[str, Any]) -> str:
    akey0 = str(fn["articles"][0])
    tag = str(fn["detector"]).split("_")[0]
    legacy_seed = fn.get("legacy_origin_key")
    legacy_uid = _deterministic_id(legacy_seed) if isinstance(legacy_seed, str) and legacy_seed else str(fn["id"])
    return _legacy_slugify_finding_id(law_id, akey0, tag, legacy_uid)


def build_finding_shard_template(
    root: Path,
    scan_payload: dict[str, Any],
) -> dict[str, Any]:
    """Emit a ready-to-fill JSON shard matching `data/defect_findings/<law_id>.json` (`cnlaw.defect_findings_shard.v1`)."""
    findings_out: list[dict[str, Any]] = []
    proof_links_out: list[dict[str, Any]] = []
    seen_fids: dict[str, tuple[Any, ...]] = {}
    seen_origins: set[tuple[Any, ...]] = set()
    seen_links: set[tuple[str, str]] = set()

    linkable_channels = {
        "national_semantic_300",
        "national_z3_300",
        "national_static_300",
        "admin_regs_z3",
        "ji_static_audit",
    }

    statutes_by_id = _statutes(root)
    corpus_lookup = _build_corpus_lookup(root)

    for st in scan_payload["statutes"]:
        lean_file = _suggested_lean_file(st)
        st_input = (
            load_statute_scan_input(root, statutes_by_id[st["law_id"]], corpus_lookup=corpus_lookup)
            if st["law_id"] in statutes_by_id
            else None
        )

        for art in st["articles"]:
            akey = art["article"]
            for ld in art["existing_leads"]:
                ch = str(ld.get("channel") or "")
                tid = str(ld.get("id") or "")
                if ch in linkable_channels and tid and not ld.get("has_lean_proof"):
                    if (ch, tid) not in seen_links:
                        seen_links.add((ch, tid))
                        entry: dict[str, Any] = {
                            "target_channel": ch,
                            "target_id": tid,
                            "lean_file": lean_file,
                            "lean_theorems": [f"TODO_art{akey}_counterexample_theorem"],
                        }
                        if ld.get("counterexample"):
                            entry["counterexample_zh"] = str(ld["counterexample"])
                        proof_links_out.append(entry)

        for fn in st["scanner_findings"]:
            akey0 = str(fn["articles"][0])
            paras = [str(p).strip() for p in (fn.get("paragraphs") or ()) if str(p).strip()]
            origin_sig = _finding_origin_signature(st["law_id"], fn)
            if origin_sig in seen_origins:
                continue
            fid = _allocate_shard_finding_id(
                st["law_id"],
                akey0,
                fn["detector"].split("_")[0],
                str(fn["id"]),
                paragraphs=paras,
                origin_sig=origin_sig,
                seen_fids=seen_fids,
            )
            if fid is None:
                continue
            seen_origins.add(origin_sig)

            topic = fn["topic_class"] if fn["topic_class"] in TOPIC_LABELS else DETECTOR_DEFAULT_TOPIC[fn["detector"]]
            quote = fn["quote"]
            if not quote and st_input is not None and akey0 in st_input.by_key:
                quote = _pick_verbatim_quote(
                    st_input.by_key[akey0],
                    para_no=paras[0] if len(paras) == 1 else "",
                )
            para_slug = _format_para_slug(paras)
            thm_loc = f"art{akey0}_{para_slug}" if para_slug else f"art{akey0}"
            finding_entry: dict[str, Any] = {
                "id": fid,
                "law_id": st["law_id"],
                "articles": [_article_json_value(ak) for ak in fn["articles"]],
            }
            if paras:
                finding_entry["paragraphs"] = [_article_json_value(p) for p in paras]
            finding_entry.update(
                {
                    "topic_class": topic,
                    "priority": fn.get("priority", "standard"),
                    "title_zh": fn["title_zh"],
                    "summary_zh": fn["summary_zh"],
                    "counterexample_zh": fn["counterexample_zh"],
                    "quote": quote,
                    "lean_file": lean_file,
                    "lean_theorems": [f"TODO_{thm_loc}_{fn['detector']}_witness"],
                }
            )
            findings_out.append(finding_entry)

        # If a specific clean article was requested with `--emit-finding-template` and had 0 pre-detected findings/links,
        # still emit 1 valid pre-quoted skeleton entry so the contributor doesn't have to copy-paste statutory text manually.
        if not findings_out and not proof_links_out and len(st["articles"]) == 1:
            akey0 = st["articles"][0]["article"]
            art_rec = st_input.by_key.get(akey0) if st_input is not None else None
            quote = _pick_verbatim_quote(art_rec) if art_rec is not None else ""
            findings_out.append(
                {
                    "id": _slugify_finding_id(st["law_id"], akey0, "conflict", _deterministic_id(f"{st['law_id']}:{akey0}")),
                    "law_id": st["law_id"],
                    "articles": [_article_json_value(akey0)],
                    "topic_class": "obligation_or_ambiguity_gap",
                    "priority": "standard",
                    "title_zh": f"《{st['short_title']}》第{akey0}条建模暴露的待复核规范分歧",
                    "summary_zh": "请填写正面形式化建模过程中依反隐藏冲突铁律暴露的边界真空、算术倒挂或多解释口径分歧说明。",
                    "counterexample_zh": "反例情景：请填写经 Lean 4 纯内核定理证成的具体数值或程序见证场景。",
                    "quote": quote,
                    "lean_file": lean_file,
                    "lean_theorems": [f"TODO_art{akey0}_exposed_conflict_witness"],
                }
            )

    return {
        "schema": SHARD_SCHEMA_VERSION,
        "findings": findings_out,
        "proof_links": proof_links_out,
    }


_PARAGRAPH_QUALIFIED_FID_RE = re.compile(r"-art[a-z0-9_]+-p\d+(?:_\d+)*-")
_QUOTE_ELLIPSIS_SPLIT_RE = re.compile(r"(?:……|\.\.\.|…)+")


def _norm_quote_ws(text: str) -> str:
    return re.sub(r"\s+", "", (text or "").strip())


def _split_quote_segments(quote: str) -> list[str]:
    cleaned = (quote or "").strip()
    if not cleaned:
        return []
    segments: list[str] = []
    for part in _QUOTE_ELLIPSIS_SPLIT_RE.split(cleaned):
        for line in part.splitlines():
            seg = _norm_quote_ws(line)
            if seg:
                segments.append(seg)
    return segments


def _normalize_article_key_list(raw_articles: Any) -> list[str]:
    if not isinstance(raw_articles, list):
        return []
    out: list[str] = []
    for item in raw_articles:
        s = str(item).strip()
        if s:
            out.append(s)
    return out


def _verify_legacy_1to1_match(
    old_f: dict[str, Any],
    target_new: dict[str, Any],
    st_report: dict[str, Any],
    st_input: StatuteScanInput | None,
    prior_st_input: StatuteScanInput | None = None,
) -> tuple[bool, str]:
    """Verify whether a legacy pre-paragraph finding has positive provenance evidence matching `target_new`.

    A single surviving hit in `scan_payload` does NOT prove it is the same paragraph as `old_f`
    (for instance, paragraph 1 may have been amended or stopped matching while paragraph 2 still
    shares the same legacy parameter hash, or a short legacy quote fragment once shared by both
    paragraphs may now appear only in paragraph 2 after paragraph 1 was reworded). Automatic
    1-to-1 inheritance (`legacy_ids` + proof transfer) requires:
    1. Known, complete scan scope (unfiltered statute scan with explicit article `paragraph_count`).
    2. Matching `law_id` and `articles` between `old_f` and `target_new`.
    3. Non-empty verbatim `old_f["quote"]` that covers the full current candidate quote
       (`old_joined == new_norm` or `new_norm` contained in a legacy quote segment); a shorter
       fragment is accepted ONLY when `prior_st_input` is explicitly provided and proves the
       fragment also uniquely located `target_new["paragraphs"]` in the prior edition.
    4. Unique paragraph provenance: when `target_new` is paragraph-scoped, either full statute text
       proves `old_f["quote"]` appears in `target_new["paragraphs"]` and in no other active
       paragraph of the article, or the article is known to have exactly 1 paragraph (`paragraph_count == 1`).
    """
    old_law_id = str(old_f.get("law_id") or "").strip()
    new_law_id = str(target_new.get("law_id") or "").strip()
    if not old_law_id or old_law_id != new_law_id:
        return False, "legacy finding law_id is missing or does not match candidate law_id"

    old_arts = _normalize_article_key_list(old_f.get("articles"))
    new_arts = _normalize_article_key_list(target_new.get("articles"))
    if not old_arts or old_arts != new_arts:
        return False, "legacy finding articles are missing or do not match candidate articles"

    if st_report.get("is_article_filtered"):
        return False, "scan payload was filtered to a subset of articles (incomplete scope)"

    akey0 = new_arts[0]
    raw_articles = st_report.get("articles")
    if not isinstance(raw_articles, list):
        return False, "scan payload is missing article scope metadata"
    art_report = next(
        (a for a in raw_articles if isinstance(a, dict) and str(a.get("article")) == akey0),
        None,
    )
    if art_report is None:
        return False, f"scan payload is missing scope metadata for article {akey0}"
    para_count = art_report.get("paragraph_count")
    if not isinstance(para_count, int) or isinstance(para_count, bool) or para_count < 1:
        return False, f"article {akey0} paragraph_count is unknown (original scope unknown)"

    old_quote_raw = old_f.get("quote")
    new_quote_raw = target_new.get("quote")
    if not isinstance(old_quote_raw, str) or not isinstance(new_quote_raw, str):
        return False, "legacy or candidate finding is missing quote text"
    old_segs = _split_quote_segments(old_quote_raw)
    new_norm = _norm_quote_ws(new_quote_raw)
    if not old_segs or not new_norm:
        return False, "legacy or candidate finding quote is empty"

    min_evidence_len = min(6, len(new_norm))
    if sum(len(seg) for seg in old_segs) < min_evidence_len:
        return False, "legacy quote is too short to establish source provenance"

    old_joined = "".join(old_segs)
    covers_full_candidate = old_joined == new_norm or any(new_norm in seg for seg in old_segs)
    is_partial_fragment = (not covers_full_candidate) and all(seg in new_norm for seg in old_segs)
    if not covers_full_candidate and not is_partial_fragment:
        return False, "legacy quote does not match current candidate quote"
    if is_partial_fragment and prior_st_input is None:
        return (
            False,
            "partial legacy quote fragment cannot prove original paragraph provenance without prior-edition statute text",
        )

    def _check_unique_in_article(art_rec: ArticleRecord, target_paras: list[str], label: str) -> tuple[bool, str]:
        active_paras = [pno for pno, pst in art_rec.paragraphs if pst == "inForce"]
        if not active_paras:
            return False, f"article {akey0} has no active paragraphs in {label}"
        para_norms = {pno: _norm_quote_ws(art_rec.paragraph_text(pno)) for pno in active_paras}
        if len(target_paras) == 1:
            tp = target_paras[0]
            matched_paras = [
                pno for pno in active_paras if all(seg in para_norms[pno] for seg in old_segs)
            ]
            if matched_paras != [tp]:
                if tp not in matched_paras:
                    return False, f"legacy quote does not appear in paragraph {tp} of article {akey0} ({label})"
                return (
                    False,
                    f"legacy quote matches multiple active paragraphs ({matched_paras}) in {label} and cannot uniquely locate paragraph {tp}",
                )
        else:
            tp_set = set(target_paras)
            if not tp_set <= set(active_paras):
                return False, f"target paragraphs {target_paras} not all active in article {akey0} ({label})"
            for seg in old_segs:
                seg_hits = [pno for pno in active_paras if seg in para_norms[pno]]
                if not seg_hits or not any(pno in tp_set for pno in seg_hits):
                    return False, f"legacy quote segment does not appear in target paragraphs {target_paras} ({label})"
            non_target_full = [
                pno
                for pno in active_paras
                if pno not in tp_set and all(seg in para_norms[pno] for seg in old_segs)
            ]
            if non_target_full:
                return (
                    False,
                    f"legacy quote also matches non-target paragraph(s) {non_target_full} ({label})",
                )
        return True, ""

    target_paras = [str(p).strip() for p in (target_new.get("paragraphs") or ()) if str(p).strip()]
    if prior_st_input is not None:
        prior_art_rec = prior_st_input.by_key.get(akey0)
        if prior_art_rec is None:
            return False, f"article {akey0} missing from prior-edition statute text"
        if target_paras:
            ok_prior, reason_prior = _check_unique_in_article(prior_art_rec, target_paras, "prior edition")
            if not ok_prior:
                return False, reason_prior

    if target_paras:
        art_rec = st_input.by_key.get(akey0) if st_input is not None else None
        if art_rec is not None:
            ok_cur, reason_cur = _check_unique_in_article(art_rec, target_paras, "current edition")
            if not ok_cur:
                return False, reason_cur
        else:
            if para_count != 1 or target_paras != ["1"]:
                return (
                    False,
                    f"multi-paragraph article {akey0} (paragraph_count={para_count}) lacks full statute text to verify unique paragraph provenance",
                )

    return True, ""


def _migrate_finding_shard_with_report(
    root: Path,
    existing_shard: dict[str, Any],
    scan_payload: dict[str, Any],
    *,
    statute_inputs: dict[str, StatuteScanInput] | None = None,
    prior_statute_inputs: dict[str, StatuteScanInput] | None = None,
) -> tuple[dict[str, Any], list[dict[str, str]]]:
    """Migrate a pre-paragraph `cnlaw.defect_findings_shard.v1` shard onto paragraph-qualified finding IDs.

    Returns `(migrated_shard_doc, manual_review_notes)`.
    """
    if not isinstance(existing_shard, dict):
        raise ValueError("existing_shard must be a JSON object")
    if "schema" in existing_shard and existing_shard["schema"] != SHARD_SCHEMA_VERSION:
        raise ValueError(
            f"Unsupported shard schema {existing_shard['schema']!r}; expected {SHARD_SCHEMA_VERSION!r}"
        )
    raw_existing = existing_shard.get("findings")
    if raw_existing is not None and not isinstance(raw_existing, list):
        raise ValueError("existing_shard['findings'] must be a list")

    fresh = build_finding_shard_template(root, scan_payload)
    fresh_by_id = {f["id"]: dict(f) for f in fresh["findings"]}

    statutes_by_id = _statutes(root)
    corpus_lookup = _build_corpus_lookup(root)
    st_input_map: dict[str, StatuteScanInput | None] = dict(statute_inputs or {})

    # Map legacy paragraph-less shard slug -> ordered list of new paragraph-qualified finding IDs
    legacy_to_new_ids: dict[str, list[str]] = defaultdict(list)
    new_id_to_statute: dict[str, dict[str, Any]] = {}
    seen_map_origins: set[tuple[Any, ...]] = set()
    probe_fids: dict[str, tuple[Any, ...]] = {}
    for st in scan_payload["statutes"]:
        lid = str(st["law_id"])
        if lid not in st_input_map:
            st_input_map[lid] = (
                load_statute_scan_input(root, statutes_by_id[lid], corpus_lookup=corpus_lookup)
                if lid in statutes_by_id
                else None
            )
        for fn in st["scanner_findings"]:
            akey0 = str(fn["articles"][0])
            paras = [str(p).strip() for p in (fn.get("paragraphs") or ()) if str(p).strip()]
            origin_sig = _finding_origin_signature(lid, fn)
            if origin_sig in seen_map_origins:
                continue
            new_fid = _allocate_shard_finding_id(
                lid,
                akey0,
                fn["detector"].split("_")[0],
                str(fn["id"]),
                paragraphs=paras,
                origin_sig=origin_sig,
                seen_fids=probe_fids,
            )
            if new_fid is None:
                continue
            seen_map_origins.add(origin_sig)
            new_id_to_statute[new_fid] = st
            leg_fid = _compute_legacy_shard_fid(lid, fn)
            if new_fid not in legacy_to_new_ids[leg_fid]:
                legacy_to_new_ids[leg_fid].append(new_fid)

    existing_findings = list(raw_existing or [])
    existing_by_id: dict[str, dict[str, Any]] = {}
    for idx, old_f in enumerate(existing_findings):
        if not isinstance(old_f, dict):
            raise ValueError(f"existing_shard findings[{idx}] must be a JSON object")
        raw_oid = old_f.get("id")
        if not isinstance(raw_oid, str) or not raw_oid.strip():
            raise ValueError(f"existing_shard findings[{idx}] is missing a valid string 'id'")
        oid = raw_oid.strip()
        if oid in existing_by_id:
            raise ValueError(f"existing_shard contains duplicate finding id {oid!r}")
        if "paragraphs" in old_f and old_f["paragraphs"] is not None:
            raise ValueError(
                f"Refusing to re-migrate shard: finding {oid!r} already declares 'paragraphs'; "
                "--migrate-shard only accepts legacy pre-paragraph shards"
            )
        if old_f.get("legacy_ids"):
            raise ValueError(
                f"Refusing to re-migrate shard: finding {oid!r} already declares 'legacy_ids'; "
                "--migrate-shard only accepts legacy pre-paragraph shards"
            )
        if old_f.get("split_from_ids"):
            raise ValueError(
                f"Refusing to re-migrate shard: finding {oid!r} already declares 'split_from_ids'; "
                "--migrate-shard only accepts legacy pre-paragraph shards"
            )
        if _PARAGRAPH_QUALIFIED_FID_RE.search(oid):
            raise ValueError(
                f"Refusing to re-migrate shard: finding {oid!r} already uses a paragraph-qualified ID; "
                "--migrate-shard only accepts legacy pre-paragraph shards"
            )
        if oid in fresh_by_id and (oid not in legacy_to_new_ids or fresh_by_id[oid].get("paragraphs")):
            raise ValueError(
                f"Refusing to re-migrate shard: finding {oid!r} already matches an active scan finding ID; "
                "refusing to overwrite curated fields"
            )
        existing_by_id[oid] = old_f

    consumed_old_ids: set[str] = set()
    manual_review_notes: list[dict[str, str]] = []
    migrated_findings: list[dict[str, Any]] = []

    for new_fid, new_entry in fresh_by_id.items():
        migrated_findings.append(new_entry)

    for leg_fid, mapped_new_ids in legacy_to_new_ids.items():
        if leg_fid not in existing_by_id:
            continue
        old_f = existing_by_id[leg_fid]
        if len(mapped_new_ids) == 1:
            new_fid = mapped_new_ids[0]
            target_new = fresh_by_id[new_fid]
            st_report = new_id_to_statute[new_fid]
            lid_cur = str(st_report["law_id"])
            st_input = st_input_map.get(lid_cur)
            prior_st_input = (prior_statute_inputs or {}).get(lid_cur)
            verified, reason = _verify_legacy_1to1_match(
                old_f,
                target_new,
                st_report,
                st_input,
                prior_st_input=prior_st_input,
            )
            if not verified:
                if leg_fid == target_new["id"]:
                    raise ValueError(
                        f"Cannot keep legacy finding {leg_fid!r} alongside active finding with identical ID ({reason})"
                    )
                manual_review_notes.append(
                    {
                        "legacy_id": leg_fid,
                        "candidate_id": new_fid,
                        "reason": reason,
                    }
                )
                continue
            consumed_old_ids.add(leg_fid)
            keep_keys = (
                (
                    "title_zh",
                    "summary_zh",
                    "counterexample_zh",
                    "quote",
                    "lean_file",
                    "lean_theorems",
                    "patch_theorems",
                    "summary_en",
                    "target_citation",
                    "official_url",
                )
                if leg_fid == target_new["id"]
                else (
                    "lean_file",
                    "lean_theorems",
                    "patch_theorems",
                    "summary_en",
                    "target_citation",
                    "official_url",
                )
            )
            for keep_key in keep_keys:
                if keep_key in old_f:
                    target_new[keep_key] = old_f[keep_key]
            if leg_fid != target_new["id"]:
                prior_leg = list(old_f.get("legacy_ids") or [])
                target_new["legacy_ids"] = list(dict.fromkeys([*prior_leg, leg_fid]))
        else:
            first_new = fresh_by_id[mapped_new_ids[0]]
            st_report = new_id_to_statute[mapped_new_ids[0]]
            old_law_id = str(old_f.get("law_id") or "").strip()
            new_law_id = str(first_new.get("law_id") or "").strip()
            old_arts = _normalize_article_key_list(old_f.get("articles"))
            new_arts = _normalize_article_key_list(first_new.get("articles"))
            if (
                not old_law_id
                or old_law_id != new_law_id
                or not old_arts
                or old_arts != new_arts
                or st_report.get("is_article_filtered")
            ):
                manual_review_notes.append(
                    {
                        "legacy_id": leg_fid,
                        "candidate_id": ",".join(mapped_new_ids),
                        "reason": "legacy finding scope does not match split candidates or scan payload is filtered",
                    }
                )
                continue
            consumed_old_ids.add(leg_fid)
            for split_new_id in mapped_new_ids:
                target_new = fresh_by_id[split_new_id]
                prior_splits = list(target_new.get("split_from_ids") or [])
                if leg_fid != target_new["id"]:
                    target_new["split_from_ids"] = list(dict.fromkeys([*prior_splits, leg_fid]))

    # Preserve unconsumed legacy findings (hand-authored entries or entries held back for manual review)
    for old_f in existing_findings:
        oid = str(old_f.get("id") or "").strip()
        if oid and oid not in consumed_old_ids:
            migrated_findings.append(dict(old_f))

    merged_links: list[dict[str, Any]] = []
    seen_link_keys: set[tuple[str, str, str]] = set()
    for pl in [*(existing_shard.get("proof_links") or []), *fresh["proof_links"]]:
        if not isinstance(pl, dict):
            continue
        lk = (str(pl.get("target_channel") or ""), str(pl.get("target_id") or ""), str(pl.get("lean_file") or ""))
        if lk in seen_link_keys:
            continue
        seen_link_keys.add(lk)
        merged_links.append(dict(pl))

    return (
        {
            "schema": SHARD_SCHEMA_VERSION,
            "findings": migrated_findings,
            "proof_links": merged_links,
        },
        manual_review_notes,
    )


def migrate_finding_shard(
    root: Path,
    existing_shard: dict[str, Any],
    scan_payload: dict[str, Any],
    *,
    statute_inputs: dict[str, StatuteScanInput] | None = None,
    prior_statute_inputs: dict[str, StatuteScanInput] | None = None,
) -> dict[str, Any]:
    """Migrate a pre-paragraph `cnlaw.defect_findings_shard.v1` shard onto paragraph-qualified finding IDs.

    - Unambiguous 1-to-1 renames preserve curated proof references (`lean_file`, `lean_theorems`,
      `patch_theorems`, etc.) and record `legacy_ids: [old_id]` ONLY when positive quote and
      paragraph provenance verify that `old_f` originates from the sole surviving candidate
      (partial quote fragments require explicit `prior_statute_inputs` confirming prior-edition
      uniqueness).
    - Ambiguous 1-to-N cross-paragraph splits emit all `N` distinct paragraph entries and record
      `split_from_ids: [old_id]` on each split entry so stale review opinions on the collapsed key
      fail closed until re-verified/re-adopted per paragraph.
    - Unverified 1-to-1 candidates (different quote, partial fragment without prior source,
      missing/ambiguous quote, or unknown/filtered scope) are held for manual review: no
      `legacy_ids` and no proof transfer onto the new entry, and the historical legacy finding is
      preserved verbatim.
    - Already-migrated / paragraph-qualified shards are rejected fail-closed to prevent dropping
      curated fields.
    """
    migrated, _ = _migrate_finding_shard_with_report(
        root,
        existing_shard,
        scan_payload,
        statute_inputs=statute_inputs,
        prior_statute_inputs=prior_statute_inputs,
    )
    return migrated


# ---------------------------------------------------------------------------
# Human-Readable Summary Formatting & CLI Entrypoint
# ---------------------------------------------------------------------------


def render_human_report(payload: dict[str, Any]) -> str:
    s = payload["summary"]
    lines: list[str] = [
        f"=== 条文级疑似法律缺陷与边界异常初筛报告（耗时 {payload['elapsed_seconds']:.3f}s · 求解内核：{payload['solver_backend']}）===",
        f"说明：{payload['doctrinal_notice']}",
        (
            f"扫描范围：{s['statutes_scanned']} 部法律 · {s['articles_scanned']} 条 · "
            f"{s['compiled_norms_scanned']} 条编译规范（N 层历史截断预警：{s['truncated_articles_total']} 条 / {s['truncation_warnings_total']} 处） | "
            f"既有线索：{s['existing_leads_unproved']} 项待证 / {s['existing_leads_proved_or_confirmed']} 项已证或已复核 | "
            f"本次检出结构/算术初筛线索：{s['scanner_findings_total']} 项"
        ),
    ]
    det_parts = [f"{k}={v}" for k, v in s["by_detector"].items() if v > 0]
    if det_parts:
        lines.append("按检测器分布：" + "，".join(det_parts))
    hyp_parts = [f"{k}={v}" for k, v in s["by_hypothesis"].items() if v > 0]
    if hyp_parts:
        lines.append("按初筛假说分布：" + "，".join(hyp_parts))

    if len(payload["statutes"]) <= 10:
        for st in payload["statutes"]:
            lines.append("")
            lines.append(
                f"--- 《{st['short_title']}》（{st['law_id']} · {st['department']} · "
                f"{st['articles_scanned']} 条 / {st['compiled_norms_scanned']} 规范）---"
            )
            ex_s = st["existing_leads_summary"]
            lines.append(
                f"  既有审计线索：待证 {ex_s['unproved']} 项，已证/已复核 {ex_s['proved_or_confirmed']} 项；"
                f"本扫描器命中：{st['scanner_findings_count']} 项"
            )
            for fn in st["scanner_findings"][:25]:
                arts_str = ",".join(str(a) for a in fn["articles"])
                lines.append(f"  * [第{arts_str}条 | {fn['detector']} | 假说:{fn['hypothesis_taxonomy']}] {fn['title_zh']}")
                lines.append(f"    {fn['counterexample_zh']}")
            if len(st["scanner_findings"]) > 25:
                lines.append(f"  ... 其余 {len(st['scanner_findings']) - 25} 项请加 --json 或 --articles 分段查看。")
    else:
        ranked = sorted(
            payload["statutes"],
            key=lambda r: (r["existing_leads_summary"]["unproved"] + r["scanner_findings_count"], r["scanner_findings_count"]),
            reverse=True,
        )
        lines.append("")
        lines.append("待证线索与初筛命中靠前的法律（前 15 部）：")
        for st in ranked[:15]:
            ex_u = st["existing_leads_summary"]["unproved"]
            sc_c = st["scanner_findings_count"]
            if ex_u == 0 and sc_c == 0:
                continue
            lines.append(
                f"  - {st['law_id']} 《{st['short_title']}》（{st['department']}）："
                f"既有待证 {ex_u} 项 + 初筛线索 {sc_c} 项"
            )
    return "\n".join(lines) + "\n"


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Deterministic exact-rational/Z3-backed article-level suspected legal defect scanner."
    )
    scope = parser.add_mutually_exclusive_group(required=True)
    scope.add_argument("--law", "--law-id", dest="law_id", help="Single national statute ID (e.g. cn_03_020)")
    scope.add_argument("--department", help="Legal department (e.g. CivilCommercial or 民法商法)")
    scope.add_argument("--all", action="store_true", help="Scan all 300 national statutes")

    parser.add_argument("--article", help="Single article number/key filter (e.g. 64 or 17_1)")
    parser.add_argument("--articles", nargs=2, type=int, metavar=("START", "END"), help="Inclusive base article range")
    parser.add_argument(
        "--detector",
        action="append",
        choices=DETECTOR_NAMES,
        help="Restrict scan to specific detector(s) (may be passed multiple times)",
    )
    parser.add_argument(
        "--emit-obligations",
        action="store_true",
        help="Emit structured Lean 4 proof obligation checklists (No-Hiding Rule + semantic_mutation_check)",
    )
    parser.add_argument(
        "--emit-finding-template",
        action="store_true",
        help="Emit a pre-quoted JSON shard template compatible with data/defect_findings/<law_id>.json",
    )
    parser.add_argument(
        "--migrate-shard",
        type=Path,
        metavar="SHARD_JSON",
        help=(
            "Migrate a legacy pre-paragraph shard JSON onto paragraph-qualified IDs "
            "(requires full-statute all-detector scope; rejects already-migrated shards and holds "
            "unverified 1:1 candidates for manual review without assigning legacy_ids or proofs)"
        ),
    )
    parser.add_argument("--json", action="store_true", help="Output deterministic JSON")
    parser.add_argument("--root", type=Path, default=ROOT, help="Repository root override (for isolated tests)")
    return parser


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):
        reconf = getattr(stream, "reconfigure", None)
        if callable(reconf):
            try:
                reconf(encoding="utf-8")
            except ValueError:
                pass

    parser = build_arg_parser()
    args = parser.parse_args(argv)
    if args.article and args.articles:
        parser.error("--article and --articles are mutually exclusive")
    if args.articles and args.articles[0] > args.articles[1]:
        parser.error("START article must be <= END article")
    if args.emit_obligations and (args.emit_finding_template or args.migrate_shard is not None):
        parser.error("--emit-obligations cannot be combined with --emit-finding-template or --migrate-shard")
    if args.migrate_shard is not None:
        if args.emit_finding_template:
            parser.error("--migrate-shard cannot be combined with --emit-finding-template")
        if args.article or args.articles:
            parser.error("--migrate-shard requires full-statute scan scope (cannot combine with --article or --articles)")
        if args.detector:
            parser.error("--migrate-shard requires all detectors (cannot combine with --detector)")

    detectors = tuple(dict.fromkeys(args.detector)) if args.detector else DETECTOR_NAMES
    art_start, art_end = (args.articles[0], args.articles[1]) if args.articles else (None, None)

    try:
        payload = scan_repository(
            args.root.resolve(),
            law_id=args.law_id,
            department=args.department,
            scan_all=args.all,
            detectors=detectors,
            art_start=art_start,
            art_end=art_end,
            single_article=args.article,
        )
        if args.migrate_shard is not None:
            existing_doc = json.loads(args.migrate_shard.read_text(encoding="utf-8"))
            if not isinstance(existing_doc, dict):
                raise ValueError("--migrate-shard expects a schema v1 JSON object")
            scanned_laws = {str(st["law_id"]) for st in payload["statutes"]}
            referenced_laws = sorted(
                {
                    str(f.get("law_id") or "").strip()
                    for f in (existing_doc.get("findings") or [])
                    if isinstance(f, dict) and str(f.get("law_id") or "").strip()
                }
            )
            missing_laws = [lid for lid in referenced_laws if lid not in scanned_laws]
            if missing_laws:
                raise ValueError(
                    f"--migrate-shard scan scope is missing statute(s) referenced in shard: {missing_laws}; "
                    "pass matching --law, --department, or --all"
                )
            migrated, manual_notes = _migrate_finding_shard_with_report(
                args.root.resolve(), existing_doc, payload
            )
            for note in manual_notes:
                print(
                    f"warning: kept legacy finding {note['legacy_id']} for manual review "
                    f"(candidate {note['candidate_id']}: {note['reason']}); "
                    "no legacy_ids or proof transferred",
                    file=sys.stderr,
                )
            sys.stdout.write(json.dumps(migrated, ensure_ascii=False, indent=2) + "\n")
            return 0
    except (ValueError, FileNotFoundError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    if args.emit_finding_template:
        template = build_finding_shard_template(args.root.resolve(), payload)
        sys.stdout.write(json.dumps(template, ensure_ascii=False, indent=2) + "\n")
        return 0

    if args.emit_obligations:
        ob = build_proof_obligations(payload)
        if args.json:
            sys.stdout.write(json.dumps(ob, ensure_ascii=False, indent=2) + "\n")
        else:
            sys.stdout.write(render_obligations_markdown(ob))
        return 0

    if args.json:
        sys.stdout.write(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
    else:
        sys.stdout.write(render_human_report(payload))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
