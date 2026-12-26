import CnLaw.Semantics.Constitutional.Election.BallotCount
import CnLaw.Semantics.Constitutional.Election.SingleSeat

/-! 《选举法》第44条（2020年修正）单席模型对照。
旧模块依赖全国层定位，故在示例层将其四类票接入逐票核对。 -/
namespace CnLaw.Semantics.Constitutional.Election.BallotCount
open CnLaw SingleSeatElection

def expand : LegalModel (Papers → List Nat) :=
  fourTypes.withExpected (fun t => fourTypes.expected t.a t.b t.neither t.both)

theorem single_counts (t : Papers) :
    (expand.expected t).length = SingleSeatElection.cast t ∧
    (discarded.expected 1 (expand.expected t)).length = t.both :=
  four_counts t.a t.b t.neither t.both

theorem single_excess (r : Round) (n p : Nat) (t : Papers) (hn : 0 < n) (hp : p ≤ n) :
    assess r n p t = .excessPapers ↔ total.expected p (expand.expected t).length = false := by
  rw [excess_iff, (total_boundary _ _).2, (single_counts t).1]
  simp [hn, hp]

end CnLaw.Semantics.Constitutional.Election.BallotCount
