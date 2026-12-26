import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Constitutional.Election.Procedure

/-!
# 《中华人民共和国全国人民代表大会和地方各级人民代表大会选举法》第44条
2020-10-17 第七次修正，2020-10-18 施行。同次选举一张一项，值为所选人数。
只检验两款的数值效力。筛后张数是对照算法，不假定法条规定清点先后。
-/

namespace CnLaw.Semantics.Constitutional.Election.BallotCount

open CnLaw CnLaw.LawSource CnLaw.LegalModel

@[legal_model] def total : LegalModel (Nat → Nat → Bool) :=
  LegalModel.literal
    (.inEdition ⟨"cn_02_002", "2020-10-17"⟩ 44 "1"
      "每次选举所投的票数，多于投票人数的无效，等于或者少于投票人数的有效。")
    "每次比较所投原张数与投票人数，严格超过才无效。单票作废不追减原张数。"
    "只核本款，不判参与门槛、当选或最终效力。"
    (fun voters papers => decide (papers ≤ voters))
    (methods := [.literal, .systematic])
    (supporting := [⟨.inEdition ⟨"cn_02_002", "2020-10-17"⟩ 44 "2"
      "每一选票所选的人数，多于规定应选代表人数的作废，等于或者少于规定应选代表人数的有效。",
      .relatedProvision, "第二款另以每张为对象，未规定从第一款扣除超选票。"⟩])
    (assumptions := ["计入确认已投入的超选票，筛后替代仅供比较。"])
    (externalFacts := ["同一次选举的投票人数与所投票范围。"])

@[legal_model] def paper : LegalModel (Nat → Nat → Bool) :=
  LegalModel.literal
    (.inEdition ⟨"cn_02_002", "2020-10-17"⟩ 44 "2"
      "每一选票所选的人数，多于规定应选代表人数的作废，等于或者少于规定应选代表人数的有效。")
    "逐张比较所选人数与规定应选人数，严格超过才整张作废。"
    "不判断其他废票原因，零席记录须复核。"
    (fun seats chosen => decide (chosen ≤ seats))
    (externalFacts := ["规定应选代表人数与每张实际所选人数。"])

@[legal_model, legal_non_action] inductive Clause where
  | castCount | invalidElection | withinVoters
  | chosenCount | voidPaper | withinSeats
  deriving DecidableEq, Repr

@[legal_model] def totalText : LegalModel (List Clause) :=
  total.withExpected [.castCount, .invalidElection, .withinVoters]

@[legal_model] def totalMapping : EnumerationMapping totalText :=
  totalText.mapAtoms [("每次选举所投的票数", .castCount), ("多于投票人数的无效", .invalidElection),
    ("等于或者少于投票人数的有效", .withinVoters)]

@[norm_projection] def totalProjection : EnumerationProjection totalText :=
  totalMapping.statement .effect "选举"
    (decode := totalMapping.decodeStrippedSplit "，" "所投的票数" "" "每次选举所投的票数，")
    (variants := [(fun s => s.replace "多于" "不少于", none)])
    (wrongActors := ["选票"])

@[legal_model] def paperText : LegalModel (List Clause) :=
  paper.withExpected [.chosenCount, .voidPaper, .withinSeats]

@[legal_model] def paperMapping : EnumerationMapping paperText :=
  paperText.mapAtoms [("每一选票所选的人数", .chosenCount), ("多于规定应选代表人数的作废", .voidPaper),
    ("等于或者少于规定应选代表人数的有效", .withinSeats)]

@[norm_projection] def paperProjection : EnumerationProjection paperText :=
  paperMapping.statement .effect "选票"
    (decode := paperMapping.decodeStrippedSplit "，" "所选的人数" "" "每一选票所选的人数，")
    (variants := [(fun s => s.replace "作废" "无效", none)])
    (wrongActors := ["选举"])

theorem total_boundary (p t : Nat) :
    (total.expected p t = true ↔ t ≤ p) ∧ (total.expected p t = false ↔ p < t) := by
  simp [total, LegalModel.literal]

theorem paper_boundary (s x : Nat) :
    (paper.expected s x = true ↔ x ≤ s) ∧ (paper.expected s x = false ↔ s < x) := by
  simp [paper, LegalModel.literal]

/-- 未核齐原票范围时另传 none。已知投入但无法辨读的票占一个位置。 -/
@[legal_model] def reviewTotal : LegalModel (Option Nat → Option (List (Option Nat)) → Option Bool) :=
  total.withExpected fun voters batch => do
    let p ← voters
    let xs ← batch
    return total.expected p xs.length

@[legal_model] def reviewPaper : LegalModel (Option Nat → Option Nat → Option Bool) :=
  paper.withExpected fun seats chosen => do
    let s ← seats
    guard (s > 0)
    let x ← chosen
    return paper.expected s x

theorem pending (p s x : Option Nat) (xs : List (Option Nat)) :
    reviewTotal.expected none (some xs) = none ∧ reviewTotal.expected p none = none ∧
    reviewPaper.expected none x = none ∧ reviewPaper.expected (some 0) x = none ∧
    reviewPaper.expected s none = none := by
  cases p <;> rcases s with _ | (_ | n) <;> exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem independent_checks (p s x : Nat) (xs : List (Option Nat)) :
    reviewTotal.expected (some p) (some xs) = some (decide (xs.length ≤ p)) ∧
    reviewPaper.expected (some (s+1)) (some x) = some (decide (x ≤ s+1)) := by
  exact ⟨rfl, rfl⟩

@[legal_model] def kept : LegalModel (Nat → List Nat → List Nat) :=
  paper.withExpected (fun s xs => xs.filter (paper.expected s))
    (conclusion := "逐张保留所选人数未超过名额的票，不推定已通过其他检查。")

/-- 单票仅因超选而剔除，统一复用第二款的判定。 -/
@[legal_model] def overselected (s x : Nat) : Bool := !paper.expected s x

@[legal_model] def discarded : LegalModel (Nat → List Nat → List Nat) :=
  paper.withExpected (fun s xs => xs.filter (overselected s))
    (conclusion := "逐张列出超选的票，保留重复次数供核对原张数。")

/-- 同次原票未通过而仅看筛后票会通过。 -/
@[legal_model] def missed : LegalModel (Nat → Nat → List Nat → Bool) :=
  total.withExpected (fun p s xs =>
    !total.expected p xs.length && total.expected p (kept.expected s xs).length)
    (conclusion := "原张数超额而剔除超选票后不超额时，仅报筛后张数会漏报。")
    (scopeNote := "比较两种算法，须已核齐同次选举的票面、名额和投票人数。")

theorem partition_count (s : Nat) (xs : List Nat) :
    xs.length = (kept.expected s xs).length + (discarded.expected s xs).length := by
  change xs.length = (xs.filter (paper.expected s)).length +
    (xs.filter (overselected s)).length
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases h : paper.expected s x <;> simp [overselected, h] <;> omega

theorem reorder (p s : Nat) {xs ys : List Nat} (h : xs.Perm ys) :
    (kept.expected s xs).Perm (kept.expected s ys) ∧
    (discarded.expected s xs).Perm (discarded.expected s ys) ∧
    missed.expected p s xs = missed.expected p s ys := by
  have hk : (kept.expected s xs).Perm (kept.expected s ys) := h.filter (paper.expected s)
  exact ⟨hk, h.filter (overselected s), by simp only [missed, LegalModel.withExpected, h.length_eq, hk.length_eq]⟩

theorem missed_iff (p s : Nat) (xs : List Nat) :
    missed.expected p s xs = true ↔ (kept.expected s xs).length ≤ p ∧ p < xs.length := by
  simp [missed, total, LegalModel.literal, LegalModel.withExpected, and_comm]

theorem lost_margin (p s : Nat) (xs : List Nat) :
    missed.expected p s xs = true ↔
      0 < xs.length - p ∧ xs.length - p ≤ (discarded.expected s xs).length := by
  rw [missed_iff]
  have := partition_count s xs
  omega

theorem still_excess (p s : Nat) (xs : List Nat)
    (h : total.expected p (kept.expected s xs).length = false) :
    total.expected p xs.length = false := by
  rw [(total_boundary _ _).2] at h ⊢
  have := partition_count s xs
  omega

/-- 新增的超选票可以各选不同人数，首次漏报只取决于新增张数。 -/
theorem batch_miss (p s : Nat) (xs ys : List Nat)
    (ok : kept.expected s xs = xs) (fit : xs.length ≤ p)
    (over : ∀ x ∈ ys, overselected s x = true) :
    missed.expected p s (xs ++ ys) = true ↔ p - xs.length + 1 ≤ ys.length := by
  have drop : ys.filter (paper.expected s) = [] := by
    simpa [List.filter_eq_nil_iff, overselected] using over
  rw [missed_iff]
  change xs.filter (paper.expected s) = xs at ok
  simp only [kept, LegalModel.withExpected, List.filter_append, drop, ok,
    List.append_nil, List.length_append]
  omega

theorem first_miss (p s x d : Nat) (xs : List Nat)
    (ok : kept.expected s xs = xs) (fit : xs.length ≤ p) (over : s < x) :
    missed.expected p s (xs ++ List.replicate d x) = true ↔ p - xs.length + 1 ≤ d := by
  rw [batch_miss p s xs _ ok fit, List.length_replicate]
  intro y hy
  have eq := (List.mem_replicate.mp hy).2
  simp [eq, overselected, (paper_boundary s x).2.mpr over]

/-- 对任一恰好满额的原票序列，追加一张超选票会翻转第一款，却不改变保留序列。 -/
theorem same_record (s x : Nat) (xs : List Nat) (over : s < x) :
    kept.expected s (xs ++ [x]) = kept.expected s xs ∧
    total.expected xs.length xs.length = true ∧
    total.expected xs.length (xs ++ [x]).length = false := by
  simp [kept, LegalModel.withExpected, (paper_boundary s x).2.mpr over,
    (total_boundary _ _).1, (total_boundary _ _).2]

theorem no_reconstruction (p s : Nat) :
    ¬ ∃ f : List Nat → Bool, ∀ xs, f (kept.expected s xs) = total.expected p xs.length := by
  rintro ⟨f, h⟩
  let xs := List.replicate p s
  have size : xs.length = p := List.length_replicate
  obtain ⟨same, passed, failed⟩ := same_record s (s+1) xs (by omega)
  rw [size] at passed failed
  have a := h xs
  have b := h (xs ++ [s+1])
  rw [size, passed] at a
  rw [same, a, failed] at b
  contradiction

theorem classification (s x : Nat) (xs : List Nat) :
    (x ∈ kept.expected s xs ↔ x ∈ xs ∧ x ≤ s) ∧
    (x ∈ discarded.expected s xs ↔ x ∈ xs ∧ s < x) := by
  simp [kept, discarded, overselected, LegalModel.withExpected, (paper_boundary s x).1, (paper_boundary s x).2]

theorem kept_capacity (s : Nat) (xs : List Nat) :
    (kept.expected s xs).sum ≤ s * (kept.expected s xs).length := by
  change (xs.filter (paper.expected s)).sum ≤ s * (xs.filter (paper.expected s)).length
  induction xs with
  | nil => simp
  | cons x xs ih =>
    cases h : paper.expected s x with
    | false => simpa [h] using ih
    | true =>
      have := (paper_boundary s x).1.mp h
      simp [h, Nat.mul_succ]
      omega

theorem turnout_capacity (p s : Nat) (xs : List Nat) (h : total.expected p xs.length = true) :
    (kept.expected s xs).sum ≤ s * p := by
  have := (total_boundary _ _).1.mp h
  have := partition_count s xs
  exact Nat.le_trans (kept_capacity s xs) (Nat.mul_le_mul_left s (by omega))

/-- 已核排名给出的最低人次不超过保留票实际人次时，
    原张数合格足以满足既有排名模型的人次上限。每人得票上限仍需单独核对。 -/
theorem ranking_capacity (p s v higher peers : Nat) (xs : List Nat)
    (ok : total.expected p xs.length = true)
    (rank : (higher + peers + 1) * v + higher ≤ (kept.expected s xs).sum) :
    Procedure.capacity.expected s p v higher peers = true ↔
      v ≤ p ∧ (higher = 0 ∨ v < p) := by
  have bound := Nat.le_trans rank (turnout_capacity p s xs ok)
  simp [Procedure.capacity, bound]

/-- 单席、两名候选人且无人另选他人。按仅甲、仅乙、皆未选和双选输入张数。 -/
@[legal_model] def fourTypes : LegalModel (Nat → Nat → Nat → Nat → List Nat) :=
  paper.withExpected (fun a b neither both =>
    List.replicate (a + b) 1 ++ List.replicate neither 0 ++ List.replicate both 2)
    (conclusion := "仅选甲或仅选乙各算一人，皆未选算零人，皆选算两人。")
    (scopeNote := "只适用于单席、两名候选人且无人另选他人的完整记录。")

theorem four_counts (a b neither both : Nat) :
    (fourTypes.expected a b neither both).length = a + b + neither + both ∧
    (discarded.expected 1 (fourTypes.expected a b neither both)).length = both := by
  simp only [fourTypes, discarded, LegalModel.withExpected, List.length_append,
    List.length_replicate, List.filter_append, List.filter_replicate]
  simp [overselected, paper, LegalModel.literal]

theorem four_missed (p a b neither both : Nat) :
    missed.expected p 1 (fourTypes.expected a b neither both) = true ↔
      a + b + neither ≤ p ∧ p < a + b + neither + both := by
  rw [lost_margin, (four_counts ..).1, (four_counts ..).2]
  omega

theorem lost_paper_pair :
    kept.expected 2 [2,1,3] = kept.expected 2 [2,1] ∧
    missed.expected 2 2 [2,1,3] = true ∧ missed.expected 2 2 [2,1] = false ∧
    missed.expected 2 2 [2,1,2] = false ∧ missed.expected 2 2 [2,1,1,3] = false := by
  decide

theorem separate_limits :
    total.expected 2 [2,3].length = true ∧ kept.expected 2 [2,3] = [2] ∧
    kept.expected 2 [1,1,1] = [1,1,1] ∧ (kept.expected 2 [1,1,1]).sum ≤ 2 * 2 ∧
    total.expected 2 [1,1,1].length = false ∧
    reviewTotal.expected (some 2) (some [some 1, some 2, none]) = some false ∧
    reviewPaper.expected (some 2) none = none ∧ reviewPaper.expected (some 2) (some 0) = some true := by
  decide

end CnLaw.Semantics.Constitutional.Election.BallotCount
