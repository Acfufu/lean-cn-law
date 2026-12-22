import CnLaw.Semantics.Social.ElderFamily.SupportAndRelief

/-!
# 家庭赡养、婚姻变化与调解中批评教育的证据界限

[《中华人民共和国老年人权益保障法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html)（2018-12-29 起施行的版本）。
分别检验主体资格、义务是否触发、履行是否欠缺。主体未经确认时保留待核，进入适用范围后再判断哪些反证足以排除所查条件。
-/

namespace CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence
open CnLaw.Organization
open CnLaw.Semantics.Social.ElderFamily.SupportAndRelief

theorem cultivation_negated_iff (s l p d : FactStatus) :
    (farmland.expected s l p d).1 = .negated ↔
      s = .established ∧ (l = .negated ∨ p = .negated ∧ d = .negated) := by
  change (if s = .established then l.and (p.or d) else .undetermined) = .negated ↔ _
  cases s <;> simp [FactStatus.and_eq_negated_iff, FactStatus.or_eq_negated_iff]

theorem delegation_changes_only_performance (delegated : FactStatus) :
    farmland.expected .established .established .negated delegated =
      (delegated, .established) := by
  cases delegated <;> rfl

theorem contact_trigger_negated_iff (f a r : FactStatus) :
    (contact.expected f a r).1 = .negated ↔ f = .established ∧ a = .negated := by
  cases f <;> cases a <;> cases r <;> decide

theorem contact_lapse_negated_iff (f a r : FactStatus) :
    (contact.expected f a r).2 = .negated ↔
      f = .established ∧ (a = .negated ∨ r = .established) := by
  cases f <;> cases a <;> cases r <;> decide

theorem refusal_negated_in_scope_iff (s : FactStatus) (r : Ground → FactStatus) :
    refusal.expected s r = .negated ↔
      s = .established ∧ r .waiver = .negated ∧ r .other = .negated := by
  cases s with
  | established => simpa using incomplete_grounds r
  | negated => simp [(outside_supporter .negated .negated .negated (by decide) r).2]
  | undetermined => simp [(outside_supporter .undetermined .negated .negated (by decide) r).2]

theorem excessive_labor_negated_iff (s d b : FactStatus) :
    labor.expected s d b = .negated ↔
      s = .established ∧ (d = .negated ∨ b = .negated) := by
  cases s <;> cases d <;> cases b <;> decide

theorem interference_negated_iff (k p i : FactStatus) :
    marriedLife.expected k p i = .negated ↔
      k = .established ∧ (p = .negated ∨ i = .negated) := by
  cases k <;> cases p <;> cases i <;> decide

theorem change_application_negated_iff (s c r : FactStatus) :
    (continuity.expected s c r).1 = .negated ↔ s = .established ∧ c = .negated := by
  cases s <;> cases c <;> cases r <;> decide

theorem change_refusal_negated_iff (s c r : FactStatus) :
    (continuity.expected s c r).2 = .negated ↔
      s = .established ∧ c = .established ∧ r = .negated := by
  cases s <;> cases c <;> cases r <;> decide

theorem sibling_obligation_negated_iff (f : SiblingFacts) :
    siblingDuty.expected f = .negated ↔
      f.youngerSibling = .established ∧
      (f.raisedByElder = .negated ∨ f.adult = .negated ∨
        f.able = .negated ∨ f.noSupporter = .negated) := by
  change (if f.youngerSibling = .established
    then f.raisedByElder.and (f.adult.and (f.able.and f.noSupporter))
    else .undetermined) = .negated ↔ _
  by_cases h : f.youngerSibling = .established <;>
    simp [h, FactStatus.and_eq_negated_iff]

theorem education_negated_iff (f m e : FactStatus) (d : Dispute → FactStatus) :
    (relief.expected f d m e).mustEducate = .negated ↔
      (f = .established ∧ (d .support = .established ∨ d .maintenance = .established ∨
        d .housing = .established ∨ d .property = .established ∨ d .otherCovered = .established)) ∧
      (m = .negated ∨ e = .negated) := by
  change (if (relief.expected f d m e).maySueDirectly = .established
    then m.and e else .undetermined) = .negated ↔ _
  rw [← direct_suit_iff f m e d]
  by_cases h : (relief.expected f d m e).maySueDirectly = .established <;>
    simp [h, FactStatus.and_eq_negated_iff]

end CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence
