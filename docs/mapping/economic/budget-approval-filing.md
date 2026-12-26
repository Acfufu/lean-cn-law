## 县人大审查预算前要听取谁的意见，批准后县政府向谁备案？

模块 `CnLaw.Semantics.Economic.Budget.ApprovalFiling`，命名空间 `CnLaw.Semantics.Budget.ApprovalFiling`。

[《中华人民共和国预算法》](https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html)（`cn_05_019`）于 2018-12-29 [第二次修正并自公布之日起施行](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7106187/index.html)。2026-12-26 核对固定语料 `corpus/national/cn_05_019/articles` 和 `CnLawNational/N/Economic/S019/Part001.lean`。

县人大开会前，即使已用两种不同形式组织本级代表听取选民意见，若明确漏听社会各界意见，第45条要求仍未满足。即使会议后来批准了预算，也要分别检查县政府向上一级政府和本级人大常委会的两次备案。向上报齐了，仍可能漏报常委会。

| 条款及原文记录 | 模型与核验边界 | 定理 |
| --- | --- | --- |
| 43 第1、2款，i_92、i_93 | `centralBudget`、`localBudget` 区分全国人大和地方本级人大。`reviewedAndApproved` 分查审查、批准。仅有常委会材料不能证成大会批准。 | `congress_by_tier`、`review_or_approval_missing`、`approval_alone` |
| 45 单款，i_98 | `consulted` 列县、自治县、不设区的市、市辖区、乡、民族乡、镇。`hearing` 核多种形式、组织本级代表、听取选民和社会各界意见及完成时间。设区的市不在本条列举内。 | `consultation_iff`、`consultation_evidence`、`consultation_failed`、`county_meeting_boundary`、`missing_time`、`hearing_scope`、`separate_stages` |
| 50 第1款两句，i_106[0–1] | `direct` 对应乡、民族乡、镇，`combined` 对应县级以上地方。前者及时向上一级政府报本级人大已批准的本级预算，后者还须与下一级报备预算汇总。`upward` 复用第43条批准机关，不以听取意见结论代替批准事实。 | `upward_iff`、`upward_failed`、`township_vs_county`、`missing_approval` |
| 50 第2款两句，i_107[0–1] | `committee` 依 `localRecord` 查县级以上地方政府汇总下一级来件后报本级人大常委会，依 `stateRecord` 查国务院汇总省、自治区、直辖市来件后报全国人大常委会。来件限依前款报送的预算。本款未另加本级件或“及时”条件。 | `committee_iff`、`committee_evidence`、`committee_failed`、`filing_routes`、`county_independence` |

例如，其他要求均已满足，唯独听取意见的完成时间不明。两类意见都听取了，结论待核。确定只听取选民意见，结论为不满足。向常委会报送时，若报送与汇总完成确为同时，也不满足“汇总后”的先后要求。

每次核对同年同一预算，先核层级及材料归属。层级未明时分别保留可能分支。输入有矛盾须先复核。输出 `none` 表示该条款未列这条路径，`some .undetermined` 表示适用但证据未足。必要条件有明确否定即不满足，其余条件全成立才满足。形式按外部认定的不同种类计数，多种按至少两种解释。仅核一组可独立满足要求的活动。事件序号相同表示同时，同日先后不明留缺。“及时”另核，不设天数。无下级来件时是否已满足汇总要求留待核实。模型不判断批准效力、第51条提请撤销或第69条预算调整。

在仓库根目录运行 `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_019 --articles 43 45 50 --file CnLaw/Semantics/Economic/Budget/ApprovalFiling.lean` 复查原文映射，运行 `lake env lean CnLaw/Semantics/Economic/Budget/ApprovalFiling.lean` 复核证明。词法预检不能替代生成后的整条核验。
