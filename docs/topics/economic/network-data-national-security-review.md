# 《网络数据安全管理条例》第13条国家安全审查边界

[English](../../en/topics/economic/network-data-national-security-review.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/NationalSecurityReview.lean) · [映射分片](../../mapping/economic/network-data-national-security-review.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第13条规定网络数据处理活动影响或者可能影响国家安全的，应按国家有关规定进行国家安全审查。本专题以三值 `FactStatus` 核验该义务。

## 模型边界

- 未影响或不可能影响国家安全时不触发；触发时开展国家安全审查为合规，明确未审查即不合规。
- 影响认定与具体审查程序由外部依据核定。
