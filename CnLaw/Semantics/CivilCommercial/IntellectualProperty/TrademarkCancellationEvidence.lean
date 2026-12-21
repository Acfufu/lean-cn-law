import CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellation

/-!
# 商标法中撤销申请事由、终止公告与无效宣告的证据边界

[《中华人民共和国商标法》](https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html)（2019-11-01 起施行的版本）。
按一件国内注册商标的一项核定商品分查。申请时点与连续未使用时长分别核实。只列终止的肯定条件会遗漏把公告日期不明当作尚未公告的错误。宣告无效另查专用权、既有合同及相应费用的返还。
-/

namespace CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence
open CnLaw.Organization
open CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellation

theorem application_established_iff (g f j : FactStatus) (years : Option Nat) :
    grounds g f j years = .established ↔
      g = .established ∨ (f = .established ∧ j = .negated ∧
        ∃ n, years = some n ∧ 3 ≤ n) := by
  cases years <;> simp [grounds, FactStatus.or_eq_established_iff,
    FactStatus.and_eq_established_iff, FactStatus.not_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem application_negated_iff (g f j : FactStatus) (years : Option Nat) :
    grounds g f j years = .negated ↔
      g = .negated ∧ (f = .negated ∨ j = .established ∨
        ∃ n, years = some n ∧ n < 3) := by
  cases years <;> simp [grounds, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem duration_does_not_establish_filing_date (g f : FactStatus) :
    grounds g f .negated (some 2) = g ∧
    grounds g f .negated (some 3) = g.or f ∧
    grounds .negated .undetermined .negated (some 3) = .undetermined := by
  cases g <;> cases f <;> decide

theorem unchallenged_negated_iff (expired challenged : FactStatus) :
    unchallenged expired challenged = .negated ↔
      expired = .negated ∨ challenged = .established := by
  simp only [unchallenged, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem termination_established_iff (r p : FactStatus) (a : Option Nat) (d : Nat) :
    terminated r p a d = .established ↔
      r = .established ∧ p = .established ∧ ∃ day, a = some day ∧ day ≤ d := by
  cases a <;> simp [terminated, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff]

theorem termination_negated_iff (r p : FactStatus) (a : Option Nat) (d : Nat) :
    terminated r p a d = .negated ↔
      r = .negated ∨ p = .negated ∨ ∃ day, a = some day ∧ d < day := by
  cases a <;> simp [terminated, FactStatus.and_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem publication_day_switch (r : FactStatus) (day : Nat) :
    terminated r .established (some (day + 1)) day = .negated ∧
    terminated r .established (some (day + 1)) (day + 1) = r := by
  cases r <;> simp [terminated, FactStatus.and, FactStatus.ofBool, show ¬ day + 1 ≤ day by omega]

theorem invalidity_scope (v s : FactStatus) :
    (voidFromStart v s = .established ↔ v = .established ∧ s = .established) ∧
    (voidFromStart v s = .negated ↔ v = .negated ∨ s = .negated) := by
  exact ⟨FactStatus.and_eq_established_iff _ _, FactStatus.and_eq_negated_iff _ _⟩

theorem prior_contract_and_return (p unfair : FactStatus) :
    (contractEffects p unfair).1 = p ∧
    ((contractEffects p unfair).2 = .negated ↔ p = .negated ∨ unfair = .negated) := by
  exact ⟨rfl, FactStatus.and_eq_negated_iff _ _⟩

theorem no_manifest_unfairness (p : FactStatus) :
    contractEffects p .negated = (p, .negated) := by
  cases p <;> rfl

end CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence
