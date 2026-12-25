import CnLaw.Kernel.LegalModel.Attributes

/-!
# CnLaw.Semantics.DoubledEnforcementInterest — 加倍部分债务利息的精确计算与边界核验

本模块对强制执行中「加倍支付迟延履行期间的债务利息」作**现行规则正面核验**，不主张立法瑕疵，不新增缺陷条目。

## 法源（逐字引文可回溯）

1. 《中华人民共和国民事诉讼法》（2023 年修正，2024-01-01 施行）**第 264 条**：
   「被执行人未按判决、裁定和其他法律文书指定的期间履行给付金钱义务的，应当加倍支付迟延履行期间的债务利息。被执行人未按判决、裁定和其他法律文书指定的期间履行其他义务的，应当支付迟延履行金。」
   仓库固定镜像的骨架把该义务登记为 `cn_09_003#art264`；法释〔2014〕8 号发布时的对应条号为第 253 条（2012 年修正文本），本模块不混用两个条号，仅核验义务内容。

2. 《最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释》（法释〔2014〕8 号，2014-08-01 施行，
   https://www.court.gov.cn/zixun/xiangqing/6628.html ）：

   - 第 1 条（第一款至第三款）：「根据民事诉讼法第二百五十三条规定加倍计算之后的迟延履行期间的债务利息，包括迟延履行期间的一般债务利息和加倍部分债务利息。迟延履行期间的一般债务利息，根据生效法律文书确定的方法计算；生效法律文书未确定给付该利息的，不予计算。加倍部分债务利息的计算方法为：加倍部分债务利息=债务人尚未清偿的生效法律文书确定的除一般债务利息之外的金钱债务×日万分之一点七五×迟延履行期间。」
   - 第 2 条：「加倍部分债务利息自生效法律文书确定的履行期间届满之日起计算；生效法律文书确定分期履行的，自每次履行期间届满之日起计算；生效法律文书未确定履行期间的，自法律文书生效之日起计算。」
   - 第 3 条（第一款至第三款）：「加倍部分债务利息计算至被执行人履行完毕之日；被执行人分次履行的，相应部分的加倍部分债务利息计算至每次履行完毕之日。人民法院划拨、提取被执行人的存款、收入、股息、红利等财产的，相应部分的加倍部分债务利息计算至划拨、提取之日；人民法院对被执行人财产拍卖、变卖或者以物抵债的，计算至成交裁定或者抵债裁定生效之日；人民法院对被执行人财产通过其他方式变价的，计算至财产变价完成之日。非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间，不计算加倍部分债务利息。」
   - 第 4 条：「被执行人的财产不足以清偿全部债务的，应当先清偿生效法律文书确定的金钱债务，再清偿加倍部分债务利息，但当事人对清偿顺序另有约定的除外。」
   - 第 7 条（第一款与第二款）：「本解释施行时尚未执行完毕部分的金钱债务，本解释施行前的迟延履行期间债务利息按照之前的规定计算；施行后的迟延履行期间债务利息按照本解释计算。本解释施行前本院发布的司法解释与本解释不一致的，以本解释为准。」

## 计量口径（不引入任何未见于条文的舍入规则）

- 金额以**整分**（fen）输入。日万分之一点七五 = 1.75/10000 = **7/40000**。
- 加倍部分以**放大 40000 倍**的整分表示 `doubledScaled = 7 * baseFen * days`；实际分值为 `doubledScaled / 40000`，整除条件作为定理给出，不擅自进位或舍去。
- 一般债务利息按生效文书确定的方法，由外部提供「每百万分率」与文书核定的一般计息天数 `generalDays : Option Nat`；文书未确定给付的，按第 1 条记为零且不要求 `generalDays`；按文书方法计算但未核定一般计息天数或方法待核的记为 `none`，不静默归零，也不擅自套用第 3 条第 3 款扣除后的加倍部分天数。
- 总额 `totalScaled` 统一到**放大 1000000 倍**的整分：一般利息本就放大 1000000 倍，加倍部分放大 40000 倍，故合计时须乘换算因子 25（= 1000000 / 40000）。**单位不得直接相加**。
- 基数严格按第 1 条为「除一般债务利息之外的金钱债务」；把一般债务利息计入基数的做法以独立的偏差定理显示其差额，不把它当作正确实现。一般利息计息基数（通常仅本金）、计息期间与加倍部分基数、扣除后计息区间分别输入，不混同。
- 起算日、截止日（含履行完毕、划拨提取、拍卖/变卖/以物抵债的成交裁定或抵债裁定生效、其他方式变价完成之日）、法定扣除期间（仅限非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间）、旧规时点均由外部核定后输入；本模块不计算日历日期。名义期间取 `endDay - startDay`，即**半开区间** `[startDay, endDay)`：起止同日记 0 日，当日是否计入由外部按核定口径折算后输入，本模块不臆造惯例。
- 与 `CnLaw/Semantics/CivilCommercial/Contracts/Payment.lean` 互补：后者明确「不包括强制执行中的加倍迟延履行利息」，本模块只处理该执行场景，不修改普通给付抵充。

## 编号核验列表

1. 第 1 条公式：`doubledScaled`，零基数/零期间归零、对基数与日数单调、按基数或期间拆分可加。
2. 第 1 条「基数不含一般债务利息」：`wrong_base_inflates` 给出把一般债务利息计入基数的精确差额。
3. 第 1 条两部分结构：`GeneralMethod`、`totalScaled`，未确定给付一般利息时为零（不要求 `generalDays`），一般计息天数或方法待核时返回 `none`；文书一般计息天数与第 3 条第 3 款加倍扣除区间分离输入，合计统一量纲并给出非零一般利息与期间分离算例。
4. 第 2 条三种起算口径：`StartRule` 的三种锚点，`startAnchor` 对待核返回 `none`。
5. 第 3 条截止与扣除期间：`counted`、`countedDays`、`interestScaled`，仅扣除「非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间」，起止有序且扣除不超限时全称保证返回对应差值，扣除越多计息日不增，证据缺失时 `none`。
6. 第 3 条分次履行：`segmentsScaled` 按每次履行分段求和，分段与合并的一致性定理。
7. 第 4 条清偿顺序：`statutoryAllocate`，法定顺序下加倍部分获得清偿以金钱债务先获全额清偿为前提；另有约定由外部处理。
8. 第 7 条时际：`regimeAt` 以外部核定的施行日为界选择旧规/本解释。
9. 反空洞锚定理与算例：公开算例「本金 10 万元、迟延 200 日」核对加倍部分 3500 元、一般利息按日万分之三为 6000 元、合计 9500 元。

## 建模边界

- 外币折算（第 5 条）、执行回转（第 6 条）、旧规的具体算法均需外部事实，本模块不建模其数值。
- 起算日/截止日的具体日历、节假日顺延、当日计数惯例均属外部核定。
- 本模块不就个案是否构成「非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间」、成交裁定或抵债裁定生效日、生效文书确定的一般利息计息期间、是否存在有效清偿顺序约定作认定。
- 所有公开引文均为公有领域官方规范文本，未引用任何商业专著或数据库片段。
-/

namespace CnLaw.Semantics.DoubledEnforcementInterest
open CnLaw

/-! ### 法源绑定 -/

@[legal_source] def cplArt264 : LawSource.SourceText where
  provision := ⟨.registered "cn_09_003", "2024-01-01", ArticleId.ordinary 264, "1"⟩
  quotation := "被执行人未按判决、裁定和其他法律文书指定的期间履行给付金钱义务的，应当加倍支付迟延履行期间的债务利息。被执行人未按判决、裁定和其他法律文书指定的期间履行其他义务的，应当支付迟延履行金。"

@[legal_source] def interpArt1 : LawSource.SourceText where
  provision := ⟨.pending "spc-2014-8" "最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释", "2014-08-01", 1, "1"⟩
  quotation := "根据民事诉讼法第二百五十三条规定加倍计算之后的迟延履行期间的债务利息，包括迟延履行期间的一般债务利息和加倍部分债务利息。迟延履行期间的一般债务利息，根据生效法律文书确定的方法计算；生效法律文书未确定给付该利息的，不予计算。加倍部分债务利息的计算方法为：加倍部分债务利息=债务人尚未清偿的生效法律文书确定的除一般债务利息之外的金钱债务×日万分之一点七五×迟延履行期间。"

@[legal_source] def interpArt2 : LawSource.SourceText where
  provision := ⟨.pending "spc-2014-8" "最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释", "2014-08-01", 2, "1"⟩
  quotation := "加倍部分债务利息自生效法律文书确定的履行期间届满之日起计算；生效法律文书确定分期履行的，自每次履行期间届满之日起计算；生效法律文书未确定履行期间的，自法律文书生效之日起计算。"

@[legal_source] def interpArt3 : LawSource.SourceText where
  provision := ⟨.pending "spc-2014-8" "最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释", "2014-08-01", 3, "1"⟩
  quotation := "加倍部分债务利息计算至被执行人履行完毕之日；被执行人分次履行的，相应部分的加倍部分债务利息计算至每次履行完毕之日。人民法院划拨、提取被执行人的存款、收入、股息、红利等财产的，相应部分的加倍部分债务利息计算至划拨、提取之日；人民法院对被执行人财产拍卖、变卖或者以物抵债的，计算至成交裁定或者抵债裁定生效之日；人民法院对被执行人财产通过其他方式变价的，计算至财产变价完成之日。非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间，不计算加倍部分债务利息。"

@[legal_source] def interpArt4 : LawSource.SourceText where
  provision := ⟨.pending "spc-2014-8" "最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释", "2014-08-01", 4, "1"⟩
  quotation := "被执行人的财产不足以清偿全部债务的，应当先清偿生效法律文书确定的金钱债务，再清偿加倍部分债务利息，但当事人对清偿顺序另有约定的除外。"

@[legal_source] def interpArt7 : LawSource.SourceText where
  provision := ⟨.pending "spc-2014-8" "最高人民法院关于执行程序中计算迟延履行期间的债务利息适用法律若干问题的解释", "2014-08-01", 7, "1"⟩
  quotation := "本解释施行时尚未执行完毕部分的金钱债务，本解释施行前的迟延履行期间债务利息按照之前的规定计算；施行后的迟延履行期间债务利息按照本解释计算。本解释施行前本院发布的司法解释与本解释不一致的，以本解释为准。"

/-! ### 第 1 条：加倍部分债务利息的精确计算 -/

/-- 放大 40000 倍的加倍部分债务利息（单位：整分 × 40000）。
    日万分之一点七五 = 7/40000，故 `doubledScaled / 40000` 为应付分值。 -/
@[legal_model] def doubledScaled (baseFen : Nat) (days : Nat) : Nat :=
  7 * baseFen * days

@[legal_model] def doubledBinding : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := interpArt1
     methods := [.literal, .systematic]
     conclusion := "加倍部分债务利息 = 除一般债务利息外的金钱债务 × 日万分之一点七五 × 迟延期间；以整分 × 40000 精确表示。"
     scopeNote := "仅核验加倍部分的计算；一般债务利息按其自身方法另算，合计时统一到整分 × 1000000。"
     assumptions := ["金额以整分输入，日万分之一点七五按分数 7/40000 精确计算，不引入舍入。"]
     externalFacts := ["未清偿且除一般债务利息外的金钱债务额、迟延履行期间天数。"] },
   doubledScaled⟩

theorem doubledScaled_zero_base (days : Nat) : doubledScaled 0 days = 0 := by
  simp [doubledScaled]

theorem doubledScaled_zero_days (baseFen : Nat) : doubledScaled baseFen 0 = 0 := by
  simp [doubledScaled]

theorem doubledScaled_mono_base {base base' days : Nat} (h : base ≤ base') :
    doubledScaled base days ≤ doubledScaled base' days := by
  exact Nat.mul_le_mul_right days (Nat.mul_le_mul_left 7 h)

theorem doubledScaled_mono_days {base days days' : Nat} (h : days ≤ days') :
    doubledScaled base days ≤ doubledScaled base days' := by
  exact Nat.mul_le_mul_left (7 * base) h

/-- 把迟延期间拆成两段，按同一基数分别计算后相加，与整段计算一致。 -/
theorem doubledScaled_add_days (base d₁ d₂ : Nat) :
    doubledScaled base (d₁ + d₂) = doubledScaled base d₁ + doubledScaled base d₂ := by
  simp [doubledScaled, Nat.mul_add]

/-- 分次履行后基数变化：两段不同基数的利息之和等于逐段定义之和。 -/
theorem doubledScaled_add_base (b₁ b₂ days : Nat) :
    doubledScaled (b₁ + b₂) days = doubledScaled b₁ days + doubledScaled b₂ days := by
  simp [doubledScaled, Nat.mul_add, Nat.add_mul]

/-- 第 1 条：基数须为「除一般债务利息之外的金钱债务」。若把一般债务利息 g 计入基数，
    放大值恰好多出 `doubledScaled g days`；当 g>0 且 days>0 时结果被严格抬高。 -/
theorem wrong_base_inflates (base general days : Nat) :
    doubledScaled (base + general) days = doubledScaled base days + doubledScaled general days := by
  exact doubledScaled_add_base base general days

theorem wrong_base_inflates_strict (base general days : Nat) (hg : 0 < general) (hd : 0 < days) :
    doubledScaled base days < doubledScaled (base + general) days := by
  rw [wrong_base_inflates]
  have hpos : 0 < doubledScaled general days := by
    unfold doubledScaled
    exact Nat.mul_pos (Nat.mul_pos (by omega) hg) hd
  omega

/-! ### 第 1 条：一般债务利息与总额 -/

/-- 一般债务利息的计算方法由生效文书确定（`ratePerMillion` 为每百万分率）。
    `notOrdered` 表示文书未确定给付该利息，按第 1 条记零；`pending` 表示证据待核。 -/
@[legal_auxiliary "外部输入编码：一般债务利息的计算方法，不承载独立法律判断"] inductive GeneralMethod where
  | notOrdered
  | ratePerMillion (rate : Nat)
  | pending
  deriving Repr, DecidableEq



/-- 放大 1000000 倍的一般债务利息（单位：整分 × 1000000）。 -/
@[legal_model] def generalScaled (method : GeneralMethod) (principalFen days : Nat) : Option Nat :=
  match method with
  | .notOrdered => some 0
  | .ratePerMillion rate => some (rate * principalFen * days)
  | .pending => none

@[legal_model] def generalBinding : LegalModel (GeneralMethod → Nat → Nat → Option Nat) :=
  ⟨{ source := interpArt1
     methods := [.literal, .systematic]
     conclusion := "一般债务利息按生效文书方法计算；未确定给付记零，待核返回 none。"
     scopeNote := "以整分 × 1000000 精确表示，避免浮点；具体方法由外部输入。"
     assumptions := ["一般利息计息基数通常为本金，与加倍部分的基数分别输入，不混同。"] },
   generalScaled⟩

theorem general_not_ordered_is_zero (principalFen days : Nat) :
    generalScaled .notOrdered principalFen days = some 0 := rfl

theorem general_pending_none (principalFen days : Nat) :
    generalScaled .pending principalFen days = none := rfl

/-! ### 第 1 条基数：须核定为「除一般债务利息之外」 -/

@[legal_auxiliary "外部输入编码：加倍部分基数是否已核定，不承载独立法律判断"] inductive Base where
  | certified (moneyDebtExcludingGeneralFen : Nat)
  | pending
  deriving Repr, DecidableEq



@[legal_auxiliary "基数已核定值的读取，不承载独立法律判断"] def baseFen : Base → Option Nat
  | .certified n => some n
  | .pending => none

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem base_pending_none : baseFen .pending = none := rfl

/-! ### 第 2 条：起算日 -/

/-- 第 2 条三种起算口径，日期由外部核定后填入；`pending` 表示证据待核。 -/
@[legal_auxiliary "外部输入编码：第 2 条三种起算口径，不承载独立法律判断"] inductive StartRule where
  | periodExpiry (day : Nat)
  | installmentExpiry (day : Nat)
  | documentEffective (day : Nat)
  | pending
  deriving Repr, DecidableEq



@[legal_auxiliary "起算锚点日期的读取，不承载独立法律判断"] def startAnchor : StartRule → Option Nat
  | .periodExpiry day => some day
  | .installmentExpiry day => some day
  | .documentEffective day => some day
  | .pending => none

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem start_period (day : Nat) : startAnchor (.periodExpiry day) = some day := rfl
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem start_installment (day : Nat) : startAnchor (.installmentExpiry day) = some day := rfl
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem start_effective (day : Nat) : startAnchor (.documentEffective day) = some day := rfl
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem start_pending_none : startAnchor .pending = none := rfl

/-! ### 第 3 条：截止日与不计算的期间 -/

@[legal_model] structure Interval where
  startDay : Nat
  endDay : Nat
  excludedDays : Nat
  deriving Repr, DecidableEq

/-- 名义期间（含被扣除期间），以整日计，取半开区间 [startDay, endDay)。
    `endDay < startDay` 时按饱和减法记零，并由 `counted` 返回 `none` 交由外部复核，不静默纠正。 -/
@[legal_auxiliary "半开区间名义日数的纯算术，具体口径由外部核定"] def grossDays (interval : Interval) : Nat :=
  interval.endDay - interval.startDay

/-- 第 3 条第 3 款：仅非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间，
    不计算加倍部分债务利息（不能仅凭非本人申请即一律扣除）。扣除数超过名义期间时不作认定。 -/
@[legal_auxiliary "扣除期间后的计息日数计算，判断由 intervalBinding 承载"] def counted (gross excluded : Nat) : Option Nat :=
  if excluded ≤ gross then some (gross - excluded) else none

@[legal_model] def countedDays (interval : Interval) : Option Nat :=
  if interval.startDay ≤ interval.endDay then
    counted (grossDays interval) interval.excludedDays
  else none

@[legal_model] def intervalBinding : LegalModel (Interval → Option Nat) :=
  ⟨{ source := interpArt3
     methods := [.literal, .systematic]
     conclusion := "加倍部分债务利息计至履行完毕（或划拨提取、拍卖/变卖/以物抵债的成交裁定或者抵债裁定生效、其他方式变价完成）之日；仅非因被执行人的申请、对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间不计算加倍部分债务利息。"
     scopeNote := "名义期间按半开区间计，当日是否计入与裁定生效日由外部折算后输入；本扣除仅作用于加倍部分债务利息，证据不备返回 none。"
     assumptions := ["起止日、法定扣除日数由外部核定为整日数。"] },
   countedDays⟩

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem counted_eq_some {gross excluded : Nat} (h : excluded ≤ gross) :
    counted gross excluded = some (gross - excluded) := by
  simp [counted, h]

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem counted_eq_none {gross excluded : Nat} (h : ¬ excluded ≤ gross) :
    counted gross excluded = none := by
  simp [counted, h]

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem counted_le_gross {gross excluded c : Nat} (h : counted gross excluded = some c) :
    c ≤ gross := by
  by_cases he : excluded ≤ gross
  · simp [counted, he] at h
    subst c
    omega
  · simp [counted, he] at h

/-- 扣除期间越多，计入的计息日不增（两方均为已核定的有效输入）。 -/
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem counted_antitone {gross d₁ d₂ c₁ c₂ : Nat} (hd : d₂ ≤ d₁)
    (h₁ : counted gross d₁ = some c₁) (h₂ : counted gross d₂ = some c₂) :
    c₁ ≤ c₂ := by
  by_cases e₁ : d₁ ≤ gross
  · have e₂ : d₂ ≤ gross := Nat.le_trans hd e₁
    simp [counted, e₁] at h₁
    simp [counted, e₂] at h₂
    subst c₁
    subst c₂
    omega
  · simp [counted, e₁] at h₁

/-- 证据缺失（起算在截止之后，或扣除超过名义期间）时返回 `none`，不静默归零。 -/
theorem counted_days_none_of_start_after_end {interval : Interval} (h : interval.endDay < interval.startDay) :
    countedDays interval = none := by
  have hn : ¬ interval.startDay ≤ interval.endDay := by omega
  simp [countedDays, hn]

/-- 扣除超过名义期间时入口同样返回 `none`，不静默归零。 -/
theorem counted_days_none_of_over_excluded {interval : Interval}
    (h : interval.endDay - interval.startDay < interval.excludedDays) :
    countedDays interval = none := by
  by_cases hord : interval.startDay ≤ interval.endDay
  · have hn : ¬ interval.excludedDays ≤ interval.endDay - interval.startDay := by omega
    simp [countedDays, counted, grossDays, hord, hn]
  · simp [countedDays, hord]

/-- 第 3 条入口非空全称定理：起止有序且法定扣除不超过名义期间时，`countedDays` 必返回对应差值，
    排除正扣除时入口退化返回 `none` 的实现。 -/
theorem countedDays_eq_some (interval : Interval)
    (hord : interval.startDay ≤ interval.endDay)
    (hexc : interval.excludedDays ≤ interval.endDay - interval.startDay) :
    countedDays interval = some (interval.endDay - interval.startDay - interval.excludedDays) := by
  simp [countedDays, counted, grossDays, hord, hexc]

/-- 第 1 条与第 3 条合成：给定已核定的基数与计息日，得到加倍部分放大值。 -/
@[legal_auxiliary "基数与计息日的组合计算，判断由 doubledBinding 承载"] def interestScaled (base : Base) (interval : Interval) : Option Nat := do
  let b ← baseFen base
  let d ← countedDays interval
  return doubledScaled b d

@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem interest_pending_none (interval : Interval) : interestScaled .pending interval = none := by
  simp [interestScaled, baseFen]

theorem interest_eq_some (base days : Nat) {interval : Interval}
    (_hb : baseFen (.certified base) = some base) (hd : countedDays interval = some days) :
    interestScaled (.certified base) interval = some (doubledScaled base days) := by
  simp [interestScaled, baseFen, hd]

/-- 第 1、3 条合成入口非空全称定理：已核定基数配任意合法区间，必返回对应的加倍部分放大值。 -/
theorem interest_eq_some_of_valid (base : Nat) (interval : Interval)
    (hord : interval.startDay ≤ interval.endDay)
    (hexc : interval.excludedDays ≤ interval.endDay - interval.startDay) :
    interestScaled (.certified base) interval =
      some (doubledScaled base (interval.endDay - interval.startDay - interval.excludedDays)) := by
  simp [interestScaled, baseFen, countedDays_eq_some interval hord hexc]

/-! ### 第 3 条：分次履行 -/

/-- 每次履行对应一段基数与计息日，逐段求和。 -/
@[legal_auxiliary "分次履行的纯算术求和，判断由 doubledBinding 承载"] def segmentsScaled : List (Nat × Nat) → Nat
  | [] => 0
  | (b, d) :: xs => doubledScaled b d + segmentsScaled xs

theorem segmentsScaled_cons (b d : Nat) (xs : List (Nat × Nat)) :
    segmentsScaled ((b, d) :: xs) = doubledScaled b d + segmentsScaled xs := rfl

@[legal_auxiliary "纯算术：分段求和的拼接可加性"]
theorem segmentsScaled_append (xs ys : List (Nat × Nat)) :
    segmentsScaled (xs ++ ys) = segmentsScaled xs + segmentsScaled ys := by
  induction xs with
  | nil => simp [segmentsScaled]
  | cons pair rest ih =>
      rcases pair with ⟨b, d⟩
      simp [segmentsScaled, ih, Nat.add_assoc]

/-- 同一基数把期间拆成两段，分次计算之和等于整段计算。 -/
theorem segmentsScaled_split (b d₁ d₂ : Nat) :
    segmentsScaled [(b, d₁), (b, d₂)] = doubledScaled b (d₁ + d₂) := by
  simp [segmentsScaled, doubledScaled, Nat.mul_add]

/-! ### 第 1 条：总额（一般债务利息 + 加倍部分债务利息）

统一量纲：结果为「整分 × 1000000」。`generalScaled` 本为该量纲；
`doubledScaled` 为「整分 × 40000」，故须乘以换算因子 25 后方能相加。 -/

/-- 量纲换算因子：1000000 / 40000 = 25。 -/
@[legal_auxiliary "纯算术：两种放大倍数的换算因子"]
def scaleFactor : Nat := 25

/-- 总额计算（单位：整分 × 1000000）：
    一般债务利息按生效法律文书核定的计息天数 `generalDays : Option Nat` 单独输入，
    与第 3 条第 3 款仅扣除加倍部分的 `interval` 分离：
    - `method = .notOrdered` 时一般利息记零且不要求 `generalDays`；
    - `method = .ratePerMillion rate` 时须核定 `generalDays = some gd`，缺失则返回 `none`；
    - `method = .pending` 或基数/区间待核时返回 `none`。 -/
@[legal_model] def totalScaled (method : GeneralMethod) (principalFen : Nat)
    (generalDays : Option Nat) (base : Base) (interval : Interval) : Option Nat := do
  let b ← baseFen base
  let d ← countedDays interval
  let g ← match method with
    | .notOrdered => some 0
    | .ratePerMillion rate =>
        match generalDays with
        | some gd => generalScaled (.ratePerMillion rate) principalFen gd
        | none => none
    | .pending => none
  return g + scaleFactor * doubledScaled b d

@[legal_model] def totalBinding : LegalModel (GeneralMethod → Nat → Option Nat → Base → Interval → Option Nat) :=
  ⟨{ source := interpArt1
     methods := [.literal, .systematic]
     conclusion := "迟延履行债务利息 = 一般债务利息 + 加倍部分债务利息；一般利息依生效法律文书核定的方法与计息天数 `generalDays` 计算（未判给时记零且不要求 `generalDays`，待核返回 none），加倍部分依第 3 条核定扣除后的 `interval` 计算；合计时统一到整分 × 1000000，加倍部分乘换算因子 25。"
     scopeNote := "一般利息计息基数、计息天数与加倍部分基数、第 3 条第 3 款扣除区间分别输入，不把仅扣除加倍部分的期间错误套用于一般债务利息。"
     assumptions := ["加倍部分放大 40000 倍、一般利息放大 1000000 倍，换算因子恒为 25；一般利息计息天数由生效文书外部核定。"] },
   totalScaled⟩

theorem total_pending_none (method : GeneralMethod) (principalFen : Nat)
    (generalDays : Option Nat) (interval : Interval) :
    totalScaled method principalFen generalDays .pending interval = none := by
  simp [totalScaled, baseFen]

/-- 按文书方法计一般利息但未核定一般计息天数时，总额返回 `none`，不套用加倍部分天数。 -/
theorem total_general_days_pending_none (rate principalFen base : Nat) (interval : Interval) :
    totalScaled (.ratePerMillion rate) principalFen none (.certified base) interval = none := by
  unfold totalScaled
  cases countedDays interval <;> simp [baseFen]

/-- 文书未确定给付一般利息时，不要求 `generalDays`，任意合法区间下总额精确等于加倍部分换算值。 -/
theorem total_not_ordered_eq_doubled (principalFen base : Nat)
    (generalDays : Option Nat) (interval : Interval)
    (hord : interval.startDay ≤ interval.endDay)
    (hexc : interval.excludedDays ≤ interval.endDay - interval.startDay) :
    totalScaled .notOrdered principalFen generalDays (.certified base) interval =
      some (scaleFactor * doubledScaled base
        (interval.endDay - interval.startDay - interval.excludedDays)) := by
  simp [totalScaled, baseFen, countedDays_eq_some interval hord hexc]

/-- 总额两项展开全称定理：任意核定的一般计息天数 `generalDays` 与任意合法加倍区间 `interval`
    （起止有序且扣除不超限）下，两项按各自计息期间独立计算并统一量纲后相加。 -/
theorem total_with_general_scaled (rate principalFen generalDays base : Nat) (interval : Interval)
    (hord : interval.startDay ≤ interval.endDay)
    (hexc : interval.excludedDays ≤ interval.endDay - interval.startDay) :
    totalScaled (.ratePerMillion rate) principalFen (some generalDays) (.certified base) interval =
      some (rate * principalFen * generalDays +
        scaleFactor * doubledScaled base
          (interval.endDay - interval.startDay - interval.excludedDays)) := by
  simp [totalScaled, baseFen, countedDays_eq_some interval hord hexc, generalScaled]

/-! ### 第 4 条：清偿顺序 -/

/-- 法定顺序：财产不足清偿全部债务时，先清偿生效文书确定的金钱债务，
    再清偿加倍部分债务利息；当事人另有约定的顺序由外部处理，记为 `agreedExternal`。 -/
@[legal_auxiliary "外部输入编码：清偿顺序是否有约定，不承载独立法律判断"] inductive OrderAgreement where
  | none
  | agreedExternal
  deriving Repr, DecidableEq



/-- 法定顺序下金钱债务获得的清偿：先以全部可用款清偿金钱债务，余额才流向加倍部分。 -/
@[legal_auxiliary "法定顺序下金钱债务获偿的纯算术，判断由 orderBinding 承载"] def moneySatisfied (money paid : Nat) : Nat := min paid money

/-- 法定顺序下加倍部分获得的清偿：仅当金钱债务已全额清偿后有余额。 -/
@[legal_auxiliary "法定顺序下加倍部分获偿的纯算术，判断由 orderBinding 承载"] def doubledSatisfied (money doubled paid : Nat) : Nat := min (paid - moneySatisfied money paid) doubled

/-- 法定顺序下的分配：返回（清偿金钱债务分值，清偿加倍部分分值）。
    另有约定时返回 `none`，不替当事人决定顺序。 -/
@[legal_model] def statutoryAllocate (agreement : OrderAgreement) (moneyDebtFen doubledFen paidFen : Nat) :
    Option (Nat × Nat) :=
  match agreement with
  | .agreedExternal => none
  | .none => some (moneySatisfied moneyDebtFen paidFen, doubledSatisfied moneyDebtFen doubledFen paidFen)

@[legal_model] def orderBinding : LegalModel (OrderAgreement → Nat → Nat → Nat → Option (Nat × Nat)) :=
  ⟨{ source := interpArt4
     methods := [.literal, .systematic]
     conclusion := "无约定时先清偿生效文书确定的金钱债务，余额才清偿加倍部分；有约定时不代为决定顺序。"
     scopeNote := "第 4 条的金钱债务含一般债务利息，与第 1 条加倍部分的基数口径不同，分别输入。"
     assumptions := ["可用清偿款额与是否存在约定由外部核定。"] },
   statutoryAllocate⟩

theorem statutory_agreed_none (money doubled paid : Nat) :
    statutoryAllocate .agreedExternal money doubled paid = none := rfl

theorem statutory_none_some (money doubled paid : Nat) :
    statutoryAllocate .none money doubled paid =
      some (moneySatisfied money paid, doubledSatisfied money doubled paid) := rfl

/-- 第 4 条：法定顺序下二元分配结果按 `min` 完全展开，不援引辅助函数名。
    第一项为 `min(应付金钱债务, 可用款)`，第二项为 `min(加倍额, 可用款 − 第一项)`。
    此式直接钉死 `statutoryAllocate` 的输出，使「加倍部分获偿恒为零」等错误实现不可满足。 -/
theorem statutory_none_min_explicit (money doubled paid : Nat) :
    statutoryAllocate .none money doubled paid =
      some (min paid money, min (paid - min paid money) doubled) := by
  rfl

/-- 第 4 条：法定顺序下两项合计等于「可用款与总债务的较小者」。 -/
theorem statutory_none_total (money doubled paid : Nat) :
    (statutoryAllocate .none money doubled paid).map (fun r => r.1 + r.2) =
      some (min paid (money + doubled)) := by
  simp only [statutoryAllocate, Option.map_some, moneySatisfied, doubledSatisfied]
  by_cases h : paid ≤ money
  · simp [Nat.min_eq_left h,
      Nat.min_eq_left (Nat.le_trans h (Nat.le_add_right money doubled))]
  · have hm : money ≤ paid := by omega
    by_cases hd : paid - money ≤ doubled
    · have htot : paid ≤ money + doubled := by omega
      simp [Nat.min_eq_right hm, Nat.min_eq_left hd, Nat.min_eq_left htot] <;> omega
    · have hd' : doubled ≤ paid - money := by omega
      have htot : money + doubled ≤ paid := by omega
      simp [Nat.min_eq_right hm, Nat.min_eq_right hd', Nat.min_eq_right htot]

/-- 第 4 条四路反验之一：恰足（可用款 = 金钱债务 + 加倍部分），两项全额清偿。 -/
example : statutoryAllocate .none 100 20 120 = some (100, 20) := by decide

/-- 第 4 条四路反验之二：部分余款，先全额清偿金钱债务，余额部分清偿加倍部分。 -/
example : statutoryAllocate .none 100 20 110 = some (100, 10) := by decide

/-- 第 4 条四路反验之三：超付，两项各以应付额为限，不超付。 -/
example : statutoryAllocate .none 100 20 150 = some (100, 20) := by decide

/-- 第 4 条四路反验之四：另有约定，返回 `none`，不代当事人决定顺序。 -/
example : statutoryAllocate .agreedExternal 100 20 110 = none := by decide

@[legal_auxiliary "纯算术：金钱债务获偿额不超过其本身"]
theorem moneySatisfied_le (money paid : Nat) : moneySatisfied money paid ≤ money := by
  exact Nat.min_le_right paid money

@[legal_auxiliary "纯算术：金钱债务获偿额不超过可用款"]
theorem moneySatisfied_le_paid (money paid : Nat) : moneySatisfied money paid ≤ paid := by
  exact Nat.min_le_left paid money

@[legal_auxiliary "纯算术：加倍部分获偿额不超过其本身"]
theorem doubledSatisfied_le (money doubled paid : Nat) :
    doubledSatisfied money doubled paid ≤ doubled := by
  exact Nat.min_le_right (paid - moneySatisfied money paid) doubled

/-- 第 4 条：法定顺序下，加倍部分获得任何清偿，以金钱债务已被全额清偿为前提。 -/
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem doubledSatisfied_positive_requires_money_first (money doubled paid : Nat)
    (hpos : 0 < doubledSatisfied money doubled paid) : money ≤ paid := by
  by_cases hle : paid ≤ money
  · have heq : moneySatisfied money paid = paid := by
      simp [moneySatisfied, Nat.min_eq_left hle]
    simp [doubledSatisfied, heq] at hpos
  · omega

/-- 当可用款不足以覆盖金钱债务时，加倍部分在法定顺序下不获清偿。 -/
@[legal_auxiliary "纯算术与规范等价的核验定理，判断由已绑定的模型承载"] theorem doubledSatisfied_zero_when_insufficient (money doubled paid : Nat)
    (h : paid ≤ money) : doubledSatisfied money doubled paid = 0 := by
  have heq : moneySatisfied money paid = paid := by
    simp [moneySatisfied, Nat.min_eq_left h]
  simp [doubledSatisfied, heq]

/-! ### 第 7 条：时际（旧规 / 本解释） -/

/-- 施行日由外部核定；本模块不硬编码日期，也不计算旧规的具体数值。 -/
@[legal_auxiliary "外部输入编码：时际适用旧规或本解释，不承载独立法律判断"] inductive Regime where
  | priorRule
  | currentInterpretation
  deriving Repr, DecidableEq



@[legal_model] def regimeAt (effectiveDay day : Nat) : Regime :=
  if day < effectiveDay then .priorRule else .currentInterpretation

@[legal_model] def regimeBinding : LegalModel (Nat → Nat → Regime) :=
  ⟨{ source := interpArt7
     methods := [.literal, .systematic]
     conclusion := "以外部核定的施行日为界选择旧规或本解释。"
     scopeNote := "不硬编码施行日，不计算旧规具体数值。" },
   regimeAt⟩

theorem regime_before (effectiveDay day : Nat) (h : day < effectiveDay) :
    regimeAt effectiveDay day = .priorRule := by
  simp [regimeAt, h]

theorem regime_from_effective (effectiveDay day : Nat) (h : effectiveDay ≤ day) :
    regimeAt effectiveDay day = .currentInterpretation := by
  have hn : ¬ day < effectiveDay := by omega
  simp [regimeAt, hn]

/-! ### 反空洞锚定理：公开算例的可复算数字 -/

/-- 公开算例：本金 100000 元 = 10000000 分，迟延 200 日。
    加倍部分放大值 = 7 × 10000000 × 200 = 14000000000。 -/
example : doubledScaled 10000000 200 = 14000000000 := by decide

/-- 放大值除以 40000 得 350000 分 = 3500 元，与「本金×日万分之一点七五×200」一致。 -/
example : doubledScaled 10000000 200 / 40000 = 350000 := by decide

/-- 一般债务利息按日万分之三（每百万分率 300）：放大值 = 300 × 10000000 × 200。 -/
example : generalScaled (.ratePerMillion 300) 10000000 200 = some 600000000000 := by decide

example : (600000000000 : Nat) / 1000000 = 600000 := by decide

/-- 合计（统一整分 × 1000000）：600000000000 + 25 × 14000000000 = 950000000000，
    除以 1000000 得 950000 分 = 9500 元。 -/
example : totalScaled (.ratePerMillion 300) 10000000 (some 200) (.certified 10000000)
    { startDay := 0, endDay := 200, excludedDays := 0 } = some 950000000000 := by decide

example : (600000000000 + scaleFactor * doubledScaled 10000000 200) / 1000000 = 950000 := by decide

/-- 期间分离三行对照（两项基数均为 1,000,000 分，文书核定一般利息按日万分之三计满 10 日，
    加倍区间起止日 0、10，分别扣除 0 / 2 / 10 日；另附未判给一般利息与缺一般计息天数的对照）：
    - 扣除 0 日：一般 3000 分 + 加倍 1750 分 = 4750 分（4750000000）；
    - 扣除 2 日：一般 3000 分 + 加倍 1400 分 = 4400 分（4400000000）；
    - 扣除 10 日：一般 3000 分 + 加倍 0 分 = 3000 分（3000000000）；
    - 未判给一般利息且扣除 2 日（不要求 `generalDays`）：仅加倍部分 1400 分（1400000000）；
    - 按文书方法计一般利息但 `generalDays = none`：返回 `none`。 -/
example : totalScaled (.ratePerMillion 300) 1000000 (some 10) (.certified 1000000)
    { startDay := 0, endDay := 10, excludedDays := 0 } = some 4750000000 := by decide

example : totalScaled (.ratePerMillion 300) 1000000 (some 10) (.certified 1000000)
    { startDay := 0, endDay := 10, excludedDays := 2 } = some 4400000000 := by decide

example : totalScaled (.ratePerMillion 300) 1000000 (some 10) (.certified 1000000)
    { startDay := 0, endDay := 10, excludedDays := 10 } = some 3000000000 := by decide

example : totalScaled .notOrdered 1000000 none (.certified 1000000)
    { startDay := 0, endDay := 10, excludedDays := 2 } = some 1400000000 := by decide

example : totalScaled (.ratePerMillion 300) 1000000 none (.certified 1000000)
    { startDay := 0, endDay := 10, excludedDays := 2 } = none := by decide

/-- 把一般债务利息并入基数会把加倍部分抬高，差额可由定理精确复算。 -/
example :
    doubledScaled (10000000 + 300000) 200 - doubledScaled 10000000 200 =
      doubledScaled 300000 200 := by
  rw [wrong_base_inflates]
  omega

/-- 无有效证据时不得静默归零。 -/
example : countedDays { startDay := 10, endDay := 5, excludedDays := 0 } = none := by decide
example : counted 100 101 = none := by decide
example : interestScaled .pending { startDay := 0, endDay := 200, excludedDays := 0 } = none := by decide

end CnLaw.Semantics.DoubledEnforcementInterest
