import CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTiming

/-!
# 城建税两税分别核对时，区分时点缺失、错配与扣缴缺口

[《中华人民共和国城市维护建设税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193055/content.html)（2021-09-01 起施行的版本）。
两项均适用时，任一项已证发生时点不同或未同时缴纳，就能排除合并符合。时点缺失本身不足以排除。证明把原来要求时点齐全的肯定条件扩展到任意证据，并分别刻画主体、授权、报备及扣缴缺口何时可排除。
-/

namespace CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTiming

theorem taxpayer_negated_iff (v c : FactStatus) :
    taxpayer.expected v c = .negated ↔ v = .negated ∧ c = .negated := by
  exact FactStatus.or_eq_negated_iff v c

theorem discretion_negated_iff (n c i r : FactStatus) :
    (relief.expected n c i r).mayPrescribe = .negated ↔
      n = .negated ∨ c = .negated := by
  exact FactStatus.and_eq_negated_iff n c

theorem reporting_gap_negated_iff (n c i r : FactStatus) :
    (relief.expected n c i r).reportingGap = .negated ↔
      i = .negated ∨ r = .established := by
  simp only [relief, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem timing_established_iff (x : PairEvidence) :
    timing.expected x = .established ↔
      (∃ t, x.principalAccrual = some t ∧ x.localAccrual = some t) ∧
      x.paidTogether = .established := by
  rcases x with ⟨_ | a, _ | b, p⟩ <;> simp [timing, FactStatus.and_eq_established_iff]
  simp [eq_comm]

theorem timing_negated_iff (x : PairEvidence) :
    timing.expected x = .negated ↔
      (∃ a b, x.principalAccrual = some a ∧ x.localAccrual = some b ∧ a ≠ b) ∨
      x.paidTogether = .negated := by
  rcases x with ⟨_ | a, _ | b, p⟩ <;> simp [timing, FactStatus.and_eq_negated_iff]

theorem paired_established_iff (v c : PairEvidence) :
    bothTaxes.expected v c = .established ↔
      ((∃ t, v.principalAccrual = some t ∧ v.localAccrual = some t) ∧
        v.paidTogether = .established) ∧
      ((∃ t, c.principalAccrual = some t ∧ c.localAccrual = some t) ∧
        c.paidTogether = .established) := by
  simp only [bothTaxes, FactStatus.and_eq_established_iff, timing_established_iff]

theorem paired_negated_iff (v c : PairEvidence) :
    bothTaxes.expected v c = .negated ↔
      ((∃ a b, v.principalAccrual = some a ∧ v.localAccrual = some b ∧ a ≠ b) ∨
        v.paidTogether = .negated) ∨
      ((∃ a b, c.principalAccrual = some a ∧ c.localAccrual = some b ∧ a ≠ b) ∨
        c.paidTogether = .negated) := by
  simp only [bothTaxes, FactStatus.and_eq_negated_iff, timing_negated_iff]

theorem partial_dates_reveal_failure (a b : Nat) (h : a ≠ b) (d : Option Nat) :
    bothTaxes.expected ⟨some a, none, .undetermined⟩
      ⟨none, d, .undetermined⟩ = .undetermined ∧
    bothTaxes.expected ⟨some a, some b, .undetermined⟩
      ⟨none, d, .undetermined⟩ = .negated := by
  constructor
  · cases d <;> rfl
  · exact (paired_negated_iff _ _).mpr (.inl (.inl ⟨a, b, rfl, rfl, h⟩))

theorem agent_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).agent = .negated ↔ v = .negated ∧ c = .negated := by
  exact FactStatus.or_eq_negated_iff v c

theorem vat_gap_established_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).vatGap = .established ↔
      v = .established ∧ x = .negated := by
  simp only [withholding, FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff]

theorem vat_gap_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).vatGap = .negated ↔
      v = .negated ∨ x = .established := by
  simp only [withholding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem consumption_gap_negated_iff (v c x y : FactStatus) :
    (withholding.expected v c x y).consumptionGap = .negated ↔
      c = .negated ∨ y = .established := by
  simp only [withholding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

end CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence
