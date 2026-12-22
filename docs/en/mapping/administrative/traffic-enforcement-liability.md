## Road traffic enforcement, receipts and liability

Module `CnLaw.Semantics.Administrative.TrafficEnforcement.OfficerLiability`, namespace `CnLaw.Semantics.TrafficEnforcement.OfficerLiability`.

[Road Traffic Safety Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html) (`cn_04_044`). The third amendment was promulgated and took effect on 2021-04-29 under the [amending decision](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html). The passages checked on 2026-12-19 match the pinned mirror at `lexifina/china-law@8cfb75cf/法律/道路交通安全法`.

| Provision | Conditions and limits | Proofs |
| --- | --- | --- |
| 108.3 | When a fine is collected, failure to provide the prescribed fiscal receipt gives the party this ground for refusal. Uncertain delivery leaves the ground unresolved. | `traffic_receipt_refusal_cases` |
| 112.2 | For a vehicle held by the traffic authority, improper safekeeping and prohibited use are separate findings. Proper care does not excuse use. Both remain open outside confirmed custody. | `traffic_custody_independent`, `traffic_custody_outside` |
| 115.1.8 | This disciplinary ground requires the officer’s own use of a lawfully detained vehicle. Even if use by both the authority and the officer is established, uncertainty about lawful detention leaves this ground open. | `traffic_lawful_hold_ground`, `traffic_use_without_proven_lawfulness` |
| 115.1.9 | For on-the-spot collection by an officer, either failure to issue a receipt or an inaccurate amount suffices. A prescribed receipt delivered with a false amount defeats the non-delivery ground in Article 108 but still meets this item. | `traffic_spot_receipt_alternatives`, `traffic_false_amount_with_receipt` |
| 116.1 | The officer must separately be shown to face discipline under Article 115. Suspension from duty is discretionary before the disciplinary decision. That window closes once the decision is made. | `traffic_predecision_stop` |
| 117.1 | Only the abuse-of-power branch is tested. Confirmed abuse by an officer leaves criminal liability unresolved if it is unclear whether the conduct constitutes a crime. | `traffic_abuse_crime_required` |
| 118.1 | Following Article 115(1)(8), compensation still depends on loss caused to the party by that use. A denial of use combined with confirmation that the use caused loss leaves compensation unresolved. | `traffic_vehicle_loss_required`, `traffic_ground_before_loss_review`, `traffic_conflicting_use_evidence` |

Each test concerns one actor and one incident. An unconfirmed or inapplicable role leaves the result open. A negative result excludes only the stated ground. For the receipt test, accuracy concerns the amount if a receipt was issued. A missing receipt suffices even when accuracy is unknown.

The model checks the listed branches only. It does not infer disciplinary proceedings from misconduct, decide confinement or sentence, or allocate compensation among parties. Loss must be attributable to the use in question. No prior disciplinary decision is required by this test.
