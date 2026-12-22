import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国国家通用语言文字法》总则建模（第1至9条）

全国目录编号 `cn_02_036`，2000年10月31日通过，2025年12月27日第十四届全国人民代表大会常务委员会
第十九次会议修订，自 2026 年 1 月 1 日起施行（版别日 `2026-01-01`）。官方发布文本见中国人大网
`http://www.npc.gov.cn/npc/c2/c30834/202512/t20251227_450731.html`，引文逐字核对自固定镜像
`lexifina/china-law@8cfb75cf/法律/国家通用语言文字法`。

## 已建模条款与阅读导航
1. **第1条（立法目的与宪法依据）**：规范化标准化健康发展、社会生活与民族地区经济文化交流、铸牢中华民族共同体意识、坚定文化自信及“根据宪法”。
2. **第2条（国家通用语言文字的法定定义）**：明确限定为“普通话”和“规范汉字”两项法定全国通用语言文字要素。
3. **第3条（国家推广普及职责）**：国家推广普及国家通用语言文字的总括任务。
4. **第4条（公民学习使用权、普遍禁止妨碍义务与国家条件提供）**：第1款区分公民权利与任何组织或个人不得妨碍之普遍禁令（与第31条罚则衔接）；第2款国家提供条件义务。
5. **第5条（党的领导与使用“五个有利于”准则）**：第1款坚持党的领导；第2款五项“有利于”使用准则。
6. **第6条（国家五项管理建设职能）**：规范标准颁布、社会应用管理、教学科研支持、信息化数字化智能化建设（2025年修订新增）及规范丰富发展。
7. **第7条（县级以上规划预算、各级政府推广与三类重点地区保障）**：严格区分第1款“县级以上人民政府”规划与本级预算硬义务（乡级不落入）、第2款“各级人民政府及其有关部门”推广普及职责及第3款民族地区、农村地区、边远地区三类重点保障地区。
8. **第8条（突出贡献表彰奖励与“每年9月的第三周”宣传周双口径日历对照）**：第1款按国家有关规定表彰奖励；第2款“每年9月的第三周”使用 `CnLaw.Kernel.TimePeriod.Ymd` 与 `Ymd.dayOfWeek?` 如实并列两种未核验候选日历算法（`mondayCalendarWeek` 自然周含首残周 vs `ordinalSevenDayBlock` 月内第15至21日），并证出仅凭法律条文文本在 2026 年 `2026-09-14` 与 `2026-09-21` 上两算法结论相反；同时注明教育部等九部门 2026 年通知已明确当年实务日期为 9 月 14 日至 20 日，故不据此认定当年实务日期未定或已有立法瑕疵。
9. **第9条（各民族使用发展本民族语言文字自由与少数民族语言文字使用跨法依据）**：第1款确立各民族普遍语言文字自由（含汉族及各少数民族）；第2款以独立字段区分是否属“少数民族语言文字的使用”，分别刻画不适用、待核与依宪法/民族区域自治法/其他法律合规使用。

## 共用计算口径与模型边界
- 事实条件统一采用三态 `FactStatus`；第8条公历日期采用 `Ymd`，非法日期 fail-closed 返回 `.undetermined`。
- 第8条第2款的两种周次口径均以 `status := .unverified` 登记为 `Interpretation.Candidate`，不代替国家语委或立法机关择定唯一解释。
-/

namespace CnLaw.Semantics.Constitutional.CommonLanguage.GeneralPrinciples

open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "将逐项三值事实按强克林析取汇总，不设定实体法律分类"]
private def anyFact {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

@[legal_auxiliary "强克林析取成立的通用分解，用于枚举项全称核验证明"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强克林合取消解为否定的通用分解，用于锁定三态未决不被折叠为否定"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "将星期映射为距周一的偏移天数（周一=0至周日=6），用于精确计算自然周序号"]
def mondayOffset : DayOfWeek → Nat
  | .monday => 0
  | .tuesday => 1
  | .wednesday => 2
  | .thursday => 3
  | .friday => 4
  | .saturday => 5
  | .sunday => 6

/-! ## 第1条：立法目的与宪法依据 -/

/-- 第1条立法目的与宪法依据的核验输入。 -/
@[legal_model] structure Art1PurposeFacts where
  promotesStandardizationAndHealthyDev : FactStatus
  servesSocialAndInterethnicExchange : FactStatus
  forgesChineseNationalCommunity : FactStatus
  firmsCulturalConfidence : FactStatus
  groundedInConstitution : FactStatus
  deriving DecidableEq, Repr

/-- 第1条规则：推动规范化标准化健康发展、促进社会生活和各民族各地区经济文化交流、
铸牢中华民族共同体意识、坚定文化自信与“根据宪法”五要素合取。 -/
@[legal_model] def art1PurposeModel : LegalModel (Art1PurposeFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 1, "1"⟩, "为了推动国家通用语言文字的规范化、标准化及其健康发展，更好发挥国家通用语言文字在社会生活和促进各民族、各地区经济文化交流中的作用，铸牢中华民族共同体意识，坚定文化自信，根据宪法，制定本法。"⟩
    "第1条确立本法四项立法目的及“根据宪法”之宪制依据，五项要素呈合取关系。"
    "仅刻画立法目的与宪法依据结构，不替代具体行为规范。"
    (fun f => FactStatus.all
      [f.promotesStandardizationAndHealthyDev, f.servesSocialAndInterethnicExchange,
       f.forgesChineseNationalCommunity, f.firmsCulturalConfidence, f.groundedInConstitution])
    (externalFacts := ["各项立法目的及宪法依据核定状态。"])

/-- 第1条五要素全称三态充要条件（成立与否定完备锁定未决状态）。 -/
theorem art1_purpose_requires_constitution (f : Art1PurposeFacts) :
    (art1PurposeModel.expected f = .established ↔
      f.promotesStandardizationAndHealthyDev = .established ∧
      f.servesSocialAndInterethnicExchange = .established ∧
      f.forgesChineseNationalCommunity = .established ∧
      f.firmsCulturalConfidence = .established ∧
      f.groundedInConstitution = .established) ∧
    (art1PurposeModel.expected f = .negated ↔
      f.promotesStandardizationAndHealthyDev = .negated ∨
      f.servesSocialAndInterethnicExchange = .negated ∨
      f.forgesChineseNationalCommunity = .negated ∨
      f.firmsCulturalConfidence = .negated ∨
      f.groundedInConstitution = .negated) := by
  constructor
  · simp [art1PurposeModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art1PurposeModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第2条：国家通用语言文字的法定定义 -/

/-- 第2条法定“国家通用语言文字”的组成要素（普通话、规范汉字）及范围外对比项。 -/
@[legal_model, legal_non_action] inductive LanguageOrScriptForm where
  | putonghua
  | standardChineseChars
  | otherDialectOrNonStandardScript
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于区分非普通话方言、繁体字、异体字或外文等不属于第2条法定国家通用语言文字的表达形式"]
  LanguageOrScriptForm.otherDialectOrNonStandardScript

/-- 第2条明列的国家通用语言文字法定组成清单。 -/
@[legal_model] def art2ComponentsModel : LegalModel (List LanguageOrScriptForm) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 2, "1"⟩, "本法所称的国家通用语言文字是普通话和规范汉字，是国家法定全国通用的语言文字。"⟩
    "第2条将国家通用语言文字精确界定为普通话和规范汉字两项，确立其国家法定全国通用地位。"
    "不落入普通话或规范汉字的方言、繁体字、异体字、少数民族语言文字的许可使用分别受第9、18、19条调整。"
    [.putonghua, .standardChineseChars]

@[legal_model] def art2ComponentsMapping : LegalModel.EnumerationMapping art2ComponentsModel :=
  art2ComponentsModel.mapAtoms
    [("普通话", .putonghua),
     ("规范汉字", .standardChineseChars)]

/-- 第2条核验规则：判断某语言或文字形式是否属于本法所称国家通用语言文字。 -/
@[legal_model] def art2StatutoryDefinitionModel : LegalModel (LanguageOrScriptForm → FactStatus) :=
  art2ComponentsModel.withExpected
    (fun form => FactStatus.ofBool (art2ComponentsModel.expected.contains form))
    (conclusion := "仅普通话与规范汉字属于第2条法定国家通用语言文字，其他方言或非规范文字不落入该定义。")
    (scopeNote := "不属于国家通用语言文字不等于禁止使用，须另依第9、18、19条判断许可边界。")

/-- 第2条定义精确边界定理。 -/
theorem art2_definition_iff (form : LanguageOrScriptForm) :
    (art2StatutoryDefinitionModel.expected form = .established ↔
      form = .putonghua ∨ form = .standardChineseChars) ∧
    art2StatutoryDefinitionModel.expected .otherDialectOrNonStandardScript = .negated := by
  cases form <;> simp [art2StatutoryDefinitionModel, LegalModel.withExpected,
    art2ComponentsModel, LegalModel.literal, FactStatus.ofBool]

/-! ## 第3条：国家推广普及国家通用语言文字 -/

/-- 第3条国家推广普及职责核验输入。 -/
@[legal_model] structure Art3PromotionFacts where
  isStateOrganOrAction : FactStatus
  promotesAndPopularizesCommonLanguage : FactStatus
  deriving DecidableEq, Repr

/-- 第3条规则：国家负有推广普及国家通用语言文字的法定职责。 -/
@[legal_model] def art3PromotionModel : LegalModel (Art3PromotionFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 3, "1"⟩, "国家推广普及国家通用语言文字。"⟩
    "第3条确立国家推广普及国家通用语言文字的基本国策与总括职责。"
    "推广普及国家通用语言文字与第9条保障各民族使用发展本民族语言文字自由并行不悖。"
    (fun f => f.isStateOrganOrAction.and f.promotesAndPopularizesCommonLanguage)
    (externalFacts := ["是否属国家行为及是否落实推广普及措施。"])

/-- 第3条全称三态充要条件（完整锁定未决状态）。 -/
theorem art3_promotion_iff (f : Art3PromotionFacts) :
    (art3PromotionModel.expected f = .established ↔
      f.isStateOrganOrAction = .established ∧
      f.promotesAndPopularizesCommonLanguage = .established) ∧
    (art3PromotionModel.expected f = .negated ↔
      f.isStateOrganOrAction = .negated ∨
      f.promotesAndPopularizesCommonLanguage = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩

/-! ## 第4条：公民权利、普遍禁止妨碍义务与国家提供条件 -/

/-- 第4条两款核验输入。 -/
@[legal_model] structure Art4RightsFacts where
  isCitizen : FactStatus
  obstructedByAnyOrgOrIndividual : FactStatus
  stateProvidesConditions : FactStatus
  deriving DecidableEq, Repr

/-- 第4条两款输出：`citizenHasRight`（公民享有学习使用权）、`obstructionProhibitedViolation`（任何组织或个人妨碍即违法）、`stateFacilitationMet`（国家提供条件）。 -/
@[legal_model] structure Art4Outcome where
  citizenHasRight : FactStatus
  obstructionProhibitedViolation : FactStatus
  stateFacilitationMet : FactStatus
  deriving DecidableEq, Repr

/-- 第4条规则：公民享有学习和使用权利；任何组织或个人妨碍公民学习使用即违反第4条第1款禁令；国家负有提供条件义务。 -/
@[legal_model] def art4RightsModel : LegalModel (Art4RightsFacts → Art4Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 4, "1"⟩, "公民有学习和使用国家通用语言文字的权利。任何组织或者个人都不得妨碍公民学习和使用国家通用语言文字。"⟩
    "第4条第1款确立公民学习使用权与对一切组织和个人的普遍禁止妨碍义务，第2款确立国家提供条件的积极给付义务。"
    "妨碍或干涉他人学习使用国家通用语言文字的法律责任衔接第31条。"
    (fun f =>
      { citizenHasRight := f.isCitizen
        obstructionProhibitedViolation := f.isCitizen.and f.obstructedByAnyOrgOrIndividual
        stateFacilitationMet := f.stateProvidesConditions })
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 4, "2"⟩, "国家为公民学习和使用国家通用语言文字提供条件。"⟩ "第4条第2款国家提供条件义务。"
    ])
    (externalFacts := ["公民身份、是否存在组织或个人妨碍事实以及国家提供条件落实情况。"])

/-- 第4条三项输出全称三态完整核验：公民权利、禁止妨碍触发（含成立与否定）与国家提供条件各自独立刻画。 -/
theorem art4_obstruction_violation_iff (f : Art4RightsFacts) :
    (art4RightsModel.expected f).citizenHasRight = f.isCitizen ∧
    ((art4RightsModel.expected f).obstructionProhibitedViolation = .established ↔
      f.isCitizen = .established ∧ f.obstructedByAnyOrgOrIndividual = .established) ∧
    ((art4RightsModel.expected f).obstructionProhibitedViolation = .negated ↔
      f.isCitizen = .negated ∨ f.obstructedByAnyOrgOrIndividual = .negated) ∧
    (art4RightsModel.expected f).stateFacilitationMet = f.stateProvidesConditions := by
  exact ⟨rfl, FactStatus.and_eq_established_iff _ _, and_negated_iff _ _, rfl⟩

/-! ## 第5条：党的领导与“五个有利于”使用准则 -/

/-- 第5条第2款明列的五项“有利于”准则。 -/
@[legal_model, legal_non_action] inductive FiveFavorableAxis where
  | sovereigntyAndNationalDignity
  | nationalUnityAndEthnicSolidarity
  | coreSocialistValues
  | traditionalCultureAndSpiritualHome
  | materialAndSpiritualCivilization
  deriving DecidableEq, Repr

@[legal_model] def art5AxesListModel : LegalModel (List FiveFavorableAxis) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 5, "2"⟩, "国家通用语言文字的使用应当有利于维护国家主权和民族尊严，有利于国家统一和民族团结，有利于培育和弘扬社会主义核心价值观，有利于传承发展中华优秀文化和构筑中华民族共有精神家园，有利于社会主义物质文明建设和精神文明建设。"⟩
    "第5条第2款明列五项“有利于”价值导向准则，第1款确立国家语言文字事业坚持中国共产党的领导。"
    "五项导向与党的领导原则合取构成第5条总体准则。"
    [.sovereigntyAndNationalDignity, .nationalUnityAndEthnicSolidarity,
     .coreSocialistValues, .traditionalCultureAndSpiritualHome,
     .materialAndSpiritualCivilization]
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 5, "1"⟩, "国家语言文字事业坚持中国共产党的领导。"⟩ "第5条第1款坚持党的领导。"
    ])

@[legal_model] def art5AxesMapping : LegalModel.EnumerationMapping art5AxesListModel :=
  art5AxesListModel.mapAtoms
    [("维护国家主权和民族尊严", .sovereigntyAndNationalDignity),
     ("国家统一和民族团结", .nationalUnityAndEthnicSolidarity),
     ("培育和弘扬社会主义核心价值观", .coreSocialistValues),
     ("传承发展中华优秀文化和构筑中华民族共有精神家园", .traditionalCultureAndSpiritualHome),
     ("社会主义物质文明建设和精神文明建设", .materialAndSpiritualCivilization)]

/-- 第5条核验输入。 -/
@[legal_model] structure Art5PrinciplesFacts where
  upholdsCpcLeadership : FactStatus
  axisStatus : FiveFavorableAxis → FactStatus

/-- 第5条规则：返回 `(第1款党的领导, 第2款五项“有利于”合取)`。 -/
@[legal_model] def art5PrinciplesModel : LegalModel (Art5PrinciplesFacts → FactStatus × FactStatus) :=
  art5AxesListModel.withExpected
    (fun f =>
      (f.upholdsCpcLeadership,
       FactStatus.all (art5AxesListModel.expected.map f.axisStatus)))
    (conclusion := "第5条分两款要求坚持党的领导及语言文字使用符合全部五项“有利于”导向。")
    (scopeNote := "任一“有利于”准则明确否定即不满足第5条第2款。")

/-- 第5条两款全称三态充要成立条件（完整锁定未决状态）。 -/
theorem art5_five_favorable_iff (f : Art5PrinciplesFacts) :
    ((art5PrinciplesModel.expected f).1 = f.upholdsCpcLeadership) ∧
    ((art5PrinciplesModel.expected f).2 = .established ↔
      f.axisStatus .sovereigntyAndNationalDignity = .established ∧
      f.axisStatus .nationalUnityAndEthnicSolidarity = .established ∧
      f.axisStatus .coreSocialistValues = .established ∧
      f.axisStatus .traditionalCultureAndSpiritualHome = .established ∧
      f.axisStatus .materialAndSpiritualCivilization = .established) ∧
    ((art5PrinciplesModel.expected f).2 = .negated ↔
      f.axisStatus .sovereigntyAndNationalDignity = .negated ∨
      f.axisStatus .nationalUnityAndEthnicSolidarity = .negated ∨
      f.axisStatus .coreSocialistValues = .negated ∨
      f.axisStatus .traditionalCultureAndSpiritualHome = .negated ∨
      f.axisStatus .materialAndSpiritualCivilization = .negated) := by
  refine ⟨rfl, ?_, ?_⟩
  · simp [art5PrinciplesModel, LegalModel.withExpected, art5AxesListModel, LegalModel.literal,
      FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art5PrinciplesModel, LegalModel.withExpected, art5AxesListModel, LegalModel.literal,
      FactStatus.all, and_negated_iff]

/-! ## 第6条：国家五项规范管理与数智化建设职能 -/

/-- 第6条国家五项职能核验输入（含2025年修订新增的“信息化、数字化、智能化建设”）。 -/
@[legal_model] structure Art6StateMandateFacts where
  promulgatesNormsAndStandards : FactStatus
  managesSocialApplication : FactStatus
  supportsTeachingAndResearch : FactStatus
  advancesInfoDigitalSmartConstruction : FactStatus
  promotesStandardizationEnrichmentDev : FactStatus
  deriving DecidableEq, Repr

/-- 第6条规则：国家颁布规范标准、管理社会应用、支持教学科研、推进信息化数字化智能化建设、促进规范丰富和发展。 -/
@[legal_model] def art6StateMandateModel : LegalModel (Art6StateMandateFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 6, "1"⟩, "国家颁布国家通用语言文字的规范和标准，管理国家通用语言文字的社会应用，支持国家通用语言文字的教学和科学研究，推进国家通用语言文字的信息化、数字化、智能化建设，促进国家通用语言文字的规范、丰富和发展。"⟩
    "第6条确立国家在标准颁布、社会应用管理、教学科研、信息化数字化智能化建设与规范丰富发展五个维度的法定职能。"
    "信息处理与互联网信息平台规范义务另见第17条。"
    (fun f => FactStatus.all
      [f.promulgatesNormsAndStandards, f.managesSocialApplication,
       f.supportsTeachingAndResearch, f.advancesInfoDigitalSmartConstruction,
       f.promotesStandardizationEnrichmentDev])
    (externalFacts := ["五项国家职能的实施状态。"])

/-- 第6条五项国家职能全称三态充要条件（完整锁定未决状态）。 -/
theorem art6_state_mandate_iff (f : Art6StateMandateFacts) :
    (art6StateMandateModel.expected f = .established ↔
      f.promulgatesNormsAndStandards = .established ∧
      f.managesSocialApplication = .established ∧
      f.supportsTeachingAndResearch = .established ∧
      f.advancesInfoDigitalSmartConstruction = .established ∧
      f.promotesStandardizationEnrichmentDev = .established) ∧
    (art6StateMandateModel.expected f = .negated ↔
      f.promulgatesNormsAndStandards = .negated ∨
      f.managesSocialApplication = .negated ∨
      f.supportsTeachingAndResearch = .negated ∨
      f.advancesInfoDigitalSmartConstruction = .negated ∨
      f.promotesStandardizationEnrichmentDev = .negated) := by
  constructor
  · simp [art6StateMandateModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art6StateMandateModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第7条：县级以上规划预算、各级政府推广与三类重点地区保障 -/

/-- 第7条第1款与第2款区分的政府层级。 -/
@[legal_model, legal_non_action] inductive GovtBudgetTier where
  | countyOrAbove
  | belowCounty
  deriving DecidableEq, Repr

@[legal_model] def art7TierListModel : LegalModel (List GovtBudgetTier) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 7, "1"⟩, "县级以上人民政府应当将语言文字事业纳入国民经济和社会发展相关规划，将语言文字工作所需经费列入本级预算。"⟩
    "第7条第1款规划与本级预算义务限定于县级以上人民政府；第2款推广普及义务覆盖各级人民政府（含县级以下乡级政府）。"
    "乡级人民政府不落入第7条第1款国民经济规划与本级预算条款，但仍负有第2款推广普及职责。"
    [.countyOrAbove, .belowCounty]
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 7, "2"⟩, "各级人民政府及其有关部门应当采取措施，推广普及国家通用语言文字。"⟩ "第7条第2款覆盖全部各级人民政府。"
    ])

@[legal_model] def art7TierMapping : LegalModel.EnumerationMapping art7TierListModel :=
  art7TierListModel.mapEntries
    [("县级以上人民政府", [.countyOrAbove]),
     ("各级人民政府", [.belowCounty])]

/-- 第7条第3款明列的三类重点条件保障地区。 -/
@[legal_model, legal_non_action] inductive PriorityRegionKind where
  | ethnicRegion
  | ruralRegion
  | remoteRegion
  deriving DecidableEq, Repr

@[legal_model] def art7RegionListModel : LegalModel (List PriorityRegionKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 7, "3"⟩, "国家加强民族地区、农村地区和边远地区推广普及国家通用语言文字的条件保障。"⟩
    "第7条第3款明列民族地区、农村地区、边远地区三类国家加强条件保障的重点区域。"
    "三类区域可重叠；任一成立即触发加强条件保障机制。"
    [.ethnicRegion, .ruralRegion, .remoteRegion]

@[legal_model] def art7RegionMapping : LegalModel.EnumerationMapping art7RegionListModel :=
  art7RegionListModel.mapAtoms
    [("民族地区", .ethnicRegion),
     ("农村地区", .ruralRegion),
     ("边远地区", .remoteRegion)]

/-- 第7条三款核验输入。 -/
@[legal_model] structure Art7FiscalAndPromotionFacts where
  tier : GovtBudgetTier
  includedInDevPlan : FactStatus
  includedInOwnLevelBudget : FactStatus
  takesPromotionMeasures : FactStatus
  regionStatus : PriorityRegionKind → FactStatus
  strengthensConditionGuarantee : FactStatus

/-- 第7条三款输出结果。 -/
@[legal_model] structure Art7Outcome where
  planAndBudgetDutyMet : FactStatus
  allLevelPromotionMet : FactStatus
  priorityRegionGuaranteeMet : FactStatus
  deriving DecidableEq, Repr

/-- 第7条规则：第1款规划与本级预算仅适用于县级以上人民政府；第2款推广措施适用于各级政府；第3款针对三类重点地区加强条件保障。 -/
@[legal_model] def art7FiscalAndPromotionModel : LegalModel (Art7FiscalAndPromotionFacts → Art7Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 7, "1"⟩, "县级以上人民政府应当将语言文字事业纳入国民经济和社会发展相关规划，将语言文字工作所需经费列入本级预算。"⟩
    "第7条呈现分级预算与普适推广的分离：县级以上政府负规划与预算硬义务，各级政府均负推广职责，三类重点地区获加强条件保障。"
    "乡级政府不触发第1款规划与本级预算义务，但仍受第2款约束。"
    (fun f =>
      let p1 := match f.tier with
        | .countyOrAbove => f.includedInDevPlan.and f.includedInOwnLevelBudget
        | .belowCounty => .negated
      let regHit := anyFact art7RegionListModel.expected f.regionStatus
      { planAndBudgetDutyMet := p1
        allLevelPromotionMet := f.takesPromotionMeasures
        priorityRegionGuaranteeMet := regHit.and f.strengthensConditionGuarantee })
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 7, "2"⟩, "各级人民政府及其有关部门应当采取措施，推广普及国家通用语言文字。"⟩ "第7条第2款各级政府推广义务。",
      .related art7RegionListModel.reading.source "第7条第3款三类重点地区条件保障。"
    ])
    (externalFacts := ["政府行政层级、规划与本级预算编列情况、推广措施及重点地区条件保障情况。"])

/-- 第7条三款全称三态完整核验：分级规划预算、各级推广与三类重点地区条件保障（完整锁定未决状态）。 -/
theorem art7_county_budget_vs_all_level_promotion (f : Art7FiscalAndPromotionFacts) :
    (f.tier = .belowCounty → (art7FiscalAndPromotionModel.expected f).planAndBudgetDutyMet = .negated) ∧
    (f.tier = .countyOrAbove →
      ((art7FiscalAndPromotionModel.expected f).planAndBudgetDutyMet = .established ↔
        f.includedInDevPlan = .established ∧ f.includedInOwnLevelBudget = .established) ∧
      ((art7FiscalAndPromotionModel.expected f).planAndBudgetDutyMet = .negated ↔
        f.includedInDevPlan = .negated ∨ f.includedInOwnLevelBudget = .negated)) ∧
    ((art7FiscalAndPromotionModel.expected f).allLevelPromotionMet = f.takesPromotionMeasures) ∧
    ((art7FiscalAndPromotionModel.expected f).priorityRegionGuaranteeMet = .established ↔
      (f.regionStatus .ethnicRegion = .established ∨
       f.regionStatus .ruralRegion = .established ∨
       f.regionStatus .remoteRegion = .established) ∧
      f.strengthensConditionGuarantee = .established) ∧
    ((art7FiscalAndPromotionModel.expected f).priorityRegionGuaranteeMet = .negated ↔
      (f.regionStatus .ethnicRegion = .negated ∧
       f.regionStatus .ruralRegion = .negated ∧
       f.regionStatus .remoteRegion = .negated) ∨
      f.strengthensConditionGuarantee = .negated) := by
  refine ⟨?_, ?_, rfl, ?_, ?_⟩
  · intro hb
    simp [art7FiscalAndPromotionModel, LegalModel.literal, hb]
  · intro hc
    constructor
    · simp [art7FiscalAndPromotionModel, LegalModel.literal, hc, FactStatus.and_eq_established_iff]
    · simp [art7FiscalAndPromotionModel, LegalModel.literal, hc, and_negated_iff]
  · simp [art7FiscalAndPromotionModel, LegalModel.literal, art7RegionListModel,
      anyFact, List.foldr, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art7FiscalAndPromotionModel, LegalModel.literal, art7RegionListModel,
      anyFact, List.foldr, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第8条：突出贡献表彰奖励与“每年9月的第三周”宣传周双口径日历分歧 -/

/-- 第8条第1款表彰奖励核验输入。 -/
@[legal_model] structure Art8RewardFacts where
  madeOutstandingContribution : FactStatus
  compliesWithStateProvisions : FactStatus
  deriving DecidableEq, Repr

/-- 第8条第1款规则：对做出突出贡献的组织和个人，按照国家有关规定给予表彰、奖励。 -/
@[legal_model] def art8RewardModel : LegalModel (Art8RewardFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 8, "1"⟩, "对为国家通用语言文字事业做出突出贡献的组织和个人，按照国家有关规定给予表彰、奖励。"⟩
    "第8条第1款要求突出贡献事实与符合国家有关规定合取成立。"
    "具体表彰程序、频次和奖项设置依国家有关表彰奖励规定。"
    (fun f => f.madeOutstandingContribution.and f.compliesWithStateProvisions)
    (externalFacts := ["组织或个人是否做出突出贡献以及是否符合国家有关表彰奖励规定。"])

/-- 第8条第1款全称三态充要条件（完整锁定未决状态）。 -/
theorem art8_reward_iff (f : Art8RewardFacts) :
    (art8RewardModel.expected f = .established ↔
      f.madeOutstandingContribution = .established ∧
      f.compliesWithStateProvisions = .established) ∧
    (art8RewardModel.expected f = .negated ↔
      f.madeOutstandingContribution = .negated ∨
      f.compliesWithStateProvisions = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩

/-- 第8条第2款“每年9月的第三周”的两种未核验周次计算口径：
- `mondayCalendarWeek`：按周一至周日自然周（9月1日所在自然周为第1周），第3周为 `1 + (day - 1 + offset(9月1日)) / 7 = 3`；
- `ordinalSevenDayBlock`：按月内自然日每7日一周（1至7日为第1周、8至14日为第2周、15至21日为第3周）。
制定法原文未规定周次起算规则（亦未明文排除“第三个完整自然周”等实务年度通知口径），此处以双候选显性呈现文本空白。 -/
@[legal_auxiliary "用于并列对照第8条第2款“每年9月的第三周”的两种公历周次计算口径，非条文明列枚举"]
inductive PublicityWeekReading where
  | mondayCalendarWeek
  | ordinalSevenDayBlock
  deriving DecidableEq, Repr

/-- 第8条第2款日历核验输入。 -/
@[legal_model] structure Art8WeekCase where
  date : Ymd
  deriving DecidableEq, Repr

/-- 在给定周次口径下，判定公历日期 `c.date` 是否落入“每年9月的第三周”。
非法公历日期一律 fail-closed 返回 `.undetermined`。 -/
@[legal_model] def isPublicityWeek (r : PublicityWeekReading) (c : Art8WeekCase) : FactStatus :=
  if !c.date.valid then .undetermined
  else if c.date.month != 9 then .negated
  else
    match r with
    | .ordinalSevenDayBlock =>
      FactStatus.ofBool (decide (15 ≤ c.date.day ∧ c.date.day ≤ 21))
    | .mondayCalendarWeek =>
      match (Ymd.mk c.date.year 9 1).dayOfWeek? with
      | none => .undetermined
      | some dow =>
        let weekIdx := 1 + (c.date.day - 1 + mondayOffset dow) / 7
        FactStatus.ofBool (weekIdx == 3)

/-- 第8条第2款双口径并列模型（单条非柯里化 `(自然周含首残周口径, 月内每7日分块口径)` 输出，避免同法源重复绑定）。 -/
@[legal_model] def art8PublicityWeekModel : LegalModel (Art8WeekCase → FactStatus × FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 8, "2"⟩, "每年9月的第三周为国家通用语言文字推广普及宣传周。"⟩
    "第一分量为周一至周日自然周（含9月1日所在首残周）口径：`1 + (day - 1 + offset(9月1日)) / 7 = 3`；第二分量为月内每7日分块口径：9月15日至21日（含两端）为第3周。"
    "两项均为仅据本法条文文本构造的未核验候选算法对照，不代表有权解释结论；实务中教育部等九部门2026年通知已明确当年为9月14日至20日（与自然周口径一致），不据此认定当年实务日期未定或已有立法瑕疵；非法公历日期两分量均 fail-closed 返回 `.undetermined`。"
    (fun c => (isPublicityWeek .mondayCalendarWeek c, isPublicityWeek .ordinalSevenDayBlock c))
    (methods := [.literal])
    (assumptions := ["输入为公历 `Ymd`；并列自然周含首残周与月内7日分块两种口径，不替教育部、国家语委年度通知择一。"])
    (externalFacts := ["待判断公历日期以及当年教育部、国家语委关于推普周起止日的具体通知。"])

/-- 第8条第2款两种周次计算口径均以 `.unverified` 登记于 `Interpretation.Candidate`。 -/
@[legal_model] def art8WeekCandidate (r : PublicityWeekReading) :
    Interpretation.Candidate Art8WeekCase where
  id := match r with
    | .mondayCalendarWeek => "common_language.art8.mondayCalendarWeek"
    | .ordinalSevenDayBlock => "common_language.art8.ordinalSevenDayBlock"
  provisionId := "cn_02_036#8.2"
  methods := [.literal]
  basis := {
    kind := .doctrinalOpinion
    sourceTitle := "《国家通用语言文字法》第8条第2款“每年9月的第三周”公历周次起算口径对照（待法学复核）"
    scopeNote := "对照周一自然周含首残周口径与月内第15至21日7日分块口径"
  }
  status := .unverified
  applies := fun c => c.date.valid = true ∧ c.date.month = 9
  holds := fun c => isPublicityWeek r c = .established

@[legal_model] def art8WeekCandidateModel :
    LegalModel (PublicityWeekReading → Interpretation.Candidate Art8WeekCase) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 8, "2"⟩, "每年9月的第三周为国家通用语言文字推广普及宣传周。"⟩
    "并列登记“每年9月的第三周”的两种公历周次候选解释，均标为 `unverified` 待法学复核。"
    "不替教育部、国家语委年度通知或立法解释择定唯一口径。"
    art8WeekCandidate
    (methods := [.literal, .systematic])

/-- 非法公历日期在两种口径下均 fail-closed 返回 `.undetermined`；合法但非9月日期两口径均返回 `.negated`。 -/
theorem art8_invalid_date_undetermined (c : Art8WeekCase) :
    (c.date.valid = false → art8PublicityWeekModel.expected c = (.undetermined, .undetermined)) ∧
    (c.date.valid = true → c.date.month ≠ 9 →
      art8PublicityWeekModel.expected c = (.negated, .negated)) := by
  constructor
  · intro hv
    simp [art8PublicityWeekModel, LegalModel.literal, isPublicityWeek, hv]
  · intro hv hm
    simp [art8PublicityWeekModel, LegalModel.literal, isPublicityWeek, hv, hm]

/-- 全称双口径刻画与反隐藏分歧见证（任意年份全称刻画 + 施行首年 2026 年非空真分歧见证）：
1. 任意合法9月日期与任意9月1日星期 `dow` 下，口径一（自然周含首残周）成立当且仅当
   `1 + (day - 1 + mondayOffset dow) / 7 = 3`、否定当且仅当不等于 3；
2. 任意合法9月日期下，口径二（7日分块）成立当且仅当 `15 ≤ day ≤ 21`、否定当且仅当不在该闭区间；
3. 任意年份当9月1日为星期一时，两口径对9月每一日完全一致；任意 `dow` 下两口径分歧当且仅当两条件不等价；
4. 2026年9月1日为星期二，故在 `2026-09-14`（周一）构成正式 `Interpretation.DisagreeOn` 分歧，
   且在 `2026-09-21`（周一）结论恰好相反（两候选均非重言真）。 -/
theorem art8_publicity_week_disagreeOn_2026 (c : Art8WeekCase) (dow : DayOfWeek) :
    (c.date.valid = true → c.date.month = 9 → (Ymd.mk c.date.year 9 1).dayOfWeek? = some dow →
      (((art8PublicityWeekModel.expected c).1 = .established ↔
          1 + (c.date.day - 1 + mondayOffset dow) / 7 = 3) ∧
       ((art8PublicityWeekModel.expected c).1 = .negated ↔
          1 + (c.date.day - 1 + mondayOffset dow) / 7 ≠ 3) ∧
       ((art8PublicityWeekModel.expected c).1 ≠ (art8PublicityWeekModel.expected c).2 ↔
          ¬ ((1 + (c.date.day - 1 + mondayOffset dow) / 7 = 3) ↔
             (15 ≤ c.date.day ∧ c.date.day ≤ 21))))) ∧
    (c.date.valid = true → c.date.month = 9 →
      (((art8PublicityWeekModel.expected c).2 = .established ↔ 15 ≤ c.date.day ∧ c.date.day ≤ 21) ∧
       ((art8PublicityWeekModel.expected c).2 = .negated ↔ ¬ (15 ≤ c.date.day ∧ c.date.day ≤ 21)))) ∧
    (c.date.valid = true → c.date.month = 9 →
      (Ymd.mk c.date.year 9 1).dayOfWeek? = some .monday →
      (art8PublicityWeekModel.expected c).1 = (art8PublicityWeekModel.expected c).2) ∧
    Interpretation.DisagreeOn
      (fun x : Art8WeekCase => x.date.valid = true ∧ x.date.month = 9)
      (art8WeekCandidate .mondayCalendarWeek).holds
      (art8WeekCandidate .ordinalSevenDayBlock).holds ∧
    (art8PublicityWeekModel.expected ⟨⟨2026, 9, 14⟩⟩ = (.established, .negated)) ∧
    (art8PublicityWeekModel.expected ⟨⟨2026, 9, 21⟩⟩ = (.negated, .established)) := by
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide⟩
  · intro hv hm hdow
    simp only [art8PublicityWeekModel, LegalModel.literal, isPublicityWeek, hv, hm, hdow,
      Bool.not_true, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    refine ⟨?_, ?_, ?_⟩
    · cases h3 : (1 + (c.date.day - 1 + mondayOffset dow) / 7 == 3) <;>
        simp [FactStatus.ofBool] <;> simp_all [beq_iff_eq]
    · cases h3 : (1 + (c.date.day - 1 + mondayOffset dow) / 7 == 3) <;>
        simp [FactStatus.ofBool] <;> simp_all [beq_iff_eq]
    · cases h3 : (1 + (c.date.day - 1 + mondayOffset dow) / 7 == 3) <;>
      by_cases h1 : 15 ≤ c.date.day <;>
      by_cases h2 : c.date.day ≤ 21 <;>
      simp [h1, h2, FactStatus.ofBool] <;> simp_all [beq_iff_eq]
  · intro hv hm
    simp only [art8PublicityWeekModel, LegalModel.literal, isPublicityWeek, hv, hm,
      Bool.not_true, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
    constructor
    · by_cases h1 : 15 ≤ c.date.day <;> by_cases h2 : c.date.day ≤ 21 <;>
        simp [h1, h2, FactStatus.ofBool]
    · by_cases h1 : 15 ≤ c.date.day <;> by_cases h2 : c.date.day ≤ 21 <;>
        simp [h1, h2, FactStatus.ofBool]
  · intro hv hm hmon
    simp only [art8PublicityWeekModel, LegalModel.literal, isPublicityWeek, hv, hm, hmon,
      mondayOffset, Bool.not_true, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, Nat.add_zero]
    congr 1
    by_cases h : 15 ≤ c.date.day ∧ c.date.day ≤ 21
    · have h3 : (1 + (c.date.day - 1) / 7 == 3) = true := by
        simp only [beq_iff_eq]; omega
      simp [h, h3]
    · have h3 : (1 + (c.date.day - 1) / 7 == 3) = false := by
        simp only [beq_eq_false_iff_ne]; omega
      simp [h, h3]
  · refine ⟨⟨⟨2026, 9, 14⟩⟩, ⟨by decide, rfl⟩, Or.inl ⟨?_, ?_⟩⟩
    · simp only [art8WeekCandidate]; decide
    · simp only [art8WeekCandidate]; decide

example : art8PublicityWeekModel.expected ⟨⟨2026, 9, 15⟩⟩ = (.established, .established) := by decide
example : art8PublicityWeekModel.expected ⟨⟨2026, 9, 31⟩⟩ = (.undetermined, .undetermined) := by decide

/-! ## 第9条：各民族使用和发展本民族语言文字自由及跨法依据 -/

/-- 第9条第2款明列的少数民族语言文字使用法律依据类别。 -/
@[legal_model, legal_non_action] inductive MinorityLanguageBasis where
  | constitution
  | regionalEthnicAutonomyLaw
  | otherRelevantLaws
  deriving DecidableEq, Repr

@[legal_model] def art9BasisListModel : LegalModel (List MinorityLanguageBasis) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 9, "2"⟩, "少数民族语言文字的使用依据宪法、民族区域自治法及其他法律的有关规定。"⟩
    "第9条第2款明列宪法、民族区域自治法及其他法律有关规定作为少数民族语言文字使用的规范依据。"
    "第1款同时确立各民族使用和发展自己语言文字的自由，不受第3条推广普及国家通用语言文字的否定。"
    [.constitution, .regionalEthnicAutonomyLaw, .otherRelevantLaws]
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 9, "1"⟩, "各民族都有使用和发展自己的语言文字的自由。"⟩ "第9条第1款各民族语言文字自由。"
    ])

@[legal_model] def art9BasisMapping : LegalModel.EnumerationMapping art9BasisListModel :=
  art9BasisListModel.mapAtoms
    [("宪法", .constitution),
     ("民族区域自治法", .regionalEthnicAutonomyLaw),
     ("其他法律的有关规定", .otherRelevantLaws)]

/-- 第9条两款核验输入：
- `isEthnicGroupOrMember`：主体是否属中国各民族或其成员（第1款普遍适用，覆盖汉族与各少数民族）；
- `isEthnicMinorityLanguageUse`：涉案使用对象是否属于“少数民族语言文字的使用”（第2款专属适用前提，独立于第1款各民族主体身份）；
- `basisStatus` 与 `compliesWithCitedBasis`：第2款三类规范依据及遵守情况。 -/
@[legal_model] structure Art9MinorityLanguageFacts where
  isEthnicGroupOrMember : FactStatus
  isEthnicMinorityLanguageUse : FactStatus
  basisStatus : MinorityLanguageBasis → FactStatus
  compliesWithCitedBasis : FactStatus

/-- 第9条两款输出结果：
- `ethnicLanguageFreedom`（第1款）：各民族使用和发展自己语言文字的自由（不因非少数民族语言文字而被排除）；
- `minorityLanguageClauseApplies`（第2款适用性）：是否落入第2款“少数民族语言文字的使用”范围（区分不适用、待核、适用）；
- `minorityLanguageUseCompliant`（第2款合规性）：属少数民族语言文字使用且依据三类法定依据之一合规使用。 -/
@[legal_model] structure Art9Outcome where
  ethnicLanguageFreedom : FactStatus
  minorityLanguageClauseApplies : FactStatus
  minorityLanguageUseCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第9条规则：第1款保留对各民族的普遍适用；第2款以 `isEthnicMinorityLanguageUse` 独立标识使用对象，
区分不适用（如汉族成员使用汉语汉字）、待核与依宪法/民族区域自治法/其他法律合规使用。 -/
@[legal_model] def art9MinorityLanguageModel :
    LegalModel (Art9MinorityLanguageFacts → Art9Outcome) :=
  art9BasisListModel.withExpected
    (fun f =>
      let basisHit := anyFact art9BasisListModel.expected f.basisStatus
      { ethnicLanguageFreedom := f.isEthnicGroupOrMember
        minorityLanguageClauseApplies := f.isEthnicMinorityLanguageUse
        minorityLanguageUseCompliant :=
          FactStatus.all [f.isEthnicMinorityLanguageUse, basisHit, f.compliesWithCitedBasis] })
    (conclusion := "第1款保障各民族（不限于少数民族）使用和发展本民族语言文字的自由；第2款仅针对少数民族语言文字的使用，要求依据宪法、民族区域自治法或其他法律有关规定。")
    (scopeNote := "外部核定各民族身份、是否属少数民族语言文字使用、所引法定依据及遵守情况；汉族成员使用本民族语言文字落入第1款普遍自由，不落入第2款少数民族语言文字使用条款；不替代《民族区域自治法》具体自治机关公务语言条款。")

/-- 第9条两款全称三态充要条件（完整区分第1款普遍自由与第2款少数民族语言文字不适用、待核、合规边界）：
1. 第1款精确等于 `f.isEthnicGroupOrMember`，与使用对象是否为少数民族语言文字无关；
2. 第2款适用性精确等于 `f.isEthnicMinorityLanguageUse`；
3. 第2款合规性完整锁定成立与否定充要条件，使用非少数民族语言（如汉族使用本民族语言）时第1款可成立而第2款恒为否定，对象未核定时在依据与遵守均成立下保持 `.undetermined`。 -/
theorem art9_minority_language_iff (f : Art9MinorityLanguageFacts) :
    (art9MinorityLanguageModel.expected f).ethnicLanguageFreedom = f.isEthnicGroupOrMember ∧
    (art9MinorityLanguageModel.expected f).minorityLanguageClauseApplies = f.isEthnicMinorityLanguageUse ∧
    ((art9MinorityLanguageModel.expected f).minorityLanguageUseCompliant = .established ↔
      f.isEthnicMinorityLanguageUse = .established ∧
      (f.basisStatus .constitution = .established ∨
       f.basisStatus .regionalEthnicAutonomyLaw = .established ∨
       f.basisStatus .otherRelevantLaws = .established) ∧
      f.compliesWithCitedBasis = .established) ∧
    ((art9MinorityLanguageModel.expected f).minorityLanguageUseCompliant = .negated ↔
      f.isEthnicMinorityLanguageUse = .negated ∨
      (f.basisStatus .constitution = .negated ∧
       f.basisStatus .regionalEthnicAutonomyLaw = .negated ∧
       f.basisStatus .otherRelevantLaws = .negated) ∨
      f.compliesWithCitedBasis = .negated) ∧
    -- 汉族成员使用本民族语言（非少数民族语言）时：第1款成立，第2款不适用且合规项为否定
    (f.isEthnicGroupOrMember = .established → f.isEthnicMinorityLanguageUse = .negated →
      (art9MinorityLanguageModel.expected f).ethnicLanguageFreedom = .established ∧
      (art9MinorityLanguageModel.expected f).minorityLanguageClauseApplies = .negated ∧
      (art9MinorityLanguageModel.expected f).minorityLanguageUseCompliant = .negated) := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · simp [art9MinorityLanguageModel, LegalModel.withExpected, art9BasisListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art9MinorityLanguageModel, LegalModel.withExpected, art9BasisListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, and_negated_iff, FactStatus.or_eq_negated_iff]
  · intro hg hm
    simp [art9MinorityLanguageModel, LegalModel.withExpected, art9BasisListModel, LegalModel.literal,
      hg, hm, FactStatus.all, FactStatus.and]

end CnLaw.Semantics.Constitutional.CommonLanguage.GeneralPrinciples
