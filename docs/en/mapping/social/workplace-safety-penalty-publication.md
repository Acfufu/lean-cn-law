## When is penalty disclosure timely?

Module `CnLaw.Semantics.Social.WorkplaceSafety.PenaltyPublication`, namespace `CnLaw.Semantics.WorkplaceSafety.PenaltyPublication`.

The [Work Safety Law of the People’s Republic of China](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml) (`cn_06_016`) is cited in the [text amended on 2021-06-10, effective 2021-09-01](https://www.jyg.gov.cn/yjj/zwxxgk/zc/zcfg/art/2025/art_82287695941c47e8979e05325f794859.html). The [decision of 2026-11-06](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) took effect upon promulgation and changed only Article 8 paragraph 1 of this law, leaving all cited provisions unchanged. On 2026-12-19 the quotations in the Ministry of Emergency Management text matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/安全生产法`.

This module covers only the publicity deadline in Article 78 paragraph 2. Article 78 paragraph 1 (violation records, public announcements and joint sanctions) is outside this module. Existing main models for Articles 73, 87 and 88 are in [inspection and reporting](workplace-safety-reports.md) and [accident investigations](accident-oversight.md).

| Provision | Facts and results | Proofs |
| --- | --- | --- |
| 78.2 | After a regulator makes a penalty decision against a production or business entity, publication in the regulator's disclosure system is due within seven working days. Missing counts without a negative order test leave the result undetermined. | `safety_publication_window`, `safety_publication_missing`, `safety_publication_edges`, `safety_publication_pending` |

Article 78 paragraph 2 checks only the timing of a publication that occurred. Count from the day after the decision and include the seventh working day for "within". The elapsed full working days up to the day before publication are supplied under the applicable calendar. Publication later on the decision day counts 0; the sixth, seventh and eighth working days count 5, 6 and 7. After the seventh working day ends, the deadline has passed even if the next day is a rest day. A positive count when publication is confirmed not to follow the decision is undetermined.

A regulator is a department responsible for work safety supervision. Enter unresolved or conflicting evidence as undetermined. An incorrect or unconfirmed actor leaves the assessment for that actor open. A negative result concerns only the condition tested and establishes no exemption. These proofs do not decide case facts or individual penalties.
