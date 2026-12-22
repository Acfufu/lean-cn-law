import CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration

/-!
# 契税登记查验、拒办与退税申请的独立判断

[《中华人民共和国契税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html)（2021-09-01 起施行的版本）。
把时间顺序、查验事实和缴税合规分开，再检验退税申请资格与依法办理申请的先后关系。逐项排除与证据尚缺会得到不同结果。
-/

namespace CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration

theorem no_unique_date (c v : Option Nat) :
    accrual.expected c v = none ↔ (c = none ∧ v = none) ∨
      ∃ a b, c = some a ∧ v = some b ∧ a ≠ b := by
  cases c <;> cases v <;> simp [accrual]

theorem late_iff (c d : Option Nat) :
    beforeEntry.expected c d = .negated ↔ ∃ t e, c = some t ∧ d = some e ∧ e ≤ t := by
  cases c <;> cases d <;> simp [beforeEntry]

theorem order_open (c d : Option Nat) :
    beforeEntry.expected c d = .undetermined ↔ c = none ∨ d = none := by
  cases c <;> cases d <;> simp [beforeEntry]
  split <;> decide

theorem no_checked_evidence (p r i c : FactStatus) :
    (registry.expected p r i c).checkedEvidence = .negated ↔
    p = .negated ∧ r = .negated ∧ i = .negated := by
  simp only [registry, FactStatus.or_eq_negated_iff]

theorem refusal_excluded (p r i c : FactStatus) :
    (registry.expected p r i c).mustRefuse = .negated ↔ c = .established := by
  simp only [registry, FactStatus.not_eq_negated_iff]

theorem checked_without_decision (p r : FactStatus) :
    registry.expected p r .established .undetermined = ⟨.established, .undetermined⟩ := by
  simp only [registry, FactStatus.or_established]
  rfl

theorem no_application_right (b p f : FactStatus) (g : Grounds) :
    (refund.expected b p g f).mayApply = .negated ↔ b = .negated ∨ p = .negated ∨
    ((g.neverEffective = .negated ∧ g.invalid = .negated) ∧
      g.revoked = .negated ∧ g.terminated = .negated) := by
  simp only [refund, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem no_processing (b p f : FactStatus) (g : Grounds) :
    (refund.expected b p g f).processApplication = .negated ↔
    (refund.expected b p g f).mayApply = .negated ∨ f = .negated := by
  simp only [refund, FactStatus.and_eq_negated_iff]

theorem termination_separates_filing (n i r f : FactStatus) :
    refund.expected .established .established ⟨n, i, r, .established⟩ f = ⟨.established, f⟩ := by
  simp only [refund, FactStatus.or_established, FactStatus.established_and]

end CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence
