# 《网络数据安全管理条例》第四十九条：风险信息共享、监测预警与应急处置职责

模块 `CnLaw.Semantics.Economic.NetworkData.RiskInfoResponse`，命名空间 `CnLaw.Semantics.NetworkData.RiskInfoResponse`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第四十九条，核验国家网信部门统筹协调风险信息汇总研判共享发布、监测预警与应急处置三项职责。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 统筹风险信息汇总研判共享发布、加强风险监测预警与事件应急处置 | 三项均成立才合规；任一明确否定即不合规；无否定但有待核事项时保持未定 | `art49_exact`、`art49_established_iff`、`art49_negated_iff` |

模型以 `FactStatus` 记录三项职责；具体技术机制、风险分级与应急处置措施由外部依据核定。
