## 民用交通资源征用、国防运输优先与重点目标保障

[《中华人民共和国国防交通法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202307/t20230724_3205417.html)（`cn_04_061`，2016-09-03 通过，2017-01-01 施行）。所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/国防交通法` 一致。

模块 `CnLaw.Semantics.Administrative.DefenseTransport.Mobilization`，命名空间 `CnLaw.Semantics.Administrative.DefenseTransport.Mobilization`。

普通平时，承担国防运输任务的组织仍须优先安排。第12条第1款指向特别情形下动员措施的法律依据，第35条第2款直接约束任务承担者。两项分别核对。

| 条款 | 事实与边界 | 定理 |
| --- | --- | --- |
| 7.1 | 人民政府须达县级（含本级）并有国防需要。民用运载工具、交通设施、交通物资以外的对象另核民用交通资源属性。人民政府身份未获确认时结果未定。身份确认后，其他资源仍须同时满足层级、需要和资源属性三项条件。 | `requisition_listed_threshold`、`requisition_open_resource`、`requisition_open_status`、`requisition_wrong_actor` |
| 12.1 | 战时或平时特殊情况，且需要采取交通领域国防动员措施，才触发本款转引。 | `transport_referral_iff` |
| 35.2 | 公民或组织承担国防运输任务却未优先安排，普通平时也能查出这项缺失。主体身份或任务承担未获确认时，结果未定。两者均确认后，已优先安排则无遗漏，未安排则有遗漏，是否优先安排不明则待核。 | `transport_priority_omission`、`transport_priority_omission_status`、`priority_assignment_unconfirmed`、`priority_without_mobilization` |
| 36.2 | 承担战略投送支援任务的企业须编组人员和装备、按规定制定实施预案、满足必要的训练和演练要求。人员编组不能替代装备编组。 | `deployment_preparation_iff`、`deployment_equipment_missing` |
| 41 | 各级国防交通主管机构组织政府有关部门和有关军事机关制定方案，须明确重点交通目标、线路、保障原则、任务、技术措施和组织措施。 | `transport_plan_complete` |
| 43 | 对方案确定的重点目标，管理单位和预定承担保障任务的单位都须编制预案并准备。即使组织措施尚待核实，仍可单独查明目标指定和准备情况。 | `target_preparation_iff`、`transport_plan_partial_evidence` |
| 44.1 | 两类单位遇破坏威胁须立即启动预案并准备。遭受破坏须按分工迅速组织加固和抢修、抢建，尽快恢复交通。两项可同时触发，未编预案不消除响应要求。 | `key_target_response_pair`、`unprepared_target_both_triggers`、`target_damage_without_warning` |
| 44.2 | 与国防运输有关的其他交通工程设施受损，管理单位须及时按管理关系向上级报告，同时组织修复。 | `other_facility_both_steps` |
| 48.3 | 专业保障队伍人员参加训练或演练，生活福利待遇参照民兵参加军事训练的有关规定。身份未确认时保持未定。 | `support_welfare_participation`、`support_welfare_membership_unconfirmed` |

第7条第2款把组织实施和补偿转交有关法律、行政法规。仅通过第1款所查条件，不能认定征用合法。若适用[《中华人民共和国国防动员法》](https://gdb.hlj.gov.cn/rfb/c113063/202608/c00_31970730.shtml)（2026-08-28 修订，2026-10-01 施行），另查第63至65条。第67条要求用毕及时组织返还，改造后先恢复原使用功能，毁损、灭失或者因征收、征用造成直接经济损失时给予公平、合理的补偿。参见[已有返还与补偿模型](../../../CnLaw/Semantics/Administrative/DefenseMobilization/ResourceMeasures.lean)。

每项事实由外部核定。证据矛盾未解时该项记未定。第44条第1款只判断触发，未检查实际响应速度。第48条第3款不计算待遇金额。逐条原文与规则的独立对照及法学复核待开展。
