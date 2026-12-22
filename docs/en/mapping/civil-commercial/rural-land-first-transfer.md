## Can a five-year transfer fit into a remaining term of just under five years?

Module CnLaw.Semantics.CivilCommercial.RuralLand.FirstTransfer, namespace CnLaw.Semantics.RuralLand.FirstTransfer

The [Rural Land Contracting Law of the PRC](https://zcggs.moa.gov.cn/nccbdggygl/201909/t20190902_6327128.htm) was [amended on 29 December 2018 with effect from 1 January 2019](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=66144). The [model and examples](../../../../CnLaw/Semantics/CivilCommercial/RuralLand/FirstTransfer.lean) compare two transactions parcel by parcel under household contracting.

| Articles | Check | Theorems |
|---|---|---|
| 34, 36 | Assignment of the contractual management right requires the grantor’s consent and another farming household in the same collective. For the contractor’s initial transfer of the land operation right, check filing with the grantor separately. Neither step substitutes for the other. | `assignment_iff`, `filing_iff` |
| 34, 44 | Once the new contracting relationship is established, assignment ends the original relationship only for assigned parcels. Transfer of the operation right leaves it unchanged. | `ends_iff` |
| 38(3), 40 paras 1 and 3, 41 | The term may end exactly at contract expiry. The writing exception covers cultivation entrusted to another for at most one year. Reaching five years meets the duration threshold for applying to register and always requires writing. | `result_iff`, `five_requires_writing` |
| 38, 41 | For a fixed start, some end point meets both duration tests exactly when the anniversary boundaries are ordered and the contract lasts at least until the fifth anniversary. | `feasible_iff`, `invalid_iff` |

With 1 January 2021 as day zero, the first and fifth anniversaries fall on days 365 and 1826. If the contract ends on day 1825, ending then falls one day short. Ending the next day exceeds the cap by one day. Entrusted cultivation through the first anniversary can dispense with writing where these provisions apply. An ordinary lease of the same duration requires writing.

The caller supplies legally determined boundaries on one timeline. Empty or reversed intervals and disordered anniversaries return no result. An expired contract still produces an overrun. Unknown facts cannot be entered as false. The checks do not establish completion, validity, registration or effects against good-faith third parties. Article 40 paragraph 2 item 7 lists compensation allocation as a usual contract term. Actual recipients require separate analysis.
