## 民事诉讼法第 215、216 条再审期限的精确公历与节假日顺延入口

模块 `CnLaw.Semantics.Procedural.CivilProcedure.RetrialExactPeriod`，命名空间 `CnLaw.Semantics.CivilRetrialExactPeriod`。

《中华人民共和国民事诉讼法》（`cn_09_003`，2023-09-01 修正，2024-01-01 施行）第 215 条规定人民法院收到再审申请书之日起三个月内审查（院长批准可延长），第 216 条规定判决、裁定生效后六个月内申请再审（第 211 条第 1、3、12、13 项特殊事由自知道或者应当知道之日起六个月内提出）。本模块不改动旧日序模块的兼容接口，新增不带固定日数默认值的精确入口，按 `TimePeriod.computePeriodEnd` 计算公历月跨度，并按第 85 条第 3 款接入法定休假日末日顺延；日历未覆盖或日期无效时保持未知。

| 依据 | 输入与计算 | 可核验的定理 |
| --- | --- | --- |
| 第 212、213、216 条 | `retrialApplicationExactModel` 接收裁判类型、特殊事由、公历日期与休假日历，由 `retrialApplicationExactInput` 计算六个月跨度与顺延天数后交 `evalRetrialApplication` 判定；日期合法性检查后，解除婚姻关系裁判与调解书未具法定缺陷先短路判定，不查询节假日历；任一已提供日期无效时返回 `.unknown .invalidDate`。 | `retrialApplicationExactModel_adapter`、`retrialApplicationExactModel_invalid_date`、`retrialApplicationExactModel_divorce_short_circuit`、`retrialApplicationExactModel_mediation_short_circuit`、`retrialApplicationExactModel_six_month_sound` |
| 第 215 条、第 85 条第 3 款 | `retrialReviewExactModel` 直接调用 `retrialReviewExactDeadline`：先取三个月基础末日加院长批准延长天数，再按休假日历对延长后的实际末日查历顺延，并与裁定日比较给出审查结论。任一已提供日期无效时返回 `.unknown .invalidDate`。 | `retrialReviewExactModel_adapter`、`retrialReviewExactModel_invalid_date`、`retrialReviewExactModel_three_month_sound` |
| 第 215 条 | 收案日 `2023-01-31` 对应 89 日（`2023-04-30` 届满，`2023-05-01` 已逾期），收案日 `2023-07-01` 对应 92 日（`2023-10-01` 届满），给出短于与长于固定日数近似的双向见证。两例仅在显式 `.noRollover` 的周末分类夹具下成立；按 2023 年官方放假安排两末日应分别顺延至 `2023-05-04` 与 `2023-10-07`。 | `retrialReviewExactModel_three_month_divergence`、`retrialReviewExactDeadline_three_month_spans` |
| 第 215 条、第 85 条第 3 款 | 收案日 `2024-01-30`，院长批准延长 1 日：三个月基础末日 `2024-04-30`，延长后末日 `2024-05-01` 逢五一假期顺延至 `2024-05-06`，当日裁定在期内、次日逾期；日历缺少 `2024-05-01` 时保持未知。 | `retrialReviewExactModel_extension_rollover` |
| 第 215 条、第 85 条第 3 款 | 收案日 `2024-02-01`，院长批准延长 5 日：三个月基础末日 `2024-05-01` 逢五一假期，应先加批准延长天数至 `2024-05-06`（工作日）再查历顺延；`2024-05-06` 在期内、`2024-05-11` 逾期，排除先顺延基础末日再加天数的错误顺序。 | `retrialReviewExactModel_extension_order` |
| 第 216 条、第 85 条第 3 款 | 生效日 `2023-11-01` 加六个月落于 `2024-05-01`，按国办发明电〔2023〕7号五一假期安排顺延至 `2024-05-06`：当日申请及时、次日逾期。 | `retrialApplicationExactModel_may2024_rollover` |

旧模块 `CnLaw.Semantics.CivilRetrialWindow` 保留原有日序近似字段与默认值以兼容既有调用；需要精确公历与节假日顺延时，应使用本模块的精确入口。关于第 212 条调解书是否落入第 216 条六个月期间的文本留白与体系类推分歧，另见 `CnLaw.Semantics.Procedural.CivilProcedurePart2.TrialSupervision`，本模块不新增对该读法的判断。本分片未新增或修改法条原文，也未登记 `data/semantic_coverage` 覆盖分片。
