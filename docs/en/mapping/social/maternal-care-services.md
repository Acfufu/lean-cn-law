## What must premarital and maternity care cover?

Module `CnLaw.Semantics.Social.MaternalInfantHealth.CareServices`, namespace `CnLaw.Semantics.Social.MaternalInfantHealth.CareServices`.

The [Maternal and Infant Health Care Law of the PRC][law] (cn_06_011) first took effect on 1995-06-01. The [second amendment][decision] of 2017-11-04 took effect on 2017-11-05. The [NPC catalogue][list] lists this edition. A search on 2026-12-18 found no amendment or repeal after 2026-08-28. The passages cited from the Beijing Municipal Health Commission match the pinned mirror (`lexifina/china-law@8cfb75cf/法律/母婴保健法`).

| Article | Test and limits | Theorems |
| --- | --- | --- |
| 7 (1–2) | For services offered to citizens by a medical and health institution, an examination alone leaves premarital health education and counselling uncovered. | `premarital_service_scope_iff` |
| 11 | An examinee who disputes the result may seek technical appraisal. Without confirmed examinee status the answer is unresolved. Eligibility alone does not establish receipt of a certificate. | `premarital_applicant_iff`, `premarital_applicant_pending` |
| 14 (1–2) | Either women of childbearing age or pregnant or postpartum women qualify, including those in both groups. Once maternal and infant guidance, maternity care and fetal care are confirmed, newborn care determines overall coverage. | `maternity_service_scope_iff`, `maternity_newborn_pending`, `maternity_newborn_status_of_eligible` |
| 20 | After a woman has given birth to a child with severe defects, each spouse must undergo examination at a county-level or higher medical and health institution before the next pregnancy. A confirmed failure of either spouse’s timing or facility level requirement gives a negative result. If no requirement has failed but evidence is incomplete, the result remains open. Unknown history leaves the result open. | `repeat_pregnancy_both_iff`, `repeat_pregnancy_late_exam`, `repeat_pregnancy_unknown_history`, `repeat_pregnancy_exam_negated_iff`, `repeat_pregnancy_exam_pending_iff` |
| 22 | When hospital delivery is impossible, the same attendant must have training and the requisite skills and perform an aseptic delivery. Delivery outside hospital alone does not establish impossibility. | `delivery_safeguards_iff`, `delivery_scope_pending` |
| 23 (first clause) | For a medical and health institution or home birth attendant, check both compliance with the State Council health department’s rules and issuance of the uniform birth certificate. Unlisted, unknown or conflicting identities leave the result open. With exactly one role confirmed, a known procedural failure or confirmed non-issuance gives a negative result. Otherwise, any unresolved item leaves the result open. | `birth_certificate_compliance_iff`, `birth_certificate_negated_iff`, `birth_certificate_pending_iff`, `birth_certificate_other_actor`, `birth_certificate_conflicting_roles`, `home_birth_procedure_pending` |

Articles 7 and 14 assess institutional offerings. No single visit needs to include every service. Assess each category against its statutory description. Identity, clinical history, timing, institutional level and procedure require external evidence. Missing or conflicting evidence remains unresolved. A negative result concerns only the tested conditions. Article 23 here determines neither independent signing authority nor reporting duties in the second clause.

The [implementing measures][rules] (2023 revision) identify the examinee as recipient in Article 14. Article 32 separately governs applications for further diagnosis. The model checks only the applicant and objection in Article 11 of the Law. Article 24 of the measures addresses home delivery. See [medical advice](maternal-infant-medical-advice.md) for Articles 8, 9 and 16–19 and [appraisal](maternal-infant-health.md) for the reference in Article 10 and Articles 25–27.

**Registration context outside the model**. [Civil Code Articles 1049 and 1053][code] address registration and premarital disclosure of serious illness respectively. [Marriage Registration Regulations Articles 8 and 9][registration] (effective 2025-05-10) list neither a general examination certificate requirement for mainland residents nor refusal for its absence. Article 12 of the Law retains certificate language. Articles 10 and 16 of the measures address examination and verification in areas implementing premarital examinations. Application in individual cases awaits legal review. No registration outcome follows from these service or application tests.

[law]: https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992827.html
[decision]: https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm
[list]: https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=23
[rules]: https://www.fxqhm.gov.cn/content/2026/1090625.html
[code]: https://nmca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_fa4b2d35db784827b280bc785e8df7d5.html
[registration]: https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202505/t20250508_4084522.html
