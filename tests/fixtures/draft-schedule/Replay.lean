import Init

namespace DraftPreflight

theorem before_interior_0 :
    ∀ x : Int, (0 ≤ x ∧ x < 10000) → (0 ≤ (x + 1) ∧ (x + 1) < 10000) → (((97 : Int) * x + (0)) / 100) ≤ (((97 : Int) * (x + 1) + (0)) / 100) := by
  intros; omega
#print axioms before_interior_0

theorem before_interior_1 :
    ∀ x : Int, (10000 ≤ x) → (10000 ≤ (x + 1)) → (((90 : Int) * x + (70000)) / 100) ≤ (((90 : Int) * (x + 1) + (70000)) / 100) := by
  intros; omega
#print axioms before_interior_1

theorem before_boundary_0_1 :
    (0 ≤ (9999 : Int) ∧ (9999 : Int) < 10000) ∧ (10000 ≤ (10000 : Int)) ∧ (((97 : Int) * (9999 : Int) + (0)) / 100) ≤ (((90 : Int) * (10000 : Int) + (70000)) / 100) := by
  decide
#print axioms before_boundary_0_1

theorem after_interior_0 :
    ∀ x : Int, (0 ≤ x ∧ x < 10000) → (0 ≤ (x + 1) ∧ (x + 1) < 10000) → (((97 : Int) * x + (0)) / 100) ≤ (((97 : Int) * (x + 1) + (0)) / 100) := by
  intros; omega
#print axioms after_interior_0

theorem after_interior_1 :
    ∀ x : Int, (10000 ≤ x) → (10000 ≤ (x + 1)) → (((90 : Int) * x + (0)) / 100) ≤ (((90 : Int) * (x + 1) + (0)) / 100) := by
  intros; omega
#print axioms after_interior_1

theorem after_drop_0 :
    (0 ≤ (9999 : Int) ∧ (9999 : Int) < 10000) ∧ (10000 ≤ (10000 : Int)) ∧ (((97 : Int) * (9999 : Int) + (0)) / 100) = 9699 ∧ (((90 : Int) * (10000 : Int) + (0)) / 100) = 9000 ∧ (((90 : Int) * (10000 : Int) + (0)) / 100) < (((97 : Int) * (9999 : Int) + (0)) / 100) := by
  decide
#print axioms after_drop_0

theorem schedule_difference :
    (10000 ≤ (10000 : Int)) ∧ (10000 ≤ (10000 : Int)) ∧ (((90 : Int) * (10000 : Int) + (70000)) / 100) = 9700 ∧ (((90 : Int) * (10000 : Int) + (0)) / 100) = 9000 ∧ (((90 : Int) * (10000 : Int) + (70000)) / 100) ≠ (((90 : Int) * (10000 : Int) + (0)) / 100) := by
  decide
#print axioms schedule_difference

theorem schedule_equal_0_0 :
    ∀ x : Int, (0 ≤ x ∧ x < 10000) → (0 ≤ x ∧ x < 10000) → x < 10000 → (((97 : Int) * x + (0)) / 100) = (((97 : Int) * x + (0)) / 100) := by
  intros; first | omega | grind
#print axioms schedule_equal_0_0

end DraftPreflight
