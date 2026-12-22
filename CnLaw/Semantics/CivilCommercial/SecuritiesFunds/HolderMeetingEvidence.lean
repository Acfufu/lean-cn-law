import CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeeting

/-!
# 基金持有人大会的无效分母、重召窗口与特别表决门槛

[《中华人民共和国证券投资基金法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f70635e95c74402c878c9f9a0a362c16.html)（2015-04-24 起施行的版本）。
分开检验自行召集、公告、再次召集与投票。分母无效不能证明份额不足。首次出席情况待核时，重新召集的时间、议题和再次出席比例仍可各自排除一条路径。
-/

namespace CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence
open CnLaw.Organization
open CnLaw.Semantics.SecuritiesFunds.HolderMeeting

theorem below_tenth (t n : Nat) :
    tenth t n = .negated ↔ 10 * n < t := by
  unfold tenth
  split <;> simp [FactStatus.ofBool_eq_negated_iff] <;> omega

theorem self_call_excluded (a b c d : Nat) (s n : FactStatus) :
    selfCall a b c d s n = .negated ↔
    10 * b < a ∨ s = .negated ∨ n = .negated ∨ 10 * d < c := by
  simp only [selfCall, FactStatus.and_eq_negated_iff, below_tenth]

theorem notice_failures (d : Nat) (c a : FactStatus) :
    ((notice d c a).1 = .negated ↔ d < 30 ∨ c = .negated) ∧
    ((notice d c a).2 = .negated ↔ a = .established) := by
  simp [notice, FactStatus.and_eq_negated_iff, FactStatus.ofBool_eq_negated_iff,
    FactStatus.not_eq_negated_iff]

theorem late_pending (d : Nat) (c : FactStatus) (h : d < 30) :
    notice d c .undetermined = (.negated, .undetermined) := by
  simp only [notice, decide_eq_false (Nat.not_le.mpr h)]
  rfl

theorem outside_window (l u d : Nat) (e : FactStatus) :
    window l u d e = .negated ↔
    l < u ∧ (d < l ∨ u < d ∨ (d = l ∧ e = .negated)) := by
  unfold window
  split
  · simp [show ¬ l < u by omega]
  · split
    · subst d
      simp [show l < u by omega, show ¬ u < l by omega]
    · simp [FactStatus.ofBool_eq_negated_iff]
      omega

theorem repeat_excluded (t n l u d : Nat) (e a : FactStatus) (s k : Nat) :
    (repeatMeeting t n l u d e a s k).1 = .negated ↔
    (0 < t ∧ n ≤ t ∧ t ≤ 2 * n) ∨
      (l < u ∧ (d < l ∨ u < d ∨ (d = l ∧ e = .negated))) ∨ a = .negated := by
  simp only [repeatMeeting, FactStatus.and_eq_negated_iff, FactStatus.not_eq_negated_iff,
    first_quorum_iff, outside_window]

theorem second_excluded (t n l u d : Nat) (e a : FactStatus) (s k : Nat) :
    (repeatMeeting t n l u d e a s k).2 = .negated ↔
    (repeatMeeting t n l u d e a s k).1 = .negated ∨ 3 * k < s := by
  have bound : (if s = 0 ∨ s < k then FactStatus.undetermined
      else FactStatus.ofBool (decide (s ≤ 3 * k))) = .negated ↔ 3 * k < s := by
    split <;> simp [FactStatus.ofBool_eq_negated_iff] <;> omega
  simp only [repeatMeeting, FactStatus.and_eq_negated_iff, bound]

theorem invalid_first (t n l u s k : Nat) (e : FactStatus)
    (bad : t < n) (ordered : l < u) (short : 3 * k < s) :
    repeatMeeting t n l u u e .established s k = (.undetermined, .negated) := by
  apply Prod.ext
  · have win := (window_iff l u u e).mpr ⟨ordered, .inr ⟨ordered, Nat.le_refl u⟩⟩
    simp only [repeatMeeting, firstQuorum, ite_eq_left (Or.inr bad), win]
    rfl
  · exact (second_excluded ..).mpr (.inr short)

theorem invalid_votes (n y : Nat) (s : FactStatus) (bad : n = 0 ∨ n < y) :
    voteShare n y s = .undetermined := by
  simp only [voteShare, ite_eq_left bad]

theorem vote_excluded (n y : Nat) (s : FactStatus) :
    voteShare n y s = .negated ↔
    0 < n ∧ y ≤ n ∧ (2 * y < n ∨ (s = .established ∧ 3 * y < 2 * n)) := by
  cases s <;> unfold voteShare <;> repeat' first | split | (simp [FactStatus.not] <;> omega)

theorem at_half (k : Nat) (s : FactStatus) (pos : 0 < k) :
    voteShare (2 * k) k s = s.not := by
  unfold voteShare
  split <;> first | omega | skip
  split <;> first | omega | skip
  split <;> first | omega | rfl

end CnLaw.Semantics.CivilCommercial.SecuritiesFunds.HolderMeetingEvidence
