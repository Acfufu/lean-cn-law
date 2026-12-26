# 《网络数据安全管理条例》第十条：产品服务标准、安全缺陷补救告知与24小时报告

模块 `CnLaw.Semantics.Economic.NetworkData.ProductDefectRemedy`，命名空间 `CnLaw.Semantics.NetworkData.ProductDefectRemedy`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十条，核验产品服务符合强制性国家标准、发现安全缺陷漏洞后的补救告知报告以及涉国安公益时24小时内报告的义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 强制标准符合、发现缺陷立即补救与告知报告、涉国安公益24小时内报告 | 三组条件义务均未触发或均满足才合规；任一组触发且关键措施明确否定即不合规；无明确不合规但有待核事项时保持未定 | `art10_exact`、`art10_established_iff`、`art10_negated_iff`、`art10_edges` |

模型以 `FactStatus` 记录各项事实；标准适用、缺陷漏洞与危害认定由外部依据核定。
