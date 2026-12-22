import Std
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
# Civil Code Articles 677–678: early repayment and loan extension

Civil Code of the People's Republic of China:
adopted 2020-05-28, effective 2021-01-01.
Official source, checked 2026-12-13:
https://www.court.gov.cn/zixun/xiangqing/233181.html

SPC Provisions on Private Lending, second revision:
promulgated 2020-12-29, effective 2021-01-01.
Arts. 1, 24, 25, 30 and 31.
https://cicc.court.gov.cn/html/1/380/385/12844.html

Scope:
* An independently established effective loan relationship.
* Art. 675 term resolution remains in LoanRepaymentTerm.
* Due dates are externally verified last included performance days.
* Same-day timing requires assessment of the actual cutoff.
* Payment restrictions and interest-calculation agreements are distinct.
* An application alone neither extends nor suspends the original term.
* Consent is not subject to an invented pre-expiry consent deadline.
* Agreements outside Art. 678's timely-application route require
  separate review, including under Art. 543.
* No inference of invalidity follows solely from late application.
* Interest projection uses integer fen and an externally established
  constant whole-day amount. It is not a universal day-count,
  rounding, interest-rate or judicial-protection rule.
* Arts. 680 and the applicable private-lending protection limits
  remain independent constraints.
-/

namespace CnLaw.Semantics.LoanExtension

/-- Missing evidence is distinct from established absence. -/
@[legal_auxiliary "当事人另有约定的三态证据载体，非第677—678条明列类别"]
inductive Agreement where
  | missing
  | noneEstablished
  | other
  deriving DecidableEq, Repr

@[legal_auxiliary "履行/申请时点相对于到期日的三态证据载体，非第677—678条明列类别"]
inductive ExpiryTiming where
  | beforeExpiry
  | atOrAfterExpiry
  | missing
  deriving DecidableEq, Repr

/-- Ordinal days, using the last included performance day.
On that day, the Boolean is an externally established finding
about the actual expiry or early-repayment cutoff.
It is not a statutory presumption about an intraday deadline. -/
@[legal_model]
def expiryTiming (day due : Nat)
    (sameDayBefore : Option Bool) : ExpiryTiming :=
  if day < due then
    .beforeExpiry
  else if day = due then
    match sameDayBefore with
    | some true => .beforeExpiry
    | some false => .atOrAfterExpiry
    | none => .missing
  else
    .atOrAfterExpiry

@[legal_model]
structure RepaymentDates where
  startDay : Nat
  dueDay : Nat
  paidDay : Nat
  sameDayBefore : Option Bool
  deriving DecidableEq, Repr

@[legal_auxiliary "第677条计息基准评估结果载体，非条文明列封闭枚举"]
inductive InterestBasis where
  | actualPeriod (startDay paidDay : Nat)
  | otherAgreement
  | notEarly
  | missing
  | conflict
  deriving DecidableEq, Repr

/-- Art. 677 determines the calculation basis, not the existence
of interest, the lawful rate or the final recoverable amount. -/
@[legal_model]
def interestBasis (dates : Option RepaymentDates)
    (agreement : Agreement) : InterestBasis :=
  match dates with
  | none => .missing
  | some d =>
    if d.paidDay < d.startDay ∨ d.dueDay < d.startDay then
      .conflict
    else
      match expiryTiming d.paidDay d.dueDay d.sameDayBefore with
      | .missing => .missing
      | .atOrAfterExpiry => .notEarly
      | .beforeExpiry =>
        match agreement with
        | .missing => .missing
        | .noneEstablished => .actualPeriod d.startDay d.paidDay
        | .other => .otherAgreement

@[legal_auxiliary "整数分利息推演结果载体，非第677条明列类别"]
inductive FenResult where
  | amount (fen : Int)
  | missing
  | invalid
  | review
  deriving DecidableEq, Repr

/-- Optional arithmetic projection for a verified whole-day,
constant-interest-amount scenario only.

The supplied daily amount must already use the correct monetary,
interest-rate and day-count assumptions. No rounding is imposed.
An alternative agreement is not automatically enforced. -/
@[legal_model]
def projectFen (basis : InterestBasis)
    (dailyFen : Option Int) : FenResult :=
  match basis with
  | .actualPeriod start finish =>
    if finish < start then
      .invalid
    else
      match dailyFen with
      | none => .missing
      | some rate =>
        if rate < 0 then
          .invalid
        else
          .amount (Int.ofNat (finish - start) * rate)
  | _ => .review

@[legal_auxiliary "民间借贷司法解释第30条第1款提前还款许可评估载体，非第677条明列类别"]
inductive PrivatePermission where
  | defaultPermission
  | review
  | outsideScope
  | missing
  deriving DecidableEq, Repr

/-- Private-lending interpretation Art. 30 paragraph 1.
The restriction concerns permission to prepay, not necessarily
the agreement governing the amount of interest. -/
@[legal_model]
def privatePermission (applies : Option Bool)
    (restriction : Agreement) : PrivatePermission :=
  match applies with
  | none => .missing
  | some false => .outsideScope
  | some true =>
    match restriction with
    | .missing => .missing
    | .noneEstablished => .defaultPermission
    | .other => .review

@[legal_auxiliary "民间借贷司法解释第30条第2款实际期间计息主张评估载体，非第677条明列类别"]
inductive PrivateClaim where
  | supportActualBasis
  | notInvoked
  | outsideScope
  | missing
  | review
  deriving DecidableEq, Repr

/-- Art. 30 paragraph 2, read together with Civil Code Art. 677.
Support for the calculation basis does not establish a positive
interest debt or authorize an excessive interest rate. -/
@[legal_model]
def privateClaim (applies claimed : Option Bool)
    (dates : Option RepaymentDates)
    (interestAgreement : Agreement) : PrivateClaim :=
  match applies with
  | none => .missing
  | some false => .outsideScope
  | some true =>
    match claimed with
    | none => .missing
    | some false => .notInvoked
    | some true =>
      match interestBasis dates interestAgreement with
      | .actualPeriod _ _ => .supportActualBasis
      | _ => .review

@[legal_auxiliary "展期申请提交证据载体，非第678条明列类别"]
inductive Application where
  | missing
  | noneEstablished
  | filed (day : Nat) (sameDayBefore : Option Bool)
  deriving DecidableEq, Repr

@[legal_auxiliary "展期申请时效分类状态载体，非第678条明列类别"]
inductive ApplicationTiming where
  | timely
  | outside
  | missing
  | noApplication
  deriving DecidableEq, Repr

/-- The due day is supplied by Art. 675 term resolution
or another independently established effective term.
No fixed term is invented for an indefinite loan. -/
@[legal_model]
def applicationTiming (due : Option Nat)
    (application : Application) : ApplicationTiming :=
  match application with
  | .missing => .missing
  | .noneEstablished => .noApplication
  | .filed day sameDayBefore =>
    match due with
    | none => .missing
    | some last =>
      match expiryTiming day last sameDayBefore with
      | .beforeExpiry => .timely
      | .atOrAfterExpiry => .outside
      | .missing => .missing

@[legal_auxiliary "第678条展期申请与同意路径评估输出状态，非条文明列封闭枚举"]
inductive ExtensionResult where
  | canExtend
  | noConsent
  | outsideReview
  | noApplication
  | missing
  deriving DecidableEq, Repr

/-- Art. 678's statutory route.

Consent means independently established lender assent.
No consent date, mandatory extension length or new deadline
is invented. The result canExtend is not itself a replacement
repayment deadline.

Outside the timely-application route, separate agreements
remain subject to review rather than automatic invalidity. -/
@[legal_model]
def extension (timing : ApplicationTiming)
    (consent : Option Bool) : ExtensionResult :=
  match timing with
  | .missing => .missing
  | .noApplication => .noApplication
  | .outside => .outsideReview
  | .timely =>
    match consent with
    | none => .missing
    | some false => .noConsent
    | some true => .canExtend

/-! ## Article 677 -/

theorem art677_actual_period
    (start due paid : Nat) (cutoff : Option Bool)
    (hStart : start ≤ paid)
    (hTerm : start ≤ due)
    (hEarly : expiryTiming paid due cutoff = .beforeExpiry) :
    interestBasis
      (some ⟨start, due, paid, cutoff⟩)
      .noneEstablished =
        .actualPeriod start paid := by
  have hp : ¬ paid < start := by omega
  have hd : ¬ due < start := by omega
  simp [interestBasis, hp, hd, hEarly]

theorem art677_other_agreement
    (start due paid : Nat) (cutoff : Option Bool)
    (hStart : start ≤ paid)
    (hTerm : start ≤ due)
    (hEarly : expiryTiming paid due cutoff = .beforeExpiry) :
    interestBasis
      (some ⟨start, due, paid, cutoff⟩) .other =
        .otherAgreement ∧
    interestBasis
      (some ⟨start, due, paid, cutoff⟩)
      .noneEstablished =
        .actualPeriod start paid := by
  have hp : ¬ paid < start := by omega
  have hd : ¬ due < start := by omega
  simp [interestBasis, hp, hd, hEarly]

theorem art677_after_due
    (start due paid : Nat)
    (cutoff : Option Bool) (a : Agreement)
    (hStart : start ≤ due) (hLate : due < paid) :
    interestBasis
      (some ⟨start, due, paid, cutoff⟩) a =
        .notEarly := by
  have hp : ¬ paid < start := by omega
  have hd : ¬ due < start := by omega
  have hb : ¬ paid < due := by omega
  have he : paid ≠ due := by omega
  simp [interestBasis, expiryTiming, hp, hd, hb, he]

theorem art677_due_day
    (start due : Nat) (a : Agreement)
    (hStart : start ≤ due) :
    interestBasis
      (some ⟨start, due, due, some false⟩) a =
        .notEarly ∧
    interestBasis
      (some ⟨start, due, due, none⟩) a =
        .missing := by
  have hd : ¬ due < start := by omega
  simp [interestBasis, expiryTiming, hd]

theorem art677_missing_agreement
    (start due paid : Nat) (cutoff : Option Bool)
    (hStart : start ≤ paid)
    (hTerm : start ≤ due)
    (hEarly : expiryTiming paid due cutoff = .beforeExpiry) :
    interestBasis
      (some ⟨start, due, paid, cutoff⟩) .missing =
        .missing := by
  have hp : ¬ paid < start := by omega
  have hd : ¬ due < start := by omega
  simp [interestBasis, hp, hd, hEarly]

theorem art677_missing_dates (a : Agreement) :
    interestBasis none a = .missing := rfl

theorem art677_conflicting_dates
    (start due paid : Nat) (cutoff : Option Bool)
    (a : Agreement)
    (h : paid < start ∨ due < start) :
    interestBasis
      (some ⟨start, due, paid, cutoff⟩) a =
        .conflict := by
  simp [interestBasis, h]

/-! ## Exact monetary projection -/

theorem actual_period_fen
    (start finish : Nat) (rate : Int)
    (hDays : start ≤ finish) (hRate : 0 ≤ rate) :
    projectFen (.actualPeriod start finish) (some rate) =
      .amount (Int.ofNat (finish - start) * rate) := by
  have hd : ¬ finish < start := by omega
  have hr : ¬ rate < 0 := by omega
  simp [projectFen, hd, hr]

theorem zero_period_fen
    (day : Nat) (rate : Int) (hRate : 0 ≤ rate) :
    projectFen (.actualPeriod day day) (some rate) =
      .amount 0 := by
  rw [actual_period_fen day day rate (Nat.le_refl day) hRate]
  simp

theorem invalid_period_fen
    (start finish : Nat) (rate : Option Int)
    (h : finish < start) :
    projectFen (.actualPeriod start finish) rate =
      .invalid := by
  simp [projectFen, h]

theorem invalid_negative_fen
    (start finish : Nat) (rate : Int)
    (hDays : start ≤ finish) (hRate : rate < 0) :
    projectFen (.actualPeriod start finish) (some rate) =
      .invalid := by
  have hd : ¬ finish < start := by omega
  simp [projectFen, hd, hRate]

theorem missing_daily_fen
    (start finish : Nat) (hDays : start ≤ finish) :
    projectFen (.actualPeriod start finish) none =
      .missing := by
  have hd : ¬ finish < start := by omega
  simp [projectFen, hd]

theorem other_agreement_not_automatically_priced
    (rate : Option Int) :
    projectFen .otherAgreement rate = .review := rfl

/-! ## Private-lending interpretation, Article 30 -/

theorem private_default_permission :
    privatePermission (some true) .noneEstablished =
      .defaultPermission ∧
    privatePermission (some true) .other = .review ∧
    privatePermission (some true) .missing = .missing :=
  ⟨rfl, rfl, rfl⟩

theorem private_permission_scope (a : Agreement) :
    privatePermission (some false) a = .outsideScope ∧
    privatePermission none a = .missing :=
  ⟨rfl, rfl⟩

theorem private_actual_claim
    (dates : Option RepaymentDates)
    (a : Agreement) (start finish : Nat)
    (h : interestBasis dates a = .actualPeriod start finish) :
    privateClaim (some true) (some true) dates a =
      .supportActualBasis := by
  simp [privateClaim, h]

theorem private_claim_scope_and_request
    (dates : Option RepaymentDates) (a : Agreement)
    (claimed : Option Bool) :
    privateClaim (some false) claimed dates a =
      .outsideScope ∧
    privateClaim none claimed dates a = .missing ∧
    privateClaim (some true) (some false) dates a =
      .notInvoked ∧
    privateClaim (some true) none dates a = .missing :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem private_other_agreement_review
    (dates : Option RepaymentDates) (a : Agreement)
    (h : interestBasis dates a = .otherAgreement) :
    privateClaim (some true) (some true) dates a =
      .review := by
  simp [privateClaim, h]

/-! ## Article 678 -/

theorem application_before_due
    (day due : Nat) (cutoff : Option Bool)
    (h : day < due) :
    applicationTiming (some due) (.filed day cutoff) =
      .timely := by
  simp [applicationTiming, expiryTiming, h]

theorem application_previous_day
    (day : Nat) (cutoff : Option Bool) :
    applicationTiming (some (day + 1)) (.filed day cutoff) =
      .timely := by
  apply application_before_due
  omega

theorem application_last_day (due : Nat) :
    applicationTiming
      (some due) (.filed due (some true)) = .timely ∧
    applicationTiming
      (some due) (.filed due (some false)) = .outside ∧
    applicationTiming
      (some due) (.filed due none) = .missing := by
  simp [applicationTiming, expiryTiming]

theorem application_after_due
    (day due : Nat) (cutoff : Option Bool)
    (h : due < day) :
    applicationTiming (some due) (.filed day cutoff) =
      .outside := by
  have hb : ¬ day < due := by omega
  have he : day ≠ due := by omega
  simp [applicationTiming, expiryTiming, hb, he]

theorem application_next_day
    (due : Nat) (cutoff : Option Bool) :
    applicationTiming
      (some due) (.filed (due + 1) cutoff) = .outside := by
  apply application_after_due
  omega

theorem art678_timely_consent
    (due : Option Nat) (app : Application)
    (h : applicationTiming due app = .timely) :
    extension (applicationTiming due app) (some true) =
      .canExtend := by
  simp [extension, h]

theorem art678_application_alone
    (due : Option Nat) (app : Application)
    (h : applicationTiming due app = .timely) :
    extension (applicationTiming due app) none =
      .missing ∧
    extension (applicationTiming due app) (some false) =
      .noConsent := by
  simp [extension, h]

theorem art678_outside_review
    (day due : Nat) (cutoff : Option Bool)
    (consent : Option Bool)
    (h : due < day) :
    extension
      (applicationTiming (some due) (.filed day cutoff))
      consent = .outsideReview := by
  rw [application_after_due day due cutoff h]
  rfl

theorem art678_no_application
    (due : Option Nat) (consent : Option Bool) :
    extension
      (applicationTiming due .noneEstablished) consent =
        .noApplication := rfl

theorem art678_missing_application
    (due : Option Nat) (consent : Option Bool) :
    extension
      (applicationTiming due .missing) consent =
        .missing := rfl

theorem art678_missing_due
    (day : Nat) (cutoff consent : Option Bool) :
    extension
      (applicationTiming none (.filed day cutoff)) consent =
        .missing := rfl

/-! ## Non-vacuous boundary witnesses -/

theorem art677_boundary_witness :
    interestBasis
      (some ⟨0, 10, 9, none⟩) .noneEstablished =
        .actualPeriod 0 9 ∧
    interestBasis
      (some ⟨0, 10, 9, none⟩) .other =
        .otherAgreement ∧
    interestBasis
      (some ⟨0, 10, 10, some false⟩) .noneEstablished =
        .notEarly ∧
    interestBasis
      (some ⟨0, 10, 11, none⟩) .noneEstablished =
        .notEarly ∧
    projectFen (.actualPeriod 0 9) (some 7) =
      .amount 63 := by
  decide

theorem art678_boundary_witness :
    extension
      (applicationTiming (some 10) (.filed 9 none))
      (some true) = .canExtend ∧
    extension
      (applicationTiming (some 10) (.filed 9 none))
      none = .missing ∧
    extension
      (applicationTiming (some 10) (.filed 9 none))
      (some false) = .noConsent ∧
    extension
      (applicationTiming (some 10) (.filed 10 (some true)))
      (some true) = .canExtend ∧
    extension
      (applicationTiming (some 10) (.filed 10 none))
      (some true) = .missing ∧
    extension
      (applicationTiming (some 10) (.filed 11 none))
      (some true) = .outsideReview := by
  decide

/-! ## 法源绑定与逐条原文—规则机器核验投影（NormVerify：《民法典》第 677、678 条） -/

open CnLaw CnLaw.LegalModel

@[legal_model] def earlyRepaymentBinding :
    LegalModel ((Nat → Nat → Option Bool → ExpiryTiming) ×
      (Option RepaymentDates → Agreement → InterestBasis) ×
      (InterestBasis → Option Int → FenResult) ×
      (Option Bool → Agreement → PrivatePermission) ×
      (Option Bool → Option Bool → Option RepaymentDates → Agreement → PrivateClaim)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 677, "1"⟩,
      "借款人提前返还借款的，除当事人另有约定外，应当按照实际借款的期间计算利息。"⟩
    "第677条确立提前返还借款按实际借款期间计息的原则及当事人另有约定例外，并结合民间借贷司法解释第30条核验提前还款许可与主张。"
    "不自行设定法定利率或当日截止时点，缺证保持 missing。"
    (expiryTiming, interestBasis, projectFen, privatePermission, privateClaim)
    (methods := [.literal, .systematic])
    (externalFacts := ["借款起止与实际还款日、当日截止事实及当事人另行约定。"])

@[legal_model] def loanExtensionBinding :
    LegalModel ((Option Nat → Application → ApplicationTiming) ×
      (ApplicationTiming → Option Bool → ExtensionResult)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 678, "1"⟩,
      "借款人可以在还款期限届满前向贷款人申请展期；贷款人同意的，可以展期。"⟩
    "第678条规定借款人在还款期限届满前可申请展期，经贷款人同意方可展期；逾期另行协议留待复核，不推定当然无效。"
    "单纯申请不延长或中止原期限，不虚构同意截止日。"
    (applicationTiming, extension)
    (methods := [.literal])
    (externalFacts := ["有效还款期限届满日、展期申请日及贷款人是否同意。"])

/-- 《民法典》第 677、678 条（提前还款按实际期间计息与届满前申请展期）规范要素。 -/
@[legal_model, legal_non_action]
inductive LoanExtensionNormClause where
  | art677EarlyRepaymentCond
  | art677PartyAgreementExc
  | art677ActualPeriodInterestDuty
  | art678BeforeExpiryBorrowerLead
  | art678ApplyExtensionToLender
  | art678LenderConsentCond
  | art678MayExtendPermission
  deriving DecidableEq, Repr

@[legal_model] def art677Clauses : LegalModel (List LoanExtensionNormClause) :=
  earlyRepaymentBinding.withExpected
    [.art677EarlyRepaymentCond, .art677PartyAgreementExc, .art677ActualPeriodInterestDuty]
    "第677条规定借款人提前返还借款的除另有约定外按实际借款期间计算利息。"
    "对应全国库第677条第1款义务记录。"

@[legal_model] def art677Mapping : EnumerationMapping art677Clauses :=
  art677Clauses.mapAtoms
    [("借款人提前返还借款的", .art677EarlyRepaymentCond),
     ("除当事人另有约定外", .art677PartyAgreementExc),
     ("应当按照实际借款的期间计算利息", .art677ActualPeriodInterestDuty)]

@[norm_projection] def art677Projection : EnumerationProjection art677Clauses :=
  art677Mapping.statement .duty "借款人"
    (prerequisites := ["提前返还借款"])
    (exceptions := ["当事人另有约定"])
    (proceduralTiming := some "实际借款的期间")
    (decode := fun text => do
      let core ← art677Mapping.decodeWrapped "应当" "" text
      let cond ← art677Mapping.decode "借款人提前返还借款的"
      let exc ← art677Mapping.decode "除当事人另有约定外"
      return cond ++ exc ++ core)
    (variants := [(fun t => t.replace "实际借款的期间" "原约定的全部期间", none)])
    (wrongActors := ["贷款人"])

@[legal_model] def art678Clauses : LegalModel (List LoanExtensionNormClause) :=
  loanExtensionBinding.withExpected
    [.art678BeforeExpiryBorrowerLead, .art678ApplyExtensionToLender,
     .art678LenderConsentCond, .art678MayExtendPermission]
    "第678条规定借款人可在还款期限届满前向贷款人申请展期，贷款人同意的可以展期。"
    "对应全国库第678条第1款许可记录。"

@[legal_model] def art678Mapping : EnumerationMapping art678Clauses :=
  art678Clauses.mapAtoms
    [("借款人可以在还款期限届满前", .art678BeforeExpiryBorrowerLead),
     ("向贷款人申请展期", .art678ApplyExtensionToLender),
     ("贷款人同意的", .art678LenderConsentCond),
     ("可以展期", .art678MayExtendPermission)]

@[norm_projection] def art678Projection : EnumerationProjection art678Clauses :=
  art678Mapping.statement .permission "借款人"
    (prerequisites := ["还款期限届满前"])
    (proceduralTiming := some "还款期限届满前")
    (decode := fun text => do
      let core ← art678Mapping.decode text
      let lead ← art678Mapping.decode "借款人可以在还款期限届满前"
      let cons ← art678Mapping.decode "贷款人同意的"
      let ext ← art678Mapping.decode "可以展期"
      return lead ++ core ++ cons ++ ext)
    (variants := [(fun t => t.replace "申请展期" "单方变更期限", none)])
    (wrongActors := ["保证人"])

end CnLaw.Semantics.LoanExtension
