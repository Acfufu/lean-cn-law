## 事故后何时先撤离，赔偿余款怎样分担

模块 `CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling`，命名空间 `CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling`。

[《道路交通安全法》第五章](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/205308/index.html)（2021 年 4 月 29 日修正施行） · [锁定原文](../../../corpus/road_traffic_safety_law.md#L309-L339) · [Lean 模型与证明](../../../CnLaw/Semantics/Administrative/RoadTraffic/AccidentHandling.lean)

道路上发生剐蹭，仅造成轻微财产损失。基本事实清楚，但双方对事故成因有争议。第 70 条第 3 款先撤离再协商的条件已满足，第 2 款对无争议情形的许可条件尚不满足。两项判断分别回答不同问题，不能据此免除其他报警或现场保护义务。

每行列出本次核验的条件。对三值判断，定理分别刻画成立和否定，其余输入保留待核。各条的主体和时间点分别确定。

| 条款 | 核验范围与对照 | 定理 |
| --- | --- | --- |
| 70 第 1 至 3 款 | 道路事故中驾驶人遇伤亡须抢救受伤人员并迅速报告。无伤亡且事实、成因无争议时，查即行撤离许可；无伤亡而未即行撤离时，结合《道路交通安全法实施条例》第 86、87 条查迅速报告义务（不以事实、成因无争议为前提）。另查轻微财损且基本事实清楚时的先撤后议。 | `driver_rescue_report`、`immediate_exit_conditions`、`report_if_staying`、`clear_first_conditions`、`disputed_cause_control` |
| 71 | 逃逸时目击者或其他知情人员应举报。交管部门奖励还要有实际举报且属实。 | `flight_report_trigger`、`reward_requires_verification` |
| 72 第 1、2 款 | 交管部门接报后查立即派警、有伤员时先组织抢救、采取恢复交通措施。另查因取证已扣车却未妥善保管。 | `response_breach`、`custody_after_retention` |
| 73 | 已制作认定书，核对基本事实、成因、责任记载和送达。认定书是证据，不直接给出民事赔偿比例。 | `finding_and_service` |
| 74 第 2 款 | 经交管部门调解，未达成协议或调解书生效后不履行，均可起诉。第 1 款另允许直接起诉。 | `post_mediation_route` |
| 75 | 医疗机构未及时抢救或因费用迟付拖延。另有抢救费用超限、未参保、逃逸三项独立垫付事由，不确定金额。 | `rescue_without_payment`、`fund_advance_ground` |
| 76 第 1 款及第（一）项 | 已承保单一分项按核定损失和可用限额先赔。两机动车按核定过错权重分担余款。双方权重均为零时不输出比例。 | `insurance_partition`、`shares_defined`、`shares_exact`、`one_fen_residual` |
| 77 | 车辆在道路以外通行时发生事故，交管部门接报后参照有关规定办理。未接报或接报待核分别处理，不直接推定实体赔偿责任。 | `off_road_reference` |

第 76 条按分输入损失和可用限额。余款 1 分、权重各 1 时，结果为两个分子 1 和共同分母 2，即各半分。定理核对每一方的份额和总额，不选择结算舍入办法。本例不处理机动车与行人、非机动车驾驶人的责任，也不跨保险分项调剂。

逐款逐项的核对清单 `AccidentIssue` 还列出专业鉴定与签名、直接起诉、追偿以及涉及行人和非机动车驾驶人的责任分支。清单用于定位应审查的问题。上表列出已经证明的条件，原文映射覆盖不代表每条抽取记录均已核验。
