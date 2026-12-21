## When both the excess discharge duty and temporary relief are ruled out

[Official text in Chinese](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193032/content.html) · version effective 2025-10-28 · `cn_05_049`

Module and namespace are both `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence`.

With no comparison against the applicable standard, both outcomes can remain open. A known failure of a shared condition rules out both routes. Proofs of the positive cases alone would permit missing measurements to count as exclusions. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischarge.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 2](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L14) | Taxpayer status fails exactly when territory, operator status or direct discharge is ruled out. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.taxpayer_negated_iff` |
| [Art. 4](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L19) | To rule out both routes, exclude delivery to the specified site and exclude either handling of solid waste or compliance of the facility. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.indirect_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L24) | The handling duty fails if and only if handling is disproved or the operation complies. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.improper_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L29) | An excluded facility, excluded release, or a reading at or below the limit rules out the excess duty. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.excess_negated_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L37) | Relief under this item fails exactly on a shared exclusion or a reading above the limit. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.relief_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L45) | Both outcomes are ruled out exactly when a shared condition fails, regardless of the comparison. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.both_excluded_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L54) | Both remain pending exactly when neither shared condition fails and the comparison is missing. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.both_pending_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L62) | With facility status pending and release still possible, an above-limit reading excludes relief but leaves the excess duty open. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.excess_with_unresolved_facility` |
| [Art. 26](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L67) | A failure of territory, operator status, direct discharge or causation excludes this basis of liability. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.damage_negated_iff` |
| [Art. 26](../../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxDischargeEvidence.lean#L72) | Disproving previously unresolved causation changes the outcome from pending to excluded exactly when no taxpayer condition has failed. | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxDischargeEvidence.causation_changes_outcome_iff` |

Direct discharge needs separate evidence if neither Article 4 route applies. A tax determination under other provisions remains open when both outlet routes fail. Facility standards and compliance of the actual handling are separate inputs. The proofs do not resolve conflicting assessments.
