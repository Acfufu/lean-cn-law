import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国注册会计师法》2026 年修正：报告义务、事务所准入与法律责任

2026-06-26 第十四届全国人民代表大会常务委员会第二十三次会议通过修改决定，
自 2027-01-01 起施行。本专题正面建模新法第 22、23、26、28、34、35、43、45、
47、48、50、52 条；第 20、21、24 条只在第 34、35、47、48 条的适用与处罚衔接
中核对，不单独建模其行为构成。法源为
https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202609/t20260924_4879693.html
与 https://www.npc.gov.cn/npc/c2/c30834/202606/t20260626_455830.html。

同一主体、事项与时点逐项核对。事实不足或矛盾记未定；结论仅限所引条款。
金额单位统一为整数分（1 元 = 100 分，1 万元 = 1,000,000 分）。
日数按起算事件当日为第 0 日，十五日含第 15 日、第十六日越界；
工作日换算、节假日顺延及送达日期另核。本专题不判断具体执业准则、
违法所得计算口径、裁量基准、跨法适用和个案过渡，也不将候选读法
写成现行法结论。旧法（2014 年修正）既有专题另核。
-/

namespace CnLaw.Semantics.Economic.CertifiedPublicAccountant.Amendment2026
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值析取与否定成立的通用展开"]
private theorem either_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立的通用展开"]
private theorem not_established_iff (s : FactStatus) :
    s.not = .established ↔ s = .negated := by
  cases s <;> decide

/-! ## 第 22 条 · 三类情形下的报告应对义务 -/

@[legal_model] structure Art22Facts where
  solicitedMisstatement : FactStatus
  withheldMaterials : FactStatus
  unreasonableRequest : FactStatus
  refused : FactStatus
  nonUnqualified : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art22Duty :
    LegalModel (Art22Facts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 22 "1"
       "注册会计师执行审计业务，遇有下列情形之一的，应当拒绝出具有关报告，或者出具非无保留意见的报告：（一）委托人或者被审计单位示意其作不实或者不当证明；（二）被审计单位以及相关单位和个人故意不提供有关会计资料和文件；（三）因委托人或者被审计单位有其他不合理要求，致使注册会计师出具的报告不能对财务会计的重要事项作出正确表述。"
     methods := [.literal]
     conclusion := "三类情形任一时，注册会计师须拒绝出具报告或者出具非无保留意见的报告；两者均未采取即违反本款。"
     scopeNote := "仅核报告应对义务，不判断三类情形是否成立、报告类型是否确属非无保留意见及是否另有其他义务。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2014-08-31"⟩ 20 "1"
         "注册会计师执行审计业务，遇有下列情形之一的，应当拒绝出具有关报告：",
         .historicalText, "2014 年修正文本第 20 条只规定拒绝出具有关报告；2026 年修正增加出具非无保留意见的报告作为替代路径。"⟩]
     externalFacts := ["三类情形各自是否存在、注册会计师是否拒绝出具报告、是否出具非无保留意见的报告。"] },
   fun f =>
     let trigger := f.solicitedMisstatement.or (f.withheldMaterials.or f.unreasonableRequest)
     FactStatus.all [trigger, f.refused.not, f.nonUnqualified.not]⟩

theorem art22_breach_iff (f : Art22Facts) :
    art22Duty.expected f = .established ↔
      (f.solicitedMisstatement = .established ∨ f.withheldMaterials = .established ∨
        f.unreasonableRequest = .established) ∧
      f.refused = .negated ∧ f.nonUnqualified = .negated := by
  simp [art22Duty, FactStatus.all_eq_established_iff, not_established_iff, either_iff]

/-- 2026 年文本新增的替代路径：已出具非无保留意见报告时，即使未拒绝，也不落入本款违反。 -/
theorem art22_new_non_unqualified_option :
    art22Duty.expected ⟨.established, .negated, .negated, .negated, .established⟩ = .negated := by
  unfold art22Duty
  decide

/-- 同一情形下三者均未采取，仍然违反本款。 -/
theorem art22_no_response_breach :
    art22Duty.expected ⟨.established, .negated, .negated, .negated, .negated⟩ = .established := by
  unfold art22Duty
  decide

/-- 无三类情形时，不因未拒绝或未出具非无保留意见而落入本款违反。 -/
theorem art22_no_trigger :
    art22Duty.expected ⟨.negated, .negated, .negated, .negated, .negated⟩ = .negated := by
  unfold art22Duty
  decide

/-! ## 第 23 条 · 报告禁止行为与“应当知道”的适用范围 -/

@[legal_model] def art23ShouldKnowScope :
    LegalModel (Nat → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 23 "3"
       "对被审计单位有前款第（一）项至第（四）项所列行为，注册会计师按照执业准则、规则应当知道的，适用前款规定。"
     methods := [.literal]
     conclusion := "“应当知道”规则只链接到第二款第（一）项至第（四）项；第（五）项不在该链接范围，须另行具备第（五）项自身的要件。"
     scopeNote := "条款仅表明适用范围，不单独确定实体责任；是否“应当知道”及被审计单位基础事实须外部核定。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2014-08-31"⟩ 21 "3"
         "对委托人有前款所列行为，注册会计师按照执业准则、规则应当知道的，适用前款规定。",
         .historicalText, "2014 年修正文本第 21 条第 3 款使用“对委托人有前款所列行为”；2026 年修正改为“对被审计单位有前款第（一）项至第（四）项所列行为”，缩小了项范围并替换主体称谓。"⟩]
     externalFacts := ["行为属于第（一）项至第（五）项中的哪一项，以及注册会计师是否按照执业准则、规则应当知道。"] },
   fun item shouldKnow =>
     if item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4 then shouldKnow
     else if item = 5 then .negated
     else .undetermined⟩

theorem art23_should_know_applies_iff (item : Nat) (shouldKnow : FactStatus) :
    art23ShouldKnowScope.expected item shouldKnow = .established ↔
      (item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4) ∧ shouldKnow = .established := by
  unfold art23ShouldKnowScope
  by_cases h : item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4
  · simp [h]
  · by_cases h5 : item = 5
    · simp [h5]
    · simp [h, h5]

/-- 第（五）项即使“应当知道”成立，也不能仅凭第 23 条第 3 款链接前款规定。 -/
theorem art23_item5_should_know_excluded :
    art23ShouldKnowScope.expected 5 .established = .negated := by
  decide

/-- 第（一）项至第（四）项在“应当知道”成立时进入前款适用范围。 -/
theorem art23_item1_should_know_included :
    art23ShouldKnowScope.expected 1 .established = .established := by
  decide

@[legal_model] structure Art23Item5Facts where
  maintainedSkepticism : FactStatus
  performedProcedures : FactStatus
  obtainedSufficientEvidence : FactStatus
  appropriateOpinion : FactStatus
  reportIssued : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art23Item5Violation :
    LegalModel (Art23Item5Facts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 23 "2"
       "（五）未保持应有的职业怀疑，且未履行必要的审计程序或者未获取充分适当的审计证据，发表不恰当的审计意见或者出具报告。"
     methods := [.literal]
     conclusion := "第（五）项须同时具备：未保持应有职业怀疑；未履行必要程序或未获取充分适当证据；发表不恰当意见或出具报告。三者缺一不成立。"
     scopeNote := "“出具报告”按原文作为独立后果分支处理，是否应限缩为不适当报告留待解释；本项不适用第 3 款“应当知道”链接。"
     assumptions := ["“未保持”“未履行”“未获取”分别以相应正面事实的否定表示。"]
     externalFacts := ["是否保持职业怀疑、是否履行必要程序、是否取得充分适当证据、意见是否恰当及是否出具报告。"] },
   fun f =>
     FactStatus.all [f.maintainedSkepticism.not,
       (f.performedProcedures.not.or f.obtainedSufficientEvidence.not),
       (f.appropriateOpinion.not.or f.reportIssued)]⟩

theorem art23_item5_violation_iff (f : Art23Item5Facts) :
    art23Item5Violation.expected f = .established ↔
      f.maintainedSkepticism = .negated ∧
      (f.performedProcedures = .negated ∨ f.obtainedSufficientEvidence = .negated) ∧
      (f.appropriateOpinion = .negated ∨ f.reportIssued = .established) := by
  simp [art23Item5Violation, FactStatus.all_eq_established_iff, not_established_iff, either_iff]

/-- 第（五）项以实际未保持职业怀疑等为要件；仅有“应当知道”而各项实际要件均具备时，不成立本项违反。 -/
theorem art23_item5_actual_requirements :
    art23Item5Violation.expected ⟨.established, .established, .established, .established, .negated⟩ =
      .negated := by
  unfold art23Item5Violation
  decide

@[legal_model] structure Art23ShouldKnowFacts where
  entityHasUnderlyingTreatment : FactStatus
  entityHasListedAct : FactStatus
  cpaShouldKnow : FactStatus
  deriving DecidableEq, Repr

/-- 第 23 条第 3 款“被审计单位有前款第（一）项至第（四）项所列行为”的两种候选读法：
字面读法要求被审计单位实施前款所列行为；体系目的读法是指向前款各项所描述的
被审计单位财务会计处理等基础情形。两者均待有权解释核实。 -/
@[legal_model] def art23ShouldKnowReadings :
    LegalModel (CnLaw.Interpretation.Candidate Art23ShouldKnowFacts ×
      CnLaw.Interpretation.Candidate Art23ShouldKnowFacts) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 23 "3"
       "对被审计单位有前款第（一）项至第（四）项所列行为，注册会计师按照执业准则、规则应当知道的，适用前款规定。"
     methods := [.literal, .systematic]
     conclusion := "第 3 款的主语“被审计单位”与“所列行为”在前款中分别指向注册会计师的报告行为，存在字面与体系两种读法。"
     scopeNote := "只比较读法对同一事实的适用差异，不认定立法瑕疵，不选定现行解释。"
     externalFacts := ["被审计单位是否存在前款各项所指向的基础财务会计处理，及其字面行为。"] },
   let common : Art23ShouldKnowFacts → Prop := fun f =>
     f.cpaShouldKnow ≠ .undetermined ∧
       (f.entityHasUnderlyingTreatment ≠ .undetermined ∨ f.entityHasListedAct ≠ .undetermined)
   let literal : CnLaw.Interpretation.Candidate Art23ShouldKnowFacts :=
     { id := "literalEntityListedAct"
       provisionId := "cn_05_017#art23.3"
       methods := [.literal]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国注册会计师法（2026年修正）",
                  scopeNote := "第 23 条第 3 款字面。" }
       status := .unverified
       applies := common
       holds := fun f => f.entityHasListedAct = .established ∧ f.cpaShouldKnow = .established }
   let purposive : CnLaw.Interpretation.Candidate Art23ShouldKnowFacts :=
     { literal with
       id := "purposiveUnderlyingTreatment"
       methods := [.systematic, .purposive]
       holds := fun f =>
         f.entityHasUnderlyingTreatment = .established ∧ f.cpaShouldKnow = .established }
   (literal, purposive)⟩

/-- 同一组事实：被审计单位存在财务处理基础情形，但未实施前款字面所列报告行为，
且注册会计师应当知道时，两种读法结论相反。 -/
theorem art23_should_know_reading_split :
    let f : Art23ShouldKnowFacts := ⟨.established, .negated, .established⟩
    let c := art23ShouldKnowReadings.expected
    c.1.applies f ∧ c.2.applies f ∧ ¬ c.1.holds f ∧ c.2.holds f := by
  simp [art23ShouldKnowReadings]

/-- 两种读法均未被任何有权解释确认。 -/
theorem art23_should_know_readings_unverified :
    art23ShouldKnowReadings.expected.1.status = .unverified ∧
      art23ShouldKnowReadings.expected.2.status = .unverified := by
  decide

/-- 注册会计师是否“应当知道”未定时，两种候选读法均不进入适用域。 -/
theorem art23_should_know_readings_need_knowledge :
    let c := art23ShouldKnowReadings.expected
    let f : Art23ShouldKnowFacts := ⟨.established, .negated, .undetermined⟩
    ¬ c.1.applies f ∧ ¬ c.2.applies f := by
  simp [art23ShouldKnowReadings]

/-- “应当知道”成立且基础事实任一项已有结论时，两种读法均进入适用域。 -/
theorem art23_should_know_readings_apply_when_one_side_known :
    let c := art23ShouldKnowReadings.expected
    let f : Art23ShouldKnowFacts := ⟨.undetermined, .established, .established⟩
    c.1.applies f ∧ c.2.applies f := by
  simp [art23ShouldKnowReadings]

/-- 体系目的读法须以基础财务会计处理成立为前提，不能用“应当知道”替代该要件。 -/
theorem art23_should_know_readings_purposive_requires_treatment :
    let c := art23ShouldKnowReadings.expected
    let f : Art23ShouldKnowFacts := ⟨.negated, .established, .established⟩
    c.1.holds f ∧ ¬ c.2.holds f := by
  simp [art23ShouldKnowReadings]

/-! ## 第 26 条 · 有限责任公司形式的条件与证券服务禁止 -/

@[legal_model] structure LlcFacts where
  registeredCapitalFen : Nat
  fullTimeCpas : Nat
  otherConditions : FactStatus
  securitiesBusiness : FactStatus
  otherRestrictedBusiness : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art26Llc :
    LegalModel (LlcFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 26 "1"
       "会计师事务所符合下列条件的，可以是负有限责任的法人：（一）不少于三十万元的注册资本；（二）有一定数量的专职从业人员，其中至少有五名注册会计师；（三）国务院财政部门规定的其他条件。"
     methods := [.literal]
     conclusion := "负有限责任的会计师事务所须同时满足第 1 款三项形式条件，且不得从事第 2 款禁止的证券服务业务或者法律、行政法规、国务院财政部门规章规定的其他特定业务；任一条件不满足即不符合。"
     scopeNote := "合并判断第 1 款形式条件与第 2 款业务禁止；证券服务业务及其他特定业务的具体范围另核。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2027-01-01"⟩ 26 "2"
         "有限责任会计师事务所不得从事证券服务业务以及法律、行政法规、国务院财政部门规章规定其不得从事的关系社会公共利益的其他特定业务。",
         .relatedProvision, "第 2 款另设业务禁止，与本款形式条件合并判断；不取代第 1 款的三项形式条件。"⟩,
       ⟨.inEdition ⟨"cn_05_017", "2014-08-31"⟩ 24 "1"
         "会计师事务所符合下列条件的，可以是负有限责任的法人：",
         .historicalText, "2014 年修正文本第 24 条只列注册资本、专职从业人员中注册会计师人数及其他条件，未在此条规定证券服务业务限制。"⟩]
     externalFacts := ["注册资本、专职从业人员中注册会计师人数、国务院财政部门规定的其他条件是否成立。"] },
   fun f =>
     let capitalOk := FactStatus.ofBool (decide (30000000 ≤ f.registeredCapitalFen))
     let cpaOk := FactStatus.ofBool (decide (5 ≤ f.fullTimeCpas))
     FactStatus.all [capitalOk, cpaOk, f.otherConditions,
       f.securitiesBusiness.not, f.otherRestrictedBusiness.not]⟩

theorem art26_llc_iff (f : LlcFacts) :
    art26Llc.expected f = .established ↔
      30000000 ≤ f.registeredCapitalFen ∧ 5 ≤ f.fullTimeCpas ∧
      f.otherConditions = .established ∧ f.securitiesBusiness = .negated ∧
      f.otherRestrictedBusiness = .negated := by
  simp only [art26Llc, FactStatus.all_eq_established_iff]
  by_cases hc : 30000000 ≤ f.registeredCapitalFen <;>
    by_cases hp : 5 ≤ f.fullTimeCpas <;>
    simp [FactStatus.ofBool, hc, hp, not_established_iff]

/-- 注册资本与人数均达标但属证券服务业务时，第 2 款禁止其采用有限责任形式。 -/
theorem art26_securities_bar :
    art26Llc.expected ⟨30000000, 5, .established, .established, .negated⟩ = .negated := by
  unfold art26Llc
  decide

/-- 注册资本恰好三十万元、五名注册会计师及其他条件成立且无禁止业务，符合本款。 -/
theorem art26_edges :
    art26Llc.expected ⟨30000000, 5, .established, .negated, .negated⟩ = .established ∧
    art26Llc.expected ⟨29999999, 5, .established, .negated, .negated⟩ = .negated ∧
    art26Llc.expected ⟨30000000, 4, .established, .negated, .negated⟩ = .negated := by
  unfold art26Llc
  decide

/-! ## 第 28 条 · 审批、备案通知与登记期限 -/

@[legal_model] structure Art28Timing where
  decisionElapsed : Nat
  notificationElapsed : Nat
  registrationElapsed : Nat
  deriving DecidableEq, Repr

@[legal_model] def art28Timeliness :
    LegalModel (Art28Timing → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 28 "1"
       "审批机关应当自收到申请文件之日起十五日内决定批准或者不批准。"
     methods := [.literal]
     conclusion := "审批机关自收到申请文件起十五日内作出决定；省级批准的应报国务院财政部门备案，国务院财政部门发现批准不当的，应自收到备案报告起十五日内通知原审批机关重新审查；设立后应自批准之日起六十日内办理登记。三个分量仅在各自义务已触发时读取，通知期不延伸为重新审查完成期。"
     scopeNote := "只核三个期间的上限与各自起算事件，不判断决定内容、备案材料、通知义务触发事实或逾期后果；第二分量以省级批准、发现批准不当并应通知重新审查为义务触发前提，审批正常或仅收到备案报告不能仅凭超过十五日认定违反通知义务；工作日顺延另核。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2027-01-01"⟩ 28 "2"
         "省、自治区、直辖市人民政府财政部门批准的会计师事务所，应当报国务院财政部门备案。国务院财政部门发现批准不当的，应当自收到备案报告之日起十五日内通知原审批机关重新审查。",
         .relatedProvision, "备案通知期限为十五日；重新审查本身的完成期限未在本句规定。"⟩,
       ⟨.inEdition ⟨"cn_05_017", "2027-01-01"⟩ 28 "3"
         "设立会计师事务所应当自批准之日起六十日内，向承担经营主体登记工作的部门办理登记。",
         .relatedProvision, "登记期限为六十日。"⟩,
       ⟨.inEdition ⟨"cn_05_017", "2014-08-31"⟩ 26 "1"
         "审批机关应当自收到申请文件之日起三十日内决定批准或者不批准。",
         .historicalText, "2014 年修正文本第 26 条第 1 款的审批决定期限为三十日；2026 年修正缩短为十五日。"⟩]
     assumptions := ["以收到申请文件或批准之日为第 0 日；十五日、六十日均含末日。"],
     externalFacts := ["实际收到申请文件日、作出决定日、收到备案报告日、发现批准不当并触发通知义务的事实、作出通知日、批准日及办理登记日。"] },
   fun f =>
     (FactStatus.ofBool (decide (f.decisionElapsed ≤ 15)),
      FactStatus.ofBool (decide (f.notificationElapsed ≤ 15)),
      FactStatus.ofBool (decide (f.registrationElapsed ≤ 60)))⟩

/-- 对任意三个自然数，三分量分别只与各自上限比较，互不混用。 -/
theorem art28_timeliness_exact (decision notification registration : Nat) :
    art28Timeliness.expected ⟨decision, notification, registration⟩ =
      (FactStatus.ofBool (decide (decision ≤ 15)),
       FactStatus.ofBool (decide (notification ≤ 15)),
       FactStatus.ofBool (decide (registration ≤ 60))) := by rfl

theorem art28_components_exact (decision notification registration : Nat) :
    (art28Timeliness.expected ⟨decision, notification, registration⟩).1 =
        FactStatus.ofBool (decide (decision ≤ 15)) ∧
    (art28Timeliness.expected ⟨decision, notification, registration⟩).2.1 =
        FactStatus.ofBool (decide (notification ≤ 15)) ∧
    (art28Timeliness.expected ⟨decision, notification, registration⟩).2.2 =
        FactStatus.ofBool (decide (registration ≤ 60)) := by
  simp [art28Timeliness]

/-- 两组三个分量均非零的场景：15/1/60 三项按期；1/16/61 仅第一项按期。 -/
theorem art28_nonzero_scenarios :
    let a := art28Timeliness.expected ⟨15, 1, 60⟩
    let b := art28Timeliness.expected ⟨1, 16, 61⟩
    a.1 = .established ∧ a.2.1 = .established ∧ a.2.2 = .established ∧
      b.1 = .established ∧ b.2.1 = .negated ∧ b.2.2 = .negated := by
  decide

theorem art28_decision_boundaries :
    (art28Timeliness.expected ⟨15, 0, 0⟩).1 = .established ∧
    (art28Timeliness.expected ⟨16, 0, 0⟩).1 = .negated := by
  unfold art28Timeliness
  decide

theorem art28_notification_boundaries :
    (art28Timeliness.expected ⟨0, 15, 0⟩).2.1 = .established ∧
    (art28Timeliness.expected ⟨0, 16, 0⟩).2.1 = .negated := by
  unfold art28Timeliness
  decide

theorem art28_registration_boundaries :
    (art28Timeliness.expected ⟨0, 0, 60⟩).2.2 = .established ∧
    (art28Timeliness.expected ⟨0, 0, 61⟩).2.2 = .negated := by
  unfold art28Timeliness
  decide

/-- 第 28 条第 2 款对原审批机关完成重新审查的期限没有规定。
两种候选（无期限 / 类推十五日）并列待核，仅证明期限缺位会影响逾期评价。 -/
@[legal_model] def art28RereviewDeadlineCandidates :
    LegalModel (CnLaw.Interpretation.Candidate Nat × CnLaw.Interpretation.Candidate Nat) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 28 "2"
       "国务院财政部门发现批准不当的，应当自收到备案报告之日起十五日内通知原审批机关重新审查。"
     methods := [.literal]
     conclusion := "本句只设通知期限和“重新审查”义务，没有规定原审批机关在多长期限内完成重新审查，也没有规定逾期后果。"
     scopeNote := "无期限候选是字面缺位，不是认定可以无限拖延；是否受其他程序规范或合理期限原则约束另核。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2014-08-31"⟩ 26 "2"
         "省、自治区、直辖市人民政府财政部门批准的会计师事务所，应当报国务院财政部门备案。国务院财政部门发现批准不当的，应当自收到备案报告之日起三十日内通知原审批机关重新审查。",
         .historicalText, "2014 年文本第 26 条第 2 款同样只设通知期限，未规定重新审查完成期限；2026 年将通知期限由三十日缩短为十五日。"⟩]
     externalFacts := ["原审批机关实际完成重新审查的日期，以及是否有其他期限依据。"] },
   let common : Nat → Prop := fun _ => True
   let noCap : CnLaw.Interpretation.Candidate Nat :=
     { id := "noCompletionPeriod"
       provisionId := "cn_05_017#art28.2"
       methods := [.literal]
       basis := { kind := .statutoryText, sourceTitle := "中华人民共和国注册会计师法（2026年修正）",
                  scopeNote := "第 28 条第 2 款字面。" }
       status := .unverified
       applies := common
       holds := fun _ => True }
   let analogy15 : CnLaw.Interpretation.Candidate Nat :=
     { noCap with
       id := "rereviewWithinFifteenDays"
       methods := [.systematic]
       holds := fun days => days ≤ 15 }
   (noCap, analogy15)⟩

/-- 完成重新审查发生于通知后第 16 日时，无期限候选允许而十五日候选不允许。 -/
theorem art28_rereview_deadline_split :
    let c := art28RereviewDeadlineCandidates.expected
    c.1.applies 16 ∧ c.2.applies 16 ∧ c.1.holds 16 ∧ ¬ c.2.holds 16 := by
  unfold art28RereviewDeadlineCandidates
  decide

/-- 第 28 条第 2 款候选的十五日边界：第 15 日仍在类比期限内，第 16 日越界。 -/
theorem art28_rereview_deadline_boundary :
    let c := art28RereviewDeadlineCandidates.expected
    c.1.applies 15 ∧ c.2.applies 15 ∧ c.1.holds 15 ∧ c.2.holds 15 ∧ ¬ c.2.holds 16 := by
  unfold art28RereviewDeadlineCandidates
  decide

/-! ## 第 34、35 条 · 规则对会计师事务所的适用与禁止行为范围 -/

@[legal_model] def art34FirmRules : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 34 "1"
       "本法第二十条至第二十三条的规定，适用于会计师事务所。"
     methods := [.literal]
     conclusion := "第 20 条至第 23 条适用于会计师事务所，条号范围为闭区间 20 至 23。"
     scopeNote := "只核条文适用范围，不改变各条内部的主体表述。" },
   fun n => decide (20 ≤ n ∧ n ≤ 23)⟩

theorem art34_applies_iff (n : Nat) :
    art34FirmRules.expected n = true ↔ 20 ≤ n ∧ n ≤ 23 := by
  simp [art34FirmRules]

@[legal_model] def art35FirmProhibited : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 35 "1"
       "会计师事务所不得有本法第二十四条第（一）项至第（四）项、第（六）项、第（七）项所列的行为。"
     methods := [.literal]
     conclusion := "会计师事务所被禁止实施第 24 条第（一）至（四）项、第（六）项、第（七）项行为，第（五）项不在本句列举范围内。"
     scopeNote := "仅核本句对事务所的禁止范围；注册会计师个人适用第 24 条全部各项。" },
   fun item => decide (item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4 ∨ item = 6 ∨ item = 7)⟩

theorem art35_firm_item5_excluded :
    art35FirmProhibited.expected 5 = false ∧
      art35FirmProhibited.expected 1 = true ∧
      art35FirmProhibited.expected 6 = true := by
  unfold art35FirmProhibited
  decide

/-- 第 35 条对会计师事务所的禁止范围恰为第 24 条第（一）至（四）、（六）、（七）项。 -/
theorem art35_firm_prohibited_iff (item : Nat) :
    art35FirmProhibited.expected item = true ↔
      item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4 ∨ item = 6 ∨ item = 7 := by
  unfold art35FirmProhibited
  by_cases h : item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4 ∨ item = 6 ∨ item = 7 <;>
    simp [h]

/-! ## 第七章 · 违法行为的处罚覆盖范围 -/

@[legal_model] def art47FirmPenaltyScope : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 47 "1"
       "会计师事务所违反本法第二十二条、第二十三条规定的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，违法所得五十万元以上的，可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足五十万元的，可以并处五百万元以下的罚款；情节严重的，暂停其部分或者全部经营业务一个月至十二个月或者吊销其执业许可。对直接负责的主管人员和其他直接责任人员，责令限期改正，给予警告、通报批评，没收违法所得，可以并处二百万元以下的罚款。"
     methods := [.literal]
     conclusion := "第 47 条第 1 款对会计师事务所的处罚以违反第 22 条或第 23 条为前提。"
     scopeNote := "仅核触发条款范围，不判断处罚种类与幅度；罚款边界另见本专题后文。" },
   fun n => decide (n = 22 ∨ n = 23)⟩

@[legal_model] def art47CpaPenaltyScope : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 47 "2"
       "注册会计师违反本法第二十二条、第二十三条规定的，依照本条第一款关于直接负责的主管人员和其他直接责任人员的规定处理，情节严重的，暂停其执行业务一个月至十二个月或者吊销其注册会计师证书。"
     methods := [.literal]
     conclusion := "第 47 条第 2 款对注册会计师的处罚以违反第 22 条或第 23 条为前提。"
     scopeNote := "仅核触发条款范围，不判断责任人员罚款幅度、暂停期间或吊销后果。" },
   fun n => decide (n = 22 ∨ n = 23)⟩

@[legal_model] def art48FirmPenaltyScope : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 48 "1"
       "会计师事务所违反本法第三十五条规定的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，违法所得十万元以上的，可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足十万元的，可以并处一百万元以下的罚款；情节严重的，暂停其部分或者全部经营业务一个月至十二个月或者吊销其执业许可。对直接负责的主管人员和其他直接责任人员，责令限期改正，给予警告、通报批评，没收违法所得，可以并处五十万元以下的罚款。"
     methods := [.literal]
     conclusion := "第 48 条第 1 款对会计师事务所的处罚以违反第 35 条为前提。"
     scopeNote := "第 35 条又指向第 24 条的部分项，具体项范围见第 35 条模型。" },
   fun n => decide (n = 35)⟩

@[legal_model] def art48CpaPenaltyScope : LegalModel (Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 48 "2"
       "注册会计师违反本法第二十四条规定的，依照本条第一款关于直接负责的主管人员和其他直接责任人员的规定处理，情节严重的，暂停其执行业务一个月至十二个月或者吊销其注册会计师证书。"
     methods := [.literal]
     conclusion := "第 48 条第 2 款对注册会计师的处罚以违反第 24 条为前提。"
     scopeNote := "仅核触发条款范围。" },
   fun n => decide (n = 24)⟩

/-- 第 47、48 条对会计师事务所的处罚触发条款不包括第 20 条回避与第 21 条保密；
对注册会计师的处罚触发条款亦不包括第 20、21 条。第 34 条却把第 20 至 23 条适用于事务所。
该缺口只说明本法第七章未直接配置对应行政处罚，其他法律或行业惩戒是否兜底另核。 -/
theorem art47_48_scope_gap :
    art47FirmPenaltyScope.expected 20 = false ∧
    art47FirmPenaltyScope.expected 21 = false ∧
    art47CpaPenaltyScope.expected 20 = false ∧
    art47CpaPenaltyScope.expected 21 = false ∧
    art48FirmPenaltyScope.expected 20 = false ∧
    art48FirmPenaltyScope.expected 21 = false ∧
    art48CpaPenaltyScope.expected 20 = false ∧
    art48CpaPenaltyScope.expected 21 = false ∧
    art34FirmRules.expected 20 = true ∧
    art34FirmRules.expected 21 = true := by
  simp [art47FirmPenaltyScope, art47CpaPenaltyScope, art48FirmPenaltyScope,
    art48CpaPenaltyScope, art34FirmRules]

/-- 事务所违反第 35 条而受第 48 条处罚时，第 35 条列举的第 24 条第（五）项仍被排除；
该项对注册会计师个人则由第 48 条第 2 款覆盖。 -/
theorem art35_penalty_scope_link :
    art35FirmProhibited.expected 5 = false ∧
    art48FirmPenaltyScope.expected 35 = true ∧
    art48CpaPenaltyScope.expected 24 = true := by
  simp [art35FirmProhibited, art48FirmPenaltyScope, art48CpaPenaltyScope]

/-- 第 47 条对会计师事务所覆盖第 22、23 条；第 48 条对会计师事务所覆盖第 35 条、
对注册会计师覆盖第 24 条。 -/
theorem art47_48_penalty_scope_covered :
    art47FirmPenaltyScope.expected 22 = true ∧
      art47FirmPenaltyScope.expected 23 = true ∧
      art47CpaPenaltyScope.expected 22 = true ∧
      art47CpaPenaltyScope.expected 23 = true ∧
      art48FirmPenaltyScope.expected 35 = true ∧
      art48CpaPenaltyScope.expected 24 = true := by
  simp [art47FirmPenaltyScope, art47CpaPenaltyScope, art48FirmPenaltyScope,
    art48CpaPenaltyScope]

/-! ## 第 43、45 条 · 监督检查配合与审计档案出境 -/

@[legal_model] def art43Breach :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 43 "1"
       "国务院财政部门或者省、自治区、直辖市人民政府财政部门对会计师事务所、注册会计师依法实施监督检查时，会计师事务所、注册会计师应当如实提供有关审计资料和文件，不得拒绝、阻碍或者隐瞒。"
     methods := [.literal]
     conclusion := "拒绝、阻碍或者隐瞒三者任一成立，即违反如实提供义务。"
     scopeNote := "只核义务违反，不判断罚款幅度；前提是依法实施监督检查，该前提须外部核实。"
     externalFacts := ["是否存在依法实施的监督检查，以及是否拒绝、阻碍或者隐瞒。"] },
   fun refused obstructed concealed => refused.or (obstructed.or concealed)⟩

theorem art43_breach_iff (r o c : FactStatus) :
    art43Breach.expected r o c = .established ↔
      r = .established ∨ o = .established ∨ c = .established := by
  simp only [art43Breach, either_iff]

@[legal_model] structure ArchiveFacts where
  auditArchive : FactStatus
  stateException : FactStatus
  carriedOrTransmitted : FactStatus
  authorized : FactStatus
  deriving DecidableEq, Repr

@[legal_model] def art45ExportViolation :
    LegalModel (ArchiveFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 45 "1"
       "注册会计师执行审计业务形成的审计工作底稿和审计档案，应当存放在中国境内。除国家另有规定外，任何单位或者个人不得擅自携带、传递审计工作底稿或者审计档案出境。"
     methods := [.literal]
     conclusion := "审计工作底稿、审计档案原则上存放境内；除国家另有规定外，未经授权携带、传递出境即违反本句。"
     scopeNote := "仅核出境禁止；是否属于审计工作底稿或审计档案、是否获授权及国家例外另核。"
     supporting := [
       ⟨.inEdition ⟨"cn_05_017", "2027-01-01"⟩ 53 "1"
         "任何单位或者个人违反本法第四十五条规定，擅自携带、传递审计工作底稿或者审计档案出境的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，对单位可以并处二百万元以下的罚款，对直接负责的主管人员和其他直接责任人员可以并处五十万元以下的罚款，属于会计师事务所且情节严重的，暂停其部分或者全部经营业务一个月至十二个月或者吊销其执业许可；对个人可以并处五十万元以下的罚款，属于注册会计师且情节严重的，暂停其执行业务一个月至十二个月或者吊销其注册会计师证书。",
         .relatedProvision, "第 53 条为违反第 45 条配置责任，具体罚款边界另核。"⟩]
     externalFacts := ["对象是否属于审计工作底稿或审计档案、是否存在国家另有规定、是否携带或传递出境、是否获得授权。"] },
   fun f =>
     FactStatus.all [f.auditArchive, f.stateException.not, f.carriedOrTransmitted,
       f.authorized.not]⟩

theorem art45_export_violation_iff (f : ArchiveFacts) :
    art45ExportViolation.expected f = .established ↔
      f.auditArchive = .established ∧ f.stateException = .negated ∧
      f.carriedOrTransmitted = .established ∧ f.authorized = .negated := by
  simp [art45ExportViolation, FactStatus.all_eq_established_iff, not_established_iff]

/-- 存在国家例外或者已经获得授权时，不落入第 45 条“擅自”出境。 -/
theorem art45_export_exempt :
    art45ExportViolation.expected ⟨.established, .established, .established, .negated⟩ = .negated ∧
    art45ExportViolation.expected ⟨.established, .negated, .established, .established⟩ = .negated := by
  unfold art45ExportViolation
  decide

/-! ## 第 47、48、50 条 · 违法所得分档罚款的边界 -/

/-- 第 47、48、50 条共用同一分档结构：违法所得达到门槛时按一倍至十倍处罚，
未达门槛时在固定上限内处罚；三条均使用“可以并处”，故不罚款（0 分）在文义上仍可行。 -/
@[legal_auxiliary "三条共用的分档罚款许可集合，不单独承载法源"]
def tieredFineAllowed (threshold cap : Nat) (gain fine : Nat) : Prop :=
  if gain < threshold then fine = 0 ∨ (0 < fine ∧ fine ≤ cap)
  else fine = 0 ∨ (gain ≤ fine ∧ fine ≤ 10 * gain)

/-- 实际作出罚款时的区间。 -/
@[legal_auxiliary "三条共用的正数罚款区间"]
def tieredFinePositive (threshold cap : Nat) (gain fine : Nat) : Prop :=
  if gain < threshold then 0 < fine ∧ fine ≤ cap
  else gain ≤ fine ∧ fine ≤ 10 * gain

/-- 许可分档的独立边界锚：未达门槛按固定上限，达到门槛按一到十倍；两类均允许零罚款。 -/
@[legal_auxiliary "分档许可集合的定义展开锚定理"]
theorem tiered_fine_allowed_iff (threshold cap gain fine : Nat) :
    tieredFineAllowed threshold cap gain fine ↔
      if gain < threshold then fine = 0 ∨ (0 < fine ∧ fine ≤ cap)
      else fine = 0 ∨ (gain ≤ fine ∧ fine ≤ 10 * gain) := by rfl

/-- 正数罚款分档的独立边界锚。 -/
@[legal_auxiliary "分档正数区间定义展开锚定理"]
theorem tiered_fine_positive_iff (threshold cap gain fine : Nat) :
    tieredFinePositive threshold cap gain fine ↔
      if gain < threshold then 0 < fine ∧ fine ≤ cap
      else gain ≤ fine ∧ fine ≤ 10 * gain := by rfl

/-- 同一分档结构下的罚款上限函数。 -/
@[legal_auxiliary "三条共用的罚款上限函数"]
def tieredFineMax (threshold cap : Nat) (gain : Nat) : Nat :=
  if gain < threshold then cap else 10 * gain

/-- 在“违法所得达到门槛即按一至十倍、未达门槛即固定上限”的结构下，
罚款上限随违法所得单调不降；门槛处固定上限恰等于门槛的十倍时不存在上限倒挂。 -/
@[legal_auxiliary "纯算术分档性质，适用阈值与上限来自经法源绑定的模型"]
theorem tiered_cap_monotone (threshold cap : Nat) (hcap : cap = 10 * threshold) :
    ∀ g1 g2, g1 ≤ g2 →
      tieredFineMax threshold cap g1 ≤ tieredFineMax threshold cap g2 := by
  intro g1 g2 h
  unfold tieredFineMax
  by_cases h1 : g1 < threshold
  · by_cases h2 : g2 < threshold
    · simp [h1, h2]
    · have hge : threshold ≤ g2 := by omega
      simp [h1, h2, hcap]
      exact Nat.mul_le_mul_left 10 hge
  · have hge1 : threshold ≤ g1 := by omega
    have h2 : ¬ g2 < threshold := by omega
    simp [h1, h2]
    exact Nat.mul_le_mul_left 10 h

/-- 违法所得比门槛少一分时，存在低于门槛的正数罚款。
违法所得恰达门槛时，若并处罚款，罚款金额至少为门槛金额。 -/
@[legal_auxiliary "纯算术分档性质，适用阈值与上限来自经法源绑定的模型"]
theorem tiered_positive_cliff (threshold cap : Nat)
    (hgt : 1 < threshold) (hcap : 0 < cap) :
    (∃ fine, tieredFinePositive threshold cap (threshold - 1) fine ∧ fine < threshold) ∧
    (∀ fine, tieredFinePositive threshold cap threshold fine → threshold ≤ fine) := by
  constructor
  · refine ⟨1, ?_, hgt⟩
    unfold tieredFinePositive
    have hlt : threshold - 1 < threshold := by omega
    simp [hlt]
    exact hcap
  · intro fine h
    unfold tieredFinePositive at h
    simp at h
    exact h.1

/-- “可以并处”下，不作出罚款（0 分）在文义上始终被允许；本定理不评价裁量是否应当罚款。 -/
@[legal_auxiliary "纯算术分档性质，适用阈值与上限来自经法源绑定的模型"]
theorem tiered_fine_optional_zero (threshold cap gain : Nat) :
    tieredFineAllowed threshold cap gain 0 := by
  unfold tieredFineAllowed
  by_cases h : gain < threshold <;> simp [h]

@[legal_model] def art47FirmFine : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 47 "1"
       "会计师事务所违反本法第二十二条、第二十三条规定的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，违法所得五十万元以上的，可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足五十万元的，可以并处五百万元以下的罚款；情节严重的，暂停其部分或者全部经营业务一个月至十二个月或者吊销其执业许可。"
     methods := [.literal]
     conclusion := "违法所得五十万元以上按一倍至十倍；没有违法所得或者不足五十万元按五百万元以下；均以“可以并处”表述。"
     scopeNote := "仅核第 47 条第 1 款对会计师事务所的罚款区间，不判断违法所得认定、裁量、情节严重程度及其他处罚种类。"
     assumptions := ["金额以整数分计；把“可以并处”的未罚款情形表示为 0 分。"],
     externalFacts := ["违法所得数额、拟处罚款数额及是否实际作出罚款。"] },
   fun gain fine => tieredFineAllowed 50000000 500000000 gain fine⟩

@[legal_model] def art48FirmFine : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 48 "1"
       "会计师事务所违反本法第三十五条规定的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，没收违法所得，违法所得十万元以上的，可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足十万元的，可以并处一百万元以下的罚款；情节严重的，暂停其部分或者全部经营业务一个月至十二个月或者吊销其执业许可。"
     methods := [.literal]
     conclusion := "违法所得十万元以上按一倍至十倍；没有违法所得或者不足十万元按一百万元以下；均以“可以并处”表述。"
     scopeNote := "仅核第 48 条第 1 款对会计师事务所的罚款区间；第 2 款对注册会计师适用第 1 款关于责任人员的规定。"
     assumptions := ["金额以整数分计；把“可以并处”的未罚款情形表示为 0 分。"],
     externalFacts := ["违法所得数额、拟处罚款数额及是否实际作出罚款。"] },
   fun gain fine => tieredFineAllowed 10000000 100000000 gain fine⟩

@[legal_model] def art50Fine : LegalModel (Nat → Nat → Prop) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 50 "1"
       "对未经批准承办本法第十六条规定的注册会计师业务的单位或者个人，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令其停止违法活动，没收违法所得，违法所得五十万元以上的，可以并处违法所得一倍以上十倍以下的罚款，没有违法所得或者违法所得不足五十万元的，可以并处五百万元以下的罚款。"
     methods := [.literal]
     conclusion := "未经批准承办第 16 条业务的，违法所得五十万元以上按一倍至十倍，不足或无违法所得按五百万元以下。"
     scopeNote := "仅核第 50 条第 1 款罚款区间；第 2 款对暂停期间继续承办者适用第 1 款并另给予警告、通报批评。"
     assumptions := ["金额以整数分计；把“可以并处”的未罚款情形表示为 0 分。"],
     externalFacts := ["是否未经批准承办第 16 条业务、违法所得数额及拟处罚款数额。"] },
   fun gain fine => tieredFineAllowed 50000000 500000000 gain fine⟩

/-- 第 47 条第 1 款的罚款上限函数，仅由第 47 条分档结构导出。 -/
@[legal_model] def art47FirmFineMax : LegalModel (Nat → Nat) :=
  ⟨{ source := art47FirmFine.reading.source
     methods := [.literal]
     conclusion := "违法所得五十万元以下时上限为五百万元；五十万元以上时上限为违法所得十倍。"
     scopeNote := "仅从第 47 条第 1 款公布的罚款区间导出上限；不判断违法所得认定与裁量。"
     externalFacts := ["违法所得数额。"] },
   fun gain => tieredFineMax 50000000 500000000 gain⟩

/-- 第 48 条第 1 款的罚款上限函数。 -/
@[legal_model] def art48FirmFineMax : LegalModel (Nat → Nat) :=
  ⟨{ source := art48FirmFine.reading.source
     methods := [.literal]
     conclusion := "违法所得十万元以下时上限为一百万元；十万元以上时上限为违法所得十倍。"
     scopeNote := "仅从第 48 条第 1 款公布的罚款区间导出上限；不判断违法所得认定与裁量。"
     externalFacts := ["违法所得数额。"] },
   fun gain => tieredFineMax 10000000 100000000 gain⟩

/-- 第 50 条第 1 款的罚款上限函数。 -/
@[legal_model] def art50FirmFineMax : LegalModel (Nat → Nat) :=
  ⟨{ source := art50Fine.reading.source
     methods := [.literal]
     conclusion := "违法所得五十万元以下时上限为五百万元；五十万元以上时上限为违法所得十倍。"
     scopeNote := "仅从第 50 条第 1 款公布的罚款区间导出上限；不判断未经批准认定与裁量。"
     externalFacts := ["违法所得数额。"] },
   fun gain => tieredFineMax 50000000 500000000 gain⟩

theorem art47_cap_monotone :
    ∀ g1 g2, g1 ≤ g2 →
      art47FirmFineMax.expected g1 ≤ art47FirmFineMax.expected g2 := by
  unfold art47FirmFineMax
  simpa using tiered_cap_monotone 50000000 500000000 (by decide)

theorem art48_cap_monotone :
    ∀ g1 g2, g1 ≤ g2 →
      art48FirmFineMax.expected g1 ≤ art48FirmFineMax.expected g2 := by
  unfold art48FirmFineMax
  simpa using tiered_cap_monotone 10000000 100000000 (by decide)

theorem art50_cap_monotone :
    ∀ g1 g2, g1 ≤ g2 →
      art50FirmFineMax.expected g1 ≤ art50FirmFineMax.expected g2 := by
  unfold art50FirmFineMax
  simpa using tiered_cap_monotone 50000000 500000000 (by decide)

theorem art47_positive_cliff :
    (∃ fine, art47FirmFine.expected 49999999 fine ∧ 0 < fine ∧ fine < 50000000) ∧
    (∀ fine, art47FirmFine.expected 50000000 fine → fine = 0 ∨ 50000000 ≤ fine) := by
  constructor
  · refine ⟨1, ?_, by decide, by decide⟩
    unfold art47FirmFine tieredFineAllowed
    decide
  · intro fine h
    unfold art47FirmFine tieredFineAllowed at h
    have hnot : ¬ 50000000 < 50000000 := by decide
    simp [hnot] at h
    omega

theorem art48_positive_cliff :
    (∃ fine, art48FirmFine.expected 9999999 fine ∧ 0 < fine ∧ fine < 10000000) ∧
    (∀ fine, art48FirmFine.expected 10000000 fine → fine = 0 ∨ 10000000 ≤ fine) := by
  constructor
  · refine ⟨1, ?_, by decide, by decide⟩
    unfold art48FirmFine tieredFineAllowed
    decide
  · intro fine h
    unfold art48FirmFine tieredFineAllowed at h
    have hnot : ¬ 10000000 < 10000000 := by decide
    simp [hnot] at h
    omega

/-- 第 47 条：违法所得恰达五十万元门槛时，若并处罚款，最低罚款为五十万元。
违法所得比门槛少一分时，模型允许并处罚款一分。 -/
theorem art47_boundary_examples :
    art47FirmFine.expected 50000000 50000000 ∧
    art47FirmFine.expected 49999999 1 ∧
    ¬ art47FirmFine.expected 50000000 49999999 := by
  unfold art47FirmFine tieredFineAllowed
  decide

/-- 第 48 条：十万元门槛的同一边界。 -/
theorem art48_boundary_examples :
    art48FirmFine.expected 10000000 10000000 ∧
    art48FirmFine.expected 9999999 1 ∧
    ¬ art48FirmFine.expected 10000000 9999999 := by
  unfold art48FirmFine tieredFineAllowed
  decide

/-- 第 50 条与第 47 条同为五十万元门槛的同一边界。 -/
theorem art50_boundary_examples :
    art50Fine.expected 50000000 50000000 ∧
    art50Fine.expected 49999999 1 ∧
    ¬ art50Fine.expected 50000000 49999999 := by
  unfold art50Fine tieredFineAllowed
  decide

/-- 三条未达门槛时的固定上限边界：恰好等于上限合法，超过一分不合法。 -/
theorem art47_48_50_cap_boundaries :
    art47FirmFine.expected 49999999 500000000 ∧
      ¬ art47FirmFine.expected 49999999 500000001 ∧
      art48FirmFine.expected 9999999 100000000 ∧
      ¬ art48FirmFine.expected 9999999 100000001 ∧
      art50Fine.expected 49999999 500000000 ∧
      ¬ art50Fine.expected 49999999 500000001 := by
  unfold art47FirmFine art48FirmFine art50Fine tieredFineAllowed
  decide

/-! ## 第 52 条 · 监督检查不配合的罚款档次 -/

/-- 第 52 条：一般情形“可以并处”二十万元以下；情节严重“处”二十万元以上一百万元以下。
一般档不设最低额，严重档设有最低额。 -/
@[legal_model] def art52Fine :
    LegalModel (FactStatus → Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_05_017", "2027-01-01"⟩ 52 "1"
       "会计师事务所、注册会计师违反本法第四十三条规定的，由国务院财政部门或者省、自治区、直辖市人民政府财政部门责令限期改正，给予警告、通报批评，可以并处二十万元以下的罚款；情节严重的，处二十万元以上一百万元以下的罚款。"
     methods := [.literal]
     conclusion := "违反第 43 条：一般情形可并处二十万元以下；情节严重处二十万元以上一百万元以下。"
     scopeNote := "仅核罚款档次；是否属于情节严重、是否并处罚款及其他处罚由外部核定。"
     assumptions := ["金额以整数分计；未处置罚款以 0 分表示。"],
     externalFacts := ["是否违反第 43 条、是否情节严重、拟处罚款数额。"] },
   fun serious fine =>
     match serious with
     | .established =>
       if 20000000 ≤ fine ∧ fine ≤ 100000000 then .established else .negated
     | .negated => if fine ≤ 20000000 then .established else .negated
     | .undetermined => .undetermined⟩

theorem art52_serious_iff (fine : Nat) :
    art52Fine.expected .established fine = .established ↔
      20000000 ≤ fine ∧ fine ≤ 100000000 := by
  by_cases h : 20000000 ≤ fine ∧ fine ≤ 100000000 <;> simp [art52Fine, h]

theorem art52_non_serious_iff (fine : Nat) :
    art52Fine.expected .negated fine = .established ↔ fine ≤ 20000000 := by
  by_cases h : fine ≤ 20000000 <;> simp [art52Fine, h]

theorem art52_bands_meet :
    art52Fine.expected .negated 20000000 = .established ∧
    art52Fine.expected .established 20000000 = .established ∧
    art52Fine.expected .negated 20000001 = .negated ∧
    art52Fine.expected .established 19999999 = .negated := by
  simp [art52Fine]

/-! ## 否定条件、待核分支与辅助法源 -/

theorem art22_breach_negated_iff (f : Art22Facts) :
    art22Duty.expected f = .negated ↔
      (f.solicitedMisstatement = .negated ∧ f.withheldMaterials = .negated ∧
        f.unreasonableRequest = .negated) ∨
      f.refused = .established ∨ f.nonUnqualified = .established := by
  simp [art22Duty, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 第五项明确排除，未识别的项号保留待核。 -/
theorem art23_should_know_scope_exact (item : Nat) (s : FactStatus) :
    art23ShouldKnowScope.expected item s =
      if 1 ≤ item ∧ item ≤ 4 then s else if item = 5 then .negated else .undetermined := by
  have h : (item = 1 ∨ item = 2 ∨ item = 3 ∨ item = 4) ↔ 1 ≤ item ∧ item ≤ 4 := by omega
  simp only [art23ShouldKnowScope, h]

theorem art23_item5_violation_negated_iff (f : Art23Item5Facts) :
    art23Item5Violation.expected f = .negated ↔
      f.maintainedSkepticism = .established ∨
      (f.performedProcedures = .established ∧ f.obtainedSufficientEvidence = .established) ∨
      (f.appropriateOpinion = .established ∧ f.reportIssued = .negated) := by
  simp [art23Item5Violation, FactStatus.all, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 两种读法的适用域相同。两项基础事实均待核时，不能仅凭“应当知道”进入比较。 -/
theorem art23_readings_domain_iff (f : Art23ShouldKnowFacts) :
    let eligible := f.cpaShouldKnow ≠ .undetermined ∧
      ¬ (f.entityHasUnderlyingTreatment = .undetermined ∧ f.entityHasListedAct = .undetermined)
    (art23ShouldKnowReadings.expected.1.applies f ↔ eligible) ∧
    (art23ShouldKnowReadings.expected.2.applies f ↔ eligible) := by
  simp only [art23ShouldKnowReadings]
  grind

theorem art23_readings_holds_iff (f : Art23ShouldKnowFacts) :
    (art23ShouldKnowReadings.expected.1.holds f ↔
      f.entityHasListedAct = .established ∧ f.cpaShouldKnow = .established) ∧
    (art23ShouldKnowReadings.expected.2.holds f ↔
      f.entityHasUnderlyingTreatment = .established ∧ f.cpaShouldKnow = .established) := by
  exact ⟨Iff.rfl, Iff.rfl⟩

theorem art26_llc_negated_iff (f : LlcFacts) :
    art26Llc.expected f = .negated ↔
      f.registeredCapitalFen < 30000000 ∨ f.fullTimeCpas < 5 ∨
      f.otherConditions = .negated ∨ f.securitiesBusiness = .established ∨
      f.otherRestrictedBusiness = .established := by
  simp [art26Llc, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.ofBool_eq_negated_iff]

theorem art43_breach_negated_iff (r o c : FactStatus) :
    art43Breach.expected r o c = .negated ↔
      r = .negated ∧ o = .negated ∧ c = .negated := by
  simp only [art43Breach, FactStatus.or_eq_negated_iff]

theorem art45_export_violation_negated_iff (f : ArchiveFacts) :
    art45ExportViolation.expected f = .negated ↔
      f.auditArchive = .negated ∨ f.stateException = .established ∨
      f.carriedOrTransmitted = .negated ∨ f.authorized = .established := by
  simp [art45ExportViolation, FactStatus.all, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 即使拟处罚款在两档交界处，情节是否严重尚未认定时，本模型仍将档次保留为待核。 -/
theorem art52_band_undetermined_iff (s : FactStatus) (fine : Nat) :
    art52Fine.expected s fine = .undetermined ↔ s = .undetermined := by
  cases s <;> simp only [art52Fine] <;> split <;> decide

-- 辅助引文逐组核对版别、条号和款号。同一条文在不同版别下可能使用不同条号。
example :
    [art22Duty.reading, art23ShouldKnowScope.reading, art26Llc.reading, art28Timeliness.reading,
      art28RereviewDeadlineCandidates.reading, art45ExportViolation.reading].map
        (fun r => r.supporting.map (fun s =>
          (s.source.provision.edition, s.source.provision.article, s.source.provision.paragraph))) =
      [[("2014-08-31", 20, "1")], [("2014-08-31", 21, "3")],
       [("2027-01-01", 26, "2"), ("2014-08-31", 24, "1")],
       [("2027-01-01", 28, "2"), ("2027-01-01", 28, "3"), ("2014-08-31", 26, "1")],
       [("2014-08-31", 26, "2")], [("2027-01-01", 53, "1")]] := by
  rfl

-- 逐模块核对主法源条号与款号，防止引用错位或旧版、新版条号混同。
example :
    [art22Duty.reading.source, art23ShouldKnowScope.reading.source,
      art23Item5Violation.reading.source, art23ShouldKnowReadings.reading.source,
      art26Llc.reading.source, art28Timeliness.reading.source,
      art28RereviewDeadlineCandidates.reading.source, art34FirmRules.reading.source,
      art35FirmProhibited.reading.source, art47FirmPenaltyScope.reading.source,
      art47CpaPenaltyScope.reading.source, art48FirmPenaltyScope.reading.source,
      art48CpaPenaltyScope.reading.source, art43Breach.reading.source,
      art45ExportViolation.reading.source, art47FirmFine.reading.source,
      art48FirmFine.reading.source, art50Fine.reading.source,
      art47FirmFineMax.reading.source, art48FirmFineMax.reading.source,
      art50FirmFineMax.reading.source, art52Fine.reading.source].map
        (fun s => (s.provision.article, s.provision.paragraph)) =
      [(22, "1"), (23, "3"), (23, "2"), (23, "3"), (26, "1"), (28, "1"), (28, "2"),
       (34, "1"), (35, "1"), (47, "1"), (47, "2"), (48, "1"), (48, "2"), (43, "1"),
       (45, "1"), (47, "1"), (48, "1"), (50, "1"), (47, "1"), (48, "1"), (50, "1"),
       (52, "1")] := rfl

end CnLaw.Semantics.Economic.CertifiedPublicAccountant.Amendment2026
