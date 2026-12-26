## 含磷排污只超一项，能否处罚并直接关闭？

模块 `CnLaw.Semantics.Ecology.YangtzeRiver.Phosphorus`，命名空间 `CnLaw.Semantics.YangtzeRiver.Phosphorus`

[《中华人民共和国长江保护法》第46、89、96条](https://www.mee.gov.cn/ywgz/fgbz/fl/202012/t20201227_814985.shtml)（cn_07_019，2020-12-26 通过，2021-03-01 施行）。[截至2026-08-28的法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列为2020年通过。

流域内适用企业排放含磷水污染物，排放标准待核，总量比指标高一个计量单位。总量一项已足以触发第89条。假设情节严重，某人已排除直接责任，关闭批准待核。县级以上人民政府生态环境主管部门应责令停止违法，企业拟罚20万元在档，该人拟罚10万元不适用。可以选择停产整顿，关闭仍须核实有批准权的人民政府批准。反过来，若只超排放标准，情节严重但有权政府明确不批准，仍可责令停产整顿，不能直接责令关闭。

| 条款 | 核查对象 | 定理 |
| --- | --- | --- |
| 46.1 两句 | 流域省级政府制定本行政区域方案并组织实施。对磷矿、磷肥生产集中的长江干支流，有关省级政府另须制定更严要求、有效控制总量。集中条件待核不影响一般义务。 | `provincial_review` |
| 46.2 | 磷矿开采加工、磷肥和含磷农药制造等企业按许可要求采取有效措施控制浓度和总量，监测排污口和周边环境，依法公开信息。五项任一明确缺失即可确认适用企业履行有缺漏。 | `enterprise_review`、`missing_duty_iff` |
| 89 第1款 | 实测量和限值逐对通分为非负整数，严格超过才命中。缺数待核。任一超限即可，主体或排放性质被排除则不适用。只缺公开且两项均等于限值时不触发该条。 | `excess_status`、`violation_status`、`publication_without_excess` |
| 89 第1款 | 总量超限、排放标准待核，个人直接责任已排除，严重情节下关闭批准待核。 | `total_alone` |
| 89 第1款 | 依次输出停止违法、企业拟罚20万至200万元、每位直接负责的主管人员或其他直接责任人员拟罚5万至10万元、停产整顿选项、关闭选项。金额以分计，两端包含。模型将严重时的两项附加措施按“或者”理解为择一，批准只约束关闭。 | `review_all`、`order_choices` |

履行缺漏与处罚分别判断。企业列举保持开放，适用范围、集中程度、标准、实测、直接责任、严重性与批准由外部核实。未定不当作否定。模型只查这两条，不决定具体罚额、一般减免、救济或其他责任。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_019 --articles 46 89` 查看四条记录。将 `inspect` 换为 `diagnose` 并追加 `--file CnLaw/Semantics/Ecology/YangtzeRiver/Phosphorus.lean` 可检查映射。用 `lake env lean CnLaw/Semantics/Ecology/YangtzeRiver/Phosphorus.lean` 复验定理。
