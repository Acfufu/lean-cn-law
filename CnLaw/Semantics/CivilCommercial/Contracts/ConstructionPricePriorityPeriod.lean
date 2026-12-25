import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.StatutoryHolidayCalendar
import CnLaw.Kernel.Organization
import CnLaw.Kernel.LegalModel.Builders

/-!
# 建设工程价款优先受偿权的十八个月期间

《施工合同司法解释（一）》第四十一条把行使期间的外部上限设为十八个月。
本模块使用《民法典》第二百至二百零四条的公历期间规则计算该上限，
并把个案中的“合理期限”、休假日历和末日时刻保留为显式输入。
它只判定期间，不能据此认定优先受偿权已经成立。
-/

namespace CnLaw.Semantics.ConstructionPricePriority

open CnLaw CnLaw.TimePeriod CnLaw.LawSource CnLaw.LegalModel

@[legal_source]
def interp1Art41Source : SourceText where
  provision := {
    law := .registered "construction_contract_interp1"
    edition := "2020-12-25"
    article := .ordinary 41
    paragraph := "1" }
  quotation :=
    "承包人应当在合理期限内行使建设工程价款优先受偿权，但最长不得超过十八个月，自发包人应当给付建设工程价款之日起算。"

@[legal_source]
def civilCodeArt200Source : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 200
    paragraph := "1" }
  quotation := "民法所称的期间按照公历年、月、日、小时计算。"

@[legal_source]
def civilCodeArt201Source : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 201
    paragraph := "1" }
  quotation := "按照年、月、日计算期间的，开始的当日不计入，自下一日开始计算。"

@[legal_source]
def civilCodeArt202Source : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 202
    paragraph := "1" }
  quotation := "按照年、月计算期间的，到期月的对应日为期间的最后一日；没有对应日的，月末日为期间的最后一日。"

@[legal_source]
def civilCodeArt203Source : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 203
    paragraph := "1" }
  quotation := "期间的最后一日是法定休假日的，以法定休假日结束的次日为期间的最后一日。"

@[legal_source]
def civilCodeArt203ClockSource : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 203
    paragraph := "2" }
  quotation := "期间的最后一日的截止时间为二十四时；有业务时间的，停止业务活动的时间为截止时间。"

@[legal_source]
def civilCodeArt204Source : SourceText where
  provision := {
    law := .registered "cn_03_001"
    edition := "2020-05-28"
    article := .ordinary 204
    paragraph := "1" }
  quotation := "期间的计算方法依照本法的规定，但是法律另有规定或者当事人另有约定的除外。"

/-- 同一起点先取较早末日，再决定是否顺延。`none` 表示已核实没有更短期限，
待核事实须显式传入 `.unknown .unverifiedFact`。 -/
@[legal_model]
def rawPriorityEnd (pay : Ymd) (reasonable : TimeOutcome (Option Nat)) : TimeOutcome Ymd :=
  (computeRawPeriodEnd pay (.months 18) .excludeStartDay (fun _ => .unknown)).bind fun cap =>
    reasonable.bind fun days =>
      match days with
      | none => .determined cap
      | some n =>
        (computeRawPeriodEnd pay (.days n) .excludeStartDay (fun _ => .unknown)).map (minYmd cap)

/-- 第41条上限与经核实的较短合理期限取较早届满日。 -/
@[legal_model]
def rawPriorityEndModel : LegalModel (Ymd → TimeOutcome (Option Nat) → TimeOutcome Ymd) :=
  LegalModel.mk
    { source := interp1Art41Source
      methods := [.literal, .systematic]
      conclusion := "行使期间不得超过自应付款日起算的十八个公历月。已确认的更短合理期限同时适用，取较早末日。"
      scopeNote := "合理期限的长度属于个案事实。未核实该事实时不以十八个月上限替代。"
      supporting := [
        ⟨civilCodeArt200Source, .companionNorm, "期间采用公历年、月、日、小时。"⟩,
        ⟨civilCodeArt201Source, .companionNorm, "按月、日计算时，起算当日不计入。"⟩,
        ⟨civilCodeArt202Source, .companionNorm, "到期月对应日或月末日规则。"⟩,
        ⟨civilCodeArt204Source, .companionNorm, "法律另有规定或当事人另有约定的保留。"⟩]
      externalFacts := ["发包人应当给付工程价款之日。", "是否另有更短合理期限及其自然日数。"] }
    rawPriorityEnd

/-- 仅在已核实第204条所指的另行规定或约定有效排除顺延时保留原始末日。
未核实例外是否适用时不猜测。其他特殊算法不在本入口范围内。 -/
@[legal_model]
def priorityEnd (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (pay : Ymd) (reasonable : TimeOutcome (Option Nat)) : TimeOutcome Ymd :=
  (rawPriorityEnd pay reasonable).bind fun d =>
    match noRollException with
    | .established => .determined d
    | .negated => cal.adjustForHoliday d
    | .undetermined => .unknown .unverifiedFact

/-- 第203条的末日休假顺延与第204条例外。 -/
@[legal_model]
def priorityEndModel :
    LegalModel (StatutoryHolidayCalendar → Organization.FactStatus → Ymd →
      TimeOutcome (Option Nat) → TimeOutcome Ymd) :=
  LegalModel.mk
    { source := civilCodeArt203Source
      methods := [.literal, .systematic]
      conclusion := "无排除顺延的有效例外时，末日遇法定休假日顺延至休假日结束的次日。例外待核或所需日历缺失时保留未知。"
      scopeNote := "仅在第204条所指例外明确排除顺延时直接采用原始末日。顺延只调整已算出的较早末日，不重写第41条的十八个月上限或合理期限。"
      supporting := [⟨interp1Art41Source, .relatedProvision, "第41条的十八个月上限与合理期限。"⟩,
        ⟨civilCodeArt204Source, .companionNorm, "核实法律另有规定或当事人另有约定及其效力。"⟩,
        ⟨civilCodeArt202Source, .companionNorm, "顺延前的月期间原始末日。"⟩]
      externalFacts := ["适用的法定休假日与调休工作日日历。", "是否存在有效排除顺延的特别规定或约定。"] }
    priorityEnd

/-- 末日按行使时刻与截止时刻核验。日期未查明时不填虚拟日序。 -/
@[legal_model]
def checkPriorityPeriod (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (pay event : Option Ymd) (reasonable : TimeOutcome (Option Nat))
    (clock : Option (Nat × Nat)) : TimeOutcome DeadlineStatus :=
  match pay, event with
  | some p, some e => (priorityEnd cal noRollException p reasonable).bind fun d => checkDeadline p d e clock
  | _, _ => .unknown .unverifiedFact

/-- 以第41条期间及第203条末日时刻判断是否在期内。 -/
@[legal_model]
def checkPriorityPeriodModel :
    LegalModel (StatutoryHolidayCalendar → Organization.FactStatus → Option Ymd → Option Ymd →
      TimeOutcome (Option Nat) → Option (Nat × Nat) → TimeOutcome DeadlineStatus) :=
  LegalModel.mk
    { source := interp1Art41Source
      methods := [.literal, .systematic]
      conclusion := "在已核实的应付款日、行使日、合理期限和日历口径下，末日当日不晚于法定截止时刻行使为及时，其后为逾期。"
      scopeNote := "只判断第41条期间，不判断承包人资格、工程性质、债权金额、顺位或放弃约定。"
      supporting := [⟨civilCodeArt203Source, .companionNorm, "末日法定休假顺延。"⟩,
        ⟨civilCodeArt203ClockSource, .companionNorm, "末日于二十四时或停止业务活动时届满。"⟩,
        ⟨civilCodeArt201Source, .companionNorm, "期间起算当日不计入。"⟩,
        ⟨civilCodeArt204Source, .companionNorm, "法律另有规定或当事人另有约定的保留。"⟩]
      externalFacts := ["应付款日、实际行使日和末日时刻。", "较短合理期限是否存在及其长度。", "法定休假日历和顺延口径。"] }
    checkPriorityPeriod

theorem raw_cap (pay cap : Ymd) (h : pay.addMonthsClamped? 18 = some cap)
    (v : pay.valid = true) :
    rawPriorityEnd pay (.determined none) = .determined cap := by
  simp [rawPriorityEnd, computeRawPeriodEnd, v, h, TimeOutcome.bind]

theorem raw_shorter (pay cap d : Ymd) (n : Nat)
    (h : pay.addMonthsClamped? 18 = some cap) (v : pay.valid = true)
    (s : pay.addDays? (n + 1) = some d) :
    rawPriorityEnd pay (.determined (some (n + 1))) = .determined (minYmd cap d) := by
  simp [rawPriorityEnd, computeRawPeriodEnd, v, h, s, TimeOutcome.bind, TimeOutcome.map]

theorem invalid_pay (p : Ymd) (r : TimeOutcome (Option Nat)) (h : p.valid = false) :
    rawPriorityEnd p r = .unknown .invalidDate := by
  simp [rawPriorityEnd, computeRawPeriodEnd, h, TimeOutcome.bind]

theorem unknown_raw_end (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p : Ymd) (r : TimeOutcome (Option Nat)) (reason : TimeUnknownReason)
    (h : rawPriorityEnd p r = .unknown reason) :
    priorityEnd cal noRollException p r = .unknown reason := by
  simp [priorityEnd, h, TimeOutcome.bind]

theorem unknown_end (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p e : Ymd) (r : TimeOutcome (Option Nat)) (clock : Option (Nat × Nat))
    (reason : TimeUnknownReason) (h : priorityEnd cal noRollException p r = .unknown reason) :
    checkPriorityPeriod cal noRollException (some p) (some e) r clock = .unknown reason := by
  simp [checkPriorityPeriod, h, TimeOutcome.bind]

/-- 合理期限未核实时，不得回退到十八个月。 -/
theorem unverified_reasonable (p : Ymd) (v : p.valid = true)
    (cap : Ymd) (h : p.addMonthsClamped? 18 = some cap) (why : TimeUnknownReason) :
    rawPriorityEnd p (.unknown why) = .unknown why := by
  simp [rawPriorityEnd, computeRawPeriodEnd, v, h, TimeOutcome.bind]

theorem zero_reasonable (p cap : Ymd) (h : p.addMonthsClamped? 18 = some cap) :
    rawPriorityEnd p (.determined (some 0)) = .unknown .nonPositivePeriod := by
  simp [rawPriorityEnd, computeRawPeriodEnd, (addMonthsClamped?_valid h).1, h,
    TimeOutcome.bind, TimeOutcome.map]

/-- 未顺延的末日不得晚于公历上限；顺延后的日期另行判断。 -/
theorem raw_le_cap (p cap d : Ymd) (r : TimeOutcome (Option Nat))
    (h : p.addMonthsClamped? 18 = some cap) (hd : rawPriorityEnd p r = .determined d) :
    d.toOrdinal ≤ cap.toOrdinal := by
  obtain ⟨vp, vc⟩ := addMonthsClamped?_valid h
  cases r with
  | unknown why => rw [unverified_reasonable p vp cap h why] at hd; contradiction
  | determined days =>
    cases days with
    | none => rw [raw_cap p cap h vp] at hd; cases hd; exact Nat.le_refl _
    | some n =>
      cases n with
      | zero => rw [zero_reasonable p cap h] at hd; contradiction
      | succ n =>
        cases hs : p.addDays? (n + 1) with
        | none => simp [rawPriorityEnd, computeRawPeriodEnd, vp, h, hs,
            TimeOutcome.bind, TimeOutcome.map] at hd
        | some day =>
          rw [raw_shorter p cap day n h vp hs] at hd
          cases hd
          unfold minYmd
          split
          · exact Nat.le_refl _
          · rename_i hle
            apply Nat.le_of_not_gt
            intro hlt
            apply hle
            simp [Ymd.le, (toOrdinal_lt_iff vc (addDays?_spec hs).2.1).mp hlt]

theorem no_roll (cal : StatutoryHolidayCalendar) (p : Ymd) (r : TimeOutcome (Option Nat)) :
    priorityEnd cal .established p r = rawPriorityEnd p r := by
  unfold priorityEnd
  cases rawPriorityEnd p r <;> rfl

theorem pending_exception (cal : StatutoryHolidayCalendar) (p d : Ymd)
    (r : TimeOutcome (Option Nat)) (h : rawPriorityEnd p r = .determined d) :
    priorityEnd cal .undetermined p r = .unknown .unverifiedFact := by
  simp [priorityEnd, h, TimeOutcome.bind]

theorem ordinary_roll (cal : StatutoryHolidayCalendar) (p d : Ymd)
    (r : TimeOutcome (Option Nat)) (h : rawPriorityEnd p r = .determined d) :
    priorityEnd cal .negated p r = cal.adjustForHoliday d := by
  simp [priorityEnd, h, TimeOutcome.bind]

theorem rolled_workday (cal : StatutoryHolidayCalendar) (p raw last : Ymd)
    (r : TimeOutcome (Option Nat)) (h : rawPriorityEnd p r = .determined raw)
    (hr : priorityEnd cal .negated p r = .determined last) :
    cal.classify last = .workday ∧ raw.toOrdinal ≤ last.toOrdinal ∧
    ∀ x : Ymd, x.valid = true → raw.toOrdinal ≤ x.toOrdinal → x.toOrdinal < last.toOrdinal →
      cal.classify x = .statutoryHoliday := by
  simp only [priorityEnd, h, TimeOutcome.bind, StatutoryHolidayCalendar.adjustForHoliday] at hr
  exact (adjustForHoliday_sound hr).2.2

theorem missing_calendar (cal : StatutoryHolidayCalendar) (p raw : Ymd)
    (r : TimeOutcome (Option Nat)) (h : rawPriorityEnd p r = .determined raw)
    (v : raw.valid = true) (missing : cal.isCovered raw = false) :
    priorityEnd cal .negated p r = .unknown .missingHolidayData := by
  simp only [priorityEnd, h, TimeOutcome.bind]
  exact cal.adjustForHoliday_uncovered_fails_closed raw 60 v missing

theorem missing_date (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p e : Option Ymd) (r : TimeOutcome (Option Nat)) (clock : Option (Nat × Nat))
    (h : p = none ∨ e = none) :
    checkPriorityPeriod cal noRollException p e r clock = .unknown .unverifiedFact := by
  rcases h with rfl | rfl
  · rfl
  · cases p <;> rfl

theorem last_day_clock (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p d : Ymd) (r : TimeOutcome (Option Nat)) (hd : priorityEnd cal noRollException p r = .determined d)
    (vp : p.valid = true) (vd : d.valid = true) (ord : p.le d = true) :
    checkPriorityPeriod cal noRollException (some p) (some d) r none = .unknown .missingLastDayClock := by
  simp only [checkPriorityPeriod, hd, TimeOutcome.bind]
  exact checkDeadline_last_day_requires_clock vp vd ord

@[legal_auxiliary "仅将日期的弱序转换为反向严格小于不成立，供末日和非末日证明共用"]
private theorem not_before_start {p d : Ymd} (ord : p.le d = true) : d.lt p = false := by
  simp only [Ymd.le, Bool.or_eq_true, beq_iff_eq] at ord
  rcases ord with rfl | lt
  · simp [Ymd.lt]
  · simp only [Ymd.lt, decide_eq_true_eq, decide_eq_false_iff_not] at lt ⊢
    omega

/-- 非末日只按日期判断。行使日无效或早于应付日时，不给出及时或逾期的结论。 -/
theorem non_final_day (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p d e : Ymd) (r : TimeOutcome (Option Nat)) (clock : Option (Nat × Nat))
    (hd : priorityEnd cal noRollException p r = .determined d)
    (vp : p.valid = true) (vd : d.valid = true) (ord : p.le d = true) (hne : e ≠ d) :
    checkPriorityPeriod cal noRollException (some p) (some e) r clock =
      if e.valid = false then .unknown .invalidDate
      else if e.lt p then .unknown .chronologyViolation
      else if d.lt e then .determined .expired
      else .determined .timely := by
  simp [checkPriorityPeriod, hd, TimeOutcome.bind, checkDeadline, vp, vd, not_before_start ord, hne]

/-- 已确定末日时，行使与截止时刻均须在 0 至 1440 分钟内，恰好截止仍及时。 -/
theorem last_day_supplied_clock (cal : StatutoryHolidayCalendar) (noRollException : Organization.FactStatus)
    (p d : Ymd) (r : TimeOutcome (Option Nat)) (act close : Nat)
    (hd : priorityEnd cal noRollException p r = .determined d)
    (vp : p.valid = true) (vd : d.valid = true) (ord : p.le d = true) :
    checkPriorityPeriod cal noRollException (some p) (some d) r (some (act, close)) =
      if act ≤ 1440 ∧ close ≤ 1440 then
        .determined (if act ≤ close then .timely else .expired)
      else .unknown .invalidClockTime := by
  have irreflexive : d.lt d = false := by simp [Ymd.lt]
  simp [checkPriorityPeriod, hd, TimeOutcome.bind, checkDeadline, vp, vd, not_before_start ord, irreflexive]

/-- 同一事实下，行使日已过第 540 天，但尚未到达公历对应日。 -/
theorem interp41_calendar_gap :
    let p : Ymd := ⟨2022, 11, 1⟩
    let e : Ymd := ⟨2024, 4, 30⟩
    p.toOrdinal + 540 < e.toOrdinal ∧
    rawPriorityEnd p (.determined none) = .determined ⟨2024, 5, 1⟩ ∧
    checkDeadline p ⟨2024, 5, 1⟩ e none = .determined .timely := by
  decide

/-! 条文的文字对照。第 41 条在本库有正式语料，但全国库尚无可投影的抽取记录。 -/
@[legal_model, legal_non_action]
inductive PeriodClause where
  | contractor
  | reasonableLimit
  | priorityRight
  | monthCap (months : Nat)
  | payableStart
  | holidayEnd
  | firstDayAfterHoliday
  | midnight (hour : Nat)
  | businessClose
  deriving DecidableEq, Repr

@[legal_model] def exerciseClauses : LegalModel (List PeriodClause) :=
  rawPriorityEndModel.withExpected
    [.contractor, .reasonableLimit, .priorityRight, .monthCap 18, .payableStart]
    "承包人行权须同时满足合理期限与自应付日起的十八个月上限。"
    "仅定位主体和行权事项，期间入口不核实承包人资格。"

@[legal_model] def exerciseMapping : EnumerationMapping exerciseClauses :=
  exerciseClauses.mapAtoms [
    ("承包人", .contractor),
    ("应当在合理期限内", .reasonableLimit),
    ("行使建设工程价款优先受偿权", .priorityRight),
    ("但最长不得超过十八个月", .monthCap 18),
    ("自发包人应当给付建设工程价款之日起算", .payableStart)]

@[legal_model] def holidayClauses : LegalModel (List PeriodClause) :=
  priorityEndModel.withExpected [.holidayEnd, .firstDayAfterHoliday]

@[legal_model] def holidayMapping : EnumerationMapping holidayClauses :=
  holidayClauses.mapAtoms [
    ("期间的最后一日是法定休假日的", .holidayEnd),
    ("以法定休假日结束的次日为期间的最后一日", .firstDayAfterHoliday)]

@[norm_projection] def holidayProjection : EnumerationProjection holidayClauses :=
  holidayMapping.statement .procedure "期间计算人"
    (decode := fun text => holidayMapping.decodeSplit "，" "" "" text)
    (prerequisites := ["期间的最后一日是法定休假日"])
    (proceduralTiming := some "法定休假日结束的次日")
    (variants := [(fun s => s.replace "次日" "当日", none)])

@[legal_model] def clockClauses : LegalModel (List PeriodClause) :=
  LegalModel.literal civilCodeArt203ClockSource
    "末日截止时间为二十四时，有业务时间时以停止业务活动的时间为准。"
    "行使时间和适用截止时间由外部按分钟提供。" [.midnight 24, .businessClose]

@[legal_model] def clockMapping : EnumerationMapping clockClauses :=
  clockClauses.mapAtoms [
    ("期间的最后一日的截止时间为二十四时", .midnight 24),
    ("有业务时间的，停止业务活动的时间为截止时间", .businessClose)]

@[norm_projection] def clockProjection : EnumerationProjection clockClauses :=
  clockMapping.statement .procedure "期间计算人"
    (decode := fun text => clockMapping.decodeSplit "；" "" "" text)
    (proceduralTiming := some "期间的最后一日")
    (quantityConstraint := some "二十四时")
    (variants := [(fun s => s.replace "二十四时" "十二时", none)])

-- 日期计算不依赖引文编号，另核对模型实际使用的法源，防止条号或版次漂移。
example : (rawPriorityEndModel.reading.source.provision ==
  ⟨.registered "construction_contract_interp1", "2020-12-25", .ordinary 41, "1"⟩) = true := by decide
example : (checkPriorityPeriodModel.reading.source.provision == rawPriorityEndModel.reading.source.provision) = true := by decide
example : ([200, 201, 202, 204].all fun n =>
  rawPriorityEndModel.reading.supporting.any fun s =>
    s.source.provision == ⟨.registered "cn_03_001", "2020-05-28", .ordinary n, "1"⟩) = true := by decide
example : (priorityEndModel.reading.source.provision ==
  ⟨.registered "cn_03_001", "2020-05-28", .ordinary 203, "1"⟩) = true := by decide
example : (checkPriorityPeriodModel.reading.supporting.any fun s =>
  s.source.provision == ⟨.registered "cn_03_001", "2020-05-28", .ordinary 203, "2"⟩) = true := by decide

end CnLaw.Semantics.ConstructionPricePriority
