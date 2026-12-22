import CnLaw.Semantics.Economic.PostalServices.LossAndInquiry

/-!
# 邮政法中邮件损失、查询与汇款退款的否定条件

[《中华人民共和国邮政法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4a75c57f63864fc88e8ccfcca0e8c352.html)（2015-04-24 起施行的版本）。
按原模型逐项核对两条损失路径、免责、禁止限责及查询结果，区分查询期与查复期，给出查询资格成立而退款条件被排除的精确范围。
-/

namespace CnLaw.Semantics.Economic.PostalServices.LossAndInquiryEvidence
open CnLaw.Organization
open CnLaw.Semantics.Economic.PostalServices.LossAndInquiry

theorem chapter_negated_iff (u lost damaged short : FactStatus) :
    (routes.expected u lost damaged short).chapter = .negated ↔
      u = .negated ∨ (lost = .negated ∧ damaged = .negated ∧ short = .negated) := by
  simp [routes, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem civil_route_bounds (u lost damaged short : FactStatus) :
    ((routes.expected u lost damaged short).civil = .established ↔
      u = .negated ∧
      (lost = .established ∨ damaged = .established ∨ short = .established)) ∧
    ((routes.expected u lost damaged short).civil = .negated ↔
      u = .established ∨ (lost = .negated ∧ damaged = .negated ∧ short = .negated)) := by
  simp [routes, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.not_eq_negated_iff, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, FactStatus.not_eq_established_iff]

theorem no_route_with_unknown_scope_iff (lost damaged short : FactStatus) :
    ((routes.expected .undetermined lost damaged short).chapter = .negated ∧
     (routes.expected .undetermined lost damaged short).civil = .negated) ↔
      lost = .negated ∧ damaged = .negated ∧ short = .negated := by
  simp [chapter_negated_iff, (civil_route_bounds _ _ _ _).2]

theorem ordinary_exemption_negated_iff (intent gross : FactStatus) :
    ordinaryExemption.expected intent gross = .negated ↔
      intent = .established ∨ gross = .established := by
  simp [ordinaryExemption, FactStatus.not_eq_negated_iff, FactStatus.or_eq_established_iff]

theorem limit_bar_negated_iff (intent gross site slip : FactStatus) :
    barOnLimit.expected intent gross site slip = .negated ↔
      (intent = .negated ∧ gross = .negated) ∧
      site = .established ∧ slip = .established := by
  simp [barOnLimit, FactStatus.or_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem recorded_exemption_negated_iff
    (insured force nature wear sender recipient : FactStatus) :
    recordedExemption.expected insured force nature wear sender recipient = .negated ↔
      (force = .negated ∨ insured = .established) ∧
      nature = .negated ∧ wear = .negated ∧ sender = .negated ∧ recipient = .negated := by
  simp [recordedExemption, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff, and_assoc]

theorem inquiry_bounds (international : Bool) (receipt year days : FactStatus) :
    (inquiry.expected international receipt year days = .established ↔
      receipt = .established ∧
      ((international = true ∧ days = .established) ∨
        (international = false ∧ year = .established))) ∧
    (inquiry.expected international receipt year days = .negated ↔
      receipt = .negated ∨ (international = true ∧ days = .negated) ∨
        (international = false ∧ year = .negated)) := by
  cases international <;> simp [inquiry, FactStatus.and_eq_established_iff,
    FactStatus.and_eq_negated_iff]

theorem reply_window_and_referral (international remote : Bool) (expired found : FactStatus) :
    (reply.expected international remote expired found).days =
      (if international = true ∨ remote = true then 60 else 30) ∧
    ((reply.expected international remote expired found).referTo47 = .negated ↔
      expired = .negated ∨ found = .established) := by
  cases international <;> cases remote <;>
    simp [reply, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem lapse_negated_iff (expired queried claimed : FactStatus) :
    lapse.expected expired queried claimed = .negated ↔
      expired = .negated ∨ queried = .established ∨ claimed = .established := by
  simp [lapse, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem remittance_inquiry_bounds (r y e f : FactStatus) (principal fees : Nat) :
    ((remit.expected r y e f principal fees).inquiryAvailable = .established ↔
      r = .established ∧ y = .established) ∧
    ((remit.expected r y e f principal fees).inquiryAvailable = .negated ↔
      r = .negated ∨ y = .negated) := by
  simp [remit, FactStatus.and_eq_established_iff, FactStatus.and_eq_negated_iff]

theorem refund_bounds (r y e f : FactStatus) (principal fees : Nat) :
    ((remit.expected r y e f principal fees).refundDue = .negated ↔
      r = .negated ∨ y = .negated ∨ e = .negated ∨ f = .established) ∧
    (remit.expected r y e f principal fees).days = 20 ∧
    (remit.expected r y e f principal fees).principalAndFees = principal + fees := by
  simp [remit, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff, or_assoc]

theorem inquiry_without_refund_iff (r y e f : FactStatus) (principal fees : Nat) :
    ((remit.expected r y e f principal fees).inquiryAvailable = .established ∧
     (remit.expected r y e f principal fees).refundDue = .negated) ↔
      (r = .established ∧ y = .established) ∧ (e = .negated ∨ f = .established) := by
  rw [(remittance_inquiry_bounds r y e f principal fees).1, (refund_bounds r y e f principal fees).1]
  apply and_congr_right
  rintro ⟨hr, hy⟩
  simp [hr, hy]

end CnLaw.Semantics.Economic.PostalServices.LossAndInquiryEvidence
