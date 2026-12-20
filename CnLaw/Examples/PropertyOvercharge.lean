import CnLaw.Semantics.CivilCommercial.Contracts.PropertyOvercharge

/-!
# Official judgment calibration: PropertyOvercharge

Supreme People's Court, second batch of typical
property-related dispute cases, Case 1.

Zeng v. a certain operation and management centre.

Published: 2026-12-04.

Official source:
https://www.court.gov.cn/zixun/xiangqing/519391.html

Normative source:
Property service dispute interpretation, Article 2,
2020 revision, effective 2021-01-01.

Civil Code: Articles 278 and 944.

This file reproduces the published adjudicative
classification and the court-confirmed amount.

It does not reconstruct unpublished billing facts,
floor area, voting figures, offsets or time-effect
findings.

Run the independent replay from the repository root.

lake build CnLaw.Examples.PropertyOvercharge

lake env lean --run tests/judgments/PropertyOvercharge.lean
-/

namespace CnLaw.Judgments.PropertyOvercharge

open CnLaw.Semantics.PropertyOvercharge

-- Officially published rate figures.
-- Units: RMB fen / month / square metre.

def originalRateFen : Nat := 1800

-- 2019-10-01 to 2020-09-30.
def firstAdjustedRateFen : Nat := 2500

-- 2020-10-01 to 2021-09-30.
def secondAdjustedRateFen : Nat := 2000

-- Officially published aggregate payments.
def totalPaidFen : Nat := 1328400

-- Officially published court-confirmed restitution.
def adjudicatedRefundFen : Nat := 157440

/--
Established findings in the published case:

1. The provider increased the agreed rate.
2. The increase was not approved through collective
   decision of the owners.
3. The court found the increase inconsistent with
   the applicable legal and contractual requirements.

Other requirements and evidence are not fabricated.
-/
def zengFacts : ChargeFacts := {
  kind := .rateIncrease
  contractBreach := .yes
  lawBreach := .yes
  regulationBreach := .unknown
  departmentalRuleBreach := .unknown
  collectiveDecision := .no
  otherAdjustmentRequirements := .unknown
  existingTermImplementation := .unknown
}

/--
The owner paid the disputed amount and sought refund.
The precise illegal component is a published finding.

No outstanding disputed demand is inferred.
-/
def zengRemedy : RemedyFacts := {
  unpaidDemand := .unknown
  illegalChargeDefenseRaised := .unknown
  collected := .yes
  refundRequested := .yes
  collectedIllegalFen := some adjudicatedRefundFen
}

-- published_rates_increased
example :
    originalRateFen < firstAdjustedRateFen ∧
    originalRateFen < secondAdjustedRateFen := by
  decide

-- zeng_unlawful_increase
example :
    illegalCharge .strict zengFacts = .yes := by
  decide

-- zeng_refund_supported
example :
    refundSupport .strict zengFacts zengRemedy = .yes := by
  decide

/-
Replay of the judicial finding, not reconstruction
of the amount from the published rates.
-/
-- zeng_exact_refund
example :
    refundFen .strict zengFacts zengRemedy =
      some 157440 := by
  apply refund_exact_fen .strict zengFacts zengRemedy
  · decide
  · rfl
  · decide

-- published_amount_within_total
example :
    adjudicatedRefundFen ≤ totalPaidFen := by
  decide

-- published_fen_conversion
example :
    adjudicatedRefundFen = 1574 * 100 + 40 := by
  decide

-- Missing data must not fabricate another claim.

example :
    defenseSupport .strict zengFacts zengRemedy =
      .unknown := by
  decide

-- Removing only the amount finding preserves the
-- established restitution ground.

example :
    refundSupport .strict zengFacts
      { zengRemedy with collectedIllegalFen := none } =
      .yes := by
  decide

example :
    refundFen .strict zengFacts
      { zengRemedy with collectedIllegalFen := none } =
      none := by
  decide

-- Synthetic one-variable evidence counterexample.
-- Not an assertion about the actual judgment.

example :
    refundSupport .strict zengFacts
      { zengRemedy with collected := .unknown } =
      .unknown := by
  decide

-- Synthetic amount-boundary regression.
-- No rounding to yuan and no floating-point tolerance.

example :
    refundFen .strict zengFacts
      { zengRemedy with
        collectedIllegalFen := some 157439 } =
      some 157439 := by
  decide

example :
    refundFen .strict zengFacts
      { zengRemedy with
        collectedIllegalFen := some 157441 } =
      some 157441 := by
  decide


end CnLaw.Judgments.PropertyOvercharge
