## Who must approve a grassland contract proposal after two thirds of the representatives agree?

Module `CnLaw.Semantics.Ecology.Grassland.ContractAdjustment`, namespace `CnLaw.Semantics.Ecology.Grassland.ContractAdjustment`.

The [Grassland Law of the People’s Republic of China](https://www.forestry.gov.cn/c/www/gkbmgz/300097.jhtml) (`cn_07_003`) is cited in the version [amended and effective on 2021-04-29](https://www.caac.gov.cn/XXGK/XXGK/FLFG/202106/t20210602_207794.html). [Part VIII of the amendment of 2026-11-06](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) changed only Article 17(2). The provisions below remain unchanged.

Suppose six out of nine representatives agree and the township approves. An award to an outsider meets the voting and approval requirements listed in Article 13(3). For an adjustment during the contract term, even a necessary and appropriate individual adjustment still needs approval by the county grassland authority. Each proposal needs its own evidence.

| Provision | Test | Proofs |
| --- | --- | --- |
| Article 13(1) | Eligibility for a household or joint households requires the right land category and membership in the collective. | `internal_contract_iff` |
| Article 13(2)–(3) | Count all eligible members of the villagers’ or herders’ meeting and all representatives separately. For ten eligible voters, six fall short and seven suffice. A zero denominator, excess votes or missing evidence leaves that route unresolved. Either route can pass without pooling votes. | `vote_boundary`, `vote_unresolved` |
| Article 13(2)–(3) | Adjustment during the term is generally prohibited. The exception requires individual necessity, sufficient votes and both approvals. For an outside award, paragraph 3 specifies sufficient votes and township approval. | `adjustment_test`, `outside_test`, `approvals_differ` |
| Article 14(1)–(2) | Check writing and the listed terms. Separately assess protection, development, rational use and compliance with the agreed purpose. | `written_contract_iff`, `contractor_care_iff` |
| Article 14(1), final sentence | The original contractor has priority on expiry under equal conditions. This right can coexist with satisfaction of the outside award procedure. | `priority_test`, `priority_survives_outside_approval` |
| Article 15(1)–(2) | Separate voluntary transfer and consideration from capacity and subsequent performance. A later breach is not an input to the transfer test. | `transfer_principles_iff`, `transferee_care_exact`, `transfer_components` |
| Article 15(1)–(3) | Check voluntary transfer, consideration, the transferee’s animal husbandry capacity, consent of the party awarding the contract and the remaining term. Even with dates missing, another confirmed failure can defeat the combined test. | `transfer_test`, `missing_dates` |
| Article 15(3) | With the same start date, both terms may end on 2024-02-29. Extending the transfer to March 1 exceeds that limit. The invalid date 2025-02-29 leaves the comparison open. | `term_test`, `term_unresolved`, `leap_day_limit` |

Outside awards concern collectively owned grassland or state grassland lawfully assigned to the collective economic organization for use. Ownership, outsider status, necessity, approvals, equal conditions and transfer facts require evidence. Missing or conflicting facts remain open unless independent evidence determines the result.

Both terms are measured in whole days with inclusive end dates. The transfer starts no earlier than the original contract. If the contract has already expired by the preceding day, no term remains. Invalid dates, reversed transfer dates or missing dates leave the duration unresolved. The model does not decide overall contract validity or automatic renewal.

The written terms include rights and duties, boundaries, area, grade, the term and both dates, use and liability for breach. The list is open. If the grade is unknown, an otherwise complete contract remains unverified. A confirmed omission of the start date is enough to conclude that a listed term is missing. A transferee may have the required capacity and still breach the agreed use. See [title, registration and disputes](grassland-tenure.md) for the rest of Chapter II.
