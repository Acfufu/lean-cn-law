import CnLaw.Semantics.Economic.ResourceTax.ReliefConditions

/-!
# 资源税减征中区分门槛未达、核算未明与已查实不符

[《中华人民共和国资源税法》](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/zys/202005/t453526.html)（2020-09-01 起施行的版本）。
核算证据不足时，已达标的天然气项目可以保留待查，两条数值门槛都未达到的项目则能排除。把单独核算和准确提供分别接入天然气与衰竭期矿山的原有减征判断，同时检验连续生产、地方权限及储量比例的排除条件。
-/

namespace CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.ResourceTax.ReliefConditions

theorem continuous_use_excluded_iff (taxable direct physical : FactStatus) :
    continuousUse.expected taxable direct physical = .negated ↔
      taxable = .negated ∨ direct = .negated ∨ physical = .negated := by
  simp only [continuousUse, FactStatus.and_eq_negated_iff]

theorem reserve_failed_iff (design initial remaining : Nat) :
    byReserve.expected design initial remaining = some false ↔
      0 < initial ∧ (design ≤ 180 ∨ initial < 5 * remaining) := by
  by_cases h : initial = 0
  · simp [byReserve, h]
  · simp [byReserve, h]
    omega

theorem gas_excluded_iff (s d : Nat) (a : FactStatus) :
    gasReduction.expected s d a = .negated ↔
      (s < 30000 ∧ d ≤ 30000) ∨ a = .negated := by
  by_cases h : 30000 ≤ s ∨ 30000 < d
  · have k : ¬ (s < 30000 ∧ d ≤ 30000) := by omega
    simp [gasReduction, h, k]
  · have k : s < 30000 ∧ d ≤ 30000 := by omega
    simp [gasReduction, h, k]

theorem mine_excluded_iff (depleted accounting restrictions : FactStatus) :
    mineReduction.expected depleted accounting restrictions = .negated ↔
      depleted = .negated ∨ accounting = .negated ∨ restrictions = .negated := by
  simp only [mineReduction, FactStatus.and_eq_negated_iff]

theorem provincial_ground_excluded_iff (loss associated lowGrade tailings : FactStatus) :
    provincialGround.expected loss associated lowGrade tailings = .negated ↔
      loss = .negated ∧ associated = .negated ∧ lowGrade = .negated ∧
      tailings = .negated := by
  simp only [provincialGround, FactStatus.or_eq_negated_iff]

theorem records_failed_iff (separate accurate : FactStatus) :
    records.expected separate accurate = .negated ↔
      separate = .negated ∨ accurate = .negated := by
  exact FactStatus.and_eq_negated_iff separate accurate

theorem gas_pending_iff (s d : Nat) (separate accurate : FactStatus) :
    gasReduction.expected s d (records.expected separate accurate) = .undetermined ↔
      (30000 ≤ s ∨ 30000 < d) ∧
      ((separate = .undetermined ∧ accurate ≠ .negated) ∨
        (separate ≠ .negated ∧ accurate = .undetermined)) := by
  by_cases h : 30000 ≤ s ∨ 30000 < d <;>
    simp [gasReduction, h, records, FactStatus.and_eq_undetermined_iff]

theorem mine_with_records_excluded_iff (depleted separate accurate restrictions : FactStatus) :
    mineReduction.expected depleted (records.expected separate accurate) restrictions =
      .negated ↔
      depleted = .negated ∨ (separate = .negated ∨ accurate = .negated) ∨
        restrictions = .negated := by
  rw [mine_excluded_iff, records_failed_iff]

theorem depth_opens_pending_claim (s : Nat) (h : s < 30000) :
    gasReduction.expected s 30000 (records.expected .established .undetermined) = .negated ∧
    gasReduction.expected s 30001 (records.expected .established .undetermined) =
      .undetermined := by
  exact ⟨(gas_excluded_iff _ _ _).mpr (.inl ⟨h, Nat.le_refl _⟩),
    (gas_pending_iff _ _ _ _).mpr ⟨.inr (by decide), .inr ⟨by decide, rfl⟩⟩⟩

end CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence
