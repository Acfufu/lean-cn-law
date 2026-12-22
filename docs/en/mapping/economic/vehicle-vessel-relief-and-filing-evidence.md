## Exclusions for vehicle and vessel tax relief, tax locations and vehicle document checks

[Official text in Chinese](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/ccs/202110/t460471.html) · version effective 2019-04-23 · `cn_05_044`

Module and namespace are both `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence`.

For a verified registration application, no proof of payment, uncertain exemption evidence and a check known to be outstanding, the three results are established, open and negative. The proofs separate each result and identify which combinations rule out relief grounds or a candidate tax location. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFiling.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 4](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L14) | Exclude both energy grounds and at least one requirement in each of the disaster hardship and special necessity grounds. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.national_ground_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L20) | Exclude public transport and at least one of rural ownership, primary rural use or membership in the listed vehicle classes. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provincial_class_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L26) | Once motorcycles, three-wheeled automobiles and low-speed trucks are ruled out, only public transport matters for any ownership or use evidence. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.unlisted_tracks_public_transport` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L30) | For a legal registration exception match the owner or manager, otherwise the registration or withholding location. If uncertain, both routes must match. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.location_established_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L40) | Exclude both locations in the applicable route. An unresolved registration requirement requires excluding all four. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.location_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L50) | Excluding the duty requires ruling out applications for both registration and periodic inspection. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.duty_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L55) | One application and one submitted form of proof suffice independently of verification. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provided_established_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L60) | Either both applications are absent or neither proof has been submitted. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provided_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L65) | A verified lack of checking independently excludes the final result alongside absent applications or absent proofs. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.checked_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L70) | Given registration, no payment proof and no check, only the middle result changes with exemption evidence. | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.exemption_changes_submission_only` |

Articles 4 and 5 concern authorization. Disaster hardship must be causal. Check actual measures and dates separately. Article 7 examines one candidate location and a legal exception from registration. Article 10(2) concerns a vehicle owner or manager applying to the traffic police. Submission and verified submission are scoped to that application. These tests do not establish violations, time order or final approval.
