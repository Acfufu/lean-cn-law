import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 《中华人民共和国义务教育法》送学保障、控辍与监护人责任
2018-12-29 第二次修正本。2026-12-26 核对
https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3517364.html
-/

namespace CnLaw.Semantics.CompulsoryEducation.Attendance
open CnLaw CnLaw.Organization

/-- 法定义务与处置的组成部分，用于比对履行范围。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | statutoryFunctions | educationRights
  | timelyEntry | receiptAndCompletion
  | standardTeaching | teachingQuality | supportiveEnvironment
  | organizeEntry | urgeEntry | difficultyRelief | dropoutPrevention | governmentAssistance
  | criticismAndEducation | correctionByDeadline
  deriving DecidableEq, Repr

@[legal_model] def publicBody : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 5) "1"
    "各级人民政府及其有关部门应当履行本法规定的各项职责，保障适龄儿童、少年接受义务教育的权利。").literalModel
    "履行法定职责并保障受教育权。" "第5条第1款，按所查身份列明职责。"
    [.statutoryFunctions, .educationRights]

@[legal_model] def publicBodyMapping : LegalModel.EnumerationMapping publicBody :=
  publicBody.mapSingle "各级人民政府及其有关部门应当履行本法规定的各项职责，保障适龄儿童、少年接受义务教育的权利"

@[norm_projection] def publicBodyProjection : LegalModel.EnumerationProjection publicBody :=
  publicBodyMapping.statement .duty "各级人民政府及其有关部门"
    (decode := publicBodyMapping.decodeWrapped "各级人民政府及其有关部门应当")

@[legal_model] def family : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 5) "2"
    "适龄儿童、少年的父母或者其他法定监护人应当依法保证其按时入学接受并完成义务教育。").literalModel
    "依法保证按时入学及接受并完成义务教育。" "第5条第2款，按所查身份列明职责。"
    [.timelyEntry, .receiptAndCompletion]

@[legal_model] def familyMapping : LegalModel.EnumerationMapping family :=
  family.mapSingle "适龄儿童、少年的父母或者其他法定监护人应当依法保证其按时入学接受并完成义务教育"

@[norm_projection] def familyProjection : LegalModel.EnumerationProjection family :=
  familyMapping.statement .duty "适龄儿童、少年的父母或者其他法定监护人"
    (decode := familyMapping.decodeWrapped "适龄儿童、少年的父母或者其他法定监护人应当")

@[legal_model] def school : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 5) "3"
    "依法实施义务教育的学校应当按照规定标准完成教育教学任务，保证教育教学质量。").literalModel
    "按规定标准完成任务并保证质量。" "第5条第3款，按所查身份列明职责。"
    [.standardTeaching, .teachingQuality]

@[legal_model] def schoolMapping : LegalModel.EnumerationMapping school :=
  school.mapSingle "依法实施义务教育的学校应当按照规定标准完成教育教学任务，保证教育教学质量"

@[norm_projection] def schoolProjection : LegalModel.EnumerationProjection school :=
  schoolMapping.statement .duty "依法实施义务教育的学校"
    (decode := schoolMapping.decodeWrapped "依法实施义务教育的学校应当")

@[legal_model] def community : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 5) "4"
    "社会组织和个人应当为适龄儿童、少年接受义务教育创造良好的环境。").literalModel
    "为适龄儿童、少年创造良好环境。" "第5条第4款，按所查身份列明职责。"
    [.supportiveEnvironment]

@[legal_model] def communityMapping : LegalModel.EnumerationMapping community :=
  community.mapSingle "社会组织和个人应当为适龄儿童、少年接受义务教育创造良好的环境"

@[norm_projection] def communityProjection : LegalModel.EnumerationProjection community :=
  communityMapping.statement .duty "社会组织和个人"
    (decode := communityMapping.decodeWrapped "社会组织和个人应当")

@[legal_model] def localAuthority : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 13) "1"
    "县级人民政府教育行政部门和乡镇人民政府组织和督促适龄儿童、少年入学，帮助解决适龄儿童、少年接受义务教育的困难，采取措施防止适龄儿童、少年辍学。").literalModel
    "组织和督促入学、帮助解决困难并采取防辍措施。" "第13条第1款，按所查身份列明职责。"
    [.organizeEntry, .urgeEntry, .difficultyRelief, .dropoutPrevention]

@[legal_model] def localMapping : LegalModel.EnumerationMapping localAuthority :=
  localAuthority.mapSingle "县级人民政府教育行政部门和乡镇人民政府组织和督促适龄儿童、少年入学，帮助解决适龄儿童、少年接受义务教育的困难，采取措施防止适龄儿童、少年辍学"

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localAuthority :=
  localMapping.statement .duty "县级人民政府教育行政部门和乡镇人民政府"
    (decode := localMapping.decodeExact
      "组织和督促适龄儿童、少年入学，帮助解决困难，采取措施防止辍学"
      "县级人民政府教育行政部门和乡镇人民政府组织和督促适龄儿童、少年入学，帮助解决适龄儿童、少年接受义务教育的困难，采取措施防止适龄儿童、少年辍学")

@[legal_model] def committee : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 13) "2"
    "居民委员会和村民委员会协助政府做好工作，督促适龄儿童、少年入学。").literalModel
    "协助政府并督促入学。" "第13条第2款，按所查身份列明职责。"
    [.governmentAssistance, .urgeEntry]

@[legal_model] def committeeMapping : LegalModel.EnumerationMapping committee :=
  committee.mapSingle "居民委员会和村民委员会协助政府做好工作，督促适龄儿童、少年入学"

@[norm_projection] def committeeProjection : LegalModel.EnumerationProjection committee :=
  committeeMapping.statement .duty "居民委员会和村民委员会"
    (decode := committeeMapping.decodeWrapped "居民委员会和村民委员会")

@[legal_model] def measures : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_04_008", "2018-12-29"⟩ (.ordinary 58) "1"
    "适龄儿童、少年的父母或者其他法定监护人无正当理由未依照本法规定送适龄儿童、少年入学接受义务教育的，由当地乡镇人民政府或者县级人民政府教育行政部门给予批评教育，责令限期改正。").literalModel
    "法定机关给予批评教育并责令限期改正。" "第58条第1款，限无正当理由未依法送学。"
    [.criticismAndEducation, .correctionByDeadline]

@[legal_model] def measuresMapping : LegalModel.EnumerationMapping measures :=
  measures.mapSingle "适龄儿童、少年的父母或者其他法定监护人无正当理由未依照本法规定送适龄儿童、少年入学接受义务教育的，由当地乡镇人民政府或者县级人民政府教育行政部门给予批评教育，责令限期改正"

@[norm_projection] def measuresProjection : LegalModel.EnumerationProjection measures :=
  measuresMapping.statement .penalty "适龄儿童、少年的父母或者其他法定监护人"
    (decode := measuresMapping.decodeWrapped "适龄儿童、少年的父母或者其他法定监护人无正当理由未依照本法规定送适龄儿童、少年入学接受义务教育的，")
    (prerequisites := ["无正当理由未依照本法规定送适龄儿童、少年入学接受义务教育"])


/-- 单次按一种已核身份查询。otherPublicBody 限其余各级政府及其有关部门。兼具身份分别查询。 -/
@[legal_model, legal_non_action] inductive Role where
  | township | countyEducation | otherPublicBody
  | parent | otherGuardian | implementingSchool | organizationOrIndividual
  | residentsCommittee | villageCommittee
  deriving DecidableEq, Repr

@[legal_model] def publicRoles : LegalModel (List Role) :=
  ⟨{ publicBody.reading with conclusion := "一般保障覆盖各级政府及其有关部门。" }, [.township, .countyEducation, .otherPublicBody]⟩

@[legal_model] def publicRolesMapping : LegalModel.EnumerationMapping publicRoles :=
  publicRoles.mapSingle "各级人民政府及其有关部门"

@[legal_model] def familyRoles : LegalModel (List Role) :=
  ⟨{ family.reading with conclusion := "父母或者其他法定监护人承担家庭保障义务。" }, [.parent, .otherGuardian]⟩

@[legal_model] def familyRolesMapping : LegalModel.EnumerationMapping familyRoles :=
  .ofAtoms [("父母", .parent), ("其他法定监护人", .otherGuardian)]

@[legal_model] def schoolRoles : LegalModel (List Role) :=
  ⟨{ school.reading with conclusion := "限依法实施义务教育的学校。" }, [.implementingSchool]⟩

@[legal_model] def schoolRolesMapping : LegalModel.EnumerationMapping schoolRoles :=
  schoolRoles.mapSingle "依法实施义务教育的学校"

@[legal_model] def communityRoles : LegalModel (List Role) :=
  ⟨{ community.reading with conclusion := "以社会组织或个人身份查询环境保障义务。" }, [.organizationOrIndividual]⟩

@[legal_model] def communityRolesMapping : LegalModel.EnumerationMapping communityRoles :=
  communityRoles.mapSingle "社会组织和个人"

@[legal_model] def localRoles : LegalModel (List Role) :=
  ⟨{ localAuthority.reading with conclusion := "两类机关均负组织和督促等职责。" }, [.countyEducation, .township]⟩

@[legal_model] def localRolesMapping : LegalModel.EnumerationMapping localRoles :=
  .ofAtoms [("县级人民政府教育行政部门", .countyEducation), ("乡镇人民政府", .township)]

@[legal_model] def committeeRoles : LegalModel (List Role) :=
  ⟨{ committee.reading with conclusion := "两类委员会均协助政府并督促入学。" }, [.residentsCommittee, .villageCommittee]⟩

@[legal_model] def committeeRolesMapping : LegalModel.EnumerationMapping committeeRoles :=
  .ofAtoms [("居民委员会", .residentsCommittee), ("村民委员会", .villageCommittee)]

@[legal_model] def enforcingRoles : LegalModel (List Role) :=
  ⟨{ measures.reading with conclusion := "按第58条列明可实施两项措施的机关。" }, [.township, .countyEducation]⟩

@[legal_model] def enforcingRolesMapping : LegalModel.EnumerationMapping enforcingRoles :=
  .ofAtoms [("当地乡镇人民政府", .township), ("县级人民政府教育行政部门", .countyEducation)]

@[legal_model, legal_organization_use] def committeeRefs : OrganizationReferences committeeRolesMapping :=
  ⟨fun
    | .residentsCommittee => some (.organizationType Constitution.LocalOrgans.residentCommitteeType)
    | .villageCommittee => some (.organizationType Constitution.LocalOrgans.villageCommitteeType)
    | _ => none⟩

/-- 适龄场景的义务清单。乡镇与县教育部门同时承担一般与具体职责。 -/
@[legal_model] def duties : LegalModel (Role → List Requirement) :=
  ⟨{ publicBody.reading with
     methods := [.literal, .systematic]
     supporting := [
       ⟨family.reading.source, .relatedProvision, "监护人保障。"⟩,
       ⟨school.reading.source, .relatedProvision, "学校教学。"⟩,
       ⟨community.reading.source, .relatedProvision, "社会环境。"⟩,
       ⟨localAuthority.reading.source, .relatedProvision, "组织入学和控辍。"⟩,
       ⟨committee.reading.source, .relatedProvision, "居村委会协助。"⟩]
     conclusion := "依身份合并一般保障与具体入学工作。"
     scopeNote := "仅列第5条和第13条的职责，不推定已违反义务。" },
   fun r =>
     (if r ∈ publicRoles.expected then publicBody.expected else []) ++
     (if r ∈ familyRoles.expected then family.expected else []) ++
     (if r ∈ schoolRoles.expected then school.expected else []) ++
     (if r ∈ communityRoles.expected then community.expected else []) ++
     (if r ∈ localRoles.expected then localAuthority.expected else []) ++
     (if r ∈ committeeRoles.expected then committee.expected else [])⟩

theorem duties_by_role (r : Role) :
    duties.expected r = match r with
    | .township | .countyEducation =>
      [.statutoryFunctions, .educationRights, .organizeEntry, .urgeEntry,
       .difficultyRelief, .dropoutPrevention]
    | .otherPublicBody => [.statutoryFunctions, .educationRights]
    | .parent | .otherGuardian => [.timelyEntry, .receiptAndCompletion]
    | .implementingSchool => [.standardTeaching, .teachingQuality]
    | .organizationOrIndividual => [.supportiveEnvironment]
    | .residentsCommittee | .villageCommittee => [.governmentAssistance, .urgeEntry] := by
  cases r <;> rfl

theorem urging_scope (r : Role) :
    .urgeEntry ∈ duties.expected r ↔
      r = .township ∨ r = .countyEducation ∨ r = .residentsCommittee ∨ r = .villageCommittee := by
  cases r <;> decide

/-- 针对同一适龄儿童、少年和同一送学义务时点。
送学依本法判断，含依法延缓等因素。正当理由须另查。 -/
@[legal_model] structure Record where
  parent : FactStatus
  otherGuardian : FactStatus
  sentAsRequired : FactStatus
  justified : FactStatus

@[legal_model] def trigger : LegalModel (Record → FactStatus) :=
  ⟨{ measures.reading with
     supporting := [⟨family.reading.source, .relatedProvision, "按时入学与完成教育的区别。"⟩]
     conclusion := "父母或其他法定监护人无正当理由未依法送学才触发。"
     scopeNote := "未完成学业本身不能代替未依法送学。"
     externalFacts := ["身份、是否依法送学及正当理由。"] },
   fun f => ((f.parent.or f.otherGuardian).and f.sentAsRequired.not).and f.justified.not⟩

theorem required_iff (f : Record) :
    trigger.expected f = .established ↔
      ((f.parent = .established ∨ f.otherGuardian = .established) ∧
        f.sentAsRequired = .negated) ∧ f.justified = .negated := by
  simp only [trigger, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    FactStatus.not_eq_established_iff]

theorem excluded_iff (f : Record) :
    trigger.expected f = .negated ↔
      ((f.parent = .negated ∧ f.otherGuardian = .negated) ∨
        f.sentAsRequired = .established) ∨ f.justified = .established := by
  simp only [trigger, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 对拟由一个机关实施的方案，核本条依据。两项措施分别核对，不限先后。
机关或措施明显不合时即使个人责任待查，也能排除此方案。 -/
@[legal_model] def proposal : LegalModel (Record → Role → Bool → Bool → FactStatus) :=
  ⟨{ measures.reading with
     conclusion := "当地乡镇政府、县级政府教育行政部门任一可依法实施两项措施。"
     scopeNote := "两个布尔值依次指拟批评教育、拟责令限期改正。地域管辖另核，不确定具体期限。" },
   fun f r criticism order =>
     if r ∈ enforcingRoles.expected ∧
        measures.expected.all (fun
          | .criticismAndEducation => criticism
          | .correctionByDeadline => order
          | _ => false) then trigger.expected f else .negated⟩

theorem proposal_scope (f : Record) (r : Role) (c d : Bool) :
    proposal.expected f r c d =
      if (r = .township ∨ r = .countyEducation) ∧ c = true ∧ d = true
      then trigger.expected f else .negated := by
  cases r <;> cases c <;> cases d <;> rfl

theorem reason_pending (p : FactStatus) :
    proposal.expected ⟨p, .established, .negated, .undetermined⟩ .township true true =
      .undetermined := by
  cases p <;> rfl

theorem sent_blocks (p g j : FactStatus) :
    trigger.expected ⟨p, g, .established, j⟩ = .negated :=
  (excluded_iff _).mpr (.inl (.inr rfl))

theorem justification_blocks (p g s : FactStatus) :
    trigger.expected ⟨p, g, s, .established⟩ = .negated :=
  (excluded_iff _).mpr (.inr rfl)

theorem village_limit (f : Record) (c d : Bool) :
    .urgeEntry ∈ duties.expected .villageCommittee ∧
    proposal.expected f .villageCommittee c d = .negated := by
  exact ⟨by decide, rfl⟩

example : proposal.expected ⟨.established, .undetermined, .negated, .negated⟩
    .countyEducation true true = .established := by decide

example : proposal.expected ⟨.undetermined, .established, .negated, .negated⟩
    .township true true = .established := by decide

example : proposal.expected ⟨.established, .negated, .negated, .negated⟩
    .township true false = .negated := by decide

example : proposal.expected ⟨.negated, .negated, .undetermined, .undetermined⟩
    .countyEducation true true = .negated := by decide

example : proposal.expected ⟨.undetermined, .negated, .negated, .negated⟩
    .countyEducation true true = .undetermined := by decide

example : proposal.expected ⟨.established, .negated, .undetermined, .negated⟩
    .township true true = .undetermined := by decide

example : proposal.expected ⟨.established, .negated, .negated, .negated⟩
    .countyEducation false true = .negated := by decide

end CnLaw.Semantics.CompulsoryEducation.Attendance
