## Road entry, fitness to drive and periodic licence review

Module `CnLaw.Semantics.Administrative.RoadTraffic.DriverSafety`, namespace `CnLaw.Semantics.RoadTraffic.DriverSafety`.

The [third amendment](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/ggjgs/art/2023/art_655fd17913dd49aab919b09fbca2c795.html) to the [Road Traffic Safety Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_79dc72ea621f4a9b8adec327abf5d0e1.html) (`cn_04_044`) was promulgated and took effect on 2021-04-29. On 2026-12-19 the quoted passages on the market regulator’s website matched the fixed mirror `lexifina/china-law@8cfb75cf/法律/道路交通安全法`. Searches of legislative and government sites found no later amendment adopted after 2026-08-28.

Each row tests only the stated conditions. Missing or conflicting evidence leaves the affected fact unresolved. A known failure defeats a conjunction. Any established independent ground triggers the prohibition even when other grounds remain unknown.

| Article (paragraph) | Conditions and limits | Proof |
| --- | --- | --- |
| 18(1) | The barrier applies to a non-motor vehicle subject to registration that has yet to be registered by the traffic police before road use. Local rules determine coverage. Unknown registration remains unresolved for a covered vehicle. | `nonmotor_registration_barrier` |
| 19(2) | Ordinary issuance of the corresponding licence class by the traffic police requires both the prescribed qualifications and a passed exam. Passing alone is insufficient. | `ordinary_driver_issue_conditions` |
| 19(3) | A foreign licence, the prescribed qualifications and a successful traffic police assessment together support discretionary issuance of a Chinese licence. An unverified assessment leaves eligibility open if both other conditions hold. | `foreign_driver_issue_conditions` |
| 21(1) | A careful pre-trip safety check and vehicle hazards are assessed separately. Incomplete safety equipment, substandard components or another safety hazard bars driving even after inspection. | `predrive_vehicle_risk_test`, `predrive_inspection_independent` |
| 22(2) | Alcohol consumption, taking controlled psychotropic or narcotic drugs, an illness impairing safe driving or excessive fatigue affecting safe driving each bars driving. A safe vehicle does not remove the fatigue bar. | `driver_impairment_bar_test`, `inspected_vehicle_driver_bar` |
| 23(1) | Review remains outstanding when due and still unperformed by the traffic police. The due status incorporates applicable laws, administrative regulations and effective extensions externally. | `licence_review_outstanding` |
| 24(2) | Compliance and a year without cumulative points together support a possible extension. Review can still be due and outstanding when both conditions hold. | `licence_extension_eligibility` |

The one-year points record is supplied under the applicable rules. The model computes no dates and determines neither actual issuance or extension nor overall permission to travel or penalties. The counterexamples test conflated conditions. They establish no statutory conflict or competing interpretation.
