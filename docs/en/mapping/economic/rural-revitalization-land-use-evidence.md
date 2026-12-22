## Evidence for rural land protection, village mergers and urban settlement

[Statutory text](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=88908) (edition effective 2021-06-01, `cn_05_060`)

Module and namespace: `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence`.

Articles 14, 38, 51, 55, 61 and 67 distinguish evidence that rules out a condition from missing evidence. For village mergers, the first result tests either defect. The second tests a counterfactual requiring both.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 14](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L15) | Either an excluded source category or an excluded destination rules out conversion from agricultural to construction land. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.construction_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L20) | A negative finding requires a non-cultivated source or exclusion of forest, garden and every residual agricultural use. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.conversion_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L26) | An area decrease or confirmed lack of quality improvement defeats the combined target, even when the other input is missing. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.preservation_failed_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L36) | A negative finding on construction of housing, occupation of cultivated land or illegality rules out this conduct. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.housing_excluded_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L41) | The conduct test is negative exactly if no merger occurred or neither defect occurred. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_conduct_excluded_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L47) | In scope, either an override of farmers’ wishes or a procedural violation establishes the first result. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_triggered_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L53) | A negative first result requires both defects to be excluded within scope. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_excluded_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L59) | The counterfactual second result requires a covered actor and local merger with both defects established. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.both_defects_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L65) | Within scope a single excluded defect rules out the counterfactual, even if the other defect remains unresolved. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.both_defects_excluded_iff` |
| [Art. 55](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L71) | Ruling out prohibited settlement conditions requires scope and exclusion of demands to relinquish any listed or residual right. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.settlement_excluded_iff` |
| [Art. 61](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L78) | Failure to increase requires valid shares over a common positive denominator and a non-increasing numerator. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.investment_not_increased_iff` |
| [Art. 67](../../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L84) | An excluded land category, absence of all qualifying planned uses or missing registration defeats parcel eligibility. | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.parcel_excluded_iff` |

The merger model covers county or township governments acting locally. The settlement model covers local governments at or above county level. Land conversion controls do not determine legality. The caller verifies residual uses and rights and comparable ratios. Parcel eligibility alone cannot establish transaction validity.
