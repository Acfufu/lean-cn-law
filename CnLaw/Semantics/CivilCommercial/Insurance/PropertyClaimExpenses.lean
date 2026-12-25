import CnLaw.Semantics.CivilCommercial.Insurance.MitigationExpense
import CnLaw.Semantics.CivilCommercial.Insurance.PropertyInsuranceContracts

/-!
《中华人民共和国保险法》2015 年 4 月 24 日第三次修正并施行，第 16 条第 7 款、
第 55、57、64 条。https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html
同一普通财产保险合同、同一标的和一次事故，分为单位。无重复保险、免赔、
特别赔付约定或其他抗辩。跨用途分摊、重复凭证、部分合理金额先由外部核清。
第 64 条只判断费用负担，不将其叠加到第 57 条，也不据此推定实际收款人。
-/
namespace CnLaw.Semantics.PropertyClaimExpenses
open CnLaw CnLaw.Organization CnLaw.Semantics.MitigationExpense
open CnLaw.Semantics.CivilCommercial.InsuranceLawDisjoint.PropertyInsuranceContracts

/-- 规范的不同计费和履行要素。 -/
@[legal_model, legal_non_action] inductive Element where
  | efforts | mitigation | separate | ceiling | investigation
  deriving DecidableEq, Repr

@[legal_model] def duty : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 57 "1"
    "保险事故发生时，被保险人应当尽力采取必要的措施，防止或者减少损失。").literalModel
    "事故时被保险人负尽力采取必要措施的义务。" "履行情况须另核。" [.efforts]

@[legal_model] def dutyMap : LegalModel.EnumerationMapping duty :=
  duty.mapSingle "保险事故发生时，被保险人应当尽力采取必要的措施，防止或者减少损失"

@[norm_projection] def dutyProjection : LegalModel.EnumerationProjection duty :=
  dutyMap.statement .duty "被保险人"
    (decode := dutyMap.decodeExact "尽力采取必要的措施，防止或者减少损失"
      "保险事故发生时，被保险人应当尽力采取必要的措施，防止或者减少损失")
    (prerequisites := ["保险事故发生时"]) (proceduralTiming := some "保险事故发生时")

@[legal_model] def rescue : LegalModel (List Element) :=
  (LawSource.SourceText.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 57 "2"
    "保险事故发生后，被保险人为防止或者减少保险标的的损失所支付的必要的、合理的费用，由保险人承担；保险人所承担的费用数额在保险标的损失赔偿金额以外另行计算，最高不超过保险金额的数额。").literalModel
    "保险人承担合格施救费，赔款外另计，最高为保险金额。"
    "限同一事故的施救费，不据此限制查勘定损费。" [.mitigation, .separate, .ceiling]

@[legal_model] def rescueMap : LegalModel.EnumerationMapping rescue :=
  rescue.mapEntries [
    ("保险事故发生后，被保险人为防止或者减少保险标的的损失所支付的必要的、合理的费用，由保险人承担", [.mitigation]),
    ("保险人所承担的费用数额在保险标的损失赔偿金额以外另行计算", [.separate]),
    ("最高不超过保险金额的数额", [.ceiling])]

-- 动作只含费用承担，后两项取自同款原文。引文和数量仍须由独立核验层核对。
@[norm_projection] def rescueProjection : LegalModel.EnumerationProjection rescue :=
  rescueMap.statement .duty "保险人"
    (decode := fun text => do
      let a ← rescueMap.decodeExact "承担被保险人为防止或者减少保险标的的损失所支付的必要的、合理的费用"
        "保险事故发生后，被保险人为防止或者减少保险标的的损失所支付的必要的、合理的费用，由保险人承担" text
      let b ← rescueMap.decode "保险人所承担的费用数额在保险标的损失赔偿金额以外另行计算"
      let c ← rescueMap.decode "最高不超过保险金额的数额"
      return a ++ b ++ c)
    (prerequisites := ["保险事故发生后", "被保险人为防止或者减少保险标的的损失所支付的必要的、合理的费用"])
    (proceduralTiming := some "保险事故发生后")
    (quantityConstraint := some "最高不超过保险金额的数额")

@[legal_model] def survey : LegalModel (List Element) :=
  art64InvestigationExpenseBorneByInsurer.reading.source.literalModel
    "保险人承担必要合理的查勘定损费。" "支付人包括保险人或被保险人。" [.investigation]

@[legal_model] def surveyMap : LegalModel.EnumerationMapping survey :=
  survey.mapSingle "保险人、被保险人为查明和确定保险事故的性质、原因和保险标的的损失程度所支付的必要的、合理的费用，由保险人承担"

@[norm_projection] def surveyProjection : LegalModel.EnumerationProjection survey :=
  surveyMap.statement .duty "保险人"
    (decode := surveyMap.decodeExact "承担为查明和确定保险事故的性质、原因和保险标的的损失程度所支付的必要的、合理的费用"
      "保险人、被保险人为查明和确定保险事故的性质、原因和保险标的的损失程度所支付的必要的、合理的费用，由保险人承担")
    (prerequisites := ["保险人、被保险人支付了必要的、合理的费用"])

/-- event 为承保事故。effort 为被保险人是否尽力采取必要防损或减损措施。 -/
@[legal_model] def performance : LegalModel (FactStatus → FactStatus → FactStatus × FactStatus) :=
  duty.reading.source.literalModel "分别返回义务触发与触发后未尽力的状态。"
    "不从成效推定尽力，不从未尽力推出拒赔。"
    (fun event effort => (event, event.and effort.not))
    (supporting := [.related (.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 16 "7"
      "保险事故是指保险合同约定的保险责任范围内的事故。") "限定事故范围。"])

theorem performance_spec (a e : FactStatus) :
    (performance.expected a e).1 = a ∧
    ((performance.expected a e).2 = .established ↔ a = .established ∧ e = .negated) ∧
    ((performance.expected a e).2 = .negated ↔ a = .negated ∨ e = .established) := by
  cases a <;> cases e <;> decide

/-- 同一事故下已去重、金额已核的不可分项目。目的分别针对该标的和该事故。 -/
@[legal_model] structure Expense where
  fen : Nat
  afterEvent : FactStatus
  paidByInsured : FactStatus
  paidByInsurer : FactStatus
  preventOrReduceLoss : FactStatus
  determineNatureCauseAndLoss : FactStatus
  necessary : FactStatus
  reasonable : FactStatus

@[legal_model] def qualifies (a : FactStatus) (x : Expense) : FactStatus :=
  FactStatus.all [a, x.afterEvent, x.paidByInsured, x.preventOrReduceLoss,
    x.necessary, x.reasonable]

@[legal_model] def investigation : LegalModel (FactStatus → Expense → FactStatus) :=
  survey.reading.source.literalModel "按支付主体、查明目的和必要合理性判断费用负担。"
    "承保事故范围另核，施救目的不作为查勘目的。"
    (fun a x => a.and (art64InvestigationExpenseBorneByInsurer.expected
      ⟨x.paidByInsurer.or x.paidByInsured, x.determineNatureCauseAndLoss,
       x.necessary.and x.reasonable⟩))

theorem investigation_spec (a : FactStatus) (x : Expense) :
    (investigation.expected a x = .established ↔ a = .established ∧
      (x.paidByInsurer = .established ∨ x.paidByInsured = .established) ∧
      x.determineNatureCauseAndLoss = .established ∧ x.necessary = .established ∧
      x.reasonable = .established) ∧
    (investigation.expected a x = .negated ↔ a = .negated ∨
      (x.paidByInsurer = .negated ∧ x.paidByInsured = .negated) ∨
      x.determineNatureCauseAndLoss = .negated ∨ x.necessary = .negated ∨
      x.reasonable = .negated) := by
  simp [investigation, LawSource.SourceText.literalModel, LegalModel.literal,
    art64InvestigationExpenseBorneByInsurer,
    CnLaw.Semantics.CivilCommercial.InsuranceLawDisjoint.fsAnd3,
    FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem qualifies_spec (a : FactStatus) (x : Expense) :
    (qualifies a x = .established ↔ a = .established ∧ x.afterEvent = .established ∧
      x.paidByInsured = .established ∧ x.preventOrReduceLoss = .established ∧
      x.necessary = .established ∧ x.reasonable = .established) ∧
    (qualifies a x = .negated ↔ a = .negated ∨ x.afterEvent = .negated ∨
      x.paidByInsured = .negated ∨ x.preventOrReduceLoss = .negated ∨
      x.necessary = .negated ∨ x.reasonable = .negated) := by
  simp [qualifies, FactStatus.all_eq_established_iff, FactStatus.all_eq_negated_iff]
  simp only [eq_comm (a := FactStatus.negated)]

theorem survey_only (x : Expense) (hp : x.preventOrReduceLoss = .negated)
    (hi : investigation.expected .established x = .established) :
    qualifies .established x = .negated ∧ x.necessary = .established ∧
      x.reasonable = .established := by
  exact ⟨(qualifies_spec _ _).2.mpr (by simp [hp]), ((investigation_spec _ _).1.mp hi).2.2.2⟩

/-- 已核合格额。以下汇总只在承保事故已确定时使用。 -/
@[legal_model] def confirmed (xs : List Expense) : Nat :=
  (xs.map fun x => if qualifies .established x = .established then x.fen else 0).sum

/-- 资格仍待核的金额，不含已排除项。 -/
@[legal_model] def unresolved (xs : List Expense) : Nat :=
  (xs.map fun x => if qualifies .established x = .undetermined then x.fen else 0).sum

/-- 仅向既有赔款函数传入足以确定封顶后数额的已核金额。 -/
@[legal_model] def forCalculation (s : Nat) (xs : List Expense) : Option Nat :=
  if s ≤ confirmed xs ∨ unresolved xs = 0 then some (confirmed xs) else none

theorem pending_iff (s : Nat) (xs : List Expense) :
    forCalculation s xs = none ↔
      min s (confirmed xs) < min s (confirmed xs + unresolved xs) := by
  unfold forCalculation
  split <;> simp <;> omega

/-- 空清单既没有合格施救费，也没有待核金额。与逐笔递推共同确定两项汇总。 -/
theorem empty_accounting : (confirmed [], unresolved []) = (0, 0) := by
  rfl

theorem item_accounting (x : Expense) (xs : List Expense) :
    (confirmed (x :: xs), unresolved (x :: xs)) =
      match qualifies .established x with
      | .established => (x.fen + confirmed xs, unresolved xs)
      | .negated => (confirmed xs, unresolved xs)
      | .undetermined => (confirmed xs, x.fen + unresolved xs) := by
  cases h : qualifies .established x <;> simp [confirmed, unresolved, h]

/-- 返回承保状态和第55、57条两项计算结果。loss 只接受已核承保损失或待核。
无实效抗辩另按旧模块审查，此处只计算无抗辩场景。 -/
@[legal_model] def settlement : LegalModel (FactStatus → Valuation → Nat → Option Nat →
    List Expense → FactStatus × Option Award) :=
  rescue.reading.source.literalModel
    "承保和损失核清后，逐笔审查施救费，合并后在赔款外适用一次保险金额上限。"
    "同一保单同一标的一次事故。未输出赔款不表示零赔付，超额退费另行处理。"
    (fun a basis s loss xs => (a, if a = .established then
      loss.bind fun l => assess basis s l (forCalculation s xs) false else none))
    (supporting := [
      .related (.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 55 "1"
        "投保人和保险人约定保险标的的保险价值并在合同中载明的，保险标的发生损失时，以约定的保险价值为赔偿计算标准。") "定值保险。",
      .related (.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 55 "2"
        "投保人和保险人未约定保险标的的保险价值的，保险标的发生损失时，以保险事故发生时保险标的的实际价值为赔偿计算标准。") "未约定保险价值。",
      .related (.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 55 "3"
        "保险金额不得超过保险价值。超过保险价值的，超过部分无效，保险人应当退还相应的保险费。") "排除超额部分待处理的情形。",
      .related (.inEdition ⟨"cn_03_010", "2015-04-24"⟩ 55 "4"
        "保险金额低于保险价值的，除合同另有约定外，保险人按照保险金额与保险价值的比例承担赔偿保险金的责任。") "无另约时的不足额赔偿。"])
    (externalFacts := ["承保范围、核定损失、各笔付款、目的、时点、必要性和合理性"])

theorem settlement_spec (a : FactStatus) (basis : Valuation) (s : Nat)
    (loss : Option Nat) (xs : List Expense) :
    settlement.expected a basis s loss xs =
      (a, match a, loss with
        | .established, some l => assess basis s l (forCalculation s xs) false
        | _, _ => none) := by
  cases a <;> cases loss <;> rfl

theorem award_spec (basis : Valuation) (s l : Nat) (xs : List Expense) (p : Award) :
    (settlement.expected .established basis s (some l) xs).2 = some p ↔
      ∃ v, value basis = some v ∧ 0 < s ∧ s ≤ v ∧ l ≤ v ∧
        calculate v s l (forCalculation s xs) false = p := by
  exact accepted_iff basis s l (forCalculation s xs) false p

theorem pending_award (basis : Valuation) (s l : Nat) (xs : List Expense) (p : Award)
    (h : (settlement.expected .established basis s (some l) xs).2 = some p)
    (lo : confirmed xs < s) (u : 0 < unresolved xs) :
    p.lossNumerator = l * s ∧ p.expenseFen = none ∧ p.totalNumerator = none := by
  obtain ⟨v, _, _, _, _, rfl⟩ := (award_spec ..).mp h
  rw [(pending_iff s xs).mpr (by omega)]
  exact ⟨rfl, rfl, rfl⟩

/-- 待核金额为零时也覆盖空清单、零损失和未触顶的情形。 -/
theorem resolved_award (basis : Valuation) (s l : Nat) (xs : List Expense) (p : Award)
    (h : (settlement.expected .established basis s (some l) xs).2 = some p)
    (hu : unresolved xs = 0) :
    p.expenseFen = some (min s (confirmed xs)) ∧
    p.totalNumerator = some (l * s + min s (confirmed xs) * p.denominator) := by
  obtain ⟨v, _, _, _, _, rfl⟩ := (award_spec ..).mp h
  rw [show forCalculation s xs = some (confirmed xs) by simp [forCalculation, hu]]
  exact ⟨rfl, rfl⟩

/-- 空清单的有效结算只含损失赔款，包括核定损失为零的情形。 -/
theorem empty_award (basis : Valuation) (s l : Nat) (p : Award)
    (h : (settlement.expected .established basis s (some l) []).2 = some p) :
    p.expenseFen = some 0 ∧ p.totalNumerator = some (l * s) := by
  obtain ⟨hc, hu⟩ := Prod.mk.inj empty_accounting
  simpa [hc] using resolved_award basis s l [] p h hu

theorem aggregate_cap_iff (basis : Valuation) (s l : Nat) (xs : List Expense) (p : Award)
    (h : (settlement.expected .established basis s (some l) xs).2 = some p) :
    p.expenseFen = some s ↔ s ≤ confirmed xs := by
  obtain ⟨v, _, _, _, _, rfl⟩ := (award_spec ..).mp h
  unfold forCalculation
  split
  · exact expenses_capped ..
  · simp [calculate] <;> omega

theorem separate_payment (basis : Valuation) (s l : Nat) (xs : List Expense) (p : Award)
    (h : (settlement.expected .established basis s (some l) xs).2 = some p)
    (hl : 0 < l) (hx : s ≤ confirmed xs) :
    ∃ n, p.totalNumerator = some n ∧ s * p.denominator < n ∧
      n ≤ (s + s) * p.denominator := by
  obtain ⟨v, _, hs, _, hv, rfl⟩ := (award_spec ..).mp h
  rw [show forCalculation s xs = some (confirmed xs) by simp [forCalculation, hx]]
  obtain ⟨n, hn, gt⟩ := above_one_limit v s l (confirmed xs) false hs hl hx
  obtain ⟨m, hm, le⟩ := (separate_limits v s l (confirmed xs) false hv).2
  exact ⟨n, hn, gt, (Option.some.inj (hm.symm.trans hn)) ▸ le⟩

end CnLaw.Semantics.PropertyClaimExpenses
