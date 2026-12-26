---

## Civil Procedure Law, Articles 92–94 · Which date counts when an institution forwards court papers?

The [Civil Procedure Law](https://ipc.court.gov.cn/zh-cn/news/view-6231.html) (`cn_09_003`) received its fifth amendment on 2023-09-01. The amendment took effect on 2024-01-01 under [Presidential Order No. 11](https://www.court.gov.cn/xinshidai/xiangqing/410562.html). Checked on 2026-12-26. Only this edition is modeled.

A detention facility receives papers on day 8. The addressee signs the return of service on day 10. Once the facility is confirmed as the one holding the addressee, the model extracts day 10. Even a separately established delay in handing over the papers leaves that recorded date intact. The two dates alone cannot establish whether the facility acted immediately.

Module and namespace `CnLaw.Semantics.Procedural.CivilProcedurePart1.ForwardedService`.

| Provision and projection | Test | Theorems |
| --- | --- | --- |
| 92(1) `armyProjection` | For a service member, the papers must go through the political organ of a unit at or above regimental level in that service member’s own force. An unknown unit level leaves an otherwise supported route unresolved. | `military_iff`, `regiment_boundary` |
| 93(1) `custodyProjection`, 93(2) `educationProjection` | Check imprisonment against the actual place of confinement and compulsory education measures against the institution responsible for this person. Evaluate overlapping statuses separately. | `institutions_iff`, `facility_evidence` |
| 94(1) `handoverProjection` | Upon receipt the intermediary must immediately give the papers to the addressee for signature. `duty` returns no assessment before receipt, an unresolved assessment if receipt is uncertain, and the immediate handover finding after receipt. | `duty_iff` |
| 94(1) | `serviceDay` extracts the signature date for a confirmed route and confirmed intake, even if the intake date is missing. Same-day signing is possible. Earlier signing or signing despite confirmed nonreceipt flags inconsistent evidence. | `dated_iff`, `conflict_iff`, `later_signature` |
| 94(1) | Check route, then intake, then distinguish unknown signature, confirmed absence of signature and a signature with no known date. | `evidence_gaps`, `receipt_controls` |
| 92–94 | Check the regimental and higher-level cases and both institutional routes against a signed return with day zero as the reference date and an unknown intake date. | `mapped_cases` |
| 94(1) | Once a date is extracted, the combined test in `PeriodsServiceAndMediation.art94Model` still agrees with the immediate handover assessment, including an unresolved assessment. | `dated_duty_agreement` |

Days use natural numbers with a common origin. A route mismatch excludes only that route. Evidence flags and withheld dates do not decide the validity of service, the consequences of delay or misrouting, or deadlines for remedies.

From the repository root, run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_09_003 --articles 92-94` to compare all four paragraphs. With dependencies built, run `lake env lean CnLaw/Semantics/Procedural/CivilProcedurePart1/ForwardedService.lean` to check the proofs. See `facility_evidence` for days 8 and 10.
