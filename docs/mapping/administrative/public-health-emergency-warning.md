## 应急预案、监测报告与预警决定

模块 `CnLaw.Semantics.Administrative.PublicHealthEmergency.PreparednessWarning`，命名空间 `CnLaw.Semantics.PublicHealthEmergency.PreparednessWarning`。

[《中华人民共和国突发公共卫生事件应对法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e8dee9361eaa4d83a63f0c603dbf2df1.html)（`cn_04_081`）于2025-09-12通过，依第65条自2025-11-01施行。下列引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/突发公共卫生事件应对法` 一致。检索2026-08-28以后公开的修改决定，未见本法修正或废止。[2026-11-06修改决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)改动《中华人民共和国突发事件应对法》第29条，与本专题所引条款无关。

| 条款 | 核验边界 | 证明 |
| --- | --- | --- |
| 19(2–3) | 国务院组织制定国家预案。县级以上地方政府须依据上级预案和当地实际，相关部门按职责制定，各自报送备案。三方分别判定，部门未备案不影响地方结果。实际需要、情势变化、演练问题均未构成修订依据时，其他依据待核则及时修订义务待核。 | `health_plan_state_council`、`health_plan_local_government`、`health_plan_department`、`health_plan_levels`、`health_revision_grounds`、`health_revision_open` |
| 20(1.1) | 医疗卫生机构须评估风险、制定相应预案并组织演练。只制定预案不能确认三项均已履行。 | `health_facility_drills` |
| 23(1) | 二级以上医疗机构（含二级）查指定科室、专职人员、组队。基层医疗卫生机构另查指定人员，该项仅取决于基层身份与指定人员情况。 | `health_staffing_graded`、`health_staffing_primary`、`health_staffing_parallel` |
| 28(2) | 县级以上地方政府组织建网并收集信息。具体哨点须按规定报告、配合疾控机构监测。建网不证明某单位已是哨点。 | `health_sentinel_independent`、`health_network_no_site_inference` |
| 33(1–2) | 疾控机构接报即须立即调查核实。监测发现或接报调查核实后发现已发生或可能发生事件，须立即报告同级卫健、疾控部门及上级疾控机构。否认接报却确认就该报告核实后发现，两项待核。 | `health_detection_routes`、`health_inquiry_first`、`health_detection_conflict` |
| 33(2)、35 | 两部门收到事件报告即须立即报本级政府。疾控机构发现可能发生且评估需预警，报告时须同时建议。两部门收建议即须立即组织专家研判，需发布时立即报本级政府。预警评估待核不推迟第33条报告。 | `health_advice_stages`、`health_report_before_warning` |
| 35 | 有上一级的本级政府须及时决定是否发布。发布后须同时上报、通报可能受影响地区的同级政府。必要时可越级，仍须报上一级。需上级防范时同时建议。 | `health_publication_duties`、`health_leap_no_cure`、`health_decision_without_issue` |
| 44(1–2) | 事件发生后有处置需要，国务院及其有关部门查全国或跨省级区域，县级以上地方政府及其有关部门查本区域。实际临时征用或要求技术支持触发依法及时公平合理补偿。能返还的财物还须及时返还。 | `health_taking_jurisdiction`、`health_taking_no_actor`、`health_compensation_basis`、`health_return_additive` |
| 54(2) | 中央和地方两级医药储备是否齐备单独判定。另查国务院工业和信息化部门会同有关部门依需要完善调整、调用、轮换机制。 | `health_reserve_tiers`、`health_reserve_mechanism_status`、`health_reserve_mechanisms` |

按同一事项分别取证。机关身份、管辖、适用的特别规定、及时性及修订理由是否充分由外部核定。身份不符或未核时不作该主体履职判断。未核事实保留未定，独立成立的其他依据仍可决定结果。第33条只核两部门向本级政府报告的路径，其他报送和通报另查。第35条的发布后履行只在确认发布时核查。第44条不以权限已经证成为补偿前提，不算金额。第54条第1款由县级以上政府发展改革部门统筹物资保障，第3款鼓励单位和家庭储备。两款均未建模，不从第2款推出个案调用权。

### 预警级别、措施与法律适用

按本法第2条，重大传染病疫情应对有专门规定时适用[《中华人民共和国传染病防治法》](https://www.jiangmen.gov.cn/jmzrj/gkmlpt/content/3/3541/post_3541336.html)（2025-04-30修订，2025-09-01施行）。其第53条规定向同级疾控部门建议，由该部门及时组织专家研判，两部门在需发布时立即报告同级政府，县级以上政府依权限和程序决定发布。具体案件须先核特别规定，不能直接套用本法第35条的双部门建议路径。

两法未规定时适用[《中华人民共和国突发事件应对法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_397e982fd63443b1acb84057abac899f.html)。第63条按紧急程度、发展势态和可能危害程度划分4级预警，第64条规定县级以上地方政府依权限和程序发布警报，第70条由发布政府适时调整级别并重新发布，符合解除条件时立即解除警报并终止预警期。以上两部法律只用于说明衔接。

本法第37条讲分级响应。第36条要求县级以上政府发布预警后依性质和可能危害至少采取1项措施，如启动预案、责令医疗卫生机构准备或调集物资，并依事态适时调整措施。风险消除后及时宣布解除预警并解除措施，事件发生则立即启动响应。[应急响应专题](public-health-emergency-response.md)已核第36条第2款的部分分流。[发现与报告专题](public-health-emergency.md)已核第30至32条。本专题不重复登记，也不据程序差异认定法律冲突。
