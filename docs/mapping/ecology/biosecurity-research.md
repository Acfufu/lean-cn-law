## 生物技术研发分级、风险应对与事件报告

[《中华人民共和国生物安全法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202612/t20261209_1189054.shtml)（`cn_07_018`）[2024-04-26 修正并施行](https://www.forestry.gov.cn/c/www/szxx/559843.jhtml)。模块 `CnLaw.Semantics.Ecology.Biosecurity.Research`，命名空间 `CnLaw.Semantics.Biosecurity.Research`。

2026-12-18 核对生态环境部文本，所引条款与固定镜像 `lexifina/china-law@8cfb75cf/法律/生物安全法` 一致。[生态环境法典第1242条](https://www.mee.gov.cn/ywgz/fgbz/fl/202603/t20260313_1146496.shtml)自 2026-08-15 施行的废止清单未列本法。[2026-11-06 修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。检索 2026-08-28 以后公布的决定，未发现本法后续修废。

| 条款 | 条件与后果 | 定理 |
| --- | --- | --- |
| 35 | 单位采取风险防控措施，并制定培训、跟踪检查和定期报告制度。只核明列部分，单位身份不符或未明时不判履行。 | `safeguards_iff` |
| 36(1) | 已核定的高、中风险均适用第38条两款。类别未明时，两款适用与履行都未定。 | `scope_iff`、`unclassified` |
| 37(1)–(2) | 遵守规范、判断类别、关注变化与及时应对缺一不可。低风险不触发第38条两款，仍须及时应对。 | `ordinary_iff`、`low_still_requires_response` |
| 38(1) | 境内成立、依法成立、法人资格均须具备。依法批准或备案还须符合本活动适用的程序。中风险已备案也不能补足法人资格。 | `entry_iff`、`filing_cannot_replace_person` |
| 38(2) | 独立核对评估、防控计划和应急预案。手续齐备不能代替这三项。 | `planning_iff` |
| 39(1)–(2) | 清单内重要设备或特殊生物因子，购买或引进触发追溯手续条件。登记、可追溯、向国务院有关部门备案并查。个人购买或持有受禁，单纯持有不满足购买或引进条件。 | `listed_iff`、`personal_purchase`、`trace_iff` |
| 41 | 国务院有关部门在应用跟踪评估中发现风险后，须及时采取有效补救和管控措施。主体适格时，触发结果与发现事实一致，不受履行情况影响。主体不符或未明时两项均待核。 | `application_iff`、`wrong_authority`、`application_trigger_status` |
| 50 | 对实验室设立单位，分别核对依预案及时控制和按国家规定报告。任一风险成立且相应义务未履行，才认定该项欠履行。风险全部排除或该项已履行时，否定该项欠履行。其余待核。非设立单位或身份未明时仍查事件，两项履行均待核。 | `incident_iff`、`other_risk`、`missing_control`、`incident_control_status`、`incident_report_status`、`incident_outside_founder` |

每次核对同一活动或事件。缺证或证据矛盾的单项记未定。分类、适用手续、清单状态、及时性和有效性由外部核实。个人违规购买后是否还须补办手续，模型不作裁断。

第14条提供监测预警制度背景。既有 Regime 模块已核验第15条评估事由和第29条报告规则。仅据第37条不能推出发现风险后一律停研并报告。纳入第41、50条是为区分主管部门和实验室设立单位的责任。本专题不认定立法缺陷。
