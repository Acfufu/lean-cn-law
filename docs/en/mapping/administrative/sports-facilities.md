## When does temporary use of a public sports facility require approval, and when is its manager fined?

[Sports Law of the PRC](https://www.sport.gov.cn/n10503/c24405484/content.html) · cn_04_025 · revised 2022-06-24 · effective 2023-01-01 under Article 122 · checked 2026-12-26

Module `CnLaw.Semantics.Administrative.Sports.Facilities` · Namespace `CnLaw.Semantics.Sports.Facilities`

| Provision | Test and effect | Theorems |
| --- | --- | --- |
| 87(1), (3) | Check encroachment on the facility or construction land, unauthorized demolition or changes to function or use, and obstruction of normal use for any person or entity. Approved works require lawful rebuilding elsewhere first. Approval leaves independent encroachment and obstruction intact. | `protection_status`, `rebuild_iff` |
| 87(2) | Special temporary use over ten days requires consent from the sports authority at the same level. Over three calendar months it requires approval one level up. Test each threshold separately. Missing, invalid or reversed dates leave timing open. A confirmed absence of special temporary use defeats this route. | `thresholds`, `calendar_status`, `invalid_period`, `missing_period` |
| 114 | Unlawful encroachment on or damage to the facility requires intervention and correction. Land alone is insufficient. A fine is optional. A positive fine may be at most five times the actual loss. Omitting a fine is distinct from proposing a fine of zero, which fails the amount test. For a loss of 101 fen, 505 passes and 506 fails. Unknown loss leaves the positive fine cap open while intervention remains due. | `fine_cap_iff`, `damage_status`, `omission` |
| 87(2) and 115 | Local consent cannot replace required higher approval. When only consent is missing, the two readings differ on whether this counts as missing approval. Leave this open if unresolved. Independently established unlawful temporary use without approval enters Article 115 directly. | `referral_status`, `higher_controls`, `consent_only` |
| 115 | Order correction within a deadline. Only after an order, expiry and failure to correct in time does the manager face a mandatory fine of CNY 100,000–500,000 inclusive. Enter fen, with zero for omission. Duty and proposed amount are separate outputs. | `manager_fine_iff`, `overdue_without_approval`, `enforcement_status` |
| 115 final clause | With violation and proceeds established, absence of an order, absence of expiry or timely correction gives opposite results. The independent reading requires confiscation. The default-dependent reading excludes it. With an order and no correction but unknown expiry, the latter stays open. | `confiscation_split_iff` |

Reproduce with the examples in `Facilities.lean`. Use 2023-11-30 as the externally determined day zero. December 10 and 11 straddle the local threshold. Clamp a missing corresponding day to month end. February 29, 2024 is exactly three months later. March 1 exceeds both thresholds. This counting convention assumes no holiday adjustment. The statute does not settle substitution between the two procedures here.

On December 11, assume confirmed absence of local consent. Higher approval is not yet due. Article 87(2) supplies a basis for referral under Article 115 if local consent counts as approval. The narrow reading excludes that basis. An unresolved reading leaves referral open, as does uncertain consent under the broad reading.

On March 1, assume local consent but confirmed absence of higher approval. Feed `approvals` into `referral`, then into `enforcement`. After an expired order with no timely correction, test 9,999,999, 10,000,000, 50,000,000 and 50,000,001 fen. Only the middle two pass. With proceeds and timely correction, the fine drops out and the confiscation readings diverge.

Under both penalty provisions the local sports authority at county level or above acts with relevant departments. No inference about cumulative penalties, the length of a correction period or the ultimate exercise of discretion. The Article 115 projection preserves the overdue condition in the extracted record. Failure to correct in time affects the fine and the default-dependent reading of confiscation. The initial order need not await expiry.

This model covers only these three Sports Law articles. See also [the Regulations on Public Cultural and Sports Facilities](https://xzfg.moj.gov.cn/front/law/detail?LawID=617), Article 22(2) on temporary rental and Article 27 on relocation. Staying within ten days does not establish that a rental is lawful. Concurrent reconstruction and demolition require separate review under the regulations and Article 87(3) of the Sports Law.
