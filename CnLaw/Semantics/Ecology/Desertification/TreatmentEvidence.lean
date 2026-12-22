import CnLaw.Semantics.Ecology.Desertification.Treatment

/-!
# 防沙治沙法中验收状态对责令改正与拟并罚金额核验的影响

[《中华人民共和国防沙治沙法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml)（2018-10-26 起施行的版本）。
分别核对营利性治沙的方案义务、验收后的两项义务和两种违法事由。原证明已区分继续治理义务待核与未触发。仅凭发证义务的成立条件，仍可能把验收资料缺失误判为已排除发证义务。再将违法判断接到机关资格和以分计的拟并罚金额，检验哪一环已足以排除适用。
-/

namespace CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence
open CnLaw.Organization
open CnLaw.Semantics.Desertification

theorem planBreach_negated_iff (p f : FactStatus) :
    planBreach p f = .negated ↔ p = .negated ∨ f = .established := by
  simp only [planBreach, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem certificate_negated_iff (c : FactStatus) (r : Inspection) :
    (duties c r).issueCertificate = .negated ↔ r = .pending ∨ r = .failed := by
  cases r <;> simp [duties]

theorem continuation_negated_iff (c : FactStatus) (r : Inspection) :
    (duties c r).continueTreatment = .negated ↔ r = .pending ∨ r = .passed := by
  cases r <;> simp [duties]

theorem inspection_evidence_gap (c : FactStatus) (r : Inspection) :
    (duties c r).applyForInspection = c ∧
      (((duties c r).issueCertificate = .undetermined ∧
        (duties c r).continueTreatment = .undetermined) ↔ r = .unknown) := by
  cases r <;> simp [duties]

theorem violation_negated_iff (p f : FactStatus) (r : Inspection) (k : FactStatus) :
    violation p f r k = .negated ↔
      (p = .negated ∨ f = .established) ∧
        ((r = .pending ∨ r = .passed) ∨ k = .established) := by
  simp only [violation, FactStatus.or_eq_negated_iff, planBreach_negated_iff,
    FactStatus.and_eq_negated_iff, continuation_negated_iff, FactStatus.not_eq_negated_iff]

theorem order_negated_iff (a p f : FactStatus) (r : Inspection) (k : FactStatus) :
    orderToStopAndCorrect a (violation p f r k) = .negated ↔
      a = .negated ∨ ((p = .negated ∨ f = .established) ∧
        ((r = .pending ∨ r = .passed) ∨ k = .established)) := by
  rw [orderToStopAndCorrect, FactStatus.and_eq_negated_iff, violation_negated_iff]

theorem inspection_changes_second_ground (p : FactStatus) :
    violation p .established .pending .negated = .negated ∧
    violation p .established .unknown .negated = .undetermined ∧
    violation p .established .failed .negated = .established := by
  cases p <;> decide

theorem fine_negated_iff (o : FactStatus) (costFen amountFen : Nat) :
    additionalFine o (some costFen) amountFen = .negated ↔
      o = .negated ∨ amountFen < costFen ∨ 3 * costFen < amountFen := by
  rw [additionalFine, FactStatus.and_eq_negated_iff]
  by_cases h : costFen ≤ amountFen ∧ amountFen ≤ 3 * costFen
  · simp [h, FactStatus.ofBool, Nat.not_lt.mpr h.1, Nat.not_lt.mpr h.2]
  · have out : amountFen < costFen ∨ 3 * costFen < amountFen := by omega
    simp [h, FactStatus.ofBool, out]

theorem proposed_fine_conditions (a p f k : FactStatus) (r : Inspection)
    (costFen amountFen : Nat) :
    additionalFine (orderToStopAndCorrect a (violation p f r k))
        (some costFen) amountFen = .established ↔
      (a = .established ∧ ((p = .established ∧ f = .negated) ∨
        (r = .failed ∧ k = .negated))) ∧ costFen ≤ amountFen ∧ amountFen ≤ 3 * costFen := by
  rw [fine_iff, order_iff]

theorem unresolved_authority_at_cap (r : Inspection) (k : FactStatus) (costFen : Nat) :
    let order := orderToStopAndCorrect .undetermined (violation .established .negated r k)
    additionalFine order (some costFen) (3 * costFen) = .undetermined ∧
    additionalFine order (some costFen) (3 * costFen + 1) = .negated := by
  have v : violation .established .negated r k = .established :=
    (violation_iff _ _ _ _).2 (.inl ⟨rfl, rfl⟩)
  simp [v, orderToStopAndCorrect, additionalFine, FactStatus.ofBool, FactStatus.and,
    show costFen ≤ 3 * costFen by omega, show ¬ 3 * costFen + 1 ≤ 3 * costFen by omega]

end CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence
