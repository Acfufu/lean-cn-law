# 《网络数据安全管理条例》第十二条第一款：提供委托处理合同、监督与三年记录保存

模块 `CnLaw.Semantics.Economic.NetworkData.ProcessingAgreementSupervision`，命名空间 `CnLaw.Semantics.NetworkData.ProcessingAgreementSupervision`。

本专题依据《网络数据安全管理条例》（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第十二条第一款，核验提供、委托处理个人信息和重要数据时的合同约定、接收方履约监督与记录至少保存三年义务。

| 核验项 | 合规判断 | 主要定理 |
| --- | --- | --- |
| 提供委托处理时合同约定目的方式范围与安全义务、监督接收方履约、记录至少保存三年 | 未提供/委托时不触发；触发时三项均成立才合规；任一明确否定即不合规；待核保持未定 | `art12p1_exact`、`art12p1_established_iff`、`art12p1_negated_iff` |

模型以 `FactStatus` 记录触发与三项义务；合同充分性、监督方式与记录保存起算由外部依据核定；第十二条第二、三款另行核验。
