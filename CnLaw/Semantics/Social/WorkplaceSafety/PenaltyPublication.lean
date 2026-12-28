import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国安全生产法》行政处罚信息公示期限
2021-09-01 施行的修正文本。2026-11-06 修改决定仅修改第8条第1款，未涉及所引条款。
https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml

第78条第2款只核处罚公开期限；第78条第1款不在本模块范围。
-/

namespace CnLaw.Semantics.WorkplaceSafety.PenaltyPublication
open CnLaw CnLaw.Organization

/-- 单查七个工作日的上限，输入为公示前已完整经过的工作日数。 -/
@[legal_model] def withinPublicationLimit (n : Nat) : FactStatus :=
  .ofBool (decide (n < 7))

/-- 固定已有处罚决定。计数从决定次日起至公示前一日，按适用工作日历核定。
当前公示日不计入已过工作日，因此第七个工作日当天仍在期限内。 -/
@[legal_model] def publication :
    LegalModel (FactStatus → FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_06_016", "2021-09-01"⟩ 78 "2"
        "负有安全生产监督管理职责的部门应当加强对生产经营单位行政处罚信息的及时归集、共享、应用和公开，对生产经营单位作出处罚决定后七个工作日内在监督管理部门公示系统予以公开曝光，强化对违法失信生产经营单位及其有关从业人员的社会监督，提高全社会安全生产诚信水平。"
     methods := [.literal]
     conclusion := "对生产经营单位作出处罚决定后在监管公示系统曝光，公示前已过七个完整工作日即超期。"
     scopeNote := "只查已公示事件的时间，不从无计数推断未公示。时序被否定却已过正数工作日时待核。"
     externalFacts := ["监管职责、公示是否在该决定之后、此前已过的完整工作日数。"] },
   fun regulator afterDecision elapsed =>
     if regulator = .established then
       match elapsed with
       | none => afterDecision.and .undetermined
       | some n =>
         if afterDecision = .negated ∧ n ≠ 0 then .undetermined
         else afterDecision.and (withinPublicationLimit n)
     else .undetermined⟩

theorem safety_publication_window (r a : FactStatus) (n : Nat) :
    (publication.expected r a (some n) = .established ↔
      r = .established ∧ a = .established ∧ n ≤ 6) ∧
    (publication.expected r a (some n) = .negated ↔
      r = .established ∧ ((a = .negated ∧ n = 0) ∨ (a ≠ .negated ∧ 7 ≤ n))) := by
  by_cases z : n = 0
  · subst n
    cases r <;> cases a <;> decide
  by_cases h : n < 7
  · have le : n ≤ 6 := by omega
    cases r <;> cases a <;> simp [publication, withinPublicationLimit, z, h, le, Nat.not_le.mpr h, FactStatus.ofBool] <;> decide
  · have ge : 7 ≤ n := by omega
    cases r <;> cases a <;> simp [publication, withinPublicationLimit, z, h, ge, show ¬ n ≤ 6 by omega, FactStatus.ofBool] <;> decide

theorem safety_publication_missing (r a : FactStatus) :
    publication.expected r a none =
      if r = .established ∧ a = .negated then .negated else .undetermined := by
  cases r <;> cases a <;> decide

/-- 第六、七、八个工作日分别已有五、六、七个完整工作日过去。 -/
theorem safety_publication_edges (a : FactStatus) (ha : a ≠ .negated) :
    publication.expected .established a (some 0) = a ∧
    publication.expected .established a (some 5) = a ∧
    publication.expected .established a (some 6) = a ∧
    publication.expected .established a (some 7) = .negated ∧
    publication.expected .established a (some 8) = .negated := by
  cases a <;> first | contradiction | decide

/-- 未知的完整判据覆盖缺计数、时序冲突和主体待核。零日且时序被否时仍为否。 -/
theorem safety_publication_pending (r a : FactStatus) (elapsed : Option Nat) :
    publication.expected r a elapsed = .undetermined ↔
      r ≠ .established ∨
        match elapsed with
        | none => a ≠ .negated
        | some n => (a = .negated ∧ 0 < n) ∨ (a = .undetermined ∧ n ≤ 6) := by
  cases elapsed with
  | none => rw [safety_publication_missing]; cases r <;> cases a <;> decide
  | some n =>
    obtain ⟨yes, no⟩ := safety_publication_window r a n
    generalize publication.expected r a (some n) = result at *
    cases result <;> cases r <;> cases a <;> simp_all <;> omega

example (n : Nat) :
    publication.expected .established .negated (some (n + 1)) = .undetermined :=
  (safety_publication_pending _ _ _).2 (Or.inr (Or.inl ⟨rfl, Nat.zero_lt_succ n⟩))

-- 核对本模块主引的条款位置。
example :
    [publication.reading].map
      (fun r => (r.source.provision.article, r.source.provision.paragraph)) =
    [(78, "2")] := by rfl

end CnLaw.Semantics.WorkplaceSafety.PenaltyPublication
