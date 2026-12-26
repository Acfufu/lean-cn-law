## When must use of electrical products or gas appliances stop? Can a fine alone suffice, and when may use resume?

Module `CnLaw.Semantics.Administrative.FireProtection.ApplianceOrders`, namespace `CnLaw.Semantics.FireProtection.ApplianceOrders`.

[Fire Protection Law of the PRC](https://yjglj.gz.gov.cn/zwgk/zcfgk/yjgl/flfg/content/post_11081988.html) (cn_04_034, [second amendment effective 2021-04-29](https://yjglj.beijing.gov.cn/art/2021/4/29/art_9858_27506.html)). The same checks cover electrical products and their wiring. Evaluate one activity and one decision at a time.

| Provision | Rule | Theorem |
| --- | --- | --- |
| 27(1) | Check the product standard against fire safety requirements. A defective standard alone cannot trigger Article 66. | `product_breach` |
| 27(2) | Check installation and use, and design, laying, maintenance and testing of wiring or piping. Both technical standards and management rules apply. Either known breach suffices. | `operation_breach` |
| 66(1) | Check the duty to order correction, the duty to order cessation of use and the proposed second-stage package. After an actual correction order, failure to correct by the deadline requires cessation once the deadline has passed. An additional fine of CNY 1,000 through 5,000 is optional. | `stop_iff`, `order_and_fine`, `overdue` |
| 70(1) | Check the powers of a housing and urban-rural development department or fire rescue agency, excluding matters reserved to public security organs and the special procedure in paragraph 4. | `direct_decision` |
| 70(2) | Check actual orders to stop construction, use or production and business. After rectification the party must report to the issuer. Resumption also requires a subsequent successful inspection. | `restore_conditions` |
| 70(3) | Check a separate compliance deadline for those orders. The issuing department or agency enforces an overdue unperformed decision. | `enforcement_conditions` |
| 70(4) | Limit referral by housing or emergency management departments to the same-level government for decisions stopping production and business with substantial economic and social impact. Stopping use alone does not qualify even with that impact. | `referral_only_business`, `use_decision` |

Use these checks once the type of decision is known. Article 70(2) and (3) list the same three types in different orders. Select `other` only for a confirmed decision outside that list. If the party has rectified the problem and reported to the issuer, a pending inspection result leaves resumption undetermined. A failed inspection rules it out.

Suppose pipe laying violates management rules while technical compliance remains unknown. With a correction deadline of 5, instant 5 is timely. At 6 an uncorrected breach requires stopping use. With cessation, omission (0 fen), 100000 and 500000 fen pass. Amounts of 99999 and 500001 fen fail, as does a fine alone. If the actual stop order has a deadline of 9, the first delay does not justify enforcement at 6. Both deadlines are external. `overdue` preserves unknown deadlines. A disproved necessary fact defeats a route even if another remains unknown.

Extracted actor additions (producers and units in 27, units or individuals in 66, parties in 70(2)) serve field comparison only. Classification, standards, competence and impact are external findings. Ordinary proposals do not establish actual issuance. Relief from penalties, administrative reconsideration, litigation and other resumption requirements remain outside scope.

Reproduce the seven paragraph matches and final examples in a built checkout.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_034 --articles 27,66,70
lake env lean CnLaw/Semantics/Administrative/FireProtection/ApplianceOrders.lean
```
