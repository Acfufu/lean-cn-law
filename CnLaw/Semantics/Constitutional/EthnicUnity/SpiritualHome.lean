import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.GeneralPrinciples.StateOrgans
import CnLaw.Semantics.Constitution.StateInstitutions.IndependentPowers
import CnLaw.Semantics.Constitutional.EthnicUnity.Editions
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples

/-!
# 《中华人民共和国民族团结进步促进法》第二章 构筑共有精神家园（第11—21条）

本模块依据《中华人民共和国民族团结进步促进法》（2026年3月12日通过，自2026年7月1日起施行；
全国目录编号 `cn_02_055`），完整建模第二章构筑共有精神家园（第11—21条）：
- 第11条：社会主义核心价值观引领、三项教育（爱国主义、集体主义、社会主义）与“五个认同”；
- 第12条：“五史”宣传教育、“五观”引导（第1款）与公民维护国旗、国歌、国徽等国家象征和标志尊严的义务（第2款）；
- 第13条：三类文化发展、各民族优秀传统文化创造性转化与创新性发展，以及各级人民政府对七类文化资源的发掘、保护与合理利用；
- 第14条：中华文明标识体系（第1款）、各级人民政府五类公共展示场景（第2款）及公民不得侮辱、贬损、亵渎中华民族形象与历史的禁令（第3款）；
- 第15条：推广普及国家通用语言文字与禁止妨碍（第1款）、学校基本用语用字（第2款）、国家机关公务用语及法定双语公文同步提供义务（第3款）、四类组织在公共场合同时使用时的位置顺序突出义务（第4款），以及尊重保障少数民族语言文字学习使用与古籍保护（第5款）；
- 第16条：学校及其他教育机构四类教育体系融合、国家统编教材使用审核与国务院有关部门系列教材读本编写；
- 第17条：史料、话语、理论三大体系建设、人才培养学科机构建设与中外学术交流合作；
- 第18条：国民教育、干部教育、社会教育三大教育体系纳入及各级人民政府利用三类资源开展教育；
- 第19条：新闻媒体、出版单位、网络服务提供者宣传展示义务（第1款）与国家国际传播能力建设及对外人文交流（第2款）；
- 第20条：家庭家教家风融入（第1款）及未成年人父母或其他监护人的家庭教育正向责任与禁止灌输不利观念的双轨义务（第2款）；
- 第21条：面向港澳同胞（第1款）、台湾同胞（第2款）与海外侨胞（第3款）的三类分类工作机制。

## 建模口径与边界
- 所有引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/民族团结进步促进法`），版别锚定 `Editions.ethnicUnityFamily` 的 `.enacted2026`。
- 全部事实输入使用 `FactStatus` 三值逻辑，保留 `.undetermined` 未决状态，不静默折叠为否定。
-/

namespace CnLaw.Semantics.Constitutional.EthnicUnity.SpiritualHome

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitutional.EthnicUnity.Editions (ethnicUnityFamily)
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)

/-! ## 第11条：社会主义核心价值观与“五个认同” -/

/-- 第11条明列的“五个认同”对象。 -/
@[legal_model, legal_non_action] inductive FiveIdentities where
  | greatMotherland
  | chineseNation
  | chineseCulture
  | communistPartyOfChina
  | socialismWithChineseCharacteristics
  deriving DecidableEq, Repr

@[legal_model] def art11Identities : LegalModel (List FiveIdentities) :=
  ethnicUnityFamily.literalModel .enacted2026 11 "1"
    "国家坚持以社会主义核心价值观为引领，深化爱国主义、集体主义、社会主义教育，引导各族群众弘扬以爱国主义为核心的民族精神和以改革创新为核心的时代精神，坚定对伟大祖国、中华民族、中华文化、中国共产党、中国特色社会主义的认同。"
    "第11条以社会主义核心价值观为引领，深化三项教育并引导坚定对伟大祖国、中华民族、中华文化、中国共产党、中国特色社会主义的“五个认同”。"
    "仅刻画第11条“五个认同”及核心价值观与精神引导的合取构成，不度量个体主观认同分值。"
    [.greatMotherland, .chineseNation, .chineseCulture,
      .communistPartyOfChina, .socialismWithChineseCharacteristics]
    (externalFacts := ["教育引导安排是否以社会主义核心价值观为引领、涵盖三项教育与两种精神并覆盖全部五个认同。"])

@[legal_model] def art11IdentitiesMapping : LegalModel.EnumerationMapping art11Identities :=
  art11Identities.mapAtoms
    [("伟大祖国", .greatMotherland),
     ("中华民族", .chineseNation),
     ("中华文化", .chineseCulture),
     ("中国共产党", .communistPartyOfChina),
     ("中国特色社会主义", .socialismWithChineseCharacteristics)]

/-- 复用宪法总纲已登记的中国共产党组织身份标识，其余四项非组织对象保持 `none`。 -/
@[legal_model, legal_organization_use] def art11IdentityOrgRefs :
    OrganizationReferences art11IdentitiesMapping :=
  art11IdentitiesMapping.orgRefs fun
    | .communistPartyOfChina => some (.organization CnLaw.Semantics.Constitution.StateInstitutions.communistPartyId)
    | _ => none

/-- 第11条核验输入。 -/
@[legal_model] structure Art11Facts where
  coreValuesGuided : FactStatus
  threeEducationsDeepened : FactStatus
  nationalAndEraSpiritPromoted : FactStatus
  identityGuided : FiveIdentities → FactStatus

/-- 判定第11条思想引领与“五个认同”培育是否全面满足。 -/
@[legal_model] def evalArt11 (f : Art11Facts) : FactStatus :=
  (f.coreValuesGuided.and (f.threeEducationsDeepened.and f.nationalAndEraSpiritPromoted)).and
    (FactStatus.all (art11Identities.expected.map f.identityGuided))

@[legal_model] def art11Model : LegalModel (Art11Facts → FactStatus) :=
  art11Identities.withExpected evalArt11
    (conclusion := "社会主义核心价值观引领、三项教育、两种精神弘扬及全部“五个认同”须同时具备。")

/-- 全称性质：第11条思想引领三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art11_five_identities_iff (f : Art11Facts) :
    (art11Model.expected f = .established ↔
      f.coreValuesGuided = .established ∧
      f.threeEducationsDeepened = .established ∧
      f.nationalAndEraSpiritPromoted = .established ∧
      (∀ id : FiveIdentities, f.identityGuided id = .established)) ∧
    (art11Model.expected f = .negated ↔
      f.coreValuesGuided = .negated ∨
      f.threeEducationsDeepened = .negated ∨
      f.nationalAndEraSpiritPromoted = .negated ∨
      (∃ id : FiveIdentities, f.identityGuided id = .negated)) := by
  constructor
  · change evalArt11 f = .established ↔ _
    simp only [evalArt11, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art11Identities, Edition.Family.literalModel, LegalModel.literal, and_assoc]
    constructor
    · rintro ⟨h1, h2, h3, hall⟩
      refine ⟨h1, h2, h3, fun id => hall (f.identityGuided id) (List.mem_map.mpr ⟨id, ?_, rfl⟩)⟩
      cases id <;> decide
    · rintro ⟨h1, h2, h3, hall⟩
      refine ⟨h1, h2, h3, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨id, _, rfl⟩
      exact hall id
  · change evalArt11 f = .negated ↔ _
    simp only [evalArt11, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art11Identities, Edition.Family.literalModel, LegalModel.literal, or_assoc]
    constructor
    · rintro (h1 | h2 | h3 | ⟨x, hx, hxn⟩)
      · exact Or.inl h1
      · exact Or.inr (Or.inl h2)
      · exact Or.inr (Or.inr (Or.inl h3))
      · rcases List.mem_map.mp hx with ⟨id, _, rfl⟩
        exact Or.inr (Or.inr (Or.inr ⟨id, hxn⟩))
    · rintro (h1 | h2 | h3 | ⟨id, hid⟩)
      · exact Or.inl h1
      · exact Or.inr (Or.inl h2)
      · exact Or.inr (Or.inr (Or.inl h3))
      · refine Or.inr (Or.inr (Or.inr ⟨f.identityGuided id, List.mem_map.mpr ⟨id, ?_, rfl⟩, hid⟩))
        cases id <;> decide

/-! ## 第12条：“五史”教育、“五观”引导与维护国家象征标志尊严 -/

/-- 第12条第1款明列的“五史”宣传教育内容。 -/
@[legal_model, legal_non_action] inductive FiveHistories where
  | partyHistory
  | prcHistory
  | reformAndOpeningHistory
  | socialismDevelopmentHistory
  | chineseNationHistory
  deriving DecidableEq, Repr

/-- 第12条第1款明列的“五观”。 -/
@[legal_model, legal_non_action] inductive FiveViews where
  | stateView
  | historyView
  | ethnicView
  | cultureView
  | religionView
  deriving DecidableEq, Repr

/-- 第12条第2款明列的国家象征和标志类别（原文含“等国家象征和标志”开放兜底）。 -/
@[legal_model, legal_non_action] inductive NationalSymbolKind where
  | nationalFlag
  | nationalAnthem
  | nationalEmblem
  | otherNationalSymbol
  deriving DecidableEq, Repr

@[legal_model] def art12Histories : LegalModel (List FiveHistories) :=
  ethnicUnityFamily.literalModel .enacted2026 12 "1"
    "国家组织开展中国共产党史、新中国史、改革开放史、社会主义发展史、中华民族发展史宣传教育，引导各族群众牢固树立正确的国家观、历史观、民族观、文化观、宗教观。"
    "第12条第1款要求国家组织开展“五史”宣传教育并引导牢固树立正确“五观”。"
    "仅刻画第12条第1款“五史”与“五观”的累计结构。"
    [.partyHistory, .prcHistory, .reformAndOpeningHistory,
      .socialismDevelopmentHistory, .chineseNationHistory]
    (externalFacts := ["宣传教育是否覆盖全部五史并引导树立正确五观。"])

@[legal_model] def art12HistoriesMapping : LegalModel.EnumerationMapping art12Histories :=
  art12Histories.mapAtoms
    [("中国共产党史", .partyHistory),
     ("新中国史", .prcHistory),
     ("改革开放史", .reformAndOpeningHistory),
     ("社会主义发展史", .socialismDevelopmentHistory),
     ("中华民族发展史", .chineseNationHistory)]

@[legal_model] def art12Views : LegalModel (List FiveViews) :=
  art12Histories.withExpected [.stateView, .historyView, .ethnicView, .cultureView, .religionView]
    (conclusion := "第12条第1款明列国家观、历史观、民族观、文化观、宗教观“五观”。")

@[legal_model] def art12ViewsMapping : LegalModel.EnumerationMapping art12Views :=
  art12Views.mapAtoms
    [("国家观", .stateView),
     ("历史观", .historyView),
     ("民族观", .ethnicView),
     ("文化观", .cultureView),
     ("宗教观", .religionView)]

@[legal_model] def art12Symbols : LegalModel (List NationalSymbolKind) :=
  ethnicUnityFamily.literalModel .enacted2026 12 "2"
    "中华人民共和国公民应当增强国家观念，传承和弘扬爱国主义精神，维护国旗、国歌、国徽等国家象征和标志的尊严。"
    "第12条第2款规定中华人民共和国公民应当增强国家观念、传承弘扬爱国主义精神，并维护国旗、国歌、国徽等国家象征和标志的尊严。"
    "义务主体限定为中华人民共和国公民；侮辱国旗、国歌、国徽的专门法律责任另见相关单行法及刑法。"
    [.nationalFlag, .nationalAnthem, .nationalEmblem, .otherNationalSymbol]
    (externalFacts := ["当事人是否具有中国国籍及是否履行国家观念、爱国主义精神与国家象征尊严维护义务。"])

@[legal_model] def art12SymbolsMapping : LegalModel.EnumerationMapping art12Symbols :=
  art12Symbols.mapAtoms
    [("国旗", .nationalFlag),
     ("国歌", .nationalAnthem),
     ("国徽", .nationalEmblem),
     ("等国家象征和标志", .otherNationalSymbol)]

/-- 第12条双款核验输入。 -/
@[legal_model] structure Art12Facts where
  historyEducated : FiveHistories → FactStatus
  viewGuided : FiveViews → FactStatus
  isPrcCitizen : FactStatus
  enhancesStateConsciousnessAndPatriotism : FactStatus
  upholdsSymbolDignity : NationalSymbolKind → FactStatus

/-- 第12条双款评估结果。 -/
@[legal_model] structure Art12Outcome where
  stateEducationCompliant : FactStatus
  citizenSymbolDutyCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 判定第12条两款履行情况。 -/
@[legal_model] def evalArt12 (f : Art12Facts) : Art12Outcome :=
  { stateEducationCompliant :=
      (FactStatus.all (art12Histories.expected.map f.historyEducated)).and
        (FactStatus.all (art12Views.expected.map f.viewGuided))
    citizenSymbolDutyCompliant :=
      match f.isPrcCitizen with
      | .established =>
        f.enhancesStateConsciousnessAndPatriotism.and
          (FactStatus.all (art12Symbols.expected.map f.upholdsSymbolDignity))
      | .negated | .undetermined => .undetermined }

@[legal_model] def art12Model : LegalModel (Art12Facts → Art12Outcome) :=
  art12Symbols.withExpected evalArt12
    (conclusion := "第1款要求国家完整开展五史教育与五观引导；第2款对中华人民共和国公民课以维护国家象征标志尊严等义务。")

/-- 全称性质：第12条双款全输出三值完整充要刻画（第1款国家宣传教育与第2款公民维护国家象征标志尊严的成立与否定充要条件，及非公民/未决身份保持）。 -/
theorem art12_education_iff (f : Art12Facts) :
    ((art12Model.expected f).stateEducationCompliant = .established ↔
      (∀ h : FiveHistories, f.historyEducated h = .established) ∧
      (∀ v : FiveViews, f.viewGuided v = .established)) ∧
    ((art12Model.expected f).stateEducationCompliant = .negated ↔
      (∃ h : FiveHistories, f.historyEducated h = .negated) ∨
      (∃ v : FiveViews, f.viewGuided v = .negated)) ∧
    ((art12Model.expected f).citizenSymbolDutyCompliant = .established ↔
      f.isPrcCitizen = .established ∧
      f.enhancesStateConsciousnessAndPatriotism = .established ∧
      (∀ s : NationalSymbolKind, f.upholdsSymbolDignity s = .established)) ∧
    ((art12Model.expected f).citizenSymbolDutyCompliant = .negated ↔
      f.isPrcCitizen = .established ∧
      (f.enhancesStateConsciousnessAndPatriotism = .negated ∨
        ∃ s : NationalSymbolKind, f.upholdsSymbolDignity s = .negated)) ∧
    (f.isPrcCitizen ≠ .established → (art12Model.expected f).citizenSymbolDutyCompliant = .undetermined) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · change (FactStatus.all (art12Histories.expected.map f.historyEducated)).and
      (FactStatus.all (art12Views.expected.map f.viewGuided)) = .established ↔ _
    simp only [FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art12Histories, art12Views, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hh, hv⟩
      refine ⟨fun h => hh (f.historyEducated h) (List.mem_map.mpr ⟨h, ?_, rfl⟩),
              fun v => hv (f.viewGuided v) (List.mem_map.mpr ⟨v, ?_, rfl⟩)⟩
      · cases h <;> decide
      · cases v <;> decide
    · rintro ⟨hh, hv⟩
      refine ⟨fun x hx => ?_, fun y hy => ?_⟩
      · rcases List.mem_map.mp hx with ⟨h, _, rfl⟩; exact hh h
      · rcases List.mem_map.mp hy with ⟨v, _, rfl⟩; exact hv v
  · change (FactStatus.all (art12Histories.expected.map f.historyEducated)).and
      (FactStatus.all (art12Views.expected.map f.viewGuided)) = .negated ↔ _
    simp only [factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art12Histories, art12Views, LegalModel.withExpected, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | ⟨y, hy, hyn⟩)
      · rcases List.mem_map.mp hx with ⟨h, _, rfl⟩; exact Or.inl ⟨h, hxn⟩
      · rcases List.mem_map.mp hy with ⟨v, _, rfl⟩; exact Or.inr ⟨v, hyn⟩
    · rintro (⟨h, hh⟩ | ⟨v, hv⟩)
      · refine Or.inl ⟨f.historyEducated h, List.mem_map.mpr ⟨h, ?_, rfl⟩, hh⟩
        cases h <;> decide
      · refine Or.inr ⟨f.viewGuided v, List.mem_map.mpr ⟨v, ?_, rfl⟩, hv⟩
        cases v <;> decide
  · change (match f.isPrcCitizen with
      | .established =>
        f.enhancesStateConsciousnessAndPatriotism.and
          (FactStatus.all (art12Symbols.expected.map f.upholdsSymbolDignity))
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art12Symbols, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨he, hall⟩
        refine ⟨he, fun s => hall (f.upholdsSymbolDignity s) (List.mem_map.mpr ⟨s, ?_, rfl⟩)⟩
        cases s <;> decide
      · rintro ⟨he, hall⟩
        refine ⟨he, fun x hx => ?_⟩
        rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
        exact hall s
  · change (match f.isPrcCitizen with
      | .established =>
        f.enhancesStateConsciousnessAndPatriotism.and
          (FactStatus.all (art12Symbols.expected.map f.upholdsSymbolDignity))
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art12Symbols, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (he | ⟨x, hx, hxn⟩)
        · exact Or.inl he
        · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inr ⟨s, hxn⟩
      · rintro (he | ⟨s, hs⟩)
        · exact Or.inl he
        · refine Or.inr ⟨f.upholdsSymbolDignity s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
          cases s <;> decide
  · intro hne
    change (match f.isPrcCitizen with
      | .established =>
        f.enhancesStateConsciousnessAndPatriotism.and
          (FactStatus.all (art12Symbols.expected.map f.upholdsSymbolDignity))
      | .negated | .undetermined => .undetermined) = .undetermined
    cases hc : f.isPrcCitizen with
    | established => exact absurd hc hne
    | negated => rfl
    | undetermined => rfl

/-! ## 第13条：中华文化传承发展与文化资源保护利用 -/

/-- 第13条第3款明列的六类具名文化资源及开放兜底。 -/
@[legal_model, legal_non_action] inductive CulturalResourceKind where
  | culturalRelics
  | traditionalArchitecture
  | historicCitiesTownsVillages
  | historicDistricts
  | traditionalVillages
  | intangibleCulturalHeritage
  | otherCulturalResource
  deriving DecidableEq, Repr

/-- 第13条第3款各级人民政府对文化资源的三项累计职责环节。 -/
@[legal_model, legal_non_action] inductive CulturalResourceDuty where
  | excavation
  | protection
  | rationalUtilization
  deriving DecidableEq, Repr

@[legal_model] def art13p1p2Source : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  ethnicUnityFamily.literalModel .enacted2026 13 "1"
    "国家发展社会主义先进文化，弘扬革命文化，传承中华优秀传统文化，引导各族群众增进中华文化认同，增强中华文化自信。"
    "第13条第1款与第2款要求统筹发展三类文化、以社会主义先进文化引领各民族优秀传统文化创造性转化和创新性发展。"
    "仅核验三类文化发展及创造性转化创新性发展导向是否齐备。"
    (fun adv rev trad creativeTransform => adv.and (rev.and (trad.and creativeTransform)))
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 13 "2"
        "各民族优秀传统文化都是中华文化的组成部分。国家坚持以社会主义先进文化引领各民族优秀传统文化的创造性转化和创新性发展，支持开展中华优秀传统文化的宣传和推广。")
      "第13条第2款明示各民族优秀传统文化属中华文化组成部分并坚持创造性转化和创新性发展。"])
    (externalFacts := ["是否发展社会主义先进文化、弘扬革命文化、传承中华优秀传统文化并推进创造性转化和创新性发展。"])

@[legal_model] def art13Resources : LegalModel (List CulturalResourceKind) :=
  ethnicUnityFamily.literalModel .enacted2026 13 "3"
    "各级人民政府应当加强对反映中华民族共同体形成和发展的文物古迹、传统建筑、名城名镇名村、历史街区、传统村落以及非物质文化遗产等各类文化资源的发掘、保护和合理利用。"
    "第13条第3款明列文物古迹、传统建筑、名城名镇名村、历史街区、传统村落、非物质文化遗产六类文化资源及“等各类文化资源”兜底。"
    "适用于各级人民政府；文物保护与非遗保护具体许可与罚则另依文物保护法与非物质文化遗产法。"
    [.culturalRelics, .traditionalArchitecture, .historicCitiesTownsVillages,
      .historicDistricts, .traditionalVillages, .intangibleCulturalHeritage,
      .otherCulturalResource]
    (externalFacts := ["相关文化资源是否反映中华民族共同体形成和发展，以及政府是否履行发掘、保护、合理利用职责。"])

@[legal_model] def art13ResourcesMapping : LegalModel.EnumerationMapping art13Resources :=
  art13Resources.mapAtoms
    [("文物古迹", .culturalRelics),
     ("传统建筑", .traditionalArchitecture),
     ("名城名镇名村", .historicCitiesTownsVillages),
     ("历史街区", .historicDistricts),
     ("传统村落", .traditionalVillages),
     ("非物质文化遗产", .intangibleCulturalHeritage),
     ("等各类文化资源", .otherCulturalResource)]

@[legal_model] def art13Duties : LegalModel (List CulturalResourceDuty) :=
  art13Resources.withExpected [.excavation, .protection, .rationalUtilization]
    (conclusion := "各级人民政府对所涉文化资源须统筹履行发掘、保护和合理利用三项职责。")

@[legal_model] def art13DutiesMapping : LegalModel.EnumerationMapping art13Duties :=
  art13Duties.mapAtoms
    [("发掘", .excavation),
     ("保护", .protection),
     ("合理利用", .rationalUtilization)]

/-- 第13条第3款评估输入。 -/
@[legal_model] structure Art13P3Facts where
  isPeoplesGovernment : FactStatus
  reflectsCommunityFormation : FactStatus
  resourceKind : CulturalResourceKind
  dutyPerformed : CulturalResourceDuty → FactStatus

/-- 判定各级人民政府对反映共同体形成发展的文化资源是否完整履行发掘、保护和合理利用三项职责。 -/
@[legal_model] def evalArt13P3 (f : Art13P3Facts) : FactStatus :=
  match f.isPeoplesGovernment.and f.reflectsCommunityFormation with
  | .established => FactStatus.all (art13Duties.expected.map f.dutyPerformed)
  | .negated | .undetermined => .undetermined

@[legal_model] def art13P3Model : LegalModel (Art13P3Facts → FactStatus) :=
  art13Resources.withExpected evalArt13P3
    (conclusion := "主体为各级人民政府且对象反映中华民族共同体形成和发展时，发掘、保护和合理利用三项职责均须履行。")

/-- 全称性质：直接刻画第13条第1—2款 `art13p1p2Source` 的完整三值行为（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art13_p1p2_culture_iff (adv rev trad ct : FactStatus) :
    (art13p1p2Source.expected adv rev trad ct = .established ↔
      adv = .established ∧ rev = .established ∧ trad = .established ∧ ct = .established) ∧
    (art13p1p2Source.expected adv rev trad ct = .negated ↔
      adv = .negated ∨ rev = .negated ∨ trad = .negated ∨ ct = .negated) := by
  change (adv.and (rev.and (trad.and ct)) = .established ↔ _) ∧
    (adv.and (rev.and (trad.and ct)) = .negated ↔ _)
  simp [FactStatus.and_eq_established_iff, factAnd_eq_negated_iff]

/-- 全称性质：第13条第3款政府文化资源职责三值完整刻画（成立与否定充要条件，主体/对象非成立时保持未决）。 -/
theorem art13_p3_duties_iff (f : Art13P3Facts) :
    (art13P3Model.expected f = .established ↔
      f.isPeoplesGovernment = .established ∧
      f.reflectsCommunityFormation = .established ∧
      f.dutyPerformed .excavation = .established ∧
      f.dutyPerformed .protection = .established ∧
      f.dutyPerformed .rationalUtilization = .established) ∧
    (art13P3Model.expected f = .negated ↔
      f.isPeoplesGovernment = .established ∧
      f.reflectsCommunityFormation = .established ∧
      (f.dutyPerformed .excavation = .negated ∨
        f.dutyPerformed .protection = .negated ∨
        f.dutyPerformed .rationalUtilization = .negated)) := by
  constructor
  · change (match f.isPeoplesGovernment.and f.reflectsCommunityFormation with
      | .established => FactStatus.all (art13Duties.expected.map f.dutyPerformed)
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases hg : f.isPeoplesGovernment with
    | negated => simp [FactStatus.and]
    | undetermined => cases f.reflectsCommunityFormation <;> simp [FactStatus.and]
    | established =>
      cases hr : f.reflectsCommunityFormation with
      | negated => simp [FactStatus.and]
      | undetermined => simp [FactStatus.and]
      | established =>
        change FactStatus.all [f.dutyPerformed .excavation, f.dutyPerformed .protection,
          f.dutyPerformed .rationalUtilization] = .established ↔ _
        simp [FactStatus.all, FactStatus.and_eq_established_iff]
  · change (match f.isPeoplesGovernment.and f.reflectsCommunityFormation with
      | .established => FactStatus.all (art13Duties.expected.map f.dutyPerformed)
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases hg : f.isPeoplesGovernment with
    | negated => simp [FactStatus.and]
    | undetermined => cases f.reflectsCommunityFormation <;> simp [FactStatus.and]
    | established =>
      cases hr : f.reflectsCommunityFormation with
      | negated => simp [FactStatus.and]
      | undetermined => simp [FactStatus.and]
      | established =>
        change FactStatus.all [f.dutyPerformed .excavation, f.dutyPerformed .protection,
          f.dutyPerformed .rationalUtilization] = .negated ↔ _
        simp [FactStatus.all, factAnd_eq_negated_iff]

/-! ## 第14条：中华文化符号与形象、公民不得侮辱贬损亵渎 -/

/-- 第14条第2款明列的五类中华文化符号与形象展示场景。 -/
@[legal_model, legal_non_action] inductive Art14DisplayVenue where
  | publicFacilities
  | planningAndArchitecture
  | scenicAreaExhibitions
  | placeNaming
  | publicActivities
  deriving DecidableEq, Repr

/-- 第14条第3款明列禁止的三类侵害中华民族形象与历史行为。 -/
@[legal_model, legal_non_action] inductive Art14ProhibitedAct where
  | insult
  | disparage
  | desecrate
  deriving DecidableEq, Repr

@[legal_model] def art14Venues : LegalModel (List Art14DisplayVenue) :=
  ethnicUnityFamily.literalModel .enacted2026 14 "2"
    "各级人民政府应当鼓励和支持在公共设施、规划及建筑设计、景区展陈、地名命名和公众活动等方面，表现和展示中华文化符号和中华民族形象。"
    "第14条第2款要求各级人民政府在公共设施、规划及建筑设计、景区展陈、地名命名、公众活动五类方面鼓励和支持展示中华文化符号和中华民族形象。"
    "联动第14条第1款中华文明标识体系构建；仅核验政府鼓励支持义务覆盖范围。"
    [.publicFacilities, .planningAndArchitecture, .scenicAreaExhibitions,
      .placeNaming, .publicActivities]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 14 "1"
        "国家树立和突出各民族共有共享的中华文化符号和中华民族形象，依托中华民族的文化和自然遗产等资源，推动中华文明标识体系的构建。")
      "第14条第1款确立树立突出中华文化符号、中华民族形象与中华文明标识体系。"])
    (externalFacts := ["各级人民政府是否在五类方面采取鼓励支持举措。"])

@[legal_model] def art14VenuesMapping : LegalModel.EnumerationMapping art14Venues :=
  art14Venues.mapAtoms
    [("公共设施", .publicFacilities),
     ("规划及建筑设计", .planningAndArchitecture),
     ("景区展陈", .scenicAreaExhibitions),
     ("地名命名", .placeNaming),
     ("公众活动", .publicActivities)]

@[legal_model] def art14Prohibited : LegalModel (List Art14ProhibitedAct) :=
  ethnicUnityFamily.literalModel .enacted2026 14 "3"
    "中华人民共和国公民应当维护中华民族的形象，尊重中华民族形成和发展的历史，不得进行侮辱、贬损和亵渎。"
    "第14条第3款规定中华人民共和国公民应当维护中华民族形象、尊重中华民族形成发展历史，禁止实施侮辱、贬损、亵渎任一行为。"
    "侮辱、贬损、亵渎三者为析取禁令（原文“不得进行侮辱、贬损和亵渎”意在全部禁止，实施任一即违规）；具体法律责任衔接第58条。"
    [.insult, .disparage, .desecrate]
    (externalFacts := ["行为人是否具有中国国籍，是否实施侮辱、贬损或亵渎中华民族形象及历史的行为。"])

@[legal_model] def art14ProhibitedMapping : LegalModel.EnumerationMapping art14Prohibited :=
  art14Prohibited.mapAtoms
    [("侮辱", .insult),
     ("贬损", .disparage),
     ("亵渎", .desecrate)]

/-- 第14条第3款评估输入。 -/
@[legal_model] structure Art14P3Facts where
  isPrcCitizen : FactStatus
  upholdsImageAndHistory : FactStatus
  committedProhibitedAct : Art14ProhibitedAct → FactStatus

/-- 第14条第3款评估结果。 -/
@[legal_model] structure Art14P3Outcome where
  dutyCompliant : FactStatus
  prohibitionViolated : FactStatus
  deriving DecidableEq, Repr

/-- 判定第14条第3款公民维护中华民族形象与历史义务及禁止条款违反状态。 -/
@[legal_model] def evalArt14P3 (f : Art14P3Facts) : Art14P3Outcome :=
  let violated := factAny (art14Prohibited.expected.map f.committedProhibitedAct)
  match f.isPrcCitizen with
  | .established =>
    { dutyCompliant := f.upholdsImageAndHistory.and violated.not
      prohibitionViolated := violated }
  | .negated | .undetermined =>
    { dutyCompliant := .undetermined
      prohibitionViolated := .undetermined }

@[legal_model] def art14P3Model : LegalModel (Art14P3Facts → Art14P3Outcome) :=
  art14Prohibited.withExpected evalArt14P3
    (conclusion := "公民实施侮辱、贬损、亵渎任一行为即触发第14条第3款禁止条款违反并否定合规。")

/-- 全称性质：第14条第3款全输出三值完整充要刻画（禁令违反与合规状态的成立、否定充要条件，及公民身份非成立时两项均保持未决）。 -/
theorem art14_p3_violation_iff (f : Art14P3Facts) :
    ((art14P3Model.expected f).prohibitionViolated = .established ↔
      f.isPrcCitizen = .established ∧
      (f.committedProhibitedAct .insult = .established ∨
        f.committedProhibitedAct .disparage = .established ∨
        f.committedProhibitedAct .desecrate = .established)) ∧
    ((art14P3Model.expected f).prohibitionViolated = .negated ↔
      f.isPrcCitizen = .established ∧
      f.committedProhibitedAct .insult = .negated ∧
      f.committedProhibitedAct .disparage = .negated ∧
      f.committedProhibitedAct .desecrate = .negated) ∧
    ((art14P3Model.expected f).dutyCompliant = .established ↔
      f.isPrcCitizen = .established ∧
      f.upholdsImageAndHistory = .established ∧
      f.committedProhibitedAct .insult = .negated ∧
      f.committedProhibitedAct .disparage = .negated ∧
      f.committedProhibitedAct .desecrate = .negated) ∧
    ((art14P3Model.expected f).dutyCompliant = .negated ↔
      f.isPrcCitizen = .established ∧
      (f.upholdsImageAndHistory = .negated ∨
        f.committedProhibitedAct .insult = .established ∨
        f.committedProhibitedAct .disparage = .established ∨
        f.committedProhibitedAct .desecrate = .established)) ∧
    (f.isPrcCitizen ≠ .established → art14P3Model.expected f = ⟨.undetermined, .undetermined⟩) := by
  have hnotEst : ∀ s : FactStatus, s.not = .established ↔ s = .negated := by
    intro s; cases s <;> decide
  have hnotNeg : ∀ s : FactStatus, s.not = .negated ↔ s = .established := by
    intro s; cases s <;> decide
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · change (evalArt14P3 f).prohibitionViolated = .established ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp [evalArt14P3, hcit]
    | undetermined => simp [evalArt14P3, hcit]
    | established =>
      simp only [evalArt14P3, hcit, true_and]
      change factAny [f.committedProhibitedAct .insult, f.committedProhibitedAct .disparage,
        f.committedProhibitedAct .desecrate] = .established ↔ _
      rw [factAny_eq_established_iff]
      simp [eq_comm]
  · change (evalArt14P3 f).prohibitionViolated = .negated ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp [evalArt14P3, hcit]
    | undetermined => simp [evalArt14P3, hcit]
    | established =>
      simp only [evalArt14P3, hcit, true_and]
      change factAny [f.committedProhibitedAct .insult, f.committedProhibitedAct .disparage,
        f.committedProhibitedAct .desecrate] = .negated ↔ _
      rw [factAny_eq_negated_iff]
      simp
  · change (evalArt14P3 f).dutyCompliant = .established ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp [evalArt14P3, hcit]
    | undetermined => simp [evalArt14P3, hcit]
    | established =>
      simp only [evalArt14P3, hcit, true_and]
      change f.upholdsImageAndHistory.and
        (factAny [f.committedProhibitedAct .insult, f.committedProhibitedAct .disparage,
          f.committedProhibitedAct .desecrate]).not = .established ↔ _
      rw [FactStatus.and_eq_established_iff, hnotEst, factAny_eq_negated_iff]
      simp
  · change (evalArt14P3 f).dutyCompliant = .negated ↔ _
    cases hcit : f.isPrcCitizen with
    | negated => simp [evalArt14P3, hcit]
    | undetermined => simp [evalArt14P3, hcit]
    | established =>
      simp only [evalArt14P3, hcit, true_and]
      change f.upholdsImageAndHistory.and
        (factAny [f.committedProhibitedAct .insult, f.committedProhibitedAct .disparage,
          f.committedProhibitedAct .desecrate]).not = .negated ↔ _
      rw [factAnd_eq_negated_iff, hnotNeg, factAny_eq_established_iff]
      simp [eq_comm]
  · intro hne
    change evalArt14P3 f = ⟨.undetermined, .undetermined⟩
    cases hcit : f.isPrcCitizen with
    | established => exact absurd hcit hne
    | negated => simp [evalArt14P3, hcit]
    | undetermined => simp [evalArt14P3, hcit]

/-! ## 第15条：国家通用语言文字与少数民族语言文字双轨规则（全五款） -/

/-- 第15条第4款明列的公共场合双语突出义务四类组织主体。 -/
@[legal_model, legal_non_action] inductive Art15PublicOrgKind where
  | stateOrgan
  | socialGroup
  | enterpriseOrInstitution
  | otherSocialOrg
  deriving DecidableEq, Repr

/-- 第15条第5款明列的少数民族古籍四项工作环节。 -/
@[legal_model, legal_non_action] inductive MinorityAncientBookDuty where
  | protection
  | collation
  | research
  | utilization
  deriving DecidableEq, Repr

@[legal_model] def art15p1Model : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ethnicUnityFamily.literalModel .enacted2026 15 "1"
    "国家全面推广普及国家通用语言文字。任何组织和个人不得妨碍公民学习和使用国家通用语言文字。"
    "任何组织和个人妨碍公民学习或者使用国家通用语言文字的，均构成违反第15条第1款禁止性规定。"
    "主体为“任何组织和个人”，妨碍学习或妨碍使用任一成立即构成违法。"
    (fun obstructLearning obstructUsing => obstructLearning.or obstructUsing)
    (externalFacts := ["是否存在妨碍公民学习国家通用语言文字或妨碍使用国家通用语言文字的行为。"])

@[legal_model] def art15p2Model : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ethnicUnityFamily.literalModel .enacted2026 15 "2"
    "学校及其他教育机构以国家通用语言文字为基本的教育教学用语用字。国家推动学前儿童学会普通话、完成义务教育的青少年能够基本掌握国家通用语言文字。"
    "学校及其他教育机构须以国家通用语言文字为基本的教育教学用语用字。"
    "仅针对学校及其他教育机构；非教育机构不适用本款基本教育教学用语用字义务。"
    (fun isEducationalInstitution usesCommonLanguageAsBasic =>
      match isEducationalInstitution with
      | .established => usesCommonLanguageAsBasic
      | .negated | .undetermined => .undetermined)
    (externalFacts := ["主体是否为学校及其他教育机构，是否以国家通用语言文字为基本教育教学用语用字。"])

/-- 第15条第3款国家机关公文用语用字与双语发布输入。 -/
@[legal_model] structure Art15P3Facts where
  isStateOrgan : FactStatus
  usesCommonLanguageOfficial : FactStatus
  lawRequiresMinorityDoc : FactStatus
  providesCommonVersion : FactStatus
  providesMinorityVersion : FactStatus

/-- 判定国家机关是否符合第15条第3款：一般公务以国家通用语言文字为用语用字；
依法需要使用少数民族语言文字发布文书的，须同时提供国家通用语言文字版本与少数民族语言文字版本。 -/
@[legal_model] def evalArt15P3 (f : Art15P3Facts) : FactStatus :=
  match f.isStateOrgan with
  | .negated | .undetermined => .undetermined
  | .established =>
    let bilingualCompliance :=
      match f.lawRequiresMinorityDoc with
      | .established => f.providesCommonVersion.and f.providesMinorityVersion
      | .negated => .established
      | .undetermined => .undetermined
    f.usesCommonLanguageOfficial.and bilingualCompliance

@[legal_model] def art15p3Model : LegalModel (Art15P3Facts → FactStatus) :=
  ethnicUnityFamily.literalModel .enacted2026 15 "3"
    "国家机关以国家通用语言文字为公务用语用字。依照有关法律规定需要使用少数民族语言文字发布文书的，应当同时提供国家通用语言文字版本和少数民族语言文字版本。"
    "国家机关依法需要使用少数民族语言文字发布文书时，负有同时提供国家通用语言文字版本和少数民族语言文字版本的双版本强制义务，缺任一版本即违规。"
    "“依照有关法律规定需要使用少数民族语言文字发布文书”为双语强制义务的法定触发前提；未查明是否依法需要时保留未决。"
    evalArt15P3
    (externalFacts := ["主体是否为国家机关、有关法律是否规定需要使用少数民族语言文字发布该文书、两种版本是否同时提供。"])

@[legal_model] def art15PublicOrgs : LegalModel (List Art15PublicOrgKind) :=
  ethnicUnityFamily.literalModel .enacted2026 15 "4"
    "国家机关、社会团体、企业事业组织和其他社会组织，在公共场合需要同时使用国家通用语言文字和少数民族语言文字的，应当在位置、顺序等方面突出国家通用语言文字。"
    "第15条第4款明列国家机关、社会团体、企业事业组织和其他社会组织四类主体，在公共场合需要同时使用两类语言文字时须突出国家通用语言文字。"
    "仅在“公共场合”且“需要同时使用两种语言文字”时触发突出义务；自然人私人非公共场合不落入本款范围。"
    [.stateOrgan, .socialGroup, .enterpriseOrInstitution, .otherSocialOrg]
    (externalFacts := ["主体类别、是否处于公共场合、是否需要同时使用两种语言文字、位置顺序是否突出国家通用语言文字。"])

@[legal_model] def art15PublicOrgsMapping : LegalModel.EnumerationMapping art15PublicOrgs :=
  art15PublicOrgs.mapAtoms
    [("国家机关", .stateOrgan),
     ("社会团体", .socialGroup),
     ("企业事业组织", .enterpriseOrInstitution),
     ("其他社会组织", .otherSocialOrg)]

/-- 复用宪法已登记的社会团体法定组织类别标识。 -/
@[legal_model, legal_organization_use] def art15PublicOrgRefs :
    OrganizationReferences art15PublicOrgsMapping :=
  art15PublicOrgsMapping.orgRefs fun
    | .socialGroup => some (.organizationType CnLaw.Semantics.Constitution.IndependentPowers.socialGroupType)
    | _ => none

/-- 第15条第4款评估输入。 -/
@[legal_model] structure Art15P4Facts where
  isListedOrganization : FactStatus
  orgKind : Art15PublicOrgKind
  inPublicPlace : FactStatus
  concurrentBilingualNeeded : FactStatus
  highlightsCommonInPositionAndOrder : FactStatus

/-- 判定第15条第4款公共场合双语突出义务是否触发及履行。 -/
@[legal_model] def evalArt15P4 (f : Art15P4Facts) : FactStatus :=
  match f.isListedOrganization.and (f.inPublicPlace.and f.concurrentBilingualNeeded) with
  | .established => f.highlightsCommonInPositionAndOrder
  | .negated | .undetermined => .undetermined

@[legal_model] def art15p4Model : LegalModel (Art15P4Facts → FactStatus) :=
  art15PublicOrgs.withExpected evalArt15P4
    (conclusion := "四类组织在公共场合需要同时使用国家通用语言文字和少数民族语言文字时，应当在位置、顺序等方面突出国家通用语言文字。")

@[legal_model] def art15AncientBooks : LegalModel (List MinorityAncientBookDuty) :=
  ethnicUnityFamily.literalModel .enacted2026 15 "5"
    "国家尊重和保障少数民族语言文字的学习和使用，推动少数民族语言文字的规范化、标准化和信息化建设，支持少数民族古籍的保护、整理、研究和利用。"
    "第15条第5款确立国家尊重和保障少数民族语言文字学习使用，并支持少数民族古籍保护、整理、研究和利用四项工作。"
    "与第1—4款共同构成推广国家通用语言文字与尊重保障少数民族语言文字的双轨制度。"
    [.protection, .collation, .research, .utilization]
    (externalFacts := ["是否尊重保障少数民族语言文字学习使用及支持古籍保护整理研究利用。"])

@[legal_model] def art15AncientBooksMapping : LegalModel.EnumerationMapping art15AncientBooks :=
  art15AncientBooks.mapAtoms
    [("保护", .protection),
     ("整理", .collation),
     ("研究", .research),
     ("利用", .utilization)]

/-- 第15条第5款少数民族语言文字保障与古籍工作评估输入。 -/
@[legal_model] structure Art15P5Facts where
  respectsAndSafeguardsMinorityLanguage : FactStatus
  promotesStandardizationAndInformatization : FactStatus
  ancientBookWorkSupported : MinorityAncientBookDuty → FactStatus

/-- 判定国家是否履行第15条第5款尊重保障少数民族语言文字学习使用、推动规范化标准化信息化建设及支持古籍四项工作。 -/
@[legal_model] def evalArt15P5 (f : Art15P5Facts) : FactStatus :=
  f.respectsAndSafeguardsMinorityLanguage.and
    (f.promotesStandardizationAndInformatization.and
      (FactStatus.all (art15AncientBooks.expected.map f.ancientBookWorkSupported)))

@[legal_model] def art15p5Model : LegalModel (Art15P5Facts → FactStatus) :=
  art15AncientBooks.withExpected evalArt15P5
    (conclusion := "第15条第5款要求国家同时尊重保障少数民族语言文字学习使用、推动规范化标准化信息化建设，并支持少数民族古籍保护、整理、研究和利用四项工作。")

/-- 全称性质：第15条第1款禁止妨碍学习和使用国家通用语言文字的三值完整刻画。 -/
theorem art15_p1_obstruct_iff (obstructLearning obstructUsing : FactStatus) :
    (art15p1Model.expected obstructLearning obstructUsing = .established ↔
      obstructLearning = .established ∨ obstructUsing = .established) ∧
    (art15p1Model.expected obstructLearning obstructUsing = .negated ↔
      obstructLearning = .negated ∧ obstructUsing = .negated) := by
  cases obstructLearning <;> cases obstructUsing <;> decide

/-- 全称性质：第15条第2款学校及其他教育机构基本教学用语用字的三值完整刻画。 -/
theorem art15_p2_school_language_iff (isEdu usesCommon : FactStatus) :
    (art15p2Model.expected isEdu usesCommon = .established ↔
      isEdu = .established ∧ usesCommon = .established) ∧
    (art15p2Model.expected isEdu usesCommon = .negated ↔
      isEdu = .established ∧ usesCommon = .negated) ∧
    (isEdu ≠ .established → art15p2Model.expected isEdu usesCommon = .undetermined) := by
  cases isEdu <;> cases usesCommon <;> decide

/-- 全称性质：第15条第3款双语公文义务的全分支三值刻画（涵盖需双语、无须双语、未查明与否定充要条件）。 -/
theorem art15_p3_bilingual_document_iff (f : Art15P3Facts) :
    (art15p3Model.expected f = .established ↔
      f.isStateOrgan = .established ∧
      f.usesCommonLanguageOfficial = .established ∧
      (f.lawRequiresMinorityDoc = .negated ∨
        (f.lawRequiresMinorityDoc = .established ∧
          f.providesCommonVersion = .established ∧
          f.providesMinorityVersion = .established))) ∧
    (art15p3Model.expected f = .negated ↔
      f.isStateOrgan = .established ∧
      (f.usesCommonLanguageOfficial = .negated ∨
        (f.lawRequiresMinorityDoc = .established ∧
          (f.providesCommonVersion = .negated ∨ f.providesMinorityVersion = .negated)))) ∧
    (f.isStateOrgan ≠ .established → art15p3Model.expected f = .undetermined) := by
  refine ⟨?_, ?_, ?_⟩
  · change evalArt15P3 f = .established ↔ _
    cases ho : f.isStateOrgan with
    | negated => simp [evalArt15P3, ho]
    | undetermined => simp [evalArt15P3, ho]
    | established =>
      cases hr : f.lawRequiresMinorityDoc <;>
        simp [evalArt15P3, ho, hr, FactStatus.and_eq_established_iff]
  · change evalArt15P3 f = .negated ↔ _
    cases ho : f.isStateOrgan with
    | negated => simp [evalArt15P3, ho]
    | undetermined => simp [evalArt15P3, ho]
    | established =>
      cases hr : f.lawRequiresMinorityDoc <;>
        simp [evalArt15P3, ho, hr, factAnd_eq_negated_iff]
  · intro hne
    change evalArt15P3 f = .undetermined
    cases ho : f.isStateOrgan with
    | established => exact absurd ho hne
    | negated => simp [evalArt15P3, ho]
    | undetermined => simp [evalArt15P3, ho]

/-- 全称性质：第15条第4款四类组织公共场合同时使用两类语言文字突出国家通用语言文字的三值完整刻画。 -/
theorem art15_p4_public_bilingual_iff (f : Art15P4Facts) :
    (art15p4Model.expected f = .established ↔
      f.isListedOrganization = .established ∧
      f.inPublicPlace = .established ∧
      f.concurrentBilingualNeeded = .established ∧
      f.highlightsCommonInPositionAndOrder = .established) ∧
    (art15p4Model.expected f = .negated ↔
      f.isListedOrganization = .established ∧
      f.inPublicPlace = .established ∧
      f.concurrentBilingualNeeded = .established ∧
      f.highlightsCommonInPositionAndOrder = .negated) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases c <;> cases d <;> cases e <;>
      simp [art15p4Model, evalArt15P4, art15PublicOrgs, LegalModel.withExpected, FactStatus.and]

/-- 边界定理：国家机关依法使用少数民族语言文字发布文书却未同步提供国家通用语言文字版本时，即使日常公务用语合规亦判定否定。 -/
theorem art15_p3_missing_common_version_negates (minVer : FactStatus) :
    art15p3Model.expected ⟨.established, .established, .established, .negated, minVer⟩ = .negated := by
  cases minVer <;> decide

/-- 全称性质：第15条第5款少数民族语言文字保障与古籍四项工作三值完整充要刻画。 -/
theorem art15_p5_minority_language_iff (f : Art15P5Facts) :
    (art15p5Model.expected f = .established ↔
      f.respectsAndSafeguardsMinorityLanguage = .established ∧
      f.promotesStandardizationAndInformatization = .established ∧
      (∀ d : MinorityAncientBookDuty, f.ancientBookWorkSupported d = .established)) ∧
    (art15p5Model.expected f = .negated ↔
      f.respectsAndSafeguardsMinorityLanguage = .negated ∨
      f.promotesStandardizationAndInformatization = .negated ∨
      (∃ d : MinorityAncientBookDuty, f.ancientBookWorkSupported d = .negated)) := by
  constructor
  · change evalArt15P5 f = .established ↔ _
    simp only [evalArt15P5, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art15AncientBooks, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hr, hp, hall⟩
      refine ⟨hr, hp, fun d => hall (f.ancientBookWorkSupported d) (List.mem_map.mpr ⟨d, ?_, rfl⟩)⟩
      cases d <;> decide
    · rintro ⟨hr, hp, hall⟩
      refine ⟨hr, hp, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨d, _, rfl⟩
      exact hall d
  · change evalArt15P5 f = .negated ↔ _
    simp only [evalArt15P5, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art15AncientBooks, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hr | hp | ⟨x, hx, hxn⟩)
      · exact Or.inl hr
      · exact Or.inr (Or.inl hp)
      · rcases List.mem_map.mp hx with ⟨d, _, rfl⟩
        exact Or.inr (Or.inr ⟨d, hxn⟩)
    · rintro (hr | hp | ⟨d, hd⟩)
      · exact Or.inl hr
      · exact Or.inr (Or.inl hp)
      · refine Or.inr (Or.inr ⟨f.ancientBookWorkSupported d, List.mem_map.mpr ⟨d, ?_, rfl⟩, hd⟩)
        cases d <;> decide

/-! ## 第16条：学校教育全过程融合与国家统编教材 -/

/-- 第16条第1款明列的四类教育体系环节。 -/
@[legal_model, legal_non_action] inductive Art16EducationChannel where
  | classroomTeaching
  | socialPractice
  | thematicEducation
  | onlineEducation
  deriving DecidableEq, Repr

@[legal_model] def art16Channels : LegalModel (List Art16EducationChannel) :=
  ethnicUnityFamily.literalModel .enacted2026 16 "1"
    "各级各类学校及其他教育机构应当将铸牢中华民族共同体意识的要求贯穿教育全过程，融入课堂教学、社会实践、主题教育和网络教育相结合的教育体系。"
    "各级各类学校及其他教育机构须将铸牢中华民族共同体意识融入课堂教学、社会实践、主题教育和网络教育四类结合的教育体系。"
    "并联动第16条第2—3款国家统编教材使用审核与系列读本编写职责。"
    [.classroomTeaching, .socialPractice, .thematicEducation, .onlineEducation]
    (supporting := [
      .related (ethnicUnityFamily.source .enacted2026 16 "2"
        "各级各类学校及其他教育机构应当按照国家有关规定使用国家统编教材。教育行政部门应当在教材的编写、审核中落实铸牢中华民族共同体意识的要求。")
        "第16条第2款规定学校使用国家统编教材及教育行政部门教材编写审核职责。",
      .related (ethnicUnityFamily.source .enacted2026 16 "3"
        "国务院教育行政、民族工作等部门组织编写有关中华民族共同体的系列教材或者读本。")
        "第16条第3款规定国务院教育行政、民族工作等部门组织编写系列教材或读本。"])
    (externalFacts := ["是否属于学校及其他教育机构、四类教育环节融入情况及国家统编教材使用情况。"])

@[legal_model] def art16ChannelsMapping : LegalModel.EnumerationMapping art16Channels :=
  art16Channels.mapAtoms
    [("课堂教学", .classroomTeaching),
     ("社会实践", .socialPractice),
     ("主题教育", .thematicEducation),
     ("网络教育", .onlineEducation)]

/-- 第16条学校教育与教材合规评估输入。 -/
@[legal_model] structure Art16Facts where
  isEducationalInstitution : FactStatus
  channelIntegrated : Art16EducationChannel → FactStatus
  usesUnifiedTextbooksPerRules : FactStatus

/-- 判定学校及其他教育机构是否全面履行第16条第1款四类教育融合及第2款国家统编教材使用义务。 -/
@[legal_model] def evalArt16School (f : Art16Facts) : FactStatus :=
  match f.isEducationalInstitution with
  | .established =>
    (FactStatus.all (art16Channels.expected.map f.channelIntegrated)).and
      f.usesUnifiedTextbooksPerRules
  | .negated | .undetermined => .undetermined

@[legal_model] def art16Model : LegalModel (Art16Facts → FactStatus) :=
  art16Channels.withExpected evalArt16School
    (conclusion := "学校及其他教育机构须同时将要求融入全部四类教育体系环节并按规定使用国家统编教材。")

/-- 全称性质：学校及其他教育机构履行第16条教育融入与统编教材义务的三值完整刻画。 -/
theorem art16_school_compliance_iff (f : Art16Facts) :
    (art16Model.expected f = .established ↔
      f.isEducationalInstitution = .established ∧
      (∀ c : Art16EducationChannel, f.channelIntegrated c = .established) ∧
      f.usesUnifiedTextbooksPerRules = .established) ∧
    (art16Model.expected f = .negated ↔
      f.isEducationalInstitution = .established ∧
      ((∃ c : Art16EducationChannel, f.channelIntegrated c = .negated) ∨
        f.usesUnifiedTextbooksPerRules = .negated)) := by
  constructor
  · change evalArt16School f = .established ↔ _
    cases hinst : f.isEducationalInstitution with
    | negated => simp [evalArt16School, hinst]
    | undetermined => simp [evalArt16School, hinst]
    | established =>
      simp only [evalArt16School, hinst, true_and, FactStatus.and_eq_established_iff,
        FactStatus.all_eq_established_iff, art16Channels, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hall, hu⟩
        refine ⟨fun c => hall (f.channelIntegrated c) (List.mem_map.mpr ⟨c, ?_, rfl⟩), hu⟩
        cases c <;> decide
      · rintro ⟨hall, hu⟩
        refine ⟨fun x hx => ?_, hu⟩
        rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
        exact hall c
  · change evalArt16School f = .negated ↔ _
    cases hinst : f.isEducationalInstitution with
    | negated => simp [evalArt16School, hinst]
    | undetermined => simp [evalArt16School, hinst]
    | established =>
      simp only [evalArt16School, hinst, true_and, factAnd_eq_negated_iff,
        factAll_eq_negated_iff, art16Channels, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (⟨x, hx, hxn⟩ | hu)
        · rcases List.mem_map.mp hx with ⟨c, _, rfl⟩
          exact Or.inl ⟨c, hxn⟩
        · exact Or.inr hu
      · rintro (⟨c, hc⟩ | hu)
        · refine Or.inl ⟨f.channelIntegrated c, List.mem_map.mpr ⟨c, ?_, rfl⟩, hc⟩
          cases c <;> decide
        · exact Or.inr hu

/-! ## 第17条：三大体系研究、人才培养与学术交流 -/

/-- 第17条第1款明列的三大自主体系。 -/
@[legal_model, legal_non_action] inductive Art17AcademicSystem where
  | historicalMaterialsSystem
  | discourseSystem
  | theoreticalSystem
  deriving DecidableEq, Repr

@[legal_model] def art17Systems : LegalModel (List Art17AcademicSystem) :=
  ethnicUnityFamily.literalModel .enacted2026 17 "1"
    "国家推动中国自主的中华民族共同体史料体系、话语体系、理论体系建设，支持高等学校、科研机构等单位加强对中华民族共同体重大基础性问题的研究，阐释中华民族和中华文明多元一体格局的历史与内涵，揭示中华民族形成和发展的道理、学理、哲理。"
    "第17条第1款明列史料体系、话语体系、理论体系三大自主体系建设，并联动第2款人才培养学科机构建设与第3款中外学术交流合作。"
    "仅刻画第17条三款研究、人才与交流支持结构的完备性。"
    [.historicalMaterialsSystem, .discourseSystem, .theoreticalSystem]
    (supporting := [
      .related (ethnicUnityFamily.source .enacted2026 17 "2"
        "国家支持中华民族共同体理论研究人才的培养，优化学科专业设置和布局，推进学科体系建设，加强中华民族共同体研究机构建设。")
        "第17条第2款规定人才培养、学科体系与研究机构建设。",
      .related (ethnicUnityFamily.source .enacted2026 17 "3"
        "国家支持中华民族共同体学术交流平台建设，推动中外学术界、民间团体和智库开展交流合作。")
        "第17条第3款规定学术交流平台与中外交流合作。"])
    (externalFacts := ["是否推进三大体系建设、人才培养与学科机构建设及学术交流平台建设。"])

@[legal_model] def art17SystemsMapping : LegalModel.EnumerationMapping art17Systems :=
  art17Systems.mapAtoms
    [("史料体系", .historicalMaterialsSystem),
     ("话语体系", .discourseSystem),
     ("理论体系", .theoreticalSystem)]

/-- 第17条评估输入。 -/
@[legal_model] structure Art17Facts where
  systemBuilt : Art17AcademicSystem → FactStatus
  talentAndDisciplineSupported : FactStatus
  academicExchangeSupported : FactStatus

/-- 判定第17条三大体系建设与人才交流支持是否齐备。 -/
@[legal_model] def evalArt17 (f : Art17Facts) : FactStatus :=
  (FactStatus.all (art17Systems.expected.map f.systemBuilt)).and
    (f.talentAndDisciplineSupported.and f.academicExchangeSupported)

@[legal_model] def art17Model : LegalModel (Art17Facts → FactStatus) :=
  art17Systems.withExpected evalArt17
    (conclusion := "三大自主体系、人才培养与学科机构建设、学术交流平台建设均须落实。")

/-- 全称性质：第17条学术研究与人才交流支持三值完整刻画。 -/
theorem art17_research_iff (f : Art17Facts) :
    (art17Model.expected f = .established ↔
      (∀ s : Art17AcademicSystem, f.systemBuilt s = .established) ∧
      f.talentAndDisciplineSupported = .established ∧
      f.academicExchangeSupported = .established) ∧
    (art17Model.expected f = .negated ↔
      (∃ s : Art17AcademicSystem, f.systemBuilt s = .negated) ∨
      f.talentAndDisciplineSupported = .negated ∨
      f.academicExchangeSupported = .negated) := by
  constructor
  · change evalArt17 f = .established ↔ _
    simp only [evalArt17, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art17Systems, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hall, ht, ha⟩
      refine ⟨fun s => hall (f.systemBuilt s) (List.mem_map.mpr ⟨s, ?_, rfl⟩), ht, ha⟩
      cases s <;> decide
    · rintro ⟨hall, ht, ha⟩
      refine ⟨fun x hx => ?_, ht, ha⟩
      rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
      exact hall s
  · change evalArt17 f = .negated ↔ _
    simp only [evalArt17, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art17Systems, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | ht | ha)
      · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
        exact Or.inl ⟨s, hxn⟩
      · exact Or.inr (Or.inl ht)
      · exact Or.inr (Or.inr ha)
    · rintro (⟨s, hs⟩ | ht | ha)
      · refine Or.inl ⟨f.systemBuilt s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
        cases s <;> decide
      · exact Or.inr (Or.inl ht)
      · exact Or.inr (Or.inr ha)

/-! ## 第18条：三大教育体系纳入与政府教育资源利用 -/

/-- 第18条第1款明列的三大教育体系。 -/
@[legal_model, legal_non_action] inductive Art18EducationSystem where
  | nationalEducation
  | cadreEducation
  | socialEducation
  deriving DecidableEq, Repr

/-- 第18条第2款明列各级人民政府应当充分利用的三类教育资源。 -/
@[legal_model, legal_non_action] inductive Art18EduResource where
  | fineTraditionalChineseCulture
  | redRevolutionaryResources
  | socialistConstructionAchievements
  deriving DecidableEq, Repr

@[legal_model] def art18Systems : LegalModel (List Art18EducationSystem) :=
  ethnicUnityFamily.literalModel .enacted2026 18 "1"
    "国家将铸牢中华民族共同体意识教育纳入国民教育、干部教育、社会教育体系。"
    "第18条第1款要求将铸牢中华民族共同体意识教育全面纳入国民教育、干部教育、社会教育三大体系。"
    "仅刻画第18条第1款三大体系的累计纳入要求。"
    [.nationalEducation, .cadreEducation, .socialEducation]
    (externalFacts := ["是否已纳入国民教育、干部教育、社会教育三大体系。"])

@[legal_model] def art18SystemsMapping : LegalModel.EnumerationMapping art18Systems :=
  art18Systems.mapAtoms
    [("国民教育", .nationalEducation),
     ("干部教育", .cadreEducation),
     ("社会教育", .socialEducation)]

@[legal_model] def art18Resources : LegalModel (List Art18EduResource) :=
  ethnicUnityFamily.literalModel .enacted2026 18 "2"
    "各级人民政府应当充分利用中华优秀传统文化资源、红色资源和体现中国特色社会主义建设成就的各类资源，因地制宜采取多种形式，广泛开展铸牢中华民族共同体意识教育。"
    "第18条第2款要求各级人民政府充分利用中华优秀传统文化资源、红色资源及体现中国特色社会主义建设成就的各类资源开展教育。"
    "主体为各级人民政府，不限制为县级以上。"
    [.fineTraditionalChineseCulture, .redRevolutionaryResources, .socialistConstructionAchievements]
    (externalFacts := ["主体是否为各级人民政府以及三类教育资源是否充分利用。"])

@[legal_model] def art18ResourcesMapping : LegalModel.EnumerationMapping art18Resources :=
  art18Resources.mapAtoms
    [("中华优秀传统文化资源", .fineTraditionalChineseCulture),
     ("红色资源", .redRevolutionaryResources),
     ("体现中国特色社会主义建设成就的各类资源", .socialistConstructionAchievements)]

/-- 第18条双款核验输入。 -/
@[legal_model] structure Art18Facts where
  includedInSystem : Art18EducationSystem → FactStatus
  isPeoplesGovernment : FactStatus
  resourceUtilized : Art18EduResource → FactStatus

/-- 判定第18条国家三大体系纳入与政府三类资源利用的综合履行状态。 -/
@[legal_model] def evalArt18 (f : Art18Facts) : FactStatus × FactStatus :=
  let p1 := FactStatus.all (art18Systems.expected.map f.includedInSystem)
  let p2 :=
    match f.isPeoplesGovernment with
    | .established => FactStatus.all (art18Resources.expected.map f.resourceUtilized)
    | .negated | .undetermined => .undetermined
  (p1, p2)

@[legal_model] def art18Model : LegalModel (Art18Facts → FactStatus × FactStatus) :=
  art18Resources.withExpected evalArt18
    (conclusion := "第1款检验三大教育体系全部纳入；第2款对各级人民政府检验三类资源全部充分利用。")

/-- 全称性质：第18条第1款与第2款双输出三值完整刻画（含成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art18_education_systems_iff (f : Art18Facts) :
    ((art18Model.expected f).1 = .established ↔
      ∀ s : Art18EducationSystem, f.includedInSystem s = .established) ∧
    ((art18Model.expected f).1 = .negated ↔
      ∃ s : Art18EducationSystem, f.includedInSystem s = .negated) ∧
    ((art18Model.expected f).2 = .established ↔
      f.isPeoplesGovernment = .established ∧
      ∀ r : Art18EduResource, f.resourceUtilized r = .established) ∧
    ((art18Model.expected f).2 = .negated ↔
      f.isPeoplesGovernment = .established ∧
      ∃ r : Art18EduResource, f.resourceUtilized r = .negated) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · change FactStatus.all (art18Systems.expected.map f.includedInSystem) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art18Systems, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · intro h s; exact h (f.includedInSystem s) (List.mem_map.mpr ⟨s, by cases s <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact h s
  · change FactStatus.all (art18Systems.expected.map f.includedInSystem) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art18Systems, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact ⟨s, hxn⟩
    · rintro ⟨s, hs⟩; exact ⟨f.includedInSystem s, List.mem_map.mpr ⟨s, by cases s <;> decide, rfl⟩, hs⟩
  · change (match f.isPeoplesGovernment with
      | .established => FactStatus.all (art18Resources.expected.map f.resourceUtilized)
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases hg : f.isPeoplesGovernment with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.all_eq_established_iff, art18Resources,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · intro h r; exact h (f.resourceUtilized r) (List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩)
      · intro h x hx; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact h r
  · change (match f.isPeoplesGovernment with
      | .established => FactStatus.all (art18Resources.expected.map f.resourceUtilized)
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases hg : f.isPeoplesGovernment with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAll_eq_negated_iff, art18Resources,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact ⟨r, hxn⟩
      · rintro ⟨r, hr⟩; exact ⟨f.resourceUtilized r, List.mem_map.mpr ⟨r, by cases r <;> decide, rfl⟩, hr⟩

/-! ## 第19条：媒体出版网络宣传与国际传播能力建设 -/

/-- 第19条第1款明列负有宣传报道和成就展示义务的三类传播主体。 -/
@[legal_model, legal_non_action] inductive Art19MediaEntity where
  | newsMedia
  | publishingUnit
  | networkServiceProvider
  deriving DecidableEq, Repr

@[legal_model] def art19Entities : LegalModel (List Art19MediaEntity) :=
  ethnicUnityFamily.literalModel .enacted2026 19 "1"
    "报刊、广播、电视等新闻媒体和出版单位、网络服务提供者应当开展有关铸牢中华民族共同体意识、推进中华民族共同体建设的宣传报道、成就展示等工作。"
    "第19条第1款明确新闻媒体、出版单位、网络服务提供者三类主体应当开展宣传报道、成就展示等工作。"
    "并联动第19条第2款国家国际传播能力建设与对外人文交流。"
    [.newsMedia, .publishingUnit, .networkServiceProvider]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 19 "2"
        "国家推进国际传播能力建设，支持开展对外人文交流，阐释中华民族历史和中华民族共同体理论，宣传中华民族共同体建设的实践和成就，促进世界更好了解和认识中华民族和中华文化，推动人类文明交流互鉴。")
      "第19条第2款规定国家国际传播能力建设和对外人文交流。"])
    (externalFacts := ["主体是否属于新闻媒体、出版单位或网络服务提供者，是否开展相关宣传报道与成就展示。"])

@[legal_model] def art19EntitiesMapping : LegalModel.EnumerationMapping art19Entities :=
  art19Entities.mapAtoms
    [("新闻媒体", .newsMedia),
     ("出版单位", .publishingUnit),
     ("网络服务提供者", .networkServiceProvider)]

/-- 第19条双款评估输入。 -/
@[legal_model] structure Art19Facts where
  isCoveredMediaEntity : FactStatus
  entityKind : Art19MediaEntity
  conductsPublicityAndDisplay : FactStatus
  internationalCommAndExchange : FactStatus

/-- 判定第19条第1款传播主体义务与第2款国际传播工作状态。 -/
@[legal_model] def evalArt19 (f : Art19Facts) : FactStatus × FactStatus :=
  let p1 :=
    match f.isCoveredMediaEntity with
    | .established => f.conductsPublicityAndDisplay
    | .negated | .undetermined => .undetermined
  (p1, f.internationalCommAndExchange)

@[legal_model] def art19Model : LegalModel (Art19Facts → FactStatus × FactStatus) :=
  art19Entities.withExpected evalArt19
    (conclusion := "第1款仅对新闻媒体、出版单位、网络服务提供者适用宣传展示义务；第2款由国家统筹推进国际传播与对外人文交流。")

/-- 全称性质：第19条双款全输出三值完整刻画（第1款传播主体义务的成立、否定充要与非适格/未决保持，及第2款国际传播工作等值）。 -/
theorem art19_media_duty_iff (f : Art19Facts) :
    ((art19Model.expected f).1 = .established ↔
      f.isCoveredMediaEntity = .established ∧ f.conductsPublicityAndDisplay = .established) ∧
    ((art19Model.expected f).1 = .negated ↔
      f.isCoveredMediaEntity = .established ∧ f.conductsPublicityAndDisplay = .negated) ∧
    ((art19Model.expected f).2 = f.internationalCommAndExchange) ∧
    (f.isCoveredMediaEntity ≠ .established → (art19Model.expected f).1 = .undetermined) := by
  refine ⟨?_, ?_, rfl, ?_⟩
  · change (match f.isCoveredMediaEntity with
      | .established => f.conductsPublicityAndDisplay
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isCoveredMediaEntity <;> simp
  · change (match f.isCoveredMediaEntity with
      | .established => f.conductsPublicityAndDisplay
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isCoveredMediaEntity <;> simp
  · intro hne
    change (match f.isCoveredMediaEntity with
      | .established => f.conductsPublicityAndDisplay
      | .negated | .undetermined => .undetermined) = .undetermined
    cases h : f.isCoveredMediaEntity with
    | established => exact absurd h hne
    | negated => rfl
    | undetermined => rfl

/-! ## 第20条：家庭家教家风建设与未成年人父母或监护人双轨义务 -/

/-- 第20条第2款明列父母或其他监护人应当引导未成年人树立的“四个热爱”。 -/
@[legal_model, legal_non_action] inductive Art20FourLoves where
  | loveParty
  | loveMotherland
  | lovePeople
  | loveChineseNation
  deriving DecidableEq, Repr

@[legal_model] def art20FourLoves : LegalModel (List Art20FourLoves) :=
  ethnicUnityFamily.literalModel .enacted2026 20 "2"
    "未成年人的父母或者其他监护人应当依法履行家庭教育责任，教育和引导未成年人热爱中国共产党、热爱祖国、热爱人民、热爱中华民族，树立中华民族一家亲的观念，不得向未成年人灌输不利于民族团结进步的观念。"
    "第20条第2款对未成年人的父母或者其他监护人课以正向家庭教育引导义务（四个热爱及中华民族一家亲观念）与禁止性义务（不得灌输不利于民族团结进步的观念）。"
    "义务主体明确限定为未成年人的父母或者其他监护人；各级人民政府推动融入家庭家教家风建设的职责见第1款。"
    [.loveParty, .loveMotherland, .lovePeople, .loveChineseNation]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 20 "1"
        "各级人民政府应当推动将铸牢中华民族共同体意识的要求融入家庭、家教和家风建设。")
      "第20条第1款规定各级人民政府推动融入家庭、家教和家风建设。"])
    (externalFacts := ["行为人是否为未成年人的父母或者其他监护人、是否履行引导责任及是否存在灌输不利观念行为。"])

@[legal_model] def art20FourLovesMapping : LegalModel.EnumerationMapping art20FourLoves :=
  art20FourLoves.mapAtoms
    [("热爱中国共产党", .loveParty),
     ("热爱祖国", .loveMotherland),
     ("热爱人民", .lovePeople),
     ("热爱中华民族", .loveChineseNation)]

/-- 第20条第2款监护人双轨评估输入。 -/
@[legal_model] structure Art20GuardianFacts where
  isParentOrGuardianOfMinor : FactStatus
  guidedLove : Art20FourLoves → FactStatus
  instillsOneFamilyConcept : FactStatus
  instillsDetrimentalIdeas : FactStatus

/-- 第20条第2款评估结果：严格区分正向履职与禁令违反。 -/
@[legal_model] structure Art20GuardianOutcome where
  positiveDutyCompliant : FactStatus
  prohibitionViolated : FactStatus
  deriving DecidableEq, Repr

/-- 判定未成年人父母或其他监护人是否履行第20条第2款双轨义务：向未成年人灌输不利于民族团结进步观念即构成禁令违反并否定合规。 -/
@[legal_model] def evalArt20Guardian (f : Art20GuardianFacts) : Art20GuardianOutcome :=
  match f.isParentOrGuardianOfMinor with
  | .negated | .undetermined =>
    { positiveDutyCompliant := .undetermined, prohibitionViolated := .undetermined }
  | .established =>
    let allLoves := FactStatus.all (art20FourLoves.expected.map f.guidedLove)
    { positiveDutyCompliant := allLoves.and (f.instillsOneFamilyConcept.and f.instillsDetrimentalIdeas.not)
      prohibitionViolated := f.instillsDetrimentalIdeas }

@[legal_model] def art20Model : LegalModel (Art20GuardianFacts → Art20GuardianOutcome) :=
  art20FourLoves.withExpected evalArt20Guardian
    (conclusion := "未成年人的父母或其他监护人须履行四个热爱与一家亲正向引导，且不得灌输不利于民族团结进步的观念。")

/-- 全称性质：第20条第2款监护人双轨全输出三值完整充要刻画（正向合规与禁令违反的成立、否定充要条件，及非监护人/未决身份保持）。 -/
theorem art20_guardian_duty_iff (f : Art20GuardianFacts) :
    ((art20Model.expected f).positiveDutyCompliant = .established ↔
      f.isParentOrGuardianOfMinor = .established ∧
      (∀ l : Art20FourLoves, f.guidedLove l = .established) ∧
      f.instillsOneFamilyConcept = .established ∧
      f.instillsDetrimentalIdeas = .negated) ∧
    ((art20Model.expected f).positiveDutyCompliant = .negated ↔
      f.isParentOrGuardianOfMinor = .established ∧
      ((∃ l : Art20FourLoves, f.guidedLove l = .negated) ∨
        f.instillsOneFamilyConcept = .negated ∨
        f.instillsDetrimentalIdeas = .established)) ∧
    ((art20Model.expected f).prohibitionViolated = .established ↔
      f.isParentOrGuardianOfMinor = .established ∧
      f.instillsDetrimentalIdeas = .established) ∧
    ((art20Model.expected f).prohibitionViolated = .negated ↔
      f.isParentOrGuardianOfMinor = .established ∧
      f.instillsDetrimentalIdeas = .negated) ∧
    (f.isParentOrGuardianOfMinor ≠ .established →
      art20Model.expected f = ⟨.undetermined, .undetermined⟩) := by
  have hnotEst : f.instillsDetrimentalIdeas.not = .established ↔ f.instillsDetrimentalIdeas = .negated := by
    cases f.instillsDetrimentalIdeas <;> decide
  have hnotNeg : f.instillsDetrimentalIdeas.not = .negated ↔ f.instillsDetrimentalIdeas = .established := by
    cases f.instillsDetrimentalIdeas <;> decide
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · change (evalArt20Guardian f).positiveDutyCompliant = .established ↔ _
    cases hg : f.isParentOrGuardianOfMinor with
    | negated => simp [evalArt20Guardian, hg]
    | undetermined => simp [evalArt20Guardian, hg]
    | established =>
      simp only [evalArt20Guardian, hg, true_and, FactStatus.and_eq_established_iff,
        FactStatus.all_eq_established_iff, hnotEst, art20FourLoves,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hall, h1, h2⟩
        refine ⟨fun l => hall (f.guidedLove l) (List.mem_map.mpr ⟨l, ?_, rfl⟩), h1, h2⟩
        cases l <;> decide
      · rintro ⟨hall, h1, h2⟩
        refine ⟨fun x hx => ?_, h1, h2⟩
        rcases List.mem_map.mp hx with ⟨l, _, rfl⟩
        exact hall l
  · change (evalArt20Guardian f).positiveDutyCompliant = .negated ↔ _
    cases hg : f.isParentOrGuardianOfMinor with
    | negated => simp [evalArt20Guardian, hg]
    | undetermined => simp [evalArt20Guardian, hg]
    | established =>
      simp only [evalArt20Guardian, hg, true_and, factAnd_eq_negated_iff,
        factAll_eq_negated_iff, hnotNeg, art20FourLoves,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (⟨x, hx, hxn⟩ | h1 | h2)
        · rcases List.mem_map.mp hx with ⟨l, _, rfl⟩; exact Or.inl ⟨l, hxn⟩
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr h2)
      · rintro (⟨l, hl⟩ | h1 | h2)
        · refine Or.inl ⟨f.guidedLove l, List.mem_map.mpr ⟨l, ?_, rfl⟩, hl⟩
          cases l <;> decide
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr h2)
  · change (evalArt20Guardian f).prohibitionViolated = .established ↔ _
    cases hg : f.isParentOrGuardianOfMinor <;> simp [evalArt20Guardian, hg]
  · change (evalArt20Guardian f).prohibitionViolated = .negated ↔ _
    cases hg : f.isParentOrGuardianOfMinor <;> simp [evalArt20Guardian, hg]
  · intro hne
    change evalArt20Guardian f = ⟨.undetermined, .undetermined⟩
    cases hg : f.isParentOrGuardianOfMinor with
    | established => exact absurd hg hne
    | negated => simp [evalArt20Guardian, hg]
    | undetermined => simp [evalArt20Guardian, hg]

/-- 边界定理：父母或监护人向未成年人灌输不利于民族团结进步的观念时，即使其余正向引导均已开展，仍触发禁令违反且否定合规。 -/
theorem art20_instilling_detrimental_negates_compliance
    (gl : Art20FourLoves → FactStatus) (hof : FactStatus) :
    let out := art20Model.expected ⟨.established, gl, hof, .established⟩
    out.prohibitionViolated = .established ∧ out.positiveDutyCompliant = .negated := by
  have h1 : (FactStatus.all (art20FourLoves.expected.map gl)).and (hof.and FactStatus.established.not) = .negated := by
    cases FactStatus.all (art20FourLoves.expected.map gl) <;> cases hof <;> decide
  exact ⟨rfl, h1⟩

/-! ## 第21条：港澳同胞、台湾同胞与海外侨胞三类工作机制 -/

/-- 第21条三款分别指向的三类同胞与侨胞群体。 -/
@[legal_model, legal_non_action] inductive Art21CompatriotGroup where
  | hkMacaoCompatriots
  | taiwanCompatriots
  | overseasChinese
  deriving DecidableEq, Repr

@[legal_model] def art21Groups : LegalModel (List Art21CompatriotGroup) :=
  ethnicUnityFamily.literalModel .enacted2026 21 "1"
    "国家支持香港特别行政区、澳门特别行政区开展中华民族历史、中华文化和国情教育，引导香港特别行政区同胞、澳门特别行政区同胞自觉维护国家主权、安全、发展利益。"
    "第21条分三款分别规范面向香港澳门特别行政区同胞、台湾同胞与海外侨胞的差异化教育交流与融合发展机制。"
    "三类群体对应三款不同法定路径，不得将特别行政区、两岸融合与海外侨胞联系机制混同。"
    [.hkMacaoCompatriots, .taiwanCompatriots, .overseasChinese]
    (supporting := [
      .related (ethnicUnityFamily.source .enacted2026 21 "2"
        "国家促进两岸经济文化交流合作，深化两岸各领域融合发展，增进台湾同胞对中华民族的归属感、认同感、荣誉感，推动两岸同胞共同传承弘扬中华文化，增强同属中华民族、同是中国人的认识。")
        "第21条第2款规定面向台湾同胞的两岸经济文化交流合作与各领域融合发展。",
      .related (ethnicUnityFamily.source .enacted2026 21 "3"
        "国家加强同海外侨胞的联系交流，支持海外侨胞弘扬中华文化、促进中外文化交流合作。")
        "第21条第3款规定面向海外侨胞的联系交流与中外文化交流合作支持。"])
    (externalFacts := ["工作对象所属类别及对应条款举措落实情况。"])

@[legal_model] def art21GroupsMapping : LegalModel.EnumerationMapping art21Groups :=
  art21Groups.mapAtoms
    [("香港特别行政区同胞、澳门特别行政区同胞", .hkMacaoCompatriots),
     ("台湾同胞", .taiwanCompatriots),
     ("海外侨胞", .overseasChinese)]

/-- 第21条三款分群评估输入。 -/
@[legal_model] structure Art21Facts where
  targetGroup : Art21CompatriotGroup
  hkMacaoEducationAndSecurity : FactStatus
  crossStraitExchangeAndIntegration : FactStatus
  overseasContactAndCultureExchange : FactStatus

/-- 按第21条对应款项分派检验该群体法定工作机制是否落实。 -/
@[legal_model] def evalArt21 (f : Art21Facts) : FactStatus :=
  match f.targetGroup with
  | .hkMacaoCompatriots => f.hkMacaoEducationAndSecurity
  | .taiwanCompatriots => f.crossStraitExchangeAndIntegration
  | .overseasChinese => f.overseasContactAndCultureExchange

@[legal_model] def art21Model : LegalModel (Art21Facts → FactStatus) :=
  art21Groups.withExpected evalArt21
    (conclusion := "港澳同胞对应第1款教育与国家利益维护、台湾同胞对应第2款两岸融合发展、海外侨胞对应第3款联系与中外文化交流。")

/-- 全称性质：第21条三类群体的法定路径严格分派至对应款项。 -/
theorem art21_group_dispatch_iff (f : Art21Facts) :
    (f.targetGroup = .hkMacaoCompatriots → art21Model.expected f = f.hkMacaoEducationAndSecurity) ∧
    (f.targetGroup = .taiwanCompatriots → art21Model.expected f = f.crossStraitExchangeAndIntegration) ∧
    (f.targetGroup = .overseasChinese → art21Model.expected f = f.overseasContactAndCultureExchange) := by
  cases f with
  | mk g a b c => cases g <;> simp [art21Model, evalArt21, art21Groups, LegalModel.withExpected]

/-! ## 匿名回归检验 -/

example : art11Model.expected ⟨.established, .established, .established, fun _ => .established⟩ = .established := by decide
example : art12Model.expected ⟨fun _ => .established, fun _ => .established, .negated, .established, fun _ => .established⟩ =
    ⟨.established, .undetermined⟩ := by decide
example : art13P3Model.expected ⟨.established, .established, .culturalRelics, fun _ => .established⟩ = .established := by decide
example : (art14P3Model.expected ⟨.established, .established, fun | .insult => .established | _ => .negated⟩) =
    ⟨.negated, .established⟩ := by decide
example : art15p1Model.expected .negated .established = .established := by decide
example : art15p3Model.expected ⟨.established, .established, .negated, .negated, .negated⟩ = .established := by decide
example : art15p4Model.expected ⟨.established, .stateOrgan, .negated, .established, .negated⟩ = .undetermined := by decide
example : art16Model.expected ⟨.established, fun _ => .established, .established⟩ = .established := by decide
example : art17Model.expected ⟨fun _ => .established, .established, .established⟩ = .established := by decide
example : art18Model.expected ⟨fun _ => .established, .established, fun _ => .established⟩ = (.established, .established) := by decide
example : art19Model.expected ⟨.established, .newsMedia, .established, .undetermined⟩ = (.established, .undetermined) := by decide
example : art21Model.expected ⟨.taiwanCompatriots, .negated, .established, .negated⟩ = .established := by decide

end CnLaw.Semantics.Constitutional.EthnicUnity.SpiritualHome
