## 学位授予资格由谁审批，何时撤销

模块 `CnLaw.Semantics.Administrative.Degree.Authorization`，命名空间 `CnLaw.Semantics.Administrative.Degree.Authorization`。

[《中华人民共和国学位法》](https://qspfw.moe.gov.cn/html/sublaws/20240428/21723.html)（`cn_04_079`）于2024-04-26通过，依第45条自2025-01-01施行。所引第12至16、34、35条文字和标点与固定镜像 `lexifina/china-law@8cfb75cf/法律/学位法` 一致。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)列有本法。检索至2026-12-18，未见2026-08-28之后的修正或废止决定，[2026-11-06修改十五部法律的决定](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F)未涉及本法。

| 条款 | 事实和判断 | 证明 |
| --- | --- | --- |
| 12(1)–(2) | 办学方向与立德树人、国家和地方需求与规划、师资设施等资源与办学水平、其他法定条件须共同满足。按适用的具体规定核定各项。 | `degree_prerequisites_iff` |
| 13 | 高校申请学士须满足共同条件并依法实施本科教育。硕博另须依法实施研究生教育。科研机构的学士路径未定。两种读法均要求科研机构满足共同条件。仅办研究生教育的科研机构满足共同条件时，两种读法对硕博申请给出相反结果。 | `degree_university_routes`、`degree_unclassified_applicant`、`degree_research_routes_exact`、`degree_research_readings` |
| 14(1)–(4) | 学士由省级学位委员会审批后报国务院学位委员会备案。硕士由省级学位委员会、博士由国务院教育行政部门组织审核，均查专家评审及随后报国务院学位委员会审批。仅有省级审核不能补足博士审核。 | `degree_approval_routes`、`degree_review_authorities` |
| 15(2) | 审批单位已作决议并公示。自受理计入89、90日均在限内，91日超限。公示9个工作日不足，10、11个达标。缺数的一项未定，另一项仍按自身期限判断。期内有异议且未组织复核即有遗漏。 | `degree_decision_time_exact`、`degree_notice_time_exact`、`degree_decision_notice_limits`、`degree_notice_endpoints`、`degree_missing_counts`、`degree_objection_omission` |
| 16 | 符合条件的授予单位经国务院学位委员会批准才可自主审核增设硕博点。实际自主增设却未报该委员会审批，许可材料未核也能识别漏报。 | `degree_autonomous_permission`、`degree_new_point_submission` |
| 34(1) | 已批准的单位或点经评估确认不能保证质量，情节严重时由原审批单位撤销相应授予资格。累计读法下，整改依据与评估确认不能保证质量的状态一致。替代读法还要求情节不严重。 | `degree_quality_revocation`、`degree_rectification_exact`、`degree_rectification_readings` |
| 34(1)–(2) | 自主审核单位培养不达标或质量管理存在严重问题，国务院学位委员会应撤销自主审核资格。评估结论未核，不能仅凭培养不达标推出撤销授予资格。分别核对拟决定机关身份。 | `degree_autonomy_loss_iff`、`degree_distinct_qualifications`、`degree_withdrawal_authorities` |
| 35 | 授予单位就本单位相应点因学科或专业需要向原审批单位申请，不能推出已经撤点。第16、34、35条相应主体或对象范围未获确认时，相关判断未定。 | `degree_point_petition_iff`、`degree_scope_unconfirmed` |

限普通制度下的同一资格、单位或授予点。各层次分别试算。报批不证明获批，学士路径仅核审批和备案。事实未核或证据冲突时填未定。必要条件已否定时，另一条件未核也不能补足。第15条的起算、扣除和工作日历由外部核定，不将决议期间直接换成工作日或自然日。

### 待法学复核的两处读法

- 第13条第二句并列本科教育和研究生教育。按并列条件共同适用，科研机构缺本科教育就不满足。按科研机构培养层次分别要求，依法实施研究生教育即可满足教育这一项。[博士硕士学位授予资格审核办法](https://www.moe.gov.cn/srcsite/A22/yjss_xwgl/moe_818/202512/t20251225_1424456.html)第4条提到分类制定基本条件，仅供复核后一假设，不能据此认定免除本科教育要求。
- 第34条第1款可检验一般整改要求在严重时继续适用，或由撤销替代整改。[教育部公布的2019年抽评通知](https://www.moe.gov.cn/srcsite/A22/yjss_xwgl/moe_818/201905/t20190509_381291.html)曾按不同结果区分整改和撤销，仅作历史对照。两种试算均不要求先整改失败。模型不选择有权解释，不认定立法缺陷。

不涉及第17条特别安排、第42条军队制度或个人学位。第23条受理期限、第10、19至21、24至28条授予程序及第37、39至41条个人不利决定和复核沿用已有专题。
