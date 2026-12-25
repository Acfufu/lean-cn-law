import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.LegalPublicity.SupervisionAndLiability

/-!
# 形式化范围：《中华人民共和国法治宣传教育法》（2025 年 11 月 1 日施行）第三章与第四章（第 33—44 条）

本模块形式化《中华人民共和国法治宣传教育法》（全国目录 `cn_02_054`）第三章“国家工作人员法治宣传教育”（第 33—38 条，6 条）与第四章“青少年法治宣传教育”（第 39—44 条，6 条），共 **12 条**。

## 阅读导航
1. **国家工作人员宪法学习宣誓、带头守法、录用考试与日常培训（第 33—36 条）**：
   - 第 33 条：国家工作人员宪法学习 + 宪法宣誓双轨制度。
   - 第 34 条：带头尊法学法守法用法与五项法治思维和法治方式能力。
   - 第 35 条：录用国家工作人员必须将有关法律知识纳入录用考试内容。
   - 第 36 条：所在单位结合工作性质开展日常学法 + 有关部门纳入教育培训规划计划双主体职责。
2. **领导干部专属清单位阶与年度述职监督（第 37—38 条，严格区分领导干部与一般国家工作人员）**：
   - 第 37 条：应知应会党内法规和法律法规清单制度，须包含宪法、与履职密切相关的法律法规且实行动态调整；仅针对领导干部。
   - 第 38 条：领导干部学法用法情况应当按照规定列入年度述职内容；全称证明一般国家工作人员不落入第 37—38 条领导干部专属义务射程。
3. **青少年四方协同育人与教育行政部门全链条职责（第 39—40 条）**：
   - 第 39 条：国家、社会、学校、家庭四方协同及四种核心法治意识培养。
   - 第 40 条：教育行政部门融入各阶段/教材/综合素质评价、专兼职师资培养培训、活动协调指导三款全输出核验。
4. **各级各类学校 vs 中小学校精准分工及“应当/可以”二分（第 41 条）**：
   - 各级各类学校普遍义务：开设法治教育课程与利用实践基地（第 1 款）、将法治宣传教育融入学校教育与日常管理、开展多种形式的法治主题教育及加强校园法治文化建设（第 2 款）；
   - 中小学校特有义务：**应当**聘任法治副校长、**应当**配备“受过专业培养**或者**经过专门培训**且**能够胜任”的教师（严格刻画析取培训前提与胜任要件的合取）、**可以**聘任校外法治辅导员（允许性规定，未聘任校外法治辅导员不构成违法！）。
5. **司法执法机关与律协支持学校、监护人家庭教育与网络未成年人保护（第 42—44 条）**：
   - 第 42 条：审判、检察、公安、司法行政部门及律师协会等社会组织三项支持义务。
   - 第 43 条：未成年人父母或其他监护人按年龄段身心特点开展家庭法治教育。
   - 第 44 条：网络服务提供者未成年人网络法治宣传教育与网络保护双重法定“应当依法”义务。

## 共用计算口径与模型边界
- 复用 `SupervisionAndLiability.lean` 中全仓唯一的 `publicityFamily`（`cn_02_054`），不重复声明版别家族。
- 全部事实判定使用强三值 `FactStatus`，未核定事实（`.undetermined`）永不塌缩为否定；全部引文逐字核对 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.LegalPublicity

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、国家工作人员宪法学习宣誓、依法履职、录用考试与日常学法（第 33—36 条） -/

/-- 第 33—38 条区分的国家工作人员身份层级（普通国家工作人员 vs 领导干部）。 -/
@[legal_model, legal_non_action] inductive OfficialTier where
  | leadingCadre
  | ordinaryStateFunctionary
  deriving DecidableEq, Repr

@[legal_model] def art33OfficialTiers : LegalModel (List OfficialTier) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 33 "1"
      "国家加强国家工作人员宪法宣传教育。国家工作人员应当加强宪法学习，树立宪法意识，恪守宪法原则，弘扬宪法精神，履行宪法使命。")
    "第 33—38 条规范对象包括全部国家工作人员，其中第 37—38 条单设领导干部专属制度。"
    "领导干部亦属国家工作人员，适用第 33—36 条全部一般规定，同时叠加第 37—38 条特别义务。"
    [.leadingCadre, .ordinaryStateFunctionary]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 37 "1" "实行领导干部应知应会党内法规和法律法规清单制度。",
       .relatedProvision, "第 37 条第 1 款单设领导干部清单制度。"⟩])

@[legal_model] def art33OfficialTiersMapping : EnumerationMapping art33OfficialTiers :=
  art33OfficialTiers.mapAtoms
    [("领导干部", .leadingCadre),
     ("国家工作人员", .ordinaryStateFunctionary)]

/-- 第 33 条双款核验输出：宪法学习履职 + 宪法宣誓制度落实。 -/
@[legal_model] structure Art33ConstitutionDuty where
  constitutionalLearningMet : FactStatus
  constitutionalOathSystemMet : FactStatus
  bothMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt33ConstitutionDuty
    (tier : Option OfficialTier) (learnsAndUpholdsConstitution oathSystemImplemented : FactStatus) :
    Art33ConstitutionDuty :=
  let tOk : FactStatus := match tier with
    | some _ => .established
    | none => .undetermined
  let c1 := FactStatus.and tOk learnsAndUpholdsConstitution
  let c2 := FactStatus.and tOk oathSystemImplemented
  { constitutionalLearningMet := c1
    constitutionalOathSystemMet := c2
    bothMet := FactStatus.and c1 c2 }

@[legal_model] def art33Binding :
    LegalModel (Option OfficialTier → FactStatus → FactStatus → Art33ConstitutionDuty) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 33 "2"
      "国家实行宪法宣誓制度，彰显宪法权威，激励和教育国家工作人员忠于宪法、遵守宪法、维护宪法。")
    "第 33 条区分国家加强宣传教育、实行宣誓制度与国家工作人员加强学习等职责。"
    "宪法宣誓的具体就职范围与程序另依全国人大常委会关于实行宪法宣誓制度的决定核验。"
    evalArt33ConstitutionDuty
    (supporting := [art33OfficialTiers.asRelatedSupport "第 33 条第 1 款国家工作人员宪法学习义务。"])

/-- 第 33 条全输出全称定理。 -/
theorem art33_constitution_duty_full_iff (t : Option OfficialTier) (l o : FactStatus) :
    ((evalArt33ConstitutionDuty t l o).constitutionalLearningMet = .established ↔
        t.isSome ∧ l = .established) ∧
    ((evalArt33ConstitutionDuty t l o).constitutionalLearningMet = .negated ↔ l = .negated) ∧
    ((evalArt33ConstitutionDuty t l o).constitutionalOathSystemMet = .established ↔
        t.isSome ∧ o = .established) ∧
    ((evalArt33ConstitutionDuty t l o).constitutionalOathSystemMet = .negated ↔ o = .negated) ∧
    ((evalArt33ConstitutionDuty t l o).bothMet = .established ↔
        t.isSome ∧ l = .established ∧ o = .established) ∧
    ((evalArt33ConstitutionDuty t l o).bothMet = .negated ↔ l = .negated ∨ o = .negated) := by
  cases t with
  | none => cases l <;> cases o <;> decide
  | some k => cases k <;> cases l <;> cases o <;> decide

/-- 第 34 条明列的国家工作人员运用法治思维和法治方式的五项能力维度。 -/
@[legal_model, legal_non_action] inductive RuleOfLawCapability where
  | deepenReform
  | promoteDevelopment
  | resolveDisputes
  | maintainStability
  | respondToRisks
  deriving DecidableEq, Repr

@[legal_model] def art34Capabilities : LegalModel (List RuleOfLawCapability) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 34 "1"
      "国家工作人员应当带头尊法学法守法用法，树立依法履职的法治观念，提高运用法治思维和法治方式深化改革、推动发展、化解矛盾、维护稳定、应对风险的能力。")
    "第 34 条要求国家工作人员带头尊法学法守法用法、树立依法履职观念并提升五项运用法治思维与法治方式的能力。"
    "适用于全体国家工作人员。"
    [.deepenReform, .promoteDevelopment, .resolveDisputes, .maintainStability, .respondToRisks]

@[legal_model] def art34CapabilitiesMapping : EnumerationMapping art34Capabilities :=
  art34Capabilities.mapAtoms
    [("深化改革", .deepenReform),
     ("推动发展", .promoteDevelopment),
     ("化解矛盾", .resolveDisputes),
     ("维护稳定", .maintainStability),
     ("应对风险", .respondToRisks)]

/-- 第 34 条带头守法与依法履职能力核验。 -/
@[legal_model] def evalArt34ExemplaryDuty
    (tier : Option OfficialTier) (leadsInLawCompliance lawfulPerformanceMindset capabilitiesImproved : FactStatus) :
    FactStatus :=
  let tOk : FactStatus := match tier with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [tOk, leadsInLawCompliance, lawfulPerformanceMindset, capabilitiesImproved]

@[legal_model] def art34Binding :
    LegalModel (Option OfficialTier → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art34Capabilities.withExpected evalArt34ExemplaryDuty
    "国家工作人员带头尊法学法守法用法、树立依法履职观念并提升法治能力三项均成立时，符合第 34 条要求。"

/-- 第 34 条全称定理。 -/
theorem art34_exemplary_duty_iff (t : Option OfficialTier) (a b c : FactStatus) :
    (evalArt34ExemplaryDuty t a b c = .established ↔
        t.isSome ∧ a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt34ExemplaryDuty t a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases t with
  | none => cases a <;> cases b <;> cases c <;> decide
  | some k => cases k <;> cases a <;> cases b <;> cases c <;> decide

/-- 第 35 条：录用国家工作人员法律知识纳入录用考试核验。 -/
@[legal_model] def evalArt35RecruitmentExam
    (isStateFunctionaryRecruitment legalKnowledgeIncludedInExam : FactStatus) : FactStatus :=
  FactStatus.or (FactStatus.not isStateFunctionaryRecruitment) legalKnowledgeIncludedInExam

@[legal_model] def art35Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 35 "1"
      "录用国家工作人员，应当将有关法律知识纳入录用考试内容。")
    "凡录用国家工作人员，必须将有关法律知识纳入录用考试内容；非录用国家工作人员不触发本条强制要求。"
    "录用考试的具体科目设置与合格分数线另依公务员法及招录规定核验。"
    evalArt35RecruitmentExam

/-- 第 35 条全称定理。 -/
theorem art35_recruitment_exam_iff (rec inc : FactStatus) :
    (evalArt35RecruitmentExam rec inc = .established ↔
        rec = .negated ∨ inc = .established) ∧
    (evalArt35RecruitmentExam rec inc = .negated ↔
        rec = .established ∧ inc = .negated) := by
  cases rec <;> cases inc <;> decide

/-- 第 36 条双主体职责输出：所在单位日常法治教育 + 有关部门纳入教育培训规划计划。 -/
@[legal_model] structure Art36DailyStudyAndTraining where
  employerDailyEducationMet : FactStatus
  trainingPlanInclusionMet : FactStatus
  bothMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt36DailyStudyAndTraining
    (unitConductsTailoredEducation deptsIncludeInTrainingPlan : FactStatus) :
    Art36DailyStudyAndTraining :=
  { employerDailyEducationMet := unitConductsTailoredEducation
    trainingPlanInclusionMet := deptsIncludeInTrainingPlan
    bothMet := FactStatus.and unitConductsTailoredEducation deptsIncludeInTrainingPlan }

@[legal_model] def art36Binding :
    LegalModel (FactStatus → FactStatus → Art36DailyStudyAndTraining) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 36 "1"
      "健全国家工作人员日常学法制度。国家工作人员所在单位应当根据工作性质和特点，采取多种形式开展法治教育。")
    "第 36 条区分所在单位日常法治教育义务（第 1 款）与有关部门纳入教育培训规划计划义务（第 2 款）。"
    "两款分属不同责任主体，分别记账并共同构成完整日常学法培训保障。"
    evalArt36DailyStudyAndTraining
    (supporting := [
      ⟨publicityFamily.source .enacted2025 36 "2"
        "有关部门应当将法治教育纳入国家工作人员教育培训规划、计划。",
       .relatedProvision, "第 36 条第 2 款教育培训规划、计划纳入义务。"⟩])

/-- 第 36 条全输出全称定理。 -/
theorem art36_daily_study_and_training_iff (u p : FactStatus) :
    ((evalArt36DailyStudyAndTraining u p).employerDailyEducationMet = .established ↔ u = .established) ∧
    ((evalArt36DailyStudyAndTraining u p).employerDailyEducationMet = .negated ↔ u = .negated) ∧
    ((evalArt36DailyStudyAndTraining u p).trainingPlanInclusionMet = .established ↔ p = .established) ∧
    ((evalArt36DailyStudyAndTraining u p).trainingPlanInclusionMet = .negated ↔ p = .negated) ∧
    ((evalArt36DailyStudyAndTraining u p).bothMet = .established ↔ u = .established ∧ p = .established) ∧
    ((evalArt36DailyStudyAndTraining u p).bothMet = .negated ↔ u = .negated ∨ p = .negated) := by
  cases u <;> cases p <;> decide

/-! ## 二、领导干部应知应会清单与年度述职专属制度（第 37—38 条） -/

/-- 第 37 条领导干部应知应会清单制度核验输出。 -/
@[legal_model] structure Art37CadreListCheck where
  subjectToCadreListSystem : FactStatus
  listCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 37 条两款规则：
- 仅领导干部落入应知应会党内法规和法律法规清单制度（普通国家工作人员返回 `.negated`）；
- 清单须同时纳入宪法、纳入与履职密切相关的法律法规，并实行动态调整。 -/
@[legal_model] def evalArt37CadreList
    (tier : Option OfficialTier)
    (includesConstitution includesDutyRelatedLaws dynamicallyAdjusted : FactStatus) :
    Art37CadreListCheck :=
  match tier with
  | some .leadingCadre =>
    { subjectToCadreListSystem := .established
      listCompliant := FactStatus.all [includesConstitution, includesDutyRelatedLaws, dynamicallyAdjusted] }
  | some .ordinaryStateFunctionary =>
    { subjectToCadreListSystem := .negated
      listCompliant := .negated }
  | none =>
    { subjectToCadreListSystem := .undetermined
      listCompliant := .undetermined }

@[legal_model] def art37Binding :
    LegalModel (Option OfficialTier → FactStatus → FactStatus → FactStatus → Art37CadreListCheck) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 37 "2"
      "有关部门、单位应当将宪法和与履职密切相关的法律法规纳入领导干部应知应会法律法规清单，并动态调整。")
    "第 37 条仅对领导干部实行应知应会清单制度，须同时包含宪法、与履职密切相关法律法规并动态调整。"
    "一般非领导干部国家工作人员不落入本条清单强制范围，而适用第 33—36 条一般规定。"
    evalArt37CadreList
    (supporting := [
      ⟨publicityFamily.source .enacted2025 37 "1" "实行领导干部应知应会党内法规和法律法规清单制度。",
       .relatedProvision, "第 37 条第 1 款清单制度确立。"⟩])

/-- 第 37 条全输出全称定理。 -/
theorem art37_cadre_list_full_iff (t : Option OfficialTier) (c d adj : FactStatus) :
    ((evalArt37CadreList t c d adj).subjectToCadreListSystem = .established ↔ t = some .leadingCadre) ∧
    ((evalArt37CadreList t c d adj).subjectToCadreListSystem = .negated ↔ t = some .ordinaryStateFunctionary) ∧
    ((evalArt37CadreList t c d adj).listCompliant = .established ↔
        t = some .leadingCadre ∧ c = .established ∧ d = .established ∧ adj = .established) ∧
    ((evalArt37CadreList t c d adj).listCompliant = .negated ↔
        t = some .ordinaryStateFunctionary ∨
        (t = some .leadingCadre ∧ (c = .negated ∨ d = .negated ∨ adj = .negated))) := by
  cases t with
  | none => cases c <;> cases d <;> cases adj <;> decide
  | some k => cases k <;> cases c <;> cases d <;> cases adj <;> decide

/-- 第 38 条：领导干部学法用法情况列入年度述职内容核验。 -/
@[legal_model] structure Art38AnnualReportCheck where
  mustIncludeInAnnualReport : FactStatus
  annualReportCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def evalArt38AnnualReport
    (tier : Option OfficialTier) (includedInAnnualReport perRegulations : FactStatus) :
    Art38AnnualReportCheck :=
  match tier with
  | some .leadingCadre =>
    { mustIncludeInAnnualReport := .established
      annualReportCompliant := FactStatus.and includedInAnnualReport perRegulations }
  | some .ordinaryStateFunctionary =>
    { mustIncludeInAnnualReport := .negated
      annualReportCompliant := .negated }
  | none =>
    { mustIncludeInAnnualReport := .undetermined
      annualReportCompliant := .undetermined }

@[legal_model] def art38Binding :
    LegalModel (Option OfficialTier → FactStatus → FactStatus → Art38AnnualReportCheck) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 38 "1"
      "加强对领导干部学法用法情况的监督。领导干部学法用法情况应当按照规定列入年度述职内容。")
    "第 38 条要求领导干部学法用法情况按照规定列入年度述职内容；一般非领导干部国家工作人员不适用本条年度述职强制条款。"
    "与第 37 条共同构成领导干部高于一般国家工作人员的专项法治约束。"
    evalArt38AnnualReport

/-- 第 38 条全输出全称定理（含领导干部与一般国家工作人员对照）。 -/
theorem art38_annual_report_full_iff (t : Option OfficialTier) (inc reg : FactStatus) :
    ((evalArt38AnnualReport t inc reg).mustIncludeInAnnualReport = .established ↔ t = some .leadingCadre) ∧
    ((evalArt38AnnualReport t inc reg).mustIncludeInAnnualReport = .negated ↔ t = some .ordinaryStateFunctionary) ∧
    ((evalArt38AnnualReport t inc reg).annualReportCompliant = .established ↔
        t = some .leadingCadre ∧ inc = .established ∧ reg = .established) ∧
    ((evalArt38AnnualReport t inc reg).annualReportCompliant = .negated ↔
        t = some .ordinaryStateFunctionary ∨
        (t = some .leadingCadre ∧ (inc = .negated ∨ reg = .negated))) := by
  cases t with
  | none => cases inc <;> cases reg <;> decide
  | some k => cases k <;> cases inc <;> cases reg <;> decide

/-! ## 三、青少年四方协同与教育行政部门职责（第 39—40 条） -/

/-- 第 39 条明列的青少年法治宣传教育四方协同主体。 -/
@[legal_model, legal_non_action] inductive YouthEducationPartner where
  | state
  | society
  | school
  | family
  deriving DecidableEq, Repr

@[legal_model] def art39YouthPartners : LegalModel (List YouthEducationPartner) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 39 "1"
      "国家、社会、学校、家庭加强协同配合，根据青少年的身心特点和成长需求，对青少年开展法治宣传教育，普及青少年在家庭生活、校园学习、社会活动中所必需的法律知识，教育引导青少年树立守法意识、规则意识、诚信意识和防范违法犯罪的意识，自觉遵守法律规定，规范自身行为，维护自身合法权益，尊重他人合法权益。")
    "第 39 条确立国家、社会、学校、家庭四方协同开展青少年法治宣传教育，并须契合青少年身心特点和成长需求。"
    "四方协同与第 40—44 条各方具体法定职责衔接。"
    [.state, .society, .school, .family]

@[legal_model] def art39YouthPartnersMapping : EnumerationMapping art39YouthPartners :=
  art39YouthPartners.mapAtoms
    [("国家", .state),
     ("社会", .society),
     ("学校", .school),
     ("家庭", .family)]

/-- 第 39 条明列的四种青少年法治意识。 -/
@[legal_model, legal_non_action] inductive YouthLegalAwareness where
  | lawAbiding
  | ruleAwareness
  | integrityAwareness
  | crimePreventionAwareness
  deriving DecidableEq, Repr

@[legal_model] def art39YouthAwarenesses : LegalModel (List YouthLegalAwareness) :=
  art39YouthPartners.withExpected
    [.lawAbiding, .ruleAwareness, .integrityAwareness, .crimePreventionAwareness]
    "第 39 条明列守法意识、规则意识、诚信意识和防范违法犯罪的意识四项培养目标。"

@[legal_model] def art39YouthAwarenessesMapping : EnumerationMapping art39YouthAwarenesses :=
  art39YouthAwarenesses.mapAtoms
    [("守法意识", .lawAbiding),
     ("规则意识", .ruleAwareness),
     ("诚信意识", .integrityAwareness),
     ("防范违法犯罪的意识", .crimePreventionAwareness)]

/-- 第 39 条四方协同与身心适配核验。 -/
@[legal_model] def evalArt39YouthSynergy
    (fourPartnersCoordinate fitsPhysicalMentalNeeds coversEssentialKnowledgeAndAwareness : FactStatus) :
    FactStatus :=
  FactStatus.all [fourPartnersCoordinate, fitsPhysicalMentalNeeds, coversEssentialKnowledgeAndAwareness]

@[legal_model] def art39Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art39YouthPartners.withExpected evalArt39YouthSynergy
    "国家、社会、学校、家庭协同配合、契合青少年身心特点和成长需求并开展法治宣传教育、普及必需法律知识、引导形成四项意识和行为习惯、维护自身并尊重他人合法权益时，符合第 39 条要求。"

/-- 第 39 条全称定理。 -/
theorem art39_youth_synergy_iff (a b c : FactStatus) :
    (evalArt39YouthSynergy a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt39YouthSynergy a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 第 40 条教育行政部门三款职责输出。 -/
@[legal_model] structure Art40EducationDeptDuty where
  curriculumAndEvalMet : FactStatus
  teacherTeamMet : FactStatus
  activityCoordinationMet : FactStatus
  allMet : FactStatus
  deriving DecidableEq, Repr

/-- 第 40 条三款规则：
- 第 1 款：融入各阶段 + 明确目标内容评价 + 推广实践教学和案例教学 + 融入教材并纳入综合素质评价（`stagesAndMaterialsAndEval`）；
- 第 2 款：加强师资培养培训并建立稳定专职或者兼职师资队伍（`hasFullTimeTeachers ∨ hasPartTimeTeachers`，且 `trainingStrengthened`）；
- 第 3 款：加强对学校各类法治宣传教育活动的协调指导。 -/
@[legal_model] def evalArt40EducationDept
    (stagesAndMaterialsAndEval trainingStrengthened
     hasFullTimeTeachers hasPartTimeTeachers activityCoordination : FactStatus) :
    Art40EducationDeptDuty :=
  let stableTeam := FactStatus.and trainingStrengthened (FactStatus.or hasFullTimeTeachers hasPartTimeTeachers)
  { curriculumAndEvalMet := stagesAndMaterialsAndEval
    teacherTeamMet := stableTeam
    activityCoordinationMet := activityCoordination
    allMet := FactStatus.all [stagesAndMaterialsAndEval, stableTeam, activityCoordination] }

@[legal_model] def art40Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art40EducationDeptDuty) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 40 "1"
      "教育行政部门应当将法治教育融入学校教育的各个阶段，明确各级各类学校法治教育目标、内容以及评价要求，推广法治实践教学和案例教学，将法治教育内容融入相关教材，将法治素养纳入学生综合素质评价范围。")
    "第 40 条三款规定教育行政部门的课程教材与综合素质评价职责、专职或兼职稳定师资队伍建设职责及学校活动协调指导职责。"
    "第 2 款“专职或者兼职”为合法析取，具备其一且加强培养培训即满足队伍形式要件。"
    evalArt40EducationDept
    (supporting := [
      ⟨publicityFamily.source .enacted2025 40 "2"
        "教育行政部门应当加强法治教育师资培养和培训，建立稳定的专职或者兼职法治教育师资队伍。",
       .relatedProvision, "第 40 条第 2 款师资培养培训与专兼职队伍建设。"⟩,
      ⟨publicityFamily.source .enacted2025 40 "3"
        "教育行政部门应当加强对学校各类法治宣传教育活动的协调指导。",
       .relatedProvision, "第 40 条第 3 款协调指导职责。"⟩])

/-- 第 40 条全输出全称定理。 -/
theorem art40_education_dept_full_iff (c tr ft pt ac : FactStatus) :
    ((evalArt40EducationDept c tr ft pt ac).curriculumAndEvalMet = .established ↔ c = .established) ∧
    ((evalArt40EducationDept c tr ft pt ac).curriculumAndEvalMet = .negated ↔ c = .negated) ∧
    ((evalArt40EducationDept c tr ft pt ac).teacherTeamMet = .established ↔
        tr = .established ∧ (ft = .established ∨ pt = .established)) ∧
    ((evalArt40EducationDept c tr ft pt ac).teacherTeamMet = .negated ↔
        tr = .negated ∨ (ft = .negated ∧ pt = .negated)) ∧
    ((evalArt40EducationDept c tr ft pt ac).activityCoordinationMet = .established ↔ ac = .established) ∧
    ((evalArt40EducationDept c tr ft pt ac).activityCoordinationMet = .negated ↔ ac = .negated) ∧
    ((evalArt40EducationDept c tr ft pt ac).allMet = .established ↔
        c = .established ∧ tr = .established ∧ (ft = .established ∨ pt = .established) ∧ ac = .established) ∧
    ((evalArt40EducationDept c tr ft pt ac).allMet = .negated ↔
        c = .negated ∨ tr = .negated ∨ (ft = .negated ∧ pt = .negated) ∨ ac = .negated) := by
  cases c <;> cases tr <;> cases ft <;> cases pt <;> cases ac <;> decide

/-! ## 四、各级各类学校与中小学校精准分工及“应当/可以”二分（第 41 条） -/

/-- 第 41 条区分的学校类别：中小学校 vs 其他各级各类学校（高校、职业院校等）。 -/
@[legal_model, legal_non_action] inductive SchoolCategory where
  | primaryOrSecondarySchool
  | otherSchool
  deriving DecidableEq, Repr

@[legal_model] def art41SchoolCategories : LegalModel (List SchoolCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 41 "1"
      "各级各类学校应当开设法治教育课程，利用青少年法治教育实践基地等场所开展法治实践教育。中小学校应当按照要求聘任法治副校长，配备受过专业培养或者经过专门培训、能够胜任法治教育任务的教师，可以聘任校外法治辅导员。")
    "第 41 条两款区分“各级各类学校”普遍强制义务（第 1 款开课与实践、第 2 款融入学校教育与日常管理、开展多种形式法治主题教育、加强校园法治文化建设）与“中小学校”专属强制义务（法治副校长、合格专培教师）及任意性权限（可以聘任校外法治辅导员）。"
    "高校等非中小学校虽不负第 1 款中小学校专属聘任法治副校长义务，但同样受第 2 款全部三项普遍义务约束；中小学校未聘任校外法治辅导员不构成违法。"
    [.primaryOrSecondarySchool, .otherSchool]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 41 "2"
        "各级各类学校应当将法治宣传教育融入学校教育与日常管理，开展多种形式的法治主题教育，加强校园法治文化建设。",
       .relatedProvision, "第 41 条第 2 款各级各类学校普遍义务：融入学校教育与日常管理、开展多种形式法治主题教育、加强校园法治文化建设。"⟩])
    (externalFacts := ["学校类别、开设课程与实践教育情况、融入学校教育与日常管理情况、开展多种形式法治主题教育情况、校园法治文化建设情况，以及中小学校法治副校长与受培胜任教师配备情况。"])

@[legal_model] def art41SchoolCategoriesMapping : EnumerationMapping art41SchoolCategories :=
  art41SchoolCategories.mapAtoms
    [("中小学校", .primaryOrSecondarySchool),
     ("各级各类学校", .otherSchool)]

/-- 第 41 条两款综合核验输出：区分普遍义务（含第 1 款课程实践及第 2 款融入管理、主题教育、校园文化）、中小学专属强制义务、任意性校外辅导员许可与总体合规。 -/
@[legal_model] structure Art41SchoolCompliance where
  generalSchoolDutiesMet : FactStatus
  primarySecondarySpecialDutiesMet : FactStatus
  offCampusCounselorPermitted : FactStatus
  overallCompliant : FactStatus
  deriving DecidableEq, Repr

/-- 第 41 条规则（完整涵盖第 1 款与第 2 款）：
1. 普遍义务（所有学校）：
   - 第 1 款：开设法治教育课程且开展法治实践教育（`courseAndPractice`）；
   - 第 2 款：将法治宣传教育融入学校教育与日常管理（`integratedIntoEducationAndDailyMgmt`）、开展多种形式的法治主题教育（`diverseThematicEducation`）、加强校园法治文化建设（`campusRuleOfLawCulture`）；
   四项须同时满足，单缺主题教育即导致两类学校均不合规；
2. 中小学校专属强制义务（`primaryOrSecondarySchool`）：
   - 按要求聘任法治副校长（`vicePrincipalAppointed`）；
   - 配备“受过专业培养（`profTrained`）**或者**经过专门培训（`specTrained`）”**且**“能够胜任法治教育任务（`teacherCompetent`）”的教师；
   - 非中小学校不受此款中小学专属义务约束（`primarySecondarySpecialDutiesMet = .established` 表示无中小学专属违约）；
3. 校外法治辅导员（`可以聘任`）：对中小学校为明示许可（`.established`），且**不纳入 `overallCompliant` 强制合取**——未聘任不构成违反第 41 条。 -/
@[legal_model] def evalArt41School
    (school : Option SchoolCategory)
    (courseAndPractice integratedIntoEducationAndDailyMgmt
     diverseThematicEducation campusRuleOfLawCulture
     vicePrincipalAppointed profTrained specTrained teacherCompetent : FactStatus) :
    Art41SchoolCompliance :=
  let general :=
    FactStatus.all
      [courseAndPractice, integratedIntoEducationAndDailyMgmt,
       diverseThematicEducation, campusRuleOfLawCulture]
  let teacherQual := FactStatus.and (FactStatus.or profTrained specTrained) teacherCompetent
  let psSpecial : FactStatus := match school with
    | some .primaryOrSecondarySchool => FactStatus.and vicePrincipalAppointed teacherQual
    | some .otherSchool => .established
    | none => .undetermined
  let counselorPerm : FactStatus := match school with
    | some .primaryOrSecondarySchool => .established
    | some .otherSchool => .negated
    | none => .undetermined
  let overall := match school with
    | some .primaryOrSecondarySchool => FactStatus.and general psSpecial
    | some .otherSchool => general
    | none => FactStatus.and general .undetermined
  { generalSchoolDutiesMet := general
    primarySecondarySpecialDutiesMet := psSpecial
    offCampusCounselorPermitted := counselorPerm
    overallCompliant := overall }

@[legal_model] def art41Binding :
    LegalModel (Option SchoolCategory → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → FactStatus → Art41SchoolCompliance) :=
  art41SchoolCategories.withExpected evalArt41School
    "精准区分第 41 条两款各级各类学校普遍义务（含第 2 款融入管理、多种形式主题教育、校园文化）、中小学校法治副校长与受培胜任教师强制义务，以及“可以聘任校外法治辅导员”的非强制许可性质。"
    (scopeNote := "不把中小学校“可以聘任校外法治辅导员”误编码为强制义务，也不把中小学专属义务错误扩张至高校，且单缺第 2 款法治主题教育时两类学校均不能通过。")

@[legal_auxiliary "强三值合取否定辅助引理"]
private theorem lp_and_eq_negated_iff (a b : FactStatus) :
    FactStatus.and a b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "强三值析取成立辅助引理"]
private theorem lp_or_eq_established_iff (a b : FactStatus) :
    FactStatus.or a b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

/-- 第 41 条全输出全称定理一：普遍义务（含第 2 款三项）与中小学专属强制义务（含专业培养/专门培训析取与胜任合取）。 -/
theorem art41_school_duties_full_iff
    (s : Option SchoolCategory) (cp dm th cc vp pt st tc : FactStatus) :
    ((evalArt41School s cp dm th cc vp pt st tc).generalSchoolDutiesMet = .established ↔
        cp = .established ∧ dm = .established ∧ th = .established ∧ cc = .established) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).generalSchoolDutiesMet = .negated ↔
        cp = .negated ∨ dm = .negated ∨ th = .negated ∨ cc = .negated) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).primarySecondarySpecialDutiesMet = .established ↔
        s = some .otherSchool ∨
        (s = some .primaryOrSecondarySchool ∧ vp = .established ∧
          (pt = .established ∨ st = .established) ∧ tc = .established)) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).primarySecondarySpecialDutiesMet = .negated ↔
        s = some .primaryOrSecondarySchool ∧
          (vp = .negated ∨ (pt = .negated ∧ st = .negated) ∨ tc = .negated)) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).offCampusCounselorPermitted = .established ↔
        s = some .primaryOrSecondarySchool) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).offCampusCounselorPermitted = .negated ↔
        s = some .otherSchool) := by
  dsimp only [evalArt41School]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [FactStatus.all, lp_and_eq_negated_iff]
  · cases s with
    | none => simp
    | some k =>
      cases k <;> simp [FactStatus.and_eq_established_iff, lp_or_eq_established_iff]
  · cases s with
    | none => simp
    | some k =>
      cases k <;> simp [lp_and_eq_negated_iff, FactStatus.or_eq_negated_iff]
  · cases s with
    | none => decide
    | some k => cases k <;> decide
  · cases s with
    | none => decide
    | some k => cases k <;> decide

/-- 第 41 条全输出全称定理二：总体合规条件（显性证明单缺第 2 款多种形式法治主题教育时两类学校均不能通过，且保留非中小学免副校长及中小学教师双培路径与胜任要求）。 -/
theorem art41_overall_compliance_iff
    (s : Option SchoolCategory) (cp dm th cc vp pt st tc : FactStatus) :
    ((evalArt41School s cp dm th cc vp pt st tc).overallCompliant = .established ↔
        cp = .established ∧ dm = .established ∧ th = .established ∧ cc = .established ∧
        (s = some .otherSchool ∨
          (s = some .primaryOrSecondarySchool ∧ vp = .established ∧
            (pt = .established ∨ st = .established) ∧ tc = .established))) ∧
    ((evalArt41School s cp dm th cc vp pt st tc).overallCompliant = .negated ↔
        cp = .negated ∨ dm = .negated ∨ th = .negated ∨ cc = .negated ∨
        (s = some .primaryOrSecondarySchool ∧
          (vp = .negated ∨ (pt = .negated ∧ st = .negated) ∨ tc = .negated))) ∧
    ((evalArt41School (some .otherSchool) .established .established .negated .established
        .negated .negated .negated .negated).overallCompliant = .negated) ∧
    ((evalArt41School (some .primaryOrSecondarySchool) .established .established .negated .established
        .established .established .established .established).overallCompliant = .negated) := by
  dsimp only [evalArt41School]
  refine ⟨?_, ?_, by decide, by decide⟩
  · cases s with
    | none =>
      have h := FactStatus.and_undetermined_not_established
        (FactStatus.all [cp, dm, th, cc])
      simp [h.1]
    | some k =>
      cases k <;>
        simp [FactStatus.all, FactStatus.and_eq_established_iff, lp_or_eq_established_iff, and_assoc]
  · cases s with
    | none => simp [FactStatus.all, lp_and_eq_negated_iff]
    | some k =>
      cases k <;>
        simp [FactStatus.all, lp_and_eq_negated_iff, FactStatus.or_eq_negated_iff, or_assoc]

/-! ## 五、外部机关律协支持学校、监护人教育与网络未成年人保护（第 42—44 条） -/

/-- 第 42 条明列的支持学校开展法治教育的外部机关与社会组织。 -/
@[legal_model, legal_non_action] inductive SchoolSupportBody where
  | judicialOrgan
  | procuratorialOrgan
  | publicSecurityDept
  | justiceAdminDept
  | lawyersAssociation
  deriving DecidableEq, Repr

@[legal_model] def art42SupportBodies : LegalModel (List SchoolSupportBody) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 42 "1"
      "审判机关、检察机关以及公安、司法行政等部门，律师协会等社会组织，应当支持学校按照教育教学计划开展法治教育，提供法治实践教育资源，支持教育行政部门、学校开发法治教育课程。")
    "第 42 条明列审判机关、检察机关、公安、司法行政等部门及律师协会等社会组织，对学校承担支持教学计划、提供实践资源、支持课程开发三项职责。"
    "原文以“等部门”“等社会组织”保留开放性。"
    [.judicialOrgan, .procuratorialOrgan, .publicSecurityDept, .justiceAdminDept, .lawyersAssociation]

@[legal_model] def art42SupportBodiesMapping : EnumerationMapping art42SupportBodies :=
  art42SupportBodies.mapAtoms
    [("审判机关", .judicialOrgan),
     ("检察机关", .procuratorialOrgan),
     ("公安", .publicSecurityDept),
     ("司法行政", .justiceAdminDept),
     ("律师协会", .lawyersAssociation)]

@[legal_model, legal_organization_use] def art42SupportBodiesRefs :
    OrganizationReferences art42SupportBodiesMapping :=
  ⟨fun
    | .judicialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)
    | .procuratorialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleProcuratorateType)
    | _ => none⟩

/-- 第 42 条外部支持学校法治教育核验。 -/
@[legal_model] def evalArt42SchoolSupport
    (body : Option SchoolSupportBody)
    (supportsTeachingPlan providesPracticeResources supportsCourseDevelopment : FactStatus) :
    FactStatus :=
  let bOk : FactStatus := match body with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [bOk, supportsTeachingPlan, providesPracticeResources, supportsCourseDevelopment]

@[legal_model] def art42Binding :
    LegalModel (Option SchoolSupportBody → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art42SupportBodies.withExpected evalArt42SchoolSupport
    "审判、检察、公安、司法行政等部门及律师协会等社会组织履行三项学校支持义务时，符合第 42 条要求。"

/-- 第 42 条全称定理。 -/
theorem art42_school_support_iff (b : Option SchoolSupportBody) (p r c : FactStatus) :
    (evalArt42SchoolSupport b p r c = .established ↔
        b.isSome ∧ p = .established ∧ r = .established ∧ c = .established) ∧
    (evalArt42SchoolSupport b p r c = .negated ↔
        p = .negated ∨ r = .negated ∨ c = .negated) := by
  cases b with
  | none => cases p <;> cases r <;> cases c <;> decide
  | some k => cases k <;> cases p <;> cases r <;> cases c <;> decide

/-- 第 43 条：未成年人父母或其他监护人家庭法治教育义务核验。 -/
@[legal_model] def evalArt43GuardianDuty
    (isParentOrGuardian ageAppropriateEducation buildsSelfProtectionAndLawfulHabits : FactStatus) :
    FactStatus :=
  FactStatus.all [isParentOrGuardian, ageAppropriateEducation, buildsSelfProtectionAndLawfulHabits]

@[legal_model] def art43Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 43 "1"
      "未成年人的父母或者其他监护人应当提高对未成年人进行法治教育的意识和能力，针对不同年龄段未成年人的身心发展特点，教育未成年人增强自我保护意识，养成守法行为习惯。")
    "第 43 条规定未成年人父母或其他监护人应提高法治教育意识和能力，针对不同年龄段身心发展特点，教育未成年人增强自我保护意识并养成守法行为习惯。"
    "与家庭教育促进法及未成年人保护法监护职责衔接。"
    evalArt43GuardianDuty

/-- 第 43 条全称定理。 -/
theorem art43_guardian_duty_iff (g a b : FactStatus) :
    (evalArt43GuardianDuty g a b = .established ↔
        g = .established ∧ a = .established ∧ b = .established) ∧
    (evalArt43GuardianDuty g a b = .negated ↔
        g = .negated ∨ a = .negated ∨ b = .negated) := by
  cases g <;> cases a <;> cases b <;> decide

/-- 第 44 条：网络服务提供者未成年人网络法治宣传教育与网络保护双重义务核验。 -/
@[legal_model] def evalArt44MinorCyberProtection
    (isNetworkProvider conductsMinorCyberPublicity fulfillsMinorProtectionObligation : FactStatus) :
    FactStatus :=
  FactStatus.all [isNetworkProvider, conductsMinorCyberPublicity, fulfillsMinorProtectionObligation]

@[legal_model] def art44Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 44 "1"
      "网络服务提供者应当依法开展未成年人网络法治宣传教育，履行未成年人网络保护义务，引导未成年人养成文明网络行为习惯，营造有利于未成年人身心健康的网络环境。")
    "第 44 条对网络服务提供者叠加未成年人网络法治宣传教育、网络保护、文明网络行为习惯引导及健康网络环境建设职责。"
    "与第 31 条第 2 款面向一般从业人员和网络用户的强制义务相叠加。"
    evalArt44MinorCyberProtection

/-- 第 44 条全称定理。 -/
theorem art44_minor_cyber_protection_iff (n p o : FactStatus) :
    (evalArt44MinorCyberProtection n p o = .established ↔
        n = .established ∧ p = .established ∧ o = .established) ∧
    (evalArt44MinorCyberProtection n p o = .negated ↔
        n = .negated ∨ p = .negated ∨ o = .negated) := by
  cases n <;> cases p <;> cases o <;> decide


/-! ## 六、逐款核对抽取字段

以下枚举是核验所用的事实维度。并列出现的字段不自动表示合取，
尤其须区别第 40、41 条的选择条件和第 41 条的任意性许可。
同款多条记录按各自原句定位。抽取补出的主体标签不能单独证明职责归属。 -/

/-- 第 33 条核验维度。 -/
@[legal_model, legal_non_action] inductive OfficialConstitutionField where
  | study
  | awareness
  | principles
  | spirit
  | mission
  | statePublicity
  | oathSystem
  | authority
  | loyalty | observance | upholding
  deriving DecidableEq, Repr

@[legal_model] def officialLearningFields : LegalModel (List OfficialConstitutionField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 33 "1"
      "国家工作人员应当加强宪法学习，树立宪法意识，恪守宪法原则，弘扬宪法精神，履行宪法使命。")
    "国家工作人员学习宪法并履行宪法使命。"
    "学习等五项对应第 1 款第二句。"
    [.study, .awareness, .principles, .spirit, .mission]

@[legal_model] def officialLearningTerms : EnumerationMapping officialLearningFields :=
  officialLearningFields.mapAtoms
    [("国家工作人员应当加强宪法学习", .study),
     ("树立宪法意识", .awareness),
     ("恪守宪法原则", .principles),
     ("弘扬宪法精神", .spirit),
     ("履行宪法使命", .mission)]

@[norm_projection] def officialLearningProjection : EnumerationProjection officialLearningFields :=
  officialLearningTerms.statement .duty "国家工作人员"
    (decode := officialLearningTerms.decodeParts "，" ["国家工作人员应当", "", "", "", ""])
    (variants := [(fun t => t.replace "履行宪法使命" "", none)])

@[legal_model] def stateConstitutionEducationFields : LegalModel (List OfficialConstitutionField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 33 "1"
      "国家加强国家工作人员宪法宣传教育。")
    "国家加强面向国家工作人员的宪法宣传教育。"
    "该项由国家承担，与个人学习分别核对。"
    [.statePublicity]

@[legal_model] def stateConstitutionEducationTerms : EnumerationMapping stateConstitutionEducationFields :=
  stateConstitutionEducationFields.mapAtoms
    [("国家加强国家工作人员宪法宣传教育", .statePublicity)]

@[norm_projection] def stateConstitutionEducationProjection : EnumerationProjection stateConstitutionEducationFields :=
  stateConstitutionEducationTerms.statement .duty "国家"
    (decode := stateConstitutionEducationTerms.decodeWrapped "国家")

@[legal_model] def constitutionalOathFields : LegalModel (List OfficialConstitutionField) :=
  ⟨art33Binding.reading,
    [.oathSystem, .authority, .loyalty, .observance, .upholding]⟩

@[legal_model] def constitutionalOathTerms : EnumerationMapping constitutionalOathFields :=
  constitutionalOathFields.mapEntries
    [("国家实行宪法宣誓制度", [.oathSystem]),
     ("彰显宪法权威", [.authority]),
     ("激励和教育国家工作人员忠于宪法、遵守宪法、维护宪法", [.loyalty, .observance, .upholding])]

@[norm_projection] def constitutionalOathProjection : EnumerationProjection constitutionalOathFields :=
  constitutionalOathTerms.statement .procedure "国家"
    (decode := constitutionalOathTerms.decodeParts "，" ["国家", "", ""])
    (variants := [(fun t => t.replace "维护宪法" "", none)])

/-- 第 34 条核验维度。 -/
@[legal_model, legal_non_action] inductive ExemplaryField where
  | respect | study | observance | use
  | lawfulPerformance
  | fiveCapabilities
  deriving DecidableEq, Repr

@[legal_model] def exemplaryConductFields : LegalModel (List ExemplaryField) :=
  ⟨art34Binding.reading,
    [.respect, .study, .observance, .use, .lawfulPerformance, .fiveCapabilities]⟩

@[legal_model] def exemplaryConductTerms : EnumerationMapping exemplaryConductFields :=
  exemplaryConductFields.mapEntries
    [("国家工作人员应当带头尊法学法守法用法", [.respect, .study, .observance, .use]),
     ("树立依法履职的法治观念", [.lawfulPerformance]),
     ("提高运用法治思维和法治方式深化改革、推动发展、化解矛盾、维护稳定、应对风险的能力", [.fiveCapabilities])]

@[norm_projection] def exemplaryConductProjection : EnumerationProjection exemplaryConductFields :=
  exemplaryConductTerms.statement .duty "国家工作人员"
    (decode := exemplaryConductTerms.decodeParts "，" ["国家工作人员应当", "", ""])
    (variants := [(fun t => t.replace "应对风险" "", none)])

/-- 第 35 条核验维度。 -/
@[legal_model, legal_non_action] inductive RecruitmentField where
  | recruitmentScope
  | legalKnowledgeInExam
  deriving DecidableEq, Repr

@[legal_model] def recruitmentExamFields : LegalModel (List RecruitmentField) :=
  ⟨art35Binding.reading,
    [.recruitmentScope, .legalKnowledgeInExam]⟩

@[legal_model] def recruitmentExamTerms : EnumerationMapping recruitmentExamFields :=
  recruitmentExamFields.mapAtoms
    [("录用国家工作人员", .recruitmentScope),
     ("应当将有关法律知识纳入录用考试内容", .legalKnowledgeInExam)]

@[norm_projection] def recruitmentExamProjection : EnumerationProjection recruitmentExamFields :=
  recruitmentExamTerms.statement .duty "录用国家工作人员的单位"
    (decode := recruitmentExamTerms.decodeSplit "，" "录用国家工作人员，应当")
    (prerequisites := ["录用国家工作人员"])

/-- 第 36 条核验维度。 -/
@[legal_model, legal_non_action] inductive DailyStudyField where
  | workNature | workFeatures
  | variedEducation
  | dailySystem
  | trainingProgram
  | trainingPlan
  deriving DecidableEq, Repr

@[legal_model] def employerEducationFields : LegalModel (List DailyStudyField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 36 "1"
      "国家工作人员所在单位应当根据工作性质和特点，采取多种形式开展法治教育。")
    "所在单位结合工作性质和特点开展多种形式的法治教育。"
    "只核对所在单位职责。"
    [.workNature, .workFeatures, .variedEducation]

@[legal_model] def employerEducationTerms : EnumerationMapping employerEducationFields :=
  employerEducationFields.mapEntries
    [("国家工作人员所在单位应当根据工作性质和特点", [.workNature, .workFeatures]),
     ("采取多种形式开展法治教育", [.variedEducation])]

@[norm_projection] def employerEducationProjection : EnumerationProjection employerEducationFields :=
  employerEducationTerms.statement .duty "国家工作人员所在单位"
    (decode := employerEducationTerms.decodeParts "，" ["国家工作人员所在单位应当", ""])

@[legal_model] def dailyStudySystemFields : LegalModel (List DailyStudyField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 36 "1"
      "健全国家工作人员日常学法制度。")
    "健全日常学法制度。"
    "原句未明列主体，“国家”仅标识抽取记录。"
    [.dailySystem]

@[legal_model] def dailyStudySystemTerms : EnumerationMapping dailyStudySystemFields :=
  dailyStudySystemFields.mapAtoms
    [("健全国家工作人员日常学法制度", .dailySystem)]

@[norm_projection] def dailyStudySystemProjection : EnumerationProjection dailyStudySystemFields :=
  dailyStudySystemTerms.statement .other "国家"

@[legal_model] def trainingPlansFields : LegalModel (List DailyStudyField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 36 "2"
      "有关部门应当将法治教育纳入国家工作人员教育培训规划、计划。")
    "有关部门将法治教育纳入教育培训规划和计划。"
    "与所在单位职责分开核验。"
    [.trainingProgram, .trainingPlan]

@[legal_model] def trainingPlansTerms : EnumerationMapping trainingPlansFields :=
  trainingPlansFields.mapAtoms
    [("有关部门应当将法治教育纳入国家工作人员教育培训规划", .trainingProgram),
     ("计划", .trainingPlan)]

@[norm_projection] def trainingPlansProjection : EnumerationProjection trainingPlansFields :=
  trainingPlansTerms.statement .duty "有关部门"
    (decode := trainingPlansTerms.decodeParts "、" ["有关部门应当", ""])

/-- 第 37 条核验维度。 -/
@[legal_model, legal_non_action] inductive CadreListField where
  | partyRulesList
  | lawsList
  | constitution | dutyRelatedLaws
  | dynamicAdjustment
  deriving DecidableEq, Repr

@[legal_model] def cadreListSystemFields : LegalModel (List CadreListField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 37 "1"
      "实行领导干部应知应会党内法规和法律法规清单制度。")
    "实行领导干部应知应会党内法规和法律法规清单制度。"
    "“国家”为抽取标签，第 2 款另列有关部门、单位。"
    [.partyRulesList, .lawsList]

@[legal_model] def cadreListSystemTerms : EnumerationMapping cadreListSystemFields :=
  cadreListSystemFields.mapAtoms
    [("实行领导干部应知应会党内法规", .partyRulesList),
     ("和法律法规清单制度", .lawsList)]

@[norm_projection] def cadreListSystemProjection : EnumerationProjection cadreListSystemFields :=
  cadreListSystemTerms.statement .procedure "国家"
    (decode := cadreListSystemTerms.decodeParts "和" ["", "和"])

@[legal_model] def cadreListContentFields : LegalModel (List CadreListField) :=
  ⟨art37Binding.reading,
    [.constitution, .dutyRelatedLaws, .dynamicAdjustment]⟩

@[legal_model] def cadreListContentTerms : EnumerationMapping cadreListContentFields :=
  cadreListContentFields.mapEntries
    [("有关部门、单位应当将宪法和与履职密切相关的法律法规纳入领导干部应知应会法律法规清单", [.constitution, .dutyRelatedLaws]),
     ("并动态调整", [.dynamicAdjustment])]

@[norm_projection] def cadreListContentProjection : EnumerationProjection cadreListContentFields :=
  cadreListContentTerms.statement .duty "有关部门、单位"
    (decode := cadreListContentTerms.decodeParts "，" ["有关部门、单位应当", ""])
    (variants := [(fun t => t.replace "，并动态调整" "", none)])

/-- 第 38 条核验维度。 -/
@[legal_model, legal_non_action] inductive CadreReviewField where
  | studyAndUseOversight
  | studyAndUseInReport | accordingToRules
  deriving DecidableEq, Repr

@[legal_model] def cadreSupervisionFields : LegalModel (List CadreReviewField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 38 "1"
      "加强对领导干部学法用法情况的监督。")
    "加强领导干部学法用法情况监督。"
    "“有关部门”为抽取标签，原句未指定具体监督机关。"
    [.studyAndUseOversight]

@[legal_model] def cadreSupervisionTerms : EnumerationMapping cadreSupervisionFields :=
  cadreSupervisionFields.mapAtoms
    [("加强对领导干部学法用法情况的监督", .studyAndUseOversight)]

@[norm_projection] def cadreSupervisionProjection : EnumerationProjection cadreSupervisionFields :=
  cadreSupervisionTerms.statement .duty "有关部门"

@[legal_model] def cadreAnnualReportFields : LegalModel (List CadreReviewField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 38 "1"
      "领导干部学法用法情况应当按照规定列入年度述职内容。")
    "领导干部学法用法情况按照规定列入年度述职内容。"
    "年度述职时为抽取的时间字段，具体程序另核。"
    [.studyAndUseInReport, .accordingToRules]

@[legal_model] def cadreAnnualReportTerms : EnumerationMapping cadreAnnualReportFields :=
  cadreAnnualReportFields.mapEntries
    [("领导干部学法用法情况应当按照规定列入年度述职内容", [.studyAndUseInReport, .accordingToRules])]

@[norm_projection] def cadreAnnualReportProjection : EnumerationProjection cadreAnnualReportFields :=
  cadreAnnualReportTerms.statement .duty "领导干部"
    (decode := cadreAnnualReportTerms.decodeWrapped "领导干部")
    (proceduralTiming := some "年度述职时")

/-- 第 39 条核验维度。 -/
@[legal_model, legal_non_action] inductive YouthSynergyField where
  | coordination
  | physicalMentalFit | growthNeeds
  | youthPublicity
  | familyKnowledge | schoolKnowledge | socialKnowledge
  | lawAwareness | rules | integrity | prevention
  | legalObservance
  | selfRegulation
  | ownRights
  | othersRights
  deriving DecidableEq, Repr

@[legal_model] def youthEducationFields : LegalModel (List YouthSynergyField) :=
  ⟨art39Binding.reading,
    [.coordination, .physicalMentalFit, .growthNeeds, .youthPublicity,
     .familyKnowledge, .schoolKnowledge, .socialKnowledge, .lawAwareness, .rules, .integrity,
     .prevention, .legalObservance, .selfRegulation, .ownRights, .othersRights]⟩

@[legal_model] def youthEducationTerms : EnumerationMapping youthEducationFields :=
  youthEducationFields.mapEntries
    [("国家、社会、学校、家庭加强协同配合", [.coordination]),
     ("根据青少年的身心特点和成长需求", [.physicalMentalFit, .growthNeeds]),
     ("对青少年开展法治宣传教育", [.youthPublicity]),
     ("普及青少年在家庭生活、校园学习、社会活动中所必需的法律知识", [.familyKnowledge, .schoolKnowledge, .socialKnowledge]),
     ("教育引导青少年树立守法意识、规则意识、诚信意识和防范违法犯罪的意识", [.lawAwareness, .rules, .integrity, .prevention]),
     ("自觉遵守法律规定", [.legalObservance]),
     ("规范自身行为", [.selfRegulation]),
     ("维护自身合法权益", [.ownRights]),
     ("尊重他人合法权益", [.othersRights])]

@[norm_projection] def youthEducationProjection : EnumerationProjection youthEducationFields :=
  youthEducationTerms.statement .duty "国家、社会、学校、家庭"
    (decode := youthEducationTerms.decodeParts "，" ["国家、社会、学校、家庭", "", "", "", "", "", "", "", ""])
    (variants := [(fun t => t.replace "，尊重他人合法权益" "", none)])

/-- 第 40 条核验维度。 -/
@[legal_model, legal_non_action] inductive EducationDeptField where
  | allStages
  | goals | content | evaluationRequirements
  | practicalTeaching | caseTeaching
  | materials
  | literacyAssessment
  | teacherPreparation | teacherTraining
  | stableFullTime | stablePartTime
  | activityCoordination | activityGuidance
  deriving DecidableEq, Repr

@[legal_model] def schoolCurriculumFields : LegalModel (List EducationDeptField) :=
  ⟨art40Binding.reading,
    [.allStages, .goals, .content, .evaluationRequirements, .practicalTeaching, .caseTeaching, .materials, .literacyAssessment]⟩

@[legal_model] def schoolCurriculumTerms : EnumerationMapping schoolCurriculumFields :=
  schoolCurriculumFields.mapEntries
    [("教育行政部门应当将法治教育融入学校教育的各个阶段", [.allStages]),
     ("明确各级各类学校法治教育目标、内容以及评价要求", [.goals, .content, .evaluationRequirements]),
     ("推广法治实践教学和案例教学", [.practicalTeaching, .caseTeaching]),
     ("将法治教育内容融入相关教材", [.materials]),
     ("将法治素养纳入学生综合素质评价范围", [.literacyAssessment])]

@[norm_projection] def schoolCurriculumProjection : EnumerationProjection schoolCurriculumFields :=
  schoolCurriculumTerms.statement .duty "教育行政部门"
    (decode := schoolCurriculumTerms.decodeParts "，" ["教育行政部门应当", "", "", "", ""])
    (variants := [(fun t => t.replace "和案例教学" "", none)])

@[legal_model] def teacherTeamFields : LegalModel (List EducationDeptField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 40 "2"
      "教育行政部门应当加强法治教育师资培养和培训，建立稳定的专职或者兼职法治教育师资队伍。")
    "加强师资培养和培训，建立稳定的专职或者兼职师资队伍。"
    "队伍形式为析取，培养和培训均需核对。"
    [.teacherPreparation, .teacherTraining, .stableFullTime, .stablePartTime]

@[legal_model] def teacherTeamTerms : EnumerationMapping teacherTeamFields :=
  teacherTeamFields.mapEntries
    [("教育行政部门应当加强法治教育师资培养和培训", [.teacherPreparation, .teacherTraining]),
     ("建立稳定的专职或者兼职法治教育师资队伍", [.stableFullTime, .stablePartTime])]

@[norm_projection] def teacherTeamProjection : EnumerationProjection teacherTeamFields :=
  teacherTeamTerms.statement .duty "教育行政部门"
    (decode := teacherTeamTerms.decodeParts "，" ["教育行政部门应当", ""])
    (variants := [(fun t => t.replace "或者" "和", none)])

@[legal_model] def schoolActivityGuidanceFields : LegalModel (List EducationDeptField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 40 "3"
      "教育行政部门应当加强对学校各类法治宣传教育活动的协调指导。")
    "教育行政部门加强对学校各类法治宣传教育活动的协调指导。"
    "第 3 款与课程、师资两款分别核对。"
    [.activityCoordination, .activityGuidance]

@[legal_model] def schoolActivityGuidanceTerms : EnumerationMapping schoolActivityGuidanceFields :=
  schoolActivityGuidanceFields.mapEntries
    [("教育行政部门应当加强对学校各类法治宣传教育活动的协调指导", [.activityCoordination, .activityGuidance])]

@[norm_projection] def schoolActivityGuidanceProjection : EnumerationProjection schoolActivityGuidanceFields :=
  schoolActivityGuidanceTerms.statement .duty "教育行政部门"
    (decode := schoolActivityGuidanceTerms.decodeWrapped "教育行政部门应当")

/-- 第 41 条核验维度。 -/
@[legal_model, legal_non_action] inductive SchoolField where
  | courses
  | practiceVenues
  | vicePrincipal
  | professionalPreparation | specialTraining | competence
  | counselorPermission
  | educationIntegration | dailyManagement
  | thematicEducation
  | campusCulture
  deriving DecidableEq, Repr

@[legal_model] def schoolPracticeFields : LegalModel (List SchoolField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 41 "1"
      "各级各类学校应当开设法治教育课程，利用青少年法治教育实践基地等场所开展法治实践教育。")
    "各级各类学校开设课程并利用实践基地等场所开展实践教育。"
    "实践基地是例示，场所范围开放。"
    [.courses, .practiceVenues]

@[legal_model] def schoolPracticeTerms : EnumerationMapping schoolPracticeFields :=
  schoolPracticeFields.mapAtoms
    [("各级各类学校应当开设法治教育课程", .courses),
     ("利用青少年法治教育实践基地等场所开展法治实践教育", .practiceVenues)]

@[norm_projection] def schoolPracticeProjection : EnumerationProjection schoolPracticeFields :=
  schoolPracticeTerms.statement .duty "各级各类学校"
    (decode := schoolPracticeTerms.decodeParts "，" ["各级各类学校应当", ""])

@[legal_model] def schoolStaffFields : LegalModel (List SchoolField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 41 "1"
      "中小学校应当按照要求聘任法治副校长，配备受过专业培养或者经过专门培训、能够胜任法治教育任务的教师，可以聘任校外法治辅导员。")
    "中小学校按要求聘任法治副校长并配备合格教师。"
    "专业培养或专门培训满足其一，另须胜任。句末许可单独核验。"
    [.vicePrincipal, .professionalPreparation, .specialTraining, .competence]

@[legal_model] def schoolStaffTerms : EnumerationMapping schoolStaffFields :=
  schoolStaffFields.mapEntries
    [("中小学校应当按照要求聘任法治副校长", [.vicePrincipal]),
     ("配备受过专业培养或者经过专门培训、能够胜任法治教育任务的教师", [.professionalPreparation, .specialTraining, .competence])]

@[norm_projection] def schoolStaffProjection : EnumerationProjection schoolStaffFields :=
  schoolStaffTerms.statement .duty "中小学校"
    (decode := schoolStaffTerms.decodeParts "，" ["中小学校应当", ""])
    (variants := [(fun t => t.replace "或者" "且", none)])
    (wrongActors := ["各级各类学校"])

@[legal_model] def schoolCounselorFields : LegalModel (List SchoolField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 41 "1"
      "可以聘任校外法治辅导员。")
    "中小学校可以聘任校外法治辅导员。"
    "承接同句中小学校主体，不作为强制条件。"
    [.counselorPermission]

@[legal_model] def schoolCounselorTerms : EnumerationMapping schoolCounselorFields :=
  schoolCounselorFields.mapAtoms
    [("可以聘任校外法治辅导员", .counselorPermission)]

@[norm_projection] def schoolCounselorProjection : EnumerationProjection schoolCounselorFields :=
  schoolCounselorTerms.statement .permission "中小学校"
    (variants := [(fun t => t.replace "可以" "应当", none)])
    (wrongActors := ["各级各类学校"])

@[legal_model] def schoolCultureFields : LegalModel (List SchoolField) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 41 "2"
      "各级各类学校应当将法治宣传教育融入学校教育与日常管理，开展多种形式的法治主题教育，加强校园法治文化建设。")
    "各级各类学校将法治宣传教育融入教育和管理，开展主题教育并加强校园法治文化建设。"
    "本款适用于中小学校和其他学校。"
    [.educationIntegration, .dailyManagement, .thematicEducation, .campusCulture]

@[legal_model] def schoolCultureTerms : EnumerationMapping schoolCultureFields :=
  schoolCultureFields.mapEntries
    [("各级各类学校应当将法治宣传教育融入学校教育与日常管理", [.educationIntegration, .dailyManagement]),
     ("开展多种形式的法治主题教育", [.thematicEducation]),
     ("加强校园法治文化建设", [.campusCulture])]

@[norm_projection] def schoolCultureProjection : EnumerationProjection schoolCultureFields :=
  schoolCultureTerms.statement .duty "各级各类学校"
    (decode := schoolCultureTerms.decodeParts "，" ["各级各类学校应当", "", ""])

/-- 第 42 条核验维度。 -/
@[legal_model, legal_non_action] inductive SchoolSupportField where
  | teachingPlan
  | practiceResources
  | departmentCourses | schoolCourses
  deriving DecidableEq, Repr

@[legal_model] def schoolAssistanceFields : LegalModel (List SchoolSupportField) :=
  ⟨art42Binding.reading,
    [.teachingPlan, .practiceResources, .departmentCourses, .schoolCourses]⟩

@[legal_model] def schoolAssistanceTerms : EnumerationMapping schoolAssistanceFields :=
  schoolAssistanceFields.mapEntries
    [("审判机关、检察机关以及公安、司法行政等部门，律师协会等社会组织，应当支持学校按照教育教学计划开展法治教育", [.teachingPlan]),
     ("提供法治实践教育资源", [.practiceResources]),
     ("支持教育行政部门、学校开发法治教育课程", [.departmentCourses, .schoolCourses])]

@[norm_projection] def schoolAssistanceProjection : EnumerationProjection schoolAssistanceFields :=
  schoolAssistanceTerms.statement .duty "审判机关、检察机关以及公安、司法行政等部门，律师协会等社会组织"
    (decode := schoolAssistanceTerms.decodeParts "，" ["审判机关、检察机关以及公安、司法行政等部门，律师协会等社会组织，应当", "", ""])
    (variants := [(fun t => t.replace "教育行政部门、" "", none)])

/-- 第 43 条核验维度。 -/
@[legal_model, legal_non_action] inductive GuardianField where
  | awareness | ability
  | ageSpecificFit
  | selfProtection
  | lawfulHabits
  deriving DecidableEq, Repr

@[legal_model] def guardianEducationFields : LegalModel (List GuardianField) :=
  ⟨art43Binding.reading,
    [.awareness, .ability, .ageSpecificFit, .selfProtection, .lawfulHabits]⟩

@[legal_model] def guardianEducationTerms : EnumerationMapping guardianEducationFields :=
  guardianEducationFields.mapEntries
    [("未成年人的父母或者其他监护人应当提高对未成年人进行法治教育的意识和能力", [.awareness, .ability]),
     ("针对不同年龄段未成年人的身心发展特点", [.ageSpecificFit]),
     ("教育未成年人增强自我保护意识", [.selfProtection]),
     ("养成守法行为习惯", [.lawfulHabits])]

@[norm_projection] def guardianEducationProjection : EnumerationProjection guardianEducationFields :=
  guardianEducationTerms.statement .duty "未成年人的父母或者其他监护人"
    (decode := guardianEducationTerms.decodeParts "，" ["未成年人的父母或者其他监护人应当", "", "", ""])
    (variants := [(fun t => t.replace "和能力" "", none)])

/-- 第 44 条核验维度。 -/
@[legal_model, legal_non_action] inductive MinorNetworkField where
  | lawfulPublicity
  | onlineProtection
  | civilHabits
  | healthyEnvironment
  deriving DecidableEq, Repr

@[legal_model] def minorNetworkProtectionFields : LegalModel (List MinorNetworkField) :=
  ⟨art44Binding.reading,
    [.lawfulPublicity, .onlineProtection, .civilHabits, .healthyEnvironment]⟩

@[legal_model] def minorNetworkProtectionTerms : EnumerationMapping minorNetworkProtectionFields :=
  minorNetworkProtectionFields.mapAtoms
    [("网络服务提供者应当依法开展未成年人网络法治宣传教育", .lawfulPublicity),
     ("履行未成年人网络保护义务", .onlineProtection),
     ("引导未成年人养成文明网络行为习惯", .civilHabits),
     ("营造有利于未成年人身心健康的网络环境", .healthyEnvironment)]

@[norm_projection] def minorNetworkProtectionProjection : EnumerationProjection minorNetworkProtectionFields :=
  minorNetworkProtectionTerms.statement .duty "网络服务提供者"
    (decode := minorNetworkProtectionTerms.decodeParts "，" ["网络服务提供者应当", "", "", ""])
    (variants := [(fun t => t.replace "，营造有利于未成年人身心健康的网络环境" "", none)])

/-! ## 七、从分项事实核对第 39、40、43、44 条

调用者提供各项事实状态，未查明的分项应填 `.undetermined`。
培养、引导等字段指责任主体开展的教育工作，不要求青少年已经实现全部教育目标。
旧接口仍接受汇总事实，以下入口将分项对应到旧接口，并按投影词表复核。 -/

@[legal_auxiliary "展开汇总事实时调整强三值合取的括号"]
private theorem publicity_and_assoc (a b c : FactStatus) :
    (a.and b).and c = a.and (b.and c) := by
  cases a <;> cases b <;> cases c <;> rfl

@[legal_model] def evalArt39Details (f : YouthSynergyField → FactStatus) : FactStatus :=
  evalArt39YouthSynergy (f .coordination) ((f .physicalMentalFit).and (f .growthNeeds))
    (FactStatus.all [f .youthPublicity, f .familyKnowledge, f .schoolKnowledge, f .socialKnowledge,
      f .lawAwareness, f .rules, f .integrity, f .prevention, f .legalObservance,
      f .selfRegulation, f .ownRights, f .othersRights])

@[legal_model] def art39DetailsBinding : LegalModel ((YouthSynergyField → FactStatus) → FactStatus) :=
  art39Binding.withExpected evalArt39Details
    "按四方协同、身心特点与成长需求、宣传教育和具体教育内容核对各项事实。"

theorem art39_details_status (f : YouthSynergyField → FactStatus) :
    evalArt39Details f = FactStatus.all (youthEducationFields.expected.map f) := by
  simp [evalArt39Details, evalArt39YouthSynergy, youthEducationFields, FactStatus.all,
    FactStatus.and_established, publicity_and_assoc]

@[legal_model] def evalArt40Details (f : EducationDeptField → FactStatus) : Art40EducationDeptDuty :=
  evalArt40EducationDept
    (FactStatus.all [f .allStages, f .goals, f .content, f .evaluationRequirements,
      f .practicalTeaching, f .caseTeaching, f .materials, f .literacyAssessment])
    ((f .teacherPreparation).and (f .teacherTraining)) (f .stableFullTime) (f .stablePartTime)
    ((f .activityCoordination).and (f .activityGuidance))

@[legal_model] def art40DetailsBinding :
    LegalModel ((EducationDeptField → FactStatus) → Art40EducationDeptDuty) :=
  art40Binding.withExpected evalArt40Details
    "推广实践教学和案例教学均列入第一款。第二款核对培养、培训以及稳定专职或兼职师资队伍，第三款核对协调指导。"

theorem art40_details_status (f : EducationDeptField → FactStatus) :
    let curriculum := FactStatus.all (schoolCurriculumFields.expected.map f)
    let team := FactStatus.all [f .teacherPreparation, f .teacherTraining,
      (f .stableFullTime).or (f .stablePartTime)]
    let activities := FactStatus.all (schoolActivityGuidanceFields.expected.map f)
    evalArt40Details f =
      ⟨curriculum, team, activities, FactStatus.all [curriculum, team, activities]⟩ := by
  simp [evalArt40Details, evalArt40EducationDept, schoolCurriculumFields, schoolActivityGuidanceFields,
    LegalModel.literal, FactStatus.all, FactStatus.and_established, publicity_and_assoc]

@[legal_model] def evalArt43Details (guardian : FactStatus) (f : GuardianField → FactStatus) : FactStatus :=
  (evalArt43GuardianDuty guardian (f .ageSpecificFit)
    ((f .selfProtection).and (f .lawfulHabits))).and ((f .awareness).and (f .ability))

@[legal_model] def art43DetailsBinding :
    LegalModel (FactStatus → (GuardianField → FactStatus) → FactStatus) :=
  art43Binding.withExpected evalArt43Details
    "父母或者其他监护人提高教育意识和能力，结合年龄段身心发展特点开展自我保护和守法习惯教育。"

theorem art43_details_status (g : FactStatus) (f : GuardianField → FactStatus) :
    evalArt43Details g f = g.and (FactStatus.all (guardianEducationFields.expected.map f)) := by
  have swap (a b c : FactStatus) : a.and (b.and c) = b.and (a.and c) := by
    cases a <;> cases b <;> cases c <;> rfl
  have comm (a b : FactStatus) : a.and b = b.and a := by cases a <;> cases b <;> rfl
  simp [evalArt43Details, evalArt43GuardianDuty, guardianEducationFields, FactStatus.all,
    swap, comm]

@[legal_model] def evalArt44Details (provider : FactStatus) (f : MinorNetworkField → FactStatus) :
    FactStatus :=
  (evalArt44MinorCyberProtection provider (f .lawfulPublicity) (f .onlineProtection)).and
    ((f .civilHabits).and (f .healthyEnvironment))

@[legal_model] def art44DetailsBinding :
    LegalModel (FactStatus → (MinorNetworkField → FactStatus) → FactStatus) :=
  art44Binding.withExpected evalArt44Details
    "网络服务提供者分别核对依法宣传、网络保护、文明习惯引导和有利于未成年人身心健康的网络环境。"

theorem art44_details_status (p : FactStatus) (f : MinorNetworkField → FactStatus) :
    evalArt44Details p f = p.and (FactStatus.all (minorNetworkProtectionFields.expected.map f)) := by
  simp [evalArt44Details, evalArt44MinorCyberProtection, minorNetworkProtectionFields,
    FactStatus.all, FactStatus.and_established, publicity_and_assoc]

end CnLaw.Semantics.Constitutional.LegalPublicity
