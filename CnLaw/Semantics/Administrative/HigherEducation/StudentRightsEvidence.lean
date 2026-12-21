import CnLaw.Semantics.Administrative.HigherEducation.StudentRights

/-!
# 高等教育法中学生资助、活动与毕业条件的否定证据

[《中华人民共和国高等教育法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html)（2018-12-29 起施行的版本）。
在主体及适用范围已确认、发证机构类别已知的条件下，补齐各项否定条件，并比较两种受助义务读法和两类发证机构。共同毕业条件都满足时，成绩不合格而学分待核仍应保留待核结果。
-/

namespace CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence
open CnLaw.Organization
open CnLaw.Semantics.HigherEducation.StudentRights

theorem aid_request_negated_iff (hardship subsidy tuition : FactStatus) :
    aidRequest.expected .established hardship subsidy tuition = .negated ↔
      hardship = .negated ∨ (subsidy = .negated ∧ tuition = .negated) := by
  simp [aidRequest, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem award_group_negated_iff (merit program work : FactStatus) :
    awardGroup.expected .established merit program work = .negated ↔
      merit = .negated ∧ program = .negated ∧ work = .negated := by
  simp [awardGroup, FactStatus.or_eq_negated_iff]

theorem aid_provision_negated_iff (award fund loans : FactStatus) :
    aidProvision.expected award fund loans = .negated ↔
      award = .negated ∨ fund = .negated ∨ loans = .negated := by
  simp [aidProvision, FactStatus.and_eq_negated_iff]

theorem one_unresolved_reading_iff (loan grant : FactStatus) :
    (aidDuty.expected .established loan grant = (.established, .undetermined) ∨
     aidDuty.expected .established loan grant = (.undetermined, .negated)) ↔
      (loan = .undetermined ∧ grant ≠ .undetermined) ∨
      (loan ≠ .undetermined ∧ grant = .undetermined) := by
  cases loan <;> cases grant <;> decide

theorem participation_negated_iff (spare harms : FactStatus) :
    (participation.expected .established spare harms).1 = .negated ↔
      spare = .negated ∨ harms = .established := by
  simp [participation, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem association_activity_negated_iff (campus lawful led managed : FactStatus) :
    (association.expected .established campus lawful led managed).2 = .negated ↔
      lawful = .negated ∨ led = .negated ∨ managed = .negated := by
  simp [association, FactStatus.and_eq_negated_iff]

theorem graduation_negated_iff (r : Study) :
    graduation.expected .established r = .negated ↔
      (r.conduct = .negated ∨ r.withinTerm = .negated ∨ r.courses = .negated) ∨
      (r.grades = .negated ∧ r.credits = .negated) := by
  simp [graduation, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem coursework_failure_dominates (conduct term grades credits : FactStatus) :
    graduation.expected .established ⟨conduct, term, .negated, grades, credits⟩ =
      .negated := by
  exact (graduation_negated_iff _).2 (.inl (.inr (.inr rfl)))

theorem certificate_plan_negated_iff (k : Issuer) (approved : FactStatus) (i : Issue) :
    certification.expected .established (some k) approved i = .negated ↔
      (k = .institute ∧ approved = .negated) ∨ i.durationConsidered = .negated ∨
      i.performanceConsidered = .negated ∨ i.nationalRulesIncludingOtherFactors = .negated := by
  cases k <;> simp [certification, FactStatus.and_eq_negated_iff]

theorem issuer_split_iff (approved : FactStatus) (i : Issue) :
    (certification.expected .established (some .school) approved i = .established ∧
     certification.expected .established (some .institute) approved i = .negated) ↔
      i.durationConsidered = .established ∧ i.performanceConsidered = .established ∧
      i.nationalRulesIncludingOtherFactors = .established ∧ approved = .negated := by
  rw [campus_certificate_iff, certificate_plan_negated_iff]
  constructor
  · rintro ⟨⟨_, hd, hp, hr⟩, h⟩
    exact ⟨hd, hp, hr, by simpa [hd, hp, hr] using h⟩
  · rintro ⟨hd, hp, hr, ha⟩
    exact ⟨⟨.inl rfl, hd, hp, hr⟩, .inl ⟨rfl, ha⟩⟩

theorem degree_request_negated_iff (education selfStudy standard unit : FactStatus) :
    degreeRequest.expected .established education selfStudy standard unit = .negated ↔
      (education = .negated ∧ selfStudy = .negated) ∨
      standard = .negated ∨ unit = .negated := by
  simp [degreeRequest, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

end CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence
