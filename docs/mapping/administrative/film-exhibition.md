## 影院全年放映时长差一点，追加多久才够？

[《中华人民共和国电影产业促进法》](https://www.chinafilm.gov.cn/xxgk/zcfg/flfg/201611/t20161107_1460.html)（`cn_04_062`）第29、30条，2016-11-07 通过，依第60条自 2017-03-01 施行。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列2016年通过，未列修正。

[放映义务模型](../../../CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean) 的模块为 `CnLaw.Semantics.Administrative.FilmIndustry.Exhibition`，命名空间为 `CnLaw.Semantics.FilmIndustry.Exhibition`。

本题限第2条所涉境内放映。依第14条第2款，合作摄制电影符合创作、出资、收益分配等方面比例要求的，按视同境内法人、其他组织摄制计入。归属未核实的时长列为待核。模型接收外部认定结果。追加时长限同一统计年度内。

假设一家影院原计划全年放映电影300小时，除下文追加场次外，排片均按计划完成，其中199小时确认属于境内法人、其他组织摄制的电影，101小时确认不属于。只追加这类合格影片时，加2小时仍有 3 × 201 < 2 × 302，加3小时才有 3 × 202 = 2 × 303。若原有101小时中有1小时尚待核实，则确认这1小时符合条件就能达到200/300，无须追加。两种计算分别处理排片变动和证据变动。

| 条款 | 核对内容 | 定理 |
| --- | --- | --- |
| 第29条第1款 | 同一年度用相同精确单位统计。确认合格、待核、其余时长相加为总量。总量为正且已确认部分达到三分之二即足额。全计待核部分仍严格不足才判短缺。 | `guaranteed_iff`、`shortfall_iff` |
| 第29条第1款 | 总量为零暂留未定。正总量下，比例未定恰好对应全计与全不计会改变结论。账本缺失亦留未定。 | `unresolved_iff`、`completion_flip` |
| 第29条第1款 | 只追加合格时长，须使新总量为正，追加量至少为两倍原总量减三倍原已确认量，负差取零。 | `extra_time_iff` |
| 第29条两款、第30条两款 | 影院还须合理安排场次和时段、保障质量、设施与设备符合放映技术国家标准、依国家有关规定安装计算机售票系统。 | `cinema_iff` |
| 第29条第2款、第30条第1款 | 流动放映企业和个人核对质量保障及所用设备的国标符合性。 | `mobile_checks` |
| 第29、30条 | 各适用项中有一项确定不符合即整体不满足。无确定不符合且有未定项才整体未定。 | `failure_iff`、`pending_iff` |

第29条第2款的 `qualityActorsMap` 将电影院单列，将同受流动放映限定的企业、个人分别对应到两个分支。逐款投影依次为 `scheduleProjection`、`qualityProjection`、`standardsProjection`、`ticketProjection`。第30条第1款抽取主体概括了经营者，原文直接规定设施、设备的适用范围。流动放映不因此增加影院设施要求。业务方式不明时分别运行各分支。摄制主体资格、排片合理性、质量、具体国标与安装规定由外部核实。此处不推断处罚、许可或救济。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_062 --articles 29,30 --file CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean` 复查引文，再用 `lake env lean CnLaw/Semantics/Administrative/FilmIndustry/Exhibition.lean` 复验证明和算例。
