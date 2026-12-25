import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.LegalPublicity.SupervisionAndLiability

/-!
# 形式化范围：《中华人民共和国法治宣传教育法》（2025 年 11 月 1 日施行）第一章总则（第 1—6、8—12 条）

本模块承接既有 `SupervisionAndLiability.lean`（第 7、57—65 条），形式化《中华人民共和国法治宣传教育法》（全国目录 `cn_02_054`）第一章总则全部剩余 **11 条**（第 1、2、3、4、5、6、8、9、10、11、12 条）。

## 阅读导航
1. **立法宗旨、指导思想与五方工作机制（第 1—3 条）**：合宪依据与全面依法治国目标（第 1 条）、坚持党的领导与贯彻习近平法治思想（第 2 条）、三大融合原则与“党委领导、人大监督、政府主导、各方协同、社会参与”五方工作机制（第 3 条）。
2. **公民终身法治教育三大体系与六项主要内容（第 4—5 条）**：国民教育、干部教育、社会教育三大体系（第 4 条），以及含开放兜底项“（六）其他应当纳入法治宣传教育的内容”在内的六项法定主要内容（第 5 条）。
3. **两级法治宣传教育规划体制（第 6 条）**：国家编制全国规划，省、自治区、直辖市应当依据全国规划结合实际制定本行政区域相关规划（设区的市、县、乡级不在本款强制编制层级范围内）。
4. **法定职责主体与鼓励支持主体的规范二分（第 8 条，衔接第 57 条）**：区分第 8 条第 1 款五类强制职责主体（国家机关、武装力量、各政党、各群团组织、事业单位）与第 8 条第 2 款三类鼓励支持主体（企业、其他组织、个人），并全称证明仅属第 8 条第 2 款鼓励支持而无特别法定义务之主体不触发第 57 条普法提示。
5. **“谁执法谁普法”责任制、涉外普法、合规底线与表彰奖励（第 9—12 条）**：国家机关普法责任制（第 9 条）、涉外普法与国际交流合作双轨（第 10 条）、开展普法三项强制合规底线（第 11 条，衔接第 62 条不良社会影响门槛）、显著成绩表彰奖励要件（第 12 条）。

## 共用计算口径与模型边界
- 复用 `SupervisionAndLiability.lean` 中全仓唯一的 `publicityFamily`（`cn_02_054`），不重复声明版别家族，不跨文件复用裸 `@[legal_source]`。
- 全部事实判定使用强三值 `FactStatus`，未核定事实（`.undetermined`）永不塌缩为否定（`.negated`）。
- 全部条文引文已逐字核对 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.LegalPublicity

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、立法宗旨、指导思想与五方工作机制（第 1—3 条） -/

/-- 第 1 条明列的立法目的维度。 -/
@[legal_model, legal_non_action] inductive PublicityPurpose where
  | strengthenPublicity
  | raiseLiteracyAndGovernance
  | buildLawAbidingAtmosphere
  | consolidateSocialFoundation
  | buildSocialistRuleOfLawState
  deriving DecidableEq, Repr

@[legal_model] def art1Purposes : LegalModel (List PublicityPurpose) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 1 "1"
      "为了加强法治宣传教育，提升全民法治素养和社会治理法治化水平，形成全社会尊法学法守法用法的良好氛围，夯实全面依法治国的社会基础，推动建设更高水平的社会主义法治国家，根据宪法，制定本法。")
    "第 1 条明确本法的五项递进立法目的及根据宪法制定的法源依据。"
    "立法宗旨层面的规范锚点，具体义务由各分章条文承载。"
    [.strengthenPublicity, .raiseLiteracyAndGovernance, .buildLawAbidingAtmosphere,
     .consolidateSocialFoundation, .buildSocialistRuleOfLawState]

@[legal_model] def art1PurposesMapping : EnumerationMapping art1Purposes :=
  art1Purposes.mapAtoms
    [("为了加强法治宣传教育", .strengthenPublicity),
     ("提升全民法治素养和社会治理法治化水平", .raiseLiteracyAndGovernance),
     ("形成全社会尊法学法守法用法的良好氛围", .buildLawAbidingAtmosphere),
     ("夯实全面依法治国的社会基础", .consolidateSocialFoundation),
     ("推动建设更高水平的社会主义法治国家", .buildSocialistRuleOfLawState)]

/-- 第 1 条：合宪依据与立法宗旨契合度三值判定。 -/
@[legal_model] def evalArt1PurposeAlignment
    (constitutionalBasis literacyAndGovernanceAimed socialFoundationAimed : FactStatus) : FactStatus :=
  FactStatus.all [constitutionalBasis, literacyAndGovernanceAimed, socialFoundationAimed]

@[legal_model] def art1AlignmentBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art1Purposes.withExpected evalArt1PurposeAlignment
    "依据宪法、面向提升全民法治素养与社会治理法治化水平、夯实全面依法治国社会基础三项均成立时，契合第 1 条立法宗旨。"

/-- 第 1 条全称定理。 -/
theorem art1_purpose_alignment_iff (c l s : FactStatus) :
    (evalArt1PurposeAlignment c l s = .established ↔
        c = .established ∧ l = .established ∧ s = .established) ∧
    (evalArt1PurposeAlignment c l s = .negated ↔
        c = .negated ∨ l = .negated ∨ s = .negated) := by
  cases c <;> cases l <;> cases s <;> decide

/-- 第 2 条：指导思想与社会主义法治精神核验。 -/
@[legal_model] def evalArt2GuidingCompliance
    (partyLeadership guidingIdeology xiRuleOfLawThought socialistRuleOfLawSpirit : FactStatus) :
    FactStatus :=
  FactStatus.all [partyLeadership, guidingIdeology, xiRuleOfLawThought, socialistRuleOfLawSpirit]

@[legal_model] def art2GuidingBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 2 "1"
      "法治宣传教育坚持中国共产党的领导，坚持以马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观、习近平新时代中国特色社会主义思想为指导，贯彻习近平法治思想，弘扬社会主义法治精神，推动法治成为社会共识和基本准则，为全面建设社会主义现代化国家营造良好法治环境。")
    "第 2 条确立坚持党的领导、坚持指导思想、贯彻习近平法治思想及弘扬社会主义法治精神四项核心指导要求。"
    "总则指导原则层面的规范校验，具体合规边界结合第 11 条与第 62 条核验。"
    evalArt2GuidingCompliance
    (externalFacts := ["实际宣传教育工作是否落实各项指导原则。"])

/-- 第 2 条全称定理。 -/
theorem art2_guiding_compliance_iff (a b c d : FactStatus) :
    (evalArt2GuidingCompliance a b c d = .established ↔
        a = .established ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    (evalArt2GuidingCompliance a b c d = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- 第 3 条明列的五方法治宣传教育工作机制角色。 -/
@[legal_model, legal_non_action] inductive WorkMechanismRole where
  | partyCommitteeLeadership
  | npcSupervision
  | governmentLeading
  | multiPartyCoordination
  | socialParticipation
  deriving DecidableEq, Repr

@[legal_model] def art3MechanismRoles : LegalModel (List WorkMechanismRole) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 3 "1"
      "法治宣传教育坚持以人民为中心、服务大局、守正创新，坚持与依法治理、法治实践相融合，坚持依法治国和以德治国相结合，坚持依法治国和依规治党有机统一，践行社会主义核心价值观，健全党委领导、人大监督、政府主导、各方协同、社会参与的工作机制。")
    "第 3 条确立“党委领导、人大监督、政府主导、各方协同、社会参与”五方工作机制与三项融合原则。"
    "工作机制五项要素并列健全，缺一即不构成完整机制运行。"
    [.partyCommitteeLeadership, .npcSupervision, .governmentLeading,
     .multiPartyCoordination, .socialParticipation]

@[legal_model] def art3MechanismRolesMapping : EnumerationMapping art3MechanismRoles :=
  art3MechanismRoles.mapAtoms
    [("党委领导", .partyCommitteeLeadership),
     ("人大监督", .npcSupervision),
     ("政府主导", .governmentLeading),
     ("各方协同", .multiPartyCoordination),
     ("社会参与", .socialParticipation)]

/-- 第 3 条原则与机制评估输出：原则融合与五方机制健全两项分离呈现。 -/
@[legal_model] structure Art3FrameworkStatus where
  principlesIntegrated : FactStatus
  mechanismSound : FactStatus
  overallCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt3Framework
    (peopleCenteredAndInnovative practiceIntegrated ruleOfLawAndVirtue partyAndStateUnified
     fiveRoleMechanismSound : FactStatus) : Art3FrameworkStatus :=
  let pr := FactStatus.all [peopleCenteredAndInnovative, practiceIntegrated, ruleOfLawAndVirtue, partyAndStateUnified]
  { principlesIntegrated := pr
    mechanismSound := fiveRoleMechanismSound
    overallCompliant := FactStatus.and pr fiveRoleMechanismSound }

@[legal_model] def art3FrameworkBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art3FrameworkStatus) :=
  art3MechanismRoles.withExpected evalArt3Framework
    "合并核验四组原则与五方机制。该输出限于这五个输入，不判定践行社会主义核心价值观的事实。"

/-- 第 3 条全输出全称定理。 -/
theorem art3_framework_full_iff (a b c d m : FactStatus) :
    ((evalArt3Framework a b c d m).principlesIntegrated = .established ↔
        a = .established ∧ b = .established ∧ c = .established ∧ d = .established) ∧
    ((evalArt3Framework a b c d m).principlesIntegrated = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated) ∧
    ((evalArt3Framework a b c d m).mechanismSound = .established ↔ m = .established) ∧
    ((evalArt3Framework a b c d m).mechanismSound = .negated ↔ m = .negated) ∧
    ((evalArt3Framework a b c d m).overallCompliant = .established ↔
        a = .established ∧ b = .established ∧ c = .established ∧ d = .established ∧ m = .established) ∧
    ((evalArt3Framework a b c d m).overallCompliant = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated ∨ m = .negated) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases m <;> decide

/-! ## 二、公民终身法治教育三大体系与六项主要内容（第 4—5 条） -/

/-- 第 4 条明列的公民终身法治教育三大教育体系。 -/
@[legal_model, legal_non_action] inductive EducationSystemTrack where
  | nationalEducation
  | cadreEducation
  | socialEducation
  deriving DecidableEq, Repr

@[legal_model] def art4EducationTracks : LegalModel (List EducationSystemTrack) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 4 "1"
      "国家实行公民终身法治教育制度，将法治教育纳入国民教育、干部教育、社会教育体系。")
    "第 4 条确立公民终身法治教育制度，须将法治教育纳入国民教育、干部教育、社会教育三大体系。"
    "分别与第二章社会法治宣传教育、第三章国家工作人员法治宣传教育、第四章青少年法治宣传教育相衔接。"
    [.nationalEducation, .cadreEducation, .socialEducation]

@[legal_model] def art4EducationTracksMapping : EnumerationMapping art4EducationTracks :=
  art4EducationTracks.mapAtoms
    [("国民教育", .nationalEducation),
     ("干部教育", .cadreEducation),
     ("社会教育", .socialEducation)]

/-- 第 4 条：三大体系纳入完整性三值核验。 -/
@[legal_model] def evalArt4LifelongSystem
    (inNational inCadre inSocial : FactStatus) : FactStatus :=
  FactStatus.all [inNational, inCadre, inSocial]

@[legal_model] def art4LifelongBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art4EducationTracks.withExpected evalArt4LifelongSystem
    "三项均成立时确认法治教育已纳入国民教育、干部教育与社会教育体系，不另设同一时点的要求。"

/-- 第 4 条全称定理。 -/
theorem art4_lifelong_system_iff (n c s : FactStatus) :
    (evalArt4LifelongSystem n c s = .established ↔
        n = .established ∧ c = .established ∧ s = .established) ∧
    (evalArt4LifelongSystem n c s = .negated ↔
        n = .negated ∨ c = .negated ∨ s = .negated) := by
  cases n <;> cases c <;> cases s <;> decide

/-- 第 5 条明列的六项法治宣传教育主要内容（含第（六）项开放兜底项）。 -/
@[legal_model, legal_non_action] inductive PublicityContentCategory where
  | xiRuleOfLawThought
  | constitutionProvisionsPrinciplesSpirit
  | legalPrinciplesInstitutionsCommonSense
  | practiceAndAchievementsOfRuleOfLaw
  | socialistAndTraditionalLegalCulture
  | otherIncludedContent
  deriving DecidableEq, Repr

@[legal_model] def art5ContentCategories : LegalModel (List PublicityContentCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 5 "1" "法治宣传教育的主要内容包括：")
    "第 5 条以六项明列法治宣传教育主要内容，其中第（六）项“其他应当纳入法治宣传教育的内容”明示开放兜底。"
    "开放兜底项需由法定或依法确定的具体内容认定，不得凭空自动授权。"
    [.xiRuleOfLawThought, .constitutionProvisionsPrinciplesSpirit,
     .legalPrinciplesInstitutionsCommonSense, .practiceAndAchievementsOfRuleOfLaw,
     .socialistAndTraditionalLegalCulture, .otherIncludedContent]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 5 "1.1" "（一）习近平法治思想；", .relatedProvision, "第 5 条第（一）项。"⟩,
      ⟨publicityFamily.source .enacted2025 5 "1.2" "（二）宪法的规定、原则和精神；", .relatedProvision, "第 5 条第（二）项。"⟩,
      ⟨publicityFamily.source .enacted2025 5 "1.3" "（三）法治原则、法律制度和法律常识；", .relatedProvision, "第 5 条第（三）项。"⟩,
      ⟨publicityFamily.source .enacted2025 5 "1.4" "（四）全面依法治国的实践和成就；", .relatedProvision, "第 5 条第（四）项。"⟩,
      ⟨publicityFamily.source .enacted2025 5 "1.5" "（五）社会主义法治文化、中华优秀传统法律文化；", .relatedProvision, "第 5 条第（五）项。"⟩,
      ⟨publicityFamily.source .enacted2025 5 "1.6" "（六）其他应当纳入法治宣传教育的内容。", .relatedProvision, "第 5 条第（六）项开放兜底。"⟩])

@[legal_model] def art5ContentCategoriesMapping : EnumerationMapping art5ContentCategories :=
  art5ContentCategories.mapAtoms
    [("习近平法治思想", .xiRuleOfLawThought),
     ("宪法的规定、原则和精神", .constitutionProvisionsPrinciplesSpirit),
     ("法治原则、法律制度和法律常识", .legalPrinciplesInstitutionsCommonSense),
     ("全面依法治国的实践和成就", .practiceAndAchievementsOfRuleOfLaw),
     ("社会主义法治文化、中华优秀传统法律文化", .socialistAndTraditionalLegalCulture),
     ("其他应当纳入法治宣传教育的内容", .otherIncludedContent)]

/-- 第 5 条：判断待宣传内容是否属于本条六类法定主要内容；前五类直接归入，第（六）项须外部核定“应当纳入”。 -/
@[legal_model] def isArt5StatutoryContent
    (cat : PublicityContentCategory) (otherShouldBeIncluded : FactStatus) : FactStatus :=
  match cat with
  | .xiRuleOfLawThought
  | .constitutionProvisionsPrinciplesSpirit
  | .legalPrinciplesInstitutionsCommonSense
  | .practiceAndAchievementsOfRuleOfLaw
  | .socialistAndTraditionalLegalCulture => .established
  | .otherIncludedContent => otherShouldBeIncluded

@[legal_model] def art5ContentBinding :
    LegalModel (PublicityContentCategory → FactStatus → FactStatus) :=
  art5ContentCategories.withExpected isArt5StatutoryContent
    "第 5 条前五项明列内容恒属主要内容；第（六）项开放兜底须经核定属于应当纳入的内容，未核定时保持未决。"

/-- 第 5 条全称定理：明确列举五项与第（六）项开放兜底的条件分化。 -/
theorem art5_statutory_content_iff (cat : PublicityContentCategory) (otherInc : FactStatus) :
    (isArt5StatutoryContent cat otherInc = .established ↔
        cat ≠ .otherIncludedContent ∨ otherInc = .established) ∧
    (isArt5StatutoryContent cat otherInc = .negated ↔
        cat = .otherIncludedContent ∧ otherInc = .negated) := by
  cases cat <;> cases otherInc <;> decide

/-! ## 三、全国与省级两级法治宣传教育规划（第 6 条） -/

/-- 第 6 条所涉规划编制层级。 -/
@[legal_model, legal_non_action] inductive PlanningRegionLevel where
  | national
  | provincialLevel
  | subProvincialLevel
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于刻画设区的市、县、乡级等非省级地方反例边界，非第 6 条明列规划编制层级"] PlanningRegionLevel.subProvincialLevel

@[legal_model] def art6PlanningLevels : LegalModel (List PlanningRegionLevel) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 6 "1"
      "国家编制全国法治宣传教育规划。")
    "第 6 条明确两级法定规划编制主体：国家（全国规划）与省、自治区、直辖市（省级相关规划）。"
    "省以下地方人民政府不依本条负有独立强制编制规划义务，而依第 45 条纳入总体部署。"
    [.national, .provincialLevel]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 6 "2"
        "省、自治区、直辖市应当依据全国法治宣传教育规划，结合实际情况制定本行政区域相关规划。",
       .relatedProvision, "第 6 条第 2 款省级规划强制编制及其双项依据要件。"⟩])

@[legal_model] def art6PlanningLevelsMapping : EnumerationMapping art6PlanningLevels :=
  art6PlanningLevels.mapAtoms
    [("全国法治宣传教育规划", .national),
     ("省、自治区、直辖市", .provincialLevel)]

/-- 第 6 条两款综合核验输出：是否负有本条法定规划编制义务 + 省级规划编制是否合规。 -/
@[legal_model] structure Art6PlanningCheck where
  mustFormulatePlan : FactStatus
  planCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 6 条规则：
- `national`：国家编制全国规划，已编制即合规；
- `provincialLevel`：省、自治区、直辖市负有强制编制义务，且须同时“依据全国法治宣传教育规划”并“结合实际情况”；
- `subProvincialLevel`：不在第 6 条强制编制主体范围内（`mustFormulatePlan = .negated`）。 -/
@[legal_model] def evalArt6Planning
    (level : Option PlanningRegionLevel)
    (planFormulated basedOnNationalPlan adaptedToLocalReality : FactStatus) : Art6PlanningCheck :=
  match level with
  | some .national =>
    { mustFormulatePlan := .established
      planCompliant := planFormulated }
  | some .provincialLevel =>
    { mustFormulatePlan := .established
      planCompliant := FactStatus.all [planFormulated, basedOnNationalPlan, adaptedToLocalReality] }
  | some .subProvincialLevel =>
    { mustFormulatePlan := .negated
      planCompliant := .negated }
  | none =>
    { mustFormulatePlan := .undetermined
      planCompliant := .undetermined }

@[legal_model] def art6PlanningBinding :
    LegalModel (Option PlanningRegionLevel → FactStatus → FactStatus → FactStatus → Art6PlanningCheck) :=
  art6PlanningLevels.withExpected evalArt6Planning
    "国家编制全国规划；省、自治区、直辖市应当依据全国规划并结合实际制定本行政区域规划；省以下不在第 6 条强制编制层级内。"

/-- 第 6 条全输出全称定理。 -/
theorem art6_planning_full_iff (lv : Option PlanningRegionLevel) (pf bn al : FactStatus) :
    ((evalArt6Planning lv pf bn al).mustFormulatePlan = .established ↔
        lv = some .national ∨ lv = some .provincialLevel) ∧
    ((evalArt6Planning lv pf bn al).mustFormulatePlan = .negated ↔
        lv = some .subProvincialLevel) ∧
    ((evalArt6Planning lv pf bn al).planCompliant = .established ↔
        (lv = some .national ∧ pf = .established) ∨
        (lv = some .provincialLevel ∧ pf = .established ∧ bn = .established ∧ al = .established)) ∧
    ((evalArt6Planning lv pf bn al).planCompliant = .negated ↔
        lv = some .subProvincialLevel ∨
        (lv = some .national ∧ pf = .negated) ∨
        (lv = some .provincialLevel ∧ (pf = .negated ∨ bn = .negated ∨ al = .negated))) := by
  cases lv with
  | none => cases pf <;> cases bn <;> cases al <;> decide
  | some l => cases l <;> cases pf <;> cases bn <;> cases al <;> decide

/-! ## 四、职责主体与鼓励支持主体二分（第 8 条，衔接第 57 条） -/

/-- 第 8 条明列的八类法治宣传教育参与主体。 -/
@[legal_model, legal_non_action] inductive PublicityActorCategory where
  | stateOrgan
  | armedForces
  | politicalParty
  | massOrganization
  | publicInstitution
  | enterprise
  | otherOrganization
  | individual
  deriving DecidableEq, Repr

/-- 第 8 条第 1 款五类强制职责主体（“应当结合各自的职责组织开展”）。 -/
@[legal_model] def art8p1MandatoryActors : LegalModel (List PublicityActorCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 8 "1"
      "国家机关和武装力量、各政党和各群团组织、事业单位，应当结合各自的职责组织开展法治宣传教育。")
    "第 8 条第 1 款对国家机关、武装力量、各政党、各群团组织与事业单位设定法定普法职责。"
    "区别于第 8 条第 2 款仅属鼓励支持对象的企业、其他组织和个人；特定主体另依第 31、44、49 条等承担特别法定义务。"
    [.stateOrgan, .armedForces, .politicalParty, .massOrganization, .publicInstitution]

@[legal_model] def art8p1MandatoryActorsMapping : EnumerationMapping art8p1MandatoryActors :=
  art8p1MandatoryActors.mapAtoms
    [("国家机关", .stateOrgan),
     ("武装力量", .armedForces),
     ("各政党", .politicalParty),
     ("各群团组织", .massOrganization),
     ("事业单位", .publicInstitution)]

@[legal_model, legal_organization_use] def art8p1MandatoryActorsRefs :
    OrganizationReferences art8p1MandatoryActorsMapping :=
  ⟨fun
    | .armedForces => some (.organizationType CnLaw.Semantics.Constitution.StateInstitutions.armedForcesType)
    | _ => none⟩

/-- 第 8 条第 2 款三类鼓励支持主体（“鼓励和支持……开展和参与”）。 -/
@[legal_model] def art8p2EncouragedActors : LegalModel (List PublicityActorCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 8 "2"
      "鼓励和支持企业、其他组织以及个人开展和参与法治宣传教育。")
    "第 8 条第 2 款对一般企业、其他组织与个人采取鼓励和支持立场，本条本身不设定普遍强制普法义务。"
    "不排除第 31、44、49 条对公共场所经营管理者、网络服务提供者、金融机构及新闻媒体等另行设定的特别法定义务。"
    [.enterprise, .otherOrganization, .individual]

@[legal_model] def art8p2EncouragedActorsMapping : EnumerationMapping art8p2EncouragedActors :=
  art8p2EncouragedActors.mapAtoms
    [("企业", .enterprise),
     ("其他组织", .otherOrganization),
     ("个人", .individual)]

/-- 第 8 条主体义务层级核验结果：区分第 1 款强制职责与第 2 款鼓励支持两档。 -/
@[legal_model] structure Art8DutyClassification where
  hasGeneralMandatoryDuty : FactStatus
  isEncouragedAndSupported : FactStatus
  deriving DecidableEq, Repr

/-- 第 8 条两款分类规则。 -/
@[legal_model] def classifyArt8Actor (actor : Option PublicityActorCategory) : Art8DutyClassification :=
  match actor with
  | some .stateOrgan | some .armedForces | some .politicalParty
  | some .massOrganization | some .publicInstitution =>
    { hasGeneralMandatoryDuty := .established
      isEncouragedAndSupported := .negated }
  | some .enterprise | some .otherOrganization | some .individual =>
    { hasGeneralMandatoryDuty := .negated
      isEncouragedAndSupported := .established }
  | none =>
    { hasGeneralMandatoryDuty := .undetermined
      isEncouragedAndSupported := .undetermined }

@[legal_model] def art8ClassificationBinding :
    LegalModel (Option PublicityActorCategory → Art8DutyClassification) :=
  art8p1MandatoryActors.withExpected classifyArt8Actor
    "将主体精确划分为第 8 条第 1 款一般强制职责主体或第 8 条第 2 款鼓励支持主体，主体类别未知时保持未决。"

/-- 第 8 条全输出全称定理。 -/
theorem art8_actor_classification_iff (a : Option PublicityActorCategory) :
    ((classifyArt8Actor a).hasGeneralMandatoryDuty = .established ↔
        a = some .stateOrgan ∨ a = some .armedForces ∨ a = some .politicalParty ∨
        a = some .massOrganization ∨ a = some .publicInstitution) ∧
    ((classifyArt8Actor a).hasGeneralMandatoryDuty = .negated ↔
        a = some .enterprise ∨ a = some .otherOrganization ∨ a = some .individual) ∧
    ((classifyArt8Actor a).isEncouragedAndSupported = .established ↔
        a = some .enterprise ∨ a = some .otherOrganization ∨ a = some .individual) ∧
    ((classifyArt8Actor a).isEncouragedAndSupported = .negated ↔
        a = some .stateOrgan ∨ a = some .armedForces ∨ a = some .politicalParty ∨
        a = some .massOrganization ∨ a = some .publicInstitution) := by
  cases a with
  | none => decide
  | some x => cases x <;> decide

/-- 跨条窄边界定理（第 8 条第 2 款 × 既有第 57 条 `shouldIssuePublicityPrompt`）：
仅将第 8 条第 2 款“无一般强制职责（`hasGeneralMandatoryDuty = .negated`）”代入第 57 条入口时，
不会单凭第 8 条一般职责触发普法提示。本定理不涵盖第 29、31、44、49 条等特别法定义务，
亦不推定任一企业当然属于或不当然属于第 57 条“同级单位”。 -/
theorem art8p2_encouraged_actor_exempt_from_art57_prompt
    (issuerLevel : Option AdminLevel) (isSameLevel unfulfilledDuty : FactStatus)
    (a : PublicityActorCategory)
    (hEnc : a = .enterprise ∨ a = .otherOrganization ∨ a = .individual) :
    shouldIssuePublicityPrompt issuerLevel isSameLevel
      (classifyArt8Actor (some a)).hasGeneralMandatoryDuty unfulfilledDuty = .negated := by
  rcases hEnc with rfl | rfl | rfl <;>
    (cases issuerLevel with
     | none => cases isSameLevel <;> cases unfulfilledDuty <;> decide
     | some lv => cases lv <;> cases isSameLevel <;> cases unfulfilledDuty <;> decide)

/-! ## 五、“谁执法谁普法”、涉外普法、合规底线与表彰奖励（第 9—12 条） -/

/-- 第 9 条：“谁执法谁普法”普法责任制核验。 -/
@[legal_model] def appliesArt9ResponsibilitySystem
    (isStateOrgan exercisesEnforcementOrStatutoryDuty : FactStatus) : FactStatus :=
  FactStatus.and isStateOrgan exercisesEnforcementOrStatutoryDuty

@[legal_model] def art9ResponsibilityBinding :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 9 "1"
      "国家机关按照“谁执法谁普法”的精神，实行普法责任制。")
    "国家机关实行普法责任制。本函数核对具体任务是否同时属于国家机关及其执法或法定履职范围。"
    "本条责任制适用于国家机关；群团组织、企事业单位按第 8、27、31 条等对应条款确定义务。"
    appliesArt9ResponsibilitySystem
    (externalFacts := ["主体是否属于国家机关及其法定执法/履职范围。"])

/-- 第 9 条全称定理。 -/
theorem art9_responsibility_system_iff (so enf : FactStatus) :
    (appliesArt9ResponsibilitySystem so enf = .established ↔
        so = .established ∧ enf = .established) ∧
    (appliesArt9ResponsibilitySystem so enf = .negated ↔
        so = .negated ∨ enf = .negated) := by
  cases so <;> cases enf <;> decide

/-- 第 10 条涉外法治宣传教育与国际交流合作双款输出：严格区分第 2 款“国家鼓励和支持”与具体交流活动是否已实际举办。 -/
@[legal_model] structure Art10ForeignRelatedStatus where
  foreignRelatedPublicityStrengthened : FactStatus
  stateEncouragesAndSupportsExchange : FactStatus
  exchangeActivityOccurred : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt10ForeignRelated
    (internationalCommEnhanced chineseConceptsExplained
     stateEncouragesAndSupports exchangeActivityOccurred : FactStatus) :
    Art10ForeignRelatedStatus :=
  { foreignRelatedPublicityStrengthened := FactStatus.and internationalCommEnhanced chineseConceptsExplained
    stateEncouragesAndSupportsExchange := stateEncouragesAndSupports
    exchangeActivityOccurred := exchangeActivityOccurred }

@[legal_model] def art10ForeignRelatedBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art10ForeignRelatedStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 10 "1"
      "国家加强涉外法治宣传教育，提升法治文化国际传播能力，积极阐释中国特色涉外法治理念、主张和成功实践。")
    "第 10 条第 1 款要求加强涉外法治宣传教育（提升国际传播能力并阐释中国特色涉外法治理念主张实践）；第 2 款独立核验国家是否鼓励支持国际交流合作，不与交流活动是否已举办混同。"
    "国家已鼓励支持但项目尚未举办时第 2 款鼓励支持仍为成立；民间自发举办但国家鼓励支持未核定时鼓励支持保持未决。"
    evalArt10ForeignRelated
    (supporting := [
      ⟨publicityFamily.source .enacted2025 10 "2" "国家鼓励和支持开展法治宣传教育国际交流合作。",
       .relatedProvision, "第 10 条第 2 款国家鼓励和支持国际交流合作条款。"⟩])
    (externalFacts := ["是否提升法治文化国际传播能力、是否阐释中国特色涉外法治理念主张实践、国家是否鼓励支持国际交流合作、具体交流活动是否已举办。"])

/-- 第 10 条全输出全称定理（显性分离国家鼓励支持与活动实际举办两项事实）。 -/
theorem art10_foreign_related_iff (comm expl enc act : FactStatus) :
    ((evalArt10ForeignRelated comm expl enc act).foreignRelatedPublicityStrengthened = .established ↔
        comm = .established ∧ expl = .established) ∧
    ((evalArt10ForeignRelated comm expl enc act).foreignRelatedPublicityStrengthened = .negated ↔
        comm = .negated ∨ expl = .negated) ∧
    ((evalArt10ForeignRelated comm expl enc act).stateEncouragesAndSupportsExchange = enc) ∧
    ((evalArt10ForeignRelated comm expl enc act).exchangeActivityOccurred = act) ∧
    (evalArt10ForeignRelated .established .established .established .negated =
      ⟨.established, .established, .negated⟩) ∧
    (evalArt10ForeignRelated .established .established .undetermined .established =
      ⟨.established, .undetermined, .established⟩) := by
  cases comm <;> cases expl <;> cases enc <;> cases act <;> decide

/-- 第 11 条明列的开展法治宣传教育三项强制合规底线。 -/
@[legal_model, legal_non_action] inductive Art11ComplianceFloor where
  | constitutionAndLaws
  | publicOrder
  | socialMorality
  deriving DecidableEq, Repr

@[legal_model] def art11ComplianceFloors : LegalModel (List Art11ComplianceFloor) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 11 "1"
      "开展法治宣传教育，应当遵守宪法和法律，遵守公共秩序，尊重社会公德。")
    "第 11 条为一切法治宣传教育活动设定三项并列合规底线：遵守宪法和法律、遵守公共秩序、尊重社会公德。"
    "违反任一项即违反第 11 条，但是否触发第 62 条责令制止与批评教育另须满足“造成不良社会影响”要件。"
    [.constitutionAndLaws, .publicOrder, .socialMorality]

@[legal_model] def art11ComplianceFloorsMapping : EnumerationMapping art11ComplianceFloors :=
  art11ComplianceFloors.mapAtoms
    [("遵守宪法和法律", .constitutionAndLaws),
     ("遵守公共秩序", .publicOrder),
     ("尊重社会公德", .socialMorality)]

/-- 第 11 条合规判定：三项底线全部成立方为合规，任一否定即违规。 -/
@[legal_model] def evalArt11Compliance
    (obeysConstAndLaw obeysPublicOrder respectsSocialMorality : FactStatus) : FactStatus :=
  FactStatus.all [obeysConstAndLaw, obeysPublicOrder, respectsSocialMorality]

@[legal_model] def art11ComplianceBinding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art11ComplianceFloors.withExpected evalArt11Compliance
    "开展法治宣传教育同时遵守宪法和法律、遵守公共秩序、尊重社会公德时合规；任一底线被否定即违规，无否定但仍有待核项时保持未决。"

/-- 第 11 条全称定理（附第 62 条无不良社会影响时不触发处置的跨条对照）。 -/
theorem art11_compliance_iff (l o m : FactStatus) :
    (evalArt11Compliance l o m = .established ↔
        l = .established ∧ o = .established ∧ m = .established) ∧
    (evalArt11Compliance l o m = .negated ↔
        l = .negated ∨ o = .negated ∨ m = .negated) ∧
    (evalArt11Compliance .established .negated .established = .negated ∧
     evalArt62 true false = []) := by
  cases l <;> cases o <;> cases m <;> decide

/-- 第 12 条明列的表彰奖励对象与方式。 -/
@[legal_model, legal_non_action] inductive CommendationRecipient where
  | unit
  | individual
  deriving DecidableEq, Repr

@[legal_model] def art12Recipients : LegalModel (List CommendationRecipient) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 12 "1"
      "对在法治宣传教育工作中做出显著成绩的单位和个人，按照国家有关规定给予表彰、奖励。")
    "第 12 条明确在法治宣传教育工作中做出显著成绩的单位和个人，按国家有关规定给予表彰、奖励。"
    "需同时具备“做出显著成绩”与“符合国家有关规定”两项前提。"
    [.unit, .individual]

@[legal_model] def art12RecipientsMapping : EnumerationMapping art12Recipients :=
  art12Recipients.mapAtoms
    [("单位", .unit),
     ("个人", .individual)]

/-- 第 12 条表彰奖励资格核验。 -/
@[legal_model] def eligibleForArt12Commendation
    (recipient : Option CommendationRecipient)
    (outstandingAchievement meetsNationalRules : FactStatus) : FactStatus :=
  let recOk : FactStatus := match recipient with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [recOk, outstandingAchievement, meetsNationalRules]

@[legal_model] def art12CommendationBinding :
    LegalModel (Option CommendationRecipient → FactStatus → FactStatus → FactStatus) :=
  art12Recipients.withExpected eligibleForArt12Commendation
    "在法治宣传教育工作中做出显著成绩且符合国家有关规定的单位或个人，依法给予表彰、奖励。"

/-- 第 12 条全称定理。 -/
theorem art12_commendation_iff
    (rec : Option CommendationRecipient) (ach rules : FactStatus) :
    (eligibleForArt12Commendation rec ach rules = .established ↔
        rec.isSome ∧ ach = .established ∧ rules = .established) ∧
    (eligibleForArt12Commendation rec ach rules = .negated ↔
        ach = .negated ∨ rules = .negated) := by
  cases rec with
  | none => cases ach <;> cases rules <;> decide
  | some r => cases r <;> cases ach <;> cases rules <;> decide

/-! ## 六、逐款核对抽取记录

抽取主体和关系仅用于定位及比对。第 8、10 条的鼓励支持和第 12 条的表彰奖励
在抽取层标为 permission，不据此推导许可、裁量范围或新的义务主体。 -/

/-- 第 1 条末句是立法依据与制定行为，不列作第六项目的。
抽取事项只保留“制定本法以……”及五项目的，不能由此反推已抽取宪法依据。 -/
@[legal_model] def art1Enactment : LegalModel (List Action) :=
  art1Purposes.withExpected [.enact] "本法以宪法为制定依据。"

@[legal_model] def art1EnactmentMapping : EnumerationMapping art1Enactment :=
  art1Enactment.mapSingle "根据宪法，制定本法"

@[norm_projection] def art1PurposesProjection : EnumerationProjection art1Purposes :=
  art1PurposesMapping.statement .purpose "国家"
    (decode := art1PurposesMapping.decodeStrippedSplit "，" "制定本法以" "" "为了")
    (variants := [(fun t => t.replace "制定本法以" "", none)])

/-- 第 2 条指导思想各组成部分和后两项目标分别定位。目标不转为个案合规前提。 -/
@[legal_model, legal_non_action] inductive PublicityGuidance where
  | partyLeadership
  | marxismLeninism
  | maoZedongThought
  | dengXiaopingTheory
  | threeRepresents
  | scientificOutlookOnDevelopment
  | xiThoughtOnSocialism
  | xiRuleOfLawThought
  | socialistRuleOfLawSpirit
  | socialConsensusAndBasicNorm
  | legalEnvironmentForModernization
  deriving DecidableEq, Repr

@[legal_model] def art2Guidance : LegalModel (List PublicityGuidance) :=
  art2GuidingBinding.withExpected
    [.partyLeadership, .marxismLeninism, .maoZedongThought, .dengXiaopingTheory,
     .threeRepresents, .scientificOutlookOnDevelopment, .xiThoughtOnSocialism,
     .xiRuleOfLawThought, .socialistRuleOfLawSpirit, .socialConsensusAndBasicNorm,
     .legalEnvironmentForModernization]
    "区分党的领导、六项指导思想、贯彻与弘扬的内容，以及社会共识和现代化建设法治环境目标。"

@[legal_model] def art2GuidanceMapping : EnumerationMapping art2Guidance :=
  art2Guidance.mapAtoms
    [("法治宣传教育坚持中国共产党的领导", .partyLeadership),
     ("坚持以马克思列宁主义", .marxismLeninism), ("毛泽东思想", .maoZedongThought),
     ("邓小平理论", .dengXiaopingTheory), ("“三个代表”重要思想", .threeRepresents),
     ("科学发展观", .scientificOutlookOnDevelopment),
     ("习近平新时代中国特色社会主义思想为指导", .xiThoughtOnSocialism),
     ("贯彻习近平法治思想", .xiRuleOfLawThought),
     ("弘扬社会主义法治精神", .socialistRuleOfLawSpirit),
     ("推动法治成为社会共识和基本准则", .socialConsensusAndBasicNorm),
     ("为全面建设社会主义现代化国家营造良好法治环境", .legalEnvironmentForModernization)]

@[norm_projection] def art2GuidanceProjection : EnumerationProjection art2Guidance :=
  art2GuidanceMapping.statement .purpose "法治宣传教育工作"
    (decode := fun text => do
      let [leadership, ideology, thought, spirit, consensus, environment] := text.splitOn "，" | none
      let lead ← art2GuidanceMapping.decodeWrapped "法治宣传教育" "" leadership
      let ideas ← art2GuidanceMapping.decodeParts "、" ["", "", "", "", "", ""] ideology
      let goals ← [thought, spirit, consensus, environment].mapM art2GuidanceMapping.decode
      return lead ++ ideas ++ goals.flatten)
    (variants := [(fun t => t.replace "、科学发展观" "", none)])

/-- 第 3 条的工作原则、价值要求和五方机制。沿用五种角色，不将践行核心价值观
混入任一角色，也不把原有四组原则的核验扩大解释为全部要求的核验。 -/
@[legal_model, legal_non_action] inductive PublicityFrameworkElement where
  | peopleCentered
  | serveOverallInterests
  | integrityAndInnovation
  | governanceAndPractice
  | lawAndVirtue
  | stateLawAndPartyRules
  | coreSocialistValues
  | mechanism (role : WorkMechanismRole)
  deriving DecidableEq, Repr

@[legal_model] def art3Elements : LegalModel (List PublicityFrameworkElement) :=
  art3MechanismRoles.withExpected
    ([.peopleCentered, .serveOverallInterests, .integrityAndInnovation, .governanceAndPractice,
      .lawAndVirtue, .stateLawAndPartyRules, .coreSocialistValues] ++
      art3MechanismRoles.expected.map PublicityFrameworkElement.mechanism)
    "分别核对以人民为中心、服务大局、守正创新、三项融合统一要求、核心价值观及工作机制。"

@[legal_model] def art3ElementsMapping : EnumerationMapping art3Elements :=
  art3Elements.mapAtoms
    [("法治宣传教育坚持以人民为中心", .peopleCentered), ("服务大局", .serveOverallInterests),
     ("守正创新", .integrityAndInnovation), ("坚持与依法治理、法治实践相融合", .governanceAndPractice),
     ("坚持依法治国和以德治国相结合", .lawAndVirtue),
     ("坚持依法治国和依规治党有机统一", .stateLawAndPartyRules),
     ("践行社会主义核心价值观", .coreSocialistValues),
     ("健全党委领导", .mechanism .partyCommitteeLeadership),
     ("人大监督", .mechanism .npcSupervision), ("政府主导", .mechanism .governmentLeading),
     ("各方协同", .mechanism .multiPartyCoordination),
     ("社会参与的工作机制", .mechanism .socialParticipation)]

@[norm_projection] def art3ElementsProjection : EnumerationProjection art3Elements :=
  art3ElementsMapping.statement .purpose "法治宣传教育工作"
    (decode := fun text => do
      let [principles, practice, virtue, unity, values, mechanism] := text.splitOn "，" | none
      let basis ← art3ElementsMapping.decodeParts "、" ["法治宣传教育", "", ""] principles
      let common ← [practice, virtue, unity, values].mapM art3ElementsMapping.decode
      let roles ← art3ElementsMapping.decodeParts "、" ["", "", "", "", ""] mechanism
      return basis ++ common.flatten ++ roles)
    (variants := [(fun t => t.replace "践行社会主义核心价值观，" "", none),
                  (fun t => t.replace "、各方协同" "", none)])

/-- 终身制度和三项纳入范围分开定位。 -/
@[legal_model, legal_non_action] inductive LifelongEducationElement where
  | citizenLifelongSystem
  | inclusion (track : EducationSystemTrack)
  deriving DecidableEq, Repr

@[legal_model] def art4System : LegalModel (List LifelongEducationElement) :=
  art4EducationTracks.withExpected
    (.citizenLifelongSystem :: art4EducationTracks.expected.map LifelongEducationElement.inclusion)

@[legal_model] def art4SystemMapping : EnumerationMapping art4System :=
  art4System.mapAtoms
    [("国家实行公民终身法治教育制度", .citizenLifelongSystem),
     ("将法治教育纳入国民教育", .inclusion .nationalEducation),
     ("干部教育", .inclusion .cadreEducation), ("社会教育体系", .inclusion .socialEducation)]

@[norm_projection] def art4SystemProjection : EnumerationProjection art4System :=
  art4SystemMapping.statement .duty "国家"
    (decode := fun text => do
      let [system, tracks] := text.splitOn "，" | none
      let rule ← art4SystemMapping.decodeWrapped "国家" "" system
      let included ← art4SystemMapping.decodeParts "、" ["", "", ""] tracks
      return rule ++ included)
    (proceduralTiming := some "终身")
    (variants := [(fun t => t.replace "、干部教育" "", none)])

/-- 实际引文只到冒号。将已有六项的逐项法源按印刷顺序复原为第 1 款全文，
使事项词项在正文中也有独立坐标，保留原始 1.1 至 1.6 路径。 -/
@[legal_model] def art5PrintedContent : LegalModel (List PublicityContentCategory) :=
  art5ContentCategories.atSource
    (publicityFamily.source .enacted2025 5 "1"
      (String.intercalate "\n" (art5ContentCategories.quotation ::
        art5ContentCategories.supporting.map LawSource.SourceText.quotation)))
    art5ContentCategories.expected

@[legal_model] def art5PrintedMapping : EnumerationMapping art5PrintedContent :=
  art5ContentCategoriesMapping.rebind rfl

/-- 第 5 条统领句确定六类内容的共同范围。实际记录以统领句作引文，
事项字段合并了全部六项，逐项解码后才能核对该范围。 -/
@[legal_model] def art5ContentHeading : EnumerationMapping art5ContentCategories :=
  art5ContentCategories.mapSingle "法治宣传教育的主要内容包括："

@[norm_projection] def art5ContentProjection : EnumerationProjection art5ContentCategories :=
  art5ContentCategoriesMapping.statement .composition "法治宣传教育"
    (decode := fun text => do
      let [heading, items] := text.splitOn "：" | none
      let scope ← art5ContentHeading.decodeWrapped "法治宣传教育的" "：" heading
      let contents ← art5PrintedMapping.decodeSplit "；" "" "" items
      guard (contents.length == scope.length)
      return contents)
    (variants := [(fun t => t.replace "；其他应当纳入法治宣传教育的内容" "", none),
                  (fun t => t.replace "应当纳入" "可以纳入", none)])

/-- 第 6 条第 1 款只核对全国规划的编制。 -/
@[legal_model] def art6NationalPlan : LegalModel (List PlanningRegionLevel) :=
  art6PlanningLevels.withExpected [.national] "国家编制全国法治宣传教育规划。"

@[legal_model] def art6NationalPlanMapping : EnumerationMapping art6NationalPlan :=
  art6NationalPlan.mapSingle "国家编制全国法治宣传教育规划"

@[norm_projection] def art6NationalPlanProjection : EnumerationProjection art6NationalPlan :=
  art6NationalPlanMapping.statement .duty "国家"
    (decode := art6NationalPlanMapping.decodeWrapped "国家")
    (wrongActors := ["省、自治区、直辖市"])

/-- 对应省级分支的全国规划依据、实际情况和本行政区域规划三个独立核验维度。 -/
@[legal_model, legal_non_action] inductive ProvincialPlanningElement where
  | nationalPlanBasis
  | localCircumstances
  | regionalPlan
  deriving DecidableEq, Repr

@[legal_model] def art6RegionalPlan : LegalModel (List ProvincialPlanningElement) :=
  art6PlanningLevels.atSource
    (publicityFamily.source .enacted2025 6 "2"
      "省、自治区、直辖市应当依据全国法治宣传教育规划，结合实际情况制定本行政区域相关规划。")
    [.nationalPlanBasis, .localCircumstances, .regionalPlan]
    "省、自治区、直辖市制定本行政区域相关规划须依据全国规划且结合实际情况。"

@[legal_model] def art6RegionalPlanMapping : EnumerationMapping art6RegionalPlan :=
  art6RegionalPlan.mapAtoms
    [("省、自治区、直辖市应当依据全国法治宣传教育规划", .nationalPlanBasis),
     ("结合实际情况", .localCircumstances), ("制定本行政区域相关规划", .regionalPlan)]

@[norm_projection] def art6RegionalPlanProjection : EnumerationProjection art6RegionalPlan :=
  art6RegionalPlanMapping.statement .duty "省、自治区、直辖市"
    (decode := fun text => do
      let [basis, formulation] := text.splitOn "，" | none
      let plan ← art6RegionalPlanMapping.decodeWrapped "省、自治区、直辖市应当" "" basis
      let localPlan ← art6RegionalPlanMapping.decodeChain ["结合实际情况"] formulation
      return plan ++ localPlan)
    (prerequisites := ["依据全国法治宣传教育规划"])
    (wrongActors := ["省、自治区"])
    (variants := [(fun t => t.replace "结合实际情况" "", none)])

/-- 第 8 条保留主体间的并列词，分别核对五类职责主体和三类鼓励支持对象。 -/
@[legal_model] def art8DutySubjects : EnumerationMapping art8p1MandatoryActors :=
  art8p1MandatoryActors.mapAtoms
    [("国家机关", .stateOrgan), ("和武装力量", .armedForces),
     ("各政党", .politicalParty), ("和各群团组织", .massOrganization), ("事业单位", .publicInstitution)]

@[norm_projection] def art8DutySubjectsProjection : EnumerationProjection art8p1MandatoryActors :=
  art8DutySubjects.subject .duty "结合各自的职责组织开展法治宣传教育"
    (decode := fun text => do
      let [first, second, last] := text.splitOn "、" | none
      let state ← art8DutySubjects.decodeChain ["国家机关"] first
      let groups ← art8DutySubjects.decodeChain ["各政党"] second
      let institution ← art8DutySubjects.decode last
      return state ++ groups ++ institution)
    (prerequisites := ["结合各自的职责"])
    (wrongStatements := ["组织开展法治宣传教育"])

@[legal_model] def art8DutyWork : LegalModel (List Action) :=
  art8p1MandatoryActors.withExpected [.organize, .conduct]
    "各主体结合各自职责组织开展法治宣传教育。"

@[legal_model] def art8DutyWorkMapping : EnumerationMapping art8DutyWork :=
  art8DutyWork.mapAtoms [("应当结合各自的职责组织", .organize), ("开展法治宣传教育", .conduct)]

@[norm_projection] def art8DutyWorkProjection : EnumerationProjection art8DutyWork :=
  art8DutyWorkMapping.statement .duty "国家机关和武装力量、各政党和各群团组织、事业单位"
    (decode := fun text => art8DutyWorkMapping.decodeChain ["应当结合各自的职责组织"] ("应当" ++ text))
    (prerequisites := ["结合各自的职责"])
    (variants := [(fun t => t.replace "组织" "", none)])

@[legal_model] def art8ParticipationSubjects : EnumerationMapping art8p2EncouragedActors :=
  art8p2EncouragedActors.mapAtoms
    [("企业", .enterprise), ("其他组织", .otherOrganization), ("以及个人", .individual)]

@[norm_projection] def art8ParticipationSubjectsProjection : EnumerationProjection art8p2EncouragedActors :=
  art8ParticipationSubjects.subject .permission "开展和参与法治宣传教育"
    (decode := fun text => do
      let [business, others] := text.splitOn "、" | none
      let enterprise ← art8ParticipationSubjects.decode business
      let rest ← art8ParticipationSubjects.decodeChain ["其他组织"] others
      return enterprise ++ rest)
    (wrongStatements := ["开展法治宣传教育"])

/-- 鼓励和支持同时指向开展、参与两种形式，不要求同一主体兼做两者。 -/
@[legal_model, legal_non_action] inductive PublicityParticipationMode where
  | conducting
  | participating
  deriving DecidableEq, Repr

@[legal_model] def art8Participation : LegalModel (List PublicityParticipationMode) :=
  art8p2EncouragedActors.withExpected [.conducting, .participating]

@[legal_model] def art8ParticipationMapping : EnumerationMapping art8Participation :=
  art8Participation.mapAtoms [("开展", .conducting), ("和参与法治宣传教育", .participating)]

@[legal_model] def art8ParticipationSupport : EnumerationMapping art8Participation :=
  art8Participation.mapSingle "鼓励和支持"

@[norm_projection] def art8ParticipationProjection : EnumerationProjection art8Participation :=
  art8ParticipationMapping.statement .permission "企业、其他组织以及个人"
    (decode := art8ParticipationMapping.decodeChain ["开展"])
    (wrongActors := ["企业、其他组织"])
    (variants := [(fun t => t.replace "和参与" "", none)])

/-- 第 9 条区分责任分配原则与制度。抽取主体是国家机关，原有两输入函数
核对具体履职场景，不用是否已实施执法行为限制法定主体。 -/
@[legal_model] def art9Responsibility : LegalModel (List Action) :=
  art9ResponsibilityBinding.withExpected [.beResponsible, .implement]
    "国家机关按照谁执法谁普法的精神实行普法责任制。"

@[legal_model] def art9ResponsibilityMapping : EnumerationMapping art9Responsibility :=
  art9Responsibility.mapAtoms
    [("国家机关按照“谁执法谁普法”的精神", .beResponsible), ("实行普法责任制", .implement)]

@[norm_projection] def art9ResponsibilityProjection : EnumerationProjection art9Responsibility :=
  art9ResponsibilityMapping.statement .duty "国家机关"
    (decode := art9ResponsibilityMapping.decodeParts "，" ["国家机关", ""])
    (wrongActors := ["执法机关"])

/-- 第 10 条第 1 款的总体方向、传播能力与积极阐释的三类对象。 -/
@[legal_model, legal_non_action] inductive ForeignPublicityElement where
  | foreignRelatedEducation
  | internationalCommunicationCapacity
  | concepts
  | positions
  | successfulPractice
  deriving DecidableEq, Repr

@[legal_model] def art10ForeignPublicity : LegalModel (List ForeignPublicityElement) :=
  art10ForeignRelatedBinding.withExpected
    [.foreignRelatedEducation, .internationalCommunicationCapacity, .concepts, .positions, .successfulPractice]
    "加强涉外普法，提升传播能力，积极阐释中国特色涉外法治理念、主张和成功实践。"

@[legal_model] def art10ForeignPublicityMapping : EnumerationMapping art10ForeignPublicity :=
  art10ForeignPublicity.mapAtoms
    [("国家加强涉外法治宣传教育", .foreignRelatedEducation),
     ("提升法治文化国际传播能力", .internationalCommunicationCapacity),
     ("积极阐释中国特色涉外法治理念", .concepts), ("主张", .positions), ("和成功实践", .successfulPractice)]

@[norm_projection] def art10ForeignPublicityProjection : EnumerationProjection art10ForeignPublicity :=
  art10ForeignPublicityMapping.statement .duty "国家"
    (decode := fun text => do
      let [education, capacity, objects] := text.splitOn "，" | none
      let main ← art10ForeignPublicityMapping.decodeWrapped "国家" "" education
      let ability ← art10ForeignPublicityMapping.decode capacity
      let [concepts, rest] := objects.splitOn "、" | none
      let ideas ← art10ForeignPublicityMapping.decode concepts
      let more ← art10ForeignPublicityMapping.decodeChain ["主张"] rest
      return main ++ ability ++ ideas ++ more)
    (variants := [(fun t => t.replace "和成功实践" "", none)])

/-- 第 10 条第 2 款的两个政策对象，均不表示已发生交流活动。 -/
@[legal_model, legal_non_action] inductive InternationalPublicityField where
  | exchange
  | cooperation
  deriving DecidableEq, Repr

@[legal_model] def art10Exchange : LegalModel (List InternationalPublicityField) :=
  art10ForeignRelatedBinding.atSource
    (publicityFamily.source .enacted2025 10 "2" "国家鼓励和支持开展法治宣传教育国际交流合作。")
    [.exchange, .cooperation] "国家鼓励和支持法治宣传教育领域的国际交流合作。"

@[legal_model] def art10ExchangeMapping : EnumerationMapping art10Exchange :=
  art10Exchange.mapAtoms [("开展法治宣传教育国际交流", .exchange), ("合作", .cooperation)]

@[legal_model] def art10ExchangeSupport : EnumerationMapping art10Exchange :=
  art10Exchange.mapSingle "国家鼓励和支持"

@[norm_projection] def art10ExchangeProjection : EnumerationProjection art10Exchange :=
  art10ExchangeMapping.statement .permission "国家"
    (decode := fun text => do
      let activities ← text.dropPrefix? "鼓励和支持"
      art10ExchangeMapping.decodeChain ["开展法治宣传教育国际交流"] activities.toString)
    (variants := [(fun t => t.replace "鼓励和支持" "应当", none)])

/-- 第 11 条以开展活动为适用范围，三项底线共用“应当”。 -/
@[legal_model] def art11ActivityMapping : EnumerationMapping art11ComplianceFloors :=
  art11ComplianceFloors.mapSingle "开展法治宣传教育，应当"

@[norm_projection] def art11ComplianceProjection : EnumerationProjection art11ComplianceFloors :=
  art11ComplianceFloorsMapping.statement .duty "开展法治宣传教育的单位或个人"
    (decode := art11ComplianceFloorsMapping.decodeParts "，" ["", "", ""])
    (variants := [(fun t => t.replace "，尊重社会公德" "", none)])

/-- 第 12 条的成绩条件适用于两类对象，国家有关规定约束表彰、奖励。
抽取主体“国家”仅为核对标签，条文没有具体列出授予机关。 -/
@[legal_model, legal_non_action] inductive CommendationElement where
  | outstandingAchievement
  | recipient (kind : CommendationRecipient)
  | nationalRules
  | recognition (form : Action)
  deriving DecidableEq, Repr

@[legal_model] def art12Recognition : LegalModel (List CommendationElement) :=
  art12Recipients.withExpected
    [.outstandingAchievement, .recipient .unit, .recipient .individual, .nationalRules,
     .recognition .award, .recognition .reward]

@[legal_model] def art12RecognitionMapping : EnumerationMapping art12Recognition :=
  art12Recognition.mapAtoms
    [("对在法治宣传教育工作中做出显著成绩的", .outstandingAchievement),
     ("单位", .recipient .unit), ("和个人", .recipient .individual),
     ("按照国家有关规定", .nationalRules), ("给予表彰", .recognition .award), ("奖励", .recognition .reward)]

@[norm_projection] def art12RecognitionProjection : EnumerationProjection art12Recognition :=
  art12RecognitionMapping.statement .permission "国家"
    (decode := fun text => do
      let [people, forms] := text.splitOn "，" | none
      let recipients ← art12RecognitionMapping.decodeChain ["对在法治宣传教育工作中做出显著成绩的", "单位"] people
      let [commend, reward] := forms.splitOn "、" | none
      let first ← art12RecognitionMapping.decodeChain ["按照国家有关规定"] commend
      let second ← art12RecognitionMapping.decode reward
      return recipients ++ first ++ second)
    (prerequisites := ["在法治宣传教育工作中做出显著成绩"])
    (variants := [(fun t => t.replace "按照国家有关规定" "", none),
                  (fun t => t.replace "、奖励" "", none)])

end CnLaw.Semantics.Constitutional.LegalPublicity
