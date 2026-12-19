import CnLaw.Kernel.Basic
import CnLaw.Kernel.TemporalValidity
import CnLaw.Kernel.TextPosition

/-!
# CnLaw.Kernel.Organization — Generic Temporal Organization, Territory & Authority Kernel

This module provides law-agnostic kernel primitives for:
1. Three-valued epistemic facts (`FactStatus`) so unverified facts and matters requiring
   competent-authority adjudication never collapse to booleans;
2. Temporal territory identities (`TerritoryId`), geographic boundary versions (`BoundaryId`),
   external division codes (`TerritoryCode`), affiliations, dated territorial relations
   (`TerritoryRelation`), historical code retirement, and four-valued territorial anchoring
   (`TerritoryAnchor`) across fixed historical boundaries, dynamic divisions, functional zones,
   and reference-execution areas;
3. Temporal organization identities (`OrgId`), extensible types (`OrgType`), hierarchies,
   dated relations (`OrgRelation`), functions, and lifecycle events;
4. Abstract authority and delegation evaluation distinguishing inherent competence,
   substantive-law statutory authority, specific delegation, entrustment, explicit delegation
   chains (`DelegationLink`), and prohibited redelegation, with strong Kleene dominance of
   definite denials and conflicts;
5. Regional / temporary adjustment or suspension of statutory provisions (`TempAdjustment`),
   strictly matching target provision, matter, and schedule before consulting territory archives
   so unrelated territory conflicts never pollute unrelated queries, separating nationwide text
   validity (`TemporalValidity.ValidityStatus`) from case applicability (`CaseApplicability`),
   and refusing to presume post-expiry continuation or restoration without an explicit decision;
6. A verified bridge from organizational authority grants to `TemporalValidity.BoundaryException`
   enforcing grant-ID, target-scope, exception-kind, matter, territory, delegation-chain,
   interval-containment, and actual query-date binding.

Concrete Chinese statutory organs, organic-law classifications, administrative division code
rules, and legislative authorizations belong in versioned modules under `CnLaw/Semantics/`,
never hardcoded here.
-/

namespace CnLaw.Organization

open CnLaw.TemporalValidity

/-! ## 1. Three-Valued Epistemic Logic -/

/-- Three-valued truth status for factual or legal conditions.
`undetermined` preserves unverified facts and matters awaiting competent-authority ruling
instead of forcing a premature boolean assumption. -/
inductive FactStatus where
  | established
  | negated
  | undetermined
  deriving DecidableEq, Repr, Inhabited

namespace FactStatus

def ofBool : Bool → FactStatus
  | true => .established
  | false => .negated

/-- Strong Kleene conjunction: `negated` dominates `undetermined`. -/
def and : FactStatus → FactStatus → FactStatus
  | .negated, _ => .negated
  | _, .negated => .negated
  | .established, .established => .established
  | _, _ => .undetermined

/-- Strong Kleene disjunction: `established` dominates `undetermined`. -/
def or : FactStatus → FactStatus → FactStatus
  | .established, _ => .established
  | _, .established => .established
  | .negated, .negated => .negated
  | _, _ => .undetermined

/-- Strong Kleene negation. -/
def not : FactStatus → FactStatus
  | .established => .negated
  | .negated => .established
  | .undetermined => .undetermined

def all : List FactStatus → FactStatus
  | [] => .established
  | x :: xs => and x (all xs)

/-- Strong Kleene n-ary disjunction: `established` dominates `undetermined`. -/
def any : List FactStatus → FactStatus
  | [] => .negated
  | x :: xs => or x (any xs)

/-- An established conjunct supplies no additional factual evidence or restriction. -/
theorem established_and (a : FactStatus) : and .established a = a := by
  cases a <;> rfl

theorem and_established (a : FactStatus) : and a .established = a := by
  cases a <;> rfl

theorem negated_and (a : FactStatus) : and .negated a = .negated := by
  cases a <;> rfl

theorem and_negated (a : FactStatus) : and a .negated = .negated := by
  cases a <;> rfl

theorem negated_or (a : FactStatus) : or .negated a = a := by
  cases a <;> rfl

theorem or_negated (a : FactStatus) : or a .negated = a := by
  cases a <;> rfl

theorem established_or (a : FactStatus) : or .established a = .established := by
  cases a <;> rfl

theorem or_established (a : FactStatus) : or a .established = .established := by
  cases a <;> rfl

theorem not_not (a : FactStatus) : a.not.not = a := by
  cases a <;> rfl

theorem ofBool_eq_established_iff (b : Bool) :
    ofBool b = .established ↔ b = true := by
  cases b <;> decide

theorem ofBool_eq_negated_iff (b : Bool) :
    ofBool b = .negated ↔ b = false := by
  cases b <;> decide

theorem ofBool_ne_undetermined (b : Bool) :
    ofBool b ≠ .undetermined := by
  cases b <;> decide

theorem not_eq_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

theorem not_eq_negated_iff (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

theorem not_eq_undetermined_iff (a : FactStatus) :
    a.not = .undetermined ↔ a = .undetermined := by
  cases a <;> decide

theorem and_eq_established_iff (a b : FactStatus) :
    and a b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

theorem and_eq_negated_iff (a b : FactStatus) :
    and a b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

theorem and_eq_undetermined_iff (a b : FactStatus) :
    and a b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .negated) ∨ (a ≠ .negated ∧ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem and_undetermined_not_established (a : FactStatus) :
    and a .undetermined ≠ .established ∧ and .undetermined a ≠ .established := by
  cases a <;> decide

theorem or_eq_established_iff (a b : FactStatus) :
    or a b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

theorem or_eq_negated_iff (a b : FactStatus) :
    or a b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

theorem or_eq_undetermined_iff (a b : FactStatus) :
    or a b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .established) ∨ (a ≠ .established ∧ b = .undetermined) := by
  cases a <;> cases b <;> decide

theorem all_eq_established_iff : ∀ (xs : List FactStatus),
    all xs = .established ↔ ∀ x ∈ xs, x = .established
  | [] => by simp [all]
  | x :: xs => by
    simp only [all, and_eq_established_iff, List.mem_cons, forall_eq_or_imp]
    rw [all_eq_established_iff xs]

theorem all_eq_negated_iff : ∀ (xs : List FactStatus),
    all xs = .negated ↔ ∃ x ∈ xs, x = .negated
  | [] => by simp [all]
  | x :: xs => by
    simp only [all, and_eq_negated_iff, List.mem_cons, exists_eq_or_imp]
    rw [all_eq_negated_iff xs]

theorem all_eq_undetermined_iff (xs : List FactStatus) :
    all xs = .undetermined ↔
      (∀ x ∈ xs, x ≠ .negated) ∧ ∃ x ∈ xs, x = .undetermined := by
  induction xs with
  | nil => simp [all]
  | cons x xs ih =>
    simp only [all, and_eq_undetermined_iff, Ne, List.mem_cons, forall_eq_or_imp, exists_eq_or_imp,
      all_eq_negated_iff]
    rw [ih]
    cases x <;> constructor
    · intro h
      rcases h with ⟨h1, _⟩ | ⟨_, h2, h3⟩
      · cases h1
      · exact ⟨⟨by decide, h2⟩, Or.inr h3⟩
    · intro h
      rcases h with ⟨⟨_, h2⟩, h3 | h4⟩
      · cases h3
      · exact Or.inr ⟨by decide, h2, h4⟩
    · intro h
      rcases h with ⟨h1, _⟩ | ⟨h2, _⟩
      · cases h1
      · exact (h2 rfl).elim
    · intro h
      exact (h.1.1 rfl).elim
    · intro h
      rcases h with ⟨_, hno⟩ | ⟨_, h2, _⟩
      · exact ⟨⟨by decide, fun y hy hneg => hno ⟨y, hy, hneg⟩⟩, Or.inl rfl⟩
      · exact ⟨⟨by decide, h2⟩, Or.inl rfl⟩
    · intro h
      exact Or.inl ⟨rfl, fun ⟨y, hy, hneg⟩ => h.1.2 y hy hneg⟩

theorem any_eq_established_iff : ∀ (xs : List FactStatus),
    any xs = .established ↔ ∃ x ∈ xs, x = .established
  | [] => by simp [any]
  | x :: xs => by
    simp only [any, or_eq_established_iff, List.mem_cons, exists_eq_or_imp]
    rw [any_eq_established_iff xs]

theorem any_eq_negated_iff : ∀ (xs : List FactStatus),
    any xs = .negated ↔ ∀ x ∈ xs, x = .negated
  | [] => by simp [any]
  | x :: xs => by
    simp only [any, or_eq_negated_iff, List.mem_cons, forall_eq_or_imp]
    rw [any_eq_negated_iff xs]

theorem any_eq_undetermined_iff (xs : List FactStatus) :
    any xs = .undetermined ↔
      (∀ x ∈ xs, x ≠ .established) ∧ ∃ x ∈ xs, x = .undetermined := by
  induction xs with
  | nil => simp [any]
  | cons x xs ih =>
    simp only [any, or_eq_undetermined_iff, Ne, List.mem_cons, forall_eq_or_imp, exists_eq_or_imp,
      any_eq_established_iff]
    rw [ih]
    cases x <;> constructor
    · intro h
      rcases h with ⟨h1, _⟩ | ⟨h2, _⟩
      · cases h1
      · exact (h2 rfl).elim
    · intro h
      exact (h.1.1 rfl).elim
    · intro h
      rcases h with ⟨h1, _⟩ | ⟨_, h2, h3⟩
      · cases h1
      · exact ⟨⟨by decide, h2⟩, Or.inr h3⟩
    · intro h
      rcases h with ⟨⟨_, h2⟩, h3 | h4⟩
      · cases h3
      · exact Or.inr ⟨by decide, h2, h4⟩
    · intro h
      rcases h with ⟨_, hno⟩ | ⟨_, h2, _⟩
      · exact ⟨⟨by decide, fun y hy hest => hno ⟨y, hy, hest⟩⟩, Or.inl rfl⟩
      · exact ⟨⟨by decide, h2⟩, Or.inl rfl⟩
    · intro h
      exact Or.inl ⟨rfl, fun ⟨y, hy, hest⟩ => h.1.2 y hy hest⟩

/-- Three-valued exhaustiveness: a `FactStatus` is `undetermined` iff neither `established` nor `negated`. -/
theorem eq_undetermined_iff_not_established_and_not_negated (s : FactStatus) :
    s = .undetermined ↔ s ≠ .established ∧ s ≠ .negated := by
  cases s <;> decide

/-- Derives the `undetermined` characterization automatically from `established` and `negated` characterizations. -/
theorem eq_undetermined_iff_of_established_negated {s : FactStatus} {P Q : Prop}
    (hEst : s = .established ↔ P) (hNeg : s = .negated ↔ Q) :
    s = .undetermined ↔ ¬ P ∧ ¬ Q := by
  simp only [eq_undetermined_iff_not_established_and_not_negated, Ne, hEst, hNeg]

/-- Two `FactStatus` values are equal iff they agree on both `established` and `negated`
(proving only `established` leaves `negated` and `undetermined` indistinguishable). -/
theorem eq_iff_established_and_negated (a b : FactStatus) :
    a = b ↔ (a = .established ↔ b = .established) ∧ (a = .negated ↔ b = .negated) := by
  cases a <;> cases b <;> decide

end FactStatus

/-! ## 2. Half-Open Interval Helpers -/

/-- Whether a half-open interval `[begins, stop)` is well-formed (`begins < stop` or open-ended). -/
def intervalValid (begins : Day) (ending : Option Day) : Bool :=
  match ending with
  | some stop => decide (begins < stop)
  | none => true

/-- Whether day `d` falls inside half-open interval `[begins, stop)`. -/
def intervalContains (begins : Day) (ending : Option Day) (d : Day) : Bool :=
  decide (begins ≤ d) &&
    match ending with
    | some stop => decide (d < stop)
    | none => true

/-- Whether two half-open intervals `[b₁, e₁)` and `[b₂, e₂)` have non-empty intersection. -/
def intervalsOverlap (b₁ : Day) (e₁ : Option Day) (b₂ : Day) (e₂ : Option Day) : Bool :=
  (match e₁ with | none => true | some s₁ => decide (b₂ < s₁)) &&
  (match e₂ with | none => true | some s₂ => decide (b₁ < s₂))

/-- Whether `[b₁, e₁)` is a subset of `[b₂, e₂)` (for well-formed intervals). -/
def intervalContainedIn (b₁ : Day) (e₁ : Option Day) (b₂ : Day) (e₂ : Option Day) : Bool :=
  decide (b₂ ≤ b₁) &&
    match e₂, e₁ with
    | none, _ => true
    | some _, none => false
    | some s₂, some s₁ => decide (s₁ ≤ s₂)

theorem intervalContains_end_excluded (begins stop : Day) :
    intervalContains begins (some stop) stop = false := by
  simp [intervalContains]

theorem intervalsOverlap_adjacent_false (b₁ m : Day) (e₂ : Option Day) :
    intervalsOverlap b₁ (some m) m e₂ = false := by
  simp [intervalsOverlap]

theorem intervalsOverlap_of_common_day {b₁ b₂ d : Day} {e₁ e₂ : Option Day}
    (h₁ : intervalContains b₁ e₁ d = true) (h₂ : intervalContains b₂ e₂ d = true) :
    intervalsOverlap b₁ e₁ b₂ e₂ = true := by
  unfold intervalContains at h₁ h₂
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h₁ h₂
  unfold intervalsOverlap
  simp only [Bool.and_eq_true]
  constructor
  · cases e₁ with
    | none => rfl
    | some s₁ =>
      simp only [decide_eq_true_eq] at h₁ ⊢
      exact Nat.lt_of_le_of_lt h₂.1 h₁.2
  · cases e₂ with
    | none => rfl
    | some s₂ =>
      simp only [decide_eq_true_eq] at h₂ ⊢
      exact Nat.lt_of_le_of_lt h₁.1 h₂.2

private def hasPairwiseOverlap (ivs : List (Day × Option Day)) : Bool :=
  match ivs with
  | [] => false
  | (b, e) :: rest =>
    rest.any (fun (b', e') => intervalsOverlap b e b' e') || hasPairwiseOverlap rest

/-! ## 3. Temporal Territory, Boundary, Affiliation, Relations & Code Model -/

/-- Stable logical identity of an administrative division or functional zone,
distinct from mutable names, codes, affiliations, and geographic boundaries. -/
structure TerritoryId where
  key : String
  deriving DecidableEq, Repr, Inhabited

/-- Versioned geographic boundary identity (changing a boundary need not change a code,
and reusing or retaining a code does not imply an unchanged boundary). -/
structure BoundaryId where
  key : String
  deriving DecidableEq, Repr, Inhabited

/-- External coding-scheme identifier attached to a territory (for example a national
division code standard). A code is metadata only and never itself a legal source
establishing a division or conferring authority. -/
structure TerritoryCode where
  scheme : String
  code : String
  deriving DecidableEq, Repr, Inhabited

/-- Lifecycle and restructuring events for a territory entity. -/
inductive TerritoryEventKind where
  | established
  | renamed
  | boundaryChanged
  | affiliationChanged
  | merged
  | split
  | dissolved
  deriving DecidableEq, Repr, Inhabited

/-- One dated state slice `[begins, ending)` of a territory's identity, name, kind,
affiliation (`parent`), and geographic boundary (`boundary`). -/
structure TerritoryRecord where
  territory : TerritoryId
  name : String
  kind : String
  parent : Option TerritoryId
  boundary : BoundaryId
  begins : Day
  ending : Option (Day × TerritoryEventKind)
  successor : Option TerritoryId := none
  basisRef : String
  deriving DecidableEq, Repr

namespace TerritoryRecord

def endDay (r : TerritoryRecord) : Option Day :=
  r.ending.map Prod.fst

def validInterval (r : TerritoryRecord) : Bool :=
  intervalValid r.begins r.endDay

def activeOn (r : TerritoryRecord) (d : Day) : Bool :=
  intervalContains r.begins r.endDay d

end TerritoryRecord

/-- Result of resolving a territory entity on calendar day `d`. -/
inductive TerritoryLookup where
  | notYetEstablished
  | active (rec : TerritoryRecord)
  | ended (reason : TerritoryEventKind) (rec : TerritoryRecord)
  | unknown
  | conflict
  deriving DecidableEq, Repr

private def latestEndedTerritory : List TerritoryRecord → Option (Day × TerritoryEventKind × TerritoryRecord)
  | [] => none
  | r :: rs =>
    let rest := latestEndedTerritory rs
    match r.ending with
    | some (stop, reason) =>
      match rest with
      | none => some (stop, reason, r)
      | some (bestStop, bestReason, bestRec) =>
        if bestStop ≤ stop then some (stop, reason, r) else some (bestStop, bestReason, bestRec)
    | none => rest

/-- Resolve the state of `tid` on day `d`.
Validates interval well-formedness and non-overlap across the full timeline of `tid`. -/
def resolveTerritoryAt (records : List TerritoryRecord) (tid : TerritoryId) (d : Day) :
    TerritoryLookup :=
  let matching := records.filter (fun r => r.territory == tid)
  if matching.isEmpty then
    .unknown
  else if !(matching.all TerritoryRecord.validInterval) then
    .conflict
  else if hasPairwiseOverlap (matching.map (fun r => (r.begins, r.endDay))) then
    .conflict
  else
    match matching.filter (fun r => r.activeOn d) with
    | [r] => .active r
    | _ :: _ :: _ => .conflict
    | [] =>
      let endedBefore := matching.filter (fun r =>
        match r.ending with
        | some (stop, _) => decide (stop ≤ d)
        | none => false)
      match latestEndedTerritory endedBefore with
      | some (_, reason, rec) => .ended reason rec
      | none => .notYetEstablished

/-- Kind of dated spatial or statutory relationship between two territories
(for example, a functional zone located in a host county, or a host county designated
as a statutory reference-execution area for a pilot zone). -/
inductive TerritoryRelationKind where
  | locatedIn
  | referenceExecutionFor
  | successorOf
  | custom (label : String)
  deriving DecidableEq, Repr, Inhabited

/-- A dated territorial relationship `[begins, ending)` backed by an explicit `basisRef`. -/
structure TerritoryRelation where
  subject : TerritoryId
  relation : TerritoryRelationKind
  object : TerritoryId
  begins : Day
  ending : Option Day
  basisRef : String
  deriving DecidableEq, Repr

namespace TerritoryRelation

def validInterval (r : TerritoryRelation) : Bool :=
  intervalValid r.begins r.ending

def activeOn (r : TerritoryRelation) (d : Day) : Bool :=
  r.validInterval && intervalContains r.begins r.ending d

end TerritoryRelation

/-- One dated binding `[begins, ending)` between an external `TerritoryCode` and a `TerritoryId`.
Retired codes remain in the archive so historical lookups stay reproducible.
A record marked `retired = true` MUST have a finite `ending` date. -/
structure TerritoryCodeRecord where
  territory : TerritoryId
  code : TerritoryCode
  begins : Day
  ending : Option Day
  retired : Bool := false
  basisRef : String
  deriving DecidableEq, Repr

namespace TerritoryCodeRecord

/-- Well-formedness: `[begins, ending)` is valid AND a retired record must carry a finite end day. -/
def validInterval (r : TerritoryCodeRecord) : Bool :=
  intervalValid r.begins r.ending && (!r.retired || r.ending.isSome)

def activeOn (r : TerritoryCodeRecord) (d : Day) : Bool :=
  intervalContains r.begins r.ending d

end TerritoryCodeRecord

/-- Result of looking up an external territory code on calendar day `d`.
Distinguishes formally `retired` codes from otherwise `ended` code bindings. -/
inductive CodeLookup where
  | notYetIssued
  | active (rec : TerritoryCodeRecord)
  | retired (rec : TerritoryCodeRecord)
  | ended (rec : TerritoryCodeRecord)
  | unknown
  | conflict
  deriving DecidableEq, Repr

private def latestEndedCode : List TerritoryCodeRecord → Option (Day × TerritoryCodeRecord)
  | [] => none
  | r :: rs =>
    let rest := latestEndedCode rs
    match r.ending with
    | some stop =>
      match rest with
      | none => some (stop, r)
      | some (bestStop, bestRec) =>
        if bestStop ≤ stop then some (stop, r) else some (bestStop, bestRec)
    | none => rest

/-- Resolve an external territory code on day `d`.
Preserves retired historical codes instead of erasing or overwriting them, distinguishes
retired vs. non-retired ended bindings, and detects malformed or overlapping assignments
as `.conflict`. -/
def resolveCodeAt (records : List TerritoryCodeRecord) (code : TerritoryCode) (d : Day) :
    CodeLookup :=
  let matching := records.filter (fun r => r.code == code)
  if matching.isEmpty then
    .unknown
  else if !(matching.all TerritoryCodeRecord.validInterval) then
    .conflict
  else if hasPairwiseOverlap (matching.map (fun r => (r.begins, r.ending))) then
    .conflict
  else
    match matching.filter (fun r => r.activeOn d) with
    | [r] => .active r
    | _ :: _ :: _ => .conflict
    | [] =>
      let endedBefore := matching.filter (fun r =>
        match r.ending with
        | some stop => decide (stop ≤ d)
        | none => false)
      match latestEndedCode endedBefore with
      | some (_, rec) => if rec.retired then .retired rec else .ended rec
      | none => .notYetIssued

/-- Audit predicate checking that all code records are well-formed and that NO retired code
(whether retired before or after `ruleEffectiveDay`) is reissued on or after both its
retirement date `stop` and `ruleEffectiveDay`.
Pre-cutover continuations (`r'.begins < ruleEffectiveDay`) remain grandfathered under
transitional rules, whereas any post-cutover reuse of any retired code returns `false`. -/
def noRetiredCodeReuseSince (records : List TerritoryCodeRecord) (ruleEffectiveDay : Day) : Bool :=
  records.all TerritoryCodeRecord.validInterval &&
  records.all (fun r =>
    if r.retired then
      match r.ending with
      | some stop =>
        !(records.any (fun r' =>
          r'.code == r.code && decide (stop ≤ r'.begins) && decide (ruleEffectiveDay ≤ r'.begins)))
      | none => false
    else
      true)

/-- How a norm or authorization designates its territorial scope:
- `fixedHistorical`: pins a specific historical geographic boundary even if divisions later change;
- `dynamicDivision`: tracks an administrative division's active boundary as of the query date;
- `functionalZone`: designates an enumerated functional zone (e.g., pilot free trade zone);
- `referenceArea`: designates a reference-execution area associated with a host division
  backed by an explicit `TerritoryRelation.referenceExecutionFor` relation. -/
inductive TerritoryRefMode where
  | fixedHistorical (territory : TerritoryId) (boundary : BoundaryId)
  | dynamicDivision (territory : TerritoryId)
  | functionalZone (zone : TerritoryId)
  | referenceArea (zone : TerritoryId) (hostDivision : TerritoryId)
  deriving DecidableEq, Repr

/-- Four-valued anchoring status of a `TerritoryRefMode` against a territory archive,
explicitly preserving archive `.conflict` instead of masking it as `.unanchored`. -/
inductive TerritoryAnchor where
  | anchored
  | unanchored
  | undetermined
  | conflict
  deriving DecidableEq, Repr, Inhabited

namespace TerritoryAnchor

/-- Conjunction for compound references (e.g. `referenceArea` needing zone, host, and relation):
`conflict` dominates all; `unanchored` dominates `undetermined` and `anchored`. -/
def and : TerritoryAnchor → TerritoryAnchor → TerritoryAnchor
  | .conflict, _ => .conflict
  | _, .conflict => .conflict
  | .unanchored, _ => .unanchored
  | _, .unanchored => .unanchored
  | .anchored, .anchored => .anchored
  | _, _ => .undetermined

/-- Disjunction across alternative reference areas:
`conflict` dominates all; `anchored` dominates `undetermined` and `unanchored`. -/
def or : TerritoryAnchor → TerritoryAnchor → TerritoryAnchor
  | .conflict, _ => .conflict
  | _, .conflict => .conflict
  | .anchored, _ => .anchored
  | _, .anchored => .anchored
  | .unanchored, .unanchored => .unanchored
  | _, _ => .undetermined

def toFactStatus : TerritoryAnchor → FactStatus
  | .anchored => .established
  | .unanchored => .negated
  | .undetermined => .undetermined
  | .conflict => .undetermined

end TerritoryAnchor

/-- Resolve a dated territorial relation `(subj, kind, obj)` on day `d`,
propagating `.conflict` on malformed or overlapping relation records. -/
def resolveTerritoryRelationAt (rels : List TerritoryRelation) (subj : TerritoryId)
    (kind : TerritoryRelationKind) (obj : TerritoryId) (d : Day) : TerritoryAnchor :=
  let matching := rels.filter (fun r =>
    r.subject == subj && r.relation == kind && r.object == obj)
  if matching.isEmpty then
    .unanchored
  else if !(matching.all TerritoryRelation.validInterval) then
    .conflict
  else if hasPairwiseOverlap (matching.map (fun r => (r.begins, r.ending))) then
    .conflict
  else if matching.any (fun r => r.activeOn d) then
    .anchored
  else
    .unanchored

/-- Verify whether a `TerritoryRefMode` is anchored in the recorded territory archive and
territorial relation archive on day `d`:
- `.fixedHistorical tid bid`: anchored iff `tid`'s timeline is valid & non-overlapping and
  records boundary `bid` with `r.begins ≤ d` (survives post-dissolution, never anchors before creation);
- `.dynamicDivision` / `.functionalZone`: requires `.active` on `d`, propagating `.conflict` and `.unknown`;
- `.referenceArea zid host`: requires BOTH `zid` and `host` to be `.active` on `d` AND an
  explicit active `TerritoryRelation` `(host, .referenceExecutionFor, zid)` on `d` (preventing
  unlinked active divisions from claiming reference-execution status). -/
def territoryRefAnchored (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (ref : TerritoryRefMode) (d : Day) : TerritoryAnchor :=
  match ref with
  | .fixedHistorical tid bid =>
    let matching := territories.filter (fun r => r.territory == tid)
    if matching.isEmpty then
      .undetermined
    else if !(matching.all TerritoryRecord.validInterval) ||
        hasPairwiseOverlap (matching.map (fun r => (r.begins, r.endDay))) then
      .conflict
    else if matching.any (fun r => r.boundary == bid && decide (r.begins ≤ d)) then
      .anchored
    else
      .unanchored
  | .dynamicDivision tid =>
    match resolveTerritoryAt territories tid d with
    | .active _ => .anchored
    | .unknown => .undetermined
    | .conflict => .conflict
    | .notYetEstablished | .ended _ _ => .unanchored
  | .functionalZone zid =>
    match resolveTerritoryAt territories zid d with
    | .active _ => .anchored
    | .unknown => .undetermined
    | .conflict => .conflict
    | .notYetEstablished | .ended _ _ => .unanchored
  | .referenceArea zid host =>
    let zoneAnchor := match resolveTerritoryAt territories zid d with
      | .active _ => TerritoryAnchor.anchored
      | .unknown => .undetermined
      | .conflict => .conflict
      | .notYetEstablished | .ended _ _ => .unanchored
    let hostAnchor := match resolveTerritoryAt territories host d with
      | .active _ => TerritoryAnchor.anchored
      | .unknown => .undetermined
      | .conflict => .conflict
      | .notYetEstablished | .ended _ _ => .unanchored
    let relAnchor := resolveTerritoryRelationAt terrRels host .referenceExecutionFor zid d
    TerritoryAnchor.and (TerritoryAnchor.and zoneAnchor hostAnchor) relAnchor

/-! ## 4. Temporal Organization Identity, Types, Lifecycle & Relations -/

/-- Stable logical identity of an organization, independent of mutable name,
statutory classification, subordination, or transferred functions. -/
structure OrgId where
  key : String
  deriving DecidableEq, Repr, Inhabited

/-- Extensible classification tag for an organization's statutory status
(defined by versioned semantic modules rather than a closed kernel enum). -/
structure OrgType where
  key : String
  deriving DecidableEq, Repr, Inhabited

/-- An organization reference may identify an actual named institution or a
statutory category. A category is never a concrete institutional identity. -/
inductive OrgRef where
  | organization (identity : OrgId)
  | organizationType (category : OrgType)
  | unidentified
  deriving DecidableEq, Repr, Inhabited

/-- Lifecycle and institutional-reform events for an organization. -/
inductive OrgEventKind where
  | established
  | renamed
  | reclassified
  | merged
  | split
  | functionsTransferred
  | dissolved
  deriving DecidableEq, Repr, Inhabited

/-- One dated state slice `[begins, ending)` of an organization's name, statutory type,
superior organ, jurisdictional territory, and recorded functions. -/
structure OrgRecord where
  org : OrgId
  name : String
  orgType : OrgType
  superior : Option OrgId
  territory : TerritoryId
  functions : List String
  begins : Day
  ending : Option (Day × OrgEventKind)
  successor : Option OrgId := none
  basisRef : String
  deriving DecidableEq, Repr

namespace OrgRecord

def endDay (r : OrgRecord) : Option Day :=
  r.ending.map Prod.fst

def validInterval (r : OrgRecord) : Bool :=
  intervalValid r.begins r.endDay

def activeOn (r : OrgRecord) (d : Day) : Bool :=
  intervalContains r.begins r.endDay d

end OrgRecord

/-- Result of resolving an organization's legal status on calendar day `d`. -/
inductive OrgLookup where
  | notYetEstablished
  | active (rec : OrgRecord)
  | ended (reason : OrgEventKind) (rec : OrgRecord)
  | unknown
  | conflict
  deriving DecidableEq, Repr

private def latestEndedOrg : List OrgRecord → Option (Day × OrgEventKind × OrgRecord)
  | [] => none
  | r :: rs =>
    let rest := latestEndedOrg rs
    match r.ending with
    | some (stop, reason) =>
      match rest with
      | none => some (stop, reason, r)
      | some (bestStop, bestReason, bestRec) =>
        if bestStop ≤ stop then some (stop, reason, r) else some (bestStop, bestReason, bestRec)
    | none => rest

/-- Resolve the statutory identity and state of `org` on day `d`.
Validates interval well-formedness and non-overlap across the full timeline of `org`. -/
def resolveOrgAt (records : List OrgRecord) (org : OrgId) (d : Day) : OrgLookup :=
  let matching := records.filter (fun r => r.org == org)
  if matching.isEmpty then
    .unknown
  else if !(matching.all OrgRecord.validInterval) then
    .conflict
  else if hasPairwiseOverlap (matching.map (fun r => (r.begins, r.endDay))) then
    .conflict
  else
    match matching.filter (fun r => r.activeOn d) with
    | [r] => .active r
    | _ :: _ :: _ => .conflict
    | [] =>
      let endedBefore := matching.filter (fun r =>
        match r.ending with
        | some (stop, _) => decide (stop ≤ d)
        | none => false)
      match latestEndedOrg endedBefore with
      | some (_, reason, rec) => .ended reason rec
      | none => .notYetEstablished

/-- Kind of dated organizational relationship (superior/subordinate, membership,
supervision, lineage, or custom versioned relation). -/
inductive OrgRelationKind where
  | superiorOf
  | constituentMemberOf
  | supervises
  | successorOf
  | custom (label : String)
  deriving DecidableEq, Repr, Inhabited

/-- A dated organizational relationship `[begins, ending)` between two `OrgId`s. -/
structure OrgRelation where
  subject : OrgId
  relation : OrgRelationKind
  object : OrgId
  begins : Day
  ending : Option Day
  basisRef : String
  deriving DecidableEq, Repr

namespace OrgRelation

def validInterval (r : OrgRelation) : Bool :=
  intervalValid r.begins r.ending

def activeOn (r : OrgRelation) (d : Day) : Bool :=
  r.validInterval && intervalContains r.begins r.ending d

end OrgRelation

/-- Whether `(subject, kind, object)` holds as an active relation on day `d`,
validating that the matching relation timeline is well-formed and non-overlapping. -/
def hasActiveRelationAt (rels : List OrgRelation) (subj : OrgId)
    (kind : OrgRelationKind) (obj : OrgId) (d : Day) : Bool :=
  let matching := rels.filter (fun r =>
    r.subject == subj && r.relation == kind && r.object == obj)
  matching.all OrgRelation.validInterval &&
  !(hasPairwiseOverlap (matching.map (fun r => (r.begins, r.ending)))) &&
  matching.any (fun r => r.activeOn d)

/-! ## 5. Authority, Delegation Chains, Entrustment & No-Redelegation -/

/-- Legal source of an organization's authority. -/
inductive AuthoritySource where
  | inherent
  | statutorySubstantive
  | specificDelegation
  | entrustment
  deriving DecidableEq, Repr, Inhabited

/-- Traceable reference to the versioned legal source backing an authority grant. -/
structure AuthorityBasisRef where
  sourceKind : String
  title : String
  provision : Option ProvisionAddr := none
  citation : String
  deriving DecidableEq, Repr, Inhabited

/-- Explicit link in a delegation or sub-entrustment chain authorizing `delegatee` to act
on `matter` under `grantId` during `[begins, ending)`.
Mere `OrgType` eligibility of an actor never implies authorization without a valid chain. -/
structure DelegationLink where
  grantId : String
  delegator : OrgId
  delegatee : OrgId
  matter : String
  begins : Day
  ending : Option Day
  basisRef : String
  deriving DecidableEq, Repr

namespace DelegationLink

def validInterval (l : DelegationLink) : Bool :=
  intervalValid l.begins l.ending

def activeOn (l : DelegationLink) (d : Day) : Bool :=
  l.validInterval && intervalContains l.begins l.ending d

end DelegationLink

/-- Atomic binding of an authorized subject `matter`, boundary-exception measure type (`kind`),
enclosing `ancestorScope`, and narrowed `targetScope`. Prevents cross-statute forgery,
unbound `ancestorScope` escalation, and cross-pairing across matters, provisions, or exception kinds. -/
structure AuthorizedExceptionScope where
  matter : String
  kind : BoundaryExceptionKind
  ancestorScope : ValidityScope
  targetScope : ValidityScope
  deriving DecidableEq, Repr

/-- A bounded authority grant or statutory competence entry.
- `allowedGranteeTypes`: supplied by versioned legal semantics (empty imposes no type filter;
  non-empty requires the grantee's — and any delegated actor's — active `orgType` on the query
  day to be a member).
- `authorizedExceptions`: optional atomic list of `(matter, kind, ancestorScope, targetScope)`
  4-tuples used by `resolveProvisionWithOrgCerts` / `verifyBoundaryExceptionAt` so a grant can
  certify ONLY its exact authorized matter, provision, ancestor scope, and exception direction.
- For `specificDelegation`, redelegation is categorically prohibited regardless of
  `redelegationAllowed`. Even when `redelegationAllowed = true` on a non-delegation grant,
  a distinct `actor ≠ grantee` MUST be connected to `grantee` by an active `DelegationLink` chain. -/
structure AuthorityGrant where
  grantId : String
  source : AuthoritySource
  grantor : Option OrgId
  grantee : OrgId
  allowedGranteeTypes : List OrgType
  matters : List String
  territory : TerritoryRefMode
  begins : Day
  ending : Option (Day × EndReason)
  redelegationAllowed : Bool := false
  authorizedExceptions : List AuthorizedExceptionScope := []
  basis : AuthorityBasisRef
  deriving DecidableEq, Repr

/-- Uniquely resolve an `AuthorityGrant` by `grantId` from a verified grant archive.
Returns `none` if `grantId` is absent OR duplicated (fail-closed against conflicting grant IDs). -/
def resolveGrantById (grants : List AuthorityGrant) (grantId : String) : Option AuthorityGrant :=
  match grants.filter (fun g => g.grantId == grantId) with
  | [g] => some g
  | _ => none

namespace AuthorityGrant

def endDay (g : AuthorityGrant) : Option Day :=
  g.ending.map Prod.fst

def validInterval (g : AuthorityGrant) : Bool :=
  intervalValid g.begins g.endDay

def activeOn (g : AuthorityGrant) (d : Day) : Bool :=
  intervalContains g.begins g.endDay d

end AuthorityGrant

/-- Single-hop check for a `DelegationLink`: matches `grant.grantId` and `matter`,
has a valid interval contained inside `grant`'s interval and covering `d`, `delegator` is
active on BOTH `l.begins` (issuance) and `d` (exercise), and `delegatee` is active on `d`
meeting `allowedGranteeTypes`. -/
def DelegationLink.validStep (orgs : List OrgRecord) (grant : AuthorityGrant)
    (matter : String) (d : Day) (l : DelegationLink) : Bool :=
  (l.grantId == grant.grantId) &&
  (l.matter == matter) &&
  l.activeOn d &&
  intervalContainedIn l.begins l.ending grant.begins grant.endDay &&
  (match resolveOrgAt orgs l.delegator l.begins with | .active _ => true | _ => false) &&
  (match resolveOrgAt orgs l.delegator d with | .active _ => true | _ => false) &&
  (match resolveOrgAt orgs l.delegatee d with
    | .active rec =>
      grant.allowedGranteeTypes.isEmpty || grant.allowedGranteeTypes.contains rec.orgType
    | _ => false)

private def dedupOrgIds : List OrgId → List OrgId
  | [] => []
  | x :: xs =>
    let rest := dedupOrgIds xs
    if rest.contains x then rest else x :: rest

private def reachDelegatee : Nat → List DelegationLink → List OrgId → List OrgId → OrgId → Bool
  | 0, _, _, _, _ => false
  | fuel + 1, validLinks, visited, frontier, target =>
    let rawNexts := (validLinks.filter (fun l => frontier.contains l.delegator)).map DelegationLink.delegatee
    if rawNexts.contains target then true
    else
      let nexts := dedupOrgIds (rawNexts.filter (fun o => !visited.contains o))
      if nexts.isEmpty then false
      else reachDelegatee fuel validLinks (visited ++ nexts) nexts target

/-- Whether there exists a valid non-empty delegation chain from `grant.grantee` to `actor`
for `matter` on day `d` using only active, grant-scoped `DelegationLink` hops. -/
def hasDelegationChain (links : List DelegationLink) (orgs : List OrgRecord)
    (grant : AuthorityGrant) (actor : OrgId) (matter : String) (d : Day) : Bool :=
  let validLinks := links.filter (DelegationLink.validStep orgs grant matter d)
  reachDelegatee validLinks.length validLinks [grant.grantee] [grant.grantee] actor

/-- Input describing a concrete attempt to exercise authority on calendar day `d`.
All factual/legal predicates that may remain unverified are modeled with `FactStatus`. -/
structure AuthorityRequest where
  actor : OrgId
  matter : String
  day : Day
  inTerritory : FactStatus
  conditionsMet : FactStatus
  excludedByException : FactStatus
  requiresCompetentAdjudication : Bool := false
  deriving DecidableEq, Repr

/-- Explicit legal reason why an authority exercise is denied. -/
inductive DenialReason where
  | invalidGrantInterval
  | missingGrantorForDelegation
  | grantorNotActive
  | granteeNotActive
  | actorNotActive
  | prohibitedRedelegation
  | missingDelegationChain
  | ineligibleOrgType
  | outsideMatterScope
  | outsideTerritory
  | beforeGrantEffective
  | grantEnded (reason : EndReason)
  | statutoryExclusionApplies
  | exerciseConditionFailed
  deriving DecidableEq, Repr

/-- Explicit epistemic or institutional reason why an authority exercise stays undetermined. -/
inductive UndeterminedReason where
  | orgTimelineUnknown (org : OrgId)
  | territoryMembershipUndetermined
  | exerciseConditionUndetermined
  | exceptionStatusUndetermined
  | requiresCompetentAdjudication
  | postExpiryDispositionUnrecorded
  deriving DecidableEq, Repr

/-- Result of evaluating whether `req.actor` is authorized under `grant` on `req.day`. -/
inductive AuthorityDecision where
  | authorized (grant : AuthorityGrant) (granteeState : OrgRecord)
  | denied (reason : DenialReason)
  | undetermined (reason : UndeterminedReason)
  | conflict
  deriving DecidableEq, Repr

/-- Definite-blocker check for a recorded `grantor` on both `grantBegins` (issuance) and `day`
(exercise): returns `some .conflict` or `some (.denied .grantorNotActive)` on definite failure,
deferring `.unknown` until after all definite blockers are checked. -/
private def checkGrantorDefinite (orgs : List OrgRecord) (grantor : Option OrgId)
    (grantBegins day : Day) : Option AuthorityDecision :=
  match grantor with
  | none => none
  | some gId =>
    match resolveOrgAt orgs gId grantBegins, resolveOrgAt orgs gId day with
    | .conflict, _ | _, .conflict => some .conflict
    | .notYetEstablished, _ | .ended _ _, _
    | _, .notYetEstablished | _, .ended _ _ => some (.denied .grantorNotActive)
    | _, _ => none

/-- Definite-blocker check for a distinct `actor` on `day` (checked BEFORE returning
`undetermined` for an unknown `grantee` so strong Kleene dominance holds). -/
private def checkActorDefinite (orgs : List OrgRecord) (grant : AuthorityGrant)
    (actor : OrgId) (day : Day) : Option AuthorityDecision :=
  if actor == grant.grantee then none
  else match resolveOrgAt orgs actor day with
    | .conflict => some .conflict
    | .notYetEstablished | .ended _ _ => some (.denied .actorNotActive)
    | .unknown => none
    | .active actorRec =>
      if !grant.allowedGranteeTypes.isEmpty &&
          !grant.allowedGranteeTypes.contains actorRec.orgType then
        some (.denied .ineligibleOrgType)
      else
        none

private theorem checkGrantorDefinite_not_authorized {orgs : List OrgRecord}
    {grantor : Option OrgId} {b d : Day} {g : AuthorityGrant} {rec : OrgRecord} :
    checkGrantorDefinite orgs grantor b d ≠ some (.authorized g rec) := by
  unfold checkGrantorDefinite
  cases grantor with
  | none => simp
  | some gId =>
    cases h1 : resolveOrgAt orgs gId b <;> cases h2 : resolveOrgAt orgs gId d <;> simp [h1, h2]

private theorem checkActorDefinite_not_authorized {orgs : List OrgRecord}
    {grant : AuthorityGrant} {actor : OrgId} {d : Day} {g : AuthorityGrant} {rec : OrgRecord} :
    checkActorDefinite orgs grant actor d ≠ some (.authorized g rec) := by
  unfold checkActorDefinite
  cases h : (actor == grant.grantee) with
  | true => simp
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte]
    cases hr : resolveOrgAt orgs actor d with
    | active actorRec =>
      by_cases hb : (!grant.allowedGranteeTypes.isEmpty &&
          !grant.allowedGranteeTypes.contains actorRec.orgType) = true <;> simp
    | _ => simp

/-- Evaluate an authority request against an organization archive, optional explicit
delegation links, and grant.
Definite legal blockers (`denied` and `conflict`) are checked before returning
`undetermined` (strictly preserving strong Kleene dominance).
When `req.actor ≠ grant.grantee` on a grant where `redelegationAllowed = true`
(and `source ≠ .specificDelegation`), an active `DelegationLink` chain from
`grant.grantee` to `req.actor` MUST exist; mere `OrgType` eligibility never suffices. -/
def evaluateAuthority (orgs : List OrgRecord) (grant : AuthorityGrant)
    (req : AuthorityRequest) (delegations : List DelegationLink := []) : AuthorityDecision :=
  -- 1. Grant interval well-formedness & temporal bounds
  if !grant.validInterval then
    .denied .invalidGrantInterval
  else if req.day < grant.begins then
    .denied .beforeGrantEffective
  else
    match grant.ending with
    | some (stop, reason) =>
      if stop ≤ req.day then .denied (.grantEnded reason)
      else evaluateAuthorityInWindow orgs grant req delegations
    | none => evaluateAuthorityInWindow orgs grant req delegations
where
  evaluateAuthorityInWindow (orgs : List OrgRecord) (grant : AuthorityGrant)
      (req : AuthorityRequest) (delegations : List DelegationLink) : AuthorityDecision :=
    -- 2. Grantor requirement for delegation / entrustment
    let grantorRequired := match grant.source with
      | .specificDelegation | .entrustment => true
      | .inherent | .statutorySubstantive => false
    if grantorRequired && grant.grantor.isNone then
      .denied .missingGrantorForDelegation
    -- 3. Redelegation guard (strictly prohibited for specificDelegation; default-off otherwise)
    else if req.actor != grant.grantee &&
        (grant.source == .specificDelegation || !grant.redelegationAllowed) then
      .denied .prohibitedRedelegation
    -- 4. Subject-matter scope
    else if !grant.matters.contains req.matter then
      .denied .outsideMatterScope
    -- 5. Definite factual/statutory blockers (strong Kleene dominance)
    else if req.inTerritory == .negated then
      .denied .outsideTerritory
    else if req.excludedByException == .established then
      .denied .statutoryExclusionApplies
    else if req.conditionsMet == .negated then
      .denied .exerciseConditionFailed
    else
      -- 6. Definite grantor blockers on both `grant.begins` and `req.day`
      match checkGrantorDefinite orgs grant.grantor grant.begins req.day with
      | some d => d
      | none =>
        -- 7. Definite actor blockers (checked before any `.unknown` return!)
        match checkActorDefinite orgs grant req.actor req.day with
        | some d => d
        | none =>
          -- 8. Resolve grantee on query day
          match resolveOrgAt orgs grant.grantee req.day with
          | .conflict => .conflict
          | .notYetEstablished | .ended _ _ => .denied .granteeNotActive
          | .unknown => .undetermined (.orgTimelineUnknown grant.grantee)
          | .active granteeRec =>
            -- 9. Check grantee's statutory orgType on query day
            if !grant.allowedGranteeTypes.isEmpty &&
                !grant.allowedGranteeTypes.contains granteeRec.orgType then
              .denied .ineligibleOrgType
            else
              -- 10. Propagate unknown distinct actor timeline, or verify explicit delegation chain
              if req.actor != grant.grantee &&
                  resolveOrgAt orgs req.actor req.day == .unknown then
                .undetermined (.orgTimelineUnknown req.actor)
              else if req.actor != grant.grantee &&
                  !hasDelegationChain delegations orgs grant req.actor req.matter req.day then
                .denied .missingDelegationChain
              else
                -- 11. Propagate unknown grantor timeline (at `grant.begins` or `req.day`)
                match grant.grantor with
                | some gId =>
                  if resolveOrgAt orgs gId grant.begins == .unknown ||
                      resolveOrgAt orgs gId req.day == .unknown then
                    .undetermined (.orgTimelineUnknown gId)
                  else
                    finalizeTriState grant granteeRec req
                | none => finalizeTriState grant granteeRec req
  finalizeTriState (grant : AuthorityGrant) (granteeRec : OrgRecord)
      (req : AuthorityRequest) : AuthorityDecision :=
    if req.inTerritory == .undetermined then
      .undetermined .territoryMembershipUndetermined
    else if req.excludedByException == .undetermined then
      .undetermined .exceptionStatusUndetermined
    else if req.conditionsMet == .undetermined then
      .undetermined .exerciseConditionUndetermined
    else if req.requiresCompetentAdjudication then
      .undetermined .requiresCompetentAdjudication
    else
      .authorized grant granteeRec

/-- Evaluate authority with territory-archive and territory-relation anchoring enforced.
An archive `.conflict` on `grant.territory` propagates `.conflict` directly instead of
collapsing to `.denied .outsideTerritory`. -/
def evaluateAuthorityWithTerritories (orgs : List OrgRecord)
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (grant : AuthorityGrant) (req : AuthorityRequest)
    (delegations : List DelegationLink := []) : AuthorityDecision :=
  match territoryRefAnchored territories terrRels grant.territory req.day with
  | .conflict => .conflict
  | anchor =>
    let anchoredTerr := FactStatus.and anchor.toFactStatus req.inTerritory
    evaluateAuthority orgs grant { req with inTerritory := anchoredTerr } delegations

/-! ## 6. Regional / Temporary Adjustment or Suspension of Statutory Provisions -/

/-- Whether a temporary pilot decision adjusts or suspends a statutory provision. -/
inductive AdjustmentKind where
  | adjust
  | suspend
  deriving DecidableEq, Repr, Inhabited

/-- Recorded follow-up legal disposition after a temporary adjustment period expires.
`noneRecorded` strictly forbids presuming either automatic extension or silent restoration. -/
inductive PostExpiryDisposition where
  | noneRecorded
  | amended (effectiveDay : Day) (basisRef : String)
  | extended (newEndDay : Day) (basisRef : String)
  | restored (effectiveDay : Day) (basisRef : String)
  deriving DecidableEq, Repr, Inhabited

/-- A regional, time-bounded temporary adjustment or suspension decision
(modeling patterns such as PRC Legislation Law Art. 13 [2015] / Art. 16 [2023]
without hardcoding PRC organs). -/
structure TempAdjustment where
  adjustmentId : String
  targetScope : ValidityScope
  kind : AdjustmentKind
  grantor : OrgId
  grantee : OrgId
  allowedGrantorTypes : List OrgType
  allowedGranteeTypes : List OrgType
  territory : TerritoryRefMode
  referenceTerritories : List TerritoryRefMode := []
  matters : List String
  begins : Day
  ending : Day
  adjustmentContent : String
  basis : AuthorityBasisRef
  postExpiry : PostExpiryDisposition := .noneRecorded
  deriving DecidableEq, Repr

namespace TempAdjustment

def validSchedule (adj : TempAdjustment) : Bool :=
  decide (adj.begins < adj.ending) &&
    match adj.postExpiry with
    | .noneRecorded => true
    | .extended newEnd _ => decide (adj.ending < newEnd)
    | .amended eff _ => decide (adj.ending ≤ eff)
    | .restored eff _ => decide (adj.ending ≤ eff)

end TempAdjustment

/-- Case-specific membership and applicability status bound to ONE concrete
reference-execution territory `ref`. Pairing `ref`, `inArea`, and `ruleApplicable`
ensures that a case in an unanchored area can NEVER borrow another area's relation basis. -/
structure ReferenceAreaCase where
  ref : TerritoryRefMode
  inArea : FactStatus
  ruleApplicable : FactStatus
  deriving DecidableEq, Repr

/-- Case-specific spatial, temporal, and subject-matter context for evaluating whether a
temporarily adjusted/suspended provision applies to a particular case. -/
structure CaseContext where
  day : Day
  matter : String
  inPrimaryTerritory : FactStatus
  referenceCases : List ReferenceAreaCase := []
  deriving DecidableEq, Repr

/-- Applicability of a provision to a concrete case, strictly separated from nationwide
text validity (`TemporalValidity.ValidityStatus`). -/
inductive CaseApplicability where
  | textNotInForce (textStatus : ValidityStatus)
  | textValidityUnknown (reason : UnknownReason)
  | textValidityConflict
  | inForceUnmodified
  | temporarilyAdjusted (adj : TempAdjustment) (viaReferenceArea : Bool)
  | temporarilySuspended (adj : TempAdjustment) (viaReferenceArea : Bool)
  | supersededBySubsequentAmendment (adj : TempAdjustment) (basisRef : String)
  | postExpiryUndetermined (adj : TempAdjustment)
  | undetermined (reason : UndeterminedReason)
  | conflict
  deriving DecidableEq, Repr

private def adjustmentEffect (adj : TempAdjustment) (viaRef : Bool) : CaseApplicability :=
  match adj.kind with
  | .adjust => .temporarilyAdjusted adj viaRef
  | .suspend => .temporarilySuspended adj viaRef

/-- Verify grantor and grantee institutional validity at `adj.begins` (issuance/commencement). -/
private def checkAdjustmentCreationAuth (orgs : List OrgRecord) (adj : TempAdjustment) :
    Option CaseApplicability :=
  match resolveOrgAt orgs adj.grantor adj.begins with
  | .conflict | .notYetEstablished | .ended _ _ => some .conflict
  | .unknown => some (.undetermined (.orgTimelineUnknown adj.grantor))
  | .active grantorRec =>
    if !adj.allowedGrantorTypes.isEmpty &&
        !adj.allowedGrantorTypes.contains grantorRec.orgType then
      some .conflict
    else
      match resolveOrgAt orgs adj.grantee adj.begins with
      | .conflict | .notYetEstablished | .ended _ _ => some .conflict
      | .unknown => some (.undetermined (.orgTimelineUnknown adj.grantee))
      | .active granteeRec =>
        if !adj.allowedGranteeTypes.isEmpty &&
            !adj.allowedGranteeTypes.contains granteeRec.orgType then
          some .conflict
        else
          none

/-- Verify grantee institutional liveness on an active pilot exercise day `day`
(invoked ONLY while the temporary adjustment is actively operating, never after restoration). -/
private def checkAdjustmentActiveGrantee (orgs : List OrgRecord) (adj : TempAdjustment)
    (day : Day) : Option CaseApplicability :=
  match resolveOrgAt orgs adj.grantee day with
  | .conflict | .notYetEstablished | .ended _ _ => some .conflict
  | .unknown => some (.undetermined (.orgTimelineUnknown adj.grantee))
  | .active granteeRec =>
    if !adj.allowedGranteeTypes.isEmpty &&
        !adj.allowedGranteeTypes.contains granteeRec.orgType then
      some .conflict
    else
      none

/-- Detect contradictory duplicate `ReferenceAreaCase` entries for the same reference area
listed in `adjRefs`. Two entries for the same listed `rc.ref` with differing `inArea` or
`ruleApplicable` are contradictory and fail closed to `.conflict` rather than silently
collapsing via `FactStatus.or`. -/
def hasConflictingRefCases (adjRefs : List TerritoryRefMode)
    (cases : List ReferenceAreaCase) : Bool :=
  cases.any (fun rc₁ =>
    adjRefs.contains rc₁.ref &&
    cases.any (fun rc₂ =>
      rc₁.ref == rc₂.ref &&
      (rc₁.inArea != rc₂.inArea || rc₁.ruleApplicable != rc₂.ruleApplicable)))

/-- Combine per-reference-area case facts listed in `adj.referenceTerritories`.
Entries whose `rc.ref` is NOT in `adj.referenceTerritories` are ignored (`.negated`). -/
def referenceCasesEngaged (adjRefs : List TerritoryRefMode)
    (cases : List ReferenceAreaCase) : FactStatus :=
  cases.foldl (fun acc rc =>
    if adjRefs.contains rc.ref then
      FactStatus.or acc (FactStatus.and rc.inArea rc.ruleApplicable)
    else
      acc) .negated

/-- Evaluate case applicability of a provision under a single `TempAdjustment` given
the nationwide text validity `textAnswer` resolved for `(cid, art, path, ctx.day)`.
Regional suspension or adjustment NEVER mutates `textAnswer`:
- Outside territory or before `adj.begins` → `.inForceUnmodified`;
- Contradictory duplicate `ReferenceAreaCase` entries for a listed reference area → `.conflict`;
- After explicit restoration (`postExpiry = .restored eff` with `eff ≤ ctx.day`) → `.inForceUnmodified`
  regardless of whether pilot-zone membership is unknown or whether the former pilot grantee later dissolved;
- After expiry with `postExpiry = .noneRecorded` inside an affected territory → `.postExpiryUndetermined`
  (never presumes continued suspension or silent restoration). -/
def evaluateAdjustmentApplicability (textAnswer : ValidityAnswer)
    (orgs : List OrgRecord) (adj : TempAdjustment) (cid : String) (art : ArticleId)
    (path : StructuralPath) (ctx : CaseContext) : CaseApplicability :=
  match textAnswer with
  | .unknown r => .textValidityUnknown r
  | .conflict => .textValidityConflict
  | .determined st _ =>
    if st != .inForce then
      .textNotInForce st
    else if !(adj.targetScope.covers cid art path) || !(adj.matters.contains ctx.matter) then
      .inForceUnmodified
    else if !adj.validSchedule then
      .conflict
    else if ctx.day < adj.begins then
      .inForceUnmodified
    else if hasConflictingRefCases adj.referenceTerritories ctx.referenceCases then
      .conflict
    else
      let refEngaged : FactStatus := referenceCasesEngaged adj.referenceTerritories ctx.referenceCases
      let anyTerritory : FactStatus := FactStatus.or ctx.inPrimaryTerritory refEngaged
      match anyTerritory with
      | .negated => .inForceUnmodified
      | _ =>
        -- Verify issuance authority at `adj.begins`
        match checkAdjustmentCreationAuth orgs adj with
        | some err => err
        | none =>
          if ctx.day < adj.ending then
            -- Actively within initial pilot window: grantee must be active on `ctx.day`
            match checkAdjustmentActiveGrantee orgs adj ctx.day with
            | some err => err
            | none =>
              match anyTerritory with
              | .undetermined => .undetermined .territoryMembershipUndetermined
              | .negated => .inForceUnmodified
              | .established =>
                let viaRef := ctx.inPrimaryTerritory != .established
                adjustmentEffect adj viaRef
          else
            -- On or after initial expiry `adj.ending`
            match adj.postExpiry with
            | .restored eff _ =>
              if eff ≤ ctx.day then
                -- Restored everywhere (both inside and outside former pilot zone)
                .inForceUnmodified
              else
                match anyTerritory with
                | .undetermined => .undetermined .territoryMembershipUndetermined
                | .negated => .inForceUnmodified
                | .established => .postExpiryUndetermined adj
            | .extended newEnd _ =>
              if ctx.day < newEnd then
                match checkAdjustmentActiveGrantee orgs adj ctx.day with
                | some err => err
                | none =>
                  match anyTerritory with
                  | .undetermined => .undetermined .territoryMembershipUndetermined
                  | .negated => .inForceUnmodified
                  | .established =>
                    let viaRef := ctx.inPrimaryTerritory != .established
                    adjustmentEffect adj viaRef
              else
                match anyTerritory with
                | .undetermined => .undetermined .territoryMembershipUndetermined
                | .negated => .inForceUnmodified
                | .established => .postExpiryUndetermined adj
            | .amended eff basisRef =>
              match anyTerritory with
              | .undetermined => .undetermined .territoryMembershipUndetermined
              | .negated => .inForceUnmodified
              | .established =>
                if eff ≤ ctx.day then .supersededBySubsequentAmendment adj basisRef
                else .postExpiryUndetermined adj
            | .noneRecorded =>
              match anyTerritory with
              | .undetermined => .undetermined .territoryMembershipUndetermined
              | .negated => .inForceUnmodified
              | .established => .postExpiryUndetermined adj

/-- Anchor each `ReferenceAreaCase` strictly against ITS OWN `rc.ref` in `territories`/`terrRels`.
Entries not listed in `adj.referenceTerritories` are clamped to `.negated` so they can neither
trigger an adjustment nor borrow another listed area's relation anchor. -/
def anchorReferenceCases (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adjRefs : List TerritoryRefMode)
    (d : Day) (cases : List ReferenceAreaCase) : List ReferenceAreaCase :=
  cases.map (fun rc =>
    if adjRefs.contains rc.ref then
      let anchor := territoryRefAnchored territories terrRels rc.ref d
      { rc with inArea := FactStatus.and anchor.toFactStatus rc.inArea }
    else
      { rc with inArea := .negated })

/-- Evaluate case applicability against a single `TempAdjustment` with four-valued
territory-archive and territory-relation anchoring enforced PER REFERENCE AREA.
CRITICAL ORDER: Checks text validity, target provision (`targetScope.covers`), matter,
schedule validity, and commencement date (`ctx.day < adj.begins`) BEFORE consulting
territory archives so that a conflict in an unrelated territory archive NEVER pollutes
an unrelated provision, matter, or pre-commencement query.
Each `ReferenceAreaCase` is anchored strictly against its own `rc.ref` before aggregation. -/
def evaluateAdjustmentWithTerritories (textAnswer : ValidityAnswer)
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext) :
    CaseApplicability :=
  match textAnswer with
  | .unknown r => .textValidityUnknown r
  | .conflict => .textValidityConflict
  | .determined st _ =>
    if st != .inForce then
      .textNotInForce st
    else if !(adj.targetScope.covers cid art path) || !(adj.matters.contains ctx.matter) then
      .inForceUnmodified
    else if !adj.validSchedule then
      .conflict
    else if ctx.day < adj.begins then
      .inForceUnmodified
    else
      let primAnchor := territoryRefAnchored territories terrRels adj.territory ctx.day
      let refConflict := adj.referenceTerritories.any (fun r =>
        territoryRefAnchored territories terrRels r ctx.day == .conflict)
      if primAnchor == .conflict || refConflict ||
          hasConflictingRefCases adj.referenceTerritories ctx.referenceCases then
        .conflict
      else
        let anchoredCtx : CaseContext :=
          { ctx with
            inPrimaryTerritory := FactStatus.and primAnchor.toFactStatus ctx.inPrimaryTerritory
            referenceCases := anchorReferenceCases territories terrRels adj.referenceTerritories
              ctx.day ctx.referenceCases }
        evaluateAdjustmentApplicability textAnswer orgs adj cid art path anchoredCtx

private def dedupApplicabilities : List CaseApplicability → List CaseApplicability
  | [] => []
  | x :: xs =>
    let rest := dedupApplicabilities xs
    if rest.contains x then rest else x :: rest

/-- Combine evaluated results from multiple adjustments:
any `.conflict` yields `.conflict`; duplicate identical active outcomes collapse cleanly;
two or more distinct non-unmodified outcomes yield `.conflict`. -/
private def combineApplicabilities (results : List CaseApplicability) : CaseApplicability :=
  if results.any (fun r => r == .conflict) then
    .conflict
  else
    let active := dedupApplicabilities (results.filter (fun r => r != .inForceUnmodified))
    match active with
    | [] => .inForceUnmodified
    | [res] => res
    | _ :: _ :: _ => .conflict

/-- Nationwide text validity with its original basis, paired with the territorial
applicability of that text to the case. -/
structure ProvisionEvaluation where
  textValidity : ValidityAnswer
  caseApplicability : CaseApplicability
  deriving DecidableEq, Repr

/-- Resolve text validity once for an edition-local address and day, then use that
answer to evaluate territorial applicability. An address alone does not verify a corpus
snapshot or the existence of the provision in it. -/
def evaluateProvisionValidityAndApplicability (verify : BoundaryException → Bool)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation)
    (entries : List (TempAdjustment × CaseContext))
    (addr : ProvisionAddr) (d : Day) : ProvisionEvaluation :=
  let textAnswer := resolveProvisionWith verify exceptions rows addr.corpusId addr.article addr.path d
  let caseAnswer : CaseApplicability :=
    match textAnswer with
    | .unknown r => .textValidityUnknown r
    | .conflict => .textValidityConflict
    | .determined st _ =>
      if st != .inForce then
        .textNotInForce st
      else if entries.any (fun p => p.2.day != d) then
        .conflict
      else
        let results := entries.map (fun (adj, ctx) =>
          evaluateAdjustmentWithTerritories textAnswer orgs territories terrRels
            adj addr.corpusId addr.article addr.path ctx)
        combineApplicabilities results
  ⟨textAnswer, caseAnswer⟩

/-- Applicability-only projection of the edition-local query. -/
def evaluateProvisionWithAdjustments (verify : BoundaryException → Bool)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation)
    (entries : List (TempAdjustment × CaseContext))
    (cid : String) (art : ArticleId) (path : StructuralPath) (d : Day) : CaseApplicability :=
  (evaluateProvisionValidityAndApplicability verify exceptions rows orgs territories terrRels
    entries ⟨cid, art, path⟩ d).caseApplicability

/-- Multi-adjustment evaluator given a pre-resolved `textAnswer` and per-adjustment contexts. -/
def evaluateProvisionApplicability (textAnswer : ValidityAnswer)
    (orgs : List OrgRecord) (entries : List (TempAdjustment × CaseContext))
    (cid : String) (art : ArticleId) (path : StructuralPath) : CaseApplicability :=
  match textAnswer with
  | .unknown r => .textValidityUnknown r
  | .conflict => .textValidityConflict
  | .determined st _ =>
    if st != .inForce then
      .textNotInForce st
    else
      let results := entries.map (fun (adj, ctx) =>
        evaluateAdjustmentApplicability textAnswer orgs adj cid art path ctx)
      combineApplicabilities results

/-! ## 7. Verified Bridge to `TemporalValidity.BoundaryException` (Single-Date-Source Entrypoints) -/

/-- A certificate linking a `TemporalValidity.BoundaryException` to a registered `grantId`
(uniquely resolved from the verified `grants` archive — never an inline caller-supplied grant)
and an `AuthorityRequest`. -/
structure BoundaryExceptionCert where
  exception : BoundaryException
  grantId : String
  request : AuthorityRequest
  deriving DecidableEq, Repr

/-- Verify a `BoundaryException` against verified `orgs`, `territories`, `terrRels`,
`delegations`, `grants`, and `certs` at `queryDay`.
A `BoundaryException` is certified ONLY when ALL of the following hold:
1. It matches a registered certificate (`c.exception == ex`);
2. `c.grantId` uniquely resolves to a single `grant` in `grants` (`resolveGrantById`) AND
   `ex.authorityRef == grant.grantId`;
3. Atomic 4-tuple binding:
   `grant.authorizedExceptions.contains ⟨c.request.matter, ex.kind, ex.ancestorScope, ex.targetScope⟩`
   (binding matter, measure type, ancestor scope, and target scope in ONE record);
4. Interval well-formedness & containment: `[ex.begins, ex.ending) ⊆ [grant.begins, grant.ending)`;
5. Actual query-date binding: `c.request.day ∈ [ex.begins, ex.ending)`, AND whenever
   `queryDay ∈ [ex.begins, ex.ending)` we strictly require `c.request.day == queryDay`;
6. Full organizational, territory-anchored, and delegation-chain authorization passes on
   BOTH `c.request.day` AND `ex.begins`.

Callers resolving provision validity should use the coupled single-date-source entrypoints
`resolveProvisionWithOrgCerts` / `resolveValidityWithOrgCerts` so `queryDay` and the
provision query date can NEVER diverge. -/
def verifyBoundaryExceptionAt (orgs : List OrgRecord)
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (delegations : List DelegationLink) (grants : List AuthorityGrant)
    (certs : List BoundaryExceptionCert) (queryDay : Day)
    (ex : BoundaryException) : Bool :=
  certs.any (fun c =>
    match resolveGrantById grants c.grantId with
    | none => false
    | some grant =>
      let queryDayBound :=
        if intervalContains ex.begins ex.ending queryDay then
          c.request.day == queryDay
        else
          true
      (c.exception == ex) &&
      (ex.authorityRef == grant.grantId) &&
      grant.authorizedExceptions.contains
        ⟨c.request.matter, ex.kind, ex.ancestorScope, ex.targetScope⟩ &&
      intervalValid ex.begins ex.ending &&
      intervalContainedIn ex.begins ex.ending grant.begins grant.endDay &&
      intervalContains ex.begins ex.ending c.request.day &&
      queryDayBound &&
      (match evaluateAuthorityWithTerritories orgs territories terrRels grant c.request delegations with
        | .authorized _ _ => true
        | _ => false) &&
      (match evaluateAuthorityWithTerritories orgs territories terrRels grant
          { c.request with day := ex.begins } delegations with
        | .authorized _ _ => true
        | _ => false))

/-- Unified single-date-source provision validity resolver backed by organizational authority
certificates: the SAME calendar day `d` drives BOTH `verifyBoundaryExceptionAt ... d` and
`TemporalValidity.resolveProvisionWith ... d`, eliminating any possibility of date divergence
between certificate verification and provision validity resolution. -/
def resolveProvisionWithOrgCerts (orgs : List OrgRecord)
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (delegations : List DelegationLink) (grants : List AuthorityGrant)
    (certs : List BoundaryExceptionCert) (exceptions : List BoundaryException)
    (rows : List ProvisionWindow) (cid : String) (art : ArticleId)
    (path : StructuralPath) (d : Day) : ValidityAnswer :=
  resolveProvisionWith
    (verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs d)
    exceptions rows cid art path d

/-- Unified single-date-source `TextPosition` validity resolver backed by organizational
authority certificates (verifying snapshot digest + structural existence + same-day
certificate authorization in one call). -/
def resolveValidityWithOrgCerts (digestFor : String → Option String) (statutes : List Statute)
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (delegations : List DelegationLink)
    (grants : List AuthorityGrant) (certs : List BoundaryExceptionCert)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (p : TextPosition) (d : Day) : ValidityAnswer :=
  p.resolveValidityWith digestFor statutes
    (verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs d)
    exceptions rows d

/-- Joint edition-local query using the same day for certificate verification,
nationwide validity resolution, and regional adjustment evaluation. -/
def evaluateProvisionValidityAndApplicabilityWithOrgCerts
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (delegations : List DelegationLink)
    (grants : List AuthorityGrant) (certs : List BoundaryExceptionCert)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (entries : List (TempAdjustment × CaseContext))
    (addr : ProvisionAddr) (d : Day) : ProvisionEvaluation :=
  evaluateProvisionValidityAndApplicability
    (verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs d)
    exceptions rows orgs territories terrRels entries addr d

/-- Applicability-only projection of the joint query with same-day certificates. -/
def evaluateProvisionWithOrgCertsAndAdjustments
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (delegations : List DelegationLink)
    (grants : List AuthorityGrant) (certs : List BoundaryExceptionCert)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (entries : List (TempAdjustment × CaseContext))
    (cid : String) (art : ArticleId) (path : StructuralPath) (d : Day) : CaseApplicability :=
  (evaluateProvisionValidityAndApplicabilityWithOrgCerts orgs territories terrRels
    delegations grants certs exceptions rows entries ⟨cid, art, path⟩ d).caseApplicability

/-! ## 8. Kernel Soundness, Isolation & Negative Rejection Theorems -/

/-- The complete text answer is independent of the case entries and territorial evaluation. -/
theorem evaluateProvisionValidityAndApplicability_textValidity
    (verify : BoundaryException → Bool) (exceptions : List BoundaryException)
    (rows : List ProvisionWindow) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (entries : List (TempAdjustment × CaseContext))
    (addr : ProvisionAddr) (d : Day) :
    (evaluateProvisionValidityAndApplicability verify exceptions rows orgs territories terrRels
      entries addr d).textValidity =
    resolveProvisionWith verify exceptions rows addr.corpusId addr.article addr.path d := rfl

theorem evaluateProvisionValidityAndApplicability_caseApplicability
    (verify : BoundaryException → Bool) (exceptions : List BoundaryException)
    (rows : List ProvisionWindow) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (entries : List (TempAdjustment × CaseContext))
    (addr : ProvisionAddr) (d : Day) :
    (evaluateProvisionValidityAndApplicability verify exceptions rows orgs territories terrRels
      entries addr d).caseApplicability =
    evaluateProvisionWithAdjustments verify exceptions rows orgs territories terrRels
      entries addr.corpusId addr.article addr.path d := rfl

/-- Nationwide validity failures take precedence over every territorial result,
including invalid local contexts. -/
theorem evaluateProvisionValidityAndApplicability_textFailures
    (verify : BoundaryException → Bool) (exceptions : List BoundaryException)
    (rows : List ProvisionWindow) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (entries : List (TempAdjustment × CaseContext))
    (addr : ProvisionAddr) (d : Day) :
    let result := evaluateProvisionValidityAndApplicability verify exceptions rows orgs territories
      terrRels entries addr d
    (∀ reason, result.textValidity = .unknown reason →
      result.caseApplicability = .textValidityUnknown reason) ∧
    (result.textValidity = .conflict → result.caseApplicability = .textValidityConflict) ∧
    (∀ status basis, result.textValidity = .determined status basis → status ≠ .inForce →
      result.caseApplicability = .textNotInForce status) := by
  dsimp only [evaluateProvisionValidityAndApplicability]
  refine ⟨?_, ?_, ?_⟩
  · intro reason h
    rw [h]
  · intro h
    rw [h]
  · intro status basis h hstatus
    simp [h, hstatus, bne_iff_ne]

/-- The same-day certificate query preserves the existing national resolver's full answer. -/
theorem evaluateProvisionValidityAndApplicabilityWithOrgCerts_textValidity
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (delegations : List DelegationLink)
    (grants : List AuthorityGrant) (certs : List BoundaryExceptionCert)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (entries : List (TempAdjustment × CaseContext)) (addr : ProvisionAddr) (d : Day) :
    (evaluateProvisionValidityAndApplicabilityWithOrgCerts orgs territories terrRels
      delegations grants certs exceptions rows entries addr d).textValidity =
    resolveProvisionWithOrgCerts orgs territories terrRels delegations grants certs
      exceptions rows addr.corpusId addr.article addr.path d := rfl

theorem evaluateProvisionValidityAndApplicabilityWithOrgCerts_caseApplicability
    (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (delegations : List DelegationLink)
    (grants : List AuthorityGrant) (certs : List BoundaryExceptionCert)
    (exceptions : List BoundaryException) (rows : List ProvisionWindow)
    (entries : List (TempAdjustment × CaseContext)) (addr : ProvisionAddr) (d : Day) :
    (evaluateProvisionValidityAndApplicabilityWithOrgCerts orgs territories terrRels
      delegations grants certs exceptions rows entries addr d).caseApplicability =
    evaluateProvisionWithOrgCertsAndAdjustments orgs territories terrRels delegations grants certs
      exceptions rows entries addr.corpusId addr.article addr.path d := rfl

/-- Soundness of `resolveTerritoryAt`: any `.active rec` result comes from `records`,
matches `tid`, has a valid half-open interval, and covers `d`. -/
theorem resolveTerritoryAt_active_sound {records : List TerritoryRecord} {tid : TerritoryId}
    {d : Day} {rec : TerritoryRecord}
    (h : resolveTerritoryAt records tid d = .active rec) :
    rec ∈ records ∧ rec.territory = tid ∧ rec.validInterval = true ∧ rec.activeOn d = true := by
  unfold resolveTerritoryAt at h
  dsimp only at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h
      · split at h
        · rename_i r hr
          cases h
          have hr_mem : rec ∈ (records.filter (fun x => x.territory == tid)).filter (fun x => x.activeOn d) := by
            rw [hr]; simp
          obtain ⟨hr_match, hr_act⟩ := List.mem_filter.mp hr_mem
          obtain ⟨hr_in, hr_tid⟩ := List.mem_filter.mp hr_match
          have hall_valid : (records.filter (fun x => x.territory == tid)).all TerritoryRecord.validInterval = true := by
            rename_i hnotvalid _ _
            cases hv : (records.filter (fun x => x.territory == tid)).all TerritoryRecord.validInterval
            · rw [hv] at hnotvalid; exact absurd rfl hnotvalid
            · rfl
          have hr_valid : rec.validInterval = true := List.all_eq_true.mp hall_valid rec hr_match
          exact ⟨hr_in, beq_iff_eq.mp hr_tid, hr_valid, hr_act⟩
        · cases h
        · split at h <;> cases h

/-- Malformed interval (`stop ≤ begins`) on a territory timeline always causes `.conflict`. -/
theorem resolveTerritoryAt_malformed_conflict {records : List TerritoryRecord} {tid : TerritoryId}
    {d : Day} {r : TerritoryRecord}
    (hmem : r ∈ records) (htid : r.territory = tid) (hbad : r.validInterval = false) :
    resolveTerritoryAt records tid d = .conflict := by
  unfold resolveTerritoryAt
  dsimp only
  have hmatch : r ∈ records.filter (fun x => x.territory == tid) :=
    List.mem_filter.mpr ⟨hmem, beq_iff_eq.mpr htid⟩
  have hne : (records.filter (fun x => x.territory == tid)).isEmpty = false := by
    cases hf : records.filter (fun x => x.territory == tid) with
    | nil => rw [hf] at hmatch; cases hmatch
    | cons _ _ => rfl
  have hall_false : (records.filter (fun x => x.territory == tid)).all TerritoryRecord.validInterval = false := by
    cases ha : (records.filter (fun x => x.territory == tid)).all TerritoryRecord.validInterval
    · rfl
    · have hvalid := List.all_eq_true.mp ha r hmatch
      rw [hbad] at hvalid
      cases hvalid
  simp [hne, hall_false]

/-- A `referenceArea` without an active `TerritoryRelation.referenceExecutionFor` link
is `.unanchored` even when both the zone and host division are active. -/
theorem referenceArea_without_relation_unanchored (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (zid host : TerritoryId) (d : Day)
    (hz_ne : resolveTerritoryAt territories zid d ≠ .conflict)
    (hh_ne : resolveTerritoryAt territories host d ≠ .conflict)
    (hnorel : resolveTerritoryRelationAt terrRels host .referenceExecutionFor zid d = .unanchored) :
    territoryRefAnchored territories terrRels (.referenceArea zid host) d = .unanchored := by
  simp only [territoryRefAnchored, hnorel]
  cases hz : resolveTerritoryAt territories zid d <;>
    cases hh : resolveTerritoryAt territories host d <;>
    simp_all [TerritoryAnchor.and]

/-- Soundness of `resolveCodeAt`: an `.active rec` result comes from `records`, matches `code`,
has a valid interval, and is active on `d`. -/
theorem resolveCodeAt_active_sound {records : List TerritoryCodeRecord} {code : TerritoryCode}
    {d : Day} {rec : TerritoryCodeRecord}
    (h : resolveCodeAt records code d = .active rec) :
    rec ∈ records ∧ rec.code = code ∧ rec.validInterval = true ∧ rec.activeOn d = true := by
  unfold resolveCodeAt at h
  dsimp only at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h
      · split at h
        · rename_i r hr
          cases h
          have hr_mem : rec ∈ (records.filter (fun x => x.code == code)).filter (fun x => x.activeOn d) := by
            rw [hr]; simp
          obtain ⟨hr_match, hr_act⟩ := List.mem_filter.mp hr_mem
          obtain ⟨hr_in, hr_code⟩ := List.mem_filter.mp hr_match
          have hall_valid : (records.filter (fun x => x.code == code)).all TerritoryCodeRecord.validInterval = true := by
            rename_i hnotvalid _ _
            cases hv : (records.filter (fun x => x.code == code)).all TerritoryCodeRecord.validInterval
            · rw [hv] at hnotvalid; exact absurd rfl hnotvalid
            · rfl
          have hr_valid : rec.validInterval = true := List.all_eq_true.mp hall_valid rec hr_match
          exact ⟨hr_in, beq_iff_eq.mp hr_code, hr_valid, hr_act⟩
        · cases h
        · split at h
          · split at h <;> cases h
          · cases h

/-- Post-cutover reuse of ANY retired code (even one retired prior to `ruleEffectiveDay`)
causes `noRetiredCodeReuseSince` to return `false`. -/
theorem noRetiredCodeReuseSince_rejects_post_cutover_reuse
    {records : List TerritoryCodeRecord} {r r' : TerritoryCodeRecord}
    {stop ruleEffectiveDay : Day}
    (hr : r ∈ records) (hr' : r' ∈ records)
    (hret : r.retired = true) (hend : r.ending = some stop)
    (hcode : r'.code = r.code) (hafterStop : stop ≤ r'.begins)
    (hafterRule : ruleEffectiveDay ≤ r'.begins) :
    noRetiredCodeReuseSince records ruleEffectiveDay = false := by
  unfold noRetiredCodeReuseSince
  simp only [Bool.and_eq_false_iff]
  right
  cases hall : records.all (fun x =>
      if x.retired then
        match x.ending with
        | some s =>
          !(records.any (fun y =>
            y.code == x.code && decide (s ≤ y.begins) && decide (ruleEffectiveDay ≤ y.begins)))
        | none => false
      else true) with
  | false => rfl
  | true =>
    exfalso
    have hforR := List.all_eq_true.mp hall r hr
    simp only [hret, hend, ↓reduceIte, Bool.not_eq_true'] at hforR
    have hany : records.any (fun y =>
        y.code == r.code && decide (stop ≤ y.begins) && decide (ruleEffectiveDay ≤ y.begins)) = true :=
      List.any_eq_true.mpr ⟨r', hr', by simp [hcode, hafterStop, hafterRule]⟩
    rw [hany] at hforR
    cases hforR

/-- Soundness of `resolveOrgAt`: any `.active rec` result comes from `records`, matches `org`,
has a valid half-open interval, and covers `d`. -/
theorem resolveOrgAt_active_sound {records : List OrgRecord} {org : OrgId}
    {d : Day} {rec : OrgRecord}
    (h : resolveOrgAt records org d = .active rec) :
    rec ∈ records ∧ rec.org = org ∧ rec.validInterval = true ∧ rec.activeOn d = true := by
  unfold resolveOrgAt at h
  dsimp only at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h
      · split at h
        · rename_i r hr
          cases h
          have hr_mem : rec ∈ (records.filter (fun x => x.org == org)).filter (fun x => x.activeOn d) := by
            rw [hr]; simp
          obtain ⟨hr_match, hr_act⟩ := List.mem_filter.mp hr_mem
          obtain ⟨hr_in, hr_org⟩ := List.mem_filter.mp hr_match
          have hall_valid : (records.filter (fun x => x.org == org)).all OrgRecord.validInterval = true := by
            rename_i hnotvalid _ _
            cases hv : (records.filter (fun x => x.org == org)).all OrgRecord.validInterval
            · rw [hv] at hnotvalid; exact absurd rfl hnotvalid
            · rfl
          have hr_valid : rec.validInterval = true := List.all_eq_true.mp hall_valid rec hr_match
          exact ⟨hr_in, beq_iff_eq.mp hr_org, hr_valid, hr_act⟩
        · cases h
        · split at h <;> cases h

/-- Malformed interval (`stop ≤ begins`) on an organization timeline always yields `.conflict`. -/
theorem resolveOrgAt_malformed_conflict {records : List OrgRecord} {org : OrgId}
    {d : Day} {r : OrgRecord}
    (hmem : r ∈ records) (horg : r.org = org) (hbad : r.validInterval = false) :
    resolveOrgAt records org d = .conflict := by
  unfold resolveOrgAt
  dsimp only
  have hmatch : r ∈ records.filter (fun x => x.org == org) :=
    List.mem_filter.mpr ⟨hmem, beq_iff_eq.mpr horg⟩
  have hne : (records.filter (fun x => x.org == org)).isEmpty = false := by
    cases hf : records.filter (fun x => x.org == org) with
    | nil => rw [hf] at hmatch; cases hmatch
    | cons _ _ => rfl
  have hall_false : (records.filter (fun x => x.org == org)).all OrgRecord.validInterval = false := by
    cases ha : (records.filter (fun x => x.org == org)).all OrgRecord.validInterval
    · rfl
    · have hvalid := List.all_eq_true.mp ha r hmatch
      rw [hbad] at hvalid
      cases hvalid
  simp [hne, hall_false]

/-- Overlapping records for the same organization always yield `.conflict`. -/
theorem resolveOrgAt_overlap_conflict (r₁ r₂ : OrgRecord) (d : Day)
    (hsame : r₁.org = r₂.org)
    (hv₁ : r₁.validInterval = true) (hv₂ : r₂.validInterval = true)
    (hov : intervalsOverlap r₁.begins r₁.endDay r₂.begins r₂.endDay = true) :
    resolveOrgAt [r₁, r₂] r₁.org d = .conflict := by
  unfold resolveOrgAt
  simp [hsame, hv₁, hv₂, hasPairwiseOverlap, hov]

/-- Soundness of `hasActiveRelationAt`: returns `true` only when the matching relation
timeline is well-formed and non-overlapping and a matching record covers `d`. -/
theorem hasActiveRelationAt_sound {rels : List OrgRelation} {subj obj : OrgId}
    {kind : OrgRelationKind} {d : Day}
    (h : hasActiveRelationAt rels subj kind obj d = true) :
    ∃ r ∈ rels, r.subject = subj ∧ r.relation = kind ∧ r.object = obj ∧
      r.validInterval = true ∧ intervalContains r.begins r.ending d = true := by
  unfold hasActiveRelationAt at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨r, hr_match, hr_act⟩ := List.any_eq_true.mp h.2
  obtain ⟨hr_in, hr_ids⟩ := List.mem_filter.mp hr_match
  simp only [Bool.and_eq_true, beq_iff_eq] at hr_ids
  simp only [OrgRelation.activeOn, Bool.and_eq_true] at hr_act
  exact ⟨r, hr_in, hr_ids.1.1, hr_ids.1.2, hr_ids.2, hr_act.1, hr_act.2⟩

/-- Soundness of `evaluateAuthority`: any `.authorized g rec` decision guarantees that
`g = grant`, the grant interval is valid and covers `req.day`, `rec` is the grantee's active
record on `req.day`, any recorded grantor is active on both `grant.begins` and `req.day`,
the grantee's `orgType` is eligible, the matter is in scope, all tri-state conditions are
cleared/established, no competent adjudication is pending, any distinct `actor ≠ grantee`
requires BOTH `redelegationAllowed = true` (non-specificDelegation) AND an active
`DelegationLink` chain, and `specificDelegation` strictly enforces `actor = grantee`. -/
theorem evaluateAuthority_authorized_sound {orgs : List OrgRecord} {grant g : AuthorityGrant}
    {req : AuthorityRequest} {delegations : List DelegationLink} {rec : OrgRecord}
    (h : evaluateAuthority orgs grant req delegations = .authorized g rec) :
    g = grant ∧
    grant.validInterval = true ∧
    grant.activeOn req.day = true ∧
    grant.matters.contains req.matter = true ∧
    resolveOrgAt orgs grant.grantee req.day = .active rec ∧
    (∀ gId, grant.grantor = some gId →
      (∃ rB, resolveOrgAt orgs gId grant.begins = .active rB) ∧
      (∃ rD, resolveOrgAt orgs gId req.day = .active rD)) ∧
    (grant.allowedGranteeTypes.isEmpty = true ∨ grant.allowedGranteeTypes.contains rec.orgType = true) ∧
    req.inTerritory = .established ∧
    req.excludedByException = .negated ∧
    req.conditionsMet = .established ∧
    req.requiresCompetentAdjudication = false ∧
    (req.actor ≠ grant.grantee →
      hasDelegationChain delegations orgs grant req.actor req.matter req.day = true) ∧
    (grant.source = .specificDelegation → req.actor = grant.grantee ∧ grant.grantor.isSome = true) := by
  unfold evaluateAuthority at h
  cases hval : grant.validInterval with
  | false => simp [hval] at h
  | true =>
    simp only [hval, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
    by_cases hbefore : req.day < grant.begins
    · simp [hbefore] at h
    · simp only [hbefore, ↓reduceIte] at h
      have hge : grant.begins ≤ req.day := Nat.le_of_not_lt hbefore
      have hact_and_inner : grant.activeOn req.day = true ∧
          evaluateAuthority.evaluateAuthorityInWindow orgs grant req delegations = .authorized g rec := by
        cases hend : grant.ending with
        | none =>
          simp only [hend] at h
          exact ⟨by simp [AuthorityGrant.activeOn, AuthorityGrant.endDay, hend, intervalContains, hge], h⟩
        | some pair =>
          rcases pair with ⟨stop, reason⟩
          simp only [hend] at h
          by_cases hstop : stop ≤ req.day
          · simp [hstop] at h
          · simp only [hstop, ↓reduceIte] at h
            have hlt : req.day < stop := Nat.lt_of_not_ge hstop
            exact ⟨by simp [AuthorityGrant.activeOn, AuthorityGrant.endDay, hend, intervalContains, hge, hlt], h⟩
      rcases hact_and_inner with ⟨hact, hin⟩
      unfold evaluateAuthority.evaluateAuthorityInWindow at hin
      dsimp only at hin
      by_cases hgrantorMiss : ((match grant.source with
          | .specificDelegation | .entrustment => true
          | .inherent | .statutorySubstantive => false) && grant.grantor.isNone) = true
      · simp [hgrantorMiss] at hin
      · simp only [hgrantorMiss] at hin
        by_cases hredeleg : ((req.actor != grant.grantee) &&
            (grant.source == .specificDelegation || !grant.redelegationAllowed)) = true
        · simp [hredeleg] at hin
        · simp only [hredeleg] at hin
          cases hmatter : grant.matters.contains req.matter with
          | false => simp only [hmatter, Bool.not_false, ↓reduceIte] at hin; cases hin
          | true =>
            simp only [hmatter, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hin
            by_cases hterr_neg : (req.inTerritory == .negated) = true
            · simp only [hterr_neg, ↓reduceIte] at hin; cases hin
            · simp only [hterr_neg] at hin
              by_cases hexc_est : (req.excludedByException == .established) = true
              · simp only [hexc_est, ↓reduceIte] at hin; cases hin
              · simp only [hexc_est] at hin
                by_cases hcond_neg : (req.conditionsMet == .negated) = true
                · simp only [hcond_neg, ↓reduceIte] at hin; cases hin
                · simp only [hcond_neg] at hin
                  cases hgc : checkGrantorDefinite orgs grant.grantor grant.begins req.day with
                  | some d =>
                    rw [hgc] at hin
                    subst hin
                    exact absurd hgc checkGrantorDefinite_not_authorized
                  | none =>
                    rw [hgc] at hin
                    cases had : checkActorDefinite orgs grant req.actor req.day with
                    | some d =>
                      rw [had] at hin
                      subst hin
                      exact absurd had checkActorDefinite_not_authorized
                    | none =>
                      rw [had] at hin
                      cases hres : resolveOrgAt orgs grant.grantee req.day with
                      | conflict => simp [hres] at hin
                      | notYetEstablished => simp [hres] at hin
                      | ended _ _ => simp [hres] at hin
                      | unknown => simp [hres] at hin
                      | active gRec =>
                        simp only [hres] at hin
                        by_cases hbadt : (!grant.allowedGranteeTypes.isEmpty &&
                            !grant.allowedGranteeTypes.contains gRec.orgType) = true
                        · simp only [hbadt, ↓reduceIte] at hin; cases hin
                        · simp only [hbadt] at hin
                          have htype : grant.allowedGranteeTypes.isEmpty = true ∨
                              grant.allowedGranteeTypes.contains gRec.orgType = true := by
                            cases he : grant.allowedGranteeTypes.isEmpty
                            · right
                              cases hc : grant.allowedGranteeTypes.contains gRec.orgType
                              · exfalso; apply hbadt; simp only [he, hc]; rfl
                              · rfl
                            · exact Or.inl rfl
                          by_cases hactUnk : ((req.actor != grant.grantee) &&
                              (resolveOrgAt orgs req.actor req.day == .unknown)) = true
                          · simp only [hactUnk, ↓reduceIte] at hin; cases hin
                          · simp only [hactUnk] at hin
                            by_cases hnoChain : ((req.actor != grant.grantee) &&
                                !hasDelegationChain delegations orgs grant req.actor req.matter req.day) = true
                            · simp only [hnoChain, ↓reduceIte] at hin; cases hin
                            · simp only [hnoChain] at hin
                              have hfin : evaluateAuthority.finalizeTriState grant gRec req = .authorized g rec := by
                                cases hgr : grant.grantor with
                                | none => simpa [hgr] using hin
                                | some gId =>
                                  simp only [hgr] at hin
                                  by_cases hgu : (resolveOrgAt orgs gId grant.begins == .unknown ||
                                      resolveOrgAt orgs gId req.day == .unknown) = true
                                  · simp only [hgu, ↓reduceIte] at hin; cases hin
                                  · simpa [hgu] using hin
                              unfold evaluateAuthority.finalizeTriState at hfin
                              cases hterr : req.inTerritory with
                              | negated => exact absurd (by simp [hterr]) hterr_neg
                              | undetermined => simp [hterr] at hfin
                              | established =>
                                cases hexc : req.excludedByException with
                                | established => exact absurd (by simp [hexc]) hexc_est
                                | undetermined => simp [hterr, hexc] at hfin
                                | negated =>
                                  cases hcond : req.conditionsMet with
                                  | negated => exact absurd (by simp [hcond]) hcond_neg
                                  | undetermined => simp [hterr, hexc, hcond] at hfin
                                  | established =>
                                    cases hadj : req.requiresCompetentAdjudication with
                                    | true => simp [hterr, hexc, hcond, hadj] at hfin
                                    | false =>
                                      simp only [hterr, hexc, hcond, hadj, reduceCtorEq, beq_iff_eq,
                                        Bool.false_eq_true, ↓reduceIte] at hfin
                                      cases hfin
                                      have hgrantorActive : ∀ gId, grant.grantor = some gId →
                                          (∃ rB, resolveOrgAt orgs gId grant.begins = .active rB) ∧
                                          (∃ rD, resolveOrgAt orgs gId req.day = .active rD) := by
                                        intro gId hgId
                                        unfold checkGrantorDefinite at hgc
                                        rw [hgId] at hgc
                                        cases h1 : resolveOrgAt orgs gId grant.begins with
                                        | conflict => cases h2 : resolveOrgAt orgs gId req.day <;> simp [h1, h2] at hgc
                                        | notYetEstablished => cases h2 : resolveOrgAt orgs gId req.day <;> simp [h1, h2] at hgc
                                        | ended _ _ => cases h2 : resolveOrgAt orgs gId req.day <;> simp [h1, h2] at hgc
                                        | unknown =>
                                          simp only [hgId, h1, beq_self_eq_true, Bool.true_or, ↓reduceIte] at hin
                                          cases hin
                                        | active rB =>
                                          cases h2 : resolveOrgAt orgs gId req.day with
                                          | conflict => simp [h1, h2] at hgc
                                          | notYetEstablished => simp [h1, h2] at hgc
                                          | ended _ _ => simp [h1, h2] at hgc
                                          | unknown =>
                                            simp only [hgId, h2, beq_self_eq_true, Bool.or_true, ↓reduceIte] at hin
                                            cases hin
                                          | active rD => exact ⟨⟨rB, rfl⟩, ⟨rD, rfl⟩⟩
                                      have hchain : req.actor ≠ grant.grantee →
                                          hasDelegationChain delegations orgs grant req.actor req.matter req.day = true := by
                                        intro hne
                                        cases hc : hasDelegationChain delegations orgs grant req.actor req.matter req.day
                                        · exfalso
                                          have hne_b : (req.actor != grant.grantee) = true := by simp [bne, hne]
                                          exact hnoChain (by simp [hne_b, hc])
                                        · rfl
                                      have hsrc : grant.source = .specificDelegation →
                                          req.actor = grant.grantee ∧ grant.grantor.isSome = true := by
                                        intro hs
                                        constructor
                                        · by_cases hEq : req.actor = grant.grantee
                                          · exact hEq
                                          · exfalso
                                            have hne_b : (req.actor != grant.grantee) = true := by simp [bne, hEq]
                                            exact hredeleg (by simp [hne_b, hs])
                                        · cases hgr : grant.grantor with
                                          | some _ => rfl
                                          | none =>
                                            exfalso
                                            exact hgrantorMiss (by simp [hs, hgr])
                                      exact ⟨rfl, rfl, hact, rfl, rfl, hgrantorActive, htype, rfl, rfl, rfl, rfl, hchain, hsrc⟩

/-- Even when `redelegationAllowed = true` and `actor` holds an eligible `OrgType`,
a distinct actor without a valid `DelegationLink` chain can NEVER be authorized. -/
theorem distinct_actor_without_chain_never_authorized (orgs : List OrgRecord)
    (grant : AuthorityGrant) (req : AuthorityRequest)
    (delegations : List DelegationLink) (g : AuthorityGrant) (rec : OrgRecord)
    (hne : req.actor ≠ grant.grantee)
    (hno : hasDelegationChain delegations orgs grant req.actor req.matter req.day = false) :
    evaluateAuthority orgs grant req delegations ≠ .authorized g rec := by
  intro h
  have hchain := (evaluateAuthority_authorized_sound h).2.2.2.2.2.2.2.2.2.2.2.1 hne
  rw [hno] at hchain
  cases hchain

/-- Specific delegations strictly prohibit redelegation to any other actor (matching
Legislation Law Art. 15(2) at the abstract kernel level). -/
theorem specific_delegation_no_redelegation (orgs : List OrgRecord) (grant : AuthorityGrant)
    (req : AuthorityRequest) (delegations : List DelegationLink := [])
    (hvalid : grant.validInterval = true) (hact : grant.activeOn req.day = true)
    (hsrc : grant.source = .specificDelegation) (hgrantor : grant.grantor.isSome = true)
    (hne : req.actor ≠ grant.grantee) :
    evaluateAuthority orgs grant req delegations = .denied .prohibitedRedelegation := by
  unfold evaluateAuthority
  have hge : grant.begins ≤ req.day := by
    unfold AuthorityGrant.activeOn intervalContains at hact
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hact
    exact hact.1
  have hnotlt : ¬ req.day < grant.begins := Nat.not_lt.mpr hge
  have hin : evaluateAuthority.evaluateAuthorityInWindow orgs grant req delegations =
      .denied .prohibitedRedelegation := by
    unfold evaluateAuthority.evaluateAuthorityInWindow
    have hgrantor_none : grant.grantor.isNone = false := by
      cases hg : grant.grantor <;> simp [hg] at hgrantor ⊢
    have hne_b : (req.actor != grant.grantee) = true := by simp [bne, hne]
    simp [hsrc, hgrantor_none, hne_b]
  cases hend : grant.ending with
  | none => simp [hvalid, hnotlt, hin]
  | some pair =>
    rcases pair with ⟨stop, reason⟩
    have hlt : req.day < stop := by
      unfold AuthorityGrant.activeOn AuthorityGrant.endDay intervalContains at hact
      simp only [hend, Option.map_some, Bool.and_eq_true, decide_eq_true_eq] at hact
      exact hact.2
    have hnotstop : ¬ stop ≤ req.day := Nat.not_le.mpr hlt
    simp [hvalid, hnotlt, hnotstop, hin]

/-- An undetermined exercise condition, territory status, or exception status can NEVER
yield `.authorized`. -/
theorem undetermined_facts_never_authorized (orgs : List OrgRecord) (grant : AuthorityGrant)
    (req : AuthorityRequest) (delegations : List DelegationLink)
    (g : AuthorityGrant) (rec : OrgRecord)
    (hund : req.inTerritory = .undetermined ∨ req.excludedByException = .undetermined ∨
      req.conditionsMet = .undetermined ∨ req.requiresCompetentAdjudication = true) :
    evaluateAuthority orgs grant req delegations ≠ .authorized g rec := by
  intro h
  obtain ⟨_, _, _, _, _, _, _, hterr, hexc, hcond, hadj, _, _⟩ := evaluateAuthority_authorized_sound h
  rcases hund with h1 | h2 | h3 | h4
  · rw [h1] at hterr; cases hterr
  · rw [h2] at hexc; cases hexc
  · rw [h3] at hcond; cases hcond
  · rw [h4] at hadj; cases hadj

/-- A grantee that is not active on `req.day` can NEVER be authorized. -/
theorem inactive_grantee_never_authorized (orgs : List OrgRecord) (grant : AuthorityGrant)
    (req : AuthorityRequest) (delegations : List DelegationLink)
    (g : AuthorityGrant) (rec : OrgRecord)
    (hnot : ∀ r, resolveOrgAt orgs grant.grantee req.day ≠ .active r) :
    evaluateAuthority orgs grant req delegations ≠ .authorized g rec := by
  intro h
  obtain ⟨_, _, _, _, hres, _, _, _, _, _, _, _, _⟩ := evaluateAuthority_authorized_sound h
  exact hnot rec hres

/-- With territory anchoring enabled, a grant whose territorial reference is not `.anchored`
(e.g. an ended dynamic division, unrecorded functional zone, or archive conflict) can NEVER
be authorized. -/
theorem unanchored_territory_never_authorized (orgs : List OrgRecord)
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (grant : AuthorityGrant) (req : AuthorityRequest)
    (delegations : List DelegationLink) (g : AuthorityGrant) (rec : OrgRecord)
    (hnot : territoryRefAnchored territories terrRels grant.territory req.day ≠ .anchored) :
    evaluateAuthorityWithTerritories orgs territories terrRels grant req delegations ≠
      .authorized g rec := by
  intro h
  unfold evaluateAuthorityWithTerritories at h
  cases hanch : territoryRefAnchored territories terrRels grant.territory req.day with
  | anchored => exact hnot hanch
  | conflict => simp [hanch] at h
  | unanchored =>
    simp only [hanch, TerritoryAnchor.toFactStatus] at h
    obtain ⟨_, _, _, _, _, _, _, hterr, _, _, _, _, _⟩ := evaluateAuthority_authorized_sound h
    simp [FactStatus.and] at hterr
  | undetermined =>
    simp only [hanch, TerritoryAnchor.toFactStatus] at h
    obtain ⟨_, _, _, _, _, _, _, hterr, _, _, _, _, _⟩ := evaluateAuthority_authorized_sound h
    exact (FactStatus.and_undetermined_not_established req.inTerritory).2 hterr

/-- An archive `.conflict` on `grant.territory` propagates directly as `.conflict` in
`evaluateAuthorityWithTerritories` (never masked as `.denied .outsideTerritory`). -/
theorem evaluateAuthorityWithTerritories_territory_conflict (orgs : List OrgRecord)
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (grant : AuthorityGrant) (req : AuthorityRequest) (delegations : List DelegationLink)
    (hconf : territoryRefAnchored territories terrRels grant.territory req.day = .conflict) :
    evaluateAuthorityWithTerritories orgs territories terrRels grant req delegations = .conflict := by
  simp [evaluateAuthorityWithTerritories, hconf]

/-- An inactive dynamic division (e.g. after merger or dissolution) is `.unanchored`,
preventing post-dissolution automatic jurisdiction projection. -/
theorem dynamicDivision_ended_not_anchored (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (tid : TerritoryId) (d : Day)
    (reason : TerritoryEventKind) (rec : TerritoryRecord)
    (h : resolveTerritoryAt territories tid d = .ended reason rec) :
    territoryRefAnchored territories terrRels (.dynamicDivision tid) d = .unanchored := by
  simp [territoryRefAnchored, h]

/-- A fixed historical boundary reference CANNOT anchor before the boundary ever began. -/
theorem fixedHistorical_before_begins_unanchored (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (tid : TerritoryId) (bid : BoundaryId) (d : Day)
    (hnonempty : (territories.filter (fun r => r.territory == tid)).isEmpty = false)
    (hvalid : (territories.filter (fun r => r.territory == tid)).all TerritoryRecord.validInterval = true)
    (hnoov : hasPairwiseOverlap ((territories.filter (fun r => r.territory == tid)).map
      (fun r => (r.begins, r.endDay))) = false)
    (hbefore : ∀ r ∈ territories, r.territory = tid → r.boundary = bid → d < r.begins) :
    territoryRefAnchored territories terrRels (.fixedHistorical tid bid) d = .unanchored := by
  unfold territoryRefAnchored
  simp only [hnonempty, hvalid, hnoov, Bool.not_true, Bool.or_self, Bool.false_eq_true, ↓reduceIte]
  have hnone : (territories.filter (fun r => r.territory == tid)).any
      (fun r => r.boundary == bid && decide (r.begins ≤ d)) = false := by
    cases hany : (territories.filter (fun r => r.territory == tid)).any
        (fun r => r.boundary == bid && decide (r.begins ≤ d)) with
    | false => rfl
    | true =>
      exfalso
      obtain ⟨r, hrmem, hrok⟩ := List.any_eq_true.mp hany
      obtain ⟨hr_in, hr_tid⟩ := List.mem_filter.mp hrmem
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hrok
      have hlt := hbefore r hr_in (beq_iff_eq.mp hr_tid) hrok.1
      exact Nat.not_le.mpr hlt hrok.2
  simp [hnone]

/-- Uniqueness and soundness of `resolveGrantById`: any `some g` result belongs to `grants`,
matches `grantId`, and is the UNIQUE grant in `grants` with that `grantId`. -/
theorem resolveGrantById_unique_sound {grants : List AuthorityGrant} {gid : String}
    {g : AuthorityGrant} (h : resolveGrantById grants gid = some g) :
    g ∈ grants ∧ g.grantId = gid ∧ ∀ g' ∈ grants, g'.grantId = gid → g' = g := by
  unfold resolveGrantById at h
  cases hf : grants.filter (fun x => x.grantId == gid) with
  | nil => simp [hf] at h
  | cons x xs =>
    cases xs with
    | cons _ _ => simp [hf] at h
    | nil =>
      simp only [hf, Option.some.injEq] at h
      subst h
      have hx : x ∈ grants.filter (fun y => y.grantId == gid) := by rw [hf]; simp
      obtain ⟨hx_in, hx_id⟩ := List.mem_filter.mp hx
      refine ⟨hx_in, beq_iff_eq.mp hx_id, ?_⟩
      intro g' hg' hg'id
      have hg'_mem : g' ∈ grants.filter (fun y => y.grantId == gid) :=
        List.mem_filter.mpr ⟨hg', beq_iff_eq.mpr hg'id⟩
      rw [hf] at hg'_mem
      simpa using hg'_mem

private theorem referenceCasesEngaged_negated_of_all
    (adjRefs : List TerritoryRefMode) :
    ∀ (cases : List ReferenceAreaCase) (init : FactStatus),
      init = .negated →
      (∀ rc ∈ cases, adjRefs.contains rc.ref = true →
        rc.inArea = .negated ∨ rc.ruleApplicable = .negated) →
      cases.foldl (fun acc rc =>
        if adjRefs.contains rc.ref then
          FactStatus.or acc (FactStatus.and rc.inArea rc.ruleApplicable)
        else acc) init = .negated
  | [], init, hinit, _ => hinit
  | rc :: rest, init, hinit, hall => by
    subst hinit
    simp only [List.foldl]
    apply referenceCasesEngaged_negated_of_all adjRefs rest _ _ (fun x hx => hall x (List.mem_cons_of_mem rc hx))
    cases hc : adjRefs.contains rc.ref with
    | false => rfl
    | true =>
      simp only [↓reduceIte]
      rcases hall rc List.mem_cons_self hc with h1 | h2
      · rw [h1]; rfl
      · rw [h2]; cases rc.inArea <;> rfl

private theorem hasConflictingRefCases_anchorReferenceCases_false
    (territories : List TerritoryRecord) (terrRels : List TerritoryRelation)
    (adjRefs : List TerritoryRefMode) (d : Day) (cases : List ReferenceAreaCase)
    (hno : hasConflictingRefCases adjRefs cases = false) :
    hasConflictingRefCases adjRefs
      (anchorReferenceCases territories terrRels adjRefs d cases) = false := by
  unfold hasConflictingRefCases at hno ⊢
  rw [Bool.eq_false_iff] at hno ⊢
  intro htrue
  apply hno
  rw [List.any_eq_true] at htrue ⊢
  rcases htrue with ⟨rc₁', hrc₁', hcond₁⟩
  simp only [Bool.and_eq_true, List.any_eq_true, Bool.or_eq_true] at hcond₁
  rcases hcond₁ with ⟨hlisted₁, ⟨rc₂', hrc₂', heqref, hdiff⟩⟩
  unfold anchorReferenceCases at hrc₁' hrc₂'
  rcases List.mem_map.mp hrc₁' with ⟨rc₁, hrc₁, rfl⟩
  rcases List.mem_map.mp hrc₂' with ⟨rc₂, hrc₂, rfl⟩
  have href_eq : rc₁.ref = rc₂.ref := by
    by_cases h1 : adjRefs.contains rc₁.ref = true <;>
    by_cases h2 : adjRefs.contains rc₂.ref = true <;>
    simp_all
  have h1 : adjRefs.contains rc₁.ref = true := by
    by_cases h1' : adjRefs.contains rc₁.ref = true <;> simp_all
  have h2 : adjRefs.contains rc₂.ref = true := by
    rw [← href_eq]; exact h1
  simp only [h1, h2, ↓reduceIte] at hdiff
  refine ⟨rc₁, hrc₁, ?_⟩
  simp only [Bool.and_eq_true, h1, true_and, List.any_eq_true, Bool.or_eq_true]
  refine ⟨rc₂, hrc₂, by simp [href_eq], ?_⟩
  rcases hdiff with hin | hrule
  · left
    rw [href_eq] at hin
    cases hia1 : rc₁.inArea <;> cases hia2 : rc₂.inArea <;> simp_all
  · right; exact hrule

/-- Outside both the primary adjustment territory and every listed reference-execution area
(with non-contradictory reference-area inputs), a temporary adjustment leaves a nationally
in-force provision `.inForceUnmodified`. -/
theorem tempAdjustment_outside_territory_unmodified
    (basis : ValidityBasis) (orgs : List OrgRecord) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hsched : adj.validSchedule = true)
    (hnoRefConf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = false)
    (houtPrimary : ctx.inPrimaryTerritory = .negated)
    (houtRef : ∀ rc ∈ ctx.referenceCases, adj.referenceTerritories.contains rc.ref = true →
      rc.inArea = .negated ∨ rc.ruleApplicable = .negated) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx =
      .inForceUnmodified := by
  unfold evaluateAdjustmentApplicability
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · simp only [hsched, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hlt : ctx.day < adj.begins
    · simp [hlt]
    · simp only [hlt, hnoRefConf, Bool.false_eq_true, ↓reduceIte]
      have href : referenceCasesEngaged adj.referenceTerritories ctx.referenceCases = .negated :=
        referenceCasesEngaged_negated_of_all adj.referenceTerritories ctx.referenceCases .negated rfl houtRef
      rw [houtPrimary, href]
      rfl

/-- Contradictory duplicate `ReferenceAreaCase` entries for the same reference area listed in
`adj.referenceTerritories` fail closed to `.conflict` in both `evaluateAdjustmentApplicability`
and `evaluateAdjustmentWithTerritories` (never silently collapsing via `FactStatus.or`). -/
theorem tempAdjustment_conflicting_duplicate_ref_case
    (basis : ValidityBasis) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (rc₁ rc₂ : ReferenceAreaCase)
    (hcov : adj.targetScope.covers cid art path = true)
    (hmat : adj.matters.contains ctx.matter = true)
    (hsched : adj.validSchedule = true)
    (hge : adj.begins ≤ ctx.day)
    (hmem₁ : rc₁ ∈ ctx.referenceCases) (hmem₂ : rc₂ ∈ ctx.referenceCases)
    (hlisted : adj.referenceTerritories.contains rc₁.ref = true)
    (hsameRef : rc₁.ref = rc₂.ref)
    (hdiff : rc₁.inArea ≠ rc₂.inArea ∨ rc₁.ruleApplicable ≠ rc₂.ruleApplicable) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx = .conflict ∧
    evaluateAdjustmentWithTerritories (.determined .inForce basis) orgs territories terrRels
      adj cid art path ctx = .conflict := by
  have hnot_before : ¬ ctx.day < adj.begins := Nat.not_lt.mpr hge
  have hmat' : ctx.matter ∈ adj.matters := by simpa using hmat
  have hconf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = true := by
    unfold hasConflictingRefCases
    rw [List.any_eq_true]
    refine ⟨rc₁, hmem₁, ?_⟩
    simp only [Bool.and_eq_true, hlisted, true_and, List.any_eq_true, Bool.or_eq_true]
    refine ⟨rc₂, hmem₂, by simp [hsameRef], ?_⟩
    rcases hdiff with h1 | h2
    · left; simp [bne, h1]
    · right; simp [bne, h2]
  constructor
  · unfold evaluateAdjustmentApplicability
    simp [hcov, hmat', hsched, hnot_before, hconf]
  · unfold evaluateAdjustmentWithTerritories
    simp [hcov, hmat', hsched, hnot_before, hconf]

/-- Per-reference-area pairing isolation: even when `adj.referenceTerritories` contains ANOTHER
anchored reference area, a case located only in unanchored reference area(s) (with primary
territory `.negated`, no contradictory reference-area inputs, and no archive conflict) CANNOT
borrow the other area's relation anchor and returns `.inForceUnmodified`. -/
theorem tempAdjustment_unanchored_ref_area_not_saved_by_sibling
    (basis : ValidityBasis) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hsched : adj.validSchedule = true)
    (hnoRefConf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = false)
    (hprimNotConf : territoryRefAnchored territories terrRels adj.territory ctx.day ≠ .conflict)
    (hrefNoConf : adj.referenceTerritories.any (fun r =>
      territoryRefAnchored territories terrRels r ctx.day == .conflict) = false)
    (houtPrimary : ctx.inPrimaryTerritory = .negated)
    (hunanchored : ∀ rc ∈ ctx.referenceCases, adj.referenceTerritories.contains rc.ref = true →
      territoryRefAnchored territories terrRels rc.ref ctx.day = .unanchored ∨
      rc.inArea = .negated ∨ rc.ruleApplicable = .negated) :
    evaluateAdjustmentWithTerritories (.determined .inForce basis) orgs territories terrRels
      adj cid art path ctx = .inForceUnmodified := by
  unfold evaluateAdjustmentWithTerritories
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · simp only [hsched, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hlt : ctx.day < adj.begins
    · simp [hlt]
    · simp only [hlt, ↓reduceIte]
      have hpc : (territoryRefAnchored territories terrRels adj.territory ctx.day == .conflict) = false := by
        cases h : territoryRefAnchored territories terrRels adj.territory ctx.day <;> simp_all
      simp only [hpc, hrefNoConf, hnoRefConf, Bool.or_self, Bool.false_eq_true, ↓reduceIte]
      apply tempAdjustment_outside_territory_unmodified basis orgs adj cid art path _ hsched
      · exact hasConflictingRefCases_anchorReferenceCases_false territories terrRels
          adj.referenceTerritories ctx.day ctx.referenceCases hnoRefConf
      · simp only [houtPrimary]
        cases (territoryRefAnchored territories terrRels adj.territory ctx.day).toFactStatus <;> rfl
      · intro rc' hrc' hmem
        unfold anchorReferenceCases at hrc'
        rcases List.mem_map.mp hrc' with ⟨rc, hrc_in, hrc_eq⟩
        subst hrc_eq
        by_cases hlisted : adj.referenceTerritories.contains rc.ref = true
        · simp only [hlisted, ↓reduceIte] at hmem ⊢
          rcases hunanchored rc hrc_in hlisted with hanch | hneg | hrule
          · left; simp [hanch, TerritoryAnchor.toFactStatus, FactStatus.and]
          · left; rw [hneg]; cases (territoryRefAnchored territories terrRels rc.ref ctx.day).toFactStatus <;> rfl
          · right; exact hrule
        · simp only [hlisted]
          left; rfl

/-- Before a temporary adjustment takes effect (`ctx.day < adj.begins`), a nationally
in-force provision remains `.inForceUnmodified` even inside the pilot territory. -/
theorem tempAdjustment_before_begins_unmodified
    (basis : ValidityBasis) (orgs : List OrgRecord) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hsched : adj.validSchedule = true) (hbefore : ctx.day < adj.begins) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx =
      .inForceUnmodified := by
  unfold evaluateAdjustmentApplicability
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · simp only [hsched, Bool.not_true, Bool.false_eq_true, ↓reduceIte]

/-- A temporary regional adjustment can NEVER revive a provision whose nationwide text
validity is not `.inForce` (e.g., `.repealed` or `.notYetInForce`). -/
theorem tempAdjustment_respects_text_notInForce
    (st : ValidityStatus) (basis : ValidityBasis) (orgs : List OrgRecord)
    (adj : TempAdjustment) (cid : String) (art : ArticleId) (path : StructuralPath)
    (ctx : CaseContext) (hne : st ≠ .inForce) :
    evaluateAdjustmentApplicability (.determined st basis) orgs adj cid art path ctx =
      .textNotInForce st := by
  unfold evaluateAdjustmentApplicability
  have hb : (st != .inForce) = true := by simp [bne, hne]
  simp [hb]

/-- After a temporary adjustment expires (`adj.ending ≤ ctx.day`) with no recorded follow-up
disposition (`postExpiry = .noneRecorded`), inside an affected territory the outcome is
`.postExpiryUndetermined` — NEVER presuming continued suspension or unrecorded restoration. -/
theorem tempAdjustment_post_expiry_not_presumed
    (basis : ValidityBasis) (orgs : List OrgRecord) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hcov : adj.targetScope.covers cid art path = true)
    (hmat : adj.matters.contains ctx.matter = true)
    (hsched : adj.validSchedule = true)
    (hnoRefConf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = false)
    (hprim : ctx.inPrimaryTerritory = .established)
    (hauth : checkAdjustmentCreationAuth orgs adj = none)
    (hexp : adj.ending ≤ ctx.day)
    (hnone : adj.postExpiry = .noneRecorded) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx =
      .postExpiryUndetermined adj := by
  have hbeg_lt : adj.begins < adj.ending := by
    unfold TempAdjustment.validSchedule at hsched
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hsched
    exact hsched.1
  have hnot_before : ¬ ctx.day < adj.begins :=
    Nat.not_lt.mpr (Nat.le_trans (Nat.le_of_lt hbeg_lt) hexp)
  have hnot_during : ¬ ctx.day < adj.ending := Nat.not_lt.mpr hexp
  have hmat' : ctx.matter ∈ adj.matters := by simpa using hmat
  unfold evaluateAdjustmentApplicability
  simp [hcov, hmat', hsched, hnoRefConf, hprim, FactStatus.or, hnot_before, hauth, hnot_during, hnone]

/-- Once an explicit restoration decision has taken effect (`postExpiry = .restored eff _`
with `eff ≤ ctx.day`), a nationally in-force provision returns `.inForceUnmodified` even when
pilot-zone boundary membership is `.undetermined` and regardless of whether the former pilot
grantee still exists on `ctx.day` (assuming non-contradictory reference-area inputs). -/
theorem tempAdjustment_restored_unmodified_even_if_territory_unknown
    (basis : ValidityBasis) (orgs : List OrgRecord) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (eff : Day) (basisRef : String)
    (hsched : adj.validSchedule = true)
    (hnoRefConf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = false)
    (hauth : checkAdjustmentCreationAuth orgs adj = none)
    (hrest : adj.postExpiry = .restored eff basisRef)
    (heff : eff ≤ ctx.day) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx =
      .inForceUnmodified := by
  have hsched' := hsched
  unfold TempAdjustment.validSchedule at hsched'
  simp only [hrest, Bool.and_eq_true, decide_eq_true_eq] at hsched'
  have hnot_before : ¬ ctx.day < adj.begins :=
    Nat.not_lt.mpr (Nat.le_trans (Nat.le_of_lt hsched'.1) (Nat.le_trans hsched'.2 heff))
  have hnot_during : ¬ ctx.day < adj.ending :=
    Nat.not_lt.mpr (Nat.le_trans hsched'.2 heff)
  unfold evaluateAdjustmentApplicability
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  split
  · rfl
  · simp only [hsched, hnoRefConf, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases FactStatus.or ctx.inPrimaryTerritory
      (referenceCasesEngaged adj.referenceTerritories ctx.referenceCases) with
    | negated => rfl
    | established => simp only [hauth, hrest, heff, ↓reduceIte]
    | undetermined => simp only [hauth, hrest, heff, ↓reduceIte]

/-- When functional-zone territory membership is undetermined (and no reference area is
established, with non-contradictory reference-area inputs), an active temporary adjustment
stays explicitly `.undetermined` during its term. -/
theorem tempAdjustment_unknown_territory_stays_undetermined
    (basis : ValidityBasis) (orgs : List OrgRecord) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hcov : adj.targetScope.covers cid art path = true)
    (hmat : adj.matters.contains ctx.matter = true)
    (hsched : adj.validSchedule = true)
    (hnoRefConf : hasConflictingRefCases adj.referenceTerritories ctx.referenceCases = false)
    (hprim : ctx.inPrimaryTerritory = .undetermined)
    (hrefNotEst : referenceCasesEngaged adj.referenceTerritories ctx.referenceCases ≠ .established)
    (hge : adj.begins ≤ ctx.day) (hlt : ctx.day < adj.ending)
    (hauthCreate : checkAdjustmentCreationAuth orgs adj = none)
    (hauthActive : checkAdjustmentActiveGrantee orgs adj ctx.day = none) :
    evaluateAdjustmentApplicability (.determined .inForce basis) orgs adj cid art path ctx =
      .undetermined .territoryMembershipUndetermined := by
  have hnot_before : ¬ ctx.day < adj.begins := Nat.not_lt.mpr hge
  have hany : FactStatus.or ctx.inPrimaryTerritory
      (referenceCasesEngaged adj.referenceTerritories ctx.referenceCases) = .undetermined := by
    rw [hprim]
    cases hf : referenceCasesEngaged adj.referenceTerritories ctx.referenceCases
    · exact absurd hf hrefNotEst
    · rfl
    · rfl
  unfold evaluateAdjustmentApplicability
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hcov, hmat, Bool.not_true,
    Bool.or_self, hsched, hnoRefConf, hnot_before, hany, hauthCreate, hlt, hauthActive]

/-- Unrelated adjustment isolation: an adjustment whose target provision or matter does NOT
match `(cid, art, path, ctx.matter)` returns `.inForceUnmodified` WITHOUT consulting the
territory archive, so corrupted unrelated territory records never pollute unrelated queries. -/
theorem evaluateAdjustmentWithTerritories_unrelated_unmodified
    (basis : ValidityBasis) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hunrel : adj.targetScope.covers cid art path = false ∨ adj.matters.contains ctx.matter = false) :
    evaluateAdjustmentWithTerritories (.determined .inForce basis) orgs territories terrRels
      adj cid art path ctx = .inForceUnmodified := by
  unfold evaluateAdjustmentWithTerritories
  rcases hunrel with h1 | h2
  · simp [h1]
  · have h2' : ctx.matter ∉ adj.matters := by simpa using h2
    simp [h2']

/-- A territory-archive `.conflict` on `adj.territory` for a matching provision, matter,
valid schedule, and commenced date propagates as `.conflict` in `evaluateAdjustmentWithTerritories`. -/
theorem evaluateAdjustmentWithTerritories_territory_conflict
    (basis : ValidityBasis) (orgs : List OrgRecord) (territories : List TerritoryRecord)
    (terrRels : List TerritoryRelation) (adj : TempAdjustment)
    (cid : String) (art : ArticleId) (path : StructuralPath) (ctx : CaseContext)
    (hcov : adj.targetScope.covers cid art path = true)
    (hmat : adj.matters.contains ctx.matter = true)
    (hsched : adj.validSchedule = true)
    (hge : adj.begins ≤ ctx.day)
    (hconf : territoryRefAnchored territories terrRels adj.territory ctx.day = .conflict) :
    evaluateAdjustmentWithTerritories (.determined .inForce basis) orgs territories terrRels
      adj cid art path ctx = .conflict := by
  have hnot_before : ¬ ctx.day < adj.begins := Nat.not_lt.mpr hge
  have hmat' : ctx.matter ∈ adj.matters := by simpa using hmat
  unfold evaluateAdjustmentWithTerritories
  simp [hcov, hmat', hsched, hnot_before, hconf]

/-- Soundness of `verifyBoundaryExceptionAt`: any certified exception is backed by a
registered certificate whose `grantId` UNIQUELY resolves in `grants` to `grant`, binding
`ex.authorityRef = grant.grantId`, the atomic 4-tuple
`⟨c.request.matter, ex.kind, ex.ancestorScope, ex.targetScope⟩ ∈ grant.authorizedExceptions`,
interval containment, `c.request.day ∈ [ex.begins, ex.ending)` (with `c.request.day = queryDay`
whenever `queryDay ∈ [ex.begins, ex.ending)`), and full authorization on both `c.request.day`
and `ex.begins`. -/
theorem verifyBoundaryExceptionAt_sound {orgs : List OrgRecord}
    {territories : List TerritoryRecord} {terrRels : List TerritoryRelation}
    {delegations : List DelegationLink} {grants : List AuthorityGrant}
    {certs : List BoundaryExceptionCert} {queryDay : Day} {ex : BoundaryException}
    (h : verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs queryDay ex = true) :
    ∃ c ∈ certs, ∃ grant,
      resolveGrantById grants c.grantId = some grant ∧
      c.exception = ex ∧
      ex.authorityRef = grant.grantId ∧
      grant.authorizedExceptions.contains
        ⟨c.request.matter, ex.kind, ex.ancestorScope, ex.targetScope⟩ = true ∧
      intervalValid ex.begins ex.ending = true ∧
      intervalContainedIn ex.begins ex.ending grant.begins grant.endDay = true ∧
      intervalContains ex.begins ex.ending c.request.day = true ∧
      (intervalContains ex.begins ex.ending queryDay = true → c.request.day = queryDay) ∧
      (∃ rec, evaluateAuthorityWithTerritories orgs territories terrRels grant c.request delegations =
        .authorized grant rec) ∧
      (∃ recB, evaluateAuthorityWithTerritories orgs territories terrRels grant
        { c.request with day := ex.begins } delegations = .authorized grant recB) := by
  unfold verifyBoundaryExceptionAt at h
  obtain ⟨c, hc_mem, hc_ok⟩ := List.any_eq_true.mp h
  cases hres : resolveGrantById grants c.grantId with
  | none => simp [hres] at hc_ok
  | some grant =>
    simp only [hres, Bool.and_eq_true] at hc_ok
    rcases hc_ok with ⟨⟨⟨⟨⟨⟨⟨⟨heq, href⟩, hquad⟩, hval⟩, hcont⟩, hday⟩, hqday⟩, heval1⟩, heval2⟩
    have heq' : c.exception = ex := beq_iff_eq.mp heq
    have href' : ex.authorityRef = grant.grantId := beq_iff_eq.mp href
    have hqday' : intervalContains ex.begins ex.ending queryDay = true → c.request.day = queryDay := by
      intro hin
      simp only [hin, ↓reduceIte, beq_iff_eq] at hqday
      exact hqday
    cases ha1 : evaluateAuthorityWithTerritories orgs territories terrRels grant c.request delegations with
    | authorized g1 rec1 =>
      cases ha2 : evaluateAuthorityWithTerritories orgs territories terrRels grant
          { c.request with day := ex.begins } delegations with
      | authorized g2 rec2 =>
        have hg1 : g1 = grant := by
          unfold evaluateAuthorityWithTerritories at ha1
          cases hta : territoryRefAnchored territories terrRels grant.territory c.request.day with
          | conflict => simp [hta] at ha1
          | _ => simp only [hta] at ha1; exact (evaluateAuthority_authorized_sound ha1).1
        have hg2 : g2 = grant := by
          unfold evaluateAuthorityWithTerritories at ha2
          cases hta : territoryRefAnchored territories terrRels grant.territory ex.begins with
          | conflict => simp [hta] at ha2
          | _ => simp only [hta] at ha2; exact (evaluateAuthority_authorized_sound ha2).1
        rw [hg1] at ha1
        rw [hg2] at ha2
        exact ⟨c, hc_mem, grant, hres, heq', href', hquad, hval, hcont, hday, hqday', ⟨rec1, ha1⟩, ⟨rec2, ha2⟩⟩
      | denied _ => simp [ha2] at heval2
      | undetermined _ => simp [ha2] at heval2
      | conflict => simp [ha2] at heval2
    | denied _ => simp [ha1] at heval1
    | undetermined _ => simp [ha1] at heval1
    | conflict => simp [ha1] at heval1

/-- Every covering scope has active evidence or an exception against one of its
recorded boundaries, with a uniquely resolved grant and its certificate on the query day. -/
theorem resolveProvisionWithOrgCerts_inForce_ancestors_certified
    {orgs : List OrgRecord} {territories : List TerritoryRecord}
    {terrRels : List TerritoryRelation} {delegations : List DelegationLink}
    {grants : List AuthorityGrant} {certs : List BoundaryExceptionCert}
    {exceptions : List BoundaryException} {rows : List ProvisionWindow}
    {cid : String} {art : ArticleId} {path : StructuralPath} {d : Day} {basis : ValidityBasis}
    (h : resolveProvisionWithOrgCerts orgs territories terrRels delegations grants certs
      exceptions rows cid art path d = .determined .inForce basis) :
    ∀ anc ∈ rows, anc.scope.covers cid art path = true →
      ∃ a ∈ rows, a.scope = anc.scope ∧ (a.statusAt d = .inForce ∨
      ∃ ex ∈ exceptions, ex.authorizes
          (verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs d)
          a cid art path d = true ∧ ∃ c ∈ certs, ∃ grant,
        resolveGrantById grants c.grantId = some grant ∧
        c.exception = ex ∧
        c.request.day = d ∧
        grant.authorizedExceptions.contains
          ⟨c.request.matter, ex.kind, ex.ancestorScope, ex.targetScope⟩ = true ∧
        ∃ rec, evaluateAuthorityWithTerritories orgs territories terrRels grant c.request delegations =
          .authorized grant rec) := by
  intro anc hanc_mem hanc_cov
  unfold resolveProvisionWithOrgCerts at h
  obtain ⟨a, ha, hscope, hst | ⟨ex, hex_mem, hex_auth⟩⟩ :=
    resolveProvisionWith_inForce_ancestors_authorized h anc hanc_mem hanc_cov
  · exact ⟨a, ha, hscope, Or.inl hst⟩
  refine ⟨a, ha, hscope, Or.inr ⟨ex, hex_mem, hex_auth, ?_⟩⟩
  unfold BoundaryException.authorizes BoundaryException.applicable at hex_auth
  simp only [Bool.and_eq_true] at hex_auth
  have hver : verifyBoundaryExceptionAt orgs territories terrRels delegations grants certs d ex = true :=
    hex_auth.1.1.1.1.1.1.1.1.1
  have hin : intervalContains ex.begins ex.ending d = true := by
    unfold intervalContains
    simp only [Bool.and_eq_true]
    refine ⟨hex_auth.1.1.2, ?_⟩
    cases he : ex.ending with
    | none => rfl
    | some stop =>
      have hlt := hex_auth.1.2
      simp [he] at hlt
      exact decide_eq_true hlt
  obtain ⟨c, hc_mem, grant, hres, heq, _, hquad, _, _, _, hqday, ⟨rec, ha1⟩, _⟩ :=
    verifyBoundaryExceptionAt_sound hver
  exact ⟨c, hc_mem, grant, hres, heq, hqday hin, hquad, rec, ha1⟩

/-- Two distinct concurrently engaging `TempAdjustment`s on the same provision and case yield `.conflict`. -/
theorem evaluateProvisionApplicability_two_distinct_active_conflict
    (basis : ValidityBasis) (orgs : List OrgRecord)
    (e₁ e₂ : TempAdjustment × CaseContext)
    (cid : String) (art : ArticleId) (path : StructuralPath)
    (h₁ : evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₁.1 cid art path e₁.2 ≠ .inForceUnmodified)
    (h₂ : evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₂.1 cid art path e₂.2 ≠ .inForceUnmodified)
    (hdiff : evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₁.1 cid art path e₁.2 ≠
      evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₂.1 cid art path e₂.2) :
    evaluateProvisionApplicability (.determined .inForce basis) orgs [e₁, e₂] cid art path = .conflict := by
  unfold evaluateProvisionApplicability combineApplicabilities
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, List.map]
  have hb₁ : (evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₁.1 cid art path e₁.2 != .inForceUnmodified) = true := by
    simp [bne, h₁]
  have hb₂ : (evaluateAdjustmentApplicability (.determined .inForce basis) orgs e₂.1 cid art path e₂.2 != .inForceUnmodified) = true := by
    simp [bne, h₂]
  split
  · rfl
  · simp [hb₁, hb₂, dedupApplicabilities, hdiff]

end CnLaw.Organization
