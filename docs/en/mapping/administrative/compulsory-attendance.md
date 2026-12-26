---

## Compulsory Education Law of the PRC · Who must encourage enrollment and who can order a guardian to correct a failure?

Module `CnLaw.Semantics.Administrative.CompulsoryEducation.Attendance` · Namespace `CnLaw.Semantics.CompulsoryEducation.Attendance`

Checked the [government text](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3517364.html) and [Ministry of Education text](https://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/202110/t20211029_575949.html) on 2026-12-26. Article 63 gives 2006-09-01 for the revised law. This model uses the second amendment effective 2018-12-29 under [Presidential Order No. 22](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html).

A child entered school as required and later dropped out. The township still has prevention duties and the guardian must ensure completion. Later dropout alone cannot establish failure to send the child at entry. Assess any new duty at its own relevant time.

| Provision | Test | Theorems |
|---|---|---|
| Article 5(1)–(4) | Governments at all levels and relevant departments perform statutory functions and safeguard education rights. Parents or other legal guardians ensure timely entry, receipt and completion. Schools lawfully providing compulsory education meet teaching standards and ensure quality. Social organizations and individuals foster a supportive environment. Query each applicable capacity separately. | `duties_by_role` |
| Article 13(1)–(2) | Both the county education department and township government organize and urge entry, help resolve difficulties and take preventive measures. Residents’ and villagers’ committees assist and urge entry without thereby acquiring Article 58 powers. | `urging_scope`, `village_limit` |
| Article 58 | Either parental or other legal guardian status suffices for identity. Failure to send as required and absence of justification must both be established. Excluding both capacities, lawful sending or a valid reason independently defeats the trigger. Remaining cases stay open. | `required_iff`, `excluded_iff`, `sent_blocks`, `justification_blocks` |
| Article 58 | Either the local township government or the county education department must include both criticism and education and an order to correct within a time limit. Even a complete proposal for a known other guardian who failed to send remains pending if justification is unknown. | `proposal_scope`, `reason_pending` |

The model combines general and specific duties by capacity and reuses the registered committee types. Article 58 has its own list of authorities. Verify territorial competence separately. Both measures belong in the proposal without a timing requirement that they occur together.

Check school age, regional postponement and health-related applications and approvals under Article 11 separately. Supply lawful sending and justification independently. An incomplete proposal fails without disposing of liability. No number of days is specified. See [Article 53(2)](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3517364.html) for the separate question of liability when authorities fail to act on enrolment or dropout prevention. Article 13(1) matches the abbreviated extraction exactly before decoding the full sentence.

From the repository root inspect the seven paragraphs and compile the examples at the end of the module.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_008 --articles 5 13 58
lake env lean CnLaw/Semantics/Administrative/CompulsoryEducation/Attendance.lean
```
