## Who must report a disagreement, and can a vice chairperson preside over two groups meeting jointly?

Module `CnLaw.Semantics.Constitutional.NpcscRules.GroupMeetings` · namespace `CnLaw.Semantics.NpcscRules.GroupMeetings` · `cn_02_012`

[Rules of Procedure of the Standing Committee of the National People’s Congress, Articles 12–14](https://www.hmo.gov.cn/2026/08/21/ARTIN8oeMqeizcyhnc952f5I260821.shtml). The second amendment was adopted on 24 June 2022. The [amending decision](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3516462.html) took effect on 25 June. On 26 December 2026 we compared the official text with `corpus/national/cn_02_012/articles`. All six paragraphs matched.

A major disagreement or another important circumstance during group deliberations requires the convener to report promptly to the Secretary-General. Ordinary disagreement alone is insufficient. Only a report by the convener to the Secretary-General counts. If processing is ongoing and an omission cannot yet be established, keep delivery unresolved.

Suppose a major disagreement arises. The convener reports to the Secretary-General, but timeliness remains unknown. The duty arose and a breach remains unconfirmed. If the need for a joint meeting is separately established, groups 1 and 2 may meet jointly with a vice chairperson delegated by the chairperson. Registering group 1 twice falls short. Even if these are all the groups, the vice chairperson still needs delegation from the chairperson. With the other conditions met, confirmed absence of delegation defeats the plan. Unverified delegation leaves the result open.

| Article | Test | Theorems |
| --- | --- | --- |
| 12 | Schedule both plenary and group meetings. A joint meeting requires a separate assessment of need. | `meeting_basis` |
| 13.1 | Check the host against the conveners designated by the Council of Chairpersons and the assigned turn. A known mismatch defeats the test even with a missing list. | `rotation_iff`, `wrong_turn` |
| 13.2 | Either a major disagreement or another important circumstance triggers reporting. The gap test requires a triggered duty plus failure to report to the Secretary-General or late reporting. | `report_gap_iff`, `report_pending` |
| 13.3 | Check drafting by the Standing Committee’s administrative office, submission for the Secretary-General’s review and approval, and periodic adjustment. Event positions allow drafting and submission on the same day. | `roster_iff` |
| 14.1–2 | Check all groups jointly as one route. For separate joint meetings count at least two distinct groups per meeting. The chairperson may preside directly. In either format a vice chairperson needs delegation from the chairperson. | `all_chair_iff`, `separate_vice_iff`, `single_group_fails`, `missing_groups`, `vice_pending`, `joint_plan_status` |

### Reproduction

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_012 --articles 12,13,14
lake env lean CnLaw/Semantics/Constitutional/NpcscRules/GroupMeetings.lean
```

In the final example, replacing the IDs in `plan [1,2] .established` with `[1,1]` breaks the affirmative proof. Supply a complete list for one meeting or use `none` for missing evidence. Significance, timeliness, periodicity, rotation and need require external findings. The model sets no rotation schedule and draws no inference about remedies or the validity of resolutions.
