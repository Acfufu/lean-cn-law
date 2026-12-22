import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国国家通用语言文字法》汉语拼音、国际中文教育、管理监督与施行日期建模（第20、22至28、32条）

全国目录编号 `cn_02_036`，2025年12月27日修订，自 2026 年 1 月 1 日起施行（版别日 `2026-01-01`）。
引文逐字核对自固定镜像 `lexifina/china-law@8cfb75cf/法律/国家通用语言文字法`。
第10至14、17、21条已由 `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandards` 建模，
第15、16、18、19、29至31条已由 `CnLaw.Semantics.Constitutional.CommonLanguage.UsageAndLiability` 建模，
第1至9条已由 `CnLaw.Semantics.Constitutional.CommonLanguage.GeneralPrinciples` 建模；
本模块补齐其余全部九条（第20、22、23至28、32条），使《国家通用语言文字法》达到 32/32 条全覆盖。

## 已建模条款与阅读导航
1. **第20条（《汉语拼音方案》拼写注音、罗马字母拼写统一规范与初等教育教学）**：三款分别刻画拼写注音工具、中国人名/地名/中文文献罗马字母拼写及汉字不便领域适用、以及仅限初等教育的汉语拼音教学义务。
2. **第22条（国际中文教育）**：国际中文教育应当教授国家通用语言文字并促进人类文明交流互鉴，与第11条国内学校教育区分适用域。
3. **第23条（国务院语言文字工作部门规划管理与国务院有关部门本系统本行业管理）**：区分第1款全国规划指导管理监督与第2款严格限于“本系统、本行业”的部门管理。
4. **第24条（地方语言文字工作部门和其他有关部门本行政区域管理监督）**：严格限定于“本行政区域内”，跨行政区域越权不触发第24条权限。
5. **第25条（县级以上市场监管部门三组商业监管对象与第15条跨条字面差异）**：明列企业名称、商品的名称/包装/说明、广告三组对象；并正式证出其与第15条第（四）（五）项的字面差异——第25条未单列“事业组织名称”与“招牌”，个案须另查对象兼具的属性（如招牌兼含广告内容时仍以广告属性落入市场监管）、地域规则与第30条职责依据。
6. **第26条（国务院语言文字工作部门专属颁布普通话水平测试等级标准）**：专属中央语言文字工作部门，地方部门或其他行业部门不得单方颁布国家等级标准。
7. **第27条（外国人名地名专有名词与科技术语译名审定）**：由国务院语言文字工作部门或者其他有关部门组织审定（析取职权）。
8. **第28条（公民组织批评建议与投诉举报机制、收件处理前提双读法及文本边界）**：区分投诉指向、机关实际收件与实体核查结论三层事实；并列“接到指向第二章投诉举报即触发按规定及时处理义务”（程序收件读法）与“须以已证实实体违法为前提”（实体前提窄读法）两项未核验候选读法，证出同一已收件事项在实体待查或查明不成立时两读法的精确分歧，并记录第28条字面限于第二章且本法未设固定日数上限（留交法学复核）。
9. **第32条（2026年1月1日施行日期精确日历边界）**：采用 `CnLaw.Kernel.TimePeriod.Ymd`，非法日期 fail-closed 返回 `.undetermined`，精确刻画 `2025-12-31`（未施行）与 `2026-01-01`（已施行）临界点。
-/

namespace CnLaw.Semantics.Constitutional.CommonLanguage.PinyinSupervisionAndEffective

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

/-! ## 第20条：《汉语拼音方案》与初等教育汉语拼音教学 -/

/-- 第20条第2款明列的《汉语拼音方案》适用领域。 -/
@[legal_model, legal_non_action] inductive PinyinDomain where
  | chinesePersonalNames
  | chinesePlaceNames
  | chineseLiterature
  | hanziInconvenientField
  deriving DecidableEq, Repr

@[legal_model] def art20DomainListModel : LegalModel (List PinyinDomain) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 20, "2"⟩, "《汉语拼音方案》是中国人名、地名和中文文献罗马字母拼写法的统一规范，并用于汉字不便或者不能使用的领域。"⟩
    "第20条第2款明列中国人名、地名、中文文献罗马字母拼写统一规范及汉字不便或者不能使用的领域四项适用场景。"
    "仅刻画法定适用领域，不替代具体人名地名拼写国家标准细则。"
    [.chinesePersonalNames, .chinesePlaceNames, .chineseLiterature, .hanziInconvenientField]

@[legal_model] def art20DomainMapping : LegalModel.EnumerationMapping art20DomainListModel :=
  art20DomainListModel.mapAtoms
    [("中国人名", .chinesePersonalNames),
     ("地名", .chinesePlaceNames),
     ("中文文献", .chineseLiterature),
     ("汉字不便或者不能使用的领域", .hanziInconvenientField)]

/-- 第20条三款核验输入。 -/
@[legal_model] structure Art20PinyinFacts where
  usesCommonLanguageSpellingOrAnnotation : FactStatus
  domainStatus : PinyinDomain → FactStatus
  isElementaryEducation : FactStatus

/-- 第20条三款输出：`spellingAnnotationTool`（第1款）、`romanizationOrFallbackApplies`（第2款）、`pinyinTeachingMandatory`（第3款仅限初等教育）。 -/
@[legal_model] structure Art20Outcome where
  spellingAnnotationTool : FactStatus
  romanizationOrFallbackApplies : FactStatus
  pinyinTeachingMandatory : FactStatus
  deriving DecidableEq, Repr

/-- 第20条规则：分别判定拼写注音工具属性、罗马字母统一规范及汉字不便领域适用、初等教育汉语拼音教学义务。 -/
@[legal_model] def art20PinyinModel : LegalModel (Art20PinyinFacts → Art20Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 20, "1"⟩, "国家通用语言文字以《汉语拼音方案》作为拼写和注音工具。"⟩
    "第20条分三款规定《汉语拼音方案》的拼写注音地位、四类统一拼写/替代适用领域及初等教育强制教学要求。"
    "第3款仅对初等教育设定强制汉语拼音教学义务，中等与高等教育不直接落入第3款。"
    (fun f =>
      { spellingAnnotationTool := f.usesCommonLanguageSpellingOrAnnotation
        romanizationOrFallbackApplies := anyFact art20DomainListModel.expected f.domainStatus
        pinyinTeachingMandatory := f.isElementaryEducation })
    (supporting := [
      .related art20DomainListModel.reading.source "第20条第2款四类适用领域。",
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 20, "3"⟩, "初等教育应当进行汉语拼音教学。"⟩ "第20条第3款初等教育教学义务。"
    ])
    (externalFacts := ["是否涉及拼写注音、是否落入四类适用领域以及是否属于初等教育阶段。"])

/-- 第20条三款全称三态完整核验：拼写注音工具、四类领域适用（成立与否定完备锁定未决）及初等教育边界。 -/
theorem art20_pinyin_domains_and_elementary_boundary (f : Art20PinyinFacts) :
    (art20PinyinModel.expected f).spellingAnnotationTool = f.usesCommonLanguageSpellingOrAnnotation ∧
    (art20PinyinModel.expected f).pinyinTeachingMandatory = f.isElementaryEducation ∧
    ((art20PinyinModel.expected f).romanizationOrFallbackApplies = .established ↔
      f.domainStatus .chinesePersonalNames = .established ∨
      f.domainStatus .chinesePlaceNames = .established ∨
      f.domainStatus .chineseLiterature = .established ∨
      f.domainStatus .hanziInconvenientField = .established) ∧
    ((art20PinyinModel.expected f).romanizationOrFallbackApplies = .negated ↔
      f.domainStatus .chinesePersonalNames = .negated ∧
      f.domainStatus .chinesePlaceNames = .negated ∧
      f.domainStatus .chineseLiterature = .negated ∧
      f.domainStatus .hanziInconvenientField = .negated) := by
  refine ⟨rfl, rfl, ?_, ?_⟩
  · simp [art20PinyinModel, LegalModel.literal, art20DomainListModel, anyFact, List.foldr,
      or_established_iff]
  · simp [art20PinyinModel, LegalModel.literal, art20DomainListModel, anyFact, List.foldr,
      FactStatus.or_eq_negated_iff]

/-! ## 第22条：国际中文教育 -/

/-- 第22条国际中文教育核验输入。 -/
@[legal_model] structure Art22IntlChineseFacts where
  isInternationalChineseEducation : FactStatus
  teachesCommonLanguage : FactStatus
  promotesCivilizationExchange : FactStatus
  deriving DecidableEq, Repr

/-- 第22条规则：国际中文教育应当教授国家通用语言文字，并通过国际交流合作促进人类文明交流互鉴。 -/
@[legal_model] def art22IntlChineseModel : LegalModel (Art22IntlChineseFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 22, "1"⟩, "国际中文教育应当教授国家通用语言文字，通过国际交流合作促进人类文明交流互鉴。"⟩
    "第22条要求国际中文教育教授国家通用语言文字并促进文明交流互鉴。"
    "国内学校教育教学用语用字另见第11条；第22条不要求国内义务教育统编教材规定。"
    (fun f => FactStatus.all
      [f.isInternationalChineseEducation, f.teachesCommonLanguage, f.promotesCivilizationExchange])
    (externalFacts := ["是否属于国际中文教育、是否教授国家通用语言文字及是否促进文明交流互鉴。"])

/-- 第22条国际中文教育三要素全称三态充要条件（完整锁定未决状态）。 -/
theorem art22_intl_chinese_iff (f : Art22IntlChineseFacts) :
    (art22IntlChineseModel.expected f = .established ↔
      f.isInternationalChineseEducation = .established ∧
      f.teachesCommonLanguage = .established ∧
      f.promotesCivilizationExchange = .established) ∧
    (art22IntlChineseModel.expected f = .negated ↔
      f.isInternationalChineseEducation = .negated ∨
      f.teachesCommonLanguage = .negated ∨
      f.promotesCivilizationExchange = .negated) := by
  constructor
  · simp [art22IntlChineseModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art22IntlChineseModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第23条：国务院语言文字工作部门与国务院有关部门管理权限 -/

/-- 第23条中央部门两款核验输入。 -/
@[legal_model] structure Art23CentralAdminFacts where
  isStateCouncilLanguageDept : FactStatus
  isStateCouncilRelevantDept : FactStatus
  withinOwnSystemAndIndustry : FactStatus
  deriving DecidableEq, Repr

/-- 第23条规则：返回 `(第1款国务院语言文字工作部门全局规划指导管理监督权, 第2款国务院有关部门本系统本行业管理权)`。 -/
@[legal_model] def art23CentralAdminModel :
    LegalModel (Art23CentralAdminFacts → FactStatus × FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 23, "1"⟩, "国家通用语言文字工作由国务院语言文字工作部门负责规划指导、管理监督。"⟩
    "第23条第1款赋予国务院语言文字工作部门全国统筹规划管理监督职能；第2款将国务院其他有关部门管理权限限定于本系统、本行业。"
    "国务院其他有关部门不得依据第23条第2款跨系统跨行业执法。"
    (fun f =>
      (f.isStateCouncilLanguageDept,
       f.isStateCouncilRelevantDept.and f.withinOwnSystemAndIndustry))
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 23, "2"⟩, "国务院有关部门管理本系统、本行业的国家通用语言文字的使用。"⟩ "第23条第2款本系统本行业边界。"
    ])
    (externalFacts := ["部门属性以及涉案事项是否属于本系统、本行业范围。"])

/-- 第23条两款全称三态完整核验：国务院语言文字部门全国统筹与国务院有关部门本系统本行业边界（完整锁定未决状态）。 -/
theorem art23_system_industry_boundary (f : Art23CentralAdminFacts) :
    ((art23CentralAdminModel.expected f).1 = f.isStateCouncilLanguageDept) ∧
    ((art23CentralAdminModel.expected f).2 = .established ↔
      f.isStateCouncilRelevantDept = .established ∧ f.withinOwnSystemAndIndustry = .established) ∧
    ((art23CentralAdminModel.expected f).2 = .negated ↔
      f.isStateCouncilRelevantDept = .negated ∨ f.withinOwnSystemAndIndustry = .negated) := by
  exact ⟨rfl, FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩

/-! ## 第24条：地方语言文字工作部门和其他有关部门本行政区域管理监督 -/

/-- 第24条地方管理监督核验输入。 -/
@[legal_model] structure Art24LocalSupervisionFacts where
  isLocalLanguageOrRelevantDept : FactStatus
  withinOwnAdminRegion : FactStatus
  deriving DecidableEq, Repr

/-- 第24条规则：地方语言文字工作部门和其他有关部门管理和监督“本行政区域内”的国家通用语言文字使用。 -/
@[legal_model] def art24LocalSupervisionModel :
    LegalModel (Art24LocalSupervisionFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 24, "1"⟩, "地方语言文字工作部门和其他有关部门，管理和监督本行政区域内的国家通用语言文字的使用。"⟩
    "第24条将地方语言文字工作部门和其他有关部门的管理监督权限限定于本行政区域内。"
    "超出本行政区域范围不具备第24条项下属地管辖权限。"
    (fun f => f.isLocalLanguageOrRelevantDept.and f.withinOwnAdminRegion)
    (externalFacts := ["地方部门身份以及被监管使用行为是否发生在本行政区域内。"])

/-- 第24条属地管辖全称三态边界定理：跨行政区域时管辖权为否定，未核定保持未决。 -/
theorem art24_territorial_jurisdiction_boundary (f : Art24LocalSupervisionFacts) :
    (art24LocalSupervisionModel.expected f = .established ↔
      f.isLocalLanguageOrRelevantDept = .established ∧ f.withinOwnAdminRegion = .established) ∧
    (art24LocalSupervisionModel.expected f = .negated ↔
      f.isLocalLanguageOrRelevantDept = .negated ∨ f.withinOwnAdminRegion = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩

/-! ## 第25条：县级以上市场监管部门监管对象及与第15条的跨条不对称 -/

/-- 第25条明列的市场监督管理部门监管对象（另附对照项用于刻画第15条“事业组织名称”与“招牌”的跨条边界）。 -/
@[legal_model, legal_non_action] inductive MarketRegObject where
  | enterpriseName
  | goodsNamePackageDescription
  | advertisement
  | publicInstitutionName
  | shopSignboard
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于与第15条第（五）项“企业事业组织名称”对照，检验第25条字面未列“事业组织名称”的边界"]
  MarketRegObject.publicInstitutionName
attribute [legal_auxiliary "用于与第15条第（四）项“招牌、广告用字”对照，检验第25条字面未列“招牌”的边界"]
  MarketRegObject.shopSignboard

/-- 第25条明列的市场监管三组对象清单（企业名称、商品的名称包装说明、广告）。 -/
@[legal_model] def art25MarketObjectsModel : LegalModel (List MarketRegObject) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 25, "1"⟩, "县级以上人民政府市场监督管理部门依法对企业名称和商品的名称、包装、说明以及广告的用语用字进行管理和监督。"⟩
    "第25条明列县级以上市场监督管理部门的监管对象为企业名称、商品的名称/包装/说明以及广告三组。"
    "相较于第15条第（四）（五）项，第25条字面未单列“事业组织名称”与“招牌”。具体分工须逐案结合对象兼具的属性（例如同时发布商品广告的招牌仍可按“广告”落入市场监管）、地域规范及第30条“依据各自职责”确定；其中事业单位名称登记审查见《事业单位登记管理暂行条例实施细则》，部分地方修法前曾由城管部门处理公共场所招牌用字，但不能据此泛化为全国一律归口住建部门或排除兼含广告情形下的市场监管权限。"
    [.enterpriseName, .goodsNamePackageDescription, .advertisement]

@[legal_model] def art25MarketObjectsMapping :
    LegalModel.EnumerationMapping art25MarketObjectsModel :=
  art25MarketObjectsModel.mapAtoms
    [("企业名称", .enterpriseName),
     ("商品的名称、包装、说明", .goodsNamePackageDescription),
     ("广告", .advertisement)]

/-- 第25条核验输入。 -/
@[legal_model] structure Art25MarketRegFacts where
  isCountyOrAboveMarketRegDept : FactStatus
  obj : MarketRegObject
  deriving DecidableEq, Repr

/-- 第25条规则：县级以上人民政府市场监督管理部门仅对第25条明列的三组商业对象享有本条直接监管权限。 -/
@[legal_model] def art25MarketRegModel : LegalModel (Art25MarketRegFacts → FactStatus) :=
  art25MarketObjectsModel.withExpected
    (fun f =>
      let objCovered := FactStatus.ofBool (art25MarketObjectsModel.expected.contains f.obj)
      f.isCountyOrAboveMarketRegDept.and objCovered)
    (conclusion := "第25条字面将企业名称、商品名称/包装/说明、广告三组对象单列予县级以上市场监管部门，未单列事业组织名称与纯招牌。")
    (scopeNote := "本函数按单一对象属性逐类查询：纯招牌仅以招牌属性查询得否定，但同一招牌同时发布广告时以广告属性查询得 `dept`；第25条未单列的对象须逐案另查兼具属性、地域规则及第30条职责依据，不笼统转交单一其他机关。")

/-- 反隐藏跨条范围不对称全称定理（第15条 vs 第25条，覆盖全部五类对象构造子）：
第15条第（四）（五）项涵盖“招牌、广告”与“企业事业组织名称”，而第25条仅将“企业名称”“商品的名称、包装、说明”
和“广告”三组对象划归县级以上市场监管部门（权限精确等于 `dept`）；对“事业组织名称”与“招牌”，第25条权限恒为否定。 -/
theorem art15_art25_market_regulation_scope_asymmetry (dept : FactStatus) (obj : MarketRegObject) :
    art25MarketRegModel.expected ⟨dept, obj⟩ =
      (match obj with
       | .enterpriseName | .goodsNamePackageDescription | .advertisement => dept
       | .publicInstitutionName | .shopSignboard => .negated) ∧
    art25MarketRegModel.expected ⟨dept, .publicInstitutionName⟩ = .negated ∧
    art25MarketRegModel.expected ⟨dept, .shopSignboard⟩ = .negated ∧
    art25MarketRegModel.expected ⟨dept, .enterpriseName⟩ = dept ∧
    art25MarketRegModel.expected ⟨dept, .goodsNamePackageDescription⟩ = dept ∧
    art25MarketRegModel.expected ⟨dept, .advertisement⟩ = dept := by
  cases dept <;> cases obj <;> decide

/-! ## 第26条：国务院语言文字工作部门专属颁布普通话水平测试等级标准 -/

/-- 第26条核验输入。 -/
@[legal_model] structure Art26TestStandardFacts where
  isStateCouncilLanguageDept : FactStatus
  promulgatesPutonghuaTestStandard : FactStatus
  deriving DecidableEq, Repr

/-- 第26条规则：普通话水平测试等级标准由国务院语言文字工作部门专属颁布。 -/
@[legal_model] def art26TestStandardModel : LegalModel (Art26TestStandardFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 26, "1"⟩, "国务院语言文字工作部门颁布普通话水平测试等级标准。"⟩
    "第26条将普通话水平测试等级标准的颁布权专属配置予国务院语言文字工作部门。"
    "注意与第21条第3款对照：特定面向公众行业从业人员的等级要求由国务院有关行业主管部门会同国务院语言文字工作部门共同规定，但基础测试等级标准由国务院语言文字工作部门单方颁布。"
    (fun f => f.isStateCouncilLanguageDept.and f.promulgatesPutonghuaTestStandard)
    (externalFacts := ["颁布机关是否为国务院语言文字工作部门以及是否颁布普通话水平测试等级标准。"])

/-- 第26条专属颁布权全称三态边界定理：非国务院语言文字工作部门颁布时核验为否定，未核定保持未决。 -/
theorem art26_exclusive_promulgation_boundary (f : Art26TestStandardFacts) :
    (art26TestStandardModel.expected f = .established ↔
      f.isStateCouncilLanguageDept = .established ∧
      f.promulgatesPutonghuaTestStandard = .established) ∧
    (art26TestStandardModel.expected f = .negated ↔
      f.isStateCouncilLanguageDept = .negated ∨
      f.promulgatesPutonghuaTestStandard = .negated) :=
  ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩

/-! ## 第27条：外国专有名词与科学技术术语译名审定 -/

/-- 第27条明列的两类译名审定对象。 -/
@[legal_model, legal_non_action] inductive TranslationReviewObject where
  | foreignProperNoun
  | scientificTechnicalTerm
  deriving DecidableEq, Repr

@[legal_model] def art27ObjectListModel : LegalModel (List TranslationReviewObject) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 27, "1"⟩, "外国人名、地名等专有名词和科学技术术语译成国家通用语言文字，由国务院语言文字工作部门或者其他有关部门组织审定。"⟩
    "第27条涵盖外国人名、地名等专有名词与科学技术术语译成国家通用语言文字的组织审定。"
    "审定机关采用“国务院语言文字工作部门或者其他有关部门”析取职权结构。"
    [.foreignProperNoun, .scientificTechnicalTerm]

@[legal_model] def art27ObjectMapping : LegalModel.EnumerationMapping art27ObjectListModel :=
  art27ObjectListModel.mapAtoms
    [("外国人名、地名等专有名词", .foreignProperNoun),
     ("科学技术术语", .scientificTechnicalTerm)]

/-- 第27条译名审定核验输入。 -/
@[legal_model] structure Art27TranslationFacts where
  objectStatus : TranslationReviewObject → FactStatus
  translatedIntoCommonLanguage : FactStatus
  organizedByStateCouncilLangDept : FactStatus
  organizedByOtherRelevantDept : FactStatus

/-- 第27条规则：两类对象译成国家通用语言文字，由国务院语言文字工作部门或者其他有关部门之一组织审定即具备法定主体依据。 -/
@[legal_model] def art27TranslationReviewModel : LegalModel (Art27TranslationFacts → FactStatus) :=
  art27ObjectListModel.withExpected
    (fun f =>
      let objHit := anyFact art27ObjectListModel.expected f.objectStatus
      let authHit := f.organizedByStateCouncilLangDept.or f.organizedByOtherRelevantDept
      FactStatus.all [objHit, f.translatedIntoCommonLanguage, authHit])
    (conclusion := "外国专有名词或科技术语译成国家通用语言文字，须由国务院语言文字工作部门或其他有关部门组织审定。")
    (scopeNote := "不替代具体全国科学技术名词审定委员会或外语地名汉字译写规则。")

/-- 第27条析取职权全称三态充要条件定理（完整锁定未决状态）。 -/
theorem art27_translation_review_iff (f : Art27TranslationFacts) :
    (art27TranslationReviewModel.expected f = .established ↔
      (f.objectStatus .foreignProperNoun = .established ∨
       f.objectStatus .scientificTechnicalTerm = .established) ∧
      f.translatedIntoCommonLanguage = .established ∧
      (f.organizedByStateCouncilLangDept = .established ∨
       f.organizedByOtherRelevantDept = .established)) ∧
    (art27TranslationReviewModel.expected f = .negated ↔
      (f.objectStatus .foreignProperNoun = .negated ∧
       f.objectStatus .scientificTechnicalTerm = .negated) ∨
      f.translatedIntoCommonLanguage = .negated ∨
      (f.organizedByStateCouncilLangDept = .negated ∧
       f.organizedByOtherRelevantDept = .negated)) := by
  constructor
  · simp [art27TranslationReviewModel, LegalModel.withExpected, art27ObjectListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art27TranslationReviewModel, LegalModel.withExpected, art27ObjectListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第28条：社会监督、投诉举报、收件处理前提双读法及第二章适用边界 -/

/-- 第28条第二句“接到投诉、举报的机关应当按照规定及时处理”处理义务前提的两种未核验读法：
- `proceduralReceiptTriggersHandling`（程序收件读法）：公民、组织向有关机关提出指向第二章用语用字问题的投诉、举报，机关实际接到后即触发按规定及时处理（含受理审查、核查与答复）义务，不以受理前已查明实体违法为前提，亦不因最终查明违法不成立而溯及抹除处理义务；
- `substantiveViolationPrecondition`（实体前提窄读法）：将第1句实体违法与不合规范标准要件一并作为第2句及时处理义务的前置条件。 -/
@[legal_auxiliary "用于并列对照第28条第2句“接到投诉、举报的机关应当按照规定及时处理”的程序收件与实体前提两种解释口径，非条文明列枚举"]
inductive Art28HandlingReading where
  | proceduralReceiptTriggersHandling
  | substantiveViolationPrecondition
  deriving DecidableEq, Repr

/-- 第28条投诉举报与及时处理核验输入，显性分离三层事实：
1. 投诉指向与实际收件：`complaintTargetsChapter2Use`（投诉举报指向涉嫌违反第二章用语用字问题）、`organReceivedComplaintOrReport`（有关机关实际接到该投诉举报，区别于仅寄出尚未送达）；
2. 实体核查结论：`violatesChapter2`（实体上是否违反第二章有关规定）、`failsNationalNormsAndStandards`（实体上是否不按规范标准使用）；
3. 跨章对照：`violatesArt4ObstructionOnly`（仅属第一章第4条妨碍学习使用情形）。 -/
@[legal_model] structure Art28ComplaintFacts where
  violatesChapter2 : FactStatus
  violatesArt4ObstructionOnly : FactStatus
  failsNationalNormsAndStandards : FactStatus
  complaintTargetsChapter2Use : FactStatus
  organReceivedComplaintOrReport : FactStatus
  deriving DecidableEq, Repr

/-- 第28条输出结果：
- `criticismAndComplaintRightTriggered`：实体满足违反第二章且不合规范标准时，第1句批评建议与投诉举报权条件成立；
- `proceduralTimelyHandlingDuty`（程序收件读法）：指向第二章用语用字的投诉举报一经机关实际接到，即触发“按照规定及时处理”义务（不因实体待查或最终不成立而消失）；
- `substantiveConditionedHandlingDuty`（实体前提窄读法）：须兼备实体违法、不合规范标准、指向第二章及机关实际接到方触发及时处理义务；
- `outsideChapter2Art4ObstructionGap`：非第二章违法但属第一章第4条妨碍学习使用，落入第28条字面适用范围外；
- `hasFixedStatutoryDayLimitInThisLaw`：本法正文未设具体办理日数上限（`.negated`，转致“按照规定”配套规范）。 -/
@[legal_model] structure Art28Outcome where
  criticismAndComplaintRightTriggered : FactStatus
  proceduralTimelyHandlingDuty : FactStatus
  substantiveConditionedHandlingDuty : FactStatus
  outsideChapter2Art4ObstructionGap : FactStatus
  hasFixedStatutoryDayLimitInThisLaw : FactStatus
  deriving DecidableEq, Repr

/-- 在给定读法下计算第28条第2句接件机关的及时处理义务。 -/
@[legal_model] def art28HandlingDuty (r : Art28HandlingReading) (f : Art28ComplaintFacts) : FactStatus :=
  match r with
  | .proceduralReceiptTriggersHandling =>
    f.complaintTargetsChapter2Use.and f.organReceivedComplaintOrReport
  | .substantiveViolationPrecondition =>
    FactStatus.all
      [f.violatesChapter2, f.failsNationalNormsAndStandards,
       f.complaintTargetsChapter2Use, f.organReceivedComplaintOrReport]

/-- 第28条规则：分开刻画第1句实体情形、第2句程序收件处理义务与实体前提窄读法、第一章第4条跨章边界，以及本法未设固定处理日数上限。 -/
@[legal_model] def art28ComplaintModel : LegalModel (Art28ComplaintFacts → Art28Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 28, "1"⟩, "对违反本法第二章有关规定，不按照国家通用语言文字的规范和标准使用语言文字的，公民、组织可以提出批评和建议，并可以向有关机关投诉、举报。接到投诉、举报的机关应当按照规定及时处理。"⟩
    "第28条区分第1句针对违反第二章且不合规范标准行为的批评建议/投诉举报权，与第2句接件机关“按照规定及时处理”义务；模型显性分离投诉指向、机关实际收件与实体核查结论，并列程序收件与实体前提两种读法供法学复核。"
    "两项文本边界如实保留：（1）第1句字面限于“第二章有关规定”，未涵括第一章第4条妨碍学习使用（另见第31条）；（2）本法正文未设固定处理日数上限，转致“按照规定”配套规范（如市场监管总局令第121号第15条自2026-04-15起仅对其有权处理的投诉设七个工作日决定受理与否，不能泛化为全部举报的办结期限）。"
    (fun f =>
      let substantiveTrigger := f.violatesChapter2.and f.failsNationalNormsAndStandards
      { criticismAndComplaintRightTriggered := substantiveTrigger
        proceduralTimelyHandlingDuty := art28HandlingDuty .proceduralReceiptTriggersHandling f
        substantiveConditionedHandlingDuty := art28HandlingDuty .substantiveViolationPrecondition f
        outsideChapter2Art4ObstructionGap := f.violatesChapter2.not.and f.violatesArt4ObstructionOnly
        hasFixedStatutoryDayLimitInThisLaw := .negated })
    (supporting := [
      .related ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 4, "1"⟩, "公民有学习和使用国家通用语言文字的权利。任何组织或者个人都不得妨碍公民学习和使用国家通用语言文字。"⟩ "第4条第1款位于第一章总则，不在第28条字面所指“第二章有关规定”范围内。"
    ])
    (externalFacts := [
      "实体上是否违反第二章有关规定及是否不合国家规范标准",
      "投诉、举报是否指向第二章用语用字问题",
      "有关机关是否实际接到该投诉、举报（区别于仅寄出尚未送达）",
      "配套程序规范中的具体受理与办结时限"
    ])

/-- 第28条第2句两种及时处理前提读法均以 `status := .unverified` 登记为 `Interpretation.Candidate` 交法学复核。 -/
@[legal_model] def art28HandlingCandidate (r : Art28HandlingReading) :
    Interpretation.Candidate Art28ComplaintFacts where
  id := match r with
    | .proceduralReceiptTriggersHandling => "common_language.art28.proceduralReceipt"
    | .substantiveViolationPrecondition => "common_language.art28.substantivePrecondition"
  provisionId := "cn_02_036#28.1"
  methods := [.literal, .systematic]
  basis := {
    kind := .doctrinalOpinion
    sourceTitle := "《国家通用语言文字法》第28条第2句“接到投诉、举报的机关应当按照规定及时处理”触发前提对照（待法学复核）"
    scopeNote := "对照以投诉指向与机关实际收件为程序节点，与将第1句已证实实体违法作为前置条件的两种读法"
  }
  status := .unverified
  applies := fun f =>
    f.complaintTargetsChapter2Use = .established ∧ f.organReceivedComplaintOrReport = .established
  holds := fun f => art28HandlingDuty r f = .established

@[legal_model] def art28HandlingCandidateModel :
    LegalModel (Art28HandlingReading → Interpretation.Candidate Art28ComplaintFacts) :=
  art28ComplaintModel.withExpected
    art28HandlingCandidate
    (conclusion := "并列登记第28条第2句接件处理前提的程序收件与实体前提两种候选解释，均标为 `unverified` 交法学复核。")
    (scopeNote := "不替立法机关或司法实务预先裁断唯一口径。")

/-- 反隐藏跨章与收件处理边界全称定理（第28条 vs 第4条，五项输出全称三态完整刻画 + 不可抹除性 + 未送达门槛 + 双读法分歧）：
1. 完整刻画第1句批评投诉权、程序收件处理义务、实体前提处理义务及跨章第4条边界的成立与否定充要条件；
2. **同一已收件事项不可抹除性**：只要投诉指向第二章且机关已实际接到，无论实体违法与规范标准处于待查（`.undetermined`）还是最终查明不成立（`.negated`），`proceduralTimelyHandlingDuty` 恒为 `.established`；
3. **实际收件程序节点**：当机关尚未接到（`organReceivedComplaintOrReport = .negated`）时，即使实体违法与不合规范标准均成立，两项处理义务均恒为 `.negated`；
4. **双读法形式化分歧**：在已收件但实体待查或最终查明不成立的合法输入上，两候选读法构成非空真 `Interpretation.DisagreeOn`；
5. 本法正文未设固定处理日数上限（`hasFixedStatutoryDayLimitInThisLaw = .negated`）。 -/
theorem art28_chapter2_scope_and_deadline_gap (f : Art28ComplaintFacts) :
    ((art28ComplaintModel.expected f).criticismAndComplaintRightTriggered = .established ↔
      f.violatesChapter2 = .established ∧ f.failsNationalNormsAndStandards = .established) ∧
    ((art28ComplaintModel.expected f).criticismAndComplaintRightTriggered = .negated ↔
      f.violatesChapter2 = .negated ∨ f.failsNationalNormsAndStandards = .negated) ∧
    ((art28ComplaintModel.expected f).proceduralTimelyHandlingDuty = .established ↔
      f.complaintTargetsChapter2Use = .established ∧ f.organReceivedComplaintOrReport = .established) ∧
    ((art28ComplaintModel.expected f).proceduralTimelyHandlingDuty = .negated ↔
      f.complaintTargetsChapter2Use = .negated ∨ f.organReceivedComplaintOrReport = .negated) ∧
    ((art28ComplaintModel.expected f).substantiveConditionedHandlingDuty = .established ↔
      f.violatesChapter2 = .established ∧
      f.failsNationalNormsAndStandards = .established ∧
      f.complaintTargetsChapter2Use = .established ∧
      f.organReceivedComplaintOrReport = .established) ∧
    ((art28ComplaintModel.expected f).substantiveConditionedHandlingDuty = .negated ↔
      f.violatesChapter2 = .negated ∨
      f.failsNationalNormsAndStandards = .negated ∨
      f.complaintTargetsChapter2Use = .negated ∨
      f.organReceivedComplaintOrReport = .negated) ∧
    ((art28ComplaintModel.expected f).outsideChapter2Art4ObstructionGap = .established ↔
      f.violatesChapter2 = .negated ∧ f.violatesArt4ObstructionOnly = .established) ∧
    ((art28ComplaintModel.expected f).outsideChapter2Art4ObstructionGap = .negated ↔
      f.violatesChapter2 = .established ∨ f.violatesArt4ObstructionOnly = .negated) ∧
    -- 已收件指向第二章的投诉：实体待查或查明不成立均不抹除程序处理义务
    (f.complaintTargetsChapter2Use = .established → f.organReceivedComplaintOrReport = .established →
      (art28ComplaintModel.expected f).proceduralTimelyHandlingDuty = .established) ∧
    -- 仅寄出未送达（机关未接到）：即使实体违法成立，处理义务亦未触发
    (f.organReceivedComplaintOrReport = .negated →
      (art28ComplaintModel.expected f).proceduralTimelyHandlingDuty = .negated ∧
      (art28ComplaintModel.expected f).substantiveConditionedHandlingDuty = .negated) ∧
    Interpretation.DisagreeOn
      (fun x : Art28ComplaintFacts =>
        x.complaintTargetsChapter2Use = .established ∧ x.organReceivedComplaintOrReport = .established)
      (art28HandlingCandidate .proceduralReceiptTriggersHandling).holds
      (art28HandlingCandidate .substantiveViolationPrecondition).holds ∧
    (art28ComplaintModel.expected f).hasFixedStatutoryDayLimitInThisLaw = .negated := by
  refine ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _,
    FactStatus.and_eq_established_iff _ _, and_negated_iff _ _,
    ?_, ?_, ?_, ?_, ?_, ?_, ?_, rfl⟩
  · simp [art28ComplaintModel, LegalModel.literal, art28HandlingDuty,
      FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art28ComplaintModel, LegalModel.literal, art28HandlingDuty,
      FactStatus.all, and_negated_iff]
  · cases h2 : f.violatesChapter2 <;> cases h4 : f.violatesArt4ObstructionOnly <;>
      simp [art28ComplaintModel, LegalModel.literal, h2, h4, FactStatus.not, FactStatus.and]
  · cases h2 : f.violatesChapter2 <;> cases h4 : f.violatesArt4ObstructionOnly <;>
      simp [art28ComplaintModel, LegalModel.literal, h2, h4, FactStatus.not, FactStatus.and]
  · intro ht hr
    simp [art28ComplaintModel, LegalModel.literal, art28HandlingDuty, ht, hr, FactStatus.and]
  · intro hnr
    refine ⟨?_, ?_⟩
    · cases hc : f.complaintTargetsChapter2Use <;>
        simp [art28ComplaintModel, LegalModel.literal, art28HandlingDuty, hc, hnr, FactStatus.and]
    · simp [art28ComplaintModel, LegalModel.literal, art28HandlingDuty,
        FactStatus.all, and_negated_iff, hnr]
  · refine ⟨⟨.undetermined, .negated, .undetermined, .established, .established⟩,
      ⟨rfl, rfl⟩, Or.inl ⟨?_, ?_⟩⟩
    · simp only [art28HandlingCandidate]; decide
    · simp only [art28HandlingCandidate]; decide

/-! ## 第32条：2026年1月1日施行日期精确日历边界 -/

/-- 第32条施行日期核验输入。 -/
@[legal_model] structure Art32EffectiveDateCase where
  date : Ymd
  deriving DecidableEq, Repr

/-- 第32条2025年修订版施行日：`2026-01-01`。 -/
@[legal_model] def art32EffectiveDate : Ymd := ⟨2026, 1, 1⟩

/-- 第32条规则：先以 `Ymd.valid` 校验公历日期合法性（非法日期返回 `.undetermined`）；
合法日期不早于 2026 年 1 月 1 日（含当日）返回 `.established`，早于该日返回 `.negated`。 -/
@[legal_model] def art32InForceModel : LegalModel (Art32EffectiveDateCase → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_036", "2026-01-01", .ordinary 32, "1"⟩, "本法自2026年1月1日起施行。"⟩
    "本法2025年修订文本自2026年1月1日（含当日）起施行；早于该日尚未施行，非法公历日期 fail-closed 返回 `.undetermined`。"
    "仅刻画2025年修订文本施行起算日，不推定对2026年1月1日前行为（适用2000年原法）的溯及力。"
    (fun c =>
      if !c.date.valid then .undetermined
      else FactStatus.ofBool (art32EffectiveDate.le c.date))
    (assumptions := ["输入为公历 `Ymd`；非法日期 fail-closed 保留 `.undetermined`。"])
    (externalFacts := ["待核定行为或事件发生的实际公历日期。"])

/-- 第32条施行日期全称三态边界定理：任意 `Ymd` 下，合法且不早于 2026-01-01 返回 `.established`，
合法且早于 2026-01-01 返回 `.negated`，非法日期 fail-closed 返回 `.undetermined`；
并给出 2025-12-31、2026-01-01 与非法 2026-02-29 临界见证。 -/
theorem art32_effective_date_boundary (c : Art32EffectiveDateCase) :
    (art32InForceModel.expected c = .established ↔
      c.date.valid = true ∧ art32EffectiveDate.le c.date = true) ∧
    (art32InForceModel.expected c = .negated ↔
      c.date.valid = true ∧ art32EffectiveDate.le c.date = false) ∧
    (art32InForceModel.expected c = .undetermined ↔ c.date.valid = false) ∧
    (art32InForceModel.expected ⟨⟨2025, 12, 31⟩⟩ = .negated) ∧
    (art32InForceModel.expected ⟨⟨2026, 1, 1⟩⟩ = .established) ∧
    (art32InForceModel.expected ⟨⟨2026, 2, 29⟩⟩ = .undetermined) := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide⟩
  · cases hv : c.date.valid <;> cases hl : art32EffectiveDate.le c.date <;>
      simp [art32InForceModel, LegalModel.literal, hv, hl, FactStatus.ofBool]
  · cases hv : c.date.valid <;> cases hl : art32EffectiveDate.le c.date <;>
      simp [art32InForceModel, LegalModel.literal, hv, hl, FactStatus.ofBool]
  · cases hv : c.date.valid <;> cases hl : art32EffectiveDate.le c.date <;>
      simp [art32InForceModel, LegalModel.literal, hv, hl, FactStatus.ofBool]

end CnLaw.Semantics.Constitutional.CommonLanguage.PinyinSupervisionAndEffective
