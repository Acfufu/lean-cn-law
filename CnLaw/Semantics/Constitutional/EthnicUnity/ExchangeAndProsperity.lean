import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitutional.EthnicUnity.Editions
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples

/-!
# 《中华人民共和国民族团结进步促进法》第三章余条与第四章 推动共同繁荣发展（第27—30条、第32—40条）

本模块依据《中华人民共和国民族团结进步促进法》（2026年3月12日通过，自2026年7月1日起施行；
全国目录编号 `cn_02_055`），完整建模第三章尚未建模条文（第27—30条）与第四章全部条文（第32—40条），共 13 条：
- 第27条：各级人民政府支持学校、群团组织和其他社会组织开展青少年跨区域社会实践、研学游学、参观考察等交流活动；
- 第28条：各级人民政府鼓励和支持志愿者和志愿服务组织在志愿服务活动中促进交流合作和友爱互助；
- 第29条：文艺创作展示（第1款）、八类公共文化服务单位展示交流（第2款）及传统节日、民俗文化、体育赛事交流活动（第3款）；
- 第30条：国家文旅融合开发（第1款）与县级以上人民政府民族工作部门会同文化和旅游、文物等部门规范展陈讲解内容（第2款）；
- 第32条：贯彻新发展理念，支持民族地区全面深化改革开放、融入国家发展战略、提升自我发展能力与共同富裕；
- 第33条：县级以上人民政府及其有关部门制定实施经济社会发展规划计划、政策措施的“三个有利于”合取标准；
- 第34条：区域协调发展与对口支援/东西部协作（第1款）、民族地区边疆/资源能源/粮食/生态四大安全使命（第2款）及双循环与“一带一路”融入（第3款）；
- 第35条：国务院有关部门和县级以上地方人民政府加强交通、能源、水利、信息、物流五大基础设施互联互通；
- 第36条：现代化产业体系与全国统一大市场（第1款），以及六类民族地区特色优势产业、新型农村集体经济与乡村振兴城乡融合（第2款）；
- 第37条：国务院有关部门和县级以上地方人民政府推动就业、教育、医疗等基本公共服务均衡可及；
- 第38条：国务院有关部门和县级以上地方人民政府统筹优化农业、生态、城镇空间布局与生态环境保护、资源可持续利用；
- 第39条：国务院有关部门和边境地区县级以上地方人民政府推进兴边富民稳边固边（第1款）及沿边城镇、开发开放、边贸、边境旅游与跨境合作（第2款），严格区分边境与非边境地域要件；
- 第40条：培育时代新风新貌与移风易俗（第1款），以及保护公民婚姻自由、禁止任何组织和个人以民族身份、风俗习惯、宗教信仰等为由干涉婚姻自由的强行性禁令（第2款）。

## 建模口径与边界
- 所有引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/民族团结进步促进法`），版别锚定 `Editions.ethnicUnityFamily` 的 `.enacted2026`。
- 县级以上地方人民政府层级判断复用 `CnLaw.Semantics.Constitution.LocalOrgans.Level`，清晰区分乡级以下（`.belowCounty`）、县级及以上（`.county` / `.aboveCounty`）与层级未知（`none`）。
-/

namespace CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity

open CnLaw
open CnLaw.Organization
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open CnLaw.Semantics.Constitutional.EthnicUnity.Editions (ethnicUnityFamily)
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)

/-- 判定地方政府层级是否达到“县级以上”（含县级）；层级未知时保持 `.undetermined`。 -/
@[legal_auxiliary "地方政府层级是否达到县级以上的三值判断，县级及以上为成立，乡级为否定，未知保留未决"]
def atLeastCounty (lvl : Option Level) : FactStatus :=
  match lvl with
  | some .county | some .aboveCounty => .established
  | some .belowCounty => .negated
  | none => .undetermined

/-- 判定主体是否属于“国务院有关部门”或“县级以上地方人民政府”。 -/
@[legal_auxiliary "国务院有关部门或县级以上地方人民政府主体适格性的三值合并判断"]
def stateDeptOrCountyGov (isStateCouncilDept : FactStatus) (isLocalGov : FactStatus)
    (localLevel : Option Level) : FactStatus :=
  isStateCouncilDept.or (isLocalGov.and (atLeastCounty localLevel))

/-! ## 第27条：青少年跨区域交流活动支持 -/

/-- 第27条明列开展青少年跨区域交流活动的三类受支持主体。 -/
@[legal_model, legal_non_action] inductive Art27Organizer where
  | school
  | massOrganization
  | otherSocialOrg
  deriving DecidableEq, Repr

/-- 第27条明列的青少年跨区域交流活动形式（含“等交流活动”兜底）。 -/
@[legal_model, legal_non_action] inductive Art27YouthActivity where
  | socialPractice
  | studyTour
  | visitAndInspection
  | otherExchangeActivity
  deriving DecidableEq, Repr

@[legal_model] def art27Organizers : LegalModel (List Art27Organizer) :=
  ethnicUnityFamily.literalModel .enacted2026 27 "1"
    "各级人民政府应当支持学校、群团组织和其他社会组织，利用中华民族共同体形成和发展的历史文化资源，开展青少年跨区域社会实践、研学游学和参观考察等交流活动，增强民族自豪感和自信心。"
    "各级人民政府应当支持学校、群团组织和其他社会组织利用共同体历史文化资源开展青少年跨区域交流活动。"
    "义务主体为各级人民政府，不限于县级以上。"
    [.school, .massOrganization, .otherSocialOrg]
    (externalFacts := ["是否为各级人民政府、是否支持三类主体利用历史文化资源开展跨区域青少年交流活动。"])

@[legal_model] def art27OrganizersMapping : LegalModel.EnumerationMapping art27Organizers :=
  art27Organizers.mapAtoms
    [("学校", .school),
     ("群团组织", .massOrganization),
     ("其他社会组织", .otherSocialOrg)]

@[legal_model] def art27Activities : LegalModel (List Art27YouthActivity) :=
  art27Organizers.withExpected
    [.socialPractice, .studyTour, .visitAndInspection, .otherExchangeActivity]
    (conclusion := "第27条明列社会实践、研学游学、参观考察三类活动，并以“等交流活动”保留开放范围。")

@[legal_model] def art27ActivitiesMapping : LegalModel.EnumerationMapping art27Activities :=
  art27Activities.mapAtoms
    [("社会实践", .socialPractice),
     ("研学游学", .studyTour),
     ("参观考察", .visitAndInspection),
     ("等交流活动", .otherExchangeActivity)]

/-- 第27条核验输入。 -/
@[legal_model] structure Art27Facts where
  isPeoplesGovernment : FactStatus
  usesCommunityHistoryResources : FactStatus
  isCrossRegionalYouthActivity : FactStatus
  organizer : Art27Organizer
  activity : Art27YouthActivity
  governmentSupports : FactStatus

/-- 判定各级人民政府是否履行第27条青少年跨区域交流活动支持义务。 -/
@[legal_model] def evalArt27 (f : Art27Facts) : FactStatus :=
  match f.isPeoplesGovernment.and (f.usesCommunityHistoryResources.and f.isCrossRegionalYouthActivity) with
  | .established => f.governmentSupports
  | .negated | .undetermined => .undetermined

@[legal_model] def art27Model : LegalModel (Art27Facts → FactStatus) :=
  art27Organizers.withExpected evalArt27
    (conclusion := "主体为各级人民政府且活动符合利用共同体历史文化资源与青少年跨区域交流要件时，检验政府支持义务。")

/-- 全称性质：第27条政府支持义务三值完整刻画（成立与否定充要条件，锁住 `.undetermined` 保持）。 -/
theorem art27_youth_exchange_iff (f : Art27Facts) :
    (art27Model.expected f = .established ↔
      f.isPeoplesGovernment = .established ∧
      f.usesCommunityHistoryResources = .established ∧
      f.isCrossRegionalYouthActivity = .established ∧
      f.governmentSupports = .established) ∧
    (art27Model.expected f = .negated ↔
      f.isPeoplesGovernment = .established ∧
      f.usesCommunityHistoryResources = .established ∧
      f.isCrossRegionalYouthActivity = .established ∧
      f.governmentSupports = .negated) := by
  cases f with
  | mk a b c o act s =>
    cases a <;> cases b <;> cases c <;> cases s <;>
      simp [art27Model, evalArt27, art27Organizers, LegalModel.withExpected, FactStatus.and]

/-! ## 第28条：志愿服务交流合作支持 -/

/-- 第28条明列的志愿服务两类受鼓励支持主体。 -/
@[legal_model, legal_non_action] inductive Art28VolunteerActor where
  | volunteer
  | volunteerServiceOrg
  deriving DecidableEq, Repr

@[legal_model] def art28Actors : LegalModel (List Art28VolunteerActor) :=
  ethnicUnityFamily.literalModel .enacted2026 28 "1"
    "各级人民政府应当鼓励和支持志愿者和志愿服务组织，在各类志愿服务活动中促进各族群众的交流合作和友爱互助。"
    "各级人民政府应当鼓励和支持志愿者与志愿服务组织在各类志愿服务活动中促进交流合作和友爱互助。"
    "鼓励与支持两项并列，均面向志愿者和志愿服务组织。"
    [.volunteer, .volunteerServiceOrg]
    (externalFacts := ["是否为各级人民政府、是否鼓励并支持两类志愿服务主体开展促进交流合作与友爱互助的活动。"])

@[legal_model] def art28ActorsMapping : LegalModel.EnumerationMapping art28Actors :=
  art28Actors.mapAtoms
    [("志愿者", .volunteer),
     ("志愿服务组织", .volunteerServiceOrg)]

/-- 第28条核验输入。 -/
@[legal_model] structure Art28Facts where
  isPeoplesGovernment : FactStatus
  actorSupported : Art28VolunteerActor → FactStatus
  promotesExchangeAndMutualAid : FactStatus

/-- 判定各级人民政府是否完整履行第28条志愿服务鼓励支持义务。 -/
@[legal_model] def evalArt28 (f : Art28Facts) : FactStatus :=
  match f.isPeoplesGovernment with
  | .established =>
    (FactStatus.all (art28Actors.expected.map f.actorSupported)).and f.promotesExchangeAndMutualAid
  | .negated | .undetermined => .undetermined

@[legal_model] def art28Model : LegalModel (Art28Facts → FactStatus) :=
  art28Actors.withExpected evalArt28
    (conclusion := "各级人民政府须鼓励和支持志愿者与志愿服务组织在志愿服务活动中促进交流合作与友爱互助。")

/-- 全称性质：第28条志愿服务支持义务三值完整刻画。 -/
theorem art28_volunteer_support_iff (f : Art28Facts) :
    (art28Model.expected f = .established ↔
      f.isPeoplesGovernment = .established ∧
      f.actorSupported .volunteer = .established ∧
      f.actorSupported .volunteerServiceOrg = .established ∧
      f.promotesExchangeAndMutualAid = .established) ∧
    (art28Model.expected f = .negated ↔
      f.isPeoplesGovernment = .established ∧
      (f.actorSupported .volunteer = .negated ∨
        f.actorSupported .volunteerServiceOrg = .negated ∨
        f.promotesExchangeAndMutualAid = .negated)) := by
  constructor
  · change (match f.isPeoplesGovernment with
      | .established =>
        (FactStatus.all (art28Actors.expected.map f.actorSupported)).and f.promotesExchangeAndMutualAid
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isPeoplesGovernment <;>
      simp [art28Actors, Edition.Family.literalModel, LegalModel.literal, FactStatus.all,
        FactStatus.and_eq_established_iff, and_assoc]
  · change (match f.isPeoplesGovernment with
      | .established =>
        (FactStatus.all (art28Actors.expected.map f.actorSupported)).and f.promotesExchangeAndMutualAid
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isPeoplesGovernment <;>
      simp [art28Actors, Edition.Family.literalModel, LegalModel.literal, FactStatus.all,
        factAnd_eq_negated_iff, or_assoc]

/-! ## 第29条：文艺创作、公共文化服务单位与文体交流活动 -/

/-- 第29条第2款明列的八类公共文化服务单位及开放兜底。 -/
@[legal_model, legal_non_action] inductive Art29PublicCultureUnit where
  | library
  | museum
  | culturalCenter
  | memorialHall
  | artGallery
  | scienceMuseum
  | workersCulturalPalace
  | youthPalace
  | otherPublicCultureUnit
  deriving DecidableEq, Repr

/-- 第29条第3款明列的三类群众文化体育交流活动及开放兜底。 -/
@[legal_model, legal_non_action] inductive Art29ExchangeEvent where
  | traditionalFestivals
  | folkCulture
  | sportsEvents
  | otherExchangeEvent
  deriving DecidableEq, Repr

@[legal_model] def art29Units : LegalModel (List Art29PublicCultureUnit) :=
  ethnicUnityFamily.literalModel .enacted2026 29 "2"
    "各级人民政府应当支持图书馆、博物馆、文化馆（站）、纪念馆、美术馆、科技馆、工人文化宫、青少年宫等公共文化服务单位，开展反映中华民族历史和国家繁荣发展等方面内容的展示和交流活动。"
    "第29条第2款明列八类公共文化服务单位并以“等公共文化服务单位”兜底，联动第1款文艺创作展示与第3款文体交流活动。"
    "义务主体为各级人民政府；三款分别涵盖文艺创作、公共文化场馆展示与传统节日民俗体育赛事。"
    [.library, .museum, .culturalCenter, .memorialHall, .artGallery,
      .scienceMuseum, .workersCulturalPalace, .youthPalace, .otherPublicCultureUnit]
    (supporting := [
      .related (ethnicUnityFamily.source .enacted2026 29 "1"
        "国家增进各民族文化互鉴融通，鼓励各民族互相欣赏优秀传统文化、互相学习语言文字。各级人民政府应当支持文化工作者和有关单位，创作和展示具有中华文化底蕴、体现各民族交往交流交融的文艺作品。")
        "第29条第1款规定文化互鉴融通与文艺作品创作展示支持。",
      .related (ethnicUnityFamily.source .enacted2026 29 "3"
        "各级人民政府应当依托中华民族丰富的文化、体育等各类资源，鼓励和支持举办各族群众喜闻乐见、共同参与的中华民族传统节日、民俗文化、体育赛事等交流活动。")
        "第29条第3款规定传统节日、民俗文化、体育赛事等交流活动支持。"])
    (externalFacts := ["是否为各级人民政府、对文艺创作、公共文化服务单位及文体交流活动的支持情况。"])

@[legal_model] def art29UnitsMapping : LegalModel.EnumerationMapping art29Units :=
  art29Units.mapAtoms
    [("图书馆", .library),
     ("博物馆", .museum),
     ("文化馆（站）", .culturalCenter),
     ("纪念馆", .memorialHall),
     ("美术馆", .artGallery),
     ("科技馆", .scienceMuseum),
     ("工人文化宫", .workersCulturalPalace),
     ("青少年宫", .youthPalace),
     ("等公共文化服务单位", .otherPublicCultureUnit)]

@[legal_model] def art29Events : LegalModel (List Art29ExchangeEvent) :=
  ethnicUnityFamily.literalModel .enacted2026 29 "3"
    "各级人民政府应当依托中华民族丰富的文化、体育等各类资源，鼓励和支持举办各族群众喜闻乐见、共同参与的中华民族传统节日、民俗文化、体育赛事等交流活动。"
    "第29条第3款明列中华民族传统节日、民俗文化、体育赛事三类交流活动及“等交流活动”兜底。"
    "主体为各级人民政府。"
    [.traditionalFestivals, .folkCulture, .sportsEvents, .otherExchangeEvent]
    (externalFacts := ["各级人民政府是否鼓励和支持举办相关文体交流活动。"])

@[legal_model] def art29EventsMapping : LegalModel.EnumerationMapping art29Events :=
  art29Events.mapAtoms
    [("中华民族传统节日", .traditionalFestivals),
     ("民俗文化", .folkCulture),
     ("体育赛事", .sportsEvents),
     ("等交流活动", .otherExchangeEvent)]

/-- 第29条三款综合评估输入。 -/
@[legal_model] structure Art29Facts where
  isPeoplesGovernment : FactStatus
  supportsArtWorks : FactStatus
  unitKind : Art29PublicCultureUnit
  supportsPublicUnitDisplay : FactStatus
  eventKind : Art29ExchangeEvent
  supportsCultureSportsEvent : FactStatus

/-- 判定各级人民政府是否全面履行第29条三款支持职责。 -/
@[legal_model] def evalArt29 (f : Art29Facts) : FactStatus :=
  match f.isPeoplesGovernment with
  | .established =>
    f.supportsArtWorks.and (f.supportsPublicUnitDisplay.and f.supportsCultureSportsEvent)
  | .negated | .undetermined => .undetermined

@[legal_model] def art29Model : LegalModel (Art29Facts → FactStatus) :=
  art29Units.withExpected evalArt29
    (conclusion := "各级人民政府须同时支持文艺作品创作展示、公共文化服务单位展示交流及文体交流活动。")

/-- 全称性质：第29条文化与文体交流支持三值完整刻画。 -/
theorem art29_cultural_exchange_iff (f : Art29Facts) :
    (art29Model.expected f = .established ↔
      f.isPeoplesGovernment = .established ∧
      f.supportsArtWorks = .established ∧
      f.supportsPublicUnitDisplay = .established ∧
      f.supportsCultureSportsEvent = .established) ∧
    (art29Model.expected f = .negated ↔
      f.isPeoplesGovernment = .established ∧
      (f.supportsArtWorks = .negated ∨
        f.supportsPublicUnitDisplay = .negated ∨
        f.supportsCultureSportsEvent = .negated)) := by
  constructor
  · change (match f.isPeoplesGovernment with
      | .established =>
        f.supportsArtWorks.and (f.supportsPublicUnitDisplay.and f.supportsCultureSportsEvent)
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isPeoplesGovernment <;> simp [FactStatus.and_eq_established_iff]
  · change (match f.isPeoplesGovernment with
      | .established =>
        f.supportsArtWorks.and (f.supportsPublicUnitDisplay.and f.supportsCultureSportsEvent)
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isPeoplesGovernment <;> simp [factAnd_eq_negated_iff]

/-! ## 第30条：旅游业文旅融合与县级以上联合规范展陈讲解 -/

/-- 第30条第2款明列的会同参与部门类别（含“等部门”开放兜底）。 -/
@[legal_model, legal_non_action] inductive Art30JointDept where
  | cultureAndTourism
  | culturalRelics
  | otherRelevantDept
  deriving DecidableEq, Repr

@[legal_model] def art30JointDepts : LegalModel (List Art30JointDept) :=
  ethnicUnityFamily.literalModel .enacted2026 30 "2"
    "县级以上人民政府民族工作部门应当会同文化和旅游、文物等部门，依托中华民族共同体理论和史料，规范展陈展示、讲解等内容。"
    "第30条第2款限定主体为县级以上人民政府民族工作部门，且须会同文化和旅游、文物等部门依托共同体理论和史料规范展陈展示与讲解内容。"
    "联动第30条第1款国家文旅融合发展要求；明确区分县级以上门槛与联合会同程序。"
    [.cultureAndTourism, .culturalRelics, .otherRelevantDept]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 30 "1"
        "国家发挥旅游业在促进各民族交往交流交融方面的积极作用，推进文化和旅游深度融合发展，开发有利于弘扬中华文化的旅游线路和文化创意产品。")
      "第30条第1款规定国家推进文旅深度融合与旅游线路、文创产品开发。"])
    (externalFacts := ["民族工作部门所属政府层级、是否会同文旅和文物等部门、是否依托共同体理论和史料规范展陈讲解。"])

@[legal_model] def art30JointDeptsMapping : LegalModel.EnumerationMapping art30JointDepts :=
  art30JointDepts.mapAtoms
    [("文化和旅游", .cultureAndTourism),
     ("文物", .culturalRelics),
     ("等部门", .otherRelevantDept)]

/-- 第30条第2款评估输入。 -/
@[legal_model] structure Art30P2Facts where
  isEthnicAffairsDept : FactStatus
  govLevel : Option Level
  jointWithCultureTourism : FactStatus
  jointWithCulturalRelics : FactStatus
  basedOnTheoryAndHistoricalMaterials : FactStatus
  regulatesExhibitionAndNarration : FactStatus

/-- 判定县级以上人民政府民族工作部门是否依法联合规范展陈讲解内容。 -/
@[legal_model] def evalArt30P2 (f : Art30P2Facts) : FactStatus :=
  match f.isEthnicAffairsDept.and (atLeastCounty f.govLevel) with
  | .established =>
    (f.jointWithCultureTourism.and f.jointWithCulturalRelics).and
      (f.basedOnTheoryAndHistoricalMaterials.and f.regulatesExhibitionAndNarration)
  | .negated | .undetermined => .undetermined

@[legal_model] def art30P2Model : LegalModel (Art30P2Facts → FactStatus) :=
  art30JointDepts.withExpected evalArt30P2
    (conclusion := "须由县级以上人民政府民族工作部门会同文化和旅游、文物等部门，依托共同体理论和史料规范展陈展示和讲解内容。")

/-- 全称性质：第30条第2款县级以上联合规范展陈讲解的三值完整刻画。 -/
theorem art30_p2_exhibition_norm_iff (f : Art30P2Facts) :
    (art30P2Model.expected f = .established ↔
      f.isEthnicAffairsDept = .established ∧
      atLeastCounty f.govLevel = .established ∧
      f.jointWithCultureTourism = .established ∧
      f.jointWithCulturalRelics = .established ∧
      f.basedOnTheoryAndHistoricalMaterials = .established ∧
      f.regulatesExhibitionAndNarration = .established) ∧
    (art30P2Model.expected f = .negated ↔
      f.isEthnicAffairsDept = .established ∧
      atLeastCounty f.govLevel = .established ∧
      (f.jointWithCultureTourism = .negated ∨
        f.jointWithCulturalRelics = .negated ∨
        f.basedOnTheoryAndHistoricalMaterials = .negated ∨
        f.regulatesExhibitionAndNarration = .negated)) := by
  cases f with
  | mk dept lvl ct cr th reg =>
    cases dept with
    | negated =>
      cases lvl with
      | none => simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
      | some l => cases l <;> simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
    | undetermined =>
      cases lvl with
      | none => simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
      | some l => cases l <;> simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
    | established =>
      cases lvl with
      | none => simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
      | some l =>
        cases l with
        | belowCounty => simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty, FactStatus.and]
        | county =>
          simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty,
            FactStatus.established_and, FactStatus.and_eq_established_iff, factAnd_eq_negated_iff,
            and_assoc, or_assoc]
        | aboveCounty =>
          simp [art30P2Model, evalArt30P2, art30JointDepts, LegalModel.withExpected, atLeastCounty,
            FactStatus.established_and, FactStatus.and_eq_established_iff, factAnd_eq_negated_iff,
            and_assoc, or_assoc]

/-! ## 第32条：支持民族地区高质量发展与共同富裕 -/

/-- 第32条明列支持民族地区发展的五项关键维度。 -/
@[legal_model, legal_non_action] inductive Art32DevDimension where
  | deepenReformAndOpening
  | integrateNationalStrategy
  | enhanceSelfDevelopmentCapacity
  | highQualityDevelopment
  | commonProsperity
  deriving DecidableEq, Repr

@[legal_model] def art32Dimensions : LegalModel (List Art32DevDimension) :=
  ethnicUnityFamily.literalModel .enacted2026 32 "1"
    "国家贯彻新发展理念，支持民族地区全面深化改革开放、全面融入国家发展战略、提升自我发展能力，加快民族地区高质量发展，推进各民族共同富裕，推动各民族共同迈向社会主义现代化。"
    "第32条确立支持民族地区深化改革开放、融入国家发展战略、提升自我发展能力、高质量发展与共同富裕五项累计发展维度。"
    "仅刻画第32条总领性支持维度，具体区域、基础设施、产业与公共服务支持见第34—39条。"
    [.deepenReformAndOpening, .integrateNationalStrategy,
      .enhanceSelfDevelopmentCapacity, .highQualityDevelopment, .commonProsperity]
    (externalFacts := ["是否贯彻新发展理念并在全部五项维度支持民族地区发展。"])

@[legal_model] def art32DimensionsMapping : LegalModel.EnumerationMapping art32Dimensions :=
  art32Dimensions.mapAtoms
    [("全面深化改革开放", .deepenReformAndOpening),
     ("全面融入国家发展战略", .integrateNationalStrategy),
     ("提升自我发展能力", .enhanceSelfDevelopmentCapacity),
     ("高质量发展", .highQualityDevelopment),
     ("共同富裕", .commonProsperity)]

/-- 第32条核验输入。 -/
@[legal_model] structure Art32Facts where
  appliesNewDevPhilosophy : FactStatus
  dimensionSupported : Art32DevDimension → FactStatus

/-- 判定第32条民族地区高质量发展支持是否完备。 -/
@[legal_model] def evalArt32 (f : Art32Facts) : FactStatus :=
  f.appliesNewDevPhilosophy.and (FactStatus.all (art32Dimensions.expected.map f.dimensionSupported))

@[legal_model] def art32Model : LegalModel (Art32Facts → FactStatus) :=
  art32Dimensions.withExpected evalArt32
    (conclusion := "须同时贯彻新发展理念并覆盖全部五项支持民族地区发展维度。")

/-- 全称性质：第32条高质量发展支持三值完整刻画。 -/
theorem art32_high_quality_dev_iff (f : Art32Facts) :
    (art32Model.expected f = .established ↔
      f.appliesNewDevPhilosophy = .established ∧
      (∀ d : Art32DevDimension, f.dimensionSupported d = .established)) ∧
    (art32Model.expected f = .negated ↔
      f.appliesNewDevPhilosophy = .negated ∨
      (∃ d : Art32DevDimension, f.dimensionSupported d = .negated)) := by
  constructor
  · change evalArt32 f = .established ↔ _
    simp only [evalArt32, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art32Dimensions, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hn, hall⟩
      refine ⟨hn, fun d => hall (f.dimensionSupported d) (List.mem_map.mpr ⟨d, ?_, rfl⟩)⟩
      cases d <;> decide
    · rintro ⟨hn, hall⟩
      refine ⟨hn, fun x hx => ?_⟩
      rcases List.mem_map.mp hx with ⟨d, _, rfl⟩
      exact hall d
  · change evalArt32 f = .negated ↔ _
    simp only [evalArt32, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art32Dimensions, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hn | ⟨x, hx, hxn⟩)
      · exact Or.inl hn
      · rcases List.mem_map.mp hx with ⟨d, _, rfl⟩; exact Or.inr ⟨d, hxn⟩
    · rintro (hn | ⟨d, hd⟩)
      · exact Or.inl hn
      · refine Or.inr ⟨f.dimensionSupported d, List.mem_map.mpr ⟨d, ?_, rfl⟩, hd⟩
        cases d <;> decide

/-! ## 第33条：经济社会发展规划政策“三个有利于”合取审查标准 -/

/-- 第33条明列的规划政策制定实施“三个有利于”法定实质审查标准。 -/
@[legal_model, legal_non_action] inductive Art33ConduciveCriterion where
  | forgingCommunityAndBuilding
  | safeguardingUnityAgainstSeparatism
  | improvingLivelihoodAndUnitingHearts
  deriving DecidableEq, Repr

@[legal_model] def art33Criteria : LegalModel (List Art33ConduciveCriterion) :=
  ethnicUnityFamily.literalModel .enacted2026 33 "1"
    "县级以上人民政府及其有关部门制定和实施经济社会发展领域的规划计划、政策措施，应当有利于铸牢中华民族共同体意识、推进中华民族共同体建设，有利于维护国家统一、反对分裂，有利于改善民生、凝聚人心。"
    "第33条对县级以上人民政府及其有关部门制定实施经济社会发展规划计划、政策措施设定“三个有利于”累计实质标准。"
    "主体限定为县级以上人民政府及其有关部门（或中央级国务院及其部门），不适用于乡级政府；三项标准缺一即不合第33条。"
    [.forgingCommunityAndBuilding, .safeguardingUnityAgainstSeparatism,
      .improvingLivelihoodAndUnitingHearts]
    (externalFacts := ["制定主体是否为县级以上人民政府及其有关部门、规划政策是否满足三项有利于标准。"])

@[legal_model] def art33CriteriaMapping : LegalModel.EnumerationMapping art33Criteria :=
  art33Criteria.mapAtoms
    [("有利于铸牢中华民族共同体意识、推进中华民族共同体建设", .forgingCommunityAndBuilding),
     ("有利于维护国家统一、反对分裂", .safeguardingUnityAgainstSeparatism),
     ("有利于改善民生、凝聚人心", .improvingLivelihoodAndUnitingHearts)]

/-- 第33条规划政策审查评估输入。 -/
@[legal_model] structure Art33Facts where
  isCentralGovOrDept : FactStatus
  isLocalGovOrDept : FactStatus
  localLevel : Option Level
  criterionMet : Art33ConduciveCriterion → FactStatus

/-- 判定县级以上人民政府及其有关部门的经济社会发展规划计划与政策措施是否满足“三个有利于”。 -/
@[legal_model] def evalArt33 (f : Art33Facts) : FactStatus :=
  match stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel with
  | .established => FactStatus.all (art33Criteria.expected.map f.criterionMet)
  | .negated | .undetermined => .undetermined

@[legal_model] def art33Model : LegalModel (Art33Facts → FactStatus) :=
  art33Criteria.withExpected evalArt33
    (conclusion := "县级以上人民政府及其有关部门制定实施经济社会发展规划计划和政策措施须同时满足三个有利于标准。")

/-- 全称性质：第33条“三个有利于”合取标准三值完整刻画。 -/
theorem art33_three_conducive_iff (f : Art33Facts) :
    (art33Model.expected f = .established ↔
      stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel = .established ∧
      (∀ c : Art33ConduciveCriterion, f.criterionMet c = .established)) ∧
    (art33Model.expected f = .negated ↔
      stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel = .established ∧
      (∃ c : Art33ConduciveCriterion, f.criterionMet c = .negated)) := by
  constructor
  · change (match stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel with
      | .established => FactStatus.all (art33Criteria.expected.map f.criterionMet)
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.all_eq_established_iff, art33Criteria,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · intro hall c; exact hall (f.criterionMet c) (List.mem_map.mpr ⟨c, by cases c <;> decide, rfl⟩)
      · intro hall x hx; rcases List.mem_map.mp hx with ⟨c, _, rfl⟩; exact hall c
  · change (match stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel with
      | .established => FactStatus.all (art33Criteria.expected.map f.criterionMet)
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : stateDeptOrCountyGov f.isCentralGovOrDept f.isLocalGovOrDept f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAll_eq_negated_iff, art33Criteria,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨c, _, rfl⟩; exact ⟨c, hxn⟩
      · rintro ⟨c, hc⟩; exact ⟨f.criterionMet c, List.mem_map.mpr ⟨c, by cases c <;> decide, rfl⟩, hc⟩

/-- 边界定理：乡级人民政府或层级未查明的地方政府均不落入第33条已确认主体范围，输出保持 `.undetermined`。 -/
theorem art33_below_county_undetermined (cm : Art33ConduciveCriterion → FactStatus) :
    art33Model.expected ⟨.negated, .established, some .belowCounty, cm⟩ = .undetermined ∧
    art33Model.expected ⟨.negated, .established, none, cm⟩ = .undetermined := ⟨rfl, rfl⟩

/-! ## 第34条：区域协调发展、四大国家安全使命与双循环开放格局 -/

/-- 第34条第2款明列民族地区维护的四大国家安全领域。 -/
@[legal_model, legal_non_action] inductive Art34SecurityDomain where
  | borderSecurity
  | resourceAndEnergySecurity
  | foodSecurity
  | ecologicalSecurity
  deriving DecidableEq, Repr

@[legal_model] def art34Securities : LegalModel (List Art34SecurityDomain) :=
  ethnicUnityFamily.literalModel .enacted2026 34 "2"
    "国家支持民族地区结合区域主体功能定位，统筹发展和安全，在维护国家边疆安全、资源能源安全、粮食安全和生态安全等方面担起使命责任、充分发挥作用。"
    "第34条第2款明列国家边疆安全、资源能源安全、粮食安全、生态安全四大安全使命，联动第1款区域协调与对口支援/东西部协作及第3款双循环与“一带一路”。"
    "仅刻画第34条三款区域协作、安全使命与开放格局的结构要素。"
    [.borderSecurity, .resourceAndEnergySecurity, .foodSecurity, .ecologicalSecurity]
    (supporting := [
      .related (ethnicUnityFamily.source .enacted2026 34 "1"
        "国家促进区域协调发展，完善区域一体化发展机制和差别化区域支持政策，健全对口支援、东西部协作等帮扶协作机制。")
        "第34条第1款规定区域一体化、差别化区域支持政策及对口支援、东西部协作机制。",
      .related (ethnicUnityFamily.source .enacted2026 34 "3"
        "国家支持民族地区发挥自身优势，服务构建以国内大循环为主体、国内国际双循环相互促进的新发展格局，深度融入高质量共建“一带一路”。")
        "第34条第3款规定服务新发展格局与高质量共建“一带一路”。"])
    (externalFacts := ["是否落实区域帮扶协作、统筹发展与四大安全使命并融入双循环和一带一路。"])

@[legal_model] def art34SecuritiesMapping : LegalModel.EnumerationMapping art34Securities :=
  art34Securities.mapAtoms
    [("国家边疆安全", .borderSecurity),
     ("资源能源安全", .resourceAndEnergySecurity),
     ("粮食安全", .foodSecurity),
     ("生态安全", .ecologicalSecurity)]

/-- 第34条三款评估输入。 -/
@[legal_model] structure Art34Facts where
  regionalCooperationAndSupport : FactStatus
  securityDomainSupported : Art34SecurityDomain → FactStatus
  dualCirculationAndBriIntegrated : FactStatus

/-- 判定第34条区域协调、安全统筹与开放融入三款要素是否齐备。 -/
@[legal_model] def evalArt34 (f : Art34Facts) : FactStatus :=
  f.regionalCooperationAndSupport.and
    ((FactStatus.all (art34Securities.expected.map f.securityDomainSupported)).and
      f.dualCirculationAndBriIntegrated)

@[legal_model] def art34Model : LegalModel (Art34Facts → FactStatus) :=
  art34Securities.withExpected evalArt34
    (conclusion := "区域协作帮扶、四大安全领域使命担当及融入双循环和一带一路三方面均须落实。")

/-- 全称性质：第34条区域协调与安全发展统筹三值完整刻画。 -/
theorem art34_regional_security_iff (f : Art34Facts) :
    (art34Model.expected f = .established ↔
      f.regionalCooperationAndSupport = .established ∧
      (∀ d : Art34SecurityDomain, f.securityDomainSupported d = .established) ∧
      f.dualCirculationAndBriIntegrated = .established) ∧
    (art34Model.expected f = .negated ↔
      f.regionalCooperationAndSupport = .negated ∨
      (∃ d : Art34SecurityDomain, f.securityDomainSupported d = .negated) ∨
      f.dualCirculationAndBriIntegrated = .negated) := by
  constructor
  · change evalArt34 f = .established ↔ _
    simp only [evalArt34, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art34Securities, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hr, hall, hb⟩
      refine ⟨hr, fun d => hall (f.securityDomainSupported d) (List.mem_map.mpr ⟨d, ?_, rfl⟩), hb⟩
      cases d <;> decide
    · rintro ⟨hr, hall, hb⟩
      refine ⟨hr, fun x hx => ?_, hb⟩
      rcases List.mem_map.mp hx with ⟨d, _, rfl⟩
      exact hall d
  · change evalArt34 f = .negated ↔ _
    simp only [evalArt34, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art34Securities, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hr | ⟨x, hx, hxn⟩ | hb)
      · exact Or.inl hr
      · rcases List.mem_map.mp hx with ⟨d, _, rfl⟩; exact Or.inr (Or.inl ⟨d, hxn⟩)
      · exact Or.inr (Or.inr hb)
    · rintro (hr | ⟨d, hd⟩ | hb)
      · exact Or.inl hr
      · refine Or.inr (Or.inl ⟨f.securityDomainSupported d, List.mem_map.mpr ⟨d, ?_, rfl⟩, hd⟩)
        cases d <;> decide
      · exact Or.inr (Or.inr hb)

/-! ## 第35条：五大基础设施互联互通建设 -/

/-- 第35条明列的五大基础设施领域（原文含“等基础设施建设”兜底）。 -/
@[legal_model, legal_non_action] inductive Art35InfraKind where
  | transport
  | energy
  | waterConservancy
  | information
  | logistics
  | otherInfrastructure
  deriving DecidableEq, Repr

@[legal_model] def art35Infras : LegalModel (List Art35InfraKind) :=
  ethnicUnityFamily.literalModel .enacted2026 35 "1"
    "国务院有关部门和县级以上地方人民政府应当加强交通、能源、水利、信息、物流等基础设施建设，推进民族地区与其他地区之间的互联互通。"
    "国务院有关部门和县级以上地方人民政府须加强交通、能源、水利、信息、物流等基础设施建设以推进互联互通。"
    "主体限定为国务院有关部门和县级以上地方人民政府，不含乡级人民政府。"
    [.transport, .energy, .waterConservancy, .information, .logistics, .otherInfrastructure]
    (externalFacts := ["主体是否为国务院有关部门或县级以上地方人民政府、各基础设施建设与互联互通推进情况。"])

@[legal_model] def art35InfrasMapping : LegalModel.EnumerationMapping art35Infras :=
  art35Infras.mapAtoms
    [("交通", .transport),
     ("能源", .energy),
     ("水利", .waterConservancy),
     ("信息", .information),
     ("物流", .logistics),
     ("等基础设施建设", .otherInfrastructure)]

/-- 第35条评估输入。 -/
@[legal_model] structure Art35Facts where
  isStateCouncilDept : FactStatus
  isLocalGov : FactStatus
  localLevel : Option Level
  infraStrengthened : Art35InfraKind → FactStatus
  interconnectivityPromoted : FactStatus

/-- 判定适格主体是否全面履行第35条五大基础设施互联互通建设职责。 -/
@[legal_model] def evalArt35 (f : Art35Facts) : FactStatus :=
  match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
  | .established =>
    (FactStatus.all (art35Infras.expected.map f.infraStrengthened)).and f.interconnectivityPromoted
  | .negated | .undetermined => .undetermined

@[legal_model] def art35Model : LegalModel (Art35Facts → FactStatus) :=
  art35Infras.withExpected evalArt35
    (conclusion := "国务院有关部门或县级以上地方人民政府须全面推进五大基础设施建设并促进民族地区与其他地区互联互通。")

/-- 全称性质：第35条基础设施互联互通职责三值完整刻画。 -/
theorem art35_infrastructure_iff (f : Art35Facts) :
    (art35Model.expected f = .established ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      (∀ k : Art35InfraKind, f.infraStrengthened k = .established) ∧
      f.interconnectivityPromoted = .established) ∧
    (art35Model.expected f = .negated ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      ((∃ k : Art35InfraKind, f.infraStrengthened k = .negated) ∨
        f.interconnectivityPromoted = .negated)) := by
  constructor
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art35Infras.expected.map f.infraStrengthened)).and f.interconnectivityPromoted
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art35Infras, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hall, hi⟩
        refine ⟨fun k => hall (f.infraStrengthened k) (List.mem_map.mpr ⟨k, ?_, rfl⟩), hi⟩
        cases k <;> decide
      · rintro ⟨hall, hi⟩
        refine ⟨fun x hx => ?_, hi⟩
        rcases List.mem_map.mp hx with ⟨k, _, rfl⟩
        exact hall k
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art35Infras.expected.map f.infraStrengthened)).and f.interconnectivityPromoted
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art35Infras, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (⟨x, hx, hxn⟩ | hi)
        · rcases List.mem_map.mp hx with ⟨k, _, rfl⟩; exact Or.inl ⟨k, hxn⟩
        · exact Or.inr hi
      · rintro (⟨k, hk⟩ | hi)
        · refine Or.inl ⟨f.infraStrengthened k, List.mem_map.mpr ⟨k, ?_, rfl⟩, hk⟩
          cases k <;> decide
        · exact Or.inr hi

/-! ## 第36条：现代化产业体系与民族地区特色优势产业 -/

/-- 第36条第2款明列的六类民族地区特色优势产业（含“等特色优势产业”兜底）。 -/
@[legal_model, legal_non_action] inductive Art36SpecialtyIndustry where
  | agriForestryLivestockFishery
  | agroFoodProcessing
  | textile
  | cultureAndTourism
  | traditionalCrafts
  | traditionalMedicine
  | otherSpecialtyIndustry
  deriving DecidableEq, Repr

@[legal_model] def art36Industries : LegalModel (List Art36SpecialtyIndustry) :=
  ethnicUnityFamily.literalModel .enacted2026 36 "2"
    "国务院有关部门和县级以上地方人民政府应当支持民族地区立足资源禀赋并利用现代科学技术，发展农林牧渔业、农副食品加工业、纺织业、文化旅游业，以及传统工艺、传统医药等特色优势产业，发展壮大新型农村集体经济，推进乡村全面振兴和城乡融合发展。"
    "第36条第2款明列六类特色优势产业及开放兜底，要求国务院有关部门和县级以上地方人民政府结合现代科技予以支持并推进乡村振兴与城乡融合。"
    "联动第36条第1款现代化产业体系、新质生产力与全国统一大市场建设。"
    [.agriForestryLivestockFishery, .agroFoodProcessing, .textile,
      .cultureAndTourism, .traditionalCrafts, .traditionalMedicine, .otherSpecialtyIndustry]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 36 "1"
        "国家建设现代化产业体系，因地制宜发展新质生产力，有序推进区域间的产业合作和利益共享机制建设，支持民族地区在优化区域产业链和供应链布局、推进全国统一大市场建设中充分发挥作用。")
      "第36条第1款规定现代化产业体系、新质生产力与全国统一大市场协作。"])
    (externalFacts := ["主体适格性、特色优势产业支持情况及新型农村集体经济与乡村振兴城乡融合推进情况。"])

@[legal_model] def art36IndustriesMapping : LegalModel.EnumerationMapping art36Industries :=
  art36Industries.mapAtoms
    [("农林牧渔业", .agriForestryLivestockFishery),
     ("农副食品加工业", .agroFoodProcessing),
     ("纺织业", .textile),
     ("文化旅游业", .cultureAndTourism),
     ("传统工艺", .traditionalCrafts),
     ("传统医药", .traditionalMedicine),
     ("等特色优势产业", .otherSpecialtyIndustry)]

/-- 第36条第2款评估输入。 -/
@[legal_model] structure Art36Facts where
  isStateCouncilDept : FactStatus
  isLocalGov : FactStatus
  localLevel : Option Level
  industry : Art36SpecialtyIndustry
  supportsIndustryWithTech : FactStatus
  advancesRuralRevitalizationAndIntegration : FactStatus

/-- 判定适格主体是否履行第36条第2款特色优势产业与乡村振兴支持义务。 -/
@[legal_model] def evalArt36 (f : Art36Facts) : FactStatus :=
  match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
  | .established => f.supportsIndustryWithTech.and f.advancesRuralRevitalizationAndIntegration
  | .negated | .undetermined => .undetermined

@[legal_model] def art36Model : LegalModel (Art36Facts → FactStatus) :=
  art36Industries.withExpected evalArt36
    (conclusion := "国务院有关部门或县级以上地方人民政府须同时支持特色优势产业发展并推进新型农村集体经济、乡村全面振兴与城乡融合。")

/-- 全称性质：第36条特色优势产业支持义务三值完整刻画。 -/
theorem art36_specialty_industry_iff (f : Art36Facts) :
    (art36Model.expected f = .established ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      f.supportsIndustryWithTech = .established ∧
      f.advancesRuralRevitalizationAndIntegration = .established) ∧
    (art36Model.expected f = .negated ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      (f.supportsIndustryWithTech = .negated ∨
        f.advancesRuralRevitalizationAndIntegration = .negated)) := by
  constructor
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established => f.supportsIndustryWithTech.and f.advancesRuralRevitalizationAndIntegration
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel <;>
      simp [FactStatus.and_eq_established_iff]
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established => f.supportsIndustryWithTech.and f.advancesRuralRevitalizationAndIntegration
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel <;>
      simp [factAnd_eq_negated_iff]

/-! ## 第37条：就业、教育、医疗等基本公共服务均衡可及 -/

/-- 第37条明列的三类公共服务资源领域（原文含“等方面公共服务资源”兜底）。 -/
@[legal_model, legal_non_action] inductive Art37PublicServiceField where
  | employment
  | education
  | healthcare
  | otherPublicService
  deriving DecidableEq, Repr

@[legal_model] def art37Services : LegalModel (List Art37PublicServiceField) :=
  ethnicUnityFamily.literalModel .enacted2026 37 "1"
    "国务院有关部门和县级以上地方人民政府应当推动就业、教育、医疗等方面公共服务资源的合理配置，增强基本公共服务均衡性和可及性，促进民族地区各级各类教育协调发展，提高民族地区公共服务保障能力。"
    "国务院有关部门和县级以上地方人民政府须推动就业、教育、医疗等公共服务资源合理配置并增强基本公共服务均衡性和可及性。"
    "主体限定为国务院有关部门和县级以上地方人民政府。"
    [.employment, .education, .healthcare, .otherPublicService]
    (externalFacts := ["主体适格性、三类公共服务资源配置情况及均衡可及与教育协调发展成效。"])

@[legal_model] def art37ServicesMapping : LegalModel.EnumerationMapping art37Services :=
  art37Services.mapAtoms
    [("就业", .employment),
     ("教育", .education),
     ("医疗", .healthcare),
     ("等方面公共服务资源", .otherPublicService)]

/-- 第37条核验输入。 -/
@[legal_model] structure Art37Facts where
  isStateCouncilDept : FactStatus
  isLocalGov : FactStatus
  localLevel : Option Level
  serviceAllocated : Art37PublicServiceField → FactStatus
  enhancesBalanceAndAccessibility : FactStatus

/-- 判定适格主体是否全面履行第37条公共服务资源合理配置与均衡可及职责。 -/
@[legal_model] def evalArt37 (f : Art37Facts) : FactStatus :=
  match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
  | .established =>
    (FactStatus.all (art37Services.expected.map f.serviceAllocated)).and f.enhancesBalanceAndAccessibility
  | .negated | .undetermined => .undetermined

@[legal_model] def art37Model : LegalModel (Art37Facts → FactStatus) :=
  art37Services.withExpected evalArt37
    (conclusion := "须推动就业、教育、医疗等公共服务资源合理配置并增强基本公共服务均衡性和可及性。")

/-- 全称性质：第37条公共服务均衡可及职责三值完整刻画。 -/
theorem art37_public_service_iff (f : Art37Facts) :
    (art37Model.expected f = .established ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      (∀ s : Art37PublicServiceField, f.serviceAllocated s = .established) ∧
      f.enhancesBalanceAndAccessibility = .established) ∧
    (art37Model.expected f = .negated ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      ((∃ s : Art37PublicServiceField, f.serviceAllocated s = .negated) ∨
        f.enhancesBalanceAndAccessibility = .negated)) := by
  constructor
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art37Services.expected.map f.serviceAllocated)).and f.enhancesBalanceAndAccessibility
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art37Services, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hall, he⟩
        refine ⟨fun s => hall (f.serviceAllocated s) (List.mem_map.mpr ⟨s, ?_, rfl⟩), he⟩
        cases s <;> decide
      · rintro ⟨hall, he⟩
        refine ⟨fun x hx => ?_, he⟩
        rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
        exact hall s
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art37Services.expected.map f.serviceAllocated)).and f.enhancesBalanceAndAccessibility
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art37Services, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (⟨x, hx, hxn⟩ | he)
        · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inl ⟨s, hxn⟩
        · exact Or.inr he
      · rintro (⟨s, hs⟩ | he)
        · refine Or.inl ⟨f.serviceAllocated s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
          cases s <;> decide
        · exact Or.inr he

/-! ## 第38条：三类空间布局优化与生态环境保护 -/

/-- 第38条明列的统筹优化三类空间布局（原文含“等各类空间布局”兜底）。 -/
@[legal_model, legal_non_action] inductive Art38SpatialType where
  | agricultural
  | ecological
  | urban
  | otherSpatialType
  deriving DecidableEq, Repr

@[legal_model] def art38Spaces : LegalModel (List Art38SpatialType) :=
  ethnicUnityFamily.literalModel .enacted2026 38 "1"
    "国务院有关部门和县级以上地方人民政府应当统筹优化农业、生态、城镇等各类空间布局，加强民族地区的生态环境保护和自然资源的可持续利用，引导各族群众共同维护中华民族永续发展的生态空间。"
    "国务院有关部门和县级以上地方人民政府须统筹优化农业、生态、城镇等空间布局，并加强民族地区生态环境保护与自然资源可持续利用。"
    "主体限定为国务院有关部门和县级以上地方人民政府。"
    [.agricultural, .ecological, .urban, .otherSpatialType]
    (externalFacts := ["主体适格性、三类空间布局统筹优化情况及生态保护与资源可持续利用情况。"])

@[legal_model] def art38SpacesMapping : LegalModel.EnumerationMapping art38Spaces :=
  art38Spaces.mapAtoms
    [("农业", .agricultural),
     ("生态", .ecological),
     ("城镇", .urban),
     ("等各类空间布局", .otherSpatialType)]

/-- 第38条核验输入。 -/
@[legal_model] structure Art38Facts where
  isStateCouncilDept : FactStatus
  isLocalGov : FactStatus
  localLevel : Option Level
  spaceOptimized : Art38SpatialType → FactStatus
  ecoProtectionAndSustainableResources : FactStatus

/-- 判定适格主体是否履行第38条空间布局优化与生态保护职责。 -/
@[legal_model] def evalArt38 (f : Art38Facts) : FactStatus :=
  match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
  | .established =>
    (FactStatus.all (art38Spaces.expected.map f.spaceOptimized)).and f.ecoProtectionAndSustainableResources
  | .negated | .undetermined => .undetermined

@[legal_model] def art38Model : LegalModel (Art38Facts → FactStatus) :=
  art38Spaces.withExpected evalArt38
    (conclusion := "须统筹优化农业、生态、城镇等空间布局，并落实民族地区生态环境保护与自然资源可持续利用。")

/-- 全称性质：第38条空间布局优化与生态保护职责三值完整刻画。 -/
theorem art38_spatial_ecology_iff (f : Art38Facts) :
    (art38Model.expected f = .established ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      (∀ s : Art38SpatialType, f.spaceOptimized s = .established) ∧
      f.ecoProtectionAndSustainableResources = .established) ∧
    (art38Model.expected f = .negated ↔
      stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel = .established ∧
      ((∃ s : Art38SpatialType, f.spaceOptimized s = .negated) ∨
        f.ecoProtectionAndSustainableResources = .negated)) := by
  constructor
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art38Spaces.expected.map f.spaceOptimized)).and f.ecoProtectionAndSustainableResources
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art38Spaces, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hall, he⟩
        refine ⟨fun s => hall (f.spaceOptimized s) (List.mem_map.mpr ⟨s, ?_, rfl⟩), he⟩
        cases s <;> decide
      · rintro ⟨hall, he⟩
        refine ⟨fun x hx => ?_, he⟩
        rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
        exact hall s
  · change (match stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
      | .established =>
        (FactStatus.all (art38Spaces.expected.map f.spaceOptimized)).and f.ecoProtectionAndSustainableResources
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : stateDeptOrCountyGov f.isStateCouncilDept f.isLocalGov f.localLevel with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art38Spaces, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (⟨x, hx, hxn⟩ | he)
        · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inl ⟨s, hxn⟩
        · exact Or.inr he
      · rintro (⟨s, hs⟩ | he)
        · refine Or.inl ⟨f.spaceOptimized s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
          cases s <;> decide
        · exact Or.inr he

/-! ## 第39条：边境地区兴边富民稳边固边与沿边开放合作 -/

/-- 第39条第2款明列的沿边开发开放三类具体经贸合作形态。 -/
@[legal_model, legal_non_action] inductive Art39BorderEconomyMode where
  | borderTrade
  | borderTourism
  | crossBorderEconomicCooperation
  deriving DecidableEq, Repr

@[legal_model] def art39Modes : LegalModel (List Art39BorderEconomyMode) :=
  ethnicUnityFamily.literalModel .enacted2026 39 "2"
    "国务院有关部门和边境地区县级以上地方人民政府应当加强沿边城镇体系建设，健全开发开放政策，推进开发开放平台和产业平台设施建设，增强产业支撑能力，支持边境贸易，发展边境旅游，鼓励跨境经济合作。"
    "第39条第1—2款将地方政府主体严格限定为“边境地区县级以上地方人民政府”（与国务院有关部门并列），统筹推进兴边富民稳边固边与边境贸易、边境旅游、跨境经济合作。"
    "非边境地区的县级以上地方人民政府不落入第39条边境地区专属职责主体范围。"
    [.borderTrade, .borderTourism, .crossBorderEconomicCooperation]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 39 "1"
        "国务院有关部门和边境地区县级以上地方人民政府应当统筹推进兴边富民、稳边固边，鼓励支援边境地区建设，推进基础设施和公共服务设施建设，改善边境村落人居环境和生产生活条件。")
      "第39条第1款规定兴边富民、稳边固边、边境基础设施公共服务及边境村落人居环境改善。"])
    (externalFacts := ["主体是否为国务院有关部门，或同时属于边境地区且层级在县级以上的地方人民政府，以及两款兴边开放措施落实情况。"])

@[legal_model] def art39ModesMapping : LegalModel.EnumerationMapping art39Modes :=
  art39Modes.mapAtoms
    [("边境贸易", .borderTrade),
     ("边境旅游", .borderTourism),
     ("跨境经济合作", .crossBorderEconomicCooperation)]

/-- 第39条双款评估输入。 -/
@[legal_model] structure Art39Facts where
  isStateCouncilDept : FactStatus
  isLocalGov : FactStatus
  isBorderArea : FactStatus
  localLevel : Option Level
  prosperBorderAndVillageLiving : FactStatus
  borderTownsAndOpenPlatforms : FactStatus
  economyModeSupported : Art39BorderEconomyMode → FactStatus

/-- 判定主体是否适格（国务院有关部门，或同时满足边境地区与县级以上的地方人民政府）并履行第39条两款职责。 -/
@[legal_model] def evalArt39 (f : Art39Facts) : FactStatus :=
  let competent := f.isStateCouncilDept.or
    (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel)))
  match competent with
  | .established =>
    f.prosperBorderAndVillageLiving.and
      (f.borderTownsAndOpenPlatforms.and (FactStatus.all (art39Modes.expected.map f.economyModeSupported)))
  | .negated | .undetermined => .undetermined

@[legal_model] def art39Model : LegalModel (Art39Facts → FactStatus) :=
  art39Modes.withExpected evalArt39
    (conclusion := "地方政府适用第39条须同时满足“边境地区”与“县级以上”双重要件，并全面落实兴边富民稳边固边及沿边开放三类经贸合作。")

/-- 全称性质：第39条边境地区兴边富民与沿边开放职责三值完整刻画。 -/
theorem art39_border_development_iff (f : Art39Facts) :
    (art39Model.expected f = .established ↔
      (f.isStateCouncilDept = .established ∨
        (f.isLocalGov = .established ∧ f.isBorderArea = .established ∧
          atLeastCounty f.localLevel = .established)) ∧
      f.prosperBorderAndVillageLiving = .established ∧
      f.borderTownsAndOpenPlatforms = .established ∧
      (∀ m : Art39BorderEconomyMode, f.economyModeSupported m = .established)) ∧
    (art39Model.expected f = .negated ↔
      (f.isStateCouncilDept = .established ∨
        (f.isLocalGov = .established ∧ f.isBorderArea = .established ∧
          atLeastCounty f.localLevel = .established)) ∧
      (f.prosperBorderAndVillageLiving = .negated ∨
        f.borderTownsAndOpenPlatforms = .negated ∨
        (∃ m : Art39BorderEconomyMode, f.economyModeSupported m = .negated))) := by
  have hcomp_iff :
      f.isStateCouncilDept.or (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel))) = .established ↔
      (f.isStateCouncilDept = .established ∨
        (f.isLocalGov = .established ∧ f.isBorderArea = .established ∧
          atLeastCounty f.localLevel = .established)) := by
    simp [factOr_eq_established_iff, FactStatus.and_eq_established_iff]
  constructor
  · change (match f.isStateCouncilDept.or
        (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel))) with
      | .established =>
        f.prosperBorderAndVillageLiving.and
          (f.borderTownsAndOpenPlatforms.and (FactStatus.all (art39Modes.expected.map f.economyModeSupported)))
      | .negated | .undetermined => .undetermined) = .established ↔ _
    rw [← hcomp_iff]
    cases hc : f.isStateCouncilDept.or
        (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel))) with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art39Modes, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hp, ht, hall⟩
        refine ⟨hp, ht, fun m => hall (f.economyModeSupported m) (List.mem_map.mpr ⟨m, ?_, rfl⟩)⟩
        cases m <;> decide
      · rintro ⟨hp, ht, hall⟩
        refine ⟨hp, ht, fun x hx => ?_⟩
        rcases List.mem_map.mp hx with ⟨m, _, rfl⟩
        exact hall m
  · change (match f.isStateCouncilDept.or
        (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel))) with
      | .established =>
        f.prosperBorderAndVillageLiving.and
          (f.borderTownsAndOpenPlatforms.and (FactStatus.all (art39Modes.expected.map f.economyModeSupported)))
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    rw [← hcomp_iff]
    cases hc : f.isStateCouncilDept.or
        (f.isLocalGov.and (f.isBorderArea.and (atLeastCounty f.localLevel))) with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art39Modes, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (hp | ht | ⟨x, hx, hxn⟩)
        · exact Or.inl hp
        · exact Or.inr (Or.inl ht)
        · rcases List.mem_map.mp hx with ⟨m, _, rfl⟩; exact Or.inr (Or.inr ⟨m, hxn⟩)
      · rintro (hp | ht | ⟨m, hm⟩)
        · exact Or.inl hp
        · exact Or.inr (Or.inl ht)
        · refine Or.inr (Or.inr ⟨f.economyModeSupported m, List.mem_map.mpr ⟨m, ?_, rfl⟩, hm⟩)
          cases m <;> decide

/-- 地域边界定理：非边境地区或边境属性未查明的县级以上地方人民政府均不触发第39条边境专属义务（输出保持 `.undetermined`）。 -/
theorem art39_non_border_county_gov_not_in_scope
    (p t : FactStatus) (em : Art39BorderEconomyMode → FactStatus) :
    art39Model.expected ⟨.negated, .established, .negated, some .county, p, t, em⟩ = .undetermined ∧
    art39Model.expected ⟨.negated, .established, .undetermined, some .county, p, t, em⟩ = .undetermined := ⟨rfl, rfl⟩

/-! ## 第40条：培育时代新风新貌与禁止干涉公民婚姻自由 -/

/-- 第40条第2款明列禁止作为干涉婚姻自由事由的三类因素及“等”开放兜底。 -/
@[legal_model, legal_non_action] inductive Art40ProhibitedPretext where
  | ethnicIdentity
  | customsAndHabits
  | religiousBelief
  | otherProhibitedReason
  deriving DecidableEq, Repr

@[legal_model] def art40Pretexts : LegalModel (List Art40ProhibitedPretext) :=
  ethnicUnityFamily.literalModel .enacted2026 40 "2"
    "国家保护公民婚姻自由。任何组织和个人不得以民族身份、风俗习惯、宗教信仰等为由干涉婚姻自由。"
    "第40条第2款确立公民婚姻自由受国家保护，禁止任何组织和个人以民族身份、风俗习惯、宗教信仰等为由干涉婚姻自由。"
    "义务主体为“任何组织和个人”；联动第1款移风易俗、婚丧嫁娶遵守法律法规与公序良俗引导；具体违法处置衔接第58条及民法典、刑法。"
    [.ethnicIdentity, .customsAndHabits, .religiousBelief, .otherProhibitedReason]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 40 "1"
        "国家加强时代新风新貌的培育，推进公民道德建设，开展群众性法治宣传教育和科学技术普及，推动移风易俗，倡导文明进步的新风尚，引导各族群众在生活交往、婚丧嫁娶等活动中自觉遵守法律法规、遵循公序良俗。")
      "第40条第1款规定培育时代新风新貌与婚丧嫁娶等活动遵守法律法规、公序良俗。"])
    (externalFacts := ["是否存在干涉公民婚姻自由的行为，以及该干涉是否以民族身份、风俗习惯、宗教信仰等为由。"])

@[legal_model] def art40PretextsMapping : LegalModel.EnumerationMapping art40Pretexts :=
  art40Pretexts.mapAtoms
    [("民族身份", .ethnicIdentity),
     ("风俗习惯", .customsAndHabits),
     ("宗教信仰", .religiousBelief),
     ("等为由", .otherProhibitedReason)]

/-- 第40条第2款前句国家保护公民婚姻自由原则条款标识。 -/
@[legal_model, legal_non_action] inductive Art40MarriageProtection where
  | stateProtectsMarriageFreedom
  deriving DecidableEq, Repr

@[legal_model] def art40ProtectionClause : LegalModel (List Art40MarriageProtection) :=
  art40Pretexts.withExpected [.stateProtectsMarriageFreedom]
    (conclusion := "第40条第2款前句确立国家保护公民婚姻自由的原则。")

@[legal_model] def art40ProtectionMapping : LegalModel.EnumerationMapping art40ProtectionClause :=
  art40ProtectionClause.mapSingle "国家保护公民婚姻自由"

/-- 第40条第2款婚姻自由禁令评估输入。 -/
@[legal_model] structure Art40P2Facts where
  interferesWithMarriageFreedom : FactStatus
  basedOnPretext : Art40ProhibitedPretext → FactStatus

/-- 判定任何组织或个人是否违反第40条第2款禁止干涉婚姻自由条款：须同时存在干涉婚姻自由行为且以所列事由之一为由。 -/
@[legal_model] def evalArt40P2 (f : Art40P2Facts) : FactStatus :=
  f.interferesWithMarriageFreedom.and (factAny (art40Pretexts.expected.map f.basedOnPretext))

@[legal_model] def art40P2Model : LegalModel (Art40P2Facts → FactStatus) :=
  art40Pretexts.withExpected evalArt40P2
    (conclusion := "实施干涉婚姻自由行为且以民族身份、风俗习惯、宗教信仰等任一事由为根据时，构成违反第40条第2款。")

/-- 全称性质：违反第40条第2款婚姻自由禁令的三值完整刻画。 -/
theorem art40_marriage_interference_iff (f : Art40P2Facts) :
    (art40P2Model.expected f = .established ↔
      f.interferesWithMarriageFreedom = .established ∧
      (∃ r : Art40ProhibitedPretext, f.basedOnPretext r = .established)) ∧
    (art40P2Model.expected f = .negated ↔
      f.interferesWithMarriageFreedom = .negated ∨
      (∀ r : Art40ProhibitedPretext, f.basedOnPretext r = .negated)) := by
  constructor
  · change evalArt40P2 f = .established ↔ _
    simp only [evalArt40P2, FactStatus.and_eq_established_iff, factAny_eq_established_iff,
      art40Pretexts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hi, ⟨x, hx, hxe⟩⟩
      rcases List.mem_map.mp hx with ⟨r, _, rfl⟩
      exact ⟨hi, r, hxe⟩
    · rintro ⟨hi, r, hr⟩
      refine ⟨hi, f.basedOnPretext r, List.mem_map.mpr ⟨r, ?_, rfl⟩, hr⟩
      cases r <;> decide
  · change evalArt40P2 f = .negated ↔ _
    simp only [evalArt40P2, factAnd_eq_negated_iff, factAny_eq_negated_iff,
      art40Pretexts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hi | hall)
      · exact Or.inl hi
      · refine Or.inr (fun r => hall (f.basedOnPretext r) (List.mem_map.mpr ⟨r, ?_, rfl⟩))
        cases r <;> decide
    · rintro (hi | hall)
      · exact Or.inl hi
      · refine Or.inr (fun x hx => ?_)
        rcases List.mem_map.mp hx with ⟨r, _, rfl⟩
        exact hall r

/-! ## 匿名回归检验 -/

example : art27Model.expected ⟨.established, .established, .established, .school, .studyTour, .established⟩ = .established := by decide
example : art28Model.expected ⟨.established, fun _ => .established, .established⟩ = .established := by decide
example : art29Model.expected ⟨.established, .established, .museum, .established, .folkCulture, .established⟩ = .established := by decide
example : art30P2Model.expected ⟨.established, some .county, .established, .established, .established, .established⟩ = .established := by decide
example : art30P2Model.expected ⟨.established, some .belowCounty, .established, .established, .established, .established⟩ = .undetermined := by decide
example : art32Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art33Model.expected ⟨.negated, .established, some .aboveCounty, fun _ => .established⟩ = .established := by decide
example : art34Model.expected ⟨.established, fun _ => .established, .established⟩ = .established := by decide
example : art35Model.expected ⟨.established, .negated, none, fun _ => .established, .established⟩ = .established := by decide
example : art36Model.expected ⟨.established, .negated, none, .traditionalMedicine, .established, .established⟩ = .established := by decide
example : art37Model.expected ⟨.negated, .established, some .county, fun _ => .established, .established⟩ = .established := by decide
example : art38Model.expected ⟨.negated, .established, some .county, fun _ => .established, .established⟩ = .established := by decide
example : art39Model.expected ⟨.negated, .established, .established, some .county, .established, .established, fun _ => .established⟩ = .established := by decide
example : art40P2Model.expected ⟨.established, fun | .customsAndHabits => .established | _ => .negated⟩ = .established := by decide
example : art40P2Model.expected ⟨.established, fun | .religiousBelief => .undetermined | _ => .negated⟩ = .undetermined := by decide

end CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity
