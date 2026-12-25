# 《网络数据安全管理条例》第54条境外危害数据安全必要措施触发边界

[English](../../en/topics/economic/network-data-extraterritorial-measures.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/ExtraterritorialMeasures.lean) · [映射分片](../../mapping/economic/network-data-extraterritorial-measures.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第54条规定境外组织、个人从事危害国家安全、公共利益或侵害境内公民个人信息权益的网络数据处理活动时，国家网信部门会同有关主管部门可以依法采取相应必要措施。本专题以三值 `FactStatus` 核验触发要件。

## 模型边界

- 境外主体从事数据处理活动，且危害国家安全、公共利益或侵害公民个人信息权益之一明确成立时触发；对应要件明确否定则不触发；事实待核保持未定。
- 具体措施种类、比例与程序、措施合法性由外部依据核定。
