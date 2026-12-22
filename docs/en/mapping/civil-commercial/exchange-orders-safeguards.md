## Orders, settlement and safeguards in exchange trading

Module `CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards`, namespace `CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards`.

The [Securities Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [securities regulator’s database](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335) lists it as in force. A search on 2026-12-19 found no amendment or repeal adopted after 2026-08-28. The cited passages were checked paragraph by paragraph on the official website and match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`.

| Provision | Facts and result | Theorems |
| --- | --- | --- |
| 106 | The investor must sign with the same firm, open a real-name account there and instruct it. If writing, phone, self-service terminal and network are all ruled out, check for an actual instruction by another qualifying method. | `mandate_channels_complete`, `mandate_unlisted_route` |
| 107(1) | Opening an investor account triggers the firm's identity check. If performance is unknown, the duty stands and omission remains uncertain. | `opening_check_omission` |
| 107(2) | The ban applies when the firm makes the investor’s account available for another to use. A completed trade by that person is unnecessary. | `broker_account_supply_test` |
| 107(3) | Check independently for trading without using a real-name account. Opening one does not prove its use. | `investor_traded_without_real_name` |
| 108 | Check whether the firm acted on instructions, submitted an order under the rules and participated in centralized exchange trading. A trade result grounding its clearing and settlement responsibility is assessed separately. | `broker_execution_and_result` |
| 108 | Given an operative result, the registration and clearing institution must clear and settle both securities and funds with the firm under the rules. Registration of the transfer for the client can still be outstanding. | `clearing_legs_outstanding`, `clearing_transfer_outstanding` |
| 114(3) | For a fund held by the exchange, check failure to deposit in a dedicated account at its bank and unauthorized use separately. Even after proper deposit, use with unclear authority remains unresolved. | `fund_deposit_and_unauthorized_use` |
| 115(2) | Failure to comply with applicable lawfully made business rules in exchange trading constitutes the breach tested. It remains unaddressed only if both discipline and other self-regulatory measures are absent. Either response leaves the underlying breach intact. | `exchange_rule_breach`, `exchange_response_missing` |
| 116 | An exchange head or other worker performing trading-related duties must recuse if either personal or family interests are implicated. Without a confirmed statutory role, the interest is still tested and the duty remains unresolved. | `recusal_unverified_role`, `exchange_recusal_conditions` |

Each step concerns the same order. Missing or conflicting evidence leaves a fact unresolved. Other known facts can independently determine the result. An inapplicable or unconfirmed actor receives no determination. External checks establish whether another channel qualifies, whether a trade result governs settlement, authority to use funds, applicable rules and the scope of relatives.

Article 108 does not decide trade validity, settlement suspension or liability for delay. Article 114 does not calculate contributions. Article 115 does not assess approval of rules or select measures. Article 116 does not test actual withdrawal. Unresolved facts do not establish legislative defects.
