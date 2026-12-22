---

## Auction violations, responsible parties and fine bases

Module `CnLaw.Semantics.CivilCommercial.Auction.Enforcement`, namespace `CnLaw.Semantics.Auction.Enforcement`.

The [Auction Law of the People’s Republic of China](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html) (`cn_03_011`) originally took effect on 1997-01-01. The [second amendment](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201508/t20150813_781236.html) was promulgated and took effect on 2015-04-24. The [list of laws in force on 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) identifies this edition. A search on 2026-12-19 found no subsequent enactment amending or repealing it. The quotations match the pinned mirror `lexifina/china-law@8cfb75cf/法律/拍卖法`.

| Article | Facts, effects and boundaries | Theorems |
| --- | --- | --- |
| 60 | Operating without a permit triggers suppression of the business, confiscation of unlawful gains and discretion to impose a fine. Confirmed zero gains leave the first trigger intact but rule out any positive amount under the multiplier. Unknown gains leave the amount test open. | `auction_permit_test`, `auction_zero_gains` |
| 62 | If the auctioneer or its staff bid directly or through a proxy, the auctioneer faces a warning and possible fine. Licence revocation also requires seriousness. A proven proxy bid by staff with seriousness unresolved triggers the warning and leaves revocation open. | `auction_insider_routes`, `auction_revocation_test` |
| 63 | Confiscation of auction proceeds requires the auctioneer to organize the auction and auction its own goods or property rights. Selling its own assets with the organizer unknown leaves the trigger unresolved. | `auction_own_asset_test` |
| 64 | Direct or proxy bidding by the consignor triggers discretion to fine. The inclusive ceiling is 30% of the sale price. At 3 fen, 1 fen exceeds it. An unsold lot supplies no price. | `auction_principal_routes`, `auction_price_ceiling`, `auction_price_neighbors` |
| 65 | First sentence only. Invalidity and liability for damages require malicious collusion between bidders or between a bidder and the auctioneer, plus resulting harm to others. Proven collusion with harm unresolved leaves the joint trigger open. | `auction_collusion_harm` |
| 66 | Discretion to fine the auctioneer requires collection and a rate violation for the same payer. Collection only from the consignor and an excessive quote only to the buyer fail this test. | `auction_collection_test` |
| 60, 62, 66 | Article 60 uses unlawful gains. Articles 62 and 66 use auction commission. The inclusive wording admits both 1 and 5 times the base. For positive bases the tests also cover 1 fen on either side of each endpoint. | `auction_multiple_exact`, `auction_multiple_neighbors` |
| 60, 62, 64, 66 | With the base missing, the amount test remains open for every proposed fine. | `auction_missing_bases` |

### Reading the results

Each assessment concerns one incident. Scope under Articles 11, 22, 23, 30 and 37 and Chapter IV, Section 4 is checked externally. For an out-of-scope actor, uncertain identity or conflicting evidence, mark scope negative or unknown. Liability then remains unresolved. Within confirmed scope, one disproved requirement defeats a conjunction and one established alternative satisfies a disjunction. Other inconclusive cases remain open. Failure of one statutory trigger gives no general immunity.

Amounts are integer fen. The amount test is independent of liability. Article 64 uses cross multiplication to preserve limits below 1 fen. A zero base permits arithmetic comparison only. A compliant amount does not compel a fine. Article 66 requires separate verification of the commission base without substituting the excess. The existing commission topic covers Article 57. This model does not recalculate refunds under Article 66 or repeat the national audit’s unsold-lot examples for Articles 63 and 64. The fine provisions in the second sentence of Article 65 remain outside the model.

Articles 11, 12 and 14 of the [auction supervision measures](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d526ba7ddd9a4f978e73ca0b2abb3c63.html) address enforcement by market regulators. Article 15 specifies 2017-11-01 as the effective date. The model retains the statutory wording and leaves jurisdiction, discretion and enforcement in individual cases open. These conditional proofs establish no legislative defect.
