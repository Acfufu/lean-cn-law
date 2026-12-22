## 能源信息义务的逐项排除与拒不改正罚款

[《中华人民共和国能源法》](https://www.nea.gov.cn/2024-11/09/c_1310787187.htm)（2025-01-01 起施行的版本，`cn_07_024`）

模块与命名空间均为 `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence`。

一类信息已公开，另一类仍待查，能否一并排除初始处理？拟罚金额越界与拒不改正未核会得到什么不同结果？

分别核对供应公示、管网公开、价格成本和部门报送。四项中任一成立可以触发处理，但罚款仍按同一项核对拒不改正及金额，不能借用其他项的违法事实。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Ecology/Energy/Disclosure.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第36条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L15) | 供应企业公示和查询 | 主体不符，或完整公示和公共查询均已落实，才排除该项违反。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.supply_negated_iff` |
| [第43条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L22) | 管网信息 | 运营主体不符，或接入和输送能力信息、运行情况都已按规定公开，才排除该项违反。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.network_negated_iff` |
| [第45条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L29) | 价格成本数据 | 无该项义务或已提供且及时、真实、准确，才能排除该项违反。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.costs_negated_iff` |
| [第65条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L37) | 两类报送对象 | 每一类都须查明无报送义务或已按规定报送。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.reporting_negated_iff` |
| [第65条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L44) | 一方已报而另一方未报 | 能源主管部门已收报时，另一类部门未收报的结论只取决于是否应报该部门。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.second_recipient_controls` |
| [第72条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L49) | 逐项触发初始处理 | 分别证明四个条目的成立条件，防止同一组事实指向错误条目而总体仍有违反。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.initial_confirmations` |
| [第72条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L63) | 逐项排除初始处理 | 供应、管网、成本、报送四类分别核对，不因其他项未明而改变本项排除条件。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.initial_negations` |
| [第72条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L77) | 拟罚款的否定条件 | 低于十万元、高于二十万元、该项违反被排除或拒不改正被否定，任一足够。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.fine_negated_iff` |
| [第72条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L87) | 违法待核且拒不改正已确认 | 金额在法定幅度内且拒不改正已确认时，罚款判断保留对应违法事实的三态。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.fine_tracks_own_ground` |
| [第72条](../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L94) | 供应与管网不能互代 | 供应未公示但管网两类信息均公开时，同一金额、同样拒不改正，两项判断不同。 | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.supplier_cannot_supply_network_ground` |

报送对象和数据质量沿用原模型的外部认定。第72条只核通常罚款幅度，按整数分计算，包含十万元和二十万元两个端点。不判断处罚机关选择、裁量或一般法减免。
