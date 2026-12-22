## Audit requests, duplicate records and orders to correct

[Official text in Chinese](https://www.audit.gov.cn/n10018889/n10137162/n10137201/c10191187/content.html) · version effective 2022-01-01 · `cn_05_021`

Module and namespace are both `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence`.

The tests separate a request outside the statutory scope from an unresolved question about the sufficiency of records already obtained. The distinction propagates to a refusal to resubmit. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequests.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 34](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L14) | Excluding financial records alone does not rule out relevant business records. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.scope_excluded` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L20) | The bar fails precisely when the channel, sufficiency or repetition condition is false. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.bar_excluded` |
| [Art. 34](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L25) | Either the material is outside scope or all elements of the duplicate request bar hold. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.request_excluded` |
| [Art. 34](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L33) | Only a false analysis or verification premise rules out this cooperation trigger. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.cooperation_excluded` |
| [Art. 36](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L37) | No audit, or none of the three system attributes applies. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.inspection_excluded` |
| [Art. 47](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L42) | All independent grounds must fail, including obstruction even if the request had no basis. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.correction_excluded` |
| [Art. 47](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L51) | With refusal alone, changing sufficiency from unknown to true rules out correction. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.refusal_tracks_sufficiency` |
| [Art. 47](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L56) | With the bar active and the records accurate and complete, obstruction alone decides the outcome. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.bar_preserves_obstruction` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L63) | Sufficiency controls the bar without displacing an established duty to cooperate. | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.separate_verification` |

Other conditions for a lawful request remain external. Obstruction and inaccurate or incomplete records are separate grounds. These proofs do not decide sanctions.
