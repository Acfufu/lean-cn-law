## 防沙治沙法中验收状态对责令改正与拟并罚金额核验的影响

[《中华人民共和国防沙治沙法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml)（2018-10-26 起施行的版本，`cn_07_012`）

模块与命名空间均为 `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence`。

治沙任务已经完成，尚未验收和找不到验收记录有何差别？如果按方案治理的情况已查明，哪一种证据还会影响第41条的判断？

分别核对营利性治沙的方案义务、验收后的两项义务和两种违法事由。原证明已区分继续治理义务待核与未触发。仅凭发证义务的成立条件，仍可能把验收资料缺失误判为已排除发证义务。再将违法判断接到机关资格和以分计的拟并罚金额，检验哪一环已足以排除适用。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Ecology/Desertification/Treatment.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第28条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L14) | 未违反第一款 | 已排除营利性，或已查明按方案履行。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.planBreach_negated_iff` |
| [第29条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L18) | 发证义务未触发 | 尚未验收或验收不合格，任务完成状态不改变该结论。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.certificate_negated_iff` |
| [第29条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L22) | 继续治理义务未触发 | 尚未验收或验收合格。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.continuation_negated_iff` |
| [第29条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L26) | 两项都待核 | 只有验收情况未知时两项都待核，申请义务仍单看任务完成情况。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.inspection_evidence_gap` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L32) | 两种事由均排除 | 先排除方案违反，再看尚未验收、验收合格、按要求继续治理三项是否至少具备一项。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.violation_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L39) | 责令停止、限期改正 | 该机关不具资格或两种事由均被排除，任一即足以否定该项触发。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.order_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L45) | 按方案治理，未继续治理 | 只改变验收证据。未验收排除第二事由，情况不明保留待核，验收不合格则成立。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.inspection_changes_second_ground` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L51) | 拟罚额不合条件 | 费用已知时，责令前提被否定、低于一倍、高于三倍，任一即可排除。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.fine_negated_iff` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L60) | 把机关和违法要件带入罚额判断 | 费用查明后，拟罚金额在闭区间内仍须核准机关资格及至少一个违法事由。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.proposed_fine_conditions` |
| [第41条](../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L68) | 机关资格未明时的上界 | 已确认第一种违反。拟罚三倍仍待核，多一分就可排除，不受第二路径影响。 | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.unresolved_authority_at_cap` |

限同一项目、治理者和同一次验收。第41条第二路径沿用第29条的治理者口径，适用范围仍须复核。机关资格和费用由外部核定。只检验拟罚额能否满足法定倍数，零费用下的区间结论不决定能否实际处罚。
