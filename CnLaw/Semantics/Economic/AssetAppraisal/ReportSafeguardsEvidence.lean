import CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguards

/-!
# 评估报告签章、人员资格与档案期限的否定条件

[《中华人民共和国资产评估法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4a57124de6414b9eb2db48bfcdaef0c3.html)（2016-12-01 起施行的版本）。
分别检验承办人数、评估师签名、机构印章与方法限制。一般人数已经不足时，法定评估属性未明也可作出否定判断。
-/

namespace CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguards

theorem signature_failure (t : Team) :
    signedReport.expected t = .negated ↔
    t.signingAppraisers + t.otherSigningProfessionals < 2 ∨ t.stamped = .negated := by
  simp only [signedReport]
  split
  · rename_i h
    simp [Nat.not_lt.mpr h]
  · rename_i h
    simp [Nat.lt_of_not_le h]

theorem signature_open (t : Team) :
    signedReport.expected t = .undetermined ↔
    2 ≤ t.signingAppraisers + t.otherSigningProfessionals ∧ t.stamped = .undetermined := by
  simp only [signedReport]
  split
  · rename_i h
    simp [h]
  · rename_i h
    simp [h]

theorem assignment_veto (s : FactStatus) (t : Team) (h : t.assignedSpecialists + t.otherAssigned < 2) :
    teamCheck.expected s t = .negated := by
  have h₁ : ¬ 2 ≤ t.assignedSpecialists := by omega
  simp [teamCheck, h₁, Nat.not_le.mpr h]

theorem statutory_failure (t : Team) :
    teamCheck.expected .established t = .negated ↔
    t.assignedSpecialists < 2 ∨ t.signingAppraisers < 2 ∨ t.stamped = .negated := by
  simp only [teamCheck]
  split
  · rename_i h
    simp [Nat.not_lt.mpr h.1, Nat.not_lt.mpr h.2]
  · rename_i h
    have f : t.assignedSpecialists < 2 ∨ t.signingAppraisers < 2 := by omega
    split <;> exact ⟨fun _ => f.imp_right Or.inl, fun _ => rfl⟩

theorem status_matters (s : FactStatus) (t : Team)
    (ha : 2 ≤ t.assignedSpecialists + t.otherAssigned)
    (hs : 2 ≤ t.signingAppraisers + t.otherSigningProfessionals)
    (short : t.assignedSpecialists < 2) (hst : t.stamped = .established) :
    teamCheck.expected s t = s.not := by
  simp [teamCheck, signedReport, ha, hs, hst, Nat.not_le.mpr short, FactStatus.and_established]

theorem method_failure (s : FactStatus) (n : Nat) :
    methodCheck.expected s n = .negated ↔
    n = 0 ∨ (n = 1 ∧ s = .negated) ∨ (2 ≤ n ∧ s = .established) := by
  match n with
  | 0 => simp [methodCheck]
  | 1 => simp [methodCheck]
  | m + 2 => simp [methodCheck, FactStatus.not_eq_negated_iff]

theorem review_failure (s r : FactStatus) (n : Nat) :
    reviewCheck.expected s n r = .negated ↔ r = .negated ∨
    n = 0 ∨ (n = 1 ∧ s = .negated) ∨ (2 ≤ n ∧ s = .established) := by
  simp only [reviewCheck, FactStatus.and_eq_negated_iff, method_failure]

theorem single_vs_multiple (r : FactStatus) :
    (reviewCheck.expected .established 1 r, reviewCheck.expected .established 2 r) = (r, .negated) := by
  cases r <;> rfl

theorem retention_failure (s : FactStatus) (y : Nat) :
    archive.expected s y = .negated ↔ y < 15 ∨ (y < 30 ∧ s = .established) := by
  simp only [archive]
  split
  · rename_i h
    have h' : 15 ≤ y := by omega
    simp [Nat.not_lt.mpr h, Nat.not_lt.mpr h']
  · rename_i h
    split
    · rename_i k
      simp [Nat.lt_of_not_le h, Nat.not_lt.mpr k, FactStatus.not_eq_negated_iff]
    · rename_i k
      simp [Nat.lt_of_not_le k]

end CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence
