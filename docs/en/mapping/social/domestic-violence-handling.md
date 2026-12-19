---

## Domestic violence response, written warnings and evidence

Module `CnLaw.Semantics.Social.DomesticViolence.Handling`, namespace `CnLaw.Semantics.Social.DomesticViolence.Handling`.

The [Anti-Domestic Violence Law of the People’s Republic of China](https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml) (`cn_06_023`) was adopted on 2015-12-27 and took effect on 2016-03-01 under Article 38. The [list of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) dated 2026-08-28 records adoption in 2015. The [2026-11-06 decision](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) does not amend this law. No subsequent amendment or repeal was found as of 2026-12-18. The cited text matches the pinned mirror (`lexifina/china-law@8cfb75cf/法律/反家庭暴力法`).

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| 7.2 | A medical institution treating a victim must keep clinical records. A missing record leaves the duty in place. An injury assessment is a separate matter. | `dv_record_trigger`, `victim_record_iff`, `victim_record_duty` |
| 13.1 | The second sentence requires the relevant unit to help and respond upon receiving a complaint, report or request for help. | `dv_unit_help_iff` |
| 15.1 | A request to a unit can leave police receipt unknown. Once notified, police must dispatch promptly, stop the violence, investigate and collect evidence under applicable rules, and assist with both medical care and injury assessment. | `dv_response_trigger`, `dv_response_complete_iff`, `help_without_police_report` |
| 16.1 | Both minor circumstances and a legal basis for withholding public security punishment are required. Police criticism and education or a written warning count as listed responses. Issuance cannot resolve an unknown punishment condition. | `dv_minor_trigger`, `dv_minor_measures_iff`, `dv_minor_pending_penalty` |
| 16.2 | The warning must identify the perpetrator, state the facts and prohibit further domestic violence. This checks the express minimum. | `dv_warning_fields_iff` |
| 17.1 | Education alone leaves delivery unassessed. After issuance police must deliver to both parties and notify the relevant residents’ or villagers’ committee. Check each applicable committee separately. | `dv_delivery_iff`, `dv_education_without_letter` |
| 17.2 | Check each relevant committee and police station separately. Visits follow individual receipt. Supervision concerns the perpetrator. Known victim receipt triggers a visit even if the perpetrator’s receipt is uncertain. | `dv_follow_up_trigger`, `dv_follow_up_iff`, `dv_one_receipt` |
| 18 | A county or districted city government may establish a temporary shelter independently or through a relief agency for temporary living assistance to victims. Unmatched authority or arrangement leaves the answer open. | `dv_shelter_choices`, `dv_shelter_unmatched` |
| 20 | In a domestic violence case, a police dispatch record, written warning or injury assessment can each provide evidence for the court to consider. If all are absent, the result depends on other usable evidence. | `dv_evidence_route_iff`, `dv_evidence_open` |

Use the same incident and document throughout. Encode missing or conflicting facts as undetermined. A negative answer concerns only the condition tested. Timeliness and performance under Article 15.1 require external findings. The [existing placement model](family-violence-protection.md) covers capacity, danger and civil affairs placement under Article 15.2. Article 18 does not decide emergency admission.

[Guidance on implementing domestic violence warnings](https://www.jinjiang.gov.cn/ztzl/jjgazl/flfg/202412/t20241231_3124919.htm), points 6–7, 10–12 and 16, informs the scope. Article 16 checks whether at least one listed response occurred. It leaves appropriateness and concurrent use unassessed. Verify delivery and receipt separately. Refusal to sign alone does not establish failed delivery. Visit intervals are outside the model. Article 20 leaves sufficiency and factual findings to the court. No legislative defect is claimed. Legal review and independent text comparison remain pending.
