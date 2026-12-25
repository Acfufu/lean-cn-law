# 《网络数据安全管理条例》第36条条约路线边界

[English](../../en/topics/economic/network-data-treaty-route.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/TreatyRoute.lean) · [映射分片](../../mapping/economic/network-data-treaty-route.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第36条规定中国缔结或参加的国际条约、协定对向境外提供个人信息的条件等有规定的，可以按照其规定执行。本专题以三值 `FactStatus` 核验条约路线可用要件。

## 模型边界

- 中国是条约缔约国且条约对个人信息出境条件等有规定，条约路线可用；任一明确否定则不可用；事实待核保持未定。
- 条约与国内法冲突适用、条约生效范围及具体出境条件由外部法律判断。
