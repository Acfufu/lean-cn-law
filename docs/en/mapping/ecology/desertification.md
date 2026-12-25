---

## Desertification prevention and control · Treatment plans, inspection and additional fines

[PRC Law on Prevention and Control of Desertification](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml) (effective 2002-01-01, amended version effective 2018-10-26, `cn_07_012`).
Module `CnLaw.Semantics.Ecology.Desertification.Treatment`, namespace `CnLaw.Semantics.Desertification`.

| Provision | Rule and scope of proof | Theorems or record checks |
|---|---|---|
| Art. 28(1) | An entity or individual conducting treatment for profit departs from the plan. This establishes the first ground. Unknown compliance in for-profit treatment leaves the breach open. | `planBreach_iff`, `planBreach_status` |
| Art. 28(2) | The state protects the operator's lawful rights and interests. Within the area where the operator holds lawful title, others may neither carry out treatment nor develop or use the land without consent. The two records are checked separately. Article 42 governs liability. | `operatorRightProjection`, `outsideActivityProjection` (record checks) |
| Art. 29 | Completion triggers the duty to apply for inspection. On a pass the receiving department must issue a certificate. On failure the operator must continue treatment. Pending inspection and unknown status are distinct. Unknown inspection status leaves both certification and continued treatment open. | `duties_spec`, `duties_status`, `inspection_actions_status`, `inspection_trigger_none_iff` |
| Art. 41 | Either the first ground or failure to continue as required after a failed inspection suffices. The local government department at or above county level responsible for receiving for-profit treatment applications orders cessation and correction within a time limit. | `violation_iff`, `order_iff`, `continuation_ground`, `second_ground_undetermined_iff` |
| Art. 41 | An optional additional fine ranges from one to three times treatment costs, inclusive. An unknown cost cannot establish compliance with the range. | `fine_iff`, `unverified_cost`, `fine_boundaries`, `zero_cost` |

**Synthetic comparison** A for-profit operator follows the plan but fails inspection. Continuing as required leaves both grounds unmet. Failure to continue as required establishes the second ground. Unknown compliance leaves the result undetermined. At a cost of 1 fen, 1, 2 and 3 fen fall inside the range, while 0 and 4 fall outside. At 0 cost only 0 satisfies the arithmetic. This does not establish authority to impose a zero fine.

**Pending review** The second ground follows the wording of Article 29 without importing a profit requirement from the description of the receiving authority. Its reach, cost assessment and discretion require review.
For Article 46 see national scan `e1244cc168b9` (the [PR #380 snapshot](https://github.com/lean-cn-law/lean-cn-law/pull/380) already contained `CnLaw.Generated.NationalAudit310.all_repealed_citations_verified`). That batch proof checks the repeal date of the target statute and is excluded from this registration.

### From inspection to enforcement

The [6 November 2026 amendment](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) changed Articles 11 and 46 of this law. The checks use the 2018 text. The application under Article 26(2) precedes for-profit treatment. Article 29 requires the operator to apply for inspection after completion to the local government department at or above county level that accepted the treatment application.

Seven projections check the three records in Article 28, three in Article 29 and one in Article 41. The procedure label preserves timing. The duty comes from the text. For one project, operator and inspection, `inspectionTrigger` reads each duty independently. An unsupported action returns `none`. An unresolved fact remains `some .undetermined`.

Once the plan ground is excluded, a failed inspection with unknown compliance leaves the second ground open. If inspection status is unknown, proof of continued treatment as required rules out this ground. Otherwise it remains open. The competent authority determines the facts and decides whether to impose an additional fine.
