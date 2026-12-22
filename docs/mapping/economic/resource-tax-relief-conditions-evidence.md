## 资源税减征中区分门槛未达、核算未明与已查实不符

[《中华人民共和国资源税法》](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/zys/202005/t453526.html)（2020-09-01 起施行的版本，`cn_05_056`）

模块与命名空间均为 `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence`。

高含硫天然气已达标，销售额或销售数量的准确性还待核实。能否据此排除减征？如果两条天然气门槛均未达到，答案有何变化？

核算证据不足时，已达标的天然气项目可以保留待查，两条数值门槛都未达到的项目则能排除。把单独核算和准确提供分别接入天然气与衰竭期矿山的原有减征判断，同时检验连续生产、地方权限及储量比例的排除条件。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditions.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第5条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L14) | 连续生产自用 | 最终产品不应税、自用产品并非直接材料、未构成最终产品实体，任一已证即排除本例外。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.continuous_use_excluded_iff` |
| [第16条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L19) | 单矿山储量标准 | 仅当原设计储量为正，且设计年限至多十五年或剩余储量超过两成，才返回明确不符。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.reserve_failed_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L27) | 天然气减征 | 硫化氢低于每立方米三十克且水深不超过三百米，或核算不合格，排除这两条减征路径。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.gas_excluded_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L36) | 衰竭期矿山减征 | 衰竭资格、核算、其他限制条件任一已证不符即排除。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.mine_excluded_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L41) | 地方减免权限 | 法定重大损失和开采共伴生矿、低品位矿、尾矿四项事由都已排除，才排除省级决定依据。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.provincial_ground_excluded_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L47) | 减免项目核算 | 确定未单独核算或不能准确提供适用的销售额或销售数量，均可排除核算合格。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.records_failed_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L52) | 天然气减征待查 | 至少一条门槛已达，核算两项都没有被排除且至少一项未明，才保留待查。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.gas_pending_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L60) | 矿山减征与核算 | 其他限制待查时，任一核算要求查实不符，仍可排除矿山减征。资格、核算和限制逐项追溯。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.mine_with_records_excluded_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L67) | 含量与水深临界值 | 含量不足且核算准确性待查，水深从三百米增加一厘米时，由排除转为待查。 | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.depth_opens_pending_claim` |

第5条自用及矿山限制沿用[财政部、税务总局公告2025年第12号](https://jiangsu.chinatax.gov.cn/art/2025/11/12/art_23636_11221.html)第六、八部分，自2025-12-01施行，已处理事项不调整。第6条天然气只核高含硫和深水两种情形，含量用毫克每立方米，水深用厘米。单矿山设计年限用整月，储量同单位，均取确值。原设计可采储量不明按剩余年限，标准选定后不得变更。申报材料、累计限额和重复享受限制另核。第7条只判定省级决定范围。
