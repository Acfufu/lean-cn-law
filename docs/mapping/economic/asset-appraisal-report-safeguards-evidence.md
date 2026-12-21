## 评估报告签章、人员资格与档案期限的否定条件

[《中华人民共和国资产评估法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4a57124de6414b9eb2db48bfcdaef0c3.html)（2016-12-01 起施行的版本，`cn_05_047`）

模块与命名空间均为 `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence`。

签名人数已足但业务性质仍待核，哪些事实能直接排除合规？机构审核和档案保存的判断是否也要等业务定性？

分别检验承办人数、评估师签名、机构印章与方法限制。一般人数已经不足时，法定评估属性未明也可作出否定判断。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguards.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第27条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L14) | 签名与机构印章 | 签名总数不足两人或确认未盖章，可直接排除一般签章条件。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.signature_failure` |
| [第27条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L24) | 印章待核 | 只有人数达标且印章待核时，签章状态才待核。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.signature_open` |
| [第24条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L34) | 指定人员不足 | 指定总数不足两人时，改变业务属性或签章不能补足。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.assignment_veto` |
| [第28条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L39) | 法定评估 | 指定的相应专业评估师不足、评估师签名不足和未盖章均可单独否定。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.statutory_failure` |
| [第28条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L50) | 业务属性未明 | 普通门槛已满足但专业人数不足时，结果随业务属性反转。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.status_matters` |
| [第26条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L57) | 选择方法数量 | 零种一定失败。选一种却不适用例外，或选多种却受单一方法限制，也不相容。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.method_failure` |
| [第26条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L65) | 内部审核 | 未审核和方法数量不合要求可以各自决定否定结论。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.review_failure` |
| [第26条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L70) | 例外已核实 | 选用一种方法仍须单独审核，改用两种也不满足只能选一种的限制。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.single_vs_multiple` |
| [第29条](../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L74) | 保存期限 | 保存不足十五年一律不足。十五年至未满三十年间须确认属于法定评估才判不足。 | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.retention_failure` |

沿用原模型对人员类别、实际承办及签章事实的认定。只判断方法数量与限制是否相容，不评价选用方法是否适当。保存年数按已经核实的完整年数输入。
