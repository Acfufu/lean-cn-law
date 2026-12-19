## 运输工具与货物的检疫查验、卫生处理和移运限制

模块 `CnLaw.Semantics.Administrative.FrontierHealthQuarantine.Inspection`，命名空间 `CnLaw.Semantics.FrontierHealthQuarantine.Inspection`。

[《中华人民共和国国境卫生检疫法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=102318)（全国目录 `cn_04_009`）于 2024-06-28 修订，依第57条自 2025-01-01 施行。商务部转载全文所引片段与固定镜像 `lexifina/china-law@8cfb75cf/法律/国境卫生检疫法` 一致。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明该版，[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。未检得目录日期后对本法的修改或废止决定。

| 条款 | 核验条件与边界 | 定理 |
| --- | --- | --- |
| 9(1–2) | 集装箱等运输设备、货物、行李和邮包等物品、外包装任一归类成立，才核对依法受查与海关准许是否齐备。归类未确认时未决。相关特权与豁免不受影响由外部核实，纳入依法受查事实。 | `cargo_clearance_pair`, `cargo_scope_pending` |
| 10(1) | 进境看首抵口岸，出境看末离口岸。方向未明时取两者一致的判断，分歧时口岸条件未决。海关指定的其他地点仅对货物、物品有效。 | `quarantine_port_routes`, `designated_cargo_only`, `unknown_quarantine_direction` |
| 15(1.1–1.3) | 检疫传染病污染、发现与人类健康有关的病媒生物、其他传播检疫传染病风险，任一项即触发卫生处理及接受海关监督的义务。隔离另查必要性和海关会同有关部门实施的方式。 | `sanitation_any_ground`, `sanitation_no_ground`, `conveyance_joint_isolation` |
| 15(2) | 外国运输工具负责人拒绝处理且无特殊情况，海关应责令在其监督下立即离境。主体不符或未明时未决。特殊情况未核实，不能仅凭拒绝确认该义务。 | `foreign_refusal_order`, `foreign_order_limits` |
| 16(1) | 海关须以检疫医师提供的查验结果为依据。没有传播检疫传染病风险、已实施有效卫生处理，两者满足其一即可。 | `quarantine_certificate_basis`, `quarantine_certificate_alternatives` |
| 18(1–2) | 有传播检疫传染病风险的证据排除过境不查验规则。即使适用不查验规则，境内仅加饮用水也须在指定地点停靠并接受海关监督。补给品种按任一种理解。 | `transit_evidence_exception`, `transit_supply_checks`, `transit_water_supervision` |
| 20(1) | 处理事由只取决于第15条第1款三项事实。须单独存放的条件是事由成立且处理未完成。未完成时，三项事由全否则无此义务，事由未决则义务待核。海关准许仅影响本次移运或提离的禁令。事由成立、未经准许且完成情况未明时，禁令待核。 | `cargo_control_ground_eq`, `cargo_separate_storage_eq`, `cargo_movement_restriction_eq`, `cargo_storage_ground_pending`, `cargo_movement_bar`, `cargo_storage_stages` |
| 20(2) | 只核退运选择。须有转引事由且无法有效处理。处理尚未完成与仍能有效处理可以并存，此时不能据此退运。 | `cargo_return_conditions`, `cargo_incomplete_not_impossible` |

每次核对同一对象在同一阶段的事实。证据冲突未消解时，该事实未决。第20条以已核属本法货物、物品的对象为分析单位。否定仅指所问条件不成立。模型不判断最终通关、处罚、暂停进口或卫生处理技术效果，也不把“立即”换算成固定小时数。

本法第55条对未规定事项指向[《中华人民共和国传染病防治法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_397cd55d710842979494a429d02fa2be.html)等规范。该法 2025-04-30 修订，2025-09-01 施行。第66、68条涉及疫情下的区域或交通卫生检疫决定，本专题不把这些决定条件加入日常口岸查验。人员申报、拒绝查验和转送由既有第11、12条专题处理。
