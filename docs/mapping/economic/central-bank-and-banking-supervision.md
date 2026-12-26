## 《中国人民银行法》与《银行业监督管理法》全法规则、边界与跨法对照

本专题补齐两部中国核心金融监管成文法此前尚未覆盖的全部 86 个现行条文（与既有 `CentralBank.PolicyAndInspection`、`BankingSupervision.Intervention`、`MarketDuties.Supervision` 衔接，实现两部法律全部 105 条 100% 形式化覆盖），并对文本中的算术断崖、罚则缺口、对手方口径空隙与多解释分歧给出纯内核机器证明。

- **法源一**：[《中华人民共和国中国人民银行法》](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=18)（`cn_05_023`），2003-12-27 修正，2004-02-01 施行。本专题新增覆盖全部 44 条未覆盖条文（第 1–4、6–17、19、21–25、27、29、31、35–53 条）。
- **法源二**：[《中华人民共和国银行业监督管理法》](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=19)（`cn_05_035`），2006-10-31 修正，2007-01-01 施行。本专题新增覆盖全部 42 条未覆盖条文（第 1–16、19–21、23–33、35–36、43–52 条）。
- **机构改革说明**：2023 年国务院机构改革在原银保监会基础上组建国家金融监督管理总局，模型保留现行有效法律原文中的法定职能称谓，具体案发时点之主管机构与派出层级由外部按案核定。
- **既有模块不重复改写**：《中国人民银行法》第 5、18、20、26、28、30、32–34 条与《银行业监督管理法》第 17–18、22、34、37–42 条沿用既有专题模块。

### 模块索引与条款覆盖

#### 1. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.PBOCGovernance`（`cn_05_023` 第一、二、八章）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 1–3 | 立法目的五要件合取；央行地位与国务院领导下三项使命；货币政策目标以币值稳定为首要前提。 | `art1_purpose_all_elements`, `art2_mandate_requires_state_council_leadership`, `art3_stability_prerequisite_for_goal` |
| 4 | 明列十三项法定职责（第 13 项须国务院明确规定）；第 2 款金融业务活动须同时满足货币政策目的与第四章授权。 | `art4_residual_duty_requires_state_council` |
| 6–9 | 向全国人大常委会报告须兼顾货币政策与金融业运行；四类外部主体禁止干涉；全部资本国家出资且国家所有；国务院设立监管协调机制。 | `art6_report_requires_both_topics`, `art7_any_external_interference_prohibited`, `art8_capital_state_owned_iff`, `art9_coordination_requires_state_council` |
| 10–13 | 行长唯一职数及全国人大与闭会期间常委会决定分工（全国人大开会期间不可由常委会代行）与主席任免、副行长总理任免；行长负责制；货币政策委员会国务院规定并报常委会备案；分支机构受总行授权与辖区约束。 | `art10_single_governor_boundary`, `art10_npcsc_cannot_replace_npc_in_session`, `art10_governor_requires_president_and_premier`, `art11_responsibility_iff`, `art12_committee_requires_sc_rules_and_npcsc_filing`, `art13_branch_cannot_act_without_authorization` |
| 14–15 | 勤勉廉洁及禁止在金融机构、企业、基金会兼职（明列基金会）；国家秘密与金融机构及当事人秘密双轨保密。 | `art14_foundation_moonlighting_prohibited`, `art14_concurrent_breach_iff`, `art15_secrecy_requires_both` |
| 52–53 | 境内银行业金融机构及准用机构外延；第 53 条文本留存原法公布施行日（1995-03-18）与 2003 年修正施行日（2004-02-01）的生效窗口分歧。 | `art52_domestic_required`, `art53_amendment_window_divergence` |

#### 2. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.PBOCCurrencyAndPolicy`（`cn_05_023` 第三至六章）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 16–17, 19, 21–22 | 境内公私债务不得拒收人民币；元角分精确整数分换算；第 19 条五类人民币禁令完整明列；残缺污损人民币央行专责收回销毁；发行库调拨须依上级库命令。 | `art16_refusal_prohibited_for_domestic_debt`, `art17_unit_conversion_exact`, `art19_prohibition_iff`, `art21_damaged_rmb_requires_pboc`, `art22_branch_transfer_requires_superior_order` |
| 23 | 六类货币政策工具与再贴现央行开户前提；证明第 52 条政策性银行/信用社虽属银行业金融机构，但字面落空第 23(1.4)/28 条“商业银行”普通贷款通道。 | `art23_rediscount_requires_pboc_account`, `art23_art52_policy_bank_ordinary_loan_gap` |
| 24–25, 27, 29, 31 | 依法经理国库；代理财政部门组织发行兑付（第 25 条）、二级公开市场买卖（第 23(1.5) 条）与财政透支/直接认购/包销禁令（第 29 条）渠道清晰划分，及发行日过桥购债多解释分歧；支付结算规则须会同银监机构共同制定且不得突破第 26 条透支禁令；金融市场监测调控。 | `art24_treasury_requires_statutory_compliance`, `art25_agency_requires_all_three`, `art25_art23_art29_channel_partition`, `art29_issuance_day_intermediary_divergence`, `art27_payment_rules_require_joint_issuance`, `art31_monitoring_iff` |
| 35–37 | 要求报送必要财务会计统计资料及跨金融监管机构信息共享机制；全国金融统计统一编制公布；内部稽核检查制度。 | `art35_reporting_and_sharing_bounds`, `art36_statistics_iff`, `art37_internal_audit_iff` |
| 38–41 | 独立预算经财政部审核纳入中央预算并受监督；年度盈余按核定有理比例提总准备金后净利润全部上缴、亏损由中央财政拨款弥补的精确整数分守恒；审计与财政双重监督；基于公历日历引擎（`TimePeriod`）证明会计年度结束后三个月恒为次年 3 月 31 日，并证出闰年 90 天近似将误判 3 月 31 日逾期。 | `art38_budget_requires_mof_review_and_supervision`, `art39_surplus_conservation`, `art39_deficit_covered`, `art39_invalid_ratio_fails_closed`, `art40_oversight_requires_both_organs`, `art41_deadline_always_march31`, `art41_leap_year_day_approx_mismatch` |

#### 3. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.PBOCLiability`（`cn_05_023` 第七章）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 42–43 | 假币供给端与需求端 15 日拘留、1 万元上限及刑行分流；不知情运输/持有/使用不触发罚则；第 43 条“明知”是否修饰“购买”的多解释分歧。 | `art42_unwitting_transport_no_liability`, `art43_unwitting_purchase_divergence`, `art43_unwitting_hold_or_use_no_liability` |
| 19, 44–45 | 非法使用人民币图样四项强制并处与 5 万元上限；代币票券替代目的与 20 万元上限；证出第 19 条“故意毁损人民币”在本法第七章缺乏直接罚则（实务援引《人民币管理条例》第 43 条）。 | `art44_fine_ceiling_boundary`, `art19_deliberate_destruction_lacks_direct_ch7_penalty`, `art45_purpose_and_ceiling_boundary` |
| 46–47 | 对应第 32 条九项检查行为的特别法优先与兜底双罚制；除 50 万元分界相邻点外，对任意行为类别、违法所得及犯罪标志全称锁定两档完整输出（单位上下限、责任人员 5 万–50 万区间、没收标记与刑责，显性复验 60 万元得单位 60 万–300 万元并排除高档上限封死于 250 万元的错误变体）；澄清第 32 条检查权与第 30 条贷款禁令无规范冲突；行政诉讼救济权。 | `art46_lex_specialis_preempts_residual`, `art46_upper_bound_500k_cliff`, `art46_sub_500k_fivefold_exceeds_cap`, `art46SupervisoryPenalty_full_tiers`, `art46_600k_and_high_tier_uncapped_check`, `art32_art46_supervision_consistent_with_art30_ban`, `art47_litigation_right_iff` |
| 48–51 | 央行内部违法与外部强令违法追责（致损方触发赔偿）；证出第 29 条财政透支/包销国债禁令未列入第 48–49 条专项追责清单；工作人员泄密与贪污渎职的刑行互斥分流。 | `art48_compensation_requires_loss`, `art49_coercion_requires_art30_breach`, `art50_criminal_and_discipline_split`, `art51_misconduct_split`, `ch4_art29_not_in_art48_or_art49_special_triggers` |

#### 3.1 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.CounterfeitReview`（`cn_05_023` 第 42、43 条）

[《中华人民共和国中国人民银行法》重公布全文与修改决定](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201710/t20171014_780674.html)（2003-12-27 修正，2004-02-01 施行）。每条各一款，沿用 `PBOCLiability` 的刑行分流。每个情形限同一条下共用一项犯罪认定的行为。购买有两种候选读法，一种仅对持有、使用要求明知，另一种对购买也要求明知。两种读法分别计算。

| 条款 | 拟处罚如何筛查 | 定理 |
|---|---|---|
| 42 第 1 款 | 伪造、变造、出售或明知运输均可独立满足行为条件，出售已成立时无需查明运输时的认识。若是否构成犯罪待定，界内方案可能仍待定。 | `art42_proposal_iff`, `art42_criminal_iff`, `art42_sale_crime_open`, `art42_transport_limits` |
| 43 第 1 款 | 分开判断购买、持有和使用时的明知。不知情购买后明知持有，两种购买读法均可由持有触发。仅购买且认识未定时，两读法可分别得出成立与未定。 | `art43_proposal_iff`, `art43_criminal_iff`, `art43_later_knowledge`, `art43_purchase_open` |
| 42–43 | 公安分支须尚不构成犯罪。拘留 15 日、罚款 1,000,000 分均含本数，任一超限即排除。 | `assess_consensus_iff`, `either_excess_excludes`, `penalty_decoding` |

外部须提供非空且穷尽可能的情形。全部通过才记成立，全部不通过才记否定，意见不一保留未定。筛查只判断本条公安分支及两项上限，零值通过数值比较不证明可免处或单处。具体裁量、并罚、罪名及事实认定留待个案审查。

#### 4. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.BankingSupervisionOrg`（`cn_05_035` 第一、二、六章）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 1–7 | 立法目的五要件；四款监管管辖权（涵盖境内银行业、境内准用非银机构、经批准境外机构及境内机构境外业务）；合法稳健与公平竞争目标；依法公开公正效率四原则；监管独立性；与央行及其他金融监管机构信息共享；跨境合作裁量权。 | `art1_purpose_iff`, `art2_overseas_jurisdiction_bounds`, `art3_objectives_iff`, `art4_all_four_principles_required`, `art5_interference_prohibited_iff`, `art6_info_sharing_iff`, `art7_cross_border_requires_national_regulator` |
| 8–14 | 派出机构统一领导与授权边界；人员专业知识与工作经验双要件；廉洁与“金融机构等企业”兼职禁令；双轨保密与跨境信息保密安排；程序公开、责任与内监制度；地方政府与部门配合协助；审计监察监督。 | `art8_dispatched_office_cannot_exceed_authorization`, `art9_qualification_requires_both`, `art10_integrity_and_moonlighting_bounds`, `art11_cross_border_requires_secrecy_arrangement`, `art12_all_three_required`, `art13_cooperation_iff`, `art14_oversight_iff` |
| 50–52 | 政策性银行/金融资产管理公司与三类境内涉外银行业金融机构的特别法优先条款；第 52 条原法施行日（2004-02-01）与 2006 年修正决定施行日（2007-01-01）的生效窗口分歧。 | `art50_lex_specialis_bounds`, `art51_foreign_lex_specialis_bounds`, `art52_2006_amendment_window_divergence` |

#### 5. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.BankingSupervisionDuties`（`cn_05_035` 第三、四章未覆盖条文）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 15–16, 19–21 | 规章规则制定权；设立/变更/终止/业务范围四类许可审查（对第 16 条及本专题全部三态充要定理同步给出肯定与否定双充要式，保留待核态）；无照设立与非法经营绝对禁令；董事高管任职资格管理；第 21 条八大审慎经营规则维度明列及严格遵守义务。 | `art15_rulemaking_requires_national_and_law`, `art16_licensing_requires_all_three`, `art19_unapproved_conduct_prohibited`, `art20_qualification_required_for_directors_and_executives`, `art21_single_pillar_breach_fails_compliance` |
| 23–27 | 非现场监管与信息系统；现场检查职责与程序制定；并表监管；对央行检查建议 30 日内回复精确边界（0–30 日及时，31 日逾期）；监管评级与风险预警驱动检查配置。 | `art23_offsite_requires_all_three`, `art24_framework_exact`, `art25_consolidated_iff`, `art26_reply_exact_boundary`, `art27_rating_system_iff` |
| 28–32 | 突发事件双层级报告与通报链（及“可能引发系统性银行业风险、严重影响社会稳定”顿号并列的累积与择一读法分歧）；多部门处置预案；全国银行业统计；自律组织指导监督及章程备案；国际交流合作。 | `art28_emergency_trigger_dunhao_divergence`, `art28_tier2_requires_head_determination`, `art29_disposal_plan_requires_all_four`, `art30_statistics_iff`, `art31_sro_charter_filing_required`, `art32_international_exchange_iff` |
| 33, 35–36 | 要求报送财务报表、经营管理资料与注册会计师审计报告；董事高管监管谈话权；四类社会公众信息如实披露责令义务。 | `art33_reporting_power_iff`, `art35_interview_requires_director_or_exec`, `art36_disclosure_requires_truthful_and_all_categories` |

#### 6. 模块 `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.BankingSupervisionLiability`（`cn_05_035` 第五章与两法跨法对照）

| 条款 | 建模核心与关键边界 | 公开证明 |
| --- | --- | --- |
| 43 | 监管人员七类失职行为（第 1 款）与贪污泄密含个人隐私（第 2 款）在“构成犯罪”时行政处分适用条件的条内不对称。 | `art43_para1_vs_para2_criminal_gate_asymmetry` |
| 44–45 | 无照设立/非法经营强制取缔与非犯罪 50 万元分界罚款；四类持牌机构重大违法 50 万元分界罚款与停业吊销加重条件；两处 50 万元分界处上限均跃升 +50 万元，且第 44 条与第 45 条在构成犯罪时行政罚款前置条件表述不对称；并补齐两条款低/高两档全分量全称刻画。 | `art44_upper_bound_500k_cliff`, `art44UnauthorizedBankingPenalty_spec`, `art45_cliff_and_escalation`, `art45MajorInstitutionalPenalty_spec`, `art44_vs_art45_criminal_fine_text_asymmetry` |
| 46–49 | 第 46 条六类违法全五分量全称刻画（强制立即责令改正、本条自身明文未单列没收、20 万–50 万立即罚款、情节特别严重或逾期不改时可选停业整顿/吊销许可证、刑责严格绑定构罪要件；复验虚假报表一般情形与特别严重但不构罪情形）与第 47 条未按规定报送报表“先责令改正、逾期才罚 10 万–30 万”对比；第 48 条第 2 项个人 5 万–50 万罚款受“机构行为尚不构成犯罪”阻断而第 1/3 项不受此限（含全分量全称刻画）；第 49 条须以监管人员依法履职为前提。 | `art46_immediate_fine_and_escalation`, `art47_cure_safe_harbor_vs_art46_immediate_fine`, `art48_item2_barred_when_institution_crime`, `art48PersonalMeasureEligibility_spec`, `art49_unlawful_inspection_no_obstruction_liability` |
| 跨法对照 | 证明央行法第 46 条与银监法第 44、45 条 50 万元罚款断崖完全同构；两法信息共享机制对称；境外管辖边界差；兼职禁令中“基金会”列举差异。 | `cross_law_500k_penalty_cliff_uniformity`, `cross_law_info_sharing_symmetry`, `cross_law_overseas_jurisdiction_delta`, `cross_law_moonlighting_foundation_delta` |

### 待法学复核线索说明

本专题所证出的 50 万元罚款上限跃升（央行法第 46 条、银监法第 44 和 45 条）、政策性银行与信用合作社在央行法第 23(1.4)/28/30(1)/52 条之间的对手方口径空隙、第 19 条“故意毁损人民币”在本法第七章缺乏直接罚则（实务援引行政法规《人民币管理条例》第 43 条）、第 29 条发行日过桥购债与第 43 条不知情购买伪币及第 28 条突发事件顿号并列的候选读法分歧，均按实定法原文诚实呈现并严格证成，最终属于立法技术瑕疵、待补解释空白抑或立法有意留白，仍留待法学专家复核定性。
