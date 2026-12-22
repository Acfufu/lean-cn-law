## 环境保护税法中超标缴税与达标暂免何时同时被排除

[《中华人民共和国环境保护税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193032/content.html)（2025-10-28 起施行的版本，`cn_05_049`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence`。

检测结果缺失时，能否直接排除超标缴税和达标暂免？若已查明不属于法定处理场所，两项判断又如何变化？

以同一处理场所排放相应应税污染物为单位。单凭两项成立条件，无法排除将检测结果缺失误作两项均不适用。这里分别证明两项否定条件和同时待核的边界，并核对上游排放、固废处理及损害因果关系。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischarge.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第2条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L14) | 纳税人身份 | 地域、经营主体或直接排放任一项明确不符，即排除本条身份。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.taxpayer_negated_iff` |
| [第4条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L19) | 两种非直接排放情形 | 已排除向法定场所交付，还要排除固废贮存处置或排除设施达标，才能否定两条路径。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.indirect_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L24) | 固废操作 | 未发生贮存处置，或行为已证实符合标准，均可排除本款不合规缴税。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.improper_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L29) | 超标义务 | 主体或相应排放已否，或检测低于、等于限值，即排除超标路径。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.excess_negated_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L37) | 相应污染物暂免 | 场所或相应排放已否，或确定超过适用标准，排除这一项暂免。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.relief_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L45) | 同时排除 | 两项均被排除，恰好说明有共同前提明确不符。单靠排放比较结果无法同时排除两项。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.both_excluded_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L54) | 同时待核 | 恰在共同前提均未被否定且排放比较缺失时，两项同时待核。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.both_pending_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L62) | 资格待核但已测出超标 | 排放未被排除时，超标使暂免明确不适用，场所资格待核仍使超标义务待核。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.excess_with_unresolved_facility` |
| [第26条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L67) | 损害责任 | 直接排放纳税人的地域、主体、排放或造成损害的事实任一被排除，本条责任依据即被排除。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.damage_negated_iff` |
| [第26条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L72) | 补证因果关系 | 把因果关系从待核改成否定，责任依据恰在地域、主体与直接排放均未被否定时从待核转为排除。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.causation_changes_outcome_iff` |

第 4 条两项均未命中时，仍需另证直接排放。第 5 条和第 12 条只比较指定处理场所的两条路径，均被排除时仍需另查一般规则。设施达标和贮存、处置行为达标分别取证，本文不处理二者冲突的税款核定。
