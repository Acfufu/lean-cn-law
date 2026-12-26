## Does a move require a registration update? Who approves a training call-up?

[PRC Law on Reservists](https://tyjrswj.beijing.gov.cn/fwzl/yjyf/202301/t20230103_2889927.html), Articles 30–33, adopted on 2022-12-30 and effective from 2023-03-01 under Article 65. The [NPC catalogue, page 15](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15) lists the 2022 enactment. Article 30(1) uses full-width parentheses in the pinned text under `corpus/national/cn_04_078/articles` and half-width ones in the government publication.

Module `CnLaw.Semantics.Administrative.Reservists.CallUp`, namespace `CnLaw.Semantics.Reservists.CallUp`. Evaluate one person and matter at a time. Report and management results indicate applicability. Gap results indicate a shortfall. Unresolved or conflicting evidence stays `undetermined` unless another fact decides the result.

| Provision | Decision | Check |
| --- | --- | --- |
| 30(1) | The reservist reports promptly to the military unit. A move alone or a contact change alone suffices under the list reading of “以及”. The cumulative reading requires both an important event and a contact change. After a confirmed move, an unresolved contact change leaves only the cumulative result unresolved. | `personal_routes`, `report_readings` |
| 30(2) | The reservist’s organization and applicable township government or subdistrict office must promptly report to the military service organ of the county, autonomous county, city without districts or municipal district government. Each reading carries over independently of whether the reservist reported. Serious misconduct or illegality, disappearance or death each suffices under either reading. | `move_reports`, `local_causes`, `missing_triggers_both`, `routing` |
| 30(3) | The military unit must establish a mutual reporting system with the above authority and track reservists accurately. | `exchange_conditions` |
| 31 | The relevant military service organs must promptly update the record when a move or another qualifying cause necessitates a change of registration location. If the need is unresolved and a timely update is known to be absent, the gap remains unresolved. | `update_conditions`, `move_boundary` |
| 32(1), (3) | The unit notifies the reservist and informs both the reservist’s organization, where present, and the military service organ at the place of registration. Both institutions must assist. Personal notice alone cannot satisfy all routes. | `notice_routes`, `assistance_conditions`, `training_routes` |
| 32(2) | Training alone falls outside this approval requirement. Under Article 26(2), military authorities at or above theater command level separately determine annual training time according to need. Readiness duty or non-war military operations require military approval at or above theater command level. Lower approvals alone establish a gap only after a complete search. Without a qualifying approval, incomplete records or unknown ranks leave approval unresolved. | `approval_status`, `approval_threshold`, `approval_scope`, `approval_anywhere` |
| 32(4) | For a specified inclusive window of 8 to 10, arrival at the right place at 10 qualifies. Arrival at 11 or at the wrong place at 9 fails. | `arrival_status`, `arrival_compliant_iff` |
| 33 | The military unit manages reservists under military rules during actual participation. A planned call-up alone does not establish participation. | `management_status`, `management_iff` |

Other qualifying matters, timeliness, rank, notice, validity and time units require external findings. Unknown arrival times and reversed windows leave timing unresolved. Test one appearance at a time. Neither reading settles the interpretation. No sanctions, release from duties, invalidity or separate remedy are inferred. See [Service](reservists-service.md) for Article 36 mobilization.

### Reproduction

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_078 --articles 30 31 32 33
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.Reservists.CallUp
```
