import CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExit

/-!
# 合作社退社受阻、除名程序与年终结算的证据条件

[《中华人民共和国农民专业合作社法》](https://nyncw.sh.gov.cn/fl/20190621/0009-117708.html)（2018-07-01 起施行的版本）。
将申请不合要求与法定禁止办理分开。除名核查事由、表决和陈述机会，成员资格终止另看年度终点。五项内部结算各有独立的否定条件。
-/

namespace CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence
open CnLaw.Organization
open CnLaw.Semantics.Cooperative.MembershipExit

/-- 第25条，申请不合要求。适用特别规定时核完整章程方案。普通规则下书面、送交和分类期限独立判断，成员类别未明时两期限都错过才因期限否定。 -/
theorem application_negated_iff (n : Notice) :
    application.expected n = .negated ↔
      (n.specialCharter = .established ∧ n.underCharter = .negated) ∨
      (n.specialCharter = .negated ∧ (n.written = .negated ∨
        (n.toChair = .negated ∧ n.toBoard = .negated) ∨
        (n.organizational = .established ∧ n.sixMonths = .negated) ∨
        (n.organizational = .negated ∧ n.threeMonths = .negated) ∨
        (n.organizational = .undetermined ∧ n.threeMonths = .negated ∧ n.sixMonths = .negated))) := by
  cases h : n.specialCharter <;> cases k : n.organizational <;>
    simp [application, h, k, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]
  cases n.threeMonths <;> cases n.sixMonths <;> simp

/-- 第25条，申请符合要求。特别规定适用时整体验证章程方案。普通规则下类别未核时，书面、送交与两种期限都须通过。 -/
theorem application_established_iff (n : Notice) :
    application.expected n = .established ↔
      (n.specialCharter = .established ∧ n.underCharter = .established) ∨
      (n.specialCharter = .negated ∧ n.written = .established ∧
        (n.toChair = .established ∨ n.toBoard = .established) ∧
        ((n.organizational = .established ∧ n.sixMonths = .established) ∨
        (n.organizational = .negated ∧ n.threeMonths = .established) ∨
        (n.organizational = .undetermined ∧ n.threeMonths = .established ∧ n.sixMonths = .established))) := by
  cases h : n.specialCharter <;> cases k : n.organizational <;>
    simp [application, h, k, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]
  cases n.threeMonths <;> cases n.sixMonths <;> simp

/-- 第51条，无法办理退社。申请被否、法定解散、法院已受理破产申请三者任一足够，不能仅凭申请待核否定办理。 -/
theorem processing_negated_iff (n : Notice) (d a : FactStatus) :
    processable.expected n d a = .negated ↔
      application.expected n = .negated ∨ d = .established ∨ a = .established := by
  simp [processable, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff]

/-- 第51条，章程适用尚未核定。没有法定阻却时申请待核，发生法定解散即不能办理。 -/
theorem dissolution_before_notice_resolution (n : Notice) (a : FactStatus)
    (h : n.specialCharter = .undetermined) :
    processable.expected n .negated .negated = .undetermined ∧
    processable.expected n .established a = .negated := by
  constructor
  · simp [processable, application, h]
    rfl
  · simp [processing_negated_iff]

/-- 第26条，除名程序的肯定条件。至少一项事由和一种有权会议表决通过，还须提供陈述机会。 -/
theorem removal_established_iff (r : Removal) :
    removalReview.expected r = .established ↔
      ((r.charterBreach = .established ∨ r.memberResolutionBreach = .established) ∨
        (r.delegateResolutionBreach = .established ∨ r.seriousHarm = .established)) ∧
      (r.membersApproved = .established ∨ r.delegatesApproved = .established) ∧
      r.chanceToSpeak = .established := by
  simp [removalReview, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 第26条，除名程序的否定条件。事由全无、两会均未通过或未给陈述机会，任一可排除程序符合。 -/
theorem removal_negated_iff (r : Removal) :
    removalReview.expected r = .negated ↔
      ((r.charterBreach = .negated ∧ r.memberResolutionBreach = .negated) ∧
        (r.delegateResolutionBreach = .negated ∧ r.seriousHarm = .negated)) ∨
      (r.membersApproved = .negated ∧ r.delegatesApproved = .negated) ∨
      r.chanceToSpeak = .negated := by
  simp [removalReview, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第26条，会计年度终了。未到年终或退社与除名均被排除才能否定这一终止结果。 -/
theorem year_end_conditions (r x e : FactStatus) :
    (yearEnd.expected r x e = .established ↔
      (r = .established ∨ x = .established) ∧ e = .established) ∧
    (yearEnd.expected r x e = .negated ↔
      (r = .negated ∧ x = .negated) ∨ e = .negated) := by
  simp [yearEnd, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff,
    FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff]

/-- 第27条，既有合同继续履行。并非终止前合同，或章程、另行约定中有一种例外成立，即排除本项继续履行要求。 -/
theorem continuation_negated_iff (p c b : FactStatus) :
    continued.expected p c b = .negated ↔
      p = .negated ∨ c = .established ∨ b = .established := by
  simp [continued, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    FactStatus.or_eq_established_iff]

/-- 第28条，结算项目分别成立。每一项目都需要资格已终止、相应账户或终止前财务事实成立，不能凭另一项确认。 -/
theorem allocation_confirmations (e : FactStatus) (f : Settlement) :
    let r := allocation.expected e f
    (r.contribution = .established ↔ e = .established ∧ f.contribution = .established) ∧
    (r.reserve = .established ↔ e = .established ∧ f.reserve = .established) ∧
    (r.surplus = .established ↔ e = .established ∧ f.surplus = .established) ∧
    (r.loss = .established ↔ e = .established ∧ f.loss = .established) ∧
    (r.debt = .established ↔ e = .established ∧ f.debt = .established) := by
  simp [allocation, FactStatus.and_eq_established_iff]

/-- 第28条，五项内部结算。资格终止被否定则五项均排除。终止未定时，每项只能由自身范围被否而排除。 -/
theorem allocation_negations (e : FactStatus) (f : Settlement) :
    let r := allocation.expected e f
    (r.contribution = .negated ↔ e = .negated ∨ f.contribution = .negated) ∧
    (r.reserve = .negated ↔ e = .negated ∨ f.reserve = .negated) ∧
    (r.surplus = .negated ↔ e = .negated ∨ f.surplus = .negated) ∧
    (r.loss = .negated ↔ e = .negated ∨ f.loss = .negated) ∧
    (r.debt = .negated ↔ e = .negated ∨ f.debt = .negated) := by
  simp [allocation, FactStatus.and_eq_negated_iff]

/-- 第28条，年终前后的对照。已退社时，不论除名状态如何，年终前五项全否，年终时各自按原事实核定。 -/
theorem withdrawal_settlement_transition (x : FactStatus) (f : Settlement) :
    allocation.expected (yearEnd.expected .established x .negated) f =
      ⟨.negated,.negated,.negated,.negated,.negated⟩ ∧
    allocation.expected (yearEnd.expected .established x .established) f = f := by
  constructor
  · rw [before_close]
    rfl
  · exact allocation_at_close .established f

end CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence
