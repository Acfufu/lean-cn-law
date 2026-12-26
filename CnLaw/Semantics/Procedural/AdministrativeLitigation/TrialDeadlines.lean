import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod
import CnLaw.Semantics.Procedural.AdministrativeLitigation.SummaryTrack

/-!
# 《行政诉讼法》第 81、83、88 条：三种审限的起算点、公历期限与延长门禁

《中华人民共和国行政诉讼法》（2017-06-27 修正公布，2017-07-01 施行，全国法源 `cn_09_002`）。
官方文本对照：https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html

- 第 81 条：第一审判决应当在**立案之日**起**六个月**内作出；有特殊情况需要延长的，由**高级人民法院批准**，
  高级人民法院审理第一审案件需要延长的，由**最高人民法院批准**。
- 第 83 条：适用简易程序审理的行政案件，由审判员一人独任审理，并应当在**立案之日**起**四十五日**内审结。
- 第 88 条：上诉案件应当在**收到上诉状之日**起**三个月**内作出终审判决；有特殊情况需要延长的，
  由**高级人民法院批准**，高级人民法院审理上诉案件需要延长的，由**最高人民法院批准**。

本模块复用 `CnLaw.Kernel.TimePeriod` 精确公历运算并显式衔接 `SummaryTrack`（第 83 条独任与 45 日基础规则），核验：

1. 三种互斥程序类型（普通一审、简易一审、二审上诉）的起算点与精确公历审限（6 个月、45 日、3 个月）；
2. 同一起算日下精确公历顺序恒满足 45 日 < 3 个月 < 6 个月，而一审与二审同日届满取决于公历月跨度（如 89 日或 92 日），并非固定相隔 90 日；
3. 延长入口将条文可延长性（第 81、88 条可延，第 83 条无延长条款）与上级法院实际批准事实（`FactStatus`）拆分为独立前置条件：简易程序及未获批准的正延长期均在计算入口返回 `none`；在已获合法批准的前提下，条文自身未设延长次数或总时长上限。

边界：不判断个案是否构成「有特殊情况」、高级或最高人民法院是否实际批准，也不涵盖第 101 条转致《民事诉讼法》的节假日顺延与审限扣除事项。
-/

namespace CnLaw.Semantics.AdministrativeLitigation.TrialDeadlines

open CnLaw CnLaw.Interpretation CnLaw.Organization CnLaw.TimePeriod

/-- 审级与程序类型：普通程序第一审、简易程序第一审与第二审上诉三者互斥。 -/
@[legal_model, legal_non_action] inductive TrialTrack where
  /-- 普通程序第一审（第 81 条：立案之日起六个月） -/
  | firstInstanceOrdinary
  /-- 简易程序第一审（第 83 条：立案之日起四十五日） -/
  | firstInstanceSummary
  /-- 第二审上诉案件（第 88 条：收到上诉状之日起三个月） -/
  | secondInstanceAppeal
  deriving Repr, DecidableEq

@[legal_model] def trackOrdinaryScope : LegalModel (List TrialTrack) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 81) "1"
    "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。").literalModel
    "第 81 条规定普通程序第一审判决审限。"
    "将普通程序第一审构造子绑定至第 81 条原文。"
    [.firstInstanceOrdinary]

@[legal_model] def trackOrdinaryMapping : LegalModel.EnumerationMapping trackOrdinaryScope :=
  { entries := [("第一审判决", [.firstInstanceOrdinary])] }

@[legal_model] def trackSummaryScope : LegalModel (List TrialTrack) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 83) "1"
    "适用简易程序审理的行政案件，由审判员一人独任审理，并应当在立案之日起四十五日内审结。").literalModel
    "第 83 条规定简易程序第一审审限。"
    "将简易程序第一审构造子绑定至第 83 条原文。"
    [.firstInstanceSummary]

@[legal_model] def trackSummaryMapping : LegalModel.EnumerationMapping trackSummaryScope :=
  { entries := [("适用简易程序审理的行政案件", [.firstInstanceSummary])] }

@[legal_model] def trackAppealScope : LegalModel (List TrialTrack) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 88) "1"
    "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。").literalModel
    "第 88 条规定第二审上诉案件审限。"
    "将第二审上诉构造子绑定至第 88 条原文。"
    [.secondInstanceAppeal]

@[legal_model] def trackAppealMapping : LegalModel.EnumerationMapping trackAppealScope :=
  { entries := [("上诉案件", [.secondInstanceAppeal])] }

/-- 审限起算日：普通一审与简易一审为立案之日，二审上诉为收到上诉状之日。 -/
@[legal_model] def startDate (t : TrialTrack) (filedDate appealReceivedDate : Ymd) : Ymd :=
  match t with
  | .firstInstanceOrdinary | .firstInstanceSummary => filedDate
  | .secondInstanceAppeal => appealReceivedDate

@[legal_model] def startDateModel : LegalModel (TrialTrack → Ymd → Ymd → Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 81, "1"⟩,
       "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 83, "1"⟩,
         "适用简易程序审理的行政案件，由审判员一人独任审理，并应当在立案之日起四十五日内审结。"⟩,
         .relatedProvision, "简易程序自立案之日起算。"⟩,
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 88, "1"⟩,
         "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"⟩,
         .relatedProvision, "二审上诉案件自收到上诉状之日起算。"⟩]
     conclusion := "普通一审与简易一审以立案之日为起算日，二审上诉以收到上诉状之日为起算日。"
     scopeNote := "仅选取各类程序的法定起算事件日期。"
     externalFacts := ["程序类型、立案之日、收到上诉状之日。"] },
   startDate⟩

/-- 法定基础审限规格：普通一审六个月、简易一审四十五日、二审上诉三个月。 -/
@[legal_model] def statutoryDuration (t : TrialTrack) : PeriodSpec :=
  match t with
  | .firstInstanceOrdinary => .months 6
  | .firstInstanceSummary => .days 45
  | .secondInstanceAppeal => .months 3

@[legal_model] def statutoryDurationModel : LegalModel (TrialTrack → PeriodSpec) :=
  ⟨{ source := ⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 81, "1"⟩,
       "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 83, "1"⟩,
         "适用简易程序审理的行政案件，由审判员一人独任审理，并应当在立案之日起四十五日内审结。"⟩,
         .relatedProvision, "简易程序审限为四十五日。"⟩,
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 88, "1"⟩,
         "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"⟩,
         .relatedProvision, "二审上诉案件审限为三个月。"⟩]
     conclusion := "普通一审为六个月、简易一审为四十五日、二审上诉为三个月。"
     scopeNote := "仅表达三类程序的法定基础期间规格，不含经批准延长与扣除。"
     externalFacts := ["程序类型。"] },
   statutoryDuration⟩

/-- 精确公历法定审限届满日（起算日非法时返回 `none`；月按公历对日计算并在月末截齐）。 -/
@[legal_model] def statutoryDeadline? (t : TrialTrack) (filedDate appealReceivedDate : Ymd) :
    Option Ymd :=
  match t with
  | .firstInstanceOrdinary => filedDate.addMonthsClamped? 6
  | .firstInstanceSummary => filedDate.addDays? 45
  | .secondInstanceAppeal => appealReceivedDate.addMonthsClamped? 3

@[legal_model] def deadlineModel : LegalModel (TrialTrack → Ymd → Ymd → Option Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 81, "1"⟩,
       "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 83, "1"⟩,
         "适用简易程序审理的行政案件，由审判员一人独任审理，并应当在立案之日起四十五日内审结。"⟩,
         .relatedProvision, "简易程序自立案之日起四十五日内审结，且无延长条款。"⟩,
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 88, "1"⟩,
         "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"⟩,
         .relatedProvision, "二审上诉案件自收到上诉状之日起三个月内作出终审判决。"⟩]
     conclusion := "普通一审自立案之日起六个月、简易一审自立案之日起四十五日、二审上诉自收到上诉状之日起三个月，均按精确公历计算届满日。"
     scopeNote := "核对三类互斥程序的起算日与法定基础公历届满日，不涵盖第 101 条转致民事诉讼法的节假日顺延与审限扣除。"
     externalFacts := ["所适用的程序类型、立案之日（公历日期）、收到上诉状之日（公历日期）。"] },
   statutoryDeadline?⟩

/-- 三类程序的法定审限规格与精确公历届满日展开式。 -/
theorem statutory_deadline_equations (f r : Ymd) :
    statutoryDuration .firstInstanceOrdinary = .months 6 ∧
    statutoryDuration .firstInstanceSummary = .days 45 ∧
    statutoryDuration .secondInstanceAppeal = .months 3 ∧
    statutoryDeadline? .firstInstanceOrdinary f r = f.addMonthsClamped? 6 ∧
    statutoryDeadline? .firstInstanceSummary f r = f.addDays? 45 ∧
    statutoryDeadline? .secondInstanceAppeal f r = r.addMonthsClamped? 3 := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

@[legal_auxiliary "任意有效公历日期加三个月后的序数日至少增加 89 日"]
private theorem addMonthsClamped_three_ge_89 {d d3 : Ymd}
    (h : d.addMonthsClamped? 3 = some d3) :
    d.toOrdinal + 89 ≤ d3.toOrdinal := by
  have ⟨hdv, _⟩ := addMonthsClamped?_valid h
  unfold Ymd.addMonthsClamped? at h
  have hnv : (!d.valid) = false := by simp [hdv]
  simp only [hnv, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at h
  subst h
  simp only [Ymd.valid, decide_eq_true_eq] at hdv
  rcases hdv with ⟨hy, hm1, hm12, hd1, hdm⟩
  have hyear : daysBeforeYear (d.year + 1) = daysBeforeYear d.year + daysInYear d.year :=
    daysBeforeYear_succ d.year hy
  have hm_cases :
      d.month = 1 ∨ d.month = 2 ∨ d.month = 3 ∨ d.month = 4 ∨
      d.month = 5 ∨ d.month = 6 ∨ d.month = 7 ∨ d.month = 8 ∨
      d.month = 9 ∨ d.month = 10 ∨ d.month = 11 ∨ d.month = 12 := by omega
  rcases hm_cases with hm | hm | hm | hm | hm | hm | hm | hm | hm | hm | hm | hm <;>
    simp only [hm, Ymd.toOrdinal, daysBeforeMonth, daysInMonth] at hdm ⊢
  · have hdiv : ((d.year - 1) * 12 + 0 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 0 + 3) % 12 + 1 = 4 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 1 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 1 + 3) % 12 + 1 = 5 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 2 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 2 + 3) % 12 + 1 = 6 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 3 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 3 + 3) % 12 + 1 = 7 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 4 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 4 + 3) % 12 + 1 = 8 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth] <;> omega
  · have hdiv : ((d.year - 1) * 12 + 5 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 5 + 3) % 12 + 1 = 9 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth] <;> omega
  · have hdiv : ((d.year - 1) * 12 + 6 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 6 + 3) % 12 + 1 = 10 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth] <;> omega
  · have hdiv : ((d.year - 1) * 12 + 7 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 7 + 3) % 12 + 1 = 11 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 8 + 3) / 12 + 1 = d.year := by omega
    have hmod : ((d.year - 1) * 12 + 8 + 3) % 12 + 1 = 12 := by omega
    rw [hdiv, hmod]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 9 + 3) / 12 + 1 = d.year + 1 := by omega
    have hmod : ((d.year - 1) * 12 + 9 + 3) % 12 + 1 = 1 := by omega
    rw [hdiv, hmod, hyear]
    by_cases hl : isLeapYear d.year <;> simp_all [daysInMonth, daysInYear] <;> omega
  · have hdiv : ((d.year - 1) * 12 + 10 + 3) / 12 + 1 = d.year + 1 := by omega
    have hmod : ((d.year - 1) * 12 + 10 + 3) % 12 + 1 = 2 := by omega
    rw [hdiv, hmod, hyear]
    by_cases hl1 : isLeapYear d.year <;> by_cases hl2 : isLeapYear (d.year + 1) <;>
      simp_all [daysInMonth, daysInYear, Nat.min_def] <;> split <;> omega
  · have hdiv : ((d.year - 1) * 12 + 11 + 3) / 12 + 1 = d.year + 1 := by omega
    have hmod : ((d.year - 1) * 12 + 11 + 3) % 12 + 1 = 3 := by omega
    rw [hdiv, hmod, hyear]
    by_cases hl1 : isLeapYear d.year <;> by_cases hl2 : isLeapYear (d.year + 1) <;>
      simp_all [daysInMonth, daysInYear] <;> omega

/-- 同一起算日下，对任意有效公历日期，法定届满日严格满足：简易 45 日 < 二审 3 个月 < 一审 6 个月。 -/
theorem lengths_ordered_calendar (d d45 d3m d6m : Ymd)
    (h45 : statutoryDeadline? .firstInstanceSummary d d = some d45)
    (h3m : statutoryDeadline? .secondInstanceAppeal d d = some d3m)
    (h6m : statutoryDeadline? .firstInstanceOrdinary d d = some d6m) :
    d45.toOrdinal < d3m.toOrdinal ∧ d3m.toOrdinal < d6m.toOrdinal := by
  simp only [statutoryDeadline?] at h45 h3m h6m
  have ⟨_, _, hord45⟩ := addDays?_spec h45
  have hge89 := addMonthsClamped_three_ge_89 h3m
  have ⟨hdv, hv3⟩ := addMonthsClamped?_valid h3m
  have ⟨_, hv6⟩ := addMonthsClamped?_valid h6m
  refine ⟨by omega, ?_⟩
  unfold Ymd.addMonthsClamped? at h3m h6m
  have hnv : (!d.valid) = false := by simp [hdv]
  simp only [hnv, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at h3m h6m
  subst h3m h6m
  have hlt : Ymd.lt
      { year := ((d.year - 1) * 12 + (d.month - 1) + 3) / 12 + 1
        month := ((d.year - 1) * 12 + (d.month - 1) + 3) % 12 + 1
        day := d.day.min (daysInMonth (((d.year - 1) * 12 + (d.month - 1) + 3) / 12 + 1)
          (((d.year - 1) * 12 + (d.month - 1) + 3) % 12 + 1)) }
      { year := ((d.year - 1) * 12 + (d.month - 1) + 6) / 12 + 1
        month := ((d.year - 1) * 12 + (d.month - 1) + 6) % 12 + 1
        day := d.day.min (daysInMonth (((d.year - 1) * 12 + (d.month - 1) + 6) / 12 + 1)
          (((d.year - 1) * 12 + (d.month - 1) + 6) % 12 + 1)) } = true := by
    simp only [Ymd.lt, decide_eq_true_eq]
    omega
  exact (toOrdinal_lt_iff hv3 hv6).mpr hlt

/-- 精确公历下，一审六个月与二审三个月同日届满并非固定要求收到上诉状晚于立案 90 日：
2026-03-10 立案与 2026-06-10 收到上诉状相隔 92 日却同于 2026-09-10 届满；
2026-02-10 立案与 2026-05-10 收到上诉状相隔 89 日却同于 2026-08-10 届满；
而 2026-03-10 立案后第 90 日（2026-06-08）收到上诉状的二审届满日为 2026-09-08，并不与 2026-09-10 重合。 -/
theorem calendar_coincidence_not_fixed_90_days :
    let f1 : Ymd := { year := 2026, month := 3, day := 10 }
    let r1 : Ymd := { year := 2026, month := 6, day := 10 }
    let r90 : Ymd := { year := 2026, month := 6, day := 8 }
    let f2 : Ymd := { year := 2026, month := 2, day := 10 }
    let r2 : Ymd := { year := 2026, month := 5, day := 10 }
    statutoryDeadline? .firstInstanceOrdinary f1 r1 = some { year := 2026, month := 9, day := 10 } ∧
    statutoryDeadline? .secondInstanceAppeal f1 r1 = some { year := 2026, month := 9, day := 10 } ∧
    r1.toOrdinal - f1.toOrdinal = 92 ∧
    r90.toOrdinal - f1.toOrdinal = 90 ∧
    statutoryDeadline? .secondInstanceAppeal f1 r90 = some { year := 2026, month := 9, day := 8 } ∧
    statutoryDeadline? .firstInstanceOrdinary f2 r2 = some { year := 2026, month := 8, day := 10 } ∧
    statutoryDeadline? .secondInstanceAppeal f2 r2 = some { year := 2026, month := 8, day := 10 } ∧
    r2.toOrdinal - f2.toOrdinal = 89 := by
  decide

/-- 二审收到上诉状之日变化时，普通一审与简易一审的法定届满日均完全不动；
而二审届满日随收到上诉状之日后移而推进。 -/
theorem appeal_start_does_not_move_first (filedDate r1 r2 : Ymd) :
    statutoryDeadline? .firstInstanceOrdinary filedDate r1 =
      statutoryDeadline? .firstInstanceOrdinary filedDate r2 ∧
    statutoryDeadline? .firstInstanceSummary filedDate r1 =
      statutoryDeadline? .firstInstanceSummary filedDate r2 ∧
    statutoryDeadline? .secondInstanceAppeal filedDate { year := 2026, month := 6, day := 10 } =
      some { year := 2026, month := 9, day := 10 } ∧
    statutoryDeadline? .secondInstanceAppeal filedDate { year := 2026, month := 6, day := 11 } =
      some { year := 2026, month := 9, day := 11 } := by
  exact ⟨rfl, rfl, by simp [statutoryDeadline?]; decide, by simp [statutoryDeadline?]; decide⟩

/-! ## 延长门禁：第 81、88 条经上级法院批准可延，第 83 条无延长条款 -/

/-- 法定条文是否设置延长条款：普通一审（第 81 条）与二审上诉（第 88 条）为真，简易一审（第 83 条）为假。 -/
@[legal_model] def extendable (t : TrialTrack) : Bool :=
  match t with
  | .firstInstanceOrdinary | .secondInstanceAppeal => true
  | .firstInstanceSummary => false

@[legal_model] def extensionModel : LegalModel (TrialTrack → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 81, "1"⟩,
       "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 88, "1"⟩,
         "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"⟩,
         .relatedProvision, "二审同样设有特殊情况经上级法院批准延长的条款。"⟩,
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 83, "1"⟩,
         "适用简易程序审理的行政案件，由审判员一人独任审理，并应当在立案之日起四十五日内审结。"⟩,
         .relatedProvision, "第 83 条未设延长条款；转普通程序另见第 84 条及 SummaryTrack。"⟩]
     conclusion := "普通一审与二审上诉设有经上级法院批准延长的条款；简易程序第 83 条未设延长条款。"
     scopeNote := "只核对条文是否设有延长条款，不判断特殊情况是否成立或批准是否作出。"
     externalFacts := ["所适用的程序类型。"] },
   extendable⟩

/-- 第 83 条简易程序未设延长条款。 -/
theorem summary_not_extendable : extendable .firstInstanceSummary = false := rfl

/-- 第 81 条普通一审与第 88 条二审上诉均设有延长条款。 -/
theorem others_extendable :
    extendable .firstInstanceOrdinary = true ∧ extendable .secondInstanceAppeal = true := by
  decide

/-- 受程序门禁与法院批准事实约束的延长后届满日：
- 延长次数或单次延长日数为 0 时，返回原法定公历届满日；
- 正延长期须同时满足「该程序有法定延长条款（`extendable t = true`）」且「特殊情况及相应上级法院批准已核定成立（`specialCircumstancesApproved = .established`）」，否则返回 `none`。 -/
@[legal_model] def approvedExtendedDeadline?
    (t : TrialTrack) (filedDate appealReceivedDate : Ymd)
    (specialCircumstancesApproved : FactStatus)
    (approvedExtensions extraDaysPerExtension : Nat) : Option Ymd :=
  if approvedExtensions == 0 || extraDaysPerExtension == 0 then
    statutoryDeadline? t filedDate appealReceivedDate
  else if extendable t && specialCircumstancesApproved == .established then
    match statutoryDeadline? t filedDate appealReceivedDate with
    | some base => base.addDays? (approvedExtensions * extraDaysPerExtension)
    | none => none
  else
    none

@[legal_model] def extensionDaysModel :
    LegalModel (TrialTrack → Ymd → Ymd → FactStatus → Nat → Nat → Option Ymd) :=
  ⟨{ source := ⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 81, "1"⟩,
       "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_09_002", "2017-06-27", ArticleId.ordinary 88, "1"⟩,
         "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"⟩,
         .relatedProvision, "二审延长同样须以有特殊情况并经高级人民法院或最高人民法院批准为前提。"⟩]
     conclusion := "正延长期仅在可延长程序且上级法院批准成立时在公历基础届满日上顺延；简易程序或未获批准（含待核）一律拒绝并返回 none。"
     scopeNote := "将条文可延长性、上级法院批准事实与延长日数算术严格分离；不判断个案是否应予批准，亦不处理简易转普通（见第 84 条）。"
     externalFacts := ["程序类型、立案日与收到上诉状日、是否存在特殊情况并经高级/最高人民法院批准、已获批延长次数及每次获批延长日数。"] },
   approvedExtendedDeadline?⟩

/-- 简易程序无延长条款：对任意起算日、任意批准状态以及任意正延长次数与正延长日数，入口均拒绝并返回 `none`；零延长保持原 45 日公历届满日。 -/
theorem summary_has_no_extension (f r : Ymd) (app : FactStatus) (n extra : Nat) :
    extendable .firstInstanceSummary = false ∧
    approvedExtendedDeadline? .firstInstanceSummary f r app 0 extra = f.addDays? 45 ∧
    approvedExtendedDeadline? .firstInstanceSummary f r app n 0 = f.addDays? 45 ∧
    (0 < n → 0 < extra →
      approvedExtendedDeadline? .firstInstanceSummary f r app n extra = none) := by
  refine ⟨rfl, ?_, ?_, ?_⟩
  · simp [approvedExtendedDeadline?, statutoryDeadline?]
  · simp [approvedExtendedDeadline?, statutoryDeadline?]
  · intro hn he
    have hn0 : (n == 0) = false := by simp; omega
    have he0 : (extra == 0) = false := by simp; omega
    simp [approvedExtendedDeadline?, extendable, hn0, he0]

/-- 未获上级法院批准（否定或待核）时，任何程序的正延长期均在入口被拒绝并返回 `none`。 -/
theorem unapproved_extension_rejected (t : TrialTrack) (f r : Ymd) (app : FactStatus)
    (hno : app ≠ .established) (n extra : Nat) (hn : 0 < n) (he : 0 < extra) :
    approvedExtendedDeadline? t f r app n extra = none := by
  have hn0 : (n == 0) = false := by simp; omega
  have he0 : (extra == 0) = false := by simp; omega
  have happ : (app == .established) = false := by
    cases app <;> simp_all
  simp [approvedExtendedDeadline?, hn0, he0, happ]

/-- 获上级法院批准成立时，普通一审与二审上诉的延长后届满日精确等于各自公历基础届满日加 `n * extra` 日，
且各自保持原起算点（一审不受收到上诉状日影响，二审不受立案日影响）。 -/
theorem approved_extension_eq_and_keeps_start (f f' r r' : Ymd) (n extra : Nat) :
    approvedExtendedDeadline? .firstInstanceOrdinary f r .established n extra =
      (f.addMonthsClamped? 6).bind (·.addDays? (n * extra)) ∧
    approvedExtendedDeadline? .secondInstanceAppeal f r .established n extra =
      (r.addMonthsClamped? 3).bind (·.addDays? (n * extra)) ∧
    approvedExtendedDeadline? .firstInstanceOrdinary f r .established n extra =
      approvedExtendedDeadline? .firstInstanceOrdinary f r' .established n extra ∧
    approvedExtendedDeadline? .secondInstanceAppeal f r .established n extra =
      approvedExtendedDeadline? .secondInstanceAppeal f' r .established n extra := by
  have helper : ∀ (d : Ymd) (k : Nat),
      (if n == 0 || extra == 0 then d.addMonthsClamped? k
       else match d.addMonthsClamped? k with
            | some base => base.addDays? (n * extra)
            | none => none) =
      (d.addMonthsClamped? k).bind (·.addDays? (n * extra)) := by
    intro d k
    by_cases hz : (n == 0 || extra == 0) = true
    · simp only [hz, ↓reduceIte]
      have hmul : n * extra = 0 := by
        rcases Bool.or_eq_true _ _ |>.mp hz with h1 | h2 <;> simp_all
      cases hbase : d.addMonthsClamped? k with
      | none => rfl
      | some base =>
        have ⟨_, hvb⟩ := addMonthsClamped?_valid hbase
        simp only [Option.bind_some, hmul, Ymd.addDays?, hvb, ↓reduceIte, Nat.add_zero]
        exact (ofOrdinal?_toOrdinal_eq_some hvb).symm
    · simp only [hz]
      cases d.addMonthsClamped? k <;> rfl
  refine ⟨?_, ?_, ?_, ?_⟩
  · simpa [approvedExtendedDeadline?, statutoryDeadline?, extendable] using helper f 6
  · simpa [approvedExtendedDeadline?, statutoryDeadline?, extendable] using helper r 3
  · simp [approvedExtendedDeadline?, statutoryDeadline?]
  · simp [approvedExtendedDeadline?, statutoryDeadline?]

/-- 仅在程序可延长、存在有效基础届满日且上级法院批准作为外部前提成立时，
因第 81、88 条条文本身未规定延长次数或总时长数值上限，对任意给定序数日上界均存在满足条件的批准次数 `n` 使延长后届满日越过该上界。
本定理仅刻画条文缺少法定次数封顶的结构特征，不意味着法院实际上必然批准任意次延长。 -/
theorem approved_extensions_have_no_statutory_cap
    (t : TrialTrack) (ht : extendable t = true)
    (f r base : Ymd) (hbase : statutoryDeadline? t f r = some base)
    (extra bound : Nat) (hextra : 0 < extra) :
    ∃ n res,
      approvedExtendedDeadline? t f r .established n extra = some res ∧
      bound < res.toOrdinal := by
  have hvbase : base.valid = true := by
    cases t with
    | firstInstanceOrdinary => exact (addMonthsClamped?_valid hbase).2
    | firstInstanceSummary => simp [extendable] at ht
    | secondInstanceAppeal => exact (addMonthsClamped?_valid hbase).2
  let n := bound + 1
  have hn0 : (n == 0) = false := by simp [n]
  have he0 : (extra == 0) = false := by simp; omega
  have hpos : 1 ≤ base.toOrdinal := toOrdinal_pos hvbase
  have hne0 : (base.toOrdinal + n * extra == 0) = false := by simp; omega
  have hres : ∃ res, base.addDays? (n * extra) = some res := by
    unfold Ymd.addDays? Ymd.ofOrdinal?
    simp [hvbase, hne0]
  rcases hres with ⟨res, hadd⟩
  have ⟨_, _, hord⟩ := addDays?_spec hadd
  have hle : n ≤ n * extra := by
    calc n = n * 1 := (Nat.mul_one n).symm
      _ ≤ n * extra := Nat.mul_le_mul_left n hextra
  refine ⟨n, res, ?_, by omega⟩
  simp [approvedExtendedDeadline?, hn0, he0, ht, hbase, hadd]

/-! ## NormVerify 逐条原文—规则机器核验投影（第 81、88 条；第 83 条已由 `SummaryTrack` 登记） -/

/-- 第 81 条第 1 款规范投影。 -/
@[legal_model, legal_non_action] inductive NvArt81p1Clause where
  | clause
  deriving DecidableEq, Repr

@[legal_model] def nvArt81p1Scope : LegalModel (List NvArt81p1Clause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 81) "1"
    "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。").literalModel
    "对应第 81 条第 1 款原文规范对照。"
    "逐条原文—规则机器核验投影。"
    [.clause]

@[legal_model] def nvArt81p1Mapping : LegalModel.EnumerationMapping nvArt81p1Scope :=
  nvArt81p1Scope.mapSingle
    "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。"

@[norm_projection] def nvArt81p1Projection :
    LegalModel.EnumerationProjection nvArt81p1Scope :=
  nvArt81p1Mapping.statement .procedure "人民法院"
    (decode := nvArt81p1Mapping.decodeExact
      "作出第一审判决"
      "人民法院应当在立案之日起六个月内作出第一审判决。有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准。")
    (prerequisites := ["有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理第一审案件需要延长的，由最高人民法院批准"])
    (proceduralTiming := some "立案之日起六个月内")
    (quantityConstraint := some "六个月")

/-- 第 88 条第 1 款前句规范投影。 -/
@[legal_model, legal_non_action] inductive NvArt88p1aClause where
  | clause
  deriving DecidableEq, Repr

@[legal_model] def nvArt88p1aScope : LegalModel (List NvArt88p1aClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 88) "1"
    "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。").literalModel
    "对应第 88 条第 1 款前句原文规范对照。"
    "逐条原文—规则机器核验投影。"
    [.clause]

@[legal_model] def nvArt88p1aMapping : LegalModel.EnumerationMapping nvArt88p1aScope :=
  nvArt88p1aScope.mapSingle
    "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。"

@[norm_projection] def nvArt88p1aProjection :
    LegalModel.EnumerationProjection nvArt88p1aScope :=
  nvArt88p1aMapping.statement .procedure "人民法院"
    (decode := nvArt88p1aMapping.decodeExact
      "作出终审判决"
      "人民法院审理上诉案件，应当在收到上诉状之日起三个月内作出终审判决。")
    (prerequisites := ["审理上诉案件"])
    (proceduralTiming := some "收到上诉状之日起三个月内")
    (quantityConstraint := some "三个月")

/-- 第 88 条第 1 款后句规范投影。 -/
@[legal_model, legal_non_action] inductive NvArt88p1bClause where
  | clause
  deriving DecidableEq, Repr

@[legal_model] def nvArt88p1bScope : LegalModel (List NvArt88p1bClause) :=
  (LawSource.SourceText.inEdition ⟨"cn_09_002", "2017-06-27"⟩ (.ordinary 88) "1"
    "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。").literalModel
    "对应第 88 条第 1 款后句原文规范对照。"
    "逐条原文—规则机器核验投影。"
    [.clause]

@[legal_model] def nvArt88p1bMapping : LegalModel.EnumerationMapping nvArt88p1bScope :=
  nvArt88p1bScope.mapSingle
    "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。"

@[norm_projection] def nvArt88p1bProjection :
    LegalModel.EnumerationProjection nvArt88p1bScope :=
  nvArt88p1bMapping.statement .procedure "高级人民法院"
    (decode := nvArt88p1bMapping.decodeExact
      "批准延长审理期限"
      "有特殊情况需要延长的，由高级人民法院批准，高级人民法院审理上诉案件需要延长的，由最高人民法院批准。")
    (prerequisites := ["有特殊情况需要延长"])

end CnLaw.Semantics.AdministrativeLitigation.TrialDeadlines
