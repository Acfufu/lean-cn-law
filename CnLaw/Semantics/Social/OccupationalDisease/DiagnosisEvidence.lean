import CnLaw.Semantics.Social.OccupationalDisease.Diagnosis

/-!
# 职业病诊断中的反证、调查期限与用工保护

[《中华人民共和国职业病防治法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250902_4189399.html)（2018-12-29 起施行的版本）。
分开核对肯定诊断义务和未履行状态、提请调查和收到申请、保护期和解除终止行为。只证明各项何时成立，仍可能把反证未查清误作已有反证，或把日数缺失误作超期。
-/

namespace CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence
open CnLaw.Organization
open CnLaw.Semantics.Social.OccupationalDisease.Diagnosis

theorem venue_negated_iff (q : FactStatus) (p : Place → FactStatus) :
    venue.expected q p = .negated ↔ q = .negated ∨
      (p .employer = .negated ∧ p .registration = .negated ∧ p .habitual = .negated) := by
  simp [venue, places, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem diagnosis_ground (contrary positive : FactStatus) :
    ((diagnosis.expected contrary positive).1 = .established ↔ contrary = .negated) ∧
    ((diagnosis.expected contrary positive).1 = .negated ↔ contrary = .established) := by
  cases contrary <;> cases positive <;> decide

theorem omission_negated_iff (contrary positive : FactStatus) :
    (diagnosis.expected contrary positive).2 = .negated ↔
      contrary = .established ∨ positive = .established := by
  simp only [diagnosis, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem certificate_negated_iff (j q s r stamp : FactStatus) :
    certificate.expected j q s r stamp = .negated ↔
      (j = .negated ∨ q = .negated) ∨ s = .negated ∨ r = .negated ∨ stamp = .negated := by
  simp only [certificate, FactStatus.and_eq_negated_iff]

theorem inquiry_and_organisation (n r : FactStatus) (d : Option Nat) :
    (siteInquiry.expected n r d).1 = n ∧
    ((siteInquiry.expected n r d).2.1 = .negated ↔ n = .negated ∨ r = .negated) := by
  exact ⟨rfl, FactStatus.and_eq_negated_iff n r⟩

theorem organisation_deadline (n r : FactStatus) (d : Option Nat) :
    ((siteInquiry.expected n r d).2.2 = .established ↔
      (n = .established ∧ r = .established) ∧ ∃ k, d = some k ∧ k ≤ 10) ∧
    ((siteInquiry.expected n r d).2.2 = .negated ↔
      (n = .negated ∨ r = .negated) ∨ ∃ k, d = some k ∧ 10 < k) := by
  cases d <;> simp [siteInquiry, withinDays, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_established_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem referral_and_receipt (o d b r : FactStatus) (days : Option Nat) :
    ((referral.expected o d b r days).1 = .negated ↔
      o = .negated ∧ d = .negated ∧ b = .negated) ∧
    (referral.expected o d b r days).2.1 = r := by
  simp only [referral, FactStatus.or_eq_negated_iff, and_self]

theorem determination_deadline (o d b r : FactStatus) (days : Option Nat) :
    ((referral.expected o d b r days).2.2 = .established ↔
      r = .established ∧ ∃ k, days = some k ∧ k ≤ 30) ∧
    ((referral.expected o d b r days).2.2 = .negated ↔
      r = .negated ∨ ∃ k, days = some k ∧ 30 < k) := by
  cases days <;> simp [referral, withinDays, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_established_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem deadlines_diverge (d b : FactStatus) (k : Nat) (lo : 10 < k) (hi : k ≤ 30) :
    (siteInquiry.expected .established .established (some k)).2.2 = .negated ∧
    (referral.expected .established d b .established (some k)).2.2 = .established := by
  exact ⟨(organisation_deadline _ _ _).2.mpr (.inr ⟨k, rfl, lo⟩),
    (determination_deadline _ _ _ _ _).1.mpr ⟨rfl, k, rfl, hi⟩⟩

theorem bar_negated_iff (s : FactStatus) (p : Period → FactStatus) (r t : FactStatus) :
    (protection.expected s p r t).1 = .negated ↔
      s = .negated ∨ (p .diagnosis = .negated ∧ p .observation = .negated) := by
  simp [protection, periods, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem prohibited_acts_negated_iff (s : FactStatus) (p : Period → FactStatus) (r t : FactStatus) :
    (protection.expected s p r t).2 = .negated ↔
      (s = .negated ∨ (p .diagnosis = .negated ∧ p .observation = .negated)) ∨
      (r = .negated ∧ t = .negated) := by
  simp [protection, periods, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem observation_without_action (p : Period → FactStatus) (h : p .observation = .established) :
    protection.expected .established p .negated .negated = (.established, .negated) := by
  apply Prod.ext
  · exact (bar_iff _ _ _ _).mpr ⟨rfl, .inr h⟩
  · exact (prohibited_acts_negated_iff _ _ _ _).mpr (.inr ⟨rfl, rfl⟩)

end CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence
