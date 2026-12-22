import CnLaw.Semantics.Economic.CrossStraitInvestment.Proceeds

/-!
# 台湾同胞投资保护法中权益处置、出资与汇款的排除条件

[《中华人民共和国台湾同胞投资保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_cc91604ef2b44c45a63e8d79d241046f.html)（2020-01-01 起施行的版本）。
分开核对共同的标的范围和各自的依法办理条件。只验证成立情形，仍可能将兜底项待核当成明确排除，或把一个汇款去向的障碍套到另一去向。
-/

namespace CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.CrossStraitInvestment.Proceeds
open CnLaw.Semantics.ComparisonConditions

theorem disposition_negated_iff (p i r o t h : FactStatus) :
    let excluded := p = .negated ∧ i = .negated ∧ r = .negated ∧ o = .negated
    ((disposition p i r o t h).1 = .negated ↔ excluded ∨ t = .negated) ∧
    ((disposition p i r o t h).2 = .negated ↔ excluded ∨ h = .negated) := by
  simp [disposition, Residual.assess, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, and_assoc]

theorem residual_controls_succession (other : FactStatus) :
    disposition .negated .negated .negated other .negated .established =
      (.negated, other) := by
  cases other <;> decide

theorem transfer_only_iff (p i r o t h : FactStatus) :
    disposition p i r o t h = (.established, .negated) ↔
      (p = .established ∨ i = .established ∨ r = .established ∨ o = .established) ∧
        t = .established ∧ h = .negated := by
  rw [Prod.ext_iff, (disposition_iff p i r o t h).1, (disposition_negated_iff p i r o t h).2]
  constructor
  · rintro ⟨⟨inc, ht⟩, exc | hh⟩
    · obtain ⟨rfl, rfl, rfl, rfl⟩ := exc
      simp at inc
    · exact ⟨inc, ht, hh⟩
  · rintro ⟨inc, ht, hh⟩
    exact ⟨⟨inc, ht⟩, .inr hh⟩

theorem investment_negated_iff (c t i k a r : FactStatus) :
    ((investment c t i k a r).1 = .negated ↔
      c = .negated ∧ t = .negated ∧ i = .negated ∧ k = .negated ∧ a = .negated) ∧
    ((investment c t i k a r).2 = .negated ↔ r = .negated) := by
  simp [investment, Residual.assess, FactStatus.or_eq_negated_iff, and_assoc]

theorem pending_form_iff (c t i k r : FactStatus) :
    (investment c t i k .undetermined r).1 = .undetermined ↔
      c ≠ .established ∧ t ≠ .established ∧ i ≠ .established ∧ k ≠ .established := by
  change ((c.or t).or (i.or k)).or .undetermined = _ ↔ _
  cases c <;> cases t <;> cases i <;> cases k <;> decide

theorem remittance_negated_iff (r l o f t b : FactStatus) :
    let excluded := (r = .negated ∨ l = .negated) ∧ o = .negated ∧ f = .negated
    ((remittance r l o f t b).1 = .negated ↔ excluded ∨ t = .negated) ∧
    ((remittance r l o f t b).2 = .negated ↔ excluded ∨ b = .negated) := by
  simp [remittance, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem remittance_both_excluded_iff (r l o f t b : FactStatus) :
    remittance r l o f t b = (.negated, .negated) ↔
      ((r = .negated ∨ l = .negated) ∧ o = .negated ∧ f = .negated) ∨
      (t = .negated ∧ b = .negated) := by
  rw [Prod.ext_iff, (remittance_negated_iff r l o f t b).1,
    (remittance_negated_iff r l o f t b).2, or_and_left]

theorem other_income_settles_funds (r l f t b : FactStatus) :
    remittance r l .established f t b = (t, b) := by
  simp only [remittance, FactStatus.established_or, FactStatus.or_established,
    FactStatus.established_and]

theorem pending_acquisition_separates_routes (c t i k a taiwan : FactStatus)
    (h : taiwan ≠ .negated) :
    (investment c t i k a .established).2 = .established ∧
    remittance .established .undetermined .negated .negated taiwan .negated =
      (.undetermined, .negated) := by
  refine ⟨rfl, ?_⟩
  rw [pending_return, ite_eq_right h, ite_eq_left rfl]

end CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence
