## 深海申请、作业保护与监督

按[全国人大常委会公报](https://wb.flk.npc.gov.cn/flfg/PDF/05dbc586a70640e790362c06c15f6900.pdf)核对《中华人民共和国深海海底区域资源勘探开发法》（cn_07_017），2016-02-26 通过，2016-05-01 施行。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/深海海底区域资源勘探开发法` 一致。查阅[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)并检索此后修改、废止决定，截至 2026-12-17 未检出本法变动。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

模块 `CnLaw.Semantics.Ecology.DeepSeabed.Activities`，命名空间 `CnLaw.Semantics.DeepSeabed.Activities`。

| 条款 | 核验问题与边界 | 定理 |
| --- | --- | --- |
| 7 | 中国公民、法人或其他组织向国际海底管理局申请前，须向国务院海洋主管部门申请并提交五项材料。迟申请、缺工作计划、缺海洋环境影响资料或缺应急预案均不满足。第五项依主管部门规定核实。 | `seabed_plan_status`, `seabed_application_plan_status`, `application_iff`, `missing_emergency_plan`, `late_application` |
| 9(1)–(3) | 专属权限于合同区域内的特定资源。履约、人身安全、海洋环境保护逐项核查。作业区域内的文物、铺设物受保护，即使文物不属合同资源。其他对象另核。 | `exclusive_iff`, `performance_iff`, `relic_without_exclusivity`, `protection_iff` |
| 11 | 规定事故已发生或可能发生即触发，与是否已采取措施无关。立即启动预案、立即警报、立即向主管部门报告和采取一切实际可行与合理的防损措施缺一不可。主管部门收到报告后及时通报也不能替代承包者发出警报。 | `seabed_trigger_status`, `emergency_iff`, `missing_alarm`, `notice_iff` |
| 13 | 依合同和主管部门规定核查海况调查、基线、影响评估、制定并执行监测方案、影响监测、设备运行和原始记录保存。其余均满足时，记录保存不明则整体未决。 | `monitoring_iff` |
| 18 | 调查主体与取得相关成果的承包者适用同一汇交规则。对已核定的非空组合，副本、样本、目录中每种应交载体都须送达海洋主管部门和其他相关部门。任一载体是否应交尚未核清时，整体待核。接收部门还须登记、保管资料和样本并按规定提供利用。 | `seabed_survey_deposit_iff`, `seabed_contract_deposit_iff`, `seabed_schedule_pending`, `two_forms_iff`, `uncertain_schedule`, `custody_iff` |
| 20 | 定期向国务院海洋主管部门报告活动、环境监测、年度投资及其要求的其他事项。完成监测仍可能漏报，年度投资这一内容不决定报告周期。 | `report_iff`, `monitoring_without_report` |
| 21 | 国务院海洋主管部门可查承包者用于勘探开发的船舶、设施、设备、航海日志、记录、数据等。用途须核实。未列名且无从确认是否纳入时留待核实。 | `inspect_iff`, `unlisted_pending` |
| 22 | 承包者应协助、配合该部门的监督检查。有权查航海日志，仍不足以证明实际发生了检查。检查事实不明时履行判断未决。 | `cooperation_iff`, `power_without_inspection` |

主体或适用场景未确证时，履行判断未决。相互冲突的证据先归入未决。立即、及时、定期均由外部核定。第18条的汇交组合依有关规定输入，组合为空或未核清时不判断履行。该条未明列保密条件，个案利用限制另核。第9条第4款转引的规范、许可与处罚均未建模。逐条原文与规则的独立对照及法学复核待开展。
