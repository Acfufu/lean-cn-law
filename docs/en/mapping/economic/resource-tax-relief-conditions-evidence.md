## Resource tax reductions with missing accounting evidence or failed thresholds

[Official text in Chinese](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/zys/202005/t453526.html) · version effective 2020-09-01 · `cn_05_056`

Module and namespace are both `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence`.

Unverified reporting accuracy can leave gas relief open if one threshold is met. Missing both thresholds excludes these routes. The proofs pass separate accounting and accuracy evidence through the gas and mine tests and also address own use, provincial authority and reserve ratios. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditions.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 5](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L14) | The own-use exception fails if the final product is outside the tax, the input is indirect or it does not form part of the product. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.continuous_use_excluded_iff` |
| [Art. 16](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L19) | A definite failure requires positive design reserves and either a design life of at most fifteen years or remaining reserves above 20%. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.reserve_failed_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L27) | Both gas routes fail if hydrogen sulphide is below 30 g/m³ and depth is at most 300 m, or if accounting fails. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.gas_excluded_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L36) | Failure of the selected depletion test, accounting or other restrictions excludes this reduction. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.mine_excluded_iff` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L41) | All four grounds must be excluded, covering qualifying major loss and extraction of associated or coexisting ores, low-grade ores and tailings. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.provincial_ground_excluded_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L47) | No separate accounting or inability to provide the applicable sales value or quantity accurately defeats the records check. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.records_failed_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L52) | Gas relief is unresolved exactly when a threshold is met and at least one accounting fact is open with neither ruled out. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.gas_pending_iff` |
| [Art. 8](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L60) | Either accounting failure defeats mine relief even with other checks open. The test traces each exclusion to its input. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.mine_with_records_excluded_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/ResourceTax/ReliefConditionsEvidence.lean#L67) | Below the sulphur threshold, moving one centimetre past 300 m changes failure to unresolved if accuracy remains open. | `CnLaw.Semantics.Economic.ResourceTax.ReliefConditionsEvidence.depth_opens_pending_claim` |

For own use and mine restrictions see sections VI and VIII of [Announcement No. 12 of 2025](https://jiangsu.chinatax.gov.cn/art/2025/11/12/art_23636_11221.html), effective 2025-12-01 without reopening settled matters. Use exact values in mg/m³ and cm for the two gas routes, whole months and consistent reserve units per mine. Use remaining life if design reserves are unknown. The chosen criterion is binding. Verify records, cumulative limits and repeated claims separately. Article 7 concerns provincial authority only.
