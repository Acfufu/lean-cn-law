# 《网络数据安全管理条例》第21条第2款清单列明与未成年人专门规则边界

[English](../../en/topics/economic/network-data-minors-privacy-rules.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/MinorsPrivacyRules.lean) · [映射分片](../../mapping/economic/network-data-minors-privacy-rules.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第21条第2款包含两句：第一句要求告知收集和对外提供个人信息目的方式种类及接收方信息时以清单等形式列明；第二句要求处理不满十四周岁未成年人个人信息时制定专门处理规则。本专题以三值 `FactStatus` 核验两项义务。

## 模型边界

- 清单义务：未告知时不触发；告知时以清单等形式列明为合规，明确未列明即不合规。
- 未成年人规则义务：未处理不满十四周岁未成年人信息时不触发；处理时制定专门规则为合规，明确未制定即不合规。
- 告知内容真实充分性、清单样式及监护人同意等义务由外部事实或其他条款核验。
