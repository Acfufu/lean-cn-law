## Leasing special equipment and checking safety duties

Module `CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety`, namespace `CnLaw.Semantics.Social.SpecialEquipment.LeasingSafety`.

[Special Equipment Safety Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_ad5e293574484b48b45047ee0ede6099.html) (`cn_06_022`), adopted and promulgated 2013-06-29, effective 2014-01-01. On 2026-12-19 the cited passages matched the fixed mirror `lexifina/china-law@8cfb75cf/法律/特种设备安全法`. Searches found no amendment adopted after 2026-08-28.

| Article.paragraph | Test and limit | Theorems |
| --- | --- | --- |
| 22.1 | An outside lift installer, modifier or repairer needs both the manufacturer’s mandate and the relevant licence. Even without that licence, delegation still makes any omission of safety guidance, monitoring, verification or commissioning under the applicable requirements relevant to the manufacturer. | `lift_contractor_route`, `lift_maker_omission` |
| 26.1 | A production cause, a safety threat and a common defect must coincide to trigger both immediate cessation of production and proactive recall. No prior order is required. | `equipment_recall_trigger` |
| 28.1 | Any one ground bars leasing by the lessor. These are unlicensed production, mandatory phase-out, scrapping, deficient maintenance, no inspection or failed inspection. | `unsafe_lease_grounds` |
| 29.1, 28.1 | During a lease, check use management and maintenance separately. A different statutory rule or effective agreement displaces the lessor default for that duty. Reallocating maintenance cannot cure deficient upkeep. | `lessor_default_exceptions`, `maintenance_agreement_no_waiver` |
| 32.1, 32.2 | Users must use equipment produced under licence that has passed inspection. Mandatory phase-out and scrapping each independently bar use. | `equipment_use_requirements`, `equipment_use_prohibitions` |
| 28.1, 32.1, 32.2 | All lease bars are ruled out exactly when both positive use conditions hold, neither use prohibition applies and maintenance complies. Phase-out bars both leasing and use even after licensed production and a passing inspection. | `equipment_lease_use_bridge`, `phased_out_even_if_passed` |
| 34.1 | Even with systems for post responsibilities, hazard control and emergency rescue, users still need operating procedures. The list remains open. | `equipment_management_minimum` |

Apply each test to its stated role and activity. Unknown or conflicting evidence on a fact is recorded as unresolved. A missing inspection record alone leaves the result open. Confirmed non-inspection and a failed inspection both negate a pass. One proven bar suffices despite uncertainty elsewhere.

The tables compare equipment conditions at one point in time. They do not identify a substitute duty holder, adjudicate contract validity, determine penalties or establish overall safety. Manufacturer self-performance, administrative recall orders and actual safe operation are outside these tests.
