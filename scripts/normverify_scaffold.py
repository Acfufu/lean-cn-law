#!/usr/bin/env python3
"""Sub-second offline pre-flight inspector, lexical diagnoser, and deterministic Lean 4 scaffolder for NormVerify.

Accelerates article-level NormVerify authoring by resolving official statutory texts fail-closed
in pure Python (<0.2s, zero `lake` invocation), inspecting `CnLawNational.N` structured records and
upstream extraction ceilings upfront, diagnosing draft Lean files for quotation typos / unmapped
material spans / ambiguous terms, and emitting zero-`sorry` verbatim Lean 4 boilerplate.

Usage:
  python scripts/normverify_scaffold.py inspect  --law-id cn_01_001 --articles 97 98 99
  python scripts/normverify_scaffold.py diagnose --law-id cn_01_001 --articles 97 98 99 --lean-file CnLaw/Semantics/.../DeputiesAndPowers.lean
  python scripts/normverify_scaffold.py scaffold --law-id cn_03_001 --articles 939 940 --namespace CnLaw.Semantics.CivilCommercial.Demo
"""

from __future__ import annotations

import argparse
from collections import Counter
from dataclasses import dataclass, field
import difflib
import hashlib
import json
from pathlib import Path
import re
import sys
import time
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(ROOT / "scripts"))

from build_national_skeleton import lean_str, sec_name_for  # noqa: E402
from corpus_checksums import article_directory_digest, read_verified_corpus  # noqa: E402
from generation.build_norm_verify import (  # noqa: E402
    _subitem_prefixes,
    clause_mapping_coverage,
    full_article_conclusion,
    mapped_text_coverage,
    text_mapping_inventory,
    with_validity_snapshots,
)
from parsers import (  # noqa: E402
    CIVIL_CODE_BOOK_RANGES,
    CIVIL_CODE_PARTS,
    CIVIL_CODE_SUPPLEMENTARY,
    DOTTED,
    ITEM_RE,
    UNNUMBERED_PARSERS,
    Article,
    ArticleId,
    ArticleNumber,
    article_label,
    article_parts,
    child_paths,
    civil_code_target,
    lean_article_id,
    parse_article_label,
    parse_china_law_dir,
    parse_cn_numeral,
    parse_single_markdown,
)
from statute_catalog import instrument_body_digest  # noqa: E402

PUNCT_EXEMPT = frozenset("，。；：、！？（）,.!?;:")

NKIND_TO_RELATION: dict[str, str] = {
    "power": "authority",
    "procedure": "procedure",
    "definition": "composition",
    "duty": "duty",
    "permission": "permission",
    "prohibition": "prohibition",
    "purpose": "purpose",
    "right": "right",
    "exemption": "exemption",
    "other": "other",
    "penalty": "penalty",
    "effect": "effect",
}

RELATION_TO_NKIND: dict[str, str] = {v: k for k, v in NKIND_TO_RELATION.items()}

PREFLIGHT_DISCLAIMER = (
    "PRE-FLIGHT NOTICE: Fast pure-Python lexical/structural pre-flight check (zero `lake` invocation). "
    "Final verification still requires Lean compilation, `scripts/check_semantics_conformance.py` "
    "(`CnLawNormVerify.Conformance`), and `scripts/build_norm_verify.py` (`Discovery` & `Adapter`)."
)

UNPINNED_PREVIEW_BANNER = (
    "[UNPINNED PREVIEW] Resolved from developer-supplied --source-file; "
    "NOT registered complete_text authority in corpus/."
)


class SourceResolutionError(ValueError):
    """Raised when independent official article text cannot be resolved fail-closed."""


@dataclass(frozen=True)
class ResolvedSource:
    law_id: str
    title_zh: str
    edition: str
    effective_date: str
    provenance: str  # "complete_text" | "sources_json" | "corpus_manifest" | "unpinned_preview"
    pinned: bool
    registered_complete_text: bool
    source_label: str
    articles: dict[str, Article]
    notes: tuple[str, ...] = ()


@dataclass(frozen=True)
class SkeletonSection:
    sec_name: str
    sec_id: str
    law_id: str
    base: int
    status: str
    paragraph_labels: tuple[str, ...]
    open_texture: tuple[str, ...]
    source_file: str
    line_no: int
    child_paths: tuple[tuple[int, ...], ...]


@dataclass(frozen=True)
class NationalNormRecord:
    item_name: str
    paragraph_path: str
    read: bool
    record_index: int
    kind: str
    who: str
    what: str
    cond: tuple[str, ...]
    exc: tuple[str, ...]
    when: str
    amt: str
    scope: str
    refs: tuple[Any, ...]
    quote: str
    printed_item_ordinal: int | None = None

    @property
    def effective_item_path(self) -> str | None:
        if self.printed_item_ordinal is not None:
            return f"{self.paragraph_path}.{self.printed_item_ordinal}"
        return None


# ---------------------------------------------------------------------------
# Article spec normalization & printed item helpers
# ---------------------------------------------------------------------------


def canonical_article_key(number: ArticleNumber) -> str:
    if isinstance(number, ArticleId):
        if number.dot:
            return f"{number.base}.{number.dot}"
        return f"{number.base}_{number.suffix}" if number.suffix else str(number.base)
    if number == 0:
        return "body"
    return str(number)


def normalize_article_number(number: ArticleNumber) -> ArticleNumber:
    if isinstance(number, ArticleId) and not number.dot and number.suffix == 0:
        return number.base
    return number


def parse_article_specs(tokens: list[str]) -> list[ArticleNumber]:
    """Parse CLI --articles arguments (`97`, `97-99`, `17_1`, `91.03`, `第九十七条`, `body`)."""
    result: list[ArticleNumber] = []
    seen: set[str] = set()
    for raw in tokens:
        for part in raw.split(","):
            token = part.strip()
            if not token:
                continue
            expanded: list[ArticleNumber]
            if token in {"0", "body"}:
                expanded = [0]
            elif re.fullmatch(r"[1-9][0-9]*", token):
                expanded = [int(token)]
            elif m := re.fullmatch(r"([1-9][0-9]*)-([1-9][0-9]*)", token):
                start, end = int(m.group(1)), int(m.group(2))
                if start > end:
                    raise ValueError(f"Invalid descending article range: {token!r}")
                expanded = list(range(start, end + 1))
            elif m := re.fullmatch(r"([1-9][0-9]*)_([1-9][0-9]*)", token):
                base, suffix = int(m.group(1)), int(m.group(2))
                expanded = [ArticleId(base, suffix) if suffix else base]
            elif re.fullmatch(DOTTED, token):
                base_str, dot_str = token.split(".", 1)
                expanded = [ArticleId(int(base_str), dot=dot_str)]
            elif token.startswith("第"):
                expanded = [normalize_article_number(parse_article_label(token))]
            else:
                raise ValueError(
                    f"Invalid article specification {token!r}; expected integer (e.g. 97), "
                    "range (97-99), inserted (17_1), dotted (91.03), or Chinese label (第九十七条)."
                )
            for item in expanded:
                normed = normalize_article_number(item)
                key = canonical_article_key(normed)
                if key not in seen:
                    seen.add(key)
                    result.append(normed)
    if not result:
        raise ValueError("At least one article must be specified via --articles.")
    return result


def _cn_item_numeral(n: int) -> str | None:
    if not (0 < n < 100):
        return None
    digits = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
    if n < 10:
        return digits[n]
    tens = digits[n // 10]
    ones = digits[n % 10]
    return ("" if n // 10 == 1 else tens) + "十" + ones


_ITEM_MARKERS: tuple[tuple[int, tuple[str, str]], ...] = tuple(
    (n, (f"（{label}）", f"({label})"))
    for n in range(1, 100)
    if (label := _cn_item_numeral(n)) is not None
)


def single_printed_item_ordinal(quote: str) -> int | None:
    """Mirror `NormSemanticsPilot.singlePrintedItem?` from `CnLawNormVerify/Comparison.lean`."""
    matched_n: int | None = None
    matched_marker = ""
    for n, markers in _ITEM_MARKERS:
        for marker in markers:
            if quote.startswith(marker):
                matched_n = n
                matched_marker = marker
                break
        if matched_n is not None:
            break
    if matched_n is None:
        return None
    rest = quote[len(matched_marker) :]
    for _, markers in _ITEM_MARKERS:
        for marker in markers:
            if marker in rest:
                return None
    return matched_n


# ---------------------------------------------------------------------------
# Metadata & Lean Kernel capability checks
# ---------------------------------------------------------------------------


def load_national_catalog(root: Path = ROOT) -> dict[str, dict[str, Any]]:
    index_path = root / "reports/national_300_skeleton_index.json"
    if not index_path.is_file():
        return {}
    data = json.loads(index_path.read_text(encoding="utf-8"))
    return {row["law_id"]: row for row in data.get("statutes", [])}


def load_registered_snapshots(root: Path = ROOT) -> list[dict[str, Any]]:
    reg_path = root / "scripts/norm_verify_registrations.json"
    # Delegate to Lane D's `norm_verify_registrations.load_registrations` when available and `reg_path` exists
    if reg_path.is_file():
        try:
            import inspect as _py_inspect
            import norm_verify_registrations as _nvr  # type: ignore[import-not-found]

            loader = getattr(_nvr, "load_norm_verify_registrations", getattr(_nvr, "load_registrations", None))
            if loader is not None:
                sig = _py_inspect.signature(loader)
                params = list(sig.parameters)
                if len(params) >= 2 and "root" in sig.parameters:
                    raw_nvr = loader(reg_path, root=root)
                elif len(params) >= 1 and root.resolve() == ROOT.resolve():
                    raw_nvr = loader(reg_path)
                elif "root" in sig.parameters:
                    raw_nvr = loader(root=root)
                else:
                    raw_nvr = None
                if isinstance(raw_nvr, dict) and isinstance(raw_nvr.get("sources"), list):
                    try:
                        if root.resolve() == ROOT.resolve():
                            raw_nvr = with_validity_snapshots(raw_nvr)
                    except Exception:
                        pass
                    dedup_nvr: dict[tuple[str, str], dict[str, Any]] = {}
                    for src in raw_nvr["sources"]:
                        ed = src.get("edition", "")
                        if ed and "law" in src:
                            key = (src["law"], ed)
                            if key not in dedup_nvr or (
                                "complete_text" in src and "complete_text" not in dedup_nvr[key]
                            ):
                                dedup_nvr[key] = src
                    return list(dedup_nvr.values())
        except ImportError:
            pass
        except ValueError as exc:
            raise SourceResolutionError(str(exc)) from exc

    catalog = load_national_catalog(root)
    sources: list[dict[str, Any]] = []
    existing_owners: dict[str, str] = {}
    if reg_path.is_file():
        raw = json.loads(reg_path.read_text(encoding="utf-8"))
        try:
            if root == ROOT:
                raw = with_validity_snapshots(raw)
        except Exception:
            pass
        for s in raw.get("sources", []):
            sources.append(s)
            if "law" in s and "owner" in s:
                existing_owners.setdefault(s["law"], s["owner"])

    def _enrich_shard(entry: dict[str, Any], stem: str = "") -> dict[str, Any]:
        law = entry["law"]
        meta = catalog.get(law)
        ed = entry.get("edition", "")
        enriched = dict(entry)
        is_hist_shard = "__" in stem
        if meta is not None:
            s_mod = meta["module"]
            n_mod = s_mod.replace("CnLawNational.S.", "CnLawNational.N.", 1)
            serial_mod = s_mod.rsplit(".", 1)[-1]
            if not is_hist_shard:
                enriched.setdefault("effective", meta["effective_date"])
                enriched.setdefault("sha256", meta["sha256"])
            enriched.setdefault("statute", f"{s_mod}.statute")
            enriched.setdefault("fingerprint", f"{s_mod}.sha256")
            enriched.setdefault("items", f"{n_mod}.items")
            enriched.setdefault(
                "owner",
                existing_owners.get(law) or f"CnLaw.Generated.{meta['department_en']}.{serial_mod}.NormVerify",
            )
        enriched.setdefault(
            "declaration",
            f"NormSemanticsPilot.snapshot_{law}_{ed.replace('-', '_')}"
            if (is_hist_shard and ed)
            else f"NormSemanticsPilot.snapshot_{law}",
        )
        return enriched

    shards_dir = root / "scripts/norm_verify_registrations"
    if shards_dir.is_dir():
        for shard in sorted(shards_dir.rglob("*.json")):
            data = json.loads(shard.read_text(encoding="utf-8"))
            if isinstance(data, dict) and isinstance(data.get("sources"), list):
                for s in data["sources"]:
                    if isinstance(s, dict) and "law" in s:
                        sources.append(_enrich_shard(s, shard.stem))
            elif isinstance(data, dict) and "law" in data:
                sources.append(_enrich_shard(data, shard.stem))
            elif isinstance(data, list):
                for r in data:
                    if isinstance(r, dict) and "law" in r:
                        sources.append(_enrich_shard(r, shard.stem))
    deduped: dict[tuple[str, str], dict[str, Any]] = {}
    for src in sources:
        ed = src.get("edition", "")
        if not ed:
            continue
        key = (src["law"], ed)
        if key not in deduped or ("complete_text" in src and "complete_text" not in deduped[key]):
            deduped[key] = src
    return list(deduped.values())


def supported_enumeration_relations(root: Path = ROOT) -> frozenset[str]:
    """Inspect `CnLaw/Kernel/LegalModel.lean` dynamically for `EnumerationRelation` constructors."""
    lm_path = root / "CnLaw/Kernel/LegalModel.lean"
    if lm_path.is_file():
        text = lm_path.read_text(encoding="utf-8")
        m = re.search(
            r"inductive\s+EnumerationRelation\s+where(.*?)(?:\n\s*deriving|\n\n)",
            text,
            flags=re.DOTALL,
        )
        if m:
            ctors = frozenset(re.findall(r"\|\s*([A-Za-z_][A-Za-z0-9_]*)", m.group(1)))
            if ctors:
                return ctors
    return frozenset(
        {
            "authority",
            "procedure",
            "composition",
            "duty",
            "permission",
            "prohibition",
            "purpose",
            "right",
            "exemption",
            "other",
        }
    )


# ---------------------------------------------------------------------------
# Fast pure-Python parser for `CnLawNational/S/` and `CnLawNational/N/`
# ---------------------------------------------------------------------------


def _decode_lean_string(raw_body: str) -> str:
    out: list[str] = []
    i = 0
    n = len(raw_body)
    while i < n:
        ch = raw_body[i]
        if ch != "\\":
            out.append(ch)
            i += 1
            continue
        i += 1
        if i >= n:
            out.append("\\")
            break
        esc = raw_body[i]
        if esc == "n":
            out.append("\n")
            i += 1
        elif esc == "r":
            out.append("\r")
            i += 1
        elif esc == "t":
            out.append("\t")
            i += 1
        elif esc in ('"', "\\", "'"):
            out.append(esc)
            i += 1
        elif esc == "x" and i + 2 < n:
            out.append(chr(int(raw_body[i + 1 : i + 3], 16)))
            i += 3
        elif esc == "u" and i + 4 < n:
            out.append(chr(int(raw_body[i + 1 : i + 5], 16)))
            i += 5
        else:
            out.append(esc)
            i += 1
    return "".join(out)


class _LeanValueParser:
    """Tiny recursive-descent parser for generated Lean 4 tuple/list/string/atom expressions."""

    def __init__(self, text: str) -> None:
        self.text = text
        self.pos = 0
        self.n = len(text)

    def skip_ws(self) -> None:
        while self.pos < self.n and self.text[self.pos].isspace():
            self.pos += 1

    def parse_value(self) -> Any:
        self.skip_ws()
        if self.pos >= self.n:
            raise ValueError("Unexpected end of Lean literal expression")
        ch = self.text[self.pos]
        if ch == "⟨":
            return self._parse_seq("⟨", "⟩", kind="tuple")
        if ch == "[":
            return self._parse_seq("[", "]", kind="list")
        if ch == "(":
            return self._parse_parens()
        if ch == '"':
            return self._parse_string()
        return self._parse_atom_or_app()

    def _parse_string(self) -> str:
        assert self.text[self.pos] == '"'
        self.pos += 1
        start = self.pos
        buf: list[str] = []
        while self.pos < self.n:
            ch = self.text[self.pos]
            if ch == "\\":
                if self.pos + 1 < self.n:
                    buf.append(self.text[self.pos : self.pos + 2])
                    self.pos += 2
                    continue
            if ch == '"':
                raw = "".join(buf) if buf else self.text[start : self.pos]
                if buf:
                    # Reconstruct exact slice from start to self.pos for clean decoding
                    raw = self.text[start : self.pos]
                self.pos += 1
                return _decode_lean_string(raw)
            self.pos += 1
        raise ValueError("Unterminated Lean string literal")

    def _parse_seq(self, open_ch: str, close_ch: str, *, kind: str) -> Any:
        self.pos += 1
        items: list[Any] = []
        while True:
            self.skip_ws()
            if self.pos >= self.n:
                raise ValueError(f"Unterminated {open_ch}...{close_ch}")
            if self.text[self.pos] == close_ch:
                self.pos += 1
                return tuple(items) if kind == "tuple" else items
            items.append(self.parse_value())
            self.skip_ws()
            if self.pos < self.n and self.text[self.pos] == ",":
                self.pos += 1

    def _parse_parens(self) -> Any:
        self.pos += 1
        items: list[Any] = []
        is_pair = False
        while True:
            self.skip_ws()
            if self.pos >= self.n:
                raise ValueError("Unterminated (...)")
            if self.text[self.pos] == ")":
                self.pos += 1
                if is_pair:
                    return tuple(items)
                return items[0] if len(items) == 1 else ("app", *items)
            items.append(self.parse_value())
            self.skip_ws()
            if self.pos < self.n and self.text[self.pos] == ",":
                is_pair = True
                self.pos += 1

    def _parse_atom_or_app(self) -> Any:
        tokens: list[Any] = []
        while self.pos < self.n:
            self.skip_ws()
            if self.pos >= self.n or self.text[self.pos] in ",⟩])":
                break
            ch = self.text[self.pos]
            if ch in '⟨[("':
                tokens.append(self.parse_value())
                continue
            start = self.pos
            while self.pos < self.n and not self.text[self.pos].isspace() and self.text[self.pos] not in ',⟩])⟨[("':
                self.pos += 1
            tok = self.text[start : self.pos]
            if tok == "true":
                tokens.append(True)
            elif tok == "false":
                tokens.append(False)
            elif tok == "none":
                tokens.append(None)
            elif re.fullmatch(r"-?[0-9]+", tok):
                tokens.append(int(tok))
            else:
                tokens.append(tok)
        if len(tokens) == 1:
            return tokens[0]
        if len(tokens) == 2 and tokens[0] == "some":
            return ("some", tokens[1])
        return ("app", *tokens)


def _module_part_files(root: Path, module_name: str) -> list[Path]:
    rel = Path(*module_name.split("."))
    shards_dir = root / rel
    if shards_dir.is_dir():
        parts = sorted(shards_dir.glob("Part*.lean"))
        if parts:
            return parts
    main_file = (root / rel).with_suffix(".lean")
    return [main_file] if main_file.is_file() else []


def load_skeleton_sections(
    law_id: str,
    articles: list[ArticleNumber] | None = None,
    *,
    root: Path = ROOT,
    catalog: dict[str, dict[str, Any]] | None = None,
) -> dict[str, SkeletonSection]:
    """Parse target `Sec` definitions from `CnLawNational/S/<Dept>/S<NNN>.lean` without invoking Lean."""
    cat = load_national_catalog(root) if catalog is None else catalog
    meta = cat.get(law_id)
    if not meta:
        return {}
    s_mod = meta["module"]
    target_names = {sec_name_for(a): canonical_article_key(a) for a in articles} if articles is not None else None
    result: dict[str, SkeletonSection] = {}
    def_re = re.compile(r"^def\s+(s_[A-Za-z0-9_]+)\s*:\s*Sec\s*:=\s*(⟨.*⟩)\s*$")
    for path in _module_part_files(root, s_mod):
        for line in path.read_text(encoding="utf-8").splitlines():
            if not line.startswith("def s_"):
                continue
            if target_names is not None:
                head = line.split(" ", 3)[1]
                if head not in target_names:
                    continue
            m = def_re.match(line)
            if not m:
                continue
            sname, rhs = m.group(1), m.group(2)
            parsed = _LeanValueParser(rhs).parse_value()
            # ⟨sec_id, law_id, base, status, subs, open_texture, source_file, line_no, suffix, child_paths⟩
            sec_id, lid, base, status, subs, ot, src_file, line_no, suffix_val, cpaths = parsed
            if isinstance(suffix_val, int):
                art_key = "body" if base == 0 else (f"{base}_{suffix_val}" if suffix_val else str(base))
            elif isinstance(suffix_val, tuple) and len(suffix_val) >= 3 and suffix_val[1] == ".dotted":
                art_key = f"{base}.{suffix_val[2]}"
            else:
                art_key = target_names[sname] if target_names and sname in target_names else sname.removeprefix("s_")
            result[art_key] = SkeletonSection(
                sec_name=sname,
                sec_id=str(sec_id),
                law_id=str(lid),
                base=int(base),
                status=str(status).lstrip("."),
                paragraph_labels=tuple(str(pair[0]) for pair in subs),
                open_texture=tuple(str(tag).lstrip(".") for tag in ot),
                source_file=str(src_file),
                line_no=int(line_no),
                child_paths=tuple(tuple(int(x) for x in p) for p in cpaths),
            )
            if target_names is not None and len(result) == len(target_names):
                return result
    return result


def load_national_norms(
    law_id: str,
    articles: list[ArticleNumber] | None = None,
    *,
    root: Path = ROOT,
    catalog: dict[str, dict[str, Any]] | None = None,
) -> dict[str, list[NationalNormRecord]]:
    """Parse `CnLawNational/N/<Dept>/S<NNN>.lean` records for the requested articles in milliseconds."""
    cat = load_national_catalog(root) if catalog is None else catalog
    meta = cat.get(law_id)
    if not meta:
        return {}
    s_mod = meta["module"]
    n_mod = s_mod.replace("CnLawNational.S.", "CnLawNational.N.", 1)
    files = _module_part_files(root, n_mod)
    if not files:
        return {}

    sname_to_key: dict[str, str] | None = None
    prefixes: tuple[str, ...] | None = None
    if articles is not None:
        sname_to_key = {sec_name_for(a): canonical_article_key(a) for a in articles}
        prefixes = tuple(f"{s_mod}.{sname}," for sname in sname_to_key)

    grouped: dict[str, list[NationalNormRecord]] = (
        {canonical_article_key(a): [] for a in articles} if articles is not None else {}
    )
    def_re = re.compile(r"^def\s+(i_[0-9]+)\s*:\s*Item\s*:=\s*(⟨.*⟩)\s*$")
    for path in files:
        for line in path.read_text(encoding="utf-8").splitlines():
            if not line.startswith("def i_"):
                continue
            if prefixes is not None and not any(pref in line for pref in prefixes):
                continue
            m = def_re.match(line)
            if not m:
                continue
            iname, rhs = m.group(1), m.group(2)
            loc_tuple, rules_list, read_flag = _LeanValueParser(rhs).parse_value()
            sec_ref, para_path, _ = loc_tuple
            sname = str(sec_ref).rsplit(".", 1)[-1]
            if sname_to_key is not None:
                if sname not in sname_to_key:
                    continue
                art_key = sname_to_key[sname]
            else:
                raw_comp = sname.removeprefix("s_")
                if raw_comp == "0":
                    art_key = "body"
                elif "_dot_" in raw_comp:
                    b_part, d_part = raw_comp.split("_dot_", 1)
                    art_key = f"{int(b_part)}.{d_part}"
                else:
                    art_key = raw_comp
            bucket = grouped.setdefault(art_key, [])
            if not rules_list:
                bucket.append(
                    NationalNormRecord(
                        item_name=iname,
                        paragraph_path=str(para_path),
                        read=bool(read_flag),
                        record_index=0,
                        kind="empty",
                        who="",
                        what="",
                        cond=(),
                        exc=(),
                        when="",
                        amt="",
                        scope="",
                        refs=(),
                        quote="",
                        printed_item_ordinal=None,
                    )
                )
                continue
            for ridx, rule in enumerate(rules_list):
                kind, who, what, cond, exc, when, amt, scope, refs, quote = rule
                quote_str = str(quote)
                bucket.append(
                    NationalNormRecord(
                        item_name=iname,
                        paragraph_path=str(para_path),
                        read=bool(read_flag),
                        record_index=ridx,
                        kind=str(kind).lstrip("."),
                        who=str(who),
                        what=str(what),
                        cond=tuple(str(x) for x in cond),
                        exc=tuple(str(x) for x in exc),
                        when=str(when),
                        amt=str(amt),
                        scope=str(scope),
                        refs=tuple(refs),
                        quote=quote_str,
                        printed_item_ordinal=single_printed_item_ordinal(quote_str),
                    )
                )
    return grouped


# ---------------------------------------------------------------------------
# Fail-Closed Independent Official Article Text Resolution
# ---------------------------------------------------------------------------


def _articles_dict(parsed: list[Article]) -> dict[str, Article]:
    out: dict[str, Article] = {}
    for art in parsed:
        key = canonical_article_key(normalize_article_number(art.article_no))
        if key in out:
            raise SourceResolutionError(f"Duplicate article key {key!r} in resolved source {art.source_file}")
        out[key] = art
    return out


def _parse_corpus_manifest_entry(root: Path, entry: dict[str, Any]) -> list[Article]:
    """Verify SHA-256 via `read_verified_corpus` and parse into `Article` objects."""
    try:
        verified_bytes = read_verified_corpus(root, entry)
    except ValueError as exc:
        raise SourceResolutionError(str(exc)) from exc
    fmt = entry.get("format", "single_md")
    local_path = root / entry["local_file"]
    if fmt == "per_article_dir":
        return parse_china_law_dir(entry["id"], local_path, rel_root=root)
    if fmt in UNNUMBERED_PARSERS:
        return UNNUMBERED_PARSERS[fmt](entry["id"], local_path, entry["local_file"])
    if fmt in ("single_md", "enumerated_md"):
        raw = verified_bytes[entry["local_file"]]
        return parse_single_markdown(
            entry["id"],
            local_path,
            entry["local_file"],
            source_bytes=raw,
            enumerated=(fmt == "enumerated_md"),
        )
    raise SourceResolutionError(f"Unsupported corpus format {fmt!r} for {entry['id']!r}")


def _extract_consolidated_rows(raw_manifest: Any) -> list[dict[str, Any]]:
    """Normalize `sources.json` / `source.json` across `[row]`, `{'sources': [row]}`, and flat `dict` shapes."""
    if isinstance(raw_manifest, list):
        return [r for r in raw_manifest if isinstance(r, dict)]
    if isinstance(raw_manifest, dict):
        if isinstance(raw_manifest.get("sources"), list):
            return [r for r in raw_manifest["sources"] if isinstance(r, dict)]
        if "law_id" in raw_manifest:
            return [raw_manifest]
    return []


def _verify_consolidated_sources_json_row(
    root: Path,
    manifest_path: Path,
    row: dict[str, Any],
    law_id: str,
    edition: str,
    *,
    expected_mirror_sha256: str | None = None,
) -> list[Article]:
    """Verify a `consolidated_edition` row (`single_md` or `per_article_dir`) fail-closed."""
    root_resolved = root.resolve()
    corpus_root = (root_resolved / "corpus").resolve()
    manifest_resolved = manifest_path.resolve()
    if not manifest_resolved.is_relative_to(corpus_root):
        raise SourceResolutionError(f"Manifest path must reside inside corpus/: {manifest_path}")
    if (row.get("law_id"), row.get("edition"), row.get("kind")) != (law_id, edition, "consolidated_edition"):
        raise SourceResolutionError(
            f"Consolidated source entry does not attest ({law_id!r}, {edition!r}): {manifest_path}"
        )
    fmt = row.get("format") or ("per_article_dir" if isinstance(row.get("files_sha256"), dict) else "single_md")
    if fmt == "per_article_dir":
        file_rel = row.get("file", ".")
        target_dir = (manifest_resolved.parent / file_rel).resolve()
        if (
            not target_dir.is_relative_to(manifest_resolved.parent)
            or not target_dir.is_dir()
            or target_dir.is_symlink()
        ):
            raise SourceResolutionError(f"Invalid per_article_dir consolidated source directory: {target_dir}")
        files_sha = row.get("files_sha256")
        if not isinstance(files_sha, dict) or not files_sha:
            raise SourceResolutionError(f"per_article_dir row missing non-empty files_sha256: {manifest_path}")
        expected_dir_sha = row.get("sha256") or row.get("directory_sha256") or ""
        rel_dir = target_dir.relative_to(root_resolved).as_posix()
        if target_dir != manifest_resolved.parent or "source.json" in files_sha:
            if not expected_dir_sha:
                raise SourceResolutionError(f"per_article_dir row missing sha256 directory digest: {manifest_path}")
            entry = {
                "id": law_id,
                "local_file": rel_dir,
                "format": "per_article_dir",
                "files_sha256": files_sha,
                "sha256": expected_dir_sha,
            }
            try:
                read_verified_corpus(root_resolved, entry)
            except ValueError as exc:
                raise SourceResolutionError(str(exc)) from exc
        else:
            # `source.json` lives inside `target_dir` alongside article Markdown files
            actual_members = {
                p.relative_to(target_dir).as_posix(): p
                for p in sorted(target_dir.rglob("*"))
                if (p.is_file() or p.is_symlink()) and p.resolve() != manifest_resolved
            }
            if set(files_sha.keys()) != set(actual_members.keys()):
                missing = sorted(set(files_sha.keys()) - set(actual_members.keys()))
                extra = sorted(set(actual_members.keys()) - set(files_sha.keys()))
                raise SourceResolutionError(
                    f"Member mismatch in {rel_dir}: missing={missing}, unexpected={extra}"
                )
            for fname, expected_digest in sorted(files_sha.items()):
                fpath = actual_members[fname]
                if fpath.is_symlink() or not fpath.resolve().is_relative_to(target_dir):
                    raise SourceResolutionError(f"Unsafe symlink or path in {rel_dir}: {fname}")
                actual_digest = hashlib.sha256(fpath.read_bytes()).hexdigest()
                if actual_digest != expected_digest:
                    raise SourceResolutionError(
                        f"SHA-256 digest mismatch for {rel_dir}/{fname}: expected {expected_digest}, got {actual_digest}"
                    )
            if expected_dir_sha and article_directory_digest(files_sha) != expected_dir_sha:
                raise SourceResolutionError(
                    f"SHA-256 directory digest mismatch for {rel_dir}: "
                    f"expected {expected_dir_sha}, got {article_directory_digest(files_sha)}"
                )

        body_pairs = [
            (name, digest)
            for name, digest in sorted(files_sha.items())
            if name not in ("README.md", "目录.md", "source.json")
        ]
        body_digest = instrument_body_digest(body_pairs)
        expected_body_sha = row.get("body_sha256") or row.get("mirror_body_sha256")
        if expected_body_sha and body_digest != expected_body_sha:
            raise SourceResolutionError(
                f"Instrument body_sha256 mismatch for {law_id} in {manifest_path}: "
                f"expected {expected_body_sha}, got {body_digest}"
            )
        if expected_mirror_sha256 and body_digest != expected_mirror_sha256:
            raise SourceResolutionError(
                f"Instrument body SHA-256 mismatch for {law_id}: expected {expected_mirror_sha256}, got {body_digest}"
            )
        return parse_china_law_dir(law_id, target_dir, rel_root=root_resolved)

    if "file" not in row:
        raise SourceResolutionError(f"Consolidated source entry missing 'file': {manifest_path}")
    file_path = (manifest_resolved.parent / row["file"]).resolve()
    if not file_path.is_relative_to(manifest_resolved.parent) or not file_path.is_file() or file_path.is_symlink():
        raise SourceResolutionError(f"Invalid consolidated source file: {file_path}")
    raw = file_path.read_bytes()
    actual = hashlib.sha256(raw).hexdigest()
    expected_sha = row.get("body_sha256") or row.get("sha256")
    if not expected_sha or actual != expected_sha:
        raise SourceResolutionError(
            f"SHA-256 digest mismatch for {file_path.relative_to(root_resolved).as_posix()}: "
            f"expected {expected_sha}, got {actual}"
        )
    return parse_single_markdown(
        law_id,
        file_path,
        file_path.relative_to(root_resolved).as_posix(),
        source_bytes=raw,
        enumerated=(fmt == "enumerated_md"),
    )


def _verify_national_sharded_source_json(
    root: Path,
    manifest_path: Path,
    law_id: str,
    edition: str | None,
    expected_mirror_sha256: str | None = None,
) -> tuple[str, str, list[Article]]:
    """Support Wave-2 `corpus/national/<law_id>/source.json` across `{'sources': [row]}`, `[row]`, and flat dict."""
    corpus_root = (root.resolve() / "corpus").resolve()
    manifest_resolved = manifest_path.resolve()
    if not manifest_resolved.is_relative_to(corpus_root) or not manifest_resolved.is_file():
        raise SourceResolutionError(f"Invalid national source manifest: {manifest_path}")
    raw_meta = json.loads(manifest_resolved.read_text(encoding="utf-8"))
    rows = [
        r
        for r in _extract_consolidated_rows(raw_meta)
        if r.get("law_id") == law_id
        and r.get("kind") == "consolidated_edition"
        and (edition is None or r.get("edition") == edition)
    ]
    if len(rows) > 1 and edition is None:
        avail = sorted({str(r.get("edition", "")) for r in rows})
        raise SourceResolutionError(
            f"Multiple consolidated editions in {manifest_path} for {law_id} ({avail}); specify --edition explicitly."
        )
    if len(rows) != 1:
        raise SourceResolutionError(
            f"National source manifest does not uniquely attest ({law_id!r}, edition={edition!r}): {manifest_path}"
        )
    row = rows[0]
    resolved_edition = str(row.get("edition") or "")
    if not resolved_edition:
        raise SourceResolutionError(f"Missing edition in {manifest_path}")
    resolved_effective = str(row.get("effective_date") or row.get("effective") or "")
    articles = _verify_consolidated_sources_json_row(
        root,
        manifest_resolved,
        row,
        law_id,
        resolved_edition,
        expected_mirror_sha256=expected_mirror_sha256,
    )
    return resolved_edition, resolved_effective, articles


def _clean_article_paragraphs(article: Article) -> list[Any]:
    """Match `independently_pinned_units` trailing chapter/section heading cleanup in `build_norm_verify.py`."""
    paragraphs = list(article.paragraphs)
    while (
        paragraphs
        and not paragraphs[-1].items
        and re.fullmatch(
            r"第[〇零一二三四五六七八九十百千]+[章节][ \t\u00a0\u3000]+[^。！？；\n]+",
            paragraphs[-1].text,
        )
    ):
        paragraphs.pop()
    return paragraphs


def extract_article_units(article: Article) -> dict[str, str]:
    """Build exact structural units (`"0"`, `"1"`, `"1.1"`, ...) matching `independently_pinned_units`."""
    if article.reserved:
        return {}
    paragraphs = _clean_article_paragraphs(article)
    if not paragraphs:
        return {}
    units: dict[str, str] = {"0": "\n".join(part for p in paragraphs for part in [p.text, *p.items])}
    for p in paragraphs:
        units[str(p.para_no)] = "\n".join([p.text, *p.items])
        for item in p.items:
            label = ITEM_RE.match(item)
            if label:
                n = parse_cn_numeral(label.group(1) or label.group(2))
                if n is not None:
                    units[f"{p.para_no}.{n}"] = item
    return units


def compute_unit_offsets_and_material(units: dict[str, str]) -> tuple[dict[str, int], set[int]]:
    """Compute exact unit character offsets in `units['0']` and material character positions
    identically to `full_article_conclusion` in `scripts/generation/build_norm_verify.py`."""
    if not units or "0" not in units:
        return {}, set()
    whole = units["0"]
    material = {i for i, c in enumerate(whole) if not c.isspace() and c not in PUNCT_EXEMPT}
    unit_offsets: dict[str, int] = {"0": 0}
    paragraphs = [path for path in units if path != "0" and "." not in path]
    ordered = [str(i) for i in range(1, len(paragraphs) + 1)]
    if set(paragraphs) == set(ordered) and "\n".join(units[p] for p in ordered) == whole:
        offset = 0
        for path in ordered:
            unit = units[path]
            unit_offsets[path] = offset
            items: list[tuple[int | None, int, int]] = []
            cursor = 0
            for line in unit.split("\n"):
                label = ITEM_RE.match(line) if cursor else None
                if label:
                    number = parse_cn_numeral(label.group(1) or label.group(2))
                    items.append((number, cursor, label.end()))
                cursor += len(line) + 1
            counts = Counter(number for number, _, _ in items)
            for index, (number, start, prefix) in enumerate(items):
                end = items[index + 1][1] - 1 if index + 1 < len(items) else len(unit)
                child = f"{path}.{number}"
                if number and counts[number] == 1 and units.get(child) == unit[start:end]:
                    unit_offsets[child] = offset + start
                    material.difference_update(range(offset + start, offset + start + prefix))
                    for a, b in _subitem_prefixes(units[child]):
                        material.difference_update(range(offset + start + a, offset + start + b))
            offset += len(unit) + 1
    return unit_offsets, material


def _verify_against_skeleton_if_current(
    law_id: str,
    articles_map: dict[str, Article],
    requested: list[ArticleNumber],
    *,
    is_current_national: bool,
    root: Path,
    catalog: dict[str, dict[str, Any]],
) -> None:
    """Fail-closed check that resolved current-edition articles match `CnLawNational/S` paragraph & item structure."""
    if not is_current_national or law_id not in catalog:
        return
    skel_map = load_skeleton_sections(law_id, requested, root=root, catalog=catalog)
    for art_no in requested:
        key = canonical_article_key(art_no)
        art = articles_map.get(key)
        sec = skel_map.get(key)
        if art is None or sec is None:
            continue
        cleaned_paras = _clean_article_paragraphs(art)
        para_labels = tuple(str(p.para_no) for p in cleaned_paras)
        if para_labels != sec.paragraph_labels:
            raise SourceResolutionError(
                f"Fail-closed structure mismatch on {law_id} article {key}: "
                f"corpus paragraphs {list(para_labels)} != skeleton {list(sec.paragraph_labels)}"
            )
        cleaned_art = Article(
            law_id=art.law_id,
            article_no=art.article_no,
            header_raw=art.header_raw,
            paragraphs=cleaned_paras,
            open_texture=art.open_texture,
            source_file=art.source_file,
            line_no=art.line_no,
        )
        cpaths = sorted(tuple(p) for p in child_paths(cleaned_art))
        if cpaths != sorted(sec.child_paths):
            raise SourceResolutionError(
                f"Fail-closed item child_paths mismatch on {law_id} article {key}: "
                f"corpus {cpaths} != skeleton {sorted(sec.child_paths)}"
            )


def resolve_official_articles(
    law_id: str,
    requested_articles: list[ArticleNumber],
    *,
    edition: str | None = None,
    source_file: Path | None = None,
    root: Path = ROOT,
) -> ResolvedSource:
    """Resolve independent official article text fail-closed via:
    1. Explicit `--source-file <path>` (clearly labeled as unpinned preview), OR
    2. Registered `complete_text` / `corpus/**/sources.json` consolidated edition / `corpus/national/<law_id>/source.json`, OR
    3. SHA-256-verified complete entries in `corpus/manifest.json` (single-file `.md`, multi-book Civil Code `civil_code_*`, and `per_article_dir`).
    """
    catalog = load_national_catalog(root)
    meta = catalog.get(law_id)
    snapshots = load_registered_snapshots(root)
    law_snapshots = [s for s in snapshots if s["law"] == law_id]

    target_edition = edition
    matched_snapshot: dict[str, Any] | None = None
    if target_edition is not None:
        candidates = [s for s in law_snapshots if s["edition"] == target_edition]
        matched_snapshot = candidates[0] if len(candidates) == 1 else None
    else:
        if meta is not None:
            current_snaps = [
                s
                for s in law_snapshots
                if s.get("sha256") == meta.get("sha256") and s.get("effective") == meta.get("effective_date")
            ]
            if len(current_snaps) == 1:
                matched_snapshot = current_snaps[0]
                target_edition = matched_snapshot["edition"]
        if matched_snapshot is None and len(law_snapshots) == 1:
            matched_snapshot = law_snapshots[0]
            target_edition = matched_snapshot["edition"]

    title_zh = meta["title_zh"] if meta else law_id
    effective_date = (
        matched_snapshot["effective"]
        if matched_snapshot
        else (meta["effective_date"] if meta else "")
    )

    # Mode 0: Explicit developer-passed --source-file (unpinned preview)
    if source_file is not None:
        sf = Path(source_file)
        if not sf.exists():
            raise SourceResolutionError(f"--source-file does not exist: {sf}")
        if sf.is_dir():
            parsed = parse_china_law_dir(law_id, sf)
        else:
            raw = sf.read_bytes()
            parsed = parse_single_markdown(law_id, sf, sf.as_posix(), source_bytes=raw)
        articles_map = _articles_dict(parsed)
        missing = [canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map]
        if missing:
            raise SourceResolutionError(
                f"Requested article(s) {missing} not found in --source-file {sf.as_posix()}"
            )
        return ResolvedSource(
            law_id=law_id,
            title_zh=title_zh,
            edition=target_edition or "UNPINNED-PREVIEW",
            effective_date=effective_date or "UNPINNED-PREVIEW",
            provenance="unpinned_preview",
            pinned=False,
            registered_complete_text=False,
            source_label=sf.as_posix(),
            articles=articles_map,
            notes=(UNPINNED_PREVIEW_BANNER,),
        )

    # Mode 1a: Registered `complete_text` in `norm_verify_registrations.json` (or shards)
    if matched_snapshot and isinstance(matched_snapshot.get("complete_text"), dict):
        ct = matched_snapshot["complete_text"]
        default_manifest = "corpus/manifest.json" if ("corpus_id" in ct or "corpus_ids" in ct) else ""
        manifest_rel = ct.get("manifest") or default_manifest
        if not manifest_rel:
            raise SourceResolutionError(f"Registered complete_text missing 'manifest' for {law_id}")
        manifest_path = root / manifest_rel
        snap_ed = matched_snapshot["edition"]
        parsed_via_nvr: list[Article] | None = None
        try:
            import inspect as _py_inspect
            import norm_verify_registrations as _nvr  # type: ignore[import-not-found]

            if hasattr(_nvr, "complete_source_articles"):
                sig = _py_inspect.signature(_nvr.complete_source_articles)
                if "root" in sig.parameters:
                    parsed_via_nvr = _nvr.complete_source_articles(matched_snapshot, root=root)
                elif root.resolve() == ROOT.resolve():
                    parsed_via_nvr = _nvr.complete_source_articles(matched_snapshot)
        except ImportError:
            parsed_via_nvr = None
        except ValueError as exc:
            raise SourceResolutionError(str(exc)) from exc

        if "file" in ct:
            label = f"{manifest_rel}:{ct['file']}"
            if parsed_via_nvr is not None:
                parsed = parsed_via_nvr
            else:
                if not manifest_path.is_file():
                    raise SourceResolutionError(f"Registered manifest does not exist: {manifest_rel}")
                raw_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
                rows = _extract_consolidated_rows(raw_manifest)
                selected = [r for r in rows if r.get("file") == ct["file"]]
                if len(selected) != 1:
                    raise SourceResolutionError(f"Unique file {ct['file']!r} not found in {manifest_rel}")
                parsed = _verify_consolidated_sources_json_row(root, manifest_path, selected[0], law_id, snap_ed)
        elif "corpus_id" in ct or "corpus_ids" in ct:
            cids = [ct["corpus_id"]] if "corpus_id" in ct else list(ct["corpus_ids"])
            label = f"{manifest_rel}:{','.join(cids)}"
            if parsed_via_nvr is not None:
                parsed = parsed_via_nvr
            else:
                manifest_data = json.loads(manifest_path.read_text(encoding="utf-8"))
                by_id = {e["id"]: e for e in manifest_data.get("corpora", [])}
                parsed = []
                for cid in cids:
                    if cid not in by_id:
                        raise SourceResolutionError(f"Registered corpus_id {cid!r} missing from {manifest_rel}")
                    parsed.extend(_parse_corpus_manifest_entry(root, by_id[cid]))
        else:
            label = manifest_rel
            if parsed_via_nvr is not None:
                parsed = parsed_via_nvr
            else:
                _, _, parsed = _verify_national_sharded_source_json(
                    root, manifest_path, law_id, snap_ed, expected_mirror_sha256=matched_snapshot.get("sha256")
                )
        articles_map = _articles_dict(parsed)
        is_current = bool(meta and matched_snapshot.get("sha256") == meta.get("sha256"))
        _verify_against_skeleton_if_current(
            law_id, articles_map, requested_articles, is_current_national=is_current, root=root, catalog=catalog
        )
        missing = [canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map]
        if missing:
            raise SourceResolutionError(f"Requested article(s) {missing} not found in {label}")
        return ResolvedSource(
            law_id=law_id,
            title_zh=title_zh,
            edition=snap_ed,
            effective_date=matched_snapshot["effective"],
            provenance="complete_text",
            pinned=True,
            registered_complete_text=True,
            source_label=label,
        articles=articles_map,
        )

    # Mode 1b: Sharded `corpus/national/<law_id>/source.json` or `corpus/**/sources.json` `consolidated_edition`
    sharded_manifest = root / "corpus/national" / law_id / "source.json"
    if sharded_manifest.is_file():
        res_ed, res_eff, parsed = _verify_national_sharded_source_json(
            root,
            sharded_manifest,
            law_id,
            target_edition,
            expected_mirror_sha256=meta["sha256"] if (meta and target_edition is None) else None,
        )
        articles_map = _articles_dict(parsed)
        is_current = bool(meta and res_eff == meta.get("effective_date"))
        _verify_against_skeleton_if_current(
            law_id, articles_map, requested_articles, is_current_national=is_current, root=root, catalog=catalog
        )
        missing = [canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map]
        if missing:
            raise SourceResolutionError(
                f"Requested article(s) {missing} not found in {sharded_manifest.relative_to(root).as_posix()}"
            )
        notes = (
            (
                f"NOTE [Ceiling: complete_text registration]: Verified consolidated text found at "
                f"corpus/national/{law_id}/source.json, but `complete_text` is not yet wired in "
                "norm_verify_registrations.",
            )
            if not (matched_snapshot and matched_snapshot.get("complete_text"))
            else ()
        )
        return ResolvedSource(
            law_id=law_id,
            title_zh=title_zh,
            edition=res_ed,
            effective_date=res_eff or effective_date,
            provenance="sources_json",
            pinned=True,
            registered_complete_text=False,
            source_label=sharded_manifest.relative_to(root).as_posix(),
            articles=articles_map,
            notes=notes,
        )

    corpus_dir = root / "corpus"
    if corpus_dir.is_dir():
        consolidated_hits: list[tuple[Path, dict[str, Any]]] = []
        for manifest_path in sorted(corpus_dir.rglob("sources.json")):
            raw = json.loads(manifest_path.read_text(encoding="utf-8"))
            for row in _extract_consolidated_rows(raw):
                if (
                    row.get("law_id") == law_id
                    and row.get("kind") == "consolidated_edition"
                    and (target_edition is None or row.get("edition") == target_edition)
                ):
                    consolidated_hits.append((manifest_path, row))
        if len(consolidated_hits) > 1 and target_edition is None:
            editions_avail = sorted({r.get("edition", "") for _, r in consolidated_hits})
            raise SourceResolutionError(
                f"Multiple consolidated editions in corpus/**/sources.json for {law_id} ({editions_avail}); "
                "specify --edition YYYY-MM-DD explicitly."
            )
        if len(consolidated_hits) == 1:
            mpath, row = consolidated_hits[0]
            res_ed = row["edition"]
            parsed = _verify_consolidated_sources_json_row(root, mpath, row, law_id, res_ed)
            articles_map = _articles_dict(parsed)
            is_current = bool(
                matched_snapshot
                and meta
                and matched_snapshot.get("edition") == res_ed
                and matched_snapshot.get("sha256") == meta.get("sha256")
            )
            _verify_against_skeleton_if_current(
                law_id, articles_map, requested_articles, is_current_national=is_current, root=root, catalog=catalog
            )
            label = f"{mpath.relative_to(root).as_posix()}:{row['file']}"
            missing = [
                canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map
            ]
            if missing:
                raise SourceResolutionError(f"Requested article(s) {missing} not found in {label}")
            return ResolvedSource(
                law_id=law_id,
                title_zh=title_zh,
                edition=res_ed,
                effective_date=effective_date if is_current else res_ed,
                provenance="sources_json",
                pinned=True,
                registered_complete_text=False,
                source_label=label,
                articles=articles_map,
                notes=(
                    f"NOTE: Resolved SHA-256-verified historical/consolidated edition {res_ed} from {label}.",
                ),
            )

    # Mode 2: SHA-256-verified complete statute entries in `corpus/manifest.json`
    manifest_file = root / "corpus/manifest.json"
    if manifest_file.is_file():
        manifest_data = json.loads(manifest_file.read_text(encoding="utf-8"))
        corpora = manifest_data.get("corpora", [])
        historical_corpora = manifest_data.get("historical_editions", [])
        by_id = {e["id"]: e for e in corpora}

        catalog_sources_path = root / "corpus/catalog/sources.json"
        linked_corpus_ids: set[str] = set()
        if catalog_sources_path.is_file():
            cat_sources = json.loads(catalog_sources_path.read_text(encoding="utf-8"))
            for link in cat_sources.get("law_identity_links", []):
                if link.get("national_law_id") == law_id and link.get("corpus_id"):
                    linked_corpus_ids.add(link["corpus_id"])

        # Case 2a: Multi-book Civil Code (`cn_03_001` or `mirror_path == "法律/民法典"`)
        is_civil_code = (law_id == "cn_03_001" or (meta and meta.get("mirror_path") == "法律/民法典")) and all(
            part in by_id for part in CIVIL_CODE_PARTS
        )
        if is_civil_code:
            part_entries = [by_id[part] for part in sorted(CIVIL_CODE_PARTS)]
            editions_set = {e.get("amended_date") or e.get("enacted_date") for e in part_entries}
            effectives_set = {e.get("effective_date") for e in part_entries}
            if len(editions_set) != 1 or not next(iter(editions_set)):
                raise SourceResolutionError(f"Inconsistent Civil Code book editions in corpus/manifest.json: {editions_set}")
            civil_ed = next(iter(editions_set))
            civil_eff = next(iter(effectives_set)) or ""
            if target_edition is not None and civil_ed != target_edition:
                raise SourceResolutionError(
                    f"Civil Code edition in corpus/manifest.json is {civil_ed}, requested {target_edition}"
                )
            if meta and civil_eff != meta["effective_date"]:
                raise SourceResolutionError(
                    f"Civil Code effective_date mismatch: manifest {civil_eff} != catalog {meta['effective_date']}"
                )
            expected_book_counts = {
                **{book: last - first + 1 for book, (first, last) in CIVIL_CODE_BOOK_RANGES.items()},
                CIVIL_CODE_SUPPLEMENTARY: 2,
            }
            if meta and sum(expected_book_counts.values()) != meta["article_count"]:
                raise SourceResolutionError(
                    f"Fail-closed completeness gate failed for {law_id}: "
                    f"book counts sum {sum(expected_book_counts.values())} != catalog {meta['article_count']}"
                )
            # Verify SHA-256 of ALL 8 Civil Code books fail-closed, then parse only the book(s) needed
            verified_book_bytes: dict[str, bytes] = {}
            for entry in part_entries:
                if entry.get("norm_level") != "nationalLaw":
                    raise SourceResolutionError(f"Civil Code part {entry['id']} lacks norm_level='nationalLaw'")
                verified_book_bytes[entry["id"]] = read_verified_corpus(root, entry)[entry["local_file"]]

            needed_books: set[str] = set()
            for req in requested_articles:
                if isinstance(req, int) and req > 0:
                    target_book = civil_code_target(req)
                elif isinstance(req, ArticleId) and not req.dot:
                    target_book = civil_code_target(req.base)
                else:
                    target_book = ""
                if target_book in by_id:
                    needed_books.add(target_book)
                else:
                    needed_books = set(CIVIL_CODE_PARTS)
                    break

            parsed_all: list[Article] = []
            for book_id in sorted(needed_books):
                entry = by_id[book_id]
                book_arts = parse_single_markdown(
                    book_id,
                    root / entry["local_file"],
                    entry["local_file"],
                    source_bytes=verified_book_bytes[book_id],
                )
                if book_id in expected_book_counts and len(book_arts) != expected_book_counts[book_id]:
                    raise SourceResolutionError(
                        f"Fail-closed completeness gate failed for {book_id}: "
                        f"parsed {len(book_arts)} articles != expected {expected_book_counts[book_id]}"
                    )
                parsed_all.extend(book_arts)
            articles_map = _articles_dict(parsed_all)
            _verify_against_skeleton_if_current(
                law_id, articles_map, requested_articles, is_current_national=True, root=root, catalog=catalog
            )
            missing = [
                canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map
            ]
            if missing:
                raise SourceResolutionError(f"Requested article(s) {missing} not found in Civil Code corpus")
            notes = (
                (
                    f"NOTE [Ceiling: complete_text registration]: Verified 8-part Civil Code text from "
                    f"corpus/manifest.json (1,260 articles SHA-256 verified), but `complete_text` is not yet "
                    f"wired for {law_id} in scripts/norm_verify_registrations.json (pipeline currently reports "
                    "`sourceUnavailable` until wired).",
                )
                if not (matched_snapshot and matched_snapshot.get("complete_text"))
                else ()
            )
            return ResolvedSource(
                law_id=law_id,
                title_zh=title_zh,
                edition=civil_ed,
                effective_date=civil_eff,
                provenance="corpus_manifest",
                pinned=True,
                registered_complete_text=False,
                source_label="corpus/manifest.json:civil_code_*",
                articles=articles_map,
                notes=notes,
            )

        # Case 2b: Single-file `.md` or `per_article_dir` in `corpus/manifest.json` (or `historical_editions`)
        candidates_pool = list(corpora) + (list(historical_corpora) if edition is not None else [])
        matched_entries: list[dict[str, Any]] = []
        partial_rejections: list[str] = []
        for entry in candidates_pool:
            cid = entry.get("id", "")
            entry_ed = entry.get("amended_date") or entry.get("enacted_date") or ""
            entry_eff = entry.get("effective_date") or ""
            identity_ok = False
            if cid == law_id or cid in linked_corpus_ids:
                identity_ok = True
            elif meta is not None and entry.get("norm_level") == "nationalLaw":
                if entry.get("title_zh") == meta["title_zh"]:
                    identity_ok = True
                elif entry.get("china_law_path") and entry.get("china_law_path") == meta.get("mirror_path"):
                    identity_ok = True
            if not identity_ok:
                continue
            if target_edition is not None and entry_ed != target_edition:
                continue
            if edition is None and meta is not None and entry_eff != meta["effective_date"]:
                continue
            matched_entries.append(entry)

        verified_candidates: list[tuple[dict[str, Any], dict[str, Article], bool]] = []
        for entry in matched_entries:
            parsed = _parse_corpus_manifest_entry(root, entry)
            art_map = _articles_dict(parsed)
            entry_ed = entry.get("amended_date") or entry.get("enacted_date") or ""
            entry_eff = entry.get("effective_date") or ""
            is_historical = bool(entry.get("historical_edition_of")) or (
                meta is not None and entry_eff != meta["effective_date"]
            )
            if not is_historical and meta is not None:
                numbered_keys = {k for k in art_map if k != "body"}
                if not meta.get("is_unnumbered_body", False) and not numbered_keys:
                    partial_rejections.append(
                        f"{entry['id']} ({entry['local_file']}) has 0 numbered articles for numbered statute {law_id}"
                    )
                    continue
                live_count = sum(1 for a in art_map.values() if not a.reserved)
                # Note: `article_count` in skeleton index counts total sections (including reserved if any)
                if len(art_map) != meta["article_count"] and live_count != meta["article_count"]:
                    partial_rejections.append(
                        f"{entry['id']} ({entry['local_file']}) is a partial excerpt "
                        f"({len(art_map)}/{meta['article_count']} articles)"
                    )
                    continue
                if entry.get("format") == "per_article_dir":
                    pins = entry.get("files_sha256", {})
                    body_pairs = [
                        (name, digest)
                        for name, digest in sorted(pins.items())
                        if name not in ("README.md", "目录.md")
                    ]
                    body_digest = instrument_body_digest(body_pairs)
                    if body_digest != meta["sha256"]:
                        raise SourceResolutionError(
                            f"per_article_dir body digest mismatch for {entry['id']}: "
                            f"expected {meta['sha256']}, got {body_digest}"
                        )
            verified_candidates.append((entry, art_map, not is_historical))

        if len(verified_candidates) > 1:
            ids = [e["id"] for e, _, _ in verified_candidates]
            raise SourceResolutionError(
                f"Ambiguous corpus/manifest.json entries for {law_id}: {ids}; specify --edition explicitly."
            )
        if len(verified_candidates) == 1:
            entry, articles_map, is_current = verified_candidates[0]
            _verify_against_skeleton_if_current(
                law_id, articles_map, requested_articles, is_current_national=is_current, root=root, catalog=catalog
            )
            entry_ed = entry.get("amended_date") or entry.get("enacted_date") or ""
            entry_eff = entry.get("effective_date") or ""
            label = f"corpus/manifest.json:{entry['id']} ({entry['local_file']})"
            missing = [
                canonical_article_key(a) for a in requested_articles if canonical_article_key(a) not in articles_map
            ]
            if missing:
                raise SourceResolutionError(f"Requested article(s) {missing} not found in {label}")
            notes = (
                (
                    f"NOTE [Ceiling: complete_text registration]: Verified full text resolved from {label}, "
                    f"but `complete_text` is not yet wired for {law_id} in scripts/norm_verify_registrations.json.",
                )
                if not (matched_snapshot and matched_snapshot.get("complete_text"))
                else ()
            )
            return ResolvedSource(
                law_id=law_id,
                title_zh=entry.get("title_zh") or title_zh,
                edition=entry_ed,
                effective_date=entry_eff,
                provenance="corpus_manifest",
                pinned=True,
                registered_complete_text=False,
                source_label=label,
                articles=articles_map,
                notes=notes,
            )
        if partial_rejections:
            raise SourceResolutionError(
                f"Fail-closed: rejected incomplete corpus excerpt(s) for {law_id}: "
                + "; ".join(partial_rejections)
                + ". Pass --source-file <path> explicitly if you want an unpinned offline preview."
            )

    hint = f" ({meta['title_zh']}, mirror_path={meta['mirror_path']!r})" if meta else ""
    raise SourceResolutionError(
        f"Fail-closed: no SHA-256-pinned complete official text found in corpus/ for {law_id!r}"
        + (f" edition={target_edition!r}" if target_edition else "")
        + f"{hint}. Onboard the consolidated corpus text first, or pass --source-file <path> for an unpinned preview."
    )


# ---------------------------------------------------------------------------
# Subcommand 1: `inspect` — Article tree, material count & `CnLawNational.N` ceilings
# ---------------------------------------------------------------------------


def _unit_sort_key(path: str) -> tuple[int, ...]:
    if path == "0":
        return (0,)
    return tuple(int(p) for p in path.split("."))


def _runs_to_spans(whole: str, positions: set[int]) -> list[dict[str, Any]]:
    runs: list[list[int]] = []
    for i in sorted(positions):
        if runs and runs[-1][1] == i:
            runs[-1][1] += 1
        else:
            runs.append([i, i + 1])
    return [{"start": a, "end": b, "text": whole[a:b]} for a, b in runs]


def _locate_quote_in_unit(
    units: dict[str, str],
    unit_offsets: dict[str, int],
    path: str,
    quote: str,
) -> tuple[set[int], str]:
    """Locate a record quotation in `units[path]`, returning `(global_positions, match_status)`."""
    unit = units.get(path)
    start = unit_offsets.get(path)
    if start is None or not quote or not unit:
        return set(), "missing_unit_or_empty"
    if "\n" in unit and unit.replace("\n", "") == quote:
        original = [i for i, ch in enumerate(unit) if ch != "\n"]
        return {start + original[i] for i in range(len(original))}, "joined_printed_lines"
    first = unit.find(quote)
    if first < 0:
        return set(), "quote_mismatch"
    if first != unit.rfind(quote):
        return set(), "ambiguous_repeated_quote"
    return {start + first + i for i in range(len(quote))}, "exact"


def _unrepresented_structured_spans(quote: str, field_values: list[str], min_chars: int = 4) -> list[str]:
    """Detect contiguous clauses/phrases (>= min_chars material chars) in `quote` whose material
    bigrams are completely absent from `who/what/cond/exc/when/amt/scope` (flags `CnLawNational.N`
    sub-clause omission candidates like Constitution Arts. 64, 91, 109, 110, 121)."""
    mat_fields = ["".join(c for c in v if not c.isspace() and c not in PUNCT_EXEMPT) for v in field_values if v]
    known_bigrams = {mf[i : i + 2] for mf in mat_fields for i in range(len(mf) - 1)}
    suspects: list[str] = []
    for clause in re.split(r"[，,；;。！？!?\n]+", quote):
        mat_chars = [(idx, c) for idx, c in enumerate(clause) if not c.isspace() and c not in PUNCT_EXEMPT]
        if len(mat_chars) < min_chars:
            continue
        mat_str = "".join(c for _, c in mat_chars)
        # Find contiguous material character indices not covered by any matching 2-gram in structured fields
        covered_idx: set[int] = set()
        for k in range(len(mat_str) - 1):
            if mat_str[k : k + 2] in known_bigrams:
                covered_idx.add(k)
                covered_idx.add(k + 1)
        unmatched = [k for k in range(len(mat_str)) if k not in covered_idx]
        if len(unmatched) >= min_chars:
            start_orig = mat_chars[unmatched[0]][0]
            end_orig = mat_chars[unmatched[-1]][0] + 1
            # Require at least one contiguous run of >= min_chars unmatched material positions
            runs = []
            for pos in unmatched:
                if runs and runs[-1][1] == pos:
                    runs[-1][1] = pos + 1
                else:
                    runs.append([pos, pos + 1])
            if any(b - a >= min_chars for a, b in runs):
                suspects.append(clause[start_orig:end_orig])
    return suspects


_N_FIDELITY_GUIDANCE = (
    "Consider keeping verbatim `EnumerationMapping` without `@[norm_projection]` "
    "(honest `partial`) instead of over-claiming `complete`."
)

_N_FIDELITY_QUALIFIER_PATTERNS: tuple[re.Pattern[str], ...] = (
    re.compile(r"造成[^，。；]{0,8}(?:损失|损害)"),
    re.compile(r"情节(?:特别)?严重"),
    re.compile(r"有权机关"),
    re.compile(r"(?:县级|设区的市、自治州|设区的市|省级|市级)?以上(?:地方)?人民政府"),
    re.compile(r"除[^，。；]{1,20}外"),
    re.compile(r"依法对[^，。；]{1,20}负责"),
    re.compile(r"依据职责和管理权限"),
    re.compile(r"全国统一制发"),
    re.compile(r"按照国家[^，。；]{0,12}规定"),
    re.compile(r"结合本部门、本地区"),
)

_N_FIDELITY_TEMPORAL_CUE_RE = re.compile(
    r"(?:年|月|日|时|期|届|前|后|内|中|起|以来|以前|以后|之前|之后|期间|期限|有效期|"
    r"即时|及时|定期|随时|当场|事前|事中|事后|阶段|环节|开始|结束|终止|届满|生效|施行|"
    r"公布|发布|受理|立案|审理|执行|收到|接到|起算|次年|当年|年度|季度|每周|小时|分钟|"
    r"节假日|战时|平时|汛期|过渡期|试行期|任期|会期|紧急情况|工作时间|突发|每届)"
)

_N_FIDELITY_MANDATORY_CUE_RE = re.compile(r"(?:应当|必须|负责)")
_N_FIDELITY_PERMISSIVE_CUE_RE = re.compile(r"(?:可以|有权|行使|职权)")


def _material_compact(text: str) -> str:
    return "".join(c for c in text if not c.isspace() and c not in PUNCT_EXEMPT)


def _phrase_represented_in_fields(phrase: str, combined_mat: str) -> bool:
    p_mat = _material_compact(phrase)
    if not p_mat:
        return True
    if p_mat in combined_mat:
        return True
    if len(p_mat) >= 4:
        bigrams = [p_mat[i : i + 2] for i in range(len(p_mat) - 1)]
        matched = sum(1 for bg in bigrams if bg in combined_mat)
        return matched * 5 >= len(bigrams) * 3
    return False


def _scan_n_fidelity_risks(
    units: dict[str, str],
    records: list[NationalNormRecord],
) -> list[dict[str, Any]]:
    """Detect the 4 recurring upstream `CnLawNational.N` omission/distortion patterns."""
    risks: list[dict[str, Any]] = []
    readable = [r for r in records if r.read and r.kind != "empty"]
    if not readable:
        return risks

    # Group readable records by deepest paragraph/item unit for Pattern 1 (qualifier omission).
    grouped: dict[str, list[NationalNormRecord]] = {}
    for rec in readable:
        unit_key = rec.effective_item_path or rec.paragraph_path
        grouped.setdefault(unit_key, []).append(rec)

    for unit_key, grp_recs in sorted(grouped.items(), key=lambda kv: _unit_sort_key(kv[0])):
        para_key = grp_recs[0].paragraph_path
        official_text = units.get(unit_key) or units.get(para_key) or "".join(r.quote for r in grp_recs)
        all_fields: list[str] = []
        for r in grp_recs:
            all_fields.extend([r.who, r.what, *r.cond, *r.exc, r.when, r.amt, r.scope])
        combined_mat = _material_compact(" ".join(all_fields))
        seen_phrases: set[str] = set()
        omitted_qualifiers: list[str] = []
        for pat in _N_FIDELITY_QUALIFIER_PATTERNS:
            for match in pat.finditer(official_text):
                phrase = match.group(0)
                if phrase in seen_phrases:
                    continue
                seen_phrases.add(phrase)
                if not _phrase_represented_in_fields(phrase, combined_mat):
                    omitted_qualifiers.append(phrase)
        if omitted_qualifiers:
            risks.append(
                {
                    "code": "n_fidelity_omitted_qualifier",
                    "severity": "warning",
                    "pattern": 1,
                    "path": unit_key,
                    "qualifiers": omitted_qualifiers,
                    "message": (
                        f"[N-FIDELITY RISK] Path {unit_key!r}: official text contains key statutory qualifier(s) "
                        f"{omitted_qualifiers!r} omitted from extracted `CnLawNational.N` structured fields. "
                        f"{_N_FIDELITY_GUIDANCE}"
                    ),
                }
            )

    for rec in readable:
        unit_key = rec.effective_item_path or rec.paragraph_path
        official_text = units.get(unit_key) or units.get(rec.paragraph_path) or rec.quote
        ctx = rec.quote or official_text

        # Pattern 2: Non-temporal substantive condition stuffed into `when`.
        when_val = rec.when.strip()
        if when_val and not _N_FIDELITY_TEMPORAL_CUE_RE.search(when_val):
            risks.append(
                {
                    "code": "n_fidelity_non_temporal_when",
                    "severity": "warning",
                    "pattern": 2,
                    "path": unit_key,
                    "item": rec.item_name,
                    "recordIndex": rec.record_index,
                    "when": when_val,
                    "message": (
                        f"[N-FIDELITY RISK] {rec.item_name}[{rec.record_index}] (path {unit_key!r}): "
                        f"`N.when`={when_val!r} lacks a temporal/stage cue (substantive condition stuffed into `when`). "
                        f"{_N_FIDELITY_GUIDANCE}"
                    ),
                }
            )

        # Pattern 3: Actor/recipient role inversion hint.
        who = rec.who.strip()
        if who and ctx:
            esc_who = re.escape(who)
            who_as_passive = bool(re.search(rf"(?:对|向|给|为|给予){esc_who}", ctx))
            who_as_active_subj = bool(
                re.search(rf"{esc_who}[^，。；]{{0,12}}(?:应当|必须|可以|有权|负责|不得|享有|承担)", ctx)
            )
            by_agent_match = re.search(
                r"由([^，。；、]{2,20}?)(?:向|对|给|依法|应当|负责|组织|收取|核发|颁发|作出|决定|发给)",
                ctx,
            )
            by_other_agent = False
            if by_agent_match:
                agent = by_agent_match.group(1).strip()
                if agent and agent != who and who not in agent and agent not in who:
                    if who_as_passive or re.search(rf"{esc_who}(?:应当向|向|的)", ctx):
                        by_other_agent = True
            if (who_as_passive and not who_as_active_subj) or by_other_agent:
                risks.append(
                    {
                        "code": "n_fidelity_actor_role_inversion",
                        "severity": "warning",
                        "pattern": 3,
                        "path": unit_key,
                        "item": rec.item_name,
                        "recordIndex": rec.record_index,
                        "who": who,
                        "message": (
                            f"[N-FIDELITY RISK] {rec.item_name}[{rec.record_index}] (path {unit_key!r}): "
                            f"`N.who`={who!r} appears in a passive/recipient position (`对/向/给...` or `由<other>...`), "
                            f"suggesting actor/recipient inversion. {_N_FIDELITY_GUIDANCE}"
                        ),
                    }
                )

        # Pattern 4: `.power` / `.permission` modality assigned to mandatory duty text without permissive cue.
        if rec.kind in {"power", "permission"} and ctx:
            if _N_FIDELITY_MANDATORY_CUE_RE.search(ctx) and not _N_FIDELITY_PERMISSIVE_CUE_RE.search(ctx):
                risks.append(
                    {
                        "code": "n_fidelity_modality_mismatch",
                        "severity": "warning",
                        "pattern": 4,
                        "path": unit_key,
                        "item": rec.item_name,
                        "recordIndex": rec.record_index,
                        "kind": rec.kind,
                        "message": (
                            f"[N-FIDELITY RISK] {rec.item_name}[{rec.record_index}] (path {unit_key!r}): "
                            f"modality `.{rec.kind}` assigned to mandatory duty text (`应当`/`必须`/`负责`) "
                            f"without permissive cue (`可以`/`有权`). {_N_FIDELITY_GUIDANCE}"
                        ),
                    }
                )

    return risks


def inspect_articles(
    law_id: str,
    articles: list[ArticleNumber],
    *,
    edition: str | None = None,
    source_file: Path | None = None,
    root: Path = ROOT,
) -> dict[str, Any]:
    """Inspect official paragraph/item structure, material counts, and `CnLawNational.N` ceiling risks."""
    started = time.perf_counter()
    catalog = load_national_catalog(root)
    supported_rels = supported_enumeration_relations(root)
    resolved = resolve_official_articles(
        law_id, articles, edition=edition, source_file=source_file, root=root
    )
    norms_by_art = load_national_norms(law_id, articles, root=root, catalog=catalog)
    skel_by_art = load_skeleton_sections(law_id, articles, root=root, catalog=catalog)

    article_reports: list[dict[str, Any]] = []
    for art_no in articles:
        akey = canonical_article_key(art_no)
        art = resolved.articles[akey]
        units = extract_article_units(art)
        unit_offsets, material = compute_unit_offsets_and_material(units)
        whole = units.get("0", "")
        records = norms_by_art.get(akey, [])
        skel = skel_by_art.get(akey)

        unit_rows: list[dict[str, Any]] = []
        for upath in sorted(units, key=_unit_sort_key):
            utext = units[upath]
            uoff = unit_offsets.get(upath)
            umat = (
                len({i for i in range(uoff, uoff + len(utext)) if i in material})
                if uoff is not None
                else sum(1 for c in utext if not c.isspace() and c not in PUNCT_EXEMPT)
            )
            unit_rows.append(
                {
                    "path": upath,
                    "offset": uoff,
                    "charLength": len(utext),
                    "materialChars": umat,
                    "text": utext,
                }
            )

        covered_by_quotes: set[int] = set()
        intro_eligible_positions: set[int] = set()
        warnings: list[dict[str, Any]] = []
        record_rows: list[dict[str, Any]] = []

        if not resolved.pinned:
            warnings.append(
                {
                    "code": "unpinned_preview",
                    "severity": "warning",
                    "message": UNPINNED_PREVIEW_BANNER,
                }
            )
        elif not resolved.registered_complete_text:
            warnings.append(
                {
                    "code": "unwired_complete_text",
                    "severity": "info",
                    "message": (
                        f"Official text is SHA-256 verified via {resolved.source_label}, "
                        f"but `complete_text` is not yet wired in norm_verify_registrations.json for {law_id}."
                    ),
                }
            )

        if not records:
            warnings.append(
                {
                    "code": "no_national_records",
                    "severity": "ceiling",
                    "message": f"CnLawNational.N has 0 extracted records for {law_id} article {akey} -> guaranteed `partial` ceiling.",
                }
            )

        by_para: dict[str, list[NationalNormRecord]] = {}
        for rec in records:
            by_para.setdefault(rec.paragraph_path, []).append(rec)

        for rec in records:
            pos, loc_status = _locate_quote_in_unit(units, unit_offsets, rec.paragraph_path, rec.quote)
            if rec.read and rec.kind != "empty":
                covered_by_quotes |= pos
            relation_name = NKIND_TO_RELATION.get(rec.kind, "other")
            relation_supported = relation_name in supported_rels

            rec_notes: list[str] = []
            if not rec.read:
                warnings.append(
                    {
                        "code": "unread_record",
                        "severity": "ceiling",
                        "path": rec.paragraph_path,
                        "message": f"Item {rec.item_name} at paragraph {rec.paragraph_path!r} has read=false.",
                    }
                )
            if rec.kind == "empty":
                warnings.append(
                    {
                        "code": "empty_extraction",
                        "severity": "ceiling",
                        "path": rec.paragraph_path,
                        "message": f"Item {rec.item_name} at paragraph {rec.paragraph_path!r} has empty rules=[].",
                    }
                )
            if not relation_supported:
                msg = (
                    f"Record {rec.item_name}[{rec.record_index}] uses NKind `.{rec.kind}`, which is currently "
                    "omitted from `CnLaw.LegalModel.EnumerationRelation` / `Adapter.relationKind`."
                )
                rec_notes.append(msg)
                warnings.append(
                    {
                        "code": "unsupported_nkind",
                        "severity": "ceiling",
                        "path": rec.paragraph_path,
                        "kind": rec.kind,
                        "message": msg,
                    }
                )
            if rec.refs:
                msg = (
                    f"Record {rec.item_name}[{rec.record_index}] has non-empty refs={list(rec.refs)!r}; "
                    "`Adapter.compareEnumeratedRecord` guards `r.refs.isEmpty`."
                )
                rec_notes.append(msg)
                warnings.append({"code": "nonempty_refs", "severity": "ceiling", "path": rec.paragraph_path, "message": msg})
            # Check legacy pre-#1213 extractor truncation caps (#2638: who=160, what=300, cond/exc/amt/when/scope=180, quote=220, len(cond|exc)=6)
            cap_hits: list[str] = []
            if len(rec.who) == 160:
                cap_hits.append("len(who)==160")
            if len(rec.what) == 300:
                cap_hits.append("len(what)==300")
            if len(rec.quote) == 220:
                cap_hits.append("len(quote)==220")
            for fname, fval in (("amt", rec.amt), ("when", rec.when), ("scope", rec.scope)):
                if len(fval) == 180:
                    cap_hits.append(f"len({fname})==180")
            for idx_c, cval in enumerate(rec.cond):
                if len(cval) == 180:
                    cap_hits.append(f"len(cond[{idx_c}])==180")
            for idx_e, eval_ in enumerate(rec.exc):
                if len(eval_) == 180:
                    cap_hits.append(f"len(exc[{idx_e}])==180")
            para_child_cnt = sum(1 for cp in (skel.child_paths if skel else ()) if len(cp) == 2 and str(cp[0]) == rec.paragraph_path)
            if len(rec.cond) == 6 and para_child_cnt > 6:
                cap_hits.append(f"len(cond)==6 with {para_child_cnt} printed items")
            if len(rec.exc) == 6 and para_child_cnt > 6:
                cap_hits.append(f"len(exc)==6 with {para_child_cnt} printed items")
            if cap_hits:
                cap_msg = (
                    f"Record {rec.item_name}[{rec.record_index}] hits legacy `CnLawNational.N` extractor cap "
                    f"({', '.join(cap_hits)}; Issue #2638) — verify full statutory text for mid-phrase truncation!"
                )
                rec_notes.append(cap_msg)
                warnings.append(
                    {
                        "code": "legacy_truncated_n_field",
                        "severity": "warning",
                        "path": rec.paragraph_path,
                        "caps": cap_hits,
                        "message": cap_msg,
                    }
                )
            if loc_status == "joined_printed_lines":
                rec_notes.append("Requires `joinPrintedLines := true` on `EnumerationProjection`.")
            elif loc_status in ("quote_mismatch", "ambiguous_repeated_quote") and rec.quote:
                warnings.append(
                    {
                        "code": loc_status,
                        "severity": "ceiling",
                        "path": rec.paragraph_path,
                        "quote": rec.quote,
                        "message": (
                            f"Record {rec.item_name}[{rec.record_index}] quote has `{loc_status}` "
                            f"against official paragraph {rec.paragraph_path!r}."
                        ),
                    }
                )
            if rec.quote and rec.who and rec.who not in rec.quote:
                rec_notes.append(
                    f"Non-verbatim `who` ({rec.who!r} not verbatim in `quote`): bind `who` as `actor := {lean_str(rec.who)}` "
                    "(do not use `focus := .subject` unless `EnumerationMapping` maps an explicit subject phrase in `quote`)."
                )
            if rec.quote and rec.what and rec.what not in rec.quote:
                rec_notes.append(
                    f"Paraphrased/split `what` ({rec.what!r} not a single contiguous substring of `quote`): "
                    "use `decodeWrapped` / `decodeStripped` / `decodeSplit` / `decodeParts` / `decodeExact`."
                )

            record_rows.append(
                {
                    "item": rec.item_name,
                    "recordIndex": rec.record_index,
                    "paragraphPath": rec.paragraph_path,
                    "printedItemPath": rec.effective_item_path,
                    "read": rec.read,
                    "kind": rec.kind,
                    "enumerationRelation": relation_name,
                    "relationSupported": relation_supported,
                    "who": rec.who,
                    "what": rec.what,
                    "cond": list(rec.cond),
                    "exc": list(rec.exc),
                    "when": rec.when,
                    "amt": rec.amt,
                    "scope": rec.scope,
                    "refs": list(rec.refs),
                    "quote": rec.quote,
                    "quoteLocationStatus": loc_status,
                    "notes": rec_notes,
                }
            )

        # Check per-paragraph record collisions, missing separators, intro prefixes, and truncated child items
        skel_children_by_para: dict[str, list[int]] = {}
        if skel is not None:
            for cp in skel.child_paths:
                if len(cp) == 2:
                    skel_children_by_para.setdefault(str(cp[0]), []).append(cp[1])
        else:
            for upath in units:
                if "." in upath:
                    p_str, item_str = upath.split(".", 1)
                    if item_str.isdigit():
                        skel_children_by_para.setdefault(p_str, []).append(int(item_str))

        for p_str, p_recs in sorted(by_para.items(), key=lambda kv: _unit_sort_key(kv[0])):
            quotes = [r.quote for r in p_recs if r.quote]
            # Check for sub-clauses inside record quotes omitted from structured fields
            by_rec_quote: dict[str, list[NationalNormRecord]] = {}
            for r in p_recs:
                if r.read and r.kind != "empty" and r.quote:
                    by_rec_quote.setdefault(r.quote, []).append(r)
            for rq, rq_recs in by_rec_quote.items():
                # Skip leading intro lines ending with '：' when printed items follow
                if rq.endswith("："):
                    continue
                combined_fields: list[str] = []
                for r in rq_recs:
                    combined_fields.extend([r.who, r.what, *r.cond, *r.exc, r.when, r.amt, r.scope])
                omitted_phrases = _unrepresented_structured_spans(rq, combined_fields)
                if omitted_phrases:
                    warnings.append(
                        {
                            "code": "structured_field_omission_candidate",
                            "severity": "warning",
                            "path": p_str,
                            "omittedPhrases": omitted_phrases,
                            "message": (
                                f"Paragraph {p_str!r} `CnLawNational.N` quote contains phrase(s) {omitted_phrases!r} "
                                "absent from structured fields (`who`/`what`/`cond`/`exc`/`when`/`amt`/`scope`) — "
                                "potential `normExtractionOmissionCandidate` (`partial` ceiling if unprojectable)."
                            ),
                        }
                    )
            dup_quotes = [q for q, c in Counter(quotes).items() if c > 1]
            if dup_quotes:
                warnings.append(
                    {
                        "code": "duplicate_record_quotes",
                        "severity": "warning",
                        "path": p_str,
                        "duplicates": dup_quotes,
                        "message": (
                            f"Paragraph {p_str!r} has {len(dup_quotes)} duplicate `quote` value(s) across records; "
                            "must disambiguate via `paragraphRelations` + exact `actor` / `focus := .subject`."
                        ),
                    }
                )
            kw_counts = Counter((r.kind, r.who) for r in p_recs if r.kind != "empty")
            for (rk, rw), cnt in kw_counts.items():
                if cnt > 1 and len({r.quote for r in p_recs if (r.kind, r.who) == (rk, rw)}) == 1:
                    warnings.append(
                        {
                            "code": "same_kind_who_collision",
                            "severity": "warning",
                            "path": p_str,
                            "message": (
                                f"Paragraph {p_str!r} has {cnt} records sharing identical (kind=.{rk}, who={rw!r}) "
                                "and identical `quote`; use `focus := .subject <what>` to disambiguate `projectionRecord`."
                            ),
                        }
                    )
            p_unit = units.get(p_str, "")
            if len(quotes) > 1 and "".join(quotes) != p_unit and p_unit:
                # Check if only punctuation separators lie between consecutive record quotes
                joined_check = p_unit
                cursor = 0
                seps: list[str] = []
                ok_sep = True
                for idx_q, q in enumerate(quotes):
                    pos_q = joined_check.find(q, cursor)
                    if pos_q < 0:
                        ok_sep = False
                        break
                    if idx_q > 0:
                        sep = joined_check[cursor:pos_q]
                        if sep and all(c in "，；。、：,;" for c in sep):
                            seps.append(sep)
                        else:
                            ok_sep = False
                            break
                    elif pos_q > 0:
                        ok_sep = False
                        break
                    cursor = pos_q + len(q)
                if ok_sep and cursor == len(joined_check) and seps:
                    warnings.append(
                        {
                            "code": "omitted_inter_record_punctuation",
                            "severity": "info",
                            "path": p_str,
                            "recordSeparators": seps,
                            "message": (
                                f"Paragraph {p_str!r} splits into {len(quotes)} records omitting punctuation "
                                f"{seps!r}: either bind each record's exact excerpt inline on {p_str!r}, "
                                f"or set `recordSeparators := {seps!r}` + `paragraphRelations` on full-paragraph projections."
                            ),
                        }
                    )

            expected_items = sorted(set(skel_children_by_para.get(p_str, [])))
            if expected_items:
                observed_items = sorted({r.printed_item_ordinal for r in p_recs if r.printed_item_ordinal is not None})
                missing_items = [n for n in expected_items if n not in observed_items]
                if missing_items:
                    warnings.append(
                        {
                            "code": "truncated_child_items",
                            "severity": "ceiling",
                            "path": p_str,
                            "expectedItems": expected_items,
                            "observedItems": observed_items,
                            "missingItems": missing_items,
                            "message": (
                                f"UPSTREAM PARTIAL CEILING: Paragraph {p_str!r} has printed items {expected_items}, "
                                f"but `CnLawNational.N` dropped item(s) {missing_items} from its `quote`s!"
                            ),
                        }
                    )
                elif p_unit and "\n" in p_unit:
                    intro_line = p_unit.split("\n", 1)[0]
                    p_off = unit_offsets.get(p_str)
                    if (
                        p_off is not None
                        and intro_line.endswith("：")
                        and all(r.printed_item_ordinal is not None for r in p_recs)
                    ):
                        intro_pos = {p_off + i for i in range(len(intro_line))} & material
                        if intro_pos - covered_by_quotes:
                            intro_eligible_positions |= intro_pos
                            warnings.append(
                                {
                                    "code": "intro_prefix_requires_introduction_suffix",
                                    "severity": "info",
                                    "path": p_str,
                                    "introText": intro_line,
                                    "message": (
                                        f"Paragraph {p_str!r} leading clause {intro_line!r} is not in child item quotes, "
                                        "but CAN reach `complete` by adding an `EnumerationProjection` with "
                                        "`introductionSuffix := some \"...：\"` on the intro excerpt once all child items verify."
                                    ),
                                }
                            )

        strict_uncovered = material - covered_by_quotes
        achievable_uncovered = strict_uncovered - intro_eligible_positions
        strict_uncovered_spans = _runs_to_spans(whole, strict_uncovered)
        achievable_uncovered_spans = _runs_to_spans(whole, achievable_uncovered)
        if achievable_uncovered_spans:
            warnings.append(
                {
                    "code": "uncovered_material_spans",
                    "severity": "ceiling",
                    "spans": achievable_uncovered_spans,
                    "message": (
                        f"UPSTREAM PARTIAL CEILING: {len(achievable_uncovered)}/{len(material)} material character(s) "
                        f"across {len(achievable_uncovered_spans)} span(s) in official article {akey} are NOT covered "
                        "by `CnLawNational.N` quotes!"
                    ),
                }
            )

        n_fidelity_risks = _scan_n_fidelity_risks(units, records)
        warnings.extend(n_fidelity_risks)

        has_hard_ceiling = any(w["severity"] == "ceiling" for w in warnings)
        article_reports.append(
            {
                "article": akey,
                "label": article_label(art_no) if art_no != 0 else "正文（无条号）",
                "leanArticleId": lean_article_id(art_no),
                "materialChars": len(material),
                "totalChars": len(whole),
                "quoteCoveredMaterialChars": len(material & covered_by_quotes),
                "achievableMaterialCharsWithIntro": len(material & (covered_by_quotes | intro_eligible_positions)),
                "upstreamCompleteAchievable": (not has_hard_ceiling) and bool(material) and not achievable_uncovered,
                "units": unit_rows,
                "records": record_rows,
                "uncoveredByNationalQuotes": strict_uncovered_spans,
                "unachievableMaterialSpans": achievable_uncovered_spans,
                "nFidelityRisks": n_fidelity_risks,
                "warnings": warnings,
            }
        )

    elapsed_ms = round((time.perf_counter() - started) * 1000.0, 2)
    return {
        "mode": "inspect",
        "lawId": law_id,
        "titleZh": resolved.title_zh,
        "edition": resolved.edition,
        "effectiveDate": resolved.effective_date,
        "provenance": resolved.provenance,
        "pinned": resolved.pinned,
        "registeredCompleteText": resolved.registered_complete_text,
        "sourceLabel": resolved.source_label,
        "notes": list(resolved.notes),
        "elapsedMs": elapsed_ms,
        "articles": article_reports,
    }


# ---------------------------------------------------------------------------
# Subcommand 2: `diagnose` — Comment-safe Lean lexical pre-flight & coverage simulator
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class _Tok:
    kind: str  # "ident" | "str" | "int" | "sym"
    val: Any
    line: int
    offset: int


@dataclass
class _ExtractedSourceAnchor:
    law: str
    registration: str  # "registered" | "pending"
    edition: str
    article: int | str
    suffix: int
    dot: str
    paragraph: str
    quotation: str
    line: int
    decl_name: str
    supporting: list["_ExtractedSourceAnchor"] = field(default_factory=list)

    @property
    def canonical_article(self) -> str:
        if self.dot:
            return f"{self.article}.{self.dot}"
        if self.article == 0 or self.article == "body":
            return "body"
        return f"{self.article}_{self.suffix}" if self.suffix else str(self.article)


def strip_lean_comments_preserving_strings(source: str) -> str:
    """Strip `--` line comments and nested `/- ... -/` block comments while keeping string literals intact."""
    out: list[str] = []
    n = len(source)
    i = 0
    block_depth = 0
    in_line_comment = False
    in_string = False

    while i < n:
        ch = source[i]
        nxt = source[i + 1] if i + 1 < n else ""

        if in_line_comment:
            if ch == "\n":
                in_line_comment = False
                out.append("\n")
            else:
                out.append(" ")
            i += 1
            continue

        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                out.append("  ")
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue

        if in_string:
            if ch == "\\" and i + 1 < n:
                out.append(source[i : i + 2])
                i += 2
            elif ch == '"':
                in_string = False
                out.append('"')
                i += 1
            else:
                out.append(ch)
                i += 1
            continue

        if ch == "-" and nxt == "-":
            in_line_comment = True
            out.append("  ")
            i += 2
            continue

        if ch == "/" and nxt == "-":
            block_depth = 1
            out.append("  ")
            i += 2
            continue

        if ch == '"':
            in_string = True
            out.append('"')
            i += 1
            continue

        if ch == "'":
            prev = source[i - 1] if i > 0 else ""
            if not (prev.isalnum() or prev in ("_", "'")):
                if i + 2 < n and source[i + 1] != "\\" and source[i + 1] != "\n" and source[i + 2] == "'":
                    out.append("   ")
                    i += 3
                    continue
                if i + 3 < n and source[i + 1] == "\\" and source[i + 3] == "'":
                    out.append("    ")
                    i += 4
                    continue

        out.append(ch)
        i += 1

    return "".join(out)


_MULTI_SYMS = ("=>", "↦", ":=", "@[", "->", "→", "←", "↔", "==", "!=", "<=", ">=")
_SINGLE_SYMS = frozenset("⟨⟩()[]{},:=|;")


def _tokenize_stripped_lean(cleaned: str) -> list[_Tok]:
    tokens: list[_Tok] = []
    n = len(cleaned)
    i = 0
    line = 1
    while i < n:
        ch = cleaned[i]
        if ch == "\n":
            line += 1
            i += 1
            continue
        if ch.isspace():
            i += 1
            continue
        if ch == '"':
            start = i
            start_line = line
            i += 1
            while i < n:
                c = cleaned[i]
                if c == "\n":
                    line += 1
                if c == "\\" and i + 1 < n:
                    if cleaned[i + 1] == "\n":
                        line += 1
                    i += 2
                    continue
                if c == '"':
                    raw_body = cleaned[start + 1 : i]
                    i += 1
                    tokens.append(_Tok("str", _decode_lean_string(raw_body), start_line, start))
                    break
                i += 1
            continue
        matched_sym = None
        for sym in _MULTI_SYMS:
            if cleaned.startswith(sym, i):
                matched_sym = sym
                break
        if matched_sym is not None:
            tokens.append(_Tok("sym", matched_sym, line, i))
            i += len(matched_sym)
            continue
        if ch in _SINGLE_SYMS:
            tokens.append(_Tok("sym", ch, line, i))
            i += 1
            continue
        if ch.isdigit():
            start = i
            while i < n and (cleaned[i].isdigit() or cleaned[i] == "_"):
                i += 1
            raw_num = cleaned[start:i].replace("_", "")
            if raw_num.isdigit():
                tokens.append(_Tok("int", int(raw_num), line, start))
            else:
                tokens.append(_Tok("ident", cleaned[start:i], line, start))
            continue
        start = i
        while i < n and not cleaned[i].isspace() and cleaned[i] not in _SINGLE_SYMS and cleaned[i] != '"':
            if cleaned.startswith((":=", "@[", "↦", "←"), i):
                break
            i += 1
        tokens.append(_Tok("ident", cleaned[start:i], line, start))
    return tokens


def _load_imported_edition_families(cleaned_source: str, root: Path) -> dict[str, dict[str, tuple[str, str]]]:
    """Load `@[legal_edition_family]` constructor -> `(law_id, edition)` maps from transitively imported modules + current file."""
    families: dict[str, dict[str, tuple[str, str]]] = {}
    sources_to_scan = [
        imp_clean
        for _, imp_clean in _collect_transitive_imported_modules(
            cleaned_source, root, include_kernel_direct=False
        )
        if "legal_edition_family" in imp_clean
    ]
    sources_to_scan.append(cleaned_source)

    pair_re = re.compile(
        r"\(\.([A-Za-z_][A-Za-z0-9_]*)\s*,\s*⟨\s*(?:⟨\s*\"([^\"]+)\"\s*,\s*\"([^\"]+)\"\s*⟩|([A-Za-z_][A-Za-z0-9_]*))"
    )
    ref_re = re.compile(r"let\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?::[^:=]+)?\s*:=\s*⟨\s*\"([^\"]+)\"\s*,\s*\"([^\"]+)\"\s*⟩")
    fam_re = re.compile(
        r"@\[[^\]]*legal_edition_family[^\]]*\]\s*def\s+([A-Za-z_][A-Za-z0-9_.]*)(.*?)(?=\n(?:@\[|def |abbrev |inductive |structure |theorem |example |end )|\Z)",
        flags=re.DOTALL,
    )
    for text in sources_to_scan:
        for fm in fam_re.finditer(text):
            fname = fm.group(1).rsplit(".", 1)[-1]
            body = fm.group(2)
            local_refs = {m.group(1): (m.group(2), m.group(3)) for m in ref_re.finditer(body)}
            inst_m = re.search(r"instrument\s*:=\s*\"([^\"]+)\"", body)
            default_inst = inst_m.group(1) if inst_m else ""
            ctor_map: dict[str, tuple[str, str]] = {}
            for pm in pair_re.finditer(body):
                ctor = pm.group(1)
                if pm.group(2) and pm.group(3):
                    ctor_map[ctor] = (pm.group(2), pm.group(3))
                elif pm.group(4) and pm.group(4) in local_refs:
                    ctor_map[ctor] = local_refs[pm.group(4)]
            # Also catch `.ctor, ⟨⟨instrument, "YYYY-MM-DD"⟩, ...⟩` where `instrument` is a local var
            var_pair_re = re.compile(
                r"\(\.([A-Za-z_][A-Za-z0-9_]*)\s*,\s*⟨\s*⟨\s*[A-Za-z_][A-Za-z0-9_]*\s*,\s*\"([^\"]+)\"\s*⟩"
            )
            if default_inst:
                for vm in var_pair_re.finditer(body):
                    ctor_map.setdefault(vm.group(1), (default_inst, vm.group(2)))
            if ctor_map:
                families[fname] = ctor_map
    return families


_BUILTIN_ENUM_CONSTRUCTORS: dict[str, list[str]] = {
    "Bool": ["false", "true"],
    "Option": ["none", "some"],
    "Sum": ["inl", "inr"],
    "Ordering": ["lt", "eq", "gt"],
    "FactStatus": ["established", "negated", "undetermined"],
}


def _qualified_decl_name(decl: dict[str, Any]) -> str:
    name = str(decl["name"])
    if name.startswith("_root_.") or not decl["namespace"]:
        return name.removeprefix("_root_.")
    return decl["namespace"] + "." + name


def _extract_inductive_constructors_from_decls(decls: list[dict[str, Any]]) -> dict[str, list[str]]:
    """Extract `{enum_name: [ctor_names]}` from parsed top-level `inductive` declarations."""
    result: dict[str, list[str]] = {}
    for d in decls:
        if d["kind"] != "inductive":
            continue
        dtoks: list[_Tok] = d["tokens"]
        full_name = _qualified_decl_name(d)
        # Find start of constructor list (`where` or first `|`)
        start_idx = 0
        for i, tk in enumerate(dtoks):
            if tk.kind == "ident" and tk.val == "where":
                start_idx = i + 1
                break
            if tk.kind == "sym" and tk.val == "|":
                start_idx = i
                break
        ctors: list[str] = []
        depth = 0
        i = start_idx
        while i < len(dtoks):
            tk = dtoks[i]
            if tk.kind == "sym" and tk.val in {"(", "[", "{", "⟨"}:
                depth += 1
            elif tk.kind == "sym" and tk.val in {")", "]", "}", "⟩"}:
                depth = max(0, depth - 1)
            elif depth == 0 and tk.kind == "ident" and tk.val == "deriving":
                break
            elif depth == 0 and tk.kind == "sym" and tk.val == "|":
                if i + 1 < len(dtoks) and dtoks[i + 1].kind == "ident":
                    ctors.append(str(dtoks[i + 1].val))
            i += 1
        if ctors:
            result[full_name] = ctors
    return result


def _expose_unambiguous_suffix_aliases(mapping: dict[str, Any]) -> None:
    """Expose dot-suffix aliases only when a suffix identifies a single entry across all keys."""
    aliases: dict[str, set[str]] = {}
    for name in list(mapping):
        suffix = name
        while "." in suffix:
            suffix = suffix.split(".", 1)[1]
            aliases.setdefault(suffix, set()).add(name)
    for alias, names in aliases.items():
        if len(names) == 1:
            mapping.setdefault(alias, mapping[next(iter(names))])


def _collect_transitive_imported_modules(
    cleaned_source: str,
    root: Path,
    *,
    include_kernel_direct: bool = True,
) -> list[tuple[str, str]]:
    """Return `(module_name, cleaned_text)` for imported modules in dependency-first topological order.

    Follows all transitive `CnLaw.Semantics.*` imports (and direct `CnLaw.Kernel.*` imports when requested).
    """
    visited: set[str] = set()
    ordered: list[tuple[str, str]] = []

    def _visit(mod: str, is_root_import: bool) -> None:
        if mod in visited:
            return
        if mod.startswith("CnLaw.Kernel.") and not (include_kernel_direct and is_root_import):
            return
        if not mod.startswith(("CnLaw.Semantics.", "CnLaw.Kernel.")):
            return
        visited.add(mod)
        imp_path = (root / Path(*mod.split("."))).with_suffix(".lean")
        if not imp_path.is_file():
            return
        imp_raw = imp_path.read_text(encoding="utf-8")
        imp_clean = strip_lean_comments_preserving_strings(imp_raw)
        if mod.startswith("CnLaw.Semantics."):
            for sub_imp in re.findall(r"^import\s+([A-Za-z0-9_.]+)", imp_clean, flags=re.MULTILINE):
                if sub_imp.startswith("CnLaw.Semantics."):
                    _visit(sub_imp, False)
        ordered.append((mod, imp_clean))

    for imp in re.findall(r"^import\s+([A-Za-z0-9_.]+)", cleaned_source, flags=re.MULTILINE):
        _visit(imp, True)
    return ordered


def _extract_opened_namespaces(decls: list[dict[str, Any]]) -> list[str]:
    """Collect `open <Namespace>` targets declared at top level in a file."""
    opened: list[str] = []
    for d in decls:
        if d["kind"] != "open":
            continue
        dtoks = d["tokens"]
        for tk in dtoks[1:]:
            if tk.kind == "ident":
                val = str(tk.val)
                if val in {"in", "hiding", "renaming"}:
                    break
                if val not in opened:
                    opened.append(val)
    return opened


def _collect_inductive_constructors(
    cleaned_source: str,
    local_decls: list[dict[str, Any]],
    root: Path,
) -> dict[str, list[str]]:
    """Collect enum constructor lists from builtins, transitively imported `CnLaw.Semantics.*` & `CnLaw.Kernel.*` files, and target file."""
    enum_ctors: dict[str, list[str]] = {k: list(v) for k, v in _BUILTIN_ENUM_CONSTRUCTORS.items()}
    for _, imp_clean in _collect_transitive_imported_modules(cleaned_source, root, include_kernel_direct=True):
        if "inductive " in imp_clean:
            imp_toks = _tokenize_stripped_lean(imp_clean)
            imp_decls = _split_top_level_decls(imp_toks, imp_clean)
            enum_ctors.update(_extract_inductive_constructors_from_decls(imp_decls))

    # Local declarations override imported names.
    enum_ctors.update(_extract_inductive_constructors_from_decls(local_decls))
    _expose_unambiguous_suffix_aliases(enum_ctors)
    return enum_ctors


def _resolve_name(
    name: str,
    namespace: str,
    symbols: dict[str, Any],
    opened_namespaces: list[str] | None = None,
) -> str:
    if name.startswith("_root_."):
        return name.removeprefix("_root_.")
    cur_ns = namespace
    while cur_ns:
        qualified = f"{cur_ns}.{name}"
        if qualified in symbols:
            return qualified
        cur_ns = cur_ns.rpartition(".")[0]
    if opened_namespaces:
        for open_ns in opened_namespaces:
            qualified = f"{open_ns}.{name}"
            if qualified in symbols:
                return qualified
    return name


def _extract_list_element_type_from_sig(sig_toks: list[_Tok]) -> str | None:
    """Find `<T>` in `List <T>` inside a declaration type signature."""
    for i, tk in enumerate(sig_toks):
        if tk.kind == "ident" and str(tk.val) in {"List", "_root_.List"}:
            j = i + 1
            while j < len(sig_toks) and sig_toks[j].kind == "sym" and sig_toks[j].val == "(":
                j += 1
            if j < len(sig_toks) and sig_toks[j].kind == "ident":
                return str(sig_toks[j].val)
    return None


def _extract_expected_list_literal_len(body_toks: list[_Tok]) -> int | None:
    """Count top-level elements of the last `[...]` list literal in a LegalModel body when it holds enum ctors."""
    best: int | None = None
    i = 0
    n = len(body_toks)
    while i < n:
        if body_toks[i].kind == "sym" and body_toks[i].val == "[":
            depth = 1
            k = i + 1
            items = 0
            has_ctor = False
            has_str = False
            cur_has_tok = False
            while k < n and depth > 0:
                tk = body_toks[k]
                if tk.kind == "sym" and tk.val in {"[", "(", "{", "⟨"}:
                    depth += 1
                    cur_has_tok = True
                elif tk.kind == "sym" and tk.val in {"]", ")", "}", "⟩"}:
                    depth -= 1
                    if depth == 0 and cur_has_tok:
                        items += 1
                elif depth == 1 and tk.kind == "sym" and tk.val == ",":
                    if cur_has_tok:
                        items += 1
                        cur_has_tok = False
                elif depth == 1:
                    cur_has_tok = True
                    if tk.kind == "str":
                        has_str = True
                    elif tk.kind == "ident" and (str(tk.val).startswith(".") or "." in str(tk.val)):
                        if str(tk.val) not in {".literal", ".relatedProvision", ".companionNorm", ".authoritativeInterpretation", ".historicalText"}:
                            has_ctor = True
                k += 1
            if depth == 0 and has_ctor and not has_str and items >= 1:
                best = items
            i = k
            continue
        i += 1
    return best


def _extract_decode_rhs_tokens(body_toks: list[_Tok], start_idx: int) -> list[_Tok]:
    """Extract tokens of a `decode` field expression until the next sibling field or enclosing delimiter."""
    rhs: list[_Tok] = []
    depth = 0
    k = start_idx
    n = len(body_toks)
    while k < n:
        tk = body_toks[k]
        if tk.kind == "sym" and tk.val in {"(", "[", "{", "⟨"}:
            depth += 1
            rhs.append(tk)
            k += 1
            continue
        if tk.kind == "sym" and tk.val in {")", "]", "}", "⟩"}:
            if depth == 0:
                break
            depth -= 1
            rhs.append(tk)
            k += 1
            continue
        if depth == 0 and tk.kind == "sym" and tk.val == ",":
            break
        if (
            depth == 0
            and k > start_idx
            and tk.kind == "ident"
            and tk.line > body_toks[k - 1].line
            and k + 1 < n
            and body_toks[k + 1].val == ":="
            and str(tk.val)
            in {
                "relation",
                "actor",
                "focus",
                "prerequisites",
                "exceptions",
                "territorialScope",
                "proceduralTiming",
                "quantityConstraint",
                "auditModelOmissions",
                "joinPrintedLines",
                "recordSeparators",
                "introductionSuffix",
                "paragraphRelations",
                "wrongActors",
                "wrongStatements",
            }
        ):
            break
        rhs.append(tk)
        k += 1
    return rhs


_PATTERN_CONSTRUCTOR_IDENTS = frozenset(
    {"some", "none", "true", "false", "nil", "cons", "ok", "error", "inl", "inr", "unit", "mk"}
)
_INFIX_OR_CONTINUATION_VALS = frozenset(
    {"|", "else", "then", "with", "where", "++", "&&", "||", "==", "!=", "<=", ">=", "+", "-", "*", "/", "<|>", ">>=", "|>", "->", "→"}
)
_STMT_START_IDENTS = frozenset({"let", "have", "return", "guard", "if", "match", "pure", "unless", "for"})


def _compute_line_starts(cleaned: str) -> list[int]:
    line_starts = [0]
    pos = 0
    while True:
        nxt = cleaned.find("\n", pos)
        if nxt < 0:
            break
        line_starts.append(nxt + 1)
        pos = nxt + 1
    return line_starts


def _extract_pattern_bound_vars(pat_toks: list[_Tok]) -> set[str]:
    """Extract variable names introduced by a Lean 4 binder/pattern token slice (excluding constructors, types, `_`)."""
    bound: set[str] = set()
    in_type = False
    type_depth = 0
    for idx, tk in enumerate(pat_toks):
        if tk.kind == "sym":
            if tk.val == ":":
                in_type = True
                type_depth = 0
                continue
            if in_type:
                if tk.val in {"(", "[", "{", "⟨"}:
                    type_depth += 1
                elif tk.val in {")", "]", "}", "⟩"}:
                    if type_depth == 0:
                        in_type = False
                    else:
                        type_depth -= 1
                elif tk.val == "," and type_depth == 0:
                    in_type = False
            continue
        if in_type or tk.kind != "ident":
            continue
        val = str(tk.val)
        if (
            val in {"_", "mut", "rec"}
            or val in _PATTERN_CONSTRUCTOR_IDENTS
            or val.startswith(".")
            or "." in val
            or (val and val[0].isupper())
        ):
            continue
        bound.add(val)
    return bound


def _parse_let_lhs(lhs_toks: list[_Tok], is_rec: bool) -> tuple[set[str], set[str], bool]:
    """Return `(bound_in_rest, bound_in_rhs, is_wildcard_discard)` for tokens between `let`/`have` and `:=`/`←`."""
    toks = list(lhs_toks)
    if toks and toks[0].kind == "ident" and toks[0].val == "mut":
        toks = toks[1:]
    if not toks:
        return set(), set(), False
    if len(toks) == 1 and toks[0].kind == "ident" and toks[0].val == "_":
        return set(), set(), True

    # Destructuring pattern (`let [a, b] := ...`, `let ⟨a, b⟩ := ...`, `let (a, b) := ...`)
    if toks[0].kind == "sym" and toks[0].val in {"[", "⟨", "("}:
        pvars = _extract_pattern_bound_vars(toks)
        return pvars, (set(pvars) if is_rec else set()), False

    # Simple or function binder (`let x [: T] := ...` or `let f (a : T) b [: R] := ...`)
    if toks[0].kind == "ident":
        head = str(toks[0].val)
        bound_in_rest = set() if head == "_" else {head}
        # Split off optional return type `: R` at depth 0
        param_toks: list[_Tok] = []
        depth = 0
        for tk in toks[1:]:
            if tk.kind == "sym" and tk.val in {"(", "[", "{", "⟨"}:
                depth += 1
            elif tk.kind == "sym" and tk.val in {")", "]", "}", "⟩"}:
                depth = max(0, depth - 1)
            elif depth == 0 and tk.kind == "sym" and tk.val == ":":
                break
            param_toks.append(tk)
        bound_in_rhs = _extract_pattern_bound_vars(param_toks)
        if is_rec:
            bound_in_rhs |= bound_in_rest
        return bound_in_rest, bound_in_rhs, (head == "_" and not param_toks)

    pvars = _extract_pattern_bound_vars(toks)
    return pvars, (set(pvars) if is_rec else set()), False


def _find_matching_delim(toks: list[_Tok], open_idx: int) -> int:
    pairs = {"(": ")", "[": "]", "{": "}", "⟨": "⟩"}
    open_sym = str(toks[open_idx].val)
    close_sym = pairs[open_sym]
    depth = 1
    k = open_idx + 1
    while k < len(toks):
        if toks[k].kind == "sym":
            if toks[k].val == open_sym:
                depth += 1
            elif toks[k].val == close_sym:
                depth -= 1
                if depth == 0:
                    return k
        k += 1
    return len(toks)


def _split_top_level_bars(
    toks: list[_Tok],
    *,
    line_starts: list[int] | None = None,
) -> tuple[list[list[_Tok]], bool]:
    """Split a token slice at outer depth-0 `|` symbols while preserving nested `match`/`fun |` arms.

    Uses Lean 4 column indentation when `line_starts` is available so indented inner `|` arms stay
    inside the enclosing outer arm. When an unparenthesized nested `match`/`fun |` cannot be cleanly
    delimited by indentation (e.g. single-line nested `match`), sets `nested_bar_ambiguous = True`.
    """
    def _col(tk: _Tok) -> int:
        if line_starts is not None and 1 <= tk.line <= len(line_starts):
            return tk.offset - line_starts[tk.line - 1]
        return 0

    arms: list[list[_Tok]] = []
    cur: list[_Tok] = []
    depth = 0
    outer_bar_col: int | None = None
    in_nested_match = False
    nested_match_line = -1
    nested_match_col = -1
    nested_bar_ambiguous = False
    n = len(toks)
    for idx, tk in enumerate(toks):
        if tk.kind == "sym" and tk.val in {"(", "[", "{", "⟨"}:
            depth += 1
            cur.append(tk)
            continue
        if tk.kind == "sym" and tk.val in {")", "]", "}", "⟩"}:
            depth = max(0, depth - 1)
            cur.append(tk)
            continue
        if depth == 0:
            if tk.kind == "ident" and (
                tk.val == "match"
                or (tk.val in {"fun", "λ"} and idx + 1 < n and toks[idx + 1].kind == "sym" and toks[idx + 1].val == "|")
            ):
                if cur or arms:
                    in_nested_match = True
                    nested_match_line = tk.line
                    nested_match_col = _col(tk)
                cur.append(tk)
                continue
            if tk.kind == "sym" and tk.val == "|":
                if outer_bar_col is None and line_starts is not None:
                    outer_bar_col = _col(tk)
                if in_nested_match:
                    if line_starts is not None and outer_bar_col is not None and tk.line > nested_match_line:
                        if _col(tk) > outer_bar_col or (
                            nested_match_col < outer_bar_col and _col(tk) >= nested_match_col
                        ):
                            # Clearly belongs to the indented inner `match`/`fun |` arm (including when the
                            # outer `|` appeared inline after `fun |` or `match ... with |`).
                            cur.append(tk)
                            continue
                        # Dedented back to outer `|` column: closes inner match and starts next outer arm.
                        in_nested_match = False
                    else:
                        # Same-line (or unknown-column) `|` inside unparenthesized nested `match`/`fun |`:
                        # keep inside current arm and flag layout ambiguity so we never falsely pass.
                        nested_bar_ambiguous = True
                        cur.append(tk)
                        continue
                if cur:
                    arms.append(cur)
                    cur = []
                continue
        cur.append(tk)
    if cur:
        arms.append(cur)
    return arms, nested_bar_ambiguous


def _analyze_param_dependency(
    param_names: set[str],
    toks: list[_Tok],
    *,
    line_starts: list[int] | None = None,
) -> tuple[str, str]:
    """Scope-aware dependency analysis of `toks` on `param_names`.

    Returns `(verdict, reason)` where `verdict` is:
    - `"used"`: reliably references an unshadowed outer parameter in `param_names`
    - `"unused"`: reliably never references any unshadowed outer parameter (constant/shadowed decoder)
    - `"ambiguous"`: complex shadowing or tactic/layout construct cannot be reliably disambiguated
    """
    if not param_names:
        return "unused", "no named input parameter"

    def _col(tk: _Tok) -> int:
        if line_starts is not None and 1 <= tk.line <= len(line_starts):
            return tk.offset - line_starts[tk.line - 1]
        return 0

    def _walk(slice_toks: list[_Tok], active: frozenset[str]) -> tuple[str, str]:
        if not active or not slice_toks:
            return "unused", ""
        cur_active = set(active)
        ambiguous_reason = ""
        i = 0
        n = len(slice_toks)
        while i < n:
            tk = slice_toks[i]

            # Delimited subexpression: inner bindings do NOT leak past the closing delimiter.
            if tk.kind == "sym" and tk.val in {"(", "[", "{", "⟨"}:
                close_i = _find_matching_delim(slice_toks, i)
                sub_verdict, sub_reason = _walk(slice_toks[i + 1 : close_i], frozenset(cur_active))
                if sub_verdict == "used":
                    return "used", ""
                if sub_verdict == "ambiguous" and not ambiguous_reason:
                    ambiguous_reason = sub_reason
                i = close_i + 1
                continue

            # Tactic block (`by ...`): local context can be mutated arbitrarily; do not falsely certify.
            if tk.kind == "ident" and tk.val == "by":
                tactic_toks = slice_toks[i + 1 :]
                if any(
                    t.kind == "ident" and str(t.val).split(".", 1)[0] in cur_active
                    for t in tactic_toks
                ):
                    ambiguous_reason = (
                        "tactic block (`by`) references outer parameter name; cannot statically verify dependency"
                    )
                break

            # `let` / `have` binding: RHS sees outer scope (except function args / `let rec`), rest sees shadowed scope.
            if tk.kind == "ident" and tk.val in {"let", "have"}:
                is_rec = tk.val == "let" and i + 1 < n and slice_toks[i + 1].kind == "ident" and slice_toks[i + 1].val == "rec"
                lhs_start = i + 2 if is_rec else i + 1
                depth = 0
                op_idx: int | None = None
                for k in range(lhs_start, n):
                    kt = slice_toks[k]
                    if kt.kind == "sym" and kt.val in {"(", "[", "{", "⟨"}:
                        depth += 1
                    elif kt.kind == "sym" and kt.val in {")", "]", "}", "⟩"}:
                        depth = max(0, depth - 1)
                    elif depth == 0 and kt.kind == "sym" and kt.val in {":=", "←"}:
                        op_idx = k
                        break
                if op_idx is None:
                    if any(
                        t.kind == "ident" and str(t.val).split(".", 1)[0] in cur_active
                        for t in slice_toks[lhs_start:]
                    ):
                        ambiguous_reason = f"incomplete `{tk.val}` binding without `:=`/`←`"
                    break

                lhs_toks = slice_toks[lhs_start:op_idx]
                bound_in_rest, bound_in_rhs, is_wildcard_discard = _parse_let_lhs(lhs_toks, is_rec)

                # Locate boundary between RHS and continuation `<rest>`
                let_col = _col(tk)
                depth = 0
                rhs_end = n
                rest_start = n
                clean_boundary = False
                for k in range(op_idx + 1, n):
                    kt = slice_toks[k]
                    if kt.kind == "sym" and kt.val in {"(", "[", "{", "⟨"}:
                        depth += 1
                    elif kt.kind == "sym" and kt.val in {")", "]", "}", "⟩"}:
                        depth = max(0, depth - 1)
                    elif depth == 0 and kt.kind == "sym" and kt.val == ";":
                        rhs_end = k
                        rest_start = k + 1
                        clean_boundary = True
                        break
                    elif depth == 0 and k > op_idx + 1 and kt.line > slice_toks[k - 1].line:
                        if line_starts is not None:
                            if _col(kt) <= let_col and str(kt.val) not in _INFIX_OR_CONTINUATION_VALS:
                                rhs_end = k
                                rest_start = k
                                clean_boundary = True
                                break
                        elif kt.kind == "ident" and str(kt.val) in _STMT_START_IDENTS:
                            rhs_end = k
                            rest_start = k
                            clean_boundary = True
                            break

                rhs_toks = slice_toks[op_idx + 1 : rhs_end]
                shadowed_now = bound_in_rest & cur_active

                if is_wildcard_discard:
                    op_val = str(slice_toks[op_idx].val)
                    if op_val == ":=":
                        # Pure `let _ := <rhs>; <body>` / `have _ := <rhs>; <body>` discards `<rhs>`
                        # without affecting control flow or the return value; judge dependency solely
                        # from the continuation `<body>`.
                        pass
                    else:
                        # Monadic bind `let _ ← <rhs>; <body>` can short-circuit (e.g. `Option.none`),
                        # so `<rhs>` genuinely affects the output.
                        sub_v, sub_r = _walk(rhs_toks, frozenset(cur_active - bound_in_rhs))
                        if sub_v == "used":
                            return "used", ""
                        if sub_v == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sub_r
                else:
                    # Guard against layout-ambiguous multiline shadowed `let`:
                    # e.g. `let text := foo\n    bar text` with no `;` and deeper indent.
                    rhs_active = frozenset(cur_active - bound_in_rhs)
                    if shadowed_now and rhs_toks and not clean_boundary and any(t.line > tk.line for t in rhs_toks):
                        same_line_rhs = [t for t in rhs_toks if t.line == tk.line]
                        later_line_rhs = [t for t in rhs_toks if t.line > tk.line]
                        sv1, sr1 = _walk(same_line_rhs, rhs_active)
                        if sv1 == "used":
                            return "used", ""
                        if sv1 == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sr1
                        if any(
                            t.kind == "ident" and str(t.val).split(".", 1)[0] in shadowed_now
                            for t in later_line_rhs
                        ):
                            ambiguous_reason = (
                                f"multiline shadowed `{tk.val}` binding for {sorted(shadowed_now)} "
                                "without explicit `;` separator cannot be reliably disambiguated"
                            )
                        else:
                            sv2, sr2 = _walk(later_line_rhs, rhs_active)
                            if sv2 == "used":
                                return "used", ""
                            if sv2 == "ambiguous" and not ambiguous_reason:
                                ambiguous_reason = sr2
                    else:
                        sub_v, sub_r = _walk(rhs_toks, rhs_active)
                        if sub_v == "used":
                            return "used", ""
                        if sub_v == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sub_r

                cur_active -= bound_in_rest
                i = rest_start
                continue

            # Inner lambda `fun ... => ...` or `fun | pat => ...`
            if tk.kind == "ident" and tk.val in {"fun", "λ"}:
                if i + 1 < n and slice_toks[i + 1].kind == "sym" and slice_toks[i + 1].val == "|":
                    arms, nested_ambig = _split_top_level_bars(slice_toks[i + 1 :], line_starts=line_starts)
                    if nested_ambig and not ambiguous_reason:
                        ambiguous_reason = "unparenthesized nested `match`/`fun |` inside pattern lambda"
                    for arm in arms:
                        arrow_idx = next(
                            (idx for idx, t in enumerate(arm) if t.kind == "sym" and t.val in {"=>", "↦"}), None
                        )
                        if arrow_idx is None:
                            continue
                        pat_vars = _extract_pattern_bound_vars(arm[:arrow_idx])
                        sub_v, sub_r = _walk(arm[arrow_idx + 1 :], frozenset(cur_active - pat_vars))
                        if sub_v == "used":
                            return "used", ""
                        if sub_v == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sub_r
                    break
                depth = 0
                arrow_idx = None
                for k in range(i + 1, n):
                    kt = slice_toks[k]
                    if kt.kind == "sym" and kt.val in {"(", "[", "{", "⟨"}:
                        depth += 1
                    elif kt.kind == "sym" and kt.val in {")", "]", "}", "⟩"}:
                        depth = max(0, depth - 1)
                    elif depth == 0 and kt.kind == "sym" and kt.val in {"=>", "↦"}:
                        arrow_idx = k
                        break
                if arrow_idx is not None:
                    lam_vars = _extract_pattern_bound_vars(slice_toks[i + 1 : arrow_idx])
                    sub_v, sub_r = _walk(slice_toks[arrow_idx + 1 :], frozenset(cur_active - lam_vars))
                    if sub_v == "used":
                        return "used", ""
                    if sub_v == "ambiguous" and not ambiguous_reason:
                        ambiguous_reason = sub_r
                break

            # `match <scrutinees> with | pat => body ...`
            if tk.kind == "ident" and tk.val == "match":
                depth = 0
                with_idx = None
                for k in range(i + 1, n):
                    kt = slice_toks[k]
                    if kt.kind == "sym" and kt.val in {"(", "[", "{", "⟨"}:
                        depth += 1
                    elif kt.kind == "sym" and kt.val in {")", "]", "}", "⟩"}:
                        depth = max(0, depth - 1)
                    elif depth == 0 and kt.kind == "ident" and kt.val == "with":
                        with_idx = k
                        break
                if with_idx is not None:
                    sv, sr = _walk(slice_toks[i + 1 : with_idx], frozenset(cur_active))
                    if sv == "used":
                        return "used", ""
                    if sv == "ambiguous" and not ambiguous_reason:
                        ambiguous_reason = sr
                    arms, nested_ambig = _split_top_level_bars(slice_toks[with_idx + 1 :], line_starts=line_starts)
                    if nested_ambig and not ambiguous_reason:
                        ambiguous_reason = "unparenthesized nested `match`/`fun |` inside `match` arm"
                    for arm in arms:
                        arrow_idx = next(
                            (idx for idx, t in enumerate(arm) if t.kind == "sym" and t.val in {"=>", "↦"}), None
                        )
                        if arrow_idx is None:
                            continue
                        pat_vars = _extract_pattern_bound_vars(arm[:arrow_idx])
                        sv2, sr2 = _walk(arm[arrow_idx + 1 :], frozenset(cur_active - pat_vars))
                        if sv2 == "used":
                            return "used", ""
                        if sv2 == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sr2
                break

            # `if [let pat := scrut | h : cond | cond] then t_branch else e_branch`
            if tk.kind == "ident" and tk.val == "if":
                depth = 0
                if_depth = 0
                then_idx = None
                else_idx = None
                for k in range(i + 1, n):
                    kt = slice_toks[k]
                    if kt.kind == "sym" and kt.val in {"(", "[", "{", "⟨"}:
                        depth += 1
                    elif kt.kind == "sym" and kt.val in {")", "]", "}", "⟩"}:
                        depth = max(0, depth - 1)
                    elif depth == 0 and kt.kind == "ident":
                        if kt.val == "if":
                            if_depth += 1
                        elif kt.val == "then" and if_depth == 0 and then_idx is None:
                            then_idx = k
                        elif kt.val == "else":
                            if if_depth == 0:
                                else_idx = k
                                break
                            if_depth -= 1
                if then_idx is not None:
                    cond_toks = slice_toks[i + 1 : then_idx]
                    t_branch = slice_toks[then_idx + 1 : else_idx] if else_idx is not None else slice_toks[then_idx + 1 :]
                    e_branch = slice_toks[else_idx + 1 :] if else_idx is not None else []
                    t_bound: set[str] = set()
                    if cond_toks and cond_toks[0].kind == "ident" and cond_toks[0].val == "let":
                        eq_idx = next((idx for idx, t in enumerate(cond_toks) if t.val == ":="), None)
                        if eq_idx is not None:
                            t_bound = _extract_pattern_bound_vars(cond_toks[1:eq_idx])
                            cond_eval = cond_toks[eq_idx + 1 :]
                        else:
                            cond_eval = cond_toks[1:]
                    elif len(cond_toks) >= 2 and cond_toks[0].kind == "ident" and cond_toks[1].val == ":":
                        t_bound = {str(cond_toks[0].val)}
                        cond_eval = cond_toks[2:]
                    else:
                        cond_eval = cond_toks
                    for branch_toks, branch_active in (
                        (cond_eval, frozenset(cur_active)),
                        (t_branch, frozenset(cur_active - t_bound)),
                        (e_branch, frozenset(cur_active)),
                    ):
                        sv, sr = _walk(branch_toks, branch_active)
                        if sv == "used":
                            return "used", ""
                        if sv == "ambiguous" and not ambiguous_reason:
                            ambiguous_reason = sr
                    break

            # Skip record field label `<field> :=` inside `{ ... }`
            if tk.kind == "ident" and i + 1 < n and slice_toks[i + 1].kind == "sym" and slice_toks[i + 1].val == ":=":
                i += 2
                continue

            # Genuine identifier reference
            if tk.kind == "ident":
                val = str(tk.val)
                stem = val.split(".", 1)[0]
                if stem in cur_active:
                    return "used", ""

            i += 1

        if ambiguous_reason:
            return "ambiguous", ambiguous_reason
        return "unused", "no unshadowed reference to input parameter"

    return _walk(toks, frozenset(param_names))


def _param_used_in_tokens(
    param_names: set[str],
    toks: list[_Tok],
    *,
    line_starts: list[int] | None = None,
) -> bool:
    """Return True if any parameter name in `param_names` is genuinely referenced (ignoring shadowed bindings & `let _ := param`)."""
    verdict, _ = _analyze_param_dependency(param_names, toks, line_starts=line_starts)
    return verdict == "used"


def _unwrap_outer_parens(toks: list[_Tok]) -> list[_Tok]:
    """Strip balanced outer `(...)` pairs around an expression token slice."""
    cur = toks
    while len(cur) >= 2 and cur[0].kind == "sym" and cur[0].val == "(" and cur[-1].kind == "sym" and cur[-1].val == ")":
        depth = 0
        wraps_all = True
        for idx, tk in enumerate(cur):
            if tk.kind == "sym" and tk.val == "(":
                depth += 1
            elif tk.kind == "sym" and tk.val == ")":
                depth -= 1
                if depth == 0 and idx < len(cur) - 1:
                    wraps_all = False
                    break
        if wraps_all and depth == 0:
            cur = cur[1:-1]
        else:
            break
    return cur


def _constant_pattern_decoder(
    rhs: list[_Tok],
    *,
    line_starts: list[int] | None = None,
) -> tuple[str, str]:
    """Return `("constant" | "non_constant" | "ambiguous", reason)` for simple pattern-matching `fun | ...` decoders."""
    arms, nested_ambig = _split_top_level_bars(rhs[1:], line_starts=line_starts)
    reference = None
    saw_ambiguous = (
        "unparenthesized nested `match`/`fun |` inside pattern lambda"
        if nested_ambig
        else ""
    )
    for idx, branch in enumerate(arms):
        last = idx == len(arms) - 1
        if len(branch) < 3 or branch[1].kind != "sym" or branch[1].val not in {"=>", "↦"}:
            return ("ambiguous", saw_ambiguous) if saw_ambiguous else ("non_constant", "")
        pattern, body = branch[0], branch[2:]
        if last:
            if pattern.kind != "ident" or "." in str(pattern.val):
                return ("ambiguous", saw_ambiguous) if saw_ambiguous else ("non_constant", "")
            if pattern.val != "_":
                verdict, reason = _analyze_param_dependency({str(pattern.val)}, body, line_starts=line_starts)
                if verdict == "used":
                    return "non_constant", ""
                if verdict == "ambiguous" and not saw_ambiguous:
                    saw_ambiguous = reason
        elif pattern.kind not in {"str", "int"}:
            return ("ambiguous", saw_ambiguous) if saw_ambiguous else ("non_constant", "")
        tokens = [(t.kind, t.val) for t in body]
        if reference is not None and tokens != reference:
            return ("ambiguous", saw_ambiguous) if saw_ambiguous else ("non_constant", "")
        reference = tokens
    if saw_ambiguous:
        return "ambiguous", saw_ambiguous
    if reference is not None:
        return "constant", "all pattern branches return an identical value without reading input"
    return "non_constant", ""


def _detect_constant_projection_decode(
    body_toks: list[_Tok],
    decl_name: str,
    *,
    line_starts: list[int] | None = None,
) -> dict[str, Any] | None:
    """Detect input-ignoring / shadowed-constant `decode` definitions inside a `@[norm_projection]` declaration.

    Returns a dict with `severity` (`"error"` for `constant_projection_decode`, `"warning"` for
    `decode_dependency_needs_review` when complex shadowing/tactics cannot be reliably disambiguated),
    or `None` when genuine input dependency is verified.
    """
    n = len(body_toks)
    for i, tk in enumerate(body_toks):
        if tk.kind != "ident" or tk.val != "decode":
            continue
        # Case 1: `decode := <expr>`
        if i + 1 < n and body_toks[i + 1].val == ":=":
            rhs = _unwrap_outer_parens(_extract_decode_rhs_tokens(body_toks, i + 2))
            if not rhs:
                continue
            head = str(rhs[0].val) if rhs[0].kind == "ident" else ""
            if head in {"Function.const", "const"}:
                return {
                    "severity": "error",
                    "code": "constant_projection_decode",
                    "line": tk.line,
                    "declaration": decl_name,
                    "message": (
                        f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` uses constant `{head}` "
                        "and ignores its input parameter. Inspect the input text/record via `mapping.decode`, "
                        "`decodeExact`, `decodeWrapped`, `decodeStripped`, or an explicit predicate on the parameter."
                    ),
                }
            if head in {"fun", "λ"}:
                if len(rhs) > 1 and rhs[1].kind == "sym" and rhs[1].val == "|":
                    pat_verdict, pat_reason = _constant_pattern_decoder(rhs, line_starts=line_starts)
                    if pat_verdict == "constant":
                        return {
                            "severity": "error",
                            "code": "constant_projection_decode",
                            "line": tk.line,
                            "declaration": decl_name,
                            "message": (
                                f"Line {tk.line} (`{decl_name}`): `decode` returns the same result for every input. "
                                "Inspect the input text/record or use `mapping.decode`."
                            ),
                        }
                    if pat_verdict == "ambiguous":
                        return {
                            "severity": "warning",
                            "code": "decode_dependency_needs_review",
                            "line": tk.line,
                            "declaration": decl_name,
                            "message": (
                                f"Line {tk.line} (`{decl_name}`): `decode` input dependency requires manual review "
                                f"({pat_reason})."
                            ),
                        }
                    continue

                arrow_idx = next(
                    (idx for idx, t in enumerate(rhs) if t.kind == "sym" and t.val in {"=>", "↦"}), None
                )
                if arrow_idx is None:
                    continue
                binder_toks = rhs[1:arrow_idx]
                lambda_body = rhs[arrow_idx + 1 :]
                params: list[str] = []
                p_depth = 0
                in_type = False
                for bt in binder_toks:
                    if bt.kind == "sym" and bt.val in {"(", "{", "["}:
                        p_depth += 1
                        in_type = False
                    elif bt.kind == "sym" and bt.val in {")", "}", "]"}:
                        p_depth = max(0, p_depth - 1)
                        in_type = False
                    elif bt.kind == "sym" and bt.val == ":":
                        in_type = True
                    elif not in_type and bt.kind == "ident":
                        params.append(str(bt.val))
                named_params = {p for p in params if p != "_"}
                if not named_params:
                    verdict, reason = "unused", "wildcard-only parameter"
                else:
                    verdict, reason = _analyze_param_dependency(
                        named_params, lambda_body, line_starts=line_starts
                    )
                if verdict == "unused":
                    return {
                        "severity": "error",
                        "code": "constant_projection_decode",
                        "line": tk.line,
                        "declaration": decl_name,
                        "message": (
                            f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` lambda ignores its "
                            "input parameter (tautological or shadowed constant decoder). Inspect the input text/record via "
                            "`mapping.decode`, `decodeExact`, `decodeWrapped`, `decodeStripped`, or an explicit predicate."
                        ),
                    }
                if verdict == "ambiguous":
                    return {
                        "severity": "warning",
                        "code": "decode_dependency_needs_review",
                        "line": tk.line,
                        "declaration": decl_name,
                        "message": (
                            f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` input dependency "
                            f"requires manual review ({reason})."
                        ),
                    }
            # Direct `decode := some <model>.expected` (without inspecting input)
            if head == "some" and any(
                t.kind == "ident" and str(t.val).endswith(".expected") for t in rhs[1:]
            ):
                return {
                    "severity": "error",
                    "code": "constant_projection_decode",
                    "line": tk.line,
                    "declaration": decl_name,
                    "message": (
                        f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` returns `*.expected` directly "
                        "without inspecting its input parameter."
                    ),
                }
        # Case 2: `where`-block equation `decode _ := ...` or `decode x := ...` or `decode (x : String) := ...`
        elif i + 2 < n:
            assign_idx: int | None = None
            binder_toks: list[_Tok] = []
            for j in range(i + 1, min(n, i + 10)):
                if body_toks[j].val == ":=":
                    assign_idx = j
                    break
                if body_toks[j].line != tk.line:
                    break
                binder_toks.append(body_toks[j])
            if assign_idx is not None and binder_toks:
                params = []
                in_type = False
                for bt in binder_toks:
                    if bt.kind == "sym" and bt.val in {"(", "{", "["}:
                        in_type = False
                    elif bt.kind == "sym" and bt.val in {")", "}", "]"}:
                        in_type = False
                    elif bt.kind == "sym" and bt.val == ":":
                        in_type = True
                    elif not in_type and bt.kind == "ident":
                        params.append(str(bt.val))
                if params:
                    rhs = _extract_decode_rhs_tokens(body_toks, assign_idx + 1)
                    named_params = {p for p in params if p != "_"}
                    if not named_params:
                        verdict, reason = "unused", "wildcard-only parameter"
                    else:
                        verdict, reason = _analyze_param_dependency(
                            named_params, rhs, line_starts=line_starts
                        )
                    if verdict == "unused":
                        return {
                            "severity": "error",
                            "code": "constant_projection_decode",
                            "line": tk.line,
                            "declaration": decl_name,
                            "message": (
                                f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` equation ignores its "
                                "input parameter (tautological or shadowed constant decoder). Inspect the input text/record via "
                                "`mapping.decode`, `decodeExact`, `decodeWrapped`, `decodeStripped`, or an explicit predicate."
                            ),
                        }
                    if verdict == "ambiguous":
                        return {
                            "severity": "warning",
                            "code": "decode_dependency_needs_review",
                            "line": tk.line,
                            "declaration": decl_name,
                            "message": (
                                f"Line {tk.line} (`{decl_name}`): `@[norm_projection]` `decode` equation input "
                                f"dependency requires manual review ({reason})."
                            ),
                        }
    return None


def _split_top_level_decls(tokens: list[_Tok], cleaned: str) -> list[dict[str, Any]]:
    """Split stripped token stream into top-level Lean declarations with attributes."""
    line_starts = [0]
    pos = 0
    while True:
        nxt = cleaned.find("\n", pos)
        if nxt < 0:
            break
        line_starts.append(nxt + 1)
        pos = nxt + 1

    def is_col_zero(tok: _Tok) -> bool:
        ls = line_starts[tok.line - 1]
        return all(c == " " for c in cleaned[ls : tok.offset]) and (tok.offset == ls)

    decl_kws = {
        "def",
        "abbrev",
        "theorem",
        "lemma",
        "example",
        "structure",
        "inductive",
        "class",
        "instance",
        "axiom",
        "opaque",
        "namespace",
        "end",
        "section",
        "open",
        "import",
        "attribute",
        "set_option",
    }
    starts: list[tuple[int, list[str], str, str, int]] = []
    i = 0
    n = len(tokens)
    while i < n:
        tok = tokens[i]
        if not is_col_zero(tok):
            i += 1
            continue
        attrs: list[str] = []
        start_idx = i
        j = i
        while j < n and tokens[j].kind == "sym" and tokens[j].val == "@[":
            j += 1
            depth = 1
            while j < n and depth > 0:
                if tokens[j].kind == "sym" and tokens[j].val in ("[", "@["):
                    depth += 1
                elif tokens[j].kind == "sym" and tokens[j].val == "]":
                    depth -= 1
                elif tokens[j].kind == "ident":
                    attrs.append(str(tokens[j].val))
                j += 1
        while j < n and tokens[j].kind == "ident" and tokens[j].val in {
            "private",
            "protected",
            "noncomputable",
            "partial",
            "unsafe",
            "scoped",
            "local",
        }:
            j += 1
        if j < n and tokens[j].kind == "ident" and (
            tokens[j].val in decl_kws or str(tokens[j].val).startswith("#")
        ):
            kw = str(tokens[j].val)
            name = (
                str(tokens[j + 1].val)
                if (j + 1 < n and tokens[j + 1].kind == "ident" and kw not in {"example", "open", "import"})
                else f"<{kw}@L{tokens[start_idx].line}>"
            )
            starts.append((start_idx, attrs, kw, name, tokens[start_idx].line))
            i = j + 1
            continue
        i += 1

    decls: list[dict[str, Any]] = []
    scopes: list[str] = []
    for idx, (s_idx, attrs, kw, name, s_line) in enumerate(starts):
        if kw in {"namespace", "section"}:
            scopes.append(name if kw == "namespace" else "")
        elif kw == "end" and scopes:
            scopes.pop()
        e_idx = starts[idx + 1][0] if idx + 1 < len(starts) else n
        decls.append(
            {
                "attrs": attrs,
                "kind": kw,
                "name": name,
                "line": s_line,
                "namespace": ".".join(scope for scope in scopes if scope),
                "tokens": tokens[s_idx:e_idx],
            }
        )
    return decls


def _parse_article_from_tokens(
    toks: list[_Tok], idx: int, legacy_warnings: list[dict[str, Any]]
) -> tuple[tuple[int | str, int, str] | None, int]:
    """Parse an `ArticleId` expression starting at `toks[idx]`."""
    n = len(toks)
    if idx >= n:
        return None, idx
    tok = toks[idx]
    if tok.kind == "sym" and tok.val == "(":
        inner, nxt = _parse_article_from_tokens(toks, idx + 1, legacy_warnings)
        if inner is not None and nxt < n and toks[nxt].kind == "sym" and toks[nxt].val == ")":
            return inner, nxt + 1
        return None, idx
    if tok.kind == "int":
        val = int(tok.val)
        return (val, 0, ""), idx + 1
    if tok.kind == "ident":
        s = str(tok.val)
        if s == ".ordinary" or s.endswith(".ArticleId.ordinary") or s == "ArticleId.ordinary":
            if idx + 1 < n and toks[idx + 1].kind == "int":
                return (int(toks[idx + 1].val), 0, ""), idx + 2
        if s == ".inserted" or s.endswith(".ArticleId.inserted") or s == "ArticleId.inserted":
            if idx + 2 < n and toks[idx + 1].kind == "int" and toks[idx + 2].kind == "int":
                return (int(toks[idx + 1].val), int(toks[idx + 2].val), ""), idx + 3
        if s == ".dotted" or s.endswith(".ArticleId.dotted") or s == "ArticleId.dotted":
            if idx + 2 < n and toks[idx + 1].kind == "int" and toks[idx + 2].kind == "str":
                return (int(toks[idx + 1].val), 0, str(toks[idx + 2].val)), idx + 3
        if s in {".body", "ArticleId.body", "CnLaw.ArticleId.body"}:
            return (0, 0, ""), idx + 1
    if (
        tok.kind == "sym"
        and tok.val == "⟨"
        and idx + 4 < n
        and toks[idx + 1].kind == "int"
        and toks[idx + 2].kind == "sym"
        and toks[idx + 2].val == ","
        and toks[idx + 3].kind == "int"
        and toks[idx + 4].kind == "sym"
        and toks[idx + 4].val == "⟩"
    ):
        base, suf = int(toks[idx + 1].val), int(toks[idx + 3].val)
        legacy_warnings.append(
            {
                "code": "deprecated_legacy_article_pair",
                "line": tok.line,
                "message": (
                    f"Line {tok.line}: deprecated raw ArticleId pair `⟨{base}, {suf}⟩`; "
                    f"use `{f'(.inserted {base} {suf})' if suf else f'(.ordinary {base})'}`."
                ),
            }
        )
        return (base, suf, ""), idx + 5
    return None, idx


def _extract_inline_sources_from_tokens(
    toks: list[_Tok],
    decl_name: str,
    families: dict[str, dict[str, tuple[str, str]]],
    edition_refs: dict[str, tuple[str, str]],
    known_sources: dict[str, _ExtractedSourceAnchor],
    default_law_id: str,
    default_edition: str,
    legacy_warnings: list[dict[str, Any]],
) -> list[_ExtractedSourceAnchor]:
    """Find all `SourceText` constructions within a token slice."""
    found: list[_ExtractedSourceAnchor] = []
    n = len(toks)
    i = 0
    while i < n:
        tok = toks[i]

        # Pattern 1: `<family>.source .<editionCtor> <articleId> "<para>" "<quote>"`
        # or `SourceText.fromFamily <family> .<editionCtor> <articleId> "<para>" "<quote>"`
        if tok.kind == "ident":
            s = str(tok.val)
            fam_name: str | None = None
            ed_idx = -1
            if (s.endswith(".source") or s.endswith(".literalModel")) and i + 1 < n and toks[i + 1].kind == "ident" and str(toks[i + 1].val).startswith("."):
                suffix_len = len(".source") if s.endswith(".source") else len(".literalModel")
                fam_name = s[:-suffix_len].rsplit(".", 1)[-1]
                ed_idx = i + 1
            elif (s == "SourceText.fromFamily" or s.endswith(".SourceText.fromFamily")) and i + 2 < n:
                if toks[i + 1].kind == "ident" and toks[i + 2].kind == "ident" and str(toks[i + 2].val).startswith("."):
                    fam_name = str(toks[i + 1].val).rsplit(".", 1)[-1]
                    ed_idx = i + 2
            if fam_name is not None and ed_idx > 0:
                ed_ctor = str(toks[ed_idx].val).lstrip(".")
                art_parsed, nxt = _parse_article_from_tokens(toks, ed_idx + 1, legacy_warnings)
                if art_parsed is not None and nxt + 1 < n and toks[nxt].kind == "str" and toks[nxt + 1].kind == "str":
                    law_ed = families.get(fam_name, {}).get(ed_ctor, (default_law_id, default_edition))
                    base, suf, dot = art_parsed
                    found.append(
                        _ExtractedSourceAnchor(
                            law=law_ed[0],
                            registration="registered",
                            edition=law_ed[1],
                            article=base,
                            suffix=suf,
                            dot=dot,
                            paragraph=str(toks[nxt].val),
                            quotation=str(toks[nxt + 1].val),
                            line=tok.line,
                            decl_name=decl_name,
                        )
                    )
                    i = nxt + 2
                    continue

            # Pattern 2: `SourceText.inEdition (⟨"<law>", "<ed>"⟩ | refVar) <articleId> "<para>" "<quote>"`
            if s == "SourceText.inEdition" or s.endswith(".SourceText.inEdition"):
                law_ed_pair: tuple[str, str] | None = None
                after_ref = i + 1
                if (
                    after_ref + 4 < n
                    and toks[after_ref].kind == "sym"
                    and toks[after_ref].val == "⟨"
                    and toks[after_ref + 1].kind == "str"
                    and toks[after_ref + 3].kind == "str"
                    and toks[after_ref + 4].kind == "sym"
                    and toks[after_ref + 4].val == "⟩"
                ):
                    law_ed_pair = (str(toks[after_ref + 1].val), str(toks[after_ref + 3].val))
                    after_ref += 5
                elif after_ref < n and toks[after_ref].kind == "ident":
                    ref_key = str(toks[after_ref].val).rsplit(".", 1)[-1]
                    if ref_key in edition_refs:
                        law_ed_pair = edition_refs[ref_key]
                        after_ref += 1
                if law_ed_pair is not None:
                    art_parsed, nxt = _parse_article_from_tokens(toks, after_ref, legacy_warnings)
                    if art_parsed is not None and nxt + 1 < n and toks[nxt].kind == "str" and toks[nxt + 1].kind == "str":
                        base, suf, dot = art_parsed
                        found.append(
                            _ExtractedSourceAnchor(
                                law=law_ed_pair[0],
                                registration="registered",
                                edition=law_ed_pair[1],
                                article=base,
                                suffix=suf,
                                dot=dot,
                                paragraph=str(toks[nxt].val),
                                quotation=str(toks[nxt + 1].val),
                                line=tok.line,
                                decl_name=decl_name,
                            )
                        )
                        i = nxt + 2
                        continue

            # Pattern 3: `<knownSource>.atPosition <articleId> "<para>" "<quote>"`
            if s.endswith(".atPosition"):
                base_src_name = s[: -len(".atPosition")].rsplit(".", 1)[-1]
                base_src = known_sources.get(base_src_name)
                art_parsed, nxt = _parse_article_from_tokens(toks, i + 1, legacy_warnings)
                if (
                    base_src is not None
                    and art_parsed is not None
                    and nxt + 1 < n
                    and toks[nxt].kind == "str"
                    and toks[nxt + 1].kind == "str"
                ):
                    base, suf, dot = art_parsed
                    found.append(
                        _ExtractedSourceAnchor(
                            law=base_src.law,
                            registration=base_src.registration,
                            edition=base_src.edition,
                            article=base,
                            suffix=suf,
                            dot=dot,
                            paragraph=str(toks[nxt].val),
                            quotation=str(toks[nxt + 1].val),
                            line=tok.line,
                            decl_name=decl_name,
                        )
                    )
                    i = nxt + 2
                    continue

        # Pattern 4: Explicit `Provision` tuple `⟨.registered "<law>", "<ed>", <articleId>, "<para>"⟩`
        # or `⟨.pending "<key>" "<title>", "<ed>", <articleId>, "<para>"⟩`
        if tok.kind == "sym" and tok.val == "⟨" and i + 1 < n and toks[i + 1].kind == "ident":
            id_ctor = str(toks[i + 1].val)
            reg_kind: str | None = None
            law_str = ""
            cursor = i + 2
            if id_ctor in {".registered", "LawIdentity.registered", "CnLaw.LawSource.LawIdentity.registered"}:
                if cursor < n and toks[cursor].kind == "str":
                    reg_kind = "registered"
                    law_str = str(toks[cursor].val)
                    cursor += 1
            elif id_ctor in {".pending", "LawIdentity.pending", "CnLaw.LawSource.LawIdentity.pending"}:
                if cursor + 1 < n and toks[cursor].kind == "str" and toks[cursor + 1].kind == "str":
                    reg_kind = "pending"
                    law_str = str(toks[cursor].val)
                    cursor += 2
            if (
                reg_kind is not None
                and cursor + 2 < n
                and toks[cursor].kind == "sym"
                and toks[cursor].val == ","
                and toks[cursor + 1].kind == "str"
                and toks[cursor + 2].kind == "sym"
                and toks[cursor + 2].val == ","
            ):
                ed_str = str(toks[cursor + 1].val)
                art_parsed, nxt = _parse_article_from_tokens(toks, cursor + 3, legacy_warnings)
                if (
                    art_parsed is not None
                    and nxt + 2 < n
                    and toks[nxt].kind == "sym"
                    and toks[nxt].val == ","
                    and toks[nxt + 1].kind == "str"
                    and toks[nxt + 2].kind == "sym"
                    and toks[nxt + 2].val == "⟩"
                ):
                    para_str = str(toks[nxt + 1].val)
                    after_prov = nxt + 3
                    quote_str: str | None = None
                    # Either `⟨⟨provision⟩, "quote"⟩` or `provision := ⟨...⟩ ... quotation := "quote"`
                    if (
                        after_prov + 1 < n
                        and toks[after_prov].kind == "sym"
                        and toks[after_prov].val == ","
                        and toks[after_prov + 1].kind == "str"
                    ):
                        quote_str = str(toks[after_prov + 1].val)
                        after_prov += 2
                    else:
                        for k in range(after_prov, min(n - 2, after_prov + 16)):
                            if (
                                toks[k].kind == "ident"
                                and toks[k].val == "quotation"
                                and toks[k + 1].kind == "sym"
                                and toks[k + 1].val == ":="
                                and toks[k + 2].kind == "str"
                            ):
                                quote_str = str(toks[k + 2].val)
                                after_prov = k + 3
                                break
                    if quote_str is not None:
                        base, suf, dot = art_parsed
                        found.append(
                            _ExtractedSourceAnchor(
                                law=law_str,
                                registration=reg_kind,
                                edition=ed_str,
                                article=base,
                                suffix=suf,
                                dot=dot,
                                paragraph=para_str,
                                quotation=quote_str,
                                line=tok.line,
                                decl_name=decl_name,
                            )
                        )
                        i = after_prov
                        continue

        # Pattern 5: `{ ... with source := ⟨<base>.source.provision, "<new_quote>"⟩ }`
        if (
            tok.kind == "ident"
            and tok.val == "source"
            and i + 5 < n
            and toks[i + 1].kind == "sym"
            and toks[i + 1].val == ":="
            and toks[i + 2].kind == "sym"
            and toks[i + 2].val == "⟨"
        ):
            # Look for `, "<quote>" ⟩` inside this anonymous tuple
            depth = 1
            k = i + 3
            last_str: str | None = None
            ref_anchor: _ExtractedSourceAnchor | None = None
            while k < n and depth > 0:
                tk = toks[k]
                if tk.kind == "sym" and tk.val == "⟨":
                    depth += 1
                elif tk.kind == "sym" and tk.val == "⟩":
                    depth -= 1
                elif depth == 1 and tk.kind == "str":
                    last_str = str(tk.val)
                elif tk.kind == "ident":
                    stem = str(tk.val).split(".")[0]
                    if stem in known_sources and ref_anchor is None:
                        ref_anchor = known_sources[stem]
                k += 1
            if ref_anchor is not None and last_str is not None:
                found.append(
                    _ExtractedSourceAnchor(
                        law=ref_anchor.law,
                        registration=ref_anchor.registration,
                        edition=ref_anchor.edition,
                        article=ref_anchor.article,
                        suffix=ref_anchor.suffix,
                        dot=ref_anchor.dot,
                        paragraph=ref_anchor.paragraph,
                        quotation=last_str,
                        line=tok.line,
                        decl_name=decl_name,
                    )
                )
                i = k
                continue

        i += 1
    return found


def _extract_string_list_after_field(toks: list[_Tok], field_name: str) -> list[str] | None:
    n = len(toks)
    for i in range(n - 2):
        if toks[i].kind == "ident" and toks[i].val == field_name and toks[i + 1].val == ":=":
            if toks[i + 2].kind == "sym" and toks[i + 2].val == "[":
                out: list[str] = []
                k = i + 3
                depth = 1
                while k < n and depth > 0:
                    if toks[k].kind == "sym" and toks[k].val == "[":
                        depth += 1
                    elif toks[k].kind == "sym" and toks[k].val == "]":
                        depth -= 1
                    elif depth == 1 and toks[k].kind == "str":
                        out.append(str(toks[k].val))
                    elif field_name in {"prerequisites", "exceptions"} and toks[k].val != ",":
                        return None
                    k += 1
                return out if depth == 0 else None
    return None


def _extract_opt_string_after_field(toks: list[_Tok], field_name: str) -> tuple[bool, str | None]:
    n = len(toks)
    for i in range(n - 2):
        if toks[i].kind == "ident" and toks[i].val == field_name and toks[i + 1].val == ":=":
            if toks[i + 2].kind == "ident" and toks[i + 2].val == "none":
                return True, None
            if toks[i + 2].kind == "ident" and toks[i + 2].val == "some" and i + 3 < n and toks[i + 3].kind == "str":
                return True, str(toks[i + 3].val)
    return False, None


def _extract_entries_pair_terms(toks: list[_Tok], start_bracket_idx: int) -> list[str]:
    """Extract first-element string keys from `[("term1", [...]), ("term2", [...])]`."""
    terms: list[str] = []
    n = len(toks)
    assert toks[start_bracket_idx].val == "["
    list_depth = 1
    paren_depth = 0
    k = start_bracket_idx + 1
    expect_first = False
    while k < n and list_depth > 0:
        tk = toks[k]
        if tk.kind == "sym" and tk.val == "[":
            list_depth += 1
        elif tk.kind == "sym" and tk.val == "]":
            list_depth -= 1
        elif list_depth == 1 and tk.kind == "sym" and tk.val == "(":
            paren_depth += 1
            if paren_depth == 1:
                expect_first = True
        elif list_depth == 1 and tk.kind == "sym" and tk.val == ")":
            paren_depth = max(0, paren_depth - 1)
            expect_first = False
        elif list_depth == 1 and paren_depth == 1 and expect_first:
            if tk.kind == "str":
                terms.append(str(tk.val))
            expect_first = False
        k += 1
    return terms


def _closest_diff_hint(expected: str, actual: str) -> str:
    matcher = difflib.SequenceMatcher(None, expected, actual)
    for tag, i1, i2, j1, j2 in matcher.get_opcodes():
        if tag != "equal":
            exp_snip = expected[max(0, i1 - 6) : min(len(expected), i2 + 6)]
            act_snip = actual[max(0, j1 - 6) : min(len(actual), j2 + 6)]
            return f"first mismatch at official char {i1} ({tag}): official ...{exp_snip!r}... vs draft ...{act_snip!r}..."
    return "strings match"


def diagnose_lean_file(
    law_id: str,
    articles: list[ArticleNumber],
    lean_file: Path,
    *,
    edition: str | None = None,
    source_file: Path | None = None,
    root: Path = ROOT,
) -> dict[str, Any]:
    """Fast (<0.2s, zero `lake`) lexical/structural pre-flight diagnosis of a draft Lean file."""
    started = time.perf_counter()
    lf = Path(lean_file)
    if not lf.is_file():
        raise FileNotFoundError(f"Lean file does not exist: {lf}")

    catalog = load_national_catalog(root)
    resolved = resolve_official_articles(
        law_id, articles, edition=edition, source_file=source_file, root=root
    )
    norms_by_art = load_national_norms(law_id, articles, root=root, catalog=catalog)

    raw_lean = lf.read_text(encoding="utf-8")
    cleaned = strip_lean_comments_preserving_strings(raw_lean)
    line_starts = _compute_line_starts(cleaned)
    tokens = _tokenize_stripped_lean(cleaned)
    decls = _split_top_level_decls(tokens, cleaned)
    opened_namespaces = _extract_opened_namespaces(decls)
    families = _load_imported_edition_families(cleaned, root)
    enum_ctors = _collect_inductive_constructors(cleaned, decls, root)
    func_list_return_types: dict[str, str] = {}

    # Collect imported `CnLaw.Semantics.*` sources, models, function list-return types, and model element types
    # in dependency-first order so imported `SharedEnum` (holding enum + `s1` + model) resolves completely.
    imported_sources: dict[str, _ExtractedSourceAnchor] = {}
    imported_models: dict[str, _ExtractedSourceAnchor] = {}
    model_elem_types: dict[str, str] = {}
    model_literal_list_lens: dict[str, int] = {}
    imported_mods = _collect_transitive_imported_modules(cleaned, root, include_kernel_direct=False)
    for _, imp_clean in imported_mods:
        if not any(
            kw in imp_clean
            for kw in ("LegalModel", "legal_model", "SourceText", "inEdition", ".source", "legal_source", "List ")
        ):
            continue
        imp_toks = _tokenize_stripped_lean(imp_clean)
        imp_decls = _split_top_level_decls(imp_toks, imp_clean)
        imp_opened = _extract_opened_namespaces(imp_decls)
        imp_edition_refs: dict[str, tuple[str, str]] = {}
        imp_known_sources: dict[str, _ExtractedSourceAnchor] = dict(imported_sources)
        imp_warnings: list[dict[str, Any]] = []
        for idcl in imp_decls:
            if idcl["kind"] not in {"def", "abbrev"}:
                continue
            isig_end = next((idx_t for idx_t, t in enumerate(idcl["tokens"]) if t.val in {":=", "where"}), len(idcl["tokens"]))
            isig_toks = idcl["tokens"][:isig_end]
            if not any(t.kind == "ident" and str(t.val) in {"LegalModel", "CnLaw.LegalModel"} for t in isig_toks):
                ielem_t = _extract_list_element_type_from_sig(isig_toks)
                if ielem_t:
                    func_list_return_types[_qualified_decl_name(idcl)] = _resolve_name(
                        ielem_t, idcl["namespace"], enum_ctors, imp_opened
                    )
        _expose_unambiguous_suffix_aliases(func_list_return_types)
        for idcl in imp_decls:
            if idcl["kind"] not in {"def", "abbrev"}:
                continue
            idname = idcl["name"]
            iqname = _qualified_decl_name(idcl)
            idtoks: list[_Tok] = idcl["tokens"]
            iattrs: list[str] = idcl["attrs"]
            for idx_t in range(len(idtoks) - 5):
                if (
                    idtoks[idx_t].val == ":="
                    and idtoks[idx_t + 1].val == "⟨"
                    and idtoks[idx_t + 2].kind == "str"
                    and idtoks[idx_t + 4].kind == "str"
                    and idtoks[idx_t + 5].val == "⟩"
                    and any("Reference" in str(t.val) for t in idtoks[:idx_t] if t.kind == "ident")
                ):
                    imp_edition_refs[idname] = (str(idtoks[idx_t + 2].val), str(idtoks[idx_t + 4].val))
                    break
            isig_idents = [str(t.val) for t in idtoks[: next((idx_t for idx_t, t in enumerate(idtoks) if t.val in {":=", "where"}), len(idtoks))] if t.kind == "ident"]
            if (
                any(x.endswith(("EnumerationMapping", "EnumerationProjection", "IdentityNames")) for x in isig_idents)
                or "norm_projection" in iattrs
            ):
                continue
            iinline = _extract_inline_sources_from_tokens(
                idtoks, idname, families, imp_edition_refs, imp_known_sources, law_id, resolved.edition, imp_warnings
            )
            iprimary: _ExtractedSourceAnchor | None = iinline[0] if iinline else None
            ibody_idx = next((idx_t + 1 for idx_t, t in enumerate(idtoks) if t.val in {":=", "where"}), 0)
            ibody_toks = idtoks[ibody_idx:]
            if iprimary is None:
                for tk in ibody_toks:
                    if tk.kind == "ident":
                        cand_s = _resolve_name(str(tk.val), idcl["namespace"], imp_known_sources, imp_opened)
                        stem_s = str(tk.val).split(".", 1)[0]
                        ref = imp_known_sources.get(cand_s) or imp_known_sources.get(stem_s)
                        if ref is not None:
                            iprimary = _ExtractedSourceAnchor(**{**ref.__dict__, "line": idcl["line"], "decl_name": idname})
                            break
            if iprimary is not None:
                imp_known_sources[iqname] = iprimary
                imp_known_sources[idname] = iprimary
                imported_sources[iqname] = iprimary
                is_imp_lm = "legal_model" in iattrs and (
                    any(x in {"LegalModel", "CnLaw.LegalModel"} for x in isig_idents)
                    or any(
                        t.kind == "ident"
                        and (
                            str(t.val)
                            in {
                                "LegalModel.mk",
                                "CnLaw.LegalModel.mk",
                                "LegalModel.literal",
                                "CnLaw.LegalModel.literal",
                                "LegalModel.withExpected",
                                "CnLaw.LegalModel.withExpected",
                                "LegalModel.atSource",
                                "CnLaw.LegalModel.atSource",
                                "LegalModel.withRelatedSources",
                                "CnLaw.LegalModel.withRelatedSources",
                                "LegalModel.ofEntries",
                                "CnLaw.LegalModel.ofEntries",
                                "LegalModel.ofAtoms",
                                "CnLaw.LegalModel.ofAtoms",
                                "LegalModel.validity",
                                "CnLaw.LegalModel.validity",
                            }
                            or str(t.val).endswith((".literalModel", ".atSource", ".withExpected", ".withRelatedSources"))
                        )
                        for t in idtoks
                    )
                )
                if is_imp_lm:
                    imported_models[iqname] = iprimary
                    isig_end = next((idx_t for idx_t, t in enumerate(idtoks) if t.val in {":=", "where"}), len(idtoks))
                    isig_toks = idtoks[:isig_end]
                    iinferred = _extract_list_element_type_from_sig(isig_toks)
                    if iinferred is None:
                        for btk in ibody_toks:
                            if btk.kind == "ident":
                                sval = str(btk.val)
                                if "." in sval and not sval.startswith("."):
                                    en, ct = sval.rsplit(".", 1)
                                    cand_e = _resolve_name(en, idcl["namespace"], enum_ctors, imp_opened)
                                    if ct in enum_ctors.get(cand_e, []):
                                        iinferred = cand_e
                                        break
                                fn_n = _resolve_name(sval, idcl["namespace"], func_list_return_types, imp_opened)
                                if fn_n in func_list_return_types:
                                    iinferred = func_list_return_types[fn_n]
                                    break
                    if iinferred is not None:
                        model_elem_types[iqname] = _resolve_name(iinferred, idcl["namespace"], enum_ctors, imp_opened)
                    ilit_len = _extract_expected_list_literal_len(ibody_toks)
                    if ilit_len is not None:
                        model_literal_list_lens[iqname] = ilit_len

    _expose_unambiguous_suffix_aliases(imported_sources)
    _expose_unambiguous_suffix_aliases(imported_models)
    _expose_unambiguous_suffix_aliases(model_elem_types)
    _expose_unambiguous_suffix_aliases(model_literal_list_lens)

    for d in decls:
        if d["kind"] in {"def", "abbrev"}:
            sig_end = next((idx_t for idx_t, t in enumerate(d["tokens"]) if t.val in {":=", "where"}), len(d["tokens"]))
            sig_toks = d["tokens"][:sig_end]
            if not any(t.kind == "ident" and str(t.val) in {"LegalModel", "CnLaw.LegalModel"} for t in sig_toks):
                elem_t = _extract_list_element_type_from_sig(sig_toks)
                if elem_t:
                    func_list_return_types[_qualified_decl_name(d)] = _resolve_name(
                        elem_t, d["namespace"], enum_ctors, opened_namespaces
                    )

    hygiene_errors: list[dict[str, Any]] = []
    for m in re.finditer(r"\b(sorry|admit|native_decide)\b", cleaned):
        line_no = cleaned.count("\n", 0, m.start()) + 1
        hygiene_errors.append(
            {
                "code": f"forbidden_{m.group(1)}",
                "line": line_no,
                "message": f"AGENTS.md Art. 2 violation at line {line_no}: forbidden `{m.group(1)}` in Lean code.",
            }
        )
    for m in re.finditer(r"(?:^|\n)\s*(?:(?:private|protected|noncomputable)\s+)*axiom\s+", cleaned):
        line_no = cleaned.count("\n", 0, m.start()) + 1
        hygiene_errors.append(
            {
                "code": "forbidden_custom_axiom",
                "line": line_no,
                "message": f"AGENTS.md Art. 2 violation at line {line_no}: custom `axiom` declaration forbidden.",
            }
        )
    for m in re.finditer(r"set_option\s+maxRecDepth\b", cleaned):
        line_no = cleaned.count("\n", 0, m.start()) + 1
        hygiene_errors.append(
            {
                "code": "forbidden_max_rec_depth",
                "line": line_no,
                "message": f"AGENTS.md Art. 2 violation at line {line_no}: `set_option maxRecDepth` forbidden.",
            }
        )

    module_name = lf.with_suffix("").as_posix()
    if lf.resolve().is_relative_to(root.resolve()):
        module_name = ".".join(lf.resolve().relative_to(root.resolve()).with_suffix("").parts)

    edition_refs: dict[str, tuple[str, str]] = {}
    known_sources: dict[str, _ExtractedSourceAnchor] = dict(imported_sources)
    versioned_editions: dict[str, dict[str, _ExtractedSourceAnchor]] = {}
    direct_models: dict[str, _ExtractedSourceAnchor] = {}
    mappings_by_model: dict[str, list[dict[str, Any]]] = {}
    projections_by_model: dict[str, list[dict[str, Any]]] = {}
    standalone_sources: list[_ExtractedSourceAnchor] = []
    structural_warnings: list[dict[str, Any]] = []
    guard_errors: list[dict[str, Any]] = []

    # Pass 1: Extract Edition.Reference aliases, SourceTexts, Readings, Versioned models, and direct LegalModels
    for d in decls:
        if d["kind"] not in {"def", "abbrev"}:
            continue
        dname = d["name"]
        dtoks: list[_Tok] = d["tokens"]
        attrs: list[str] = d["attrs"]

        # Check `Edition.Reference := ⟨"law", "ed"⟩`
        for idx_t in range(len(dtoks) - 5):
            if (
                dtoks[idx_t].val == ":="
                and dtoks[idx_t + 1].val == "⟨"
                and dtoks[idx_t + 2].kind == "str"
                and dtoks[idx_t + 4].kind == "str"
                and dtoks[idx_t + 5].val == "⟩"
                and any("Reference" in str(t.val) for t in dtoks[:idx_t] if t.kind == "ident")
            ):
                edition_refs[dname] = (str(dtoks[idx_t + 2].val), str(dtoks[idx_t + 4].val))
                break

        # Check `@[legal_versioned_model]` (`Versioned.fromEditions <family> ... [.at / .retained ...]`)
        if "legal_versioned_model" in attrs:
            fam_used: dict[str, tuple[str, str]] = {}
            for tk in dtoks:
                if tk.kind == "ident":
                    short = str(tk.val).rsplit(".", 1)[-1]
                    if short in families:
                        fam_used = families[short]
                        break
            ed_cases: dict[str, _ExtractedSourceAnchor] = {}
            idx_t = 0
            while idx_t < len(dtoks):
                tk = dtoks[idx_t]
                if tk.kind == "ident" and str(tk.val) in {".at", "EditionCase.at", "Versioned.EditionCase.at"}:
                    if idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].kind == "ident":
                        ed_ctor = str(dtoks[idx_t + 1].val).lstrip(".")
                        art_p, nxt = _parse_article_from_tokens(dtoks, idx_t + 2, structural_warnings)
                        if art_p and nxt + 1 < len(dtoks) and dtoks[nxt].kind == "str" and dtoks[nxt + 1].kind == "str":
                            law_ed = fam_used.get(ed_ctor, (law_id, resolved.edition))
                            ed_cases[ed_ctor] = _ExtractedSourceAnchor(
                                law=law_ed[0],
                                registration="registered",
                                edition=law_ed[1],
                                article=art_p[0],
                                suffix=art_p[1],
                                dot=art_p[2],
                                paragraph=str(dtoks[nxt].val),
                                quotation=str(dtoks[nxt + 1].val),
                                line=tk.line,
                                decl_name=dname,
                            )
                            idx_t = nxt + 2
                            continue
                elif tk.kind == "ident" and str(tk.val) in {
                    ".retained",
                    "EditionCase.retained",
                    "Versioned.EditionCase.retained",
                }:
                    if idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].val == "[":
                        ed_ctors: list[str] = []
                        k = idx_t + 2
                        while k < len(dtoks) and dtoks[k].val != "]":
                            if dtoks[k].kind == "ident" and str(dtoks[k].val).startswith("."):
                                ed_ctors.append(str(dtoks[k].val).lstrip("."))
                            k += 1
                        art_p, nxt = _parse_article_from_tokens(dtoks, k + 1, structural_warnings)
                        if art_p and nxt + 1 < len(dtoks) and dtoks[nxt].kind == "str" and dtoks[nxt + 1].kind == "str":
                            for ed_ctor in ed_ctors:
                                law_ed = fam_used.get(ed_ctor, (law_id, resolved.edition))
                                ed_cases[ed_ctor] = _ExtractedSourceAnchor(
                                    law=law_ed[0],
                                    registration="registered",
                                    edition=law_ed[1],
                                    article=art_p[0],
                                    suffix=art_p[1],
                                    dot=art_p[2],
                                    paragraph=str(dtoks[nxt].val),
                                    quotation=str(dtoks[nxt + 1].val),
                                    line=tk.line,
                                    decl_name=dname,
                                )
                            idx_t = nxt + 2
                            continue
                idx_t += 1
            versioned_editions[dname] = ed_cases
            # Parse `namedProjections := [(.amended2018, "currentTermScope"), ...]`
            for idx_t in range(len(dtoks) - 2):
                if dtoks[idx_t].kind == "ident" and dtoks[idx_t].val == "namedProjections" and dtoks[idx_t + 1].val == ":=":
                    k = idx_t + 2
                    while k + 3 < len(dtoks) and dtoks[k].val != "]":
                        if (
                            dtoks[k].kind == "ident"
                            and str(dtoks[k].val).startswith(".")
                            and dtoks[k + 1].val == ","
                            and dtoks[k + 2].kind == "str"
                        ):
                            ed_ctor = str(dtoks[k].val).lstrip(".")
                            proj_alias = str(dtoks[k + 2].val)
                            if ed_ctor in ed_cases:
                                anchor = _ExtractedSourceAnchor(
                                    **{**ed_cases[ed_ctor].__dict__, "decl_name": proj_alias}
                                )
                                known_sources[proj_alias] = anchor
                                direct_models[proj_alias] = anchor
                        k += 1
            for ed_ctor, anc in ed_cases.items():
                standalone_sources.append(anc)
            continue

        inline_srcs = _extract_inline_sources_from_tokens(
            dtoks,
            dname,
            families,
            edition_refs,
            known_sources,
            law_id,
            resolved.edition,
            structural_warnings,
        )

        # Skip Mapping / Projection declarations in Pass 1
        sig_idents = []
        for tk in dtoks:
            if tk.val in {":=", "where"}:
                break
            if tk.kind == "ident":
                sig_idents.append(str(tk.val))
        is_mapping_or_proj = any(
            x.endswith(("EnumerationMapping", "EnumerationProjection", "IdentityNames", "OrganizationReferences", "HistoricalQuotationProjection"))
            for x in sig_idents
        ) or any(
            str(tk.val).endswith(
                (
                    "EnumerationMapping.single",
                    "EnumerationMapping.ofEntries",
                    "EnumerationMapping.ofAtoms",
                    "EnumerationMapping.rebind",
                    "mapSingle",
                    "mapSingleExplicit",
                    "mapEntries",
                    "mapAtoms",
                )
            )
            for tk in dtoks
            if tk.kind == "ident"
        ) or ("norm_projection" in attrs)
        if is_mapping_or_proj:
            continue

        primary_anchor: _ExtractedSourceAnchor | None = None
        supporting_anchors: list[_ExtractedSourceAnchor] = []
        if inline_srcs:
            primary_anchor = inline_srcs[0]
            supporting_anchors = inline_srcs[1:]
        else:
            # Resolve reference to existing Reading / SourceText / Versioned selection
            body_idx = next((idx_t + 1 for idx_t, t in enumerate(dtoks) if t.val in {":=", "where"}), 0)
            body_toks = dtoks[body_idx:]
            # Check `Edition.select .<edCtor>` referencing a versioned model
            for idx_t in range(len(body_toks) - 1):
                if (
                    body_toks[idx_t].kind == "ident"
                    and str(body_toks[idx_t].val).endswith("select")
                    and body_toks[idx_t + 1].kind == "ident"
                    and str(body_toks[idx_t + 1].val).startswith(".")
                ):
                    ed_ctor = str(body_toks[idx_t + 1].val).lstrip(".")
                    for vcases in versioned_editions.values():
                        if ed_ctor in vcases:
                            primary_anchor = _ExtractedSourceAnchor(
                                **{**vcases[ed_ctor].__dict__, "decl_name": dname}
                            )
                            break
            if primary_anchor is None:
                # For `LegalModel.atSource baseModel newSource` / `baseModel.atSource newSource`, resolve `newSource` first
                at_src_idx = next(
                    (
                        idx_t
                        for idx_t, tk in enumerate(body_toks)
                        if tk.kind == "ident" and (str(tk.val).endswith(".atSource") or str(tk.val) == "atSource")
                    ),
                    None,
                )
                search_order = (
                    (body_toks[at_src_idx + 2 :] if str(body_toks[at_src_idx].val).endswith("LegalModel.atSource") else body_toks[at_src_idx + 1 :])
                    + body_toks
                    if at_src_idx is not None
                    else body_toks
                )
                for tk in search_order:
                    if tk.kind == "ident":
                        full_s = _resolve_name(str(tk.val), d["namespace"], known_sources, opened_namespaces)
                        parts = str(tk.val).split(".")
                        stem = parts[0]
                        ref = known_sources.get(full_s) or known_sources.get(stem)
                        if ref is not None:
                            primary_anchor = _ExtractedSourceAnchor(
                                law=ref.law,
                                registration=ref.registration,
                                edition=ref.edition,
                                article=ref.article,
                                suffix=ref.suffix,
                                dot=ref.dot,
                                paragraph=ref.paragraph,
                                quotation=ref.quotation,
                                line=d["line"],
                                decl_name=dname,
                                supporting=list(ref.supporting),
                            )
                            break

        # Collect additional supporting references (`supporting := [⟨source937p2, ...⟩, ...]`)
        for idx_t, tk in enumerate(dtoks):
            if tk.kind == "ident" and tk.val == "supporting" and idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].val == ":=":
                for sub_tk in dtoks[idx_t + 2 :]:
                    if sub_tk.kind == "ident":
                        stem = str(sub_tk.val).split(".")[0]
                        if stem in known_sources and (primary_anchor is None or known_sources[stem] != primary_anchor):
                            supporting_anchors.append(known_sources[stem])

        if primary_anchor is not None:
            primary_anchor = _ExtractedSourceAnchor(
                law=primary_anchor.law,
                registration=primary_anchor.registration,
                edition=primary_anchor.edition,
                article=primary_anchor.article,
                suffix=primary_anchor.suffix,
                dot=primary_anchor.dot,
                paragraph=primary_anchor.paragraph,
                quotation=primary_anchor.quotation,
                line=primary_anchor.line,
                decl_name=dname,
                supporting=list(primary_anchor.supporting) + supporting_anchors,
            )
            known_sources[dname] = primary_anchor

            is_direct_legal_model = "legal_model" in attrs and (
                any(x in {"LegalModel", "CnLaw.LegalModel"} for x in sig_idents)
                or any(
                    t.kind == "ident"
                    and (
                        str(t.val)
                        in {
                            "LegalModel.mk",
                            "CnLaw.LegalModel.mk",
                            "LegalModel.literal",
                            "CnLaw.LegalModel.literal",
                            "LegalModel.withExpected",
                            "CnLaw.LegalModel.withExpected",
                            "LegalModel.atSource",
                            "CnLaw.LegalModel.atSource",
                            "LegalModel.withRelatedSources",
                            "CnLaw.LegalModel.withRelatedSources",
                            "LegalModel.ofEntries",
                            "CnLaw.LegalModel.ofEntries",
                            "LegalModel.ofAtoms",
                            "CnLaw.LegalModel.ofAtoms",
                            "LegalModel.validity",
                            "CnLaw.LegalModel.validity",
                        }
                        or str(t.val).endswith((".literalModel", ".atSource", ".withExpected", ".withRelatedSources"))
                    )
                    for t in dtoks
                )
            )
            if is_direct_legal_model:
                direct_models[dname] = primary_anchor
                sig_end = next((idx_t for idx_t, t in enumerate(dtoks) if t.val in {":=", "where"}), len(dtoks))
                sig_toks = dtoks[:sig_end]
                m_body_toks = dtoks[sig_end + 1 :] if sig_end < len(dtoks) else []
                inferred_elem = _extract_list_element_type_from_sig(sig_toks)
                if inferred_elem is None:
                    for btk in m_body_toks:
                        if btk.kind == "ident":
                            sval = str(btk.val)
                            if "." in sval and not sval.startswith("."):
                                enum_name, ctor = sval.rsplit(".", 1)
                                cand_enum = _resolve_name(enum_name, d["namespace"], enum_ctors, opened_namespaces)
                                if ctor in enum_ctors.get(cand_enum, []):
                                    inferred_elem = cand_enum
                                    break
                            function_name = _resolve_name(sval, d["namespace"], func_list_return_types, opened_namespaces)
                            if function_name in func_list_return_types:
                                inferred_elem = func_list_return_types[function_name]
                                break
                if inferred_elem is not None:
                    model_elem_types[_qualified_decl_name(d)] = _resolve_name(
                        inferred_elem, d["namespace"], enum_ctors, opened_namespaces
                    )
                lit_len = _extract_expected_list_literal_len(m_body_toks)
                if lit_len is not None:
                    model_literal_list_lens[_qualified_decl_name(d)] = lit_len
                # Also extract inline entries if built via `LegalModel.ofEntries` / `LegalModel.ofAtoms`
                for idx_t, tk in enumerate(dtoks):
                    if tk.kind == "ident" and str(tk.val).endswith(("ofEntries", "ofAtoms")):
                        for k in range(idx_t + 1, len(dtoks)):
                            if dtoks[k].kind == "sym" and dtoks[k].val == "[":
                                terms = _extract_entries_pair_terms(dtoks, k)
                                if terms:
                                    mappings_by_model.setdefault(dname, []).append(
                                        {"mapping": dname, "kind": "enumeration", "terms": terms, "line": d["line"]}
                                    )
                                break
            else:
                standalone_sources.append(primary_anchor)

    # Pass 2: Extract `EnumerationMapping`, `IdentityNames`, and `@[norm_projection]` declarations
    mapping_to_model: dict[str, str] = {}
    for d in decls:
        if d["kind"] not in {"def", "abbrev"}:
            continue
        dname = d["name"]
        dtoks = d["tokens"]
        attrs = d["attrs"]

        # Detect EnumerationMapping
        target_model: str | None = None
        for idx_t, tk in enumerate(dtoks):
            if tk.val in {":=", "where"}:
                break
            if tk.kind == "ident" and str(tk.val).endswith("EnumerationMapping"):
                if idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].kind == "ident":
                    target_model = str(dtoks[idx_t + 1].val)
                break

        body_idx = next((idx_t + 1 for idx_t, t in enumerate(dtoks) if t.val in {":=", "where"}), 0)
        body_toks = dtoks[body_idx:]

        # Check EVERY `EnumerationMapping.single` / `mapSingle` / `mapSingleExplicit` call in `body_toks`
        # (never stop after the first explicit branch so branch-swapped `if/else` produces identical diagnostics).
        single_calls: list[dict[str, Any]] = []
        for idx_t, tk in enumerate(body_toks):
            if tk.kind == "ident" and (
                str(tk.val).endswith(
                    (
                        "EnumerationMapping.single",
                        "EnumerationMapping.singleExplicit",
                        "mapSingle",
                        "mapSingleExplicit",
                        ".singleExplicit",
                    )
                )
                or str(tk.val) in {"mapSingle", "mapSingleExplicit"}
                or (target_model is not None and str(tk.val) == ".single")
            ):
                sval = str(tk.val)
                is_explicit = sval.endswith(("mapSingleExplicit", "EnumerationMapping.singleExplicit", ".singleExplicit"))
                call_target: str | None = target_model
                call_term: str | None = None
                if "." in sval and not sval.startswith("."):
                    stem_cand = sval.rsplit(".", 1)[0]
                    if stem_cand.rsplit(".", 1)[-1] not in {"EnumerationMapping", "LegalModel", "CnLaw"}:
                        call_target = stem_cand
                if (
                    idx_t + 2 < len(body_toks)
                    and body_toks[idx_t + 1].kind == "ident"
                    and body_toks[idx_t + 2].kind == "str"
                ):
                    call_target = call_target or str(body_toks[idx_t + 1].val)
                    call_term = str(body_toks[idx_t + 2].val)
                elif idx_t + 1 < len(body_toks) and body_toks[idx_t + 1].kind == "str":
                    call_term = str(body_toks[idx_t + 1].val)
                single_calls.append(
                    {
                        "is_explicit": is_explicit,
                        "target_model": call_target,
                        "term": call_term,
                        "line": tk.line,
                    }
                )

        single_mapping_terms: list[str] | None = None
        if single_calls:
            collected_terms = list(dict.fromkeys(c["term"] for c in single_calls if c["term"] is not None))
            if collected_terms:
                single_mapping_terms = collected_terms
            if target_model is None:
                target_model = next((c["target_model"] for c in single_calls if c["target_model"]), None)

        # Rule S1: Reject `.mapSingle` / `EnumerationMapping.single` on enums with >= 2 constructors
        # across EVERY unsafe call site in the declaration body.
        sig_toks_m = dtoks[: max(0, body_idx - 1)]
        seen_s1_keys: set[tuple[str, str | None, str | None]] = set()
        for call in single_calls:
            if call["is_explicit"]:
                continue
            call_target_raw = call["target_model"] or target_model
            model = (
                _resolve_name(call_target_raw, d["namespace"], model_elem_types, opened_namespaces)
                if call_target_raw
                else None
            )
            resolved_enum: str | None = model_elem_types.get(model) if model else None
            if resolved_enum is None:
                # Check explicit `TermMapping <Type>` / `EnumerationMapping <Type>` / `List <Type>` in signature
                for idx_s, stk in enumerate(sig_toks_m):
                    if stk.kind == "ident" and str(stk.val).endswith(("TermMapping", "EnumerationMapping")):
                        if idx_s + 1 < len(sig_toks_m) and sig_toks_m[idx_s + 1].kind == "ident":
                            cand_t = _resolve_name(
                                str(sig_toks_m[idx_s + 1].val), d["namespace"], enum_ctors, opened_namespaces
                            )
                            if cand_t in enum_ctors:
                                resolved_enum = cand_t
                                break
                            model_name = _resolve_name(
                                str(sig_toks_m[idx_s + 1].val), d["namespace"], model_elem_types, opened_namespaces
                            )
                            if model_name in model_elem_types:
                                resolved_enum = model_elem_types[model_name]
                                break
                if resolved_enum is None:
                    elem = _extract_list_element_type_from_sig(sig_toks_m)
                    if elem:
                        resolved_enum = _resolve_name(elem, d["namespace"], enum_ctors, opened_namespaces)
            if resolved_enum is None:
                for btk in body_toks:
                    if btk.kind == "ident" and "." in str(btk.val) and not str(btk.val).startswith("."):
                        enum_name, ctor = str(btk.val).rsplit(".", 1)
                        candidate = _resolve_name(enum_name, d["namespace"], enum_ctors, opened_namespaces)
                        if ctor in enum_ctors.get(candidate, []):
                            resolved_enum = candidate
                            break
            ctors_found = enum_ctors.get(resolved_enum) if resolved_enum else None
            ctor_count: int | None = len(ctors_found) if ctors_found is not None else None
            if ctor_count is None and call_target_raw:
                model_len_key = _resolve_name(
                    call_target_raw, d["namespace"], model_literal_list_lens, opened_namespaces
                )
                ctor_count = model_literal_list_lens.get(model_len_key)
            if ctor_count is not None and ctor_count >= 2:
                dedup_key = (dname, call_target_raw, resolved_enum)
                if dedup_key in seen_s1_keys:
                    continue
                seen_s1_keys.add(dedup_key)
                sample_term = call["term"] or (single_mapping_terms[0] if single_mapping_terms else "term")
                sample_ctor = f".{ctors_found[0]}" if ctors_found else ".ctor"
                guard_errors.append(
                    {
                        "code": "multi_ctor_map_single",
                        "line": d["line"],
                        "declaration": dname,
                        "targetModel": call_target_raw,
                        "enumType": resolved_enum,
                        "constructorCount": ctor_count,
                        "message": (
                            f"Line {d['line']} (`{dname}`): `.mapSingle` / `EnumerationMapping.single` targets "
                            f"multi-constructor enum `{resolved_enum or '<multi-ctor>'}` ({ctor_count} constructors), "
                            f"which is vulnerable to silent constructor-swap bugs. "
                            f'Use .mapSingleExplicit "{sample_term}" [{sample_ctor}] instead of .mapSingle.'
                        ),
                    }
                )

        # Keep raw target before stripping qualifier so imported models can resolve by qualified or opened name.
        target_model_raw = target_model
        # The downstream mapping inventory uses declaration-local names.
        if target_model:
            target_model = target_model.rsplit(".", 1)[-1]

        # Check `EnumerationMapping.ofEntries` / `ofAtoms` / `mapEntries` / `mapAtoms`
        is_builder_multi_map = False
        if target_model is None:
            for idx_t, tk in enumerate(body_toks):
                if tk.kind == "ident" and (
                    str(tk.val).endswith(("EnumerationMapping.ofEntries", "EnumerationMapping.ofAtoms", "mapEntries", "mapAtoms"))
                    or str(tk.val) in {"mapEntries", "mapAtoms"}
                ):
                    is_builder_multi_map = True
                    for k in range(idx_t + 1, min(len(body_toks), idx_t + 10)):
                        if body_toks[k].kind == "ident" and body_toks[k].val == "model" and k + 2 < len(body_toks):
                            target_model = str(body_toks[k + 2].val).rsplit(".", 1)[-1]
                            break
                        if body_toks[k].kind == "ident" and str(body_toks[k].val).rsplit(".", 1)[-1] in direct_models:
                            target_model = str(body_toks[k].val).rsplit(".", 1)[-1]
                            break

        if target_model is not None and (
            single_mapping_terms is not None
            or is_builder_multi_map
            or any(
                tk.kind == "ident"
                and str(tk.val).endswith(
                    ("EnumerationMapping", "EnumerationMapping.ofEntries", "EnumerationMapping.ofAtoms", "mapEntries", "mapAtoms")
                )
                for tk in dtoks
            )
        ):
            terms: list[str] = []
            if single_mapping_terms is not None:
                terms = single_mapping_terms
            else:
                # Check `rebind`
                rebind_src: str | None = None
                for idx_t, tk in enumerate(body_toks):
                    if tk.kind == "ident" and str(tk.val).endswith(".rebind"):
                        stem = str(tk.val)[: -len(".rebind")].rsplit(".", 1)[-1]
                        if stem and stem != "EnumerationMapping":
                            rebind_src = stem
                        elif idx_t + 1 < len(body_toks) and body_toks[idx_t + 1].kind == "ident":
                            rebind_src = str(body_toks[idx_t + 1].val).rsplit(".", 1)[-1]
                if rebind_src is not None:
                    for mlist in mappings_by_model.values():
                        for mrow in mlist:
                            if mrow["mapping"] == rebind_src:
                                terms = list(mrow["terms"])
                                break
                else:
                    for idx_t, tk in enumerate(body_toks):
                        if tk.kind == "ident" and tk.val == "entries" and idx_t + 2 < len(body_toks) and body_toks[idx_t + 1].val == ":=":
                            if body_toks[idx_t + 2].val == "[":
                                terms = _extract_entries_pair_terms(body_toks, idx_t + 2)
                                break
                    if not terms:
                        for idx_t, tk in enumerate(body_toks):
                            if tk.kind == "sym" and tk.val == "[":
                                candidate_terms = _extract_entries_pair_terms(body_toks, idx_t)
                                if candidate_terms:
                                    terms = candidate_terms
                                    break
            if target_model not in direct_models and target_model_raw is not None:
                imp_key = _resolve_name(target_model_raw, d["namespace"], imported_models, opened_namespaces)
                imp_anchor = imported_models.get(imp_key) or imported_models.get(target_model)
                if imp_anchor is not None:
                    direct_models[target_model] = imp_anchor
            if target_model not in direct_models:
                structural_warnings.append(
                    {
                        "code": "unresolved_mapping_target",
                        "line": d["line"],
                        "declaration": dname,
                        "target": target_model,
                        "message": (
                            f"Line {d['line']}: EnumerationMapping `{dname}` targets `{target_model}`, "
                            "which was not resolved as a local or imported `@[legal_model] LegalModel`."
                        ),
                    }
                )
            else:
                mapping_to_model[dname] = target_model
                mappings_by_model.setdefault(target_model, []).append(
                    {"mapping": dname, "kind": "enumeration", "terms": terms, "line": d["line"]}
                )
            continue

        # Detect `IdentityNames <model>`
        org_target: str | None = None
        for idx_t, tk in enumerate(dtoks):
            if tk.val in {":=", "where"}:
                break
            if tk.kind == "ident" and str(tk.val).endswith("IdentityNames"):
                if idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].kind == "ident":
                    org_target = str(dtoks[idx_t + 1].val).rsplit(".", 1)[-1]
                break
        if org_target is not None and org_target in direct_models:
            names_list = _extract_string_list_after_field(body_toks, "names") or []
            if names_list:
                mappings_by_model.setdefault(org_target, []).append(
                    {"mapping": dname, "kind": "organization", "terms": names_list, "line": d["line"]}
                )
            if "legal_organization" in attrs:
                src_subj = any(
                    body_toks[i].val == "sourceSubject"
                    and i + 2 < len(body_toks)
                    and body_toks[i + 1].val == ":="
                    and body_toks[i + 2].val == "true"
                    for i in range(len(body_toks))
                )
                if src_subj:
                    projections_by_model.setdefault(org_target, []).append(
                        {
                            "declaration": dname,
                            "line": d["line"],
                            "kind": "organization_actor",
                            "names": names_list,
                        }
                    )
            continue

        # Detect `@[norm_projection]` (`EnumerationProjection <targetModel>`)
        if "norm_projection" in attrs:
            # Rule S2: Reject constant / shadowed input-ignoring `decode` lambdas in `@[norm_projection]`,
            # and retain pending review warning when complex shadowing/tactics cannot be reliably disambiguated.
            const_decode_diag = _detect_constant_projection_decode(
                body_toks, dname, line_starts=line_starts
            )
            if const_decode_diag is not None:
                severity = const_decode_diag.pop("severity", "error")
                if severity == "warning":
                    structural_warnings.append(const_decode_diag)
                else:
                    guard_errors.append(const_decode_diag)

            proj_target: str | None = None
            for idx_t, tk in enumerate(dtoks):
                if tk.val in {":=", "where"}:
                    break
                if tk.kind == "ident" and str(tk.val).endswith("EnumerationProjection"):
                    if idx_t + 1 < len(dtoks) and dtoks[idx_t + 1].kind == "ident":
                        proj_target = str(dtoks[idx_t + 1].val).rsplit(".", 1)[-1]
                    break
            if proj_target is None:
                for tk in body_toks:
                    if tk.kind == "ident":
                        parts = str(tk.val).split(".")
                        for part in parts:
                            if part in direct_models:
                                proj_target = part
                                break
                            if part in mapping_to_model:
                                proj_target = mapping_to_model[part]
                                break
                        if proj_target is not None:
                            break
            if proj_target is None or proj_target not in direct_models:
                structural_warnings.append(
                    {
                        "code": "unresolved_projection_target",
                        "line": d["line"],
                        "declaration": dname,
                        "target": proj_target,
                        "message": (
                            f"Line {d['line']}: `@[norm_projection] {dname}` target `{proj_target}` "
                            "could not be resolved to a local `@[legal_model] LegalModel`."
                        ),
                    }
                )
                continue

            relation: str | None = None
            for i in range(len(body_toks) - 2):
                if body_toks[i].val == "relation" and body_toks[i + 1].val == ":=" and body_toks[i + 2].kind == "ident":
                    relation = str(body_toks[i + 2].val).lstrip(".")
                    break
            if relation is None:
                for i, tk in enumerate(body_toks):
                    if tk.kind == "ident" and any(
                        str(tk.val).endswith(fn)
                        for fn in (
                            "EnumerationProjection.statement",
                            "EnumerationProjection.subject",
                            "EnumerationProjection.intro",
                            ".statement",
                            ".subject",
                            ".intro",
                        )
                    ):
                        for sub in body_toks[i + 1 : i + 6]:
                            if sub.kind == "ident" and str(sub.val).startswith("."):
                                relation = str(sub.val).lstrip(".")
                                break

            actor: str | None = None
            for i in range(len(body_toks) - 2):
                if body_toks[i].val == "actor" and body_toks[i + 1].val == ":=" and body_toks[i + 2].kind == "str":
                    actor = str(body_toks[i + 2].val)
                    break
            if actor is None:
                for i, tk in enumerate(body_toks):
                    if tk.kind == "ident" and (
                        str(tk.val).endswith("EnumerationProjection.statement")
                        or (str(tk.val).endswith(".statement") and str(tk.val).split(".")[0] in mapping_to_model)
                    ):
                        for sub in body_toks[i + 1 : i + 6]:
                            if sub.kind == "str":
                                actor = str(sub.val)
                                break
                        break

            focus_kind = "statement"
            focus_stmt: str | None = None
            for i in range(len(body_toks) - 2):
                if body_toks[i].val == "focus" and body_toks[i + 1].val == ":=":
                    if body_toks[i + 2].kind == "ident" and str(body_toks[i + 2].val).endswith("subject"):
                        focus_kind = "subject"
                        if i + 3 < len(body_toks) and body_toks[i + 3].kind == "str":
                            focus_stmt = str(body_toks[i + 3].val)
                    break
            if any(
                tk.kind == "ident"
                and (
                    str(tk.val).endswith("EnumerationProjection.subject")
                    or (str(tk.val).endswith(".subject") and str(tk.val).split(".")[0] in mapping_to_model)
                )
                for tk in body_toks
            ):
                focus_kind = "subject"
                if focus_stmt is None:
                    # Positional statement string argument on `mapping.subject .rel "statement"`
                    for i, tk in enumerate(body_toks):
                        if tk.kind == "ident" and str(tk.val).endswith(".subject"):
                            for sub in body_toks[i + 1 : i + 5]:
                                if sub.kind == "str":
                                    focus_stmt = str(sub.val)
                                    break
                            break

            _, intro_suffix = _extract_opt_string_after_field(body_toks, "introductionSuffix")
            if (
                any(
                    tk.kind == "ident"
                    and (
                        str(tk.val).endswith("EnumerationProjection.intro")
                        or (str(tk.val).endswith(".intro") and str(tk.val).split(".")[0] in mapping_to_model)
                    )
                    for tk in body_toks
                )
                and intro_suffix is None
            ):
                str_args = [str(tk.val) for tk in body_toks if tk.kind == "str"]
                if len(str_args) >= 2:
                    actor = actor or str_args[0]
                    intro_suffix = str_args[1]

            join_lines = any(
                body_toks[i].val == "joinPrintedLines"
                and i + 2 < len(body_toks)
                and body_toks[i + 1].val == ":="
                and body_toks[i + 2].val == "true"
                for i in range(len(body_toks))
            )
            rec_seps = _extract_string_list_after_field(body_toks, "recordSeparators") or []
            # EnumerationProjection and the builders default absent lists to []
            # and optional strings to none. An explicit expression we cannot
            # resolve is unknown and cannot certify a matching record.
            assigned = {tok.val for tok, nxt in zip(body_toks, body_toks[1:])
                        if tok.kind == "ident" and nxt.val == ":="}
            prereqs = _extract_string_list_after_field(body_toks, "prerequisites") if "prerequisites" in assigned else []
            excs = _extract_string_list_after_field(body_toks, "exceptions") if "exceptions" in assigned else []
            optional = {
                key: _extract_opt_string_after_field(body_toks, key) if key in assigned else (True, None)
                for key in ("territorialScope", "proceduralTiming", "quantityConstraint")
            }

            projections_by_model.setdefault(proj_target, []).append(
                {
                    "declaration": dname,
                    "line": d["line"],
                    "kind": "enumeration",
                    "relation": relation,
                    "actor": actor,
                    "focus": focus_kind,
                    "focusStatement": focus_stmt,
                    "introductionSuffix": intro_suffix,
                    "joinPrintedLines": join_lines,
                    "recordSeparators": rec_seps,
                    "prerequisites": prereqs,
                    "exceptions": excs,
                    **optional,
                }
            )

    # Build Discovery-compatible binding records for `text_mapping_inventory` & `full_article_conclusion`
    requested_keys = {canonical_article_key(a) for a in articles}
    bindings: list[dict[str, Any]] = []
    for mname, anchor in direct_models.items():
        if anchor.law != law_id or anchor.canonical_article not in requested_keys:
            continue
        bindings.append(
            {
                "module": module_name,
                "declaration": mname,
                "directModel": True,
                "registration": anchor.registration,
                "law": anchor.law,
                "edition": anchor.edition,
                "article": f"{anchor.article}.{anchor.dot}" if anchor.dot else anchor.article,
                "suffix": anchor.suffix,
                "paragraph": anchor.paragraph,
                "quotation": anchor.quotation,
                "supporting": anchor.supporting,
                "mappedText": mappings_by_model.get(mname, []),
                "line": anchor.line,
            }
        )

    all_mappings_inv = text_mapping_inventory(bindings, include_terms=True)

    # Per-article simulation & pinpointing
    article_diagnoses: list[dict[str, Any]] = []
    for art_no in articles:
        akey = canonical_article_key(art_no)
        art = resolved.articles[akey]
        units = extract_article_units(art)
        whole = units.get("0", "")
        art_json_val: int | str = f"{art_no.base}.{art_no.dot}" if (isinstance(art_no, ArticleId) and art_no.dot) else (0 if art_no == 0 else article_parts(art_no)[0])
        art_suf_val = 0 if (isinstance(art_no, ArticleId) and art_no.dot) or art_no == 0 else article_parts(art_no)[1]
        key4 = [law_id, resolved.edition, art_json_val, art_suf_val]

        # 1. Validate every unique SourceText anchor (preferring earliest declaration line so reused Readings report once)
        raw_art_anchors = [
            (mname, anc, True)
            for mname, anc in direct_models.items()
            if anc.law == law_id and anc.canonical_article == akey
        ] + [
            (anc.decl_name, anc, False)
            for anc in standalone_sources
            if anc.law == law_id and anc.canonical_article == akey
        ]
        dedup_anchors: dict[tuple[str, str, str], tuple[str, _ExtractedSourceAnchor, bool]] = {}
        for decl_label, anc, is_model in sorted(raw_art_anchors, key=lambda row: (row[1].line, not row[2])):
            sig_key = (anc.edition, anc.paragraph, anc.quotation)
            if sig_key not in dedup_anchors:
                dedup_anchors[sig_key] = (decl_label, anc, is_model)
        art_anchors = list(dedup_anchors.values())

        quotation_issues: list[dict[str, Any]] = []
        edition_mismatches: list[dict[str, Any]] = []
        other_modeled_editions: set[str] = set()
        registered_family_editions = {
            ed_val
            for fam_map in families.values()
            for (lid_val, ed_val) in fam_map.values()
            if lid_val == law_id
        }
        has_target_edition_anchor = any(anc.edition == resolved.edition for _, anc, _ in art_anchors)
        for decl_label, anc, is_model in art_anchors:
            if resolved.pinned and anc.edition != resolved.edition:
                if anc.edition in registered_family_editions and (has_target_edition_anchor or edition is None):
                    other_modeled_editions.add(anc.edition)
                    continue
                edition_mismatches.append(
                    {
                        "declaration": decl_label,
                        "line": anc.line,
                        "declaredEdition": anc.edition,
                        "resolvedEdition": resolved.edition,
                        "isDirectModel": is_model,
                    }
                )
                continue
            unit_text = units.get(anc.paragraph)
            if unit_text is None:
                quotation_issues.append(
                    {
                        "kind": "invalid_paragraph_path",
                        "declaration": decl_label,
                        "line": anc.line,
                        "paragraph": anc.paragraph,
                        "validPaths": sorted(units.keys(), key=_unit_sort_key),
                        "message": (
                            f"Line {anc.line} (`{decl_label}`): paragraph/item path {anc.paragraph!r} "
                            f"does not exist in official article {akey} (valid: {sorted(units.keys(), key=_unit_sort_key)})."
                        ),
                    }
                )
                continue
            item_ord = single_printed_item_ordinal(anc.quotation)
            if (
                item_ord is not None
                and "." not in anc.paragraph
                and f"{anc.paragraph}.{item_ord}" in units
                and anc.quotation != unit_text
            ):
                quotation_issues.append(
                    {
                        "kind": "item_bound_to_parent_paragraph",
                        "declaration": decl_label,
                        "line": anc.line,
                        "paragraph": anc.paragraph,
                        "expectedParagraph": f"{anc.paragraph}.{item_ord}",
                        "message": (
                            f"Line {anc.line} (`{decl_label}`): printed item quotation starts with item #{item_ord} "
                            f"but binds parent paragraph {anc.paragraph!r} instead of exact item path "
                            f"{f'{anc.paragraph}.{item_ord}'!r} (rejected by `Conformance.lean`)."
                        ),
                    }
                )
            first = unit_text.find(anc.quotation)
            if first < 0:
                quotation_issues.append(
                    {
                        "kind": "quotation_mismatch",
                        "declaration": decl_label,
                        "line": anc.line,
                        "paragraph": anc.paragraph,
                        "declaredQuotation": anc.quotation,
                        "officialUnitText": unit_text,
                        "diffHint": _closest_diff_hint(unit_text, anc.quotation),
                        "message": (
                            f"Line {anc.line} (`{decl_label}`): quotation does NOT match official "
                            f"paragraph {anc.paragraph!r} ({_closest_diff_hint(unit_text, anc.quotation)})."
                        ),
                    }
                )
            elif first != unit_text.rfind(anc.quotation):
                quotation_issues.append(
                    {
                        "kind": "ambiguous_repeated_quotation",
                        "declaration": decl_label,
                        "line": anc.line,
                        "paragraph": anc.paragraph,
                        "declaredQuotation": anc.quotation,
                        "message": (
                            f"Line {anc.line} (`{decl_label}`): excerpt quotation occurs multiple times in "
                            f"paragraph {anc.paragraph!r}; `full_article_conclusion` will NOT credit repeated excerpts."
                        ),
                    }
                )

        # 2. Check EnumerationMapping terms outside primary quotation (and whether rescued by supporting)
        mapping_issues: list[dict[str, Any]] = []
        for b in bindings:
            if b["key_check"] if "key_check" in b else ([b["law"], b["edition"], b["article"], b["suffix"]] != key4):
                continue
            same_ed_supp_quotes = [
                s.quotation
                for s in b["supporting"]
                if s.registration == "registered" and s.law == b["law"] and s.edition == b["edition"]
            ]
            for mrow in b["mappedText"]:
                cov = mapped_text_coverage(b["quotation"], mrow["terms"])
                for out_term in cov["outsidePrimaryQuote"]:
                    in_supp = any(out_term in sq for sq in same_ed_supp_quotes)
                    if not in_supp:
                        mapping_issues.append(
                            {
                                "kind": "term_not_in_quotation",
                                "mapping": mrow["mapping"],
                                "model": b["declaration"],
                                "line": mrow["line"],
                                "term": out_term,
                                "diffHint": _closest_diff_hint(b["quotation"], out_term),
                                "message": (
                                    f"Line {mrow['line']} (`{mrow['mapping']}`): mapped term {out_term!r} "
                                    f"is NOT a verbatim substring of `{b['declaration']}`'s quotation "
                                    "(fails `EnumerationMapping.sourceTermsPresent`!)."
                                ),
                            }
                        )
                for amb in cov["ambiguous"]:
                    mapping_issues.append(
                        {
                            "kind": "ambiguous_repeated_term",
                            "mapping": mrow["mapping"],
                            "model": b["declaration"],
                            "line": mrow["line"],
                            "term": amb["term"],
                            "starts": amb["starts"],
                            "message": (
                                f"Line {mrow['line']} (`{mrow['mapping']}`): term {amb['term']!r} occurs "
                                f"{len(amb['starts'])} times independently in `{b['declaration']}`'s quotation "
                                f"at offsets {amb['starts']}; disambiguate with a longer surrounding phrase."
                            ),
                        }
                    )

        # 3. Match `@[norm_projection]` declarations against `CnLawNational.N` records
        nat_records = norms_by_art.get(akey, [])
        record_verified_flags = [False] * len(nat_records)
        verified_model_names: set[str] = set()
        verified_intro_models: set[str] = set()
        projection_issues: list[dict[str, Any]] = []

        for b in bindings:
            if [b["law"], b["edition"], b["article"], b["suffix"]] != key4:
                continue
            mname = b["declaration"]
            projs = projections_by_model.get(mname, [])
            if not projs:
                continue
            all_proj_ok = True
            for proj in projs:
                if proj["kind"] == "organization_actor":
                    matched_idxs = [
                        idx_r
                        for idx_r, r in enumerate(nat_records)
                        if r.read
                        and r.paragraph_path == b["paragraph"]
                        and r.quote == b["quotation"]
                        and r.who in proj["names"]
                    ]
                    if len(matched_idxs) == 1:
                        verified_model_names.add(mname)
                    else:
                        all_proj_ok = False
                        projection_issues.append(
                            {
                                "declaration": proj["declaration"],
                                "line": proj["line"],
                                "message": (
                                    f"Line {proj['line']} (`{proj['declaration']}`): organization actor projection "
                                    f"did not uniquely match a `CnLawNational.N` record at paragraph {b['paragraph']!r}."
                                ),
                            }
                        )
                    continue

                # Check `introductionSuffix`
                if proj["introductionSuffix"] is not None:
                    cand_recs = [
                        r
                        for r in nat_records
                        if r.read and r.paragraph_path == b["paragraph"] and r.printed_item_ordinal is not None
                    ]
                    exp_kind = RELATION_TO_NKIND.get(proj["relation"] or "", "")
                    if (
                        cand_recs
                        and proj["actor"]
                        and proj["introductionSuffix"].endswith("：")
                        and b["quotation"] == proj["actor"] + proj["introductionSuffix"]
                        and all(r.who == proj["actor"] and (not exp_kind or r.kind == exp_kind) for r in cand_recs)
                    ):
                        verified_intro_models.add(mname)
                    else:
                        all_proj_ok = False
                        projection_issues.append(
                            {
                                "declaration": proj["declaration"],
                                "line": proj["line"],
                                "message": (
                                    f"Line {proj['line']} (`{proj['declaration']}`): `introductionSuffix` projection "
                                    "must match `actor ++ introductionSuffix == quotation` ending in '：' and match "
                                    "every printed child item's `(who, kind)`."
                                ),
                            }
                        )
                    continue

                # Standard `EnumerationProjection`: mirror `Comparison.lookup` + `Adapter.projectionRows` / `projectionRecord`
                b_para = b["paragraph"]
                if "." in b_para:
                    parent_p, child_n_str = b_para.split(".", 1)
                    child_n = int(child_n_str) if child_n_str.isdigit() else -1
                    scoped_candidates = [
                        (idx_r, r)
                        for idx_r, r in enumerate(nat_records)
                        if r.read and r.paragraph_path == parent_p and r.printed_item_ordinal == child_n
                    ]
                else:
                    scoped_candidates = [
                        (idx_r, r)
                        for idx_r, r in enumerate(nat_records)
                        if r.read and r.paragraph_path == b_para
                    ]

                src_quote = b["quotation"].replace("\n", "") if proj["joinPrintedLines"] else b["quotation"]
                seps = proj["recordSeparators"]
                if not seps:
                    combined_quote: str | None = "".join(r.quote for _, r in scoped_candidates)
                elif len(scoped_candidates) >= 1 and len(seps) == len(scoped_candidates) - 1 and all(
                    s and all(c in "，；。、：,;" for c in s) for s in seps
                ):
                    combined_quote = scoped_candidates[0][1].quote + "".join(
                        sep + r.quote for sep, (_, r) in zip(seps, scoped_candidates[1:])
                    )
                else:
                    combined_quote = None

                selected_rows: list[tuple[int, NationalNormRecord]] | None = None
                if scoped_candidates and combined_quote == src_quote:
                    selected_rows = scoped_candidates
                else:
                    exact_single = [(idx_r, r) for idx_r, r in scoped_candidates if r.quote == src_quote]
                    if len(exact_single) == 1:
                        selected_rows = exact_single

                if not selected_rows:
                    all_proj_ok = False
                    projection_issues.append(
                        {
                            "declaration": proj["declaration"],
                            "line": proj["line"],
                            "message": (
                                f"Line {proj['line']} (`{proj['declaration']}`): model quotation on paragraph "
                                f"{b_para!r} does not match any `CnLawNational.N` record quote "
                                "(check excerpt boundaries, `joinPrintedLines`, or `recordSeparators`)."
                            ),
                        }
                    )
                    continue

                exp_kind = RELATION_TO_NKIND.get(proj["relation"] or "", None)
                same_kind = (
                    [(idx_r, r) for idx_r, r in selected_rows if r.kind == exp_kind]
                    if exp_kind is not None
                    else selected_rows
                )
                target_pair: tuple[int, NationalNormRecord] | None = None
                if len(same_kind) == 1:
                    target_pair = same_kind[0]
                elif len(same_kind) > 1:
                    if proj["focus"] == "statement" and proj["actor"]:
                        disamb = [(idx_r, r) for idx_r, r in same_kind if r.who == proj["actor"]]
                    elif proj["focus"] == "subject" and proj["focusStatement"]:
                        disamb = [(idx_r, r) for idx_r, r in same_kind if r.what == proj["focusStatement"]]
                    else:
                        disamb = []
                    if len(disamb) == 1:
                        target_pair = disamb[0]

                if target_pair is None:
                    all_proj_ok = False
                    projection_issues.append(
                        {
                            "declaration": proj["declaration"],
                            "line": proj["line"],
                            "message": (
                                f"Line {proj['line']} (`{proj['declaration']}`): could not uniquely resolve "
                                f"record for relation `.{proj['relation']}` among {[r.kind for _, r in selected_rows]}."
                            ),
                        }
                    )
                    continue

                rec_idx, rec = target_pair
                field_mismatches: list[str] = []
                if proj["focus"] == "statement" and proj["actor"] is not None and rec.who != proj["actor"]:
                    field_mismatches.append(f"`actor`={proj['actor']!r} != N.who={rec.who!r}")
                if proj["focus"] == "subject" and proj["focusStatement"] is not None and rec.what != proj["focusStatement"]:
                    field_mismatches.append(f"`focus := .subject {proj['focusStatement']!r}` != N.what={rec.what!r}")
                for key in ("prerequisites", "exceptions", "territorialScope", "proceduralTiming", "quantityConstraint"):
                    if proj[key] is None or proj[key] == (False, None):
                        field_mismatches.append(f"Cannot statically resolve `{key}`")
                if proj["prerequisites"] is not None and list(rec.cond) != proj["prerequisites"]:
                    field_mismatches.append(f"`prerequisites`={proj['prerequisites']!r} != N.cond={list(rec.cond)!r}")
                if proj["exceptions"] is not None and list(rec.exc) != proj["exceptions"]:
                    field_mismatches.append(f"`exceptions`={proj['exceptions']!r} != N.exc={list(rec.exc)!r}")
                if proj["territorialScope"][0] and (proj["territorialScope"][1] or "") != rec.scope:
                    field_mismatches.append(
                        f"`territorialScope`={proj['territorialScope'][1]!r} != N.scope={rec.scope!r}"
                    )
                if proj["proceduralTiming"][0] and (proj["proceduralTiming"][1] or "") != rec.when:
                    field_mismatches.append(
                        f"`proceduralTiming`={proj['proceduralTiming'][1]!r} != N.when={rec.when!r}"
                    )
                if proj["quantityConstraint"][0] and (proj["quantityConstraint"][1] or "") != rec.amt:
                    field_mismatches.append(
                        f"`quantityConstraint`={proj['quantityConstraint'][1]!r} != N.amt={rec.amt!r}"
                    )

                if field_mismatches:
                    all_proj_ok = False
                    projection_issues.append(
                        {
                            "declaration": proj["declaration"],
                            "line": proj["line"],
                            "mismatches": field_mismatches,
                            "message": (
                                f"Line {proj['line']} (`{proj['declaration']}`): structured field mismatch vs "
                                f"`CnLawNational.N` {rec.item_name}[{rec.record_index}]: " + "; ".join(field_mismatches)
                            ),
                        }
                    )
                else:
                    record_verified_flags[rec_idx] = True

            if all_proj_ok:
                verified_model_names.add(mname)

        sim_records: list[dict[str, Any]] = []
        for idx_r, rec in enumerate(nat_records):
            structured = (
                None
                if (not rec.read or rec.kind == "empty")
                else {
                    "kind": f"CnLaw.NKind.{rec.kind}",
                    "who": rec.who,
                    "what": rec.what,
                    "cond": list(rec.cond),
                    "exc": list(rec.exc),
                    "when": rec.when,
                    "amt": rec.amt,
                    "scope": rec.scope,
                    "refs": [str(x) for x in rec.refs],
                }
            )
            sim_records.append(
                {
                    "path": rec.paragraph_path,
                    "quote": rec.quote,
                    "verified": record_verified_flags[idx_r],
                    "structured": structured,
                }
            )

        art_mappings = [r for r in all_mappings_inv if r["key"][:4] == key4]
        verified_mappings = text_mapping_inventory(
            [b for b in bindings if b["declaration"] in verified_model_names]
        )
        intro_mappings = text_mapping_inventory(
            [b for b in bindings if b["declaration"] in (verified_intro_models & verified_model_names)]
        )
        conclusion = full_article_conclusion(
            units,
            art_mappings,
            sim_records,
            [r for r in verified_mappings if r["key"][:4] == key4],
            [r for r in intro_mappings if r["key"][:4] == key4],
        )

        # Also calculate an immediate lexical-mapping-only coverage view (helpful before @[norm_projection] is added)
        unit_offsets, _ = compute_unit_offsets_and_material(units)
        unmapped_with_paths: list[dict[str, Any]] = []
        for span in conclusion.get("unmappedSourceSpans", []):
            # Attribute each unmapped span to its deepest containing paragraph/item unit
            best_path = "0"
            best_len = len(whole) + 1
            for upath, uoff in unit_offsets.items():
                utext = units[upath]
                if upath != "0" and uoff <= span["start"] and span["end"] <= uoff + len(utext):
                    if len(utext) <= best_len:
                        best_path = upath
                        best_len = len(utext)
            unmapped_with_paths.append({**span, "unitPath": best_path})

        n_fidelity_risks = _scan_n_fidelity_risks(units, nat_records)

        article_diagnoses.append(
            {
                "article": akey,
                "label": article_label(art_no) if art_no != 0 else "正文（无条号）",
                "predictedStatus": conclusion["status"],
                "material": conclusion["material"],
                "mapped": conclusion["mapped"],
                "extractedUpperBound": conclusion["extracted"],
                "unmappedSourceSpans": unmapped_with_paths,
                "ambiguousSourceSpans": conclusion.get("ambiguousSourceSpans", []),
                "unverifiedSourceSpans": conclusion.get("unverifiedSourceSpans", []),
                "uncheckedRecords": conclusion.get("uncheckedRecords", []),
                "normExtractionReview": conclusion.get("normExtractionReview", []),
                "quotationIssues": quotation_issues,
                "editionMismatches": edition_mismatches,
                "otherModeledEditions": sorted(other_modeled_editions),
                "mappingIssues": mapping_issues,
                "projectionIssues": projection_issues,
                "nFidelityRisks": n_fidelity_risks,
            }
        )

    elapsed_ms = round((time.perf_counter() - started) * 1000.0, 2)
    has_errors = bool(
        hygiene_errors
        or guard_errors
        or structural_warnings
        or any(
            ad["quotationIssues"]
            or ad["editionMismatches"]
            or ad["mappingIssues"]
            or ad["projectionIssues"]
            or ad["unmappedSourceSpans"]
            or ad["ambiguousSourceSpans"]
            for ad in article_diagnoses
        )
    )
    return {
        "mode": "diagnose",
        "disclaimer": PREFLIGHT_DISCLAIMER,
        "lawId": law_id,
        "titleZh": resolved.title_zh,
        "edition": resolved.edition,
        "effectiveDate": resolved.effective_date,
        "provenance": resolved.provenance,
        "pinned": resolved.pinned,
        "registeredCompleteText": resolved.registered_complete_text,
        "sourceLabel": resolved.source_label,
        "leanFile": lf.as_posix(),
        "module": module_name,
        "elapsedMs": elapsed_ms,
        "cleanLexicalMapping": not has_errors,
        "hygieneErrors": hygiene_errors,
        "guardErrors": guard_errors,
        "structuralWarnings": structural_warnings,
        "articles": article_diagnoses,
    }


# ---------------------------------------------------------------------------
# Subcommand 3: `scaffold` — Deterministic, zero-`sorry` Lean 4 boilerplate generator
# ---------------------------------------------------------------------------


def _validate_lean_namespace(ns: str) -> str:
    cleaned = ns.strip()
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*", cleaned):
        raise ValueError(f"Invalid Lean 4 namespace: {ns!r}")
    return cleaned


def _render_source_expr(law_id: str, edition: str, art_no: ArticleNumber, path: str, quote: str) -> str:
    art_expr = lean_article_id(art_no)
    if law_id == "cn_01_001" and edition == "2018-03-11":
        return f"constitutionFamily.source .amended2018 {art_expr} {lean_str(path)} {lean_str(quote)}"
    return (
        f"CnLaw.LawSource.SourceText.inEdition ⟨{lean_str(law_id)}, {lean_str(edition)}⟩ "
        f"{art_expr} {lean_str(path)} {lean_str(quote)}"
    )


def _ident_suffix_for_article(art_no: ArticleNumber) -> str:
    if art_no == 0:
        return "Body"
    if isinstance(art_no, ArticleId) and art_no.dot:
        return f"{art_no.base}_dot_{art_no.dot}"
    base, suf = article_parts(art_no)
    return f"{base}_{suf}" if suf else str(base)


def scaffold_lean_module(
    law_id: str,
    articles: list[ArticleNumber],
    namespace: str,
    *,
    edition: str | None = None,
    source_file: Path | None = None,
    root: Path = ROOT,
) -> str:
    """Emit deterministic, verbatim-accurate Lean 4 source boilerplate with explicit `-- TODO:` markers
    and ZERO `sorry`, custom `axiom`, vacuous `True` theorems, or fake shell models."""
    ns = _validate_lean_namespace(namespace)
    inspection = inspect_articles(
        law_id, articles, edition=edition, source_file=source_file, root=root
    )
    use_constitution_family = law_id == "cn_01_001" and inspection["edition"] == "2018-03-11"

    lines: list[str] = [
        "import CnLaw.Kernel.LegalModel.Attributes",
        "import CnLaw.Kernel.LegalModel.Builders",
        "import CnLaw.Semantics.Shared.ActionVocabulary",
    ]
    if use_constitution_family:
        lines.append("import CnLaw.Semantics.Constitution.Editions")

    art_labels = "、".join(a["label"] for a in inspection["articles"])
    lines.extend(
        [
            "",
            "/-!",
            f"# {inspection['titleZh']}（{art_labels}）形式化模型草稿",
            "",
            f"- **法源身份**：`{law_id}`（《{inspection['titleZh']}》）",
            f"- **版别日期（edition）**：`{inspection['edition']}`",
            f"- **施行日期（effective）**：`{inspection['effectiveDate']}`",
            f"- **原文来源**：`{inspection['sourceLabel']}`"
            + ("（未固定离线预览，提交前须接入正式语料摘要！）" if not inspection["pinned"] else ""),
            "",
            "## 已定位条款",
        ]
    )
    for art_rep in inspection["articles"]:
        lines.append(
            f"- {art_rep['label']}（`{art_rep['leanArticleId']}`）："
            f"共 {art_rep['materialChars']} 个实质字符，{len(art_rep['records'])} 条 `CnLawNational.N` 抽取规范。"
        )
    lines.extend(
        [
            "",
            "## 计量口径与模型边界",
            "-- TODO: 说明本专题精确计量口径（金额统一为整数“分”、比例为正分母有理数、缺证条件保持三值或 Option fail-closed）",
            "-- TODO: 说明本专题模型边界、需外部核定的事实输入（externalFacts），并确认遵守反隐藏冲突铁律（No-Hiding Rule）。",
            "-/",
            "",
            f"namespace {ns}",
            "",
        ]
    )
    if use_constitution_family:
        lines.extend(["open CnLaw.Semantics.Constitution", ""])

    lines.extend(
        [
            "/-! ## 共用局部类型（按法、按条限定作用域，遵守法律术语相对性） -/",
            "",
            "-- TODO [1. 实质表示类型]: 定义本专题有限动作枚举（标注 `@[legal_model, legal_action]` 并绑定唯一",
            "-- `Shared.ActionVocabulary.Action` 适配器）或非动作主体/事项枚举（标注 `@[legal_model, legal_non_action]`）。",
            "-- 纯范围外或缺证技术状态构造子须显式标注 `attribute [legal_auxiliary \"具体理由\"]`，严禁伪造空壳占位规则。",
            "",
        ]
    )

    for art_no, art_rep in zip(articles, inspection["articles"]):
        art_ident = _ident_suffix_for_article(art_no)
        lines.append(
            f"/-! ## {art_rep['label']}（实质字符：{art_rep['materialChars']}；"
            f"抽取规范：{len(art_rep['records'])}） -/"
        )
        lines.append("")
        for w in art_rep["warnings"]:
            if w["severity"] in ("ceiling", "warning", "info"):
                for wline in str(w["message"]).splitlines():
                    lines.append(f"-- [{w['severity'].upper()}: {w['code']}] {wline}")
        if art_rep["warnings"]:
            lines.append("")

        unit_map = {u["path"]: u for u in art_rep["units"]}
        para_paths = [u["path"] for u in art_rep["units"] if u["path"] != "0" and "." not in u["path"]]
        children_by_para: dict[str, list[dict[str, Any]]] = {}
        for u in art_rep["units"]:
            if "." in u["path"]:
                p_head = u["path"].split(".", 1)[0]
                children_by_para.setdefault(p_head, []).append(u)

        recs_by_para: dict[str, list[dict[str, Any]]] = {}
        for r in art_rep["records"]:
            recs_by_para.setdefault(r["paragraphPath"], []).append(r)

        for p_path in para_paths:
            p_unit = unit_map[p_path]
            child_units = children_by_para.get(p_path, [])
            p_recs = recs_by_para.get(p_path, [])

            lines.append(
                f"/-! ### {art_rep['label']}第{p_path}款"
                + (f"（含 {len(child_units)} 个印刷项）" if child_units else "")
                + f" · 实质字符 {p_unit['materialChars']} -/"
            )
            lines.append("")

            if not child_units:
                reading_name = f"art{art_ident}_p{p_path}_reading"
                src_expr = _render_source_expr(
                    law_id, inspection["edition"], art_no, p_path, p_unit["text"]
                )
                lines.extend(
                    [
                        f"def {reading_name} : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText where",
                        f"  source := {src_expr}",
                        "  methods := [.literal]",
                        '  conclusion := "TODO: 填写从本款原文得出的具体法律解释结论（勿复述空标签）"',
                        '  scopeNote := "TODO: 填写本款适用边界、不能推出的判断及待核外部事实"',
                        "",
                    ]
                )
            else:
                intro_line = p_unit["text"].split("\n", 1)[0]
                intro_reading_name = f"art{art_ident}_p{p_path}_introReading"
                intro_src_expr = _render_source_expr(
                    law_id, inspection["edition"], art_no, p_path, intro_line
                )
                lines.extend(
                    [
                        f"-- 第{p_path}款统领句（印刷项逐项定位见下方 `{p_path}.1` .. `{p_path}.{len(child_units)}`）",
                        f"def {intro_reading_name} : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText where",
                        f"  source := {intro_src_expr}",
                        "  methods := [.literal]",
                        '  conclusion := "TODO: 填写第' + p_path + '款统领句共同主体与规范关系说明"',
                        '  scopeNote := "TODO: 仅确认统领句共同主体与关系，具体事项及条件按各印刷项分别核验"',
                        "",
                    ]
                )
                for c_unit in child_units:
                    c_path = c_unit["path"]
                    c_ident = c_path.replace(".", "_")
                    c_reading_name = f"art{art_ident}_p{c_ident}_reading"
                    c_src_expr = _render_source_expr(
                        law_id, inspection["edition"], art_no, c_path, c_unit["text"]
                    )
                    lines.extend(
                        [
                            f"def {c_reading_name} : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText where",
                            f"  source := {c_src_expr}",
                            "  methods := [.literal]",
                            f'  conclusion := "TODO: 填写路径 {c_path} 的具体解释结论"',
                            f'  scopeNote := "TODO: 填写路径 {c_path} 的适用范围与外部事实条件"',
                            "",
                        ]
                    )

            # Structured comments for every `CnLawNational.N` record in this paragraph
            if not p_recs:
                lines.append(f"-- [CnLawNational.N] 第{p_path}款当前无已抽取记录。")
                lines.append("")
            for r in p_recs:
                rel = r["enumerationRelation"]
                loc_tag = r["printedItemPath"] or r["paragraphPath"]
                lines.append(
                    f"-- [CnLawNational.N {r['item']}[{r['recordIndex']}] @ path={loc_tag!r}]"
                )
                lines.append(
                    f"--   kind  := .{r['kind']}  (EnumerationRelation: .{rel}"
                    + ("" if r["relationSupported"] else " [UNSUPPORTED IN KERNEL UNTIL PATCHED]")
                    + ")"
                )
                lines.append(f"--   who   := {lean_str(r['who'])}")
                lines.append(f"--   what  := {lean_str(r['what'])}")
                lines.append(
                    f"--   cond  := [{' , '.join(lean_str(c) for c in r['cond'])}]"
                    if r["cond"]
                    else "--   cond  := []"
                )
                if r["exc"]:
                    lines.append(f"--   exc   := [{', '.join(lean_str(e) for e in r['exc'])}]")
                if r["when"]:
                    lines.append(f"--   when  := {lean_str(r['when'])}  (proceduralTiming := some {lean_str(r['when'])})")
                if r["amt"]:
                    lines.append(f"--   amt   := {lean_str(r['amt'])}  (quantityConstraint := some {lean_str(r['amt'])})")
                if r["scope"]:
                    lines.append(f"--   scope := {lean_str(r['scope'])}  (territorialScope := some {lean_str(r['scope'])})")
                lines.append(f"--   quote := {lean_str(r['quote'])}")
                for note in r["notes"]:
                    lines.append(f"--   note  : {note}")
                prereq_lit = "[" + ", ".join(lean_str(c) for c in r["cond"]) + "]"
                extra_proj_fields: list[str] = []
                if r["exc"]:
                    extra_proj_fields.append("exceptions := [" + ", ".join(lean_str(e) for e in r["exc"]) + "]")
                if r["scope"]:
                    extra_proj_fields.append(f"territorialScope := some {lean_str(r['scope'])}")
                if r["when"]:
                    extra_proj_fields.append(f"proceduralTiming := some {lean_str(r['when'])}")
                if r["amt"]:
                    extra_proj_fields.append(f"quantityConstraint := some {lean_str(r['amt'])}")
                if r["quoteLocationStatus"] == "joined_printed_lines":
                    extra_proj_fields.append("joinPrintedLines := true")
                extra_str = (", " + ", ".join(extra_proj_fields)) if extra_proj_fields else ""
                lines.extend(
                    [
                        f"-- TODO [2. 规则与映射 ({r['item']}[{r['recordIndex']}])]: 编写实质可执行规则函数、直接 `@[legal_model] LegalModel`",
                        f"--   与 `@[legal_model] EnumerationMapping`（覆盖本段全部实质字符；多构造子枚举严禁使用 `mapSingle`，",
                        f"--   须优先使用 `mapSingleExplicit` / `mapEntries` / `mapAtoms`），再启用如下对照投影：",
                        f"--   @[legal_model] def <TODO_MappingName> :=",
                        f"--     <TODO_ModelName>.mapSingleExplicit {lean_str(r['what'] or r['quote'])} [.<TODO_Ctor>]",
                        f"--   @[norm_projection] def art{art_ident}_p{loc_tag.replace('.', '_')}_proj{r['recordIndex']} :",
                        f"--       CnLaw.LegalModel.EnumerationProjection <TODO_ModelName> :=",
                        f"--     {{ relation := .{rel}, actor := {lean_str(r['who'])}, prerequisites := {prereq_lit}{extra_str}",
                        "--       -- 提示：确保 decode 真正检查输入文本（严禁 `fun _ => some ...`）；必要时补充 wrongActors / wrongStatements 负向回归",
                        "--       decode := <TODO_MappingName>.decode, auditModelOmissions := true }",
                        "",
                    ]
                )

        lines.extend(
            [
                f"-- TODO [3. {art_rep['label']}完备边界定理与反例]:",
                "--   1. 证明主规则函数的充要条件定理（`↔`）及缺证/异常输入边界定理（拒绝空真命题）；",
                "--   2. 若发现条文存在边界真空、算术断崖或多重解释分歧，按反隐藏冲突铁律忠实证明反例并登记复核；",
                "--   3. 完成后运行 `python scripts/normverify_scaffold.py diagnose` 与 `semantic_mutation_check.py` 核验。",
                "",
            ]
        )

    lines.append(f"end {ns}")
    lines.append("")
    return "\n".join(lines)


# ---------------------------------------------------------------------------
# Human-readable CLI formatters & entrypoint
# ---------------------------------------------------------------------------


def _format_inspect_human(report: dict[str, Any]) -> str:
    out: list[str] = []
    pin_tag = f"PINNED [{report['provenance']}]" if report["pinned"] else "UNPINNED PREVIEW"
    out.append(
        f"=== NormVerify Inspect: {report['lawId']} 《{report['titleZh']}》 "
        f"(edition={report['edition']}, effective={report['effectiveDate']}) [{pin_tag}] ({report['elapsedMs']} ms) ==="
    )
    out.append(f"Source: {report['sourceLabel']}")
    for note in report.get("notes", []):
        out.append(f"  {note}")
    for art in report["articles"]:
        verdict_hint = (
            "READY FOR COMPLETE (no upstream N ceilings detected)"
            if art["upstreamCompleteAchievable"]
            else "UPSTREAM CEILING / ACTION NEEDED (see warnings below)"
        )
        out.append("")
        out.append(
            f"--- {art['label']} (key={art['article']}, lean={art['leanArticleId']}) | "
            f"material={art['materialChars']} chars (N-quote covered={art['quoteCoveredMaterialChars']}, "
            f"with-intro={art['achievableMaterialCharsWithIntro']}) | {verdict_hint} ---"
        )
        out.append("  [Official Units]")
        for u in art["units"]:
            out.append(
                f"    path={u['path']!r:<6} offset={str(u['offset']):<4} "
                f"material={u['materialChars']:<3} chars={u['charLength']:<3} "
                f"quote={json.dumps(u['text'], ensure_ascii=False)}"
            )
        out.append(f"  [CnLawNational.N Records ({len(art['records'])})]")
        for r in art["records"]:
            loc_str = (
                f"{r['paragraphPath']!r} (printed item -> {r['printedItemPath']!r})"
                if r["printedItemPath"]
                else repr(r["paragraphPath"])
            )
            out.append(
                f"    - {r['item']}[{r['recordIndex']}] path={loc_str} read={r['read']} "
                f"kind=.{r['kind']} (relation=.{r['enumerationRelation']}) locStatus={r['quoteLocationStatus']}"
            )
            out.append(f"        who  : {json.dumps(r['who'], ensure_ascii=False)}")
            out.append(f"        what : {json.dumps(r['what'], ensure_ascii=False)}")
            out.append(
                f"        cond : {json.dumps(r['cond'], ensure_ascii=False)} | "
                f"exc: {json.dumps(r['exc'], ensure_ascii=False)}"
            )
            out.append(
                f"        when : {json.dumps(r['when'], ensure_ascii=False)} | "
                f"amt: {json.dumps(r['amt'], ensure_ascii=False)} | "
                f"scope: {json.dumps(r['scope'], ensure_ascii=False)}"
            )
            out.append(f"        quote: {json.dumps(r['quote'], ensure_ascii=False)}")
            for n in r["notes"]:
                out.append(f"        note : {n}")
        if art["uncoveredByNationalQuotes"]:
            out.append("  [Material Spans NOT Covered by CnLawNational.N Quotes]")
            for sp in art["uncoveredByNationalQuotes"]:
                out.append(
                    f"    ! [{sp['start']}..{sp['end']}] {json.dumps(sp['text'], ensure_ascii=False)}"
                )
        if art["warnings"]:
            out.append("  [Pre-Flight Warnings & Ceilings]")
            for w in art["warnings"]:
                out.append(f"    * [{w['severity'].upper()}: {w['code']}] {w['message']}")
    return "\n".join(out)


def _format_diagnose_human(report: dict[str, Any]) -> str:
    out: list[str] = [report["disclaimer"]]
    pin_tag = f"PINNED [{report['provenance']}]" if report["pinned"] else "UNPINNED PREVIEW"
    out.append(
        f"=== NormVerify Diagnose: {report['leanFile']} -> {report['lawId']} 《{report['titleZh']}》 "
        f"(edition={report['edition']}) [{pin_tag}] ({report['elapsedMs']} ms) ==="
    )
    if not report["pinned"]:
        out.append(f"  {UNPINNED_PREVIEW_BANNER}")
    for h in report["hygieneErrors"]:
        out.append(f"  [HYGIENE ERROR] {h['message']}")
    for ge in report.get("guardErrors", []):
        out.append(f"  [GUARD ERROR: {ge['code']}] {ge['message']}")
    for sw in report["structuralWarnings"]:
        out.append(f"  [STRUCTURAL WARNING] {sw['message']}")
    for art in report["articles"]:
        out.append("")
        out.append(
            f"--- {art['label']} (key={art['article']}) | "
            f"predictedStatus={art['predictedStatus']} | "
            f"mapped={art['mapped']}/{art['material']} material chars | "
            f"projectedExtracted={art['extractedUpperBound']}/{art['material']} ---"
        )
        for em in art["editionMismatches"]:
            out.append(
                f"  [EDITION MISMATCH] Line {em['line']} (`{em['declaration']}`): "
                f"declared {em['declaredEdition']!r} != official {em['resolvedEdition']!r}"
            )
        for qi in art["quotationIssues"]:
            out.append(f"  [QUOTATION ISSUE: {qi['kind']}] {qi['message']}")
        for mi in art["mappingIssues"]:
            out.append(f"  [MAPPING ISSUE: {mi['kind']}] {mi['message']}")
        for pi in art["projectionIssues"]:
            out.append(f"  [PROJECTION ISSUE] {pi['message']}")
        for rf in art.get("nFidelityRisks", []):
            out.append(f"  [N-FIDELITY RISK: {rf['code']}] {rf['message']}")
        if art["unmappedSourceSpans"]:
            out.append(f"  [UNMAPPED MATERIAL SPANS ({len(art['unmappedSourceSpans'])})]")
            for sp in art["unmappedSourceSpans"]:
                out.append(
                    f"    - [{sp['start']}..{sp['end']}] (unit {sp['unitPath']!r}): "
                    f"{json.dumps(sp['text'], ensure_ascii=False)}"
                )
        if art["ambiguousSourceSpans"]:
            out.append(f"  [AMBIGUOUS / REPEATED SPANS ({len(art['ambiguousSourceSpans'])})]")
            for sp in art["ambiguousSourceSpans"]:
                out.append(f"    - [{sp['start']}..{sp['end']}]: {json.dumps(sp['text'], ensure_ascii=False)}")
        if art["uncheckedRecords"]:
            out.append(f"  [UNCHECKED CnLawNational.N RECORDS ({len(art['uncheckedRecords'])})]")
            for rec in art["uncheckedRecords"]:
                out.append(
                    f"    - path={rec['path']!r} quote={json.dumps(rec['quote'], ensure_ascii=False)}"
                )
        if (
            not art["editionMismatches"]
            and not art["quotationIssues"]
            and not art["mappingIssues"]
            and not art["projectionIssues"]
            and not art["unmappedSourceSpans"]
            and not art["ambiguousSourceSpans"]
            and not art["uncheckedRecords"]
            and art["predictedStatus"] == "complete"
        ):
            out.append("  [OK] Pre-flight lexical & record simulation reached 100% material coverage!")
    return "\n".join(out)


def build_arg_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="subcommand", required=True)

    def add_common(p: argparse.ArgumentParser) -> None:
        p.add_argument("--law-id", required=True, help="Registered national law ID, e.g. cn_01_001 or cn_03_001")
        p.add_argument(
            "--articles",
            required=True,
            nargs="+",
            help="Target article number(s), e.g. 97 98 99, 939-943, 17_1, 91.03, or 第九十七条",
        )
        p.add_argument("--edition", help="Optional explicit YYYY-MM-DD edition key")
        p.add_argument(
            "--source-file",
            type=Path,
            help="Optional developer file/directory for offline preview (clearly labeled as unpinned preview)",
        )

    p_inspect = sub.add_parser("inspect", help="Inspect official article tree, material counts & CnLawNational.N ceilings")
    add_common(p_inspect)
    p_inspect.add_argument("--json", action="store_true", help="Emit deterministic UTF-8 JSON report")

    p_diag = sub.add_parser("diagnose", help="Fast (<0.2s, zero lake) pre-flight check of a draft Lean module")
    add_common(p_diag)
    p_diag.add_argument(
        "--lean-file",
        "--file",
        dest="lean_file",
        required=True,
        type=Path,
        help="Draft Lean 4 file to diagnose (accepts --lean-file or --file)",
    )
    p_diag.add_argument("--json", action="store_true", help="Emit deterministic UTF-8 JSON report")
    p_diag.add_argument(
        "--strict",
        action="store_true",
        help="Exit with code 1 if any hygiene, quotation, mapping, projection, or unmapped-span issue is found",
    )

    p_scaf = sub.add_parser("scaffold", help="Emit deterministic, zero-sorry verbatim Lean 4 boilerplate")
    add_common(p_scaf)
    p_scaf.add_argument("--namespace", required=True, help="Target Lean 4 namespace, e.g. CnLaw.Semantics.Constitution.Demo")
    p_scaf.add_argument("--output", type=Path, help="Optional output .lean path (writes UTF-8 with LF newlines)")

    return parser


def main(argv: list[str] | None = None, *, root: Path = ROOT) -> int:
    parser = build_arg_parser()
    args = parser.parse_args(argv)
    try:
        articles = parse_article_specs(args.articles)
        if args.subcommand == "inspect":
            report = inspect_articles(
                args.law_id,
                articles,
                edition=args.edition,
                source_file=args.source_file,
                root=root,
            )
            if args.json:
                print(json.dumps(report, ensure_ascii=False, indent=2))
            else:
                print(_format_inspect_human(report))
            return 0

        if args.subcommand == "diagnose":
            report = diagnose_lean_file(
                args.law_id,
                articles,
                args.lean_file,
                edition=args.edition,
                source_file=args.source_file,
                root=root,
            )
            if args.json:
                print(json.dumps(report, ensure_ascii=False, indent=2))
            else:
                print(_format_diagnose_human(report))
            if args.strict and not report["cleanLexicalMapping"]:
                return 1
            return 0

        if args.subcommand == "scaffold":
            content = scaffold_lean_module(
                args.law_id,
                articles,
                args.namespace,
                edition=args.edition,
                source_file=args.source_file,
                root=root,
            )
            if args.output is not None:
                args.output.parent.mkdir(parents=True, exist_ok=True)
                args.output.write_text(content, encoding="utf-8", newline="\n")
                print(f"Scaffold written to {args.output.as_posix()} ({len(content.splitlines())} lines)")
            else:
                sys.stdout.write(content)
            return 0
    except (SourceResolutionError, ValueError, FileNotFoundError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
