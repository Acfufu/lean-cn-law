import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 矿产资源法第56、61条：接报处理与执法分工
2024-11-08修订，2025-07-01施行。
https://zrzyt.fj.gov.cn/zwgk/zcfg/flfg/202411/t20241111_6564367.htm
-/

namespace CnLaw.Semantics.MineralResources.Reports
open CnLaw CnLaw.Organization

/-- 同一线索涉及的法律关系。分别问权利或义务是否被触发。 -/
@[legal_model, legal_non_action] inductive Ground where
  | inspectionDuty | enforcementDuty | superiorDuty | reportingRight | recipientDuty
  deriving DecidableEq, Repr

@[legal_model] def fieldScope : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_005", "2024-11-08"⟩ (.ordinary 56) "1"
    "县级以上人民政府自然资源主管部门和其他有关部门应当按照职责分工，加强对矿产资源勘查、开采和矿区生态修复等活动的监督检查，依法及时查处违法行为。").literalModel
    "职责内的监督检查与依法及时查处分开判断。" "包括勘查、开采和矿区生态修复，等字保留开放范围。"
    [.inspectionDuty, .enforcementDuty]

@[legal_model] def fieldTerms : LegalModel.EnumerationMapping fieldScope :=
  fieldScope.mapSingle "县级以上人民政府自然资源主管部门和其他有关部门应当按照职责分工，加强对矿产资源勘查、开采和矿区生态修复等活动的监督检查，依法及时查处违法行为。"

@[norm_projection] def fieldProjection : LegalModel.EnumerationProjection fieldScope :=
  fieldTerms.statement .duty "县级以上人民政府自然资源主管部门和其他有关部门"
    (decode := fieldTerms.decodeExact
      "按照职责分工，加强对矿产资源勘查、开采和矿区生态修复等活动的监督检查，依法及时查处违法行为"
      "县级以上人民政府自然资源主管部门和其他有关部门应当按照职责分工，加强对矿产资源勘查、开采和矿区生态修复等活动的监督检查，依法及时查处违法行为。")

@[legal_model] def superiorScope : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_005", "2024-11-08"⟩ (.ordinary 56) "2"
    "上级人民政府自然资源主管部门和其他有关部门应当加强对下级人民政府自然资源主管部门和其他有关部门执法活动的监督。").literalModel
    "上级监督下级执法。" "限相关部门的上下级关系。" [.superiorDuty]

@[legal_model] def superiorTerms : LegalModel.EnumerationMapping superiorScope :=
  superiorScope.mapSingle "上级人民政府自然资源主管部门和其他有关部门应当加强对下级人民政府自然资源主管部门和其他有关部门执法活动的监督。"

@[norm_projection] def superiorProjection : LegalModel.EnumerationProjection superiorScope :=
  superiorTerms.statement .duty "上级人民政府自然资源主管部门和其他有关部门"
    (decode := superiorTerms.decodeExact
      "加强对下级人民政府自然资源主管部门和其他有关部门执法活动的监督"
      "上级人民政府自然资源主管部门和其他有关部门应当加强对下级人民政府自然资源主管部门和其他有关部门执法活动的监督。")

@[legal_model] def reportScope : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_005", "2024-11-08"⟩ (.ordinary 61) "1"
    "任何单位和个人对违反矿产资源法律、法规的行为，有权向县级以上人民政府自然资源主管部门和其他有关部门举报").literalModel
    "单位和个人均享有举报权。" "判断本条列明的举报对象与渠道，无利害关系限制。" [.reportingRight]

@[legal_model] def reportTerms : LegalModel.EnumerationMapping reportScope :=
  reportScope.mapSingle "任何单位和个人对违反矿产资源法律、法规的行为，有权向县级以上人民政府自然资源主管部门和其他有关部门举报"

@[norm_projection] def reportProjection : LegalModel.EnumerationProjection reportScope :=
  reportTerms.statement .right "任何单位和个人"
    (decode := reportTerms.decodeExact
      "向县级以上人民政府自然资源主管部门和其他有关部门举报违反矿产资源法律、法规的行为"
      "任何单位和个人对违反矿产资源法律、法规的行为，有权向县级以上人民政府自然资源主管部门和其他有关部门举报")
    (prerequisites := ["存在违反矿产资源法律、法规的行为"])

@[legal_model] def handlingScope : LegalModel (List Ground) :=
  (LawSource.SourceText.inEdition ⟨"cn_07_005", "2024-11-08"⟩ (.ordinary 61) "1"
    "接到举报的部门应当及时依法处理").literalModel
    "接报部门须及时依法处理。" "未设固定天数，不预断处理结果。" [.recipientDuty]

@[legal_model] def handlingTerms : LegalModel.EnumerationMapping handlingScope :=
  handlingScope.mapSingle "接到举报的部门应当及时依法处理"

@[norm_projection] def handlingProjection : LegalModel.EnumerationProjection handlingScope :=
  handlingTerms.statement .duty "接到举报的部门"
    (decode := handlingTerms.decodeExact "及时依法处理举报" "接到举报的部门应当及时依法处理")
    (prerequisites := ["接到举报"])
    (proceduralTiming := some "及时")

/-- 固定一个政府部门、一个矿产事项。接报指收到本条所涉举报，分工指该事项的直接监管职责。
下级执法须同时核实下级为有关部门、所涉活动属于其执法。 -/
@[legal_model] structure FileFacts where
  relevantDepartment : FactStatus
  countyComparison : Option Ordering
  assigned : FactStatus
  coveredActivity : FactStatus
  mineralBreach : FactStatus
  received : FactStatus
  subordinateEnforcement : FactStatus

/-- 第56条第1款与第61条前段共同的部门范围。 -/
@[legal_model] def channel : LegalModel (FileFacts → FactStatus) :=
  ⟨{ source := reportScope.reading.source
     supporting := [⟨fieldScope.reading.source, .relatedProvision, "同一层级与部门范围。"⟩]
     methods := [.literal]
     conclusion := "自然资源主管部门或其他有关部门，含县级本级。"
     scopeNote := "部门类别及层级由外部核实。" },
   fun f => f.relevantDepartment.and (match f.countyComparison with
     | some .lt => .negated
     | some .eq | some .gt => .established
     | none => .undetermined)⟩

@[legal_model] def trigger : LegalModel (FileFacts → Ground → FactStatus) :=
  ⟨{ source := handlingScope.reading.source
     supporting := [
       ⟨reportScope.reading.source, .relatedProvision, "举报渠道与事项。"⟩,
       ⟨fieldScope.reading.source, .relatedProvision, "直接监管与查处。"⟩,
       ⟨superiorScope.reading.source, .relatedProvision, "上级监督下级执法。"⟩]
     methods := [.literal]
     conclusion := "接报即须处理，查处另看职责和违法事实，上级监督另看下级执法。"
     scopeNote := "对任何单位或个人均同。举报对象待查不表示禁止举报。"
     externalFacts := ["职责分工、活动范围、矿产资源法律法规违反事实、接报及上下级执法关系。"] },
   fun f g =>
     let direct := (channel.expected f).and f.assigned
     match g with
     | .inspectionDuty => direct.and f.coveredActivity
     | .enforcementDuty => direct.and f.mineralBreach
     | .superiorDuty => f.relevantDepartment.and f.subordinateEnforcement
     | .reportingRight => (channel.expected f).and f.mineralBreach
     | .recipientDuty => f.received⟩

/-- 就接报后的处理义务筛查未履行。及时性与合法性须各自有证据。 -/
@[legal_model] def handlingFailure : LegalModel (FileFacts → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := handlingScope.reading.source
     methods := [.literal]
     conclusion := "接报后，处理不及时或不依法均未满足要求。"
     scopeNote := "在可评价履行的时间点核实，不推定期限已过。" },
   fun f timely lawful => (trigger.expected f .recipientDuty).and (timely.and lawful).not⟩

/-- 县级包含在内。层级不明且相关性未被否定时保留待核。 -/
theorem channel_boundary (f : FileFacts) :
    channel.expected f = match f.countyComparison with
      | some .lt => .negated
      | some .eq => f.relevantDepartment
      | some .gt => f.relevantDepartment
      | none => if f.relevantDepartment = .negated then .negated else .undetermined := by
  rcases f with ⟨d, _ | (_ | _ | _), a, c, b, r, s⟩ <;> cases d <;> rfl

/-- 监督检查可以先于违法事实查明，上级监督不以直接管辖为限。 -/
theorem oversight_routes (f : FileFacts) :
    trigger.expected f .inspectionDuty =
      ((channel.expected f).and f.assigned).and f.coveredActivity ∧
    trigger.expected f .superiorDuty =
      f.relevantDepartment.and f.subordinateEnforcement := by
  exact ⟨rfl, rfl⟩

/-- 对同一违法事项，同一举报渠道的查处还需直接职责。涵盖分工、违法性待核情形。 -/
theorem enforcement_partition (f : FileFacts) :
    trigger.expected f .enforcementDuty =
      (trigger.expected f .reportingRight).and f.assigned := by
  change ((channel.expected f).and f.assigned).and f.mineralBreach =
    ((channel.expected f).and f.mineralBreach).and f.assigned
  cases channel.expected f <;> cases f.assigned <;> cases f.mineralBreach <;> rfl

/-- 第61条两段的条件不同，举报权不要求已经接报。 -/
theorem report_routes (f : FileFacts) :
    trigger.expected f .reportingRight = (channel.expected f).and f.mineralBreach ∧
    trigger.expected f .recipientDuty = f.received := by
  exact ⟨rfl, rfl⟩

/-- 迟延或不依法有一项确定即可，接报不明仍须保留。 -/
theorem failure_status (f : FileFacts) (t l : FactStatus) :
    handlingFailure.expected f t l = f.received.and (t.not.or l.not) := by
  cases t <;> cases l <;> rfl

/-- 未查实违法的接报：及时处理仍为义务，已证迟延不能由合法性待核抵消。 -/
theorem pending_breach (f : FileFacts) (h : channel.expected f = .established)
    (a : f.assigned = .established) (b : f.mineralBreach = .undetermined)
    (r : f.received = .established) (l : FactStatus) :
    trigger.expected f .enforcementDuty = .undetermined ∧
    trigger.expected f .recipientDuty = .established ∧
    handlingFailure.expected f .negated l = .established := by
  rw [enforcement_partition, (report_routes f).1, (report_routes f).2,
    failure_status, h, a, b, r]
  cases l <;> decide

/-- 县级有关部门无直接分工但监督下级执法。 -/
example :
    let f : FileFacts := ⟨.established, some .eq, .negated, .established,
      .established, .established, .established⟩
    trigger.expected f .reportingRight = .established ∧
    trigger.expected f .enforcementDuty = .negated ∧
    trigger.expected f .superiorDuty = .established ∧
    handlingFailure.expected f .established .negated = .established := by decide

/-- 县级以下不入列明渠道。未收到举报时没有接报迟延。 -/
example :
    let f : FileFacts := ⟨.established, some .lt, .established, .established,
      .established, .negated, .negated⟩
    trigger.expected f .reportingRight = .negated ∧
    trigger.expected f .inspectionDuty = .negated ∧
    handlingFailure.expected f .negated .undetermined = .negated := by decide

/-- 未接报也可有查处职责，接报不明且有迟延则保留待核。 -/
example :
    let f : FileFacts := ⟨.established, some .gt, .established, .established,
      .established, .negated, .negated⟩
    trigger.expected f .enforcementDuty = .established ∧
    trigger.expected f .recipientDuty = .negated ∧
    handlingFailure.expected { f with received := .undetermined } .negated .established =
      .undetermined := by decide

/-- 已进入法定渠道、职责明确且活动在范围内时，检查义务成立而查处仍待核，
恰好对应违法性尚待核实。 -/
theorem inspection_before_finding (f : FileFacts)
    (h : channel.expected f = .established) (a : f.assigned = .established)
    (c : f.coveredActivity = .established) :
    (trigger.expected f .inspectionDuty = .established ∧
     trigger.expected f .enforcementDuty = .undetermined) ↔
      f.mineralBreach = .undetermined := by
  rw [(oversight_routes f).1, enforcement_partition, (report_routes f).1, h, a, c]
  cases f.mineralBreach <;> decide

example :
    let f : FileFacts := ⟨.established, some .eq, .established, .established,
      .undetermined, .established, .negated⟩
    trigger.expected f .inspectionDuty = .established ∧
    trigger.expected f .enforcementDuty = .undetermined ∧
    trigger.expected f .recipientDuty = .established ∧
    handlingFailure.expected f .established .established = .negated ∧
    handlingFailure.expected f .established .undetermined = .undetermined := by decide

end CnLaw.Semantics.MineralResources.Reports
