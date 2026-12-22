## Securities venues, real-name accounts and exchange action

Module `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.VenueAndOrders`, namespace `CnLaw.Semantics.SecuritiesTrading.VenueAndOrders`.

The [Securities Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [Ministry of Commerce database](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345) lists it as in force. On 2026-12-19 the cited passages matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. The search found no amendment or repeal adopted after 2026-08-28. The [report on the securities regulator’s website](https://www.csrc.gov.cn/xiamen/c105636/c7671104/content.shtml) describes legislative planning.

| Provision | Conditions and result | Theorem |
| --- | --- | --- |
| 97.1 | An exchange qualifies to create market tiers. Another national venue needs State Council approval. Unverified approval for that venue or an unclassified venue leaves eligibility open. The model checks only the actor, without prescribing tiers or assessing the factors. | `tier_approval_scope`, `tier_unclassified` |
| 98.1 | For a regional equity market established under State Council rules, check whether the securities were privately offered. Issuance and transfer have separate records. Providing both premises and facilities for issuance cannot cure missing facilities for transfer. | `regional_service_pair` |
| 106.1 | For an investor placing an order with a securities firm, both the brokerage agreement and a real-name account at that firm are required. The order channel is outside this check. | `order_formalities_both` |
| 107.1 | When the firm opens an account for the investor, it must check the identity information supplied. Uncertain performance leaves the omission unresolved. | `broker_review_omission` |
| 107.3 | Even with both formalities complete, the investor may trade through a different account opened without a real name. Check actual use separately without inferring lending. | `trading_account_independence` |
| 108.1 | For an order submitted by the firm in centralized exchange trading, check the investor’s mandate and trading rules. A compliant order may remain unfilled. A breach does not erase a fill. Only the factual basis for clearing and settlement is recorded. | `floor_order_requirements`, `broker_fill_separate` |
| 115.2 | Trading on an exchange under a lawfully made business rule entails a duty to comply. An unresolved breach leaves the grounds for action open. For that same applicable trading rule, a mandate cannot cure noncompliance. | `exchange_rule_trigger`, `exchange_breach_pending`, `floor_breach_link` |
| 115.2 | For a confirmed breach, either disciplinary action or another self-regulatory measure establishes a response by the exchange. Both must be ruled out to establish no response. The model does not decide whether both may be imposed. | `exchange_response_alternatives` |

Assess each actor in the same transaction separately. An actor outside scope or contradictory evidence calls for further review. A known failure defeats a conjunction even if another fact remains unknown. Falling outside Article 98 implies no prohibition here. Article 107(2), performance by the registration and clearing institution and approval under Article 115(1) are outside scope. The checks do not decide transaction validity, damages or the particular sanction.
