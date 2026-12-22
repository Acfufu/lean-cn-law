import CnLaw.Semantics.Administrative.Degree.Authorization

/-!
# 学位授予资格申请、复核与撤销中的证据缺口

[《中华人民共和国学位法》](https://jyt.fujian.gov.cn/jyyw/jyt/202404/t20240427_6440527.htm)（2025-01-01 起施行的版本）。
从九项共同条件追到学士、硕士和博士的不同审批环节。分查公示异议、自主增设点报批和两种资格的撤销事由，明确哪些否定事实足以排除所问条件，哪些缺证仍须保留。
-/

namespace CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Degree.Authorization
open CnLaw.Organization.FactStatus

theorem prerequisites_excluded_iff (c : Conditions) :
    prerequisites.expected c = .negated ↔
      c.orientation = .negated ∨ c.educationMission = .negated ∨
      c.nationalAndLocalNeeds = .negated ∨ c.higherEducationPlan = .negated ∨
      c.staff = .negated ∨ c.facilities = .negated ∨ c.remainingResources = .negated ∨
      c.institutionalStandard = .negated ∨ c.otherLegalConditions = .negated := by
  simp [prerequisites, and_eq_negated_iff]

theorem university_routes_excluded (j : Bool) (c : Conditions) (u g : FactStatus) :
    ((application.expected j (some .university) c u g).1 = .negated ↔
      prerequisites.expected c = .negated ∨ u = .negated) ∧
    ((application.expected j (some .university) c u g).2 = .negated ↔
      prerequisites.expected c = .negated ∨ u = .negated ∨ g = .negated) := by
  simp [application, and_eq_negated_iff]

theorem research_route_excluded_iff (j : Bool) (c : Conditions) (u g : FactStatus) :
    (application.expected j (some .research) c u g).2 = .negated ↔
      prerequisites.expected c = .negated ∨ (j = true ∧ u = .negated) ∨ g = .negated := by
  cases j <;> simp [application, and_eq_negated_iff]

theorem bachelor_procedure_excluded_iff (r : RouteRecord) :
    (procedure.expected r).bachelor = .negated ↔
      r.provincialApproval = .negated ∨ r.subsequentNationalFiling = .negated :=
  and_eq_negated_iff _ _

theorem postgraduate_failures (r : RouteRecord) :
    ((procedure.expected r).master = .negated ↔ r.provincialReview = .negated ∨
      r.expertReview = .negated ∨ r.submittedForNationalApprovalAfterReview = .negated) ∧
    ((procedure.expected r).doctorate = .negated ↔ r.centralEducationReview = .negated ∨
      r.expertReview = .negated ∨ r.submittedForNationalApprovalAfterReview = .negated) := by
  simp [procedure, and_eq_negated_iff]

theorem omission_excluded_iff (n w : Option Nat) (o r : FactStatus) :
    (publicReview.expected n w o r).2.2 = .negated ↔
      o = .negated ∨ r = .established := by
  change o.and r.not = .negated ↔ _
  rw [and_eq_negated_iff, not_eq_negated_iff]

theorem contested_review_pending_iff (n w : Option Nat) (r : FactStatus) :
    (publicReview.expected n w .established r).2.2 = .undetermined ↔ r = .undetermined := by
  change FactStatus.and .established r.not = .undetermined ↔ r = .undetermined
  cases r <;> decide

theorem both_periods_failed_iff (n w : Option Nat) (o r : FactStatus) :
    ((publicReview.expected n w o r).1 = .negated ∧
     (publicReview.expected n w o r).2.1 = .negated) ↔
    (∃ d, n = some d ∧ 90 < d) ∧ (∃ t, w = some t ∧ t < 10) := by
  rw [degree_decision_time_exact, degree_notice_time_exact]
  cases n <;> cases w <;> simp

theorem autonomous_failures (u e p a s : FactStatus) :
    ((autonomous.expected u e p a s).1 = .negated ↔
      u = .established ∧ (e = .negated ∨ p = .negated)) ∧
    ((autonomous.expected u e p a s).2 = .negated ↔
      u = .established ∧ (a = .negated ∨ s = .established)) := by
  cases u <;> simp [autonomous, and_eq_negated_iff, not_eq_negated_iff]

theorem awarding_withdrawal_excluded_iff (j : Bool) (c : WithdrawalCase) :
    (competentWithdrawal.expected j c).1 = .negated ↔
      c.originalAuthority = .established ∧ c.approvedObject = .established ∧
      (c.qualityFailure = .negated ∨ c.serious = .negated) := by
  by_cases h : c.originalAuthority = .established <;>
    by_cases a : c.approvedObject = .established <;>
    simp [competentWithdrawal, assessment, h, a, and_eq_negated_iff]

theorem autonomy_withdrawal_excluded_iff (j : Bool) (c : WithdrawalCase) :
    (competentWithdrawal.expected j c).2 = .negated ↔
      c.nationalCommittee = .established ∧ c.autonomousUnit = .established ∧
      c.trainingFailure = .negated ∧ c.seriousManagementProblem = .negated := by
  by_cases h : c.nationalCommittee = .established <;>
    by_cases a : c.autonomousUnit = .established <;>
    simp [competentWithdrawal, lossOfAutonomy, h, a, or_eq_negated_iff]

theorem point_petition_excluded_iff (a d p r : FactStatus) :
    pointWithdrawal.expected a d p r = .negated ↔
      a = .established ∧ ((d = .negated ∧ p = .negated) ∨ r = .negated) := by
  cases a <;> simp [pointWithdrawal, and_eq_negated_iff, or_eq_negated_iff]

end CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence
