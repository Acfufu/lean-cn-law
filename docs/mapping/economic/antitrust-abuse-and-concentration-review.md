## 滥用市场支配地位与经营者集中审查：哪些条件改变结论？

模块 `CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview`，命名空间 `CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview`。

《中华人民共和国反垄断法》（cn_05_041）2007-08-30 通过、2022-06-24 修正、2022-08-01 施行，全法 70 条。
本专题按既有权威目录 CnLaw/Semantics/Economic/MarketRegulation 合批覆盖第三章滥用市场支配地位（第 22—24 条）
与第四章经营者集中（第 25—38 条）。第 26 条申报义务已由同目录 ConcentrationFiling 模块登记，故本专题不重复覆盖；
第 37 条「健全分类分级审查制度」属制度建设宣示性规范，不单立语义模型。
份额门槛用正分母有理数的整数交叉相乘表达（分母为零保持未定）；审查期限按法条原文整数日计数，不硬编码日历月年。
禁止规范以被禁事实成立为触发，不取反倒置；「可以」裁量授权与「应当」羁束义务分列；未核事实保持未定，不编码为禁止。

| 条款 | 前提与边界 | 证明 |
| --- | --- | --- |
| 22 | 具有市场支配地位并实施法定列举滥用行为时，第（一）、（七）项直接触发第22条第1款禁令（不设正当理由抗辩），第（二）至（六）项须同时无正当理由；第2款利用数据、算法、技术或平台规则实施前款行为沿用同一区分；第（七）项属开放列举。 | `art22_abuse_bar_iff`, `art22_abuse_bar_negated_iff`, `art22_algorithm_bar_iff`, `art22_algorithm_bar_negated_iff`, `art22_item1_vs_item2_justification_contrast`, `art22_dominance_or_dominant`, `source_provisions_verified`, `art22_dominance_undetermined` |
| 23 | 第23条要求认定支配地位时逐项依据法定列举因素，五项核心因素均纳入考量方满足完整依据门控。 | `art23_bases_fail_closed` |
| 24 | 第（一）项单个经营者相关市场份额达到二分之一时，推定条件成立；采用整数交叉相乘比较，份额数据未核或分母为零保持未定。 | `art24_single_half_boundary`, `art24_pair_two_thirds_boundary`, `art24_triple_three_quarters_boundary`, `art24_small_share_no_reverse_inference`, `art24_rebuttal_iff`, `art24_small_share_undetermined_when_not_below` |
| 25 | 经营者合并、取得控制权或施加决定性影响三种法定情形择一成立即构成经营者集中。 | `art25_concentration_iff` |
| 27 | 第（一）项路径：参与集中的一个经营者拥有其他每个经营者百分之五十以上有表决权股份或资产时，本项豁免条件成立。 | `art27_half_inclusive_and_exemption`, `art27_undetermined_no_exemption_inference`, `art27_single_controller_unverified_undetermined` |
| 28 | 申报书、竞争影响说明、集中协议与经审计上一会计年度财务会计报告四项共同构成第28条第1款列明材料要求。 | `art28_materials_fail_closed`, `art28_content_fail_closed` |
| 29 | 文件资料不完备且逾期未补交时，第29条「视为未申报」的法律拟制成立。 | `art29_deemed_unfiled_iff` |
| 30 | 自收到符合第28条规定的文件资料之日起三十日内为初步审查法定期限，按整数日精确计数。 | `art30_thirty_day_window`, `art30_pre_decision_bar_iff`, `art30_clearance_iff` |
| 31 | 决定实施进一步审查后，自决定之日起九十日内为基准期限，依法书面通知延长的（最长不超过六十日），合计审查期限上限为九十日加已批准延长期（最长一百五十日）；审查期间不得实施集中，逾期未作决定可实施集中。 | `art31_review_window`, `art31_review_window_iff`, `art31_review_window_negated_iff`, `art31_review_period_bar_iff`, `art31_extension_iff`, `art31_clearance_iff` |
| 32 | 未按规定提交文件致审查无法进行、出现重大影响新情况新事实且不经核实将导致审查无法进行、或限制性条件需进一步评估且经营者提出中止请求，三类事由择一即满足中止计算期限的法定条件；中止情形消除后继续计算。 | `art32_suspension_third_ground_conjunction`, `art32_suspension_second_ground_requires_impossibility`, `art32_clock_resumption_iff` |
| 33 | 审查经营者集中时，市场份额及控制力、市场集中度、对市场进入和技术进步影响、对消费者和其他经营者影响、对国民经济发展影响五项法定核心因素须均纳入考量。 | `art33_factors_fail_closed` |
| 34 | 集中具有或者可能具有排除、限制竞争效果且第34条但书证明未成立时，作出禁止决定的羁束义务成立。 | `art34_duty_iff`, `art34_permission_discretion` |
| 35 | 仅在集中不予禁止且需以限制性条件减少竞争不利影响时，附加限制性条件的裁量授权条件成立。 | `art35_conditions_fail_closed` |
| 36 | 作出禁止集中决定或附加限制性条件决定两类情形择一成立，即触发及时向社会公布的羁束义务。 | `art36_publication_iff` |
| 38 | 外资并购或以其他方式参与经营者集中且涉及国家安全时，国家安全审查的并行义务成立。 | `art38_security_review_parallel` |

### 范围与不推断事项

- 第 22 条第 1 款第（七）项与第 33 条第（六）项均为开放列举，具体认定须由国务院反垄断执法机构作出，本专题不臆断穷尽。
- 第 24 条第 2 款不足十分之一排除规则不反推为「达到十分之一即应推定」；第 3 款反证排除输出的是「不应当认定」状态。
- 第 27 条「可以不申报」是裁量授权，与第 26 条事先申报义务及第 34 条禁止决定不是同一输出分量。
- 第 34 条前段「应当禁止」与但书「可以不予禁止」分列两模型；但书成立仅解除羁束禁止义务，不产生「应当不予禁止」。
- 第 36 条「及时」、第 38 条「国家有关规定」均为外部核定事实，本专题不硬编码天数或臆造审查机关。
