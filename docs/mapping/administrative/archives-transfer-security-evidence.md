## 档案移交、安全检查与举报处理的否定条件

[《中华人民共和国档案法》](https://www.saac.gov.cn/daj/falv/202006/79ca4f151fde470c996bec0d50601505.shtml)（2021-01-01 起施行的版本，`cn_04_011`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence`。

档案移交去向只核清一项、异地备份办法尚未确认适用，或者已接到举报但处理情况不明时，哪一项结论仍须待核？

移交义务尚未触发时，不能据此断定移交失败。以下证明分别给出移交、保管、接收、检查和监督各项结果的否定条件，并比较同一事项中许可与义务、接报与处理的不同状态。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurity.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第16条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L15) | 移交去向 | 主体与变动均确认后，两个合规去向均排除才否定移交。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.delivery_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L22) | 原件保管缺口 | 在适用范围内，未数字化或已妥善保管均可排除该缺口。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.originals_gap_negated_iff` |
| [第39条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L29) | 电子移交通道 | 在适用范围内，两种通道均不成立或安全性不合要求，均可否定合规。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.transport_negated_iff` |
| [第39条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L36) | 接收检测 | 档案馆接收已确认后，未检测或四项要求中任一项不合格即可否定整体合规。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.reception_negated_iff` |
| [第39条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L45) | 异地备份的两项依据 | 馆方身份确认后，非电子或非重要可排除本款许可情形。排除办法项下义务还需先核明办法适用。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.backup_negations` |
| [第39条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L54) | 许可范围已排除时的义务 | 办法适用性尚未证实，即便已排除重要电子档案，义务分量仍未定。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.backup_scope_without_rule` |
| [第42条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L60) | 信息化检查范围 | 主体、对象已核实后，依据被排除或两类事项均不涉及，才否定本项权限。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.inspection_negated_iff` |
| [第44条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L69) | 事故报告的兜底事项 | 单位适格且损毁、泄露和其他应报告情形均排除，才否定报告触发。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.incident_negated_iff` |
| [第45条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L76) | 限期整改缺口 | 双方身份确定后，未发现隐患或已经责令整改都能排除该缺口。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.order_gap_negated_iff` |
| [第46条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L83) | 举报处理缺口 | 接收者符合任一机关身份后，未接报或已及时依法处理可以排除缺口。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.handling_gap_negated_iff` |
| [第46条](../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L91) | 已经接报但办理待查 | 任一机关身份确认且接报后，处理事实未核只能确认处理义务。 | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.receipt_before_handling` |

沿用原模型对主体和适用范围的限定。第39条的许可来自法律，备份义务另以《电子档案管理办法》第27条适用为前提。第44条查单位事故报告，第46条查机关处理违法举报。否定某一履行缺口不直接证明已履行。
