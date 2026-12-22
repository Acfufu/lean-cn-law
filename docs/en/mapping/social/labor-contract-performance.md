## Who must perform and pay when employment contract validity changes?

Module `CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay`, namespace `CnLaw.Semantics.Social.LaborContractPerformance.ContinuityAndPay`.

[Labor Contract Law of the People's Republic of China](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201307/t20130701_780700.html) (cn_06_018), amended and promulgated on 2012-12-28, amendment effective 2013-07-01. On 2026-12-19 we checked the quoted passages against the Beijing municipal government text and found them identical to the pinned mirror `lexifina/china-law@8cfb75cf/法律/劳动合同法`. We found no later revision, amendment or repeal adopted after 2026-08-28. The [2026-11-06 decision amending fifteen laws](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) did not affect this law.

Each check concerns the employer and worker under one contract. For wrong parties, uncertain applicability or conflicting records, the caller must flag scope as negative or unresolved. The result then stays open. Within scope, affirmative, negative and unresolved findings are distinct. A negative applies only to the condition tested.

| Provision | Boundary | Lean proof |
| --- | --- | --- |
| 27 | The remaining terms survive partial invalidity if unaffected. Failure to establish this route leaves their validity open. | `lcp_remainder_path` |
| 28 | Confirmed invalidity and work done trigger payment. Pay for either the same or a similar post at that employer can serve as a reference. Absence of both does not defeat the duty. Reference availability is assessed only after the trigger is established. | `lcp_work_pay_trigger`, `lcp_reference_available`, `lcp_reference_inapplicable` |
| 29 | For terms preserved under Article 27, check each party’s omissions separately. If only the employer omitted a duty, only the worker performed fully. Unresolved validity leaves both assessments open. | `lcp_separate_performance` |
| 30.1 | Determine the amount and deadline for one payment under the contract and national rules. Count only payments by that deadline, in integer fen. A shortfall of 1 fails, equality or 1 extra passes. Zero due or either amount unknown leaves the check open. | `lcp_pay_pending`, `lcp_pay_exact`, `lcp_pay_cent_edges` |
| 31 | Check quota compliance, direct or disguised coercion, and employer-arranged overtime separately. Even without coercion, arranged overtime triggers the pay requirement under national rules. | `lcp_overtime_checks`, `lcp_no_pressure_still_pay`, `lcp_overtime_outside` |
| 34 | Merger, division or another independently qualified event preserves the original contract. A known division suffices even if the successor is unknown. Check separately whether the candidate employer succeeded to the rights and obligations. | `lcp_continuation_path`, `lcp_successor_check`, `lcp_succession_outside` |

Partial invalidity alone does not establish confirmed invalidity of the contract. This study does not calculate Article 28 remuneration, model Article 30 paragraph 2 payment orders or decide Article 31 overtime rates and compensatory leave effects. Other events and actual succession under Article 34 require external findings. The checks supply no basis for finding a conflict of norms.
