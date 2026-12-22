## 畜牧法中销售附证、标识禁令与运输检查的否定条件

[《中华人民共和国畜牧法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_a0ccfd3dfa904c05833fbf9733c0f62d.html)（2023-03-01 起施行的版本，`cn_05_037`）

模块与命名空间均为 `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence`。

检疫证明已经缺少，标识是否依法必备却未查明，销售联查的两项结论应当怎样分别记录？

随附文件、标识禁令和检查依据各自采信不同的事实。只核对成立条件，会漏掉把标识要求未明误判为禁令不适用的情况。下表还区分进口材料互相矛盾、销售范围未确认与应备材料确定缺少。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantine.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第32条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L14) | 持证与说明文件 | 持证且未证实相冲突的无证事由，或未证实持证但法定无证事由与说明齐备，才通过材料检查。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.application_established_iff` |
| [第32条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L20) | 申请材料不符 | 确认无证，且法定原因被排除或说明文件明确未提供，才判不符。持证记录冲突时待核。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.application_negated_iff` |
| [第32条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L25) | 首次进口的评估 | 技术要求不符即否。仅以未作评估为由否定，还须确认首次进口。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.import_checks_negated_iff` |
| [第30条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L30) | 种畜禽随附文件 | 合格证明或检疫证明任缺其一即否。仅缺系谱时还须确认属于种畜。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.papers_negated_iff` |
| [第33条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L36) | 商品代仔畜、雏禽销售 | 先确认销售范围。五项中任一已证实未交付才否，适用范围未确认时保留待核。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.buyer_delivery_negated_iff` |
| [第63条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L47) | 交易标准 | 质量安全与技术要求分别核查，任一不符就不能通过，二者均符合才通过。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.trade_standards_outcomes` |
| [第63条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L54) | 标识禁令 | 应加而未加时禁令成立。无此要求或已有标识时排除本项禁令。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.mark_ban_outcomes` |
| [第63条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L61) | 联查结果不同 | 已知无标识且要求待核，缺检疫证明使文件不符，但标识禁令仍待核，与其他文件状况无关。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.papers_fail_while_ban_pending` |
| [第64条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L66) | 运输照护 | 防疫、安全、空间、饲喂、饮水五项任一明确不符即否。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.transport_negated_iff` |
| [第64条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L71) | 检查依据 | 仅在已确认属于该类检查且同时排除法律和行政法规依据时，依据检查才为否。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.inspection_negated_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L76) | 蜂群凭证运输 | 限定在已确认的国内转地放蜂运输中，凭证结果才随凭证事实取肯定或否定。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.bee_paper_outcomes` |
| [第51条](../../../CnLaw/Semantics/Economic/AnimalHusbandry/TradeQuarantineEvidence.lean#L83) | 有效期与重复检疫 | 须确认适用范围和凭规定证明运输，并确认不在有效期内，才排除该项重复检疫禁令。 | `CnLaw.Semantics.Economic.AnimalHusbandry.TradeQuarantineEvidence.repeat_ban_negated_iff` |

每个判断限于对应环节。标识禁令被排除不能推出交易整体合法。蜂群运输未确认凭规定格式证明时，模型保留重复检疫禁令为待核，不据此允许再次检疫。
