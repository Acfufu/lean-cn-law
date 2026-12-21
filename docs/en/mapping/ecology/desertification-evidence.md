## How inspection evidence affects corrective orders and proposed additional fines

[Official text in Chinese](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml) · version effective 2018-10-26 · `cn_07_012`

Module and namespace are both `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence`.

A completed project can await inspection, or the inspection record can be unavailable. The proofs separate those cases across both duties and both grounds for a corrective order, then check the proposed fine in fen. The earlier proof distinguishes an unresolved duty to continue treatment from an excluded one. The positive test for issuing a certificate alone would allow missing inspection evidence to rule out that duty. The proofs use the [existing model](../../../../CnLaw/Semantics/Ecology/Desertification/Treatment.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 28](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L14) | The first ground is excluded by absence of a profit motive or compliance with the plan. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.planBreach_negated_iff` |
| [Art. 29](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L18) | Only pending and failed inspections rule out the duty to issue a certificate. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.certificate_negated_iff` |
| [Art. 29](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L22) | Only pending and passed inspections rule out the duty to continue treatment. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.continuation_negated_iff` |
| [Art. 29](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L26) | Both later duties are unresolved exactly when inspection evidence is unknown. Applying still depends on completion. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.inspection_evidence_gap` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L32) | Exclude the plan breach and establish pending inspection, a pass or compliance with further treatment. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.violation_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L39) | Either lack of competence or exclusion of both grounds defeats this order. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.order_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L45) | With the plan followed and no further treatment, pending, unknown and failed inspections give three distinct results. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.inspection_changes_second_ground` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L51) | With known cost, exclusion of the order, a fine below cost or one above triple cost suffices. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.fine_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L60) | An in-range proposal still requires a competent authority and at least one established ground. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.proposed_fine_conditions` |
| [Art. 41](../../../../CnLaw/Semantics/Ecology/Desertification/TreatmentEvidence.lean#L68) | For an established plan breach and uncertain competence, triple cost remains unresolved while one fen more is excluded. | `CnLaw.Semantics.Ecology.Desertification.TreatmentEvidence.unresolved_authority_at_cap` |

One project, operator and inspection are assumed. The second ground uses the operator in Article 29, subject to legal review. Competence and assessed costs are external inputs. A numerical match, including a zero base, does not decide whether to impose a fine.
