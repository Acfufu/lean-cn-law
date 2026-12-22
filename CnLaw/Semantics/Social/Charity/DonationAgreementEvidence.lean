import CnLaw.Semantics.Social.Charity.DonationAgreement

/-!
# 慈善捐赠协议中的交付请求、拒绝履行与用途变更

[《中华人民共和国慈善法》](https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm)（2024-09-05 起施行的版本）。
先分开签约义务和未签约，再分别核查交付请求、拒绝后的救济及支付令。公开承诺和书面协议两条路径均排除时，请求才会因缺乏路径而被否定。用途变更另查备案与同意。
-/

namespace CnLaw.Semantics.Social.Charity.DonationAgreementEvidence
open CnLaw.Organization
open CnLaw.Semantics.Charity.DonationAgreement

/-- 第39条，签约与未签缺口。未接受或无请求即排除本条签约义务。已签也能排除未签缺口。 -/
theorem signature_conditions (a r s : FactStatus) :
    ((writtenForm.expected a r s).1 = .established ↔ a = .established ∧ r = .established) ∧
    ((writtenForm.expected a r s).1 = .negated ↔ a = .negated ∨ r = .negated) ∧
    ((writtenForm.expected a r s).2 = .negated ↔
      (a = .negated ∨ r = .negated) ∨ s = .established) := by
  simp [writtenForm, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 第40条，指定利害关系人。约定场景或利害关系被排除，或直接和变相指定均排除，才否定本项。 -/
theorem designation_conditions (s r d i : FactStatus) :
    (conflictedDesignation.expected s r d i = .established ↔
      s = .established ∧ r = .established ∧ (d = .established ∨ i = .established)) ∧
    (conflictedDesignation.expected s r d i = .negated ↔
      s = .negated ∨ r = .negated ∨ (d = .negated ∧ i = .negated)) := by
  simp [conflictedDesignation, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 第41条，经济显著恶化后的例外。时序、严重影响、报告各有两种可能，各组须双否才排除该组。公开说明单独必需。 -/
theorem hardship_negated_iff (h : Hardship) :
    mayStop.expected h = .negated ↔
      (h.afterPublicPromise = .negated ∧ h.afterSigning = .negated) ∨
      (h.businessSeverelyAffected = .negated ∧ h.familySeverelyAffected = .negated) ∨
      (h.reportedAtPromise = .negated ∧ h.reportedAtSigning = .negated) ∨
      h.explainedPublicly = .negated := by
  simp [mayStop, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第41条，交付请求。受领人、违约或逾期未交付被否定，或者媒体承诺和法定用途书面路径都被排除，才否定请求。 -/
theorem demand_negated_iff (d : Delivery) :
    (demand.expected d).1 = .negated ↔
      d.properRecipient = .negated ∨ d.breach = .negated ∨ d.overdueUndelivered = .negated ∨
      (d.publicMedia = .negated ∧ (d.written = .negated ∨ d.firstThreePurposes = .negated)) := by
  simp [demand, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第41条，拒不交付后的救济。交付请求的排除条件之外，明确不存在拒不交付也能排除这一步。 -/
theorem refusal_remedy_negated_iff (d : Delivery) :
    (demand.expected d).2 = .negated ↔
      (d.properRecipient = .negated ∨ d.breach = .negated ∨ d.overdueUndelivered = .negated ∨
        (d.publicMedia = .negated ∧ (d.written = .negated ∨ d.firstThreePurposes = .negated))) ∨
      d.refusal = .negated := by
  simp [demand, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第41条，申请支付令。除实体门槛外，标的不符、有其他债务纠纷或无法送达均可直接排除。 -/
theorem payment_order_negated_iff (d : Delivery) (m o s : FactStatus) :
    paymentOrder.expected d m o s = .negated ↔
      ((d.properRecipient = .negated ∨ d.breach = .negated ∨ d.overdueUndelivered = .negated ∨
        (d.publicMedia = .negated ∧ (d.written = .negated ∨ d.firstThreePurposes = .negated))) ∨
        d.refusal = .negated) ∨ m = .negated ∨ o = .established ∨ s = .negated := by
  simp [paymentOrder, refusal_remedy_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 第41条，公开承诺后拒绝事实不明。合格受领人已证违约和逾期，媒体承诺足以请求交付。拒绝未核时后续救济未定，但其他债务纠纷足以排除支付令。 -/
theorem pending_refusal_with_other_dispute (w p m s : FactStatus) :
    let d : Delivery := ⟨.established,.established,.established,.established,w,p,.undetermined⟩
    demand.expected d = (.established, .undetermined) ∧
      paymentOrder.expected d m .established s = .negated := by
  dsimp only
  constructor
  · rfl
  · exact (payment_order_negated_iff _ _ _ _).2 (Or.inr (Or.inr (Or.inl rfl)))

/-- 第42条，改正请求与进一步救济。违背用途或滥用被排除时两项都不成立，未拒绝改正单独排除后项。 -/
theorem donor_remedy_conditions (v m r : FactStatus) :
    ((donorRemedy.expected v m r).1 = .established ↔
      v = .established ∧ m = .established) ∧
    ((donorRemedy.expected v m r).1 = .negated ↔ v = .negated ∨ m = .negated) ∧
    ((donorRemedy.expected v m r).2 = .negated ↔
      (v = .negated ∨ m = .negated) ∨ r = .negated) := by
  simp [donorRemedy, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 第56条，两类用途变更。方案变更只核备案，协议变更只核同意。没有对应变更需要也会否定该项合取。 -/
theorem change_conditions (p a f c : FactStatus) :
    ((changeOfUse.expected p a f c).1 = .established ↔ p = .established ∧ f = .established) ∧
    ((changeOfUse.expected p a f c).2 = .established ↔ a = .established ∧ c = .established) ∧
    ((changeOfUse.expected p a f c).1 = .negated ↔ p = .negated ∨ f = .negated) ∧
    ((changeOfUse.expected p a f c).2 = .negated ↔ a = .negated ∨ c = .negated) := by
  simp [changeOfUse, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

/-- 第56条，手续不可互代。两项变更确需办理时，备案未核且同意已排除与相反情形的结果恰好对调。 -/
theorem separate_procedures (f c : FactStatus) :
    changeOfUse.expected .established .established f c = (f, c) := by
  cases f <;> cases c <;> decide

end CnLaw.Semantics.Social.Charity.DonationAgreementEvidence
