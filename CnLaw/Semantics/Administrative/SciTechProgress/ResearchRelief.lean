import CnLaw.Semantics.Administrative.SciTechProgress.ResearchResources
import CnLaw.Kernel.LegalModel.Builders

/-!
# 科学技术进步法第68、97条 同一人的项目失败与决策失误
2021-12-24 第二次修订，2022-01-01 施行。2026-12-26 对照科技部公布文本。
https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202201/t20220118_179043.html
-/

namespace CnLaw.Semantics.SciTechProgress.ResearchRelief
open CnLaw CnLaw.Organization FactStatus ResearchResources

/-- 第68条沿用项目失败规则。身份未获肯定或证明冲突先行，不能径判要件不满足。 -/
theorem failure_negative (b e r d u p : FactStatus) :
    failure.expected b e r d u p = negated ↔
      b = established ∧ ¬ (p = established ∧ (d = negated ∨ u = negated)) ∧
      (e = negated ∨ r = negated ∨ d = negated ∨ u = negated ∨ p = negated) := by
  simp only [ResearchResources.failure]
  split
  · grind
  · simp only [and_eq_negated_iff]
    grind

theorem failure_pending (b e r d u p : FactStatus) :
    failure.expected b e r d u p = undetermined ↔
      b ≠ established ∨ (p = established ∧ (d = negated ∨ u = negated)) ∨
      ((∀ x ∈ [e,r,d,u,p], x ≠ negated) ∧ ∃ x ∈ [e,r,d,u,p], x = undetermined) := by
  rw [← all_eq_undetermined_iff]
  simp only [ResearchResources.failure, FactStatus.all]
  have h : p.and established = p := by cases p <;> decide
  rw [h]
  split <;> grind

/-- 两种语法读法分别计算，第二种只让设立资金限定紧邻的研发机构。 -/
@[legal_model, legal_non_action] inductive Reach where
  | shared | nearest
  deriving DecidableEq

attribute [legal_auxiliary "第97条设立资金修饰范围的两种语法分析，条文未给读法命名"]
  Reach.shared Reach.nearest

@[legal_model, legal_non_action] inductive UnitKind where
  | institute | university | enterprise | other | unresolved
  deriving DecidableEq

attribute [legal_auxiliary "已查明不属于第97条列举的三类单位"] UnitKind.other
attribute [legal_auxiliary "证据不足以确定单位类别，保留待核状态"] UnitKind.unresolved

/-- 同一单位的相关负责人在所列活动过程中作出该决策，各项事实须就该次决策认定。 -/
@[legal_model] structure Decision where
  unit : UnitKind
  publicFormation : FactStatus
  responsible : FactStatus
  reform : FactStatus
  research : FactStatus
  transfer : FactStatus
  innovative : FactStatus
  mistake : FactStatus
  deviation : FactStatus
  care : FactStatus
  supervision : FactStatus
  illegalGainSought : FactStatus

@[legal_source] def art97 := family.source .v2021 97 "1"
  "利用财政性资金设立的科学技术研究开发机构、高等学校和企业，在推进科技管理改革、开展科学技术研究开发、实施科技成果转化活动过程中，相关负责人锐意创新探索，出现决策失误、偏差，但尽到合理注意义务和监督管理职责，未牟取非法利益的，免除其决策责任。"

@[legal_model] def listedUnits : LegalModel (List UnitKind) :=
  art97.literalModel "科学技术研究开发机构、高等学校和企业"
    "只列单位类别，财政性资金设立的修饰范围另行比较。"
    [.institute, .university, .enterprise]

@[legal_model] def listedUnitsMap : LegalModel.EnumerationMapping listedUnits :=
  listedUnits.mapAtoms [("科学技术研究开发机构", .institute), ("高等学校", .university),
    ("企业", .enterprise)]

@[legal_model] def eligibleUnit : LegalModel (Reach → UnitKind → FactStatus → FactStatus) :=
  ⟨{ source := art97
     methods := [.literal]
     conclusion := "并列修饰与就近修饰下，研发机构均须财政性资金设立。"
     scopeNote := "只比较语法范围，项目受资助不能代替单位设立资金。"
     externalFacts := ["单位种类及设立资金性质。"] },
   fun reach unit funds => match unit with
   | .institute => funds
   | .university | .enterprise => if reach = .shared then funds else established
   | .other => negated
   | .unresolved => if reach = .shared then funds.and undetermined else undetermined⟩

@[legal_model] def decisionRelief : LegalModel (Reach → Decision → FactStatus) :=
  ⟨{ source := art97
     methods := [.literal]
     conclusion := "三类活动任一即可。决策失误或偏差须与锐意创新、注意和监督并存，且未牟取非法利益。"
     scopeNote := "只判断相关负责人的该项决策责任。未核实是否牟取非法利益不作无利益处理。"
     externalFacts := ["同一负责人、单位与设立资金、活动性质、创新探索、失误或偏差、注意、监督和牟利事实。"] },
   fun reach d => FactStatus.all [eligibleUnit.expected reach d.unit d.publicFormation,
     d.responsible, d.reform.or (d.research.or d.transfer), d.innovative,
     d.mistake.or d.deviation, d.care, d.supervision, d.illegalGainSought.not]⟩

theorem decision_iff (r : Reach) (d : Decision) :
    decisionRelief.expected r d = established ↔
      eligibleUnit.expected r d.unit d.publicFormation = established ∧
      d.responsible = established ∧
      (d.reform = established ∨ d.research = established ∨ d.transfer = established) ∧
      d.innovative = established ∧ (d.mistake = established ∨ d.deviation = established) ∧
      d.care = established ∧ d.supervision = established ∧ d.illegalGainSought = negated := by
  simp [decisionRelief, FactStatus.all, and_eq_established_iff, or_eq_established_iff,
    not_eq_established_iff]

theorem decision_negative (r : Reach) (d : Decision) :
    decisionRelief.expected r d = negated ↔
      eligibleUnit.expected r d.unit d.publicFormation = negated ∨ d.responsible = negated ∨
      (d.reform = negated ∧ d.research = negated ∧ d.transfer = negated) ∨
      d.innovative = negated ∨ (d.mistake = negated ∧ d.deviation = negated) ∨
      d.care = negated ∨ d.supervision = negated ∨ d.illegalGainSought = established := by
  simp [decisionRelief, FactStatus.all, and_eq_negated_iff, or_eq_negated_iff,
    not_eq_negated_iff]

theorem decision_pending (r : Reach) (d : Decision) :
    decisionRelief.expected r d = undetermined ↔
      let gates := [eligibleUnit.expected r d.unit d.publicFormation, d.responsible,
        d.reform.or (d.research.or d.transfer), d.innovative, d.mistake.or d.deviation,
        d.care, d.supervision, d.illegalGainSought.not]
      (∀ x ∈ gates, x ≠ negated) ∧ ∃ x ∈ gates, x = undetermined :=
  all_eq_undetermined_iff _

theorem formation_boundary (f : FactStatus) :
    eligibleUnit.expected .shared .enterprise f = f ∧
    eligibleUnit.expected .nearest .enterprise f = established ∧
    eligibleUnit.expected .shared .university f = f ∧
    eligibleUnit.expected .nearest .university f = established ∧
    (∀ r, eligibleUnit.expected r .institute f = f ∧
      eligibleUnit.expected r .other f = negated) := by
  exact ⟨rfl, rfl, rfl, rfl, fun _ => ⟨rfl, rfl⟩⟩

theorem unresolved_unit (funds : FactStatus) :
    eligibleUnit.expected .shared .unresolved funds =
      (if funds = negated then negated else undetermined) ∧
    eligibleUnit.expected .nearest .unresolved funds = undetermined := by
  cases funds <;> decide

/-- 成果转化中仅有偏差。项目材料与监督职责可独立变化，两个免责依据互不补足。 -/
theorem separate_relief (proof oversight : FactStatus) :
    failure.expected established established established established established proof = proof ∧
    decisionRelief.expected .shared
      ⟨.enterprise, established, established, negated, negated, established, established,
       negated, established, established, oversight, negated⟩ = oversight := by
  cases proof <;> cases oversight <;> decide

theorem enterprise_split (funds gain : FactStatus) :
    let d : Decision := ⟨.enterprise, funds, established, established, negated, negated,
      established, established, negated, established, established, gain⟩
    decisionRelief.expected .shared d = funds.and gain.not ∧
    decisionRelief.expected .nearest d = gain.not := by
  cases funds <;> cases gain <;> decide

/-- 固定非财政性资金设立的企业，其他条件满足时，两种读法对决策免责给出相反结论。 -/
theorem formation_disagreement :
    Interpretation.DisagreeOn
      (fun d : Decision => d.unit = .enterprise ∧ d.publicFormation = negated)
      (fun d => decisionRelief.expected .shared d = established)
      (fun d => decisionRelief.expected .nearest d = established) := by
  obtain ⟨hs, hn⟩ := enterprise_split negated negated
  exact ⟨⟨.enterprise, negated, established, established, negated, negated,
    established, established, negated, established, established, negated⟩,
    ⟨rfl, rfl⟩, .inr ⟨hn, by dsimp only; rw [hs]; decide⟩⟩

example : failure.expected established established negated established established established =
    negated ∧ failure.expected established established negated negated established established =
    undetermined := by decide

example : let d : Decision := ⟨.institute, established, established, negated, established,
    undetermined, established, established, negated, established, established, negated⟩
    decisionRelief.expected .shared d = established ∧
    decisionRelief.expected .shared {d with innovative := negated} = negated ∧
    decisionRelief.expected .shared {d with illegalGainSought := undetermined} = undetermined ∧
    decisionRelief.expected .shared {d with care := negated, supervision := undetermined} =
      negated := by decide

@[legal_model, legal_non_action] inductive Clause where
  | explorationPolicy | projectExemption | decisionExemption
  deriving DecidableEq

@[legal_model] def explorationPolicy : LegalModel (List Clause) :=
  (family.source .v2021 68 "1"
    "国家鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围。").literalModel
    "国家鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围。"
    "鼓励探索和宽容失败，不单独产生免责效果。"
    [.explorationPolicy]

@[legal_model] def explorationPolicyMap : LegalModel.EnumerationMapping explorationPolicy :=
  explorationPolicy.mapSingleExplicit
    "国家鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围"
    [.explorationPolicy]

-- 三条投影均精确解码语句。改写后的语句无法解码，主体错配则可明确判为不符。
@[norm_projection] def explorationPolicyProjection : LegalModel.EnumerationProjection explorationPolicy :=
  explorationPolicyMap.statement .purpose "国家"
    (decode := explorationPolicyMap.decodeExact
      "鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围"
      "国家鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围")
    (prerequisites := [])
    (wrongActors := ["任意第三人"])
    (variants := [(fun _ => "直接免除全部责任", none)])

@[legal_model] def projectExemption : LegalModel (List Clause) :=
  failure.reading.source.literalModel
    "原始记录等能够证明承担探索性强、风险高的科学技术研究开发项目的科学技术人员已经履行了勤勉尽责义务仍不能完成该项目的，予以免责。"
    "按同一项目核对尽责仍不能完成的证明。"
    [.projectExemption]

@[legal_model] def projectExemptionMap : LegalModel.EnumerationMapping projectExemption :=
  projectExemption.mapSingleExplicit
    "原始记录等能够证明承担探索性强、风险高的科学技术研究开发项目的科学技术人员已经履行了勤勉尽责义务仍不能完成该项目的，予以免责"
    [.projectExemption]

@[norm_projection] def projectExemptionProjection : LegalModel.EnumerationProjection projectExemption :=
  projectExemptionMap.statement .exemption "承担探索性强、风险高的科学技术研究开发项目的科学技术人员"
    (decode := projectExemptionMap.decodeExact
      "予以免责"
      "原始记录等能够证明承担探索性强、风险高的科学技术研究开发项目的科学技术人员已经履行了勤勉尽责义务仍不能完成该项目的，予以免责")
    (prerequisites := ["原始记录等能够证明已经履行了勤勉尽责义务仍不能完成该项目"])
    (wrongActors := ["任意第三人"])
    (variants := [(fun _ => "酌情予以免责", none)])

@[legal_model] def decisionExemption : LegalModel (List Clause) :=
  art97.literalModel
    "利用财政性资金设立的科学技术研究开发机构、高等学校和企业，在推进科技管理改革、开展科学技术研究开发、实施科技成果转化活动过程中，相关负责人锐意创新探索，出现决策失误、偏差，但尽到合理注意义务和监督管理职责，未牟取非法利益的，免除其决策责任。"
    "限定决策责任，完整原文中的锐意创新探索另由决策模型核对。"
    [.decisionExemption]

@[legal_model] def decisionExemptionMap : LegalModel.EnumerationMapping decisionExemption :=
  decisionExemption.mapSingleExplicit
    "利用财政性资金设立的科学技术研究开发机构、高等学校和企业，在推进科技管理改革、开展科学技术研究开发、实施科技成果转化活动过程中，相关负责人锐意创新探索，出现决策失误、偏差，但尽到合理注意义务和监督管理职责，未牟取非法利益的，免除其决策责任"
    [.decisionExemption]

@[norm_projection] def decisionExemptionProjection : LegalModel.EnumerationProjection decisionExemption :=
  decisionExemptionMap.statement .exemption "利用财政性资金设立的科学技术研究开发机构、高等学校和企业的相关负责人"
    (decode := decisionExemptionMap.decodeExact
      "免除其决策责任"
      "利用财政性资金设立的科学技术研究开发机构、高等学校和企业，在推进科技管理改革、开展科学技术研究开发、实施科技成果转化活动过程中，相关负责人锐意创新探索，出现决策失误、偏差，但尽到合理注意义务和监督管理职责，未牟取非法利益的，免除其决策责任")
    (prerequisites := ["在推进科技管理改革、开展科学技术研究开发、实施科技成果转化活动过程中",
      "出现决策失误、偏差", "尽到合理注意义务和监督管理职责", "未牟取非法利益"])
    (wrongActors := ["任意第三人"])
    (variants := [(fun _ => "免除其全部责任", none)])

-- 即使三类单位仍然齐全，也不能把企业与高校的词义对调。
example : listedUnitsMap.decode "科学技术研究开发机构" = some [.institute] ∧
    listedUnitsMap.decode "高等学校" = some [.university] ∧
    listedUnitsMap.decode "企业" = some [.enterprise] := by decide

example : explorationPolicyProjection.decode
      "鼓励科学技术人员自由探索、勇于承担风险，营造鼓励创新、宽容失败的良好氛围" =
        some [.explorationPolicy] ∧
    explorationPolicyProjection.decode "直接免除全部责任" = none ∧
    projectExemptionProjection.decode "予以免责" = some [.projectExemption] ∧
    projectExemptionProjection.decode "酌情予以免责" = none ∧
    decisionExemptionProjection.decode "免除其决策责任" = some [.decisionExemption] ∧
    decisionExemptionProjection.decode "免除其全部责任" = none :=
  by decide +kernel

end CnLaw.Semantics.SciTechProgress.ResearchRelief
