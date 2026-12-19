## 油气管道运行中，谁须排除隐患，谁须报告事故？

模块 `CnLaw.Semantics.Economic.PipelineProtection.OperationSafety`，命名空间 `CnLaw.Semantics.Economic.PipelineProtection.OperationSafety`。

[《中华人民共和国石油天然气管道保护法》](https://www.bjhr.gov.cn/zt/xzzfxxgs/ztqzfbm/bjhrcsglw/cgwzfyj/202606/t20260630_4739471.html)（`cn_05_043`）于 2010-06-25 通过，依第 61 条自 2010-10-01 施行。所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/石油天然气管道保护法` 一致。核对[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=20)及[修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)，该决定未涉及本法。检索至 2026-12-18，未见 2026-08-28 后修改或废止本法的决定。

同一外部安全隐患可能重大但企业能自行排除，也可能不重大却确有排除困难。前者触发第 6 条的组织排除职责，后者触发第 25 条的企业报告义务。两项条件都满足时，两项义务可以并存。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 第6条 | 县级及以上地方政府须组织排除本辖区重大外部隐患。机关类别或层级辖区不符时未定。 | `pipeline_local_mandate`, `pipeline_local_scope` |
| 第22条 | 企业须健全巡护制度并配专人日常巡护。巡护人员发现危害情形或隐患后，按规定及时报告仍不能替代及时处理。 | `pipeline_daily_patrol`, `pipeline_patrol_response`, `pipeline_patrol_report_alone` |
| 第23条 | 定期检测、维修和保持良好状态与高风险区段、场所的重点监测及有效预防分开核验。漏做重点监测仍保留高风险认定。不符合安全使用条件即触发处置义务，无论是否已处置。及时更新、改造或停止使用任选其一。 | `pipeline_upkeep_risk_status`, `pipeline_upkeep_protection_status`, `pipeline_upkeep_layers`, `pipeline_unsafe_trigger_status`, `pipeline_unsafe_alternatives` |
| 第25条 | 企业发现隐患须及时排除。外部隐患且自行排除确有困难才触发本条报告义务，报县级以上地方政府管道保护主管部门。主管部门接报后须及时协调排除或报请政府及时组织排除。 | `pipeline_hazard_report`, `pipeline_removal_pending_difficulty`, `pipeline_distinct_triggers`, `pipeline_hazard_followup` |
| 第38条 | 紧急抢修可先行使用他人土地或设施。行使后须及时告知所有权人或使用权人，给其造成损失另须依法赔偿。 | `pipeline_repair_permission`, `pipeline_repair_notice_loss` |
| 第39条第1款 | 企业须制定预案，报管道所在地县级政府管道保护主管部门备案，配备人员和设备并定期演练。 | `pipeline_preparedness` |
| 第39条第2款 | 事故发生即触发响应。立即启动预案和有效消除或减轻危害分别核验。迟启动仍可能有效减轻危害，立即启动也可能未控制危害。逐一判断单位或居民是否可能受害以确定及时通报义务。依法报告须核事故发生地县级政府管道保护主管部门、安全生产监督管理部门和其他有关部门。 | `pipeline_accident_trigger_status`, `pipeline_accident_start_status`, `pipeline_accident_control_status`, `pipeline_accident_notice`, `pipeline_accident_control`, `pipeline_accident_reports`, `pipeline_exposure_unknown` |
| 第39条第3款 | 主管部门接报后须按规定及时上报，并依实际情况组织处置或报请政府及时启动区域预案、组织处置与救援。只组织处置仍不足。 | `pipeline_accident_escalation`, `pipeline_receipt_difference` |

一次只查同一管道和事件。适用范围、主体资格、辖区、风险程度、时效和措施是否有效均须外部核定。主体不符或未核定时不评价该主体。事实分成立、否定和未定，矛盾证据按未定输入。否认制定却确认同一预案已备案时，准备情况未定。否认使用却确认该使用致损时，告知和赔偿未定，先行使用权限仍按紧急与抢修判断。

履行结果合并检查触发与落实，否定只说明该组合不成立。第 39 条第 2 款只核通报是否应当发生，可能受害未明不影响已经触发的启动义务。报告履行与实际接报分别取证，报请政府不代表政府已启动预案。不据此判罚或推定免责。第 42 条的停运、封存和报废防护与备案已有研究，本专题不重复登记。
