---

## Railway passenger transport rules · Child tickets and free travel

[Ministry of Transport Order No. 37 of 2022](https://xxgk.mot.gov.cn/jigou/fgs/202211/t20221117_3710710.html) was issued on 3 November 2022 and took effect on 1 January 2023. The pending source key is `mot-railway-passenger-2022`. The module and namespace are `CnLaw.Semantics.Economic.Railway.ChildTickets`.

On a domestic rail journey, a five-year-old who is 1.5 m tall can qualify for free travel under real-name ticketing but needs a full-fare ticket under the height rule. The ticketing regime, age in completed years and height are external facts. Heights are exact fractions of a millimetre.

| Provision | Question tested | Public theorems |
| --- | --- | --- |
| Art. 12 para. 1 | Children under 14 under real-name ticketing or below 1.5 m otherwise must travel with an adult. Students needing the train to commute to school and children the carrier agrees to supervise en route qualify independently for exceptions. Below the applicable threshold, the duty stays unresolved if neither exception is established and at least one remains unknown. | `escort_iff`, `either_exception`, `commuter_discount`, `pending_exception`, `escort_result` |
| Art. 12 paras. 2–3 | Under real-name ticketing the discount starts at six and full fare at 14. Otherwise exactly 1.2 m qualifies for a discount and full fare starts at 1.5 m. The two readings differ only between those endpoints. | `age_bands`, `height_bands`, `readings_differ_iff`, `open_interval`, `candidate_difference_iff`, `paid_bands` |
| Art. 12 paras. 1–3 | Holding the child and carriage facts fixed, only full fare rules out an accompaniment duty in all nine combinations of school commuting and carrier supervision. | `full_iff_no_escort_for_all` |
| Art. 12 paras. 2–4 | Each ticketed adult can take one child under six or below 1.2 m, depending on regime, free without a separate seat. Additional children and those occupying separate seats require discounted tickets. Without a ticketed adult, the fare in this band remains unresolved. | `free_iff`, `free_escort`, `low_discount_iff`, `no_carrier`, `low_ticket_status`, `ticket_result` |
| Art. 12 paras. 2–4 | Count each fixed group separately. One adult with three children in the lowest band, two sharing seats and one occupying a separate seat, gets one free place and needs two discounted tickets when the allowance is used. | `per_adult`, `extra_seat`, `party_count`, `party_free_sum`, `allocation_totals`, `party_totals` |
| Art. 12 para. 4 | Discounted tickets must match the accompanying adult’s train and class. The destination can be earlier or the same. Without a comparable adult ticket the result remains open. | `comparison_iff`, `no_comparator`, `comparison_on_route`, `comparison_beyond`, `comparison_result` |
| Art. 13 | Actual free travel triggers advance notice by the passenger and issuance of a travel credential by the carrier. Real-name ticketing adds valid identification at ticket inspection and during travel. The four duties are distinct. Performance and sanctions are outside scope. | `procedure_split` |

### Counting free places

Each row represents one ticketed adult travelling with the party. Count only children below the applicable threshold actually assigned to that adult, once each. Record those without and with separate seats separately. If the first count is s, the group contributes min(s, 1) free places. Summing these gives the maximum for fixed groups. With two children sharing seats with adults, one per adult yields two free places and both with one adult yield one. A child in a separate seat adds a discounted ticket in either case.

An empty list counts zero groups. Unknown assignments or seat use cannot be entered as zero. The count alone cannot determine a fare for a child with missing facts or establish actual free travel.

### Does an exception to accompaniment imply full fare?

`full_iff_no_escort_for_all` holds the child, ticketing system and carriage facts fixed. Full fare is equivalent to the absence of an accompaniment duty across all nine combinations of school commuting and carrier supervision. An exception in a single case does not by itself determine the fare. For example, a ten-year-old school commuter under real-name ticketing still needs a discounted ticket.

### Why five discounted tickets are due

Three ticketed adults travel with children in the lowest band. The first adult carries two children sharing seats, the second carries two with separate seats, and the third carries three sharing seats. Using each available allowance gives 1, 0 and 1 free places. The groups require 1, 2 and 2 discounted tickets respectively. With these assignments fixed, the second adult’s unused allowance does not increase the free count in another group.

`party_totals` checks both outputs of the registered rule against the input groups. Count one free place per group containing a child without a separate seat. Add up the excess over one such child in each group and all children with separate seats to obtain the discount count.

### Questions for legal review

- Article 12 paragraph 3 says “身高1.2米且不足1.5米”. The provisional model treats adjacent bands as continuous (`heightCandidate true`), giving a discount at 1.3 m. Strict equality (`heightCandidate false`) serves only as a literal comparison and leaves the fare open while the accompaniment threshold still applies. Both readings await legal review. The theorem `candidate_difference_iff` gives the exact interval on which only the continuous reading directly yields the discounted band. Further authority for the lower bound needs to be checked. This interpretation question remains open. No legislative defect has been established.
- An accompaniment exception alone leaves the fare rules intact. Below the lower threshold without a ticketed adult, the fare remains open. Counts use actual assignments without choosing beneficiaries or deciding whether reassignment is allowed.
- Carrier policies on age determination and services, fare recovery and surcharges are outside scope. See the [real-name ticketing rules](https://xxgk.mot.gov.cn/jigou/fgs/202211/t20221125_3714804.html) for the applicable regime.

`low_ticket_status` rules out full fare in the carriage-check band and characterizes every unresolved case. For a five-year-old travelling under real-name ticketing with an adult and no separate seat, unknown use of the adult’s free place leaves the fare unresolved. A used place requires a discount ticket, while an unused place permits free carriage. `comparison_on_route` and `comparison_beyond` cover the destination test. With matching destinations and classes, an unverified train match remains unresolved and a known mismatch fails.
