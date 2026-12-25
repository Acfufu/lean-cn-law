# 《网络数据安全管理条例》第三十九条：跨境安全风险防范与技术措施规避禁止

模块 `CnLaw.Semantics.Economic.NetworkData.CrossBorderRiskTools`，命名空间 `CnLaw.Semantics.NetworkData.CrossBorderRiskTools`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第三十九条，核验任何个人、组织不得提供专门用于破坏、避开技术措施的程序工具，以及明知他人从事相关活动不得提供技术支持或帮助。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 禁止提供专门破坏、避开技术措施的程序工具；禁止明知他人规避仍提供技术支持帮助 | 两项禁止均未违反才合规；任一明确发生即不合规；无明确违反但有待核事项时保持未定 | `art39_exact`、`art39_established_iff`、`art39_negated_iff` |

模型以 `FactStatus` 记录要件；是否专门用于破坏避开、是否明知及支持帮助行为由外部事实核定；国家层面风险防范处置措施不建模。
