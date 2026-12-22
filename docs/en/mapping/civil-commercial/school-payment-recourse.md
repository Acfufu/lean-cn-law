## Uncompensated loss before a school pays its supplementary liability

Module `CnLaw.Semantics.CivilCommercial.Tort.SchoolPaymentAndRecourse`, namespace `CnLaw.Semantics.Tort.SchoolPaymentAndRecourse`.

[Civil Code](https://www.court.gov.cn/zixun/xiangqing/233181.html) Article 1201, adopted on 28 May 2020 and effective from 1 January 2021. [Interpretation I on the Tort Liability Book](https://www.court.gov.cn/fabu/xiangqing/443891.html) Article 14, No. 12 of 2024, adopted on 18 December 2023 and effective from 27 September 2024.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| Interpretation Art. 14 | For injury by an outsider during study or residence at school to a person with no or limited civil capacity, the court must explain joinder if only the school is sued. For liable co-defendants the judgment must specify enforcement against the third party first. | `procedure_iff` |
| After enforcement | For this route after enforcement, the school’s amount due is capped at the lesser of the confirmed shortfall and the fault-based limit. Missing or excessive amounts and unconfirmed enforcement leave the calculation unresolved. | `execution_iff`, `account_iff`, `inconsistent_iff`, `missing_or_premature` |
| Civil Code Art. 1201 | Third-party payments, school payments and uncompensated loss sum to the loss. In a valid record recourse requires a positive school payment and is capped at the supplementary amount actually paid. | `amounts_conserved`, `recourse_iff` |
| Unpaid, partial and full payment | Loss of CNY 100,000, third-party payment of 40,000 and school limit of 30,000. School payments of 0, 10,000 and 30,000 leave 60,000, 50,000 and 30,000 outstanding respectively. An excess of one fen requires review. | `actual_payments` |
| Sources | Check the substantive and procedural sources. | `provision_locations` |

The snapshot uses fen and only effective payments to the victim by the two parties. The post-enforcement shortfall is assumed uncollectible and payments by the school valid. Other payments and prior recoveries require separate review.
