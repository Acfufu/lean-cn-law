## Highway use and inspection duties

Module `CnLaw.Semantics.Economic.HighwayInspection.RoadUseAndOversight`, namespace `CnLaw.Semantics.HighwayInspection`.

The [Highway Law of the People’s Republic of China](https://jtj.wuhan.gov.cn/bsfw/yjscjzt/djys/zcjj/202508/t20250819_2635037.shtml) (`cn_05_026`) was amended for the fifth time on 2017-11-04, [effective 2017-11-05](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm). Checked on 2026-12-19. The cited text published by the Wuhan transport authority matches the pinned mirror `lexifina/china-law@8cfb75cf/法律/公路法`. The search found no later amendment adopted after 2026-08-28. The [decision amending fifteen laws on 2026-11-06](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html) did not amend the Highway Law.

Each check concerns one event. An incorrect or unverified identity or affiliation leaves the actor-specific result unresolved. The test purpose and scope of sign placement can still be assessed separately. Conflicting or incomplete evidence leaves the affected fact unresolved. For parallel duties, the model checks the trigger first. A particular omission requires an established duty and confirmed nonperformance.

| Article | Rule and boundary | Theorems |
| --- | --- | --- |
| 51 | For a motor vehicle manufacturer or any other unit, the ban requires use of a highway as a test site to check motor vehicle braking performance. Braking in ordinary traffic alone does not establish a test. | `highway_brake_scope` |
| 53 | When highway damage occurs, the responsible party must promptly report to the highway administration and accept its on-site investigation. A timely report clears the first check. Without an opportunity for investigation, the second remains unresolved. | `highway_damage_response`, `highway_responsibility_unverified` |
| 54 | For a unit or individual installing a non-highway sign on highway land, check approval at installation. County level is inclusive. Approval by the competent county government transport department suffices even if higher-level approval is unknown. Absence requires both county and higher local government transport approvals to be ruled out. | `highway_sign_prohibition`, `highway_sign_scope` |
| 55 | Adding an at-grade intersection on a highway requires approval under national rules and construction to national technical standards. Compliant construction leaves a missing approval outstanding. | `highway_crossing_requirements` |
| 71(3) | Highway inspectors on official duty must wear insignia and carry credentials. Wearing insignia without credentials leaves only the credential requirement unmet. | `highway_inspector_credentials`, `highway_inspector_unverified` |
| 72 | Transport departments and highway administrations must strengthen oversight of their inspectors’ enforcement conduct even while illegality remains unresolved. Once unlawful conduct is established, prompt correction and handling according to law are checked separately. | `highway_oversight_duties`, `highway_oversight_affiliation` |
| 71(3), 72 | Missing credentials and a finding of illegality are assessed separately. With enforcement established and illegality unresolved, oversight is due while the trigger for correction and handling remains unresolved. | `highway_credentials_and_oversight` |

Responsibility for the conduct is assessed separately from the damage. Timeliness, competence and illegality require external findings. Coverage is limited to paragraph 3 of Article 71 and to enforcement oversight and the two responses to unlawful conduct in Article 72. The model does not decide overall inspection legality, management and education, sanctions or exemptions.
