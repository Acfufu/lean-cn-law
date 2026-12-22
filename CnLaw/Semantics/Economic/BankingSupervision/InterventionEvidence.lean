import CnLaw.Semantics.Economic.BankingSupervision.Intervention

/-!
# 银行监管审批、整改解除与人身财产措施的适用边界

[《中华人民共和国银行业监督管理法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539)（2007-01-01 起施行的版本）。
在监管适用范围已核实的前提下，区分设立与变更、审批与备案、书面形式与时限。分别刻画解除、接管及两种限制措施的否定条件，检验风险和逾期两条路径。
-/

namespace CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence
open CnLaw.Organization
open CnLaw.Semantics.BankingSupervision.Intervention

theorem review_excluded (f c : FactStatus) (a b : Option Ordering) :
    shareholderReview.expected .established f c a b = .negated ↔
      f = .negated ∧ (c = .negated ∨ a = some .lt ∧ b = some .lt) := by
  have low (x : Option Ordering) : atLeast x = .negated ↔ x = some .lt := by
    cases x with
    | none => decide
    | some k => cases k <;> decide
  simp only [shareholderReview, inScope, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_negated_iff, low]

theorem procedure_failure (r : Option Bool) (a b : FactStatus) :
    productProcedure.expected .established r a b = .negated ↔
      (r = some true ∧ a = .negated) ∨ (r = some false ∧ b = .negated) := by
  cases r with
  | none => simp [productProcedure, inScope]
  | some k => cases k <;> simp [productProcedure, inScope]

theorem late_decision (m : Matter) (t : Option Nat) (w a r : FactStatus) :
    (decision.expected .established m t w a r).1 = .negated ↔
      ∃ n, t = some n ∧ ((m ∈ formationCases.expected ∧ 6 < n) ∨
        (m ∈ businessCases.expected ∧ 3 < n) ∨ (m ∈ officeCases.expected ∧ 30 < n)) := by
  cases t <;> cases m <;> simp [decision, inScope, withinLimit, FactStatus.ofBool_eq_negated_iff,
    formationCases, businessCases, officeCases]

theorem form_failure (m : Matter) (t : Option Nat) (w a r : FactStatus) :
    (decision.expected .established m t w a r).2 = .negated ↔
      w = .negated ∨ a = .negated ∧ r = .negated := by
  simp only [decision, inScope, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem risk_split (d h : FactStatus) :
    ((correction.expected true .established .established .negated d h .established).2 = .negated ∧
     (correction.expected false .established .established .negated d h .established).2 = .established) ↔
     (d = .negated ∧ h = .established) ∨ (h = .negated ∧ d = .established) := by
  cases d <;> cases h <;> decide

theorem overdue_suffices (both : Bool) (d h : FactStatus) :
    (correction.expected both .established .established .established d h .established).2 =
      .established := by
  rfl

theorem release_excluded (r i f c : FactStatus) (n : Option Nat) :
    (release.expected .established r i f c n).2.1 = .negated ↔
      i = .negated ∨ f = .negated ∨ c = .negated := by
  simp only [release, inScope, FactStatus.and_eq_negated_iff]

theorem late_release (r i f c : FactStatus) (t : Option Nat) :
    (release.expected .established r i f c t).2.2 = .negated ↔
      (i = .established ∧ f = .established ∧ c = .established) ∧
        ∃ n, t = some n ∧ 3 < n := by
  have gate (s x : FactStatus) : inScope s x = .negated ↔ s = .established ∧ x = .negated := by
    cases s <;> simp [inScope]
  change inScope (i.and (f.and c)) (withinLimit 3 t) = .negated ↔ _
  rw [gate, FactStatus.and_eq_established_iff, FactStatus.and_eq_established_iff]
  cases t <;> simp [withinLimit, FactStatus.ofBool_eq_negated_iff]

theorem takeover_excluded (a p i : FactStatus) :
    takeover.expected .established a p i = .negated ↔
      (a = .negated ∧ p = .negated) ∨ i = .negated := by
  simp only [takeover, inScope, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem property_excluded (p d a l : FactStatus) :
    (restraints.expected .established p d a l).2 = .negated ↔
      p = .negated ∨ d = .negated ∨ a = .negated := by
  simp only [restraints, inScope, FactStatus.and_eq_negated_iff]

theorem exit_only_failure (p d a l : FactStatus) :
    restraints.expected .established p d a l = (.negated, .established) ↔
      p = .established ∧ d = .established ∧ a = .established ∧ l = .negated := by
  cases p <;> cases d <;> cases a <;> cases l <;> decide

end CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence
