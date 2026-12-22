## Who is liable after a motor vehicle changes hands?

A transfers and delivers a vehicle to B, who then transfers and delivers it to C. Neither transfer is registered. The vehicle is later involved in an accident causing harm for which the vehicle’s side is responsible. What must the injured person establish when seeking compensation from C? What changes if the vehicle already met the mandatory scrapping standard at both transfers and the claimant seeks joint and several liability against A, B and C?

Module `CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer` · namespace `CnLaw.Semantics.CivilCommercial.Tort.VehicleTransfer`.
[Lean model](../../../../CnLaw/Semantics/CivilCommercial/Tort/VehicleTransfer.lean) · [Civil Code coverage](../../../../data/semantic_coverage/civil-tort-vehicle-transfer.json) · [中文](../../../mapping/civil-commercial/civil-tort-vehicle-transfer.md)

### Liability for a transfer and claims after successive transfers

| Provision | Question tested | Proofs |
| --- | --- | --- |
| Civil Code Art. 1210 | The transferee is liable if the vehicle has been transferred and delivered without registration of the transfer, the accident caused harm and responsibility lies on the vehicle’s side. A signed agreement alone leaves delivery unresolved. | `transferee_iff`, `transferee_negated_iff` |
| Civil Code Art. 1214 | Transfer of a vehicle assembled from parts or one that already meets the scrapping standard gives rise to joint and several liability of the transferor and transferee when an accident causes harm. The text does not repeat the delivery, registration or vehicle-side responsibility conditions of Art. 1210. | `joint_iff`, `joint_negated_iff`, `joint_independent`, `registration_boundary` |
| Tort Liability Interpretation I, Art. 20 | In the Art. 1214 setting, the court rejects an exemption plea by a transferor or transferee claiming both that they did not know and that they could not reasonably have been expected to know of the vehicle’s condition. The test concerns the grounds pleaded. Alleging lack of actual knowledge alone does not establish an exemption. | `reject_iff`, `reject_negated_iff`, `plea_boundary` |
| Road Traffic Accident Interpretation, Art. 2 | After repeated unregistered transfers, where an accident causes harm attributable to the vehicle’s side, does the claim seek compensation from the transferee of the last transfer accompanied by delivery? | `last_iff`, `last_negated_iff` |
| Same interpretation, Art. 4 | After repeated transfers and an accident causing harm, is the vehicle assembled from parts, subject to mandatory scrapping or otherwise legally barred from use on the road? Does the claim seek joint and several liability against all transferors and transferees? The residual category applies only to this test. | `all_joint_iff`, `all_joint_negated_iff`, `other_prohibition` |
| Comparing Arts. 2 and 4 | Vary the parties named and the relief sought independently. Registration or a finding excluding responsibility on the vehicle’s side defeats the Art. 2 route while Art. 4 retains its own conditions. | `requests_independent`, `target_boundary`, `registered_or_no_side` |

### Comparing the two claims

Use the opening facts and assess each claim separately. Assume a compensation claim against C and a joint and several liability claim against A, B and C, subject to the changes below. “No” rules out only the stated ground.

| Vehicle and parties named | Art. 2 claim against C | Art. 4 claim against all parties |
| --- | --- | --- |
| All three vehicle categories excluded | Yes | No |
| Assembly and scrapping excluded, other legal prohibition unresolved | Yes | Pending |
| Scrapping standard met at both transfers | Yes | Yes |
| Same, but delivery to C unresolved while repeated transfers and full party coverage remain established | Pending | Yes |
| Scrapping standard met at both transfers and delivery to C confirmed, but only B and C named in the joint claim | Yes | No |

Concurrent positive results do not authorize double recovery. The model does not decide priority, recourse or amounts.

Each rule characterizes both positive and negative results. The remaining cases are pending. A missing necessary condition defeats that route even if other facts are unresolved. One established vehicle category suffices. The validity and sequence of transfers, delivery, vehicle condition, legal restrictions, harm and responsibility require external findings. A change in the vehicle’s condition between transfers requires separate assessment of each transaction and its legal effects.

### Sources and temporal scope

- The [Civil Code of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html) was adopted on 2020-05-28 and took effect on 2021-01-01. [Articles 1210 and 1214](../../../../corpus/civil_code_tort.md#L145-L153)
- The [Supreme People’s Court interpretation on road traffic accident damages](https://www.court.gov.cn/zixun/xiangqing/282621.html) was amended on 2020-12-23 under Fa Shi [2020] No. 17, effective 2021-01-01. [Articles 2 and 4](../../../../corpus/traffic_accident_interp1.md#L23-L27)
- The [Supreme People’s Court Interpretation I on the Tort Liability Book](https://www.court.gov.cn/fabu/xiangqing/443891.html) was adopted on 2023-12-18 and took effect on 2024-09-27 under Fa Shi [2024] No. 12. [Article 20](../../../../corpus/civil_code_tort_interp1.md#L75)

First determine temporal applicability under Article 26 of each interpretation. The model does not select editions for retrials.
