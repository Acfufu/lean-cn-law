# 《网络数据安全管理条例》第四十八条：行业主管部门网络数据安全监督管理职责

模块 `CnLaw.Semantics.Economic.NetworkData.SectorSupervision`，命名空间 `CnLaw.Semantics.NetworkData.SectorSupervision`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第四十八条，核验行业主管部门明确工作机构、制定实施应急预案、组织风险评估、监督检查与指导督促整改五项职责。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 明确工作机构、制定实施应急预案、定期风险评估、监督检查、指导督促整改 | 五项均成立才合规；任一明确否定即不合规；无否定但有待核事项时保持未定 | `art48_exact`、`art48_established_iff`、`art48_negated_iff` |

模型以 `FactStatus` 记录五项职责；工作机构形式、预案内容、评估标准与整改期限由外部依据核定。
