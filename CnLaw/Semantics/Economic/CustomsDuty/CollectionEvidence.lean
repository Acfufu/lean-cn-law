import CnLaw.Semantics.Economic.CustomsDuty.Collection

/-!
# 关税原产地认定、暂定税率与退税时限的证据边界

[《中华人民共和国关税法》](https://www.mof.gov.cn/jrttts/202404/t20240429_3933790.htm)（2024-12-01 起施行的版本）。
分开检验原产地候选、税率资格与税率数值。区分暂定税率未核、确认不存在和确有数值。退税申请、查实并通知、办理手续各自保留独立起点。
-/

namespace CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence
open CnLaw.Organization
open CnLaw.Semantics.CustomsDuty.Collection

theorem origin_failure (s r w m c : FactStatus) :
    origin.expected s r w m c = .negated ↔
      (s = .established ∧ r = .negated) ∨
        (s = .negated ∧ w = .negated ∧ (m = .negated ∨ m = .established ∧ c = .negated)) := by
  cases s with
  | established => simp [origin]
  | undetermined => simp [origin]
  | negated => cases w <;> cases m <;> simp [origin]

theorem mfn_excluded (w r d : FactStatus) :
    mfnEligible.expected w r d = .negated ↔
      w = .negated ∧ r = .negated ∧ d = .negated := by
  simp only [mfnEligible, FactStatus.or_eq_negated_iff, and_assoc]

theorem agreement_failures (a b c d : FactStatus) :
    (treatyEligible.expected a b = .negated ↔ a = .negated ∨ b = .negated) ∧
    (preferenceEligible.expected c d = .negated ↔ c = .negated ∨ d = .negated) := by
  exact ⟨FactStatus.and_eq_negated_iff .., FactStatus.and_eq_negated_iff ..⟩

theorem ordinary_available (u o : FactStatus) :
    ordinaryEligible.expected u o = .established ↔
      u = .established ∨ (u = .negated ∧ o = .established) := by
  cases u <;> simp [ordinaryEligible]

theorem ordinary_excluded (u o : FactStatus) :
    ordinaryEligible.expected u o = .negated ↔ u = .negated ∧ o = .negated := by
  cases u <;> simp [ordinaryEligible]

theorem interim_unknown (a m : Nat) (i : Option (Option Nat)) :
    ordinaryRate.expected a i = some a ∧
      (treatyRate.expected a m i = none ↔ i = none) ∧
      (mfnRate.expected a i = none ↔ i = none) ∧
      (preferenceRate.expected a i = none ↔ i = none) ∧
      (exportRate.expected a i = none ↔ i = none) := by
  cases i with
  | none => simp [ordinaryRate, treatyRate, mfnRate, preferenceRate, exportRate]
  | some v => cases v <;> simp [ordinaryRate, treatyRate, mfnRate, preferenceRate, exportRate]

theorem treaty_reduction (a m : Nat) (i : Option (Option Nat)) :
    (∃ x, treatyRate.expected a m i = some x ∧ x < a) ↔
      (i = some none ∧ m < a) ∨ (∃ v, i = some (some v) ∧ v < a) := by
  cases i with
  | none => simp [treatyRate]
  | some v => cases v <;> simp [treatyRate] <;> omega

theorem higher_interim (a m v : Nat) (h : a < v) :
    mfnRate.expected a (some (some v)) = some v ∧
    exportRate.expected a (some (some v)) = some v ∧
    preferenceRate.expected a (some (some v)) = some a ∧
    treatyRate.expected a m (some (some v)) = some a := by
  simp [mfnRate, exportRate, preferenceRate, treatyRate, Nat.min_eq_left (Nat.le_of_lt h)]

theorem filing_failure (f : Refund) :
    (refund.expected f).1 = .negated ↔ f.writtenToCustoms = .negated ∨
      ∃ n, f.filingYearsFromPayment = some n ∧ 3 < n := by
  cases h : f.filingYearsFromPayment <;>
    simp [refund, h, FactStatus.and_eq_negated_iff, withinLimit, FactStatus.ofBool_eq_negated_iff]

theorem agency_failure (f : Refund) :
    (refund.expected f).2.1 = .negated ↔
      (∃ v, f.verificationDaysFromAcceptance = some v ∧ 30 < v) ∨
      (∃ n, f.noticeDaysFromAcceptance = some n ∧ 30 < n) := by
  have late (t : Option Nat) :
      withinLimit 30 t = .negated ↔ ∃ n, t = some n ∧ 30 < n := by
    cases t <;> simp [withinLimit, FactStatus.ofBool_eq_negated_iff]
  simp only [refund, FactStatus.and_eq_negated_iff, late]

theorem handling_failure (f : Refund) :
    (refund.expected f).2.2 = .negated ↔
      ∃ m, f.handlingMonthsFromReceipt = some m ∧ 3 < m := by
  cases h : f.handlingMonthsFromReceipt <;>
    simp [refund, h, withinLimit, FactStatus.ofBool_eq_negated_iff]

end CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence
