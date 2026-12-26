---

## Lifetime enjoyment and revocation of state medals and state honorary titles

The [PRC Law on State Medals and State Honorary Titles](https://hrss.qingdao.gov.cn/zcfg_47/flfggz_47/202206/t20220613_6133385.shtml) (`cn_02_041`) was adopted and promulgated on 27 December 2015. Under Article 21 it took effect on 1 January 2016.
Module `CnLaw.Semantics.Constitutional.StateHonors.Revocation`, namespace `CnLaw.Semantics.StateHonors`.

Both checks concern the same honor held by a living recipient. Each input uses `Organization.FactStatus` to distinguish unresolved facts from those ruled out.

| Provision | Question tested | Theorems |
| --- | --- | --- |
| Article 18 | The substantive grounds for the NPC Standing Committee to decide on and announce revocation require either a criminal sentence lawfully imposed or other serious misconduct such as violations of law or discipline. In either case, continued enjoyment must also seriously harm the reputation of the country's highest honors. | `grounds_iff`, `grounds_negated_iff`, `harm_pending` |
| Article 13 | The exception to lifetime enjoyment applies upon lawful revocation. If revocation remains unresolved, so does continued enjoyment. | `enjoyment_cases`, `grounds_do_not_end_enjoyment` |

**Boundary checks**. A criminal sentence with serious reputational harm ruled out fails the test. Without a sentence, other qualifying conduct and serious harm suffice. With a sentence and serious harm established, unresolved other conduct does not affect the result. If revocation has yet to occur, the recipient still enjoys the honor.

The conduct, prospective harm and legal status of revocation require external assessment. The model leaves the effective timing of the decision or announcement and custody after death outside its scope.

## Can the President directly confer the Friendship Medal without an NPC Standing Committee decision?

[Articles 6–8 of the PRC Law on State Medals and State Honorary Titles](https://www.nosta.gov.cn/pc/zh/gjkjjl/zcfg/39.shtml) (promulgated 27 December 2015, effective 1 January 2016) allow direct conferral during affairs of state. Reading Article 8 together with Article 3(2), the model also checks foreign nationality and outstanding contribution. Conferral remains discretionary.

Module `CnLaw.Semantics.Constitutional.StateHonors.ConferralRoutes`, namespace `CnLaw.Semantics.Constitutional.StateHonors.ConferralEvidence`.

[ConferralRoutes.lean](../../../../CnLaw/Semantics/Constitutional/StateHonors/ConferralRoutes.lean) reuses the offices, acts and procedural tests in `EstablishmentAndConferral`. Each projection covers paragraph 1 of the promulgated text.

| Provision and projection | Test | Theorems |
| --- | --- | --- |
| Art. 6 `officeProjection` | Check whether the NPC Standing Committee adopted the cited decision for this recipient and this specific honor. | `decision_match_iff` |
| Art. 7 `performanceProjection` | The President acted on the matching decision, presented the medal or badge and signed and issued the certificate. Signing and issuing form a single certificate requirement. The shortened recipient phrase in the extraction refers to the full statutory description. | `regular_completion_iff` |
| Art. 8 `directProjection` | Affairs of state supply both condition and timing. Only the Friendship Medal qualifies. A foreign dignitary, international friend or independently verified other eligible person satisfies the recipient category. | `direct_permission_iff`, `contribution_pending`, `separate_routes` |

**Reproduction** Run `lake env lean CnLaw/Semantics/Constitutional/StateHonors/ConferralRoutes.lean` from the repository root to check the examples. Consider a foreign dignitary with verified foreign nationality and outstanding contribution. During affairs of state the President may directly confer the Friendship Medal even when no committee decision was made. Regular completion fails. Leave contribution unresolved and permission becomes unresolved. Switch to the Republic Medal and direct permission fails even then. On the regular route a missing certificate known never to have been issued defeats completion even if the issuer of the decision is unknown.

Absent documentation leaves adoption unresolved. The model examines the cited evidence only. It leaves proposals, voting validity, evaluation of contributions, classification of other recipients and certificate requirements on the direct route to separate assessment. Article 3(2) supplies interpretive support only.
