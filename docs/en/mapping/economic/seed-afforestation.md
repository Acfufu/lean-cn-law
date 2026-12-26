---

## When does failure to follow a planting plan trigger a fine?

Module `CnLaw.Semantics.Economic.SeedLaw.Afforestation`, namespace `CnLaw.Semantics.Economic.SeedLaw.Afforestation`.

[PRC Seed Law](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_3c122cd0aad3449ba5db0d64302f43c4.html) (`cn_05_031`), third amendment of 2021-12-24, [effective 2022-03-01](https://www.forestry.gov.cn/c/www/gkzcfgdt/105300.jhtml). Each article has one paragraph. The two sentences in Article 44 cover state support and the duty to use improved forest varieties. Article 84 covers the correction order and fine together. The text matches the pinned corpus at `lexifina/china-law@8cfb75cf`.

A state-owned forestry unit must follow the forestry and grassland authority’s plan even if the project has no state investment. A confirmed breach calls for a correction order from the forestry and grassland authority of the people's government at the same level. Suppose a valid order has been issued, the last permitted instant is 10 and the observation is at 11. Correction at 10 is timely. If the breach persists at 11, the statutory range is CNY 3,000 to 30,000 inclusive. If correction remains unverified, a proposed amount inside that range remains unresolved.

| Provision | Test | Theorems |
| --- | --- | --- |
| 44(1) | State support alone does not establish project financing. State investment, primarily state investment or planting by a state-owned forestry unit suffices. Exclusion requires all three to be ruled out. | `duty_scope` |
| 84(1) referring to 44 | An applicable duty and failure to comply trigger the order requirement. Actual issuance is a separate fact. | `order_conditions`, `penalty_conditions` |
| 84(1) | Distinguish absence of an order, an unresolved order or deadline, and a known deadline. With a known deadline, an observation at or before it cannot establish delay. After it, a confirmed failure to correct counts as overdue. Unknown correction status leaves the result open. If the first correction time is recorded, that time must also fall strictly after the deadline for the correction to be overdue. | `elapsed_cases`, `late_correction`, `deadline_transition` |
| 84(1) | Return a range only for established grounds. Reject any out-of-range amount in fen. Test a proposal directly from project facts and the first correction time. | `range_exact`, `amount_test`, `recorded_fine_iff` |

Times 10 and 11 are synthetic points on a common ordered scale. Financing, unit status, variety qualification, plan applicability and compliance, valid orders and deadlines require external findings. An unresolved fact remains open unless another fact settles the result. For example, confirmed compliance rules out this fine even if the deadline is unclear. Without a valid order the overdue condition fails. If the order or deadline is unresolved and a breach is established, the fine remains unresolved. The model records whether the statutory trigger occurred. It leaves mitigation after correction, final amounts, remedies and forms of support open.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_031 --articles 44,84` and `lake env lean CnLaw/Semantics/Economic/SeedLaw/Afforestation.lean`. Anonymous examples test 299999, 300000, 3000000 and 3000001 fen and check that a statement omitting the correction order cannot be decoded. The projection separately tests a mismatch in the authority’s level.
