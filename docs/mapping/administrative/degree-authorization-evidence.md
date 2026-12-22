## 学位授予资格申请、复核与撤销中的证据缺口

[《中华人民共和国学位法》](https://jyt.fujian.gov.cn/jyyw/jyt/202404/t20240427_6440527.htm)（2025-01-01 起施行的版本，`cn_04_079`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence`。

申请单位少一项必备条件与该项材料尚待查证，会得到同一个判断吗？公示期收到异议但复核记录未调到，又能否直接认定漏办复核？

从九项共同条件追到学士、硕士和博士的不同审批环节。分查公示异议、自主增设点报批和两种资格的撤销事由，明确哪些否定事实足以排除所问条件，哪些缺证仍须保留。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第12条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L15) | 共同资格 | 办学方向、育人任务、需求、规划、师资、设施、其余资源、办学水平及其他法定条件中任一明确不符，才否定合并条件。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.prerequisites_excluded_iff` |
| [第13条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L23) | 高校两条申请路径 | 共同条件或本科教育不符均排除高校学士与硕博申请依据，研究生教育不符仅额外排除后者。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.university_routes_excluded` |
| [第13条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L30) | 科研机构读法分歧 | 本科教育被否定只在并查两层教育时独立排除申请，共同条件或研究生教育不符对两种读法都有效。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.research_route_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L35) | 学士审批和备案 | 省级审批或其后报国务院学位委员会备案缺一，即可否定这条完整程序。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.bachelor_procedure_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L40) | 硕博审核主体分开 | 硕士查省级审核，博士查国务院教育行政部门审核，两者另查专家评审与审核后报批。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.postgraduate_failures` |
| [第15条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L47) | 排除复核遗漏 | 没有公示期内异议或已经组织复核都排除遗漏，决议或公示计数未核也可判断。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.omission_excluded_iff` |
| [第15条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L53) | 异议已证实 | 在公示期内有异议时，是否遗漏复核待核当且仅当是否组织复核还未查明。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.contested_review_pending_iff` |
| [第15条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L58) | 两个期间同时不合要求 | 决议超九十日且公示不足十个工作日时，两个期间均不合要求，任一缺数都不能作双否定。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.both_periods_failed_iff` |
| [第16条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L65) | 自主审核许可与实际报批 | 单位身份成立后，条件或批准不符排除许可依据。未实际增设或已报批才排除应报未报。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.autonomous_failures` |
| [第34条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L72) | 撤销授予资格 | 原审批机关、已批准对象均确认后，质量问题或严重程度任一明确否定即可排除本款撤销依据。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.awarding_withdrawal_excluded_iff` |
| [第34条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L80) | 撤销自主审核资格 | 国务院学位委员会与自主审核主体身份已核实，培养不达标和严重管理问题必须同时排除才否定该依据。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.autonomy_withdrawal_excluded_iff` |
| [第35条](../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L88) | 授予点撤销申请 | 归属确定后，学科和专业需要均被排除，或接收方并非原审批单位，才否定此申请路径。 | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.point_petition_excluded_iff` |

只核单位和学位授予点的程序或处理依据。第13条保留科研机构是否同时需要本科教育的两种试算，第34条保留严重时是否并行整改的两种读法。期限使用原模型已核定的计入日数和公示工作日数，不计算日期或个人学位效力。
