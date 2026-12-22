import CnLaw.Semantics.CivilCommercial.CollectiveEconomy.Membership

/-!
# 农村集体成员资格、非成员表决与权益保留的证据边界

[《中华人民共和国农村集体经济组织法》](https://zcggs.moa.gov.cn/tzgg/202407/t20240702_6458184.htm)（2025-05-01 起施行的版本）。
区分未查清票数、有效票不足四分之三、权利项号不在列三种情况。另对照成员确认、自愿退出、法定丧失和婚姻保护，核实每项否定需要排除哪些事实。
-/

namespace CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence
open CnLaw.Organization
open CnLaw.Semantics.CivilCommercial.CollectiveEconomy.Membership

/-- 第11条，居民基础条件。现户籍与曾有户籍均排除，或稳定关系、生活保障任一否定，才排除该组条件。 -/
theorem resident_negated_iff (c f s b : FactStatus) :
    residentBasis.expected c f s b = .negated ↔
      (c = .negated ∧ f = .negated) ∨ s = .negated ∨ b = .negated := by
  simp [residentBasis, FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

/-- 第12条，两类增员。生育触发项独立。排除一般确认路径须同时排除结婚、收养和政策性移民。 -/
theorem addition_negations (b m a p : FactStatus) :
    (addition.expected b m a p).1 = b ∧
    ((addition.expected b m a p).2 = .negated ↔
      m = .negated ∧ a = .negated ∧ p = .negated) := by
  simp [addition, FactStatus.or_eq_negated_iff]

/-- 第15条，权益提案未通过的条件。人数有效且赞成不足四分之三才按票数否定。缺票、零分母或赞成超过总人数时，仍可因独立条件否定。 -/
theorem extension_negated_iff (f : Proposal) :
    extension.expected f = .negated ↔
      f.nonMember = .negated ∨ f.longServiceHere = .negated ∨ f.contribution = .negated ∨
      f.stricterRulesMet = .negated ∨ ¬ (f.item = 7 ∨ f.item = 9 ∨ f.item = 10) ∨
      (∃ n y, f.tally = some (n, y) ∧ 0 < n ∧ y ≤ n ∧ 4 * y < 3 * n) := by
  have test (q : Prop) [Decidable q] : FactStatus.ofBool (decide q) = .negated ↔ ¬q := by
    by_cases h : q <;> simp [h, FactStatus.ofBool]
  simp only [extension, FactStatus.all, FactStatus.and_eq_negated_iff, test]
  cases h : f.tally with
  | none => simp
  | some pair =>
    rcases pair with ⟨n,y⟩
    by_cases bad : n = 0 ∨ n < y
    · have no : ¬ (0 < n ∧ y ≤ n ∧ 4*y < 3*n) := by omega
      simp [bad, and_assoc, no]
    · have pos : 0 < n := by omega
      have le : y ≤ n := by omega
      simp [bad, and_assoc, test, pos, le]

/-- 第15条，票数缺失与权利项号。其余资格均确认而无计票时，任何项号均不能凭此获准。第七项待核，第八项被排除。 -/
theorem missing_tally_does_not_extend_scope (u l c s : FactStatus) (i : Nat) :
    extension.expected ⟨u,l,c,s,none,i⟩ ≠ .established ∧
    extension.expected ⟨.established,.established,.established,.established,none,7⟩ =
      .undetermined ∧ extension.expected ⟨u,l,c,s,none,8⟩ = .negated := by
  refine ⟨?_, by decide, ?_⟩
  · simp [extension, FactStatus.all, FactStatus.and_eq_established_iff]
  · rw [extension_negated_iff]
    simp

/-- 第16条，退出与退出后的事项。书面申请或组织同意被否定即排除许可。协商和不得要求分割的触发只看实际退出。 -/
theorem exit_and_consequences (w c e : FactStatus) :
    ((withdrawal.expected w c e).1 = .negated ↔ w = .negated ∨ c = .negated) ∧
    (withdrawal.expected w c e).2 = (e,e) := by
  simp [withdrawal, FactStatus.and_eq_negated_iff]

/-- 第17条，身份丧失。各事由都须排除。公务员一项可由非公务员或属于聘任制排除。 -/
theorem loss_negated_iff (f : LossFacts) :
    (loss.expected f).1 = .negated ↔
      f.death = .negated ∧ f.nationalityLost = .negated ∧
      (f.otherMembership = .negated ∧
        (f.civilServant = .negated ∨ f.appointmentSystem = .established)) ∧
      f.otherGround = .negated := by
  simp [loss, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 第17条，可协商保留的两项丧失事由。是否另取身份与公务员例外独立。其他丧失事由本身不打开或关闭这项范围。 -/
theorem special_loss_conditions (f : LossFacts) :
    ((loss.expected f).2 = .established ↔ f.otherMembership = .established ∨
      (f.civilServant = .established ∧ f.appointmentSystem = .negated)) ∧
    ((loss.expected f).2 = .negated ↔
      f.otherMembership = .negated ∧
        (f.civilServant = .negated ∨ f.appointmentSystem = .established)) := by
  simp [loss, FactStatus.or_eq_established_iff, FactStatus.and_eq_established_iff,
    FactStatus.not_eq_established_iff, FactStatus.or_eq_negated_iff, FactStatus.and_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

/-- 第17条，保留既有权益。两项事由均排除，或因果、合规、协商、期限及既有权益限制任一不合，即排除本款保留。 -/
theorem retention_negated_iff (f : LossFacts) (a b c d : FactStatus) :
    retention.expected f a b c d = .negated ↔
      (f.otherMembership = .negated ∧
        (f.civilServant = .negated ∨ f.appointmentSystem = .established)) ∨
      a = .negated ∨ b = .negated ∨ c = .negated ∨ d = .negated := by
  simp [retention, FactStatus.all, FactStatus.and_eq_negated_iff, (special_loss_conditions f).2]

/-- 第18条，婚后身份保护。婚姻被排除或已取得另一组织身份才否定本款保护。第一款所涉原因另行保留。 -/
theorem marriage_negated_iff (f : LossFacts) (p m : FactStatus) :
    (protection.expected f p m).1 = p ∧
    ((protection.expected f p m).2 = .negated ↔
      m = .negated ∨ f.otherMembership = .established) := by
  simp [protection, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff]

/-- 第18条，婚后保护与其他事由。已婚且未另取身份时，第二款保护成立，独立的其他丧失事由仍能触发第17条。 -/
theorem shield_with_independent_loss (f : LossFacts) (p : FactStatus)
    (h : f.otherMembership = .negated) (g : f.otherGround = .established) :
    (protection.expected f p .established).2 = .established ∧
    (loss.expected f).1 = .established := by
  simp [marriage_shield_iff, loss_iff, h, g]

end CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence
