import CnLaw.Semantics.Economic.GovernmentProcurement.MethodGrounds

/-!
# 政府采购的替代事由与累计添购超限的否定条件

[《中华人民共和国政府采购法》](https://www.sac.gov.cn/xxgk/flfg/art/2015/art_554940d0594a40a6a877dfebf36f9f44.html)（2014-08-31 起施行的版本）。
对邀请招标、竞争性谈判、单一来源及询价分别给出排除事由的充要条件。把同一合同的累计添购结果代入单一来源判断，检验超限对其余路径的影响。
-/

namespace CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.GovernmentProcurement.MethodGrounds

theorem invitation_excluded (s r c : FactStatus) :
    invitation.expected s r c = .negated ↔
    (s = .negated ∨ r = .negated) ∧ c = .negated := by
  simp only [invitation, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem costs_pending (r : FactStatus) :
    invitation.expected .negated r .undetermined = .undetermined := rfl

theorem negotiation_excluded (x : NegotiationFacts) :
    negotiation.expected x = .negated ↔
    (x.noBidders = .negated ∧ x.noQualifiedBid = .negated ∧ x.failedRetender = .negated) ∧
    ((x.complexTechnology = .negated ∧ x.specialNature = .negated) ∨
      (x.specificationsUnclear = .negated ∧ x.requirementsUnclear = .negated)) ∧
    x.tooSlowForUrgency = .negated ∧ x.totalNotComputable = .negated := by
  simp only [negotiation, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem requirements_decide (s r : FactStatus) :
    negotiation.expected ⟨.negated, .negated, .negated, .established, s, .negated,
      r, .negated, .negated⟩ = r := by
  cases r <;> rfl

theorem addition_excluded (c m s : FactStatus) (o p n : Nat) :
    addition.expected c m s o p n = .negated ↔
    o < 10 * (p + n) ∨ ((c = .negated ∧ m = .negated) ∨ s = .negated) := by
  by_cases h : 10 * (p + n) ≤ o
  · simp [addition, h, Nat.not_lt.mpr h, FactStatus.and_eq_negated_iff,
      FactStatus.or_eq_negated_iff]
  · simp [addition, h, Nat.lt_of_not_le h]

theorem one_fen_with_missing_evidence (m : FactStatus) (p n : Nat) :
    addition.expected .established m .undetermined (10 * (p + n)) p n = .undetermined ∧
    addition.expected .established m .undetermined (10 * (p + n)) p (n + 1) = .negated := by
  constructor
  · simp only [addition, Nat.le_refl, ite_true, FactStatus.established_or, FactStatus.established_and]
  · exact (addition_excluded ..).mpr (.inl (by omega))

theorem sole_excluded (u e b a : FactStatus) :
    soleSource.expected u e b a = .negated ↔
    u = .negated ∧ (e = .negated ∨ b = .negated) ∧ a = .negated := by
  simp only [soleSource, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem after_excess (u e b c m s : FactStatus) (o p n : Nat) (over : o < 10 * (p + n)) :
    soleSource.expected u e b (addition.expected c m s o p n) = .negated ↔
    u = .negated ∧ (e = .negated ∨ b = .negated) := by
  simp only [sole_excluded, (addition_excluded c m s o p n).mpr (.inl over), and_true]

theorem inquiry_excluded (g s t a p : FactStatus) :
    inquiry.expected g s t a p = .negated ↔
    g = .negated ∨ s = .negated ∨ t = .negated ∨ a = .negated ∨ p = .negated := by
  simp only [inquiry, FactStatus.and_eq_negated_iff]

theorem stock_pending (p : FactStatus) :
    inquiry.expected .established .established .established .undetermined p =
      if p = .negated then .negated else .undetermined := by
  cases p <;> rfl

end CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence
