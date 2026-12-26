import CnLaw.Semantics.Economic.PersonalInformation.ImpactAssessment
import CnLaw.Semantics.Economic.PersonalInformation.HandlingChain

namespace CnLaw.Semantics.PersonalInformation.ImpactAssessment
open CnLaw.Organization CnLaw.Semantics.HandlingChain

/-- 旧处理链只传入已定事实和最终保存时长。 -/
def closedFile (a : Assessment) : FileEvidence :=
  ⟨.ofBool a.prior, .ofBool a.recorded, .ofBool a.lawfulProperNecessary,
   .ofBool a.impactAndRisk, .ofBool a.safeguards,
   some (a.reportYears, false), some (a.recordYears, false)⟩

private theorem closed_status (y : Nat) :
    kept.expected (some (y,false)) = .ofBool (decide (3 ≤ y)) := by
  by_cases h : 3 ≤ y
  · simpa [h, FactStatus.ofBool] using (anniversary y false).1.mpr h
  · simpa [h, FactStatus.ofBool] using
      (anniversary y false).2.1.mpr ⟨Nat.lt_of_not_ge h, rfl⟩

private theorem both (x y : Bool) :
    (FactStatus.ofBool x).and (.ofBool y) = .ofBool (x && y) := by
  cases x <;> cases y <;> rfl

theorem closed_agrees (a : Assessment) :
    completeFile (closedFile a) = .ofBool (assessed a) := by
  simp only [completeFile, closedFile, reviewed, LawSource.SourceText.literalModel,
    LegalModel.literal, closed_status, both]
  apply congrArg FactStatus.ofBool
  apply Bool.eq_iff_iff.mpr
  simp [assessment_iff, and_assoc, and_left_comm]

end CnLaw.Semantics.PersonalInformation.ImpactAssessment
