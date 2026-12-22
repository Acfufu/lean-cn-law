import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Civil Code Article 671: loan provision and receipt

Civil Code adopted 2020-05-28, effective 2021-01-01.
Official sources:
https://www.court.gov.cn/zixun/xiangqing/233181.html
https://www.cac.gov.cn/2020-06/01/c_15925617772683192.htm

Private lending judicial interpretation, second revision,
adopted 2020-12-23, promulgated 2020-12-29,
effective 2021-01-01:
https://cicc.court.gov.cn/html/1/380/385/12844.html

Article 671 has two distinct remedial paths:
1. Nonconforming provision causing borrower loss: compensation.
2. Nonconforming receipt by the borrower: agreed interest basis.

Dates are chronological day ordinals, not timestamps.
Monetary amounts are exact integer fen.
Rates use a common exact integer scale without rounding.

The model covers an assessed contractual performance obligation.
Formation, effectiveness, responsibility and compensable loss
are externally established facts, not inferred from signatures,
mismatches or a transfer instruction alone.

An absent performance event is established nonperformance,
not missing evidence. Invalid amounts are not treated as breaches.

For natural-person loans, legally recognized actual provision
is required by Article 679. Formation evidence is separate from
the provision/receipt events of the obligation under examination.

An excessive agreed rate does not erase the Article 671(2)
basis or imply that all interest is unrecoverable.
-/

namespace CnLaw.Semantics.LoanProvision

@[legal_model]
structure Schedule where
  day : Nat
  fen : Int
  deriving DecidableEq, Repr

@[legal_auxiliary "第679条自然人借款与一般借款成立路径的参数载体，非第671条明列类别"]
inductive Formation where
  | naturalPersons
      (agreement : Bool)
      (deliveryDay : Option Nat)
  | other
      (established : Bool)
  deriving DecidableEq, Repr

@[legal_model]
def formed : Formation → Bool
  | .naturalPersons agreement delivery =>
      agreement && delivery.isSome
  | .other established => established

@[legal_model]
def isNatural : Formation → Bool
  | .naturalPersons _ _ => true
  | .other _ => false

@[legal_model]
def validSchedule (s : Schedule) : Bool :=
  decide (0 < s.fen)

/-- The event concerns the particular contractual obligation,
not necessarily the first delivery establishing the contract. -/
@[legal_model]
def mismatch (agreed : Schedule)
    (actual : Option Schedule) : Bool :=
  match actual with
  | none => true
  | some s =>
      validSchedule s && decide (s ≠ agreed)

@[legal_model]
structure Case where
  formation : Formation
  effective : Bool
  agreed : Schedule
  provided : Option Schedule
  received : Option Schedule
  lenderResponsible : Bool
  borrowerResponsible : Bool
  causalLoss : Bool
  lossFen : Int
  deriving DecidableEq, Repr

@[legal_model]
def eligible (c : Case) : Bool :=
  formed c.formation &&
  c.effective &&
  validSchedule c.agreed

/-- Article 671(1). The loss amount is externally assessed
under applicable compensation and mitigation rules. -/
@[legal_model]
def lenderTrigger (c : Case) : Bool :=
  eligible c &&
  mismatch c.agreed c.provided &&
  c.lenderResponsible &&
  c.causalLoss &&
  decide (0 < c.lossFen)

/-- Article 671(2). No borrower-loss premise is required.
Responsibility is not inferred solely from nonreceipt. -/
@[legal_model]
def receiptTrigger (c : Case) : Bool :=
  eligible c &&
  mismatch c.agreed c.received &&
  c.borrowerResponsible

@[legal_model]
def compensation (c : Case) : Option Int :=
  if lenderTrigger c then
    some c.lossFen
  else
    none

/-- The agreed date and amount, not the actual receipt date
and amount. This is not a monetary interest award. -/
@[legal_model]
def receiptBasis (c : Case) : Option Schedule :=
  if receiptTrigger c then
    some c.agreed
  else
    none

@[legal_auxiliary "第680条利息约定状态输入载体，非第671条明列类别"]
inductive InterestTerms where
  | unagreed
  | unclear
  | unknown
  | agreed (annualRate : Int)
  deriving DecidableEq, Repr

@[legal_auxiliary "民间借贷利率司法保护上限适用域输入载体，非第671条明列类别"]
inductive RateScope where
  /-- Applicable current private-lending regime, with the
  one-year LPR at contract formation externally verified. -/
  | privateCurrent (formationLpr : Int)
  /-- Other applicable regime, independently assessed. -/
  | other (permitted : Bool)
  | unresolved
  deriving DecidableEq, Repr

@[legal_auxiliary "利率合规初筛输出状态载体，非第671条明列类别"]
inductive RateStatus where
  | noInterest
  | review
  | invalid
  | full
  | excess
  deriving DecidableEq, Repr

/-- Article 680 and private-lending interpretation
Articles 1, 24 and 25.

`unclear` is assessed after applicable supplementation.
`excess` rejects unrestricted enforcement of the agreed
rate, not necessarily every recoverable part of interest. -/
@[legal_model]
def rateStatus (f : Formation)
    (terms : InterestTerms)
    (scope : RateScope) : RateStatus :=
  match terms with
  | .unagreed => .noInterest
  | .unknown => .review
  | .unclear =>
      if isNatural f then .noInterest else .review
  | .agreed r =>
      if r < 0 then .invalid
      else if r = 0 then .noInterest
      else
        match scope with
        | .privateCurrent lpr =>
            if lpr ≤ 0 then .invalid
            else if r ≤ 4 * lpr then .full
            else .excess
        | .other permitted =>
            if permitted then .full else .review
        | .unresolved => .review

/-- Only the full agreed-rate path is selected here.
The underlying receipt basis remains available separately. -/
@[legal_model]
def fullInterestBasis (c : Case)
    (terms : InterestTerms)
    (scope : RateScope) : Option Schedule :=
  if rateStatus c.formation terms scope = .full then
    receiptBasis c
  else
    none

-- =========================================================
-- Universal rule verification
-- =========================================================

theorem lender_trigger_iff (c : Case) :
    lenderTrigger c = true ↔
      eligible c = true ∧
      mismatch c.agreed c.provided = true ∧
      c.lenderResponsible = true ∧
      c.causalLoss = true ∧
      0 < c.lossFen := by
  simp [lenderTrigger, Bool.and_eq_true, and_assoc]

theorem receipt_trigger_iff (c : Case) :
    receiptTrigger c = true ↔
      eligible c = true ∧
      mismatch c.agreed c.received = true ∧
      c.borrowerResponsible = true := by
  simp [receiptTrigger, Bool.and_eq_true, and_assoc]

/-- Representative theorem for both paragraphs of Art. 671. -/
theorem art671_paths (c : Case) (n : Int) (s : Schedule) :
    (compensation c = some n ↔
      lenderTrigger c = true ∧ n = c.lossFen) ∧
    (receiptBasis c = some s ↔
      receiptTrigger c = true ∧ s = c.agreed) := by
  constructor
  · cases h : lenderTrigger c <;>
      simp [compensation, h, eq_comm]
  · cases h : receiptTrigger c <;>
      simp [receiptBasis, h, eq_comm]

theorem conforming_event_no_mismatch (s : Schedule) :
    mismatch s (some s) = false := by
  simp [mismatch]

theorem absent_event_mismatch (s : Schedule) :
    mismatch s none = true := by
  rfl

theorem invalid_event_no_mismatch
    (agreed actual : Schedule)
    (h : actual.fen ≤ 0) :
    mismatch agreed (some actual) = false := by
  have hn : ¬ 0 < actual.fen := by omega
  simp [mismatch, validSchedule, hn]

theorem no_causal_loss_no_compensation (c : Case)
    (h : c.causalLoss = false) :
    compensation c = none := by
  simp [compensation, lenderTrigger, h]

theorem nonpositive_loss_no_compensation (c : Case)
    (h : c.lossFen ≤ 0) :
    compensation c = none := by
  have hn : ¬ 0 < c.lossFen := by omega
  simp [compensation, lenderTrigger, hn]

theorem conforming_provision_no_compensation (c : Case)
    (h : c.provided = some c.agreed) :
    compensation c = none := by
  simp [compensation, lenderTrigger, h,
    conforming_event_no_mismatch]

theorem conforming_receipt_no_special_interest (c : Case)
    (h : c.received = some c.agreed) :
    receiptBasis c = none := by
  simp [receiptBasis, receiptTrigger, h,
    conforming_event_no_mismatch]

theorem borrower_not_responsible_no_special_interest
    (c : Case) (h : c.borrowerResponsible = false) :
    receiptBasis c = none := by
  simp [receiptBasis, receiptTrigger, h]

theorem receipt_independent_of_lender_loss
    (c : Case) (p : Option Schedule)
    (responsible causal : Bool) (loss : Int) :
    receiptBasis
      { c with
        provided := p
        lenderResponsible := responsible
        causalLoss := causal
        lossFen := loss } =
      receiptBasis c := by
  rfl

theorem compensation_independent_of_receipt
    (c : Case) (r : Option Schedule) (responsible : Bool) :
    compensation
      { c with
        received := r
        borrowerResponsible := responsible } =
      compensation c := by
  rfl

theorem natural_without_delivery_unformed (agreement : Bool) :
    formed (.naturalPersons agreement none) = false := by
  simp [formed]

theorem natural_with_delivery_formed (day : Nat) :
    formed (.naturalPersons true (some day)) = true := by
  rfl

theorem unformed_contract_blocks_paths (c : Case)
    (h : formed c.formation = false) :
    compensation c = none ∧ receiptBasis c = none := by
  simp [compensation, receiptBasis, lenderTrigger,
    receiptTrigger, eligible, h]

theorem ineffective_contract_blocks_paths (c : Case)
    (h : c.effective = false) :
    compensation c = none ∧ receiptBasis c = none := by
  simp [compensation, receiptBasis, lenderTrigger,
    receiptTrigger, eligible, h]

theorem invalid_agreement_blocks_paths (c : Case)
    (h : c.agreed.fen ≤ 0) :
    compensation c = none ∧ receiptBasis c = none := by
  have hn : ¬ 0 < c.agreed.fen := by omega
  simp [compensation, receiptBasis, lenderTrigger,
    receiptTrigger, eligible, validSchedule, hn]

theorem private_cap_exact
    (f : Formation) (r lpr : Int)
    (hr : 0 < r) (hl : 0 < lpr) :
    (rateStatus f (.agreed r) (.privateCurrent lpr) =
      .full ↔ r ≤ 4 * lpr) ∧
    (rateStatus f (.agreed r) (.privateCurrent lpr) =
      .excess ↔ 4 * lpr < r) := by
  have hn : ¬ r < 0 := by omega
  have hz : r ≠ 0 := by omega
  have hp : ¬ lpr ≤ 0 := by omega
  by_cases h : r ≤ 4 * lpr
  · have hh : ¬ 4 * lpr < r := by omega
    simp [rateStatus, hn, hz, hp, h, hh]
  · have hh : 4 * lpr < r := by omega
    simp [rateStatus, hn, hz, hp, h, hh]

theorem no_agreement_no_interest
    (f : Formation) (scope : RateScope) :
    rateStatus f .unagreed scope = .noInterest := by
  rfl

theorem natural_unclear_no_interest
    (agreement : Bool) (day : Option Nat)
    (scope : RateScope) :
    rateStatus (.naturalPersons agreement day)
      .unclear scope = .noInterest := by
  rfl

theorem other_unclear_requires_review
    (established : Bool) (scope : RateScope) :
    rateStatus (.other established)
      .unclear scope = .review := by
  rfl

theorem full_interest_basis_iff
    (c : Case) (terms : InterestTerms)
    (scope : RateScope) (s : Schedule) :
    fullInterestBasis c terms scope = some s ↔
      rateStatus c.formation terms scope = .full ∧
      receiptBasis c = some s := by
  cases h : rateStatus c.formation terms scope <;>
    simp [fullInterestBasis, h]

-- =========================================================
-- Concrete witnesses and boundary counterexamples
-- =========================================================

@[legal_auxiliary "第671条借款提供与收取边界测试基准样本，不构成额外法律判断"]
def sample : Case where
  formation := .other true
  effective := true
  agreed := ⟨10, 100⟩
  provided := some ⟨10, 100⟩
  received := some ⟨10, 100⟩
  lenderResponsible := true
  borrowerResponsible := true
  causalLoss := true
  lossFen := 20

theorem normal_performance_example :
    compensation sample = none ∧
    receiptBasis sample = none := by
  decide

theorem lender_date_only_boundaries :
    compensation
      { sample with provided := some ⟨9, 100⟩ } = some 20 ∧
    compensation
      { sample with provided := some ⟨11, 100⟩ } = some 20 := by
  decide

theorem lender_amount_only_boundaries :
    compensation
      { sample with provided := some ⟨10, 99⟩ } = some 20 ∧
    compensation
      { sample with provided := some ⟨10, 101⟩ } = some 20 := by
  decide

theorem borrower_date_only_boundaries :
    receiptBasis
      { sample with received := some ⟨9, 100⟩ } =
        some ⟨10, 100⟩ ∧
    receiptBasis
      { sample with received := some ⟨11, 100⟩ } =
        some ⟨10, 100⟩ := by
  decide

theorem borrower_amount_only_boundaries :
    receiptBasis
      { sample with received := some ⟨10, 99⟩ } =
        some ⟨10, 100⟩ ∧
    receiptBasis
      { sample with received := some ⟨10, 101⟩ } =
        some ⟨10, 100⟩ := by
  decide

theorem causal_single_variable_counterexample :
    compensation
      { sample with provided := some ⟨11, 100⟩ } =
        some 20 ∧
    compensation
      { sample with
        provided := some ⟨11, 100⟩
        causalLoss := false } = none := by
  decide

theorem both_paths_nonvacuous :
    compensation
      { sample with
        provided := some ⟨11, 100⟩
        received := some ⟨10, 99⟩ } = some 20 ∧
    receiptBasis
      { sample with
        provided := some ⟨11, 100⟩
        received := some ⟨10, 99⟩ } =
          some ⟨10, 100⟩ := by
  decide

theorem nonperformance_paths_example :
    compensation
      { sample with provided := none } = some 20 ∧
    receiptBasis
      { sample with received := none } =
        some ⟨10, 100⟩ := by
  decide

theorem invalid_amount_examples :
    compensation
      { sample with provided := some ⟨11, -1⟩ } = none ∧
    receiptBasis
      { sample with received := some ⟨11, 0⟩ } = none ∧
    compensation
      { sample with
        agreed := ⟨10, 0⟩
        provided := none } = none := by
  decide

theorem formation_single_variable_counterexample :
    compensation
      { sample with
        formation := .naturalPersons true none
        provided := some ⟨11, 100⟩ } = none ∧
    compensation
      { sample with
        formation := .naturalPersons true (some 11)
        provided := some ⟨11, 100⟩ } = some 20 := by
  decide

theorem rate_boundary_examples :
    rateStatus sample.formation
      (.agreed 399) (.privateCurrent 100) = .full ∧
    rateStatus sample.formation
      (.agreed 400) (.privateCurrent 100) = .full ∧
    rateStatus sample.formation
      (.agreed 401) (.privateCurrent 100) = .excess := by
  decide

theorem invalid_rate_examples :
    rateStatus sample.formation
      (.agreed (-1)) (.privateCurrent 100) = .invalid ∧
    rateStatus sample.formation
      (.agreed 1) (.privateCurrent 0) = .invalid ∧
    rateStatus sample.formation
      (.agreed 0) (.privateCurrent 100) = .noInterest := by
  decide

theorem excessive_rate_preserves_receipt_basis :
    receiptBasis
      { sample with received := some ⟨11, 99⟩ } =
        some ⟨10, 100⟩ ∧
    fullInterestBasis
      { sample with received := some ⟨11, 99⟩ }
      (.agreed 400) (.privateCurrent 100) =
        some ⟨10, 100⟩ ∧
    fullInterestBasis
      { sample with received := some ⟨11, 99⟩ }
      (.agreed 401) (.privateCurrent 100) = none := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 671 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def loanProvisionCoreBinding :
    LegalModel ((Formation → Bool) × (Formation → Bool) × (Schedule → Bool) ×
      (Schedule → Option Schedule → Bool) × (Case → Bool) × (Case → Bool) × (Case → Option Int)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 671, "1"⟩,
      "贷款人未按照约定的日期、数额提供借款，造成借款人损失的，应当赔偿损失。"⟩
    "第671条第1款规定贷款人未按约定日期或数额提供借款造成借款人损失的赔偿路径。"
    "自然人借款成立另依第679条；损失数额与因果关系由外部核定。"
    (formed, isNatural, validSchedule, mismatch, eligible, lenderTrigger, compensation)
    (methods := [.literal, .systematic])
    (externalFacts := ["借款合同成立与生效、约定日期数额、实际放款与因果损失。"])

@[legal_model] def loanReceiptInterestBinding :
    LegalModel ((Case → Bool) × (Case → Option Schedule) ×
      (Formation → InterestTerms → RateScope → RateStatus) ×
      (Case → InterestTerms → RateScope → Option Schedule)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 671, "2"⟩,
      "借款人未按照约定的日期、数额收取借款的，应当按照约定的日期、数额支付利息。"⟩
    "第671条第2款规定借款人未按约定日期或数额收取借款仍应按约定日期数额计息，利率保护上限另受第680条及民间借贷司法解释约束。"
    "保留利率上限核查独立性，不因利率超限抹除第671条第2款基准。"
    (receiptTrigger, receiptBasis, rateStatus, fullInterestBasis)
    (methods := [.literal, .systematic])
    (externalFacts := ["实际收款情况、利息约定及适用LPR保护上限。"])

/-- 《民法典》第 671 条两款（未按约放款赔损与未按约收款计息）规范要素。 -/
@[legal_model, legal_non_action]
inductive Art671NormClause where
  | lenderNonconformingProvisionCond
  | borrowerLossCond
  | lenderCompensateDuty
  | borrowerNonconformingReceiptCond
  | payInterestByAgreedScheduleDuty
  deriving DecidableEq, Repr

@[legal_model] def art671p1Clauses : LegalModel (List Art671NormClause) :=
  loanProvisionCoreBinding.withExpected
    [.lenderNonconformingProvisionCond, .borrowerLossCond, .lenderCompensateDuty]
    "第671条第1款规定贷款人未按约定日期数额放款造成借款人损失的应当赔偿损失。"
    "对应全国库第671条第1款义务记录。"

@[legal_model] def art671p1Mapping : EnumerationMapping art671p1Clauses :=
  art671p1Clauses.mapAtoms
    [("贷款人未按照约定的日期、数额提供借款", .lenderNonconformingProvisionCond),
     ("造成借款人损失的", .borrowerLossCond),
     ("应当赔偿损失", .lenderCompensateDuty)]

@[norm_projection] def art671p1Projection : EnumerationProjection art671p1Clauses :=
  art671p1Mapping.statement .duty "贷款人"
    (prerequisites := ["未按照约定的日期、数额提供借款", "造成借款人损失"])
    (decode := fun text => do
      let core ← art671p1Mapping.decodeWrapped "应当" "" text
      let c1 ← art671p1Mapping.decode "贷款人未按照约定的日期、数额提供借款"
      let c2 ← art671p1Mapping.decode "造成借款人损失的"
      return c1 ++ c2 ++ core)
    (variants := [(fun t => t.replace "赔偿损失" "免除本金", none)])
    (wrongActors := ["借款人"])

@[legal_model] def art671p2Clauses : LegalModel (List Art671NormClause) :=
  loanReceiptInterestBinding.withExpected
    [.borrowerNonconformingReceiptCond, .payInterestByAgreedScheduleDuty]
    "第671条第2款规定借款人未按约定日期数额收取借款的应当按照约定日期数额支付利息。"
    "对应全国库第671条第2款义务记录。"

@[legal_model] def art671p2Mapping : EnumerationMapping art671p2Clauses :=
  art671p2Clauses.mapAtoms
    [("借款人未按照约定的日期、数额收取借款的", .borrowerNonconformingReceiptCond),
     ("应当按照约定的日期、数额支付利息", .payInterestByAgreedScheduleDuty)]

@[norm_projection] def art671p2Projection : EnumerationProjection art671p2Clauses :=
  art671p2Mapping.statement .duty "借款人"
    (prerequisites := ["未按照约定的日期、数额收取借款"])
    (decode := fun text => do
      let core ← art671p2Mapping.decodeWrapped "应当" "" text
      let cond ← art671p2Mapping.decode "借款人未按照约定的日期、数额收取借款的"
      return cond ++ core)
    (variants := [(fun t => t.replace "支付利息" "免付利息", none)])
    (wrongActors := ["贷款人"])

end CnLaw.Semantics.LoanProvision
