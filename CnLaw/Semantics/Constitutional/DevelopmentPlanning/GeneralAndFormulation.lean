import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples

/-!
# 《中华人民共和国国家发展规划法》第一章总则与第二章编制（第1—15条）

本模块依据《中华人民共和国国家发展规划法》（2026年3月12日第十四届全国人民代表大会第四次会议通过，
自公布之日起施行；全国目录编号 `cn_02_056`），完整建模第一章总则（第1—6条）与第二章国家发展规划的编制（第7—15条），共 15 条：
- 第1条：立法目的与宪法依据；
- 第2条：四大适用工作环节（编制、审查和批准、实施、监督）与国家发展规划法定定义（国民经济和社会发展五年规划纲要及按需提出的远景目标）；
- 第3条：指导思想与核心治理要求（党的领导、以人民为中心、全过程人民民主、新发展理念、统筹发展和安全、市场决定性作用与更好发挥政府作用）；
- 第4条：国家发展规划作为政府五项职能重要依据（第1款）与以国家发展规划为统领、国土空间规划为基础、专项规划和区域规划为支撑的国家规划体系层次结构（第2款）；
- 第5条：制定和实施五项基本原则（第1款）与战略性、宏观性、政策性及科学化、民主化、法治化、规范化要求（第2款）；
- 第6条：实施组织协调与规划衔接、政策协同、监测评估、监督四大机制；
- 第7条：编制权责双层结构（依据党中央建议决策部署由国务院组织编制；国务院国家发展规划主管部门会同国家有关部门承担具体编制）；
- 第8条：国家发展规划五项法定必备主要内容（缺一即不完备）；
- 第9条：遵循自然规律、经济规律、社会发展规律及“五个相统筹/结合/贯通/协调/统一”；
- 第10条：编制前置前期研究义务与全局性、前瞻性、关键性、深层次重大问题四维研判；
- 第11条：要素支撑条件、资源环境承载能力、财政承受能力、重大风险防范四因素统筹、政府中长期支出事项管理及多角度论证与多方案比选；
- 第12条：顶层设计与问计于民相统一、公开征集意见建议与广泛听取人民群众、企业事业单位、社会各方面意见；
- 第13条：专家咨询论证制度与论证报告形成（第1款），以及专家客观公正科学严谨履职与国家秘密/工作秘密保密双轨义务（第2款）；
- 第14条：现代信息技术手段创新与高等学校、科研机构、智库、行业协会等四类辅助支持机构；
- 第15条：草案起草、报请党中央与国务院审议程序（第1款），以及报送草案时强制附送论证报告等相关材料要件（第2款）。

## 建模口径与边界
- 所有条文引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/国家发展规划法`），版本标识为 `"2026-03-12"`。
- 全部事实输入采用 `FactStatus` 三值逻辑（`.established` / `.negated` / `.undetermined`），未查明事实绝不静默折叠为否定。
-/

namespace CnLaw.Semantics.Constitutional.DevelopmentPlanning.GeneralAndFormulation

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)

/-! ## 第1条：立法目的与宪法依据 -/

/-- 第1条明列的四项核心立法目的。 -/
@[legal_model, legal_non_action] inductive Art1Purpose where
  | standardizeFormulation
  | safeguardImplementation
  | strengthenStrategicGuidance
  | improveMacroGovernance
  deriving DecidableEq, Repr

@[legal_model] def art1Purposes : LegalModel (List Art1Purpose) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 1, "1"⟩,
     "为了规范国家发展规划的制定和保障国家发展规划的实施，强化国家发展规划战略导向作用，完善宏观经济治理体系，推动高质量发展，推进国家治理体系和治理能力现代化，全面建设社会主义现代化国家，根据宪法，制定本法。"⟩
    "第1条确立规范制定、保障实施、强化战略导向、完善宏观经济治理体系等立法目的，并以宪法为制定依据。"
    "仅刻画第1条立法目的与宪法依据对齐结构，不替代合宪性审查结论。"
    [.standardizeFormulation, .safeguardImplementation,
      .strengthenStrategicGuidance, .improveMacroGovernance]
    (externalFacts := ["相关制度安排是否具有宪法依据并契合第1条所列立法目的。"])

@[legal_model] def art1PurposesMapping : LegalModel.EnumerationMapping art1Purposes :=
  art1Purposes.mapAtoms
    [("规范国家发展规划的制定", .standardizeFormulation),
     ("保障国家发展规划的实施", .safeguardImplementation),
     ("强化国家发展规划战略导向作用", .strengthenStrategicGuidance),
     ("完善宏观经济治理体系", .improveMacroGovernance)]

/-- 第1条核验输入。 -/
@[legal_model] structure Art1Facts where
  groundedInConstitution : FactStatus
  purposeServed : Art1Purpose → FactStatus

/-- 判定规划制度安排是否具备宪法依据并全面契合第1条四项立法目的。 -/
@[legal_model] def evalArt1 (f : Art1Facts) : FactStatus :=
  f.groundedInConstitution.and (FactStatus.all (art1Purposes.expected.map f.purposeServed))

@[legal_model] def art1Model : LegalModel (Art1Facts → FactStatus) :=
  art1Purposes.withExpected evalArt1
    (conclusion := "须同时满足根据宪法制定及契合全部四项核心立法目的。")

/-- 全称性质：第1条立法目的对齐三值完整刻画。 -/
theorem art1_purpose_iff (f : Art1Facts) :
    (art1Model.expected f = .established ↔
      f.groundedInConstitution = .established ∧
      (∀ p : Art1Purpose, f.purposeServed p = .established)) ∧
    (art1Model.expected f = .negated ↔
      f.groundedInConstitution = .negated ∨
      (∃ p : Art1Purpose, f.purposeServed p = .negated)) := by
  constructor
  · change evalArt1 f = .established ↔ _
    simp only [evalArt1, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art1Purposes, LegalModel.literal]
    constructor
    · rintro ⟨hc, hall⟩
      refine ⟨hc, fun p => hall (f.purposeServed p) (List.mem_map.mpr ⟨p, ?_, rfl⟩)⟩
      cases p <;> decide
    · rintro ⟨hc, hall⟩
      refine ⟨hc, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨p, _, rfl⟩
      exact hall p
  · change evalArt1 f = .negated ↔ _
    simp only [evalArt1, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art1Purposes, LegalModel.literal]
    constructor
    · rintro (hc | ⟨x, hx, hxn⟩)
      · exact Or.inl hc
      · rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact Or.inr ⟨p, hxn⟩
    · rintro (hc | ⟨p, hp⟩)
      · exact Or.inl hc
      · refine Or.inr ⟨f.purposeServed p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩
        cases p <;> decide

/-! ## 第2条：适用范围与国家发展规划法定定义 -/

/-- 第2条第1款明列本法适用的国家发展规划四大生命周期工作环节。 -/
@[legal_model, legal_non_action] inductive PlanningStage where
  | formulation
  | reviewAndApproval
  | implementation
  | supervision
  deriving DecidableEq, Repr

@[legal_model] def art2Stages : LegalModel (List PlanningStage) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 2, "1"⟩,
     "国家发展规划的编制、审查和批准、实施及其监督等工作，适用本法。"⟩
    "本法适用于国家发展规划的编制、审查和批准、实施及其监督四大工作环节。"
    "须结合第2条第2款“国家发展规划”法定定义判断本法直接适用范围；地方五年规划纲要参照执行另见第36条第3款。"
    [.formulation, .reviewAndApproval, .implementation, .supervision]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 2, "2"⟩,
       "本法所称国家发展规划，是指中华人民共和国国民经济和社会发展五年规划纲要，包括根据需要提出的远景目标。"⟩
      "第2条第2款界定“国家发展规划”法定外延为国民经济和社会发展五年规划纲要及按需提出的远景目标。"])
    (externalFacts := ["对象是否属于国民经济和社会发展五年规划纲要（含或不含按需提出的远景目标），以及工作环节类型。"])

@[legal_model] def art2StagesMapping : LegalModel.EnumerationMapping art2Stages :=
  art2Stages.mapAtoms
    [("编制", .formulation),
     ("审查和批准", .reviewAndApproval),
     ("实施", .implementation),
     ("监督", .supervision)]

/-- 第2条适用范围与法定定义评估输入。 -/
@[legal_model] structure Art2Facts where
  isNationalFiveYearOutline : FactStatus
  includesLongRangeVisionAsNeeded : FactStatus
  stage : PlanningStage

/-- 第2条适用范围评估结果：区分“本法直接适用”与“规划纲要包含按需提出的远景目标”。 -/
@[legal_model] structure Art2Outcome where
  governedByThisLaw : FactStatus
  includesLongRangeVision : FactStatus
  deriving DecidableEq, Repr

/-- 判定一项规划工作是否直接落入第2条本法适用范围：须为国民经济和社会发展五年规划纲要且处于法定四环节之一，无论是否附带按需提出的远景目标均适用本法；非五年规划纲要不直接适用本法（不排除第36条参照执行）。 -/
@[legal_model] def evalArt2Scope (f : Art2Facts) : Art2Outcome :=
  let stageCovered := FactStatus.ofBool (art2Stages.expected.contains f.stage)
  { governedByThisLaw := f.isNationalFiveYearOutline.and stageCovered
    includesLongRangeVision := f.isNationalFiveYearOutline.and f.includesLongRangeVisionAsNeeded }

@[legal_model] def art2ScopeModel : LegalModel (Art2Facts → Art2Outcome) :=
  art2Stages.withExpected evalArt2Scope
    (conclusion := "国民经济和社会发展五年规划纲要（不论是否根据需要提出远景目标）在法定四大环节中均直接适用本法；远景目标系按需包含项而非强制前提。")

/-- 全称性质：第2条全输出三值完整刻画（直接适用全值等式，以及包含按需远景目标的成立与否定充要条件）。 -/
theorem art2_scope_five_year_outline_iff (f : Art2Facts) :
    ((art2ScopeModel.expected f).governedByThisLaw = f.isNationalFiveYearOutline) ∧
    ((art2ScopeModel.expected f).includesLongRangeVision = .established ↔
      f.isNationalFiveYearOutline = .established ∧
      f.includesLongRangeVisionAsNeeded = .established) ∧
    ((art2ScopeModel.expected f).includesLongRangeVision = .negated ↔
      f.isNationalFiveYearOutline = .negated ∨
      f.includesLongRangeVisionAsNeeded = .negated) := by
  refine ⟨?_, ?_, ?_⟩
  · change f.isNationalFiveYearOutline.and (FactStatus.ofBool (art2Stages.expected.contains f.stage)) =
      f.isNationalFiveYearOutline
    cases hst : f.stage <;> cases ho : f.isNationalFiveYearOutline <;> decide
  · change f.isNationalFiveYearOutline.and f.includesLongRangeVisionAsNeeded = .established ↔ _
    exact FactStatus.and_eq_established_iff _ _
  · change f.isNationalFiveYearOutline.and f.includesLongRangeVisionAsNeeded = .negated ↔ _
    exact factAnd_eq_negated_iff _ _

/-! ## 第3条：指导思想与核心治理要求 -/

/-- 第3条明列的国家发展规划工作六项核心治理要素。 -/
@[legal_model, legal_non_action] inductive Art3GovernanceElement where
  | partyLeadership
  | peopleCenteredDevelopment
  | wholeProcessPeoplesDemocracy
  | newDevelopmentPhilosophy
  | coordinateDevelopmentAndSecurity
  | marketDecisiveAndBetterGovernment
  deriving DecidableEq, Repr

@[legal_model] def art3Elements : LegalModel (List Art3GovernanceElement) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 3, "1"⟩,
     "国家发展规划工作坚持中国共产党的领导，坚持以习近平新时代中国特色社会主义思想为指导，全面贯彻落实党的路线方针政策和党中央决策部署，坚持以人民为中心的发展思想，践行全过程人民民主，坚持完整准确全面贯彻新发展理念，着力推动高质量发展，统筹发展和安全，全面深化改革，构建高水平社会主义市场经济体制，充分发挥市场在资源配置中的决定性作用，更好发挥政府作用，以中国式现代化全面推进中华民族伟大复兴。"⟩
    "第3条要求国家发展规划工作全面落实党的领导、以人民为中心、全过程人民民主、新发展理念、统筹发展和安全、市场决定性作用与更好发挥政府作用六项核心治理要素。"
    "仅刻画第3条指导思想与核心治理要素的合取结构。"
    [.partyLeadership, .peopleCenteredDevelopment, .wholeProcessPeoplesDemocracy,
      .newDevelopmentPhilosophy, .coordinateDevelopmentAndSecurity, .marketDecisiveAndBetterGovernment]
    (externalFacts := ["国家发展规划工作是否全面贯彻第3条所列全部核心治理要求。"])

@[legal_model] def art3ElementsMapping : LegalModel.EnumerationMapping art3Elements :=
  art3Elements.mapAtoms
    [("中国共产党的领导", .partyLeadership),
     ("以人民为中心的发展思想", .peopleCenteredDevelopment),
     ("全过程人民民主", .wholeProcessPeoplesDemocracy),
     ("完整准确全面贯彻新发展理念", .newDevelopmentPhilosophy),
     ("统筹发展和安全", .coordinateDevelopmentAndSecurity),
     ("充分发挥市场在资源配置中的决定性作用，更好发挥政府作用", .marketDecisiveAndBetterGovernment)]

/-- 判定国家发展规划工作是否全面满足第3条六项核心治理要素。 -/
@[legal_model] def evalArt3 (met : Art3GovernanceElement → FactStatus) : FactStatus :=
  FactStatus.all (art3Elements.expected.map met)

@[legal_model] def art3Model : LegalModel ((Art3GovernanceElement → FactStatus) → FactStatus) :=
  art3Elements.withExpected evalArt3
    (conclusion := "六项核心治理要素须同时落实，缺一即不完备。")

/-- 全称性质：第3条核心治理要求三值完整刻画。 -/
theorem art3_guidance_iff (f : Art3GovernanceElement → FactStatus) :
    (art3Model.expected f = .established ↔ ∀ e : Art3GovernanceElement, f e = .established) ∧
    (art3Model.expected f = .negated ↔ ∃ e : Art3GovernanceElement, f e = .negated) := by
  constructor
  · change FactStatus.all (art3Elements.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art3Elements, LegalModel.literal]
    constructor
    · intro h e; exact h (f e) (List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact h e
  · change FactStatus.all (art3Elements.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art3Elements, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact ⟨e, hxn⟩
    · rintro ⟨e, he⟩; exact ⟨f e, List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩, he⟩

/-! ## 第4条：政府五项职能依据与四类国家规划体系分层定位 -/

/-- 第4条第1款明列以国家发展规划为重要依据的五项政府职能。 -/
@[legal_model, legal_non_action] inductive Art4GovFunction where
  | economicRegulation
  | marketSupervision
  | socialManagement
  | publicService
  | ecoEnvProtection
  deriving DecidableEq, Repr

/-- 第4条第2款明列的国家规划体系四类规划及其法定分层定位。 -/
@[legal_model, legal_non_action] inductive NationalPlanTier where
  | nationalDevelopmentPlan -- 统领
  | territorialSpatialPlan  -- 基础
  | specialPlan             -- 支撑
  | regionalPlan            -- 支撑
  deriving DecidableEq, Repr

/-- 第4条第2款明列的三级体系功能定位。 -/
@[legal_model, legal_non_action] inductive PlanSystemRole where
  | overarchingLead -- 统领
  | foundation      -- 基础
  | support         -- 支撑
  deriving DecidableEq, Repr

@[legal_model] def art4Functions : LegalModel (List Art4GovFunction) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 4, "1"⟩,
     "国家发展规划是社会主义现代化战略在规划期内的阶段性部署和安排，主要阐明国家战略意图、明确政府工作重点、引导规范社会主体行为，是规划期内经济社会发展的蓝图和行动纲领，是政府履行经济调节、市场监管、社会管理、公共服务、生态环境保护等职能的重要依据，是其他各级各类规划的总遵循。"⟩
    "第4条第1款明确国家发展规划是政府履行经济调节、市场监管、社会管理、公共服务、生态环境保护等职能的重要依据，是其他各级各类规划的总遵循。"
    "国家规划体系的分层结构见第4条第2款。"
    [.economicRegulation, .marketSupervision, .socialManagement, .publicService, .ecoEnvProtection]
    (externalFacts := ["政府履职或下位规划是否以国家发展规划为重要依据与总遵循。"])

@[legal_model] def art4FunctionsMapping : LegalModel.EnumerationMapping art4Functions :=
  art4Functions.mapAtoms
    [("经济调节", .economicRegulation),
     ("市场监管", .marketSupervision),
     ("社会管理", .socialManagement),
     ("公共服务", .publicService),
     ("生态环境保护", .ecoEnvProtection)]

@[legal_model] def art4PlanTiers : LegalModel (List NationalPlanTier) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 4, "2"⟩,
     "国家建立健全以国家发展规划为统领，以国土空间规划为基础，以专项规划、区域规划为支撑，由国家和地方规划共同组成，定位准确、边界清晰、功能互补、统一衔接的国家规划体系，形成规划合力。"⟩
    "第4条第2款确立“国家发展规划为统领、国土空间规划为基础、专项规划和区域规划为支撑”的法定规划体系层次。"
    "具体规划衔接与备案机制另见第24条与第36条。"
    [.nationalDevelopmentPlan, .territorialSpatialPlan, .specialPlan, .regionalPlan]
    (externalFacts := ["涉案规划所属法定类别。"])

@[legal_model] def art4PlanTiersMapping : LegalModel.EnumerationMapping art4PlanTiers :=
  art4PlanTiers.mapAtoms
    [("国家发展规划", .nationalDevelopmentPlan),
     ("国土空间规划", .territorialSpatialPlan),
     ("专项规划", .specialPlan),
     ("区域规划", .regionalPlan)]

@[legal_model] def art4Roles : LegalModel (List PlanSystemRole) :=
  art4PlanTiers.withExpected [.overarchingLead, .foundation, .support]
    (conclusion := "国家规划体系分为统领、基础、支撑三类法定定位。")

@[legal_model] def art4RolesMapping : LegalModel.EnumerationMapping art4Roles :=
  art4Roles.mapAtoms
    [("统领", .overarchingLead),
     ("基础", .foundation),
     ("支撑", .support)]

/-- 依据第4条第2款返回各类规划在国家规划体系中的法定定位。 -/
@[legal_model] def planSystemRoleOf : NationalPlanTier → PlanSystemRole
  | .nationalDevelopmentPlan => .overarchingLead
  | .territorialSpatialPlan => .foundation
  | .specialPlan => .support
  | .regionalPlan => .support

@[legal_model] def art4PlanRoleModel : LegalModel (NationalPlanTier → PlanSystemRole) :=
  art4PlanTiers.withExpected planSystemRoleOf
    (conclusion := "国家发展规划居唯一统领地位，国土空间规划居基础地位，专项规划与区域规划居支撑地位。")

/-- 全称性质：在四类规划中，仅国家发展规划具有“统领”定位，国土空间规划具有“基础”定位，专项与区域规划具有“支撑”定位。 -/
theorem art4_plan_hierarchy_unique_lead (t : NationalPlanTier) :
    (art4PlanRoleModel.expected t = .overarchingLead ↔ t = .nationalDevelopmentPlan) ∧
    (art4PlanRoleModel.expected t = .foundation ↔ t = .territorialSpatialPlan) ∧
    (art4PlanRoleModel.expected t = .support ↔ t = .specialPlan ∨ t = .regionalPlan) := by
  cases t <;> decide

/-! ## 第5条：制定与实施五项基本原则与“四化”水平 -/

/-- 第5条第1款明列的制定和实施国家发展规划五项基本原则。 -/
@[legal_model, legal_non_action] inductive Art5Principle where
  | centralPartyLeadership
  | proceedFromReality
  | nationwideChessboard
  | promoteDemocracy
  | statutoryPlanningPrinciple
  deriving DecidableEq, Repr

/-- 第5条第2款明列的规划编制“四化”水平维度。 -/
@[legal_model, legal_non_action] inductive Art5ModernizationDim where
  | scientific
  | democratic
  | ruleOfLaw
  | standardized
  deriving DecidableEq, Repr

@[legal_model] def art5Principles : LegalModel (List Art5Principle) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 5, "1"⟩,
     "制定和实施国家发展规划应当坚持党中央集中统一领导，坚持从实际出发，坚持全国一盘棋，坚持发扬民主、集思广益，坚持规划法定原则。"⟩
    "第5条第1款规定制定和实施国家发展规划须同时坚持党中央集中统一领导、从实际出发、全国一盘棋、发扬民主集思广益、规划法定五项原则。"
    "第2款进一步要求体现战略性、宏观性、政策性并提升科学化、民主化、法治化、规范化水平。"
    [.centralPartyLeadership, .proceedFromReality, .nationwideChessboard,
      .promoteDemocracy, .statutoryPlanningPrinciple]
    (externalFacts := ["第1款：制定与实施过程是否落实全部五项基本原则；第2款（仅适用于制定阶段）：是否体现战略性宏观性政策性、增强指导和约束功能及达到四化水平要求。"])

@[legal_model] def art5PrinciplesMapping : LegalModel.EnumerationMapping art5Principles :=
  art5Principles.mapAtoms
    [("党中央集中统一领导", .centralPartyLeadership),
     ("从实际出发", .proceedFromReality),
     ("全国一盘棋", .nationwideChessboard),
     ("发扬民主、集思广益", .promoteDemocracy),
     ("规划法定原则", .statutoryPlanningPrinciple)]

@[legal_model] def art5Dims : LegalModel (List Art5ModernizationDim) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 5, "2"⟩,
     "制定国家发展规划应当体现战略性、宏观性、政策性，增强指导和约束功能，提高规划编制的科学化、民主化、法治化、规范化水平。"⟩
    "第5条第2款专属于制定（编制）阶段，要求体现战略性、宏观性、政策性，增强指导和约束功能，并提高科学化、民主化、法治化、规范化四化水平。"
    "第2款要求仅约束制定阶段，不叠加于单纯实施阶段核验。"
    [.scientific, .democratic, .ruleOfLaw, .standardized]
    (externalFacts := ["规划制定阶段是否体现战略性宏观性政策性、增强指导和约束功能及达到四化水平要求。"])

@[legal_model] def art5DimsMapping : LegalModel.EnumerationMapping art5Dims :=
  art5Dims.mapAtoms
    [("科学化", .scientific),
     ("民主化", .democratic),
     ("法治化", .ruleOfLaw),
     ("规范化", .standardized)]

/-- 第5条双款评估输入：区分第1款制定与实施共通的五项基本原则，以及第2款制定专属的三性、增强指导和约束功能与“四化”水平。 -/
@[legal_model] structure Art5Facts where
  principleMet : Art5Principle → FactStatus
  reflectsStrategicMacroPolicy : FactStatus
  enhancesGuidanceAndConstraint : FactStatus
  dimImproved : Art5ModernizationDim → FactStatus

/-- 第5条双款分离评估结果：第1款共通五项原则独立输出（适用于制定与实施），第2款制定专属要求单独输出（不错误约束仅核实施的场景）。 -/
@[legal_model] structure Art5Outcome where
  formulationAndImplPrinciplesCompliant : FactStatus
  formulationSpecificCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 分别判定第5条第1款制定实施共通五项基本原则与第2款制定专属要求。 -/
@[legal_model] def evalArt5 (f : Art5Facts) : Art5Outcome :=
  { formulationAndImplPrinciplesCompliant :=
      FactStatus.all (art5Principles.expected.map f.principleMet)
    formulationSpecificCompliant :=
      f.reflectsStrategicMacroPolicy.and
        (f.enhancesGuidanceAndConstraint.and (FactStatus.all (art5Dims.expected.map f.dimImproved))) }

@[legal_model] def art5Model : LegalModel (Art5Facts → Art5Outcome) :=
  art5Principles.withExpected evalArt5
    (conclusion := "第1款五项基本原则适用于制定和实施全过程；第2款三性体现、增强指导和约束功能与四化水平专属于制定阶段，两项分开输出。")

/-- 全称性质：第5条第1款制定实施共通原则与第2款制定专属要求双输出三值完整充要刻画。 -/
theorem art5_principles_iff (f : Art5Facts) :
    ((art5Model.expected f).formulationAndImplPrinciplesCompliant = .established ↔
      (∀ p : Art5Principle, f.principleMet p = .established)) ∧
    ((art5Model.expected f).formulationAndImplPrinciplesCompliant = .negated ↔
      (∃ p : Art5Principle, f.principleMet p = .negated)) ∧
    ((art5Model.expected f).formulationSpecificCompliant = .established ↔
      f.reflectsStrategicMacroPolicy = .established ∧
      f.enhancesGuidanceAndConstraint = .established ∧
      (∀ d : Art5ModernizationDim, f.dimImproved d = .established)) ∧
    ((art5Model.expected f).formulationSpecificCompliant = .negated ↔
      f.reflectsStrategicMacroPolicy = .negated ∨
      f.enhancesGuidanceAndConstraint = .negated ∨
      (∃ d : Art5ModernizationDim, f.dimImproved d = .negated)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · change FactStatus.all (art5Principles.expected.map f.principleMet) = .established ↔ _
    simp only [FactStatus.all_eq_established_iff, art5Principles, LegalModel.literal]
    constructor
    · intro hp p
      exact hp (f.principleMet p) (List.mem_map.mpr ⟨p, by cases p <;> decide, rfl⟩)
    · intro hp x hx
      rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact hp p
  · change FactStatus.all (art5Principles.expected.map f.principleMet) = .negated ↔ _
    simp only [factAll_eq_negated_iff, art5Principles, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩
      rcases List.mem_map.mp hx with ⟨p, _, rfl⟩; exact ⟨p, hxn⟩
    · rintro ⟨p, hp⟩
      exact ⟨f.principleMet p, List.mem_map.mpr ⟨p, by cases p <;> decide, rfl⟩, hp⟩
  · change f.reflectsStrategicMacroPolicy.and
      (f.enhancesGuidanceAndConstraint.and (FactStatus.all (art5Dims.expected.map f.dimImproved))) = .established ↔ _
    simp only [FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art5Dims, LegalModel.literal]
    constructor
    · rintro ⟨hr, hg, hd⟩
      refine ⟨hr, hg, fun d => hd (f.dimImproved d) (List.mem_map.mpr ⟨d, ?_, rfl⟩)⟩
      cases d <;> decide
    · rintro ⟨hr, hg, hd⟩
      refine ⟨hr, hg, fun y hy => ?_⟩
      rcases List.mem_map.mp hy with ⟨d, _, rfl⟩; exact hd d
  · change f.reflectsStrategicMacroPolicy.and
      (f.enhancesGuidanceAndConstraint.and (FactStatus.all (art5Dims.expected.map f.dimImproved))) = .negated ↔ _
    simp only [factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art5Dims, LegalModel.literal]
    constructor
    · rintro (hr | hg | ⟨y, hy, hyn⟩)
      · exact Or.inl hr
      · exact Or.inr (Or.inl hg)
      · rcases List.mem_map.mp hy with ⟨d, _, rfl⟩; exact Or.inr (Or.inr ⟨d, hyn⟩)
    · rintro (hr | hg | ⟨d, hd⟩)
      · exact Or.inl hr
      · exact Or.inr (Or.inl hg)
      · refine Or.inr (Or.inr ⟨f.dimImproved d, List.mem_map.mpr ⟨d, ?_, rfl⟩, hd⟩)
        cases d <;> decide

/-! ## 第6条：实施保障四大机制 -/

/-- 第6条明列的国家发展规划实施保障四大机制。 -/
@[legal_model, legal_non_action] inductive Art6Mechanism where
  | planAlignment
  | policySynergy
  | monitoringAndEvaluation
  | supervision
  deriving DecidableEq, Repr

@[legal_model] def art6Mechanisms : LegalModel (List Art6Mechanism) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 6, "1"⟩,
     "国家加强对国家发展规划实施的组织协调，建立健全规划衔接、政策协同、监测评估和监督等机制，保障国家发展规划有效实施。"⟩
    "第6条要求建立健全规划衔接、政策协同、监测评估和监督四大实施保障机制。"
    "各项机制具体程序分别由第四章、第五章细化。"
    [.planAlignment, .policySynergy, .monitoringAndEvaluation, .supervision]
    (externalFacts := ["是否加强组织协调并健全全部四项机制。"])

@[legal_model] def art6MechanismsMapping : LegalModel.EnumerationMapping art6Mechanisms :=
  art6Mechanisms.mapAtoms
    [("规划衔接", .planAlignment),
     ("政策协同", .policySynergy),
     ("监测评估", .monitoringAndEvaluation),
     ("监督", .supervision)]

/-- 判定第6条组织协调与四大实施保障机制是否健全。 -/
@[legal_model] def evalArt6 (orgCoord : FactStatus) (mech : Art6Mechanism → FactStatus) : FactStatus :=
  orgCoord.and (FactStatus.all (art6Mechanisms.expected.map mech))

@[legal_model] def art6Model : LegalModel (FactStatus → (Art6Mechanism → FactStatus) → FactStatus) :=
  art6Mechanisms.withExpected evalArt6
    (conclusion := "须同时加强组织协调并建立健全规划衔接、政策协同、监测评估、监督全部四项机制。")

/-- 全称性质：第6条实施保障机制三值完整刻画。 -/
theorem art6_mechanisms_iff (oc : FactStatus) (m : Art6Mechanism → FactStatus) :
    (art6Model.expected oc m = .established ↔
      oc = .established ∧ (∀ k : Art6Mechanism, m k = .established)) ∧
    (art6Model.expected oc m = .negated ↔
      oc = .negated ∨ (∃ k : Art6Mechanism, m k = .negated)) := by
  constructor
  · change evalArt6 oc m = .established ↔ _
    simp only [evalArt6, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art6Mechanisms, LegalModel.literal]
    constructor
    · rintro ⟨ho, hall⟩
      refine ⟨ho, fun k => hall (m k) (List.mem_map.mpr ⟨k, ?_, rfl⟩)⟩
      cases k <;> decide
    · rintro ⟨ho, hall⟩
      refine ⟨ho, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨k, _, rfl⟩
      exact hall k
  · change evalArt6 oc m = .negated ↔ _
    simp only [evalArt6, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art6Mechanisms, LegalModel.literal]
    constructor
    · rintro (ho | ⟨x, hx, hxn⟩)
      · exact Or.inl ho
      · rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact Or.inr ⟨k, hxn⟩
    · rintro (ho | ⟨k, hk⟩)
      · exact Or.inl ho
      · refine Or.inr ⟨m k, List.mem_map.mpr ⟨k, ?_, rfl⟩, hk⟩
        cases k <;> decide

/-! ## 第7条：编制权责双层结构 -/

/-- 第7条区分的国家发展规划编制两层法定主体。 -/
@[legal_model, legal_non_action] inductive Art7DraftingRole where
  | stateCouncilOrganizer
  | competentDeptWithRelevantDepts
  deriving DecidableEq, Repr

@[legal_model] def art7Roles : LegalModel (List Art7DraftingRole) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 7, "1"⟩,
     "国家发展规划根据党中央关于制定国民经济和社会发展五年规划的建议和决策部署，由国务院组织编制。"⟩
    "第7条第1款规定国家发展规划须根据党中央建议和决策部署由国务院组织编制；第2款规定国务院国家发展规划主管部门会同国家有关部门承担具体编制工作。"
    "明确区分组织编制权（国务院）与具体编制职责（主管部门会同国家有关部门）。"
    [.stateCouncilOrganizer, .competentDeptWithRelevantDepts]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 7, "2"⟩,
       "国务院负责拟订国家发展规划的主管部门（以下称国务院国家发展规划主管部门）会同国家有关部门承担国家发展规划的具体编制工作。"⟩
      "第7条第2款界定“国务院国家发展规划主管部门”简称并规定其会同国家有关部门承担具体编制。"])
    (externalFacts := ["是否依据党中央建议和决策部署、是否由国务院组织编制、是否由主管部门会同国家有关部门承担具体编制。"])

@[legal_model] def art7RolesMapping : LegalModel.EnumerationMapping art7Roles :=
  art7Roles.mapAtoms
    [("由国务院组织编制", .stateCouncilOrganizer),
     ("国务院国家发展规划主管部门）会同国家有关部门承担国家发展规划的具体编制工作", .competentDeptWithRelevantDepts)]

/-- 第7条编制权责核验输入。 -/
@[legal_model] structure Art7Facts where
  basedOnPartyCentralProposals : FactStatus
  organizedByStateCouncil : FactStatus
  draftedByCompetentDeptJointly : FactStatus

/-- 判定国家发展规划编制启动与主责主体是否符合第7条双款要求。 -/
@[legal_model] def evalArt7 (f : Art7Facts) : FactStatus :=
  f.basedOnPartyCentralProposals.and
    (f.organizedByStateCouncil.and f.draftedByCompetentDeptJointly)

@[legal_model] def art7Model : LegalModel (Art7Facts → FactStatus) :=
  art7Roles.withExpected evalArt7
    (conclusion := "须同时满足根据党中央建议决策部署、由国务院组织编制以及由国务院国家发展规划主管部门会同国家有关部门承担具体编制。")

/-- 全称性质：第7条编制权责合规三值完整刻画。 -/
theorem art7_formulation_authority_iff (f : Art7Facts) :
    (art7Model.expected f = .established ↔
      f.basedOnPartyCentralProposals = .established ∧
      f.organizedByStateCouncil = .established ∧
      f.draftedByCompetentDeptJointly = .established) ∧
    (art7Model.expected f = .negated ↔
      f.basedOnPartyCentralProposals = .negated ∨
      f.organizedByStateCouncil = .negated ∨
      f.draftedByCompetentDeptJointly = .negated) := by
  constructor
  · change evalArt7 f = .established ↔ _
    simp [evalArt7, FactStatus.and_eq_established_iff]
  · change evalArt7 f = .negated ↔ _
    simp [evalArt7, factAnd_eq_negated_iff]

/-! ## 第8条：国家发展规划五大法定必备主要内容 -/

/-- 第8条明列的国家发展规划五项法定必备内容。 -/
@[legal_model, legal_non_action] inductive Art8RequiredContent where
  | developmentEnvironmentAnalysis
  | guidingPrinciples
  | mainGoalsAndIndicators
  | majorTasksPoliciesProjects
  | implementationSafeguards
  deriving DecidableEq, Repr

@[legal_model] def art8Contents : LegalModel (List Art8RequiredContent) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 8, "1"⟩,
     "国家发展规划应当包括以下主要内容：\n（一）发展环境分析；\n（二）指导方针；\n（三）主要目标、指标；\n（四）重大战略任务、重大政策举措、重大工程项目；\n（五）规划实施的保障。"⟩
    "国家发展规划应当包括发展环境分析、指导方针、主要目标和指标、重大战略任务/重大政策举措/重大工程项目、规划实施的保障五项法定必备内容，缺一即不完备。"
    "仅核验五项法定必备章节/要素是否齐备，不替代实质内容科学性论证。"
    [.developmentEnvironmentAnalysis, .guidingPrinciples, .mainGoalsAndIndicators,
      .majorTasksPoliciesProjects, .implementationSafeguards]
    (externalFacts := ["规划草案或正式纲要是否完整包含五项法定主要内容。"])

@[legal_model] def art8ContentsMapping : LegalModel.EnumerationMapping art8Contents :=
  art8Contents.mapAtoms
    [("发展环境分析", .developmentEnvironmentAnalysis),
     ("指导方针", .guidingPrinciples),
     ("主要目标、指标", .mainGoalsAndIndicators),
     ("重大战略任务、重大政策举措、重大工程项目", .majorTasksPoliciesProjects),
     ("规划实施的保障", .implementationSafeguards)]

/-- 判定规划草案是否满足第8条全部五项法定必备内容。 -/
@[legal_model] def evalArt8 (included : Art8RequiredContent → FactStatus) : FactStatus :=
  FactStatus.all (art8Contents.expected.map included)

@[legal_model] def art8Model : LegalModel ((Art8RequiredContent → FactStatus) → FactStatus) :=
  art8Contents.withExpected evalArt8
    (conclusion := "五项法定必备主要内容全部纳入方为完备；遗漏任一项即判定否定。")

/-- 全称性质：第8条规划主要内容完备三值完整刻画。 -/
theorem art8_required_contents_iff (f : Art8RequiredContent → FactStatus) :
    (art8Model.expected f = .established ↔ ∀ c : Art8RequiredContent, f c = .established) ∧
    (art8Model.expected f = .negated ↔ ∃ c : Art8RequiredContent, f c = .negated) := by
  constructor
  · change FactStatus.all (art8Contents.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art8Contents, LegalModel.literal]
    constructor
    · intro h c; exact h (f c) (List.mem_map.mpr ⟨c, by cases c <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨c, _, rfl⟩; exact h c
  · change FactStatus.all (art8Contents.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art8Contents, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨c, _, rfl⟩; exact ⟨c, hxn⟩
    · rintro ⟨c, hc⟩; exact ⟨f c, List.mem_map.mpr ⟨c, by cases c <;> decide, rfl⟩, hc⟩

/-- 边界定理：缺失“规划实施的保障”第（五）项即直接否定第8条法定内容完备性。 -/
theorem art8_missing_safeguards_negates :
    art8Model.expected (fun | .implementationSafeguards => .negated | _ => .established) = .negated := by
  decide

/-! ## 第9条：编制遵循三大规律与五个统筹协调原则 -/

/-- 第9条明列的编制须遵循三大客观规律。 -/
@[legal_model, legal_non_action] inductive Art9ObjectiveLaw where
  | naturalLaw
  | economicLaw
  | socialDevelopmentLaw
  deriving DecidableEq, Repr

/-- 第9条明列的“五个相统筹/结合/贯通/协调/统一”编制方法原则。 -/
@[legal_model, legal_non_action] inductive Art9MethodPair where
  | domesticAndInternational
  | goalAndProblemOriented
  | midLongAndShortTerm
  | comprehensiveAndKeyFocus
  | strategicAndOperational
  deriving DecidableEq, Repr

@[legal_model] def art9Laws : LegalModel (List Art9ObjectiveLaw) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 9, "1"⟩,
     "编制国家发展规划应当遵循自然规律、经济规律和社会发展规律，坚持国内和国际相统筹、目标导向和问题导向相结合、中长期目标和短期目标相贯通、全面规划和突出重点相协调、战略性和操作性相统一。"⟩
    "第9条要求编制国家发展规划同时遵循自然、经济、社会发展三大规律并坚持五对方法原则。"
    "仅刻画三大规律与五对原则的累计遵循结构。"
    [.naturalLaw, .economicLaw, .socialDevelopmentLaw]
    (externalFacts := ["编制过程是否遵循三大规律与五对方法原则。"])

@[legal_model] def art9LawsMapping : LegalModel.EnumerationMapping art9Laws :=
  art9Laws.mapAtoms
    [("自然规律", .naturalLaw),
     ("经济规律", .economicLaw),
     ("社会发展规律", .socialDevelopmentLaw)]

@[legal_model] def art9Pairs : LegalModel (List Art9MethodPair) :=
  art9Laws.withExpected
    [.domesticAndInternational, .goalAndProblemOriented, .midLongAndShortTerm,
      .comprehensiveAndKeyFocus, .strategicAndOperational]
    (conclusion := "第9条明列五对相统筹、相结合、相贯通、相协调、相统一的编制原则。")

@[legal_model] def art9PairsMapping : LegalModel.EnumerationMapping art9Pairs :=
  art9Pairs.mapAtoms
    [("国内和国际相统筹", .domesticAndInternational),
     ("目标导向和问题导向相结合", .goalAndProblemOriented),
     ("中长期目标和短期目标相贯通", .midLongAndShortTerm),
     ("全面规划和突出重点相协调", .comprehensiveAndKeyFocus),
     ("战略性和操作性相统一", .strategicAndOperational)]

/-- 第9条核验输入。 -/
@[legal_model] structure Art9Facts where
  lawFollowed : Art9ObjectiveLaw → FactStatus
  pairUpheld : Art9MethodPair → FactStatus

/-- 判定编制工作是否全面符合第9条三大规律与五对方法原则。 -/
@[legal_model] def evalArt9 (f : Art9Facts) : FactStatus :=
  (FactStatus.all (art9Laws.expected.map f.lawFollowed)).and
    (FactStatus.all (art9Pairs.expected.map f.pairUpheld))

@[legal_model] def art9Model : LegalModel (Art9Facts → FactStatus) :=
  art9Laws.withExpected evalArt9
    (conclusion := "三大规律与五对方法原则全部满足方为符合第9条。")

/-- 全称性质：第9条科学编制规律与方法原则三值完整刻画。 -/
theorem art9_laws_and_methods_iff (f : Art9Facts) :
    (art9Model.expected f = .established ↔
      (∀ l : Art9ObjectiveLaw, f.lawFollowed l = .established) ∧
      (∀ p : Art9MethodPair, f.pairUpheld p = .established)) ∧
    (art9Model.expected f = .negated ↔
      (∃ l : Art9ObjectiveLaw, f.lawFollowed l = .negated) ∨
      (∃ p : Art9MethodPair, f.pairUpheld p = .negated)) := by
  constructor
  · change evalArt9 f = .established ↔ _
    simp only [evalArt9, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art9Laws, art9Pairs, LegalModel.withExpected, LegalModel.literal]
    constructor
    · rintro ⟨hl, hp⟩
      refine ⟨fun l => hl (f.lawFollowed l) (List.mem_map.mpr ⟨l, ?_, rfl⟩),
              fun p => hp (f.pairUpheld p) (List.mem_map.mpr ⟨p, ?_, rfl⟩)⟩
      · cases l <;> decide
      · cases p <;> decide
    · rintro ⟨hl, hp⟩
      refine ⟨fun x hx => ?_, fun y hy => ?_⟩
      · rcases List.mem_map.mp hx with ⟨l, _, rfl⟩; exact hl l
      · rcases List.mem_map.mp hy with ⟨p, _, rfl⟩; exact hp p
  · change evalArt9 f = .negated ↔ _
    simp only [evalArt9, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art9Laws, art9Pairs, LegalModel.withExpected, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | ⟨y, hy, hyn⟩)
      · rcases List.mem_map.mp hx with ⟨l, _, rfl⟩; exact Or.inl ⟨l, hxn⟩
      · rcases List.mem_map.mp hy with ⟨p, _, rfl⟩; exact Or.inr ⟨p, hyn⟩
    · rintro (⟨l, hl⟩ | ⟨p, hp⟩)
      · refine Or.inl ⟨f.lawFollowed l, List.mem_map.mpr ⟨l, ?_, rfl⟩, hl⟩
        cases l <;> decide
      · refine Or.inr ⟨f.pairUpheld p, List.mem_map.mpr ⟨p, ?_, rfl⟩, hp⟩
        cases p <;> decide

/-! ## 第10条：前期研究前置义务与四维重大问题研判 -/

/-- 第10条第2款明列前期研究应当覆盖的四维重大问题属性。 -/
@[legal_model, legal_non_action] inductive Art10ResearchDim where
  | overallStrategic
  | forwardLooking
  | keyCritical
  | deepSeated
  deriving DecidableEq, Repr

@[legal_model] def art10Dims : LegalModel (List Art10ResearchDim) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 10, "2"⟩,
     "前期研究应当全面深入研究经济社会发展的全局性、前瞻性、关键性、深层次重大问题，围绕国家发展战略安排，科学研判发展环境和发展趋势，准确把握阶段性特征和发展方向，提出推动高质量发展的基本思路。"⟩
    "第10条要求编制国家发展规划必须开展前期研究，全面深入研究全局性、前瞻性、关键性、深层次重大问题并提出推动高质量发展的基本思路。"
    "联动第10条第1款前期研究强制要求。"
    [.overallStrategic, .forwardLooking, .keyCritical, .deepSeated]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 10, "1"⟩,
       "编制国家发展规划应当开展前期研究。"⟩
      "第10条第1款确立编制国家发展规划开展前期研究的强制义务。"])
    (externalFacts := ["是否开展前期研究、是否覆盖全部四维重大问题及是否形成推动高质量发展的基本思路。"])

@[legal_model] def art10DimsMapping : LegalModel.EnumerationMapping art10Dims :=
  art10Dims.mapAtoms
    [("全局性", .overallStrategic),
     ("前瞻性", .forwardLooking),
     ("关键性", .keyCritical),
     ("深层次", .deepSeated)]

/-- 第10条核验输入。 -/
@[legal_model] structure Art10Facts where
  preliminaryResearchConducted : FactStatus
  dimStudied : Art10ResearchDim → FactStatus
  highQualityIdeasProposed : FactStatus

/-- 判定前期研究是否满足第10条两款全部要件。 -/
@[legal_model] def evalArt10 (f : Art10Facts) : FactStatus :=
  f.preliminaryResearchConducted.and
    ((FactStatus.all (art10Dims.expected.map f.dimStudied)).and f.highQualityIdeasProposed)

@[legal_model] def art10Model : LegalModel (Art10Facts → FactStatus) :=
  art10Dims.withExpected evalArt10
    (conclusion := "须已开展前期研究、覆盖四维重大问题并提出推动高质量发展的基本思路。")

/-- 全称性质：第10条前期研究合规三值完整刻画。 -/
theorem art10_preliminary_research_iff (f : Art10Facts) :
    (art10Model.expected f = .established ↔
      f.preliminaryResearchConducted = .established ∧
      (∀ d : Art10ResearchDim, f.dimStudied d = .established) ∧
      f.highQualityIdeasProposed = .established) ∧
    (art10Model.expected f = .negated ↔
      f.preliminaryResearchConducted = .negated ∨
      (∃ d : Art10ResearchDim, f.dimStudied d = .negated) ∨
      f.highQualityIdeasProposed = .negated) := by
  constructor
  · change evalArt10 f = .established ↔ _
    simp only [evalArt10, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art10Dims, LegalModel.literal]
    constructor
    · rintro ⟨hr, hall, hp⟩
      refine ⟨hr, fun d => hall (f.dimStudied d) (List.mem_map.mpr ⟨d, ?_, rfl⟩), hp⟩
      cases d <;> decide
    · rintro ⟨hr, hall, hp⟩
      refine ⟨hr, fun x hx => ?_, hp⟩
      rcases List.mem_map.mp hx with ⟨d, _, rfl⟩
      exact hall d
  · change evalArt10 f = .negated ↔ _
    simp only [evalArt10, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art10Dims, LegalModel.literal]
    constructor
    · rintro (hr | ⟨x, hx, hxn⟩ | hp)
      · exact Or.inl hr
      · rcases List.mem_map.mp hx with ⟨d, _, rfl⟩; exact Or.inr (Or.inl ⟨d, hxn⟩)
      · exact Or.inr (Or.inr hp)
    · rintro (hr | ⟨d, hd⟩ | hp)
      · exact Or.inl hr
      · refine Or.inr (Or.inl ⟨f.dimStudied d, List.mem_map.mpr ⟨d, ?_, rfl⟩, hd⟩)
        cases d <;> decide
      · exact Or.inr (Or.inr hp)

/-! ## 第11条：四项约束因素统筹、中长期支出管理与多方案比选 -/

/-- 第11条明列的编制须统筹考虑的四项硬约束因素。 -/
@[legal_model, legal_non_action] inductive Art11ConstraintFactor where
  | factorSupportConditions
  | resourceEnvCarryingCapacity
  | fiscalAffordability
  | majorRiskPrevention
  deriving DecidableEq, Repr

@[legal_model] def art11Factors : LegalModel (List Art11ConstraintFactor) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 11, "1"⟩,
     "编制国家发展规划应当统筹考虑要素支撑条件、资源环境承载能力、财政承受能力和重大风险防范等因素，加强政府中长期支出事项管理，对拟提出的经济社会发展主要目标和指标、重大战略任务、重大政策举措、重大工程项目等，加强多角度论证和多方案比选。"⟩
    "第11条要求统筹考虑要素支撑条件、资源环境承载能力、财政承受能力和重大风险防范四项因素，加强政府中长期支出事项管理，并对拟定目标指标与重大任务举措工程加强多角度论证和多方案比选。"
    "四项约束因素、支出管理及多角度论证与多方案比选为累计要求。"
    [.factorSupportConditions, .resourceEnvCarryingCapacity,
      .fiscalAffordability, .majorRiskPrevention]
    (externalFacts := ["编制论证是否覆盖四项约束因素、政府中长期支出事项管理及多角度论证和多方案比选。"])

@[legal_model] def art11FactorsMapping : LegalModel.EnumerationMapping art11Factors :=
  art11Factors.mapAtoms
    [("要素支撑条件", .factorSupportConditions),
     ("资源环境承载能力", .resourceEnvCarryingCapacity),
     ("财政承受能力", .fiscalAffordability),
     ("重大风险防范", .majorRiskPrevention)]

/-- 第11条论证比选评估输入。 -/
@[legal_model] structure Art11Facts where
  factorConsidered : Art11ConstraintFactor → FactStatus
  midLongTermExpenditureManaged : FactStatus
  multiAngleArgAndMultiOptionComparison : FactStatus

/-- 判定规划编制约束统筹与论证比选是否完整满足第11条。 -/
@[legal_model] def evalArt11 (f : Art11Facts) : FactStatus :=
  (FactStatus.all (art11Factors.expected.map f.factorConsidered)).and
    (f.midLongTermExpenditureManaged.and f.multiAngleArgAndMultiOptionComparison)

@[legal_model] def art11Model : LegalModel (Art11Facts → FactStatus) :=
  art11Factors.withExpected evalArt11
    (conclusion := "四项约束因素、政府中长期支出事项管理及多角度论证与多方案比选均须满足。")

/-- 全称性质：第11条约束因素统筹与多方案比选三值完整刻画。 -/
theorem art11_constraints_and_options_iff (f : Art11Facts) :
    (art11Model.expected f = .established ↔
      (∀ k : Art11ConstraintFactor, f.factorConsidered k = .established) ∧
      f.midLongTermExpenditureManaged = .established ∧
      f.multiAngleArgAndMultiOptionComparison = .established) ∧
    (art11Model.expected f = .negated ↔
      (∃ k : Art11ConstraintFactor, f.factorConsidered k = .negated) ∨
      f.midLongTermExpenditureManaged = .negated ∨
      f.multiAngleArgAndMultiOptionComparison = .negated) := by
  constructor
  · change evalArt11 f = .established ↔ _
    simp only [evalArt11, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art11Factors, LegalModel.literal]
    constructor
    · rintro ⟨hall, he, hm⟩
      refine ⟨fun k => hall (f.factorConsidered k) (List.mem_map.mpr ⟨k, ?_, rfl⟩), he, hm⟩
      cases k <;> decide
    · rintro ⟨hall, he, hm⟩
      refine ⟨fun x hx => ?_, he, hm⟩
      rcases List.mem_map.mp hx with ⟨k, _, rfl⟩
      exact hall k
  · change evalArt11 f = .negated ↔ _
    simp only [evalArt11, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art11Factors, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | he | hm)
      · rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact Or.inl ⟨k, hxn⟩
      · exact Or.inr (Or.inl he)
      · exact Or.inr (Or.inr hm)
    · rintro (⟨k, hk⟩ | he | hm)
      · refine Or.inl ⟨f.factorConsidered k, List.mem_map.mpr ⟨k, ?_, rfl⟩, hk⟩
        cases k <;> decide
      · exact Or.inr (Or.inl he)
      · exact Or.inr (Or.inr hm)

/-! ## 第12条：公众参与机制与公开征集三类主体意见建议 -/

/-- 第12条明列应当广泛听取意见建议的三类社会主体。 -/
@[legal_model, legal_non_action] inductive Art12ConsultedGroup where
  | generalPublic
  | enterprisesAndInstitutions
  | allSectorsOfSociety
  deriving DecidableEq, Repr

@[legal_model] def art12Groups : LegalModel (List Art12ConsultedGroup) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 12, "1"⟩,
     "编制国家发展规划应当坚持顶层设计和问计于民相统一，健全公众参与机制，鼓励社会参与，通过互联网等途径向社会公开征集意见建议，采取多种方式广泛听取人民群众、企业事业单位和社会各方面的意见建议。"⟩
    "第12条要求通过互联网等途径向社会公开征集意见建议，并广泛听取人民群众、企业事业单位和社会各方面的意见建议。"
    "仅核验公众参与公开征集程序是否完备，不设定法定公开征集最短天数。"
    [.generalPublic, .enterprisesAndInstitutions, .allSectorsOfSociety]
    (externalFacts := ["是否通过互联网等途径公开征集意见建议并广泛听取三类主体意见。"])

@[legal_model] def art12GroupsMapping : LegalModel.EnumerationMapping art12Groups :=
  art12Groups.mapAtoms
    [("人民群众", .generalPublic),
     ("企业事业单位", .enterprisesAndInstitutions),
     ("社会各方面", .allSectorsOfSociety)]

/-- 第12条公众参与评估输入。 -/
@[legal_model] structure Art12Facts where
  openPublicSolicitationConducted : FactStatus
  groupConsulted : Art12ConsultedGroup → FactStatus

/-- 判定编制过程公众参与与公开征集意见建议是否满足第12条。 -/
@[legal_model] def evalArt12 (f : Art12Facts) : FactStatus :=
  f.openPublicSolicitationConducted.and (FactStatus.all (art12Groups.expected.map f.groupConsulted))

@[legal_model] def art12Model : LegalModel (Art12Facts → FactStatus) :=
  art12Groups.withExpected evalArt12
    (conclusion := "须履行向社会公开征集意见建议程序并广泛听取全部三类主体意见。")

/-- 全称性质：第12条公众参与程序合规三值完整刻画。 -/
theorem art12_public_participation_iff (f : Art12Facts) :
    (art12Model.expected f = .established ↔
      f.openPublicSolicitationConducted = .established ∧
      (∀ g : Art12ConsultedGroup, f.groupConsulted g = .established)) ∧
    (art12Model.expected f = .negated ↔
      f.openPublicSolicitationConducted = .negated ∨
      (∃ g : Art12ConsultedGroup, f.groupConsulted g = .negated)) := by
  constructor
  · change evalArt12 f = .established ↔ _
    simp only [evalArt12, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art12Groups, LegalModel.literal]
    constructor
    · rintro ⟨ho, hall⟩
      refine ⟨ho, fun g => hall (f.groupConsulted g) (List.mem_map.mpr ⟨g, ?_, rfl⟩)⟩
      cases g <;> decide
    · rintro ⟨ho, hall⟩
      refine ⟨ho, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨g, _, rfl⟩
      exact hall g
  · change evalArt12 f = .negated ↔ _
    simp only [evalArt12, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art12Groups, LegalModel.literal]
    constructor
    · rintro (ho | ⟨x, hx, hxn⟩)
      · exact Or.inl ho
      · rcases List.mem_map.mp hx with ⟨g, _, rfl⟩; exact Or.inr ⟨g, hxn⟩
    · rintro (ho | ⟨g, hg⟩)
      · exact Or.inl ho
      · refine Or.inr ⟨f.groupConsulted g, List.mem_map.mpr ⟨g, ?_, rfl⟩, hg⟩
        cases g <;> decide

/-! ## 第13条：专家咨询论证制度与专家双轨义务（公正履职与依法保密） -/

/-- 第13条第2款明列专家依法负有保密义务的两类秘密及开放兜底。 -/
@[legal_model, legal_non_action] inductive Art13SecretKind where
  | stateSecret
  | workSecret
  | otherProtectedSecret
  deriving DecidableEq, Repr

@[legal_model] def art13Secrets : LegalModel (List Art13SecretKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 13, "2"⟩,
     "专家参与咨询论证应当维护国家利益和社会公共利益，客观、公正、科学、严谨地提供咨询论证意见，并对咨询论证中所知悉的国家秘密、工作秘密等依法负有保密义务。"⟩
    "第13条第1款要求组织专家论证并形成论证报告；第2款要求专家维护国家利益和社会公共利益、客观公正科学严谨提供意见，并对知悉的国家秘密、工作秘密等依法保密。"
    "专家未接触涉密信息时不触发违反保密义务，但接触任一法定秘密时必须严格依法履行保密义务；维护国家利益和社会公共利益独立于意见质量单独核验。"
    [.stateSecret, .workSecret, .otherProtectedSecret]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 13, "1"⟩,
       "编制国家发展规划应当健全专家咨询论证制度，对国家发展规划编制中的有关重大问题组织相关领域专家进行论证，并形成论证报告。"⟩
      "第13条第1款规定组织专家论证并形成论证报告，与第15条第2款附送论证报告直接衔接。"])
    (externalFacts := ["是否形成论证报告、专家是否维护国家利益和社会公共利益、是否客观公正科学严谨提供意见、是否知悉法定秘密及是否履行保密义务。"])

@[legal_model] def art13SecretsMapping : LegalModel.EnumerationMapping art13Secrets :=
  art13Secrets.mapAtoms
    [("国家秘密", .stateSecret),
     ("工作秘密", .workSecret),
     ("等依法负有保密义务", .otherProtectedSecret)]

/-- 第13条双款评估输入（含专家维护国家利益和社会公共利益独立要件）。 -/
@[legal_model] structure Art13Facts where
  expertArgReportFormed : FactStatus
  expertUpholdsNationalAndPublicInterest : FactStatus
  expertObjectiveFairScientificRigorous : FactStatus
  knowsSecret : Art13SecretKind → FactStatus
  preservesConfidentiality : FactStatus

/-- 第13条评估结果：分别输出编制机关专家论证报告程序合规状态与参与专家个人履职保密合规状态。 -/
@[legal_model] structure Art13Outcome where
  reportProcedureCompliant : FactStatus
  expertDutyCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 判定第13条两款合规状态：专家须同时维护国家利益和社会公共利益、客观公正科学严谨提供意见；当知悉任一秘密时，保密义务成为必要合取条件；明确未接触秘密时不触发保密条件。 -/
@[legal_model] def evalArt13 (f : Art13Facts) : Art13Outcome :=
  let hasSecret := factAny (art13Secrets.expected.map f.knowsSecret)
  let secretCompliance :=
    match hasSecret with
    | .established => f.preservesConfidentiality
    | .negated => .established
    | .undetermined => .undetermined
  let coreDuty :=
    f.expertUpholdsNationalAndPublicInterest.and f.expertObjectiveFairScientificRigorous
  { reportProcedureCompliant := f.expertArgReportFormed
    expertDutyCompliant := coreDuty.and secretCompliance }

@[legal_model] def art13Model : LegalModel (Art13Facts → Art13Outcome) :=
  art13Secrets.withExpected evalArt13
    (conclusion := "编制机关须组织专家论证并形成论证报告；专家须维护国家利益和社会公共利益、客观公正科学严谨提供意见，知悉国家秘密、工作秘密等时须依法履行保密义务。")

/-- 全称性质：第13条全输出三值完整充要刻画（论证报告程序等值，以及专家履职在涉密、无涉密、涉密待查明全部情形下的成立与否定双向充要条件）。 -/
theorem art13_expert_secrecy_iff (f : Art13Facts) :
    ((art13Model.expected f).reportProcedureCompliant = f.expertArgReportFormed) ∧
    ((art13Model.expected f).expertDutyCompliant = .established ↔
      f.expertUpholdsNationalAndPublicInterest = .established ∧
      f.expertObjectiveFairScientificRigorous = .established ∧
      ((∀ k : Art13SecretKind, f.knowsSecret k = .negated) ∨
        ((∃ k : Art13SecretKind, f.knowsSecret k = .established) ∧
          f.preservesConfidentiality = .established))) ∧
    ((art13Model.expected f).expertDutyCompliant = .negated ↔
      f.expertUpholdsNationalAndPublicInterest = .negated ∨
      f.expertObjectiveFairScientificRigorous = .negated ∨
      ((∃ k : Art13SecretKind, f.knowsSecret k = .established) ∧
        f.preservesConfidentiality = .negated)) := by
  have hmem : ∀ k : Art13SecretKind, k ∈ art13Secrets.expected := by
    intro k; simp only [art13Secrets, LegalModel.literal]; cases k <;> decide
  have hex : factAny (art13Secrets.expected.map f.knowsSecret) = .established ↔
      ∃ k : Art13SecretKind, f.knowsSecret k = .established := by
    rw [factAny_eq_established_iff]
    constructor
    · rintro ⟨x, hx, hxe⟩; rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact ⟨k, hxe⟩
    · rintro ⟨k, hk⟩; exact ⟨f.knowsSecret k, List.mem_map.mpr ⟨k, hmem k, rfl⟩, hk⟩
  have hneg : factAny (art13Secrets.expected.map f.knowsSecret) = .negated ↔
      ∀ k : Art13SecretKind, f.knowsSecret k = .negated := by
    rw [CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples.factAny_eq_negated_iff]
    constructor
    · intro hall k; exact hall (f.knowsSecret k) (List.mem_map.mpr ⟨k, hmem k, rfl⟩)
    · intro hall x hx; rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact hall k
  refine ⟨rfl, ?_, ?_⟩
  · change (f.expertUpholdsNationalAndPublicInterest.and f.expertObjectiveFairScientificRigorous).and
      (match factAny (art13Secrets.expected.map f.knowsSecret) with
        | .established => f.preservesConfidentiality
        | .negated => .established
        | .undetermined => .undetermined) = .established ↔ _
    cases hs : factAny (art13Secrets.expected.map f.knowsSecret) with
    | established =>
      have h1 : ∃ k, f.knowsSecret k = .established := hex.mp hs
      have h2 : ¬ (∀ k, f.knowsSecret k = .negated) := by
        intro ha; rcases h1 with ⟨k, hk⟩; rw [ha k] at hk; cases hk
      simp [FactStatus.and_eq_established_iff, h1, h2, and_assoc]
    | negated =>
      have h2 : ∀ k, f.knowsSecret k = .negated := hneg.mp hs
      simp [FactStatus.and_eq_established_iff, h2]
    | undetermined =>
      have h1 : ¬ (∃ k, f.knowsSecret k = .established) := by intro h; rw [hex.mpr h] at hs; cases hs
      have h2 : ¬ (∀ k, f.knowsSecret k = .negated) := by intro h; rw [hneg.mpr h] at hs; cases hs
      simp [FactStatus.and_eq_established_iff, h1, h2]
  · change (f.expertUpholdsNationalAndPublicInterest.and f.expertObjectiveFairScientificRigorous).and
      (match factAny (art13Secrets.expected.map f.knowsSecret) with
        | .established => f.preservesConfidentiality
        | .negated => .established
        | .undetermined => .undetermined) = .negated ↔ _
    cases hs : factAny (art13Secrets.expected.map f.knowsSecret) with
    | established =>
      have h1 : ∃ k, f.knowsSecret k = .established := hex.mp hs
      simp [factAnd_eq_negated_iff, h1, or_assoc]
    | negated =>
      have h1 : ¬ (∃ k, f.knowsSecret k = .established) := by intro h; rw [hex.mpr h] at hs; cases hs
      simp [factAnd_eq_negated_iff, h1]
    | undetermined =>
      have h1 : ¬ (∃ k, f.knowsSecret k = .established) := by intro h; rw [hex.mpr h] at hs; cases hs
      simp [factAnd_eq_negated_iff, h1]

/-! ## 第14条：现代信息技术与四类辅助支持机构 -/

/-- 第14条明列的四类规划编制辅助支持机构（原文含“等的辅助支持作用”开放兜底）。 -/
@[legal_model, legal_non_action] inductive Art14SupportInstitution where
  | university
  | researchInstitute
  | thinkTank
  | industryAssociation
  | otherSupportInstitution
  deriving DecidableEq, Repr

@[legal_model] def art14Institutions : LegalModel (List Art14SupportInstitution) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 14, "1"⟩,
     "编制国家发展规划应当创新编制手段，综合运用现代信息技术，充分发挥高等学校、科研机构、智库、行业协会等的辅助支持作用。"⟩
    "第14条要求创新编制手段、综合运用现代信息技术，并发挥高等学校、科研机构、智库、行业协会等辅助支持作用。"
    "本模型将创新编制手段（`innovatesFormulationMeans`）、综合运用现代信息技术（`usesModernIT`）以及至少一类辅助支持机构发挥作用三项作为合取输入；对机构参与采用存在量词口径（不要求全部五类机构同时具备，亦不自称存在一类机构参与即穷尽法定“充分发挥”之全部实务评价标准）。"
    [.university, .researchInstitute, .thinkTank, .industryAssociation, .otherSupportInstitution]
    (externalFacts := ["是否创新编制手段、是否综合运用现代信息技术，以及高等学校、科研机构、智库、行业协会等各类辅助支持机构是否提供辅助支持。"])

@[legal_model] def art14InstitutionsMapping : LegalModel.EnumerationMapping art14Institutions :=
  art14Institutions.mapAtoms
    [("高等学校", .university),
     ("科研机构", .researchInstitute),
     ("智库", .thinkTank),
     ("行业协会", .industryAssociation),
     ("等的辅助支持作用", .otherSupportInstitution)]

/-- 第14条评估输入：分别核定编制手段创新、现代信息技术综合运用及各类辅助支持机构参与状态。 -/
@[legal_model] structure Art14Facts where
  innovatesFormulationMeans : FactStatus
  usesModernIT : FactStatus
  institutionEngaged : Art14SupportInstitution → FactStatus

/-- 判定编制工作是否创新编制手段、综合运用现代信息技术，并发挥至少一类辅助支持机构作用。 -/
@[legal_model] def evalArt14 (f : Art14Facts) : FactStatus :=
  f.innovatesFormulationMeans.and
    (f.usesModernIT.and (factAny (art14Institutions.expected.map f.institutionEngaged)))

@[legal_model] def art14Model : LegalModel (Art14Facts → FactStatus) :=
  art14Institutions.withExpected evalArt14
    (conclusion := "须同时满足创新编制手段、综合运用现代信息技术，并由高等学校、科研机构、智库、行业协会等至少一类机构提供辅助支持（存在量词为本模型采用的判断口径，不要求全部类别同时具备）。")

/-- 全称性质：第14条编制手段创新、现代信息技术运用与至少一类辅助支持机构参与三值完整刻画
（存在量词为本模型采用的机构支持判断口径，不要求各类机构全部必备，亦不自称穷尽“充分发挥”之全部实务标准）。 -/
theorem art14_modern_means_iff (f : Art14Facts) :
    (art14Model.expected f = .established ↔
      f.innovatesFormulationMeans = .established ∧
      f.usesModernIT = .established ∧
      (∃ i : Art14SupportInstitution, f.institutionEngaged i = .established)) ∧
    (art14Model.expected f = .negated ↔
      f.innovatesFormulationMeans = .negated ∨
      f.usesModernIT = .negated ∨
      (∀ i : Art14SupportInstitution, f.institutionEngaged i = .negated)) := by
  constructor
  · change evalArt14 f = .established ↔ _
    simp only [evalArt14, FactStatus.and_eq_established_iff, factAny_eq_established_iff,
      art14Institutions, LegalModel.literal]
    constructor
    · rintro ⟨hi, hu, ⟨x, hx, hxe⟩⟩
      rcases List.mem_map.mp hx with ⟨i, _, rfl⟩
      exact ⟨hi, hu, i, hxe⟩
    · rintro ⟨hi, hu, i, hinst⟩
      refine ⟨hi, hu, f.institutionEngaged i, List.mem_map.mpr ⟨i, ?_, rfl⟩, hinst⟩
      cases i <;> decide
  · change evalArt14 f = .negated ↔ _
    simp only [evalArt14, factAnd_eq_negated_iff, factAny_eq_negated_iff,
      art14Institutions, LegalModel.literal]
    constructor
    · rintro (hi | hu | hall)
      · exact Or.inl hi
      · exact Or.inr (Or.inl hu)
      · refine Or.inr (Or.inr (fun i => hall (f.institutionEngaged i) (List.mem_map.mpr ⟨i, ?_, rfl⟩)))
        cases i <;> decide
    · rintro (hi | hu | hall)
      · exact Or.inl hi
      · exact Or.inr (Or.inl hu)
      · refine Or.inr (Or.inr (fun x hx => ?_))
        rcases List.mem_map.mp hx with ⟨i, _, rfl⟩
        exact hall i

/-- 第14条创新事实与辅助支持机构边界区分见证：
1. 在综合运用现代信息技术且高校提供支持（其余机构均否）的相同前提下，
   创新编制手段成立、否定（沿用旧手段）、未核定分别返回 `.established`、`.negated`、`.undetermined`；
2. 在创新与现代信息技术运用均成立时，全部机构均否返回 `.negated`，唯高校待定其余均否返回 `.undetermined`。 -/
theorem art14_innovation_and_support_boundary_witness :
    let onlyUniv : Art14SupportInstitution → FactStatus
      | .university => .established
      | _ => .negated
    let onlyUnivUnknown : Art14SupportInstitution → FactStatus
      | .university => .undetermined
      | _ => .negated
    art14Model.expected ⟨.established, .established, onlyUniv⟩ = .established ∧
    art14Model.expected ⟨.negated, .established, onlyUniv⟩ = .negated ∧
    art14Model.expected ⟨.undetermined, .established, onlyUniv⟩ = .undetermined ∧
    art14Model.expected ⟨.established, .established, fun _ => .negated⟩ = .negated ∧
    art14Model.expected ⟨.established, .established, onlyUnivUnknown⟩ = .undetermined := by
  decide

/-! ## 第15条：草案起草、报请党中央与国务院审议及附送论证报告 -/

/-- 第15条第1款明列的草案报请审议两类核心机关。 -/
@[legal_model, legal_non_action] inductive Art15DeliberationBody where
  | partyCentralCommittee
  | stateCouncil
  deriving DecidableEq, Repr

@[legal_model] def art15Bodies : LegalModel (List Art15DeliberationBody) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_056", "2026-03-12", 15, "1"⟩,
     "国家发展规划草案由国务院国家发展规划主管部门会同国家有关部门起草，按照规定程序报请党中央、国务院审议。"⟩
    "第15条第1款要求草案由国务院国家发展规划主管部门会同国家有关部门起草，并按规定程序报请党中央、国务院审议；第2款要求报送草案时附送论证报告等相关材料。"
    "第2款附送的“论证报告”直接衔接第13条第1款专家咨询论证报告；未附送论证报告即构成报送材料程序欠缺。"
    [.partyCentralCommittee, .stateCouncil]
    (supporting := [.related
      ⟨⟨.registered "cn_02_056", "2026-03-12", 15, "2"⟩,
       "国务院国家发展规划主管部门报送国家发展规划草案时，应当附送论证报告等相关材料。"⟩
      "第15条第2款强制要求报送草案时附送论证报告等相关材料。"])
    (externalFacts := ["草案起草主体、是否按程序报请党中央和国务院审议，以及报送时是否附送论证报告等相关材料。"])

@[legal_model] def art15BodiesMapping : LegalModel.EnumerationMapping art15Bodies :=
  art15Bodies.mapAtoms
    [("党中央", .partyCentralCommittee),
     ("国务院", .stateCouncil)]

/-- 复用宪法已登记的国务院机关身份标识。 -/
@[legal_model, legal_organization_use] def art15BodyOrgRefs :
    OrganizationReferences art15BodiesMapping :=
  art15BodiesMapping.orgRefs fun
    | .stateCouncil => some (.organization CnLaw.Semantics.OrganizationAuthority.stateCouncilOrgId)
    | .partyCentralCommittee => none

/-- 第15条草案报送与审议评估输入。 -/
@[legal_model] structure Art15Facts where
  draftedByCompetentDeptJointly : FactStatus
  submittedForDeliberation : Art15DeliberationBody → FactStatus
  argReportAttached : FactStatus

/-- 判定草案起草、报请审议及附送论证报告是否全部符合第15条两款程序要件。 -/
@[legal_model] def evalArt15 (f : Art15Facts) : FactStatus :=
  f.draftedByCompetentDeptJointly.and
    ((FactStatus.all (art15Bodies.expected.map f.submittedForDeliberation)).and f.argReportAttached)

@[legal_model] def art15Model : LegalModel (Art15Facts → FactStatus) :=
  art15Bodies.withExpected evalArt15
    (conclusion := "草案报送审议须同时具备联合起草、报请党中央审议、报请国务院审议及附送论证报告四项要件。")

/-- 全称性质：第15条草案报送与附送论证报告程序完备三值完整刻画。 -/
theorem art15_draft_submission_iff (f : Art15Facts) :
    (art15Model.expected f = .established ↔
      f.draftedByCompetentDeptJointly = .established ∧
      f.submittedForDeliberation .partyCentralCommittee = .established ∧
      f.submittedForDeliberation .stateCouncil = .established ∧
      f.argReportAttached = .established) ∧
    (art15Model.expected f = .negated ↔
      f.draftedByCompetentDeptJointly = .negated ∨
      f.submittedForDeliberation .partyCentralCommittee = .negated ∨
      f.submittedForDeliberation .stateCouncil = .negated ∨
      f.argReportAttached = .negated) := by
  constructor
  · change evalArt15 f = .established ↔ _
    simp [evalArt15, art15Bodies, LegalModel.literal, FactStatus.all,
      FactStatus.and_eq_established_iff, and_assoc]
  · change evalArt15 f = .negated ↔ _
    simp [evalArt15, art15Bodies, LegalModel.literal, FactStatus.all,
      factAnd_eq_negated_iff, or_assoc]

/-- 程序边界定理：即使草案已报请党中央与国务院审议，若未附送论证报告，第15条程序核验明确判定否定。 -/
theorem art15_missing_arg_report_negates :
    art15Model.expected ⟨.established, fun _ => .established, .negated⟩ = .negated := by
  decide

/-! ## 匿名回归检验 -/

example : art1Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art2ScopeModel.expected ⟨.established, .negated, .formulation⟩ = ⟨.established, .negated⟩ := by decide
example : art2ScopeModel.expected ⟨.negated, .established, .formulation⟩ = ⟨.negated, .negated⟩ := by decide
example : art3Model.expected (fun _ => .established) = .established := by decide
example : art4PlanRoleModel.expected .nationalDevelopmentPlan = .overarchingLead := rfl
example : art5Model.expected ⟨fun _ => .established, .established, .established, fun _ => .established⟩ = ⟨.established, .established⟩ := by decide
example : art5Model.expected ⟨fun _ => .established, .undetermined, .undetermined, fun _ => .undetermined⟩ = ⟨.established, .undetermined⟩ := by decide
example : art6Model.expected .established (fun _ => .established) = .established := by decide
example : art7Model.expected ⟨.established, .established, .established⟩ = .established := by decide
example : art8Model.expected (fun _ => .established) = .established := by decide
example : art9Model.expected ⟨fun _ => .established, fun _ => .established⟩ = .established := by decide
example : art10Model.expected ⟨.established, fun _ => .established, .established⟩ = .established := by decide
example : art11Model.expected ⟨fun _ => .established, .established, .established⟩ = .established := by decide
example : art12Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art13Model.expected ⟨.established, .established, .established, fun _ => .negated, .negated⟩ = ⟨.established, .established⟩ := by decide
example : art13Model.expected ⟨.established, .negated, .established, fun _ => .negated, .established⟩ = ⟨.established, .negated⟩ := by decide
example : art13Model.expected ⟨.established, .established, .established, fun | .stateSecret => .established | _ => .negated, .negated⟩ = ⟨.established, .negated⟩ := by decide
example : art13Model.expected ⟨.established, .established, .established, fun | .stateSecret => .established | _ => .negated, .undetermined⟩ = ⟨.established, .undetermined⟩ := by decide
example : art14Model.expected ⟨.established, .established, fun | .thinkTank => .established | _ => .negated⟩ = .established := by decide
example : art15Model.expected ⟨.established, fun _ => .established, .established⟩ = .established := by decide

end CnLaw.Semantics.Constitutional.DevelopmentPlanning.GeneralAndFormulation
