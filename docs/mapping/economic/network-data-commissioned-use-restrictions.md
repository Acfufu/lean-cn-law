# 《网络数据安全管理条例》第十六条第二款：未经委托方同意的数据活动与关联分析禁止

模块 `CnLaw.Semantics.Economic.NetworkData.CriticalServiceDataUse`，命名空间 `CnLaw.Semantics.NetworkData.CriticalServiceDataUse`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十六条第二款，核验前款所涉处理者未经委托方同意不得访问、获取、留存、使用、泄露或向他人提供网络数据，以及不得对网络数据进行关联分析的禁止。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 未经同意实施数据活动与关联分析两类禁止 | 主体未触发时不适用；主体适用且两项禁止均未违反才合规；任一明确违禁即不合规；事实待核保持未定 | `art16p2_exact`、`art16p2_established_iff`、`art16p2_negated_iff` |

模型以 `FactStatus` 记录主体、同意、行为与关联分析；其中关联分析禁止（`conductsAssociationAnalysis`）按独立禁止建模，不因取得委托方同意（`commissioningPartyConsent`）而豁免（与 `art16p2_established_iff` 及 `art16p2_edges` 一致）；具体行为、同意真实有效性及数据范围由外部事实核定。
