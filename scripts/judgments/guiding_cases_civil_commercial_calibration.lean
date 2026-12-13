import CnLaw.Semantics.CivilCommercial.Contracts.BrokerJumpClause
import CnLaw.Semantics.CivilCommercial.Company.CompanyVeil
import CnLaw.Semantics.CivilCommercial.Property.SecurityDeposit
import CnLaw.Semantics.CivilCommercial.Bankruptcy.Contracts
import CnLaw.Semantics.CivilCommercial.Contracts.ConstructionPricePriority
import CnLaw.Semantics.CivilCommercial.IntellectualProperty.IpPunitiveDamages

/-!
# 最高人民法院指导性案例校准套件（民商事卷）

本文件将最高人民法院公开发布的 5 件民商事里程碑指导性案例的核心裁判事实匿名编码，
直接导入并回放仓库现有的 `CnLaw/Semantics/` 实定法语义模型，检验模型在真实司法裁判中的
吻合度、开放裁量边界与跨法条张力：

1. **指导性案例 1 号**（2011 年第 1 批之一，居间合同“跳单”案）→ `BrokerJumpClause`
   （校准结论：`discretion_boundary_confirmed`）
2. **指导性案例 15 号**（2013 年第 4 批之三，关联公司横向人格混同案）→ `CompanyLaw.Veil`
   （校准结论：`model_confirmed`）
3. **指导性案例 54 号**（2015 年第 11 批之二，保证金专户浮动余额质权案）→ `SecurityDeposit`
   （校准结论：`model_confirmed`）
4. **指导性案例 73 号**（2017 年第 15 批之四，破产视为解除与建设工程价款优先受偿权起算日案）
   → `BankruptcyContracts` × `ConstructionPricePriority`
   （校准结论：`statutory_tension_evidenced`）
5. **指导性案例 219 号**（2023 年第 39 批之三，侵害技术秘密顶格 5 倍惩罚性赔偿案）
   → `IpPunitiveDamages`
   （校准结论：`model_confirmed`）

运行方式：`lake env lean --run scripts/judgments/guiding_cases_civil_commercial_calibration.lean`
金额统一以“分”计（1 元 = 100 分）。所有编译期定理均为 `private theorem`，
以符合 `scripts/lean_inventory.lean` 对回放脚本的零公共定理审计边界。
-/

namespace CnLaw.Calibration.CivilCommercial

open CnLaw.Semantics.BrokerJumpClause
open CnLaw.Semantics.CompanyLaw.Veil
open CnLaw.Semantics.SecurityDeposit
open CnLaw.Semantics.BankruptcyContracts
open CnLaw.Semantics.ConstructionPricePriority
open CnLaw.Semantics.IpPunitiveDamages

private def checkEq {α : Type} [DecidableEq α] [Repr α]
    (label : String) (actual expected : α) : IO Bool := do
  let ok := decide (actual = expected)
  let tag := if ok then "一致" else "差异"
  IO.println s!"[{tag}] {label}  实际={repr actual}  预期={repr expected}"
  return ok

/-! ## 1. 指导性案例 1 号：居间合同“跳单”因果关系裁量边界（第 965 条）

- 官方案号：上海市第二中级人民法院（2009）沪二中民二（民）终字第 1508 号民事判决（2009-09-04）。
- 核验事实：涉案二手房经多家中介挂牌出售，原告中介报价 165 万元（确认书约定按实际成交价 1% 付违约金），
  另一中介报价 145 万元并促成以 138 万元成交（佣金 1.38 万元 = 1,380,000 分）。
  一审曾判赔 1.38 万元；二审改判驳回原告 1.65 万元诉请，认定买方通过其他公众正当途径获知同一房源，
  未利用原告提供的交易机会或媒介服务（`contributionUsed = .neither`）。
-/

private def gc001FinalFacts : BrokerJumpCase :=
  { acceptedService := true
    contributionUsed := .neither
    bypassedBroker := true
    concludedDirectly := true
    agreedFeeFen := some 1_380_000
    reasonableFeeFen := some 1_380_000 }

private def gc001ReversedFirstInstanceFacts : BrokerJumpCase :=
  { gc001FinalFacts with contributionUsed := .tradingOpportunity }

private theorem gc001_multi_broker_no_jump_clause :
    jumpClauseTriggered gc001FinalFacts = false ∧
    payableRemunerationFen gc001FinalFacts = none ∧
    unpaidClaimedFeeFen gc001FinalFacts = 1_380_000 := by
  decide

private theorem gc001_counterfactual_trading_opportunity_triggers :
    jumpClauseTriggered gc001ReversedFirstInstanceFacts = true ∧
    payableRemunerationFen gc001ReversedFirstInstanceFacts = some 1_380_000 := by
  decide

private theorem gc001_causal_pivot_only_contribution (c : BrokerContribution) :
    jumpClauseTriggered { gc001FinalFacts with contributionUsed := c } = true ↔ c ≠ .neither := by
  cases c <;> decide

/-! ## 2. 指导性案例 15 号：关联公司人格混同横向刺破（2023 年《公司法》第 23 条第 2 款）

- 官方案号：江苏省高级人民法院（2011）苏商终字第 0107 号民事判决（2011-10-19）。
- 核验事实：实际控制人（编号 1）控制三家关联公司——债务人甲公司（编号 2，欠付货款 10,511,710.71 元）、
  关联乙公司（编号 3）与关联丙公司（编号 4），三家公司在人员、业务、财务上高度混同，丧失独立人格并导致
  债权人利益严重受损；同时构造未参与混同的受控丁公司（编号 5）及无滥用情形对照，检验模型不误触发。
-/

private def gc015Episode : Episode :=
  { shareholder := 1
    controlled := [2, 3, 4, 5]
    used := [2, 3, 4]
    abusesPersonality := true
    abusesLimitedLiability := true
    evadesDebt := true
    harmedCompanies := [2] }

private theorem gc015_horizontal_affiliates_jointly_liable :
    horizontal [gc015Episode] 2 3 = true ∧
    horizontal [gc015Episode] 2 4 = true ∧
    horizontal [gc015Episode] 3 2 = true ∧
    horizontal [gc015Episode] 4 2 = true := by
  decide

private theorem gc015_uninvolved_controlled_subsidiary_not_liable :
    horizontal [gc015Episode] 2 5 = false ∧
    horizontal [gc015Episode] 5 2 = false := by
  decide

private theorem gc015_without_personality_abuse_no_horizontal_liability :
    let noAbuse := { gc015Episode with abusesPersonality := false }
    horizontal [noAbuse] 2 3 = false ∧ horizontal [noAbuse] 2 4 = false := by
  decide

private theorem gc015_local_harm_does_not_fabricate_vertical_on_other_affiliate :
    let affiliate3 : Debtor := ⟨3, [1], .established⟩
    horizontal [gc015Episode] 3 2 = true ∧ vertical affiliate3 gc015Episode = false := by
  decide

/-! ## 3. 指导性案例 54 号：保证金专门账户特定化与浮动余额质权（法释〔2020〕28 号第 70 条）

- 官方案号：安徽省高级人民法院（2013）皖民二终字第 00261 号民事判决（2013-11-19）、
  最高人民法院（2014）民申字第 1239 号民事裁定。
- 核验事实：担保公司在贷款行开立担保保证金专户（尾号 9511），未经贷款行同意不得动用，
  账户在 2009–2012 年间发生 107 笔业务、余额浮动；法院保全时余额 14,957,852 元（1,495,785,200 分），
  后续划扣金额 13,383,132.57 元（1,338,313,257 分）。生效裁判确认质权依法设立，余额浮动不影响特定化。
-/

private def gc054DepositFacts : CnLaw.Semantics.SecurityDeposit.Facts :=
  { form := .account
    setup := .dedicated
    securesPerformance := true
    creditorControls := true }

private theorem gc054_fluctuating_dedicated_account_valid_pledge :
    eligible gc054DepositFacts = true ∧
    rejectsFluctuationAlone gc054DepositFacts = true ∧
    CnLaw.Semantics.SecurityDeposit.assess (some gc054DepositFacts) 1_495_785_200 2_000_000_000 =
      .supported 1_495_785_200 ∧
    CnLaw.Semantics.SecurityDeposit.assess (some gc054DepositFacts) 1_338_313_257 2_000_000_000 =
      .supported 1_338_313_257 := by
  decide

private theorem gc054_losing_creditor_control_defeats_pledge :
    let uncontrolled := { gc054DepositFacts with creditorControls := false }
    eligible uncontrolled = false ∧
    rejectsFluctuationAlone uncontrolled = false ∧
    CnLaw.Semantics.SecurityDeposit.assess (some uncontrolled) 1_338_313_257 2_000_000_000 =
      .deniedOtherRightsReserved := by
  decide

private theorem gc054_any_fluctuating_balance_within_debt_supported (bal debt : Nat)
    (hle : bal ≤ debt) :
    CnLaw.Semantics.SecurityDeposit.assess (some gc054DepositFacts) bal debt = .supported bal := by
  rw [supported_iff]
  refine ⟨rfl, by decide, Or.inl ⟨rfl, rfl⟩, (Nat.min_eq_left hle).symm⟩

/-! ## 4. 指导性案例 73 号：破产法第十八条视为解除与建设工程价款优先受偿权起算日（跨模块张力校准）

- 官方案号：安徽省高级人民法院（2014）皖民一终字第 00054 号民事判决（2014-07-14）。
- 核验事实：施工合同约定竣工日为 2007-03-01（基准日 0），因发包人欠付工程款停工未竣工；
  2011-08-26（第 1639 日）法院裁定受理发包人破产申请，管理人在两个月内（至 2011-10-26，即受理后第 61 日、
  全局第 1700 日）未通知继续履行，依法视为解除合同；承包人于 2011-10-10（受理后第 45 日、全局第 1684 日）
  向管理人申报债权并主张优先受偿权。
- 双重校准发现：
  1. 跨法起算张力：若机械套用发包人主张的原约定竣工日（第 0 日），无论按旧批复 6 个月（180 日）还是现行司法解释
     18 个月（540 日），第 1684 日主张均落入 `.deniedExpired`；改以破产触发合同解除基准（第 1639 日）起算，
     第 1684 日（仅隔 45 日）在两套期限下均严格为 `.supported`；
  2. 破产期内提前申报边界：因承包人在受理后第 45 日（早于第 61 日二个月默示解除日）即已申报优先权，若将二个月届满日
     （第 1700 日）直接作为 `payableDay` 传入 `evaluateConstructionPriority`，模型因 `exDay < payDay` 显式返回
     `.undeterminedMissingDates`，暴露了“破产受理后、二个月届满前先行申报优先权”的真实时序接口边界。
-/

private def gc073BankruptcyScope : CnLaw.Semantics.BankruptcyContracts.Scope :=
  { accepted := true
    formedBefore := true
    debtorUnfinished := true
    otherUnfinished := true
    specialTreatment := false }

private def gc073BankruptcyRecord : CnLaw.Semantics.BankruptcyContracts.Record :=
  { twoMonths := 61
    demand := none
    notice := none }

private def gc073PriorityBase (payDay : Option Nat) (reasonableDays : Option Nat) :
    ConstructionPriorityInput :=
  { isContractingContractor := true
    isDecorationProject := false
    suitableForDiscountOrAuction := true
    demandedAndOverdue := true
    waiverOrRestrictionAgreed := false
    harmsConstructionWorkers := false
    payableDay := payDay
    reasonablePeriodDays := reasonableDays
    exerciseDay := some 1684 }

private theorem gc073_bankruptcy_art18_deemed_termination_at_two_months :
    CnLaw.Semantics.BankruptcyContracts.assess gc073BankruptcyScope gc073BankruptcyRecord 45 =
      .awaitingNotice ∧
    CnLaw.Semantics.BankruptcyContracts.assess gc073BankruptcyScope gc073BankruptcyRecord 61 =
      .deemedBySilence := by
  decide

private theorem gc073_literal_planned_completion_clock_denies_both_regimes :
    evaluateConstructionPriority (gc073PriorityBase (some 0) (some 180)) = .deniedExpired ∧
    evaluateConstructionPriority (gc073PriorityBase (some 0) none) = .deniedExpired := by
  decide

private theorem gc073_termination_clock_supports_both_regimes :
    evaluateConstructionPriority (gc073PriorityBase (some 1639) (some 180)) = .supported ∧
    evaluateConstructionPriority (gc073PriorityBase (some 1639) none) = .supported := by
  decide

private theorem gc073_pre_lapse_filing_exposes_model_order_guard :
    evaluateConstructionPriority (gc073PriorityBase (some 1700) (some 180)) =
      .undeterminedMissingDates := by
  decide

/-! ## 5. 指导性案例 219 号：侵害技术秘密“以侵权为业”顶格 5 倍惩罚性赔偿（法释〔2026〕7 号）

- 官方案号：最高人民法院（2019）最高法知民终 562 号民事判决（2020-11-24）。
- 核验事实：侵权人非法获取卡波生产工艺技术秘密且主营业务全部基于涉案侵权设备（构成“以侵害知识产权为业”）、
  前法定代表人已受刑事追究后仍持续侵权且拒交财务账册构成举证妨碍；法院按 50% 技术贡献率酌定可查实侵权获利基数
  为 600 万元（600,000,000 分），顶格适用 5 倍惩罚性赔偿确定经济损失 3,000 万元（3,000,000,000 分），
  另行支持维权合理开支 40 万元（40,000,000 分），合计 3,040 万元（3,040,000,000 分）。
- 精准校准：我们的 `IpPunitiveDamages` 模型精确复现 3,000 万元赔偿额 + 40 万元合理开支 = 3,040 万元总额
  （精确到分）；并对照证明：（1）传统“1 倍补偿 + 5 倍惩罚 = 6 倍”口径在法释〔2026〕7 号第 12 条下会被强制截断至
  5 倍总额上限（恰与本案 3,000 万元吻合）；（2）若误将 40 万元合理开支混入基数再乘以 5 倍，将虚增判赔 160 万元。
-/

private def gc219Elements : SubstantiveElements :=
  { plaintiffClaims := true
    validIpRight := true
    subject := .tradeSecret
    explicitAmount := true
    explicitMethod := true
    factsAndReasons := true
    intentional := true
    seriousCircumstances := true }

private theorem gc219_substantive_gate_and_base_match :
    subjectEligible .tradeSecret = true ∧
    substantiveGateOk gc219Elements = true ∧
    evaluateArt7Seriousness true = .shallFindSerious ∧
    determineBase (.ascertained 600_000_000) none none = some (.fromPrimary 600_000_000) := by
  decide

private theorem gc219_exact_fivefold_award_and_separate_expenses :
    computePunitiveAward 600_000_000 ⟨5, 1⟩ 40_000_000 =
      some {
        effectiveMultiplier := ⟨5, 1⟩
        cappedDamages := ⟨3_000_000_000, 1⟩
        reasonableExpensesFen := 40_000_000
        grandTotal := ⟨3_040_000_000, 1⟩
        cappedByArt12 := false
      } := by
  decide

private theorem gc219_additive_sixfold_capped_to_fivefold_total :
    totalMultiplierFromAdditive ⟨5, 1⟩ = some ⟨6, 1⟩ ∧
    computePunitiveAward 600_000_000 ⟨6, 1⟩ 40_000_000 =
      some {
        effectiveMultiplier := ⟨5, 1⟩
        cappedDamages := ⟨3_000_000_000, 1⟩
        reasonableExpensesFen := 40_000_000
        grandTotal := ⟨3_040_000_000, 1⟩
        cappedByArt12 := true
      } := by
  decide

private theorem gc219_folding_expenses_into_base_inflates_by_1_6m_yuan :
    erroneousFoldedTotal 600_000_000 40_000_000 ⟨5, 1⟩ = ⟨3_200_000_000, 1⟩ ∧
    3_200_000_000 - 3_040_000_000 = 160_000_000 := by
  decide

private def runChecks : IO Bool := do
  let r1 ← checkEq "指导性案例1号（民法典第965条）：多中介公开挂牌未利用原中介交易机会，不触发跳单报酬"
    (jumpClauseTriggered gc001FinalFacts, payableRemunerationFen gc001FinalFacts)
    (false, none)
  let r1cf ← checkEq "指导性案例1号（裁量边界对照）：若认定利用交易机会则触发约定1.38万元"
    (payableRemunerationFen gc001ReversedFirstInstanceFacts) (some 1_380_000)
  let r15 ← checkEq "指导性案例15号（公司法第23条第2款）：人格混同关联公司横向连带，未参与受控公司不连带"
    (horizontal [gc015Episode] 2 3, horizontal [gc015Episode] 2 4, horizontal [gc015Episode] 2 5)
    (true, true, false)
  let r54 ← checkEq "指导性案例54号（担保制度解释第70条）：保证金专户余额浮动仍享优先受偿权"
    (rejectsFluctuationAlone gc054DepositFacts,
     CnLaw.Semantics.SecurityDeposit.assess (some gc054DepositFacts) 1_338_313_257 2_000_000_000)
    (true, .supported 1_338_313_257)
  let r73 ← checkEq "指导性案例73号（破产法第18条×建工优先权）：二个月默示解除与起算日切换对照"
    (CnLaw.Semantics.BankruptcyContracts.assess gc073BankruptcyScope gc073BankruptcyRecord 61,
     evaluateConstructionPriority (gc073PriorityBase (some 0) (some 180)),
     evaluateConstructionPriority (gc073PriorityBase (some 1639) (some 180)),
     evaluateConstructionPriority (gc073PriorityBase (some 1700) (some 180)))
    (.deemedBySilence, .deniedExpired, .supported, .undeterminedMissingDates)
  let r219 ← checkEq "指导性案例219号（知产惩罚性赔偿解释第12条）：600万×5倍+40万合理开支=3040万元精确吻合"
    ((computePunitiveAward 600_000_000 ⟨5, 1⟩ 40_000_000).map (fun a => (a.cappedDamages.num, a.grandTotal.num)))
    (some (3_000_000_000, 3_040_000_000))
  return r1 && r1cf && r15 && r54 && r73 && r219

end CnLaw.Calibration.CivilCommercial

def main : IO UInt32 := do
  let ok ← CnLaw.Calibration.CivilCommercial.runChecks
  return if ok then 0 else 1
