## Household vehicle warranties and repeated repairs

Suppose five one-hour repairs address the same quality problem. Assume the coverage period and documents are established under each order considered separately. Neither threshold in former Article 21 is exceeded. Under current Article 24(1)(4), the consumer can choose replacement or return. Split those five visits between two problems, three and two, and neither cumulative route applies at five days.

[Former AQSIQ Order 150](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_9fba188e30944b618bfe670a00e9a1c5.html) was issued on 29 December 2012 and took effect on 1 October 2013. [SAMR Order 43](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6be7658b4a754005b6c6c25f137076ee.html) was issued on 22 July 2021 and took effect on 1 January 2022, repealing the former order under Article 42. The [model](../../../../CnLaw/Semantics/CivilCommercial/CarWarranty/Repairs.lean) uses separate sources. Applicability requires an independent assessment beyond the repair date.

Module `CnLaw.Semantics.CivilCommercial.CarWarranty.Repairs`, namespace `CnLaw.Semantics.CarWarranty`.

| Provisions | Scope | Theorems |
| --- | --- | --- |
| Former Arts. 19(2), 21 | More than 35 days across quality repairs or more than five repairs for one problem permits replacement by the seller. Exclude transport of specified custom parts and travel for off-site rescue. | `old_exchange_iff`, `old_exchange_negated_iff`, `old_whole_days`, `old_short_days`, `old_partial_days` |
| Former Art. 23 | Within coverage, replacement eligibility plus lack of both a same-brand same-model vehicle and a vehicle at least as well equipped permits return. Other grounds may establish eligibility. | `old_return_iff`, `old_return_negated_iff` |
| Current Arts. 24(1)(4), 24(3), 40 | More than 30 days or more than four repairs for one problem permits the consumer to choose replacement or return. Exclude qualifying custom-part transport, traction battery transport and rescue travel. | `new_choice_iff`, `new_choice_negated_iff`, `new_net_days` |
| Both orders | Fifth repair with at most 35 days under the former rule, conflicting records and excessive deductions. | `fifth_visit`, `unresolved_records`, `inconsistent_time` |
| Time records under former Art. 21(2) and current Art. 24(3) | Check the sum of exclusions against elapsed time. Missing elapsed time, custom-part transport or rescue travel leaves both calculations open. Only the current rule requires the separate battery transport field. | `old_excess_time`, `new_excess_time`, `missing_common_time`, `missing_battery_time` |
| Former Art. 21 and current Arts. 24 and 40 | Sum the days counted for each repair. Missing time affects the sum. Missing issue groups affect the count for the same problem. | `cumulative_some_iff`, `cumulative_none_iff`, `peak_none_iff` |

### What changes when the second duration is longer or unknown?

Assume all eligibility and document conditions hold. Two repairs concern different problems. After exclusions and conversion to days, the first repair accounts for 16 days. A second repair of 14 days brings the total to exactly 30. The current rule requires more than 30. A second repair of 15 days brings it to 31, enough for the current choice of replacement or return but insufficient for replacement under former Article 21. If the second duration is unknown, the first 16 days alone cannot rule out the claim.

With all prerequisites established, either threshold suffices. Exclusion on the numbers requires both totals to be known and within their limits. A repair claim outside the coverage period fails this route even if the total duration is unknown. Under former Article 23, availability of either kind of replacement vehicle rules out that return route. Uncertainty about availability alone cannot do so.

Suppose a 60-minute repair includes 10 minutes of custom-part transport and 20 minutes of rescue travel. With another 29, 30 or 31 minutes of non-overlapping traction battery transport reported, the current calculation gives one day, zero days or a record requiring review, respectively. An unknown battery duration also requires review. The former calculation gives one day in all four cases. These checks flag inconsistent or incomplete evidence. They do not determine liability.

### Evidence and limits

- Verify the actual replacement and return period under former Article 17 or current Article 18, separately from repair coverage. The minimum runs for two years or 50,000 km, whichever comes first. The former rule starts at invoicing. The current rule uses delivery if dates differ. Check extensions and restarts after replacement. Verify invoice and certificate conditions, including continued rights after applying for a replacement certificate under former Article 27. Current Article 14 permits reissue. The Article 19 waiver for repairs is not automatically extended to Article 24.
- Include only quality repairs for this vehicle and period. Deduplicate by actual event. Conflicting copies or incomplete lists require review. Count each problem once per event and time once overall. Unknown grouping or time leaves that aggregate open while the other can still suffice. No bounds are inferred from incomplete data.
- Enter exact minutes from agreement to repair through completion. Subtract disjoint exclusions before rounding each event. Ordinary waiting time is not automatically excluded. Zero net time contributes zero. Excess deductions require review. Round each current repair up to a whole day before summing. Under former Article 19 a positive duration under 24 hours counts as one day. Partial days beyond 24 hours remain open under that order.
- Results concern only the specified route. Other grounds include former Article 20, current Articles 22 and 23 and other items in Article 24. Exemptions, compensation, final liability and performance remain outside scope.

`peak_iff` identifies an issue present in more than the given number of events. `events_unique` proves the accepted event IDs are distinct and `repeated_copy` covers appending a duplicate record. `thresholds_by_issue` connects the event counts to both orders. Seven one-hour repairs for the same issue trigger both rules, while seven unrelated issues trigger neither. Repeating a label does not add a visit. `conflicting_records` shows that conflicting records under one ID leave both results open when the other qualifications hold.
