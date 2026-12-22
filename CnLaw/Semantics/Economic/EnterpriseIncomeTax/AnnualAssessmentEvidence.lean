import CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessment

/-!
# 企业所得税的捐赠结转、亏损延长与申报期限

[《中华人民共和国企业所得税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html)（2018-12-29 起施行的版本）。
区分捐赠不得扣除、未扣额的结转期和实际可用额度。亏损延长按可用年度逐一核对资格。预缴、汇算清缴分别核实适用周期和对应起算点。
-/

namespace CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence
open CnLaw.Organization
open CnLaw.Semantics.EnterpriseIncomeTax.AnnualAssessment

theorem fresh_zero (p : Int) (o n : Nat) :
    (deduction.expected p o n).2 = 0 ↔ n = 0 ∨ p.toNat * 12 ≤ o * 100 := by
  simp only [deduction]
  omega

theorem partly_used (p : Int) (o n : Nat) :
    (0 < (deduction.expected p o n).2 ∧ (deduction.expected p o n).2 < n * 100) ↔
    o * 100 < p.toNat * 12 ∧ p.toNat * 12 < (o + n) * 100 := by
  simp only [deduction]
  omega

theorem donation_gate (q : FactStatus) (a : Nat) :
    ((donationWindow.expected q a).1 = .negated ↔ q = .established) ∧
    ((donationWindow.expected q a).2 = .established ↔ q = .established ∧ 0 < a ∧ a ≤ 3) := by
  simp only [donationWindow, FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff,
    FactStatus.ofBool_eq_established_iff, decide_eq_true_iff, and_self]

theorem carry_excluded (q : FactStatus) (a : Nat) :
    (donationWindow.expected q a).2 = .negated ↔ q = .negated ∨ a = 0 ∨ 3 < a := by
  simp only [donationWindow, FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff,
    decide_eq_false_iff_not]
  exact or_congr Iff.rfl (by omega)

theorem expiry_without_prohibition (a : Nat) (late : 3 < a) :
    donationWindow.expected .undetermined a = (.undetermined, .negated) := by
  apply Prod.ext
  · rfl
  · exact (carry_excluded ..).mpr (.inr (.inr late))

theorem extension_excluded (y t : Nat) (q : Nat → FactStatus)
    (afterFive : y + 5 < t) (inTen : t ≤ y + 10) :
    lossWindow.expected y t q = .negated ↔
      ∀ yr, y < yr → yr ≤ y + 5 → 2018 ≤ yr → q yr = .negated := by
  have outside : ¬ (t ≤ y ∨ y + 10 < t) := by omega
  have term (n : Nat) :
      (if 2018 ≤ n then q n else FactStatus.negated) = .negated ↔
      (2018 ≤ n → q n = .negated) := by
    by_cases h : 2018 ≤ n <;> simp [h]
  simp only [lossWindow, ite_eq_right outside, ite_eq_right (Nat.not_le.mpr afterFive),
    List.foldl_cons, List.foldl_nil, FactStatus.or_eq_negated_iff, term, true_and]
  constructor
  · rintro ⟨⟨⟨⟨a, b⟩, c⟩, d⟩, e⟩ yr lo hi
    have yrs : yr = y+1 ∨ yr = y+2 ∨ yr = y+3 ∨ yr = y+4 ∨ yr = y+5 := by omega
    rcases yrs with rfl | rfl | rfl | rfl | rfl <;> assumption
  · intro h
    exact ⟨⟨⟨⟨h _ (by omega) (by omega), h _ (by omega) (by omega)⟩,
      h _ (by omega) (by omega)⟩, h _ (by omega) (by omega)⟩, h _ (by omega) (by omega)⟩

theorem single_year (t : Nat) (q : Nat → FactStatus) (lo : 2019 ≤ t) (hi : t ≤ 2023) :
    lossWindow.expected 2013 t q = q 2018 := by
  have outside : ¬ (t ≤ 2013 ∨ 2013 + 10 < t) := by omega
  simp only [lossWindow, ite_eq_right outside, ite_eq_right (show ¬ t ≤ 2013 + 5 by omega)]
  cases h : q 2018 <;> simp [List.foldl, h, FactStatus.or]

theorem monthly_failure (m q : Option Nat) :
    advance.expected (some .monthly) m q = .negated ↔ ∃ d, m = some d ∧ 15 < d := by
  cases m <;> simp [advance, FactStatus.ofBool_eq_negated_iff]

theorem quarter_failure (m q : Option Nat) :
    advance.expected (some .quarterly) m q = .negated ↔ ∃ d, q = some d ∧ 15 < d := by
  cases q <;> simp [advance, FactStatus.ofBool_eq_negated_iff]

theorem annual_failure (m : Option Nat) :
    annual.expected m = .negated ↔ ∃ k, m = some k ∧ 5 < k := by
  cases m <;> simp [annual, FactStatus.ofBool_eq_negated_iff]

theorem settlement_failure (e : FactStatus) (m d : Option Nat) :
    settlement.expected e m d = .negated ↔
    (e = .established ∧ ∃ k, d = some k ∧ 60 < k) ∨
      (e = .negated ∧ ∃ k, m = some k ∧ 5 < k) := by
  cases e <;> cases d <;> simp [settlement, annual_failure, FactStatus.ofBool_eq_negated_iff]

end CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence
