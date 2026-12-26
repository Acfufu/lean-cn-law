## Does approval of a collective land lease allow expansion of an old factory?

[Land Administration Law of the People's Republic of China, Articles 63–65](https://www.mee.gov.cn/ywgz/fgbz/fl/201904/t20190428_701293.shtml) (cn_07_006). The [amendment of 26 August 2019](https://fgs.moa.gov.cn/flfg/201908/t20190828_6323306.htm) took effect on 1 January 2020. Checked against `corpus/national/cn_07_006/articles` on 26 December 2026.

Module `CnLaw.Semantics.Ecology.LandManagement.CollectiveUse` · Namespace `CnLaw.Semantics.Ecology.LandManagement.CollectiveUse`.

Suppose the owner leases registered collective construction land designated for commercial operations to a company. Both planning requirements and the written terms are satisfied. Assume voting eligibility and procedure have been verified. Four of all six members of the villagers’ meeting consent while representatives' votes remain unknown. The checks under Article 63(1–2) pass. Expansion is still barred if the factory predates the overall land use plan and conflicts with its designated use. The planned use of the parcel and the old building's use are separate facts. Even if Article 65 does not bar expansion, that alone gives no authorization to expand.

| Provision and records | Inputs and outcome | Proofs |
| --- | --- | --- |
| 63(1) i_132[0,1] | For an owner's grant, lease or similar provision to an entity or individual, `eligibility` checks planned commercial use and registration. `contract` checks a signed writing, boundaries, area, start deadline, term, use, planning conditions and other mutual rights and duties. | `contract_complete`, `contract_missing`, `transaction_checks` |
| 63(2) i_133 | `transaction` ties consent to paragraph 1. Require at least two thirds of all members of the collective economic organization’s villagers’ meeting or at least two thirds of all village representatives. `VotingThreshold.atLeastTwoThirds` requires four of five. Missing counts, a zero base or excess votes remain unresolved. Record a confirmed zero with a positive base. | `tally_pass`, `tally_fail`, `tally_pending`, `vote_routes`, `one_vote_difference` |
| 63(3) i_134 | Apply `defaultPermission` separately to transfer, exchange, capital contribution, gift or mortgage following acquisition by grant or equivalent means. A contrary law or administrative regulation or a contrary written term between owner and user displaces the default. | `exceptions_control` |
| 63(4) i_135[0,1] | `referenceApplies` distinguishes leases of collective commercial construction land from grants, maximum terms and dealings in collective construction land use rights generally. Refer to state land for the same use. `rulemakerProjection` identifies the State Council. No fixed term is inferred. | `reference_scope` |
| 64(1) i_136 | For collective construction land users, a confirmed breach of either the overall land use plan or urban and rural planning suffices for `useBreach`. | `breach_tests` |
| 65(1) i_137 | `workBan` covers reconstruction or expansion of buildings or structures built before the overall land use plan was drawn up and incompatible with its designated use. Conflict with urban and rural planning alone does not suffice. | `ban_tests`, `consent_does_not_clear_extension` |

`transactionModel` links Article 63(2) to the full first paragraph to check planning, registration, the written contract and consent together. Paragraphs 1 and 4 of Article 63 each use two exact excerpts. The comma between the first pair remains in the source. Quantity and exceptions have separate fields. Article 65 uses the extracted owner label while testing the structure and work. Voting eligibility, applicable plans, conflicts, open categories, acquisition and the effect of exceptions require external review. No finding on validity, demolition, remedies or [Article 82 sanctions](land-management-penalty-triggers.md) follows.

Run from the repository root for compilation and textual preflight. Formal NormVerify review remains separate.

```sh
lake env lean CnLaw/Semantics/Ecology/LandManagement/CollectiveUse.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_07_006 --articles 63 64 65 --file CnLaw/Semantics/Ecology/LandManagement/CollectiveUse.lean
```
