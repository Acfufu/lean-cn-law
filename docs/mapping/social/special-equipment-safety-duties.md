## 特种设备安全管理中，哪些义务需要分别核验？

模块 `CnLaw.Semantics.Social.SpecialEquipment.SafetyDuties`，命名空间 `CnLaw.Semantics.SpecialEquipment.SafetyDuties`。

[《中华人民共和国特种设备安全法》](https://www.samr.gov.cn/tzsbj/zcfg/flfg/art/2019/art_39715c5a62f64e32aa522fcc2afd6298.html)（`cn_06_022`）于2013-06-29通过并公布，2014-01-01施行。2026-12-19核对市场监管总局网页，所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/特种设备安全法` 一致。查阅[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)及其后修改信息，未检出新版通过。[2026-11-06修改十五部法律的决定](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html)未涉及本法。

例如，使用单位已配备作业人员并完成教育培训，仍要核实其上岗前的相应资格。证据不足时，资格一项待核，已查明的培训结果保留。

| 条（款） | 条件与核验结果 | 定理 |
| --- | --- | --- |
| 7 | 单位须同时建立健全安全和节能责任制度。只核这两项。单有检验或检测身份时，单位制度履行待核。 | `equipment_systems_scope` |
| 8(1) | 生产、经营、使用、检验、检测均须遵守有关安全技术规范及相关标准。即使两套责任制度齐备，违反标准仍使这项核验不通过。 | `equipment_standards_both`, `equipment_systems_not_standards` |
| 12 | 单位或个人可向监管部门或有关部门举报涉及特种设备安全的违法行为。任一部门身份成立即可。就该举报，未收到时及时处理义务尚未触发，收件不明则待核。 | `equipment_report_routes`, `equipment_receipt_controls_duty` |
| 13(2) | 按国家规定核配备，另核安全管理人员、检测人员和作业人员的必要安全教育与技能培训。配备不足仍可对已有人员完成两项培训要求。 | `equipment_staffing_checks` |
| 14 | 三类人员逐岗查工作前是否已按国家规定取得相应资格。培训齐备不能证明已取得资格。另查工作中是否严格执行安全技术规范和管理制度，任一明确未执行即未同时满足。 | `equipment_work_requirements`, `equipment_training_not_qualification`, `equipment_execution_failure` |
| 15 | 对本单位生产、经营或使用的设备，自行检测与维护保养均须核验。国家规定实行检验时，及时申报和接受检验缺一不可。已接受检验仍可能申报迟延。 | `equipment_care_scope`, `equipment_inspection_missing`, `equipment_routine_survives` |

逐次输入已核实的业务环节或岗位，兼任逐项核验。单位身份、岗位归属、设备关系或接收部门身份未获确认时，相应履行或举报判断待核。事实冲突未消解时输入未定。并列必要条件中一项明确不满足，另一项未知也不能使两项同时满足。

第15条分别输出日常两项是否齐备、是否须申报并接受检验、义务已触发且已履行、义务已触发且有欠缺。无该项检验要求时末两项均否。要求待核且已知未及时申报时，第三项为否，第四项待核。适用标准、配备和资格细则、必要性与及时性由外部核定。模型不判定违法事实、处罚或整体安全状况。
