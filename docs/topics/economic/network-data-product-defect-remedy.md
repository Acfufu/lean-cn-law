# 《网络数据安全管理条例》第10条产品缺陷补救与报告边界

[English](../../en/topics/economic/network-data-product-defect-remedy.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/ProductDefectRemedy.lean) · [映射分片](../../mapping/economic/network-data-product-defect-remedy.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第10条规定网络产品服务应符合强制性国家标准；发现安全缺陷漏洞应立即补救、及时告知用户并报告主管部门；涉及危害国家安全公共利益的还应在24小时内报告。本专题以三值 `FactStatus` 给出完整判定公式与边界。

## 模型边界

- 未提供网络产品服务时不触发标准义务；发现缺陷漏洞时补救、告知用户与报告主管部门均须成立。
- 涉及危害国家安全公共利益时，24小时内报告主管部门；事实待核保持未定。
- 标准适用、缺陷漏洞与危害认定由外部依据核定。
