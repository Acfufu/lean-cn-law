import CnLaw.Kernel.Organization
import CnLaw.Semantics.Social.LaborContract.Editions

/-!
# 《中华人民共和国劳动合同法》自设派遣与非全日制用工
2012 年修正本，2013-07-01 起施行。第 67 条查设立与派遣方向，第 68 条只查
通常标准。第 69 至 72 条的适用身份须独立核定，不从工时筛查直接推定。
各项事实均针对同一待查关系。矛盾证据按未核定处理。
-/

namespace CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime
open CnLaw CnLaw.Organization
open CnLaw.Semantics.Social.LaborContract.Editions

/-- 自设派遣的两个去向，均相对于所查用人单位。 -/
@[legal_model, legal_non_action] inductive Destination where
  | employer | subordinate
  deriving DecidableEq, Repr

@[legal_model] def destinations : LegalModel (List Destination) :=
  ⟨{ source := laborContractFamily.source .amended2012 67 "1" "本单位或者所属单位"
     methods := [.literal]
     conclusion := "本单位和所属单位任一方向即可满足去向要件。"
     scopeNote := "所属关系另核，不按名称相似推断。" },
   [.employer, .subordinate]⟩

@[legal_model] def destinationWords : LegalModel.EnumerationMapping destinations :=
  { entries := [("本单位", [.employer]), ("所属单位", [.subordinate])] }

@[legal_model] def selfDispatch :
    LegalModel (FactStatus → FactStatus → (Destination → FactStatus) → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 67 "1"
       "用人单位不得设立劳务派遣单位向本单位或者所属单位派遣劳动者。"
     methods := [.literal]
     conclusion := "对用人单位查设立和派遣劳动者的方向。两个方向可以并存。"
     scopeNote := "只核本条禁止组合，不推断其他派遣合法或须处罚。"
     externalFacts := ["用人单位身份、设立关系、所查派遣单位向各对象派遣劳动者的事实。"] },
   fun actor founded sends =>
     if actor = .established then
       founded.and (destinations.expected.foldl (fun acc d => acc.or (sends d)) .negated)
     else .undetermined⟩

theorem self_dispatch_conditions (a f : FactStatus) (s : Destination → FactStatus) :
    (selfDispatch.expected a f s = .established ↔ a = .established ∧ f = .established ∧
      (s .employer = .established ∨ s .subordinate = .established)) ∧
    (selfDispatch.expected a f s = .negated ↔ a = .established ∧ (f = .negated ∨
      (s .employer = .negated ∧ s .subordinate = .negated))) := by
  simp only [selfDispatch, destinations, List.foldl]
  cases a <;> cases f <;> cases s .employer <;> cases s .subordinate <;> decide

/-- 数值缺证时不作肯否判断。 -/
@[legal_auxiliary "通用可选自然数比较"]
private def compareKnown (x : Option Nat) (test : Nat → Bool) : FactStatus :=
  match x with
  | none => .undetermined
  | some n => .ofBool (test n)

/-- 日均用同一单位核定期间的总分钟数和日数表达，周累计单独按周取证。 -/
@[legal_model] def ordinaryPattern :
    LegalModel (FactStatus → Option (Nat × Nat) → Option Nat → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 68 "1"
       "非全日制用工，是指以小时计酬为主，劳动者在同一用人单位一般平均每日工作时间不超过四小时，每周工作时间累计不超过二十四小时的用工形式。"
     methods := [.literal]
     conclusion := "小时计酬为主、一般日均和周累计共同检验。两处不超过均含本数。"
     scopeNote := "只判通常标准，不把一般改为逐日刚性上限，亦不据此裁定个案身份。"
     assumptions := ["以分钟计，不截断日均。分母为零视为日均缺证。"]
     externalFacts := ["计酬主次、平均期间及计入日数、同单位该期间及所查周的工时。"] },
   fun hourly average week =>
     let daily := match average with
       | some (minutes, days + 1) => FactStatus.ofBool (minutes ≤ 240 * (days + 1))
       | _ => .undetermined
     hourly.and (daily.and (compareKnown week (· ≤ 1440)))⟩

theorem part_time_pattern_exact (h : FactStatus) (m d w : Nat) :
    (ordinaryPattern.expected h (some (m,d+1)) (some w) = .established ↔
      h = .established ∧ m ≤ 240 * (d+1) ∧ w ≤ 1440) ∧
    (ordinaryPattern.expected h (some (m,d+1)) (some w) = .negated ↔
      h = .negated ∨ 240 * (d+1) < m ∨ 1440 < w) := by
  by_cases hd : m ≤ 240 * (d+1) <;> by_cases hw : w ≤ 1440 <;> cases h <;>
    simp [ordinaryPattern, compareKnown, hd, hw, ← Nat.not_le] <;> decide

theorem part_time_missing_hours (h : FactStatus) (m : Nat) (w : Option Nat) :
    ordinaryPattern.expected h none w = ordinaryPattern.expected h (some (m,0)) w ∧
    ordinaryPattern.expected h none w =
      (if h = .negated ∨ w.getD 0 > 1440 then .negated else .undetermined) := by
  refine ⟨rfl, ?_⟩
  cases w with
  | none => cases h <;> simp [ordinaryPattern, compareKnown] <;> decide
  | some n =>
    by_cases hw : n ≤ 1440 <;> cases h <;>
      simp [ordinaryPattern, compareKnown, hw, ← Nat.not_le] <;> decide

theorem part_time_unknown_week (h : FactStatus) (m d : Nat) :
    ordinaryPattern.expected h (some (m,d+1)) none =
      (if h = .negated ∨ m > 240 * (d+1) then .negated else .undetermined) := by
  by_cases hd : m ≤ 240 * (d+1) <;> cases h <;>
    simp [ordinaryPattern, compareKnown, hd, ← Nat.not_le] <;> decide

/-- 不足一分钟的日均超额也不能向下取整。 -/
theorem part_time_hour_edges (d : Nat) :
    let check := fun m w => ordinaryPattern.expected .established (some (m,d+1)) (some w)
    check (240*(d+1)-1) 1439 = .established ∧
    check (240*(d+1)) 1440 = .established ∧
    check (240*(d+1)+1) 1440 = .negated ∧
    check (240*(d+1)) 1441 = .negated := by
  simp only [(part_time_pattern_exact _ _ _ _).1, (part_time_pattern_exact _ _ _ _).2, true_and]
  omega

/-- 适用身份不明或不符时，不能给出本节下的个案结论。 -/
@[legal_auxiliary "通用三值判断的适用域保护，保留未决状态"]
private def withinScope (scope result : FactStatus) : FactStatus :=
  if scope = .established then result else .undetermined

@[legal_model] def oralForm : LegalModel (FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 69 "1"
       "非全日制用工双方当事人可以订立口头协议。"
     methods := [.literal]
     conclusion := "双方可选择口头形式，无须证明已经口头订约。"
     scopeNote := "不据形式推定协议成立。"
     externalFacts := ["是否为所查非全日制用工双方。"] },
   fun scope => withinScope scope .established⟩

/-- 对非全日制劳动者分查单位数量是否在许可范围、是否出现后约影响先约履行。 -/
@[legal_model] def concurrentContracts :
    LegalModel (FactStatus → Option Nat → FactStatus → FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 69 "2"
       "从事非全日制用工的劳动者可以与一个或者一个以上用人单位订立劳动合同；但是，后订立的劳动合同不得影响先订立的劳动合同的履行。"
     methods := [.literal]
     conclusion := "单位数从一开始，无明示上限。后约妨碍先约履行另查，数量许可不消除禁令。"
     scopeNote := "针对已有合同的劳动者，零单位与场景矛盾。单位数不等于合同数。"
     externalFacts := ["劳动者身份、用人单位数、有无按订立先后核实的后约影响先约履行事实。"] },
   fun worker count interference =>
     if count = some 0 then (.undetermined, .undetermined)
     else (withinScope worker (compareKnown count (· ≥ 1)), withinScope worker interference)⟩

theorem part_time_concurrent_rights (n : Nat) (i : FactStatus) :
    concurrentContracts.expected .established (some (n+1)) i = (.established, i) ∧
    concurrentContracts.expected .established none i = (.undetermined, i) := by
  simp [concurrentContracts, compareKnown, withinScope]
  rfl

theorem part_time_contract_scope (s i : FactStatus) (n : Option Nat)
    (bad : s ≠ .established ∨ n = some 0) :
    concurrentContracts.expected s n i = (.undetermined, .undetermined) := by
  rcases bad with h | rfl
  · simp [concurrentContracts, withinScope, h]
  · rfl

@[legal_model] def trialClause : LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 70 "1"
       "非全日制用工双方当事人不得约定试用期。"
     methods := [.literal]
     conclusion := "约定即触及禁令，无须等到实际履行。"
     scopeNote := "仅核约定，不计算赔偿。"
     externalFacts := ["双方身份、是否约定试用期。"] },
   fun scope agreed => withinScope scope agreed⟩

/-- 同一对当事人可以口头订约，仍须遵守试用期禁令。 -/
theorem part_time_oral_and_trial (s agreed : FactStatus) :
    (oralForm.expected s, trialClause.expected s agreed) =
      if s = .established then (.established, agreed) else (.undetermined, .undetermined) := by
  cases s <;> rfl

/-- 依次返回通知终止的权限、通知行为是否完成、终止时不付经济补偿规则是否触发。 -/
@[legal_model] def termination :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus × FactStatus × FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 71 "1"
       "非全日制用工双方当事人任何一方都可以随时通知对方终止用工。终止用工，用人单位不向劳动者支付经济补偿。"
     methods := [.literal]
     conclusion := "任一方均可随时通知，不设提前天数。是否已通知与是否已终止分别取证。"
     scopeNote := "不从通知推定终止，也不从终止推定已通知。不判断其他赔偿责任。"
     externalFacts := ["是否为该非全日制关系任一方、是否通知对方终止、用工是否已终止。"] },
   fun party notified ended =>
     (withinScope party .established, withinScope party notified, withinScope party ended)⟩

theorem part_time_notice_effects (p n e : FactStatus) :
    termination.expected p n e =
      if p = .established then (.established, n, e)
      else (.undetermined, .undetermined, .undetermined) := by
  cases p <;> rfl

example : termination.expected .established .established .undetermined =
    (.established, .established, .undetermined) := rfl

/-- 已核定的小时计酬标准及用人单位所在地政府规定的最低小时工资，均为分。 -/
@[legal_model] def hourlyFloor :
    LegalModel (FactStatus → Option Nat → Option Nat → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 72 "1"
       "非全日制用工小时计酬标准不得低于用人单位所在地人民政府规定的最低小时工资标准。"
     methods := [.literal]
     conclusion := "等于最低小时工资即满足下限。"
     scopeNote := "只比小时标准，不折算月工资，也不认定已足额支付。"
     externalFacts := ["非全日制身份、小时标准及相应地点和时间适用的最低标准。"] },
   fun scope rate floor =>
     withinScope scope (match floor with
       | none => .undetermined
       | some minimum => compareKnown rate (· ≥ minimum))⟩

@[legal_model] def paymentCycle : LegalModel (FactStatus → Option Nat → FactStatus) :=
  ⟨{ source := laborContractFamily.source .amended2012 72 "2"
       "非全日制用工劳动报酬结算支付周期最长不得超过十五日。"
     methods := [.literal]
     conclusion := "最长十五日包含十五日。"
     scopeNote := "仅核周期上限，不从结算日推定支付日。"
     externalFacts := ["非全日制身份、核定的结算支付周期日数，零表示当日结清。"] },
   fun scope days => withinScope scope (compareKnown days (· ≤ 15))⟩

theorem part_time_rate_exact (s : FactStatus) (r f : Nat) :
    (hourlyFloor.expected s (some r) (some f) = .negated ↔ s = .established ∧ r < f) ∧
    (hourlyFloor.expected s (some r) (some f) = .established ↔ s = .established ∧ f ≤ r) := by
  cases s <;> by_cases h : f ≤ r <;>
    simp [hourlyFloor, withinScope, compareKnown, ge_iff_le, h, ← Nat.not_le] <;> decide

theorem part_time_rate_missing (s : FactStatus) (r f : Option Nat) :
    hourlyFloor.expected s none f = .undetermined ∧
    hourlyFloor.expected s r none = .undetermined := by
  cases s <;> cases f <;> exact ⟨rfl,rfl⟩

theorem part_time_cycle_exact (s : FactStatus) (d : Nat) :
    paymentCycle.expected s none = .undetermined ∧
    (paymentCycle.expected s (some d) = .established ↔ s = .established ∧ d ≤ 15) ∧
    (paymentCycle.expected s (some d) = .negated ↔ s = .established ∧ 15 < d) := by
  cases s <;> by_cases h : d ≤ 15 <;>
    simp [paymentCycle, withinScope, compareKnown, h, ← Nat.not_le] <;> decide

/-- 正下限少一分即低于标准。达到标准不能抵消结算支付超期。 -/
theorem part_time_pay_edges (f : Nat) :
    let rate := fun r => hourlyFloor.expected .established (some r) (some (f+1))
    let cycle := fun d => paymentCycle.expected .established (some d)
    rate f = .negated ∧ rate (f+1) = .established ∧ rate (f+2) = .established ∧
    cycle 14 = .established ∧ cycle 15 = .established ∧ cycle 16 = .negated := by
  dsimp only
  exact ⟨(part_time_rate_exact _ _ _).1.mpr ⟨rfl, by omega⟩,
    (part_time_rate_exact _ _ _).2.mpr ⟨rfl, by omega⟩,
    (part_time_rate_exact _ _ _).2.mpr ⟨rfl, by omega⟩, rfl, rfl, rfl⟩

-- 主引与辅引逐款锁定，词项映射随其明列模型定位。
example :
    let pos := fun (s : LawSource.SourceText) => (s.provision.article, s.provision.paragraph)
    [destinations.reading, selfDispatch.reading, ordinaryPattern.reading, oralForm.reading,
      concurrentContracts.reading, trialClause.reading, termination.reading, hourlyFloor.reading,
      paymentCycle.reading].map (fun r => (pos r.source, r.supporting.map (fun e => pos e.source))) =
      [((67,"1"),[]), ((67,"1"),[]), ((68,"1"),[]), ((69,"1"),[]), ((69,"2"),[]),
       ((70,"1"),[]), ((71,"1"),[]), ((72,"1"),[]), ((72,"2"),[])] := rfl

end CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime
