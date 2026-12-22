import CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFiling

/-!
# 车辆购置税排量、申报期限与登记先后在缺证时的判断

[《中华人民共和国车辆购置税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193038/content.html)（2019-07-01 起施行的版本）。
无效排量本身不能排除超过门槛，已核实的逾期缴税足以排除按期申报缴纳。把排量与期限的肯定条件扩展到全部可选输入，补齐否定条件，分别核实重复征税限制、申报地点及登记前缴税。
-/

namespace CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFiling

theorem motorcycle_established_iff (a u : FactStatus) (q : Option (Nat × Nat)) :
    motorcycle.expected a u q = .established ↔
      a = .established ∧ u = .established ∧
      ∃ n d, q = some (n, d) ∧ 0 < d ∧ 150 * d < n := by
  rcases q with _ | ⟨n, d⟩ <;> simp [motorcycle, FactStatus.and_eq_established_iff, and_assoc]
  by_cases h : n = 0 ∨ d = 0
  · rcases h with rfl | rfl <;> simp
  · have hd : 0 < d := by omega
    simp [h, hd]

theorem motorcycle_negated_iff (a u : FactStatus) (q : Option (Nat × Nat)) :
    motorcycle.expected a u q = .negated ↔
      a = .negated ∨ u = .negated ∨
      ∃ n d, q = some (n, d) ∧ 0 < n ∧ 0 < d ∧ n ≤ 150 * d := by
  rcases q with _ | ⟨n, d⟩ <;> simp [motorcycle, FactStatus.and_eq_negated_iff, and_assoc]
  by_cases h : n = 0 ∨ d = 0
  · rcases h with rfl | rfl <;> simp
  · have hn : 0 < n := by omega
    have hd : 0 < d := by omega
    simp [h, hn, hd]

theorem displacement_three_outcomes (d : Nat) (hd : 0 < d) :
    motorcycle.expected .established .established (some (150 * d, d)) = .negated ∧
    motorcycle.expected .established .established (some (150 * d + 1, d)) = .established ∧
    motorcycle.expected .established .established (some (0, d)) = .undetermined := by
  refine ⟨threshold_excluded d hd, ?_, ?_⟩
  · exact (motorcycle_iff _ _ _ _ (Nat.succ_pos _) hd).mpr ⟨rfl, rfl, Nat.lt_succ_self _⟩
  · simp [motorcycle, FactStatus.established_and]

theorem repeat_bar_negated_iff (acquired taxed : FactStatus) :
    repeatBar.expected acquired taxed = .negated ↔
      acquired = .negated ∨ taxed = .negated := by
  exact FactStatus.and_eq_negated_iff acquired taxed

theorem filing_office_negated_iff (r v p : FactStatus) :
    filingOffice.expected r v p = .negated ↔
      (r = .established ∧ v = .negated) ∨
      (r = .negated ∧ p = .negated) ∨ (v = .negated ∧ p = .negated) := by
  cases r <;> cases v <;> cases p <;> decide

theorem period_established_iff (days : Option Nat) :
    withinPeriod.expected days = .established ↔ ∃ n, days = some n ∧ n ≤ 60 := by
  cases days <;> simp [withinPeriod]

theorem period_negated_iff (days : Option Nat) :
    withinPeriod.expected days = .negated ↔ ∃ n, days = some n ∧ 60 < n := by
  cases days <;> simp [withinPeriod]

theorem timely_established_iff (filed paid : Option Nat) :
    timely.expected filed paid = .established ↔
      (∃ f, filed = some f ∧ f ≤ 60) ∧ (∃ p, paid = some p ∧ p ≤ 60) := by
  simp only [timely, FactStatus.and_eq_established_iff, period_established_iff]

theorem timely_negated_iff (filed paid : Option Nat) :
    timely.expected filed paid = .negated ↔
      (∃ f, filed = some f ∧ 60 < f) ∨ (∃ p, paid = some p ∧ 60 < p) := by
  simp only [timely, FactStatus.and_eq_negated_iff, period_negated_iff]

theorem registration_order_negated_iff (order : Option Ordering) :
    registrationOrder.expected order = .negated ↔
      order = some .eq ∨ order = some .gt := by
  rcases order with _ | (_ | _ | _) <;> decide

theorem late_payment_before_registration (filed : Option Nat) (p : Nat) (h : 60 < p) :
    timely.expected filed (some p) = .negated ∧
    registrationOrder.expected (some .lt) = .established := by
  exact ⟨(timely_negated_iff _ _).mpr (.inr ⟨p, rfl, h⟩), rfl⟩

end CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence
