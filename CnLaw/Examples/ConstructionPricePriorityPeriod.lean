import CnLaw.Semantics.CivilCommercial.Contracts.ConstructionPricePriority
import CnLaw.Semantics.CivilCommercial.Contracts.ConstructionPricePriorityPeriod
import CnLaw.Examples.PrcStateCouncilHolidays2024To2025

/-! 第 41 条期间回归。日期仅作算例，第二参数表示排除顺延的有效例外是否成立。 -/
namespace CnLaw.Examples.ConstructionPricePriorityPeriod

open CnLaw.TimePeriod CnLaw.Semantics.ConstructionPricePriority
open CnLaw.Examples.PrcStateCouncilHolidays2024To2025

private def cal := prcStateCouncil2024To2025Calendar
private def roll := priorityEnd cal .negated
private def cap : TimeOutcome (Option Nat) := .determined none
private def pay : Ymd := ⟨2022, 11, 1⟩
private def check := checkPriorityPeriod cal .negated (some pay)

example : (rawPriorityEnd ⟨2022, 8, 31⟩ cap == .determined ⟨2024, 2, 29⟩) = true := by decide
example : (rawPriorityEnd ⟨2023, 8, 31⟩ cap == .determined ⟨2025, 2, 28⟩) = true := by decide
example : (roll pay cap == .determined ⟨2024, 5, 6⟩) = true := by decide
example : (priorityEnd cal .established pay cap == .determined ⟨2024, 5, 1⟩) = true := by decide
example : (roll ⟨2022, 11, 11⟩ cap == .determined ⟨2024, 5, 11⟩) = true := by decide
example : (roll ⟨2024, 4, 1⟩ cap == .determined ⟨2025, 10, 9⟩) = true := by decide
example : (roll ⟨2024, 12, 22⟩ (.determined (some 10)) == .determined ⟨2025, 1, 2⟩) = true := by decide
example : (roll pay (.determined (some 700)) == roll pay cap) = true := by decide
example : (roll pay (.determined (some 0)) == .unknown .nonPositivePeriod) = true := by decide
example : (roll ⟨2024, 2, 30⟩ cap == .unknown .invalidDate) = true := by decide
example : (roll ⟨2025, 1, 1⟩ cap == .unknown .missingHolidayData) = true := by decide
example : (check none cap none == .unknown .unverifiedFact) = true := by decide
example : (check (some pay) (.unknown .unverifiedFact) none == .unknown .unverifiedFact) = true := by decide
example : (check (some ⟨2022, 10, 31⟩) cap none == .unknown .chronologyViolation) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap none == .unknown .missingLastDayClock) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (600, 600)) == .determined .timely) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (1020, 1020)) == .determined .timely) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (1021, 1020)) == .determined .expired) = true := by decide
example : (check (some ⟨2024, 5, 7⟩) cap none == .determined .expired) = true := by decide

-- 用同一组事实走旧主入口与新期限入口。其余实体条件均设为满足。
example : (evaluateConstructionPriority ⟨true, false, true, true, false, false, some pay.toOrdinal,
  none, some (Ymd.toOrdinal ⟨2024, 4, 30⟩)⟩ == .deniedExpired) = true := by decide
example : (check (some ⟨2024, 4, 30⟩) cap none == .determined .timely) = true := by decide

example : (checkPriorityPeriod cal .undetermined (some pay) (some ⟨2024, 5, 2⟩) cap none ==
  .unknown .unverifiedFact) = true := by decide

-- 非末日传入时刻不改变结论。另换一个月末起点，十八个月后没有对应日。
example : (check (some ⟨2024, 4, 30⟩) cap (some (600, 1440)) == .determined .timely) = true := by decide

private def fromAugust := checkPriorityPeriod cal .established (some ⟨2023, 8, 31⟩)
example : (fromAugust (some ⟨2025, 2, 27⟩) cap (some (1441, 0)) == .determined .timely) = true := by decide
example : (fromAugust (some ⟨2025, 3, 1⟩) cap (some (0, 1440)) == .determined .expired) = true := by decide
example : (fromAugust (some ⟨2023, 8, 30⟩) cap none == .unknown .chronologyViolation) = true := by decide
example : (fromAugust (some ⟨2025, 2, 29⟩) cap none == .unknown .invalidDate) = true := by decide

-- 假设已经核实存在排除顺延的有效例外。末日按分钟比较，非末日无需提供时刻。
example : (checkPriorityPeriod cal .established (some pay) (some ⟨2024, 4, 30⟩) cap none ==
  .determined .timely) = true := by decide
example : (checkPriorityPeriod cal .established (some pay) (some ⟨2024, 5, 2⟩) cap none ==
  .determined .expired) = true := by decide
example : (check (some ⟨2024, 5, 2⟩) cap none == .determined .timely) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (1440, 1440)) == .determined .timely) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (1441, 1440)) == .unknown .invalidClockTime) = true := by decide
example : (check (some ⟨2024, 5, 6⟩) cap (some (0, 1441)) == .unknown .invalidClockTime) = true := by decide
example : (check (some ⟨2024, 2, 30⟩) cap none == .unknown .invalidDate) = true := by decide
example : (checkPriorityPeriod cal .established none (some pay) cap none == .unknown .unverifiedFact) = true := by decide

-- 上限落在日历覆盖范围外，已知的更短期限仍可独立核算。
example : (roll ⟨2025, 1, 1⟩ (.determined (some 1)) == .determined ⟨2025, 1, 2⟩) = true := by decide
example : (check (some ⟨2024, 4, 30⟩) (.determined (some 1)) none == .unknown .missingHolidayData) = true := by decide
example : (checkPriorityPeriod cal .established (some pay) (some ⟨2024, 4, 30⟩)
  (.determined (some 1)) none == .determined .expired) = true := by decide
example : (check (some ⟨2024, 4, 30⟩) (.unknown .unverifiedFact) none == .unknown .unverifiedFact) = true := by decide
example : (rawPriorityEnd ⟨2098, 8, 31⟩ cap == .determined ⟨2100, 2, 28⟩) = true := by decide
example : (rawPriorityEnd ⟨1998, 8, 31⟩ cap == .determined ⟨2000, 2, 29⟩) = true := by decide

-- 用与元旦休假记录相冲突的合成数据检查未知原因。
example : (priorityEnd (cal.appendEntry { prcStateCouncil2025Entry with
    statutoryHolidays := [], workingWeekends := [], weekendsAreHolidays := false
    provenance := ⟨"synthetic", none, "about:synthetic", false⟩ })
    .negated ⟨2024, 12, 22⟩ (.determined (some 10)) == .unknown .scheduleConflict) = true := by decide

end CnLaw.Examples.ConstructionPricePriorityPeriod
