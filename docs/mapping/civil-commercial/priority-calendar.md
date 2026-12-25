## 建设工程价款优先受偿权的行使期限

模块 `CnLaw.Semantics.CivilCommercial.Contracts.ConstructionPricePriorityPeriod`，命名空间 `CnLaw.Semantics.ConstructionPricePriority`。

[施工合同司法解释（一）第 41 条](https://www.court.gov.cn/zixun/xiangqing/282111.html)（法释〔2020〕25 号）规定合理期限及十八个月上限。[民法典第 200–204 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)提供一般期间算法。两者均自 2021 年 1 月 1 日施行。起算所用的应付日由外部核实，涉及变更付款日等问题另见[起算日模型](priority-due-date.md)。

[公历模型](../../../CnLaw/Semantics/CivilCommercial/Contracts/ConstructionPricePriorityPeriod.lean)只回答是否在期内。主体、金额、顺位、放弃效力另行判断。旧接口 `evaluateConstructionPriority` 仍按相对日序近似计算，不能把它的结论当成公历结果。

| 依据 | 输入和处理 | 可核验的定理 |
| --- | --- | --- |
| 第 41 条、第 200–202 条 | `rawPriorityEnd` 不计起算日，取十八个月后的对应日，无对应日取月末。应付日无效则返回未知。已核定自然日数时先取较早末日。 | `raw_cap`、`raw_shorter`、`raw_le_cap`、`invalid_pay` |
| 第 41 条 | `.determined none` 表示已确认没有更短期限。待核传 `.unknown .unverifiedFact`，零天不作为有效输入。 | `unverified_reasonable`、`zero_reasonable` |
| 第 203、204 条 | `priorityEnd` 仅在已核实有特别规定或有效约定排除顺延时（`.established`）不顺延。待核（`.undetermined`）保留未知，无此例外（`.negated`）时核对所选末日及后续日历，遇缺失或冲突保留未知。原始末日未知时保留原有原因。顺延后可以晚于原始上限。 | `pending_exception`、`ordinary_roll`、`no_roll`、`rolled_workday`、`missing_calendar`、`unknown_raw_end` |
| 第 41 条、第 203 条 | `checkPriorityPeriod` 遇无效行使日或行使日早于应付日时返回未知。其余情形下，末日前及时，末日后逾期，仅在末日比较行使分钟和截止分钟，相等仍及时。末日任一时刻超出 0–1440 分钟则返回未知。截止取 24 时或实际停止业务时间。 | `missing_date`、`unknown_end`、`non_final_day`、`last_day_clock`、`last_day_supplied_clock` |

[回归算例](../../../CnLaw/Examples/ConstructionPricePriorityPeriod.lean)中，应付日为 2022-11-01，无更短期限。加 540 天得到 2024-04-24，公历上限为 2024-05-01，故 04-30 仍在期内（`interp41_calendar_gap`）。按示例日历顺延则到 05-06。个案是否适用顺延或另有计算规则，须另行核实。

`exerciseMapping` 对照第 41 条原文。该条有正式语料，全国库暂无可独立核验的抽取记录。`holidayProjection` 和 `clockProjection` 分别核对民法典第 203 条两款的末日顺延和截止时刻。文字对照不核实个案例外的效力。
