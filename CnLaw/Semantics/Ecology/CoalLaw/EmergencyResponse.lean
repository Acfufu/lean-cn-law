import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 煤炭法第34、35条 · 险情处置与工会介入
2016-11-07 第四次修正。https://www.mee.gov.cn/ywgz/fgbz/fl/200802/t20080202_117973.shtml
同一险情分别核对现场人员和工会程序。按第2条适用范围输入，不要求先发生伤亡事故。
-/
namespace CnLaw.Semantics.CoalLaw.EmergencyResponse
open CnLaw CnLaw.Organization

/-- 以所查人员为单位，现场负责人和安全管理身份可以兼具。 -/
@[legal_model] structure Scene where
  undergroundWork : FactStatus
  emergency : FactStatus
  lifeThreat : FactStatus
  removable : FactStatus
  siteLead : FactStatus
  safetyManager : FactStatus

/-- 两项义务的时效标准。 -/
@[legal_model, legal_non_action] inductive Standard where
  | immediateEvacuation
  | timelyReport
  deriving DecidableEq, Repr

@[legal_model] def response : LegalModel (Scene → FactStatus) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 34 "1"
       "在煤矿井下作业中，出现危及职工生命安全并无法排除的紧急情况时，作业现场负责人或者安全管理人员应当立即组织职工撤离危险现场，并及时报告有关方面负责人。"
     methods := [.literal]
     conclusion := "任一列名身份进入双重义务范围，危险须危及职工生命且无法排除。"
     scopeNote := "只核列名主体的义务触发，不分配多人之间的最终责任。"
     externalFacts := ["井下作业、紧急性、生命危险、能否排除、两种身份分别核实。"] },
   fun s => (s.siteLead.or s.safetyManager).and
     (s.undergroundWork.and (s.emergency.and (s.lifeThreat.and s.removable.not)))⟩

@[legal_model] def breach : LegalModel (Scene → FactStatus → FactStatus → Standard → FactStatus) :=
  response.reading.source.literalModel "先核义务，再分别核是否未立即组织撤离、未及时报告。"
    "履行输入含对象、地点和时效，不把已报告视为已经组织职工撤离。"
    (fun s evacuated reported standard => (response.expected s).and
      (match standard with
       | .immediateEvacuation => evacuated.not
       | .timelyReport => reported.not))

theorem response_iff (s : Scene) :
    (response.expected s = .established ↔
      (s.siteLead = .established ∨ s.safetyManager = .established) ∧
      s.undergroundWork = .established ∧ s.emergency = .established ∧
      s.lifeThreat = .established ∧ s.removable = .negated) ∧
    (response.expected s = .negated ↔
      (s.siteLead = .negated ∧ s.safetyManager = .negated) ∨
      s.undergroundWork = .negated ∨ s.emergency = .negated ∨
      s.lifeThreat = .negated ∨ s.removable = .established) := by
  simp [response, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_established_iff, FactStatus.not_eq_negated_iff]

theorem breach_status (s : Scene) (e r : FactStatus) :
    let trigger := (s.siteLead.or s.safetyManager).and
      (s.undergroundWork.and (s.emergency.and (s.lifeThreat.and s.removable.not)))
    breach.expected s e r .immediateEvacuation = trigger.and e.not ∧
    breach.expected s e r .timelyReport = trigger.and r.not := by
  exact ⟨rfl, rfl⟩

/-- 即使尚未核实现场负责人身份，安全管理人员也在列。能排除时本条不触发。 -/
theorem report_no_substitute (lead : FactStatus) :
    let scene := Scene.mk .established .established .established .negated lead .established
    breach.expected scene .negated .established .immediateEvacuation = .established ∧
    breach.expected scene .negated .established .timelyReport = .negated ∧
    breach.expected {scene with removable := .undetermined} .negated .established
      .immediateEvacuation = .undetermined ∧
    response.expected {scene with removable := .established} = .negated := by
  cases lead <;> decide

/-- 前三项均指煤矿企业工会发现的事实。后三项分别核实可能危及生命、已向行政方面
提出本条建议、行政方面就该问题拒不处理。拒不处理需独立证明。 -/
@[legal_model] structure Notice where
  unlawfulDirection : FactStatus
  forcedRisk : FactStatus
  obviousMajorHazardDuringProduction : FactStatus
  possibleLifeThreat : FactStatus
  submitted : FactStatus
  refused : FactStatus

@[legal_model, legal_non_action] inductive UnionRule where
  | proposalRight
  | timelyDecisionDuty
  | criticismRight
  | reportingRight
  | accusationRight
  deriving DecidableEq, Repr

/-- 生命危险限定语覆盖全部发现，或仅覆盖末项。 -/
@[legal_model, legal_non_action] inductive RiskScope where
  | allGrounds
  | lastOnly
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第35条句法对照参数，测试生命风险修饰全部事由的读法，原文未列解释选项"]
  RiskScope.allGrounds
attribute [legal_auxiliary "第35条句法对照参数，测试生命风险仅修饰末项的读法，原文未列解释选项"]
  RiskScope.lastOnly

@[legal_model] def intervention : LegalModel (Notice → RiskScope → UnionRule → FactStatus) :=
  ⟨{ source := CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 35 "1"
       "煤矿企业工会发现企业行政方面违章指挥、强令职工冒险作业或者生产过程中发现明显重大事故隐患，可能危及职工生命安全的情况，有权提出解决问题的建议，煤矿企业行政方面必须及时作出处理决定。企业行政方面拒不处理的，工会有权提出批评、检举和控告。"
     methods := [.literal]
     conclusion := "比较可能危及生命的修饰范围。按同一建议程序的读法，工会实际提出适格建议才触发及时决定义务，拒不处理再发生三项权利。"
     scopeNote := "建议已提取自前后分句衔接，作为本模型假设。只核同一建议的后续程序，不排除其他途径产生处理义务或检举权。"
     externalFacts := ["工会发现的具体事由、可能危及生命、实际提出建议和拒不处理。"] },
   fun n scope rule =>
     let direction := n.unlawfulDirection.or n.forcedRisk
     let ground := match scope with
       | .allGrounds => (direction.or n.obviousMajorHazardDuringProduction).and n.possibleLifeThreat
       | .lastOnly => direction.or (n.obviousMajorHazardDuringProduction.and n.possibleLifeThreat)
     match rule with
     | .proposalRight => ground
     | .timelyDecisionDuty => ground.and n.submitted
     | .criticismRight | .reportingRight | .accusationRight =>
       (ground.and n.submitted).and n.refused⟩

theorem intervention_status (n : Notice) (scope : RiskScope) :
    let conduct := n.unlawfulDirection.or n.forcedRisk
    let eligible := if scope = .allGrounds then
        (conduct.or n.obviousMajorHazardDuringProduction).and n.possibleLifeThreat
      else conduct.or (n.obviousMajorHazardDuringProduction.and n.possibleLifeThreat)
    let decision := eligible.and n.submitted
    intervention.expected n scope .proposalRight = eligible ∧
    intervention.expected n scope .timelyDecisionDuty = decision ∧
    intervention.expected n scope .criticismRight = decision.and n.refused ∧
    intervention.expected n scope .reportingRight = decision.and n.refused ∧
    intervention.expected n scope .accusationRight = decision.and n.refused := by
  cases scope <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- 仅有违章指挥而已排除生命危险时，两种读法影响后续检举权。 -/
theorem scope_disagreement :
    Interpretation.DisagreeOn (fun risk : FactStatus => risk = .negated)
      (fun risk => intervention.expected
        ⟨.established, .negated, .negated, risk, .established, .established⟩
        .allGrounds .reportingRight = .established)
      (fun risk => intervention.expected
        ⟨.established, .negated, .negated, risk, .established, .established⟩
        .lastOnly .reportingRight = .established) := by
  exact ⟨.negated, rfl, Or.inr ⟨rfl, by decide⟩⟩

-- 只发现违章指挥，生命危险待核。提交和拒绝均已证实时，对照两种读法的最终输出。
example :
    let n := Notice.mk .established .negated .negated .undetermined .established .established
    intervention.expected n .allGrounds .reportingRight = .undetermined ∧
    intervention.expected n .lastOnly .reportingRight = .established ∧
    intervention.expected {n with submitted := .undetermined} .lastOnly .reportingRight =
      .undetermined ∧
    intervention.expected {n with refused := .negated} .allGrounds .reportingRight =
      .negated := by
  decide

/-- 仅有明显重大隐患时，两种读法均须核生命风险。 -/
theorem hazard_route (risk filed refusal : FactStatus) (scope : RiskScope) :
    let n := Notice.mk .negated .negated .established risk filed refusal
    intervention.expected n scope .proposalRight = risk ∧
    intervention.expected n scope .timelyDecisionDuty = risk.and filed ∧
    intervention.expected n scope .accusationRight = (risk.and filed).and refusal := by
  cases scope <;> cases risk <;> exact ⟨rfl, rfl, rfl⟩

/-- 危险尚可排除时，工会仍可介入，拒绝待查不妨碍处理义务。 -/
theorem removable_union_route (scope : RiskScope) :
    let n := Notice.mk .negated .established .negated .established .established .undetermined
    response.expected ⟨.established, .established, .established, .established,
      .established, .negated⟩ = .negated ∧
    intervention.expected {n with submitted := .negated} scope .proposalRight = .established ∧
    intervention.expected {n with submitted := .negated} scope .timelyDecisionDuty = .negated ∧
    intervention.expected n scope .timelyDecisionDuty = .established ∧
    intervention.expected n scope .criticismRight = .undetermined ∧
    intervention.expected {n with refused := .established} scope .criticismRight = .established := by
  cases scope <;> decide

/-- 第34条第1款。立即组织撤离与及时报告分别适用自己的时间标准。 -/
@[legal_model] def standards : LegalModel (List Standard) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 34 "1"
    "在煤矿井下作业中，出现危及职工生命安全并无法排除的紧急情况时，作业现场负责人或者安全管理人员应当立即组织职工撤离危险现场，并及时报告有关方面负责人。").literalModel "现场负责人或者安全管理人员须履行两项义务。"
    "仅限本条井下险情。" [.immediateEvacuation, .timelyReport]

@[legal_model] def standardsMapping : LegalModel.EnumerationMapping standards :=
  standards.mapSingleExplicit
    "在煤矿井下作业中，出现危及职工生命安全并无法排除的紧急情况时，作业现场负责人或者安全管理人员应当立即组织职工撤离危险现场，并及时报告有关方面负责人"
    [.immediateEvacuation, .timelyReport]

@[norm_projection] def standardsProjection : LegalModel.EnumerationProjection standards :=
  standardsMapping.statement .duty "作业现场负责人或者安全管理人员"
    (decode := standardsMapping.decodeWrapped
      "在煤矿井下作业中，出现危及职工生命安全并无法排除的紧急情况时，作业现场负责人或者安全管理人员应当")
    (prerequisites := ["在煤矿井下作业中，出现危及职工生命安全并无法排除的紧急情况"])
    (proceduralTiming := some "立即")

/-- 第35条第1款第一句前段。 -/
@[legal_model] def proposal : LegalModel (List UnionRule) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 35 "1"
    "煤矿企业工会发现企业行政方面违章指挥、强令职工冒险作业或者生产过程中发现明显重大事故隐患，可能危及职工生命安全的情况，有权提出解决问题的建议，").literalModel
    "工会有权提出建议。" "可能危及生命的限定范围见两种读法。" [.proposalRight]

@[legal_model] def proposalMapping : LegalModel.EnumerationMapping proposal :=
  proposal.mapSingleExplicit
    "煤矿企业工会发现企业行政方面违章指挥、强令职工冒险作业或者生产过程中发现明显重大事故隐患，可能危及职工生命安全的情况，有权提出解决问题的建议"
    [.proposalRight]

@[norm_projection] def proposalProjection : LegalModel.EnumerationProjection proposal :=
  proposalMapping.statement .right "煤矿企业工会"
    (decode := proposalMapping.decodeWrapped
      "煤矿企业工会发现企业行政方面违章指挥、强令职工冒险作业或者生产过程中发现明显重大事故隐患，可能危及职工生命安全的情况，有权")
    (prerequisites := ["发现企业行政方面违章指挥、强令职工冒险作业或者生产过程中发现明显重大事故隐患，可能危及职工生命安全的情况"])

/-- 第35条第1款第一句后段。建议已提出取自前后分句的衔接。 -/
@[legal_model] def decision : LegalModel (List UnionRule) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 35 "1" "煤矿企业行政方面必须及时作出处理决定。").literalModel
    "行政方面必须及时作出处理决定。" "只核工会建议程序。" [.timelyDecisionDuty]

@[legal_model] def decisionMapping : LegalModel.EnumerationMapping decision :=
  decision.mapSingleExplicit "煤矿企业行政方面必须及时作出处理决定" [.timelyDecisionDuty]

@[norm_projection] def decisionProjection : LegalModel.EnumerationProjection decision :=
  decisionMapping.statement .duty "煤矿企业行政方面"
    (decode := decisionMapping.decodeWrapped "煤矿企业行政方面必须")
    (prerequisites := ["工会提出解决问题的建议"])
    (proceduralTiming := some "及时")

/-- 第35条第1款第二句。三项权利均可主张。 -/
@[legal_model] def recourse : LegalModel (List UnionRule) :=
  (CnLaw.LawSource.SourceText.inEdition ⟨"cn_07_010", "2016-11-07"⟩ 35 "1"
    "企业行政方面拒不处理的，工会有权提出批评、检举和控告。").literalModel
    "拒不处理时工会有三项权利。" "不要求同时行使。" [.criticismRight, .reportingRight, .accusationRight]

@[legal_model] def recourseMapping : LegalModel.EnumerationMapping recourse :=
  recourse.mapSingleExplicit "企业行政方面拒不处理的，工会有权提出批评、检举和控告"
    [.criticismRight, .reportingRight, .accusationRight]

@[norm_projection] def recourseProjection : LegalModel.EnumerationProjection recourse :=
  recourseMapping.statement .right "工会"
    (decode := recourseMapping.decodeWrapped "企业行政方面拒不处理的，工会有权")
    (prerequisites := ["企业行政方面拒不处理"])

end CnLaw.Semantics.CoalLaw.EmergencyResponse
