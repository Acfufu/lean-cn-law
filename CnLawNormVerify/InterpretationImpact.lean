import Lean
import CnLaw.Semantics.CivilCommercial.Contracts.PropertyOvercharge
import CnLaw.Semantics.CivilCommercial.Succession.LegacyAcceptance

/-!
Check two interpretations on fixed facts. The domain, case, observation and
answers remain in the theorem type. An unavailable amount is not a zero.
Neither a counterfactual reading nor a research control is an adoption.
-/

namespace Impact.Fee
open CnLaw.Semantics.PropertyOvercharge

inductive Scenario where
  | paid | unpaid | unknown | outside | absent | zero | cent

inductive Mode where
  | pair | addition | sameId | equivalent | domain

inductive Claim where
  | classification | refund | defense | amount | available

def facts : Scenario → ChargeFacts × RemedyFacts
  | .outside => (expandedCharge, paidExample)
  | s =>
    let f := { unauthorizedIncrease with existingTermImplementation := .yes }
    match s with
    | .unknown => ({ f with collectiveDecision := .unknown }, paidExample)
    | .unpaid => (f, unpaidExample)
    | .absent => (f, { paidExample with collectedIllegalFen := none })
    | .zero => (f, { paidExample with collectedIllegalFen := some 0 })
    | .cent => (f, { paidExample with collectedIllegalFen := some 1 })
    | _ => (f, paidExample)

-- Outputs alone do not identify the input: zero and a missing amount both
-- produce no quantified refund. Pin every field of the scenario independently.
theorem facts_exact (s : Scenario) :
    facts s = (
      (match s with
       | .outside => ⟨.scopeExpansion, .yes, .no, .no, .no, .yes, .yes, .no⟩
       | .unknown => ⟨.rateIncrease, .no, .no, .no, .no, .unknown, .yes, .yes⟩
       | _ => ⟨.rateIncrease, .no, .no, .no, .no, .no, .yes, .yes⟩),
      (match s with
       | .unpaid => ⟨.yes, .yes, .no, .yes, none⟩
       | .absent => ⟨.no, .yes, .yes, .yes, none⟩
       | .zero => ⟨.no, .yes, .yes, .yes, some 0⟩
       | .cent => ⟨.no, .yes, .yes, .yes, some 1⟩
       | _ => ⟨.no, .yes, .yes, .yes, some 100⟩)) := by
  cases s <;> rfl

-- The outer option records applicability. In-domain money may itself be unavailable.
abbrev Value : Claim → Type
  | .amount => Option Nat
  | .available => Bool
  | _ => Evidence

abbrev Output (c : Claim) := Option (Value c)

def actual (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts) :
    (c : Claim) → Value c
  | .classification => illegalChargeBinding.expected a f
  | .refund => refundBinding.expected a f r
  | .defense => defenseBinding.expected a f r
  | .amount => refundFenBinding.expected a f r
  | .available => (refundFenBinding.expected a f r).isSome

def applies (_a : AdjustmentReading) (f : ChargeFacts) : Bool :=
  decide (f.kind = .rateIncrease)

theorem applies_iff (a : AdjustmentReading) (f : ChargeFacts) :
    applies a f = true ↔ (rateCandidateBinding.expected a).applies f :=
  decide_eq_true_iff

-- Research-only rewrites. Neither creates a registered interpretation.
def altDomain (f : ChargeFacts) : Bool :=
  match f.kind with
  | .rateIncrease => true
  | _ => false

def alt (f : ChargeFacts) :=
  either (breach f) (either (negate f.collectiveDecision) (negate f.otherAdjustmentRequirements))

def quantify (s : Evidence) (amount : Option Nat) : Option Nat :=
  match s, amount with
  | .yes, some n => if 0 < n then some n else none
  | _, _ => none

def alternate (f : ChargeFacts) (r : RemedyFacts) : (c : Claim) → Value c
  | .classification => alt f
  | .refund => both (alt f) (both r.collected r.refundRequested)
  | .defense => both (alt f) (both r.unpaidDemand r.illegalChargeDefenseRaised)
  | .amount => quantify (both (alt f) (both r.collected r.refundRequested)) r.collectedIllegalFen
  | .available =>
    (quantify (both (alt f) (both r.collected r.refundRequested)) r.collectedIllegalFen).isSome

theorem quantify_eq (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts) :
    quantify (refundSupport a f r) r.collectedIllegalFen = refundFen a f r := by
  unfold refundFen
  cases refundSupport a f r <;> cases r.collectedIllegalFen <;> rfl

theorem rewrite_eq (f : ChargeFacts) (r : RemedyFacts)
    (h : (rateCandidateBinding.expected .strict).applies f) (c : Claim) :
    alternate f r c = actual .strict f r c := by
  change f.kind = .rateIncrease at h
  have dm (b v o : Evidence) :
      either b (either (negate v) (negate o)) = negate (both (negate b) (both v o)) := by
    cases b <;> cases v <;> cases o <;> rfl
  have eq : alt f = illegalCharge .strict f := by
    simp only [alt, illegalCharge, h, validAdjustment, adjustmentAuthority, dm]
  cases c <;> simp only [alternate, eq]
  · rfl
  · rfl
  · rfl
  · exact quantify_eq .strict f r
  · exact congrArg Option.isSome (quantify_eq .strict f r)

def original (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts) (c : Claim) :
    Output c := if applies a f then some (actual a f r c) else none

def compareTo (m : Mode) (f : ChargeFacts) (r : RemedyFacts) (c : Claim) : Output c :=
  match m with
  | .equivalent => if altDomain f then some (alternate f r c) else none
  | .domain => if r.collected = .yes then original .strict f r c else none
  | .pair | .addition | .sameId => original .existingTerm f r c

-- Check all claim routes before specializing to examples. In particular
-- two readings returning the same answer cannot stand in for one another.
theorem routes_exact (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts) (c : Claim) :
    actual a f r .classification = illegalChargeBinding.expected a f ∧
    actual a f r .defense = defenseBinding.expected a f r ∧
    actual a f r .refund = refundBinding.expected a f r ∧
    actual a f r .amount = refundFenBinding.expected a f r ∧
    actual a f r .available = (refundFenBinding.expected a f r).isSome ∧
    original a f r c = (if applies a f then some (actual a f r c) else none) ∧
    compareTo .pair f r c = original .existingTerm f r c ∧
    compareTo .addition f r c = original .existingTerm f r c ∧
    compareTo .sameId f r c = original .existingTerm f r c :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem equivalent_all (f : ChargeFacts) (r : RemedyFacts) (c : Claim) :
    compareTo .equivalent f r c = original .strict f r c := by
  have d : altDomain f = applies .strict f := by
    unfold altDomain applies
    cases f.kind <;> rfl
  simp only [compareTo, original, d]
  split
  · exact congrArg some (rewrite_eq f r ((applies_iff _ _).mp ‹_›) c)
  · rfl

theorem restricted_overlap (f : ChargeFacts) (r : RemedyFacts) (c : Claim)
    (h : r.collected = .yes) :
    compareTo .domain f r c = original .strict f r c := by
  simp only [compareTo, h, ite_true]

-- In-domain propagation uses three-valued gates. Unknown evidence is not false.
theorem transfer (a b gate : Evidence) :
    both a gate ≠ both b gate ↔
      a ≠ b ∧ (gate = .yes ∨ (gate = .unknown ∧ (a = .no ∨ b = .no))) := by
  cases a <;> cases b <;> cases gate <;> decide

theorem amount_transfer (f : ChargeFacts) (r : RemedyFacts)
    (h : (rateCandidateBinding.expected .strict).applies f) :
    original .strict f r .amount ≠ original .existingTerm f r .amount ↔
    ((refundSupport .strict f r = .yes ∧ refundSupport .existingTerm f r ≠ .yes) ∨
     (refundSupport .strict f r ≠ .yes ∧ refundSupport .existingTerm f r = .yes)) ∧
     ∃ n, r.collectedIllegalFen = some n ∧ 0 < n := by
  have gate (a b : Evidence) (m : Option Nat) :
      quantify a m ≠ quantify b m ↔
      ((a = .yes ∧ b ≠ .yes) ∨ (a ≠ .yes ∧ b = .yes)) ∧ ∃ n, m = some n ∧ 0 < n := by
    cases m with
    | none => cases a <;> cases b <;> simp [quantify]
    | some n => cases n <;> cases a <;> cases b <;> simp [quantify]
  simp only [original, (applies_iff .strict f).mpr h, (applies_iff .existingTerm f).mpr h,
    ite_true, ne_eq, Option.some.injEq]
  change refundFen .strict f r ≠ refundFen .existingTerm f r ↔ _
  rw [← quantify_eq, ← quantify_eq, gate]

theorem unpaid_reuse (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts)
    (h : (rateCandidateBinding.expected a).applies f) (hc : r.collected = .no) :
    original a f r .refund = some .no ∧ original a f r .amount = some none := by
  have e := unpaid_only_no_refund a f r hc
  simp only [original, (applies_iff a f).mpr h, ite_true, Option.some.injEq]
  change refundSupport a f r = .no ∧ refundFen a f r = none
  exact ⟨e, by simp [refundFen, e]⟩

structure Checked (m : Mode) (s : Scenario) (c : Claim) (before after : Output c) : Prop where
  left : original .strict (facts s).1 (facts s).2 c = before
  right : compareTo m (facts s).1 (facts s).2 c = after

theorem row1 : Checked .pair .paid .classification (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row2 : Checked .pair .paid .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row3 : Checked .pair .paid .amount (some (some 100)) (some none) := ⟨rfl, rfl⟩
theorem row4 : Checked .pair .paid .available (some true) (some false) := ⟨rfl, rfl⟩
theorem row5 : Checked .addition .paid .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row6 : Checked .sameId .paid .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row7 : Checked .equivalent .paid .amount (some (some 100)) (some (some 100)) := ⟨rfl, rfl⟩
theorem row8 : Checked .domain .paid .amount (some (some 100)) (some (some 100)) := ⟨rfl, rfl⟩
theorem row9 : Checked .pair .unpaid .classification (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row10 : Checked .pair .unpaid .defense (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row11 : Checked .pair .unpaid .refund (some .no) (some .no) := ⟨rfl, rfl⟩
theorem row12 : Checked .equivalent .unpaid .refund (some .no) (some .no) := ⟨rfl, rfl⟩
theorem row13 : Checked .domain .unpaid .amount (some none) none := ⟨rfl, rfl⟩
theorem row14 : Checked .pair .unknown .classification (some .unknown) (some .no) := ⟨rfl, rfl⟩
theorem row15 : Checked .pair .unknown .refund (some .unknown) (some .no) := ⟨rfl, rfl⟩
theorem row16 : Checked .pair .unknown .amount (some none) (some none) := ⟨rfl, rfl⟩
theorem row17 : Checked .pair .outside .classification none none := ⟨rfl, rfl⟩
theorem row18 : Checked .pair .absent .classification (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row19 : Checked .pair .absent .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row20 : Checked .pair .absent .amount (some none) (some none) := ⟨rfl, rfl⟩
theorem row21 : Checked .pair .zero .classification (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row22 : Checked .pair .zero .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row23 : Checked .pair .zero .amount (some none) (some none) := ⟨rfl, rfl⟩
theorem row24 : Checked .pair .cent .classification (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row25 : Checked .pair .cent .refund (some .yes) (some .no) := ⟨rfl, rfl⟩
theorem row26 : Checked .pair .cent .amount (some (some 1)) (some none) := ⟨rfl, rfl⟩

private def encode : (c : Claim) → Value c → Lean.Json
  | .amount, some n => Lean.toJson n
  | .amount, none => "unavailable"
  | .available, b => Lean.toJson b
  | .classification, e | .refund, e | .defense, e =>
    match e with
    | .yes => "yes"
    | .no => "no"
    | .unknown => "unknown"

private def render (c : Claim) : Output c → Lean.Json
  | some v => encode c v
  | none => "outside"

private def emit (m : Mode) (s : Scenario) (c : Claim) :
    String × String × List String × List Lean.Json :=
  let scenario := match s with
    | .paid => "paid" | .unpaid => "unpaid" | .unknown => "unknown"
    | .outside => "outside" | .absent => "absent" | .zero => "zero" | .cent => "cent"
  let mode := match m with
    | .pair => "pair" | .addition => "addition" | .sameId => "same_id"
    | .equivalent => "equivalent" | .domain => "domain"
  let claim := match c with
    | .classification => "classification" | .defense => "defense" | .refund => "refund"
    | .amount => "amount" | .available => "available"
  let rhs := match m with
    | .domain => "strict restricted" | .equivalent => "Fee.alt" | _ => "existingTerm"
  let (f, r) := facts s
  ("property." ++ scenario ++ "." ++ mode, claim, ["strict", rhs],
    [render c (original .strict f r c), render c (compareTo m f r c)])

def observations : List (String × String × List String × List Lean.Json) :=
  [
    emit .pair .paid .classification,
    emit .pair .paid .refund,
    emit .pair .paid .amount,
    emit .pair .paid .available,
    emit .addition .paid .refund,
    emit .sameId .paid .refund,
    emit .equivalent .paid .amount,
    emit .domain .paid .amount,
    emit .pair .unpaid .classification,
    emit .pair .unpaid .defense,
    emit .pair .unpaid .refund,
    emit .equivalent .unpaid .refund,
    emit .domain .unpaid .amount,
    emit .pair .unknown .classification,
    emit .pair .unknown .refund,
    emit .pair .unknown .amount,
    emit .pair .outside .classification,
    emit .pair .absent .classification,
    emit .pair .absent .refund,
    emit .pair .absent .amount,
    emit .pair .zero .classification,
    emit .pair .zero .refund,
    emit .pair .zero .amount,
    emit .pair .cent .classification,
    emit .pair .cent .refund,
    emit .pair .cent .amount ]

end Impact.Fee

namespace Impact.Legacy

open CnLaw.Semantics CnLaw.Semantics.LegacyAcceptance

/-- The extra labels are comparison controls, not additional statutory readings. -/
inductive Mode where
  | pair | addition | sameId | equivalent

inductive Kind where
  | accept | waive

inductive Claim where
  | statementWindow | step | retained | join

def Output : Claim → Type
  | .statementWindow => Window
  | .step => PartyStep
  | .retained => Option Bool
  | .join => Bool

/-- Research projection. Pending evidence neither retains nor excludes a party. -/
def retained : PartyStep → Option Bool
  | .exclude => some false
  | .needsEvidence => none
  | .participating | .joinAsCoPlaintiff => some true

def joinNow (s : PartyStep) : Bool := decide (s = .joinAsCoPlaintiff)

def stepAt (r : Reading) (k : Kind) (n : Nat) : PartyStep :=
  proceduralStep some r 0 (.beforeDeath (some n))
    (match k with
     | .accept => .accepted 76 none
     | .waive => .waived 76 none) 140 none false

def observe (r : Reading) (k : Kind) (n : Nat) : (c : Claim) → Output c
  | .statementWindow => assessAt some r 0 (.beforeDeath (some n)) 76 none
  | .step => stepAt r k n
  | .retained => retained (stepAt r k n)
  | .join => joinNow (stepAt r k n)

-- n is the day of learning of the death. The declaration is on day 76.
-- Check the actual calls with variables, including the missing cutoff evidence.
theorem inputs_exact (r : Reading) (n : Nat) :
    stepAt r .accept n =
      proceduralStep some r 0 (.beforeDeath (some n)) (.accepted 76 none) 140 none false ∧
    stepAt r .waive n =
      proceduralStep some r 0 (.beforeDeath (some n)) (.waived 76 none) 140 none false ∧
    (∀ k, observe r k n .statementWindow =
      assessAt some r 0 (.beforeDeath (some n)) 76 none) :=
  ⟨rfl, rfl, fun _ => rfl⟩

/-- Alternate fixed clock for the accepted-declaration control only. -/
def clock (d : Nat) : Window :=
  if d < 60 then .within else if d = 60 then .unestablished else .late

private def byWindows (statement inquiry : Window) : PartyStep :=
  match statement with
  | .within => legacyParty .timelyAcceptance inquiry false
  | .late => legacyParty .noDeclaration inquiry false
  | _ => .needsEvidence

def alt : PartyStep := byWindows (clock 76) (clock 140)

abbrev domain (n q : Nat) := n ≤ 76 ∧ (q = 120 ∨ q = 140)
def alternateDomain (n q : Nat) := (q = 140 ∨ q = 120) ∧ n < 77

theorem sameDomain (n q : Nat) : domain n q ↔ alternateDomain n q := by
  unfold domain alternateDomain
  omega

def allowed (k : Kind) (n : Nat) (c : Claim) : Mode → Prop
  | .pair => True
  | .addition | .sameId => k = .accept ∧ n = 75 ∧ c = .step
  | .equivalent => k = .accept ∧ n = 75 ∧ c = .step ∧ alternateDomain n 140

private def route (control : PartyStep) (m : Mode) (k : Kind) (n : Nat) : (c : Claim) → Output c
  | .step => match m with
    | .equivalent => control
    | _ => stepAt .draftNotice k n
  | .statementWindow => observe .draftNotice k n .statementWindow
  | .join => observe .draftNotice k n .join
  | .retained => observe .draftNotice k n .retained

def right := route alt

theorem control_route (control : PartyStep) :
    route control .equivalent .accept 75 .step = control := rfl

-- These are observations of the program at a fixed inquiry. A conservative
-- needsEvidence result does not decide the legal status of a waiver.
theorem routes_exact (r : Reading) (k : Kind) (n : Nat) (c : Claim) :
    observe r k n .step = stepAt r k n ∧
    observe r k n .retained = retained (stepAt r k n) ∧
    observe r k n .join = decide (stepAt r k n = .joinAsCoPlaintiff) ∧
    right .pair k n c = observe .draftNotice k n c ∧
    right .addition k n c = observe .draftNotice k n c ∧
    right .sameId k n c = observe .draftNotice k n c := by
  cases c <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Keep the fact and comparison mode in the type even when the answers reduce
to identical constructors. In particular day 75 cannot witness day 15. -/
structure Checked (mode : Mode) (kind : Kind) (notice : Nat) (claim : Claim)
    (before after : Output claim) : Prop where
  scope : domain notice 140
  control : allowed kind notice claim mode
  original : observe .caseDeath kind notice claim = before
  compared : right mode kind notice claim = after

theorem windowAt (n d : Nat) (h : n ≤ d) :
    assessAt some .draftNotice 0 (.beforeDeath (some n)) d none =
      if d < n + 60 then Window.within else if d = n + 60 then .unestablished else .late := by
  simp [assessAt, anchor, deadline, CivilTimeLimits.afterCutoff, Nat.not_lt.mpr h,
    Option.filter, Option.any]
  by_cases a : d < n + 60
  · simp [a]
  by_cases b : d = n + 60
  · simp [b]
  simp [a, b, show ¬ n + 60 ≤ n by omega, show n + 60 < d by omega]

-- The simplified clock is used only with a day-zero anchor and no cutoff record.
theorem clock_exact (d : Nat) :
    clock d = assessAt some .draftNotice 0 (.beforeDeath (some 0)) d none := by
  rw [windowAt 0 d (Nat.zero_le d)]
  rfl

/-- At the fixed inquiry on day 140, a timely and a late waiver both
exclude. Missing the closing-time comparison blocks this reuse on day 16. -/
theorem waiverSteps (n : Nat) (h : n ≤ 76) :
    stepAt .caseDeath .waive n = .exclude ∧
    stepAt .draftNotice .waive n = if n = 16 then .needsEvidence else .exclude := by
  refine ⟨rfl, ?_⟩
  simp only [stepAt, proceduralStep, Nat.not_lt_zero, show ¬140 < 76 by decide, ite_false,
    windowAt n 76 h, windowAt n 140 (by omega)]
  rcases Nat.lt_trichotomy n 16 with a|a|a
  · simp [show ¬76 < n + 60 by omega, show 76 ≠ n + 60 by omega,
      show ¬140 < n + 60 by omega, show 140 ≠ n + 60 by omega, show n ≠ 16 by omega,
      legacyParty]
  · subst n
    rfl
  · simp [show 76 < n + 60 by omega, show n ≠ 16 by omega, legacyParty]

theorem waiverReuse (n : Nat) (h : n ≤ 76) :
    (stepAt .draftNotice .waive n = stepAt .caseDeath .waive n ↔ n ≠ 16) ∧
    (retained (stepAt .draftNotice .waive n) = none ↔ n = 16) ∧
    (joinNow (stepAt .caseDeath .waive n) = false ∧
     joinNow (stepAt .draftNotice .waive n) = false) := by
  rw [(waiverSteps n h).1, (waiverSteps n h).2]
  by_cases e : n = 16 <;> simp [e, retained, joinNow]

theorem acceptSteps :
    stepAt .caseDeath .accept 75 = .exclude ∧ stepAt .draftNotice .accept 75 = .joinAsCoPlaintiff :=
  march_declaration.2.2.2.2

theorem row27 : Checked .pair .accept 75 .statementWindow .late .within :=
  ⟨by decide, trivial, rfl, rfl⟩

theorem row28 : Checked .pair .accept 75 .step .exclude .joinAsCoPlaintiff :=
  ⟨by decide, trivial, acceptSteps.1, acceptSteps.2⟩

theorem row29 : Checked .pair .accept 75 .retained (some false) (some true) :=
  ⟨by decide, trivial, congrArg retained acceptSteps.1, congrArg retained acceptSteps.2⟩

theorem row30 : Checked .pair .accept 75 .join false true :=
  ⟨by decide, trivial, congrArg joinNow acceptSteps.1, congrArg joinNow acceptSteps.2⟩

theorem row31 : Checked .addition .accept 75 .step .exclude .joinAsCoPlaintiff :=
  ⟨by decide, ⟨rfl, rfl, rfl⟩, acceptSteps.1, acceptSteps.2⟩

theorem row32 : Checked .sameId .accept 75 .step .exclude .joinAsCoPlaintiff :=
  ⟨by decide, ⟨rfl, rfl, rfl⟩, acceptSteps.1, acceptSteps.2⟩

theorem row33 : Checked .equivalent .accept 75 .step .exclude .exclude :=
  ⟨by decide, ⟨rfl, rfl, rfl, (sameDomain 75 140).mp (by decide)⟩, acceptSteps.1, rfl⟩

theorem row34 : Checked .pair .waive 75 .statementWindow .late .within :=
  ⟨by decide, trivial, rfl, rfl⟩

theorem row35 : Checked .pair .waive 75 .step .exclude .exclude :=
  ⟨by decide, trivial, (waiverSteps 75 (by decide)).1, (waiverSteps 75 (by decide)).2⟩

theorem row36 : Checked .pair .waive 75 .retained (some false) (some false) :=
  ⟨by decide, trivial, congrArg retained (waiverSteps 75 (by decide)).1, congrArg retained (waiverSteps 75 (by decide)).2⟩

theorem row37 : Checked .pair .waive 75 .join false false :=
  ⟨by decide, trivial, congrArg joinNow (waiverSteps 75 (by decide)).1, congrArg joinNow (waiverSteps 75 (by decide)).2⟩

theorem row38 : Checked .pair .waive 15 .statementWindow .late .late :=
  ⟨by decide, trivial, rfl, rfl⟩

theorem row39 : Checked .pair .waive 15 .step .exclude .exclude :=
  ⟨by decide, trivial, (waiverSteps 15 (by decide)).1, (waiverSteps 15 (by decide)).2⟩

theorem row40 : Checked .pair .waive 15 .retained (some false) (some false) :=
  ⟨by decide, trivial, congrArg retained (waiverSteps 15 (by decide)).1, congrArg retained (waiverSteps 15 (by decide)).2⟩

theorem row41 : Checked .pair .waive 15 .join false false :=
  ⟨by decide, trivial, congrArg joinNow (waiverSteps 15 (by decide)).1, congrArg joinNow (waiverSteps 15 (by decide)).2⟩

theorem row42 : Checked .pair .waive 16 .statementWindow .late .unestablished :=
  ⟨by decide, trivial, rfl, rfl⟩

theorem row43 : Checked .pair .waive 16 .step .exclude .needsEvidence :=
  ⟨by decide, trivial, (waiverSteps 16 (by decide)).1, (waiverSteps 16 (by decide)).2⟩

theorem row44 : Checked .pair .waive 16 .retained (some false) none :=
  ⟨by decide, trivial, congrArg retained (waiverSteps 16 (by decide)).1, congrArg retained (waiverSteps 16 (by decide)).2⟩

theorem row45 : Checked .pair .waive 16 .join false false :=
  ⟨by decide, trivial, congrArg joinNow (waiverSteps 16 (by decide)).1, congrArg joinNow (waiverSteps 16 (by decide)).2⟩

theorem row46 : Checked .pair .waive 17 .statementWindow .late .within :=
  ⟨by decide, trivial, rfl, rfl⟩

theorem row47 : Checked .pair .waive 17 .step .exclude .exclude :=
  ⟨by decide, trivial, (waiverSteps 17 (by decide)).1, (waiverSteps 17 (by decide)).2⟩

theorem row48 : Checked .pair .waive 17 .retained (some false) (some false) :=
  ⟨by decide, trivial, congrArg retained (waiverSteps 17 (by decide)).1, congrArg retained (waiverSteps 17 (by decide)).2⟩

theorem row49 : Checked .pair .waive 17 .join false false :=
  ⟨by decide, trivial, congrArg joinNow (waiverSteps 17 (by decide)).1, congrArg joinNow (waiverSteps 17 (by decide)).2⟩

private def encoded : (c : Claim) → Output c → Lean.Json
  | .statementWindow, w => .str (match w with
    | .late => "late"
    | .within => "within"
    | .beforeAnchor => "beforeAnchor"
    | .unestablished => "unestablished")
  | .step, s => .str (match s with
    | .exclude => "exclude"
    | .participating => "participating"
    | .joinAsCoPlaintiff => "joinAsCoPlaintiff"
    | .needsEvidence => "needsEvidence")
  | .retained, some b => .bool b
  | .retained, none => .str "unknown"
  | .join, b => .bool b

private def entry (m : Mode) (k : Kind) (n : Nat) (c : Claim) :
    String × String × List String × List Lean.Json :=
  let event := match k with | .accept => "accept" | .waive => "waive"
  let suffix := match m with
    | .pair => "pair"
    | .addition => "addition"
    | .sameId => "same_id"
    | .equivalent => "equivalent"
  let field := match c with
    | .statementWindow => "statementWindow"
    | .step => "step"
    | .retained => "retained"
    | .join => "join"
  let other := match m with | .equivalent => "Review.alt" | _ => "draftNotice"
  (s!"legacy.{event}.{n}.{suffix}", field, ["caseDeath", other],
    [encoded c (observe .caseDeath k n c), encoded c (right m k n c)])

def observations : List (String × String × List String × List Lean.Json) :=
  [entry .pair .accept 75 .statementWindow,
   entry .pair .accept 75 .step,
   entry .pair .accept 75 .retained,
   entry .pair .accept 75 .join,
   entry .addition .accept 75 .step,
   entry .sameId .accept 75 .step,
   entry .equivalent .accept 75 .step,
   entry .pair .waive 75 .statementWindow,
   entry .pair .waive 75 .step,
   entry .pair .waive 75 .retained,
   entry .pair .waive 75 .join,
   entry .pair .waive 15 .statementWindow,
   entry .pair .waive 15 .step,
   entry .pair .waive 15 .retained,
   entry .pair .waive 15 .join,
   entry .pair .waive 16 .statementWindow,
   entry .pair .waive 16 .step,
   entry .pair .waive 16 .retained,
   entry .pair .waive 16 .join,
   entry .pair .waive 17 .statementWindow,
   entry .pair .waive 17 .step,
   entry .pair .waive 17 .retained,
   entry .pair .waive 17 .join]

end Impact.Legacy

namespace Impact
-- Independent expected judgments. Do not recover these from the theorem types.
private def feeTargets : List Prop :=
  [Fee.Checked .pair .paid .classification (some .yes) (some .no),
   Fee.Checked .pair .paid .refund (some .yes) (some .no),
   Fee.Checked .pair .paid .amount (some (some 100)) (some none),
   Fee.Checked .pair .paid .available (some true) (some false),
   Fee.Checked .addition .paid .refund (some .yes) (some .no),
   Fee.Checked .sameId .paid .refund (some .yes) (some .no),
   Fee.Checked .equivalent .paid .amount (some (some 100)) (some (some 100)),
   Fee.Checked .domain .paid .amount (some (some 100)) (some (some 100)),
   Fee.Checked .pair .unpaid .classification (some .yes) (some .no),
   Fee.Checked .pair .unpaid .defense (some .yes) (some .no),
   Fee.Checked .pair .unpaid .refund (some .no) (some .no),
   Fee.Checked .equivalent .unpaid .refund (some .no) (some .no),
   Fee.Checked .domain .unpaid .amount (some none) none,
   Fee.Checked .pair .unknown .classification (some .unknown) (some .no),
   Fee.Checked .pair .unknown .refund (some .unknown) (some .no),
   Fee.Checked .pair .unknown .amount (some none) (some none),
   Fee.Checked .pair .outside .classification none none,
   Fee.Checked .pair .absent .classification (some .yes) (some .no),
   Fee.Checked .pair .absent .refund (some .yes) (some .no),
   Fee.Checked .pair .absent .amount (some none) (some none),
   Fee.Checked .pair .zero .classification (some .yes) (some .no),
   Fee.Checked .pair .zero .refund (some .yes) (some .no),
   Fee.Checked .pair .zero .amount (some none) (some none),
   Fee.Checked .pair .cent .classification (some .yes) (some .no),
   Fee.Checked .pair .cent .refund (some .yes) (some .no),
   Fee.Checked .pair .cent .amount (some (some 1)) (some none)]

private def legacyTargets : List Prop :=
  [Legacy.Checked .pair .accept 75 .statementWindow .late .within,
   Legacy.Checked .pair .accept 75 .step .exclude .joinAsCoPlaintiff,
   Legacy.Checked .pair .accept 75 .retained (some false) (some true),
   Legacy.Checked .pair .accept 75 .join false true,
   Legacy.Checked .addition .accept 75 .step .exclude .joinAsCoPlaintiff,
   Legacy.Checked .sameId .accept 75 .step .exclude .joinAsCoPlaintiff,
   Legacy.Checked .equivalent .accept 75 .step .exclude .exclude,
   Legacy.Checked .pair .waive 75 .statementWindow .late .within,
   Legacy.Checked .pair .waive 75 .step .exclude .exclude,
   Legacy.Checked .pair .waive 75 .retained (some false) (some false),
   Legacy.Checked .pair .waive 75 .join false false,
   Legacy.Checked .pair .waive 15 .statementWindow .late .late,
   Legacy.Checked .pair .waive 15 .step .exclude .exclude,
   Legacy.Checked .pair .waive 15 .retained (some false) (some false),
   Legacy.Checked .pair .waive 15 .join false false,
   Legacy.Checked .pair .waive 16 .statementWindow .late .unestablished,
   Legacy.Checked .pair .waive 16 .step .exclude .needsEvidence,
   Legacy.Checked .pair .waive 16 .retained (some false) none,
   Legacy.Checked .pair .waive 16 .join false false,
   Legacy.Checked .pair .waive 17 .statementWindow .late .within,
   Legacy.Checked .pair .waive 17 .step .exclude .exclude,
   Legacy.Checked .pair .waive 17 .retained (some false) (some false),
   Legacy.Checked .pair .waive 17 .join false false]

end Impact

namespace Impact

open Lean

private def proofAxioms (proof : Name) : CoreM (Array String) := do
  let used ← collectAxioms proof
  for ax in used do
    unless #[``propext, ``Classical.choice, ``Quot.sound].contains ax do
      throwError "unexpected axiom in {proof}: {ax}"
  return used.map Name.toString

-- Both 76 and 140 reduce to .late. Compare the actual application before
-- reduction so swapping the declaration and inquiry cannot pass by evaluation.
private def checkClocks : CoreM Unit := do
  let .defnInfo route ← getConstInfo ``Legacy.right | throwError "expected comparison route"
  unless route.value.cleanupAnnotations == mkApp (mkConst ``Legacy.route) (mkConst ``Legacy.alt) do
    throwError "wrong alternate control"
  let .defnInfo alt ← getConstInfo ``Legacy.alt | throwError "expected alternate clock"
  let readDay (day : Nat) := mkApp (mkConst ``Legacy.clock) (mkNatLit day)
  let expected := mkApp2 (mkConst ``Legacy.byWindows) (readDay 76) (readDay 140)
  unless alt.value.cleanupAnnotations == expected do
    throwError "wrong clock inputs: expected {expected}, got {alt.value}"

-- Do not normalize the inputs: two different days can give the same answer.
private def validate (ns : Name) (first : Nat) (specification : Name)
    (observations : List (String × String × List String × List Json)) : MetaM (Array Json) := do
  let .defnInfo spec ← getConstInfo specification | throwError "missing targets"
  let mut goals := spec.value.cleanupAnnotations
  let mut rows := #[]
  for (id, claim, direction, values) in observations, i in [first:first + observations.length] do
    unless goals.isAppOfArity ``List.cons 3 do
      throwError "missing target for {id} / {claim}"
    let args := goals.getAppArgs
    let goal := args[1]!
    goals := args[2]!
    let proof := ns.str s!"row{i}"
    let .thmInfo thm ← getConstInfo proof | throwError "expected theorem {proof}"
    unless thm.type.cleanupAnnotations == goal do
      throwError "wrong target for {proof}: expected {goal}, got {thm.type}"
    let axs ← proofAxioms proof
    let target := (← Meta.ppExpr thm.type).pretty 240
    rows := rows.push (Json.mkObj [
      ("id", toJson id), ("claim", toJson claim), ("direction", toJson direction),
      ("values", toJson values), ("proof", toJson proof.toString),
      ("target", toJson target), ("axioms", toJson axs)])
  unless goals.isAppOf ``List.nil do throwError "missing observations for {ns}"
  return rows

namespace Fee
open CnLaw.Semantics.PropertyOvercharge CnLaw.LawSource

-- The control changes only the contract finding. It never enters observations.
def contractFacts : ChargeFacts := { (facts .paid).1 with contractBreach := .yes }

-- D4's six grounds, restricted to paid rate increases with a refund request.
-- A positive amount alone cannot recover the successful grounds.
def grounds (a : AdjustmentReading) (f : ChargeFacts) (r : RemedyFacts) : List String :=
  let gate := both r.collected r.refundRequested
  let tests : List (String × Evidence) := [
    ("contract", f.contractBreach), ("law", f.lawBreach),
    ("regulation", f.regulationBreach), ("departmental", f.departmentalRuleBreach),
    ("other", negate f.otherAdjustmentRequirements),
    ("authority", negate (adjustmentAuthorityBinding.expected a f))]
  if f.kind = .rateIncrease then
    (tests.filter fun t => decide (both t.2 gate = .yes)).map Prod.fst
  else []

theorem contractControl :
    original .strict contractFacts (facts .paid).2 .amount = some (some 100) ∧
    original .existingTerm contractFacts (facts .paid).2 .amount = some (some 100) ∧
    grounds .strict contractFacts (facts .paid).2 = ["contract", "authority"] ∧
    grounds .existingTerm contractFacts (facts .paid).2 = ["contract"] :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem linkExact :
    Checked .pair .paid .amount (some (some 100)) (some none) ∧
    contractFacts = ⟨.rateIncrease, .yes, .no, .no, .no, .no, .yes, .yes⟩ ∧
    grounds .strict (facts .paid).1 (facts .paid).2 = ["authority"] ∧
    grounds .existingTerm (facts .paid).1 (facts .paid).2 = [] ∧
    (rateCandidateBinding.expected .strict).id = "property-rate-strict" ∧
    (rateCandidateBinding.expected .existingTerm).id = "property-rate-existing-term" :=
  ⟨row3, rfl, rfl, rfl, rfl, rfl⟩

-- Pin the source route through the actual models. This does not certify
-- registration, edition uniqueness, adoption or legal review.
theorem sourceRoute (a : AdjustmentReading) :
    (rateCandidateBinding.expected a).provisionId = "property_service_interp:2" ∧
    rateCandidateBinding.reading.source = art2DefenseSource ∧
    adjustmentAuthorityBinding.reading = rateCandidateBinding.reading ∧
    illegalChargeBinding.reading.source = art2DefenseSource ∧
    refundFenBinding.reading = refundBinding.reading ∧
    refundFenBinding.reading.source = art2RefundSource ∧
    (refundFenBinding.reading.supporting.map fun s => s.source) =
      [art2DefenseSource, art278MajorSource, art278VotingSource] ∧
    (rateCandidateBinding.reading.supporting.map fun s => s.source) =
      [art278MajorSource, art278VotingSource] ∧
    refundFenBinding.expected = refundFen ∧ refundBinding.expected = refundSupport ∧
    illegalChargeBinding.expected = illegalCharge ∧
    adjustmentAuthorityBinding.expected = adjustmentAuthority ∧
    rateCandidateBinding.expected = rateCandidate :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

private def sourceJson (decl : Name) (s : SourceText) : Json :=
  let p := s.provision
  let (status, law) := match p.law with
    | .registered key => ("registered", key)
    | .pending key _ => ("pending", key)
  let article := match p.article with
    | .ordinary n => toJson n
    | _ => Json.null
  Json.mkObj [("decl", toJson decl.toString), ("status", toJson status),
    ("law", toJson law), ("version", toJson p.edition), ("article", article),
    ("part", toJson p.paragraph), ("quotation", toJson s.quotation)]

private def sideJson (f : ChargeFacts) (r : RemedyFacts) (a : AdjustmentReading) : Json :=
  let reading := match a with | .strict => "strict" | .existingTerm => "existingTerm"
  Json.mkObj [("reading", toJson reading),
    ("candidate", toJson (rateCandidateBinding.expected a).id),
    ("applies", toJson (applies a f)),
    ("refund", render .refund (original a f r .refund)),
    ("amount", render .amount (original a f r .amount)),
    ("reasons", toJson (grounds a f r))]

private def caseJson (row : Json) (f : ChargeFacts) (r : RemedyFacts) : Json :=
  let ev := encode .refund
  let kind : Json := if f.kind = .rateIncrease then "rateIncrease" else .null
  let charge := Json.arr #[kind, ev f.contractBreach, ev f.lawBreach, ev f.regulationBreach,
    ev f.departmentalRuleBreach, ev f.collectiveDecision, ev f.otherAdjustmentRequirements,
    ev f.existingTermImplementation]
  let remedy := Json.arr #[ev r.unpaidDemand, ev r.illegalChargeDefenseRaised,
    ev r.collected, ev r.refundRequested, toJson r.collectedIllegalFen]
  ((row.setObjVal! "charge" charge).setObjVal! "remedy" remedy).setObjVal! "sides"
    (.arr #[sideJson f r .strict, sideJson f r .existingTerm])

-- Compare unreduced applications. In the control both readings give 100,
-- so even a kernel proof of the displayed numbers cannot identify the reading.
private def controlTarget : Prop :=
    original .strict contractFacts (facts .paid).2 .amount = some (some 100) ∧
    original .existingTerm contractFacts (facts .paid).2 .amount = some (some 100) ∧
    grounds .strict contractFacts (facts .paid).2 = ["contract", "authority"] ∧
    grounds .existingTerm contractFacts (facts .paid).2 = ["contract"]

private def audit (proof : Name) : MetaM Json := do
  let .thmInfo thm ← getConstInfo proof | throwError "expected theorem {proof}"
  let target := (← Meta.ppExpr thm.type).pretty 240
  return Json.mkObj [("proof", toJson proof.toString), ("target", toJson target),
    ("axioms", toJson (← proofAxioms proof))]

private def link (paid : Json) : MetaM Json := do
  let .defnInfo spec ← getConstInfo ``controlTarget | throwError "missing control target"
  let .thmInfo thm ← getConstInfo ``contractControl | throwError "missing control proof"
  unless thm.type.cleanupAnnotations == spec.value.cleanupAnnotations do
    throwError "wrong target for contractControl: expected {spec.value}, got {thm.type}"
  let row ← audit ``row3
  for key in ["proof", "target", "axioms"] do
    unless (paid.getObjVal? key).toOption == (row.getObjVal? key).toOption do
      throwError "wrong paid amount {key}"
  let control ← audit ``contractControl
  let extra := (control.setObjVal! "id" "property.contract.control").setObjVal! "claim" "amount"
  let bindings := [``rateCandidateBinding, ``adjustmentAuthorityBinding, ``illegalChargeBinding,
    ``refundBinding, ``refundFenBinding]
  let sources := #[sourceJson ``art2RefundSource art2RefundSource,
    sourceJson ``art2DefenseSource art2DefenseSource,
    sourceJson ``art278MajorSource art278MajorSource,
    sourceJson ``art278VotingSource art278VotingSource]
  let audits ← [``linkExact, ``sourceRoute, ``facts_exact, ``routes_exact, ``applies_iff].mapM audit
  let .ok id := paid.getObjVal? "id" | throwError "missing paid id"
  let .ok claim := paid.getObjVal? "claim" | throwError "missing paid claim"
  unless id == Json.str "property.paid.pair" && claim == Json.str "amount" do
    throwError "wrong paid amount key"
  let first := (row.setObjVal! "id" id).setObjVal! "claim" claim
  return Json.mkObj [("sources", .arr sources), ("bindings", toJson (bindings.map Name.toString)),
    ("audits", toJson audits), ("cases", .arr #[
      caseJson first (facts .paid).1 (facts .paid).2,
      caseJson extra contractFacts (facts .paid).2])]

end Fee

-- Invoke from the reporting driver so inventory imports only declarations.
def emitImpact : Lean.Elab.Term.TermElabM Unit := do
  checkClocks
  for thm in [
      ``Impact.Fee.facts_exact,
      ``Impact.Fee.routes_exact,
      ``Impact.Legacy.routes_exact,
      ``Impact.Legacy.inputs_exact,
      ``Impact.Fee.applies_iff,
      ``Impact.Fee.quantify_eq,
      ``Impact.Fee.rewrite_eq,
      ``Impact.Fee.equivalent_all,
      ``Impact.Fee.restricted_overlap,
      ``Impact.Fee.transfer,
      ``Impact.Fee.amount_transfer,
      ``Impact.Fee.unpaid_reuse,
      ``Impact.Legacy.control_route,
      ``Impact.Legacy.clock_exact,
      ``Impact.Legacy.sameDomain,
      ``Impact.Legacy.windowAt,
      ``Impact.Legacy.waiverSteps,
      ``Impact.Legacy.waiverReuse,
      ``Impact.Legacy.acceptSteps] do
    discard <| proofAxioms thm
  let fees ← validate `Impact.Fee 1 ``feeTargets Fee.observations
  let legacies ← validate `Impact.Legacy 27 ``legacyTargets Legacy.observations
  unless fees.size == 26 && legacies.size == 23 do throwError "incomplete impact set"
  let linked ← Fee.link fees[2]!
  for row in fees ++ legacies do IO.println ("IMPACT " ++ row.compress)
  IO.println ("FEE_LINK " ++ linked.compress)

end Impact
