import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Constitutional.Organization.Authority
import CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFiling
import CnLaw.Semantics.Economic.Taxation.VehiclePurchaseTaxBase

/-!
# 《中华人民共和国车辆购置税法》税率计算、汇率折算、减免税、退税与征收管理（第4、5、8、9、10、13条第2款、14至19条）

对应全国目录 `cn_05_054`（2018年12月29日第十三届全国人民代表大会常务委员会第七次会议通过、
固定版别 `2018-12-29`，2019年7月1日起施行）。全部条文引文逐字核对自仓内固定全文
`corpus/national/cn_05_054/articles/`。

本模块位于本法权威目录 `CnLaw/Semantics/Economic/Taxation/`，承接既有模块
`VehicleAcquisitionFiling`（第1、3、11、12、13条第1款）与 `VehiclePurchaseTaxBase`
（第2、6、7条），补齐其余全部 12 处条款的三值（`FactStatus`）可执行规则、精确有理数与
公历日历算术模型、全称刻画定理及逐条 `@[norm_projection]` 机器核验投影，使全法 19 条
均具备形式化规则覆盖与逐条原文对照。

## 核心规则与显性边界
1. **第4条、第5条（10% 法定税率与应纳税额计算）**：
   - 法定税率为精确有理数 10%（`1 / 10`）；
   - 应纳税额以精确的 `1/10` 分为单位（不作提前整除截断），且与 `VehiclePurchaseTaxBase.taxBase6`
     串联时，对自产无同类售价或受赠等无凭证价格情形严格保持失败关闭（`none`），绝不静默按 0 元计税。
2. **第8条（外汇结算价款折算人民币）**：
   - 以精确正有理数 `(rateNum, rateDen)` 表示申报纳税之日的人民币汇率中间价，
     零或非正汇率分子/分母失败关闭（`none`），杜绝浮点误差。
3. **第9条（五类法定免征车辆与国务院减免权报全国人大常委会备案）**：
   - 第1款完整刻画五类免税车辆及法定前提（如驻华使领馆及国际组织机构须依法免税且自用、
     军警车辆须列入装备订货计划、国家综合性消防救援车辆须悬挂应急救援专用号牌等）；
   - 第2款分立刻画国务院在国民经济和社会发展需要下的减免授权与报全国人大常委会备案义务。
4. **第10条（税务机关负责征收 — 诚实保留上游模态差异）**：
   - 正面规则确认车辆购置税专属税务机关征收、排除其他机关越权征收；
   - 因上游规范快照 `CnLawNational.N.Economic.S054.i_10[0]` 将强制性“负责征收”标为 `.power`
     （无“可以/有权”授权词），依 N-保真原则仅保留 100% 逐字文本映射而不附 `@[norm_projection]`。
5. **第13条第2款（公安交管电子信息核对与注册登记）**：
   - 须具备税务机关提供的完税**或**免税电子信息且与申请登记车辆信息核对无误，方可依法办理注册登记。
6. **第14条、第15条（免减税条件消失补税与退车退税 — 公历“每满一年扣减百分之十”）**：
   - 复用 `CnLaw.TimePeriod.Ymd`（`valid`、`le`、`addYearsClamped?`）按真实公历周年计算
     `fullYearsElapsed?`（含闰日 `2月29日` 顺应夹取），杜绝 365 天近似；
   - 非法日期或起止倒置失败关闭（`none`），满 10 年及以上准确封顶扣减至 0（无自然数下溢）。
7. **第16至19条（多部门信息共享、征收管理转致、法律责任与 2019-07-01 施行暨废止旧条例）**：
   - 第16条明列税务、公安、商务、海关、工业和信息化五部门并保留“等部门”开放外延说明；
   - 第17条、第18条分别刻画本法与税收征收管理法的双重遵循与三类责任主体；
   - 第19条以 `Ymd` 精确刻画 2019 年 7 月 1 日施行及 2000 年《车辆购置税暂行条例》同时废止边界。
-/

namespace CnLaw.Semantics.Economic.Taxation.VehiclePurchaseTaxRateReliefAndAdmin

open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.Interpretation CnLaw.TimePeriod
open CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFiling
open CnLaw.Semantics.VehiclePurchaseTaxBase

@[legal_auxiliary "三值逻辑合取否定充要条件，不涉及具体法律判断"]
private theorem fs_and_eq_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取成立充要条件，不涉及具体法律判断"]
private theorem fs_or_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取否定充要条件，不涉及具体法律判断"]
private theorem fs_or_eq_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑列表全合取否定充要条件，不涉及具体法律判断"]
private theorem fs_all_eq_negated_iff : ∀ (xs : List FactStatus),
    FactStatus.all xs = .negated ↔ ∃ x ∈ xs, x = .negated
  | [] => by simp [FactStatus.all]
  | x :: xs => by
    simp only [FactStatus.all, fs_and_eq_negated_iff, List.mem_cons, exists_eq_or_imp,
      fs_all_eq_negated_iff]

/-! ## 公历“每满一年”与“每满一年扣减百分之十”精确原语（供第14、15条复用） -/

/-- 按真实公历日期计算自 `startDate` 至 `endDate` 已满完整公历年数：
- 任一日期非法或 `endDate < startDate` 时失败关闭返回 `none`；
- 借助 `Ymd.addYearsClamped?` 处理闰日（2月29日）对应非闰年2月28日周年。 -/
@[legal_auxiliary "公历周年计算纯日历原语，服务第14条与第15条的“每满一年”扣减计算"]
def fullYearsElapsed? (startDate endDate : Ymd) : Option Nat :=
  if !startDate.valid || !endDate.valid || !startDate.le endDate then none
  else
    let raw := endDate.year - startDate.year
    match startDate.addYearsClamped? raw with
    | some anniversary =>
        if anniversary.le endDate then some raw else some (raw - 1)
    | none => none

/-- 每满一年扣减 10% 后保留的十分位数（0..10），满 10 年及以上封顶扣减至 0，无自然数下溢。 -/
@[legal_auxiliary "“每满一年扣减百分之十”的十分位留存系数（10 - min 10 years），纯算术辅助"]
def remainingTenthsAfterAnnualReduction (fullYears : Nat) : Nat :=
  10 - Nat.min 10 fullYears

/-- 以精确 `1/10` 分为单位计算基准金额（分）经“每满一年扣减百分之十”后的剩余值。 -/
@[legal_auxiliary "以 1/10 分为精确单位计算逐年扣减 10% 后的金额，避免提前整除截断"]
def applyAnnualTenPercentReductionTenths (baseFen fullYears : Nat) : Nat :=
  baseFen * remainingTenthsAfterAnnualReduction fullYears

/-! ## 第4条与第5条：10% 法定税率与应纳税额计算 -/

/-- 第4条法定税率：以精确分数 `(分子, 分母)` 表示，10% = `(10, 100)`（约分 `(1, 10)`）。 -/
@[legal_model] def art4TaxRatePercent : Nat := 10

@[legal_model] def art4RateModel : LegalModel Nat :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 4) "1"
    "车辆购置税的税率为百分之十。").literalModel
    "车辆购置税实行单一比例税率，法定税率为百分之十。"
    "不涵盖国务院依第9条第2款另行规定的阶段性减征情形。"
    art4TaxRatePercent

/-- 第5条应纳税额精确算术结果（单位：`1/10` 分）：
计税价格为 `baseFen` 分且税率为 10% 时，`taxDueTenthsOfFen = baseFen`（即 `baseFen / 10` 分）。 -/
@[legal_model] def art5TaxDueTenthsOfFen (taxBaseFen : Nat) : Nat :=
  taxBaseFen * art4TaxRatePercent / 10

/-- 将第5条应纳税额计算与第6条 `taxBase6` 串联：
当第6条未能确定计税价格（`none`）时，第5条严格失败关闭返回 `none`，不静默算出 0 元税款。 -/
@[legal_model] def art5TaxDueFromArt6 (i : BaseInputs) : Option Nat :=
  (taxBase6 i).map art5TaxDueTenthsOfFen

@[legal_model] def art5TaxCalcModel : LegalModel (BaseInputs → Option Nat) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 5) "1"
    "车辆购置税的应纳税额按照应税车辆的计税价格乘以税率计算。").literalModel
    "应纳税额等于计税价格乘以10%法定税率（精确到1/10分）；计税价格缺失时失败关闭为 none。"
    "税率取第4条10%，计税价格取第6条；减免税额及第7条核定应纳税额另核。"
    art5TaxDueFromArt6
    (supporting :=
      [.related art4RateModel.reading.source "第4条规定法定税率为百分之十。",
       .related VehiclePurchaseTaxBase.art6Model.reading.source "第6条规定四类应税车辆计税价格确定方式。"])

theorem art4_and_art5_exact_ten_percent (baseFen : Nat) :
    art4RateModel.expected = 10 ∧
    art5TaxDueTenthsOfFen baseFen = baseFen :=
  ⟨rfl, Nat.mul_div_cancel baseFen (by decide)⟩

theorem art5_from_art6_fail_closed_and_exact (i : BaseInputs) :
    (taxBase6 i = none → art5TaxDueFromArt6 i = none) ∧
    (∀ b, taxBase6 i = some b → art5TaxDueFromArt6 i = some b) := by
  refine ⟨?_, ?_⟩
  · intro h; simp [art5TaxDueFromArt6, h]
  · intro b h
    rw [art5TaxDueFromArt6, h]
    exact congrArg some (Nat.mul_div_cancel b (by decide))

/-! ## 第8条：外汇结算价款按申报纳税之日人民币汇率中间价折算 -/

/-- 第8条外汇折算输入：
- `fxPriceMinor`：外汇计价应税车辆价款（外币精确最小单位整数）；
- `midRateNum` / `midRateDen`：申报纳税之日人民币汇率中间价的正有理数表示；
- `settledInForeignCurrency`：是否以外汇结算价款；
- `usedFilingDayMidRate`：所用汇率是否为申报纳税之日的人民币汇率中间价。 -/
@[legal_model] structure Art8FxConversionFacts where
  settledInForeignCurrency : FactStatus
  usedFilingDayMidRate : FactStatus
  fxPriceMinor : Nat
  midRateNum : Nat
  midRateDen : Nat
  deriving DecidableEq, Repr

/-- 第8条外汇折算结果（精确正有理数 `(分子, 分母)`，避免浮点误差与提前取整）：
- `conversionRuleCompliant`：是否满足外汇结算且按申报纳税之日人民币汇率中间价折算；
- `rmbBaseRational`：折合成人民币后的计税价格有理数 `(fxPriceMinor * midRateNum, midRateDen)`；
- `rmbTaxDueRational`：按 10% 税率计算的人民币应纳税额有理数 `(fxPriceMinor * midRateNum, 10 * midRateDen)`。 -/
@[legal_model] structure Art8FxOutcome where
  conversionRuleCompliant : FactStatus
  rmbBaseRational : Option (Nat × Nat)
  rmbTaxDueRational : Option (Nat × Nat)
  deriving DecidableEq, Repr

@[legal_model] def art8Evaluate (f : Art8FxConversionFacts) : Art8FxOutcome :=
  let validRate : FactStatus :=
    if f.midRateNum = 0 ∨ f.midRateDen = 0 then .undetermined else .established
  let compliant := FactStatus.all [f.settledInForeignCurrency, f.usedFilingDayMidRate, validRate]
  if compliant = .established then
    let num := f.fxPriceMinor * f.midRateNum
    ⟨.established, some (num, f.midRateDen), some (num, 10 * f.midRateDen)⟩
  else
    ⟨compliant, none, none⟩

@[legal_model] def art8FxModel : LegalModel (Art8FxConversionFacts → Art8FxOutcome) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 8) "1"
    "纳税人以外汇结算应税车辆价款的，按照申报纳税之日的人民币汇率中间价折合成人民币计算缴纳税款。").literalModel
    "以外汇结算应税车辆价款时，须按申报纳税之日的人民币汇率中间价折算人民币计税；非正或缺失汇率失败关闭。"
    "汇率中间价取自中国人民银行授权公布口径，由外部核定为精确正有理数。"
    art8Evaluate
    (externalFacts := ["是否以外汇结算价款、所用汇率是否为申报纳税之日人民币汇率中间价及精确正有理数值。"])

theorem art8_fx_conversion_characterization (f : Art8FxConversionFacts) :
    ((art8Evaluate f).conversionRuleCompliant = .established ↔
      f.settledInForeignCurrency = .established ∧
      f.usedFilingDayMidRate = .established ∧
      0 < f.midRateNum ∧ 0 < f.midRateDen) ∧
    ((art8Evaluate f).conversionRuleCompliant = .negated ↔
      f.settledInForeignCurrency = .negated ∨ f.usedFilingDayMidRate = .negated) ∧
    ((art8Evaluate f).conversionRuleCompliant = .established →
      (art8Evaluate f).rmbBaseRational = some (f.fxPriceMinor * f.midRateNum, f.midRateDen) ∧
      (art8Evaluate f).rmbTaxDueRational = some (f.fxPriceMinor * f.midRateNum, 10 * f.midRateDen)) ∧
    ((art8Evaluate f).conversionRuleCompliant ≠ .established →
      (art8Evaluate f).rmbBaseRational = none ∧ (art8Evaluate f).rmbTaxDueRational = none) := by
  cases f with
  | mk s u fx num den =>
    refine ⟨?_, ?_, ?_, ?_⟩
    · dsimp only [art8Evaluate]
      by_cases h0 : num = 0 ∨ den = 0
      · simp only [h0, ↓reduceIte]
        have hne : FactStatus.all [s, u, .undetermined] ≠ .established := by
          cases s <;> cases u <;> decide
        simp only [hne, ↓reduceIte]
        exact ⟨False.elim, fun ⟨_, _, h1, h2⟩ => by omega⟩
      · simp only [h0, ↓reduceIte]
        have hpos : 0 < num ∧ 0 < den := by omega
        cases s <;> cases u <;> simp [FactStatus.all, FactStatus.and, hpos]
    · dsimp only [art8Evaluate]
      by_cases h0 : num = 0 ∨ den = 0
      · simp only [h0, ↓reduceIte]
        cases s <;> cases u <;> simp [FactStatus.all, FactStatus.and]
      · simp only [h0, ↓reduceIte]
        cases s <;> cases u <;> simp [FactStatus.all, FactStatus.and]
    · intro hEst
      dsimp only [art8Evaluate] at hEst ⊢
      by_cases hC : FactStatus.all [s, u, if num = 0 ∨ den = 0 then .undetermined else .established] = .established
      · simp [hC]
      · simp [hC] at hEst
    · intro hNe
      dsimp only [art8Evaluate] at hNe ⊢
      by_cases hC : FactStatus.all [s, u, if num = 0 ∨ den = 0 then .undetermined else .established] = .established
      · simp [hC] at hNe
      · simp [hC]

/-! ## 第9条：五类法定免征车辆与国务院减免税授权及备案 -/

/-- 第9条第1款明列的五类免征车辆购置税情形。 -/
@[legal_model, legal_non_action] inductive Art9ExemptCategory where
  | diplomaticMissionOrStaffSelfUse
  | militaryOrArmedPoliceEquipmentPlan
  | nationalFireRescueSpecialPlate
  | fixedEquipmentNonTransportSpecialOp
  | urbanPublicBusOrTrolley
  | otherVehicle
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第9条第1款明列五类法定免征情形以外的车辆，用于验证非列举车辆不依本款免征"]
  Art9ExemptCategory.otherVehicle

@[legal_model] def art9ExemptCategories : LegalModel (List Art9ExemptCategory) :=
  LegalModel.ofAtoms
    (Reading.literal
      ⟨⟨.registered "cn_05_054", "2018-12-29", .ordinary 9, "1"⟩,
       "下列车辆免征车辆购置税：\n（一）依照法律规定应当予以免税的外国驻华使馆、领事馆和国际组织驻华机构及其有关人员自用的车辆；\n（二）中国人民解放军和中国人民武装警察部队列入装备订货计划的车辆；\n（三）悬挂应急救援专用号牌的国家综合性消防救援车辆；\n（四）设有固定装置的非运输专用作业车辆；\n（五）城市公交企业购置的公共汽电车辆。"⟩
      "第9条第1款封闭列举五类法定免征车辆购置税情形，每类均须满足各自法定限定要件。"
      "国务院依第9条第2款规定的减征或其他免征情形不在本款列举范围内，另由 art9Para2Evaluate 判定。")
    [("依照法律规定应当予以免税的外国驻华使馆、领事馆和国际组织驻华机构及其有关人员自用的车辆",
        .diplomaticMissionOrStaffSelfUse),
     ("中国人民解放军和中国人民武装警察部队列入装备订货计划的车辆",
        .militaryOrArmedPoliceEquipmentPlan),
     ("悬挂应急救援专用号牌的国家综合性消防救援车辆",
        .nationalFireRescueSpecialPlate),
     ("设有固定装置的非运输专用作业车辆",
        .fixedEquipmentNonTransportSpecialOp),
     ("城市公交企业购置的公共汽电车辆",
        .urbanPublicBusOrTrolley)]

@[legal_model] def art9ExemptCategoryMapping :
    LegalModel.EnumerationMapping art9ExemptCategories :=
  art9ExemptCategories.mapAtoms
    [("依照法律规定应当予以免税的外国驻华使馆、领事馆和国际组织驻华机构及其有关人员自用的车辆",
        .diplomaticMissionOrStaffSelfUse),
     ("中国人民解放军和中国人民武装警察部队列入装备订货计划的车辆",
        .militaryOrArmedPoliceEquipmentPlan),
     ("悬挂应急救援专用号牌的国家综合性消防救援车辆",
        .nationalFireRescueSpecialPlate),
     ("设有固定装置的非运输专用作业车辆",
        .fixedEquipmentNonTransportSpecialOp),
     ("城市公交企业购置的公共汽电车辆",
        .urbanPublicBusOrTrolley)]

/-- 第9条第1款免税判定输入：
- `category`：拟主张的免税类别；
- `statutoryQualifiersMet`：该类别各项法定限定要件是否均已查明成立（例如外交车辆依法免税且自用、
  军警车辆列入装备订货计划、消防救援车辆悬挂专用号牌等）。 -/
@[legal_model] structure Art9Para1Facts where
  category : Art9ExemptCategory
  statutoryQualifiersMet : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art9Para1Exempt (f : Art9Para1Facts) : FactStatus :=
  match f.category with
  | .otherVehicle => .negated
  | _ => f.statutoryQualifiersMet

@[legal_model] def art9Para1Model : LegalModel (Art9Para1Facts → FactStatus) :=
  art9ExemptCategories.withExpected art9Para1Exempt
    "仅当车辆属于第9条第1款明列五类之一且具备相应法定要件时，依本款免征车辆购置税。"
    "不涵盖第9条第2款国务院另行规定的减免情形，且后续转让或改变用途不再符合条件时适用第14条。"

/-- 第9条第2款国务院规定减征或其他免征并报全国人大常委会备案的审查主体。 -/
@[legal_model, legal_non_action] inductive Art9Para2RuleMaker where
  | stateCouncil
  | otherOrgan
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第9条第2款未授权规定减征或其他免征情形的国务院以外主体，用于验证越权边界"]
  Art9Para2RuleMaker.otherOrgan

@[legal_model] def art9Para2RuleMakers : LegalModel (List Art9Para2RuleMaker) :=
  LegalModel.ofAtoms
    (Reading.literal
      ⟨⟨.registered "cn_05_054", "2018-12-29", .ordinary 9, "2"⟩,
       "根据国民经济和社会发展的需要，国务院可以规定减征或者其他免征车辆购置税的情形，报全国人民代表大会常务委员会备案。"⟩
      "第9条第2款专属授权国务院根据国民经济和社会发展需要规定减征或其他免征情形，并要求报全国人大常委会备案。"
      "不代替单行政策公告（如新能源汽车减免税公告）的具体额度核算。")
    [("国务院", .stateCouncil)]

@[legal_model] def art9Para2RuleMakerMapping :
    LegalModel.EnumerationMapping art9Para2RuleMakers :=
  art9Para2RuleMakers.mapSingleExplicit "国务院" [.stateCouncil]

/-- 第9条第2款复用宪法已登记的国务院机关身份。 -/
@[legal_model, legal_organization_use] def art9Para2OrgRefs :
    Organization.OrganizationReferences art9Para2RuleMakerMapping :=
  art9Para2RuleMakerMapping.orgRefs fun
    | .stateCouncil => some (.organization CnLaw.Semantics.OrganizationAuthority.stateCouncilOrgId)
    | .otherOrgan => none

/-- 第9条第2款输入事实。 -/
@[legal_model] structure Art9Para2Facts where
  ruleMaker : Art9Para2RuleMaker
  basedOnEconomicAndSocialNeed : FactStatus
  filedWithNpcStandingCommittee : FactStatus
  deriving DecidableEq, Repr

/-- 第9条第2款双分量输出：区分国务院制定权限成立与报全国人大常委会备案履行。 -/
@[legal_model] structure Art9Para2Outcome where
  regulationAuthorized : FactStatus
  filingDutyCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art9Para2Evaluate (f : Art9Para2Facts) : Art9Para2Outcome :=
  let isSC : FactStatus := match f.ruleMaker with
    | .stateCouncil => .established
    | .otherOrgan => .negated
  let authorized := isSC.and f.basedOnEconomicAndSocialNeed
  { regulationAuthorized := authorized
    filingDutyCompliant := authorized.and f.filedWithNpcStandingCommittee }

@[legal_model] def art9Para2Model : LegalModel (Art9Para2Facts → Art9Para2Outcome) :=
  art9Para2RuleMakers.withExpected art9Para2Evaluate
    "国务院根据国民经济和社会发展需要可规定减征或其他免征情形，且须报全国人大常委会备案；两分量分立刻画。"
    "不因备案事实待核倒推国务院制定权限未成立。"

theorem art9_para1_exempt_iff (f : Art9Para1Facts) :
    (art9Para1Exempt f = .established ↔
      f.category ≠ .otherVehicle ∧ f.statutoryQualifiersMet = .established) ∧
    (art9Para1Exempt f = .negated ↔
      f.category = .otherVehicle ∨ f.statutoryQualifiersMet = .negated) := by
  cases f with
  | mk cat q => cases cat <;> cases q <;> decide

theorem art9_para2_full_characterization (f : Art9Para2Facts) :
    ((art9Para2Evaluate f).regulationAuthorized = .established ↔
      f.ruleMaker = .stateCouncil ∧ f.basedOnEconomicAndSocialNeed = .established) ∧
    ((art9Para2Evaluate f).regulationAuthorized = .negated ↔
      f.ruleMaker = .otherOrgan ∨ f.basedOnEconomicAndSocialNeed = .negated) ∧
    ((art9Para2Evaluate f).filingDutyCompliant = .established ↔
      f.ruleMaker = .stateCouncil ∧ f.basedOnEconomicAndSocialNeed = .established ∧
      f.filedWithNpcStandingCommittee = .established) ∧
    ((art9Para2Evaluate f).filingDutyCompliant = .negated ↔
      f.ruleMaker = .otherOrgan ∨ f.basedOnEconomicAndSocialNeed = .negated ∨
      f.filedWithNpcStandingCommittee = .negated) := by
  cases f with
  | mk rm need filed => cases rm <;> cases need <;> cases filed <;> decide

/-! ## 第10条：税务机关负责征收（保留上游模态差异，不伪造投影） -/

/-- 第10条征收机关枚举。 -/
@[legal_model, legal_non_action] inductive Art10TaxCollector where
  | taxAuthority
  | otherOrgan
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第10条未授权负责征收车辆购置税的其他机关，用于验证越权征收边界"]
  Art10TaxCollector.otherOrgan

@[legal_model] def art10Collectors : LegalModel (List Art10TaxCollector) :=
  LegalModel.ofAtoms
    (Reading.literal
      ⟨⟨.registered "cn_05_054", "2018-12-29", .ordinary 10, "1"⟩,
       "车辆购置税由税务机关负责征收。"⟩
      "车辆购置税由税务机关专属负责征收，其他机关不得越权征收。"
      "上游规范快照 S054.i_10[0] 将强制性“负责征收”抽取为 `.power` 模态且无“可以/有权”授权词，存在模态失配风险，故仅保留逐字映射而不附 `@[norm_projection]`。")
    [("车辆购置税由税务机关负责征收", .taxAuthority)]

@[legal_model] def art10CollectorMapping : LegalModel.EnumerationMapping art10Collectors :=
  art10Collectors.mapSingleExplicit "车辆购置税由税务机关负责征收" [.taxAuthority]

@[legal_model] def art10CollectionAuthorized (c : Art10TaxCollector) : FactStatus :=
  match c with
  | .taxAuthority => .established
  | .otherOrgan => .negated

@[legal_model] def art10CollectionModel : LegalModel (Art10TaxCollector → FactStatus) :=
  art10Collectors.withExpected art10CollectionAuthorized
    "仅税务机关具备车辆购置税法定征收职责，其他机关征收为否定。"
    "具体主管税务机关地域管辖由第11条确定。"

theorem art10_collection_exclusive_iff (c : Art10TaxCollector) :
    (art10CollectionAuthorized c = .established ↔ c = .taxAuthority) ∧
    (art10CollectionAuthorized c = .negated ↔ c = .otherOrgan) := by
  cases c <;> decide

/-! ## 第13条第2款：公安交管部门核对税务电子信息后依法办理车辆注册登记 -/

/-- 第13条第2款车辆注册登记电子信息核对输入。 -/
@[legal_model] structure Art13Para2Facts where
  applyingForVehicleRegistration : FactStatus
  taxAuthProvidedPaidInfo : FactStatus
  taxAuthProvidedExemptInfo : FactStatus
  vehicleInfoMatchesElectronicRecord : FactStatus
  deriving DecidableEq, Repr

/-- 第13条第2款规则：办理车辆注册登记时，须有税务机关提供的完税**或**免税电子信息，
且与纳税人申请登记的车辆信息核对无误，方可依法办理车辆注册登记。 -/
@[legal_model] def art13Para2RegistrationAllowed (f : Art13Para2Facts) : FactStatus :=
  FactStatus.all
    [f.applyingForVehicleRegistration,
     f.taxAuthProvidedPaidInfo.or f.taxAuthProvidedExemptInfo,
     f.vehicleInfoMatchesElectronicRecord]

@[legal_model] def art13Para2Model : LegalModel (Art13Para2Facts → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 13) "2"
    "公安机关交通管理部门办理车辆注册登记，应当根据税务机关提供的应税车辆完税或者免税电子信息对纳税人申请登记的车辆信息进行核对，核对无误后依法办理车辆注册登记。").literalModel
    "公安交管部门须依据税务机关提供的完税或免税电子信息核对车辆信息，核对无误后方可依法办理注册登记。"
    "完税信息与免税信息满足其一即可进入核对；与第13条第1款应税车辆登记前缴税规则衔接。"
    art13Para2RegistrationAllowed
    (supporting :=
      [.related VehicleAcquisitionFiling.registrationOrder.reading.source
        "第13条第1款规定应税车辆纳税人应当在办理注册登记前缴税。"])
    (externalFacts := ["是否申请注册登记、税务机关是否提供完税或免税电子信息及信息核对结果。"])

theorem art13_para2_registration_iff (f : Art13Para2Facts) :
    (art13Para2RegistrationAllowed f = .established ↔
      f.applyingForVehicleRegistration = .established ∧
      (f.taxAuthProvidedPaidInfo = .established ∨ f.taxAuthProvidedExemptInfo = .established) ∧
      f.vehicleInfoMatchesElectronicRecord = .established) ∧
    (art13Para2RegistrationAllowed f = .negated ↔
      f.applyingForVehicleRegistration = .negated ∨
      (f.taxAuthProvidedPaidInfo = .negated ∧ f.taxAuthProvidedExemptInfo = .negated) ∨
      f.vehicleInfoMatchesElectronicRecord = .negated) := by
  cases f with
  | mk app paid exempt matched =>
    cases app <;> cases paid <;> cases exempt <;> cases matched <;> decide

/-- 第13条两款衔接边界定理：免税车辆凭税务机关免税电子信息且核对无误即可依第2款办理注册登记，
不以完税信息为前提；若既无完税亦无免税电子信息，则即使车辆信息一致亦不得办理。 -/
theorem art13_para2_exempt_path_and_missing_info_bar :
    art13Para2RegistrationAllowed ⟨.established, .negated, .established, .established⟩ = .established ∧
    art13Para2RegistrationAllowed ⟨.established, .negated, .negated, .established⟩ = .negated ∧
    art13Para2RegistrationAllowed ⟨.established, .undetermined, .negated, .established⟩ = .undetermined := by
  decide

/-! ## 第14条：免税、减税车辆不再属于免减税范围时的补税与逐年扣减 10% 计税价格 -/

/-- 第14条免减税车辆不再符合免减税范围审查输入。 -/
@[legal_model] structure Art14RecaptureFacts where
  wasExemptOrReduced : FactStatus
  ceasedExemptOrReducedScope : FactStatus
  paymentOrderBeforeTransferOrChange : Option Ordering
  initialDeclaredBaseFen : Nat
  initialDeclarationDate : Ymd
  recaptureDate : Ymd
  deriving DecidableEq, Repr

/-- 第14条双分量输出：
- `recaptureDutyTriggered`：是否触发补缴车辆购置税义务；
- `paidBeforeTransferOrChange`：是否在办理转移登记或变更登记前缴税；
- `adjustedBaseTenthsOfFen`：按公历“每满一年扣减百分之十”计算的新计税价格（精确 `1/10` 分，失败关闭为 `none`）；
- `elapsedFullYears`：经公历核定的已满完整年数（失败关闭为 `none`）。 -/
@[legal_model] structure Art14RecaptureOutcome where
  recaptureDutyTriggered : FactStatus
  paidBeforeTransferOrChange : FactStatus
  elapsedFullYears : Option Nat
  adjustedBaseTenthsOfFen : Option Nat
  deriving DecidableEq, Repr

@[legal_model] def art14Evaluate (f : Art14RecaptureFacts) : Art14RecaptureOutcome :=
  let triggered := f.wasExemptOrReduced.and f.ceasedExemptOrReducedScope
  let timingOk : FactStatus := match f.paymentOrderBeforeTransferOrChange with
    | some .lt => .established
    | some .eq | some .gt => .negated
    | none => .undetermined
  let yrs := fullYearsElapsed? f.initialDeclarationDate f.recaptureDate
  let adj :=
    if triggered = .established then
      yrs.map (applyAnnualTenPercentReductionTenths f.initialDeclaredBaseFen)
    else none
  { recaptureDutyTriggered := triggered
    paidBeforeTransferOrChange := triggered.and timingOk
    elapsedFullYears := yrs
    adjustedBaseTenthsOfFen := adj }

@[legal_model] def art14Model : LegalModel (Art14RecaptureFacts → Art14RecaptureOutcome) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 14) "1"
    "免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围的，纳税人应当在办理车辆转移登记或者变更登记前缴纳车辆购置税。计税价格以免税、减税车辆初次办理纳税申报时确定的计税价格为基准，每满一年扣减百分之十。").literalModel
    "免减税车辆不再属于免减税范围的，纳税人须在办理转移或变更登记前补税，计税价格以初次申报计税价格为基准按真实公历每满一年扣减10%（满10年扣减至0）。"
    "与第3条已征税车辆不再重复征收不同，曾免减税车辆丧失免减税资格时仍须补税；满年数按公历周年计算，非法或倒置日期返回 none。"
    art14Evaluate
    (supporting :=
      [.related VehicleAcquisitionFiling.repeatBar.reading.source
        "第3条仅排除购置已征税车辆的重复征收，不豁免第14条免减税条件消失后的补税义务。"])
    (externalFacts := ["车辆原是否免减税、是否丧失免减税范围、补税与转移变更登记时序、初次申报计税价格及公历起止日期。"])

theorem art14_recapture_characterization (f : Art14RecaptureFacts) :
    ((art14Evaluate f).recaptureDutyTriggered = .established ↔
      f.wasExemptOrReduced = .established ∧ f.ceasedExemptOrReducedScope = .established) ∧
    ((art14Evaluate f).recaptureDutyTriggered = .negated ↔
      f.wasExemptOrReduced = .negated ∨ f.ceasedExemptOrReducedScope = .negated) ∧
    ((art14Evaluate f).paidBeforeTransferOrChange = .established ↔
      f.wasExemptOrReduced = .established ∧ f.ceasedExemptOrReducedScope = .established ∧
      f.paymentOrderBeforeTransferOrChange = some .lt) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [art14Evaluate, FactStatus.and_eq_established_iff]
  · simp [art14Evaluate, fs_and_eq_negated_iff]
  · cases f with
    | mk w c ord _ _ _ =>
      cases w <;> cases c <;> cases ord with
      | none => dsimp only [art14Evaluate]; decide
      | some o => cases o <;> (dsimp only [art14Evaluate]; decide)

theorem art14_annual_reduction_bounds_and_monotone (f : Art14RecaptureFacts) (y1 y2 : Nat) :
    ((art14Evaluate f).recaptureDutyTriggered = .established →
      fullYearsElapsed? f.initialDeclarationDate f.recaptureDate = some 0 →
      (art14Evaluate f).adjustedBaseTenthsOfFen = some (10 * f.initialDeclaredBaseFen)) ∧
    ((art14Evaluate f).recaptureDutyTriggered = .established →
      10 ≤ y1 →
      fullYearsElapsed? f.initialDeclarationDate f.recaptureDate = some y1 →
      (art14Evaluate f).adjustedBaseTenthsOfFen = some 0) ∧
    (y1 ≤ y2 →
      applyAnnualTenPercentReductionTenths f.initialDeclaredBaseFen y2 ≤
        applyAnnualTenPercentReductionTenths f.initialDeclaredBaseFen y1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro hTrig h0
    dsimp only [art14Evaluate] at hTrig ⊢
    simp [hTrig, h0, applyAnnualTenPercentReductionTenths, remainingTenthsAfterAnnualReduction,
      Nat.mul_comm]
  · intro hTrig h10 hy
    dsimp only [art14Evaluate] at hTrig ⊢
    have hm : Nat.min 10 y1 = 10 := Nat.min_eq_left h10
    simp [hTrig, hy, applyAnnualTenPercentReductionTenths, remainingTenthsAfterAnnualReduction, hm]
  · intro hle
    unfold applyAnnualTenPercentReductionTenths remainingTenthsAfterAnnualReduction
    apply Nat.mul_le_mul_left
    simp only [Nat.min_def]
    split <;> split <;> omega

theorem art14_calendar_leap_and_invalid_boundaries :
    (art14Evaluate ⟨.established, .established, some .lt, 1000, ⟨2020, 2, 29⟩, ⟨2021, 2, 27⟩⟩).elapsedFullYears = some 0 ∧
    (art14Evaluate ⟨.established, .established, some .lt, 1000, ⟨2020, 2, 29⟩, ⟨2021, 2, 28⟩⟩).elapsedFullYears = some 1 ∧
    (art14Evaluate ⟨.established, .established, some .lt, 1000, ⟨2020, 3, 1⟩, ⟨2030, 3, 1⟩⟩).adjustedBaseTenthsOfFen = some 0 ∧
    (art14Evaluate ⟨.established, .established, some .lt, 1000, ⟨2020, 3, 1⟩, ⟨2019, 12, 31⟩⟩).elapsedFullYears = none ∧
    (art14Evaluate ⟨.established, .established, some .lt, 1000, ⟨2021, 2, 29⟩, ⟨2022, 3, 1⟩⟩).elapsedFullYears = none := by
  decide

/-! ## 第15条：退回生产企业或销售企业申请退税及每满一年扣减 10% 退税额 -/

/-- 第15条退车申请退税输入事实。 -/
@[legal_model] structure Art15RefundFacts where
  taxPreviouslyPaid : FactStatus
  returnedToProducerOrSeller : FactStatus
  paidTaxFen : Nat
  taxPaymentDate : Ymd
  refundApplicationDate : Ymd
  deriving DecidableEq, Repr

/-- 第15条退税审查输出：
- `refundApplicationPermitted`：纳税人是否有权向主管税务机关申请退还车辆购置税；
- `elapsedFullYears`：自缴纳税款之日至申请退税之日已满公历整年数（非法或倒置日期失败关闭为 `none`）；
- `refundAmountTenthsOfFen`：按“每满一年扣减百分之十”计算的退税额（精确 `1/10` 分，满 10 年扣减至 0）。 -/
@[legal_model] structure Art15RefundOutcome where
  refundApplicationPermitted : FactStatus
  elapsedFullYears : Option Nat
  refundAmountTenthsOfFen : Option Nat
  deriving DecidableEq, Repr

@[legal_model] def art15Evaluate (f : Art15RefundFacts) : Art15RefundOutcome :=
  let permitted := f.taxPreviouslyPaid.and f.returnedToProducerOrSeller
  let yrs := fullYearsElapsed? f.taxPaymentDate f.refundApplicationDate
  let refund :=
    if permitted = .established then
      yrs.map (applyAnnualTenPercentReductionTenths f.paidTaxFen)
    else none
  { refundApplicationPermitted := permitted
    elapsedFullYears := yrs
    refundAmountTenthsOfFen := refund }

@[legal_model] def art15Model : LegalModel (Art15RefundFacts → Art15RefundOutcome) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 15) "1"
    "纳税人将已征车辆购置税的车辆退回车辆生产企业或者销售企业的，可以向主管税务机关申请退还车辆购置税。退税额以已缴税款为基准，自缴纳税款之日至申请退税之日，每满一年扣减百分之十。").literalModel
    "已征车辆购置税的车辆退回生产企业或销售企业时，纳税人可申请退税；退税额以已缴税款为基准自缴税日至申请退税日按真实公历每满一年扣减10%。"
    "满10年及以上退税额扣减至0；退回给第三人（非生产企业或销售企业）不触发本条退税权。"
    art15Evaluate
    (externalFacts := ["是否已征车辆购置税、是否退回生产企业或销售企业、已缴税款分值及缴税/申请退税公历日期。"])

theorem art15_refund_characterization (f : Art15RefundFacts) :
    ((art15Evaluate f).refundApplicationPermitted = .established ↔
      f.taxPreviouslyPaid = .established ∧ f.returnedToProducerOrSeller = .established) ∧
    ((art15Evaluate f).refundApplicationPermitted = .negated ↔
      f.taxPreviouslyPaid = .negated ∨ f.returnedToProducerOrSeller = .negated) ∧
    ((art15Evaluate f).refundApplicationPermitted = .established →
      ∀ yrs, fullYearsElapsed? f.taxPaymentDate f.refundApplicationDate = some yrs →
        (art15Evaluate f).refundAmountTenthsOfFen =
          some (applyAnnualTenPercentReductionTenths f.paidTaxFen yrs)) ∧
    ((art15Evaluate f).refundApplicationPermitted ≠ .established →
      (art15Evaluate f).refundAmountTenthsOfFen = none) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [art15Evaluate, FactStatus.and_eq_established_iff]
  · simp [art15Evaluate, fs_and_eq_negated_iff]
  · intro hPerm yrs hYrs
    simp [art15Evaluate] at hPerm ⊢
    simp [hPerm, hYrs]
  · intro hNe
    simp [art15Evaluate] at hNe ⊢
    simp [hNe]

/-! ## 第16条：税务、公安、商务、海关、工信等部门信息共享和工作配合机制 -/

/-- 第16条明列参与信息共享与工作配合的五类部门（条文含“等部门”开放外延）。 -/
@[legal_model, legal_non_action] inductive Art16CooperatingDept where
  | taxAuthority
  | publicSecurity
  | commerce
  | customs
  | industryAndInfoTech
  deriving DecidableEq, Repr

@[legal_model] def art16CooperatingDepts : LegalModel (List Art16CooperatingDept) :=
  LegalModel.ofAtoms
    (Reading.literal
      ⟨⟨.registered "cn_05_054", "2018-12-29", .ordinary 16, "1"⟩,
       "税务机关和公安、商务、海关、工业和信息化等部门应当建立应税车辆信息共享和工作配合机制，及时交换应税车辆和纳税信息资料。"⟩
      "第16条明列税务、公安、商务、海关、工业和信息化五类核心协作部门（并含“等部门”开放外延），要求建立信息共享配合机制并及时交换信息资料。"
      "“等部门”开放外延不由本枚举封闭排除其他相关主管部门。")
    [("税务机关", .taxAuthority),
     ("公安", .publicSecurity),
     ("商务", .commerce),
     ("海关", .customs),
     ("工业和信息化", .industryAndInfoTech)]

@[legal_model] def art16CooperatingDeptMapping :
    LegalModel.EnumerationMapping art16CooperatingDepts :=
  art16CooperatingDepts.mapAtoms
    [("税务机关", .taxAuthority),
     ("公安", .publicSecurity),
     ("商务", .commerce),
     ("海关", .customs),
     ("工业和信息化", .industryAndInfoTech)]

/-- 第16条部门协作义务履行输入。 -/
@[legal_model] structure Art16CooperationFacts where
  sharingAndCooperationMechanismEstablished : FactStatus
  timelyVehicleAndTaxInfoExchanged : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art16CooperationCompliant (f : Art16CooperationFacts) : FactStatus :=
  f.sharingAndCooperationMechanismEstablished.and f.timelyVehicleAndTaxInfoExchanged

@[legal_model] def art16Model : LegalModel (Art16CooperationFacts → FactStatus) :=
  art16CooperatingDepts.withExpected art16CooperationCompliant
    "相关部门须同时履行建立应税车辆信息共享和工作配合机制及及时交换信息资料两项法定义务。"
    "信息交换是否“及时”由外部核定。"

theorem art16_cooperation_iff (f : Art16CooperationFacts) :
    (art16CooperationCompliant f = .established ↔
      f.sharingAndCooperationMechanismEstablished = .established ∧
      f.timelyVehicleAndTaxInfoExchanged = .established) ∧
    (art16CooperationCompliant f = .negated ↔
      f.sharingAndCooperationMechanismEstablished = .negated ∨
      f.timelyVehicleAndTaxInfoExchanged = .negated) := by
  cases f with
  | mk m e => cases m <;> cases e <;> decide

/-! ## 第17条：征收管理双重遵循本法与《税收征收管理法》 -/

/-- 第17条征收管理合规输入。 -/
@[legal_model] structure Art17AdministrationFacts where
  thisLawCompliant : FactStatus
  taxCollectionAdminLawCompliant : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art17AdministrationCompliant (f : Art17AdministrationFacts) : FactStatus :=
  f.thisLawCompliant.and f.taxCollectionAdminLawCompliant

@[legal_model] def art17Model : LegalModel (Art17AdministrationFacts → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 17) "1"
    "车辆购置税的征收管理，依照本法和《中华人民共和国税收征收管理法》的规定执行。").literalModel
    "车辆购置税征收管理须同时符合本法与《中华人民共和国税收征收管理法》的规定。"
    "两部法律的具体实体及程序条款合规状态由外部或对应模块核定。"
    art17AdministrationCompliant

theorem art17_dual_statute_administration_iff (f : Art17AdministrationFacts) :
    (art17AdministrationCompliant f = .established ↔
      f.thisLawCompliant = .established ∧ f.taxCollectionAdminLawCompliant = .established) ∧
    (art17AdministrationCompliant f = .negated ↔
      f.thisLawCompliant = .negated ∨ f.taxCollectionAdminLawCompliant = .negated) := by
  cases f with
  | mk a b => cases a <;> cases b <;> decide

/-! ## 第18条：纳税人、税务机关及其工作人员违法追究法律责任 -/

/-- 第18条明列的三类法律责任主体。 -/
@[legal_model, legal_non_action] inductive Art18LiableSubject where
  | taxpayer
  | taxAuthority
  | taxAuthorityStaff
  | otherSubject
  deriving DecidableEq, Repr

attribute [legal_auxiliary "第18条未明列的上述三类以外主体，用于验证责任主体范围边界"]
  Art18LiableSubject.otherSubject

@[legal_model] def art18LiableSubjects : LegalModel (List Art18LiableSubject) :=
  LegalModel.ofAtoms
    (Reading.literal
      ⟨⟨.registered "cn_05_054", "2018-12-29", .ordinary 18, "1"⟩,
       "纳税人、税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任。"⟩
      "第18条对纳税人、税务机关及其工作人员违反本法规定的情形，统一转致《税收征收管理法》和有关法律法规追究法律责任。"
      "具体行政处罚、处分或刑事责任归属与量罚标准依转致法律法规另行核定。")
    [("纳税人", .taxpayer),
     ("税务机关", .taxAuthority),
     ("工作人员", .taxAuthorityStaff)]

@[legal_model] def art18LiableSubjectMapping :
    LegalModel.EnumerationMapping art18LiableSubjects :=
  art18LiableSubjects.mapAtoms
    [("纳税人", .taxpayer),
     ("税务机关", .taxAuthority),
     ("工作人员", .taxAuthorityStaff)]

/-- 第18条法律责任触发审查输入。 -/
@[legal_model] structure Art18LiabilityFacts where
  subject : Art18LiableSubject
  violatedThisLaw : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art18LiabilityTriggered (f : Art18LiabilityFacts) : FactStatus :=
  match f.subject with
  | .otherSubject => .negated
  | _ => f.violatedThisLaw

@[legal_model] def art18Model : LegalModel (Art18LiabilityFacts → FactStatus) :=
  art18LiableSubjects.withExpected art18LiabilityTriggered
    "纳税人、税务机关或其工作人员违反本法规定时，触发依《税收征收管理法》和有关法律法规追究法律责任。"
    "不替转致法律直接裁量具体罚则，未查明是否违法时保持待核。"

theorem art18_liability_triggered_iff (f : Art18LiabilityFacts) :
    (art18LiabilityTriggered f = .established ↔
      f.subject ≠ .otherSubject ∧ f.violatedThisLaw = .established) ∧
    (art18LiabilityTriggered f = .negated ↔
      f.subject = .otherSubject ∨ f.violatedThisLaw = .negated) := by
  cases f with
  | mk s v => cases s <;> cases v <;> decide

/-! ## 第19条：2019年7月1日施行与2000年《车辆购置税暂行条例》同时废止 -/

/-- 第19条法定施行与旧条例废止日期：2019年7月1日。 -/
@[legal_auxiliary "第19条规定的法定施行日（2019年7月1日）公历常量"]
def art19EffectiveDate : Ymd := ⟨2019, 7, 1⟩

/-- 第19条时间效力与旧条例废止同步状态：
- 非法公历日期返回 `.undetermined`；
- 2019-07-01 及以后返回 `.established`（本法施行且 2000 年暂行条例已废止）；
- 2019-07-01 之前返回 `.negated`（本法尚未施行且旧条例尚未因本条废止）。 -/
@[legal_model] def art19InForceAndRepealedOldReg (d : Ymd) : FactStatus :=
  if !d.valid then .undetermined
  else if art19EffectiveDate.le d then .established
  else .negated

@[legal_model] def art19Model : LegalModel (Ymd → FactStatus) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 19) "1"
    "本法自2019年7月1日起施行。2000年10月22日国务院公布的《中华人民共和国车辆购置税暂行条例》同时废止。").literalModel
    "本法自2019年7月1日起施行，同时废止2000年10月22日国务院公布的《中华人民共和国车辆购置税暂行条例》；非法公历日期失败关闭。"
    "仅刻画2019年7月1日施行与同步废止分界，不涉及此后有无修法或阶段性税收公告。"
    art19InForceAndRepealedOldReg

theorem art19_in_force_characterization (d : Ymd) :
    (art19InForceAndRepealedOldReg d = .established ↔
      d.valid = true ∧ art19EffectiveDate.le d = true) ∧
    (art19InForceAndRepealedOldReg d = .negated ↔
      d.valid = true ∧ art19EffectiveDate.le d = false) ∧
    (art19InForceAndRepealedOldReg d = .undetermined ↔ d.valid = false) := by
  unfold art19InForceAndRepealedOldReg
  cases hv : d.valid <;> cases hle : art19EffectiveDate.le d <;> simp

theorem art19_effective_day_boundaries :
    art19InForceAndRepealedOldReg ⟨2019, 6, 30⟩ = .negated ∧
    art19InForceAndRepealedOldReg ⟨2019, 7, 1⟩ = .established ∧
    art19InForceAndRepealedOldReg ⟨2019, 2, 29⟩ = .undetermined := by
  decide

/-! ## 匿名边界与三态回归检验 -/

example :
    (art8Evaluate ⟨.established, .established, 10000, 725, 100⟩).rmbTaxDueRational =
      some (7250000, 1000) ∧
    (art8Evaluate ⟨.established, .established, 10000, 0, 100⟩).conversionRuleCompliant = .undetermined ∧
    (art9Para2Evaluate ⟨.stateCouncil, .established, .undetermined⟩).regulationAuthorized = .established ∧
    (art9Para2Evaluate ⟨.stateCouncil, .established, .undetermined⟩).filingDutyCompliant = .undetermined ∧
    (art14Evaluate ⟨.established, .established, some .lt, 20000000, ⟨2020, 1, 15⟩, ⟨2023, 1, 15⟩⟩).adjustedBaseTenthsOfFen =
      some 140000000 ∧
    (art15Evaluate ⟨.established, .established, 2000000, ⟨2020, 1, 15⟩, ⟨2030, 1, 15⟩⟩).refundAmountTenthsOfFen =
      some 0 ∧
    (art15Evaluate ⟨.established, .established, 2000000, ⟨2020, 1, 15⟩, ⟨2021, 1, 14⟩⟩).refundAmountTenthsOfFen =
      some 20000000 := by
  decide

/-! ## 逐条原文—规则机器核验投影（第4、5、8、9、13条第2款、14至19条；第10条因上游模态失配仅保留逐字映射） -/

/-- 第4、5、8、9、13条第2款、14至19条逐款逐项规范条目枚举。 -/
@[legal_model, legal_non_action] inductive RateReliefAdminNormClause where
  | art4TaxRate
  | art5TaxCalculation
  | art8FxConversion
  | art9p1LeadIn
  | art9p1Item1
  | art9p1Item2
  | art9p1Item3
  | art9p1Item4
  | art9p1Item5
  | art9p2StateCouncilRelief
  | art13p2ElectronicCheck
  | art14RecaptureDuty
  | art14AnnualBaseReduction
  | art15RefundApplication
  | art15AnnualRefundReduction
  | art16InfoSharingCooperation
  | art17DualAdministration
  | art18LegalLiability
  | art19EffectiveAndRepeal
  deriving DecidableEq, Repr

/-! ### 第4条、第5条、第8条投影 -/

@[legal_model] def art4p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art4RateModel.withExpected [.art4TaxRate]

@[legal_model] def art4p1ClauseMapping : LegalModel.EnumerationMapping art4p1ClauseModel :=
  art4p1ClauseModel.mapSingleExplicit "车辆购置税的税率为百分之十" [.art4TaxRate]

@[norm_projection] def art4p1ClauseProjection :
    LegalModel.EnumerationProjection art4p1ClauseModel :=
  art4p1ClauseMapping.statement .composition "国家"
    (decode := art4p1ClauseMapping.decodeExact
      "车辆购置税的税率确定为百分之十"
      "车辆购置税的税率为百分之十")
    (territorialScope := some "车辆购置税")
    (quantityConstraint := some "百分之十")
    (wrongActors := ["纳税人"])

@[legal_model] def art5p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art5TaxCalcModel.withExpected [.art5TaxCalculation]

@[legal_model] def art5p1ClauseMapping : LegalModel.EnumerationMapping art5p1ClauseModel :=
  art5p1ClauseModel.mapSingleExplicit
    "车辆购置税的应纳税额按照应税车辆的计税价格乘以税率计算"
    [.art5TaxCalculation]

@[norm_projection] def art5p1ClauseProjection :
    LegalModel.EnumerationProjection art5p1ClauseModel :=
  art5p1ClauseMapping.statement .procedure "纳税人"
    (decode := art5p1ClauseMapping.decode)
    (wrongActors := ["公安机关交通管理部门"])

@[legal_model] def art8p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art8FxModel.withExpected [.art8FxConversion]

@[legal_model] def art8p1ClauseMapping : LegalModel.EnumerationMapping art8p1ClauseModel :=
  art8p1ClauseModel.mapSingleExplicit
    "纳税人以外汇结算应税车辆价款的，按照申报纳税之日的人民币汇率中间价折合成人民币计算缴纳税款"
    [.art8FxConversion]

@[norm_projection] def art8p1ClauseProjection :
    LegalModel.EnumerationProjection art8p1ClauseModel :=
  art8p1ClauseMapping.statement .procedure "纳税人"
    (decode := art8p1ClauseMapping.decodeWrapped "纳税人以外汇结算应税车辆价款的，")
    (prerequisites := ["以外汇结算应税车辆价款"])
    (proceduralTiming := some "申报纳税之日")
    (wrongActors := ["海关"])

/-! ### 第9条投影及印刷分项逐字映射 -/

@[legal_model] def art9p1LeadModel : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1"
    "下列车辆免征车辆购置税：").literalModel
    "第9条第1款统领句引出五类法定免征车辆购置税情形。"
    "上游规范快照截留至本统领句；印刷分项 1.1–1.5 逐字映射见下方。"
    [.art9p1LeadIn]

@[legal_model] def art9p1LeadMapping : LegalModel.EnumerationMapping art9p1LeadModel :=
  art9p1LeadModel.mapSingleExplicit "下列车辆免征车辆购置税" [.art9p1LeadIn]

@[norm_projection] def art9p1LeadProjection :
    LegalModel.EnumerationProjection art9p1LeadModel :=
  art9p1LeadMapping.statement .exemption "下列车辆"
    (decode := art9p1LeadMapping.decodeWrapped "下列车辆")
    (wrongActors := ["税务机关"])

@[legal_model] def art9p1Item1Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1.1"
    "（一）依照法律规定应当予以免税的外国驻华使馆、领事馆和国际组织驻华机构及其有关人员自用的车辆；").literalModel
    "第9条第1款第（一）项外交及国际组织驻华机构人员自用车辆免税。" "对应路径 1.1。" [.art9p1Item1]

@[legal_model] def art9p1Item1Mapping : LegalModel.EnumerationMapping art9p1Item1Model :=
  art9p1Item1Model.mapSingleExplicit
    "依照法律规定应当予以免税的外国驻华使馆、领事馆和国际组织驻华机构及其有关人员自用的车辆"
    [.art9p1Item1]

@[legal_model] def art9p1Item2Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1.2"
    "（二）中国人民解放军和中国人民武装警察部队列入装备订货计划的车辆；").literalModel
    "第9条第1款第（二）项解放军和武警装备订货计划车辆免税。" "对应路径 1.2。" [.art9p1Item2]

@[legal_model] def art9p1Item2Mapping : LegalModel.EnumerationMapping art9p1Item2Model :=
  art9p1Item2Model.mapSingleExplicit
    "中国人民解放军和中国人民武装警察部队列入装备订货计划的车辆"
    [.art9p1Item2]

@[legal_model] def art9p1Item3Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1.3"
    "（三）悬挂应急救援专用号牌的国家综合性消防救援车辆；").literalModel
    "第9条第1款第（三）项国家综合性消防救援车辆免税。" "对应路径 1.3。" [.art9p1Item3]

@[legal_model] def art9p1Item3Mapping : LegalModel.EnumerationMapping art9p1Item3Model :=
  art9p1Item3Model.mapSingleExplicit
    "悬挂应急救援专用号牌的国家综合性消防救援车辆"
    [.art9p1Item3]

@[legal_model] def art9p1Item4Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1.4"
    "（四）设有固定装置的非运输专用作业车辆；").literalModel
    "第9条第1款第（四）项固定装置非运输专用作业车辆免税。" "对应路径 1.4。" [.art9p1Item4]

@[legal_model] def art9p1Item4Mapping : LegalModel.EnumerationMapping art9p1Item4Model :=
  art9p1Item4Model.mapSingleExplicit "设有固定装置的非运输专用作业车辆" [.art9p1Item4]

@[legal_model] def art9p1Item5Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 9) "1.5"
    "（五）城市公交企业购置的公共汽电车辆。").literalModel
    "第9条第1款第（五）项城市公交企业公共汽电车辆免税。" "对应路径 1.5。" [.art9p1Item5]

@[legal_model] def art9p1Item5Mapping : LegalModel.EnumerationMapping art9p1Item5Model :=
  art9p1Item5Model.mapSingleExplicit "城市公交企业购置的公共汽电车辆" [.art9p1Item5]

@[legal_model] def art9p2ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art9Para2Model.withExpected [.art9p2StateCouncilRelief]

@[legal_model] def art9p2ClauseMapping : LegalModel.EnumerationMapping art9p2ClauseModel :=
  art9p2ClauseModel.mapSingleExplicit
    "根据国民经济和社会发展的需要，国务院可以规定减征或者其他免征车辆购置税的情形，报全国人民代表大会常务委员会备案"
    [.art9p2StateCouncilRelief]

@[norm_projection] def art9p2ClauseProjection :
    LegalModel.EnumerationProjection art9p2ClauseModel :=
  art9p2ClauseMapping.statement .authority "国务院"
    (decode := art9p2ClauseMapping.decodeWrapped "根据国民经济和社会发展的需要，国务院可以")
    (prerequisites := ["根据国民经济和社会发展的需要"])
    (wrongActors := ["税务机关"])

/-! ### 第13条第2款、第14条、第15条投影 -/

@[legal_model] def art13p2ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art13Para2Model.withExpected [.art13p2ElectronicCheck]

@[legal_model] def art13p2ClauseMapping : LegalModel.EnumerationMapping art13p2ClauseModel :=
  art13p2ClauseModel.mapSingleExplicit
    "公安机关交通管理部门办理车辆注册登记，应当根据税务机关提供的应税车辆完税或者免税电子信息对纳税人申请登记的车辆信息进行核对，核对无误后依法办理车辆注册登记"
    [.art13p2ElectronicCheck]

@[norm_projection] def art13p2ClauseProjection :
    LegalModel.EnumerationProjection art13p2ClauseModel :=
  art13p2ClauseMapping.statement .duty "公安机关交通管理部门"
    (decode := art13p2ClauseMapping.decodeWrapped "公安机关交通管理部门办理车辆注册登记，应当")
    (prerequisites := ["办理车辆注册登记"])
    (wrongActors := ["税务机关"])

@[legal_model] def art14Sent1Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 14) "1"
    "免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围的，纳税人应当在办理车辆转移登记或者变更登记前缴纳车辆购置税。").literalModel
    "第14条第1句规定免减税车辆不再符合免减税范围时，纳税人须在办理转移或变更登记前缴税。"
    "对应上游规范快照第14条第1条记录。"
    [.art14RecaptureDuty]

@[legal_model] def art14Sent1Mapping : LegalModel.EnumerationMapping art14Sent1Model :=
  art14Sent1Model.mapSingleExplicit
    "免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围的，纳税人应当在办理车辆转移登记或者变更登记前缴纳车辆购置税"
    [.art14RecaptureDuty]

@[norm_projection] def art14Sent1Projection :
    LegalModel.EnumerationProjection art14Sent1Model :=
  art14Sent1Mapping.statement .duty "纳税人"
    (decode := art14Sent1Mapping.decodeExact
      "缴纳车辆购置税"
      "免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围的，纳税人应当在办理车辆转移登记或者变更登记前缴纳车辆购置税")
    (prerequisites := ["免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围"])
    (proceduralTiming := some "办理车辆转移登记或者变更登记前")
    (wrongActors := ["税务机关"])

@[legal_model] def art14Sent2Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 14) "1"
    "计税价格以免税、减税车辆初次办理纳税申报时确定的计税价格为基准，每满一年扣减百分之十。").literalModel
    "第14条第2句规定补税计税价格以初次申报计税价格为基准，每满一年扣减百分之十。"
    "对应上游规范快照第14条第2条记录。"
    [.art14AnnualBaseReduction]

@[legal_model] def art14Sent2Mapping : LegalModel.EnumerationMapping art14Sent2Model :=
  art14Sent2Model.mapSingleExplicit
    "计税价格以免税、减税车辆初次办理纳税申报时确定的计税价格为基准，每满一年扣减百分之十"
    [.art14AnnualBaseReduction]

@[norm_projection] def art14Sent2Projection :
    LegalModel.EnumerationProjection art14Sent2Model :=
  art14Sent2Mapping.statement .procedure "纳税人"
    (decode := art14Sent2Mapping.decode)
    (prerequisites := ["免税、减税车辆因转让、改变用途等原因不再属于免税、减税范围"])
    (proceduralTiming := some "每满一年")
    (quantityConstraint := some "扣减百分之十")
    (wrongActors := ["公安机关交通管理部门"])

@[legal_model] def art15Sent1Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 15) "1"
    "纳税人将已征车辆购置税的车辆退回车辆生产企业或者销售企业的，可以向主管税务机关申请退还车辆购置税。").literalModel
    "第15条第1句规定已征税车辆退回生产企业或销售企业时，纳税人可向主管税务机关申请退税。"
    "对应上游规范快照第15条第1条记录。"
    [.art15RefundApplication]

@[legal_model] def art15Sent1Mapping : LegalModel.EnumerationMapping art15Sent1Model :=
  art15Sent1Model.mapSingleExplicit
    "纳税人将已征车辆购置税的车辆退回车辆生产企业或者销售企业的，可以向主管税务机关申请退还车辆购置税"
    [.art15RefundApplication]

@[norm_projection] def art15Sent1Projection :
    LegalModel.EnumerationProjection art15Sent1Model :=
  art15Sent1Mapping.statement .permission "纳税人"
    (decode := art15Sent1Mapping.decodeWrapped
      "纳税人将已征车辆购置税的车辆退回车辆生产企业或者销售企业的，可以")
    (prerequisites := ["将已征车辆购置税的车辆退回车辆生产企业或者销售企业"])
    (wrongActors := ["税务机关"])

@[legal_model] def art15Sent2Model : LegalModel (List RateReliefAdminNormClause) :=
  (SourceText.inEdition ⟨"cn_05_054", "2018-12-29"⟩ (.ordinary 15) "1"
    "退税额以已缴税款为基准，自缴纳税款之日至申请退税之日，每满一年扣减百分之十。").literalModel
    "第15条第2句规定退税额以已缴税款为基准，自缴税日至申请退税日每满一年扣减百分之十。"
    "对应上游规范快照第15条第2条记录。"
    [.art15AnnualRefundReduction]

@[legal_model] def art15Sent2Mapping : LegalModel.EnumerationMapping art15Sent2Model :=
  art15Sent2Model.mapSingleExplicit
    "退税额以已缴税款为基准，自缴纳税款之日至申请退税之日，每满一年扣减百分之十"
    [.art15AnnualRefundReduction]

@[norm_projection] def art15Sent2Projection :
    LegalModel.EnumerationProjection art15Sent2Model :=
  art15Sent2Mapping.statement .procedure "税务机关"
    (decode := art15Sent2Mapping.decode)
    (prerequisites := ["纳税人申请退还车辆购置税"])
    (proceduralTiming := some "每满一年")
    (quantityConstraint := some "扣减百分之十")
    (wrongActors := ["纳税人"])

/-! ### 第16条、第17条、第18条、第19条投影 -/

@[legal_model] def art16p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art16Model.withExpected [.art16InfoSharingCooperation]

@[legal_model] def art16p1ClauseMapping : LegalModel.EnumerationMapping art16p1ClauseModel :=
  art16p1ClauseModel.mapSingleExplicit
    "税务机关和公安、商务、海关、工业和信息化等部门应当建立应税车辆信息共享和工作配合机制，及时交换应税车辆和纳税信息资料"
    [.art16InfoSharingCooperation]

@[norm_projection] def art16p1ClauseProjection :
    LegalModel.EnumerationProjection art16p1ClauseModel :=
  art16p1ClauseMapping.statement .duty "税务机关和公安、商务、海关、工业和信息化等部门"
    (decode := art16p1ClauseMapping.decodeWrapped
      "税务机关和公安、商务、海关、工业和信息化等部门应当")
    (wrongActors := ["纳税人"])

@[legal_model] def art17p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art17Model.withExpected [.art17DualAdministration]

@[legal_model] def art17p1ClauseMapping : LegalModel.EnumerationMapping art17p1ClauseModel :=
  art17p1ClauseModel.mapSingleExplicit
    "车辆购置税的征收管理，依照本法和《中华人民共和国税收征收管理法》的规定执行"
    [.art17DualAdministration]

@[norm_projection] def art17p1ClauseProjection :
    LegalModel.EnumerationProjection art17p1ClauseModel :=
  art17p1ClauseMapping.statement .other "车辆购置税的征收管理"
    (decode := art17p1ClauseMapping.decodeWrapped "车辆购置税的征收管理，")
    (wrongActors := ["公安机关交通管理部门"])

@[legal_model] def art18p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art18Model.withExpected [.art18LegalLiability]

@[legal_model] def art18p1ClauseMapping : LegalModel.EnumerationMapping art18p1ClauseModel :=
  art18p1ClauseModel.mapSingleExplicit
    "纳税人、税务机关及其工作人员违反本法规定的，依照《中华人民共和国税收征收管理法》和有关法律法规的规定追究法律责任"
    [.art18LegalLiability]

@[norm_projection] def art18p1ClauseProjection :
    LegalModel.EnumerationProjection art18p1ClauseModel :=
  art18p1ClauseMapping.statement .penalty "纳税人、税务机关及其工作人员"
    (decode := art18p1ClauseMapping.decodeWrapped
      "纳税人、税务机关及其工作人员违反本法规定的，")
    (prerequisites := ["违反本法规定"])
    (wrongActors := ["车辆生产企业"])

@[legal_model] def art19p1ClauseModel : LegalModel (List RateReliefAdminNormClause) :=
  art19Model.withExpected [.art19EffectiveAndRepeal]

@[legal_model] def art19p1ClauseMapping : LegalModel.EnumerationMapping art19p1ClauseModel :=
  art19p1ClauseModel.mapSingleExplicit
    "本法自2019年7月1日起施行。2000年10月22日国务院公布的《中华人民共和国车辆购置税暂行条例》同时废止"
    [.art19EffectiveAndRepeal]

@[norm_projection] def art19p1ClauseProjection :
    LegalModel.EnumerationProjection art19p1ClauseModel :=
  art19p1ClauseMapping.statement .effect "本法"
    (decode := art19p1ClauseMapping.decodeExact
      "自2019年7月1日起施行，同时废止2000年10月22日国务院公布的《中华人民共和国车辆购置税暂行条例》"
      "本法自2019年7月1日起施行。2000年10月22日国务院公布的《中华人民共和国车辆购置税暂行条例》同时废止")
    (proceduralTiming := some "2019年7月1日")
    (wrongActors := ["国务院"])

/-! ## 减免退出的净补税额与退车的退税额

财政部 税务总局公告2019年第71号第七（三）、八项（2019-07-01 起）：
https://fgk.chinatax.gov.cn/zcfgk/c102416/c5194873/content.html
第14条给出调整后计税价格。抵扣已纳税额及非负下限采用公告口径。
第15条另以已缴税款为基准。这里比较独立事件，不认定二者可并用。
-/

/-- 计税价格输入为十分之一分，按第4、5条乘税率后单位为百分之一分。 -/
@[legal_model] def recaptureGross : LegalModel (Nat → Nat) :=
  art5TaxCalcModel.reading.source.literalModel
    "将第14条的调整后计税价格按第4条税率计算抵扣前税额。"
    "沿用第5条同一比例运算，输入、输出单位同步缩小十倍，不作分位舍入。"
    art5TaxDueTenthsOfFen
    (supporting := [.related art4RateModel.reading.source "适用百分之十税率。",
      .related art14Model.reading.source "调整后计税价格以十分之一分输入。"])

theorem recapture_gross_scale (b : Nat) :
    recaptureGross.expected b * 100 = b * art4RateModel.expected * 10 := by
  change art5TaxDueTenthsOfFen b * 100 = b * 10 * 10
  rw [(art4_and_art5_exact_ten_percent b).2]
  omega

/-- 已纳税额以分输入。仅在抵扣前税额已为零时，已纳税额待核也可确定净额。 -/
@[legal_model] def recaptureNet : LegalModel (Art14RecaptureFacts → Option Nat → Option Nat) :=
  art14Model.reading.source.literalModel
    "已办减免手续且退出减免范围时，按调整后价格计税再减已纳税额，净额最低为零。"
    "结果以百分之一分表示。登记先后另核，不能以逾期免除税款。"
    (fun f paid => do
      let base ← (art14Model.expected f).adjustedBaseTenthsOfFen
      let gross := recaptureGross.expected base
      match paid with
      | some p => some (gross - 100 * p)
      | none => if gross = 0 then some 0 else none)
    (supporting := [.related art4RateModel.reading.source "税率为百分之十。",
      .related art5TaxCalcModel.reading.source "先乘税率，再扣已纳税额。"])
    (assumptions := ["财政部 税务总局公告2019年第71号第七项（三）规定抵减已纳税额及零下限。"])
    (externalFacts := ["已办减免手续及退出事实、初次申报计税价格和日期、退出日期、该车已纳税额。"])

theorem recapture_net_exact (f : Art14RecaptureFacts) (p : Nat) :
    recaptureNet.expected f (some p) =
      (art14Evaluate f).adjustedBaseTenthsOfFen.map (fun b => b - 100 * p) := by
  change ((art14Evaluate f).adjustedBaseTenthsOfFen.bind
    (fun b => some (art5TaxDueTenthsOfFen b - 100 * p))) = _
  cases (art14Evaluate f).adjustedBaseTenthsOfFen with
  | none => rfl
  | some b => simp [(art4_and_art5_exact_ten_percent b).2]

theorem recapture_positive_iff (f : Art14RecaptureFacts) (p : Nat) :
    (∃ n, recaptureNet.expected f (some p) = some n ∧ 0 < n) ↔
      f.wasExemptOrReduced = .established ∧ f.ceasedExemptOrReducedScope = .established ∧
      ∃ y, fullYearsElapsed? f.initialDeclarationDate f.recaptureDate = some y ∧
        100 * p < f.initialDeclaredBaseFen * (10 - Nat.min 10 y) := by
  rw [recapture_net_exact]
  by_cases h : f.wasExemptOrReduced.and f.ceasedExemptOrReducedScope = .established
  · obtain ⟨ha, hb⟩ := (FactStatus.and_eq_established_iff _ _).mp h
    cases hy : fullYearsElapsed? f.initialDeclarationDate f.recaptureDate <;>
      simp [art14Evaluate, hy, ha, hb, applyAnnualTenPercentReductionTenths,
        remainingTenthsAfterAnnualReduction, FactStatus.established_and]
    omega
  · simp only [art14Evaluate, ite_eq_right h, Option.map_none, reduceCtorEq, false_and,
      exists_false, false_iff]
    exact fun ⟨a, b, _⟩ => h ((FactStatus.and_eq_established_iff _ _).mpr ⟨a, b⟩)

/-- 已纳金额缺证时给出确定数额，当且仅当每个可能的已纳金额都导出该数额。 -/
theorem unknown_credit_consensus (f : Art14RecaptureFacts) (n : Nat) :
    recaptureNet.expected f none = some n ↔
      ∀ p, recaptureNet.expected f (some p) = some n := by
  simp only [recapture_net_exact]
  change ((art14Evaluate f).adjustedBaseTenthsOfFen.bind
    (fun b => if art5TaxDueTenthsOfFen b = 0 then some 0 else none)) = some n ↔ _
  cases (art14Evaluate f).adjustedBaseTenthsOfFen with
  | none => simp
  | some b =>
    simp only [Option.bind_some, Option.map_some, (art4_and_art5_exact_ten_percent b).2]
    constructor
    · split
      · intro h p
        rw [← h, show b = 0 by assumption, Nat.zero_sub]
      · simp
    · intro h
      have h0 := Option.some.inj (h 0)
      have hb := Option.some.inj (h b)
      have hz : b = 0 := by omega
      simp [hz, show n = 0 by omega]

/-- 同样增加一笔已缴金额，在独立的退出、退车两案中作用相反。 -/
theorem paid_tax_opposite_effects (f : Art14RecaptureFacts) (r : Art15RefundFacts)
    (p extra b y : Nat)
    (hb : (art14Evaluate f).adjustedBaseTenthsOfFen = some b)
    (ht : r.taxPreviouslyPaid = .established)
    (hr : r.returnedToProducerOrSeller = .established)
    (hy : fullYearsElapsed? r.taxPaymentDate r.refundApplicationDate = some y) :
    recaptureNet.expected f (some (p + extra)) =
      (recaptureNet.expected f (some p)).map (fun n => n - 100 * extra) ∧
    (art15Evaluate { r with paidTaxFen := p + extra }).refundAmountTenthsOfFen =
      (art15Evaluate { r with paidTaxFen := p }).refundAmountTenthsOfFen.map
        (fun n => n + extra * (10 - Nat.min 10 y)) := by
  constructor
  · rw [recapture_net_exact, recapture_net_exact, hb]
    simp [Nat.mul_add, Nat.sub_sub]
  · simp [art15Evaluate, ht, hr, hy, FactStatus.established_and,
      applyAnnualTenPercentReductionTenths, remainingTenthsAfterAnnualReduction, Nat.add_mul]

/-- 退还给第三人、去向未核与满十年可申请但余额为零，分别保留。 -/
theorem refund_zero_vs_unverified (r : Art15RefundFacts) (y : Nat)
    (ht : r.taxPreviouslyPaid = .established)
    (hy : fullYearsElapsed? r.taxPaymentDate r.refundApplicationDate = some y)
    (ten : 10 ≤ y) :
    (art15Evaluate r).refundApplicationPermitted = r.returnedToProducerOrSeller ∧
    ((art15Evaluate r).refundAmountTenthsOfFen = some 0 ↔
      r.returnedToProducerOrSeller = .established) := by
  simp [art15Evaluate, ht, hy, FactStatus.established_and,
    applyAnnualTenPercentReductionTenths, remainingTenthsAfterAnnualReduction, Nat.min_eq_left ten]

/-- 只知已缴而金额未核时，所有正分值给出同一确定退税额的充要条件。
    以一分、两分检验必要性，无须将未知金额填为零。 -/
theorem refund_unknown_amount_iff (r : Art15RefundFacts) (n : Nat) :
    (∀ p : Nat, 0 < p →
      (art15Evaluate { r with paidTaxFen := p }).refundAmountTenthsOfFen = some n) ↔
      r.taxPreviouslyPaid = .established ∧ r.returnedToProducerOrSeller = .established ∧
      ∃ y, fullYearsElapsed? r.taxPaymentDate r.refundApplicationDate = some y ∧
        10 ≤ y ∧ n = 0 := by
  by_cases h : r.taxPreviouslyPaid.and r.returnedToProducerOrSeller = .established
  · obtain ⟨ht, hr⟩ := (FactStatus.and_eq_established_iff _ _).mp h
    cases hy : fullYearsElapsed? r.taxPaymentDate r.refundApplicationDate with
    | none =>
      simp [art15Evaluate, ht, hr, hy, FactStatus.established_and]
      exact ⟨1, by decide⟩
    | some y =>
      simp [art15Evaluate, ht, hr, hy, FactStatus.established_and,
        applyAnnualTenPercentReductionTenths, remainingTenthsAfterAnnualReduction]
      constructor
      · intro hall
        have h₁ := hall 1 (by decide)
        have h₂ := hall 2 (by decide)
        rcases Nat.le_total 10 y with ten | early
        · simp [Nat.min_eq_left ten] at h₁
          exact ⟨ten, h₁.symm⟩
        simp only [Nat.min_eq_right early] at h₁ h₂
        omega
      · rintro ⟨ten, rfl⟩ p _
        simp [Nat.min_eq_left ten]
  · constructor
    · intro hall
      have h₁ := hall 1 (by decide)
      simp [art15Evaluate, h] at h₁
    · exact fun ⟨ht, hr, _⟩ => (h ((FactStatus.and_eq_established_iff _ _).mpr ⟨ht, hr⟩)).elim

-- 合成金额均以分输入。初次计税价格 10001 分，满一年与差一天，已纳 900 分。
example :
    let f : Art14RecaptureFacts :=
      ⟨.established, .established, some .eq, 10001, ⟨2021, 3, 1⟩, ⟨2022, 3, 1⟩⟩
    recaptureNet.expected f (some 900) = some 9 ∧
    recaptureNet.expected f (some 901) = some 0 ∧
    recaptureNet.expected f none = none ∧
    recaptureNet.expected { f with initialDeclaredBaseFen := 10000 } (some 900) = some 0 ∧
    (art14Evaluate { f with paymentOrderBeforeTransferOrChange := none }).paidBeforeTransferOrChange =
      .undetermined ∧
    recaptureNet.expected { f with recaptureDate := ⟨2022, 2, 28⟩ } (some 900) = some 10010 ∧
    (art14Evaluate f).paidBeforeTransferOrChange = .negated ∧
    recaptureNet.expected { f with ceasedExemptOrReducedScope := .undetermined } (some 900) = none ∧
    recaptureNet.expected { f with recaptureDate := ⟨2020, 3, 1⟩ } (some 900) = none ∧
    recaptureNet.expected { f with recaptureDate := ⟨2031, 3, 1⟩ } none = some 0 := by
  decide

example :
    let r : Art15RefundFacts :=
      ⟨.established, .established, 901, ⟨2021, 3, 1⟩, ⟨2022, 3, 1⟩⟩
    (art15Evaluate r).refundAmountTenthsOfFen = some 8109 ∧
    (art15Evaluate { r with refundApplicationDate := ⟨2022, 2, 28⟩ }).refundAmountTenthsOfFen =
      some 9010 ∧
    (art15Evaluate { r with taxPreviouslyPaid := .undetermined }).refundApplicationPermitted =
      .undetermined ∧
    (art15Evaluate { r with taxPreviouslyPaid := .undetermined }).refundAmountTenthsOfFen = none ∧
    (art15Evaluate { r with refundApplicationDate := ⟨2021, 2, 29⟩ }).refundAmountTenthsOfFen =
      none ∧
    (art15Evaluate { r with refundApplicationDate := ⟨2031, 3, 1⟩ }).refundAmountTenthsOfFen =
      some 0 ∧
    (art15Evaluate { r with returnedToProducerOrSeller := .negated }).refundAmountTenthsOfFen =
      none := by
  decide

end CnLaw.Semantics.Economic.Taxation.VehiclePurchaseTaxRateReliefAndAdmin
