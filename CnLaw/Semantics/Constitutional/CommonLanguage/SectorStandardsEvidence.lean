import CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandards

/-!
# 公务、教学和公共服务用语用字要求的否定与待核

[《中华人民共和国国家通用语言文字法》](https://edu.sh.gov.cn/yywz_zcfg_flfg/20260320/109b01d724c64609af1dcae8c8510a68.html)（2026-01-01 起施行的版本）。
逐项核对公务例外、教学与教材、出版注释、播音审批、标示用字、数字载体和岗位培训。区分要求是否触发、缺项能否证实和证据冲突需要复核三类问题。
-/

namespace CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence
open CnLaw.Organization
open CnLaw.Semantics.CommonLanguage.SectorStandards
open CnLaw.Organization.FactStatus

theorem default_displaced_iff (o b s : FactStatus) :
    (official.expected o b s).2 = .negated ↔
      o = .established ∧ b = .established ∧ s = .established := by
  cases o <;> cases b <;> cases s <;> decide

theorem instruction_excluded_iff (f : School → FactStatus) (i b : FactStatus) :
    (teaching.expected f i b).1 = .negated ↔
      (f .school = .negated ∧ f .other = .negated) ∨ i = .negated := by
  change ((f .school).or ((f .other).or .negated)).and i = .negated ↔ _
  simp [and_eq_negated_iff, or_eq_negated_iff]

theorem textbook_excluded_iff (f : School → FactStatus) (i b : FactStatus) :
    (teaching.expected f i b).2 = .negated ↔
      (f .school = .negated ∧ f .other = .negated) ∨ b = .negated := by
  change ((f .school).or ((f .other).or .negated)).and b = .negated ↔ _
  simp [and_eq_negated_iff, or_eq_negated_iff]

theorem annotation_excluded_iff (c n : FactStatus) :
    (publication.expected c n).2 = .negated ↔ c = .negated ∨ n = .negated :=
  and_eq_negated_iff c n

theorem approval_excluded_iff (f : Station → FactStatus) (n a : FactStatus) :
    (broadcast.expected f n a).2.1 = .negated ↔
      (f .radio = .negated ∧ f .tv = .negated) ∨ n = .negated := by
  change ((f .radio).or ((f .tv).or .negated)).and n = .negated ↔ _
  simp [and_eq_negated_iff, or_eq_negated_iff]

theorem missing_approval_excluded_iff (f : Station → FactStatus) (n a : FactStatus) :
    (broadcast.expected f n a).2.2 = .negated ↔
      (f .radio = .negated ∧ f .tv = .negated) ∨ n = .negated ∨ a = .established := by
  change ((broadcast.expected f n a).2.1).and a.not = .negated ↔ _
  rw [and_eq_negated_iff, approval_excluded_iff, not_eq_negated_iff, or_assoc]

theorem missing_approval_pending_iff (f : Station → FactStatus) (n a : FactStatus)
    (h : (f .radio = .established ∨ f .tv = .established) ∧ n = .established) :
    (broadcast.expected f n a).2.2 = .undetermined ↔ a = .undetermined := by
  change ((broadcast.expected f n a).2.1).and a.not = .undetermined ↔ _
  rw [(approval_required f n a).mpr h]
  cases a <;> decide

theorem joint_display_excluded_iff (f : Display → FactStatus) (n x c : FactStatus) :
    prominentChinese.expected f n x c = .negated ↔
      (f .sign = .negated ∧ f .advertisement = .negated ∧ f .notice = .negated ∧
       f .board = .negated ∧ f .similar = .negated) ∨
      n = .negated ∨ x = .negated ∨ c = .negated := by
  change ((f .sign).or ((f .advertisement).or ((f .notice).or
    ((f .board).or ((f .similar).or .negated))))).and (n.and (x.and c)) = .negated ↔ _
  simp [and_eq_negated_iff, or_eq_negated_iff]

theorem display_failed_iff (f : Display → FactStatus) (n x c a b : FactStatus) :
    displayCompliance.expected f n x c a b = .negated ↔
      prominentChinese.expected f n x c = .established ∧
      ¬ (a = .negated ∧ b = .established) ∧ (a = .negated ∨ b = .negated) := by
  by_cases h : prominentChinese.expected f n x c = .established
  · cases a <;> cases b <;> simp [displayCompliance, h, FactStatus.and]
  · simp [displayCompliance, h]

theorem digital_scope_excluded_iff (f : Medium → FactStatus) (g s u : FactStatus) :
    (digital.expected f g s u).1 = .negated ↔ f .product = .negated ∧
      ((f .portal = .negated ∧ f .app = .negated ∧ f .similar = .negated) ∨
       (g = .negated ∧ s = .negated)) := by
  change (f .product).or (((f .portal).and (g.or s)).or
    (((f .app).and (g.or s)).or (((f .similar).and (g.or s)).or .negated))) = .negated ↔ _
  simp [or_eq_negated_iff, and_eq_negated_iff, and_or_right]

theorem training_excluded_iff (f : Role → FactStatus) (w m : FactStatus) :
    (proficiency.expected f w m).2.2 = .negated ↔
      (f .announcer = .negated ∧ f .host = .negated ∧ f .actor = .negated ∧
       f .teacher = .negated ∧ f .officialStaff = .negated) ∨ m = .established := by
  change ((f .announcer).or ((f .host).or ((f .actor).or
    ((f .teacher).or ((f .officialStaff).or .negated))))).and m.not = .negated ↔ _
  simp [and_eq_negated_iff, or_eq_negated_iff, not_eq_negated_iff]

end CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence
