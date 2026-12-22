## When may a securities exchange cancel a trade?

Module `CnLaw.Semantics.Economic.SecuritiesExchange.TradingControls`, namespace `CnLaw.Semantics.SecuritiesExchange.TradingControls`.

The [Securities Law of the People’s Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The [securities regulator’s database](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335) lists it as in force. A search on 2026-12-19 found no amendment or repeal adopted after 2026-08-28. The cited paragraphs on the Beijing municipal government site match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`.

Does power to restrict trading also permit cancellation? Art. 117 refers specifically to Art. 111(2). The table tests that exception for a proposed cancellation and distinguishes quote publication, suspension, trading restrictions and exemptions from damages.

| Provision | Facts that change the result | Theorem |
| --- | --- | --- |
| 109(2) | After publication of real-time quotes, uncertain exchange permission leaves the breach unresolved. Confirmed absence of permission establishes it. | `exchange_quote_breach_status` |
| 110(1) | The listed company must abuse suspension and thereby harm investors’ lawful rights or interests. Applying alone does not establish abuse. | `issuer_suspension_abuse_status` |
| 110(2) | The exchange may decide on suspension for a listed stock under its business rules. A company request does not decide the matter. | `exchange_suspension_power_status` |
| 111(2) | Cancellation by the exchange requires a qualifying incident under Art. 111(1) causing a major anomaly in results, a major impact on orderly trading and market fairness if settled as traded, and authority under business rules. | `exchange_cancellation_status` |
| 111(3) | The exchange must have acted under Art. 111 and caused the loss. With both established, absence of gross fault confirms the exemption and uncertainty about fault leaves it open. | `exchange_incident_immunity_status` |
| 112(2) | Restricting the investor requires major abnormal trading in that account, a need for restriction and authority under business rules. | `exchange_account_restriction_status` |
| 113(1) | Major abnormal market fluctuations and business rules can support restrictions. Absence of an account anomaly does not defeat this ground, and absence of market volatility does not defeat the account ground. | `exchange_volatility_restriction_status`, `exchange_restrictions_separate` |
| 113(2) | Art. 113 separately requires action under that article and causation of loss. Gross fault defeats this exemption. Neither exemption test establishes liability. | `exchange_volatility_immunity_status` |
| 117 | For a trade under lawfully made rules, fix an incident causing a major result anomaly and rules authorizing cancellation. As material settlement impact moves from absent to uncertain to established, cancellation power follows it and the prohibition on changing the result runs in reverse. | `exchange_result_protection_status`, `exchange_settlement_impact_controls` |

Each inquiry concerns one event. Mark the first input negative for mismatched actors or objects or conflicting records, and uncertain for unverified correspondence. Both yield an unresolved result. Other facts can be established, negated or unknown. A disproved requirement defeats that ground. Missing evidence alone does not. External review supplies incident classification under the open list, applicable rules, materiality, actual action under the relevant article, causation and fault.

Only the listed clauses are tested. Art. 111(1) supplies incident context only. The tests omit resumption, deferred settlement, temporary market closure, reporting and announcement duties, and liability and gains under the rest of Art. 117. Power to cancel does not establish actual cancellation. No sufficient basis for a statutory defect or competing interpretation was identified.
