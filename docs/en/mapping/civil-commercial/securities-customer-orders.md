## Brokerage orders, trade reports and record retention

Module `CnLaw.Semantics.CivilCommercial.SecuritiesBrokerage.CustomerOrders`, namespace `CnLaw.Semantics.SecuritiesBrokerage.CustomerOrders`.

The [Securities Law of the People’s Republic of China](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. The cited passages in the [securities regulator’s text][pdf] match the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`.

| Provision | Check | Proof |
| --- | --- | --- |
| 132(1) | For a broker, omission under this sentence requires another order method and no record. An existing record rules out this omission even if the method is unknown. | `broker_record_omission_iff` |
| 132(2), 133(1) | Once the firm accepts a customer order, it must retain the order record even without a fill. Actual custody is checked separately. Execution triggers preparation and delivery of the trade report. Uncertainty about execution affects only this trigger. | `broker_unfilled_custody`, `broker_order_scope` |
| 133(2) | Statements confirming trades and results require accurate entries and matching balances. Matching balances alone leave the check open if accuracy is unknown. | `broker_statement_checks` |
| 134(2) | The prohibition covers permission for another to participate directly in centralized securities trading in the firm’s name. Execution is unnecessary. | `broker_direct_access_iff` |
| 135 | Either a promise of returns or a promise to compensate trading losses suffices, even if the other is unknown. | `broker_customer_promise_iff` |
| 136(2) | A firm’s practitioner must not privately accept a customer’s securities order. Private contact leaves the finding open if acceptance is unknown. | `broker_private_order_iff` |
| 132(1), 133(2), 134(2), 135, 136(2) | Each check remains open unless its own actor and context are established. | `broker_unverified_capacity` |
| 137(2), 132(2) | The minimum includes equality. Proposed terms containing 19, 20 and 21 full calendar years respectively fail, meet and meet the minimum for order records. Missing years or unconfirmed scope leave the result open. | `broker_retention_years`, `broker_term_unknown` |

Actor, context and facts are verified externally. Conflicting evidence on a fact is entered as unknown. A negative result excludes only the condition tested. Private acceptance by staff does not establish acceptance by the firm. Dates, performance of reporting duties, permission to destroy records, firm liability and penalties are outside scope.

[pdf]: https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf
