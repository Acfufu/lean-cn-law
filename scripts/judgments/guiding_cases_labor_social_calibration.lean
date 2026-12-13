import CnLaw.Semantics.Social.WorkInjury.WorkActivity
import CnLaw.Semantics.Social.LaborContract.FirstHireDoubleWage
import CnLaw.Semantics.Social.LaborContract.Noncompete
import CnLaw.Semantics.Social.LaborContract.NoncompeteCompensation

/-!
# 最高人民法院指导性案例校准套件（劳动与社会保障卷）

本文件将最高人民法院公开发布的 3 件劳动与社会保障领域里程碑指导性案例（与既有
`guiding_cases_labor_and_time_effect.lean` 中的第 18 号、第 183 号零重叠）的核心裁判事实匿名编码，
直接导入并回放仓库现有的 `CnLaw/Semantics/Social/` 模型：

1. **指导性案例 40 号**（2014 年第 9 批之三，多工作场所间合理区域受伤与工作过失不排除工伤案）
   → `WorkActivity`（校准结论：`model_confirmed`）
2. **指导性案例 179 号**（2022 年第 32 批之一，名为合作协议实具劳动合同必备条款不触发二倍工资案）
   → `FirstHireDoubleWage`（校准结论：`scope_refined`）
3. **指导性案例 190 号**（2022 年第 34 批之二，竞业限制竞争关系实质审查不拘泥营业执照经营范围案）
   → `LaborNoncompete` × `NoncompeteCompensation`（校准结论：`discretion_boundary_confirmed`）

运行方式：`lake env lean --run scripts/judgments/guiding_cases_labor_social_calibration.lean`
金额统一以“分”计（1 元 = 100 分）。所有编译期定理均为 `private theorem`。
-/

namespace CnLaw.Calibration.LaborSocial

open CnLaw.Semantics.WorkActivity
open CnLaw.Semantics.FirstHireDoubleWage
open CnLaw.Semantics.LaborNoncompete
open CnLaw.Semantics.NoncompeteCompensation

private def checkEq {α : Type} [DecidableEq α] [Repr α]
    (label : String) (actual expected : α) : IO Bool := do
  let ok := decide (actual = expected)
  let tag := if ok then "一致" else "差异"
  IO.println s!"[{tag}] {label}  实际={repr actual}  预期={repr expected}"
  return ok

/-! ## 1. 指导性案例 40 号：多个工作场所间合理区域受伤认定工伤（法释〔2014〕9 号第 4 条第 3 项）

- 官方案号：天津市高级人民法院（2005）津高行终字第 0034 号行政判决（2005-07-11）。
- 核验事实：员工受公司领导指派于工作时间驾车赴北京机场接人，从八楼办公室下至一楼院内停车处取车途中
  在一楼台阶摔伤（`duringWork = true`、`atWorkplace = false`、`reasonableArea = true`、
  `betweenDutySites = true`、`dueToWork = true`）；行政机关以职工行走不够谨慎（过失）不予认定工伤，
  法院判决撤销不予认定决定，确立“多工作场所间合理区域”及“工作过失不阻却工伤认定”规则，后由法释〔2014〕9 号
  第 4 条第 3 项成文化。
-/

private def gc040InjuryFacts : Injury :=
  { duringWork := true
    atWorkplace := false
    nonWorkProved := none
    employerEvent := false
    otherEntityEvent := false
    assignedToEvent := false
    reasonableArea := true
    betweenDutySites := true
    dueToWork := true
    otherDutyRelated := false }

private theorem gc040_between_duty_sites_supported :
    recognition gc040InjuryFacts = .supported := by
  decide

private theorem gc040_outside_reasonable_area_or_non_work_not_shown :
    recognition { gc040InjuryFacts with reasonableArea := false } = .notShown ∧
    recognition { gc040InjuryFacts with dueToWork := false } = .notShown := by
  decide

private theorem gc040_independent_of_nonwork_evidence_status (ev : Option Bool) :
    recognition { gc040InjuryFacts with nonWorkProved := ev } = .supported := by
  cases ev with
  | none => decide
  | some b => cases b <;> decide

/-! ## 2. 指导性案例 179 号：具备劳动合同必备条款的书面合作协议不触发未签合同二倍工资（第 10、17、82 条）

- 官方案号：北京市第一中级人民法院（2018）京 01 民终 5911 号民事判决（2018-09-26）、
  北京市高级人民法院（2019）京民申 986 号民事裁定（2019-04-30）。
- 核验事实：2016-04-08（格里高利日序 `736062`）双方签订书面《合作设立茶叶经营项目的协议》，
  载明聘任项目经理、月基本工资 10,000 元及工作内容，员工实际工作至 2017-05-08（日序 `736457`）。
  一审将协议排除在“书面劳动合同”之外，判付 2016-05-08 至 2017-04-07 共 11 个月未签书面劳动合同二倍工资差额
  103,144.90 元；二审改判撤销该项判赔，最高法采为指导性案例 179 号：书面协议实质包含劳动合同核心条款的，
  视为已订立书面劳动合同，不支持二倍工资。
- 校准价值（防假阳性）：若未先做实质合同定性而直接输入 `signedOn = none`，模型准确复现被二审撤销的一审假阳性
  （11 个月二倍工资 + 视为订立无固定期限劳动合同）；按指导性案例 179 号规则将签约日 `some 736062` 纳入 `signedOn` 后，
  模型立即输出 `.noPeriod`（0 个月二倍工资、`.signedBeforeAnniversary`），与生效裁判严丝合缝。
-/

private def gc179Calendar : Calendar :=
  { hired := 736062             -- 2016-04-08
    firstChargeable := 736092   -- 2016-05-08
    anniversary := 736427       -- 2017-04-08
    firstFullMonth := 736092    -- 2016-05-08
    fullMonthEnds := [736123, 736153, 736184, 736215, 736245, 736276,
                      736306, 736337, 736368, 736396, 736427] }

private def gc179CalibratedFacts : CnLaw.Semantics.FirstHireDoubleWage.Facts :=
  { calendar := gc179Calendar
    scopeConfirmed := true
    signedOn := some 736062
    verifiedThrough := 736457   -- 2017-05-08
    art7 := .noExceptionEstablished
    actualWorkdays := none }

private def gc179NaiveFormalistFacts : CnLaw.Semantics.FirstHireDoubleWage.Facts :=
  { gc179CalibratedFacts with signedOn := none }

private theorem gc179_calendar_and_facts_valid :
    gc179Calendar.Valid ∧ gc179CalibratedFacts.Valid ∧ gc179NaiveFormalistFacts.Valid := by
  decide

private theorem gc179_calibrated_written_agreement_zero_double_wage :
    CnLaw.Semantics.FirstHireDoubleWage.assess gc179CalibratedFacts =
      some ⟨736092, 736062, .noPeriod, .signedBeforeAnniversary⟩ := by
  decide

private theorem gc179_naive_formalist_omission_reproduces_reversed_first_instance :
    CnLaw.Semantics.FirstHireDoubleWage.assess gc179NaiveFormalistFacts =
      some ⟨736092, 736427, .payable ⟨11, []⟩,
        .deemedOpenEnded 736427 .requestSupported false⟩ := by
  decide

/-! ## 3. 指导性案例 190 号：竞业限制竞争关系实质审查与补偿标准边界（第 23、24 条及解释（二）第 13 条）

- 官方案号：上海市第一中级人民法院（2021）沪 01 民终 12282 号民事判决（2022-01-26）。
- 核验事实：数据分析岗员工月薪 20,000 元（年总工资 24,000,000 分），离职前签订 24 个月竞业限制协议
  （2020-07-28 至 2022-07-27）；原用人单位主营金融信息终端服务，新入职企业主营文化社区与视频平台，
  仅营业执照均登记“计算机软硬件开发、技术服务”。仲裁曾裁决违约金 200 万元，一审判赔 24 万元；
  二审改判撤销返还补偿金与违约金判项，同时维持双方继续履行竞业限制协议本身。
- 校准价值：
  1. 在 `LaborNoncompete` 中，劳动者接触保密事项（`exposed = true`）故竞业协议整体并非“不生效”
     （`support ≠ .nonEffect`，对应二审维持协议继续履行）；若用人单位按营业执照字面重合扩张限制范围，
     经司法实质审查认定该部分超出合理比例（`partExcessive = true`）即触发 `.invalidityOfExcess`；
  2. 在 `NoncompeteCompensation` 中，12 个月总工资 240,000 元对应的全国 30% 兜底月补偿为 6,000 元
     （`600_000 * 120` 单位），清晰展示模型将“竞争关系与协议有效性与否”留作外部司法认定输入的设计诚实性。
-/

private def gc190Clause : Clause :=
  { months := 24
    tradeSecrets := ⟨true, true⟩
    ipConfidentialMatters := ⟨false, false⟩ }

private theorem gc190_exposed_employee_clause_not_void_in_toto :
    ∀ (r : Requests) (excess : Bool), support gc190Clause r excess ≠ .nonEffect := by
  intro r excess
  intro h
  have hiff := (nonEffect_iff gc190Clause r excess).mp h
  exact Bool.noConfusion hiff.1

private theorem gc190_overbroad_license_overlap_scope_vs_substantive_scope :
    support gc190Clause ⟨true, true⟩ true = .invalidityOfExcess ∧
    support gc190Clause ⟨true, true⟩ false = .noConclusion := by
  decide

private theorem gc190_compensation_fallback_vs_agreed_rate :
    monthly .national .absent 24_000_000 248_000 = some (600_000 * 120) ∧
    monthly .national (.valid 339_846) 24_000_000 248_000 = some (339_846 * 120) ∧
    compensationClaim true true true .national .absent 24_000_000 248_000 =
      .due (600_000 * 120) := by
  decide

private def runChecks : IO Bool := do
  let r40 ← checkEq "指导性案例40号（工伤解释第4条第3项）：多工作场所间合理区域摔伤支持认定工伤"
    (recognition gc040InjuryFacts,
     recognition { gc040InjuryFacts with reasonableArea := false })
    (.supported, .notShown)
  let r179 ← checkEq "指导性案例179号（劳动合同法第10/17/82条）：书面合作协议具必备条款时不触发二倍工资（防假阳性）"
    ((CnLaw.Semantics.FirstHireDoubleWage.assess gc179CalibratedFacts).map Assessment.wages,
     (CnLaw.Semantics.FirstHireDoubleWage.assess gc179NaiveFormalistFacts).map Assessment.wages)
    (some .noPeriod, some (.payable ⟨11, []⟩))
  let r190 ← checkEq "指导性案例190号（竞业限制范围与补偿边界）：超范围条款无效而合法基础义务存续"
    (support gc190Clause ⟨true, true⟩ true,
     support gc190Clause ⟨true, true⟩ false,
     monthly .national .absent 24_000_000 248_000)
    (.invalidityOfExcess, .noConclusion, some (600_000 * 120))
  return r40 && r179 && r190

end CnLaw.Calibration.LaborSocial

def main : IO UInt32 := do
  let ok ← CnLaw.Calibration.LaborSocial.runChecks
  return if ok then 0 else 1
