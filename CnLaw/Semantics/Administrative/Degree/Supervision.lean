import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国学位法》第31至33条 研究生导师配备和博士培养
2024-04-26 通过，2025-01-01 施行。https://qspfw.moe.gov.cn/html/sublaws/20240428/21723.html
逐主体核查履职。评价标准和证据由外部提供，不推导学位决定。
-/

namespace CnLaw.Semantics.Administrative.Degree.Supervision
open CnLaw CnLaw.Organization

/-- 六项义务与款次的对应位置。 -/
@[legal_model, legal_non_action] inductive DutySlot where
  | quality | appointment | mentoring | doctoralUnit | doctoralMentor | doctoralStudent
  deriving DecidableEq, Repr

/-- 对同一件候选成果分别核实准备、学术规范与创新。 -/
@[legal_model] structure Work where
  prepared : FactStatus
  standards : FactStatus
  innovation : FactStatus

@[legal_model] def Work.ready (w : Work) : FactStatus :=
  FactStatus.all [w.prepared, w.standards, w.innovation]

/-- 第31条第1款。otherStages 包括列举之外适用环节的整体管理。 -/
@[legal_model] structure Quality where
  system : FactStatus
  admissions : FactStatus
  training : FactStatus
  conferral : FactStatus
  otherStages : FactStatus
  timelyDisclosure : FactStatus
  publicOversight : FactStatus
  qualityAssured : FactStatus

@[legal_model] def quality : LegalModel (Quality → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 31, "1"⟩,
    "学位授予单位应当建立本单位学位质量保障制度，加强招生、培养、学位授予等全过程质量管理，及时公开相关信息，接受社会监督，保证授予学位的质量。"⟩ : LawSource.SourceText).literalModel
    "质量保障须贯穿各环节，公开和社会监督分别核查。"
    "仅核查第31条第1款学位授予单位的本款义务。"
    (fun e => FactStatus.all [e.system,
      e.admissions,
      e.training,
      e.conferral,
      e.otherStages,
      e.timelyDisclosure,
      e.publicOversight,
      e.qualityAssured])
    (externalFacts := ["学位授予单位的履职证据及各项实质评价。"])

theorem quality_iff (e : Quality) :
    quality.expected e = .established ↔
      e.system = .established ∧
      e.admissions = .established ∧
      e.training = .established ∧
      e.conferral = .established ∧
      e.otherStages = .established ∧
      e.timelyDisclosure = .established ∧
      e.publicOversight = .established ∧
      e.qualityAssured = .established := by
  change FactStatus.all [e.system,
      e.admissions,
      e.training,
      e.conferral,
      e.otherStages,
      e.timelyDisclosure,
      e.publicOversight,
      e.qualityAssured] = .established ↔ _
  simp [FactStatus.all_eq_established_iff]

/- 各款以完整原句登记。抽取的行为不含主体、应当及句号，解码时按款补回。
主体另行比对。未收录的行为改写保留待定，已识别的行为配错主体则明确不符。 -/
@[legal_model] def qualityClause : LegalModel (List DutySlot) :=
  quality.reading.source.literalModel
    "质量保障须贯穿各环节，公开和社会监督分别核查。" "第31条第1款完整义务。" [.quality]

@[legal_model] def qualityTerms : LegalModel.EnumerationMapping qualityClause :=
  qualityClause.mapSingleExplicit
    "学位授予单位应当建立本单位学位质量保障制度，加强招生、培养、学位授予等全过程质量管理，及时公开相关信息，接受社会监督，保证授予学位的质量。" [.quality]

@[norm_projection] def qualityProjection : LegalModel.EnumerationProjection qualityClause :=
  qualityTerms.statement .duty "学位授予单位"
    (decode := qualityTerms.decodeWrapped "学位授予单位应当" "。")
    (variants := [(fun _ => "建立本单位学位质量保障制度", none)])
    (wrongActors := ["博士研究生"])

/-- 第32条第1款。对同一名研究生的一个导师岗位，配备合格人员与四项管理机制缺一不可。 -/
@[legal_model] structure Appointment where
  assigned : FactStatus
  conduct : FactStatus
  teacher : FactStatus
  researcher : FactStatus
  professional : FactStatus
  academic : FactStatus
  practical : FactStatus
  selection : FactStatus
  assessment : FactStatus
  monitoring : FactStatus
  adjustment : FactStatus

@[legal_model] def appointment : LegalModel (Appointment → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 32, "1"⟩,
    "学位授予单位应当为研究生配备品行良好、具有较高学术水平或者较强实践能力的教师、科研人员或者专业人员担任指导教师，建立遴选、考核、监督和动态调整机制。"⟩ : LawSource.SourceText).literalModel
    "对同一名研究生的一个导师岗位，配备合格人员与四项管理机制缺一不可。"
    "仅核查第32条第1款学位授予单位的本款义务。"
    (fun e => FactStatus.all [e.assigned,
      e.conduct,
      FactStatus.any [e.teacher, e.researcher, e.professional],
      e.academic.or e.practical,
      e.selection,
      e.assessment,
      e.monitoring,
      e.adjustment])
    (externalFacts := ["学位授予单位的履职证据及各项实质评价。"])

theorem appointment_iff (e : Appointment) :
    appointment.expected e = .established ↔
      e.assigned = .established ∧
      e.conduct = .established ∧
      (e.teacher = .established ∨ e.researcher = .established ∨ e.professional = .established) ∧
      (e.academic = .established ∨ e.practical = .established) ∧
      e.selection = .established ∧
      e.assessment = .established ∧
      e.monitoring = .established ∧
      e.adjustment = .established := by
  change FactStatus.all [e.assigned,
      e.conduct,
      FactStatus.any [e.teacher, e.researcher, e.professional],
      e.academic.or e.practical,
      e.selection,
      e.assessment,
      e.monitoring,
      e.adjustment] = .established ↔ _
  simp [FactStatus.all_eq_established_iff, FactStatus.any_eq_established_iff,
    FactStatus.or_eq_established_iff]
  simp [eq_comm]

@[legal_model] def appointmentClause : LegalModel (List DutySlot) :=
  appointment.reading.source.literalModel
    "对同一名研究生的一个导师岗位，配备合格人员与四项管理机制缺一不可。" "第32条第1款完整义务。" [.appointment]

@[legal_model] def appointmentTerms : LegalModel.EnumerationMapping appointmentClause :=
  appointmentClause.mapSingleExplicit
    "学位授予单位应当为研究生配备品行良好、具有较高学术水平或者较强实践能力的教师、科研人员或者专业人员担任指导教师，建立遴选、考核、监督和动态调整机制。" [.appointment]

@[norm_projection] def appointmentProjection : LegalModel.EnumerationProjection appointmentClause :=
  appointmentTerms.statement .duty "学位授予单位"
    (decode := appointmentTerms.decodeWrapped "学位授予单位应当" "。")
    (variants := [(fun _ => "为研究生配备品行良好、具有较高学术水平并且较强实践能力的教师、科研人员或者专业人员担任指导教师，建立遴选、考核、监督和动态调整机制", none)])
    (wrongActors := ["博士研究生"])

/-- 第32条第2款。指导研究和实践均须覆盖，指导提高学术或专业水平有一即可。 -/
@[legal_model] structure Mentoring where
  exampleSet : FactStatus
  moralEducation : FactStatus
  care : FactStatus
  guideResearch : FactStatus
  guidePractice : FactStatus
  guideEthics : FactStatus
  guideStandards : FactStatus
  guideAcademicGrowth : FactStatus
  guideProfessionalGrowth : FactStatus

@[legal_model] def mentoring : LegalModel (Mentoring → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 32, "2"⟩,
    "研究生指导教师应当为人师表，履行立德树人职责，关心爱护学生，指导学生开展相关学术研究和专业实践、遵守学术道德和学术规范、提高学术水平或者专业水平。"⟩ : LawSource.SourceText).literalModel
    "指导研究和实践均须覆盖，指导提高学术或专业水平有一即可。"
    "仅核查第32条第2款研究生指导教师的本款义务。"
    (fun e => FactStatus.all [e.exampleSet,
      e.moralEducation,
      e.care,
      e.guideResearch,
      e.guidePractice,
      e.guideEthics,
      e.guideStandards,
      e.guideAcademicGrowth.or e.guideProfessionalGrowth])
    (externalFacts := ["研究生指导教师的履职证据及各项实质评价。"])

theorem mentoring_iff (e : Mentoring) :
    mentoring.expected e = .established ↔
      e.exampleSet = .established ∧
      e.moralEducation = .established ∧
      e.care = .established ∧
      e.guideResearch = .established ∧
      e.guidePractice = .established ∧
      e.guideEthics = .established ∧
      e.guideStandards = .established ∧
      (e.guideAcademicGrowth = .established ∨ e.guideProfessionalGrowth = .established) := by
  change FactStatus.all [e.exampleSet,
      e.moralEducation,
      e.care,
      e.guideResearch,
      e.guidePractice,
      e.guideEthics,
      e.guideStandards,
      e.guideAcademicGrowth.or e.guideProfessionalGrowth] = .established ↔ _
  simp [FactStatus.all_eq_established_iff,
    FactStatus.or_eq_established_iff]

@[legal_model] def mentoringClause : LegalModel (List DutySlot) :=
  mentoring.reading.source.literalModel
    "指导研究和实践均须覆盖，指导提高学术或专业水平有一即可。" "第32条第2款完整义务。" [.mentoring]

@[legal_model] def mentoringTerms : LegalModel.EnumerationMapping mentoringClause :=
  mentoringClause.mapSingleExplicit
    "研究生指导教师应当为人师表，履行立德树人职责，关心爱护学生，指导学生开展相关学术研究和专业实践、遵守学术道德和学术规范、提高学术水平或者专业水平。" [.mentoring]

@[norm_projection] def mentoringProjection : LegalModel.EnumerationProjection mentoringClause :=
  mentoringTerms.statement .duty "研究生指导教师"
    (decode := mentoringTerms.decodeWrapped "研究生指导教师应当" "。")
    (variants := [(fun _ => "为人师表，履行立德树人职责", none)])
    (wrongActors := ["博士研究生"])

/-- 第33条第1款。博士授予点建设、培养、管理和支持均须落实。 -/
@[legal_model] structure DoctoralUnit where
  innovationFocus : FactStatus
  programDevelopment : FactStatus
  training : FactStatus
  management : FactStatus
  support : FactStatus
  degreeQualityImprovement : FactStatus

@[legal_model] def doctoralUnit : LegalModel (DoctoralUnit → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 33, "1"⟩,
    "博士学位授予单位应当立足培养高层次创新人才，加强博士学位授予点建设，加大对博士研究生的培养、管理和支持力度，提高授予博士学位的质量。"⟩ : LawSource.SourceText).literalModel
    "博士授予点建设、培养、管理和支持均须落实。"
    "仅核查第33条第1款博士学位授予单位的本款义务。"
    (fun e => FactStatus.all [e.innovationFocus,
      e.programDevelopment,
      e.training,
      e.management,
      e.support,
      e.degreeQualityImprovement])
    (externalFacts := ["博士学位授予单位的履职证据及各项实质评价。"])

theorem doctoralUnit_iff (e : DoctoralUnit) :
    doctoralUnit.expected e = .established ↔
      e.innovationFocus = .established ∧
      e.programDevelopment = .established ∧
      e.training = .established ∧
      e.management = .established ∧
      e.support = .established ∧
      e.degreeQualityImprovement = .established := by
  change FactStatus.all [e.innovationFocus,
      e.programDevelopment,
      e.training,
      e.management,
      e.support,
      e.degreeQualityImprovement] = .established ↔ _
  simp [FactStatus.all_eq_established_iff]

@[legal_model] def doctoralUnitClause : LegalModel (List DutySlot) :=
  doctoralUnit.reading.source.literalModel
    "博士授予点建设、培养、管理和支持均须落实。" "第33条第1款完整义务。" [.doctoralUnit]

@[legal_model] def doctoralUnitTerms : LegalModel.EnumerationMapping doctoralUnitClause :=
  doctoralUnitClause.mapSingleExplicit
    "博士学位授予单位应当立足培养高层次创新人才，加强博士学位授予点建设，加大对博士研究生的培养、管理和支持力度，提高授予博士学位的质量。" [.doctoralUnit]

@[norm_projection] def doctoralUnitProjection : LegalModel.EnumerationProjection doctoralUnitClause :=
  doctoralUnitTerms.statement .duty "博士学位授予单位"
    (decode := doctoralUnitTerms.decodeWrapped "博士学位授予单位应当" "。")
    (variants := [(fun _ => "立足培养高层次创新人才，加强博士学位授予点建设", none)])
    (wrongActors := ["博士研究生"])

/-- 第33条第2款。关键环节严格把关和全过程加强指导不能相互替代。 -/
@[legal_model] structure DoctoralMentor where
  diligentTraining : FactStatus
  criticalChecks : FactStatus
  continuousGuidance : FactStatus
  trainingQualityImprovement : FactStatus

@[legal_model] def doctoralMentor : LegalModel (DoctoralMentor → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 33, "2"⟩,
    "博士研究生指导教师应当认真履行博士研究生培养职责，在培养关键环节严格把关，全过程加强指导，提高培养质量。"⟩ : LawSource.SourceText).literalModel
    "关键环节严格把关和全过程加强指导不能相互替代。"
    "仅核查第33条第2款博士研究生指导教师的本款义务。"
    (fun e => FactStatus.all [e.diligentTraining,
      e.criticalChecks,
      e.continuousGuidance,
      e.trainingQualityImprovement])
    (externalFacts := ["博士研究生指导教师的履职证据及各项实质评价。"])

theorem doctoralMentor_iff (e : DoctoralMentor) :
    doctoralMentor.expected e = .established ↔
      e.diligentTraining = .established ∧
      e.criticalChecks = .established ∧
      e.continuousGuidance = .established ∧
      e.trainingQualityImprovement = .established := by
  change FactStatus.all [e.diligentTraining,
      e.criticalChecks,
      e.continuousGuidance,
      e.trainingQualityImprovement] = .established ↔ _
  simp [FactStatus.all_eq_established_iff]

@[legal_model] def doctoralMentorClause : LegalModel (List DutySlot) :=
  doctoralMentor.reading.source.literalModel
    "关键环节严格把关和全过程加强指导不能相互替代。" "第33条第2款完整义务。" [.doctoralMentor]

@[legal_model] def doctoralMentorTerms : LegalModel.EnumerationMapping doctoralMentorClause :=
  doctoralMentorClause.mapSingleExplicit
    "博士研究生指导教师应当认真履行博士研究生培养职责，在培养关键环节严格把关，全过程加强指导，提高培养质量。" [.doctoralMentor]

@[norm_projection] def doctoralMentorProjection : LegalModel.EnumerationProjection doctoralMentorClause :=
  doctoralMentorTerms.statement .duty "博士研究生指导教师"
    (decode := doctoralMentorTerms.decodeWrapped "博士研究生指导教师应当" "。")
    (variants := [(fun _ => "认真履行博士研究生培养职责，在培养关键环节严格把关", none)])
    (wrongActors := ["博士研究生"])

/-- 第33条第3款。认真准备的同一成果须同时符合学术规范和创新要求。 -/
@[legal_model] structure DoctoralStudent where
  study : FactStatus
  practice : FactStatus
  thesis : Work
  practicalOutput : Work

@[legal_model] def doctoralStudent : LegalModel (DoctoralStudent → FactStatus) :=
  (⟨⟨.registered "cn_04_079", "2024-04-26", .ordinary 33, "3"⟩,
    "博士研究生应当努力钻研和实践，认真准备学位论文或者实践成果，确保符合学术规范和创新要求。"⟩ : LawSource.SourceText).literalModel
    "认真准备的同一成果须同时符合学术规范和创新要求。"
    "仅核查第33条第3款博士研究生的本款义务。"
    (fun e => FactStatus.all [e.study,
      e.practice,
      e.thesis.ready.or e.practicalOutput.ready])
    (externalFacts := ["博士研究生的履职证据及各项实质评价。"])

theorem doctoralStudent_iff (e : DoctoralStudent) :
    doctoralStudent.expected e = .established ↔
      e.study = .established ∧
      e.practice = .established ∧
      ((e.thesis.prepared = .established ∧ e.thesis.standards = .established ∧ e.thesis.innovation = .established) ∨
      (e.practicalOutput.prepared = .established ∧ e.practicalOutput.standards = .established ∧
       e.practicalOutput.innovation = .established)) := by
  change FactStatus.all [e.study,
      e.practice,
      e.thesis.ready.or e.practicalOutput.ready] = .established ↔ _
  simp [Work.ready, FactStatus.all_eq_established_iff,
    FactStatus.or_eq_established_iff]

@[legal_model] def doctoralStudentClause : LegalModel (List DutySlot) :=
  doctoralStudent.reading.source.literalModel
    "认真准备的同一成果须同时符合学术规范和创新要求。" "第33条第3款完整义务。" [.doctoralStudent]

@[legal_model] def doctoralStudentTerms : LegalModel.EnumerationMapping doctoralStudentClause :=
  doctoralStudentClause.mapSingleExplicit
    "博士研究生应当努力钻研和实践，认真准备学位论文或者实践成果，确保符合学术规范和创新要求。" [.doctoralStudent]

@[norm_projection] def doctoralStudentProjection : LegalModel.EnumerationProjection doctoralStudentClause :=
  doctoralStudentTerms.statement .duty "博士研究生"
    (decode := doctoralStudentTerms.decodeWrapped "博士研究生应当" "。")
    (variants := [(fun _ => "努力钻研和实践，认真准备学位论文或者实践成果", none)])
    (wrongActors := ["博士研究生指导教师"])

/-- 实践路径允许学术水平未定，品行和动态调整机制仍各自必要。 -/
theorem practitioner_route (academic conduct adjustment : FactStatus) :
    appointment.expected
      ⟨.established, conduct, .negated, .negated, .established, academic,
       .established, .established, .established, .established, adjustment⟩ =
      conduct.and adjustment := by
  cases academic <;> cases conduct <;> cases adjustment <;> decide

/-- 其余条件齐备时，一个身份待核且其余身份排除，不能肯定也不能否定配备合规。 -/
theorem unresolved_role (academic : FactStatus) :
    appointment.expected
      ⟨.established, .established, .negated, .undetermined, .negated, academic,
       .established, .established, .established, .established, .established⟩ =
      .undetermined := by
  cases academic <;> decide

/-- 对同一研究生的导师，博士身份决定是否叠加第33条第2款。
身份未定时保留两种适用可能；共同义务已违反仍可排除全项合规。 -/
@[legal_model] def supervision : LegalModel (FactStatus → Mentoring → DoctoralMentor → FactStatus) :=
  doctoralMentor.reading.source.literalModel
    "博士导师同时承担研究生导师的一般职责。"
    "仅核查导师本人，不以单位配备或学生成果代替履职。"
    (fun doctoral m d => (mentoring.expected m).and (doctoral.not.or (doctoralMentor.expected d)))
    (supporting := [⟨mentoring.reading.source, .relatedProvision, "研究生导师的共同职责。"⟩])
    (externalFacts := ["同一培养关系是否为博士阶段及两款履职证据。"])

theorem supervision_cases (m : Mentoring) (d : DoctoralMentor) (level : FactStatus) :
    supervision.expected level m d =
      match level with
      | .negated => mentoring.expected m
      | .established => (mentoring.expected m).and (doctoralMentor.expected d)
      | .undetermined =>
        match mentoring.expected m, doctoralMentor.expected d with
        | .negated, _ => .negated
        | .established, .established => .established
        | _, _ => .undetermined := by
  change (mentoring.expected m).and (level.not.or (doctoralMentor.expected d)) = _
  cases level <;> cases mentoring.expected m <;> cases doctoralMentor.expected d <;> decide

/-- 共同职责已履行，但漏掉关键环节，三种身份信息产生三个不同结果。 -/
theorem missed_checkpoint (level : FactStatus) :
    supervision.expected level
      ⟨.established, .established, .established, .established, .established,
       .established, .established, .negated, .established⟩
      ⟨.established, .negated, .established, .established⟩ = level.not := by
  cases level <;> decide

/-- 论文缺创新，实践成果不合规范，不能在两件成果之间拼接条件。 -/
theorem split_work (study practice : FactStatus) :
    doctoralStudent.expected
      ⟨study, practice, ⟨.established, .established, .negated⟩,
       ⟨.established, .negated, .established⟩⟩ = .negated := by
  cases study <;> cases practice <;> decide

theorem practical_work (innovation : FactStatus) :
    doctoralStudent.expected
      ⟨.established, .established, ⟨.negated, .undetermined, .undetermined⟩,
       ⟨.established, .established, innovation⟩⟩ = innovation := by
  cases innovation <;> decide

example : appointment.expected
    ⟨.established, .established, .negated, .negated, .negated, .established,
     .established, .established, .established, .established, .established⟩ = .negated := by decide

example : quality.expected
    ⟨.established, .established, .established, .established, .established,
     .negated, .undetermined, .established⟩ = .negated := by decide

/-- 同一博士培养场景，按单位职责合并核对；不混入导师个人或学生的行为。 -/
@[legal_model] def unitReview : LegalModel (Quality → Appointment → DoctoralUnit → FactStatus) :=
  doctoralUnit.reading.source.literalModel
    "博士单位的专项投入不能替代全过程保障和本次导师配备管理。"
    "仅合并第31条、第32条第1款、第33条第1款的单位义务。"
    (fun q a d => FactStatus.all [quality.expected q, appointment.expected a, doctoralUnit.expected d])
    (supporting := [⟨quality.reading.source, .relatedProvision, "单位质量保障。"⟩,
      ⟨appointment.reading.source, .relatedProvision, "导师配备与机制。"⟩])
    (externalFacts := ["同一单位在该博士培养场景下三款义务的履行证据。"])

theorem unit_pending (q : Quality) (a : Appointment) (d : DoctoralUnit) :
    unitReview.expected q a d = .undetermined ↔
      (quality.expected q ≠ .negated ∧ appointment.expected a ≠ .negated ∧
        doctoralUnit.expected d ≠ .negated) ∧
      (quality.expected q = .undetermined ∨ appointment.expected a = .undetermined ∨
        doctoralUnit.expected d = .undetermined) := by
  change FactStatus.all [quality.expected q, appointment.expected a, doctoralUnit.expected d] =
    .undetermined ↔ _
  simp [FactStatus.all_eq_undetermined_iff]
  simp [eq_comm]

theorem missing_support (q : Quality) (a : Appointment) (d : DoctoralUnit) :
    unitReview.expected q a { d with support := .negated } = .negated := by
  change FactStatus.all [quality.expected q, appointment.expected a,
    FactStatus.all [d.innovationFocus, d.programDevelopment, d.training, d.management,
      .negated, d.degreeQualityImprovement]] = .negated
  simp [FactStatus.all_eq_negated_iff]
  right
  right
  symm
  simp [FactStatus.all_eq_negated_iff]

example : unitReview.expected
    ⟨.established, .established, .established, .established, .established,
      .established, .established, .established⟩
    ⟨.established, .established, .negated, .negated, .established, .undetermined,
      .established, .established, .established, .established, .established⟩
    ⟨.established, .established, .established, .established, .established, .established⟩ =
    .established := by decide

end CnLaw.Semantics.Administrative.Degree.Supervision
