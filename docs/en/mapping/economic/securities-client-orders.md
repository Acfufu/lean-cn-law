## Securities brokerage orders, trading restrictions and records

Module `CnLaw.Semantics.Economic.SecuritiesBrokerage.ClientOrders`, namespace `CnLaw.Semantics.SecuritiesBrokerage.ClientOrders`.

[PRC Securities Law](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html) (`cn_03_013`), revised and promulgated 2019-12-28, effective 2020-03-01. On 2026-12-19 the quoted passages matched the fixed mirror `lexifina/china-law@8cfb75cf/法律/证券法`. The Beijing municipal government lists the text as valid. The search found no subsequent revision or repeal adopted after 2026-08-28.

| Provision | Test and boundary | Proof |
| --- | --- | --- |
| 131(1) | A commercial bank deposit fails the test if the settlement funds are not held in a separate account in the client’s name. | `broker_custody_joint_test` |
| 132(1) | For brokerage business, check availability of the standard order form separately from the duty to record orders placed by other means. The latter can arise even when the form is missing. | `broker_intake_scope` |
| 132(2) | Order records must be kept at the securities firm. Uncertainty about storage location leaves the duty intact. | `broker_record_location` |
| 133(1) | For accepted orders, no execution means no duty under this clause to prepare and deliver a trade report. Unverified execution leaves that duty unresolved. | `broker_report_after_fill` |
| 134(2) | The prohibition requires permission to participate in the firm’s name and direct access to centralized trading under that permission. No completed trade is required. | `broker_name_direct_access` |
| 135(1) | A promise by the firm of trading returns or compensation for trading losses suffices. Ruling out one while the other remains unknown leaves the result open. | `broker_promise_either` |
| 136(2) | Private contact alone does not establish that an employee privately accepted a client’s securities order. Private acceptance suffices without execution. | `broker_employee_private_order` |
| 137(2) | For order records, the minimum is inclusive. Count full calendar years covered by the retention arrangement. 19 falls short, 20 and 21 qualify, and missing duration leaves the test open. | `broker_record_floor`, `broker_term_missing`, `broker_retention_neighbors` |
| 132(1–2), 133(1), 137(2) | An accepted order placed by other means remains unfilled with 19 years of planned storage. Recording and retention are required, no trade report is due, and the term falls short. Execution alone changes only the report duty. | `broker_order_outside_scope`, `broker_order_unknown_term`, `broker_fill_changes_report_only` |

Each test takes a separate scope finding. A wrong or unverified actor or scenario leaves the result unresolved. Conflicting evidence must be marked unresolved at input. Other facts can decide a conjunction or disjunction independently. The model checks only the listed duties and prohibitions. It does not calculate expiry dates, authorize destruction, determine liability or infer a statutory defect.
