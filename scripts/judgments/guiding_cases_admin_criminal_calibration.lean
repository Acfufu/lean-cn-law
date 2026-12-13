import CnLaw.Semantics.Constitutional.Legislation.Conflict
import CnLaw.Semantics.Constitutional.Legislation.Rules
import CnLaw.Semantics.Administrative.AdministrativePenalty.Hearing
import CnLaw.Semantics.Criminal.WageOffences.UnpaidWagesSentencing
import CnLaw.Semantics.Procedural.CriminalProcedure.CompulsoryMedical

/-!
# 最高人民法院指导性案例校准套件（行政、刑事与程序卷）

本文件将最高人民法院公开发布的 4 件行政、宪法立法法、刑事与刑事程序里程碑指导性案例的核心裁判事实匿名编码，
直接导入并回放仓库现有的 `CnLaw/Semantics/` 实定法语义模型：

1. **指导性案例 5 号**（2012 年第 2 批之一，地方政府规章越权设定工业盐许可与处罚不予适用案）
   → `Legislation` × `Legislation.Rules`（校准结论：`model_confirmed`）
2. **指导性案例 6 号**（2012 年第 2 批之二，没收较大数额财产未告知听证权违法案）
   → `PenaltyHearing`（校准结论：`scope_refined`）
3. **指导性案例 28 号**（2014 年第 7 批之二，包工头拒不支付劳动报酬罪与立案前第三方垫付不阻却定罪案）
   → `UnpaidWagesSentencing`（校准结论：`scope_refined`）
4. **指导性案例 63 号**（2016 年第 13 批之三，强制医疗“有继续危害社会可能”司法综合判定案）
   → `CompulsoryMedical`（校准结论：`discretion_boundary_confirmed`）

运行方式：`lake env lean --run scripts/judgments/guiding_cases_admin_criminal_calibration.lean`
所有编译期定理均为 `private theorem`。
-/

namespace CnLaw.Calibration.AdminCriminal

open CnLaw.Semantics.Legislation
open CnLaw.Semantics.Legislation.Rules
open CnLaw.Semantics.PenaltyHearing
open CnLaw.Semantics.UnpaidWagesSentencing
open CnLaw.Semantics.CompulsoryMedical
open CnLaw.Organization

private def checkEq {α : Type} [DecidableEq α] [Repr α]
    (label : String) (actual expected : α) : IO Bool := do
  let ok := decide (actual = expected)
  let tag := if ok then "一致" else "差异"
  IO.println s!"[{tag}] {label}  实际={repr actual}  预期={repr expected}"
  return ok

/-! ## 1. 指导性案例 5 号：地方政府规章越权设定工业盐准运许可与行政处罚不予适用（立法法位阶与规章红线）

- 官方案号：江苏省苏州市金阊区人民法院（2009）金行初字第 0027 号行政判决（2011-04-29）。
- 核验事实：地方盐务局依据省级地方政府规章《江苏省〈盐业管理条例〉实施办法》，对购进 360 吨工业盐
  未办工业盐准运证的企业没收精制工业盐 121.7 吨、粉盐 93.1 吨并罚款 122,363 元；但上位法律（《行政许可法》
  《行政处罚法》）及国务院行政法规（《盐业管理条例》）均未设定工业盐准运许可或对非盐业公司批发盐的行政处罚。
  法院判决撤销处罚决定，确立地方政府规章违法增设许可、处罚在行政审判中不予适用。
-/

private def gc005LocalRuleEffects : Effects :=
  { rightsReduced := true
    obligationsAdded := true
    departmentalPowersAdded := false
    statutoryDutiesReduced := false }

private theorem gc005_upper_law_strictly_outranks_local_government_rule (sameReg prov : Bool) :
    higher .law .localGovernmentRule sameReg prov = true ∧
    higher .administrativeRegulation .localGovernmentRule sameReg prov = true ∧
    higher .localGovernmentRule .law sameReg prov = false ∧
    higher .localGovernmentRule .administrativeRegulation sameReg prov = false := by
  cases sameReg <;> cases prov <;> decide

private theorem gc005_local_rule_adding_obligations_without_basis_forbidden :
    individualRestriction gc005LocalRuleEffects = true ∧
    localEffectAllowed false gc005LocalRuleEffects = false ∧
    localEffectAllowed true gc005LocalRuleEffects = true := by
  decide

/-! ## 2. 指导性案例 6 号：没收较大数额涉案财产须告知听证权（1996 行政处罚法第 42 条 → 2021 第 63 条）

- 官方案号：四川省成都市中级人民法院（2006）成行终字第 228 号行政判决（2006-09-28）。
- 核验事实：行政机关作出没收 32 台电脑主机（价值超过当地经营活动“较大数额”20,000 元标准）的处罚决定，
  仅告知一般陈述申辩权而未告知听证权（`.notInformed`）。1996 年《行政处罚法》第 42 条字面仅列举
  “较大数额罚款”，指导性案例 6 号将没收较大数额财产纳入“等”字听证范围，2021 年修法第 63 条第 1 款第 2 项
  直接将其成文化（`.confiscate largeProceeds highValueProperty`）。
-/

private def gc006ConfiscationProposal : Proposal :=
  { first := .confiscate false true
    others := []
    otherSerious := false
    separatelyPrescribed := false }

private theorem gc006_high_value_confiscation_requires_hearing_notice :
    informRequired gc006ConfiscationProposal = true ∧
    stage gc006ConfiscationProposal .notInformed = .informParty := by
  decide

private theorem gc006_hearing_request_five_workday_boundary :
    stage gc006ConfiscationProposal (.requested 5) = .mustOrganize ∧
    stage gc006ConfiscationProposal (.requested 6) = .beyondFiveDays := by
  decide

private theorem gc006_non_high_value_confiscation_drops_outside_art63 :
    let smallConfiscation : Proposal :=
      { gc006ConfiscationProposal with first := .confiscate false false }
    informRequired smallConfiscation = false ∧
    stage smallConfiscation .notInformed = .outsideArticle63 := by
  decide

/-! ## 3. 指导性案例 28 号：包工头拒不支付劳动报酬罪与立案前第三方垫付不阻却定罪（防假阳性校准）

- 官方案号：四川省双流县人民法院（2011）双流刑初字第 544 号刑事判决（2011-12-29）。
- 核验事实：无用工主体资格的包工头收讫工程款 51 万余元后拖欠 20 余名民工工资 12 万余元，2011-06-09 经人社部门
  责令支付后次日逃匿；2011-06-30（公安机关 2011-07-04 刑事立案前）工程总承包商代为垫付了该 12 万余元工资；
  2011-07-12 被告人在异地被抓获（无自首）。法院判处有期徒刑一年并处罚金二万元，最高法确立：第三方在刑事立案前
  代为垫付劳动报酬，不影响对行为人追究拒不支付劳动报酬罪刑事责任。
- 校准价值（关键防假阳性边界）：
  1. 在法释〔2013〕3 号施行后（如 2014-06-26 案例发布日），若调用方误将总包方立案前垫付填入
     `cureStage = some .beforeCriminalFiling`，模型会返回 `some .mayTreatAsNotCrime`（严重假阳性！）；
  2. 依指导性案例 28 号校准输入口径——仅承认行为人本人（或代表其意志）之清偿——则被告人本人的补救阶段为
     `.notCompletedBeforeFirstJudgment`，`specialRoute` 严格返回 `some .unavailable`；
  3. 同时核验时际门控（2011-12-29 判决日早于 2013-01-23 司法解释施行日返回 `none`）以及被抓获无自首时
     刑法第 67 条免罚通道恒为 `some false`。
-/

private def gc028CalibratedSpecial : SpecialFacts :=
  { interpretationApplies := true
    cureStage := some .notCompletedBeforeFirstJudgment
    seriousConsequences := some false
    completedBeforeRelevantJudgment := some false }

private def gc028NaiveThirdPartyPaymentMisclassification : SpecialFacts :=
  { gc028CalibratedSpecial with cureStage := some .beforeCriminalFiling }

private def gc028GeneralArrested : GeneralFacts :=
  { voluntarySurrenderFound := some false
    lighterCrimeFound := none
    minorCircumstancesAndNoNeedToPunishFound := some false }

private theorem gc028_third_party_advance_misclassification_false_positive_exposed :
    specialRoute 20140626 gc028NaiveThirdPartyPaymentMisclassification =
      some .mayTreatAsNotCrime ∧
    specialRoute 20140626 gc028CalibratedSpecial = some .unavailable := by
  decide

private theorem gc028_pre_2013_judgment_date_respects_temporal_gate :
    specialRoute 20111229 gc028CalibratedSpecial = none ∧
    specialRoute 20130122 gc028CalibratedSpecial = none ∧
    specialRoute 20130123 gc028CalibratedSpecial = some .unavailable := by
  decide

private theorem gc028_arrested_no_surrender_bars_art67_and_art37 :
    mayExemptUnderArt67 gc028GeneralArrested = some false ∧
    mayExemptUnderArt37 gc028GeneralArrested = some false := by
  decide

/-! ## 4. 指导性案例 63 号：强制医疗“有继续危害社会可能”之司法综合判定边界（刑诉法第 302 条）

- 官方案号：四川省成都市武侯区人民法院（2013）武侯刑强初字第 1 号强制医疗决定书（2013-01-24）。
- 核验事实：被申请人患幻觉妄想型精神分裂症，2012-11-18 实施致命暴力行为，经法定司法精神病鉴定
  确认作案时无刑事责任能力、社会危害性达到犯罪程度且医院证明需继续治疗；诉讼代理人辩称缺乏医疗机构
  “继续危害社会可能性”评估报告（对应 `futureDanger = .undetermined`），法院驳回该辩护意见，
  结合病症类型、病情未减轻及外出必携带刀具等事实自行综合认定 `futureDanger = .established`，
  依法决定强制医疗；并明确指出若病情好转且监护人具备严加看管和送医能力（`futureDanger = .negated`），
  则不予强制医疗。
-/

private def gc063FindingsWith (future : FactStatus) : Findings :=
  { violence := .established
    publicDanger := .undetermined
    seriousPersonalDanger := .established
    mentalIllness := .established
    lawfulAppraisal := .established
    noCriminalLiability := .established
    futureDanger := future
    criminalDegree := .established }

private theorem gc063_three_valued_future_danger_boundary :
    eligible (gc063FindingsWith .established) = .established ∧
    courtDuty (some (gc063FindingsWith .established)) = some (.decideWithinMonths 1) ∧
    eligible (gc063FindingsWith .undetermined) = .undetermined ∧
    courtDuty (some (gc063FindingsWith .undetermined)) = none ∧
    eligible (gc063FindingsWith .negated) = .negated ∧
    courtDuty (some (gc063FindingsWith .negated)) = none := by
  decide

private theorem gc063_court_duty_established_iff_future_danger_established (f : FactStatus) :
    courtDuty (some (gc063FindingsWith f)) = some (.decideWithinMonths 1) ↔
      f = .established := by
  cases f <;> decide

private def runChecks : IO Bool := do
  let r5 ← checkEq "指导性案例5号（立法法位阶×地方政府规章红线）：上位法优于地方政府规章且无依据减损权利被拦截"
    (higher .law .localGovernmentRule true true,
     higher .administrativeRegulation .localGovernmentRule true true,
     localEffectAllowed false gc005LocalRuleEffects)
    (true, true, false)
  let r6 ← checkEq "指导性案例6号（行政处罚法第63条）：没收较大数额财产须告知听证权且5日申请边界精准"
    (stage gc006ConfiscationProposal .notInformed,
     stage gc006ConfiscationProposal (.requested 5),
     stage gc006ConfiscationProposal (.requested 6))
    (.informParty, .mustOrganize, .beyondFiveDays)
  let r28 ← checkEq "指导性案例28号（拒不支付劳动报酬罪）：区分第三方立案前垫付误判与行为人未履行"
    (specialRoute 20140626 gc028NaiveThirdPartyPaymentMisclassification,
     specialRoute 20140626 gc028CalibratedSpecial,
     specialRoute 20111229 gc028CalibratedSpecial,
     mayExemptUnderArt67 gc028GeneralArrested)
    (some .mayTreatAsNotCrime, some .unavailable, none, some false)
  let r63 ← checkEq "指导性案例63号（刑诉法第302条强制医疗）：继续危害社会可能三态精准分流"
    (courtDuty (some (gc063FindingsWith .established)),
     courtDuty (some (gc063FindingsWith .undetermined)),
     courtDuty (some (gc063FindingsWith .negated)))
    (some (.decideWithinMonths 1), none, none)
  return r5 && r6 && r28 && r63

end CnLaw.Calibration.AdminCriminal

def main : IO UInt32 := do
  let ok ← CnLaw.Calibration.AdminCriminal.runChecks
  return if ok then 0 else 1
