## 《注册会计师法》2026 年修正：报告义务、事务所准入与责任衔接

[《中华人民共和国注册会计师法（2026年）》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202609/t20260924_4879693.html)（`cn_05_017`）于 2026-06-26 经第十四届全国人民代表大会常务委员会第二十三次会议第二次修正，[自 2027-01-01 起施行](https://www.gov.cn/yaowen/liebiao/202606/content_7073453.htm)；[修改决定](http://www.npc.gov.cn/npc/c2/c30834/202606/t20260626_455830.html)与本专题逐条核对。2027-01-01 前现行有效的是 [2014 年修正文本](https://www.mof.gov.cn/gp/xxgkml/jdjcj/201509/t20150908_2512816.htm)，旧版既有专题另核；本专题模型不提前适用新法，也不把旧条号与新条号混同。

模块 `CnLaw.Semantics.Economic.CertifiedPublicAccountant.Amendment2026` · 命名空间 `CnLaw.Semantics.Economic.CertifiedPublicAccountant.Amendment2026` · `cn_05_017`（2027-01-01 版）

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 22 | 三类情形任一时，须拒绝出具报告或者出具非无保留意见的报告；未采取任一即违反。与 2014 年第 20 条只列拒绝相比较，新法增加替代路径。 | `art22_breach_iff`, `art22_breach_negated_iff`, `art22_new_non_unqualified_option`, `art22_no_response_breach`, `art22_no_trigger` |
| 23(2)–(3) | “应当知道”规则只链接第（一）项至第（四）项；第（五）项不在其范围，须另具备未保持职业怀疑、未履行必要程序或未获取充分适当证据、发表不恰当意见或出具报告三项。第（五）项中“出具报告”按原文独立分支处理，是否应限缩留待解释。 | `art23_should_know_applies_iff`, `art23_should_know_scope_exact`, `art23_item5_should_know_excluded`, `art23_item1_should_know_included`, `art23_item5_violation_iff`, `art23_item5_violation_negated_iff`, `art23_item5_actual_requirements` |
| 23(3) | “对被审计单位有前款第（一）项至第（四）项所列行为”并列字面读法与体系目的读法：前者要求被审计单位实施前款所列报告行为，后者指向被审计单位基础财务会计处理。同案可得出相反结论，两种读法均未核验；注册会计师是否“应当知道”未定时，两种读法均不进入适用域。 | `art23_should_know_reading_split`, `art23_readings_domain_iff`, `art23_readings_holds_iff`, `art23_should_know_readings_unverified`, `art23_should_know_readings_need_knowledge`, `art23_should_know_readings_apply_when_one_side_known`, `art23_should_know_readings_purposive_requires_treatment` |
| 26 | 第 1 款形式条件与第 2 款业务禁止合并判断：须同时满足注册资本不少于 30 万元、专职从业人员中至少有 5 名注册会计师、国务院财政部门规定的其他条件，且不得从事证券服务业务或者法律、行政法规、国务院财政部门规章规定的其他特定业务。 | `art26_llc_iff`, `art26_llc_negated_iff`, `art26_securities_bar`, `art26_edges` |
| 28 | 审批决定 15 日、备案通知 15 日、批准后登记 60 日；以起算事件为第 0 日、含末日；三个分量仅在各自义务已触发时读取，通知期以发现批准不当并应通知重新审查为前提，不延伸为重新审查完成期。第二句未规定原审批机关完成重新审查的期限，亦未规定逾期后果；无期限候选与类推 15 日候选在第 16 日起分歧，第 15 日仍在类比期限内。 | `art28_timeliness_exact`, `art28_components_exact`, `art28_nonzero_scenarios`, `art28_decision_boundaries`, `art28_notification_boundaries`, `art28_registration_boundaries`, `art28_rereview_deadline_split`, `art28_rereview_deadline_boundary` |
| 34、35 | 第 20 条至第 23 条适用于会计师事务所；事务所禁止实施第 24 条第（一）至（四）项、第（六）项、第（七）项行为，第（五）项不在其对事务所的列举中。 | `art34_applies_iff`, `art35_firm_item5_excluded`, `art35_firm_prohibited_iff` |
| 47、48 | 第 47、48 条对事务所的处罚触发条款分别指向第 22、23 条与第 35 条；对注册会计师分别指向第 22、23 条与第 24 条。第 34 条把第 20、21 条适用于事务所，但本法第七章未对违反第 20、21 条配置直接行政处罚；该缺口由其他法律或行业惩戒兜底与否另核。 | `art47_48_scope_gap`, `art35_penalty_scope_link`, `art47_48_penalty_scope_covered` |
| 43 | 依法监督检查时，事务所、注册会计师应如实提供审计资料和文件；拒绝、阻碍或隐瞒任一成立即违反。 | `art43_breach_iff`, `art43_breach_negated_iff` |
| 45 | 审计工作底稿、审计档案原则上存放境内；除国家另有规定外，未经授权携带、传递出境即违反。存在国家例外或已获授权时不落入“擅自”出境。 | `art45_export_violation_iff`, `art45_export_violation_negated_iff`, `art45_export_exempt` |
| 47、48、50 | 违法所得达到或超过门槛时，罚款为违法所得的一倍至十倍。未达门槛时，罚款适用固定上限。门槛与上限分别为：第 47、50 条 50 万元与 500 万元，第 48 条 10 万元与 100 万元。罚款上限随违法所得单调不降。两档均可不并处罚款。违法所得比门槛少一分时，可并处低于门槛的正数罚款。违法所得恰达门槛时，若并处罚款，最低罚款升至门槛金额。 | `art47_cap_monotone`, `art48_cap_monotone`, `art50_cap_monotone`, `art47_positive_cliff`, `art48_positive_cliff`, `art47_boundary_examples`, `art48_boundary_examples`, `art50_boundary_examples`, `art47_48_50_cap_boundaries` |
| 52 | 违反第 43 条：一般情形可并处 20 万元以下；情节严重处 20 万元以上 100 万元以下。两档在 20 万元处相接，一般档不设最低额，严重档设最低额。 | `art52_serious_iff`, `art52_band_undetermined_iff`, `art52_non_serious_iff`, `art52_bands_meet` |

**核验要点。** 金额统一使用整数分（1 万元 = 1,000,000 分）。第 47、48、50 条的`可以并处`使 0 分罚款在文义上可行，定理不以“必然处罚”为前提；第 52 条严重档的罚款下限为 20 万元。第 28 条的通知期仅在发现批准不当等触发事实成立时读取，审批正常不能仅凭超过十五日认定违反通知义务；重新审查候选读法、第 23 条第 3 款的字面与体系读法均标记为未核验，不写成现行法结论，也不据此认定立法瑕疵。第 47、48 条分档的“起罚点跃升”只是区间结构的算术结果，是否为立法有意的阶梯设计由法学复核判断。

**未纳入本模块。** 第 12、15 条注册与注销期限，第 19 条查阅协助与真实性责任、第 20、21、24 条的单独立法条义务模型（第 20、21、24 条仅在第 34、35、47、48 条的适用范围与处罚触发衔接中核对），第 25、27、29–32 条组织形式、分支机构与准入管理，第 47 条第 2、3 款个人责任、暂停、吊销与终身禁业（本模块仅核第 47 条第 2 款触发条款范围），第 48 条第 2 款的具体后果（本模块仅核其触发条款范围），第 49、50 条第 2 款，第 53 条具体罚款数额，第 54–60 条，以及旧版 2014 年文本的既有专题均不在本模块定理范围内。

**全国法条覆盖登记说明。** 仓库当前的全国 300 法骨架与 `data/semantic_coverage` 以 2014 年修正本（46 条）为基准；2026 年修正本共 60 条，第 47 条以后条号在现行骨架中尚不存在。为避免把新法条号冒充旧版活条号，本专题暂不写入 `data/semantic_coverage`；待全国骨架按 2027-01-01 接续后，再按新版条号登记。本文件与 Lean 模型已可按 `cn_05_017` + `2027-01-01` 版别复核。

### 三种容易把待核当成否定的情形

- 第 23 条第 3 款明确不把第（五）项纳入“应当知道”规则。输入无法识别的项号（如 0）时，模型保留待核。
- 比较第 23 条第 3 款的两种候选读法时，须先认定注册会计师是否应当知道，并对财务会计处理与所列行为中的至少一项作出肯定或否定判断。两种读法各自采用的事实不同。
- 第 52 条两档罚款在 20 万元处相接。即使拟处罚款恰为 20 万元，情节是否严重尚未认定时，模型仍保留待核。

**验证。** `lake build CnLaw.Semantics.Economic.CertifiedPublicAccountant.Amendment2026`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Economic/CertifiedPublicAccountant/Amendment2026.lean --max-mutants-per-module 0 --check-downstream --fail-on-survived`（全量检查模型输出和辅助法源条号）；各公开定理的 `#print axioms` 仅见 `propext`、`Classical.choice`、`Quot.sound`。

[经济法复核队列 #445](https://github.com/lean-cn-law/lean-cn-law/issues/445) · 本专题与既有 2014 年文本专题互补：`CnLaw/Semantics/Economic/MarketDuties/Organizations.lean` 已覆盖旧第 24 条，`CnLaw/Semantics/Economic/CertifiedPublicAccountant/Reporting.lean`（在途）覆盖旧第 21、26 条，`PenaltyTriggers.lean`（在途）覆盖旧第 39–42 条。本模块不修改上述文件。
