## Death compensation and who may bring a claim under Civil Code Articles 1180 and 1181

A friend paid the funeral bill after the injured person died. A close relative paid nothing. Who may bring a claim? Article 1181(1) looks at the claimant’s relationship to the injured person. Paragraph 2 asks who actually paid the expense. The answers can differ.

The [Civil Code of the PRC](https://www.court.gov.cn/zixun/xiangqing/233181.html) was adopted on 2020-05-28 and took effect on 2021-01-01 (`cn_03_001`). [Chinese text](../../../../corpus/civil_code_tort.md#L55-L59) · [Lean model](../../../../CnLaw/Semantics/CivilCommercial/Tort/DeathCompensationClaims.lean) · [Coverage entries](../../../../data/semantic_coverage/civil-tort-death-compensation-claims.json) · [中文](../../../mapping/civil-commercial/civil-tort-death-compensation-claims.md)

Module `CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims` · namespace `CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims`.

| Provision | Question tested | Proofs |
| --- | --- | --- |
| Article 1180 | When the same tort causes multiple deaths, the decision maker may set equal amounts of death compensation. If the deaths are confirmed but a common tort remains unproven and under review, that permission remains undetermined. The choice and amount are separate questions. | `art1180_equal_amount_iff`, `art1180_equal_amount_negated_iff`, `art1180_common_cause` |
| Article 1181(1), first sentence | A close relative of the deceased may seek to hold the tortfeasor liable. Whether the relative paid an expense does not affect this ground. | `art1181_relative_iff`, `art1181_relative_negated_iff` |
| Article 1181(1), second sentence | If the injured organization divides or merges, the claimant organization must have succeeded to the right at issue. Neither transaction alone establishes succession to that right. | `art1181_successor_iff`, `art1181_successor_negated_iff`, `art1181_succession_required` |
| Article 1181(2) | A person who paid reasonable medical, funeral or other covered expenses of the deceased may claim reimbursement unless the tortfeasor has already paid that expense. | `art1181_expense_iff`, `art1181_expense_negated_iff` |
| Comparing both paragraphs | The model tests kinship and payment separately. It allows a case-specific assessment of other expenses and checks the tortfeasor’s payment for each item. | `art1181_independent_claims`, `art1181_other_expense`, `art1181_already_paid`, `art1181_payment_status` |

### Two grounds for a claim concerning one funeral bill

Assume the injured person has died and the expense is reasonable. Each row concerns the same bill.

| Claimant | Tortfeasor already paid this bill | May claim as a close relative | May recover this expense as payer |
| --- | --- | --- | --- |
| Close relative who paid nothing | No | Yes | No |
| Friend who paid and is outside the class of close relatives | No | No | Yes |
| Close relative who paid | Unknown | Yes | Unknown |
| Close relative who paid | Yes | Yes | No |

Qualifying under paragraph 1 does not allow double recovery. Payment of a medical bill says nothing about payment of a funeral bill. Allocation of partial payments and the outstanding balance require evidence for each item.

The model considers medical and funeral expenses alongside other expenses that may qualify. If both categories are ruled out, the expense fails the test in paragraph 2. If the item falls outside the named categories and its eligibility as another expense is still under review, the result remains undetermined when all other conditions hold. Each negative answer applies only to the particular ground tested.
