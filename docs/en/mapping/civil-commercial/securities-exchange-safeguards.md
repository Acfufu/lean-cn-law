## Securities trading methods, staff restrictions and investor protection

The [Securities Law of the PRC](https://www.csrc.gov.cn/jiangxi/c105769/c7463999/7463999/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [securities regulator’s database](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335) lists it as effective. On 2026-12-19 the cited passages matched the pinned text at `lexifina/china-law@8cfb75cf/法律/证券法`.

Module `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards`, namespace `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards`.

| Article | Test and boundary | Theorems |
| --- | --- | --- |
| 38 | Exchange trading must be public and centralized or use another method approved by the securities regulator under the State Council. Centralization alone fails without that alternative. | `exchange_method_routes` |
| 39 | Paper is expressly permitted. Another form requires a provision by that regulator. Approval of a trading method cannot establish the form requirement. | `security_form_routes` |
| 40(3) | Either an equity incentive plan or an employee share ownership plan at the securities company suffices for the plan condition. For its employees, test regulatory compliance separately for holding and selling its equity securities. A sale can remain unresolved even when holding qualifies. | `employee_equity_permission`, `employee_sale_independent` |
| 41(2) | Trading venues, securities companies, registration and clearing institutions, securities service providers and their staff must keep known trade secrets confidential. Establish knowledge of a secret and actual disclosure separately. | `trading_secret_disclosure` |
| 42(1) | Securities service providers and personnel issuing audit reports, legal opinions or comparable documents for an offering may not trade that security during underwriting or for 6 months afterward. Assess other documents separately. For a covered party, a different security rules out this bar even with missing dates. | `issue_bar_scope`, `issue_dates_missing` |
| 42(1) | Both endpoints count. Add 6 calendar months to expiry, using month end if necessary and no holiday adjustment. For expiry on 2024-08-31, the bar covers 2025-02-27 and 2025-02-28 but excludes 2025-03-01. Missing, invalid or reversed dates leave the interval unresolved. | `issue_window_invalid`, `issue_six_month_interval`, `issue_terminal_days` |
| 43 | Fee items, rates and management rules must all be public. Omission of any one defeats completeness. With full publication and unresolved reasonableness, overall compliance remains unresolved. | `trading_fee_publicity`, `trading_fee_combined` |

Each check concerns one record and one party. In Articles 38 and 39 the alternative must cover the actual method or form. Affirming both categories, or treating the same party as both an institution and its employee under Article 41, calls for review. Unconfirmed scope leaves the individual assessment unresolved. Independently decisive facts remain effective despite missing evidence elsewhere.

Article 40(3) applies the employer limitation to both security types and tests only holding and selling. The month-end and holiday treatment in Article 42 is a calculation convention. The existing audit of nondisclosure under paragraph 2 is separate. Failure to trigger a particular bar does not establish lawful trading.
