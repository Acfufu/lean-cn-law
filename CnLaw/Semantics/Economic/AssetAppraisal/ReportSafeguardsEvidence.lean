import CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguards
import CnLaw.Kernel.LegalModel.Builders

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

open CnLaw

/- 《中华人民共和国资产评估法》2016-07-02 通过，2016-12-01 起施行。
以下按固定全文版次登记。既有模型以施行日标注，计算对照不改变其法源键。
第3条第2款的适用由外部核定，不能只凭涉及国有资产或公共利益推定。
第8条区分评估师与其他评估专业人员。人数须分别核实、去重，未知不能填零。
第24、27条首款的一般人数和机构盖章要求继续适用。 -/

@[legal_source] def statutoryBasis : LawSource.SourceText :=
  ⟨⟨.registered "cn_05_047", "2016-07-02", 3, "2"⟩,
    "涉及国有资产或者公共利益等事项，法律、行政法规规定需要评估的（以下称法定评估），应当依法委托评估机构评估。"⟩

@[legal_model, legal_non_action] inductive StaffingCondition where
  | assignedSpecialists (minimum : Nat)
  | signingAppraisers (minimum : Nat)
  | agencySeal
  deriving DecidableEq

@[legal_model] def staffing : LegalModel (List StaffingCondition) :=
  teamCheck.atSource
    ⟨⟨.registered "cn_05_047", "2016-07-02", 28, "1"⟩,
      "评估机构开展法定评估业务，应当指定至少两名相应专业类别的评估师承办，评估报告应当由至少两名承办该项业务的评估师签名并加盖评估机构印章。"⟩
    [.assignedSpecialists 2, .signingAppraisers 2, .agencySeal]
    (conclusion := "指定看相应专业类别评估师，签名看实际承办的评估师，各至少两人，另须机构盖章。")
    (scopeNote := "只核法定评估。两组名单不预设相同，签名句未重述专业类别，不判断其他执业限制。")
    (supporting := [.related statutoryBasis "依第3条第2款核实法定评估属性。"])

@[legal_model] def staffingTerms : LegalModel.EnumerationMapping staffing :=
  .ofEntries [
    ("评估机构开展法定评估业务，应当指定至少两名相应专业类别的评估师承办", [.assignedSpecialists 2]),
    ("评估报告应当由至少两名承办该项业务的评估师签名并加盖评估机构印章", [.signingAppraisers 2, .agencySeal])]

/-- 抽取把主体、前提和义务关系分列，报告分句的第二处“应当”也须还原。 -/
@[norm_projection] def staffingProjection : LegalModel.EnumerationProjection staffing :=
  staffingTerms.statement .duty "评估机构"
    (decode := staffingTerms.decodeParts "，评估报告由"
      ["评估机构开展法定评估业务，应当", "评估报告应当由"])
    (prerequisites := ["开展法定评估业务"]) (quantityConstraint := some "至少两名")
    (wrongActors := ["委托人"])
    (variants := [(fun s => s.replace "并加盖评估机构印章" "", none),
      (fun s => s.replace "相应专业类别的" "", none),
      (fun s => s.replace "承办该项业务的" "", none)])

@[legal_model] def statutoryStaffing : LegalModel (Team → FactStatus) :=
  ⟨staffing.reading, fun t => staffing.expected.foldr (fun c rest =>
    FactStatus.and (match c with
      | .assignedSpecialists n => if n ≤ t.assignedSpecialists then .established else .negated
      | .signingAppraisers n => if n ≤ t.signingAppraisers then .established else .negated
      | .agencySeal => t.stamped) rest) .established⟩

@[legal_model, legal_non_action] inductive RetentionMinimum where
  | general (years : Nat)
  | statutory (years : Nat)
  deriving DecidableEq

@[legal_model] def retention : LegalModel (List RetentionMinimum) :=
  archive.atSource
    ⟨⟨.registered "cn_05_047", "2016-07-02", 29, "1"⟩,
      "评估档案的保存期限不少于十五年，属于法定评估业务的，保存期限不少于三十年。"⟩
    [.general 15, .statutory 30]
    (conclusion := "评估机构保存评估档案一般至少十五年，法定业务至少三十年。")
    (scopeNote := "只核拟定保存期覆盖的完整周年，不推算起算日、销毁日、实际履行或其他更长要求。")
    (supporting := [.related statutoryBasis "依第3条第2款核实加长期限的适用条件。",
      .related ⟨⟨.registered "cn_05_047", "2016-07-02", 47, "1.7"⟩,
        "（七）未按本法规定的期限保存评估档案的；"⟩
        "第29条未明写主体。第47条第1款将本项列为评估机构违法情形，作为主体依据，不判断处罚。"])

@[legal_model] def retentionTerms : LegalModel.EnumerationMapping retention :=
  .ofEntries [
    ("评估档案的保存期限不少于十五年", [.general 15]),
    ("属于法定评估业务的，保存期限不少于三十年", [.statutory 30])]

/-- 法定业务前提在第二分句内，只限定三十年下限。 -/
@[norm_projection] def retentionProjection : LegalModel.EnumerationProjection retention :=
  retentionTerms.statement .duty "评估机构"
    (decode := retentionTerms.decodeParts "，属于法定评估业务的，" ["", "属于法定评估业务的，"])
    (quantityConstraint := some "十五年；三十年")
    (wrongActors := ["委托人"])
    (variants := [(fun s => s.replace "属于法定评估业务的，" "", none),
      (fun s => s.replace "三十年" "十五年", none)])

@[legal_model] def retentionCheck : LegalModel (FactStatus → Nat → FactStatus) :=
  ⟨retention.reading, fun s y => retention.expected.foldr (fun c rest =>
    FactStatus.and (match c with
      | .general n => if n ≤ y then .established else .negated
      | .statutory n => if n ≤ y then .established else s.not) rest) .established⟩

theorem staffing_agrees (t : Team) :
    statutoryStaffing.expected t = teamCheck.expected .established t := by
  by_cases h : 2 ≤ t.assignedSpecialists ∧ 2 ≤ t.signingAppraisers
  · simp [statutoryStaffing, staffing, LegalModel.atSource, h.1, h.2, teamCheck,
      FactStatus.and] <;> cases t.stamped <;> rfl
  · rw [(statutory_failure t).2 (by omega)]
    simp [statutoryStaffing, staffing, LegalModel.atSource]
    split <;> try split
    all_goals first | rfl | omega

theorem retention_agrees (s : FactStatus) (y : Nat) :
    retentionCheck.expected s y = archive.expected s y := by
  simp [retentionCheck, retention, LegalModel.atSource, archive, FactStatus.and_established]
  split <;> split <;> simp_all [FactStatus.and] <;> first | omega | cases s <;> rfl

/-- 业务属性待核时，一般底线不足仍可否定。专项人数与三十年均足时只看印章。 -/
theorem pending_joint (t : Team) (y : Nat) :
    (teamCheck.expected .undetermined t).and (retentionCheck.expected .undetermined y) =
      if 2 ≤ t.assignedSpecialists + t.otherAssigned ∧
         2 ≤ t.signingAppraisers + t.otherSigningProfessionals ∧ 15 ≤ y then
        if 2 ≤ t.assignedSpecialists ∧ 2 ≤ t.signingAppraisers ∧ 30 ≤ y then t.stamped
        else FactStatus.undetermined.and t.stamped
      else .negated := by
  rw [retention_agrees]
  simp only [teamCheck, archive, signedReport]
  repeat' first | omega | split
  all_goals cases t.stamped <;> rfl

end CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence
