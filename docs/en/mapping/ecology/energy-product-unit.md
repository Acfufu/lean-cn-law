## Product labels, certification and energy use within an enterprise

The [Energy Conservation Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_0cfc85aa82984eb2b10a5c8b63368bf0.html) (`cn_07_011`) was promulgated as amended and took effect on 2018-10-26 under the [second amendment decision](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html). On 2026-12-19 the cited text on the market regulator’s website matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/节约能源法`. A search for changes after 2026-08-28 found no newer enactment or repeal. [Article 1242 of the Ecological and Environmental Code](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e81fe47c6817477da98d33f96fdd11a3.html) does not list this law for repeal.

Module `CnLaw.Semantics.Ecology.EnergySaving.ProductAndUnitDuties`, namespace `CnLaw.Semantics.EnergySaving.ProductAndUnitDuties`.

An enterprise sells its own products and uses energy internally. Can certification replace a mandatory label? Which duties depend on its status? Roles can overlap. Each test addresses only the stated condition at a common point in time. Missing or conflicting evidence leaves the individual fact unresolved. One negative settles a conjunction and one positive settles a disjunction.

| Provision | Boundary | Proof |
| --- | --- | --- |
| 19(1) | Producers and importers of listed products must label, explain and file as prescribed with the jointly authorized body. Either packaging or instructions suffice for the explanation. Performance stays open until the duty is established. | `energy_label_roles`, `energy_label_performance`, `energy_label_unconfirmed` |
| 19(2) | Sale is barred if a required label is absent. With no label and an uncertain requirement the bar remains unresolved. The seller need not be a producer or importer. | `energy_unmarked_sale` |
| 20(1) | Producers or sellers may apply voluntarily under the applicable rules to a duly accredited body conducting this certification. Importer status alone is insufficient. | `energy_certification_route` |
| 20(1) | Certification must have succeeded and the certificate subsequently been obtained before use. The product and packaging are named, instructions are not. A reported certificate despite failed certification leaves the assessment open. | `energy_certificate_location`, `energy_conflicting_certificate` |
| 19(2), 20(1) | A certified product eligible to display the certification mark on its packaging still faces the sales bar if its mandatory energy label is missing. | `energy_certified_still_barred` |
| 24(1) | Check adoption and implementation of both the conservation plan and technical measures. Failure to implement either defeats this joint test. | `energy_measures_joint` |
| 25(1) | The result separates establishment of the accountability system from the duty to reward a given group or individual. Failure to set up the system leaves the duty to reward achievements intact. | `energy_reward_independent` |
| 26(1) | Both education and job training must be regular. Regular education with unknown training frequency leaves the joint result open. | `energy_training_both` |
| 24–26 | Without confirmed energy-user status, all three assessments remain open. | `energy_unit_unconfirmed` |
| 28(1) | For energy producers or operators the first test requires free energy for their own employees. The flat-rate consumption ban applies to any entity. Unconfirmed special status leaves only the first assessment open. Unconfirmed entity status leaves both open. | `energy_supply_bars`, `energy_flat_rate_general`, `energy_supply_unconfirmed` |

External findings determine catalogue coverage, labeling requirements, application and filing compliance, certification sequence, achievements, regularity and flat-rate arrangements. Article 19(2) covers only the sales bar here. Article 20 covers only applications and grounds for genuine mark use under paragraph 1. Omission of a location alone cannot establish unlawful use. Article 24 does not predict savings and Article 25 does not assess payment. Both excluded and unresolved subjects receive no performance assessment. These boundaries establish no legislative defect or interpretive conflict.
