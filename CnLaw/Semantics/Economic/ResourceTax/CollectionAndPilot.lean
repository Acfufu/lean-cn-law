import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国资源税法》第9至15条、第17条：征收管理、申报期限、水资源税试点、中外合作开采石油与施行废止

- 法律编号与权威版别：`cn_05_056`，2019年8月26日第十三届全国人民代表大会常务委员会第十二次会议通过，
  自2020年9月1日起施行（权威版别键 `"2019-08-26"`）。
- 官方文本来源：仓内固定分条语料 `corpus/national/cn_05_056/articles/第009条.md` 至 `第015条.md`、`第017条.md`
  （对应镜像锚点 `lexifina/china-law@8cfb75cfc5/法律/资源税法`）。
- 建模范围与口径：
  1. 第9条：税务机关依法征收管理权及与自然资源等相关部门建立工作配合机制的义务；
  2. 第10条：销售与自用应税产品的纳税义务发生时间精确公历日判定；
  3. 第11条：向开采地或生产地税务机关申报缴纳的属地管辖义务；
  4. 第12条：按月/按季及不能按固定期限计算缴纳时按次申报方式，以及15日法定申报缴纳税款期限；
  5. 第13条：纳税人、税务机关及其工作人员违反本法时的法律责任转致；
  6. 第14条：国务院试点征收水资源税、征税停费、差别税率、试点办法报全国人大常委会备案及施行之日起五年内报告建议期限；
  7. 第15条：中外合作开采陆上、海上石油资源企业的资源税义务，以及 2011-11-01 前订立合同有效期内的矿区使用费过渡规则；
  8. 第17条：2020-09-01 施行与 1993-12-25 《中华人民共和国资源税暂行条例》同时废止的精确公历边界，以及文末附表标引。
- 模型边界：所有公历日期与自然年期间均复用 `CnLaw.TimePeriod.Ymd` 并对无效日期失败关闭，不静默以固定天数近似自然年。
-/

namespace CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot
open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "三值析取成立的逻辑等价引理。"]
private theorem either_established (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取否定的逻辑等价引理。"]
private theorem either_negated (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 第9条：税务机关征收管理与跨部门配合机制 -/

@[legal_source] def art9p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 9, "1"⟩
  quotation := "资源税由税务机关依照本法和《中华人民共和国税收征收管理法》的规定征收管理。"

@[legal_source] def art9p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 9, "2"⟩
  quotation := "税务机关与自然资源等相关部门应当建立工作配合机制，加强资源税征收管理。"

/-- 第9条第1款：合法征收管理须由税务机关行使，并同时遵循本法及《税收征收管理法》。 -/
@[legal_model] def collectionLawful (isTaxAuthority followsResourceTaxLaw followsTaxAdminLaw : FactStatus) :
    FactStatus :=
  FactStatus.all [isTaxAuthority, followsResourceTaxLaw, followsTaxAdminLaw]

@[legal_model] def collectionAuthorityModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art9p1.literalModel
    "资源税的征收管理主体为税务机关，且须同时依照本法和《中华人民共和国税收征收管理法》的规定实施。"
    "非税务机关或背离两法之一均不满足第9条第1款征收管理合法性要求。"
    collectionLawful
    (externalFacts := ["征收管理主体是否为税务机关、是否同时遵循资源税法及税收征收管理法。"])

theorem collectionAuthority_established_iff (t r a : FactStatus) :
    collectionAuthorityModel.expected t r a = .established ↔
      t = .established ∧ r = .established ∧ a = .established := by
  simp [collectionAuthorityModel, LawSource.SourceText.literalModel, LegalModel.literal,
    collectionLawful, FactStatus.all, FactStatus.and_eq_established_iff]

theorem collectionAuthority_negated_iff (t r a : FactStatus) :
    collectionAuthorityModel.expected t r a = .negated ↔
      t = .negated ∨ r = .negated ∨ a = .negated := by
  simp [collectionAuthorityModel, LawSource.SourceText.literalModel, LegalModel.literal,
    collectionLawful, FactStatus.all, FactStatus.and_eq_negated_iff]

/-- 第9条第2款：税务机关与自然资源等相关部门建立工作配合机制并加强征管。 -/
@[legal_model] def interAgencyCooperation (mechanismEstablished collectionStrengthened : FactStatus) :
    FactStatus :=
  mechanismEstablished.and collectionStrengthened

@[legal_model] def interAgencyCooperationModel :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  art9p2.literalModel
    "税务机关与自然资源等相关部门应当建立工作配合机制并加强资源税征收管理。"
    "两项要求须同时满足，任一查实未履行即否定履行状态。"
    interAgencyCooperation
    (externalFacts := ["是否已建立工作配合机制、是否加强资源税征收管理。"])

theorem interAgencyCooperation_iff (m s : FactStatus) :
    (interAgencyCooperationModel.expected m s = .established ↔ m = .established ∧ s = .established) ∧
    (interAgencyCooperationModel.expected m s = .negated ↔ m = .negated ∨ s = .negated) := by
  cases m <;> cases s <;> decide

/-! ## 第10条：纳税义务发生时间 -/

@[legal_source] def art10p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 10, "1"⟩
  quotation := "纳税人销售应税产品，纳税义务发生时间为收讫销售款或者取得索取销售款凭据的当日；自用应税产品的，纳税义务发生时间为移送应税产品的当日。"

/-- 第10条明列的三类纳税义务触发时点事件。 -/
@[legal_model, legal_non_action] inductive DisposalTrigger where
  | saleProceedsReceived
  | saleVoucherObtained
  | selfUseTransferred
  deriving DecidableEq, Repr

@[legal_model] def disposalTriggersModel : LegalModel (List DisposalTrigger) :=
  art10p1.literalModel
    "第10条明列收讫销售款、取得索取销售款凭据及移送应税产品三类纳税义务触发事件。"
    "仅列明第10条三类法定触发事件，不涵盖第5条自用连续生产不缴税情形。"
    [.saleProceedsReceived, .saleVoucherObtained, .selfUseTransferred]

@[legal_model] def disposalTriggersMapping : LegalModel.EnumerationMapping disposalTriggersModel :=
  disposalTriggersModel.mapAtoms
    [("收讫销售款", .saleProceedsReceived),
     ("取得索取销售款凭据", .saleVoucherObtained),
     ("移送应税产品", .selfUseTransferred)]

/-- 第10条纳税义务发生时间：收讫销售款当日、取得索取销售款凭据当日或移送自用当日；无效公历日失败关闭返回 `none`。 -/
@[legal_model] def taxObligationDate (_ : DisposalTrigger) (eventDate : Ymd) : Option Ymd :=
  if eventDate.valid then some eventDate else none

@[legal_model] def taxObligationDateModel : LegalModel (DisposalTrigger → Ymd → Option Ymd) :=
  art10p1.literalModel
    "销售应税产品的纳税义务发生时间为收讫销售款或取得索取销售款凭据当日；自用应税产品的为移送应税产品当日。"
    "对无效公历日期失败关闭返回 none；预收款或分期收款的具体凭据认定另依配套公告。"
    taxObligationDate
    (externalFacts := ["交易性质（销售或自用）及收款、取得凭据或移送的实际公历日期。"])

theorem taxObligationDate_some_iff (tr : DisposalTrigger) (d out : Ymd) :
    taxObligationDateModel.expected tr d = some out ↔ d.valid = true ∧ out = d := by
  by_cases hv : d.valid = true
  · simp [taxObligationDateModel, LawSource.SourceText.literalModel, LegalModel.literal,
      taxObligationDate, hv, eq_comm]
  · simp [taxObligationDateModel, LawSource.SourceText.literalModel, LegalModel.literal,
      taxObligationDate, hv]

theorem taxObligationDate_invalid_none (tr : DisposalTrigger) (d : Ymd) (h : d.valid = false) :
    taxObligationDateModel.expected tr d = none := by
  simp [taxObligationDateModel, LawSource.SourceText.literalModel, LegalModel.literal,
    taxObligationDate, h]

/-! ## 第11条：纳税申报地点 -/

@[legal_source] def art11p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 11, "1"⟩
  quotation := "纳税人应当向应税产品开采地或者生产地的税务机关申报缴纳资源税。"

/-- 第11条：向应税产品开采地或生产地的税务机关申报缴纳资源税。 -/
@[legal_model] def filingVenueCompliant (isTaxAuthority atExtractionPlace atProductionPlace : FactStatus) :
    FactStatus :=
  isTaxAuthority.and (atExtractionPlace.or atProductionPlace)

@[legal_model] def filingVenueModel : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art11p1.literalModel
    "纳税人须向税务机关申报缴纳，且该税务机关须位于应税产品开采地或者生产地。"
    "仅判定属地管辖税务机关是否合法，跨省跨区域开采的汇总分配规则另依财政部与税务总局规定。"
    filingVenueCompliant
    (externalFacts := ["受理机关是否为税务机关、是否位于开采地或生产地。"])

theorem filingVenue_established_iff (t e p : FactStatus) :
    filingVenueModel.expected t e p = .established ↔
      t = .established ∧ (e = .established ∨ p = .established) := by
  simp [filingVenueModel, LawSource.SourceText.literalModel, LegalModel.literal,
    filingVenueCompliant, FactStatus.and_eq_established_iff, either_established]

theorem filingVenue_negated_iff (t e p : FactStatus) :
    filingVenueModel.expected t e p = .negated ↔
      t = .negated ∨ (e = .negated ∧ p = .negated) := by
  simp [filingVenueModel, LawSource.SourceText.literalModel, LegalModel.literal,
    filingVenueCompliant, FactStatus.and_eq_negated_iff, either_negated]

/-! ## 第12条：申报缴纳期限方式与十五日法定申报缴款期 -/

@[legal_source] def art12p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 12, "1"⟩
  quotation := "资源税按月或者按季申报缴纳；不能按固定期限计算缴纳的，可以按次申报缴纳。"

@[legal_source] def art12p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 12, "2"⟩
  quotation := "纳税人按月或者按季申报缴纳的，应当自月度或者季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款；按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款。"

/-- 第12条第1款明列的三类申报缴纳周期方式。 -/
@[legal_model, legal_non_action] inductive FilingPeriodMode where
  | monthly
  | quarterly
  | perTransaction
  deriving DecidableEq, Repr

@[legal_model] def filingPeriodModesModel : LegalModel (List FilingPeriodMode) :=
  art12p1.literalModel
    "资源税申报缴纳周期分为按月、按季与不能按固定期限计算缴纳时的按次三类。"
    "仅列明第12条第1款三类申报缴纳方式。"
    [.monthly, .quarterly, .perTransaction]

@[legal_model] def filingPeriodModesMapping : LegalModel.EnumerationMapping filingPeriodModesModel :=
  filingPeriodModesModel.mapAtoms
    [("按月", .monthly), ("按季", .quarterly), ("按次", .perTransaction)]

/-- 第12条第1款：按月或按季一般可行；按次申报须以“不能按固定期限计算缴纳”为前提。 -/
@[legal_model] def filingPeriodModePermitted (mode : FilingPeriodMode) (fixedPeriodFeasible : FactStatus) :
    FactStatus :=
  match mode with
  | .monthly | .quarterly => .established
  | .perTransaction => fixedPeriodFeasible.not

@[legal_model] def filingPeriodModeModel : LegalModel (FilingPeriodMode → FactStatus → FactStatus) :=
  art12p1.literalModel
    "按月或按季为一般申报缴纳方式；仅当不能按固定期限计算缴纳时，方可按次申报缴纳。"
    "具体纳税人采用按月抑或按季由主管税务机关核定；此处判定按次方式的前提边界。"
    filingPeriodModePermitted
    (externalFacts := ["纳税人是否能够按固定期限计算缴纳。"])

theorem filingPeriodMode_fixed_established (f : FactStatus) :
    filingPeriodModeModel.expected .monthly f = .established ∧
    filingPeriodModeModel.expected .quarterly f = .established :=
  ⟨rfl, rfl⟩

theorem filingPeriodMode_perTransaction_iff (f : FactStatus) :
    (filingPeriodModeModel.expected .perTransaction f = .established ↔ f = .negated) ∧
    (filingPeriodModeModel.expected .perTransaction f = .negated ↔ f = .established) := by
  cases f <;> decide

/-- 第12条第2款十五日申报缴款期限计算与是否逾期判定：
- `anchorDate`：按月/按季时为月度或季度终了之日，按次时为纳税义务发生之日；
- 期限截止日为 `anchorDate.addDays? 15`（精确公历日计数，不含节假日顺延，法定节假日顺延另依《税收征收管理法实施细则》）；
- 申报缴款日 `filingDate` 满足 `anchorDate.le filingDate ∧ filingDate.le deadline` 视为期限内；
- 任一日期无效或申报日早于起算日均失败关闭返回 `.undetermined`。 -/
@[legal_model] def filingWithinFifteenDays (_ : FilingPeriodMode) (anchorDate filingDate : Ymd) :
    FactStatus :=
  if !anchorDate.valid || !filingDate.valid then .undetermined
  else if filingDate.lt anchorDate then .undetermined
  else
    match anchorDate.addDays? 15 with
    | none => .undetermined
    | some deadline => FactStatus.ofBool (filingDate.le deadline)

@[legal_model] def filingDeadlineModel : LegalModel (FilingPeriodMode → Ymd → Ymd → FactStatus) :=
  art12p2.literalModel
    "按月或按季申报的自月度或季度终了之日起十五日内、按次申报的自纳税义务发生之日起十五日内向税务机关办理申报并缴税。"
    "采用精确公历日历计数；法定节假日遇截止日顺延规则另依《税收征收管理法实施细则》第109条，无效日期或倒置日期保持未决。"
    filingWithinFifteenDays
    (externalFacts := ["申报方式、起算基准公历日（月/季末日或纳税义务发生日）及实际申报缴款公历日。"])

theorem filingDeadline_invalid_undetermined (m : FilingPeriodMode) (a f : Ymd)
    (h : a.valid = false ∨ f.valid = false) :
    filingDeadlineModel.expected m a f = .undetermined := by
  rcases h with ha | hf
  · simp [filingDeadlineModel, LawSource.SourceText.literalModel, LegalModel.literal,
      filingWithinFifteenDays, ha]
  · simp [filingDeadlineModel, LawSource.SourceText.literalModel, LegalModel.literal,
      filingWithinFifteenDays, hf]

theorem filingDeadline_exact_boundaries :
    filingDeadlineModel.expected .monthly ⟨2020, 9, 30⟩ ⟨2020, 10, 15⟩ = .established ∧
    filingDeadlineModel.expected .monthly ⟨2020, 9, 30⟩ ⟨2020, 10, 16⟩ = .negated ∧
    filingDeadlineModel.expected .perTransaction ⟨2020, 9, 10⟩ ⟨2020, 9, 25⟩ = .established ∧
    filingDeadlineModel.expected .perTransaction ⟨2020, 9, 10⟩ ⟨2020, 9, 26⟩ = .negated ∧
    filingDeadlineModel.expected .monthly ⟨2020, 9, 30⟩ ⟨2020, 9, 29⟩ = .undetermined := by
  decide

/-! ## 第13条：法律责任转致 -/

@[legal_source] def art13p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 13, "1"⟩
  quotation := "纳税人、税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任。"

/-- 第13条明列的三类可追责主体。 -/
@[legal_model, legal_non_action] inductive LiabilityActorKind where
  | taxpayer
  | taxAuthority
  | taxAuthorityStaff
  deriving DecidableEq, Repr

@[legal_model] def liabilityActorKindsModel : LegalModel (List LiabilityActorKind) :=
  art13p1.literalModel
    "第13条明列纳税人、税务机关及其工作人员三类违反本法的追责主体。"
    "三类主体分别适用《税收征收管理法》及有关法律法规相应责任条款。"
    [.taxpayer, .taxAuthority, .taxAuthorityStaff]

@[legal_model] def liabilityActorKindsMapping : LegalModel.EnumerationMapping liabilityActorKindsModel :=
  liabilityActorKindsModel.mapAtoms
    [("纳税人", .taxpayer), ("税务机关", .taxAuthority), ("工作人员", .taxAuthorityStaff)]

@[legal_model] def liabilityTriggered (_ : LiabilityActorKind) (violatedThisLaw : FactStatus) :
    FactStatus :=
  violatedThisLaw

@[legal_model] def legalLiabilityModel : LegalModel (LiabilityActorKind → FactStatus → FactStatus) :=
  art13p1.literalModel
    "纳税人、税务机关或其工作人员违反本法规定的，触发依照《税收征收管理法》和有关法律法规追究法律责任的转致规则。"
    "具体罚款倍数、处分种类或刑事责任构成要件须转查《税收征收管理法》及有关法律法规。"
    liabilityTriggered
    (externalFacts := ["主体身份及是否实施违反《资源税法》的行为。"])

theorem legalLiability_eq (actor : LiabilityActorKind) (v : FactStatus) :
    legalLiabilityModel.expected actor v = v :=
  rfl

/-! ## 第14条：水资源税试点、征税停费、差别税率、备案与五年报告期 -/

@[legal_source] def art14p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 14, "2"⟩
  quotation := "水资源税根据当地水资源状况、取用水类型和经济发展等情况实行差别税率。"

@[legal_source] def art14p3 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 14, "3"⟩
  quotation := "水资源税试点实施办法由国务院规定，报全国人民代表大会常务委员会备案。"

@[legal_source] def art14p4 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 14, "4"⟩
  quotation := "国务院自本法施行之日起五年内，就征收水资源税试点情况向全国人民代表大会常务委员会报告，并及时提出修改法律的建议。"

/-- 第14条第1款明列的两类取用水源。 -/
@[legal_model, legal_non_action] inductive WaterSourceKind where
  | surfaceWater
  | groundwater
  deriving DecidableEq, Repr

@[legal_model] def waterSourceKindsModel : LegalModel (List WaterSourceKind) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 14) "1"
    "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。").literalModel
    "水资源税试点对象涵盖取用地表水或者地下水的单位和个人。"
    "仅列明第14条第1款两类水源。"
    [.surfaceWater, .groundwater]

@[legal_model] def waterSourceKindsMapping : LegalModel.EnumerationMapping waterSourceKindsModel :=
  waterSourceKindsModel.mapAtoms [("地表水", .surfaceWater), ("地下水", .groundwater)]

/-- 第14条第1款：双分量独立判定（`.1` 试点征税授权条件成立；`.2` 停止征收水资源费法律效果触发）。 -/
@[legal_model] structure WaterTaxPilotFacts where
  nationalNeed : FactStatus
  followsLawPrinciples : FactStatus
  takesSurfaceOrGroundwater : FactStatus
  waterTaxActuallyLevied : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def waterTaxPilotOutcome (f : WaterTaxPilotFacts) : FactStatus × FactStatus :=
  (FactStatus.all [f.nationalNeed, f.followsLawPrinciples, f.takesSurfaceOrGroundwater],
   f.waterTaxActuallyLevied)

@[legal_model] def waterTaxPilotModel : LegalModel (WaterTaxPilotFacts → FactStatus × FactStatus) :=
  (LawSource.SourceText.mk ⟨.registered "cn_05_056", "2019-08-26", 14, "1"⟩
    "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。征收水资源税的，停止征收水资源费。").literalModel
    "第1分量判定试点征税的法定授权条件；第2分量判定一旦实际征收水资源税即同步停止征收水资源费的费改税效果。"
    "两分量独立判定：授权条件满足不等于已在某地区开征，实际征收水资源税即停止征收水资源费。"
    waterTaxPilotOutcome
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 14) "1"
        "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。") "第14条第1款前句授予国务院试点征收水资源税权限。",
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 14) "1"
        "征收水资源税的，停止征收水资源费。") "第14条第1款后句规定征税即停征水资源费。"])
    (externalFacts := ["是否基于国民经济和社会发展需要、是否依照本法原则、是否取用地表水或地下水、当地是否已征收水资源税。"])

theorem waterTaxPilot_iff (f : WaterTaxPilotFacts) :
    ((waterTaxPilotModel.expected f).1 = .established ↔
      f.nationalNeed = .established ∧ f.followsLawPrinciples = .established ∧
      f.takesSurfaceOrGroundwater = .established) ∧
    ((waterTaxPilotModel.expected f).1 = .negated ↔
      f.nationalNeed = .negated ∨ f.followsLawPrinciples = .negated ∨
      f.takesSurfaceOrGroundwater = .negated) ∧
    (waterTaxPilotModel.expected f).2 = f.waterTaxActuallyLevied := by
  refine ⟨?_, ?_, rfl⟩
  · simp [waterTaxPilotModel, LawSource.SourceText.literalModel, LegalModel.literal,
      waterTaxPilotOutcome, FactStatus.all, FactStatus.and_eq_established_iff]
  · simp [waterTaxPilotModel, LawSource.SourceText.literalModel, LegalModel.literal,
      waterTaxPilotOutcome, FactStatus.all, FactStatus.and_eq_negated_iff]

/-- 第14条第2款：水资源税差别税率须同时依据当地水资源状况、取用水类型与经济发展等情况。 -/
@[legal_model] def waterDifferentialRate (waterCondition waterUseType economicDevelopment : FactStatus) :
    FactStatus :=
  FactStatus.all [waterCondition, waterUseType, economicDevelopment]

@[legal_model] def waterDifferentialRateModel :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art14p2.literalModel
    "水资源税差别税率的设定须综合依据当地水资源状况、取用水类型和经济发展等情况。"
    "仅核对三项明示考量要素是否均已纳入，不代为设定具体税额表。"
    waterDifferentialRate
    (externalFacts := ["是否依据当地水资源状况、取用水类型、经济发展等情况确定差别税率。"])

theorem waterDifferentialRate_iff (w u e : FactStatus) :
    (waterDifferentialRateModel.expected w u e = .established ↔
      w = .established ∧ u = .established ∧ e = .established) ∧
    (waterDifferentialRateModel.expected w u e = .negated ↔
      w = .negated ∨ u = .negated ∨ e = .negated) := by
  cases w <;> cases u <;> cases e <;> decide

/-- 第14条第3款：试点实施办法由国务院规定并报全国人大常委会备案。 -/
@[legal_model] def waterPilotRulesCompliant (prescribedByStateCouncil filedWithNpcsc : FactStatus) :
    FactStatus :=
  prescribedByStateCouncil.and filedWithNpcsc

@[legal_model] def waterPilotRulesModel : LegalModel (FactStatus → FactStatus → FactStatus) :=
  art14p3.literalModel
    "水资源税试点实施办法须由国务院规定，并报全国人民代表大会常务委员会备案。"
    "两项程序要件同时具备才构成完整合规。"
    waterPilotRulesCompliant
    (externalFacts := ["办法是否由国务院规定、是否已报全国人大常委会备案。"])

theorem waterPilotRules_iff (p f : FactStatus) :
    (waterPilotRulesModel.expected p f = .established ↔ p = .established ∧ f = .established) ∧
    (waterPilotRulesModel.expected p f = .negated ↔ p = .negated ∨ f = .negated) := by
  cases p <;> cases f <;> decide

/-- 第14条第4款：国务院自本法施行之日（2020-09-01）起五年内报告试点情况并及时提出修法建议。
使用 `TimePeriod.Ymd.addYearsClamped?` 计算精确自然年截止日 `2025-09-01`（零固定天数近似）。 -/
@[legal_model] def waterPilotReportWithinFiveYears (reportDate : Ymd)
    (reportedToNpcsc proposedAmendment : FactStatus) : FactStatus :=
  let startDate : Ymd := ⟨2020, 9, 1⟩
  if !reportDate.valid || reportDate.lt startDate then .undetermined
  else
    match startDate.addYearsClamped? 5 with
    | none => .undetermined
    | some deadline =>
      let onTime := FactStatus.ofBool (reportDate.le deadline)
      FactStatus.all [onTime, reportedToNpcsc, proposedAmendment]

@[legal_model] def waterPilotReportModel :
    LegalModel (Ymd → FactStatus → FactStatus → FactStatus) :=
  art14p4.literalModel
    "国务院须自本法施行之日（2020年9月1日）起五年内（即不晚于2025年9月1日）向全国人大常委会报告水资源税试点情况，并及时提出修改法律的建议。"
    "使用 `Ymd.addYearsClamped? 5` 精确计算五个公历年截止日；无效日期或早于施行日保持待核。"
    waterPilotReportWithinFiveYears
    (supporting := [.related ⟨⟨.registered "cn_05_056", "2019-08-26", 17, "1"⟩, "本法自2020年9月1日起施行。"⟩
      "第17条第1款确立本法施行日为2020年9月1日。"])
    (externalFacts := ["报告公历日期、是否向全国人大常委会提交试点报告、是否及时提出修改法律建议。"])

theorem waterPilotReport_boundaries :
    waterPilotReportModel.expected ⟨2025, 9, 1⟩ .established .established = .established ∧
    waterPilotReportModel.expected ⟨2025, 9, 2⟩ .established .established = .negated ∧
    waterPilotReportModel.expected ⟨2020, 8, 31⟩ .established .established = .undetermined ∧
    waterPilotReportModel.expected ⟨2025, 9, 1⟩ .established .undetermined = .undetermined := by
  decide

/-! ## 第15条：中外合作开采石油资源与 2011-11-01 前合同过渡规则 -/

@[legal_source] def art15p1 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 15, "1"⟩
  quotation := "中外合作开采陆上、海上石油资源的企业依法缴纳资源税。"

/-- 第15条中外合作开采石油资源企业涉税状态输入。 -/
@[legal_model] structure SinoForeignPetroleumFacts where
  isCooperativeOilEnterprise : FactStatus
  contractSignedDate : Ymd
  contractLawfullyConcluded : FactStatus
  withinContractTerm : FactStatus
  deriving DecidableEq, Repr

/-- 第15条双分量输出：
- `.1`：是否适用过渡期豁免（继续缴纳矿区使用费、不缴纳资源税）— 需为合作企业、合同于 2011-11-01 前（严格早于 `⟨2011, 11, 1⟩`）依法订立且处于合同有效期内；
- `.2`：是否依法缴纳资源税 — 为合作企业且不满足上述过渡豁免条件（包括 2011-11-01 当日及之后订立，或合同期满后）。 -/
@[legal_model] def sinoForeignPetroleumTax (f : SinoForeignPetroleumFacts) : FactStatus × FactStatus :=
  if !f.contractSignedDate.valid then (.undetermined, .undetermined)
  else
    let beforeCutoff := FactStatus.ofBool (f.contractSignedDate.lt ⟨2011, 11, 1⟩)
    let grandfathered :=
      FactStatus.all [f.isCooperativeOilEnterprise, beforeCutoff, f.contractLawfullyConcluded, f.withinContractTerm]
    let paysResourceTax := f.isCooperativeOilEnterprise.and grandfathered.not
    (grandfathered, paysResourceTax)

@[legal_model] def sinoForeignPetroleumModel :
    LegalModel (SinoForeignPetroleumFacts → FactStatus × FactStatus) :=
  (LawSource.SourceText.mk ⟨.registered "cn_05_056", "2019-08-26", 15, "2"⟩
    "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的，在该合同有效期内，继续依照国家有关规定缴纳矿区使用费，不缴纳资源税；合同期满后，依法缴纳资源税。").literalModel
    "中外合作开采陆上、海上石油资源的企业原则上依法缴纳资源税；仅对 2011年11月1日之前（不含当日）依法订立的合同，在合同有效期内继续缴纳矿区使用费而不缴资源税，期满后恢复缴纳资源税。"
    "对无效合同订立日期失败关闭返回双未决；不推断合同是否依法有效或是否经批准展期。"
    sinoForeignPetroleumTax
    (supporting := [
      .related art15p1 "第15条第1款确立中外合作开采陆上、海上石油资源企业依法缴纳资源税的一般规则。",
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 15) "2"
        "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的，在该合同有效期内，继续依照国家有关规定缴纳矿区使用费，不缴纳资源税；") "第15条第2款前句确立2011-11-01前合同有效期内缴纳矿区使用费免资源税的过渡例外。",
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 15) "2"
        "合同期满后，依法缴纳资源税。") "第15条第2款后句明确合同期满后依法缴纳资源税。"])
    (externalFacts := ["企业是否属中外合作开采陆上或海上石油资源企业、合同订立公历日、合同是否依法订立以及当前是否处于合同有效期内。"])

theorem sinoForeignPetroleum_invalid_date (f : SinoForeignPetroleumFacts)
    (h : f.contractSignedDate.valid = false) :
    sinoForeignPetroleumModel.expected f = (.undetermined, .undetermined) := by
  simp [sinoForeignPetroleumModel, LawSource.SourceText.literalModel, LegalModel.literal,
    sinoForeignPetroleumTax, h]

theorem sinoForeignPetroleum_cutoff_boundaries :
    sinoForeignPetroleumModel.expected ⟨.established, ⟨2011, 10, 31⟩, .established, .established⟩ =
      (.established, .negated) ∧
    sinoForeignPetroleumModel.expected ⟨.established, ⟨2011, 10, 31⟩, .established, .negated⟩ =
      (.negated, .established) ∧
    sinoForeignPetroleumModel.expected ⟨.established, ⟨2011, 11, 1⟩, .established, .established⟩ =
      (.negated, .established) ∧
    sinoForeignPetroleumModel.expected ⟨.negated, ⟨2011, 10, 31⟩, .established, .established⟩ =
      (.negated, .negated) := by
  decide

/-! ## 第17条：施行日期、旧暂行条例同时废止与附表标引 -/

@[legal_source] def art17p2 : LawSource.SourceText where
  provision := ⟨.registered "cn_05_056", "2019-08-26", 17, "2"⟩
  quotation := "附："

/-- 第17条第1款施行与同时废止精确公历边界：
- `.1`：《中华人民共和国资源税法》于查询日是否已施行（`2020-09-01` 含当日及之后为 `.established`，此前为 `.negated`）；
- `.2`：1993年12月25日《中华人民共和国资源税暂行条例》于查询日是否已废止（与本法施行日同步）；
- 无效公历日失败关闭返回 `(.undetermined, .undetermined)`。 -/
@[legal_model] def commencementAndRepeal (queryDate : Ymd) : FactStatus × FactStatus :=
  if !queryDate.valid then (.undetermined, .undetermined)
  else
    let inForce := FactStatus.ofBool ((⟨2020, 9, 1⟩ : Ymd).le queryDate)
    (inForce, inForce)

@[legal_model] def commencementAndRepealModel : LegalModel (Ymd → FactStatus × FactStatus) :=
  (LawSource.SourceText.mk ⟨.registered "cn_05_056", "2019-08-26", 17, "1"⟩
    "本法自2020年9月1日起施行。1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。").literalModel
    "自2020年9月1日起《中华人民共和国资源税法》施行，1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。"
    "仅判定查询公历日是否达到或晚于2020年9月1日施行及废止节点；无效公历日保持双未决。"
    commencementAndRepeal
    (supporting := [
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 17) "1"
        "本法自2020年9月1日起施行。") "第17条第1款前句规定2020年9月1日施行。",
      .related (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 17) "1"
        "1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。") "第17条第1款后句规定1993年资源税暂行条例同时废止。"])
    (externalFacts := ["待查询的有效公历日期。"])

theorem commencementAndRepeal_iff (d : Ymd) (hv : d.valid = true) :
    (commencementAndRepealModel.expected d = (.established, .established) ↔
      (⟨2020, 9, 1⟩ : Ymd).le d = true) ∧
    (commencementAndRepealModel.expected d = (.negated, .negated) ↔
      (⟨2020, 9, 1⟩ : Ymd).le d = false) := by
  cases h : (⟨2020, 9, 1⟩ : Ymd).le d <;>
    simp [commencementAndRepealModel, LawSource.SourceText.literalModel, LegalModel.literal,
      commencementAndRepeal, hv, h, FactStatus.ofBool]

theorem commencementAndRepeal_boundaries :
    commencementAndRepealModel.expected ⟨2020, 8, 31⟩ = (.negated, .negated) ∧
    commencementAndRepealModel.expected ⟨2020, 9, 1⟩ = (.established, .established) ∧
    commencementAndRepealModel.expected ⟨2020, 2, 30⟩ = (.undetermined, .undetermined) := by
  decide

/-! ## 逐条机器核验投影（第9至15条、第17条，对应 `CnLawNational.N.Economic.S056` `i_16`–`i_28`、`i_30`–`i_31`） -/

@[legal_model, legal_non_action] inductive CollectionPilotNormClause where
  | art9p1TaxAuthoritySubject
  | art9p1CollectionVerb
  | art9p1StatutoryBasisGap
  | art9p2CooperationDuty
  | art10p1ObligationTiming
  | art11p1FilingVenue
  | art12p1FilingPeriodModes
  | art12p2FifteenDayDeadline
  | art13p1LegalLiabilityReferral
  | art14p1WaterTaxPilotPower
  | art14p1StopWaterFeeEffect
  | art14p2DifferentialRates
  | art14p3PilotRulesProcedure
  | art14p4FiveYearReportDuty
  | art15p1CooperativeOilTaxDuty
  | art15p2GrandfatheredFeeExemption
  | art15p2PostExpiryTaxDuty
  | art17p1CommencementEffect
  | art17p1RepealEffect
  | art17p2ScheduleAppendixMarker
  deriving DecidableEq, Repr

-- 第9条第1款（i_16）：上游抽取省略「依照本法和《中华人民共和国税收征收管理法》的规定」，
-- 收窄带投影映射至已抽取区间，并将遗漏的跨法依据单独作无投影字符映射。
@[legal_model] def art9p1Model : LegalModel (List CollectionPilotNormClause) :=
  art9p1.literalModel
    "资源税由税务机关征收管理（不含上游抽取省略的「依照本法和《中华人民共和国税收征收管理法》的规定」依据限定）。"
    "仅核对第9条第1款上游已提取部分；跨法依据另作无投影字符映射。"
    [.art9p1TaxAuthoritySubject, .art9p1CollectionVerb]

@[legal_model] def art9p1Mapping : LegalModel.EnumerationMapping art9p1Model :=
  art9p1Model.mapAtoms
    [("资源税由税务机关", .art9p1TaxAuthoritySubject),
     ("征收管理。", .art9p1CollectionVerb)]

@[norm_projection] def art9p1Projection : LegalModel.EnumerationProjection art9p1Model :=
  art9p1Mapping.statement .authority "税务机关"
    (decode := fun text => do
      guard (text == "征收管理资源税")
      let a ← art9p1Mapping.decode "资源税由税务机关"
      let b ← art9p1Mapping.decode "征收管理。"
      return a ++ b)

/-- 第9条第1款上游抽取省略的征管法定依据（无投影字符映射，诚实反映上游缺口）。 -/
@[legal_model] def art9p1BasisGapModel : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 9) "1"
    "依照本法和《中华人民共和国税收征收管理法》的规定").literalModel
    "税务机关征收管理资源税须同时依照《资源税法》和《中华人民共和国税收征收管理法》的规定。"
    "上游抽取记录 i_16 省略该两法依据；仅作无投影字符映射，不将第9条伪报为完整通过。"
    [.art9p1StatutoryBasisGap]

@[legal_model] def art9p1BasisGapMapping : LegalModel.EnumerationMapping art9p1BasisGapModel :=
  art9p1BasisGapModel.mapSingleExplicit
    "依照本法和《中华人民共和国税收征收管理法》的规定"
    [.art9p1StatutoryBasisGap]

-- 第9条第2款（i_17）
@[legal_model] def art9p2Model : LegalModel (List CollectionPilotNormClause) :=
  art9p2.literalModel
    "税务机关与自然资源等相关部门应当建立工作配合机制，加强资源税征收管理。"
    "仅核对第9条第2款。"
    [.art9p2CooperationDuty]

@[legal_model] def art9p2Mapping : LegalModel.EnumerationMapping art9p2Model :=
  art9p2Model.mapSingleExplicit
    "税务机关与自然资源等相关部门应当建立工作配合机制，加强资源税征收管理。"
    [.art9p2CooperationDuty]

@[norm_projection] def art9p2Projection : LegalModel.EnumerationProjection art9p2Model :=
  art9p2Mapping.statement .duty "税务机关与自然资源等相关部门"
    (decode := art9p2Mapping.decodeExact
      "建立工作配合机制，加强资源税征收管理"
      "税务机关与自然资源等相关部门应当建立工作配合机制，加强资源税征收管理。")

-- 第10条第1款（i_18）
@[legal_model] def art10p1Model : LegalModel (List CollectionPilotNormClause) :=
  art10p1.literalModel
    "界定销售与自用应税产品的纳税义务发生时间。"
    "仅核对第10条第1款。"
    [.art10p1ObligationTiming]

@[legal_model] def art10p1Mapping : LegalModel.EnumerationMapping art10p1Model :=
  art10p1Model.mapSingleExplicit
    "纳税人销售应税产品，纳税义务发生时间为收讫销售款或者取得索取销售款凭据的当日；自用应税产品的，纳税义务发生时间为移送应税产品的当日。"
    [.art10p1ObligationTiming]

@[norm_projection] def art10p1Projection : LegalModel.EnumerationProjection art10p1Model :=
  art10p1Mapping.statement .procedure "纳税人"
    (decode := art10p1Mapping.decodeExact
      "纳税义务发生时间为收讫销售款或者取得索取销售款凭据的当日；自用应税产品的，纳税义务发生时间为移送应税产品的当日"
      "纳税人销售应税产品，纳税义务发生时间为收讫销售款或者取得索取销售款凭据的当日；自用应税产品的，纳税义务发生时间为移送应税产品的当日。")
    (prerequisites := ["销售应税产品或自用应税产品"])
    (proceduralTiming := some "收讫销售款或者取得索取销售款凭据的当日；移送应税产品的当日")

-- 第11条第1款（i_19）
@[legal_model] def art11p1Model : LegalModel (List CollectionPilotNormClause) :=
  art11p1.literalModel
    "纳税人应当向应税产品开采地或者生产地的税务机关申报缴纳资源税。"
    "仅核对第11条第1款。"
    [.art11p1FilingVenue]

@[legal_model] def art11p1Mapping : LegalModel.EnumerationMapping art11p1Model :=
  art11p1Model.mapSingleExplicit
    "纳税人应当向应税产品开采地或者生产地的税务机关申报缴纳资源税。"
    [.art11p1FilingVenue]

@[norm_projection] def art11p1Projection : LegalModel.EnumerationProjection art11p1Model :=
  art11p1Mapping.statement .duty "纳税人"
    (decode := art11p1Mapping.decodeExact
      "向应税产品开采地或者生产地的税务机关申报缴纳资源税"
      "纳税人应当向应税产品开采地或者生产地的税务机关申报缴纳资源税。")

-- 第12条第1款（i_20）
@[legal_model] def art12p1Model : LegalModel (List CollectionPilotNormClause) :=
  art12p1.literalModel
    "资源税按月或按季申报缴纳，不能按固定期限计算缴纳的可按次申报缴纳。"
    "仅核对第12条第1款。"
    [.art12p1FilingPeriodModes]

@[legal_model] def art12p1Mapping : LegalModel.EnumerationMapping art12p1Model :=
  art12p1Model.mapSingleExplicit
    "资源税按月或者按季申报缴纳；不能按固定期限计算缴纳的，可以按次申报缴纳。"
    [.art12p1FilingPeriodModes]

@[norm_projection] def art12p1Projection : LegalModel.EnumerationProjection art12p1Model :=
  art12p1Mapping.statement .procedure "纳税人"
    (decode := art12p1Mapping.decodeExact
      "按月或者按季申报缴纳资源税；不能按固定期限计算缴纳的，可以按次申报缴纳"
      "资源税按月或者按季申报缴纳；不能按固定期限计算缴纳的，可以按次申报缴纳。")

-- 第12条第2款（i_21）
@[legal_model] def art12p2Model : LegalModel (List CollectionPilotNormClause) :=
  art12p2.literalModel
    "按月或按季自终了之日起十五日内、按次自纳税义务发生之日起十五日内申报缴税。"
    "仅核对第12条第2款。"
    [.art12p2FifteenDayDeadline]

@[legal_model] def art12p2Mapping : LegalModel.EnumerationMapping art12p2Model :=
  art12p2Model.mapSingleExplicit
    "纳税人按月或者按季申报缴纳的，应当自月度或者季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款；按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款。"
    [.art12p2FifteenDayDeadline]

@[norm_projection] def art12p2Projection : LegalModel.EnumerationProjection art12p2Model :=
  art12p2Mapping.statement .procedure "纳税人"
    (decode := art12p2Mapping.decodeExact
      "自月度或者季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款；按次申报缴纳的，自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款"
      "纳税人按月或者按季申报缴纳的，应当自月度或者季度终了之日起十五日内，向税务机关办理纳税申报并缴纳税款；按次申报缴纳的，应当自纳税义务发生之日起十五日内，向税务机关办理纳税申报并缴纳税款。")
    (proceduralTiming := some "月度或者季度终了之日起十五日内；纳税义务发生之日起十五日内")

-- 第13条第1款（i_22）
@[legal_model] def art13p1Model : LegalModel (List CollectionPilotNormClause) :=
  art13p1.literalModel
    "纳税人、税务机关及其工作人员违反本法规定的，依法追究法律责任。"
    "仅核对第13条第1款。"
    [.art13p1LegalLiabilityReferral]

@[legal_model] def art13p1Mapping : LegalModel.EnumerationMapping art13p1Model :=
  art13p1Model.mapSingleExplicit
    "纳税人、税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任。"
    [.art13p1LegalLiabilityReferral]

@[norm_projection] def art13p1Projection : LegalModel.EnumerationProjection art13p1Model :=
  art13p1Mapping.statement .penalty "纳税人、税务机关及其工作人员"
    (decode := art13p1Mapping.decodeExact
      "违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任"
      "纳税人、税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任。")
    (prerequisites := ["违反本法规定"])

-- 第14条第1款前句（i_23[0]）
@[legal_model] def art14p1s1Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 14) "1"
    "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。").literalModel
    "国务院对取用地表水或地下水的单位和个人试点征收水资源税。"
    "仅核对第14条第1款前句。"
    [.art14p1WaterTaxPilotPower]

@[legal_model] def art14p1s1Mapping : LegalModel.EnumerationMapping art14p1s1Model :=
  art14p1s1Model.mapSingleExplicit
    "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。"
    [.art14p1WaterTaxPilotPower]

@[norm_projection] def art14p1s1Projection : LegalModel.EnumerationProjection art14p1s1Model :=
  art14p1s1Mapping.statement .authority "国务院"
    (decode := art14p1s1Mapping.decodeExact
      "对取用地表水或者地下水的单位和个人试点征收水资源税"
      "国务院根据国民经济和社会发展需要，依照本法的原则，对取用地表水或者地下水的单位和个人试点征收水资源税。")
    (prerequisites := ["根据国民经济和社会发展需要", "依照本法的原则"])
    (territorialScope := some "取用地表水或者地下水的单位和个人")

-- 第14条第1款后句（i_23[1]）
@[legal_model] def art14p1s2Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 14) "1"
    "征收水资源税的，停止征收水资源费。").literalModel
    "征收水资源税的，停止征收水资源费。"
    "仅核对第14条第1款后句。"
    [.art14p1StopWaterFeeEffect]

@[legal_model] def art14p1s2Mapping : LegalModel.EnumerationMapping art14p1s2Model :=
  art14p1s2Model.mapSingleExplicit
    "征收水资源税的，停止征收水资源费。"
    [.art14p1StopWaterFeeEffect]

@[norm_projection] def art14p1s2Projection : LegalModel.EnumerationProjection art14p1s2Model :=
  art14p1s2Mapping.statement .effect "征收水资源税的"
    (decode := art14p1s2Mapping.decodeExact
      "停止征收水资源费"
      "征收水资源税的，停止征收水资源费。")
    (prerequisites := ["征收水资源税"])

-- 第14条第2款（i_24）
@[legal_model] def art14p2Model : LegalModel (List CollectionPilotNormClause) :=
  art14p2.literalModel
    "水资源税根据当地水资源状况、取用水类型和经济发展等情况实行差别税率。"
    "仅核对第14条第2款。"
    [.art14p2DifferentialRates]

@[legal_model] def art14p2Mapping : LegalModel.EnumerationMapping art14p2Model :=
  art14p2Model.mapSingleExplicit
    "水资源税根据当地水资源状况、取用水类型和经济发展等情况实行差别税率。"
    [.art14p2DifferentialRates]

@[norm_projection] def art14p2Projection : LegalModel.EnumerationProjection art14p2Model :=
  art14p2Mapping.statement .other "水资源税"
    (decode := art14p2Mapping.decodeExact
      "根据当地水资源状况、取用水类型和经济发展等情况实行差别税率"
      "水资源税根据当地水资源状况、取用水类型和经济发展等情况实行差别税率。")

-- 第14条第3款（i_25）
@[legal_model] def art14p3Model : LegalModel (List CollectionPilotNormClause) :=
  art14p3.literalModel
    "水资源税试点实施办法由国务院规定，报全国人民代表大会常务委员会备案。"
    "仅核对第14条第3款。"
    [.art14p3PilotRulesProcedure]

@[legal_model] def art14p3Mapping : LegalModel.EnumerationMapping art14p3Model :=
  art14p3Model.mapSingleExplicit
    "水资源税试点实施办法由国务院规定，报全国人民代表大会常务委员会备案。"
    [.art14p3PilotRulesProcedure]

@[norm_projection] def art14p3Projection : LegalModel.EnumerationProjection art14p3Model :=
  art14p3Mapping.statement .procedure "国务院"
    (decode := art14p3Mapping.decodeExact
      "规定水资源税试点实施办法，报全国人民代表大会常务委员会备案"
      "水资源税试点实施办法由国务院规定，报全国人民代表大会常务委员会备案。")

-- 第14条第4款（i_26）
@[legal_model] def art14p4Model : LegalModel (List CollectionPilotNormClause) :=
  art14p4.literalModel
    "国务院自本法施行之日起五年内报告水资源税试点情况并及时提出修法建议。"
    "仅核对第14条第4款。"
    [.art14p4FiveYearReportDuty]

@[legal_model] def art14p4Mapping : LegalModel.EnumerationMapping art14p4Model :=
  art14p4Model.mapSingleExplicit
    "国务院自本法施行之日起五年内，就征收水资源税试点情况向全国人民代表大会常务委员会报告，并及时提出修改法律的建议。"
    [.art14p4FiveYearReportDuty]

@[norm_projection] def art14p4Projection : LegalModel.EnumerationProjection art14p4Model :=
  art14p4Mapping.statement .duty "国务院"
    (decode := art14p4Mapping.decodeExact
      "就征收水资源税试点情况向全国人民代表大会常务委员会报告，并及时提出修改法律的建议"
      "国务院自本法施行之日起五年内，就征收水资源税试点情况向全国人民代表大会常务委员会报告，并及时提出修改法律的建议。")
    (proceduralTiming := some "自本法施行之日起五年内")

-- 第15条第1款（i_27）
@[legal_model] def art15p1Model : LegalModel (List CollectionPilotNormClause) :=
  art15p1.literalModel
    "中外合作开采陆上、海上石油资源的企业依法缴纳资源税。"
    "仅核对第15条第1款。"
    [.art15p1CooperativeOilTaxDuty]

@[legal_model] def art15p1Mapping : LegalModel.EnumerationMapping art15p1Model :=
  art15p1Model.mapSingleExplicit
    "中外合作开采陆上、海上石油资源的企业依法缴纳资源税。"
    [.art15p1CooperativeOilTaxDuty]

@[norm_projection] def art15p1Projection : LegalModel.EnumerationProjection art15p1Model :=
  art15p1Mapping.statement .duty "中外合作开采陆上、海上石油资源的企业"
    (decode := art15p1Mapping.decodeExact
      "依法缴纳资源税"
      "中外合作开采陆上、海上石油资源的企业依法缴纳资源税。")

-- 第15条第2款前句（i_28[0]）
@[legal_model] def art15p2s1Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 15) "2"
    "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的，在该合同有效期内，继续依照国家有关规定缴纳矿区使用费，不缴纳资源税；").literalModel
    "2011年11月1日前已依法订立的中外合作开采石油合同有效期内继续缴纳矿区使用费，不缴纳资源税。"
    "仅核对第15条第2款前句。"
    [.art15p2GrandfatheredFeeExemption]

@[legal_model] def art15p2s1Mapping : LegalModel.EnumerationMapping art15p2s1Model :=
  art15p2s1Model.mapSingleExplicit
    "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的，在该合同有效期内，继续依照国家有关规定缴纳矿区使用费，不缴纳资源税；"
    [.art15p2GrandfatheredFeeExemption]

@[norm_projection] def art15p2s1Projection : LegalModel.EnumerationProjection art15p2s1Model :=
  art15p2s1Mapping.statement .exemption
    "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的企业"
    (decode := art15p2s1Mapping.decodeExact
      "继续依照国家有关规定缴纳矿区使用费，不缴纳资源税"
      "2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同的，在该合同有效期内，继续依照国家有关规定缴纳矿区使用费，不缴纳资源税；")
    (prerequisites := ["2011年11月1日前已依法订立中外合作开采陆上、海上石油资源合同"])
    (proceduralTiming := some "在该合同有效期内")

-- 第15条第2款后句（i_28[1]）
@[legal_model] def art15p2s2Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 15) "2"
    "合同期满后，依法缴纳资源税。").literalModel
    "合同期满后，依法缴纳资源税。"
    "仅核对第15条第2款后句。"
    [.art15p2PostExpiryTaxDuty]

@[legal_model] def art15p2s2Mapping : LegalModel.EnumerationMapping art15p2s2Model :=
  art15p2s2Model.mapSingleExplicit
    "合同期满后，依法缴纳资源税。"
    [.art15p2PostExpiryTaxDuty]

@[norm_projection] def art15p2s2Projection : LegalModel.EnumerationProjection art15p2s2Model :=
  art15p2s2Mapping.statement .duty "合同期满后的企业"
    (decode := art15p2s2Mapping.decodeExact
      "依法缴纳资源税"
      "合同期满后，依法缴纳资源税。")
    (prerequisites := ["合同期满"])
    (proceduralTiming := some "合同期满后")

-- 第17条第1款前句（i_30[0]）
@[legal_model] def art17p1s1Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 17) "1"
    "本法自2020年9月1日起施行。").literalModel
    "本法自2020年9月1日起施行。"
    "仅核对第17条第1款前句。"
    [.art17p1CommencementEffect]

@[legal_model] def art17p1s1Mapping : LegalModel.EnumerationMapping art17p1s1Model :=
  art17p1s1Model.mapSingleExplicit
    "本法自2020年9月1日起施行。"
    [.art17p1CommencementEffect]

@[norm_projection] def art17p1s1Projection : LegalModel.EnumerationProjection art17p1s1Model :=
  art17p1s1Mapping.statement .effect "本法"
    (decode := art17p1s1Mapping.decodeExact
      "自2020年9月1日起施行"
      "本法自2020年9月1日起施行。")
    (proceduralTiming := some "2020年9月1日")

-- 第17条第1款后句（i_30[1]）
@[legal_model] def art17p1s2Model : LegalModel (List CollectionPilotNormClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_056", "2019-08-26"⟩ (.ordinary 17) "1"
    "1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。").literalModel
    "1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。"
    "仅核对第17条第1款后句。"
    [.art17p1RepealEffect]

@[legal_model] def art17p1s2Mapping : LegalModel.EnumerationMapping art17p1s2Model :=
  art17p1s2Model.mapSingleExplicit
    "1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。"
    [.art17p1RepealEffect]

@[norm_projection] def art17p1s2Projection : LegalModel.EnumerationProjection art17p1s2Model :=
  art17p1s2Mapping.statement .effect "《中华人民共和国资源税暂行条例》"
    (decode := art17p1s2Mapping.decodeExact
      "同时废止"
      "1993年12月25日国务院发布的《中华人民共和国资源税暂行条例》同时废止。")
    (proceduralTiming := some "2020年9月1日")

-- 第17条第2款（i_31）：固定分条语料文末「附：」指向本法所附《资源税税目税率表》（表格正文未序列化于第017条.md）
@[legal_model] def art17p2Model : LegalModel (List CollectionPilotNormClause) :=
  art17p2.literalModel
    "第17条文末「附：」标引本法所附《资源税税目税率表》。"
    "仓内固定分条文本 `第017条.md` 仅保留「附：」标题，所附《资源税税目税率表》正文未序列化于该分条文件。"
    [.art17p2ScheduleAppendixMarker]

@[legal_model] def art17p2Mapping : LegalModel.EnumerationMapping art17p2Model :=
  art17p2Model.mapSingleExplicit "附" [.art17p2ScheduleAppendixMarker]

@[norm_projection] def art17p2Projection : LegalModel.EnumerationProjection art17p2Model :=
  art17p2Mapping.statement .other "附"
    (decode := art17p2Mapping.decodeExact "附" "附")

/-! ## 第10至12条：分别记录同一笔税款的申报与缴款日期、受理机关。
限本法施行期间适用本法的应税事项，按已确定的事件和申报方式核对原始征期，不判断节假日顺延、延期或追责。 -/

@[legal_model] def periodAnchor (tr : DisposalTrigger) (event : Ymd)
    (mode : FilingPeriodMode) : Option Ymd :=
  (taxObligationDateModel.expected tr event).map fun d =>
    match mode with
    | .perTransaction => d
    | .monthly => ⟨d.year, d.month, daysInMonth d.year d.month⟩
    | .quarterly =>
      let last := ((d.month + 2) / 3) * 3
      ⟨d.year, last, daysInMonth d.year last⟩

@[legal_model] def periodAnchorModel :
    LegalModel (DisposalTrigger → Ymd → FilingPeriodMode → Option Ymd) :=
  art12p2.literalModel
    "第10条确定的当日用于按次起算，按月或按季则取该日所在自然月或季度的末日。"
    "仅处理已核实应税的事件。收款与凭据日期的适用选择另核，无效日期不生成起算日。"
    periodAnchor
    (externalFacts := ["适用的应税事件及日期、申报周期。"])

theorem transaction_anchor_iff (tr : DisposalTrigger) (d a : Ymd) :
    periodAnchorModel.expected tr d .perTransaction = some a ↔ d.valid = true ∧ a = d := by
  simpa [periodAnchorModel, LawSource.SourceText.literalModel, LegalModel.literal,
    periodAnchor] using taxObligationDate_some_iff tr d a

theorem quarter_anchor_bounds (tr : DisposalTrigger) (d a : Ymd)
    (h : periodAnchorModel.expected tr d .quarterly = some a) :
    d.valid = true ∧ a.year = d.year ∧ a.month % 3 = 0 ∧
      d.month ≤ a.month ∧ a.month < d.month + 3 ∧ a.month ≤ 12 ∧
      a.day = daysInMonth d.year a.month := by
  change periodAnchor tr d .quarterly = some a at h
  unfold periodAnchor at h
  rw [Option.map_eq_some_iff] at h
  obtain ⟨e, he, rfl⟩ := h
  obtain ⟨hv, rfl⟩ := (taxObligationDate_some_iff tr d e).mp he
  refine ⟨hv, rfl, ?_, ?_, ?_, ?_, rfl⟩
  all_goals
    simp [Ymd.valid] at hv
    dsimp
    omega

/-- 一次办理的证据。缺日期不等于查明逾期。 -/
@[legal_model] structure Handling where
  date : Option Ymd
  taxAuthority : FactStatus
  extractionPlace : FactStatus
  productionPlace : FactStatus

@[legal_model] def handlingCheck (mode : FilingPeriodMode) (anchor : Option Ymd)
    (act : Handling) : FactStatus :=
  let venue := filingVenueModel.expected act.taxAuthority act.extractionPlace act.productionPlace
  venue.and (match anchor, act.date with
    | some a, some d => filingDeadlineModel.expected mode a d
    | _, _ => .undetermined)

@[legal_model] def handlingModel :
    LegalModel (FilingPeriodMode → Option Ymd → Handling → FactStatus) :=
  art11p1.literalModel
    "申报和缴款各核对开采地或生产地税务机关，并分别核对第12条第2款期间。"
    "地点与期间各自可排除符合性，缺日或倒置本身不能证明迟延。"
    handlingCheck
    (externalFacts := ["办理日期及受理机关的税务机关身份、开采地与生产地联系。"])

theorem handling_missing_date_iff (m : FilingPeriodMode) (a : Option Ymd) (t e p : FactStatus) :
    handlingModel.expected m a ⟨none, t, e, p⟩ = .negated ↔
      t = .negated ∨ (e = .negated ∧ p = .negated) := by
  cases a <;> change (filingVenueModel.expected t e p).and .undetermined = .negated ↔ _
  all_goals simp [FactStatus.and_eq_negated_iff, filingVenue_negated_iff]

@[legal_model] def jointFiling (tr : DisposalTrigger) (event : Ymd) (mode : FilingPeriodMode)
    (fixed : FactStatus) (declaration payment : Handling) : FactStatus :=
  let a := periodAnchorModel.expected tr event mode
  (filingPeriodModeModel.expected mode fixed).and
    ((handlingModel.expected mode a declaration).and (handlingModel.expected mode a payment))

@[legal_model] def jointFilingModel :
    LegalModel (DisposalTrigger → Ymd → FilingPeriodMode → FactStatus → Handling → Handling →
      FactStatus) :=
  art12p2.literalModel
    "按第12条第1款核方式，第10条定事件，第11条核各自属地，第12条第2款要求申报和缴款均在期限内。"
    "只核所选方式下的未调整期间，不据此确定实际滞纳责任。"
    jointFiling
    (externalFacts := ["事件和周期、能否按固定期限计算缴纳、申报和缴款两次办理的证据。"])

theorem joint_filing_iff (tr : DisposalTrigger) (d : Ymd) (m : FilingPeriodMode)
    (f : FactStatus) (x y : Handling) :
    let a := periodAnchorModel.expected tr d m
    jointFilingModel.expected tr d m f x y = .established ↔
      filingPeriodModeModel.expected m f = .established ∧
      handlingModel.expected m a x = .established ∧ handlingModel.expected m a y = .established := by
  simp only [jointFilingModel, LawSource.SourceText.literalModel, LegalModel.literal,
    jointFiling, FactStatus.and_eq_established_iff]

theorem joint_filing_failed_iff (tr : DisposalTrigger) (d : Ymd) (m : FilingPeriodMode)
    (f : FactStatus) (x y : Handling) :
    let a := periodAnchorModel.expected tr d m
    jointFilingModel.expected tr d m f x y = .negated ↔
      filingPeriodModeModel.expected m f = .negated ∨
      handlingModel.expected m a x = .negated ∨ handlingModel.expected m a y = .negated := by
  simp only [jointFilingModel, LawSource.SourceText.literalModel, LegalModel.literal,
    jointFiling, FactStatus.and_eq_negated_iff]

theorem joint_filing_pending_iff (tr : DisposalTrigger) (d : Ymd) (m : FilingPeriodMode)
    (f : FactStatus) (x y : Handling) :
    let a := periodAnchorModel.expected tr d m
    let permit := filingPeriodModeModel.expected m f
    let filed := handlingModel.expected m a x
    let paid := handlingModel.expected m a y
    jointFilingModel.expected tr d m f x y = .undetermined ↔
      permit ≠ .negated ∧ filed ≠ .negated ∧ paid ≠ .negated ∧
      (permit = .undetermined ∨ filed = .undetermined ∨ paid = .undetermined) := by
  have aux (p x y : FactStatus) :
      p.and (x.and y) = .undetermined ↔
        p ≠ .negated ∧ x ≠ .negated ∧ y ≠ .negated ∧
        (p = .undetermined ∨ x = .undetermined ∨ y = .undetermined) := by
    cases p <;> cases x <;> cases y <;> decide
  exact aux _ _ _

theorem handling_on_time_iff (m : FilingPeriodMode) (a d last : Ymd) (t e p : FactStatus)
    (ha : a.valid = true) (hd : d.valid = true) (ho : d.lt a = false)
    (hl : a.addDays? 15 = some last) :
    handlingModel.expected m (some a) ⟨some d, t, e, p⟩ = .established ↔
      (t = .established ∧ (e = .established ∨ p = .established)) ∧ d.le last = true := by
  change (filingVenueModel.expected t e p).and (filingWithinFifteenDays m a d) = .established ↔ _
  rw [FactStatus.and_eq_established_iff, filingVenue_established_iff]
  simp [filingWithinFifteenDays, ha, hd, ho, hl, FactStatus.ofBool_eq_established_iff]

theorem leap_month_and_quarter :
    periodAnchorModel.expected .saleProceedsReceived ⟨2024, 2, 5⟩ .monthly =
      some ⟨2024, 2, 29⟩ ∧
    periodAnchorModel.expected .saleProceedsReceived ⟨2024, 2, 5⟩ .quarterly =
      some ⟨2024, 3, 31⟩ ∧
    periodAnchorModel.expected .saleProceedsReceived ⟨2024, 2, 5⟩ .perTransaction =
      some ⟨2024, 2, 5⟩ ∧
    periodAnchorModel.expected .saleProceedsReceived ⟨2023, 2, 29⟩ .quarterly = none := by
  decide

theorem separate_payment_cutoff :
    let check := jointFilingModel.expected .saleVoucherObtained ⟨2024, 10, 2⟩ .quarterly .established
    let filed : Handling := ⟨some ⟨2025, 1, 14⟩, .established, .established, .negated⟩
    let paid : Handling := ⟨some ⟨2025, 1, 15⟩, .established, .established, .negated⟩
    let late : Handling := { paid with date := some ⟨2025, 1, 16⟩ }
    check filed paid = .established ∧ check filed late = .negated ∧
      check late paid = .negated ∧ check filed { paid with date := none } = .undetermined ∧
      check filed { paid with extractionPlace := .negated } = .negated ∧
      check filed { paid with extractionPlace := .undetermined } = .undetermined ∧
      check filed { late with taxAuthority := .undetermined } = .negated ∧
      check filed { paid with date := some ⟨2025, 1, 32⟩ } = .undetermined ∧
      check filed { paid with date := none, taxAuthority := .negated } = .negated := by
  decide

theorem transaction_permission_pending :
    let check := jointFilingModel.expected .selfUseTransferred ⟨2024, 6, 3⟩ .perTransaction
    let act : Handling := ⟨some ⟨2024, 6, 18⟩, .established, .negated, .established⟩
    check .negated act act = .established ∧ check .established act act = .negated ∧
      check .undetermined act act = .undetermined ∧
      check .undetermined act { act with date := some ⟨2024, 6, 19⟩ } = .negated ∧
      check .negated act { act with date := some ⟨2024, 6, 2⟩ } = .undetermined := by
  decide

theorem monthly_anchor_iff (tr : DisposalTrigger) (d a : Ymd) :
    periodAnchorModel.expected tr d .monthly = some a ↔
      d.valid = true ∧ a = ⟨d.year, d.month, daysInMonth d.year d.month⟩ := by
  change periodAnchor tr d .monthly = some a ↔ _
  simp [periodAnchor, Option.map_eq_some_iff, taxObligationDate_some_iff]
  constructor
  · rintro ⟨_, ⟨hv, rfl⟩, rfl⟩
    exact ⟨hv, rfl⟩
  · rintro ⟨hv, rfl⟩
    exact ⟨d, ⟨hv, rfl⟩, rfl⟩

theorem invalid_event_no_anchor (tr : DisposalTrigger) (d : Ymd) (m : FilingPeriodMode)
    (h : d.valid = false) : periodAnchorModel.expected tr d m = none := by
  change periodAnchor tr d m = none
  simp [periodAnchor, taxObligationDate_invalid_none tr d h]

/-- 有效事件日一定有季末，不能用缺失起算日避开季末边界检查。 -/
theorem quarter_anchor_exists_iff (tr : DisposalTrigger) (d : Ymd) :
    (∃ a, periodAnchorModel.expected tr d .quarterly = some a) ↔ d.valid = true := by
  constructor
  · rintro ⟨a, ha⟩
    exact (quarter_anchor_bounds tr d a ha).1
  · intro hv
    change ∃ a, periodAnchor tr d .quarterly = some a
    unfold periodAnchor
    rw [(taxObligationDate_some_iff tr d d).mpr ⟨hv, rfl⟩]
    exact ⟨_, rfl⟩

/-- 按季申报已经合格时，直接从缴款证据判定联合结果。
日期缺失、无效或倒置时，仍须保留独立的机关和属地证据。 -/
theorem quarterly_payment_after_filing (tr : DisposalTrigger) (event a last : Ymd)
    (fixed : FactStatus) (filed paid : Handling)
    (anchor : periodAnchorModel.expected tr event .quarterly = some a)
    (valid : a.valid = true) (deadline : a.addDays? 15 = some last)
    (ok : handlingModel.expected .quarterly (some a) filed = .established) :
    jointFilingModel.expected tr event .quarterly fixed filed paid =
      (paid.taxAuthority.and (paid.extractionPlace.or paid.productionPlace)).and
        (match paid.date with
         | none => .undetermined
         | some d => if d.valid && !d.lt a then FactStatus.ofBool (d.le last)
                     else .undetermined) := by
  change jointFiling tr event .quarterly fixed filed paid = _
  unfold jointFiling
  rw [anchor]
  dsimp only
  rw [ok, (filingPeriodMode_fixed_established fixed).2]
  have unit (x : FactStatus) : FactStatus.established.and x = x := by cases x <;> rfl
  rw [unit, unit]
  rcases paid with ⟨date, t, e, p⟩
  cases date with
  | none => rfl
  | some d =>
    change
      (filingVenueCompliant t e p).and (filingWithinFifteenDays .quarterly a d) = _
    simp [filingWithinFifteenDays, valid, deadline, filingVenueCompliant]
    cases d.valid <;> cases d.lt a <;> simp

end CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot
