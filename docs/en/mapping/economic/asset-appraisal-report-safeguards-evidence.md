## When an appraisal fails staffing, signature or retention checks

[Official text in Chinese](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4a57124de6414b9eb2db48bfcdaef0c3.html) · version effective 2016-12-01 · `cn_05_047`

Module and namespace are both `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence`.

Two signatures may meet the ordinary requirement while leaving the statutory route unresolved. The proofs isolate when the missing status matters and when an independent defect already rules out compliance. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguards.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 27](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L14) | Fewer than two signers or a confirmed missing seal defeats the ordinary signature check. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.signature_failure` |
| [Art. 27](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L24) | An unknown seal leaves the result open only with enough signers. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.signature_open` |
| [Art. 24](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L34) | No choice of statutory status or signature facts makes up for a short assignment. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.assignment_veto` |
| [Art. 28](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L39) | Either specialist count, the appraiser signer count or the seal can independently defeat statutory compliance. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.statutory_failure` |
| [Art. 28](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L50) | With ordinary counts met and a seal present, the specialist shortfall makes the result depend on the statutory status. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.status_matters` |
| [Art. 26](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L57) | Zero methods always fails. One without the exception or several under a single-method restriction also fails. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.method_failure` |
| [Art. 26](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L65) | A missing internal review and an incompatible count are independent failure grounds. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.review_failure` |
| [Art. 26](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L70) | If exactly one method is permitted, using one preserves the review status and using two fails. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.single_vs_multiple` |
| [Art. 29](../../../../CnLaw/Semantics/Economic/AssetAppraisal/ReportSafeguardsEvidence.lean#L74) | Under fifteen years always fails. Before thirty years, confirmed statutory status also establishes a shortfall. | `CnLaw.Semantics.Economic.AssetAppraisal.ReportSafeguardsEvidence.retention_failure` |

The original qualifications and signer counts are inputs. Method counts do not establish professional suitability. Retention periods are supplied in complete years.
