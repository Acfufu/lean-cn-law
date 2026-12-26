# 《网络数据安全管理条例》第九条：网络数据安全防护、管理制度与技术措施

模块 `CnLaw.Semantics.Economic.NetworkData.SecurityProtectionDuties`，命名空间 `CnLaw.Semantics.NetworkData.SecurityProtectionDuties`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第九条，核验等级保护基础上加强防护、管理制度、技术及其他必要措施、数据保护、事件处置、违法犯罪防范与数据安全主体责任七项义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 七项列明网络数据安全保护义务 | 七项均成立才合规；任一明确否定即不合规；无否定但有待核事项时保持未定 | `art9_exact`、`art9_established_iff`、`art9_negated_iff` |

模型以 `FactStatus` 记录各项义务；等级保护等级、国家强制标准、技术措施充分性与事件处置效果由外部依据核定。
