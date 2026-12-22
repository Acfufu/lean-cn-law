import CnLaw.Semantics.Social.UnemploymentInsurance.RepeatClaim

/-!
# 视同缴费工龄与多次再失业后的余额

限普通待遇。首次缴费记录由经办机构认定，随后各轮均已领金再就业。
核对月数，不推定地方核定标准。记录不符或超出场景时返回 none。
-/
namespace CnLaw.Semantics.UnemploymentTransition

open CnLaw UnemploymentBenefitDuration

@[legal_source] def durationProvision : LawSource.SourceText where
  provision := ⟨.registered "social_insurance_law", "2018-12-29", 46, "1"⟩
  quotation := "失业人员失业前用人单位和本人累计缴费满一年不足五年的，领取失业保险金的期限最长为十二个月；累计缴费满五年不足十年的，领取失业保险金的期限最长为十八个月；累计缴费十年以上的，领取失业保险金的期限最长为二十四个月。重新就业后，再次失业的，缴费时间重新计算，领取失业保险金的期限与前次失业应当领取而尚未领取的失业保险金的期限合并计算，最长不超过二十四个月。"

@[legal_source] def deemedService : LawSource.SourceText where
  provision := ⟨.registered "unemployment_benefit_measures", "2024-06-14", 15, "1.1"⟩
  quotation := "（一）实行个人缴纳失业保险费前，按国家规定计算的工龄视同缴费时间，与《条例》发布后缴纳失业保险费的时间合并计算。"

/-- 初次核定，两个输入依次为认定的视同月数和条例发布后实缴月数。 -/
@[legal_model] def firstLimit : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := deemedService
     methods := [.literal, .systematic]
     conclusion := "两段合并后依累计缴费确定国家期限上限。"
     scopeNote := "零表示未达到一年门槛。上限不代表实领。"
     supporting := [⟨durationProvision, .relatedProvision, "累计缴费分档。"⟩]
     externalFacts := ["两段时间已核实可合并，重叠与零散天数已由经办机构处理。"] },
   fun service actual => nationalCeiling (service + actual)⟩

theorem omission_changes_limit_iff (s a : Nat) :
    nationalCeiling a < firstLimit.expected s a ↔
      (a < 12 ∧ 12 ≤ s + a) ∨ (a < 60 ∧ 60 ≤ s + a) ∨ (a < 120 ∧ 120 ≤ s + a) := by
  change nationalCeiling a < nationalCeiling (s + a) ↔ _
  unfold nationalCeiling
  (repeat' split) <;> omega

/-- 每项依次为本轮缴费、新增核定、已领。输出末期余额与各轮合并后支领前
距上限的最小差额。空表没有发生合并，差额初值取24。 -/
@[legal_model] def replay :
    LegalModel (List (Nat × Nat × Nat) → Nat → Option (Nat × Nat)) :=
  ⟨{ source := durationProvision
     methods := [.literal, .systematic]
     conclusion := "每轮按新缴费核对新增期限，与旧余额合并封顶后扣除已领。"
     scopeNote := "从已核实的未领余额开始。仅核对各轮有新增核定且已实际领取的记录。"
     supporting := [
       ⟨⟨⟨.registered "unemployment_insurance_regulation", "1999-01-22", 17, "1"⟩,
          "失业人员失业前所在单位和本人按照规定累计缴费时间满1年不足5年的，领取失业保险金的期限最长为12个月；累计缴费时间满5年不足10年的，领取失业保险金的期限最长为18个月；累计缴费时间10年以上的，领取失业保险金的期限最长为24个月。重新就业后，再次失业的，缴费时间重新计算，领取失业保险金的期限可以与前次失业应领取而尚未领取的失业保险金的期限合并计算，但是最长不得超过24个月。"⟩, .relatedProvision, "缴费档位、重新计算与期限合并。"⟩,
       ⟨⟨⟨.registered "unemployment_benefit_measures", "2024-06-14", 15, "1.2"⟩,
          "（二）失业人员在领取失业保险金期间重新就业后再次失业的，缴费时间重新计算，其领取失业保险金的期限可以与前次失业应领取而尚未领取的失业保险金的期限合并计算，但是最长不得超过24个月。失业人员在领取失业保险金期间重新就业后不满一年再次失业的，可以继续申领其前次失业应领取而尚未领取的失业保险金。"⟩, .relatedProvision, "领金期间再就业后重新计算，短期续领另查。"⟩]
     assumptions := ["依社会保险法合并。超出上限部分不进入后期余额。"]
     externalFacts := ["各轮非缴费资格已满足，缴费记录独立，地方核定另核。"] },
   fun rows => rows.foldr (fun (credit, added, paid) next old =>
     let total := combinedMonths old added
     if old ≤ 24 ∧ 0 < added ∧ added ≤ nationalCeiling credit ∧ 0 < paid ∧ paid ≤ total then
       (next (total - paid)).map fun (last, gap) => (last, min (24 - total) gap)
     else none) (fun old => if old ≤ 24 then some (old, 24) else none)⟩

variable (rows : List (Nat × Nat × Nat)) (old last gap : Nat)

theorem empty_iff :
    replay.expected [] old = some (last, gap) ↔ old ≤ 24 ∧ last = old ∧ gap = 24 := by
  simp [replay, eq_comm, and_comm, and_left_comm]

theorem step_iff (c a p : Nat) :
    replay.expected ((c, a, p) :: rows) old = some (last, gap) ↔
      old ≤ 24 ∧ 0 < a ∧ a ≤ nationalCeiling c ∧ 0 < p ∧ p ≤ min 24 (old + a) ∧
      ∃ g, replay.expected rows (min 24 (old + a) - p) = some (last, g) ∧
        gap = min (24 - (old + a)) g := by
  change (if old ≤ 24 ∧ 0 < a ∧ a ≤ nationalCeiling c ∧ 0 < p ∧ p ≤ min 24 (old + a)
    then (replay.expected rows (min 24 (old + a) - p)).map
      (fun x => (x.1, min (24 - min 24 (old + a)) x.2)) else none) = _ ↔ _
  rw [show 24 - min 24 (old + a) = 24 - (old + a) by omega]
  split
  · next h =>
      obtain ⟨b, i, j, k, l⟩ := h
      cases replay.expected rows (min 24 (old + a) - p) with
      | none => simp [b, i, j, k, l]
      | some pair =>
        obtain ⟨x, y⟩ := pair
        simp [b, i, j, k, l, and_assoc, eq_comm]
  · next h =>
      simp only [reduceCtorEq, false_iff]
      rintro ⟨b, i, j, k, l, _⟩
      exact h ⟨b, i, j, k, l⟩

/-- 空值也可能表示应转查续领等其他路径，不能据此认定不享受待遇。 -/
theorem review_iff (c a p : Nat) :
    replay.expected ((c, a, p) :: rows) old = none ↔
      24 < old ∨ a = 0 ∨ nationalCeiling c < a ∨ p = 0 ∨ min 24 (old + a) < p ∨
      replay.expected rows (min 24 (old + a) - p) = none := by
  change (if old ≤ 24 ∧ 0 < a ∧ a ≤ nationalCeiling c ∧ 0 < p ∧ p ≤ min 24 (old + a)
    then (replay.expected rows (min 24 (old + a) - p)).map
      (fun x => (x.1, min (24 - min 24 (old + a)) x.2)) else none) = none ↔ _
  split
  · simp only [Option.map_eq_none_iff]
    grind
  · simp only [true_iff]
    omega

/-- 同一组后续记录下，较大期初余额多出的部分，至多保留历轮最小差额。
只要求小账能通过核对，大账能通过是结论的一部分。 -/
theorem surviving_difference (extra : Nat)
    (valid : replay.expected rows old = some (last, gap)) (bound : old + extra ≤ 24) :
    ∃ g, replay.expected rows (old + extra) = some (last + min extra gap, g) := by
  induction rows generalizing old gap extra with
  | nil =>
    obtain ⟨_, rfl, rfl⟩ := (empty_iff ..).mp valid
    exact ⟨24, (empty_iff ..).mpr ⟨bound, by omega, rfl⟩⟩
  | cons row rows ih =>
    obtain ⟨c, a, p⟩ := row
    obtain ⟨_, ha, hc, hp, ht, g, tail, rfl⟩ := (step_iff ..).mp valid
    obtain ⟨g', higher⟩ := ih _ _ (min extra (24 - (old + a))) tail (by omega)
    rw [show min 24 (old + a) - p + min extra (24 - (old + a)) =
      min 24 (old + extra + a) - p by omega, Nat.min_assoc] at higher
    exact ⟨_, (step_iff ..).mpr ⟨bound, ha, hc, hp, by omega, g', higher, rfl⟩⟩

theorem equal_balance_iff (extra : Nat)
    (lower : replay.expected rows old = some (last, gap)) (bound : old + extra ≤ 24) :
    (∃ g, replay.expected rows (old + extra) = some (last, g)) ↔ extra = 0 ∨ gap = 0 := by
  obtain ⟨u, hu⟩ := surviving_difference rows old last gap extra lower bound
  rw [hu]
  simp only [Option.some.injEq, Prod.mk.injEq]
  constructor
  · rintro ⟨_, h, _⟩
    omega
  · intro h
    exact ⟨u, by omega, rfl⟩

/-- 过渡工龄只并入第一行。通过后，后续核对仅接收实际余额。 -/
theorem first_record_iff (s a award paid : Nat) :
    replay.expected ((s + a, award, paid) :: rows) 0 = some (last, gap) ↔
      0 < award ∧ award ≤ firstLimit.expected s a ∧ 0 < paid ∧ paid ≤ award ∧
      ∃ g, replay.expected rows (award - paid) = some (last, g) ∧ gap = min (24 - award) g := by
  have h : nationalCeiling (s + a) ≤ 24 := by
    unfold nationalCeiling
    (repeat' split) <;> omega
  rw [step_iff]
  simp only [Nat.zero_le, true_and, Nat.zero_add, firstLimit]
  by_cases ha : award ≤ nationalCeiling (s + a)
  · rw [Nat.min_eq_right (Nat.le_trans ha h)]
  · simp [ha]

/-- 对一份完整通过的账目，漏掉视同工龄是否改变复核结果取决于实际核定。
即使后续合并使两份账都达到上限，也不能消除首轮的超档记录。 -/
theorem omission_review_iff (s a award paid : Nat)
    (valid : replay.expected ((s + a, award, paid) :: rows) 0 = some (last, gap)) :
    replay.expected ((a, award, paid) :: rows) 0 = none ↔ nationalCeiling a < award := by
  obtain ⟨_, ha, _, hp, ht, g, tail, _⟩ := (step_iff ..).mp valid
  rw [review_iff, tail]
  simp only [reduceCtorEq, or_false]
  omega

/-- 输入是测试账目。第二轮若把旧工龄再次加到59个月，错误的13个月会通过。 -/
theorem transition_examples :
    firstLimit.expected 1 11 = 12 ∧ firstLimit.expected 1 59 = 18 ∧
    firstLimit.expected 1 119 = 24 ∧
    replay.expected [(59, 18, 3), (59, 12, 4)] 0 = none ∧
    replay.expected [(1 + 59, 18, 3), (59, 12, 4)] 0 = some (20, 0) ∧
    replay.expected [(59, 12, 3), (59, 12, 4)] 0 = some (17, 3) ∧
    replay.expected [(1 + 59, 18, 3), (59, 13, 4)] 0 = none ∧
    replay.expected [(1 + 59, 18, 3), (60, 13, 4)] 0 = some (20, 0) ∧
    replay.expected [(1 + 59, 18, 3), (59, 12, 25)] 0 = none := by decide

/-- 先缩小差额，再恰好触顶。即使后来余额再次下降，差额也不恢复。 -/
theorem convergence_examples :
    replay.expected [(60, 14, 5), (12, 6, 3)] 8 = some (20, 1) ∧
    replay.expected [(60, 14, 5), (12, 6, 3)] 11 = some (21, 0) ∧
    replay.expected [(60, 14, 5), (12, 6, 3), (12, 4, 10)] 8 = some (14, 0) ∧
    replay.expected [(60, 14, 5), (12, 6, 3), (12, 4, 10)] 11 = some (14, 0) := by decide

end CnLaw.Semantics.UnemploymentTransition
