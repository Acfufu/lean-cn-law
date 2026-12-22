---

## When a bid loses its binding force and who pays a resale shortfall

Module `CnLaw.Semantics.CivilCommercial.Auction.BidAndResale`, namespace `CnLaw.Semantics.Auction.BidAndResale`.

The [Auction Law of the People’s Republic of China](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html) (cn_03_011) was amended for the second time on 2015-04-24. The [decision](https://www.beijing.gov.cn/gate/big5/www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201508/t20150813_781236.html) took effect on publication. On 2026-12-19 the cited paragraphs in the market regulator’s text matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/拍卖法`. A check of the [statute list](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) and searches for amendments after 2026-08-28 found no later version.

| Article and paragraph | Facts that change the result | Theorem |
| --- | --- | --- |
| 31 | The consignor must deliver to the buyer under this provision once the sale is concluded and the agreement assigns delivery to the consignor. Performance is separate. | `auction_transfer_trigger` |
| 32 | A citizen, legal person or other organization must participate in bidding. Confirmed exclusion differs from unknown status. Nonparticipation rules out bidder status even if the category is unknown. | `auction_bidder_scope` |
| 36 | Withdrawal is barred when the bid is made. A later bid 1 fen lower or equal does not release it. At 1 fen higher, release depends on a different bidder. Unknown identity leaves release open. | `auction_offer_effect`, `auction_offer_neighbors` |
| 38 | A buyer must be a bidder who acquired the lot at the highest bid. A participant who bid highest but did not acquire the lot fails the test. | `auction_buyer_scope`, `auction_participant_to_buyer` |
| 39.1 | The buyer owes payment as agreed. Default opens the breach route. Resale by the auctioneer also requires the consignor’s consent. If default is established and consent unknown, only the resale route remains open to verification. | `auction_default_routes` |
| 39.2 | Actual resale shifts both first-auction commissions to the original buyer. Missing comparable prices leave the shortfall unresolved. If paired prices are supplied but resale is denied or unconfirmed, both results await review. | `auction_resale_missing`, `auction_resale_unconfirmed`, `auction_resale_duties` |
| 39.2 | After resale with known prices, the shortfall plus the resale price equals the higher price. A drop of 1 fen costs 1 fen. Equality or a rise of 1 fen costs 0 fen. | `auction_shortfall_exact`, `auction_shortfall_neighbors` |
| 40.2 | The buyer bears a storage charge only if failure to take delivery as agreed caused that charge. | `auction_storage_causation` |
| 40.1–2 | Failure to obtain the lot as agreed lets the buyer seek breach liability from the auctioneer or consignor independently of storage charges. The claim does not determine final liability. | `auction_claim_independent` |
| 38 | The joint review of Articles 39 and 40 requires bidder status and purchase at the highest bid. If either is false or unknown, the case remains unresolved. Otherwise it evaluates payment, resale, claims and storage separately. | `auction_review_unresolved`, `auction_review_routes` |

Digits after a dot identify paragraphs. Each test concerns one lot and the stated roles. Check identity first and record conflicting category evidence as unknown. Apart from the definitions and joint review, results assume the relevant role. Prices are integer fen. Never substitute zero for an unverified bid. One pairwise comparison cannot exclude another higher bid.

Article 39 separates available routes from actual resale. Consent alone does not prove resale. First-auction commission amounts are assessed separately under the existing rules, without recalculating Article 57 rates. The model does not decide cumulative remedies, consequences of procedural defects in resale or final liability. No statutory defect is alleged.
