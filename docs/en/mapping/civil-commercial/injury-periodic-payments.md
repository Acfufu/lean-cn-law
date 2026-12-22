## Continuing personal injury payments and mandatory lump sums

Module `CnLaw.Semantics.CivilCommercial.Tort.InjuryPeriodicPayments`, namespace `CnLaw.Semantics.Tort.InjuryPeriodicPayments`.

Articles 19–21 of the [Supreme People’s Court interpretation on personal injury compensation](https://www.court.gov.cn/zixun/xiangqing/357071.html), as amended by Decision No. 14 of 2022 adopted on 15 February 2022. Under Article 24, only torts occurring after entry into force on 1 May 2022 are considered.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 19 | Accept a claim for continued payment beyond the original period. The five-to-ten-year range also requires the corresponding substantive finding of a continued need for care or assistive devices, or lack of both work capacity and means of subsistence. | `continuation_iff`, `years_iff`, `acceptance_before_evidence` |
| 20 | A request for periodic payment of disability compensation or assistive device costs requires security. Costs incurred before the close of first-instance arguments, death compensation and damages for emotional distress require lump sums even if security is provided. | `once_iff`, `consideration_iff`, `mandatory_overrides` |
| 21(1) | For periodic payments specify timing, method and the rate per period in the legal instrument. Relevant statistical changes during enforcement require timely adjustment. | `adjustment_iff` |
| 21(2) | Periodic payments follow the recipient’s actual lifetime without a cutoff from the other compensation periods in this interpretation. | `survival_iff` |
| Sources | Check the four paragraph references. | `provision_locations` |

Pair each expense with its own substantive condition. Adequate security and absence of a mandatory lump sum only open consideration of periodic payments. The court assesses capacity and security. Exact duration, adjustments and payment dates remain open.
