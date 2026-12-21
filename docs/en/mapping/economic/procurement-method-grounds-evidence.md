## Alternative procurement grounds and the cumulative supplement cap

[Official text in Chinese](https://www.sac.gov.cn/xxgk/flfg/art/2015/art_554940d0594a40a6a877dfebf36f9f44.html) · version effective 2014-08-31 · `cn_05_032`

Module and namespace are both `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence`.

The proofs distinguish a failed route from incomplete evidence. They feed the cumulative supplement result into the single-source model and test the boundary one fen beyond the limit. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGrounds.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 29](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L14) | The cost ground and at least one element of the special procurement ground must fail. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.invitation_excluded` |
| [Art. 29](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L19) | Without a special feature, unresolved costs remain decisive regardless of supplier range. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.costs_pending` |
| [Art. 30](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L22) | The three tender failure paths and all other grounds must fail, including the compound specification ground. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.negotiation_excluded` |
| [Art. 30](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L30) | With complexity confirmed and specifications clear, uncertainty about requirements alone can keep negotiation open. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.requirements_decide` |
| [Art. 31](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L35) | Excess cumulative cost, lack of both needs or no need to retain the supplier defeats the supplement route. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.addition_excluded` |
| [Art. 31](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L43) | When continuity is required but retaining the supplier is unresolved, one additional fen changes unknown to false. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.one_fen_with_missing_evidence` |
| [Art. 31](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L50) | All three alternative routes must be excluded, including the compound emergency ground. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.sole_excluded` |
| [Art. 31](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L55) | An over-cap supplement does not resolve the unique supplier or emergency route. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.after_excess` |
| [Art. 32](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L60) | At least one of the five conditions must be known false to exclude quotation requests. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.inquiry_excluded` |
| [Art. 32](../../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L65) | With goods and both uniformity conditions established but stock unresolved, only a negative stability fact rules out quotation. | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.stock_pending` |

These tests concern goods or services, and only goods for quotation requests. Other procurement procedures, factual links and the existence of a real transaction remain external. Amounts are verified integer fen.
