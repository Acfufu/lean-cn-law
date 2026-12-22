## 核事故应急准备、报告与调查分工

模块 `CnLaw.Semantics.Administrative.NuclearSafety.EmergencyResponse`，命名空间 `CnLaw.Semantics.NuclearSafety.EmergencyResponse`。

[《中华人民共和国核安全法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202110/t20211028_958223.shtml)（`cn_04_066`）于[2017-09-01通过并公布](https://www.caea.gov.cn/n6760401/n6760402/c6827752/content.html)，依第94条自2018-01-01施行。[2026-08-28现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列2017年通过本。2026-12-19检索未见此后废止或通过新修法。生态环境部公布的所引条文与固定镜像 `lexifina/china-law@8cfb75cf/法律/核安全法` 一致。

| 条款 | 改变判断的事实 | 证明 |
| --- | --- | --- |
| 56(1) | 营运单位按预案配备设备、培训应急工作人员并演练。设备和培训齐备时，演练未核则待核，确认未演练则三项未齐。 | `nuclear_readiness_components` |
| 58(2) | 核事故发生即须立即报告核设施状况。场外应急响应行动建议另看需要，需要未明不影响报告义务。 | `nuclear_advice_trigger` |
| 58(2) | 须立即向国务院核工业主管部门、核安全监督管理部门和省级政府指定部门报告。漏报一处即未齐。营运单位身份或事故发生未获确认时，不评价报告履行。 | `nuclear_immediate_reports`、`nuclear_report_scope` |
| 59(3) | 依救援工作要求核具体支援。即使无需场外建议，仍可能应支援而未支援。已实施则该项不再欠缺。 | `nuclear_support_outstanding`、`nuclear_support_without_advice` |
| 60(1) | 国务院核工业主管部门或省级政府指定部门任一身份成立即可匹配发布主体。仅有接报的监管职能不足。 | `nuclear_publisher_match`、`nuclear_report_not_publication` |
| 61(2)–(3) | 国务院可负责两类调查处理。对其他主体，核事故本身查国务院授权的部门，场外应急行动查国务院指定的机构。前者已证、后者待核时，只有前者匹配，后者仍待核。 | `nuclear_accident_investigator`、`nuclear_offsite_investigator`、`nuclear_inquiry_separation` |
| 62 | 逐一查核材料、放射性废物运输所经的省级区域。当地场外核事故应急预案或辐射应急预案任一纳入即满足，两者都纳入也满足。 | `nuclear_route_obligation`、`nuclear_route_coverage` |
| 62 | 运输核事故由发生地省级人民政府负责响应。运输途经本地、事故发生在外地时，本地仍须纳入预案，单凭途经不触发本句响应责任。 | `nuclear_transport_site`、`nuclear_transit_elsewhere` |

每次核同一事项。缺证或证据冲突未解的事实记待核。并列必备条件有一项明确不满足即可判缺，择一条件有一项成立即可匹配。营运单位或省级人民政府身份未确认时，相应义务判断待核。第60、61条的否定仅表示未匹配所列身份。

是否立即、是否需要建议、救援要求、授权及指定关系均由外部核实。兼运时逐类核对。第58条只查报告与建议，未评价应急响应措施及后果减轻情况。模型不裁断处罚、其他职权或救援成效。上述分工差异不足以认定法律缺陷。
