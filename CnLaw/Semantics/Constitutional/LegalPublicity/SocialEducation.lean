import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Constitutional.LegalPublicity.SupervisionAndLiability
import CnLaw.Semantics.Constitutional.LegalPublicity.GeneralPrinciples

/-!
# 形式化范围：《中华人民共和国法治宣传教育法》（2025 年 11 月 1 日施行）第二章社会法治宣传教育（第 13—32 条）

本模块形式化《中华人民共和国法治宣传教育法》（全国目录 `cn_02_054`）第二章“社会法治宣传教育”全部 **20 条**（第 13—32 条）。

## 阅读导航
1. **宪法、基本法、国家安全与全民普法（第 13—16 条）**：
   - 第 13 条：宪法宣传教育常态化长效化 + `CnLaw.TimePeriod.Ymd` 精确公历判定“每年 12 月 4 日为国家宪法日”（非法日期 fail-closed 返回 `none`）。
   - 第 14 条：宪法与港澳两特区基本法双重宣传教育。
   - 第 15—16 条：国家安全法治宣传教育与重大节日纪念日群众性普法。
2. **立法、行政、监察司法全过程普法（第 17—19 条）**：立法机关全过程公开征求意见/听证/基层立法联系点（第 17 条）、行政机关日常管理执法与典型案例释法说理（第 18 条）、监察/审判/检察机关办案过程公开审理与文书释法说理（第 19 条）。
3. **分领域专门部门与特殊群体无障碍普法（第 20—24 条）**：民族事务（第 20 条）、宗教事务（第 21 条）、网信电信公安网络普法（第 22 条）、应急卫健公安四类突发事件应对普法（第 23 条）、以及第 24 条**精准范围对照**——第 1 款面向老年人、残疾人、进城务工人员等群体，第 2 款“条件具备的同步采取语音、大字、盲文、手语等无障碍信息交流方式”针对老年人与残疾人（仅凭进城务工人员身份不单独触发，但同时具有老年人或残疾人身份的仍依法触发）且以条件具备为必要前提。
4. **各级政府基层与新经济普法、群团/行业/企业/法律服务分工（第 25—30 条）**：各级人民政府（含乡镇 `belowCounty`，与第 7、45、55 条县级以上门槛形成对照）基层村居委会与新经济新领域普法（第 25—26 条）；六类群团组织“应当”职责（第 27 条）及行业协会商会（第 28 条）、一般企业（第 29 条）与法律服务机构/工作者（第 30 条）分条建模（不从第 28—30 条未写“应当”直接推定纯属倡议）。
5. **特定市场与社会主体强制普法义务（第 31 条，特别法优先于第 8 条第 2 款）与涉外境外普法（第 32 条）**：
   - 第 31 条三款分别对公共场所经营管理者（六项明列主题 + 开放“等”）、网络服务提供者（对从业人员与网络用户）、金融机构（对工作人员与客户）设定明确“应当依法”强制义务；全称证明其相对第 8 条第 2 款一般企业鼓励档构成特别法强制义务升格。
   - 第 32 条：境外投资合作企业、对外援助企业、出境人员等涉外普法与法律服务（引导遵守我国和当地法律）。

## 共用计算口径与模型边界
- 复用 `SupervisionAndLiability.lean` 中全仓唯一的 `publicityFamily` 与 `AdminLevel`，不重复声明版别家族。
- 全部事实判定使用强三值 `FactStatus`，日期判定使用 `CnLaw.TimePeriod.Ymd`，引文逐字核对 `lexifina/china-law@8cfb75cf`。
-/

namespace CnLaw.Semantics.Constitutional.LegalPublicity

open CnLaw CnLaw.Edition CnLaw.LegalModel CnLaw.Organization CnLaw.TimePeriod
open CnLaw.Semantics.Shared.ActionVocabulary

/-! ## 一、宪法、国家宪法日、基本法、国家安全与全民普法（第 13—16 条） -/

/-- 第 13 条第 2 款：使用 `CnLaw.TimePeriod.Ymd` 精确判定给定公历日期是否为每年 12 月 4 日国家宪法日；
非法公历日期（如 `2025-02-30`、`2025-13-04`）fail-closed 返回 `none`。 -/
@[legal_model] def isNationalConstitutionDay (d : Ymd) : Option Bool :=
  if d.valid then
    some (decide (d.month = 12 ∧ d.day = 4))
  else
    none

@[legal_model] def art13ConstitutionDayBinding : LegalModel (Ymd → Option Bool) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 13 "2"
      "每年12月4日为国家宪法日，国家通过多种形式开展宪法宣传教育活动。")
    "每年公历 12 月 4 日为国家宪法日；非法公历日期 fail-closed 返回 none。"
    "与第 13 条第 1 款常态化、长效化宪法宣传教育衔接。"
    isNationalConstitutionDay
    (supporting := [
      ⟨publicityFamily.source .enacted2025 13 "1"
        "国家加强宪法宣传教育，推动宪法宣传教育常态化、长效化，增强全社会的宪法意识，弘扬宪法精神，加强宪法实施。",
       .relatedProvision, "第 13 条第 1 款常态化、长效化宪法宣传教育要求。"⟩])

/-- 第 13 条第 2 款全称公历边界定理（含非法日期及邻日 `12-03` / `12-05` 见证）。 -/
theorem art13_constitution_day_iff (d : Ymd) :
    (isNationalConstitutionDay d = none ↔ d.valid = false) ∧
    (isNationalConstitutionDay d = some true ↔ d.valid = true ∧ d.month = 12 ∧ d.day = 4) ∧
    (isNationalConstitutionDay d = some false ↔ d.valid = true ∧ ¬ (d.month = 12 ∧ d.day = 4)) ∧
    isNationalConstitutionDay ⟨2025, 12, 4⟩ = some true ∧
    isNationalConstitutionDay ⟨2025, 12, 3⟩ = some false ∧
    isNationalConstitutionDay ⟨2025, 12, 5⟩ = some false ∧
    isNationalConstitutionDay ⟨2025, 2, 30⟩ = none := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide⟩
  · cases hv : d.valid <;> simp [isNationalConstitutionDay, hv]
  · cases hv : d.valid <;> simp [isNationalConstitutionDay, hv]
  · cases hv : d.valid <;> simp [isNationalConstitutionDay, hv]

/-- 第 13 条两款综合核验输出：并列输出国家宪法日精确公历判定（`Option Bool`）、第 1 款常态化长效化宣传履职、第 2 款多种形式活动履职及综合行为履职。 -/
@[legal_model] structure Art13ConstitutionPublicityCheck where
  isConstitutionDay : Option Bool
  normalizedLongTermPublicityMet : FactStatus
  diverseFormActivitiesMet : FactStatus
  allConductDutiesMet : FactStatus
  deriving DecidableEq, Repr

/-- 第 13 条两款综合判定：除公历 12 月 4 日日期判定外，独立核验第 1 款“推动宪法宣传教育常态化、长效化”与第 2 款“通过多种形式开展宪法宣传教育活动”。 -/
@[legal_model] def evalArt13ConstitutionPublicity
    (d : Ymd) (normalizedAndLongTerm diverseFormActivities : FactStatus) :
    Art13ConstitutionPublicityCheck :=
  { isConstitutionDay := isNationalConstitutionDay d
    normalizedLongTermPublicityMet := normalizedAndLongTerm
    diverseFormActivitiesMet := diverseFormActivities
    allConductDutiesMet := FactStatus.and normalizedAndLongTerm diverseFormActivities }

@[legal_model] def art13ConstitutionPublicityBinding :
    LegalModel (Ymd → FactStatus → FactStatus → Art13ConstitutionPublicityCheck) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 13 "1"
      "国家加强宪法宣传教育，推动宪法宣传教育常态化、长效化，增强全社会的宪法意识，弘扬宪法精神，加强宪法实施。")
    "第 13 条两款综合核验：既精确判定 12 月 4 日国家宪法日，又独立核验常态化长效化宣传与多种形式宪法宣传活动履职。"
    "避免仅以日期为真推出宣传活动义务已履行；同一 12 月 4 日下已开展与未开展活动输出截然相反的行为判定。"
    evalArt13ConstitutionPublicity
    (supporting := [
      ⟨publicityFamily.source .enacted2025 13 "2"
        "每年12月4日为国家宪法日，国家通过多种形式开展宪法宣传教育活动。",
       .relatedProvision, "第 13 条第 2 款国家宪法日及多种形式宣传教育活动义务。"⟩])
    (externalFacts := ["公历日期、是否推动宪法宣传教育常态化长效化、是否通过多种形式开展宪法宣传教育活动。"])

/-- 第 13 条两款行为与日期综合全称定理（显性对比同为 `2025-12-04` 时开展活动与未开展活动的不同行为判定）。 -/
theorem art13_constitution_publicity_conduct_iff (d : Ymd) (norm act : FactStatus) :
    ((evalArt13ConstitutionPublicity d norm act).isConstitutionDay = isNationalConstitutionDay d) ∧
    ((evalArt13ConstitutionPublicity d norm act).normalizedLongTermPublicityMet = norm) ∧
    ((evalArt13ConstitutionPublicity d norm act).diverseFormActivitiesMet = act) ∧
    ((evalArt13ConstitutionPublicity d norm act).allConductDutiesMet = .established ↔
        norm = .established ∧ act = .established) ∧
    ((evalArt13ConstitutionPublicity d norm act).allConductDutiesMet = .negated ↔
        norm = .negated ∨ act = .negated) ∧
    (evalArt13ConstitutionPublicity ⟨2025, 12, 4⟩ .established .established =
      ⟨some true, .established, .established, .established⟩) ∧
    (evalArt13ConstitutionPublicity ⟨2025, 12, 4⟩ .established .negated =
      ⟨some true, .established, .negated, .negated⟩) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_, by decide, by decide⟩
  · dsimp only [evalArt13ConstitutionPublicity]; cases norm <;> cases act <;> decide
  · dsimp only [evalArt13ConstitutionPublicity]; cases norm <;> cases act <;> decide

/-- 第 14 条明列的特别行政区同胞范围。 -/
@[legal_model, legal_non_action] inductive SarCompatriotGroup where
  | hongKongSar
  | macaoSar
  deriving DecidableEq, Repr

@[legal_model] def art14SarGroups : LegalModel (List SarCompatriotGroup) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 14 "1"
      "国家加强宪法和特别行政区基本法宣传教育，增强香港特别行政区同胞、澳门特别行政区同胞维护宪法和基本法确定的特别行政区宪制秩序的意识。")
    "第 14 条覆盖香港特别行政区同胞与澳门特别行政区同胞，同步加强宪法与特别行政区基本法宣传教育。"
    "两项法源（宪法与基本法）共同确定特别行政区宪制秩序，缺一不完整。"
    [.hongKongSar, .macaoSar]

@[legal_model] def art14SarGroupsMapping : EnumerationMapping art14SarGroups :=
  art14SarGroups.mapAtoms
    [("香港特别行政区同胞", .hongKongSar),
     ("澳门特别行政区同胞", .macaoSar)]

/-- 第 14 条：宪法与基本法双源宣传教育完整性核验。 -/
@[legal_model] def evalArt14SarConstitutionalOrder
    (group : Option SarCompatriotGroup) (coversConstitution coversBasicLaw : FactStatus) : FactStatus :=
  let gOk : FactStatus := match group with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [gOk, coversConstitution, coversBasicLaw]

@[legal_model] def art14Binding :
    LegalModel (Option SarCompatriotGroup → FactStatus → FactStatus → FactStatus) :=
  art14SarGroups.withExpected evalArt14SarConstitutionalOrder
    "面向港澳特区同胞须同步涵盖宪法与特别行政区基本法宣传教育。"

/-- 第 14 条全称定理。 -/
theorem art14_sar_education_iff (g : Option SarCompatriotGroup) (c b : FactStatus) :
    (evalArt14SarConstitutionalOrder g c b = .established ↔
        g.isSome ∧ c = .established ∧ b = .established) ∧
    (evalArt14SarConstitutionalOrder g c b = .negated ↔
        c = .negated ∨ b = .negated) := by
  cases g with
  | none => cases c <;> cases b <;> decide
  | some s => cases s <;> cases c <;> cases b <;> decide

/-- 第 15 条：国家安全法治宣传教育核验。 -/
@[legal_model] def evalArt15NationalSecurity
    (multiFormConducted enhancesAllCitizensAwareness : FactStatus) : FactStatus :=
  FactStatus.and multiFormConducted enhancesAllCitizensAwareness

@[legal_model] def art15Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 15 "1"
      "国家通过多种形式开展国家安全法治宣传教育，增强全民国家安全意识。")
    "第 15 条要求通过多种形式开展国家安全法治宣传教育以增强全民国家安全意识。"
    "与国家安全法全民国家安全教育日等规定衔接。"
    evalArt15NationalSecurity

/-- 第 15 条全称定理。 -/
theorem art15_national_security_iff (m a : FactStatus) :
    (evalArt15NationalSecurity m a = .established ↔ m = .established ∧ a = .established) ∧
    (evalArt15NationalSecurity m a = .negated ↔ m = .negated ∨ a = .negated) := by
  cases m <;> cases a <;> decide

/-- 第 16 条明列的两项基本法治观念。 -/
@[legal_model, legal_non_action] inductive BasicLegalConcept where
  | supremacyOfConstitutionAndLaw
  | equalityBeforeLaw
  deriving DecidableEq, Repr

@[legal_model] def art16BasicConcepts : LegalModel (List BasicLegalConcept) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 16 "1"
      "国家利用重大节日、纪念日等，结合法律法规的公布施行，组织开展群众性法治宣传教育活动，持续深入开展全民普法，推动法治宣传教育融入法治实践、基层治理和日常生活，在全社会树立宪法法律至上、法律面前人人平等等基本法治观念。")
    "第 16 条要求依托重大节日纪念日并结合法律法规公布施行开展群众性普法，树立宪法法律至上、法律面前人人平等基本观念。"
    "原文以“等”字保留其他节日节点与基本法治观念开放性。"
    [.supremacyOfConstitutionAndLaw, .equalityBeforeLaw]

@[legal_model] def art16BasicConceptsMapping : EnumerationMapping art16BasicConcepts :=
  art16BasicConcepts.mapAtoms
    [("宪法法律至上", .supremacyOfConstitutionAndLaw),
     ("法律面前人人平等", .equalityBeforeLaw)]

/-- 第 16 条群众性全民普法核验。 -/
@[legal_model] def evalArt16MassPublicity
    (usesKeyDatesAndLawEnactment integratesIntoDailyGovernance promotesBasicConcepts : FactStatus) :
    FactStatus :=
  FactStatus.all [usesKeyDatesAndLawEnactment, integratesIntoDailyGovernance, promotesBasicConcepts]

@[legal_model] def art16Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art16BasicConcepts.withExpected evalArt16MassPublicity
    "结合重大节日纪念日与法律法规公布施行、融入法治实践基层治理日常生活并树立基本法治观念三项均成立时，符合第 16 条要求。"

/-- 第 16 条全称定理。 -/
theorem art16_mass_publicity_iff (a b c : FactStatus) :
    (evalArt16MassPublicity a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt16MassPublicity a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## 二、立法、行政与监察司法全过程普法（第 17—19 条） -/

/-- 第 17 条明列的立法全过程扩大社会参与主要形式。 -/
@[legal_model, legal_non_action] inductive LegislativeParticipationForm where
  | publicConsultation
  | symposium
  | expertDemonstration
  | hearing
  | grassrootsLegislativeContactPoint
  deriving DecidableEq, Repr

@[legal_model] def art17ParticipationForms : LegalModel (List LegislativeParticipationForm) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 17 "1"
      "法律法规制定机关应当加强立法全过程宣传解读，积极采取多种形式发布信息、介绍情况、回应关切；通过公开征求意见，召开座谈会、论证会、听证会，设立基层立法联系点等形式，扩大社会参与，将立法与法治宣传教育有机结合。")
    "第 17 条明确法律法规制定机关全过程宣传解读义务，明列五类扩大社会参与形式（保留“等形式”开放性）。"
    "仅规范立法与普法结合义务，不替代立法法本身的表决与审议程序要件。"
    [.publicConsultation, .symposium, .expertDemonstration, .hearing, .grassrootsLegislativeContactPoint]

@[legal_model] def art17ParticipationFormsMapping : EnumerationMapping art17ParticipationForms :=
  art17ParticipationForms.mapAtoms
    [("公开征求意见", .publicConsultation),
     ("座谈会", .symposium),
     ("论证会", .expertDemonstration),
     ("听证会", .hearing),
     ("设立基层立法联系点", .grassrootsLegislativeContactPoint)]

/-- 第 17 条立法全过程普法核验。 -/
@[legal_model] def evalArt17LegislativePublicity
    (isLawmakingBody fullProcessInterpretation expandsParticipation : FactStatus) : FactStatus :=
  FactStatus.all [isLawmakingBody, fullProcessInterpretation, expandsParticipation]

@[legal_model] def art17Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art17ParticipationForms.withExpected evalArt17LegislativePublicity
    "法律法规制定机关加强立法全过程宣传解读并扩大社会参与时，满足第 17 条义务。"

/-- 第 17 条全称定理。 -/
theorem art17_legislative_publicity_iff (a b c : FactStatus) :
    (evalArt17LegislativePublicity a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt17LegislativePublicity a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 第 18 条明列的行政机关开展法治宣传教育五种方式。 -/
@[legal_model, legal_non_action] inductive AdminPublicityMethod where
  | legalReasoningExplanation
  | guidanceAndResponse
  | demonstrationGuidance
  | organizingHearings
  | publishingTypicalCases
  deriving DecidableEq, Repr

@[legal_model] def art18AdminMethods : LegalModel (List AdminPublicityMethod) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 18 "1"
      "行政机关应当将法治宣传教育融入日常管理、服务、执法和争议解决过程，综合运用释法说理、疏导回应、指导示范、组织听证、发布解读典型案例等方式，开展法治宣传教育。")
    "第 18 条要求行政机关将普法融入管理、服务、执法与争议解决全过程，综合运用五类明列方式（保留“等方式”开放性）。"
    "适用于各级行政机关日常履职与争议解决。"
    [.legalReasoningExplanation, .guidanceAndResponse, .demonstrationGuidance,
     .organizingHearings, .publishingTypicalCases]

@[legal_model] def art18AdminMethodsMapping : EnumerationMapping art18AdminMethods :=
  art18AdminMethods.mapAtoms
    [("释法说理", .legalReasoningExplanation),
     ("疏导回应", .guidanceAndResponse),
     ("指导示范", .demonstrationGuidance),
     ("组织听证", .organizingHearings),
     ("发布解读典型案例", .publishingTypicalCases)]

/-- 第 18 条行政机关融入式普法核验。 -/
@[legal_model] def evalArt18AdminPublicity
    (isAdminOrgan integratesIntoWorkflow usesStatutoryMethods : FactStatus) : FactStatus :=
  FactStatus.all [isAdminOrgan, integratesIntoWorkflow, usesStatutoryMethods]

@[legal_model] def art18Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art18AdminMethods.withExpected evalArt18AdminPublicity
    "行政机关将普法融入日常管理服务执法争议解决并综合运用法定方式时，符合第 18 条要求。"

/-- 第 18 条全称定理。 -/
theorem art18_admin_publicity_iff (a b c : FactStatus) :
    (evalArt18AdminPublicity a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt18AdminPublicity a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 第 19 条明列的办案机关类型。 -/
@[legal_model, legal_non_action] inductive CaseHandlingOrgan where
  | supervisoryOrgan
  | judicialOrgan
  | procuratorialOrgan
  deriving DecidableEq, Repr

@[legal_model] def art19CaseHandlingOrgans : LegalModel (List CaseHandlingOrgan) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 19 "1"
      "监察机关、审判机关、检察机关等应当将法治宣传教育融入案件办理过程，结合各自的职责，运用依法公开审理案件、法律文书释法说理、发布解读典型案例等方式，开展法治宣传教育。")
    "第 19 条明列监察机关、审判机关、检察机关等将普法融入案件办理过程，结合各自职责运用公开审理、文书释法说理与发布解读典型案例等方式。"
    "注意“依法公开审理案件”依法受各诉讼法不公开审理例外约束。"
    [.supervisoryOrgan, .judicialOrgan, .procuratorialOrgan]

@[legal_model] def art19CaseHandlingOrgansMapping : EnumerationMapping art19CaseHandlingOrgans :=
  art19CaseHandlingOrgans.mapAtoms
    [("监察机关", .supervisoryOrgan),
     ("审判机关", .judicialOrgan),
     ("检察机关", .procuratorialOrgan)]

@[legal_model, legal_organization_use] def art19CaseHandlingOrgansRefs :
    OrganizationReferences art19CaseHandlingOrgansMapping :=
  ⟨fun
    | .supervisoryOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.supervisionType)
    | .judicialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)
    | .procuratorialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleProcuratorateType)⟩

/-- 第 19 条办案融入普法核验。 -/
@[legal_model] def evalArt19CaseHandlingPublicity
    (organ : Option CaseHandlingOrgan) (integratesIntoCaseHandling alignsWithDuty : FactStatus) :
    FactStatus :=
  let oOk : FactStatus := match organ with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [oOk, integratesIntoCaseHandling, alignsWithDuty]

@[legal_model] def art19Binding :
    LegalModel (Option CaseHandlingOrgan → FactStatus → FactStatus → FactStatus) :=
  art19CaseHandlingOrgans.withExpected evalArt19CaseHandlingPublicity
    "监察、审判、检察机关结合各自职责将普法融入案件办理过程时，符合第 19 条要求。"

/-- 第 19 条全称定理。 -/
theorem art19_case_handling_iff (o : Option CaseHandlingOrgan) (i d : FactStatus) :
    (evalArt19CaseHandlingPublicity o i d = .established ↔
        o.isSome ∧ i = .established ∧ d = .established) ∧
    (evalArt19CaseHandlingPublicity o i d = .negated ↔
        i = .negated ∨ d = .negated) := by
  cases o with
  | none => cases i <;> cases d <;> decide
  | some k => cases k <;> cases i <;> cases d <;> decide

/-! ## 三、专门部门与特殊群体无障碍普法（第 20—24 条） -/

/-- 第 20 条：民族事务部门法治宣传教育核验。 -/
@[legal_model] def evalArt20EthnicAffairs
    (isEthnicAffairsDept centeredOnChineseNationCommunity promotesUnity : FactStatus) : FactStatus :=
  FactStatus.all [isEthnicAffairsDept, centeredOnChineseNationCommunity, promotesUnity]

@[legal_model] def art20Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 20 "1"
      "民族事务部门应当以铸牢中华民族共同体意识为主线，开展法治宣传教育，促进民族团结进步，增强中华民族凝聚力，推进中华民族共同体建设。")
    "第 20 条规定民族事务部门以铸牢中华民族共同体意识为主线开展法治宣传教育。"
    "专门部门职责核验。"
    evalArt20EthnicAffairs

/-- 第 20 条全称定理。 -/
theorem art20_ethnic_affairs_iff (a b c : FactStatus) :
    (evalArt20EthnicAffairs a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt20EthnicAffairs a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 第 21 条：宗教事务部门法治宣传教育核验。 -/
@[legal_model] def evalArt21ReligiousAffairs
    (isReligiousAffairsDept upholdsConstLawAuthority guidesLawfulActivities : FactStatus) :
    FactStatus :=
  FactStatus.all [isReligiousAffairsDept, upholdsConstLawAuthority, guidesLawfulActivities]

@[legal_model] def art21Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 21 "1"
      "宗教事务部门应当加强法治宣传教育，引导宗教界人士和信教群众自觉维护宪法法律权威，在法律法规规定范围内开展活动。")
    "第 21 条规定宗教事务部门引导宗教界人士和信教群众维护宪法法律权威并在法律法规规定范围内开展活动。"
    "专门部门职责核验。"
    evalArt21ReligiousAffairs

/-- 第 21 条全称定理。 -/
theorem art21_religious_affairs_iff (a b c : FactStatus) :
    (evalArt21ReligiousAffairs a b c = .established ↔
        a = .established ∧ b = .established ∧ c = .established) ∧
    (evalArt21ReligiousAffairs a b c = .negated ↔
        a = .negated ∨ b = .negated ∨ c = .negated) := by
  cases a <;> cases b <;> cases c <;> decide

/-- 第 22 条明列的网络普法主管部门。 -/
@[legal_model, legal_non_action] inductive CyberPublicityDept where
  | cyberspaceAdmin
  | telecomAdmin
  | publicSecurity
  deriving DecidableEq, Repr

@[legal_model] def art22CyberDepts : LegalModel (List CyberPublicityDept) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 22 "1"
      "网信、电信、公安等部门应当加强对网络服务提供者和网络用户的法治宣传教育，引导其自觉遵守法律法规、尊重社会公德，营造文明安全的网络环境。")
    "第 22 条明列网信、电信、公安等部门加强对网络服务提供者和网络用户的法治宣传教育。"
    "与第 31 条第 2 款及第 44 条网络服务提供者自身普法义务形成监管与履责双轨。"
    [.cyberspaceAdmin, .telecomAdmin, .publicSecurity]

@[legal_model] def art22CyberDeptsMapping : EnumerationMapping art22CyberDepts :=
  art22CyberDepts.mapAtoms
    [("网信", .cyberspaceAdmin),
     ("电信", .telecomAdmin),
     ("公安", .publicSecurity)]

/-- 第 22 条网络法治宣传教育核验。 -/
@[legal_model] def evalArt22CyberPublicity
    (dept : Option CyberPublicityDept) (coversProviders coversUsers : FactStatus) : FactStatus :=
  let dOk : FactStatus := match dept with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [dOk, coversProviders, coversUsers]

@[legal_model] def art22Binding :
    LegalModel (Option CyberPublicityDept → FactStatus → FactStatus → FactStatus) :=
  art22CyberDepts.withExpected evalArt22CyberPublicity
    "网信、电信、公安等部门同步加强对网络服务提供者与网络用户的法治宣传教育时，符合第 22 条要求。"

/-- 第 22 条全称定理。 -/
theorem art22_cyber_publicity_iff (d : Option CyberPublicityDept) (p u : FactStatus) :
    (evalArt22CyberPublicity d p u = .established ↔
        d.isSome ∧ p = .established ∧ u = .established) ∧
    (evalArt22CyberPublicity d p u = .negated ↔
        p = .negated ∨ u = .negated) := by
  cases d with
  | none => cases p <;> cases u <;> decide
  | some k => cases k <;> cases p <;> cases u <;> decide

/-- 第 23 条明列的四类突发事件应对普法主题。 -/
@[legal_model, legal_non_action] inductive EmergencyEventCategory where
  | naturalDisaster
  | accidentDisaster
  | publicHealthEvent
  | socialSecurityEvent
  deriving DecidableEq, Repr

@[legal_model] def art23EmergencyCategories : LegalModel (List EmergencyEventCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 23 "1"
      "应急管理、卫生健康、公安等部门应当组织开展自然灾害、事故灾难、公共卫生事件和社会安全事件应对的法治宣传教育，推动全社会提高突发事件预防和应对能力。")
    "第 23 条覆盖自然灾害、事故灾难、公共卫生事件与社会安全事件四类突发事件应对普法（与突发事件应对法四分类对齐）。"
    "由应急管理、卫生健康、公安等部门组织开展。"
    [.naturalDisaster, .accidentDisaster, .publicHealthEvent, .socialSecurityEvent]

@[legal_model] def art23EmergencyCategoriesMapping : EnumerationMapping art23EmergencyCategories :=
  art23EmergencyCategories.mapAtoms
    [("自然灾害", .naturalDisaster),
     ("事故灾难", .accidentDisaster),
     ("公共卫生事件", .publicHealthEvent),
     ("社会安全事件", .socialSecurityEvent)]

/-- 第 23 条突发事件应对普法核验。 -/
@[legal_model] def evalArt23EmergencyPublicity
    (cat : EmergencyEventCategory) (competentDeptOrganizes buildsPreventionCapability : FactStatus) :
    FactStatus :=
  let catOk : FactStatus := match cat with
    | .naturalDisaster | .accidentDisaster | .publicHealthEvent | .socialSecurityEvent => .established
  FactStatus.all [catOk, competentDeptOrganizes, buildsPreventionCapability]

@[legal_model] def art23Binding :
    LegalModel (EmergencyEventCategory → FactStatus → FactStatus → FactStatus) :=
  art23EmergencyCategories.withExpected evalArt23EmergencyPublicity
    "应急管理、卫生健康、公安等部门就四类突发事件组织开展应对普法并提升社会预防应对能力时，符合第 23 条要求。"

/-- 第 23 条全称定理。 -/
theorem art23_emergency_publicity_iff (cat : EmergencyEventCategory) (o b : FactStatus) :
    (evalArt23EmergencyPublicity cat o b = .established ↔
        o = .established ∧ b = .established) ∧
    (evalArt23EmergencyPublicity cat o b = .negated ↔
        o = .negated ∨ b = .negated) := by
  cases cat <;> cases o <;> cases b <;> decide

/-- 第 24 条明列的三类重点群体（第 1 款）及其中适用无障碍交流的两类群体（第 2 款）。 -/
@[legal_model, legal_non_action] inductive VulnerableGroup where
  | elderly
  | personsWithDisabilities
  | migrantWorkers
  deriving DecidableEq, Repr

@[legal_model] def art24p1TargetGroups : LegalModel (List VulnerableGroup) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 24 "1"
      "民政、人力资源社会保障等部门应当根据老年人、残疾人、进城务工人员等群体的需求和特点，开展有针对性的法治宣传教育，提高其依法维护自身合法权益的意识和能力。")
    "第 24 条第 1 款明列老年人、残疾人、进城务工人员三类重点群体（保留“等群体”开放性）。"
    "须结合各群体需求和特点开展有针对性普法。"
    [.elderly, .personsWithDisabilities, .migrantWorkers]

@[legal_model] def art24p1TargetGroupsMapping : EnumerationMapping art24p1TargetGroups :=
  art24p1TargetGroups.mapAtoms
    [("老年人", .elderly),
     ("残疾人", .personsWithDisabilities),
     ("进城务工人员", .migrantWorkers)]

/-- 第 24 条第 2 款明列的四种无障碍信息交流方式。 -/
@[legal_model, legal_non_action] inductive AccessibleFormat where
  | audioVoice
  | largePrint
  | braille
  | signLanguage
  deriving DecidableEq, Repr

@[legal_model] def art24p2AccessibleFormats : LegalModel (List AccessibleFormat) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 24 "2"
      "对老年人、残疾人开展法治宣传教育，条件具备的同步采取语音、大字、盲文、手语等无障碍信息交流方式。")
    "第 24 条第 2 款对老年人、残疾人在条件具备时设定同步采取语音、大字、盲文、手语等无障碍方式之义务；仅凭进城务工人员身份不单独触发，但同时具有老年人或残疾人身份的仍依法触发。"
    "条件是否具备为必要前提：条件明确不具备时无论对象身份是否查明均否定该附条件义务；条件未查明时不塌缩为否定。"
    [.audioVoice, .largePrint, .braille, .signLanguage]

@[legal_model] def art24p2AccessibleFormatsMapping : EnumerationMapping art24p2AccessibleFormats :=
  art24p2AccessibleFormats.mapAtoms
    [("语音", .audioVoice),
     ("大字", .largePrint),
     ("盲文", .braille),
     ("手语", .signLanguage)]

/-- 第 24 条两款核验输出：分离第 1 款有针对性普法义务与第 2 款附条件无障碍交流义务。 -/
@[legal_model] structure Art24GroupProtection where
  targetedEducationRequired : FactStatus
  accessibleFormatRequired : FactStatus
  deriving DecidableEq, Repr

/-- 第 24 条规则（支持多重重叠身份，如同时系残疾人或老年人的进城务工人员）：
- `targetedEducationRequired`：具有老年人、残疾人、进城务工人员任一身份即落入第 1 款明列对象；
- `accessibleFormatRequired`：`(isElderly ∨ isDisabled) ∧ conditionsAvailable`（强三值合取）——
  1. 同时为进城务工人员与残疾人（或老年人）且条件具备时，仍触发无障碍要求（`.established`）；
  2. 仅凭进城务工人员身份（非老年且非残疾）不触发（`.negated`）；
  3. 即使对象身份尚未查明，若 `conditionsAvailable = .negated`，必要条件已否亦明确返回 `.negated`。 -/
@[legal_model] def evalArt24VulnerableGroups
    (isElderly isDisabled isMigrantWorker conditionsAvailable : FactStatus) :
    Art24GroupProtection :=
  let inAnyNamedGroup := FactStatus.or isElderly (FactStatus.or isDisabled isMigrantWorker)
  let inAccessibleGroup := FactStatus.or isElderly isDisabled
  { targetedEducationRequired := inAnyNamedGroup
    accessibleFormatRequired := FactStatus.and inAccessibleGroup conditionsAvailable }

@[legal_model] def art24Binding :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → Art24GroupProtection) :=
  art24p1TargetGroups.withExpected evalArt24VulnerableGroups
    "第 24 条第 1 款涵盖老年人、残疾人、进城务工人员（允许重叠身份）；第 2 款附条件无障碍义务仅凭务工身份不触发，但同时具老年或残疾身份仍触发，且必要条件不具备时即否定。"

/-- 第 24 条全输出全称定理（涵盖多重重叠身份、仅务工身份与条件不具备三项边界）。 -/
theorem art24_vulnerable_groups_full_iff (e d m cond : FactStatus) :
    ((evalArt24VulnerableGroups e d m cond).targetedEducationRequired = .established ↔
        e = .established ∨ d = .established ∨ m = .established) ∧
    ((evalArt24VulnerableGroups e d m cond).targetedEducationRequired = .negated ↔
        e = .negated ∧ d = .negated ∧ m = .negated) ∧
    ((evalArt24VulnerableGroups e d m cond).accessibleFormatRequired = .established ↔
        (e = .established ∨ d = .established) ∧ cond = .established) ∧
    ((evalArt24VulnerableGroups e d m cond).accessibleFormatRequired = .negated ↔
        (e = .negated ∧ d = .negated) ∨ cond = .negated) ∧
    (evalArt24VulnerableGroups .negated .established .established .established =
      ⟨.established, .established⟩) ∧
    (evalArt24VulnerableGroups .negated .negated .established .established =
      ⟨.established, .negated⟩) ∧
    (evalArt24VulnerableGroups .undetermined .undetermined .undetermined .negated =
      ⟨.undetermined, .negated⟩) := by
  cases e <;> cases d <;> cases m <;> cases cond <;> decide

/-! ## 四、各级政府基层与新经济普法、群团/行业/企业/法律服务（第 25—30 条） -/

/-- 第 25 条：各级人民政府（含乡镇 `belowCounty`）基层法治宣传教育与村居委会支持职责。 -/
@[legal_model] def evalArt25GrassrootsDuty
    (govLevel : Option AdminLevel) (supportsVillageAndResidentCommittees : FactStatus) : FactStatus :=
  let lvOk : FactStatus := match govLevel with
    | some .stateCouncil | some .countyOrAboveLocal | some .belowCounty => .established
    | none => .undetermined
  FactStatus.and lvOk supportsVillageAndResidentCommittees

@[legal_model] def art25Binding :
    LegalModel (Option AdminLevel → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 25 "1"
      "各级人民政府应当加强基层法治宣传教育，支持、指导和帮助村民委员会、居民委员会开展法治宣传教育，引导村民、居民依法维护自身合法权益、表达诉求、解决纠纷。")
    "第 25 条面向“各级人民政府”（包含乡镇级 `belowCounty`），与第 7 条主管权及第 45、51、52、55 条县级以上门槛形成明确对照。"
    "要求加强基层普法并支持、指导和帮助村民委员会、居民委员会。"
    evalArt25GrassrootsDuty

/-- 第 25 条全称定理（含与既有第 7 条 `hasJusticeCompetence` 的乡镇层级制度对照）。 -/
theorem art25_all_levels_including_township_iff (lv : Option AdminLevel) (sup : FactStatus) :
    (evalArt25GrassrootsDuty lv sup = .established ↔ lv.isSome ∧ sup = .established) ∧
    (evalArt25GrassrootsDuty lv sup = .negated ↔ sup = .negated) ∧
    (evalArt25GrassrootsDuty (some .belowCounty) .established = .established ∧
     hasJusticeCompetence (some .belowCounty) .localAdministrativeRegion = .negated) := by
  cases lv with
  | none => cases sup <;> decide
  | some x => cases x <;> cases sup <;> decide

/-- 第 26 条：各级人民政府新经济新领域法治宣传教育职责。 -/
@[legal_model] def evalArt26NewEconomyDuty
    (govLevel : Option AdminLevel) (targetsNewEconomyNeeds guidesRightsAndDuties : FactStatus) :
    FactStatus :=
  let lvOk : FactStatus := match govLevel with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [lvOk, targetsNewEconomyNeeds, guidesRightsAndDuties]

@[legal_model] def art26Binding :
    LegalModel (Option AdminLevel → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 26 "1"
      "各级人民政府应当根据新经济新领域发展需要，加强对相关组织和人员的法治宣传教育，引导其依法维护自身合法权益、履行法定义务。")
    "第 26 条面向各级人民政府，要求根据新经济新领域发展需要加强对相关组织和人员的法治宣传教育。"
    "同样包含乡镇级在内的各级人民政府。"
    evalArt26NewEconomyDuty

/-- 第 26 条全称定理。 -/
theorem art26_new_economy_iff (lv : Option AdminLevel) (n g : FactStatus) :
    (evalArt26NewEconomyDuty lv n g = .established ↔
        lv.isSome ∧ n = .established ∧ g = .established) ∧
    (evalArt26NewEconomyDuty lv n g = .negated ↔
        n = .negated ∨ g = .negated) := by
  cases lv with
  | none => cases n <;> cases g <;> decide
  | some x => cases x <;> cases n <;> cases g <;> decide

/-- 第 27 条明列的六类群团组织。 -/
@[legal_model, legal_non_action] inductive MassOrganizationType where
  | tradeUnion
  | communistYouthLeague
  | womensFederation
  | federationOfIndustryAndCommerce
  | chinaLawSociety
  | disabledPersonsFederation
  deriving DecidableEq, Repr

@[legal_model] def art27MassOrgs : LegalModel (List MassOrganizationType) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 27 "1"
      "工会、共产主义青年团、妇女联合会、工商业联合会、法学会、残疾人联合会等群团组织，应当在各自的职责范围内开展法治宣传教育。")
    "第 27 条明列六类群团组织（保留“等群团组织”开放性）在各自职责范围内承担“应当”普法职责。"
    "与第 8 条第 1 款各群团组织法定职责直接呼应。"
    [.tradeUnion, .communistYouthLeague, .womensFederation,
     .federationOfIndustryAndCommerce, .chinaLawSociety, .disabledPersonsFederation]

@[legal_model] def art27MassOrgsMapping : EnumerationMapping art27MassOrgs :=
  art27MassOrgs.mapAtoms
    [("工会", .tradeUnion),
     ("共产主义青年团", .communistYouthLeague),
     ("妇女联合会", .womensFederation),
     ("工商业联合会", .federationOfIndustryAndCommerce),
     ("法学会", .chinaLawSociety),
     ("残疾人联合会", .disabledPersonsFederation)]

/-- 第 27 条群团组织职责范围普法核验。 -/
@[legal_model] def evalArt27MassOrgDuty
    (org : Option MassOrganizationType) (withinDutyScope conductsPublicity : FactStatus) : FactStatus :=
  let oOk : FactStatus := match org with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [oOk, withinDutyScope, conductsPublicity]

@[legal_model] def art27Binding :
    LegalModel (Option MassOrganizationType → FactStatus → FactStatus → FactStatus) :=
  art27MassOrgs.withExpected evalArt27MassOrgDuty
    "明列群团组织须在各自职责范围内开展法治宣传教育。"

/-- 第 27 条全称定理。 -/
theorem art27_mass_org_duty_iff (o : Option MassOrganizationType) (w c : FactStatus) :
    (evalArt27MassOrgDuty o w c = .established ↔
        o.isSome ∧ w = .established ∧ c = .established) ∧
    (evalArt27MassOrgDuty o w c = .negated ↔
        w = .negated ∨ c = .negated) := by
  cases o with
  | none => cases w <;> cases c <;> decide
  | some k => cases k <;> cases w <;> cases c <;> decide

/-- 第 28 条：行业协会、商会等对会员法治宣传教育核验（注意原文为倡导/职责型陈述，无“应当”强制词）。 -/
@[legal_model] def evalArt28IndustryAssociation
    (isAssociationOrChamber strengthensMemberPublicity : FactStatus) : FactStatus :=
  FactStatus.and isAssociationOrChamber strengthensMemberPublicity

@[legal_model] def art28Binding : LegalModel (FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 28 "1"
      "行业协会、商会等加强对会员的法治宣传教育，提高会员维护自身合法权益、防范法律风险的能力，提升行业治理法治化水平。")
    "第 28 条引导行业协会、商会等加强对会员的法治宣传教育；原文未使用“应当”，与第 27 条群团组织强制句式有别。"
    "不自动推定一般行业协会落入第 57 条国家行政机关同级普法提示强制射程。"
    evalArt28IndustryAssociation

/-- 第 28 条全称定理。 -/
theorem art28_industry_association_iff (a s : FactStatus) :
    (evalArt28IndustryAssociation a s = .established ↔ a = .established ∧ s = .established) ∧
    (evalArt28IndustryAssociation a s = .negated ↔ a = .negated ∨ s = .negated) := by
  cases a <;> cases s <;> decide

/-- 第 29 条：企业对职工法治教育培训与管理人员学法用法制度核验。 -/
@[legal_model] def evalArt29EnterpriseEducation
    (isEnterprise trainsEmployees managerLawStudySystemImplemented : FactStatus) : FactStatus :=
  FactStatus.all [isEnterprise, trainsEmployees, managerLawStudySystemImplemented]

@[legal_model] def art29Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 29 "1"
      "企业加强对职工的法治教育培训，建立并实施管理人员学法用法制度，提升管理法治化水平。")
    "第 29 条规定企业加强职工法治教育培训并建立实施管理人员学法用法制度；原文无“应当”，与第 31 条三类特定市场主体强制义务相区分。"
    "一般企业归属第 8 条第 2 款鼓励支持档，特定公共场所/网络/金融机构另受第 31 条强制约束。"
    evalArt29EnterpriseEducation

/-- 第 29 条全称定理。 -/
theorem art29_enterprise_education_iff (e t m : FactStatus) :
    (evalArt29EnterpriseEducation e t m = .established ↔
        e = .established ∧ t = .established ∧ m = .established) ∧
    (evalArt29EnterpriseEducation e t m = .negated ↔
        e = .negated ∨ t = .negated ∨ m = .negated) := by
  cases e <;> cases t <;> cases m <;> decide

/-- 第 30 条：法律服务机构与法律服务工作者结合执业与调解开展法治宣传教育核验。 -/
@[legal_model] def evalArt30LegalServicePublicity
    (isLegalServiceActor providingServiceOrMediation integratesPublicity : FactStatus) : FactStatus :=
  FactStatus.all [isLegalServiceActor, providingServiceOrMediation, integratesPublicity]

@[legal_model] def art30Binding : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 30 "1"
      "法律服务机构和法律服务工作者在提供法律服务、调解处理矛盾纠纷时，结合工作开展法治宣传教育。")
    "第 30 条要求法律服务机构和法律服务工作者在提供法律服务、调解处理矛盾纠纷时结合工作开展普法。"
    "适用于律师、公证、基层法律服务、人民调解等法律服务主体。"
    evalArt30LegalServicePublicity

/-- 第 30 条全称定理。 -/
theorem art30_legal_service_iff (a s p : FactStatus) :
    (evalArt30LegalServicePublicity a s p = .established ↔
        a = .established ∧ s = .established ∧ p = .established) ∧
    (evalArt30LegalServicePublicity a s p = .negated ↔
        a = .negated ∨ s = .negated ∨ p = .negated) := by
  cases a <;> cases s <;> cases p <;> decide

/-! ## 五、三类特定经营主体强制普法义务（第 31 条，特别法升格）与涉外境外普法（第 32 条） -/

/-- 第 31 条三款明列的负有“应当依法”强制普法义务的三类特定市场/社会主体（及普通企业反例边界）。 -/
@[legal_model, legal_non_action] inductive Art31OperatorCategory where
  | publicVenueOperatorOrManager
  | networkServiceProvider
  | financialInstitution
  | ordinaryEnterprise
  deriving DecidableEq, Repr

attribute [legal_auxiliary "用于刻画不属第 31 条三类特定主体之一般企业反例边界，衔接第 8 条第 2 款与第 29 条"] Art31OperatorCategory.ordinaryEnterprise

@[legal_model] def art31MandatoryOperators : LegalModel (List Art31OperatorCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 31 "1"
      "公共场所的经营者、管理者应当依法在其经营管理的场所内，围绕消费者权益保护、反电信网络诈骗、食品药品安全、消防安全、个人信息保护、产品责任等群众关心的问题，开展法治宣传教育。")
    "第 31 条三款分别对公共场所的经营者/管理者、网络服务提供者、金融机构设定明确“应当依法”强制普法义务。"
    "相对第 8 条第 2 款对一般企业的鼓励支持定位，本条构成特别法强制义务升格。"
    [.publicVenueOperatorOrManager, .networkServiceProvider, .financialInstitution]
    (supporting := [
      ⟨publicityFamily.source .enacted2025 31 "2"
        "网络服务提供者应当依法对从业人员和网络用户开展法治宣传教育。",
       .relatedProvision, "第 31 条第 2 款网络服务提供者强制普法义务。"⟩,
      ⟨publicityFamily.source .enacted2025 31 "3"
        "金融机构应当依法对工作人员和客户开展法治宣传教育。",
       .relatedProvision, "第 31 条第 3 款金融机构强制普法义务。"⟩])

@[legal_model] def art31MandatoryOperatorsMapping : EnumerationMapping art31MandatoryOperators :=
  art31MandatoryOperators.mapAtoms
    [("公共场所的经营者、管理者", .publicVenueOperatorOrManager),
     ("网络服务提供者", .networkServiceProvider),
     ("金融机构", .financialInstitution)]

/-- 第 31 条第 1 款明列的公共场所六项核心普法议题（保留原文“等”开放性）。 -/
@[legal_model, legal_non_action] inductive PublicVenueTopic where
  | consumerProtection
  | antiTelecomFraud
  | foodAndDrugSafety
  | fireSafety
  | personalInfoProtection
  | productLiability
  deriving DecidableEq, Repr

@[legal_model] def art31p1Topics : LegalModel (List PublicVenueTopic) :=
  art31MandatoryOperators.withExpected
    [.consumerProtection, .antiTelecomFraud, .foodAndDrugSafety,
     .fireSafety, .personalInfoProtection, .productLiability]
    "第 31 条第 1 款明列公共场所围绕消费者权益保护、反电信网络诈骗、食品药品安全、消防安全、个人信息保护、产品责任六类群众关心问题开展普法。"

@[legal_model] def art31p1TopicsMapping : EnumerationMapping art31p1Topics :=
  art31p1Topics.mapAtoms
    [("消费者权益保护", .consumerProtection),
     ("反电信网络诈骗", .antiTelecomFraud),
     ("食品药品安全", .foodAndDrugSafety),
     ("消防安全", .fireSafety),
     ("个人信息保护", .personalInfoProtection),
     ("产品责任", .productLiability)]

/-- 第 31 条义务核验输出：是否承担本条强制“应当依法”义务 + 按对应对象/场所是否履责到位。 -/
@[legal_model] structure Art31OperatorDutyCheck where
  hasSpecialMandatoryDuty : FactStatus
  dutyFulfilled : FactStatus
  deriving DecidableEq, Repr

/-- 第 31 条三款规则：
- 公共场所经营管理者：须在其经营管理的场所内围绕法定群众关心主题开展普法（`inVenueAndOnTopics`）；
- 网络服务提供者：须同时对从业人员（`coversStaff`）和网络用户（`coversUsersOrClients`）开展普法；
- 金融机构：须同时对工作人员（`coversStaff`）和客户（`coversUsersOrClients`）开展普法；
- 普通企业：不负第 31 条特别强制义务（`hasSpecialMandatoryDuty = .negated`）。 -/
@[legal_model] def evalArt31OperatorDuty
    (cat : Option Art31OperatorCategory)
    (inVenueAndOnTopics coversStaff coversUsersOrClients : FactStatus) : Art31OperatorDutyCheck :=
  match cat with
  | some .publicVenueOperatorOrManager =>
    { hasSpecialMandatoryDuty := .established
      dutyFulfilled := inVenueAndOnTopics }
  | some .networkServiceProvider | some .financialInstitution =>
    { hasSpecialMandatoryDuty := .established
      dutyFulfilled := FactStatus.and coversStaff coversUsersOrClients }
  | some .ordinaryEnterprise =>
    { hasSpecialMandatoryDuty := .negated
      dutyFulfilled := .negated }
  | none =>
    { hasSpecialMandatoryDuty := .undetermined
      dutyFulfilled := .undetermined }

@[legal_model] def art31Binding :
    LegalModel (Option Art31OperatorCategory → FactStatus → FactStatus → FactStatus → Art31OperatorDutyCheck) :=
  art31MandatoryOperators.withExpected evalArt31OperatorDuty
    "区分第 31 条三类特定主体强制普法义务及其各自对象/场所履行要件，并将普通企业排除在本条强制射程外。"

/-- 第 31 条全输出全称定理。 -/
theorem art31_operator_duty_full_iff
    (cat : Option Art31OperatorCategory) (v s u : FactStatus) :
    ((evalArt31OperatorDuty cat v s u).hasSpecialMandatoryDuty = .established ↔
        cat = some .publicVenueOperatorOrManager ∨
        cat = some .networkServiceProvider ∨
        cat = some .financialInstitution) ∧
    ((evalArt31OperatorDuty cat v s u).hasSpecialMandatoryDuty = .negated ↔
        cat = some .ordinaryEnterprise) ∧
    ((evalArt31OperatorDuty cat v s u).dutyFulfilled = .established ↔
        (cat = some .publicVenueOperatorOrManager ∧ v = .established) ∨
        ((cat = some .networkServiceProvider ∨ cat = some .financialInstitution) ∧
          s = .established ∧ u = .established)) ∧
    ((evalArt31OperatorDuty cat v s u).dutyFulfilled = .negated ↔
        cat = some .ordinaryEnterprise ∨
        (cat = some .publicVenueOperatorOrManager ∧ v = .negated) ∨
        ((cat = some .networkServiceProvider ∨ cat = some .financialInstitution) ∧
          (s = .negated ∨ u = .negated))) := by
  cases cat with
  | none => cases v <;> cases s <;> cases u <;> decide
  | some c => cases c <;> cases v <;> cases s <;> cases u <;> decide

/-- 跨条特别法升格对照定理（第 8 条第 2 款 vs 第 31 条）：
一般企业依第 8 条第 2 款属于鼓励支持对象（`hasGeneralMandatoryDuty = .negated`），
但若其属于第 31 条明列三类主体之一（公共场所经营管理者、网络服务提供者或金融机构），
则依法承担第 31 条“应当依法”特别强制普法义务（`hasSpecialMandatoryDuty = .established`）。 -/
theorem art8_vs_art31_enterprise_special_mandatory_override
    (c : Art31OperatorCategory) (v s u : FactStatus) :
    (classifyArt8Actor (some .enterprise)).hasGeneralMandatoryDuty = .negated ∧
    (c ≠ .ordinaryEnterprise →
      (evalArt31OperatorDuty (some c) v s u).hasSpecialMandatoryDuty = .established) ∧
    (evalArt31OperatorDuty (some .ordinaryEnterprise) v s u).hasSpecialMandatoryDuty = .negated := by
  cases c <;> simp [classifyArt8Actor, evalArt31OperatorDuty]

/-- 第 32 条明列的涉外境外普法对象类别。 -/
@[legal_model, legal_non_action] inductive OutboundTargetCategory where
  | outboundInvestmentEnterprise
  | foreignAidEnterprise
  | outboundPersonnel
  deriving DecidableEq, Repr

@[legal_model] def art32OutboundTargets : LegalModel (List OutboundTargetCategory) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 32 "1"
      "国家加强对开展境外投资合作、对外援助的企业以及出境人员等的法治宣传教育，提供涉外法律服务，引导其遵守我国和当地法律，防范和应对法律风险。")
    "第 32 条覆盖开展境外投资合作企业、对外援助企业与出境人员等，提供涉外法律服务并引导同时遵守我国法律和当地法律。"
    "双重合规引导（我国法律 + 当地法律）缺一不完整。"
    [.outboundInvestmentEnterprise, .foreignAidEnterprise, .outboundPersonnel]

@[legal_model] def art32OutboundTargetsMapping : EnumerationMapping art32OutboundTargets :=
  art32OutboundTargets.mapAtoms
    [("开展境外投资合作", .outboundInvestmentEnterprise),
     ("对外援助的企业", .foreignAidEnterprise),
     ("出境人员", .outboundPersonnel)]

/-- 第 32 条涉外境外普法核验：须覆盖目标主体、提供涉外法律服务，并同时引导遵守我国法律与当地法律。 -/
@[legal_model] def evalArt32OutboundPublicity
    (target : Option OutboundTargetCategory)
    (foreignLegalServiceProvided guidesChineseLaw guidesLocalLaw : FactStatus) : FactStatus :=
  let tOk : FactStatus := match target with
    | some _ => .established
    | none => .undetermined
  FactStatus.all [tOk, foreignLegalServiceProvided, guidesChineseLaw, guidesLocalLaw]

@[legal_model] def art32Binding :
    LegalModel (Option OutboundTargetCategory → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art32OutboundTargets.withExpected evalArt32OutboundPublicity
    "面向境外投资合作企业、对外援助企业及出境人员提供涉外法律服务并引导同时遵守我国和当地法律时，符合第 32 条要求。"

/-- 第 32 条全称定理。 -/
theorem art32_outbound_publicity_iff
    (t : Option OutboundTargetCategory) (svc cn loc : FactStatus) :
    (evalArt32OutboundPublicity t svc cn loc = .established ↔
        t.isSome ∧ svc = .established ∧ cn = .established ∧ loc = .established) ∧
    (evalArt32OutboundPublicity t svc cn loc = .negated ↔
        svc = .negated ∨ cn = .negated ∨ loc = .negated) := by
  cases t with
  | none => cases svc <;> cases cn <;> cases loc <;> decide
  | some k => cases k <;> cases svc <;> cases cn <;> cases loc <;> decide

/-! ## 六、第二章逐款抽取对照

沿用上文的主引文、受众、方式和主题。下列类型表示每款的核对维度，区分主体、
场合、措施与目标。列全明示词项仅用于发现漏抽，不能把“等”读成封闭范围，
也不把目的或例示方式逐一加入履职的合取条件。第 28—30 条的 duty 是抽取分类，
不据此添加“应当”或推导制裁。 -/

/-- 依原句次序切分混合标点和连接词。标点作边界，实词保留在右项。
主体、条件等独立字段由投影另核；这里只补回原文与事项字段之间的固定差异。 -/
@[legal_auxiliary "逐项解码第二章混合分隔的短语，拒绝缺段、空段和词表以外的表达"]
private def decodeEducationFields {α : Type} {model : LegalModel (List α)}
    (mapping : EnumerationMapping model) (prefixText : String) (boundaries : List String)
    (text : String) : Option (List α) := do
  guard (!text.isEmpty)
  let mut remaining := prefixText ++ text
  let mut lead := ""
  let mut values := []
  for split in boundaries do
    guard (!split.isEmpty)
    let head :: tail := remaining.splitOn split | none
    guard (!head.isEmpty && !tail.isEmpty)
    let part ← mapping.decode (lead ++ head)
    values := values ++ part
    remaining := String.intercalate split tail
    lead := if ["，", "；", "、"].contains split then "" else split
  guard (!remaining.isEmpty)
  let last ← mapping.decode (lead ++ remaining)
  return values ++ last

/-- 第十三条第一款的宣传要求及目标。常态化和长效化分别定位，目标不作日期判定条件。 -/
@[legal_model, legal_non_action] inductive ConstitutionAim where
  | publicityIntensity | regularity | durability | publicAwareness
  | constitutionalSpirit | implementation
  deriving DecidableEq, Repr

@[legal_model] def constitutionAimsText : LegalModel (List ConstitutionAim) :=
  ⟨art13ConstitutionPublicityBinding.reading,
    [.publicityIntensity, .regularity, .durability, .publicAwareness,
     .constitutionalSpirit, .implementation]⟩

@[legal_model] def constitutionAimsTerms : EnumerationMapping constitutionAimsText :=
  constitutionAimsText.mapAtoms
    [("国家加强宪法宣传教育", .publicityIntensity),
     ("推动宪法宣传教育常态化", .regularity),
     ("长效化", .durability),
     ("增强全社会的宪法意识", .publicAwareness),
     ("弘扬宪法精神", .constitutionalSpirit),
     ("加强宪法实施", .implementation)]

@[norm_projection] def constitutionAimsProjection : EnumerationProjection constitutionAimsText :=
  constitutionAimsTerms.statement .purpose "国家"
    (decode := decodeEducationFields constitutionAimsTerms "国家"
      ["，", "、", "，", "，", "，"])
    (variants := [(fun s => s.replace "长效化" "", none)])

/-- 第十三条第二款的年度月日与活动形式。活动履行仍由综合模型独立核验。 -/
@[legal_model, legal_non_action] inductive ConstitutionObservance where
  | annualDay (month day : Nat)
  | diverseActivities
  deriving DecidableEq, Repr

@[legal_model] def constitutionObservanceText : LegalModel (List ConstitutionObservance) :=
  ⟨art13ConstitutionDayBinding.reading,
    [.annualDay 12 4, .diverseActivities]⟩

@[legal_model] def constitutionObservanceTerms : EnumerationMapping constitutionObservanceText :=
  constitutionObservanceText.mapAtoms
    [("每年12月4日为国家宪法日", .annualDay 12 4),
     ("国家通过多种形式开展宪法宣传教育活动", .diverseActivities)]

@[norm_projection] def constitutionObservanceProjection : EnumerationProjection constitutionObservanceText :=
  constitutionObservanceTerms.statement .procedure "国家"
    (decode := constitutionObservanceTerms.decodeParts "，" ["", ""])
    (proceduralTiming := some "每年12月4日")
    (variants := [(fun s => s.replace "每年" "", none)])

/-- 第十四条的两项教育内容、两地同胞及其维护宪制秩序的意识。 -/
@[legal_model, legal_non_action] inductive SarEducationFocus where
  | constitution | basicLaw
  | audience (group : SarCompatriotGroup)
  | constitutionalOrderAwareness
  deriving DecidableEq, Repr

@[legal_model] def sarEducationText : LegalModel (List SarEducationFocus) :=
  ⟨art14SarGroups.reading,
    [.constitution, .basicLaw, .audience .hongKongSar, .audience .macaoSar,
     .constitutionalOrderAwareness]⟩

@[legal_model] def sarEducationTerms : EnumerationMapping sarEducationText :=
  sarEducationText.mapAtoms
    [("国家加强宪法", .constitution),
     ("和特别行政区基本法宣传教育", .basicLaw),
     ("增强香港特别行政区同胞", .audience .hongKongSar),
     ("澳门特别行政区同胞", .audience .macaoSar),
     ("维护宪法和基本法确定的特别行政区宪制秩序的意识", .constitutionalOrderAwareness)]

@[norm_projection] def sarEducationProjection : EnumerationProjection sarEducationText :=
  sarEducationTerms.statement .purpose "国家"
    (decode := decodeEducationFields sarEducationTerms "国家"
      ["和", "，", "、", "维护"])
    (variants := [(fun s => s.replace "澳门特别行政区同胞" "", none)])

/-- 第十五条的多种形式与全民国家安全意识分别对应两个核验输入。 -/
@[legal_model, legal_non_action] inductive SecurityEducationFocus where
  | diverseFormats | nationalSecurityAwareness
  deriving DecidableEq, Repr

@[legal_model] def securityEducationText : LegalModel (List SecurityEducationFocus) :=
  ⟨art15Binding.reading,
    [.diverseFormats, .nationalSecurityAwareness]⟩

@[legal_model] def securityEducationTerms : EnumerationMapping securityEducationText :=
  securityEducationText.mapAtoms
    [("国家通过多种形式开展国家安全法治宣传教育", .diverseFormats),
     ("增强全民国家安全意识", .nationalSecurityAwareness)]

@[norm_projection] def securityEducationProjection : EnumerationProjection securityEducationText :=
  securityEducationTerms.statement .purpose "国家"
    (decode := securityEducationTerms.decodeParts "，" ["国家", ""])
    (variants := [(fun s => s.replace "多种形式" "", none)])

/-- 第十六条的时机、活动、融入场景和基本观念。节点与观念均为开放列举。 -/
@[legal_model, legal_non_action] inductive MassEducationFocus where
  | majorFestival | anniversary | promulgationAndCommencement | massActivities
  | sustainedUniversalEducation | legalPractice | grassrootsGovernance
  | dailyLife
  | concept (concept : BasicLegalConcept)
  deriving DecidableEq, Repr

@[legal_model] def massEducationText : LegalModel (List MassEducationFocus) :=
  ⟨art16BasicConcepts.reading,
    [.majorFestival, .anniversary, .promulgationAndCommencement, .massActivities,
     .sustainedUniversalEducation, .legalPractice, .grassrootsGovernance, .dailyLife,
     .concept .supremacyOfConstitutionAndLaw, .concept .equalityBeforeLaw]⟩

@[legal_model] def massEducationTerms : EnumerationMapping massEducationText :=
  massEducationText.mapAtoms
    [("国家利用重大节日", .majorFestival),
     ("纪念日等", .anniversary),
     ("结合法律法规的公布施行", .promulgationAndCommencement),
     ("组织开展群众性法治宣传教育活动", .massActivities),
     ("持续深入开展全民普法", .sustainedUniversalEducation),
     ("推动法治宣传教育融入法治实践", .legalPractice),
     ("基层治理", .grassrootsGovernance),
     ("和日常生活", .dailyLife),
     ("在全社会树立宪法法律至上", .concept .supremacyOfConstitutionAndLaw),
     ("法律面前人人平等等基本法治观念", .concept .equalityBeforeLaw)]

@[norm_projection] def massEducationProjection : EnumerationProjection massEducationText :=
  massEducationTerms.statement .purpose "国家"
    (decode := decodeEducationFields massEducationTerms "国家"
      ["、", "，", "，", "，", "，", "、", "和", "，", "、"])
    (variants := [(fun s => s.replace "日常生活" "", none)])

/-- 第十七条的全过程宣传、信息沟通、参与形式与立法普法结合。五类形式不构成逐项必选条件。 -/
@[legal_model, legal_non_action] inductive LegislativeEducationFocus where
  | wholeProcessInterpretation | informationRelease | situationBriefing
  | publicConcerns
  | form (form : LegislativeParticipationForm)
  | participation | integration
  deriving DecidableEq, Repr

@[legal_model] def legislativeEducationText : LegalModel (List LegislativeEducationFocus) :=
  ⟨art17ParticipationForms.reading,
    [.wholeProcessInterpretation, .informationRelease, .situationBriefing,
     .publicConcerns, .form .publicConsultation, .form .symposium,
     .form .expertDemonstration, .form .hearing,
     .form .grassrootsLegislativeContactPoint, .participation, .integration]⟩

@[legal_model] def legislativeEducationTerms : EnumerationMapping legislativeEducationText :=
  legislativeEducationText.mapAtoms
    [("法律法规制定机关应当加强立法全过程宣传解读", .wholeProcessInterpretation),
     ("积极采取多种形式发布信息", .informationRelease),
     ("介绍情况", .situationBriefing),
     ("回应关切", .publicConcerns),
     ("通过公开征求意见", .form .publicConsultation),
     ("召开座谈会", .form .symposium),
     ("论证会", .form .expertDemonstration),
     ("听证会", .form .hearing),
     ("设立基层立法联系点等形式", .form .grassrootsLegislativeContactPoint),
     ("扩大社会参与", .participation),
     ("将立法与法治宣传教育有机结合", .integration)]

@[norm_projection] def legislativeEducationProjection : EnumerationProjection legislativeEducationText :=
  legislativeEducationTerms.statement .duty "法律法规制定机关"
    (decode := decodeEducationFields legislativeEducationTerms "法律法规制定机关应当"
      ["，", "、", "、", "；", "，", "、", "、", "，", "，", "，"])
    (variants := [(fun s => s.replace "论证会" "", none)])

/-- 第十八条的四类履职环节和综合运用的示例方式。保留其他方式。 -/
@[legal_model, legal_non_action] inductive AdminEducationFocus where
  | management | services | enforcement | disputeResolution
  | method (method : AdminPublicityMethod)
  | legalEducation
  deriving DecidableEq, Repr

@[legal_model] def adminEducationText : LegalModel (List AdminEducationFocus) :=
  ⟨art18AdminMethods.reading,
    [.management, .services, .enforcement, .disputeResolution,
     .method .legalReasoningExplanation, .method .guidanceAndResponse,
     .method .demonstrationGuidance, .method .organizingHearings,
     .method .publishingTypicalCases, .legalEducation]⟩

@[legal_model] def adminEducationTerms : EnumerationMapping adminEducationText :=
  adminEducationText.mapAtoms
    [("行政机关应当将法治宣传教育融入日常管理", .management),
     ("服务", .services),
     ("执法", .enforcement),
     ("和争议解决过程", .disputeResolution),
     ("综合运用释法说理", .method .legalReasoningExplanation),
     ("疏导回应", .method .guidanceAndResponse),
     ("指导示范", .method .demonstrationGuidance),
     ("组织听证", .method .organizingHearings),
     ("发布解读典型案例等方式", .method .publishingTypicalCases),
     ("开展法治宣传教育", .legalEducation)]

@[norm_projection] def adminEducationProjection : EnumerationProjection adminEducationText :=
  adminEducationTerms.statement .duty "行政机关"
    (decode := decodeEducationFields adminEducationTerms "行政机关应当"
      ["、", "、", "和", "，", "、", "、", "、", "、", "，"])
    (variants := [(fun s => s.replace "争议解决" "", none)])

/-- 第十九条的办案过程、职责边界和例示方式。公开审理受依法限定。 -/
@[legal_model, legal_non_action] inductive CaseEducationFocus where
  | organ (organ : CaseHandlingOrgan)
  | caseIntegration | respectiveDuties | lawfulOpenTrial | reasoningInDocuments
  | typicalCaseExplanation | legalEducation
  deriving DecidableEq, Repr

@[legal_model] def caseEducationText : LegalModel (List CaseEducationFocus) :=
  ⟨art19CaseHandlingOrgans.reading,
    [.organ .supervisoryOrgan, .organ .judicialOrgan, .organ .procuratorialOrgan,
     .caseIntegration, .respectiveDuties, .lawfulOpenTrial, .reasoningInDocuments,
     .typicalCaseExplanation, .legalEducation]⟩

@[legal_model] def caseEducationTerms : EnumerationMapping caseEducationText :=
  caseEducationText.mapAtoms
    [("监察机关", .organ .supervisoryOrgan),
     ("审判机关", .organ .judicialOrgan),
     ("检察机关等", .organ .procuratorialOrgan),
     ("应当将法治宣传教育融入案件办理过程", .caseIntegration),
     ("结合各自的职责", .respectiveDuties),
     ("运用依法公开审理案件", .lawfulOpenTrial),
     ("法律文书释法说理", .reasoningInDocuments),
     ("发布解读典型案例等方式", .typicalCaseExplanation),
     ("开展法治宣传教育", .legalEducation)]

@[legal_model, legal_organization_use] def caseEducationRefs :
    OrganizationReferences caseEducationTerms :=
  ⟨fun
    | .organ .supervisoryOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.supervisionType)
    | .organ .judicialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleCourtType)
    | .organ .procuratorialOrgan => some (.organizationType CnLaw.Semantics.OrganizationAuthority.peopleProcuratorateType)
    | _ => none⟩

@[norm_projection] def caseEducationProjection : EnumerationProjection caseEducationText :=
  caseEducationTerms.statement .duty "监察机关、审判机关、检察机关等"
    (decode := decodeEducationFields caseEducationTerms "监察机关、审判机关、检察机关等应当"
      ["、", "、", "应当", "，", "，", "、", "、", "，"])
    (variants := [(fun s => s.replace "依法" "", none)])

/-- 第二十条的主线、教育内容及团结进步、凝聚力、共同体建设目标。 -/
@[legal_model, legal_non_action] inductive EthnicEducationFocus where
  | sharedIdentityMainLine | legalEducation | unityAndProgress | cohesion
  | communityBuilding
  deriving DecidableEq, Repr

@[legal_model] def ethnicEducationText : LegalModel (List EthnicEducationFocus) :=
  ⟨art20Binding.reading,
    [.sharedIdentityMainLine, .legalEducation, .unityAndProgress, .cohesion,
     .communityBuilding]⟩

@[legal_model] def ethnicEducationTerms : EnumerationMapping ethnicEducationText :=
  ethnicEducationText.mapAtoms
    [("民族事务部门应当以铸牢中华民族共同体意识为主线", .sharedIdentityMainLine),
     ("开展法治宣传教育", .legalEducation),
     ("促进民族团结进步", .unityAndProgress),
     ("增强中华民族凝聚力", .cohesion),
     ("推进中华民族共同体建设", .communityBuilding)]

@[norm_projection] def ethnicEducationProjection : EnumerationProjection ethnicEducationText :=
  ethnicEducationTerms.statement .duty "民族事务部门"
    (decode := ethnicEducationTerms.decodeParts "，" ["民族事务部门应当", "", "", "", ""])
    (variants := [(fun s => s.replace "中华民族凝聚力" "", none)])

/-- 第二十一条的引导对象、维护宪法法律权威与依法活动范围。 -/
@[legal_model, legal_non_action] inductive ReligiousEducationFocus where
  | educationIntensity | religiousCommunity | believers
  | constitutionalAndLegalAuthority | lawfulActivityScope
  deriving DecidableEq, Repr

@[legal_model] def religiousEducationText : LegalModel (List ReligiousEducationFocus) :=
  ⟨art21Binding.reading,
    [.educationIntensity, .religiousCommunity, .believers,
     .constitutionalAndLegalAuthority, .lawfulActivityScope]⟩

@[legal_model] def religiousEducationTerms : EnumerationMapping religiousEducationText :=
  religiousEducationText.mapAtoms
    [("宗教事务部门应当加强法治宣传教育", .educationIntensity),
     ("引导宗教界人士", .religiousCommunity),
     ("和信教群众", .believers),
     ("自觉维护宪法法律权威", .constitutionalAndLegalAuthority),
     ("在法律法规规定范围内开展活动", .lawfulActivityScope)]

@[norm_projection] def religiousEducationProjection : EnumerationProjection religiousEducationText :=
  religiousEducationTerms.statement .duty "宗教事务部门"
    (decode := decodeEducationFields religiousEducationTerms "宗教事务部门应当"
      ["，", "和", "自觉", "，"])
    (variants := [(fun s => s.replace "信教群众" "", none)])

/-- 第二十二条的两类受众、守法与公德引导及网络环境目标。 -/
@[legal_model, legal_non_action] inductive CyberEducationFocus where
  | department (dept : CyberPublicityDept)
  | providers | users | legalCompliance | socialMorality
  | civilizedSafeEnvironment
  deriving DecidableEq, Repr

@[legal_model] def cyberEducationText : LegalModel (List CyberEducationFocus) :=
  ⟨art22CyberDepts.reading,
    [.department .cyberspaceAdmin, .department .telecomAdmin,
     .department .publicSecurity, .providers, .users, .legalCompliance,
     .socialMorality, .civilizedSafeEnvironment]⟩

@[legal_model] def cyberEducationTerms : EnumerationMapping cyberEducationText :=
  cyberEducationText.mapAtoms
    [("网信", .department .cyberspaceAdmin),
     ("电信", .department .telecomAdmin),
     ("公安等部门", .department .publicSecurity),
     ("应当加强对网络服务提供者", .providers),
     ("和网络用户的法治宣传教育", .users),
     ("引导其自觉遵守法律法规", .legalCompliance),
     ("尊重社会公德", .socialMorality),
     ("营造文明安全的网络环境", .civilizedSafeEnvironment)]

@[norm_projection] def cyberEducationProjection : EnumerationProjection cyberEducationText :=
  cyberEducationTerms.statement .duty "网信、电信、公安等部门"
    (decode := decodeEducationFields cyberEducationTerms "网信、电信、公安等部门应当"
      ["、", "、", "应当", "和", "，", "、", "，"])
    (variants := [(fun s => s.replace "尊重社会公德" "", none)])

/-- 第二十三条的四类事件应对普法及全社会预防、应对能力目标。 -/
@[legal_model, legal_non_action] inductive EmergencyEducationFocus where
  | emergencyManagement | health | publicSecurity
  | event (category : EmergencyEventCategory)
  | preventionCapacity | responseCapacity
  deriving DecidableEq, Repr

@[legal_model] def emergencyEducationText : LegalModel (List EmergencyEducationFocus) :=
  ⟨art23EmergencyCategories.reading,
    [.emergencyManagement, .health, .publicSecurity, .event .naturalDisaster,
     .event .accidentDisaster, .event .publicHealthEvent,
     .event .socialSecurityEvent, .preventionCapacity, .responseCapacity]⟩

@[legal_model] def emergencyEducationTerms : EnumerationMapping emergencyEducationText :=
  emergencyEducationText.mapAtoms
    [("应急管理", .emergencyManagement),
     ("卫生健康", .health),
     ("公安等部门", .publicSecurity),
     ("应当组织开展自然灾害", .event .naturalDisaster),
     ("事故灾难", .event .accidentDisaster),
     ("公共卫生事件", .event .publicHealthEvent),
     ("和社会安全事件应对的法治宣传教育", .event .socialSecurityEvent),
     ("推动全社会提高突发事件预防", .preventionCapacity),
     ("和应对能力", .responseCapacity)]

@[norm_projection] def emergencyEducationProjection : EnumerationProjection emergencyEducationText :=
  emergencyEducationTerms.statement .duty "应急管理、卫生健康、公安等部门"
    (decode := decodeEducationFields emergencyEducationTerms "应急管理、卫生健康、公安等部门应当"
      ["、", "、", "应当", "、", "、", "和", "，", "和"])
    (variants := [(fun s => s.replace "公共卫生事件" "", none)])

/-- 第二十四条第一款根据群体需求和特点开展针对性普法。明列对象保留开放性。 -/
@[legal_model, legal_non_action] inductive TargetedEducationFocus where
  | civilAffairs | humanResourcesAndSocialSecurity
  | group (group : VulnerableGroup)
  | needsAndCharacteristics | targetedPublicity | rightsAwareness
  | rightsCapacity
  deriving DecidableEq, Repr

@[legal_model] def targetedEducationText : LegalModel (List TargetedEducationFocus) :=
  ⟨art24p1TargetGroups.reading,
    [.civilAffairs, .humanResourcesAndSocialSecurity, .group .elderly,
     .group .personsWithDisabilities, .group .migrantWorkers,
     .needsAndCharacteristics, .targetedPublicity, .rightsAwareness, .rightsCapacity]⟩

@[legal_model] def targetedEducationTerms : EnumerationMapping targetedEducationText :=
  targetedEducationText.mapAtoms
    [("民政", .civilAffairs),
     ("人力资源社会保障等部门", .humanResourcesAndSocialSecurity),
     ("应当根据老年人", .group .elderly),
     ("残疾人", .group .personsWithDisabilities),
     ("进城务工人员", .group .migrantWorkers),
     ("等群体的需求和特点", .needsAndCharacteristics),
     ("开展有针对性的法治宣传教育", .targetedPublicity),
     ("提高其依法维护自身合法权益的意识", .rightsAwareness),
     ("和能力", .rightsCapacity)]

@[norm_projection] def targetedEducationProjection : EnumerationProjection targetedEducationText :=
  targetedEducationTerms.statement .duty "民政、人力资源社会保障等部门"
    (decode := decodeEducationFields targetedEducationTerms "民政、人力资源社会保障等部门应当"
      ["、", "应当", "、", "、", "等", "，", "，", "和"])
    (variants := [(fun s => s.replace "进城务工人员" "", none)])

/-- 第二十四条第二款抽取主体中的“部门”仅作定位。原文限老年人、残疾人且条件具备时同步提供无障碍交流，方式开放。 -/
@[legal_model, legal_non_action] inductive AccessibleEducationFocus where
  | group (group : VulnerableGroup)
  | availableConditions
  | format (format : AccessibleFormat)
  deriving DecidableEq, Repr

@[legal_model] def accessibleEducationText : LegalModel (List AccessibleEducationFocus) :=
  ⟨art24p2AccessibleFormats.reading,
    [.group .elderly, .group .personsWithDisabilities, .availableConditions,
     .format .audioVoice, .format .largePrint, .format .braille,
     .format .signLanguage]⟩

@[legal_model] def accessibleEducationTerms : EnumerationMapping accessibleEducationText :=
  accessibleEducationText.mapAtoms
    [("对老年人", .group .elderly),
     ("残疾人开展法治宣传教育", .group .personsWithDisabilities),
     ("条件具备的", .availableConditions),
     ("同步采取语音", .format .audioVoice),
     ("大字", .format .largePrint),
     ("盲文", .format .braille),
     ("手语等无障碍信息交流方式", .format .signLanguage)]

@[norm_projection] def accessibleEducationProjection : EnumerationProjection accessibleEducationText :=
  accessibleEducationTerms.statement .duty "对老年人、残疾人开展法治宣传教育的部门"
    (decode := decodeEducationFields accessibleEducationTerms "对老年人、残疾人开展法治宣传教育，条件具备的"
      ["、", "，", "同步", "、", "、", "、"])
    (prerequisites := ["条件具备"])
    (variants := [(fun s => s.replace "同步" "", none)])

/-- 第二十五条的基层普法、村居委员会支持措施与村居民权利引导，适用于各级人民政府。 -/
@[legal_model, legal_non_action] inductive GrassrootsEducationFocus where
  | grassrootsPublicity | support | guidance | assistance | villageCommittee
  | residentsCommittee | villagers | residents | lawfulRightsProtection
  | expressionOfDemands | disputeResolution
  deriving DecidableEq, Repr

@[legal_model] def grassrootsEducationText : LegalModel (List GrassrootsEducationFocus) :=
  ⟨art25Binding.reading,
    [.grassrootsPublicity, .support, .guidance, .assistance, .villageCommittee,
     .residentsCommittee, .villagers, .residents, .lawfulRightsProtection,
     .expressionOfDemands, .disputeResolution]⟩

@[legal_model] def grassrootsEducationTerms : EnumerationMapping grassrootsEducationText :=
  grassrootsEducationText.mapAtoms
    [("各级人民政府应当加强基层法治宣传教育", .grassrootsPublicity),
     ("支持", .support),
     ("指导", .guidance),
     ("和帮助", .assistance),
     ("村民委员会", .villageCommittee),
     ("居民委员会开展法治宣传教育", .residentsCommittee),
     ("引导村民", .villagers),
     ("居民", .residents),
     ("依法维护自身合法权益", .lawfulRightsProtection),
     ("表达诉求", .expressionOfDemands),
     ("解决纠纷", .disputeResolution)]

@[legal_model, legal_organization_use] def grassrootsEducationRefs :
    OrganizationReferences grassrootsEducationTerms :=
  ⟨fun
    | .villageCommittee => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.villageCommitteeType)
    | .residentsCommittee => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.residentCommitteeType)
    | _ => none⟩

@[norm_projection] def grassrootsEducationProjection : EnumerationProjection grassrootsEducationText :=
  grassrootsEducationTerms.statement .duty "各级人民政府"
    (decode := decodeEducationFields grassrootsEducationTerms "各级人民政府应当"
      ["，", "、", "和", "村民", "、", "，", "、", "依法", "、", "、"])
    (variants := [(fun s => s.replace "村民委员会" "", none)])

/-- 第二十六条的发展需要、组织和人员及权利义务引导，不设县级门槛。 -/
@[legal_model, legal_non_action] inductive NewEconomyEducationFocus where
  | developmentNeeds | organizations | personnel | rightsProtection
  | statutoryDuties
  deriving DecidableEq, Repr

@[legal_model] def newEconomyEducationText : LegalModel (List NewEconomyEducationFocus) :=
  ⟨art26Binding.reading,
    [.developmentNeeds, .organizations, .personnel, .rightsProtection,
     .statutoryDuties]⟩

@[legal_model] def newEconomyEducationTerms : EnumerationMapping newEconomyEducationText :=
  newEconomyEducationText.mapAtoms
    [("各级人民政府应当根据新经济新领域发展需要", .developmentNeeds),
     ("加强对相关组织", .organizations),
     ("和人员的法治宣传教育", .personnel),
     ("引导其依法维护自身合法权益", .rightsProtection),
     ("履行法定义务", .statutoryDuties)]

@[norm_projection] def newEconomyEducationProjection : EnumerationProjection newEconomyEducationText :=
  newEconomyEducationTerms.statement .duty "各级人民政府"
    (decode := decodeEducationFields newEconomyEducationTerms "各级人民政府应当"
      ["，", "和", "，", "、"])
    (prerequisites := ["根据新经济新领域发展需要"])
    (variants := [(fun s => s.replace "履行法定义务" "", none)])

/-- 第二十七条的六类明列组织，在各自职责范围内普法。 -/
@[legal_model, legal_non_action] inductive MassOrgEducationScope where
  | organization (org : MassOrganizationType)
  | respectiveDuties
  deriving DecidableEq, Repr

@[legal_model] def massOrgEducationText : LegalModel (List MassOrgEducationScope) :=
  ⟨art27MassOrgs.reading,
    [.organization .tradeUnion, .organization .communistYouthLeague,
     .organization .womensFederation, .organization .federationOfIndustryAndCommerce,
     .organization .chinaLawSociety, .organization .disabledPersonsFederation,
     .respectiveDuties]⟩

@[legal_model] def massOrgEducationTerms : EnumerationMapping massOrgEducationText :=
  massOrgEducationText.mapAtoms
    [("工会", .organization .tradeUnion),
     ("共产主义青年团", .organization .communistYouthLeague),
     ("妇女联合会", .organization .womensFederation),
     ("工商业联合会", .organization .federationOfIndustryAndCommerce),
     ("法学会", .organization .chinaLawSociety),
     ("残疾人联合会等群团组织", .organization .disabledPersonsFederation),
     ("应当在各自的职责范围内开展法治宣传教育", .respectiveDuties)]

@[norm_projection] def massOrgEducationProjection : EnumerationProjection massOrgEducationText :=
  massOrgEducationTerms.statement .duty "工会、共产主义青年团、妇女联合会、工商业联合会、法学会、残疾人联合会等群团组织"
    (decode := decodeEducationFields massOrgEducationTerms
      "工会、共产主义青年团、妇女联合会、工商业联合会、法学会、残疾人联合会等群团组织，应当"
      ["、", "、", "、", "、", "、", "，"])
    (territorialScope := some "各自的职责范围内")
    (variants := [(fun s => s.replace "各自的职责范围内" "", none)])

/-- 第二十八条的会员教育、维权与风险防范能力和行业治理目标。 -/
@[legal_model, legal_non_action] inductive IndustryEducationFocus where
  | association | chamber | memberEducation | rightsProtection | riskPrevention
  | sectorGovernance
  deriving DecidableEq, Repr

@[legal_model] def industryEducationText : LegalModel (List IndustryEducationFocus) :=
  ⟨art28Binding.reading,
    [.association, .chamber, .memberEducation, .rightsProtection, .riskPrevention,
     .sectorGovernance]⟩

@[legal_model] def industryEducationTerms : EnumerationMapping industryEducationText :=
  industryEducationText.mapAtoms
    [("行业协会", .association),
     ("商会等", .chamber),
     ("加强对会员的法治宣传教育", .memberEducation),
     ("提高会员维护自身合法权益", .rightsProtection),
     ("防范法律风险的能力", .riskPrevention),
     ("提升行业治理法治化水平", .sectorGovernance)]

@[norm_projection] def industryEducationProjection : EnumerationProjection industryEducationText :=
  industryEducationTerms.statement .duty "行业协会、商会等"
    (decode := decodeEducationFields industryEducationTerms "行业协会、商会等"
      ["、", "加强", "，", "、", "，"])
    (variants := [(fun s => s.replace "防范法律风险" "", none)])

/-- 第二十九条的职工培训、管理人员学法用法制度的建立与实施和管理目标。 -/
@[legal_model, legal_non_action] inductive EnterpriseEducationFocus where
  | employeeTraining | systemEstablishment | systemImplementation
  | managementLegality
  deriving DecidableEq, Repr

@[legal_model] def enterpriseEducationText : LegalModel (List EnterpriseEducationFocus) :=
  ⟨art29Binding.reading,
    [.employeeTraining, .systemEstablishment, .systemImplementation,
     .managementLegality]⟩

@[legal_model] def enterpriseEducationTerms : EnumerationMapping enterpriseEducationText :=
  enterpriseEducationText.mapAtoms
    [("企业加强对职工的法治教育培训", .employeeTraining),
     ("建立", .systemEstablishment),
     ("并实施管理人员学法用法制度", .systemImplementation),
     ("提升管理法治化水平", .managementLegality)]

@[norm_projection] def enterpriseEducationProjection : EnumerationProjection enterpriseEducationText :=
  enterpriseEducationTerms.statement .duty "企业"
    (decode := decodeEducationFields enterpriseEducationTerms "企业"
      ["，", "并", "，"])
    (variants := [(fun s => s.replace "建立" "", none)])

/-- 第三十条的两类工作场合与结合工作普法，两个场合不要求同时发生。 -/
@[legal_model, legal_non_action] inductive ServiceEducationFocus where
  | institution | worker | legalServices | disputeMediation | workIntegration
  deriving DecidableEq, Repr

@[legal_model] def serviceEducationText : LegalModel (List ServiceEducationFocus) :=
  ⟨art30Binding.reading,
    [.institution, .worker, .legalServices, .disputeMediation, .workIntegration]⟩

@[legal_model] def serviceEducationTerms : EnumerationMapping serviceEducationText :=
  serviceEducationText.mapAtoms
    [("法律服务机构", .institution),
     ("和法律服务工作者", .worker),
     ("在提供法律服务", .legalServices),
     ("调解处理矛盾纠纷时", .disputeMediation),
     ("结合工作开展法治宣传教育", .workIntegration)]

@[norm_projection] def serviceEducationProjection : EnumerationProjection serviceEducationText :=
  serviceEducationTerms.statement .duty "法律服务机构和法律服务工作者"
    (decode := decodeEducationFields serviceEducationTerms "法律服务机构和法律服务工作者"
      ["和", "在", "、", "，"])
    (prerequisites := ["在提供法律服务、调解处理矛盾纠纷时"])
    (variants := [(fun s => s.replace "调解处理矛盾纠纷" "", none)])

/-- 第三十一条第一款的经营管理场所、群众关心的问题与普法义务，六个主题不封闭。 -/
@[legal_model, legal_non_action] inductive VenueEducationFocus where
  | operator | manager | managedPremises
  | topic (topic : PublicVenueTopic)
  | legalEducation
  deriving DecidableEq, Repr

@[legal_model] def venueEducationText : LegalModel (List VenueEducationFocus) :=
  ⟨art31p1Topics.reading,
    [.operator, .manager, .managedPremises, .topic .consumerProtection,
     .topic .antiTelecomFraud, .topic .foodAndDrugSafety, .topic .fireSafety,
     .topic .personalInfoProtection, .topic .productLiability, .legalEducation]⟩

@[legal_model] def venueEducationTerms : EnumerationMapping venueEducationText :=
  venueEducationText.mapAtoms
    [("公共场所的经营者", .operator),
     ("管理者", .manager),
     ("应当依法在其经营管理的场所内", .managedPremises),
     ("围绕消费者权益保护", .topic .consumerProtection),
     ("反电信网络诈骗", .topic .antiTelecomFraud),
     ("食品药品安全", .topic .foodAndDrugSafety),
     ("消防安全", .topic .fireSafety),
     ("个人信息保护", .topic .personalInfoProtection),
     ("产品责任等群众关心的问题", .topic .productLiability),
     ("开展法治宣传教育", .legalEducation)]

@[norm_projection] def venueEducationProjection : EnumerationProjection venueEducationText :=
  venueEducationTerms.statement .duty "公共场所的经营者、管理者"
    (decode := decodeEducationFields venueEducationTerms "公共场所的经营者、管理者应当"
      ["、", "应当", "，", "、", "、", "、", "、", "、", "，"])
    (territorialScope := some "其经营管理的场所内")
    (variants := [(fun s => s.replace "个人信息保护" "", none)])

/-- 第三十一条第二、三款的两组受众，人员和服务对象分别核对。 -/
@[legal_model, legal_non_action] inductive ServiceAudience where
  | practitioners | networkUsers | financialStaff | clients
  deriving DecidableEq, Repr

@[legal_model] def networkAudienceText : LegalModel (List ServiceAudience) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 31 "2"
      "网络服务提供者应当依法对从业人员和网络用户开展法治宣传教育。")
    "第三十一条第二款的从业人员与网络用户分别对应人员及用户覆盖。"
    "两类受众均需覆盖，对应 evalArt31OperatorDuty 的两个独立覆盖输入。"
    [.practitioners, .networkUsers]

@[legal_model] def networkAudienceTerms : EnumerationMapping networkAudienceText :=
  networkAudienceText.mapAtoms
    [("网络服务提供者应当依法对从业人员", .practitioners),
     ("和网络用户开展法治宣传教育", .networkUsers)]

@[norm_projection] def networkAudienceProjection : EnumerationProjection networkAudienceText :=
  networkAudienceTerms.statement .duty "网络服务提供者"
    (decode := networkAudienceTerms.decodeParts "和" ["网络服务提供者应当", "和"])
    (variants := [(fun s => s.replace "网络用户" "", none)])

@[legal_model] def financeAudienceText : LegalModel (List ServiceAudience) :=
  LegalModel.literal
    (publicityFamily.source .enacted2025 31 "3"
      "金融机构应当依法对工作人员和客户开展法治宣传教育。")
    "第三十一条第三款的工作人员与客户分别对应人员及客户覆盖。"
    "两类受众均需覆盖，对应 evalArt31OperatorDuty 的两个独立覆盖输入。"
    [.financialStaff, .clients]

@[legal_model] def financeAudienceTerms : EnumerationMapping financeAudienceText :=
  financeAudienceText.mapAtoms
    [("金融机构应当依法对工作人员", .financialStaff),
     ("和客户开展法治宣传教育", .clients)]

@[norm_projection] def financeAudienceProjection : EnumerationProjection financeAudienceText :=
  financeAudienceTerms.statement .duty "金融机构"
    (decode := financeAudienceTerms.decodeParts "和" ["金融机构应当", "和"])
    (variants := [(fun s => s.replace "客户" "", none)])

/-- 第三十二条的明列涉外对象、法律服务、两地法律及风险防范和应对。 -/
@[legal_model, legal_non_action] inductive OutboundEducationFocus where
  | target (target : OutboundTargetCategory)
  | foreignLegalServices | chineseLaw | localLaw | riskPrevention
  | riskResponse
  deriving DecidableEq, Repr

@[legal_model] def outboundEducationText : LegalModel (List OutboundEducationFocus) :=
  ⟨art32OutboundTargets.reading,
    [.target .outboundInvestmentEnterprise, .target .foreignAidEnterprise,
     .target .outboundPersonnel, .foreignLegalServices, .chineseLaw, .localLaw,
     .riskPrevention, .riskResponse]⟩

@[legal_model] def outboundEducationTerms : EnumerationMapping outboundEducationText :=
  outboundEducationText.mapAtoms
    [("国家加强对开展境外投资合作", .target .outboundInvestmentEnterprise),
     ("对外援助的企业", .target .foreignAidEnterprise),
     ("以及出境人员等的法治宣传教育", .target .outboundPersonnel),
     ("提供涉外法律服务", .foreignLegalServices),
     ("引导其遵守我国", .chineseLaw),
     ("和当地法律", .localLaw),
     ("防范", .riskPrevention),
     ("和应对法律风险", .riskResponse)]

@[norm_projection] def outboundEducationProjection : EnumerationProjection outboundEducationText :=
  outboundEducationTerms.statement .duty "国家"
    (decode := decodeEducationFields outboundEducationTerms "国家"
      ["、", "以及", "，", "，", "和", "，", "和"])
    (variants := [(fun s => s.replace "当地法律" "", none)])

end CnLaw.Semantics.Constitutional.LegalPublicity
