import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Constitutional.EthnicUnity.Editions
import CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
import CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity

/-!
# 《中华人民共和国民族团结进步促进法》第五章余条与施行边界（第41—49、51—53、55—56、65条）

本模块依据《中华人民共和国民族团结进步促进法》（2026年3月12日通过，自2026年7月1日起施行；
全国目录编号 `cn_02_055`），完整建模第五章尚未建模条文（第41—49、51—53、55—56条）并证明第65条施行边界（直接复用 `Editions.commencement` 与 `Editions.ethnicUnityFamily`，不重复登记效力事件）：
- 第41条：六位一体民族工作格局（第1款）及中央与地方统战/民族工作部门分级职责分工（第2款）；
- 第42条：中央和国家机关及地方各机关职责范围履职与本单位内破坏行为及时制止义务（第1款）、公职人员模范带头作用（第2款）；
- 第43条：各级人民代表大会和县级以上人民代表大会常务委员会法定职权落实（严格体现乡级人大不设常委会的宪法层级边界）；
- 第44条：明列十类群团组织及其他群团组织面向所联系领域开展工作；
- 第45条：企业事业组织融入业务培训与文化建设（第1款）及四类社会组织融入行业自律规范、职业道德准则或者组织章程三选一以上载体的析取义务（第2款）；
- 第46条：宗教团体、宗教院校、宗教活动场所三类主体义务与宗教中国化方向；
- 第47条：基层人民政府对居委会、村委会的指导支持帮助（第1款）与居民公约、村规民约融入义务（第2款）；
- 第48条：军队结合国防活动开展宣传教育、保障建设与巩固军政军民团结；
- 第49条：干部培养选拔使用管理四环节贯穿要求、重视培养使用少数民族干部（第1款）及专业技术和高技能人才交流向民族地区基层流动（第2款）；
- 第51条：纳入共建共治共享社会治理机制、基层治理力量与科技支撑；
- 第52条：国务院有关部门和地方各级人民政府贯彻总体国家安全观、请示报告制度与重大风险隐患“排查—识别—评估—预警—处置”五环节全链条；
- 第53条：多元化纠纷化解（前句）与普遍禁止任何组织和个人以民族身份、风俗习惯、宗教信仰等为由故意引发或者激化矛盾、扰乱公共秩序（后句）；
- 第55条：民族团结进步示范创建要求（第1款）及突出贡献集体和个人表彰奖励（第2款）；
- 第56条：每年9月第四周为民族团结进步宣传周——基于 `TimePeriod.Ymd` 公历算术并列建模“按公历日数七日分周（9月22—28日）”与“按自然周一至周日计周”两种 `.unverified` 候选解释，并严格证出二者在 `2026-09-21` 等有效九月日期上的日历口径分歧（`DisagreeOn`）；
- 第65条：直接基于 `Editions.commencement` 与 `Editions.ethnicUnityFamily.textAt` 证明 `2026-07-01` 整法施行日前后的全称时间效力边界。

## 建模口径与边界
- 所有引文均逐字核对 `lexifina/china-law@8cfb75cfc5`（`法律/民族团结进步促进法`），版别锚定 `Editions.ethnicUnityFamily` 的 `.enacted2026`。
- 第56条双候选解释均标为 `.unverified`，不臆断官方日历口径，明确交由配套实施规范与法学复核确认。
-/

namespace CnLaw.Semantics.Constitutional.EthnicUnity.GovernanceAndSafeguards

open CnLaw
open CnLaw.Interpretation
open CnLaw.Organization
open CnLaw.TimePeriod
open CnLaw.Semantics.Constitution.LocalOrgans (Level)
open CnLaw.Semantics.Constitutional.EthnicUnity.Editions (ethnicUnityFamily commencement)
open CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples
  (factAny factAny_eq_established_iff factAny_eq_negated_iff
   factAnd_eq_negated_iff factOr_eq_established_iff factAll_eq_negated_iff)
open CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity (atLeastCounty)

/-! ## 第41条：六位一体民族工作格局与中央/地方部门职责分工 -/

/-- 第41条第1款明列的六位一体民族工作格局六项要素。 -/
@[legal_model, legal_non_action] inductive Art41FrameworkPillar where
  | unifiedPartyCommitteeLeadership
  | lawBasedGovernmentAdmin
  | unitedFrontCoordination
  | ethnicAffairsDutyFulfillment
  | interdepartmentalCooperation
  | wholeSocietyParticipation
  deriving DecidableEq, Repr

/-- 第41条第2款区分的中央与地方两级统战/民族工作部门主体层级。 -/
@[legal_model, legal_non_action] inductive Art41DeptTier where
  | centralUnitedFrontOrEthnicDept
  | localUnitedFrontOrEthnicDept
  deriving DecidableEq, Repr

@[legal_model] def art41Pillars : LegalModel (List Art41FrameworkPillar) :=
  ethnicUnityFamily.literalModel .enacted2026 41 "1"
    "坚持和完善党委统一领导、政府依法管理、统一战线工作部门牵头协调、民族工作部门履职尽责、各部门通力合作、全社会共同参与的民族工作格局，健全民族工作协调机制。"
    "第41条第1款确立六位一体民族工作格局并健全民族工作协调机制。"
    "仅刻画六项格局要素的累计结构；中央与地方统战及民族工作部门具体分工见第2款。"
    [.unifiedPartyCommitteeLeadership, .lawBasedGovernmentAdmin, .unitedFrontCoordination,
      .ethnicAffairsDutyFulfillment, .interdepartmentalCooperation, .wholeSocietyParticipation]
    (externalFacts := ["六项民族工作格局要素及协调机制是否健全。"])

@[legal_model] def art41PillarsMapping : LegalModel.EnumerationMapping art41Pillars :=
  art41Pillars.mapAtoms
    [("党委统一领导", .unifiedPartyCommitteeLeadership),
     ("政府依法管理", .lawBasedGovernmentAdmin),
     ("统一战线工作部门牵头协调", .unitedFrontCoordination),
     ("民族工作部门履职尽责", .ethnicAffairsDutyFulfillment),
     ("各部门通力合作", .interdepartmentalCooperation),
     ("全社会共同参与", .wholeSocietyParticipation)]

@[legal_model] def art41Tiers : LegalModel (List Art41DeptTier) :=
  ethnicUnityFamily.literalModel .enacted2026 41 "2"
    "中央统一战线工作部门、国务院民族工作部门负责全国铸牢中华民族共同体意识、促进民族团结进步等工作的统筹协调和督促落实。地方各级统一战线工作部门、民族工作部门负责本地区铸牢中华民族共同体意识、促进民族团结进步等工作的协调推动、组织实施和督促落实。"
    "第41条第2款区分中央与地方统战/民族工作部门职责：中央负责全国统筹协调和督促落实；地方各级负责本地区协调推动、组织实施和督促落实。"
    "地方各级较中央层面额外明文承担本地区“组织实施”职责。"
    [.centralUnitedFrontOrEthnicDept, .localUnitedFrontOrEthnicDept]
    (externalFacts := ["部门属中央还是地方层级，各项法定职责履行情况。"])

@[legal_model] def art41TiersMapping : LegalModel.EnumerationMapping art41Tiers :=
  art41Tiers.mapAtoms
    [("中央统一战线工作部门、国务院民族工作部门", .centralUnitedFrontOrEthnicDept),
     ("地方各级统一战线工作部门、民族工作部门", .localUnitedFrontOrEthnicDept)]

/-- 第41条第2款分工履职评估输入。 -/
@[legal_model] structure Art41P2Facts where
  tier : Art41DeptTier
  overallCoordination : FactStatus
  localOrganizationAndImplementation : FactStatus
  supervisionOfImplementation : FactStatus

/-- 判定统战或民族工作部门是否按其所在层级完整履行第41条第2款法定职责。 -/
@[legal_model] def evalArt41P2 (f : Art41P2Facts) : FactStatus :=
  match f.tier with
  | .centralUnitedFrontOrEthnicDept =>
    f.overallCoordination.and f.supervisionOfImplementation
  | .localUnitedFrontOrEthnicDept =>
    f.overallCoordination.and (f.localOrganizationAndImplementation.and f.supervisionOfImplementation)

@[legal_model] def art41P2Model : LegalModel (Art41P2Facts → FactStatus) :=
  art41Tiers.withExpected evalArt41P2
    (conclusion := "中央层面核验统筹协调与督促落实两项；地方各级须同时核验协调推动、组织实施与督促落实三项。")

/-- 全称性质：第41条第2款中央与地方统战/民族工作部门分级履职三值完整刻画。 -/
theorem art41_p2_tier_duties_iff (f : Art41P2Facts) :
    (f.tier = .centralUnitedFrontOrEthnicDept →
      (art41P2Model.expected f = .established ↔
        f.overallCoordination = .established ∧ f.supervisionOfImplementation = .established) ∧
      (art41P2Model.expected f = .negated ↔
        f.overallCoordination = .negated ∨ f.supervisionOfImplementation = .negated)) ∧
    (f.tier = .localUnitedFrontOrEthnicDept →
      (art41P2Model.expected f = .established ↔
        f.overallCoordination = .established ∧
        f.localOrganizationAndImplementation = .established ∧
        f.supervisionOfImplementation = .established) ∧
      (art41P2Model.expected f = .negated ↔
        f.overallCoordination = .negated ∨
        f.localOrganizationAndImplementation = .negated ∨
        f.supervisionOfImplementation = .negated)) := by
  cases f with
  | mk t oc oi sup =>
    cases t <;> simp [art41P2Model, evalArt41P2, art41Tiers, LegalModel.withExpected,
      FactStatus.and_eq_established_iff, factAnd_eq_negated_iff]

/-! ## 第42条：国家机关内部及时制止义务与公职人员模范带头作用 -/

/-- 第42条第1款明列的两级机关部门范围。 -/
@[legal_model, legal_non_action] inductive Art42OrganScope where
  | centralAndStateOrganDept
  | localOrganDept
  deriving DecidableEq, Repr

@[legal_model] def art42Scopes : LegalModel (List Art42OrganScope) :=
  ethnicUnityFamily.literalModel .enacted2026 42 "1"
    "中央和国家机关各部门、地方各机关各部门在各自职责范围内开展铸牢中华民族共同体意识、促进民族团结进步工作。各机关对在本单位内发生的破坏民族团结进步的行为应当及时予以制止。"
    "第42条第1款规定中央和国家机关各部门及地方各机关各部门在职责范围内开展工作，且各机关对本单位内发生的破坏民族团结进步行为应当及时制止。"
    "与第42条第2款公职人员在履行职责和日常生活中发挥模范带头作用衔接；机关未履行义务的法律责任见第57条。"
    [.centralAndStateOrganDept, .localOrganDept]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 42 "2"
        "公职人员在履行职责和日常生活中，应当发挥铸牢中华民族共同体意识、促进民族团结进步的模范带头作用。")
      "第42条第2款规定公职人员在履行职责和日常生活中的模范带头义务。"])
    (externalFacts := ["是否属于国家机关部门、职责范围内工作开展情况、本单位内是否发生破坏行为及是否及时制止。"])

@[legal_model] def art42ScopesMapping : LegalModel.EnumerationMapping art42Scopes :=
  art42Scopes.mapAtoms
    [("中央和国家机关各部门", .centralAndStateOrganDept),
     ("地方各机关各部门", .localOrganDept)]

/-- 第42条第1款后句机关内部及时制止义务条款标识。 -/
@[legal_model, legal_non_action] inductive Art42InUnitStopDuty where
  | timelyStopInUnitDestructiveAct
  deriving DecidableEq, Repr

@[legal_model] def art42StopClause : LegalModel (List Art42InUnitStopDuty) :=
  art42Scopes.withExpected [.timelyStopInUnitDestructiveAct]
    (conclusion := "第42条第1款后句规定各机关对在本单位内发生的破坏民族团结进步行为负有及时制止义务。")

@[legal_model] def art42StopMapping : LegalModel.EnumerationMapping art42StopClause :=
  art42StopClause.mapSingle "各机关对在本单位内发生的破坏民族团结进步的行为应当及时予以制止"

/-- 第42条第1款机关内部制止义务评估输入。 -/
@[legal_model] structure Art42P1Facts where
  organScope : Art42OrganScope
  carriesOutWorkInMandate : FactStatus
  inUnitDestructiveActOccurred : FactStatus
  timelyStoppedInUnitAct : FactStatus

/-- 判定国家机关是否符合第42条第1款：开展职责内工作，且当本单位内发生破坏行为时须及时制止；未发生破坏行为时不触发制止义务。 -/
@[legal_model] def evalArt42P1 (f : Art42P1Facts) : FactStatus :=
  let stopCompliance :=
    match f.inUnitDestructiveActOccurred with
    | .established => f.timelyStoppedInUnitAct
    | .negated => .established
    | .undetermined => .undetermined
  f.carriesOutWorkInMandate.and stopCompliance

@[legal_model] def art42P1Model : LegalModel (Art42P1Facts → FactStatus) :=
  art42Scopes.withExpected evalArt42P1
    (conclusion := "各机关须在职责范围内开展工作，且在本单位内发生破坏行为时及时予以制止；未查明是否发生本单位内破坏行为时保留未决。")

/-- 全称性质：第42条第1款机关内部及时制止义务全分支三值完整刻画。 -/
theorem art42_in_unit_stop_iff (f : Art42P1Facts) :
    (art42P1Model.expected f = .established ↔
      f.carriesOutWorkInMandate = .established ∧
      (f.inUnitDestructiveActOccurred = .negated ∨
        (f.inUnitDestructiveActOccurred = .established ∧ f.timelyStoppedInUnitAct = .established))) ∧
    (art42P1Model.expected f = .negated ↔
      f.carriesOutWorkInMandate = .negated ∨
      (f.inUnitDestructiveActOccurred = .established ∧ f.timelyStoppedInUnitAct = .negated)) := by
  cases f with
  | mk s w a t =>
    cases w <;> cases a <;> cases t <;>
      simp [art42P1Model, evalArt42P1, art42Scopes, LegalModel.withExpected, FactStatus.and]

/-! ## 第43条：各级人大与县级以上人大常委会法定职权落实 -/

/-- 第43条明列的两类国家权力机关主体。 -/
@[legal_model, legal_non_action] inductive Art43CongressBody where
  | peoplesCongress
  | standingCommittee
  deriving DecidableEq, Repr

@[legal_model] def art43Bodies : LegalModel (List Art43CongressBody) :=
  ethnicUnityFamily.literalModel .enacted2026 43 "1"
    "各级人民代表大会和县级以上人民代表大会常务委员会依照法定职权，在各项工作中落实铸牢中华民族共同体意识、推进中华民族共同体建设的要求。"
    "第43条涵盖各级人民代表大会（含乡级）以及县级以上人民代表大会常务委员会（乡级人大依法不设常委会）。"
    "仅刻画两类人大机关主体层级边界及法定职权落实要件。"
    [.peoplesCongress, .standingCommittee]
    (externalFacts := ["机关类型、行政层级、是否依照法定职权在各项工作中落实要求。"])

@[legal_model] def art43BodiesMapping : LegalModel.EnumerationMapping art43Bodies :=
  art43Bodies.mapAtoms
    [("各级人民代表大会", .peoplesCongress),
     ("县级以上人民代表大会常务委员会", .standingCommittee)]

/-- 第43条核验输入。 -/
@[legal_model] structure Art43Facts where
  body : Art43CongressBody
  isNationalLevel : FactStatus
  localLevel : Option Level
  implementsWithinStatutoryPowers : FactStatus

/-- 判定权力机关主体是否符合第43条层级边界并依法落实要求：各级人民代表大会（无论全国或地方、不以地方层级已查明为前提）均直接适用；常务委员会仅含全国与县级以上地方。 -/
@[legal_model] def evalArt43 (f : Art43Facts) : FactStatus :=
  match f.body with
  | .peoplesCongress => f.implementsWithinStatutoryPowers
  | .standingCommittee =>
    match f.isNationalLevel.or (atLeastCounty f.localLevel) with
    | .established => f.implementsWithinStatutoryPowers
    | .negated | .undetermined => .undetermined

@[legal_model] def art43Model : LegalModel (Art43Facts → FactStatus) :=
  art43Bodies.withExpected evalArt43
    (conclusion := "各级人民代表大会（含乡级及地方层级未单列情形）均直接适用第43条；乡级人大依法不设常委会，常委会路径严格限定于全国或县级以上。")

/-- 宪法层级边界定理：各级人民代表大会（含乡级及层级未明地方人大）直接返回履职状态；常委会路径区分乡级未决与县级以上适用。 -/
theorem art43_township_congress_vs_standing_committee (imp : FactStatus) :
    art43Model.expected ⟨.peoplesCongress, .negated, some .belowCounty, imp⟩ = imp ∧
    art43Model.expected ⟨.peoplesCongress, .negated, none, imp⟩ = imp ∧
    art43Model.expected ⟨.standingCommittee, .negated, some .belowCounty, imp⟩ = .undetermined ∧
    art43Model.expected ⟨.standingCommittee, .negated, some .county, imp⟩ = imp := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- 全称性质：第43条两类权力机关主体在任意层级资料下的完整三值刻画（各级人大全值等式，常委会按全国或县级以上门槛双向充要刻画）。 -/
theorem art43_body_tier_iff (f : Art43Facts) :
    (f.body = .peoplesCongress → art43Model.expected f = f.implementsWithinStatutoryPowers) ∧
    (f.body = .standingCommittee →
      (art43Model.expected f = .established ↔
        (f.isNationalLevel = .established ∨
          f.localLevel = some .county ∨ f.localLevel = some .aboveCounty) ∧
        f.implementsWithinStatutoryPowers = .established) ∧
      (art43Model.expected f = .negated ↔
        (f.isNationalLevel = .established ∨
          f.localLevel = some .county ∨ f.localLevel = some .aboveCounty) ∧
        f.implementsWithinStatutoryPowers = .negated) ∧
      (f.isNationalLevel ≠ .established →
        f.localLevel ≠ some .county →
        f.localLevel ≠ some .aboveCounty →
        art43Model.expected f = .undetermined)) := by
  cases f with
  | mk b nat lvl imp =>
    cases b with
    | peoplesCongress =>
      constructor
      · intro _; rfl
      · intro h; cases h
    | standingCommittee =>
      constructor
      · intro h; cases h
      · intro _
        cases nat <;> cases lvl with
        | none =>
          cases imp <;> simp [art43Model, evalArt43, atLeastCounty, art43Bodies,
            LegalModel.withExpected, FactStatus.or]
        | some lv =>
          cases lv <;> cases imp <;> simp [art43Model, evalArt43, atLeastCounty, art43Bodies,
            LegalModel.withExpected, FactStatus.or]

/-! ## 第44条：十类明列群团组织及其他群团组织 -/

/-- 第44条明列的十类群团组织及“其他群团组织”开放兜底。 -/
@[legal_model, legal_non_action] inductive Art44MassOrg where
  | tradeUnion
  | communistYouthLeague
  | womensFederation
  | federationOfIndustryAndCommerce
  | federationOfLiteraryAndArtCircles
  | writersAssociation
  | associationForScienceAndTech
  | federationOfReturnedOverseasChinese
  | federationOfTaiwanCompatriots
  | disabledPersonsFederation
  | otherMassOrg
  deriving DecidableEq, Repr

@[legal_model] def art44Orgs : LegalModel (List Art44MassOrg) :=
  ethnicUnityFamily.literalModel .enacted2026 44 "1"
    "工会、共产主义青年团、妇女联合会、工商业联合会、文学艺术界联合会、作家协会、科学技术协会、归国华侨联合会、台湾同胞联谊会、残疾人联合会和其他群团组织，应当发挥各自优势，面向所联系的领域开展铸牢中华民族共同体意识工作，团结所联系的群体为中华民族共同体建设贡献力量。"
    "第44条明列工会、共青团、妇联、工商联、文联、作协、科协、侨联、台联、残联十类群团组织及“其他群团组织”，要求发挥各自优势面向所联系领域开展工作。"
    "仅核验群团组织类别及其面向所联系领域和群体的两项履行要件。"
    [.tradeUnion, .communistYouthLeague, .womensFederation, .federationOfIndustryAndCommerce,
      .federationOfLiteraryAndArtCircles, .writersAssociation, .associationForScienceAndTech,
      .federationOfReturnedOverseasChinese, .federationOfTaiwanCompatriots,
      .disabledPersonsFederation, .otherMassOrg]
    (externalFacts := ["主体所属群团组织类别、是否面向所联系领域开展工作并团结所联系群体贡献力量。"])

@[legal_model] def art44OrgsMapping : LegalModel.EnumerationMapping art44Orgs :=
  art44Orgs.mapAtoms
    [("工会", .tradeUnion),
     ("共产主义青年团", .communistYouthLeague),
     ("妇女联合会", .womensFederation),
     ("工商业联合会", .federationOfIndustryAndCommerce),
     ("文学艺术界联合会", .federationOfLiteraryAndArtCircles),
     ("作家协会", .writersAssociation),
     ("科学技术协会", .associationForScienceAndTech),
     ("归国华侨联合会", .federationOfReturnedOverseasChinese),
     ("台湾同胞联谊会", .federationOfTaiwanCompatriots),
     ("残疾人联合会", .disabledPersonsFederation),
     ("其他群团组织", .otherMassOrg)]

/-- 第44条群团组织履职评估输入。 -/
@[legal_model] structure Art44Facts where
  isMassOrg : FactStatus
  orgKind : Art44MassOrg
  conductsWorkInLinkedField : FactStatus
  unitesLinkedGroup : FactStatus

/-- 判定群团组织是否履行第44条两项义务。 -/
@[legal_model] def evalArt44 (f : Art44Facts) : FactStatus :=
  match f.isMassOrg with
  | .established => f.conductsWorkInLinkedField.and f.unitesLinkedGroup
  | .negated | .undetermined => .undetermined

@[legal_model] def art44Model : LegalModel (Art44Facts → FactStatus) :=
  art44Orgs.withExpected evalArt44
    (conclusion := "群团组织须同时面向所联系领域开展工作并团结所联系群体贡献力量。")

/-- 全称性质：群团组织履行第44条义务的三值完整刻画。 -/
theorem art44_mass_org_duty_iff (f : Art44Facts) :
    (art44Model.expected f = .established ↔
      f.isMassOrg = .established ∧
      f.conductsWorkInLinkedField = .established ∧
      f.unitesLinkedGroup = .established) ∧
    (art44Model.expected f = .negated ↔
      f.isMassOrg = .established ∧
      (f.conductsWorkInLinkedField = .negated ∨ f.unitesLinkedGroup = .negated)) := by
  cases f with
  | mk m k c u =>
    cases m <;> cases c <;> cases u <;>
      simp [art44Model, evalArt44, art44Orgs, LegalModel.withExpected, FactStatus.and]

/-! ## 第45条：企业事业组织与社会组织义务（含第2款载体析取规则） -/

/-- 第45条第2款明列的四类社会组织及开放兜底。 -/
@[legal_model, legal_non_action] inductive Art45SocialOrgKind where
  | industryAssociation
  | chamberOfCommerce
  | academicSociety
  | foundation
  | otherSocialOrg
  deriving DecidableEq, Repr

/-- 第45条第2款明列的社会组织可体现铸牢中华民族共同体意识要求的三类规范载体（原文用“或者”连接）。 -/
@[legal_model, legal_non_action] inductive Art45NormCarrier where
  | selfDisciplineRules
  | professionalEthicsCode
  | organizationCharter
  deriving DecidableEq, Repr

@[legal_model] def art45SocialOrgs : LegalModel (List Art45SocialOrgKind) :=
  ethnicUnityFamily.literalModel .enacted2026 45 "2"
    "行业协会、商会、学会和基金会等社会组织，应当将铸牢中华民族共同体意识的要求，体现在行业自律规范、职业道德准则或者组织章程中，结合业务工作促进民族团结进步。"
    "第45条第2款明列行业协会、商会、学会、基金会等社会组织，要求将铸牢中华民族共同体意识体现在行业自律规范、职业道德准则或者组织章程三类载体之一以上，并结合业务工作促进民族团结进步。"
    "联动第1款企业事业组织遵守社会公德、履行社会责任并融入业务培训和文化建设的职责。"
    [.industryAssociation, .chamberOfCommerce, .academicSociety, .foundation, .otherSocialOrg]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 45 "1"
        "企业事业组织应当遵守社会公德，履行社会责任，将铸牢中华民族共同体意识的要求融入业务培训、文化建设等活动中，促进民族团结进步。")
      "第45条第1款规定企业事业组织的社会公德、社会责任与业务培训、文化建设融入义务。"])
    (externalFacts := ["是否属于社会组织、是否在三类规范载体之一中体现要求及是否结合业务工作促进民族团结进步。"])

@[legal_model] def art45SocialOrgsMapping : LegalModel.EnumerationMapping art45SocialOrgs :=
  art45SocialOrgs.mapAtoms
    [("行业协会", .industryAssociation),
     ("商会", .chamberOfCommerce),
     ("学会", .academicSociety),
     ("基金会", .foundation),
     ("等社会组织", .otherSocialOrg)]

@[legal_model] def art45Carriers : LegalModel (List Art45NormCarrier) :=
  art45SocialOrgs.withExpected [.selfDisciplineRules, .professionalEthicsCode, .organizationCharter]
    (conclusion := "原文以“或者”连接行业自律规范、职业道德准则、组织章程三类载体，纳入其一即满足载体体现要件。")

@[legal_model] def art45CarriersMapping : LegalModel.EnumerationMapping art45Carriers :=
  art45Carriers.mapAtoms
    [("行业自律规范", .selfDisciplineRules),
     ("职业道德准则", .professionalEthicsCode),
     ("组织章程", .organizationCharter)]

/-- 第45条第2款社会组织评估输入。 -/
@[legal_model] structure Art45P2Facts where
  isSocialOrg : FactStatus
  orgKind : Art45SocialOrgKind
  reflectedInCarrier : Art45NormCarrier → FactStatus
  promotesViaBusinessWork : FactStatus

/-- 判定社会组织是否符合第45条第2款：三类规范载体满足其一（析取）且结合业务工作促进民族团结进步（合取）。 -/
@[legal_model] def evalArt45P2 (f : Art45P2Facts) : FactStatus :=
  match f.isSocialOrg with
  | .established =>
    (factAny (art45Carriers.expected.map f.reflectedInCarrier)).and f.promotesViaBusinessWork
  | .negated | .undetermined => .undetermined

@[legal_model] def art45P2Model : LegalModel (Art45P2Facts → FactStatus) :=
  art45SocialOrgs.withExpected evalArt45P2
    (conclusion := "三类规范载体（行业自律规范、职业道德准则、组织章程）为析取关系，任一纳入并结合业务工作促进民族团结进步即满足第45条第2款。")

/-- 全称性质：社会组织履行第45条第2款的三值完整刻画（载体析取 + 业务工作合取）。 -/
theorem art45_p2_social_org_iff (f : Art45P2Facts) :
    (art45P2Model.expected f = .established ↔
      f.isSocialOrg = .established ∧
      (f.reflectedInCarrier .selfDisciplineRules = .established ∨
        f.reflectedInCarrier .professionalEthicsCode = .established ∨
        f.reflectedInCarrier .organizationCharter = .established) ∧
      f.promotesViaBusinessWork = .established) ∧
    (art45P2Model.expected f = .negated ↔
      f.isSocialOrg = .established ∧
      ((f.reflectedInCarrier .selfDisciplineRules = .negated ∧
        f.reflectedInCarrier .professionalEthicsCode = .negated ∧
        f.reflectedInCarrier .organizationCharter = .negated) ∨
        f.promotesViaBusinessWork = .negated)) := by
  constructor
  · change (match f.isSocialOrg with
      | .established =>
        (factAny (art45Carriers.expected.map f.reflectedInCarrier)).and f.promotesViaBusinessWork
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isSocialOrg with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff]
      change (factAny [f.reflectedInCarrier .selfDisciplineRules,
        f.reflectedInCarrier .professionalEthicsCode,
        f.reflectedInCarrier .organizationCharter] = .established ∧
        f.promotesViaBusinessWork = .established) ↔ _
      rw [factAny_eq_established_iff]
      simp [eq_comm]
  · change (match f.isSocialOrg with
      | .established =>
        (factAny (art45Carriers.expected.map f.reflectedInCarrier)).and f.promotesViaBusinessWork
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isSocialOrg with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff]
      change (factAny [f.reflectedInCarrier .selfDisciplineRules,
        f.reflectedInCarrier .professionalEthicsCode,
        f.reflectedInCarrier .organizationCharter] = .negated ∨
        f.promotesViaBusinessWork = .negated) ↔ _
      rw [factAny_eq_negated_iff]
      simp

/-! ## 第46条：宗教团体、宗教院校与宗教活动场所义务 -/

/-- 第46条明列的三类宗教领域主体。 -/
@[legal_model, legal_non_action] inductive Art46ReligiousBody where
  | religiousGroup
  | religiousSchool
  | religiousVenue
  deriving DecidableEq, Repr

@[legal_model] def art46Bodies : LegalModel (List Art46ReligiousBody) :=
  ethnicUnityFamily.literalModel .enacted2026 46 "1"
    "宗教团体、宗教院校和宗教活动场所，应当开展铸牢中华民族共同体意识宣传教育，坚持我国宗教中国化方向，引导宗教与社会主义社会相适应，引导宗教教职人员、信教群众弘扬爱国主义传统，促进民族和睦、宗教和顺、社会和谐。"
    "第46条对宗教团体、宗教院校、宗教活动场所三类主体规定宣传教育、坚持我国宗教中国化方向、引导与社会主义社会相适应及引导弘扬爱国主义传统四项累计职责。"
    "仅刻画第46条三类主体法定职责构成，宗教事务具体行政许可与监管另见《宗教事务条例》。"
    [.religiousGroup, .religiousSchool, .religiousVenue]
    (externalFacts := ["是否属于三类宗教主体及四项义务履行情况。"])

@[legal_model] def art46BodiesMapping : LegalModel.EnumerationMapping art46Bodies :=
  art46Bodies.mapAtoms
    [("宗教团体", .religiousGroup),
     ("宗教院校", .religiousSchool),
     ("宗教活动场所", .religiousVenue)]

/-- 第46条核验输入。 -/
@[legal_model] structure Art46Facts where
  isReligiousBody : FactStatus
  bodyKind : Art46ReligiousBody
  conductsCommunityEducation : FactStatus
  upholdsSinicizationDirection : FactStatus
  guidesAdaptationToSocialistSociety : FactStatus
  guidesPatriotismTradition : FactStatus

/-- 判定宗教团体、宗教院校或宗教活动场所是否全面履行第46条四项义务。 -/
@[legal_model] def evalArt46 (f : Art46Facts) : FactStatus :=
  match f.isReligiousBody with
  | .established =>
    f.conductsCommunityEducation.and
      (f.upholdsSinicizationDirection.and
        (f.guidesAdaptationToSocialistSociety.and f.guidesPatriotismTradition))
  | .negated | .undetermined => .undetermined

@[legal_model] def art46Model : LegalModel (Art46Facts → FactStatus) :=
  art46Bodies.withExpected evalArt46
    (conclusion := "三类宗教主体须同时履行宣传教育、坚持我国宗教中国化方向、引导与社会主义社会相适应及引导弘扬爱国主义传统四项义务。")

/-- 全称性质：第46条宗教主体履职三值完整刻画。 -/
theorem art46_religious_body_iff (f : Art46Facts) :
    (art46Model.expected f = .established ↔
      f.isReligiousBody = .established ∧
      f.conductsCommunityEducation = .established ∧
      f.upholdsSinicizationDirection = .established ∧
      f.guidesAdaptationToSocialistSociety = .established ∧
      f.guidesPatriotismTradition = .established) ∧
    (art46Model.expected f = .negated ↔
      f.isReligiousBody = .established ∧
      (f.conductsCommunityEducation = .negated ∨
        f.upholdsSinicizationDirection = .negated ∨
        f.guidesAdaptationToSocialistSociety = .negated ∨
        f.guidesPatriotismTradition = .negated)) := by
  constructor
  · change (match f.isReligiousBody with
      | .established =>
        f.conductsCommunityEducation.and
          (f.upholdsSinicizationDirection.and
            (f.guidesAdaptationToSocialistSociety.and f.guidesPatriotismTradition))
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isReligiousBody <;> simp [FactStatus.and_eq_established_iff]
  · change (match f.isReligiousBody with
      | .established =>
        f.conductsCommunityEducation.and
          (f.upholdsSinicizationDirection.and
            (f.guidesAdaptationToSocialistSociety.and f.guidesPatriotismTradition))
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isReligiousBody <;> simp [factAnd_eq_negated_iff]

/-! ## 第47条：基层人民政府指导支持与居委会、村委会公约融入 -/

/-- 第47条明列的基层群众性自治组织两类主体。 -/
@[legal_model, legal_non_action] inductive Art47GrassrootsCommittee where
  | residentsCommittee
  | villagersCommittee
  deriving DecidableEq, Repr

@[legal_model] def art47Committees : LegalModel (List Art47GrassrootsCommittee) :=
  ethnicUnityFamily.literalModel .enacted2026 47 "1"
    "基层人民政府应当对居民委员会、村民委员会开展铸牢中华民族共同体意识工作给予指导、支持和帮助。"
    "第47条第1款限定由基层人民政府对居民委员会、村民委员会给予指导、支持和帮助；第2款规定居委会、村委会推动在居民公约、村规民约中体现要求并支持引导各族群众。"
    "明确区分基层人民政府与县级以上人民政府的层级职责边界。"
    [.residentsCommittee, .villagersCommittee]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 47 "2"
        "居民委员会、村民委员会应当推动在居民公约、村规民约中体现铸牢中华民族共同体意识的要求，支持和引导各族群众增进团结、互相尊重、互相帮助，促进共同进步。")
      "第47条第2款规定居委会、村委会的义务系“推动”在居民公约、村规民约中体现有关要求及支持引导群众（公约最终制定修改权归居民会议、村民会议，不以已获会议采纳结果作为居委会/村委会履职唯一判据）。"])
    (externalFacts := ["是否为基层人民政府、是否提供指导支持帮助，居委会/村委会是否开展推动融入公约行为、公约最终是否已采纳体现（另记结果，不替代推动行为认定），以及群众引导情况。"])

@[legal_model] def art47CommitteesMapping : LegalModel.EnumerationMapping art47Committees :=
  art47Committees.mapAtoms
    [("居民委员会", .residentsCommittee),
     ("村民委员会", .villagersCommittee)]

/-- 复用宪法地方机关已登记的居民委员会与村民委员会法定组织类别。 -/
@[legal_model, legal_organization_use] def art47CommitteeOrgRefs :
    OrganizationReferences art47CommitteesMapping :=
  art47CommitteesMapping.orgRefs fun
    | .residentsCommittee => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.residentCommitteeType)
    | .villagersCommittee => some (.organizationType CnLaw.Semantics.Constitution.LocalOrgans.villageCommitteeType)

/-- 第47条双款评估输入：显式区分居委会/村委会的“推动行为”（`promotedPactInclusion`）与公约最终采纳结果（`pactAdoptionOutcome`）。 -/
@[legal_model] structure Art47Facts where
  isGrassrootsGovernment : FactStatus
  govGuidanceSupportHelp : FactStatus
  committeeKind : Art47GrassrootsCommittee
  promotedPactInclusion : FactStatus
  pactAdoptionOutcome : FactStatus
  guidesUnityAndMutualHelp : FactStatus

/-- 判定第47条第1款基层政府指导支持义务与第2款居委会/村委会推动融入公约及引导群众义务（第2款以推动行为为准，不因村民会议/居民会议尚未采纳而误判失职，亦不以既有公约早已写入替代本届推动行为）。 -/
@[legal_model] def evalArt47 (f : Art47Facts) : FactStatus × FactStatus :=
  let p1 :=
    match f.isGrassrootsGovernment with
    | .established => f.govGuidanceSupportHelp
    | .negated | .undetermined => .undetermined
  let p2 := f.promotedPactInclusion.and f.guidesUnityAndMutualHelp
  (p1, p2)

@[legal_model] def art47Model : LegalModel (Art47Facts → FactStatus × FactStatus) :=
  art47Committees.withExpected evalArt47
    (conclusion := "第1款仅对基层人民政府核验指导、支持和帮助义务；第2款对居委会、村委会核验“推动”公约体现有关要求的行为与支持引导群众两项义务，公约最终采纳结果另记而不替代推动行为判断。")

/-- 全称性质：第47条基层政府义务与居委会/村委会推动义务双输出三值完整刻画，并明证在群众引导已履行时第2款结果仅取决于推动证据而不受公约采纳结果干扰。 -/
theorem art47_grassroots_iff (f : Art47Facts) :
    ((art47Model.expected f).1 = .established ↔
      f.isGrassrootsGovernment = .established ∧ f.govGuidanceSupportHelp = .established) ∧
    ((art47Model.expected f).1 = .negated ↔
      f.isGrassrootsGovernment = .established ∧ f.govGuidanceSupportHelp = .negated) ∧
    ((art47Model.expected f).2 = .established ↔
      f.promotedPactInclusion = .established ∧ f.guidesUnityAndMutualHelp = .established) ∧
    ((art47Model.expected f).2 = .negated ↔
      f.promotedPactInclusion = .negated ∨ f.guidesUnityAndMutualHelp = .negated) ∧
    (f.guidesUnityAndMutualHelp = .established →
      (art47Model.expected f).2 = f.promotedPactInclusion) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · change (match f.isGrassrootsGovernment with
      | .established => f.govGuidanceSupportHelp
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isGrassrootsGovernment <;> simp
  · change (match f.isGrassrootsGovernment with
      | .established => f.govGuidanceSupportHelp
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isGrassrootsGovernment <;> simp
  · change f.promotedPactInclusion.and f.guidesUnityAndMutualHelp = .established ↔ _
    exact FactStatus.and_eq_established_iff _ _
  · change f.promotedPactInclusion.and f.guidesUnityAndMutualHelp = .negated ↔ _
    exact factAnd_eq_negated_iff _ _
  · intro hg
    change f.promotedPactInclusion.and f.guidesUnityAndMutualHelp = f.promotedPactInclusion
    rw [hg]
    exact FactStatus.and_established _

/-! ## 第48条：军队结合国防活动保障中华民族共同体建设 -/

/-- 第48条明列军队的四项核心任务环节。 -/
@[legal_model, legal_non_action] inductive Art48MilitaryTask where
  | defenseLinkedEducation
  | resourceBackedSafeguard
  | militaryGovCivilianUnity
  | nationalUnityAndSecurity
  deriving DecidableEq, Repr

@[legal_model] def art48Tasks : LegalModel (List Art48MilitaryTask) :=
  ethnicUnityFamily.literalModel .enacted2026 48 "1"
    "军队依照本法和有关法律规定，结合国防活动开展铸牢中华民族共同体意识宣传教育，充分利用自身资源保障中华民族共同体建设，巩固和发展军政军民团结，维护国家统一和安全。"
    "第48条规定军队依照本法和有关法律规定，统筹履行国防活动宣传教育、资源保障、军政军民团结与维护国家统一安全四项任务。"
    "义务主体限定为军队；具体国防活动和军事法规衔接另依国防法等法律确定。"
    [.defenseLinkedEducation, .resourceBackedSafeguard,
      .militaryGovCivilianUnity, .nationalUnityAndSecurity]
    (externalFacts := ["主体是否为军队及四项法定任务履行情况。"])

@[legal_model] def art48TasksMapping : LegalModel.EnumerationMapping art48Tasks :=
  art48Tasks.mapAtoms
    [("结合国防活动开展铸牢中华民族共同体意识宣传教育", .defenseLinkedEducation),
     ("充分利用自身资源保障中华民族共同体建设", .resourceBackedSafeguard),
     ("巩固和发展军政军民团结", .militaryGovCivilianUnity),
     ("维护国家统一和安全", .nationalUnityAndSecurity)]

/-- 第48条评估输入。 -/
@[legal_model] structure Art48Facts where
  isMilitary : FactStatus
  taskPerformed : Art48MilitaryTask → FactStatus

/-- 判定军队是否全面履行第48条四项法定任务。 -/
@[legal_model] def evalArt48 (f : Art48Facts) : FactStatus :=
  match f.isMilitary with
  | .established => FactStatus.all (art48Tasks.expected.map f.taskPerformed)
  | .negated | .undetermined => .undetermined

@[legal_model] def art48Model : LegalModel (Art48Facts → FactStatus) :=
  art48Tasks.withExpected evalArt48
    (conclusion := "军队须全面履行结合国防活动宣传教育、利用资源保障建设、巩固军政军民团结与维护国家统一安全四项任务。")

/-- 全称性质：第48条军队任务履行的三值完整刻画。 -/
theorem art48_military_tasks_iff (f : Art48Facts) :
    (art48Model.expected f = .established ↔
      f.isMilitary = .established ∧
      (∀ t : Art48MilitaryTask, f.taskPerformed t = .established)) ∧
    (art48Model.expected f = .negated ↔
      f.isMilitary = .established ∧
      (∃ t : Art48MilitaryTask, f.taskPerformed t = .negated)) := by
  constructor
  · change (match f.isMilitary with
      | .established => FactStatus.all (art48Tasks.expected.map f.taskPerformed)
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isMilitary with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.all_eq_established_iff, art48Tasks,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · intro hall t; exact hall (f.taskPerformed t) (List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩)
      · intro hall x hx; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact hall t
  · change (match f.isMilitary with
      | .established => FactStatus.all (art48Tasks.expected.map f.taskPerformed)
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isMilitary with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAll_eq_negated_iff, art48Tasks,
        Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨t, _, rfl⟩; exact ⟨t, hxn⟩
      · rintro ⟨t, ht⟩; exact ⟨f.taskPerformed t, List.mem_map.mpr ⟨t, by cases t <;> decide, rfl⟩, ht⟩

/-! ## 第49条：干部全过程管理与民族地区人才培养交流 -/

/-- 第49条第1款明列贯穿铸牢中华民族共同体意识要求的干部管理四环节。 -/
@[legal_model, legal_non_action] inductive Art49CadreStage where
  | cultivation
  | selection
  | deployment
  | management
  deriving DecidableEq, Repr

@[legal_model] def art49Stages : LegalModel (List Art49CadreStage) :=
  ethnicUnityFamily.literalModel .enacted2026 49 "1"
    "国家将铸牢中华民族共同体意识的要求贯穿干部的培养、选拔、使用和管理全过程，加强民族地区干部队伍建设，重视培养和使用少数民族干部。"
    "第49条第1款要求将铸牢中华民族共同体意识贯穿干部培养、选拔、使用、管理全部四环节并重视培养使用少数民族干部；第2款支持专业技术和高技能人才培养及跨区域向民族地区基层流动。"
    "四环节为合取贯穿要求，缺一环节即不符合全过程贯穿。"
    [.cultivation, .selection, .deployment, .management]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 49 "2"
        "国家支持民族地区专业技术人才和高技能人才的培养，推动民族地区之间、民族地区与其他地区之间的干部和人才交流，引导干部和人才向民族地区基层流动。")
      "第49条第2款规定专业技术与高技能人才培养、跨区域干部人才交流及向民族地区基层流动。"])
    (externalFacts := ["四个干部管理环节是否均贯穿要求、是否重视培养使用少数民族干部及人才交流流动情况。"])

@[legal_model] def art49StagesMapping : LegalModel.EnumerationMapping art49Stages :=
  art49Stages.mapAtoms
    [("培养", .cultivation),
     ("选拔", .selection),
     ("使用", .deployment),
     ("管理", .management)]

/-- 第49条双款评估输入。 -/
@[legal_model] structure Art49Facts where
  stageIntegrated : Art49CadreStage → FactStatus
  valuesMinorityCadres : FactStatus
  talentCultivationAndGrassrootsFlow : FactStatus

/-- 判定第49条干部全过程管理与民族地区人才交流支持是否齐备。 -/
@[legal_model] def evalArt49 (f : Art49Facts) : FactStatus :=
  (FactStatus.all (art49Stages.expected.map f.stageIntegrated)).and
    (f.valuesMinorityCadres.and f.talentCultivationAndGrassrootsFlow)

@[legal_model] def art49Model : LegalModel (Art49Facts → FactStatus) :=
  art49Stages.withExpected evalArt49
    (conclusion := "干部培养、选拔、使用、管理四环节须全过程贯穿要求，并统筹少数民族干部培养使用与人才跨区域基层流动。")

/-- 全称性质：第49条干部与人才保障机制三值完整刻画。 -/
theorem art49_cadre_talent_iff (f : Art49Facts) :
    (art49Model.expected f = .established ↔
      (∀ s : Art49CadreStage, f.stageIntegrated s = .established) ∧
      f.valuesMinorityCadres = .established ∧
      f.talentCultivationAndGrassrootsFlow = .established) ∧
    (art49Model.expected f = .negated ↔
      (∃ s : Art49CadreStage, f.stageIntegrated s = .negated) ∨
      f.valuesMinorityCadres = .negated ∨
      f.talentCultivationAndGrassrootsFlow = .negated) := by
  constructor
  · change evalArt49 f = .established ↔ _
    simp only [evalArt49, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
      art49Stages, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨hall, hm, ht⟩
      refine ⟨fun s => hall (f.stageIntegrated s) (List.mem_map.mpr ⟨s, ?_, rfl⟩), hm, ht⟩
      cases s <;> decide
    · rintro ⟨hall, hm, ht⟩
      refine ⟨fun x hx => ?_, hm, ht⟩
      rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
      exact hall s
  · change evalArt49 f = .negated ↔ _
    simp only [evalArt49, factAnd_eq_negated_iff, factAll_eq_negated_iff,
      art49Stages, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (⟨x, hx, hxn⟩ | hm | ht)
      · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inl ⟨s, hxn⟩
      · exact Or.inr (Or.inl hm)
      · exact Or.inr (Or.inr ht)
    · rintro (⟨s, hs⟩ | hm | ht)
      · refine Or.inl ⟨f.stageIntegrated s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
        cases s <;> decide
      · exact Or.inr (Or.inl hm)
      · exact Or.inr (Or.inr ht)

/-! ## 第51条：纳入共建共治共享社会治理机制 -/

/-- 第51条明列的提升民族事务社会治理效能三项支撑要素。 -/
@[legal_model, legal_non_action] inductive Art51GovernanceElement where
  | coConstructionCoGovernanceSharing
  | organizationAndGrassrootsCapacity
  | technologySupport
  deriving DecidableEq, Repr

@[legal_model] def art51Elements : LegalModel (List Art51GovernanceElement) :=
  ethnicUnityFamily.literalModel .enacted2026 51 "1"
    "国家将民族事务纳入共建共治共享的社会治理机制，加强组织协调和基层治理力量，强化科技支撑，提升社会治理效能。"
    "第51条要求将民族事务纳入共建共治共享社会治理机制，加强组织协调和基层治理力量，并强化科技支撑。"
    "三项治理要素构成合取要求。"
    [.coConstructionCoGovernanceSharing, .organizationAndGrassrootsCapacity, .technologySupport]
    (externalFacts := ["是否纳入共建共治共享社会治理机制、加强组织协调和基层治理力量、强化科技支撑。"])

@[legal_model] def art51ElementsMapping : LegalModel.EnumerationMapping art51Elements :=
  art51Elements.mapAtoms
    [("共建共治共享的社会治理机制", .coConstructionCoGovernanceSharing),
     ("组织协调和基层治理力量", .organizationAndGrassrootsCapacity),
     ("科技支撑", .technologySupport)]

/-- 判定第51条三项社会治理支撑要素是否全面落实。 -/
@[legal_model] def evalArt51 (met : Art51GovernanceElement → FactStatus) : FactStatus :=
  FactStatus.all (art51Elements.expected.map met)

@[legal_model] def art51Model : LegalModel ((Art51GovernanceElement → FactStatus) → FactStatus) :=
  art51Elements.withExpected evalArt51
    (conclusion := "共建共治共享社会治理机制、组织协调与基层治理力量、科技支撑三项均须落实。")

/-- 全称性质：第51条社会治理机制落实的三值完整刻画。 -/
theorem art51_social_governance_iff (f : Art51GovernanceElement → FactStatus) :
    (art51Model.expected f = .established ↔ ∀ e : Art51GovernanceElement, f e = .established) ∧
    (art51Model.expected f = .negated ↔ ∃ e : Art51GovernanceElement, f e = .negated) := by
  constructor
  · change FactStatus.all (art51Elements.expected.map f) = .established ↔ _
    rw [FactStatus.all_eq_established_iff]
    simp only [art51Elements, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · intro h e; exact h (f e) (List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩)
    · intro h x hx; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact h e
  · change FactStatus.all (art51Elements.expected.map f) = .negated ↔ _
    rw [factAll_eq_negated_iff]
    simp only [art51Elements, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨x, hx, hxn⟩; rcases List.mem_map.mp hx with ⟨e, _, rfl⟩; exact ⟨e, hxn⟩
    · rintro ⟨e, he⟩; exact ⟨f e, List.mem_map.mpr ⟨e, by cases e <;> decide, rfl⟩, he⟩

/-! ## 第52条：重大事项请示报告与重大风险隐患五环节全链条防控 -/

/-- 第52条明列的民族领域重大风险隐患防控五环节。 -/
@[legal_model, legal_non_action] inductive Art52RiskStage where
  | screening
  | identification
  | assessment
  | earlyWarning
  | disposal
  deriving DecidableEq, Repr

@[legal_model] def art52Stages : LegalModel (List Art52RiskStage) :=
  ethnicUnityFamily.literalModel .enacted2026 52 "1"
    "国务院有关部门和地方各级人民政府应当贯彻总体国家安全观，健全民族领域重大事项请示报告制度，加强对民族领域重大风险隐患的排查、识别、评估、预警和处置，提升防范化解风险的能力，维护国家安全和社会稳定。"
    "第52条要求国务院有关部门和地方各级人民政府贯彻总体国家安全观、健全重大事项请示报告制度，并落实风险隐患排查、识别、评估、预警、处置五环节。"
    "主体包含地方各级人民政府（含基层人民政府）与国务院有关部门，不限于县级以上。"
    [.screening, .identification, .assessment, .earlyWarning, .disposal]
    (externalFacts := ["主体是否为国务院有关部门或地方各级人民政府、总体国家安全观与请示报告制度落实情况及五环节防控情况。"])

@[legal_model] def art52StagesMapping : LegalModel.EnumerationMapping art52Stages :=
  art52Stages.mapAtoms
    [("排查", .screening),
     ("识别", .identification),
     ("评估", .assessment),
     ("预警", .earlyWarning),
     ("处置", .disposal)]

/-- 第52条风险防控核验输入。 -/
@[legal_model] structure Art52Facts where
  isStateDeptOrLocalGov : FactStatus
  holisticSecurityAndReporting : FactStatus
  riskStageImplemented : Art52RiskStage → FactStatus

/-- 判定适格机关是否完整履行第52条总体国家安全观、请示报告及风险防控五环节职责。 -/
@[legal_model] def evalArt52 (f : Art52Facts) : FactStatus :=
  match f.isStateDeptOrLocalGov with
  | .established =>
    f.holisticSecurityAndReporting.and (FactStatus.all (art52Stages.expected.map f.riskStageImplemented))
  | .negated | .undetermined => .undetermined

@[legal_model] def art52Model : LegalModel (Art52Facts → FactStatus) :=
  art52Stages.withExpected evalArt52
    (conclusion := "国务院有关部门和地方各级人民政府须落实总体国家安全观、请示报告制度及排查识别评估预警处置全部五环节。")

/-- 全称性质：第52条民族领域重大风险隐患全链条防控履职三值完整刻画。 -/
theorem art52_risk_prevention_iff (f : Art52Facts) :
    (art52Model.expected f = .established ↔
      f.isStateDeptOrLocalGov = .established ∧
      f.holisticSecurityAndReporting = .established ∧
      (∀ s : Art52RiskStage, f.riskStageImplemented s = .established)) ∧
    (art52Model.expected f = .negated ↔
      f.isStateDeptOrLocalGov = .established ∧
      (f.holisticSecurityAndReporting = .negated ∨
        (∃ s : Art52RiskStage, f.riskStageImplemented s = .negated))) := by
  constructor
  · change (match f.isStateDeptOrLocalGov with
      | .established =>
        f.holisticSecurityAndReporting.and (FactStatus.all (art52Stages.expected.map f.riskStageImplemented))
      | .negated | .undetermined => .undetermined) = .established ↔ _
    cases h : f.isStateDeptOrLocalGov with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, FactStatus.and_eq_established_iff, FactStatus.all_eq_established_iff,
        art52Stages, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro ⟨hr, hall⟩
        refine ⟨hr, fun s => hall (f.riskStageImplemented s) (List.mem_map.mpr ⟨s, ?_, rfl⟩)⟩
        cases s <;> decide
      · rintro ⟨hr, hall⟩
        refine ⟨hr, fun x hx => ?_⟩
        rcases List.mem_map.mp hx with ⟨s, _, rfl⟩
        exact hall s
  · change (match f.isStateDeptOrLocalGov with
      | .established =>
        f.holisticSecurityAndReporting.and (FactStatus.all (art52Stages.expected.map f.riskStageImplemented))
      | .negated | .undetermined => .undetermined) = .negated ↔ _
    cases h : f.isStateDeptOrLocalGov with
    | negated => simp
    | undetermined => simp
    | established =>
      simp only [true_and, factAnd_eq_negated_iff, factAll_eq_negated_iff,
        art52Stages, Edition.Family.literalModel, LegalModel.literal]
      constructor
      · rintro (hr | ⟨x, hx, hxn⟩)
        · exact Or.inl hr
        · rcases List.mem_map.mp hx with ⟨s, _, rfl⟩; exact Or.inr ⟨s, hxn⟩
      · rintro (hr | ⟨s, hs⟩)
        · exact Or.inl hr
        · refine Or.inr ⟨f.riskStageImplemented s, List.mem_map.mpr ⟨s, ?_, rfl⟩, hs⟩
          cases s <;> decide

/-! ## 第53条：矛盾纠纷化解与禁止借民族事由故意引发或激化矛盾 -/

/-- 第53条后句明列禁止借以引发或激化矛盾的三类事由及“等为由”开放兜底。 -/
@[legal_model, legal_non_action] inductive Art53ConflictPretext where
  | ethnicIdentity
  | customsAndHabits
  | religiousBelief
  | otherPretext
  deriving DecidableEq, Repr

@[legal_model] def art53Pretexts : LegalModel (List Art53ConflictPretext) :=
  ethnicUnityFamily.literalModel .enacted2026 53 "1"
    "地方各级人民政府和有关机关应当加强矛盾纠纷预防和化解能力建设，发挥多元化纠纷解决机制的作用，准确认定纠纷的性质，依法处理和化解纠纷，维护民族团结。任何组织和个人不得以民族身份、风俗习惯、宗教信仰等为由，故意引发或者激化矛盾，扰乱公共秩序。"
    "第53条前句要求地方各级人民政府和有关机关准确认定纠纷性质并依法化解；后句禁止任何组织和个人以民族身份、风俗习惯、宗教信仰等为由故意引发或者激化矛盾、扰乱公共秩序。"
    "后句禁令须同时具备禁止事由、“故意引发或者激化矛盾”及“扰乱公共秩序”三组要件；具体处罚衔接第58条及治安管理处罚法。"
    [.ethnicIdentity, .customsAndHabits, .religiousBelief, .otherPretext]
    (externalFacts := ["是否存在所列事由、是否属于故意引发或者激化矛盾、是否扰乱公共秩序。"])

@[legal_model] def art53PretextsMapping : LegalModel.EnumerationMapping art53Pretexts :=
  art53Pretexts.mapAtoms
    [("民族身份", .ethnicIdentity),
     ("风俗习惯", .customsAndHabits),
     ("宗教信仰", .religiousBelief),
     ("等为由", .otherPretext)]

/-- 第53条前句地方各级人民政府和有关机关矛盾纠纷预防化解职责条款标识。 -/
@[legal_model, legal_non_action] inductive Art53ResolutionDuty where
  | diverseDisputeResolutionDuty
  deriving DecidableEq, Repr

@[legal_model] def art53ResolutionClause : LegalModel (List Art53ResolutionDuty) :=
  art53Pretexts.withExpected [.diverseDisputeResolutionDuty]
    (conclusion := "第53条前句规定地方各级人民政府和有关机关发挥多元化纠纷解决机制作用、准确认定纠纷性质并依法化解纠纷。")

@[legal_model] def art53ResolutionMapping : LegalModel.EnumerationMapping art53ResolutionClause :=
  art53ResolutionClause.mapSingle "地方各级人民政府和有关机关应当加强矛盾纠纷预防和化解能力建设，发挥多元化纠纷解决机制的作用，准确认定纠纷的性质，依法处理和化解纠纷，维护民族团结"

/-- 第53条矛盾纠纷化解与禁令评估输入。 -/
@[legal_model] structure Art53Facts where
  organAccurateAndLawfulResolution : FactStatus
  usesPretext : Art53ConflictPretext → FactStatus
  intentionallyProvokesConflict : FactStatus
  intentionallyEscalatesConflict : FactStatus
  disruptsPublicOrder : FactStatus

/-- 第53条双轨评估结果。 -/
@[legal_model] structure Art53Outcome where
  resolutionDutyCompliant : FactStatus
  prohibitionViolated : FactStatus
  deriving DecidableEq, Repr

/-- 判定第53条机关化解职责与禁止故意引发或激化矛盾、扰乱公共秩序条款。 -/
@[legal_model] def evalArt53 (f : Art53Facts) : Art53Outcome :=
  let pretextHit := factAny (art53Pretexts.expected.map f.usesPretext)
  let actHit := f.intentionallyProvokesConflict.or f.intentionallyEscalatesConflict
  { resolutionDutyCompliant := f.organAccurateAndLawfulResolution
    prohibitionViolated := pretextHit.and (actHit.and f.disruptsPublicOrder) }

@[legal_model] def art53Model : LegalModel (Art53Facts → Art53Outcome) :=
  art53Pretexts.withExpected evalArt53
    (conclusion := "违反第53条后句禁令须同时满足：以所列事由之一为由、故意引发或激化矛盾、扰乱公共秩序。")

/-- 全称性质：第53条双轨全输出三值完整刻画（化解履职状态等值，以及禁止条款违反的成立与否定双向充要条件及未决保持）。 -/
theorem art53_conflict_provocation_iff (f : Art53Facts) :
    ((art53Model.expected f).resolutionDutyCompliant = f.organAccurateAndLawfulResolution) ∧
    ((art53Model.expected f).prohibitionViolated = .established ↔
      (∃ r : Art53ConflictPretext, f.usesPretext r = .established) ∧
      (f.intentionallyProvokesConflict = .established ∨
        f.intentionallyEscalatesConflict = .established) ∧
      f.disruptsPublicOrder = .established) ∧
    ((art53Model.expected f).prohibitionViolated = .negated ↔
      (∀ r : Art53ConflictPretext, f.usesPretext r = .negated) ∨
      (f.intentionallyProvokesConflict = .negated ∧
        f.intentionallyEscalatesConflict = .negated) ∨
      f.disruptsPublicOrder = .negated) ∧
    ((∃ r : Art53ConflictPretext, f.usesPretext r = .established) →
      (f.intentionallyProvokesConflict = .established ∨
        f.intentionallyEscalatesConflict = .established) →
      f.disruptsPublicOrder = .undetermined →
      (art53Model.expected f).prohibitionViolated = .undetermined) := by
  have hor : ∀ a b : FactStatus, a.or b = .established ↔ a = .established ∨ b = .established := by
    intro a b; cases a <;> cases b <;> decide
  refine ⟨rfl, ?_, ?_, ?_⟩
  · change (factAny (art53Pretexts.expected.map f.usesPretext)).and
      ((f.intentionallyProvokesConflict.or f.intentionallyEscalatesConflict).and f.disruptsPublicOrder) = .established ↔ _
    simp only [FactStatus.and_eq_established_iff, factAny_eq_established_iff, hor,
      art53Pretexts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro ⟨⟨x, hx, hxe⟩, hact, hord⟩
      rcases List.mem_map.mp hx with ⟨r, _, rfl⟩
      exact ⟨⟨r, hxe⟩, hact, hord⟩
    · rintro ⟨⟨r, hr⟩, hact, hord⟩
      refine ⟨⟨f.usesPretext r, List.mem_map.mpr ⟨r, ?_, rfl⟩, hr⟩, hact, hord⟩
      cases r <;> decide
  · change (factAny (art53Pretexts.expected.map f.usesPretext)).and
      ((f.intentionallyProvokesConflict.or f.intentionallyEscalatesConflict).and f.disruptsPublicOrder) = .negated ↔ _
    simp only [factAnd_eq_negated_iff, factAny_eq_negated_iff, FactStatus.or_eq_negated_iff,
      art53Pretexts, Edition.Family.literalModel, LegalModel.literal]
    constructor
    · rintro (hp | hact | hord)
      · refine Or.inl (fun r => hp (f.usesPretext r) (List.mem_map.mpr ⟨r, ?_, rfl⟩))
        cases r <;> decide
      · exact Or.inr (Or.inl hact)
      · exact Or.inr (Or.inr hord)
    · rintro (hp | hact | hord)
      · refine Or.inl (fun x hx => ?_)
        rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact hp r
      · exact Or.inr (Or.inl hact)
      · exact Or.inr (Or.inr hord)
  · intro ⟨r, hr⟩ hactOr hord
    have hany : factAny (art53Pretexts.expected.map f.usesPretext) = .established := by
      rw [factAny_eq_established_iff]
      refine ⟨f.usesPretext r, List.mem_map.mpr ⟨r, ?_, rfl⟩, hr⟩
      simp only [art53Pretexts, Edition.Family.literalModel, LegalModel.literal]
      cases r <;> decide
    have hact : f.intentionallyProvokesConflict.or f.intentionallyEscalatesConflict = .established :=
      (hor _ _).mpr hactOr
    change (factAny (art53Pretexts.expected.map f.usesPretext)).and
      ((f.intentionallyProvokesConflict.or f.intentionallyEscalatesConflict).and f.disruptsPublicOrder) = .undetermined
    rw [hany, hact, hord]
    rfl

/-! ## 第55条：示范创建要求与突出贡献表彰奖励 -/

/-- 第55条第2款明列的受表彰奖励对象类别。 -/
@[legal_model, legal_non_action] inductive Art55AwardRecipient where
  | collective
  | individual
  deriving DecidableEq, Repr

@[legal_model] def art55Recipients : LegalModel (List Art55AwardRecipient) :=
  ethnicUnityFamily.literalModel .enacted2026 55 "2"
    "对在民族团结进步事业中做出突出贡献的集体和个人，按照国家有关规定给予表彰、奖励。"
    "第55条第1款要求示范创建突出铸牢中华民族共同体意识要求；第2款规定对做出突出贡献的集体和个人按国家有关规定给予表彰、奖励。"
    "表彰、奖励以做出突出贡献且符合国家有关规定为前提。"
    [.collective, .individual]
    (supporting := [.related
      (ethnicUnityFamily.source .enacted2026 55 "1"
        "开展民族团结进步示范创建工作，应当突出铸牢中华民族共同体意识的要求。")
      "第55条第1款规定示范创建工作须突出铸牢中华民族共同体意识的要求。"])
    (externalFacts := ["示范创建是否突出铸牢中华民族共同体意识要求；集体或个人是否做出突出贡献并符合国家有关表彰奖励规定。"])

@[legal_model] def art55RecipientsMapping : LegalModel.EnumerationMapping art55Recipients :=
  art55Recipients.mapAtoms
    [("集体", .collective),
     ("个人", .individual)]

/-- 第55条双款评估输入。 -/
@[legal_model] structure Art55Facts where
  demonstrationHighlightsConsciousness : FactStatus
  recipientKind : Art55AwardRecipient
  madeOutstandingContribution : FactStatus
  meetsNationalAwardRules : FactStatus

/-- 判定第55条示范创建合规与表彰奖励资格。 -/
@[legal_model] def evalArt55 (f : Art55Facts) : FactStatus × FactStatus :=
  (f.demonstrationHighlightsConsciousness,
    f.madeOutstandingContribution.and f.meetsNationalAwardRules)

@[legal_model] def art55Model : LegalModel (Art55Facts → FactStatus × FactStatus) :=
  art55Recipients.withExpected evalArt55
    (conclusion := "第1款要求示范创建突出铸牢中华民族共同体意识；第2款表彰奖励须同时具备突出贡献与符合国家有关规定。")

/-- 全称性质：第55条双款全输出三值完整刻画（第1款示范创建要求与第2款表彰奖励资格）。 -/
theorem art55_award_eligibility_iff (f : Art55Facts) :
    ((art55Model.expected f).1 = f.demonstrationHighlightsConsciousness) ∧
    ((art55Model.expected f).2 = .established ↔
      f.madeOutstandingContribution = .established ∧ f.meetsNationalAwardRules = .established) ∧
    ((art55Model.expected f).2 = .negated ↔
      f.madeOutstandingContribution = .negated ∨ f.meetsNationalAwardRules = .negated) := by
  refine ⟨rfl, ?_, ?_⟩
  · change f.madeOutstandingContribution.and f.meetsNationalAwardRules = .established ↔ _
    exact FactStatus.and_eq_established_iff _ _
  · change f.madeOutstandingContribution.and f.meetsNationalAwardRules = .negated ↔ _
    exact factAnd_eq_negated_iff _ _

/-! ## 第56条：民族团结进步宣传周（每年9月第四周的公历双口径并列建模与分歧证明） -/

/-- 第56条“每年9月的第四周”在两种公历计周口径下的并列判定结果。 -/
@[legal_model] structure Art56WeekComparison where
  ordinalSevenDayBlock : FactStatus
  mondayCalendarWeek : FactStatus
  deriving DecidableEq, Repr

/-- 口径一（按公历日数七日分周）：9月1—7日为第1周，8—14日为第2周，15—21日为第3周，9月22—28日为第4周；非法日期失败关闭返回 `.undetermined`。 -/
@[legal_model] def isArt56OrdinalFourthWeek (d : Ymd) : FactStatus :=
  if !d.valid then .undetermined
  else if d.month == 9 && decide (22 ≤ d.day ∧ d.day ≤ 28) then .established
  else .negated

/-- 口径二（按自然周一至周日计周，含9月1日所在周为第1周）：以 `Ymd.toOrdinal` 精确计算当年9月1日星期偏移（周一为0、周日为6），第4自然周满足 `(d.day - 1 + offset) / 7 + 1 = 4`；非法日期失败关闭返回 `.undetermined`。 -/
@[legal_model] def isArt56MondayCalendarFourthWeek (d : Ymd) : FactStatus :=
  if !d.valid then .undetermined
  else if d.month != 9 then .negated
  else
    let sept1 : Ymd := { year := d.year, month := 9, day := 1 }
    let offset := (sept1.toOrdinal - 1) % 7
    if (d.day - 1 + offset) / 7 + 1 == 4 then .established else .negated

/-- 并列输出第56条“每年9月的第四周”在两种未核验公历口径下的判定结果。 -/
@[legal_model] def evalArt56Week (d : Ymd) : Art56WeekComparison :=
  { ordinalSevenDayBlock := isArt56OrdinalFourthWeek d
    mondayCalendarWeek := isArt56MondayCalendarFourthWeek d }

@[legal_model] def art56Model : LegalModel (Ymd → Art56WeekComparison) :=
  ethnicUnityFamily.literalModel .enacted2026 56 "1"
    "每年9月的第四周为民族团结进步宣传周，国家通过多种形式集中开展铸牢中华民族共同体意识宣传教育活动。"
    "法条仅写明“每年9月的第四周”，未明示按公历每七日分段（9月22—28日）抑或按自然周一至周日计周（9月1日所在周为第1周），故并列呈现两种公历精确口径以供后续配套文件明确。"
    "两种口径均基于 TimePeriod.Ymd 精确公历运算且对非法日期失败关闭；模型不代立法或行政机关择定唯一口径。"
    evalArt56Week
    (methods := [.literal, .systematic])
    (assumptions := ["公历星期按 ISO/中国惯例以周一为每周首日（与 TimePeriod.Ymd.dayOfWeek? 一致）。"])
    (externalFacts := ["具体年度宣传周起止日期是否由国家民委等主管部门年度通知另行统一确定。"])

/-- 第56条“每年9月的第四周”两项并列未核验公历计周候选解释对。 -/
@[legal_model] structure Art56CandidatePair where
  ordinalSevenDayBlock : Candidate Ymd
  mondayCalendarWeek : Candidate Ymd

/-- 第56条并列候选解释模型（两项均标为 `.unverified`）：口径一按公历日数七日分周（9月22日至28日）；
口径二按自然周一至周日计周（含9月1日所在周为第1周）。 -/
@[legal_model] def art56Candidates : LegalModel Art56CandidatePair :=
  art56Model.withExpected
    { ordinalSevenDayBlock :=
        { id := "cn_02_055_art56_ordinal_seven_day_block"
          provisionId := "cn_02_055#art56"
          methods := [.literal]
          basis :=
            { kind := .statutoryText
              sourceTitle := "中华人民共和国民族团结进步促进法（2026年3月12日通过）第56条"
              effectiveDate := some 20260701
              scopeNote := "按9月1日起每七日为一周计，第4周固定为9月22日至9月28日；待配套文件确认。" }
          status := .unverified
          applies := fun d => d.valid = true ∧ d.month = 9
          holds := fun d => (art56Model.expected d).ordinalSevenDayBlock = .established }
      mondayCalendarWeek :=
        { id := "cn_02_055_art56_monday_calendar_week"
          provisionId := "cn_02_055#art56"
          methods := [.literal, .systematic]
          basis :=
            { kind := .statutoryText
              sourceTitle := "中华人民共和国民族团结进步促进法（2026年3月12日通过）第56条"
              effectiveDate := some 20260701
              scopeNote := "按自然周一至周日计周且含9月1日所在周为第1周；2026年9月1日为周二，第4周落于9月21日至27日；待配套文件确认。" }
          status := .unverified
          applies := fun d => d.valid = true ∧ d.month = 9
          holds := fun d => (art56Model.expected d).mondayCalendarWeek = .established } }
    (conclusion := "并列两项未核验公历计周候选解释：按公历日数七日分周（9月22日至28日）与按自然周一至周日计周（含9月1日所在周为第1周）。")

/-- 非空分歧与双口径全称刻画定理：在所有有效9月日期域上，精确刻画两种非平凡“9月第四周”公历计周口径的充要条件，
并证出二者在 `2026-09-21`（周一）构成实质 `DisagreeOn`（自然周口径成立、七日分周口径否定），且两候选均标为 `.unverified`（`isCurrent = false`）。 -/
theorem art56_calendar_readings_disagree :
    art56Candidates.expected.ordinalSevenDayBlock.isCurrent = false ∧
    art56Candidates.expected.mondayCalendarWeek.isCurrent = false ∧
    (∀ d : Ymd, d.valid = true → d.month = 9 →
      (art56Candidates.expected.ordinalSevenDayBlock.holds d ↔ 22 ≤ d.day ∧ d.day ≤ 28) ∧
      (art56Candidates.expected.mondayCalendarWeek.holds d ↔
        (d.day - 1 + ((Ymd.mk d.year 9 1).toOrdinal - 1) % 7) / 7 + 1 = 4)) ∧
    DisagreeOn (fun d : Ymd => d.valid = true ∧ d.month = 9)
      art56Candidates.expected.ordinalSevenDayBlock.holds
      art56Candidates.expected.mondayCalendarWeek.holds := by
  refine ⟨rfl, rfl, ?_, ?_⟩
  · intro d hv hm
    constructor
    · change isArt56OrdinalFourthWeek d = .established ↔ _
      unfold isArt56OrdinalFourthWeek
      simp [hv, hm]
    · change isArt56MondayCalendarFourthWeek d = .established ↔ _
      unfold isArt56MondayCalendarFourthWeek
      simp [hv, hm]
  · refine ⟨⟨2026, 9, 21⟩, by decide, Or.inr ⟨?_, ?_⟩⟩
    · change (art56Model.expected ⟨2026, 9, 21⟩).mondayCalendarWeek = .established
      decide
    · change ¬ ((art56Model.expected ⟨2026, 9, 21⟩).ordinalSevenDayBlock = .established)
      decide

/-- 失败关闭与全域三值完整刻画定理：对任意公历日期（含有效9月、有效非9月及非法日期），完整刻画两种计周口径的成立、否定充要条件及非法日期失败关闭。 -/
theorem art56_invalid_date_fail_closed (d : Ymd) (h : d.valid = false) :
    art56Model.expected d = ⟨.undetermined, .undetermined⟩ := by
  change (⟨isArt56OrdinalFourthWeek d, isArt56MondayCalendarFourthWeek d⟩ : Art56WeekComparison) = _
  unfold isArt56OrdinalFourthWeek isArt56MondayCalendarFourthWeek
  simp [h]

/-- 全域三值完整刻画定理：对任意 `d : Ymd`（含有效9月内外日期及非法日期），分别给出七日分段与自然周一计周两口径的成立与否定充要条件，完整锁定全部返回值。 -/
theorem art56_full_three_valued_iff (d : Ymd) :
    ((art56Model.expected d).ordinalSevenDayBlock = .established ↔
      d.valid = true ∧ d.month = 9 ∧ 22 ≤ d.day ∧ d.day ≤ 28) ∧
    ((art56Model.expected d).ordinalSevenDayBlock = .negated ↔
      d.valid = true ∧ ¬ (d.month = 9 ∧ 22 ≤ d.day ∧ d.day ≤ 28)) ∧
    ((art56Model.expected d).mondayCalendarWeek = .established ↔
      d.valid = true ∧ d.month = 9 ∧
      (d.day - 1 + ((Ymd.mk d.year 9 1).toOrdinal - 1) % 7) / 7 + 1 = 4) ∧
    ((art56Model.expected d).mondayCalendarWeek = .negated ↔
      d.valid = true ∧ ¬ (d.month = 9 ∧
        (d.day - 1 + ((Ymd.mk d.year 9 1).toOrdinal - 1) % 7) / 7 + 1 = 4)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · change isArt56OrdinalFourthWeek d = .established ↔ _
    unfold isArt56OrdinalFourthWeek
    cases d.valid <;> simp
  · change isArt56OrdinalFourthWeek d = .negated ↔ _
    unfold isArt56OrdinalFourthWeek
    cases d.valid
    · simp
    · by_cases hcond : d.month = 9 ∧ 22 ≤ d.day ∧ d.day ≤ 28
      · simp [hcond]
      · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, true_and, hcond,
          not_false_eq_true, iff_true]
        have hfalse : (d.month == 9 && decide (22 ≤ d.day ∧ d.day ≤ 28)) = false := by
          cases hm : (d.month == 9)
          · simp
          · have hm9 : d.month = 9 := beq_iff_eq.mp hm
            have hnd : ¬ (22 ≤ d.day ∧ d.day ≤ 28) := fun hd => hcond ⟨hm9, hd⟩
            simp [hnd]
        rw [hfalse]
        rfl
  · change isArt56MondayCalendarFourthWeek d = .established ↔ _
    unfold isArt56MondayCalendarFourthWeek
    cases d.valid
    · simp
    · by_cases hm : d.month = 9
      · simp [hm]
      · simp [hm]
  · change isArt56MondayCalendarFourthWeek d = .negated ↔ _
    unfold isArt56MondayCalendarFourthWeek
    cases d.valid
    · simp
    · by_cases hm : d.month = 9
      · simp only [hm, Bool.not_true, Bool.false_eq_true, ↓reduceIte, bne_self_eq_false, true_and]
        by_cases hw : (d.day - 1 + ((Ymd.mk d.year 9 1).toOrdinal - 1) % 7) / 7 + 1 = 4
        · simp [hw]
        · have hne : ((d.day - 1 + ((Ymd.mk d.year 9 1).toOrdinal - 1) % 7) / 7 + 1 == 4) = false :=
            beq_false_of_ne hw
          simp [hne, hw]
      · simp [hm]

/-! ## 第65条：施行日期时间边界证明（直接复用 `Editions.commencement` 与 `Editions.ethnicUnityFamily`） -/

/-- 全称施行时间边界定理：基于 `Editions.commencement` 与 `Editions.ethnicUnityFamily`，
`cn_02_055` 在 `2026-06-30` 尚无记录有效文本，自 `2026-07-01`（含当日）起进入唯一有效文本状态。 -/
theorem art65_commencement_temporal_boundary (d : Nat) :
    commencement.expected =
      ⟨[⟨.corpus "cn_02_055", 20260701, .commencement⟩]⟩ ∧
    ethnicUnityFamily.textAt [.enacted2026] 20260630 = .outsideRecordedPeriods ∧
    (ethnicUnityFamily.textAt [.enacted2026] d =
      .unique CnLaw.Generated.ValidityEvents.nationalVersion_cn_02_055 ↔ 20260701 ≤ d) := by
  refine ⟨rfl, by decide, ?_⟩
  change (CnLaw.Edition.lookup [CnLaw.Generated.ValidityEvents.nationalVersion_cn_02_055] "cn_02_055" d =
    .unique CnLaw.Generated.ValidityEvents.nationalVersion_cn_02_055) ↔ 20260701 ≤ d
  unfold CnLaw.Edition.lookup CnLaw.Edition.Version.stateAt
  simp only [CnLaw.Generated.ValidityEvents.nationalVersion_cn_02_055, List.filter, beq_self_eq_true]
  by_cases h : d < 20260701
  · have hle : ¬ (20260701 ≤ d) := by omega
    simp [h, hle]; decide
  · have hle : 20260701 ≤ d := by omega
    simp [h, hle]

/-! ## 匿名回归检验 -/

example : art41P2Model.expected ⟨.centralUnitedFrontOrEthnicDept, .established, .negated, .established⟩ = .established := by decide
example : art41P2Model.expected ⟨.localUnitedFrontOrEthnicDept, .established, .negated, .established⟩ = .negated := by decide
example : art42P1Model.expected ⟨.localOrganDept, .established, .negated, .negated⟩ = .established := by decide
example : art42P1Model.expected ⟨.localOrganDept, .established, .established, .negated⟩ = .negated := by decide
example : art44Model.expected ⟨.established, .tradeUnion, .established, .established⟩ = .established := by decide
example : art45P2Model.expected ⟨.established, .chamberOfCommerce, fun | .organizationCharter => .established | _ => .negated, .established⟩ = .established := by decide
example : art46Model.expected ⟨.established, .religiousVenue, .established, .established, .established, .established⟩ = .established := by decide
example : art47Model.expected ⟨.established, .established, .villagersCommittee, .established, .negated, .established⟩ = (.established, .established) := by decide
example : art47Model.expected ⟨.established, .established, .villagersCommittee, .negated, .established, .established⟩ = (.established, .negated) := by decide
example : art43Model.expected ⟨.peoplesCongress, .negated, none, .established⟩ = .established := by decide
example : art48Model.expected ⟨.established, fun _ => .established⟩ = .established := by decide
example : art49Model.expected ⟨fun _ => .established, .established, .established⟩ = .established := by decide
example : art51Model.expected (fun _ => .established) = .established := by decide
example : art52Model.expected ⟨.established, .established, fun _ => .established⟩ = .established := by decide
example : (art53Model.expected ⟨.established, fun | .ethnicIdentity => .established | _ => .negated, .negated, .established, .established⟩).prohibitionViolated = .established := by decide
example : art55Model.expected ⟨.established, .collective, .established, .established⟩ = (.established, .established) := by decide
example : art56Model.expected ⟨2026, 9, 22⟩ = ⟨.established, .established⟩ := by decide
example : art56Model.expected ⟨2026, 9, 28⟩ = ⟨.established, .negated⟩ := by decide

end CnLaw.Semantics.Constitutional.EthnicUnity.GovernanceAndSafeguards
