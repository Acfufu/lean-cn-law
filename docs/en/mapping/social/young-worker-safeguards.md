## Does a young worker need periodic exams without a hazardous assignment?

[Labor Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d9aa750028b14b99a776cb93726a360d.html), Articles 58(2), 64 and 65, second amendment effective 2018-12-29, `cn_06_010`.

Module `CnLaw.Semantics.Social.Labor.YoungWorkerSafeguards` · Namespace `CnLaw.Semantics.Social.Labor.YoungWorkerSafeguards`

Yes. Suppose a worker just turned 16 and the employer cancelled a proposed assignment involving grade IV physical exertion. The job remains prohibited. Without an actual assignment there is no breach of this prohibition. If a periodic health exam was due and the employer missed the deadline, that omission still counts.

| Provision | Inputs and result | Theorems |
| --- | --- | --- |
| Article 58(2) | Use completed years at the review date. Ages 16 and 17 qualify. The worker leaves this category at 18. An unknown age remains unresolved. | `young_iff`, `outside_iff`, `unknown_age_iff` |
| Article 64 | Check underground mining, toxic or harmful work, grade IV physical exertion under national rules and other prohibited work separately. Any one bars the assignment for a young worker. A breach also requires an actual assignment. | `prohibition_exact`, `breach_exact` |
| Article 65 | `minorPeriodExamination` checks only the duty during the period of young worker status, regardless of the job. A missed exam requires an expired deadline and no timely exam. Before the deadline, an outstanding exam alone does not count as missed. | `duty_exact`, `missed_exact` |
| Articles 64 and 65 | An exam may be overdue without a prohibited assignment. For a 17-year-old actually assigned to work, the breach is unresolved if the first three categories are ruled out and the fourth is unknown. After the deadline, unknown exam records leave the omission unresolved. | `no_assignment_still_missed`, `pending_evidence` |

Use age at the relevant time in the period under review. Turning 18 today cannot rule out a missed exam at age 17. Two negative outputs do not rule out an exam at age 18. [Article 6(3) of the special protection rules for young workers](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201710/t20171009_780167.html) (Ministry of Labor No. 498 of 1994, effective 1995-01-01) separately requires an exam at age 18 if more than six months have passed since the last one. Check this separately. See also [Shanghai's human resources guidance](https://rsj.sh.gov.cn/tfldy_17552_17552/20250427/t0035_1423178.html).

The employment relationship and applicable edition are established. Use one worker and one review date. Ruling out all four categories excludes this Article 64 restriction even if the age is unknown. Job classification, deadlines and timely exams require external evidence. Missing evidence differs from a negative finding. The model does not calculate exam intervals or assess hiring below 16, other restrictions or penalties.
