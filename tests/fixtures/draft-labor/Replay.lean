import Init

namespace DraftPreflight

theorem comparison_0 :
    ((50000000 : Nat) ≥ 50000000) ∧ ¬ ((50000000 : Nat) ≥ 200000000) ∧ (∀ x : Nat, ¬ (x ≥ 50000000 ↔ x ≥ 200000000) ↔ 50000000 ≤ x ∧ x < 200000000) := by
  refine ⟨by decide, by decide, ?_⟩; intro x; omega
#print axioms comparison_0

theorem comparison_1 :
    ((100000 : Nat) ≥ 100000) ∧ ¬ ((100000 : Nat) ≥ 500000) ∧ (∀ x : Nat, ¬ (x ≥ 100000 ↔ x ≥ 500000) ↔ 100000 ≤ x ∧ x < 500000) := by
  refine ⟨by decide, by decide, ?_⟩; intro x; omega
#print axioms comparison_1

theorem comparison_2 :
    ¬ ((500001 : Nat) ≤ 500000) ∧ ((500001 : Nat) ≤ 1000000) ∧ (∀ x : Nat, ¬ (x ≤ 500000 ↔ x ≤ 1000000) ↔ 500001 ≤ x ∧ x < 1000001) := by
  refine ⟨by decide, by decide, ?_⟩; intro x; omega
#print axioms comparison_2

end DraftPreflight
