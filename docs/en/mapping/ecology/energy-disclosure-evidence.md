## Ruling out individual energy disclosure violations and fines for refusal to correct

[Official text in Chinese](https://www.nea.gov.cn/2024-11/09/c_1310787187.htm) · version effective 2025-01-01 · `cn_07_024`

Module and namespace are both `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence`.

Publication, network access information, price data and regulatory reports are assessed separately. A fine needs refusal to correct the same violation and an amount within the statutory interval. The proofs use the [existing model](../../../../CnLaw/Semantics/Ecology/Energy/Disclosure.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 36](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L15) | Exclude supplier status or establish both publication and public query access. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.supply_negated_iff` |
| [Art. 43](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L22) | Exclude operator status or establish disclosure of both capacity and operation. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.network_negated_iff` |
| [Art. 45](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L29) | Exclude the duty or establish provision, timeliness, truthfulness and accuracy together. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.costs_negated_iff` |
| [Art. 65](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L37) | For each recipient establish either no duty or proper submission. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.reporting_negated_iff` |
| [Art. 65](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L44) | After submission to the energy authority, an omitted second report tracks the duty to that recipient. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.second_recipient_controls` |
| [Art. 72](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L49) | The four affirmative tests detect swapped grounds even when some violation still exists. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.initial_confirmations` |
| [Art. 72](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L63) | Each ground retains its own exclusion test even if unrelated findings are unresolved. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.initial_negations` |
| [Art. 72](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L77) | An amount outside the inclusive interval, an excluded violation or absence of refusal defeats this fine. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.fine_negated_iff` |
| [Art. 72](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L87) | For amounts in range and confirmed refusal, the fine retains the precise status of its own violation. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.fine_tracks_own_ground` |
| [Art. 72](../../../../CnLaw/Semantics/Ecology/Energy/DisclosureEvidence.lean#L94) | With supplier publication missing and both network disclosures made, equal amounts and refusal give opposite results. | `CnLaw.Semantics.Ecology.Energy.DisclosureEvidence.supplier_cannot_supply_network_ground` |

The applicable recipients and data quality are external facts. The ordinary Article 72 range includes both RMB 100,000 and RMB 200,000. Amounts use integer fen. Discretion and general exemptions remain outside scope.
