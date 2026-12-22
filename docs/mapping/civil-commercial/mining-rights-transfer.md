## 矿业权流转合同生效、继续履行和登记取得

模块 `CnLaw.Semantics.CivilCommercial.Contracts.MiningRightsTransfer`，命名空间 `CnLaw.Semantics.MiningRightsTransfer`。

[最高人民法院关于审理矿产资源纠纷案件适用法律若干问题的解释](https://www.court.gov.cn/fabu/xiangqing/487001.html)第5至8条，法释〔2026〕2号，2025年12月13日通过，2026年2月1日起施行。须按第23条等规定另核适用版本，尤其是2025年7月1日前发生的法律事实。

| 条款 | 核验范围与边界 | 定理 |
| --- | --- | --- |
| 5 | 依法成立的流转等合同，请求确认自成立日起生效，分别核对国家规定、出让合同及当事人约定的例外。 | `formation_iff`、`formation_negated_iff` |
| 6 | 转让、出资合同生效后未依约转移，继续履行请求不另需催告。解除并追责须核实催告和合理期限内仍未履行。 | `performance_iff`、`before_demand` |
| 7 | 先合同生效后又向第三人转让并登记，解除、返还已付款并追责的组合请求与确认后合同无效分别核对。恶意串通待核只影响后一项。 | `resale_iff`、`separate_collusion` |
| 8 | 合同生效与受让人取得矿业权分别判断。证书与登记簿不一致时，登记簿确有错误是否已经证明会改变以簿为准的结果。 | `register_iff`、`formation_before_entry` |
| 法源定位 | 逐款核对合同、请求及登记规则。 | `provision_locations` |

适用合同种类、履约义务、登记事实、催告后合理期限、恶意串通与因果均查证后输入。不支持一般路径不推论合同无效或证书正确。只核对条文所列组合请求，不判断拆分请求的后果。
