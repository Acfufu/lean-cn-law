import CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischarge

/-!
# 环境保护税法中超标缴税与达标暂免何时同时被排除

[《中华人民共和国环境保护税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193032/content.html)（2025-10-28 起施行的版本）。
以同一处理场所排放相应应税污染物为单位。单凭两项成立条件，无法排除将检测结果缺失误作两项均不适用。这里分别证明两项否定条件和同时待核的边界，并核对上游排放、固废处理及损害因果关系。
-/

namespace CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischarge

theorem taxpayer_negated_iff (territory operator direct : FactStatus) :
    taxpayer.expected territory operator direct = .negated ↔
      territory = .negated ∨ operator = .negated ∨ direct = .negated := by
  simp only [taxpayer, FactStatus.and_eq_negated_iff]

theorem indirect_negated_iff (delivered stored facility : FactStatus) :
    indirect.expected delivered stored facility = .negated ↔
      delivered = .negated ∧ (stored = .negated ∨ facility = .negated) := by
  simp only [indirect, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem improper_negated_iff (handling compliant : FactStatus) :
    improperHandling.expected handling compliant = .negated ↔
      handling = .negated ∨ compliant = .established := by
  simp only [improperHandling, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem excess_negated_iff (q r : FactStatus) (c : Option Ordering) :
    (outlet.expected q r c).excessDuty = .negated ↔
      (q = .negated ∨ r = .negated) ∨ c = some .lt ∨ c = some .eq := by
  simp only [outlet, FactStatus.and_eq_negated_iff]
  cases c with
  | none => simp
  | some k => cases k <;> simp

theorem relief_negated_iff (q r : FactStatus) (c : Option Ordering) :
    (outlet.expected q r c).temporaryRelief = .negated ↔
      (q = .negated ∨ r = .negated) ∨ c = some .gt := by
  simp only [outlet, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]
  cases c with
  | none => simp
  | some k => cases k <;> simp

theorem both_excluded_iff (q r : FactStatus) (c : Option Ordering) :
    ((outlet.expected q r c).excessDuty = .negated ∧
     (outlet.expected q r c).temporaryRelief = .negated) ↔
      q = .negated ∨ r = .negated := by
  rw [excess_negated_iff, relief_negated_iff]
  cases c with
  | none => simp
  | some k => cases k <;> simp

theorem both_pending_iff (q r : FactStatus) (c : Option Ordering) :
    ((outlet.expected q r c).excessDuty = .undetermined ∧
     (outlet.expected q r c).temporaryRelief = .undetermined) ↔
      q ≠ .negated ∧ r ≠ .negated ∧ c = none := by
  cases c with
  | none => cases q <;> cases r <;> decide
  | some k => cases k <;> cases q <;> cases r <;> decide

theorem excess_with_unresolved_facility (r : FactStatus) (hr : r ≠ .negated) :
    (outlet.expected .undetermined r (some .gt)).excessDuty = .undetermined ∧
    (outlet.expected .undetermined r (some .gt)).temporaryRelief = .negated := by
  cases r <;> simp_all [outlet, FactStatus.and, FactStatus.not]

theorem damage_negated_iff (t o d caused : FactStatus) :
    damageDuty.expected t o d caused = .negated ↔
      (t = .negated ∨ o = .negated ∨ d = .negated) ∨ caused = .negated := by
  simp only [damageDuty, FactStatus.and_eq_negated_iff, taxpayer_negated_iff]

theorem causation_changes_outcome_iff (t o d : FactStatus) :
    (damageDuty.expected t o d .undetermined = .undetermined ∧
     damageDuty.expected t o d .negated = .negated) ↔
      t ≠ .negated ∧ o ≠ .negated ∧ d ≠ .negated := by
  cases t <;> cases o <;> cases d <;> decide

end CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence
