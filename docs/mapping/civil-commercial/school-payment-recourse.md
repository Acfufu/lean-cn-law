## 学校尚未支付补充赔偿时，受害人还有多少未获赔？

模块 `CnLaw.Semantics.CivilCommercial.Tort.SchoolPaymentAndRecourse`，命名空间 `CnLaw.Semantics.Tort.SchoolPaymentAndRecourse`。

[民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html)第1201条，2020年5月28日通过，2021年1月1日起施行。[侵权责任编解释（一）](https://www.court.gov.cn/fabu/xiangqing/443891.html)第14条，法释〔2024〕12号，2023年12月18日通过，2024年9月27日起施行。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 解释第14条 | 在校学习生活期间受校外第三人人身侵害的无民事行为能力人或限制民事行为能力人，仅诉学校时法院应释明申请追加。共同被告且双方依法担责时，判决须明确先执行第三人财产。 | `procedure_iff` |
| 执行后核算 | 本条路径成立且执行后核实仍不能履行范围，学校应付上限取缺口与过错限额中较小者。缺金额、超额或执行未明时，核算结果待核。 | `execution_iff`、`account_iff`、`inconsistent_iff`、`missing_or_premature` |
| 民法典第1201条 | 第三人实付、学校实付和未赔余额合计等于损失。有效记录中学校有正数实付才有追偿依据，上限按实际补充赔付计。 | `amounts_conserved`、`recourse_iff` |
| 未付、部分付、付清 | 总损失10万元，第三人赔4万元，学校限额3万元。学校付0、1万、3万元时，未赔6万、5万、3万元，追偿上限为0、1万、3万元。多付一分转复核。 | `actual_payments` |
| 法源定位 | 核对实体和程序依据。 | `provision_locations` |

同一时点按分核算，仅计两方对受害人的有效赔付。假设执行后的损失缺口就是仍不能履行的部分，学校实付均为有效补充赔付。另有受偿、后续清偿或已追偿时须另核。
