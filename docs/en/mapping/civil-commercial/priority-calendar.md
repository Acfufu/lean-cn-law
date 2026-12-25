## Time to exercise construction price priority

Module `CnLaw.Semantics.CivilCommercial.Contracts.ConstructionPricePriorityPeriod`, namespace `CnLaw.Semantics.ConstructionPricePriority`.

[Article 41 of Construction Contract Interpretation I](https://www.court.gov.cn/zixun/xiangqing/282111.html) (Fa Shi [2020] No. 25) requires exercise within a reasonable period capped at eighteen months. [Civil Code Articles 200–204](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html) supply the general calculation rules. Both took effect on 1 January 2021. Supply a verified payment due date. See the [due date model](priority-due-date.md) for changes to that date.

The [calendar model](../../../../CnLaw/Semantics/CivilCommercial/Contracts/ConstructionPricePriorityPeriod.lean) addresses timeliness alone. Eligibility, amount, ranking and waiver require separate assessment. The legacy `evaluateConstructionPriority` still approximates months using relative days.

| Authority | Input and calculation | Theorems |
| --- | --- | --- |
| Art. 41, Arts. 200–202 | `rawPriorityEnd` excludes the starting day and takes the corresponding day eighteen months later, clamping to month end. An invalid due date yields an unknown result. A verified period in calendar days can shorten this limit. | `raw_cap`, `raw_shorter`, `raw_le_cap`, `invalid_pay` |
| Art. 41 | `.determined none` confirms no shorter period. Pass `.unknown .unverifiedFact` for pending review. Zero days is invalid. | `unverified_reasonable`, `zero_reasonable` |
| Arts. 203–204 | `priorityEnd` retains the raw end only for a verified statutory or contractual exception excluding rollover (`.established`). A pending exception (`.undetermined`) yields uncertainty. In its absence (`.negated`), the model checks the earlier deadline and subsequent days. Missing or conflicting calendar data yields uncertainty. Rollover preserves the reason for any unknown raw end. It may extend beyond the raw cap. | `pending_exception`, `ordinary_roll`, `no_roll`, `rolled_workday`, `missing_calendar`, `unknown_raw_end` |
| Art. 41, Art. 203 | `checkPriorityPeriod` returns unknown for an invalid exercise date or one before payment was due. Otherwise, exercise before the final day is timely and exercise after it is late. Only the final day requires a clock. Exercise at closing time or the applicable 24-hour cutoff is timely. On that day, a value outside 0–1440 minutes yields an unknown result. | `missing_date`, `unknown_end`, `non_final_day`, `last_day_clock`, `last_day_supplied_clock` |

In the [regression](../../../../CnLaw/Examples/ConstructionPricePriorityPeriod.lean), payment falls due on 2022-11-01 with no shorter period. Adding 540 days gives 2024-04-24. The calendar cap is 2024-05-01, so exercise on April 30 is timely (`interp41_calendar_gap`). Applying the sample holiday calendar moves the deadline to May 6. Verify whether rollover or a special rule applies in each case.

`exerciseMapping` maps the text of Article 41. The corpus contains the official text but lacks an independent national extraction for this article. `holidayProjection` and `clockProjection` check the two paragraphs of Civil Code Article 203 against the records for rollover and closing time. These checks do not establish the validity of an exception in a particular case.
