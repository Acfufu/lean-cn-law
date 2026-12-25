## 《网络数据安全管理条例》重要数据识别、安全治理、风险评估与年度报告

[《网络数据安全管理条例》](https://flk.npc.gov.cn/detail?id=ff808181927f0e7b0192949a1da4355d)（国务院令第 790 号，2024-09-24 公布，2025-01-01 施行，已入库 `network_data_security_regulation`）第28、29条第2款、第30条至第33条及第62条第（四）、（八）项。本专题由两个模块组成：`CnLaw.Semantics.NetworkData.ImportantDataOversight`（`CnLaw/Semantics/Economic/NetworkData/ImportantDataOversight.lean`，第28、29条第2款、第30条）与 `CnLaw.Semantics.NetworkData.ImportantDataAssessment`（`CnLaw/Semantics/Economic/NetworkData/ImportantDataAssessment.lean`，第31条至第33条、第62条第（四）、（八）项）。

三值事实状态中，未核事实保持未决；否定仅表示已核事实排除该条件，不代表免责。人数与用户数均用自然数（人），法条“以上”含本数。本专题只核重要数据识别、治理、评估与报告义务；第35条数据出境条件与第55至58条处罚归属及罚款分档已分别由既有 `CnLaw.Semantics.DataExport.Conditions`、`CnLaw.Semantics.DataExport.Liability` 模块覆盖，第37至39条数据出境评估与禁止性规则留待后续建模，第40条属于第六章网络平台服务提供者义务，不在本专题范围内。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 28 | 处理1000万人以上个人信息（含本数）的网络数据处理者，达到人数门槛；第28条把第30、32条的重要数据处理者义务扩及该类处理者，但不扩及第31、33条。9,999,999 人不触发，10,000,000 人触发；非重要数据处理者达到门槛时适用第30、32条。 | `article28_threshold_iff`、`article30Or32_applicability_iff`、`article28_edges` |
| 29(2) | 网络数据处理者未按国家规定识别重要数据、识别出重要数据而未申报，或对已确认的重要数据未履行保护责任的，违法条件成立；未识别出重要数据时不单独触发申报违反。对确认为重要数据的，相关地区、部门未告知亦未公开发布的，告知公开义务违反条件成立。 | `article29_processor_breach_iff`、`article29_notice_duty_iff`、`article29_edges` |
| 30(1) | 重要数据处理者应明确网络数据安全负责人和管理机构；管理机构应履行制度建设与预案、风险监测评估演练培训及处置、投诉举报受理处理三项职责。任一项无法定履行即违反第1款。 | `body_duties_complete_iff`、`article30_para1_breach_iff`、`article30_edges` |
| 30(2) | 网络数据安全负责人须具备专业知识、相关管理工作经历、由管理层成员担任并享有直接向主管部门报告权；四项缺一即违反第2款。 | `article30_para2_breach_iff`、`article30_edges` |
| 30(3) | 掌握主管部门规定特定种类、规模重要数据的处理者，须对负责人和关键岗位人员进行安全背景审查并加强培训；申请公安、国安机关协助为“可以申请”的授权，不是义务前提。 | `article30_para3_breach_iff`、`article30_edges` |
| 31 | 重要数据处理者提供、委托处理、共同处理重要数据前应风险评估；履行法定职责或法定义务的除外。应评估而未事前评估，或未覆盖合法正当必要、风险、接收方诚信守法、合同约束、技术管理措施、其他要求六项重点内容的，违法条件成立；例外未核实前不因缺少评估认定违法。 | `assessment_contents_complete_iff`、`assessment_contents_complete_negated_iff`、`assessment_contents_complete_undetermined_iff`、`article31_required_iff`、`article31_breach_iff`、`article31_edges`、`article31_contents_slot_witnesses` |
| 32 | 重要数据处理者因合并、分立、解散、破产等可能影响重要数据安全的，应采取措施并报告处置方案、接收方名称或姓名及联系方式等；主管部门明确的报省级以上有关主管部门，不明确的报省级以上数据安全工作协调机制。未采取措施或报告内容、对象不符合的，违法条件成立。 | `restructure_report_complete_iff`、`restructure_report_complete_negated_iff`、`restructure_report_complete_undetermined_iff`、`restructure_report_recipient_iff`、`restructure_report_recipient_negated_iff`、`restructure_report_recipient_undetermined_iff`、`article32_breach_iff`、`article32_edges`、`article32_report_slot_witnesses` |
| 33(1)(2) | 重要数据处理者应每年度开展风险评估并向省级以上有关主管部门报送报告，报告须包括基本信息与联系人、重要数据处理情况（不含数据内容本身）、安全制度与技术措施、风险与事件处置、对外提供委托共同处理评估、数据出境情况、主管部门其他要求七项内容；未评估、未报送或任一项内容明确缺失的，违法条件成立，仅缺证而无明确缺失时保持未决。 | `annual_report_contents_complete_iff`、`annual_report_contents_complete_negated_iff`、`annual_report_contents_complete_undetermined_iff`、`article33_annual_breach_iff`、`article33_annual_breach_expanded_iff`、`article33_annual_breach_undetermined_missing_evidence`、`article33_annual_edges` |
| 33(3)、62(8) | 大型网络平台须同时满足注册用户5000万以上或月活跃用户1000万以上（含本数）、业务类型复杂、网络数据处理活动对国家安全、经济运行、国计民生等具有重要影响；仅用户数达标不构成大型网络平台。处理重要数据的大型网络平台服务提供者未在年度报告中充分说明关键业务和供应链网络数据安全等情况的，第33条第3款违法条件成立。 | `large_platform_threshold_iff`、`large_platform_status_iff`、`large_platform_edges`、`article33_extra_breach_iff`、`article33_extra_edges` |
| 33(4) | 存在可能危害国家安全的重要数据处理活动时，省级以上有关主管部门应责令整改或停止处理重要数据等措施；处理者应在被责令后立即按要求采取措施。分别证明主管机关未责令与相对人未立即处置的违法条件。 | `article33_order_breach_iff`、`article33_response_breach_iff`、`article33_national_security_edges` |
| 62(4) | 重要数据定义须同时满足范围要件（特定领域、特定群体、特定区域或达到一定精度和规模之一）与危害可能性要件（一旦遭破坏可能直接危害国家安全、经济运行、社会稳定、公共健康和安全之一）；模型不自行设定数量阈值。 | `important_data_criteria_iff`、`important_data_criteria_edges` |

未纳入本专题的范围：第29条第1款、第3款的目录制定、协调机制职责与鼓励性技术措施；第30条机构职责的具体质量标准；第31条评估报告形式与实质充分性；第32条“等”所指其他情形和额外材料的开放式范围由外部事实核定；第33条报告是否不当包含原始数据内容、第52条的评估审计衔接、第57条处罚档次及第58条转致均不在本模型中重复。所有事实、定性要件、省级以上层级、主管部门是否明确及实际履行情况均由外部核定；模型只核本表条件，不判断行政处罚或民事责任。
