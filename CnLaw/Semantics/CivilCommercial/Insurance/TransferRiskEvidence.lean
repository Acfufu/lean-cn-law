import CnLaw.Semantics.CivilCommercial.Insurance.TransferRisk

/-!
# 保险法中转让通知、增险免责与解除限制的否定条件

[《中华人民共和国保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015-04-24 起施行的版本）。
分别列出足以排除通知义务、未履行、免责、加费与解除的原始事实。并列核验航程险解除禁令和加费条款，区分货运险例外与收悉后的三十日期限。
-/

namespace CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence
open CnLaw.Organization
open CnLaw.Semantics.Insurance.TransferRisk
open CnLaw.Semantics.ComparisonConditions

theorem notice_duty_negated_iff (t : Transfer) :
    (notice.expected t).1 = .negated ↔
      t.transferred = .negated ∨ t.cargoInsurance = .established ∨
      t.differentNoticeTerms = .established := by
  simp [notice, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff]

theorem notice_failure_negated_iff (t : Transfer) :
    (notice.expected t).2 = .negated ↔
      t.transferred = .negated ∨ t.cargoInsurance = .established ∨
      t.differentNoticeTerms = .established ∨ t.insuredNotified = .established ∨
      t.transfereeNotified = .established := by
  simp [notice, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, or_assoc]

theorem transfer_defence_negated_iff (t : Transfer) (r : Risk) :
    transferDefence.expected t r = .negated ↔
      t.transferred = .negated ∨ t.cargoInsurance = .established ∨
      t.differentNoticeTerms = .established ∨ t.insuredNotified = .established ∨
      t.transfereeNotified = .established ∨ r.materialIncrease = .negated ∨
      r.causedByTransfer = .negated ∨ r.causedAccident = .negated := by
  simp only [transferDefence, FactStatus.and_eq_negated_iff, notice_failure_negated_iff,
    or_assoc]

theorem termination_bar_negated_iff (cargo voyage started : FactStatus) :
    terminationBar.expected cargo voyage started = .negated ↔
      started = .negated ∨ (cargo = .negated ∧ voyage = .negated) := by
  simp [terminationBar, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem transfer_increase_negated_iff (t : Transfer) (r : Risk) (p : Terms)
    (received : FactStatus) (days : Option Nat) :
    (transferResponse t r p received days).increase = .negated ↔
      t.transferred = .negated ∨ r.materialIncrease = .negated ∨
      r.causedByTransfer = .negated ∨ received = .negated ∨
      (∃ d, days = some d ∧ 30 < d) ∨ p.allowsIncrease = .negated := by
  cases days <;> simp [transferResponse, contractual, FactStatus.and_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff, Bound.holds, or_assoc]

theorem transfer_termination_negated_iff (t : Transfer) (r : Risk) (p : Terms)
    (received : FactStatus) (days : Option Nat) :
    (transferResponse t r p received days).terminate = .negated ↔
      t.transferred = .negated ∨ r.materialIncrease = .negated ∨
      r.causedByTransfer = .negated ∨ received = .negated ∨
      (∃ d, days = some d ∧ 30 < d) ∨ p.allowsTermination = .negated ∨
      (p.liabilityStarted = .established ∧
        (t.cargoInsurance = .established ∨ p.voyageInsurance = .established)) := by
  cases days <;> simp [transferResponse, contractual, FactStatus.and_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff, Bound.holds, FactStatus.not_eq_negated_iff,
    bar_iff, or_assoc]

theorem risk_notice_negated_iff (active material cargo : FactStatus) (p : Terms) :
    (riskChange active material cargo p).1 = .negated ↔
      active = .negated ∨ material = .negated := by
  simp [riskChange, FactStatus.and_eq_negated_iff]

theorem risk_increase_negated_iff (active material cargo : FactStatus) (p : Terms) :
    (riskChange active material cargo p).2.increase = .negated ↔
      active = .negated ∨ material = .negated ∨ p.allowsIncrease = .negated := by
  simp [riskChange, contractual, FactStatus.and_eq_negated_iff, or_assoc]

theorem risk_termination_negated_iff (active material cargo : FactStatus) (p : Terms) :
    (riskChange active material cargo p).2.terminate = .negated ↔
      active = .negated ∨ material = .negated ∨ p.allowsTermination = .negated ∨
      (p.liabilityStarted = .established ∧
        (cargo = .established ∨ p.voyageInsurance = .established)) := by
  simp [riskChange, contractual, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, bar_iff, or_assoc]

theorem risk_defence_negated_iff (active material notified cause : FactStatus) :
    riskDefence.expected active material notified cause = .negated ↔
      active = .negated ∨ material = .negated ∨ notified = .established ∨
      cause = .negated := by
  simp [riskDefence, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    or_assoc]

theorem voyage_separates_options (increase terminate : FactStatus) :
    riskChange .established .established .negated
      ⟨.established, .established, increase, terminate⟩ =
        (.established, ⟨increase, .negated⟩) := by
  cases increase <;> cases terminate <;> rfl

theorem cargo_exception_resolves_defence (terms : FactStatus) :
    transferDefence.expected ⟨.established, .negated, .negated, .negated, .undetermined⟩
      ⟨.established, .established, .established⟩ = .undetermined ∧
    transferDefence.expected ⟨.established, .established, terms, .negated, .undetermined⟩
      ⟨.established, .established, .established⟩ = .negated := by
  cases terms <;> decide

end CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence
