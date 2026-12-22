"""Local evidence for bilingual quantities in one already aligned mapping row.

Each language names the property and its scope independently. Only a singleton
on each side can witness a comparison. Neither values nor word order resolve
ambiguity. This is a conservative reading aid, not a normative parser.
"""

from __future__ import annotations

import re
from collections import Counter, defaultdict
from dataclasses import dataclass
from fractions import Fraction

from legal_numeric_parse import CN_N, parse_cn_number
from mapping_quantity_context import plain_tier, split_severity


@dataclass(frozen=True)
class Role:
    unit: str
    property: str
    scope: tuple[str, ...] = ()

    @property
    def name(self) -> str:
        return "/".join((self.property, *self.scope))


@dataclass(frozen=True)
class Quantity:
    role: Role
    value: Fraction
    bound: str = ""


# A clock reading, a duration and a salary multiple have different dimensions.
# Only perform exact changes of scale, never convert a month into days.
_PAY = r"(?:的)?(?:基本|平均|正常)?工资|['’]? (?:of )?(?:(?:base|basic|average|regular|normal|monthly) )?(?:salary|wages?|pay)\b"
_UNITS = {
    "monthsOfPay": rf"(?:个?月|(?:extra |additional )?months?)(?:{_PAY})",
    "workingDay": r"个?工作日|(?:working|business) days?\b",
    "calendarDay": r"个?自然日|[日天]|(?:calendar )?days?\b",
    "calendarMonth": r"个?(?:公历|自然)月|个月|(?:full )?(?:calendar )?months?\b",
    "year": r"年|(?:consecutive )?(?:calendar |budget )?years?\b",
    "hour": r"小时|hours?\b",
    "minute": r"分钟|minutes?\b",
    "week": r"周|星期|weeks?\b",
    "milliliter": r"毫升|升|(?:milli)?lit(?:er|re)s?\b|m?l\b",
    "gram": r"千克|公斤|克|(?:kilo)?grams?\b|k?g\b",
    "yuan": r"元|yuan\b",
    "fen": r"分(?!之|钟)|fen\b",
    "percent": r"%|percent\b",
    "person": r"人(?!次)|名|位|(?:people|persons?|members?|officers?|workers?|employees?|inspectors?|"
              r"(?:vice[- ])?chair(?:person|man|woman)s?|representatives?|judges?|witnesses?)\b",
    "count": r"项|类|种|件|份|家|次|个(?!月)|(?:previous |prior |competent |selected |required |eligible |different )?"
             r"(?:courts?|grounds?|conditions?|categories|modes?|types?|items?|cases?|copies|units?|instances?|"
             r"documents?|occasions?|applications?|enterprises?|institutions?)\b",
}
_NUMBER = rf"(?:\d{{1,3}}(?:,\d{{3}})+(?:\.\d+)?|\d+\.\d+(?:万亿|亿|万)|{CN_N})"
_START = r"(?<![A-Za-z_0-9./负−–—+第一二三四五六七八九十百千万亿两零〇-])(?<!\d,)(?<!分之)"
_MEASURE = re.compile(
    _START + rf"(?P<prefix>百分之|\b(?:CNY|RMB)\s*)?(?P<number>{_NUMBER})(?:\s*|[-‑])"
    + "(?:" + "|".join(f"(?P<{k}>{v})" for k, v in _UNITS.items()) + r"|(?P<money>(?(prefix)(?:(?=的)|(?![\w,./+–—-]))|(?!))))",
    re.I,
)
_CLOCK = re.compile(r"(?<![\d:])([01]?\d|2[0-3]):([0-5]\d)(?![\d:])(?:\s*([ap])m\b)?", re.I)
# Both anchors are required for an elided unit. A bare list is not an interval.
_ENDPOINTS = re.compile(
    rf"(?:不得少于|不少于|至少|at least)\s*({_NUMBER})\s*(?:日|天|days?)?\s*"
    rf"(?:或超过|且不超过|至多|and at most|and (?:no|not) more than)\s*({_NUMBER})"
    r"\s*(?:[日天]|(?:calendar )?days?\b)", re.I,
)
_BREAK = re.compile(r"[;。!?！？、()]|(?<!\d),|,(?!\d)|\.(?!\d)|\b(?:and|but|whereas|while|or|only when|compared with|with (?=\d+ times)|distinguished from|as opposed to|versus)\b|以及|并且|与|或", re.I)
_EXAMPLE = re.compile(
    r"例如|示例|算例|样例|举例|均不合|核对了|\b(?:proof|example)\b|不达标|仍有效|达标|不足$|"
    r"\b(?:examples?|illustrations?|e\.g|fails?|qualif(?:y|ies)|passes|falls? short)\b", re.I,
)

# The subject, action and circumstance are orthogonal. Two conflicting
# readings on one axis must not be resolved by a nearest-word heuristic.
_ACTIONS = {
    "lookback": r"(?:最近|过去|近)\s*#|\b(?:latest|last|past)\s+#",
    "forward": r"转递|转送|转交|\bforward\w*\b",
    "report": r"报告|\breport(?:s|ing)?\b",
    "education": r"教育|\beducation\b",
    "transit": r"过境|\btransit\b",
    "notice": r"通知|告知|公告|预告|书面提前|\b(?:notif\w*|notices?|announce\w*)\b",
    "reply": r"答复|回复|答辩|\b(?:repl(?:y|ies)|respond\w*|responses?|defen[cs]e)\b",
    "litigation": r"起诉|\bsu(?:es?|ing|ed)\b",
    "appeal": r"上诉|\bappeals?\b",
    "review": r"复核|复议|审查|审核|\b(?:review\w*|reconsideration)\b",
    "file": r"(?<!受理)(?<!收到)申请(?!人)|申报|提交|报送|备案|\b(?:appl(?:y|ications?)|fil(?:e|ing)|submit\w*|submission)\b",
    "preserve": r"保存|保管|留存|贮存|\b(?:storage|store|retain\w*|retention|preserv\w*|kept|keep)\b",
    "extend": r"延长|延期|\bexten(?:d\w*|sions?)\b",
    "select": r"推选|选举|指定|委派|\b(?:select\w*|elect\w*|designat\w*|appoint\w*)\b",
    "fine": r"罚款|罚金|\b(?:fine[ds]?|penalt(?:y|ies))\b",
    "market-value": r"市值|货值|\bmarket value\b",
    "fee": r"费用|收费|手续费|\b(?:fees?|charges?)\b",
    "deposit": r"保证金|押金|定金|\b(?:deposits?|bonds?)\b",
    "bonus": r"奖金|奖励|\b(?:bonuses|bonus|reward\w*|prizes?)\b",
    "rent": r"租金|\brent\b",
    "compensation": r"赔偿|补偿|\b(?:compensation|damages)\b",
    "principal": r"(?<!资)本金|\bprincipal\b",
    "capital": r"资本金|\bcapital\b",
    "interest": r"利息|利率|\binterest\b",
    "refund": r"退还|退款|返还|\brefund\w*\b",
    "shortfall": r"少缴|短缺|少付|少记|(?<![至不])少\s*#|\b(?:shortage|shortfall|short|underpa\w*)\b",
    "excess": r"多缴|多付|多记|超付|\b(?:overpa\w*|excess)\b|#\s+over\b",
    "pay": r"支付|缴纳|给付|赔付|\b(?:pay(?:ment)?|paid)\b",
    "window": r"窗口|区间|间隔|\b(?:windows?|intervals?)\b",
}
_SUBJECTS = {
    "individual": r"个人|自然人|\bindividuals?\b",
    "organization": r"(?<!用人)(?<!同一)单位|机构|\b(?:corporate|entit(?:y|ies)|institutions?|organi[sz]ations?|units?)\b",
    "responsible-person": r"责任人员|责任人|\b(?:responsible|liable) (?:persons?|individuals?|personnel)\b",
    "applicant": r"(?<!被)申请人|\bapplicants?\b",
    "respondent": r"被申请人|\brespondents?\b",
    "plaintiff": r"原告|\bplaintiffs?\b",
    "defendant": r"被告|\bdefendants?\b",
    "employer": r"用人单位|同一单位|雇主|\bemployers?\b",
    "employee": r"劳动者|职工|雇员|\b(?:employees?|workers?)\b",
    "county": r"县级|\bcount(?:y|ies)\b",
    "province": r"省级|\bprovinc(?:es?|ial)\b",
}
_SCOPES = (
    {"ordinary": r"通常|一般|普通|常规|标准|\b(?:ordinar\w*|regular|normally|general|standard|normal)\b",
     "probation": r"试用|\bprobation\w*\b",
     "urgent": r"紧急|加急|\b(?:urgen\w*|emergenc\w*|expedited)\b",
     "exception": r"例外|特殊|\b(?:exception\w*|special)\b"},
    {"day": r"(?<!#)日均|每日|每天|\b(?:daily|per day)\b",
     "week": r"周均|每周|周累计|\b(?:weekly|per week)\b",
     "month": r"每月|月均|\b(?:monthly|per month)\b",
     "year": r"每年|年均|\b(?:annual\w*|yearly|per year)\b"},
    {"first": r"首次|初次|初犯|\b(?:first|initial)\b",
     "repeat": r"再次|重复|再犯|累犯|\b(?:repeat(?:ed)?|subsequent|second)\b"},
    {"aggravated": r"情节严重|加重|\b(?:aggravated|serious|severe)\b",
     "mitigated": r"情节轻微|轻微档|情节较轻|减轻|\b(?:mitigated|minor|lesser)\b"},
    {"remaining": r"剩余|剩下|\b(?:remaining|left over)\b",
     "elapsed": r"已用|已经过|\belapsed\b"},
    {"spouse": r"配偶|\bspouse\b", "parent": r"父母|\bparents?\b"},
    {"written": r"(?<!非)书面(?!合同|协议)|\bwritten\b(?! (?:contract|agreement))", "oral": r"口头|\b(?:oral|verbally)\b"},
)
_OBJECTS = {
    "penalty": r"处罚|\bpenalt(?:y|ies)\b",
    "warning": r"警告|\bwarnings?\b",
    "violation": r"违法行为|违规行为|\bviolations?\b",
    "officer": r"执法人员|\b(?:enforcement )?officers?\b",
    "representative": r"代表|\brepresentatives?\b",
    "mode": r"#\s*种[^,;。]{0,12}情形|#\s+modes?\b",
    "court": r"法院|\bcourts?\b",
    "ground": r"事由|理由|\bgrounds?\b",
    "condition": r"#\s*(?:项|个|种|类)(?:必要|法定)?条件|#\s+(?:required )?conditions?\b",
    "copy": r"副本|复印件|\bcop(?:y|ies)\b",
    "document": r"文件|材料|\bdocuments?\b",
    "case": r"案件|\bcases?\b",
    "witness": r"证人|\bwitnesses?\b|\bwitness\b",
    "judge": r"法官|\bjudges?\b",
}
_CLOCK_ROLES = {
    "start": r"起算|起点|开始|自\s*#|\b(?:start\w*|begin\w*|from|opens?)\b",
    "end": r"截止|结束|终点|至\s*#|\b(?:ends?|ending|until|closes?|deadline)\b",
    "included": r"(?<!不)在内|(?<!不)计入|\bincluded\b",
    "excluded": r"不在内|不计入|\bexcluded\b",
}
_LIMITS = {
    "ceiling": r"(?<!达)上限|最高(?!期限)|最多|总计不超|\b(?:highest|ceiling|cap(?:ped)?|maximum)\b",
    "floor": r"(?<!达)下限|最低(?!期限)|最少|\b(?:floor|minimum)\b",
}


def _axis(patterns: dict[str, str], context: str) -> list[str]:
    return [key for key, pattern in patterns.items() if re.search(pattern, context, re.I)]


def _role(unit: str, context: str, default: str = "") -> Role | None:
    if unit == "timeOfDay":
        properties = _axis(_CLOCK_ROLES, context)
    elif unit == "monthsOfPay":
        properties = [k for k in _axis(_ACTIONS, context) if k != "pay"] or ["wages"]
    else:
        properties = _axis(_OBJECTS, context) if unit in {"count", "person"} else []
        if not properties:
            properties = _axis(_ACTIONS, context)
    if "report" in properties:
        if "file" in properties or unit in {"yuan", "fen", "percent", "multiple"}:
            properties.remove("report")
        elif "preserve" in properties:
            properties.remove("preserve")
    if unit in {"yuan", "fen", "multiple", "percent"} and "window" in properties:
        properties.remove("window")  # "interval" can be the band itself
    if unit in {*_PERIODS, "calendarDay"} and "extend" in properties and "file" in properties:
        if re.search(r"申请.{0,8}延长|\bapplication extension\b", context, re.I):
            properties.remove("file")
    subjects = _axis(_SUBJECTS, context)
    if unit not in {"yuan", "fen", "multiple"} and "organization" in subjects:
        subjects.remove("organization")
    if unit == "count":
        # A count of alternatives, the minimum needed, and a verdict on all of
        # them are separate claims. Retain the associated action if explicit.
        events = _axis(_ACTIONS, context)
        if properties == ["penalty"] and events == ["fine"]:
            events = []  # "penalties" can name a sanction without specifying a fine
        if properties and len(events) == 1 and events[0] != properties[0] and events[0] != "select":
            properties = [f"{obj}-{events[0]}" for obj in properties]
        if re.search(r"均否|\bnegative\b", context, re.I):
            properties = [p + "-negative" for p in properties]
        elif re.search(r"至少|\bat least\b", context, re.I):
            properties = [p + "-minimum" for p in properties]
    limits = _axis(_LIMITS, context)
    if properties and not limits and re.search(r"\bup to\s*#|#\s*(?:元|日|天|年|个月|小时)以下", context, re.I):
        limits = ["ceiling"]
    # A local grade qualifies the amount even when its governing noun is
    # elided. Keep that evidence separate from identifying the payment.
    grades = []
    if unit in {"yuan", "fen", "multiple", "percent"} or properties == ["fine"]:
        context, grades = split_severity(context)
    axes = [subjects, grades, *(_axis(axis, context) for axis in _SCOPES), limits]
    if unit == "count" and re.search(r"已申请|\b(?:previous|prior) applications?\b|\bafter\s+#\s*applications?\b", context, re.I):
        axes.append(["previous"])
    if len(properties) > 1 or any(len(axis) > 1 for axis in axes):
        return None
    qualifiers = tuple(axis[0] for axis in axes if axis)
    if not properties and not qualifiers and not default:
        return None
    return Role(unit, properties[0] if properties else default or "quantity", qualifiers)


# Preserve both ends of a band. The scale of one endpoint cannot be
# supplied from its neighbour (e.g. "1 to 5 million" is ambiguous).
_BAND = re.compile(
    _START + rf"(?:"
    rf"(?P<currency>\b(?:RMB|CNY))\s*(?P<low>{_NUMBER})\s*(?:to|[-–—])\s*(?:(?:RMB|CNY)\s*)?"
    rf"(?P<high>{_NUMBER})(?![\w./]|,\d|\s*(?:hundred|thousand|million|billion))"
    rf"|(?P<first>{_NUMBER})\s*(?P<scale>元|倍)?\s*(?:至|到|[-–—]|to|以上)\s*"
    rf"(?P<last>{_NUMBER})\s*(?P<dimension>元|倍|yuan\b|times\b)(?:以下)?"
    r")", re.I,
)


_BASES = {
    "gains": r"(?:违法|非法)?所得|收益|\b(?:(?:illegal|unlawful)\s+)?(?:proceeds|gains?|profits?)\b",
    "income": r"收入|\bincome\b",
    "sales": r"销售额|营业额|\b(?:sales|turnover|revenue)\b",
    "cost": r"费用|成本|\bcosts?\b",
    "value": r"货值|市值|价款|价值|\b(?:value|price)\b",
    "principal": r"本金|\bprincipal\b",
}


# An elided basis in "A–B and C–D times the value" may be attached to
# opposite ends in translation, leaving two apparently unique false matches.
_BARE_RANGE = rf"{_NUMBER}\s*(?:元|倍)?\s*(?:至|到|[-–—]|to)\s*{_NUMBER}"
_SHARED_BANDS = re.compile(
    _START + rf"{_BARE_RANGE}\s*(?:倍|元|times|yuan)?\s*(?:、|,|\band\b|\bor\b|和|及)\s*"
    rf"(?:RMB|CNY)?\s*{_BARE_RANGE}", re.I,
)


def _subject_heading(part: str) -> str | None:
    """Recognize a detached heading such as 对个人 or For entities."""
    subjects = _axis(_SUBJECTS, part)
    if not subjects:
        return None
    label = re.sub(r"^(?:对于|针对|对|(?:for|on)\s+(?:the\s+)?)\s*", "", part, flags=re.I)
    if len(subjects) == 1 and re.fullmatch(_SUBJECTS[subjects[0]], label, re.I):
        return subjects[0]
    return "unassigned"


def _band(part: str, m: re.Match, previous_basis: str | None,
          subject: str | None) -> tuple[tuple[Quantity, ...], str | None]:
    """Return both endpoints and any fine heading valid for the next tier."""
    first, last = (m["low"], m["high"]) if m["currency"] else (m["first"], m["last"])
    if max(len(first), len(last)) > 32:
        return (), None
    if m["scale"] and m["scale"] != m["dimension"]:
        return (), None
    if not m["scale"] and re.search(r"[万亿]$", last):
        return (), None
    if re.search(r"约$|\b(?:roughly|about|approximately)\s*$", part[:m.start()], re.I):
        return (), None
    lo, hi = (parse_cn_number(s.replace(",", "")) for s in (first, last))
    if lo is None or hi is None or lo > hi:
        return (), None
    unit = "multiple" if (m["dimension"] or "").lower() in {"倍", "times"} else "yuan"
    context = part[:m.start()] + "#" + part[m.end():]
    heading = None
    if unit == "multiple":
        bases = _axis(_BASES, context)
        if len(bases) != 1:
            return (), None
        # The basis is a required qualifier, not a second payment obligation.
        basis = bases[0]
        context, count = re.subn(_BASES[basis], "", context, flags=re.I)
        role = _role(unit, context, "quantity")
        if role:
            # Only a plain, coordinated tier can share a fine heading. Do not
            # inherit units, bases, parties, extra actions or modal conditions.
            rest = re.sub(_ACTIONS["fine"], "", context, count=1, flags=re.I)
            if count == 1 and plain_tier(rest):
                if role.property == "quantity" and basis == previous_basis:
                    role = Role(unit, "fine", role.scope)
                if role.property == "fine":
                    heading = basis
            # Two unresolved owners need not be the same owner.
            prop = "unassigned" if role.property == "quantity" and role.scope else role.property
            scope = role.scope
            if subject and not _axis(_SUBJECTS, context):
                if subject == "unassigned":
                    prop = "unassigned"
                else:
                    scope = (subject, *scope)
            role = Role(unit, prop, (*scope, basis))
    else:
        role = _role(unit, context, "quantity")
    if not role:
        return (), None
    facts = tuple(Quantity(Role(unit, role.property, (*role.scope, "band", edge)), value)
                  for edge, value in (("floor", lo), ("ceiling", hi)))
    return facts, heading


def _fragments(text: str):
    start = 0
    separator = ""
    # Protect the conjunction inside an explicit interval, keeping its context.
    ends = iter(_ENDPOINTS.finditer(text))
    current = next(ends, None)
    for sep in _BREAK.finditer(text):
        while current and sep.start() >= current.end():
            current = next(ends, None)
        if current and current.start() <= sep.start():
            continue
        # A coordinated predicate or a list of objects can precede a
        # single duration ("apply and register within ..."). Do not move
        # a modifier past an earlier quantity or across sentence boundaries.
        if sep[0].lower() in {"and", "or"}:
            left = text[start:sep.start()]
            if (not _MEASURE.search(left) and not _CLOCK.search(left)
                    and re.search(r"\b(?:review|verify|examine|check|accept|process)\s*$|\breport\b[^0-9]{0,30}$"
                                  r"|\bfine (?:on|for) (?:[a-z]+ ){0,4}(?:managers|supervisors|officers)\s*$"
                                  r"|\b(?:written|oral) (?:report|statement|notice)\b", left, re.I)):
                continue
        yield text[start:sep.start()].strip(), separator
        separator = sep[0].lower()
        start = sep.end()
    yield text[start:].strip(), separator


_UNASSIGNED = re.compile(
    rf"(?:^|(?<=[;。,.]))[^;。,.]{{0,64}}(?:、|和|及|与|\band\b)[^;。,.]{{0,32}}"
    rf"{_NUMBER}\s*(?:小时|天|日|年|个月|hours?|days?|years?|months?)\s*(?:、|,|和|及|\band\b)\s*"
    rf"{_NUMBER}\s*(?:小时|天|日|年|个月|hours?|days?|years?|months?)[^;。,.]*", re.I,
)


# Preserve the dimension of both endpoints. A year is not a date, a
# numbered day is not an elapsed duration, and salary months are not time.
_PERIODS = ("workingDay", "calendarMonth", "year", "week", "hour", "minute")
_PERIOD_RANGE = re.compile(
    _START + rf"(?P<low>{_NUMBER})\s*(?:至|到|[-–—]|\bto\b)\s*(?P<high>{_NUMBER})\s*"
    + "(?:" + "|".join(f"(?P<{k}>{_UNITS[k]})" for k in _PERIODS) + ")",
    re.I,
)
_NUMBERED_DAY = re.compile(
    rf"第\s*({_NUMBER})\s*(个?工作日|个?自然日|日|天)"
    r"|\b((?:working |business |calendar )?day)\s+(\d{1,6})(?![\d.,/–—-]\d|\d)", re.I,
)
_NAMED_VALUE = re.compile(
    rf"(整月数|整年数|工作日数|日数|\bwhole (?:months|years)|\b(?:calendar|working) days)"
    rf"\s*(?:≤|<=|不超过|至多|at most)\s*({_NUMBER})(?![\d万亿]|[,.]\d)", re.I,
)


def _integer(raw: str) -> Fraction | None:
    if len(raw) > 16 or re.fullmatch(r"[一二三四五六七八九两]{2,}", raw):
        return None
    n = parse_cn_number(raw.replace(",", ""))
    return n if n is not None and n.denominator == 1 else None


_CUMULATIVE = re.compile(
    rf"(?:累计|累积)\s*({_NUMBER})\s*次"
    r"|\b(\d{1,6})\s+cumulative(?= (?:penalties|warnings|events|occurrences|instances|violations)\b)", re.I,
)


def _scoped_form(unit: str, tag: str, part: str, match: re.Match, value, bound=""):
    context = part[:match.start()] + "#" + part[match.end():]
    if tag == "ordinal":
        context = re.sub(r"上限内|\bwithin the limit\b", " ", context, flags=re.I)
    role = _role(unit, context, "quantity")
    # A cumulative count needs an identified event, even when both sides
    # use the same construction. Keep the event noun outside the match.
    if role and (tag != "cumulative" or role.property != "quantity"):
        yield Quantity(Role(unit, role.property, (*role.scope, tag)), value, bound)


# Names on the threshold, not just a generic count of people.
_POPULATIONS = {
    "registered": (r"注册用户", r"registered users?"),
    "monthly-active": (r"月活跃用户", r"monthly active users?"),
    "daily-active": (r"日活跃用户", r"daily active users?"),
}
_MINIMUM = {
    key: re.compile(rf"(?:{zh}(?:数|人数)?\s*({_NUMBER})\s*以上"
                    rf"|\bat least\s+({_NUMBER})\s+{en}\b)", re.I)
    for key, (zh, en) in _POPULATIONS.items()
}
_MINIMUM["natural-person"] = re.compile(
    _START + rf"({_NUMBER})\s*(?:名自然人|人)以上(?:的)?个人信息"
    + rf"|{_START}({_NUMBER})\s+or more natural persons?\b", re.I,
)


def _minimum_counts(text, scopes):
    for key, pattern in _MINIMUM.items():
        for match in pattern.finditer(text):
            value = _integer(match[1] or match[2])
            if value is not None:
                yield Quantity(Role("person", key, ("minimum", *scopes)), value, ">=")


# Distinguish the cardinality of a conjunction from a count of the
# unresolved or negated members. Require an overt universal and predicate.
_ALL_MEMBERS = {
    "confirmed": r"(?:全部|均)(?:已)?确认|(?:are )?confirmed\b",
    "negated": r"(?:均|全部)(?:被)?否定|(?:are )?negated\b",
}
_MEMBER_COUNT = re.compile(
    _START + rf"(?:({_NUMBER})\s*(?:项|类|种)(?=全部|均)"
    r"|\ball\s+(\d{1,8})\s+(?:(?:listed )?(?:items|conditions|categories|examples|facts)\s+)?)"
    + "(?:" + "|".join(f"(?P<{k}>{v})" for k, v in _ALL_MEMBERS.items()) + ")", re.I,
)
_HEADCOUNT = re.compile(
    rf"以\s*({_NUMBER})\s*人(?:为界|为分界线)|\b(?:split|divided) at\s+({_NUMBER})\s+(?:employees|workers)\b", re.I,
)


def _scoped_counts(text: str):
    # A missing qualifier in another clause must not turn a partial
    # extraction into a unique comparison across tiers or subjects.
    for part in re.split(r"[;。!?]|,(?!\d)|\.(?!\d)", text):
        if _EXAMPLE.search(part):
            continue
        # An averaging period inside a named population is already
        # part of its identity. Do not copy it to a neighbouring count.
        context = part
        for pattern in _MINIMUM.values():
            context = pattern.sub("#", context)
        scopes = [key for axis in _SCOPES for key in _axis(axis, context)]
        if len(scopes) > 1:
            continue
        yield from _minimum_counts(part, tuple(scopes))
        for pattern in (_MEMBER_COUNT, _HEADCOUNT):
            for match in pattern.finditer(part):
                context = part[:match.start()] + "#" + part[match.end():]
                subjects = _axis(_SUBJECTS, context)
                value = _integer(match[1] or match[2])
                if value is None or len(subjects) > 1:
                    continue
                scope = (*scopes, *subjects)
                if pattern is _MEMBER_COUNT:
                    yield Quantity(Role("count", "all-" + match.lastgroup, scope), value)
                else:
                    yield Quantity(Role("person", "headcount-boundary", scope), value)


def _explicit_forms(part: str):
    for match in _CUMULATIVE.finditer(part):
        value = _integer(match[1] or match[2])
        if value is not None:
            yield from _scoped_form("count", "cumulative", part, match, value)
    for match in _NUMBERED_DAY.finditer(part):
        value = _integer(match[1] or match[4])
        unit = match[2] or match[3]
        if value is None or value < 1:
            continue
        kind = "workingDay" if re.search(r"工作|working|business", unit, re.I) else "calendarDay"
        yield from _scoped_form(kind, "ordinal", part, match, value)
    for match in _NAMED_VALUE.finditer(part):
        value = _integer(match[2])
        if value is None:
            continue
        label = match[1]
        if re.search(r"月|months", label, re.I):
            unit = "calendarMonth"
        elif re.search(r"年|years", label, re.I):
            unit = "year"
        elif re.search(r"工作|working", label, re.I):
            unit = "workingDay"
        else:
            unit = "calendarDay"
        yield from _scoped_form(unit, "total", part, match, value, "<=")


def _duration_range(part: str, m: re.Match):
    lo, hi = _integer(m["low"]), _integer(m["high"])
    unit = m.lastgroup
    if lo is None or hi is None or lo > hi or (unit == "year" and hi >= 1000):
        return
    if re.search(r"约为?$|\b(?:roughly|about|approximately)\s*$", part[:m.start()], re.I):
        return
    if re.match(rf"\s*(?:{_PAY}|左右|余|半)", part[m.end():], re.I):
        return
    role = _role(unit, part[:m.start()] + "#" + part[m.end():], "interval")
    if role:
        for edge, value in (("floor", lo), ("ceiling", hi)):
            yield Quantity(Role(unit, role.property, (*role.scope, "period", edge)), value)


def _facts(text: str, bounds, day_range):
    if re.search(r"\b(?:point|dot)\s+\d|\d\s+(?:point|dot)\b", text, re.I):
        return
    # A list of quantities following coordinated actions does not identify
    # which value belongs to which action. Discard the whole ambiguous list.
    text = _UNASSIGNED.sub(";", text)
    # A colon between an elapsed period and a new monetary clause ends
    # the time predicate. Keep clock readings intact.
    text = re.sub(r"(?<=\D):(?=\s*(?:fine|penalty|fee|罚款|费用)\b)", ";", text, flags=re.I)
    text = re.sub(r"\b(?:art\.|article)\s*\d+(?:\(\d+\))*", " ", text, flags=re.I)
    text = re.sub(r"\(\s*(?:含(?:本数)?|inclusive)\s*\)", " ", text, flags=re.I)

    text = re.sub(r"(?<=\d)\s+(?=(?:万亿|亿|万)\s*(?:元|至|到|[-–—]))", "", text)
    text = re.sub(r"(?<![a-z])([ap])\.?m\.?(?=\s|[,.;)]|$)", r"\1m", text, flags=re.I)
    yield from _scoped_counts(text)
    # One explicit subject, immediately resumed by a named range.
    text = re.sub(r"\b(the fine is (?:optional|mandatory)\. the (?:ordinary|aggravated)) range\b",
                  r"\1 fine range", text, flags=re.I)
    basis = subject = None
    for part, separator in _fragments(text):
        joined = separator in {",", "、", "and", "以及"}
        # An alternative may join subjects, but must not extend a fine list.
        group = subject and not basis and (joined or separator in {"与", "或", "or"})
        previous, basis = basis if joined else None, None
        prefix, subject = subject if joined else None, None
        if not part or _EXAMPLE.search(part):
            continue
        yield from _explicit_forms(part)
        periods = list(_PERIOD_RANGE.finditer(part))
        if periods:
            if len(periods) == 1:
                yield from _duration_range(part, periods[0])
            continue
        bands = list(_BAND.finditer(part))
        if bands:
            if len(bands) == 1:
                facts, basis = _band(part, bands[0], previous, prefix)
                # Only consecutive, plain tiers of a fine share the heading.
                if basis:
                    subject = prefix
                elif prefix and facts and facts[0].role.unit == "multiple":
                    subject = "unassigned"
                yield from facts
            continue
        if not _MEASURE.search(part):
            subject = _subject_heading(part)
            if subject and group:
                subject = "unassigned"
        endpoints = list(_ENDPOINTS.finditer(part)) or list(day_range.finditer(part))
        if endpoints:
            if len(endpoints) != 1 or re.search(r"工作日|\b(?:working|business) days?\b", text, re.I):
                continue
            m = endpoints[0]
            role = _role("calendarDay", part[:m.start()] + "#" + part[m.end():], "interval")
            lo, hi = (parse_cn_number(s) if len(s) <= 16 else None for s in m.groups() if s is not None)
            if role and lo is not None and hi is not None and lo <= hi:
                for edge, value in (("floor", lo), ("ceiling", hi)):
                    yield Quantity(Role(role.unit, role.property, (*role.scope, edge)), value)
            continue
        for match in _CLOCK.finditer(part):
            context = part[:match.start()] + "#" + part[match.end():]
            if role := _role("timeOfDay", context):
                hour = int(match[1])
                if match[3]:
                    if not 1 <= hour <= 12:
                        continue
                    hour = hour % 12 + (12 if match[3].lower() == "p" else 0)
                yield Quantity(role, Fraction(hour * 60 + int(match[2])))
        # A qualifier cannot safely be distributed over several quantities.
        matches = list(_MEASURE.finditer(part))
        if len(matches) > 1:
            # One-time notice, repeated filing, etc. A frequency modifier is
            # not a second candidate for the explicit duration.
            durations = [m for m in matches if m.lastgroup in {*_PERIODS, "calendarDay"}]
            others = [m for m in matches if m not in durations]
            if len(durations) == 1 and all(m[0].endswith("次") for m in others):
                matches = durations
        if len(matches) != 1:
            continue
        m = matches[0]
        raw, prefix, unit = m["number"], m["prefix"], m.lastgroup
        before, after = part[:m.start()], part[m.end():]
        if (len(raw) > 32 or re.fullmatch(r"[一二三四五六七八九两]{2,}", raw)
                or re.search(r"约为?$|每\s*$|\d\s*$|[至到~]$|(?<!up )\bto\s*$|\b(?:per|about|approximately|hundred|thousand|million)\s*$",
                             before, re.I)
                or re.match(r"\s*(?:左右|余|多|半(?!开)|至|到|[-–—~]|\bto\s+\d|\band a half)", after, re.I)):
            continue
        # An alternative ("any one of") and a rate ("one per group") do
        # not give the total count of the named entity.
        if unit in {"person", "count"} and re.search(
                r"任一|其中之?一|\b(?:any|each|every|per)\s+\d|\b(?:one|1) of\b", part, re.I):
            continue
        value = parse_cn_number(raw.replace(",", ""))
        if value is None or (unit == "year" and value >= 1000):
            continue
        if prefix:
            expected = "percent" if prefix == "百分之" else "yuan"
            if unit not in {"money", expected} or re.match(r"\s*(?:hundred|thousand|million|billion|trillion)\b", after, re.I):
                continue
            unit = expected
        suffix = m[m.lastgroup]
        if re.fullmatch(r"升|l|lit(?:er|re)s?|千克|公斤|kg|kilograms?", suffix, re.I):
            value *= 1000
        if unit == "calendarDay" and re.search(r"工作日|\b(?:business|working) days?\b", text, re.I):
            if not re.search(r"自然日|calendar", suffix, re.I):
                continue
        if unit == "percent" and re.search(r"(?:below|above|under|over) (?:the )?cap|未触顶", part, re.I):
            continue
        if unit == "fen" and suffix == "分" and not re.search(r"金额|款|缴|支付|人民币|余额|整数分|应付", text):
            continue
        context = before + "#" + after
        role = _role(unit, before + "#" + part[m.end("number"):])
        if role:
            bound = next((op for pattern, op in bounds if re.search(pattern, context, re.I)), "")
            yield Quantity(role, value, "" if bound == "threshold" else bound)


def _display(fact: Quantity) -> str:
    if fact.role.unit == "timeOfDay":
        hour, minute = divmod(int(fact.value), 60)
        return f"{hour:02}:{minute:02}"
    return str(fact.value)


def _certain_difference(xs, ys):
    """For one fully enumerated role, no amount-preserving bijection exists.

    A nonempty assignment model is essential. Count multiplicities instead
    of selecting a partner by value or enumerating all permutations.
    """
    return bool(xs) and len(xs) == len(ys) and Counter(xs) != Counter(ys)


def _complete_group(text: str, role: Role, size: int) -> bool:
    # Only use repeated *explicit* observations of one named property. Reject
    # partial ranges, another amount of that dimension and implicit units.
    if role.property in {"quantity", "interval"}:
        return False
    if {"band", "period", "ordinal", "cumulative", "total"}.intersection(role.scope):
        return False
    mentions = [m for m in _MEASURE.finditer(text) if m.lastgroup == role.unit]
    if len(mentions) != size:
        return False
    remainder = _MEASURE.sub(" ", text)
    return not re.search(r"\d|[一二三四五六七八九十百千万亿两零〇]|分别|respectively", remainder, re.I)


def align_quantities(zh: str, en: str, bounds, day_range):
    """Match by role, preserving ambiguous instances even if their values agree."""
    left, right = defaultdict(list), defaultdict(list)
    for index, text in ((left, zh), (right, en)):
        for fact in _facts(text, bounds, day_range):
            index[fact.role].append(fact)
    # Once even one side identifies a role, do not revive the same quantity
    # as a generic unit match against a different or unknown property.
    owned = {r.unit for r in (*left, *right)}
    if any(r.unit == "monthsOfPay" for r in (*left, *right)):
        owned.add("calendarMonth")  # the unscoped parser reads salary months as durations
    paired, unresolved = {}, set()
    # A missing band in a multi-tier provision can make an unrelated pair
    # appear unique. Require the same number of intervals on both sides.
    def band_count(index, unit):
        return sum(len(items) for r, items in index.items()
                   if r.unit == unit and r.scope[-2:] == ("band", "floor"))

    incomplete = {unit for unit in ("yuan", "multiple") if band_count(left, unit) != band_count(right, unit)}
    # Mixed explicit and elliptical endpoints make band counts unreliable.
    if any(_SHARED_BANDS.search(text) or re.search(r"\bbetween\s+\d+[\d,]*\s+and\s+\d+|最低[^;。]{0,20}最高", text, re.I)
           for text in (zh, en)):
        incomplete.update({"yuan", "multiple"})
    for role in left.keys() | right.keys():
        a, b = left.get(role, []), right.get(role, [])
        key = f"{role.unit}@{role.name}"
        if role.property == "unassigned":
            unresolved.add(key)
            continue
        if len(a) == len(b) and len(a) > 1:
            # Even a certain group discrepancy cannot locate the wrong pair.
            unresolved.add(key)
            xs, ys = [f.value for f in a], [f.value for f in b]
            if (_certain_difference(xs, ys) and _complete_group(zh, role, len(a))
                    and _complete_group(en, role, len(b))):
                paired["amount/" + key + "/group"] = (
                    ", ".join(map(str, sorted(xs))), ", ".join(map(str, sorted(ys))))
            continue
        if len(a) != 1 or len(b) != 1 or (role.unit in incomplete and "band" in role.scope):
            unresolved.add(key)
            continue
        paired["amount/" + key] = (_display(a[0]), _display(b[0]))
        if a[0].bound and b[0].bound:
            paired["bound/" + key] = (a[0].bound, b[0].bound)
    return paired, owned, unresolved
