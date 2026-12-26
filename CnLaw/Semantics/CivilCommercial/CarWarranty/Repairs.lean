import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 家用汽车三包 · 累计修理与消费者选择

原质检总局令第150号（2012-12-29公布，2013-10-01施行）
https://www.samr.gov.cn/fgs/zcfg/art/2023/art_9fba188e30944b618bfe670a00e9a1c5.html
市场监管总局令第43号（2021-07-22公布，2022-01-01施行，第42条同时废止前令）
https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6be7658b4a754005b6c6c25f137076ee.html
两个独立命令分别核验，不据维修日期自动选择个案适用的规范。
-/

namespace CnLaw.Semantics.CarWarranty
open CnLaw CnLaw.Organization

/-- 同一辆车一次实际质量修理的稳定编号（不同工单号可能指向同次修理）。问题编号按查明的同一性分组，
一次可处理多个问题。none 表示分组未查明。时间以分钟精确记录，
各扣除字段经核实互不重叠，动力蓄电池运输仅填未归入特殊件运输的部分。 -/
@[legal_model] structure Repair where
  id : Nat
  issues : Option (List Nat)
  elapsed : Option Nat
  customTransit : Option Nat
  rescueTravel : Option Nat
  batteryTransit : Option Nat
  deriving DecidableEq

/-- 本令适用、三包有效期内发生本条情形及凭据条件均按个案分别核实。
完整性指本车该三包周期内质量修理范围和事件身份已核清，排除保养等非质量事项。 -/
@[legal_model] structure File where
  applies : FactStatus
  inPeriod : FactStatus
  invoice : FactStatus
  certificate : FactStatus
  complete : Bool
  rows : List Repair

@[legal_model] def File.ready (f : File) : FactStatus :=
  ((f.applies.and f.inPeriod).and f.invoice).and f.certificate

/-- 相同记录只算一次。同号异文、范围或事件身份待核时保留未知。 -/
@[legal_model] def File.events (f : File) : Option (List Repair) :=
  let xs := f.rows.eraseDups
  if f.complete && (xs.map Repair.id).eraseDups.length == xs.length then some xs
  else none

/-- 取各问题所涉不同修理事件数的最大值。同次同一问题重复列出不重复计数。 -/
@[legal_model] def peak (xs : List Repair) : Option Nat := do
  let groups ← xs.mapM fun r => r.issues.bind fun ids =>
    if ids.isEmpty then none else some ids
  return groups.flatten.foldl (fun n k => max n (groups.countP (·.contains k))) 0

@[legal_auxiliary "仅作可缺失自然数与给定上界的严格比较"]
def above (bound : Nat) : Option Nat → FactStatus
  | none => .undetermined
  | some n => .ofBool (bound < n)

@[legal_auxiliary "仅对互斥分项合计作带下溢检查的减法"]
def residual (total a b c : Option Nat) : Option Nat := do
  let t ← total
  let deducted := (← a) + (← b) + (← c)
  if deducted > t then none else some (t - deducted)

@[legal_source] def old21 : LawSource.SourceText :=
  ⟨⟨.pending "aqsiq-150" "家用汽车产品修理、更换、退货责任规定", "2012-12-29", 21, "1"⟩,
   "在家用汽车产品三包有效期内，因产品质量问题修理时间累计超过35日的，或者因同一产品质量问题累计修理超过5次的，消费者可以凭三包凭证、购车发票，由销售者负责更换。"⟩

/-- 旧令没有新令的余时进位句。整日以外仅对单次不足一日的正时长计一日。
多于一日又有尾数时留待核实，不借用新令，也不按零日处理。 -/
@[legal_model] def oldDays : LegalModel (Repair → Option Nat) :=
  ⟨{ source := old21.atPosition 21 "2" "下列情形所占用的时间不计入前款规定的修理时间："
     supporting := [
       ⟨old21.atPosition 21 "2.1" "（一）需要根据车辆识别代号（VIN）等定制的防盗系统、全车线束等特殊零部件的运输时间；特殊零部件的种类范围由生产者明示在三包凭证上；",
        .relatedProvision, "核定特殊件运输范围。"⟩,
       ⟨old21.atPosition 21 "2.2" "（二）外出救援路途所占用的时间。",
        .relatedProvision, "只扣救援路途。"⟩,
       ⟨old21.atPosition 19 "2" "修理时间自消费者与修理者确定修理之时起，至完成修理之时止。一次修理占用时间不足24小时的，以1日计。",
        .relatedProvision, "采用同章单次时间口径。"⟩]
     methods := [.literal, .systematic]
     conclusion := "先扣特殊件运输与救援路途，动力蓄电池身份本身不另扣。"
     scopeNote := "仅核旧令第21条累计用时，净时为零时贡献零日。"
     assumptions := ["以扣除后的单次净时长适用第19条短时规则。"]
     externalFacts := ["确定修理及完工时刻、三包凭证明示范围、去重后的各段时间。"] },
   fun r => do
     let m ← residual r.elapsed r.customTransit r.rescueTravel (some 0)
     if m % 1440 = 0 then some (m / 1440)
     else if m < 1440 then some 1 else none⟩

@[legal_source] def new24 : LawSource.SourceText :=
  ⟨⟨.pending "samr-43" "家用汽车产品修理更换退货责任规定", "2021-07-22", 24, "1.4"⟩,
   "（四）因质量问题累计修理时间超过30日，或者因同一质量问题累计修理超过4次的。"⟩

@[legal_model] def newDays : LegalModel (Repair → Option Nat) :=
  ⟨{ source := new24.atPosition 24 "3" "需要根据车辆识别代号（VIN）等定制的防盗系统、全车主线束等特殊零部件和动力蓄电池的运输时间，以及外出救援路途所占用的时间，不计入本条第一款第（四）项规定的修理时间。"
     supporting := [
       ⟨new24.atPosition 40 "6" "单次修理时间，指自消费者与修理者确定修理之时至完成修理之时。以小时计算，每满24小时，为1日；余下时间不足24小时的，以1日计。",
        .relatedProvision, "每次分别换日。"⟩,
       ⟨new24.atPosition 40 "7" "累计修理时间，指单次修理时间累加之和。",
        .relatedProvision, "将各次所得日数相加。"⟩]
     methods := [.literal, .systematic]
     conclusion := "扣除特殊件运输、动力蓄电池运输及救援路途，单次每满24小时计一日，余时进一日。"
     scopeNote := "只计第24条时间，扣时不删除修理次数。"
     assumptions := ["按分钟无损表示小时数，先扣除再按次进位。"]
     externalFacts := ["修理起止、特殊件类别、经核实互不重叠的运输和路途时长。"] },
   fun r => do
     let m ← residual r.elapsed r.customTransit r.rescueTravel r.batteryTransit
     return (m + 1439) / 1440⟩

@[legal_model] def cumulative (days : Repair → Option Nat) (xs : List Repair) : Option Nat :=
  (xs.mapM days).map List.sum

@[legal_model] def oldExchange : LegalModel (File → FactStatus) :=
  ⟨{ source := old21
     supporting := [
       ⟨old21.atPosition 27 "1" "消费者遗失家用汽车产品三包凭证的，销售者、生产者应当在接到消费者申请后10个工作日内予以补办。消费者向销售者、生产者申请补办三包凭证后，可以依照本规定继续享有相应权利。",
        .relatedProvision, "申请补办后继续享权。"⟩]
     methods := [.literal, .systematic]
     conclusion := "消费者可凭据向销售者要求更换，质量修理累计超过35日或同一问题超过5次即可。"
     scopeNote := "仅第21条更换路径，不判最终责任或排除退货。"
     assumptions := ["同次修理按问题分别计次，累计时间仅计一次。"]
     externalFacts := ["适用旧令、三包有效期、发票及凭证条件（含第27条补办申请效果）、质量修理清单及问题同一性。"] },
   fun f => f.ready.and ((above 35 (f.events.bind (cumulative oldDays.expected))).or
     (above 5 (f.events.bind peak)))⟩

/-- 更换条件可由第21条或其他路径满足，另查两类车源。 -/
@[legal_model] def oldReturn : LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := old21.atPosition 23 "1" "在家用汽车产品三包有效期内，符合更换条件，销售者无同品牌同型号家用汽车产品，也无不低于原车配置的家用汽车产品向消费者更换的，消费者可以选择退货，销售者应当负责为消费者退货。"
     methods := [.literal]
     conclusion := "具备更换条件，且两类车源均无，消费者可选择退货。"
     scopeNote := "仅旧令第23条选择权。"
     assumptions := ["后两项依次表示无同品牌同型号车、无不低于原配置车。"]
     externalFacts := ["旧令适用且在三包有效期内符合更换条件、两类车源情况。"] },
   fun eligible noSame noEquivalent => (eligible.and noSame).and noEquivalent⟩

/-- 输出为本项下可选择更换或退货的共同条件。选择由消费者作出。 -/
@[legal_model] def newChoice : LegalModel (File → FactStatus) :=
  ⟨{ source := new24
     supporting := [
       ⟨new24.atPosition 24 "1" "家用汽车产品在三包有效期内出现下列情形之一，消费者凭购车发票、三包凭证选择更换家用汽车产品或者退货的，销售者应当更换或者退货：",
        .relatedProvision, "首句限定期间、凭据、选择主体及销售者义务。"⟩]
     methods := [.literal, .systematic]
     conclusion := "质量修理累计超过30日或同一问题超过4次，消费者可凭据选择更换或退货，销售者应依选择履行。"
     scopeNote := "仅第24条第1款第4项，不判断其他路径、免责、费用或实际履行。"
     assumptions := ["问题编号表示实质同一性，单次多问题不重复累计时间。"]
     externalFacts := ["适用新令、三包有效期、购车发票、三包凭证、质量修理记录及问题归类。"] },
   fun f => f.ready.and ((above 30 (f.events.bind (cumulative newDays.expected))).or
     (above 4 (f.events.bind peak)))⟩

@[legal_auxiliary "对可缺失的逐项计算，全部有值时才允许取出列表"]
private theorem checked_map {α β : Type} (g : α → Option β) (xs : List α) :
    xs.mapM g = if xs.all (fun x => (g x).isSome) then some (xs.filterMap g) else none := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.mapM_cons, ih, List.filterMap_cons, List.all_cons]
    cases hx : g x <;> cases xs.all (fun x => (g x).isSome) <;> rfl

/-- 已核定的修理事件逐次换日后相加。只有每次都有日数，合计才有值。 -/
theorem cumulative_some_iff (days : Repair → Option Nat) (xs : List Repair) (n : Nat) :
    cumulative days xs = some n ↔
      (∀ r ∈ xs, days r ≠ none) ∧ (xs.filterMap days).sum = n := by
  rw [cumulative, checked_map]
  split <;> rename_i h <;> simp only [List.all_eq_true, Option.isSome_iff_ne_none] at h
  · exact ⟨fun e => ⟨h, Option.some.inj e⟩, fun e => congrArg some e.2⟩
  · exact iff_of_false (by intro e; cases e) (fun e => h e.1)

/-- 一次未能核定就不能给出合计，不能把该次按零日处理。 -/
theorem cumulative_none_iff (days : Repair → Option Nat) (xs : List Repair) :
    cumulative days xs = none ↔ ∃ r ∈ xs, days r = none := by
  simp only [cumulative, checked_map, Option.map_eq_none_iff]
  split <;> simp_all [List.all_eq_true, Option.isSome_iff_ne_none]

/-- 问题分组未核定或有空组时，不能把次数未明当作零次。 -/
theorem peak_none_iff (xs : List Repair) :
    peak xs = none ↔ ∃ r ∈ xs, r.issues = none ∨ r.issues = some [] := by
  let groups := fun r : Repair => r.issues.bind fun ids =>
    if ids.isEmpty then none else some ids
  have valid (r : Repair) :
      (groups r).isSome = true ↔ r.issues ≠ none ∧ r.issues ≠ some [] := by
    cases h : r.issues with
    | none => simp [groups, h]
    | some ids => cases ids <;> simp [groups, h]
  unfold peak
  rw [checked_map]
  split
  · rename_i all
    change xs.all (fun r => (groups r).isSome) = true at all
    simp only [List.all_eq_true, valid] at all
    refine iff_of_false (by intro h; cases h) ?_
    rintro ⟨r, hr, h | h⟩
    · exact (all r hr).1 h
    · exact (all r hr).2 h
  · rename_i bad
    change ¬ xs.all (fun r => (groups r).isSome) = true at bad
    simp only [List.all_eq_true, valid] at bad
    refine iff_of_true rfl ?_
    exact Classical.byContradiction fun h =>
      bad fun r hr => ⟨fun hn => h ⟨r, hr, .inl hn⟩, fun he => h ⟨r, hr, .inr he⟩⟩

@[legal_auxiliary "可缺失自然数比较与存在见证等价"]
private theorem above_iff (n : Nat) (x : Option Nat) :
    above n x = .established ↔ ∃ k, x = some k ∧ n < k := by
  cases x <;> simp [above, FactStatus.ofBool]
  split <;> simp_all

theorem old_exchange_iff (f : File) :
    oldExchange.expected f = .established ↔
      (((f.applies = .established ∧ f.inPeriod = .established) ∧
        f.invoice = .established) ∧ f.certificate = .established) ∧
      ((∃ d, f.events.bind (cumulative oldDays.expected) = some d ∧ 35 < d) ∨
       (∃ n, f.events.bind peak = some n ∧ 5 < n)) := by
  simp only [oldExchange, File.ready, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, above_iff]

theorem new_choice_iff (f : File) :
    newChoice.expected f = .established ↔
      (((f.applies = .established ∧ f.inPeriod = .established) ∧
        f.invoice = .established) ∧ f.certificate = .established) ∧
      ((∃ d, f.events.bind (cumulative newDays.expected) = some d ∧ 30 < d) ∨
       (∃ n, f.events.bind peak = some n ∧ 4 < n)) := by
  simp only [newChoice, File.ready, FactStatus.and_eq_established_iff,
    FactStatus.or_eq_established_iff, above_iff]

theorem old_return_iff (eligible noSame noEquivalent : FactStatus) :
    oldReturn.expected eligible noSame noEquivalent = .established ↔
      (eligible = .established ∧ noSame = .established) ∧ noEquivalent = .established := by
  simp only [oldReturn, FactStatus.and_eq_established_iff]

@[legal_auxiliary "可缺失的计数只有在已核实且不超界时才明确否定"]
private theorem above_negated_iff (n : Nat) (x : Option Nat) :
    above n x = .negated ↔ ∃ k, x = some k ∧ k ≤ n := by
  cases x <;> simp [above, FactStatus.ofBool_eq_negated_iff]

/-- 任一资格条件被否定，或日数、次数都已核实且均未超过旧令门槛。 -/
theorem old_exchange_negated_iff (f : File) :
    oldExchange.expected f = .negated ↔
      (((f.applies = .negated ∨ f.inPeriod = .negated) ∨
        f.invoice = .negated) ∨ f.certificate = .negated) ∨
      ((∃ d, f.events.bind (cumulative oldDays.expected) = some d ∧ d ≤ 35) ∧
       (∃ n, f.events.bind peak = some n ∧ n ≤ 5)) := by
  simp only [oldExchange, File.ready, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, above_negated_iff]

/-- 资格条件均成立时，一条路径待核且另一条未超界，不足以否定选择权。 -/
theorem new_choice_negated_iff (f : File) :
    newChoice.expected f = .negated ↔
      (((f.applies = .negated ∨ f.inPeriod = .negated) ∨
        f.invoice = .negated) ∨ f.certificate = .negated) ∨
      ((∃ d, f.events.bind (cumulative newDays.expected) = some d ∧ d ≤ 30) ∧
       (∃ n, f.events.bind peak = some n ∧ n ≤ 4)) := by
  simp only [newChoice, File.ready, FactStatus.and_eq_negated_iff,
    FactStatus.or_eq_negated_iff, above_negated_iff]

/-- 不具备更换条件，或有任一类可供更换的车，均排除旧令第23条这一路径。 -/
theorem old_return_negated_iff (eligible noSame noEquivalent : FactStatus) :
    oldReturn.expected eligible noSame noEquivalent = .negated ↔
      (eligible = .negated ∨ noSame = .negated) ∨ noEquivalent = .negated := by
  simp only [oldReturn, FactStatus.and_eq_negated_iff]

theorem unresolved_records (f : File) (h : f.ready = .established)
    (u : f.events = none) :
    oldExchange.expected f = .undetermined ∧ newChoice.expected f = .undetermined := by
  simp only [oldExchange, newChoice, h, u]
  decide

theorem new_net_days (id t a b c : Nat) (g : Option (List Nat)) (h : a + b + c ≤ t) :
    newDays.expected ⟨id, g, some t, some a, some b, some c⟩ =
      some ((t - (a + b + c) + 1439) / 1440) := by
  simp [newDays, residual, Nat.not_lt.mpr h]

theorem old_whole_days (id d a b : Nat) (g : Option (List Nat)) (c : Option Nat) :
    oldDays.expected ⟨id, g, some (d * 1440 + (a + b)), some a, some b, c⟩ =
      some d := by
  have h : ¬ d * 1440 + (a + b) < a + b := by omega
  simp [oldDays, residual, h]

/-- 旧令只扣两项，电池运输单列值即使未知也不影响换算。 -/
theorem old_short_days (id t a b : Nat) (g : Option (List Nat)) (c : Option Nat)
    (pos : a + b < t) (short : t - (a + b) < 1440) :
    oldDays.expected ⟨id, g, some t, some a, some b, c⟩ = some 1 := by
  have rem : (t - (a + b)) % 1440 ≠ 0 := by omega
  simp [oldDays, residual, Nat.not_lt.mpr (Nat.le_of_lt pos), rem, short]

theorem old_partial_days (id t a b : Nat) (g : Option (List Nat)) (c : Option Nat)
    (long : 1440 < t - (a + b)) (rem : (t - (a + b)) % 1440 ≠ 0) :
    oldDays.expected ⟨id, g, some t, some a, some b, c⟩ = none := by
  have valid : ¬ t < a + b := by omega
  simp [oldDays, residual, valid, rem, Nat.not_lt.mpr (Nat.le_of_lt long)]

/-- 超额扣除表示记录矛盾。新令须比较三项之和，不能让自然数减法把超额截成零。 -/
theorem new_excess_time (id t a b c : Nat) (g : Option (List Nat)) (h : t < a + b + c) :
    newDays.expected ⟨id, g, some t, some a, some b, some c⟩ = none := by
  simp [newDays, residual, h]

theorem old_excess_time (id t a b : Nat) (g : Option (List Nat)) (c : Option Nat)
    (h : t < a + b) :
    oldDays.expected ⟨id, g, some t, some a, some b, c⟩ = none := by
  simp [oldDays, residual, h]

/-- 两令共需的时间有一项缺失，两令均不能核定日数。 -/
theorem missing_common_time (r : Repair)
    (h : r.elapsed = none ∨ r.customTransit = none ∨ r.rescueTravel = none) :
    oldDays.expected r = none ∧ newDays.expected r = none := by
  rcases h with h | h | h <;>
    cases ht : r.elapsed <;> cases ha : r.customTransit <;>
    simp_all [oldDays, newDays, residual]

/-- 未查清单列电池运输时长时，新令不能定日数，旧令与该字段填零时相同。 -/
theorem missing_battery_time (r : Repair) (h : r.batteryTransit = none) :
    newDays.expected r = none ∧
    oldDays.expected r = oldDays.expected { r with batteryTransit := some 0 } := by
  refine ⟨?_, rfl⟩
  cases ht : r.elapsed <;> cases ha : r.customTransit <;> cases hb : r.rescueTravel <;>
    simp [newDays, residual, ht, ha, hb, h]

theorem inconsistent_time (id t a b c : Nat) (g : Option (List Nat)) (h : t < a + b) :
    oldDays.expected ⟨id, g, some t, some a, some b, some c⟩ = none ∧
    newDays.expected ⟨id, g, some t, some a, some b, some c⟩ = none := by
  exact ⟨old_excess_time id t a b g (some c) h, new_excess_time id t a b c g (by omega)⟩

/-- 分别假定各令适用，次数处于新旧门槛之间，且旧令计时未超限。 -/
theorem fifth_visit (f : File) (h : f.ready = .established)
    (n : f.events.bind peak = some 5) (d : Nat) (hd : d ≤ 35)
    (t : f.events.bind (cumulative oldDays.expected) = some d) :
    oldExchange.expected f = .negated ∧ newChoice.expected f = .established := by
  simp only [oldExchange, newChoice, n, h, t]
  have low : above 35 (some d) = .negated := by
    simp [above, FactStatus.ofBool, Nat.not_lt.mpr hd]
  rw [low]
  cases above 30 (f.events.bind (cumulative newDays.expected)) <;> decide

/-! ## 合成记录回归 -/

-- 两次不同问题的修理。新令恰好30日未超界，16日与15日相加则超过门槛。
-- 第二次时长待核且次数不足时，结果待核。若已知不在三包期内，该路径被排除。
example :
    let r := fun i m => Repair.mk i (some [i]) m (some 0) (some 0) (some 0)
    let f := fun m => File.mk .established .established .established .established true
      [r 1 (some (16 * 1440)), r 2 m]
    let over := f (some (15 * 1440))
    newChoice.expected (f (some (14 * 1440))) = .negated ∧
    newChoice.expected over = .established ∧ oldExchange.expected over = .negated ∧
    newChoice.expected (f none) = .undetermined ∧
    newChoice.expected { f none with inPeriod := .negated } = .negated := by decide


-- 计时与选择权援引的条款不同。除实际计算外，核对两版主条款和辅助条款的位置。
example :
    let pos := fun s : LawSource.SourceText => (s.provision.article, s.provision.paragraph)
    pos oldDays.reading.source = (21, "2") ∧
    oldDays.supporting.map pos = [(21, "2.1"), (21, "2.2"), (19, "2")] ∧
    pos oldExchange.reading.source = (21, "1") ∧ oldExchange.supporting.map pos = [(27, "1")] ∧
    pos oldReturn.reading.source = (23, "1") ∧
    pos newDays.reading.source = (24, "3") ∧ newDays.supporting.map pos = [(40, "6"), (40, "7")] ∧
    pos newChoice.reading.source = (24, "1.4") ∧ newChoice.supporting.map pos = [(24, "1")] := by
  decide

-- 同次列两项相同问题、同单重复上传都不能把四次变成五次。
example :
    let r := fun i => Repair.mk i (some [7, 7]) (some 60) (some 0) (some 0) (some 0)
    let f := File.mk .established .established .established .established true
      [r 1, r 2, r 3, r 4, r 4]
    newChoice.expected f = .negated ∧
    newChoice.expected { f with rows := r 5 :: f.rows } = .established ∧
    oldExchange.expected { f with rows := r 5 :: f.rows } = .negated ∧
    oldExchange.expected { f with rows := r 6 :: r 5 :: f.rows } = .established := by decide

-- 分组3+2，按次进位后恰好30日。末次多一分钟即跨界，同号异文则须核实。
example :
    let r := fun i k m => Repair.mk i (some [k]) (some m) (some 0) (some 0) (some 0)
    let xs := [r 1 1 (25*1440+1), r 2 1 1, r 3 1 1, r 4 2 1]
    let f := File.mk .established .established .established .established true
      (r 5 2 1440 :: xs)
    newChoice.expected f = .negated ∧
    newChoice.expected { f with rows := r 5 2 1441 :: xs } = .established ∧
    newChoice.expected { f with rows := r 5 2 1441 :: f.rows } = .undetermined := by decide

-- 时间可独立成立。扣除运输或路途后恰达门槛。
example :
    let f := fun d a b c => File.mk .established .established .established .established true
      [⟨1, some [3], some (d*1440), some (a*1440), some (b*1440), some (c*1440)⟩]
    oldExchange.expected (f 36 0 0 1) = .established ∧
    oldExchange.expected (f 36 1 0 0) = .negated ∧
    newChoice.expected (f 31 0 0 0) = .established ∧
    newChoice.expected (f 31 0 1 0) = .negated ∧
    newChoice.expected (f 31 0 0 1) = .negated := by decide

-- 不同问题的时间相加。凭据、适用和三包期分别核实。
example :
    let r := fun i => Repair.mk i (some [i]) (some (18*1440)) (some 0) (some 0) (some 0)
    let f := File.mk .established .established .established .established true [r 1, r 2]
    oldExchange.expected f = .established ∧ newChoice.expected f = .established ∧
    oldReturn.expected (oldExchange.expected f) .established .negated = .negated ∧
    oldReturn.expected (oldExchange.expected f) .established .established = .established ∧
    newChoice.expected { f with inPeriod := .negated } = .negated ∧
    oldExchange.expected { f with applies := .undetermined } = .undetermined ∧
    newChoice.expected { f with certificate := .undetermined } = .undetermined ∧
    oldExchange.expected { f with invoice := .undetermined } = .undetermined ∧
    newChoice.expected { f with complete := false } = .undetermined ∧
    oldExchange.expected { f with rows := [] } = .negated := by decide

-- 分组与计时各自留疑，不用一个未查明的分支阻断另一已证实分支。
example :
    let r := fun i => Repair.mk i (some [1]) none (some 0) (some 0) (some 0)
    let f := File.mk .established .established .established .established true
      [r 1, r 2, r 3, r 4, r 5]
    newChoice.expected f = .established ∧ oldExchange.expected f = .undetermined ∧
    newChoice.expected { f with rows := [⟨1, none, some (31*1440), some 0, some 0, some 0⟩] }
      = .established ∧
    oldDays.expected { r 1 with elapsed := some 1441 } = none ∧
    newDays.expected { r 1 with elapsed := some 1441 } = some 2 := by decide

-- 总时长60分钟。三项分别都未超限，合计59、60、61分钟分别留下1分钟、零、矛盾。
example :
    let r := fun c => Repair.mk 1 (some [1]) (some 60) (some 10) (some 20) c
    newDays.expected (r (some 29)) = some 1 ∧
    newDays.expected (r (some 30)) = some 0 ∧
    newDays.expected (r (some 31)) = none ∧
    newDays.expected (r none) = none ∧
    oldDays.expected (r (some 31)) = some 1 ∧ oldDays.expected (r none) = some 1 := by decide

-- 已有30日。末次仅扣电池运输，差一分钟会改变时间路径。第五次同题仍可凭次数成立。
example :
    let r := fun i c => Repair.mk i (some [1]) (some 60) (some 0) (some 0) c
    let f := fun c => File.mk .established .established .established .established true
      [⟨1, some [1], some (30*1440), some 0, some 0, some 0⟩, r 2 c]
    newChoice.expected (f (some 59)) = .established ∧
    newChoice.expected (f (some 60)) = .negated ∧
    newChoice.expected (f (some 61)) = .undetermined ∧
    newChoice.expected (f none) = .undetermined ∧
    oldExchange.expected (f (some 61)) = .negated ∧
    newChoice.expected { f (some 61) with rows :=
      (f (some 61)).rows ++ [r 3 (some 0), r 4 (some 0), r 5 (some 0)] } = .established := by decide

@[legal_auxiliary "在任意初值上把最大值的严格下界还原为某个问题的见证"]
private theorem fold_above (keys : List Nat) (val : Nat → Nat) (b n : Nat) :
    b < keys.foldl (fun m k => max m (val k)) n ↔ b < n ∨ ∃ k ∈ keys, b < val k := by
  induction keys generalizing n with
  | nil => simp
  | cons a xs ih =>
    rw [List.foldl_cons, ih, show b < max n (val a) ↔ b < n ∨ b < val a by omega]
    simp [or_assoc]

@[legal_auxiliary "非空且已核实的问题表恰按每次事件输出一组"]
private theorem groups_exact (xs : List Repair)
    (known : ∀ r ∈ xs, ∃ ids, r.issues = some ids ∧ ids ≠ []) :
    (xs.mapM fun r => r.issues.bind fun ids =>
      if ids.isEmpty then none else some ids) = some (xs.map fun r => r.issues.getD []) := by
  induction xs with
  | nil => rfl
  | cons r rs ih =>
    obtain ⟨ids, h, ne⟩ := known r (by simp)
    have rest := ih (fun q hq => known q (by simp [hq]))
    cases ids with
    | nil => contradiction
    | cons a as => simp only [List.mapM_cons, List.map_cons, h, rest]; rfl

theorem peak_iff (xs : List Repair) (b : Nat)
    (known : ∀ r ∈ xs, ∃ ids, r.issues = some ids ∧ ids ≠ []) :
    (∃ n, peak xs = some n ∧ b < n) ↔
      ∃ k, b < xs.countP (fun r => (r.issues.getD []).contains k) := by
  let gs := xs.map fun r => r.issues.getD []
  have h : peak xs = some (gs.flatten.foldl
      (fun m k => max m (gs.countP (·.contains k))) 0) := by
    unfold peak
    rw [groups_exact xs known]
    rfl
  rw [h]
  simp only [Option.some.injEq, exists_eq_left', fold_above, Nat.not_lt_zero, false_or]
  constructor
  · rintro ⟨k, _, hk⟩
    exact ⟨k, by simpa [gs, Function.comp_def] using hk⟩
  · rintro ⟨k, hk⟩
    have hc : b < gs.countP (·.contains k) := by simpa [gs, Function.comp_def] using hk
    obtain ⟨g, hg, contains⟩ := List.countP_pos_iff.mp (Nat.zero_lt_of_lt hc)
    exact ⟨k, List.mem_flatten.mpr ⟨g, hg, by simpa using contains⟩, hc⟩

@[legal_auxiliary "去重不会增加元素个数，长度相等说明编号没有重复"]
private theorem unique_length (xs : List Nat) :
    xs.eraseDups.length ≤ xs.length ∧ (xs.eraseDups.length = xs.length → xs.Nodup) := by
  cases xs with
  | nil => simp
  | cons a xs =>
    let p := fun b : Nat => !b == a
    have le := List.length_filter_le p xs
    have step := unique_length (xs.filter p)
    rw [List.eraseDups_cons, List.length_cons, List.length_cons]
    change (xs.filter p).eraseDups.length + 1 ≤ xs.length + 1 ∧
      ((xs.filter p).eraseDups.length + 1 = xs.length + 1 → (a :: xs).Nodup)
    constructor
    · exact Nat.succ_le_succ (Nat.le_trans step.1 le)
    · intro he
      have len : (xs.filter p).length = xs.length := by have := step.1; omega
      have all := List.length_filter_eq_length_iff.mp len
      have same := List.filter_eq_self.mpr all
      rw [List.nodup_cons]
      refine ⟨fun ha => ?_, ?_⟩
      · have := all a ha
        simp [p] at this
      · rw [same] at step he
        exact step.2 (Nat.succ.inj he)
termination_by xs.length
decreasing_by exact Nat.lt_succ_of_le (List.length_filter_le _ _)

theorem events_unique (f : File) (xs : List Repair) (h : f.events = some xs) :
    (xs.map Repair.id).Nodup ∧ xs = f.rows.eraseDups := by
  unfold File.events at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  split at h
  · rename_i ok
    cases h
    exact ⟨(unique_length _).2 (by simpa using ok.2), rfl⟩
  · contradiction

theorem repeated_copy (f : File) (r : Repair) (hr : r ∈ f.rows) :
    ({ f with rows := f.rows ++ [r] } : File).events = f.events := by
  simp [File.events, List.eraseDups_append, List.removeAll, hr]

@[legal_auxiliary "互异编号表中任意两笔同号记录相同"]
private theorem same_record (xs : List Repair) (x y : Repair)
    (hx : x ∈ xs) (hy : y ∈ xs) (same : x.id = y.id)
    (unique : (xs.map Repair.id).Nodup) : x = y := by
  induction xs with
  | nil => simp at hx
  | cons r rs ih =>
    rw [List.map_cons, List.nodup_cons] at unique
    rcases List.mem_cons.mp hx with rfl | hxrest <;>
      rcases List.mem_cons.mp hy with rfl | hyrest
    · rfl
    · exact False.elim (unique.1 (List.mem_map.mpr ⟨y, hyrest, same.symm⟩))
    · exact False.elim (unique.1 (List.mem_map.mpr ⟨x, hxrest, same⟩))
    · exact ih hxrest hyrest unique.2

theorem conflicting_records (f : File) (x y : Repair)
    (hx : x ∈ f.rows) (hy : y ∈ f.rows) (same : x.id = y.id)
    (conflict : x ≠ y) (ready : f.ready = .established) :
    oldExchange.expected f = .undetermined ∧ newChoice.expected f = .undetermined := by
  apply unresolved_records f ready
  cases h : f.events with
  | none => rfl
  | some xs =>
    obtain ⟨unique, rfl⟩ := events_unique f xs h
    exact False.elim (conflict (same_record _ x y (List.mem_eraseDups.mpr hx)
      (List.mem_eraseDups.mpr hy) same unique))

theorem thresholds_by_issue (f : File) (xs : List Repair) (h : f.events = some xs)
    (ready : f.ready = .established)
    (known : ∀ r ∈ xs, ∃ ids, r.issues = some ids ∧ ids ≠ []) :
    (oldExchange.expected f = .established ↔
      (∃ d, cumulative oldDays.expected xs = some d ∧ 35 < d) ∨
      ∃ k, 5 < xs.countP (fun r => (r.issues.getD []).contains k)) ∧
    (newChoice.expected f = .established ↔
      (∃ d, cumulative newDays.expected xs = some d ∧ 30 < d) ∨
      ∃ k, 4 < xs.countP (fun r => (r.issues.getD []).contains k)) := by
  simp only [oldExchange, newChoice, FactStatus.and_eq_established_iff, FactStatus.or_eq_established_iff,
    ready, true_and, above_iff, h,
    Option.bind_some, peak_iff xs _ known, iff_self, and_self]

example :
    let r := fun i k => Repair.mk i (some [k, k, 90 + i]) (some 60) (some 0) (some 0) (some 0)
    let f := File.mk .established .established .established .established true
      ((List.range 7).map fun i => r i 10)
    let g := { f with rows := (List.range 7).map fun i => r i i }
    let conflict := { f with rows := r 0 11 :: f.rows }
    f.events.bind peak = some 7 ∧ g.events.bind peak = some 1 ∧
    oldExchange.expected f = .established ∧ newChoice.expected f = .established ∧
    oldExchange.expected g = .negated ∧ newChoice.expected g = .negated ∧
    oldExchange.expected conflict = .undetermined ∧
    newChoice.expected conflict = .undetermined := by decide

end CnLaw.Semantics.CarWarranty
