## Dispatch through an employer-established agency and part-time work

Module `CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime`, namespace `CnLaw.Semantics.Social.SpecialEmployment.DispatchAndPartTime`.

[Labor Contract Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) (`cn_06_018`), [amendment promulgated on 2012-12-28 and effective from 2013-07-01](https://hrss.sz.gov.cn/gkmlpt/content/5/5529/post_5529672.html). On 2026-12-19 the quotations from Articles 67–72 matched the pinned text at `lexifina/china-law@8cfb75cf/法律/劳动合同法`. The search found no further amendment adopted after 2026-08-28.

For short shifts, first identify who established the agency and where it sends workers. Hours alone cannot establish lawful dispatch. Article 28 of the [Implementation Regulations](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qrsj/fdzdgknr/lzyj/zcfg/art/2023/art_607298794a0645aca448f4f6364f1887.html) addresses establishment through investment or partnership. Article 30 bars agencies from recruiting dispatched workers on a part-time basis. Both are context only. The model leaves attribution of investment and lawfulness of recruitment to separate review.

| Article | Question and boundary | Proof |
| --- | --- | --- |
| 67 | The employer must have established the agency. Dispatch to either the employer or a subordinate unit satisfies the destination test. A disproved founding link defeats only this combination. | `self_dispatch_conditions` |
| 68 | Pay is primarily hourly. For the same employer the ordinary daily average is at most 4 hours and the weekly total at most 24 hours. Compare total minutes with 240 times the counted days and weekly minutes with 1440. Both caps include equality. An extra 1 minute in the numerator counts. | `part_time_pattern_exact`, `part_time_hour_edges` |
| 68 | The averaging period and day count require external verification. A zero denominator leaves the average unknown. With either measure missing, a failed necessary condition still defeats the ordinary test. Otherwise the result remains open. | `part_time_missing_hours`, `part_time_unknown_week` |
| 69(1), 70 | The parties may agree orally. Agreeing on probation triggers the prohibition even before performance. | `part_time_oral_and_trial` |
| 69(2) | A worker with existing contracts may contract with 1 or more employers. Interference by a later contract with performance of an earlier one is independently assessable even if the count is unknown. A count of 0 contradicts the setting and leaves both results open. | `part_time_concurrent_rights`, `part_time_contract_scope` |
| 71 | Either party may give notice at any time. Actual notice and the employer's exemption from economic compensation upon termination are separate outputs. Notice alone leaves the latter open if termination is uncertain. | `part_time_notice_effects` |
| 72(1) | Equality meets the local government hourly minimum at the employer's location. A shortfall of 1 fen fails a positive floor. Either rate missing leaves the comparison open. | `part_time_rate_exact`, `part_time_rate_missing` |
| 72(2) and both paragraphs | For the verified settlement and payment cycle, 0 means same-day payment. Both 14 and 15 days qualify, while 16 exceeds the limit even at a compliant rate. | `part_time_cycle_exact`, `part_time_pay_edges` |

The ordinary test in Article 68 does not settle individual status. Verify the averaging period, contract order, interference and actual termination independently. Under Articles 67 and 69–72, an ineligible or unverified party leaves the case outcome open. Conflicting evidence is entered as unknown for the affected fact. Overall validity, other damages and administrative sanctions are outside scope.
