import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitution.GeneralPrinciples.StateOrgans

/-!
# 《中华人民共和国爱国主义教育法》总则建模（第1至10条）

全国目录编号 `cn_02_053`，2023年10月24日第十四届全国人民代表大会常务委员会第六次会议通过，
自 2024 年 1 月 1 日起施行（版别日 `2024-01-01`）。官方发布文本见中国人大网
`http://www.npc.gov.cn/npc/c2/c30834/202310/t20231024_432535.html`，引文逐字核对自固定镜像
`lexifina/china-law@8cfb75cf/法律/爱国主义教育法`。

## 已建模条款与阅读导航
1. **第1条（立法目的与宪法依据）**：`Art1PurposeFacts` 与 `art1PurposeModel`，核验立法目的要素及“根据宪法”之宪制依据前提。
2. **第2条（全体人民覆盖与五项目标）**：`Art2ScopeFacts` 与 `art2ScopeModel`，刻画面向全体人民的普遍适用边界与情感培育、民族精神、国家观念、团结力量、自觉行动五项要素。
3. **第3条（指导思想、核心统一与主题）**：`Art3GuidanceFacts` 与 `art3GuidanceModel`，刻画旗帜引领、六项指导思想、爱国爱党爱社会主义相统一、维护国家统一和民族团结着力点及民族复兴主题。
4. **第4条（党的领导与四维工作格局）**：`WorkPatternElement`、`art4WorkPatternListModel` 与 `art4GovernanceModel`，明列四项工作格局要素并与坚持党的领导合取。
5. **第5条（四组基本原则）**：`Art5PrincipleFacts` 与 `art5PrincipleModel`，刻画思想引领文化涵育、教育引导实践养成、主题鲜明融入日常、因地制宜注重实效四轴并行要求。
6. **第6条（九项主要内容与兜底边界）**：`EducationContentItem`、`art6ContentListModel` 与 `art6ContentModel`，明列第（一）至（九）项；第（九）项“其他富有爱国主义精神的内容”须另具已核定的爱国主义精神实质依据，不得自动覆盖任意内容。
7. **第7条（铸牢中华民族共同体意识与“五个认同”）**：`FiveIdentification`、`art7IdentificationsModel` 与 `art7CommunityModel`，明列对伟大祖国、中华民族、中华文化、中国共产党、中国特色社会主义五项认同并与各民族交往交流交融及共有精神家园联动。
8. **第8条（文化传承与中华民族现代文明）**：`Art8CultureFacts` 与 `art8CultureModel`，刻画中华优秀传统文化、社会主义核心价值观、文化建设、文化自信与中华民族现代文明五项要素。
9. **第9条（理性包容开放与文明互鉴边界）**：`Art9OpennessFacts` 与 `art9OpennessModel`，刻画爱国主义教育与扩大对外开放相结合、理性包容开放、尊重各国历史特点和文化传统、借鉴吸收人类优秀文明成果的法定边界。
10. **第10条（国庆日集中教育日历边界）**：`art10NationalDayModel`，采用 `CnLaw.Kernel.TimePeriod.Ymd` 对公历 10 月 1 日国庆日作严格日历有效性（fail-closed）与集中庆祝教育联动核验。

## 共用计算口径与模型边界
- 事实条件统一采用三态 `CnLaw.Organization.FactStatus`（`.established` / `.negated` / `.undetermined`），未查明事实绝不静默折算为否定。
- 第10条使用精确公历日期结构 `CnLaw.TimePeriod.Ymd`；非法日期（如 2 月 30 日）一律返回 `.undetermined`（fail-closed）。
- 本模块与既有 `CnLaw.Semantics.Constitutional.PatrioticEducation.ProhibitionsAndLiability`（第30、37至40条）协同覆盖全法，不修改既有模块。
-/

namespace CnLaw.Semantics.Constitutional.PatrioticEducation.GeneralPrinciples

open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "将逐项三值事实按强克林析取汇总，不设定实体法律分类"]
private def anyFact {α : Type} (xs : List α) (f : α → FactStatus) : FactStatus :=
  xs.foldr (fun x acc => (f x).or acc) .negated

@[legal_auxiliary "强克林析取成立的通用分解，用于枚举项核验证明"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强克林合取消解为否定的通用分解，用于锁定三态未决不被折叠为否定"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 第1条：立法目的与宪法依据 -/

/-- 第1条立法目的与宪法依据的核验输入。 -/
@[legal_model] structure Art1PurposeFacts where
  strengthensNewEraEducation : FactStatus
  inheritsPatrioticSpirit : FactStatus
  unitesModernizationAndRejuvenation : FactStatus
  groundedInConstitution : FactStatus
  deriving DecidableEq, Repr

/-- 第1条规则：爱国主义教育制度安排须同时符合加强新时代爱国主义教育、传承弘扬爱国主义精神、
凝聚强国建设与民族复兴力量，并具备“根据宪法”之宪制依据。 -/
@[legal_model] def art1PurposeModel : LegalModel (Art1PurposeFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 1, "1"⟩, "为了加强新时代爱国主义教育，传承和弘扬爱国主义精神，凝聚全面建设社会主义现代化国家、全面推进中华民族伟大复兴的磅礴力量，根据宪法，制定本法。"⟩
    "第1条确立本法的三项立法目的及“根据宪法”的宪制依据前提，四项要素呈合取关系。"
    "仅刻画第1条立法目的与宪法依据的结构对齐，不替代合宪性审查程序。"
    (fun f => FactStatus.all
      [f.strengthensNewEraEducation, f.inheritsPatrioticSpirit,
       f.unitesModernizationAndRejuvenation, f.groundedInConstitution])
    (externalFacts := ["各项立法目的及宪法依据是否经核定成立。"])

/-- 第1条四项要素全称三态核验（成立、否定充要条件完整锁定未决状态），缺乏宪法依据时必为否定。 -/
theorem art1_purpose_requires_constitutional_basis (f : Art1PurposeFacts) :
    (art1PurposeModel.expected f = .established ↔
      f.strengthensNewEraEducation = .established ∧
      f.inheritsPatrioticSpirit = .established ∧
      f.unitesModernizationAndRejuvenation = .established ∧
      f.groundedInConstitution = .established) ∧
    (art1PurposeModel.expected f = .negated ↔
      f.strengthensNewEraEducation = .negated ∨
      f.inheritsPatrioticSpirit = .negated ∨
      f.unitesModernizationAndRejuvenation = .negated ∨
      f.groundedInConstitution = .negated) := by
  constructor
  · simp [art1PurposeModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art1PurposeModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第2条：全体人民覆盖与五项目标 -/

/-- 第2条面向全体人民开展爱国主义教育的核验输入。 -/
@[legal_model] structure Art2ScopeFacts where
  coversAllPeople : FactStatus
  fostersNationalAffection : FactStatus
  inheritsNationalSpirit : FactStatus
  enhancesStateConsciousness : FactStatus
  unitesPatrioticForces : FactStatus
  becomesConvictionPowerAction : FactStatus
  deriving DecidableEq, Repr

/-- 第2条规则：国家在全体人民中开展爱国主义教育，统筹实现情感培育、民族精神传承、
国家观念增强、团结爱国力量及转化为坚定信念、精神力量和自觉行动五项目标。 -/
@[legal_model] def art2ScopeModel : LegalModel (Art2ScopeFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 2, "1"⟩, "中国是世界上历史最悠久的国家之一，中国各族人民共同创造了光辉灿烂的文化、共同缔造了统一的多民族国家。国家在全体人民中开展爱国主义教育，培育和增进对中华民族和伟大祖国的情感，传承民族精神、增强国家观念，壮大和团结一切爱国力量，使爱国主义成为全体人民的坚定信念、精神力量和自觉行动。"⟩
    "第2条明确爱国主义教育对象为全体人民，并与五项培育转化目标合取构成完整指向。"
    "排除任一群体即不符合“在全体人民中开展”的普遍覆盖边界；不替代具体群体职责条款（第15至23条）。"
    (fun f => FactStatus.all
      [f.coversAllPeople, f.fostersNationalAffection, f.inheritsNationalSpirit,
       f.enhancesStateConsciousness, f.unitesPatrioticForces, f.becomesConvictionPowerAction])
    (externalFacts := ["是否面向全体人民以及五项培育转化目标的实现状态。"])

/-- 第2条面向全体人民与五项目标的全称三态核验（完整锁定成立、否定与未决边界）。 -/
theorem art2_universal_scope_required (f : Art2ScopeFacts) :
    (art2ScopeModel.expected f = .established ↔
      f.coversAllPeople = .established ∧
      f.fostersNationalAffection = .established ∧
      f.inheritsNationalSpirit = .established ∧
      f.enhancesStateConsciousness = .established ∧
      f.unitesPatrioticForces = .established ∧
      f.becomesConvictionPowerAction = .established) ∧
    (art2ScopeModel.expected f = .negated ↔
      f.coversAllPeople = .negated ∨
      f.fostersNationalAffection = .negated ∨
      f.inheritsNationalSpirit = .negated ∨
      f.enhancesStateConsciousness = .negated ∨
      f.unitesPatrioticForces = .negated ∨
      f.becomesConvictionPowerAction = .negated) := by
  constructor
  · simp [art2ScopeModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art2ScopeModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第3条：指导思想、核心统一与鲜明主题 -/

/-- 第3条指导思想、核心统一、着力点与鲜明主题的核验输入。 -/
@[legal_model] structure Art3GuidanceFacts where
  upholdsSocialismWithChineseCharacteristics : FactStatus
  followsSixGuidingIdeologies : FactStatus
  unifiesLoveCountryPartySocialism : FactStatus
  focusesUnityAndEthnicSolidarity : FactStatus
  themesModernPowerAndRejuvenation : FactStatus
  deriving DecidableEq, Repr

/-- 第3条规则：爱国主义教育须高举旗帜、坚持六项指导思想、坚持爱国和爱党、爱社会主义相统一、
以维护国家统一和民族团结为着力点，并以强国建设和民族复兴为鲜明主题。 -/
@[legal_model] def art3GuidanceModel : LegalModel (Art3GuidanceFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 3, "1"⟩, "爱国主义教育应当高举中国特色社会主义伟大旗帜，坚持以马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观、习近平新时代中国特色社会主义思想为指导，坚持爱国和爱党、爱社会主义相统一，以维护国家统一和民族团结为着力点，把全面建成社会主义现代化强国、实现中华民族伟大复兴作为鲜明主题。"⟩
    "第3条规定爱国主义教育的旗帜引领、指导思想、三者统一原则、着力点与鲜明主题五项必备要求。"
    "五项要求呈合取关系，任一明确违背即不符合第3条；未核定要素保持未决。"
    (fun f => FactStatus.all
      [f.upholdsSocialismWithChineseCharacteristics, f.followsSixGuidingIdeologies,
       f.unifiesLoveCountryPartySocialism, f.focusesUnityAndEthnicSolidarity,
       f.themesModernPowerAndRejuvenation])
    (externalFacts := ["五项政治与思想指导要素的实际符合状态。"])

/-- 第3条五项指导要素的全称三态充要条件（成立与否定完备刻画，未核定要素保持未决传导）。 -/
theorem art3_guidance_conjunction (f : Art3GuidanceFacts) :
    (art3GuidanceModel.expected f = .established ↔
      f.upholdsSocialismWithChineseCharacteristics = .established ∧
      f.followsSixGuidingIdeologies = .established ∧
      f.unifiesLoveCountryPartySocialism = .established ∧
      f.focusesUnityAndEthnicSolidarity = .established ∧
      f.themesModernPowerAndRejuvenation = .established) ∧
    (art3GuidanceModel.expected f = .negated ↔
      f.upholdsSocialismWithChineseCharacteristics = .negated ∨
      f.followsSixGuidingIdeologies = .negated ∨
      f.unifiesLoveCountryPartySocialism = .negated ∨
      f.focusesUnityAndEthnicSolidarity = .negated ∨
      f.themesModernPowerAndRejuvenation = .negated) := by
  constructor
  · simp [art3GuidanceModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art3GuidanceModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第4条：党的领导与四维工作格局 -/

/-- 第4条明列的四项爱国主义教育工作格局要素。 -/
@[legal_model, legal_non_action] inductive WorkPatternElement where
  | unifiedLeadership
  | jointManagement
  | multiPartyParticipation
  | coordinatedAdvancement
  deriving DecidableEq, Repr

/-- 第4条明列四项工作格局清单。 -/
@[legal_model] def art4WorkPatternListModel : LegalModel (List WorkPatternElement) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 4, "1"⟩, "爱国主义教育坚持中国共产党的领导，健全统一领导、齐抓共管、各方参与、共同推进的工作格局。"⟩
    "第4条明列统一领导、齐抓共管、各方参与、共同推进四项工作格局要素。"
    "仅表达第4条明列工作格局构成要素，具体职责分工由第二章各条规定。"
    [.unifiedLeadership, .jointManagement, .multiPartyParticipation, .coordinatedAdvancement]

@[legal_model] def art4WorkPatternMapping :
    LegalModel.EnumerationMapping art4WorkPatternListModel :=
  art4WorkPatternListModel.mapAtoms
    [("统一领导", .unifiedLeadership),
     ("齐抓共管", .jointManagement),
     ("各方参与", .multiPartyParticipation),
     ("共同推进", .coordinatedAdvancement)]

/-- 第4条领导体制与工作格局的核验输入。 -/
@[legal_model] structure Art4GovernanceFacts where
  upholdsCpcLeadership : FactStatus
  patternStatus : WorkPatternElement → FactStatus

/-- 第4条规则：坚持中国共产党的领导，并健全四项工作格局要素。 -/
@[legal_model] def art4GovernanceModel : LegalModel (Art4GovernanceFacts → FactStatus) :=
  art4WorkPatternListModel.withExpected
    (fun f =>
      f.upholdsCpcLeadership.and
        (FactStatus.all (art4WorkPatternListModel.expected.map f.patternStatus)))
    (conclusion := "第4条要求坚持中国共产党的领导，并同时健全统一领导、齐抓共管、各方参与、共同推进四项格局。")
    (scopeNote := "任一格局要素或党的领导前提否定即不符合第4条。")

/-- 第4条要求坚持党的领导且四项工作格局要素全部成立（完整三态成立与否定刻画）。 -/
theorem art4_governance_pattern_iff (f : Art4GovernanceFacts) :
    (art4GovernanceModel.expected f = .established ↔
      f.upholdsCpcLeadership = .established ∧
      f.patternStatus .unifiedLeadership = .established ∧
      f.patternStatus .jointManagement = .established ∧
      f.patternStatus .multiPartyParticipation = .established ∧
      f.patternStatus .coordinatedAdvancement = .established) ∧
    (art4GovernanceModel.expected f = .negated ↔
      f.upholdsCpcLeadership = .negated ∨
      f.patternStatus .unifiedLeadership = .negated ∨
      f.patternStatus .jointManagement = .negated ∨
      f.patternStatus .multiPartyParticipation = .negated ∨
      f.patternStatus .coordinatedAdvancement = .negated) := by
  constructor
  · simp [art4GovernanceModel, LegalModel.withExpected, art4WorkPatternListModel, LegalModel.literal,
      FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art4GovernanceModel, LegalModel.withExpected, art4WorkPatternListModel, LegalModel.literal,
      FactStatus.all, and_negated_iff]

/-! ## 第5条：四组基本工作原则 -/

/-- 第5条四组工作原则的核验输入。 -/
@[legal_model] structure Art5PrincipleFacts where
  ideologicalGuidanceAndCulturalNurture : FactStatus
  educationalGuidanceAndPracticalCultivation : FactStatus
  clearThemeAndDailyIntegration : FactStatus
  tailoredToLocalConditionsAndEffective : FactStatus
  deriving DecidableEq, Repr

/-- 第5条规则：爱国主义教育应当坚持四组并列原则，强调融入日常、因地制宜与注重实效。 -/
@[legal_model] def art5PrincipleModel : LegalModel (Art5PrincipleFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 5, "1"⟩, "爱国主义教育应当坚持思想引领、文化涵育，教育引导、实践养成，主题鲜明、融入日常，因地制宜、注重实效。"⟩
    "第5条确立思想引领与文化涵育、教育引导与实践养成、主题鲜明与融入日常、因地制宜与注重实效四组原则。"
    "四组原则共同约束实施活动；流于形式、脱离日常或无视因地制宜均不符合本条要求。"
    (fun f => FactStatus.all
      [f.ideologicalGuidanceAndCulturalNurture,
       f.educationalGuidanceAndPracticalCultivation,
       f.clearThemeAndDailyIntegration,
       f.tailoredToLocalConditionsAndEffective])
    (externalFacts := ["四组工作原则在实际活动中的落实情况。"])

/-- 第5条四组工作原则全称三态充要条件（成立与否定完整锁定未决状态）。 -/
theorem art5_principles_iff (f : Art5PrincipleFacts) :
    (art5PrincipleModel.expected f = .established ↔
      f.ideologicalGuidanceAndCulturalNurture = .established ∧
      f.educationalGuidanceAndPracticalCultivation = .established ∧
      f.clearThemeAndDailyIntegration = .established ∧
      f.tailoredToLocalConditionsAndEffective = .established) ∧
    (art5PrincipleModel.expected f = .negated ↔
      f.ideologicalGuidanceAndCulturalNurture = .negated ∨
      f.educationalGuidanceAndPracticalCultivation = .negated ∨
      f.clearThemeAndDailyIntegration = .negated ∨
      f.tailoredToLocalConditionsAndEffective = .negated) := by
  constructor
  · simp [art5PrincipleModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art5PrincipleModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第6条：九项主要内容与第（九）项兜底边界 -/

/-- 第6条明列的九项爱国主义教育主要内容（第（九）项为开放兜底项）。 -/
@[legal_model, legal_non_action] inductive EducationContentItem where
  | guidingIdeologies
  | fiveHistories
  | socialistSystemAndAchievements
  | threeCultures
  | nationalSymbolsAndEmblems
  | landscapeAndCulturalHeritage
  | constitutionLawUnitySecurityDefense
  | heroesMartyrsAndModels
  | otherPatrioticSpiritContent
  deriving DecidableEq, Repr

/-- 第6条主要内容完整明列清单（九项）。 -/
@[legal_model] def art6ContentListModel : LegalModel (List EducationContentItem) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1"⟩, "爱国主义教育的主要内容是："⟩
    "第6条明列八项法定具体内容，并以第（九）项“其他富有爱国主义精神的内容”保持开放。"
    "仅表达法定内容类别；第（九）项须具备实质爱国主义精神依据，不能由开放词项任意扩张。"
    [.guidingIdeologies, .fiveHistories, .socialistSystemAndAchievements, .threeCultures,
     .nationalSymbolsAndEmblems, .landscapeAndCulturalHeritage,
     .constitutionLawUnitySecurityDefense, .heroesMartyrsAndModels, .otherPatrioticSpiritContent]
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.1"⟩, "（一）马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观、习近平新时代中国特色社会主义思想；"⟩ "第（一）项指导思想。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.2"⟩, "（二）中国共产党史、新中国史、改革开放史、社会主义发展史、中华民族发展史；"⟩ "第（二）项“五史”。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.3"⟩, "（三）中国特色社会主义制度，中国共产党带领人民团结奋斗的重大成就、历史经验和生动实践；"⟩ "第（三）项制度与成就。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.4"⟩, "（四）中华优秀传统文化、革命文化、社会主义先进文化；"⟩ "第（四）项三类文化。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.5"⟩, "（五）国旗、国歌、国徽等国家象征和标志；"⟩ "第（五）项国家象征和标志。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.6"⟩, "（六）祖国的壮美河山和历史文化遗产；"⟩ "第（六）项河山与历史文化遗产。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.7"⟩, "（七）宪法和法律，国家统一和民族团结、国家安全和国防等方面的意识和观念；"⟩ "第（七）项法治与安全国防观念。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.8"⟩, "（八）英雄烈士和先进模范人物的事迹及体现的民族精神、时代精神；"⟩ "第（八）项英烈模范与民族时代精神。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 6, "1.9"⟩, "（九）其他富有爱国主义精神的内容。"⟩ "第（九）项兜底条款。"
    ])

@[legal_model] def art6ContentMapping :
    LegalModel.EnumerationMapping art6ContentListModel :=
  art6ContentListModel.mapAtoms
    [("马克思列宁主义、毛泽东思想、邓小平理论、“三个代表”重要思想、科学发展观、习近平新时代中国特色社会主义思想", .guidingIdeologies),
     ("中国共产党史、新中国史、改革开放史、社会主义发展史、中华民族发展史", .fiveHistories),
     ("中国特色社会主义制度，中国共产党带领人民团结奋斗的重大成就、历史经验和生动实践", .socialistSystemAndAchievements),
     ("中华优秀传统文化、革命文化、社会主义先进文化", .threeCultures),
     ("国旗、国歌、国徽等国家象征和标志", .nationalSymbolsAndEmblems),
     ("祖国的壮美河山和历史文化遗产", .landscapeAndCulturalHeritage),
     ("宪法和法律，国家统一和民族团结、国家安全和国防等方面的意识和观念", .constitutionLawUnitySecurityDefense),
     ("英雄烈士和先进模范人物的事迹及体现的民族精神、时代精神", .heroesMartyrsAndModels),
     ("其他富有爱国主义精神的内容", .otherPatrioticSpiritContent)]

/-- 第6条具体活动内容是否落入法定主要内容的核验输入。
`itemPresent` 逐项标记活动内容是否涉及对应项；`otherHasPatrioticSpirit` 专门核定第（九）项是否确实“富有爱国主义精神”。 -/
@[legal_model] structure Art6ContentCase where
  itemPresent : EducationContentItem → FactStatus
  otherHasPatrioticSpirit : FactStatus

/-- 第6条规则：第（一）至（八）项任一项成立即落入主要内容；第（九）项须与“富有爱国主义精神”合取成立。 -/
@[legal_model] def art6ContentModel : LegalModel (Art6ContentCase → FactStatus) :=
  art6ContentListModel.withExpected
    (fun c =>
      anyFact art6ContentListModel.expected fun
        | .otherPatrioticSpiritContent =>
          (c.itemPresent .otherPatrioticSpiritContent).and c.otherHasPatrioticSpirit
        | item => c.itemPresent item)
    (conclusion := "第（一）至（八）项任一项成立即属第6条主要内容；第（九）项开放兜底须另经核定确属富有爱国主义精神。")
    (scopeNote := "仅判定教育内容是否落入第6条法定范围，不代表已符合第3条或第9条全部导向要求。")

/-- 第6条第（九）项在缺乏“富有爱国主义精神”核定时不得单凭兜底归入主要内容。 -/
theorem art6_item9_requires_patriotic_spirit (c : Art6ContentCase)
    (h18 : ∀ i : EducationContentItem, i ≠ .otherPatrioticSpiritContent → c.itemPresent i = .negated) :
    art6ContentModel.expected c =
      (c.itemPresent .otherPatrioticSpiritContent).and c.otherHasPatrioticSpirit := by
  have hg : c.itemPresent .guidingIdeologies = .negated := h18 .guidingIdeologies (by decide)
  have hf : c.itemPresent .fiveHistories = .negated := h18 .fiveHistories (by decide)
  have hs : c.itemPresent .socialistSystemAndAchievements = .negated := h18 .socialistSystemAndAchievements (by decide)
  have hc : c.itemPresent .threeCultures = .negated := h18 .threeCultures (by decide)
  have hn : c.itemPresent .nationalSymbolsAndEmblems = .negated := h18 .nationalSymbolsAndEmblems (by decide)
  have hl : c.itemPresent .landscapeAndCulturalHeritage = .negated := h18 .landscapeAndCulturalHeritage (by decide)
  have hcl : c.itemPresent .constitutionLawUnitySecurityDefense = .negated := h18 .constitutionLawUnitySecurityDefense (by decide)
  have hh : c.itemPresent .heroesMartyrsAndModels = .negated := h18 .heroesMartyrsAndModels (by decide)
  simp only [art6ContentModel, LegalModel.withExpected, art6ContentListModel, LegalModel.literal,
    anyFact, List.foldr, hg, hf, hs, hc, hn, hl, hcl, hh]
  cases c.itemPresent .otherPatrioticSpiritContent <;> cases c.otherHasPatrioticSpirit <;> rfl

/-- 第6条全部九项主要内容全称三态充要条件（成立与否定完备刻画，排除任一项删漏、析取误改合取或未决折叠）。 -/
theorem art6_enumerated_item_sufficient (c : Art6ContentCase) :
    (art6ContentModel.expected c = .established ↔
      c.itemPresent .guidingIdeologies = .established ∨
      c.itemPresent .fiveHistories = .established ∨
      c.itemPresent .socialistSystemAndAchievements = .established ∨
      c.itemPresent .threeCultures = .established ∨
      c.itemPresent .nationalSymbolsAndEmblems = .established ∨
      c.itemPresent .landscapeAndCulturalHeritage = .established ∨
      c.itemPresent .constitutionLawUnitySecurityDefense = .established ∨
      c.itemPresent .heroesMartyrsAndModels = .established ∨
      (c.itemPresent .otherPatrioticSpiritContent = .established ∧
       c.otherHasPatrioticSpirit = .established)) ∧
    (art6ContentModel.expected c = .negated ↔
      c.itemPresent .guidingIdeologies = .negated ∧
      c.itemPresent .fiveHistories = .negated ∧
      c.itemPresent .socialistSystemAndAchievements = .negated ∧
      c.itemPresent .threeCultures = .negated ∧
      c.itemPresent .nationalSymbolsAndEmblems = .negated ∧
      c.itemPresent .landscapeAndCulturalHeritage = .negated ∧
      c.itemPresent .constitutionLawUnitySecurityDefense = .negated ∧
      c.itemPresent .heroesMartyrsAndModels = .negated ∧
      (c.itemPresent .otherPatrioticSpiritContent = .negated ∨
       c.otherHasPatrioticSpirit = .negated)) := by
  constructor
  · simp only [art6ContentModel, LegalModel.withExpected, art6ContentListModel, LegalModel.literal,
      anyFact, List.foldr, or_established_iff, FactStatus.and_eq_established_iff]
    simp
  · simp only [art6ContentModel, LegalModel.withExpected, art6ContentListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.or_eq_negated_iff, and_negated_iff]
    simp

/-! ## 第7条：铸牢中华民族共同体意识与“五个认同” -/

/-- 第7条明列的“五个认同”对象。 -/
@[legal_model, legal_non_action] inductive FiveIdentification where
  | greatMotherland
  | chineseNation
  | chineseCulture
  | communistPartyOfChina
  | socialismWithChineseCharacteristics
  deriving DecidableEq, Repr

/-- 第7条“五个认同”清单。 -/
@[legal_model] def art7IdentificationsModel : LegalModel (List FiveIdentification) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 7, "1"⟩, "国家开展铸牢中华民族共同体意识教育，促进各民族交往交流交融，增进对伟大祖国、中华民族、中华文化、中国共产党、中国特色社会主义的认同，构筑中华民族共有精神家园。"⟩
    "第7条明列对伟大祖国、中华民族、中华文化、中国共产党、中国特色社会主义五项认同。"
    "五项认同共同构成铸牢中华民族共同体意识教育的核心认同维度。"
    [.greatMotherland, .chineseNation, .chineseCulture,
     .communistPartyOfChina, .socialismWithChineseCharacteristics]

@[legal_model] def art7IdentificationsMapping :
    LegalModel.EnumerationMapping art7IdentificationsModel :=
  art7IdentificationsModel.mapAtoms
    [("伟大祖国", .greatMotherland),
     ("中华民族", .chineseNation),
     ("中华文化", .chineseCulture),
     ("中国共产党", .communistPartyOfChina),
     ("中国特色社会主义", .socialismWithChineseCharacteristics)]

@[legal_model, legal_organization_use] def art7IdentificationsOrgRefs :
    OrganizationReferences art7IdentificationsMapping :=
  art7IdentificationsMapping.orgRefs fun
    | .communistPartyOfChina =>
      some (.organization CnLaw.Semantics.Constitution.StateInstitutions.communistPartyId)
    | _ => none

/-- 第7条铸牢中华民族共同体意识教育的核验输入。 -/
@[legal_model] structure Art7CommunityFacts where
  conductsCommunityConsciousnessEducation : FactStatus
  promotesInterethnicExchange : FactStatus
  identificationStatus : FiveIdentification → FactStatus
  buildsSharedSpiritualHome : FactStatus

/-- 第7条规则：国家须开展铸牢中华民族共同体意识教育，促进各民族交往交流交融，全面增进“五个认同”并构筑中华民族共有精神家园。 -/
@[legal_model] def art7CommunityModel : LegalModel (Art7CommunityFacts → FactStatus) :=
  art7IdentificationsModel.withExpected
    (fun f =>
      FactStatus.all
        ([f.conductsCommunityConsciousnessEducation,
          f.promotesInterethnicExchange, f.buildsSharedSpiritualHome] ++
          art7IdentificationsModel.expected.map f.identificationStatus))
    (conclusion := "第7条将国家开展铸牢中华民族共同体意识教育、促进各民族交往交流交融、增进全部“五个认同”与构筑共有精神家园合取为统一要求。")
    (scopeNote := "开展共同体意识教育行为、交往交流交融、共有精神家园与五项认同均由独立外部事实核验，缺漏任一项即不满足第7条完整要求。")

/-- 第7条全称三态充要条件（开展共同体意识教育、交往交流交融、共有精神家园与全部“五个认同”成立与否定完备锁定）。 -/
theorem art7_five_identifications_iff (f : Art7CommunityFacts) :
    (art7CommunityModel.expected f = .established ↔
      f.conductsCommunityConsciousnessEducation = .established ∧
      f.promotesInterethnicExchange = .established ∧
      f.buildsSharedSpiritualHome = .established ∧
      f.identificationStatus .greatMotherland = .established ∧
      f.identificationStatus .chineseNation = .established ∧
      f.identificationStatus .chineseCulture = .established ∧
      f.identificationStatus .communistPartyOfChina = .established ∧
      f.identificationStatus .socialismWithChineseCharacteristics = .established) ∧
    (art7CommunityModel.expected f = .negated ↔
      f.conductsCommunityConsciousnessEducation = .negated ∨
      f.promotesInterethnicExchange = .negated ∨
      f.buildsSharedSpiritualHome = .negated ∨
      f.identificationStatus .greatMotherland = .negated ∨
      f.identificationStatus .chineseNation = .negated ∨
      f.identificationStatus .chineseCulture = .negated ∨
      f.identificationStatus .communistPartyOfChina = .negated ∨
      f.identificationStatus .socialismWithChineseCharacteristics = .negated) := by
  constructor
  · simp [art7CommunityModel, LegalModel.withExpected, art7IdentificationsModel, LegalModel.literal,
      FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art7CommunityModel, LegalModel.withExpected, art7IdentificationsModel, LegalModel.literal,
      FactStatus.all, and_negated_iff]

/-! ## 第8条：文化传承与中华民族现代文明 -/

/-- 第8条文化建设要求的核验输入。 -/
@[legal_model] structure Art8CultureFacts where
  inheritsTraditionalCulture : FactStatus
  promotesCoreSocialistValues : FactStatus
  advancesSocialistCulture : FactStatus
  firmsCulturalConfidence : FactStatus
  buildsModernChineseCivilization : FactStatus
  deriving DecidableEq, Repr

/-- 第8条规则：爱国主义教育应当坚持传承发展中华优秀传统文化、弘扬社会主义核心价值观、
推进中国特色社会主义文化建设、坚定文化自信、建设中华民族现代文明。 -/
@[legal_model] def art8CultureModel : LegalModel (Art8CultureFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 8, "1"⟩, "爱国主义教育应当坚持传承和发展中华优秀传统文化，弘扬社会主义核心价值观，推进中国特色社会主义文化建设，坚定文化自信，建设中华民族现代文明。"⟩
    "第8条规定文化传承、核心价值观、文化建设、文化自信与现代文明五项并行要求。"
    "仅刻画第8条文化导向要求；具体文物与遗产保护职责另见第25条。"
    (fun f => FactStatus.all
      [f.inheritsTraditionalCulture, f.promotesCoreSocialistValues,
       f.advancesSocialistCulture, f.firmsCulturalConfidence,
       f.buildsModernChineseCivilization])
    (externalFacts := ["五项文化建设导向的实际落实状态。"])

/-- 第8条五项文化导向要求全称三态充要条件（完整锁定未决状态）。 -/
theorem art8_culture_conjunction (f : Art8CultureFacts) :
    (art8CultureModel.expected f = .established ↔
      f.inheritsTraditionalCulture = .established ∧
      f.promotesCoreSocialistValues = .established ∧
      f.advancesSocialistCulture = .established ∧
      f.firmsCulturalConfidence = .established ∧
      f.buildsModernChineseCivilization = .established) ∧
    (art8CultureModel.expected f = .negated ↔
      f.inheritsTraditionalCulture = .negated ∨
      f.promotesCoreSocialistValues = .negated ∨
      f.advancesSocialistCulture = .negated ∨
      f.firmsCulturalConfidence = .negated ∨
      f.buildsModernChineseCivilization = .negated) := by
  constructor
  · simp [art8CultureModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art8CultureModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第9条：理性包容开放与文明互鉴边界 -/

/-- 第9条爱国主义教育与对外开放结合的核验输入。 -/
@[legal_model] structure Art9OpennessFacts where
  combinesWithOpeningUp : FactStatus
  rationalInclusiveOpen : FactStatus
  respectsOtherNationsTraditions : FactStatus
  learnsFromAllHumanCivilizations : FactStatus
  deriving DecidableEq, Repr

/-- 第9条规则：爱国主义教育必须与扩大对外开放结合，坚持理性、包容、开放，
尊重各国历史特点和文化传统，借鉴吸收人类一切优秀文明成果。 -/
@[legal_model] def art9OpennessModel : LegalModel (Art9OpennessFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 9, "1"⟩, "爱国主义教育应当把弘扬爱国主义精神与扩大对外开放结合起来，坚持理性、包容、开放，尊重各国历史特点和文化传统，借鉴吸收人类一切优秀文明成果。"⟩
    "第9条确立爱国主义教育的对外开放与文明互鉴法定边界，排斥封闭排外或贬损他国文化传统的做法。"
    "四项要件呈合取关系；明确否定“理性、包容、开放”或“尊重各国历史特点和文化传统”即违反第9条。"
    (fun f => FactStatus.all
      [f.combinesWithOpeningUp, f.rationalInclusiveOpen,
       f.respectsOtherNationsTraditions, f.learnsFromAllHumanCivilizations])
    (externalFacts := ["活动是否结合扩大对外开放、坚持理性包容开放、尊重他国历史文化传统并借鉴人类优秀文明成果。"])

/-- 第9条法定开放边界全称三态核验：封闭排外或不尊重他国文化传统直接导致否定，未核定要素保持未决。 -/
theorem art9_exclusionary_conduct_fails (f : Art9OpennessFacts) :
    (art9OpennessModel.expected f = .established ↔
      f.combinesWithOpeningUp = .established ∧
      f.rationalInclusiveOpen = .established ∧
      f.respectsOtherNationsTraditions = .established ∧
      f.learnsFromAllHumanCivilizations = .established) ∧
    (art9OpennessModel.expected f = .negated ↔
      f.combinesWithOpeningUp = .negated ∨
      f.rationalInclusiveOpen = .negated ∨
      f.respectsOtherNationsTraditions = .negated ∨
      f.learnsFromAllHumanCivilizations = .negated) := by
  constructor
  · simp [art9OpennessModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art9OpennessModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第10条：每年10月1日国庆日集中开展爱国主义教育 -/

/-- 第10条国庆日集中教育的核验输入。 -/
@[legal_model] structure Art10NationalDayCase where
  date : Ymd
  holdsDiverseCelebrations : FactStatus
  conductsConcentratedEducation : FactStatus
  deriving DecidableEq, Repr

/-- 第10条规则：先以 `Ymd.valid` 校验公历日期合法性（非法日期返回 `.undetermined`）；
仅在合法公历 10 月 1 日触发国庆日集中庆祝与爱国主义教育要求。返回 `(isNationalDay, compliance)`。 -/
@[legal_model] def art10NationalDayModel :
    LegalModel (Art10NationalDayCase → FactStatus × FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 10, "1"⟩, "在每年10月1日中华人民共和国国庆日，国家和社会各方面举行多种形式的庆祝活动，集中开展爱国主义教育。"⟩
    "第一分量判断公历日期是否为合法 10 月 1 日国庆日（非法日期 fail-closed 返回未定）；第二分量判断国庆日当天的庆祝活动与集中教育是否落实。"
    "非 10 月 1 日不触发第10条专项国庆日集中义务，但不排除其他重要纪念日（第28条）或日常教育要求。"
    (fun c =>
      if !c.date.valid then (.undetermined, .undetermined)
      else
        let isOct1 := FactStatus.ofBool (c.date.month == 10 && c.date.day == 1)
        (isOct1, isOct1.and (c.holdsDiverseCelebrations.and c.conductsConcentratedEducation)))
    (assumptions := ["输入日期为公历 `Ymd`；非法日期 fail-closed 保留 `.undetermined`。"])
    (externalFacts := ["待核日期以及国家和社会各方面开展庆祝活动和集中教育的落实情况。"])

/-- 第10条公历国庆日全称三态边界：非法日期两分量均为未定；合法日期完整锁定两分量的成立与否定条件。 -/
theorem art10_national_day_calendar_boundary (c : Art10NationalDayCase) :
    (c.date.valid = false → art10NationalDayModel.expected c = (.undetermined, .undetermined)) ∧
    ((art10NationalDayModel.expected c).1 = .established ↔
      c.date.valid = true ∧ c.date.month = 10 ∧ c.date.day = 1) ∧
    ((art10NationalDayModel.expected c).1 = .negated ↔
      c.date.valid = true ∧ (c.date.month ≠ 10 ∨ c.date.day ≠ 1)) ∧
    ((art10NationalDayModel.expected c).2 = .established ↔
      c.date.valid = true ∧ c.date.month = 10 ∧ c.date.day = 1 ∧
      c.holdsDiverseCelebrations = .established ∧ c.conductsConcentratedEducation = .established) ∧
    ((art10NationalDayModel.expected c).2 = .negated ↔
      c.date.valid = true ∧
      ((c.date.month ≠ 10 ∨ c.date.day ≠ 1) ∨
       c.holdsDiverseCelebrations = .negated ∨
       c.conductsConcentratedEducation = .negated)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro hv
    simp [art10NationalDayModel, LegalModel.literal, hv]
  · by_cases hv : c.date.valid = true
    · cases hm : (c.date.month == 10) <;> cases hd : (c.date.day == 1) <;>
        simp [art10NationalDayModel, LegalModel.literal, hv, hm, hd, FactStatus.ofBool] <;>
        simp_all [beq_iff_eq]
    · simp [art10NationalDayModel, LegalModel.literal, hv]
  · by_cases hv : c.date.valid = true
    · cases hm : (c.date.month == 10) <;> cases hd : (c.date.day == 1) <;>
        simp [art10NationalDayModel, LegalModel.literal, hv, hm, hd, FactStatus.ofBool] <;>
        simp_all [beq_iff_eq]
    · simp [art10NationalDayModel, LegalModel.literal, hv]
  · by_cases hv : c.date.valid = true
    · cases hm : (c.date.month == 10) <;> cases hd : (c.date.day == 1) <;>
        simp [art10NationalDayModel, LegalModel.literal, hv, hm, hd, FactStatus.ofBool,
          FactStatus.and_eq_established_iff] <;>
        simp_all [beq_iff_eq]
    · simp [art10NationalDayModel, LegalModel.literal, hv]
  · by_cases hv : c.date.valid = true
    · cases hm : (c.date.month == 10) <;> cases hd : (c.date.day == 1) <;>
        simp [art10NationalDayModel, LegalModel.literal, hv, hm, hd, FactStatus.ofBool,
          and_negated_iff] <;>
        simp_all [beq_iff_eq]
    · simp [art10NationalDayModel, LegalModel.literal, hv]

example : (art10NationalDayModel.expected ⟨⟨2024, 10, 1⟩, .established, .established⟩) = (.established, .established) := by decide
example : (art10NationalDayModel.expected ⟨⟨2024, 9, 30⟩, .established, .established⟩) = (.negated, .negated) := by decide
example : (art10NationalDayModel.expected ⟨⟨2024, 2, 30⟩, .established, .established⟩) = (.undetermined, .undetermined) := by decide

end CnLaw.Semantics.Constitutional.PatrioticEducation.GeneralPrinciples
