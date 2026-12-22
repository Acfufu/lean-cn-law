"""Selected, advisory Norm–Semantics witnesses; not a global pairing registry.

A row describes only the documented witness, and is returned only after its
Lean check succeeds. Status is diagnostic scope, not process exit status.
"""

from dataclasses import dataclass
from pathlib import Path
import re
import subprocess
import sys
import tempfile
from typing import Callable

from legal_numeric_parse import parse_at, Token

ROOT = Path(__file__).resolve().parents[1]
SHARED = "CnLaw.Semantics.Shared.ComparisonConditions"
LABOR = "CnLaw.Semantics.Social.LaborContract.Basic"
CIVIL_VERIFY = "CnLaw.Generated.CivilCommercial.NormVerify"
SUSPENSION = "CnLaw.Semantics.CivilCommercial.GeneralProvisions.PrescriptionSuspensionWindow"
NS = "CnLaw.Semantics.ComparisonConditions"
RESIDUAL = "其他导致权利人不能行使请求权的障碍"


def parse_diagnostic_span(text: str, start: int, end: int) -> Token | None:
    """Do not propose a bound from a span that clips an adjacent negation."""
    if not 0 <= start < end <= len(text):
        return None
    # This is a conservative selection check, not a scope parser.
    if text[:start].rstrip().endswith(("不", "未", "不得", "不能", "无须", "无需")):
        return None
    return parse_at(text, start, end)


def anchor(text: str, quote: str) -> Token:
    if text.count(quote) != 1:
        raise AssertionError(quote)
    start = text.index(quote)
    t = parse_diagnostic_span(text, start, start + len(quote))
    if t is None or t.text != quote:
        raise AssertionError(quote)
    return t


def typed(t: Token, basis: str) -> str:
    assert t.op in {"lt", "le", "ge", "gt"}
    assert t.unit in {"calendarDay", "workingDay", "calendarMonth", "count", "yuan"}
    assert basis in {"syntheticBasis", "suspensionBasis"}
    return f"⟨.{t.op}, {t.amount}, .{t.unit}, {basis}⟩"


def _article194() -> str:
    text = (ROOT / "corpus/civil_code_general.md").read_text(encoding="utf-8")
    return text.split("第一百九十四条 ", 1)[1].split("第一百九十五条 ", 1)[0]


def _deadline() -> str:
    clause = next(p for p in _article194().splitlines() if p.startswith("自中止时效"))
    t = anchor(clause, "满六个月")
    if (t.op, t.amount, t.unit) != ("ge", 6, "calendarMonth"):
        raise AssertionError("Art. 194(2) parsed bound changed")
    return typed(t, "suspensionBasis")


def _synthetic() -> str:
    t = anchor("合成算例：办理期限不满十日。", "不满十日")
    if (parse_diagnostic_span("平等", 0, 2) is not None
            or anchor("不超过十日", "不超过十日").op != "le"
            or anchor("十个工作日以内", "十个工作日以内").unit != "workingDay"
            or (t.op, t.amount, t.unit) != ("lt", 10, "calendarDay")):
        raise AssertionError("numeric candidate regression")
    return f"""open {NS}
def syntheticBasis : Basis := ⟨"days after receipt", "same calendar-day convention (fixture)"⟩
example : Bound.disagreesAt {typed(t, 'syntheticBasis')} ⟨.le, 10, .calendarDay, syntheticBasis⟩ 10 =
    some true := by decide
example : Bound.disagreesAt {typed(t, 'syntheticBasis')}
    ⟨.le, 10, .calendarDay, ⟨"days after appeal", "same calendar-day convention (fixture)"⟩⟩
    10 = none := by decide
"""


def _labor() -> str:
    return """open CnLaw.Semantics.LaborContract
example : sixMonthProbationThreshold.holds 35 = false ∧
    sixMonthProbationThreshold.holds 36 = true ∧
    maxProbationMonths (.fixedTerm 35) = 2 ∧ maxProbationMonths (.fixedTerm 36) = 6 :=
  ⟨by decide, (sixMonthProbationThreshold_iff 36).2
    CnLaw.Semantics.LaborContract.probation_cliff_at_36_months.2,
    CnLaw.Semantics.LaborContract.probation_cliff_at_36_months⟩
"""


def _legacy() -> str:
    return f"""open {NS}
open CnLaw.Semantics.PrescriptionSuspensionWindow (sixMonthsDays effectiveExpiry)
def suspensionBasis : Basis := ⟨"Art. 194(2), post-suspension deadline", "requires calendar comparison"⟩
example : Bound.disagreesAt {_deadline()} ⟨.ge, sixMonthsDays, .calendarDay, suspensionBasis⟩ sixMonthsDays =
    none := by decide
example : effectiveExpiry ⟨0, 210, some ⟨100, some 1000⟩⟩ = some (1000 + 180) :=
    CnLaw.Semantics.PrescriptionSuspensionWindow.art194_expiry_after_clearing 0 210 100 1000 (by decide)
example : sixMonthsDays = 180 := by decide
example : (31 + 30 + 31 + 30 + 31 + 31 : Nat) = 184 := by decide
example : (31 + 30 + 31 + 30 + 31 + 31 : Nat) ≠ sixMonthsDays := by decide
"""


def _exact() -> str:
    # Independently prove extraction and both comparison results below;
    # no dependency on the original theorem with private extraction.
    return f"""open CnLaw CnLaw.TimePeriod CnLaw.Organization NormSemanticsPilot
open {NS}
open CnLaw.Semantics.CivilCommercial.GeneralProvisions.StatutoryTimePeriod
open CnLaw.Semantics.StatutoryTimePeriodBridge
open CnLaw.Semantics.PrescriptionSuspensionWindow (sixMonthsDays)
def suspensionBasis : Basis := ⟨"Art. 194(2), post-suspension deadline", "requires calendar comparison"⟩
example : Bound.disagreesAt {_deadline()} ⟨.ge, 6, .calendarMonth, suspensionBasis⟩ 6 =
    some false := by decide
""" + """def checkedExactBasis : Basis :=
  ⟨"Art. 194(2), post-suspension deadline", "exact Gregorian calendar months (TimePeriod #1311)"⟩
def checkedNormBound : Option Bound :=
  match lookup art194p2 civilCode with
  | .found [r] =>
    if r.kind == .procedure &&
       r.quote == "自中止时效的原因消除之日起满六个月，诉讼时效期间届满。" then
      some ⟨.ge, 6, .calendarMonth, checkedExactBasis⟩
    else none
  | _ => none
private theorem checkedNormBound_extracted :
    checkedNormBound = some ⟨.ge, 6, .calendarMonth, checkedExactBasis⟩ := by
  dsimp only [checkedNormBound, lookup, art194p2, civilCode]
  simp only [CnLawNational.N.CivilCommercial.S001.items, List.filter_append]
  rfl
example : checkedNormBound.bind (fun src =>
    Bound.disagreesAt src ⟨.ge, sixMonthsDays, .calendarDay, checkedExactBasis⟩ sixMonthsDays) =
      none ∧
  checkedNormBound.bind (fun src =>
    Bound.disagreesAt src ⟨.ge, 6, .calendarMonth, checkedExactBasis⟩ 6) = some false := by
  rw [checkedNormBound_extracted]
  decide
example :
    let sched := ReplayFixtures.weekdayFixture2000To2045.classify
    let base (listed : FactStatus) (other : Option FactStatus) : Art194ExactInput :=
      ⟨⟨2021, 5, 1⟩, ⟨2024, 5, 1⟩, ⟨2024, 5, 1⟩, ⟨2024, 2, 1⟩, some ⟨2024, 3, 11⟩,
        listed, other, .noRollover⟩
    ((⟨2024, 9, 11⟩ : Ymd).toOrdinal - (⟨2024, 3, 11⟩ : Ymd).toOrdinal = 184) ∧
    evaluateArt194Exact sched (base .established none) = .determined (.extended ⟨2024, 9, 11⟩) ∧
    evaluateArt194Exact sched (base .negated none) = .determined .undeterminedObstacle ∧
    evaluateArt194Exact sched (base .negated (some .negated)) = .determined (.normal ⟨2024, 5, 1⟩) ∧
    evaluateArt194Exact sched (base .negated (some .established)) = .determined (.extended ⟨2024, 9, 11⟩) :=
  NormSemanticsPilot.ExactTimePeriod.art194_exact_calendar_and_residual_witness
example {d d' : Ymd} (h : d.addMonthsClamped? 6 = some d') :
    181 ≤ d'.toOrdinal - d.toOrdinal ∧ d'.toOrdinal - d.toOrdinal ≤ 184 :=
  CnLaw.Semantics.StatutoryTimePeriodBridge.addMonthsClamped_six_months_ordinal_bounds h
"""


def _residual() -> str:
    m = re.search(r"(?m)^（五）(?P<tail>其他[^。\n]+)。$", _article194())
    if m is None or m["tail"] != RESIDUAL:
        raise AssertionError("Art. 194(1)(5) source anchor changed")
    return f"""open {NS}
open CnLaw.Semantics.PrescriptionSuspensionWindow (assessArt194Obstacle assessSuspension)
open CnLaw NormSemanticsPilot
example : (match lookup art194p1 civilCode with
  | .found [r] => r.cond.contains "因不可抗力等障碍不能行使请求权"
  | _ => false) = true := by
  simp only [art194p1, lookup, civilCode, CnLawNational.N.CivilCommercial.S001.items,
    List.filter_append] <;> decide
example : assessSuspension ⟨0, 230, 50⟩ .negated none = .undetermined := rfl
example : assessArt194Obstacle .negated none = .undetermined := rfl
example : assessArt194Obstacle .negated (some .negated) = .negated := rfl
example : assessArt194Obstacle .negated (some .established) = .established := rfl
example : Residual.assess (Facts := Nat) .unresolved .negated 0 =
    .undetermined := by decide
example : Residual.assess (Facts := Nat) .unresolved .established 0 =
    .established := by decide
example : Residual.assess (Facts := Nat) .closed .undetermined 0 =
    .undetermined := by decide
example : Residual.assess (.explicit (fun n : Nat => if n = 3 then .established else .negated))
    .negated 3 = .established := by decide
"""


def _defense() -> str:
    return """open CnLaw NormSemanticsPilot
open CnLaw.Semantics.CivilTimeLimits (afterExpiry)
example : kinds (lookup art192p1 civilCode) = some [.right] := by
  simp only [art192p1, kinds, lookup, civilCode, CnLawNational.N.CivilCommercial.S001.items,
    List.filter_append] <;> decide
example : kinds (lookup art192p2 civilCode) = some [.prohibition, .prohibition] := by
  simp only [art192p2, kinds, lookup, civilCode, CnLawNational.N.CivilCommercial.S001.items,
    List.filter_append] <;> decide
example : afterExpiry false false = .defenseAvailable :=
  NormSemanticsPilot.baselineDefense_certified
example : afterExpiry true true ≠ .agreementBarsDefense :=
  NormSemanticsPilot.barDefense_not_certified_by_outcome_alone
"""


def _demand() -> str:
    # Mirror the private caller-certified calendar only to state the expected
    # proposition. The proof must be supplied by the existing named theorem.
    return """open CnLaw NormSemanticsPilot NormSemanticsPilot.CrossProvision
open CnLaw.Semantics.CivilTimeLimits (Calendar ordinaryClaimDeadline)
example : demandScope.map (fun s => kinds (lookup s.anchor civilCode)) =
    [some [.procedure], some [.procedure], some [.procedure]] := by
  simp only [demandScope, List.map_cons, List.map_nil, lookup, civilCode,
    CnLawNational.N.CivilCommercial.S001.items, List.filter_append]
  decide
example : outsideProof demandScope =
    [.specialLimitationRule, .courtGrantedExtension, .otherInterruptionGrounds] := by decide
def checkedCalendar : Calendar
  | 0, .twentyYears => some 20
  | 1, .threeYears => some 10
  | 8, .threeYears => some 24
  | _, _ => none
example : ordinaryClaimDeadline checkedCalendar 0 1 (some 8) = some 20 :=
  NormSemanticsPilot.CrossProvision.timely_demand_respects_original_ceiling
"""


@dataclass(frozen=True)
class _Case:
    law: str
    edition: str
    position: str
    theorem: str
    witness: str
    status: str
    modules: tuple[str, ...]
    proof: Callable[[], str]

    def row(self, case_id: str) -> dict:
        return {"case_id": case_id, "law": self.law, "edition": self.edition,
                "position": self.position, "theorem": self.theorem,
                "witness": self.witness, "status": self.status}


_CASES = {
    "synthetic-boundary": _Case(
        "synthetic", "fixture", "day 10", NS + ".Bound.disagreesAt (anonymous examples)",
        "<10 vs <=10 at 10; different basis returns none; not a legal finding",
        "difference", (SHARED,), _synthetic),
    "labor-19-probation": _Case(
        "labor_contract_law", "2012-12-28", "19(1)",
        "CnLaw.Semantics.LaborContract.probation_cliff_at_36_months",
        "35/36 months -> 2/6 months; handwritten model only, no Norm pairing",
        "unpaired", (LABOR,), _labor),
    "civil-194-legacy": _Case(
        "cn_03_001", "2020-05-28", "194(2)",
        "CnLaw.Semantics.PrescriptionSuspensionWindow.art194_expiry_after_clearing",
        "6 calendar months vs 180 days: incomparable units; March 11 to September 11 = 184 days",
        "difference", (SHARED, SUSPENSION), _legacy),
    "civil-194-exact": _Case(
        "cn_03_001", "2020-05-28", "194(2);194(1)(5)",
        "NormSemanticsPilot.ExactTimePeriod.art194_exact_calendar_and_residual_witness; "
        "CnLaw.Semantics.StatutoryTimePeriodBridge.addMonthsClamped_six_months_ordinal_bounds",
        "independent proof of extracted 6-month bound and both comparisons; "
        "2024-03-11 to 2024-09-11 = 184 days; residual remains explicit",
        "aligned", (SHARED, CIVIL_VERIFY), _exact),
    "civil-194-residual": _Case(
        "cn_03_001", "2020-05-28", "194(1)(5)",
        "NormSemanticsPilot.lookup; assessArt194Obstacle (generated examples)",
        "explicit residual retained in text; missing assessment stays undetermined",
        "review", (SHARED, SUSPENSION, CIVIL_VERIFY), _residual),
    "civil-192-defense": _Case(
        "cn_03_001", "2020-05-28", "192(1);192(2)",
        "NormSemanticsPilot.baselineDefense_certified; "
        "NormSemanticsPilot.barDefense_not_certified_by_outcome_alone",
        "right/prohibition lookup and afterExpiry; overlapping facts expose enum scope",
        "partial", (CIVIL_VERIFY,), _defense),
    "civil-188-195-demand": _Case(
        "cn_03_001", "2020-05-28", "188(1);188(2);195(1)",
        "NormSemanticsPilot.CrossProvision.timely_demand_respects_original_ceiling",
        "three Norm anchors; synthetic calendar day 8 demand capped at day 20; outsideProof retained",
        "partial", (CIVIL_VERIFY,), _demand),
    # OrganizationAuthority and ConstitutionAuthority have only private or
    # anonymous witnesses at this baseline. Do not register build-only cases.
}

# Preserve the legacy no-argument suite, not a silently growing default.
DEFAULT_CASES = (
    "synthetic-boundary", "labor-19-probation", "civil-194-legacy",
    "civil-194-exact", "civil-194-residual",
)


def list_cases() -> list[str]:
    return list(_CASES)


def _run(command: list[str]) -> None:
    # Keep stdout available for machine-readable advisory results.
    result = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, encoding="utf-8", errors="replace", check=True)
    if result.stdout:
        print(result.stdout, end="", file=sys.stderr)


def _topic_merge_base() -> str | None:
    """Return `git merge-base HEAD origin/main` when running on a topic branch ahead of `origin/main`."""
    head = subprocess.run(
        ["git", "rev-parse", "--verify", "HEAD"],
        cwd=ROOT, text=True, capture_output=True, check=False,
    )
    mb = subprocess.run(
        ["git", "merge-base", "HEAD", "origin/main"],
        cwd=ROOT, text=True, capture_output=True, check=False,
    )
    if head.returncode == 0 and mb.returncode == 0:
        head_sha, base_sha = head.stdout.strip(), mb.stdout.strip()
        if head_sha and base_sha and head_sha != base_sha:
            return base_sha
    return None


def check_generated_registry(base: str | None = None) -> None:
    """Preserve the aggregate checks from the no-argument advisory (with topic-branch isolation)."""
    effective_base = _topic_merge_base() if base is None else base
    check_cmd = [sys.executable, "scripts/build_norm_verify.py", "--check"]
    if effective_base:
        check_cmd.extend(["--base", effective_base])
    _run(check_cmd)
    targets = ["CnLaw.Generated.NormVerify"]
    if effective_base:
        affected = subprocess.run(
            [sys.executable, "scripts/build_norm_verify.py", "--print-affected-generated", effective_base],
            cwd=ROOT, text=True, capture_output=True, check=True,
        )
        targets.extend(m for m in affected.stdout.splitlines() if m and m not in targets)
    _run(["lake", "build", *targets])


def run_cases(ids: list[str]) -> list[dict]:
    """Run exactly the requested case groups; fail without results on tool/proof errors."""
    unknown = [i for i in ids if i not in _CASES]
    if unknown:
        raise ValueError(f"unknown case IDs: {', '.join(unknown)}")
    if len(set(ids)) != len(ids):
        raise ValueError("duplicate case IDs")
    if not ids:
        return []
    selected = [_CASES[i] for i in ids]
    # Validate selected source anchors before launching Lean.
    proofs = [case.proof() for case in selected]
    if any(not proof.strip() for proof in proofs):
        raise ValueError("empty case proof")
    targets = list(dict.fromkeys(m for case in selected for m in case.modules))
    _run(["lake", "build", *targets])
    with tempfile.TemporaryDirectory(prefix="norm-verify-") as directory:
        for n, (case, proof) in enumerate(zip(selected, proofs)):
            path = Path(directory) / f"Check{n}.lean"
            imports = "".join(f"import {m}\n" for m in case.modules)
            path.write_text(imports + proof, encoding="utf-8", newline="\n")
            _run(["lake", "env", "lean", str(path)])
    return [_CASES[i].row(i) for i in ids]
