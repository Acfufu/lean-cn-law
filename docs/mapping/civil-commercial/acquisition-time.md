## 善意应在哪个时点判断，特殊动产交付能证明什么？

模块 `CnLaw.Semantics.CivilCommercial.Property.AcquisitionTime`，命名空间 `CnLaw.Semantics.Property.AcquisitionTime`。

[最高人民法院关于适用《中华人民共和国民法典》物权编的解释（一）](https://www.court.gov.cn/zixun/xiangqing/282101.html)第17、19条，法释〔2020〕24号，2020年12月25日通过，2021年1月1日起施行。转引的[民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html)第225至227、311条适用前提另核。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 17(1)–(2) | 一般按登记完成或交付时刻。受让人已占有时取转让行为生效时刻，转让返还原物请求权时取相应协议生效时刻。两时点的善意状态可能不同。 | `mode_coverage`、`ordinary_paths`、`distinct_delivery_times` |
| 17(3) | 法律另有规定时只取法定时刻。特别法适用未明、应取时刻缺失或一般路径未明时不猜测。 | `special_precedence`、`missing_iff` |
| 第17条事实核对 | 只读取基准时刻的外部认定，缺时刻则善意待核。 | `finding_iff` |
| 19 | 第225条所指动产交付给受让人可满足第311条第一款第三项。即使交付已定，特别规定要求的善意判断时刻也可能缺失。 | `publicity_iff`、`delivery_without_time` |
| 法源定位 | 第17条三款和第19条分别定位。 | `provision_locations` |

时间序号精度统一，零为有效时刻。特别规定适用未明时留空是一项保守假设。未将占有改定归入第226、227条，不推算最终归属或对抗效力。
