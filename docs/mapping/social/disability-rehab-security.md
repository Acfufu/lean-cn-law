## 残疾人康复服务、社会保障与无障碍环境

[《中华人民共和国残疾人保障法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e9c44b3164b84489b5c315e27753dc24.html)（`cn_06_004`）的[修改决定](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)自公布之日 2018-10-26 起施行。所引官方文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/残疾人保障法` 一致。2026-12-18 核查[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)并检索后续决定，未发现 2026-08-28 后修改或废止本法的决定。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)不涉及本法。

模块 `CnLaw.Semantics.Social.DisabilityRehabSecurity.SupportAndAccess`，命名空间 `CnLaw.Semantics.Social.DisabilityRehabSecurity.SupportAndAccess`。

| 条款 | 条件与边界 | 定理 |
| --- | --- | --- |
| 17.3 | 残疾人教育机构、福利性单位及其他为残疾人服务的机构须创造条件并开展训练。只具备条件还不够。机构无法归类时履行未定。 | `training_iff` |
| 47.3 · 48.1 | 残疾且生活确有困难是共同对象条件。社保补贴另核国家有关规定。该项未核时，仍可确认生活、教育、住房或已核实的其他社会救助范围。项目待查且对象条件未被否定时，范围未定。 | `hardship_routes`, `insurance_target_exact`, `pending_rules`, `unknown_relief` |
| 48.2 | 残疾人家庭已享受低保，之后仍有特别困难，才涉及县级以上地方人民政府另采措施。县级在内。否认享受却确认待遇后仍有特别困难，家庭与机关判断均未定。层级不明或低于县级时不判该机关义务。 | `household_target_exact`, `household_iff`, `household_limits` |
| 48.3–4 | 各级人民政府按规定救助贫困残疾人。配置和更换器具都核必要性，基本医疗和康复服务不受这项限制。残疾且生活不能自理即可确认护理补贴对象。给付另核地方政府身份与具体情况。 | `medical_iff`, `nursing_target_exact`, `nursing_iff` |
| 49.1 | 地方各级人民政府按规定供养。无劳动能力和无生活来源均须成立，另须无扶养人或扶养人不具扶养能力。既称无人扶养又确认存在无能力的扶养人时未定。 | `maintenance_iff`, `contradictory_support` |
| 49.3 | 供养、托养机构及其工作人员对残疾人有侮辱、虐待、遗弃任一行为即触及禁令。主体或受保护人未确认时不判违反。 | `abuse_iff`, `abuse_scope` |
| 53.2–3 | 新建、改建、扩建建筑物、道路或交通设施均核国家有关工程建设标准。其他设施另核范围。各级人民政府和有关部门逐步推进已建成设施改造，其中公共服务设施与残疾人日常工作、生活密切相关时优先。 | `listed_standard`, `unlisted_standard`, `retrofit_scope_exact`, `priority_iff` |
| 55.1 | 公共服务机构和公共场所为残疾人服务。语音和文字提示、手语、盲文均属明列方式，其他方式另核。方式归类与是否同时提供优先、辅助性服务分查。 | `listed_service_exact`, `service_pair`, `service_unknown` |
| 55.2 | 公共交通工具逐步达标的履行与有条件的公共停车场设置专用停车位的义务分别判断。公共场所的一般服务要求见前款。 | `transport_separate` |
| 58 | 盲人携带导盲犬出入公共场所须遵守国家有关规定。守规情况待查时仍能确认义务。未核场景不判违规。 | `guide_dog_result_exact`, `guide_noncompliance`, `guide_pending` |

每次核同一个案。同一事实的证据冲突填未定。已知一项必要条件不成立时可以否定合取。主体未确认时不评价履行。未确认属于明列事项时，须另有证据才能认定在开放范围内。模型不核给付金额、救助渠道数量、工程期限、个案所需交流方式的完整组合或处罚。

[《中华人民共和国社会救助法》](https://mzj.zhengzhou.gov.cn/mzyw/10033884.jhtml)依第78条自 2026-07-01 施行。其第16条另列法定赡养、抚养、扶养义务人及履行能力。第49条的对象判断不能直接替代特困人员供养认定，也不决定护理补贴能否兼领。

第50条第1款随身必备辅助器具免费携带已有[乘车专题证明](../../../CnLaw/Semantics/Social/CareAndAccess/Participation.lean)。第48条第3款核配置和更换救助。这两项判断均不能决定乘客票价。

[《中华人民共和国无障碍环境建设法》](https://hljca.miit.gov.cn/zwgk/zcwj/flfg/art/2023/art_08620fa0fb4d49db976e2de574f50130.html)依第72条自 2023-09-01 施行。第12、18条涉及建设标准和改造计划。第24条要求停车场按标准设置无障碍停车位和标志标识。第25条区分新投入运营和既有交通工具，既有工具不具备改造条件时运营单位须采取替代措施。第46条要求经营管理、运营单位提供服务犬通行便利，携犬人须为犬佩戴明显识别装备并采取必要防护措施。单凭保障法第58条不能裁断准入或证明拒绝入场合法。上述配套规则仅供衔接。本专题未主张立法缺陷，条文抽取与模型的独立对照及法学复核待开展。
