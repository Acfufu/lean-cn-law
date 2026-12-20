import CnLaw.Semantics.CivilCommercial.Contracts.PropertyRenewal
import CnLaw.Kernel.InterpretationReview
import CnLawNormVerify.Discovery
import CnLawNormVerify.ReviewReadings

/- Local probe. Only compiled declarations are used. No vote is created. -/
open Lean CnLaw CnLaw.Interpretation CnLaw.Semantics.PropertyRenewal

-- Independent targets: equality after evaluating the example is not enough.
-- In particular, even a theorem about another notice returning .yes must not pass.
private def endpointGoal : Prop :=
  refusalNotice zeroDayEndpoint = .no ∧ refusalNoticeAlternative zeroDayEndpoint = .yes

private def beforeGoal : Prop :=
  refusalNoticeAlternative { zeroDayEndpoint with noticePhase := .before } = .yes

private def domainGoal : Prop :=
  DisagreeOn agreedNoticeDomain strictNoticeCandidate.holds endpointNoticeCandidate.holds

private def checkTarget (proof goal : Name) : CoreM Unit := do
  let .thmInfo thm ← getConstInfo proof | throwError "expected theorem {proof}"
  let .defnInfo target ← getConstInfo goal | throwError "expected target {goal}"
  unless thm.type.cleanupAnnotations == target.value.cleanupAnnotations do
    throwError "wrong target for {proof}: expected {target.value}, got {thm.type}"
  for ax in ← collectAxioms proof do
    unless #[``propext, ``Classical.choice, ``Quot.sound].contains ax do
      throwError "unexpected axiom in {proof}: {ax}"

private def left := strictNoticeCandidateBinding.expected
private def right := endpointNoticeCandidateBinding.expected.1

-- The two LegalModel payloads have different types. Link their predicates
-- for every case, not just for the witness at which they differ.
example : left = strictNoticeCandidate ∧ right = endpointNoticeCandidate ∧
    left.applies = agreedNoticeDomain ∧ right.applies = agreedNoticeDomain ∧
    left.holds = (fun c => refusalNotice c = .yes) ∧
    right.holds = (fun c => refusalNoticeAlternative c = .yes) ∧
    endpointNoticeCandidateBinding.expected.2 = refusalNoticeAlternative :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

example : strictNoticeCandidateBinding.reading.source = sourceArt947p2 ∧
    endpointNoticeCandidateBinding.reading.source = sourceArt947p2 ∧
    left.status = .unverified ∧ right.status = .unverified :=
  ⟨rfl, rfl, rfl, rfl⟩

example : zeroDayEndpoint = (⟨.yes, .before, .yes, .yes, .atExpiry, some 0, .agreed 0⟩ : RefusalCase) ∧
    left.applies zeroDayEndpoint ∧ right.applies zeroDayEndpoint ∧
    ¬ left.holds zeroDayEndpoint ∧ right.holds zeroDayEndpoint := by
  obtain ⟨no, yes⟩ := art947_endpoint_interpretation_difference
  refine ⟨rfl, ⟨rfl, 0, rfl⟩, ⟨rfl, 0, rfl⟩, ?_, yes⟩
  change ¬ refusalNotice zeroDayEndpoint = .yes
  rw [no]
  decide

example :
    let c := { zeroDayEndpoint with noticePhase := .before }
    left.applies c ∧ right.applies c ∧ left.holds c ∧ right.holds c :=
  ⟨⟨rfl, 0, rfl⟩, ⟨rfl, 0, rfl⟩, rfl, art947_before_zero_lead⟩

private def proofs := [(``art947_endpoint_interpretation_difference, ``endpointGoal),
                       (``art947_before_zero_lead, ``beforeGoal),
                       (``art947_endpoint_disagreement, ``domainGoal)]

private def checkTargets : CoreM Unit := do
  for (proof, goal) in proofs do checkTarget proof goal

private def emitSide {α : Type} (decl : Name) (m : LegalModel α)
    (select : α → Candidate RefusalCase) (revision : String) : IO Unit := do
  let candidate := select m.expected
  let target := ReviewTarget.ofCandidate m.reading decl.toString revision candidate
  let .reading name (some (provision, id)) := target.subject | throw <| IO.userError "missing candidate"
  unless target.subject.valid do throw <| IO.userError "invalid candidate"
  CnLawNormVerify.ReviewReadings.emit name m
  IO.println ("target:" ++ (Json.mkObj [
    ("declaration", toJson name), ("revision", toJson target.revision),
    ("provision", toJson provision), ("candidate", toJson id),
    ("current", toJson candidate.isCurrent)]).compress)

private def observation (c : RefusalCase) : Json :=
  Json.mkObj [("strict", toJson (reprStr (refusalNotice c))),
              ("endpoint", toJson (reprStr (endpointNoticeCandidateBinding.expected.2 c)))]

private def emitReview (args : List String) : IO Unit := do
  let [rev] := args | throw <| IO.userError "expected revision"
  emitSide ``strictNoticeCandidateBinding strictNoticeCandidateBinding id rev
  emitSide ``endpointNoticeCandidateBinding endpointNoticeCandidateBinding Prod.fst rev
  IO.println ("observations:" ++ (Json.mkObj [
    ("atExpiry", observation zeroDayEndpoint),
    ("before", observation { zeroDayEndpoint with noticePhase := .before })]).compress)
  IO.println ("proofs:" ++ (toJson (proofs.map fun p => p.1.toString)).compress)
