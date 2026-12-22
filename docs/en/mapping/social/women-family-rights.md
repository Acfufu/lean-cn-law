---

## Women’s family property rights, guardianship and child custody

Module `CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren`, namespace `CnLaw.Semantics.Social.WomenFamilyRights.PropertyAndChildren`.

The [Law of the People’s Republic of China on the Protection of Rights and Interests of Women](https://gzca.miit.gov.cn/zwgk/zcwj/zcfg/art/2022/art_47b4c78a8f52484587e1b198c52fa909.html) (`cn_06_007`) was [revised and promulgated on 2022-10-30 and took effect on 2023-01-01](https://wb.flk.npc.gov.cn/flfg/PDF/7beea84685184f02979044b09caf7844.pdf#page=1). The [national legislature’s list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23) records this edition. A search on 2026-12-19 found no further revision adopted after 2026-08-28. The cited paragraphs match the pinned mirror `lexifina/china-law@8cfb75cf/法律/妇女权益保障法`.

| Provision | Scenario and boundary | Theorems |
| --- | --- | --- |
| 55(2) | An application within this provision triggers the listing duty. Even if the register lists every family member with rights, omitting one from the certificate leaves a gap. | `rural_listing_gap` |
| 55(2) | Both compensation agreements for expropriation and resettlement and those for requisition must identify the woman entitled and record her rights. If her name appears but the content is unverified, only the latter check remains open. | `rural_compensation_gaps` |
| 58(2) | For a widow disposing lawfully of property she inherited, protection can be established even while interference by an organization or individual remains unverified. | `widow_protected_act` |
| 59 | A widowed daughter-in-law who fulfilled the main support obligation to her parents-in-law qualifies in the first order. Representation by her children affects only the coexistence check. Both outputs remain open if her status is disproved or unknown. | `widow_rank_independent`, `widow_relation_unconfirmed` |
| 58(2), 59 | Even where both grounds coexist, acquisition of the particular asset still needs proof. | `widow_rank_before_disposition` |
| 66(2) | The wife may request her name on the certificate for jointly owned immovables and for jointly owned movables eligible for joint registration. Only the latter need that extra check. Correction and objection procedures fall outside this test. | `spousal_name_scope`, `spousal_name_asset_split` |
| 70(2) | For a minor, the bar on interference with maternal guardianship applies if the father has died, lacks capacity as guardian or is otherwise unable to serve. Other circumstances must actually prevent him from serving. | `maternal_guardian_bar` |
| 71 | In divorce proceedings concerning a minor’s care, the mother’s request following loss of reproductive capacity merits priority consideration only under conditions most favorable to the child. | `maternal_priority_limits` |
| 70(2), 71 | If the father lacks guardianship capacity, maternal guardianship is protected. With all other custody conditions met, priority remains open if the child’s best interests are unresolved. | `maternal_guardianship_vs_priority` |

Each check concerns one event and subject. Unverified or conflicting evidence leaves the fact unresolved. Other facts may still determine the result. A negative answer concerns only the condition tested and gives no permission to interfere. Main support, lawful disposition and the child’s best interests require external assessment. The models neither divide the estate nor award custody.
