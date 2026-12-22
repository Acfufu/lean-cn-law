---

## When can tourists request help and when must they cooperate?

Module `CnLaw.Semantics.Economic.Tourism.TravellerProtection`, namespace `CnLaw.Semantics.Tourism.TravellerProtection`.

The [Tourism Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html) (`cn_05_045`) was promulgated as amended for the second time on 2018-10-26 and [took effect that day](https://www.yzcity.gov.cn/cnyz/whly/201811/e11b8d8215914136ac81ddbd64e257f0.shtml). Checked on 2026-12-19. The passages used match the pinned mirror `lexifina/china-law@8cfb75cf/法律/旅游法`.

A tourist in danger may request assistance while also having a duty to cooperate. A warning breach alone does not defeat the request under these provisions. The checks below concern the same person and incident.

| Article and paragraph | Facts and result | Theorems |
| --- | --- | --- |
| 9.1–2 | A tourist can refuse a forced transaction by a tourism operator before purchase. The right to information concerns what the tourist bought and can be assessed even if operator status is uncertain. | `traveller_trade_routes` |
| 11 | Check each accommodation or benefit during tourism activities. Disability, older age or minority must match a rule granting that benefit to that group. Another applicable ground can also suffice. Status alone leaves an unverified entitlement open. | `traveller_benefit_routes` |
| 12.1–2 | Danger to the person or property suffices to request assistance and protection. Danger alone without infringement does not meet paragraph 2. Even an infringement does not identify the payer or amount here. | `traveller_danger_and_injury`, `traveller_danger_alone` |
| 13 | During tourism activities, assess failures to care for tourism resources and to protect the environment separately. Proof of the former can coexist with uncertainty about the latter. | `traveller_stewardship_checks` |
| 15.2 | A temporary state restriction on tourism to address a major emergency independently triggers cooperation. The other route requires both a qualifying actor (relevant department, institution or tourism operator) and a safety precaution or emergency response measure. | `traveller_cooperation_routes` |
| 15.3 | Breach of an applicable safety warning rule independently supplies a ground for responsibility. Noncooperation requires the same measure to qualify under paragraph 2. With no warning breach and the measure’s status unknown, noncooperation leaves the ground unresolved. | `traveller_responsibility_routes`, `traveller_warning_independent` |
| 12.1, 15.3 | When a warning breach coincides with danger to the person or property, both the right to request help and the ground for responsibility hold. | `traveller_rescue_despite_breach` |
| 16.1–2 | Check unlawful stays abroad for outbound tourists and within China for inbound tourists, including independent travellers. Unauthorized splitting from or leaving a group requires group travel in the corresponding direction. | `traveller_crossing_checks`, `traveller_stay_without_group` |
| 9, 11, 12, 13, 15, 16 | Without confirmed status, the corresponding assessment remains open. For example, uncertain outbound status cannot clear either conduct check. | `traveller_scope_unresolved` |

Status includes applicability of the law. Facts are assessed externally, with unresolved conflicting evidence recorded as unknown. A negative result concerns only the condition tested. Article 13 covers only resources and ecology here. Article 15 paragraph 1 disclosure and warning duties are outside this model. An actual warning breach is assessed externally. The form and share of responsibility and any sanction require separate analysis.
