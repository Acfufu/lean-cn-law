## 商标法中撤销申请事由、终止公告与无效宣告的证据边界

[《中华人民共和国商标法》](https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html)（2019-11-01 起施行的版本，`cn_03_002`）

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence`。

商标已连续三年未使用，能否据此确认申请时点已到？撤销已经生效却查不到公告日期，能否直接排除专用权终止？

按一件国内注册商标的一项核定商品分查。申请时点与连续未使用时长分别核实。只列终止的肯定条件会遗漏把公告日期不明当作尚未公告的错误。宣告无效另查专用权、既有合同及相应费用的返还。 以下定理直接调用[原模型](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellation.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L14) | 任一申请事由成立 | 通用名称独立成立，或申请时点已到且无正当理由、查明连续未使用满三年。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.application_established_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L22) | 申请事由均已排除 | 须先排除通用名称，再确认时点未到、有正当理由、已知时长不足三年中的至少一项。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.application_negated_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L30) | 二年和三年的区别 | 无正当理由时，二年只剩通用名称路径。满三年后申请时点仍未核实，不能据时长认定时点已到。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.duration_does_not_establish_filing_date` |
| [第55条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L36) | 届满且未救济这一路径 | 期限未满或已就相应决定申请复审或起诉，均排除此款生效路径。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.unchallenged_negated_iff` |
| [第55条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L41) | 终止的肯定条件 | 生效撤销及于该商品，已公告且已知公告日不晚于查询日。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.termination_established_iff` |
| [第55条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L47) | 终止的否定条件 | 撤销不及该商品、尚未公告、查询日早于已知公告日，任一足够。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.termination_negated_iff` |
| [第55条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L53) | 公告日相邻两日 | 公告已查实。前一日尚不终止，当日结论随撤销是否及于该商品而定。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.publication_day_switch` |
| [第47条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L58) | 视为自始不存在 | 无效宣告生效且及于该商品才成立，任一条件被否定即排除。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.invalidity_scope` |
| [第47条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L63) | 既有合同与返还 | 宣告前履行决定合同不受追溯这一项。未履行或不返还并未明显违反公平原则，即排除本款返还路径。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.prior_contract_and_return` |
| [第47条](../../../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkCancellationEvidence.lean#L68) | 不返还未明显违反公平原则 | 即使合同是否已履行仍待核，也可单独排除第三款返还事由。 | `CnLaw.Semantics.CivilCommercial.IntellectualProperty.TrademarkCancellationEvidence.no_manifest_unfairness` |

限2019年修正本，不适用2027年1月1日起施行的修订法。按2014年修订的《商标法实施条例》第66条第3款，申请时点单看注册公告日起满三年后这一要求。连续整年、正当理由、许可使用、救济期限和生效范围另核。公告事实与日序号须相容。合同分支以宣告无效已生效和一笔已付转让费或使用费为前提，未处理恶意致损赔偿、其他请求权或返还比例。
