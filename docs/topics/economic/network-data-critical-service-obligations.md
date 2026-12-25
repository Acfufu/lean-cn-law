# 《网络数据安全管理条例》第16条第1款服务义务边界

[English](../../en/topics/economic/network-data-critical-service-obligations.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/CriticalServiceObligations.lean) · [映射分片](../../mapping/economic/network-data-critical-service-obligations.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第16条第1款规定为机关、关基运营者提供服务或参与公共基础设施、公共服务系统建设运行维护时，应依法依约履行数据安全保护义务并提供安全、稳定、持续的服务。本专题以三值 `FactStatus` 核验该义务。

## 模型边界

- 未触发服务/参与情形时不适用；触发时依法依约保护与安全稳定持续服务均成立才合规。
- 任一明确否定即不合规；无明确否定但有待核事项时保持未定。
- 第二款未经同意访问、获取、留存、使用、泄露、提供数据与关联分析禁止另行核验；具体法律法规、合同与履行程度由外部核定。
