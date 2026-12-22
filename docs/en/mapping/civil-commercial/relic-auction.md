## What must be checked before an auction of cultural relics?

Module `CnLaw.Semantics.CivilCommercial.Auction.RelicAuction`, namespace `CnLaw.Semantics.Auction.RelicAuction`.

The [Auction Law of the People's Republic of China](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html) (`cn_03_011`) took effect on 1997-01-01. The [second amendment](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm) was promulgated and took effect on 2015-04-24. The [National People's Congress list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8) lists this edition under civil and commercial law, item 11. A search on 2026-12-19 found no amendment or repeal adopted after 2026-08-28.

The quoted passages match both the market regulator's text and the pinned mirror `lexifina/china-law@8cfb75cf/法律/拍卖法`. The introduction to Article 12 ends with an ASCII colon on the official page and a full-width colon in the mirror. The excerpt ends at 条件.

| Article | Test and boundary | Theorems |
| --- | --- | --- |
| 6 | A non-owner with lawful power to dispose meets the requirement. Both grounds must fail for a negative result. | `auction_title_routes` |
| 7 | A ban on sale under either a law or an administrative regulation bars the asset. Even with a valid basis for disposal, both bans must be ruled out to pass the combined test. | `auction_subject_limits` |
| 8(1) | A transfer approval requirement under either a law or State Council provisions triggers a duty to complete the procedure before auction. Completion at auction is too late. | `auction_transfer_timing` |
| 8(2) | Consigned relics require prior appraisal and permission by the cultural relics authority at the auction enterprise’s domicile. Transfer approval can coexist with missing permission. | `auction_relic_omissions`, `auction_approval_no_substitute` |
| 10 | The auction enterprise must be a corporate legal person formed under both the Auction Law and the Company Law and engaged in auction activities. | `auction_enterprise_identity` |
| 12(1)(1)–(6) | All six application conditions apply. Registered capital must reach RMB 1 million. Check name, organization, domicile, charter, suitable auctioneers and other staff, compliant business rules, industry development provisions and other statutory conditions. | `auction_application_complete`, `auction_application_shortfall`, `auction_application_fen` |
| 13 | An auction enterprise dealing in cultural relics needs RMB 10 million in registered capital and personnel with specialist knowledge. From RMB 1 million up to but excluding RMB 10 million, even an applicant meeting Article 12 fails Article 13. | `auction_relic_requirements`, `auction_relic_scope`, `auction_relic_fen`, `auction_capital_interval` |

Each check concerns one item or property right. Each paragraph of Article 8 reports the duty and any outstanding pre-auction formalities separately. Timing, competent authority and lawful completion are verified externally. The model leaves open whether one document can evidence both procedures.

Both minima in Articles 12 and 13 are inclusive. Tests cover 0, 1, each threshold and 1 fen on either side. Missing capital or unresolved conflicting evidence leaves that fact undetermined. A known failure of another necessary condition still defeats the conjunction. Article 13 reports both the combined conditions and the assessment for the enterprise. The latter remains undetermined unless both enterprise status and the conduct of relic auctions are confirmed. Article 10 cannot establish that business activity by itself.

The results do not decide licence issuance, transaction validity, liability or compliance with other cultural heritage rules. The counterexamples disprove the sufficiency of the general conditions. They establish no legislative defect.
