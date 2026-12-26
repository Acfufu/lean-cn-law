import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 突发公共卫生事件应对法第42、43条（2025-09-12 通过，2025-11-01 施行）
先依第2条核定适用本法。逐项检查同一救治过程，证据冲突或缺失记未定。
义务已发生时才评价履行。用药仅判断本款授权，不推定其他法律下的结论。
-/
namespace CnLaw.Semantics.PublicHealthEmergency.Treatment
open CnLaw CnLaw.Organization

@[legal_model, legal_non_action] inductive DutyReview where
  | outside
  | pending
  | due (performance : FactStatus)
  deriving DecidableEq

attribute [legal_auxiliary "第42条义务未触发的核查结果，非法条列举项"] DutyReview.outside
attribute [legal_auxiliary "触发事实未定的证据状态，非法条列举项"] DutyReview.pending
attribute [legal_auxiliary "触发后承载履行三态的核查结果，非法条列举项"] DutyReview.due

@[legal_model] def review (trigger performance : FactStatus) : DutyReview :=
  match trigger with
  | .negated => .outside
  | .undetermined => .pending
  | .established => .due performance

theorem review_cases (t p : FactStatus) :
    review t p = (if t = .negated then .outside else
      if t = .established then .due p else .pending) := by cases t <;> rfl

@[legal_model] structure Care where
  medicalInstitution : FactStatus
  treating : FactStatus
  optimized : FactStatus
  diagnosticCapacityImproved : FactStatus
  treatmentCapacityImproved : FactStatus
  attentionToChineseMedicine : FactStatus
  attentionToWesternMedicine : FactStatus
  improvingEffectiveness : FactStatus

@[legal_model] structure Transport where
  localGovernmentAtLeastCounty : FactStatus
  coordinatedRapidSystem : FactStatus
  neededForResponse : FactStatus
  started : FactStatus
  arrivedTimely : FactStatus
  capableReceivingHospital : FactStatus
  necessaryProtection : FactStatus

@[legal_model, legal_non_action] inductive TransportQuestion where
  | system
  | individual
  deriving DecidableEq

/-- 范围和期限按各自方案或决定分别认定。两个时点使用同一时间轴的精确顺序号。 -/
@[legal_model] structure Medication where
  physician : FactStatus
  urgentTreatmentNeed : FactStatus
  followsNationalProtocol : FactStatus
  usageUnspecified : FactStatus
  protocolScope : FactStatus
  protocolPeriod : FactStatus
  exceptionallyMajor : FactStatus
  treatmentNeed : FactStatus
  healthAuthorityProposal : FactStatus
  drugAuthorityReviewOfProposal : FactStatus
  consentAfterReview : FactStatus
  consentInstant : Option Nat
  useInstant : Option Nat
  emergencyScope : FactStatus
  emergencyPeriod : FactStatus

@[legal_model] def priorConsent : Option Nat → Option Nat → FactStatus
  | some a, some u => if a < u then .established else .negated
  | _, _ => .undetermined

theorem consent_order (a u : Option Nat) :
    (priorConsent a u = .established ↔ ∃ i j, a = some i ∧ u = some j ∧ i < j) ∧
    (priorConsent a u = .negated ↔ ∃ i j, a = some i ∧ u = some j ∧ j ≤ i) := by
  cases a <;> cases u <;> simp [priorConsent, Nat.not_lt]

/-- 第42条第1款。医疗机构的救治、方案优化和两种能力提升均须核查。 -/
@[legal_model] def care : LegalModel (Care → DutyReview) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 42 "1"
       "医疗机构应当开展突发公共卫生事件医疗救治，优化诊疗方案，提高诊断和救治能力。"
     methods := [.literal]
     conclusion := "医疗机构的救治、方案优化和两种能力提升均须核查。"
     scopeNote := "仅核对第42条第1款本句。"
     externalFacts := ["核实机构资格和各项实际履行。"] },
   fun c => review c.medicalInstitution (FactStatus.all
     [c.treating, c.optimized, c.diagnosticCapacityImproved, c.treatmentCapacityImproved])⟩

/-- 第42条第1款。救治中应关注中西医各自优势并提高救治效果。 -/
@[legal_model] def combined : LegalModel (Care → DutyReview) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 42 "1"
       "在医疗救治中，应当注重发挥中西医各自优势，提高救治效果。"
     methods := [.literal]
     conclusion := "救治中应关注中西医各自优势并提高救治效果。"
     scopeNote := "仅核对第42条第1款本句。"
     externalFacts := ["核实救治活动及改进工作，不以患者治愈为条件。"] },
   fun c => review (c.medicalInstitution.and c.treating)
     (FactStatus.all [c.attentionToChineseMedicine, c.attentionToWesternMedicine,
       c.improvingEffectiveness])⟩

/-- 第42条第2款。建制义务不以个案需要为条件，个案须及时转至有能力的医疗机构。 -/
@[legal_model] def transport : LegalModel (Transport → TransportQuestion → DutyReview) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 42 "2"
       "县级以上地方人民政府应当建立衔接顺畅的患者快速转运机制，根据突发公共卫生事件应急处置需要，及时将患者转至具备相应救治能力的医疗机构。"
     methods := [.literal]
     conclusion := "建制义务不以个案需要为条件，个案须及时转至有能力的医疗机构。"
     scopeNote := "仅核对第42条第2款本句。"
     externalFacts := ["核实地方政府层级、机制、需要、转运和接收能力，及时性依个案认定。"] },
   fun t q => match q with
   | .system => review t.localGovernmentAtLeastCounty t.coordinatedRapidSystem
   | .individual => review (t.localGovernmentAtLeastCounty.and t.neededForResponse)
       (FactStatus.all [t.started, t.arrivedTimely, t.capableReceivingHospital])⟩

@[legal_model] def transportQuestions : LegalModel (List TransportQuestion) :=
  transport.reading.source.literalModel
    "分别核查快速转运机制和按需及时转运。" "第42条第2款第一句的两项核查对象。"
    [.system, .individual]

@[legal_model] def transportQuestionMap : LegalModel.EnumerationMapping transportQuestions :=
  transportQuestions.mapEntries
    [("建立衔接顺畅的患者快速转运机制", [.system]),
     ("根据突发公共卫生事件应急处置需要，及时将患者转至具备相应救治能力的医疗机构", [.individual])]

/-- 第42条第2款。实际开展转运即应在途中采取必要防护。 -/
@[legal_model] def protection : LegalModel (Transport → DutyReview) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 42 "2"
       "在患者转运过程中，应当采取必要的防护措施。"
     methods := [.literal]
     conclusion := "实际开展转运即应在途中采取必要防护。"
     scopeNote := "仅核对第42条第2款本句。"
     externalFacts := ["就该次转运实施过程核实防护，不以到达为前提。"] },
   fun t => review t.started t.necessaryProtection⟩

/-- 第43条第1款。医师因紧急需要按国家统一方案在限定范围和期限内可采用说明书未明确的用法。 -/
@[legal_model] def offLabel : LegalModel (Medication → FactStatus) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 43 "1"
       "因突发公共卫生事件医疗救治紧急需要，医师可以按照国家统一制定的诊疗方案，在一定范围和期限内采用药品说明书中未明确的药品用法进行救治。"
     methods := [.literal]
     conclusion := "医师因紧急需要按国家统一方案在限定范围和期限内可采用说明书未明确的用法。"
     scopeNote := "仅核对第43条第1款本句。"
     externalFacts := ["核实医师资格、紧急需要、说明书、国家方案及其适用界限。"] },
   fun m => FactStatus.all [m.physician, m.urgentTreatmentNeed, m.followsNationalProtocol,
     m.usageUnspecified, m.protocolScope, m.protocolPeriod]⟩

/-- 第43条第2款。特别重大事件中须有基于救治需要的建议，组织论证同意后方可在范围和期限内紧急使用。 -/
@[legal_model] def emergency : LegalModel (Medication → FactStatus) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_04_081", "2025-09-12"⟩ 43 "2"
       "发生特别重大突发公共卫生事件时，国务院卫生健康主管部门根据突发公共卫生事件医疗救治需要提出紧急使用药物的建议，经国务院药品监督管理部门组织论证同意后可以在一定范围和期限内紧急使用。"
     methods := [.literal]
     conclusion := "特别重大事件中须有基于救治需要的建议，组织论证同意后方可在范围和期限内紧急使用。"
     scopeNote := "仅核对第43条第2款本句。"
     externalFacts := ["核实事件等级、需要、国务院两部门就同一药物的建议和论证同意、先后及使用界限。"] },
   fun m => FactStatus.all [m.exceptionallyMajor, m.treatmentNeed, m.healthAuthorityProposal,
     m.drugAuthorityReviewOfProposal, m.consentAfterReview,
     priorConsent m.consentInstant m.useInstant, m.emergencyScope, m.emergencyPeriod]⟩

theorem care_status (c : Care) :
    care.expected c = review c.medicalInstitution
      (c.treating.and (c.optimized.and
        (c.diagnosticCapacityImproved.and c.treatmentCapacityImproved))) := by
  simp [care, FactStatus.all, FactStatus.and_established]

theorem combined_status (c : Care) :
    combined.expected c = review (c.medicalInstitution.and c.treating)
      (c.attentionToChineseMedicine.and
        (c.attentionToWesternMedicine.and c.improvingEffectiveness)) := by
  simp [combined, FactStatus.all, FactStatus.and_established]

theorem transport_status (t : Transport) :
    transport.expected t .system = review t.localGovernmentAtLeastCounty t.coordinatedRapidSystem ∧
    transport.expected t .individual =
      review (t.localGovernmentAtLeastCounty.and t.neededForResponse)
        (t.started.and (t.arrivedTimely.and t.capableReceivingHospital)) ∧
    protection.expected t = review t.started t.necessaryProtection := by
  simp [transport, protection, FactStatus.all, FactStatus.and_established]

/-- 转运需要待核不影响建制和已经开始的转运中的防护。 -/
theorem underway (system timely capable safe : FactStatus) :
    let t : Transport := ⟨.established, system, .undetermined, .established, timely, capable, safe⟩
    transport.expected t .system = .due system ∧
    transport.expected t .individual = .pending ∧ protection.expected t = .due safe := by
  exact ⟨rfl, rfl, rfl⟩

theorem offLabel_status (m : Medication) :
    (offLabel.expected m = .established ↔
      m.physician = .established ∧ m.urgentTreatmentNeed = .established ∧
      m.followsNationalProtocol = .established ∧ m.usageUnspecified = .established ∧
      m.protocolScope = .established ∧ m.protocolPeriod = .established) ∧
    (offLabel.expected m = .negated ↔
      m.physician = .negated ∨ m.urgentTreatmentNeed = .negated ∨
      m.followsNationalProtocol = .negated ∨ m.usageUnspecified = .negated ∨
      m.protocolScope = .negated ∨ m.protocolPeriod = .negated) := by
  simp [offLabel, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.and_eq_established_iff]

theorem emergency_status (m : Medication) :
    (emergency.expected m = .established ↔
      m.exceptionallyMajor = .established ∧ m.treatmentNeed = .established ∧
      m.healthAuthorityProposal = .established ∧ m.drugAuthorityReviewOfProposal = .established ∧
      m.consentAfterReview = .established ∧
      (∃ i j, m.consentInstant = some i ∧ m.useInstant = some j ∧ i < j) ∧
      m.emergencyScope = .established ∧ m.emergencyPeriod = .established) ∧
    (emergency.expected m = .negated ↔
      m.exceptionallyMajor = .negated ∨ m.treatmentNeed = .negated ∨
      m.healthAuthorityProposal = .negated ∨ m.drugAuthorityReviewOfProposal = .negated ∨
      m.consentAfterReview = .negated ∨
      (∃ i j, m.consentInstant = some i ∧ m.useInstant = some j ∧ j ≤ i) ∨
      m.emergencyScope = .negated ∨ m.emergencyPeriod = .negated) := by
  simp [emergency, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.and_eq_established_iff,
    (consent_order m.consentInstant m.useInstant).1,
    (consent_order m.consentInstant m.useInstant).2]

/-- 即使按需及时转至有相应救治能力的医疗机构且途中防护到位，两款用药仍可分别成立、否定或待核。 -/
theorem transfer_does_not_decide_medication (first second : FactStatus) :
    ∃ (t : Transport) (m : Medication),
      transport.expected t .individual = .due .established ∧
      protection.expected t = .due .established ∧
      offLabel.expected m = first ∧ emergency.expected m = second := by
  refine ⟨⟨.established, .established, .established, .established, .established,
      .established, .established⟩,
    ⟨.established, .established, .established, .established, .established, first,
      .established, .established, .established, .established, .established,
      some 0, some 1, second, .established⟩, rfl, rfl, ?_, ?_⟩
  · cases first <;> rfl
  · cases second <;> rfl

example :
    let c : Care := ⟨.established, .established, .negated, .established, .established,
      .established, .established, .established⟩
    care.expected c = .due .negated ∧ combined.expected c = .due .established ∧
    combined.expected { c with treating := .negated } = .outside := by decide

example :
    let t : Transport := ⟨.established, .established, .established, .established,
      .established, .negated, .established⟩
    transport.expected t .individual = .due .negated ∧
    protection.expected t = .due .established ∧
    transport.expected { t with neededForResponse := .negated } .individual = .outside ∧
    protection.expected { t with started := .negated } = .outside := by decide

-- 尚在途中，及时到达待核；防护已履行，不能补足用药程序。
example :
    let t : Transport := ⟨.established, .established, .established, .established,
      .undetermined, .established, .established⟩
    let m : Medication := ⟨.established, .established, .established, .established,
      .established, .undetermined, .established, .established, .established, .negated,
      .negated, none, some 6, .established, .established⟩
    transport.expected t .individual = .due .undetermined ∧
    protection.expected t = .due .established ∧
    offLabel.expected m = .undetermined ∧ emergency.expected m = .negated ∧
    offLabel.expected { m with protocolPeriod := .established } = .established := by decide

example :
    let m : Medication := ⟨.established, .established, .established, .established,
      .established, .established, .established, .established, .established, .established,
      .established, some 5, some 6, .established, .established⟩
    emergency.expected m = .established ∧
    emergency.expected { m with useInstant := some 5 } = .negated ∧
    emergency.expected { m with useInstant := some 4 } = .negated ∧
    emergency.expected { m with consentInstant := none } = .undetermined ∧
    emergency.expected { m with consentInstant := none, exceptionallyMajor := .negated } = .negated ∧
    emergency.expected { m with drugAuthorityReviewOfProposal := .undetermined, consentAfterReview := .undetermined } = .undetermined ∧
    offLabel.expected { m with exceptionallyMajor := .negated } = .established ∧
    offLabel.expected { m with followsNationalProtocol := .negated } = .negated := by decide

@[legal_model, legal_non_action] inductive TreatmentClause where
  | care | combined | transport | protection | offLabel | emergency
  deriving DecidableEq

/-- 只对逐句核过的错误改写判定没有匹配的完整规范。其他未知表述仍由精确解码器返回未定。 -/
@[legal_auxiliary "区别投影的已知反例与未审阅文本"]
private def decodeStatement (wrong : String) (exactDecode : String → Option (List TreatmentClause))
    (text : String) : Option (List TreatmentClause) :=
  if text == wrong then some [] else exactDecode text

@[legal_model] def careText : LegalModel (List TreatmentClause) :=
  care.reading.source.literalModel
    "医疗机构的救治、方案优化和两种能力提升均须核查。" "第42条第1款本句。" [.care]

@[legal_model] def careMap : LegalModel.EnumerationMapping careText :=
  careText.mapSingleExplicit
    "医疗机构应当开展突发公共卫生事件医疗救治，优化诊疗方案，提高诊断和救治能力" [.care]

@[norm_projection] def careProjection : LegalModel.EnumerationProjection careText :=
  careMap.statement .duty "医疗机构"
    (decode := decodeStatement "仅优化诊疗方案" (careMap.decodeExact
      "开展突发公共卫生事件医疗救治，优化诊疗方案，提高诊断和救治能力"
      "医疗机构应当开展突发公共卫生事件医疗救治，优化诊疗方案，提高诊断和救治能力"))
    (wrongActors := ["医师"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["仅优化诊疗方案"])

@[legal_model] def combinedText : LegalModel (List TreatmentClause) :=
  combined.reading.source.literalModel
    "救治中应关注中西医各自优势并提高救治效果。" "第42条第1款本句。" [.combined]

@[legal_model] def combinedMap : LegalModel.EnumerationMapping combinedText :=
  combinedText.mapSingleExplicit
    "在医疗救治中，应当注重发挥中西医各自优势，提高救治效果" [.combined]

@[norm_projection] def combinedProjection : LegalModel.EnumerationProjection combinedText :=
  combinedMap.statement .duty "医疗机构"
    (decode := decodeStatement "只注重发挥西医优势" (combinedMap.decodeExact
      "注重发挥中西医各自优势，提高救治效果"
      "在医疗救治中，应当注重发挥中西医各自优势，提高救治效果"))
    (prerequisites := ["在医疗救治中"])
    (wrongActors := ["各级人民政府"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["只注重发挥西医优势"])

@[legal_model] def transportText : LegalModel (List TreatmentClause) :=
  transport.reading.source.literalModel
    "建制义务不以个案需要为条件，个案须及时转至有能力的医疗机构。" "第42条第2款本句。" [.transport]

@[legal_model] def transportMap : LegalModel.EnumerationMapping transportText :=
  transportText.mapSingleExplicit
    "县级以上地方人民政府应当建立衔接顺畅的患者快速转运机制，根据突发公共卫生事件应急处置需要，及时将患者转至具备相应救治能力的医疗机构" [.transport]

@[norm_projection] def transportProjection : LegalModel.EnumerationProjection transportText :=
  transportMap.statement .duty "县级以上地方人民政府"
    (decode := decodeStatement "将患者转至任意医疗机构" (transportMap.decodeExact
      "建立衔接顺畅的患者快速转运机制，及时将患者转至具备相应救治能力的医疗机构"
      "县级以上地方人民政府应当建立衔接顺畅的患者快速转运机制，根据突发公共卫生事件应急处置需要，及时将患者转至具备相应救治能力的医疗机构"))
    (prerequisites := ["根据突发公共卫生事件应急处置需要"])
    (proceduralTiming := some "及时")
    (wrongActors := ["医疗机构"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["将患者转至任意医疗机构"])

@[legal_model] def protectionText : LegalModel (List TreatmentClause) :=
  protection.reading.source.literalModel
    "实际开展转运即应在途中采取必要防护。" "第42条第2款本句。" [.protection]

@[legal_model] def protectionMap : LegalModel.EnumerationMapping protectionText :=
  protectionText.mapSingleExplicit
    "在患者转运过程中，应当采取必要的防护措施" [.protection]

@[norm_projection] def protectionProjection : LegalModel.EnumerationProjection protectionText :=
  protectionMap.statement .duty "转运实施主体（县级以上地方人民政府等）"
    (decode := decodeStatement "到达后才采取防护措施" (protectionMap.decodeExact
      "采取必要的防护措施"
      "在患者转运过程中，应当采取必要的防护措施"))
    (prerequisites := ["在患者转运过程中"])
    (wrongActors := ["药品监督管理部门"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["到达后才采取防护措施"])

@[legal_model] def offLabelText : LegalModel (List TreatmentClause) :=
  offLabel.reading.source.literalModel
    "医师因紧急需要按国家统一方案在限定范围和期限内可采用说明书未明确的用法。" "第43条第1款本句。" [.offLabel]

@[legal_model] def offLabelMap : LegalModel.EnumerationMapping offLabelText :=
  offLabelText.mapSingleExplicit
    "因突发公共卫生事件医疗救治紧急需要，医师可以按照国家统一制定的诊疗方案，在一定范围和期限内采用药品说明书中未明确的药品用法进行救治" [.offLabel]

@[norm_projection] def offLabelProjection : LegalModel.EnumerationProjection offLabelText :=
  offLabelMap.statement .permission "医师"
    (decode := decodeStatement "按照本机构制定的方案使用药品" (offLabelMap.decodeExact
      "按照国家统一制定的诊疗方案，在一定范围和期限内采用药品说明书中未明确的药品用法进行救治"
      "因突发公共卫生事件医疗救治紧急需要，医师可以按照国家统一制定的诊疗方案，在一定范围和期限内采用药品说明书中未明确的药品用法进行救治"))
    (prerequisites := ["因突发公共卫生事件医疗救治紧急需要"])
    (territorialScope := some "一定范围和期限内")
    (wrongActors := ["医疗机构"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["按照本机构制定的方案使用药品"])

@[legal_model] def emergencyText : LegalModel (List TreatmentClause) :=
  emergency.reading.source.literalModel
    "特别重大事件中须有基于救治需要的建议，组织论证同意后方可在范围和期限内紧急使用。" "第43条第2款本句。" [.emergency]

@[legal_model] def emergencyMap : LegalModel.EnumerationMapping emergencyText :=
  emergencyText.mapSingleExplicit
    "发生特别重大突发公共卫生事件时，国务院卫生健康主管部门根据突发公共卫生事件医疗救治需要提出紧急使用药物的建议，经国务院药品监督管理部门组织论证同意后可以在一定范围和期限内紧急使用" [.emergency]

@[norm_projection] def emergencyProjection : LegalModel.EnumerationProjection emergencyText :=
  emergencyMap.statement .procedure "国务院卫生健康主管部门、国务院药品监督管理部门"
    (decode := decodeStatement "提出建议后立即紧急使用" (emergencyMap.decodeExact
      "国务院卫生健康主管部门提出紧急使用药物的建议，经国务院药品监督管理部门组织论证同意后可以在一定范围和期限内紧急使用"
      "发生特别重大突发公共卫生事件时，国务院卫生健康主管部门根据突发公共卫生事件医疗救治需要提出紧急使用药物的建议，经国务院药品监督管理部门组织论证同意后可以在一定范围和期限内紧急使用"))
    (prerequisites := ["发生特别重大突发公共卫生事件","根据突发公共卫生事件医疗救治需要"])
    (territorialScope := some "一定范围和期限内")
    (wrongActors := ["医师"])
    (variants := [(fun _ => "未审阅表述", none)])
    (wrongStatements := ["提出建议后立即紧急使用"])

end CnLaw.Semantics.PublicHealthEmergency.Treatment
