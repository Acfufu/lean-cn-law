# 《网络数据安全管理条例》第三十六条：国际条约、协定出境条件适用

模块 `CnLaw.Semantics.Economic.NetworkData.TreatyRoute`，命名空间 `CnLaw.Semantics.NetworkData.TreatyRoute`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第三十六条，核验中国缔结或参加的国际条约、协定对向境外提供个人信息条件等有规定时，可以按照其规定执行的条约路线可用要件。

| 核验项 | 判断 | 主要定理 |
| --- | --- | --- |
| 中国是条约缔约国且条约对个人信息出境条件等有规定 | 两项均成立时条约路线可用；任一明确否定则不可用；事实待核保持未定 | `art36_exact`、`art36_established_iff`、`art36_negated_iff` |

模型只核条约路线可用要件；条约与国内法的冲突适用、生效范围及具体条件由外部法律判断。
