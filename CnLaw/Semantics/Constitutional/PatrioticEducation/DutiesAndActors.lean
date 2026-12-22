import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitutional.PatrioticEducation.ProhibitionsAndLiability

/-!
# 《中华人民共和国爱国主义教育法》职责任务建模（第11至23条）

全国目录编号 `cn_02_053`，2023年10月24日通过，2024年1月1日起施行（版别日 `2024-01-01`）。
引文逐字核对自固定镜像 `lexifina/china-law@8cfb75cf/法律/爱国主义教育法`。

## 已建模条款与阅读导航
1. **第11条（中央主管部门与中央国家机关职责）**：区分中央爱国主义教育主管部门的全国指导、监督与统筹协调职责（第1款）与中央和国家机关各部门“在各自职责范围内”的组织开展职责（第2款）。
2. **第12条（地方分级部门与军队武警）**：区分地方主管部门本地区统筹（第1款）、县级以上教育行政部门与六类明列行业部门及其他有关部门（第2款，不含乡级），以及解放军和武警部队适用“本法 + 中央军委有关规定”双依据并面向社会开展教育（第3款）。
3. **第13条（十一类明列群团组织与其他群团组织）**：明列工会等十一类群团组织并保留“其他群团组织”开放项，限定“面向所联系的领域和群体”。
4. **第14条（法治宣传、国家安全与国防教育）**：刻画三类教育与增强意识、引导履行宪法义务的传导关系。
5. **第15条（国民教育体系与学校/其他教育机构分化）**：第1款“办好、讲好思想政治理论课、融入各类学科和教材”限定于各级各类学校；第2款课程联动机制与分龄教学扩展至“各级各类学校和其他教育机构”。
6. **第16条（学校课堂与校外实践结合）**：课堂教学、课外实践体验、校园文化、基地参观与校外实践合取要求。
7. **第17条（未成年人父母或其他监护人家庭教育职责）**：三项监护人义务，并明确其自然人/非单位属性（与第39条部门单位处分轨道的跨条对照见文末反隐藏边界定理）。
8. **第18条（国家机关公职人员教育与模范带头作用）**：公职人员忠于国家、维护统一团结与国家安全荣誉利益要求。
9. **第19条（企事业单位一般计划与五类专业事业单位增强职责）**：第1款适用于所有企事业单位；第2款“科学家精神和专业精神”针对教育、科技、文化、卫生、体育等事业单位。
10. **第20条（基层政府与基层群众性自治组织）**：市民公约、村规民约融入与群众性文体活动支持。
11. **第21条（行业协会商会等社会团体）**：章程规范融入、会员培育及公众人物示范作用。
12. **第22条（宗教界：国家鼓励与支持模态）**：严格区分“国家鼓励和支持”的倡导支持模态与第15至21条“应当”强制义务模态，不将倡导支持静默升格为强制处分前提。
13. **第23条（港澳同胞、台湾同胞与海外侨胞三类分款安排）**：逐款刻画“一国两制”实践教育、推进祖国统一与依法保护台湾同胞权益反对“台独”、海外侨胞交流与权益保障服务。

## 共用计算口径与模型边界
- 行政层级统一采用 `AdminTier`（中央 / 省级 / 市级 / 县级 / 乡级），明确区分“县级以上”与“基层/乡级”。
- 本模块忠实区分强制性规范（“应当”）与鼓励支持性规范（“国家鼓励和支持”），避免把立法留白误判为不履职违责。
-/

namespace CnLaw.Semantics.Constitutional.PatrioticEducation.DutiesAndActors

open CnLaw CnLaw.Organization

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

/-- 行政层级（仅用于刻画本法“中央”“地方”“县级以上”“基层”各条职权分级）。 -/
@[legal_model, legal_non_action] inductive AdminTier where
  | central
  | provincial
  | municipal
  | county
  | township
  deriving DecidableEq, Repr

/-- 本法各条涉及的行政层级全集映射：中央（第11条）、地方各级（第12条）、县级以上（第12条第2款）、基层（第20条）。 -/
@[legal_model] def adminTierListModel : LegalModel (List AdminTier) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 12, "2"⟩, "县级以上地方人民政府教育行政部门应当加强对学校爱国主义教育的组织、协调、指导和监督。县级以上地方文化和旅游、新闻出版、广播电视、电影、网信、文物等部门和其他有关部门应当在各自职责范围内，开展爱国主义教育工作。"⟩
    "整合第11、12、20条中的中央、省级、市级、县级、基层（乡级）五级行政层级用于精确划定各条职权边界。"
    "市级、省级与县级共同构成“县级以上地方”；乡级属第20条“基层人民政府”层级，不落入“县级以上”。"
    [.central, .provincial, .municipal, .county, .township]
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 11, "1"⟩, "中央爱国主义教育主管部门负责全国爱国主义教育工作的指导、监督和统筹协调。"⟩ "中央层级。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 20, "1"⟩, "基层人民政府和基层群众性自治组织应当把爱国主义教育融入社会主义精神文明建设活动，在市民公约、村规民约中体现爱国主义精神，鼓励和支持开展以爱国主义为主题的群众性文化、体育等活动。"⟩ "基层（乡级）层级。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 24, "1"⟩, "中央和省级爱国主义教育主管部门应当加强对爱国主义教育工作的统筹，指导推动有关部门和单位创新爱国主义教育方式，充分利用各类爱国主义教育资源和平台载体，推进爱国主义教育有效实施。"⟩ "省级层级。"
    ])

@[legal_model] def adminTierMapping : LegalModel.EnumerationMapping adminTierListModel :=
  adminTierListModel.mapEntries
    [("中央", [.central]),
     ("省级", [.provincial]),
     ("县级以上地方", [.municipal, .county]),
     ("基层人民政府", [.township])]

@[legal_auxiliary "判断给定行政层级是否属于“县级以上地方”（省级、市级、县级，不含中央与乡级）"]
def isCountyOrAboveLocal : AdminTier → Bool
  | .provincial | .municipal | .county => true
  | .central | .township => false

@[legal_auxiliary "判断给定行政层级是否属于“县级以上”（含中央、省级、市级、县级，不含乡级）"]
def isCountyOrAbove : AdminTier → Bool
  | .central | .provincial | .municipal | .county => true
  | .township => false

/-- 独立刻画“县级以上地方”与“县级以上”层级判定函数：防止将 `.county` 误移至假分支后逃过下游充要定理。 -/
theorem admin_tier_county_thresholds (t : AdminTier) :
    (isCountyOrAboveLocal t = true ↔ t = .provincial ∨ t = .municipal ∨ t = .county) ∧
    (isCountyOrAboveLocal t = false ↔ t = .central ∨ t = .township) ∧
    (isCountyOrAbove t = true ↔ t = .central ∨ t = .provincial ∨ t = .municipal ∨ t = .county) ∧
    (isCountyOrAbove t = false ↔ t = .township) := by
  cases t <;> decide

/-! ## 第11条：中央主管部门与中央和国家机关各部门 -/

/-- 第11条中央层面两类主体的职责核验输入。 -/
@[legal_model] structure Art11CentralFacts where
  isCentralCompetentDept : FactStatus
  providesGuidanceSupervisionCoordination : FactStatus
  isCentralStateOrganDept : FactStatus
  withinStatutoryRemit : FactStatus
  organizesEducation : FactStatus
  deriving DecidableEq, Repr

/-- 第11条规则：返回 `(第1款中央主管部门全国统筹履职, 第2款中央国家机关各部门职责范围内组织开展)`。 -/
@[legal_model] def art11CentralDutyModel : LegalModel (Art11CentralFacts → FactStatus × FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 11, "1"⟩, "中央爱国主义教育主管部门负责全国爱国主义教育工作的指导、监督和统筹协调。"⟩
    "第1款赋予中央爱国主义教育主管部门全国统筹职能；第2款要求中央和国家机关各部门严格在各自职责范围内组织开展。"
    "中央国家机关部门超出各自职责范围不触发第11条第2款职权，亦不得越权履职。"
    (fun f =>
      (f.isCentralCompetentDept.and f.providesGuidanceSupervisionCoordination,
       FactStatus.all [f.isCentralStateOrganDept, f.withinStatutoryRemit, f.organizesEducation]))
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 11, "2"⟩, "中央和国家机关各部门在各自职责范围内，组织开展爱国主义教育工作。"⟩ "第11条第2款限定于各自职责范围内。"
    ])
    (externalFacts := ["主体是否属中央主管部门或中央国家机关部门、是否在各自职责范围内及履职事实。"])

/-- 第11条两款全称三态核验边界：第1款中央主管部门统筹与第2款“在各自职责范围内”的成立与否定条件完整锁定未决状态。 -/
theorem art11_central_remit_boundary (f : Art11CentralFacts) :
    ((art11CentralDutyModel.expected f).1 = .established ↔
      f.isCentralCompetentDept = .established ∧
      f.providesGuidanceSupervisionCoordination = .established) ∧
    ((art11CentralDutyModel.expected f).1 = .negated ↔
      f.isCentralCompetentDept = .negated ∨
      f.providesGuidanceSupervisionCoordination = .negated) ∧
    ((art11CentralDutyModel.expected f).2 = .established ↔
      f.isCentralStateOrganDept = .established ∧
      f.withinStatutoryRemit = .established ∧
      f.organizesEducation = .established) ∧
    ((art11CentralDutyModel.expected f).2 = .negated ↔
      f.isCentralStateOrganDept = .negated ∨
      f.withinStatutoryRemit = .negated ∨
      f.organizesEducation = .negated) := by
  refine ⟨FactStatus.and_eq_established_iff _ _, and_negated_iff _ _, ?_, ?_⟩
  · simp [art11CentralDutyModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art11CentralDutyModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第12条：地方主管部门、县级以上行业部门与军队武警 -/

/-- 第12条第2款明列的六类县级以上地方行业部门（另含开放项“其他有关部门”）。 -/
@[legal_model, legal_non_action] inductive LocalSectorDept where
  | cultureTourism
  | pressPublication
  | radioTelevision
  | film
  | cyberspace
  | culturalRelics
  | otherRelevantDept
  deriving DecidableEq, Repr

/-- 第12条第2款明列六类部门加开放兜底清单。 -/
@[legal_model] def art12LocalSectorListModel : LegalModel (List LocalSectorDept) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 12, "2"⟩, "县级以上地方人民政府教育行政部门应当加强对学校爱国主义教育的组织、协调、指导和监督。县级以上地方文化和旅游、新闻出版、广播电视、电影、网信、文物等部门和其他有关部门应当在各自职责范围内，开展爱国主义教育工作。"⟩
    "第12条第2款单列县级以上教育行政部门负责学校工作，并明列六类行业部门及“其他有关部门”在各自职责范围内开展工作。"
    "注意与第38条八类执法部门对照：第12条第2款明列名单未单独列出“退役军人事务”部门，实务中可通过“其他有关部门”衔接。"
    [.cultureTourism, .pressPublication, .radioTelevision, .film,
     .cyberspace, .culturalRelics, .otherRelevantDept]

@[legal_model] def art12LocalSectorMapping :
    LegalModel.EnumerationMapping art12LocalSectorListModel :=
  art12LocalSectorListModel.mapAtoms
    [("文化和旅游", .cultureTourism),
     ("新闻出版", .pressPublication),
     ("广播电视", .radioTelevision),
     ("电影", .film),
     ("网信", .cyberspace),
     ("文物", .culturalRelics),
     ("其他有关部门", .otherRelevantDept)]

/-- 第12条地方与军队武警职责的核验输入。 -/
@[legal_model] structure Art12LocalAndMilitaryFacts where
  tier : AdminTier
  isLocalCompetentDept : FactStatus
  isEducationDept : FactStatus
  sectorDeptStatus : LocalSectorDept → FactStatus
  withinStatutoryRemit : FactStatus
  isPlaOrPap : FactStatus
  followsThisLaw : FactStatus
  followsCmcRegulations : FactStatus
  usesOwnResourcesForSociety : FactStatus

/-- 第12条三款输出结果：
- `localCompetentDuty`（第1款）：地方爱国主义教育主管部门本地区统筹；
- `countyPlusEducationDuty`（第2款前句）：县级以上地方教育行政部门对学校工作职责；
- `countyPlusSectorDuty`（第2款后句）：县级以上地方行业部门在各自职责范围内职责；
- `militaryDualBasisDuty`（第3款）：解放军和武警部队依照本法与中央军委规定开展并面向社会。 -/
@[legal_model] structure Art12Outcome where
  localCompetentDuty : FactStatus
  countyPlusEducationDuty : FactStatus
  countyPlusSectorDuty : FactStatus
  militaryDualBasisDuty : FactStatus
  deriving DecidableEq, Repr

/-- 第12条规则：区分地方主管部门、县级以上教育与行业部门（乡级不落入县级以上）及军队武警双依据。 -/
@[legal_model] def art12LocalAndMilitaryModel : LegalModel (Art12LocalAndMilitaryFacts → Art12Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 12, "1"⟩, "地方爱国主义教育主管部门负责本地区爱国主义教育工作的指导、监督和统筹协调。"⟩
    "第12条分三款规定地方主管部门、县级以上地方教育与行业部门及解放军武警部队的职责与双规范依据。"
    "第2款严格限于县级以上地方人民政府部门；第3款军队武警须同时遵循本法与中央军委有关规定并面向社会。"
    (fun f =>
      let countyLocal := FactStatus.ofBool (isCountyOrAboveLocal f.tier)
      let sectorHit := anyFact art12LocalSectorListModel.expected f.sectorDeptStatus
      { localCompetentDuty :=
          if f.tier == .central then .negated else f.isLocalCompetentDept
        countyPlusEducationDuty := countyLocal.and f.isEducationDept
        countyPlusSectorDuty := FactStatus.all [countyLocal, sectorHit, f.withinStatutoryRemit]
        militaryDualBasisDuty :=
          FactStatus.all [f.isPlaOrPap, f.followsThisLaw, f.followsCmcRegulations, f.usesOwnResourcesForSociety] })
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 12, "2"⟩, "县级以上地方人民政府教育行政部门应当加强对学校爱国主义教育的组织、协调、指导和监督。县级以上地方文化和旅游、新闻出版、广播电视、电影、网信、文物等部门和其他有关部门应当在各自职责范围内，开展爱国主义教育工作。"⟩ "第2款县级以上地方部门边界。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 12, "3"⟩, "中国人民解放军、中国人民武装警察部队依照本法和中央军事委员会的有关规定开展爱国主义教育工作，并充分利用自身资源面向社会开展爱国主义教育。"⟩ "第3款军队武警双依据。"
    ])
    (externalFacts := ["行政层级、部门类别、法定职责边界以及军队武警遵循本法与中央军委规定的事实。"])

/-- 第12条三款四项输出全称三态刻画（直接展开精确层级边界，防止将县级误移出真分支后仍通过证明）：
中央排除第1款地方统筹；第2款县级以上地方精确等价于 `provincial ∨ municipal ∨ county`，
排除中央（`central`）与乡级（`township`），且在县级层级下教育部门身份或法定职责范围未核定时保持 `.undetermined`；
第3款军队武警须本法与中央军委规定双依据齐备。 -/
theorem art12_county_threshold_and_military_dual_basis (f : Art12LocalAndMilitaryFacts) :
    ((art12LocalAndMilitaryModel.expected f).localCompetentDuty =
      if f.tier = .central then .negated else f.isLocalCompetentDept) ∧
    ((art12LocalAndMilitaryModel.expected f).countyPlusEducationDuty = .established ↔
      (f.tier = .provincial ∨ f.tier = .municipal ∨ f.tier = .county) ∧
      f.isEducationDept = .established) ∧
    ((art12LocalAndMilitaryModel.expected f).countyPlusEducationDuty = .negated ↔
      (f.tier = .central ∨ f.tier = .township) ∨ f.isEducationDept = .negated) ∧
    ((art12LocalAndMilitaryModel.expected f).countyPlusSectorDuty = .established ↔
      (f.tier = .provincial ∨ f.tier = .municipal ∨ f.tier = .county) ∧
      (f.sectorDeptStatus .cultureTourism = .established ∨
       f.sectorDeptStatus .pressPublication = .established ∨
       f.sectorDeptStatus .radioTelevision = .established ∨
       f.sectorDeptStatus .film = .established ∨
       f.sectorDeptStatus .cyberspace = .established ∨
       f.sectorDeptStatus .culturalRelics = .established ∨
       f.sectorDeptStatus .otherRelevantDept = .established) ∧
      f.withinStatutoryRemit = .established) ∧
    ((art12LocalAndMilitaryModel.expected f).countyPlusSectorDuty = .negated ↔
      (f.tier = .central ∨ f.tier = .township) ∨
      (f.sectorDeptStatus .cultureTourism = .negated ∧
       f.sectorDeptStatus .pressPublication = .negated ∧
       f.sectorDeptStatus .radioTelevision = .negated ∧
       f.sectorDeptStatus .film = .negated ∧
       f.sectorDeptStatus .cyberspace = .negated ∧
       f.sectorDeptStatus .culturalRelics = .negated ∧
       f.sectorDeptStatus .otherRelevantDept = .negated) ∨
      f.withinStatutoryRemit = .negated) ∧
    -- 县级层级下职责范围或主体身份未知分支保留 `.undetermined`
    (f.tier = .county → f.isEducationDept = .undetermined →
      (art12LocalAndMilitaryModel.expected f).countyPlusEducationDuty = .undetermined) ∧
    (f.tier = .county →
      f.sectorDeptStatus .cultureTourism = .established →
      f.withinStatutoryRemit = .undetermined →
      (art12LocalAndMilitaryModel.expected f).countyPlusSectorDuty = .undetermined) ∧
    ((art12LocalAndMilitaryModel.expected f).militaryDualBasisDuty = .established ↔
      f.isPlaOrPap = .established ∧ f.followsThisLaw = .established ∧
      f.followsCmcRegulations = .established ∧ f.usesOwnResourcesForSociety = .established) ∧
    ((art12LocalAndMilitaryModel.expected f).militaryDualBasisDuty = .negated ↔
      f.isPlaOrPap = .negated ∨ f.followsThisLaw = .negated ∨
      f.followsCmcRegulations = .negated ∨ f.usesOwnResourcesForSociety = .negated) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · cases ht : f.tier <;> simp [art12LocalAndMilitaryModel, LegalModel.literal, ht]
  · cases ht : f.tier <;>
      simp [art12LocalAndMilitaryModel, LegalModel.literal, isCountyOrAboveLocal, ht,
        FactStatus.ofBool, FactStatus.and_eq_established_iff]
  · cases ht : f.tier <;>
      simp [art12LocalAndMilitaryModel, LegalModel.literal, isCountyOrAboveLocal, ht,
        FactStatus.ofBool, and_negated_iff]
  · cases ht : f.tier <;>
      simp [art12LocalAndMilitaryModel, LegalModel.literal, art12LocalSectorListModel,
        isCountyOrAboveLocal, ht, FactStatus.ofBool, FactStatus.all,
        FactStatus.and_eq_established_iff, anyFact, List.foldr, or_established_iff]
  · cases ht : f.tier <;>
      simp [art12LocalAndMilitaryModel, LegalModel.literal, art12LocalSectorListModel,
        isCountyOrAboveLocal, ht, FactStatus.ofBool, FactStatus.all, and_negated_iff,
        anyFact, List.foldr, FactStatus.or_eq_negated_iff]
  · intro ht hu
    simp [art12LocalAndMilitaryModel, LegalModel.literal, isCountyOrAboveLocal, ht, hu,
      FactStatus.ofBool, FactStatus.and]
  · intro ht hct hrem
    have hhit : anyFact art12LocalSectorListModel.expected f.sectorDeptStatus = .established := by
      simp [art12LocalSectorListModel, LegalModel.literal, anyFact, List.foldr, or_established_iff, hct]
    simp [art12LocalAndMilitaryModel, LegalModel.literal, isCountyOrAboveLocal, ht, hhit, hrem,
      FactStatus.ofBool, FactStatus.all, FactStatus.and]
  · simp [art12LocalAndMilitaryModel, LegalModel.literal, FactStatus.all,
      FactStatus.and_eq_established_iff]
  · simp [art12LocalAndMilitaryModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第13条：十一类明列群团组织与其他群团组织 -/

/-- 第13条明列的十一类群团组织及开放兜底项“其他群团组织”。 -/
@[legal_model, legal_non_action] inductive MassOrganizationKind where
  | tradeUnion
  | communistYouthLeague
  | womensFederation
  | federationOfIndustryAndCommerce
  | literaryArtCircles
  | writersAssociation
  | scienceTechAssociation
  | returnedOverseasChinese
  | taiwanCompatriotsFellowship
  | disabledPersonsFederation
  | youthFederation
  | otherMassOrg
  deriving DecidableEq, Repr

/-- 第13条群团组织清单（十一类明列 + 其他群团组织）。 -/
@[legal_model] def art13MassOrgListModel : LegalModel (List MassOrganizationKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 13, "1"⟩, "工会、共产主义青年团、妇女联合会、工商业联合会、文学艺术界联合会、作家协会、科学技术协会、归国华侨联合会、台湾同胞联谊会、残疾人联合会、青年联合会和其他群团组织，应当发挥各自优势，面向所联系的领域和群体开展爱国主义教育。"⟩
    "第13条明列十一类群团组织并开放包含其他群团组织，要求发挥各自优势、面向所联系的领域和群体开展工作。"
    "其他群团组织须另经核定具备群团组织属性，且各类群团组织均以“面向所联系的领域和群体”为实施路径。"
    [.tradeUnion, .communistYouthLeague, .womensFederation, .federationOfIndustryAndCommerce,
     .literaryArtCircles, .writersAssociation, .scienceTechAssociation, .returnedOverseasChinese,
     .taiwanCompatriotsFellowship, .disabledPersonsFederation, .youthFederation, .otherMassOrg]

@[legal_model] def art13MassOrgMapping : LegalModel.EnumerationMapping art13MassOrgListModel :=
  art13MassOrgListModel.mapAtoms
    [("工会", .tradeUnion),
     ("共产主义青年团", .communistYouthLeague),
     ("妇女联合会", .womensFederation),
     ("工商业联合会", .federationOfIndustryAndCommerce),
     ("文学艺术界联合会", .literaryArtCircles),
     ("作家协会", .writersAssociation),
     ("科学技术协会", .scienceTechAssociation),
     ("归国华侨联合会", .returnedOverseasChinese),
     ("台湾同胞联谊会", .taiwanCompatriotsFellowship),
     ("残疾人联合会", .disabledPersonsFederation),
     ("青年联合会", .youthFederation),
     ("其他群团组织", .otherMassOrg)]

/-- 第13条群团组织履职核验输入。 -/
@[legal_model] structure Art13MassOrgFacts where
  orgKindStatus : MassOrganizationKind → FactStatus
  leveragesOwnAdvantages : FactStatus
  targetsContactedFieldAndGroup : FactStatus

/-- 第13条规则：属于所列或其他群团组织，且发挥各自优势面向所联系的领域和群体开展教育。 -/
@[legal_model] def art13MassOrgDutyModel : LegalModel (Art13MassOrgFacts → FactStatus) :=
  art13MassOrgListModel.withExpected
    (fun f =>
      let orgHit := anyFact art13MassOrgListModel.expected f.orgKindStatus
      FactStatus.all [orgHit, f.leveragesOwnAdvantages, f.targetsContactedFieldAndGroup])
    (conclusion := "群团组织须发挥各自优势并面向所联系的领域和群体开展爱国主义教育。")
    (scopeNote := "不属任何群团组织时不触发第13条；未面向所联系群体亦不满足本条履职要求。")

/-- 第13条十二类群团组织全称三态充要条件（成立与否定完整锁定未决状态）。 -/
theorem art13_mass_org_target_required (f : Art13MassOrgFacts) :
    (art13MassOrgDutyModel.expected f = .established ↔
      (f.orgKindStatus .tradeUnion = .established ∨
       f.orgKindStatus .communistYouthLeague = .established ∨
       f.orgKindStatus .womensFederation = .established ∨
       f.orgKindStatus .federationOfIndustryAndCommerce = .established ∨
       f.orgKindStatus .literaryArtCircles = .established ∨
       f.orgKindStatus .writersAssociation = .established ∨
       f.orgKindStatus .scienceTechAssociation = .established ∨
       f.orgKindStatus .returnedOverseasChinese = .established ∨
       f.orgKindStatus .taiwanCompatriotsFellowship = .established ∨
       f.orgKindStatus .disabledPersonsFederation = .established ∨
       f.orgKindStatus .youthFederation = .established ∨
       f.orgKindStatus .otherMassOrg = .established) ∧
      f.leveragesOwnAdvantages = .established ∧
      f.targetsContactedFieldAndGroup = .established) ∧
    (art13MassOrgDutyModel.expected f = .negated ↔
      (f.orgKindStatus .tradeUnion = .negated ∧
       f.orgKindStatus .communistYouthLeague = .negated ∧
       f.orgKindStatus .womensFederation = .negated ∧
       f.orgKindStatus .federationOfIndustryAndCommerce = .negated ∧
       f.orgKindStatus .literaryArtCircles = .negated ∧
       f.orgKindStatus .writersAssociation = .negated ∧
       f.orgKindStatus .scienceTechAssociation = .negated ∧
       f.orgKindStatus .returnedOverseasChinese = .negated ∧
       f.orgKindStatus .taiwanCompatriotsFellowship = .negated ∧
       f.orgKindStatus .disabledPersonsFederation = .negated ∧
       f.orgKindStatus .youthFederation = .negated ∧
       f.orgKindStatus .otherMassOrg = .negated) ∨
      f.leveragesOwnAdvantages = .negated ∨
      f.targetsContactedFieldAndGroup = .negated) := by
  constructor
  · simp [art13MassOrgDutyModel, LegalModel.withExpected, art13MassOrgListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art13MassOrgDutyModel, LegalModel.withExpected, art13MassOrgListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第14条：法治宣传、国家安全与国防教育 -/

/-- 第14条法治宣传、国家安全与国防教育的核验输入。 -/
@[legal_model] structure Art14RuleOfLawSecurityFacts where
  conductsRuleOfLawPublicity : FactStatus
  conductsNationalSecurityDefenseEdu : FactStatus
  enhancesLegalSecurityDefenseAwareness : FactStatus
  guidesConstitutionalObligationFulfillment : FactStatus
  deriving DecidableEq, Repr

/-- 第14条规则：国家采取多种形式开展法治宣传教育、国家安全和国防教育，增强公民意识并引导自觉履行维护国家统一团结和安全荣誉利益义务。 -/
@[legal_model] def art14EducationModel : LegalModel (Art14RuleOfLawSecurityFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 14, "1"⟩, "国家采取多种形式开展法治宣传教育、国家安全和国防教育，增强公民的法治意识、国家安全和国防观念，引导公民自觉履行维护国家统一和民族团结，维护国家安全、荣誉和利益的义务。"⟩
    "第14条将法治宣传教育、国家安全和国防教育与增强意识、引导履行宪法义务贯通为四要素合取。"
    "不替代国家安全法、国防教育法、法治宣传教育法的具体实施条款。"
    (fun f => FactStatus.all
      [f.conductsRuleOfLawPublicity, f.conductsNationalSecurityDefenseEdu,
       f.enhancesLegalSecurityDefenseAwareness, f.guidesConstitutionalObligationFulfillment])
    (externalFacts := ["法治宣传、国家安全与国防教育及公民意识引导的落实情况。"])

/-- 第14条四要素全称三态充要条件（完整锁定未决状态）。 -/
theorem art14_rule_of_law_security_iff (f : Art14RuleOfLawSecurityFacts) :
    (art14EducationModel.expected f = .established ↔
      f.conductsRuleOfLawPublicity = .established ∧
      f.conductsNationalSecurityDefenseEdu = .established ∧
      f.enhancesLegalSecurityDefenseAwareness = .established ∧
      f.guidesConstitutionalObligationFulfillment = .established) ∧
    (art14EducationModel.expected f = .negated ↔
      f.conductsRuleOfLawPublicity = .negated ∨
      f.conductsNationalSecurityDefenseEdu = .negated ∨
      f.enhancesLegalSecurityDefenseAwareness = .negated ∨
      f.guidesConstitutionalObligationFulfillment = .negated) := by
  constructor
  · simp [art14EducationModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art14EducationModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第15条：国民教育体系与学校/其他教育机构主体分化 -/

/-- 第15条两款所涉教育主体分类：各级各类学校 vs 其他教育机构。 -/
@[legal_model, legal_non_action] inductive EducationActorKind where
  | school
  | otherEducationalInstitution
  deriving DecidableEq, Repr

/-- 第15条第2款明列两类教育主体清单。 -/
@[legal_model] def art15ActorListModel : LegalModel (List EducationActorKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 15, "2"⟩, "各级各类学校和其他教育机构应当按照国家规定建立爱国主义教育相关课程联动机制，针对各年龄段学生特点，确定爱国主义教育的重点内容，采取丰富适宜的教学方式，增强爱国主义教育的针对性、系统性和亲和力、感染力。"⟩
    "第15条第2款适用主体为各级各类学校和其他教育机构；对照第1款则仅明列各级各类学校。"
    "其他教育机构受第2款课程联动与分龄教学约束，但不直接落入第1款学校思想政治理论课专有义务。"
    [.school, .otherEducationalInstitution]
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 15, "1"⟩, "国家将爱国主义教育纳入国民教育体系。各级各类学校应当将爱国主义教育贯穿学校教育全过程，办好、讲好思想政治理论课，并将爱国主义教育内容融入各类学科和教材中。"⟩ "第15条第1款仅点名各级各类学校。"
    ])

@[legal_model] def art15ActorMapping : LegalModel.EnumerationMapping art15ActorListModel :=
  art15ActorListModel.mapAtoms
    [("各级各类学校", .school),
     ("其他教育机构", .otherEducationalInstitution)]

/-- 第15条履职核验输入（显式包含第1款前句“国家将爱国主义教育纳入国民教育体系”）。 -/
@[legal_model] structure Art15EducationFacts where
  stateIntegratesIntoNationalEducationSystem : FactStatus
  actor : EducationActorKind
  integratesFullProcessAndCivicsCourse : FactStatus
  integratesSubjectsAndTextbooks : FactStatus
  establishesCourseLinkagePerStateRules : FactStatus
  tailorsToAgeGroupsWithSuitableMethods : FactStatus
  deriving DecidableEq, Repr

/-- 第15条三项独立输出：
- `stateNationalSystemIntegration`（第1款前句）：国家将爱国主义教育纳入国民教育体系；
- `schoolCivicsAndTextbookDutyMet`（第1款后句）：各级各类学校全过程贯穿、思政课与学科教材融入（其他教育机构为 `.negated`）；
- `institutionCourseLinkageDutyMet`（第2款）：各级各类学校和其他教育机构课程联动机制与分龄适宜教学。 -/
@[legal_model] structure Art15Outcome where
  stateNationalSystemIntegration : FactStatus
  schoolCivicsAndTextbookDutyMet : FactStatus
  institutionCourseLinkageDutyMet : FactStatus
  deriving DecidableEq, Repr

/-- 第15条规则：独立刻画第1款前句国家纳入国民教育体系、第1款后句学校思政课与教材融入（其他教育机构不适用）及第2款课程联动与分龄教学。 -/
@[legal_model] def art15EducationModel : LegalModel (Art15EducationFacts → Art15Outcome) :=
  art15ActorListModel.withExpected
    (fun f =>
      let schoolP1 := match f.actor with
        | .school => f.integratesFullProcessAndCivicsCourse.and f.integratesSubjectsAndTextbooks
        | .otherEducationalInstitution => .negated
      let p2 := f.establishesCourseLinkagePerStateRules.and f.tailorsToAgeGroupsWithSuitableMethods
      { stateNationalSystemIntegration := f.stateIntegratesIntoNationalEducationSystem
        schoolCivicsAndTextbookDutyMet := schoolP1
        institutionCourseLinkageDutyMet := p2 })
    (conclusion := "第15条分三层：国家将爱国主义教育纳入国民教育体系；各级各类学校承担第1款思政课与教材融入及第2款课程联动分龄教学义务；其他教育机构承担第2款义务。")
    (scopeNote := "外部核定国家纳入国民教育体系、主体类别、学校思政课与学科教材融入及课程联动分龄教学事实；不替代国家教材审定或思政课建设具体规章。")

/-- 第15条三项输出全称三态刻画：
国家纳入国民教育体系独立于具体机构类别；学校同时受第1款后句与第2款约束；
其他教育机构不触发第1款后句，仍受第2款约束；各项成立与否定充要条件完备锁定未决状态。 -/
theorem art15_school_vs_other_institution (f : Art15EducationFacts) :
    (art15EducationModel.expected f).stateNationalSystemIntegration =
      f.stateIntegratesIntoNationalEducationSystem ∧
    (f.actor = .otherEducationalInstitution →
      (art15EducationModel.expected f).schoolCivicsAndTextbookDutyMet = .negated) ∧
    (f.actor = .school →
      ((art15EducationModel.expected f).schoolCivicsAndTextbookDutyMet = .established ↔
        f.integratesFullProcessAndCivicsCourse = .established ∧
        f.integratesSubjectsAndTextbooks = .established) ∧
      ((art15EducationModel.expected f).schoolCivicsAndTextbookDutyMet = .negated ↔
        f.integratesFullProcessAndCivicsCourse = .negated ∨
        f.integratesSubjectsAndTextbooks = .negated)) ∧
    ((art15EducationModel.expected f).institutionCourseLinkageDutyMet = .established ↔
      f.establishesCourseLinkagePerStateRules = .established ∧
      f.tailorsToAgeGroupsWithSuitableMethods = .established) ∧
    ((art15EducationModel.expected f).institutionCourseLinkageDutyMet = .negated ↔
      f.establishesCourseLinkagePerStateRules = .negated ∨
      f.tailorsToAgeGroupsWithSuitableMethods = .negated) := by
  refine ⟨rfl, ?_, ?_, FactStatus.and_eq_established_iff _ _, and_negated_iff _ _⟩
  · intro ho
    simp [art15EducationModel, LegalModel.withExpected, art15ActorListModel, LegalModel.literal, ho]
  · intro hs
    constructor
    · simp [art15EducationModel, LegalModel.withExpected, art15ActorListModel, LegalModel.literal,
        hs, FactStatus.and_eq_established_iff]
    · simp [art15EducationModel, LegalModel.withExpected, art15ActorListModel, LegalModel.literal,
        hs, and_negated_iff]

/-! ## 第16条：学校课堂教学与课外实践结合 -/

/-- 第16条学校实践教学核验输入。 -/
@[legal_model] structure Art16PracticeFacts where
  isSchool : FactStatus
  combinesClassroomAndExtracurricular : FactStatus
  integratesCampusCultureAndThemes : FactStatus
  organizesBaseVisitsAndOffCampusPractice : FactStatus
  deriving DecidableEq, Repr

/-- 第16条规则：各级各类学校须将课堂与课外实践体验结合，融入校园文化与主题活动，并组织参观基地与校外实践。 -/
@[legal_model] def art16SchoolPracticeModel : LegalModel (Art16PracticeFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 16, "1"⟩, "各级各类学校应当将课堂教学与课外实践和体验相结合，把爱国主义教育内容融入校园文化建设和学校各类主题活动，组织学生参观爱国主义教育基地等场馆设施，参加爱国主义教育校外实践活动。"⟩
    "第16条明确学校须将课堂教学、校园文化、基地参观与校外实践有机结合，四项要素合取。"
    "“爱国主义教育基地等场馆设施”含开放列举，具体开放保障另见第26、34条。"
    (fun f => FactStatus.all
      [f.isSchool, f.combinesClassroomAndExtracurricular,
       f.integratesCampusCultureAndThemes, f.organizesBaseVisitsAndOffCampusPractice])
    (externalFacts := ["学校主体身份及课堂与校外实践、基地参观组织落实情况。"])

/-- 第16条学校实践教学四要素全称三态充要条件（完整锁定未决状态）。 -/
theorem art16_school_practice_iff (f : Art16PracticeFacts) :
    (art16SchoolPracticeModel.expected f = .established ↔
      f.isSchool = .established ∧
      f.combinesClassroomAndExtracurricular = .established ∧
      f.integratesCampusCultureAndThemes = .established ∧
      f.organizesBaseVisitsAndOffCampusPractice = .established) ∧
    (art16SchoolPracticeModel.expected f = .negated ↔
      f.isSchool = .negated ∨
      f.combinesClassroomAndExtracurricular = .negated ∨
      f.integratesCampusCultureAndThemes = .negated ∨
      f.organizesBaseVisitsAndOffCampusPractice = .negated) := by
  constructor
  · simp [art16SchoolPracticeModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art16SchoolPracticeModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第17条：未成年人父母或者其他监护人的家庭教育职责 -/

/-- 第17条未成年人监护人职责核验输入。 -/
@[legal_model] structure Art17GuardianFacts where
  isParentOrGuardianOfMinor : FactStatus
  integratesIntoFamilyEducation : FactStatus
  supportsSchoolTeaching : FactStatus
  guidesMinorSocialActivities : FactStatus
  deriving DecidableEq, Repr

/-- 第17条规则：未成年人的父母或者其他监护人应当融入家庭教育、支持配合学校、引导鼓励未成年人参加社会活动。 -/
@[legal_model] def art17GuardianDutyModel : LegalModel (Art17GuardianFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 17, "1"⟩, "未成年人的父母或者其他监护人应当把热爱祖国融入家庭教育，支持、配合学校开展爱国主义教育教学活动，引导、鼓励未成年人参加爱国主义教育社会活动。"⟩
    "第17条对未成年人父母或其他监护人确立家庭融入、家校配合与社会实践引导三项职责。"
    "监护人系自然人而非“部门、单位”，本法未在第39条对其设定行政或政务处分，相关家庭教育指导另由家庭教育促进法衔接。"
    (fun f => FactStatus.all
      [f.isParentOrGuardianOfMinor, f.integratesIntoFamilyEducation,
       f.supportsSchoolTeaching, f.guidesMinorSocialActivities])
    (externalFacts := ["监护身份及家庭教育、家校配合、社会活动引导落实情况。"])

/-- 第17条监护人三项职责全称三态充要条件（非未成年人监护人不适用，未核定要素保持未决）。 -/
theorem art17_guardian_duty_iff (f : Art17GuardianFacts) :
    (art17GuardianDutyModel.expected f = .established ↔
      f.isParentOrGuardianOfMinor = .established ∧
      f.integratesIntoFamilyEducation = .established ∧
      f.supportsSchoolTeaching = .established ∧
      f.guidesMinorSocialActivities = .established) ∧
    (art17GuardianDutyModel.expected f = .negated ↔
      f.isParentOrGuardianOfMinor = .negated ∨
      f.integratesIntoFamilyEducation = .negated ∨
      f.supportsSchoolTeaching = .negated ∨
      f.guidesMinorSocialActivities = .negated) := by
  constructor
  · simp [art17GuardianDutyModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art17GuardianDutyModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第18条：国家机关公职人员爱国主义教育 -/

/-- 第18条国家机关公职人员教育核验输入。 -/
@[legal_model] structure Art18PublicOfficialFacts where
  isStateOrgan : FactStatus
  strengthensOfficialEducation : FactStatus
  promotesExemplaryRole : FactStatus
  deriving DecidableEq, Repr

/-- 第18条规则：国家机关应当加强对公职人员的爱国主义教育，发挥其在忠于国家、维护统一团结与国家安全荣誉利益方面的模范带头作用。 -/
@[legal_model] def art18PublicOfficialModel : LegalModel (Art18PublicOfficialFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 18, "1"⟩, "国家机关应当加强对公职人员的爱国主义教育，发挥公职人员在忠于国家、为国奉献，维护国家统一、促进民族团结，维护国家安全、荣誉和利益方面的模范带头作用。"⟩
    "第18条要求国家机关面向公职人员加强教育并发挥模范带头作用。"
    "非国家机关不适用第18条，企事业单位与社会团体分别见第19、21条。"
    (fun f => FactStatus.all [f.isStateOrgan, f.strengthensOfficialEducation, f.promotesExemplaryRole])
    (externalFacts := ["国家机关身份、公职人员教育开展与模范带头机制落实情况。"])

/-- 第18条国家机关公职人员教育全称三态充要条件（完整锁定未决状态）。 -/
theorem art18_public_official_iff (f : Art18PublicOfficialFacts) :
    (art18PublicOfficialModel.expected f = .established ↔
      f.isStateOrgan = .established ∧
      f.strengthensOfficialEducation = .established ∧
      f.promotesExemplaryRole = .established) ∧
    (art18PublicOfficialModel.expected f = .negated ↔
      f.isStateOrgan = .negated ∨
      f.strengthensOfficialEducation = .negated ∨
      f.promotesExemplaryRole = .negated) := by
  constructor
  · simp [art18PublicOfficialModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art18PublicOfficialModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第19条：企事业单位一般职责与五类专业事业单位增强职责 -/

/-- 第19条第2款明列的五类专业领域事业单位（含“等事业单位”开放项）。 -/
@[legal_model, legal_non_action] inductive SpecializedInstitutionSector where
  | education
  | scienceTech
  | culture
  | health
  | sports
  | otherSpecializedInstitution
  deriving DecidableEq, Repr

/-- 第19条第2款明列事业单位行业清单。 -/
@[legal_model] def art19SectorListModel : LegalModel (List SpecializedInstitutionSector) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 19, "2"⟩, "教育、科技、文化、卫生、体育等事业单位应当大力弘扬科学家精神和专业精神，宣传和培育知识分子、专业技术人员、运动员等胸怀祖国、服务人民、为国争光的爱国情感和爱国行为。"⟩
    "第19条第2款明列教育、科技、文化、卫生、体育五类事业单位并保留“等事业单位”开放项，增设弘扬科学家精神与专业精神要求。"
    "普通企业仅受第1款约束，不触发第2款专业事业单位增强要求。"
    [.education, .scienceTech, .culture, .health, .sports, .otherSpecializedInstitution]

@[legal_model] def art19SectorMapping : LegalModel.EnumerationMapping art19SectorListModel :=
  art19SectorListModel.mapAtoms
    [("教育", .education),
     ("科技", .scienceTech),
     ("文化", .culture),
     ("卫生", .health),
     ("体育", .sports),
     ("等事业单位", .otherSpecializedInstitution)]

/-- 第19条企事业单位两款核验输入（显式补齐第1款结合活动开展教育与第2款宣传培育爱国情感和爱国行为）。 -/
@[legal_model] structure Art19UnitFacts where
  isEnterpriseOrPublicInstitution : FactStatus
  includedInUnitPlan : FactStatus
  promotesLaborModelCraftsmanship : FactStatus
  conductsEducationWithUnitActivities : FactStatus
  specializedSectorStatus : SpecializedInstitutionSector → FactStatus
  promotesScientistAndProfessionalSpirit : FactStatus
  promotesAndCultivatesPatrioticSentimentAndAction : FactStatus

/-- 第19条规则：返回 `(第1款企事业单位一般履职, 第2款五类专业事业单位增强履职)`。 -/
@[legal_model] def art19EnterpriseInstitutionModel :
    LegalModel (Art19UnitFacts → FactStatus × FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 19, "1"⟩, "企业事业单位应当将爱国主义教育列入本单位教育计划，大力弘扬劳模精神、劳动精神、工匠精神，结合经营管理、业务培训、文化体育等活动，开展爱国主义教育。"⟩
    "第19条分两层：第1款面向全部企事业单位，要求列入计划、弘扬三种精神并结合经营管理/业务培训/文化体育等活动开展教育；第2款对教育、科技、文化、卫生、体育等事业单位要求弘扬科学家精神和专业精神并宣传培育相关人员爱国情感和爱国行为。"
    "两款独立核验：普通企业不落入第2款，但不免除第1款全部三项履职行为；仅列计划未开展活动或仅弘扬精神未宣传培育均不构成完整履职。"
    (fun f =>
      let p1 := FactStatus.all
        [f.isEnterpriseOrPublicInstitution, f.includedInUnitPlan,
         f.promotesLaborModelCraftsmanship, f.conductsEducationWithUnitActivities]
      let sectorHit := anyFact art19SectorListModel.expected f.specializedSectorStatus
      let p2 := FactStatus.all
        [sectorHit, f.promotesScientistAndProfessionalSpirit,
         f.promotesAndCultivatesPatrioticSentimentAndAction]
      (p1, p2))
    (supporting := [
      .related art19SectorListModel.reading.source "第19条第2款专业事业单位增强职责。"
    ])
    (externalFacts := [
      "企事业单位属性、列入本单位教育计划、弘扬劳模/劳动/工匠精神及结合经营管理/业务培训/文化体育等活动开展教育",
      "专业事业单位行业类别、弘扬科学家精神和专业精神以及宣传培育相关人员爱国情感和爱国行为"
    ])

/-- 第19条两层分化全称三态定理：完整刻画第1款企事业单位全部法定行为与第2款全部六类专业事业单位增强行为的成立与否定条件。 -/
theorem art19_two_tier_unit_boundary (f : Art19UnitFacts) :
    ((art19EnterpriseInstitutionModel.expected f).1 = .established ↔
      f.isEnterpriseOrPublicInstitution = .established ∧
      f.includedInUnitPlan = .established ∧
      f.promotesLaborModelCraftsmanship = .established ∧
      f.conductsEducationWithUnitActivities = .established) ∧
    ((art19EnterpriseInstitutionModel.expected f).1 = .negated ↔
      f.isEnterpriseOrPublicInstitution = .negated ∨
      f.includedInUnitPlan = .negated ∨
      f.promotesLaborModelCraftsmanship = .negated ∨
      f.conductsEducationWithUnitActivities = .negated) ∧
    ((art19EnterpriseInstitutionModel.expected f).2 = .established ↔
      (f.specializedSectorStatus .education = .established ∨
       f.specializedSectorStatus .scienceTech = .established ∨
       f.specializedSectorStatus .culture = .established ∨
       f.specializedSectorStatus .health = .established ∨
       f.specializedSectorStatus .sports = .established ∨
       f.specializedSectorStatus .otherSpecializedInstitution = .established) ∧
      f.promotesScientistAndProfessionalSpirit = .established ∧
      f.promotesAndCultivatesPatrioticSentimentAndAction = .established) ∧
    ((art19EnterpriseInstitutionModel.expected f).2 = .negated ↔
      (f.specializedSectorStatus .education = .negated ∧
       f.specializedSectorStatus .scienceTech = .negated ∧
       f.specializedSectorStatus .culture = .negated ∧
       f.specializedSectorStatus .health = .negated ∧
       f.specializedSectorStatus .sports = .negated ∧
       f.specializedSectorStatus .otherSpecializedInstitution = .negated) ∨
      f.promotesScientistAndProfessionalSpirit = .negated ∨
      f.promotesAndCultivatesPatrioticSentimentAndAction = .negated) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [art19EnterpriseInstitutionModel, LegalModel.literal, FactStatus.all,
      FactStatus.and_eq_established_iff]
  · simp [art19EnterpriseInstitutionModel, LegalModel.literal, FactStatus.all, and_negated_iff]
  · simp [art19EnterpriseInstitutionModel, LegalModel.literal, art19SectorListModel,
      anyFact, List.foldr, FactStatus.all, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art19EnterpriseInstitutionModel, LegalModel.literal, art19SectorListModel,
      anyFact, List.foldr, FactStatus.all, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第20条：基层人民政府和基层群众性自治组织 -/

/-- 第20条基层主体类别。 -/
@[legal_model, legal_non_action] inductive GrassrootsActorKind where
  | grassrootsGovernment
  | grassrootsAutonomousOrg
  deriving DecidableEq, Repr

@[legal_model] def art20ActorListModel : LegalModel (List GrassrootsActorKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 20, "1"⟩, "基层人民政府和基层群众性自治组织应当把爱国主义教育融入社会主义精神文明建设活动，在市民公约、村规民约中体现爱国主义精神，鼓励和支持开展以爱国主义为主题的群众性文化、体育等活动。"⟩
    "第20条明列基层人民政府与基层群众性自治组织两类基层主体。"
    "两类主体分别对应乡级人民政府及居民委员会、村民委员会。"
    [.grassrootsGovernment, .grassrootsAutonomousOrg]

@[legal_model] def art20ActorMapping : LegalModel.EnumerationMapping art20ActorListModel :=
  art20ActorListModel.mapAtoms
    [("基层人民政府", .grassrootsGovernment),
     ("基层群众性自治组织", .grassrootsAutonomousOrg)]

@[legal_model, legal_organization_use] def art20ActorOrgRefs :
    OrganizationReferences art20ActorMapping :=
  art20ActorMapping.orgRefs fun
    | .grassrootsAutonomousOrg =>
      some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.grassrootsAutonomyType)
    | .grassrootsGovernment => none

/-- 第20条基层履职核验输入。 -/
@[legal_model] structure Art20GrassrootsFacts where
  actorStatus : GrassrootsActorKind → FactStatus
  integratesSpiritualCivilization : FactStatus
  reflectedInCitizenOrVillagePact : FactStatus
  encouragesMassCultureSports : FactStatus

/-- 第20条规则：基层政府和基层群众性自治组织须融入精神文明建设、体现于市民公约或村规民约并鼓励支持群众性文体活动。 -/
@[legal_model] def art20GrassrootsModel : LegalModel (Art20GrassrootsFacts → FactStatus) :=
  art20ActorListModel.withExpected
    (fun f =>
      let actorHit := anyFact art20ActorListModel.expected f.actorStatus
      FactStatus.all [actorHit, f.integratesSpiritualCivilization,
        f.reflectedInCitizenOrVillagePact, f.encouragesMassCultureSports])
    (conclusion := "基层政府与基层群众性自治组织应将爱国主义精神体现于市民公约、村规民约并推进群众性文体活动。")
    (scopeNote := "公约、村规民约内容不得与宪法法律抵触，具体合法性审查另依村委会组织法、居委会组织法。")

/-- 第20条全称三态充要条件（完整锁定未决状态）。 -/
theorem art20_grassroots_iff (f : Art20GrassrootsFacts) :
    (art20GrassrootsModel.expected f = .established ↔
      (f.actorStatus .grassrootsGovernment = .established ∨
       f.actorStatus .grassrootsAutonomousOrg = .established) ∧
      f.integratesSpiritualCivilization = .established ∧
      f.reflectedInCitizenOrVillagePact = .established ∧
      f.encouragesMassCultureSports = .established) ∧
    (art20GrassrootsModel.expected f = .negated ↔
      (f.actorStatus .grassrootsGovernment = .negated ∧
       f.actorStatus .grassrootsAutonomousOrg = .negated) ∨
      f.integratesSpiritualCivilization = .negated ∨
      f.reflectedInCitizenOrVillagePact = .negated ∨
      f.encouragesMassCultureSports = .negated) := by
  constructor
  · simp [art20GrassrootsModel, LegalModel.withExpected, art20ActorListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art20GrassrootsModel, LegalModel.withExpected, art20ActorListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.all, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第21条：行业协会商会等社会团体 -/

/-- 第21条社会团体履职核验输入（显式包含“培育会员的爱国热情和社会担当”）。 -/
@[legal_model] structure Art21SocialGroupFacts where
  isIndustryAssocOrSocialGroup : FactStatus
  reflectedInCharterAndIndustryNorms : FactStatus
  conductsSectorTailoredEducation : FactStatus
  cultivatesMemberPatriotismAndResponsibility : FactStatus
  leveragesPublicFigureExemplarRole : FactStatus
  deriving DecidableEq, Repr

/-- 第21条规则：行业协会商会等社会团体应将爱国主义精神体现在团体章程和行业规范中，结合行业特点开展教育，培育会员爱国热情和社会担当并发挥公众人物示范作用。 -/
@[legal_model] def art21SocialGroupModel : LegalModel (Art21SocialGroupFacts → FactStatus) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 21, "1"⟩, "行业协会商会等社会团体应当把爱国主义精神体现在团体章程、行业规范中，根据本团体本行业特点开展爱国主义教育，培育会员的爱国热情和社会担当，发挥会员中公众人物和有社会影响力人士的示范作用。"⟩
    "第21条规定行业协会商会等社会团体在章程规范融入、行业特色教育、培育会员爱国热情与社会担当以及公众人物示范四方面的职责。"
    "团体章程与行业规范须依法依章程程序修改，不替代社会团体登记管理条例。"
    (fun f => FactStatus.all
      [f.isIndustryAssocOrSocialGroup, f.reflectedInCharterAndIndustryNorms,
       f.conductsSectorTailoredEducation, f.cultivatesMemberPatriotismAndResponsibility,
       f.leveragesPublicFigureExemplarRole])
    (externalFacts := [
      "社会团体身份、章程与行业规范融入、结合团体行业特点开展教育、培育会员爱国热情和社会担当及发挥公众人物示范作用情况。"
    ])

/-- 第21条社会团体履职五要素全称三态充要条件（完整锁定未决状态）。 -/
theorem art21_social_group_iff (f : Art21SocialGroupFacts) :
    (art21SocialGroupModel.expected f = .established ↔
      f.isIndustryAssocOrSocialGroup = .established ∧
      f.reflectedInCharterAndIndustryNorms = .established ∧
      f.conductsSectorTailoredEducation = .established ∧
      f.cultivatesMemberPatriotismAndResponsibility = .established ∧
      f.leveragesPublicFigureExemplarRole = .established) ∧
    (art21SocialGroupModel.expected f = .negated ↔
      f.isIndustryAssocOrSocialGroup = .negated ∨
      f.reflectedInCharterAndIndustryNorms = .negated ∨
      f.conductsSectorTailoredEducation = .negated ∨
      f.cultivatesMemberPatriotismAndResponsibility = .negated ∨
      f.leveragesPublicFigureExemplarRole = .negated) := by
  constructor
  · simp [art21SocialGroupModel, LegalModel.literal, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [art21SocialGroupModel, LegalModel.literal, FactStatus.all, and_negated_iff]

/-! ## 第22条：宗教团体、宗教院校、宗教活动场所（鼓励支持模态） -/

/-- 第22条明列的三类宗教界主体。 -/
@[legal_model, legal_non_action] inductive ReligiousEntityKind where
  | religiousGroup
  | religiousSchool
  | religiousVenue
  deriving DecidableEq, Repr

@[legal_model] def art22EntityListModel : LegalModel (List ReligiousEntityKind) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 22, "1"⟩, "国家鼓励和支持宗教团体、宗教院校、宗教活动场所开展爱国主义教育，增强宗教教职人员和信教群众的国家意识、公民意识、法治意识和爱国情感，引导宗教与社会主义社会相适应。"⟩
    "第22条明列宗教团体、宗教院校、宗教活动场所三类主体，且采用“国家鼓励和支持”的倡导支持规范模态，而非“应当”强制义务模态。"
    "不得将“国家鼓励和支持”误读为直接触发第39条强制处分的法定义务。"
    [.religiousGroup, .religiousSchool, .religiousVenue]

@[legal_model] def art22EntityMapping : LegalModel.EnumerationMapping art22EntityListModel :=
  art22EntityListModel.mapAtoms
    [("宗教团体", .religiousGroup),
     ("宗教院校", .religiousSchool),
     ("宗教活动场所", .religiousVenue)]

/-- 第22条规范模态核验输出：显式区分国家鼓励支持与强制性义务。 -/
@[legal_model] structure Art22ModalityOutcome where
  stateEncouragesAndSupports : FactStatus
  imposesMandatoryDutyOnEntity : FactStatus
  deriving DecidableEq, Repr

/-- 第22条核验输入。 -/
@[legal_model] structure Art22ReligiousFacts where
  entityStatus : ReligiousEntityKind → FactStatus
  alignsWithAwarenessAndSocialistAdaptation : FactStatus

/-- 第22条规则：三类宗教主体开展符合四项意识与社会主义社会相适应导向的教育时，国家予以鼓励和支持；
本条本身不设定“应当”式强制处分义务（`imposesMandatoryDutyOnEntity = .negated`）。 -/
@[legal_model] def art22ReligiousModel : LegalModel (Art22ReligiousFacts → Art22ModalityOutcome) :=
  art22EntityListModel.withExpected
    (fun f =>
      let entityHit := anyFact art22EntityListModel.expected f.entityStatus
      { stateEncouragesAndSupports := entityHit.and f.alignsWithAwarenessAndSocialistAdaptation
        imposesMandatoryDutyOnEntity := .negated })
    (conclusion := "第22条确立国家对宗教界开展爱国主义教育的鼓励与支持立场，但不设定直接强制义务。")
    (scopeNote := "宗教事务管理的其他强制规定另依《宗教事务条例》判断，不从本条推演。")

/-- 第22条鼓励支持模态全称三态边界定理：本条不创设直接强制义务，并完整刻画鼓励支持的成立与否定条件。 -/
theorem art22_encouragement_vs_mandatory_duty (f : Art22ReligiousFacts) :
    (art22ReligiousModel.expected f).imposesMandatoryDutyOnEntity = .negated ∧
    ((art22ReligiousModel.expected f).stateEncouragesAndSupports = .established ↔
      (f.entityStatus .religiousGroup = .established ∨
       f.entityStatus .religiousSchool = .established ∨
       f.entityStatus .religiousVenue = .established) ∧
      f.alignsWithAwarenessAndSocialistAdaptation = .established) ∧
    ((art22ReligiousModel.expected f).stateEncouragesAndSupports = .negated ↔
      (f.entityStatus .religiousGroup = .negated ∧
       f.entityStatus .religiousSchool = .negated ∧
       f.entityStatus .religiousVenue = .negated) ∨
      f.alignsWithAwarenessAndSocialistAdaptation = .negated) := by
  refine ⟨rfl, ?_, ?_⟩
  · simp [art22ReligiousModel, LegalModel.withExpected, art22EntityListModel, LegalModel.literal,
      anyFact, List.foldr, FactStatus.and_eq_established_iff, or_established_iff]
  · simp [art22ReligiousModel, LegalModel.withExpected, art22EntityListModel, LegalModel.literal,
      anyFact, List.foldr, and_negated_iff, FactStatus.or_eq_negated_iff]

/-! ## 第23条：港澳同胞、台湾同胞与海外侨胞三款分设 -/

/-- 第23条三款对应的三类同胞与侨胞群体。 -/
@[legal_model, legal_non_action] inductive CompatriotCohort where
  | hongKongMacao
  | taiwanAndAllChinese
  | overseasChinese
  deriving DecidableEq, Repr

@[legal_model] def art23CohortListModel : LegalModel (List CompatriotCohort) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 23, "1"⟩, "国家采取措施开展历史文化教育和“一国两制”实践教育，增强香港特别行政区同胞、澳门特别行政区同胞的爱国精神，自觉维护国家主权、统一和领土完整。"⟩
    "第23条分三款分别面向香港澳门特别行政区同胞、包括台湾同胞在内的全中国人民及海外侨胞作出制度安排。"
    "三款各自规定针对性教育内容与权益保护服务措施，互不替代。"
    [.hongKongMacao, .taiwanAndAllChinese, .overseasChinese]
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 23, "2"⟩, "国家加强对推进祖国统一方针政策的宣传教育，增强包括台湾同胞在内的全中国人民对完成祖国统一大业神圣职责的认识，依法保护台湾同胞的权利和利益，坚决反对“台独”分裂行径，维护中华民族的根本利益。"⟩ "第23条第2款台湾同胞与祖国统一宣传教育及权益保护。",
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 23, "3"⟩, "国家加强与海外侨胞的交流，做好权益保障和服务工作，增进海外侨胞爱国情怀，弘扬爱国传统。"⟩ "第23条第3款海外侨胞交流与权益保障服务。"
    ])

@[legal_model] def art23CohortMapping : LegalModel.EnumerationMapping art23CohortListModel :=
  art23CohortListModel.mapAtoms
    [("香港特别行政区同胞、澳门特别行政区同胞", .hongKongMacao),
     ("包括台湾同胞在内的全中国人民", .taiwanAndAllChinese),
     ("海外侨胞", .overseasChinese)]

/-- 第23条分群体的措施核验输入。 -/
@[legal_model] structure Art23CompatriotFacts where
  cohort : CompatriotCohort
  hkMacaoHistoryAndOneCountryTwoSystems : FactStatus
  taiwanReunificationPolicyAndRightsProtection : FactStatus
  taiwanOpposesSeparatism : FactStatus
  overseasExchangeAndRightsService : FactStatus
  deriving DecidableEq, Repr

/-- 第23条规则：按所属群体路由至对应法定条款要件，确保台湾同胞与海外侨胞条文中的“依法保护权利和利益 / 权益保障和服务工作”真实参与核验。 -/
@[legal_model] def art23CompatriotModel : LegalModel (Art23CompatriotFacts → FactStatus) :=
  art23CohortListModel.withExpected
    (fun f =>
      match f.cohort with
      | .hongKongMacao => f.hkMacaoHistoryAndOneCountryTwoSystems
      | .taiwanAndAllChinese =>
        f.taiwanReunificationPolicyAndRightsProtection.and f.taiwanOpposesSeparatism
      | .overseasChinese => f.overseasExchangeAndRightsService)
    (conclusion := "第23条依三类群体分流：港澳侧重历史文化与“一国两制”实践教育，台湾侧重统一政策宣传、依法保护台胞权益与反“台独”，侨胞侧重交流与权益保障服务。")
    (scopeNote := "仅表达第23条三款措施架构，不替代香港基本法、澳门基本法、反分裂国家法或归侨侨眷权益保护法。")

/-- 第23条三群体分流全称三态定理（台湾分支完整刻画成立与否定条件，港澳与侨胞分支精确恒等传递三态输入）。 -/
theorem art23_compatriot_routing_iff (f : Art23CompatriotFacts) :
    (f.cohort = .hongKongMacao →
      art23CompatriotModel.expected f = f.hkMacaoHistoryAndOneCountryTwoSystems) ∧
    (f.cohort = .taiwanAndAllChinese →
      ((art23CompatriotModel.expected f = .established ↔
        f.taiwanReunificationPolicyAndRightsProtection = .established ∧
        f.taiwanOpposesSeparatism = .established) ∧
       (art23CompatriotModel.expected f = .negated ↔
        f.taiwanReunificationPolicyAndRightsProtection = .negated ∨
        f.taiwanOpposesSeparatism = .negated))) ∧
    (f.cohort = .overseasChinese →
      art23CompatriotModel.expected f = f.overseasExchangeAndRightsService) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h; simp [art23CompatriotModel, LegalModel.withExpected, h]
  · intro h
    constructor
    · simp [art23CompatriotModel, LegalModel.withExpected, h, FactStatus.and_eq_established_iff]
    · simp [art23CompatriotModel, LegalModel.withExpected, h, and_negated_iff]
  · intro h; simp [art23CompatriotModel, LegalModel.withExpected, h]

/-! ## 跨条结构边界对照：第17条自然人监护人职责 vs 第39条失职部门单位责任人员处分轨道 -/

/-- 用于如实呈现第17条与第39条跨条衔接边界的核验输入：
严格区分“失职的部门、单位”与“受处分的领导人员和直接责任人员”，直接接入既有
`ProhibitionsAndLiability.art39DisciplineDue`：
- `guardianFacts`：第17条未成年人监护人家庭教育履职事实；
- `unitBearsStatutoryDuty`：涉事部门或单位是否负有法定爱国主义教育职责；
- `unitFailedToPerform`：该部门或单位是否不依法履行爱国主义教育职责；
- `personRoleInUnit`：该自然人在该失职部门或单位中的角色（负有责任的领导人员 / 直接责任人员 / 非责任人员）。 -/
@[legal_model] structure GuardianVsUnitDisciplineCase where
  guardianFacts : Art17GuardianFacts
  unitBearsStatutoryDuty : FactStatus
  unitFailedToPerform : FactStatus
  personRoleInUnit : ProhibitionsAndLiability.PersonnelRole
  deriving DecidableEq

/-- 第17条与第39条跨条对照输出：
- `art17GuardianDutyMet`：第17条监护人家庭教育履职状态；
- `art39PersonnelDisciplineDue`：依既有第39条规则判定该自然人是否因所属部门或单位失职且具有领导人员/直接责任人员角色而触发处分。 -/
@[legal_model] structure Art17VsArt39Outcome where
  art17GuardianDutyMet : FactStatus
  art39PersonnelDisciplineDue : FactStatus
  deriving DecidableEq, Repr

/-- 跨条对照规则：分别评估第17条监护人家庭教育履职与第39条失职部门/单位责任人员处分责任。
仅以自然人监护人身份（不涉负有职责部门、单位的失职或非责任人员角色）不触发第39条处分；
但若同一自然人同时在负有职责的学校等失职单位中担任负有责任的领导人员或直接责任人员，其监护人身份并不排除针对该单位失职的第39条处分。 -/
@[legal_model] def art17VsArt39BoundaryModel :
    LegalModel (GuardianVsUnitDisciplineCase → Art17VsArt39Outcome) :=
  LegalModel.literal
    ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 17, "1"⟩, "未成年人的父母或者其他监护人应当把热爱祖国融入家庭教育，支持、配合学校开展爱国主义教育教学活动，引导、鼓励未成年人参加爱国主义教育社会活动。"⟩
    "第17条对未成年人父母或其他监护人设明文“应当”职责；第39条以“负有爱国主义教育职责的部门、单位不依法履职”为前提，对其中“负有责任的领导人员和直接责任人员”依法给予处分。仅以自然人监护人身份未履行第17条（无部门、单位失职或非责任人员角色）不触发第39条处分；若同一自然人兼任失职单位的领导人员或直接责任人员，其自然人监护人身份不排除第39条。"
    "仅以监护人身份时的不处分边界待法学复核定性为立法有意留白（`constructiveLeave`）；另《家庭教育促进法》第48条的批评教育、劝诫制止和家庭教育指导另有各自法定触发条件，不自动由本法第17条推导。"
    (fun c =>
      { art17GuardianDutyMet := art17GuardianDutyModel.expected c.guardianFacts
        art39PersonnelDisciplineDue :=
          ProhibitionsAndLiability.art39DisciplineDue
            c.unitBearsStatutoryDuty c.unitFailedToPerform c.personRoleInUnit })
    (methods := [.literal, .systematic])
    (supporting := [
      .related ⟨⟨.registered "cn_02_053", "2024-01-01", .ordinary 39, "1"⟩, "负有爱国主义教育职责的部门、单位不依法履行爱国主义教育职责的，对负有责任的领导人员和直接责任人员，依法给予处分。"⟩ "第39条以负有职责的部门、单位不依法履职为前提，受处分者为其中负有责任的领导人员和直接责任人员。"
    ])
    (externalFacts := [
      "自然人监护身份与第17条家庭教育履职事实",
      "是否存在负有法定职责的部门或单位及其不依法履职事实",
      "该自然人在失职部门或单位中的人员角色（领导人员 / 直接责任人员 / 其他人员）"
    ])

/-- 反隐藏跨条边界全称定理（接入既有 `ProhibitionsAndLiability.art39DisciplineDue`）：
1. 完整刻画第17条履职与第39条责任人员处分的成立与否定条件；
2. **仅以监护人身份的排除边界**：无论第17条监护人是否配合学校，只要不涉负有法定职责的部门/单位（`unitBearsStatutoryDuty = .negated`）或非该单位责任人员（`personRoleInUnit = .otherStaff`），第39条处分恒为 `.negated`；
3. **双重身份不豁免见证**：若同一自然人同时作为负有职责学校等单位的 `.directlyResponsible` 人员对该单位失职负有责任，即使其具有监护人身份，第39条处分仍为 `.established`；
4. **家长单纯未配合学校见证**：监护人未配合学校且无单位职责时，第17条履职为 `.negated` 且第39条处分为 `.negated`。 -/
theorem art17_guardian_outside_art39_unit_scope (c : GuardianVsUnitDisciplineCase) :
    (art17VsArt39BoundaryModel.expected c).art17GuardianDutyMet =
      art17GuardianDutyModel.expected c.guardianFacts ∧
    ((art17VsArt39BoundaryModel.expected c).art39PersonnelDisciplineDue = .established ↔
      c.unitBearsStatutoryDuty = .established ∧
      c.unitFailedToPerform = .established ∧
      (c.personRoleInUnit = .responsibleLeader ∨ c.personRoleInUnit = .directlyResponsible)) ∧
    ((art17VsArt39BoundaryModel.expected c).art39PersonnelDisciplineDue = .negated ↔
      c.unitBearsStatutoryDuty = .negated ∨
      c.unitFailedToPerform = .negated ∨
      c.personRoleInUnit = .otherStaff) ∧
    -- 仅以监护人身份（无部门单位法定职责或非责任人员）：不论第17条履职与否，不触发第39条处分
    (c.unitBearsStatutoryDuty = .negated →
      (art17VsArt39BoundaryModel.expected c).art39PersonnelDisciplineDue = .negated) ∧
    (c.personRoleInUnit = .otherStaff →
      (art17VsArt39BoundaryModel.expected c).art39PersonnelDisciplineDue = .negated) ∧
    -- 见证1：家长单纯未配合学校且无单位失职，不能仅据第17条触发第39条处分
    (art17VsArt39BoundaryModel.expected
      ⟨⟨.established, .established, .negated, .established⟩, .negated, .negated, .otherStaff⟩ =
      ⟨.negated, .negated⟩) ∧
    -- 见证2：同一自然人兼任失职学校直接责任人员时，其监护人身份不排除第39条处分
    (art17VsArt39BoundaryModel.expected
      ⟨⟨.established, .established, .established, .established⟩,
        .established, .established, .directlyResponsible⟩ =
      ⟨.established, .established⟩) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, by decide, by decide⟩
  · exact ProhibitionsAndLiability.art39DisciplineDue_iff
      c.unitBearsStatutoryDuty c.unitFailedToPerform c.personRoleInUnit
  · cases hb : c.unitBearsStatutoryDuty <;> cases hf : c.unitFailedToPerform <;> cases hr : c.personRoleInUnit <;>
      simp [art17VsArt39BoundaryModel, LegalModel.literal,
        ProhibitionsAndLiability.art39DisciplineDue, ProhibitionsAndLiability.art39TargetRoles,
        hb, hf, hr, FactStatus.and, FactStatus.ofBool]
  · intro hnd
    exact (ProhibitionsAndLiability.art39_exclusion_boundaries
      c.unitBearsStatutoryDuty c.unitFailedToPerform c.personRoleInUnit).2 |> fun h => by
        simpa [art17VsArt39BoundaryModel, LegalModel.literal, hnd] using h
  · intro hstaff
    exact (ProhibitionsAndLiability.art39_exclusion_boundaries
      c.unitBearsStatutoryDuty c.unitFailedToPerform c.personRoleInUnit).1 |> fun h => by
        simpa [art17VsArt39BoundaryModel, LegalModel.literal, hstaff] using h

end CnLaw.Semantics.Constitutional.PatrioticEducation.DutiesAndActors
