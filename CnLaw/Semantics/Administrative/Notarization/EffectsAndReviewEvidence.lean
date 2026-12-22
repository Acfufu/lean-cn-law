import CnLaw.Semantics.Administrative.Notarization.EffectsAndReview

/-!
# 公证法中执行、复查与直接起诉的证据边界

[《中华人民共和国公证法》](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml)（2018-01-01 起施行的版本）。
对照公证证明力、执行申请、裁定义务、送达和复查的否定条件。分别刻画撤销并公告与单纯更正，证明通常直接起诉例外仍取决于实际裁定。
-/

namespace CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence
open CnLaw.Organization
open CnLaw.Semantics.Notarization.EffectsAndReview

theorem reliance_negated_iff (covered certified sufficient : FactStatus) :
    evidence.expected covered certified sufficient = .negated ↔
      covered = .negated ∨ certified = .negated ∨ sufficient = .established := by
  simp [evidence, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem enforcement_negated_iff (d : DebtInstrument) :
    enforcement.expected d = .negated ↔
      d.certified = .negated ∨ d.performanceDue = .negated ∨
      d.undertakingRecorded = .negated ∨
      (d.nonperformance = .negated ∧ d.improperPerformance = .negated) := by
  simp [enforcement, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff, or_assoc]

theorem refusal_duty_bounds (inReview errorFound : FactStatus) :
    (refusal.expected inReview errorFound = .established ↔
      inReview = .established ∧ errorFound = .established) ∧
    (refusal.expected inReview errorFound = .negated ↔
      inReview = .negated ∨ errorFound = .negated) := by
  simp [refusal, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem service_negated_iff (ruled creditor debtor office : FactStatus) :
    service.expected ruled creditor debtor office = .negated ↔
      ruled = .negated ∨ creditor = .negated ∨ debtor = .negated ∨ office = .negated := by
  simp [service, FactStatus.and_eq_negated_iff]

theorem form_referral_bounds (statute regulation certified : FactStatus) :
    (formRequirement.expected statute regulation certified = .established ↔
      (statute = .established ∨ regulation = .established) ∧ certified = .negated) ∧
    (formRequirement.expected statute regulation certified = .negated ↔
      (statute = .negated ∧ regulation = .negated) ∨ certified = .established) := by
  cases statute <;> cases regulation <;> cases certified <;> decide

theorem review_request_negated_iff (c : Claimant) (alleges issuer : FactStatus) :
    reviewRequest.expected c alleges issuer = .negated ↔
      (c.party = .negated ∧ c.interested = .negated) ∨
      alleges = .negated ∨ issuer = .negated := by
  simp [reviewRequest, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem revocation_bounds (illegal inaccurate other : FactStatus) :
    ((correction.expected illegal inaccurate other).1 = .established ↔
      illegal = .established ∨ inaccurate = .established) ∧
    ((correction.expected illegal inaccurate other).1 = .negated ↔
      illegal = .negated ∧ inaccurate = .negated) := by
  simp [correction, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem correction_only_negated_iff (illegal inaccurate other : FactStatus) :
    (correction.expected illegal inaccurate other).2 = .negated ↔
      illegal = .established ∨ inaccurate = .established ∨ other = .negated := by
  simp [correction, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff, or_assoc]

theorem direct_suit_bounds (c : Claimant) (merits enforceable ruled : FactStatus) :
    (directSuit.expected c merits enforceable ruled = .established ↔
      (c.party = .established ∨ c.interested = .established) ∧ merits = .established ∧
      (enforceable = .negated ∨ ruled = .established)) ∧
    (directSuit.expected c merits enforceable ruled = .negated ↔
      (c.party = .negated ∧ c.interested = .negated) ∨ merits = .negated ∨
      (enforceable = .established ∧ ruled = .negated)) := by
  simp [directSuit, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem both_remedies_pending_iff (illegal inaccurate other : FactStatus) :
    correction.expected illegal inaccurate other = (.undetermined, .undetermined) ↔
      (illegal = .undetermined ∨ inaccurate = .undetermined) ∧
      illegal ≠ .established ∧ inaccurate ≠ .established ∧ other ≠ .negated := by
  cases illegal <;> cases inaccurate <;> cases other <;> decide

theorem duty_does_not_supply_ruling (interested ruled : FactStatus) :
    reviewRequest.expected ⟨.established, interested⟩ .established .established =
      .established ∧
    refusal.expected .established .established = .established ∧
    directSuit.expected ⟨.established, interested⟩ .established .established ruled =
      ruled := by
  cases interested <;> cases ruled <;> decide

end CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence
