import CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess

/-!
# 无障碍信息服务从达标核查到限期改正的证据边界

[《中华人民共和国无障碍环境建设法》](https://hljca.miit.gov.cn/zwgk/zcwj/flfg/art/2023/art_08620fa0fb4d49db976e2de574f50130.html)（2023-09-01 起施行的版本）。
先区分财政资金用途和数字服务类别，再查两类标准的阶段履行。监督部分分开核对部门评估和政府公示，执法部分区分违法事由、责令改正依据与逾期通报依据。
-/

namespace CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence
open CnLaw.Organization
open CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccess
open CnLaw.Organization.FactStatus CnLaw.Semantics.Constitution.LocalOrgans

theorem scope_excluded_iff (f : FactStatus) (k : Medium → FactStatus) (p : Standard → FactStatus) :
    (digital.expected f k p).1 = .negated ↔
      f = .negated ∨ (k .website = .negated ∧ k .platform = .negated ∧ k .app = .negated) := by
  simp [digital, media, and_eq_negated_iff, or_eq_negated_iff]

theorem progress_failed_iff (f : FactStatus) (k : Medium → FactStatus) (p : Standard → FactStatus) :
    (digital.expected f k p).2 = .negated ↔
      (f = .established ∧
       (k .website = .established ∨ k .platform = .established ∨ k .app = .established)) ∧
      (p .design = .negated ∨ p .national = .negated) := by
  rw [← fiscal_media_scope f k p]
  simp [digital, standards, all]
  split <;> simp_all [and_eq_negated_iff]

theorem progress_awaits_funding (k : Medium → FactStatus) (p : Standard → FactStatus) :
    (digital.expected .undetermined k p).2 = .undetermined := by
  simp [digital, and_eq_established_iff]

theorem floor_failed_iff (c a : FactStatus) (xs : List FactStatus) :
    localFloor.expected c a xs = .negated ↔ a = .negated ∨ .negated ∈ xs := by
  cases c <;> simp [localFloor, and_eq_negated_iff, all_eq_negated_iff, eq_comm (a := negated) (b := a)]

theorem floor_requires_complete_inventory (c a : FactStatus) (xs : List FactStatus)
    (hc : c ≠ .established) (ha : a ≠ .negated) (hx : .negated ∉ xs) :
    localFloor.expected c a xs = .undetermined := by
  have hn := (not_congr (floor_failed_iff c a xs)).mpr (by simp [ha, hx])
  have he := (not_congr (local_floor_complete c a xs)).mpr (by simp [hc])
  cases h : localFloor.expected c a xs <;> simp_all

theorem assessment_failed_iff (b : Body) (l : Level) (c d s : FactStatus) :
    (assessments.expected (some (b, l)) c d s).2 = .negated ↔
      b = .localDept ∧ l ≠ .belowCounty ∧
      (c = .negated ∨ d = .negated ∨ s = .negated) := by
  cases b <;> cases l <;> simp [assessments, and_eq_negated_iff]

theorem reports_failed_iff (b : Body) (l : Level) (i p : FactStatus) :
    regularReports.expected (some (b, l)) i p = .negated ↔
      ((b = .localGov ∧ l ≠ .belowCounty) ∨ (b = .centralGov ∧ l = .aboveCounty)) ∧
      (i = .negated ∨ p = .negated) := by
  cases b <;> cases l <;> simp [regularReports, and_eq_negated_iff]

theorem ground_excluded_iff (r : Record) :
    (correction.expected r).1 = .negated ↔
      r.duty = .established ∧ r.unlawfulFailure = .negated := by
  rw [access_correction_ground]
  split <;> simp_all

theorem order_basis_excluded_iff (r : Record) :
    (correction.expected r).2.1 = .negated ↔
      ((∃ k, r.competent k = .established) ∨ r.otherCompetent = .established) ∧
      r.duty = .established ∧ r.unlawfulFailure = .negated := by
  have h : (∃ k, r.competent k = .established) ↔
      r.competent .cyberspace = .established ∨ r.competent .industryIT = .established ∨
      r.competent .telecom = .established ∨ r.competent .broadcasting = .established ∨
      r.competent .press = .established := by
    constructor
    · rintro ⟨k, hk⟩
      cases k <;> simp [hk]
    · rintro (hk | hk | hk | hk | hk)
      · exact ⟨.cyberspace, hk⟩
      · exact ⟨.industryIT, hk⟩
      · exact ⟨.telecom, hk⟩
      · exact ⟨.broadcasting, hk⟩
      · exact ⟨.press, hk⟩
  change (if (sectors.expected.foldr (fun k t => (r.competent k).or t) r.otherCompetent) = established
    then (correction.expected r).1 else undetermined) = negated ↔ _
  split
  · rename_i hp
    rw [ground_excluded_iff]
    simp [sectors, h, or_eq_established_iff, or_assoc] at hp ⊢
    exact fun _ _ => hp
  · rename_i hp
    simp [sectors, h, or_eq_established_iff, or_assoc] at hp ⊢
    simp [hp]

theorem criticism_awaits_basis (r : Record)
    (h : ¬ (((∃ k, r.competent k = .established) ∨ r.otherCompetent = .established) ∧
      r.duty = .established ∧ r.unlawfulFailure = .established)) :
    (correction.expected r).2.2 = .undetermined := by
  rw [← access_order_basis r] at h
  simp only [correction] at h ⊢
  rw [ite_eq_right h]

theorem criticism_excluded_iff (r : Record) :
    (correction.expected r).2.2 = .negated ↔
      (((∃ k, r.competent k = .established) ∨ r.otherCompetent = .established) ∧
      r.duty = .established ∧ r.unlawfulFailure = .established) ∧
      ¬ (r.ordered = .negated ∧ r.elapsed = .established) ∧
      (r.ordered = .negated ∨ r.elapsed = .negated ∨ r.uncorrected = .negated) := by
  rw [← access_order_basis r]
  change (if (correction.expected r).2.1 = .established then
    (if r.ordered = .negated ∧ r.elapsed = .established then undetermined
     else r.ordered.and (r.elapsed.and r.uncorrected)) else undetermined) = negated ↔ _
  split
  · split
    · rename_i h
      simp [h.1, h.2]
    · simp_all [and_eq_negated_iff]
  · simp_all

theorem criticism_tracks_noncorrection (r : Record)
    (hb : ((∃ k, r.competent k = .established) ∨ r.otherCompetent = .established) ∧
      r.duty = .established ∧ r.unlawfulFailure = .established)
    (ho : r.ordered = .established) (he : r.elapsed = .established) :
    (correction.expected r).2.2 = r.uncorrected := by
  rw [← access_order_basis r] at hb
  simp only [correction] at hb ⊢
  rw [ite_eq_left hb]
  cases r.uncorrected <;> simp [ho, he, FactStatus.and]

end CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence
