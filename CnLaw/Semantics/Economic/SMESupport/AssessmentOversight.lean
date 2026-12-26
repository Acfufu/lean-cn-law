import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization

/-!
# 地方环境评估的选择权和两类资金的评价、监督与查处
《中华人民共和国中小企业促进法》第58、59条，2017-09-01修订，2018-01-01施行。
https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958895.html
每次核一项资金和一个评价期。履行证据与义务适用范围分开，待查不作否定。
-/

namespace CnLaw.Semantics.Economic.SMESupport.AssessmentOversight
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (localGovernmentType)

/-- 各原文片段的规范内容，定期和及时由外部核定。 -/
@[legal_model, legal_non_action] inductive Requirement where
  | periodicThirdParty | publicResults | discretionaryThirdParty
  | periodicEnterprise | periodicSocial | periodicDynamic | timelyResults | publicScrutiny
  | managementReview | useReview
  | investigation | disciplineDirect | criminalIfCrime
  deriving DecidableEq, Repr

@[legal_model] def central : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_033", "2017-09-01"⟩ 58 "1"
    "国务院负责中小企业促进工作综合管理的部门应当委托第三方机构定期开展中小企业发展环境评估，并向社会公布。").literalModel
    "委托第三方定期评估与向社会公布均须核查。"
    "限国务院负责综合管理的部门，不推定公布期限。"
    [.periodicThirdParty, .publicResults]

@[legal_model] def centralTerms : LegalModel.EnumerationMapping central :=
  central.mapSingleExplicit
    "国务院负责中小企业促进工作综合管理的部门应当委托第三方机构定期开展中小企业发展环境评估，并向社会公布"
    [.periodicThirdParty, .publicResults]

@[norm_projection] def centralProjection : LegalModel.EnumerationProjection central :=
  centralTerms.statement .duty "国务院负责中小企业促进工作综合管理的部门"
    (decode := centralTerms.decodeExact
      "委托第三方机构定期开展中小企业发展环境评估，并向社会公布"
      "国务院负责中小企业促进工作综合管理的部门应当委托第三方机构定期开展中小企业发展环境评估，并向社会公布")
    (proceduralTiming := some "定期")

@[legal_model] def localOption : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_033", "2017-09-01"⟩ 58 "2"
    "地方各级人民政府可以根据实际情况委托第三方机构开展中小企业发展环境评估。").literalModel
    "地方可根据实际情况委托第三方评估。"
    "不移入中央的定期要求。"
    [.discretionaryThirdParty]

@[legal_model] def localTerms : LegalModel.EnumerationMapping localOption :=
  localOption.mapSingleExplicit
    "地方各级人民政府可以根据实际情况委托第三方机构开展中小企业发展环境评估"
    [.discretionaryThirdParty]

@[norm_projection] def localProjection : LegalModel.EnumerationProjection localOption :=
  localTerms.statement .permission "地方各级人民政府"
    (decode := localTerms.decodeExact
      "根据实际情况委托第三方机构开展中小企业发展环境评估"
      "地方各级人民政府可以根据实际情况委托第三方机构开展中小企业发展环境评估")

@[legal_model] def evaluation : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_033", "2017-09-01"⟩ 59 "1"
    "县级以上人民政府应当定期组织开展对中小企业发展专项资金、中小企业发展基金使用效果的企业评价、社会评价和资金使用动态评估，并将评价和评估情况及时向社会公布，接受社会监督。").literalModel
    "每类资金均核三种定期评价评估、及时公布和接受监督。"
    "同一报告可覆盖多项，未规定分开出具。"
    [.periodicEnterprise, .periodicSocial, .periodicDynamic, .timelyResults, .publicScrutiny]

@[legal_model] def evaluationTerms : LegalModel.EnumerationMapping evaluation :=
  evaluation.mapSingleExplicit
    "县级以上人民政府应当定期组织开展对中小企业发展专项资金、中小企业发展基金使用效果的企业评价、社会评价和资金使用动态评估，并将评价和评估情况及时向社会公布，接受社会监督"
    [.periodicEnterprise, .periodicSocial, .periodicDynamic, .timelyResults, .publicScrutiny]

@[norm_projection] def evaluationProjection : LegalModel.EnumerationProjection evaluation :=
  evaluationTerms.statement .duty "县级以上人民政府"
    (decode := evaluationTerms.decodeExact
      "定期组织开展对中小企业发展专项资金、中小企业发展基金使用效果的企业评价、社会评价和资金使用动态评估，并将评价和评估情况及时向社会公布，接受社会监督"
      "县级以上人民政府应当定期组织开展对中小企业发展专项资金、中小企业发展基金使用效果的企业评价、社会评价和资金使用动态评估，并将评价和评估情况及时向社会公布，接受社会监督")
    (proceduralTiming := some "定期")

@[legal_model] def oversight : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_033", "2017-09-01"⟩ 59 "2"
    "县级以上人民政府有关部门在各自职责范围内，对中小企业发展专项资金、中小企业发展基金的管理和使用情况进行监督").literalModel
    "职责内监督同时涉及管理和使用。"
    "无需先认定违法行为。"
    [.managementReview, .useReview]

@[legal_model] def oversightTerms : LegalModel.EnumerationMapping oversight :=
  oversight.mapSingleExplicit
    "县级以上人民政府有关部门在各自职责范围内，对中小企业发展专项资金、中小企业发展基金的管理和使用情况进行监督"
    [.managementReview, .useReview]

@[norm_projection] def oversightProjection : LegalModel.EnumerationProjection oversight :=
  oversightTerms.statement .duty "县级以上人民政府有关部门"
    (decode := oversightTerms.decodeExact
      "在各自职责范围内，对中小企业发展专项资金、中小企业发展基金的管理和使用情况进行监督"
      "县级以上人民政府有关部门在各自职责范围内，对中小企业发展专项资金、中小企业发展基金的管理和使用情况进行监督")

@[legal_model] def response : LegalModel (List Requirement) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_033", "2017-09-01"⟩ 59 "2"
    "对截留、挤占、挪用、侵占、贪污中小企业发展专项资金、中小企业发展基金等行为依法进行查处，并对直接负责的主管人员和其他直接责任人员依法给予处分；构成犯罪的，依法追究刑事责任。").literalModel
    "查处、直接责任人员处分和构成犯罪时依法追究刑事责任分别判断。"
    "承接本款前段主体和职责范围，刑责不由该部门自行裁判。"
    [.investigation, .disciplineDirect, .criminalIfCrime]

@[legal_model] def responseTerms : LegalModel.EnumerationMapping response :=
  response.mapSingleExplicit
    "对截留、挤占、挪用、侵占、贪污中小企业发展专项资金、中小企业发展基金等行为依法进行查处，并对直接负责的主管人员和其他直接责任人员依法给予处分；构成犯罪的，依法追究刑事责任"
    [.investigation, .disciplineDirect, .criminalIfCrime]

@[norm_projection] def responseProjection : LegalModel.EnumerationProjection response :=
  responseTerms.statement .penalty "县级以上人民政府有关部门"
    (decode := responseTerms.decodeExact
      "对截留、挤占、挪用、侵占、贪污中小企业发展专项资金、中小企业发展基金等行为依法进行查处，并对直接负责的主管人员和其他直接责任人员依法给予处分；构成犯罪的，依法追究刑事责任"
      "对截留、挤占、挪用、侵占、贪污中小企业发展专项资金、中小企业发展基金等行为依法进行查处，并对直接负责的主管人员和其他直接责任人员依法给予处分；构成犯罪的，依法追究刑事责任")
    (prerequisites := ["截留、挤占、挪用、侵占、贪污等行为"])

@[legal_model] def localBodies : LegalModel (List OrgType) :=
  localOption.withExpected [localGovernmentType] "地方政府不限县级以上。"

@[legal_model] def localNames : LegalModel.EnumerationMapping localBodies :=
  localBodies.mapSingle "地方各级人民政府"

@[legal_model, legal_organization_use] def localRefs : OrganizationReferences localNames :=
  ⟨fun t => some (.organizationType t)⟩

/-- 按县级门槛区分政府层级，未知层级保留未定。 -/
@[legal_model, legal_non_action] inductive Tier where
  | belowCounty | county | higher | pending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "已查明低于本款层级下限的反例"] Tier.belowCounty
attribute [legal_auxiliary "政府层级证据未齐"] Tier.pending

@[legal_model] def coveredTiers : LegalModel (List Tier) :=
  evaluation.withExpected [.county, .higher] "县级以上涵盖本级与更高层级。"

@[legal_model] def tierNames : LegalModel.EnumerationMapping coveredTiers :=
  coveredTiers.mapSingle "县级以上人民政府"

@[legal_model] def threshold : LegalModel (Tier → FactStatus) :=
  evaluation.withExpected (fun
    | .belowCounty => .negated
    | .county | .higher => .established
    | .pending => .undetermined)
    "县级以上包括县级。" "只判断本条政府层级门槛。"

@[legal_model, legal_non_action] inductive Funding where
  | special | developmentFund
  deriving DecidableEq, Repr

@[legal_model] def funds : LegalModel (List Funding) :=
  evaluation.withExpected [.special, .developmentFund] "专项资金与发展基金均在评价范围内。"

@[legal_model] def fundNames : LegalModel.EnumerationMapping funds :=
  funds.mapEntries [("中小企业发展专项资金", [.special]), ("中小企业发展基金", [.developmentFund])]

/-- 对已识别的国务院主管部门查一个周期，证据按规范内容提供。 -/
@[legal_model] def centralComplete : LegalModel ((Requirement → FactStatus) → FactStatus) :=
  central.withExpected (fun evidence => FactStatus.all (central.expected.map evidence))
    "仅已委托第三方定期评估不足以证明已完成公开义务。"

theorem central_complete_iff (e : Requirement → FactStatus) :
    centralComplete.expected e = .established ↔
      e .periodicThirdParty = .established ∧ e .publicResults = .established := by
  simp [centralComplete, central, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_established, FactStatus.and_eq_established_iff,
    LawSource.SourceText.literalModel, LegalModel.literal]

theorem central_incomplete_iff (e : Requirement → FactStatus) :
    centralComplete.expected e = .negated ↔
      e .periodicThirdParty = .negated ∨ e .publicResults = .negated := by
  change FactStatus.and (e .periodicThirdParty) (FactStatus.and (e .publicResults) .established) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff]

/-- 对已核实的地方政府，分别查询按实际情况委托的依据和资金评价义务。 -/
@[legal_model] structure LocalResult where
  mayCommission : FactStatus
  mustEvaluate : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def localReview : LegalModel (Tier → FactStatus → LocalResult) :=
  ⟨{ localOption.reading with
     supporting := [⟨evaluation.reading.source, .relatedProvision, "地方政府另核资金评价义务。"⟩]
     conclusion := "委托权限看实际情况，资金评价义务看层级。"
     scopeNote := "限已识别的地方政府及有待评价资金，否定仅排除所查依据。"
     externalFacts := ["地方政府层级，拟委托第三方评估是否符合实际情况。"] },
   fun tier fits => ⟨fits, threshold.expected tier⟩⟩

theorem local_choice_boundary (fits : FactStatus) :
    localReview.expected .belowCounty fits = ⟨fits, .negated⟩ ∧
    localReview.expected .county fits = ⟨fits, .established⟩ ∧
    localReview.expected .higher fits = ⟨fits, .established⟩ ∧
    localReview.expected .pending fits = ⟨fits, .undetermined⟩ :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- 每项证据均针对所查资金。三类评价证据包含定期组织要求，公开证据包含及时性。 -/
@[legal_model] def fundComplete :
    LegalModel ((Funding → Requirement → FactStatus) → Funding → FactStatus) :=
  evaluation.withExpected (fun e f => FactStatus.all (evaluation.expected.map (e f)))
    "逐类核查各项要件，其他资金的履行不能抵充。" "仅在相应资金存在且义务适用时核履行。"

theorem fund_complete_iff (e : Funding → Requirement → FactStatus) (f : Funding) :
    fundComplete.expected e f = .established ↔
      e f .periodicEnterprise = .established ∧ e f .periodicSocial = .established ∧
      e f .periodicDynamic = .established ∧ e f .timelyResults = .established ∧
      e f .publicScrutiny = .established := by
  simp [fundComplete, evaluation, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_established, FactStatus.and_eq_established_iff,
    LawSource.SourceText.literalModel, LegalModel.literal]

theorem missing_component (e : Funding → Requirement → FactStatus) (f : Funding) :
    fundComplete.expected e f = .negated ↔
      ∃ r ∈ evaluation.expected, e f r = .negated := by
  change FactStatus.all (evaluation.expected.map (e f)) = .negated ↔ _
  rw [FactStatus.all_eq_negated_iff]
  simp

/-- 两类资金都存在时合查，两类中任一项缺失均阻却整体齐备。 -/
@[legal_model] def bothComplete :
    LegalModel ((Funding → Requirement → FactStatus) → FactStatus) :=
  evaluation.withExpected (fun e => FactStatus.all (funds.expected.map (fundComplete.expected e)))
    "两类资金均有待评价的使用效果时合查。" "不预设所有地方均设有发展基金。"

theorem both_complete_iff (e : Funding → Requirement → FactStatus) :
    bothComplete.expected e = .established ↔
      ∀ f, fundComplete.expected e f = .established := by
  change FactStatus.all (funds.expected.map (fundComplete.expected e)) = .established ↔ _
  rw [FactStatus.all_eq_established_iff]
  constructor
  · intro h f
    apply h
    apply List.mem_map_of_mem
    cases f <;> decide
  · intro h x hx
    obtain ⟨f, _, rfl⟩ := List.mem_map.mp hx
    exact h f

theorem both_incomplete_iff (e : Funding → Requirement → FactStatus) :
    bothComplete.expected e = .negated ↔
      ∃ f, ∃ r ∈ evaluation.expected, e f r = .negated := by
  change FactStatus.all (funds.expected.map (fundComplete.expected e)) = .negated ↔ _
  rw [FactStatus.all_eq_negated_iff]
  constructor
  · rintro ⟨x, hx, rfl⟩
    obtain ⟨f, _, hf⟩ := List.mem_map.mp hx
    exact ⟨f, (missing_component e f).mp hf⟩
  · rintro ⟨f, h⟩
    exact ⟨_, List.mem_map_of_mem (a := f) (by cases f <;> decide),
      (missing_component e f).mpr h⟩

/-- 每次限一类资金、一个有关部门。未确认职责时不评价其履行。 -/
@[legal_model] def reviewComplete :
    LegalModel (Tier → FactStatus → (Requirement → FactStatus) → FactStatus) :=
  oversight.withExpected (fun tier withinScope e =>
    if (threshold.expected tier).and withinScope = .established then
      FactStatus.all (oversight.expected.map e)
    else .undetermined)
    "管理监督和使用监督均须核实。" "只核职责范围已经确认的县级以上政府有关部门。"

theorem review_complete_iff (t : Tier) (s : FactStatus) (e : Requirement → FactStatus) :
    reviewComplete.expected t s e = .established ↔
      (threshold.expected t = .established ∧ s = .established) ∧
      e .managementReview = .established ∧ e .useReview = .established := by
  simp [reviewComplete, oversight, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_established, FactStatus.and_eq_established_iff,
    LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> simp_all [FactStatus.and_eq_established_iff]

theorem review_incomplete_iff (t : Tier) (s : FactStatus) (e : Requirement → FactStatus) :
    reviewComplete.expected t s e = .negated ↔
      (threshold.expected t = .established ∧ s = .established) ∧
      (e .managementReview = .negated ∨ e .useReview = .negated) := by
  simp [reviewComplete, oversight, LegalModel.withExpected, FactStatus.all,
    FactStatus.and_eq_established_iff,
    LawSource.SourceText.literalModel, LegalModel.literal]
  split <;> simp_all [FactStatus.and_eq_negated_iff]

/-- 对所涉资金行为的外部定性。“等”留下开放分支。 -/
@[legal_model, legal_non_action] inductive Finding where
  | listed | otherCovered | excluded | pending
  deriving DecidableEq, Repr

@[legal_model, legal_non_action] inductive Responsibility where
  | directSupervisor | otherDirect | neither | pending
  deriving DecidableEq, Repr

attribute [legal_auxiliary "经核实不属于本款查处范围的行为"] Finding.excluded
attribute [legal_auxiliary "所涉行为是否属于本款尚待认定"] Finding.pending
attribute [legal_auxiliary "经核实不属任一直接责任人员类别"] Responsibility.neither
attribute [legal_auxiliary "个人直接责任尚未核实"] Responsibility.pending

@[legal_model] def coveredFindings : LegalModel (List Finding) :=
  response.withExpected [.listed, .otherCovered]
    "区分明列行为和经另行认定属于等行为的情形。"

@[legal_model] def findingNames : LegalModel.EnumerationMapping coveredFindings :=
  coveredFindings.mapEntries
    [("截留、挤占、挪用、侵占、贪污", [.listed]), ("等行为", [.otherCovered])]

@[legal_model] def directRoles : LegalModel (List Responsibility) :=
  response.withExpected [.directSupervisor, .otherDirect] "两类人员均须有直接责任。"

@[legal_model] def roleNames : LegalModel.EnumerationMapping directRoles :=
  directRoles.mapEntries
    [("直接负责的主管人员", [.directSupervisor]), ("其他直接责任人员", [.otherDirect])]

@[legal_model] structure Consequences where
  investigate : FactStatus
  discipline : FactStatus
  pursueCriminal : FactStatus
  deriving DecidableEq, Repr

/-- 前两项针对所查部门及待处分人员，末项针对行为的刑责追究条件。 -/
@[legal_model] def consequences :
    LegalModel (Tier → FactStatus → Finding → Responsibility → FactStatus → Consequences) :=
  ⟨{ response.reading with
     supporting := [⟨oversight.reading.source, .relatedProvision, "同款有关部门及职责范围。"⟩]
     conclusion := "职责内查处不以犯罪为前提，处分另查直接责任，刑责独立核对是否构成犯罪。"
     scopeNote := "只判断各路径的触发条件，不认定罪名、处分种类、刑罚或追诉机关。"
     externalFacts := ["政府层级、部门职责、涉及两类资金之一的行为定性、个人直接责任和犯罪认定。"] },
   fun tier withinScope finding role crime =>
     let covered : FactStatus := match finding with
       | .listed | .otherCovered => .established
       | .excluded => .negated
       | .pending => .undetermined
     let direct : FactStatus := match role with
       | .directSupervisor | .otherDirect => .established
       | .neither => .negated
       | .pending => .undetermined
     let investigate := ((threshold.expected tier).and withinScope).and covered
     ⟨investigate, investigate.and direct, covered.and crime⟩⟩

theorem investigate_iff (t : Tier) (s crime : FactStatus) (f : Finding) (r : Responsibility) :
    (consequences.expected t s f r crime).investigate = .established ↔
      (t = .county ∨ t = .higher) ∧ s = .established ∧
        (f = .listed ∨ f = .otherCovered) := by
  cases t <;> cases f <;> simp [consequences, threshold, LegalModel.withExpected,
    FactStatus.and_eq_established_iff]

theorem discipline_iff (t : Tier) (s crime : FactStatus) (f : Finding) (r : Responsibility) :
    (consequences.expected t s f r crime).discipline = .established ↔
      (consequences.expected t s f r crime).investigate = .established ∧
        (r = .directSupervisor ∨ r = .otherDirect) := by
  cases r <;> simp [consequences, FactStatus.and_eq_established_iff]

theorem consequences_negated_iff (t : Tier) (s crime : FactStatus) (f : Finding)
    (r : Responsibility) :
    let c := consequences.expected t s f r crime
    (c.investigate = .negated ↔ (t = .belowCounty ∨ s = .negated) ∨ f = .excluded) ∧
    (c.discipline = .negated ↔ c.investigate = .negated ∨ r = .neither) ∧
    (c.pursueCriminal = .negated ↔ f = .excluded ∨ crime = .negated) := by
  cases t <;> cases f <;> cases r <;>
    simp [consequences, threshold, LegalModel.withExpected, FactStatus.and_eq_negated_iff]

theorem unresolved_direct (t : Tier) (s crime : FactStatus) (f : Finding)
    (h : (consequences.expected t s f .pending crime).investigate = .established) :
    (consequences.expected t s f .pending crime).discipline = .undetermined := by
  change ((consequences.expected t s f .pending crime).investigate.and .undetermined) = _
  rw [h]
  rfl

theorem criminal_boundary (t : Tier) (s crime : FactStatus) (r : Responsibility) :
    (consequences.expected t s .listed r crime).pursueCriminal = crime ∧
    (consequences.expected t s .otherCovered r crime).pursueCriminal = crime ∧
    (consequences.expected t s .excluded r crime).pursueCriminal = .negated ∧
    (consequences.expected t s .pending r .established).pursueCriminal = .undetermined := by
  cases crime <;> exact ⟨rfl, rfl, rfl, rfl⟩

example : localReview.expected .county .negated = ⟨.negated, .established⟩ := by decide

example : localReview.expected .county .undetermined = ⟨.undetermined, .established⟩ := by decide

example : centralComplete.expected (fun
    | .periodicThirdParty => .established
    | _ => .negated) = .negated := by decide

example : bothComplete.expected (fun _ _ => .established) = .established := by decide

example : bothComplete.expected (fun f r =>
    if f = .developmentFund ∧ r = .periodicSocial then .negated else .established) =
    .negated := by decide

example : bothComplete.expected (fun f r =>
    if f = .special ∧ r = .timelyResults then .undetermined else .established) =
    .undetermined := by decide

example : reviewComplete.expected .county .undetermined (fun _ => .negated) =
    .undetermined := by decide

example : consequences.expected .county .established .listed .otherDirect .negated =
    ⟨.established, .established, .negated⟩ := by decide

example : consequences.expected .higher .negated .otherCovered .directSupervisor .established =
    ⟨.negated, .negated, .established⟩ := by decide

example : consequences.expected .county .established .pending .neither .undetermined =
    ⟨.undetermined, .negated, .undetermined⟩ := by decide

example : consequences.expected .county .established .pending .otherDirect .undetermined =
    ⟨.undetermined, .undetermined, .undetermined⟩ := by decide

example : reviewComplete.expected .county .established (fun
    | .managementReview => .negated
    | _ => .undetermined) = .negated := by decide

end CnLaw.Semantics.Economic.SMESupport.AssessmentOversight
