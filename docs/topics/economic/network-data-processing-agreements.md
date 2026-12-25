# 《网络数据安全管理条例》第12条第1款合同监督与记录保存边界

[English](../../en/topics/economic/network-data-processing-agreements.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/ProcessingAgreementSupervision.lean) · [映射分片](../../mapping/economic/network-data-processing-agreements.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第12条第1款规定向其他处理者提供、委托处理个人信息和重要数据时应通过合同等约定目的方式范围及安全保护义务，监督接收方履约，并将处理情况记录至少保存3年。本专题以三值 `FactStatus` 核验三项义务。

## 模型边界

- 未提供或委托处理时不触发；触发时合同约定、监督与三年记录保存三项均成立才合规。
- 任一明确否定即不合规；待核保持未定；合同充分性、监督方式及保存起算由外部依据核定。
