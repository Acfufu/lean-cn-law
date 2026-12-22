## Breaches of duty and fraudulent claims by medical insurance agencies

Module `CnLaw.Semantics.Social.MedicalInsurance.AgencySanctions`, namespace `CnLaw.Semantics.MedicalInsurance.AgencySanctions`.

Articles 36 and 37 of the [Regulation on Supervision and Administration of the Use of Healthcare Security Funds](https://jdjc.mof.gov.cn/fgzd/202206/t20220614_3817705.htm), State Council Order No. 735, promulgated on 15 January 2021 and effective from 1 May 2021.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 36 | Any listed failure in management systems, duties or regular disclosure triggers correction and discipline for directly responsible personnel. A breach alone cannot establish fraud. | `correction_iff`, `nonperformance_without_fraud` |
| 37 | Establish fraudulent receipt of fund payments by a covered means. Check the common grounds for repayment, a fine and discipline separately from the availability of a numerical range. | `sanctions_iff`, `band_iff`, `unavailable_iff` |
| Art. 37 amounts | The inclusive range is two to five times the positive amount fraudulently obtained. Both endpoints rise strictly with that base. One fen yields two to five fen. Missing or zero input requires review and cannot justify a zero fine. | `inclusive_endpoints`, `higher_base`, `one_fen_and_missing` |
| Sources | Check each item of Article 36 and Article 37. | `provision_locations` |

Only administering agencies are covered. Time, conduct, responsible persons and amounts in fen are independently verified. Repayment is separate from the fine. The model does not choose a particular fine.
