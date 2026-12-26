# 《网络数据安全管理条例》第21条第1款处理规则展示与内容边界

[English](../../en/topics/economic/network-data-privacy-rules.md) · [Lean 模型](../../../CnLaw/Semantics/Economic/NetworkData/PrivacyRulesDisclosure.lean) · [映射分片](../../mapping/economic/network-data-privacy-rules.md)

《网络数据安全管理条例》（国务院令第 790 号，2025-01-01 施行）第21条第1款规定通过制定个人信息处理规则方式告知时，规则应集中公开展示、易于访问并置于醒目位置，内容明确具体、清晰易懂，并包括处理者名称联系方式、处理目的方式种类及敏感信息必要性与影响、保存期限及到期处理、个人行权方法与途径四项内容。本专题以三值 `FactStatus` 核验。

## 模型边界

- 未通过处理规则方式告知时字面义务不触发；触发时展示、清晰与四项内容均成立才合规。
- 任一明确否定即不合规；无明确否定但有待核事项时保持未定。
- 第二款清单列明与未成年人专门规则另行核验；内容真实性与充分性由外部事实核定。
