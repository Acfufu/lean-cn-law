import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国传染病防治法》第96至98条 执法文书与监督举报
2025-04-30 第二次修订，2025-09-01 施行。
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_397cd55d710842979494a429d02fa2be.html

按同一次履职、同一份文书、同一举报分别核实。机关身份及管辖由外部查明。
不同来源的证据相冲时，相关输入保留未定。缺项不直接推出行为无效或应受处分。
-/

namespace CnLaw.Semantics.InfectiousDisease.Oversight
open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel
open FactStatus

/-- 核对项目。人数下限的单位为本次执行职务的工作人员人数。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | minimumStaff (persons : Nat)
  | credentials | writtenRecord
  | officerSignature | partySignature | refusalNote
  | internalSystem | staffReview
  | correctionOrDirectHandling
  | lawfulPerformance | publicOversight
  | reportingRight | timelyInvestigation | timelyHandling
  | regulatedReward | confidentiality | rightsProtection
  deriving DecidableEq, Repr

@[legal_model] def attendance : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 96) "1"
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门工作人员依法执行职务时，应当不少于两人，并出示执法证件，填写执法文书。").literalModel
    "人数下限含两人，出示证件和填写文书还须同时满足。"
    "仅核县级以上两部门工作人员依法执行职务的本次记录。"
    [.minimumStaff 2, .credentials, .writtenRecord]

@[legal_model] def attendanceMap : EnumerationMapping attendance :=
  attendance.mapSingleExplicit
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门工作人员依法执行职务时，应当不少于两人，并出示执法证件，填写执法文书"
    [.minimumStaff 2, .credentials, .writtenRecord]

@[norm_projection] def attendanceProjection : EnumerationProjection attendance :=
  attendanceMap.statement .duty "县级以上人民政府卫生健康主管部门、疾病预防控制部门工作人员"
    (decode := attendanceMap.decodeWrapped "县级以上人民政府卫生健康主管部门、疾病预防控制部门工作人员" "")
    (prerequisites := ["依法执行职务时"])
    (quantityConstraint := some "不少于两人")

@[legal_model] def signing : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 96) "2"
    "执法文书经核对无误后，应当由执法人员和当事人签名。当事人拒绝签名的，执法人员应当注明情况。").literalModel
    "核对无误后双方应签名，拒签时另查执法人员是否注明。"
    "第二句以拒签为条件，独立查注明。注明不等于签名。"
    [.officerSignature, .partySignature, .refusalNote]

@[legal_model] def signingMap : EnumerationMapping signing :=
  signing.mapSingleExplicit
    "执法文书经核对无误后，应当由执法人员和当事人签名。当事人拒绝签名的，执法人员应当注明情况"
    [.officerSignature, .partySignature, .refusalNote]

@[norm_projection] def signingProjection : EnumerationProjection signing :=
  signingMap.statement .procedure "执法人员"
    (decode := signingMap.decodeExact
      "执法文书经核对无误后，应当由执法人员和当事人签名；当事人拒绝签名的，执法人员应当注明情况"
      "执法文书经核对无误后，应当由执法人员和当事人签名。当事人拒绝签名的，执法人员应当注明情况")
    (prerequisites := ["执法文书经核对无误"])
    (exceptions := ["当事人拒绝签名"])

@[legal_model] def internalControl : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 97) "1"
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门应当依法建立健全内部监督制度，对其工作人员依据法定职权和程序履行职责的情况进行监督。").literalModel
    "建制和实际监督工作人员依法履职缺一不可。"
    "限县级以上卫生健康主管部门和疾病预防控制部门内部监督。"
    [.internalSystem, .staffReview]

@[legal_model] def internalControlMap : EnumerationMapping internalControl :=
  internalControl.mapSingleExplicit
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门应当依法建立健全内部监督制度，对其工作人员依据法定职权和程序履行职责的情况进行监督"
    [.internalSystem, .staffReview]

@[norm_projection] def internalControlProjection : EnumerationProjection internalControl :=
  internalControlMap.statement .duty "县级以上人民政府卫生健康主管部门、疾病预防控制部门"
    (decode := internalControlMap.decodeWrapped "县级以上人民政府卫生健康主管部门、疾病预防控制部门应当" "")

@[legal_model] def intervention : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 97) "2"
    "上级人民政府卫生健康主管部门、疾病预防控制部门发现下级人民政府卫生健康主管部门、疾病预防控制部门不及时处理职责范围内的事项或者不履行职责的，应当责令纠正或者直接予以处理。").literalModel
    "上级发现任一法定情形须干预，责令纠正或直接处理均为法定路径。"
    "限上下级两类主管部门，迟延限职责范围内事项。"
    [.correctionOrDirectHandling]

@[legal_model] def interventionMap : EnumerationMapping intervention :=
  intervention.mapSingleExplicit
    "上级人民政府卫生健康主管部门、疾病预防控制部门发现下级人民政府卫生健康主管部门、疾病预防控制部门不及时处理职责范围内的事项或者不履行职责的，应当责令纠正或者直接予以处理"
    [.correctionOrDirectHandling]

@[norm_projection] def interventionProjection : EnumerationProjection intervention :=
  interventionMap.statement .duty "上级人民政府卫生健康主管部门、疾病预防控制部门"
    (decode := interventionMap.decodeWrapped "上级人民政府卫生健康主管部门、疾病预防控制部门发现下级人民政府卫生健康主管部门、疾病预防控制部门不及时处理职责范围内的事项或者不履行职责的，应当" "")
    (prerequisites := ["发现下级人民政府卫生健康主管部门、疾病预防控制部门不及时处理职责范围内的事项或者不履行职责"])

@[legal_model] def accountability : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 98) "1"
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门和其他有关部门应当依法履行职责，自觉接受社会监督。").literalModel
    "依法履职并自觉接受社会监督。"
    "包括县级以上两部门及其他有关部门。"
    [.lawfulPerformance, .publicOversight]

@[legal_model] def accountabilityMap : EnumerationMapping accountability :=
  accountability.mapSingleExplicit
    "县级以上人民政府卫生健康主管部门、疾病预防控制部门和其他有关部门应当依法履行职责，自觉接受社会监督"
    [.lawfulPerformance, .publicOversight]

@[norm_projection] def accountabilityProjection : EnumerationProjection accountability :=
  accountabilityMap.statement .duty "县级以上人民政府卫生健康主管部门、疾病预防控制部门和其他有关部门"
    (decode := accountabilityMap.decodeWrapped "县级以上人民政府卫生健康主管部门、疾病预防控制部门和其他有关部门应当" "")

@[legal_model] def reporting : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 98) "2"
    "任何单位和个人对违反本法规定的行为，有权向县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关举报。").literalModel
    "任何单位和个人均可就违反本法的行为向所列主体举报。"
    "仅判断法定事项及渠道，不要求举报人自行查证属实。"
    [.reportingRight]

@[legal_model] def reportingMap : EnumerationMapping reporting :=
  reporting.mapSingleExplicit
    "任何单位和个人对违反本法规定的行为，有权向县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关举报"
    [.reportingRight]

@[norm_projection] def reportingProjection : EnumerationProjection reporting :=
  reportingMap.statement .right "任何单位和个人"
    (decode := reportingMap.decodeExact
      "向县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关举报违反本法规定的行为"
      "任何单位和个人对违反本法规定的行为，有权向县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关举报")
    (prerequisites := ["对违反本法规定的行为"])

@[legal_model] def inquiry : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 98) "2"
    "接到举报的机关应当及时调查、处理。").literalModel
    "接报即须及时调查并及时处理。"
    "仅核接报机关，及时性由外部查明。"
    [.timelyInvestigation, .timelyHandling]

@[legal_model] def inquiryMap : EnumerationMapping inquiry :=
  inquiry.mapSingleExplicit
    "接到举报的机关应当及时调查、处理"
    [.timelyInvestigation, .timelyHandling]

@[norm_projection] def inquiryProjection : EnumerationProjection inquiry :=
  inquiryMap.statement .duty "接到举报的机关"
    (decode := inquiryMap.decodeWrapped "接到举报的机关应当" "")
    (prerequisites := ["接到举报"])

@[legal_model] def reward : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 98) "2"
    "对查证属实的举报，按照规定给予举报人奖励。").literalModel
    "查证属实才触发按规定奖励。"
    "不推定具体发奖机关、金额或给付期限。"
    [.regulatedReward]

@[legal_model] def rewardMap : EnumerationMapping reward :=
  reward.mapSingleExplicit
    "对查证属实的举报，按照规定给予举报人奖励"
    [.regulatedReward]

@[norm_projection] def rewardProjection : EnumerationProjection reward :=
  rewardMap.statement .duty "县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关"
    (decode := rewardMap.decodeWrapped "对查证属实的举报，" "")
    (prerequisites := ["举报查证属实"])

@[legal_model] def safeguards : LegalModel (List Requirement) :=
  (SourceText.inEdition ⟨"cn_04_015", "2025-04-30"⟩ (.ordinary 98) "2"
    "县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关应当对举报人的信息予以保密，保护举报人的合法权益。").literalModel
    "保密与保护合法权益须并行，不以举报属实为条件。"
    "限所列机关对举报人的保障。"
    [.confidentiality, .rightsProtection]

@[legal_model] def safeguardsMap : EnumerationMapping safeguards :=
  safeguards.mapSingleExplicit
    "县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关应当对举报人的信息予以保密，保护举报人的合法权益"
    [.confidentiality, .rightsProtection]

@[norm_projection] def safeguardsProjection : EnumerationProjection safeguards :=
  safeguardsMap.statement .duty "县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关"
    (decode := safeguardsMap.decodeWrapped "县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关应当" "")

/-- 一次执法。签名证据只计核对无误后的签名，拒签与单纯未见签名分开。 -/
@[legal_model] structure Visit where
  onDuty : FactStatus := .undetermined
  officers : Option Nat := none
  credentialsShown : FactStatus := .undetermined
  documentFilled : FactStatus := .undetermined
  checkedCorrect : FactStatus := .undetermined
  officersSigned : FactStatus := .undetermined
  partySigned : FactStatus := .undetermined
  refused : FactStatus := .undetermined
  noted : FactStatus := .undetermined

/-- 对同一部门的监督。发现事实均由上级认定，迟延必须涉及下级职责范围内事项。 -/
@[legal_model] structure OversightFacts where
  systemInPlace : FactStatus := .undetermined
  authorityReviewed : FactStatus := .undetermined
  procedureReviewed : FactStatus := .undetermined
  foundDelay : FactStatus := .undetermined
  foundNonperformance : FactStatus := .undetermined
  orderedCorrection : FactStatus := .undetermined
  handledDirectly : FactStatus := .undetermined
  performedLawfully : FactStatus := .undetermined
  acceptedScrutiny : FactStatus := .undetermined

/-- 同一举报。渠道指所列政府、两部门或有关机关。是否收到与是否查实独立核定。 -/
@[legal_model] structure Report where
  concernsActViolation : FactStatus := .undetermined
  listedChannel : FactStatus := .undetermined
  received : FactStatus := .undetermined
  investigatedInTime : FactStatus := .undetermined
  handledInTime : FactStatus := .undetermined
  verifiedTrue : FactStatus := .undetermined
  rewardedAsPrescribed : FactStatus := .undetermined
  keptConfidential : FactStatus := .undetermined
  rightsProtected : FactStatus := .undetermined

/-- 权利适用性、不适用、触发待查、已经触发并附履行状态。 -/
@[legal_model, legal_non_action] inductive Review where
  | right (available : FactStatus) | outside | pending | due (performance : FactStatus)
  deriving DecidableEq, Repr

attribute [legal_auxiliary "输出中承载举报权判断的标记，权利本身由 reportingRight 映射"]
  Review.right
attribute [legal_auxiliary "触发被否定或查询值超出本版范围的输出状态"] Review.outside
attribute [legal_auxiliary "触发事实未核的输出状态"] Review.pending
attribute [legal_auxiliary "触发已明时封装三值履行记录的输出状态"] Review.due

@[legal_auxiliary "区分条件未决与条件成立后履行未决"]
private def assess (trigger performance : FactStatus) : Review :=
  match trigger with
  | .established => .due performance
  | .negated => .outside
  | .undetermined => .pending

@[legal_auxiliary "用触发事实的肯定和否定刻画三种核对结果，供逐条证明复用"]
private theorem assess_status (t p : FactStatus) :
    assess t p = (if t = negated then .outside else if t = established then .due p else .pending) := by
  cases t <;> rfl

@[legal_auxiliary "只有前提成立且履行被否定才计入缺项"]
private theorem missing (t p : FactStatus) :
    assess t p = .due .negated ↔ t = .established ∧ p = .negated := by
  cases t <;> simp [assess]

/-- 举报权只审事项和渠道，既不是举报义务，也不要求先有机关的核查结论。 -/
@[legal_model] def channel : LegalModel (Report → FactStatus) :=
  ⟨{ reporting.reading with
     externalFacts := ["举报所涉行为是否属于本法调整的违法事项，拟向的机关是否属于本款所列渠道。"] },
   fun r => r.concernsActViolation.and r.listedChannel⟩

/-- 同案可涉及不同机关。逐项判断限定在各条指定主体，不能据本表反推主体资格。
双方签名逐人核对是否齐备。拒签另列注明义务，拒签本身不归责于执法人员。 -/
@[legal_model] def review : LegalModel (Visit → OversightFacts → Report → Requirement → Review) :=
  ⟨{ attendance.reading with
     conclusion := "逐项核对执法、内部监督与举报处理。各自触发，不从程序缺项推定上级已有发现。"
     scopeNote := "依各款分别限定主体。第97条第1款与第98条第1款并查时限于两款共同覆盖的部门。"
     supporting := [
       .related signing.reading.source "核对后签名与拒签注明分别核实。",
       .related internalControl.reading.source "建制和实际监督。",
       .related intervention.reading.source "上级发现与干预选择。",
       .related accountability.reading.source "履职并接受监督。",
       .related reporting.reading.source "举报事项及渠道另查。",
       .related inquiry.reading.source "接报机关的两项及时义务。",
       .related reward.reading.source "属实举报的奖励。",
       .related safeguards.reading.source "所列机关的保密和保护义务。"]
     externalFacts := ["各主体适格与职责范围、履职记录、上级发现、举报处理、及时性和奖励规定。"] },
   fun v s r =>
    let staff := v.onDuty
    fun
    | .minimumStaff n => if Requirement.minimumStaff n ∉ attendance.expected then .outside else assess staff (match v.officers with
        | some count => ofBool (decide (n ≤ count))
        | none => .undetermined)
    | .credentials => assess staff v.credentialsShown
    | .writtenRecord => assess staff v.documentFilled
    | .officerSignature => assess (staff.and v.checkedCorrect) v.officersSigned
    | .partySignature => assess (staff.and v.checkedCorrect) v.partySigned
    | .refusalNote => assess (staff.and v.refused) v.noted
    | .internalSystem => .due s.systemInPlace
    | .staffReview => .due (s.authorityReviewed.and s.procedureReviewed)
    | .correctionOrDirectHandling =>
        assess (s.foundDelay.or s.foundNonperformance) (s.orderedCorrection.or s.handledDirectly)
    | .lawfulPerformance => .due s.performedLawfully
    | .publicOversight => .due s.acceptedScrutiny
    | .reportingRight => .right (channel.expected r)
    | .timelyInvestigation => assess r.received r.investigatedInTime
    | .timelyHandling => assess r.received r.handledInTime
    | .regulatedReward => assess r.verifiedTrue r.rewardedAsPrescribed
    | .confidentiality => .due r.keptConfidential
    | .rightsProtection => .due r.rightsProtected⟩

/-- 只列触发已明且履行事实被否定的项目。签名不齐仅为记录状态。空表不能证明全面合规。 -/
@[legal_model] def gaps : LegalModel (Visit → OversightFacts → Report → List Requirement) :=
  ⟨{ review.reading with conclusion := "从原文各项中筛出已知缺项，举报权不列为义务。" },
   fun v s r =>
     (attendance.expected ++ signing.expected ++ internalControl.expected ++ intervention.expected ++
      accountability.expected ++ inquiry.expected ++ reward.expected ++ safeguards.expected).filter
      (fun q => decide (review.expected v s r q = .due .negated))⟩

private theorem gap_iff (v : Visit) (s : OversightFacts) (r : Report) (q : Requirement)
    (h : q ∈ attendance.expected ++ signing.expected ++ internalControl.expected ++
      intervention.expected ++ accountability.expected ++ inquiry.expected ++ reward.expected ++
      safeguards.expected) :
    q ∈ gaps.expected v s r ↔ review.expected v s r q = .due .negated := by
  simp only [gaps, List.mem_filter, h, true_and, decide_eq_true_iff]

/-- 第96条第1款。执法人数、证件和文书三项各自独立，恰好两人不缺员。 -/
theorem visit_gaps (v : Visit) (s : OversightFacts) (r : Report) (n : Nat)
    (h : v.officers = some n) :
    (.minimumStaff 2 ∈ gaps.expected v s r ↔ v.onDuty = established ∧ n < 2) ∧
    (.credentials ∈ gaps.expected v s r ↔ v.onDuty = established ∧ v.credentialsShown = negated) ∧
    (.writtenRecord ∈ gaps.expected v s r ↔ v.onDuty = established ∧ v.documentFilled = negated) := by
  rw [gap_iff v s r (.minimumStaff 2) (by decide), gap_iff v s r .credentials (by decide),
      gap_iff v s r .writtenRecord (by decide)]
  have hm : Requirement.minimumStaff 2 ∈ attendance.expected := by decide
  simp [review, hm, h, missing, ofBool_eq_negated_iff]

theorem signature_gaps (v : Visit) (s : OversightFacts) (r : Report) :
    (.officerSignature ∈ gaps.expected v s r ↔
      (v.onDuty = established ∧ v.checkedCorrect = established) ∧ v.officersSigned = negated) ∧
    (.partySignature ∈ gaps.expected v s r ↔
      (v.onDuty = established ∧ v.checkedCorrect = established) ∧ v.partySigned = negated) ∧
    (.refusalNote ∈ gaps.expected v s r ↔
      (v.onDuty = established ∧ v.refused = established) ∧ v.noted = negated) := by
  rw [gap_iff v s r .officerSignature (by decide), gap_iff v s r .partySignature (by decide),
      gap_iff v s r .refusalNote (by decide)]
  simp [review, missing, and_eq_established_iff]

theorem internal_gaps (v : Visit) (s : OversightFacts) (r : Report) :
    (.internalSystem ∈ gaps.expected v s r ↔ s.systemInPlace = negated) ∧
    (.staffReview ∈ gaps.expected v s r ↔
      s.authorityReviewed = negated ∨ s.procedureReviewed = negated) := by
  rw [gap_iff v s r .internalSystem (by decide), gap_iff v s r .staffReview (by decide)]
  simp [review, and_eq_negated_iff]

theorem intervention_gap (v : Visit) (s : OversightFacts) (r : Report) :
    .correctionOrDirectHandling ∈ gaps.expected v s r ↔
      (s.foundDelay = established ∨ s.foundNonperformance = established) ∧
      (s.orderedCorrection = negated ∧ s.handledDirectly = negated) := by
  rw [gap_iff v s r .correctionOrDirectHandling (by decide)]
  simp [review, missing, or_eq_established_iff, or_eq_negated_iff]

theorem scrutiny_gaps (v : Visit) (s : OversightFacts) (r : Report) :
    (.lawfulPerformance ∈ gaps.expected v s r ↔ s.performedLawfully = negated) ∧
    (.publicOversight ∈ gaps.expected v s r ↔ s.acceptedScrutiny = negated) := by
  rw [gap_iff v s r .lawfulPerformance (by decide), gap_iff v s r .publicOversight (by decide)]
  simp [review]

theorem report_right (v : Visit) (s : OversightFacts) (r : Report) :
    review.expected v s r .reportingRight = .right established ↔
      r.concernsActViolation = established ∧ r.listedChannel = established := by
  simp [review, channel, and_eq_established_iff]

theorem receipt_and_reward (v : Visit) (s : OversightFacts) (r : Report) :
    (.timelyInvestigation ∈ gaps.expected v s r ↔
      r.received = established ∧ r.investigatedInTime = negated) ∧
    (.timelyHandling ∈ gaps.expected v s r ↔
      r.received = established ∧ r.handledInTime = negated) ∧
    (.regulatedReward ∈ gaps.expected v s r ↔
      r.verifiedTrue = established ∧ r.rewardedAsPrescribed = negated) := by
  rw [gap_iff v s r .timelyInvestigation (by decide), gap_iff v s r .timelyHandling (by decide),
      gap_iff v s r .regulatedReward (by decide)]
  simp [review, missing]

theorem safeguard_gaps (v : Visit) (s : OversightFacts) (r : Report) :
    (.confidentiality ∈ gaps.expected v s r ↔ r.keptConfidential = negated) ∧
    (.rightsProtection ∈ gaps.expected v s r ↔ r.rightsProtected = negated) := by
  rw [gap_iff v s r .confidentiality (by decide), gap_iff v s r .rightsProtection (by decide)]
  simp [review]

/-- 仅改变查证结论时，其余缺项原样保留，包括拒签注明、上级干预和保密。 -/
theorem verification_locality (v : Visit) (s : OversightFacts) (r : Report)
    (result : FactStatus) (q : Requirement) (hne : q ≠ .regulatedReward) :
    q ∈ gaps.expected v s { r with verifiedTrue := result } ↔ q ∈ gaps.expected v s r := by
  simp only [gaps, List.mem_filter, decide_eq_true_iff]
  cases q <;> first | rfl | exact (hne rfl).elim

/-- 未核实人数时不作缺员认定。人数确定时可直接查两人下限是否满足。 -/
theorem staff_status (v : Visit) (s : OversightFacts) (r : Report) (h : v.onDuty = established) :
    review.expected v s r (.minimumStaff 2) =
      .due (match v.officers with
        | none => undetermined
        | some n => if n < 2 then negated else established) := by
  have hm : Requirement.minimumStaff 2 ∈ attendance.expected := by decide
  cases hcount : v.officers with
  | none => simp [review, h, hm, hcount, assess]
  | some n =>
    by_cases hn : n < 2
    · simp [review, h, hm, hcount, assess, hn, Nat.not_le.mpr hn, ofBool]
    · simp [review, h, hm, hcount, assess, hn, Nat.le_of_not_lt hn, ofBool]

/-- 即使收到举报，上级发现事实未定时仍须保留待查。任一处理路径已落实就足够。 -/
theorem superior_choice (v : Visit) (s : OversightFacts) (r : Report) :
    (review.expected v s r .correctionOrDirectHandling = .due established ↔
      (s.foundDelay = established ∨ s.foundNonperformance = established) ∧
      (s.orderedCorrection = established ∨ s.handledDirectly = established)) ∧
    (review.expected v s r .correctionOrDirectHandling = .pending ↔
      (s.foundDelay = undetermined ∧ s.foundNonperformance ≠ established) ∨
      (s.foundDelay ≠ established ∧ s.foundNonperformance = undetermined)) := by
  have pos (t p : FactStatus) : assess t p = .due established ↔
      t = established ∧ p = established := by cases t <;> simp [assess]
  have unk (t p : FactStatus) : assess t p = .pending ↔
      t = undetermined := by cases t <;> simp [assess]
  simp [review, pos, unk, or_eq_established_iff, or_eq_undetermined_iff]

/-- 第96条。分别核对执行职务、核对无误和拒签。条件不成立与待核分列。 -/
theorem visit_review (v : Visit) (s : OversightFacts) (r : Report) :
    let check := fun (t p : FactStatus) =>
      if t = negated then Review.outside else if t = established then .due p else .pending
    let result := review.expected v s r
    result (.minimumStaff 2) = check v.onDuty (match v.officers with
      | none => undetermined
      | some n => ofBool (decide (2 ≤ n))) ∧
    result .credentials = check v.onDuty v.credentialsShown ∧
    result .writtenRecord = check v.onDuty v.documentFilled ∧
    result .officerSignature = check (v.onDuty.and v.checkedCorrect) v.officersSigned ∧
    result .partySignature = check (v.onDuty.and v.checkedCorrect) v.partySigned ∧
    result .refusalNote = check (v.onDuty.and v.refused) v.noted := by
  have hm : Requirement.minimumStaff 2 ∈ attendance.expected := by decide
  cases h : v.officers <;> simp [review, hm, h, assess_status]

/-- 第97条。上级发现待查、未发现和已发现但处理待查分别输出。 -/
theorem oversight_review (v : Visit) (s : OversightFacts) (r : Report) :
    let result := review.expected v s r
    let found := s.foundDelay.or s.foundNonperformance
    result .internalSystem = .due s.systemInPlace ∧
    result .staffReview = .due (s.authorityReviewed.and s.procedureReviewed) ∧
    result .correctionOrDirectHandling =
      (if found = negated then .outside else if found = established then
        .due (s.orderedCorrection.or s.handledDirectly) else .pending) := by
  simp [review, assess_status]

/-- 第98条。举报权、接报、查实各有独立依据。保密和权益保护分别保留履行证据。 -/
theorem report_review (v : Visit) (s : OversightFacts) (r : Report) :
    let check := fun (t p : FactStatus) =>
      if t = negated then Review.outside else if t = established then .due p else .pending
    let result := review.expected v s r
    result .lawfulPerformance = .due s.performedLawfully ∧
    result .publicOversight = .due s.acceptedScrutiny ∧
    result .reportingRight = .right (r.concernsActViolation.and r.listedChannel) ∧
    result .timelyInvestigation = check r.received r.investigatedInTime ∧
    result .timelyHandling = check r.received r.handledInTime ∧
    result .regulatedReward = check r.verifiedTrue r.rewardedAsPrescribed ∧
    result .confidentiality = .due r.keptConfidential ∧
    result .rightsProtection = .due r.rightsProtected := by
  simp [review, channel, assess_status]

-- 核对无误尚待查，拒签已证实。仅注明义务已明确触发。
example : let v : Visit := { onDuty := established, refused := established, noted := negated }
          review.expected v {} {} .officerSignature = .pending ∧
          gaps.expected v {} {} = [.refusalNote] := by decide

-- 渠道待查，但已接报。查证不属实与尚未查实对奖励触发的影响不同。
example : let r : Report := { concernsActViolation := established, received := established,
                              handledInTime := negated, verifiedTrue := negated }
          review.expected {} {} r .reportingRight = .right undetermined ∧
          review.expected {} {} r .regulatedReward = .outside ∧
          review.expected {} {} { r with verifiedTrue := undetermined } .regulatedReward = .pending ∧
          gaps.expected {} {} r = [.timelyHandling] := by decide

-- 双语映射中的同案记录。未注明拒签和未及时处理分别列出，不以查实为前提。
example : gaps.expected
    { onDuty := established, officers := some 2, credentialsShown := established,
      documentFilled := established, checkedCorrect := established, officersSigned := established,
      partySigned := negated, refused := established, noted := negated }
    { orderedCorrection := negated, handledDirectly := negated }
    { received := established, investigatedInTime := established, handledInTime := negated,
      rewardedAsPrescribed := negated } = [.partySignature, .refusalNote, .timelyHandling] := by decide

-- 一人到场，出示证件并填表，双方签名齐全仍然缺员。
example : gaps.expected
    { onDuty := established, officers := some 1, credentialsShown := established,
      documentFilled := established, checkedCorrect := established, officersSigned := established,
      partySigned := established, refused := negated } {} {} = [.minimumStaff 2] := by decide

-- 两人且已注明拒签，仍缺证件出示和执法人员签名。当事人缺签单列。
example : gaps.expected
    { onDuty := established, officers := some 2, credentialsShown := negated,
      checkedCorrect := established, officersSigned := negated, partySigned := negated,
      refused := established, noted := established } {} {} =
    [.credentials, .officerSignature, .partySignature] := by decide

-- 恰好两人时人数条件满足，实际是否填表未知。两种状态不能合并。
example : let v : Visit := { onDuty := established, officers := some 2 }
          review.expected v {} {} (.minimumStaff 2) = .due established ∧
          review.expected v {} {} .writtenRecord = .due undetermined := by decide

-- 当事人签名缺失，是否拒签待查，不能据此认定漏记拒签。
example : review.expected { onDuty := established, partySigned := negated, noted := negated }
    {} {} .refusalNote = .pending := by decide

-- 拒签未记。已有制度却未监督程序，上级发现迟延并直接处理。接报后调查及时但处理迟延，
-- 查证未决，未奖不计缺项，泄露身份仍单列。
example : gaps.expected
    { onDuty := established, checkedCorrect := established, refused := established, noted := negated }
    { systemInPlace := established, procedureReviewed := negated, foundDelay := established,
      orderedCorrection := negated, handledDirectly := established }
    { received := established, investigatedInTime := established, handledInTime := negated,
      rewardedAsPrescribed := negated, keptConfidential := negated } =
    [.refusalNote, .staffReview, .timelyHandling, .confidentiality] := by decide

-- 上级已发现不履职，两种途径都没走。举报已查实且未奖，保密不能替代权益保护。
example : gaps.expected {}
    { foundNonperformance := established, orderedCorrection := negated, handledDirectly := negated }
    { verifiedTrue := established, rewardedAsPrescribed := negated, keptConfidential := established,
      rightsProtected := negated } =
    [.correctionOrDirectHandling, .regulatedReward, .rightsProtection] := by decide

example : review.expected {}
    { foundDelay := established, orderedCorrection := established, handledDirectly := negated }
    {} .correctionOrDirectHandling = .due established := by decide

example : review.expected {} {} { concernsActViolation := established, listedChannel := negated }
    .reportingRight = .right negated := by decide

example : review.expected {} {} { received := established, rewardedAsPrescribed := negated }
    .regulatedReward = .pending := by decide

example : review.expected {} {} { received := established, verifiedTrue := negated }
    .timelyInvestigation = .due undetermined := by decide

-- 按九条实际事项核对解码，含第96条标点变换和第98条举报对象的语序变换。
example : attendanceProjection.decode
    "依法执行职务时，应当不少于两人，并出示执法证件，填写执法文书" =
    some attendance.expected := by decide +kernel

example : signingProjection.decode
    "执法文书经核对无误后，应当由执法人员和当事人签名；当事人拒绝签名的，执法人员应当注明情况" =
    some signing.expected := by decide +kernel

example : internalControlProjection.decode
    "依法建立健全内部监督制度，对其工作人员依据法定职权和程序履行职责的情况进行监督" =
    some internalControl.expected := by decide +kernel

example : interventionProjection.decode
    "责令纠正或者直接予以处理" =
    some intervention.expected := by decide +kernel

example : accountabilityProjection.decode
    "依法履行职责，自觉接受社会监督" =
    some accountability.expected := by decide +kernel

example : reportingProjection.decode
    "向县级以上人民政府及其卫生健康主管部门、疾病预防控制部门和有关机关举报违反本法规定的行为" =
    some reporting.expected := by decide +kernel

example : inquiryProjection.decode
    "及时调查、处理" =
    some inquiry.expected := by decide +kernel

example : rewardProjection.decode
    "按照规定给予举报人奖励" =
    some reward.expected := by decide +kernel

example : safeguardsProjection.decode
    "对举报人的信息予以保密，保护举报人的合法权益" =
    some safeguards.expected := by decide +kernel

example : attendanceProjection.decode
    "依法执行职务时，应当多于两人，并出示执法证件，填写执法文书" = none := by decide +kernel

example : interventionProjection.decode "责令纠正并直接予以处理" = none := by decide +kernel

end CnLaw.Semantics.InfectiousDisease.Oversight
