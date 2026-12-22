## Auction Law of the PRC — inspection, highest bids and sale documents

Module `CnLaw.Semantics.CivilCommercial.Auction.SaleProcedure`, namespace `CnLaw.Semantics.Auction.SaleProcedure`.

The quotations from Articles 48–53 of the [official text](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d43e5c5380444abb9b2e4522e2e6fbcf.html) (`cn_03_011`) match the pinned mirror `lexifina/china-law@8cfb75cf/法律/拍卖法`. The original law took effect on 1997-01-01. The [second amendment](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm) was promulgated and took effect on 2015-04-24. A check of the [NPC list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8) and subsequent amendment information on 2026-12-19 found no newer edition.

| Article | Test and boundary | Theorems |
| --- | --- | --- |
| 48 | A pre-auction display of 1 day falls short. Both 2 and 3 days meet the minimum. The auction enterprise must also provide access for inspection and relevant materials. With duration unknown, either confirmed omission defeats compliance. Otherwise the result remains open. | `auction_display_known`, `auction_display_missing`, `auction_display_margin` |
| 49 | The auctioneer must announce both rules and precautions before the auction. Either omission defeats compliance. Evidence of only one announcement leaves compliance open if the other is unknown. | `auction_briefing_both` |
| 50.1, 50.2 | The auctioneer must disclose the absence of a reserve beforehand. A highest bid 1 fen below the reserve has no effect and the auctioneer must stop the auction of that lot. Equality and 1 fen above trigger neither consequence. | `auction_reserve_routes`, `auction_below_effects`, `auction_reserve_cent` |
| 51 | A sale requires clearance of the Article 50 barrier and confirmation by the auctioneer through the hammer or another public indication of acceptance. Even the hammer cannot cure a shortfall. The recorder must still sign. | `auction_sale_conditions`, `auction_sale_negative`, `auction_hammer_short` |
| 52 | The buyer and auction enterprise must sign the sale confirmation after sale. At the reserve, another public confirmation also triggers the buyer’s duty to sign the minutes. | `auction_certificate_roles`, `auction_public_at_reserve` |
| 53 | The enterprise must prepare minutes during the auction. The auctioneer and recorder sign in all cases. The buyer joins upon sale. With public confirmation, a positive reserve and an unknown bid amount, the buyer’s duty remains open while the auctioneer must sign. | `auction_minutes_roles`, `auction_missing_price` |

Each check concerns one lot in one auction. Counted pre-auction days are verified externally, with 0 for no display. Display and announcements are checked separately. Failures do not automatically invalidate a sale in this model. Bid tests under Articles 50–52 assume a highest bid exists. Amounts are nonnegative integer fen. Unknown reserve status, an unknown amount for an existing reserve and confirmed absence are distinct. A zero reserve tests arithmetic only. Even an unknown bid cannot fall below 0 fen. With no bids, Article 53 can be queried directly for an unsold lot.

Signature duties are specific to each role and article. Signing the sale confirmation is no prerequisite for sale here. The qualification of other public confirmations, liability for a mistaken hammer, agency and actual signatures require separate review. No legislative defect is asserted. Independent comparison with extracted provisions and legal review remain pending.
