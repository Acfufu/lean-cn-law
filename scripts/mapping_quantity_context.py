"""Recover explicitly scoped quantities before a mapping row is flattened.

A table can declare a common scale. A labelled series can declare a shared
unit or an explicit correspondence ('respectively'). Never import evidence
from the other language, or use the numbers themselves to identify a tier.
"""

from __future__ import annotations

import re
import unicodedata
from dataclasses import dataclass
from fractions import Fraction

from legal_numeric_parse import CN_INT_N, CN_N, parse_cn_number


@dataclass(frozen=True)
class Claim:
    owner: str
    tier: str
    mode: str
    values: tuple[Fraction, ...]

    def compatible(self, other: Claim) -> bool:
        if self.owner != other.owner or len(self.values) != len(other.values):
            return False
        # A qualifier present on only one side needs another shared anchor.
        if (self.tier, self.mode) == (other.tier, other.mode):
            return True
        if self.tier and other.tier and self.tier != other.tier:
            return False
        if self.mode and other.mode and self.mode != other.mode:
            return False
        return bool(self.tier and self.tier == other.tier or self.mode and self.mode == other.mode)


def _assignment(edges, forbidden=None):
    """One full bipartite matching, or None. Only identity evidence enters edges."""
    mate = {}

    def augment(i, seen):
        for j in edges[i]:
            if j in seen or (i, j) == forbidden:
                continue
            seen.add(j)
            if j not in mate or augment(mate[j], seen):
                mate[j] = i
                return True
        return False

    if not all(augment(i, set()) for i in range(len(edges))):
        return None
    return {i: j for j, i in mate.items()}


def _forced(edges):
    # Removing a forced edge destroys every full matching. No full matching
    # at all is an evidence gap, never evidence for a particular comparison.
    witness = _assignment(edges)
    if not witness:
        return {}
    return {i: j for i, j in witness.items() if _assignment(edges, (i, j)) is None}


def _compare(unit, left, right, paired, pending):
    if not left or len(left) != len(right) or len(left) > 16:
        pending.add(unit + "@incomplete-series")
        return
    edges = [[j for j, b in enumerate(right) if a.compatible(b)] for a in left]
    fixed = _forced(edges)
    if len(fixed) != len(left):
        pending.add(unit + "@ambiguous-series")
    for i, j in fixed.items():
        a, b = left[i], right[j]
        keys = [a.owner]
        if a.tier and a.tier == b.tier:
            keys.append(a.tier)
        if a.mode and a.mode == b.mode:
            keys.append(a.mode)
        for edge, x, y in zip(("",) if len(a.values) == 1 else ("floor", "ceiling"), a.values, b.values):
            name = "/".join(keys + ([edge] if edge else []))
            # Shared qualifiers describe a pair but need not identify it.
            # Only disambiguate after matching, never align by position.
            key = f"amount/{unit}@{name}"
            if key in paired:
                key += f" [ZH {i + 1}, EN {j + 1}]"
            paired[key] = (str(x), str(y))


# Take declarations from the adjacent paragraph or from a column header.
# Amounts used in examples, older tables and inline model code are not defaults.
_SCALE = re.compile(
    r"(?:^|[。！？.;]\s*)(?:下表|本表|表中)(?:所列)?(?:金额|罚款)?(?:的)?单位(?:为|是|:)\s*(?:人民币)?(万元|亿元|元)"
    r"|(?:^|[。！？.;]\s*)(?:(?:the|this) table (?:is|(?:gives|shows|lists) (?:inclusive )?amounts)"
    r"|amounts in (?:the|this) table are) in (?:units of )?(?:CNY|RMB|yuan)\b"
    r"(?:\s+(10,000|100,000,000))?(?=\s*(?:$|[.;](?!\d)))", re.I,
)
_HEADER_SCALE = re.compile(r"\((?:人民币)?(万元|亿元|元|(?:CNY|RMB)(?: 10,000| 100,000,000)?)\)", re.I)
_OWNERS = {
    "actor": r"行为人|actor(?:'s)?|offender(?:'s)?",
    "personnel": r"(?:直接责任)?人员|personnel|responsible persons?",
    "organization": r"单位|机构|企业|entity|organization|institution|company",
    "individual": r"个人|individual",
}
_GROUPED = r"\d{1,3}(?:,\d{3})+"
_INT = rf"(?:{_GROUPED}|{CN_INT_N})"
_INTERVAL = re.compile(rf"({_INT})\s*(?:至|到|[-–—]|\bto\b)\s*({_INT})", re.I)
_MODE = {"optional": r"可(?:以)?(?:并)?处|optional", "mandatory": r"(?:应当)?(?:并)?处|mandatory"}


def _scale(s):
    if not s:
        return 1
    return 10000 if s.endswith(("万元", "10,000")) else 100000000 if s.endswith(("亿元", "100,000,000")) else 1


def table_scale(paragraph: str):
    clean = re.sub(r"`[^`]*`", "", paragraph).replace("*", "").strip()
    matches = list(_SCALE.finditer(clean))
    if not matches:
        return None
    if len(matches) != 1:
        return 0
    return _scale(matches[0][1] or matches[0][2])


def _number(s):
    if len(s) > 24 or re.fullmatch(r"[一二三四五六七八九两]{2,}", s):
        return None
    return parse_cn_number(s.replace(",", ""))


def _values(raw, scale=1):
    values = tuple(_number(x) for x in raw)
    if None in values or len(values) == 2 and values[0] > values[1]:
        return ()
    return tuple(n * scale for n in values)


def _cell(owner, text, scale):
    claims = []
    for part in re.split(r"、|;|,(?!\d)", text):
        m = _INTERVAL.search(part)
        if not m or part[m.end():].strip():
            return ()
        prefix = re.sub(r"^\s*then\s+", "", part[:m.start()], flags=re.I).strip()
        tier = _tier(prefix)
        if not tier and _LABEL.search(prefix):
            return ()
        prefix = _LABEL.sub("", prefix).strip()
        mode = next((k for k, p in _MODE.items() if re.fullmatch(p, prefix, re.I)), "")
        if prefix and not mode:
            return ()
        if scale != 1 and re.search(r"[亿万]", m[0]):
            return ()
        values = _values(m.groups(), scale)
        if not values:
            return ()
        claims.append(Claim("fine/" + owner, tier, mode, values))
    return claims


def fine_column_owner(header):
    title = _HEADER_SCALE.sub("", unicodedata.normalize("NFKC", header)).strip()
    return next((k for k, p in _OWNERS.items()
                 if re.fullmatch(rf"(?:{p})\s*(?:罚款|fine(?:s| range)?)", title, re.I)), "")


def column_claims(headers, cells, scale):
    """None means no relevant columns. An empty tuple means unsafe to compare."""
    claims = []
    seen = set()
    for header, cell in zip(headers, cells):
        h = unicodedata.normalize("NFKC", header).strip()
        unit = _HEADER_SCALE.search(h)
        owner = fine_column_owner(header)
        if not owner:
            continue
        if owner in seen or scale == 0 or len(_HEADER_SCALE.findall(h)) > 1:
            return ()
        seen.add(owner)
        local = _scale(unit[1]) if unit else scale
        if not local or scale and local != scale:
            return ()
        group = _cell(owner, unicodedata.normalize("NFKC", cell), local)
        if not group:
            return ()
        claims.extend(group)
    return tuple(claims) if seen else None



_LABELS = {
    "critical": r"特别重大|(?:especially|particularly|extraordinarily) (?:major|serious)",
    "major": r"重大|major",
    "elevated": r"较大|relatively (?:major|large|serious)",
    "general": r"一般|普通|general|ordinary",
    "minor": r"轻微|minor",
    "aggravated": r"加重|aggravated",
    "first": r"首次|first",
    "repeat": r"再次|重复|repeat(?:ed)?",
}
_LABEL = re.compile(r"(?<![A-Za-z])(?:" + "|".join(
    rf"(?P<{k}>{v})" for k, v in _LABELS.items()) + r")(?:档| tier)?(?![A-Za-z])", re.I)


def split_severity(text: str):
    """Preserve graded labels before a generic modifier can match their suffix."""
    grades = []

    def take(match):
        if match.lastgroup in {"critical", "major", "elevated"}:
            grades.append(match.lastgroup)
            return " "
        return match[0]

    return _LABEL.sub(take, text), grades


def plain_tier(text: str) -> bool:
    """One explicit tier and only a copula around a previously parsed amount."""
    rest, count = _LABEL.subn(" ", text)
    return count == 1 and bool(re.fullmatch(
        r"\s*(?:(?:为|是|is)\s*)?[:：]?\s*(?:的\s*)?#\s*", rest, re.I))


def _tier(text):
    labels = [m.lastgroup for m in _LABEL.finditer(text)]
    return labels[0] if len(labels) == 1 else ""


# Bind labels in each language first. An order in one document is not a
# correspondence across documents. Require one common basis and sanction.
_RATE_UNIT = r"(?:%|percent\b)"
# Consume the whole interval before considering a single rate. The first
# endpoint may repeat the unit. Never pair a ceiling as a standalone rate.
_RATE_NUMBER = rf"(?:{_GROUPED}(?:\.\d+)?|{CN_N})"
_RATE = re.compile(
    rf"(?<![.\d+−–—-])(?<!\d,)(?:({_RATE_NUMBER})\s*(?:{_RATE_UNIT}\s*)?(?:至|到|[-–—]|\bto\b)\s*)?"
    rf"({_RATE_NUMBER})\s*{_RATE_UNIT}", re.I,
)
_BASES = {
    "annual-income": r"年收入|annual income|(?:preceding|previous|last) year['’]s income",
    "turnover": r"营业额|turnover",
    "gains": r"违法所得|illegal gains",
}


_SUBJECTS = {
    "organization": r"单位|机构|企业|\b(?:units?|entit(?:y|ies)|organi[sz]ations?|institutions?|companies|company)\b",
    "individual": r"个人|自然人|\bindividuals?\b",
    "principal": r"主要负责人|\bprincipal person in charge\b",
    "personnel": r"责任人员|\b(?:responsible persons?|personnel)\b",
    "actor": r"行为人|\b(?:actors?|offenders?)\b",
}


def _fine_owner(text):
    subjects = [key for key, pattern in _SUBJECTS.items() if re.search(pattern, text, re.I)]
    if len(subjects) > 1:
        return ""
    if re.search(r"可(?:以)?(?:并)?处|应当|必须|不得|\b(?:optional|mandatory|may|must|shall|not)\b", text, re.I):
        return ""
    return "/".join(["fine", *subjects])


def _rates(part, owner, matches):
    tiers = [m.lastgroup for m in _LABEL.finditer(part)]
    if (len(tiers) != len(matches) or len(tiers) != len(set(tiers))
            or re.search(rf"{_RATE_UNIT}|\d", _RATE.sub(" ", part), re.I)
            or len(re.findall(r"分别|\brespectively\b", part, re.I)) != 1):
        return ()
    bases = [key for key, pattern in _BASES.items() for _ in re.finditer(pattern, part, re.I)]
    if len(bases) != 1 or len(tiers) < 2:
        return ()
    values = [_values(m.groups() if m[1] else (m[2],)) for m in matches]
    if not all(values):
        return ()
    return tuple(Claim(owner + "/" + bases[0], k, "", v) for k, v in zip(tiers, values))


# Permit a leading currency to govern a single list of labelled intervals.
_BAND_ITEM = re.compile(
    rf"(?:({_INT})\s*元\s*(?:至|到|[-–—])\s*({_INT})\s*元"
    rf"|(?:\b(CNY|RMB)\s*)?({_INT})\s*(?:to|[-–—])\s*(?:(?:CNY|RMB)\s*)?({_INT}))", re.I,
)


def _bands(part, owner):
    result = []
    for item in re.split(r"、|,(?!\d)", part):
        tier = _tier(item)
        match = _BAND_ITEM.search(item)
        if not tier or not match or any(a.tier == tier for a in result):
            return ()
        rest = _LABEL.sub("", item[:match.start()] + " " + item[match.end():])
        # Only the list head may introduce the subject and type of penalty.
        if not result:
            rest = re.sub(r"^.*?(?:罚款(?:区间|为)?|fine(?:s| bands?)?(?: for the [a-z ]+?(?:unit|entity))?)\s*[:：]?",
                          "", rest, flags=re.I)
        if not re.fullmatch(r"\s*(?:and\s+)?(?:for\s+(?:(?:an?|the)\s+)?)?\s*(?:事故|accidents?|violations?)?\s*",
                            rest, re.I):
            return ()
        values = _values((match[1] or match[4], match[2] or match[5]))
        if not values:
            return ()
        result.append(Claim(owner, tier, "", values))
    return tuple(result) if len(result) >= 2 else ()


def split_series(text: str):
    """Separate labelled lists before role matching, in each language independently.

    Reserve only the numeric spans of a series. A neighbouring sentence can
    contain another fine in the same unit, even for the same subject. Preserve
    clause boundaries so a label cannot migrate to a neighbouring quantity.
    """
    parts = re.split(r"([;。!?]|\.(?!\d))", text)
    series = {}
    for i in range(0, len(parts), 2):
        part = parts[i]
        fines = re.findall(r"罚款|\bfines?\b", part, re.I)
        if not fines or (len(_LABEL.findall(part)) < 2 and not re.search(r"分别|respectively", part, re.I)):
            continue
        owner = _fine_owner(part) if len(fines) == 1 else ""
        for unit, pattern in (("percent", _RATE), ("yuan", _BAND_ITEM)):
            if unit == "yuan":
                part = re.sub(r"(?<=\d)\s+(?=[万亿]\s*元)", "", part)
            matches = list(pattern.finditer(part))
            if unit == "percent":
                if len(re.findall(_RATE_UNIT, part, re.I)) < 2:
                    continue
                claims = _rates(part, owner, matches) if owner else ()
            else:
                if len(matches) < 2:
                    continue
                # Shape and unit evidence are independent of whether the
                # parties and modality permit a comparison.
                bands = _bands(part, owner or "fine")
                claims = bands if owner else ()
                # A range alone carries no unit. Only a complete, labelled
                # list can inherit its first item's explicit currency.
                explicit = [m for m in matches if m[1] or m[3]]
                if not explicit:
                    if bands:
                        series["unit-unspecified", owner or "fine"] = ()
                    continue
                if len(claims) != len(matches) or matches[0] is not explicit[0]:
                    claims = ()
                    matches = explicit
            # Incomplete lists must not reappear as unqualified pairs. Keep
            # their scope pending, independently of other subjects or bases.
            key = (unit, claims[0].owner if claims else owner or "fine")
            if not claims:
                series[key] = ()
            elif key not in series:
                series[key] = claims
            elif series[key]:
                series[key] += claims
            # Keep ranges outside this series available to the prose parser.
            reserved = {m.span() for m in matches}
            parts[i] = part = pattern.sub(lambda m: ";" if m.span() in reserved else m[0], part)
    return "".join(parts), series


def apply_context(left_series, right_series, columns, paired, pending):
    for key in sorted(left_series.keys() | right_series.keys()):
        unit, owner = key
        gaps = set()
        _compare(unit, left_series.get(key, ()), right_series.get(key, ()), paired, gaps)
        pending.update(f"{gap}/{owner}" for gap in gaps)

    # Structured cells were parsed separately. Their unit grants no authority
    # to replace any comparison from the free text, even for the same owner.
    left, right = columns
    if left is not None or right is not None:
        _compare("yuan", left or (), right or (), paired, pending)
