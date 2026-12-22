import CnLaw.Semantics.CivilCommercial.ConsumerProtection.Defect
import CnLaw.Semantics.CivilCommercial.ConsumerProtection.OnlineReturns
import CnLaw.Semantics.CivilCommercial.ConsumerProtection.Editions
import CnLaw.Kernel.Organization

/-!
《中华人民共和国消费者权益保护法》（2013年第二次修正，2014年3月15日起施行）
第54条、第25条第3款，衔接第23条第3款。限生活消费网购的同一件商品及其销售者。
https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html
-/
namespace CnLaw.Semantics.ConsumerProtection.AdministrativeReturn
open CnLaw CnLaw.Organization CnLaw.Semantics.ConsumerDefect CnLaw.Semantics.OnlineReturns
open Std.Time

@[legal_source] def findingText : LawSource.SourceText where
  provision := .fromFamily Editions.family .v2013 54 "1"
  quotation := "依法经有关行政部门认定为不合格的商品，消费者要求退货的，经营者应当负责退货。"

@[legal_model] def duty : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := findingText
     methods := [.literal]
     conclusion := "行政部门依法认定不合格、认定范围覆盖该商品且消费者要求退货时，经营者负责退货。"
     scopeNote := "只核对第54条。没有查到认定资料不当然表示不存在认定。"
     externalFacts := ["有关行政部门依法作出的不合格认定、涉及批次及商品同一性、消费者退货请求。"] },
   fun finding covers demand => (finding.and covers).and demand⟩

theorem duty_exact (f c d : FactStatus) :
    (duty.expected f c d = .established ↔
      f = .established ∧ c = .established ∧ d = .established) ∧
    (duty.expected f c d = .negated ↔
      f = .negated ∨ c = .negated ∨ d = .negated) ∧
    (duty.expected f c d = .undetermined ↔
      f ≠ .negated ∧ c ≠ .negated ∧ d ≠ .negated ∧
      (f = .undetermined ∨ c = .undetermined ∨ d = .undetermined)) := by
  cases f <;> cases c <;> cases d <;> decide

/-- 同一份认定，错批、批次不明、批次吻合须分别处理。 -/
theorem batch_decides (c : FactStatus) :
    duty.expected .established c .established = c := by cases c <;> decide

@[legal_source] def repaymentText : LawSource.SourceText where
  provision := .fromFamily Editions.family .v2013 25 "3"
  quotation := "消费者退货的商品应当完好。经营者应当自收到退回商品之日起七日内返还消费者支付的商品价款。退回商品的运费由消费者承担；经营者和消费者另有约定的，按照约定。"

/-- 已核实的本单价款退款，依次为入账日序、当日是否超过适用截止时点、分。
仅末日用到时点。提前退付也冲减余额。退货资格可以来自承诺，须另核本款期限的适用依据。 -/
@[legal_model] def gapsFen :
    LegalModel (Entitlement → FactStatus → Option Nat → Nat → Nat →
      Option (List (Nat × Bool × Nat)) → Option (Nat × Nat)) :=
  ⟨{ source := repaymentText
     methods := [.literal]
     conclusion := "分别核对七日届满时及此后核对时，实付商品价款尚未退还的部分。"
     scopeNote := "限完好退回的单件现金交易。单有退货承诺不推定适用本款七日退款期限。"
     assumptions := ["按确认的有效退款入账时点记账，已核对顺延和末日截止时点，不判断一次退清。"]
     externalFacts := ["无理由退货资格、本款期限的适用依据、卖方收货日、顺延天数、实付价及截至核对时完整退款明细。"] },
   fun claim basis receipt extension paidFen records => do
     guard (claim == .eligible && basis == .established)
     let r ← receipt
     let xs ← records
     let last := r + 7 + extension
     let within := xs.filter fun x => decide (x.1 < last ∨ (x.1 = last ∧ x.2.1 = false))
     return (paidFen - (within.map fun x => x.2.2).sum, paidFen - (xs.map fun x => x.2.2).sum)⟩

theorem gaps_exact (claim : Entitlement) (basis : FactStatus) (receipt : Option Nat)
    (n paidFen : Nat)
    (records : Option (List (Nat × Bool × Nat))) (dueFen remainingFen : Nat) :
    gapsFen.expected claim basis receipt n paidFen records = some (dueFen,remainingFen) ↔
    ∃ r xs, claim = .eligible ∧ basis = .established ∧ receipt = some r ∧ records = some xs ∧
      dueFen = paidFen - (xs.map fun x => if x.1 > r + 7 + n ∨
        (x.1 = r + 7 + n ∧ x.2.1 = true) then 0 else x.2.2).sum ∧
      remainingFen = paidFen - (xs.map fun x => x.2.2).sum := by
  have eqSum (xs : List (Nat × Bool × Nat)) (last : Nat) :
      ((xs.filter fun x => decide (x.1 < last ∨ (x.1 = last ∧ x.2.1 = false))).map
        fun x => x.2.2).sum =
      (xs.map fun x => if x.1 > last ∨ (x.1 = last ∧ x.2.1 = true) then 0 else x.2.2).sum := by
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      rcases x with ⟨day, clock, amountFen⟩
      simp at ih
      rcases Nat.lt_trichotomy day last with h | h | h
      · simp [h, Nat.ne_of_lt h, Nat.not_lt_of_ge (Nat.le_of_lt h), ih]
      · subst day
        cases clock <;> simp [ih]
      · simp [h, Nat.ne_of_gt h, Nat.not_lt_of_ge (Nat.le_of_lt h), ih]
  simp at eqSum
  cases claim <;> cases basis <;> cases receipt <;> cases records <;>
    simp [gapsFen, guard, bind, Option.bind, failure, pure, eqSum] <;> grind

/-- 记录缺失不能当作一笔未退。退货资格和退款期限的适用依据也须分别查明。 -/
theorem gaps_none_iff (claim : Entitlement) (basis : FactStatus) (receipt : Option Nat)
    (n paidFen : Nat) (records : Option (List (Nat × Bool × Nat))) :
    gapsFen.expected claim basis receipt n paidFen records = none ↔
      claim ≠ .eligible ∨ basis ≠ .established ∨ receipt = none ∨ records = none := by
  cases claim <;> cases basis <;> cases receipt <;> cases records <;>
    simp [gapsFen, guard, bind, Option.bind, failure, pure]

/-- 定作商品另有七日无理由退货承诺。退货成立，单凭这一点仍不能定出七日退款差额。
即使货款恰在期限次日全额到账，也须先核实适用该期限的依据。 -/
theorem promised_custom (basis : FactStatus) (r n paidFen : Nat) (confirm : Confirmation) :
    let claim := returnClaim (scope .custom (some true) confirm) .intact .timely
    let resultFen :=
      gapsFen.expected claim basis (some r) n paidFen (some [(r + 7 + n + 1, false, paidFen)])
    claim = .eligible ∧ (resultFen = none ↔ basis ≠ .established) ∧
      (resultFen = some (paidFen, 0) ↔ basis = .established) := by
  cases basis <;> simp [returnClaim, scope, conditionMet, gapsFen, guard, bind, Option.bind,
    failure, pure]

/-- 定作商品无额外承诺。即使争议在六个月内发现，也须独立查明行政认定。
发现跨越末日会改变举证分配，但已成立的第54条义务不因定作而消失。 -/
theorem custom_crossing (a : PlainDate) (n : Nat) (filed : Option Int)
    (ordered : a.toEpochDay.val ≤ lastDay a n) (confirm : Confirmation)
    (condition : Condition) (notice : Timing) (basis : FactStatus)
    (receipt : Option Nat) (ext paidFen : Nat)
    (xs : Option (List (Nat × Bool × Nat))) :
    let facts : Facts := ⟨true, .durableGoods, true⟩
    let sale : Product × Option Bool := (.custom, some false)
    let claim := returnClaim (scope sale.1 sale.2 confirm) condition notice
    sale = (.custom, some false) ∧
    allocate facts a (some (lastDay a n)) (some n) filed = .operator ∧
    allocate facts a (some (lastDay a n + 1)) (some n) filed = .noShiftUnder23 ∧
    duty.expected .undetermined .established .established = .undetermined ∧
    duty.expected .established .established .established = .established ∧
    claim = .outsideRule ∧ gapsFen.expected claim basis receipt ext paidFen xs = none := by
  obtain ⟨h,k⟩ := cutoff ⟨true, .durableGoods, true⟩ (by decide) a n filed ordered
  exact ⟨rfl,h,k,rfl,rfl,rfl,rfl⟩

theorem split_at_cutoff (r n paidFen earlyFen lateFen : Nat) :
    gapsFen.expected .eligible .established (some r) n paidFen
      (some [(r + 7 + n, false, earlyFen), (r + 7 + n, true, lateFen)]) =
      some (paidFen - earlyFen, paidFen - (earlyFen + lateFen)) := by
  simp [gapsFen, guard, bind, Option.bind, pure]

example : gapsFen.expected (returnClaim (scope .ordinary (some false) .absent)
    .intact (timing 100 107 (some 107) (some false))) .established (some 111) 0 10000
    (some [(118,false,8000), (119,false,2000)]) = some (2000,0) := by decide

example : gapsFen.expected .eligible .established (some 111) 1 10000
    (some [(118,false,8000), (119,false,2000)]) = some (0,0) := by decide

/-- 顺延不能增加到期欠额，核对日不变时也不改变累计欠额。 -/
theorem extension_bound (r n m paidFen : Nat) (xs : List (Nat × Bool × Nat))
    (dueFen remainingFen laterDueFen laterRemainingFen : Nat) (later : n ≤ m)
    (first : gapsFen.expected .eligible .established (some r) n paidFen (some xs) =
      some (dueFen, remainingFen))
    (second : gapsFen.expected .eligible .established (some r) m paidFen (some xs) =
      some (laterDueFen, laterRemainingFen)) :
    remainingFen = laterRemainingFen ∧ laterRemainingFen ≤ laterDueFen ∧ laterDueFen ≤ dueFen := by
  rw [gaps_exact] at first second
  simp at first second
  let creditFen := fun (k : Nat) (x : Nat × Bool × Nat) =>
    if x.1 > r + 7 + k ∨ (x.1 = r + 7 + k ∧ x.2.1 = true) then 0 else x.2.2
  have bounds (ys : List (Nat × Bool × Nat)) :
      (ys.map (creditFen n)).sum ≤ (ys.map (creditFen m)).sum ∧
      (ys.map (creditFen m)).sum ≤ (ys.map fun x => x.2.2).sum := by
    induction ys with
    | nil => exact ⟨Nat.le_refl _, Nat.le_refl _⟩
    | cons x ys ih =>
      simp only [List.map_cons, List.sum_cons]
      have step : creditFen n x ≤ creditFen m x ∧ creditFen m x ≤ x.2.2 := by
        unfold creditFen
        split <;> split <;> grind
      exact ⟨Nat.add_le_add step.1 ih.1, Nat.add_le_add step.2 ih.2⟩
  obtain ⟨ha,hb⟩ := first
  obtain ⟨hc,hd⟩ := second
  rw [ha,hb,hc,hd]
  exact ⟨rfl, Nat.sub_le_sub_left (bounds xs).2 _, Nat.sub_le_sub_left (bounds xs).1 _⟩

theorem records_distinct (r n paidFen : Nat) :
    gapsFen.expected .eligible .established (some r) n paidFen none = none ∧
    gapsFen.expected .eligible .established (some r) n paidFen (some []) = some (paidFen, paidFen) := by
  exact ⟨rfl, rfl⟩

example :
    let a := PlainDate.ofYearMonthDayClip 2023 8 31
    let f : Facts := ⟨true, .durableGoods, true⟩
    allocate f a (some (PlainDate.ofYearMonthDayClip 2024 2 29).toEpochDay.val) (some 0) none =
      .operator ∧
    allocate f a (some (PlainDate.ofYearMonthDayClip 2024 3 1).toEpochDay.val) (some 0) none =
      .noShiftUnder23 := by decide

end CnLaw.Semantics.ConsumerProtection.AdministrativeReturn
