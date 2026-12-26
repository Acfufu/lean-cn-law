# 《网络数据安全管理条例》第12条第2–3款边界

[English](../../en/topics/economic/network-data-recipient-joint-processing.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/RecipientJointProcessing.lean) · [映射分片](../../mapping/economic/network-data-recipient-joint-processing.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第12条第2款规定接收方应履行数据安全保护义务并按约定目的方式范围处理；第3款规定两个以上处理者共同决定个人信息和重要数据的处理目的和处理方式时应当约定各自的权利和义务。本专题以三值 `FactStatus` 核验两项义务。

## 模型边界

- 接收方义务：未接收信息时不触发；触发时安全保护与按约处理两项均成立才合规。
- 共同处理义务：未共同决定处理目的和处理方式时不触发；触发时约定各自权利和义务为合规，明确未约定即不合规。
- 约定合法性、具体处理事实与共同处理责任分配由外部依据核定。
