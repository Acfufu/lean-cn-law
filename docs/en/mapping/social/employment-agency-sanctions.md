---

## When must an employment agency close, rectify its conduct or lose its licence?

The [PRC Employment Promotion Law](https://www.gjxfj.gov.cn/2015-04/24/c_139960051.htm) (`cn_06_019`) took effect on 2008-01-01. Part VI of the [amendment effective 2015-04-24](https://www.samr.gov.cn/djzcj/zcfg/fl/art/2023/art_b1691ebb86de439abaaeae675d4947d7.html) changed only Article 40(2) of this law.
Module `CnLaw.Semantics.Social.EmploymentPromotion.AgencySanctions`, namespace `CnLaw.Semantics.EmploymentPromotion.AgencySanctions`.

| Provision | Test and limits | Public theorems |
| --- | --- | --- |
| Art. 64, opening | Unauthorized placement activity is necessary. One reading follows Article 40(3) and treats either missing credential as sufficient. The other requires both to be absent. Opposite closure decisions arise exactly when ordinary rules apply, activity is established and one credential is valid while the other is absent. If one credential is missing and the other is unresolved, the first reading supports closure for established unauthorized activity under ordinary rules. The second remains open. | `single_gap`, `closure_iff`, `closure_excluded`, `opposite_orders` |
| Art. 64, opening | Pair foreign investment and overseas placement separately with the relevant special national rules under Article 40(4). An applicable or unresolved referral suspends the credential test. Ruling out the activity still rules out closure. | `referral_pending` |
| Art. 65, opening | Order rectification if an agency provides false job information, serves an employer lacking lawful credentials, or forges, alters or transfers a placement licence. Check service and missing credentials against the same employer. | `correction_iff`, `correction_excluded` |
| Art. 64, final clause | Where the grounds for closure are met and the activity generated unlawful proceeds, confiscate the proceeds and impose a fine of CNY 10,000 to 50,000 inclusive. Zero means a proposed omission. | `recovery_cases`, `practice_fine` |
| Art. 65, middle and final clauses | For listed conduct by an agency, unlawful proceeds trigger confiscation and the same mandatory fine. Serious circumstances trigger revocation. Both can apply. | `agency_recovery_cases`, `agency_consequences` |
| Art. 65, middle and final clauses | With proceeds and a finding that the conduct was not serious, only confiscation and the fine apply alongside rectification. Serious licence alteration without proceeds requires rectification and revocation. An unresolved fact cannot establish either exclusion. | `separate_sanctions`, `alteration_alone` |

Both opening clauses name the labour authority or another competent authority. The extracted label “unit or individual” adds words absent from Article 64. For a registered operator already acting without permission after applying, run `closureRule.expected false` for either missing credential and `true` for both missing. The choice remains open. An application alone without activity triggers neither reading. Article 65 follows the first three items of Article 41. Document retention or deposits alone require a separate Article 66 inquiry.

For Article 64 pass the closure finding and attributable proceeds to `recoveryRule.expected` with the proposed fine. For Article 65 use `agencyRecovery.expected` with the conduct, proceeds and proposed fine. It checks the grounds for rectification directly, regardless of actual compliance or seriousness. In fen, 999999 is low, 1000000 and 5000000 qualify, and 5000001 is high. Uncertain existence of proceeds prevents approval. A pending valuation alone does not. Both grounds may apply independently. The model does not add fines or resolve seriousness, special rules, licence availability, restitution, competing sanctions or mitigation.
