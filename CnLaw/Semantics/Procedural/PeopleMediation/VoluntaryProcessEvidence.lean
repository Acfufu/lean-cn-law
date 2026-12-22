import CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcess

/-!
# 人民调解法中启动受阻、选择权与调解不成后的两项义务

[《中华人民共和国人民调解法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201101/t20110101_781290.html)（2011-01-01 起施行的版本）。
按同一民间纠纷的相应阶段核验，区分启动来源与能否调解、终止与告知。已终止只能排除终止事项未完成。是否因调解阻止当事人依法维权单独核对。
-/

namespace CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence
open CnLaw.Organization
open CnLaw.Semantics.PeopleMediation.VoluntaryProcess

theorem referral_negated_iff (court police suitable beforeAcceptance : FactStatus) :
    referral.expected court police suitable beforeAcceptance = .negated ↔
      (court = .negated ∧ police = .negated) ∨
      suitable = .negated ∨ beforeAcceptance = .negated := by
  simp [referral, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem origin_bounds (s : Start) :
    ((commencement.expected s).1 = .established ↔
      s.application = .established ∨ s.committeeInitiative = .established) ∧
    ((commencement.expected s).1 = .negated ↔
      s.application = .negated ∧ s.committeeInitiative = .negated) := by
  simp [commencement, FactStatus.or_eq_established_iff, FactStatus.or_eq_negated_iff]

theorem commencement_negated_iff (s : Start) :
    (commencement.expected s).2 = .negated ↔
      s.anyExpressRefusal = .established ∨
      (s.application = .negated ∧ s.committeeInitiative = .negated) ∨
      s.allWilling = .negated ∨ s.equalFooting = .negated := by
  simp [commencement, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_negated_iff]

theorem origin_without_permission_iff (s : Start) :
    commencement.expected s = (.established, .negated) ↔
      (s.application = .established ∨ s.committeeInitiative = .established) ∧
      (s.anyExpressRefusal = .established ∨
        s.allWilling = .negated ∨ s.equalFooting = .negated) := by
  rw [Prod.ext_iff, (origin_bounds s).1, commencement_negated_iff]
  apply and_congr_right
  rintro (h | h) <;> simp [h]

theorem rights_negated_iff (r : Freedoms) :
    protectedChoices.expected r = .negated ↔
      r.choose = .negated ∨ r.acceptMediator = .negated ∨ r.acceptProcess = .negated ∨
      r.refuse = .negated ∨ r.requestEnd = .negated ∨ r.requestPublic = .negated ∨
      r.requestPrivate = .negated ∨ r.expressViews = .negated ∨
      r.voluntaryAgreement = .negated := by
  simp [protectedChoices, FactStatus.and_eq_negated_iff, or_assoc]

theorem pending_end_negated_iff (f : Outcome) :
    (outstanding.expected f).1 = .negated ↔
      f.failed = .negated ∨ f.terminated = .established := by
  simp [outstanding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem pending_advice_negated_iff (f : Outcome) :
    (outstanding.expected f).2.1 = .negated ↔
      f.failed = .negated ∨ f.advised = .established := by
  simp [outstanding, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

theorem access_status_preserved (f : Outcome) :
    (outstanding.expected f).2.2 = f.obstructedRemedy := by
  rfl

theorem advice_only_outstanding_iff (f : Outcome) :
    ((outstanding.expected f).1 = .negated ∧
     (outstanding.expected f).2.1 = .established) ↔
      f.failed = .established ∧ f.terminated = .established ∧ f.advised = .negated := by
  rw [pending_end_negated_iff, pending_advice_iff]
  cases f.failed <;> simp

theorem ended_without_advice (failed blocked : FactStatus) :
    outstanding.expected ⟨failed, .established, .negated, blocked⟩ =
      (.negated, failed, blocked) := by
  cases failed <;> rfl

end CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence
