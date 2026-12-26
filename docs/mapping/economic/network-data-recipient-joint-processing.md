# 《网络数据安全管理条例》第十二条第二至三款：数据接收方义务与共同处理约定

模块 `CnLaw.Semantics.Economic.NetworkData.RecipientJointProcessing`，命名空间 `CnLaw.Semantics.NetworkData.RecipientJointProcessing`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十二条第二、三款，核验接收方安全保护与按约处理义务，以及两个以上处理者共同决定处理目的和处理方式时约定各自权利和义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 接收方履行安全义务并按约定目的方式范围处理 | 未接收时不触发；触发时两项均成立才合规；任一明确否定即不合规；待核保持未定 | `art12p2_exact`、`art12p2_established_iff`、`art12p2_negated_iff` |
| 两个以上处理者共同决定处理目的和处理方式时约定各自权利和义务 | 未共同决定处理目的和处理方式时不触发；触发时约定权利和义务为合规；明确未约定即不合规；待核保持未定 | `art12p3_exact`、`art12p3_established_iff`、`art12p3_negated_iff` |

模型以 `FactStatus` 记录要件；约定内容合法性、具体处理事实与共同处理责任分配由外部依据核定。
