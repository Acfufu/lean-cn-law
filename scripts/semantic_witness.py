"""Compare already aligned claims. No language interpretation or legal inference."""

from fractions import Fraction
from itertools import product
from math import ceil, floor
import re
from typing import NamedTuple


# A unit maps to its comparison domain and exact scale in that domain.
_INTEGER = {"fen", "year", "month", "day", "working_day", "hour", "minute",
            "person", "count", "age"}
_UNITS = {u: (u, 1) for u in _INTEGER | {"ratio", "multiple", "gram"}}
_UNITS.update(yuan=("fen", 100), wan_yuan=("fen", 1_000_000),
              yi_yuan=("fen", 10_000_000_000), percent=("ratio", Fraction(1, 100)),
              kg=("gram", 1000))
_TRUTH = ("no", "unknown", "yes")
_MODAL = ("required", "optional", "forbidden")


def value_family(unit, value):
    '''Expose shape, not the tested value, to the alignment request.'''
    if unit == "status":
        token = value.strip(" \t")
        return "truth" if token in _TRUTH else "modal" if token in _MODAL else "invalid"
    if unit == "logic":
        return "logic"
    if unit not in _UNITS:
        return "invalid"
    return "interval" if value.strip(" \t").startswith(("(", "[", "<", ">")) else "scalar"


def _number(text, scale):
    text = text.strip(" \t")
    if len(text) > 64 or not re.fullmatch(r"[+-]?(?:[0-9]+(?:/[0-9]+)?|[0-9]*\.[0-9]+)", text):
        raise ValueError("Invalid or oversized rational number.")
    try:
        return Fraction(text) * scale
    except ZeroDivisionError:
        raise ValueError("A denominator cannot be zero.") from None


class _Interval(NamedTuple):
    lo: Fraction | None
    hi: Fraction | None
    lo_closed: bool
    hi_closed: bool

    def contains(self, x):
        return ((self.lo is None or x > self.lo or (self.lo_closed and x == self.lo))
                and (self.hi is None or x < self.hi or (self.hi_closed and x == self.hi)))


def _interval(value, scale):
    if value.startswith(("(", "[")):
        if not value.endswith((")", "]")) or value.count(",") != 1:
            raise ValueError("Expected a single interval with two endpoints.")
        a, b = (s.strip(" \t") for s in value[1:-1].split(","))
        if (a == "-inf" and value[0] == "[") or (b == "inf" and value[-1] == "]"):
            raise ValueError("An infinite endpoint must be open.")
        return _Interval(None if a == "-inf" else _number(a, scale),
                         None if b == "inf" else _number(b, scale),
                         value[0] == "[", value[-1] == "]")
    op = re.match(r"[<>]=?", value)
    if op:
        x = _number(value[op.end():], scale)
        if value[0] == ">":
            return _Interval(x, None, op.group() == ">=", False)
        return _Interval(None, x, False, op.group() == "<=")
    x = _number(value, scale)
    return _Interval(x, x, True, True)


def _probes(a, b, discrete):
    """Membership is constant inside each open cell between consecutive endpoints."""
    ends = sorted({v for v in (a.lo, a.hi, b.lo, b.hi) if v is not None})
    if not ends:
        yield 0
        return
    yield ceil(ends[0]) - 1
    for i, x in enumerate(ends):
        if not discrete or x.denominator == 1:
            yield x
        if i + 1 < len(ends):
            y = ends[i + 1]
            interior = floor(x) + 1 if discrete else (x + y) / 2
            if interior < y:
                yield interior
    yield floor(ends[-1]) + 1


def _numeric(domain, a, b):
    # Check both for emptiness before reporting a difference, including off-grid scalars.
    probes = [0, *_probes(a, b, domain in _INTEGER)]
    left = {x for x in probes if a.contains(x)}
    right = {x for x in probes if b.contains(x)}
    if not left or not right:
        raise ValueError(f"Empty interval or no representable value in {domain}.")
    if left == right:
        return dict(status="same", reason=f"Equal sets in {domain}.")
    # Prefer a witness that does not depend on signedness if one exists.
    differences = left ^ right
    x = min(differences, key=lambda t: (t < 0, abs(t)))
    return dict(status="different", reason=f"Membership differs in {domain}.", negative_only=x < 0,
                witness=f"input={x} {domain}, left={x in left}, right={x in right}")


def _parse_logic(value):
    """Recursive descent with ! above & above |. Reject unconsumed tokens."""
    tokens = re.findall(r"[a-z]+|[^ \t]", value)
    if len(tokens) > 48:
        raise ValueError("Logic exceeds 48 tokens.")
    atoms = set()
    tokens.reverse()

    def parse(level=0):
        if level < 2:
            op = "|&"[level]
            node = parse(level + 1)
            while tokens and tokens[-1] == op:
                tokens.pop()
                node = (op, node, parse(level + 1))
            return node
        token = tokens.pop() if tokens else ""
        if token == "!":
            return ("!", parse(level))
        if token == "(":
            node = parse()
            if tokens and tokens.pop() == ")":
                return node
        elif re.fullmatch("[a-z]+", token):
            atoms.add(token)
            return token
        raise ValueError("Invalid logic expression.")

    tree = parse()
    if tokens:
        raise ValueError("Unexpected trailing logic tokens.")
    if len(atoms) > 6:
        raise ValueError("Logic exceeds six distinct atoms.")
    return tree, atoms


def _truth(tree, assignment):
    # Strong Kleene on the ordered values no < unknown < yes.
    if isinstance(tree, str):
        return assignment[tree]
    x = _truth(tree[1], assignment)
    if tree[0] == "!":
        return 2 - x
    y = _truth(tree[2], assignment)
    return min(x, y) if tree[0] == "&" else max(x, y)


def _logic(a, b):
    left, names = _parse_logic(a)
    right, others = _parse_logic(b)
    if names != others:
        raise ValueError("Logic uses different atom sets.")
    for values in product(range(3), repeat=len(names)):
        env = dict(zip(sorted(names), values))
        x, y = _truth(left, env), _truth(right, env)
        if x != y:
            facts = ", ".join(f"{n}={_TRUTH[v]}" for n, v in env.items())
            return dict(status="different", reason="Strong Kleene outputs differ.",
                        witness=f"input=({facts}), left={_TRUTH[x]}, right={_TRUTH[y]}")
    return dict(status="same", reason="All strong Kleene assignments agree.")


def at_value(unit, value, *, predicate=None):
    """Normalize a scalar, or test a fixed scalar against one compatible predicate."""
    if unit not in _UNITS:
        raise ValueError("unsupported scalar unit")
    domain, scale = _UNITS[unit]
    x = _number(value, scale)
    if domain in _INTEGER and x.denominator != 1:
        raise ValueError("input off the integer grid")
    if predicate is None:
        return domain, x
    other, expression = predicate
    if other not in _UNITS or _UNITS[other][0] != domain:
        raise ValueError("incompatible probe and predicate")
    interval = _interval(expression.strip(" \t"), _UNITS[other][1])
    if not any(interval.contains(t) for t in _probes(interval, interval, domain in _INTEGER)):
        raise ValueError("empty or off-grid predicate")
    return "membership", interval.contains(x)


def compare(left_unit: str, left_value: str, right_unit: str, right_value: str) -> dict:
    """Compare two aligned values, returning a concrete witness for each difference."""
    try:
        if not all(isinstance(s, str) and 0 < len(s) <= 160
                   for s in (left_unit, left_value, right_unit, right_value)):
            raise ValueError("Expected nonempty strings of at most 160 characters.")
        a, b = left_value.strip(" \t"), right_value.strip(" \t")
        if left_unit == right_unit == "status":
            if not any(a in group and b in group for group in (_TRUTH, _MODAL)):
                raise ValueError("Invalid status or different status families.")
            if a == b:
                return dict(status="same", reason="Identical status outputs.")
            return dict(status="different", reason="Status outputs differ.",
                        witness=f"input=aligned case, left={a}, right={b}")
        if left_unit == right_unit == "logic":
            return _logic(a, b)
        if left_unit not in _UNITS or right_unit not in _UNITS:
            raise ValueError("Unsupported or incompatible units.")
        domain, scale = _UNITS[left_unit]
        other, factor = _UNITS[right_unit]
        if domain != other:
            raise ValueError("Units have no shared comparison domain.")
        return _numeric(domain, _interval(a, scale), _interval(b, factor))
    except ValueError as exc:
        return dict(status="unknown", reason=str(exc))
