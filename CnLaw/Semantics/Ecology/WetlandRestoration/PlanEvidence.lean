import CnLaw.Semantics.Ecology.WetlandRestoration.Plan

/-!
# 湿地修复方案审批与后期管理的证据边界

[《中华人民共和国湿地保护法》](https://www.forestry.gov.cn/c/www/gkbmgz/300024.jhtml)（2022-06-01 起施行的版本）。
核对重要湿地分级与方案编制、红树林修复、批准前征求意见及完成后的各项要求。仅证明何时满足程序，无法区分尚未查明先后顺序和已经查明征求过晚。
-/

namespace CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence
open CnLaw.Organization
open CnLaw.Semantics.WetlandRestoration.Plan

theorem grade_exclusions (g : Grade → FactStatus) :
    ((classification.expected g).1 = .negated ↔
      g .national = .negated ∧ g .provincial = .negated) ∧
    ((classification.expected g).2 = .negated ↔
      g .national = .established ∨ g .provincial = .established) := by
  simp [classification, grades, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem listing_and_national_exclusion (m s : FactStatus) :
    (listing.expected m s).1 = m ∧
    ((listing.expected m s).2 = .negated ↔ m = .negated ∨ s = .negated) := by
  exact ⟨rfl, FactStatus.and_eq_negated_iff m s⟩

theorem restoration_exclusions (m severe : FactStatus) (a : Area → FactStatus) :
    ((restoration.expected m a severe).1 = .negated ↔ m = .negated ∨
      (a .ecological = .negated ∧ a .marineRisk = .negated ∧
       a .endangered = .negated ∧ a .planting = .negated)) ∧
    ((restoration.expected m a severe).2 = .negated ↔ m = .negated ∨ severe = .negated) := by
  simp [restoration, areas, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem priority_with_rescue_pending (a : Area → FactStatus) (h : a .marineRisk = .established) :
    restoration.expected .established a .undetermined = (.established, .undetermined) := by
  apply Prod.ext
  · exact (priority_iff _ _ _).mpr ⟨rfl, .inr (.inl h)⟩
  · rfl

theorem plan_outcomes (g : Grade → FactStatus) (d : FactStatus) :
    ((plan.expected g d).1 = .established ↔
      g .national = .established ∨ g .provincial = .established) ∧
    ((plan.expected g d).1 = .negated ↔ g .national = .negated ∧ g .provincial = .negated) ∧
    ((plan.expected g d).2 = .negated ↔
      (g .national = .negated ∧ g .provincial = .negated) ∨ d = .established) := by
  simp [plan, important_iff, (grade_exclusions g).1, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

theorem consultation_negated_iff (s : FactStatus) (req decision : Option Nat) :
    beforeApproval.expected s req decision = .negated ↔
      s = .negated ∨ ∃ r d, req = some r ∧ decision = some d ∧ d ≤ r := by
  cases req <;> cases decision <;> simp [beforeApproval, FactStatus.and_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem review_negated_iff (x : Review) :
    reviewSteps.expected x = .negated ↔
      x.submittedToCompetent = .negated ∨ x.approvedByCompetent = .negated ∨
      x.remaining = .negated ∨ ∃ z, x.sought z = .negated ∨
        ∃ r d, x.request z = some r ∧ x.decision = some d ∧ d ≤ r := by
  have mem (z : Sector) : z ∈ sectors.expected := by cases z <;> decide
  simp only [reviewSteps, FactStatus.all, FactStatus.and_eq_negated_iff]
  simp [FactStatus.all_eq_negated_iff, mem, consultation_negated_iff]

theorem implementation_negated_iff (approved conforms : FactStatus) :
    followsPlan.expected approved conforms = .negated ↔
      approved = .negated ∨ conforms = .negated :=
  FactStatus.and_eq_negated_iff approved conforms

theorem aftercare_exclusions (d c p u m t n : FactStatus) :
    ((aftercare.expected d c p u m t n).1 = .negated ↔
      d = .negated ∨ c = .negated ∨ p = .negated ∨ u = .negated) ∧
    ((aftercare.expected d c p u m t n).2.1 = .negated ↔
      d = .negated ∨ m = .negated ∨ t = .negated) ∧
    ((aftercare.expected d c p u m t n).2.2 = .negated ↔
      d = .negated ∨ n = .negated) := by
  simp [aftercare, FactStatus.all, FactStatus.and_eq_negated_iff]

theorem oversight_iff (d c p u m t n : FactStatus) :
    (aftercare.expected d c p u m t n).2.1 = .established ↔
      d = .established ∧ m = .established ∧ t = .established := by
  simp [aftercare, FactStatus.all_eq_established_iff]

theorem oversight_without_publication (c p n : FactStatus) :
    aftercare.expected .established c p .negated .established .established n =
      (.negated, .established, n) := by
  cases c <;> cases p <;> cases n <;> rfl

end CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence
