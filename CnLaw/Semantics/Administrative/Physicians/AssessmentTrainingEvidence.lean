import CnLaw.Semantics.Administrative.Physicians.AssessmentTraining

/-!
# 医师执业范围、考核委托与暂停执业的证据边界

[《中华人民共和国医师法》](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992842.html)（2022-03-01 起施行的版本）。
从培训、文书和执业保障逐项核对否定依据。定期考核分别检查权限、受托身份与报备，再区分责令义务、三至六个月整月方案和期满复考结果。
-/

namespace CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Physicians.AssessmentTraining
open CnLaw.TimePeriod

theorem ordinary_expansion_evidence (p t a s : FactStatus) :
    ((expansion.expected p t a s).1 = .established ↔
      p = .established ∧ t = .established ∧ a = .established) ∧
    ((expansion.expected p t a s).1 = .negated ↔
      p = .established ∧ (t = .negated ∨ a = .negated)) := by
  cases p <;> cases t <;> cases a <;> cases s <;> decide

theorem direct_route_negated_iff (p t a s : FactStatus) :
    (expansion.expected p t a s).2 = .negated ↔
      s = .negated ∧ p = .established ∧ (t = .negated ∨ a = .negated) := by
  cases s <;> cases p <;> cases t <;> cases a <;> decide

theorem records_negated_iff (p : FactStatus) (f : RecordFacts) :
    records.expected p f = .negated ↔
      p = .established ∧ f.concealed = .negated ∧ f.forged = .negated ∧
      f.altered = .negated ∧ (f.destroyed = .negated ∨ f.lacksAuthorityToDestroy = .negated) := by
  change (if p = .established then f.concealed.or (f.forged.or
    (f.altered.or (f.destroyed.and f.lacksAuthorityToDestroy))) else .undetermined) = .negated ↔ _
  cases p <;> simp [FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

theorem certificate_negated_iff (i f u m : FactStatus) :
    certificate.expected i f u m = .negated ↔
      i = .established ∧ f = .negated ∧ u = .negated ∧ m = .negated := by
  change (if i = .established then f.or (u.or m) else .undetermined) = .negated ↔ _
  cases i <;> simp [FactStatus.or_eq_negated_iff]

theorem residency_safeguards_negated_iff (f : Residency) :
    residencyMeasures.expected f = .negated ↔
      f.system = .negated ∨ f.teachingIncentives = .negated ∨
      f.benefitsDuringTraining = .negated ∨ f.strictProcess = .negated ∨
      f.strictFinalAssessment = .negated := by
  simp only [residencyMeasures, FactStatus.and_eq_negated_iff]

theorem education_guarantee_negated_iff (i s r p : FactStatus) :
    ongoingEducation.expected i s r p = .negated ↔
      i = .established ∧ (s = .negated ∨ r = .negated ∨ p = .negated) := by
  change (if i = .established then s.and (r.and p) else .undetermined) = .negated ↔ _
  cases i <;> simp [FactStatus.and_eq_negated_iff]

theorem assessor_routes_negated_iff (a e d : FactStatus) :
    ((assessors.expected a e d).1 = .negated ↔
      a = .negated ∧ (e = .negated ∨ d = .negated)) ∧
    ((assessors.expected a e d).2 = .negated ↔
      ¬(a = .established ∧ e = .established) ∧ (e = .negated ∨ d = .negated)) := by
  cases a <;> cases e <;> cases d <;> decide

theorem delegated_route_iff (a e d : FactStatus) :
    (assessors.expected a e d).2 = .established ↔
      a ≠ .established ∧ e = .established ∧ d = .established := by
  cases a <;> cases e <;> cases d <;> decide

theorem filing_negated_iff (a e d s r : FactStatus) :
    resultFiling.expected a e d s r = .negated ↔
      (a ≠ .established ∧ e = .established ∧ d = .established) ∧
      (s = .negated ∨ r = .negated) := by
  change (if (assessors.expected a e d).2 = .established
    then s.and r else .undetermined) = .negated ↔ _
  rw [← delegated_route_iff]
  by_cases h : (assessors.expected a e d).2 = .established <;>
    simp [h, FactStatus.and_eq_negated_iff]

theorem simplified_negated_iff (p l a : FactStatus) :
    simplified.expected p l a = .negated ↔
      p = .established ∧ (l = .negated ∨ a = .established) := by
  cases p <;> cases l <;> cases a <;> decide

theorem corrective_duty_exact (s f p t : FactStatus) (n : Nat) :
    (correctiveOrder.expected s f p n t).1 =
      if s = .established then f else .undetermined := by
  cases s <;> rfl

theorem corrective_terms_negated_iff (s f p t : FactStatus) (n : Nat) :
    (correctiveOrder.expected s f p n t).2 = .negated ↔
      (s = .established ∧ f = .established) ∧
      ((p = .negated ∨ n < 3 ∨ 6 < n) ∨ t = .negated) := by
  change (if (correctiveOrder.expected s f p n t).1 = .established then
    (p.and (.ofBool (decide (3 ≤ n ∧ n ≤ 6)))).and t else .undetermined) = .negated ↔ _
  rw [corrective_duty_exact]
  have outside : FactStatus.ofBool (decide (3 ≤ n ∧ n ≤ 6)) = .negated ↔
      n < 3 ∨ 6 < n := by
    rw [FactStatus.ofBool_eq_negated_iff, decide_eq_false_iff_not]
    omega
  by_cases h : s = .established ∧ f = .established
  · obtain ⟨rfl, rfl⟩ := h
    simp only [↓reduceIte, FactStatus.and_eq_negated_iff, outside, and_self, true_and]
  · by_cases hs : s = .established
    · have hf : f ≠ .established := fun hf => h ⟨hs, hf⟩
      simp [hs, hf]
    · simp [hs]

theorem retest_after_calendar_months (start last day : Ymd) (n : Nat) (passed : FactStatus)
    (lo : 3 ≤ n) (hi : n ≤ 6) (date : start.addMonthsClamped? n = some last)
    (valid : day.valid = true) :
    reassessment.expected .established start n day passed =
      if last.le day then (.established, passed) else (.negated, .undetermined) := by
  apply physician_retest_timing start last day n _ valid passed
  simp [suspensionEnd, suspensionBand, lo, hi, date]

theorem interference_negated_iff (p : FactStatus) (f : Interference) :
    practiceProtection.expected p f = .negated ↔
      p = .established ∧ f.obstructLawfulPractice = .negated ∧
      f.disturbNormalWorkOrLife = .negated ∧ (f.qualifyingMeans = .negated ∨
        f.dignityInfringed = .negated ∧ f.safetyInfringed = .negated) := by
  change (if p = .established then f.obstructLawfulPractice.or (f.disturbNormalWorkOrLife.or
    (f.qualifyingMeans.and (f.dignityInfringed.or f.safetyInfringed))) else .undetermined) =
      .negated ↔ _
  cases p <;> simp [FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff]

end CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence
