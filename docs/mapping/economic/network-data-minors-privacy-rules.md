# 《网络数据安全管理条例》第二十一条第二款：清单列明与未成年人专门处理规则

模块 `CnLaw.Semantics.Economic.NetworkData.MinorsPrivacyRules`，命名空间 `CnLaw.Semantics.NetworkData.MinorsPrivacyRules`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第二十一条第二款（第一句与第二句），核验个人信息收集对外提供信息的清单列明义务与不满十四周岁未成年人专门处理规则义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 告知收集和对外提供个人信息目的方式种类及接收方信息时，以清单等形式列明 | 未告知时不触发；触发时以清单等形式列明为合规；明确未列明即不合规；待核保持未定 | `art21p2_exact`、`art21p2_established_iff`、`art21p2_negated_iff` |
| 处理不满十四周岁未成年人个人信息的，制定专门个人信息处理规则 | 未处理时不触发；处理时制定专门规则为合规；明确未制定即不合规；待核保持未定 | `art21p3_exact`、`art21p3_established_iff`、`art21p3_negated_iff` |

模型以 `FactStatus` 记录要件；告知内容真实充分性、清单样式及监护人同意等义务由外部事实或其他条款核验。
