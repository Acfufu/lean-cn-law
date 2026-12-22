import CnLaw.Kernel.Edition
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国合伙企业法》统一版别家族、施行日期（第 109 条）与三值逻辑辅助引理

法源：《中华人民共和国合伙企业法》（2006 年 8 月 27 日第十届全国人民代表大会常务委员会
第二十三次会议修订，自 2007 年 6 月 1 日起施行，全国法律编号 `cn_03_012`，共 109 条）。
官方公开文本：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html

本模块承担三项基础职责：
1. 声明本法全仓唯一的集中版别家族 `family : CnLaw.Edition.Family Revision`；
2. 形式化第 109 条整法施行日期边界（基于 `CnLaw.Kernel.TimePeriod.Ymd` 精确公历比较，
   非法或缺失日期保持 `.undetermined`，绝不静默折叠为否定）；
3. 为下游各章语义模块提供纯内核三值逻辑（`FactStatus`）双侧等价引理与公历期限判定辅助函数。
-/

namespace CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-- 本法现行有效修订版别身份（2006 年修订、2007-06-01 施行）。 -/
inductive Revision where
  | v2006
  deriving DecidableEq, Repr

/-- 全国法律目录固定的《中华人民共和国合伙企业法》2006 年修订版元数据。 -/
@[legal_auxiliary "全国目录固定正文指纹及现行版施行起点，不预断具体个案的溯及适用"]
def edition2006 : Edition.Version :=
  ⟨"cn_03_012",
   "lexifina/china-law@8cfb75cf/法律/合伙企业法",
   "f3d9635cb311c6f412471c651f34cb90e7c5662ab89824cda6c7a01bc86e8669",
   20070601,
   none⟩

/-- 《中华人民共和国合伙企业法》集中版别家族，采用全仓统一的 `"2007-06-01"` 版别键。 -/
@[legal_edition_family]
def family : Edition.Family Revision :=
  let r : Edition.Reference := ⟨edition2006.instrument, "2007-06-01"⟩
  ⟨r.instrument,
   [(.v2006, ⟨r, "中华人民共和国合伙企业法"⟩)],
   by decide,
   by decide,
   by decide,
   by decide,
   [(.v2006, ⟨r, edition2006⟩)]⟩

/-- 内部快捷方式：将统一版别家族的条文定位与原文构造为 `SourceText`。
（不作为公开法源对象导出；各模块使用 `family.source .v2006` 显式构造。） -/
@[legal_auxiliary "构造统一版别家族的条文定位"]
def prov (article : ArticleId) (paragraph : String) : LawSource.Provision :=
  .fromFamily family .v2006 article paragraph

/-! ## 三值逻辑（`FactStatus`）双侧等价辅助引理 -/

@[legal_auxiliary "三值合取否定条件的通用逻辑等价式"]
theorem fs_and_eq_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值合取待定条件的通用逻辑等价式"]
theorem fs_and_eq_undetermined_iff (a b : FactStatus) :
    a.and b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .negated) ∨ (b = .undetermined ∧ a ≠ .negated) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取成立条件的通用逻辑等价式"]
theorem fs_or_eq_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取待定条件的通用逻辑等价式"]
theorem fs_or_eq_undetermined_iff (a b : FactStatus) :
    a.or b = .undetermined ↔
      (a = .undetermined ∧ b ≠ .established) ∨ (b = .undetermined ∧ a ≠ .established) := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定成立条件的通用逻辑等价式"]
theorem fs_not_eq_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值否定为否条件的通用逻辑等价式"]
theorem fs_not_eq_negated_iff (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

@[legal_auxiliary "三值否定待定条件的通用逻辑等价式"]
theorem fs_not_eq_undetermined_iff (a : FactStatus) :
    a.not = .undetermined ↔ a = .undetermined := by
  cases a <;> decide

@[legal_auxiliary "三值条件门控：当条件未决时返回待定，绝不折叠为否定"]
def fs_if (cond thenBranch elseBranch : FactStatus) : FactStatus :=
  match cond with
  | .established => thenBranch
  | .negated => elseBranch
  | .undetermined => .undetermined

@[legal_auxiliary "三值条件门控成立条件完整等价式"]
theorem fs_if_eq_established_iff (c t e : FactStatus) :
    fs_if c t e = .established ↔
      (c = .established ∧ t = .established) ∨ (c = .negated ∧ e = .established) := by
  cases c <;> cases t <;> cases e <;> decide

@[legal_auxiliary "三值条件门控否定条件完整等价式"]
theorem fs_if_eq_negated_iff (c t e : FactStatus) :
    fs_if c t e = .negated ↔
      (c = .established ∧ t = .negated) ∨ (c = .negated ∧ e = .negated) := by
  cases c <;> cases t <;> cases e <;> decide

@[legal_auxiliary "三值布尔映射成立条件等价式"]
theorem fs_ofBool_eq_established_iff (b : Bool) :
    FactStatus.ofBool b = .established ↔ b = true := by
  cases b <;> decide

@[legal_auxiliary "三值布尔映射否定条件等价式"]
theorem fs_ofBool_eq_negated_iff (b : Bool) :
    FactStatus.ofBool b = .negated ↔ b = false := by
  cases b <;> decide

@[legal_auxiliary "将 TimePeriod.TimeOutcome DeadlineStatus 映射为严格三值状态（未决不折叠为否定）"]
def deadlineOutcomeToFactStatus : TimeOutcome DeadlineStatus → FactStatus
  | .determined .timely => .established
  | .determined .expired => .negated
  | .unknown _ => .undetermined

@[legal_auxiliary "期限结果映射成立等价式"]
theorem deadlineOutcomeToFactStatus_established_iff (o : TimeOutcome DeadlineStatus) :
    deadlineOutcomeToFactStatus o = .established ↔ o = .determined .timely := by
  cases o with
  | unknown _ => simp [deadlineOutcomeToFactStatus]
  | determined s => cases s <;> simp [deadlineOutcomeToFactStatus]

@[legal_auxiliary "期限结果映射否定等价式"]
theorem deadlineOutcomeToFactStatus_negated_iff (o : TimeOutcome DeadlineStatus) :
    deadlineOutcomeToFactStatus o = .negated ↔ o = .determined .expired := by
  cases o with
  | unknown _ => simp [deadlineOutcomeToFactStatus]
  | determined s => cases s <;> simp [deadlineOutcomeToFactStatus]

/-- 基于 `TimePeriod` 精确公历算术核验“自某日起 N 日内”的期限遵守状态：
- 任一日期缺失或非法、时间倒置、节假日数据缺失或截止当日未提供时刻均保持 `.undetermined`；
- 在起算日合法且计算得出合法截止日后，严格通过 `checkDeadline` 判定及时（`.established`）或逾期（`.negated`）。 -/
@[legal_auxiliary "基于 TimePeriod 内核的法定日数期间通用核验入口"]
def withinStatutoryDays (days : Nat) (startRule : StartRule) (holidayPolicy : HolidayPolicy)
    (sched : DaySchedule) (startDay? eventDay? : Option Ymd)
    (lastDayClock : Option (Nat × Nat)) : FactStatus :=
  match startDay?, eventDay? with
  | some startDay, some eventDay =>
    match computePeriodEnd startDay (.days days) startRule holidayPolicy sched with
    | .unknown _ => .undetermined
    | .determined lastDay =>
      deadlineOutcomeToFactStatus (checkDeadline startDay lastDay eventDay lastDayClock)
  | _, _ => .undetermined

@[legal_auxiliary "法定日数期间成立条件全称等价式"]
theorem withinStatutoryDays_established_iff (days : Nat) (sr : StartRule) (hp : HolidayPolicy)
    (sched : DaySchedule) (s? e? : Option Ymd) (clk : Option (Nat × Nat)) :
    withinStatutoryDays days sr hp sched s? e? clk = .established ↔
      ∃ s e lastDay, s? = some s ∧ e? = some e ∧
        computePeriodEnd s (.days days) sr hp sched = .determined lastDay ∧
        checkDeadline s lastDay e clk = .determined .timely := by
  cases s? with
  | none => simp [withinStatutoryDays]
  | some s =>
    cases e? with
    | none => simp [withinStatutoryDays]
    | some e =>
      simp only [withinStatutoryDays, Option.some.injEq]
      cases hc : computePeriodEnd s (.days days) sr hp sched with
      | unknown r => simp [hc]
      | determined lastDay =>
        simp [hc, deadlineOutcomeToFactStatus_established_iff]

@[legal_auxiliary "法定日数期间逾期否定条件全称等价式"]
theorem withinStatutoryDays_negated_iff (days : Nat) (sr : StartRule) (hp : HolidayPolicy)
    (sched : DaySchedule) (s? e? : Option Ymd) (clk : Option (Nat × Nat)) :
    withinStatutoryDays days sr hp sched s? e? clk = .negated ↔
      ∃ s e lastDay, s? = some s ∧ e? = some e ∧
        computePeriodEnd s (.days days) sr hp sched = .determined lastDay ∧
        checkDeadline s lastDay e clk = .determined .expired := by
  cases s? with
  | none => simp [withinStatutoryDays]
  | some s =>
    cases e? with
    | none => simp [withinStatutoryDays]
    | some e =>
      simp only [withinStatutoryDays, Option.some.injEq]
      cases hc : computePeriodEnd s (.days days) sr hp sched with
      | unknown r => simp [hc]
      | determined lastDay =>
        simp [hc, deadlineOutcomeToFactStatus_negated_iff]

/-! ## 第 109 条 · 整法施行日期边界（2007-06-01） -/

@[legal_source]
def art109Source : LawSource.SourceText :=
  family.source .v2006 109 "1" "本法自2007年6月1日起施行。"

/-- 2006 年修订版《中华人民共和国合伙企业法》法定施行起始日：2007 年 6 月 1 日。 -/
@[legal_model]
def effectiveStartDate : Ymd :=
  ⟨2007, 6, 1⟩

/-- 第 109 条整法时间效力边界：
- 未提供日期或日期非法（`valid = false`）返回 `.undetermined`；
- 合法公历日期达到或晚于 `2007-06-01` 返回 `.established`，严格早于 `2007-06-01` 返回 `.negated`。 -/
@[legal_model]
def art109EffectiveOn : LegalModel (Option Ymd → FactStatus) :=
  LegalModel.literal art109Source
    "2006 年修订版《合伙企业法》自 2007 年 6 月 1 日起施行；该日之前不适用本修订文本，缺失或非法日期保持待定。"
    "仅核验整法文本施行起算日，不替代最高人民法院关于新旧法衔接的个案溯及力裁判规则。"
    (fun date? =>
      match date? with
      | none => .undetermined
      | some d =>
        if d.valid then FactStatus.ofBool (effectiveStartDate.le d)
        else .undetermined)
    (externalFacts := ["待核验法律事实或行为发生的合法公历日期（YYYY-MM-DD）"])

theorem art109_effective_established_iff (d? : Option Ymd) :
    art109EffectiveOn.expected d? = .established ↔
      ∃ d, d? = some d ∧ d.valid = true ∧ effectiveStartDate.le d = true := by
  cases d? with
  | none => simp [art109EffectiveOn, LegalModel.literal]
  | some d =>
    by_cases hv : d.valid = true
    · simp [art109EffectiveOn, LegalModel.literal, hv, fs_ofBool_eq_established_iff]
    · simp [art109EffectiveOn, LegalModel.literal, hv]

theorem art109_effective_negated_iff (d? : Option Ymd) :
    art109EffectiveOn.expected d? = .negated ↔
      ∃ d, d? = some d ∧ d.valid = true ∧ effectiveStartDate.le d = false := by
  cases d? with
  | none => simp [art109EffectiveOn, LegalModel.literal]
  | some d =>
    by_cases hv : d.valid = true
    · simp [art109EffectiveOn, LegalModel.literal, hv, fs_ofBool_eq_negated_iff]
    · simp [art109EffectiveOn, LegalModel.literal, hv]

theorem art109_effective_date_boundaries :
    art109EffectiveOn.expected (some ⟨2007, 5, 31⟩) = .negated ∧
    art109EffectiveOn.expected (some ⟨2007, 6, 1⟩) = .established ∧
    art109EffectiveOn.expected (some ⟨2007, 2, 29⟩) = .undetermined ∧
    art109EffectiveOn.expected none = .undetermined := by
  decide

@[legal_auxiliary "集中版别家族 2007-06-01 施行边界核验"]
theorem family_textAt_boundaries :
    family.textAt [.v2006] 20070531 = .outsideRecordedPeriods ∧
    family.textAt [.v2006] 20070601 = .unique edition2006 := by
  decide

end CnLaw.Semantics.CivilCommercial.PartnershipEnterpriseLaw.Editions
