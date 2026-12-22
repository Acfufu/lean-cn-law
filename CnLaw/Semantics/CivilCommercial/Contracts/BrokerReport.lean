import Std
import CnLaw.Semantics.CivilCommercial.Contracts.BrokerRemuneration
import CnLaw.Kernel.Interpretation
import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders

/-!
《中华人民共和国民法典》第962条（2021-01-01施行）。
与第963、964条 BrokerRemuneration 衔接。

如实报告义务与第二款特别法律后果分别判断。
故意范围、事实重要性、损害及因果归责均由外部认定。
未查明不等于否定；未触发特别禁酬规则不等于取得报酬。
赔偿金额采用非负整数分，不自动计算或重复累加损失。
-/

namespace CnLaw.Semantics.BrokerReport

@[legal_auxiliary "三值事实认定状态载体：已查明、已否定、待查明"]
inductive Finding where
  | no
  | unknown
  | yes
  deriving DecidableEq, Repr

@[legal_auxiliary "三值事实认定合取运算辅助函数"]
def Finding.conj : Finding → Finding → Finding
  | .no, _ => .no
  | _, .no => .no
  | .yes, .yes => .yes
  | _, _ => .unknown

@[legal_auxiliary "三值事实认定析取运算辅助函数"]
def Finding.disj : Finding → Finding → Finding
  | .yes, _ => .yes
  | _, .yes => .yes
  | .no, .no => .no
  | _, _ => .unknown

@[legal_auxiliary "三值事实认定合取真值性质辅助引理"]
theorem conj_yes (a b : Finding) :
    a.conj b = .yes ↔ a = .yes ∧ b = .yes := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值事实认定析取真值性质辅助引理"]
theorem disj_yes (a b : Finding) :
    a.disj b = .yes ↔ a = .yes ∨ b = .yes := by
  cases a <;> cases b <;> decide

/--
All findings concern the same brokerage relationship and client.
A negative finding is established absence, not missing evidence.
-/
@[legal_model]
structure Facts where
  /-- Intentional concealment of material contract-related facts. -/
  concealment : Finding
  /-- Harm to the client's interests attributable to concealment. -/
  concealmentHarm : Finding
  /-- False information qualifying under the applicable legal reading. -/
  falseInformation : Finding
  /-- Harm attributable to the false-information conduct. -/
  falseInformationHarm : Finding
  /-- Other breaches of the paragraph-one truthful-reporting duty. -/
  otherReportBreach : Finding
  /-- Externally assessed compensable amount, without double counting. -/
  compensableFen : Option Nat
  deriving DecidableEq, Repr

@[legal_auxiliary "第962条第1款如实报告义务核验状态载体"]
inductive ReportDuty where
  | requiredSatisfied
  | requiredBreached
  | requiredReview
  deriving DecidableEq, Repr

@[legal_model]
def reportBreach (f : Facts) : Finding :=
  (f.concealment.disj f.falseInformation).disj f.otherReportBreach

/-- Paragraph one imposes the duty regardless of procurement or harm. -/
@[legal_model]
def reportDuty (f : Facts) : ReportDuty :=
  match reportBreach f with
  | .yes => .requiredBreached
  | .no => .requiredSatisfied
  | .unknown => .requiredReview

/-- Each qualifying conduct must be linked to harm attributable to it.
Joint causal contributions can be established externally. -/
@[legal_model]
def trigger (f : Facts) : Finding :=
  (f.concealment.conj f.concealmentHarm).disj
    (f.falseInformation.conj f.falseInformationHarm)

@[legal_auxiliary "第962条第2款损害赔偿责任核验状态载体"]
inductive Compensation where
  | notTriggered
  | review
  | due (fen : Option Nat)
  deriving DecidableEq, Repr

@[legal_model]
def damageResult (s : Finding) (fen : Option Nat) : Compensation :=
  match s with
  | .yes => .due fen
  | .no => .notTriggered
  | .unknown => .review

/-- Article 962 can bar remuneration but cannot create entitlement. -/
@[legal_model]
def gateFee (s : Finding)
    (base : BrokerRemuneration.Fee) : BrokerRemuneration.Fee :=
  match s with
  | .yes => .barred
  | .no => base
  | .unknown =>
    if base = .barred then .barred else .review

@[legal_model]
structure Result where
  duty : ReportDuty
  fee : BrokerRemuneration.Fee
  damages : Compensation
  /-- Ordinary expense result under Articles 963–964 only.
  Not a final ruling on expense recovery following misconduct. -/
  ordinaryCosts : BrokerRemuneration.Expenses
  deriving DecidableEq, Repr

@[legal_model]
def assess (f : Facts) (base : BrokerRemuneration.Result) : Result :=
  ⟨reportDuty f,
    gateFee (trigger f) base.fee,
    damageResult (trigger f) f.compensableFen,
    base.costs⟩

/-- Direct composition with the existing Articles 963–964 model. -/
@[legal_model]
def assessWithRemuneration (f : Facts)
    (success mediation : Option Bool)
    (basis : Option BrokerRemuneration.FeeBasis)
    (expenseAgreement : Option Bool)
    (necessaryFen : Option Nat) : Result :=
  assess f
    (BrokerRemuneration.assess success mediation basis
      expenseAgreement necessaryFen)

-- Paragraph one

theorem report_breach_iff (f : Facts) :
    reportDuty f = .requiredBreached ↔
      (f.concealment = .yes ∨ f.falseInformation = .yes) ∨
        f.otherReportBreach = .yes := by
  have he : reportBreach f = .yes ↔
      (f.concealment = .yes ∨ f.falseInformation = .yes) ∨
        f.otherReportBreach = .yes := by
    simp only [reportBreach, disj_yes]
  rw [← he]
  cases h : reportBreach f <;> simp [reportDuty, h]

theorem reporting_independent_of_outcome
    (f : Facts) (a b : BrokerRemuneration.Result) :
    (assess f a).duty = (assess f b).duty := rfl

-- Paragraph two

theorem trigger_yes (f : Facts) :
    trigger f = .yes ↔
      (f.concealment = .yes ∧ f.concealmentHarm = .yes) ∨
      (f.falseInformation = .yes ∧ f.falseInformationHarm = .yes) := by
  simp only [trigger, disj_yes, conj_yes]

/-- Representative theorem: both statutory consequences are imposed
when either qualifying causal branch is established. -/
theorem article962 (f : Facts) (base : BrokerRemuneration.Result) :
    ((assess f base).fee = .barred ∧
      (assess f base).damages = .due f.compensableFen) ↔
      ((f.concealment = .yes ∧ f.concealmentHarm = .yes) ∨
       (f.falseInformation = .yes ∧ f.falseInformationHarm = .yes)) := by
  rw [← trigger_yes f]
  cases h : trigger f <;>
    simp [assess, h, gateFee, damageResult]

theorem no_trigger_no_override
    (f : Facts) (base : BrokerRemuneration.Result)
    (h : trigger f = .no) :
    (assess f base).fee = base.fee ∧
    (assess f base).damages = .notTriggered := by
  simp [assess, h, gateFee, damageResult]

theorem no_causal_harm
    (f : Facts) (base : BrokerRemuneration.Result)
    (hc : f.concealmentHarm = .no)
    (hv : f.falseInformationHarm = .no) :
    (assess f base).fee = base.fee ∧
    (assess f base).damages = .notTriggered := by
  have h : trigger f = .no := by
    unfold trigger
    rw [hc, hv]
    cases f.concealment <;> cases f.falseInformation <;> rfl
  exact no_trigger_no_override f base h

theorem existing_bar_preserved
    (f : Facts) (base : BrokerRemuneration.Result)
    (hb : base.fee = .barred) :
    (assess f base).fee = .barred := by
  cases h : trigger f <;>
    simp [assess, h, gateFee, hb]

theorem unresolved_trigger_reviews
    (f : Facts) (base : BrokerRemuneration.Result)
    (h : trigger f = .unknown)
    (hb : base.fee ≠ .barred) :
    (assess f base).fee = .review ∧
    (assess f base).damages = .review := by
  simp [assess, h, gateFee, damageResult, hb]

-- Composition with Articles 963–964

theorem success_still_barred
    (f : Facts) (m : Option Bool)
    (b : Option BrokerRemuneration.FeeBasis)
    (g : Option Bool) (x : Option Nat)
    (h : trigger f = .yes) :
    (assessWithRemuneration f (some true) m b g x).fee = .barred ∧
    (assessWithRemuneration f (some true) m b g x).damages =
      .due f.compensableFen := by
  exact (article962 f
    (BrokerRemuneration.assess (some true) m b g x)).2
    ((trigger_yes f).1 h)

theorem no_harm_failure_still_barred
    (f : Facts) (m : Option Bool)
    (b : Option BrokerRemuneration.FeeBasis)
    (g : Option Bool) (x : Option Nat)
    (hc : f.concealmentHarm = .no)
    (hv : f.falseInformationHarm = .no) :
    (assessWithRemuneration f (some false) m b g x).fee = .barred ∧
    (assessWithRemuneration f (some false) m b g x).damages =
      .notTriggered := by
  have hh := no_causal_harm f
    (BrokerRemuneration.assess (some false) m b g x) hc hv
  exact ⟨hh.1.trans
    (BrokerRemuneration.failure_bars_fee m b g x), hh.2⟩

theorem ordinary_costs_preserved
    (f : Facts) (base : BrokerRemuneration.Result) :
    (assess f base).ordinaryCosts = base.costs := rfl

-- Non-vacuous boundaries

/-- Either established causal branch is sufficient, despite uncertainty
about the other branch. -/
theorem either_branch_sufficient
    (other : Finding) (amount : Option Nat)
    (base : BrokerRemuneration.Result) :
    let c : Facts :=
      ⟨.yes, .yes, .unknown, .unknown, other, amount⟩
    let v : Facts :=
      ⟨.unknown, .unknown, .yes, .yes, other, amount⟩
    (assess c base).fee = .barred ∧
    (assess c base).damages = .due amount ∧
    (assess v base).fee = .barred ∧
    (assess v base).damages = .due amount := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/-- A qualifying concealment without attributable harm cannot be
combined with harm attributable only to nonqualifying conduct. -/
theorem no_cross_branch_causation
    (amount : Option Nat) (base : BrokerRemuneration.Result) :
    let f : Facts :=
      ⟨.yes, .no, .no, .yes, .no, amount⟩
    (assess f base).duty = .requiredBreached ∧
    (assess f base).fee = base.fee ∧
    (assess f base).damages = .notTriggered := by
  exact ⟨rfl, rfl, rfl⟩

/-- Paragraph-one breach does not by itself establish the specific
paragraph-two sanctions. -/
theorem other_breach_not_automatic_sanction
    (base : BrokerRemuneration.Result) :
    let f : Facts :=
      ⟨.no, .no, .no, .no, .yes, none⟩
    (assess f base).duty = .requiredBreached ∧
    (assess f base).fee = base.fee ∧
    (assess f base).damages = .notTriggered := by
  exact ⟨rfl, rfl, rfl⟩

/-- Unknown qualification cannot silently become an established negative. -/
theorem unknown_false_information (base : BrokerRemuneration.Result)
    (hb : base.fee ≠ .barred) :
    let f : Facts :=
      ⟨.no, .no, .unknown, .yes, .yes, some 1⟩
    (assess f base).fee = .review ∧
    (assess f base).damages = .review := by
  exact unresolved_trigger_reviews
    ⟨.no, .no, .unknown, .yes, .yes, some 1⟩ base rfl hb

/-- Missing, zero and one-fen assessed amounts remain distinct.
Amount alone does not determine the existence of causal harm. -/
theorem compensation_amount_boundaries
    (base : BrokerRemuneration.Result) :
    (assess ⟨.no, .no, .yes, .yes, .no, none⟩ base).damages =
      .due none ∧
    (assess ⟨.no, .no, .yes, .yes, .no, some 0⟩ base).damages =
      .due (some 0) ∧
    (assess ⟨.no, .no, .yes, .yes, .no, some 1⟩ base).damages =
      .due (some 1) := by
  exact ⟨rfl, rfl, rfl⟩

/-- A positive asserted amount does not establish statutory causation. -/
theorem amount_not_causation (n : Nat)
    (base : BrokerRemuneration.Result) :
    let f : Facts :=
      ⟨.yes, .no, .no, .no, .no, some (n + 1)⟩
    (assess f base).damages = .notTriggered ∧
    (assess f base).fee = base.fee := by
  exact ⟨rfl, rfl⟩

-- Unverified interpretive comparison: scope of intentionality

/-- Comparison domain excludes concealment to isolate the disputed
mental element of supplying false information. -/
@[legal_model]
structure ScopeCase where
  suppliedFalse : Bool
  intentional : Bool
  harm : Bool
  deriving DecidableEq, Repr

@[legal_model]
def scopeDomain (c : ScopeCase) : Prop :=
  c.suppliedFalse = true ∧ c.harm = true

@[legal_model]
private def scopeFacts (requireIntent : Bool) (c : ScopeCase) : Facts :=
  { concealment := .no
    concealmentHarm := .no
    falseInformation :=
      if c.suppliedFalse && (!requireIntent || c.intentional)
      then .yes else .no
    falseInformationHarm := if c.harm then .yes else .no
    otherReportBreach := if c.suppliedFalse then .yes else .no
    compensableFen := none }

/-- Hypothetical readings only; neither is an authenticated
authoritative interpretation or selected by the operative model. -/
@[legal_model]
def scopeCandidate (requireIntent : Bool) :
    CnLaw.Interpretation.Candidate ScopeCase :=
  { id :=
      if requireIntent then "broker-report-intent-both"
      else "broker-report-intent-concealment-only"
    provisionId := "cn_03_001:962"
    methods := [.literal]
    basis :=
      { kind := .counterfactualOrDraft
        sourceTitle := "Hypothetical grammatical-scope comparison"
        scopeNote := "Unverified comparison, not authoritative law" }
    status := .unverified
    applies := scopeDomain
    holds := fun c => trigger (scopeFacts requireIntent c) = .yes }

theorem intent_scope_disagreement :
    CnLaw.Interpretation.DisagreeOn scopeDomain
      (scopeCandidate false).holds
      (scopeCandidate true).holds := by
  refine ⟨⟨true, false, true⟩, ⟨rfl, rfl⟩,
    Or.inl ⟨rfl, ?_⟩⟩
  intro h
  change Finding.no = Finding.yes at h
  cases h

theorem scope_candidates_not_current (requireIntent : Bool) :
    (scopeCandidate requireIntent).isCurrent = false := rfl

/-! ## NormVerify 类型化法条锚定与投影 -/

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model, legal_non_action]
inductive BrokerReportNormClause where
  | art962p1Duty
  | art962p2Cond
  | art962p2FeeBar
  | art962p2DamDuty
  deriving DecidableEq, Repr

@[legal_model]
def art962P1RuleModel :
    LegalModel ((Facts → Finding) × (Facts → ReportDuty)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 962, "1"⟩,
      "中介人应当就有关订立合同的事项向委托人如实报告。"⟩
    "第962条第1款规定中介人应当就有关订立合同的事项向委托人如实报告。"
    "对应本模块 reportBreach 与 reportDuty。"
    (reportBreach, reportDuty)

@[legal_model]
def art962P2FeeRuleModel :
    LegalModel
      ((Facts → Finding) × (Finding → BrokerRemuneration.Fee → BrokerRemuneration.Fee) ×
       (Facts → BrokerRemuneration.Result → Result) ×
       (Facts → Option Bool → Option Bool → Option BrokerRemuneration.FeeBasis →
         Option Bool → Option Nat → Result) ×
       (ScopeCase → Prop) × (Bool → CnLaw.Interpretation.Candidate ScopeCase)) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 962, "2"⟩,
      "中介人故意隐瞒与订立合同有关的重要事实或者提供虚假情况，损害委托人利益的，不得请求支付报酬"⟩
    "第962条第2款前段规定中介人故意隐瞒重要事实或提供虚假情况损害委托人利益不得请求支付报酬。"
    "对应本模块 trigger、gateFee、assess、assessWithRemuneration 及故意范围对照候选。"
    (trigger, gateFee, assess, assessWithRemuneration, scopeDomain, scopeCandidate)

@[legal_model]
def art962P2DamagesRuleModel :
    LegalModel (Finding → Option Nat → Compensation) :=
  LegalModel.literal
    ⟨⟨.registered "cn_03_001", "2020-05-28", .ordinary 962, "2"⟩,
      "并应当承担赔偿责任。"⟩
    "第962条第2款后段规定中介人违反前段情形损害委托人利益的并应当承担赔偿责任。"
    "对应本模块 damageResult。"
    damageResult

@[legal_model]
def art962P1Clauses : LegalModel (List BrokerReportNormClause) :=
  art962P1RuleModel.withExpected [.art962p1Duty]
    "第962条第1款中介人如实报告义务条款。"
    "对应全国库第962条第1款义务记录。"

@[legal_model]
def art962P1Mapping : EnumerationMapping art962P1Clauses :=
  art962P1Clauses.mapSingle "中介人应当就有关订立合同的事项向委托人如实报告"

@[norm_projection]
def art962P1Projection : EnumerationProjection art962P1Clauses :=
  art962P1Mapping.statement .duty "中介人"
    (decode := art962P1Mapping.decodeWrapped "中介人应当" "")
    (variants := [(fun t => t.replace "如实报告" "隐瞒重要事项", none)])
    (wrongActors := ["委托人"])

@[legal_model]
def art962P2FeeClauses : LegalModel (List BrokerReportNormClause) :=
  art962P2FeeRuleModel.withExpected [.art962p2Cond, .art962p2FeeBar]
    "第962条第2款前段中介人不得请求支付报酬条款。"
    "对应全国库第962条第2款第1条禁止记录。"

@[legal_model]
def art962P2FeeMapping : EnumerationMapping art962P2FeeClauses :=
  art962P2FeeClauses.mapAtoms
    [("中介人故意隐瞒与订立合同有关的重要事实或者提供虚假情况，损害委托人利益的", .art962p2Cond),
     ("不得请求支付报酬", .art962p2FeeBar)]

@[norm_projection]
def art962P2FeeProjection : EnumerationProjection art962P2FeeClauses :=
  art962P2FeeMapping.statement .prohibition "中介人"
    (prerequisites := ["故意隐瞒与订立合同有关的重要事实或者提供虚假情况，损害委托人利益"])
    (decode := fun text => do
      let core ← art962P2FeeMapping.decode text
      let cond ← art962P2FeeMapping.decode "中介人故意隐瞒与订立合同有关的重要事实或者提供虚假情况，损害委托人利益的"
      return cond ++ core)
    (variants := [(fun t => t.replace "不得请求支付报酬" "有权双倍请求支付报酬", none)])
    (wrongActors := ["委托人"])

@[legal_model]
def art962P2DamagesClauses : LegalModel (List BrokerReportNormClause) :=
  art962P2DamagesRuleModel.withExpected [.art962p2DamDuty]
    "第962条第2款后段中介人承担赔偿责任条款。"
    "对应全国库第962条第2款第2条义务记录。"

@[legal_model]
def art962P2DamagesMapping : EnumerationMapping art962P2DamagesClauses :=
  art962P2DamagesClauses.mapSingle "并应当承担赔偿责任"

@[norm_projection]
def art962P2DamagesProjection : EnumerationProjection art962P2DamagesClauses :=
  art962P2DamagesMapping.statement .duty "中介人"
    (prerequisites := ["故意隐瞒与订立合同有关的重要事实或者提供虚假情况，损害委托人利益"])
    (decode := art962P2DamagesMapping.decodeWrapped "并应当" "")
    (variants := [(fun t => t.replace "承担赔偿责任" "免除赔偿责任", none)])
    (wrongActors := ["委托人"])

end CnLaw.Semantics.BrokerReport
