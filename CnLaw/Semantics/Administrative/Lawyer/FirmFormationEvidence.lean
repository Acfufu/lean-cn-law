import CnLaw.Semantics.Administrative.Lawyer.FirmFormation

/-!
# 律师事务所设立条件中的缺失证据与确定不达标

[《中华人民共和国律师法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061)（2026-09-01 起施行的版本）。
分别刻画共同条件、合伙所、个人所和分所门槛的否定条件，区分没有年限材料与材料已经证明年限不足。
-/

namespace CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence
open CnLaw.Organization
open CnLaw.Semantics.Administrative.Lawyer.FirmFormation

theorem common_failure (a : Application) :
    common.expected a = .negated ↔
      (a.nameAddressCharter = .negated ∨ a.qualifiedLawyers = .negated) ∨
      (a.experiencedFounders = .negated ∨ a.anySuspended = .established) ∨
        a.sufficientAssets = .negated := by
  simp only [common, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem suspension_is_decisive (s : FactStatus) :
    common.expected ⟨.established, .established, .established, s, .established⟩ = s.not := by
  cases s <;> rfl

theorem known_partnership_failure (a : Application) (p y : Nat) :
    partnership.expected a (some p) (some y) = .negated ↔
    common.expected a = .negated ∨ p < 3 ∨ y < 3 := by
  change (common.expected a).and ((FactStatus.ofBool (decide (3 ≤ p))).and
    (.ofBool (decide (3 ≤ y)))) = .negated ↔ _
  simp only [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff,
    decide_eq_false_iff_not, Nat.not_le]

theorem missing_partner_count (a : Application) (y : Nat) :
    partnership.expected a none (some y) = .negated ↔
    common.expected a = .negated ∨ y < 3 := by
  change (common.expected a).and (FactStatus.undetermined.and
    (.ofBool (decide (3 ≤ y)))) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem missing_partner_experience (a : Application) (p : Nat) :
    partnership.expected a (some p) none = .negated ↔
    common.expected a = .negated ∨ p < 3 := by
  change (common.expected a).and ((FactStatus.ofBool (decide (3 ≤ p))).and
    .undetermined) = .negated ↔ _
  simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem individual_failure (a : Application) (y : Option Nat) :
    individual.expected a y = .negated ↔ common.expected a = .negated ∨
      ∃ n, y = some n ∧ n < 5 := by
  cases y with
  | none =>
    change (common.expected a).and .undetermined = .negated ↔ _
    simp [FactStatus.and_eq_negated_iff]
  | some n =>
    change (common.expected a).and (.ofBool (decide (5 ≤ n))) = .negated ↔ _
    simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem missing_years_both (a : Application) (ok :
    (a.nameAddressCharter = .established ∧ a.qualifiedLawyers = .established) ∧
    (a.experiencedFounders = .established ∧ a.anySuspended = .negated) ∧
      a.sufficientAssets = .established) :
    (individual.expected a none, partnership.expected a (some 3) none) =
      (.undetermined, .undetermined) := by
  change ((common.expected a).and .undetermined, (common.expected a).and .undetermined) = _
  rw [(common_iff a).mpr ok]
  rfl

theorem branch_failure (f : FactStatus) (y n : Option Nat) :
    branchThreshold.expected f y n = .negated ↔
    f = .negated ∨ (∃ a, y = some a ∧ a < 3) ∨ (∃ c, n = some c ∧ c < 20) := by
  cases y with
  | none =>
    cases n with
    | none =>
      change f.and .undetermined = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff]
    | some k =>
      change f.and (FactStatus.undetermined.and (.ofBool (decide (20 ≤ k)))) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]
  | some a =>
    cases n with
    | none =>
      change f.and ((FactStatus.ofBool (decide (3 ≤ a))).and .undetermined) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]
    | some k =>
      change f.and ((FactStatus.ofBool (decide (3 ≤ a))).and (.ofBool (decide (20 ≤ k)))) = .negated ↔ _
      simp [FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff]

theorem short_staff_dominates (f : FactStatus) :
    branchThreshold.expected f none (some 19) = .negated := by
  exact (branch_failure ..).mpr (.inr (.inr ⟨19, rfl, by decide⟩))

theorem unknown_form (a n : Nat) (ya : 3 ≤ a) (staff : 20 ≤ n) :
    branchThreshold.expected .undetermined (some a) (some n) = .undetermined := by
  change FactStatus.undetermined.and ((FactStatus.ofBool (decide (3 ≤ a))).and
    (.ofBool (decide (20 ≤ n)))) = _
  simp only [decide_eq_true ya, decide_eq_true staff]
  rfl

end CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence
