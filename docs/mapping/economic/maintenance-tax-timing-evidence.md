## 城建税两税分别核对时，区分时点缺失、错配与扣缴缺口

[《中华人民共和国城市维护建设税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193055/content.html)（2021-09-01 起施行的版本，`cn_05_057`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence`。

消费税与对应城建税的发生时点尚待查明，增值税一侧已经查实错配。两项合并核验能否直接判为不符合？

两项均适用时，任一项已证发生时点不同或未同时缴纳，就能排除合并符合。时点缺失本身不足以排除。证明把原来要求时点齐全的肯定条件扩展到任意证据，并分别刻画主体、授权、报备及扣缴缺口何时可排除。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTiming.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L15) | 境内纳税主体 | 只有境内缴纳增值税、消费税均被排除，才能排除该主体条件。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.taxpayer_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L19) | 减免授权 | 法定需要或适用情形已排除，任一项即足以排除授权条件。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.discretion_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L24) | 减免规定备案 | 确认尚未作出规定或确认已报备，均可排除报备缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.reporting_gap_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L29) | 一项主税与城建税 | 须有可核的同一发生时点，并确认同时缴纳。两边时点都缺失也不能认定一致。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_established_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L36) | 单项已排除 | 两时点已知且不同，或查实未同时缴纳。任一事实即可排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.timing_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L42) | 合并确认 | 两项主税各有一组已核实的相同时点和同时缴纳事实。组间无需同日。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_established_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L50) | 合并排除 | 可逐项定位是哪一组发生时点错配或未同时缴纳。另一组缺证不妨碍排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.paired_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L58) | 只补入错配时点 | 两侧均缺时点、同时缴纳都待查时，补入增值税一组的不同发生时点即从待查转为排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.partial_dates_reveal_failure` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L67) | 扣缴主体 | 两项主税扣缴义务均被排除，才排除扣缴身份。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.agent_negated_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L71) | 增值税侧缺口 | 确认有增值税扣缴义务并查实未同时扣缴对应城建税。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_established_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L76) | 排除增值税侧缺口 | 无增值税扣缴义务或已同时扣缴对应城建税，均可排除本侧缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_gap_negated_iff` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L81) | 排除消费税侧缺口 | 只看消费税扣缴义务与对应城建税的同时扣缴事实。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.consumption_gap_negated_iff` |

按第1条只核境内缴税主体，第3条不征收的税额另核。第6条由外部认定法定需要、适用情形、国务院规定和向全国人大常委会备案的事实。第7条限普通应税场景，依[国家税务总局公告2021年第26号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html)第五项核实同一缴纳地点、同一缴纳期限内一并缴纳，免抵税额另核。第8条各侧履行核验限主税已扣缴且有对应城建税应扣缴，未到核验时点的履行证据留待查明。

### 代扣增值税时是否也要扣城建税？

[2020-08-11 版](https://liaoning.chinatax.gov.cn/art/2020/8/11/art_5869_3435.html)第3、7、8条各第1款沿用 UrbanMaintenanceTaxRates 和 MaintenanceTaxTiming 的整款投影。按[国家税务总局公告2021年第26号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194992/content.html)第三、五、八项（2021-09-01 施行），增值税免抵税额另核。境外单位和个人向境内销售劳务、服务、无形资产，境内一方即使负有代扣代缴增值税义务，这笔税额仍不征城建税。公告作为解释依据，未独立投影。

每笔增值税或消费税分别输入来源及计税、减免等其他应缴条件。`paymentGap.expected` 核普通缴纳，包括预缴、补缴。外部核定期限首日和末日距首日天数，同日也要另核同地与一并办理。`eventGap.expected` 依次再输入本税种扣缴义务、已扣主税事件、同步扣城建税事实。未发生事件只排除截至目前该事件中的缺口，不判断未来履行或主税违法责任。缺证使用 `none` 或 `.undetermined`，排除缺口不能直接推断已经缴税。

| 条款 | 判断 | 定理 |
| --- | --- | --- |
| [第3条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L157) | 本笔应缴须为境内应税来源且其他条件成立。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.chargeable_iff` |
| [第3条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L163) | 进口货物或法定境外销售均排除两类缺口，其他证据任意。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.excluded_gaps` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L171) | 确认应缴后，发生时点错配、异地、未一并办理或任一缴纳日越界均可确认缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_gap_iff` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L181) | 其余条件齐备时，两笔缴纳日均在闭区间内才排除缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.window_clear_iff` |
| [第8条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L190) | 须本笔应缴、本税种有扣缴义务、实际已扣主税且未同步扣城建税。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.event_gap_iff` |
| [第8条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L197) | 增值税扣缴身份成立，境外销售、来源待定和境内应税产生三种结果。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.vat_agent_without_local_gap` |
| [第8条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L206) | 不征、其他条件不满足、无本项义务、事件未发生或已同步扣缴各自足以排除。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.event_gap_excluded_iff` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L215) | 缺期限待查，已证异地则能确认缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_pending_or_wrong_place` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L223) | 末日一并缴纳通过，次日两笔一起缴仍越界。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.last_day_and_next` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L244) | 无应缴额或全部时序与缴纳条件已满足，即排除缺口。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.payment_gap_excluded_iff` |
| [第7条第1款](../../../CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean#L254) | 来源未明，同一单日期限内履行完整可排除缺口，未一并办理仍待查。 | `CnLaw.Semantics.Economic.Taxation.MaintenanceTaxTimingEvidence.unknown_source_payment` |

依赖就绪后从仓库根目录复现。匿名例在第10至15日的首日仅改变是否一并办理，结果翻转。

在应缴、发生时点一致且同地的前提下，若是否一并办理待查，主税第9日缴或城建税第16日缴均超出第10至15日的期限。若仅知其中一笔在期限内，另一笔日期缺失，缺口仍待查。

同地、一并办理和主税与对应城建税义务同时发生均已证，且本笔应缴时，固定主税第10日缴纳。城建税第15日缴可排除缺口，第16日缴可确认缺口，缺日期则待核。反过来，主税日缺失时，城建税第15日缴仍待核，第16日缴已足以确认缺口。两笔缴纳日分别核对期限，一并办理须另有证据。

```sh
lake env lean CnLaw/Semantics/Economic/Taxation/MaintenanceTaxTimingEvidence.lean
```
