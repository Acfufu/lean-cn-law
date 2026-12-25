# 《网络数据安全管理条例》第十三条：国家安全审查

模块 `CnLaw.Semantics.Economic.NetworkData.NationalSecurityReview`，命名空间 `CnLaw.Semantics.NetworkData.NationalSecurityReview`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十三条，核验网络数据处理活动影响或可能影响国家安全时按国家有关规定进行国家安全审查的义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 影响或可能影响国家安全的网络数据处理活动应开展国家安全审查 | 未影响或可能影响时不触发；触发时开展审查为合规；明确未审查即不合规；事实待核保持未定 | `art13_exact`、`art13_established_iff`、`art13_negated_iff` |

模型以 `FactStatus` 记录触发与审查；影响认定与具体审查程序由外部依据核定。
