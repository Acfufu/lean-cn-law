# 《网络数据安全管理条例》第17条政务信息系统安全边界

[English](../../en/topics/economic/network-data-government-systems.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/GovernmentSystemSecurity.lean) · [映射分片](../../mapping/economic/network-data-government-systems.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第17条规定为国家机关提供服务的信息系统应当参照电子政务系统的管理要求加强网络数据安全管理，保障网络数据安全。本专题以三值 `FactStatus` 核验该义务。

## 模型边界

- 非为向国家机关提供服务的信息系统时不触发；属于此类系统时，参照电子政务管理要求加强网络数据安全管理为合规，明确未加强即不合规。
- 具体电子政务管理要求与技术标准由外部依据核定。
