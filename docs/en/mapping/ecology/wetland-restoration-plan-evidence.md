## Evidence for wetland restoration plans, approval and follow-up duties

[Official text in Chinese](https://www.forestry.gov.cn/c/www/gkbmgz/300024.jhtml) · version effective 2022-06-01 · `cn_07_020`

Module and namespace are both `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence`.

An approval record may lack the date of consultation. A proof of procedural compliance alone cannot distinguish unknown order from a confirmed late consultation. The checks also separate wetland grade, restoration priorities and three follow-up outcomes. The proofs use the [existing model](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/Plan.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 14](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L14) | Exclude both grades to rule out importance. Either confirmed grade rules out ordinary status. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.grade_exclusions` |
| [Art. 34](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L22) | The listing duty tracks mangrove status. Failure of the national standard can independently exclude priority for the national list. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.listing_and_national_exclusion` |
| [Art. 40](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L27) | Excluding mangrove status defeats both routes. Otherwise priority fails only when all four locations fail, and rescue fails only when severe degradation is ruled out. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.restoration_exclusions` |
| [Art. 40](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L34) | At a confirmed high marine risk mangrove site, priority holds even when severe degradation and thus rescue are still unresolved. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.priority_with_rescue_pending` |
| [Art. 42](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L40) | Either grade triggers planning. Excluding both defeats the duty. A completed plan independently excludes omission. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.plan_outcomes` |
| [Art. 42](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L49) | Failure means a known omission or two known positions showing consultation at or after approval. A missing position alone is insufficient. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.consultation_negated_iff` |
| [Art. 42](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L55) | An incorrect submission or approval authority, failed residual consultation check, or a missed or late consultation in any named sector defeats the procedure check. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.review_negated_iff` |
| [Art. 43](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L64) | The implementation check fails exactly when approval or adherence to the plan is disproved. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.implementation_negated_iff` |
| [Art. 43](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L69) | Noncompletion defeats all three combinations. Otherwise acceptance authority, passing and publication affect the first, management and monitoring the second, and evaluation need the third. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.aftercare_exclusions` |
| [Art. 43](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L78) | A positive oversight check requires completion, management and monitoring regardless of evaluation need. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.oversight_iff` |
| [Art. 43](../../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L83) | After completion with management and monitoring confirmed, nondisclosure defeats the first check, the second holds, and the third follows need. | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.oversight_without_publication` |

Wetland status is assumed. Procedure checks concern existing approvals for one project. Equal positions mean confirmed simultaneity. A failed check does not decide validity. Acceptance and disclosure, management and monitoring, and a need for evaluation require separate evidence.
