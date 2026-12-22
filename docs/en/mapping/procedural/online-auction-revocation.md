## Revoking an online judicial auction and seeking relief afterwards

Module `CnLaw.Semantics.Procedural.CivilProcedure.OnlineAuctionRevocation`, namespace `CnLaw.Semantics.CivilProcedure.OnlineAuctionRevocation`.

Articles 31 and 32 of the [Supreme People’s Court provisions on online judicial auctions](https://www.court.gov.cn/zixun/xiangqing/24391.html), Judicial Interpretation No. 18 of 2016, adopted on 30 May 2016 and effective from 1 January 2017.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 31(1) | The serious misdescription must cause material misunderstanding and defeat the purchase purpose. Technical inability to detect the defect, or disclosure of both the defect and responsibility, excludes this ground. Disclosure of the defect alone is insufficient. | `description_iff`, `incomplete_disclosure` |
| 31 | An objection seeking revocation by a party or interested person needs one of six grounds. A result error needs serious harm, collusion needs harm and other serious procedural breaches need harm. Buyer ineligibility suffices independently of item 1. | `grounds_iff`, `support_iff`, `independent_ground` |
| 32 | After actual revocation by the court, even a nonparty may apply for state compensation for alleged injury from unlawful auction conduct by the court, or sue separately over another actor’s alleged wrongdoing. Grounds for revocation do not prove it occurred. | `routes_iff`, `support_before_revocation` |
| Sources | Check all six items and the subsequent remedies. | `provision_locations` |

Only a single auction is considered. Standing, temporal applicability, causation, technical feasibility and harm are external findings. Access to a remedy does not establish entitlement to damages.
