# 《网络数据安全管理条例》第39条跨境安全风险与技术措施规避禁止

[English](../../en/topics/economic/network-data-cross-border-risk.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/CrossBorderRiskTools.lean) · [映射分片](../../mapping/economic/network-data-cross-border-risk.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第39条规定国家防范处置网络数据跨境安全风险，并禁止任何个人、组织提供专门用于破坏、避开技术措施的程序工具，以及明知他人规避仍提供技术支持或帮助。本专题以三值 `FactStatus` 核验两项禁止行为。

## 模型边界

- 提供专门破坏、避开技术措施的程序工具明确发生即不合规；明确未提供则该项不违反。
- 明知他人从事规避活动且提供技术支持或帮助明确同时成立即不合规；明知已否定或未提供帮助则不违反该项；事实待核保持未定。
- 外部核定：专门用途、明知与帮助行为由外部事实认定；国家层面防范处置措施不建模。
