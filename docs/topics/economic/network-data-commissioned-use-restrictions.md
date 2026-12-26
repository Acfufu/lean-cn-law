# 《网络数据安全管理条例》第16条第2款数据使用禁止边界

[English](../../en/topics/economic/network-data-commissioned-use-restrictions.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/CriticalServiceDataUse.lean) · [映射分片](../../mapping/economic/network-data-commissioned-use-restrictions.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第16条第2款规定前款所涉网络数据处理者未经委托方同意不得访问、获取、留存、使用、泄露或向他人提供网络数据，不得对网络数据进行关联分析。本专题以三值 `FactStatus` 核验两类禁止。

## 模型边界

- 不属前款所涉处理者时不触发；属于的主体未经同意实施数据活动或实施关联分析明确成立即不合规。
- 两项禁止均未被违反才合规；无明确违反但有待核事项时保持未定。
- 建模口径披露：关联分析禁止（`conductsAssociationAnalysis`）在本模型中按独立禁止建模，不因取得委托方同意（`commissioningPartyConsent`）而豁免（与 `art16p2_established_iff` 及 `art16p2_edges` 一致）。
- 具体行为、同意真实有效性及数据范围由外部事实核定。
