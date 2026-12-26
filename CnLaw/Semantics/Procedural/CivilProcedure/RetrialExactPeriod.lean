import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.StatutoryHolidayCalendar
import CnLaw.Kernel.TimePeriod
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Semantics.Procedural.CivilProcedure.RetrialApplicationWindow

/-!
# 民事诉讼法第 215、216 条再审期限的精确公历 + 节假日顺延入口

旧日序模块 `CnLaw.Semantics.CivilRetrialWindow` 保留既有接口。本模块不改动旧接口，新增不含
固定日数默认值的精确入口：调用方必须提供已核实的公历日期、特殊事由及法定休假日历，由
`TimePeriod.computePeriodEnd` 计算六个月/三个月公历跨度，并依《民事诉讼法》第八十五条第三款
处理末日法定休假日顺延。日历未覆盖或日期非法时保持 `.unknown`，不静默回落到固定日数或
推定及时。

精确日期转换在本模块内直接完成，只依赖 `CnLaw.Kernel.TimePeriod`、
`CnLaw.Kernel.StatutoryHolidayCalendar` 与旧日序模块，不引入跨部门桥接模块的无关依赖。

本模块同时保留旧模块第 212、213 条对调解书与解除婚姻关系裁判的判定顺序；关于第 212 条
调解书是否落入第 216 条六个月期间的文本留白与体系类推分歧，另见
`CnLaw.Semantics.Procedural.CivilProcedurePart2.TrialSupervision`，本入口不扩张旧模块的适用口径。
-/

namespace CnLaw.Semantics.CivilRetrialExactPeriod

open CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Interpretation
open CnLaw.TimePeriod
open CnLaw.Semantics.CivilRetrialWindow

/-- 纯日期合法性辅助：检查可选公历日均为合法 `Ymd`。 -/
@[legal_auxiliary "纯日期合法性辅助：检查可选公历日均为合法 Ymd，不构成独立法律判断。"]
def retrialExactOptionYmdValid : Option Ymd → Bool
  | none => true
  | some d => d.valid

/-- 纯公历期限计算辅助：将公历起算日、节假日历与申请日期转为旧日序模块所需的日序跨度与顺延天数；
日期合法性检查后，解除婚姻关系裁判与调解书未具法定缺陷先短路判定，不查询节假日历；
实际法律后果由 `retrialApplicationExactModel` 绑定判定。 -/
@[legal_auxiliary "纯公历期限计算辅助：将公历起算日、节假日历与申请日期转为旧日序模块所需的日序跨度与顺延天数，不构成独立法律判断。"]
def retrialApplicationExactInput
    (sched : DaySchedule)
    (instrumentKind : EffectiveInstrumentKind)
    (mediationViolatedVoluntariness mediationContentViolatedLaw : Bool)
    (specialGround : Option SpecialKnowledgeGround)
    (effectiveDay knowledgeDay applicationDay : Option Ymd)
    (holidayPolicy : HolidayPolicy := .rolloverToNextWorkday) :
    TimeOutcome RetrialApplicationInput :=
  if !retrialExactOptionYmdValid effectiveDay ||
      !retrialExactOptionYmdValid knowledgeDay ||
      !retrialExactOptionYmdValid applicationDay then
    .unknown .invalidDate
  else if (match instrumentKind with
      | .divorceJudgmentOrMediation => true
      | .mediationStatement =>
        !mediationViolatedVoluntariness && !mediationContentViolatedLaw
      | .judgmentOrRuling => false) then
    .determined {
      instrumentKind, mediationViolatedVoluntariness, mediationContentViolatedLaw,
      specialGround,
      effectiveDay := effectiveDay.map Ymd.toOrdinal,
      knowledgeDay := knowledgeDay.map Ymd.toOrdinal,
      applicationDay := applicationDay.map Ymd.toOrdinal,
      sixMonthDays := 0
    }
  else
    let startYmd? := match specialGround with
      | none => effectiveDay
      | some _ => knowledgeDay
    match startYmd? with
    | none =>
      .determined {
        instrumentKind, mediationViolatedVoluntariness, mediationContentViolatedLaw,
        specialGround,
        effectiveDay := effectiveDay.map Ymd.toOrdinal,
        knowledgeDay := knowledgeDay.map Ymd.toOrdinal,
        applicationDay := applicationDay.map Ymd.toOrdinal,
        sixMonthDays := 0
      }
    | some s =>
      match computePeriodEnd s (.months 6) .excludeStartDay .noRollover sched with
      | .unknown r => .unknown r
      | .determined rawEnd =>
        match computePeriodEnd s (.months 6) .excludeStartDay holidayPolicy sched with
        | .unknown r => .unknown r
        | .determined finalEnd =>
          .determined {
            instrumentKind, mediationViolatedVoluntariness, mediationContentViolatedLaw,
            specialGround,
            effectiveDay := effectiveDay.map Ymd.toOrdinal,
            knowledgeDay := knowledgeDay.map Ymd.toOrdinal,
            applicationDay := applicationDay.map Ymd.toOrdinal,
            sixMonthDays := rawEnd.toOrdinal - s.toOrdinal,
            holidayExtensionDays := finalEnd.toOrdinal - rawEnd.toOrdinal
          }

/-- 纯公历期限计算辅助：三个月基础末日加院长批准延长天数后，按第八十五条第三款查历顺延，
得到批准延长后的实际审查届满日。`retrialReviewExactModel` 直接调用本函数。 -/
@[legal_auxiliary "纯公历期限计算辅助：三个月基础末日加院长批准延长天数后按节假日政策查历顺延，不构成独立法律判断。"]
def retrialReviewExactDeadline
    (sched : DaySchedule)
    (receiptDay : Option Ymd)
    (presidentApprovedExtensionDays : Nat := 0)
    (holidayPolicy : HolidayPolicy := .rolloverToNextWorkday) : TimeOutcome Ymd :=
  match receiptDay with
  | none => .unknown .invalidDate
  | some r =>
    match computePeriodEnd r (.months 3) .excludeStartDay .noRollover sched with
    | .unknown reason => .unknown reason
    | .determined rawEnd =>
      match rawEnd.addDays? presidentApprovedExtensionDays with
      | none => .unknown .invalidDate
      | some extendedEnd =>
        match holidayPolicy with
        | .noRollover => .determined extendedEnd
        | .rolloverToNextWorkday => adjustForHoliday sched extendedEnd

/-- 2000-01-01 至 2045-12-31 的纯工作日/周末分类夹具（无节假日覆盖，仅用于回归算例）。 -/
@[legal_auxiliary "纯回归计算夹具：2000-2045 工作日/周末分类，无节假日政策判断。"]
def retrialWeekdayReplaySchedule : RangeSchedule where
  rangeStart := ⟨2000, 1, 1⟩
  rangeEnd := ⟨2045, 12, 31⟩
  statutoryHolidays := []
  workingWeekends := []
  weekendsAreHolidays := true

/-- 2024 年 5 月节假日回归夹具：五一假期 2024-05-01 至 05-05，05-11 调休上班。 -/
@[legal_auxiliary "纯回归计算夹具：2024 年 5 月五一假期与调休日历，仅用于回归算例，不构成独立法律判断。"]
def retrialMay2024ReplaySchedule : RangeSchedule where
  rangeStart := ⟨2024, 5, 1⟩
  rangeEnd := ⟨2024, 5, 31⟩
  statutoryHolidays := [⟨2024, 5, 1⟩, ⟨2024, 5, 2⟩, ⟨2024, 5, 3⟩, ⟨2024, 5, 4⟩, ⟨2024, 5, 5⟩]
  workingWeekends := [⟨2024, 5, 11⟩]
  weekendsAreHolidays := true

/-- 2024 年 5 月节假日缺失 5 月 1 日的回归夹具：用于验证延长后末日缺历保持未知。 -/
@[legal_auxiliary "纯回归计算夹具：2024 年 5 月 2 日起的五一假期，不含 5 月 1 日，仅用于缺历未知算例。"]
def retrialMay2024MissingMay1ReplaySchedule : RangeSchedule where
  rangeStart := ⟨2024, 5, 2⟩
  rangeEnd := ⟨2024, 5, 31⟩
  statutoryHolidays := [⟨2024, 5, 2⟩, ⟨2024, 5, 3⟩, ⟨2024, 5, 4⟩, ⟨2024, 5, 5⟩]
  workingWeekends := [⟨2024, 5, 11⟩]
  weekendsAreHolidays := true

/-- 第 212、213、215、216 条再审申请精确期限事实：所有日期均为可选公历日，缺失时保持未知。 -/
@[legal_model] structure RetrialApplicationExactFacts where
  instrumentKind : EffectiveInstrumentKind
  mediationViolatedVoluntariness : Bool
  mediationContentViolatedLaw : Bool
  specialGround : Option SpecialKnowledgeGround
  effectiveDate : Option Ymd
  knowledgeDate : Option Ymd
  applicationDate : Option Ymd
  holidayPolicy : HolidayPolicy := .rolloverToNextWorkday
  deriving DecidableEq, Repr

/-- 第 212、213、216 条再审申请期限精确模型：由公历六个月跨度与第 85 条第 3 款顺延判定是否在期内。 -/
@[legal_model] def retrialApplicationExactModel :
    LegalModel (DaySchedule → RetrialApplicationExactFacts →
      TimeOutcome (Option RetrialApplicationStatus)) :=
  LegalModel.literal
    (.inEdition ⟨"cn_09_003", "2024-01-01"⟩ (.ordinary 216) "1"
      "当事人申请再审，应当在判决、裁定发生法律效力后六个月内提出；有本法第二百一十一条第一项、第三项、第十二项、第十三项规定情形的，自知道或者应当知道之日起六个月内提出。")
    "在已核实的裁判类型、特殊事由、生效/知悉/申请日期及法定休假日历下，按公历六个月跨度与第八十五条第三款末日顺延规则，判定再审申请是否在法定期间内提出；解除婚姻关系裁判仍绝对禁止申请再审，调解书欠缺法定缺陷仍不符合再审要件。"
    "本入口不使用固定日数近似：六个月公历跨度由 `TimePeriod` 精确计算，休假日历缺失时保持未知。关于第 212 条调解书是否适用第 216 条六个月期间，沿用旧模块口径，不在本入口新增文义扩张。"
    (fun sched f =>
      match retrialApplicationExactInput sched f.instrumentKind
          f.mediationViolatedVoluntariness f.mediationContentViolatedLaw
          f.specialGround f.effectiveDate f.knowledgeDate f.applicationDate
          f.holidayPolicy with
      | .determined inp => .determined (evalRetrialApplication inp)
      | .unknown reason => .unknown reason)
    (methods := [.literal, .systematic])
    (externalFacts := ["裁判类型、特殊事由项号、生效日期、知道或应当知道日期、申请日期",
      "适用的法定休假日历（含调休工作日）"])

/-- 第 215 条再审审查精确事实：所有日期均为可选公历日，批准延长天数独立于期间末日顺延。 -/
@[legal_model] structure RetrialReviewExactFacts where
  receiptDate : Option Ymd
  decisionDate : Option Ymd
  presidentApprovedExtensionDays : Nat := 0
  holidayPolicy : HolidayPolicy := .rolloverToNextWorkday
  deriving DecidableEq, Repr

/-- 第 215 条三个月再审审查期限精确模型：纳入第 85 条第 3 款法定休假日顺延，并在院长批准
延长后的实际末日再次查历顺延。 -/
@[legal_model] def retrialReviewExactModel :
    LegalModel (DaySchedule → RetrialReviewExactFacts →
      TimeOutcome (Option RetrialReviewStatus)) :=
  LegalModel.literal
    (.inEdition ⟨"cn_09_003", "2024-01-01"⟩ (.ordinary 215) "1-2"
      "人民法院应当自收到再审申请书之日起三个月内审查，符合本法规定的，裁定再审；不符合本法规定的，裁定驳回申请。有特殊情况需要延长的，由本院院长批准。\n因当事人申请裁定再审的案件由中级人民法院以上的人民法院审理，但当事人依照本法第二百一十条的规定选择向基层人民法院申请再审的除外。最高人民法院、高级人民法院裁定再审的案件，由本院再审或者交其他人民法院再审，也可以交原审人民法院再审。")
    "在已核实的收案日、裁定日、院长批准延长天数及法定休假日历下，按公历三个月跨度加院长批准延长天数后的实际末日，并按第八十五条第三款末日顺延规则，判定再审审查是否在法定审查期限内。"
    "本入口不使用固定日数近似：三个月公历跨度由 `TimePeriod` 精确计算；批准延长天数由院长批准事实独立给出，延长后的实际末日仍按第八十五条第三款查历顺延，不与院长批准延长混同。"
    (fun sched f =>
      if !retrialExactOptionYmdValid f.receiptDate ||
          !retrialExactOptionYmdValid f.decisionDate then
        .unknown .invalidDate
      else
        match f.receiptDate, f.decisionDate with
        | none, _ => .determined none
        | _, none => .determined none
        | some r, some d =>
          match retrialReviewExactDeadline sched (some r)
              f.presidentApprovedExtensionDays f.holidayPolicy with
          | .unknown reason => .unknown reason
          | .determined deadline =>
            if d.toOrdinal ≤ r.toOrdinal then
              .determined (some .excludedStartOrPrior)
            else if d.toOrdinal ≤ deadline.toOrdinal then
              .determined (some .withinReviewPeriod)
            else
              .determined (some .overdueReviewPeriod))
    (methods := [.literal, .systematic])
    (externalFacts := ["收到再审申请书日期、再审或驳回裁定日期、院长批准延长天数",
      "适用的法定休假日历（含调休工作日）"])

/-- 精确再审申请入口与其适配器的定义一致性。 -/
theorem retrialApplicationExactModel_adapter (sched : DaySchedule)
    (f : RetrialApplicationExactFacts) :
    retrialApplicationExactModel.expected sched f =
      (match retrialApplicationExactInput sched f.instrumentKind
          f.mediationViolatedVoluntariness f.mediationContentViolatedLaw
          f.specialGround f.effectiveDate f.knowledgeDate f.applicationDate
          f.holidayPolicy with
       | .determined inp => .determined (evalRetrialApplication inp)
       | .unknown reason => .unknown reason) := by
  simp [retrialApplicationExactModel, LegalModel.literal]

/-- 精确再审审查入口与其适配器的定义一致性。 -/
theorem retrialReviewExactModel_adapter (sched : DaySchedule)
    (f : RetrialReviewExactFacts) :
    retrialReviewExactModel.expected sched f =
      (if !retrialExactOptionYmdValid f.receiptDate ||
          !retrialExactOptionYmdValid f.decisionDate then
        .unknown .invalidDate
      else
        match f.receiptDate, f.decisionDate with
        | none, _ => .determined none
        | _, none => .determined none
        | some r, some d =>
          match retrialReviewExactDeadline sched (some r)
              f.presidentApprovedExtensionDays f.holidayPolicy with
          | .unknown reason => .unknown reason
          | .determined deadline =>
            if d.toOrdinal ≤ r.toOrdinal then
              .determined (some .excludedStartOrPrior)
            else if d.toOrdinal ≤ deadline.toOrdinal then
              .determined (some .withinReviewPeriod)
            else
              .determined (some .overdueReviewPeriod)) := by
  simp [retrialReviewExactModel, LegalModel.literal]

/-- 非法公历日期证明：再审申请精确入口的任一已提供日期无效时返回 `.unknown .invalidDate`。 -/
theorem retrialApplicationExactModel_invalid_date
    {sched : DaySchedule} {f : RetrialApplicationExactFacts} {d : Ymd}
    (h : f.effectiveDate = some d ∨ f.knowledgeDate = some d ∨ f.applicationDate = some d)
    (hinvalid : d.valid = false) :
    retrialApplicationExactModel.expected sched f = .unknown .invalidDate := by
  rcases h with h | h | h <;>
    simp [retrialApplicationExactModel, LegalModel.literal, retrialApplicationExactInput,
      retrialExactOptionYmdValid, h, hinvalid]

/-- 非法公历日期证明：再审审查精确入口的任一已提供日期无效时返回 `.unknown .invalidDate`。 -/
theorem retrialReviewExactModel_invalid_date
    {sched : DaySchedule} {f : RetrialReviewExactFacts} {d : Ymd}
    (h : f.receiptDate = some d ∨ f.decisionDate = some d)
    (hinvalid : d.valid = false) :
    retrialReviewExactModel.expected sched f = .unknown .invalidDate := by
  rcases h with h | h <;>
    simp [retrialReviewExactModel, LegalModel.literal, retrialExactOptionYmdValid, h, hinvalid]

/-- 解除婚姻关系裁判短路证明：三个日期均合法时，无论起算日是否存在、节假日历是否覆盖，
再审申请精确入口均直接返回 `.barredByArt213`，不查询六个月期限日历。 -/
theorem retrialApplicationExactModel_divorce_short_circuit
    {sched : DaySchedule} {f : RetrialApplicationExactFacts}
    (hkind : f.instrumentKind = .divorceJudgmentOrMediation)
    (hvalid : retrialExactOptionYmdValid f.effectiveDate = true ∧
      retrialExactOptionYmdValid f.knowledgeDate = true ∧
      retrialExactOptionYmdValid f.applicationDate = true) :
    retrialApplicationExactModel.expected sched f =
      .determined (some .barredByArt213) := by
  simp [retrialApplicationExactModel, LegalModel.literal, retrialApplicationExactInput,
    evalRetrialApplication, hkind, hvalid.1, hvalid.2.1, hvalid.2.2]

/-- 调解书未具法定缺陷短路证明：三个日期均合法且调解未违反自愿原则、内容未违反法律时，
再审申请精确入口直接返回 `.mediationGroundNotMet`，不查询六个月期限日历。 -/
theorem retrialApplicationExactModel_mediation_short_circuit
    {sched : DaySchedule} {f : RetrialApplicationExactFacts}
    (hkind : f.instrumentKind = .mediationStatement)
    (hvol : f.mediationViolatedVoluntariness = false)
    (hlaw : f.mediationContentViolatedLaw = false)
    (hvalid : retrialExactOptionYmdValid f.effectiveDate = true ∧
      retrialExactOptionYmdValid f.knowledgeDate = true ∧
      retrialExactOptionYmdValid f.applicationDate = true) :
    retrialApplicationExactModel.expected sched f =
      .determined (some .mediationGroundNotMet) := by
  simp [retrialApplicationExactModel, LegalModel.literal, retrialApplicationExactInput,
    evalRetrialApplication, hkind, hvol, hlaw, hvalid.1, hvalid.2.1, hvalid.2.2]

/-- 第 216 条六个月公历跨度与期限一致性全称定理：当起算日 `s` 与节假日历可用时，适配器
算出的 `sixMonthDays` 联合 `holidayExtensionDays` 恰等于调整后届满日。 -/
theorem retrialApplicationExactModel_six_month_sound
    {sched : DaySchedule} {f : RetrialApplicationExactFacts}
    {s rawEnd finalEnd : Ymd} {inp : RetrialApplicationInput}
    (hs : (match f.specialGround with
      | none => f.effectiveDate
      | some _ => f.knowledgeDate) = some s)
    (hshort : (match f.instrumentKind with
      | .divorceJudgmentOrMediation => true
      | .mediationStatement =>
        !f.mediationViolatedVoluntariness && !f.mediationContentViolatedLaw
      | .judgmentOrRuling => false) = false)
    (hraw : computePeriodEnd s (.months 6) .excludeStartDay .noRollover sched = .determined rawEnd)
    (hfin : computePeriodEnd s (.months 6) .excludeStartDay f.holidayPolicy sched = .determined finalEnd)
    (hadapt : retrialApplicationExactInput sched f.instrumentKind
      f.mediationViolatedVoluntariness f.mediationContentViolatedLaw
      f.specialGround f.effectiveDate f.knowledgeDate f.applicationDate
      f.holidayPolicy = .determined inp) :
    s.toOrdinal + inp.sixMonthDays + inp.holidayExtensionDays = finalEnd.toOrdinal ∧
    retrialApplicationExactModel.expected sched f = .determined (evalRetrialApplication inp) := by
  have hmodel : retrialApplicationExactModel.expected sched f =
      .determined (evalRetrialApplication inp) := by
    simp [retrialApplicationExactModel, LegalModel.literal, hadapt]
  unfold retrialApplicationExactInput at hadapt
  split at hadapt
  · cases hadapt
  · simp only [hshort, Bool.false_eq_true, ↓reduceIte] at hadapt
    rw [hs] at hadapt
    simp only [hraw, hfin, TimeOutcome.determined.injEq] at hadapt
    subst hadapt
    dsimp only
    have hraw_gt : s.toOrdinal < rawEnd.toOrdinal := computePeriodEnd_excludeStart_gt hraw
    have hraw_eq : computeRawPeriodEnd s (.months 6) .excludeStartDay sched =
        .determined rawEnd := by
      unfold computePeriodEnd at hraw
      cases h : computeRawPeriodEnd s (.months 6) .excludeStartDay sched with
      | unknown _ => simp [h] at hraw
      | determined r0 =>
        simp only [h, TimeOutcome.determined.injEq] at hraw
        subst hraw
        rfl
    have hfin_ge : rawEnd.toOrdinal ≤ finalEnd.toOrdinal := by
      cases hp : f.holidayPolicy with
      | noRollover =>
        have hfin' : (TimeOutcome.determined rawEnd : TimeOutcome Ymd) =
            TimeOutcome.determined finalEnd := by
          simpa [computePeriodEnd, hraw_eq, hp] using hfin
        have heq : rawEnd = finalEnd := by simpa using hfin'
        rw [heq]
        exact Nat.le_refl _
      | rolloverToNextWorkday =>
        have hroll : adjustForHoliday sched rawEnd = .determined finalEnd := by
          simpa [computePeriodEnd, hraw_eq, hp] using hfin
        exact (adjustForHoliday_sound hroll).2.2.2.1
    exact ⟨by omega, hmodel⟩

/-- 第 215 条与第 85 条第 3 款期限一致性全称定理：当收案日、裁定日合法且三个月基础末日加
院长批准延长天数后的实际届满日已由 `retrialReviewExactDeadline` 结合节假日历确定时，精确审查
模型按裁定日与该延长并顺延后的实际届满日的关系给出在期内、逾期或始日不计入结论。 -/
theorem retrialReviewExactModel_three_month_sound
    {sched : DaySchedule} {f : RetrialReviewExactFacts}
    {r d deadline : Ymd}
    (hr : f.receiptDate = some r)
    (hd : f.decisionDate = some d)
    (hvr : r.valid = true)
    (hvd : d.valid = true)
    (hdeadline : retrialReviewExactDeadline sched (some r)
      f.presidentApprovedExtensionDays f.holidayPolicy = .determined deadline) :
    retrialReviewExactModel.expected sched f =
      .determined
        (if d.toOrdinal ≤ r.toOrdinal then some .excludedStartOrPrior
         else if d.toOrdinal ≤ deadline.toOrdinal then some .withinReviewPeriod
         else some .overdueReviewPeriod) := by
  by_cases h1 : d.toOrdinal ≤ r.toOrdinal
  · simp [retrialReviewExactModel, LegalModel.literal, retrialExactOptionYmdValid,
      hr, hd, hvr, hvd, hdeadline, h1]
  · by_cases h2 : d.toOrdinal ≤ deadline.toOrdinal
    · simp [retrialReviewExactModel, LegalModel.literal, retrialExactOptionYmdValid,
        hr, hd, hvr, hvd, hdeadline, h1, h2]
    · simp [retrialReviewExactModel, LegalModel.literal, retrialExactOptionYmdValid,
        hr, hd, hvr, hvd, hdeadline, h1, h2]

/-- 第 215 条三个月精确跨度的双向分歧见证：收案日 `2023-01-31` 对应 89 日（`2023-04-30`
届满，`2023-05-01` 已逾期），收案日 `2023-07-01` 对应 92 日（`2023-10-01` 届满）。两者分别
短于与长于固定日数近似。两例均显式采用 `.noRollover` 与纯周末分类夹具，仅用于展示固定 90 日
近似与公历月跨度的差异；按 2023 年官方放假安排，两末日分别落在五一、国庆假期，实际应顺延至
`2023-05-04` 与 `2023-10-07`，本见证不主张顺延策略下的结论。 -/
theorem retrialReviewExactModel_three_month_divergence :
    let sched := retrialWeekdayReplaySchedule.classify
    let result (f : RetrialReviewExactFacts) : Option RetrialReviewStatus :=
      match retrialReviewExactModel.expected sched f with
      | .determined status => status
      | .unknown _ => none
    result
      { receiptDate := some ⟨2023, 1, 31⟩
      , decisionDate := some ⟨2023, 4, 30⟩
      , presidentApprovedExtensionDays := 0
      , holidayPolicy := .noRollover } = some .withinReviewPeriod ∧
    result
      { receiptDate := some ⟨2023, 1, 31⟩
      , decisionDate := some ⟨2023, 5, 1⟩
      , presidentApprovedExtensionDays := 0
      , holidayPolicy := .noRollover } = some .overdueReviewPeriod ∧
    result
      { receiptDate := some ⟨2023, 7, 1⟩
      , decisionDate := some ⟨2023, 10, 1⟩
      , presidentApprovedExtensionDays := 0
      , holidayPolicy := .noRollover } = some .withinReviewPeriod := by
  simp only [retrialReviewExactModel_adapter]
  decide

/-- 第 215 条 + 第 85 条第 3 款批准延长后末日顺延见证：`2024-01-30` 收案，批准延长 1 日，
基础三个月末日 `2024-04-30`，延长后 `2024-05-01` 逢五一假期顺延至 `2024-05-06`：
当日裁定在期内、次日逾期；节假日历缺少 `2024-05-01` 时保持未知。 -/
theorem retrialReviewExactModel_extension_rollover :
    let sched := retrialMay2024ReplaySchedule.classify
    let result (f : RetrialReviewExactFacts) : TimeOutcome (Option RetrialReviewStatus) :=
      retrialReviewExactModel.expected sched f
    result
      { receiptDate := some ⟨2024, 1, 30⟩
      , decisionDate := some ⟨2024, 5, 6⟩
      , presidentApprovedExtensionDays := 1
      , holidayPolicy := .rolloverToNextWorkday } =
      .determined (some .withinReviewPeriod) ∧
    result
      { receiptDate := some ⟨2024, 1, 30⟩
      , decisionDate := some ⟨2024, 5, 7⟩
      , presidentApprovedExtensionDays := 1
      , holidayPolicy := .rolloverToNextWorkday } =
      .determined (some .overdueReviewPeriod) ∧
    (let missing := retrialMay2024MissingMay1ReplaySchedule.classify
     retrialReviewExactModel.expected missing
       { receiptDate := some ⟨2024, 1, 30⟩
       , decisionDate := some ⟨2024, 5, 6⟩
       , presidentApprovedExtensionDays := 1
       , holidayPolicy := .rolloverToNextWorkday } =
       .unknown .missingHolidayData) := by
  simp only [retrialReviewExactModel_adapter]
  decide

/-- 第 215 条 + 第 85 条第 3 款延长与顺延顺序见证：`2024-02-01` 收案、批准延长 5 日，
三个月基础末日 `2024-05-01` 逢五一假期；先加批准延长天数至 `2024-05-06`（工作日）再查历，
故 `2024-05-06` 在期内、`2024-05-11` 逾期（错误地先顺延基础末日再加 5 日会得到 `2024-05-11`）。 -/
theorem retrialReviewExactModel_extension_order :
    let sched := retrialMay2024ReplaySchedule.classify
    let result (f : RetrialReviewExactFacts) : TimeOutcome (Option RetrialReviewStatus) :=
      retrialReviewExactModel.expected sched f
    result
      { receiptDate := some ⟨2024, 2, 1⟩
      , decisionDate := some ⟨2024, 5, 6⟩
      , presidentApprovedExtensionDays := 5
      , holidayPolicy := .rolloverToNextWorkday } =
      .determined (some .withinReviewPeriod) ∧
    result
      { receiptDate := some ⟨2024, 2, 1⟩
      , decisionDate := some ⟨2024, 5, 11⟩
      , presidentApprovedExtensionDays := 5
      , holidayPolicy := .rolloverToNextWorkday } =
      .determined (some .overdueReviewPeriod) := by
  simp only [retrialReviewExactModel_adapter]
  decide

/-- 纯算例：三个月公历跨度分别为 89 日与 92 日。 -/
@[legal_auxiliary "纯公历跨度算例：核对 2023-01-31 起三个月为 89 日、2023-07-01 起三个月为 92 日。"]
theorem retrialReviewExactDeadline_three_month_spans :
    let sched := retrialWeekdayReplaySchedule.classify
    (match retrialReviewExactDeadline sched (some ⟨2023, 1, 31⟩) 0 .noRollover with
      | .determined endYmd =>
        endYmd.toOrdinal - (⟨2023, 1, 31⟩ : Ymd).toOrdinal == 89
      | .unknown _ => false) = true ∧
    (match retrialReviewExactDeadline sched (some ⟨2023, 7, 1⟩) 0 .noRollover with
      | .determined endYmd =>
        endYmd.toOrdinal - (⟨2023, 7, 1⟩ : Ymd).toOrdinal == 92
      | .unknown _ => false) = true := by
  decide

/-- 第 216 条 + 第 85 条第 3 款 2024 年五一假期顺延见证：`2023-11-01` 起算六个月落于
`2024-05-01`，按国办发明电〔2023〕7号顺延至 `2024-05-06`，当日申请及时、次日逾期。 -/
theorem retrialApplicationExactModel_may2024_rollover :
    let sched := retrialMay2024ReplaySchedule.classify
    let result (f : RetrialApplicationExactFacts) : Option RetrialApplicationStatus :=
      match retrialApplicationExactModel.expected sched f with
      | .determined status => status
      | .unknown _ => none
    result
      { instrumentKind := .judgmentOrRuling
      , mediationViolatedVoluntariness := false, mediationContentViolatedLaw := false
      , specialGround := none, effectiveDate := some ⟨2023, 11, 1⟩
      , knowledgeDate := none, applicationDate := some ⟨2024, 5, 6⟩
      , holidayPolicy := .rolloverToNextWorkday } = some .timely ∧
    result
      { instrumentKind := .judgmentOrRuling
      , mediationViolatedVoluntariness := false, mediationContentViolatedLaw := false
      , specialGround := none, effectiveDate := some ⟨2023, 11, 1⟩
      , knowledgeDate := none, applicationDate := some ⟨2024, 5, 7⟩
      , holidayPolicy := .rolloverToNextWorkday } = some .expired := by
  simp only [retrialApplicationExactModel_adapter]
  decide

end CnLaw.Semantics.CivilRetrialExactPeriod
