import CnLaw.Semantics.Administrative.IdentityCard.Procedures

/-!
# 居民身份证发放期限、查验事由与信息泄露责任

[《中华人民共和国居民身份证法》](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/203777/index.html)（2012-01-01 起施行的版本）。
按提交登记表后已核定的日数判断发放期限，分开查验地点、查验事由与查验权限。对第19条第1款的工作人员，分别证明刑事、非犯罪处罚和致害民事责任路径何时可以排除。
-/

namespace CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence
open CnLaw.Organization
open CnLaw.Semantics.IdentityCard.Procedures

theorem temporary_ineligible_iff (k : FileKind) (p u : FactStatus) :
    temporary.expected k p u = .negated ↔ p = .negated ∨ u = .negated := by
  cases k <;> cases p <;> cases u <;> decide

theorem late_with_length_iff (d n : Nat) (t p : FactStatus) :
    timely.expected d (some n) t p = .negated ↔
      90 < d ∨ (60 < d ∧ (t = .negated ∨ p = .negated ∨ (n ≤ 30 ∧ 60 + n < d))) := by
  simp only [timely, withinCap]
  split
  · grind
  split
  · grind
  rw [FactStatus.and_eq_negated_iff, FactStatus.and_eq_negated_iff]
  split <;> try split
  all_goals grind

theorem late_without_length_iff (d : Nat) (t p : FactStatus) :
    timely.expected d none t p = .negated ↔
      90 < d ∨ (60 < d ∧ (t = .negated ∨ p = .negated)) := by
  simp only [timely]
  split
  · grind
  split
  · grind
  rw [FactStatus.and_eq_negated_iff, FactStatus.and_eq_negated_iff]
  grind

theorem excessive_extension_unusable (d n : Nat) (t p : FactStatus) (hn : 30 < n) :
    timely.expected d (some n) t p = timely.expected d none t p := by
  simp [timely, withinCap, hn]

theorem venue_excluded_iff (h : Hub → FactStatus) (e g : FactStatus) :
    venue.expected h e g = .negated ↔
      h .rail = .negated ∧ h .coach = .negated ∧ h .port = .negated ∧
      h .wharf = .negated ∧ h .airport = .negated ∧ (e = .negated ∨ g = .negated) := by
  simp only [venue, hubs, List.foldr, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem grounds_excluded_iff (x : Grounds) :
    grounds.expected x = .negated ↔ x.otherLaw = .negated ∧
      (x.need = .negated ∨ (x.suspect = .negated ∧ x.control = .negated ∧
       x.emergency = .negated ∧ (x.related = .negated ∨
         venue.expected x.atHub x.event x.designated = .negated))) := by
  simp only [grounds, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem inspection_excluded_iff (o d s : FactStatus) (x : Grounds) :
    inspection.expected o d s x = .negated ↔
      o = .established ∧ (d = .negated ∨ s = .negated ∨ grounds.expected x = .negated) := by
  cases o <;> simp [inspection, FactStatus.and_eq_negated_iff]

theorem breach_excluded_iff (x : Disclosure) :
    breach.expected x = .negated ↔ x.coveredStaff = .established ∧
      ((x.onDuty = .negated ∧ x.inService = .negated) ∨
       x.cardData = .negated ∨ x.leaked = .negated) := by
  by_cases h : x.coveredStaff = .established <;>
    simp [breach, h, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem criminal_route_excluded_iff (x : Disclosure) (c : FactStatus) :
    (liability.expected x c).1 = .negated ↔
      x.coveredStaff = .established ∧ (breach.expected x = .negated ∨ c = .negated) := by
  by_cases h : x.coveredStaff = .established <;>
    simp [liability, h, FactStatus.and_eq_negated_iff]

theorem noncriminal_route_excluded_iff (x : Disclosure) (c : FactStatus) :
    (liability.expected x c).2 = .negated ↔
      x.coveredStaff = .established ∧ (breach.expected x = .negated ∨ c = .established) := by
  by_cases h : x.coveredStaff = .established <;>
    simp [liability, h, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem civil_route_excluded_iff (x : Disclosure) (h : FactStatus) :
    civil.expected x h = .negated ↔
      x.coveredStaff = .established ∧ (breach.expected x = .negated ∨ h = .negated) := by
  by_cases hs : x.coveredStaff = .established <;>
    simp [civil, hs, FactStatus.and_eq_negated_iff]

theorem harm_independent_of_classification (x : Disclosure) (h : FactStatus)
    (hb : breach.expected x = .established) :
    liability.expected x .undetermined = (.undetermined, .undetermined) ∧
      civil.expected x h = h := by
  have hs := ((breach_iff x).mp hb).1
  exact ⟨missing_classification x _ (.inr ⟨hb, rfl⟩),
    by simp [civil, hs, hb, FactStatus.established_and]⟩

end CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence
