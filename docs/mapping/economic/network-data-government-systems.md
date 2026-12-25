# 《网络数据安全管理条例》第十七条：为国家机关服务信息系统的数据安全管理

模块 `CnLaw.Semantics.Economic.NetworkData.GovernmentSystemSecurity`，命名空间 `CnLaw.Semantics.NetworkData.GovernmentSystemSecurity`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十七条，核验为国家机关提供服务的信息系统参照电子政务系统管理要求加强网络数据安全管理的义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 为国家机关提供服务的信息系统参照电子政务管理要求加强网络数据安全管理 | 非此类系统时不触发；属此类系统时加强管理为合规，明确未加强即不合规；事实待核保持未定 | `art17_exact`、`art17_established_iff`、`art17_negated_iff` |

模型以 `FactStatus` 记录触发与合规；具体电子政务管理要求和技术标准由外部依据核定。
