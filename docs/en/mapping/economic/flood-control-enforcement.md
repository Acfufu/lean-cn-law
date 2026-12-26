## Who can impose a fine for occupying flood response supplies?

Module `CnLaw.Semantics.Economic.FloodControl.Enforcement`, namespace `CnLaw.Semantics.FloodControl.Enforcement`.

The [Flood Control Law of the People’s Republic of China](https://yjglj.gz.gov.cn/gkmlpt/content/10/10574/post_10574556.html) took effect on 1998-01-01 under Article 65. The [third amendment](https://fgw.beijing.gov.cn/fgwzwgk/2024zcwj/flfggz/fl/202004/t20200422_3727774.htm) took effect on 2016-07-02. The four articles match the pinned Chinese text for that edition.

[Model](../../../../CnLaw/Semantics/Economic/FloodControl/Enforcement.lean) · [Evidence](../../../../data/semantic_coverage/flood-control-enforcement.json) · cn_05_028

Suppose someone occupies materials reserved for flood response and causes no damage. The order to stop and the duty to remedy still apply. Damage-based civil liability under Article 60 does not follow. The authority may decline a fine. CNY 50,000 meets the ceiling and one fen more exceeds it. If the basin administration’s powers are unclear, its authority to decide the proposed fine remains unresolved. A proposal of CNY 50,000.01 exceeds the ceiling even while authority is unresolved.

| Article and paragraph | Test | Lean theorems |
| --- | --- | --- |
| 37.1 | The ban covers organizations and individuals occupying reserve equipment or materials even without damage. Object and conduct classifications may remain open. | `protected_scope`, `unresolved_scope` |
| 60.1 | For the path from Article 37, check the scope of Article 60 separately. Article 37 names reservoir dams. Inclusion under the open category of Article 60 needs its own assessment. | `dam_distinction`, `open_scope`, `trigger_exact` |
| 60.1 | Stopping and remediation stand independently of a discretionary fine. The ceiling includes CNY 50,000. Damage, public security liability and crime separately control the three additional branches. | `consequences_exact`, `fine_cutoff` |
| 61.1 | Either obstruction or threats suffice if staff of a flood control command body, water authority or river basin administration are performing duties lawfully. Article 61 expressly requires absence of crime for the public security branch. Article 60 has no such express condition. | `obstruction_iff`, `obstruction_status`, `duty_branches`, `different_security_tests` |
| 63.1 | For ordinary administrative penalties and measures in this chapter, the water authority at county level or above or a basin administration within the powers prescribed by the water authority under the State Council can decide. Article 59 is excluded. Civil and criminal liability fall outside these channels. | `ordinary_forum`, `excluded_forum`, `proposed_fine_status`, `basin_fine_iff` |
| 63.1 | For public security penalties under Articles 60 and 61 the proviso refers the choice of authority to the public security penalties law. The ordinary Article 60 fine stays on the general route. | `security_priority`, `security_referrals` |

If the person also threatens staff performing their duties lawfully, assess that conduct separately. Even when the public security condition is met, an unresolved crime assessment leaves both Article 61 branches pending. The model decides neither criminal classification nor cumulative punishment, civil damages, the appropriate fine or the identity of the authority under the other law. A zero proposal tests only the ceiling. `none` represents a decision against a fine.

Reproduce with `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_028 --articles 37,60,61,63` and `lake env lean CnLaw/Semantics/Economic/FloodControl/Enforcement.lean`. The seven projections correspond to records i_82, i_120, i_121 and i_123 in order. Article 63 uses exact conversions for the three paraphrased statements.
