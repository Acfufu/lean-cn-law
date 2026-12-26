## 《行政诉讼法》第 81、83、88 条：三种审限的起算点、公历期限与延长门禁

模块 `CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialDeadlines`，命名空间 `CnLaw.Semantics.AdministrativeLitigation.TrialDeadlines`。

[《中华人民共和国行政诉讼法》官方文本，2017 年 6 月 27 日修正、2017 年 7 月 1 日施行](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html) · 仓内锁定原文：[第 81 条](../../../corpus/national/cn_09_002/articles/第081条.md) · [第 83 条](../../../corpus/national/cn_09_002/articles/第083条.md) · [第 88 条](../../../corpus/national/cn_09_002/articles/第088条.md) · [Lean 模块](../../../CnLaw/Semantics/Procedural/AdministrativeLitigation/TrialDeadlines.lean)

- 第 81 条：第一审判决应当在**立案之日**起**六个月**内作出；有特殊情况需要延长的，由**高级人民法院批准**；高级人民法院一审需延长的，由**最高人民法院批准**。
- 第 83 条：简易程序由审判员一人独任审理，应当在**立案之日**起**四十五日**内审结。
- 第 88 条：上诉案件应当在**收到上诉状之日**起**三个月**内作出终审判决；延长批准机关与第 81 条相同。

本模块采用互斥枚举 `TrialTrack` 区分普通一审、简易一审与二审上诉，并基于 `CnLaw.Kernel.TimePeriod` 执行精确公历计算（不以每月 30 日折算）。只做条文前提与公历计算核对，不判断个案是否构成「有特殊情况」、上级法院是否实际批准，也不涵盖第 101 条转致民事诉讼法的节假日顺延与审限扣除事项。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 81、83、88 条：互斥程序、起算点与精确公历届满日（6 个月、45 日、3 个月） | `TrialTrack`、`startDate`、`statutoryDuration`、`statutoryDeadline?`、`deadlineModel` | `statutory_deadline_equations` |
| 同一起算日下精确公历顺序恒满足 45 日 < 3 个月 < 6 个月 | `statutoryDeadline?` | `lengths_ordered_calendar` |
| 公历跨度下，一审与二审同日届满可相隔 89 日或 92 日，而非固定 90 日 | `statutoryDeadline?` | `calendar_coincidence_not_fixed_90_days` |
| 二审收到上诉状之日变化不影响一审与简易届满日，仅推进二审届满日 | `statutoryDeadline?` | `appeal_start_does_not_move_first` |
| 第 81、88 条设有延长条款，第 83 条未设延长条款 | `extendable`、`extensionModel` | `summary_not_extendable`、`others_extendable` |
| 简易程序在计算入口拒绝任意正延长期（返 `none`），零延长保持原 45 日 | `approvedExtendedDeadline?`、`extensionDaysModel` | `summary_has_no_extension` |
| 缺乏上级法院批准（否定或待核）时，任意程序正延长期均在入口被拒绝 | `approvedExtendedDeadline?` | `unapproved_extension_rejected` |
| 获批准后，一审与二审在各自公历届满日上顺延且保持各自起算点不变 | `approvedExtendedDeadline?` | `approved_extension_eq_and_keeps_start` |
| 在上级法院批准成立前提下，第 81、88 条条文本身未规定延长次数或总时长上限 | `approvedExtendedDeadline?` | `approved_extensions_have_no_statutory_cap` |

**三处结构**：其一，三种程序的起算点分离——普通一审与简易一审自立案之日，二审上诉自收到上诉状之日，`appeal_start_does_not_move_first` 证明二审收状日变化不影响一审届满日；`calendar_coincidence_not_fixed_90_days` 以 2026 年 3 月 10 日与 6 月 10 日（相隔 92 日、同于 9 月 10 日届满）及 2 月 10 日与 5 月 10 日（相隔 89 日、同于 8 月 10 日届满）证成公历月下同日届满并非固定相隔 90 日。
其二，延长入口 `approvedExtendedDeadline?` 显式区分法定可延长性、上级法院批准事实与延期天数算术：`unapproved_extension_rejected` 证明未获批准的正延长期一律拒绝，`approved_extensions_have_no_statutory_cap` 仅在假定获批成立的前提下说明条文缺少次数或总时长数值上限，不推断法院必然批准。
其三，第 83 条简易程序未设延长条款，`summary_has_no_extension` 证明 `extendable` 为假且对任意正延长次数与正延长日数均在计算入口返回 `none`（简易转普通程序另由 `SummaryTrack.lean` 覆盖第 84 条）。

**建模边界**：起算日使用精确公历 `Ymd`（非法日期返回 `none`，月按对日计算并在月末截齐）；不判断「特殊情况」是否成立、上级法院是否实际批准，也不涵盖第 101 条转致民事诉讼法的节假日顺延与扣除事项。

## 查重与覆盖说明

- 本模块显式导入 `CnLaw.Semantics.Procedural.AdministrativeLitigation.SummaryTrack`，在其第 83 条「独任审理与 45 日」基础上补充三档公历审限比较与延长门禁，不重复建模第 82、84 条准入与程序转换；
- `FilingReview.lean` 覆盖第 44、45、49–52 条起诉与立案，不涉及审限；
- 覆盖分片 `data/semantic_coverage/administrative-litigation-trial-deadlines.json` 登记第 81、88 条及第 83 条的延长对比定理，并附第 81、88 条逐条原文—规则机器核验投影（第 83 条投影由 `SummaryTrack.lean` 维护）。

## 复验

```sh
lake build CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialDeadlines
python scripts/semantic_coverage.py --law-id cn_09_002
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
python scripts/theorem_map_build.py --check-topic --base origin/main
```
