## Tracing stamp duty values and testing exemption and filing evidence

[Official text in Chinese](https://jiangsu.chinatax.gov.cn/art/2021/6/10/art_23636_1288.html) · version effective 2022-07-01 · `cn_05_063`

Module and namespace are both `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence`.

Each returned amount must have a legally ordered source. Distinct amounts expose an incorrect price choice. Independent conditions for exclusion preserve unknowns in two exemptions, domestic venue and the overseas withholding process. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenue.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 6](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L14) | A returned value must be the settlement or, once that basis is unavailable, the amount selected by the applicable pricing rule. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.settlement_amount_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L21) | With unequal regulated and market amounts, the choice reverses when regulation is ruled out. An open pricing regime yields no amount. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.different_prices_distinguish_control` |
| [Art. 7](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L29) | A value must come from the prior trading day’s close or from face value after confirming the absence of that close. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.securities_amount_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L34) | Ineligibility or lack of buyer status suffices. Exclusion on subject matter alone requires ruling out both medicines and medical supplies. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.medical_excluded_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L40) | For an eligible buyer, a non-drug purchase tracks the supplies evidence. Verified medicines qualify regardless of that evidence. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.supplies_after_medicine_check` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L45) | This exemption fails if individual status, e-commerce operator status or an electronic order is ruled out. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.electronic_order_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L50) | A realty transfer depends on the property location. Otherwise exclude the office for entities or both signing location and residence for individuals. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.domestic_venue_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L58) | A verified residence suffices for an ordinary individual instrument. A realty transfer at the same candidate venue still tracks the property evidence. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.residence_and_realty_diverge` |
| [Art. 14](../../../../CnLaw/Semantics/Economic/StampDuty/PriceAndVenueEvidence.lean#L63) | Proven absence excludes agent withholding. Proven presence excludes self-filing. Unverified representation excludes neither. | `CnLaw.Semantics.Economic.StampDuty.PriceAndVenueEvidence.overseas_routes_excluded_iff` |

Use Article 6 for taxable contracts and transfer deeds with no stated amount, Article 7 for securities with no transfer price. Verify execution-time prices, the trading day before transfer registration, quantities and total amounts in fen externally. Article 12 covers only items 7 and 8 of paragraph 1. Check approval or filing of the nonprofit healthcare institution under section IV of [Announcement No. 22 of 2022](https://app.www.gov.cn/govdata/gov/202206/30/486707/article.html). Articles 13 and 14 here exclude securities. Domestic taxpayer type and transfer type are known. Overseas filing locations require separate review.
