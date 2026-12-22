# 最高人民法院 12 件里程碑指导性案例逐案回放校准报告

[校准指南（中文）](../docs/guiding-case-calibration.md) · [English Guide](../docs/en/guiding-case-calibration.md) · [机器索引（JSON）](../results/guiding_case_calibration/replays.json)

## 摘要与核心指标

本报告记录 `lean-cn-law` 仓库基于公有领域官方最高人民法院指导性案例开展的实定法语义模型回放校准结果。全部 12 件案例均独立于既有 [`scripts/judgments/guiding_cases_labor_and_time_effect.lean`](../scripts/judgments/guiding_cases_labor_and_time_effect.lean) 中的第 18 号与第 183 号案例，直接导入仓库现有的 **15 个 `CnLaw/Semantics/` 实定法模块**，在纯 Lean 4.36.0 内核中证明 **37 条校准定理**（0 `sorry`、0 `admit`、0 `native_decide`、0 自定义公理、全量公理严格限定于 `{propext, Classical.choice, Quot.sound}`、0 编译警告）。

| 统计维度 | 数值 | 说明 |
| --- | ---: | --- |
| 回放官方指导性案例总数 | **12** | 覆盖 2011 年第 1 批至 2023 年第 39 批（第 1、5、6、15、28、40、54、63、73、179、190、219 号） |
| 新增纯 Lean 4.36.0 校准文件 | **3** | 民商事卷（5 案）、劳动与社会保障卷（3 案）、行政刑事与程序卷（4 案） |
| 实定法语义模块直接对接数 | **15** | 全部导入仓库真实 `CnLaw/Semantics/` 定义，零模拟替身 |
| Lean 4.36.0 内核校准定理总数 | **37** | 民商事 18 条 + 劳动社保 9 条 + 行政刑事程序 10 条 |
| `model_confirmed`（模型吻合） | **5** | 第 5 号、第 15 号、第 40 号、第 54 号、第 219 号 |
| `scope_refined`（边界校准 / 防假阳性） | **3** | 第 6 号、第 28 号、第 179 号 |
| `discretion_boundary_confirmed`（裁量边界确认） | **3** | 第 1 号、第 63 号、第 190 号 |
| `statutory_tension_evidenced`（跨法张力实证） | **1** | 第 73 号 |

---

## 一、民商事卷（5 件案例，18 条定理）

回放脚本：[`scripts/judgments/guiding_cases_civil_commercial_calibration.lean`](../scripts/judgments/guiding_cases_civil_commercial_calibration.lean)

### 指导性案例第 1 号：上海中原物业顾问有限公司诉陶德华居间合同纠纷案

- **官方批次与案号**：2011 年第 1 批（之一） · 上海市第二中级人民法院 `(2009)沪二中民二(民)终字第1508号`（2009-09-04）
- **关联法条**：《合同法》第 424 条 → 《民法典》第 965 条、第 963 条第 1 款（现行成文化）
- **对接模型**：[`CnLaw/Semantics/CivilCommercial/Contracts/BrokerJumpClause.lean`](../CnLaw/Semantics/CivilCommercial/Contracts/BrokerJumpClause.lean)
- **校准结论**：`discretion_boundary_confirmed`（裁量边界确认）
- **核心案情与回放结果**：涉案二手房被原产权人委托多家中介公开挂牌出售；原告中介报价 165 万元，并在看房确认书中约定“跳单”按实际成交价 1% 支付违约金；另一家先期带看的中介报价 145 万元并促成以 138 万元成交（佣金 1.38 万元）。一审曾判赔 1.38 万元，二审改判驳回诉请，认定买方通过其他公众正当途径获知房源，并未利用原告提供的交易机会。
- **校准定理（3 条）**：
  - `gc001_multi_broker_no_jump_clause`：输入 `contributionUsed = .neither` 后，模型精确导出 `jumpClauseTriggered = false`、`payableRemunerationFen = none`、免付基准额 `1_380_000` 分，与终审判决完全一致；
  - `gc001_counterfactual_trading_opportunity_triggers`：其余事实不变、仅将 `contributionUsed` 翻转为 `.tradingOpportunity`，模型即返回 `some 1_380_000`（精确复现被撤销的一审 1.38 万元判赔）；
  - `gc001_causal_pivot_only_contribution`：全称刻画在该案前提下触发义务的充要条件恰为 `c ≠ .neither`，证明模型诚实地将多中介房源的因果利用判断留给司法裁量。

### 指导性案例第 15 号：徐工集团工程机械股份有限公司诉成都川交工贸有限责任公司等买卖合同纠纷案

- **官方批次与案号**：2013 年第 4 批（之三） · 江苏省高级人民法院 `(2011)苏商终字第0107号`（2011-10-19）
- **关联法条**：《公司法》（2005）第 3 条第 1 款、第 20 条第 3 款 → 《公司法》（2023 修订）第 23 条第 2 款（横向人格否认成文化）
- **对接模型**：[`CnLaw/Semantics/CivilCommercial/Company/CompanyVeil.lean`](../CnLaw/Semantics/CivilCommercial/Company/CompanyVeil.lean)
- **校准结论**：`model_confirmed`（模型吻合）
- **核心案情与回放结果**：实际控制人操控三家关联公司（债务人公司欠付货款 10,511,710.71 元），在人员、业务与财务上高度混同并严重损害债权人利益，法院判令两家关联公司承担横向连带清偿责任，同时驳回对自然人的连带诉请。
- **校准定理（4 条）**：
  - `gc015_horizontal_affiliates_jointly_liable`：三家混同关联公司之间 `horizontal` 双向成立；
  - `gc015_uninvolved_controlled_subsidiary_not_liable`：同一实际控制人控制但未参与混同的第四家子公司 `horizontal` 恒为 `false`；
  - `gc015_without_personality_abuse_no_horizontal_liability`：去掉人格滥用要件即不触发横向连带；
  - `gc015_local_harm_does_not_fabricate_vertical_on_other_affiliate`：确认横向连带不会将一公司的债权人损害错误嫁接为另一关联公司的纵向责任。

### 指导性案例第 54 号：中国农业发展银行安徽省分行诉张大标、安徽长江融资担保集团有限公司执行异议之诉纠纷案

- **官方批次与案号**：2015 年第 11 批（之二） · 安徽省高级人民法院 `(2013)皖民二终字第00261号`（2013-11-19）、最高人民法院 `(2014)民申字第1239号`
- **关联法条**：《物权法》第 212 条、《担保法司法解释》第 85 条 → 《担保制度解释》（法释〔2020〕28 号）第 70 条
- **对接模型**：[`CnLaw/Semantics/CivilCommercial/Property/SecurityDeposit.lean`](../CnLaw/Semantics/CivilCommercial/Property/SecurityDeposit.lean)
- **校准结论**：`model_confirmed`（模型吻合）
- **核心案情与回放结果**：担保公司在贷款行开立保证金专户（尾号 9511），未经贷款行同意不得动用；2009–2012 年共发生 107 笔业务，余额由保全时的 14,957,852 元浮动至划扣时的 13,383,132.57 元。生效裁判确认资金浮动不影响保证金特定化与质权设立。
- **校准定理（3 条）**：
  - `gc054_fluctuating_dedicated_account_valid_pledge`：核验 `eligible = true`、`rejectsFluctuationAlone = true`，并在两个真实余额快照（`1_495_785_200` 分与 `1_338_313_257` 分）下精确输出对应优先受偿上限；
  - `gc054_losing_creditor_control_defeats_pledge`：一旦丧失贷款行控制权（`creditorControls = false`），结果即翻转为 `.deniedOtherRightsReserved`；
  - `gc054_any_fluctuating_balance_within_debt_supported`：全称证明在被担保债权额度内，任意浮动余额均受支持。

### 指导性案例第 73 号：通州建总集团有限公司诉安徽天宇化工有限公司别除权纠纷案

- **官方批次与案号**：2017 年第 15 批（之四） · 安徽省高级人民法院 `(2014)皖民一终字第00054号`（2014-07-14）
- **关联法条**：《企业破产法》第 18 条 × 《合同法》第 286 条 → 《民法典》第 807 条、《建设工程施工合同司法解释（一）》第 41 条
- **对接模型**：[`CnLaw/Semantics/CivilCommercial/Bankruptcy/Contracts.lean`](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Contracts.lean) + [`CnLaw/Semantics/CivilCommercial/Contracts/ConstructionPricePriority.lean`](../CnLaw/Semantics/CivilCommercial/Contracts/ConstructionPricePriority.lean)
- **校准结论**：`statutory_tension_evidenced`（跨法张力实证）
- **核心案情与回放结果**：施工合同约定竣工日为 2007-03-01（第 0 日），因发包人欠款停工未能竣工；2011-08-26（第 1639 日）法院裁定受理破产，管理人二个月内（至 2011-10-26，即第 61 日 / 全局第 1700 日）未通知继续履行而依法视为解除；承包人于 2011-10-10（第 45 日 / 全局第 1684 日）向管理人申报债权并主张工程价款优先受偿权。
- **校准定理（4 条）**：
  - `gc073_bankruptcy_art18_deemed_termination_at_two_months`：确认第 45 日处于 `.awaitingNotice`，至第 61 日精确转入 `.deemedBySilence`；
  - `gc073_literal_planned_completion_clock_denies_both_regimes`：按发包人主张的原约定竣工日（第 0 日）起算，无论 6 个月（180 日）还是 18 个月（540 日）口径，第 1684 日主张均落入 `.deniedExpired`；
  - `gc073_termination_clock_supports_both_regimes`：按破产触发解除基准（第 1639 日）起算，第 1684 日主张在两套期限下均严格为 `.supported`；
  - `gc073_pre_lapse_filing_exposes_model_order_guard`：若将第 61 日法定默示解除届满日（第 1700 日）直接传入 `payableDay`，由于承包人在第 1684 日（提前 16 日）即已申报优先权，`evaluateConstructionPriority` 触发 `exDay < payDay` 守卫返回 `.undeterminedMissingDates`，真实记录了破产提前申报场景下的跨模型接口边界。

### 指导性案例第 219 号：广州天某高新材料股份有限公司等诉安徽纽某精细化工有限公司等侵害技术秘密纠纷案

- **官方批次与案号**：2023 年第 39 批（之三） · 最高人民法院 `(2019)最高法知民终562号`（2020-11-24）
- **关联法条**：《反不正当竞争法》（2019 修正）第 17 条第 3 款、《最高人民法院关于审理侵害知识产权民事纠纷案件适用惩罚性赔偿的解释》（法释〔2026〕7 号）第 5、7、8、11、12 条
- **对接模型**：[`CnLaw/Semantics/CivilCommercial/IntellectualProperty/IpPunitiveDamages.lean`](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/IpPunitiveDamages.lean)
- **校准结论**：`model_confirmed`（模型吻合）
- **核心案情与回放结果**：被告以侵害卡波生产工艺技术秘密为主营业务（“以侵害知识产权为业”），前法定代表人获刑后仍持续侵权并拒交账册构成举证妨碍；最高法按 50% 技术贡献率酌定可查实侵权获利 600 万元，顶格适用 5 倍惩罚性赔偿判赔经济损失 3,000 万元，并另行支持合理开支 40 万元，合计 3,040 万元。
- **校准定理（4 条）**：
  - `gc219_substantive_gate_and_base_match`：核验商业秘密适格客体、实质准入门控、“应当认定情节严重”以及 600 万元主基数顺位；
  - `gc219_exact_fivefold_award_and_separate_expenses`：精确算出赔偿额 `3_000_000_000` 分（3,000 万元）、合理开支 `40_000_000` 分（40 万元）及总额 `3_040_000_000` 分（3,040 万元），与最高法终审判决一分不差；
  - `gc219_additive_sixfold_capped_to_fivefold_total`：对照传统“1 倍补偿 + 5 倍惩罚 = 6 倍”口径，证明第 12 条上限将其严格截断至 5 倍总额（`cappedByArt12 = true`）；
  - `gc219_folding_expenses_into_base_inflates_by_1_6m_yuan`：证明若误把 40 万元合理开支混入基数再乘以 5 倍，将虚增判赔 160 万元（`160_000_000` 分）。

---

## 二、劳动与社会保障卷（3 件案例，9 条定理）

回放脚本：[`scripts/judgments/guiding_cases_labor_social_calibration.lean`](../scripts/judgments/guiding_cases_labor_social_calibration.lean)

### 指导性案例第 40 号：孙立兴诉天津新技术产业园区劳动人事局工伤认定案

- **官方批次与案号**：2014 年第 9 批（之三） · 天津市高级人民法院 `(2005)津高行终字第0034号`（2005-07-11）
- **关联法条**：《工伤保险条例》第 14 条第 1 项、第 16 条 → 《审理工伤保险行政案件规定》（法释〔2014〕9 号）第 4 条第 3 项
- **对接模型**：[`CnLaw/Semantics/Social/WorkInjury/WorkActivity.lean`](../CnLaw/Semantics/Social/WorkInjury/WorkActivity.lean)
- **校准结论**：`model_confirmed`（模型吻合）
- **核心案情与回放结果**：员工受单位指派于工作时间驾车赴机场接人，从八楼办公室下楼至一楼院内停车处途中在一楼台阶摔伤；行政机关以本人行走不够谨慎为由不予认定工伤，法院判决撤销该决定。
- **校准定理（3 条）**：
  - `gc040_between_duty_sites_supported`：即便 `atWorkplace = false`，模型通过“来往于多个工作场所之间的合理区域”独立路径精确导出 `.supported`；
  - `gc040_outside_reasonable_area_or_non_work_not_shown`：移除合理区域或因工关联即降为 `.notShown`；
  - `gc040_independent_of_nonwork_evidence_status`：全称证明在独立项成立时不受第 1 项举证状态干扰。

### 指导性案例第 179 号：聂美兰诉北京林氏兄弟文化有限公司确认劳动关系案

- **官方批次与案号**：2022 年第 32 批（之一） · 北京市第一中级人民法院 `(2018)京01民终5911号`（2018-09-26）、北京市高级人民法院 `(2019)京民申986号`
- **关联法条**：《劳动合同法》第 10 条、第 17 条、第 82 条
- **对接模型**：[`CnLaw/Semantics/Social/LaborContract/FirstHireDoubleWage.lean`](../CnLaw/Semantics/Social/LaborContract/FirstHireDoubleWage.lean)
- **校准结论**：`scope_refined`（边界校准 / 防假阳性）
- **协议与履行**：[最高人民法院指导案例 179 号](https://www.court.gov.cn/fabu/xiangqing/364631.html)（2022 年 7 月 4 日发布）“基本案情”第一段列出 2016-04-08 签订的协议，约定项目经理岗位、经营管理职责和基本工资加业绩等取酬方式。第二段记载按每月基本工资 1 万元标准转账发薪，实发随出勤变化，实际工作至 2017-05-08。协议摘录未写明该金额。
- **裁判与回放**：“裁判结果”记载一审判付 2016-05-08 至 2017-04-07 的二倍工资差额 103,144.90 元，二审维持劳动关系认定并撤销该项给付。“裁判理由”说明，结合约定与履行可认定劳动关系，协议虽缺少部分必备条款，仍可视为书面劳动合同。回放标题中的“具必备条款”指本案约定足以固定权利义务，不表示逐项具备全部法定条款。回放固定 `scopeConfirmed = true` 等条件，由调用者给定协议性质。模型只对照期间，不据此还原一审理由、判赔金额或其他裁判事项。
- **校准定理（3 条）**：
  - `gc179_calendar_and_facts_valid`：验证外部给定的日历结构和两组事实满足模型的有效性条件。具体日期须另核案情和日历。
  - `gc179_calibrated_written_agreement_zero_double_wage`：按实质定性将签约日 `some 736062` 填入 `signedOn`，精确输出 `.noPeriod` 与 `.signedBeforeAnniversary`；
  - `gc179_naive_formalist_omission_reproduces_reversed_first_instance`：对照组仅将 `signedOn` 改为 `none`，得到 `.payable ⟨11, []⟩`。11 个月与原判涉及的期间相符。该组额外的无固定期限状态仅是模型输出。

### 指导性案例第 190 号：王山诉万得信息技术股份有限公司竞业限制纠纷案

- **官方批次与案号**：2022 年第 34 批（之二） · 上海市第一中级人民法院 `(2021)沪01民终12282号`（2022-01-26）
- **关联法条**：《劳动合同法》第 23 条、第 24 条、《劳动争议司法解释（一）》第 36 条、《劳动争议司法解释（二）》第 13 条
- **对接模型**：[`CnLaw/Semantics/Social/LaborContract/Noncompete.lean`](../CnLaw/Semantics/Social/LaborContract/Noncompete.lean) + [`CnLaw/Semantics/Social/LaborContract/NoncompeteCompensation.lean`](../CnLaw/Semantics/Social/LaborContract/NoncompeteCompensation.lean)
- **校准结论**：`discretion_boundary_confirmed`（裁量边界确认）
- **核心案情与回放结果**：年薪 24 万元的数据分析员工从金融数据终端企业离职后入职文化社区与视频平台，双方仅营业执照登记经营范围字面重合。仲裁裁赔违约金 200 万元，一审判赔 24 万元；二审实质审查后改判不构成竞争违约、无需返还补偿金及支付违约金，但维持 24 个月竞业协议本身继续履行。
- **校准定理（3 条）**：
  - `gc190_exposed_employee_clause_not_void_in_toto`：全称证明接触保密事项的员工协议不触发整体不生效（`≠ .nonEffect`）；
  - `gc190_overbroad_license_overlap_scope_vs_substantive_scope`：对照仅凭营业执照字面重合扩张范围（`.invalidityOfExcess`）与合理实质范围（`.noConclusion`）；
  - `gc190_compensation_fallback_vs_agreed_rate`：精确核对年薪 24 万元对应的 30% 全国兜底月补 6,000 元与实付约定补偿标准，且与实质竞争认定严格解耦。

---

## 三、行政、刑事与程序卷（4 件案例，10 条定理）

回放脚本：[`scripts/judgments/guiding_cases_admin_criminal_calibration.lean`](../scripts/judgments/guiding_cases_admin_criminal_calibration.lean)

### 指导性案例第 5 号：鲁潍(福建)盐业进出口有限公司苏州分公司诉江苏省苏州市盐务管理局盐业行政处罚案

- **官方批次与案号**：2012 年第 2 批（之一） · 江苏省苏州市金阊区人民法院 `(2009)金行初字第0027号`（2011-04-29）
- **关联法条**：《立法法》第 79 条（现 2023 修正第 98、99 条）与第 93 条第 6 款、《行政许可法》第 15、16 条、《行政处罚法》第 13 条
- **对接模型**：[`CnLaw/Semantics/Constitutional/Legislation/Conflict.lean`](../CnLaw/Semantics/Constitutional/Legislation/Conflict.lean) + [`CnLaw/Semantics/Constitutional/Legislation/Rules.lean`](../CnLaw/Semantics/Constitutional/Legislation/Rules.lean)
- **校准结论**：`model_confirmed`（模型吻合）
- **核心案情与回放结果**：地方盐务局依据省级地方政府规章对跨省购进 360 吨工业盐的企业没收盐品并罚款 122,363 元，但上位法律与国务院行政法规均未设定工业盐准运许可或相应处罚，法院判决不予适用该越权规章并撤销处罚。
- **校准定理（2 条）**：
  - `gc005_upper_law_strictly_outranks_local_government_rule`：全称证明法律与行政法规位阶恒高于地方政府规章且不可逆；
  - `gc005_local_rule_adding_obligations_without_basis_forbidden`：证明无上位法依据减损权利或增设义务的地方政府规章被 `localEffectAllowed` 严格拦截（`false`）。

### 指导性案例第 6 号：黄泽富、何伯琼、何熠诉四川省成都市金堂工商行政管理局行政处罚案

- **官方批次与案号**：2012 年第 2 批（之二） · 四川省成都市中级人民法院 `(2006)成行终字第228号`（2006-09-28）
- **关联法条**：《行政处罚法》（1996）第 42 条 → 《行政处罚法》（2021 修订）第 63 条第 1 款第 2 项、第 64 条
- **对接模型**：[`CnLaw/Semantics/Administrative/AdministrativePenalty/Hearing.lean`](../CnLaw/Semantics/Administrative/AdministrativePenalty/Hearing.lean)
- **校准结论**：`scope_refined`（边界校准 / 司法推动立法成文化）
- **核心案情与回放结果**：工商局作出没收 32 台电脑主机的行政处罚，参照四川省经营活动“较大数额”2 万元标准属没收较大数额财产，但仅告知陈述申辩权未告知听证权。法院将没收较大数额财产纳入 1996 年第 42 条“等”字范围并撤销处罚，该规则随后由 2021 年第 63 条正式成文化。
- **校准定理（3 条）**：
  - `gc006_high_value_confiscation_requires_hearing_notice`：确认没收较大数额财物触发强制告知义务，未告知状态停留在 `.informParty`；
  - `gc006_hearing_request_five_workday_boundary`：核验告知后第 5 个工作日申请听证为 `.mustOrganize`，第 6 个工作日转入 `.beyondFiveDays`；
  - `gc006_non_high_value_confiscation_drops_outside_art63`：非较大数额没收落入 `.outsideArticle63`，保留地方数额标准的外部口径接口。

### 指导性案例第 28 号：胡克金拒不支付劳动报酬案

- **官方批次与案号**：2014 年第 7 批（之二） · 四川省双流县人民法院 `(2011)双流刑初字第544号`（2011-12-29）
- **关联法条**：《刑法》第 276 条之一第 1 款、第 67 条、第 37 条、《拒不支付劳动报酬刑事案件解释》（法释〔2013〕3 号）第 6 条
- **对接模型**：[`CnLaw/Semantics/Criminal/WageOffences/UnpaidWagesSentencing.lean`](../CnLaw/Semantics/Criminal/WageOffences/UnpaidWagesSentencing.lean)
- **校准结论**：`scope_refined`（边界校准 / 关键防假阳性）
- **核心案情与回放结果**：包工头收讫 51 万余元工程款却拖欠 20 余名民工工资 12 万余元，经人社部门责令支付后逃匿；公安机关 2011-07-04 立案前，总承包商于 2011-06-30 代垫全部欠薪；被告人后在异地被抓获。法院以拒不支付劳动报酬罪判处有期徒刑一年并处罚金二万元。
- **校准定理（3 条）**：
  - `gc028_third_party_advance_misclassification_false_positive_exposed`：直接对比将第三方垫付误填为 `.beforeCriminalFiling` 导致的假阳性（`some .mayTreatAsNotCrime`）与依指导性案例第 28 号校准后的准确输出（`some .unavailable`）；
  - `gc028_pre_2013_judgment_date_respects_temporal_gate`：精确检验判决日 `2011-12-29` 及施行前一日 `2013-01-22` 均返回 `none`，自 `2013-01-23` 起激活；
  - `gc028_arrested_no_surrender_bars_art67_and_art37`：核验被抓获无自首且非情节轻微时总则免罚通道恒为 `some false`。

### 指导性案例第 63 号：徐加富强制医疗案

- **官方批次与案号**：2016 年第 13 批（之三） · 四川省成都市武侯区人民法院 `(2013)武侯刑强初字第1号`（2013-01-24）
- **关联法条**：《刑法》第 18 条第 1 款、《刑事诉讼法》（2012）第 284 条 → 2018 修正第 302–305 条、《刑诉法解释》（法释〔2021〕1 号）第 630 条
- **对接模型**：[`CnLaw/Semantics/Procedural/CriminalProcedure/CompulsoryMedical.lean`](../CnLaw/Semantics/Procedural/CriminalProcedure/CompulsoryMedical.lean)
- **校准结论**：`discretion_boundary_confirmed`（裁量边界确认）
- **核心案情与回放结果**：被申请人经法定司法鉴定患幻觉妄想型精神分裂症，实施致命暴力且无刑事责任能力、医院证实仍需继续治疗；辩方主张无医疗机构出具的“继续危害社会可能性”评估报告，法院驳回并综合病情未减轻、外出必携刀具等事实自主认定存在继续危害社会可能，决定强制医疗。
- **校准定理（2 条）**：
  - `gc063_three_valued_future_danger_boundary`：在其余 6 项要件均已查明时，完整刻画法院认定 `.established`（触发 1 个月决定强制医疗义务）、辩方所称待定 `.undetermined`（返回 `none`）与病情好转且监护充足 `.negated`（返回 `none`）三态精准分流；
  - `gc063_court_duty_established_iff_future_danger_established`：全称证明在该案其余事实既定下，强制医疗决定义务成立当且仅当 `futureDanger = .established`。

---

## 四、对后续形式化建模与法学复核的建议

1. **说明输入的认定依据**：指导性案例第 28 号须区分第三方垫付与行为人补发。第 179 号须结合协议内容和履行认定劳动关系，并单独判断该协议能否视为书面劳动合同。即使期间计算正确，输入定性错误仍可能造成误报。
2. **优先扩展跨部门法时间线组合回放**：指导性案例第 73 号证明，单法模块各自通过审计后，将其拼接到同一真实案件时间线上仍能暴露有价值的接口守卫盲区（如破产受理后、二个月届满前提前申报优先权）。
3. **继续严守开放纹理边界与三值逻辑**：指导性案例第 1 号、第 63 号与第 190 号一致验证，将开放性事实判断显式保留为外部输入或 `FactStatus` 三值状态，比用启发式规则强行替法官作决定更忠实于成文法与司法实践。
