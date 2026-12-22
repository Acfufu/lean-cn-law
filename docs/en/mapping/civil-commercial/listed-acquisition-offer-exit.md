## Listed company acquisitions, trading restrictions and shareholder exit

Module `CnLaw.Semantics.CivilCommercial.ListedAcquisition.OfferAndExit`, namespace `CnLaw.Semantics.ListedAcquisition.OfferAndExit`.

The [Securities Law of the People's Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The six provisions match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. A search of official sources on 2026-12-19 found no amendment or repeal adopted after 2026-08-28.

Each assessment concerns one phase of one acquisition. The route may change. An acceptable agreed duration does not establish that a trade falls within the offer period. Missing or conflicting evidence stays unresolved. No liability is inferred for an actor outside the relevant class.

| Article | Conditions and effects | Theorems |
|---|---|---|
| 62 | Investors may use an offer or agreement. Other routes require evidence of legality. An unidentified route or missing evidence for another route leaves the result open. | `acquisition_route_scope` |
| 67 | The agreed term must be at least 30 and at most 60 days. Terms of 29 and 61 days fail, while 30, 31, 59 and 60 pass. Missing duration remains unresolved. | `offer_days_range` `offer_days_neighbors` |
| 70 | Only a confirmed offeror in an offer phase is assessed. Sales of target shares are barred during the period. Outside it these bars do not apply. If timing is unknown and the purchase conforms in both respects, the sale remains unresolved and neither purchase reading triggers. | `takeover_bans_scope` `takeover_bans_active` `takeover_bans_timing` |
| 70 | With both facts known, the readings differ during the offer exactly when one restriction is breached. Using a different form on unchanged terms is a witness. | `takeover_purchase_divergence` `takeover_single_departure` |
| 72 | The parties may temporarily entrust the agreed shares to a securities registration and clearing institution and deposit funds in a designated bank. Failure to match this optional package does not establish illegality of either step. | `takeover_custody_package` |
| 74(1) | At expiry, failure of the share distribution test requires the exchange to delist. Remaining holders have a right to sell on the offer terms with a corresponding duty to buy. Missing terms leave the comparison with a proposed sale open. | `takeover_delisting_trigger` `takeover_residual_right` |
| 74(2) | After completion the target must change form if it no longer meets the requirements for a company limited by shares. Delisting can occur while those requirements remain satisfied. | `takeover_conversion_trigger` `takeover_delist_without_conversion` |
| 75 | The acquirer's target shares are locked for 18 calendar months after completion. Missing or invalid dates and dates on or before completion remain unresolved. Proofs cover the last day and 1 day either side. For completion on 2022-08-31, 2024-02-29 is inside and 2024-03-01 outside. | `takeover_lock_missing` `takeover_lock_invalid` `takeover_lock_window` `takeover_lock_neighbors` |

### Question for legal review and limits

Article 70 links form and terms with “和” (and). Independent prohibitions would prevent evasion by changing form alone. If both qualifiers describe one purchase cumulatively, both departures are needed. Article 38 of the [listed company takeover measures published by the securities regulator](https://www.csrc.gov.cn/csrc/c106256/c1653983/content.shtml) (2020 revision) uses the same conjunction and describes the interval after announcement and before expiry. Both readings remain open. The comparison establishes no legislative defect.

The model tests the statutory conditions alone. Check the measures separately for competing offers under Article 37, the reasonable exercise period in the acquisition report before completion under Article 44, and transfers between entities under the same actual controller under Article 74, subject to Chapter VI. The Article 75 calculation excludes completion day and includes the corresponding day in the final month or its last day if necessary. It omits extensions. An expired window alone does not authorize transfer.
