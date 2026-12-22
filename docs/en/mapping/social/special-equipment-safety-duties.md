## Which special equipment safety duties require separate checks?

Module `CnLaw.Semantics.Social.SpecialEquipment.SafetyDuties`, namespace `CnLaw.Semantics.SpecialEquipment.SafetyDuties`.

The [Special Equipment Safety Law of the PRC](https://www.samr.gov.cn/tzsbj/zcfg/flfg/art/2019/art_39715c5a62f64e32aa522fcc2afd6298.html) (`cn_06_022`) was adopted and promulgated on 2013-06-29 and took effect on 2014-01-01. On 2026-12-19 the cited passages on the market regulator’s website matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/特种设备安全法`. A search of the [catalogue of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) and subsequent amendments found no newly adopted edition. The [decision of 2026-11-06 amending fifteen laws](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html) did not cover this law.

For example, a user unit may have staffed an operator post and completed education and training. If evidence of the operator’s prior qualification is missing, that check remains open while the training result stands.

| Article (paragraph) | Conditions and results | Theorems |
| --- | --- | --- |
| 7 | Production, business and user units need both safety and energy conservation accountability systems. Inspection or testing alone leaves this check unresolved. | `equipment_systems_scope` |
| 8(1) | All five activities, including inspection and testing, require compliance with both applicable safety technical specifications and related standards. Both systems may be in place while a standard is breached. | `equipment_standards_both`, `equipment_systems_not_standards` |
| 12 | Any unit or individual may report a suspected safety violation to the regulator or a relevant department. Either capacity suffices. For a qualifying report, nonreceipt leaves the prompt handling duty untriggered and uncertain receipt leaves it unresolved. | `equipment_report_routes`, `equipment_receipt_controls_duty` |
| 13(2) | Check staffing against national rules separately from necessary safety education and skills training for safety managers, testing personnel and operators. Existing staff may have received both even if staffing is inadequate. | `equipment_staffing_checks` |
| 14 | For each post, check the corresponding qualification under national rules before work. Training alone cannot establish it. Check strict observance of the safety technical specifications and management rules during work separately. A breach of either defeats joint compliance. | `equipment_work_requirements`, `equipment_training_not_qualification`, `equipment_execution_failure` |
| 15 | Self-testing and maintenance both apply to equipment produced, handled or used by the unit. Where national rules require inspection, timely declaration and submission to inspection are both necessary. Inspection may take place despite late declaration. | `equipment_care_scope`, `equipment_inspection_missing`, `equipment_routine_survives` |

Supply a verified activity or post and check concurrent roles separately. Unconfirmed unit status, role, equipment link or recipient capacity leaves the corresponding assessment open. Enter unresolved conflicting evidence as unknown. One known failure defeats a conjunction even if the other fact is unknown.

Article 15 returns routine compliance, the inspection duty, a triggered and fulfilled duty, and a triggered duty with a shortfall. When inspection is not required the last two are both negative. When the requirement is uncertain and timely declaration has failed, the third is negative and the fourth unresolved. Applicable standards, staffing and qualification rules, necessity and timeliness require external findings. The model does not decide whether a violation occurred, impose penalties or assess overall safety.
