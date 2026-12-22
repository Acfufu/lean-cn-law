## 城建税两税分别核对时，区分时点缺失、错配与扣缴缺口

[《中华人民共和国城市维护建设税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193055/content.html)（2021-09-01 起施行的版本，`cn_05_057`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence`。

消费税与对应城建税的发生时点尚待查明，增值税一侧已经查实错配。两项合并核验能否直接判为不符合？

两项均适用时，任一项已证发生时点不同或未同时缴纳，就能排除合并符合。时点缺失本身不足以排除。证明把原来要求时点齐全的肯定条件扩展到任意证据，并分别刻画主体、授权、报备及扣缴缺口何时可排除。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTiming.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L14) | 境内纳税主体 | 只有境内缴纳增值税、消费税均被排除，才能排除该主体条件。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.taxpayer_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L18) | 减免授权 | 法定需要或适用情形已排除，任一项即足以排除授权条件。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.discretion_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L23) | 减免规定备案 | 确认尚未作出规定或确认已报备，均可排除报备缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.reporting_gap_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L28) | 一项主税与城建税 | 须有可核的同一发生时点，并确认同时缴纳。两边时点都缺失也不能认定一致。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_established_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L35) | 单项已排除 | 两时点已知且不同，或查实未同时缴纳。任一事实即可排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L41) | 合并确认 | 两项主税各有一组已核实的相同时点和同时缴纳事实。组间无需同日。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_established_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L49) | 合并排除 | 可逐项定位是哪一组发生时点错配或未同时缴纳。另一组缺证不妨碍排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L57) | 只补入错配时点 | 两侧均缺时点、同时缴纳都待查时，补入增值税一组的不同发生时点即从待查转为排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.partial_dates_reveal_failure` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L66) | 扣缴主体 | 两项主税扣缴义务均被排除，才排除扣缴身份。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.agent_negated_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L70) | 增值税侧缺口 | 确认有增值税扣缴义务并查实未同时扣缴对应城建税。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_established_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L75) | 排除增值税侧缺口 | 无增值税扣缴义务或已同时扣缴对应城建税，均可排除本侧缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_negated_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L80) | 排除消费税侧缺口 | 只看消费税扣缴义务与对应城建税的同时扣缴事实。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.consumption_gap_negated_iff` |

按第1条只核境内缴税主体，第3条不征收的税额另核。第6条由外部认定法定需要、适用情形、国务院规定和向全国人大常委会备案的事实。第7条限普通应税场景，依[国家税务总局公告2021年第26号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html)第五项核实同一缴纳地点、同一缴纳期限内一并缴纳，免抵税额另核。第8条各侧履行核验限主税已扣缴且有对应城建税应扣缴，未到核验时点的履行证据留待查明。
