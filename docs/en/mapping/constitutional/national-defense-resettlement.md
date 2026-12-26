## Can reaching the local average offset late reception and placement?

The [National Defense Law of the People’s Republic of China](https://xzca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_b0172c706da44ac1a2b19ab25fb13a90.html) (cn_02_031) was revised on 2020-12-26 and took effect on 2021-01-01 under Article 73. All three paragraphs of Articles 64 and 65 match the pinned text.

Module `CnLaw.Semantics.Constitutional.NationalDefense.Resettlement`, namespace `CnLaw.Semantics.NationalDefense.Resettlement`.

Under Article 65(2), meeting the living standard floor cannot make a late placement timely. Consider a disabled service member who has left active service and whose illness arose in the line of duty. A county people’s government received and placed the person late. A living standard of 100 against a local average of 100 meets the floor but leaves the delay unresolved. Timely reception and placement with a level of 99 against 100 fails the other requirement.

| Provision and projection | Test | Theorems |
| --- | --- | --- |
| Art. 64(1) `generalProjection` | The state must establish a support system independently of any individual case. Proper placement and protection of veterans’ lawful rights and interests require no disability. | `safeguards_by_item`, `veteran_placement` |
| Art. 65(1) `disabilityProjection` | The state and society provide pensions and preferential treatment to disabled service members and special protection by law for living and medical needs. These duties survive exclusion of all causes in paragraph 2. | `other_cause` |
| Art. 65(2) `localProjection` | Under the reading used here, the same disabled service member must have left active service. At least one causal link must connect war or official duty to disability or illness. A people’s government at county level or above qualifies. Other bodies at that level do not. A disproved requirement excludes this route. Otherwise incomplete evidence leaves scope open unless all requirements are met. | `local_iff`, `excluded_iff`, `scope_first`, `illness_pending` |
| Art. 65(2) performance | Both timely reception and placement and the living standard floor are required. Equality suffices. A missing value leaves the comparison open and preserves the separate timeliness finding. | `both_met_iff`, `floor_boundary`, `missing_comparison` |

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_031 --articles 64,65` to inspect all three records and `lake env lean CnLaw/Semantics/Constitutional/NationalDefense/Resettlement.lean` to replay the `review.expected` examples. Each mapping covers the full sentence and checks the actor and conduct separately. Omitting proper placement or medical protection, or requiring a level strictly above the average, leaves the altered text undecoded and pending review. Article 65(2) maps the extracted “及时接收安置残疾军人” to “及时接收安置” in the text and checks actor, prerequisites, timing after discharge and the floor separately.

Supply comparable figures for the same locality, period and indicator scaled exactly to integers, leaving incomparable values absent. They measure no payment amount. Discharge, disability status, causal links, government identity, level and timeliness require external findings. The model leaves jurisdiction, deadlines, adequacy of placement, medical standards, remedies and liability open.
