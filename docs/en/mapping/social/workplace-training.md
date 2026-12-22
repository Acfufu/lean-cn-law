## What else must a special operations worker meet after training on new equipment?

Module `CnLaw.Semantics.Social.WorkplaceSafety.TrainingAndEntry`, namespace `CnLaw.Semantics.WorkplaceSafety.TrainingAndEntry`.

The [Work Safety Law of the People’s Republic of China](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml) (`cn_06_016`) took effect on 2002-11-01. The [amendments adopted on 2021-06-10 took effect on 2021-09-01](https://www.mem.gov.cn/hd/gzly/lyhf/202110/t20211013_399934.shtml). The repository uses that edition for citations. The [decision of 2026-11-06](https://www.mod.gov.cn/gfbw/qwfb/16498472.html) took effect on publication and changed Article 8(1), leaving the provisions below intact. On 2026-12-19 we compared the ministry text and the [fourth amended text](https://nirp.chinacdc.cn/fsaqssjb/fswsfgbzsjb/fgsjb/flsjb/202611/P020261118556976283242.pdf) with the pinned mirror `lexifina/china-law@8cfb75cf/法律/安全生产法`. All quoted excerpts match. The ministry uses a half-width colon after the introductions to Articles 21 and 25, while the mirror and fourth amended text use full-width colons. The excerpts stop before those marks.

Check the same business, relevant actor and proposed start of work. An absent or uncertain role leaves that assessment unresolved. Enter conflicting evidence as unknown. Articles 28 and 30 can be queried separately. The joint test requires confirmed membership in both groups. Clearing these restrictions confers no authorization.

| Provision | Facts and outcome | Proofs |
| --- | --- | --- |
| 21(1)(3) | The principal must organize preparation of the plan and implement it. If implementation is unknown, drafting alone leaves compliance unresolved. | `training_plan_evidence` |
| 25(1)(2) | For each safety management body or officer, participation suffices in place of organizing. Failure to record the training truthfully still defeats compliance. | `training_record_evidence` |
| 27(1) | Both principals and safety officers need knowledge and management skills suited to the business. For someone in both roles, participation and accurate records cannot cure missing skills or failure to implement the plan. | `safety_competence_evidence`, `training_roles_distinct` |
| 28(1) | A worker who has not passed safety education and training is barred from work. Missing evidence alone leaves the bar unresolved. | `worker_training_bar` |
| 29(1) | Any new process, technology or material adopted, or new equipment used, triggers dedicated worker training. A separate output checks for an outstanding duty. Only four negative findings rule out the trigger. | `innovation_training_trigger`, `innovation_training_scope`, `innovation_training_omission` |
| 30(1) | Before starting special operations, personnel need both the prescribed special safety training and the corresponding qualification. Either missing condition bars entry. | `special_work_bar` |
| 28(1), 29(1), 30(1) | For a worker also performing special operations, a known failure on any of the three requirements bars entry. With no known failure, any unknown leaves the result open. Completed training on new equipment cannot replace the qualification. | `combined_training_bar`, `combined_training_unresolved`, `equipment_training_no_substitute` |

Only the listed clauses are modeled. Roles, suitability for the business, novelty, training completion and qualifications require external findings. The model does not assess regulatory examinations, filing of training records, technical safeguards or penalties.
