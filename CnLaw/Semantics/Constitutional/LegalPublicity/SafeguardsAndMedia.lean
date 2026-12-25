import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.LegalPublicity.SupervisionAndLiability

/-!
# 形式化范围：《中华人民共和国法治宣传教育法》（2025 年 11 月 1 日施行）第五章保障与监督（第 45—56 条）

本模块承接既有 `SupervisionAndLiability.lean`（第 57—58 条普法提示与人大监督），形式化《中华人民共和国法治宣传教育法》（全国目录 `cn_02_054`）第五章“保障与监督”剩余全部 **12 条**（第 45—56 条），补齐整部《法治宣传教育法》（65 条）条号登记。

## 阅读导航
1. **县级以上政府总体部署纳入（第 45 条）**：县级以上人民政府（排除乡镇 `belowCounty`）须同时纳入本地区法治建设总体部署、精神文明建设与平安建设。
2. **人才培养、专家库讲师团与理论研究（第 46—48 条）**：
   - 第 46 条：司法行政部门会同有关部门分层分类培训 + 基层示范人员培养指导双轨。
   - 第 47 条：**强制与任意性精准二分**——司法行政部门**应当**推进专家库与普法讲师团建设，其他部门**可以根据需要**建设本部门特色专家库或讲师团（未建设不构成违法），并鼓励支持四类志愿服务主体。
   - 第 48 条：鼓励支持理论研究与法治传播/法治文化人才培养。
3. **媒体公益普法、法治文艺作品、文化遗产与法治文化场所名录（第 49—52 条）**：
   - 第 49 条：第 1 款国家健全媒体公益普法制度并引导媒体履责，第 2 款报刊、广播、电视等新闻媒体和网络服务提供者通过专栏专题、公益广告、法治新闻**及其他经核定适格形式（“等形式”）**履行公益普法责任。
   - 第 50 条：文旅、新闻出版、广电、电影、网信等部门鼓励支持五类法治文艺与出版视听作品。
   - 第 51 条：县级以上人民政府（排除乡镇）保护利用法治文化相关文物文化遗产并推动中华优秀传统法律文化创造性转化创新性发展。
   - 第 52 条：县级以上人民政府依据国土空间规划统筹建设法治文化场所（第 1 款）+ 司法行政部门建立名录并向社会公布（第 2 款）。
4. **精准普法力戒形式主义、内容准确底线、三轨经费保障与规划评估公开（第 53—56 条）**：
   - 第 53 条：精准普法与“力戒形式主义”并列要件。
   - 第 54 条：创新方式支持（第 1 款）与内容应当准确清楚避免误导公众强制底线（第 2 款）分离刻画。
   - 第 55 条：三轨经费保障精准分流——县级以上人民政府列入本级预算（排除乡镇）、国家机关/群团组织/事业单位合理安排经费、社会资金鼓励引导并依法加强管理（衔接既有第 60 条经费违规责任）。
   - 第 56 条：司法行政部门组织规划实施情况评估并将评估结果向社会公布、接受社会监督。

## 共用计算口径与模型边界
- 复用 `SupervisionAndLiability.lean` 中全仓唯一的 `publicityFamily` 与 `AdminLevel`，不重复声明版别家族。
- 全部事实判定使用强三值 `FactStatus`，引文逐字核对 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.LegalPublicity

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、县级以上政府总体部署纳入（第 45 条） -/

/-- 第 45 条：县级以上人民政府（含国务院与县级以上地方政府，排除低于县级 `belowCounty`）
须将法治宣传教育纳入本地区法治建设总体部署、精神文明建设与平安建设三项规划体系。 -/
@[legal_model] def evalArt45OverallDeployment
    (govLevel : Option AdminLevel)
    (inRuleOfLawPlan inSpiritualCivilization inPeacefulConstruction : FactStatus) : FactStatus :=
  let lvOk : FactStatus := match govLevel with
    | some .stateCouncil | some .countyOrAboveLocal => .established
    | some .belowCounty => .negated
    | none => .undetermined
  FactStatus.all [lvOk, inRuleOfLawPlan, inSpiritualCivilization, inPeacefulConstruction]

@[legal_model] def art45Binding :
    LegalModel (Option AdminLevel → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 45 "1"
      "县级以上人民政府应当将法治宣传教育工作纳入本地区法治建设总体部署，纳入精神文明建设和平安建设。")
    "第 45 条对县级以上人民政府设定三项并列纳入义务；乡镇级（低于县级）不在本条强制纳入层级范围内。"
    "与第 25—26 条“各级人民政府”基层职责形成明确层级边界对照。"
    evalArt45OverallDeployment

/-- 第 45 条全称定理。 -/
theorem art45_overall_deployment_iff
    (lv : Option AdminLevel) (r s p : FactStatus) :
    (evalArt45OverallDeployment lv r s p = .established ↔
        (lv = some .stateCouncil ∨ lv = some .countyOrAboveLocal) ∧
        r = .established ∧ s = .established ∧ p = .established) ∧
    (evalArt45OverallDeployment lv r s p = .negated ↔
        lv = some .belowCounty ∨ r = .negated ∨ s = .negated ∨ p = .negated) := by
  cases lv with
  | none => cases r <;> cases s <;> cases p <;> decide
  | some x => cases x <;> cases r <;> cases s <;> cases p <;> decide

/-! ## 二、人才队伍、专家库讲师团强制/任意二分与理论研究（第 46—48 条） -/

/-- 第 46 条双款核验输出：分层分类人才培训 + 基层示范人员培养支持。 -/
@[legal_model] structure Art46TalentDevelopment where
  tieredTrainingMet : FactStatus
  grassrootsExemplarsMet : FactStatus
  bothMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt46Talent
    (isJusticeAdmin coordinatesTieredTraining cultivatesQualifiedGrassrootsExemplars : FactStatus) :
    Art46TalentDevelopment :=
  let t1 := FactStatus.and isJusticeAdmin coordinatesTieredTraining
  let t2 := FactStatus.and isJusticeAdmin cultivatesQualifiedGrassrootsExemplars
  { tieredTrainingMet := t1
    grassrootsExemplarsMet := t2
    bothMet := FactStatus.and t1 t2 }

@[legal_model] def art46Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → Art46TalentDevelopment) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 46 "1"
      "司法行政部门应当会同有关部门、单位加强法治宣传教育人才队伍建设，分层分类开展培训。")
    "第 46 条两款赋予司法行政部门会同有关部门分层分类培训及在基层群众中培养指导示范人员两项职责。"
    "基层示范人员须具备较好法治素养和基层工作经验并能发挥示范作用。"
    evalArt46Talent
    (supporting := [
      ⟨publicityFamily.source .enacted2025 46 "2"
        "司法行政部门在基层群众中培养具有较好法治素养和基层工作经验，能发挥示范作用的人员，指导、支持其积极开展法治宣传教育，带头参与法治实践。",
       .relatedProvision, "第 46 条第 2 款基层法治示范人员培养与指导支持。"⟩])

/-- 第 46 条全输出全称定理。 -/
theorem art46_talent_full_iff (ja t g : FactStatus) :
    ((evalArt46Talent ja t g).tieredTrainingMet = .established ↔ ja = .established ∧ t = .established) ∧
    ((evalArt46Talent ja t g).tieredTrainingMet = .negated ↔ ja = .negated ∨ t = .negated) ∧
    ((evalArt46Talent ja t g).grassrootsExemplarsMet = .established ↔ ja = .established ∧ g = .established) ∧
    ((evalArt46Talent ja t g).grassrootsExemplarsMet = .negated ↔ ja = .negated ∨ g = .negated) ∧
    ((evalArt46Talent ja t g).bothMet = .established ↔
        ja = .established ∧ t = .established ∧ g = .established) ∧
    ((evalArt46Talent ja t g).bothMet = .negated ↔
        ja = .negated ∨ t = .negated ∨ g = .negated) := by
  cases ja <;> cases t <;> cases g <;> decide

/-- 第 47 条第 1 款区分的部门类别（司法行政部门强制 vs 其他部门按需自选）。 -/
@[legal_model, legal_non_action] inductive ExpertPoolDepartment where
  | justiceAdminDept
  | otherDept
  deriving DecidableEq, Repr

@[legal_model] def art47Departments : LegalModel (List ExpertPoolDepartment) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 47 "1"
      "司法行政部门应当推进法治宣传教育专家库建设，选聘优秀法治人才组成普法讲师团，组织开展法治宣讲活动。其他部门可以根据需要，建设具有部门工作特点的法治宣传教育专家库或者讲师团。")
    "第 47 条第 1 款对司法行政部门设定专家库与讲师团强制建设义务（“应当”），对其他部门仅赋予按需建设权限（“可以根据需要”）。"
    "其他部门未建专家库或讲师团不违反第 47 条第 1 款。"
    [.justiceAdminDept, .otherDept]

@[legal_model] def art47DepartmentsMapping : EnumerationMapping art47Departments :=
  art47Departments.mapAtoms
    [("司法行政部门", .justiceAdminDept),
     ("其他部门", .otherDept)]

/-- 第 47 条第 2 款明列的四类鼓励开展普法志愿服务群体。 -/
@[legal_model, legal_non_action] inductive PublicityVolunteerGroup where
  | stateFunctionary
  | legalEducatorOrResearcher
  | lawStudent
  | legalServiceWorker
  deriving DecidableEq, Repr

@[legal_model] def art47p2VolunteerGroups : LegalModel (List PublicityVolunteerGroup) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 47 "2"
      "鼓励和支持国家工作人员，从事法学教育、研究工作的人员和法学专业学生，以及从事法律服务工作的人员等，开展普法志愿服务，参与有关部门和单位开展的法律咨询、法治讲座等活动。")
    "第 47 条第 2 款明列四类鼓励开展普法志愿服务群体（保留“等”开放性）。"
    "属鼓励支持型志愿参与，不创设强制志愿服务义务。"
    [.stateFunctionary, .legalEducatorOrResearcher, .lawStudent, .legalServiceWorker]

@[legal_model] def art47p2VolunteerGroupsMapping : EnumerationMapping art47p2VolunteerGroups :=
  art47p2VolunteerGroups.mapAtoms
    [("国家工作人员", .stateFunctionary),
     ("从事法学教育、研究工作的人员", .legalEducatorOrResearcher),
     ("法学专业学生", .lawStudent),
     ("从事法律服务工作的人员", .legalServiceWorker)]

/-- 第 47 条第 1 款强制/任意二分输出。 -/
@[legal_model] structure Art47ExpertPoolCheck where
  mandatoryToBuild : FactStatus
  permittedToBuild : FactStatus
  compliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 47 条第 1 款规则：
- 司法行政部门：必须同时推进专家库、组建讲师团并组织宣讲（`builtAndActive`）；
- 其他部门：非强制（`mandatoryToBuild = .negated`），允许按需建设（`permittedToBuild = .established`），无论是否建设均不构成违反本款（`compliant = .established`）。 -/
@[legal_model] def evalArt47ExpertPool
    (dept : Option ExpertPoolDepartment) (builtAndActive : FactStatus) : Art47ExpertPoolCheck :=
  match dept with
  | some .justiceAdminDept =>
    { mandatoryToBuild := .established
      permittedToBuild := .established
      compliant := builtAndActive }
  | some .otherDept =>
    { mandatoryToBuild := .negated
      permittedToBuild := .established
      compliant := .established }
  | none =>
    { mandatoryToBuild := .undetermined
      permittedToBuild := .undetermined
      compliant := .undetermined }

@[legal_model] def art47Binding :
    LegalModel (Option ExpertPoolDepartment → FactStatus → Art47ExpertPoolCheck) :=
  art47Departments.withExpected evalArt47ExpertPool
    "精确区分司法行政部门专家库/讲师团强制义务与其他部门“可以根据需要”的任意性权限。"

/-- 第 47 条全输出全称定理。 -/
theorem art47_expert_pool_full_iff (d : Option ExpertPoolDepartment) (b : FactStatus) :
    ((evalArt47ExpertPool d b).mandatoryToBuild = .established ↔ d = some .justiceAdminDept) ∧
    ((evalArt47ExpertPool d b).mandatoryToBuild = .negated ↔ d = some .otherDept) ∧
    ((evalArt47ExpertPool d b).permittedToBuild = .established ↔ d.isSome) ∧
    ((evalArt47ExpertPool d b).permittedToBuild = .negated ↔ False) ∧
    ((evalArt47ExpertPool d b).compliant = .established ↔
        d = some .otherDept ∨ (d = some .justiceAdminDept ∧ b = .established)) ∧
    ((evalArt47ExpertPool d b).compliant = .negated ↔
        d = some .justiceAdminDept ∧ b = .negated) := by
  cases d with
  | none => cases b <;> decide
  | some k => cases k <;> cases b <;> decide

/-- 第 48 条：法治宣传教育理论研究与相关人才培养支持核验。 -/
@[legal_model] def evalArt48TheoryAndTalent
    (theoryResearchEncouraged communicationCultureTalentCultivated : FactStatus) : FactStatus :=
  FactStatus.and theoryResearchEncouraged communicationCultureTalentCultivated

@[legal_model] def art48Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 48 "1"
      "国家鼓励和支持法治宣传教育理论研究，加强法治传播、法治文化等相关人才培养。")
    "第 48 条并行规定鼓励支持法治宣传教育理论研究与加强法治传播、法治文化等相关人才培养。"
    "国家支持保障性规范。"
    evalArt48TheoryAndTalent

/-- 第 48 条全称定理。 -/
theorem art48_theory_and_talent_iff (r t : FactStatus) :
    (evalArt48TheoryAndTalent r t = .established ↔ r = .established ∧ t = .established) ∧
    (evalArt48TheoryAndTalent r t = .negated ↔ r = .negated ∨ t = .negated) := by
  cases r <;> cases t <;> decide

/-! ## 三、媒体公益普法、文化作品、文化遗产与法治文化场所（第 49—52 条） -/

/-- 第 49 条明列的承担媒体公益普法义务主体类型。 -/
@[legal_model, legal_non_action] inductive MediaPublicitySubject where
  | newspaperAndPeriodical
  | radioBroadcast
  | television
  | networkServiceProvider
  deriving DecidableEq, Repr

@[legal_model] def art49MediaSubjects : LegalModel (List MediaPublicitySubject) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 49 "2"
      "报刊、广播、电视等新闻媒体和网络服务提供者应当通过开设法治专栏专题、刊播法治公益广告、报道法治新闻等形式，加强法治宣传教育。")
    "第 49 条第 2 款对报刊、广播、电视等新闻媒体和网络服务提供者设定公益普法强制义务（“应当”）。"
    "与第 49 条第 1 款国家健全媒体公益普法制度相衔接。"
    [.newspaperAndPeriodical, .radioBroadcast, .television, .networkServiceProvider]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 49 "1"
        "国家健全媒体公益普法制度，引导报刊、广播、电视等新闻媒体和网络服务提供者履行公益普法责任，开展公益法治宣传教育。",
       .relatedProvision, "第 49 条第 1 款国家健全媒体公益普法制度。"⟩])

@[legal_model] def art49MediaSubjectsMapping : EnumerationMapping art49MediaSubjects :=
  art49MediaSubjects.mapAtoms
    [("报刊", .newspaperAndPeriodical),
     ("广播", .radioBroadcast),
     ("电视", .television),
     ("网络服务提供者", .networkServiceProvider)]

/-- 第 49 条两款核验输出：分离第 1 款国家健全制度与引导行为、第 2 款媒体与网络服务提供者公益普法形式履责（保留“等形式”开放入口）。 -/
@[legal_model] structure Art49PublicityCheck where
  stateSystemAndGuidanceCompliant : FactStatus
  mediaDutyCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 49 条两款综合核验：第 1 款核验国家健全媒体公益普法制度与引导履责；
第 2 款在明列三种形式（开设专栏专题、刊播公益广告、报道法治新闻）外显式保留 `otherQualifiedForm`（对应“等形式”），
避免仅采用其他经核定适格形式时被误判否定。 -/
@[legal_model] def evalArt49MediaDuty
    (stateSystemAndGuidance : FactStatus)
    (subject : Option MediaPublicitySubject)
    (hasLegalColumn broadcastsPublicAds reportsLegalNews otherQualifiedForm : FactStatus) :
    Art49PublicityCheck :=
  let sOk : FactStatus := match subject with
    | some _ => .established
    | none => .undetermined
  let formMet :=
    FactStatus.or hasLegalColumn
      (FactStatus.or broadcastsPublicAds (FactStatus.or reportsLegalNews otherQualifiedForm))
  { stateSystemAndGuidanceCompliant := stateSystemAndGuidance
    mediaDutyCompliant := FactStatus.and sOk formMet }

@[legal_model] def art49Binding :
    LegalModel (FactStatus → Option MediaPublicitySubject → FactStatus → FactStatus → FactStatus → FactStatus → Art49PublicityCheck) :=
  art49MediaSubjects.withExpected evalArt49MediaDuty
    "第 1 款核验国家健全媒体公益普法制度与引导行为；第 2 款核验新闻媒体和网络服务提供者通过三类明列形式或其他经核定适格形式（“等形式”）履行公益普法义务。"

/-- 第 49 条全输出全称定理（含前三项全否时第四项其他适格形式为是/否/未知三态对照）。 -/
theorem art49_media_duty_iff
    (sys : FactStatus) (s : Option MediaPublicitySubject) (c a n o : FactStatus) :
    ((evalArt49MediaDuty sys s c a n o).stateSystemAndGuidanceCompliant = sys) ∧
    ((evalArt49MediaDuty sys s c a n o).mediaDutyCompliant = .established ↔
        s.isSome ∧ (c = .established ∨ a = .established ∨ n = .established ∨ o = .established)) ∧
    ((evalArt49MediaDuty sys s c a n o).mediaDutyCompliant = .negated ↔
        c = .negated ∧ a = .negated ∧ n = .negated ∧ o = .negated) ∧
    ((evalArt49MediaDuty sys (some .networkServiceProvider) .negated .negated .negated .established).mediaDutyCompliant = .established) ∧
    ((evalArt49MediaDuty sys (some .networkServiceProvider) .negated .negated .negated .negated).mediaDutyCompliant = .negated) ∧
    ((evalArt49MediaDuty sys (some .networkServiceProvider) .negated .negated .negated .undetermined).mediaDutyCompliant = .undetermined) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, ?_⟩
  · dsimp only [evalArt49MediaDuty]
    cases s with
    | none => cases c <;> cases a <;> cases n <;> cases o <;> decide
    | some k => cases k <;> cases c <;> cases a <;> cases n <;> cases o <;> decide
  · dsimp only [evalArt49MediaDuty]
    cases s with
    | none => cases c <;> cases a <;> cases n <;> cases o <;> decide
    | some k => cases k <;> cases c <;> cases a <;> cases n <;> cases o <;> decide
  · dsimp only [evalArt49MediaDuty]; decide
  · dsimp only [evalArt49MediaDuty]; decide
  · dsimp only [evalArt49MediaDuty]; decide

/-- 第 50 条明列的五类法治文化主管部门。 -/
@[legal_model, legal_non_action] inductive CulturePublicityDept where
  | cultureAndTourism
  | pressAndPublication
  | radioAndTelevision
  | filmAdmin
  | cyberspaceAdmin
  deriving DecidableEq, Repr

@[legal_model] def art50CultureDepts : LegalModel (List CulturePublicityDept) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 50 "1"
      "文化和旅游、新闻出版、广播电视、电影、网信等部门应当加强法治文化建设，鼓励和支持优秀法治文艺作品、出版物、广播电视、电影和网络视听作品的创作生产和宣传推广。")
    "第 50 条明列文旅、新闻出版、广播电视、电影、网信等部门加强法治文化建设并鼓励支持优秀法治文艺及视听作品创作推广。"
    "原文保留“等部门”开放性。"
    [.cultureAndTourism, .pressAndPublication, .radioAndTelevision, .filmAdmin, .cyberspaceAdmin]

@[legal_model] def art50CultureDeptsMapping : EnumerationMapping art50CultureDepts :=
  art50CultureDepts.mapAtoms
    [("文化和旅游", .cultureAndTourism),
     ("新闻出版", .pressAndPublication),
     ("广播电视", .radioAndTelevision),
     ("电影", .filmAdmin),
     ("网信", .cyberspaceAdmin)]

/-- 第 50 条法治文化建设与作品支持核验。 -/
@[legal_model] def evalArt50CultureConstruction
    (dept : Option CulturePublicityDept) (strengthensCulture supportsCreationAndPromotion : FactStatus) :
    FactStatus :=
  let dOk : FactStatus := match dept with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [dOk, strengthensCulture, supportsCreationAndPromotion]

@[legal_model] def art50Binding :
    LegalModel (Option CulturePublicityDept → FactStatus → FactStatus → FactStatus) :=
  art50CultureDepts.withExpected evalArt50CultureConstruction
    "文旅、新闻出版、广电、电影、网信等部门加强法治文化建设并鼓励支持优秀法治作品创作生产和宣传推广时，符合第 50 条要求。"

/-- 第 50 条全称定理。 -/
theorem art50_culture_construction_iff (d : Option CulturePublicityDept) (s p : FactStatus) :
    (evalArt50CultureConstruction d s p = .established ↔
        d.isSome ∧ s = .established ∧ p = .established) ∧
    (evalArt50CultureConstruction d s p = .negated ↔
        s = .negated ∨ p = .negated) := by
  cases d with
  | none => cases s <;> cases p <;> decide
  | some k => cases k <;> cases s <;> cases p <;> decide

/-- 第 51 条：县级以上人民政府法治文化遗产保护利用职责（排除乡镇 `belowCounty`）。 -/
@[legal_model] def evalArt51CulturalHeritage
    (govLevel : Option AdminLevel)
    (protectsLegalRelics promotesRepresentativeFigures advancesTraditionalLegalCulture : FactStatus) :
    FactStatus :=
  let lvOk : FactStatus := match govLevel with
    | some .stateCouncil | some .countyOrAboveLocal => .established
    | some .belowCounty => .negated
    | none => .undetermined
  FactStatus.all [lvOk, protectsLegalRelics, promotesRepresentativeFigures, advancesTraditionalLegalCulture]

@[legal_model] def art51Binding :
    LegalModel (Option AdminLevel → FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 51 "1"
      "县级以上人民政府应当加强对法治文化相关文物等文化遗产的保护和利用，宣传代表性人物的事迹和精神，弘扬社会主义法治文化，推动中华优秀传统法律文化的创造性转化、创新性发展。")
    "第 51 条对县级以上人民政府设定法治文化遗产保护利用、宣传代表人物事迹精神及传承转化中华优秀传统法律文化职责。"
    "乡镇级人民政府不在本条强制主体范围内。"
    evalArt51CulturalHeritage

/-- 第 51 条全称定理。 -/
theorem art51_cultural_heritage_iff (lv : Option AdminLevel) (r f t : FactStatus) :
    (evalArt51CulturalHeritage lv r f t = .established ↔
        (lv = some .stateCouncil ∨ lv = some .countyOrAboveLocal) ∧
        r = .established ∧ f = .established ∧ t = .established) ∧
    (evalArt51CulturalHeritage lv r f t = .negated ↔
        lv = some .belowCounty ∨ r = .negated ∨ f = .negated ∨ t = .negated) := by
  cases lv with
  | none => cases r <;> cases f <;> cases t <;> decide
  | some x => cases x <;> cases r <;> cases f <;> cases t <;> decide

/-- 第 52 条双款职责输出：县级以上政府规划建设法治文化场所 + 司法行政部门建立并向社会公布名录。 -/
@[legal_model] structure Art52CulturalVenuesCheck where
  govVenuePlanningMet : FactStatus
  directoryPublishedMet : FactStatus
  bothMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt52CulturalVenues
    (govLevel : Option AdminLevel)
    (followsSpatialPlan embedsRuleOfLawElements
     directoryEstablished publishedToPublic : FactStatus) : Art52CulturalVenuesCheck :=
  let lvOk : FactStatus := match govLevel with
    | some .stateCouncil | some .countyOrAboveLocal => .established
    | some .belowCounty => .negated
    | none => .undetermined
  let p1 := FactStatus.all [lvOk, followsSpatialPlan, embedsRuleOfLawElements]
  let p2 := FactStatus.and directoryEstablished publishedToPublic
  { govVenuePlanningMet := p1
    directoryPublishedMet := p2
    bothMet := FactStatus.and p1 p2 }

@[legal_model] def art52Binding :
    LegalModel (Option AdminLevel → FactStatus → FactStatus → FactStatus → FactStatus → Art52CulturalVenuesCheck) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 52 "1"
      "县级以上人民政府应当依据国土空间规划，因地制宜统筹规划、建设法治文化场所，在公共设施建设和公共空间利用时体现法治元素。")
    "第 52 条区分县级以上人民政府依国土空间规划建设法治文化场所义务（第 1 款）与司法行政部门建立名录并向社会公布义务（第 2 款）。"
    "第 2 款“向社会公布”未设保密除外条款，建立名录但未公布仍为不合规。"
    evalArt52CulturalVenues
    (supporting := [
      ⟨publicityFamily.source .enacted2025 52 "2" "司法行政部门应当建立法治文化场所名录，向社会公布。",
       .relatedProvision, "第 52 条第 2 款法治文化场所名录建立与向社会公布义务。"⟩])

/-- 第 52 条全输出全称定理。 -/
theorem art52_cultural_venues_full_iff
    (lv : Option AdminLevel) (sp el de pub : FactStatus) :
    ((evalArt52CulturalVenues lv sp el de pub).govVenuePlanningMet = .established ↔
        (lv = some .stateCouncil ∨ lv = some .countyOrAboveLocal) ∧
        sp = .established ∧ el = .established) ∧
    ((evalArt52CulturalVenues lv sp el de pub).govVenuePlanningMet = .negated ↔
        lv = some .belowCounty ∨ sp = .negated ∨ el = .negated) ∧
    ((evalArt52CulturalVenues lv sp el de pub).directoryPublishedMet = .established ↔
        de = .established ∧ pub = .established) ∧
    ((evalArt52CulturalVenues lv sp el de pub).directoryPublishedMet = .negated ↔
        de = .negated ∨ pub = .negated) ∧
    ((evalArt52CulturalVenues lv sp el de pub).bothMet = .established ↔
        (lv = some .stateCouncil ∨ lv = some .countyOrAboveLocal) ∧
        sp = .established ∧ el = .established ∧ de = .established ∧ pub = .established) ∧
    ((evalArt52CulturalVenues lv sp el de pub).bothMet = .negated ↔
        lv = some .belowCounty ∨ sp = .negated ∨ el = .negated ∨ de = .negated ∨ pub = .negated) := by
  cases lv with
  | none => cases sp <;> cases el <;> cases de <;> cases pub <;> decide
  | some x => cases x <;> cases sp <;> cases el <;> cases de <;> cases pub <;> decide

/-! ## 四、精准普法、内容准确底线、三轨经费保障与规划评估公开（第 53—56 条） -/

/-- 第 53 条：精准普法与力戒形式主义核验。 -/
@[legal_model] def evalArt53TargetedEffectiveness
    (hasStatutoryPublicityDuty tailoredToNeeds avoidsFormalism : FactStatus) : FactStatus :=
  FactStatus.all [hasStatutoryPublicityDuty, tailoredToNeeds, avoidsFormalism]

@[legal_model] def art53Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 53 "1"
      "负有法治宣传教育职责的部门、单位应当根据不同地区、行业、群体的法治需求精准开展法治宣传教育，采取生动活泼、通俗易懂、群众喜闻乐见的形式和方法，发挥法治人物、见义勇为人员等典型示范作用，讲好中国宪法故事、中国法治故事，增强法治宣传教育的针对性和实效性，力戒形式主义。")
    "第 53 条对负有普法职责的部门、单位设定精准对接需求、增强实效性与力戒形式主义并列要求。"
    "流于形式主义即否定第 53 条合规。"
    evalArt53TargetedEffectiveness

/-- 第 53 条全称定理。 -/
theorem art53_targeted_effectiveness_iff (d t f : FactStatus) :
    (evalArt53TargetedEffectiveness d t f = .established ↔
        d = .established ∧ t = .established ∧ f = .established) ∧
    (evalArt53TargetedEffectiveness d t f = .negated ↔
        d = .negated ∨ t = .negated ∨ f = .negated) := by
  cases d <;> cases t <;> cases f <;> decide

/-- 第 54 条双款核验输出：分离第 1 款鼓励创新与第 2 款内容准确清楚避免误导强制底线。 -/
@[legal_model] structure Art54InnovationAndAccuracy where
  innovationSupported : FactStatus
  contentAccuracyCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt54InnovationAndAccuracy
    (usesNewTechOrAccessibleMethod accurateAndClear avoidsMisleadingPublic : FactStatus) :
    Art54InnovationAndAccuracy :=
  { innovationSupported := usesNewTechOrAccessibleMethod
    contentAccuracyCompliant := FactStatus.and accurateAndClear avoidsMisleadingPublic }

@[legal_model] def art54Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → Art54InnovationAndAccuracy) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 54 "2"
      "法治宣传教育的内容应当准确、清楚，避免误导公众。")
    "第 54 条第 1 款鼓励运用新平台新技术新产品与无障碍方式创新形式；第 2 款设定内容准确、清楚且避免误导公众的强制底线。"
    "创新形式不豁免第 2 款内容准确清楚底线。"
    evalArt54InnovationAndAccuracy
    (supporting := [
      ⟨publicityFamily.source .enacted2025 54 "1"
        "鼓励创新法治宣传教育形式和方法，支持运用新平台新技术新产品和无障碍方式开展法治宣传教育。",
       .relatedProvision, "第 54 条第 1 款鼓励创新与无障碍技术应用。"⟩])

/-- 第 54 条全输出全称定理。 -/
theorem art54_innovation_and_accuracy_iff (i a m : FactStatus) :
    ((evalArt54InnovationAndAccuracy i a m).innovationSupported = .established ↔ i = .established) ∧
    ((evalArt54InnovationAndAccuracy i a m).innovationSupported = .negated ↔ i = .negated) ∧
    ((evalArt54InnovationAndAccuracy i a m).contentAccuracyCompliant = .established ↔
        a = .established ∧ m = .established) ∧
    ((evalArt54InnovationAndAccuracy i a m).contentAccuracyCompliant = .negated ↔
        a = .negated ∨ m = .negated) := by
  cases i <;> cases a <;> cases m <;> decide

/-- 第 55 条三款区分的三类经费保障主体/资金通道。 -/
@[legal_model, legal_non_action] inductive FundingTrack where
  | countyOrAboveGovernmentBudget
  | organMassOrgOrInstitutionArrangement
  | socialFunds
  deriving DecidableEq, Repr

@[legal_model] def art55FundingTracks : LegalModel (List FundingTrack) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 55 "1"
      "县级以上人民政府应当将法治宣传教育经费列入本级预算，加强资金管理，提高资金使用效益，保障法治宣传教育工作需要。")
    "第 55 条三款建立“县级以上政府列入本级预算并加强资金管理 + 国家机关/群团组织/事业单位合理安排经费保障工作开展 + 国家鼓励引导社会资金参与并依法加强管理”三轨经费保障体系。"
    "第 1 款与第 3 款原文均明文包含资金管理要求；第 2 款仅要求单位合理安排经费、保障工作开展，不含将资金管理合规并入单位安排义务的独立转致。单位若另有违反经费管理规定之情形，应另依第 60 条独立核验，不得单据此否定先前的第 2 款安排事实。"
    [.countyOrAboveGovernmentBudget, .organMassOrgOrInstitutionArrangement, .socialFunds]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 55 "2"
        "国家机关、群团组织、事业单位应当合理安排经费，保障法治宣传教育工作开展。",
       .relatedProvision, "第 55 条第 2 款国家机关、群团组织、事业单位合理安排经费、保障法治宣传教育工作开展。"⟩,
      ⟨publicityFamily.source .enacted2025 55 "3"
        "国家鼓励、引导社会资金参与法治宣传教育工作，并依法加强管理。",
       .relatedProvision, "第 55 条第 3 款社会资金参与与依法管理。"⟩])

@[legal_model] def art55FundingTracksMapping : EnumerationMapping art55FundingTracks :=
  art55FundingTracks.mapAtoms
    [("列入本级预算", .countyOrAboveGovernmentBudget),
     ("国家机关、群团组织、事业单位", .organMassOrgOrInstitutionArrangement),
     ("社会资金", .socialFunds)]

/-- 第 55 条三轨经费保障分轨事实输入：
1. 政府预算轨（第 1 款）：县级以上政府层级 + 列入本级预算 + 加强资金管理（`managedLawfully`）；
2. 单位合理安排轨（第 2 款）：仅由 `unitReasonablyArranged` 决定，该字段综合表示“合理安排经费，保障法治宣传教育工作开展”的本款自身履行事实，不耦合第 1/3 款或第 60 条的 `managedLawfully`；
3. 社会资金轨（第 3 款）：国家鼓励引导社会资金参与 + 依法加强管理（`managedLawfully`，独立于实际是否已筹集或出资 `socialFundsContributed`）。 -/
@[legal_model] structure Art55FundingFacts where
  track : FundingTrack
  govLevel : Option AdminLevel
  govBudgetIncluded : FactStatus
  /-- 综合表示第 55 条第 2 款“合理安排经费，保障法治宣传教育工作开展”的单位安排与保障事实。 -/
  unitReasonablyArranged : FactStatus
  stateEncouragesAndGuidesSocialFunds : FactStatus
  socialFundsContributed : FactStatus
  /-- 第 1 款政府资金管理与第 3 款社会资金依法管理的合规状态（不参与第 2 款单位安排轨判定；第 60 条经费管理违规责任另行独立核验）。 -/
  managedLawfully : FactStatus

/-- 第 55 条三轨经费保障分轨合规核验：
- 第 1 轨（政府预算轨）核验县级以上层级、列入本级预算与加强资金管理；
- 第 2 轨（单位安排轨）仅依第 2 款自身事实 `unitReasonablyArranged` 判定，与 `managedLawfully` 严格解耦；
- 第 3 轨（社会资金轨）严格核验国家鼓励引导与依法管理，不以实际筹资或预算安排为前提。 -/
@[legal_model] def evalArt55Funding (f : Art55FundingFacts) : FactStatus :=
  match f.track with
  | .countyOrAboveGovernmentBudget =>
    let lvOk : FactStatus := match f.govLevel with
      | some .stateCouncil | some .countyOrAboveLocal => .established
      | some .belowCounty => .negated
      | none => .undetermined
    FactStatus.all [lvOk, f.govBudgetIncluded, f.managedLawfully]
  | .organMassOrgOrInstitutionArrangement =>
    f.unitReasonablyArranged
  | .socialFunds =>
    FactStatus.and f.stateEncouragesAndGuidesSocialFunds f.managedLawfully

@[legal_model] def art55Binding :
    LegalModel (Art55FundingFacts → FactStatus) :=
  art55FundingTracks.withExpected evalArt55Funding
    "按第 55 条三轨分别核验：第 1 轨核县级以上政府列入本级预算并加强资金管理；第 2 轨仅核国家机关/群团/事业单位是否合理安排经费并保障普法开展（`unitReasonablyArranged` 已包含“保障开展”，不将 `managedLawfully` 强加于第 2 款，另有经费管理违规另依第 60 条独立审查）；第 3 轨核社会资金国家鼓励引导与依法管理（不要求实际出资或预算安排）。"

/-- 第 55 条三轨分流全称定理（明确第 2 轨不受 `managedLawfully` 约束，并保留社会资金轨鼓励已做但未实际出资、实际出资但鼓励未核两项对照；违反经费管理规定之第 60 条无通报批评档另见 `SupervisionAndLiability.art60_no_circulate_criticism_tier`）。 -/
theorem art55_funding_iff (f : Art55FundingFacts) :
    (evalArt55Funding f = .established ↔
        (f.track = .countyOrAboveGovernmentBudget ∧
          (f.govLevel = some .stateCouncil ∨ f.govLevel = some .countyOrAboveLocal) ∧
          f.govBudgetIncluded = .established ∧
          f.managedLawfully = .established) ∨
        (f.track = .organMassOrgOrInstitutionArrangement ∧
          f.unitReasonablyArranged = .established) ∨
        (f.track = .socialFunds ∧
          f.stateEncouragesAndGuidesSocialFunds = .established ∧
          f.managedLawfully = .established)) ∧
    (evalArt55Funding f = .negated ↔
        (f.track = .countyOrAboveGovernmentBudget ∧
          (f.govLevel = some .belowCounty ∨ f.govBudgetIncluded = .negated ∨
            f.managedLawfully = .negated)) ∨
        (f.track = .organMassOrgOrInstitutionArrangement ∧
          f.unitReasonablyArranged = .negated) ∨
        (f.track = .socialFunds ∧
          (f.stateEncouragesAndGuidesSocialFunds = .negated ∨
            f.managedLawfully = .negated))) ∧
    (evalArt55Funding ⟨.socialFunds, none, .negated, .negated, .established, .negated, .established⟩ = .established) ∧
    (evalArt55Funding ⟨.socialFunds, none, .negated, .negated, .undetermined, .established, .established⟩ = .undetermined) := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · cases f with
    | mk tr lv gb ua enc contrib mgmt =>
      cases tr with
      | countyOrAboveGovernmentBudget =>
        cases lv with
        | none => cases gb <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.all, FactStatus.and]
        | some x => cases x <;> cases gb <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.all, FactStatus.and]
      | organMassOrgOrInstitutionArrangement =>
        cases ua <;> simp [evalArt55Funding]
      | socialFunds =>
        cases enc <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.and]
  · cases f with
    | mk tr lv gb ua enc contrib mgmt =>
      cases tr with
      | countyOrAboveGovernmentBudget =>
        cases lv with
        | none => cases gb <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.all, FactStatus.and]
        | some x => cases x <;> cases gb <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.all, FactStatus.and]
      | organMassOrgOrInstitutionArrangement =>
        cases ua <;> simp [evalArt55Funding]
      | socialFunds =>
        cases enc <;> cases mgmt <;> simp [evalArt55Funding, FactStatus.and]

/-- 第 55 条第 2 款解耦全称不变性与反例排除见证：
1. 对任意其他字段与任意 `managedLawfully` 取值 `m1 m2`，单改资金管理合规字段绝不翻转第 2 款单位安排轨结果；
2. 事业单位已合理安排经费并保障普法开展时，无论 `managedLawfully` 为 `.established`、`.undetermined` 或 `.negated`（后者须另依第 60 条独立审查），第 2 款结果均保持 `.established`；未安排或未核定时分别返回 `.negated` 与 `.undetermined`。 -/
theorem art55p2_unit_arrangement_independent_of_managed_lawfully
    (lv : Option AdminLevel) (gb ua enc contrib m1 m2 : FactStatus) :
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, lv, gb, ua, enc, contrib, m1⟩ =
      evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, lv, gb, ua, enc, contrib, m2⟩ ∧
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, none, .negated, .established, .negated, .negated, .established⟩ = .established ∧
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, none, .negated, .established, .negated, .negated, .undetermined⟩ = .established ∧
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, none, .negated, .established, .negated, .negated, .negated⟩ = .established ∧
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, none, .negated, .negated, .negated, .negated, .established⟩ = .negated ∧
    evalArt55Funding ⟨.organMassOrgOrInstitutionArrangement, none, .negated, .undetermined, .negated, .negated, .established⟩ = .undetermined := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 第 56 条：司法行政部门组织规划实施评估并向社会公布结果、接受社会监督核验。 -/
@[legal_model] structure Art56PlanEvaluationCheck where
  evaluationConducted : FactStatus
  resultsPublishedAndSupervised : FactStatus
  allCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt56PlanEvaluation
    (isJusticeAdmin evaluationOrganized resultsPublished acceptsSocialSupervision : FactStatus) :
    Art56PlanEvaluationCheck :=
  let c1 := FactStatus.and isJusticeAdmin evaluationOrganized
  let c2 := FactStatus.all [isJusticeAdmin, resultsPublished, acceptsSocialSupervision]
  { evaluationConducted := c1
    resultsPublishedAndSupervised := c2
    allCompliant := FactStatus.and c1 c2 }

@[legal_model] def art56Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art56PlanEvaluationCheck) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 56 "1"
      "司法行政部门组织对法治宣传教育规划实施情况进行评估，并将评估结果向社会公布，接受社会监督。")
    "第 56 条要求司法行政部门组织规划实施情况评估，并将评估结果向社会公布、接受社会监督；仅内部评估而未向社会公布不满足本条完整义务。"
    "本条与第 52 条第 2 款同样未设置保密除外条款。"
    evalArt56PlanEvaluation

/-- 第 56 条全输出全称定理。 -/
theorem art56_plan_evaluation_full_iff (ja ev pub sup : FactStatus) :
    ((evalArt56PlanEvaluation ja ev pub sup).evaluationConducted = .established ↔
        ja = .established ∧ ev = .established) ∧
    ((evalArt56PlanEvaluation ja ev pub sup).evaluationConducted = .negated ↔
        ja = .negated ∨ ev = .negated) ∧
    ((evalArt56PlanEvaluation ja ev pub sup).resultsPublishedAndSupervised = .established ↔
        ja = .established ∧ pub = .established ∧ sup = .established) ∧
    ((evalArt56PlanEvaluation ja ev pub sup).resultsPublishedAndSupervised = .negated ↔
        ja = .negated ∨ pub = .negated ∨ sup = .negated) ∧
    ((evalArt56PlanEvaluation ja ev pub sup).allCompliant = .established ↔
        ja = .established ∧ ev = .established ∧ pub = .established ∧ sup = .established) ∧
    ((evalArt56PlanEvaluation ja ev pub sup).allCompliant = .negated ↔
        ja = .negated ∨ ev = .negated ∨ pub = .negated ∨ sup = .negated) := by
  cases ja <;> cases ev <;> cases pub <;> cases sup <;> decide

/-! ## 五、按款核对保障与监督事项

下列类型标识原规则的核验对象和事实分项。明列次序用于原文定位，不据此增设履行顺序，
也不把开放举例变为全部必选。第 47、48、54、55 条的 permission 沿用抽取关系，
鼓励和支持的规范性质仍依各款解释。
-/

/-- 第 45 条第 1 款。三项纳入范围，与总体部署核验的三个事实一一对应。 -/
@[legal_model, legal_non_action] inductive DeploymentDomain where
  | localPlan | spiritualCivilization | peacefulConstruction
  deriving DecidableEq, Repr

@[legal_model] def deploymentDomainText : LegalModel (List DeploymentDomain) :=
  art45Binding.withExpected [.localPlan, .spiritualCivilization, .peacefulConstruction]
    "三项纳入范围，与总体部署核验的三个事实一一对应。"

@[legal_model] def deploymentDomainTerms : EnumerationMapping deploymentDomainText :=
  deploymentDomainText.mapAtoms
    [("县级以上人民政府应当将法治宣传教育工作纳入本地区法治建设总体部署", .localPlan),
     ("纳入精神文明建设", .spiritualCivilization),
     ("和平安建设", .peacefulConstruction)]

@[norm_projection] def deploymentDomainProjection : EnumerationProjection deploymentDomainText :=
  deploymentDomainTerms.statement .duty "县级以上人民政府"
    (decode := fun text => do
      let [plan, other] := text.splitOn "，" | none
      let first ← deploymentDomainTerms.decodeWrapped "县级以上人民政府应当" "" plan
      let rest ← deploymentDomainTerms.decodeParts "和" ["", "和"] other
      return first ++ rest)

/-- 第 46 条第 1 款。会同建设及分层分类培训共同构成第一款培训事实。 -/
@[legal_model, legal_non_action] inductive TalentTrainingField where
  | jointWorkforce | tieredTraining
  deriving DecidableEq, Repr

@[legal_model] def talentTrainingFieldText : LegalModel (List TalentTrainingField) :=
  art46Binding.withExpected [.jointWorkforce, .tieredTraining]
    "会同建设及分层分类培训共同构成第一款培训事实。"

@[legal_model] def talentTrainingFieldTerms : EnumerationMapping talentTrainingFieldText :=
  talentTrainingFieldText.mapAtoms
    [("司法行政部门应当会同有关部门、单位加强法治宣传教育人才队伍建设", .jointWorkforce),
     ("分层分类开展培训", .tieredTraining)]

@[norm_projection] def talentTrainingFieldProjection : EnumerationProjection talentTrainingFieldText :=
  talentTrainingFieldTerms.statement .duty "司法行政部门"
    (decode := talentTrainingFieldTerms.decodeParts "，" ["司法行政部门应当", ""])

/-- 第 46 条第 2 款。基层人员的素养、经验与示范能力均须核实，指导支持涉及普法和带头实践。 -/
@[legal_model, legal_non_action] inductive GrassrootsTalentField where
  | literacy | experience | exemplaryCapacity | guidanceAndSupport | leadingPractice
  deriving DecidableEq, Repr

@[legal_model] def grassrootsTalentFieldText : LegalModel (List GrassrootsTalentField) :=
  art46Binding.atSource
    (publicityFamily.source .enacted2025 46 "2"
      "司法行政部门在基层群众中培养具有较好法治素养和基层工作经验，能发挥示范作用的人员，指导、支持其积极开展法治宣传教育，带头参与法治实践。")
    [.literacy, .experience, .exemplaryCapacity, .guidanceAndSupport, .leadingPractice]
    "基层人员的素养、经验与示范能力均须核实，指导支持涉及普法和带头实践。"

@[legal_model] def grassrootsTalentFieldTerms : EnumerationMapping grassrootsTalentFieldText :=
  grassrootsTalentFieldText.mapAtoms
    [("司法行政部门在基层群众中培养具有较好法治素养", .literacy),
     ("和基层工作经验", .experience),
     ("能发挥示范作用的人员", .exemplaryCapacity),
     ("指导、支持其积极开展法治宣传教育", .guidanceAndSupport),
     ("带头参与法治实践", .leadingPractice)]

@[norm_projection] def grassrootsTalentFieldProjection : EnumerationProjection grassrootsTalentFieldText :=
  grassrootsTalentFieldTerms.statement .duty "司法行政部门"
    (decode := fun text => do
      let [skills, capacity, support, practice] := text.splitOn "，" | none
      let qualifications ← grassrootsTalentFieldTerms.decodeParts "和" ["司法行政部门", "和"] skills
      let duties ← [capacity, support, practice].mapM grassrootsTalentFieldTerms.decode
      return qualifications ++ duties.flatten)

/-- 第 47 条第 1 款。司法行政部门的三项工作共同构成 builtAndActive。 -/
@[legal_model, legal_non_action] inductive ExpertPoolField where
  | poolDevelopment | lecturerSelection | publicLectures
  deriving DecidableEq, Repr

@[legal_model] def expertPoolFieldText : LegalModel (List ExpertPoolField) :=
  art47Binding.withExpected [.poolDevelopment, .lecturerSelection, .publicLectures]
    "司法行政部门的三项工作共同构成 builtAndActive。"

@[legal_model] def expertPoolFieldTerms : EnumerationMapping expertPoolFieldText :=
  expertPoolFieldText.mapAtoms
    [("司法行政部门应当推进法治宣传教育专家库建设", .poolDevelopment),
     ("选聘优秀法治人才组成普法讲师团", .lecturerSelection),
     ("组织开展法治宣讲活动", .publicLectures)]

@[norm_projection] def expertPoolFieldProjection : EnumerationProjection expertPoolFieldText :=
  expertPoolFieldTerms.statement .duty "司法行政部门"
    (decode := expertPoolFieldTerms.decodeParts "，" ["司法行政部门应当", "", ""])
    (paragraphRelations := [.duty, .permission])

/-- 第 47 条第 1 款。其他部门按需建设的两类选择，不推定实际需要，亦不要求兼建。 -/
@[legal_model, legal_non_action] inductive DepartmentalResource where
  | specializedPool | specializedLecturers
  deriving DecidableEq, Repr

@[legal_model] def departmentalResourceText : LegalModel (List DepartmentalResource) :=
  art47Binding.withExpected [.specializedPool, .specializedLecturers]
    "其他部门按需建设的两类选择，不推定实际需要，亦不要求兼建。"

@[legal_model] def departmentalResourceTerms : EnumerationMapping departmentalResourceText :=
  departmentalResourceText.mapAtoms
    [("其他部门可以根据需要，建设具有部门工作特点的法治宣传教育专家库", .specializedPool),
     ("或者讲师团", .specializedLecturers)]

@[norm_projection] def departmentalResourceProjection : EnumerationProjection departmentalResourceText :=
  departmentalResourceTerms.statement .permission "其他部门"
    (decode := departmentalResourceTerms.decodeParts "或者" ["其他部门", "或者"])
    (prerequisites := ["根据需要"])
    (paragraphRelations := [.duty, .permission])

/-- 第 47 条第 2 款。志愿服务与参与有关部门、单位活动均属鼓励支持，活动示例开放。 -/
@[legal_model, legal_non_action] inductive VolunteerActivity where
  | volunteerService | consultation | lectureOrSimilar
  deriving DecidableEq, Repr

@[legal_model] def volunteerActivityText : LegalModel (List VolunteerActivity) :=
  art47p2VolunteerGroups.withExpected [.volunteerService, .consultation, .lectureOrSimilar]
    "志愿服务与参与有关部门、单位活动均属鼓励支持，活动示例开放。"

@[legal_model] def volunteerActivityTerms : EnumerationMapping volunteerActivityText :=
  volunteerActivityText.mapAtoms
    [("开展普法志愿服务", .volunteerService),
     ("参与有关部门和单位开展的法律咨询", .consultation),
     ("法治讲座等活动", .lectureOrSimilar)]

@[norm_projection] def volunteerActivityProjection : EnumerationProjection volunteerActivityText :=
  volunteerActivityTerms.statement .permission "国家工作人员，从事法学教育、研究工作的人员和法学专业学生，以及从事法律服务工作的人员等"
    (decode := fun text => do
      let [service, activities] := text.splitOn "，" | none
      let main ← volunteerActivityTerms.decode service
      let examples ← volunteerActivityTerms.decodeParts "、" ["", ""] activities
      return main ++ examples)

/-- 第 48 条第 1 款。理论研究支持和人才培养分别核验，传播与文化为人才方向示例。 -/
@[legal_model, legal_non_action] inductive ResearchSupportField where
  | theory | communication | cultureAndRelated
  deriving DecidableEq, Repr

@[legal_model] def researchSupportFieldText : LegalModel (List ResearchSupportField) :=
  art48Binding.withExpected [.theory, .communication, .cultureAndRelated]
    "理论研究支持和人才培养分别核验，传播与文化为人才方向示例。"

@[legal_model] def researchSupportFieldTerms : EnumerationMapping researchSupportFieldText :=
  researchSupportFieldText.mapAtoms
    [("国家鼓励和支持法治宣传教育理论研究", .theory),
     ("加强法治传播", .communication),
     ("法治文化等相关人才培养", .cultureAndRelated)]

@[norm_projection] def researchSupportFieldProjection : EnumerationProjection researchSupportFieldText :=
  researchSupportFieldTerms.statement .permission "国家"
    (decode := fun text => do
      let [research, talent] := text.splitOn "，" | none
      let support ← researchSupportFieldTerms.decodeWrapped "国家" "" research
      let fields ← researchSupportFieldTerms.decodeParts "、" ["", ""] talent
      return support ++ fields)

/-- 第 49 条第 1 款。国家制度建设与引导履责。抽取事项省略媒体举例和公益宣传目的，二者仅由原文引句核对。 -/
@[legal_model, legal_non_action] inductive MediaGuidanceField where
  | publicInterestSystem | guidanceForPublicEducation
  deriving DecidableEq, Repr

@[legal_model] def mediaGuidanceFieldText : LegalModel (List MediaGuidanceField) :=
  art49Binding.atSource
    (publicityFamily.source .enacted2025 49 "1"
      "国家健全媒体公益普法制度，引导报刊、广播、电视等新闻媒体和网络服务提供者履行公益普法责任，开展公益法治宣传教育。")
    [.publicInterestSystem, .guidanceForPublicEducation]
    "国家制度建设与引导履责。抽取事项省略媒体举例和公益宣传目的，二者仅由原文引句核对。"

@[legal_model] def mediaGuidanceFieldTerms : EnumerationMapping mediaGuidanceFieldText :=
  mediaGuidanceFieldText.mapAtoms
    [("国家健全媒体公益普法制度", .publicInterestSystem),
     ("引导报刊、广播、电视等新闻媒体和网络服务提供者履行公益普法责任，开展公益法治宣传教育", .guidanceForPublicEducation)]

@[norm_projection] def mediaGuidanceFieldProjection : EnumerationProjection mediaGuidanceFieldText :=
  mediaGuidanceFieldTerms.statement .duty "国家"
    (decode := fun text => do
      let [system, guidance] := text.splitOn "，" | none
      let policy ← mediaGuidanceFieldTerms.decodeWrapped "国家" "" system
      let direction ← mediaGuidanceFieldTerms.decodeExact "引导新闻媒体和网络服务提供者履行公益普法责任"
        "引导报刊、广播、电视等新闻媒体和网络服务提供者履行公益普法责任，开展公益法治宣传教育" guidance
      return policy ++ direction)

/-- 第 49 条第 2 款。三类形式是示例，另有经核实的适格形式仍由 otherQualifiedForm 处理。 -/
@[legal_model, legal_non_action] inductive MediaPublicityForm where
  | column | publicServiceAd | legalNews
  deriving DecidableEq, Repr

@[legal_model] def mediaPublicityFormText : LegalModel (List MediaPublicityForm) :=
  art49Binding.withExpected [.column, .publicServiceAd, .legalNews]
    "三类形式是示例，另有经核实的适格形式仍由 otherQualifiedForm 处理。"

@[legal_model] def mediaPublicityFormTerms : EnumerationMapping mediaPublicityFormText :=
  mediaPublicityFormText.mapAtoms
    [("报刊、广播、电视等新闻媒体和网络服务提供者应当通过开设法治专栏专题", .column),
     ("刊播法治公益广告", .publicServiceAd),
     ("报道法治新闻等形式，加强法治宣传教育", .legalNews)]

@[norm_projection] def mediaPublicityFormProjection : EnumerationProjection mediaPublicityFormText :=
  mediaPublicityFormTerms.statement .duty "报刊、广播、电视等新闻媒体和网络服务提供者"
    (decode := mediaPublicityFormTerms.decodeParts "、" ["报刊、广播、电视等新闻媒体和网络服务提供者应当", "", ""])

/-- 第 50 条第 1 款。建设职责与五类作品的创作生产、宣传推广支持，作品类型不限定主管部门分工。 -/
@[legal_model, legal_non_action] inductive CultureSupportField where
  | cultureBuilding | artisticWork | publication | broadcasting | film | onlineAudiovisual | production | promotion
  deriving DecidableEq, Repr

@[legal_model] def cultureSupportFieldText : LegalModel (List CultureSupportField) :=
  art50Binding.withExpected [.cultureBuilding, .artisticWork, .publication, .broadcasting, .film, .onlineAudiovisual, .production, .promotion]
    "建设职责与五类作品的创作生产、宣传推广支持，作品类型不限定主管部门分工。"

@[legal_model] def cultureSupportFieldTerms : EnumerationMapping cultureSupportFieldText :=
  cultureSupportFieldText.mapAtoms
    [("文化和旅游、新闻出版、广播电视、电影、网信等部门应当加强法治文化建设", .cultureBuilding),
     ("鼓励和支持优秀法治文艺作品", .artisticWork),
     ("出版物", .publication),
     ("广播电视", .broadcasting),
     ("电影", .film),
     ("和网络视听作品", .onlineAudiovisual),
     ("的创作生产", .production),
     ("和宣传推广", .promotion)]

@[norm_projection] def cultureSupportFieldProjection : EnumerationProjection cultureSupportFieldText :=
  cultureSupportFieldTerms.statement .duty "文化和旅游、新闻出版、广播电视、电影、网信等部门"
    (decode := fun text => do
      let [culture, works] := text.splitOn "，" | none
      let general ← cultureSupportFieldTerms.decodeWrapped "文化和旅游、新闻出版、广播电视、电影、网信等部门应当" "" culture
      let [art, books, broadcasting, last] := works.splitOn "、" | none
      let first ← [art, books, broadcasting].mapM cultureSupportFieldTerms.decode
      let rest ← cultureSupportFieldTerms.decodeChain ["电影", "和网络视听作品", "的创作生产"] last
      return general ++ first.flatten ++ rest)

/-- 第 51 条第 1 款。遗产、人物、社会主义法治文化及传统法律文化的两个发展方向。 -/
@[legal_model, legal_non_action] inductive HeritageField where
  | heritage | figures | socialistCulture | creativeTransformation | innovativeDevelopment
  deriving DecidableEq, Repr

@[legal_model] def heritageFieldText : LegalModel (List HeritageField) :=
  art51Binding.withExpected [.heritage, .figures, .socialistCulture, .creativeTransformation, .innovativeDevelopment]
    "遗产、人物、社会主义法治文化及传统法律文化的两个发展方向。"

@[legal_model] def heritageFieldTerms : EnumerationMapping heritageFieldText :=
  heritageFieldText.mapAtoms
    [("县级以上人民政府应当加强对法治文化相关文物等文化遗产的保护和利用", .heritage),
     ("宣传代表性人物的事迹和精神", .figures),
     ("弘扬社会主义法治文化", .socialistCulture),
     ("推动中华优秀传统法律文化的创造性转化", .creativeTransformation),
     ("创新性发展", .innovativeDevelopment)]

@[norm_projection] def heritageFieldProjection : EnumerationProjection heritageFieldText :=
  heritageFieldTerms.statement .duty "县级以上人民政府"
    (decode := fun text => do
      let [heritage, figures, culture, tradition] := text.splitOn "，" | none
      let first ← heritageFieldTerms.decodeWrapped "县级以上人民政府应当" "" heritage
      let middle ← [figures, culture].mapM heritageFieldTerms.decode
      let last ← heritageFieldTerms.decodeParts "、" ["", ""] tradition
      return first ++ middle.flatten ++ last)

/-- 第 52 条第 1 款。国土空间规划依据、因地制宜的场所规划建设及两类公共场景中的法治元素。 -/
@[legal_model, legal_non_action] inductive VenuePlanningField where
  | spatialBasis | localPlanning | construction | facilityConstruction | spaceUse
  deriving DecidableEq, Repr

@[legal_model] def venuePlanningFieldText : LegalModel (List VenuePlanningField) :=
  art52Binding.withExpected [.spatialBasis, .localPlanning, .construction, .facilityConstruction, .spaceUse]
    "国土空间规划依据、因地制宜的场所规划建设及两类公共场景中的法治元素。"

@[legal_model] def venuePlanningFieldTerms : EnumerationMapping venuePlanningFieldText :=
  venuePlanningFieldText.mapAtoms
    [("县级以上人民政府应当依据国土空间规划", .spatialBasis),
     ("因地制宜统筹规划", .localPlanning),
     ("建设法治文化场所", .construction),
     ("在公共设施建设", .facilityConstruction),
     ("和公共空间利用时体现法治元素", .spaceUse)]

@[norm_projection] def venuePlanningFieldProjection : EnumerationProjection venuePlanningFieldText :=
  venuePlanningFieldTerms.statement .duty "县级以上人民政府"
    (decode := fun text => do
      let [basis, venues, elements] := text.splitOn "，" | none
      let plan ← venuePlanningFieldTerms.decodeWrapped "县级以上人民政府应当" "" basis
      let sites ← venuePlanningFieldTerms.decodeParts "、" ["", ""] venues
      let contexts ← venuePlanningFieldTerms.decodeParts "和" ["", "和"] elements
      return plan ++ sites ++ contexts)

/-- 第 52 条第 2 款。司法行政部门的名录建立和向社会公布分别核验。 -/
@[legal_model, legal_non_action] inductive VenueDirectoryField where
  | directory | publicDisclosure
  deriving DecidableEq, Repr

@[legal_model] def venueDirectoryFieldText : LegalModel (List VenueDirectoryField) :=
  art52Binding.atSource
    (publicityFamily.source .enacted2025 52 "2"
      "司法行政部门应当建立法治文化场所名录，向社会公布。")
    [.directory, .publicDisclosure]
    "司法行政部门的名录建立和向社会公布分别核验。"

@[legal_model] def venueDirectoryFieldTerms : EnumerationMapping venueDirectoryFieldText :=
  venueDirectoryFieldText.mapAtoms
    [("司法行政部门应当建立法治文化场所名录", .directory),
     ("向社会公布", .publicDisclosure)]

@[norm_projection] def venueDirectoryFieldProjection : EnumerationProjection venueDirectoryFieldText :=
  venueDirectoryFieldTerms.statement .duty "司法行政部门"
    (decode := venueDirectoryFieldTerms.decodeParts "，" ["司法行政部门应当", ""])

/-- 第 53 条第 1 款。需求、方法、典型示范、两类故事、针对性和实效性、戒除形式主义。典型例示不作封闭清单。 -/
@[legal_model, legal_non_action] inductive TargetedPublicityField where
  | needs | methods | exemplars | constitutionStories | ruleOfLawStories | relevanceAndEffectiveness | antiFormalism
  deriving DecidableEq, Repr

@[legal_model] def targetedPublicityFieldText : LegalModel (List TargetedPublicityField) :=
  art53Binding.withExpected [.needs, .methods, .exemplars, .constitutionStories, .ruleOfLawStories, .relevanceAndEffectiveness, .antiFormalism]
    "需求、方法、典型示范、两类故事、针对性和实效性、戒除形式主义。典型例示不作封闭清单。"

@[legal_model] def targetedPublicityFieldTerms : EnumerationMapping targetedPublicityFieldText :=
  targetedPublicityFieldText.mapAtoms
    [("负有法治宣传教育职责的部门、单位应当根据不同地区、行业、群体的法治需求精准开展法治宣传教育", .needs),
     ("采取生动活泼、通俗易懂、群众喜闻乐见的形式和方法", .methods),
     ("发挥法治人物、见义勇为人员等典型示范作用", .exemplars),
     ("讲好中国宪法故事", .constitutionStories),
     ("中国法治故事", .ruleOfLawStories),
     ("增强法治宣传教育的针对性和实效性", .relevanceAndEffectiveness),
     ("力戒形式主义", .antiFormalism)]

@[norm_projection] def targetedPublicityFieldProjection : EnumerationProjection targetedPublicityFieldText :=
  targetedPublicityFieldTerms.statement .duty "负有法治宣传教育职责的部门、单位"
    (decode := fun text => do
      let [needs, methods, examples, stories, results, discipline] := text.splitOn "，" | none
      let target ← targetedPublicityFieldTerms.decodeWrapped "负有法治宣传教育职责的部门、单位应当" "" needs
      let means ← [methods, examples].mapM targetedPublicityFieldTerms.decode
      let narratives ← targetedPublicityFieldTerms.decodeParts "、" ["", ""] stories
      let ends ← [results, discipline].mapM targetedPublicityFieldTerms.decode
      return target ++ means.flatten ++ narratives ++ ends.flatten)

/-- 第 54 条第 1 款。鼓励创新及支持使用的方式。抽取主体“国家”仅作定位，不从无主句推定排他主体。 -/
@[legal_model, legal_non_action] inductive InnovationField where
  | innovation | platforms | technologies | products | accessibility
  deriving DecidableEq, Repr

@[legal_model] def innovationFieldText : LegalModel (List InnovationField) :=
  art54Binding.atSource
    (publicityFamily.source .enacted2025 54 "1"
      "鼓励创新法治宣传教育形式和方法，支持运用新平台新技术新产品和无障碍方式开展法治宣传教育。")
    [.innovation, .platforms, .technologies, .products, .accessibility]
    "鼓励创新及支持使用的方式。抽取主体“国家”仅作定位，不从无主句推定排他主体。"

@[legal_model] def innovationFieldTerms : EnumerationMapping innovationFieldText :=
  innovationFieldText.mapAtoms
    [("鼓励创新法治宣传教育形式和方法", .innovation),
     ("支持运用新平台", .platforms),
     ("新技术", .technologies),
     ("新产品", .products),
     ("和无障碍方式开展法治宣传教育", .accessibility)]

@[norm_projection] def innovationFieldProjection : EnumerationProjection innovationFieldText :=
  innovationFieldTerms.statement .permission "国家"
    (decode := fun text => do
      let [innovation, methods] := text.splitOn "，" | none
      let principle ← innovationFieldTerms.decode innovation
      let means ← innovationFieldTerms.decodeChain ["支持运用新平台", "新技术", "新产品"] methods
      return principle ++ means)

/-- 第 54 条第 2 款。准确与清楚共同构成内容质量要求，避免误导单独核验。 -/
@[legal_model, legal_non_action] inductive ContentQualityField where
  | accuracy | clarity | nonMisleading
  deriving DecidableEq, Repr

@[legal_model] def contentQualityFieldText : LegalModel (List ContentQualityField) :=
  art54Binding.withExpected [.accuracy, .clarity, .nonMisleading]
    "准确与清楚共同构成内容质量要求，避免误导单独核验。"

@[legal_model] def contentQualityFieldTerms : EnumerationMapping contentQualityFieldText :=
  contentQualityFieldText.mapAtoms
    [("法治宣传教育的内容应当准确", .accuracy),
     ("清楚", .clarity),
     ("避免误导公众", .nonMisleading)]

@[norm_projection] def contentQualityFieldProjection : EnumerationProjection contentQualityFieldText :=
  contentQualityFieldTerms.statement .duty "法治宣传教育主体"
    (decode := fun text => do
      let [quality, risk] := text.splitOn "，" | none
      let criteria ← contentQualityFieldTerms.decodeParts "、" ["", ""] quality
      let safeguard ← contentQualityFieldTerms.decode risk
      return criteria ++ safeguard)

/-- 第 55 条第 1 款。本级预算、资金管理、使用效益及工作需要限于第一款核验。 -/
@[legal_model, legal_non_action] inductive BudgetField where
  | budget | management | efficiency | workNeeds
  deriving DecidableEq, Repr

@[legal_model] def budgetFieldText : LegalModel (List BudgetField) :=
  art55Binding.withExpected [.budget, .management, .efficiency, .workNeeds]
    "本级预算、资金管理、使用效益及工作需要限于第一款核验。"

@[legal_model] def budgetFieldTerms : EnumerationMapping budgetFieldText :=
  budgetFieldText.mapAtoms
    [("县级以上人民政府应当将法治宣传教育经费列入本级预算", .budget),
     ("加强资金管理", .management),
     ("提高资金使用效益", .efficiency),
     ("保障法治宣传教育工作需要", .workNeeds)]

@[norm_projection] def budgetFieldProjection : EnumerationProjection budgetFieldText :=
  budgetFieldTerms.statement .duty "县级以上人民政府"
    (decode := budgetFieldTerms.decodeParts "，" ["县级以上人民政府应当", "", "", ""])

/-- 第 55 条第 2 款。单位经费安排与工作开展保障，不另加资金管理前提。 -/
@[legal_model, legal_non_action] inductive UnitFundingField where
  | reasonableArrangement | workSupport
  deriving DecidableEq, Repr

@[legal_model] def unitFundingFieldText : LegalModel (List UnitFundingField) :=
  art55Binding.atSource
    (publicityFamily.source .enacted2025 55 "2"
      "国家机关、群团组织、事业单位应当合理安排经费，保障法治宣传教育工作开展。")
    [.reasonableArrangement, .workSupport]
    "单位经费安排与工作开展保障，不另加资金管理前提。"

@[legal_model] def unitFundingFieldTerms : EnumerationMapping unitFundingFieldText :=
  unitFundingFieldText.mapAtoms
    [("国家机关、群团组织、事业单位应当合理安排经费", .reasonableArrangement),
     ("保障法治宣传教育工作开展", .workSupport)]

@[norm_projection] def unitFundingFieldProjection : EnumerationProjection unitFundingFieldText :=
  unitFundingFieldTerms.statement .duty "国家机关、群团组织、事业单位"
    (decode := unitFundingFieldTerms.decodeParts "，" ["国家机关、群团组织、事业单位应当", ""])

/-- 第 55 条第 3 款。国家鼓励引导与依法管理，不要求社会资金已经出资。 -/
@[legal_model, legal_non_action] inductive SocialFundingField where
  | encouragement | guidance | lawfulManagement
  deriving DecidableEq, Repr

@[legal_model] def socialFundingFieldText : LegalModel (List SocialFundingField) :=
  art55Binding.atSource
    (publicityFamily.source .enacted2025 55 "3"
      "国家鼓励、引导社会资金参与法治宣传教育工作，并依法加强管理。")
    [.encouragement, .guidance, .lawfulManagement]
    "国家鼓励引导与依法管理，不要求社会资金已经出资。"

@[legal_model] def socialFundingFieldTerms : EnumerationMapping socialFundingFieldText :=
  socialFundingFieldText.mapAtoms
    [("国家鼓励", .encouragement),
     ("引导社会资金参与法治宣传教育工作", .guidance),
     ("并依法加强管理", .lawfulManagement)]

@[norm_projection] def socialFundingFieldProjection : EnumerationProjection socialFundingFieldText :=
  socialFundingFieldTerms.statement .permission "国家"
    (decode := fun text => do
      let [participation, management] := text.splitOn "，" | none
      let guidance ← socialFundingFieldTerms.decodeParts "、" ["国家", ""] participation
      let control ← socialFundingFieldTerms.decode management
      return guidance ++ control)

/-- 第 56 条第 1 款。组织评估、公布结果、接受监督三个事实。 -/
@[legal_model, legal_non_action] inductive PlanEvaluationField where
  | evaluation | publication | publicSupervision
  deriving DecidableEq, Repr

@[legal_model] def planEvaluationFieldText : LegalModel (List PlanEvaluationField) :=
  art56Binding.withExpected [.evaluation, .publication, .publicSupervision]
    "组织评估、公布结果、接受监督三个事实。"

@[legal_model] def planEvaluationFieldTerms : EnumerationMapping planEvaluationFieldText :=
  planEvaluationFieldText.mapAtoms
    [("司法行政部门组织对法治宣传教育规划实施情况进行评估", .evaluation),
     ("并将评估结果向社会公布", .publication),
     ("接受社会监督", .publicSupervision)]

@[norm_projection] def planEvaluationFieldProjection : EnumerationProjection planEvaluationFieldText :=
  planEvaluationFieldTerms.statement .duty "司法行政部门"
    (decode := planEvaluationFieldTerms.decodeParts "，" ["司法行政部门", "", ""])

/-- 第 47 条第二款的“等”保留开放性，四类人员只是明列主体。 -/
@[legal_model] def volunteerSubjectTerms : EnumerationMapping art47p2VolunteerGroups :=
  art47p2VolunteerGroups.mapAtoms
    [("鼓励和支持国家工作人员", .stateFunctionary),
     ("从事法学教育、研究工作的人员", .legalEducatorOrResearcher),
     ("和法学专业学生", .lawStudent),
     ("以及从事法律服务工作的人员等", .legalServiceWorker)]

@[norm_projection] def volunteerSubjectProjection : EnumerationProjection art47p2VolunteerGroups :=
  volunteerSubjectTerms.subject .permission
    "开展普法志愿服务，参与有关部门和单位开展的法律咨询、法治讲座等活动"
    (decode := fun text => do
      let [officials, academic, service] := text.splitOn "，" | none
      let first ← volunteerSubjectTerms.decodeWrapped "鼓励和支持" "" officials
      let middle ← volunteerSubjectTerms.decodeParts "和" ["", "和"] academic
      let last ← volunteerSubjectTerms.decode service
      return first ++ middle ++ last)

@[legal_model] def mediaSubjectTerms : EnumerationMapping art49MediaSubjects :=
  art49MediaSubjects.mapAtoms
    [("报刊", .newspaperAndPeriodical), ("广播", .radioBroadcast),
     ("电视等新闻媒体", .television), ("和网络服务提供者", .networkServiceProvider)]

@[norm_projection] def mediaSubjectProjection : EnumerationProjection art49MediaSubjects :=
  mediaSubjectTerms.subject .duty
    "通过开设法治专栏专题、刊播法治公益广告、报道法治新闻等形式，加强法治宣传教育"
    (decode := fun text => do
      let [media, provider] := text.splitOn "和" | none
      let press ← mediaSubjectTerms.decodeParts "、" ["", "", ""] media
      let network ← mediaSubjectTerms.decodeWrapped "和" "" provider
      return press ++ network)

@[legal_model] def cultureDeptTerms : EnumerationMapping art50CultureDepts :=
  art50CultureDepts.mapAtoms
    [("文化和旅游", .cultureAndTourism), ("新闻出版", .pressAndPublication),
     ("广播电视", .radioAndTelevision), ("电影", .filmAdmin), ("网信等部门", .cyberspaceAdmin)]

@[norm_projection] def cultureDeptProjection : EnumerationProjection art50CultureDepts :=
  cultureDeptTerms.subject .duty
    "加强法治文化建设，鼓励和支持优秀法治文艺作品、出版物、广播电视、电影和网络视听作品的创作生产和宣传推广"
    (decode := cultureDeptTerms.decodeParts "、" ["", "", "", "", ""])

/-- 第 55 条第二款明列的经费安排主体。 -/
@[legal_model, legal_non_action] inductive FundingUnit where
  | stateOrgan | massOrganization | publicInstitution
  deriving DecidableEq, Repr

@[legal_model] def fundingUnits : LegalModel (List FundingUnit) :=
  unitFundingFieldText.withExpected [.stateOrgan, .massOrganization, .publicInstitution]
    "国家机关、群团组织、事业单位各自承担本款的合理安排与保障职责。"

@[legal_model] def fundingUnitTerms : EnumerationMapping fundingUnits :=
  fundingUnits.mapAtoms
    [("国家机关", .stateOrgan), ("群团组织", .massOrganization), ("事业单位", .publicInstitution)]

@[norm_projection] def fundingUnitProjection : EnumerationProjection fundingUnits :=
  fundingUnitTerms.subject .duty "合理安排经费，保障法治宣传教育工作开展"
    (decode := fundingUnitTerms.decodeParts "、" ["", "", ""])

/-! ## 六、将原综合输入细分为可分别待核的事实

以下扩展保留既有接口。事实由外部核定，未核定的项目不默认满足或不满足。
-/

/-- 第 51 条另核弘扬社会主义法治文化，传统法律文化的转化与发展分别取证。 -/
@[legal_model] def evalArt51HeritageFields (level : Option AdminLevel)
    (evidence : HeritageField → FactStatus) : FactStatus :=
  FactStatus.and
    (evalArt51CulturalHeritage level (evidence .heritage) (evidence .figures)
      (FactStatus.and (evidence .creativeTransformation) (evidence .innovativeDevelopment)))
    (evidence .socialistCulture)

@[legal_model] def art51HeritageFieldsBinding :
    LegalModel (Option AdminLevel → (HeritageField → FactStatus) → FactStatus) :=
  art51Binding.withExpected evalArt51HeritageFields
    "区分弘扬社会主义法治文化与推动中华优秀传统法律文化创造性转化、创新性发展。"

theorem art51_heritage_fields_iff (level : Option AdminLevel) (e : HeritageField → FactStatus) :
    (evalArt51HeritageFields level e = .established ↔
      (level = some .stateCouncil ∨ level = some .countyOrAboveLocal) ∧
      e .heritage = .established ∧ e .figures = .established ∧
      e .creativeTransformation = .established ∧ e .innovativeDevelopment = .established ∧
      e .socialistCulture = .established) ∧
    (evalArt51HeritageFields level e = .negated ↔
      level = some .belowCounty ∨ e .heritage = .negated ∨ e .figures = .negated ∨
      e .creativeTransformation = .negated ∨ e .innovativeDevelopment = .negated ∨
      e .socialistCulture = .negated) := by
  simp only [evalArt51HeritageFields, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff, (art51_cultural_heritage_iff _ _ _ _).1,
    (art51_cultural_heritage_iff _ _ _ _).2, and_assoc, or_assoc, and_self]

/-- 第 53 条的典型示范按整体核实，不要求每一类示例同时出现。 -/
@[legal_model] def evalArt53PublicityFields (duty : FactStatus)
    (e : TargetedPublicityField → FactStatus) : FactStatus :=
  evalArt53TargetedEffectiveness duty
    (FactStatus.all [e .needs, e .methods, e .exemplars, e .constitutionStories,
      e .ruleOfLawStories, e .relevanceAndEffectiveness]) (e .antiFormalism)

@[legal_model] def art53PublicityFieldsBinding :
    LegalModel (FactStatus → (TargetedPublicityField → FactStatus) → FactStatus) :=
  art53Binding.withExpected evalArt53PublicityFields
    "分别核实需求、形式方法、典型示范、宪法故事、法治故事、针对性和实效性以及力戒形式主义。"

theorem art53_publicity_fields_iff (d : FactStatus) (e : TargetedPublicityField → FactStatus) :
    (evalArt53PublicityFields d e = .established ↔
      d = .established ∧ e .needs = .established ∧ e .methods = .established ∧
      e .exemplars = .established ∧ e .constitutionStories = .established ∧
      e .ruleOfLawStories = .established ∧ e .relevanceAndEffectiveness = .established ∧
      e .antiFormalism = .established) ∧
    (evalArt53PublicityFields d e = .negated ↔
      d = .negated ∨ e .needs = .negated ∨ e .methods = .negated ∨
      e .exemplars = .negated ∨ e .constitutionStories = .negated ∨
      e .ruleOfLawStories = .negated ∨ e .relevanceAndEffectiveness = .negated ∨
      e .antiFormalism = .negated) := by
  simp [evalArt53PublicityFields, evalArt53TargetedEffectiveness, FactStatus.all,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, and_assoc, or_assoc]

/-- 第 55 条第一款增加使用效益和保障工作需要两个事实。后两款仍按原轨道独立核验。 -/
@[legal_model] def evalArt55FundingWithNeeds (f : Art55FundingFacts)
    (improvesEfficiency ensuresWorkNeeds : FactStatus) : FactStatus :=
  match f.track with
  | .countyOrAboveGovernmentBudget =>
    FactStatus.all [evalArt55Funding f, improvesEfficiency, ensuresWorkNeeds]
  | .organMassOrgOrInstitutionArrangement | .socialFunds => evalArt55Funding f

@[legal_model] def art55FundingWithNeedsBinding :
    LegalModel (Art55FundingFacts → FactStatus → FactStatus → FactStatus) :=
  art55Binding.withExpected evalArt55FundingWithNeeds
    "第一款另核提高资金使用效益与保障工作需要，两项均不移用于单位安排和社会资金。"

theorem art55_funding_with_needs_iff (f : Art55FundingFacts) (eff needs : FactStatus) :
    (evalArt55FundingWithNeeds f eff needs = .established ↔
      (f.track = .countyOrAboveGovernmentBudget ∧
        (f.govLevel = some .stateCouncil ∨ f.govLevel = some .countyOrAboveLocal) ∧
        f.govBudgetIncluded = .established ∧ f.managedLawfully = .established ∧
        eff = .established ∧ needs = .established) ∨
      (f.track = .organMassOrgOrInstitutionArrangement ∧ f.unitReasonablyArranged = .established) ∨
      (f.track = .socialFunds ∧ f.stateEncouragesAndGuidesSocialFunds = .established ∧
        f.managedLawfully = .established)) ∧
    (evalArt55FundingWithNeeds f eff needs = .negated ↔
      (f.track = .countyOrAboveGovernmentBudget ∧
        (f.govLevel = some .belowCounty ∨ f.govBudgetIncluded = .negated ∨
         f.managedLawfully = .negated ∨ eff = .negated ∨ needs = .negated)) ∨
      (f.track = .organMassOrgOrInstitutionArrangement ∧ f.unitReasonablyArranged = .negated) ∨
      (f.track = .socialFunds ∧ (f.stateEncouragesAndGuidesSocialFunds = .negated ∨
        f.managedLawfully = .negated))) := by
  cases h : f.track <;>
    simp [evalArt55FundingWithNeeds, h, FactStatus.all, FactStatus.and_eq_established_iff,
      FactStatus.and_eq_negated_iff, (art55_funding_iff f).1, (art55_funding_iff f).2.1,
      and_assoc, or_assoc]

end CnLaw.Semantics.Constitutional.LegalPublicity
