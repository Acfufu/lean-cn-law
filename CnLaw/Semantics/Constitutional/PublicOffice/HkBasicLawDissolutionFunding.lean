import CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLawChiefExecutiveAndExecutive
import CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLawLegislature

/-!
# 《中华人民共和国香港特别行政区基本法》第51条、第70条的同案时间审查

1990-04-04 通过并公布，1997-07-01 施行。版别依 corpus/national/cn_02_017/source.json。
https://www.basiclaw.gov.hk/sc/basiclaw/chapter4.html
https://www.basiclaw.gov.hk/sc/basiclaw/annex2.html （第九项，2021-03-31 起施行）

仅回溯行政长官依法解散立法会已核实的案件。第50、56条等解散前提另核。
解散当日须另核事件已在解散后。缺选出日表示缺证，不表示尚未选出。
第68条及当时适用的附件二程序由外部核实。两条共用实际选出事件。
本模块区分明示条件与旧模型的解释参数，不判定逾期效力、拨款有效性或权限延长。
-/

namespace CnLaw.Semantics.Constitutional.HongKongBasicLaw.DissolutionFunding

open CnLaw CnLaw.TimePeriod CnLaw.Organization CnLaw.LegalModel
open CnLaw.Semantics.Constitutional.HongKongBasicLaw
open ChiefExecutiveAndExecutive Legislature

/-- 同日证据仅指拟批准时点严格早于实际选出时点。拟批准日不同于申请日。 -/
@[legal_model] structure Timeline where
  dissolved : Ymd
  proposedApproval : Ymd
  elected : Option Ymd
  earlierOnSameDay : FactStatus

/-- 第一句仅记录申请的触发事实，不推定实际申请或立法会仍可受理。 -/
@[legal_model] def applicationTrigger : LegalModel (Art51Facts → FactStatus) :=
  LegalModel.literal
    (.inEdition ⟨"cn_02_017", "1990-04-04"⟩ (.ordinary 51) "1"
      "香港特别行政区立法会如拒绝批准政府提出的财政预算案，行政长官可向立法会申请临时拨款。")
    "行政长官向立法会申请临时拨款的拒批条件。"
    "限第一句，复用原模型的申请分量，不将申请列作第二句的步骤。"
    (fun f => (art51ProvisionalAppropriations.expected f).mayApplyToLegCoForProvisionalFunds)
    (externalFacts := ["立法会是否拒绝批准政府提出的财政预算案"])

@[legal_model] def beforeElection : LegalModel (Timeline → FactStatus) :=
  LegalModel.literal
    (.inEdition ⟨"cn_02_017", "1990-04-04"⟩ (.ordinary 51) "1"
      "如果由于立法会已被解散而不能批准拨款，行政长官可在选出新的立法会前的一段时期内，按上一财政年度的开支标准，批准临时短期拨款。")
    "行政长官拟批准临时短期拨款的时点是否严格早于新立法会选出。"
    "只检验期间终点。日期缺失、无效或早于解散则待核，同日须有先后证据。"
    (fun t => match t.elected with
      | none => .undetermined
      | some e =>
        if !t.dissolved.valid || !e.valid || !t.proposedApproval.valid ||
            e.lt t.dissolved || t.proposedApproval.lt t.dissolved then .undetermined
        else if t.proposedApproval.lt e then .established
        else if e.lt t.proposedApproval then .negated
        else t.earlierOnSameDay)
    (externalFacts := ["解散日、拟批准日、实际选出日及同日先后", "短期拨款审查另核解散致不能批准、期间其余要求及上一财年开支标准"])

@[legal_model] def shortTermConditions :
    LegalModel (Timeline → FactStatus → FactStatus → FactStatus) :=
  beforeElection.withExpected
    (fun t prevented atPreviousLevel =>
      FactStatus.all [prevented, beforeElection.expected t, atPreviousLevel])
    (conclusion := "第二句的解散致不能批准、选出前和上一财年开支标准三项合取。")
    (scopeNote := "限已核临时短期性质及适用期间其余要求。因果与符合标准分别外核。拒批是否还须合取留待解释。")

@[legal_model] def reelection : LegalModel (Timeline → FactStatus → FactStatus) :=
  LegalModel.literal
    (.inEdition ⟨"cn_02_017", "1990-04-04"⟩ (.ordinary 70) "1"
      "香港特别行政区立法会如经行政长官依本法规定解散，须于三个月内依本法第六十八条的规定，重行选举产生。")
    "依法解散后检验三个月期限及第68条程序。"
    "复用第70条模型，公历加月无对应日取月末，含截止日。无日期只使期限待核。"
    (fun t per68 => match t.elected with
      | none => FactStatus.undetermined.and per68
      | some e => art70ReelectionWithinThreeMonths.expected ⟨.established, t.dissolved, e, per68⟩)
    (supporting := [.related beforeElection.reading.source "以同一实际选出事件检验两个不同的时间条件。"])
    (assumptions := ["经行政长官依法解散已核实"])
    (externalFacts := ["解散日、实际选出日、依第68条重选的核实结果"])

theorem application_trigger_only (f : Art51Facts) :
    applicationTrigger.expected f = f.legCoRefusedBudget := rfl

/-- 精确分离旧模型额外合取的拒批条件及其可比金额上限假设。 -/
theorem legacy_approval_factors (t : Timeline) (refused prevented : FactStatus) (amount level : Nat) :
    (art51ProvisionalAppropriations.expected
      ⟨refused, prevented, beforeElection.expected t, amount, level⟩).ceMayDirectlyApproveShortTermFunds =
      refused.and (shortTermConditions.expected t prevented (FactStatus.ofBool (decide (amount ≤ level)))) := rfl

theorem confirmed_refusal_agreement (t : Timeline) (c : FactStatus) (m n : Nat) :
    (art51ProvisionalAppropriations.expected
      ⟨.established, c, beforeElection.expected t, m, n⟩).ceMayDirectlyApproveShortTermFunds =
      shortTermConditions.expected t c (FactStatus.ofBool (decide (m ≤ n))) := by
  rw [legacy_approval_factors]
  generalize shortTermConditions.expected t c (FactStatus.ofBool (decide (m ≤ n))) = v
  cases v <;> rfl

theorem funding_states (t : Timeline) (c s : FactStatus) :
    (shortTermConditions.expected t c s = .established ↔
      c = .established ∧ beforeElection.expected t = .established ∧ s = .established) ∧
    (shortTermConditions.expected t c s = .negated ↔
      c = .negated ∨ beforeElection.expected t = .negated ∨ s = .negated) ∧
    (shortTermConditions.expected t c s = .undetermined ↔
      c ≠ .negated ∧ beforeElection.expected t ≠ .negated ∧ s ≠ .negated ∧
      (c = .undetermined ∨ beforeElection.expected t = .undetermined ∨ s = .undetermined)) := by
  change (FactStatus.all [c, beforeElection.expected t, s] = _ ↔ _) ∧
    (FactStatus.all [c, beforeElection.expected t, s] = _ ↔ _) ∧
    (FactStatus.all [c, beforeElection.expected t, s] = _ ↔ _)
  generalize beforeElection.expected t = v
  cases c <;> cases v <;> cases s <;> decide

theorem election_states (t : Timeline) (p : FactStatus) :
    reelection.expected t p =
      (match t.elected with
       | none => FactStatus.undetermined
       | some e => withinCalendarMonths t.dissolved e 3).and p := by
  cases t with
  | mk d a e s =>
    cases e with
    | none => rfl
    | some e => exact fs_negated_or ((withinCalendarMonths d e 3).and p)

/-- 缺证时，已否定的因果、开支或程序仍可独立排除对应合取。 -/
theorem missing_election (d a : Ymd) (s c l p : FactStatus) :
    let t : Timeline := ⟨d, a, none, s⟩
    beforeElection.expected t = .undetermined ∧
    shortTermConditions.expected t c l =
      (if c = .negated ∨ l = .negated then .negated else .undetermined) ∧
    reelection.expected t p = (if p = .negated then .negated else .undetermined) := by
  cases c <;> cases l <;> cases p <;> exact ⟨rfl, rfl, rfl⟩

theorem invalid_chronology (d a e : Ymd) (s : FactStatus)
    (h : (!d.valid || !e.valid || !a.valid || e.lt d || a.lt d) = true) :
    beforeElection.expected ⟨d, a, some e, s⟩ = .undetermined := by
  simp only [beforeElection, LegalModel.literal, h, ite_true]

/-- 日期有效且均不早于解散时，异日不取同日补证。 -/
theorem dated_order (d a e : Ymd) (s : FactStatus)
    (hd : d.valid = true) (ha : a.valid = true) (he : e.valid = true)
    (had : a.lt d = false) (hed : e.lt d = false) :
    beforeElection.expected ⟨d, a, some e, s⟩ =
      (if a.lt e then .established else if e.lt a then .negated else s) := by
  simp [beforeElection, LegalModel.literal, hd, he, ha, had, hed]

theorem same_day_evidence (d a : Ymd) (s p : FactStatus)
    (hd : d.valid = true) (ha : a.valid = true) (ho : a.lt d = false) :
    shortTermConditions.expected ⟨d, a, some a, s⟩ .established .established = s ∧
    reelection.expected ⟨d, a, some a, s⟩ p = (withinCalendarMonths d a 3).and p := by
  have lt : a.lt a = false := by simp [Ymd.lt]
  have hb : beforeElection.expected ⟨d, a, some a, s⟩ = s := by
    simp [beforeElection, LegalModel.literal, hd, ha, ho, lt]
  refine ⟨?_, election_states _ _⟩
  change FactStatus.all [.established, beforeElection.expected ⟨d, a, some a, s⟩, .established] = s
  rw [hb]
  cases s <;> rfl

/-- 固定解散、拟批准两日及已核第68条程序。只改变实际选出日，不假定拨款因果。 -/
theorem no_deadline_substitute :
    ¬ ∃ f : Ymd → Ymd → FactStatus → FactStatus, ∀ t : Timeline,
      f t.dissolved t.proposedApproval (reelection.expected t .established) = beforeElection.expected t := by
  rintro ⟨f, h⟩
  have early := h ⟨⟨2024,11,30⟩, ⟨2025,2,27⟩, some ⟨2025,2,26⟩, .undetermined⟩
  have last := h ⟨⟨2024,11,30⟩, ⟨2025,2,27⟩, some ⟨2025,2,28⟩, .undetermined⟩
  change f ⟨2024,11,30⟩ ⟨2025,2,27⟩ .established = .negated at early
  change f ⟨2024,11,30⟩ ⟨2025,2,27⟩ .established = .established at last
  exact FactStatus.noConfusion (early.symm.trans last)

/-- 同为选出前，月末截止日和次日的重选结论相反。 -/
theorem no_order_substitute :
    ¬ ∃ f : Ymd → Ymd → FactStatus → FactStatus, ∀ t : Timeline,
      f t.dissolved t.proposedApproval (beforeElection.expected t) = reelection.expected t .established := by
  rintro ⟨f, h⟩
  have last := h ⟨⟨2024,11,30⟩, ⟨2025,2,27⟩, some ⟨2025,2,28⟩, .undetermined⟩
  have late := h ⟨⟨2024,11,30⟩, ⟨2025,2,27⟩, some ⟨2025,3,1⟩, .undetermined⟩
  change f ⟨2024,11,30⟩ ⟨2025,2,27⟩ .established = .established at last
  change f ⟨2024,11,30⟩ ⟨2025,2,27⟩ .established = .negated at late
  exact FactStatus.noConfusion (last.symm.trans late)

/-- 原文的条件、机关和规范效果片段。月份参数表示公历月数。 -/
@[legal_model, legal_non_action] inductive Clause where
  | budgetRefusal | ceMay | application | dissolutionPrevents | beforeNewCouncil
  | previousYearLevel | shortTermApproval | lawfulDissolution
  | withinMonths (months : Nat) | article68 | newElection
  deriving DecidableEq, Repr

@[legal_model] def requestText : LegalModel (List Clause) :=
  applicationTrigger.withExpected [.budgetRefusal, .ceMay, .application]

@[legal_model] def requestMapping : EnumerationMapping requestText :=
  requestText.mapAtoms [("香港特别行政区立法会如拒绝批准政府提出的财政预算案", .budgetRefusal),
    ("行政长官可", .ceMay), ("向立法会申请临时拨款", .application)]

@[norm_projection] def requestProjection : EnumerationProjection requestText :=
  requestMapping.statement .authority "香港特别行政区行政长官"
    (prerequisites := ["立法会拒绝批准政府提出的财政预算案"])
    (decode := fun text => do
      let trigger ← requestMapping.decode "香港特别行政区立法会如拒绝批准政府提出的财政预算案"
      let power ← requestMapping.decode "行政长官可"
      guard (text == "向立法会申请临时拨款")
      return trigger ++ power ++ (← requestMapping.decode text))
    (wrongActors := ["香港特别行政区立法会"])
    (variants := [(fun _ => "批准临时短期拨款", none)])

@[legal_model] def approvalText : LegalModel (List Clause) :=
  shortTermConditions.withExpected
    [.dissolutionPrevents, .ceMay, .beforeNewCouncil, .previousYearLevel, .shortTermApproval]

@[legal_model] def approvalMapping : EnumerationMapping approvalText :=
  approvalText.mapAtoms [("如果由于立法会已被解散而不能批准拨款", .dissolutionPrevents),
    ("行政长官可", .ceMay), ("在选出新的立法会前的一段时期内", .beforeNewCouncil),
    ("按上一财政年度的开支标准", .previousYearLevel), ("批准临时短期拨款", .shortTermApproval)]

@[norm_projection] def approvalProjection : EnumerationProjection approvalText :=
  approvalMapping.statement .authority "香港特别行政区行政长官"
    (prerequisites := ["立法会已被解散而不能批准拨款"])
    (proceduralTiming := some "在选出新的立法会前的一段时期内")
    (quantityConstraint := some "按上一财政年度的开支标准")
    (decode := fun text => do
      guard (text == "批准临时短期拨款")
      let cause ← approvalMapping.decode "如果由于立法会已被解散而不能批准拨款"
      let power ← approvalMapping.decode "行政长官可"
      let limits ← approvalMapping.decodeSplit "，"
        (text := "在选出新的立法会前的一段时期内，按上一财政年度的开支标准")
      return cause ++ power ++ limits ++ (← approvalMapping.decode text))
    (wrongActors := ["香港特别行政区立法会"])
    (variants := [(fun _ => "向立法会申请临时拨款", none)])

/-- 第70条的抽取主体只列特区。立法会在条件及重选事项中出现，不能据此改写义务主体。 -/
@[legal_model] def electionText : LegalModel (List Clause) :=
  reelection.withExpected [.lawfulDissolution, .withinMonths 3, .article68, .newElection]

@[legal_model] def electionMapping : EnumerationMapping electionText :=
  electionText.mapAtoms [("香港特别行政区立法会如经行政长官依本法规定解散", .lawfulDissolution),
    ("须于三个月内", .withinMonths 3), ("依本法第六十八条的规定", .article68),
    ("重行选举产生", .newElection)]

@[norm_projection] def electionProjection : EnumerationProjection electionText :=
  electionMapping.statement .procedure "香港特别行政区"
    (prerequisites := ["立法会如经行政长官依本法规定解散"])
    (proceduralTiming := some "三个月内")
    (decode := fun text => do
      guard (text == "须于三个月内依本法第六十八条的规定，重行选举产生立法会")
      let condition ← electionMapping.decode "香港特别行政区立法会如经行政长官依本法规定解散"
      let limit ← electionMapping.decode "须于三个月内"
      let rest ← electionMapping.decodeStrippedSplit "，" "须于三个月内" "立法会" (text := text)
      return condition ++ limit ++ rest)
    (wrongActors := ["香港特别行政区行政长官"])
    (variants := [(fun _ => "须于三个月内重行选举产生立法会", none)])

end CnLaw.Semantics.Constitutional.HongKongBasicLaw.DissolutionFunding
