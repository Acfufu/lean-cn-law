# 法条与 Lean 4 形式化声明映射表（Legal Mapping）

本索引提供中国现行法律条文（`corpus/*.md`）与仓库内 Lean 4 模块、结构化数据、可执行函数及证明定理的双向检索，方便法学审阅者核对“哪一条法条对应哪一段代码与定理”。

---

## 一、全量骨架层（自动抽取与内核校验）

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/labor_contract_law.md`](../corpus/labor_contract_law.md) | `法律/劳动合同法` | `CnLaw.Generated.LaborContractLaw` | 98 | 152 | `labor_contract_law_numbering_ok` |
| [`corpus/labor_contract_law_impl.md`](../corpus/labor_contract_law_impl.md) | `行政法规/中华人民共和国劳动合同法实施条例` | `CnLaw.Generated.LaborContractLawImpl` | 38 | 40 | `labor_contract_law_impl_numbering_ok` |
| [`corpus/income_tax_law.md`](../corpus/income_tax_law.md) | `法律/个人所得税法` | `CnLaw.Generated.IncomeTaxLaw` | 22 | 43 | `income_tax_law_numbering_ok` |
| [`corpus/income_tax_impl.md`](../corpus/income_tax_impl.md) | `行政法规/中华人民共和国个人所得税法实施条例` | `CnLaw.Generated.IncomeTaxImpl` | 36 | 52 | `income_tax_impl_numbering_ok` |
| [`corpus/civil_code_succession.md`](../corpus/civil_code_succession.md) | `法律/民法典`（第1119–1163条） | `CnLaw.Generated.CivilCodeSuccession` | 45 | 71 | `civil_code_succession_numbering_ok` |
| [`corpus/civil_code_succession_interp1.md`](../corpus/civil_code_succession_interp1.md) | `司法解释/最高人民法院关于适用《中华人民共和国民法典》继承编的解释（一）` | `CnLaw.Generated.CivilCodeSuccessionInterp1` | 45 | 52 | `civil_code_succession_interp1_numbering_ok` |

跨文本结构证明位于 [`CnLaw/Generated/SkeletonProofs.lean`](../CnLaw/Generated/SkeletonProofs.lean)：
- `all_resolved_refs_sound`（证明全部 90 处体内唯一去重交叉引用目标真实存在且现行有效）
- `labor_hierarchy_ok`、`tax_hierarchy_ok`、`succession_hierarchy_ok`（证明上下位法效力位阶一致）

---

## 二、《劳动合同法》及《实施条例》语义映射（`CnLaw/Semantics/Social/LaborContract/Basic.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《劳动合同法》第12条、第19条第1/3款、第70条 | 合同类型与最长试用期上限（1/2/6个月、非全日制与任务型0个月） | `ContractKind`, `maxProbationMonths` | `probation_cliff_at_36_months` |
| 《劳动合同法》第20条 + 《实施条例》第15条 | 试用期工资底线（80%与当地最低工资） | `minProbationWageFen` | — |
| 《劳动合同法》第14条第2款第(三)项 + 第44条第(一)项 | 连续两次固定期限合同续订无固定期限的北京/上海口径分歧 | `Art14SecondTermInterpretation`, `mustSignOpenEnded` | `art14_interpretation_divergence` |
| 《劳动合同法》第47条第1款、第2款 | 经济补偿计算（半月折算、3倍社平与12年双封顶） | `Tenure`, `countedHalfMonths`, `severanceFen` | `severance_monotone_when_tenure_le_12y`, `severance_non_monotone_cliff`, `severance_cliff_concrete_20y` |
| 《劳动合同法》第47条第2款（修法草案补丁） | 方案 A（解除12年耦合）与方案 B（统一36倍社平总额上限） | `severancePatchedFen`, `severancePatchedTotalCapFen` | `severance_patched_monotone_wage`, `severance_patched_monotone_tenure`, `severance_total_cap_monotone_wage`, `severance_total_cap_monotone_tenure` |
| 《劳动合同法》第87条 + 《实施条例》第25条 | 违法解除/终止赔偿金（2N） | `unlawfulTerminationDamagesFen` | `unlawful_damages_eq_two_times_severance` |
| 《劳动合同法》第40条、第47条第3款 + 《实施条例》第20条 | 代通知金（上月工资）vs 经济补偿（12个月均薪）口径对比及统一补丁 | `noticePayFen`, `avg12MonthWageFen`, `noticePayPatchedFen` | `notice_pay_base_divergence`, `notice_pay_patched_eq_severance_base` |
| 《劳动合同法》第82条第1款 + 《实施条例》第6条、第7条 | 未签书面合同双倍工资差额月数上限（11个月） | `doubleWagePenaltyMonths` | `double_wage_max_11_months` |

---

## 三、《个人所得税法》及年终奖政策映射（`CnLaw/Semantics/Economic/Taxation/IncomeTax.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《个人所得税法》第2条第1款第1–4项、第6条第2款 | 综合所得（工资100%、劳务80%、特许权80%、稿酬56%） | `ComprehensiveGross`, `comprehensiveIncomeAmountFen` | — |
| 《暂行办法》（国发〔2023〕13号提高标准后）第20条 | 七项专项附加扣除与房贷/房租互斥 | `SpecialAdditionalDeductions`, `specialAdditionalTotalFen` | — |
| 《个人所得税法》第3条第(一)项、第6条第1款第(一)项及税率表一 | 7级超额累进速算扣除法 vs 逐级分段累加法 | `comprehensiveTaxQuickFen`, `comprehensiveTaxBracketSumFen`, `comprehensiveNetFen` | `comprehensive_quick_eq_bracket_sum`, `comprehensive_net_monotone`, `comprehensive_net_strictly_monotone_yuan` |
| 财税〔2018〕164号 & 财政部 税务总局公告2023年第30号 | 年终奖单独计税公式与6大跳档悬崖 | `bonusSeparateTaxFen`, `bonusSeparateNetFen` | `bonus_cliff_36k` .. `bonus_cliff_960k`, `bonus_all_six_cliffs` |
| 年终奖政策衔接修法草案 | 将月速算扣除数修正为 `12 × 月速算扣除数` | `bonusPatchedTaxFen`, `bonusPatchedNetFen` | `bonus_patched_monotone`, `bonus_patched_strictly_monotone_yuan` |
| 《个人所得税法》第6条第1款第(一)项 vs 2023年第30号公告第2条 | 低薪“负税基陷阱”与自动择优 | `totalTaxSeparateFen`, `totalTaxCombinedFen`, `optimalBonusChoice` | `optimalBonusChoice_spec`, `combined_zero_when_total_le_deduction`, `separate_tax_negative_base_trap` |

---

## 四、《民法典》第六编（继承）及司法解释（一）映射（`CnLaw/Semantics/CivilCommercial/Succession/Basic.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第1123条 | 遗赠扶养协议 > 遗嘱/遗赠 > 法定继承 | `SuccessionMode`, `resolveSuccessionMode` | `mode_priority_agreement` |
| 《民法典》第1125条第1–2款 | 继承权绝对丧失（1-2项）与宽恕恢复（3-5项） | `DisqualifyReason`, `retainsRight` | `absolute_cannot_be_forgiven`, `relative_forgiven_restores` |
| 《民法典》第1127、1128、1129、1130(1)、1155、1160条 | 法定继承均等基准全量分配（直系无限代位、旁系1代代位、丧偶儿媳/女婿、胎儿保留份、收归国有/集体；不含酌情增减分产） | `LinealDescendant`, `SiblingBranch`, `FamilyCase`, `statutoryDistribute` | `statutory_shares_conserved`, `second_order_zero_when_first_order_present`, `subrogation_branch_sum_eq_share`, `subrogation_per_stirpes_conserved` |
| 《民法典》第1121条第2款（及补丁草案） | 同一事件死亡先后推定漏洞（均无其他继承人死锁 + 非传递性） | `diesBeforeLiteral`, `mutuallyEligible`, `resolveDeathOrderPatched` | `art1121_both_no_other_heirs_contradiction`, `art1121_kinship_not_transitive`, `art1121_patched_asymmetric` |
| 《民法典》第1134–1137条、第1142条第3款（及补丁） | 遗嘱日期仅到“年、月、日”导致同日多份抵触遗嘱无唯一最大值 | `FormalWill`, `dateLater`, `resolveConflictingWillsPatched` | `art1142_same_day_wills_no_unique_latest`, `art1142_patched_strict_later_wins`, `art1142_patched_same_day_conflict_symmetric` |
| 《民法典》第1124条第1款 vs 第2款 | 沉默期限与推定相反：遗产处理前未书面放弃视为接受 vs 知悉后60日未表示视为放弃 | `silenceOutcomeAfterDeadline` | `art1124_silence_asymmetry` |
| 《民法典》第1128条第1款 vs 第2款 | 直系代位无限深度 vs 旁系代位截断于第1代 | `canSubrogateAtDepth` | `art1128_subrogation_depth_asymmetry` |

---

<!-- phase:v0.2 -->

## 五、《企业破产法》骨架与语义映射（`CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean`，第二阶段 v0.2 增量）

[公司资本、股份回购和破产重整六项条件](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/commercial-rules.md)

### 1. 语料骨架与交叉引用验证

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/enterprise_bankruptcy_law.md`](../corpus/enterprise_bankruptcy_law.md) | `法律/企业破产法` | `CnLaw.Generated.EnterpriseBankruptcyLaw` | 136 | 231 | `enterprise_bankruptcy_law_numbering_ok` |

- `all_resolved_refs_sound`（在第一期 90 处基础上新增《企业破产法》49 处体内交叉引用，全库累计 139 处唯一去重目标经证明全部真实存在且现行有效）。

### 2. 语义建模与证明映射

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《企业破产法》第109条、第110条 | 别除权优先受偿与不足额转普通债权 | `securedRecoveryFen`, `securedDeficiencyFen`, `collateralSurplusFen` | `secured_claim_split_conserved`, `collateral_value_split_conserved` |
| 《企业破产法》第43条第1–2款、第113条第1款 | 破产费用 → 共益债务 → 职工债权 → 社保与税款 → 普通破产债权的清偿顺位 | `waterfall`, `ClaimClasses`, `Distribution`, `liquidate` | `waterfall_conserved`, `waterfall_strict_priority`, `liquidate_conserved`, `liquidate_no_overpayment`, `liquidate_ordinary_paid_implies_senior_full`, `liquidate_tax_paid_implies_employee_full`, `liquidate_monotone_assets` |
| 《企业破产法》第43条第3款、第113条第2款 | 同一顺序按比例分配（向下取整到分） | `proRataFen`, `proRataAll` | `proRata_le_claim`, `proRata_monotone_claim`, `proRata_sum_le_div`, `proRata_total_le_pool`, `div_add_div_le_add_div` |
| 《企业破产法》第41条、第42条、第43条第1款 vs 第2款（及补丁） | “随时清偿”与“先行清偿破产费用”的到期先后依赖 | `ExpenseEvent`, `payAsYouGo`, `expensesByPriority` | `art43_pay_as_you_go_path_dependence`, `art43_patched_order_independent`, `art43_patched_fees_first` |
| 《企业破产法》第59条第3款、第61条第1款、第64条第1款（及补丁） | 一般决议双重门槛与债权额分子口径分裂 | `Voter`, `Art64AmountReading`, `art64Passes`, `art64PatchedPasses` | `art64_secured_voter_amount_divergence`, `art64_unsecured_only_ratio_le_one`, `art64_patched_ratio_le_one`, `art64_patched_agrees_when_no_secured`, `amountWhere_mono`, `amountWhere_congr` |
| 《企业破产法》第84条第2款 | 重整计划草案分组表决（出席人数过半 + 该组债权总额三分之二）与隐含出席门槛 | `art84GroupPasses` | `art84_fails_when_attendance_below_two_thirds`, `art84_unanimous_attendees_still_fail` |
| 《企业破产法》第82条第1款第2、3项、第84条第2款、第87条第2款第2项 | 职工债权与税款分别表决。未通过的组逐笔核验足额现金给付 | `PlanClaimClass`、`PlanClaim`、`PlanCreditor.toVoter`、`art87EmployeeTaxCondition` | `art87_employee_tax_none_iff`、`art87_employee_tax_pass_iff`、`art87_employee_tax_fail_iff`、`art87_employee_tax_no_claims`、`art87_employee_tax_one_fen`、`art87_employee_tax_no_offset`、`art87_employee_tax_one_vote_per_creditor` |
| 《企业破产法》第87条第2款第3项 | 普通债权清偿比例的清算底线，或普通债权组已通过 | `art84GroupPasses`, `liquidate`, `art87OrdinaryCondition` | `art87_none_iff`, `art87_dissenting_group_iff`, `art87_one_fen_boundary`, `art87_zero_liquidation_floor`, `art87_assenting_group` |
| 《企业破产法》第87条第2款第（一）（五）项 | 担保组表决或就特定财产逐笔足额并符合延期与担保权条件；跨顺位清偿 | `SecuredPlanRow`, `art87SecuredCondition`, `planPriorityOk`, `art87PriorityCondition` | `art87_secured_none_iff`, `art87_secured_dissent_value`, `art87_secured_assenting_group`, `art87_secured_one_fen_boundary`, `art87_priority_rejects_unfair`, `liquidate_respects_113_priority`, `art87_priority_accepts_liquidation`, `art87_priority_one_fen_boundary` |
| 《企业破产法》第113条第3款（及补丁） | 董事、监事和高级管理人员工资“按照平均工资计算”的字面替换与封顶补丁 | `execWageLiteralFen`, `execWagePriorityFen`, `execWageOrdinaryFen` | `art113_exec_wage_literal_exceeds_actual_debt`, `art113_exec_wage_concrete_supervisor`, `exec_wage_patched_le_actual`, `exec_wage_patched_split_conserved`, `exec_wage_patched_eq_literal_when_high`, `exec_wage_patched_monotone` |
| 《企业破产法》第31条、第32条（及政策备选） | 撤销权临界期以受理日为锚 | `withinAvoidanceWindow`, `withinAvoidanceWindowPatched` | `avoidance_window_antitone_in_acceptance`, `avoidance_lost_by_acceptance_delay`, `art31_window_concrete_acceptance_delay`, `avoidance_patched_independent_of_acceptance`, `avoidance_patched_covers_review_period` |

第87条第2款第2项的输入是两组完整名册及逐笔核定的债权类别、债权额和草案现金给付额（分）。同组同一债权人只占一个人数席位，各笔债权额合并计入该人的表决权重。空名册表示已核实该类无债权。重复的组内债权人编号、无债权记录的成员、错组或零额债权返回 `none`。第83条规定的其他社会保险费用不参与表决，模型拒绝将它们计入这两组。

未建模事项：第132条历史过渡规则、第82条第2款小额债权组与阶梯/延期/非现金清偿估值、第87条第2款第4项与第6项（出资人权益调整公平性、经营方案可行性）、各项中“公平补偿”“实质性损害”“公平对待”等需个案裁量的表述、第18条待履行合同的解除期限，以及一切需要人民法院个案裁量的事项。

---

## 六、劳动与人事争议司法解释增补（`CnLaw/Semantics/Social/LaborDisputes/Basic.lean`，第二阶段 v0.2 增量）

第一期试点之后新增 6 份劳动与人事争议司法解释及批复（共 96 条编号条文 + 1 份保留原分段的无条号批复），涵盖《劳动争议司法解释（一）》第 32 条第 1 款自 2025-09-01 废止的局部时效追溯与历史引用定位，以及《劳动争议司法解释（二）》第 18–20 条、事业单位全日制学历教育服务期批复（法释〔2026〕14 号）、《工伤保险行政案件规定》第 3 条的小范围规则模型（18 条公开定理）。完整语料来源、版本边界与核心规则说明见 [劳动与人事争议：司法解释增补](labor-judicial-interpretations.md)。

---

### 解释（二）第10条与《劳动合同法》第14条第2款第（三）项

解释（二）（法释〔2025〕12号，2025年9月1日起施行）已回应“哪些情形可以认定为连续订立二次”的问题。以下四项任一项须在同一劳动关系历史中具备全部事实条件。个案时际适用、期间计算、用工管理和诚信事实均须先核实。[最高法解释第10、21条](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [仓内《劳动合同法》第14、97条](../corpus/labor_contract_law.md)

| 第10条 | 次数认定所需事实 | Lean 证明 |
|---|---|---|
| 第（一）项 | 双方协商延长，全部延长期间累计已满一年，延长期届满。模型接收累计时长核定后的整月数，恰满12个月即达标，不逐段舍去零月。 | `art10_negotiated_extension_iff` |
| 第（二）项 | 双方约定合同期满后自动续延，该续延期届满。此项没有一年门槛。 | `art10_automatic_extension` |
| 第（三）项 | 单位变换订约主体，劳动者非因本人原因仍在原工作场所、原工作岗位工作，原单位继续对其劳动管理，合同期限届满。 | `art10_changed_signatory_iff` |
| 第（四）项 | 已以其他违反诚信原则的规避行为再次订立劳动合同，该合同期限届满。规避行为由裁判者认定。 | `art10_other_recontracting_iff` |

`twoFixedTermsEstablished` 接收普通路径已证成的连续订立次数，以及本案可适用第10条时的事实记录。两类输入均限于本次续订所涉的连续用工链。对本法施行前已依法订立、2008年1月1日仍存续的合同，第97条第1款规定从施行后续订固定期限合同时开始计次。每份记录的届满状态只对该记录生效。普通次数达到二次，或至少一份记录独立满足整项条件，即满足次数门槛；多条不完整记录不能拼接或累加。`art10_two_terms_iff`、`art10_two_terms_false_iff` 覆盖成立及未证成两种结果，`art10_extension_boundary_examples` 核对11个月届满与12个月未届满并存的情形。

`mustSignOpenEndedWithArt10` 将次数接入第14条，区分劳动者提出续订、同意续订、提出固定期限与未提出亦未同意四种选择，并核验第39条及第40条第一、二项排除情形。`art10_joint_renewal_iff`、`art10_fixed_term_request_excluded`、`art10_consent_readings` 和 `art10_renewal_example` 对应款首例外及句末两种历史解读。`art10_ordinary_count_compatible` 证明在原入口可表达的事实范围内结果一致。输出仅针对本项，其他订立依据须分别审查。[劳动合同模型](../CnLaw/Semantics/Social/LaborContract/Basic.lean) · [公理审计](../CnLaw/AxiomAudit.lean)

---

## 七、民法典配套及相关司法解释增补（`CnLaw/Semantics/CivilCommercial/JudicialInterpretations/CivilProcedureAndCompensation.lean`，第二阶段 v0.2 增量）

在继承编既有基础上新增 26 件民法典配套及相关民事司法解释与规定（以官方正式版本及修正重刊文本固定 SHA-256，纳入 `all_resolved_refs_sound` 全库跨条文引用验证与 `CnLaw/Semantics/CivilCommercial/JudicialInterpretations/CivilProcedureAndCompensation.lean` 边界核验模块，含 31 条公开定理），覆盖民法典时间效力与建工/道交/人身损害过渡边界、建工价款与动产价款超级优先权登记顺位、交通事故实际受偿上限与追偿及人身损害赔偿年限边界。完整 26 件语料清单、版本边界与规则说明见 [民法典配套及相关司法解释](civil-judicial-interpretations.md)。

《担保制度解释》（法释〔2020〕28号，2021-01-01 施行）第 57 条第 1、3 款在同一动产和同一在先浮动抵押权的限定场景下有如下映射。

| 条款 | 可执行规则 | 全称证明 |
|---|---|---|
| 第 1 款第 1–3 项 | `listedPriceClaimant` 区分出卖人抵押或保留所有权、价款融资抵押和融资租赁出租人。`art57FloatingPriority` 核对交易类型、担保合同目的、动产身份、在先浮动抵押及登记期限。 | `art57_listed_forms`、`art57_floating_priority_iff`、`art57_registration_boundary` |
| 第 3 款 | `art57ClaimOrder` 对两项在上述场景中均具备优先资格的请求比较登记顺序。任一缺少资格、登记先后不明或时间相同，模型均不给出严格先后。 | `art57_qualified_key_iff`、`art57_claim_order_iff`、`art57_no_strict_order_iff` |

调用方须核实交易事实与登记记录，按适用的期间规则认定交付后登记所处的期限日及截止时点。期限日与登记先后分别输入，同一日可以分出先后。本次核验限于第 1 款主张及其与第 3 款的衔接。

---

## 八、《劳动合同法》试用期工资底线增补（`CnLaw/Semantics/Social/LaborContract/Basic.lean`，第二阶段 v0.2 增量）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《劳动合同法》第20条 + 《实施条例》第15条 | 试用期工资底线（第20条窄域/宽域解读与《实施条例》第15条对比、“或者”就低/就高分裂、无相同岗位 `Option Nat` 退化及精确向上取整到分补丁） | `ceilEightyPercentFen`, `ProbationWageRegime`, `probationWageFloorFen`, `probationWagePatchedFen` | `probation_wage_no_same_post`, `probation_wage_legacy_agrees_when_div5`, `probation_wage_impl_le_statute`, `probation_wage_hierarchy_downgrade`, `probation_wage_hierarchy_downgrade_max`, `probation_wage_min_le_max`, `probation_wage_or_ambiguity_impl`, `probation_wage_or_ambiguity_statute`, `probation_wage_or_ambiguity_concrete`, `probation_wage_patched_exact_bounds_and_minimal`, `probation_wage_patched_monotone` |

未建模事项：集体合同工资标准、本单位岗位可比性事实认定、用人单位注册地与合同履行地最低工资选择规则（《实施条例》第14条），以及方案 A 下同岗最低档 80% 高于转正约定工资时的后续薪资协商调整。

---

## 九、《中华人民共和国公司法》（2023 修订）骨架与语义映射（`CnLaw/Semantics/CivilCommercial/Company/Basic.lean`，第二阶段 v0.2 增量）

[公司资本、股份回购和破产重整六项条件](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/commercial-rules.md)

### 1. 语料骨架与交叉引用验证

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/company_law.md`](../corpus/company_law.md) | `法律/公司法` | `CnLaw.Generated.CompanyLaw` | 266 | 490 | `company_law_numbering_ok` |

- `all_resolved_refs_sound`（在既有 274 处基础上新增《公司法》84 处法内交叉引用及《生态环境侵权司法解释》第 14 条指向《公司法》第 21 条的 1 处跨法引用，全库累计 **359 处**唯一去重目标经证明全部真实存在且现行有效，另有 1 处已废止历史引用及 329 处《民法典》跨编外部引用）。

### 2. 语义建模与证明映射（共 68 条公司法语义定理 + 12 条多解释内核定理 + 2 条骨架定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第214条第3款 | 法定公积金转增注册资本 25% 留存底线与任意有限轮次抗分拆 | `reserveConversionValid`, `reserveConversionRoundsValid` | `art214_conversion_equity_conserved`, `art214_max_conversion_bound`, `art214_splitting_cannot_exceed_single_round`, `art214_arbitrary_rounds_cannot_exceed_single_round`, `art214_arbitrary_rounds_equity_conserved` |
| 《公司法》第142条第3款、第213条 | 无面额股计入注册资本二分之一底线与资本公积金守恒 | `noParSplitValid`, `noParCapitalReserve` | `art142_no_par_conserved` |
| 《公司法》第236条第2款、第237条 | 非破产清算分配顺位守恒、全额先偿与资不抵债转破产分流 | `LiquidationClaims`, `LiquidationDist`, `art237MustApplyBankruptcy`, `liquidateCompany` | `art236_liquidation_conserved`, `art236_shareholders_paid_implies_all_creditors_full`, `art236_solvent_liquidation_full_payment`, `art237_insolvent_leaves_zero_for_shareholders` |
| 《公司法》第265条第（二）项（对照 2018 年第216条及补丁） | “控股股东”严格字面模型在 50% 处的漏空与单调补丁 | `isControllingLiteral`, `isControlling2018`, `isControllingPatched` | `art265_exact_half_excluded`, `art265_non_monotone_at_half`, `art265_2018_had_no_half_gap`, `art265_patched_monotone`, `art265_patched_exact_half_semantics`, `art265_patched_agrees_away_from_half` |
| 《公司法》第252条（及政策备选补丁） | 虚假出资/未按期出资法定罚款区间潜在倒挂（精确交叉相乘与按分上下取整） | `art252OrdinaryFineValid`, `art252SeriousFineValid`, `art252SeriousMinCeilFen`, `art252SeriousMaxFloorFen`, `art252SeriousFinePatchedValid` | `art252_discrete_bounds_iff`, `art252_disjoint_penalty_inversion`, `art252_ceiling_inversion`, `art252_concrete_inversion`, `art252_patched_no_inversion`, `art252_patched_nonempty`, `art252_patched_iff_original_above_4m` |
| 《公司法》第115条第1款、第159条第2款（排期模型观察，未计入缺陷表） | 临时股东会 15 日最短通知与 20 日名册冻结期排期窗口重叠及可兼容路径 | `MeetingKind`, `minNoticeDays`, `noticeValid`, `inRegisterFreezeLiteral`, `inRegisterFreezePatched` | `art159_egm_15day_overlaps_freeze_window`, `art159_egm_20day_notice_avoids_overlap`, `art159_concrete_scheduling_contrast`, `art159_patched_no_overlap_before_notice` |
| 《公司法》第52条第2款、第58、65、66条第3款（及最大余数法补缴规则、国市监注发〔2026〕5号多解释复核） | 失权股权减资表决权条件对照、良构性守卫与有效表决权分母（区分注册资本、施行日与章程例外）、反面与临界边界、跨解释非稳健证明及按分最大余数法补缴守恒 | `llcSpecialResolutionLiteral`, `llcSpecialResolutionPatched`, `ForfeitureVoteCase`, `ForfeitureVoteCase.consistent`, `forfeitureSamr2026Basis`, `art52_66_unadjustedHolds`, `art52_66_effectiveHolds`, `art52_66_effectiveCeilForm`, `forfeitureCandidates`, `backfillExactFen` | `art52_art66_reduction_deadlock_if_unadjusted`, `art52_art66_concrete_deadlock`, `art52_art66_patched_unanimous_passes`, `art52_art66_samr2026_active_boundaries`, `art52_art66_samr2026_not_applicable_before_effective_date`, `art52_art66_effective_equiv_ceil`, `art52_art66_effective_no_false_conflict`, `art52_art66_effective_unanimous_passes`, `art52_art66_effective_zero_remaining_false`, `art52_art66_effective_exceeds_remaining_false`, `art52_art66_effective_below_two_thirds_false`, `art52_art66_effective_threshold_boundary`, `art52_art66_charter_override_controls`, `art52_art66_voting_rights_independent_of_capital`, `art52_art66_branches_disagree_above_one_third`, `art52_art66_deadlock_not_robust`, `art52_backfill_empty_others_impossible`, `art52_raw_ratio_shortfall`, `art52_renormalized_rational_conserved`, `art52_floor_sum_le_forfeited`, `art52_exact_fen_conserved`, `art52_exact_fen_pointwise_bracket`, `art52_exact_fen_zero_weight_pays_zero`, `art52_backfill_concrete` |
| 通用多解释语义内核（`CnLaw/Kernel/Interpretation.lean`） | 多解释候选、法源与生效区间、等价写法零误报冲突、按域隔离的跨解释稳健性（`RobustPropertyOn`）与状态/适用域隔离 | `Method`, `AuthorityKind`, `AuthorityBasis`, `CandidateStatus`, `Candidate`, `Candidate.appliesTo`, `EquivalentOn`, `DisagreeOn`, `RobustPropertyOn` | `not_disagree_of_equivalent`, `disagree_symmetric`, `disjoint_domains_no_disagreement`, `unverified_not_in_current`, `superseded_not_in_current`, `counterfactual_not_in_current`, `robustOn_not_vacuous_nil`, `single_branch_failure_refutes_robustOn`, `non_current_branch_isolated`, `out_of_scope_branch_isolated`, `authority_activeOn_before_start_false`, `authority_activeOn_after_end_false` |
| 《公司法》第15条第3款（联动《担保制度解释》第10条及补丁） | 特定全员回避场景（含 `.guaranteedControllerControlsAll`）内部决议空集与一人股份公司空白 | `art15GuaranteePasses`, `GuaranteeCompanyProfile`, `securityInterpArt10BarsProceduralDefense`, `art15GuaranteePatched` | `art15_empty_eligible_impossible`, `art15_security_interp_gap_for_one_person_jsc`, `art15_patched_unblocks_empty_set`, `art15_patched_agrees_when_eligible_pos` |
| 《公司法》第152条第1款 | 授权资本制“三年内 50%”普通股股本数量占比（静态累计 vs 假设动态滚雪球及全称超限拒否边界） | `authCapStaticValid`, `applyDynamicTranches` | `art152_dynamic_two_tranches_dilutes_below_half`, `art152_dynamic_tranches_some_eq`, `art152_dynamic_tranches_append`, `art152_dynamic_tranches_none_iff`, `art152_static_preserves_two_thirds_share_ratio` |
| 《公司法》第116条第2–3款、第103条、第104条 | 限定前提下股份公司股东会无最低出席门槛 vs 成立大会过半出席门槛 | `jscResolutionPasses`, `foundingMeetingPasses` | `art116_zero_quorum_single_share_passes`, `art103_founding_meeting_exceeds_quarter` |
| 《公司法》第116条第3款、第146条第1款 | 减资可能影响单一类别股权利时，两场会议分别以出席表决权计算三分之二门槛 | `MeetingVotes`, `art146CapitalReductionVote` | `art146_none_iff`, `art146_pass_iff`, `art146_fail_iff`, `art146_minimum_yes`, `art146_one_vote_boundary`, `art146_pooling_counterexample` |

第146条模型取同一议案的两份计票记录。调用者先确认恰有一个类别的权利可能受影响，并按本次议案适用的票权核定每场会议的可行使总数、出席数、赞成数。公司自持股份不计入，差异表决权按实际权数计。任一记录缺失、赞成数超过出席数或出席数超过可行使总数，返回 `none`。记录齐全且自洽时，零出席表决权或任一场不足三分之二返回 `some false`。模型仅判断这两项法定票数门槛，会议召集、通知和章程附加条件另行核实。

未建模事项：第 266 条第 2 款存量公司五年出资期限过渡安排（由国务院另行规定）、第 144–146 条类别股精细组合表决、上市证券监管细则以及一切需要公司登记机关或人民法院个案裁量的开放纹理条款（103 条）。

---

## 十、《中华人民共和国刑法》（第一编 总则）骨架与第 69 条映射（`CnLaw/Semantics/Criminal/Sentencing/FixedTermCombination.lean`，第二阶段 v0.2 增量）

### 1. 语料骨架与增设条号定位

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条号数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/criminal_law_general.md`](../corpus/criminal_law_general.md)（[官方刊本](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)） | `法律/刑法` | `CnLaw.Generated.CriminalLawGeneral` | 103 | 169 | `criminal_law_general_numbering_ok` |

- 第一编（2023 年修正本）共含 103 个官方条号（第 1 至 101 条以及增设的第 17 条之一、第 37 条之一），增设条号存储于 `Sec`（`articleNo` + `articleSuffix`，节编号如 `criminal_law_general#art17_1`）并经 `Sec.articleId` 投影为内核 `ArticleId`（`base` + `suffix`）；`CnLaw.Generated.criminal_law_general_numbering_ok` 与 `criminal_law_general_increasing_ok` 核验条序，生成器另通过 `check_criminal_general_inventory` 逐项比对全部 103 个条号。
- `all_resolved_refs_sound`（在既有 359 处基础上新增《刑法》总则 16 处体内交叉引用，截至该增量累计 **375 处**唯一去重目标经证明全部真实存在且现行有效；另有 1 处历史废止定位与 330 处外部引用——其中《民法典》329 处、《刑法》第 37 条之一第 2 款指向分则第 313 条 1 处）。引用统计仅涵盖提取器识别的写法，例如第 12 条的章、节引用和第 17 条的“前三款”尚未展开。

### 2. 语义建模与证明映射（共 21 条公开语义定理 + 2 条骨架定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《刑法》第69条第1款（结合第45条、第99条） | 同次判决数项普通有期徒刑的执行刑期闭区间（35 年分档上限与软件实现回归反例） | `SentenceRange`, `art69CapMonths`, `art69FixedTermRange` | `art69_supported_iff`, `art69_range_spec`, `art69_range_nonempty`, `art69_range_perm`, `art69_35_year_boundary`, `art69_pairwise_cap_loses_total` |
| 《刑法》第87条、第89条 | 追诉期限按法定最高刑分档、起算点（犯罪日 / 行为终了日）与“期限以内又犯罪”的重新起算（含最高检核准外部输入与制度性阶梯） | `StatutoryMax`, `art87LimitYears`, `CalendarSpan`, `art87AllowsProsecution`, `art89StartDate`, `art89InterruptionAnchor`, `art89Deadline`, `crimeChain` | `art87_limit_none_iff`, `art87_limit_boundaries`, `art87_allows_none_iff`, `art87_within_limit_allows`, `art87_expired_fixed_term_rejected`, `art87_expired_life_death_depends_spp`, `art89_start_none_iff`, `art89_start_spec`, `art89_anchor_ge_start`, `art89_anchor_perm`, `art89_reset_at_deadline_inclusive`, `art89_no_reset_one_day_later`, `art89_anchor_chain`, `art89_deadline_chain`, `art89_deadline_unbounded` |

第 12、17、17 条之一及第 88 条的适用见 [Applicability.lean](../CnLaw/Semantics/Criminal/GeneralProvisions/Applicability.lean)。采用修正案（十二）后的总则文本，刑事责任年龄输入为行为时依法认定的周岁。第 17 条采用自 2021 年 3 月 1 日施行的文本。逐档证明覆盖 12、14、16、18 周岁边界，包括最低年龄档的行为、结果、情节和最高检核准四项条件，未成年人的从宽、监护人管教和依法必要时的专门矫治教育，以及第 17 条之一对已满 75 周岁故意与过失犯罪不同的从宽强度。[刑法全文](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)

`assessLimitation` 以第 89 条核定的起算日和后罪日期为输入，按控告当日与评估当日分别计算期限。第 88 条两款分别检验依法立案侦查或法院受理后经认定的逃避行为、被害人期限内控告且法定机关应立案而不立案。第 1 款机关包括国家安全机关，第 2 款列举法院、检察院、公安机关。受理的合法性、持续逃避的事实和按日历核定的期限跨度由外部确认。跨日事件按日期排序，同日才比较日内先后。第 87 条现有分档接受有期徒刑、无期徒刑或死刑的法定最高刑。

第 12 条的施行日为 1997 年 10 月 1 日。行为发生在中华人民共和国成立以后、该日以前时，`temporalRule` 核验旧法不入罪、新法出罪、追诉时效及新旧法轻重；施行前已依当时法律生效的判决继续有效。比较具体行为适用的法定刑幅度，先比最高刑，相同再比最低刑。对法释〔1997〕5 号第一条指定的过渡案件，`extraordinaryGround` 依 1979 年刑法第 77 条分别记录有权机关的强制措施和在后的逃避行为。只有措施且没有逃避的案件不触发该条。依法成立的及时控告单独就能满足现行第 88 条第 2 款的情形，在旧法下得出不同结果。[法释〔1997〕12 号](https://lawdb.cncourt.org/show.php?fid=29455) · [法释〔1997〕5 号](https://jiwei.yantai.gov.cn/art/2015/11/28/art_5737_151619.html) · [1979 年刑法第 77 条](https://www.spp.gov.cn/spp/zdgz/201507/t20150709_101031.shtml)

第 69 条的异种组合见 [PenaltyCombination.lean](../CnLaw/Semantics/Criminal/Sentencing/PenaltyCombination.lean)。同次判决的单罪宣告刑经校验后，死刑、无期徒刑依次吸收较轻主刑；同种拘役或管制的上限为 12 或 36 个月，有期徒刑沿用 35 年分档。数罪分处有期徒刑和拘役时执行有期徒刑，两者中任一与管制并存均先执行羁束刑再执行管制。同种附加刑归组执行，异种分别执行，每项裁判保留原记录供核对。模型给出执行区间与顺序，法院选择区间内刑期，财产刑的实际金额或标的按具体裁判与执行规则确定。[刑法第 33–35、38、42、45、69 条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) · [吸收原则的裁判实例](https://www.ccdi.gov.cn/toutiaon/201911/t20191127_96370.html)

## 民法典专题：债款催收与撤销权期限

设同一人有两项独立权利。2021 年 3 月 11 日，其已经知道一项到期债权受到损害及谁是义务人，同时也在另一笔当日订立的交易中知道受欺诈。2022 年 3 月 10 日，他就第一笔债权向债务人依法催收，另笔交易一直未向法院或仲裁机构申请撤销，也未放弃撤销权。

| 2024 年 3 月 12 日首次提出请求 | 法条及结论 |
|---|---|
| 普通债权 | 第 188、195 条。原三年期间的最后一日为 2024 年 3 月 11 日。及时催收后，自催收时重新计算，最后一日为 2025 年 3 月 10 日。 |
| 受欺诈交易的撤销请求 | 第 148、152、199 条。知道撤销事由后的一年于 2022 年 3 月 11 日届满，当天向有权机构请求仍然及时。单独催收债权不构成撤销请求。存续期间经过后撤销权消灭。 |

普通诉讼时效届满后，义务人可提出抗辩，法院不得主动适用；届满后同意履行不得再以时效届满抗辩，已自愿履行不得据此请求返还（第 192、193 条）。本例适用三年普通时效，无中止及特殊延长。模型同时检验第 152 条的九十日、胁迫终止后一年、知道事由后放弃及自行为发生起五年的上限，总则编司法解释第 35 条明确，三年普通时效可以中止、中断，二十年期间不适用中止、中断，因而即使催收有效也要核对二十年上限。公历期间按第 200–204 条核定最后一日。[2021 年 1 月 1 日施行的民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [总则编司法解释第 35 条，2022 年 3 月 1 日施行](../corpus/civil_code_general_interp.md) · [模型与逐日边界证明](../CnLaw/Semantics/CivilCommercial/GeneralProvisions/CivilTimeLimits.lean)

## 十一、《民法典》合同编骨架与定金语义映射（第二阶段 v0.2 增量）

### 1. 语料骨架

[`corpus/civil_code_contracts.md`](../corpus/civil_code_contracts.md) 对应 `lexifina/china-law` 的 `法律/民法典` 与骨架模块 `CnLaw.Generated.CivilCodeContracts`，收录第463—988条共526条、727款、101项。条号连续性由 `civil_code_contracts_numbering_ok` 证明。跨编条号按其所属编分流。总则编入库后，指向总则的条号也可在库内逐一核验。全部 526 个条号与 727 款均进入内核骨架。

### 2. 语义与证明（`CnLaw/Semantics/CivilCommercial/Contracts/Deposit.lean`）

金额输入单位为分；`FifthFen` 返回值单位为五分之一分。后缀用于保留20%上限的精确值，不规定不足一分的结算方式。

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第586条第1、2款 | 实交额与20%上限；超额部分不具定金效力 | `effectiveDepositFifthFen`, `excessFifthFen` | `deposit_split_conserved`, `effective_deposit_bounds`, `effective_deposit_below_cap`, `effective_deposit_saturated`, `effective_deposit_monotone`, `effective_deposit_zero_delivery` |
| 《民法典》第586条第2款 | 实交额高于约定、上限前后各一分及不足一分的精确边界 | `effectiveDepositFifthFen`, `excessFifthFen` | `actual_delivery_changes_agreed_amount`, `deposit_cap_one_cent_boundaries`, `deposit_fractional_cent_preserved` |
| 《民法典》第587条 | 收受方违约时有效定金的双倍返还：本金加同额罚则 | `receiverDefaultReturnFifthFen` | `receiver_return_principal_split`, `excess_not_doubled` |
| 《民法典》第588条第2款 | 定金不足以弥补损失时仅补差额；净救济不含本金 | `depositNetReliefFifthFen` | `deposit_net_relief_eq_max`, `deposit_net_relief_when_loss_covered`, `deposit_net_relief_when_loss_exceeds` |
| 《民法典》第588条第1款（违约金可支持数额依第585条外部确定） | 违约金与定金救济择一，比较时分离本金 | `RemedyChoice`, `chosenNetReliefFifthFen` | `remedy_choice_no_stacking`, `liquidated_damages_choice`, `relief_comparison_excludes_principal` |

**适用边界**：[《民法典》正式文本](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第 588 条第 1 款的选择以双方同时约定违约金与定金、一方违约后对方作出选择为前提；第 2 款的差额赔偿须由对方请求，损失金额由外部审查确定。以上17条定理是算术与选择结构证明，前提为有效主合同、普通违约定金性质及整体适用罚则已依法确认。未建模特殊定金、一般部分履行、双方均有根本违约、不可抗力、损失认定、违约金调整及超额款的返还依据。[最高人民法院合同编通则解释第67—68条](https://www.court.gov.cn/zixun/xiangqing/419382.html)仅作为法律适用边界参照。本专题不注册新的 `SEMANTIC_FAULTS`。

## 十二、《民法典》第560—561条清偿抵充映射（第二阶段 v0.2 增量）

本专题复用 [`corpus/civil_code_contracts.md`](../corpus/civil_code_contracts.md)，不增加语料或缺陷记录。普通自愿还款的法律适用、约定与指定的效力，以及合法债务余额由外部确定。第560条的两债模型与第561条的单债模型独立，不宣称存在已经验证的全场景组合算法。

### 1. 单笔债务的费用、利息、本金（`CnLaw/Semantics/CivilCommercial/Contracts/Payment.lean`）

`DebtAmounts` 各字段及 `allocate`、`remaining`、`unappliedFen` 的输入输出均以整数分计。法定入口 `statutoryAllocation` 要求给付为正且不足额，且已确认普通还款、各项均为依法应付余额、当事人没有另行约定。这两个全称定理刻画接受与拒绝条件：`statutoryAllocation_iff`、`statutoryAllocation_none_iff`。未抵充付款的返还或其他用途另行判断。

| 法定条款项 | 规范主题与边界 | Lean 4 建模符号 | 证明定理 |
|---|---|---|---|
| 第561条第（一）至（三）项 | 抵充总额、各项上界及付款/债务守恒 | `DebtAmounts.totalFen`, `allocate`, `remaining`, `unappliedFen` | `allocation_total`, `allocation_bounds`, `component_conservation`, `payment_conservation`, `remaining_total` |
| 第561条第（一）至（三）项 | 前项未足额时后项不得先抵充；本金开始减少的条件 | `allocate` | `fees_before_interest_and_principal`, `interest_before_principal`, `principal_payment_iff` |
| 第561条的固定余额算术性质 | 付款增加不降低抵充额、不增加剩余债务 | `allocate`, `remaining` | `allocation_monotone`, `remaining_antitone` |
| 第561条的静态多次付款性质 | 两次之间没有新增本息、费用或余额调整时，分次和合并结果一致 | `allocate`, `remaining`, `unappliedFen` | `remaining_after_split_payment`, `allocation_after_split_payment`, `unapplied_after_split_payment` |
| 第561条的计算边界 | 零付款、全额付款、1000元还款本金减700元、各顺位前后一分及多付一分 | `allocate`, `remaining`, `unappliedFen` | `zero_payment`, `full_payment`, `payment_example`, `priority_one_cent_boundaries`, `payoff_one_cent_boundary` |


### 2. 两笔同种债务的选择与精确比例（`CnLaw/Semantics/CivilCommercial/Contracts/DebtAllocation.lean`）

`PriorityKey` 是已确认的相对顺位：较小的 `securityOrder` 表示更缺乏担保，较小的 `burdenOrder` 表示负担更重，较小的 `dueOrder` 表示到期更早，不能用任意编号替代同顺位。法定分支仅覆盖两债均到期；合法指定还须不超过被指定债务余额。两笔余额均须为正，任一笔余额为零则交回判断。面向正数且不足额给付的法定入口为 `allocationFor`，由 `allocationFor_supported_iff` 刻画全部接受条件；不符合前提时返回 `none`（待判断），包括指定超额时的整次请求。底层 `allocate` 只核验已经选定顺序后的算术。

金额输出为 `firstNum / denominator`、`secondNum / denominator` 分，另以 `unappliedFen` 记录底层记账运算中多于两债总额的付款。足额及超额给付不触发第560条的法定顺位。分母已证明恒正，零债务余额退化为分母1；不做浮点计算或分以下舍入。

| 法定条款项 | 规范主题与边界 | Lean 4 建模符号 | 证明定理 |
|---|---|---|---|
| 第560条第1款 | 其他约定、未确认适用事实或顺位交回判断；合法指定优先；指定超额不自动跨债 | `Instruction`, `route`, `allocationFor` | `agreement_requires_review`, `unconfirmed_case_requires_review`, `unconfirmed_statutory_order_requires_review`, `designation_overrides_statutory_order`, `designation_excess_requires_review` |
| 第560条第2款 | 已到期两债依担保、负担、到期先后比较；相等时比例分配 | `PriorityKey`, `statutoryOrder`, `route` | `less_security_first`, `heavier_burden_first`, `earlier_due_first`, `equal_priority_is_proportional`, `confirmed_statutory_route` |
| 第560条的金额性质 | 正分母、零余额、两债冲减和付款总额守恒、不超过各债余额 | `ExactAllocation`, `allocate` | `allocation_denominator_positive`, `zero_balances_leave_payment_unapplied`, `allocation_conserved`, `payment_accounted_for`, `allocation_no_overpayment` |
| 第560条第2款的固定顺位性质 | 优先债未清完后债不得获偿；增加付款不降低各笔精确冲减额 | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_payment` |
| 第560条第2款的同顺位比例 | 保持债务比例；交换债务位置仅交换输出 | `allocate` | `proportional_swap`, `proportional_ratio` |
| 第560条的边界算例 | 6000/4000元付3000元；1分按1:2；比较层级、合法指定与待判断 | `statutoryOrder`, `allocate`, `allocationFor` | `proportional_ordinary_example`, `fractional_fen_preserved`, `priority_dimension_examples`, `designation_and_review_examples` |

以上两模块共45条新增公开定理，均登记于 `CnLaw/AxiomAudit.lean`。分次付款性质只涉及第561条的静态单债余额，未延伸为第560条在顺位变化时的结果不变性。[合同编通则解释第56条](https://www.court.gov.cn/zixun/xiangqing/419382.html)仅作适用边界来源；未自动建模抵销、未到期债务的完整排序或强制执行规则，也不新增 `SEMANTIC_FAULTS`。

## 《民法典》物权编骨架与第278条表决门槛

### 1. 语料与现行法依据

[`corpus/civil_code_property.md`](../corpus/civil_code_property.md) 通过规定的获取脚本从 LawRefBook/Laws 镜像收录，保留第205—462条正文，共258条、333款、97项。对应 `法律/民法典`、`CnLaw.Generated.CivilCodeProperty`；`civil_code_property_numbering_ok` 与 `civil_code_property_increasing_ok` 核验条号连续及严格递增。物权编81条开放纹理仅作标记。

依据[官方《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)及已收录的[建筑物区分所有权司法解释第7—9条](../corpus/condominium_ownership_interp.md)，第7条说明第278条第1款第（九）项的其他重大事项。第8、9条分别对应面积、人数输入：面积可按登记簿记载计算，未登记时暂按实测，未实测时暂按合同面积；建设单位未售或已售未交付部分、同一买受人拥有多个专有部分等依法合并计数。事项分类及这些事实由外部确认。

### 2. 数量模型与21条语义定理（`CnLaw/Semantics/CivilCommercial/Property/OwnersVoting.lean`）

`Measure` 保存总量、有效参与量、同意量；`Ballot` 同时保存面积与人数。面积三项分别是全体、参与、同意业主的专有部分面积之和，采用同一个精确整数单位，不另加共有部分面积。两个维度的数字有效性要求总量正且同意量≤参与量≤总量；这些检查不代替外部确认两个维度来自同一群业主及其有效表决。`numericalResult` 对无效数字输入返回 `none`；`some true` / `some false` 仅表示数量门槛满足 / 不满足。参与比例用 `2 × 总量 ≤ 3 × 参与量`，普通同意用 `参与量 < 2 × 同意量`，较高同意用 `3 × 参与量 ≤ 4 × 同意量`，不以整数除法或浮点舍入改变边界。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第278条第1款第（六）至（八）项采用较高同意门槛，其余普通 | `Matter`, `Matter.consentKind` | `enhanced_matters_iff` |
| 第278条第2款两层双指标及数字输入有效性 | `numericalResult`, `MeetsThresholds` | `numerical_result_true_iff`, `numerical_result_false_iff`, `numerical_result_none_iff`, `invalid_input_returns_none`, `invalid_input_examples`, `acceptance_requires_both_quorums` |
| 总量正且参与达标时，参与分母必为正 | `Measure.Valid`, `Measure.HasQuorum` | `quorum_requires_positive_participation` |
| 第2款三分之二、四分之三含等号，过半不含等号 | `HasQuorum`, `OrdinaryConsent`, `EnhancedConsent` | `quorum_includes_two_thirds`, `ordinary_excludes_one_half`, `enhanced_includes_three_quarters`, `consent_boundary_examples`, `participation_boundary_examples` |
| 较高门槛蕴含普通门槛；固定参与者增加同意不会丧失达标 | `MeetsThresholds` | `enhanced_consent_implies_ordinary`, `enhanced_thresholds_imply_ordinary`, `approvals_monotone` |
| 第1款第（五）、（六）项：120名等面积业主、80参与、45同意时，使用与筹集资金数量结论不同 | `uniformBallot`, `numericalResult` | `use_and_raise_funds_differ` |
| 以全体替代参与者作为同意分母的实现错误 | `MeetsThresholds` | `total_denominator_rejects_eligible_votes` |
| 遗漏任一面积或人数条件的实现错误 | `numericalResult` | `owners_only_check_is_insufficient`, `area_only_check_is_insufficient` |
| 同意不变、参与者增加可能降低同意比例；属于制度效果 | `uniformBallot`, `numericalResult` | `increased_participation_can_change_result` |

**法律边界：**业主资格、去重、面积来源、表决范围、代理和票效力、有效参与（不等于通知送达）、事项分类、程序、地方规定与少数业主权利均由外部法律适用和事实认定确认。未确认时，不能调用算术模型推断决议效力。第279条有利害关系业主一致同意、第281条第2款紧急维修程序不在本模型范围内；第280条第2款撤销权仍须独立审查。[最高法2026年12月4日第二批涉物业纠纷典型案例五](https://www.court.gov.cn/zixun/xiangqing/519391.html)说明多数决定仍可能侵害少数业主权益，不是修改比例的新司法解释。本次核对未发现改变上述比例的已公布修订；未主张不存在未来修订。本专题核验现行规则实现，不新增 `SEMANTIC_FAULTS` 或修法草案，既有缺陷表保持不变。

## 专项附加扣除年度申报边界校正

| 法定条款 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| [国家税务总局公告2022年第7号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5196775/content.html) 第三条第（一）、（七）项；[2023年第14号公告](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5213592/content.html) 第一、八条 | `ChildDeduction`, `ChildDeduction.annualFen` | `child_deduction_exact`, `child_deduction_annual_bound`, `child_deduction_partial_year_example` |
| 2023年第14号公告第二、八条 | `elderlyMonthlyCapFen`, `SpecialAdditionalDeductions.valid` | `shared_elderly_valid_cap`, `only_child_elderly_valid_fixed`, `shared_elderly_boundary_example` |

模型仅计算2023年起的个人年度申报金额，调用方仍须核定实际符合条件的月份、身份与家庭分摊（包括同一子女不重复申报、父母分配比例、共同赡养人合计额度），以及其他项目的跨年累计期限。本次修正不改变官方语料骨架，不新增立法缺陷。

---

## 《民间借贷司法解释》（2020 第二次修正）第 25–27、29 条映射（`CnLaw/Semantics/CivilCommercial/Contracts/PrivateLending.lean`，第二阶段 v0.2 增量）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理（区分反空洞锚与规格刻画） |
|---|---|---|---|
| 《民间借贷司法解释》第25条第1款 | 借期内 4 倍一年期 LPR 利率保护上限（万分率 bps 精确建模） | `bpsScale`, `lprCapBps`, `art25ProtectedRateBps` | 规格刻画：`art25_protected_le_bounds`, `art25_protected_eq_agreed_iff` |
| 《民间借贷司法解释》第26条 | 预先扣除利息（“砍头息”）实付本金还原（`Option Nat` 防御边界）与卡线 4 倍 LPR 精确交叉相乘超限 | `art26ActualPrincipalFen` | **反空洞锚**：`art26_pre_deduction_exceeds_four_lpr_cap`, `art26_art29_concrete_anchor`；规格刻画：`art26_actual_principal_some_iff`, `art26_actual_principal_none_of_ge` |
| 《民间借贷司法解释》第27条第1款、第2款 | 等长周期复利滚算与最初本金全程 4 倍 LPR 单利总封顶双约束（同分母精确分子与 `periods ≥ 2` 归纳） | `compoundAmountNum`, `simpleCapAmountNum`, `art27SupportedAmountNum` | **反空洞锚**：`art27_compound_strictly_exceeds_simple_cap`, `art27_two_period_concrete_100k`；规格刻画：`art27_single_period_no_gap`, `art27_supported_le_simple_cap` |
| 《民间借贷司法解释》第29条 | 逾期利率、违约金与其他费用（`Option Nat` 可选约定项）并存的 4 倍 LPR 总封顶 | `art29ProtectedTotalBps` | **反空洞锚**：`art26_art29_concrete_anchor`；规格刻画：`art29_none_components`, `art29_total_capped_at_four_lpr`, `art29_monotone` |

显式假设与未建模事项：第 27 条模型显式假设各复利结算期长度相等且每期适用同一期利率；第 29 条假设违约金与其他费用已折算为同年度基点。未建模事项包括 2020年8月20日之后新受理、且合同成立于该日之前的一审民间借贷案件的分段计息（第31条第2款）、借期内利息未约定或约定不明（第24条）、逾期利率未约定或约定不明（第28条第2款）、第30条提前还款例外、多期部分清偿冲抵顺序，以及职业放贷人或合同效力认定等个案事实裁量。

## 专题增量：《刑法》第 70、71 条漏罪先并后减与新罪先减后并（`CnLaw/Semantics/Criminal/Sentencing/SentenceMerge.lean`）

依据已收录的[《中华人民共和国刑法》（第一编 总则）](../corpus/criminal_law_general.md)第六十九条第一款、第七十条、第七十一条，在 `priorMonths ∈ [6, 240]`、`additionalMonths ∈ [6, 180]` 且 `served < priorMonths` 的整月范围内建立 `art70OmittedCrimeMerge` 与 `art71NewCrimeMerge`（已执行刑期参数采用 `Option Nat`，越界一律返回 `none`），共 11 条公开定理。下表均以原判既定执行刑为输入，按发现漏罪或实施新罪之时与刑期核算时相同的已服月数计算。若按原判各罪的宣告刑重新分档，还需输入这些刑期。

| 类别 / 法条依据 | 建模符号 | 证明定理 |
|---|---|---|
| **锚定理**：第 70 vs 71 条实际总服刑下限支配与严格高于条件 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art71_total_lower_ge_art70` |
| **锚定理**：非 35 年跨档回落（或已服满 5 年）时总服刑上限支配 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_ge_art70_when_no_threshold_drop` |
| **锚定理**：`420 ≤ p + q`、`p - s + q < 420`、`0 < s < 60` 时本模型第 71 条总上限严格低于第 70 条 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_strictly_below_art70_inversion` |
| **锚定理（`decide` 零公理）**：15 年已服 10 年加 15 年（剩余最高 20 年、累计最高 30 年）、20 年已服 1 年加 15 年（上界倒挂 48 月）、5 年持平与 `none` 边界 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art70_vs_art71_concrete_exceeds_cap`, `art70_vs_art71_concrete_35y_inversion`, `art70_vs_art71_concrete_boundary_and_none` |
| **规格刻画**：单时点输入超界 `none`、未开始执行（`servedMonths = none`）一致、区间非空与分档上限 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `effectiveServedMonths` | `art70_none_when_served_ge_prior`, `art71_none_when_served_ge_prior`, `art70_art71_agree_when_unserved`, `art70_outcome_well_formed`, `art71_outcome_well_formed` |

### 主法条与配套解释复核记录

本轮[逐件交叉核销清单](interpretation-crosscheck.md)覆盖 6 件劳动与人事争议文本、26 件民事解释及 22 项登记发现。下表提供其中四项通往语义模型的入口。

| 发现与主法条 | 配套解释回应了什么 | 核验进度与剩余问题 |
|---|---|---|
| `54190c21107c` 劳动合同法第14条第2款第（三）项 | [劳动争议解释（二）第10条](../corpus/labor_dispute_interp2.md)规定四种认定“连续订立二次”的情形。 | 次数条件已与续订条件联验。劳动者意愿及法定排除情形仍须分别核定。[模型与证明 #33](https://github.com/lean-cn-law/lean-cn-law/pull/33) |
| `7656e5a94321` 公司法第15条第3款 | [担保制度解释第10条](../corpus/civil_code_security_interp.md)明确一人有限责任公司为股东担保时，公司以违反决议程序为由否认担保责任的抗辩不能成立。 | [现有模型](../CnLaw/Semantics/CivilCommercial/Company/Basic.lean)区分该对外责任规则与内部回避表决；一人股份公司的适用仍需核对。 |
| `5a5903d5a125` 企业破产法第113条第3款 | [破产法规定（二）第24条第3款](../corpus/bankruptcy_interp2.md)处理返还第1款第（二）项非正常收入形成的债权，其中高于职工平均工资的部分可作为普通破产债权清偿。 | 该情形应从“超额部分去向未规定”的表述中剔除。已入库现行解释与[未结案件过渡规定第15条](../corpus/bankruptcy_pending_cases.md)。`art24_returned_wages_iff`、`art24_other_bases` 和 `art15_scope_iff` 联核主法的平均工资基准与过渡案件范围。[复核 #27](https://github.com/lean-cn-law/lean-cn-law/issues/27) |
| `58844d14a402` 企业破产法第31、32条 | [破产法规定（二）第10条](../corpus/bankruptcy_interp2.md)对行政清理、强制清算转入破产程序另定撤销期间起算点。 | `art10_anchors` 分别核验普通申请、行政清理和强制清算的参照日；`art10_window_iff` 联核参照日前行为的回溯窗口。 |

---

## 受益所有人信息管理办法

中国人民银行、国家市场监督管理总局令〔2024〕第3号，落款2024年4月29日，自2024年11月1日起施行，层级为部门规章。[入库正文](../corpus/beneficial_ownership_measures.md)取自[国务院公报](https://www.gov.cn/gongbao/2024/issue_11386/202406/content_6955755.html)，与[司法部所载文本](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202412/t20241224_511771.html)交叉核对。统一排版空白后固定正文指纹。未核实的第三方语料路径留空。

编号与顺序证明覆盖第1至17条。全库引用核验覆盖本办法的4组引用，即第6条第2款指向同条第1款、第8条第1款指向第6条、第10条指向第3条、第11条第2款指向第6条第1款。同一款内多次引用同一目标只计一次。第3条的实质要件见下节。

### 第3条 · 承诺免报

[第3条原文](../corpus/beneficial_ownership_measures.md)要求资本不超过 1,000 万元人民币（或等值外币），股东、合伙人全部为自然人，并满足两项要求：股东、合伙人以外的自然人没有实际控制或获益；也没有人通过股权、合伙权益以外的方式控制或获益。只有作出承诺且所有条件均满足，主体才能依本条免报。

[Lean 模型](../CnLaw/Semantics/Economic/FinancialRegulation/BeneficialOwnership.lean)接收已核定的人民币分值及上述事实。`exemption_iff` 证明每一条件均为必要条件、合在一起构成充分条件。`capital_threshold` 和 `one_fen_boundary` 验证其他条件相同时，资本恰为 1,000 万元可免报，高出一分即不满足本条。未确认本主体适用第3条时，`exemption_none_iff` 证明结果为 `none`。第二条的主体归类、第八条的外国公司分支机构规则、第十条的变更备案期限另行判断。

## 《民法典》第414条第1款两笔抵押权清偿顺位

### 1. 适用范围与22条语义定理（`CnLaw/Semantics/CivilCommercial/Property/MortgagePriority.lean`）

`MortgageRegistration` 区分已登记时间序号与未登记；`MortgageClaim` 保存整数分债权额及登记状态。公开入口 `distribute` 要求 `article414Applicable = true`、两笔债权均为正且登记信息能确定本条顺序。已登记时间序号必须保留实际先后；相同序号表示输入未区分先后，而非自动认定真实同刻或断定法律存在缺陷。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第414条第1款第（一）项：已登记按时间先后 | `registrationOrder` | `earlier_registration_first`, `later_registration_second` |
| 第（二）项：已登记先于未登记；第（三）项：均未登记按比例 | `registrationOrder` | `registered_before_unregistered`, `unregistered_pair_proportional` |
| 同刻不任意排序；登记组合是否可确定 | `HasDeterminateOrder`, `registrationOrder`, `distribute` | `same_registration_time_requires_review`, `registrationOrder_isSome_iff` |
| 适用前提、正债权、顺位路由与全部 `none` 分支 | `ValidClaims`, `distribute` | `distribute_eq_some_of_supported`, `distribute_none_iff` |
| 正分母、零价款、足额与超额价款、分配与总额守恒、不超额 | `ExactDistribution`, `allocate` | `allocation_denominator_positive`, `zero_proceeds_allocate`, `full_claims_when_proceeds_cover_total`, `allocation_conserved`, `proceeds_accounted_for`, `allocation_no_overpayment` |
| 固定顺位的优先性与价款单调性 | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_proceeds` |
| 未登记比例的对称性与交叉相乘 | `allocate` | `proportional_swap`, `proportional_ratio` |
| 登记先后、未登记比例及分以下边界算例 | `distribute` | `earlier_registered_distribution_example`, `unregistered_distribution_example`, `fractional_fen_preserved` |

输出 `firstNum / denominator`、`secondNum / denominator` 以分计，共同分母恒正；`surplusFen` 记录超过两债总额的价款，不计入两债受偿。底层算术允许零债权防御性输入，但公开法条入口拒绝零债权。22条公开定理均登记于 `CnLaw/AxiomAudit.lean`。

**法律边界：**模型仅覆盖第414条第1款的两笔抵押权，外部须确认权利与债权效力、同一财产、拍卖或变卖价款、登记状态及实际时间先后。第414条第2款参照适用、任意数量担保权利、第415—416条、留置权、建设工程价款优先权、最高额抵押、债权转让、执行分配及超额价款后续归属均不自动纳入。本专题不新增 `SEMANTIC_FAULTS` 或修法草案。

---

## 《民法典》担保物权跨类竞合与超级优先权顺位（`CnLaw/Semantics/CivilCommercial/Property/SecurityPriority.lean`）

本节比较同一动产上已核定有效的担保物权；留置权须在先前抵押或质押之后成立。第 57 条第 1 款的事实核验入口 `compareWithPriorFloatingMortgage` 复用 `art57FloatingPriority`，核对权利人身份、交易、担保债权、标的物及经核定的交付后法定期间。下列第 10/11 日例假定届满日已核定且无需顺延。交付前登记或同日先后不明，以及两项质权之间的顺位，均返回待核定。


语料依据：`corpus/civil_code_property.md`（第 414、415、416、456 条）与 `corpus/civil_code_security_interp.md`（第 57 条）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 416 条但书、第 456 条：留置权绝对优先于包括 10 日价款超级优先权在内的所有非留置担保物权 | `SecurityRight.lien`, `pairwisePriority` | `lien_beats_all_non_lien_including_pmsi` |
| 第 416 条、《担保制度解释》第 57 条第 1、2 款：交付后 10 日内登记反转在先浮动抵押权与质权 | `isQualifyingPmsi`, `effectiveNonSuperRight`, `pairwisePriority` | `pmsi_within_10_days_reverses_prior_floating_mortgage`, `pmsi_within_10_days_beats_pledge` |
| 顺位判定全称反对称性（交换左右参数严格镜像翻转） | `pairwisePriority`, `flipOutcome` | `pairwise_priority_antisymmetric` |
| 严格顺位变价款分配守恒、不超额与先顺位足额优先 | `distributeStrictPriority` | `distribute_conserved_and_senior_first` |
| 第 10 日 vs 第 11 日 40 万元断崖算例与第 415/456/57 条全矩阵具体核验（具体数字 `rfl`） | `pairwisePriority`, `distributeStrictPriority` | `pmsi_day10_vs_day11_cliff_concrete`, `cross_type_priority_matrix_concrete` |
| `Option.none` 未登记分支、超 10 日退化分支与多个价款优先权按登记先后排序（解释第 57 条第 3 款） | `isQualifyingPmsi`, `pairwisePriority` | `pmsi_unregistered_loses_super_priority`, `unregistered_mortgages_pro_rata`, `pmsi_after_10_days_loses_to_prior_mortgage`, `multiple_pmsi_ordered_by_registration` |
| 后设留置权及两笔抵押的三方顺位，第十日与第十一日两种结果，交付当日登记先后待核 | `pairwisePriority` | `lien_price_floating_three_claims` |

**建模边界：**未建模多个留置权竞合、同日登记与交付的微观时分秒先后（返回 `undetermined`）、交付前预先登记、善意取得与担保合同效力审查。

---

## 《民法典》第1121条第2款 v0.2 精校映射（`CnLaw/Semantics/CivilCommercial/Succession/Basic.lean`，第二阶段 v0.2 增量）

> 本节仅补充 v0.2 精校内容；上方第一期中关于第 1121 条的映射与“死锁”表述作为归档保持不变。

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第1121条第2款（v0.2 勘误） | 忠实枚举两句适用条件；“均无其他继承人”定位为文本枚举不完备而非互推死锁 | `resolveDeathOrderLiteral`, `resolveDeathOrderPatched` | `diesBeforeLiteral_ignores_counterparty`, `art1121_literal_none_iff`, `art1121_literal_covered_is_some`, `art1121_literal_never_mutual_predecease`, `art1121_literal_eq_patched_when_text_covers` |
| 《民法典》第1121条第2款（三人事故） | 两种“其他继承人”范围下的夫妻成对推定 | `OtherHeirScope`, `art1121SpousesExample` | `art1121_three_person_heir_scope_divergence` |

未建模事项：事故死亡时间的证据认定、继承关系的事实认定、债权人/受遗赠人利益与无人继承遗产归属的具体清算，以及法院对“其他继承人”范围的个案裁量。

---

## 《刑法》减刑与假释最低实际执行刑期及禁止假释边界（`CnLaw/Semantics/Criminal/Sentencing/CommutationParole.lean`）

第 79 条是办理程序背景。本模块在第 81 条下只判断已经核实且仍在执行的有期或无期徒刑的时间与禁止条件。有期徒刑的 6 至 300 月涵盖普通及数罪并罚刑期的外部界限，具体判决、刑期折抵及正在执行的状态由调用方核定；已服月数达到或超过原判值返回未适用。两项限制减刑死缓转换情形只核验第 78 条执行底线；假释入口与禁止条件查询对这两类输入均返回未适用。


语料依据：`corpus/criminal_law_general.md`（第 78、79、81 条）。本专题为现行规则正面实现核验（12 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 78 条第 2 款第（一）项：二分之一底线整月向上取整精确等价 `2 * actual ≥ orig` | `ceilHalfMonths` | `ceilHalfMonths_exact_iff` |
| 第 78 条第 2 款：任意多轮连续减刑不击穿二分之一底线（列表归纳） | `applyOneCommutation`, `applyCommutationRounds` | `multi_round_commutation_never_breaches_half_floor` |
| 第 78 条第 2 款第（二）（三）项：无期 13 年（156 月）< 限制减刑死缓减为 25 年有期（240 月）< 减为无期（300 月） | `commutationFloorMonths` | `art78_heavy_sentence_floor_ladder` |
| 第 81 条第 1、2 款：累犯与 10 年以上暴力重罪绝对禁止假释凌驾于最高法特殊核准之上 | `isParoleAbsolutelyBarred`, `paroleStatutoryEligible` | `art81_hard_bar_overrides_spc_approval`, `art81_recidivist_always_barred`, `art81_spc_waives_time_when_not_barred` |
| 奇数月减刑（15→8 月）与暴力重罪 119 月 vs 120 月假释红线具体算例（`decide`） | `applyCommutationRounds`, `paroleStatutoryEligible` | `art78_odd_month_and_multi_round_concrete`, `art81_violent_10y_cliff_concrete` |
| `Option.none` 缺失已服刑期分支及管制/拘役非适用刑种返回 `none` | `paroleStatutoryEligible` | `parole_none_when_served_missing`, `parole_none_for_surveillance_and_detention` |

**建模边界：**悔改表现、立功/重大立功、再犯罪危险、社区影响等实质裁量要件由外部司法认定；未建模非限制减刑普通死缓衔接及假释考验期/撤销规则（第 83–86 条）。

---

## 违约金调整与定金救济（民法典第585–588条）

| 条文 | 前提与核验结果 | Lean 定理 |
|---|---|---|
| 第585条第2款、合同编通则解释第64条第3款 | 减额或增额须有请求，裁决金额由外部给出，并核对调整方向。单凭禁止调整的约定不能阻却调整。 | `art585_decrease_award_iff`、`art585_increase_award_iff`、`art585_no_request_preserves_agreed`、`art64_exclusion_alone_does_not_change_award` |
| 解释第65条 | 用整数交叉乘法精确检验约定额是否严格超过损失的130%。法院结合个案情形裁量，恶意违约请求减少的一般不予支持。裁决金额另行输入。 | `art65_high_reference_iff`、`art65_reference_floor`、`art588_art65_optimal_remedy_flip_concrete` |
| 第586–588条 | 定金有效、实交且罚则适用时，净救济扣除返还本金。超额可赔损失获得支持时，净额等于有效定金与该损失的较大值，精确至五分之一分。 | `art587_no_applicable_penalty`、`art588_deposit_topup_eq_max`、`art586_art588_deposit_cap_and_topup_concrete` |

[模型与证明](../CnLaw/Semantics/CivilCommercial/Contracts/LiquidatedDamagesAdjustment.lean) · [民法典合同编](../corpus/civil_code_contracts.md) · [最高法合同编通则解释](../corpus/civil_code_contract_general_interp.md)

---

## 混合共同担保与保证期间

[民法典物权编第 392 条](../corpus/civil_code_property.md)、[合同编第 692–694 条](../corpus/civil_code_contracts.md)、[担保制度解释第 13、14、18 条](../corpus/civil_code_security_interp.md)对应同一 [Lean 模块](../CnLaw/Semantics/CivilCommercial/Property/MixedJointGuarantee.lean) 的 21 个公开定理。

| 规则 | 模型与证明 |
|---|---|
| 已具备实现条件，顺序无约定或约定不明。债务人物保先行，第三人责任受上限约束。 | `art392Enforce`、`art392_conserved_and_debtor_collateral_first`、`art392_none_debtor_collateral_conserved` |
| 两名第三人约定相互追偿并按实付额分担时，按约定份额处理。连带共同担保、约定相互追偿但未定份额，或符合第 13 条第 2 款的同一合同书签章等情形，按已核定比例分担向债务人不能追偿的部分。其余情形不支持分担请求。 | `art13Contribution`、`art13_distinct_bases`、`art13_share_within_base`、`art13_loss_evidence`。实付额和不能追偿额分别输入，后者不明或高于实付额时，比例分担结果待核定。计算以精确分数表示，3 分的二分之一为 3/2 分。 |
| 担保人受让债权视为承担担保责任。其作为债权人的履行请求和作为担保人的分担请求有不同法律效果。 | `art14AssignedClaim`、`art14_claim_assignment_cannot_bypass_art13`、`art392_art13_art14_concrete` |
| 约定期间早于或同时届满，视为没有约定。没有约定或约定不明时采用已依法核实的六个月届满日，约定晚于主债务期限时按约定。 | `effectiveGuaranteeEndDay`、`art692_early_or_equal_resets_to_six_months`、`art692_later_agreement_preserved`。输入按日，第 692 条第 3 款的宽限期、历月末日及法定休假日均须先行核定。 |
| 一般保证取对债务人的首次有效起诉或仲裁；连带责任保证取首次有效请求保证人承担责任。记录不明时待核实；若查明截至保证期间届满仍无相应行为，期间要件未满足。 | `art693Timely`、`art693_general_only_uses_debtor_proceedings`、`art693_joint_only_uses_demand`、`art693_first_action_boundary`、`art693_absence_and_unknown`、`art692_art693_period_concrete` |
| 内部分担守恒。两个互补份额以同一分母表示时，精确金额之和等于分担基数。 | `art13_two_shares_conserved` |
| 按第 693 条及时行权后，第 694 条区分时效起算。一般保证取依法核定的拒绝权消灭日或对应解释第 28 条的起算日，连带责任保证取首次有效请求日。 | `art694StartDay`、`art694_general_trigger`、`art694_joint_first_timely_request`、`art694_requires_timely_action` |
| 《担保制度解释》第 18 条的对象是债务人。第三人承担担保责任或赔偿责任后，以实际承担额扣除已追回的款项为剩余追偿额；同一债务仍有债务人自己的有效物保时，可在余额内行使相应物保。 | `art18DebtorRecourse`、`art18_balance_and_security`、`art18_payment_forms_and_guard`、`art694_art18_concrete` |

第 392 条假定担保有效，第 13 条算例中尚无重复受偿。另定分担基数、三方以上的具体比例、撤诉等影响行权效力的情形均需另行认定。第 18 条赔偿责任须已依法承担。第 693、694 条只处理普通起诉、仲裁和请求路径；解释第 27 条公证债权文书直接执行等特别情形另行处理。第 28 条涉及的执行裁定送达、一年期间与可供执行财产及知道或应当知道等起算事实，须由外部查明；本模型限定该日期晚于主债务期限。

## 立法法（2023 年修正）

[查看全部 120 条的法源、规则前提与逐条核验记录](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/legislation-law.md)

国家立法权、法律保留和委托制定行政法规分别见第 10–12 条。第 13–16 条规定授权事项、范围和期限、授权终止、禁止转授权以及暂时调整或停止适用的条件。税收基本制度的例子检验国务院直接行使授权、地域范围、最后一日与另定期限。对第 12 条“等事项”的开放式排除须有法学复核依据。未查明其他除外事项或已查明存在除外事项的，均不能据此确认授权。法律保留事项是否涉及司法制度、期限的历法换算以及改革试点的实际范围由调用者提供。第 61、63、65 条的检验包括施行日期、修改后公布新文本、废止公布的例外和条款项目的编号方式。[2023 年版原文](../corpus/legislation_law.md) · [权限与法律结构](../CnLaw/Semantics/Constitutional/Legislation/Authority.lean)

第 98–104 条分别建模法定位阶、地域内的依法变通、同一机关的新法与特别规定、保护权利利益的溯及例外。第 105–106 条检验无法确定适用时的裁决机关。地方性法规与部门规章冲突须先由国务院提出意见；如认为应适用部门规章，才提请全国人大常委会裁决。查询结果区分事实不足、已知不具备第 105 条条件和已具备法定裁决条件。这些模型核验列明的条款，不推断具体案件中的事实、规范适用范围或冲突是否已成立。[效力与裁决](../CnLaw/Semantics/Constitutional/Legislation/Conflict.lean)

第 18、30 条的联名提案路径分别要求至少 30 名全国人大代表、10 名常委会组成人员。人数达标后仍须决定是否列入议程。第 27、44、52 条的表决以相应机关的全体成员为分母。模型验证过半数的充要条件、无效票数输入和出席者过半但全体未过半的情形。[程序模型](../CnLaw/Semantics/Constitutional/Legislation/Procedure.lean)

[第一至十六条逐条核验](legislation-foundations.md)

第 17–54 条的提案资格、程序先后、审议例外、听取意见、表决公布及法律解释详见[全国人大及其常委会立法程序逐条核验](legislation-npc.md)。

法律配套期限、国务院与地方立法、第 81 条批准和第 93 条规章实施满两年等条件见[第 55–97 条逐款核验](legislation-local.md)。

[第 98–120 条逐条核验：规范适用、备案审查与附则](legislation-review.md)

## 《民法典》第一编总则与继承开始日期

总则编于2020年5月28日通过，2021年1月1日施行。第一至二百零四条进入结构核验，共299款、78项。[总则编原文](../corpus/civil_code_general.md) · [最高人民法院公布的全文](https://www.court.gov.cn/zixun/xiangqing/233181.html)

| 依据 | 可验证规则 |
|---|---|
| 第46条 | 利害关系人可在下落不明满四年时申请宣告死亡。因意外事件下落不明者，满二年即可申请，有关机关证明不可能生存的，申请不受二年限制。 `ordinary_application_iff`、`accident_application_iff` 与 `application_boundaries` 分别检验申请资格、证明例外和期限端点。 |
| 第47条 | 同一人的利害关系人分别申请宣告失踪和宣告死亡，且符合死亡宣告条件时，法院应当宣告死亡。 `competing_applications_iff` 核验竞争申请的触发条件。 |
| 第48条、第1121条第1款、继承编解释（一）第1条 | 生理死亡时继承开始。法院作出死亡宣告时，通常取判决作出之日。因意外事件下落不明宣告死亡的，取意外事件发生之日。 `succession_dates` 和 `accident_date_independent_of_judgment` 连接两编。尚待宣告且无生理死亡事实时，模型不产生继承开始日期。 |

利害关系、下落不明原因、经过的完整法定年数、有关机关的证明及法院有无作出宣告，均由案件证据提供。[模型与定理](../CnLaw/Semantics/CivilCommercial/GeneralProvisions/DeclarationOfDeath.lean) · [继承编原文](../corpus/civil_code_succession.md) · [继承编解释（一）](../corpus/civil_code_succession_interp1.md)

## 《民法典》第四编人格权与肖像许可使用

[人格权编](../corpus/civil_code_personality.md)收录第989—1039条，共51条、73款、30项。依第1022条第1款，许可期限未约定或约定不明确时，双方均可随时解除，同时负有合理提前通知义务。第2款处理期限约定明确的情形。肖像权人有正当理由的可以解除，并应合理提前通知。解除造成对方损失时，除不可归责于肖像权人的事由外，应赔偿损失。

`fixed_term_iff`、`indefinite_either_party` 与 `exercise_requires_both` 区分解除权与通知义务。第2款的末句由 `compensation_iff` 在依法解除固定期限许可的场景内验证，输入包括解除与损失间的因果关系和免责事由。正当理由、提前期限是否合理、损失及归责由个案认定。第1023条的姓名等许可使用与自然人声音保护分别参照肖像许可使用、肖像权保护的有关规定，`distinct_analogies` 区分两种参照范围。[模型与定理](../CnLaw/Semantics/CivilCommercial/PersonalityRights/PortraitLicence.lean)

## 《民法典》第五编婚姻家庭与协议离婚

[婚姻家庭编](../corpus/civil_code_family.md)收录第1040—1118条，共79条、127款、36项。第1076条要求双方自愿，签订载明子女抚养、财产和债务处理等合意的书面协议，共同亲自申请登记。第1077条规定两个相继的三十日期间。收到申请次日起算，第一个期间内任何一方不愿离婚可申请撤回。第一个期间届满次日起，双方可在第二个期间内亲自申请发证，逾期未申请视为撤回。第1078条要求登记机关查明自愿与协议内容后予以登记、发证。

`distinct_windows` 证明两个期间没有交叠，`late_without_joint_filing` 与 `timely_filing_prevents_lapse` 区分逾期未申请与已按时申请、等待审查。`actual_withdrawal_precludes_deemed` 证明已有效撤回的申请在第二个期间届满后仍保持实际撤回这一分类。模型以受理后经过的日序计时，以经核实的法定休假日顺延天数为输入，记录实际有效撤回和双方亲自申请。民政部《婚姻登记工作规范》第50条明确两段期间的起算与末日顺延。无顺延时，第30日仍可撤回，第31日至第60日可共同申请发证。[模型与定理](../CnLaw/Semantics/CivilCommercial/Family/DivorceRegistration.lean) · [民政部规范](https://www.wxbh.gov.cn/doc/2025/05/12/4561089.shtml)

第1099条、第1103条中带项号的连续引文也纳入检查。回归测试逐一核对两条的八处条款引用，并查验第1093、1094条第3项和第1098条第1项在目标正文中的位置。[引用测试](../scripts/test_contract_corpus.py)

## 民法典的编、章、节引用

结构审计按正文印出的层级定位。第 497 条第 1 款第 1 项指向第一编第六章第三节（第 143–157 条），第 1001 条并列指向第一编和第五编。《民法典时间效力规定》第 20 条引“民法典第三编第四章和第五章”，两个目标分别为第 509–534 条和第 535–542 条。清单分别记录七编正文的 15 个目标及五份司法解释的 23 个目标出现次数，逐项附来源款、行号、引用文字和目的条号区间。适用其中哪些条文，还要读引文的限定语（例如第 285 条特指物业服务合同）。[机器生成的逐项记录](https://github.com/lean-cn-law/lean-cn-law/blob/main/reports/civil_structure_refs.json)

## 《民法典》第七编侵权责任与数人侵权

[侵权责任编](../corpus/civil_code_tort.md)收录第1164—1258条，共95条、120款、11项。第1168条的共同实施侵权、造成损害适用连带责任。第1170条要求多人实施危险行为，且其中一人或数人的行为确实致害。可以确定具体侵权人时由侵权人承担责任，不能确定时由行为人承担连带责任。

第1171条与第1172条均涉及分别实施侵权、造成同一损害。各人的侵权行为均足以造成全部损害时，第1171条规定连带责任。属于第1172条的按份责任时，能确定责任大小则各自承担相应责任，难以确定则平均承担。 `independent_sufficiency_controls` 与 `separate_acts_fallback` 核验两条交界。三人平均承担时每人份额为1/3。人数、共同实施、因果关系、行为是否各自充分及相应份额能否确定，均由个案认定。[模型与定理](../CnLaw/Semantics/CivilCommercial/Tort/MultipleTortfeasors.lean)

## 《民法典》七编与附则的全文核验

第一编1—204、第二编205—462、第三编463—988、第四编989—1039、第五编1040—1118、第六编1119—1163、第七编1164—1258，附则1259—1260。 `CnLaw.CivilCode.complete_numbering` 连接八份真实语料的 Lean 骨架，证明首条为1、其后每条递增1，合计1260条。[全编证明](../CnLaw/Semantics/CivilCommercial/CivilCode.lean)

原文以2020年5月28日通过、2021年1月1日起施行的公布本为准，分别与最高人民法院全文及岳阳市政府刊载的主席令第四十五号核对。比较依次保留阿拉伯数字条号、每段正文及各项的换行和标点，仅忽略段内排版空白。两个公布文本与仓库全部1260条产生相同的 SHA-256。测试另扫描正文与项中的每个明确条号，共62次，逐一核对其对应的实际引用。合同编第466、474、475、484、485条分别指向总则第142、137、141、137、141条。全库现有外部目标中已无《民法典》条号。[最高人民法院全文](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [岳阳市政府公布本](https://www.yueyang.gov.cn/web/2570/2611/3940/content_1738813.html) · [全文与引用回归测试](../scripts/test_civil_code_complete.py)

[附则](../corpus/civil_code_supplementary.md)第1259条规定“以上”“以下”“以内”“届满”包括本数，“不满”“超过”“以外”不包括本数。 `exact_endpoint` 验证端点分类，`within_iff`、`exceeds_iff` 用于具体数量区间。第1260条规定法典施行日期与九部法律同时废止。 `repeal_iff`、`nine_distinct_repeals`、`commencement_boundaries` 检验名单与生效日。具体案件的时间效力另按时间效力司法解释处理。[模型与定理](../CnLaw/Semantics/CivilCommercial/CivilCodeSupplement.lean) · [时间效力规定](../corpus/civil_code_time_effect.md)

<!-- phase:v0.3 -->

## 《工资支付暂行规定》第七条，连续休息时哪天发薪

[人社部原文第 2 页](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020220105606656151693.pdf#page=2)（劳部发〔1994〕489号，1994-12-06 公布，1995-01-01 起施行） · [语料](../corpus/wage_payment.md#L27) · [Lean](../CnLaw/Semantics/Social/WagePayment/Payday.lean)

- 第七条前两句。双方约定日是工作日就当日支付（`agreed_workday`）。遇节假日或休息日须提前（`advance`）。`due_iff` 证明，日历经核定且约定日已知时，`dueDate` 返回某日当且仅当该日是正序号工作日、不晚于约定日，且其后直到约定日没有一天未经确认或属于工作日（`Nearest`）。
- 日期用可跨月的连续自然日正序号。外部核实日历来源、适用性和一致性，`isWorkday` 按实际安排标注，调休上班记真，节假日或休息日记假。日历无效或未经核定、约定日缺失或为零、回溯中遇未知日别或找不到工作日均待核（`pending_iff`、`zero_date`、`missing_day`）。仅核应付日，不判断支付频率或是否实际支付。

## 异议登记失效后的确权与第三人受让

`CnLaw/Semantics/CivilCommercial/Property/ObjectionRemedies.lean` 复用 `RegistryProtectionBonaFide`。依据《民法典》第 220 条第二款、第 311 条第一、二款（`corpus/civil_code_property.md`）及[物权编解释（一）](https://www.court.gov.cn/zixun/xiangqing/282101.html)（法释〔2020〕24 号，2021 年 1 月 1 日起施行）。

- 解释第 1–3 条：`expiry_does_not_bar_review` 证明无顺延时逾十五日起诉不恢复登记，但失效本身不妨碍确权审理。`joinder_iff` 仅在当事人已在行政诉讼中申请一并解决且法院一并审理时分流，仅申请不够。假设其他受理条件齐备；`support_route_iff` 仅刻画第 2 条双证明路径，不满足不等于败诉。
- 解释第 14、15、17、20 条：`knowledge_cutoff`、`late_claim_transfer_iff` 在转移登记完成时审查第 15 条第 4、5 项知情及第二款应知证据。真实权利人负非善意举证责任，证据评价外置；同日须区分完成前后。保留原有预告登记、查封、合同等限制。仅标记善意取得后原所有权人对无处分权人的赔偿请求基础，不排除其他请求权，不处理仲裁。

## 三类丧葬补助金的择一领取

[《社会保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)（2018 年 12 月 29 日修正并施行）第 49 条第 2 款对应 `corpus/social_insurance_law.md` 和 `CnLaw.Semantics.FuneralAllowanceChoice`。`article_pinned` 核对款位。对同一死亡事件，调用方须汇总遗属拟兼领的项目，每个险种只记一次。

死亡事实、遗属身份和基本养老、工伤、失业三项资格均由外部核定。任一事实缺失时传入 `none`，返回待核。事实齐备但前提不成立时返回范围外，包括仅具备两项资格的情况。前提成立但尚未选择时也待核（`pending_iff`、`outside_scope`）。

`accept_iff` 与 `reject_iff` 证明单选保留原选项，兼领两项或三项均拒绝。`free_choice` 对任意整数分金额表成立，金额仅供展示。本模型不核定金额，也不处理第 1 款的抚恤金。

## 《工伤保险条例》第41条　下落不明期间的工资和待遇

[国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610) · [第39至41条节录](../corpus/work_injury_regulation_articles_39_41.md) · [WorkInjuryMissing.assess](../CnLaw/Semantics/Social/WorkInjury/Missing.lean)

模型限于国务院令第586号修订文本自2011年1月1日起施行后发生的事故。职工因工外出期间发生事故或者在抢险救灾中下落不明，且查询月仍下落不明时，事故当月计作第1个月。以2026年11月30日为例，11月、12月和次年1月照发工资，2027年2月起停发。此时基金向符合条件的供养亲属按月支付供养亲属抚恤金。某位亲属的资格待核时，仅其抚恤金待核（`wage_window`、`from_fourth_month`、`november_example`）。

第2句以生活有困难为可预支一次性工亡补助金50%的条件。条文未单列预支起月，模型独立标记此项条件，困难事实不明则该项待核，不推断实际支付时间、次数或金额（`hardship_conditions`）。查询月已适用人民法院宣告死亡的，直接转第39条，不叠加下落不明期间的待遇判断（`court_referral_iff`）。不核算第39条待遇或抵扣。

事故情形、事故日期、查询年月或当期状态缺失，日期无效、早于本版范围或查询月早于事故月，均返回待核（`pending_iff`）。已核实不属两类情形或已生还的，退出本模型。事实认定、月内状态变化的处理及供养亲属资格由外部核定。

## 非因本人原因调动后的经济补偿工作年限

[《中华人民共和国劳动合同法实施条例》](../corpus/labor_contract_law_impl.md)第十条（国务院令第535号，2008年9月18日起施行）与[《最高人民法院关于审理劳动争议案件适用法律问题的解释（一）》](../corpus/labor_dispute_interp1.md)第四十六条第一款（法释〔2020〕26号，2021年1月1日起施行）。[Lean 模型](../CnLaw/Semantics/Social/LaborContract/TransferService.lean)限于两条均适用、劳动者非因本人原因被安排至新单位、新单位提出并依法解除或终止且应支付经济补偿的情形。调动认定（含第二款情形）由外部核实。

原单位未付经济补偿时合并两段工龄，已足额支付对应期间补偿时只计新单位工龄（`former_counted_once`）。未付且劳动者请求合并时，法院应予支持（`requested_unpaid_supported`）。仅接受一次调动、两段互不重叠的正整数月。关键事实缺失、部分支付、零月或范围外情形返回 `none`，不推断无权或驳回（`service_none_iff`、`supported_none_iff`）。不处理劳动者依据第三十八条解除、赔偿金、年限折算、封顶或金额。

## 口头变更劳动合同的书面形式异议

[《劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（2012 年修正，2013 年 7 月 1 日起施行）第 35 条第 1 款允许双方协商一致变更约定内容，并要求采用书面形式。`CnLaw/Semantics/Social/LaborContract/Change.lean` 的 `meetsWritingRequirement` 只核对形式，不涉及第 2 款的文本持有。

[《劳动争议解释（一）》](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号，2021 年 1 月 1 日起施行）第 43 条对应 `assess`。双方协商一致口头变更，实际履行超过一个月，内容不违反法律、行政法规且不违背公序良俗时，法院不支持以未采用书面形式为由提出的变更无效主张（`unsupported_iff`）。其他无效理由另行审查。

任一关键事实未核实，模型优先返回待核（`pending_iff`）。事实齐备但要件不全时，仅标记本条未触发（`not_triggered_iff`）。履行期间由外部核定，不按固定天数折算。`job_change_boundary` 证明恰满一个月与此后任意正整数天的处理差异。

## 单方解除劳动合同未事先通知工会的诉前补正

[《劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（2012 年修正，2013 年 7 月 1 日起施行）第 43 条要求用人单位事先将解除理由通知工会。[劳动争议司法解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26 号，2021 年 1 月 1 日起施行）第 47 条规定了赔偿金请求的支持条件与诉前补正例外。

`CnLaw.Semantics.UnionNoticeCure.assess` 限于已建工会、解除符合第 39 条或第 40 条、未依第 43 条事先通知工会且劳动者仅据此请求违法解除赔偿金的情形。第 40 条对劳动者的书面预告或额外支付一个月工资等条件须另行核实。`assessment_iff` 区分前提缺失、明确超出范围与进入时序判断三种情形。

`timing_exception_iff` 和 `timing_support_iff` 比较同一时间轴上首次有效补正与起诉的时点。严格早于起诉才排除仅据该理由的支持，同时、晚于起诉或确认未补正均支持。`timing_pending_iff` 覆盖起诉时点缺失或补正情况不明。同日先后不清用 `Cure.unknown`。补正效力与起诉时点由外部核实，模型不判断解除整体是否合法，也不计算金额。

## 多地劳动争议仲裁由哪一地管辖？

[《劳动争议调解仲裁法》](https://chinajob.mohrss.gov.cn/c/2022-07-15/356212.shtml)第21条（2008-05-01施行）与[《劳动人事争议仲裁办案规则》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html)第8条（人社部令第33号，2017-07-01施行）。输入为同一争议中已按第8条第1款认定并映射到仲裁委的实际工作地和一个单位所在地。单位所在地可取注册、登记地或主要办事机构所在地，未经注册、登记时按出资人、开办单位或主管部门所在地认定。

- `eligible_known` 核验两类地域资格。仅有一个履行地辖区时，双方分别向两地申请，履行地优先（`split_priority`）。没有分别申请时保留两地选择，同一辖区只返回一处。
- 多个履行地辖区时，模型在履行地仲裁委之间比较完整的受理记录，单位所在地仅凭该身份不参与排序（`multi_priority`、`first_accepted_iff`）。比较受理时间，申请顺序不参与计算。最早时间并列、记录为空、混入域外记录、履行地辖区重复或关键事实缺失均待核（`first_pending_iff`、`pending_iff`）。已认定履行地不明确时归单位所在地（`unclear_fallback`）。
- 依法受理后，仅地点改变不改变管辖（`jurisdiction_stable`）。不处理移送、指定管辖或诉讼管辖。[Lean 模型](../CnLaw/Semantics/Procedural/LaborArbitration/Jurisdiction.lean) · [认领 #508](https://github.com/lean-cn-law/lean-cn-law/issues/508)

## 双方不服同一劳动仲裁裁决时的并案与移送

[劳动争议解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号，2021年1月1日施行）[第3、4条](../corpus/labor_dispute_interp1.md#L45-L51)。[CourtVenue](../CnLaw/Semantics/Social/LaborDisputes/CourtVenue.lean) 仅处理双方均可依法起诉且均已起诉的案件。基层法院辖区和仲裁委辖区分别核实。

- `ordinary_venues` 核对单位所在地与单一劳动合同履行地。履行地已认定不明确时，只取单位所在地。法律另有规定、事实未核实或有多个履行地时，本入口不作判断。
- 同一裁决诉至同一有管辖权的法院，应并案审理，双方互为原告、被告，双方请求一并裁决。一方撤诉后继续审理另一方请求（`same_court`、`one_withdraws`）。
- 分别诉至两个有管辖权的法院，后受理的法院应移送给先受理的法院。受理时刻使用同一时间轴。异院时缺失或并列均待核，交换输入顺序不改变结果（`earlier_acceptance`、`time_pending_iff`、`swap`）。混入无管辖权法院或未确认同一裁决时，`none` 不推导驳回。
- `different_stage_priorities` 复用上节的仲裁规则。双方先分别向两地申请仲裁，唯一履行地仲裁委管辖。后续双方分别起诉时，若单位所在地法院先受理，履行地法院应向其移送。

## 劳动能力再次鉴定与复查鉴定的申请期限

[《工伤保险条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610)按国务院令第586号修订，自2011年1月1日起施行。`corpus/work_injury_regulation_articles_26_28.md` 连续节录第26至28条。`CnLaw/Semantics/Social/WorkInjury/Assessment.lean` 以 `provisions_pinned` 核对第26、28条的条号和效力状态。第27条的公正与回避要求不在模型内。

| 申请条件 | 入口 | 定理 |
|---|---|---|
| 第26条。申请鉴定的单位或者个人不服设区的市级劳动能力鉴定委员会的结论，收到之日起15日内可向省、自治区、直辖市劳动能力鉴定委员会申请再次鉴定。省级结论为最终结论。 | `reassess` | `reassess_iff`, `receipt_boundaries`, `reassess_pending_iff` |
| 第28条。自结论作出之日起满一年，工伤职工、其近亲属、所在单位或经办机构认为伤残情况发生变化，可申请复查鉴定。 | `review` | `review_iff`, `decision_boundaries`, `review_pending_iff` |

分别输入截至申请时收到后已过日数和作出后已满日历月数。收到当日为0，第15日仍在期限内。满12个月按满一年处理。日期倒置或无法核实的事实应输入 `none`，仅相关路径待核。模型不计算日历日期、节假日顺延或鉴定结果。`expired_but_reviewable` 与 `acceptance_examples` 核验逾期后仍可复查、11与13个月及迟延收到的情形。

## 关联单位混同用工中的共同支付请求

[最高法劳动争议解释（二）](https://www.court.gov.cn/fabu/xiangqing/472691.html)（法释〔2025〕12号，2025年9月1日施行）[第3条第1款第（二）项及第2款](../corpus/labor_dispute_interp2.md#L15-L21)。[Lean 模型](../CnLaw/Semantics/Social/LaborContract/AffiliatePayment.lean)按同一劳动者、同组单位、同一期间逐项核验给付请求。个案时际适用及用工管理、工时、工作内容、报酬支付、社保缴费等因素的综合认定由外部提供。

- `scope_iff`、`outside_iff` 核对多个关联单位交替或同时用工、未订立书面劳动合同、符合前款第二项用工事实及劳动者请求共同支付等前提。任一前提确定不成立即超出模型范围。
- `support_iff`、`exception_iff`、`pending_iff` 区分支持、但书和未决。前提成立后，依法约定和劳动者同意缺一即可排除但书。两者均成立时仅停止由本款推出支持，不能据此判定全面免责。模型不判定连带责任或内部份额。

## 劳动诉讼中新增请求的处理

[《最高人民法院关于审理劳动争议案件适用法律问题的解释（一）》](https://www.court.gov.cn/zixun/xiangqing/282121.html)第十四条（法释〔2020〕26号，2021 年 1 月 1 日起施行）。`LaborAddedClaim.source` 定位到 `labor_dispute_interp1` 第 14 条第 1 款。

`LaborAddedClaim.assess` 逐项核验法院受理劳动争议案件后当事人增加的诉讼请求。与讼争的劳动争议具有不可分性时，法院应当合并审理（`hear_together_iff`）。属于独立的劳动争议时，法院应当告知当事人向劳动争议仲裁机构申请仲裁（`arbitration_notice_iff`）。关系由外部认定，未明时保留待判断状态（`pending_iff`）。受理前或没有新增请求时不适用本条（`outside_scope_iff`）。

## 企业年金个人缴费的计税基数与当期扣除

[财税〔2013〕103号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5204162/content.html)第七条规定自 2014 年 1 月 1 日起执行。[财税〔2018〕164号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5202364/content.html)第九条第（四）项自 2019 年 1 月 1 日起废止前者第三条第 1、3 项，第一条的缴费规则仍适用。第六条所引《企业年金试行办法》已于 2018 年 2 月 1 日由《企业年金办法》第 32 条废止。模型以已确认符合国家政策的企业年金个人缴费为前提。

| 第一条 | 规则与 [Lean](../CnLaw/Semantics/Economic/Taxation/EnterpriseAnnuityDeduction.lean) 定理 |
|---|---|
| 第 4 项第一段 | 本人上一年度月平均工资按国家统计局规定列入工资总额统计的项目计算。以职工工作地所在设区城市上一年度职工月平均工资的 300% 为上限。模型要求城市均资为正。 `base_uncapped`、`base_capped`、`base_one_fen` |
| 第 2 项 | 当期个人缴费在基数 4% 以内（含等号）的部分暂从当期应纳税所得额中扣除。 `full_iff`、`first_excess_fen` |
| 第 3 项个人部分 | 超额并入当期工资、薪金所得。两部分合计等于实缴额。 `excess`、`wages_positive_iff`、`conserved` |

输入以整分计，输出以 1/25 分计，不推定申报舍入方式。第 4 项第二段的职业年金另有工资口径。单位缴费、代扣申报、领取和实际税款均在范围外。

## 派遣出境工作时，国内工伤保险关系是否中止

[《工伤保险条例》第44条](https://xzfg.moj.gov.cn/front/law/detail?LawID=610)，国务院令第586号于2010年12月20日修订，修订本自2011年1月1日起施行。模型限于已有国内工伤保险关系、被派遣出境工作的职工。

- 确认不在适用范围的单列为范围外。范围待查时，即使已知不能参加当地工伤保险，也须复核。
- 确认适用后，依据前往国家或者地区的法律应当参加当地工伤保险且已参加的，国内关系中止。
- 确认适用后，依法不能参加当地工伤保险的，国内关系不中止，不以查明一般参保义务为前提。
- 其余情形均待复核，包括自愿参保、应当且能够参保但尚未参加等。模型不裁断未履行参保义务时中止从何时发生。

前往地法律、适用协定的豁免和参保事实须按同一期间另行核实。固定这些事实后，改变已满月数（含零个月）不改变结论。

[Lean](../CnLaw/Semantics/Social/WorkInjury/Overseas.lean) · `suspended_iff` · `not_suspended_iff` · `outside_iff` · `review_iff` · `duration_irrelevant`

## 借调期间的工伤保险责任与补偿约定

[《工伤保险条例》第43条第3款](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610)适用2010年修订本，[国务院令第586号](https://www.moj.gov.cn/pub/sfbgw/zcjd/201012/t20101224_389943.html)自2011年1月1日起施行。[第43条节录](../corpus/work_injury_regulation_article_43.md)保留全部四款，模型只取路径 `[3]`。

[Lean 模型](../CnLaw/Semantics/Social/WorkInjury/Secondment.lean)以该版本适用于个案为前提。事故发生在借调期间且属于工伤事故伤害时，由原用人单位承担工伤保险责任，两单位可以约定补偿办法。任一前提已否定，本款不适用。没有前提被否定但仍有事实未明时，暂不判断。后两种结果均不指定责任单位，也不排除其他依据。工伤认定及第16条排除情形由外部核实。

`applies_iff` 同时核对责任主体和原样保留的约定信息。`agreement_independent` 证明无约定、约定借调单位负担费用、其他约定及约定情况未明之间的变化均不影响主体。[法释〔2014〕9号](https://www.court.gov.cn/fabu/xiangqing/6775.html)（2014年9月1日起施行）第3条第1款第（二）、（三）项分别涉及劳务派遣与单位指派。本模型不据此推定借调关系，也不把该条第2款针对第（四）、（五）项的追偿规则用于借调。

## 深圳市员工工资支付条例第十三条 · 离职结清

[深圳市人大常委会公告第二〇五号](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)公布第四次修正，2025 年 10 月 30 日通过，12 月 4 日获批，12 月 5 日公布施行。公报页面日期为 2026 年 1 月 26 日。[第九至十四条节录](../corpus/shenzhen_wage_payment.md)

依第二、三条先核实适用主体和工资性质，排除公务员、参公人员等及依法支付的解除劳动关系一次性补偿费。仅输入依法解除或终止时已核定的单项工资余额（分）。第十四条第二款所列支付周期未满的月度奖、季度奖、年终奖须先依劳动合同、集体合同、依法制定的企业规章制度的顺序核定，均无约定或规定时按实际工作时间折算。

第六、九、十条的按月至少支付一次、约定周期和支付日、年薪制或按考核周期支付时每月按不低于最低工资的标准预付部分工资等义务仍须另核。正周期由外部与一个月比较，不折算为固定天数。不足或恰好一个月，即使缺少约定日，也须自解除或终止之日起三个工作日内一次付清。超过一个月，仅对非加班工资且已核实有效约定日给出当日支付许可。第十一条约定日上限和节假日、休息日提前支付另核，不推算日历，不叠加第十二条延期。未确认适用的合法离职、零余额、长周期加班工资或长周期缺有效约定日返回 `none`，不表示免付。只核验本条，不裁断跨规范适用。

`lumpSum_iff` · `agreedDate_iff` · `unresolved_iff` · `meetsLumpSum_iff` · [Lean](../CnLaw/Semantics/Social/WagePayment/ShenzhenWagePayment.lean)

## 非工伤第三人侵权医疗费的医保先行支付与追偿

依据[《社会保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)第 28、30 条（2018 年 12 月 29 日修正）、[《社会保险基金先行支付暂行办法》](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5192939/content.html)第 2、3、10–12 条（2018 年 12 月 14 日修订），适用自 2026 年 2 月 1 日起施行的[最高法关于基本医疗保险基金先行支付申请条件法律适用问题的批复（法释〔2026〕1号）](https://www.court.gov.cn/zixun/xiangqing/485751.html)。[Lean](../CnLaw/Semantics/Social/MedicalInsurance/Advance.lean) · [#649](https://github.com/lean-cn-law/lean-cn-law/issues/649)

同一笔费用首次先付前，范围事实须已核实。参加基本医保的职工或居民因第三人侵权伤病，费用符合第 28 条，排除工伤、应由工伤保险基金或公共卫生负担、境外就医。第三人依法应负担部分不纳入普通医保支付，超过其责任部分另按国家规定处理。返回零仅表示本路径无须先付。

不支付包括全部拒付。无法确定第三人是独立事由，两者均不能由资料缺失推定。部分支付时仅单列已核实符合不支付条件的未付部分。手续齐备指参保地经办机构已收到个人书面申请、伤病原因及不支付或无法确定第三人的情况告知、原始票据等证据，且依法审核通过。经办机构应保留证据并要求申请人在先付凭据上签字确认。结算时个人已自行支付不影响申请权。统筹地区核定的相应金额按分输入，可以为零。范围内负担或支付事实待核时暂不给出金额。不支付或无法确定第三人时，若手续未齐、未付余额记为零、核定额缺失或超过未付额，也暂不给出金额。

基金实付后有权追偿。先核对个人后来是否已从侵权第三人处获得相应赔偿。已获赔的，依办法第 11 条由个人主动退还核实应退部分，经办机构不再向第三人追偿，退还不以有关部门定责为前提。未获赔的，依第 12 条，有关部门尚未定责时暂不列具体追偿额，定责后经办机构应要求第三人按责任偿还相应部分，逾期不还应依法起诉。模型仅判断首次分流，尚无清偿或退还。分摊不清、实付超核定或相应份额超实付均待核。

## 企业破产法第十八条的两项期限与担保请求

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年通过，2007 年 6 月 1 日起施行）第十八条两款。[Lean](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Contracts.lean) 的 `outside_iff` 排除未受理、受理前尚未成立、任一方已履行完毕或须特别处理的情形。[施行时未审结案件规定](https://www.court.gov.cn/zixun/xiangqing/1171.html)第二条另定起算点。[破产法规定（二）](https://www.court.gov.cn/zixun/xiangqing/5681.html)第 34 条（2020 年修正本该条未变）将约定所有权保留、所有权尚未依法转移时一方破产的买卖合同纳入双方均未履行完毕的范围。合同归类、第 26、69 条许可与报告事项另核。

- 第一款。以受理日为第 0 日，输入核定的二个月期末日序，零值报错。答复期从收到有效催告起算 30 日，另加已核定的顺延天数。按每日截止后观察，截止前及截止时的行为均计入。分别记录首次有效决定通知与首次有效答复，同一行为兼具两种效力时两处均记。空值表示确认没有该行为，事实不明时不运行。`lapse_iff` 和 `lapse_persists` 刻画任一期满未及时行动及其持续效力。`first_expiry` 证明持续沉默取两期较早者，无催告只看通知期。`express_termination_iff` 单列明示解除。
- 第二款。`timely_performance` 和 `security_iff` 区分继续履行及经要求不提供担保的拟制解除。担保状态按观察时点核定，尚待处理不推定为不提供，不另设担保期限。只核验本条效果，不评价损害赔偿或认定立法缺陷。

## 保理回款的分配（《民法典》第766、767条）

[民法典合同编](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020年5月28日通过，2021年1月1日起施行）对应 `corpus/civil_code_contracts.md`。第766条允许保理人向债权人主张返还融资款本息或回购，也允许向债务人主张债权。第767条要求向债务人主张。这里只计算后一条路径上的实际回款。

限单一真实应收账款、已向债务人主张且只从债务人取得回款，排除已回购、重复受偿和多重转让。有追索权保理人一并起诉债权人与债务人本身不排除适用。未确认任一前提或约定不明时返回 `none`。本息及相关费用已核定，均以分计。保留额只表示扣除本次法定应返还额后的余额，不判断其他请求权或不足额追偿。

| 核验内容 | 定理 |
| --- | --- |
| 语料款位、拒绝及接受条件 | `source_exists`, `rejected_iff`, `accepted_iff` |
| 有追索时返还实收超过本息与相关费用之和的正差，无追索时无需返还。保留额加返还额等于实收 | `recourse_split`, `nonrecourse_split`, `conservation` |
| 正返还及两种返还额不同的充要条件、未超基准、零回款、超一分 | `refund_positive_iff`, `refunds_differ_iff`, `at_or_below`, `zero_collection`, `one_fen_over` |

[担保制度解释第66条](https://www.court.gov.cn/zixun/xiangqing/282721.html)涉及顺位、诉讼受理及返还本息或回购后的履行，均在模型外。[时间效力规定第12条](https://www.court.gov.cn/zixun/xiangqing/282051.html)明确民法典施行前订立的保理合同发生争议也适用合同编第十六章。模型不自行判定个案时际适用。 [FactoringSurplus](../CnLaw/Semantics/CivilCommercial/Contracts/FactoringSurplus.lean)

## 破产受理时的到期日与计息终点

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年通过，依第 136 条自 2007 年 6 月 1 日起施行）第 44 条以受理时享有债权为程序起点。第 46 条第 1 款处理未到期债权，第 2 款规定附息债权自受理时起停息。两款分别作用于到期日和利息，即使债权已经到期，也要单独核对有效计息期间。

`CnLaw/Semantics/CivilCommercial/Bankruptcy/Interest.lean` 仅处理受理日前成立、受理时仍存续的无担保普通附息金钱债权。债权性质、正数本金和固定日息（分）、有效计息区间均由外部核定。排除第 42 条共益债务、受理后新融资和附条件债权（第 47 条允许申报）。[破产法司法解释（三）](https://fgw.sh.gov.cn/cmsres/24/24aa466173944f66a9b829b0de22caf2/6d67f5b5c1022694ddb3a54c3a0a1fa7.pdf)（2020 年修正）第 2 条处理符合条件的继续营业借款的清偿顺位，第 3 条规定受理后产生的该条所列滞纳金作为破产债权申报时不予确认，两者均不纳入本模型。`no_valuation_iff` 和 `excluded` 界定范围外、日期倒置、金额不合要求或受理前观察等输入，返回 `none` 不代表债权不存在。

`maturity` 保留已到期和当日到期的日期，提前其余到期日。按整日、左闭右开计算，`valuation` 的天数为 `max(0, min(stop, accepted) − first)`，其中 stop 为独立核定的计息终点。空区间或尚未起息时仅计本金（`principal_only`）。`day_increment` 逐日核验截断，`delay_invariant` 证明受理后观察日任意推迟均不改变本息。若受理日自身推迟一天，原受理日落在有效区间且两次均符合条件，则恰多计一天（`acceptance_shift`）。

## 公诉案件和解的两类准入与前史排除

[刑事诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日修正施行）第 288–290 条与[最高法刑诉解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，2021 年 3 月 1 日施行）第 587、590 条。[Lean 模型](../CnLaw/Semantics/Procedural/CriminalProcedure/Reconciliation.lean)限当事人本人参与、事实已核定的公诉案件。

- `eligibility_iff` 要求真诚悔罪、通过赔偿损失或赔礼道歉等获得被害人谅解、被害人自愿和解。可能判处的刑罚由外部评估，较轻、较重刑罚单列。因民间纠纷引起且涉嫌刑法分则第四或第五章犯罪的，界限为三年有期徒刑。非渎职过失犯罪的界限为七年。两项均含本数，可以重叠（`intentional_limit`、`negligent_limit`）。
- `recent_blocks`、`prepend_iff` 检查完整前史。参照[人民检察院刑事诉讼规则](https://www.spp.gov.cn/spp/xwfbh/wsfbh/201912/t20191230_451490.shtml)（2019 年 12 月 30 日施行）第 492 条第三、四款，从本次犯罪回看，故意犯罪无论是否已追究均计入。间隔由外部按日历月向上取整，恰五年计 60，超过一日即跨界。空表表示核实无前史。检察环节另以该条第二款所列明确谅解、双方自愿合法、特定或直接被害人、事实清楚且证据确实充分等条件已核实为前提。
- `court_duties` 区分事实清楚、证据充分时法院应告知可以自行和解与依申请可以主持协商。第 289 条下双方和解时，办案机关应听取当事人和其他有关人员意见、审查自愿性与合法性。按解释第 591 条及检察规则第 498 条，在相应阶段其他条件已满足且尚未制书时，审查通过才应主持制作协议书（`review_before_drafting`、`draft_iff`）。第 590 条另处理公安机关、检察院主持制作的协议书。提出异议时法院应审查，自愿且合法则确认，无需重制。否则认定无效，双方重新和解后法院应主持制作新协议书（`review_trigger`、`review_results`）。
- `discretion_iff` 仅核验第 290 条的不起诉选项。有效协议之外，还须犯罪情节轻微且无需判刑。未模拟实际决定、从宽建议、法院量刑、代为和解或协议履行。

## 全国社保基金境内委托投资的退任与交接

[《全国社会保障基金境内投资管理办法》](https://tfs.mof.gov.cn/caizhengbuling/202612/t20261207_4006050.htm)（财政部、人力资源社会保障部令第117号，令文落款2026年11月27日，财政部网站2026年12月7日发布）第2、59条。仅处理全国社会保障基金理事会境内委托投资的一次交接。输入为已校验的 YYYYMMDD 日期。2027年1月1日前返回 `none`，当日起适用本版，第12号令同时废止。模型不回推旧规。

- 第28、35条分别列出六项、五项事由。两类机构均看是否丧失相应资格（第25、33条）、是否发生各第2项所列机构变故、财政部或人力资源社会保障部或相关金融监管机构是否有充分理由认为不能继续履行相应职责，以及法律、行政法规、部门规章或相应合同规定的其他情形。违反第13条，经责令限期改正而逾期不改正的，按第52条单列为应退事由。各项均输入已核事实。
- 两条第（三）项分别构成独立事由。第28条要求社保基金会有充分理由认为更换投资管理人符合基金利益，第35条要求社保基金会有充分理由认为托管人应当退任。仅管理人另有托管人提议路径，须有充分理由认为更换符合基金利益并征得社保基金会同意。`consent_changes_iff` 证明同意改变应退判断的充要条件。
- 第29、36条。模型将应退事由成立或另已进入更换、退任程序作为交接起点。第57条重大损失等要件经核实后按规定和合同更换或退任，不一概计作应退。社保基金会应尽快聘任继任者，未确定时聘任及备案均待办。仅计算本次聘任向财政部、人力资源社会保障部和全部相关金融监管机构的备案，遗漏任一方即未齐。未设固定天数，不判断逾期或第12条其他备案。
- [Lean](../CnLaw/Semantics/Social/SocialInsurance/NssfHandover.lean) 的 `transition` 和 `filing_pending_iff` 分别核验原任退任节点和备案。节点仅表示满足条文时序条件，不证明实际履职无间断。

## 买受人破产时的在途取回与继续交付

[《企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年通过，2007 年 6 月 1 日施行）第三十九条与[最高法破产法规定（二）](https://www.court.gov.cn/fabu/xiangqing/282631.html)（法释〔2013〕22号，依法释〔2020〕18号修正，修正版自 2021 年 1 月 1 日施行）第三十九条两款。`CnLaw.Semantics.Bankruptcy.Transit` 在 `BankruptcyTransit.lean` 中以 `sources` 核验三处款级定位。

- `outside_iff` 固定受理时点。未向债务人买受人发运、已收货或已付金额达到总价（含零价或超付），均不适用本条。`transit_iff` 判断仍在途时可否取回。
- `allow_iff`、`refuse_iff` 和 `no_application_iff` 区分到货后准许、拒绝及尚无请求。通知承运人、实际占有人等主张取回未果，或到货前已向管理人主张，任一路径均及时。两者可并存。到货后还须向管理人提出请求。
- `deliver_iff` 和 `one_fen_switch` 采用联读假设。已付金额冲抵总价，管理人补款达到余额且请求交付时，但书优先。付足但未请求时只输出原有资格或时点判断。条文未逐项规定抵扣计算和竞合顺序。`carrier_example` 以 10 万元、已付 9 万元、补款 1 万元验证切换。

仅输入已查明的事实，通知效力及其他等效方式由外部认定。排除取回已完成、所有权保留（规定二第三十四至三十八条）、破产法第三十八条等其他依据及独立抗辩。

## 有限责任公司设立时的出资缺口

[《公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023年修订，2024年7月1日起施行）第四十七至五十条。以本版适用且已核对出资特别规定为前提。同一出资项目只选一个分支。按章程设立时应实际缴纳的部分扣除实缴额。已实际出资的非货币财产，只有实际价额显著低于认缴额才计入差额。价额较低但显著性待认定时暂不输出金额，不设百分比。排除未届期认缴、设立后增资及转股责任。

[《民法典》](https://www.moj.gov.cn/pub/sfbgw/zwgkztzl/2025nianzhuanti/2025mfdxcy/)（2021年1月1日起施行）第五百二十条第一款。对同一缺口本金，各方已核实的每笔清偿只录入一次，单位为分。不处理赔偿、其他消灭事由及内部追偿。一人公司无其他设立股东，连带额度为零不免除本人出资义务。

[Lean](../CnLaw/Semantics/CivilCommercial/Company/Formation.lean) · `CnLaw.Semantics.CompanyFormation`

- 条款定位 — `sources`
- 缺口 — `charter_positive` · `property_positive` · `pending_iff` · `excluded`
- 设立股东与后入者 — `joint_iff` · `no_partner` · `later_invariant`
- 清偿 — `credit_exact` · `shared_balance` · `formation_example`

## 强制医疗的决定条件与解除审批

[刑事诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日第三次修正并施行）第 302–306 条与[最高人民法院刑诉法解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，2021 年 3 月 1 日起施行）。`CnLaw/Semantics/Procedural/CriminalProcedure/CompulsoryMedical.lean` 核验两者共同适用时的单案规则。事实由外部认定，分别记录成立、否定和未定。

- 第 302 条和解释第 630 条。`statutory` 要求实施暴力行为，危害公共安全或严重危害公民人身安全，经法定程序鉴定依法不负刑事责任的精神病人还有继续危害社会的可能。`eligible_iff` 另要求社会危害性达到犯罪程度。`personal_danger_boundary` 证明在人身安全分支满足且其余前提齐备时，结果取决于未来危险和犯罪程度的三值合取。
- 第 303–305 条和解释第 637–639 条。法院决定强制医疗。解释第 638 条规定，一审审理刑事案件时发现被告人可能符合条件，应依法进行法医精神病鉴定。经鉴定属于依法不负刑事责任的精神病人，应适用强制医疗程序审理。此时仍须审查其他条件才能决定强制医疗。受理申请后应组成合议庭，审理时应通知法定代理人到场，未委托诉讼代理人时还须通知法律援助机构指派律师（`hearingNotices`）。`deadline_iff` 证明法院经审理认定被申请人或被告人符合全部条件时，须在一个月以内作出强制医疗决定。`none` 仅表示未导出这项义务。期限按月表示，起算、顺延、移送、临时保护性约束、二审发回及向上一级法院申请复议均不计算。
- 第 306 条和解释第 645–647 条。执行期间机构应定期诊断评估。`report_iff` 要求人身危险性和继续强制医疗的必要性均已否定，机构才须及时提出解除意见并报原决定法院批准。本人、近亲属可独立向该院申请。法院另行审查，`release_iff` 只判断机构收到本案原决定法院解除决定书当日的执行义务。法院身份按外部核实的机构标识比对。再次申请的受理、报告调取与法院审查期限不在模型内。

## 分期履行的申请执行时效与逾期异议

[民事诉讼法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)（2023 年修正，2024-01-01 施行）第 250 条第 1、2 款与[民诉法解释](https://www.court.gov.cn/zixun/xiangqing/353651.html)（2022 年修正，2022-04-10 施行）第 481 条。限同一生效文书、给付义务均已到期、其他受理条件齐备的首次申请，无时效中止、中断。排除不作为义务、和解后恢复执行、继续执行及再次申请等情形（参见解释第 466、515、517、518 条）。

[Lean 模型](../CnLaw/Semantics/Procedural/CivilProcedure/EnforcementLimitation.lean)用自 1970-01-01 起的公历日序。未定履行期间取生效日，单期取履行期间最后一日，分期取最后一期届满日。输入各期届满日的顺序不限。由最大值刻画（`anchor_le_iff`）证明任意位置增删较早日期均不改两年截止日（`earlier_dates`、`earlier_head`）。按第 85 条和解释第 125 条，起算当日不计入。参照民法典第 201–203 条取两年后的对应日，无对应日取月末。外部核定休假日等调整后的末日、考虑交邮规则的申请日及末日是否已过截止时点。提前至名义末日前的调整、缺日历依据、起算日前申请或末日缺时点依据，均不判定是否逾期。恰在截止时点仍及时。

例如首期 2024-01-12、末期 2026-01-12 届满，假设无顺延，2027-01-12 申请仍及时，2028-01-12 为末日。2028-01-13 申请逾期仍应受理。未提异议或异议被驳回，均不依此裁定不予执行。待审时保留结论。只有被执行人提出时效异议且法院审查成立、与逾期判断相符时，模型才输出裁定不予执行（`after_deadline`、`refusal_iff`）。若审查成立与计算冲突或缺少逾期依据，留待核对。依第 481 条第 2 款，全部或部分履行后仅以不知道时效届满请求执行回转，不予支持，其他理由未评价。本项为规则核验。

## 责任保险的直付请求与第三者直索

[《中华人民共和国保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015 年 4 月 24 日第三次修正）第十八条第四款、第六十五条第一至四款与[最高人民法院保险法解释（四）](https://www.court.gov.cn/zixun/xiangqing/110571.html)第十四、十五条。解释自 2018 年 9 月 1 日施行，[修正决定第二十项](https://www.court.gov.cn/fabu/xiangqing/282631.html)自 2021 年 1 月 1 日施行，仅改引言和第二条。本专题限适用修正文本的案件，排除第二十一条所列施行前已终审的再审情形。

`CnLaw/Semantics/CivilCommercial/Insurance/LiabilityInsurance.lean` 以分计。外部先确认普通责任保险、单一第三者受损、责任已确定、风险在承保范围、保险人尚未赔付。排除交强险、免赔和其他给付调整。依合同约定，给付为责任额与限额的较小值。第一款依法律或约定直接赔付的许可另行判断。

- `outside_iff` 将零责任、零限额及已有赔偿（含部分赔偿）送回另行核查。`unpaid_bar` 独立于诉讼，检验第三款对未赔时向被保险人支付任何正额保险金的禁止。未命中该条件不表示准许付款。
- `duty_iff`、`request_redirects` 核验第二款的请求直付义务。`mayFindDelay_iff` 区分零付款与不履行，以第三者起诉时的请求状态和两种被告组合检验第十五条。`discretion`、`claim_iff`、`unresolved_iff` 区分可认定与已认定。仅模拟该认定路径，未决保留其他依据。
- `claim_bounds`、`full_claim_iff`、`one_fen_short` 证明直索额为正、不超过两项上限，在第十五条条件满足且法院据此认定怠于请求后，限额覆盖责任时可全额直索，少一分即不能全额直索。责任 800 万分、限额 500 万分时，认定怠于请求后直索 500 万分。本项为规则核验。

## 社会保险法第 62 条的暂定应缴额与补报结算

[入库条文](../corpus/social_insurance_law.md)与[市场监管总局公布文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)核对一致，采用 2018 年 12 月 29 日修正生效版本。[Lean 模型](../CnLaw/Semantics/Social/SocialInsurance/Assessment.lean)以同一用人单位、同一缴费期为限（`source_valid`）。

- 前段要求用人单位未按规定申报应缴社会保险费数额。单凭欠缴不能推定漏报。尚未补办时，上月缴费额为 p 分，暂定应缴额为 11p 个十分之一分，保留精度，不指定舍入方式（`provisional_exact`、`zero_and_one_fen`）。
- 后段要求缴费单位补办申报后由社会保险费征收机构按照规定结算。模型比较本期实缴与核定应缴，实缴加应补等于核定应缴加多缴，两个差额不能同时为正。多缴只标记可供核对的退还或抵扣方向，具体处理依据另核（`settlement_exact`、`settlement_balance`、`settlement_boundaries`、`overpaid_500_yuan`）。
- 确认未触发漏报条件则不适用。触发事实、补办状态或当前阶段所需金额未知则待核。没有上月记录不能填零，补报结算无需重建暂定额（`outside_iff`、`review_iff`）。

## 养老保险公司季度投资集中度与报告

[《养老保险公司监督管理暂行办法》](https://app.www.gov.cn/govdata/gov/202312/16/510314/article.html)（金规〔2023〕13号，第51条规定自2023年11月25日印发之日起施行）。[PensionConcentration](../CnLaw/Semantics/Social/Pension/Concentration.lean) 假设已按第2条核定公司和受托管理的养老基金。第53条规定养老金管理公司参照适用，第52条三年过渡仅涉及业务范围变更。

- 第40条第2款第1、2项。输入两个经核实、完整去重的季末持仓清单，金额为分。共同投资范围、统一资产标识及法人归属由外部核定。按固定收益类、权益类、不动产类或其他金融资产中的单一资产汇总账面余额，另按单一法人主体（交易对手）汇总余额。两项可独立查询，空匹配计零。两分子各乘100，分母同为上季末两类资金总资产之和，合计为零时返回 `none`。见 `across_funds`、`same_entity_other_asset`、`same_asset_other_entity`、`exact_percentages`、`unavailable_iff`、`current_total_irrelevant`。不判断第1款另引的监管限额。
- 第47条。已向国务院保险监督管理机构及其派出机构报告第40条指标时，分别输入季末后工作日序号。任一为零不判定，两者均在1至10内才及时。日历、未报情形与第46条重大事项报告另查。见 `invalid_day_iff`、`timely_iff`、`late_iff`、`quarter_example`。

## 养老保险公司的独立董事席位

[《养老保险公司监督管理暂行办法》](https://app.www.gov.cn/govdata/gov/202312/16/510314/article.html)（金规〔2023〕13号，2023年11月25日印发，依第51条当日施行）第15条第1、2款。限第2条所指养老保险公司，不展开第53条的参照适用。第52条的三年期限针对业务范围变更。这里只核验席位比例，不判断独立资格、履职或报告义务。

[Lean 模型](../CnLaw/Semantics/Social/Pension/InsurerBoard.lean)以全体董事人数 n 为分母，零人返回 none。输入须列全已认定的控股股东，空表表示确认没有。出资额相对总资本、持股数相对总股数分别用分母为正、分子不超过分母的精确份额表示。任一项的分子加倍后严格大于分母即越线。控股股东为保险集团（控股）公司或保险公司时，养老保险公司可不受第二款比例限制。模型按外部确认的例外适用情况排除该股东的触发作用，保留第一款下限。

若存在越线且未适用例外的控股股东，独立董事人数 k 须满足 2k ≥ n，否则只需满足 3k ≥ n。对应下限为 (n + 1) 除以 2 或 (n + 2) 除以 3 取整数商。`heightened_iff`、`threshold_iff` 和 `feasible` 分别核验触发条件、下限的充要性和席位可行性。

## 合并、分立前发生的劳动争议由谁参加诉讼

[最高人民法院关于审理劳动争议案件适用法律问题的解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号，2021年1月1日起施行）[第26条两款](../corpus/labor_dispute_interp1.md#L151-L153)。[解释（二）第21条](https://www.court.gov.cn/fabu/xiangqing/472691.html)自2025年9月1日起废止解释（一）第32条第1款，并规定冲突时以解释（二）为准。未见其改变第26条的列明规则。

[Lean 模型](../CnLaw/Semantics/Social/LaborDisputes/Parties.lean)以争议发生时间为准。第1款规定，合并前的争议列合并后的单位，分立前的争议列分立后的实际用人单位。第2款未重述时间条件，本专题仅在分立前争议中核验该款。具体承受劳动权利义务的单位不明确时，分立后的单位全部列入。

调用者须核定版本适用、单位身份和完整名单。分立名单至少含两个不同单位且无重复。`division_membership` 逐一刻画任意单位是否列入，`result_shape` 证明有结果时名单非空、无重复，且仅在第2款分支有多个单位。`none_iff` 覆盖争议发生于变动时或之后、先后不明、分立事实认定待核及实际用人单位不在名单内的情形。无结果不表示无人可诉。

## 新设单位住房公积金登记与开户

[《住房公积金管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=1822)第 2 条、第 13 条第 2 款、第 14 条第 1 款、第 39 条。[国务院令第 844 号](https://nkj.moa.gov.cn/zcjd/202608/t20260821_6486871.htm)于 2026 年 8 月 10 日公布第三次修订，9 月 20 日起施行，原第 37 条改为第 39 条并调整罚额。[Lean 模块](../CnLaw/Semantics/Social/HousingProvidentFund/Opening.lean)仅核验全程适用该版的新设单位及其在职职工。

- 设立日为 0，按已核实的日序比较，假定无末日调整。未登记时只查 30 日登记期，实际登记日即使迟于第 30 日，仍从该日另算 20 日。见 `registration_window`、`opening_window`、`day30_example`。
- 每人限一个账户。已有账户、已办理（含补办）或未来登记日期均不输出开户阶段（`inactive`）。`none` 输出不能据以认定免责。第 14 条第 2 款的组织变动、第 15 条录用与离职、第 40 条欠缴少缴、第 49 条自愿缴存另行处理。
- 仅输入事实已查明的当前未办事项。责令输入为空表示确认未责令，非空须核实管理中心、单位和有关职工身份。模型拒绝错项、原期限内生效、尚未生效或末日早于生效日的记录（`invalid_order_iff`）。责令末日仍可办理，次日仍未办才越过门槛（`under_order_iff`、`order_boundary`、`fine_iff`）。
- `registration_fine_iff`、`opening_fine_iff` 分别核验同一事项及通常罚款闭区间 [5,000,000, 30,000,000] 分。既往迟办责任、行政处罚程序、不予或减轻处罚及个案定额留待另审。本项不登记缺陷。

## 广东生育医疗费用零星报销的申请地

[《广东省职工生育保险经办规程》](https://www.gdwc.gov.cn/zjwcybj/gkmlpt/content/1/1923/post_1923298.html)（[粤医保规〔2024〕5号政策解读](https://www.gdwc.gov.cn/zfxxgk/zjswcsylbzj/content/post_1923300.html)）第13至16、33条。[Lean 模型](../CnLaw/Semantics/Social/MaternityInsurance/GuangdongVenue.lean)只处理已核实享受待遇的参保人本人的单笔生育医疗费用。未就业配偶按第17条另查市级规定，境外人员、新规定和动态服务清单另核（第30至32条）。

- 分娩、终止妊娠或施行计划生育手术住院期间，因诊治妊娠合并症、并发症需要，按规定转至省内其他医保定点机构的，按规定由经办机构与医疗机构结算。第13条本身不证明已直结。
- 省内异地按规定在已开通相应生育医疗费用直结服务的医保定点机构就医，可以直结。跨省直结依国家规定。统筹区内凭医保电子凭证、有效身份证件或社会保障卡按规定在提供生育或计划生育服务的定点机构就医，个人凭票据结清自付部分，基金支付部分按规定直结。
- 仅在确认不能直结时，向上述事件发生时的参保地经办机构申请。已直结、仅待结算或情况不明均不返回申请地。申请不保证审核通过或拨付（第20条）。

另据[《广东省职工生育保险规定》](https://www.hengqin.gov.cn/lab/flfg/szfgz/content/post_3509368.html)（2022年修订）第20、21、26条，职工适用的省内异地备案等条件纳入 `compliant`，申请报销前个人先付已另核。一次性生育医疗费用补贴和市级支付标准不在本模型范围内。

第33条规定自2024年7月1日起实施，有效期3年，原试行规程（粤医保规〔2022〕4号）同时废止。模型仅在事件日和申请日均落在本版有效期内时给出申请地。独立的 `timely` 从事件次日起算，按公历比较至三年后对应日（含），仅比较合法日期。无对应日时以该月末为界，这是计算假设，未处理顺延。例：2024年8月15日分娩，2027年8月15日仍在名义窗口内，但已超出本版，须另核衔接规则。`venue_iff` 证明本版内的完整条件，`transfer_invariant` 证明转保不影响结果。

## 行政复议中单一罚款的变更与驳回请求

[《中华人民共和国行政复议法》](https://wb.flk.npc.gov.cn/flfg/PDF/5c541dd08bec4b6c9d24896f4a54f79e.pdf)（2023 年修订，2024 年 1 月 1 日施行）第六十三条第一款第一、二项均要求事实清楚、证据确凿、程序合法。第一项还要求适用依据正确但内容不适当，第二项要求未正确适用依据。第三项单独判断原属事实不清、证据不足且复议机关已查清事实和证据。[《中华人民共和国行政复议法实施条例》](https://hca.miit.gov.cn/zwgk/zcwj/flfg/art/2026/art_d9e594ea42ec4281aff00e309b40618b.html)（国务院令第 836 号）第五十五、五十六条所涉不适当和适用错误由外部认定，排除第五十七条依据本身不合法的情形。

依条例第七十七条，限已确认自 2026 年 7 月 1 日起适用新版的案件。仅比较两个正整数分金额，其他法律效果不变，已排除其他处理事由。依法律第六十三条第二款、条例第六十一条第一款第三项和第二款，依法应变更且增额时，无第三人相反请求须驳回复议请求，有相反请求才可按独立核定额增额。减额不受此限。相反请求资格和实体金额由外部核定。缺变更事由、日期过早、零额或同额均无模型结论。 [Lean](../CnLaw/Semantics/Administrative/Reconsideration/Fine.lean) · `ground_iff` · `dismiss_iff` · `vary_iff` · `exception_effect_iff`

## 社会保险基金监督举报的受理、移送与告知

[《社会保险基金监督举报工作管理办法》](https://app.www.gov.cn/govdata/gov/202304/27/500241/article.html)（人力资源社会保障部令第49号，2023年1月17日公布，第41条规定自2023年5月1日起施行，原第11号令同时废止）。[FundReportIntake](../CnLaw/Semantics/Social/SocialInsurance/FundReportIntake.lean) 仅核验该版本的受理阶段规则，不作漏洞认定。

- 第2、7至11条。先排除另循法定途径、其他部门职责等第11条情形。按人社部门管理的基金、涉嫌行为和主体核定范围。参保单位、个人或中介，服务机构，经办机构，直接相关单位四组分别对应第7至10条（后三组含工作人员）。每组含兜底项，项号从零编码，命中一项即可。事实待核时不填范围外。
- 第20条。属地、层级、主管关系和必要时上级是否行使受理权由外部核定。交办、督办不自动视为上级受理。同级都有管辖权时取最先受理方（`peer_first`）。发生争议起5个工作日内协商，协商不成报请共同上一级，自其收到之日起另计5个工作日指定管辖（`dispute_late_iff`）。范围内管辖未决时暂缓输出最终分流。
- 第21条。接收后5个工作日内审查。范围外、对象无法确定、无有效线索、已办结同一事项再次举报无新有效线索均触发不予受理。未办结重复举报不触发最后一项，第23条合并办理另论。范围内无管辖权触发移送，两款同时命中时 `overlap_iff` 保留交叉供复核。前两款均不适用时，自接收日起受理（`accepted_iff`）。依第17条第4款，内容不详的实名举报须及时联系举报人补充材料。模型使用履行相关联系义务后核定的事实，不从材料暂缺推定无有效线索，也不因补充材料重算期限。
- 第15、21、22条。现场核有效证件原件，电话、传真、来信、网络等核复印件，均须真实有效联系方式，不符合的视为匿名。移送去向告知实名举报人。受理或不予受理决定须在接收起10个工作日内以纸质通知、电子邮件、短信等形式告知有告知要求的实名举报人（`overdue_iff`）。该期限不套用于去向告知。日期与各起点的工作日计数由外部核定，当日记零，只核验已发生行为的期限，不判断送达证据。

## 股东会决议的瑕疵、撤销期限和裁判效果

[公司法](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，2024 年 7 月 1 日起施行）第 25–28 条。[ResolutionRemedies](../CnLaw/Semantics/CivilCommercial/Company/ResolutionRemedies.lean) 限依法须开会并表决的股东会。股东资格、通知、章程、人数与表决权门槛、瑕疵程度等事实由外部核定。

- 第 25、27 条分别检查内容违反法律或行政法规，以及未开会、未表决、出席或同意未达法定或章程门槛（`article25_independent`、`unformed_iff`）。与撤销事由并列检查，重叠时留待复核。
- 第 26 条第 1 款。召集程序或表决方式违反法律、行政法规或章程时，仅有轻微瑕疵且未实质影响决议的例外不能排除内容违反章程的独立事由（`procedural_exception`）。已获通知者自决议作出起算 60 日（`notified_cutoff`）。
- 第 2 款。未获通知者从知道或应当知道之日起算 60 日，另受自决议作出起一年的限制（`omitted_iff`、`annual_cutoff`）。以连续日序计算，起算日记零。六十日届满的顺延日数及一年实际届满日由外部按日历核定。日期倒置报错。知悉证据不足且未过年度上限时待核，过上限则已逾期（`invalid_dates`、`missing_knowledge`）。
- 第 28 条两款。以法院已宣告无效、撤销或确认不成立为前提，公司应申请撤销据该决议办理的登记，据该决议与善意相对人形成的民事法律关系不受影响（`cancellation_iff`、`protection_iff`）。未命中保护条件不能反推关系无效。模型不预测裁判。

## 公司法第188、189条的股东代表诉讼

[公司法](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，第266条规定自 2024 年 7 月 1 日起施行）与 [DerivativeSuit.lean](../CnLaw/Semantics/CivilCommercial/Company/DerivativeSuit.lean) 对照如下。

- 第188条及第189条第1、4款。董监高履职违反法律、行政法规或章程并因此造成公司损失（`liability_iff`）。针对董事或高管向监事会请求，针对监事向董事会请求。全资子公司受损时用母公司股东资格和子公司机关（`routes`、`parent_cannot_receive`）。
- 有限责任公司股东无持股比例和期间门槛。股份有限公司按单独或去重合计的连续持股量，要求连续至少 180 日且股数乘 100 不小于总股数，排除零值和超额（`llc_request`、`stock_iff`、`exact_percent`、`one_share_short`）。
- 第189条第2、4款。通常路径分别核验同一组股东请求时与起诉时的资格，假定公司类型不变。适格机关收到书面请求后拒诉或满 30 日未诉均可触发。紧急且迟延将致难以弥补的损害可独立触发，仍须起诉时适格（`received_iff`、`emergency_without_request`、`ineligible_bar`）。`director_boundary` 从收件时恰满 180 日、持股 1% 起算，比较持续持股下满 29 与 30 日的结果。

仅适用于设董事会和监事会、机关可能起诉的普通股东场景。[证券法第94条第3款](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)免除持有发行人股份的投资者保护机构在该款情形下的持股比例和期限限制，此类诉讼不在模型内。[九民纪要第25点](https://www.court.gov.cn/zixun/xiangqing/199691.html)涉及旧法下根本无此可能的情形，仅作背景。已届满日数及损失、紧急等事实由外部核定。不涉及第3、4款他人侵权、替代机关、重复起诉或股东自身损害，仅核验规则。

## 债务转移与债务加入中的债权人沉默

[民法典](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2021年1月1日起施行）第140、551、552条。[DebtAssumption](../CnLaw/Semantics/CivilCommercial/Contracts/DebtAssumption.lean) 在合理期限届满时判断一次。限有效、到期、可转移的金钱债务，意思明确，无特殊约定、交易习惯或其他抗辩。期限、到达和意思表示由外部核实。金额按分计算，承担额须为正且不超过欠款，否则返回 `none`。

- 第551条第1、2款。债务人或第三人催告后，债权人同意才转移。全期未作表示视为不同意。
- 第552条。约定加入并通知债权人，或第三人直接向债权人表示愿意加入，期限内未明确拒绝即可请求承担连带债务。单有内部约定不足。已有表示但既未同意也未明确拒绝时，两条路径仍有区别。
- 第518条第1款、第520条第1款。`silence_contrast` 对比两种请求范围。`shared_discharge` 证明归入连带部分的履行同时减少双方对外负担，余额只扣一次。不判断抵充顺序。
- 第697条。`surety_tracks_original` 复用保证合同模型，仅比较初始分配时主合同内容不变、保证人未书面同意转移且无另约的保证基数。

[担保制度解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（2021年1月1日起施行）第12、36条涉及公司加入效力与增信文件定性，难以确定是保证还是加入的承诺不输入本模型。[合同编通则解释](https://www.court.gov.cn/zixun/xiangqing/419382.html)（2023年12月5日起施行）第51条的内部追偿另行判断。

## 连带债务的内部追偿与缺口分担

[《民法典》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020年5月28日通过，2021年1月1日起施行）第519条、第520条第1款。[JointDebtRecourse](../CnLaw/Semantics/CivilCommercial/Contracts/JointDebtRecourse.lean) 以有理数元计算。调用者须先确认连带关系及各人身份，每人占一个位置。清偿人独自全额履行，指定被追偿人能全付或完全不能履行，其余人均能分担。仅在无抗辩且不损害债权人利益时计算。

- 第519条第1款。份额难以确定时统一赋权1（`equal_shares`）。`rejected_iff` 排除非正债额、未恰好全额清偿、少于三人、非正权重或保护条件未满足的输入。拒绝计算不表示没有追偿权。
- 第520条第1款与第519条第2款。`initial_recourse` 证明对外余额为零，按各人未履行份额列出的初始追偿额之和恰等于清偿人超出自身份额的正数部分。未模拟相应享有债权人权利的具体行使、抵销或提存。
- 第519条第3款。模型把比例解释为其余人各自原权重占其权重总和的比例。每人增负等于缺口乘该比例（`proportional_increases`、`gap_distributed`）。`unable_burdens` 证明清偿人也严格增负，`conserved` 证明本轮负担合计等于总债额。不判断日后恢复履行能力的效果，也不处理部分不能履行或多人不能履行。

## 共同犯罪案件的速裁准入、审限与转程序

[《中华人民共和国刑事诉讼法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日第三次修正并施行）第 222、223、225、226 条和[最高人民法院刑诉法解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（2021 年 3 月 1 日起施行）第 370、375 条。[Lean 模型](../CnLaw/Semantics/Procedural/CriminalProcedure/ExpeditedTrial.lean)限同案受审的共同犯罪公诉案件。外部核实案件性质、各项事实及完整无重复的被告名单。少于两人时不输出审限，单人案件另行判断。

- **准入**。基层法院管辖，事实清楚，证据确实、充分，无重大社会影响或其他不宜情形。逐人核实可能刑罚、认罪、认罚与速裁同意。排除未成年人、盲聋哑中任一情形、尚未完全丧失辨认或控制自己行为能力的精神病人、辩护人作无罪辩护，以及与被害人或其法定代理人就附带民事诉讼赔偿等事项应处理而未达成调解或和解协议的情形。无此类事项不触发该项。任何一人对指控的犯罪事实、罪名、量刑建议或适用速裁有异议，全案均不能速裁（第 223 条第 4 项、解释第 370 条第 5 项，`joint_veto`）。检察院建议并非必要条件（解释第 369 条）。
- **审限**。按各人可能判处的刑罚判断，不相加。普通有期徒刑按整月输入，复用[刑法总则](../corpus/criminal_law_general.md)第 45 条通常下限 6 个月，排除第 50、69 条特殊计算。超过 36 个月或刑种更重即不适用。较轻刑种不触发延长。符合条件且法院决定适用时，受理后十日以内审结。至少一人可能判处 13 至 36 个月有期徒刑才可延至十五日（`extension_iff`、`term_boundaries`）。`none` 表示本模型不给出速裁审限。
- **庭审**。已适用速裁后，任何被告人的行为可能不构成犯罪（含确定不构成）、不应追究刑责、违背意愿认罪认罚或否认指控的犯罪事实，或案件疑难复杂、适用法律有重大争议及其他不宜速裁的情形，均须转普通或简易程序重新审理（`mustRetry_iff`）。模型只判断转换义务。具体去向另参[五部门认罪认罚从宽指导意见](https://www.court.gov.cn/zixun/xiangqing/506411.html)（高检发〔2026〕5号，第 71 点规定自发布日起施行）第 55 点，否认指控的犯罪事实应转普通程序。

## 行政复议附带审查的补提与分流

[行政复议法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)（2023 年修订，2024 年 1 月 1 日施行）与[实施条例](https://www.beijing.gov.cn/zhengce/gwywj/202611/t20261117_4949299.html)（国务院令第 836 号，2026 年 7 月 1 日施行）。[Lean](../CnLaw/Semantics/Procedural/AdministrativeLitigation/IncidentalReview.lean) 仅适用于上述版本共同适用且主申请成立的情形。

- 法第 13 条第 1 款第 1 至 4 项、第 2 款及条例第 53 条第 1 款。申请人认为行政行为所依据的规范性文件不合法，可一并申请。制定主体限国务院部门、县级以上地方各级人民政府及其工作部门、乡镇人民政府和法律、法规、规章授权的组织。规章本身排除在外。`supplement_iff` 要求原申请时尚不知该文件且补提严格早于决定作出。知情、分类及事件顺序均须核实。
- 法第 39 条第 1 款第 9 项、第 56、88 条及条例第 53 条第 2 款。`routing_iff` 按已查明的处理权限分流。自复议中止之日起，有权的三十日内依法处理，无权的七个工作日内转送有权处理的行政机关。三、七、十日均按工作日，不含法定休假日。三十日按一般期间计算。输入各步骤依法折算的独立计数，起始日、末日顺延和送达等由外部依第 88 条衔接民事诉讼法处理。
- 法第 58、59 条。有权时，复议机构在中止之日起三个工作日内书面通知制定机关就相关条款合法性书面答复，制定机关收到通知之日起十个工作日内提交书面答复及相关材料。复议机关认为条款合法的，在决定书中一并告知，认为越权或违反上位法的，决定停止该条款执行并责令制定机关纠正。`outcome_iff` 以该认定为输入。
- 不推定权限或实际违法，不处理条例第 54 条的实体认定、法第 57 条依职权审查、第 58 条第 2 款必要时要求当面说明及配合义务、第 60 条转送后回复。路径外仅表示本模型不适用。

## 行政处罚听证的申请与会前通知

[《行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年修订，2021 年 7 月 15 日施行）。[PenaltyHearing](../CnLaw/Semantics/Administrative/AdministrativePenalty/Hearing.lean) 的 `sources_exist` 核对九处款项定位。

- **第 63 条第 1 款**。核验同一决定拟处的每一项处罚。较大数额罚款、没收较大数额违法所得或较大价值非法财物、降低资质等级、吊销许可证件、责令停产停业或关闭、限制从业，任一项触发告知听证权的义务。另查其他较重的行政处罚及法律、法规、规章规定的其他情形（`inform_iff`、`combined_penalties`、`other_grounds`）。定性和数额标准由外部认定。
- **第 64 条第（一）项**。区分未告知、告知后尚未申请、在有效告知后申请。符合第 63 条且在告知后五个工作日内提出的，应组织听证。告知后当日提出计为 0。第 6 个工作日已超期，模型不推断禁止听证（`outside_iff`、`before_request`、`organize_iff`、`late_iff`）。
- **第 64 条第（二）项**。当事人单列，外部核清其他有关人员的完整名单。逐人核验时间、地点两项信息均至少提前 7 个工作日通知。`none` 表示确认未通知该项。任一人缺一项或迟一项均不通过（`timely_iff`、`notices_iff`、`missing_blocks`、`shortfall`）。
- **第 85 条**。两项期限均按工作日计，不含法定节假日。`two_deadlines`、`notice_boundary` 联核申请第 5、6 日和提前通知 6、7 日的不同方向。输入已核定的工作日数。日历、送达、期间调整、告知前已申请、听证后续程序和处罚效力另行处理。

## 行政处罚决定前的告知、听取与复核

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年 1 月 22 日修订，2021 年 7 月 15 日施行）第 44 条、第 45 条两款、第 62 条。[Lean 模块](../CnLaw/Semantics/Administrative/AdministrativePenalty/Defence.lean)用 `sources_exist` 校验四处款级定位。仅核验决定前已查明的事实。

- 第 44 条。`notice_complete_iff` 要求告知同一单项拟处罚款的准确金额、事实、理由、依据及全部适用权利。陈述、申辩、依法要求听证等权利是否已完整告知由外部核定，不推定人人有权要求听证。
- 第 62 条。`bar_iff` 和 `silence_and_waiver` 区分沉默与明确放弃。仅对外部确认放弃范围覆盖本次所涉权利的情形适用除外，不把放弃一种权利推及另一种。按本条明列事由，未适用除外时漏告上述金额、事实、理由、依据任一项或拒听陈述、申辩均阻断决定。除外不补足告知。`separate_duties` 将仅漏告权利和听取不充分但未拒听分别保留为义务检查，不据此直接推断本条禁令。
- 第 45 条第 1 款。`handled_iff` 仅用于已有意见的场景。须充分听取，并逐项复核当事人提出的事实、理由和证据，成立者须采纳。成立与否由外部认定。空清单只免去逐项检查，不能代替听取。
- 第 45 条第 2 款。`increase_boundary` 和 `full_review_no_exception` 以拟罚额为比较基准，按整数分比较同一罚款。即使充分听取并完成复核、采纳，因陈述或申辩增加一分也触发禁令。因果归属由外部查明，模型不裁断混合动因。未触发此项禁令不代表加罚有据。其他处罚的轻重、变更后重新告知、听证程序及决定整体效力均不在模型内。

## 股东查账资格、复制权与公司拒绝查阅时的答复义务

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)于 2023 年 12 月 29 日修订，依第 266 条自 2024 年 7 月 1 日起施行。[ShareholderInspection](../CnLaw/Semantics/CivilCommercial/Company/ShareholderInspection.lean)限适用该版本的非上市公司现股东。第 110 条第 4 款涉及的上市公司另受证券法等约束。[公司法司法解释（四）](https://www.court.gov.cn/zixun/xiangqing/57402.html)第 7、8 条涉及原股东起诉例外和有限责任公司不正当目的认定，参见[2020 年修正决定](https://www.court.gov.cn/fabu/xiangqing/282631.html)。模型不裁断诉讼资格或证据。

- 第 57 条第 1、5 款和第 110 条第 1、3 款。章程、股东名册、股东会会议记录、董事会会议决议、监事会会议决议和财务会计报告均可查阅、复制。全资子公司按母公司的规则分层，持股针对母公司。
- 第 57 条第 2 至 4 款和第 110 条第 2、3 款。查阅会计账簿、会计凭证须书面请求并说明目的。股份公司取单独或合计持股最近 180 日内的连续期最低百分比，未满 180 日即不合格。输入由事实层核定，使用精确有理数。章程比例取零仅作数学边界，不判断条款效力。章程降低至 p% 时，新增合格者恰为连续满 180 日且最低比例在 [p%, 3%) 的股东。可以委托会计师事务所、律师事务所等中介查阅，股东与受托机构仍须遵守国家秘密、商业秘密、个人隐私和个人信息等保护规定。委托与保密合规另核。
- 对符合条件的查账请求，公司有合理根据认为目的不正当且可能损害公司合法利益，才可据此拒绝。拒绝后股东可以起诉。独立检查自股东提出书面请求之日起十五日内是否书面答复并说明理由。按已核定的期间日数，第 15 日符合时限，第 16 日逾期。未答复时尚未履行，是否已过期另看时间。

## 公司法第227条增资优先权

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年 12 月 29 日修订，2024 年 7 月 1 日起施行）第 227 条第 1 款以实缴比例为有限公司同等条件下的默认优先认缴比例。全体股东约定不按出资比例优先认缴时，转查约定。第 2 款限股份有限公司为增资发行新股，默认无优先认购权。章程另有规定、股东会决议赋权或两者均赋权时，分别标记来源，不推算额度。

[Lean](../CnLaw/Semantics/CivilCommercial/Company/CapitalIncrease.lean) 的 `assess` 接受核实完整、按股东一人一行的名册，认缴额为实缴与未缴之和。两款共用研究范围，要求同等条件、无特别发行限制、增资额和实缴总额均为正。范围外返回 `none`，这些限制不一概作为第 2 款法定要件。文件效力与内容由外部核定。`individual_quota` 和 `quotas_conserved` 证明逐人额度乘实缴总额等于增资额乘个人实缴额，且额度合计等于增资额（有理数分）。`unpaid_invariant` 覆盖同序实缴不变的任意未缴额变化。仅核验优先机会，不涉及行权、尾差处理或实际缴款。

## 有限公司临时股东会由谁召集和主持？

[《公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，2024 年 7 月 1 日施行）第 61–63 条。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Company/Meeting.lean)限设董事会及监事会的多股东有限公司。首次会议适用第 61 条，由出资最多的股东召集和主持，排除在外。结合第 60、68、69、75、83 条，`rejected_iff` 排除范围外组织形式、董事不足三人、总表决权为零或计数越界。组织设置是否合法、提议及履职事实均由外部核实。

- 第 62 条第 2 款。按第 65 条计入章程安排后的表决权达到十分之一的股东、至少三分之一的董事、监事会，任一方提议即应召开（`triggered_iff`）。未触发仅指未满足这项提议规则。
- 第 63 条第 1 款。董事会召集，董事长主持。不能履职或不履职时依次转至副董事长、由过半数董事共同推举的一名董事。依第 68 条可不设副董事长，模型将未设视为无可用副职。推举未过半时仍待推举。
- 第 63 条第 2 款。董事会不能履行或不履行召集职责时由监事会召集和主持（`supervisors_iff`）。监事会也不召集和主持时，代表至少十分之一表决权的股东方可自行召集和主持（`self_iff`）。以会议应召开为前提，提议股东与拟自行召集股东分别计权。更换合法提议数据不改变顺位（`proposal_independent`）。不判断通知、决议效力或个案责任。

## 个人信息保护法第47条：删除与留存期间的处理限制

[《中华人民共和国个人信息保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f374e8245320413181742e6d1baf4366.html)（2021年8月20日通过，2021年11月1日起施行）第47条两款对应[删除模型](../CnLaw/Semantics/Economic/PersonalInformation/Deletion.lean)。适用范围及事实须先查明，包括第72条的适用边界。对同一记录和处理目的，按第一款五项列出全部成立的事由：

1. 目的已实现、无法实现或为实现目的不再必要。
2. 停供产品或服务，或保存期限届满。
3. 个人撤回该处理所依赖的同意（参见第15条，撤回不影响此前基于该同意进行的处理活动的效力）。
4. 处理违反法律、行政法规或约定。
5. 法律、行政法规规定的其他情形。

任一事由成立即触发主动删除。未删时个人可请求删除（`request_iff`）。模型将第二款理解为限制履行方式，保留请求资格，不承诺立即执行。仅把法律、行政法规强制留存的剩余日数计入 `daysLeft`。零也可能表示无此要求，不能据此推定第二项成立。事由清单为空或已删除时不再输出删除任务。

对已触发且未删的记录，若强制留存期未满或技术上难以删除，仅存储与必要安全保护措施不在停止范围内（`stop_iff`）。在事由持续、未删且无新增留存要求时，经过日数达到剩余日数且届时技术可行，才转入主动删除路径（`release_iff`）。例如营销仅依同意，个人撤回后，假设该记录另须依法保存1日，当日须停营销。次日若仍难删除，限制持续；若可删除，应主动删除，未删可请求（`withdrawal_boundary`）。停止义务判定为假不授权营销。

[《个人信息保护合规审计指引》](https://www.cac.gov.cn/2025-02/14/c_1741233507681519.htm)第十六项第（六）目也核查上述限制。[《网络数据安全管理条例》](https://www.cac.gov.cn/2024-09/30/c_1729384452307680.htm)第24条在特定网络场景另有删除或匿名化规则，本模型不将其扩展到一般撤回场景。本专题仅验证规则。

## 参保人员调查期间的联网结算与垫付

[《医疗保障基金使用监督管理条例》](https://jdjc.mof.gov.cn/fgzd/202206/t20220614_3817705.htm)（国务院令第735号，2021年5月1日施行）第30条第2款，按[实施细则](https://www.nhsa.gov.cn/attach/0/d36d1c63551841f9bd94b01c52c5d068.pdf#page=8)（国家医保局令第7号，2026年4月1日施行）第18、19条核验。仅适用于细则施行后的参保人员调查。涉嫌骗取基金支出且拒不配合调查时，医保行政部门可以要求暂停。拒不配合由外部依第18条认定。第30条第1款针对定点医药机构，要求经医疗保障行政部门主要负责人批准。第2款未对参保人员规定这一条件。

[Lean](../CnLaw/Semantics/Social/MedicalInsurance/FundInvestigation.lean) 的 `suspension_iff` 以同一次调查中费用发生时的事实判断经办机构是否依要求暂停基金应付部分的联网结算。模型假定经办机构已执行有效要求。参保人员对暂停期间发生的医药费用全额垫付。恢复配合时本项措施即止，其他原因的暂停另论。调查未决时保留待定，查实骗取转第41条，排除后依[《社会保险经办条例》](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html)（国务院令第765号，2023年12月1日施行）第20条第2款申请手工报销。材料审核及待遇核定在模型外。`manual_claim_iff` 接受零至账单全额的核定值（分），`none_iff` 排除非本款暂停期费用和超额输入。

## 工资保证金银行保函的金额和期限

[《保障农民工工资支付条例》第32条](../corpus/migrant_worker_wage_payment_regulation.md#L141-L145)允许以金融机构保函替代工资保证金。[《工程建设领域农民工工资保证金规定》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202204/t20220417_2679306.html)（人社部发〔2021〕65号，2021年11月1日起施行）第15条第1款要求担保金额至少达到应存额。第17条要求有效期至少一年，且至少达到合同期。

[模型](../CnLaw/Semantics/Social/WagePayment/BankGuarantee.lean)限第2条施工总承包单位（含直接承包建设单位发包工程的专业承包企业）选择银行保函。按第29条，施行后新开工工程和尚未存储工资保证金的在建工程适用新规及地方实施办法。施行前按属地原政策办理并继续有效的保证金或保函、免存、第27条参照执行及适用未明情形均返回 `none`。依第11至13、28条在外部核定比例、上限和减免后的应存额。

`assess` 接收已知金额（分）及可精确表示为整月的期限，不将未知值填零。应存额或合同期为零返回 `none`（`none_iff`）。拟保金额或期限为零则相应缺口为全部下限。`meets_iff` 刻画双达标，`repair_iff` 证明多保金额不能抵消期限不足，反之亦然。另须核查第15条第2款正本保管、第16条受益人和保函性质、第17条施工期内持续有效及工程未完工时属地人社部门提前一个月提醒换函或延期等义务。

## 深圳停工、停产期间的支付规则

[《深圳市员工工资支付条例》第28条，市人大常委会公告第二〇五号](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)（第四次修正，2025年12月5日公布施行）。原文见 `CnLaw/Semantics/Social/WagePayment/ShenzhenStoppage.lean` 模块注释。本专题单独核验该条，未收录整部条例。

- `none_iff` 要求已确认第2条适用范围（排除公务员、参公人员等）、非因员工原因、尚未复工复产且劳动关系未解除。周期天数和从停工、停产当日起算的日序都须为正。退出模型不表示可以停薪。第29条的本人过错及工伤例外另行判断。
- `normal_iff` 证明日序同时不超过周期天数和30日时，且仅在此时，按正常工作时间支付工资。周期天数由外部核定。第4条、第58条第1项界定工资口径和工作时间。
- `after_limit` 与 `allowance_iff` 区分未安排工作和已安排工作。前者限无另行提供劳动的情形，生活费发至企业复工、复产或者解除劳动关系为止。后者须已提供劳动且双方有新约定，才输出按新标准付薪的许可。其余已安排情形留待核实，不判断约定效力、具体工资或截止日内的折算。
- 生活费下限为本市最低工资标准的80%。按第37条全日制月标准，设完整适用月的最低工资为 m 分。`floor_none_iff` 排除零基数，`floor_exact` 和 `payment_iff` 证明整数分付款 x 达到生活费下限当且仅当 5x ≥ 4m。最小值为 ⌈4m/5⌉，少一分即不足。这里的取整来自支付单位。

## 深圳市员工工资支付条例第26条 · 达标后休息

[深圳市人大常委会公告第二〇五号及第四次修正文本](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)（修改决定自2025年12月5日公布施行）。`CnLaw.Semantics.ShenzhenRestPay.assess` 以第2条适用范围（排除公务员、参照公务员管理的人员等）、依法实行综合计算工时制度、休息性质及第58条第1项所指的正常工作时间为外部核定事实。第19条的继续工作与工资金额另行判断。

- `invalid_iff` 要求先将跨周期休息按周期切分。以周期起点为零，采用统一整数单位和左闭右开区间。模型拒绝零或超过周期长度的正常工时、超过已过时间的累计实工、空或倒置区间及越界区间。
- `duty_iff` 与 `noConclusion_iff` 刻画有效记录的两种结果。`worked` 由调用方按本周期休息开始前的实际工作时间累计，须排除上期和事后工时。模型不处理考勤明细。`threshold` 证明在适用范围及制度均满足时，差一个单位、恰好达到及超过门槛的区别。

## 工会法第十一条第一款的会员人数门槛

[《中华人民共和国工会法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)（2021 年 12 月 24 日修正，2022 年 1 月 1 日起施行）第十一条第一款第一句 → [TradeUnionCommittee](../CnLaw/Semantics/Social/TradeUnions/Committee.lean)。对第三条所称用人单位，`regime` 按本单位会员数判断。会员达到 25 人时应建立基层工会委员会。会员不足 25 人时，`listedOption` 分别核验单独建委、两个以上单位的会员联合建委（含本单位，按不同单位计）或选举一名组织员组织会员开展活动。返回假仅表示未匹配该句的小规模选项，不推导禁止性结论。

模型假定会员均在所报职工内。零会员或会员多于职工时，`regime` 返回 `none`，这是输入范围限制。第十条的选举与人选限制、本款第二句的女职工组织设置和第十二条的报上一级工会批准另核。

## 工会经费的全员月工资基数

[《工会法》及修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)（2021 年修正，2022 年 1 月 1 日起施行）第 3 条、第 43 条第 1 款第（一）（二）项。境内企业、事业单位、机关、社会组织已建工会的，单位按每月全部职工工资总额的 2% 拨缴。会员会费单列。第 2 款税前列支和第 44 条支付令的主体范围不用于缩小拨缴基数。

[最高法工会法解释](https://www.court.gov.cn/zixun/xiangqing/282621.html)（2020 年修正，2021 年 1 月 1 日起施行）第 4 条第 2 款沿用原第 42 条第 1 款第（二）项，现对应第 43 条同款项。全部职工和工资总额按国家有关部门标准外部核定。输入为同一单位同月互不重叠、覆盖全员的会员与非会员工资合计，各以分计。

[Lean](../CnLaw/Semantics/Social/TradeUnions/Funds.lean) 中，未建会返回 `none`，不判断筹备金。已建会时，`account_iff` 以百分之一分表示应拨额和非负缺口，`dues_separate` 证明会费变化不影响两者。`payment_boundary` 核对恰足额、工资多 1 分与多 50 分的边界。不处理结算取整、地方代收或返还。

## 经营性人力资源服务的许可与备案

[《人力资源市场暂行条例》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d0f9fd2e7dcb4286a55c87b188f38bbc.html)（国务院令第 700 号，2018 年 10 月 1 日施行）第 18、42 条，参照[《人力资源服务机构管理规定》](https://credit.mot.gov.cn/zhengcefagui/202408/t20240807_4146994.html)（人社部令第 50 号，2023 年 8 月 1 日施行）第 5、9、21、39 条。[Lean 模型](../CnLaw/Semantics/Social/Employment/HumanResourceServices.lean)按经营性机构实际开展的每项业务分别核验，不推断事实或合并处罚。

- 第 18 条第 1 款、第 42 条第 1 款。职业中介须取得人力资源服务许可证。以信息发布为名实际从事中介的，仍查许可。未经许可擅自从事的，予以关闭或者责令停止从事职业中介活动。按本款有违法所得时没收该所得，并处 1 万元至 5 万元罚款，零所得仅触发前述二选一措施（`placement_gains`、`placement_threshold`）。
- 第 18 条第 2 款、第 42 条第 2 款。供求信息收集和发布、就业和创业指导、管理咨询、测评、培训、承接服务外包这六类明列业务，自开展业务之日起 15 日内向住所地人力资源社会保障行政部门备案。逾期仍未备案应责令改正，拒不改正处 5000 元至 1 万元罚款（`correction_iff`、`refusal_fine_iff`）。两档均含端点，以整数分核验（`fine_ranges`、`fine_edges`）。
- 仅输入及时备案或仍未备案的状态。期间日序由外部核定，第 0 日或期内就本次逾期认定拒不改正均为无效输入（`invalid_iff`）。不处理补备案后的追责、一般减免处罚或第 20、21 条书面报告。劳务派遣按第 18 条第 3 款、对外劳务合作按《管理规定》第 9 条第 3 款转适用专门规定。

## 公益性岗位补贴期满后的再次安置

[财政部、人力资源社会保障部《就业补助资金管理办法》（财社〔2026〕1号）](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)落款 2026 年 1 月 9 日，网页标注 1 月 19 日发布。第26条规定自发布之日起施行，财社〔2023〕181号同时废止。第25条将中央财政相关支出实施期限规定至 2030 年底，延续待评估。以下直接依据官方文本，假定本版适用。

| 条文 | CnLaw/Semantics/Social/Employment/PublicPost.lean 中的核验 |
|---|---|
| 第7条第（二）项，岗位补贴期限 | `extension_iff`、`ordinary_iff` 以初次核定年龄为准。仅取与月界对齐的正期间，距法定退休不足 60 个月可延至退休，最长 5 年。恰满 60 个月及以上最长 36 个月。 |
| 同项，再安置范围 | `Group` 区分大龄就业困难人员、零就业家庭中的就业困难人员、重度残疾人、其他经认定对象及范围外人员。既有就业困难身份、实际岗位补贴期满、其他渠道就业困难和程序履行由外部查明。 |
| 同项，累计次数 | `changes_iff`、`reset_both`、`no_prior_or_capped`、`no_third`、`household_example` 核验仅既有一次且满足条件并实际再安置才重算两项已计月数，保留初核基准。次数为零或至少两次均原样返回。 |
| 第9、10条 | `blocked_iff` 核验个人或单位同一项目与失业保险补贴重复享受、向机关事业单位在编人员发放、第10条第一款八类禁支中任一项。各项事实由外部核定。`recipient_use` 证明个人或单位依法领款后的具体用途不影响这项发放审查。 |

第9、24条所涉省级具体标准和实施程序另行核对。岗位补贴标准参照当地最低工资标准。模型不推算金额、实际核定期、社保补贴独立上限或个案支付资格，不作缺陷认定。

## 事业单位处分解除与工资恢复

[《事业单位工作人员处分规定》](https://zsgx.mohrss.gov.cn/zsgx/htmlDocument/2024-01-10/detail_49961.html)（人社部发〔2023〕58号，2023年11月6日印发，第45条规定自发布之日起施行）。[InstitutionDisciplinePay](../CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/DisciplinePay.lean) 限第2条下非管理人员，前提是已确认本版适用。第42条下施行前已结案的复核、申诉适用当时规定，未结案的须先判断行为时规定及新规不再认定或处理较轻的例外。第40条参照适用和第41条部门具体办法另核。

- 第32条第1、2款。实际处分期是否已满作为输入。`release_iff` 排除开除、未期满、无悔改表现或期间再有违规违纪违法。`release_effects` 区分一般规则、降岗后不恢复原岗位、职员等级和工资待遇，以及无岗位、职员等级可降而降低薪级工资后不恢复原薪级工资。
- 第35至37条。复核、申诉期间继续执行，不因申请而加重。`revocation_iff` 核对事实不清、证据不足这一完整事由、程序违规且影响公正处理、超越或滥用职权。应撤销并重作或责令原单位重作。`change_iff` 核对适用法律法规规章错误、情节认定有误或处分不当，应变更或责令原单位变更。两组事由独立检验，竞合顺序另判。
- 第38条第1、2款。`treatment_iff` 按实际结果及必要性区分调整与恢复。需恢复时按原岗位、职员等级安排相应岗位、职员等级，恢复相应工资待遇，并在原决定公布范围内恢复名誉。`compensation_exact`、`compensation_positive_iff` 和 `compensation_zero_iff` 核对撤销或减轻时的工资损失补偿。`compensation_without_adjustment` 证明无需调整或恢复时仍应补偿损失。`demotion_review` 对照解除与撤销。金额为外部核定的损失金额（分），不推算工资标准，不处理财物返还、赔偿。

## 刑法第65、66、99条与假释禁止

`CnLaw.Semantics.CriminalRecidivism` 的 `general_iff` 核对一般累犯要件，`parole_window` 与 `five_year_boundary` 证明假释期满起算及五年含本数。`listed_pair` 覆盖成年故意犯罪三类之间的任意组合，`unresolved_iff` 标明保留待核的范围，`parole_bar` 接入第81条。时间尺度和法源见 `docs/topics/criminal/criminal-recidivism.md`。

## 破产清算中的补充申报与已完成分配

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日施行）对应 `CnLaw/Semantics/CivilCommercial/Bankruptcy/SupplementaryFiling.lean`。本专题核验明文规则，不作漏洞认定。

| 条款 | 可执行规则与证明 |
|---|---|
| 第 45 条、第 48 条两款、第 56 条 | `filing_iff` 和 `excluded_iff` 双向刻画入口。限此前未报、须向管理人申报的正额普通债权，排除第二款列举的免报职工债权。法院期限从受理公告起算，含第 30 日和满三个月两端。仅在期限届满后且最后分配前补报，审查确认费用全归补报人。 |
| 第 56 至 58 条 | `history_isolated`、`settlement_effect` 对任意已分配序列保留各轮原给付及次序，补报人累计所得恰为下一轮所得。`confirmed_only` 证明有直接给付必有确认且不超过确认额。`invalid_confirmation_iff`、`settlement_blocked_iff` 拒算零额或超申报额的确认数据及无资格输入。 |
| 第 113 条第二款、第 116 至 119 条 | `next_bounded` 复用 `Bankruptcy.proRataFen`，下一轮总额不超过普通债权可分池。`two_rounds` 核验月末、两轮给付及最后分配后的排除。 |

模型假设无需假日顺延，三个月取公历对应日，无对应日取月末。同日先后依分配记录输入，不用公告日替代最后分配。申报材料符合要求、确认结果和实际费用均须外部查明。另核对[破产法司法解释（三）第 6 条](https://www.court.gov.cn/zixun/xiangqing/148662.html)的登记审查程序。待审或未获确认时本笔直接给付为零，不推断债权消灭。第 56 条第二款的程序权利限制不扩展为实体失权。

只计算补报后的下一轮。其他债权输入为方案核定的已确认普通债权本轮基数，池额已扣除前顺位及应提存款。结算拒绝夹带零额的其他债权。没有分配基数时直接记零（`empty_basis`）。以分向下取整，`one_fen_iff` 给出至少获得一分的充要条件，余数处置不在模型内。附条件、未受领、诉讼或仲裁未决的提存，另行追加分配及过渡案件均不在此路径。

## 抵押物灭失后，原顺位与向给付义务人请求给付

[《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)第390条和[担保制度解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28号）第42条均自2021年1月1日起施行。[MortgageProceeds](../CnLaw/Semantics/CivilCommercial/Property/MortgageProceeds.lean) 限一笔依法设立的抵押权及一笔因抵押财产毁损、灭失或被征收等产生的保险金、赔偿金或补偿金。适用版本、款项对应关系及原顺位由外部核实。

- 第42条第1款。须确认抵押权设立在先，事故在担保期间内且代位款性质已核实。原顺位自1起算，零顺位或前提不符时 `assess` 返回 `none`。请求按照原顺位优先受偿的判断独立于给付时序（`excluded_iff`、`rank_preserved`）。第390条的 `earlyDeposit` 单独核对履行期未届满时可提存的规定，不推定已实际提存、款项仍可交付或债权提前到期（`deposit_iff`）。
- 第42条第2款。限向抵押人一次给付全款，通知指给付义务人接到抵押权人要求向其给付该款的通知。给付前已经接到通知的，标记除外，能否直接请求给付另核。未接到或给付后才接到的，不支持重复给付。尚未向抵押人付款时，本款的已付事由未发生（`exception_iff`、`prior_payment_bar_iff`、`no_payment_iff`）。
- 时序用事件序号表示。给付或通知不晚于事故、接到与给付同序，均无法按本模型确认通知在先。已付款但通知证据不明时也保留待核（`timing_unresolved`、`missing_evidence`、`receipt_boundary`）。第3款中法院可通知抵押人作为第三人参加诉讼，程序裁量和最终受偿额另论。

## 禁限转抵押财产的两项请求

[《中华人民共和国民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)（2020年5月28日通过）第406条第1款允许当事人另作约定，转让本身不影响抵押权。[最高人民法院关于适用《中华人民共和国民法典》有关担保制度的解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28号）第43条第1、2款分别处理禁限转约定未登记、已登记的情形。两者均自2021年1月1日起施行。`source_paragraphs_live` 核对上述三款在语料骨架中的状态。

[模型](../CnLaw/Semantics/CivilCommercial/Property/MortgageTransfer.lean)限抵押人于抵押期间违反禁限转约定、已按适用规则交付或办妥转让登记，且无其他无效事由。约定登记与转让登记分开认定。`outside_iff` 刻画任一前提缺失时的 `none`，`scope_witness` 给出各组登记、举证和代偿输入的域内实例。

- `contract_iff` 证明抵押权人仅据违约请求确认转让合同无效，均不获支持。
- 对否定转让物权效力的请求，约定未登记时，不能证明受让人知道约定则不支持（`unregistered_iff`）。抵押权人有证据证明其知道时，仅标记第1款除外（`knowledge_exception_iff`），不推定胜诉。
- 约定已登记时，未代偿或代偿后抵押权仍存则支持（`support_iff`）。因受让人代替债务人清偿而使抵押权消灭时，第2款的支持规则不再适用（`payment_exception_iff`）。`registration_switch_iff` 给出仅改变约定登记状态使物权请求由不支持转为支持且合同结论不变的充要条件。

个案适用版本、举证及清偿因果关系由外部核定。第406条第2款的通知与价款处理、第43条第1款另行支持的违约责任请求均不在这两项判断内。

## 执行行为异议与案外人排除执行

[Lean 模型](../CnLaw/Semantics/Procedural/CivilProcedure/EnforcementObjection.lean)适用于 2025 年 7 月 24 日起的执行中单一书面异议。限适格主体、通常管辖、无移送或混合请求的场景。

- [《中华人民共和国民事诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日起施行）第 236、238 条。行为异议由当事人或利害关系人向负责执行的法院提出，标的异议由案外人提出。收件后十五日审查与裁定送达后十日复议、十五日起诉分别计时。依第 85、86 条，模型用已过日数，起算日为 0、末日计入，限无需假日调整、交邮在途处理或顺延的情形。
- [《最高人民法院关于人民法院办理执行异议和复议案件若干问题的规定》](https://www.court.gov.cn/fabu/xiangqing/282661.html)（2020 年修正，2021 年 1 月 1 日起施行）第 17、24 条。行为异议成立撤销、部分成立变更，无可撤销或变更内容则裁定相应程度成立。标的异议按外部核实的权利人身份、权利合法真实及足以排除执行三项判断，仅中止对该标的的执行。两类理由不成立均驳回。
- [《最高人民法院关于审理执行异议之诉案件适用法律问题的解释》](https://www.court.gov.cn/zixun/xiangqing/471731.html)（法释〔2025〕10 号，2025 年 7 月 24 日起施行）第一条。由提出异议时负责执行该标的的法院审查，符合条件的执行异议之诉由作出裁定的执行法院受理。前述规定第 6 条要求案外人在该标的执行终结前提出异议，当事人受让时改看执行程序终结。因逾期被裁定不予受理时可依法另行主张权利，模型单列该情形，不推断对不予受理本身的救济。
- [《最高人民法院关于适用〈中华人民共和国民事诉讼法〉的解释》](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，2022 年 4 月 10 日起施行）第 302 至 304、307 条。限一般起诉条件具备、诉请明确且与原裁判无关，案外人被驳回后请求排除执行，申请执行人在中止后请求继续执行。第 307 条规定的告知被执行人另行起诉及第三人撤销之诉竞合均不在模型范围内。旧解释条号按规则内容对应现法。

`suit_iff` 核对诉请、裁定及期限，`no_exchange` 排除路径互换，`gap_iff` 刻画第 11 至 15 日。认为原判决、裁定错误时只标示审判监督方向，不判断再审条件或期限。接受裁定、关系未明或请求不匹配均不输出救济路径。

## 电子商务法第38条的两种平台责任

[《中华人民共和国电子商务法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_14453aa523094819aa8f1d4530ce3cc4.html)（2018年8月31日通过，第89条规定自2019年1月1日起施行）第2、9、37、38条。全国库 cn_05_052 第38条第1、2款对应 S052 的 i_50、i_51。可执行模型见 `CnLaw.Semantics.ECommercePlatform.assess`。

仅对适用本法的境内平台内第三方交易且无特别责任规定时选用 `thirdParty`。金融类产品和服务、法定排除的网络内容服务等归入 `outsideAct`。标记自营、实际自营或标识等足以误导消费者相信是自营的，转查销售者或服务提供者责任（`sellerRole`）。另有特别责任规定的转查该规定（`specialRule`）。后三类均返回 `none`，不判断免责。参见[最高法网络消费纠纷规定（一）](https://www.court.gov.cn/zixun/xiangqing/348031.html)（2022年3月15日起施行）第4、15、16、18条。第15、18条所列食品资质或网络餐饮情形另有连带依据，第16条则适用知情且未采取必要措施的规则。

- 第1款。分别认定商品或服务不符合保障人身、财产安全要求，以及其他侵害消费者合法权益行为。平台对其中任一行为知道或应当知道，且未采取必要措施，才由该款得出与该平台内经营者连带。必要措施须覆盖平台知道或应当知道的相关侵害，仅处理无关事项不算。采取必要措施只关闭这一入口。
- 第2款。商品或服务关系消费者生命健康，且对商户资质资格未尽审核义务、对消费者未尽安全保障义务中至少一项造成消费者损害。各项分别区分无违反、违反但未致损、违反致损，允许共同致损。该款给出相应责任，未单独确定责任形式和份额。

输入均为同一交易已查明的事实和法律评价。证据不足不能填作不知且不应知。`independent` 证明即使限定生命健康交易，两款仍可单独、同时或均不触发。`second_only_iff` 刻画仅第2款成立的全部情形。两款并存不表示重复赔偿。模型不处理第83条行政责任。

## 北京个人参保月缴费基数与养老保险费

北京市人社局、医保局、国家税务总局北京市税务局[京人社发〔2026〕7号](https://www.beijing.gov.cn/zhengce/zhengcefagui/202608/t20260821_4831679.html)第二项（含第1、2点），2026年8月20日成文，8月21日发布。[语料](../corpus/beijing_social_insurance_bases_2026.md)按缴费所属期以7月1日起算。通告未列废止日，须另核所属月是否仍适用该版本。

[社会保险法](../corpus/social_insurance_law.md)第七条第二款规定属地管理职责，第十条第二款、第十二条第三款规定个人参保与按国家规定缴费。[国发〔2005〕38号](../corpus/employee_pension_decision.md)第三项规定20%费率。基数选择依后续[国办发〔2019〕13号所附方案](https://fgk.chinatax.gov.cn/zcfgk/c102440/c5194865/content.html)第三项，具体上下限取北京通告公布值。[市人社局解读](https://www.beijing.gov.cn/zhengce/zcjd/202608/t20260821_4831683.html)确认区间内的养老费率。

[BeijingFlexiblePension](../CnLaw/Semantics/Social/Pension/BeijingFlexiblePension.lean) 的 `scope_complete` 核对北京参保、所属月、版本及两条路径。个人须在市、区人力资源公共服务中心等社保代理机构以个人身份存档，或在街道（乡镇）便民服务中心参保，两类均须参加职工基本养老保险和失业保险。`pending_iff` 区分缺资料或年月异常与已知不适用。`valid_iff`、`invalid_iff` 核验闭区间 [7,270, 36,348] 元，基数按分输入，月费以五分之一分为单位，不推定结算舍入规则。仅核验选定基数，不计算失业保险费、补差或退休待遇。

## 未满16周岁招用禁令与文体例外

[《禁止使用童工规定》](https://xzfg.moj.gov.cn/front/law/detail?LawID=604)（国务院令第364号，2002年12月1日起施行）[官本快照](../corpus/child_labor_prohibition.md) · [ChildLaborHiring.assess](../CnLaw/Semantics/Social/LaborContract/ChildLaborHiring.lean)

- 第2条第1款。限已确认的用人单位招用行为。招用时周岁未知待核，已满16周岁仅退出本项核验（`age_unknown`、`age_at_least_sixteen`）。
- [《劳动法》第15条第2款](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d9aa750028b14b99a776cb93726a360d.html)（2018年修正）另列特种工艺单位。未满16周岁时，属于特种工艺单位或该事实未知的，均先待核，须按国家有关规定另核（`special_craft_review`）。
- 第13条第1款第一句。未满16周岁且已排除特种工艺单位时，文艺或体育单位、专业文艺工作者或运动员、父母或者其他监护人同意三项中任一明确不成立，招用即受禁令约束（`underage_prohibited_iff`）。单位、岗位及同意事实由外部核定。
- 第13条第1款第二句。例外成立后，身心健康、接受义务教育的权利均获保障才通过本项核验。任一明确未落实，单列保障义务违反（`compliant_iff`、`safeguards_breached_iff`）。各阶段无已知否定且必要事实不齐时待核（`underage_pending_iff`）。餐厅服务员与专业运动员对照见 `restaurant_and_athlete`。

不判断介绍就业、个体经营、具体招用办法、第13条第2款教育实践与培训或处罚。

## 高温天气室外露天作业排班

[《防暑降温措施管理办法》](../corpus/heat_prevention_measures.md)第八条第（一）项、第二十四至二十五条。安监总安健〔2012〕89号，按[印发通知落款](https://rsj.wuhan.gov.cn/wechat/zcfg/202012/t20201215_1557988.html)取 2012 年 6 月 29 日，自发布之日起施行。[东城区政府全文](https://www.bjdch.gov.cn/zwgk/tzgg/202208/t20220802_3000518.html) · [2016 年执行通知](https://www.mem.gov.cn/gk/gwgg/201606/t20160608_241540.shtml) · [OutdoorHeat](../CnLaw/Semantics/Social/LaborContract/OutdoorHeat.lean)

限第二条适用范围。仅用地市级以上气象主管部门所属气象台当日发布的预报日最高气温（整数，单位 0.1℃）。因人身财产安全和公众利益需要紧急处理的，单列例外。例外事实未知，或已排除例外但预报来源、日期、数值未核实，均待核（`exception_iff`、`pending_iff`）。第二十四条规定下限含本数、上限不含本数。

| 第八条第（一）项 | 日最高气温 | 同一劳动者当日的要求 | 定理 |
|---|---|---|---|
| 未达起点 | < 35℃ | 本项不触发 | `below_iff` |
| 第 3 目 | [35, 37)℃ | 换班轮休等方式缩短连续作业时间，不得安排加班 | `shorten_iff`、`rotation_requirements` |
| 第 2 目 | [37, 40)℃ | 累计至多 6 小时，连续作业不得超过国家规定，最高气温时段 3 小时内禁排 | `limited_iff`、`limited_requirements` |
| 第 1 目 | ≥ 40℃ | 停止当日室外露天作业 | `stop_iff`、`stop_requires_zero` |

`meetsItem` 仅展开已排除例外且预报已核实的义务。累计按秒计，连续作业是否符合国家规定、是否避开最高气温时段须另核。其他人群保护、加班费和地方高温津贴均不在此判定内。

## 基本养老金申领的办结期限

[《社会保险经办条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第 765 号，2023 年 12 月 1 日起施行）[第十八条](../corpus/social_insurance_administration_article_18.md)第二句以经办机构收到申请为起点。[PensionDeadline.check](../CnLaw/Semantics/Social/Pension/Deadline.lean) 只核验适用本条的申请是否按期办结，不判断待遇资格或到账时间。

按连续自然日序号核对收件日至办结日前一天的日历长度。收件日是否计入由外部核定（`receipt_rule`），计入时也只算工作日。调休上班计入，非工作日不计（`nonwork_ignored`）。办结日前已用不足 20 个工作日即期限内，已用至少 20 个即逾期（`deadline_iff`、`twentieth`、`twenty_first`）。日期、起算口径或核定日历缺失，日期倒置或日历长度不符均待核（`pending_iff`）。

## 《工资支付暂行规定》第十六条，应赔损失每月最多扣多少

[人社部原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020220105606656151693.pdf#page=5)（劳部发〔1994〕489号，1994 年 12 月 6 日公布，1995 年 1 月 1 日起施行） · [语料](../corpus/wage_payment.md) · [Lean](../CnLaw/Semantics/Social/WagePayment/LossDeduction.lean)

- `assess` 以分为单位。本人原因造成单位经济损失、劳动合同约定、当月工资、适用的当地月最低工资或已确认应赔余额任一待核，或最低工资填零，均返回待核（`pending_iff`）。资料齐全但本人原因或合同依据不成立，本条可扣额为零（`assessed`）。
- `cap` 取余额、当月工资的五分之一向下取整、工资超过最低标准的部分三者最小值。整分取整是模型口径。工资达标时，`within_cap_iff` 刻画全部可扣金额，`one_fen_over` 证明多扣一分必越界。`zero_iff`、`one_fen_room` 覆盖零额和一分空间。
- `payment_spec` 证明按上限扣除仍保底。工资本已不足时扣零，补足差额不抵赔偿。仅核本月此项合计上限，责任认定、工资口径、当地标准选择、其他代扣及跨月清偿另核。

## 集体合同草案表决的两道人数门槛

[《集体合同规定》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388371.html)（劳动和社会保障部令第22号，2004年5月1日起施行）[第36条第2款](../corpus/collective_contract_rules.md#L263)适用于集体合同和专项集体合同草案。假定第1款的协商一致与提交已查明。职代会取全体代表人数，全体职工讨论取全体职工人数。两项“以上”均按含本数理解。“半数以上”与“过半数”有别，[《民法典》第1259条](../corpus/civil_code_supplementary.md)仅作民法用语对照，不直接决定本规章解释。

[CollectiveContractVote](../CnLaw/Semantics/Social/LaborContract/CollectiveContractVote.lean) 的 `passes_iff` 和 `fails_iff` 对同次表决的有效人数证明，须同时满足 `3 × 出席 ≥ 2 × 全体` 和 `2 × 同意 ≥ 全体`。`review_iff` 将事实不全、全体为零、出席超过全体或同意超过出席列为待核。仅判断本款人数条件，其他适用规则、签字及合同生效另核。

## 基本养老金领取资格核验与停止发放

[《社会保险经办条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第765号，2023年12月1日起施行）[第26条两款](../corpus/social_insurance_handling_article_26.md)适用于社会保险待遇。这里限于同一退休人员的基本养老金。[Lean 模型](../CnLaw/Semantics/Social/Pension/Verification.lean)按阶段记录触发的权限和义务，各项独立待核。

- 第1款要求经办机构核验资格。输入本轮全部已用方式的结果。有记录且每种方式均无法确认时，可以委托用人单位或第三方机构核实。空记录或结果缺失且无肯定结果时待核（`delegation_iff`、`delegation_pending_iff`）。
- 第2款前句要求对涉嫌丧失资格后仍享受待遇的情形调查核实。继续领取指涉嫌丧失资格之后的领取，两个条件缺一不能推出该义务（`investigation_iff`）。本条未明定调查期间可暂停发放或可要求个人补交材料。
- 第2款后句以经调查确认不符合资格为停止发放的条件。调查结论缺失或尚未作出时待核（`stop_iff`、`stop_pending_iff`）。本模型不判断其他停发依据，也不把待核解释为必须继续发放。

## 退休年金按季领取的个税折算

[财税〔2018〕164号](../corpus/iit_transition_notice.md)第四部分第一段、[第九部分及月度税率表附件](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5202364/content.html)，自2019年1月1日起执行。库内仅收录第四部分，第九部分及附件按官方原文另核。[第九部分第（四）项所涉财税〔2013〕103号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5204162/content.html)第三条第1、3项同时废止。第2项既往已纳税缴费的减计须另核。

[RetirementAnnuity.assess](../CnLaw/Semantics/Economic/Taxation/RetirementAnnuity.lean) 仅处理本版本下企业年金、职业年金定期领取。种类、达到国家规定退休年龄与否、符合103号且适用全额规则与否、周期、金额任一缺失均待核（`pending_iff`）。条件已知不符则超出范围，第四部分第二段一次性领取不进入周期类型。符合条件时不并入综合所得，按全额单独计税（`separate_full`）。

金额以分输入。月领用附件，季领以季额的三分之一选月档，合计扣除三次月速算扣除数；年领按[个税法税率表一](../corpus/income_tax_law.md)，`annual_table` 核对整分结果。税额以百分之一分表示，未规定申报舍入。`quarterly_comparison` 比较全部金额，`quarter_boundary` 检查9,000元再增一分。

## 深圳离职奖金的计发顺序

《深圳市员工工资支付条例》第十四条第二款。第四次修正于 2025 年 10 月 30 日通过，12 月 4 日获批，12 月 5 日公布施行（市人大常委会公告第二〇五号）。本次未改第十四条。仅核验该版本，2026 年 1 月 26 日是公报网页的信息提供日期。

- 依第二、三条先核实深圳适用范围、劳动关系和工资性质，排除公务员、参照公务员管理的人员等及解除关系的一次性补偿费。还须确认有相应奖金。仅当劳动关系解除或终止且月度奖、季度奖或年终奖的支付周期未满时进入模型。周期已满但尚未发放不适用本款。第十三条的支付日期另论。
- 依次查劳动合同、集体合同、依法制定的企业规章制度。每层输入经核实的计发结果（整分）、确认无相关约定或规定，或待查。效力、冲突及考核结果由外部认定。上层明确计发零元也会阻止下移，待查时暂停。无结果不等于零元（`assess_none_iff`）。
- 三层均无依据才按实际工作时间折算（`actual_time_iff`）。模型取整周期基准金额（分）乘以实际工作时间与整周期时间之比。两段时间用同一口径，整周期时间须为正，实际工作时间可从零到整周期工作量。支付周期是否届满单独查明。本款未指定时间单位或不足一分如何取整，模型保留有理数。

[深圳市政府公报](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html) · [第十四条原文](../corpus/shenzhen_wage_payment.md) · [Lean](../CnLaw/Semantics/Social/WagePayment/ShenzhenBonus.lean)

## 上海城乡居保领取人死亡后，哪月停发？

[沪府规〔2023〕18 号](https://www.shanghai.gov.cn/qtsj/20250610/ef1f63e47f4d4d0697632a54aacc67cc.html)于 2023 年 12 月 30 日印发。第二十八条规定的有效期为 2024 年 5 月 1 日至 2029 年 4 月 30 日（含）。以死亡日选取版本，`stopped` 按公历年月比较，查询月严格晚于死亡月即命中，含跨年。未确认属于上海城乡居保待遇领取人员或死亡日越界时返回 `none`。仅参保不足以适用本条。

[第十六条](../corpus/shanghai_resident_pension_measures.md#L91)第一、二款对应 `funding_iff`，以整数分证明家属可领取的标准、市与户籍所在区各半负担及总额守恒。户籍区由外部核定。第三款规定调整意见由市人社局会同市财政局提出，报市政府批准后公布实施。原标准未确认适用时不计算金额，停发判断独立。

[沪人社规〔2024〕4 号](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)第十三部分规定相同施行期间。八（二）涉及家属办理注销，八（三）对应 `recoveryClear`，所涉多领、冒领款尚余一分也未满足追回条件。十一（三）规定市财政统一拨付，区承担部分次年结算上解。这里只核验最终负担，不判定支付办结、跨制度择一、个人账户继承或其他停发事由，不登记缺陷。 [Lean](../CnLaw/Semantics/Social/Pension/ShanghaiResidentPensionDeath.lean)

## 上海城乡居保跨省市迁户与领取待遇的分界

[《上海市城乡居民基本养老保险办法》](https://www.shanghai.gov.cn/qtsj/20250610/ef1f63e47f4d4d0697632a54aacc67cc.html)（沪府规〔2023〕18号）第十八、二十八条，2024 年 5 月 1 日起实施，有效期至 2029 年 4 月 30 日。[模型](../CnLaw/Semantics/Social/Pension/ShanghaiResidentPensionTransfer.lean)限已核实的本制度参保事实。缴费期间迁户且需要跨省市转移，才可依第一款在迁入地申请（`application_iff`）。已按规定领取待遇，无论迁户与否，关系均不转移（`noTransfer_iff`）。版本窗口外或条件不足时，`none` 表示本模型不作判断（`outside_iff`）。仅知尚未领取，不能推定处于缴费期。

[沪人社规〔2024〕4号第七部分（一）、（二）](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)另列市内换区和外省市迁入上海的审核程序。[人社部发〔2019〕84号第四十至四十三条](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250930_4214790.html)区分申请、审核、结息和到账。转移办结后，`effect_iff` 核对结息后的个人账户全部储存额一次性转移，年限只加上按迁入地规定继续参保缴费后核定的非重叠整年。`noEffect_iff` 覆盖未办结情形。零余额不用于推断参保资格。第十九条跨制度衔接另行处理。

## 事业单位订立聘用至退休合同的义务

[《事业单位人事管理条例》第14条](https://xzfg.moj.gov.cn/front/law/detail?LawID=414)（国务院令第652号，2014年4月25日公布，2014年7月1日起施行）· [节录](../corpus/public_institution_personnel_article_14.md) · [Lean](../CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/ContractUntilRetirement.lean)

限适用本条的工作人员。`required_iff` 核验本单位连续工作至少120个月、距本人法定退休年龄不足120个月、本人提出订立聘用至退休合同的请求三项条件。两个期限须在同一时点精确为整月，不取整。连续性和法定退休年龄由外部查明。到龄或超过该年龄时，`outside_iff` 对应返回空值，退休问题另依第36条等规定判断。

`not_triggered_iff` 仅说明第14条未触发。[国办发〔2002〕35号转发的试行意见](https://www.moe.gov.cn/jyb_xxgk/xxgk/neirong/fenlei/sxml_jsgz/jsgz_xzgl/xzgl_zgks/201303/t20130315_148715.html)另列本单位工作满25年的路径，第14条未列该项。模型不判断该路径的适用性，也不处理第15至19条涉及的后续解聘、终止问题。

## 事业单位旷工满 15 或 30 个工作日能否解除聘用合同？

[《事业单位人事管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=414)（国务院令第652号，2014年4月25日公布，2014年7月1日起施行）第15条用的是“超过”。连续旷工从第16个工作日起满足连续条件，1年内累计旷工从第31个工作日起满足累计条件。任一项成立，事业单位有权依本条考虑解除。第19条所说的人事关系终止仍以合同依法解除或终止为前提。

`PublicInstitutionAbsence.assess` 接收已认定的最长连续旷工工作日数和1年内累计旷工工作日数。1年只限定累计项。工作日历、旷工认定、连续性和期间起止均须另行核实。仅当所有相关连续段完整落在同一期间内时，才用 `fromRuns` 汇总互不相连的各段。两段各15日合计30日，两项均未满足。另有独立1日，仅累计项满足。若这1日接续第二段，两项都满足。

本模型限于已确认适用第15条的聘用关系。[国办发〔2002〕35号所转发的试行意见](https://zfgb.fujian.gov.cn/6924)第六部分另列10日和20日标准及不得解除的情形。模型不混用两套数字，亦不裁断特殊保护、解除程序或其他解除事由。

## 事业单位年度考核不合格与解除聘用合同

《事业单位人事管理条例》于2014年2月26日通过，4月25日以[国务院令第652号](https://xzfg.moj.gov.cn/front/law/detail?LawID=414)公布，7月1日起施行。[第16条节录](../corpus/public_institution_article_16.md)规定单位可以解除聘用合同。按第21条区分考核种类。对照[《事业单位工作人员考核规定》](https://rst.fujian.gov.cn/zw/zxwj/rsbwj/202310/t20231023_6280549.htm)（人社部发〔2023〕6号）第29至31条，第30条第（五）项确认两条路径，末段避免重复降级的规定不等于免除通知。

`consecutive` 为截至本考核年度连续评为不合格的年数。本年未获该档记零，基本合格、不确定档次、聘期考核不合格均不计入，不能跨年间断累计。仅本年不合格还须认定本人不同意调岗，连续两年或以上则无需此条件。两条路径均按单位向本人书面通知的已核提前日数至少30日处理。第17条的另有约定例外针对工作人员主动解除。

[Lean](../CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/Assessment.lean) 的 `satisfied_iff` 给出充要条件，`withheld_iff` 刻画不作判断的范围。适用本条、相关事实已查明且无其他禁止解除事由时才传入 `cleared`。例如须另核[国办发〔2002〕35号所转意见](https://zfgb.fujian.gov.cn/6924)第六部分有关医疗期等保护的适用性。排除适用或尚未核清返回 `none`。不裁断考核效力、送达、期间计算或个案解除效力。

## 劳动保障监察立案后的调查期限

[《劳动保障监察条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=128)第十七条（国务院令第423号，2004年11月1日公布，12月1日起施行）与[实施规定](https://www.huining.gov.cn/xxgk/bmxxgk/rlzyhshbzj/ysqgk/sqzn/lzyj/zcfg/art/2024/art_456fdb148d8a487fa17bc5fdaaaf2e6f.html)（2022年修订）第三十条。以自立案之日起至调查完成时已核定的计入工作日数为输入。日历换算、个案扣除和延期事实须另行核实。实施规定第三十七条另计调查完成后的决定期限。

[Lean](../CnLaw/Semantics/Social/LaborInspection/Investigation.lean) 的 `within_sixty` 覆盖 0 至 60 日。零表示尚未经过一个计入的工作日。`extension_window` 证明第 61 至 90 个工作日完成须同时满足情况复杂、劳动保障行政部门负责人批准、实际延长 30 个工作日，才在期限内。`beyond_ninety` 覆盖此后所有工作日。

## 非法用工单位的伤残一次性赔偿金

[《非法用工单位伤亡人员一次性赔偿办法》](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229574474654247.pdf)（人社部令第9号，2010年12月31日公布）第9条规定，自2011年1月1日起施行，2003年同名办法同时废止。以下核验以适用该版本为前提。

第2、3条要求区分两条路径。职工所在单位无营业执照、未经依法登记或备案，或者营业执照被依法吊销、登记或备案被依法撤销。用人单位使用童工造成童工伤残的，无须另证单位具有上述情形。两条路径均限事故伤害或职业病，伤残等级以单位所在地设区的市级劳动能力鉴定委员会的鉴定为准。死亡另适用第6条。

第5条以单位所在工伤保险统筹地区上年度职工年平均工资为基数，一至十级依次乘以 16、14、12、10、8、6、4、3、2、1。无营业执照单位职工受事故伤害，经鉴定为八级，年基数 100000 元，赔偿金为 300000 元。第3条的一次性赔偿还包括治疗期间费用，第4条规定的费用另计，鉴定费由单位支付。

`CnLaw.Semantics.IllegalEmploymentCompensation.awardFen` 以分计算。范围不符、死亡、缺鉴定等级、等级越界、缺基数或基数为零均返回 `none`，表示此项不出数。零基数拦截是输入校验。全称证明覆盖十档金额和正基数下随等级编号增大严格递减的关系。

## 已抵扣存货进项税额转出：增值税法第22条第3、4项至主表 0B04

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第22条第3、4项及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第19、24条；[税务总局公告2026年第24号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html)附件2主表（八）及附列资料（二）正表。仅处理同一境内非自然人一般纳税人、同一适用所属期的购进存货（不含固定资产），且对应进项税额已抵扣、未转出、可确知、正向整分，整批因已核实的非正常损失（2B03）或全批改用于集体福利（2B04）当期转出。一般项目 0B04 为 2B00 税额减 2C02 税额；本模型要求其余 2B 栏分别确认为零、2C02 确认为零。只在清单内对规范化税额批次编号查重，不判定业务事实、不替代跨期查重或归类。按实际成本计算、分摊、长期资产、负数转出与其他转出情形不在模型范围内；不代表这些情形依法不能填报。[Lean](../CnLaw/Semantics/Economic/Taxation/VatInputTransfer.lean) · `accepted_matches_form`、`accepted_no_duplicates`、`mismatch_rejected`

### 增值税正式新表一般计税主线

实现：`CnLaw.Semantics.VatGeneralMainline`。依据[国家税务总局公告 2026 年第 24 号及附件 1、2](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html)，限已核定的一般项目、一般计税、0B10 整栏为零的切片；附列资料（一）仅校验完整的 6%、9%、13% 普通内销无差额扣除、整分行。

## 病残津贴距法定退休年龄恰满五年的重新核算

核验版本为人社部发〔2024〕72号，自 2025 年 1 月 1 日起施行。法定退休年龄、符合条件的申请时点所对应的最低缴费年限、含视同缴费的累计缴费年限，以及第 2、10 条所需的参保与有效鉴定事实，均须先核定。模型使用已核定的整月边界，不对不足整月的时间自行舍入。第 14 条下按旧政策已领取病退、退职待遇的人不在模型内。[第 1–14 条语料](../corpus/disability_allowance_measures.md) · [中国政府网原文](https://app.www.gov.cn/govdata/gov/202410/19/520811/article.html) · [认领 #313](https://github.com/lean-cn-law/lean-cn-law/issues/313)

| 条款 | 核验规则 | Lean 定理 |
|---|---|---|
| 第 3 条第 1 款 | 申请时已满最低缴费年限、距法定退休年龄不超过 60 月且尚未到龄，按待遇领取地退休人员基本养老金办法。 | `initialRoute_article3_iff` |
| 第 4 条第 1 款 | 申请时已满最低缴费年限且剩余超过 60 月，按待遇领取地退休人员基础养老金办法。 | `initialRoute_article4_iff` |
| 第 4 条第 2 款及经办通知第（十四）项 | 同一笔第 4 条待遇持续领取至剩余 60 月时，按第 3 条重新核算，不再审核最低缴费年限。次月才按新标准发放。 | `continued_recalculate_iff`、`continued_article4_after_boundary` |
| 第 5 条 | 申请时未满最低缴费年限的，月标准仍按基础养老金办法，不因剩余 60 月而进入第 4 条重新核算。 | `initialRoute_article5_iff`、`continued_article5_no_switch` |

算例的最低缴费和实际累计缴费均为 180 月。参保人剩余 62 月时申请，同一笔待遇在剩余 61 月时按基础养老金办法，在剩余 60 月当月按基本养老金办法重新核算，并在剩余 59 月时按新标准发放。若首次申请就在剩余 60 月，直接适用第 3 条，并非对原待遇重新核算。模型只选计发办法，不计算待遇金额、调整比例、领取期限或停发时间。是否仍在领取由外部核定，不由剩余月数推出。这是规则核验，不登记为缺陷。[人社厅函〔2024〕177号第（四）、（十二）、（十四）项](https://rst.fujian.gov.cn/zw/zfxxgk/zfxxgkml/zyywgz/ldgx/202412/t20241231_6600888.htm) · [Lean 模型及算例](../CnLaw/Semantics/Social/Pension/DisabilityAllowance.lean)

## 增值税法第12、13条的税率边界

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第10、12、13条与[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第10条；只处理两个已核定且不同的普通正税率。分别核算指不同适用税率的销售额，不是分开发票；主要业务由外部事实认定。 [模型边界 / Scope](topics/economic/vat-rate-edges.md)

## 普通正税率境内销项额的精确复算

在税率已核定、无附表额外扣除的正向一般项目中，精确复算人民币不含税销售额乘 6%、9% 或 13%。不核定商品归类、不规定舍入，也不把乘法结果直接写入 0B01。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatDomesticOutput.lean) · [模型边界 / Scope](topics/economic/vat-domestic-output.md)

## 增值税法第16、22条：已核定专票与主表 0B02

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第16、22条；[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第11条、第12条第1项；[税务总局公告2026年第24号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html)附件2主表（六）及附列资料（二）正表。一般项目本期 0B02 为 2A00 税额减 2C01 税额。仅处理同一纳税人、同一适用所属期、金额为正且整分的境内非农产品专票；外部核实其归入 2A01、本期抵扣用途、一般项目资格、无跨期重复抵扣和资料完整，且其余 2A 税额与 2C01 确认均为零。不推定缺失为零，不处理红字、混合用途分摊或另行计算的 0B04 进项转出。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatInputCredit.lean) · `accepted_matches_form`、`accepted_no_duplicate_ids`、`rejected_iff`

## 民间借贷的借期内利息与逾期责任（第 24、28 条）

| 条款 | 核验规则 | Lean 模型 | 定理 |
|---|---|---|---|
| 《民间借贷司法解释》第24条 | 借期内未约定利息的，法院不支持付息请求。付息合意经解释仍不明时，双方均为自然人的，作同样处理；其余情形由法院结合合同和交易事实确定。已约定付息、只是计息单位或利率数额待查的，须另行认定。 | `RateAgreement`、`termInterest` | `termInterest_evidence_iff`、`termInterest_agreed_600` |
| 《民间借贷司法解释》第28条 | 自逾期还款之日起审查出借人的请求。约定了正的逾期利率时，模型转入第一款，须另行核对合同成立时四倍一年期 LPR 的上限；第二款在逾期利率未约定或约定不明时，区分参照逾期首日一年期 LPR 和沿用受保护的借期内利率。 | `overdueInterest`、`overdueInterestAt` | `overdueInterest_statutory_iff`、`overdueInterestAt_after_default`、`overdueInterest_agreement_regressions` |

先核实补充协议，解释借期内和逾期各自的约定。模型将明确仅限借期内的免息条款与逾期免息条款分别处理。若无逾期付息约定，前者仍允许出借人自逾期首日起主张参照当日一年期 LPR 的违约责任；明确约定逾期利率为零的，逾期利息按该约定免除。东阿法院的案例报道中，借条未载利息，文末法官提示另谈及约定无息借款；该提示供理解实务口径，现行利率依据见第二十八条。[《民法典》第676、680条](../corpus/civil_code_contracts.md) · [最高法公布的第24、28条](https://cicc.court.gov.cn/html/1/380/385/12844.html) · [东阿法院案例说明](https://www.sdcourt.gov.cn/lcdafy/370795/370801/44565375/index.html)

若经解释仍不能确定是否约定借期内付息，且没有可确定的逾期付息约定，已确认双方均为自然人时，模型参照逾期首日一年期 LPR。至少一方不是自然人，或身份待查时，先查明事实。若已明确约定借期内或逾期付息，只是不清楚说的是月利率还是年利率，则相应利率仍待认定。借期内正利率已查明、而逾期利率未约定或经解释仍不明时，沿用受合同成立时四倍一年期 LPR 限制的借期内利率。`overdueInterestAt` 分别按合同成立日和逾期首日查询报价，后续观察日只用于判断是否已经逾期。模型输出利率依据和起算日，金额还取决于本金和期间。[最高法网站《法答网精选答问》第三批问题一](https://www.court.gov.cn/zixun/xiangqing/428772.html) · [法答网关于逾期利率取值日的答疑（转载，问题 C2024120300095）](https://www.thepaper.cn/newsDetail_forward_33699075)

在长乐区法院 2022 年审理的一起案件中，两名自然人的欠条记载利息万分之十三，却未写明按日、月还是年计算。单凭欠条，`termInterestWithFinding` 和 `overdueInterestAtWithFinding` 均将该利率转交认定。法院将该约定认定为不明，对借期内利息请求不予支持。双方也没有约定逾期利率，法院依第二十八条第二款第一项自2022年7月2日起按年利率3.70%计付逾期利息。单独录入法院关于借期内利率的认定即可复核这两个结果。最高法2024年答疑指出，对自然人已经约定付息、只是计息单位不清的，可按交易习惯等证据认定利率。若查明了年利率，模型对其适用第二十五条上限。[长乐区法院一审判决（转载）](https://zh.wikisource.org/wiki/Special:PermanentLink/7725034) · [最高法2024年法答网答疑，问题一](https://www.court.gov.cn/zixun/xiangqing/428772.html) [两案复测脚本](../scripts/judgments/private_lending.lean)


## 《保险法》第五十六条：财产保险中的重复保险

本模型适用于普通财产保险。依《保险法》第一百八十二条，海上保险优先适用《海商法》的有关规定，另行审查。依第五十六条第四款，应查明至少有两份分别与不同保险人订立的有效合同，承保同一标的、同一保险利益及同一事故，且相应保险金额总和**超过**保险价值。模型保留各合同的投保人，另行记录事故发生时就重合标的享有保险利益的人及其利益基础。两者须逐单查证。若一单保货主的所有权利益、另一单仅保承运人的责任利益，即使货物和事故相同，两单也不构成重复保险。其余条件可能满足而保险利益待查时，暂缓认定。[第五十六条原文](../corpus/insurance_law_2015_article_56.md) · [《保险法》第十二、四十八条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211796/content.html)

上海金融法院审理的一起工程设备搬运案中，业主和搬运商分别投保，两单都将业主列为被保险人。法院查明，两单对本次事故中同一套传输腔室均足额承保业主的所有权利益，认定构成重复保险。02M保单有六家共保人，仍只计一份合同。055保单是另一份，计入后共两份。仅取02M首席保险人承保的设备价值的30%，加上055唯一保险人承保的100%，已知保额就达到设备价值的130%，足以核实超额。结算复核所用的保险人名册不完整，结果待核。法院对这套设备按每份合同各半分摊。法院另按合同免赔率和已付赔款确定保险人之间的摊赔额，模型对此不作自动核算。[上海金融法院二审判决](https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz)

逐单核实权益人及权益依据后填入 `Risk.interest`，任一待查时填 `none`。`Portfolio.policyCount` 单独记录重合范围内不同有效合同的份数。一份合同由多家共保人共同承保时只计一份；份数待查时填 `none`。

核实属于同一风险的已知保额小计若已超过保险价值，即可确认超额。小计未超过时，须查齐才可排除超额。模型待全部承保人（含未被索赔者）查齐后，再以完整分母计算份额。已知名单不全、完整性不明、适用制度或承保事实待查，均暂缓结算。完整名单的总额等于保险价值时不构成重复保险。

依2026年5月1日起施行的《海商法》第二百五十一条，除合同另有约定外，被保险人可以向任何保险人索赔，合计受偿以标的受损价值为限；保险人支付超过其按保额比例应负担的金额时，可以向未足额负担者追偿。[《海商法》第二百五十一条](https://www.ssf.gov.cn/portal/rootfiles/2025/12/10/1767095839072960-1767095839080717.pdf#page=71)

应先逐份按第五十五条等规定查明有效保额，再将同一保险人的同一风险保额归并为一行。模型不将归并数自动截断至保险价值。保险人编号重复、保额为零，或保险价值为零却录入正的有效保额，须纠正数据。第二款的上限约束各保险人**合计赔款**，合同另有分摊约定时也适用。总赔款已核定且未超过保险价值，有适用的约定则依约分摊，否则各保险人按其有效保额占全部有效保额的比例承担。应赔总额或适用的条款待查时不出具分摊额。第一款的通知义务和第三款赋予投保人就超额部分请求各保险人按比例返还保险费的权利另行处理。[模型与定理](../CnLaw/Semantics/CivilCommercial/Insurance/DoubleInsurance.lean)

保险价值100万元，保额分别为80万元和40万元，已核定应赔60万元时，法定分摊额分别为40万元和20万元。第二份保额降至20万元时，合计恰等于保险价值。 `two_insurer_awards` 与 `definition_boundaries` 核验上述两例。 `statutory_conserves` 证明任意数量保险人的分摊额合计等于已核定应赔总额。 `fractional_fen` 核验一分钱由两家等额承保的保险人分摊时，各负担精确的二分之一分，尚未作支付取整。

## 法学复核后如何验证一个具体结论

先确定待比较的事实、日期、适用地区和需要由有权机关确认的条件。`Candidate.eligibleAt` 同时检查候选解释的复核状态、依据的生效区间及对该案的适用性。`ConclusionAt` 要求至少有一条可适用的解释，并检查**所有**这类解释对该案是否给出同一结论。适用面只覆盖一部分案件的地方规则或特别规则，也会参与它所覆盖的个案。

首个实际回归来自公司法 #160、#169。模型按登记机关办理变更登记的日期选取材料规范。该日期与股东会作出决议的日期可以不同。对 2026 年 5 月 1 日前办理的登记，这组候选保留待查。自该日起，用同一组候选可复验扣除失权股权后的表决结果，章程另有规定时沿用已核实的章程输入。核验的是给定依据与事实下的表决条件。[公司法证明](../CnLaw/Semantics/CivilCommercial/Company/Basic.lean) · [通用比较](../CnLaw/Kernel/Interpretation.lean) [总局通知第二部分第（一）项](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/djzcj/art/2026/art_3321d681741f48cfa3a8e6ef4b15cccd.html) · [附件二第 9 页](https://www.samr.gov.cn/cms_files/filemanager/1647978232/attach/20261/b16a7109d54e4cf6aff0a2b893ef6fc7.pdf#page=9)

## 单位未依法缴纳工伤保险费时的基金先行支付

| 条款 | 核验规则 | Lean 定义与定理 |
|---|---|---|
| 《社会保险法》第 41 条第 1 款、办法第 6 条 | 已认定工伤且单位未依法缴费，单位先依法支付待遇，不以书面申请或催告为前提。先行支付申请由职工或其近亲属持认定决定书及有关材料书面提出，并符合第 6 条第 2 款四项情形之一。是否符合由经办核实，不把仲裁或诉讼设为共同前提。 | `employerDuty`、`employer_duty_iff`、`application_boundaries` |
| 办法第 7–8 条 | 经办机构收到合格申请后应在 3 个工作日内发书面催告，要求单位在 5 个工作日内核实并依法支付，并告知先行支付后的偿还责任。期限届满未按时足额支付，基金仅先行支付核定基金项目中仍未支付的金额，不垫付单位专属项目。 | `notice_boundaries`、`payment_window_boundary`、`advance_due_iff`、`no_duplicate_or_zero_advance` |
| 《社会保险法》第 41 条第 2 款、办法第 7 条与第 13 条 | 实际先行支付后，单位负偿还义务，经办机构应责令其在 10 日内偿还。单位逾期未偿的，可依法按第 63 条追偿。模型输出责令单位在 10 日内偿还实际先行支付金额的分支，不表示已经责令、执行或追回。 | `assessRepayment`、`disbursement_unconfirmed_or_zero`、`repayment_principal_iff` |

复用 2018 年 12 月 29 日修正生效的《社会保险法》。办法原自 2011 年 7 月 1 日施行，本库收录人社部令第 38 号自 2018 年 12 月 14 日修订生效的第 1–18 条正文。该决定改动办法第 4 条，未改动第 6–8 条。第 8 条所涉项目以依法核定结果为输入，参照《社会保险法》第 38、39 条及《工伤保险条例》的待遇规则，不由模型自行分类或计价。[法律语料](../corpus/social_insurance_law.md) · [办法语料](../corpus/social_insurance_fund_advance_measures.md) · [国家税务总局修订文本](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5192939/content.html) · [人社部第 38 号令](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190103_780736.html) · [《工伤保险条例》](https://www.court.gov.cn/shenpan/xiangqing/2182.html)

模型在同批基金项目尚未先行支付时，按整数分记录原核定额及单位实付中逐项目核实可冲抵该项待遇的金额合计。同批内一项的超付不得径行抵另一项欠付，实付归属或单项超付的处理未核实则待核。其他所需事实缺失或合计冲抵额超过核定额时也待核。催告以经核实可据以计算期限的书面催告为前提，只比较已完整届满的付款工作日，不自行推算送达、节假日或催告迟发的后果。模型不处理第三人致伤、工伤认定期限、补缴后的新发生费用、跨基金结算、迟延受偿后的退款或实际追偿执行。[模型与定理](../CnLaw/Semantics/Social/WorkInjury/FundAdvance.lean) · [认领 #374](https://github.com/lean-cn-law/lean-cn-law/issues/374)

验收例中，已认定工伤、已收到合格申请，核定基金项目为 6,000 元。单位在催告期限内足额支付，基金不重复支付。到期且在首次先行支付前仍分文未付，基金应先行支付 6,000 元。实际支付后，经办机构才应责令单位在 10 日内偿还 6,000 元。若只差 1 分，且该差额已归入同一批基金项目，到期仅先行支付 1 分。`acceptance_examples` 和 `one_fen_shortfall` 核验这些边界。

## 职业培训等补贴的证书与办结期限

[《社会保险经办条例》（国务院令第765号）](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html)于2023年7月21日通过，8月16日公布，12月1日起施行。《社会保险经办条例》第24条第2款涉及医保费，第3款适用于本题所核的个人在社会保险经办范围内申领职业培训等补贴。依第31条，要求身份证件以外的证明材料须有法律、法规和国务院决定依据。依[《国务院关于在线政务服务的若干规定》第7条](https://xzfg.moj.gov.cn/front/law/detail?LawID=445)，在线办理时，能通过数据共享获得的信息不得要求另行提供。

职业资格证书、职业技能等级证书各记录本次所依据的一份，含依法调取的证书。`supplied` 区分两类均无与已有证书，待审、未通过和通过均计作已有。经办机构应当审核证书，`verified` 要求至少一类审核通过。互换两类记录不改变这两项结果。仅有待审证书时，尚不能确认审核通过，也不据此拒付。

经办机构自收到申请之日起10个工作日内办结。`timing` 使用按适用日历核定的工作日计数，独立于审核结果。收件前未起算，计数为零或第10个工作日内办结均按期，第10个工作日届满仍未办结已超期，第11个工作日办结逾期。`verifiedAndTimely` 合核证书通过与按期办结。节假日换算、补正对期限的影响、补贴资格和到账时间均另核。 [第24条第3款](../corpus/social_insurance_administration_article_24.md#L13) · [Lean](../CnLaw/Semantics/Social/Employment/TrainingSubsidy.lean)

## 失业原因与重新就业后的缴费留存

[《社会保险法》](https://jiangsu.chinatax.gov.cn/art/2018/12/29/art_23636_1723.html)（2018年12月29日修正施行）[第45条](../corpus/social_insurance_law.md#L207-L213)，[实施《中华人民共和国社会保险法》若干规定](https://www.mct.gov.cn/preview/whhlyqyzcxxfw/zhgl/202105/t20210513_924442.html)（人社部令第13号，2011年7月1日施行）[第13、14条](../corpus/social_insurance_law_implementation.md#L53-L67)。[ContributionRetention](../CnLaw/Semantics/Social/UnemploymentInsurance/ContributionRetention.lean) 只按已核实的法律事由和缴费记录判断本轮新增资格。

- `involuntary` 覆盖第13条六项。劳动合同法第44条仅取第（一）、（四）、（五）项，单位依第39至41条解除及第13条第（四）项的聘用合同、辞退等情形分别列入。第36条协商解除须核对提出方。劳动者依第38条解除单列。其他法律、法规、规章依据另核，提出方不明且未确认其他依据时待核（`mutual_proposal`、`unresolved_reason_iff`、`excluded_iff`）。
- `months` 限已重新就业并参保。上次因不符合条件而保留的缴费与新增缴费累计。上次领金后重新就业则重新计算。仅凭未领取不能认定留存。按单位与本人共同缴费满12个月、非因本人意愿中断就业、已失业登记且有求职要求核验（`prior_paths`、`eligible_iff`、`ineligible_iff`、`threshold_crossing`）。
- `retainedClaim` 限上次不符合条件且无任何旧待遇余额，向下节的期限模型传入累计缴费及中断就业事由。若本轮符合且地方核定新增月数有效，合计可领月数等于核定新增月数（`no_double_count`）。不处理缴费折算、旧待遇续领或地方标准。

## 重新就业后再次失业的失业保险金期限

| 条款 | 核验规则 | Lean 定义与定理 |
|---|---|---|
| 《社会保险法》第 45 条 | 本轮新增资格要求重新计算的缴费满 12 月、非因本人意愿中断就业、已登记且有求职要求。 | `assess`、`eligibility_missing`、`eligibility_failed` |
| 《社会保险法》第 46 条、《失业保险条例》第 17 条 | 本轮缴费满 12／60／120 月分别进入 12／18／24 月国家上限档。核定新增不是上限本身。以本轮实际核定月数和旧余额相加，满 24 月按 24 月计。 | `nationalCeiling_tiers`、`nationalCeiling_monotone`、`new_award_exact`、`combinedMonths_boundary` |
| 《社会保险法》第 51 条第 1 项、《失业保险金申领发放办法》第 15 条第 2 项 | 领金期间重新就业时停止当期支付，但不注销前次应领未领余额。就业不满一年又失业且本轮缴费也不足一年时，经核实可续领旧余额，没有本轮新增。 | `balanceOnReemployment_some_iff`、`short_reemployment_exact`、`short_route_needs_review` |

语料分别锁定 2018 年 12 月 29 日修正生效的《社会保险法》、1999 年 1 月 22 日公布施行的《失业保险条例》、2024 年 6 月 14 日第三次修订生效的《失业保险金申领发放办法》。办法语料收录第 1 至 30 条正文，不含申领表和附录转引。第 46 条规定合并计算，第 17 条和办法第 15 条第 2 项用的是允许合并的表述。模型按第 46 条处理已核实的合并资格和月数，不把下位规范的表述建模为任意拒绝合并的权力。[法律语料](../corpus/social_insurance_law.md) · [全国人大常委会公报](https://wb.flk.npc.gov.cn/flfg/PDF/83b885a4998e4f34a6a8769abff572d2.pdf#page=1) · [条例语料](../corpus/unemployment_insurance_regulation.md) · [办法语料](../corpus/unemployment_benefit_measures.md) · [人社部第 15 条](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202406/P020240618570561406526.pdf#page=5)

模型用整数月分别记录本轮缴费、前次应领未领余额、本轮实际核定新增，以及短期续领所需的再就业时长。国家上限不替代地方核定。例如北京满一年不足两年的期限为 3 个月，低于国家 12 个月上限。短期续领路径沿用非自愿失业、登记和求职的已核实事实，不要求填入新增核定；不把缴费不足 12 月单独视为满足就业不足一年的证据。所需事实缺失或旧余额超过 24 月时待核。新增路径上，核定缺失、为零或超出国家档位时待核。短期路径接受录入零月，但录入正的新增核定与缴费不足 12 月不相容，仍须待核。已知不满足模型的支付条件不表示旧余额灭失。模型不处理地方核定公式、申请受理顺序、给付金额或临近退休延长待遇。[北京第 17 条](https://www.beijing.gov.cn/gongkai/zfxxgk/zc/gz/202112/t20211218_2564328.html) · [江门人社续领说明](https://www.jiangmen.gov.cn/bmpd/jmsrlzyhshbzj/zwgk/gzdt/content/post_3153045.html) · [人社厅发〔2024〕60 号第二、三部分](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5237784/content.html)

本轮缴费应填经办核实后可计入的月数，而不是原始在职记录。跨省转移接续、留存缴费或视同缴费须依适用规则先核实，模型不推算这些折算或累计结果。[人社厅发〔2021〕85 号第一条第（三）项](https://chinajob.mohrss.gov.cn/h5/c/2021-12-29/337253.shtml)

机检算例不涉及上述调整。原核定 12 月、已领 5 月，领金期间重新就业并缴费 11 月后再次非自愿失业，登记和求职已核实，新增为 0、可续领 7 月。本轮缴费满 60 月且实际核定新增 18 月时，旧余额 6 月恰好到顶，7 月触发截断，两者合并后均可领 24 月。封顶只确定本次合计可领期限，不决定截去的月数归属于哪一部分。[Lean 模型和算例](../CnLaw/Semantics/Social/UnemploymentInsurance/BenefitDuration.lean)

## 港澳台受雇人员的分险种参保选择

[《香港澳门台湾居民在内地（大陆）参加社会保险暂行办法》](https://www.nhsa.gov.cn/art/2019/11/30/art_104_6466.html)（人力资源社会保障部、国家医疗保障局令第41号，2019年11月29日公布，依第十五条自2020年1月1日起施行）。[Lean 模型](../CnLaw/Semantics/Social/SocialInsurance/HmtEmployeeInsurance.lean)按该版本核验。

- 第一条、第二条第一款。香港、澳门特别行政区居民中的中国公民和台湾地区居民，由在内地（大陆）依法注册或者登记的用人单位依法聘用、招用，原则上应参加五险。任一范围条件明确不符即退出本路径，无明确不符但资料不全则待核（`excluded`、`scope_pending`）。
- 第十二条。在上述范围内，有适用于所问事项的具体安排，按相关规定办理。是否适用尚未查明则待核（`arrangement_priority`）。
- 第十一条。无适用具体安排时，已在当地参保、继续保留关系、持相关授权机构出具的证明，本人可选择不参加职工基本养老保险和失业保险。模型将本人行使选择与资格事实分开（`mayOmit_iff`）。上述任一项明确为否，包括本人选择继续参保，五险均应参加（`all_required`、`terminated`）。无明确否定但信息不全时，两险待核（`election_pending`）。职工基本医疗保险、工伤保险和生育保险始终应参加（`three_required`）。

仅核验两险一并选择的情形，不推断能否单独选择其中一险，不鉴定证明真伪，不分配缴费份额，不覆盖第二条其他参保路径。

## 非因工死亡遗属待遇的五年门槛

《企业职工基本养老保险遗属待遇暂行办法》由人力资源社会保障部、财政部以人社部发〔2021〕18 号于 2021 年 2 月 26 日印发，自 2021 年 9 月 1 日起施行。语料收录第 1–10 条正文，不纳入吉林省转发通知。模型以第 2、3 条的一次性待遇和第 10 条的施行边界为前提，只复算已核实适用本办法的在职参保人员（含灵活就业等个人参保）因病或非因工死亡时的金额。退休人员、工亡待遇、旧案过渡、待遇地、申领资格及养老保险个人账户余额继承均不在模型内。[仓内语料](../corpus/enterprise_pension_survivor_measures.md) · [吉林省政府官方附件](https://xxgk.jl.gov.cn/PDFfile/202111/8305102.pdf#page=2) · [印发通知转载](https://www.xjnlk.gov.cn/xjnlk/c114584/202607/8a58d875e1794183b8c80c41851e89a9.shtml)

| 法条 | 模型边界 | 公开定理 |
|---|---|---|
| 第 4 条 | 以死亡时本省上一年度城镇居民月人均可支配收入为基数，名义丧葬补助金为基数的 2 倍。 | `assessment_nominal` |
| 第 5 条第（一）项及末款 | 缴费含已核定的实际和视同缴费月数。未满 60 月发 3 个月，60–119 月发 6 个月，120–180 月发 9 个月。超过 180 月时，每多缴 1 个月增加 1/12 个计发月，满 360 月达到抚恤金 24 个月上限。 | `pension_tiers`、`pension_extra_month`、`pension_max_iff` |
| 第 6 条 | 未满 60 月时，按两项名义合计与法定个人缴费额取较小值。个人参保以计入个人账户的缴费部分为限，不是账户余额。满 60 月不再读取该项上限。不推断封顶后各项实发金额。 | `assess_under_five`、`cap_boundary`、`assess_at_least_five`、`five_year_boundary` |

金额输入为整数分；不足整年的增量按精确比例计算，金额结果以 1/12 分为单位。甘肃省白银市平川区人社局公布的在职算例采用不足整年按月除以 12 的比例，吉林省在职对照表说明第 3 项另注明保留两位小数。本模型保留取整前精确值，不代替属地经办的取整或认定。人社厅函〔2023〕61 号的未转移跨省缴费经办事项，参见粤人社规〔2024〕17 号第 42 条，模型直接使用已核定的月数和金额。适用范围未确认、月数或有效基数缺失、基数为零，或不足五年却缺少个人缴费上限时，返回待核而不是零待遇。核实的零上限与缺失上限分开处理。[平川区按月折算算例](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qrsj/fdzdgknr/sbxx/art/2023/art_56994cf44f0a4ebfbab0539a0393335f.html) · [吉林在职对照表说明第 3、4 项](https://xxgk.jl.gov.cn/zcbm/fgw_97992/xxgkmlqy/202112/P020211214573626762650.pdf#page=2) · [广东经办规程第 42 条](https://www.jiangmen.gov.cn/jmshbj/gkmlpt/content/3/3170/post_3170813.html)

**机检算例。** 月计发基数 4,000 元，个人累计缴费 12,000 元。59 个月的名义合计为 20,000 元，封顶后合计 12,000 元。满 60 个月时，丧葬补助金 8,000 元，抚恤金 24,000 元，合计 32,000 元，不受 12,000 元缴费额限制。在固定正基数下，第 59 到第 60 个月必然增加合计待遇。这是明文制度阶梯的规则核验，未认定为立法缺陷。[Lean 模型与定理](../CnLaw/Semantics/Social/Pension/NonWorkDeathSurvivorBenefits.lean) · [认领 #314](https://github.com/lean-cn-law/lean-cn-law/issues/314)

## 工亡抚恤金首次核定的地区差异

[#171](https://github.com/lean-cn-law/lean-cn-law/issues/171) 给出了同一家庭在不同地区的分配差异。模型限定于资格、经办地、适用版本和计发基数均已核定的配偶及普通受供养子女，且初算到达或超过全国上限。按全国条例的普通比例初算，配偶占 40%，其他亲属每人占 30%。[《工伤保险条例》第 39 条](https://www.court.gov.cn/shenpan/xiangqing/2182.html)

| 首次核定口径 | 月基数 13,000 元，配偶及三名子女 |
| --- | --- |
| 广东按比例压缩 | 配偶 4,000 元，每名子女 3,000 元 |
| 山西平均扣减超额 | 配偶 4,225 元，每名子女 2,925 元 |
| 陕西先核配偶，其余均分 | 配偶 5,200 元，每名子女 2,600 元 |

三种算法均以精确分数计算，证明一名配偶与至少两名子女的适用场景下总额守恒。只有两名子女时，三地算例均回到 5,200、3,900、3,900 元。用 `ConclusionAt` 比较时，地区未知则保留待查。该结果用于复核经办口径的差异。地方规则的授权范围及分数尾差的实际处理仍是法学复核事项。[广东第 152 条及第 210 条](https://www.shantou.gov.cn/stsshbxjj/zwgk/sbzc/gfxwj/content/post_2455534.html) · [山西第五部分第（三）项](https://rst.shanxi.gov.cn/zwyw/zcfg/bmwj/202301/t20230131_7894880.shtml) · [陕西第 80 条](https://www.shaanxi.gov.cn/zfxxgk/zfgb/2025/d4q/202504/P020250424578720819580.pdf#page=34) · [印发日期](https://www.shaanxi.gov.cn/zfxxgk/zfgb/2025/d4q/202504/P020250424578720819580.pdf#page=18) · [施行条款（第 165 条）](https://www.shaanxi.gov.cn/zfxxgk/zfgb/2025/d4q/202504/P020250424578720819580.pdf#page=46) · [Lean 证明](../CnLaw/Semantics/Social/WorkInjury/SurvivorPension.lean)

## 债权转让后的抵销依据

《民法典》第 549 条第（一）项同时检查两项事实。债务人接到转让通知时已对让与人享有债权，且该债权先于或同时于转让债权到期，才具备该项依据。第（二）项以两笔债权产生于同一合同为独立依据。模型输入已经核定的有效转让、通知送达及两笔债权的存在，两笔债权的到期时点采用同一时间轴。一般抵销要件及行使抵销通知的效力另按第 568 条和合同编通则解释第 55 条等规定核实。[《民法典》第 549、568 条](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [合同编通则解释第 55 条](https://www.court.gov.cn/zixun/xiangqing/419382.html)

在 `maturity_boundary_example` 中，债务人接到转让通知时已持有反向债权，转让债权在第 10 日到期。两笔债权产生于不同合同时，反向债权第 10 日同一时点到期便具备第（一）项依据，第 11 日到期则两项依据均不成立。保持第 11 日，核实两笔债权来自同一合同后即具备第（二）项依据。全称定理验证任一项成立即可支持、两项均被排除才作否定、其余情形留待核验。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Contracts/AssignedClaimSetoff.lean) · [认领 #386](https://github.com/lean-cn-law/lean-cn-law/issues/386)

## 夫妻共同债务的认定与排除

模型核验第三人主张夫妻共同债务时《民法典》第 1064 条两款与《最高人民法院关于适用〈中华人民共和国民法典〉婚姻家庭编的解释（一）》（法释〔2020〕22 号）第 34 条两款的衔接。两份文本均自 2021 年 1 月 1 日施行。[《民法典》第 1064 条](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [婚姻家庭编解释（一）第 34 条](https://www.court.gov.cn/fabu/xiangqing/282071.html)

| 已认定的事实 | 核验结果 |
| --- | --- |
| 双方共同签名、一方事后追认或其他共同意思表示 | 第 1064 条第 1 款的共同意思表示分支具备认定依据 |
| 婚内以个人名义为家庭日常生活需要举债 | 第 1064 条第 1 款的日常生活需要分支具备认定依据 |
| 婚内个人名义举债超出家庭日常生活需要 | 当且仅当债权人证明用于夫妻共同生活、共同生产经营或基于双方共同意思表示，才具备共同债务认定依据 |
| 一方与第三人串通虚构债务，或一方从事违法犯罪活动中所负债务 | 第 34 条对应的排除情形成立时，第三人的共同债务请求不受支持 |

第 1064 条第 2 款的三项事由各自记录已证明、核验结束未证明或待核验。任一项已证明即具备共同债务认定依据。三项均核验结束且均未证明时，依据不足。没有已证明的事由且至少一项待核验时，结果仍为待核验。三条全称定理覆盖这三种结论与全部证据组合。

`joint_business_evidence_pending_boundary` 复算同一笔婚内个人名义举借、已认定超出日常生活需要的债务。共同生活用途和共同意思表示均已核验且未证明时，共同生产经营用途从待核验变为已证明，结果由待核验变为具备认定依据。`art34_ground_controls` 核验第 34 条任一排除情形优先于所有第 1064 条分支，包括证据待核验的分支。家庭日常生活需要范围或第 34 条的审查尚待认定时，模型保留对应的未决状态。适用范围为共同债务资格，基础债务的效力和具体清偿责任须另行认定。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Family/SpousalJointDebt.lean) · [认领 #235](https://github.com/lean-cn-law/lean-cn-law/issues/235)

## 夫妻财产约定未覆盖的项目

甲婚内取得工资 8 万元、人身损害赔偿 3 万元，另依遗嘱继承 5 万元，遗嘱确定只归甲。无约定时，工资为共同财产，后两项合计 8 万元归甲个人。双方仅就工资有效书面约定各自所有时，共同财产为 0，甲个人财产为 16 万元。若工资条款不明确，则工资仍按法定规则归双方共同所有。

[《民法典》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行）第 1065 条第一、二款允许部分各自所有、部分共同所有。模型按独立财产部分适用对双方有约束力的明确书面约定。每项未约定或约定不明确时，依第 1062 条第一款第一、四项及第 1063 条第一至三项分类。婚内工资、奖金、劳务报酬和普通继承、受赠财产归共同所有。遗嘱或赠与合同确定只归一方的财产、一方婚前财产及因人身损害获得的赔偿或补偿归该方个人。

只判夫妻内部权属。输入须已查明取得人、来源及约定效力，清单各项编号唯一、无重叠、无混同。排除父母购房出资等特别情形、对外债务和离婚分割。参见婚姻家庭编[解释（一）](https://www.court.gov.cn/zixun/xiangqing/282071.html)第 29、31 条（2021 年 1 月 1 日施行）及[解释（二）](https://www.court.gov.cn/zixun/xiangqing/452771.html)第 8 条（2025 年 2 月 1 日施行）。

[Lean 模型](../CnLaw/Semantics/CivilCommercial/Family/SpousalProperty.lean)中，`conservation` 证明共同、甲个人、乙个人三类金额之和等于任意清单逐行金额之和（分），不检查重复录入。`other_item` 和 `unaffected_totals` 证明变更一个编号的约定不影响其他编号的分类，也不改变未含该编号的清单汇总。

## 第三人致伤与工伤保险待遇

法释〔2014〕9号自2014年9月1日起施行。第八条处理职工因第三人原因受伤后，职工或者其近亲属有关工伤认定与待遇的请求。模型以致伤原因、诉讼经过、收款和医疗费归属的查明结果为输入。[最高人民法院公布文本](https://www.court.gov.cn/fabu/xiangqing/6775.html) · [归档条文](../corpus/work_injury_admin_interp.md) · [模型与定理](../CnLaw/Semantics/Social/WorkInjury/ThirdPartyRecognitionAndBenefits.lean)

| 款次 | 审查问题 | 法律后果 |
|---|---|---|
| 第一款 | 行政部门是否以职工或其近亲属已起诉第三人或已获民事赔偿为由，不予受理申请或不予认定工伤？ | 所称事实属实，该理由依法不足；查明不实，理由与证据矛盾；尚未查明，需补充证据。确属其他理由时另行审查。工伤认定仍须审查其他要件。 |
| 第二款 | 行政部门已作出工伤认定，职工或其近亲属是否起诉请求经办机构支付待遇？ | 查明未起诉第三人**或者**尚未获得民事赔偿，法院即应支持请求。若两项均待查，或已起诉并获赔，该款本身不能确定请求结果。待遇项目与金额另行核定。 |
| 第三款 | 经办机构是否以职工或其近亲属已起诉致伤第三人为由拒付工伤待遇？ | 确已起诉，法院不支持该理由，第三人已实际支付的医疗费用除外；查明未起诉，理由与事实矛盾；起诉情况不明，待查。其他拒付理由另行审查。 |

例如，第三人或代其付款的保险人直接向医院支付4,000元，凭证能核对到职工的同一笔1万元账单，第三款例外就覆盖4,000元，余下6,000元仍须按待遇条件核验。医院收款本身不能确定职工或近亲属已获民事赔偿。有赔偿判决且查明该账单尚未支付时，例外金额为零。实付或款项归属不明、归入该笔费用的金额超过账单时，须核对证据。其他损失的赔款不计入该笔医疗费。

两件公开裁判说明第三款的适用边界。枣庄案判令经办机构在60日内审核并支付，公开报道未列出实付款如何分配到各笔账单。金川案的经办机构因已获民事赔偿而扣减伤残待遇，该扣减理由须另行审查。判例脚本分别核对这两项边界。[判例回放与来源](../scripts/judgments/third_party_work_injury.lean)

## 固定期限劳动合同的试用期上限与超期赔偿

模型复用 `maxProbationMonths` 核验《劳动合同法》2012 年修正本第 19 条第 1 款的试用期上限。依第 83 条，按实际履行的超期整月数乘以试用期满月工资计算赔偿，金额以整数分表示。适用场景为同一单位的全日制固定期限劳动合同，合同期限与首次试用期均已分别约定，期限和实际履行期间均已核定为整月。实际履行超过约定试用期或合同期限、合同期限或工资基数缺乏正值时，计算结果保留待核。[《劳动合同法》第 19、83 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html-0)

| 合同期限 | 约定试用期 | 已履行试用期 | 法定上限 | 第 83 条赔偿金 |
| --- | ---: | ---: | ---: | ---: |
| 11 个月 | 2 个月 | 2 个月 | 1 个月 | 8,000 元 |
| 12 个月 | 2 个月 | 2 个月 | 2 个月 | 0 元 |
| 11 个月 | 2 个月 | 1 个月 | 1 个月 | 0 元 |

三个算例的试用期满月工资均已核定为 8,000 元。`art83_compensation_exact` 核验精确金额，`art83_zero_iff` 证明有效输入下，实际履行恰好达到或低于法定上限时金额为零。`art83_unperformed_agreement_irrelevant` 证明实际履行量相同、均未超出各自约定时，只改变约定的试用期时长不改变赔偿。期限、工资基数和实际履行事实由外部核定。[Lean 模型](../CnLaw/Semantics/Social/LaborContract/ProbationOverrun.lean) · [认领 #330](https://github.com/lean-cn-law/lean-cn-law/issues/330)

## 企业职工同年度换单位的年休假折算

《职工带薪年休假条例》（国务院令第514号，2008年1月1日起施行）第3条设定5、10、15天档。《企业职工带薪年休假实施办法》（人力资源和社会保障部令第1号，2008年9月18日起施行）第5条以新单位当年剩余日历天数折算可休天数，第12条以原单位当年已过日历天数折算并扣减已安排天数，计算离职未休年休假的计薪天数。两条均以365为分母并舍去不满整天的部分。第12条第3款保留已安排的超额天数，第13条保留较高标准。`termination_pay_exact` 验证先扣减再取整的精确算式，`termination_pay_zero_iff` 和 `termination_accounted_days` 核验零结算及已安排天数的边界。[《条例》](../corpus/annual_leave_regulation.md) · [《实施办法》](../corpus/annual_leave_measures.md) · [模型与定理](../CnLaw/Semantics/Social/LaborContract/AnnualLeave.lean)

`five_day_band_split` 核验平年、全年连续就业、年内只换一次单位、全年处于5天档的每个切分点。原单位日历日数为73、146、219或292时，两段折算整天数之和为5，其余切分点为4。原单位工作151天并已休2天时，离职时另付工资报酬的计薪天数为0。新单位的214天折算为2天，安排并休完这2天时，全年实际休4天。实际休假天数须依据安排与休假记录判断。[验收线索 #170](https://github.com/lean-cn-law/lean-cn-law/issues/170)

人社厅函〔2009〕149号释明跨单位连续工作资格和累计工作时间。芜湖人社问答和中国就业网刊载的北仑仲裁案例分别说明资格与折算，但在2026年12月11日核对的这几份材料中未见同年度跨单位承接小数余量的规则。一天差额在此作为算术边界记录，补休或付款责任及其法学定性仍待复核。[人社部复函（江苏人社厅转发）](https://jshrss.jiangsu.gov.cn/art/2009/11/19/art_77279_9074962.html) · [芜湖人社问答](https://rsj.wuhu.gov.cn/ztzl/rsfy/8467328.html) · [中国就业网案例](https://chinajob.mohrss.gov.cn/c/2021-11-09/329686.shtml)

## 上海长护险的参保范围与待遇条件

[《上海市长期护理保险试点办法》](https://www.shanghai.gov.cn/202602bgtwj/20260122/83a46aaeed2448e4a54666ceb3d663df.html)（沪府办规〔2025〕19号，2025年12月27日印发）第26条规定的有效期为2026年1月1日至2027年12月31日，含首尾两日。[Lean 模型](../CnLaw/Semantics/Social/MedicalInsurance/ShanghaiLongTermCare.lean)以同一核验日已查明的事实为输入。两年均为完整公历年，故 `evaluate` 仅需年份即可判定版本，期外返回 `none`（`in_version`、`outside_version_iff`）。

| 条款 | 核验内容 | 定理 |
|---|---|---|
| 第3条第（一）、（二）项 | 上海职工医保人员（第一类）均应参加长护险。上海城乡居民医保人员中，满60周岁者（第二类）应参加长护险。其余人员不在本条范围内。 | `participation_iff`、`under_sixty` |
| 第8条第3款 | 第一类人员须满60周岁且已按规定办理申领基本养老金手续，第二类人员已满足年龄要求。只判断应提出需求评估申请的人员范围。 | `application_iff` |
| 第13条第1款 | 复用上述人员条件，另核长护险实际参保及有效评估二至六级。第3条不能代替第5条登记缴费事实。 | `eligibility_iff`、`not_enrolled`、`scheme_comparison`、`boundary_pair` |
| 第13条第1款的评估条件 | 缺失、已失效、已被替代或等级不在闭区间内的结论均不能作为依据。 | `assessment_iff`、`expired`、`grade_bounds` |

评估状态由外部核定。[沪医保规〔2026〕3号](https://ybj.sh.gov.cn/cmsres/82/82d2d4801aff4efaa053be8d042fd039/02dff682c07d24e95f0cd0fd438075bc.pdf)第七、八、十二部分（2026年5月15日至2028年5月14日）规定，评估对象应在届满前60日内向社区事务受理中心书面申请期末评估。在原有效期内申请期末评估的，原结论有效期顺延，原待遇继续。状态评估期间也继续享受原待遇。新结论生效后，原结论自动失效。依法延续时输入 `extended`，旧结论被替代后应另核新结论。模型不倒用该细则，也不从原截止日推算实际失效日。第14至16条的服务条件与第18条的费用排除另核。

## 跨省就业后的基本养老金领取地

《城镇企业职工基本养老保险关系转移接续暂行办法》（国办发〔2009〕66号）自2010年1月1日起施行。第五条区分基本养老保险关系的转移与临时缴费账户的设立，第六条用于确定已达到待遇领取条件的参保人的省级待遇领取地。[政府公布文本](https://www.beijing.gov.cn/zhengce/gwywj/201001/t20100101_781119.html) · [锁定语料](../corpus/pension_transfer_measures.md) · [Lean 模型](../CnLaw/Semantics/Social/Pension/BenefitLocation.lean) · [#301](https://github.com/lean-cn-law/lean-cn-law/issues/301)

| 条款 | 核验规则 | Lean 定理 |
|---|---|---|
| 第五条第（一）至（三）项 | 返回户籍地就业参保，或者已核实符合批准调动例外，均转移关系。对在非户籍地新参保且适用年龄规则的人员，男满50周岁或女满40周岁时，基本关系留在原参保地，新地只设临时账户。未满相应年龄则转移关系。 | `placement_at_household`、`placement_for_approved_transfer`、`placement_retains_iff`、`placement_age_boundary`、`temporary_keeps_original`、`transfer_moves_relationship` |
| 第六条第（一）项 | 基本关系在户籍地，由户籍地办理，不以当地满120个月为条件。 | `resolve_household` |
| 第六条第（二）项 | 基本关系不在户籍地，且当前关系所在地累计缴费满120个月，由当前关系所在地办理。 | `resolve_current`、`current_119_120` |
| 第六条第（三）项 | 当前关系在非户籍地且当地不满120个月，按时间由近及远查找第一个累计满120个月的原参保省份。 | `resolve_former_iff`、`abc_chooses_b_then_c` |
| 第六条第（四）项 | 当前关系在非户籍地且所有候选省份均不满120个月，归集到户籍地，即使户籍地没有参保记录。 | `resolve_fallback_iff`、`resolve_empty_history` |
| 人社部发〔2010〕70号附件第四点 | 已核实没有一般关系且至少有一个临时缴费账户的，由户籍地归集归并，并在办理转入手续时登记参保信息。一般关系状况待查时不得走此分支。 | `resolveBenefit_temporaryOnly`、`resolveBenefit_unverified_relationship` |
| 同附件第五点 | 达到待遇领取条件后、办理手续前迁户籍，按达到领取条件的年龄时点的户籍确定。该户籍待查时不能以办理时户籍替代。 | `resolveBenefit_ignores_filing_household`、`resolveBenefit_missing_eligibility_household` |

**输入与适用范围。** 第五条只核验一次已查实的跨省就业参保对现有基本关系的影响，使用该次参保时已核实的户籍和年龄。非户籍目的地限于没有既存一般关系的新参保。第六条入口 `resolveBenefit` 接受已核实的当前一般关系和完整的原一般参保地清单，或已核实只有临时账户的状态。每省一条累计缴费月数记录，原参保省份按末次一般参保先后由近及远排列。只有临时账户的省份不参加普通顺位排序。临时账户存续期间迁入建账地的，按附件第五点从迁入次月起转换为基本养老保险关系，输入前须查明转换是否已生效。资格未确认、资格年龄时点户籍待查、关系状态不明或普通路径省份重复均不出具结果，不等于法定拒付。

缴费月数含依法计入当地的视同缴费月数，模型不核定归属、清理重复缴费或计算待遇金额。附件第七点的过渡情形另行办理：在2010年1月1日前已办理转移、此后未再因跨省流动就业转移基本关系的，由当前关系所在地办理，不套用上述普通顺位。模型也不判定退休资格、继续缴费地或经办流程。与人社部规〔2016〕5号不一致的规定，以该通知为准（第九部分）。其第一、三、八部分分别细化视同缴费归属、临时账户管理、户籍地归集责任。[2010年意见官方文本](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201009/t20100926_781284.html) · [锁定语料](../corpus/pension_transfer_opinions.md) · [2016年人社部通知](https://www.beijing.gov.cn/zhengce/zhengcefagui/201905/t20190522_59694.html)

**算例。** 非户籍地 A、B、C 先后累计缴费180、120、119个月，当前一般关系在 C，选最近满120个月的 B，而非缴费最多的 A。C 增加1个月至120个月，改选 C。这是顺位和法定门槛的核验，不记作漏洞。

**评审回归。** 已满足领取条件且 B、C 两地均只有临时账户的，归集到户籍地 H（`temporaryOnlyExample_chooses_h`）。若资格年龄时点的户籍在 H，办理前迁入 C，当前一般关系在 C 且仅119个月、原 B 有120个月，仍选 B（`movedHouseholdExample_chooses_b`）。

## 港澳台居民跨省职工养老保险待遇领取地

[《香港澳门台湾居民在内地（大陆）参加社会保险暂行办法》](https://www.nhsa.gov.cn/art/2019/11/30/art_104_6466.html)（人力资源社会保障部、国家医保局令第41号，2019年11月29日公布，2020年1月1日起施行）第八条第一、二款及第十二条。[Lean 模型](../CnLaw/Semantics/Social/Pension/HmtPensionLocation.lean) · [#726](https://github.com/lean-cn-law/lean-cn-law/issues/726)

限第一条所指港澳居民中的中国公民和台湾地区居民，已参加职工基本养老保险且跨省流动就业。第十一条所涉免参保情形须先核实。第八条第二款要求跨省流动就业时转移关系。企业职工不适用临时缴费账户规定。模型只判定待遇领取地及已领后的转移限制，不处理转移流程、医保或第三款的继续缴费地。

| 条款 | 判定 | 定理 |
|---|---|---|
| 第十二条 | 适用具体安排时转按相关规定，是否适用待查时暂停 | `arrangement_priority` |
| 第八条第一款 | 无适用安排且已经领取养老保险待遇，不再办理基本养老保险关系转移接续 | `after_receipt` |
| 第八条第二款 | 达到待遇领取条件时，现关系地满120个月就在当地办理。否则转回最近一个满120个月的参保地办理 | `current_priority`、`latest_previous`、`ten_year_boundary` |
| 第八条第二款 | 各地均不足120个月，最长者归集关系和相应资金、办理并支付。并列时取其中末次参保最晚者 | `all_short`、`unique_last_longest`、`tied_eight_years` |

`resolveClaim` 以外部核实的待遇资格和完整记录为前提。每省汇总一次有效缴费月数，按末次参保由近到远排列，现关系地另行指定。仅在各地均不足十年时，归集地之前的记录必须严格更短，之后可并列。资格未确认或未达到、记录缺失、少于两省、省份重复、零月或现关系记录不匹配均不选址（`pending_or_missing`、`invalid_history`）。这是输入范围限制，不代表拒付。

## 代位权的请求范围与实际受偿

《民法典》第 535–537 条与合同编通则解释第 33、34、37 条分别决定何时可以向法院主张、什么权利可以主张、应向谁履行。第 33 条的条件允许法院认定怠于行使。已核准的生活必需费用从劳动报酬中扣除，恰好等额时没有超额部分。债权未到期时，时效将届满可请求向债务人履行，未及时申报破产债权时可向管理人申报。必要费用由债务人负担，相对人的抗辩需先处理。法院认定普通代位权成立后，由债务人的相对人向债权人履行；债权人接受履行后，两层债权债务在受领范围内相应终止。两层债权为 8 万、5 万元，实际收取 3 万元后分别余 5 万、2 万元。债务人破产或相关权利受保全、执行时转入相应程序。生活必需费用包括债务人及其所扶养家属所需。每次按同一裁判时点的两层余额和该裁判下累计受领额重算，累计受领不能超过获判额。两名债权人对同一债务人分别有 6 万、4 万元到期债权，分别起诉同一被告，法院可以合并审理。债务人对该被告可代位的债权为 5 万元，除法律另有规定外按比例分为 3 万元和 2 万元。金额用分，份额保留精确分母。《民法典》自 2021 年 1 月 1 日施行。通则解释第 69 条规定，该法施行后发生的法律事实引起的案件，在解释于 2023 年 12 月 5 日施行后尚未终审的适用该解释，此前已终审案件的再审另按该条排除。 [民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [合同编通则解释](https://cicc.court.gov.cn/html/1/380/385/12835.html) · [模型](../CnLaw/Semantics/CivilCommercial/Contracts/CreditorSubrogation.lean)

## 合同提存的成立、领取与取回

第570条要求难以履行且具备法定事由，包括无正当理由拒绝受领、债权人下落不明、死亡后未确定继承人或遗产管理人、丧失民事行为能力后未确定监护人，以及法律规定的其他情形。不适于提存或费用过高时，可以依法变价提存。第571条以原物或依法变价所得交付提存部门为成立时点。另查第531条的部分履行条件和原物是否相符。在该部分依法可受领的单项同质给付中，欠100件、有效提存40件，则40件视为交付，剩余60件。变价路径仍按对应原物数量计算范围。

第572条要求及时通知适当的债权人、继承人、遗产管理人、监护人或财产代管人。适当收件人待查时，已成立的提存仍产生及时通知义务，死者本人不能作为收件人。提存后标的物毁损、灭失风险及费用由债权人负担，期间孳息归债权人。第574条第1款下，债权人对债务人负有到期债务且债务人提出要求时，履行或提供担保前应拒绝领取。

五年期限以公历和依法调整的末日计算。第203条规定一般截止于末日24时，有业务时间的以停止业务时为界；末日恰在截止时与截止后一分钟分别核验，截止时刻待查时保留未定。本模型在五年未行使的场景核验归属，通常扣费后归国家；债权人未履行对债务人的到期债务，或向提存部门书面放弃领取时，债务人负担费用后有权取回。另有独立的书面弃领路径。须查明在领取权存续时已向提存部门有效作出书面放弃，提存物仍可依法取回，且债务人负担费用。实物仍由提存部门保管与依法可取回是两个事实。放弃迟于五年截止时刻的算例不能开启取回路径，时刻未核定时结果待查。期限比较复用 `CivilTimeLimits.afterCutoff`，可供有同类截止时刻的规则使用。《提存公证规则》第26条用于核对公证场景的书面弃领形式，五年期限以《民法典》第574条为准。送达事实及实物变价金额另行审查。 [提存公证规则](https://www.moj.gov.cn/policyManager/attach/downloadFile?realfilename=5316f6e9c8a349158e8704fd4b5c160b-2021-12-28.pdf) [《民法典》第570至574条](https://www.court.gov.cn/zixun/xiangqing/233181.html)

[StatutoryDeposit](../CnLaw/Semantics/CivilCommercial/Contracts/StatutoryDeposit.lean) · [#187](https://github.com/lean-cn-law/lean-cn-law/issues/187)

## 《立法法》2015 年与 2023 年版本沿革

2015 年修正本的记录区间自 2015 年 3 月 15 日起，至 2023 年 3 月 15 日 2023 年修正本生效时止。按日期查询条文时，得到当时对应的文本和语料摘要。条文沿革按 2023 年修改决定逐项登记。第 1 项把旧第 3 条拆成新第 3、4 条，第 19 项把旧第 61 条改为新第 65 条并增补第四款，第 24 项把旧第 72 条拆成新第 80、81 条，旧第 1 款单列为新第 80 条，旧第 2–6 款依次对应新第 81 条第 1–5 款。

正向和逆向查询共用同一组已核对的沿革关系。查到新第 65 条时可以追溯到旧第 61 条；条号相同本身不足以建立承继。当前事件记录了上述三项。其余条文的映射继续在 #137 核对，缺少记录时保持待查。版本查询提供文本版本，个案适用还要核对时际规则。[2015 年文本](https://www.ssf.gov.cn/portal/zcfg/zcfg/webinfo/2015/03/1632636003811927.htm) · [2023 年修改决定](https://www.shanghai.gov.cn/2023lhdt/20230314/03e15c5216414b09a5e3b9bf2f7674a3.html) · [法学复核 #137](https://github.com/lean-cn-law/lean-cn-law/issues/137)

## 《立法法》修改决定的逐款查询

修改决定第 19 项把旧第 61 条前三款依次转为新第 65 条前三款，并新增第 4 款。第 24 项将旧第 72 条第 1 款改为新第 80 条，该条只有一款，数据库支持整条和第 1 款两种定位。其余五款对应新第 81 条第 1 至 5 款。沿 `Event.successors?` 正查时，`some []` 表示有明确删除记录；沿 `Event.origins?` 反查时，同一结果表示明确新增。两个方向的 `none` 均表示未登记。核验覆盖三项修改决定、施行日和相反方向的查询。 [2015 年文本](https://www.gzns.gov.cn/rd/flfg/gjflfg/201601/t20160131_306092.html) · [修改决定](https://www.shanghai.gov.cn/2023lhdt/20230314/03e15c5216414b09a5e3b9bf2f7674a3.html) · [双向查询](../CnLaw/Kernel/Edition.lean)

## 税务文书送达、个人知情与实际补缴机会

《刑法》第 201 条第 4 款规定附条件的补救规则，第 211 条另规定单位犯罪中直接负责人员的责任。税收征管法实施细则第 101、102 条规定单位签收及送达回证。模型分别记录单位收件、负责人知悉文书实质内容、知悉是否及时，以及能否在经核定期限内履行或配合补缴。仅有单位收件证据时，个人的事实仍待查。个人受羁押、离任等情况需要结合实际转达和行动能力核实。

最高法公布的孟丙祥案中，单位人员于 2012 年 10 月 16 日收到文书，羁押中的负责人未收到也不知晓。再审宣告无罪，二审维持。回放核验个人补救机会的这一项事实。梁某尧案的公开转载记载文书复印转交和多次要求配合。对照回放可记录个人知情，法律上是否有充分期限和实际履行条件仍取决于核定事实。补缴、滞纳金、行政处罚履行和既往处罚等条件，应按适用版本另核。法释〔2024〕4 号第 3 条自 2024 年 3 月 20 日施行，用于核对其适用时期的补救规则。两个案例的终局裁判均早于该解释施行。

[最高法再审案例第五案](https://www.mee.gov.cn/home/ztbd/2022/sthjpf/sthjshpcdxal/202311/t20231106_1055113.shtml) · [梁某尧案案例库材料转载](https://www.055110.com/xs/1/24768.html) · [《刑法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_976.html) · [孟案送达时的实施细则（2002 年版）](https://xzfg.moj.gov.cn/front/law/detail?LawID=1385) · [梁案送达时的实施细则（2016 年版）](https://xzfg.moj.gov.cn/front/law/detail?LawID=602) · [两高司法解释](https://www.court.gov.cn/fabu/xiangqing/428482.html) · [Lean 回放](../scripts/judgments/tax_notice_opportunity.lean) · [法学复核 #234](https://github.com/lean-cn-law/lean-cn-law/issues/234)

## 判决执行前先行羁押如何折抵刑期

按[《刑法》第四十一、四十四、四十七条](https://czt.ln.gov.cn/czt/attachDir/2026/05/2026050715041524122.pdf#page=7)（2023 年修正，2024 年 3 月 1 日起施行），三种刑期均从判决执行之日起计算。先行羁押一日，管制折抵二日，拘役、有期徒刑折抵一日。

[CriminalCustodyCredit](../CnLaw/Semantics/Criminal/Sentencing/CustodyCredit.lean) 输入单一刑种和本次折抵前已核定的刑期日数。日期、归属和记录完整性由外部核实，不换算月数，不处理并罚。`assess` 仅计判决执行日之前的羁押日期，按日去重，排除标为监视居住或已经折抵的日期。冲突记录须另核。指定居所监视居住另按[《刑事诉讼法》（2018 年修正）第七十六条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)折抵。

任意日数下，有效折抵加剩余等于输入刑期，有效折抵加超额等于换算日数。排除清单不变时，补录羁押日期不会增加余刑。管制刑期为 t 日时，羁押满 ⌈t/2⌉ 日余刑归零，满 ⌊t/2⌋ + 1 日开始超额。零值仅作算术边界，超额只提示核验，不推断法律后果。

## 《刑法》第 69 条同种并罚与异种吸收的月数边界

两个判决宣告前的罪行分别判拘役 5 个月与 6 个月时，第 69 条第 1 款允许在 6–11 个月内酌定，10 个月是其中一种结果。仅将第一罪的主刑换为有期徒刑 6 个月时，第 2 款规定执行有期徒刑 6 个月。Lean 复用 `principalPlan` 验证两组输入。对第二罪为合法的 1–6 个月拘役的所有情况，第二罪超过 1 个月时，这一转换会使可决定执行的主刑月数上限下降。

上海虹口法院（2024）沪0109刑初448号判决记载过 5 与 6 个月拘役并罚为 10 个月的既往裁判。上面的两组输入是控制同一因素的规则比较。主刑种类和判决月数分别记录。羁押折抵、附加刑和实际执行另按适用规定处理；法答网第三十八批第 1 问讨论的是特定漏罪情形的羁押折抵。[《刑法》第 42、45、69 条](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250311_1958931.html) · [虹口法院文书](https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNKOpu6YwMTA50Myz9TQ0OLrFJndzeGg9MQPdcssPdcssz) · [最高法答问](https://www.court.gov.cn/zixun/xiangqing/504661.html) · [讨论 #232](https://github.com/lean-cn-law/lean-cn-law/issues/232)

## 超龄再就业时的养老、医保待遇与工伤缴费

返聘人员已享受基本养老保险待遇，尚未享受职工医保退休人员待遇，选择续缴职工医保，双方未就单位缴纳医保费达成一致。适用规定且继续工作时，养老待遇继续享受，职工医保可以个人身份续缴。单位仍须为其参加工伤保险并缴费，个人工伤保险费为 **0 元**（`mixedBenefits`）。

[《超龄劳动者基本权益保障暂行规定》](https://www.cncaprc.gov.cn/xwllxw/771633.jhtml)（五部门令第56号，2026年5月10日公布）第2、23、24条限定了[模型](../CnLaw/Semantics/Social/LaborContract/OverageInsurance.lean)的适用范围。以继续工作当日距2026年7月1日的整数日差为准，施行当天起纳入境内用人单位招用、超过法定退休年龄、受其劳动管理并从事其安排的有报酬劳动者，也纳入符合规定提前退休后被用人单位招用者。调用方先核实用工类别，按国家规定弹性延迟退休期间单列，适用劳动合同法等规定。该期间、其他范围外情形或施行前返回 `none`，不据此免除义务（`outside_iff`、`effectiveBoundary`）。

| 条款 | 核验规则 |
| --- | --- |
| 第16、17条各第1款 | 养老和医保分别核实上述待遇。已享受的继续享受，不推定金额固定（`unchanged_iff`）。 |
| 第16、17条各第2款 | 未享受相应待遇且未选择续保时，本条不推出续缴路径（`noElection_iff`）。选择续保可个人续缴对应职工保险。未协商一致时仅列此路径（`individual_iff`）。协商一致后单位也可按规定缴纳，采用单位路径时由单位代扣代缴个人应缴部分（`bothRoutes_iff`）。 |
| 第15条 | 任意两险状态下，适用范围内的单位参保缴费义务和个人零缴费均不变（`duties_iff`，金额单位为分）。不处理工伤认定、劳动能力鉴定或待遇核定。 |

## 弹性延迟退休的劳动合同终止节点

本模型只核验已有效约定弹性延迟退休的原有普通企业劳动关系，且没有其他解除、终止事由。达到法定退休年龄、结束弹性延迟退休、开始依法享受基本养老保险待遇是三个节点。到龄本身不能在有效延迟期间触发终止。到约定的退休时间，或者双方在延迟期间协商一致实际结束延迟退休时，劳动关系终止并按规定办理退休手续。养老金起领不决定这个终止节点。[仓内《劳动合同法》第44条](../corpus/labor_contract_law.md) · [市场监管总局文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · [仓内《实施条例》第21条](../corpus/labor_contract_law_impl.md) · [国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=284)

| 法条及版本 | 建模边界 | Lean 核验 |
| --- | --- | --- |
| 人大常委会批准的[国务院《办法》](../corpus/gradual_retirement_decision.md)第3条，2025-01-01施行；人社部发〔2024〕94号[《暂行办法》](../corpus/flexible_retirement_interim_measures.md)第4、14条，同日施行 | 双方协商一致，在到龄前一个月书面明确，延迟不得超过三年，确定后不得再延长。过渡排除、书面手续和三年上限均按实际日期另行核实。模型另查两个端点跨月且月差不超过36，同月内开始并结束的初始约定不在模型范围内。 | `resolve_none_iff`、`delay_length_boundary`、`outside_date_window_rejected`、`resolved_months_bounded` |
| 《劳动合同法》2012年修正版第44条第（六）项、《实施条例》国务院令第535号第21条，与《暂行办法》第5、6条一并适用 | 有效延迟期间按第5条延续，按第6条在结束节点终止。单位或职工的单方提议不改变约定。双方在延迟期间协商一致可以提前结束。 | `agreed_period_and_endpoint`、`unilateral_proposals_do_not_change`、`mutual_end_iff`、`mutual_endpoint_and_next_month` |
| 《劳动合同法》第44条第（二）项与《暂行办法》第7–9条 | 最低缴费年限按**法定到龄年份**核定。对应的退休时间经经办机构审核通过后，养老金从该退休时间的**次月**起领，并非从审核发生月份的次月起领。未核实缴费达标、未获审核通过或审核的退休月份和实际结束月份不符时，模型不推断起领月。 | `pension_start_iff`、`pension_unscheduled_iff`、`pension_ground_iff`、`terminated_iff_end_reached` |

本节复用 #299 收录的官方语料《决定》及其《办法》和《实施弹性退休制度暂行办法》。国务院《办法》与批准决定正文、四张附表构成具有法律效力的整体，因此该语料按全国人大常委会法律性决定的组成部分登记，不作独立行政法规处理。决定所附《办法》第3条提供法律依据，人社部发〔2024〕94号落实延迟期间及结束节点的规则。本模型不复算退休年龄或缴费阶梯。第4条第二款、第10、13、14条及国家另有规定的情形须先核对。这里不评估特殊人员、人事关系、已领基本养老金者、没有有效约定的超龄用工，或独立的辞职、解除和其他终止事由。月度结果表示事件发生后，不能推断事件当月的具体日序。双方提前结束也须先核实协商发生在延迟期间。[全国人大常委会公报2024年第5号，第738页](https://npcobserver.com/wp-content/uploads/2024/10/2024-NPCSC-Retiremeng-Age-Decision_Gazette.pdf#page=4) · [国务院《办法》及附表](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202501/t20250102_3979012.html) · [《暂行办法》原文](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250929_4213668.html) · [人社部等部门答记者问](https://chinajob.mohrss.gov.cn/h5/c/2025-01-02/421886.shtml) · [福建省人社厅协议示范文本，使用说明第3、4项](https://rst.fujian.gov.cn/zw/gsgg/202507/t20250714_6967162.htm)

交叉核验，人社部等五部门令第56号《超龄劳动者基本权益保障暂行规定》第23条自2026-07-01起确认，依国家规定弹性延迟退休期间适用劳动合同法等规定。法释〔2025〕12号第16条第（二）项是违法解除或终止后，法院**可以**认定合同不能继续履行的事由，不是到龄自动终止规则。第21条自2025-09-01起同时废止解释（一）第32条第1款，不废止该条其余部分，也未废止《实施条例》第21条。模型不判定违法性、继续履行救济或赔偿。[五部门令第56号第23、24条](https://www.cncaprc.gov.cn/xwllxw/771633.jhtml) · [最高法解释（二）第16、21条](../corpus/labor_dispute_interp2.md)

**验收。** 2026-10到龄、书面约定至2027-10，到龄时合同不终止。2027-04单位单方提出提前退休，不改变合同延续和原约定。没有有效提前结束时，2027-10终止，审核通过的起领月为2027-11。双方若协商一致于2027-04结束，合同于该月终止，审核通过的起领月为2027-05。省略延迟例外的对照模型会在到龄后、有效结束前同时报终止和延续。完整模型在任意查询月排除该冲突，并分别核验延续和终止的适用区间。这是遗漏规则的回归样本，不新增立法缺陷。[模型与定理](../CnLaw/Semantics/Social/LaborContract/DelayedRetirementTermination.lean) · [认领 #291](https://github.com/lean-cn-law/lean-cn-law/issues/291)

## 无固定期限劳动合同续订的法学复核

Penryn-wu 在 [#239](https://github.com/lean-cn-law/lean-cn-law/issues/239) 对照了最高人民法院 2024 年张某与某公交公司典型案例、法答网第六批第 2 问和自 2025 年 9 月 1 日施行的法释〔2025〕12 号第 10、11 条。典型案例明确，在符合第 14 条续订条件且劳动者作出相应请求的场景，用人单位不能以自己不同意为由拒绝。第 10 条核验连续订约次数，第 11 条规定期满继续用工及符合无固定期限合同条件的续订请求。第 39 条、第 40 条第一、二项排除及劳动者提出固定期限合同的情形仍按法条核对。

`mustSignOpenEndedAt` 复用原次数与请求条件，通过现有多解释内核核验解释的生效日期和个案适用。原先使用“双方同意”得到相反结果的定理留作历史比较。2025 年 8 月 31 日不能调用这项新解释作答，个案是否适用解释未核实也保留待查。施行日与已确认的典型输入组合时，单位不同意不改变结果。违法终止、继续履行与赔偿仍须各查具体依据。[最高法解释](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [2024 年典型案例二](https://www.court.gov.cn/zixun/xiangqing/431252.html) · [法答网第六批](https://www.court.gov.cn/zixun/xiangqing/434921.html) · [Lean 模型](../CnLaw/Semantics/Social/LaborContract/Basic.lean)

## 租赁期限与转租

| 条款 | 已查明的事实与计算结果 | Lean 定理 |
|---|---|---|
| 705 | 固定租期截至约定末日与二十年上限中的较早者。期满续订的，从续订之日另算。 | `term_end_spec`、`renewal_excess_only` |
| 707 | 恰好六个月即应书面订立。未书面订立且期限无法确定时，视为不定期租赁。 | `writing_threshold`、`unwritten_indefinite_iff`、`invalid_term_dates` |
| 716 | 经同意转租，原合同继续有效，第三人造成租赁物损失时由承租人赔偿。未经同意转租，出租人可以解除合同。 | `sublet_effects`、`consent_resolution` |
| 717 | 已获同意、期限已知且出租人与承租人无其他约定时，超出剩余租期的部分对出租人无约束力。另有约定须审查其内容。 | `sublet_term_domain`、`sublet_term_partition`、`eight_months_remaining` |
| 718 | 从出租人知道或应当知道转租时起算，末日截止时刻仍可异议。已核实期满无异议形成的同意可用于第716、717条。证据未知时保留待查。 | `deemed_consent_silent`、`deemed_consent_objection`、`deemed_consent_domain`、`unknown_objection_record`、`silent_sublet` |

固定租期按公历日序核定二十年和六个月的界点。第718条另按知情时点核定末日及截止时刻，适用第203条的节假日与业务时间规则。观察时点、首次有效异议及截止时刻须用同一时间单位，必要时精确到日内。异议记录分为未知、截至观察时无异议和已查明首次异议。缺少事实或时序矛盾时返回待查。[合同编原文](../corpus/civil_code_contracts.md) · [总则编第200–204条](../corpus/civil_code_general.md) · [模型与证明](../CnLaw/Semantics/CivilCommercial/Contracts/LeaseTerms.lean)

## 遗产分割与税债清偿

| 条款 | 模型适用条件与输出 | Lean 定理 |
|---|---|---|
| 1153 | 个人财产、夫妻共有财产和其余家庭共有财产互不重叠。先析出家庭其他成员的财产。夫妻共有财产默认对半析出，另有约定依核定金额处理。 | `ownership_domain`、`default_spouse_half`、`ownership_conserved` |
| 1159 | 在只有一名待审查继承人的算例中，两项条件须落在同一人身上。遗产为正时，依法核定的必要保留额须大于零且不超过遗产。 | `qualified_reserve_iff`、`reserve_requires_both_conditions` |
| 1161 | 输入已分配给该继承人的税债及其实际所得。强制清偿须留足所得内受第1159条保护的部分。对超出实际所得总值的税债，自愿用自有资金支付的金额单列。有效放弃继承者可免负该项清偿。 | `accepting_heir_limits`、`protected_receipt`、`renunciation_needs_confirmation` |
| 1162 | 在已扣除前序保留的现金中，执行遗赠须留下足以清偿税债的部分。按遗赠额与清偿后余额两者中的较低者确定执行上限。 | `cash_legacy_exact_limit`、`reserved_cash_legacy` |
| 1163 | 已确认法定继承与遗嘱继承或遗赠并存。先以法定继承所得清偿，其余受领人按各自所得比例分担余额，以所得为限。 | `mixed_domain`、`mixed_priority_and_shares`、`mixed_conservation`、`mixed_individual_cap`、`mixed_cash_example` |

分割前先核实权属、共同债务、必要管理费用及应缴税债。第1153条输入按整分估值，默认对半析出的结果以半分表示。后续规则中所有金额须采用同一单位。第1163条保留精确分数和未清偿余额，法定继承人内部份额另行判断。[继承编原文](../corpus/civil_code_succession.md) · [继承编解释（一）第32–35条](../corpus/civil_code_succession_interp1.md) · [模型与证明](../CnLaw/Semantics/CivilCommercial/Succession/EstateDebts.lean)

## 跨地区招用的残疾职工如何计数

[《残疾人就业保障金征收使用管理办法》](https://www.mof.gov.cn/gkml/caizhengwengao/wg2015/201510wg/201602/t20160202_1662806.htm)（财税〔2015〕72号，第30条规定自2015年10月1日起施行）第4条、第7条第1至3款对应 `CnLaw.Semantics.DisabilityEmployment`。只考察直接招用的非在编职工，全年实际在岗、在就业年龄内，持第4条所列七类之一的有效残疾人证且等级不变。证件和年龄由外部核实。全年在岗是算例范围。按[罗定市2026年联网认证通知](https://www.luoding.gov.cn/ldsrmzf/zwgk/ztzl/yshj/ysdt/content/post_1995752.html)所示逐月核对，地方细则另核。

`assess` 在范围外返回 `none`。范围内按单份依法签订的劳动合同期限（完整月）检验一年门槛，逐月比较按当地口径核定的实际支付工资与当地最低工资（正数，单位为分），并检查社保是否足额缴纳。罗定通知明确工资包括个人缴纳的社保部分，不能只看银行到账净额。任一条件不满足，该月本路径计零。通过后一级、二级计2人，三级、四级计1人，跨地区招用同样计入。11个月测试只判断该份合同，不推断续签或全年用工事实。

在编录用、服务协议、残疾军人证（1至8级，其中1至3级加倍）另核。派遣依[财政部公告2019年第98号](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/fssr/202004/t453322.html)第二项协议归属一方，不重复计数。第12条另要求按期申报，逾期未申报视为未安排，最终人数由残疾人就业服务机构审核确定。本模型不替代审核或计算征缴额。

## 上海残疾人就业保障金的三十人免征边界

适用上海普通企业 2025 年度、2026 年 8 月 19 日开始征收，试点只覆盖当年内的申报。税务指南第三部分对职工人数四舍五入，残联核定就业人月则按实际参保月数计算平均值。指南第十部分和财政部公告规定，企业取整后职工人数不超过 30 时免征。地方实施办法第 8 条以核定的社保缴费基数之和计算，优惠公告规定低于 1% 按 90% 缴纳、达到 1% 但低于上海 1.5% 的按 50% 缴纳。[上海实施办法](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/fssr/202008/t455007.html) · [有效期通知](https://shanghai.chinatax.gov.cn/zzzb/zcwj/202601/t479013.html) · [财政部公告](https://app.www.gov.cn/govdata/gov/202303/29/498539/article.html) · [上海 2025 年度申报指南](https://shanghai.chinatax.gov.cn/tax/xwdt/ztzl/zcgll/cjrbzj/jfzy/202608/t481322.html)

`smallEnterpriseThreshold` 对任意非零参保月数证明，月均至少 30.5 时跨出免征线。`assess` 分开处理主体、年度、免征、就业认证和费率。普通申报用已核定的计费基数和残联认可的人月，非免征支路中就业数据未核定则保留待核。受集中就业豁免及特殊减免等影响的主体需按各自依据处理。主模型以申报表取整后的人数判断免征，并将同一人数用于第 8 条的就业比例。第 8 条对照模型保留免征判断，仅对就业比例改用未取整的人数。两种算法均给出精确分数，系统实际使用的分母和中间精度留作实务核验。[Lean 源码](../CnLaw/Semantics/Social/Employment/ShanghaiDisabilityFund.lean) · [讨论 #223](https://github.com/lean-cn-law/lean-cn-law/issues/223)

## 跨单位年休假的档位与余数

《条例》自2008年1月1日起施行，《办法》自2008年9月18日起施行。本专题只适用于两项公式均已生效的完整平年，且限同一平年内一次无缝换单位、全年适用同一法定档位的普通企业职工。累计工龄包括依法认定的视同工作期间，连续工作满12个月可以跨单位。连续资格须在年初已具备。以年初和年末已核实的累计工龄核对同档，年内跨档或工龄倒退时返回待核。年度排除按实际发生顺序核定。档位是全年基准，实际休假还须查安排及休假记录。[国务院令第514号](https://xzfg.moj.gov.cn/front/law/detail?LawID=208) · [人社部令第1号](https://rsj.sjz.gov.cn/atm/7/20220324094537932.pdf) · [人社厅函〔2009〕149号](https://jshrss.jiangsu.gov.cn/art/2009/11/19/art_77279_9074962.html)

| 依据 | 可复算的边界 | 代码 |
| --- | --- | --- |
| 《条例》第2、3条，《办法》第3、4条 | 连续11与12个月决定资格，累计119/120、239/240个月分别跨入10天、15天档。工龄矛盾或符合资格但年度排除待查，返回待核。 | `statutory_days_eligible`、`uncertain_or_inconsistent` |
| 《条例》第4条，《办法》第7、8条 | 寒暑假严格多于全年应休天数，按规定不扣薪事假满20天，病假按工龄档分别累计满2、3、4个月。先休年假后发生第4条第（二）至（五）项时须核定次年影响。因工作需要寒暑假不足所需补足天数另核。 | `art4Circumstances`、`service_and_exclusion_edges` |
| 《办法》第5、12条 | 151/214日两段分别取整。10天档得到4和5，原单位已安排2天时离职计薪2天。15天档得到6和8，原单位已安排8天时离职计薪0天，已安排的8天保留。 | `two_employer_examples`、`no_clawback` |
| 同两条的组合 | 旧段日历天数乘全年档位除以365，分子恰能整除时两段合计全年档位，否则少1天。三个档位共同保全的4个切分点为第73、146、219、292日，其余360个各少1天。 | `separate_floors`、`exact_cut_all_bands` |
| 议题提出的比较方案 | 后段取平年剩余日数。只向后段加入前段未发整天的余数，原单位折算整天与后段假设整天之和恰为全年档位。15天档中6+9=15，原单位已安排8天则保留8天，8+9=17。 | `carry_conserves` |

《办法》第13条保留劳动合同、集体合同或用人单位规章中的较高标准。算例以没有其他折抵的法定基准为限，工资金额、实际休假、年内跨档及闰年全年切分均须另算。第5、12条公式明定分母365。查核上述规范和人社部复函，未见要求跨单位传递小数余量的条款。原议题由 Nimm0ny 提出，tongkeliu 的独立工作核验了5天档的四个完整切分点并收录两部法规。这里复用其151/214日及146/219日作为对照。[模型与定理](../CnLaw/Semantics/Social/LaborContract/AnnualLeaveTransfer.lean) · [议题 #170](https://github.com/lean-cn-law/lean-cn-law/issues/170) · [五天档与语料 PR #177](https://github.com/lean-cn-law/lean-cn-law/pull/177)

## 交强险的同时起诉与先诉预留

适用同一事故、同一交强险限额、两名受害者已知的场景。2020 年修正的道交损害赔偿司法解释第 19 条处理同时起诉，按各被侵权人损失比例确定交强险赔偿额。粤高法发〔2024〕3 号第 4 条另规定，部分当事人先起诉时，应通知其他已知被侵权人，并为未表示放弃的人预留份额。地方指引是否适用于个案须先核实。2026 年 6 月 30 日起施行的解释（二）另处理多项道交赔偿问题。[第 19 条原文](../corpus/traffic_accident_interp1.md) · [最高法 2020 年修正决定第 24 项](https://www.court.gov.cn/zixun/xiangqing/282621.html) · [广东高院指引第 4 条转载](https://www.szline.cn/law/2024/1215/903.html) · [深圳市律师协会转载](https://www.szlawyers.com/file/upload/20240305/file/20240305112024_4e15f9d473274917b95150484e267a42.pdf#page=5) · [最高法解释（二）](https://www.court.gov.cn/zixun/xiangqing/499051.html)

`outstandingNotice` 记录法定通知是否已经履行。`reservesUnderGuangdong` 核验该指引要求的预留。已收通知和尚未起诉可以同时成立，此时查明没有有效的弃权表示，仍应预留。查明有效弃权时，本项预留义务不成立；弃权证据待查则返回待核。具体预留金额由法院结合案情酌定，保险机构理赔流程、后诉救济及其他地区做法各自核验。[Lean 证明](../CnLaw/Semantics/CivilCommercial/Tort/TrafficVictimReservation.lean) · [讨论 #230](https://github.com/lean-cn-law/lean-cn-law/issues/230)

## 欠薪案件的专门从宽和总则免刑

《刑法》第276条之一第3款与法释〔2013〕3号第6条第一款涉及尚未造成严重后果且已付清报酬、依法承担相应赔偿的案件。模型分别处理刑事立案前、立案后至公诉前、公诉后至一审宣判前三个时段。严重后果已查明时，第6条第三款的酌情从宽条件另核，使用按该款核定的宣判前事实。补发或赔偿是否已经完成、适用时点和后果待查时，输出保留待核。[刑法原文](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_976.html) · [最高法司法解释第5、6条](https://www.court.gov.cn/fabu/xiangqing/5041.html)

第67条第一款下的免刑资格需要核实自首及犯罪较轻。第37条需要法院核定犯罪情节轻微且无须处罚。模型核验两条总则路径所需的事实。深圳案二审适用两条总则免刑；绍兴典型案例记录了自首、判前补发工资和缓刑。第二案的公开材料不足以直接填入法院是否认定犯罪较轻、是否认为无须处罚等全部模型字段。公开裁判中的结果用于对照，Lean 输出为相应条款的可适用条件。 [深圳中院判决转载](https://www.dpxq.gov.cn/ztzl/gzqxjxs/qxrz/content/post_10036062.html) · [最高法与人社部典型案例五](https://www.court.gov.cn/zixun/xiangqing/453301.html) · [模型源码](../CnLaw/Semantics/Criminal/WageOffences/UnpaidWagesSentencing.lean)

## 增值税正式新表加计抵减明细衔接

[国家税务总局公告2026年第24号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html)附件1、2：一般项目 2D01 第7列进入主表 0B09。已确认的 0B07、扣减项及计算后可抵减额须非负；起始余额可有符号。不判定主体资格。 [模型边界 / Scope](topics/economic/vat-additional-credit.md)

## 增值税混合用途设备购进与后续调整边界

依据[增值税法实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第 25 条及[财政部、税务总局 2026 年第 15 号公告附件](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5247500/content.html)第 1–4、6、9（一）、10、11 条，限一般纳税人 2026 年起直接购入且按会计制度应从 2026 年起作为资产核算的完整单项设备。须确认同时用于一般计税与至少一项不得抵扣用途、取得时原值和合格凭证对应的可抵扣进项，原值不是发票总价或账面净值。不处理租赁、资产拆分、用途变更、迟到凭证、资本化改造或调整计算；超范围不等于不准抵扣。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatMixedUseEquipment.lean)

## 增值税正式新表一般项目的应补税额

核验主表一般项目本期数 0B07、0B09、0B11、0B20、0C01 至 0C02，仅适用于 0B10 整栏为零且金额已核定的非负切片。拒绝超过可用税额的抵减行，不判资格或退税。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatCurrentSettlement.lean) · [模型边界 / Scope](topics/economic/vat-current-settlement.md)

### 增值税一般计税与留抵换表

| 依据 | 申报位置与已核验边界 | Lean 声明 |
| --- | --- | --- |
| 增值税法第14、16、21、22条及旧表表样 | 一般项目第17、18、20栏；合计非负且第15、16栏为零。第19栏仅在实际加计抵减为零时等于模型的抵减前税额 | `VatCreditTransition.split_conserves`、`split_branches` |
| 国家税务总局公告2026年第24号第四条及官方解读第七节 | 仅一般项目，旧表第20栏到首次新表第0B03行，不推断退税资格 | `VatCreditTransition.migrate_preserves_ending` |

适用条件及官方表样见[换表映射](topics/economic/vat-credit-transition.md)。

## 国家赔偿精神损害抚慰金的通常比例与例外

《国家赔偿法》第35条要求造成严重后果，才适用抚慰金救济。2014 年最高法意见第七部分以人身自由和生命健康赔偿金合计的 35% 为原则上限。2021 年 4 月 1 日施行的法释〔2021〕3号第 8 条改为通常在 50%（含）以内酌定。经核实后果特别严重，或经查不具备第 7 条第二款列明情形、且确有证据证明通常比例不足以抚慰的，可以超过 50%。第 7 条列出可支持严重程度认定的情形，第 9 条要求结合多个因素确定金额。模型把上述认定作为已核实的输入。[国家赔偿法](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958899.html) · [旧意见](https://www.court.gov.cn/fabu/xiangqing/13604.html) · [新解释](https://www.court.gov.cn/zixun/xiangqing/292671.html)

吴春红案在新解释施行时已立案且尚未审结。过渡依据按（2020）最高法委赔25号决定引述的法〔2021〕83号第一条核对。案例回放保留人身自由赔偿 1,945,961 元，并分别检验 68 万元在旧比例以内、120 万元可以按已确认的特别严重情形进入新规则的超比例分支。通常比例为 972,980.50 元，终局金额超过这一数额 227,019.50 元，较原决定增加 520,000 元。缺少例外证据时保留待核；具体金额采用裁判记载。模型范围限于抚慰金通常比例和例外，其他救济和金额裁量另查对应依据。[最高法典型案例一](https://www.court.gov.cn/zixun/xiangqing/432492.html) · [赔偿决定全文转载](https://www.chinalawyer.co/blog/wuchunhong202512222316/) · [Lean 模型](../CnLaw/Semantics/Constitutional/StateCompensation/Discretion.lean)

## 耐用商品和装饰装修等服务的瑕疵举证

[《中华人民共和国消费者权益保护法》](https://www.samr.gov.cn/zt/ndzt/2019n/bjspjsqjxcjwljxyjsckpxc/zcfg/art/2023/art_5004b2b0f4154c76acfca499fe9c737a.html)（2013 年 10 月 25 日第二次修正，2014 年 3 月 15 日起施行）第二条、第二十三条第三款。[模型](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/Defect.lean)限经营者提供的单件商品或单项服务。生活消费、耐用商品或装饰装修等服务的归类、有关瑕疵的争议均须先核实。列举是开放的。第一款已知瑕疵且不违反强制性规定的但书针对质量保证。第六十二条农业生产资料参照适用另论。

在适用[《民法典》](https://www.mee.gov.cn/home/ztbd/2022/sthjpf/fgbzjd/202405/t20240513_1073122.shtml)（2021 年 1 月 1 日起施行）第二百至二百零四条一般期间规则的场景，接受日不计入期间长度，模型将接受后同日发现视为及时。六个月取对应日，无对应日取月末。按自然日末截止，适用的顺延天数由外部核定，特殊截止时刻另论。范围成立时，发现日或顺延信息缺失、发现早于接受均返回待核实，同日先后不明按发现日未知处理。

`operator_iff` 给出完整输入下的充要条件。`crossing_iff` 证明在范围成立、日期有序且末日固定时，推迟发现恰在跨过末日时改变分配。`filing_independent` 允许任意改变起诉日或尚未起诉。仅核验本款，不判断瑕疵事实、赔偿或其他举证规则。

## 消费欺诈：三倍增加赔偿与500元下限（第三阶段）

对应路线图“市场交易与消费金融”赛道，认领 [#189](https://github.com/lean-cn-law/lean-cn-law/issues/189)。新增两部官方全文骨架，不主张发现立法漏洞，不改变既有发现定性。

| 法源与版本 | 模型与机检内容 |
|---|---|
| 《消费者权益保护法》2013年修正，第2、55条第1款 | `ConsumerFraud.additionalFen` 以整数分计算 `max (3 × 价款或服务费用) 50000`，只计算增加赔偿。`additional_floor_iff` / `additional_triple_iff` 证明分界分别为不超过16666分、至少16667分；`additional_monotone` / `additional_one_fen_bound` 证明金额不倒挂，价款增加1分时增加赔偿最多增加3分。 |
| 《消费者权益保护法实施条例》2024年版本，第49条第1款 | `benignDefect` 须同时具备本次请求仅以该材料瑕疵为依据、不影响商品或服务质量、不造成误导三个已查明条件；不能只因标签存在错误便排除赔偿。`benign_defect_iff` 为全称充要证明。 |
| 条例第49条第2款 | 已认定存在骗赔或敲诈勒索行为时，默认第55条第1款路径排除；不自行判定行政或刑事责任。 |
| 法律第55条第1款末句 | 其他法律另有规定时返回 `specialLaw`，由外部判断具体制度，不机械叠加食品等特殊赔偿。 |
| 已知事实与金额证据 | `evaluate_award_iff` 证明获算增加赔偿必须满足全部资格且基数为正。`evaluate_none_iff` 完整刻画已知事实下的待核分支；`evaluate_unknown_facts` 保证事实待核时不输出确定金额。未请求、非本模型消费者交易、未认定欺诈、例外、特殊法分别返回不同结果。 |

验收例：同一已查明的普通有偿欺诈交易，166.66元价款对应增加赔偿500元，166.67元对应500.01元，1分钱对应500元。零基数或缺少基数时待核；本次请求仅以标签等材料瑕疵为据，且同时不影响质量、不误导时排除，若会误导则不能仅凭该例外排除，仍须独立确认欺诈。上述分支在 `acceptance_examples` 中机检，`ordinaryClaim` 给出可满足全部资格的实例。

`soleMaterialDefectBasis` 仅表示本次请求的依据只有标签、说明书、宣传材料等瑕疵，不能把同一交易中无关的轻微错字用作独立欺诈的免责事由。经证据确认存在虚报数量等独立欺诈时，应令该字段为 `false`，并将 `operatorFraud` 设为已证实；`independent_basis_not_benign` 证明此时不触发瑕疵例外，`independent_fraud_with_unrelated_typo` 给出同一交易同时有无害错字与独立欺诈的保留赔偿例。

事实接口：`Facts` 中消费者交易、经营者欺诈、消费者请求、特殊法适用、骗赔行为和材料瑕疵请求依据三条件均为外部已查明的法律/事实判断；任一所需判断尚未查明，应传入 `none`，不得默认成 `false`。已查明的消费者购买商品价款或接受服务费用基数由 `Option Nat` 提供；本次只处理单笔有偿交易的正整数分基数。原始算式在零点的值不代表零价交易可获500元；免费赠品、优惠券分配、合并/拆分交易、按人或按次计数、农民依第62条参照执行、退款、利息、诉讼费用及第55条第2款不在本模型范围。返回 `outsideScope` / `excluded` / `notRequested` 仅指本次默认增加赔偿路径，不等于不存在其他请求权。

版本与法源核对（2026-12-11）：[辽宁省农业农村厅转载法律全文](https://nync.ln.gov.cn/nync/index/lnsnyfzfwzx/zcfg/E881B0F5E554459297B7D07DA96041B0/index.shtml)、[市场监管总局法律全文交叉核对](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html)、[生态环境部转载国务院令第778号及条例全文](https://www.mee.gov.cn/zcwj/gwywj/202403/t20240320_1068830.shtml)。法律本次修正版自2014-03-15施行；第63条仍保留原法1994-01-01日期，不据此倒推2013年新增规则。条例自2024-07-01施行，接口组合适用于该版本，较早事实的时际适用另核。两份全文经抓取脚本生成、正文摘要锁定；条例至法律第55条第1款的交叉引用可在库内定位。相关现库网络消费司法解释（一）第1–3、6条约束格式条款与网络经营主体责任，不能据此省略本模型所需的欺诈和赔偿基数认定。

源码：[`CnLaw/Semantics/CivilCommercial/ConsumerProtection/Fraud.lean`](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/Fraud.lean)。本节留在第三阶段，不进入第一、二期研究报告。

## 缺陷致死或健康严重损害时的惩罚性赔偿上限

《消费者权益保护法》2013 年修正、2014 年 3 月 15 日起施行，第 55 条第 2 款。每次输入对应同一经营者、缺陷和受害人。受害人可以是消费者或其他受害人。由外部认定经营者是否在提供时已经明知缺陷并仍向消费者提供，以及该次提供是否造成死亡或健康严重损害。[市场监管总局法律全文](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html) · [仓内语料](../corpus/consumer_protection_law.md)

- 已确认任一要件不满足时，本款路径不适用（`inapplicable_iff`）。没有已知的排除要件，但成立要件或损失额仍待认定时，返回待核（`unresolved_iff`）。
- 各要件与损失额均确认后，惩罚性赔偿上限为核定损失的两倍，按整数分计算（`cap_iff`）。上限包含恰好两倍，超过一分即越界（`inclusive_boundary`）。已核定零损失的算术上限为零（`zero_loss_cap`）。
- 损失基数由第 49、51 条等适用规定另行认定，具体裁判金额由个案确定。适用第 55 条第 1 款的欺诈规则、《民法典》第 1207 条的产品责任以及食品药品特别规则时，各自核查请求权基础和竞合。[最高法食品药品惩罚性赔偿司法解释](https://www.court.gov.cn/fabu/xiangqing/440841.html) · [Lean 证明](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/DefectPunitiveCap.lean)

## 破产普通欠薪与返还工资的法学复核

[《企业破产法》第 113 条第 3 款](../corpus/enterprise_bankruptcy_law.md)使用企业职工平均工资作为董监高工资的计算依据。最高法《破产法规定（二）》第 24 条第一款第（二）项及第三款处理普遍拖欠职工工资期间取得的工资性收入返还后形成的债权。按企业职工平均工资确定工资清偿顺位，高出部分可以作为普通破产债权。须先查明收入性质、实际返还和司法解释适用。普通欠薪另行核定，特别是本人工资低于平均工资的情形。[最高法规定（二）第 24 条，2020 年修正、2021 年 1 月 1 日施行](https://www.court.gov.cn/fabu/xiangqing/282631.html) · [Penryn-wu 的复核 #239](https://github.com/lean-cn-law/lean-cn-law/issues/239)

`reviewExecutiveWageClaim` 分开接收普通欠薪、已核实属于第 24 条的返还债权和来由待查的输入。普通欠薪返回待复核的算式对照；符合返还条款的输入复用 `returnedExecutiveRanking`。同样的月数与平均工资，普通欠薪 24,000 元的字面替换为 36,000 元，返还 24,000 元的低额情形仍待解释，已核实返还 45,000 元的工资性收入则分列为 36,000 元工资顺位和 9,000 元普通债权。当前发现库将 `5a5903d5a125` 计入待复核。[Lean 源码](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean)

## 上海生育待遇申领的历史与现行材料核验

旧《上海市城镇生育保险办法》第 13、17 条把计划内生育和相关证明纳入当时申领条件。沪民基发〔2020〕23 号分两步调整办事渠道，2020 年 12 月 29 日起社区和一网通办入口停止受理新的独立计生审核，2021 年 1 月 1 日起出生“一件事”也停止受理新审核。历史已受理事项另按通知处理。张萌后来获得津贴是另行申请的结果。[旧办法](https://www.shanghai.gov.cn/xxzfgzwj/20210608/e22a61db3a8a4274b45d5df50039d3b5.html) · [经办调整通知](https://www.shanghai.gov.cn/nw49248/20210108/5e1459d237f44c0e99de48374cc26a8e.html) · [当事人回访](https://static.cdsb.com/micropub/Articles/202403/b1bfcda0e42b4f30657be2ac72212535.html)

国务院《社会保险经办条例》第 20、31 条规定生育津贴申领及证明材料事项。沪医保规〔2026〕5 号自 2026 年 7 月 1 日起实施，有效至 2027 年 6 月 30 日。适用该通知的从业妇女，核实第一部分的参保缴费、医疗机构及其他法定条件后，按第六部分核验身份、生育及医疗证明。可依法调取的材料无需重复提供，允许告知承诺的生育证明适用该程序。缴费不足、基金与单位支付责任、具体给付金额另核。回放另设假设的 2026 年申请，以校验旧证明和婚姻状况不改变该通知范围内的检查；申请时点及适用依据仍需查明。[国务院条例](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html) · [2026 年上海通知](https://www.shanghai.gov.cn/gwk/search/content/79e981546eaf4727ae47502f4de955b8) · [浦东现行办事页面](https://zwdt.sh.gov.cn/govPortals/bsfw/item/1ec26fae-2a0d-418b-9db6-c7ac5c00e8c6) · [Lean 模型](../CnLaw/Semantics/Social/MaternityInsurance/ShanghaiBenefit.lean)

## 业主名册与未回票的计票边界

适用场景为2026年12月一个住宅小区对续聘物业服务人作出的普通单项纸质表决。输入包括完整名册、全小区统一的身份编号和面积单位、经核实的明示表决、有效送达及截止事实。稳定身份、共有代表、代理、会议召集及其他程序由外部依法核定。[《民法典》第140、278条](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [区分所有权司法解释第8、9条（2020年修正）](../corpus/condominium_ownership_interp.md)

| 依据 | 输入和结果 | 代码 |
| --- | --- | --- |
| 司法解释第9条 | 按其允许的口径，同一买受人持有三套计一人，三套面积相加。建设单位的未售及已售未交付部分合并计一人。重复房号、争议身份或同一人的多套表态不一时待核。 | `countRegister`、`title_grouping_example` |
| 司法解释第8条 | 依次用登记面积、确认尚未登记时的实测面积、确认尚未实测时的合同面积。优先证据未知、选用面积缺失或为零时待核。 | `parcelArea`、`missing_area_iff`、`missing_evidence_blocks_count` |
| 《东莞市物业管理条例》第17条 | 明示弃权的业主计入参与人数和面积，未投票者不计入参与。 | `abstention_and_silence` |
| 上海《业主大会议事规则示范文本》第13条 | 以小区已依法采用的处理条款为准。有效送达、截止未表态，才按选项不计参与、计为弃权或随多数。自定选项、选项不明、送达待查均须外部核定。 | `tally`、`missing_silence_rule` |
| 《民法典》第278条 | 将名册得到的两个维度交给已有的参与和同意门槛。100名等面积业主中35赞同、25反对、40未回，按不计参与、随多数、视为弃权得到参与/同意60/35、100/75、100/35。 | `decision`、`three_renewal_tallies` |

每个专有部分有一张纸票。“随多数”仅在同一意见按已表态的业主人数、专有面积及原始纸票张数都严格过半时给出结果。一位业主的三套房各1面积单位并均投反对，另两位各10面积单位并投赞成。赞成在人头和面积上占优，票张却为2比3，随多数返回待核。平票、三种口径分歧或其他未明条件均须依实际规则解释。该限定是计算的适用范围。第278条的数量结果不能证明决议效力。在假设算例中，所有明示票均有效，所有未回票均已有效送达，续聘事项不涉特别程序。原议题另列的海悦花园案涉及2021年业主表决，上海二中院案号为（2022）沪02民初16号。2026年市级示范文本仅供依法采用其选项的小区使用。[东莞条例（2024年6月1日施行）](https://dgrd.dg.gov.cn/dgrd/ggtz/202404/c8388556f9874bf6a574b507d6149ab6.shtml) · [沪房物业〔2026〕85号及附件](https://fgj.sh.gov.cn/wyglgw/20260625/f2fddba1721d4bb89b37deeef47248a7.html) · [模型](../CnLaw/Semantics/CivilCommercial/Property/OwnersBallots.lean) · [原议题 #174](https://github.com/lean-cn-law/lean-cn-law/issues/174)

## 共有部分经营净收益、分配与用途请求

适用于2021年1月1日起施行的[《民法典》物权编](../corpus/civil_code_property.md)和[建筑物区分所有权司法解释（2020年修正）](../corpus/condominium_ownership_interp.md)。共有范围、相关权利人、实际收入、成本及分配决定效力均须外部核定。[模型与算例](../CnLaw/Semantics/CivilCommercial/Property/CommonIncome.lean) · [专题 #1404](https://github.com/lean-cn-law/lean-cn-law/issues/1404)

| 依据 | 核验边界 | Lean 声明 |
| --- | --- | --- |
| 第282条 | 以分计，收入恰等于核定合理成本与共有净收益之和。成本等于收入时净额为零，成本待核或超过收入时留待审查。 | `net_income_iff`、`net_review_iff`、`cost_boundaries` |
| 第283条（仅收益分配） | 仅对已依法确定的可分配额使用明确有效的比例约定。确认没有约定或约定不明确时，按各业主专有部分面积占比。约定待查、无法用比例表达或权重数据错误时不擅自改按面积分配。 | `agreed_allocation`、`area_fallback`、`pending_blocks` |
| 第283条的计算实现 | 名册非空且业主编号互不重复，权重逐人对应，总和为正。面积须均为正，约定可含个别零权重。各份额共用权重总和作分母，分子为可分配额乘以各自权重。合计等于可分配额，每份不超额，加入留存额和合理成本后还原总收入。 | `allocation_iff`、`invalid_inputs_block`、`conservation`、`one_fen_example` |
| 司法解释第14条第2款 | 擅自经营时，权利人请求将净收益补充专项维修资金或用于业主共同决定的其他用途，法院应予支持。行为人对成本支出及其合理性举证。金额待核时保留举证责任，前提不齐时不判断其他救济。 | `use_claim_iff`、`unassessed_cost_claim` |

名册完整性、编号与权重的顺序对应、同一单位的面积证据（参见解释第8条）以及分以下尾差结算均留给外部核实。用途须结合[《物业管理条例》第54条](https://www.huaihua.gov.cn/cgzfj/c108776/202609/85a37ed204d24ae496f6f45d2f8684d5.shtml)等另行审查。模型不推定全额派现，不审查第278条的决议效力，也不处理条例第63条的行政责任。

## 离职竞业限制补偿

离职竞业义务的效力、已履行的月份及劳动者的支付请求由事实认定。全国解释（一）第36条适用于约定竞业而未约定离职补偿的情形，月额取离职前十二个月平均工资的30%与履行地最低工资中的较高者。第37条下有效的金额约定经核定后按约执行，另有约定需先审查。仅有低额比例时可保留待裁判状态。只有补偿条款被认定无效且裁判采纳第36条补充计算时，才进入该金额分支。已约定补偿但金额待查时，仍须查明约定。解释（二）第13条自2025年9月1日施行，现行审查所需的秘密接触和限制相称性判断作为前提，上海案例的裁判早于该解释。

上海二中院（2023）沪02民终6942号中，法院结合统一预拟且反复使用的格式条款、24个月的期限、100万元违约金及每月2,590元补偿，认定补偿标准条款无效。约定金额约为工资的5.8%，这一案件事实本身不足以确定条款效力。2021年8月至2022年6月的11个月，按45,000元的30%得每月13,500元，减已付2,590元，补差共120,010元。后来完全未付的期间另计。模型逐月计算已证明的正差额，实际结算舍入、跨月冲账和不足整月的金额须另有依据。

深圳条例第2条限定于特区内企业技术秘密保护，第21条列明适用人员。在第24条范围内，未约定或约定低于离职前十二个月平均工资一半，采用一半；约定恰好达到或高于该标准时保留约定。在约定限制和补偿、离职后因用人单位原因三个月未付款的情形，解释（一）第38条支持劳动者的解除请求。本项函数只判定全国解释第38条的请求条件。深圳条例第25条另规定未按月支付后，劳动者在违反约定之日起30日内可要求一次付清未付补偿并继续履行；未在30日内作该要求的，可通知解除。实际请求、通知和解除日期须另行确定。 [解释（一）第36至38条](https://www.court.gov.cn/zixun/xiangqing/282121.html) · [解释（二）第13条](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [上海二中院案例](https://m.thepaper.cn/newsDetail_forward_27013295) · [深圳条例第2、24条](https://www.sz.gov.cn/zfgb/2020/gb1164/content/post_8047987.html)

[NoncompeteCompensation](../CnLaw/Semantics/Social/LaborContract/NoncompeteCompensation.lean) · [#175](https://github.com/lean-cn-law/lean-cn-law/issues/175)

## 《公司法》董事会双过半与上市公司关联董事回避（`CnLaw/Semantics/CivilCommercial/Company/BoardRecusal.lean`，共 24 条公开语义定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第68条第1款、第73条第2–3款、第120条第2款、第124条第1–2款 | 普通董事会过半出席与全体过半通过充要条件、4 人董事会出席过半非全体过半反例、偶数董事会 `k:k` 对半僵局 | `OrdinaryBoardTally`, `OrdinaryBoardResult`, `ordinaryBoardVote` | `ordinary_none_iff`, `ordinary_approved_iff`, `ordinary_quorum_not_met_iff`, `ordinary_rejected_iff`, `ordinary_approval_implies_quorum`, `ordinary_attending_majority_insufficient`, `ordinary_even_board_split_deadlock` |
| 《公司法》第139条（对照第124条） | 上市公司关联董事回避双门槛、零关联等价性、无关联董事不足三人强制移交股东会，以及从三人减至两人时决策机关切换的两组对偶定理 | `ListedRecusalTally`, `DecisionOrgan`, `Art139Outcome`, `art139BoardVote` | `art139_none_iff`, `art139_refer_iff`, `art139_quorum_not_met_iff`, `art139_approved_iff`, `art139_rejected_iff`, `art139_unrelated_total_lt_three_always_refers`, `art139_zero_related_agrees_with_ordinary`, `art139_three_to_two_recusal_organ_shift`, `art139_three_unrelated_attendance_three_to_two_shift`, `art139_four_unrelated_three_present_requires_unanimous` |
| 《公司法》第125条第1款、第139条第2句 | 按已核实的参会和书面委托计票、关联董事投票和代理禁令，以及关联董事缺席与回避的计票等价 | `SeatAction`, `DirectorSeat`, `tallySeats`, `evalListedBoardSeats` | `seat_related_nonrecusal_rejected`, `seat_related_proxy_rejected`, `seat_counts_consistent`, `tallySeats_produces_valid_tally`, `seat_level_fifth_director_four_way_contrast` |

适用边界：以公司依法设三人以上董事会（不含第 75、128 条单名董事公司）、会议经合法召集通知、关联关系、代理人为实际出席的其他董事、书面授权范围及席位未重复代理均已经核实为前提；不涉及第 135 条重大资产/担保及第 162 条股份回购等特别门槛，不新增 `SEMANTIC_FAULTS`。

## 非全日制用工的工时、小时工资与结算周期

本节使用《劳动合同法》2012 年修正本，修正决定自 2013 年 7 月 1 日起施行。模型直接定位库内第 68 条以及第 72 条第 1、2 款，既有第 70 条试用期模型不变。[仓内法条](../corpus/labor_contract_law.md) · [官方修正本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · [Lean 模块](../CnLaw/Semantics/Social/LaborContract/NonFullTimeWork.lean) · [#311](https://github.com/lean-cn-law/lean-cn-law/issues/311)

| 条款 | 核验规则 | 模型与定理 |
|---|---|---|
| 第 68 条（日均） | 同一用人单位一般平均每日不超过 4 小时。核实平均所用期间和应计日数后，以工作分钟数比较 `240 × 日数`，不做除法取整，也不把 4 小时当作单日硬上限。 | `checkDaily`、`daily_pending_iff`、`daily_threshold`、`daily_boundary` |
| 第 68 条（周累计） | 同一用人单位经核实的一周累计不超过 24 小时。24 小时达标，24 小时零 1 分钟超限。 | `checkWeekly`、`weekly_pending_iff`、`weekly_threshold`、`weekly_boundary` |
| 第 72 条第 1 款 | 小时计酬标准按整数分/小时与单位所在地人民政府规定的适用最低小时工资标准比较。恰等于标准达标，低 1 分未达标。例如假设标准为 25.00 元/小时，25.00 元达标，24.99 元未达标。 | `checkHourlyWage`、`hourly_wage_pending_iff`、`hourly_wage_threshold`、`hourly_wage_boundary` |
| 第 72 条第 2 款 | 结算支付周期以核实后的日数输入，不以任意两笔转账间隔代替。15 日达标，16 日超限。只有经核实整个周期长度为 0 时才传入 0；在结算当日付款并不缩短周期。 | `checkPaymentCycle`、`payment_cycle_pending_iff`、`payment_cycle_threshold`、`payment_cycle_boundary` |

《最低工资规定》第 5、7、12 条区分小时与月标准，并涉及地区差异及正常劳动下的比较口径。首先核定单位归属、当地标准和适用期间、可比工资项目以及实际结算支付周期。最低小时工资不由月标准倒算，分/小时输入不对无法以整数分精确表达的费率取整。日均分母为零、分钟数超过相应天数或一周所能容纳的时间、或最低小时工资输入为零，均作为无效输入待核，并非法条新增门槛。[《最低工资规定》](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211230630480094696.pdf)

`assess` 为一名劳动者在一家用人单位分别输出四项结果。归属待核时四项均待核，不合并不同单位的工作时间。第 72 条适用性待核时两项报酬结果均待核，不影响工时比较。其余缺失事实只影响对应项。例如，已核定按 7 日作平均的算例中，累计 1,441 分钟超出周上限，但日均仍达标。是否以小时计酬为主、是否存在劳动关系及用工性质均不由该模型推定。这是规则核验，不登记为缺陷。

## 首次用工未签书面劳动合同的二倍工资期间

适用范围是同一用人单位首次用工并连续至补签或满一年边界，且已核定个案适用法释〔2025〕12 号。法源为《劳动合同法》2012 年修正本（2013-07-01 起施行）、国务院令第 535 号（2008-09-18 起施行）和《劳动争议司法解释（二）》（2025-09-01 起施行）。这是现行规则核验，不涉及续签、劳动关系提前终止、工资基数或仲裁时效。[劳动合同法](../corpus/labor_contract_law.md) · [实施条例](../corpus/labor_contract_law_impl.md) · [解释（二）](../corpus/labor_dispute_interp2.md) · [Lean 模块](../CnLaw/Semantics/Social/LaborContract/FirstHireDoubleWage.lean)

| 条款 | 核验规则 | 模型与定理 |
|---|---|---|
| 《劳动合同法》第 10 条第 2 款、第 82 条第 1 款，实施条例第 6 条第 2 款、第 7 条 | 从用工满一个月的次日起计，至补签前一日与满一年前一日二者中较早的一日。满一年仍未签的，末日为满一年前一日。若截至起算日已经补签，期间为空。 | `Facts.stop`、`signed_inclusive_bounds`、`unsigned_inclusive_bounds`、`no_period_at_or_before_first_chargeable` |
| 解释（二）第 6 条 | 已核定的完整计算月按月计。不满月只计算落在起止区间内、且未由整月覆盖的已核定实际工作日；同一日不重复计入。缺少零头考勤时，不把未知计为零。 | `Calendar.completedEnds`、`completed_month_iff`、`partial_workday_iff`、`partial_workdays_pending` |
| 解释（二）第 7 条 | 分开记录无成立的例外、用人单位已举证证明例外、例外尚待查明。例外按已核定的三类法定事由区分：不可抗力、劳动者本人故意或重大过失、法律或行政法规规定的其他情形。用人单位须证明该事由导致未订立。例外只涉及部分期间或范围尚未核定时，本模型不对整个期间作豁免或应付认定。 | `Art7Evidence`、`Art7Ground`、`art7_proved`、`art7_pending` |
| 《劳动合同法》第 14 条第 3 款、实施条例第 7 条、解释（二）第 9 条 | 满一年仍未签，当日起视为已订立无固定期限合同，用人单位应当立即补订书面合同。劳动者的补订请求仍可支持，但不因未及时补订而续计拟制期间的二倍工资。若仅知补签与满一年是同一天，期间仍止于前一日，模型不从日粒度数据推断当日二者的先后。满一年后有书面合同的，签署日能够确定，但该文本是否完成对已拟制合同的书面补订仍需核实。 | `YearResult`、`unsigned_at_year`、`signed_on_year`、`signed_after_year`、`no_wages_on_or_after_anniversary` |

输入采用连续公历日序号。首个计付日、满一年日及二者之间所有完整计算月的分段由外部核定，Lean 检查日期顺序和分段约束，不用固定天数代替月或年，也不预断个案应采用哪种月度划分。签约日是核定的首份书面合同实际订立日，不是追溯生效日。只有查明截至核验日确未订立时，才能输入未签。签约状态不明不作判定。整月对齐且无成立的例外时，`legacy_aligned_grace` 和 `legacy_aligned_cutoff` 证明结果与保留的 `doubleWagePenaltyMonths` 一致，包括 11 个月封顶。

两个验收例均于 2026-06-01 入职且无例外。2026-08-05 补签的，计算 2026-07-01 至 2026-08-04，8 月 1–2 日未工作、3–4 日工作，得到 1 整月和 2 个实际工作日（`august_fifth_example`）。至 2027-06-01 仍未签的，计算 2026 年 7 月至 2027 年 5 月共 11 整月，自 2027-06-01 起适用合同拟制、可请求补订且不续计二倍工资（`anniversary_example`）。

## 企业年金方案终止与后续义务

[《企业年金办法》第 12、13 条](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211230641789213268.pdf#page=4)（人力资源社会保障部、财政部令第 36 号，2017 年 12 月 18 日公布，2018 年 2 月 1 日起施行）。第 32 条同时废止试行办法，并给不一致的既有方案一年变更期。这里核验适用该版本的已生效企业方案，每次变更或终止分别计算。[锁定原文](../corpus/enterprise_annuity_measures.md) · [Lean 证明](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuityTermination.lean) · [认领 #640](https://github.com/lean-cn-law/lean-cn-law/issues/640)

- **终止条件**。第 12 条第（二）项要求不可抗力等原因致使方案无法履行。是否构成不可抗力、是否有因果关系均须事先查明。其他符合该项的原因、第（一）项依法解散等致使无法履行、第（三）项约定条件成就，各自足以触发终止。见 `occurrence_alone`、`terminates_iff`。
- **报告与通知**。企业在变更或终止后 10 日内向人力资源社会保障行政部门报告，并通知受托人。以依法核定的日序为输入，事件当日事后为 0，不推算日历或顺延。首次报告至第 10 日均在期内，从第 11 日起为迟报。尚未报告时，第 10 日届满前仍可报告，第 11 日起为逾期未报。另查是否已通知，不单独判定通知迟延。见 `filed_boundary`、`outstanding_boundary`、`late_despite_notice`。
- **清算与账户**。仅变更不触发第 13 条第二句。终止后分别核对企业是否按国家有关规定清算基金、是否按第四章处理，均不套用报告的 10 日期限。第 20 条第（二）项使已计入个人账户的企业缴费及收益全额归属。第 23 条规定原个人账户由法人受托机构发起的集合计划所设保留账户暂管，原受托人为企业年金理事会时由企业与职工一方协商选择法人受托机构管理。[《企业年金基金管理办法》第 68 条](https://rst.fj.gov.cn/fw/xzqlyx/bssxyj/201912/t20191212_5149222.htm)另规定单一计划终止时由受托人组织清算组，清算组在清算完成后 3 个月内提交清算报告。该办法第 70 条进一步限定单一计划终止时转入原法人受托机构发起的集合计划的保留账户，原受托人为企业年金理事会时由企业与职工协商选择法人受托机构。模型以本次判定替换传入的第 12 条终止标签，保留其他独立归属事由（`vesting_ground_iff`），清算和第四章处理的完成情况由外部核定，不模拟经办。见 `amendment_only`、`termination_duties`、`termination_full_vesting`。

## 用人单位能查职工哪些社保记录？

[《社会保险个人权益记录管理办法》](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5195216/content.html)（[人社部令第 14 号](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229562915427822.pdf)，2011 年 6 月 29 日公布，7 月 1 日起施行）第 15 条第 3 款允许参保用人单位凭有效证明文件向经办机构免费查询。[Lean 模型](../CnLaw/Semantics/Social/SocialInsurance/EmployerInsuranceQuery.lean)区分两类请求。

- 本单位缴费情况单独判断，不受某一职工在职期间限制（`own_iff`）。
- 对职工记录，只有请求中属于该职工在本单位工作期间、且落入第 2 条第（一）或（二）项的字段才保留，包括登记、缴费和相关补贴。即使在职，第（三）至（五）项中的待遇资格及领取、缴费年限及个人账户、其他权益信息也不能据此提供（`employee_iff`）。

甲单位已参保且持有效证明，职工 7 月入职并持续在职。6 月原单位缴费早于入职，8 月待遇领取超出项目范围，三项中只保留 8 月本单位缴费（`july_hire`）。月份仅用于此例。每次固定一家单位和一名职工，按核定的记录归属时点及任职事实逐字段判断，可表示多段任职。单段示例以首个在职时点和首个不再在职时点为界，空区间或倒置区间不放行职工字段（`spell_boundaries`）。

第 22 条禁止经办机构向任何单位和个人提供全库交换或超范围信息。全库交换、单位未参保或证明无效时，本路径均返回空列表（`blocked`）。模型不判定其他依据下的权限，包括第 15 条第 2 款本人或委托查询、第 17–21 条其他使用及查询程序，也不处理第 31 条的会计等材料特别规定和其他监管规则。

## 《企业年金办法》第 15 条的年度缴费上限

人力资源社会保障部、财政部令第 36 号，2017 年 12 月 18 日公布，2018 年 2 月 1 日起施行。核验第 15 条第 1 款前两句。[官方原文](https://zhrsj.zhuhai.gov.cn/gkmlpt/content/2/2714/mmpost_2714680.html) · [入库文本](../corpus/enterprise_annuity_measures.md) · [Lean](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuityCaps.lean)

以分为单位，W、E、P 分别为同一企业同一年度经核定的职工工资总额、企业缴费和全体职工个人缴费之和。第一句要求 `100 × E ≤ 8 × W`，第二句要求 `100 × (E + P) ≤ 12 × W`。`check` 分别给出两项结果，`passes_iff` 证明两项都满足才通过，且两项满足即通过。任一金额缺失时待核（`pending_iff`）。工资总额确为零时，仅两项缴费均为零才通过（`zero_payroll_iff`）。

`both_at_limit` 证明两项均取各自允许的最大整分额时通过。此时职工再多缴一分，仅合计超限（`combined_only_over`）。工资总额至少 25 分时，从职工缴费中移一分给企业承担，合计不变，仅企业超限（`employer_only_over`）。25 分是保证有一分可移的充分条件。模型不推定职工固定缴费 4%，也不核验协商过程、代扣代缴或方案整体合规性。

## 《企业年金办法》第 18 条个人账户分配额的五倍上限

人力资源社会保障部、财政部令第 36 号，自 2018 年 2 月 1 日起施行。模型核验第 18 条第二句的数值上限。第一句要求合理确定差距，第 17 条要求按方案分配，两者另行核实。

同一企业、同一期、同一组经核定的 n 名参加职工，以分计量企业缴费实际计入这些个人账户的总额 T 和最高额 M。排除个人缴费、收益及第 21 条暂未分配款。仅在当期企业缴费全部计入这组账户时，才可直接使用缴费总额。任一事实缺失、n = 0、M > T 或 T > M × n 时待核。人数为正、全部入账额为零时满足乘积不等式。

对一致的输入，`compliant_iff` 和 `exceeds_iff` 以 M × n ≤ 5 × T 和严格超出区分结果，无需舍入平均额。固定人数和总额，降低最高额且数据仍可实现时保持合规。在最高额增加一分仍不超过总额的前提下，恰好跨过上限的充要条件为 M × n ≤ 5 × T < M × n + n（`one_fen_crossing`）。

[第 18 条 / Art. 18](https://zhrsj.zhuhai.gov.cn/gkmlpt/content/2/2714/mmpost_2714680.html) · [Corpus](../corpus/enterprise_annuity_measures.md#L91) · [Lean](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuityAllocation.lean) · [#533](https://github.com/lean-cn-law/lean-cn-law/issues/533)

## 企业年金基金管理机构数量与角色冲突

[《企业年金基金管理办法》](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229553899666697.pdf#page=2)第 5–6 条。四部门令第 11 号于 2011 年 2 月 12 日公布，依第 88 条自同年 5 月 1 日施行，原试行办法同时废止。采用[人社部令第 24 号](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/201506/t20150624_145554.html)于 2015 年 4 月 30 日公布施行的[修订文本](../corpus/enterprise_annuity_fund.md)。

[AnnuityFundRoles](../CnLaw/Semantics/Social/Pension/AnnuityFundRoles.lean) 按同一计划的完整名册和统一主体编号核验。受托人、账户管理人、托管人各须恰有一个主体，缺位或多家均不通过，重复记录只算一家。托管人不得是受托人或任一投资管理人。企业成立理事会受托时，该企业也不得是托管人。只有法人受托机构兼任账户管理人或投资管理人时，才能分别按相应业务资格援引第 6 条第 2 款。逐项核对不裁断同时兼任两职的许可范围。

结果仅覆盖上述机构条件。投资管理人名单即使为空，也只据此检查有无身份重叠。另须核查第 3 条合同、第 5 条按资产规模选任适量投资管理人、第 6 条第 1 款人员兼职限制及第 7 条业务隔离等要求。第 65 条第 1 款另要求法人受托机构设立集合计划时确定至少三名投资管理人。依第 87 条，国务院另有规定的从其规定。

## 企业年金基金管理办法第 56 条的账户管理费

[人社部等四部门令第 11 号，第 22 页](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229553899666697.pdf#page=22)。2011 年 2 月 12 日公布，第 88 条规定自同年 5 月 1 日起施行。采用 2015 年 4 月 30 日修订文本。适用前须排除第 59 条所涉改变本限额的调整和第 87 条所指国务院另有规定的情形。

> 第五十六条　账户管理人的管理费按照每户每月不超过5元人民币的限额，由建立企业年金计划的企业另行缴纳。
>
> 保留账户和退休人员账户的账户管理费可以按照合同约定由受益人自行承担，从受益人个人账户中扣除。

`CnLaw.Semantics.AnnuityAccountFee` 将第二款理解为承担方式的例外，两款共用 500 分上限。普通户指两类例外以外的账户。核验的是条文允许的路径，具体合同是否要求采用某一路径另行判断。

输入须先合并同户同月的全部收费，每户月恰好一行。账户类别和合同授权由外部核实。户数乘月数只适用于各月户数相同且记录齐全的情形，户数变动时按实际户月数计算。

## 企业年金方案何时因无异议生效

[《企业年金办法》](https://zhrsj.zhuhai.gov.cn/gkmlpt/content/2/2714/mmpost_2714680.html)（人力资源社会保障部、财政部令第 36 号，2017 年 12 月 18 日公布，2018 年 2 月 1 日起施行）第十条原文：

> 人力资源社会保障行政部门自收到企业年金方案文本之日起15日内未提出异议的，企业年金方案即行生效。

以第 6–8 条的建立和方案条件已经核实为前提。第 9 条按企业情况确定报送机关，中央所属、跨省和省内跨地区企业有专门规定。第 11 条变更后重新报送的文本另建记录。第 32 条废止原试行办法，施行时已生效方案的过渡变更另论。

[EnterpriseAnnuity.lean](https://github.com/lean-cn-law/lean-cn-law/blob/main/CnLaw/Semantics/Social/Pension/EnterpriseAnnuity.lean) 中，每份 `Filing` 代表一次报送。主管部门未收到文本或收件早于报送，`objectionDeadline` 不给出期限。以收件为零点，按已核定的法定日序计，首次异议偏移量 0 至 15 均阻断本路径，空值表示已确认截至观察时无异议。证据不全不能按无异议输入。`silence_event_iff` 刻画 `effectiveBySilence` 返回生效时点的充要条件。期满后首次提出异议不改变期满时的判断，后续效力另论。

[人社部发〔2025〕77 号](https://rst.ln.gov.cn/rst/ztzl/shbxxx/cjshbxqk/2026020316041143738/index.shtml)涉及简易范本和网上备案。[上海办事指南](https://zwdt.sh.gov.cn/govPortals/bsfw/item/c6f5b2bd-ffe3-4363-9dd0-3c4eea01865e)列明受理后出具复函的时限。模型仅核验第十条，不以受理或复函替代收件，不推算具体日历日期或节假日顺延。

## 企业年金补缴的两项上限

《企业年金办法》第 16 条（人力资源社会保障部、财政部令第 36 号，2017 年 12 月 18 日公布，2018 年 2 月 1 日起施行）。实行企业年金后，企业因经营亏损、重组并购等当期不能继续缴费，经与职工一方协商可以中止。事由消失后，企业和职工恢复缴费，并可根据本企业实际情况按中止时的方案补缴。[部令原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211230641789213268.pdf) · [语料](../corpus/enterprise_annuity_measures.md) · [Lean](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuityMakeup.lean)

`check` 以已依法中止并恢复缴费为前提。输入同一次实际中止的时长和按中止时方案核定的对应金额，缺少依据时返回待核定（`pending_iff`）。模型约定拟补缴总量含此前已补部分，覆盖时段去重，两侧用相同的精确时间单位，金额用分。仅当两项均未超限时，两项超出值才同时为零（`within_caps_iff`）。恰好达到两项上限也符合这两项限制。即使金额有余量，多补一个月仍超期一个月，反之亦然。

这是一般规则核验。通过两项检查仍需另核方案对具体时段和金额的约定。模型不认定中止事由、协商事实或行业附加条件，不处理第 31 条参照适用和第 32 条旧方案过渡。

## 《企业年金办法》第 19–22 条：权益归属与换岗账户处理

人力资源社会保障部、财政部令第 36 号于 2017 年 12 月 18 日公布，自 2018 年 2 月 1 日起施行。第 32 条同时废止《企业年金试行办法》，并要求不一致的既有方案自施行之日起一年内变更。本次锁定整部 32 条正式文本，语义核验只覆盖第 19–22 条。 [人社部规章库 PDF](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211230641789213268.pdf) · [中国政府网转载](https://www.gov.cn/zhengce/2022-08/31/content_5711313.htm) · [锁定语料](../corpus/enterprise_annuity_measures.md) · [Lean 模块](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuity.lean) · [认领 #303](https://github.com/lean-cn-law/lean-cn-law/issues/303)

| 条款 | 核验规则 | 模型与定理 |
| --- | --- | --- |
| 第 19 条第 1、2 款 | 个人缴费及其投资收益自始全归个人。已计入个人账户的企业缴费及其投资收益可按约定自始全归个人，或随本企业工龄增加逐步归属，最长八年完全归属。法律没有统一的逐年比例。 | `VestingPlan`、`personal_always_vested`、`from_outset_full`、`agreed_rate_nondecreasing`、`full_at_or_after_eight_years` |
| 第 20 条第（一）至（五）项 | 任一事由成立即完全归属。分别记录达到法定退休年龄、完全丧失劳动能力、死亡、第 12 条方案终止、非因职工过错由企业解除、因企业违法由职工解除、合同期满因企业原因不续订、方案约定的其他情形。无成立事由才按方案的工龄归属比例。 | `FullVestingGround`、`ground_overrides_schedule`、`agreed_rate_without_ground`、`full_rate_vests_only_allocated` |
| 第 21 条第 1、2 款 | 暂未分配的企业部分与已入个人账户但未归属的企业部分，连同各自收益，计入企业年金企业账户，不是退还企业的自有资产。后续按方案确定的比例和办法计入职工个人账户。模型核验给定的再分配记账总额不超过企业账户余额，不推定计划比例、受领人或时点。 | `settle`、`settlement_conserves`、`one_fen_split_exactly`、`credits_rejected_iff`、`credits_conserve` |
| 第 22 条第 1、2 款 | 换单位后新单位已建立企业年金或职业年金的，个人账户权益应随同转入对应年金。新单位两种年金均未建立，或处于升学、参军、失业期间，可暂由原管理机构继续管理，或由法人受托机构发起的集合计划的保留账户管理。此保留分支中，原受托人是企业年金理事会的，由企业与职工协商选择法人受托机构。 | `accountTreatment`、`must_transfer_iff`、`corporate_retention_without_receiving_plan`、`council_retention_requires_agreement`、`account_handling_preserves_worker_equity` |

验收例固定一份每满一年归属八分之一的示例方案。第六年末，个人缴费 1,000 元及收益 200 元在两案均全归个人。已入账户的企业缴费 3,200 元及收益 800 元，在普通主动离职且无其他完全归属事由时归属 3,000 元，其余 1,000 元计入企业年金企业账户。改为非因职工过错由企业解除，适用第 20 条第（三）项，企业部分 4,000 元全归个人。新单位有接收计划时，两案个人账户权益分别为 4,200 和 5,200 元，均依第 22 条转移。八分之一是例设，不是法定比例。 [机检算例](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuity.lean)

模型以已核定的完整本企业工龄月、按整月节点生效的归属表和已查明的事由为输入。未查明不等于无事由。使用按缴费来源区分的非负账户净额，投资盈亏已反映在各余额，不另算收益或损失，也不对分数分取整。未建模的事项包括第 23 条方案终止后的账户处理、个案能否参加新计划、实际划拨、税和待遇领取。

配套经办规则核对至 2026 年 12 月 11 日。《企业年金基金管理办法》第 69 条补充企业年金转移及集合计划保留账户；人社部规〔2017〕1 号第六部分及第七部分第（四）项，以及人社厅发〔2017〕7 号第 10、15、16 条另规定企业年金与职业年金的衔接及经办。人社厅函〔2026〕89 号第 4、6、7 条规定归属比例与转移金额确认、基金项目及争议处理，第 11 条将企业年金与职业年金互转交由前述规则处理；该规程自 2027 年 1 月 1 日实施。本模型不提前适用这些经办流程。 [基金管理办法](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229553899666697.pdf#page=26) · [人社部规〔2017〕1 号](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202008/t20200818_1985413.html) · [人社厅发〔2017〕7 号](https://jlsi.jl.gov.cn/zcfgjjd/jgsydwylbx/201703/t20170315_7254213.html) · [人社厅函〔2026〕89 号](https://rsj.panjin.gov.cn/2026_07/27_08/content-569698.html)

这是现行规则核验，不登记为立法缺陷。

## 企业年金理事会的职工代表席位

[《企业年金办法》](https://zhrsj.zhuhai.gov.cn/gkmlpt/content/2/2714/mmpost_2714680.html)（2017 年 12 月 18 日公布的人力资源社会保障部、财政部令第 36 号）第 5 条、第 26 条第 1 款。仅核验企业成立理事会作为受托人的情形。法人受托机构、第 31 条的参照执行和第 32 条对不一致的存量方案规定的一年变更期均不在模型内。办法自 2018 年 2 月 1 日起施行，2004 年《企业年金试行办法》同时废止。

对照[《企业年金基金管理办法》第 16–18 条](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229553899666697.pdf#page=5)（第 11 号令，2015 年修订），职工代表和理事会中的外聘专业人员由民主选举产生，企业代表由企业方聘任。输入以产生程序和资格已经核实为前提。模型将比例理解为占全体理事的比例，按三类身份逐人计一次。未任理事的顾问和工作人员不计入。第 20 条的出席和决议表决另论。

企业和职工双方均须有代表，外聘理事可以为零。固定总席位 N 时，职工代表下限为 ⌈N/3⌉。对任意 N ≥ 2，该下限可实现，少一席即不足。原已达标时，增加一名外聘理事后不再达标，当且仅当原职工代表恰占三分之一。

企业代表 4 人、职工代表 3 人、外聘专业理事 2 人，共 9 席，3 名职工代表恰好达标。再增加 1 名外聘理事后，10 席至少需要 4 名职工代表，原有 3 名不足。同为 10 席，三类人数分别为 4、4、2 时达标。 [Art. 26(1)](../corpus/enterprise_annuity_measures.md#L133) · [Lean](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuity.lean)

## 《企业年金办法》第 24、25 条的本人领取条件

人力资源社会保障部、财政部令第 36 号于 2017 年 12 月 18 日公布，自 2018 年 2 月 1 日起施行。模型仅核验在世职工本人从其企业年金个人账户直接领取的条件。适用的国家规定退休年龄和劳动能力丧失程度由外部核定。距该年龄的时间差在到龄前为负，恰好到龄为零，须用精确单位保留正负号。

依第 24 条第（一）项，达到该年龄或完全丧失劳动能力，任一条件即足以按月、分次或一次性领取，两者可以同时成立。以全部或部分账户资金购买商业养老保险产品的选择及相应合同待遇和继承权不在模型内。

第 25 条在各项事由均不成立时禁止提前提取。仅有第 24 条第（二）项出国（境）定居事由时，可根据本人要求一次性支付给本人。未提出要求时，模型不据此许可支付，也不推定定居事由不存在。第（三）项处理职工或退休人员死亡后的余额继承，超出在世职工本人领取的范围。

[部门规章原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211230641789213268.pdf#page=7) · [仓内语料](../corpus/enterprise_annuity_measures.md#L121-L129) · [Lean](../CnLaw/Semantics/Social/Pension/EnterpriseAnnuityWithdrawal.lean)

## 《劳动争议调解仲裁法》第 27 条：申请仲裁时效

法律自 2008 年 5 月 1 日起施行。本次收录全部 54 条，语义核验只覆盖第 27 条。另核人社部《劳动人事争议仲裁办案规则》第 26–28 条。第 27 条所问的是申请是否在时效期间内。诉讼中能否提出仲裁时效抗辩仍由《劳动争议司法解释（二）》第 20 条的独立模型处理。[法律语料](../corpus/labor_arbitration_law.md) · [国家信访局转载全文](https://www.gjxfj.gov.cn/gjxfj/fgwj/flfg/webinfo/2014/05/1601761496835395.htm) · [办案规则](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229545889175624.pdf) · [解释（二）](../corpus/labor_dispute_interp2.md)

| 第 27 条 | 核验规则 | Lean 定理 |
| --- | --- | --- |
| 第 1 款 | 普通争议从已核定的知道或应当知道权利受侵害之日起适用一年期间。最后一日截止时点本身仍在期间内，晚于截止时点或次日才提交则超期。 | `ordinary_without_events`、`last_day_and_next`、`leap_year_example` |
| 第 2 款 | 一方对对方主张权利、向有关部门请求救济，或对方同意履行，已核实且发生在期间内时，从该日重新算一年。已届满后的行为不能作为该次中断。 | `timely_interruption_restarts`、`late_interruption_cannot_restart`、`known_expiry_never_becomes_timely` |
| 第 3 款 | 已核实的不可抗力或其他正当理由导致无法申请时，按完整暂停日核算。障碍消除后接续剩余期间，不重新取得一年。 | `suspension_preserves_remaining`、`suspension_on_nominal_end_resumes_with_zero_days` |
| 第 4 款 | 劳动关系存续期间发生的欠薪，劳动者在职时申请不受一般一年时效限制；劳动关系终止后，时效从终止日起算。 | `wage_exception_iff`、`wage_termination_starts_clock`、`wage_example` |

**复算。** 同一笔工资自 2022-06-20 起拖欠。劳动者如果在 2024-06-17 在职时申请，不受一年时效限制。如果劳动关系于 2024-06-18 终止，且没有其他时效事件，取核定的最后一日 2025-06-18，则当日截止时点或之前仍在期间内，次日已超期。普通争议也从 2024-06-18 起算时，若 2025-03-18 有一次有效中断，新的最后一日为 2026-03-18。同日开始中止且于 2025-06-18 恢复的独立对照中，原期间暂停 92 天，最后一日为 2025-09-18。对 2025-12-01 的申请，前者仍在期间内，后者已超期。两例均假设所列最后一日不顺延。[模型与复算](../CnLaw/Semantics/Procedural/LaborArbitration/Limitation.lean) · [认领 #270](https://github.com/lean-cn-law/lean-cn-law/issues/270)

`assess` 接受已认定的请求性质、欠薪发生或权利受侵害的起算事实、劳动关系终止日及同一请求的有序时效事件。已核定的日历分别给出未顺延的一年末日和适用节假日等规则后的最后一日，不把一年写死为 365 天，也不把旧末日的顺延天数计入中止后剩余期间。最后一日还须输入是否晚于适用截止时点。日历或必要的截止时点待查、所录日期倒置，或中止区间不合条件时，限定期间分支保留 `none`。办案规则第 19 条允许在其未规定仲裁期间算法时参照民事诉讼规则，模型不据此预设第 27 条时效一律适用某种算法。

中止按完整日核算，首个暂停日须晚于模型已处理日期，不直接处理同日起算与中止、日内障碍或仅从顺延日开始的中止。两段连续且已核实的障碍可合并录入。其他同日事件的实际先后仍须事先核实。终止分支只接受起算日起的事件，主张、救济或履行承诺是否确属同一请求须先认定。核验不等于判定仲裁受理、时效抗辩或实体请求结果，也不判断届满后履行承诺对抗辩的其他影响。[办案规则第 19 条](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229545889175624.pdf#page=6) · [广州人社对终止后中断、中止的说明](https://rsj.gz.gov.cn/zmhd/cjwt/ldbz/content/post_11008913.html)

## 劳动仲裁开庭前的两道期限（第 35 条）

[《中华人民共和国劳动争议调解仲裁法》第 35 条](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml)（2008 年 5 月 1 日起施行）规定仲裁庭的通知义务、当事人的延期请求和委员会的决定权。[《劳动人事争议仲裁办案规则》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html)（人社部令第 33 号，2017 年 7 月 1 日起施行）第 38 条重申该程序，第 80 条明确规则中的五日、三日均为工作日。

在上述规则适用的一般程序中，取开庭日为工作日序号 H，向前数时不计开庭日，计入倒排所得的截止日。仲裁庭最迟应在 H − 5 将开庭日期和地点书面通知双方。分别核对申请人和被申请人的有效送达日，任一方未获通知、迟收、非书面或缺少日期或地点，均不满足双方法定通知要求（`notified_iff`、`both_iff`、`either_missing`、`either_late`）。

一方最迟可在 H − 3 以正当理由请求延期。两个截止日相差两个工作日，申请期限从开庭日倒排，独立于各方收件日。双方均在 H − 5 收到完整书面通知，一方在 H − 3 有正当理由提出请求，符合条件，仍须等劳动争议仲裁委员会决定。当天无正当理由只满足时间要求，H − 2 才申请则即使有正当理由也已迟于该期限。模型分别记录是否及时、是否符合请求条件和委员会决定（待定、同意或拒绝），不从前两项推导决定（`deadline_spacing`、`request_iff`、`decision_preserved`、`boundary_cases`）。

[Lean 模型](../CnLaw/Semantics/Procedural/LaborArbitration/Hearing.lean)要求事先核定同一工作日历上的序号、送达事实和理由是否正当。通知输入的 `none` 表示确认未通知。规则第 19、20 条涉及期间计算和送达，包括特定情形下的视为送达。模型不处理节假日换算、送达认定、简易处理（第 59、60 条）、集体争议特别通知（第 64 条）或缺席后果。

## 跨年弹性退休的最低缴费年限核验

全国人大常委会《决定》于 2024 年 9 月 13 日通过，第四项批准国务院《办法》，第五项自 2025 年 1 月 1 日起施行，并停止施行两份旧暂行办法中有关退休年龄的规定。人社部发〔2024〕94 号于 2024 年 12 月 31 日印发，自 2025 年 1 月 1 日起施行。语料保留《决定》全文、国务院《办法》第 1–9 条及四份附件，以及人社部发〔2024〕94 号印发通知正文及《暂行办法》第 1–14 条。骨架在《决定》语料中索引国务院《办法》的条、款，不把《决定》的五项改写成条。附件按出生年月展开合并单元格，不改变单元格文字，核验覆盖 408 个出生月和 15 个年度门槛。[《决定》及四份附件](../corpus/gradual_retirement_decision.md) · [中国政府网正式发布](https://www.gov.cn/yaowen/liebiao/202409/content_6974294.htm) · [附件表格的政府转载](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_400014140) · [《暂行办法》语料](../corpus/flexible_retirement_interim_measures.md) · [北京市政府转载](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250929_4213668.html)

| 法源 | 核验规则 | Lean 定义或定理 |
| --- | --- | --- |
| 《决定》第一、四、五项，国务院《办法》第 1 条、附件 1–3，《暂行办法》第 14 条 | 按已核定的原法定年龄组（男 60 周岁、女 55 或 50 周岁）从出生年月计算法定退休年月。以原法定退休月是否在 2025 年 1 月及以后判断改革边界，逐步加月并封顶。改革前已达到原退休年龄者不进入核验。 | `statutoryMonth`、`statutory_before_reform`、`statutory_first_step`、`statutory_capped`、`assess_none_iff` |
| 国务院《办法》第 2 条、附件 4 | 2025–2029 年为 180 月，2030 年起每年增 6 月，2039 年及以后为 240 月。 | `minimum_baseline`、`minimum_ramp`、`minimum_cap` |
| 国务院《办法》第 3 条，《暂行办法》第 1、2、4 条 | 日历窗口最多提前或延迟 36 月，提前不得早于原法定退休月。恰好 36 月仍在窗口内，但提前仍须满足原年龄下限。第 2 条的提前至少 3 个月书面告知及第 4 条的协商一致、提前 1 个月书面约定、不再延长和有关人员按龄办理，须独立核实。 | `DateAllowed`、`date_allowed_early_iff`、`date_allowed_at_or_after_iff`、`early_limit_iff`、`delayed_limit_iff` |
| 《暂行办法》第 7、9 条及国务院《办法》第 2 条 | 提前退休取所选退休年，按龄或延迟取法定退休年。经办机构核准的退休月次月开始领养老金，首领月及其年份不参与取档。 | `assess_early`、`assess_at_or_after`、`delayed_across_rising_year`、`early_december_threshold` |

**复算。** 1969 年 9 月出生的男职工法定退休月为 2030 年 12 月。选 2029 年 12 月提前退休，门槛为 180 月。179 月不达标，180 月恰好达标。若退休月获核准，2030 年 1 月开始领养老金，门槛仍是 180 月，不是 186 月。延迟至 2031 年 1 月退休，185 月不达标，186 月恰好达标，不改用 2031 年的 192 月。`acceptance` 核对上述数值，`assess_credited_boundary` 核对任一有效窗口的零缴费、少一个月和达到门槛的情形。[模型与定理](../CnLaw/Semantics/Social/Pension/FlexibleRetirement.lean) · [认领 #289](https://github.com/lean-cn-law/lean-cn-law/issues/289)

本模型核验普通职工的日期和已核定缴费月数。`none` 表示日期不在模型适用范围，`some` 中的 `false` 表示日期有效而缴费不足。不认定职工年龄组、缴费记录、特殊工种或其他特别规定、延长缴费或一次性补缴资格、书面手续及经办审批结果。第 7 条已明确跨年取档，此处不登记为漏洞。[三部门有关司局答记者问](https://chinajob.mohrss.gov.cn/h5/c/2025-01-02/421886.shtml)

## 普通标准住宅尾盘分季申报

国家税务总局 2026 年第 3 号公告第六至八项适用于 2026 年 1 月 1 日前税务机关尚未出具清算受理通知书的项目。在有账可查、依法查账计征的项目中，按项目、所属季度和已核实的普通标准住宅类别归集完整的不含增值税收入与扣除额。单位面积扣除额以税务机关审核结果为依据，剔除清算时的相关转让税金，再据实扣除当次尾盘转让税金。审核结论出具前应递延申报的收入按第六项归入审核后的首个申报期。若有这类收入须归入某期，该期整体交由第六项的规则另行处理。[总局公告](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5246543/content.html) · [实施细则第 10、11 条](https://zhejiang.chinatax.gov.cn/art/1995/1/27/art_8409_11964.html)

模型证明当期增值额不超过扣除额 20% 时免税，超过 20% 且不超过 50% 时对全额增值按 30% 计算。总局算例中，收入 3,000 万元、扣除 2,800 万元，免税。对同一项目的两笔假设成交，119 万元和 121 万元各扣除 100 万元，同季申报为零，分季申报为 0 元和 63,000 元。模型使用分作输入，按百分之一分保存精确计算结果。算例给出各季申报时的计算值，售罄后是否重算及实际缴款取决于适用规则和实务证据。[总局解读及算例](https://fgk.chinatax.gov.cn/zcfgk/c100015/c5246546/content.html) · [#224](https://github.com/lean-cn-law/lean-cn-law/issues/224) · [Lean 模型](../CnLaw/Semantics/Economic/Taxation/LandAppreciationTail.lean)

## 道路交通安全法及实施条例的语料骨架

[《中华人民共和国道路交通安全法》](../corpus/road_traffic_safety_law.md)收录 2021 年 4 月 29 日第三次修正版本的第 1–124 条。[《中华人民共和国道路交通安全法实施条例》](../corpus/road_traffic_safety_law_impl.md)收录 2017 年 10 月 7 日修订版本的第 1–115 条。语料清单锁定正式来源、版本及文件摘要，Lean 骨架核验条号连续性和可定位的条、款引用。两份文本保留原条文所列的 2004 年初次施行日期。[国家法律法规数据库（法律）](https://flk.npc.gov.cn/detail?id=ff8081817ab231eb017abd617ef70519) · [国家法律法规数据库（条例）](https://flk.npc.gov.cn/detail?id=ff8080816f3cbb3c016f40f566c10e23) · [法律官方转载](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/7417885/index.html) · [国家行政法规库](https://xzfg.moj.gov.cn/front/law/detail?LawID=75)

实施条例第 52、69 条分别引用第 51、68 条的特定项。生成的引用边定位目标条，原文与项路径保留具体范围。道路交通事故损害赔偿司法解释第一部第 11 条两款可定位至道路交通安全法第 76 条，两部交通事故司法解释继续作为后续事故责任建模的补充法源。本次增量的验证范围为文本、编号、条款项结构与可解析引用。

## 增值税正式新表的跨期留抵

国家税务总局公告2026年第24号附件1主表、附件2主表填写说明（七）至（十二）：一般项目 0B03 取上一所属期 0B08；0B05、0B06 按表内有符号算式计算。只核验同一纳税人连续两个正式新表所属期，0B01、0B02、0B04 及起始 0B03 须为非负整数分。不判定抵扣资格或最终应纳税额。 [原始法源 / Official source](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html) · [模型边界 / Model scope](topics/economic/vat-credit-carryforward.md)

## 非居民企业股权转让分期收款的成本回收

国家税务总局公告2017年第37号第三条、第七条第三款、第十七条。仅对已确认适用源泉扣缴且已选择先回收成本的同一笔直接股权转让，复算分期收款的应税所得基数。不判断扣缴义务或适用税率。 [原始法源 / Official source](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194755/content.html) · [模型边界 / Model scope](topics/economic/nonresident-equity-installments.md)

## 阆中河滩地租金案的救济范围

2020 年，四川阆中一村民小组在租金分配方案中排除符合该家庭条件的出嫁妇女。听证时村组只同意把史某某一人纳入。史某某坚持起诉，检察机关支持起诉，同年 12 月法院撤销涉案条款。省检察院的公开记录载明，村组随后依判决调整方案，将史某某等数十名妇女纳入并重新分配租金。公开材料可核到重分配，个人实领金额和日期待进一步材料确认。[四川省检察院案例材料，第 14–16 页](https://www.sc.jcy.gov.cn/tzgg/jcgg/202404/P020240428616488473495.pdf#page=14)

本案发生时，2018 年修正的《妇女权益保障法》第 32、33 条保护集体收益分配中的平等权利，《物权法》第 63 条第 2 款提供撤销侵权决定的救济。现行法对照见《妇女权益保障法》第 55、56 条、《民法典》第 265 条第 2 款，以及 2025 年 5 月 1 日起施行的《农村集体经济组织法》第 8、13、18、56、57、64 条。现行法下，婚后是否已取得另一农村集体经济组织的成员身份，要单独核实。原案记载在嫁入地未取得承包地，该事实与成员身份分开记录。村民小组在何种条件下依法代行相关职能也须核实。[案发时的妇女权益保障法](https://www.12371.cn/2020/06/10/ARTI1591746655756849.shtml) · [物权法](https://www.audit.gov.cn/n7/n34/n58/c109665/content.html) · [现行妇女权益保障法](https://www.spp.gov.cn/spp/fl/202210/t20221030_591251.shtml) · [民法典](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250312_1958939.html) · [农村集体经济组织法](https://fgs.moa.gov.cn/flfg/202409/t20240911_6462349.htm)

模型给其他分配条件均已核实的两名参与人输入相同的排除条件。给一人破例只改变这一个人的入选结果，撤销共同适用的排除条款才使两人均可入选。其他分配资格仍不明时，结果继续待核，实际付款另据记录。两人算例中的第二人用于对照，无需提供其真实身份或个人收款。 [#262](https://github.com/lean-cn-law/lean-cn-law/issues/262) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Property/CollectiveDistributionRemedies.lean)

## 残疾人机动轮椅车登记中的住所和户籍

北京市交管局 2026 年 12 月 2 日发布的首次登记指南在第四部分分别列出本市住所和本市户籍要求。自 2026 年 5 月 1 日施行的《北京市非机动车管理条例》第 14、15、20 条规定登记、材料与查验，并授权制定登记具体办法。北京专项登记规定第三部分另将普通居民的首次登记指向户口所在地，对军人规定按居住地办理。本节复算指南的市级住所和户籍条件，具体机关按专项规定另核。个案实际结果及户籍门槛的依据仍需经办决定或其他权威材料支持。[北京指南](https://jtgl.beijing.gov.cn/jgj/93950/jwgk/fjdcgl/744001086/index.html) · [北京条例](https://www.bjrd.gov.cn/rdzl/dfxfgk/dfxfg/202512/t20251201_4315157.html) · [北京专项登记规定](https://jtgl.beijing.gov.cn/jgj/93950/jwgk/fjdcgl/606505/index.html)

杭州 2018 年修订的旧《杭州市残疾人机动轮椅车管理办法》第 8 条第 2 项要求本市市区常住户口。地方性法规于 2026 年修改为向车辆所有人住所地申请。杭州市政府令第 355 号修订后的办法第 5、8 至 10 条在住所地办理，允许非本市户籍申请人提交居住登记凭证或居住证，其他身体、材料、车辆及驾驶安全条件分别核实。2025 年全国人大常委会法工委备案审查报告涉及此类户籍限制，报告没有列出北京个案。[杭州旧办法](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=66635) · [杭州修法决定](https://hzdaily.hangzhou.com.cn/hzrb/2026/04/14/article_detail_1_20260414A053.html) · [杭州市政府令第 355 号](https://zfgb.hangzhou.gov.cn/9/106220263/t109220263064/530493.shtml) · [备案审查报告](https://news.bjd.com.cn/2025/12/27/11489497.shtml)

两个假设申请人具有相同本地住所和有效住所材料，其他条件均经核实，仅户籍不同。北京指南与杭州旧户籍条件筛出不同结果，杭州现行居住凭证路径允许二人均通过该项核验。模型把住所资格筛查与具体办理机关分开。按住所地确定办理机关的函数用于杭州现行这类路径。非本市户籍申请人是否持有有效居住凭证待查时，杭州居住凭证路径仍待核。旧版地域范围由适用依据先核定。 [#245](https://github.com/lean-cn-law/lean-cn-law/issues/245) · [Lean 模型](../CnLaw/Semantics/Administrative/VehicleRegistration/WheelchairRegistration.lean)

## 遗赠接受期限与诉讼当事人

本题适用2021年1月1日起施行的《民法典》和继承编解释（一）。旧《继承法》第25条使用“两个月”，跨时期事实需另审时际适用。依解释（一）第34条，诉讼中口头放弃经法院制作笔录并由本人签名也可成立。有效遗嘱将个人财产指定给法定继承人与赠与法定继承人范围以外的朋友，分别接入既有继承人与受遗赠人规则。遗嘱继承人放弃继承须在遗产处理前依法表示。继承开始后才知道遗赠的受遗赠人，按有证据支持的知悉日计算。无法确定日期时保留待认定结果。

生前已知遗赠的对照保留两项依据。石景山法院案例释法以死亡日为起点，原案的受遗赠人很快知道死讯。最高法2026年11月10日公布的征求意见稿第12条第1款提出从知道死亡之日起计算，作为拟议规则单列。截至2026年12月11日，此处引用的是公开征求意见文本。设1月10日死亡、3月26日知死讯、3月27日作出有效接受表示。按两种口径，第60日分别为3月11日与5月25日，前者逾期，后者及时。这是迟知75天的假设算例。若死亡当日即知死讯，两种口径在末日不顺延的情形下均判第60日在期内、第61日逾期。通用多解释内核记录同一见证的结论分歧。将案例外推到迟知场景尚待实证，征求意见稿按拟议分支处理，两者均不作为该假设的既定现行规则。

期间从次日计数，依法确定的首个工作日承接落在法定休假日的末日。末日接受与次日接受分列；最后一日依《民法典》第203条确定适用截止时刻。`proceduralStep` 分别核验最后一日的声明和程序审查时点。时刻待证时保留待核。解释（一）第44条适用于诉讼开始后。已及时接受遗赠，或者尚在期内且没有放弃权利的人，不愿参诉时应追加为共同原告。声明本身或其日期待证时保留待核。受遗赠人及时放弃或届满沉默则不再列为当事人。 [《民法典》第201、203、1121、1124、1133条](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [解释（一）第44条](https://www.court.gov.cn/zixun/xiangqing/282091.html) · [石景山法院案例](https://sjsqfy.bjcourt.gov.cn/article/detail/2024/02/id/7818576.shtml) · [解释（二）征求意见稿第12条](https://www.court.gov.cn/hudong/xiangqing/516691.html)

[LegacyAcceptance](../CnLaw/Semantics/CivilCommercial/Succession/LegacyAcceptance.lean) · [#172](https://github.com/lean-cn-law/lean-cn-law/issues/172)

## 《公司法》公积金提取、补亏顺位与简易减资分红限制（`CnLaw/Semantics/CivilCommercial/Company/ReservesWaterfall.lean`，共 37 条公开语义定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第210条第1–4款 | 先补以前年度亏损、10% 法定公积金按分上取整精确等价、50% 停提线“字面触发 vs 差额补足”双口径对照及年度利润分配下限与守恒核验 | `statReserve50PctReached`, `halfRegCapitalCeilFen`, `tenPctCeilFen`, `ReserveCapMode`, `AnnualProfitInput`, `minStatutoryReserveFen`, `maxPostStatutoryProfitFen`, `ProfitAllocationPlan`, `profitAllocationFloorAndBalance` | `halfRegCapitalCeilFen_iff`, `tenPctCeilFen_iff`, `tenPctCeilFen_le_self`, `tenPctCeilFen_eq_div_of_dvd`, `art210_prior_loss_absorption_conserved`, `art210_none_iff`, `art210_no_profit_after_loss_zero_extraction`, `art210_literal_50pct_cliff_universal`, `art210_literal_vs_capped_concrete`, `art210_capped_monotone_distributable`, `art210_capped_never_overshoots_50pct`, `art210_capped_agrees_away_from_cap`, `art210_allocation_conserved`, `art210_no_dividend_when_loss_uncovered` |
| 《公司法》第214条第2款、第225条第1–2款（联动财政部财资〔2025〕101号一（一）） | 任意公积金 → 法定公积金 → 合规可补亏资本公积金 → 简易减资补亏严格顺位瀑布、全账目守恒与简易减资金额与公告条件、按同一账目核对已先补亏的凭证 | `LossCoverScope`, `LossCoverInput`, `LossCoverResult`, `coverLossWaterfall`, `Art225ReductionRequest`, `art225ReductionPlanChecks`, `art225AfterReservesApplied` | `loss_waterfall_none_iff`, `loss_waterfall_conserved`, `loss_waterfall_stat_priority`, `loss_waterfall_capital_reserve_priority`, `loss_waterfall_simple_reduction_priority`, `loss_waterfall_scope_bounds`, `art225_request_none_iff`, `art225_request_valid_iff`, `art225_request_rejects_violations` |
| 《公司法》第225条第3款（联动第210条第1、3款） | 简易减资完成瞬间必禁分红、单靠 10% 法定公积金的 5 倍利润解禁下界（单年、多年度整除及上取整尾差界）、任意公积金 0.5 倍加速解禁及第210条提取义务分离效应 | `art225DividendLockCleared`, `totalFloorTenPct`, `totalCeilTenPct` | `art225_dividend_lock_none_iff`, `art225_dividend_lock_pass_iff`, `art225_post_reduction_blocks_immediate_dividend`, `art225_statutory_only_requires_5x_profit`, `totalFloorTenPct_mul_le`, `art225_multiyear_statutory_floor_requires_5x_profit`, `totalCeilTenPct_mul_le`, `art225_multiyear_statutory_ceil_requires_5x_bound`, `art225_discretionary_reserve_accelerates_unlock`, `art225_unlock_does_not_waive_art210_statutory_extraction`, `art225_full_lifecycle_concrete` |

适用边界：与既有 `Company/Basic.lean` 第 214 条第 3 款转增资本 25% 留存底线互不重叠；以注册资本为正、经审计财务数据及财资〔2025〕101 号可补亏资本公积金净额范围经外部核实为前提；决议程序、债权人公告/附注披露、第 210 条第 4 款分红比例约定及第 211、226 条违规责任另行核定，不新增 `SEMANTIC_FAULTS`。

## 基本养老保险基金投资管理办法第 29、44 条

[国务院国发〔2015〕48号（财政部刊载）](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201508/t20150824_1431696.htm)依第 72 条自 2015 年 8 月 17 日印发之日起施行。[语料](../corpus/pension_fund_investment.md)覆盖全文。[规则模型](../CnLaw/Semantics/Social/Pension/FundReserves.lean)适用于第 2 条范围内的基本养老保险基金委托投资。

| 条款 | 计提规则 | Lean 核验 |
|---|---|---|
| 第 29 条 | 投资管理机构按当期收取管理费的 20% 提取，用于弥补委托投资资产的投资损失。只输入实收管理费，不推算第 42、43 条的费率。 | `manager_rate`、`manager_zero_iff` |
| 第 44 条第 1 款 | 受托机构按年度净收益的 1% 提取，用于弥补养老基金投资亏损。判断时的准备金余额乘 20 达到或超过资产净值即可停提，继续计提仍可选。 | `accrue_always`、`stop_iff`、`denied_iff`、`first_eligible_fen`、`independent_at_threshold` |

输入以分计，限正资产净值和非负年度净收益。输出以百分之一分计，停提申请不符合条件返回 `none`，与零收益按比例计提的 `some 0` 区分。模型不处理亏损年度、入账舍入、期内跨越门槛的分段处理或第 44 条第 2 款的投资运营、记账与归属。此处仅核验规则。

## 机关事业单位职业年金办法第 4、6、7 条

国办发〔2015〕18 号于 2015 年 3 月 27 日印发，财政部于 2015 年 4 月 6 日公布。依第 16 条，自 2014 年 10 月 1 日起实施。锁定语料收录 17 条正文，生成骨架为 `CnLaw.Generated.OccupationalAnnuityMeasures`。[财政部原文](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201504/t20150406_1213145.htm) · [锁定语料](../corpus/occupational_annuity_measures.md) · [Lean 模型](../CnLaw/Semantics/Social/Pension/OccupationalAnnuity.lean) · [认领 #322](https://github.com/lean-cn-law/lean-cn-law/issues/322)

| 条款 | 核验规则 | Lean 定理 |
|---|---|---|
| 第 4 条第 1 款、第 7 条第 1 款 | 单位按工资总额缴费 8%，个人按本人缴费工资缴费 4%（由单位代扣）。单位和个人缴费基数与机关事业单位工作人员基本养老保险缴费基数一致。计入该个人账户的单位份额另按个人缴费基数乘 8%，个人缴费直接计入。 | `contribution_rates_exact`、`post_total` |
| 第 6 条第 1 款 | 个人缴费均为实账。财政全额供款单位的单位缴费先记账，非财政全额供款单位的单位缴费直接实行实账积累。 | `post_fully_fiscal`、`post_not_fully_fiscal`、`post_personal_always_cash`、`post_zero`、`post_one_fen` |
| 第 6 条第 1 款，退休前记实 | 在财政全额供款单位的退休路径上，以核实的同级财政实际拨付为依据，将尚未记实的单位余额转为实账。按日核验时，退休日前一日符合时间条件。同日凭证不能证明先于退休，不据此判断迟延或不合规。已经实账积累的部分不重复计入。 | `fund_some_iff`、`fund_none_iff`、`fund_last_day`、`fund_retirement_day`、`fund_conserves`、`fund_cannot_repeat` |

个人缴费基数为 10,000 元时，个人 400 元在两类单位都进入实账。单位计入本人账户的 800 元，在财政全额供款单位先记账、待退休前由同级财政按规定拨付记实，在非财政全额供款单位直接进入实账（`ten_thousand_yuan_postings`）。这是缴费本金算例，仅凭此例不能确定退休前实际应拨金额。

模型输入已核定的缴费基数和供款类别，以二十五分之一分保留精确结果，不推定舍入。第 6 条规定按国家统一公布的记账利率每年计息，模型不计算利息。退休前记实以外部核定的尚未记实本息余额，以及已核对归属于该个人账户的实际到账凭证为输入。未足额拨付或凭证不符时，模型不确认已全额记实，不判断部分实收如何入账、补拨程序或退休资格。第 4 条第 2 款的费率调整机制、第 6 条的利息和投资运营、第 7 条第 2 款的收益入账，以及其他记实路径、年金转移和待遇均不在模型内。本题是规则核验，不登记缺陷。

财会〔2021〕19 号自 2022 年 1 月 1 日起施行。附件第三（一）区分未记实前备查登记本息与记实时按实收金额确认缴费收入。附件明细科目 40010202、40010203 另涵盖政策调整以及退休以外的记实情形，本模型不处理这些路径。[财政部印发通知](https://kjs.mof.gov.cn/zt/zfkjzz/fylkj/202109/t20210910_3752030.htm) · [会计处理规定附件](https://kjs.mof.gov.cn/zt/zfkjzz/fylkj/202109/P020210910543309722538.pdf)

## 机关事业单位职业年金办法第 9 条第（一）项

国办发〔2015〕18 号，自 2014 年 10 月 1 日起实施。工作人员达到国家规定的退休条件并依法办理退休手续后，由本人选择按月领取职业年金待遇的方式。[财政部原文](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201504/t20150406_1213145.htm) · [锁定语料](../corpus/occupational_annuity_measures.md) · [Lean 模型](../CnLaw/Semantics/Social/Pension/OccupationalAnnuityElection.lean) · [认领 #535](https://github.com/lean-cn-law/lean-cn-law/issues/535)

| 问题 | 核验规则 | Lean 定理 |
|---|---|---|
| 能否首次选择 | 退休条件、合法手续、本人选择、既往选择状态、申请方式任一不明即待核。事实齐备时须满足前三项，并确认此前未选，才能首次选择。 | `pending_iff`、`prerequisites_unmet_iff`、`first_choice` |
| 两种方式有何区别 | 一次性购买商业养老保险产品后，依据保险契约领取待遇并享受相应继承权。另一种方式按本人退休时对应的计发月数计发月待遇，发完为止，个人账户余额可继承。 | `insurance_terms`、`account_terms` |
| 选定后能否更改 | 同一方式维持原选择。两种方式自选定起均不得改为另一种，涵盖尚未领取及按计发月数领取 3 个月后改选的情形。 | `same_method`、`change_denied_iff`、`before_first_payment`、`after_three_months` |

既往选择以已核实的本人有效选择为前提。模型不计算待遇金额，不解释保险契约，不确定继承人，不处理第（二）（三）项。本次规则核验不登记缺陷。

## 调入企业时的职业年金账户

[国办发〔2015〕18 号](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201504/t20150406_1213145.htm)于 2015 年 3 月 27 日印发，依第 16 条自 2014 年 10 月 1 日起实施。[第 8 条](../corpus/occupational_annuity_measures.md)首句说明可以随同转移，后两句明确去向。新单位已建立职业年金或企业年金制度，资金随同转移（`transfer_iff`）。升学、参军、失业期间或新单位两种制度均未实行，由原管理机构继续管理运营（`retention_iff`）。情形未查明时不作判断（`unresolved_iff`）。

[人社部规〔2017〕1 号第六部分](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202008/t20200818_1985413.html)和[人社厅发〔2017〕7 号第 5、10、11、15、17 条](https://jlsi.jl.gov.cn/zcfgjjd/qyzgylbx/201703/t20170315_7261965.html)区分账户去向与基金划转。调入已建企业年金的企业，由原参保单位或参保人员申请，涉及补记、记实的先完成相关业务，赎回资金划至企业年金受托财产托管账户。保留账户仍须按规定办理适用的补记、记实。省内机关事业单位之间流动在特定情形下只转关系、不转基金。[人社厅函〔2026〕89 号第 11、13 条](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=106448)对两种年金互转援引上述 2017 年规定，自 2027 年 1 月 1 日起实施。

[模型](../CnLaw/Semantics/Social/Pension/OccupationalAnnuityTransfer.lean)以整数分追踪已核定的全部资金（`balance_preserved`、`zero_and_one_fen`），不认定参保资格、不计算收益、不模拟实际结算。`enterprise_example` 以 8,000,000 分核验调入已建企业年金的企业及两种制度均未实行时的两种结果。[认领 #593](https://github.com/lean-cn-law/lean-cn-law/issues/593)

## 城乡养老保险制度衔接暂行办法第 5–7 条

[财政部发布的办法](https://www.mof.gov.cn/gp/xxgkml/shbzs/201403/t20140304_2512271.htm)为人社部发〔2014〕17 号，2014 年 2 月 24 日印发，第 11 条规定自 2014 年 7 月 1 日起施行。[锁定语料](../corpus/pension_system_transition.md)收录正文 11 条，生成骨架为 `CnLaw.Generated.PensionSystemTransition`，条号检查见 `pension_system_transition_numbering_ok`。语义见 [SystemTransition.lean](../CnLaw/Semantics/Social/Pension/SystemTransition.lean)。

| 条款 | 核验规则 | Lean 定理 |
|---|---|---|
| 第 5 条，居保转职保 | 居保个人账户全部储存额划转；居保缴费月不并入、不折算。 | `to_employee_keeps_months_and_transfers_balance` |
| 第 6 条，职保转居保 | 职保个人账户全部储存额划转；职保缴费月并入居保，与不重叠的居保月合计。 | `to_resident_combines_months_and_transfers_balance`、`to_resident_month_iff` |
| 第 7 条，两向相同 | 比对公历年月，重叠月只保留职保来源。对应的居保个人缴费和集体补助退还本人。 | `resident_only_iff`、`credited_nodup`、`refund_eq_annual_formula`、`no_overlap_no_refund`、`settlement_conserves` |

输入为已依法确定的转入方向、两边已核定的缴费月、清退前的个人账户储存额（分）及按年度核定的居保两项本金。人社厅发〔2014〕25 号附件 2《城乡养老保险制度衔接经办规程（试行）》第 6–8 条区分划转和由转入地清退。每年的清退额为个人缴费本金与集体补助本金（含社会资助）之和除以 12，再乘同年实际重叠月数，各年分别计算后相加。模型分别列出两项清退，不把政府缴费补贴或利息列入第 7 条的本人退款。以十二分之一分精确记账，不推定舍入、地方特殊口径或实际入账结果。[经办规程官方转载](https://www.hlj.gov.cn/hlj/c108094/201407/c00_30644466.shtml) · [人社部发〔2019〕84 号第 68 条仍指向该经办规程](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250930_4214790.html)

验收算例中，居保为 2024 年 1–6 月，职保为 3、4、9 月。职转居将职保账户的 500 元划入居保，3、4 月仅以职保来源计一次，合计 3 个职保月和 4 个居保月，共 7 个月。居转职将居保账户的 200 元划入职保，仅计 3 个职保月。年度个人缴费本金 120 元、集体补助本金 36 元，两向均清退个人缴费 20 元及集体补助 6 元，转入方清退后的账户对账值均为 674 元。两向算例由 `six_months_to_resident` 和 `six_months_to_employee` 核验。

重复月份、重复居保年度、空的居保年度记录和居保余额不足清退均返回 `none`，表示台账须复核，不是法律上的资格否决。月册有效且居保余额恰好等于清退额时可完成对账，清退后只余职保账户原有储存额（`exact_resident_balance_accepted`）。模型不核定缴费月本身、退休资格、领取地、养老金金额或第 8 条重复领取待遇的追退。此处是规则核验，不登记缺陷。

## 《公司法》股东催缴失权生命周期状态机与减资窗口挤压（`CnLaw/Semantics/CivilCommercial/Company/ForfeitureLifecycle.lean`，共 32 条公开语义定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第47条第1款、第98条第1款、第107条 | 有限责任公司 5 年历法出资截止日精确边界、股份有限公司发起人成立前全额实缴充要条件及第 51、52 条跨组织形式适用 | `CompanyForm`, `art51Art52AppliesTo`, `llcFiveYearDueDayValid`, `jscPromoterPaidUpfrontValid` | `art47_llc_due_day_none_iff`, `art47_llc_due_day_valid_iff`, `art47_llc_five_year_exact_boundary`, `art98_jsc_upfront_none_iff`, `art98_jsc_upfront_valid_iff` |
| 《公司法》第51条第1款、第52条第1–2款（联动第73、75、124、128条与《民法典》第201、203条） | 确定性催缴失权状态机、书面催缴与 ≥ 60 日宽限期、最后一日提前失权拒否、部分缴款与已实缴股权保护、失权后不可普通缴款恢复及 6 个月处置与逾期补缴互斥 | `BoardApproval`, `boardApprovalValid`, `EquityState`, `stepPay`, `art51CallRequired`, `stepSendCallNotice`, `GraceCutoff`, `stepSendForfeitureNotice`, `stepDisposeWithin6Months`, `stepTriggerOtherShareholdersLiability` | `boardApproval_multi_none_iff`, `boardApproval_multi_pass_iff`, `art52_stepPay_conserves_capital`, `art52_stepPay_full_clears_debt`, `art52_stepPay_partial_reduces_unpaid_only`, `art52_pay_after_forfeiture_none`, `art52_call_some_iff`, `art52_call_rejects_defects`, `art52_forfeiture_requires_prior_call`, `art52_forfeiture_some_iff`, `art52_forfeiture_rejects_last_day_of_grace`, `art52_forfeiture_rejects_oral_or_invalid_board`, `art52_forfeiture_preserves_paid_equity`, `art52_disposal_and_liability_exclusive`, `art52_post_forfeiture_preserves_capital`, `art52_backfill_requires_verified_noncompletion`, `disposal_capital_distinguishes_cancellation` |
| 《公司法》第52条第1–3款、第224条第2款（对照第225条第1款） | 发信生效 vs 到达起算 30 日异议起诉时间差、异议期跨过早期股权转让节点，以及第 224 条第 2 款 45 日债权人公告异议期对 6 个月处置期的全称窗口挤压与全链路具体算例 | `art52ObjectionDeadline`, `art52ObjectionFilingTimely`, `Art224ReductionSchedule`, `art224NominalScheduleValid`, `art224NominalCreditorWindowEnd`, `art224NominalCreditorWindowFits`, `art224CanApplyInDisposalWindow`, `art224CreditorProtectionEndsByDeadline` | `art52_objection_rejects_impossible_receipt`, `art52_objection_missing_receipt`, `art52_objection_timely_iff`, `art52_dispatch_vs_receipt_asymmetry`, `art52_objection_window_can_outlive_early_disposal`, `art224_fits_none_iff`, `art224_announcement_window_requires_later_day`, `art52_art224_window_squeeze_universal`, `art52_art224_max_announce_delay_squeeze`, `art52_full_lifecycle_concrete` |

适用边界：与既有 `Company/Basic.lean`（第 52 条第 2 款+第 66 条第 3 款表决权分母多解释复核及按分最大余数法补缴算法）及 `Company/Transactions.lean`（第 266 条第 2 款存量公司过渡）互不重叠；5 年及 6 个月自然历法届满日由调用方依《民法典》第 201–203 条核定后传入；会议召集通知、失权股东兼任董事回避争议、非货币出资评估交付及第 49–51 条赔偿责任另行核定，不新增 `SEMANTIC_FAULTS`。

第 51 条的催缴义务独立于第 52 条失权所需的宽限期。失权通知与股东异议分别使用核定的截止日期和时刻。处置模型接收已核实依法完成的事件，其他股东补缴须查明两种处置均未按期完成。2026 年登记材料规范适用时，公告第 45 日若恰为六个月末日，期限内已无申请日。

## 标准工时制全日制加班费与补休

《劳动法》1994 年本自 1995 年 1 月 1 日起施行。入库的是自 2018 年 12 月 29 日起生效的第二次修正本，共 107 条。第 44 条规定三类加班的最低报酬，第 51 条规定法定休假日期间依法支付工资。人社部发〔2025〕2 号自 2025 年 1 月 1 日实施，第三部分同时废止劳社部发〔2008〕3 号。二号通知的正文采用中国政府网版本，实施日期以商务部法规库登记交叉核对。 [《劳动法》语料](../corpus/labor_law.md) · [市场监管总局文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d9aa750028b14b99a776cb93726a360d.html) · [2018 年修改决定](https://www.caac.gov.cn/XXGK/XXGK/FLFG/201901/t20190110_193990.html) · [工资折算通知语料](../corpus/work_time_wage_conversion_2025.md) · [商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=101414)

| 法条或段落 | 适用规则与边界 | 机检定理 |
| --- | --- | --- |
| 《劳动法》第 44 条第（一）项 | 用人单位安排延长工作时间，最低为小时工资基数 × 加班小时 × 150%。补休不改变该最低额。 | `minimum_extended`、`comp_irrelevant_outside_rest_day` |
| 第 44 条第（二）项 | 休息日安排工作又不能安排补休，最低为小时工资基数 × 加班小时 × 200%。已安排且经核定足以替代所核算时段的补休，该时段不触发这项 200% 给付。待核定的补休不能按已安排处理。 | `minimum_rest_without_comp`、`minimum_zero_iff`、`unavailable_iff` |
| 第 44 条第（三）项、第 51 条 | 法定休假日安排工作，最低另付小时工资基数 × 加班小时 × 300%。补休不改变该最低额，也不影响第 51 条的普通工资义务。 | `minimum_holiday`、`comp_irrelevant_outside_rest_day`、`payable_positive` |
| 人社部发〔2025〕2 号第一、二部分 | 制度月工作日为 `(365 − 104 − 13) / 12 = 248 / 12`，通知列示为 20.67 天。折算日、小时工资时保留 13 天带薪法定节假日，月计薪天数为 `(365 − 104) / 12 = 21.75`，折合 174 小时。已核定的月工资基数按 174 小时折算小时工资。 | `notice_divisors` |

已核定月工资基数 17,400 元，按每日 8 小时折合 100 元/小时。用人单位安排加班 2 小时，即使另安排补休，延长工作时间仍至少应付 300 元，法定休假日仍至少应另付 600 元。休息日安排了符合要求的补休时，该项加班费为 0 元，不能安排补休时最低为 400 元。模型用整数分作输入、用正分母分数保留不足一分的结果，不预设取整规则。补休在三类情形中的差异与《工资支付暂行规定》第 13 条、人社部中国就业网的标准工时案例说明一致。 [Lean 模型与 `acceptance` 算例](../CnLaw/Semantics/Social/LaborContract/Overtime.lean) · [《工资支付暂行规定》](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020220105606656151693.pdf#page=3) · [中国就业网案例说明](https://chinajob.mohrss.gov.cn/h5/c/2021-06-21/310654.shtml)

本节只核验现行规则。模型假定全日制标准工时、用人单位安排工作、加班类别及分钟数均已查明，不认定工资基数构成、补休是否足量或及时，也不判断加班安排本身是否合法。不能仅以周末或连休日期判断其法律类别。零工资基数不予计算，正基数下零加班时长应付加班费为零。模型不覆盖特殊工时制度、普通工资、既付款追抵或个案责任，不登记缺陷或修法建议。 [议题 #334](https://github.com/lean-cn-law/lean-cn-law/issues/334)

## 劳务派遣劳动合同的书面形式与两年下限

[人社部令第 22 号](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229555505969637.pdf)于 2014 年 1 月 24 日公布，2014 年 3 月 1 日起施行。[《劳务派遣暂行规定》第 5 条](../corpus/labor_dispatch_interim_rules.md#L33)规定：“劳务派遣单位应当依法与被派遣劳动者订立2年以上的固定期限书面劳动合同。”

[《劳动合同法》第 58、59 条](../corpus/labor_contract_law.md#L325-L331)（2012 年修正，2013 年 7 月 1 日起施行）和暂行规定第 7 条第（三）、（十）项区分劳动合同期限、派遣期限和派遣协议期限。劳动合同也要载明派遣期限。仅有单位间协议时，劳动合同情况待核。第 3 条的 6 个月界限针对临时性岗位的存续时间。

[模型](../CnLaw/Semantics/Social/LaborContract/DispatchContract.lean)限于施行后新订合同的核验，适用时点和主体关系由外部查明。第 2 条范围内，第 25 条仅豁免岗位和比例限制，第 27 条已认定实为派遣的名义外包等照常检查。第 26 条所列派往境外工作或派往家庭、自然人处提供劳动的情形排除。未认定的关系待核。

已确认未订合同或未采用书面形式的，缺少书面合同。其他书面合同期限类型单列，仅说明与本条固定期限类型不符，不裁断无固定期限合同的效力。只有书面固定期限合同按约定整月数比较，1 至 23 个月不足，24 个月起满足。零值、未查明或无法精确用整月表示的期限交回复核，不取整。任务期限在所有分支均不影响结果。

## 派遣劳动者职业病诊断与鉴定

[《劳务派遣暂行规定》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20240813/t0035_1427021.html)（人社部令第 22 号，2014 年 1 月 24 日公布，3 月 1 日起施行）[第十条第二款](../corpus/labor_dispatch_interim_rules.md#L87)适用于被派遣劳动者申请职业病诊断、鉴定时。先核定时际和第 2 条主体范围。第 26 条排除将本单位劳动者派往境外工作或派往家庭、自然人处提供劳动的情形。第 27 条纳入名为承揽、外包等而实际按派遣用工的情形。第 25 条的岗位和比例豁免不免除本款义务。

[DispatchDiagnosis](../CnLaw/Semantics/Social/LaborContract/DispatchDiagnosis.lean) 在范围外或未申请时返回 `none`。申请诊断、鉴定或两者时，即使材料清单为空，也单独核验用工单位是否负责处理。逐案查明所需材料及归属，分别按项去重后输入。用工单位须如实提供职业史、职业危害接触史、工作场所职业病危害因素检测结果等所需资料，模型分列缺件与不实。劳务派遣单位须提供其他所需材料，单列缺件。三条材料归属定理对任意清单逐项给出充要条件。

`workplace_test_only` 核验四类材料均需要的情形。用工单位已办理并如实提供两份历史资料，派遣单位已交齐其他材料，仍仅列用工单位缺检测结果。本模型不判断第一款的工伤责任、诊断结论或诉讼举证责任。

## 劳务派遣 10% 上限与第 25 条豁免

《劳动合同法》2012 年修正本自 2013 年 7 月 1 日起施行。第 66 条第 3 款授权国务院劳动行政部门规定比例。《劳务派遣暂行规定》为人社部令第 22 号，2014 年 1 月 24 日公布，3 月 1 日起施行。入库正文共 29 条，以上海市人社局官方转载为来源，与税务总局法规库全文交叉核对。仅在常态比例规则经核定适用时才计算比例，经核定的第 25 条豁免单独输出。模型不计算第 28 条的过渡调整或既有协议继续履行。第 26 条所列排除情形也不作比例判定。 [第 66 条官方文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · [上海市人社局全文](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20240813/t0035_1427021.html) · [税务总局法规库](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5195227/content.html) · [语料快照](../corpus/labor_dispatch_interim_rules.md)

| 法条 | 规则及输入边界 | Lean 声明 |
|---|---|---|
| 《劳动合同法》第 66 条第 3 款、暂行规定第 4 条第 1–3 款 | 以依法可以与劳动者订立劳动合同的用人单位为核算主体。采用同一主体、同一时点、去重后的人数，分母为单位订立劳动合同人数加使用的被派遣劳动者人数。分母为正时，精确比较 `10 × 派遣人数 ≤ 用工总量`。零用工总量不计算比例。 | `Counts.workforce`、`ExactRatio`、`ordinary_within_cap_iff`、`ordinary_above_cap_iff`、`ordinary_no_workforce_iff` |
| 暂行规定第 25 条 | 明列外国企业常驻代表机构、外国金融机构驻华代表机构，以及船员用人单位以派遣形式使用国际远洋海员。豁免仅覆盖依法核定的派遣使用范围，不是比例达标或整体合法。其他情形不能仅凭条文中的“等”推定为豁免。普通与豁免派遣并存而核算口径未定时，保留待复核，不推定全单位豁免，也不自行从分子或分母扣人。 | `Article25Basis`、`Scope`、`art25_exemption`、`unconfirmed_scope_requires_review` |
| 暂行规定第 27 条 | 以承揽、外包等名义但已查明按派遣用工形式使用的人员，同时计入分子和分母。真正外包人员不计入。模型不认定外包性质，证据或人数未核定时不把未知人数当作零。 | `Counts.dispatched`、`art27_counts_both`、`genuine_outsourcing_irrelevant`、`ordinary_needs_counts` |

90 名直签加 10 名派遣为 `10/100 = 10%`，未超限。增 1 名派遣（包括另 1 名已查明实为派遣的名义外包人员）是 `11/101 > 10%`。如额外 1 人属于真正外包，仍为 `10/100`。`at_cap_then_one_more` 证明任何正用工总量恰达上限时，同一单位直签人数不变，增加 1 名按第 27 条计入的派遣人员即超限。第 25 条也涉及岗位“三性”限制，但模型仅核验比例，不判断岗位、合同、处罚或个案责任。这是现行规则核验，不新增缺陷或修法建议。 [Lean 模型](../CnLaw/Semantics/Social/LaborContract/DispatchRatio.lean) · [人社部劳动关系司答记者问](https://rst.ln.gov.cn/rst/zxzx/ldgx/2C16CCA86098493D85AE5710378542C6/index.shtml) · [议题 #304](https://github.com/lean-cn-law/lean-cn-law/issues/304)
---

## 劳务派遣退回后的按月报酬下限

[《劳务派遣暂行规定》第 12 条第 2 款](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20240813/t0035_1427021.html)（人社部令第 22 号，2014 年 1 月 24 日公布，3 月 1 日起施行）规定退回后无工作期间派遣单位按月支付报酬的下限。参见《劳动合同法》（2012 年修正）第 58 条第 2 款。先按规定第 2、25–27 条核定范围，排除第 26 条所列情形，纳入第 27 条已认定的名义外包等实际派遣。第 25 条仅放宽岗位和比例限制。第 12 条第 1 款、第 13 条涉及的退回条件与第 14–16 条涉及的合同解除、终止分别核定。

[Lean 模型](../CnLaw/Semantics/Social/LaborContract/DispatchMonthlyPay.lean)按同一劳动者每月一行录入。须确认规定适用、已退回、整月劳动合同存续且整月无工作。金额为当月适用的当地月最低工资标准与派遣单位归属该月的实付额，单位为分。条件未确认、金额缺失或标准为零时保留该月位置且不核算（`gap_none_iff`）。空表不作结论。各月差额最低为零，不受其他月份影响（`month_in_context`）。不足整月、地域选择、支付日期及补发归属另行核定。

## 跨地区劳务派遣的社会保险（第 18、19 条）

[《劳务派遣暂行规定》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20240813/t0035_1427021.html)（人社部令第 22 号，2014 年 1 月 24 日公布，3 月 1 日起施行）第五章适用于已核定的跨地区派遣。[模型](../CnLaw/Semantics/Social/LaborContract/DispatchInsurance.lean)由调用方按第 2、26、27 条核定适用范围。第 26 条排除用人单位将本单位劳动者派往境外工作或派往家庭、自然人处提供劳动的情形，名为外包等但查明实为派遣的按派遣处理。第 25 条的岗位和比例豁免不扩及本章。

以甲市派遣单位向乙市用工单位派遣为例，第 18 条要求在乙市参保，按乙市规定缴费（`region_iff`），待遇按国家规定享受。第 19 条两款区分谁办理参保手续并缴费。

| 派遣单位在乙市的分支机构 | 经办主体 | 定理 |
|---|---|---|
| 已设 | 乙市分支机构 | `local_branch_iff` |
| 未设 | 用工单位代派遣单位办理 | `host_as_agent_iff` |
| 情况待核 | 仅主体待核，参保地仍为乙市 | `handler_pending_iff` |

同地区等范围外情形（`outside_iff`）与适用前提待核（`scope_pending_iff`）均不据本章指定主体。模型不以地名差异认定跨地区，不推断费用最终负担或待遇金额。


---

## 退回后拒绝重新派遣，派遣单位能否解除劳动合同？

[《劳务派遣暂行规定》](../corpus/labor_dispatch_interim_rules.md)（[人社部令第 22 号](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229555505969637.pdf)，2014 年 1 月 24 日公布，3 月 1 日起施行）第 15 条以第 12 条退回为前提。[模型](../CnLaw/Semantics/Social/LaborContract/Redispatch.lean)限于本规定适用、劳动合同仍有效且已有重新派遣方案的情形。须先核定退回合法性（含第 13 条保护限制）、方案与劳动合同约定条件的整体比较及劳动者意思。事实未明时暂不输入。

- 不属于第 12 条规定的合法退回，或劳动者未拒绝方案，第 15 条不提供判断依据（`outside_iff`）。
- 依第 12 条合法退回且劳动者拒绝时，条件维持或提高，派遣单位依第一款可以解除（`may_iff`）。条件降低，依第二款不得据此解除（`prohibition_iff`），但劳动者提出解除的除外（`exception_iff`）。拒绝本身不等于提出解除。但书只排除该款禁止，不能据此推导派遣单位有单方解除权或合同已解除。

其他条件不变，依第 12 条合法退回后拒绝重新派遣且劳动者未提出解除，原月薪 6000 元降至 5999 元时不得据此解除，维持 6000 元或提高至 6000.01 元时可以解除。降至 5999 元且劳动者拒绝并提出解除时适用但书。`pay_boundary` 覆盖任意正整数分月薪，`acceptance` 核对上述四例。其他解除依据、第 14 条通知和第 17 条经济补偿另行判断。[议题 #676](https://github.com/lean-cn-law/lean-cn-law/issues/676)

---

## 《民法典》按份共有处分与优先购买权分层规则（`CnLaw/Semantics/CivilCommercial/Property/CoOwnershipPreemption.lean`）

语料依据：`corpus/civil_code_property.md`（第 301、305、306 条）与 `corpus/civil_code_property_interp1.md`（第 9、11、12、13 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 301 条：按份共有 2/3 精确交叉乘法边界、共同共有全体同意及零总份额防御 | `isDisposalApproved` | `art301_two_thirds_and_joint_concrete`, `art301_zero_total_share_rejected` |
| 解释第 11 条第 1–4 项：通知短于 15 日自动抬升至 15 日底线、全 `none` 兜底 180 日与四层截止日断崖 | `preemptionDeadlineDay`, `evaluatePreemption` | `interp1_art11_notice_floor_at_least_15`, `interp1_art11_all_none_fallback_180`, `interp1_art11_deadline_cliffs_concrete` |
| 解释第 9、12、13 条：继承/遗赠排除、内部转让排除、实质变更拒绝与未主张 `none` 分支 | `evaluatePreemption` | `interp1_art9_inheritance_excluded`, `interp1_art13_internal_transfer_excluded`, `interp1_art12_material_alteration_and_none_claim` |
| 第 306 条第 2 款：两名以上共有人竞合按原有份额比例分配守恒与具体算例 | `allocateCompetingPreemption` | `art306_competing_allocation_conserved`, `art306_competing_allocation_concrete` |

**建模边界：**“同等条件”综合认定（解释第 10 条）、共有人“另有约定”之合同效力、6 个月自然月日历差异（模型按 180 日计）与仅诉请撤销合同之救济限制（解释第 12 条第 2 项）由外部审查。
---

## 《民法典》不动产异议登记、预告登记与善意取得阻断（`CnLaw/Semantics/CivilCommercial/Property/RegistryProtectionBonaFide.lean`）

语料依据：`corpus/civil_code_property.md`（第 220、221、311 条）与 `corpus/civil_code_property_interp1.md`（第 4、5、14、15、20 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 220 条第 2 款：异议登记 15 日未起诉失效断崖与全称失效定理 | `isObjectionValid` | `art220_objection_15day_cliff_concrete`, `art220_no_lawsuit_after_15_days_expires` |
| 第 221 条、解释第 4–5 条：预告登记 90 日失效断崖、未经同意不生物权效力与债权消灭即时失效 | `isPreNoticeValid`, `preNoticeAllowsPropertyEffect` | `art221_prenotice_90day_cliff_concrete`, `art221_valid_prenotice_unconsented_blocks_both`, `interp1_art5_extinguished_claim_invalidates_prenotice` |
| 解释第 15、20 条：有效异议登记、查封限制与无效/被撤销合同绝对阻断善意取得 | `isImmovableTransfereeGoodFaith`, `immovableBonaFideAcquires` | `interp1_art15_valid_objection_blocks_bona_fide`, `interp1_art15_seizure_blocks_bona_fide`, `interp1_art20_invalid_contract_blocks_bona_fide` |
| `Option.none` 未登记/未具备本登记条件分支与阻断解除完整联验算例 | `isObjectionValid`, `isPreNoticeValid`, `immovableBonaFideAcquires` | `option_none_registry_branches`, `bona_fide_block_and_release_concrete` |

**建模边界：**异议登记不当赔偿与无权处分赔偿数额、“合理的价格”及受让人其他实际知情/重大过失事实认定、具备本登记条件之日判断属外部审查事项。
---

## 《民法典》动产善意取得与遗失物回复规则（`CnLaw/Semantics/CivilCommercial/Property/LostPropertyAcquisition.lean`）

语料依据：`corpus/civil_code_property.md`（第 311、312、314、317、318 条）与 `corpus/civil_code_property_interp1.md`（第 14、16、20 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 311、312 条：委托物即时善意取得 vs 遗失物 730 日回复断崖与有偿/无偿回复具体算例 | `evaluateMovableTransfer` | `art311_art312_cliff_and_reimbursement_concrete` |
| 第 312 条：2 年内回复全称保护、未知情 `none` 分支永不超期与补偿额=追偿额守恒 | `evaluateMovableTransfer` | `art312_lost_property_recoverable_within_2_years`, `art312_unknown_transferee_never_expires`, `art312_reimbursement_equals_recourse` |
| 第 311 条：欠缺善意时即便超 2 年仍不得善意取得 | `evaluateMovableTransfer` | `art311_missing_good_faith_blocks_acquisition` |
| 第 317 条：拾得人侵占失权（保管费与悬赏归零）与诚实拾得保护 | `evaluateFinderClaim` | `art317_embezzlement_forfeits_all_claims`, `art317_honest_finder_preserves_claims` |
| 第 318 条：招领公告 365 日 vs 366 日归国家断崖、未公告 `none` 分支与 1 年内全称保护 | `evaluatePublicNoticeEscheat` | `art318_one_year_escheat_cliff_concrete`, `art318_no_notice_never_escheats`, `art318_within_365_days_never_escheats` |

**建模边界：**“合理的价格”与交易习惯重大过失认定、平年 730/365 日与闰年自然日历差异、动产原有担保物权消灭例外（第 313 条）及漂流物/埋藏物特别规则（第 319 条）不在本模块内。
---

## 《民法典》流押流质清算、留置宽限期与最高额抵押确定（`CnLaw/Semantics/CivilCommercial/Property/SecurityLiquidationAndLimits.lean`）

语料依据：`corpus/civil_code_property.md`（第 401、413、419、423、428、453、455 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 401、413、428、455 条：流押/流质条款零影响不变性、多退少补双守恒与具体清算算例 | `settleWithForfeitureRule` | `art401_art428_forfeiture_clause_invariance`, `art413_art455_liquidation_double_conservation`, `art401_art413_liquidation_concrete` |
| 第 453 条：留置权 60 日宽限期断崖、未满 60 日全称禁变现与鲜活易腐豁免 | `requiredLienGraceDays`, `canRealizeLien` | `art453_lien_60day_and_perishable_cliff_concrete`, `art453_non_perishable_none_blocked_before_60`, `art453_perishable_waives_grace` |
| 第 419 条：抵押权主债权诉讼时效边界与未行使 `none` 分支 | `isMortgageProtectedByCourt` | `art419_mortgage_limitation_protection` |
| 第 423 条：最高额抵押满 2 年（730 日）确定断崖、双 `none` 未确定分支与法定事由即时确定 | `isMaxMortgageCrystallized` | `art423_max_mortgage_2year_cliff_concrete`, `art423_none_period_none_request_uncrystallized`, `art423_statutory_event_immediately_crystallizes` |

**建模边界：**履行期届满后以物抵债协议、主债权诉讼时效中止中断、2 年平年 730 日与闰年差异以及拍卖变卖程序费用由外部审查。
---

## 《民法典》用益物权期限、居住权与占有 1 年除斥期间（`CnLaw/Semantics/CivilCommercial/Property/UsufructHabitationPossession.lean`）

语料依据：`corpus/civil_code_property.md`（第 235、332、359、366–371、462 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 332、359 条：耕地/草地/林地承包年限阶梯、包含关系与住宅自动续期二分 | `isValidRuralContractTerm`, `evaluateConstructionLandRenewal` | `art332_art359_usufruct_terms_and_renewal_concrete`, `art332_rural_term_inclusion_ladder` |
| 第 368–370 条：未登记 `none` 未设立、不得转让继承绝对禁止、死亡恒消灭及期限/出租算例 | `isHabitationActive`, `habitationDispositionPermissions` | `art368_unregistered_habitation_never_active`, `art369_transfer_and_inheritance_always_prohibited`, `art370_death_always_extinguishes_habitation`, `art368_to_370_habitation_and_mortgage_priority_concrete` |
| 居住权与抵押权登记顺位：先居后抵对抗抵押、先抵后居抵押优先 | `compareHabitationAndMortgage` | `habitation_mortgage_strict_registration_order` |
| 第 462 条第 2 款 vs 第 235 条：1 年除斥期间免疫中止延长、`none` 未主张分支与第 365 vs 366 日断崖 | `isPossessionRecoveryAlive`, `isOwnerVindicationBarredByArt462` | `art462_exclusion_period_immune_to_suspension`, `art462_none_claim_not_alive`, `art462_vs_art235_one_year_cliff_concrete` |

**建模边界：**住宅续期费用减免细则、非住宅续期审批、遗嘱设立居住权（第 371 条）效力审查、平年 365 日与闰年差异及妨害排除/损害赔偿请求权不在本模块内。
---

## 《民法典》六类遗嘱形式要件与见证人资格排除（`CnLaw/Semantics/CivilCommercial/Succession/WillFormalityRequirements.lean`）

语料依据：`corpus/civil_code_succession.md`（第 1134–1140 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1140 条：无见证能力人、继承人/受遗赠人及利害关系人三类见证人排除 | `isQualifiedWitness`, `countQualifiedWitnesses` | `art1140_disqualified_witness_never_counts`, `art1139_1140_notarized_and_witness_exclusion_concrete` |
| 第 1134–1135 条：自书遗嘱三要件与年月日 `Option Nat` 完备性；代书遗嘱 2 名合格见证人门槛 | `hasCompleteYMD`, `isFormallyValidWill` | `art1134_holographic_requires_all_three_and_ymd`, `art1135_scribed_requires_two_qualified_witnesses` |
| 第 1136 条：打印遗嘱逐页签名与日期全称校验、第 2 页缺签名算例及空页拒绝 | `isValidPrintedPage`, `isFormallyValidWill` | `art1136_printed_missing_page2_signature_invalid_concrete`, `art1136_printed_any_invalid_page_invalidates_will`, `art1136_printed_empty_pages_invalid` |
| 第 1137–1139 条：录音录像姓名/肖像要件、口头遗嘱“危急消除 + 能改立”双条件失效与公证遗嘱办理 | `isFormallyValidWill` | `art1137_audiovideo_requires_identity_date_and_witnesses`, `art1138_oral_invalid_when_emergency_ended_and_capable`, `art1138_oral_survives_if_emergency_ongoing_or_incapable_concrete`, `art1139_1140_notarized_and_witness_exclusion_concrete` |

**建模边界：**遗嘱人完全民事行为能力与意思表示真实（第 1143 条）、必留份保留（第 1141 条）、数份遗嘱内容抵触以最后为准（第 1142 条）、笔迹/音视频真伪鉴定及公历日期合法性由外部审查。
---

## 《民法典》保证合同核心规则（`CnLaw/Semantics/CivilCommercial/Contracts/SuretyshipContract.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 686–690、692–697、699–702 条）与 `corpus/civil_code_security_interp.md`（第 32 条）。本专题为现行规则正面实现核验（10 条公开定理），与 `MixedJointGuarantee.lean`（以第 392 条混合共同担保为背景、以外部核定日历届满日建模第 692–694 条）互补，不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 686–687 条：无约定/约定不明默认一般保证、先诉抗辩权及四项法定除外 | `resolveGuaranteeMode`, `hasDefenseOfPriorExecution` | `art686_default_mode_is_general`, `art687_prior_execution_defense_and_exceptions_concrete` |
| 第 692 条、解释第 32 条：“直至本息还清为止”及早于/等于主债务届满日重置为 180 日与 `dueDay = none` 兜底 | `effectiveGuaranteePeriodEnd` | `interp32_until_paid_off_falls_back_180`, `art692_early_agreed_resets_to_180_and_none_due` |
| 第 693–694 条：180 日断崖、一般/连带行权方式双分支失效、诉讼时效起算及双 `none` 恒消灭 | `evaluateGuaranteePeriod` | `art692_art693_180day_cliff_and_dual_branch_concrete`, `art693_unclaimed_always_extinguishes` |
| 第 690、695、697 条：最高额限额截断、未经同意加减债分流、债务转移免责与第三人加入不受影响 | `maxAmountSuretyCap`, `evaluateMainContractChange` | `art690_max_amount_never_exceeds_cap`, `art695_unconsented_increase_capped_reduction_passes`, `art697_unconsented_transfer_released_joinder_unaffected` |
| 第 699、701、702 条：按份/连带共同保证份额、债务人放弃抗辩后保证人仍可援引与抵销/撤销扣减 | `evaluateCoSuretyAndDefenses` | `art699_701_702_defenses_and_cosurety_concrete` |

**建模边界：**6 个月按 180 日平年整日算术近似；保证合同效力（如越权担保）、宽限期合理长度（第 692 条第 3 款）、第 698 条财产举证估值及第 700 条内部追偿份额由外部审查。
---

## 《民法典》离婚冷静期全 `Option Nat` 日期状态机（`CnLaw/Semantics/CivilCommercial/Family/DivorceCoolingOff.lean`）

语料依据：`corpus/civil_code_family.md`（第 1077 条）与 `corpus/civil_code_general.md`（第 201 条第 1 款）。本专题为现行规则正面实现核验（10 条公开定理，与采用相对天数并含节假日顺延的 `DivorceRegistration.lean` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1077 条：全 `none` 未申请兜底与两段 30 日窗口严格互斥 | `evaluateDivorceCoolingOff`, `isValidUnilateralWithdrawal`, `isValidJointCertApplication` | `art1077_all_none_no_application`, `art1077_windows_strictly_disjoint` |
| 第 1077 条第 1 款、第 201 条第 1 款：受理当日（第 100 日）不计入、第 101–130 日撤回有效与第 131 日失效断崖、有效撤回阻断发证 | `isValidUnilateralWithdrawal`, `evaluateDivorceCoolingOff` | `art1077_phase1_30day_withdrawal_cliff_concrete`, `art1077_valid_withdrawal_blocks_certificate`, `art1077_late_withdrawal_ignored_under_para1` |
| 第 1077 条第 2 款：第二段 30 日（第 131–160 日 vs 第 161 日）领证断崖、未申请视为撤回、过早/逾期拒绝及双方亲自到场要件 | `isValidJointCertApplication`, `evaluateDivorceCoolingOff` | `art1077_phase2_30day_cert_cliff_concrete`, `art1077_no_joint_apply_after_60_deemed_withdrawn`, `art1077_single_party_cannot_apply_for_cert`, `art1077_early_cert_apply_during_cooling_rejected`, `art1077_late_cert_apply_after_60_rejected` |

**建模边界：**法定节假日顺延（《民法典》第 203 条，见 `DivorceRegistration.lean`）、第 1076 条书面离婚协议内容审查及第 1078 条婚姻登记机关实质审查由外部处理。
---

## 《民法典》合同解除权行使期限、通知解除与解除后果（`CnLaw/Semantics/CivilCommercial/Contracts/Termination.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 563–566 条）。本专题为现行规则正面实现核验（10 条公开定理，与 `CivilTimeLimits.lean` 条文不重叠），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 563 条：五项法定解除事由与不定期持续性合同合理期限前通知要件 | `StatutoryTerminationGround`, `hasTerminationRight` | `art563_indefinite_contract_requires_advance_notice` |
| 第 564 条：法定/约定期限、一年（365 日平年近似）与催告后合理期限双截断及 `none` 未行使兜底 | `evaluateTerminationRightPeriod` | `art564_one_year_and_demand_cliff_concrete`, `art564_unexercised_none_always_unexercised`, `art564_statutory_or_agreed_deadline_exact_cliff`, `art564_after_one_year_always_extinguished`, `art564_demand_grace_shortens_one_year` |
| 第 565 条：普通通知到达日、附宽限期通知届满日（期内履行阻断）与直接起诉/仲裁确认后副本送达日 | `terminationEffectiveDay` | `art565_notice_cure_and_litigation_concrete`, `art565_cure_performance_prevents_auto_termination` |
| 第 566 条：终止履行、恢复原状/赔偿、违约解除违约责任与主合同解除后担保人责任延续默认规则 | `evaluateTerminationConsequences` | `art566_not_terminated_yields_none`, `art566_breach_and_guarantor_default_rules` |

**建模边界：**一年按 365 日平年整日算术近似（不替代闰年/节假日顺延核算）；法定解除事由的实体认定、“合理期限”长短、解除异议确认程序与恢复原状/损失具体数额由外部裁量。
---

## 确认婚姻无效时的登记日与起诉日

[民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html)第1047条、第1051条第1、2、3项与[婚姻家庭编解释（一）](https://www.court.gov.cn/zixun/xiangqing/282071.html)第9、10条自2021年1月1日起施行。[解释（二）](https://www.court.gov.cn/zixun/xiangqing/452771.html)第1、23条自2025年2月1日起施行。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Family/MarriageInvalidity.lean)限前一日期起登记、后一日期起由婚姻当事人起诉的案件，不推断此前案件如何适用法律。

- 登记时构成重婚且双方已达龄。起诉时合法前婚已经离婚或配偶已经死亡，若被告据此抗辩后婚自该事件发生时转为有效，法院不支持该抗辩（`defense_iff`、`either_cause`）。前婚仍存续时只标记重婚持续（`continuing_iff`）。
- 仅未达婚龄。以男满22周岁、女满20周岁各自经核实的达龄日中较晚者为界。该日迟于登记日且不晚于起诉日，法院不支持确认无效请求（`claim_iff`）。起诉时仍有一人未达龄，只标记事由尚存（`age_remains_iff`）。
- `none_iff` 覆盖日期门槛、零值、时序矛盾、禁止结婚的亲属关系、多事由及无目标事由。使用已校验的日历日期，同日须另核实登记、前婚终止、起诉的先后。事实不明时不输入，前婚不存在须经确认。不处理补办登记、婚龄变通、利害关系人起诉或其他抗辩。

## 《民法典》诉讼离婚分居期间、再次起诉与离婚请求权限制（`CnLaw/Semantics/CivilCommercial/Family/DivorceLitigation.lean`）

语料依据：`corpus/civil_code_family.md`（第 1079–1082 条）。本专题为现行规则正面实现核验（10 条公开定理，与建模协议登记离婚的 `DivorceRegistration.lean`、`DivorceCoolingOff.lean` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1079 条：分居满二年（730 日近似）、判后又分居满一年（365 日近似）、宣告失踪与调解无效要件 | `hasFullTwoYearSeparation`, `hasFullOneYearPostDenialSeparation`, `shouldGrantLitigationDivorce` | `art1079_separation_2yr_and_refiling_1yr_concrete`, `art1079_declared_missing_grants_divorce`, `art1079_post_denial_one_year_grants_divorce`, `art1079_general_breakdown_requires_failed_mediation` |
| 第 1080 条：离婚登记完成或判决书/调解书生效即解除婚姻关系 | `isMarriageDissolved` | `art1080_dissolution_triggers_iff` |
| 第 1081 条：现役军人配偶离婚同意要件及军人重大过错例外 | `militarySpouseDivorceAllowed` | `art1081_military_consent_or_major_fault` |
| 第 1082 条：怀孕期间、分娩后一年（365 日近似）、终止妊娠后六个月（180 日近似）男方起诉限制、两项例外及全 `none` 兜底 | `isHusbandDivorceFilingBarred` | `art1082_bar_and_exceptions_concrete`, `art1082_wife_filing_or_court_necessity_lifts_bar`, `art1082_pregnancy_always_bars_husband_without_exception`, `art1082_all_none_not_pregnant_not_barred` |

**建模边界：**二年（730 日）、一年（365 日）、六个月（180 日）均为平年整日算术近似；感情确已破裂、军人重大过错及法院认为确有必要受理男方离婚请求均以布尔事实承载，属外部司法裁量。
---

## 《民法典》债权人撤销权成立、一年/五年期间与行使范围（`CnLaw/Semantics/CivilCommercial/Contracts/CreditorRevocation.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 538–542 条）与 `corpus/civil_code_contract_general_interp.md`（第 42、45 条）。本专题为现行规则正面实现核验（10 条公开定理，与 `CreditorSubrogation.lean` 互补并与 `CivilTimeLimits.lean` 口径一致），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 538–539 条、解释第 42 条：无偿/有偿处分要件、相对人恶意、70%/130% 精确交叉乘法与亲属/关联关系例外 | `isUnreasonablyLowPrice`, `isUnreasonablyHighPrice`, `hasSubstantiveRevocationRight` | `interp42_price_threshold_cross_mul_concrete`, `art538_gratuitous_no_counterparty_knowledge_needed`, `art539_onerous_requires_counterparty_knowledge`, `interp42_related_party_not_bound_by_70_130_threshold` |
| 第 540 条、解释第 45 条：可分标的全称以债权额为限截断、不可分标的全部撤销 | `revocableAmount` | `art540_divisible_revocable_le_claim`, `interp45_indivisible_revokes_full_act` |
| 第 541 条：一年（365 日近似）与五年（1825 日近似）双除斥期间截断及 `none` 未行使兜底 | `evaluateRevocationPeriod` | `art541_one_year_and_five_year_cliff_concrete`, `art541_five_year_absolute_cap_extinguishes`, `art541_unexercised_none_is_unexercised` |
| 第 542 条：行为被撤销后自始没有法律约束力 | `isBindingAfterRevocation` | `art542_revoked_act_void_ab_initio` |

**建模边界：**一年（365 日）与五年（1825 日）为平年整日算术近似；影响债权实现、相对人明知/应知、必要费用数额核定及诉讼管辖合并审理（解释第 44、46 条）由外部裁量。
---

## 《民法典》不安抗辩权中止履行、通知与恢复履行（`CnLaw/Semantics/CivilCommercial/Contracts/InsecurityDefense.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 527、528 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 527 条：先履行主体限定、四类法定事由与确切证据门禁、无确切证据/无事由中止违约责任 | `InsecurityGround`, `evaluateInsecurityDefense` | `art527_four_grounds_all_valid_with_evidence`, `art527_no_evidence_suspension_is_breach`, `art527_no_ground_suspension_is_breach`, `art527_not_first_performer_not_applicable` |
| 第 528 条：及时通知、提供适当担保或恢复履行能力恢复履行、宽限期届满（第 130 vs 131 日）视为表明不履行可解除及 `none` 保守兜底 | `evaluateInsecurityDefense` | `art527_528_state_machine_concrete`, `art528_must_notify_after_valid_suspension`, `art528_appropriate_security_requires_resumption`, `art528_restored_capacity_prevents_termination`, `art528_missing_grace_or_dates_never_auto_terminates`, `art528_grace_expired_without_cure_allows_termination` |

**建模边界：**确切证据证明标准、四类经营/信用恶化事实、适当担保与合理期限长短均由外部事实认定；解除生效时点与解除后果衔接第 565、566 条。
---

## 一物多卖时的交付、付款与转移登记

[最高人民法院关于审理买卖合同纠纷案件适用法律问题的解释](https://www.court.gov.cn/fabu/xiangqing/282621.html)（2020 年修正，2021 年 1 月 1 日起施行）第 6、7 条对应[语料](../corpus/sale_contract_interp.md)与 [MultipleSales](../CnLaw/Semantics/CivilCommercial/Contracts/MultipleSales.lean)。限同一出卖人将同一动产分别卖给甲乙，两合同均有效，两人均请求实际履行。后两项有一项不具备，返回范围外（`outside_iff`）。

- 第 6 条第（一）至（三）项。普通动产先受领者可请求确认所有权已经转移。两人均未受领才查谁先付款，均未付款再查哪份合同依法成立在先。后两层支持请求交付等合同义务。
- 第 7 条第（一）至（四）项。船舶、航空器、机动车等特殊动产先受领者可请求办转移登记，已交付甲又给乙登记时也支持甲请求登记到自己名下。均未受领时先办转移登记者可请求交付，均未登记才按合同成立先后支持交付和登记（`receipt_controls`、`delivery_iff`、`contract_fallback`）。
- 交付、付款及登记事实分别核定。`compareEvents` 仅在同类事件内比较序号，越小越早。并列或情况不明均待核，只有两边均未发生才查下一层（`neither_iff`、`tie_stops`、`second_order_unresolved`）。合同先后无法区分也待核。部分付款是否构成支付价款等由外部判断。仅列相应请求的支持路径，不裁断合同效力、损害赔偿或其他权利。

## 《民法典》买卖合同检验期间、质量保证期与二年通知期限（`CnLaw/Semantics/CivilCommercial/Contracts/SaleInspectionPeriod.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 620–623 条）。本专题为现行规则正面实现核验（10 条公开定理，未引用 `corpus/sale_contract_interp.md`），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 620–621 条：约定检验期怠于通知、二年上限（730 日近似）、质保期替代二年、出卖人恶意豁免与收货日 `none` 兜底 | `evaluateInspectionNotice` | `art621_two_year_and_warranty_switch_concrete`, `art621_seller_bad_faith_always_unrestricted`, `art621_missing_delivery_day_undetermined`, `art621_agreed_period_no_notice_deemed_conforming`, `art621_warranty_overrides_two_year_cap` |
| 第 622 条：约定检验期过短仅限外观瑕疵、法定最低期限底线不可缩短 | `effectivePeriodWithStatutoryFloor`, `evaluateInspectionNotice` | `art622_art623_short_period_and_receipt_concrete`, `art622_statutory_floor_never_shortened`, `art622_too_short_agreed_period_only_binds_apparent` |
| 第 623 条：未约定检验期限时签收单载明数量型号规格的推定与相反证据推翻 | `receiptPresumesApparentInspection` | `art623_contrary_evidence_rebuts_presumption`, `art623_presumption_requires_no_agreed_period_and_listed_specs` |

**建模边界：**二年按 730 日平年整日算术近似；合理期限长短、约定过短与交易习惯、出卖人明知/应知及相反证据推翻标准由外部事实认定。
---

## 《民法典》建设工程价款优先受偿权行使期限、顺位与放弃限制（`CnLaw/Semantics/CivilCommercial/Contracts/ConstructionPricePriority.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 807 条）与 `corpus/construction_contract_interp1.md`（第 35、36、37、41、42 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 807 条、解释一第 35、37 条：承包人主体资格、工程适宜折价拍卖与装饰装修工程适用 | `evaluateConstructionPriority` | `art807_unsuitable_project_denied`, `interp35_non_contractor_denied`, `interp37_decoration_suitable_supported` |
| 解释一第 36 条：优先于抵押权和其他债权顺位及工程变价款三层分配严格守恒 | `claimantRank`, `allocateConstructionProceeds` | `interp36_contractor_outranks_mortgage_and_ordinary`, `interp36_allocation_conservation_concrete`, `interp36_proceeds_conserved` |
| 解释一第 41 条：18 个月（540 日平年整日近似）法定上限与合理期限双边界及 `none` 兜底 | `effectivePriorityDeadline`, `evaluateConstructionPriority` | `interp41_18month_and_reasonable_cliff_concrete`, `interp41_effective_deadline_never_exceeds_540` |
| 解释一第 42 条：放弃/限制约定在损害建筑工人利益时不予支持 vs 未损害时阻断 | `evaluateConstructionPriority` | `interp42_waiver_harming_workers_invalid`, `interp42_waiver_not_harming_workers_denies` |

**建模边界：**十八个月按 540 日（`18 × 30` 平年整日算术近似）计；工程质量合格（解释一第 38 条）、价款排除违约金（第 40 条）、商品房消费者超级优先权竞合及损害工人利益举证由外部认定。
---

## 《民法典》机动车交通事故三层赔偿顺位与好意同乘减责（`CnLaw/Semantics/CivilCommercial/Tort/TrafficCompensationOrder.lean`）

语料依据：`corpus/civil_code_tort.md`（第 1213、1217 条）。本专题为现行规则正面实现核验（10 条公开定理，与 `TrafficVictimReservation.lean` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1213 条：交强险→商业险→侵权人三层赔偿顺位、金额守恒、限额约束、非本方责任 `none` 及无商业险（`none`）由侵权人补足 | `TierAllocation`, `allocateThreeTierCompensation` | `art1213_three_tier_boundaries_concrete`, `art1213_allocation_conserved`, `art1213_not_at_fault_returns_none`, `art1213_within_compulsory_limit_zero_commercial_and_tortfeasor`, `art1213_no_commercial_insurance_tortfeasor_pays_remainder`, `art1213_tier_caps_respected` |
| 第 1217 条：非营运无偿搭乘减责充要条件、营运车辆排除与故意/重大过失除外 | `GratuitousRideInput`, `shouldReduceGratuitousRideLiability` | `art1217_gratuitous_ride_all_branches_concrete`, `art1217_operating_vehicle_no_reduction`, `art1217_intentional_or_gross_negligence_bars_reduction`, `art1217_reduction_iff` |

**建模边界：**现行交强险责任限额未收录于 `corpus/`，作为显式参数输入；交强险三分项限额拆算、商业险免赔条款审查、好意同乘具体减责比例裁量及未投保交强险时投保义务人责任由外部处理。
## 《民法典》第1176、1198、1217条：自甘风险、安全保障义务与好意同乘（`CnLaw/Semantics/CivilCommercial/Tort/LiabilityBoundaries.lean`，第三阶段 v0.3 增量）

本专题对《民法典》第一千一百七十六条、第一千一百九十八条、第一千二百一十七条作正面核验，不新增 `SEMANTIC_FAULTS`，不主张立法缺陷，也不提出修法方案。模型使用布尔标签表示已经外部认定的事实；“相应补充责任”“减轻”的具体比例、过错与因果关系、活动是否属于“具有一定风险的文体活动”、场所性质、机动车是否营运、搭乘是否无偿等，均由外部法律适用与证据认定提供。

### 1. 第1176条：自甘风险

`selfRiskParticipantOutcome` 只在“自愿参加 + 具有一定风险的文体活动 + 因其他参加者行为受损”三项前提均成立时进入本条；其他情形返回 `otherLawApplies`。前提成立且其他参加者对损害的发生无故意、无重大过失时免责（`noLiability`）；对损害的发生有故意或重大过失时按一般侵权规则处理（`ordinaryLiability`）。

| 规则 | Lean 入口 | 定理 |
|---|---|---|
| 免责完整条件 | `selfRiskParticipantOutcome` | `selfRisk_noLiability_iff` |
| 故意/重大过失阻断免责 | 同上 | `selfRisk_exception_blocks_exemption` |
| 组织者另依第1198—1201条 | `organizerRoute` | `organizerRoute_iff` |

### 2. 第1198条：安全保障义务

`safetyObligationOutcome` 区分：未覆盖主体/场所时交回其他规则（`otherLawApplies`）；第三人行为造成损害且未尽到安全保障义务时承担补充责任（`supplementaryLiability`）；无第三人行为且未尽到义务时承担直接责任（`ordinaryLiability`）；已尽义务时不承担本条责任（`noLiability`）。`recourseAgainstThirdParty` 仅在补充责任时允许向第三人追偿。

| 规则 | Lean 入口 | 定理 |
|---|---|---|
| 直接责任条件 | `safetyObligationOutcome` | `safety_direct_iff` |
| 补充责任条件 | 同上 | `safety_supplementary_iff` |
| 已尽义务不承担本条责任 | 同上 | `safety_no_liability_iff` |
| 第三人原因不产生直接责任 | 同上 | `third_party_never_direct` |
| 补充责任后的追偿 | `recourseAgainstThirdParty` | `recourse_iff` |

### 3. 第1217条：好意同乘

`goodSamaritanRideOutcome` 要求非营运机动车、交通事故、无偿搭乘、属于机动车一方责任四项前提均成立；前提成立且无故意/重大过失时减轻责任（`reducedLiability`），有故意/重大过失时不减轻（`ordinaryLiability`），前提不成立时本条不适用（`otherLawApplies`）。该条只规定“减轻”，不规定免责，`ride_never_exempts` 证明本条任何输入都不会产生 `noLiability`。

| 规则 | Lean 入口 | 定理 |
|---|---|---|
| 减责完整条件 | `goodSamaritanRideOutcome` | `ride_reduced_iff` |
| 故意/重大过失阻断减责 | 同上 | `ride_exception_blocks_reduction` |
| 本条不免责 | 同上 | `ride_never_exempts` |

### 4. 跨条边界

`fault_blocks_self_risk_and_ride_leniency` 证明：故意或重大过失同时阻断第1176条免责与第1217条减责。第1176条第2款的组织者责任、第1198条的场所/活动安全保障义务与第1217条的好意同乘是三条独立入口，不能互相替代；组织者是否承担责任仍须另依第1198—1201条判断。

本专题不判断活动风险程度、故意/重大过失、因果关系、场所性质、营运/无偿属性及“相应”“减轻”的具体幅度；上述事实与裁量均由外部认定。原文以2020年5月28日通过、2021年1月1日起施行的《民法典》公布本为准，见[侵权责任编语料](../corpus/civil_code_tort.md)。
## 企业破产中的债务抵销

按 2006 年《企业破产法》第 40 条，核对受理前是否负有债务、受理后是否取得他人债权，以及明知后负债、取债的两种情形。法定原因和破产申请一年前的原因分别检验；日期按公历，恰在周年界线的法律判断留作已核实输入。解释（二）第 41 条限定管理人主动抵销，第 42 条区分约定期限和收到通知起三个月。2025 年 1 月 31 日收到通知，未顺延时三个月对应 4 月 30 日。管理人起诉后的实体结果由法院决定，驳回抵销无效请求时效力回到通知到达日。第 43 条列出的未届期和标的不同，与第 46 条股东欠缴、抽逃出资等异议有不同后果。受理前已实际清偿的撤销及第 45 条特定优先权需依各自规则另查。 明知指在负债或取债时已知债务人不能清偿到期债务或已有破产申请。对债权人主张核验通知效力。管理人主动抵销须使债务人财产受益；受益已证时进入独立程序，后续效力另行认定。 [企业破产法](../corpus/enterprise_bankruptcy_law.md) · [破产法解释（二）](../corpus/bankruptcy_interp2.md) · [模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Setoff.lean)
## 预付式消费解约时，已用金额如何扣，差额能否追收？

[最高人民法院关于审理预付式消费民事纠纷案件适用法律若干问题的解释](https://www.court.gov.cn/zixun/xiangqing/459321.html)（法释〔2025〕4号，2025年5月1日起施行）第15条第1款、第18—20条。按第1、26条，`CnLaw.Semantics.PrepaidSettlement` 只讨论生活消费中预付后多次或持续履行的单用途交易。假定合同已解除、退款原因已查明，按量计价。一次性履行、多用途卡、赠送实物或服务（第21条）、不限次数服务（第22条）和叠加优惠不进入模型。解除权、七日无理由退款、利息和损失另论。

- **本金**。实付 P，已履行部分原价 X。非因消费者原因，直接折扣按折后总价 D 扣款，赠额 G 按 X × P / (P + G) 扣款。因消费者原因按原价；仅当消费者主张原价明显不合理且经营者不能提供打折前价格交易记录时，法院可选订约时履行地同类商品或服务的市场价，仍可按原价。两种原因下更有利的折价约定均优先。`agreement_refund` 证明应退本金取适用基准和约定各自算得的非负余额中较大者。输入为整数分，余额以分子和正分母表示，不预设取整。
- **原价差额请求**。假定经营者请求补付原价超出本金部分。`discount_denial`、`credit_denial` 证明第20条不予支持的区间分别为 D ≤ P < X 和 P < X ≤ P + G，与退款计价选择无关。恰好用尽含赠额度时，默认优惠计价退零，追收 G 仍不获支持（`credit_endpoint`）。区间外本条不作判断。
- **算例**。付800元赠200元，已用原价900元，无较优约定。店方原因扣720元，退80元；消费者原因按原价退0元。两种情况下请求另付100元均不获支持。此为规则核验，不作漏洞认定。

## 预付式消费的七日本金请求

[《最高人民法院关于审理预付式消费民事纠纷案件适用法律若干问题的解释》](https://www.court.gov.cn/zixun/xiangqing/459321.html)（法释〔2025〕4号，2024年11月18日通过，依第27条自2025年5月1日起施行）第1、26条限定范围。模型仅处理该版本适用、经营者收款后多次或持续兑付商品或提供服务的生活消费纠纷，排除一次性交付和多用途预付卡。

- 第14条第1款第1、2项。按事件顺序分别记录从本经营者、其他经营者首次取得相同商品或服务的时点。订约时已经取得即触发例外。同日也要区分先后。相同性、事件顺序与适用版本须事先查明，空记录表示确认未取得。交换来源不改变结果（`swap_sources`）。
- 依[民法典](https://wb.flk.npc.gov.cn/flfg/PDF/bd53dd912c1048f2aecbaa229238334b.pdf)（2021年1月1日起施行）第201、203、204条的一般算法，付款次日计第一日，付款后当天也可请求。以日序输入已核实的休假日顺延结果和末日是否赶上截止时间（有业务时间时看停止业务活动时间）。请求早于付款或法定末日早于付款日加七，返回日期无效。同日须已付款。
- 第14条第2款。仅模拟经确认更有利、从付款起无条件退款的约定。约定覆盖请求时优先适用，未覆盖时仍检查法定依据。约定末日及截止情况单独输入。

[PrepaidRefundEligibility.lean](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/PrepaidRefundEligibility.lean) 的 `statutory_iff` 给出无优待约定时支持请求的充要条件。只判断本条本金请求依据，不计算已消费部分的结算、利息或其他请求权。

---

## 网购无理由退货的商品、通知和退款

对生活消费的网购商品，《消费者权益保护法》第 25 条、暂行办法第 6–11、13、17、18、20 条和网络消费解释（一）第 2、3 条分别核验退货范围和两个期限。法定除外的商品仍可有商家自愿退货承诺。依性质排除退货的第 7 条商品须在该次购买中显著确认。必要拆封且商品完好可退，价值贬损程度有争议时待查。签收次日为第一日，发出通知和寄件分别记时。以连续日序号计，第 100 日签收、第 107 日通知，第 111 日商家收到完好退件，两个动作均核实在适用截止时刻以内，未顺延时第 118 日退回实际支付的 88 元仍在期限内。普通退回运费由消费者承担，另有约定从其约定。示例限单件现金实付；组合优惠、积分及原包邮条件另查。 办法第 11 条要求商家及时提供真实、准确的退货信息；消费者获得该信息后应及时退回商品。程序分别核对通知、寄件、商家签收的先后，“及时”仍须结合事实判断。 [消费者权益保护法](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_615af9ed6bcd4974bf853dd2e02bc663.html) · [市场监管总局规章定本](https://sjfg.samr.gov.cn/law/file/pdf/3235243/1663578568290.pdf) · [网络消费解释（一）](../corpus/online_consumer_interp1.md) · [模型](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/OnlineReturns.lean)

自 2024 年 7 月 1 日起施行的《消费者权益保护法实施条例》第 19 条要求显著标注并提示确认。第 25 条列举的四类法定除外分别核验。经营者援引商品性质例外时，须能证明消费者在本次购买中主动确认，默认勾选或通用条款均不能据此拒绝退货。对通知和退款，分别采用各自依法顺延后的末日及适用截止时刻。例中若两项期限分别顺延至第 109 和 120 日，且均核实 18 时截止，则恰在 18 时仍及时，18 时 01 分已迟，末日动作时刻缺证则待查。[国务院令第 778 号第 19 条](https://app.www.gov.cn/govdata/gov/202403/19/513111/article.html) · [《民法典》第 201、203 条](../corpus/civil_code_general.md)
## 建工解释（二）第10、23条：固定总价合同解除后的比例结算

| 条款 | 核验规则 | Lean 定义与定理 |
|---|---|---|
| 第23条第1、2款 | 自2026年6月30日起，对新受理的一审建设工程施工合同纠纷案件适用本解释。输入为已核实的一审受理日。 | `constructionIIArt23`、`art10_before_effective`、`art10_missing_first_instance` |
| 第10条 | 固定总价合同已解除、已施工部分质量合格。当事人已有适用于该部分价款的约定（含补充协议），或者就该价款协商一致，分别标记。经查明既无约定、也不能协商一致的，由法院决定是否采用比例法。 | `art10`、`art10_substantive_barriers`、`art10_agreement_controls`、`art10_court_choice_required` |
| 第10条比例计算 | 法院选用比例法后，录入已查明的合同固定总价和可比参考价。参照依据取合同订立时适用的工程所在地建设行政主管部门发布的计价标准、方法或工程建设领域相关规范。 | `art10_pricing_path`、`art10_pricing_evidence`、`art10_invalid_ratio_iff`、`priceByRatio_bounds`、`priceByRatio_boundary`、`priceByRatio_invalid_iff` |

价款按「合同固定总价 × 已施工部分参考价 ÷ 全部工程参考价」计算为以分为单位的精确有理数，供后续结算使用。分母为零或已施工部分参考价超过全部参考价时，比例输入无效。参考总价固定时，已施工部分参考价增加、或合同固定总价增加，结果均不减。固定合同总价和已施工部分参考价时，参考总价增加，结果不增。质量、约定的效力和适用范围、计价口径及法院选择均由案件事实给出。 [条文原文](../corpus/construction_contract_interp2.md) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Contracts/ConstructionTerminationPrice.lean)
## 不当得利返还与利益已经不存在

模型以《民法典》第 985 条的一般要件已经核定、三项例外均不适用为前提。依第 986 条，得利人不知道且不应当知道缺乏法律依据，且已取得的利益全部不存在时，免除返还义务。依第 987 条，得利人知道或应当知道时，受损失人可以请求返还利益并依法赔偿损失。模型分别输出返还和第 987 条赔偿的请求依据，利益是否确已不存在、返还方式及可赔损失由外部核定。[《民法典》第 985–987 条](https://www.court.gov.cn/zixun/xiangqing/233181.html)

`exhausted_benefit_boundary` 固定利益全部不存在这一事实，仅改变知情认定，分别得出免除返还，以及具备第 987 条返还和损失赔偿的请求依据。`existing_benefit_pending_knowledge` 核验利益仍存且知情事实待查时，返还依据成立，损失赔偿路径仍待核验。全称定理覆盖这两项判断的已确认、已排除和待核状态。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Contracts/UnjustEnrichment.lean) · [认领 #387](https://github.com/lean-cn-law/lean-cn-law/issues/387)
### 居民企业所得税年度汇算

依据[国家税务总局公告2025年第1号](https://12366.chinatax.gov.cn/bzds/common/common01.html)采用的 A100000 行次与相关附表。具体政策依据、表式版本和适用限制见[年度汇算验收](topics/economic/domestic-annual-tax-acceptance.md)；下列形式化均位于 `CnLaw.Semantics.DomesticAnnualTaxPipeline`。

| 申报位置 | 本模型核验内容 | Lean 声明 |
| --- | --- | --- |
| A105000 及相关附表 → A100000 第20、21、24行 | 核验调增、调减至调整后所得的衔接；视同销售收入与成本分别列示 | `tax_base_reconciles`、`deemed_sales_rows_separate` |
| A100000 第24、25行 | 项目全免扣除受调整后正所得限制；正常亏损不因第25行为零而被拒绝 | `full_exemption_limit_iff`、`ordinary_losses_not_rejected` |
| A106000 → A100000 第26行及年度结转 | 按模型适用窗口连接期初、本年扣减和下一年度，含端到端亏损算例 | `balances_and_next_year`、`acceptance_loss_from_one_year_to_next` |
| A100000 年度结算 | 对补税、零额、退税分支提供可运行的验收例；未建模事项不据此推断 | `acceptance_pay_zero_refund` |

A100000 第27行（A107030 已核实的当年抵扣额）须不超过第24行减第25、26行后的非负余额；超限返回错误，不截为零，不建模投资资格或投资抵扣结转。[税务总局 2025 年第 1 号公告附件](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5237968/content.html)
### 普通内销的价税拆分：增值税法第 7、16、17 条

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 7、16、17 条及[实施条例](https://szs.mof.gov.cn/zhengcefabu/202512/t20251230_3980881.htm)第 16 条。只核验境内普通交易、已确定的 6%、9%、13% 税率、人民币整数分及已确定的含税或不含税口径。含税收入与不含税销售额、销项税额守恒；整分拆分存在时唯一，不存在时不舍入。税率、合同口径和计税销售额组成的事实认定由外部核实；不处理差额扣除、外币、红字、混合税率或直接填主表。[Lean](../CnLaw/Semantics/Economic/Taxation/VatGrossNet.lean)
### 增值税法第 11 条、第 14 条第 2 款：简易计税法定基准

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)于 2026 年 1 月 1 日施行。模型对已经核定适用简易方法、非负人民币不含税销售额，复算 3% 的法定基准；精确单位为百分之一分，整分入口不舍入。不从第 9 条的小规模身份自动推出适用简易计税，也不计算第 23 条起征点、免税、[2026 年第 10 号公告](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5247434/content.html)的限期减按征收，或实际预缴及应缴金额。不处理含税换算、负数调整和申报表栏次。[Lean](../CnLaw/Semantics/Economic/Taxation/VatSimplifiedBaseline.lean) · `wholeFen_iff`、`noWholeFen_iff`、`baseline_add`
### 普通内销货物的纳税义务日期：增值税法第 28 条第 1 款第 1 项

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 28 条第 1 款第 1 项、[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第 39 条。仅处理已核实不适用特殊规则的一笔普通境内货物交易、全额口径。收款只接受交易过程中或完成后的合格全额实收；索款凭据日期取书面合同确定的付款日期，在核实无书面合同或合同未确定付款日期时取货物发出日。合格发票先于普通触发日时取开票日，同日为同一日期。证据不完整和未核实不存在的记录不作为缺省；排除交易前收款、分期、特殊预收、视同交易、进口、扣缴与更正。不计算申报期或期限。[Lean](../CnLaw/Semantics/Economic/Taxation/VatGoodsTaxPoint.lean)
### 小规模月度起征点与减按征收：增值税法第 23 条

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 23 条、[财政部和税务总局公告 2026 年第 10 号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5247434/content.html)第一条和第三条第（三）项第 6 点、[税务总局公告 2026 年第 4 号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5247426/content.html)第一、四条。本模型要求 2026–2027 年同一个已核定为小规模且适用简易计税的纳税人的完整月份，只含符合减按条件的普通境内货物销售，无其他政策或调整，未全部或部分放弃这两项优惠。不含税月销售额不足 10 万元免税，达到则按符合条件的全额乘 1%。结果不自行舍入。季度、按次、不动产及土地使用权、预缴和其他情形不纳入；不替代资格或申报核定。[Lean](../CnLaw/Semantics/Economic/Taxation/VatMonthlySmallPolicy.lean)
## 增值税：货物、不动产与自然资源的境内连接点

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 4 条第（一）、（二）项及第 38 条（2026 年 1 月 1 日施行）。适用年度、交易分类及各地点的境内外属性由外部核定。销售货物看起运地或所在地，任一在境内即满足；确认无运输时只看所在地。销售或租赁不动产、转让自然资源使用权只看相应不动产或自然资源所在地，不以销售方住所替代。证据不足且无法判定时返回未决；同一地点证据冲突、未拆分的多地交易、分类不明、年度缺失或早于施行年则拒绝输入。这是模型的证据处理约定，不是法定举证规则。不处理第（三）、（四）项、进口或最终纳税义务。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatLocationNexus.lean)
## 增值税法第 5 条：视同应税交易的三项核验

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 3、5、38 条（2026 年 1 月 1 日起施行），主体和标的分类参照[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第 2、3 条对法第 3 条的说明，由外部核实。第（一）项限单位或个体工商户将自产或委托加工货物用于集体福利或个人消费；第（二）项对这两类主体无偿转让货物不再限制货物来源；第（三）项覆盖单位和个人（含个体工商户）无偿转让无形资产、不动产或金融商品。

一次只核验一组已确认事实。用途和转让可分别核验，不能据此重复计税。日期无效、早于施行日或关键事实未明时返回 `none`；混合事项、特殊资产重组等不支持的情形应传入 `none`。不认定境内联系、优惠、进项抵扣、计价、纳税时点或税额。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatDeemedTransaction.lean)

## 增值税月季归期及申报基准

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 30 条第 1、2、4 款及第 38 条和[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第 43 条，仅接收 2026 年及以后已确定的境内纳税义务发生日、已由主管税务机关核定且适用的完整公历月或季。输出期间首尾及期满后第十五日的未顺延基准；不核定周期，不从发票等事实推断义务日，不处理海关、按次、十日或十五日周期、特殊过渡期间、节假日顺延及实际申报截止。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatFilingBaseline.lean)

## 事业单位处分跨年的考核与参评

[《事业单位工作人员处分规定》](https://zsgx.mohrss.gov.cn/zsgx/htmlDocument/2024-01-10/detail_49961.html)（人社部发〔2023〕58号，2023 年 11 月 6 日印发，第 45 条规定自发布之日起施行）第 2、4 至 7、43 条。[Lean 模型](../CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/SingleDiscipline.lean) · [#798](https://github.com/lean-cn-law/lean-cn-law/issues/798)

限已确认适用本版的单项处分。任免机关、事业单位对从事管理的人员给予处分，实体规则转查《公职人员政务处分法》第二、三章，程序、申诉等仍适用本规定。以实际职责判断，不能仅凭专业技术岗位排除管理身份。开除自决定生效日起终止人事关系，模型只返回终止日（`management_route`、`dismissal_ends`）。

| 处分 | 第 5 条期间 | 第 6 条第 1 款年度考核 | 第 7 条期间内限制 |
|---|---|---|---|
| 警告 | 6 个月 | 决定当年参加，不能评优秀 | 本条不禁止 |
| 记过 | 12 个月 | 决定当年参加，只写评语，不定档 | 两类均禁止 |
| 降低岗位等级 | 24 个月 | 决定当年及次年参加，只写评语，不定档 | 两类均禁止 |

两类指专业技术职称评审和工勤技能人员职业技能等级认定。第 43 条使记过本身也在限制内（`term_lengths`、`warning_effect`、`comments_only_iff`、`barred_iff`）。决定作出当日生效并起算。对后两种处分，决定前不触发，当日即禁止。此后须核实期外首日，该日前禁止，该日起本条不再禁止。日期缺失或不晚于决定日则待核（`decision_day`、`pending_iff`）。`anniversary` 按公历加月，无对应日取月末，仅供参考。算例假定对应日已核实为期外首日。

`next_year_demerit` 与 `december_example` 区分考核所属年度和实际参评日。未触发限制不保证定档或参评资格。另查[《事业单位工作人员考核规定》第 41 至 43 条](https://chinajob.mohrss.gov.cn/h5/c/2023-03-01/370681.shtml)的缺勤、未结案等情形及[《职称评审管理暂行规定》第 13 条](https://rbj.jiyuan.gov.cn/14194/14381/14392/t823625.html)的申报条件。不推断聘用、薪酬、处分合并、解除、行业细则或旧案过渡（第 6 条后两款、第 8、32、40 至 42 条），不扩展至机关工勤人员的参照适用。本项为规则核验。

## 经济性裁员的人数门槛与程序

本模型只核验《劳动合同法》2012 年修正本（2013 年 7 月 1 日起施行）第 41 条第 1 款。模型固定仓内现有语料的第 41 条第 1 款及第（一）至（四）项位置，不从案情推定法定事由。确认任一项时，须先核实该项全部事实。例如，第（三）项还要求变更劳动合同后仍需裁减人员。已核实四项均不成立与尚未核实分别处理。[仓内语料](../corpus/labor_contract_law.md) · [市场监管总局文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · [商务部法规库版本信息](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=4545)

| 核验项 | 输入与判定 | Lean 定理 |
|---|---|---|
| 人数门槛 | 以已核定的同一企业职工总数 `total` 和拟裁人数 `planned` 为输入。拟裁至少 20 人，或拟裁不足 20 人且 `10 * planned ≥ total`，即达到门槛。总数为零、拟裁人数超过总数或任一人数未核实，返回待核。正总数下拟裁 0 人不达门槛。 | `threshold_pending_iff`、`threshold_met_iff`、`threshold_below_iff`、`count_boundaries`、`exact_tenth_boundary` |
| 触发与程序 | 人数达标且至少一项法定事由已确认时，核验是否在拟裁减前至少 30 日向工会或者全体职工说明情况，随后听取工会或者职工的意见，并在听取意见后、裁减前向劳动行政部门报告裁减人员方案。报告不等于请求批准。必要事实未核实，返回待核。 | `procedure_required_iff`、`procedure_pending_iff`、`procedure_met_iff`、`procedure_unmet_iff`、`disclosure_day_boundary` |

验收例均假设法定事由已经确认。180 人企业拟裁 17 人不达门槛，拟裁 18 人恰达 10%，触发程序核验。201 人企业拟裁 19 人不达门槛，拟裁 20 人虽不足 10%，仍因达到绝对人数门槛而触发。其余程序条件均已满足时，提前 29 日说明不满足该款的时间条件，恰满 30 日满足。

模型不确定人数统计口径、统计时点或期间起算事实。不达人数门槛不意味着可以直接单方解除劳动合同。即使本款程序核验通过，优先留用、再招用义务、第 42 条的解除限制、第 43 条的工会通知及经济补偿等仍须另查。劳部发〔1994〕447 号《企业经济性裁减人员规定》第 4 条可交叉核对程序顺序，其方案材料、当地经办要求及其他规则不纳入本次判定。这是规则核验，不登记缺陷。[人社部第 4 条文本](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229611872422552.pdf) · [Lean 模块](../CnLaw/Semantics/Social/LaborContract/EconomicLayoff.lean) · [认领 #326](https://github.com/lean-cn-law/lean-cn-law/issues/326)

## 专项培训服务期违约金的剩余分摊上限

核验企业为劳动者支付专项培训费用并进行专业技术培训后的约定服务期。采用《劳动合同法》2012 年修正本（修正决定自 2013 年 7 月 1 日起施行）及国务院令第 535 号《劳动合同法实施条例》（2008 年 9 月 18 日公布并施行）。不改语料，不认定个案时际适用、证据真实性或协议效力。[仓内劳动合同法](../corpus/labor_contract_law.md) · [官方修正本](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193025/content.html) · [仓内实施条例](../corpus/labor_contract_law_impl.md) · [国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=284) · [Lean 模块](../CnLaw/Semantics/Social/LaborContract/TrainingServicePeriod.lean) · [认领 #340](https://github.com/lean-cn-law/lean-cn-law/issues/340)

| 条款 | 核验规则 | Lean 接口与证明 |
|---|---|---|
| 《劳动合同法》第 22 条第 1 款、《实施条例》第 16 条 | 只纳入同一劳动者、同一培训中经核定由企业支付的有凭证培训费、培训期间差旅费及因培训产生并用于该劳动者的其他直接费用，去重后求和。未核定的费用不当作零。 | `Scope`、`Fees.qualifiedFen`、`scope_gates`、`stipulated_needs_fees_and_allocation` |
| 《实施条例》第 26 条第 1 款 | 劳动者依据《劳动合同法》第 38 条解除，不属于违反服务期约定，不得要求该项违约金。用人单位非因劳动者过错解除也不据此计算违约金。 | `Departure`、`departure_gates` |
| 《实施条例》第 26 条第 2 款第（1）至（5）项 | 用人单位因解除主张本项违约金，须核定解除合法且基于所列事由之一：严重违纪；严重失职或营私舞弊并造成重大损害；双重劳动关系严重影响完成本单位工作任务或经单位提出仍拒不改正；劳动者以欺诈、胁迫或乘人之危导致用人单位背离真实意思订立或变更合同；劳动者被依法追究刑事责任。第 39 条第（一）项试用期不符合录用条件不在五项中，不自动进入计算。其他事由（含协商解除）或有争议的分类待核。 | `Art26Ground.provision`、`provisions_pinned`、`employer_art26_same_caps` |
| 《劳动合同法》第 22 条第 2 款 | 约定额不得超过合格培训费用，此项不以是否离职、履行时长或分摊口径为前提。已核定劳动者违反服务期约定，或属于上述五项依法解除之一，才进入请求金额核验。可请求的金额还不得超过约定额和未履行部分应分摊费用。约定额超过合格费用时单独标记，输出的数值仍只表示算术上界，不确认超限条款全部或部分有效。已查明没有约定违约金时，不支持本项请求。 | `checkAgreement`、`agreement_checks_iff`、`assess`、`trigger_needs_agreement`、`trigger_without_agreed_penalty`、`assessed_bounds`、`assessed_claim_iff` |

仅在均匀分摊口径已经核定时计算。以同一单位计量服务期总量与已履行量，后者超过前者或总量为零时待核。设合格培训费为 `F`（分）、约定额为 `A`（分）、总期为 `T`、已履行为 `S`，则整数分的最大请求上界为 `min(A, ⌊F × (T − S) / T⌋)`。乘法后才除，等价于精确比较 `请求额 × T ≤ F × (T − S)`，不把向下取整主张为法律规定的结算规则。完全未履行时剩余费用为全额，履行完毕时为零，不足一分时没有正的整数分可请求。缺少约定额、费用、时长或核定分摊口径时待核，已查明存在阻却事由的无需等待金额证据。[定理与回归算例](../CnLaw/Semantics/Social/LaborContract/TrainingServicePeriod.lean)

以合格培训费 24,000 元、服务期 36 个月、已履行 18 个月为例。确认均匀分摊且具备计算违约金的事由时，约定 20,000 元对应上限 12,000 元，约定 10,000 元对应上限 10,000 元。约定 25,000 元另会被标记为超过合格培训费，不能从数值上界反推协议效力。第 22 条第 3 款的正常工资调整、实施条例第 17 条关于合同期满后续延的规则不在计算范围。

法源交叉核对至 2026 年 12 月 11 日。最高法劳动争议解释（二）（法释〔2025〕12 号，2025 年 9 月 1 日起施行）第 12 条处理约定服务期限并提供特殊待遇时的损失赔偿，不是本条培训违约金公式。法释〔2026〕14 号（2026 年 7 月 30 日起施行）第 1、2 条处理事业单位工作人员脱产参加全日制学历教育，不能套用本模型。此为现行规则核验，不登记缺陷或修法建议。[最高法解释（二）](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [最高法事业单位学历教育批复](https://www.court.gov.cn/fabu/xiangqing/507301.html)

---

## 《劳动合同法实施条例》第 14 条：异地用工的月最低工资标准

本节补齐第八节所列的第 14 条地区标准选择缺口，限于全日制月最低工资，不改动试用期或非全日制工资模型。复用[既有语料](../corpus/labor_contract_law_impl.md#L41)，对应国务院令第 535 号（2008 年 9 月 18 日公布并施行）。《最低工资规定》第 5 条区分全日制月标准与非全日制小时标准，第 7 条允许同一省级行政区域内的不同地区采用不同标准。模型不查询地方标准、不核算实际应付工资，也不处理第 14 条所列其他事项。[国家行政法规库第 14 条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=284) · [《最低工资规定》第 5、7 条](https://fgw.sh.gov.cn/ys-laogong-1.5.2.2-h5/20240125/aec0ebbdd6ac4528a636db6eb39aabfb.html)

[`CrossLocalMinimumWage`](../CnLaw/Semantics/Social/LaborContract/CrossLocalMinimumWage.lean) 的 `article14` 指向既有骨架。调用方须先确认适用第 14 条；本模型不处理《劳动合同法》第 61 条跨地区劳务派遣的特别规则。将已核实的两地关系、标准和约定事实传给 `selectMonthlyMinimum`，未知项用 `none`，约定待核不等于已确认无约定。输入标准为同一适用期间的整数分/月，输出同时给出所选地区和金额。双方明确约定按注册地规定执行，且注册地标准严格高于履行地，才选择注册地。约定内容、成立与效力由外部核实，模型不额外要求书面形式。[《劳动合同法》第 61 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)

| 核验情形 | 证明定理 |
|---|---|
| 注册地标准严格较高且有上述约定，才选择注册地 | `registration_iff` |
| 已核实没有上述约定，或者已核实注册地标准不高于履行地，则选择履行地（即使另一事实缺失） | `performance_iff` |
| 履行地标准未知、两地关系待核，或决定例外的必要事实缺失，都不返回金额。已确认两地相同则不属本模块；零金额输入无效。此三类情形均返回 `none` | `pending_iff`、`zero_rates_pending` |
| 两地同额仍选履行地；注册地仅高一分时，有上述约定才适用注册地，约定待核时不选 | `one_fen_boundary` |

假设履行地标准为 2,500 元/月、注册地为 2,800 元/月，确认没有上述约定时选 2,500 元，有上述约定时选 2,800 元。注册地若为 2,400 元/月，即使有约定仍选 2,500 元。这些金额仅为算例。本节核验现行规则，不报告新缺陷或提出修法。

## 多重劳动关系下的工伤保险责任单位

[《最高人民法院关于审理工伤保险行政案件若干问题的规定》](https://www.court.gov.cn/fabu/xiangqing/6775.html)（法释〔2014〕9号，2014 年 9 月 1 日起施行）第 3 条第 1 款第（一）项。[在库语料](../corpus/work_injury_admin_interp.md) · [Lean 模块](../CnLaw/Semantics/Social/WorkInjury/MultipleEmployers.lean) 中的 `source_exists` 核验第 3 条路径 `[1, 1]`。

- `responsible_iff` 刻画社会保险行政部门认定哪家单位承担工伤保险责任时法院应予支持。工伤事故已确认，事故时职工实际为乙工作，且与乙和至少一家其他单位同时存在已确认的劳动关系，才返回乙。单位编号仅表示身份。
- `only_assigned_employer` 证明即使还有其他单位，也只返回乙，排除甲和共同归责。
- `pending_iff` 覆盖全部待核情形。重复记录不能凑足两家。工伤事故未获确认、关系证据不足、未执行任何单位任务、履职对象不唯一或不在已确认名单内，均返回 `none`。这仅表示本项无法选定单位。事实由外部查明，模型不处理第（二）至（五）项、追偿或待遇支付。

## 工伤认定申请期限与重叠耽误时间

《工伤保险条例》2010 年修订本自 2011 年 1 月 1 日起施行。第 17 条完整节录入库，模型只核验前两款。最高法工伤保险行政案件规定（法释〔2014〕9 号）自 2014 年 9 月 1 日起施行，第 7 条复用既有语料。模型不判断历史案件的时际适用。[条例第 17 条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610) · [第 586 号国务院令](https://www.moj.gov.cn/pub/sfbgw/zcjd/201012/t20101224_389943.html) · [最高法规定第 7 条](https://www.court.gov.cn/fabu/xiangqing/6775.html) · [条例节录](../corpus/work_injury_regulation_article_17.md) · [最高法语料](../corpus/work_injury_admin_interp.md)

| 条文 | 规则与证明 |
|---|---|
| 条例第 17 条第 1 款 | 自事故伤害发生或职业病诊断、鉴定起，单位通常有 30 日申请。遇特殊情况并获社会保险行政部门同意时，才计入已核定的延长日数。第 7 条扣除不进入本模型的单位申请分支。`employer_ordinary_iff`、`employer_approved_iff`、`employer_boundary`。 |
| 条例第 17 条第 2 款 | 单位未按规定申请时，职工、近亲属、工会可从同一起算事件起 1 年内直接申请，不从单位 30 日或延长期届满时另起算。单位已按时申请时，模型返回本款途径不可用。`direct_unavailable_iff`、`direct_assessed`。 |
| 最高法规定第 7 条第 1、2 款 | 仅扣除依法查明确因非职工或其近亲属自身原因耽误的日数。模型区分第 2 款五项事由及其他已依法确认的事由，不以事由标签代替因果和日期认定。第 7 条点名职工和近亲属，工会申请有无扣除须另行核定。各段与实际已过窗口取交后按并集计日，重叠不重复扣，重复录入、乱序均不影响计数。`excluded_offsets_exact`、`excluded_offsets_unique`、`excluded_duplicate`、`excluded_reorder`。 |

调用方按适用规则核定起算日、1 年的基准届满日，再将已过时间和耽误期间放在同一日坐标。区间左闭右开只是计日约定。模型不计算闰年日历，单位和直接申请的结果都只是日数比较。若适用休假日顺延规则，须按实际届满日另行核定，不把未扣除延误时的顺延日数预先计入 1 年基准。申请早于起算、区间倒置、延长或扣除待核定等情形不作期限判断。`direct_none_iff`、`direct_same_day`。本模型不判断管辖、受理、工伤认定或待遇费用。

**验收。** 假定职工的 1 年基准届满日在第 366 日，已确认耽误区间为 `[10, 20)` 和 `[15, 25)`。两段各 10 日、重叠 5 日，只扣 15 日。第 381 日申请时计入 366 日，恰好未超期。第 382 日申请时计入 367 日，超期。`overlap_acceptance` 核对算例。`direct_boundary` 证明在任意有效 1 年基准下，已计入日数恰达基准且下一日不属扣除时，再晚一天即超期。[模型与定理](../CnLaw/Semantics/Social/WorkInjury/FilingPeriod.lean) · [认领 #309](https://github.com/lean-cn-law/lean-cn-law/issues/309)

《工伤认定办法》第 4、5 条重述两条申请路径。《意见（二）》第 8 点补充了申请逾期中延误不计入的行政执行口径。《意见（三）》第 10 点规定了受理阶段劳动关系确认及有争议时告知通过仲裁、诉讼确认的程序，并不规定本例的重叠计日。本专题核验现行规则的算术实现，不登记立法缺陷。[工伤认定办法](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229575169955860.pdf) · [意见（二）](https://www.qingxin.gov.cn/bmxz/bm/qxqshbxjjglj/gzwj/zcwj/content/mpost_690124.html) · [意见（三）解读](https://www.gsjn.gov.cn/zfxxgk/zfbmxxgk/rsj/fdzdgknr/zcjd/art/2026/art_defabad146024df39abb444fc207c06b.html)

## 上海城乡居保集体补助的上限与个人账户入账

[《上海市城乡居民基本养老保险办法》](https://www.shanghai.gov.cn/qtsj/20250610/ef1f63e47f4d4d0697632a54aacc67cc.html)（沪府规〔2023〕18号，2023年12月30日印发，依第二十八条自2024年5月1日起实施，有效期至2029年4月30日）第七条规定“补助、资助金额不超过最高缴费档次标准。”第九条将具体标准留待另行公布。第十条要求将个人缴费、区政府缴费补贴、集体补助以及其他社会经济组织、公益慈善组织、个人提供的缴费资助全部记入个人账户。

[模型](../CnLaw/Semantics/Social/Pension/ShanghaiCollectiveCredit.lean)限已核定的普通按年缴费，同一参保人当年最多一笔集体补助，无其他资助。办理日须在有效期内。最高档、个人缴费及已核定的区政府缴费补贴以整数分外部给定，均须为正，所选档次不能高于最高档。不处理补缴、困难群体代缴、基础养老金或计息。参见[沪人社规〔2024〕4号第三部分、第四部分第（五）项及第六部分第（二）项](../corpus/shanghai_resident_pension_implementation.md)。

满足上述前提后，补助超限可在办理前提示。限内正额补助须确认适用的定标程序（村集体补助须由村民会议或成员会议民主确定标准）及指定机构缴费手续，否则不作入账判断。零表示没有补助。上限只与补助比较，三项金额在计息前全额相加。不推断多笔额度或超限款项如何处置。

假设最高档5000元、个人缴费800元、区政府补贴200元，集体补助5000元时共新增6000元，5000.01元和5001元均超限。按[沪人社规〔2024〕5号第一部分](../corpus/shanghai_resident_pension_subsidy.md)公布的标准对照，800元加270元再加最高档等额补助7300元，共8370元。[认领 #648](https://github.com/lean-cn-law/lean-cn-law/issues/648)

## 上海城乡居保服刑停发与期满恢复

[沪人社规〔2024〕4号](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)第五部分第（五）项对应[固定语料](../corpus/shanghai_resident_pension_implementation.md#L55)的无条号路径 `[5, 5]`。第十三部分规定的有效期为 2024 年 5 月 1 日至 2029 年 4 月 30 日。`corpus_window` 核对首尾日及相邻两日。个案适用该版本、上海城乡居保身份和同日事件先后由外部核定。

[Lean 模型](../CnLaw/Semantics/Social/Pension/ShanghaiPensionResumption.lean)跟踪同一次服刑。`suspended_iff` 和 `community_excluded` 限定停发条件。领取养老金期间服刑的人员中，社区矫正对象不进入本项停发和恢复流程。其他停发事由另行判断。

服刑期满后，本人应携相关材料到经办机构办理申请。`completion_alone` 和 `before_review` 分别保留待申请、待审核状态。申请早于期满或审核早于申请时，模型提示日期矛盾。`reviewed_iff` 和 `next_month_exact` 证明经审核可恢复时，申请月前进一个自然月即为起发月。即使 12 月申请、次年 1 月审核，起发月仍为 1 月。模型不推断实际到账日、补发安排或停发的具体起始日。

## 上海原镇保缴费年限转入城乡居保

[沪人社规〔2024〕4号](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)第十部分第（二）项（[固定语料](../corpus/shanghai_resident_pension_implementation.md#L121)，路径 `[10, 2]`）允许到达养老金领取年龄的参保人员申请转入。第十三部分规定的有效期为 2024 年 5 月 1 日至 2029 年 4 月 30 日，含首尾两日。第（一）项涉及转入职保并按原镇保标准计发，另行处理。

[Lean 模型](../CnLaw/Semantics/Social/Pension/ShanghaiTownPensionTransfer.lean)以参保、到龄、方向和依申请办妥转入为外部核定事实。`application_alone` 区分可申请与已转入。`none_iff` 和 `overlap` 限定计算范围，原镇保记录为空、同一制度内月份重复或两制月份重叠时均不计算，不据此判断申请能否获准。`credit_iff` 对同一时间轴上的已核定月份证明合并结果和原镇保养老统筹基金转移额。原镇保 96 个月与城乡居保 84 个月互不重叠，合计 180 个月（15 年），该基金转移 0 分。个人账户、领取资格和养老金数额另核。

## 上海城乡居民养老保险同档缴费的补贴边界

两份上海市行政规范性文件均于 2024 年 3 月 20 日印发，自 2024 年 5 月 1 日起施行，有效期至 2029 年 4 月 30 日（含当日）。沪人社规〔2024〕4 号第四部分第（四）项按**办理补缴时**的年度缴费标准选档，不按中断年度的旧标准选档。第（五）项区分补缴和继续按年缴费，前者不享受政府缴费补贴，后者仍享受。沪人社规〔2024〕5 号第一部分列明正常按年缴费的七档及相应补贴。语料以无条号正文记录，结构路径分别为 `[4, 4]`、`[4, 5]` 和 `[1]`，不改称“第四条”“第一条”。[4 号官方文本](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html) · [4 号固定语料](../corpus/shanghai_resident_pension_implementation.md#L41) · [5 号官方文本](https://www.shanghai.gov.cn/gwk/search/content/t0035_1423726) · [5 号固定语料](../corpus/shanghai_resident_pension_subsidy.md#L13)

《社会保险法》第 20、22 条提供筹资与城乡居民养老制度合并的法律依据。国发〔2014〕8 号第四部分第（一）、（三）项分别规定省级政府可增设缴费档次、确定缴费补贴具体标准和办法。沪府规〔2023〕18 号第 6、8 条分别规定自主选档和区政府缴费补贴，第 9 条规定具体标准报市政府批准后公布，第 27 条允许相关部门制定实施细则。补缴不补贴的直接依据是上海 4 号第四部分第（五）项，不能从国家缴费补贴下限直接推算补缴金额，也不能将上海的零补贴规则外推为全国规则。本试点不判断地方文件的合法性或效力位阶争议。截至 2026 年 12 月 11 日核对的上海人社政策问答分别印证办理时选档、补缴无补贴以及正常按年缴费的七档金额。[《社会保险法》](../corpus/social_insurance_law.md) · [国务院意见](https://rst.fujian.gov.cn/zw/zfxxgk/zcfg_63859/sjwj_63861/202411/t20241108_6563659.htm) · [上海市政府办法](https://www.shanghai.gov.cn/202402zfwj/20240221/425342e34f1c4da0a2e2df062d810e1f.html) · [补缴问答](https://rsj.sh.gov.cn/tjbbfcx_17559/20240207/t0035_1421158.html) · [缴费及补贴问答](https://rsj.sh.gov.cn/tjbbfcx_17559/20240611/t0035_1424612.html)

`subsidyFen` 以已核定的上海普通城乡居保缴费、缴费类型和办理日期为前提，金额用整数分。同为 1,700 元有效档次，正常按年缴费补贴 450 元，补缴中断年度补贴 0 元。`same_tier_boundary` 将该差异推广到七个有效档次，`subsidy_none_iff` 和 `zero_subsidy_iff` 区分越域、过期、无效档次与合法的零补贴。此差异是明文政策区分，不登记为立法瑕疵或解释空白。模型不认定个人是否有权补缴或继续按年缴费，也不计算困难群体代缴、集体补助、养老金待遇或职工与居民养老保险互转。[Lean 模型](../CnLaw/Semantics/Social/Pension/ShanghaiResidentPensionSubsidy.lean) · [认领 #321](https://github.com/lean-cn-law/lean-cn-law/issues/321)

## 个人养老金跨行换户的额度守恒

[《个人养老金实施办法》](https://app.www.gov.cn/govdata/gov/202211/06/493994/article.html)（人社部发〔2022〕70号）按第五十一条自2022年10月26日印发之日起施行。[语料](../corpus/personal_pension_measures.md)收录第一章至第五十一条。[模型](../CnLaw/Semantics/Social/Pension/PersonalPensionTransfer.lean)按分计算，限定同一参加人、同一自然年度和本版上限。

| 条款 | 核验内容 | Lean 定理 |
|---|---|---|
| 第八、九条，第十一条第二款，第二十九条 | 当年各行累计实缴加平台发给新行的剩余额度须等于12,000元。转移资产总额不能代替当年实缴。次年另起账。 | `carry_iff`、`carry_exact`、`no_reset` |
| 第十一条第一款、第二十八条 | 向原行申请、平台确认、新行开户及两行核验、转移、报送等手续由外部核定。未确认办结、缺失或矛盾的账目均待核。 | `carry_pending`、`provisions_pinned` |
| 第二十六条 | 新户单笔正额缴存恰好用尽额度可受理，多一分即提示并拒收。受理后原累计、新缴、剩余之和仍为上限。缺金额或零金额待核，零值处理为输入校验。 | `assess_pending`、`accepted_iff`、`reject_iff`、`exact_limit`、`one_fen_over`、`transfer_example` |
| 第三十条 | 当日已缴存则不应办理换户。办理期间原户不得缴存、投资、支取。两项分别判断，相关状态未知则对应项待核。 | `change_missing_iff`、`change_restricted`、`original_missing`、`original_restricted` |

各项仅判断本项限制。换户所需的资产划转不作为原户支取测试。适用范围及[人社部发〔2024〕87号第一部分第（一）、（二）项](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5236500/content.html)规定的全国实施时间和每年两次换行安排由外部核定。

## 上海城乡居民养老个人账户的起息月与见分进角

[国发〔2014〕8 号](https://www.mof.gov.cn/gp/xxgkml/shbzs/201402/t20140226_2512269.htm)第五部分和[沪府规〔2023〕18 号](https://www.shanghai.gov.cn/202402zfwj/20240221/425342e34f1c4da0a2e2df062d810e1f.html)第 10 条规定个人账户储存额按国家规定计息，后者第 27 条授权有关部门制定实施细则。次月起息和进位直接依据上海市行政规范性文件[沪人社规〔2024〕4 号](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)第六部分第（三）项（[语料路径 `[6, 3]`](../corpus/shanghai_resident_pension_implementation.md#L65)）。该文件于 2024 年 3 月 20 日印发，第十三部分规定有效期为 2024 年 5 月 1 日至 2029 年 4 月 30 日，含首尾两日。

[单笔模型](../CnLaw/Semantics/Social/Pension/ShanghaiResidentPensionInterest.lean)限已核定的上海城乡居保当年缴费，假设账户无其他余额、补贴或收支，缴费留存至年末。市人社局会同市财政局逐年制定记账利率。输入年利率须能以百万分之一为单位精确表示。`next_month` 以记账月 m（1 至 12）确定当年计息月数 12 − m，1 月计 11 个月，12 月计 0 个月。利息为本金乘年利率再乘计息月数除以 12，存满全年则适用全年利率。模型保留分以下精度，最后对本息合计一次向上取整至角，整角不变（`rounding_least`）。这是对中间精度的建模选择，不能逐笔进位后相加。

`pending_iff` 区分待核和零息。缺少任一事实、未确认适用上海制度、月份无效、缴费为零或版本未覆盖从记账月到年末的期间均返回 `none`。2029 年前四个月记账仍需核对后续规则。假设 9 月记账 800 元，年利率 3.01%，10 至 12 月利息为 6.02 元，本息 806.02 元进至 806.10 元。该利率仅供演算。[Issue #538](https://github.com/lean-cn-law/lean-cn-law/issues/538)

## 个人养老金领取条件中的失业保险金月数

[人社部发〔2025〕39号](https://app.www.gov.cn/govdata/gov/202508/19/534954/article.html)第一条第（五）项、第三条及第七条（2025年7月13日署发，9月1日起实施）。[语料](../corpus/personal_pension_withdrawal_notice.md#L25)首段路径为 `[1, 5]`。

[模型](../CnLaw/Semantics/Social/Pension/PersonalPensionUnemployment.lean)接收参加人按申请日核定的领金记录，从近到远每月一位，停领月也占一位。月份划分、补发归属和去重由经办核实。记录未核实或不足24个月时，模型保留待核状态（`needs_review_iff`）。通知实施前的申请另列（`before_effective_day`）。

`verified_window` 证明申请日前两年内至少12个月领取失业保险金即满足本项，更早记录不影响判断。`separated_periods` 证明任意停领间隔两侧的领金月数相加。`one_month_boundary` 证明其余23个月已领11个月时，剩下一个月是否领金恰好决定本项是否达标。

## 个人养老金身故继承与资金账户注销

[《个人养老金实施办法》](https://jdjc.mof.gov.cn/fgzd/202211/t20221109_3850485.htm)（人社部发〔2022〕70号，2022年10月26日印发，第51条规定自印发之日起施行）第15条第1款以身故为条件。账户内现金和产品权益均可继承，社保卡注销与继承人确定不影响这一范围。第2款处理资金去向。模型选取社保卡因身故注销时由继承人指定账户、因出国（境）定居注销时由本人指定账户两种情形。模型只核对谁指定收款账户，不判断账户归属或第三方账户能否使用。没有正数现金、主体资格或指定及银行审查未核实、其他注销原因或未注销时，模型均不指定去向。

[银保监规〔2022〕16号](https://www.ssf.gov.cn/portal/rootfiles/2023/01/06/1674645067833569-1674645067856452.pdf#page=11)（2022年11月17日印发，所附暂行办法第62条规定自印发之日起施行）第27条另及无社保卡情形，要求银行审查并符合有关规定，产品赎回等按继承人要求办理。第28条列明换户并转移完成、达到领取条件且领完并完成个税代扣代缴，以及其他规定情形。身故本身不能证明换户。第26条假名或虚假代理开户另行处理。[人社部发〔2025〕39号](../corpus/personal_pension_withdrawal_notice.md)（2025年9月1日起实施）第一、二、三部分重申死亡可继承，已购产品适用产品规则，参加人一般领取另有核验和划款程序。

[Lean 模型](../CnLaw/Semantics/Social/Pension/PersonalPensionInheritance.lean)的 `closure_iff` 分别核验第16条的转移完成和领取完毕。按同一业务、同一结算口径，以分对照原现金和产品权益各自的应办与已办金额，赎回款不重复计算。路径依据、税务等手续及账面外未结权益（含零估值产品）由外部核实。路径不明、原总额为零或任一类超额均待核，不能仅凭当前余额为零推定办结。少一分或其余条件未满足均暂缓。模型不认定继承人、分配份额或决定产品如何变现。

验收例中，继承人已确定，社保卡因身故注销，银行审查通过。现金2万元已转至继承人指定账户，3万元产品尚未转移，`cash_only_pending` 证明此时不能按转移完成销户。剩余权益依法全部转移且其余条件已核实时，银行注销该资金账户。

## 个人养老金首次开户与绑定

[《个人养老金实施办法》](https://jdjc.mof.gov.cn/fgzd/202211/t20221109_3850485.htm)（人社部发〔2022〕70号，2022年10月26日印发，依第五十一条自印发之日起施行）第六条区分了信息平台登记身份、关联基本养老保险关系的个人养老金账户和第七条规定的银行资金账户。依[人社部发〔2024〕87号第一部分第（一）、（二）项](https://www.csrc.gov.cn/csrc/c100028/c7524086/content.shtml)，本核验限于2024年12月15日起全国实施后，本人向银行首次新开资金账户的情形。

| 依据 | 已核实的事实与办理顺序 | Lean 定理 |
|---|---|---|
| 第三条第二款、第十九条第（一）项、第二十二条、第二十四条 | 劳动者在中国境内参加城镇职工或城乡居民基本养老保险。银行具备业务资格，完成与信息平台、金融行业平台的对接并验收合格。本人提交有效身份证件等材料。银行实时核验参保状态和两户唯一性、报送信息，其他开户要求已满足。 | `ready_iff`、`failed_checks` |
| 第六条、第七条、第二十三条第二、三款 | 尚无平台账户时，银行可核对社保经办机构出具的参保证明、个人权益记录单等材料，报经平台实际开户后再开资金账户，绑定至刚开立的平台账户。已有唯一平台账户时，通过平台核验该户，开立资金账户并与该户绑定。 | `fresh_iff`、`existing_iff` |
| 第七条、第十九条第（一）项 | 已有一个或更多资金账户时，不能并开第二户。平台账户多于一个也不通过。 | `parallel_excluded`、`multiple_excluded` |

例如，符合上述条件的城乡居民基本养老保险参保劳动者原无两户，按证明路径完成开户并绑定至平台账户7，通过核验。若已有平台账户7和一个资金账户，即使核验了7，并开第二户仍不通过。标识7可换成任意标识（`resident_boundary`）。

`conforms` 只检查同一申请的关键事件及其顺序，开户与绑定可在同一笔业务中完成。材料核对不替代平台核验，已报送但尚未开户不算完成。账户可经全国统一线上入口或银行渠道在平台开立，其他销售机构可经银行协助。模型不区分柜面与电子渠道，不处理指定、跨行变更或领取，也不推断银行必须受理或认定立法缺陷。[Lean 模型](../CnLaw/Semantics/Social/Pension/PersonalPensionOpening.lean) · [认领 #774](https://github.com/lean-cn-law/lean-cn-law/issues/774)

## 个人养老金医保费用领取事由

| 法定位置 | 核验规则 | Lean 定理 |
|---|---|---|
| 人社部发〔2025〕39号第一条第（四）项 | 只累计申请日前12个月内本人、配偶或未成年子女与基本医保相关的、扣除医保报销后的目录内个人自付。累计额严格超过适用省级行政区上一年度居民人均可支配收入，才触发本项。 | `includes_iff`、`aligned_iff`、`contribution_covered`、`outside_catalogue_cannot_close_gap`、`assess_verified`、`equality_and_one_fen` |
| 第三条、第七条 | 通知自2025年9月1日实施。无法经信息共享核实的事实由经办机构核实材料，模型不把可能计入但事实缺失的记录当零。 | `before_effective_day`、`contribution_missing`、`total_missing_iff`、`assess_needs_review_iff` |

语料锁定2025年7月13日署发版本，从文号收录至第七条（落款和网页附属内容不入正文）。原文以“一、”至“七、”标记正文段，机器按原序号索引，第一条第（四）项为首段首款下的 `[1, 4]`。核对了《个人养老金实施办法》第十二条第（四）项及人社部发〔2024〕87号第四条第（一）、（二）项。前者保留国家规定的其他领取情形，后者规定重大疾病等情形的具体办法另行制定，并明确申领渠道与经办核实。两份文件均未给出医保金额门槛。39号通知第一条第（四）项给出该门槛。 [官方原文](https://app.www.gov.cn/govdata/gov/202508/19/534954/article.html) · [锁定语料](../corpus/personal_pension_withdrawal_notice.md) · [《实施办法》](https://app.www.gov.cn/govdata/gov/202211/06/493994/article.html) · [87号通知](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5236500/content.html)

**事实边界。** 模型接收适用省、自治区或直辖市已经核定的统计基准，以及已查全去重、经办口径已核定可纳入同一次累计的账单。不同人员的支出能否合并若未核实，账单集合仍为待核输入。模型验证基准年份与申请年份相差一年，但不确定跨省情形应采用哪一省的标准，也不从原始发票推断目录归类、人员关系或报销结算。日期按公历回推12个月同日，计入起日而不计入申请日。申请日为2月29日、上年无同日时返回待核，不自行选定替代截点。已知不合口径的记录即使缺少金额也不计入，可能计入的记录缺少关键事实则返回待核。

**验收。** 假定适用省级基准为40,000元（4,000,000分）。合规目录内自付为4,000,000分时本项未触发，增至4,000,001分才触发。若目录内为3,999,999分，另有2分目录外费用，即使合计超过基准，本项仍未触发。这是明示门槛的规则核验，不新增立法缺陷，不判断失业保险、低保等其他领取事由或申请是否获准。 [Lean 模型和算例](../CnLaw/Semantics/Social/Pension/PersonalPensionMedicalExpenses.lean) · [认领 #319](https://github.com/lean-cn-law/lean-cn-law/issues/319)

## 共同劳动争议的代表人数与处分授权

[《劳动争议调解仲裁法》](https://chinajob.mohrss.gov.cn/c/2022-07-15/356212.shtml)第 7 条（2008-05-01 施行）允许有共同请求的十人以上劳动者推举代表参加调解、仲裁或者诉讼。人数或共同请求事实不明时，`mayElect` 返回待核。

[《劳动人事争议仲裁办案规则》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html)（人社部令第 33 号，2017-07-01 施行）第 62 条第 1 款另将履行集体合同争议纳入本节。任一事由成立即可确认范围。第 2 款下，`sectionRestrictions` 区分符合第 56 条第 1 款条件与实际采用简易处理，二者均确认时免受本节限制。未核实是否简易处理或简易处理依据存疑时待核。

仅在适用本节限制的共同请求仲裁中，`slate_iff` 核验第 63 条第 1 款的三至五名代表。推举资格成立但代表人数未知时待核。第 2 款的工会或代表申请仲裁路径另行判断。对代表关系已确认的特定当事人，通常仲裁行为对其发生效力。变更、放弃仲裁请求、承认对方仲裁请求或和解须逐项核对本人同意。行为或所需同意不明时待核。`disposition_requires_consent` 只判断该项授权。 [Lean](../CnLaw/Semantics/Procedural/LaborArbitration/DisputeRepresentatives.lean)

## 劳动仲裁审限与重新起算

[《劳动争议调解仲裁法》](../corpus/labor_arbitration_law.md)第 43 条第 1 款（2008 年 5 月 1 日起施行）与[《劳动人事争议仲裁办案规则》](../corpus/labor_arbitration_case_rules.md)第 45、46 条（人社部令第 33 号，2017 年 7 月 1 日起施行）。[法律原文](https://chinajob.mohrss.gov.cn/c/2022-07-15/356212.shtml) · [规章原文](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html) · [Lean 模型](../CnLaw/Semantics/Procedural/LaborArbitration/Period.lean) · [认领 #511](https://github.com/lean-cn-law/lean-cn-law/issues/511)

- 第 43 条第 1 款、第 45 条。仲裁委员会受理申请之日起普通审限为 45 日。案情复杂需要延期时，法律规定主任批准，办案规则明确由主任或其委托的仲裁院负责人书面批准，并书面通知当事人。`limit` 仅计本期间手续齐备的实际延长日数（1 至 15 日）。`limit_bounds`、`maximum_extension` 和 `deadline_boundary` 核验单期上限 60 日、届满当日及次日。
- 第 46 条第（一）（三）至（五）项。`Restart` 分别以仲裁庭决定追加当事人或第三人、受理增加或变更的请求、合并处理时受理反申请、接受移送之日为界。`restart_counted` 只计新期间日数。仅提出请求或反申请、反申请另案处理时，原案按 `continuing_counted` 累计。
- 第（二）项补正材料影响收到申请的时间，模型从受理开始。第（六）项中止审理、公告送达期间已从输入日数中扣除。第（七）项另行计算的特殊规则须另核。

`assess` 使用已核实的最近一次重算事由或继续计时事实及分段日数。关键事实缺失、延期手续不符或日数越界返回待核（`counted_none_iff`、`extended_none_iff`、`assess_none_iff`）。模型不判定手续瑕疵的效力，不换算日历截止日，不判断申请时效或逾期起诉。

## 劳动支付令督促程序终结后的直接起诉

[劳动争议解释（一）](../corpus/labor_dispute_interp1.md)（法释〔2020〕26号，2021 年 1 月 1 日起施行）第 13 条第 2、3 款以法院裁定终结督促程序、劳动者随后直接起诉为共同前提。[Lean 模型](../CnLaw/Semantics/Social/LaborDisputes/PaymentOrder.lean)按劳动者实际申请支付令的依据分流。

| 申请依据 | 起诉依据与法院处理 | 充要条件 |
|---|---|---|
| [劳动合同法](../corpus/labor_contract_law.md)（2012 年修正）第 30 条第 2 款，拖欠或未足额支付劳动报酬 | 就劳动争议事项起诉，法院应告知先向劳动争议仲裁机构申请仲裁 | `arbitration_iff` |
| [劳动争议调解仲裁法](../corpus/labor_arbitration_law.md)（2008 年 5 月 1 日起施行）第 16 条，就拖欠劳动报酬、工伤医疗费、经济补偿或赔偿金达成调解协议，用人单位在约定期限内未履行，劳动者持协议书申请 | 依据同一调解协议起诉，法院应予受理 | `acceptance_iff` |

`pending_iff` 覆盖关键事实缺失或条件不符，包括仅知支付令失效、未核实终结裁定以及改据其他协议起诉。待核不等于不予受理。模型限于正金额，零额待核（`zero_pending`）。从一分钱起金额不影响分流（`positive_amount_irrelevant`），同为欠薪 20,000 元（2,000,000 分）的两条路径见 `same_wage_arrears_20000`。不判断第 1 款的支付令申请受理、终结事由或实体胜诉。

## 劳动仲裁先予执行的条件与裁量

[《劳动争议调解仲裁法》第 44 条](https://chinajob.mohrss.gov.cn/c/2022-07-15/356212.shtml)（2008 年 5 月 1 日施行）与[《劳动人事争议仲裁办案规则》第 51 条](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html)（人社部令第 33 号，2017 年 7 月 1 日施行）各款对应一致。

- 第一款及第二款第一、二项。追索劳动报酬、工伤医疗费、经济补偿或者赔偿金的案件，当事人已申请先予执行，权利义务关系明确，且不先予执行将严重影响申请人的生活，仲裁庭可以裁决先予执行。案件归类和两项事实由外部查明。任何一项欠缺都不能依据本条裁决（`mayOrder_iff`、`blocked_iff`）。
- 仲裁庭可决定不予先予执行。若裁决先予执行，则移送人民法院执行（`discretion_iff`）。模型不判断法院执行结果。
- 第三款。劳动者申请时可以不提供担保（`security_iff`）。不能据此推断其他申请人必须提供担保。

[Lean 模型](../CnLaw/Semantics/Procedural/LaborArbitration/AdvanceExecution.lean)用正整数分记录追索额，正数是输入约定。第 47 条的终局裁决金额门槛不参与判断（`amount_irrelevant`）。

## 工资欠条与直接起诉

[最高人民法院关于审理劳动争议案件适用法律问题的解释（一）第十五条](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号，2021 年 1 月 1 日起施行）与[仓库语料](../corpus/labor_dispute_interp1.md#L101)正文逐字一致。

[LaborDispute.WageIOU.route](../CnLaw/Semantics/Social/LaborDisputes/Basic.lean) 限于劳动者直接起诉追索欠薪。调用者核定劳动者是否以用人单位的工资欠条为证据，并列出诉请涉及的全部劳动关系其他争议。证据条件成立且列表为空时，视为拖欠劳动报酬争议，法院按照普通民事纠纷受理。确认劳动关系请求出现在列表任何位置都排除本条路径。

`accept_iff` 和 `outside_iff` 分别刻画两个分支。`amount_independent` 证明在模型所取的正整数分范围内，追索额不影响分流。模型不认定欠条真伪、个案时际适用或实体给付责任，也不从 `outsideArticle15` 推出必须先仲裁。

## 劳动仲裁不到庭与中途退庭

[《中华人民共和国劳动争议调解仲裁法》](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml)（2007 年 12 月 29 日公布，2008 年 5 月 1 日施行）第 35、36 条与[《劳动人事争议仲裁办案规则》](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356204.shtml)（人社部令第 33 号，2017 年 7 月 1 日施行并取代第 2 号令）第 38、39、59 条共同限定[本模型](../CnLaw/Semantics/Procedural/LaborArbitration/Attendance.lean)的适用范围。限两者共同适用、仍应开庭的同一请求。是否延期、送达事实、正当理由和仲裁庭同意均须另行认定。

- 第 36 条第 1、2 款分别对应 `withdrawal_iff` 和 `default_iff`。逐方检查收到书面开庭通知后无正当理由拒不到庭或未经仲裁庭同意中途退庭的情形。申请人一侧可以视为撤回仲裁申请，被申请人一侧可以缺席裁决。正常出庭、有正当理由未到庭或经同意退庭均不触发该方措施（`attendance_bar`）。
- 未收到书面通知时，两种行为均不足以触发相应措施。简易处理案件以简便方式送达书面开庭通知时，按规则第 59 条第 2 款的“或者”逐项检查。未经当事人确认或缺少其他收悉证据，任一情形均阻却相应措施（`notice_bar`）。模型不判定电话等方式是否满足书面要求。
- `one_party_only` 验证通常书面通知下仅一方无故拒不到庭或擅自退庭、另一方正常到庭时的两种结果。`permissions` 仅分别列出授权条件是否满足，双方都触发时不推断并用或先后。不处理规则第 39 条的重新申请问题，也不把按撤回处理等同于第 35 条的自行撤回。

## 劳动仲裁拒收后起诉与纠错重裁

[最高人民法院关于审理劳动争议案件适用法律问题的解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26 号，2021 年 1 月 1 日施行）第 5 至 9 条对应 [LaborRefusal](../CnLaw/Semantics/Procedural/LaborArbitration/Refusal.lean)。按当事人依法起诉的事由分别核验。管辖、主体资格、事项是否相同及受案范围由外部查明。

| 条文 | 输入与程序结果 |
| --- | --- |
| 第 5 条 | 仲裁机构以无管辖权拒收。法院认为确无管辖权时，告知向有管辖权的仲裁机构申请。认为有管辖权时，告知申请仲裁并将审查意见书面通知原机构。完成两步后原机构仍拒收，当事人就同一事项再诉，法院应受理。 |
| 第 6 条 | 以不属于劳动争议为由书面拒收。法院审查认为属于劳动争议或虽不属于劳动争议但属法院主管的其他案件时，分别受理。 |
| 第 7、9 条 | 前者要求书面拒收且法院确认主体不适格，后者针对已仲裁事项超出法院受案范围。法院不予受理，已受理的裁定驳回起诉。 |
| 第 8 条 | 纠正原裁决错误而重新作出裁决，当事人不服起诉的应受理。 |

第 6、7 条的书面形式包括裁决、决定或通知。`award` 仅分别核验受案范围内的纠错重裁、范围外的普通仲裁事项。两条可能交错时与事实待查、其他未覆盖情形一样返回 `review`，不设适用优先级，不判断实体胜负。

## 劳动仲裁裁决后的起诉与撤销申请

双方同日收到第 47 条终局裁决书，劳动者未起诉。到第 20 日，劳动者的通常起诉期已过。单位有证据证明仲裁委无管辖权，仍可向仲裁委所在地中院申请撤销。若法院裁定撤销，双方各自收到撤销裁定书后，又有 15 日可就该劳动争议事项起诉。[模型](../CnLaw/Semantics/Procedural/LaborArbitration/AwardRemedies.lean)中的 `asymmetric_interval_iff` 将同日收件时的差异精确到第 16 至 30 日及证据条件，`day_twenty` 和 `new_suit_window` 分别核验上述两步。

| 依据 | 谁能采取什么行动 | 收件人及起算文书 |
|---|---|---|
| 第 48 条 | 不服终局裁决的劳动者可向法院起诉 | 劳动者收到裁决书，15 日 |
| 第 49 条第 1、2 款 | 单位可凭证据向仲裁委所在地中院申请撤销。合议庭审查核实任一法定情形后，法院应裁定撤销 | 单位收到裁决书，30 日 |
| 第 49 条第 3 款 | 裁决被撤销后，双方均可起诉 | 各自收到撤销裁定书，15 日 |
| 第 50 条 | 不服非终局裁决的任一方可起诉。期满不起诉的，裁决书发生法律效力 | 各自收到裁决书，15 日 |

`Ground` 依第 49 条第 1 款六项列举。输入一个有证据证明的事由即可，单纯不服不足。衔接意见（一）第 17 条针对符合简易处理条件且已保障当事人陈述意见权利的案件。仲裁委依案情确定举证期限、开庭日期、审理程序、文书制作等事项并作出终局裁决，单位据此以违反法定程序为由申请撤销，法院不予支持。该条涉及审查结果，不能据此推导不予受理。模型不认定证据或推定撤销结果，也不从一方逾期推断裁决生效。

劳动争议解释（一）第 21 条适用于劳动者已依第 48 条向基层法院起诉的情形。中院对单位的撤销申请不予受理，已受理的裁定驳回申请。劳动者被驳回起诉或撤诉后，单位收到相应裁定书另起 30 日申请撤销。第 22 条规定的驳回申请裁定不会触发双方的 15 日起诉期。

限类型已明确的单份普通裁决。解释（一）第 18 至 20 条涉及的未标明类型、同书混合事项，以及衔接意见（一）第 12 至 14 条的分别制书、合并审查事由和部分调解另行处理。输入为相应收件后已过日数，收件当日为 0，含第 15 或 30 日。送达认定、假日顺延、期间耽误和执行另计。此为规则核验。

[调解仲裁法](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml)（2007 年 12 月 29 日通过，2008 年 5 月 1 日施行） · [解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26 号，2021 年 1 月 1 日施行） · [衔接意见（一）](https://www.court.gov.cn/zixun/xiangqing/347641.html) · [解释（二）](https://www.court.gov.cn/fabu/xiangqing/472691.html)（2025 年 9 月 1 日施行，废止解释（一）第 32 条第 1 款，不涉及上述条款）

## 劳动仲裁终局裁决的撤销审查

[调解仲裁法](https://chinajob.mohrss.gov.cn/c/2022-07-15/356212.shtml)第 49 条（2008 年 5 月 1 日施行）与[劳动争议解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)第 22 条、第 23 条第 1 款（法释〔2020〕26 号，2021 年 1 月 1 日施行）。[SetAsideReview](../CnLaw/Semantics/Procedural/LaborArbitration/SetAsideReview.lean) 的 `sources_exist` 核对五处款级定位。限用人单位申请撤销单份终局裁决、已经进入有管辖权的中院审理且不存在第 21 条竞合阻却的情形。

- **开庭与合议制**。第 23 条第 1 款的例外只涉及是否开庭。合议庭须完成阅卷、调查、询问当事人，无新事实、证据或理由且认为无需开庭，方可选择不开庭。出现新证据一项就足以排除例外（`no_hearing_iff`、`panel_always_required`、`new_material_requires_hearing`）。
- **是否应撤销**。沿用 `LaborAwardRemedies.Ground` 的六类法定事由。合议庭核实任一事由即应裁定撤销，即使符合不开庭条件。只列已核实事由，空表不推导应驳回（`verified_ground_iff`、`hearing_and_merits`）。
- **两种终审裁定**。沿用 `LaborAwardEnforcement.Review` 区分待审、撤回、驳回与撤销。解释第 22 条明确后两种裁定为终审。仅撤销衔接第 49 条第 3 款和 `LaborAwardRemedies.remedy`。各方收到撤销裁定书当日为第 0 日，就原争议起诉的窗口含第 15 日，不含第 16 日（`final_rulings_iff`、`new_suit_iff`、`expired_iff`、`ruling_boundary`）。

材料是否为新、是否需要开庭及事由是否成立均由外部认定。另行处理调解、期间耽误、节假日顺延及执行。

## 劳动仲裁终局裁决的执行与撤销并行

[最高人民法院关于审理劳动争议案件适用法律问题的解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号，2021 年 1 月 1 日施行）第 25 条对应 [LaborAwardEnforcement](../CnLaw/Semantics/Procedural/LaborArbitration/AwardEnforcement.lean)。[解释（二）](https://www.court.gov.cn/zixun/xiangqing/472691.html)第 21 条自 2025 年 9 月 1 日废止解释（一）第 32 条第 1 款，未废止第 25 条。

1. 第 1 款。对同一劳动争议仲裁终局裁决，劳动者向法院申请执行，单位向仲裁机构所在地中院申请撤销。两项申请并存时，法院应裁定中止执行。缺少任一条件，`orders` 返回空表，表示本模型不作判断。
2. 第 2 款。中止后，单位撤回撤销申请或申请被驳回，法院应裁定恢复执行。裁决被撤销，法院应裁定终结执行。
3. 第 3 款。以单位提出不予执行抗辩时为准。此前撤销申请已被驳回，单位又在执行程序中以相同理由抗辩，法院不予支持。即使驳回在申请执行之前，`defenseBarred` 也不要求曾经中止。撤回或理由不同等情形不能据此推断抗辩获支持。

终局性、法院是否符合要求、同一次申请的处理结果及理由是否相同均由外部查明。劳动者起诉与单位申请撤销并行见第 21 条，其他不予执行事由及证据审查见第 24 条，均不在本模型中判定。

## 个人养老金领取后再缴费

[《关于领取个人养老金有关问题的通知》](https://app.www.gov.cn/govdata/gov/202508/19/534954/article.html)（人社部发〔2025〕39号，2025年7月13日署发，9月1日起实施）第四条分两款处理。第一条列明事由，第三条规定申请核实与状态变更。模型以实际据以领取的事由为准，不能仅凭当前年龄推定原事由。

| 法定位置 | 核验规则 | Lean 定理 |
|---|---|---|
| 第四条第一款、第一条第（一）项 | 因达到领取基本养老金年龄领取后，任何再缴费与核实事件序列均不改变领取状态。 | `age_permanent` |
| 第四条第二款、第一条第（二）至（六）项 | 其他事由领取后，向本人个人养老金资金账户实际再缴费即恢复缴存。零分表示未缴，一分已触发。 | `reset_iff`、`zero_unchanged`、`one_fen` |
| 第三条、第四条第二款 | 缴存期间继续缴费不恢复领取。重新达到条件并核实通过后才能恢复领取，事由可以不同。待核与确认无事由分开记录。 | `saving_contribution`、`reentry_iff`、`no_carry_over`、`allowance_example` |

原领取依据和新申请核实结果均由经办环节提供。模型限于通知实施后的状态变更，不判断能否受理缴费、未再缴时后续款项如何支付或资金划转。此处仅核验明文规则。[语料](../corpus/personal_pension_withdrawal_notice.md) · [Lean 模型](../CnLaw/Semantics/Social/Pension/PersonalPensionRecontribution.lean) · [认领 #570](https://github.com/lean-cn-law/lean-cn-law/issues/570)

## 三人劳动仲裁庭的裁决与异议记录

[《中华人民共和国劳动争议调解仲裁法》](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml)第31、45、46条（2007年12月29日公布，2008年5月1日施行）。[《劳动人事争议仲裁办案规则》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html)和[《劳动人事争议仲裁组织规则》](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356203.shtml)分别为人社部令第33、34号，均自2017年7月1日起施行。办案规则第52、53条重申表决、笔录与签名规则。

模型以已依法组成的三人庭为前提，设首席一人、另两席各一人。简单案件可以独任，程序选择与组庭合法性另行判断（办案规则第56、57、62、65条，组织规则第13、15条）。三人对同一事项的最终意见只可能在给付金额上有别，零分表示主张不给付。若另有分歧，不能仅凭金额相等认定意见一致。

| 三席意见（元，首席列首） | 裁决 | 笔录与裁决书签名 |
|---|---|---|
| 10,000 / 20,000 / 20,000 | 按多数意见给付20,000元 | 首席主张给付10,000元的意见应记入笔录。首席可以签名，也可以不签名，签名不免除记录义务。 |
| 10,000 / 20,000 / 30,000 | 按首席意见给付10,000元 | 另两席各自可以签名或不签名，模型分别保留两项不同意见。 |

第45条明确要求记录少数仲裁员的不同意见。三人各持一说时，后句确定裁决依据，模型对这种情形下的具体记载范围不作判断，也不推定免记。依第46条，赞同裁决者应签名，仲裁委员会仍须盖章。签名选择仅针对裁决书，模型不判断文书效力。

[Lean 证明](../CnLaw/Semantics/Procedural/LaborArbitration/Panel.lean)覆盖任意两席一致、全体一致、三说并立、逐席签名以及多数主张零分或一分的边界。[认领 #727](https://github.com/lean-cn-law/lean-cn-law/issues/727)

## 劳动仲裁终局裁决的单项金额门槛

《劳动争议调解仲裁法》由主席令第八十号公布，自 2008 年 5 月 1 日起施行，复用现有语料。《劳动人事争议仲裁办案规则》为人社部令第 33 号，2017 年 5 月 8 日公布，自 7 月 1 日起施行，同时废止第 2 号令。本次收录第 33 号令全部 81 条，以上海市人社局官方转载为底本，与人社部中国就业网转载交叉核对。 [法律语料](../corpus/labor_arbitration_law.md) · [办案规则语料](../corpus/labor_arbitration_case_rules.md) · [上海市人社局](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20200617/t0035_1388307.html) · [人社部中国就业网](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356204.shtml)

| 法条 | 核验规则 | Lean 声明 |
|---|---|---|
| 调解仲裁法第 47 条第（一）项、办案规则第 50 条第 1 款 | 对劳动者依法追索且已归类的劳动报酬、工伤医疗费、经济补偿或赔偿金，以**裁决确定数额**而非申请数额比较 `单项金额 ≤ 12 × 当地月最低工资标准`。各项按整数分独立比较。 | `AwardKind`、`itemWithinCap`、`item_within_iff`、`item_above_iff`、`at_cap_and_one_fen_above` |
| 办案规则第 50 条第 1 款的数项情形 | 所有纳入核验的事项均不超限，即满足全项终局金额条件，合计数额不参与判定。有一项超限时，不能判为全项均满足，也不改变其他项的金额判定。 | `allItemsWithinCap`、`group_within_iff`、`group_above_iff`、`sum_above_but_items_within` |

月最低工资标准为 2,000 元，单项门槛为 24,000 元。工资裁决 24,000 元和经济补偿裁决 18,000 元分别达标，合计 42,000 元仍符合全项终局金额条件。若工资或其他单项为 24,000.01 元或 24,001 元，该项超限。零工资基准或空的事项列表返回 `none`，不是非终局结论。已认定的零金额仅就算术而言落在门槛内，模型不从驳回请求推导裁决类型。 [Lean 模型与验收定理](../CnLaw/Semantics/Procedural/LaborArbitration/Finality.lean) · [认领 #337](https://github.com/lean-cn-law/lean-cn-law/issues/337)

模型不涵盖用人单位向劳动者追索赔偿，不划分裁决事项，不认定请求类别、适用的当地最低工资标准或第 47 条第（二）项，也不判断仲裁时效、裁决书类型或救济。办案规则第 50 条第 4 款规定终局与非终局事项并存时分别制书并告知救济权利。人社部、最高法衔接意见（一）第 10 条列举适用单项阈值的事项，第 11 条规定涉及确认劳动关系的同一案件作非终局裁决，第 12 条处理不涉及确认劳动关系且分别制书时的受理。《劳动争议司法解释（一）》第 19 条针对裁决书未标明类型且各项均不超限的情形，第 20 条针对终局和非终局事项已经写在同一裁决且当事人不服起诉的情形，法院按非终局裁决处理。程序上如何处理与各项金额应否合计是两个问题。此项是规则核验，不登记缺陷或修法建议。 [衔接意见（一）](https://www.court.gov.cn/zixun/xiangqing/347641.html) · [司法解释（一）语料](../corpus/labor_dispute_interp1.md) · [最高法原文](https://www.court.gov.cn/zixun/xiangqing/282121.html)

## 同一仲裁裁决中仅部分劳动者起诉

《最高人民法院关于审理劳动争议案件适用法律问题的解释（一）》第 17 条（法释〔2020〕26 号，2021 年 1 月 1 日起施行）按劳动者区分裁决效力。第 16 条处理对部分裁决事项起诉，另属不同情形。

- `scope_iff` 要求确认同一裁决，提供完整、不重复的劳动者编号名单，本人在列，且至少一人依法起诉、至少一人未起诉。
- `ineffective_iff` 与 `effective_iff` 分别刻画起诉者和未起诉者的效力。对未起诉者，模型另要求本人相关起诉期限均已届满且用人单位未就其部分起诉。这是保守核验前提，不是第 17 条明文。期限和起诉合法性由外部核实。
- `pending_iff` 覆盖范围外或关键事实不足的情形。`mustAccept_iff` 与 `acceptance_pending_iff` 仅在对本人已生效且本人申请执行时给出应当受理，其余返回 `none`，不推断不予受理。

甲、乙、丙收到同一份仲裁裁决，仅甲在法定期限内依法起诉。其他相关起诉期限均已届满，用人单位也未起诉。裁决对甲不发生法律效力，对乙、丙发生法律效力。乙、丙申请执行时，人民法院应当受理。受理申请不保证执行到位。 [three_workers_example](../CnLaw/Semantics/Procedural/LaborArbitration/AwardEffect.lean) · [语料](../corpus/labor_dispute_interp1.md) · [最高法原文](https://www.court.gov.cn/zixun/xiangqing/282121.html) · [认领 #518](https://github.com/lean-cn-law/lean-cn-law/issues/518)

## 项目工资资金的执行限制

[《保障农民工工资支付条例》第33条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=449)（国务院令第724号，2019年12月30日公布，2020年5月1日起施行）对应 [WageFundProtection](../CnLaw/Semantics/Social/WagePayment/FundProtection.lean)。对查封、冻结、划拨，`prohibition_iff` 证明禁令成立的充要条件为该笔资金属于受保护的农民工工资专用账户资金或工资保证金、无法律另有规定，且目的并非支付为本项目提供劳动的农民工工资。即使用人单位相同，也按该笔工资对应的实际劳动项目判断。

法律另有规定时转由该法判断。普通资金或本项目相应工资不因本条获得执行授权。缺少影响结论的事实时待核。划拨例按整数分记录，不计算可执行额。

[人社部发〔2020〕93号第1至5项](https://rst.ln.gov.cn/rst/zfxx/fdzdgknr/lzyj/rstgfxwj/qtwj31/2025091216410127021/index.shtml)用于界定输入。须先核定具体资金性质。冻结或划拨时，法院认定专户资金同时明显超出工程施工合同约定和足额支付本项目农民工工资所需全部人工费，或保证金超出主管部门公布的存储规定的，超出部分另行判断。预冻结、解除监管、执行异议和保函兑付均不在模型内。通知本身不作为“法律另有规定”输入。

## 工程项目欠薪的先行垫付与清偿

《保障农民工工资支付条例》由国务院令第 724 号于 2019 年 12 月 30 日公布，自 2020 年 5 月 1 日起施行。入库正文共 64 条，以国家行政法规库为准。与中国政府网公布本逐条对照，仅有章名排版和部分列项括号字形差异，第 29、30 条的正文及段落一致。 [国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=449) · [中国政府网公布本](https://app.www.gov.cn/govdata/gov/202001/07/452792/article.html) · [语料快照](../corpus/migrant_worker_wage_payment_regulation.md)

| 法条 | 规则及输入边界 | Lean 声明 |
|---|---|---|
| 第 29 条第 2 款 | 须查明建设单位未按合同约定及时拨付工程款，并且该迟延导致相关农民工工资拖欠。法定限额是同一工程未结清的工程款，应垫付额取该限额与相关欠薪额的较小值。假定足额垫付后，未覆盖部分仍为欠薪。 | `assessArt29`、`art29_bounded_and_conserves`、`art29_balance_shortfall`、`art29_balance_covers`、`art29_zero_balance`、`art29_one_fen_boundary` |
| 第 30 条第 1、3 款 | 分包单位对所招用农民工的工资支付负直接责任。查明分包单位拖欠该工资后，施工总承包单位先行清偿核定的欠薪，再依法追偿。本模型核验第 3 款的清偿额，并在结果中标示先清偿、后依法追偿。不套用第 29 条限额，不判断实际支付或追偿资格，也不计算追偿金额。 | `assessArt30`、`art30_clears_full_wages` |

金额按整数分输入，两个入口分别判断。足以确定不触发该款（该款要件被排除或已核定欠薪为零）时返回不触发，其余关键事实缺失时返回待核，不把未知事实当作否或把未知金额当作零。两个入口都可针对同一项目分别核验，不表示两个主体应付金额可直接相加或欠薪可重复受偿。本模型不认定证据、因果关系、结算口径、责任竞合或追偿请求是否成立，不涵盖第 30 条第 4 款的转包情形及第 36、37 条的其他清偿事由。 [Lean 模型](../CnLaw/Semantics/Social/WagePayment/ConstructionWageAdvance.lean) · [议题 #341](https://github.com/lean-cn-law/lean-cn-law/issues/341)

已查明建设单位未按约及时拨款导致欠薪 100,000 元。未结清工程款为 60,000 元时，应垫付 60,000 元，足额垫付后仍有 40,000 元未覆盖。未结清工程款为 120,000 元时，法定限额仍为 120,000 元，但应垫付额为 100,000 元。 [验收定理](../CnLaw/Semantics/Social/WagePayment/ConstructionWageAdvance.lean)

法释〔2026〕12 号自 2026 年 6 月 30 日起施行，第 8 条明确法院依法支持依据条例第 29、30、36、37 条提出的相应工资请求，并未另定第 29 条限额。最高人民法院建设工程施工合同纠纷典型案例二中，总包与分包尚未进行工程结算，法院仍支持劳动者向分包和总包主张已查明的欠薪。最高人民法院治理欠薪典型案例三中，法院判令建设单位在欠付工程款范围内先行垫付，该案另涉及代位诉讼中的受偿顺位，本模型不作顺位裁判。这是现行规则核验，不新增缺陷或修法建议。 [建工解释（二）第 8 条](https://www.court.gov.cn/zixun/xiangqing/504221.html) · [建工典型案例二](https://www.court.gov.cn/zixun/xiangqing/504211.html) · [治理欠薪典型案例三](https://www.court.gov.cn/zixun/xiangqing/518671.html)

## 工伤职工生活护理费的三级计发标准

[《工伤保险条例》第三十四条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610)采用国务院令第 586 号修订、2011 年 1 月 1 日起施行的[两款原文](../corpus/work_injury_regulation_article_34.md)。第一款规定，工伤职工已评定伤残等级，且经劳动能力鉴定委员会确认需要生活护理的，由工伤保险基金按月支付。第二款以生活自理能力确定比例。生活完全不能自理、生活大部分不能自理、生活部分不能自理分别按统筹地区上年度职工月平均工资的 50%、40%、30% 计发。基数为 9,000 元时，每月分别为 4,500、3,600、2,700 元。

[模型](../CnLaw/Semantics/Social/WorkInjury/LivingCare.lean)以工伤事实已确定为前提。尚未核实伤残等级已评定、未取得委员会确认、护理等级或工资缺失时，金额待核。零基数也按数据异常待核。工资按分输入，结果精确保留到十分之一分，不预设取整规则。护理依赖程度和工资中任一项提高、另一项不变或提高时，金额不会下降。[Issue #501](https://github.com/lean-cn-law/lean-cn-law/issues/501)

## 广东工伤离职时的两项一次性补助

[《广东省工伤保险条例》](https://rsj.gz.gov.cn/zcfg/flfg/content/post_9333933.html)按2019年5月21日修正文本核验，[修改决定](https://www.gdpc.gov.cn/gdrdw/attachment/0/16/16897/167218.pdf#page=23)自2019年7月1日起施行。限已确认适用该版本、正常参保缴费、无第38条停待遇事由且离职事实已核实的职工。

- 第31条要求五、六级职工本人提出解除或终止劳动关系。第32条第2款要求七至十级职工劳动、聘用合同终止或依法解除劳动关系，并排除享受基本养老保险待遇或死亡的情形。该款的排除条件仅在此分支判断。
- 工伤保险基金付一次性工伤医疗补助金，单位付一次性伤残就业补助金，工伤保险关系终结。按五至十级顺序，两项月数分别为 10/50、8/40、6/25、4/15、2/8、1/4。不含第32条第1款的一次性伤残补助金。
- 第64条第1款第（一）项、第2款及第33条分别核算本单位事故伤害或患职业病前的本人工资和离职前的月均缴费工资。各取此前十二个月窗口内的缴费工资总额除以实际缴费月数，按各自适用的全省上年度职工月平均工资的60%保底、300%封顶。单位所在地地级以上市均资更高时改用市标。两项补助共用两次核算中的较高值。

输入须另核年度、窗口和事实。月数超出1至12、总额或任一均资为零时不计算。结果用有理数分表示，不设实付舍入规则。未能计算不推定无权，第55、56条的欠缴、补缴及少报差额另核。[Lean](../CnLaw/Semantics/Social/WorkInjury/GuangdongInjuryExit.lean) · [#820](https://github.com/lean-cn-law/lean-cn-law/issues/820)

## 七至十级工伤一次性伤残补助金

[《工伤保险条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=610)（国务院令第586号修订，自2011年1月1日起施行）第37条第（一）项 `[1, 1]`、第64条第2款 `[2]` 对应 `CnLaw.Semantics.WorkInjuryDisabilityGrant`。工伤及等级由外部核定。`month_schedule` 核对七、八、九、十级分别由工伤保险基金按13、11、9、7个月本人工资支付。第37条第（二）项的医疗和就业补助不在计算范围内。

`assess` 接收等级、事故伤害或患职业病前12个月平均月缴费工资 w、统筹地区职工平均工资月额 a。两项工资以分输入，缺项或零值待核（`pending_iff`，零值是数据校验约定）。`baseFifths` 以五分之一分为单位取 min(15a, max(3a, 5w))，再乘月数，不设舍入规则。`floor_grant`、`middle_grant`、`capped_grant` 覆盖两端等号。`wage_monotone` 固定地区均资与等级证明金额随 w 不减，`grade_strict` 固定两项正工资证明等级数字越小金额越高。

## 劳动能力鉴定专家组人数与作出结论的期限

[《工伤保险条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610)（国务院令第586号修订，2011年1月1日起施行）[第25条](../corpus/work_injury_regulation_article_25.md)第1款要求设区的市级劳动能力鉴定委员会从自建医疗卫生专家库中随机抽取3名或5名相关专家。这里只核不同专家的人数。专家组提出意见，第2款的计时区间是委员会收到申请至作出结论，与提出意见、送达的日期分开。

对适用[《劳动能力鉴定管理办法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202507/t20250702_4139790.html)（第55号令，2025年7月1日起施行）的案件，依第10至12、14条核实输入。限收件时材料完整、未视为放弃且未终止的情形。第10条列明伤病情复杂、涉及医疗卫生专业较多的情形。须分别查明延长是否必要、是否实际延长30日。被鉴定人因故不能按时参加鉴定，经委员会同意调整现场鉴定时间的，依第12条另计已核实的顺延日数。

无顺延时，第60日仍及时。第61至90日须两项延长事实均成立才及时，任一已否定即逾期，其余待核。第91日逾期。顺延使两道上限同量后移。确认无顺延填零，日期缺失、倒置或顺延不明则期间待核。人数未知只使人数一项待核。抽4名专家、第55日作出结论，仅人数不合规。此为规则核验，不作缺陷认定。 [模型与证明](../CnLaw/Semantics/Social/WorkInjury/Assessment.lean)

## 一级至四级工伤职工退休后的待遇差额

《工伤保险条例》第35条第（三）项适用国务院令第586号修订文本，自2011年1月1日起施行。节录第35条全条，骨架定位为第1款第（三）项 `[1, 3]`。模型以已核定的工伤伤残等级、是否达到适用退休年龄并依法办妥退休手续、原月伤残津贴及同一给付期核定的月基本养老保险待遇为输入。《社会保险法》第40条同样规定停发伤残津贴、享受基本养老保险待遇和由工伤保险基金补差。本模型不推算退休日期、劳动合同终止时点、养老金领取资格或两项金额。[国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610) · [第586号令](https://www.moj.gov.cn/pub/sfbgw/zcjd/201012/t20101224_389943.html) · [第35条节录](../corpus/work_injury_regulation_article_35.md) · [《社会保险法》第40条](../corpus/social_insurance_law.md)

适用时停发原伤残津贴。工伤保险基金仅补足基本养老金低于原伤残津贴的差额，合计是两者中的较高额。必要事实未查明则待核，已查明等级或退休事实不符合适用前提则不适用本项。定理穷尽适用、待核及不适用三种分支，并以整数分核验等额、相差一分和零金额边界。原月伤残津贴为5,000元时，月基本养老金为4,200／5,000／5,500元，基金补差分别为800／0／0元，合计分别为5,000／5,000／5,500元。此为规则核验，不认定法规缺陷。[模型与定理](../CnLaw/Semantics/Social/WorkInjury/RetirementSupplement.lean) · [认领 #350](https://github.com/lean-cn-law/lean-cn-law/issues/350)

## 非因工病休的医疗期额度与累计窗口

《企业职工患病或非因工负伤医疗期规定》（劳部发〔1994〕479 号，1994 年 12 月 1 日公布，1995 年 1 月 1 日起施行）全文九条以人社部规章 PDF 为准。入库时只移除页眉页脚并合并视觉换行，保留原文字词、标点与第 3 条的两项结构。 [人社部原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229611332535578.pdf#page=1) · [语料快照](../corpus/medical_leave_regulation.md)

| 法条 | 核验规则 | Lean 声明 |
|---|---|---|
| 第 3 条第（一）、（二）项 | 实际工作年限与在本单位工作年限分别输入，共决定六档医疗期。用精确年数比较，不向下取整。相邻档次的“以上／以下”用到同一数值，本模型不代替适用机关选定相等点的口径。恰满总工龄 10 年、恰满本单位 5 年，以及在适用第（二）项时恰满本单位 10、15、20 年，均转人工核定。 | `art3Band`、`art3_under_ten`、`art3_over_ten`、`art3_exact_total_ten` |
| 第 4 条 | 额度与观察窗口分别为 3／6、6／12、9／15、12／18、18／24、24／30 个月。同一窗口内多段已核定的病休时长精确相加。中途返岗的时段不计入，也不清零。累计达到额度即用满，少一个记账单位则未用满。 | `all_quota_window_pairs`、`assess_result`、`assess_return_to_work_keeps_balance`、`threshold_exact_and_one_unit_short` |

劳部发〔1995〕236 号第一部分说明从首次病休的第一天起累计，病休期间包含公休、假日和法定节日。核验器接受已据适用规则核定的窗口起止、病休记录和精确时长，不把自然月换成固定天数。跨边界病休须先核定窗口内部分再传入。按先后排列且不重叠的记录才能进入累计，缺少适用范围、工龄、窗口或完整台账均不视为零病休。地区特别规则、特殊疾病延长、跨窗口重启、病假待遇及解除劳动合同均不在模型判定范围。 [劳部发〔1995〕236 号全文](https://www.lg.gov.cn/zwfw/zdfw/sb/zcfg/content/post_2837855.html) · [广州市人社局对实施通知的说明](https://rsj.gz.gov.cn/zmhd/cjwt/ldbz/content/post_10319021.html)

验收算例中，实际工作 8 年、本单位工作 2 年，适用医疗期 3 个月、观察窗口 6 个月。窗口内先病休 1 个月，返岗后再病休 2 个月，累计 3 个月恰好用满额度。这是现行一般规则的核验，不新增缺陷或修法建议。 [Lean 模型与证明](../CnLaw/Semantics/Social/LaborContract/MedicalLeave.lean) · [议题 #351](https://github.com/lean-cn-law/lean-cn-law/issues/351)

---

## 跨统筹地区转移基本医疗保险关系

[《社会保险经办条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第765号，2023年8月16日公布，2023年12月1日起施行）第13条前两款分别规定两种制度内转移。[Lean 模型](../CnLaw/Semantics/Social/MedicalInsurance/Transfer.lean)以已确认的参保关系为前提，第3款的跨制度转移另依规定。

| 条款 | 跨统筹地区的事实 | 关系转移的效果 |
|---|---|---|
| 第1款，职工医保 | 就业 | 随同转移 |
| 第2款，城乡居民医保 | 迁移户籍或者变动经常居住地，任一项成立即可 | 可以按照规定随同转移 |

每项事实单独核实是否跨统筹地区。区内迁户加上跨区出差，不能拼成跨区迁户。居民两项均否定才判定本款未触发；一项未明且另一项未获肯定时保留未决。职工跨区就业事实未明时同样保留未决。未触发仅限所查条款。

**办理边界。** [《基本医疗保险关系转移接续暂行办法》](https://www.nhsa.gov.cn/art/2021/11/26/art_37_7408.html)（医保办发〔2021〕43号，2021年12月1日起实施）第2、5条所称职工医保参保人员不含退休人员。跨区就业者在转出地已中止参保、在转入地按规定参加职工医保的，应申请接续。对因户籍或常住地变动跨区流动的居民，原则上当年度在转入地不再办理，按转入地规定参加下一年度居民医保后可申请。模型沿用条例的“经常居住地”，不推定其与办法的“常住地”在个案中等同，也不判断申请、办结或待遇。

## 用人单位欠缴社会保险费的滞纳金与罚款

[《社会保险法》第 86 条](../corpus/social_insurance_law.md)采用 2018 年 12 月 29 日修正生效的版本，已核对[政府公布文本](https://www.gsjn.gov.cn/zfxxgk/zfbmxxgk/rsj/fdzdgknr/xyxx/art/2023/art_afe662ed845c4c48b09eff9616d75f61.html)。[SocialInsuranceArrears](../CnLaw/Semantics/Social/SocialInsurance/Arrears.lean)适用于已确认用人单位未按时足额缴费且欠缴本金不变的期间（`source_valid`）。

| 法定后果 | 核验规则 | 定理 |
| --- | --- | --- |
| 滞纳金 | 自欠缴之日起按日加收万分之五。以万分之一分为单位，`lateFee` 返回欠缴本金（分） × 计收天数 × 5，保留不足一分的部分。 | `lateFee_exact`、`one_fen` |
| 行政罚款 | 社会保险费征收机构责令限期缴纳或者补足后，逾期仍不缴纳，`fine` 才返回有关行政部门适用的欠缴本金 1 至 3 倍闭区间。未责令、期限未届满或按期履行均不触发。 | `fine_range_iff`、`fine_notTriggered_iff` |
| 待核 | 本金缺失或为零时两项均待核。天数缺失或为零时滞纳金待核。责令履行状态不明时罚款待核。 | `lateFee_pending_iff`、`fine_pending_iff` |

欠缴 10,000 元计收 10 日，滞纳金为 50 元。限期未届满时不触发罚款，逾期仍未缴纳时罚款区间为 10,000 至 30,000 元（`ten_days_example`）。模型不推算期限、舍入金额或选定罚款倍数。

---

## 领取失业保险金期间的职工医保

[《社会保险法》第 48 条第 1、2 款](../corpus/social_insurance_law.md)采用 2018 年 12 月 29 日修正并生效的版本，已与[市场监管总局公布文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)逐字核对。[Lean 模块](../CnLaw/Semantics/Social/UnemploymentInsurance/MedicalInsurance.lean)用 `sources_valid` 核验两款的位置和效力标记。

| 依据 | 同一期间的核验结果 | 定理 |
| --- | --- | --- |
| 第 1 款 | 失业人员领取失业保险金期间，参加职工基本医疗保险并享受基本医疗保险待遇。 | `coverage_iff` |
| 第 2 款 | 失业保险基金全额支付核定应缴的基本医疗保险费，个人缴费为零。已核定的 0 分和 1 分均按原额处理。 | `fund_pays_full_premium`、`zero_or_one_fen` |
| 事实边界 | 领金事实不明则待核。确认不在领金期间时，本条不适用，其他医保权益和缴费责任另行判断。已确认领金但金额不明时，仅基金支付额待核。 | `receipt_needs_review_iff`、`outside_period_iff`、`pending_amount_iff` |

`monthly_400_yuan` 核验当月领金且应缴 40,000 分时，基金支付 40,000 分，个人缴纳 0 分。领金状态与应缴金额由外部核定。模型不计算领金资格、缴费基数、费率或医疗费用报销额。

## 离境定居后职工基本养老保险个人账户的保留与一次性支付

[《社会保险法》第 14 条语料](../corpus/social_insurance_law.md)复用 2018 年 12 月 29 日修正生效的版本，已与[国家税务总局公开文本](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5192937/content.html)逐字核对。[《实施〈中华人民共和国社会保险法〉若干规定》语料](../corpus/social_insurance_law_implementation.md)锁定[文化和旅游部转载的人社部令第 13 号正文](https://www.mct.gov.cn/preview/whhlyqyzcxxfw/zhgl/202105/t20210513_924442.html)，2011 年 6 月 29 日公布、7 月 1 日起施行，收录正文引言与第 1 至 30 条，不含公布令和页面附加内容。第 6 条第 1 款的程序也与[嘉峪关市人社局转载](https://www.jyg.gov.cn/rsj/zwxxgk/zc/xzfg/cxjmshbx/art/2022/art_1b39cf5c3a8342d7ad7a3612242a83cd.html)交叉核对。形式化见 [AccountAbroad.lean](../CnLaw/Semantics/Social/Pension/AccountAbroad.lean)。

| 条款 | 模型结论 | 证明 |
| --- | --- | --- |
| 法第 14 条、规定第 6 条第 1 款前两句 | 职工基本养老保险个人账户不得提前支取。达到法定领取基本养老金条件前离境定居，默认保留个人账户。仅离境而未丧失国籍的，不能走本条的一次性支付路径。 | `sources_valid`、`out_of_scope`、`retain_if_nationality_kept` |
| 规定第 6 条第 1 款后两句 | 丧失中华人民共和国国籍后，本人在离境时或离境后书面提出终止申请。经办机构收到申请后须书面告知保留账户的权利及终止关系的后果，之后须由本人书面确认。已核实某一步未完成的，账户仍保留。 | `retain_if_no_application`、`retain_if_no_notice`、`retain_if_no_confirmation` |
| 规定第 6 条第 1 款末句 | 已核实适用范围、国籍及完整程序，且储存额已核定的，模型才返回终止职工基本养老保险关系并向本人一次性支付全部储存额。零分和一分均按核定值处理。 | `terminate_and_pay_iff`、`zero_or_one_fen` |
| 事实输入层 | 按参保、离境定居、离境时的领取资格、本次核验时是否仍未达到领取条件且未开始领取待遇、国籍和文书顺序核对。走到某一步时该事实未核实则返回待核，不当作已核实不成立。金额仅在可进入支付分支时影响结论。 | `needs_review_iff` |

**验收算例。**离境定居前未达到领取条件、本次核验时仍未达到领取条件且未开始领取待遇，已丧失国籍，账户有 80,000 元。仅有本人书面申请，且确定尚未书面告知和确认时，不终止、不支付。经办机构书面告知并由本人书面确认后，模型返回终止关系并一次性支付 8,000,000 分，即 80,000 元。见 `application_only_retains_80000_yuan` 与 `notified_and_confirmed_pays_80000_yuan`。

**边界。**资格锚定离境定居时，并非只判断是否达到法定退休年龄。模型不计算年龄或缴费资格、待遇或利息，也不认定国籍或文书真伪。本次核验时已达到领取条件或已开始领取待遇的，模型返回不适用。这是本模块的范围限制，不是给第 6 条新增法定条件。死亡继承、其他参保群体的离境处理与规定第 3 条的另一条终止路径也不在范围内。保留账户不是核定养老金待遇。渐进式延迟退休及最低缴费年限属于资格判断，《社会保险经办条例》第 18 条调整通常的养老金申领，均未替代本处第 6 条的书面程序。本专题只核验现行规则，不新增缺陷记录或修法建议。[延迟退休决定及所附办法第 2 条](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202501/t20250102_3979012.html) · [社会保险经办条例第 18 条](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html) · [福建省人社厅关于失籍后申请的答复](https://rst.fujian.gov.cn/wz/cjwt/czzgly/202311/t20231113_6294781.htm)

## 上海特殊工种提前退休的工作年限合并

上海市人力资源和社会保障局 2026 年 7 月 24 日印发的[沪人社规〔2026〕16 号](https://www.shanghai.gov.cn/gwk/search/content/t0035_1443100)属于行政规范性文件。[正文第一部分第（二）项](../corpus/shanghai_enterprise_pension_notice.md#L17)对应无条号节点路径 `[1, 2]`。[模型](../CnLaw/Semantics/Social/Pension/ShanghaiSpecialWorkDuration.lean)限于参加企业职工基本养老保险、按特殊工种提前申领的情形。依第一、五部分，待遇领取地须确认为上海，申领手续办理日须在 2026 年 8 月 16 日至 2031 年 8 月 15 日之间（含首尾两日）。

**上位依据与权限边界**　[全国人大常委会关于实施渐进式延迟法定退休年龄的决定第四项及所附国务院办法第八条](../corpus/gradual_retirement_decision.md#L19)自 2025 年 1 月 1 日起施行。决定允许国务院补充、细化，办法保留符合条件的特殊工种职工申请提前退休的路径。两处均未直接授权上海另定工种目录或规定跨工种算法。此处仅按上海通知核验本地口径。

选择合并时，按已核实且互不重复的实际工作整月汇总。高空和特别繁重体力劳动为 120 个月，井下和高温为 108 个月，其他有害身体健康工种为 96 个月。同档先合计，跨档再相加。`longest_standard` 证明总月数须为正且达到每个有实际工作记录的档次所要求的月数，等价于取其中最长门槛。这里不计第一部分第（一）项所涉折算工龄，不推定不足整月的处理方式。

日期无效、日期或领取地未知时待核。确认异地或超出版本期则不适用。在适用范围内，任一档分类、去重或月数未核清均待核，确认未从事填零，三档全零未达标。工种认定、年龄、最低缴费年限及最终资格另核。[认领 #529](https://github.com/lean-cn-law/lean-cn-law/issues/529)

## 上海工伤辅助器具异地配置与更换

[《上海市工伤保险辅助器具配置管理实施办法》](https://rsj.sh.gov.cn/tshbx_17729/20241220/t0035_1429542.html)（沪人社规〔2024〕23号）第二、七、二十四条。限上海认定工伤、因日常生活或就业需要且已确认配置需要的外省市办理场景。有效期为 2024-11-30 至 2029-11-29（含首尾）。施行前已确认、需要配置或达到最低使用年限后需要更换的也适用。适用期、确认及更换手续由外部核实。先排除第十三条第二款规定的最低使用年限内因质量、服务或本人使用不当而维修、更换的费用。

| 条文 | 模型与证明 |
| --- | --- |
| 第十四、十五条 | 假牙应在本市定点医疗机构配置，`dentures_separate` 留待另核。`eligible_iff` 要求异地长期居住、常驻异地工作、异地转诊转院至少一项成立，且市社保经办机构同意、外省市机构协议资格已核实为真。 |
| 第十五、十六条 | `standard_iff` 对符合其余规定的普通费用原样传递适用的上海目录标准（分），缺值仍为空，不计算实付额。第十三、二十二条的基金支付及应参未参、未按规定缴费期间的用人单位支付另核。 |
| 第二十条 | `noncontracted` 判定在非协议机构配置由本人承担。`unknown_provider` 对资格未知留待核实。`contracted_charges` 区分协议机构违规擅自超出配置项目范围和最高限额标准（机构承担）与本人要求超出（本人承担）。按已归类的费用判断，不拆分差额，单项超出或归因不清留待复核。 |

[Lean](../CnLaw/Semantics/Social/WorkInjury/ShanghaiAwayDevice.lean)

## 深圳工资支付的收款人

[《深圳市员工工资支付条例》](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)第四次修正决定于 2025 年 12 月 5 日公布施行。条例最初自 2004 年 12 月 1 日起施行（第六十条）。[第十六条模型](../CnLaw/Semantics/Social/WagePayment/ShenzhenWageRecipient.lean)以已核实本版本、第二条主体范围（排除公务员、参照公务员管理的人员等）和第三条工资范围为前提。

- 第一、二款以员工本人为收款人。委托银行发放时，核对账户持有人与员工是否为同一人（`bank_iff`）。
- 第三款第一、二句分别核验本人在工资支付表上签收（`personal_cash`）和他人代领授权（`proxy_iff`）。代领须员工因故不能亲领，且已提供指向该代领人的书面授权委托。仅口头委托按无书面授权处理（`no_written_authority`）。`cash_only_iff` 比较同一人代领与其个人账户入账，不判断代领签收手续。
- 第三款末句单独核验死亡后领取人的继承人或受遗赠人资格（`after_death_iff`）。资格由外部核实，不凭生前授权推定，也不判断分配份额及银行办理手续。

## 上海长护险的照护方式与基金份额

[《上海市长期护理保险试点办法》](https://www.shanghai.gov.cn/202602bgtwj/20260122/83a46aaeed2448e4a54666ceb3d663df.html)（沪府办规〔2025〕19号，2025 年 12 月 27 日印发）第 26 条规定的有效期为 2026 年 1 月 1 日至 2027 年 12 月 31 日，含首尾日。按费用发生的公历年判断。第 17 条允许市医保局会同有关部门调整待遇，报市政府批准后公布执行。须另行确认当日仍适用原定标准。

| 条文 | 服务形式 | 评估等级 | 原定每周安排 | 基金比例 |
|---|---|---|---|---|
| 第 14 条 | 居家上门 | 二至六级 | 二、三级 3 次，四级 5 次，五、六级 7 次，每次 1 小时 | 90% |
| 第 15 条 | 社区日间 | 二至四级 | 二、三级 3 天，四级 5 天 | 85% |
| 第 16 条 | 养老机构 | 二至六级 | 保基本类养老机构入住条件另查 | 85% |

[Lean 模型](../CnLaw/Semantics/Social/MedicalInsurance/ShanghaiCarePayment.lean)逐笔判断等级和基金份额。第 13 条待遇资格、费用发生时评估有效性、本市定点资格和服务合规性分别输入。先按协议支付标准核定计费基数，拆开不同归属的费用。服务安排仅供核对，模型不推算服务单价、频次额度、五六级连续居家照护的加时或现金补助，也不认定入住资格。

第 18 条四项中，费用应由工伤保险基金支付、第三人负担、公共卫生负担或发生在境外，任一项成立即排除，多个原因并存也一样。长护险支付零不决定其他主体最终承担多少。其余费用按第 19 条核对本市定点记账路径，范围内由机构记账、基金按规定支付、个人自付余款，定点机构提供的不合规服务费用由参保人员自行承担。版本外、已调整或无排除但不属本市定点路径时返回 `none`，第 23 条长三角延伸结算另查。

`positive_iff` 与 `zero_iff` 区分正支付、零基数、条件不符和法定排除。`split_exact` 证明合规范围内两份之和等于基数。输入整数分，输出百分之一分，1 分对应 90 或 85 个单位，不设舍入规则。[认领 #750](https://github.com/lean-cn-law/lean-cn-law/issues/750)

## 上海企业职工过渡性养老金的两段计发与进位

沪人社规〔2026〕16 号是上海市人力资源和社会保障局于 2026 年 7 月 24 日印发的行政规范性文件。国发〔2005〕38 号第六部分要求省级人民政府制定具体过渡办法，本模型不把上海公式推广至其他地区。锁定语料收录通知第一至第五部分正文，不含基础养老金附件。通知的中文分段编号在无条号正文节点中按 `[1]` 至 `[5]` 定位，不转写为“第一条”至“第五条”。[市政府原文](https://www.shanghai.gov.cn/gwk/search/content/t0035_1443100) · [市人社局原文](https://rsj.sh.gov.cn/tshbx_17729/20260813/t0035_1443100.html) · [国务院决定](https://fgk.chinatax.gov.cn/zcfgk/c102440/c5193739/content.html) · [固定语料](../corpus/shanghai_enterprise_pension_notice.md) · [Lean 模型](../CnLaw/Semantics/Social/Pension/ShanghaiTransitionalPension.lean) · [认领 #362](https://github.com/lean-cn-law/lean-cn-law/issues/362)

| 通知位置 | 模型核验 |
|---|---|
| 第三部分第 1 段，参照第一部分 | 待遇领取地确认为上海、满足企业职工基本养老金申领条件，并在 1992 年底以前参加工作。资格和待遇领取地由外部核定，不能仅凭户籍、参保地或工资金额推定。 |
| 第三部分第 2、3 段 | 第一段月额为申领时上年度上海全口径城镇单位就业人员月平均工资 × 本人经核定的 1992 年底以前视同缴费年限 × 1.2%。第二段月额为申领时 1993–1997 年对应的“虚账实记”总额 ÷ 120。依法补缴的，采用补缴后核定的对应总额，不以个人账户总余额代替，也不反推记账金额。 |
| 第四部分 | 两段先精确相加，再对过渡性养老金合计额见分进角。已是整角则保持不变。不计算基础养老金或个人账户养老金。 |
| 第五部分 | 闭区间为 2026 年 8 月 16 日至 2031 年 8 月 15 日，判定用办理申领手续日期，不用首个发放月。沪人社规〔2021〕32 号和〔2021〕27 号在生效日废止，本模型不回推旧版本，也不对期满后办理申领手续的案件适用本版本。 |

金额输入用整数分，年限输入用万分之一年表达已经核定的值。第一部分提到剩余月数折年保留四位小数，但本模块不从原始月数推定核定年限或精度规则。计算以固定正分母保留不足一分的中间值，将见分进角建模为把精确合计向上取到整角。通知没有另外给出先将合计处理到整分的步骤，本模型不假定该步骤，也不声称验证了经办系统的中间精度。关键事实未核定、日期不合法或工资为零时返回待核。已知不适用区别于待核，已核定的年限或“虚账实记”为零也区别于缺失。

市人社局同期政策问答核对了申领年龄、最低缴费年限改依国家规定及新旧文件的切换日期。2026 年 9 月 11 日的计发问答重申两段计算、折年保留四位小数及见分进角，未另定过渡性养老金不足一分时的中间精度。[官方政策问答](https://rsj.sh.gov.cn/tzcjd_17352_17352/20260814/t0035_1443109.html) · [官方计发问答](https://rsj.sh.gov.cn/tyljjfbf_17557/20260911/t0035_1443673.html)

验收例固定 5 整年、适用月均工资 12,000 元、“虚账实记”总额 24,006 元，两段分别为每月 720 元和 200.05 元，合计 920.05 元，见分进角后为 **920.10 元/月**。Lean 核验两段精确性、整角与一分钱边界、适用日期两端、地域及缺失事实，不登记为缺陷。

## 职工个人账户养老金的计发月数

国发〔2005〕38号《国务院关于完善企业职工基本养老保险制度的决定》2005 年 12 月 3 日发布实施。模型只复算第六部分第二段的个人账户养老金月标准。正文取自中国政府网，附件中的 31 组数据逐项对照国务院原附表与中山市人社局转载的广东实施文件附表。骨架把无条号正文登记为一个节点，目标段落为正文的第 10 段。Lean 的查表数据由锁定的 Markdown 附表生成。 [中国政府网原文](https://www.gov.cn/zhengce/zhengceku/2008-03/28/content_7376.htm) · [国务院原附表](https://www.gov.cn/zhengce/zhengceku/2008-03/28/W020230524580341594488.jpg) · [中山市人社局转载](https://hrss.zs.gov.cn/zcfg/shbx/content/post_1192715.html) · [语料](../corpus/employee_pension_decision.md)

| 法条与核验范围 | Lean 接口与证明 |
|---|---|
| 附件《个人账户养老金计发月数表》。查到计发月数当且仅当整岁年龄在 40 至 70 周岁内，查到的除数恒为正。首末行分别为 233、56 个月。 | `scheduleMonths?`、`scheduleMonths_none_iff`、`scheduleMonths_pos`、`schedule_endpoints` |
| 第六部分第二段。月标准是已核定的储存额（整数分）除以查到的计发月数，保留精确有理数。零元与一分钱储存额均是数值事实，不等同于缺失。 | `monthlyStandard`、`monthlyStandard_of_schedule`、`monthlyStandard_zero_and_one_fen` |
| 缺少已核定的年龄或储存额、非整岁及超出范围时返回待核。不作截断、舍入、插值或外推。 | `monthlyStandard_none_iff` |

同为 139,000 元储存额，60 周岁对应 139 个月、1,000 元/月，62 周岁对应 125 个月、1,112 元/月。由 `same_balance_examples` 复核。适用该表与退休年龄由调用方先核实，2025 年 1 月 1 日起施行的渐进式延迟退休及其弹性安排不由本模型推算。不计算基础养老金、过渡性养老金或发放期限，也不将待核归为漏洞。 [渐进式延迟退休决定](../corpus/gradual_retirement_decision.md) · [计发月数不等于领取期限](https://www.cqspb.gov.cn/bm/qrlsbj_63800/bmzn_63827/sbfw_63828/202112/t20211201_10058898.html) · [Lean 模型](../CnLaw/Semantics/Social/Pension/EmployeePensionPaymentMonths.lean)

## 难产与多胞胎产假叠加

《女职工劳动保护特别规定》第 7 条第 1 款（国务院令第 619 号，2012 年 4 月 28 日公布施行）。[国家行政法规库](https://xzfg.moj.gov.cn/front/law/detail?LawID=343) · [语料](../corpus/women_workers_protection.md#L29) · [Lean 模型](../CnLaw/Semantics/Social/LaborContract/MaternityLeave.lean)

以适用本款、难产与否及同次生育婴儿数均已查明为前提。模型将两处增加产假的规定分别适用，条件同时满足时累加。

| 规则 | 定理 |
|---|---|
| 普通单胎 98 天。难产加 15 天，与婴儿数无关。同次生育从第二名婴儿起每名再加 15 天。 | `singleton`、`difficult_adds_fifteen`、`additional_infant`、`twins` |
| 产前已休 0 至 15 天只从基础天数中扣除。已休与剩余之和等于总天数。 | `prenatal_within_base`、`prenatal_conservation` |
| `totalDays` 仅在婴儿数为零时返回空值。`remainingDays` 还排除超过 15 天的产前份额。空值表示本模型不计算。 | `total_none_iff`、`remaining_none_iff` |

不涉及第 2 款流产假、地方延长假或生育津贴。

## 法院调解何时生效

[民事诉讼法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)第 99–102 条（2023 年修正，2024 年 1 月 1 日施行）与[民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)第 149、151 条（2022 年修正，2022 年 4 月 10 日施行）。[Lean 模型](../CnLaw/Semantics/Procedural/CivilProcedure/CourtMediation.lean)限法院调解的双方当事人，协议的自愿性与合法性已核定。统一日期基准，尚未完成的签收或签章与第 0 日完成分开。法条锚点由 `sources_live` 核对，司法解释另核官方文本。

| 依据 | 条件与结论 | 定理 |
|---|---|---|
| 法第 100 条，解释第 149 条 | 调解书已依法制作且须签收生效。缺任一签收即待定，双方签收后取较晚日，交换双方不影响结果。 | `pending_receipt`、`last_receipt`、`parties_symmetric` |
| 法第 101 条 | 离婚和好、维持收养关系、即时履行或其他已确认可免制的情形，法院实际选择免制时须记入笔录。双方、审判人员和书记员均签名或盖章才生效。 | `omitted_iff`、`all_four`、`missing_mark` |
| 解释第 151 条 | 各方约定签章生效，法院先审查确认，可入笔录或将协议附卷。签章齐备后即生效，后来拒收依请求另制的调解书不影响原效力。 | `agreed_iff`、`annex_difference`、`later_refusal` |
| 法第 102 条 | 未达成协议或普通签收路径向任何一方送达之前反悔，应及时判决。 | `must_judge` |

签章日期仅录入完成所需先行程序后的事实。所选路径的前提欠缺时提示另核，模型不推断协议无效。单方已经签收后发生反悔、诉外调解协议的司法确认均在范围外。

## 支付令多项请求的异议与申请执行

[《中华人民共和国民事诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，[2024 年 1 月 1 日起施行](https://www.court.gov.cn/xinshidai/xiangqing/410562.html)）与[《最高人民法院关于适用〈中华人民共和国民事诉讼法〉的解释》](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，[2022 年 4 月 10 日起施行](https://www.court.gov.cn/zixun/xiangqing/353731.html)）。[Lean 模型](../CnLaw/Semantics/Procedural/CivilProcedure/PaymentOrderClaims.lean)限同一申请、同一债权债务关系、单一债务人、已送达且可逐项处理的请求。可分性是模型限制。解释第 433 条另涉多个债务人。

| 依据 | 输入及效果 | 定理 |
|---|---|---|
| 法第 85、86 条、第 227 条第 2、3 款 | 收到当日收件后记作第 0 日，次日为第 1 日。第 15 日仍在期内。依法核定末日休假、获准顺延所增日数及交邮在途处理后输入。观察日须晚于末日才能申请执行。 | `last_day`、`late`、`before_expiry` |
| 解释第 431、436、437 条 | 债务人向其他法院起诉、口头或逾期异议均不能替代期内书面异议。仅称无力清偿、请求延期或改变方式且不争执债务本身，不影响效力。异议不成立裁定驳回，裁定前获准撤回的按撤回处理。 | `ineffective`、`neutral_prepend` |
| 法第 228 条第 1 款，解释第 432、435 条 | 形式审查涉及不予受理、驳回申请、应终结程序或法院对发令条件有合理怀疑。按项输入已认定事由及终结裁定。只有期内书面异议成立项失效。 | `other_claims`、`lapsed_iff` |
| 法第 227 条第 3 款结合上述解释 | 期满仍未履行且无成立或待审异议的项可申请执行。已审结、期满未付的请求中，可申请执行项恰为失效项的补集。 | `may_apply_iff`、`complement`、`empty`、`two_claims` |

输入观察时点的完整记录，同一文书按项拆分，每项记录更新到最新审查状态。待审或尚未确定是否仅求宽限时保留待审。排除解释第 430 条的整体终结事由（包括债权人就同一关系另诉）、第 434 条担保关系另诉获受理、第 441 条撤销及其他整体障碍。假定其余执行条件具备，未计算申请执行期间、执行结果或法第 228 条第 2 款的转诉及申请人不同意转诉例外。

## 生育医疗费用手工报销与生育津贴的办结期限

[《社会保险经办条例》第 20 条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第 765 号，2023 年 7 月 21 日通过，8 月 16 日公布，12 月 1 日起施行）。[三款原文](../corpus/social_insurance_handling_article_20.md) · [Lean 模型](../CnLaw/Semantics/Social/MaternityInsurance/Deadline.lean)

第 1 款规定基金应付部分经审核后直接结算，模型排除此路径。第 2 款也涉及个人医疗费用，这里只取生育医疗费用。个人因特殊情况申请手工报销，经办机构审核收费票据、费用清单、诊断证明和病历资料，须在 30 个工作日内办结。第 3 款适用于参加生育保险的个人申领生育津贴，审核病历资料，期限为 10 个工作日。

两项均自经办机构收到申请之日起算。材料齐全（已提供或已依法调取）是本次核验的前提。适用版本、收件日是否计入和工作日历由外部核定。对仍未办结的申请，`overdue` 比较观察时点前已结束的计期工作日数与期限，达到上限即超期，包括末日结束后遇到休息日的情形。范围、材料或计数未确认时返回 `none`，不推定补正会重启计时。

## 工资保证金使用后的补足与换函

[《工程建设领域农民工工资保证金规定》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202204/t20220417_2679306.html)（人社部发〔2021〕65号，2021 年 8 月 17 日印发，2021 年 11 月 1 日起施行）正文第 1 至 29 条见 `corpus/construction_wage_guarantee.md`。依第 2、27 至 29 条，本模型只直接评价新开工工程及施行时尚未存储的在建工程。施行前按旧政策存储的保证金或保函沿用原规定。其他领域工程、工程担保公司保函及工程保证保险的参照执行和地方实施办法另行核实。

`CnLaw.Semantics.WageGuarantee.assess` 核验施工总承包单位第 20 条义务。以第 19 条实际支付为使用事实，区别于银行收到通知后的五个工作日支付期。一次使用、一次换函，记录至少覆盖至期限届满。工作日数由外部核定，即时履行可记 0。金额以分计。旧制、未使用、超额使用、零额新函或先提供后开立返回 `none`。缺少履行记录表示确认届满仍未履行。

- `cash_iff` 假定原已足额、无其他本金变动，按首次补足时点（未补足则取截止时点）的累计补入本金核验十个工作日内是否恢复应存额，不评价超存是否合法。
- `bank_iff` 要求十个工作日内提供与原函同范围、同金额的新函。范围同一性由外部核实。第 15 条初始最低担保额不能替代此处的相等条件。`residual_fails` 证明任何部分动用后的余额都不足。`superseded_iff` 单独核验已确认开立新函时原函即失效，不据此判断瑕疵文件是否构成新函或其他失效事由。

## 基本养老保险基金期货套保的用途和日终限额

《基本养老保险基金投资管理办法》（国发〔2015〕48号）于 2015 年 8 月 17 日印发，依第 72 条当日施行。调用方先核实该版本适用，包括核对第 39 条所涉调整，并确认属于第 2、34 条范围内的境内交易。[财政部原文](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201508/t20150824_1431696.htm) · [全国社保基金理事会转载](https://www.ssf.gov.cn/portal/zcfg/nbgzzd/webinfo/2021/12/1640743468474484.htm) · [第 38 条语料](../corpus/pension_fund_investment.md#L245) · [Lean 模型](../CnLaw/Semantics/Social/Pension/Futures.lean)

股指期货和国债期货交易均须独立查明是否仅以套期保值为目的、是否执行中国金融期货交易所套保管理有关规定。即使日终卖出持仓为零，仍核查这两项外部事实。每个交易日日终，以整数分输入仍持有的卖出合约价值与对应对冲标的账面价值。匹配、汇总及估值由外部核定。模型不跨日或跨无关标的轧差，也不引入第 37 条的被动超标调整期。

两类期货的 `cap` 均允许等额，多 1 分即超限（`equality_and_one_fen`）。账面价值为零时仅允许卖出合约价值为零。金额缺失或对应关系未核实时，限额待核。`assess` 仅在三项均满足时通过，任一项确定违反即不通过，其余待核（`assess_pass_iff`、`assess_fail_iff`、`assess_pending_iff`）。

对冲标的账面价值为 100 万元时，日终持有的卖出股指期货合约价值正好 100 万元，符合上限。再多 1 元就超限。纯投机交易即使只有 90 万元，金额虽在限内，用途仍不符合《基本养老保险基金投资管理办法》第 38 条。 (`stock_index_examples`)

## 哺乳期排班限制和多胞胎哺乳时间

《女职工劳动保护特别规定》（国务院令第 619 号）于 2012 年 4 月 28 日公布并施行。语料收录 16 条及附录，语义限第 9 条两款。[司法部国家行政法规库](https://xzfg.moj.gov.cn/front/law/detail?LawID=343) · [锁定语料](../corpus/women_workers_protection.md) · [Lean 模型](../CnLaw/Semantics/Social/LaborContract/BreastfeedingProtection.lean)

| 条款 | 核验规则 | 定理 |
|---|---|---|
| 第 9 条第 1 款 | 女职工哺乳未满 1 周岁婴儿时，用人单位不得延长劳动时间，也不得安排夜班。 | `applied_duties`、`one_infant_under_one` |
| 第 9 条第 2 款 | 每天在劳动时间内安排 1 小时。同次生育多胞胎且所哺乳婴儿均未满周岁时，每多实际哺乳 1 名加 1 小时，不按出生人数直接给时。已确认没有多胞胎加时时，有未满周岁且仍在哺乳的婴儿即安排基础 1 小时。 | `one_infant_under_one`、`multiple_birth_hours`、`no_multiple_birth_base_hour` |
| 两款适用边界 | 单名婴儿恰满周岁即不再触发。身份、实际哺乳对象或年龄未核实，以及需核实的多胞胎事实，不能当作不适用。 | `one_infant_at_or_above_one`、`all_at_or_above_one`、`unknown_worker_needs_review`、`unknown_nursing_facts_need_review`、`unconfirmed_multiple_birth_needs_review`、`mixed_age_bands_need_review` |

`assess` 接收已经核实的用人单位及女职工身份，以及实际哺乳婴儿的完整且不重复的已满月龄清单。12 从第一个周岁生日算起，不用固定天数近似。空清单表示确认没有哺乳，缺失清单则待核。多名未满周岁婴儿的同次多胞胎生育事实未核实，或清单横跨周岁边界且不能排除多胞胎加时时，哺乳时间待核，但保留第 1 款的两项排班禁令。同次生育与年龄是外部核实事实。算例中哺乳两名 10 个月大的双胞胎为 2 小时、哺乳一名 10 个月大的婴儿为 1 小时，两例均禁止延长劳动时间和安排夜班。模型不认定个案排班是否合规，不涉及产假、生育津贴或其他条款的保护。
---

## 《民法典》所有权保留买卖取回权、75% 悬崖与再出卖清算（`CnLaw/Semantics/CivilCommercial/Contracts/RetentionOfTitleSale.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 641、642、643 条）与 `corpus/sale_contract_interp.md`（法释〔2020〕17号第 26 条，2021-01-01 生效）。本专题为现行规则正面实现核验（10 条公开定理，与 `SaleInspectionPeriod.lean`、定金模块及担保物权编模块分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 641 条：所有权保留约定与登记对抗——未经登记不得对抗善意第三人，登记状态 × 第三人善意 → 对抗效力 | `canOpposeThirdParty`, `canOpposeGoodFaithThirdParty` | `art641_opposition_truth_table_concrete`, `art641_unregistered_good_faith_requires_registration` |
| 第 642 条第 1 款：取回权三类事由（未按约定付款经催告后合理期限内仍未支付／未按约定完成特定条件／不当处分）+ 造成损害 + 另有约定排除；第 2 款：协商取回与参照担保物权实现程序分流 | `RetrievalInput`, `hasRetrievalRight`, `RetrievalChoice`, `retrievalChoice` | `art642_retrieval_right_iff`, `art642_retrieval_grounds_concrete`, `art642_effective_right_and_route_concrete` |
| 买卖合同解释第 26 条第 1 款：已支付总价款 75% 以上（含本数）取回不予支持——精确整数双向悬崖 | `retrievalBarredBy75Percent`, `effectiveRetrievalRight` | `interp26_75_percent_cliff_concrete`, `interp26_75_cliff_iff_quarter_ratio` |
| 第 643 条第 1 款：回赎期限内消除取回事由可请求回赎（第 201 条次日起算口径，期限未定回赎存续）；第 2 款：到期未回赎可再出卖、回赎成功阻断再出卖，清算返还剩余与不足清偿分支及金额守恒 | `RedemptionInput`, `redemptionPossible`, `mayResellToThirdParty`, `ResaleLiquidation`, `liquidateResale` | `art643_1_redemption_period_discipline`, `art643_2_redemption_blocks_resale`, `art643_2_liquidation_conserved` |

**建模边界：**催告效力与“合理期限”长短、合理回赎期限的具体约定或指定（以 `Option Nat` 参数承载）、再出卖“合理价格”认定、买卖合同解释第 26 条第 2 款第三人善意取得阻断取回的个案认定以及“参照适用担保物权的实现程序”的具体程序规则均属外部范围；金额以非负整数元计量，回赎期限按自然日序数整日近似。
---

## 《人身损害赔偿解释》残疾赔偿金、死亡赔偿金、丧葬费与被扶养人生活费（`CnLaw/Semantics/CivilCommercial/Tort/PersonalInjuryDamages.lean`）

语料依据：`corpus/personal_injury_interp.md`（第 12、14、15、16、17 条）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 12 条第 1 款：残疾赔偿金二十年分段、六十周岁以上每增一岁减一年、七十五周岁以上五年、未定残本项金额尚不发生 | `compensationYears`, `disabilityCompensation` | `interp12_15_17_years_age_cliffs_concrete`, `interp12_15_17_years_bounded_5_to_20`, `interp12_disability_compensation_both_branches`, `interp12_15_tiered_amounts_concrete` |
| 第 14 条：丧葬费 = 上一年度职工月平均工资 × 六个月总额 | `funeralExpenses` | `interp14_funeral_expenses_six_months_concrete` |
| 第 15 条：死亡赔偿金二十年分段与同构年龄递减、二十年上限 | `deathCompensation` | `interp12_15_tiered_amounts_concrete`, `interp15_death_compensation_capped_at_20_year_income` |
| 第 16 条、第 17 条第 1 款、第 2 款前句：被扶养人生活费计入残疾/死亡赔偿金、未成年人计算至十八周岁、成年被扶养人二十年同构分段与被扶养人范围要件 | `dependentSupportYears`, `dependentLifeSupportAmount` | `interp17_dependent_minor_years_to_eighteen`, `interp17_dependent_adult_qualified_years`, `interp17_dependent_adult_unqualified_none`, `interp17_dependent_amounts_concrete` |

**建模边界：**收入、消费支出与职工月平均工资依第 22 条属政府统计数据，作为显式参数输入；第 12 条第 2 款酌情调整、第 17 条第 2 款后两句扶养份额与年赔偿总额上限、第 18 条住所地或经常居住地标准选择、年龄评估时点事实认定及第 19-21 条继续给付与定期金由外部处理。
---

## 行政处罚当场决定与当场收缴（`CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteFine.lean`）

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年 1 月 22 日修订，依第八十六条自 2021 年 7 月 15 日施行）。`sources_live` 核对库内条文状态及第六十八条两项路径。限单项警告或罚款，金额按分计算。

- 第五十一条的 `mayDecide` 要求违法事实确凿、有法定依据。法律另有规定时转交外部判断。警告无罚款可收，零金额不作为罚款。公民上限为 200 元，法人或其他组织为 3000 元。
- 第五十三条、第六十七条至第六十九条的 `mayCollect` 区分资格与实际程序。没有决定就不能收缴。第六十八条要求实际依第五十一条当场决定，仅授权执法人员，条件为依法罚款不超过 100 元或不当场收缴事后难以执行。涉及特别规定的第五十一条路径返回 `none`，其他程序要件由外部核实。
- 第六十九条允许行政机关及其执法人员在依第五十一条或第五十七条作出罚款决定后当场收缴，须同时满足边远、水上、交通不便地区之一、当事人到指定银行或者通过电子支付系统缴款确有困难、当事人提出。第五十七条输入表示已有合法罚款决定，独立于第五十一条资格。两项困难均由外部认定。
- 第七十条的 `mayRefuseForReceipt` 独立检查当场收缴时是否出具国务院财政部门或省、自治区、直辖市人民政府财政部门统一制发的专用票据。开票不能赋予收缴权限。模型不计算缴款期限或判断其他拒缴事由。

## 《行政处罚法》追责时效分档、一事不再罚款与从旧兼从轻（`CnLaw/Semantics/Administrative/AdministrativePenalty/Limitation.lean`）

语料依据：`corpus/administrative_penalty_law`（第 29、36、37 条，2021 年修订）。本专题为现行规则正面实现核验（10 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 36 条第 1 款：二年/五年追责时效分档、五年档领域与后果双要件、"法律另有规定的除外"、期间末日双向断崖（第 730/731 与 1825/1826 日） | `limitationVerdict` | `art36_two_year_discovery_cliff_concrete`, `art36_five_year_tier_discovery_cliff_concrete`, `art36_two_year_in_time_iff`, `art36_out_of_scope_none` |
| 第 36 条第 2 款：连续或继续违法自行为终了之日起算、起算位移断崖、进行中发现的时效内定性 | `limitationVerdictContinuous` | `art36_continuous_start_shift_cliff_concrete`, `art36_continuous_in_time_iff` |
| 第 29 条：一事不再罚款、按罚款数额高者处罚、罚款次数守恒 | `SingleFine`, `highestFine` | `art29_higher_norm_single_fine_concrete`, `art29_single_fine_conservation` |
| 第 37 条：从旧兼从轻、新规定较轻或不认为是违法时适用新规定、规定未变动时适用行为时规定 | `ApplicableRule`, `newRuleLenient`, `applicableRule` | `art37_from_old_plus_lighter_new_concrete`, `art37_apply_new_iff` |

**建模边界：**期间按平年整日近似（二年 730 日、五年 1825 日）建模并在模块说明显式声明；次日起算口径与 `CivilTimeLimits.lean`、`DivorceCoolingOff.lean` 一致；"发现"、危害后果、规定是否已被修改或废止均为外部查明事实输入；两个以上法律规范的竞合、罚款以外处罚种类的轻重排序、立案与调查程序不在本模块建模范围。
---

## 广东单位食堂急性中毒何时视同工伤

[《广东省工伤保险条例》](https://rsj.gz.gov.cn/zcfg/flfg/content/post_9333933.html)第十条第一款第（三）项、第二款及第十一条，限[2019 年修改决定](https://www.szgm.gov.cn/szgm/132104/132207/132452/content/post_8481690.html)自 2019 年 7 月 1 日施行后的修正版适用案件。[Lean 模型](../CnLaw/Semantics/Social/WorkInjury/GuangdongAcutePoisoning.lean)以同一职工、同一事件的事实已核定为前提。因果关系、验证机关资格与排除事由均由外部认定，证据待查时不能填作否定。

- 职工因在用人单位食堂就餐造成急性中毒，因而住院抢救治疗，经县级卫生防疫部门验证，且无排除事由，视同工伤（`countyCanteen`）。县级以上均可。工作环境存在有毒有害物质造成急性中毒也是独立原因，两条路径共用救治和验证要求（`deemed_iff`）。按第二款前段享受有关待遇，第五项的一次性伤残补助金例外不适用于本项。具体给付条件和金额另核。
- 无排除事由时，仅门诊留观、未获验证、仅有县级以下验证或两种因果关系均不成立，均须另查第九条及第十条其他各项（`outpatientOnly`、`checkOtherRoutes_iff`）。
- 故意犯罪、醉酒、吸毒、自残、自杀或法律、行政法规规定的其他情形，任一成立即阻断原可成立的认定和视同路径（`statutoryBar_iff`）。模型不判定其他路径的基础要件，也不处理第十三、十四条的申请材料、调查和举证问题。

## 《工伤保险条例》突发疾病48小时视同工伤与上下班途中工伤认定（`CnLaw/Semantics/Social/WorkInjury/FortyEightHours.lean`）

语料依据：`corpus/work_injury_admin_interp.md`（法释〔2014〕9号第一条、第六条）；《工伤保险条例》第十五条第一款第（一）项、第十四条第一款第（六）项、第十六条第一款第（一）项条文文本经聚法数据库现行有效版本核对（未收录于 `corpus/`）。本专题为现行规则正面实现核验（10 条公开定理，与 `WorkInjury/ThirdPartyRecognitionAndBenefits.lean` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第十五条第一款第（一）项：在工作时间和工作岗位突发疾病死亡或者在48小时之内经抢救无效死亡的视同工伤；48小时闭区间双向悬崖与抢救中未死亡分支 | `SuddenIllnessCase`, `withinFortyEightHours`, `deemedSuddenIllness` | `forty_eight_hour_boundary_anchors`, `deemed_within_window_iff`, `sudden_illness_undetermined_death_not_deemed` |
| 第十四条第一款第（六）项：上下班途中（法释〔2014〕9号第六条四种情形 × 合理时间/合理路线）× 交通事故 × 非本人主要责任，三要素缺一不可 | `CommutePattern`, `CommuteAccidentCase`, `commuteOnWay`, `recognizedCommuteAccident` | `commute_accident_all_branches_concrete`, `commute_pattern_all_four_admissible`, `recognized_commute_iff_three_elements` |
| 第十六条第一款第（一）项：故意犯罪的不得认定为工伤或者视同工伤（排除优先）；双轨结论唯一且互斥 | `WorkInjuryEvent`, `InjuryKind`, `InjuryConclusion`, `concludeWorkInjury` | `conclusion_paths_and_exclusion_anchors`, `intentional_crime_excludes_both_tracks`, `track_predicates_disjoint`, `conclude_mutually_exclusive` |

**建模边界：**48小时窗口以发病（送医）时点为第 0 分钟、按闭区间 [0, 2880] 分钟建模（时长算术，非自然历日期间，与 `CivilTimeLimits.lean`/`DivorceCoolingOff.lean` 的历日口径互不冲突）；合理时间、合理路线、非本人主要责任、交通事故、故意犯罪均以布尔参数承载为外部认定结果，其中非本人主要责任与故意犯罪依法释〔2014〕9号第一条应以有权机构出具的事故责任认定书、结论性意见和人民法院生效裁判等法律文书为依据；工伤保险待遇给付数额与项目、第十五条第（二）（三）项视同情形、第十六条第（二）（三）项排除情形均不在本模块建模。
---

## 《民法典》分期付款买卖五分之一解除悬崖与双选择权（`CnLaw/Semantics/CivilCommercial/Contracts/InstallmentSaleTermination.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 634 条两款）。本专题为现行规则正面实现核验（16 条公开定理，与同批 `RetentionOfTitleSale`（第 641–643 条取回权悬崖）及既有 `ContractTermination`（第 563–566 条解除一般规则）分工互补、条文不重叠），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 634 条第 1 款：五分之一硬悬崖（精确整数交叉乘法）、催告与合理期限届满（第 201 条第 1 款次日起算、届满日含当日）三重要件判定及 `none` 兜底 | `sellerDualRightEstablished`, `electSellerRemedy` | `art634_one_fifth_cliff_boundary_concrete`, `art634_grace_period_boundary_concrete`, `art634_below_one_fifth_no_remedy`, `art634_grace_period_none_blocks_remedy`, `art634_prerequisites_exhaustive`, `art634_established_election_stands`, `art634_elect_seller_remedy_iff`, `art634_cliff_monotone`, `art634_remedy_available_on_grace_end_day` |
| 第 634 条第 1 款：请求支付全部价款（加速到期）请求权数额守恒与双分支后果互斥 | `fullPaymentClaim`, `accelerationConsequence`, `exerciseDualRemedy` | `art634_full_payment_claim_concrete`, `art634_full_payment_claim_conserved`, `art634_acceleration_and_termination_consequences_concrete`, `art634_acceleration_keeps_contract_alive`, `art634_dual_remedy_mutually_exclusive` |
| 第 634 条第 2 款：解除后果中使用费请求以出卖人主张为前提、请求额依主张确定 | `terminationConsequence` | `art634_termination_without_use_fee_claim`, `art634_use_fee_claim_passthrough` |

**建模边界：**合理期限为显式参数（长短裁量属外部事实认定）；分期付款的认定（买卖合同解释第 27 条：至少分三次支付）、使用费数额的确定（同解释第 28 条第 2 款参照租金标准）及解除后第 566 条恢复原状、损害赔偿清算均属外部范围，不在本模块建模；期间按平年整日偏移近似，不替代个案的闰年或自然年日历核算。
---

## 分期付款买卖解除后的超扣价金返还

[《民法典》第634条](../corpus/civil_code_contracts.md)和[买卖合同司法解释（2020年修正）第27、28条](../corpus/sale_contract_interp.md)均自2021年1月1日起施行。[既有模型](../CnLaw/Semantics/CivilCommercial/Contracts/InstallmentSaleTermination.lean)核验出卖人的选择权与使用费请求。[本模型](../CnLaw/Semantics/CivilCommercial/Contracts/InstallmentRefund.lean)以解除及约定效力已经查明为前提，单独核验买受人请求返还超额部分的条件和金额。

| 依据 | 核验范围 | Lean 定理 |
| --- | --- | --- |
| 解释第27条第1款、第28条第1款 | 按付款安排，买受人在一定期限内向出卖人至少分三次支付总价款。合同已解除，约定允许解除时扣留已收价金。本模型限于买受人请求返还全部超额部分的情形。部分请求和其他救济另行审查。 | `installments_boundary`、`outside_iff` |
| 账目检查与第28条第2款 | 金额以分计。实扣超过已收时先报账目矛盾。账目与请求前提通过后，使用费或标的物受损赔偿额任一待核，暂不结算。两项均核定为零且有扣留时，返还实扣全额。 | `invalid_iff`、`pending_iff`、`zero_charges` |
| 第28条第1款 | 实扣不超过两项核定额之和时无超额。超过时，法院应支持买受人返还超额部分的请求。返还额为正，且加上两项核定额恰等于实扣额。 | `no_excess_iff`、`refund_iff`、`one_fen_boundary` |
| 金额复核 | 有超额时，少退一分仍有超额。在已收范围内多扣多少，返还额就增加多少。未扣部分、两项核定额与返还额合计等于已收价金。 | `refund_minimum`、`refund_increases`、`refund_accounting`、`refund_example` |

未约定使用费时，法院可以参照当地同类标的物的租金标准确定。是否参照、实际损害及具体金额均由外部认定。模型不判断第27条第2款的约定无效主张，也不计算解约后的其他清算项目。[最高法修正文本](https://cicc.court.gov.cn/html/1/218/62/84/12840.html) · [专题 #1462](https://github.com/lean-cn-law/lean-cn-law/issues/1462)

## 《民法典》合同编提存制度（`CnLaw/Semantics/CivilCommercial/Contracts/PerformanceDeposit.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 570–574 条）。本专题为现行规则正面实现核验（20 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 570 条第 1 款：情形（一）至（四）法定情形与难以履行债务门槛下的提存许可 | `DepositGrounds`, `mayDeposit` | `art570_five_scenarios_all_branches_concrete`, `art570_may_deposit_iff_ground_and_difficulty` |
| 第 570 条第 2 款：不适于提存或费用过高时拍卖、变卖并提存所得价款，未提存价款 `none` 兜底 | `AuctionSaleDeposit`, `proceedsDeposited` | `art570_proceeds_deposit_branches_concrete`, `art570_proceeds_follows_auction_ground_iff` |
| 第 571 条：交付提存部门时提存成立，提存范围内视为交付自成立时点生效 | `DeliveryToOffice`, `depositEstablishedDay`, `deemedDeliveryEffective` | `art571_establishment_switch_concrete`, `art571_deemed_delivery_iff_after_establishment` |
| 第 572 条：及时通知义务、无法通知公告分支（建模扩展）与怠于通知判定 | `NoticeDuty`, `noticeDutyFulfilled`, `noticeNeglect` | `art572_notice_duty_all_branches_concrete`, `art572_notice_duty_iff` |
| 第 573 条：毁损灭失风险、孳息、提存费用在提存成立后转由债权人承担 | `Bearer`, `riskBearerAt`, `fruitsCreditorSide`, `feesCreditorSide` | `art573_risk_switch_concrete`, `art573_risk_bearer_flips_exactly_at_establishment`, `art573_risk_bearer_switch_at_delivery_day`, `art573_fruits_fees_risk_burden_switch_iff` |
| 第 574 条第 1 款：随时领取原则与到期债务未履行未担保时的拒绝领取义务 | `CreditorClaimInput`, `depositOfficeMustRefuse`, `creditorMayClaim`, `creditorMayWithdraw` | `art574_refusal_rule_iff`, `art574_refusal_cliff_concrete`, `art574_withdraw_window_refusal_concrete` |
| 第 574 条第 2 款：领取权五年悬崖（1826/1827 日）、提存物扣除费用后归国家所有与债务人取回权 | `claimRightAlive`, `depositGoesToState`, `DebtorRetrievalInput`, `debtorMayRetrieve` | `art574_five_year_cliff_concrete`, `art574_claim_window_iff`, `art574_state_ownership_iff`, `art574_debtor_retrieval_iff`, `art574_debtor_retrieval_concrete` |

**建模边界：**第 574 条第 2 款五年按 `1826` 日平年整日加一闰日近似建模（与 `Company/ForfeitureLifecycle.lean` 第 47 条口径一致，`CreditorRevocation.lean` 第 541 条的 `1825` 日近似系其自身条文独立口径），不替代具体个案的闰年与自然年日历核算；第 572 条无法通知时的公告分支其规范文本（提存公证规则等）未收录于 `corpus/`，如实声明为建模扩展；第 574 条第 1 款拒绝领取的债务人要求程序前提、怠于通知的损害赔偿数额、提存费用数额与扣缴、归国家所有后的移交程序及拍卖变卖的依法程序均属外部范围。
---

## 《民法典》法定抵销与约定抵销（`CnLaw/Semantics/CivilCommercial/Contracts/StatutoryOffset.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 568、569 条）。本专题为现行规则正面实现核验（13 条公开定理，与 `AssignedClaimSetoff.lean`、`InsolvencySetoff.lean` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 568 条第 1 款：互负债务 × 标的物种类品质相同 × 双方债务均届期（届期日均不晚于抵销通知到达日，任一未届期即不成立）× 不属于依债务性质、按照当事人约定或者依照法律规定不得抵销的债务 | `OffsetElements`, `bothDebtsDue`, `statutoryOffsetAvailable` | `art568_availability_cliffs_concrete`, `art568_availability_iff`, `art568_any_undue_debt_bars`, `art568_proviso_bars` |
| 第 568 条第 2 款：抵销通知自到达对方时生效；到达前双方债务独立存在；到达当日等额（较小者）同时消灭与金额守恒；抵销不得附条件或者附期限 | `DebtState`, `setoffEffect` | `art568_equal_extinction_concrete`, `art568_notice_before_arrival_no_effect`, `art568_conditional_notice_invalid`, `art568_notice_effect_at_arrival`, `art568_extinction_conserved`, `art568_surplus_unaffected` |
| 第 569 条：标的物种类品质不相同的，经协商一致也可以抵销，不受种类品质相同要件约束；未经协商一致不得抵销 | `consensualOffsetAvailable` | `art569_consensual_offset_iff`, `art569_no_consensus_no_offset`, `art569_different_kind_consensus_enables` |

**建模边界：**日期以绝对整日在同一时间轴上比较，期间的起算（第 200–201 条）与节假日顺延（第 203 条）属外部核定；抵销通知应采取的形式、通知效力争议的举证、超过诉讼时效债务或自然债务的抵销限制、约定抵销中协商一致的个案认定及法定与约定抵销竞合的选择属外部范围；`AssignedClaimSetoff.lean` 第 549 条转让场景中由外部核定的一般抵销要件由本模块第 568、569 条的核验补足。

## 法定抵销中的侵权赔偿与时效抗辩

[《民法典》第 192、193、568 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)自 2021 年 1 月 1 日施行。[合同编通则解释第 57、58 条](https://www.court.gov.cn/zixun/xiangqing/419382.html)自 2023 年 12 月 5 日施行，假定已按解释第 69 条确定适用。[SetoffDefences.lean](../CnLaw/Semantics/CivilCommercial/Contracts/SetoffDefences.lean)在通知到达时分别检查通知人所欠的债务和通知人享有的债权。

| 问题 | 规则与证明 |
|---|---|
| 通知人是否以侵权人身份主张抵销 | `tortBar` 检查相对方享有的赔偿债权。侵害自然人人身权益，或故意、重大过失侵害他人财产权益时，第 57 条阻断抵销。一般过失造成的财产损害本身不触发本条。见 `protected_iff`、`protected_debt_blocks` |
| 时效届满的是哪一笔债权 | `limitationBar` 复用 `CivilTimeLimits.afterExpiry`。通知人债权时效届满、相对方在届满后未同意履行且依法提出抗辩，三者缺一不可。法院不得主动适用。见 `limitation_iff`、`no_plea`、`post_expiry_agreement`、`other_party` |
| 换一方发通知能否通过 | `passes` 沿用 `StatutoryOffset` 的双方均届期范围，另排除附条件或附期限的通知。见 `passes_iff`、`preserves_base`、`reverse_notice` 和 `direction_examples` |

双方各有一笔未清偿债权，至多一笔时效届满。侵权性质、时效和抗辩事实由外部核定。原接口的禁抵字段仅填其他禁抵事由。通过只表示所列限制未阻断，不计算消灭金额，不涉及约定抵销或破产抵销。

## 全国 300 部现行法律语义扫雷的 10 项新发现

2026 年 12 月针对 300 部现行全国性法律（23,257 条，锁定 `lexifina/china-law@8cfb75cfc5`）开展双推理模型通读、逐字原文校验与跨模型盲审后，对首批全部通过反方盲审且均为双模型独立共识（`CONFIRMED_HIGH` + `dual_model_consensus`）的 10 项跨部门规范缺陷建立纯 Lean 4.36.0 模型与修法补丁证明（共 27 条公开定理，均纳入 `CnLaw/AxiomAudit.lean` 全量审计）。[Lean 模型](../CnLaw/Findings/NationalSweepDiscoveries.lean) · [分部门核查清单](../reports/national_300_semantic_audit/README.md)

| 涉及法律与条款 | 问题类型与核验内容 | Lean 公开定理（`CnLaw.Semantics.NationalSweepDiscoveries.*`） |
|---|---|---|
| 《国家赔偿法》第 19 条第（三）项 × 2018《刑事诉讼法》 | 所引第 15、173(2)、273(2)、279 条在 2018 年刑诉法中全部顺移错位；改引第 16、177(2)、284(2)、290 条后 4/4 命中免责实体条文。 | `stateComp_art19_all_four_refs_shifted`、`stateComp_art19_ref15_hits_plea_leniency`、`stateComp_art19_patched_all_four_valid` |
| 《选举法》第 31 条第 2 款 | 换届间接选举应选 1 名代表时 `6n ≤ 5c ∧ 2c ≤ 3n` 无自然数解；对比 2 名唯一解与直接选举恒有解，并证明单名额补丁对任意 `n ≥ 1` 恒有解。 | `election_art31_indirect_one_seat_no_solution`、`election_art31_indirect_two_seats_unique_three`、`election_art31_direct_always_solvable`、`election_art31_indirect_patched_always_solvable` |
| 《耕地占用税法》（2018）第 7 条 × 第 8 条 | 第 8 条改变用途补税明文限定第 7 条第 1、2 款，漏列第 3 款农村住宅与第 4 款农村困难群体减免；扩至第 1–4 款后全覆盖。 | `farmlandTax_art8_omits_para3_and_para4`、`farmlandTax_art8_patched_covers_all_four_tiers` |
| 《保险法》（2015）第 159 条 | 违法所得 49,999 元上限 30 万元、50,000 元反降至 25 万元（`[5 万, 6 万)` 全区间倒挂）；25 万封顶与 6 万分界两套补丁全称单调。 | `insurance_art159_ceiling_inversion_witness`、`insurance_art159_inversion_band`、`insurance_art159_patchA_monotone`、`insurance_art159_patchB_monotone` |
| 《刑法》第 333 条第 2 款 × 第 234 条第 1 款 | 暴力强迫卖血未致伤下限 60 个月，字面转致故意伤害轻伤上限反为 36 个月（倒挂 24 个月）；明确采用“从一重处断”后轻伤与普通重伤下限均不低于 60 个月。 | `criminal_art333_minor_injury_ceiling_below_no_injury_floor`、`criminal_art333_patched_floor_monotone` |
| 《矿产资源法》（2024）第 64 条 | 无证采矿市场价值 99,999 元上限 100 万元、100,000 元反降至 50 万元（`[10 万, 20 万)` 全区间倒挂）；分界线调至 20 万元后全称单调。 | `mineral_art64_ceiling_inversion_witness`、`mineral_art64_inversion_band`、`mineral_art64_patched_monotone` |
| 《证券投资基金法》第 58 条 | 封闭式基金写“达到 80% 以上”（`≥`），开放式基金却写“超过最低募集份额总额”（`>`），恰达最低募集额本身反被字面排除；统一为 `≥` 后消除冲突。 | `fundLaw_art58_exact_minimum_excluded_by_strict_gt`、`fundLaw_art58_patched_includes_minimum` |
| 《证券法》第 103、124 条 × 2023《公司法》 | 两处仍静态援引《公司法》第 146 条（2023 年修订后已改为类别股表决），改引第 178 条后全部精确命中董监高任职禁令。 | `securities_art103_art124_company_ref_shifted`、`securities_art103_art124_patched_valid` |
| 《消费者权益保护法》第 56 条 | 在无其他特别法优先适用时，零违法所得上限 50 万元，有 1 元违法所得按 10 倍上限反仅 10 元（`(0, 5 万)` 全区间倒挂）；低额兜底扩至不足 5 万元后全称单调。 | `consumer_art56_one_yuan_inversion_witness`、`consumer_art56_inversion_band`、`consumer_art56_patched_monotone` |
| 《特种设备安全法》第 72 条 × 第 90、91 条 | 第 72 条明定四级事故，但第 90、91 条本法罚则档位均漏列特别重大事故（实务须援引《安全生产法》补救）；补齐第四档后四级严格递增。 | `specialEquip_art90_art91_omit_extraordinary`、`specialEquip_patched_all_four_levels_strictly_increasing` |
---

## 《民法典》债权转让通知效力与债务人抵销权（`CnLaw/Semantics/CivilCommercial/Contracts/DebtAssignmentNotice.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 546–549 条）。本专题为现行规则正面实现核验（19 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 546 条第 1 款：未通知对债务人不发生效力、清偿对象于通知到达日（含当日）切换、向原债权人清偿的有效区间 | `NoticePayment`, `paymentToAssignorDischarges`, `paymentToAssigneeDischarges` | `art546_payment_switch_concrete`, `art546_no_notice_payment_to_assignor_effective`, `art546_before_arrival_payment_to_assignor_effective`, `art546_on_or_after_arrival_must_pay_assignee` |
| 第 546 条第 2 款：通知不得撤销，经受让人同意的除外 | `revocationEffective` | `art546_notice_irrevocable_iff`, `art546_notice_irrevocable_concrete` |
| 第 547 条：从权利随主债权转移（专属性除外）、登记/占有不阻碍取得 | `AccessoryRight`, `accessoryAcquired` | `art547_accessory_acquired_iff`, `art547_registration_possession_non_blocking`, `art547_accessory_concrete` |
| 第 548 条：债务人对让与人的抗辩可以向受让人主张 | `DebtorDefense`, `canAssertDefenseAgainstAssignee` | `art548_defense_continuation_iff`, `art548_defense_concrete` |
| 第 549 条：债务人向受让人的抵销依据（先于/同时到期或同一合同）、到期比较悬崖、抵销金额守恒 | `SetoffWindow`, `canAssertSetoffAgainstAssignee`, `setoffExtinguishedAmount`, `remainingDebtorClaim`, `remainingAssignedDebt` | `art549_earlier_or_same_due_allows_setoff`, `art549_same_contract_allows_later_due_setoff`, `art549_later_due_without_same_contract_bars_setoff`, `art549_setoff_gate_iff`, `art549_setoff_concrete_threestate`, `art549_setoff_amount_conserved`, `art549_no_setoff_without_eligibility`, `art549_setoff_amount_concrete` |

**建模边界：**期间按自然整日序数近似（与 `CivilTimeLimits.lean`、`DivorceCoolingOff.lean` 口径一致），"通知到达日当日即发生清偿对象切换"为本模块口径；转让通知的形式与到达认定（第 137 条）、债权转让合同自身效力、部分/多重转让顺位、第 550 条履行费用负担及抵销权行使方式（第 568 条第 2 款）属外部核定。与同批 `StatutoryOffset.lean`（第 568–569 条一般抵销）分工：第 549 条为转让场景特别抵销权，两模块条文不重叠；与既有 `AssignedClaimSetoff.lean`（第 549 条证据待核式依据判断）接口不同、结论一致、互为补充；`MortgagePriority.lean`/`SuretyshipContract.lean` 中"债权转让"为负面范围声明。

---

## 《民法典》时间效力司法解释深度形式化（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/CivilCodeTimeEffect.lean`）

语料依据：`corpus/civil_code_time_effect.md`（最高人民法院法释〔2020〕15号，第 1–5、8、14–15、20、23、25、27–28 条，2021-01-01 施行）。本专题为 M3.5 司法解释深度可执行建模（22 条全称与边界公开定理），显式刻画终审再审不溯及红线、一般时际路由及第 23 条双施行前遗嘱跨施行日死亡的解释边界（`interpretiveGap`），不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 28 条联动第 5 条：`2021-01-01` 施行，适用于未审结一审/二审及施行后终审再审，排除施行前已终审再审 | `CaseStage`, `appliesArt28` | `art28_before_commencement_false`, `art28_applies_on_or_after_iff` |
| 第 1–5 条：施行前终审再审一律适用旧法红线、施行后恒适用民法典、施行前特别溯及但书、跨越施行日持续事实、第 2 条“三更有利”有利溯及、第 3 条空白填补可溯及（`mayApplyCivilCode`）与三项除外红线、第 4 条原则性旧法 + 民法典具体说理 | `GeneralCase`, `FactTiming`, `OldLawState`, `GoverningRegime`, `resolveGeneral` | `art5_final_judgment_retrial_always_old`, `art1_para1_after_always_code`, `art1_para2_special_override_code`, `art1_para3_spanning_iff`, `art2_beneficial_retroactivity_iff`, `art3_gap_filling_iff`, `art4_principle_only_reasoning` |
| 第 8 条：施行前成立但旧法无效、民法典有效的合同救济有效（受第 5 条终审红线约束） | `resolveArt8ContractValidity` | `art8_rescues_pre2021_contract_iff` |
| 第 14 条：被继承人施行前死亡、**遗产无人继承又无人受遗赠**且遗产未在施行前处理完毕时，侄甥代位继承溯及适用民法典第 1128 条第 2、3 款 | `resolveArt14NieceNephewSubrogation` | `art14_subrogation_retroactive_iff` |
| 第 15 条：施行前打印遗嘱在遗产未于施行前处理完毕时溯及适用民法典第 1136 条 | `resolveArt15PrintedWill` | `art15_printed_will_retroactive_iff` |
| 第 20 条：跨施行日履行合同按引发争议的履行行为时段在 `2021-01-01` 切分（施行后适用民法典第三编第四章和第五章） | `Art20Regime`, `resolveArt20SpanningContract` | `art20_applies_civil_code_iff`, `art20_boundary_anchors` |
| 第 23 条：针对施行前公证遗嘱与后立非公证新遗嘱抵触场景，校验时间顺序有效性、施行前死亡适用旧法、跨法新遗嘱适用民法典第 1142 条第 3 款，并将两份遗嘱均立于施行前（含同日）而死亡于施行后显式标注为 `bothPre2021DeathPost2021Gap` | `Art23WillOutcome`, `resolveArt23NotarizedWill` | `art23_invalid_chronology_iff`, `art23_cross_era_new_will_uses_civil_code`, `art23_pre2021_death_uses_old_law`, `art23_both_pre2021_death_post2021_gap_iff` |
| 第 25 条：显式校验全部四项前提（施行前合同、旧法无规定、当事人无约定、对方未催告）与第 5 条，施行前知悉自 `2021-01-01` 起算一年，施行后知悉适用民法典第 564 条第 2 款（一年或催告后合理期限） | `Art25Case`, `Art25TerminationWindow`, `resolveArt25TerminationWindow` | `art25_one_year_from_commencement_iff`, `art25_post_commencement_uses_art564_iff` |
| 第 27 条：显式校验施行前成立保证合同且主债务在施行前届满，支持未届满的旧法过渡保证期间（约定不明 24 个月 / 无约定 6 个月，区别于民法典第 692 条第 2 款统一 6 个月新规） | `SuretyClauseKind`, `Art27Case`, `art27SupportedTransitionalMonths` | `art27_ambiguous_supported_iff`, `art27_omitted_supported_iff` |

**建模边界：**第 2 条“三更有利”与第 3 条三项除外情形属开放价值判断，由外部布尔前提输入；第 27 条以主债务届满至施行日已满整月数（向下取整）刻画“不满二年/不满六个月”；第 6–7、9–13、16–19、21–22、24、26 条其余具体溯及与衔接条款待后续按专题补充。

---

## 最高法涉彩礼纠纷司法解释深度形式化（`CnLaw/Semantics/CivilCommercial/Family/BridePriceRules.lean`）

语料依据：`corpus/bride_price_rules.md`（最高人民法院法释〔2024〕1号，第 1–7 条，2024-02-01 施行）联动 `corpus/civil_code_family_interp1.md`（最高人民法院法释〔2020〕22号，第 5 条）。本专题为 M3.5 司法解释深度可执行建模（12 条全称与边界公开定理），无新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 2 条：以彩礼为名借婚姻索取财物无论是否登记结婚、共同生活、离婚或生活困难均应予支持返还 | `TransferNature`, `ReturnCase`, `decideReturn` | `art2_extortion_always_returns` |
| 第 3 条第 2 款：节日纪念日小额礼金、日常感情消费支出、其他价值不大财物不属于彩礼 | `qualifiesAsBridePrice` | `art3_exclusions_not_bride_price` |
| 第 4 条：婚约财产纠纷可列实际给付父母为共同原告、实际接收父母为共同被告；离婚纠纷严格限定夫妻双方 | `SuitKind`, `parentsCanBeCoParties` | `art4_divorce_bars_parent_co_parties`, `art4_engagement_allows_actual_parents_iff` |
| 第 5 条联动婚姻家庭编解释（一）第 5 条：已登记未离婚不得直接判令返还常规彩礼；未登记未共同生活或已登记离婚且确未共同生活/导致生活困难的予以支持返还；已登记共同生活离婚且未致生活困难时，须同时满足“共同生活时间较短 ∧ 彩礼数额过高”方进入“是否返还以及返还的具体比例”裁量通道，单要件不足 | `ReturnDisposition`, `decideReturn` | `art5_married_without_divorce_requires_divorce`, `family_interp1_art5_unmarried_no_cohab_supported`, `family_interp1_art5_divorced_grounds_supported`, `art5_married_cohabited_exception_iff`, `art5_single_prong_insufficient` |
| 第 6 条：未办理结婚登记但已共同生活的，统一进入综合考量“是否返还以及返还的具体比例”通道 | `decideReturn` | `art6_unmarried_cohabited_discretionary` |
| 第 7 条：`2024-02-01` 施行，适用于施行后未审结一审/二审及施行后终审再审，排除施行前已终审再审 | `ProceduralStage`, `appliesArt7` | `art7_before_effective_false`, `art7_on_or_after_effective_iff` |

**建模边界：**“生活困难”“共同生活时间较短”“彩礼数额过高”以及“是否返还与具体返还比例”均属司法综合裁量要素，由布尔前提输入与 `discretionaryWhetherAndProportion` 通道承接；`returnSupported` 忠实对应条文“人民法院应当予以支持”，不夸大为无条件全额 100% 返还。

---

## 最高法指导性案例第 18 号、第 183 号与司法解释边界回放（`scripts/judgments/guiding_cases_labor_and_time_effect.lean`）

本脚本将 M3.5 判例回放扩展至最高人民法院公开发布的指导性案例与上述两件最高法司法解释深度模型（已接入 `scripts/verify.py` 全量回归）：
- **指导性案例 18 号**（中兴通讯（杭州）诉王鹏，`(2011)杭滨民初字第885号`）：官方裁判要点明确 C 类（含 C1、C2）合计占 10% 的末位等次不等同于不能胜任工作；在显式反推假设下（折算工龄 6 年、已付补偿恰为 `1N`、反推月均工资 `6,099.38` 元低于三倍社平上限，并诚实注明公开文本仅载明基本工资 `3,840` 元而未拆列销售提成），校验 `2N` 守恒及扣除 `1N` 后的差额与生效判决余额 `36,596.28` 元一致；
- **指导性案例 183 号**（房玥诉大都会人寿，`(2018)沪02民终11292号`，`2019-03-04` 终审）：官方裁判要点针对非因劳动者过失/主动辞职解除时的年终奖给付；同时复验裁判结果中 5 个月未续签书面劳动合同二倍工资差额 `192,500` 元（注明本案系期满未续签而 `LaborContract.doubleWagePenaltyMonths` 按入职首月宽限建模，二者月数 `5` 一致），并对改判税前年终奖 `138,600` 元在 `2019-03-04` 判决后适用财税〔2018〕164号单独计税模型作补充税后复算（净额 `124,950` 元）与相邻 `144,000 → 144,001` 元税负断崖对照（注明税后净额系延伸模型分析，非判决主文数额）；
- **最高法司法解释边界回放**：同步回归验证 `CivilCodeTimeEffect`（第 5、23、25、27 条）与 `BridePriceRules`（第 4、5 条及婚姻家庭编解释（一）第 5 条）可执行判定结果。
---

## 《民法典》第三人欺诈可撤销要件（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/ThirdPartyFraudVoidable.lean`）

语料依据：`corpus/civil_code_general.md`（第 149 条，第 553 行）。本专题为现行规则正面实现核验（14 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 149 条：第三人实施欺诈行为、使一方在违背真实意思的情况下实施、民事法律行为已实施、对方知道或者应当知道该欺诈行为四要件齐备 | `FraudElements`, `fraudElementsComplete`, `counterpartyBadFaith`, `revocable` | `art149_revocation_cliffs_concrete`, `art149_revocable_iff`, `art149_third_party_fraud_required`, `art149_against_true_intent_required` |
| 第 149 条但书：“对方知道或者应当知道”择一充分与相对人善意悬崖 | `counterpartyBadFaith`, `counterpartyGoodFaith`, `revocable` | `art149_good_faith_bars`, `art149_counterparty_bad_faith_iff`, `art149_knew_suffices`, `art149_ought_to_know_suffices` |
| 善意与非善意互补守恒、要件齐备下的非善意等价 | `counterpartyGoodFaith`, `counterpartyBadFaith`, `revocable` | `art149_good_faith_iff_not_bad_faith`, `art149_faith_exhaustive`, `art149_given_elements_revocable_iff_bad_faith` |
| 第 149 条后段：撤销请求的现实可提性（请求日 `Option Nat`，`none` 分支显式） | `RevocationRequest`, `revocationRequestAvailable` | `art149_request_day_none_unavailable`, `art149_request_available_iff`, `art149_request_cliffs_concrete` |

**建模边界：**本模块只核验撤销权的成立要件，不建模第 152 条除斥期间（一年、九十日、五年最长期间）与第 188/192/195/199 条时效——该部分由 `CnLaw/Semantics/CivilCommercial/GeneralProvisions/CivilTimeLimits.lean` 以 `Calendar` 参数化建模，本模块与之互补；不建模第 148 条一方欺诈、第 150 条胁迫（同批 `duress-revocable-window` 专题，不同条、不同起算点）、第 151 条显失公平的构成要件；“应当知道”的个案认定标准、欺诈事实的举证责任分配、撤销声明的具体方式以及人民法院或者仲裁机构的程序规则均属外部范围，由审理者认定。
---

## 《民法典》意思表示生效时点（`CnLaw/Semantics/CivilCommercial/Contracts/FormationTiming.lean`）

语料依据：`corpus/civil_code_general.md`（第 137 条，第 511、513 行；第 137 条位于总则编，合同编第 474、484 条明文援引之）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 137 条第 1 款：以对话方式作出的意思表示，相对人知道其内容时生效 | `ExpressionForm.conversational`, `DeclarationFacts.knowsContentDay`, `conversationalEffectiveDay`, `effectiveDay`, `effectiveOn` | `art137_conversational_knowledge_cliff_concrete`, `art137_conversational_effective_iff` |
| 第 137 条第 2 款第 1 句：以非对话方式作出的意思表示，到达相对人时生效 | `ExpressionForm.nonConversationalPaper`, `DeclarationFacts.arrivalDay` | `art137_nonconversational_arrival_cliff_concrete`, `art137_nonconversational_effective_iff` |
| 第 137 条第 2 款第 2 句前段：相对人指定特定系统接收数据电文的，进入该特定系统时生效 | `ExpressionForm.dataMessageDesignated`, `DeclarationFacts.designatedEntryDay` | `art137_designated_entry_cliff_concrete`, `art137_designated_effective_iff` |
| 第 137 条第 2 款第 2 句后段：未指定特定系统的，相对人知道或者应当知道该数据电文进入其系统时生效（进入不是生效扳机） | `ExpressionForm.dataMessageUndesignated`, `DeclarationFacts.undesignatedEnterDay`, `DeclarationFacts.knowsOrShouldKnowEntryDay` | `art137_undesignated_knowledge_cliff_concrete`, `art137_undesignated_effective_iff`, `art137_undesignated_effective_day_is_knowledge_not_entry` |
| 第 137 条第 2 款第 3 句：当事人对数据电文意思表示生效时间另有约定的，按照其约定（仅约束数据电文形式） | `DeclarationFacts.agreedEffectiveDay` | `art137_agreement_override_cliff_concrete`, `art137_agreement_only_binds_data_message` |
| 第 137 条整体：四种形式规则互斥、同一表示不产生两个生效时点、生效时点锚定事实日、`none` 永不生效 | `effectiveDay`, `effectiveOn` | `art137_rule_isolation_concrete`, `art137_missing_fact_never_effective`, `art137_no_dual_effective_point`, `art137_effective_day_among_fact_days`, `art137_effective_on_iff` |

**建模边界：**知道或者应当知道的个案认定、到达的具体认定标准（信箱投入、代收、领取等）、同一日内时分秒粒度的时点先后均属事实认定，由审理者核定，本模块以整日粒度近似并显式声明；第 138 条无相对人意思表示（表示完成时生效）与第 139 条公告方式（公告发布时生效）属相邻条文，不在本模块建模；第 141 条撤回时序由同批 offer-withdrawal-priority 专题核验；第 490–492 条合同成立方式与时点属备选池 formation-modes 专题；本模块只判定生效事件时点、不计算期间，知道之日作为第 152 条等期间起算事实与 `CivilTimeLimits.lean` 衔接；第 137 条位于总则编，语料为 `corpus/civil_code_general.md`，`DebtAssignmentNotice.lean` 头部列为未建模范围的转让通知到达时点认定由本模块补洞。
---

## 《民法典》要约撤回时序与撤回优先顺序（`CnLaw/Semantics/CivilCommercial/Contracts/OfferWithdrawalPriority.lean`）

语料依据：`corpus/civil_code_general.md`（第 141 条，行为人可以撤回意思表示；撤回通知应当在意思表示到达相对人前或者与意思表示同时到达相对人）与 `corpus/civil_code_contracts.md`（第 475 条，要约可以撤回，要约的撤回适用本法第一百四十一条的规定）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 141 条：撤回通知到达日不晚于意思表示到达日的，撤回有效；时点悬崖两侧算例（第 100 日到达 × 第 99/100/101 日撤回） | `withdrawalSucceedsOn`, `offerSurvivesWithdrawalOn` | `art141_withdrawal_cliff_concrete`, `art141_succeeds_iff_not_after`, `art141_survives_iff_strictly_after` |
| 第 141 条：撤回有效与要约存活互斥穷尽（守恒），且不得同时成立 | `withdrawalSucceedsOn`, `offerSurvivesWithdrawalOn` | `art141_priority_partition`, `art141_mutual_exclusion` |
| 第 141 条：先于到达（`W < D`）、同时到达（`W = D`）、后于到达（`D < W`）三态规则 | `withdrawalSucceedsOn`, `offerSurvivesWithdrawalOn` | `art141_before_arrival_succeeds`, `art141_simultaneous_arrival_succeeds`, `art141_after_arrival_bars_withdrawal` |
| 第 141 条：到达日缺失（`none`）不作认定、已知时返回 `some` 判定；先于/同时/后于/不能认定四态分类 | `WithdrawalTiming`, `bothArrivalsKnown`, `withdrawalEffective`, `offerWithdrawn`, `offerNotWithdrawn`, `classifyWithdrawal` | `art141_option_branches_concrete`, `art141_option_known_some_iff`, `art141_option_unknown_none`, `art141_class_decide_concrete`, `art141_class_before_iff`, `art141_class_simultaneous_iff`, `art141_class_after_iff` |
| 一致性/不变量：到达日整体平移同一日数不改变撤回效力与要约存活结论 | `withdrawalSucceedsOn`, `offerSurvivesWithdrawalOn` | `art141_translation_invariant` |

**建模边界：**本模块仅比较既定的到达日，不计算期间（期间起算第 200–201 条与节假日顺延第 203 条属外部核定，口径与 `CivilTimeLimits.lean` 一致）；不建模第 137 条意思表示生效时点本身（同批 `ContractFormationTiming` 模块核验对话/非对话/数据电文的到达与生效规则，本模块仅以其到达日为输入，两者互补不重叠）；不建模第 477 条要约撤销与撤回的区分及撤销规则；不建模撤回通知的形式、到达的举证与事实认定、数据电文进入指定系统的时点核算，以及撤回后当事人之间的返还与损害赔偿（衔接 `Contracts/Termination.lean` 第 563–566 条合同权利义务终止的一般规则，本模块不重复建模）。
---

## 《民法典》通谋虚伪表示与隐藏行为效力（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/ShamContractHiddenAct.lean`）

语料依据：`corpus/civil_code_general.md`（第 143、146、153 条；第 146 条实际载于总则编语料，专题菜单标注的 `corpus/civil_code_contracts.md` 未收录该条）、`corpus/civil_code_contracts.md`（第 502 条）、`corpus/civil_code_contract_general_interp.md`（合同编通则解释第 14 条）。本专题为现行规则正面实现核验（22 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 146 条第 1 款：行为人与相对人以虚假的意思表示实施的民事法律行为无效 | `ShamTransaction`, `surfaceActValid` | `art146_surface_void_iff_false_declaration`, `art146_surface_void_concrete` |
| 第 146 条第 2 款：隐藏行为效力依照有关法律规定处理（第 143 条有效要件、第 153 条无效情形、第 502 条批准生效） | `hiddenActValid`, `mandatoryClauseOk`, `approvalClauseOk` | `art146_hidden_act_valid_iff`, `art146_capacity_required`, `art146_true_intent_required`, `art146_hidden_branches_concrete` |
| 第 153 条第 1 款：违反强制性规定无效，但书（该规定不导致无效）除外；第 2 款：违背公序良俗无效 | `mandatoryClauseOk` | `art146_mandatory_proviso_iff`, `art146_mandatory_proviso_concrete`, `art146_public_order_void` |
| 第 502 条：应当办理批准等手续的，未办理批准等手续影响合同生效 | `approvalClauseOk`（`approvalDay : Option Nat`） | `art146_approval_none_not_effective`, `art146_approval_some_effective`, `art146_approval_cliff_concrete` |
| 隐藏价款价额关系（`none` 分支不静默归零） | `hiddenPriceDivergence`（`hiddenPrice : Option Nat`） | `art146_hidden_price_divergence_iff`, `art146_hidden_price_none_branch`, `art146_hidden_price_divergence_concrete` |
| 第 146 条第 1、2 款双分支结构化判定 | `ShamValidityBranch`, `shamValidityBranch` | `art146_branch_iff`, `art146_branch_concrete` |
| 单一评价守恒（同一事实不被双重评价） | `LegalAct`, `effectiveAct`, `effectiveActCount` | `art146_single_evaluation_invariant`, `art146_effective_act_iff`, `art146_hidden_independent_of_surface` |
| 合同编通则解释第 14 条：规避强制性规定/批准手续的隐藏行为效力认定 | `hiddenActValid`, `mandatoryClauseOk`, `approvalClauseOk` | `art146_evasion_mandatory_branch`, `art146_evasion_approval_branch` |

**建模边界：**金额以分（fen）计量；日期以日序号自然数表示，本模块仅以批准日作时点标记，不计算期间，期间起算（第 201 条）与末日顺延（第 203 条）属外部核定，口径与 `CivilTimeLimits.lean` 一致。通谋虚伪的认定、隐藏行为与表面行为的同一性识别、隐藏行为真实内容的事实查明、规避目的的动机认定均属事实认定与裁量范围，不在本模块建模。本模块不建模合同解除规则（第 563–566 条，`Contracts/Termination.lean`）、意思表示生效时点（第 137 条，`contract-formation-timing`）、附条件法律行为的条件拟制（第 159 条，`conditions-fabricated`）以及欺诈、胁迫、重大误解、显失公平等可撤销事由（第 147–151 条）；`Company/Basic.lean`、`Company/Transactions.lean` 的 `art146_*` 系《公司法》第 146 条，不同法不同条。
---

## 《民法典》胁迫撤销权除斥期间起算点与一年窗口（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/DuressRevocableWindow.lean`）

语料依据：`corpus/civil_code_general.md`（第 150 条、第 152 条第 1 款第（二）项、第 201 条）。本专题为现行规则正面实现核验（15 条公开定理，与 `CivilTimeLimits.lean` 互补、与同批 `third-party-fraud-voidable`（第 149 条）不重叠），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 150 条：“一方或者第三人”胁迫行为人 × 违背真实意思 → 受胁迫方撤销权 | `DuressGround`, `hasDuressGround` | `art150_duress_ground_cliffs_concrete`, `art150_duress_ground_iff`, `art150_third_party_ground_iff` |
| 第 152 条第 1 款第（二）项：一年除斥期间自胁迫行为终止之日起算，届满日仅由终止日决定 | `RevocationWindow`, `revocationDeadline`, `revocationDeadlineAt` | `art150_one_year_cliff_concrete`, `art150_deadline_determined_by_termination`, `art150_correct_anchor_not_earlier` |
| 起算点悬崖：行为日/知道日起算 vs 终止日起算（第 420 日、第 465 日算例） | `revocationDeadline`, `evaluateRevocation` | `art150_act_anchor_wrong_concrete`, `art150_knowledge_anchor_wrong_concrete` |
| 撤销权状态三态划分、两两互斥、存续/消灭互补与状态一致性 | `RevocationStatus`, `evaluateRevocation`, `revocationAlive`, `revocationExtinguished` | `art150_status_trichotomy`, `art150_status_mutex`, `art150_alive_extinguished_conserved`, `art150_status_consistency` |
| 期间长度守恒（届满日 − 终止日 ≡ 365 日） | `oneYearDays`, `revocationDeadline` | `art150_window_length_conserved` |
| `Option Nat` 终止日兜底：胁迫未终止时期间未起算、撤销权恒存续不消灭 | `RevocationWindow.coercionEndDay`, `evaluateRevocation`, `revocationAlive`, `revocationExtinguished` | `art150_unterminated_alive_iff`, `art150_unterminated_not_extinguished` |

**建模边界：**本模块仅建模第 150 条的起算点“自胁迫行为终止之日”与第 152 条第 1 款第（二）项的一年期间长度口径；一年按 `365` 日平年整日近似（依第 201 条第 1 款次日起算、闭区间），第 200–204 条末日规则已被 `CivilTimeLimits.lean` 参数化为 `Calendar` 输入，本模块不重复建模，两者互补。不建模撤销裁决的实体审查（胁迫认定、举证、管辖与仲裁机构选择）、撤销效力（第 155 条）、五年绝对除斥上限（第 152 条第 2 句，由 `CivilTimeLimits.lean` 建模）、第 152 条第 1 款第（一）（三）项事由以及第 148 条欺诈与第 149 条第三人欺诈（由同批 `third-party-fraud-voidable` 建模）。
---

## 《民法典》附条件法律行为双向拟制（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsFabricated.lean`）

语料依据：`corpus/civil_code_general.md`（第 158、159 条；第 159 条位于总则编，专题菜单标注的 `corpus/civil_code_contracts.md` 实未收录本条）。本专题为现行规则正面实现核验（24 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 159 条：为自己利益不正当阻止条件成就（条件未成就）→ 视为条件已经成就；不正当促成条件成就（条件已成就）→ 视为条件不成就；四象限行为矩阵 | `Conduct`, `PartyConduct`, `distortionCore`, `distortion`, `deemedFulfilled` | `art159_four_quadrants_concrete`, `art159_improper_prevention_deems_achieved`, `art159_improper_promotion_deems_unachieved` |
| 第 159 条：拟制适用三要件（为自己利益 × 不正当 × 行为与真实成就状态相衔接）的充要刻画 | `distortionCore`, `distortion` | `art159_distortion_core_iff`, `art159_distortion_iff` |
| 第 159 条：拟制结果与真实成就状态必然相反（守恒/不变量） | `deemedFulfilled`, `distortion` | `art159_deemed_opposite_iff`, `art159_distortion_flips_actual`, `art159_no_distortion_preserves_actual`, `art159_deemed_iff` |
| 第 159 条：正当行为、非为自己利益、未实施行为、阻止/促成未奏效均不拟制 | `distortion`, `deemedFulfilled` | `art159_proper_conduct_no_fiction`, `art159_not_for_own_benefit_no_fiction`, `art159_neither_conduct_no_fiction`, `art159_incoherent_prevention_no_fiction`, `art159_incoherent_promotion_no_fiction` |
| 第 159 条：视为成就日 `Option Nat` 与视为成就状态一致；不正当阻止以拟制适用日填充；视为不成就/未成就返回 `none` | `deemedFulfillmentDay`, `actualFulfilled` | `art159_deemed_day_some_iff_deemed`, `art159_unachieved_day_none`, `art159_actual_unfulfilled_iff_day_none`, `art159_improper_prevention_day`, `art159_promotion_deemed_day_none` |
| 第 159 条衔接第 158 条分类：附生效条件视为成就即生效、附解除条件视为成就即失效的效果切换 | `ConditionKind`, `actEffective` | `art159_efficacy_switch_concrete`, `art159_efficacy_iff` |
| 第 159 条：已实现利益数额的 `none` 分支不静默归零 | `realizedBenefitFen` | `art159_benefit_none_not_zero`, `art159_realized_benefit_some_iff`, `art159_benefit_preserved_when_effective` |

**建模边界：**本模块不建模第 137 条意思表示生效时点本身（同批 `ContractFormationTiming` 模块核验对话/非对话/数据电文的到达与生效，本模块仅以条件成就状态为输入，两者互补不重叠）；不建模第 146 条通谋虚伪表示与隐藏行为（同批 `ShamContractHiddenAct` 模块核验，条件拟制与双行为效力结构不同制度）；不建模第 563–566 条合同解除规则（`Contracts/Termination.lean` 核验，本模块的“解除条件”仅指条件成就时法律行为失效，与合同解除权不同）；不建模第 158 条附条件/附期限分类及生效失效一般规则本身，仅衔接其效果方向；不建模“为自己的利益”与“不正当”的动机与裁量认定、条件成就与否的事实查明、拟制适用时点的具体核定，以及条件成就后当事人之间的返还与损害赔偿。日期以日序号表示，金额以分（fen）计量；本模块不计算期间，期间口径与 `CivilTimeLimits.lean` 一致。
---

## 限制民事行为能力人实施的行为与追认前撤销权

[《民法典》第 137、145 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)自 2021 年 1 月 1 日施行，[总则编解释第 5、29 条](https://www.court.gov.cn/zixun/xiangqing/347221.html)自 2022 年 3 月 1 日施行。[LimitedCapacityRatification.lean](../CnLaw/Semantics/CivilCommercial/GeneralProvisions/LimitedCapacityRatification.lean)通过 `sources` 核验六个款位，复用 `ContractFormationTiming.effectiveDay` 选择追认生效事件。时点为行为后同一时间轴上的序号。

| 核验内容 | 证明 |
|---|---|
| 第 145 条第一款、解释第 5 条。纯获利益或与本人能力相适应时可以独立实施。其他行为已有法定代理人事先同意也无需追认，适应性由外部核定 | `no_ratification_needed` |
| 第 137 条、解释第 29 条。对话看相对人知悉内容，普通非对话看表示到达。数据电文有约定从约定，否则指定系统看进入，未指定看知道或应当知道电文进入其系统 | `paper_arrival`、`conversation_knowledge`、`data_agreement`、`designated_entry`、`undesignated_knowledge` |
| 第 145 条第二款。仅善意相对人对尚待追认的行为有权通知撤销。未催告时单纯沉默不产生拟制拒绝。追认函时点 12 到达，时点 11 尚可撤销，12 已不可 | `may_revoke_iff`、`no_demand_silence`、`effective_boundary`、`examples` |
| 须依赖追认时点却缺少关键事实，或未指定系统且无另约时知悉早于已知进入时点，`mayRevokeByNotice` 返回 `none` 待查 | `missing_time`、`needs_review_iff` |

限本人已实施行为、尚未催告、未明确拒绝或先行撤销、没有其他效力障碍。善意及通知事实由外部核定。单纯沉默排除第 140 条允许将沉默视为意思表示的情形。数据电文的 `agreedEffectiveDay = none` 表示确无另约，有另约但约定时点未明的情形不在输入范围。不计算催告后期限，不推断已行使撤销的效果或追认的溯及力。

## 《民法典》无权代理三段悬崖（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/UnauthorizedAgencyTriple.lean`）

语料依据：`corpus/civil_code_general.md`（第 171 条，第 629–635 行，全条四款逐字引用）。本专题为现行规则正面实现核验（21 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 171 条第 1 款：没有代理权、超越代理权、代理权终止后三种形态同一规则；未经追认对被代理人不发生效力 | `AuthorityDefect`, `unauthorizedAgency`, `effectiveAgainstPrincipal` | `art171_three_defects_all_unauthorized_concrete`, `art171_three_defects_same_outcome` |
| 第 171 条第 2 款：自收到通知之日起三十日内追认（第 129/130 日有效、第 131 日无效）；未作表示视为拒绝追认 | `lastRatificationDay`, `withinRatificationWindow`, `classifyRatification`, `silenceDeemedRefusalAt` | `art171_ratification_window_cliffs_concrete`, `art171_within_window_iff`, `art171_effective_iff_timely_ratification`, `art171_silence_deemed_refusal_cliffs_concrete`, `art171_explicit_refusal_never_effective`, `art171_late_ratification_is_refusal` |
| 第 171 条第 2 款后段：追认前善意相对人的撤销权与追认/撤销竞合（先到先得、三态互斥穷尽） | `timelyRatificationDay`, `validRevocationDay`, `resolveEffect`, `AgencyEffect` | `art171_revocation_before_ratification_wins_concrete`, `art171_ratification_before_revocation_wins_concrete`, `art171_no_revocation_means_effective_concrete`, `art171_ratification_revocation_mutually_exclusive`, `art171_effect_trichotomy`, `art171_bad_faith_no_revocation` |
| 第 171 条第 3 款：未被追认时善意相对人的履行/赔偿选择权及履行利益上限 | `recoverableDamages`, `goodFaithReliefAvailable` | `art171_damages_cap_concrete`, `art171_recoverable_damages_capped`, `art171_recoverable_none_when_expected_none`, `art171_recoverable_none_when_claimed_none`, `art171_bad_faith_bars_good_faith_relief` |
| 第 171 条第 4 款：相对人知道或应当知道时无权代理的过错分担（份额和恒等于 100%） | `actorFaultShare` | `art171_fault_shares_conserved`, `art171_fault_liability_iff` |

**建模边界：**本模块不建模相对人善意的事实认定、催告与撤销通知的形式及到达时点、三十日窗口的闰年与休假日日历调整、履行利益与赔偿额的事实核算及过错比例裁量。日期按绝对整日在同一时间轴上比较，三十日窗口以“收到日加 30 日为最后可追认日”建模，期间的起算（第 200–201 条）与节假日顺延（第 203 条）已被 `CivilTimeLimits.lean` 参数化为 `Calendar` 输入，由该模块另行核定，个案末日调整须另行核定。与同批 `self-dealing-agency`（第 168 条自我交易）分工互补；与 `Contracts/Termination.lean`（第 563–566 条合同解除）条文不重叠。
---

## 破产分配额提存后的再分配

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日起施行）第 118、119 条。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Deposit.lean)从管理人已提存的一笔货币分配额开始。排除第 117 条附生效条件或解除条件的债权。

| 分配时的分类 | 再分配条件 | 法律效果与执行主体 |
|---|---|---|
| 第 118 条，限已确定可领取而未领取 | 自最后分配公告之日起满二个月仍不领取 | 视为放弃受领分配的权利，管理人或者人民法院应分给其他债权人 |
| 第 119 条，诉讼或者仲裁未决 | 自破产程序终结之日起满二年仍不能受领分配 | 人民法院应分给其他债权人，本条未规定视为放弃 |

`collectible_iff` 和 `pending_iff` 包含恰好届满的时点。输入为外部核定的整月数（二年按 24 个月表示），不按固定天数折算。起点未发生记为 `none`。相应受领状态持续时，起点未发生或期限未满均继续提存（`hold_iff`）。固定受领事实，改变另一类起点不影响判断（`closure_irrelevant`、`notice_irrelevant`）。未决款已能受领但未领取，不触发第 119 条。状态变化后的给付或改类另核。

`process` 仅记录向其他债权人的转出。每笔固定类别，每次沿用上次余额（分）。`transfer_iff` 核对主体与正余额，`release_then_stop`、`single_transfer` 和 `conservation` 证明任意次处理至多全额转出一次，转出总额加余额等于初始金额。外部须核实事实、时间顺序及同笔身份，不模拟重新入账或其他债权人之间的分摊。

## 《民法典》自己代理与双方代理的同意/追认除外（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/SelfDealingAgency.lean`）

语料依据：`corpus/civil_code_general.md`（第 168 条，第 615–617 行，全条两款逐字引用）。**语料卷册更正（三处声明之三）**：第四批菜单标注 `civil_code_contracts`，但第 168 条属总则编代理节，实际收录于 `corpus/civil_code_general.md`，本模块按语料实际归属逐字引用。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 168 条第 1 款：自己代理禁止；经被代理人同意或者追认的除外 | `AgencyShape.selfDealing`, `PrincipalApproval`, `approved`, `approvalsSufficient` | `art168_self_consent_exception_iff`, `art168_self_prohibited_without_approval` |
| 第 168 条第 2 款：双方代理禁止；经被代理的双方同意或者追认的除外 | `AgencyShape.dualAgency`, `counterpartyApproved`, `approvalsSufficient` | `art168_dual_both_required_iff`, `art168_dual_one_sided_ineffective` |
| 同意与追认等值；追认日 `Option Nat`（`none` 未追认 / `some d` 已追认） | `approved`, `effectOf`, `resolveEffect` | `art168_consent_ratification_equivalent`, `art168_consent_alone_sufficient`, `art168_ratification_alone_sufficient`, `art168_ratification_none_not_approval`, `art168_ratification_some_is_approval` |
| 效力与交易对价独立（500,000 分算例，含 `none` 缺省） | `SelfDealingCase.consideration`, `resolveEffect` | `art168_consideration_independent`, `art168_consideration_independence_concrete` |
| 效力二态穷尽、互斥与批准数守恒（自己 1 方 / 双方 2 方） | `TransactionEffect`, `requiredApprovals`, `presentApprovalCount`, `approvalCount`, `counterpartyApprovalCount` | `art168_effect_trichotomy`, `art168_effect_mutex`, `art168_effect_iff_approval_count_conserved` |
| 两维四象限悬崖锚与追认锚（同意/未同意 × 自己/双方；第 30 日追认） | `selfCase`, `dualCase`, `resolveEffect` | `art168_self_dealing_quadrant_cliffs_concrete`, `art168_dual_agency_quadrant_cliffs_concrete`, `art168_ratification_suffices_concrete` |

**建模边界：**本模块不建模被代理人同意或追认的意思表示形式与到达时点、双方代理中各方被代理人的认定、交易对价与合同履行的事实核算，以及经同意或追认后行为的撤销事由（第 147–151 条撤销权簇另行核验）。本条不涉期间计算，无起算与末日规则；期间的日历调整（第 200–204 条）由 `CivilTimeLimits.lean` 参数化为 `Calendar` 输入，与本模块无重叠。与同批 `unauthorized-agency-triple`（第 171 条无权代理）分工互补——本模块处理第 168 条禁止及例外，不处理无权代理；与既有 `Contracts/Termination.lean`（第 563–566 条合同解除权行使期限与解除后果）条文不重叠。
---

## 《民法典》减损义务的损失切割与合理费用负担（`CnLaw/Semantics/CivilCommercial/Contracts/DamageMitigationSplit.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 591 条，语料实际位置第 539 行）。本专题为现行规则正面实现核验（17 条公开定理），与既有 `ContractTermination`（第 563–566 条解除规则）及同批 `UnforeseeableDamagesCap`（第 584 条可预见性上限）分工互补、条文不重叠，不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 591 条第 1 款：未采取适当措施且致使损失扩大时不得就扩大部分请求赔偿的构成要件与损失切割 | `MitigationFacts`, `disallowedLossFen`, `compensableLossFen`, `totalLossFen` | `art591_loss_split_concrete`, `art591_disallowed_eq_expanded_iff`, `art591_disallowed_pos_iff`, `art591_no_causation_no_disallowance`, `art591_omission_without_causation_concrete`, `art591_zero_expansion_concrete` |
| 第 591 条第 1 款：采取适当措施不发生切割、切割额锁定与单调边界 | `compensableLossFen`, `disallowedLossFen` | `art591_mitigated_full_compensation`, `art591_mitigated_expansion_concrete`, `art591_mitigation_taken_increases_compensable`, `art591_cut_equals_expanded_when_omission`, `art591_disallowed_monotone`, `art591_compensable_le_total`, `art591_compensable_eq_total_iff_no_disallowance` |
| 第 591 条第 2 款：防止损失扩大支出的合理费用由违约方负担、`Option Nat` 兜底与违约方负担守恒 | `breacherMitigationCostFen`, `breacherTotalBurdenFen` | `art591_cost_some_passthrough`, `art591_cost_none_zero`, `art591_total_burden_conserved` |

**建模边界：**何者为「适当措施」的裁量认定、未采取适当措施与损失扩大之间因果关系的举证与认定、损失数额与扩大数额的事实核定、减损费用的合理性认定与数额核定，均属外部事实认定，不在本模块建模。与同批 `UnforeseeableDamagesCap`（第 584 条可预见性上限）分工：第 584 条划定违约方赔偿责任的上限，本模块在该上限之内再行减损切割，两模块先后衔接、条文不重叠。与既有 `ContractTermination`（第 563–566 条）分工：解除权成立与解除后果由他模块建模，本模块仅以违约已发生为前提，不处理解除。第 592 条双方违约与有过失的酌减亦不在本模块建模。金额以分（fen）计量；日期以日序号自然数表示；第 591 条不含期间规则，期间口径与 `CivilTimeLimits.lean` 一致（第 201 条次日起算、闭区间），第 200–204 条末日规则已被该模块参数化为 `Calendar` 输入，与本模块无交叉。

## 受理前个别清偿的撤销请求与多项例外

[企业破产法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2007 年 6 月 1 日施行）第 2 条第 1 款、第 32 条及[破产法规定（二）](https://www.court.gov.cn/fabu/xiangqing/282631.html)（2020 年修正，2021 年 1 月 1 日起施行）第 9 条第 1 款、第 10 条、第 14 至 16 条。对应[法律语料](../corpus/enterprise_bankruptcy_law.md)、[解释语料](../corpus/bankruptcy_interp2.md)及 [PaymentAvoidance](../CnLaw/Semantics/CivilCommercial/Bankruptcy/PaymentAvoidance.lean)。

- 限管理人依据第 32 条请求撤销一笔已核实的个别清偿并返还财产。清偿时企业法人不能清偿到期债务，还须资产不足以清偿全部债务或明显缺乏清偿能力。复用 `transferredAvoidanceWindow`，直接进入破产程序取受理日，两类转入依第 10 条取行政撤销决定日或强制清算申请受理日。用核定日历给出六个月日序差，回溯下界计入，参照日当天及以后留待另核（`window_iff`）。
- 第 14 条看清偿时债务人自有担保财产价值是否低于债权额，部分清偿仍与债权额比较（`one_fen`、`partial_payment`）。第 15 条对诉讼、仲裁、执行程序中的清偿另予保护，债务人与债权人恶意串通且损害其他债权人利益的除外（`proceeding_iff`）。各项独立核验，满足其中一项但书不会排除其他保护。
- 第 16 条涵盖维系基本生产需要的水费、电费等，劳动报酬、人身损害赔偿金及其他使债务人财产受益的清偿。任一情形均阻却本项请求（`protected_purpose`）。外部核定事实及用途，缺失时传 `none` 待核。零跨度、零清偿或清偿超过债权额均为非法输入（`invalid_iff`）。`support_iff` 仅核对上述撤销要件，不计算返还数额，不推断其他撤销依据。

## 破产受理与管理人接管财产的程序效力

[《企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日施行）第十三、十九、二十条。[BankruptcyProcedure.lean](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Procedure.lean) 按同一申请的事件先后计算，不要求跨日。受理时指定管理人，接管指管理人实际接管债务人财产。只输入已核实事项，事实不全传入 `none`。输出 `none` 表示本模型不作判断。

| 范围 | 证明 |
|---|---|
| 任意记录中，进入接管阶段当且仅当存在先受理、后接管的事件对。受理前误录的接管不算。 | `taken_iff` |
| 受理时债务人财产上的既有保全应解除、未完执行应中止，后续任意接管或重复受理记录不改变要求。 | `property_after_accept` |
| 有关债务人、已开始未终结且无特别规则的民事诉讼或仲裁先中止，接管后继续。追加接管恰在等待接管阶段改变此类案件的处理要求。 | `dispute_after_accept`、`takeover_change_iff` |
| 受理前、事实缺失或范围外的完整分支，包括新保全、已终结案件和特别规则。 | `outside_iff` |

联核[《破产法规定（二）》](https://www.court.gov.cn/fabu/xiangqing/282631.html)（2020 年修正，2021 年 1 月 1 日起施行）。第五、七条分别涉及未中止执行的纠正和相关单位知悉受理后及时解除保全。第六条的破产保全、第八条的宣告前驳回申请或依主法第一百零八条终结程序时的恢复机制另行处理。第二十一条所列个别清偿诉讼由调用方标为特别规则，其后续处理另查。第二十二条所述生效判决或调解书未执行完毕的，相关执行仍归第十九条。第二十三条涉及受理后另行起诉，超出未决案件范围。

## 行政许可补正告知与受理起点

[《行政许可法》](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2025/art_21528ccf799f49fa90ff0418b4b8bebb.html)（2019 年 4 月 23 日修正施行）第 32 条第 1 款、第 82 条，对应全国库 `Administrative.S043`。[Intake.lean](../CnLaw/Semantics/Administrative/Licensing/Intake.lean) 限适用一般规定、已经核实申请事项与机关职权的情形。

- `handle` 区分依法无需许可（即时告知不受理）与需许可但不属本机关职权（即时决定不予受理并告知向有关行政机关申请）。有权机关应允许当场更正可以当场更正的错误，再看材料是否齐全、符合法定形式。具备这两项条件就应受理。更正后仍缺件或形式不符，还要检查补正告知。
- `correction` 用已核实的工作日序号，法定节假日不计入。同日先后关系由外部确认。第 5 个工作日按期限尚未届满的时点观察。机关应当场或在五个工作日内一次告知全部补正内容。按时告全后，申请人依要求交齐全部补正材料即应受理。此处五日约束机关告知，不是申请人补正期限。
- `acceptance_origin` 和 `late_notice_preserves_origin` 核验逾期未告知时自收件日起即为受理，首次告知迟到也不能重置起点。按期只告知部分内容的，提示告知不完整，其受理效力留待核实。事实不清与确认未告知分别处理。收件、首次告知、交齐补正材料、观察日的先后矛盾返回 `invalidDates`。

第 32 条第 2 款另有出具加盖专用印章并注明日期的书面凭证要求。模型不判断凭证合规、许可决定或法院受案条件。[行政许可案件司法解释](https://www.court.gov.cn/fabu/xiangqing/2.html)第 3、6 条涉及通知行为的可诉性和不予答复时的起诉，须区分法院受理案件和行政机关受理申请。

## 行政强制执行的中止与终结

[《中华人民共和国行政强制法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c5b6bfc45a5e45ca91b4a1ad2a1d2d93.html)（2011 年 6 月 30 日通过，2012 年 1 月 1 日起施行）。全国库 `CnLawNational.S.Administrative.S057` 的 `s_39`、`s_40` 对应 `CnLaw/Semantics/Administrative/Enforcement/Suspension.lean`。下表概括条文条件。

| 条款 | 输入与效果 | 定理 |
| --- | --- | --- |
| 第 39 条第 1 款第 1 至 4 项 | 履行确有困难或暂无履行能力、第三人对执行标的的权利主张确有理由、执行可能造成难以弥补的损失且中止不损害公共利益、行政机关认为需要中止的其他情形，任一项成立即中止执行，另有终结事由时按下述约定处理 | `stay_iff`、`start_iff` |
| 第 39 条第 2 款 | 全部中止事由消失且无终结事由时应恢复。没有明显社会危害、当事人确无能力履行、连续中止满三年未恢复，三者须同时具备才不再执行 | `resume_iff`、`remain_iff`、`cease_iff`、`time_alone_insufficient`、`three_year_boundary`、`restart_clock` |
| 第 40 条第 1 至 5 项 | 公民死亡且无可执行遗产，或法人、其他组织终止且无可执行财产，两类均还须无义务承受人。执行标的灭失、据以执行的行政决定被撤销、行政机关认为需要终结的其他情形，各自足以终结 | `party_conditions`、`terminate_iff`、`termination_final` |

模型只处理第 34 条范围内同一次行政机关执行，排除第 3 条另依其他规范处理的措施、第 41 条回转救济、第 42 条协议履行和法院执行。将确无能力视为当前无能力，暂时无能力不能反推确无能力。事实认定与裁量由外部提供。复查须覆盖事由变化和期限届满，按应有结果推进，未模拟机关迟延。按同一起点核定已满日历月，`addedMonths` 仅计新增整月数，恢复后再中止重新计时。同时符合多项时先判终结，同一程序中终结和不再执行均不再转出。这是模型对竞合与后续复查的处理约定。

## 专利侵权产品的合法来源抗辩（`CnLaw/Semantics/CivilCommercial/IntellectualProperty/PatentLawfulSource.lean`）

合读[《中华人民共和国专利法》第七十七条](https://ipc.court.gov.cn/zh-cn/news/view-6241.html)（2020 年修正，[2021 年 6 月 1 日起施行](https://www.cnipa.gov.cn/art/2020/10/18/art_53_153525.html)）与[《最高人民法院关于审理侵犯专利权纠纷案件应用法律若干问题的解释（二）》第二十五条](https://ipc.court.gov.cn/zh-cn/news/view-6238.html)（2020 年修正，[修正决定自 2021 年 1 月 1 日起施行](https://www.court.gov.cn/xinshidai/xiangqing/282641.html)）。仅对两版共同适用的案件逐项评价被诉行为。

- `exempt_iff` 对应第七十七条和第二十五条各款。为生产经营目的使用、许诺销售或销售未经专利权人许可而制造并售出的专利侵权产品，行为人实际不知道且不应当知道这一事实，通过合法销售渠道、通常买卖合同等正常商业方式取得产品，并以符合交易习惯的证据证明来源，方可据此免赔。制造和进口行为不在列。
- `decideClaim` 返回 `some` 即免赔。`unrequested` 区分未提出停止请求，`support_iff` 与 `exception_iff` 刻画第二十五条第一款的应予支持及使用者例外。`payment_changes_iff` 证明固定其他认定后，补足已付合理对价的证明恰在抗辩成立且权利人请求停止使用时改变结果。`use_vs_resale` 对照三种行为。`outside_iff` 中的 `none` 不推定应赔或应停止。
- [《最高人民法院关于知识产权民事诉讼证据的若干规定》第四条](https://www.court.gov.cn/fabu/xiangqing/272241.html)（2020 年 11 月 18 日起施行）涉及购货渠道、合理价格、直接供货方等及不知情推定。模型接收证据评价后的认定，区分来源证明与已付合理对价的证明，不自动推定善意。解释（二）第二十六条基于国家利益、公共利益以合理费用替代停止行为的裁量另行处理。

## 企业破产法第 62、63 条的会议排期（`CnLaw/Semantics/CivilCommercial/Bankruptcy/Meeting.lean`）

[企业破产法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日施行），库内文本见 `corpus/enterprise_bankruptcy_law.md`。

- 第 62 条第 1 款与第 63 条。按日序排除申报期满当日，限无顺延情形。首次须法院召集，期满后第 1 至 15 日均在窗口内（`first_iff`）。普通程序下，仅就这两条，存在可行首次会议日期当且仅当法院召集且管理人至迟于申报期满日已通知每位已知债权人。取期满后第 15 日即可（`first_feasible`）。
- 第 62 条第 2 款。法院认为必要、管理人或债权人委员会向主席提议均可独立触发（`independent_ground`）。债权人向主席提议按债权总额计算，区别于第 64 条表决口径。总额和同一提议群体去重后的金额由外部核定，以分计。最低额为总额的四分之一向上取整，任意等额拆分不改变结果（`quarter_iff`、`split_claim`）。无提议且法院未认为必要时不触发。仅依债权人提议且总额为零或提议超额时，依据无法核定（`quarter_invalid`）。
- 第 63 条。输入完整名册，每位已知债权人对应一个管理人有效通知日或缺通知标记，空表仅限确无已知债权人。漏通知或提前量不足即返回否，否则保留召开依据的判定，包括未定（`missing_notice`、`short_notice`、`unresolved_iff`）。

[法发〔2020〕14号](https://www.court.gov.cn/fabu/xiangqing/227391.html)第 13、16 点的快速审理口径单列。仅在已查明适用快速审理且全体已知债权人同意具体缩期时使用 `fastAgreed`（覆盖 1 至 14 日）。不核验另行告知议案内容的三日期限、第 14 条法院通知公告、第 84、96 条特别召集安排或该意见第 12 点的撤销救济。结果不作漏洞定性。

## 未就业配偶的生育医疗费用与生育津贴 (`CnLaw/Semantics/Social/MaternityInsurance/Benefits.lean`)

[《社会保险法》（2018 年修正）](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)第 54–56 条，复用 `corpus/social_insurance_law.md`。身份与法定类别由外部核定。`none` 表示必要事实待核，`some true` 表示进入国家规定的待遇核验，`some false` 仅排除本次主张的依据。其他独立依据及第 56 条第 2 款的工资计发规则不在本模型范围内。

| 条款与边界 | 模型 | 定理 |
|---|---|---|
| 第 54 条第 1 款，缴费或身份不明时两项均待核，确认未缴费或两种身份均不符时排除本路径 | `Claim`, `Basis` | `missing_common_facts`, `unpaid`, `neither_basis` |
| 第 54 条第 1、2 款及第 55 条，职工和未就业配偶均核验生育、计划生育及法律法规规定的其他项目 | `medical`, `Expense` | `same_medical_scope`, `medical_scope`, `missing_expense`, `outside_expense` |
| 第 56 条第 1 款，女职工生育享受产假、计划生育手术休假或法律法规规定的其他情形 | `allowance`, `Circumstance` | `employee_allowance_scope`, `missing_employee_event`, `outside_event` |
| 第 54–56 条，配偶单凭该身份不能取得津贴，职工休假事实不影响这一结果 | `medical`, `allowance` | `spouse_no_allowance`, `spouse_joint_claim` |
## 《工伤保险条例》第20条　工伤认定决定期限（`CnLaw/Semantics/Social/WorkInjury/DecisionPeriod.lean`）

沿用仓内[第17条节录](../corpus/work_injury_regulation_article_17.md)和[第35条节录](../corpus/work_injury_regulation_article_35.md)的版本（国务院令第586号修订，2011年1月1日起施行）。第20条原文另据[国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=610)核对，见模块开头。

| 条款 | 核验规则 | 定理 |
|---|---|---|
| 第1、2款 | 社会保险行政部门自受理起一般有60日作出决定。事实清楚且权利义务明确时为15日。无中止且经过16日仍未决定，仅后一类超期。 | `limit_cases`、`day_sixteen` |
| 第3款 | 必须以司法机关或有关行政主管部门的结论为依据时，仅扣除该结论尚未作出期间。扣除后恰满15日或60日仍在期内，再过一个计入期限的日子即超期。 | `overdue_eq`、`last_day`、`next_day`、`fully_suspended` |
| 第1至3款的输入校验 | 任一明确性判断、计时终点或中止情况未知，或中止日数超过经过日数，`overdue` 返回 `none`（待核）。 | `pending_review_iff` |

`Endpoint` 记录受理至核验日（未决定）或实际决定日的经过日数。`Suspension` 由外部核实，汇总截至该终点已结束和仍在持续的法定中止期间，重叠日只计一次。模型不推算日历起讫、节假日顺延，也不核验第17条申请期限或第20条第1款的书面通知义务。

## 深圳工资延期支付的五日与十五日界限

[《深圳市员工工资支付条例》第十二条](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)（市人大常委会公告第二〇五号，第四次修正文本自 2025 年 12 月 5 日起施行）。本次修正未改第十二条。

> 第十二条　用人单位因故不能在约定的工资支付日支付工资的，可以延期五日；因生产经营困难，需延期超过五日的，应当征得本单位工会或者员工本人书面同意，但是最长不得超过十五日。

`CnLaw/Semantics/Social/WagePayment/ShenzhenWageDelay.lean` 的 `assess` 只判断本条是否允许该次延期。调用前按第 2、3 条确认主体与工资范围，排除公务员、参照公务员管理的人员等。按第 9–11 条确定普通工资支付日。首月合并支付、支付日遇法定休假节日或休息日须在之前的工作日支付，以及第 13 条解除或终止劳动关系的结算，均不在模型内。输入为已核定的总延期日数及事实，模型不推算日历或认定证据。

- `noDelay_iff` 仅在零日返回未延期。`through_five` 证明第 1–5 日须因故不能按约支付，书面同意不能替代该前提。
- `six_to_fifteen` 证明第 6–15 日须因生产经营困难确需该次延期，且本单位工会或员工本人至少一方书面同意。`no_writing` 排除超过五日而双方均未书面同意的情形。
- `past_cap` 证明任何理由与同意组合均不能突破十五日。第 58 条第（四）项在界定无故拖欠工资时排除不可抗力。超出第十二条许可范围不能单独推出无故拖欠或处罚结论。

## 提前退休一次性补贴的分年计税

[财税〔2018〕164号](https://12366.chinatax.gov.cn/bzds/081/081-5-15.html)第五条第（二）项单独适用综合所得税率表。第九条第（十三）项自2019年1月1日起废止[国家税务总局公告2011年第6号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194213/content.html)第二条的按月算法。模型取其第一条所述情形，居民个人尚未到法定退休年龄，正式办理提前退休手续，机关或企事业单位按统一标准发给一次性应税补贴。该分类由调用者核实。第五条第（一）项解除劳动关系补偿、第（三）项内部退养补贴、2019年前取得或年度数为零均返回 `none`（`excluded_iff`）。

[个税法（2018年修正）](https://www.chinatax.gov.cn/chinatax/n810219/n810744/n3752930/n3752974/c3970366/content.html)第六条第一款第一项和税率表一提供每年6万元费用标准和七档税率。速算扣除数对照[税务总局公告2023年第3号附件1](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5196795/content.html)，仅用该表核数。办理手续至法定退休年龄的实际年度数 n 须已核定为正整数。模型不推算退休年龄、零头月份折年或申报舍入。

[Lean](../CnLaw/Semantics/Economic/Taxation/EarlyRetirementTax.lean) 以分计补贴，扣除 6,000,000 × n 分后取非负余额 x。按 x/n 选档时将门槛乘 n，避免截断。合计税额以百分之一分表示，等于 x × 税率百分数减去年度速算扣除数（分）× n × 100。`assessed` 和 `tax_eq_progressive` 核对边际累加，`zero_iff` 刻画零税额，`thresholds` 核对六道上限及总额多一分的档位，`annual_agreement` 与已有单年整分模型对照。[认领 #608](https://github.com/lean-cn-law/lean-cn-law/issues/608)

## 委托招聘材料与审查（`CnLaw/Semantics/Social/Employment/EntrustedRecruitment.lean`）

[《人力资源市场暂行条例》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d0f9fd2e7dcb4286a55c87b188f38bbc.html)（国务院令第700号，2018年6月29日公布，2018年10月1日起施行）第2、26条。第2条的适用范围、特别规定是否优先、机构是否接受用人单位委托招聘人员均由外部核定。

| 核验问题 | 模型与证明 |
| --- | --- |
| 境内通过人力资源市场招聘，无优先适用的法律、行政法规或国务院特别规定，且机构已接受委托时，分别返回机构是否要求提供全套材料、所交种类是否齐全、审查情况。其余情形不作判断。 | `check_iff`、`outside_iff` |
| 招聘简章、经办人的身份证件、用人单位的委托证明均必需。营业执照与有关部门批准设立的文件至少有一种，可兼有。 | `complete_iff`、`establishment_alternatives`、`no_establishment_evidence`、`missing_mandatory` |
| 无材料可审时返回空值。清单非空时，逐份检查是否审查真实性和合法性，含同类多份和种类不齐的情形。任何齐全清单都可能有漏审。 | `review_none_iff`、`review_done_iff`、`review_pending_iff`、`complete_without_review` |

材料归类、要求提供的行为和每份材料的审查行为均为输入。已审查不保证材料真实、合法。[《人力资源服务机构管理规定》第16条](https://www.lxs.gov.cn/lxs/zwgk/zjdbmxx/bm/lxsrlzyhshbzj/fdzdgknr/BMWJ/art/2023/art_4983af2c5d3f47919ecbda14d353c848.html)（人社部令第50号，2023年8月1日起施行）亦将两种设立凭据并列为选择项。可依法通过企业银行结算账户等途径确认委托关系，模型不限定证明载体。招聘信息管理制度、存档备核、招聘外国人的特别要求及法律责任另行判断。

## 上海工伤辅助器具的更换、重新确认和费用

[《上海市工伤保险辅助器具配置管理实施办法》](https://rsj.sh.gov.cn/tshbx_17729/20241220/t0035_1429542.html)（沪人社规〔2024〕23号，2024-11-30 至 2029-11-29）。`CnLaw/Semantics/Social/WorkInjury/ShanghaiAssistiveDevice.lean` 对符合第二条的本市普通合规配置分别判断以下事项。

| 条款 | 判断与后果 | 定理 |
|---|---|---|
| 第十二条第一款、第十一条 | 达到最低使用年限且需要更换，先到市社保经办机构办手续，再持确认书自主选择协议机构。机构按目录和服务协议及时服务并如实记录配置及更换信息。 | `agency_iff`、`no_replacement`、`at_minimum` |
| 第十二条第二款 | 伤残变化需配置、原器具无法继续使用需重新配置、原阶段性器具需再次配置，任一情形均按第七、八条办理确认。与上款可同时触发，两款间的顺序另核。 | `confirmation_iff`、`concurrent_at_minimum` |
| 第十三条第二款 | 年限内确需维修或更换时，质量或服务问题由协议机构负责维修、更换并承担费用。本人使用不当由工伤人员承担费用。原因不明、混合或其他原因留待核实。 | `provider_iff`、`worker_iff`、`pending_iff`、`outside_iff` |

最低期限取目录核定的正月数，已用整月按第十一条记录的起始日期核定，期限届满即退出年限内分支。维修、更换按实际所需项目处理，金额以分输入。`last_month_before_minimum` 和 `initial_zero_and_one_fen` 检查期满前一个月和起始时的费用边界。模型只标记程序，未核验服务记录是否完整。

第十三条第一款规定合规配置费用含安装、维修、培训等，由基金支付，市社保经办机构与协议机构结算（假牙配置除外）。模型不从第二款未定责推断基金支付。假牙、异地配置或更换、超范围或超限额及非协议机构、应参未参或未按规定缴费分别另核第十四、十五、二十、二十二条。第二十四条也将实施前已确认、现需配置或达到最低使用年限后需更换的情形纳入本办法。

## 基层工会人员劳动合同的自动延长

[《中华人民共和国工会法》第十九条](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)（2021 年 12 月 24 日修正，2022 年 1 月 1 日起施行）适用于基层工会主席、副主席或者委员。以下核验限于任职日仍有剩余期限的固定期限劳动合同。`CnLaw/Semantics/Social/LaborContract/UnionContractExtension.lean` 以同一单位的正整数表示各段期限。

- 无例外时，专职人员在原剩余期限上加实际任职期间（`fullTime_adds_service`）。非专职人员仅在剩余期限短于任期时补足至任期期满，等长或更长均保持原值（`nonFullTime_short`、`nonFullTime_equal_or_longer`）。
- 任职期间个人严重过失或达到法定退休年龄，任一项成立即排除两类人员的本条增量（`excluded`）。`fullTime_extends_iff` 和 `nonFullTime_extends_iff` 分别给出严格增加的充要条件。`never_shortens` 仅说明本条计算不会扣减原期限，不能据此认定合同继续履行。
- 若任职期间等于任期且无例外，两者的差额等于原剩余期限与任期的较小值（`same_duration_gap`）。例如任职日剩 12 个月，任职期间和任期均为 36 个月，专职加总为 48 个月，非专职补足至 36 个月。

**裁判边界。** [最高法工会法司法解释第二条](https://www.court.gov.cn/zixun/xiangqing/282621.html)（法释〔2020〕17 号修正，2021 年 1 月 1 日起施行，沿用修法前第十八条编号）将个人严重过失限定为劳动法第二十五条第（二）至（四）项情形。模型接收已核定的过失和退休年龄事实。该解释规定，法院在劳动争议中确定专职人员延长的劳动合同期限时，从工会职务任职期限届满之日起计算，延长时长等于任职期间。上述 48 个月仅表示任职日原剩余期限与法定增量之和，不据此推算裁判中的合同到期日。

## 上海鉴定前辅助器具配置（`CnLaw/Semantics/Social/WorkInjury/ShanghaiAssistiveReview.lean`）

[《上海市工伤保险辅助器具配置管理实施办法》](https://rsj.sh.gov.cn/tshbx_17729/20241220/t0035_1429542.html)（沪人社规〔2024〕23号，第24条规定2024年11月30日至2029年11月29日有效）。限本市认定工伤、劳动能力鉴定前因伤情需要配置且申请已受理的情形。第3、8条指向作出工伤认定所在地的区劳鉴委。本人因身体等原因无法申请时，近亲属或用人单位可代办初次申请。第7条鉴定时确认、第10条住院康复阶段性配置和第24条施行前已确认的过渡情形另论。第12条第二款转引第7、8条时仅取符合本模型前提的路径。

第8条第三款的 `confirmationOK` 核验受理后60日内组织专家确认并出具。输入假定专家确认在出具前或当日完成。`deliveryOK` 从作出日起分别核验15日内送达本人和单位，另核验已告知市社保经办机构，未计算告知日期。第9条的 `review` 从本人收到日起算15日，有异议并向原劳鉴委申请的，由该委另行组织专家复核并作出本次确认的最终意见。未将另行组织解释为专家必须全部更换。

日序以各起点为偏移0，包含上限，不处理节假日顺延。送达迟延不改变收件起点。收件日未知时不能判断及时性，模型不推断其他救济或逾期后果。

## 劳动仲裁中申请书副本的送达与答辩

[《中华人民共和国劳动争议调解仲裁法》第 30 条](../corpus/labor_arbitration_law.md#L143)（2007 年 12 月 29 日通过，2008 年 5 月 1 日施行）与[《劳动人事争议仲裁办案规则》第 33 条](../corpus/labor_arbitration_case_rules.md#L159)（人社部令第 33 号，2017 年 7 月 1 日施行）共同适用。按规则第 80 条，以下均按工作日核验。[法律原文](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml) · [规章原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229545889175624.pdf)

| 起算事件 | 期限内应完成的行为 | Lean 边界定理 |
|---|---|---|
| 仲裁委受理申请 | 5 个工作日内将申请书副本送达被申请人 | `service_boundary` |
| 被申请人收到副本 | 10 个工作日内向仲裁委提交答辩书 | `reply_boundary`、`unanswered_effect` |
| 仲裁委收到答辩书 | 5 个工作日内将答辩书副本送达申请人 | `forwarding_active_iff`、`forwarding_boundary` |

[模型](../CnLaw/Semantics/Procedural/LaborArbitration/Reply.lean)限通常程序首次申请，送达与收件一致。按规则第 19、20 条在外部核定期间和送达事实，各段分别输入经过的工作日数，当日记 0。末日完成仍及时，超过末日区分尚未完成与迟延完成。提交后尚在途不启动转送期限，迟交后仲裁委收到仍启动。排除第 44 条增加或变更请求及第 58 条简易处理经与被申请人协商同意后缩短或取消答辩期的情形。

受理后第 5 个工作日送达，收件后第 11 个工作日仍未提交，答辩已逾期，未答辩本身不阻碍仲裁，转送义务尚未触发（`day_eleven_unanswered`）。不据此提前结束答辩期或推断其他程序条件。[认领 #718](https://github.com/lean-cn-law/lean-cn-law/issues/718)

## 劳动仲裁调解书何时生效（第 42 条）

[《中华人民共和国劳动争议调解仲裁法》第 42 条](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356212.shtml)（主席令第八十号，2008 年 5 月 1 日施行）与[《劳动人事争议仲裁办案规则》第 71–73 条](https://chinajob.mohrss.gov.cn/h5/c/2022-07-15/356204.shtml)（人社部令第 33 号，2017 年 7 月 1 日施行）。模块 `CnLaw.Semantics.LaborArbitrationMediation` 仅核验仲裁庭就全部请求调解的程序，排除部分请求先行出书及调解协议的仲裁审查。

| 第 42 条 | 程序事实与结论 | 定理 |
| --- | --- | --- |
| 第 1、2、4 款 | 裁决前应先调解。调解中有别于调解不成。达成协议且未反悔时应制作调解书，调解不成应及时裁决。 | `procedure` |
| 第 3 款 | 未反悔时，核对仲裁请求、协议结果、仲裁员签名和劳动争议仲裁委员会印章。缺项交复核，不推断当然无效。形式完备时须双方签收才生效。 | `effective_iff`、`incomplete_review`、`pending_iff`、`second_signature` |
| 第 4 款 | 达成协议后，制作前或制作后双方均未被送达时，任一方反悔均应及时裁决。已有一方被送达时反悔，交复核。 | `repudiation_before_issue`、`repudiation_before_service`、`repudiation_after_service_review` |

例如，形式完备且无人反悔，今天仅劳动者签收，调解书尚未生效，明天单位签收时生效。两次观察之间无需等待法定天数。送达由外部认定，不能由未签收推断未送达。反悔以当时的送达情况为准。模型不判定协议本身的效力，也不给“及时”设定固定期限。

## 原内地居民返内地参保时的缴费年限

[《香港澳门台湾居民在内地（大陆）参加社会保险暂行办法》](https://www.nhsa.gov.cn/art/2019/11/30/art_104_6466.html)（人力资源社会保障部、国家医保局令第41号，2019年11月29日公布，第十五条规定自2020年1月1日起施行）。下表对应 `CnLaw/Semantics/Social/SocialInsurance/ReturnInsurance.lean`。

| 依据 | 已核实的事实与处理 | 定理 |
| --- | --- | --- |
| 第十二条 | 适用于本事项的具体安排优先，转按相关规定办理。适用性待查时暂停计算。 | `arrangement_priority`、`unknown_arrangement` |
| 第一条、第七条第二款 | 无适用安排时，核实是否为已取得香港、澳门居民身份的中国公民或已取得台湾居民身份者，且原为内地（大陆）居民。身份不符、身份待查、离开时的选择待查均不推算月数。 | `outside_scope`、`unknown_status`、`status_alone_insufficient` |
| 第七条第二款前段 | 离开时选择保留，返内地就业或居住并继续参保，才合并原年限。条件未成就与事实待查分别标记。 | `combine_iff`、`retained_pending`、`retained_months` |
| 第七条第二款后段 | 离开时已选择终止，原年限不再合并。该判断不以返内地续保为前提。 | `exclude_iff`、`terminated_months` |

`months` 仅汇总同一险种已核定、互不重叠的前后两段整月数。后段尚无计入月份时填零，未知月数不能以零代填。`no_total_iff` 刻画不输出合计的全部分支。模型不引入第一款的养老金条件或书面申请要件，不裁断第二款所涉个人账户储存额的一次性支付、按第十一条免参保的资格或待遇领取资格。

## 就业见习补贴的对象与期满留用率

[《就业补助资金管理办法》财社〔2026〕1号](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)第五条第（一）项、第九、十条。通知落款为2026年1月9日，财政部网页标注1月19日发布。第二十六条规定自发布之日起施行，同步废止财社〔2023〕181号。第二十五条将中央财政相关支出的实施期限列至2030年底。以下以已确认适用本版为前提。

- 单位已吸纳人员参加就业见习。`EmploymentTraineeship.target` 接受离校2年内未就业高校毕业生（包括技工院校高级工班、预备技师班、技师班和特殊教育院校职业教育类毕业生）或16至24岁登记失业青年。年龄和离校期限按核定事实输入。`graduate_independent` 证明第一条路径独立于年龄和失业登记。
- `passes_iff` 和 `barred` 核对个人、单位同一项目与失业保险补贴重复享受的限制，以及不得向机关事业单位在编人员发放补贴的规定。收款对象须另核，不能仅凭见习人员身份推定单位被排除。第十条第一款八类禁止支出由资金管理环节另核。末款允许个人或单位自行确定已申领获得资金的具体用途，明确不受第十条限制。第五条列举见习期间基本生活费、人身意外伤害保险和指导管理费用。模型不将用途例外扩展到其他条文，也不据此解除发放限制。
- `retention` 接收同一单位按适用口径核定的期满总人数和其中留用人数，不自行划定统计期或处理提前退出。总人数为零或留用人数超出总人数时返回 `none`。有效时，`may_raise_iff` 证明最低留用人数为总人数的一半向上取整。省级人力资源社会保障、财政部门结合当地实际确定具体标准。另见[两部门2026年青年就业通知](https://chinajob.mohrss.gov.cn/h5/c/2026-11-06/631916.shtml)第（十二）项，见习期未满签订劳动合同的剩余期限补贴政策执行至2026年12月31日，单独处理。

## 欠薪名单的信用修复与移出

《拖欠农民工工资失信联合惩戒对象名单管理暂行办法》[商务部转载的人社部修订全文](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107184) · [Lean 模型](../CnLaw/Semantics/Social/WagePayment/ListCreditRepair.lean)。第 45 号令原办法自 2022 年 1 月 1 日施行，本专题按第 59 号令自 2026 年 11 月 27 日施行的修订本核验。仅讨论普通列入记录，排除第 15 条撤销修复、恢复列入并重新计期及原信息三年禁申情形，第 19 条破产重整、破产和解企业信用修复另按国务院有关规定办理。事实、周年和工作日均由外部核定。

| 条款 | 核验规则 | 定理 |
|---|---|---|
| 第 11、12 条第 1 款 | 自列入决定作出日起算。尚无移出事由时，用人单位满一年、已改正违法行为并已书面承诺不再拖欠农民工工资，才具备申请资格。 | `application_iff`、`first_anniversary` |
| 第 12 条第 2 款、第 14 条第 1 款 | 通过“信用中国”网站向作出列入决定的人社部门提交书面申请、改正证据和书面信用承诺。材料符合要求应在三个工作日内受理，否则在同一期限内通过该网站告知并说明理由。渠道或机关不符时模型不判断处理结果。 | `intake_cases`、`intake_boundary` |
| 第 13 条 | 即使符合第 12 条，列入期间再次发生拖欠农民工工资违法行为，或因涉嫌拒不支付劳动报酬犯罪正在刑事诉讼期间或已经被追究刑事责任，或有法律、法规和党中央、国务院政策文件规定的其他情形，均不得准予。其他情形须外部核定。 | `passes_iff`、`repeat_blocks` |
| 第 14 条第 2、3 款 | 自受理日起七个工作日内决定。因案情复杂或需核查致无法按期决定且实际采用延期时，延长十个工作日。准予时其他当事人一并修复。决定书制作、交付或送达、同时向网站提供结果及不予修复说明理由等义务未作程序验证。 | `decision_boundary`、`grant_effects` |
| 第 16、17 条 | 作为依据的责令限期支付工资文书依法撤销，原决定机关应撤销列入决定。列入决定已依法撤销、已准予修复、三年期限届满任一项即触发移出、停止在本部门门户网站公开并告知第 9 条有关网站的义务。移出后及时向同级信用信息共享平台共享信息及相关部门按规定终止联合惩戒措施另行落实。 | `revocation_iff`、`revocation_steps`、`removal_iff`、`expiry_boundary` |

## 外国人请求确认劳动关系的三条资格路径

[最高人民法院关于审理劳动争议案件适用法律问题的解释（二）](https://www.court.gov.cn/fabu/xiangqing/472691.html)（法释〔2025〕12号，2025年7月31日公布）[第4条](../corpus/labor_dispute_interp2.md#L23)及[第21条](../corpus/labor_dispute_interp2.md#L111)对应 [ForeignWorkerRecognition](../CnLaw/Semantics/Social/LaborContract/ForeignWorkerRecognition.lean)。

规范查询日从2025年9月1日当日起纳入。个案适用该解释须另行确认。外国人已与中华人民共和国境内的用人单位建立用工关系，并请求确认与该单位存在劳动关系，才进入资格判断。用工事实与待确认的劳动关系分开处理。

| 第4条 | 已认定的事实 | 定理 |
|---|---|---|
| 第（一）项 | 已取得永久居留资格，独立满足 | `permanent_suffices` |
| 第（二）项 | 已取得工作许可，且在中国境内合法停留居留。排除另两项后，两个条件缺一不可 | `permit_route_iff`、`permit_alone_insufficient` |
| 第（三）项 | 按照国家有关规定办理相关手续，独立满足。具体手续是否合规由外部认定 | `formalities_suffice` |

任一项成立即依法支持，多项可并存。`support_iff` 和 `outside_iff` 刻画全部输入，后者仅表示本条未触发支持。`commencement_boundary` 对照施行前一日与施行日，并分别验证三项单独成立。

第21条明示同时废止[解释（一）](https://www.court.gov.cn/zixun/xiangqing/282121.html)（法释〔2020〕26号）第32条第1款。对第33条等此前司法解释规定，与解释（二）不一致的，以解释（二）为准。模型不裁断第33条在具体案件中的适用。

## 违法解除或者终止后，法院认定劳动合同不能继续履行的依据

[最高人民法院《关于审理劳动争议案件适用法律问题的解释（二）》](https://www.court.gov.cn/fabu/xiangqing/472691.html)（法释〔2025〕12号，2025年7月31日公布）第16、21条。对照 `corpus/labor_dispute_interp2.md` 与 `CnLaw/Semantics/Social/LaborContract/ContinuedPerformance.lean`。

| 条款 | 核验范围 | 定理 |
|---|---|---|
| 第21条、第16条首句 | 规范查询日自2025年9月1日起，个案适用该解释，且已认定用人单位违法解除或终止。任一前提不满足即超出模型范围 | `outside_iff`, `discretionary_iff` |
| 第16条第（一）（四）项 | 仲裁或诉讼中期满，须同时排除依法应续订、续延的情形。单位解散，须排除因合并或分立需要解散的情形 | `expiry_iff`, `dissolution_iff`, `merger_alone_insufficient` |
| 第（五）项 | 已与其他用人单位建立劳动关系，且严重影响完成原单位工作任务，或在该关系成立的前提下，经原单位提出仍不与其他单位解除劳动合同 | `other_employment_iff` |
| 第（二）（三）（五）（六）项 | 两处例外并存时，仍须独立检查开始依法享受基本养老保险待遇、单位被宣告破产、第（五）项及其他客观不能履行情形 | `exceptions_preserve_other_grounds`, `no_ground_iff` |
| 第16条裁量 | 具备依据时，法院可以作出该认定，也可以不据此认定 | `both_choices_iff`, `pension_preserves_discretion` |

`assess` 接受外部核定的有效日期（YYYYMMDD）与完整事实。第（六）项须有独立的客观事实支持。没有本条依据不能推出合同一定可以履行。模型不决定案件时际适用、实际裁判或《劳动合同法》第48条救济。第21条同时废止解释（一）第32条第1款，既有 `LaborDispute` 模块已核验该边界。此前最高法司法解释与本解释不一致时以本解释为准，具体冲突由外部判断。

## 期满后继续工作的三类请求

[劳动争议解释（二）第十一、二十一条](../corpus/labor_dispute_interp2.md) · [Lean 模型](../CnLaw/Semantics/Social/LaborDisputes/ExpiryClaims.lean) · [请求对照](labor-judicial-interpretations.md)

法释〔2025〕12号的规范快照自 2025-09-01 起有效。有效日期用 YYYYMMDD 表示。个案适用、实际期满、期满后继续工作均须另行确认。逐项调用 `supports`，无相应请求、缺少必要事实、超出范围或一个月时长为零均返回 `none`（`outside_scope`、`unresolved`）。`some false` 仅表示该款要件未齐。

- 第一款按相同起点、相同单位核定未异议时长和一个月的时长，不固定按 30 天计算。异议已提出时，未异议期间止于异议，不能以全部在岗时间替代。`renewal_iff` 和 `one_month_boundary` 证明严格超过的充要条件及恰满与再多任意正时长的差别。
- 第二款的资格另行核定（`open_ended_result`）。涉及劳动合同法第十四条第二款第三项时，`article14_handoff` 保留同日 `mustSignOpenEndedAt` 的结果，包括待查，不重复计算订约次数。
- 第三款的 `termination_result` 单独核对单位解除事实。该款支持承担法定后果的请求，具体赔偿数额不由本模型确定。

## 个人养老金产品赎回款能否退回原缴费银行卡

本人通过普通银行结算账户缴费，款项进入个人养老金资金账户，再由资金账户扣款购买产品。没有另行规定时，赎回所得 5,200 元（520,000 分）应回到资金账户，直接退到原缴费卡不符合第36条。仅核同一参加人的资金路径，假定制度适用、账户身份和交易性质已经核实。[Lean 模型](../CnLaw/Semantics/Social/Pension/PersonalPensionRedemption.lean) · [Issue #775](https://github.com/lean-cn-law/lean-cn-law/issues/775)

依据[《个人养老金实施办法》](https://jdjc.mof.gov.cn/fgzd/202211/t20221109_3850485.htm)（人社部发〔2022〕70号，依第51条自2022年10月26日印发之日起施行）。

| 条文 | 核验范围 | 定理 |
|---|---|---|
| 第25条 | 资金账户应支持通过商业银行结算账户、非银行支付机构、现金缴费。其他渠道留待核实。银行提供交易划转服务的义务不决定赎回去向。 | `listed_iff`、`unlisted_open` |
| 第36条 | 无另行规定且两端已知时，对任意正整数分赎回款，购买扣款和赎回入账均须用该参加人的个人养老金资金账户。普通卡直接扣款或收款均不符合。 | `positive_route`、`ordinary_debit`、`ordinary_return`、`redemption_5200` |
| 第36条例外 | 优先核实是否另有适用规定。有则转核特别规定，未知则待核。普通规则下任一端或金额缺失、金额为零也待核，这是模型的数据检查。 | `special_iff`、`review_iff` |
| 第37条 | 发行、销售机构应提供便利的购买、赎回等服务。仅核支持产品转换的前提，监管规则和产品合同均符合才满足，任一已知不符合即不满足，其余待核。两项均满足也不自动改变资金路径。 | `conversion_iff` |

赎回与领取分开处理。按[人社部发〔2025〕39号](https://app.www.gov.cn/govdata/gov/202508/19/534954/article.html)第二、三、七条（2025年9月1日起实施），已购买产品的按产品相关规定执行，领取申请核实通过后另有代扣代缴税款和划转至本人社会保障卡银行账户的程序。模型不判领取资格、交易整体效力或立法缺陷。

## 离岗前职业健康检查与继续履行请求

[最高人民法院《关于审理劳动争议案件适用法律问题的解释（二）》](https://www.court.gov.cn/fabu/xiangqing/472691.html)（法释〔2025〕12号，2025年7月31日公布）[第17条](../corpus/labor_dispute_interp2.md#L93-L97)、[第21条](../corpus/labor_dispute_interp2.md#L111)对应 [ExitHealthCheck](../CnLaw/Semantics/Social/LaborContract/ExitHealthCheck.lean)。文本核验日相对施行日 2025-09-01 的天数从零起计，负数排除。最高人民法院此前发布的司法解释与本解释不一致时以本解释为准。个案时际适用另行确认。

- `outside_iff` 核对版本和个案适用、接触职业病危害作业、单位未按规定组织离岗前职业健康检查、双方解除劳动合同后劳动者请求继续履行。任一前提不满足即退出。
- `exception_iff` 与 `support_iff` 遍历同一案件中单位组织的全部相关检查。按已查明的事件顺序，以安排位置加非负间隔表示检查确认未患职业病或无正当理由拒检的位置。模型要求相应事实整体早于一审法庭辩论终结，不另设报告送达期限。仅安排、查出职业病或有正当理由拒检均不能单独触发例外。
- `late_irrelevant` 覆盖恰在终结时及此后，`refusal_then_late_check` 对照此前拒检有无正当理由。空表表示确认无相关安排。事实不全、先后不明或正当理由待认定时暂不输入。

## 网络招聘平台的服务完成起算与两类信息保存（`CnLaw/Semantics/Social/Employment/OnlineRecruitment.lean`）

[《网络招聘服务管理规定》](https://rsj.pds.gov.cn/contents/44485/690203.html)（人社部令第44号，2020年12月18日公布，依第41条自2021年3月1日起施行；[北京市政府现行有效文本](https://www.beijing.gov.cn/zhengce/zhengcefagui/202203/t20220301_2619144.html)）。适用于以网络招聘服务平台方式从事网络招聘服务的人力资源服务机构。

- 第25条的 `admissionOK` 核对是否要求申请入驻的人力资源服务机构提交营业执照、地址、联系方式、人力资源服务许可证等真实信息，是否核验、登记、建档和定期核验更新。第26条的三年下限不直接套用于登记档案。
- 第26条第二句规定“招聘信息、服务信息保存时间自服务完成之日起不少于3年。”对同一服务，先从外部确认完成事实和两类信息的归属。`check` 按招聘信息、服务信息的顺序分别返回结果。招聘信息发布早于施行日、完成日缺失或早于发布日、招聘信息保存截止或观察日早于其发布日，整体返回 `none`（`refused_iff`）。服务信息的发布日期与保存时间须另行核对。招聘信息在发布后、完成前中断仍可核验。在范围内变动发布日期不改变起算点（`completion_controls`）。
- 每类取自该类信息发布起连续保存的最后完整日。已中断且未留足或确认从未记录，返回 `some false`；仍在观察且未到期或证据不明，该项返回 `none`（`observation_pending_iff`）。两类都留足才通过时长核验（`both_iff`、`either_short`）。第26条第一句的完整性、保密性、可用性另查。通过不授权删除。
- 第37条的 `referral` 仅处理已独立认定的不履行核验、登记义务或不履行保存义务。按任一项成立建模，由人力资源社会保障行政部门依《电子商务法》第80条处罚，法律、行政法规对处罚另有规定的从其规定（`override_iff`）。处罚例外按具体行为输入，两项适用规定不同时分别调用。不从时长结果自动认定违法或计算罚款。公共人力资源服务机构另查第38条的责令改正和拒不改正处分，不进入此函数。

按公历三周年对应日届满核算，无对应日取当月末日。这是模型约定，第26条未细化闰日算法。2022年1月1日发布，7月1日完成，任一类仅留至2025年1月15日结束后即删除，另一类留足也无法补足。留至6月30日仍差一天，两类均留至7月1日届满才达到下限（`january_loss`、`july_boundary`）。

## 非定点就医的急诊、抢救例外与代结算禁令（`CnLaw/Semantics/Social/MedicalInsurance/DesignatedSettlement.lean`）

[《医疗机构医疗保障定点管理暂行办法》](https://www.nhsa.gov.cn/art/2021/1/8/art_37_4243.html)（国家医疗保障局令第 2 号，2020 年 12 月 30 日公布，2021 年 2 月 1 日起施行）。本项只核验该版本适用期间的支付与结算规则。

参保人在非定点医疗机构普通门诊花费 800 元（80,000 分），既非急诊也非抢救，基金不支付。若同一笔费用已认定为急诊，即使没有抢救，也不能仅因“非定点”拒付，其他支付条件仍须审核。定点医院仍不得为该非定点机构提供医保结算（`outpatient800`）。

| 条款与主体 | 判断边界 | 定理 |
|---|---|---|
| 第 33 条，参保人员就医费用 | 定点就医或已认定急诊、抢救任一项时，`classify` 保留原费用供其他条件审核。其余情形按本条排除。金额为任意自然数分，含零，不推算报销额。 | `excluded_iff`、`checkOtherConditions_iff` |
| 第 14 条第 1 款末句，提供结算的定点医疗机构 | `settlementBarred` 仅看接受结算服务的医疗机构是否非定点。急诊、抢救可并存，均不解除禁令。 | `settlementBarred_iff`、`exception_with_bar_iff` |
| 第 32 条，经办机构 | 定点医疗机构违规申报费用经审查核实，`agencyMustRefuse` 才标记本条不予支付。待核实或未发现违规均不推出应支付。 | `agencyMustRefuse_iff`、`exception_and_refusal_iff` |

急诊、抢救和违规核实均由外部认定。拟代结算本身不能证明已违规申报。本项不涉及第 14 条其他义务、第 33 条的政策咨询或具体报销程序。

## 残保金减免与缓缴申请上限（`CnLaw/Semantics/Social/Employment/DisabilityFundRelief.lean`）

[《残疾人就业保障金征收使用管理办法》](https://www.mof.gov.cn/gkml/caizhengwengao/wg2015/201510wg/201602/t20160202_1662806.htm)（财税〔2015〕72号，第30条规定自2015年10月1日起施行）第17条第1、2款适用于用人单位。

- 第1款。`Facts` 分别记录不可抗力自然灾害或其他突发事件，以及是否已确认因该事由遭受重大直接经济损失。`unconfirmed_iff` 证明任一前提未确认时，两种申请都停在前提核验，金额再小也不能补足前提。
- 第2款。`check` 每次核验一项申请。减免以分为单位，最多为1年的保障金应缴额。缓缴按整月核验，最多6个月。`reduction_within_iff`、`reduction_over_iff` 和对应的 `deferral` 定理给出充要条件。`endpoints` 对两类事件和任意应缴额证明等号在内，分别多1分、1个月即超限。零值只作算术比较。

一年应缴额由外部核定，包括另行适用的[财政部公告2023年第8号](https://xj.mof.gov.cn/zcfagui/202310/t20231027_3913362.htm)第1至3项分档减缴及企业免征政策（2023年至2027年，在职职工30人及以下的企业免征）。本模型不推断优惠叠加顺序。省级财政部门规定的具体办法和审批结果另行核对，第17条第3款获批名单年度公告不参与上限判断。

## 事业单位多项处分的执行种类与期限（`CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/CombinedDiscipline.lean`）

[《事业单位工作人员处分规定》](https://zsgx.mohrss.gov.cn/zsgx/htmlDocument/2024-01-10/detail_49961.html)（人社部发〔2023〕58号，2023年11月6日发布，第45条规定自发布之日起施行）与[原暂行规定废止决定](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202409/t20240905_505354.html)衔接。先按第42条核实旧案适用版本。仅纳入已确定应负纪律责任、适用本规定实体规则的在职非管理人员。第2条第2款将任免机关、事业单位对从事管理的人员给予处分的实体规则转至政务处分法第二、三章，程序、申诉等仍适用本规定。第14条已退休人员不再作出处分决定。

| 场景 | 执行规则与证明 |
|---|---|
| 第4、5、6条及第8条第1款，分别确定处分后 | `months` 将警告、记过、降低岗位等级分别映射到 6、12、24 个月。决定作出即生效，处分期从生效日起算。开除终止人事关系，无月数可加。空表、单项或范围外输入不进入同时合并（`simultaneous_none_iff`）。 |
| 同时同类，开除除外（兼第43条） | 单期为 m 个月、共 n 项时，两端均可取，范围为 [m, min(48, m × n)]（`same_kind`、`interval_bounds`）。两项以上降低岗位等级均为 24 至 48 个月，三项也不能直接定为 72 个月（`repeated_downgrade`、`three_downgrades`）。具体期限留待裁量。 |
| 同时异类或含开除 | 按第4条列举顺序由轻到重，仅返回最重种类。即使最重种类重复，也不在异类分支推定期限。含开除一律执行开除（`mixed`、`dismissal_controls`）。 |
| 第8条第2款，在受处分期间受到新处分 | `subsequent_exact` 将尚未执行的余期与已核定的新期限相加，满 48 个月即封顶。余 30 个月再受 24 个月处分，结果为 48 个月（`thirty_plus_downgrade`）。 |

仅处理准确的整月输入，不折算零散天数。余期须在 1 至 48 个月内，新期限可含已合并的结果，须在 6 至 48 个月内。范围外、开除或新期限不明时不计算（`subsequent_none_iff`）。零余期不推定第32条自动解除条件成立。模型不判定行为定性、第10条从重情节或第40、41条参照执行及部门具体办法的适用。

## 超龄用工报酬的货币实付、月度频率与最低工资（`CnLaw/Semantics/Social/LaborContract/OveragePay.lean`）

[《超龄劳动者基本权益保障暂行规定》](https://www.cncaprc.gov.cn/xwllxw/771633.jhtml)（五部门令第56号，2026年5月10日公布）第2、23、24条。按本版自2026年7月1日起核验完整月份。外部核实境内用人单位招用超过法定退休年龄、受其劳动管理并从事其安排的有报酬劳动者，也包括符合规定提前退休后被招用的情形。弹性延迟退休期间另适用相关法律法规。限定无扣款、按月同口径的普通报酬，排除第16、17条涉及的代扣等情形。月份无效、施行前、范围不符或当地月最低工资缺失（以零表示）时，`check` 返回空（`accepted_iff`、`rejected_iff`）。

| 条文 | 核验事实与边界 | 定理 |
|---|---|---|
| 第10条 | 具体数额或计酬标准至少明确一项，支付周期、时间、方式均明确。另据协议或计酬标准核定当月应付，未知时保留空值 | `specified_iff`、`agreed_unassessed_iff` |
| 第11、12条 | 仅全月正常劳动时比较当地月最低工资。独立比较约定应付。只计截至核验时归属该月、实付本人的货币（整数分）。抵薪购物券等单列，未定价实物记为 `some 0`，无替代记为 `none`，额外福利不录入 | `minimum_unassessed_iff`、`minimum_met_iff`、`agreement_met_iff`、`substitute_never_credited` |
| 第12条 | 截至核验月，逐月记录连续完整支付月的货币付款次数，各月均须核实适用范围，含未付的零次。跨入施行前的序列返回空（`crossing_effective_month`）。每月均有付款才通过频率核验 | `monthly_iff`、`quarterly_settlement` |

2026年8月全月正常劳动，约定月薪3000元，当地月最低工资假设为2500元。一次支付本人2400元现金，另用600元购物券抵薪。最低工资差100元，约定报酬差600元，补600元即可同时补足（`august_vouchers`、`both_short`、`top_up_iff`）。若7至9月只在季末一次付清9000元，9月归属3000元，两项差额均为零，次数序列仍为 `[0, 0, 1]`。本模型不推断约定日是否逾期、克扣或拖欠事由、救济及处罚。

## 事业单位处分的新旧规定适用（`CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/DisciplineTransition.lean`）

[《事业单位工作人员处分规定》](https://zsgx.mohrss.gov.cn/zsgx/htmlDocument/2024-01-10/detail_49961.html)（人社部发〔2023〕58号）第45条规定自发布之日起施行。[发布日期为2023年11月6日](https://www.bjcc.gov.cn/article/600373200.html)。`basis` 仅选择任免机关、事业单位给予事业单位工作人员处分的实体依据。

| 条文与案件事实 | 选择结果 | 全称证明 |
|---|---|---|
| 第2条第2款，从事管理的人员 | 转《中华人民共和国公职人员政务处分法》第二、三章。处分程序、申诉等仍适用本规定 | `managerial_route_iff` |
| 第2条第1款、第45条，其他工作人员在施行当日或以后发生的行为 | 本规定 | `publication_inclusive` |
| 第42条，其他工作人员施行前已结案 | 需复核或申诉时适用当时规定。两者均无时不启动本条选法 | `closed_then_iff`、`closed_no_request_iff` |
| 第42条，其他工作人员施行前的行为，施行时尚未结案 | 行为时认定违规违纪违法，且新规不再认定或处理较轻，才适用新规。行为时不认定，或两者均认定且处理相同或加重，均适用行为时规定 | `pending_new_iff`、`pending_old_iff` |

假设非管理人员施行前的行为按行为时规定应记过，新规仅警告，已核实新规处理较轻。施行时未结案适用新规；若施行前已结案、施行后才申请复核，仍适用当时规定（`lighter_pending_vs_closed_review`）。模型保留已结案分支的“当时”表述，不指定某一旧文件。行为时点、结案状态、行为定性及处理轻重均需另行核实，不判断跨期持续行为的归属或复核、申诉能否受理。

## 超龄用工争议的逐项处理

[《超龄劳动者基本权益保障暂行规定》](https://www.cncaprc.gov.cn/xwllxw/771633.jhtml)（五部门令第56号，2026年5月10日公布）第2、23、24条。[OverageDisputes](https://github.com/lean-cn-law/lean-cn-law/blob/main/CnLaw/Semantics/Social/LaborDisputes/Overage.lean) 以2026年7月1日为第0日。境内单位招用超过法定退休年龄、受其劳动管理并从事其安排的有报酬劳动者，或符合规定提前退休后被招用者，由外部确认适用。施行前、适用未确认或处于国家规定的弹性延迟退休期间，模型不输出本规定的依据。第23条指向劳动合同法、事业单位人事管理条例等规定。

| 条款 | 每项请求单独核对 | 输出边界 |
| --- | --- | --- |
| 第19条第1、2款 | 本规定明确的劳动报酬、休息休假、劳动安全卫生、工伤保障争议依劳动争议调解仲裁法处理。其他事项可依法向人民法院起诉 | 未定性时保留未决。模型不判断后续诉权、受理或胜诉 |
| 第20条 | 已确认违反第9条第2款（加班）、第11条（提供正常劳动时的当地最低工资）或第12条（报酬支付）任一规定 | 可向人社行政部门投诉。监察依据为劳动合同法第85条第（一）至（三）项及劳动保障监察条例。仅有争议类别不足以推出违法 |
| 第21条 | 已确认违反安全生产法、职业病防治法等相关法律法规和规章 | 负有相应监管职责的部门应依法处理。该职责独立于第20条投诉依据 |

各违法标记只记录用人单位与该项相关且已核实的违法。第21条限于安全生产、职业病防治监管职责范围。未标记仅表示未据此得出肯定结论。一般定理 `per_claim` 保持输入顺序和逐项对应，`arrears_concurrent` 证明第12条欠酬违法与报酬争议并存时两个渠道均有依据。

## 住房公积金个人起缴时间和工资基数

[《住房公积金管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=1822)第16至18条，2026年8月10日第三次修订，[国务院令第844号](https://nkj.moa.gov.cn/zcjd/202608/t20260821_6486871.htm)自2026年9月20日起施行。[Lean 模型](../CnLaw/Semantics/Social/HousingProvidentFund/Contributions.lean)限第2条范围内已查明身份的在职职工个人常规缴存。

| 依据 | 计缴月份与基数 | 定理 |
|---|---|---|
| 第16条第1款 | 一般月份用本人上一年度月平均工资 | `regular_base` |
| 第17条第1款 | 新参加工作的第二个月起缴，首笔用第二个月工资 | `first_job` |
| 第17条第2款 | 自调入单位首次发薪之日起缴，首笔用发薪当月工资 | `transfer_payday` |

`assess` 用连续月序号和发薪事件表示起点。相同入职月下，调入者仅在当月发薪时起缴月更早。若且仅若次月首次发薪，两人在相同工资表下起缴月和基数均相同（`transfer_earlier_iff`、`same_month_and_base_iff`）。首次发薪事件及月份须已知。模型不推断日历日期、后续调基、第16条第2款单位缴存额或第19条汇缴期限。

第18条具体比例由住房公积金管理委员会拟订、本级政府审核、省级政府批准。输入已核定的个人比例与适用国家上限，均用基点表示。`amount` 检查5%至该上限（含两端），另以100%作为比例输入的防御性上界。工资用整数分，乘积以万分之一分表示。零基数、比例越界或上限无效返回 `none`，表示超出计算范围。见 `amount_none_iff`、`amount_some_iff`、`endpoints`、`zero_base` 和 `one_fen`。不处理地方基数调整、取整及第20条第2款获批降比或缓缴。

## 广东伤残职工户籍迁回原籍（`CnLaw/Semantics/Social/WorkInjury/GuangdongInjuryReturn.lean`）

[《广东省工伤保险条例》](https://rsj.gz.gov.cn/zcfg/flfg/content/post_9333933.html)第 29 条、第 64 条第 2 款。采用 2019 年 5 月 21 日修正本，[修正决定](https://www.szgm.gov.cn/szgm/132104/132207/132452/content/post_8481690.html)自 2019 年 7 月 1 日起施行。限于已确认适用该版本、由社会保险经办机构经办且伤残津贴可继续领取的情形。第 28 条待遇路径、第 37、38 条资格认证与停发、第 55 条单位支付责任及第 63 条适用范围均由外部核定。

- `assess` 核对同一次户籍迁移的两端。一级至四级伤残职工户籍从单位所在地迁回原籍，用人单位应发安家补助费，并按因公出差标准另行报销所需交通费、住宿费、行李搬运费和伙食补助费等。费用项目与金额按实际情况核定。仅搬家、迁移任一端不符或五至十级均不触发第 29 条，不据此否定其他待遇。等级超出 1–10 返回 `none`（`applies_iff`、`outside_iff`、`address_only`、`invalid_grade_iff`）。
- `schedule_choice` 证明经办机构可按标准每半年发一次津贴，也可沿用通常发放方式。发放频率不改变单位义务，模型不重算津贴。
- `payableFen` 以分计。省上年度职工月平均工资与用人单位所在地地级以上市同期标准相比，市标准更高才改用市标准，安家补助费为基数的六倍（`provincial_rate`、`higher_city_rate`）。任一数据缺失或为零时暂不计算金额，结合 `assess` 区分金额待核与本条不适用（`pending_iff`、`no_amount_iff`）。
- 四级职工符合迁户条件，省市标准同为 9,000 元，单位应付安家补助费 54,000 元。若市标准为 9,000.01 元，补助费为 54,000.06 元（`grade_four_return`、`city_one_fen_above`）。

## 广东领失业金期间生育津贴的参保时点与工资年度 (`CnLaw/Semantics/Social/MaternityInsurance/GuangdongBenefits.lean`)

### 适用范围

[广东省医保局《广东省职工生育保险经办规程》](https://www.gdwc.gov.cn/zjwcybj/gkmlpt/content/1/1923/post_1923298.html)（2024 年 5 月 20 日印发）第 32、33 条规定新规优先，自 2024 年 7 月 1 日起实施，有效期三年，试行版同时废止。模型限该版适用且生育月在 2024 年 7 月至 2027 年 6 月的广东个案。第 6 条第 2 款规定领金期间在职工医保参保地同步参加生育保险。依第 9 条第 1、2 款和[广东省三部门参保通知](https://www.yuexiu.gov.cn/ggfw/ztfw/hysy/sy/content/post_9322696.html)第一至三项（2022 年 12 月 4 日起实施，有效期五年），单位按时足额缴费或失业保险基金缴费的次月起享受待遇，停缴次月起停止。通知涉及的追溯补缴、出院或门诊就诊时间另行核实。

调用者须核实生育时身份、对应的一段连续缴费、适用地区和应付天数。新参保单位的缴费段须与首次参保年度一致，算例取当年 1 月缴费、2 月生育。月份偏移量从一月的 0 开始。仅有失业事实不足以选择领金分支。第 9 条所列未就业配偶、参加职工医保的灵活就业人员、因工致残一至四级且已办伤残退休手续的职工、享受职工医保待遇的退休人员按该版归入医疗费用分支。身份转换争议、境外人员特殊规则、手术与假期合并、超过 30 天的连续参保要求及发放程序均不在此核算。

### 工资与证明

第 21 条按生育时点选基数。领金人员取上述参保地上上年度指标。一般职工取所在单位上一自然年度各月缴费工资之和除以各月参保职工数之和。本年度新参保单位取已核定的本年度参保职工月平均工资。按整数分录入，除以 30 再乘天数，全程保留有理数分，不规定支付舍入。

`active_iff` 和 `allowance_some_iff` 刻画起止月与出金额的充要条件。`recipient_independent` 证明其他记录无关，`thirty_days` 证明在有效窗口及待遇期内 30 天金额等于基数。`allowance_none_iff` 覆盖版本或待遇期外、零天数与无可用基数。缺记录、零工资或零人次按防御性约定不出金额，`none` 不代表核定为零或一律无权。本题只验证计发规则。

## 广东停工留薪期内外死亡的待遇项目

[《广东省工伤保险条例》](https://rsj.gz.gov.cn/zcfg/flfg/content/post_9333933.html)第35条第1至3款、第64条第2款，按2019年5月21日修正文本核验。[修改决定](https://www.szgm.gov.cn/szgm/132104/132207/132452/content/post_8481690.html)自2019年7月1日起施行。施行前已受伤或患职业病、尚未完成工伤认定的，适用修改决定；此前已完成认定的，施行后发生的待遇适用修改决定。版本适用、伤残职工身份及停工留薪期起止由外部确认。

[模型](../CnLaw/Semantics/Social/WorkInjury/GuangdongInjuryDeath.lean)每次只核验一项依据。第1款以已确认因工死亡为前提。第2款要求伤残职工在期内因工伤导致死亡，两款均列丧葬补助金、供养亲属抚恤金和一次性工亡补助金。第3款只看期满后死亡的伤残职工是否为一级至四级，近亲属可以享受前两项。五级归入其他等级。某款不适用不排除其他依据。抚恤金仅指符合供养范围、生前主要生活来源及无劳动能力等条件者的项目，不核定资格、比例、总额上限分配或第4款年度调整。

[《广东省工伤保险业务规程》](https://www.shantou.gov.cn/stsshbxjj/zwgk/sbzc/gfxwj/content/post_2455534.html)（粤人社规〔2025〕21号，第210条规定自2025年7月1日起实施，有效期5年）第147条以工伤发生时的上年度核定前两款的两项一次性金额，期满后则对按月领取伤残津贴的一级至四级工伤职工按死亡时的上年度核定丧葬补助金。第149条规定，同时符合工伤和职工基本养老保险两套丧葬、抚恤待遇条件的，由近亲属择一。模型只列省条例项目，经办条件与竞合选择另核。下例假设两个基准年度的工资相同，跨年金额可以不同。

金额以分计。丧葬补助金取全省与用人单位所在地地级以上市上年度职工月平均工资较高值的6倍，一次性工亡补助金取上年度全国城镇居民人均可支配收入的20倍。所需事实不明则项目待核，统计值缺失或为零只令相应金额待核。后者是输入校验约定。省、市均为9000元、全国收入为50000元时，期内因工伤死亡的两项金额为54000元和100万元；三级期满后仅依第3款保留54000元丧葬补助金和合格亲属抚恤金。此为规则核验。[认领 #823](https://github.com/lean-cn-law/lean-cn-law/issues/823)

## 北京社保基金监督举报奖励（`CnLaw/Semantics/Social/SocialInsurance/BeijingFundReward.lean`）

[《北京市社会保险基金监督举报奖励暂行办法》](https://rsj.beijing.gov.cn/xxgk/2024zcwj/202406/t20240617_3717271.html)（京人社督发〔2022〕50号，官网标为现行有效）第十二条。网页实施日期列为 2022-12-30，按第二十条正文自 2023-01-01 施行，原京劳社督发 2008 年第 101、109 号文件同时废止。

`assess` 限北京基本养老、失业、工伤保险基金。假定已核实第二条、第五至十一条的范围、排除情形和举报人资格，已查实并结案。负有相应监督职责者不适用，分别举报按受理顺序奖励首位，联名按一人额度。致损主体与举报人分开判断。损失及可能损失以分输入，已奖合计和输出以百分之一分计，不推定支付舍入方式。

- 第（一）至（三）项。单位低档全额 2%（最低 500 元），高档全额 4%，共同致损从单位标准。个人全额 10%（最低 200 元）。`floors` 给出最低额区间至 25000 元、2000 元（含），仅用于正损失。`crossing` 证明同等已奖额下，跨档严格增加当且仅当剩余额度大于低档计算额。
- [官方问答第六问](https://rsj.beijing.gov.cn/xxgk/2024zcjd/202406/t20240617_3717894.html)沿用“查实金额50万以下（含50万元）”和“查实金额50万元以上的”。`reading` 分列两项文义条件。若以上含本数，恰好 50 万元同时命中，`overlap_iff` 保留 1 万、2 万元两个候选各自受限后的结果。已奖达到 9 万元时金额相同，仍保留提示（`overlap_distinct_iff`）。仅作规则核验，不认定漏洞。
- 第（四）项。违法违规但尚无损失时，结合行为性质、可能损失等酌定。`no_loss_iff` 区分可能损失的 1% 参考值、一般上限 500 元和硬性余额，不自动发奖。
- 第十二条首段。`available_iff` 给出单笔和同一举报事项合计 10 万元限制下的最大可用额，余额不足最低额时仅表示上界。`cumulative` 对任意候选额序列证明逐次取上界后的累计额等于原已奖额加候选总额与 10 万元的较小值。此前已超限返回 `none`（`invalid_iff`），恰好用尽则余额为零。

## 公司法第八十八条的股权转让出资责任

[Lean 模型](../CnLaw/Semantics/CivilCommercial/Company/EquityTransfer.lean) · [库内原文](../corpus/company_law.md#L483-L485)

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)于 2023 年 12 月 29 日修订，依第二百六十六条自 2024 年 7 月 1 日起施行。依据[法释〔2024〕7号](https://www.court.gov.cn/fabu/xiangqing/436481.html)第一条及[法释〔2024〕15号](https://www.court.gov.cn/zixun/xiangqing/450831.html)（2024 年 12 月 24 日施行），以转让行为发生日划界。后者专就第八十八条第一款明确不溯及，前者第四条第一项与批复不一致的部分不再适用。模型只处理施行日及以后有限责任公司单次转让的一笔出资，排除加速到期和失权。

向 `assess` 传入经校验的 `DatedReference.Day`（YYYYMMDD）及整数分。第一款的 `unmatured none` 表示在转让时观察，`unmatured (some n)` 表示已到期，转让后至届期新增缴款为 n 分（可为零）。第二款按转让时已缴额或实际价额计算。

- `rejected_iff` 列出全部拒绝条件。施行前、零认缴、超额计入或既存瑕疵却无缺口均返回外层 `none`。有效输入恰好缴足时返回 `satisfied`。
- `before_deadline`、`supplementary_iff`、`defect_orders` 和 `exclusive_orders` 核对缴纳义务和顺位。正缺口下，已有届期缴款结果的第一款与第二款两类责任互斥且穷尽。
- `conservation` 证明每个成功结果的金额等于剩余缺口，不超过转让时余额。该金额与转让时已计入额、其后按期新增额之和恰等于认缴额。

## 行政行为的撤销、确认违法与确认无效

[《中华人民共和国行政诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-396.html)（2017 年第二次修正，7 月 1 日起施行）第 70、74、75 条与[最高法适用解释](https://www.court.gov.cn/fabu/xiangqing/80342.html)（法释〔2018〕1 号，2018 年 2 月 8 日起施行）第 94、96、99、162 条。全国库 `Procedural.S002` 已有条文和 Norm IR。[Judgment.lean](../CnLaw/Semantics/Procedural/AdministrativeLitigation/Judgment.lean) 复用 `RulePair.Rule.active`，对法院已认定的事实作规则核验。

仅讨论已进入实体审理、原行为仍有可撤销内容且排除第 77 条变更等特别路径的案件。第 74 条第 2 款的无可撤销内容、改变原行为后仍求确认违法、判决履行已无意义等情形另行处理。解释第 162 条排除对 2015 年 5 月 1 日前作出的行为提起确认无效之诉。模型不计算起诉期限，不选择撤销范围、重作、补救或赔偿。

| 法源 | 输入与定理 |
| --- | --- |
| 第 75 条、解释第 94、99 条 | `invalid_iff` 覆盖无行政主体资格、减损权利或增加义务而无法律规范依据、内容客观不能实施及其他重大且明显违法。请求确认无效或请求撤销均确认无效。若未认定无效，`failed_request` 区分释明后及时改求撤销、逾期改求撤销和拒绝变更，分别继续审理、裁定驳回起诉和判决驳回诉讼请求。 |
| 第 70 条、第 74 条第 1 款第 1 项 | 以下仅讨论排除无效事由后进入撤销审查的情形。`outside_iff` 在六项事由均缺时退出本规则。`major_harm_iff` 证明即使撤销会给国家利益或社会公共利益造成重大损害，仍须有撤销事由才能在此确认违法不撤销。无此损害时，主要证据不足、适用法律法规错误、超越职权、滥用职权或明显不当中任一独立撤销事由均不受程序例外抵消（`independent_ground`）。 |
| 第 70 条第 3 项、第 74 条第 1 款第 2 项、解释第 96 条 | 仅有程序违法且无上述重大损害时，`procedural_iff` 与 `annul_iff` 给出互补条件。处理期限、通知送达或其他程序瑕疵须属轻微情形，且未实质损害听证、陈述、申辩等重要程序权，才满足模型的轻微性判断（`substantial_damage`）。还须对原告权利无实际影响。 |

## 赠与撤销的主体、期间和返还请求

[《中华人民共和国民法典》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行）。[GiftRevocation](../CnLaw/Semantics/CivilCommercial/Contracts/GiftRevocation.lean) 每次核验一个主体就一个事由的行使。多个事由分别核验，各自起算。

| 条款 | 核验规则 | 定理 |
| --- | --- | --- |
| 第 658 条两款 | 赠与人可在权利转移前任意撤销。公证或依法不得撤销的救灾、扶贫、助残等公益、道德义务性质赠与除外。交付与权利转移分别认定。 | `atWill_iff`、`excluded_atWill` |
| 第 663 条第 1 款第 1 至 3 项、第 2 款 | 受赠人严重侵害赠与人或者其近亲属的合法权益，对赠与人有扶养义务而不履行，或不履行赠与合同约定的义务，赠与人适用一年期间。 | `oneYear_iff`、`statutory_iff` |
| 第 664 条两款 | 按相应身份配对，受赠人违法行为致赠与人死亡时核验继承人，致其丧失民事行为能力时核验法定代理人，均为六个月。 | `sixMonths_iff`、`statutory_survives` |
| 第 199、200 至 204 条及第 663、664 条第 2 款 | 取该权利人对该事由首次知道或应知的较早日。起日不计入期间，事由已具备时可当日行使。按公历对应日或月末日计算，加入已核实的法定休假日顺延，复用 CivilTimeLimits.afterCutoff。末日截止时刻仍可行使，届满后该项权利消灭，不套用诉讼时效中止、中断和延长。 | `anchor_single_or_known_first`、`earlier_shouldKnow`、`timely_iff`、`last_day`、`expired`、`calendar_examples` |
| 第 665 条 | 撤销权人实际有效撤销后可向受赠人请求返还赠与的财产。 | `return_iff`、`notarized_heir_example` |

适用通常期间规则。单侧日期缺省须已排除该侧更早起算。法定期间缺起点、行使早于起点、顺延天数未知或末日缺截止时刻比较时保留未决（`missing_anchor`、`reversed_dates`、`missing_extension`、`last_day`）。身份及行使资格、违法因果关系、事由成立、同日先后、撤销表示及其生效要件由外部核实。模型只判断返还请求依据，不判断实际可返还财产、执行或特别规则。

## 行政诉讼期间停止执行（`CnLaw/Semantics/Procedural/AdministrativeLitigation/Stay.lean`）

[《中华人民共和国行政诉讼法》第五十六条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)（2017 年修正，修正决定自 2017-07-01 施行）第 1 款以诉讼期间不停止行政行为的执行为原则。`mustStay_iff` 列出四项可并存的裁定停执事由。

1. 被告认为需要停止执行。
2. 原告或利害关系人申请，法院认为执行会造成难以弥补的损失，且停执对国家利益、社会公共利益均无损害。
3. 法院认为执行会给国家利益或社会公共利益造成重大损害。
4. 适用的法律或法规规定停止执行。

`independent_suffices` 证明第（一）（三）（四）项中任一项成立即足够。`application_changes_result_iff` 证明从无人申请变为有人申请，恰在其余三项均不成立且第（二）项的法院判断全部具备时改变结果。模型接收这些判断，不衡量损害程度。

依 `noStay_iff`，仅原告申请，法院认为执行会造成难以弥补的损失，但停执损害社会公共利益，且无其他事由时，仍不停止执行。反之，即使无人申请，法院认为执行会给社会公共利益造成重大损害即应裁定停执。

[最高法适用行政诉讼法的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)（2018-02-08 施行）第 101 条第 1 款第（七）项明确停执或驳回停执申请适用裁定。默认不停止执行不代表已有裁定。依第 56 条第 2 款，`review_iff` 和 `no_repeat_review` 按同一当事人、同一裁定计次，对停执或不停止执行裁定不服均可申请复议一次。模型不推断复议结果或复议期间的执行效力。

### 有限责任公司股权转让中的优先购买权

[《公司法》第八十四、八十五条](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，2024 年 7 月 1 日起施行） · [库内原文](../corpus/company_law.md#L469) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Company/EquityPreemption.lean)

| 场景 | 模型如何处理 | 证明 |
|---|---|---|
| 股东之间转让全部或部分股权 | 默认允许。内部或自愿对外转让有适用的章程特约时，转按章程处理 | `internal_default`、`charter_controls` |
| 自愿对外转让，适用法定规则 | 逐人核实书面通知载明数量、价格、支付方式、期限等事项及接收事实。同等条件下期内行权才纳入分配。自接到书面通知之日起，满 30 日仍未答复才视为放弃 | `notice_complete_iff`、`incomplete_notice`、`qualified_iff`、`silence_before_expiry`、`ordinary_waiver_iff` |
| 法院依法强制执行转股 | 核对法院通知公司和全体股东。自法院通知之日起满 20 日未在同等条件下行权，视为放弃。仅答复不足以行权。模型只判定个人状态 | `court_notice_iff`、`court_qualified_iff`、`enforcement_open`、`enforcement_timely`、`enforcement_waiver_iff` |

普通对外转让中，假定交易继续、行权人愿按同等条件承购全部待转股权。仅一人行权时可买全部。多人先协商，协商不成时，每人可买数量等于转让数量乘以本人转让时出资额，再除以全体行权人当时的出资总额。转让 90 份，两人出资比为 1 比 2，均及时行权且协商不成时分别可买 30、60 份。若第二人全期未答复，第一人可买 90 份。`proportional`、`conserved` 和 `nonbuyer_irrelevant` 分别证明该比例、精确有理数总量守恒及任一未行权人出资变化不影响结果。

输入按完整的其他股东名册一人一项，输出按行权人在册顺序排列。日数为已届满的法定日数，答复和行权记录仅含截至观察时点的期内事实。送达、期间计算、同等条件和出资口径由外部核定。通知待核、尚可答复、答复含义未明或尝试行权条件不符时，普通分配暂缓。零转让量或比例分配中有零权重也暂停计算（`blocked`、`zero_weight`）。这些保护措施不判定权利消灭或交易效力。

## 诉前财产保全的担保与后续程序（`CnLaw/Semantics/Procedural/CivilProcedure/PreActionPreservation.lean`）

[《中华人民共和国民事诉讼法》第104条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)（2023 年修正，[2024 年 1 月 1 日起施行](https://www.court.gov.cn/xinshidai/xiangqing/410562.html)）。限利害关系人在起诉或申请仲裁前，因情况紧急、不立即申请保全将使其合法权益受到难以弥补的损害，向有管辖权的法院申请且法院已接受的普通财产保全。依[最高法《关于人民法院办理财产保全案件若干问题的规定》](https://www.court.gov.cn/fabu/xiangqing/282661.html)（2020 年修正）第28条排除海事请求保全。

- 第1款的 `securityDecision` 以已核实的担保事实为输入。不提供担保应裁定驳回，已提供仅通过这一项审查。担保数额及其裁量另行认定。第2款要求接受申请后四十八小时内裁定，裁定采取措施的应立即开始执行。`assess` 仅用于已实际采取措施的案件，不评价上述履职时效。
- 第3款的 `lag_invariant` 证明，固定实际采取日、末日调整、观察日及两条路径的记录，改变接受日至采取日的间隔不影响结果。第85条下用连续序日计算，采取日不计入三十日，`extra` 为已核实的末日法定休假顺延天数。按日终观察，输入措施后首次依法起诉和首次依法申请仲裁的日期（同日须另核先后），`none` 表示确认截至当日未发生。观察早于措施、记录早于措施或晚于观察均返回无效。交邮及在途影响须先核定，排除第86条耽误期限申请顺延等特别情形。
- 以接受日为第0日，第1日采取措施且末日无需顺延。第30日日终两路皆无仍在期限内，第31日是法定第30日，当日申请仲裁即可排除本项解除。若届满仍未依法启动任一路径，法院应解除，迟至第32日申请不改变这一判断。`timely_either` 与 `lift_iff` 分别证明任一路径及时的效果及届满时应解除的充要条件。另参上述规定第17、23条，措施自动转化、申请人申请解除的义务及其他解除事由均另论。本项只核验规则。

## 民事二审独任审理与转合议庭

[民事诉讼法（2023 年修正，2024 年 1 月 1 日起施行）](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html) · [专题说明](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/topics/procedural/civil-appeal-panel.md) · `CnLaw/Semantics/Procedural/CivilProcedure/AppealPanel.lean`

| 条款 | 建模范围 | 证明 |
| --- | --- | --- |
| 第四十一条第二款 | 已合法进入二审的案件，中院独任许可与来源限制 | `permission_iff`、`source_switch` |
| 第四十二条第一至六项 | 任一禁止事由优先，群体性纠纷还需判断社会稳定风险 | `any_bar_denies`、`group_boundary`、`denial_iff`、`pending_iff` |
| 第四十三条两款 | 审中发现、异议审查及裁定 | `discovery_requires_transfer`、`objection_duties`、`transfer_iff` |

## 未成年人附条件不起诉的准入与考验期终局

[刑事诉讼法第 282–284 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日修正施行）与[人民检察院刑事诉讼规则第 469–480 条](https://www.dali.jcy.gov.cn/jwgk/jwzn/202008/P020200825644822944870.pdf#page=65)（2019 年 12 月 30 日施行）共同限定[模型](../CnLaw/Semantics/Procedural/CriminalProcedure/JuvenileConditionalNonprosecution.lean)的范围。

- **准入**。第 282 条第 1 款和规则第 469 条对应 `permission_iff`。未成年人涉嫌刑法分则第四至六章犯罪，初审符合起诉条件且有悔罪表现。预测刑罚为较轻刑种或不超过一年的普通有期徒刑。后者按[刑法第 45 条](../corpus/criminal_law_general.md)取 6 至 12 个月，排除第 50、69 条特殊情形。决定前须听取公安机关、被害人、本人、法定代理人及辩护人的意见并制作笔录附卷。手续未齐时暂不能作出该决定，齐备后仍有裁量。
- **共同意见**。只处理本人和法定代理人意见一致的情形。第 282 条第 3 款与规则第 470 条对应 `objection_iff` 和 `innocence`。双方仍反对该处理方式时应起诉，无罪辩解经审查成立时应不起诉。仅反对条件或考验期、起诉决定前已撤回异议均保留裁量。第 282 条第 2 款及规则第 472、478 条的救济程序另行处理。
- **已作出决定后**。第 283 条第 2 款和规则第 473 条对应 `invalid_iff`。从决定日起按月分段，6 至 12 个月含两端。首月编号 0，已满月数为 `elapsed`。日历边界由外部核定，当月只录入截至观察时已发生的事实。第 283 条的监督、管教和遵守义务由外部认定履行情况。
- **终局**。第 284 条和规则第 479、480 条对应 `revoke_iff`、`observing_iff`、`expiry_iff`。期内实施新罪、期内发现决定前另有需追诉的犯罪，或期内治安管理、监督管理任一类违规造成严重后果或达到多次，均须撤销并公诉。多次由外部按类别认定。无触发事由时继续考察，期满应不起诉。规则第 477 条的报请检察长决定和不起诉前听取被害人意见仍须履行。模型给出应有结果，不判断手续是否已经履行。

## 未成年人犯罪记录封存、前科报告与依法查询

[刑事诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日修正施行）第 286 条两款分别规定封存和提供限制。[刑法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023 年修正，2024 年 3 月 1 日起施行）第 99 条明确以下包括本数，第 100 条两款规定入伍、就业时的如实报告义务及豁免。仅刑法三处款位由 `criminal_sources` 在核心语料中核验。

`CnLaw/Semantics/Procedural/CriminalProcedure/JuvenileRecord.lean` 的 `assess` 接受犯罪与判决时的周岁、单罪生效有期徒刑的宣告月数和查询请求。零月或判决年龄小于犯罪年龄返回 `none`（`rejected_iff`）。对所有其余输入，`protections_iff` 和 `report_required_iff` 证明封存与免报告同步，恰限犯罪时未满 18 周岁且不超过 60 个月。`one_month_transition_iff` 刻画唯一的加一月转换点，`judgment_age_irrelevant` 排除判决年龄影响，`boundaries` 对照 17/19 岁的 60、61 个月与犯罪时 18 岁。正整月是阈值比较域，定罪、刑责年龄及刑法第 45 条刑期合法性另行审查。

[两高两部《关于未成年人犯罪记录封存的实施办法》](https://www.moj.gov.cn/pub/sfbgwapp/zwgk/tzggApp/202205/t20220530_456107.html)（2022 年 5 月 30 日施行）第 4、9、11、15–19 条限定适用范围。假定应封存的已完成封存。司法办案或有关单位依国家规定查询，须书面申请并经审核，许可结果由外部给定。`confidential_query_iff` 与 `withhold_iff` 区分获准后限用途、范围并须保密的查询和无依据或尚未获准时不得提供。许可还须告知保密要求、签署保密承诺书，不等于开放全卷。未触发封存时 `outsideSealingRule` 不判断一般查询权限。

排除跨 18 周岁的多行为、再审改判、漏罪或新罪。本人或法定代理人申请无犯罪记录证明、涉嫌再次犯罪接受调查时的供述、司法机关开展重新犯罪预防工作的查询另按办法处理，均不编码为 `noGround`。

## 《行政处罚法》第 30、31 条的年龄与能力规则

`CnLaw/Semantics/Administrative/AdministrativePenalty/Capacity.lean` 对照[2021 年修订文本](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（第 86 条规定自 2021 年 7 月 15 日施行）。`assess` 接受违法行为发生时已认定的周岁和 `State`。假定无特别规定，其他处罚要件具备，排除第 32、33 条等独立事由。能力分级只用于精神病人、智力残疾人，间歇性精神病人在精神正常时单列。

| 条文 | 交叉适用口径 | 充要条件证明 |
| --- | --- | --- |
| 第 30 条前段、第 31 条第一句 | 未满 14 周岁，或法定主体不能辨认或不能控制自己行为，均不罚 | `noPenalty_iff` |
| 第 30 条后段 | 已满 14 未满 18 周岁且不属上述不罚情形，应当从轻或者减轻 | `mustLessen_iff` |
| 第 31 条第三句 | 已满 18 周岁，法定主体至少一项能力部分受损且两项均未完全丧失，可以从轻或者减轻 | `mayLessen_iff` |
| 第 31 条第二句 | 已满 18 周岁的间歇性精神病人在精神正常时应罚 | `mustPenalize_iff` |
| 两条的适用边界 | 其余成年人（第 31 条主体之外，或两项能力均完好且非上述精神正常期分支），两条未决定处罚 | `noRule_iff` |

两条未明列交叉顺序。模型先排除不罚，再判断处罚轻重，精神正常期的应罚规定仍受年龄规则约束。`age_capacity_boundaries` 固定 13、14、17、18 周岁算例。监护人管教、看管和治疗命令及具体处罚幅度另行处理。

## 竞业限制条款不生效与部分无效

[最高人民法院《关于审理劳动争议案件适用法律问题的解释（二）》](https://www.court.gov.cn/fabu/xiangqing/472691.html)（法释〔2025〕12号，2025 年 9 月 1 日起施行）[第十三条两款](../corpus/labor_dispute_interp2.md#L71-L73)对应 [LaborNoncompete.support](../CnLaw/Semantics/Social/LaborContract/Noncompete.lean)。双方已约定竞业限制，个案适用本解释，事实已经查明。

- 第一款（`nonEffect_iff`）要求劳动者对用人单位的商业秘密和与知识产权相关的保密事项均未知悉、未接触，并请求确认条款不生效。只接触过后一类也排除这一分支。
- 第二款（`invalidityOfExcess_iff`、`only_excess`）在已知悉或接触至少一类事项时，按劳动者的部分无效请求逐部分核验。范围、地域、期限等与所涉事项是否相适应及超出合理比例的具体部分由外部认定。仅对超出部分给出支持结论。

两项请求可同时输入。`noConclusion_iff` 覆盖未提出相应请求及审查部分未超出等情形，不推定法院驳回或其余部分有效。月数记录约定期限，本模型不裁断期限上限、补偿或违约责任。

## 用人单位注销社会保险登记前的结清义务

[《社会保险经办条例》第 10 条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第 765 号，2023 年 8 月 16 日公布，2023 年 12 月 1 日起施行）与[中国政府网文本](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html)一致。

> 第十条　用人单位和个人申请变更、注销社会保险登记，社会保险经办机构应当自收到申请之日起10个工作日内办理完毕。用人单位注销社会保险登记的，应当先结清欠缴的社会保险费、滞纳金、罚款。

[Lean 模型](../CnLaw/Semantics/Social/SocialInsurance/Registration.lean)分别核验两句话。

- 第一句适用于单位和个人的变更、注销申请。工作日数由外部自收到申请之日起核定，不从结清日重新起算。未收到申请时尚未起算。`within_limit` 和 `past_limit` 区分观察时仍在办理与已经办结。`deadline_boundary` 证明第 10 个工作日办结仍按期，第 11 个工作日办结已超期。
- 第二句仅适用于用人单位注销。`cleared_iff` 和 `outstanding_iff` 以注销前已核定的三项余额（自然数分）为输入。三项全零才通过，任一项余 1 分即未结清。欠费、滞纳金为零而罚款余 100 元（10000 分）也未结清。`outsideScope_iff` 排除个人注销和两类变更。

[社会保险法第 57 条第 2 款](../corpus/social_insurance_law.md#L277)规定用人单位的办理期限，另行核对。[《企业注销指引（2025年修订）》](https://www.fuzhou.gov.cn/zgfzzt/shfgfgg/18zb/ns/yszc/202605/t20260527_5326982.htm)的普通注销流程也要求先结清三项，“一件事”联办还涉及欠薪、未处理完的社会保险争议等。模型不认定债务金额、收件事实或联办资格，也不从按期办结或三项清零推断准予注销。

## 合并或分立前的农民工欠薪清偿

《保障农民工工资支付条例》第 21 条（国务院令第 724 号，2019 年 12 月 30 日公布，2020 年 5 月 1 日起施行）。[国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=449) · [库内原文](../corpus/migrant_worker_wage_payment_regulation.md#L85) · [Lean 模型](../CnLaw/Semantics/Social/WagePayment/MigrantWageSuccession.lean)

> 用人单位合并或者分立时，应当在实施合并或者分立前依法清偿拖欠的农民工工资；经与农民工书面协商一致的，可以由合并或者分立后承继其权利和义务的用人单位清偿。

`assess` 限于已确认适用本条的合并或分立，逐人逐笔核验拟议方案。欠薪按整数分计。金额未知时待核，零额表示无欠薪。对任意正额，包括一分，按下列条件判断。

- 已与该农民工就该方案书面协商一致，且拟清偿单位承继原用人单位的权利和义务，才允许该单位清偿全额（`successor_may_clear_iff`）。
- 任一条件确定不成立，仍应在实施前依法清偿全额（`clear_before_iff`）。仅口头约定或单方书面通知均不足。
- 两项均未被排除但至少一项未查明，结果待核（`needs_review_iff`）。

欠薪 30,000 元即 3,000,000 分，即使新公司确属承继单位，仅口头约定仍不适用例外。改为与该农民工书面协商一致后，可由新公司清偿。模型不认定实际付款或重组完成后未清偿债务的最终归属。

## 工程完工后农民工工资专用账户的注销申请

[《保障农民工工资支付条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=449)（国务院令第724号，2020年5月1日起施行）[第27条第2款](../corpus/migrant_worker_wage_payment_regulation.md#L111)原文：

> 工程完工且未拖欠农民工工资的，施工总承包单位公示30日后，可以申请注销农民工工资专用账户，账户内余额归施工总承包单位所有。

[WageAccountClosure](../CnLaw/Semantics/Social/WagePayment/AccountClosure.lean) 只处理已核实的单项目专户完工路径。实际欠薪按分计，总包公示本工程无欠薪情况的有效整日数由外部核定。工程完工、欠薪为零且公示满30日，三者同时成立时通过条例门槛（`mayApply_iff`）。未完工、尚欠一分或仅公示29日均不通过。

另在[《工程建设领域农民工工资专用账户管理暂行办法》](https://www.nra.gov.cn/jglz/gcjg/fggz/202204/t20220405_292230.shtml)（人社部发〔2021〕53号，第35条规定自印发之日起施行）第4条适用范围内，核对以下事项。

- 第9条要求总包向项目所在地人社部门、相关行业工程建设主管部门出具无欠薪承诺书。第10条禁止总包在尚有欠薪案件正在处理、农民工因工资支付问题正在申请劳动争议仲裁或向法院提起诉讼、或存在其他欠薪情形时向开户银行申请撤销。其他欠薪计入欠薪总额。`checksPass_iff` 同时检查条例门槛、承诺书与禁令，不推断提交顺序。
- 按第9条，开户银行依据专用账户监管部门通知取消特殊标识，按程序办理撤销。`allocation_iff` 以该专户撤销办结为外部事实，余额全归施工总承包单位。未办结时模型不判断归属，也不推定可支取。第28条特定地区免书面备案与承诺书分开处理。

不判断总包或开户行变更、多项目共用账户、地方细则或个案证据。此处仅核验规则。

## 上海城乡居民基础养老金的两项月增额

[《上海市城乡居民基本养老保险办法》](https://www.shanghai.gov.cn/qtsj/20250610/ef1f63e47f4d4d0697632a54aacc67cc.html)（沪府规〔2023〕18号）第十三条第一、二款，对应 [ShanghaiResidentPensionIncrease](../CnLaw/Semantics/Social/Pension/ShanghaiResidentPensionIncrease.lean)。按第二十八条，计发日限于 2024-05-01 至 2029-04-30，含首尾两日。

- 第十一条保留原制度实施时符合条件的免缴领取情形。以当期已核定按本办法领取为前提，不用缴费满 15 年反推资格。[沪人社规〔2024〕4号](https://rsj.sh.gov.cn/tshbx_17729/20240424/t0035_1423725.html)第五部分涉及待遇排除、申领和停复发（服刑停发规定排除社区矫正对象），第九部分第（三）项所涉老农保女性务工人员未满 60 周岁时按老农保规定领取。版本外、未按本办法领取或未满 60 周岁返回 `none`。
- `monthlyFen` 接收已认定的累计缴费整年与计发周岁，不处理零散月份折算或起付月。长缴部分取超过 15 年的整年数乘 2,000 分，高龄部分按未满 70、满 70 未满 80、满 80 三档分别加 0、1,000、2,000 分。仅计这两项，不计另行公布的基础标准、待遇调整或个人账户养老金。
- `none_iff`、`some_iff`、`zero_iff` 和 `never_one_fen` 核验范围与金额边界。适用时，恰在缴费不超过 15 整年且未满 70 周岁时月增为零。`year_step`、`age_bands` 和 `age_step` 核验两项叠加及逐年变化。

## 深圳员工参加仲裁，作证与旁听如何计薪？（`CnLaw/Semantics/Social/WagePayment/ShenzhenWitnessPay.lean`）

[深圳市人大常委会公告第二〇五号及重新公布的《深圳市员工工资支付条例》](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)，第四次修正自 2025 年 12 月 5 日起施行。第27条主句及第（三）项分别为

> 员工在正常工作时间内，有下列情形之一的，用人单位应当视为提供正常劳动并支付工资：
>
> （三）作为人民陪审员参加审判活动或者作为证人参加诉讼、仲裁活动；

- 第2条的地域、用人单位、劳动关系及公务员、参照公务员管理的人员等排除条件由外部核定（`inScope`）。第58条第（一）项的正常工作时间由用人单位在法定工作时间内确定。
- `Participation` 表示实际参与情形。按整分钟输入同一时间轴上的起点和非负时长，遇休息或身份变化分段，避免重复计时。分钟是模型精度，不规定取整方式。`deemedPaidMinutes` 仅计算本项视为正常劳动且应付工资的时长，不计算金额。
- `positive_iff` 刻画适用范围、三种活动与共有分钟的充要条件。`excluded`、`observer_only` 和 `empty_or_disjoint` 覆盖排除、仅旁听、空区间、相接和分离。`bounded`、`fully_inside` 和 `split_normal` 核对双重上界、全程落入和相邻工作时段可加性。

## 基本养老保险基金托管费与投资管理费（`CnLaw/Semantics/Social/Pension/BasicPensionFees.lean`）

[《基本养老保险基金投资管理办法》](https://www.mof.gov.cn/zhengwuxinxi/zhengcefabu/201508/t20150824_1431696.htm)（国发〔2015〕48号，依第72条自2015年8月17日印发之日起施行）第41条以托管养老基金资产净值为基数，第42条以投资管理养老基金资产净值为基数。`asIssued` 分别取 1/2000 和 1/200。第43条允许国务院有关主管部门适时调整费率，`Rates` 接收外部核实的两项适用上限。

限全年各自净值与费率恒定的情形。`withinCaps_iff` 证明每项均须满足「费用（分）× 正分母 ≤ 对应净值（分）× 分子」。`cap` 是满足该式的最大整分金额。零净值或零费率对应零金额上限。`rejected_iff` 证明任一项超过自身上限即不通过，不能以另一项节余抵销。这是分项规定的推论，不涉及变动净值计提、舍入政策或立法缺陷认定。


## 工会经费支付令与申请执行

[《工会法》第44条](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)（[2021年修正，2022年1月1日起施行](https://rsj.beijing.gov.cn/xxgk/zfxxgk/fdzdgk/xgfggk/202203/P020220314506700776368.pdf)）对应全国法条抽取 `S006.i_78`。[Lean 模型](../CnLaw/Semantics/Social/TradeUnions/PaymentOrder.lean)分两次核验同一笔应拨经费。

1. `orderBasis_iff` 核验企业、事业单位或社会组织无正当理由拖延或拒不拨缴时，基层工会或上级工会向当地人民法院申请支付令的本条依据。两者各可申请，无须共同提出。正当理由由外部认定。管辖、送达可能性、无其他债务纠纷等程序条件另核，申请不保证发令。
2. `execution_iff` 只看该令覆盖的部分。后句称工会，须另核申请人是该令适格债权人并满足其余执行条件。无令、失效、已履行均排除。有效令尚未履行时，须自收到支付令之日起的十五日期间已届满、无阻却执行的异议且拒不执行。期间届满和异议审查结果作为输入，待审不算已排除障碍。不重新裁断原欠缴理由，也不判断法院执行结果。

[工会法司法解释](../corpus/trade_union_law_interp.md)（2021年1月1日起施行）第3至5条仍引旧第43条。第3条指向被申请人所在地基层法院。第4条要求受理后先征询意见，仅争数额时就无异议部分发令。第5条关于上级工会申请或起诉的受理规定列举企业、事业单位，未将其文字扩写到社会组织。本模型不排除另诉。

[民事诉讼法（2023年修正）第225至228条](https://enipc.court.gov.cn/zh-cn/news/view-6231.html)规定发令后的书面异议经审查成立时，法院裁定终结督促程序，支付令自行失效。[民诉法解释（2022年修正）第435、436条](https://enipc.court.gov.cn/zh-cn/news/view-6228.html)区分异议事由。对债务本身无异议而仅主张无清偿能力等，不影响令的效力。

## 工亡职工子女的申请条件与停享事由

[《因工死亡职工供养亲属范围规定》](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020211229596537826347.pdf)（劳动和社会保障部令第18号，2003年9月23日公布，2004年1月1日起施行）区分两个时点。[第2至7条对照文本](https://hrss.qingdao.gov.cn/zcfg_47/flfggz_47/202206/t20220613_6133180.shtml) · [Lean 证明](../CnLaw/Semantics/Social/WorkInjury/DependentChild.lean) · [#702](https://github.com/lean-cn-law/lean-cn-law/issues/702)

- **申请**。按[劳社部函〔2004〕256号第八条](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5193650/content.html)取职工因工死亡时的条件。第2条涵盖婚生、非婚生子女（两类均含遗腹子女）、养子女和有抚养关系的继子女。第3条第（一）、（四）项下，子女须依靠工亡职工生前提供主要生活来源，且未满18周岁或完全丧失劳动能力。缺少主要生活来源条件，两条路径均不成立。
- **已领取后复核**。按复核时事实，第4条第（一）项要求年满18周岁且未完全丧失劳动能力。第（二）、（四）、（五）项中的就业、参军、被他人或组织收养、死亡各自足以停享。原为工亡职工的养子女与后来被他人或组织收养分开判断。第（三）项仅适用于工亡职工配偶再婚。

模型只接受已查明事实。第5条另规定被判刑收监执行期间停享，刑满释放仍符合资格的按规定标准享受。第6条的资格核定与劳动能力鉴定由相应机构负责。模型不推断自动续发、恢复或金额。

## 工会工作人员调岗时，谁须同意，何时恢复原工作？

`CnLaw.Semantics.UnionTransfer`

以[《中华人民共和国工会法》（2021 年修正）](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)为准，限本次修正自 2022 年 1 月 1 日起施行的版本。以下两款亦可在[北京市应急管理局公布的全文](https://yjglj.beijing.gov.cn/art/2021/12/24/art_9858_27154.html)核对。

#### 第十八条第一款

> 工会主席、副主席任期未满时，不得随意调动其工作。因工作需要调动时，应当征得本级工会委员会和上一级工会的同意。

副主席任期尚余 6 个月，因工作需要调岗，仅本级工会委员会同意，**还缺上一级工会同意**。这项缺失本身不能证明打击报复。只取得上一级工会同意时，仍须取得本级工会委员会同意。两方都未同意则两项都缺，两方均同意也只说明同意手续齐备。

`checkTransfer` 接受已核定的职务、任期状态、工作需要和两方同意事实。任内不足一个整月仍用 `unexpired 0`，届满另用 `expired`。任内没有工作需要时仍受不得随意调动的限制。任满或其他工会工作人员超出本款范围，不据此判断调岗合法。

#### 第五十二条第一款

> 违反本法规定，对依法履行职责的工会工作人员无正当理由调动工作岗位，进行打击报复的，由劳动行政部门责令改正、恢复原工作；造成损失的，给予赔偿。

`remedy` 面向工会工作人员，不限于任内主席、副主席。对同一事件分别核实违反本法、依法履职、已调动工作岗位、无正当理由和打击报复。任何一项明确不成立，本款救济不触发。没有否定项但仍有待核项，结论待核。工作需要与有无正当理由分别输入，模型不推断动机或分配举证责任。

五项均成立时，劳动行政部门责令改正、恢复原工作。该行为造成损失时另予赔偿，未造成损失时不触发本款赔偿，损失待核不影响前两项。模型不计算赔偿额。

第十八条第二款的罢免、第十九条的合同延长及其个人严重过失和达到法定退休年龄例外、第五十二条第二款的人身侵害及第五十三条的解除合同另行处理。[最高法工会法解释](https://github.com/lean-cn-law/lean-cn-law/blob/main/corpus/trade_union_law_interp.md)（2020 年修正，2021 年 1 月 1 日起施行）第二、六条所引旧法第十八、五十二条涉及合同延长和解除，不能把这些规则移用于本题。

| 条款 | 函数 | 定理 |
|---|---|---|
| 18(1) | `checkTransfer` | `outside_iff`, `protected_term`, `consent_boundaries` |
| 52(1) | `remedy` | `not_triggered_iff`, `pending_iff`, `restore_iff` |
| 18(1), 52(1) | `checkTransfer`, `remedy` | `missing_consent_not_enough`, `six_month_case` |

## 因参加工会活动被解除劳动合同的两种救济（`CnLaw/Semantics/Social/TradeUnions/Remedies.lean`）

[《中华人民共和国工会法》第 53 条及修改决定](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=94673)（2021 年修正，2022 年 1 月 1 日起施行）。以违反本法、劳动合同解除及下列因果关系的认定为输入。第（一）项是职工因参加工会活动被解除，第（二）项是工会工作人员因履行本法规定的职责被解除。仅有时间先后不足以认定原因。

`empty_iff` 和 `two_iff` 核验共同条件和两项事由。共同条件均具备且至少一项事由成立时，劳动行政部门有以下两种责令内容。两项事由同时成立也不重复计算。空列表仅表示本条未触发。

| 责令内容 | 已核定本人年收入 12 万元、解除期间应得报酬 3 万元 |
| --- | --- |
| 恢复工作并补发解除期间应得报酬 | 恢复工作并补发 3 万元 |
| 给予本人年收入二倍的赔偿 | 赔偿 24 万元 |

`order_iff` 核验每种组合，`participation_example` 回放第（一）项。金额以分计。`no_joint_order` 排除同一责令并列补发和赔偿，零额或等额也一样。`no_sum` 证明两笔均为正时不能以合计额替代任一单项，例中即不能填入 27 万元。

本模块不确定谁有选择权，也不计算诉讼给付总额。[最高人民法院关于在民事审判工作中适用《中华人民共和国工会法》若干问题的解释](https://www.court.gov.cn/zixun/xiangqing/282621.html)（2020 年修正，2021 年 1 月 1 日起施行）第 6 条沿用旧第 52 条编号，涉及法院依当事人请求裁判，赔偿路径另涉及按劳动合同法第 46、47 条给予经济补偿。该补偿与这里的补发报酬不同。

## 上海长期护理保险按季筹资与分账核算

[《上海市长期护理保险试点办法》](https://www.shanghai.gov.cn/202602bgtwj/20260122/83a46aaeed2448e4a54666ceb3d663df.html)（沪府办规〔2025〕19号，2025 年 12 月 27 日印发）。`CnLaw/Semantics/Social/MedicalInsurance/ShanghaiLongTermCare.lean` 直接依据市政府公报核验本版规则。

- 第 26 条规定的有效期为 2026 年 1 月 1 日至 2027 年 12 月 31 日。`outside_window_iff` 排除这两年以外的年份和 1 至 4 以外的季度编号。
- 第 3 条、第 6 条第 2 款。第一类为本市职工医保参保人员。职工医保统筹基金按当季用人单位缴纳职工医保缴费基数合计的 0.5% 调剂。基数以分输入，职工账以 1/200 分为单位保留精确值，不推定结算舍入方式。
- 第 3 条、第 6 条第 3 款。`age_boundary` 从本市当季已核实、去重的居民医保参保人周岁清单中计入年满 60 周岁者。居民医保统筹基金按该人数乘当季人均标准调剂。`Standard.approved` 要求外部已核实标准略低于第一类人均筹资水平，由市医保局、市财政局等部门制订并经市政府批准。模型不设折扣率，不推定年龄认定日。按第 6 条第 1 款，筹资水平可调整，逐季输入适用标准。
- `approved_accounts`、`unconfirmed_accounts` 和 `zero_boundaries` 区分已核金额、居民标准待核和算术零值。第 7 条规定基金纳入社会保障基金财政专户，统一管理、专款专用，经办机构分账核算。`employee_independent` 和 `resident_independent` 证明两账输入互不影响。分账支付不足且需要财政补贴时，另报市政府批准后执行（`subsidy_iff`）。模型只核验该程序条件，不计算补贴额、待遇或个人缴费。

## 首次创业补贴的主体资格与正常运营时长

[《就业补助资金管理办法》财社〔2026〕1号](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)于2026年1月9日落款，财政部网页标注1月19日发布。第26条规定自发布之日起施行，财社〔2023〕181号同时废止。第25条的2030年底期限针对中央财政相关支出，延续须经评估。模块 `CnLaw.Semantics.FirstStartupSubsidy` 仅处理已确认适用本版的个人申请。

| 条文 | 核验事实与结论 | 证明 |
| --- | --- | --- |
| 第5条第（二）项 | 首次创办小微企业或首次从事个体经营，未领过该一次性补贴。离校2年内高校毕业生（含第（一）项扩展范围，不另加未就业条件）、就业困难人员、返乡农民工任一身份即可，允许重叠。 | `nonTime_iff` |
| 第5条第（二）项、第17条 | 从同一工商登记日到同一核验日，分别输入经过和核实正常运营的完整月数。期间缺失或运营超过经过时长则待核。期间可信时，须正常运营至少12个月且通过其余条件。 | `review_iff`、`mayConsider_iff`、`shortOperation`、`firstAnniversary`、`returningFounder_boundary` |
| 第9、10条 | 排除同一项目与失业保险补贴重复享受、机关事业单位在编人员、第10条第一款八项中任一禁支事项。禁支按财政列支性质核定，获补后具体用途由申请人决定，不受该条限制。 | `nonTime_iff`、`mayConsider_iff` |

`assess` 返回 `some true` 只表示可进入裁量范围。首次、人员身份、周年及运营真实性由外部核定，不自行累加中断期间，也不以固定天数替代周年。第9、24条所涉省级具体标准和实施办法、个案金额及最终发放决定不在模型内。

## 职业培训补贴与同工种初次评价的证书差异

[财政部、人力资源社会保障部《就业补助资金管理办法》](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)（财社〔2026〕1号，通知落款2026年1月9日，财政部网页标注1月19日发布）。第26条规定自发布之日起施行，财社〔2023〕181号同时废止。第25条的2030年底期限限于中央财政相关支出，延续待评估。仅在已确认适用本版时使用[模型](../CnLaw/Semantics/Social/Employment/Training.lean)。

城镇登记失业人员属于五类人员。假设其完成合规就业技能培训，仅取得培训合格证书，且无下述发放限制。此前累计享受2次职业培训补贴，本次符合所核培训条件。已享受3次，证书仍合格，但不能再领第4次。即使同一职业（工种）初次通过职业技能评价，单凭该证也不满足评价证书条件。运行 `lake exe cnlaw-audit` 可复算这三项（true / false / false）。

- 第6条第（一）项第1目涵盖就业技能培训和创业培训。只录入本次培训后取得的合规列举证书。职业资格证书、职业技能等级证书、专项职业能力证书、培训合格证书均可。次数按人累计，计入哪些既往记录须另核（`training_iff`、`training_cap`）。
- 第4目独立核验本次评价通过、同工种此前未通过及本次评价取得的合规证书。前三类均可，明文“不含培训合格证”。另有合格证据时，培训合格证不妨碍通过。其他工种通过记录不影响本工种。评价条件的结果不裁定评价补贴与培训次数如何合计（`assessment_iff`、`completion_only`、`other_trade_irrelevant`）。
- 第9、10条逐项核实同一项目与失业保险补贴是否重复享受、是否为机关事业单位在编人员。任一成立即排除发放（`common_exclusions`）。第10条还列出八类禁支，须另核资金支出。个人、单位依法申领获得后可自行确定具体用途，该例外仅及领后用途。

两条路径均限五类人员，须先查明事实并统一工种编号。空表表示确认无相应记录。未核实证书及未列举种类不作推断。第9、24条所涉省级标准和实施办法、稳定就业后的提标、企业和项目制路径及最终给付均另核。

## 就业社保补贴的四条路径（`CnLaw/Semantics/Social/Employment/Subsidy.lean`）

[财政部、人力资源社会保障部《就业补助资金管理办法》](https://sbs.mof.gov.cn/zxzyzf/jybzzj/202601/t20260119_3982161.htm)（财社〔2026〕1号）落款 2026 年 1 月 9 日，财政部网页标注 1 月 19 日发布。第 26 条规定自发布之日起施行，财社〔2023〕181号同时废止。第 25 条的 2030 年底是中央财政相关支出的实施期限，是否延续待评估。个案时际适用另核。

| 条款与路径 | 先缴后补的计算依据和期限 | 全称核验 |
|---|---|---|
| 第 5 条第（三）项第 1 目，小微企业招用 | 毕业年度或离校 2 年内未就业高校毕业生，劳动合同至少 12 个月，单位三险实缴基数，最长 12 个月 | `graduate_hire_iff` |
| 同目，毕业生灵活就业 | 限离校 2 年内未就业高校毕业生，就业后实缴的 2/3 为上限，最长 24 个月 | `graduate_flexible_iff` |
| 第 2 目，单位招用就业困难人员 | 单位三险实缴基数，无第 1 目的小微企业和一年合同门槛 | `hardship_hire_iff`、`excluded_shares` |
| 第 2 目，就业困难人员灵活就业 | 就业后实缴的 2/3 为上限，与上行共用初核期限 | `hardship_flexible_iff`、`over_three_years_iff` |

毕业生范围沿用第 5 条第（一）项，含技工院校高级工班、预备技师班、技师班和特殊教育院校职业教育类毕业生。身份、招用、参保与相应时间窗口由外部核定。单位基数只加基本养老、基本医疗、失业三险单位实缴额，排除个人应缴额和其他费用。第 9 条第 1 款的省级标准另核。`last_fen` 以整分交叉相乘验证最大可行金额，无地方取整假设。

`InitialReview` 固定初核时距法定退休的整月数。按退休前可用整月核算，未延长取剩余月数与 36 的较小值，不足 60 个月且获准延长时取剩余月数，最长不超 60 个月（`term_bounds`）。不处理不足月折算及第 7 条第（二）项公益性岗位再次安置的期限重算。

`assess` 在无实缴、无剩余整月或条件不符时返回 `none`（`prior_payment`、`rejected_iff`）。`excluded` 对单位和个人均拦截第 9 条第 2 款同一项目与失业保险补贴重复享受、第 10 条第 1 款八类禁列支出及第 2 款对机关事业单位在编人员发放补贴的情形。第 3 款允许个人、单位自主决定已申领获得资金的用途，领取后用途不作为列支筛选输入。

## 农民工欠薪失信名单的列入与决定前改正

《拖欠农民工工资失信联合惩戒对象名单管理暂行办法》原办法（人社部令第 45 号）自 2022 年 1 月 1 日起施行。这里只核验第 59 号令自 2026 年 11 月 27 日施行的修订本第 5 至 8 条。[商务部转载人社部文本](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107184) · [Lean 模型](../CnLaw/Semantics/Social/WagePayment/MigrantWageListing.lean) · [议题 #751](https://github.com/lean-cn-law/lean-cn-law/issues/751)

第 5 条要求用人单位曾拖欠农民工工资，经人社行政部门依法责令限期支付后逾期未付，且符合以下至少一项。第（一）项是克扣或无故拖欠达到认定拒不支付劳动报酬罪的数额标准。第（二）项是欠薪违法行为引发群体性事件或极端事件并造成严重不良社会影响。列入对象包括单位及其法定代表人或者主要负责人、直接负责的主管人员和其他直接责任人员。

例如，无故拖欠达到适用数额标准，责令期限届满仍未支付。后来单位在决定前补清并已认定改正，逾期事实仍成立。未作不再拖欠农民工工资的书面信用承诺，仍应列入。若决定前还作出该承诺，第 7 条允许不列入，也保留列入选择。只承诺未改正仍应列入。见 `delay_at_threshold`、`correction_boundary` 和 `mustList_iff`。

| 程序 | 核验范围 |
|---|---|
| 第 6 条 | 决定前告知事由、依据、异议和信用修复等权利及第 7 条规定。自收到告知起 5 个工作日内可提异议。对期内异议，自收到异议起另算 5 个工作日核实，并告知结果。 |
| 第 8 条 | 自文书指定支付期限届满起 20 个工作日内决定。情况复杂且经人社行政部门负责人批准，可以延长 20 个工作日，实际采用延长才按 40 个工作日核验。列入须制书，载明事由、依据、联合惩戒措施提示、申请信用修复条件和程序、救济措施等，并按规定交付或送达。 |

`assess` 使用已查明事实，缺少所需阶段记录时待核。适用数额标准是否达到、因果关系及各起点的非负工作日计数由外部提供。`checksPass` 单独核对实际列入程序，不推断程序瑕疵效力、刑责或列入后信用修复。此处核验法定裁量，不登记缺陷。

## 社保关系转出后的历史记录保留与异议更正（`CnLaw/Semantics/Social/SocialInsurance/RecordTransfer.lean`）

[《社会保险个人权益记录管理办法》](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5195216/content.html)（人社部令第14号，2011年6月29日公布，7月1日起施行）第10至13条、第16条。以下为规则核验，限流动就业办理转移时同一人的同一段缴费历史。

原地转出60个月，新地只显示59个月。参保人员提出书面核查申请并提供相关证明后，经办机构应复核。仅凭差额不能断定漏记。复核查实漏记1个月，才据此补至60个月。即使新地已改正，原地也不能仅因转出就删除备查记录（`transfer_example`）。

| 条款 | 核验内容与证明 |
|---|---|
| 第10条 | 新地及时接收和管理。原地转出后按规定保留原记录备查，零个月也区别于记录缺失（`after_transfer`、`deletion_fails`）。是否及时、原记录是否完整留存及留存期外部核定。 |
| 第16条 | 参保人员或用人单位有异议并按上述路径申请即应复核（`review_iff`）。复核认定的月数决定改正目标，允许调减或归零。待复核、无误或查实月数相同时无本路径的月数调整（`correction_iff`、`no_target_iff`、`omitted_months`、`zero_boundary`）。 |
| 第11至12条 | 专人管理和日常维护，检查完整性、合规性，按程序修正和补充。禁止委托他人单独负责，外部协助须签保密协议（`staffing_iff`）。建立维护日志，登记时间、内容、原因、处理方法和责任人等。用改前和改后月数核对本次内容，缺日志不能通过（`log_iff`、`no_log`）。 |
| 第13、31条 | 采集、保管、维护等环节涉及的书面材料存档备查。会计等材料有国家特别规定的从其规定（`archive_iff`）。`completed_iff` 联合核验改数、维护、日志及书面申请和其余材料。材料清单完整性与特别规定履行情况由外部核实。 |

[《社会保险经办条例》](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html)（2023年12月1日起施行）第16条另规定办理时限及结果告知或查询服务，第31条要求经办机构索取身份证件以外的证明材料须有法律、法规和国务院决定依据。模型只检查已提供相关证明的路径，未匹配不推出可拒绝复核或可额外索证。模型不决定转移资格、具体期限或待遇数额，也不限制经办机构依职权纠错。

## 医疗机构医保定点申请的历史记录与履责

[国家医疗保障局令第2号《医疗机构医疗保障定点管理暂行办法》](https://www.nhsa.gov.cn/art/2021/1/8/art_37_4243.html)第十二条，自2021年2月1日起施行。以下为规则概述。Lean 模块为 `CnLaw.Semantics.MedicalDesignation`。

| 项号 | 何时不予受理 | 定理 |
|---|---|---|
| （三） | 未依法履行行政处罚责任，独立于解约史 | `penalty_independent` |
| （四） | 以弄虚作假等不正当手段申请定点，自发现日起未满三年 | `discovery_window` |
| （五） | 因违法违规被解除医保协议未满三年，或满三年仍未完全履行行政处罚法律责任 | `violation_clear` |
| （六） | 因严重违反医保协议约定被解除协议未满一年，或满一年仍未完全履行违约责任 | `breach_clear`、`one_to_three` |
| （七） | 法定代表人、主要负责人或实际控制人曾因严重违法违规导致原定点医疗机构被解除医保协议，距该次解除未满五年 | `former_institution_window` |
| （八） | 上述三类人员中有人被列入失信人名单，本项无五年条件 | `listing_independent` |

`Record` 按申请时已查明的事实逐项录入，同一事件符合多项须全部记录。第（四）项从发现起算，第（五）至（七）项按相应解约起算，输入已满周年数，零表示未满一年。事实认定、日期换算和记录完整性由外部核实。中止、到期未续签或仅知解约均不足以推定解约原因（第四十一至四十四条）。

`barred_iff`、`clear_iff` 和 `empty_clear` 分别核验任一项触发、全部排除及空表。空表表示核实后无相关记录。第（一）、（二）、（九）项、第九条再次评估仍不合格后一年内不得再次申请的限制及其他申报条件另查。

## 医疗机构医保定点申请与复评期限

[国家医疗保障局令第2号《医疗机构医疗保障定点管理暂行办法》](https://www.nhsa.gov.cn/art/2021/1/8/art_37_4243.html)（2020年12月30日公布，第53条规定自2021年2月1日起施行）。`CnLaw.Semantics.MedicalDesignationIntake` 仅核验该版本的程序期限。

| 条文 | 输入与结论 | 证明 |
|---|---|---|
| 第8条、第12条 | 外部先核定第12条各项不予受理情形。无排除时即时受理，材料内容不全仍应即时受理，并自收到材料之日起5个工作日内一次性告知补充。告知检查仅用于应告知且已发出告知的情形。 | `excluded_refused`、`immediate`、`notice_iff` |
| 第9条第1款 | 受理起总历时减去医疗机构补件时间。扣时大于总历时返回空值，净时恰为3个月仍合限。 | `invalid_iff`、`net_iff`、`timely_iff`、`overdue_iff`、`exact_limit` |
| 第9条第2款 | 初评不合格本身不触发禁申。未送达或自送达起整改不足3个月的复评记录返回空值。复评合格不触发禁申，仍不合格才检查一年期限。 | `reassess_iff`、`initial_no_bar`、`premature_iff`、`pass_iff`、`barred_iff`、`expired_iff`、`bar_boundary` |

工作日由外部核定。月数只用于起止对齐、扣时无重叠且可精确相减的完整月，不对零散日数取整。第9条第2款没有另列一年禁申期的起算日，须外部核定起点并确认满12个月对应满一年。解除本项限制不保证受理或签约。第9条第3款允许省级制定评估细则，第52条允许地方细化经办规程，具体适用另查。本例不作立法缺陷认定。

## 住房公积金提取事由与同时销户

[《住房公积金管理条例》第 24 条第 1、2 款](https://xzfg.moj.gov.cn/front/law/detail?LawID=1822)采用 2026 年 8 月 10 日第三次修订文本，依[国务院令第 844 号](https://nkj.moa.gov.cn/zcjd/202608/t20260821_6486871.htm)自 2026 年 9 月 20 日起施行。以下为规则核验，模块为 `CnLaw/Semantics/Social/HousingProvidentFund/Withdrawal.lean`。

职工已退休，又装修自住住房。按装修提取，第 2 款没有授予同时销户权限。按退休提取，则可以同时销户，是否销户仍可选择。`concurrent_grounds` 对其他事实的任意取值证明了这一区别。

| 第 1 款项号 | 本次提取依据与条件 | 依第 2 款可同时销户 |
|---|---|---|
| 一至五 | 依次为支付房租，购买、建造、翻建或大修自住住房，偿还购房贷款本息，装修自住住房，支付自住住房物业费 | 否 |
| 六 | 离休或退休 | 是 |
| 七 | 完全丧失劳动能力，并与单位终止劳动关系 | 是 |
| 八 | 出境定居 | 是 |
| 九 | 国务院批准的其他住房消费情形，由外部输入是否符合 | 否 |

`qualifies` 逐项核对，`eligible_iff` 和 `no_ground_iff` 证明有任一事由即可、全部不符则不能据本款提取。`housing_works_iff` 展开第二项的四种选择。`mayClose_iff` 精确限定本次依据及其条件，`closure_requires_eligibility` 证明可同时销户必有提取事由。

`incapacity_boundary` 要求两个条件同时成立。已完全丧失劳动能力且无其他事由时，劳动关系存续则两项权限均无，终止后可提取并可同时销户（`sole_incapacity`、`incapacity_witness`）。`decoration_only_basis` 和 `other_approved_boundary` 分别核验第四、九项。

模型每次核验职工本人所据的一项，不裁定多项合并办理。输入为已核实的事实。第 24 条第 3 款死亡或宣告死亡后的处理、第 25 条审批与支付、第 41 条违法提取或骗贷等引起的禁提限制另行判断。输出不能直接当作准予提取的决定。

## MedicalAgreement 定点医疗机构的医保协议处理

依据[《医疗机构医疗保障定点管理暂行办法》](https://www.nhsa.gov.cn/art/2021/1/8/art_37_4243.html)（国家医疗保障局令第2号，2021年2月1日起施行）第42至45条。[Lean 模型与证明](../CnLaw/Semantics/Social/MedicalInsurance/Agreement.lean)核验第43条第（一）项，其他十三项解除事由须另查。

`history` 按协议和有效期筛选已去重的记录。每次被中止只记一条，整改认定更新原记录。跨区同步不把多份协议的次数相加。主动申请本身不计次，获准的主动中止是否属于被中止须在输入前认定。即使认定不计次，仍须录入中止记录。此时 `uncounted_suspension` 保留期间的整改失败，跨区同步也不受计次资格影响。第45条允许对违规人员或科室中止或终止结算，两种措施都保留原计数和整改记录。根据 `first_suspension` 和 `next_suspension`，一次整改失败就足以触发义务，两次及以上则不依赖整改结果。

`simultaneous` 以实际处理为输入，适用于同一机构在任一其他统筹区的协议。所在地和地市级及以上两个条件缺一时，不能据第44条第2款推出同步。第42条中止期结束时，未超过协议有效期可继续履行，超过则终止。期满终止不触发同步解除。

`requestAllowed` 只检查第44条第1款的申请限制。中止、解除、不再续签均须提前三个月，按已核实的日历月计算。公立医疗机构不得主动申请前两项。第42条的申请中止还须经办机构同意，中止原则上不超过180日。`expiry_iff` 仅检查该路径下原则上自动终止的条件，满180日尚未超过，超过180日仍未申请继续履行才符合。模型不判定例外、认定第42条强制中止事由或计算费用。

---

## 困难单位降比、缓缴与限期缴存（`CnLaw/Semantics/Social/HousingProvidentFund/Relief.lean`）

依据[《住房公积金管理条例》第三次修订文本](https://xzfg.moj.gov.cn/front/law/detail?LawID=1822)，限[国务院令第844号](https://www.beijing.gov.cn/zhengce/gwywj/202611/t20261117_4948789.html)自2026年9月20日施行后的当期事项。直接核对官方文本，本专题不扩充语料清单，不登记缺陷。

| 条款 | 判断 | 定理 |
|---|---|---|
| 第20条第2款 | 确有困难，本单位职代会或工会讨论通过，中心审核，报管委会批准。对生产经营困难企业，[建金〔2018〕45号第四项](https://www.beijing.gov.cn/zhengce/zhengcefagui/201905/t20190522_61163.html)要求管委会授权中心审批。须核实授权适用且中心已作批准决定。 | `approved_iff`、`review_alone`、`unauthorized_centre`、`delegated_deferral` |
| 第19条第1、2款及第20条 | 单位按月从工资代扣代缴个人部分，自发薪之日起5日内将两部分汇入专户。获批降比仍需缴足核定额，获批全额缓缴暂不要求汇缴。经济效益好转后提高比例或补缴的后续处理另计。 | `reduction_bounds`、`deferral_iff`、`fifth_day` |
| 第40条 | 逾期未缴或少缴，中心应责令限期缴存。责令期限届满后仍未缴足，中心才进入可申请法院强制执行的阶段。 | `order_iff`、`sixth_day_review_only`、`no_application_without_order`、`last_order_day`、`application_iff`、`cured` |

例如，单位确有困难，工会通过，中心仅审核，全额缓缴尚未获批。当月应缴10000分，实缴0分。按核定计日，第5日仍在期内，第6日应责令限期缴存。责令末日仍在限期内。过期仍差1分与已缴足的结果不同，后者没有当期余额可追缴。

每次只看同一申请覆盖的当月款项。困难、程序先后、授权范围、批准有效期、金额（整数分）、计日及有效责令均由外部核定。只比较汇缴总额，不推算个人基数、比例、分户入账或节假日顺延。补足后不判断既往迟延责任。申请阶段只核验本条门槛，其他法定手续和法院裁定另行判断。

## 提前退休返聘与弹性延迟退休

[《超龄劳动者基本权益保障暂行规定》](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5249960/content.html)（五部门令第 56 号，2026 年 5 月 10 日公布，7 月 1 日施行）。[Lean 模型](../CnLaw/Semantics/Social/LaborContract/RetirementEngagement.lean)核验同一用工在评价日的规则，本专题不提出修法建议。

| 条款 | 核验范围 | 定理 |
|---|---|---|
| 第 24 条 | 距施行日的有符号天数小于零时不适用，零当天纳入。事实未核定时保留待核状态。 | `before_commencement`、`unknown_pending`、`opening_day_examples` |
| 第 2 条第 1、2 款 | 限境内单位招用。普通路径要求严格超过本人法定退休年龄、受单位劳动管理并从事单位安排的有报酬劳动。第二款单列符合规定提前退休后才受聘者，无须等到超龄。 | `agreement_iff`、`ordinary_at_or_below` |
| 第 23 条 | 依法弹性延迟退休期间的原关系按单位性质适用劳动合同法、事业单位人事管理条例等，任何第 8 条事件均不改变分流。 | `delay_priority`、`no_effects_iff` |
| 第 6、7 条 | 单位应订立书面用工协议。双方协商一致可变更约定，合意变更本身不构成合意解除。 | `writing_iff`、`variation_iff` |
| 第 8 条第 1、2 款 | 协议期满、双方约定的工作完成、约定终止条件出现、双方协商一致解除协议，任一项即足以终止用工。 | `termination_iff`、`early_rehire_completion` |

退休资格、退休与招用先后、实际年龄比较和协议事实由外部核定。仅算例用整月差。模型只核验书面形式义务，不检查协议各项内容。未输出第 6 至 8 条效果不表示原合同必然存续，原劳动合同的终止节点另见[延迟退休模型](../CnLaw/Semantics/Social/LaborContract/DelayedRetirementTermination.lean)。

## 事业单位工作人员退休与立案调查（`CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/DisciplineAtRetirement.lean`）

[《事业单位工作人员处分规定》](https://zsgx.mohrss.gov.cn/zsgx/htmlDocument/2024-01-10/detail_49961.html)（中共中央组织部、人力资源社会保障部，人社部发〔2023〕58号，2023年11月6日印发，第45条规定自发布之日起施行）。本专题只核验已确定适用该版本的案件。第42条关于旧案复核、申诉和未结案件的时际规则由调用方先行核对。

| 条款 | 查询和证明 | 规则边界 |
| --- | --- | --- |
| 第2条第2款、第26条第2款 | `retirementBar`、`retirementBar_iff` | 在职被调查人处于立案调查期间，所在单位不得办理退休，包括从事管理的人员。初查或结案后未触发本款禁令，不能据此认定可退休。第1款暂停职责的条件不限制第2款。 |
| 第2条、第14条 | `retired`、`management_referral`、`unresolved_and_noSanction`、`investigation_iff` | 任免机关、事业单位对从事管理的人员给予处分，实体问题转由《中华人民共和国公职人员政务处分法》第二、三章处理，程序、申诉等仍适用本规定。对其他已退休人员，退休前或退休后的行为应受处分时，可以立案调查，不再作出处分决定。事实未明保留待定，无需处分则未触发本条。 |
| 第4条、第14条、第43条 | `adjustment_iff`、`below_threshold_iff` | 对上述非管理人员，降低岗位等级本身及开除均须按规定相应调整待遇。警告、记过不触发本条调整义务。 |

例如，退休后查明退休前行为应受记过，仍可立案调查且不再作出处分决定。若应受降低岗位等级处分，另须调整待遇。行为时间与发现时间分开理解。应受处分种类由外部认定，模型不推断立案前必须先确定处分档次，不替代第25条第（一）项的立案程序，也不计算待遇金额或判断其他调整依据。

## 社保基金监督举报的办结期限

[《社会保险基金监督举报工作管理办法》](https://app.www.gov.cn/govdata/gov/202304/27/500241/article.html)（人社部令第49号，2023 年 1 月 17 日公布，5 月 1 日施行）。下列为 `CnLaw.Semantics.FundReportClock` 的规则摘要。

- 第 27 条第 1 款与第 21 条第 1 款第（三）项。依法处理处罚、依法建议或移交、未发现规定情形或其他依法应办结事由，须经人社行政部门批准办结（`close_iff`）。到期不自动办结。对同一事项再次举报，已办结且没有新有效线索时触发该项不予受理（`refuse_iff`）。有新有效线索需另审，不能直接推出受理。
- 第 23 条第 2 款。已受理未办结时可以合并。仅在再次举报提供新有效线索且确定合并办理时，从确定合并办理之日重算（`restart_iff`、`balance_after_repeat`）。否则保留原事项已计时间。
- 第 27 条第 2 款。自受理日起 60 个工作日内办结。输入本轮实际延长的总工作日数，0 表示未延期。正数须情况复杂、部门负责人批准且至多 30 个工作日，否则余额无效（`invalid_extension_iff`、`limit_bounds`）。余额为零表示恰好到期，负数表示逾期。
- 第 28 条。事由包括需有权机关解释或确认、人员下落不明等致无法继续、被举报机构或单位终止且承受人未定致无法继续、不可抗力致无法继续、因案情重大、疑难复杂或者危害后果特别严重，确需提请上级主管部门研究决定，以及其他依法应中止情形。具备相应完整事由、经部门批准且实际中止才扣除中止期间。情形消除当日应恢复并续算，迟延恢复的时间照计（`full_charge`、`resume`、`merged_resume`）。

输入为外部核实的事实与连续、不重叠的工作日区间，按确定合并、中止与情形消除等节点分段。仅计算原事项，未重复举报时可从受理日起以已计 0 日、两个标志均假起算。不推定原延期跨重算有效，不计算第 26 条交办移送的特别时限或行政处罚期限。`fifteen_left` 对任意合并前已计日数证明重算后计 45 日再依法中止 10 日、无延期时余 15 个工作日。

## 民事回避申请与复议期间的参与规则

[《民事诉讼法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)（2023 年修正，2024 年 1 月 1 日施行）第 47–50 条、第 85 条第 2、3 款，对应全国库 `Procedural.S003`。[民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，2022 年 4 月 10 日施行）第 43–49 条补充回避事由、人员范围及依职权决定等规则，第 125 条明确按日计算从次日起算。

[Recusal.lean](../CnLaw/Semantics/Procedural/CivilProcedure/Recusal.lean) 限有法庭辩论的民事审理，当事人对已核明身份的人员口头或书面申请回避。只核验程序，不认定回避事由成立，不涵盖自行回避、依职权决定或执行阶段。

- `filing_iff` 要求说明理由。原则上在开始审理时提出，审理开始后才知道事由的，可在法庭辩论终结前提出。未满足申请条件不排除另有自行回避义务。
- `authority_split` 区分院长担任审判长或独任审判员（审判委员会决定）、非院长的审判人员（院长决定）与其他人员如翻译人员（审判长或独任审判员决定）。不处理院长以其他身份参与的情形。
- 初次决定前原则上暂停参与，需采取紧急措施时仅标记例外。限初次申请被驳回的示例，申请人不服，可在接到决定时申请复议一次，复议期间不停止参与。`review_continues_iff` 不以同日代替接到决定时这一事实，重复申请不能据此再次启动复议。
- `decisions` 限已依法启动复议的记录。两次决定各自从相应申请次日起算三日，末日起连续法定休假日数分别由外部提供。时间倒置在同段标为 `reversed`，复议申请早于初次决定返回 `none`。初次决定可口头或书面作出，复议决定还须通知申请人，此处仅核验作出决定的日期。

## 小额诉讼一审终审的金额分层与强制退出

[SmallClaims.lean](../CnLaw/Semantics/Procedural/CivilProcedure/SmallClaims.lean) 在全国库 `Procedural.S003` 的规范条目 i_265–267、i_270–271 基础上独立实现判定。依据[《中华人民共和国民事诉讼法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)（2023 年第五次修正，2024 年 1 月 1 日起施行）第 165、166、169 条及[最高人民法院民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（[2022 年修正](https://www.court.gov.cn/zixun/xiangqing/353731.html)，4 月 10 日起施行）第 271–273、278–279 条。以下验证程序分层，不作漏洞认定。

限基层人民法院及其派出法庭。第 273 条另许海事法院审理海事、海商小额案件，此处不处理。输入须已查明是否为金钱给付、事实清楚、权利义务关系明确、争议不大，以及是否允许适用简易程序（参照解释第 256、257 条）。第 166 条的任何事由都优先排除适用，包括人身关系、财产确权、涉外、需要评估或鉴定、对诉前评估或鉴定结果有异议、一方下落不明、反诉及其他不宜情形。双方约定不能消除排除事由（`exclusion_priority`）。

以分为单位，A 为标的额，W 为本省、自治区或直辖市已公布的上年度就业人员年平均工资。上年尚未公布才采用已公布的最近年度数。地域、年度及公布状态由输入方核实。选中值缺失或为零时无法作金额判断（`published_first`、`fallback`、`invalid_iff`）。零标的额只作算术边界，不推断起诉条件。

| 其余条件具备且 W 为正 | 小额程序 | W 为 10 万元 |
|---|---|---|
| 2A ≤ W | 依法适用，一审终审 | 5 万元 |
| 2A > W 且 A ≤ 2W | 须双方约定，适用后同为一审终审 | 20 万元 |
| A > 2W | 即使双方约定也不得适用 | 20 万元零 1 分 |

`partition` 与 `outcome` 双向刻画三个互斥且完备的区间和约定效果。`cent_boundaries` 验证两个上界所在的最大整分和再增一分的结果，涵盖奇数分工资。`tenWan` 复现表中算例。

对已进入小额程序的案件，`during` 只给出下一程序步骤。法院发现不宜适用或审查认定异议成立时须退出。审中提出反诉即触发退出，仍可适用简易程序时依其其他规定审理，应适用普通程序时裁定转入（`exit_iff`、`counterclaim_exit`）。无独立退出原因时，开庭前提出的程序异议须审查，不成立的裁定驳回异议（`objection_review`）。不处理逾期异议、并行裁定、口头裁定记录、事实免证或再审。

## 北京社保基金举报奖励的归属与领取

[《北京市社会保险基金监督举报奖励暂行办法》](https://rsj.beijing.gov.cn/xxgk/2024zcwj/202406/t20240617_3717271.html)（京人社督发〔2022〕50号，官网标示现行有效）。网页实施日期栏列 2022 年 12 月 30 日，本文按第二十条明定的 2023 年 1 月 1 日起施行，同日废止京劳社督发〔2008〕101、109号文件。模型见 `CnLaw/Semantics/Social/SocialInsurance/BeijingFundReward.lean`。

| 条款 | 输入与结论 | 证明 |
|---|---|---|
| 第二、九、十一条 | 限公民、法人及其他社会组织，限基本养老、失业、工伤保险基金。第五至八条所涉行为范围由外部核定。第九条八项排除分列于事项和举报记录，逐人判断涉及自身权益且可另行投诉的情形，另排除已由诉讼、仲裁等法定途径判决裁定或已进入上述程序的事项，以及主要事实、证据事先已由人社部门、纪检监察、审计或公安部门掌握的事项，原受理或办结还须原程序及结论均合法且符合事实。逐人核对本事项监督职责、完全民事行为能力和具体线索或有效证据，要求查实且结案。 | `eligible_iff`、`scope_iff`、`ready_iff`、`duty_blocks` |
| 第十条 | 原则上实名。匿名求奖须主动提供可识别信息及有效联系方式，缺一视为主动放弃。分别举报按受理先后，联名只用一份已核定的正整数分额度。 | `anonymous_waiver_iff`、`anonymous_iff`、`winner_iff`、`unique_recipient`、`second_accepted_first`、`tied_pair`、`joint_iff`、`joint_none`、`acceptance_example` |
| 第十四条第三、四项 | 审核通过的案件，审核和联系分别以办结后 5、10 个工作日为限。领奖另从接到通知书计 30 个工作日，须按期提供本人有效身份证件和收款方式。正当理由排除无故逾期放弃，明确拒绝独立生效。 | `agency_remaining`、`waiver_iff`、`no_receipt`、`within_window`、`justified_delay` |

输入限同一事项，至少两名不同且均合格的举报人。联名共用线索，忽略个别寄件和受理时间。空列表或无金额表示模型无法确定分配，不推定并列优先、资格不齐时递补或联名均分。工作日序号由外部依法确定。未触发放弃不保证支付。第十二条金额核定、第十四条评估、移送、备案与实际发放均在模型外。

## 刑事诉讼法第55、56、60条的证据审查

[刑事诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日修正施行，全国法骨架 `cn_09_001`）· [最高法刑诉法解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，2021 年 3 月 1 日起施行）· [Evidence.lean](../CnLaw/Semantics/Procedural/CriminalProcedure/Evidence.lean)

- 第56条第1款、第60条及解释第123至126、137条。庭审后，法院确认或不能排除以相应非法方法取得犯罪嫌疑人、被告人供述、证人证言或被害人陈述时，排除该项（`statement_excluded_iff`）。法院先处理第124条受刑讯影响的相同重复性供述及两项例外，包括更换调查、侦查人员后重新讯问，以及审查逮捕、审查起诉或审判阶段的讯问，均须核对法定告知、自愿性等要件。
- 物证、书证收集程序违法且可能严重影响司法公正时须补正或作出合理解释，两者均不能做到则排除（`exhibit_excluded_iff`）。审理后仍不能排除存在第56条排除事由的物证、书证单列为 `unresolvedExhibit`。尚待调查或补正的不输入。第56条第2款另及侦查和审查起诉，本模型只核验判决依据。
- 第55条两款。针对同一被告人，输入拟据以定案的证据，其他资格问题已另审。`passes_iff` 要求至少一项留存的非供述证据，并由法院对过滤后的全案分别认定定罪量刑事实均有证据证明、定案证据均经法定程序查证属实、综合全案已排除合理怀疑。证据种类标签不推算证明力。`excluded_batch_irrelevant` 证明在任意位置插入任意一批应排除证据不改变结果。

## 商品房消费者排除执行与余款退还

[《最高人民法院关于审理执行异议之诉案件适用法律问题的解释》](https://www.court.gov.cn/zixun/xiangqing/471731.html)（法释〔2025〕10号，第十一条、第二十三条，自 2025 年 7 月 24 日施行）。以下为规则映射。模块为 `CnLaw/Semantics/Procedural/CivilProcedure/HousingConsumer.lean`。

限适用该解释且可实体审理的执行异议之诉。案外人以商品房消费者身份请求排除执行。输入为经举证认定的事实，时刻按事件先后编号，金额用整数分。执行标的须为登记在被执行房地产开发企业名下的新建商品房，案外人须在查封前与房地产开发企业等签订合法有效的书面买卖合同，所购房屋用于满足家庭居住生活需要。

| 条款 | 可核验边界 |
|---|---|
| 第一款 | `support_iff` 对建设工程价款优先受偿权、抵押权、一般金钱债权统一刻画支持条件。查封前全付无需补交（`full_payment`）。部分付款须依约且大于零，余款须在查封后、一审法庭辩论终结前交人民法院执行。 |
| 第一款第二项 | `timely_total_iff` 与 `single_top_up` 核对多笔和单笔交款。仅统计实际交法院执行的余款，每笔正额均须严格落在窗口内。总额不足即不满足本款（`shortfall`）。 |
| 第二款 | `transfer_iff` 要求另有请求被执行人办理所有权转移登记手续，且符合第一款。 |
| 第三款 | `return_iff` 以判决驳回案外人诉讼请求为独立输入，及时退还实际交付执行的余款，不含查封前已付金额，不设固定天数。 |

`invalid_account` 将零总价或累计超付留待核账。无正额可退、未判驳或账目异常时不输出退款金额。第一款未满足不推断驳回，不处理第十二条解除合同后的价款请求或第十三条代偿主债权等其他依据。

## 《公司法》第 163 条财务资助累计额

[2023 年修订，第 163 条第 1、2 款](../corpus/company_law.md#L937)（2024 年 7 月 1 日起施行）对应 [Assistance.lean](../CnLaw/Semantics/CivilCommercial/Company/Assistance.lean)。限股份有限公司为他人取得本公司或母公司股份提供资助，排除员工持股计划和董事回避情形。

| 核验对象 | 定理 |
|---|---|
| 公司利益、股东会决议或获授权董事会全体董事三分之二以上赞成 | `ready_iff`、`board_iff` |
| 固定正股本、无冲回时，逐笔检查与累计总额上限的关系 | `check_iff`、`installments_iff` |
| 零股本或期初超限、零额记录、剩余额度最后一分、七名董事算例 | `invalid_opening`、`zero_grant`、`last_fen`、`seven_directors` |

## 直接行政起诉的知悉起算与最长起诉期限

[Lean 模型](../CnLaw/Semantics/Procedural/AdministrativeLitigation/DirectFiling.lean) · [议题 #885](https://github.com/lean-cn-law/lean-cn-law/issues/885)。以下为规则核验，限适用 2026 年新解释的案件。

| 法源与版本 | 模型中的期限 |
|---|---|
| [《中华人民共和国行政诉讼法》2017 年修正](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)第 46 条、第 48 条 | 已正确告知时，直接起诉一般为六个月。自作出日起另有五年或二十年上限。扣期与延长另行审查。 |
| [最高法行政诉讼法司法解释，2018 年 2 月 8 日施行](https://www.court.gov.cn/zixun/xiangqing/80342.html)第 64 条第 1 款、第 65 条 | 未告知时保留知悉起诉期限起算的特别规则，结合第 46 条按六个月计算，并受一年限制。迟知内容也受作出日起的上限约束。 |
| [最高法关于适用行政诉讼起诉期限若干问题的解释，法释〔2026〕3号](https://www.court.gov.cn/zixun/xiangqing/498801.html)第 2、3、11 条 | 自 2026 年 5 月 1 日起，不一致处适用新解释。一般六个月和一年上限均以知悉行为内容和实施主体两者的较晚日为起点。仅直接针对行政行为导致的不动产所有权、用益物权或担保物权设立、变更、转让、消灭而起诉，才用二十年。 |

知悉均含应知，由外部认定。按单个起诉人计算。假设行为作出即对外生效，可直接起诉。未告知时，模型只处理在上述共同起点至起诉日之间知悉期限，或截至起诉仍不知且不应知期限的情形。后一情形只比较一年和作出日起的上限。证据不足不能填作仍不知。

`anchor_eq_max` 证明共同起点。`correct_iff`、`omitted_iff`、`unaware_iff` 证明及时等价于逐项满足适用上限。`annual_binds`、`outer_binds` 给出上限决定截止日的条件。`last_day`、`past_deadline` 和 `knowledge_too_late` 分别核验末日、逾期与迟知不能突破上限。依 2018 年司法解释第 48 条，起始日不计入，末日为节假日时须顺延。模型排除需顺延的情形，按公历对应日计算，无对应日取月末，以整数日比较。

`timely` 仅判期限。遇事实未核定、跨版本、特别期限、复议、不履责、更正或冒名婚姻登记等特殊路径、错误告知、第 48 条扣期或延长、节假日顺延或提交时点问题，传入 `eligible = false`（参见新解释第 4 至 10 条）。此时或日期顺序不符时返回 `none`，见 `unresolved_iff`。不推断其他立案条件。

## 减资和清算的通知、公告与单个债权人的行权时间

[《公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，2024 年 7 月 1 日施行）第 224 条第 2 款、第 225 条第 2 款、第 235 条第 1 款。[CreditorNotice.lean](../CnLaw/Semantics/CivilCommercial/Company/CreditorNotice.lean) 按单一债权人的实收情况核验期限，区别于 `ForfeitureLifecycle` 对失权减资的整体排期。

| 路径 | 第 0 日与程序期限 | 债权人适用的期限 |
|---|---|---|
| 普通减资 | 股东会减资决议，10 日内通知，30 日内公告 | 接到通知后 30 日内，未接到的自公告后 45 日内，可要求清偿债务或提供相应担保 |
| 已符合第 225 条第 1 款的补亏减资 | 股东会减资决议，仍须在 30 日内公告 | 第 224 条第 2 款不适用，不据此要求个别通知或生成清偿、担保请求期 |
| 清算 | 清算组成立，10 日内通知，60 日内公告 | 接到通知后 30 日内，未接到的自公告后 45 日内，向清算组申报债权 |

`sources` 核对语料位置。`individualNotice` 单独核验通知义务，`publication` 假定公告已在报纸或国家企业信用信息公示系统发布。见 `notice_excluded_iff`、`notice_ten_days`、`publication_timely_iff`、`publication_gap`、`reduction_exception`。

`creditor` 的收件日与履行通知义务之日分别核定。只有确认未收件才按实际公告日起算，不能用公告期限届满日代替。见 `receipt_controls`、`receipt_boundary`、`publication_boundary`、`missing_evidence`、`receipt_unresolved_iff`、`two_clocks`。

按[《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)（2021 年 1 月 1 日施行）第 201、203、204 条，假设无特别规定或约定，起算当天不计入日数。同日行为先后已核，按各自核定的法定休假日顺延日数和末日截止时刻调用 `CivilTimeLimits.afterCutoff`。缺少顺延信息、恰在末日而截止时刻比较不明或行为早于所选起点时，保留待核。程序归类、迟延的实体后果、补报及登记另核。

## 母子公司吸收合并中的两项股东会决议豁免

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年 12 月 29 日修订，2024 年 7 月 1 日起施行），`corpus/company_law.md` 第 1183–1193 行。模型见 `CnLaw/Semantics/CivilCommercial/Company/Absorption.lean`。

| 条款 | 输入与结论 | 证明 |
|---|---|---|
| 第218条、第219条第1、2款 | 母公司存续，非全资子公司解散。持股份额与总份额同单位，价款与母公司净资产以分计。四种豁免组合均可实现 | `recombine`, `all_combinations` |
| 第219条第1款 | 持股至少 90% 触发子公司豁免、通知其他股东及其合理价格收购请求权 | `stake_step`, `minority_iff` |
| 第219条第2款 | 价款不超过母公司净资产的 10%，且章程未排除简化。持股 90%、净资产 1000 万元时，无章程例外，支付 100 万元可双免，多付 1 元仅子公司免 | `charter_exception`, `last_fen`, `one_fen_step`, `both_limits`, `add_price`, `example_yuan` |
| 第219条第3款、第220条 | 分别检查实际省去股东会决议一方的董事会决议，以及双方债权人通知和公告 | `omission_iff`, `resolution_taken`, `both_skipped`, `creditors_both` |

假定母子关系已核实，双方净资产为正且均设股东会和董事会，无特别规则介入。类型排除零持股、全资或超额持股、零价款和非正的母公司净资产。章程例外由外部核定。`protection` 列出第219条第1款的保护，不判断合理价格或其他请求权。`procedures` 以各方决议后依法按期通知（十日内）和公告（三十日内）的核实结果为输入，不计算日历。合并协议、资产负债表、财产清单及债权人要求清偿或担保的期间另行审查。

## 行政诉讼被告延期举证与补充举证（`CnLaw/Semantics/Procedural/AdministrativeLitigation/Evidence.lean`）

本项核验自 2018 年 2 月 8 日起适用的规则组合。[《中华人民共和国行政诉讼法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)（2017 年 6 月 27 日第二次修正）第 34 条第 1 款要求被告举证并提供所依据的规范性文件。模型逐项处理证据。[最高人民法院适用解释](https://www.court.gov.cn/fabu/xiangqing/80342.html)（法释〔2018〕1号）第 34、163 条排除[行政诉讼证据规定](https://ipc.court.gov.cn/zh-cn/news/view-398.html)（法释〔2002〕21号）第 1 条中不一致的十日期限。

| 条款 | 可执行判断与证明 |
| --- | --- |
| 法第 36 条第 1 款、解释第 34 条 | `available_iff` 要求作出行为时已收集、因不可抗力等正当事由不能提供、收到起诉状副本起十五日内向法院书面申请并获准。`application_cutoff`、`no_written_request`、`excluded` 界定申请边界和不进入延期路径的情形。 |
| 法第 34 条第 2 款、解释第 34 条 | `timely_iff`、`day15_day16` 按事由消除后日数判定。`late_like_omitted`、`absent_iff` 证明不提供与无故逾期同效，涉及第三人合法权益且该第三人举证才例外。 |
| 法第 35 条、第 36 条第 2 款、证据规定第 2 条 | `extension_independent` 覆盖被告及其诉讼代理人与三类取证对象。`supplement_iff`、`separate_grants` 覆盖原告或第三人新提理由或证据、一审相应补证及两项许可的全部组合。 |

日数为已处理期间计算和顺延的自然数，事件当日为零。时序与事实认定由外部给定。解释第 34 条直接规定逾期后果，模型结合上位法保留第三人例外。另主张正当事由时，`further_grounds` 仅标记待审，不自动续期。未进入延期路径不推定逾期。不判断一般举证期限、证据采信或案件胜败，不认定漏洞。

## 犯罪预备、未遂与中止

[《刑法》第二十二至二十四条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023 年 12 月 29 日修正，修正案十二自 2024 年 3 月 1 日施行）对应 [Inchoate.lean](../CnLaw/Semantics/Criminal/GeneralProvisions/Inchoate.lean)。限定单一故意犯罪尚未既遂。裁判认定是否着手、停止原因、自动性、防止行为与结果未发生之间的因果关系及损害。仅有犯意不进入模型。

| 犯罪过程中停止的情形 | 归类 | 仅依本条的处罚约束 |
|---|---|---|
| 为犯罪准备工具或制造条件，尚未着手，因意志外原因停止 | 预备 | 可以比照既遂犯从轻、减轻或免除 |
| 已着手，因意志外原因未得逞 | 未遂 | 可以比照既遂犯从轻或减轻 |
| 自动放弃犯罪或自动有效防止结果发生 | 中止 | 无损害应免除，有损害应减轻 |

第二十二条第一款定义预备行为。表中对停止原因的限制是为区分最终形态所作的建模选择，预备期间自动放弃也可成立中止。四个归类等价定理覆盖表中三行及原因待核。原因混杂未能认定时，归类与处罚均待核；仅尝试防止，不能直接认定有效。中止后损害不明只暂缓处罚判断（`pending_iff`）。

`optional_relief_iff` 逐项核对可选措施，允许不从宽。`mandatory_relief_iff`、`discontinuation_rules` 和 `harm_changes_rule_iff` 证明在模型内只有中止的处罚约束随损害有无改变。具体罪名的追责门槛（如[盗窃刑事案件司法解释](https://www.court.gov.cn/fabu/xiangqing/5228.html)第十二条）、共同犯罪、其他量刑依据及最终刑罚另行判断。

## 行政代履行的一般程序与立即清除

[《中华人民共和国行政强制法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c5b6bfc45a5e45ca91b4a1ad2a1d2d93.html)（2011 年 6 月 30 日通过，依第 71 条自 2012 年 1 月 1 日施行）。`CnLaw/Semantics/Administrative/Enforcement/SubstitutePerformance.lean` 复用全国骨架 S057，`sources_live` 核对下列条款位置和库内效力。

| 条款 | 输入与证明 |
| --- | --- |
| 第 50 条 | `proceed_iff` 要求依法作出排除妨碍、恢复原状等义务决定，逾期经催告仍不履行，后果已经或将危害交通安全、造成环境污染或破坏自然资源。限机关自行实施或委托无利害关系第三人。 |
| 第 51 条第 1 款第 1、2 项及第 69 条 | `Decision.complete` 核验事前送达及姓名或名称、地址、理由、依据、方式、时间、标的、费用预算和代履行人。`incomplete_decision`、`no_reminder` 排除缺项及漏催告。`third_workday`、`holiday_invariant` 核验从两个到三个工作日及插入法定节假日的影响。`stop_iff` 保证履行优先停止，`ordinary_witness` 展示可通过情形。 |
| 第 52 条 | `immediate_iff` 穷尽道路、河道、航道或公共场所与遗洒物、障碍物或污染物的组合，另须立即清除且当事人不能清除。见 `refusal_insufficient`、`road_spill`。对已实施事件，`duties_discharged_iff` 单独核对缺席时事后立即通知和依法处理两项义务。 |

模型假定事实已查明。按至少提前三个工作日核验，计入区间、调休及日期分类由外部核定。一般程序仅检查实施前条件，不判断第 51 条的现场监督、签章、费用及例外、手段合法性，也不推论立即程序一概免除其他要求。

## 全国社保基金境内投资的两类候选机构

[财政部、人力资源社会保障部令第117号《全国社会保障基金境内投资管理办法》](https://tfs.mof.gov.cn/caizhengbuling/202612/t20261207_4006050.htm)（2026年11月27日署令）第2、59条。[NssfAdmission](../CnLaw/Semantics/Social/SocialInsurance/NssfAdmission.lean) 只核验社保基金会境内投资的候选机构。输入为已校验的公历日期（YYYYMMDD）、已核金额（分）与已满年数。2027年1月1日前返回 `none`，当日起适用本版，第12号令《全国社会保障基金投资管理暂行办法》同时废止。模型不评价旧规下的资格。

- 第23、25条要求专业性投资管理机构为境内注册、经金融监管机构批准设立、具有基金管理、资产管理等资格的独立法人。实缴至少1亿元，净资产至少10亿元，境内证券投资管理经验满5年，还须管理审慎、经营规范、资产管理业绩和财务状况良好。
- 第31、33条涵盖商业银行及其他金融机构。实缴至少80亿元，还须有专业托管能力、足够的熟悉托管业务的专职人员、丰富的托管经验、安全高效的清算和交割能力、良好的信息技术服务和支持能力。`custodian_independent` 证明单独改变净资产和证券投资管理年数不影响托管筛选。
- 第25条第4、5项与第33条第3、4项均核验良好社会信誉、最近5年无重大违法违规、未受金融监管机构重大行政处罚，以及完善的法人治理结构、风险管理制度和内部控制机制。处罚条件按适用口径单独核实，模型不推定其回溯期间。`compliance_veto` 证明两项合规条件任一被否定均足以排除两类资格。

`outside_iff`、`pass_iff`、`fail_iff`、`pending_iff` 刻画全部结果。施行后，有一项确定不满足即不通过；无否定但仍有待查事实时保留待核；全部满足才通过。第23、31条的实际受托及合同履职不作申请前提。第24、32条另要求发布选聘信息、由包括足够独立人士的专家评审委员会参照政府采购管理制度评审并投票建议名单、社保基金会集体讨论决定并公布结果。模型不推断获聘，也不核验第12、13条的签约备案与双方独立性。

## 共有物分割请求与分割方式（民法典第 303、304 条）

[《中华人民共和国民法典》官方全文](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行），对照 `corpus/civil_code_property.md`。下表对应 `CnLaw/Semantics/CivilCommercial/Property/CoOwnershipPartition.lean`，复用 `CoOwnershipPreemption.CoOwnershipKind`。

| 条款 | 单方请求路径上的判断 | 定理 |
|---|---|---|
| 第 303 条 | 为维持共有关系订立的不得分割约定仍有约束力时，须有重大理由需要分割。没有约定或约定不明确时，按份共有人可随时请求，共同共有人须共有基础丧失或有重大理由需要分割。 | `request_iff`、`binding_iff`、`unclear_eq_absent` |
| 第 303 条的定期约定示例 | `fixedTerm` 自约定起算，以已满的完整约定年度计。零期限或期限届满且无后续约定时回到一般规则。 | `fixedTerm_request_iff` |
| 第 303 条与第 304 条第 1 款 | 请求受限时停止这条路径。可请求时区分方式协商未决、已达成协议和协商不成，只有最后一种进入法定方式判断。 | `blocked_iff`、`pending_iff`、`agreed_iff`、`fallback_iff` |
| 第 304 条第 1 款 | 进入法定方式判断后，可以分割且不会减损价值时应实物分割。难以分割或会减损价值时应分割折价或者拍卖、变卖取得的价款。 | `inKind_iff`、`proceeds_iff`、`fixedTerm_inKind_iff`、`duringTerm_diminution` |

约定效力、重大理由、共有基础、可分性及减值均由外部认定。可分性按可以分割与难以分割两类已认定事实输入。模型不处理特别规定、另行合意分割、具体变价方式或分配比例。第 303 条末句规定分割造成其他共有人损害时应赔偿，第 304 条第 2 款规定分得物有瑕疵时其他共有人应分担损失。两项后果均未建模，也不作为请求或方式的前提。

## 失票公示催告的公告下限与申报处理

[Lean 模块](../CnLaw/Semantics/Procedural/CivilProcedure/LostBillNotice.lean)适用[《中华人民共和国民事诉讼法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)（2023 年修正，2024 年 1 月 1 日起施行）第 85、229–233 条及[最高法民诉法解释](https://www.court.gov.cn/zixun/xiangqing/353651.html)（2022 年 4 月 10 日起施行的修正版）第 442、446–450 条。解释第 448 条援引当时的第 228 条第二、三款，对应现行第 232 条第二、三款。

| 规范与事实 | 可执行判定及证明 |
|---|---|
| 第 229 条及解释第 442 条。限可背书转让票据被盗、遗失或灭失前的最后合法持票人。其他法定事项留在模型外 | `inScope`、`outside_iff` 同时排除届满过早和申请截止日不晚于届满日的输入 |
| 第 230 条及解释第 447 条。连续日序从公告日次日起算，最早届满日取公告日加 60 和付款日加 15 中较晚者 | `meets_both_iff`、`least_expiry`、`sixty_days_exact_iff`、`payment_controls_iff` 证明必要充分条件、最小性和第 45 日交点 |
| 第 232 条及解释第 448、449 条。申报后应通知出示与查看，异票驳回，同票且有效则裁定终结，申请人或申报人可以起诉 | `assess`、`inspection_and_mismatch`、`valid_claim`、`late_claim_preempts_judgment`、`day71` |
| 第 233 条及解释第 450 条。无人申报或驳回后无其他未决申报，按实际届满日和一个月申请期限处理 | 内部辅助函数 `unopposed`、`no_automatic_judgment`、`request_window`。判决指应作出的下一步，非已作出或公告 |

[最高法票据纠纷规定](https://cicc.court.gov.cn/html/1/218/62/84/12842.html)（2020 年修正）第 25、27、32 条印证主体、超过提示付款期限仍可申请及双下限。假定法院已依法受理和公告，付款日已知。第 85、86 条涉及的休假日、交邮、顺延及日历月由外部核定，输入法院实际届满日及据此计算的申请截止日。演示取第 101 日作截止日，不固定月长。程序是否仍在进行、同日判决与申报先后、申请是否及时有效也须外部核实。逾期未申请且已终结须传入 `ended`。`before_notice`、`closed_cases` 隔离公告前、已终结及已判决情形。第 231 条止付及权利转让效力、票据纠纷规定第 33 条质押贴现例外和第 234 条判后起诉救济不由本判定推导。

## 破产和解的表决与法院认可

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日起施行）第 59 条、第 61 条第一款第七项、第 97 至 99 条。[库内原文](../corpus/enterprise_bankruptcy_law.md) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Compromise.lean)

三名有票者各有 20 万元无担保债权，全部出席，两人同意。另有一人持有 80 万元全额担保债权，保留优先受偿权，出席并反对。该人对和解协议无表决权。两票超过三人的一半，40 万元恰占 60 万元的三分之二，决议通过。若另有一名缺席者持有 1 分无担保债权，同意额便低于门槛（`boundary_result`、`absent_fen_tips_vote`）。

- 第 59、61、97 条。完整清册按债权人合并，一人一行，金额为正整数分。限依法申报、已确定的无财产担保债权，或对债务人特定财产全额担保且未放弃优先受偿权的债权。有效代理计入出席。法院临时确定债权额的例外、部分担保、混合债权及放弃优先权均在范围外。`secured_insert` 证明在任意位置加入此类担保债权人不改变表决。`passes_iff` 和 `total_eq_unsecured` 区分出席人数与全体无担保债权总额。人数恰半失败，金额恰达三分之二时取决于人数，出席金额不足时全票同意也无法通过。
- 第 98、99 条。以已经表决为前提，法院审查结果由外部提供。通过后待裁定时仍待审查，裁定认可则终止和解程序并公告。表决未通过，或通过后未获认可，法院应裁定终止和解程序并宣告债务人破产（`passage_alone`、`recognition_iff`、`bankruptcy_iff`）。模型只核验程序分流，未模拟管理人移交和报告义务。

## 保险未如实告知的解除窗口与退费后果

[《中华人民共和国保险法》第十六条（2015 年 4 月 24 日第三次修正）](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)与[最高人民法院保险法解释（二）第五至八条（2020 年修正）](https://cicc.court.gov.cn/html/1/380/385/12841.html)。限定 2021 年 1 月 1 日起订立、适用上述文本的普通商业保险合同。询问事项须与保险标的或被保险人有关。以下对应 `CnLaw/Semantics/CivilCommercial/Insurance/Disclosure.lean`。

| 依据 | 输入与结论 | 定理 |
|---|---|---|
| 第十六条第一、二、六款及解释第五至七条 | `grounds` 限投保人订约明知、询问范围内故意或重大过失未告知，足以影响是否承保或提高费率。范围与内容有争议由保险人举证。投保单询问表中概括条款须有具体内容。订约时保险人已知，或成立后知道或应知未告知仍收保费，均排除本项解除 | `excluded`、`available_iff` |
| 第三、六款 | `Timing` 自实际知道解除事由起算三十日，自成立起算二年。沿用 `CivilTimeLimits.afterCutoff`，日序差从次日计，外部提供三十日顺延天数、二年法定末日及各末日是否已过截止时刻。恰到截止仍在期内。逾二年或订约已知时本条明定保险事故赔付 | `either_expired`、`day30_31`、`payment` |
| 第四、五、七款及解释第八条 | `assess` 区分解除、未解除直接拒赔及就拒赔与合同存续另行达成一致。先标明第三、六款明定的赔付责任，协议效力另审。有效解除后，故意不赔不退，重大过失须严重影响事故发生才不赔且退费 | `direct_denial`、`keep_iff`、`refund_iff`、`no_serious_impact`、`year_one` |

每次只看同一事项、首次行使或直接拒赔的时点及此前发生的合同责任范围内事故。通知生效等其他要件假定满足。其他解除条件均满足时，重大过失欠缺严重影响只判解除成立。拒赔依据不足不自动决定其他抗辩或退费。不处理年龄误报特别规则、其他解除事由及过渡案件。

## 财产保险赔付后的代位范围与家庭成员例外

[《中华人民共和国保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015 年 4 月 24 日第三次修正并施行）第六十至六十二条。见 `CnLaw/Semantics/CivilCommercial/Insurance/Subrogation.lean`。仅限非海上财险，第三者损害保险标的造成保险事故且负全责，同一损失已确定，无事先放弃、其他抗辩或特别约定。身份、故意和责任须已查明。

- 第六十条第一至三款。以分计，第三者先赔额不得超过损失。尚欠额等于损失减先赔额。保险人可以相应扣减，输入为实赔额，不再扣一次。`claims` 取实赔与尚欠的较小值作为一般代位上限，本人未获赔额为尚欠减实赔，最低为零。实赔超出尚欠仅用于检验上限，不判断超付是否合法。`limits`、`ordinary_partition` 和 `payment_shift` 证明双重上限、无重复及实赔增量的分配。
- 第六十一条第二款。`waiver_iff` 判断被保险人放弃对第三者请求赔偿权的行为是否依本款无效，条件是放弃时已实赔且未经保险人同意。其他情形不推定有效。第一款赔前放弃及第三款妨碍代位的扣减或返还另论。
- 第六十二条。`protected_claims` 和 `intentional_claims` 分别核验家庭成员或组成人员非故意致险的禁令与故意致险的例外。禁令不增加未获赔额。
- [最高法保险法解释（四）](https://cicc.court.gov.cn/html/1/218/62/84/12841.html)（2020 年修正，2021 年 1 月 1 日起施行）第七至十一条用于限定适用范围。以已成立的基础请求权为前提，不处理投保人特别情形、订约前放弃、赔付后第三者再赔与通知到达的先后、协助义务违反及返还。

## 《反垄断法》第 24 条市场支配地位推定（`CnLaw/Semantics/Economic/MarketRegulation/MarketDominance.lean`）

[2022 年修正文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_f0fae9eb3a684fc39e84d89eabfc2caa.html)依[修改决定](https://wb.flk.npc.gov.cn/flfg/PDF/5098a04f5a264b2cbe3084ac3157a3a4.pdf)自 2022 年 8 月 1 日起适用。对应全国库经济法 S041 的 `s_24`、`i_34` 至 `i_36`。

- `assess` 每次只审查指定组合，按输入顺序返回各人结果。同一相关市场、份额准确且无重复由外部核实，等额可属不同主体。未核实、分母为零、分子之和超过分母或人数不在一至三人内时返回 `none`（`invalid_iff`）。
- 第 1 款第 1 至 3 项由 `reaches` 按共同分母交叉相乘，单家、两家、三家门槛依次为 1/2、2/3、3/4，均含等号（`single`、`pair`、`triple`）。第 2 款由 `jointMember` 仅排除不足 1/10 者（`tenth_included`）。两家达标且一人不足一成，另一人必达单家门槛（`pair_survivor`）。三家达标后，即便余下两家合计不足 2/3，也无需重新计算三家门槛（`triple_only`、`examples`）。
- 第 3 款由 `mustNotFind` 表达。对可推定且实际已被推定者，证据证明其不具有支配地位时不得认定。返回假不代表认定成立（`rebuttal_iff`）。

证据评价留给外部。[最高法垄断民事纠纷司法解释](https://www.court.gov.cn/zixun/xiangqing/435721.html)（2024 年 7 月 1 日施行）第 34 条规定，证明经营者间行为不一致且存在实质性竞争，或其整体受到其他经营者有效竞争约束，可反驳共同推定。模型不自动判断上述事实，也不替代本法第 23 条及[《禁止滥用市场支配地位行为规定》](https://ipc.court.gov.cn/zh-cn/news/view-6251.html)第 13 条的多因素认定。

### 民事先予执行的必要性与请求金额上限

[民事诉讼法（2023 年修正，2024 年 1 月 1 日起施行）](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)第 109–111 条与[最高人民法院关于适用《中华人民共和国民事诉讼法》的解释（2022 年修正，2022 年 4 月 10 日起施行）](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)第 169 条共同限定普通民事诉讼中的先予执行。模块 `CnLaw.Semantics.CivilAdvanceExecution` 核验单项、可分的金钱请求，金额用整数分表示。

- **第 109 条、第 110 条第一款及解释第 169 条**　`prerequisites_iff` 要求当事人申请，案件已受理且终审判决尚未作出。追索赡养费、扶养费、抚养费、抚恤金、医疗费用或劳动报酬，或因情况紧急需要先予执行，均须权利义务关系明确，不先予执行将严重影响申请人的生活或者生产经营，且被申请人有履行能力。其他请求须满足紧急事由（`other_requires_emergency`）。解释第 170 条所涉紧急情形、严重影响、履行能力与急需额分别由外部认定。
- **第 110 条第二款**　法院可责令担保。已有申请且责令后未提供才触发本模型的缺保驳回（`reject_iff`）。未责令和已按令提供均通过担保条件。`unavailable_iff` 刻画其余不能给付的情形，包括请求额或急需额为零。
- **解释第 169 条**　`permits_iff`、`ceiling_iff` 和 `ceiling_is_greatest` 证明，在同一请求范围内且其他条件齐备时，可选正金额同时受诉讼请求额和生活、生产经营急需额约束。两者较小值为可选上限，法院仍有裁量权。医疗费请求 8 万元、急需 3 万元，最多可裁定 3 万元，多 1 分即越界。请求改为 2 万元时上限随之降至 2 万元（`medical_boundary`）。被申请人无履行能力时任何正金额均不可选（`no_capacity`）。
- **第 111 条**　对同一先予执行裁定，假定不服裁定的当事人已满足复议程序要求，首次申请用尽该当事人的一次机会。申请复议本身不停止执行，也不改变裁定金额，其他影响执行的事由另论（`review_none_iff`、`review_once_no_stay`）。

本项为规则核验。非金钱措施、劳动仲裁、申请人败诉后的财产损失赔偿，以及解释第 171–172 条涉及的复议期限、审查结果与利害关系人程序均在模型之外。

## 《刑法》第七十六、七十七条缓刑撤销后果 (`CnLaw/Semantics/Criminal/Sentencing/Probation.lean`)

依据[《中华人民共和国刑法》2023 年 12 月 29 日修正本](https://czt.ln.gov.cn/czt/attachDir/2026/05/2026050715041524122.pdf)（2024 年 3 月 1 日起施行，第 10–12 页）第七十六条、第七十七条。这里只核验规则，不认定立法缺陷。

假定缓刑有效，事实已经核实。以同一个考验末日为例，`assess` 对每次输入只处理一个事件。

| 事实 | 法律后果 | 全称定理 |
| --- | --- | --- |
| 末日犯新罪，期满后才发现 | 撤销缓刑，对新罪判决，前后罪依第六十九条并罚 | `new_iff`、`late_discovery` |
| 末日发现原判宣告以前另有罪尚未判决 | 撤销缓刑，对漏罪判决，同样并罚 | `omitted_iff`、`last_discovery` |
| 末日仅违反判决中的有效禁止令，情节严重 | 撤销缓刑，执行原判刑罚 | `original_iff`、`last_prohibition` |
| 仅有期内非严重违规，无其他撤销事由 | 期内依法实行社区矫正，考验期满原判刑罚不再执行并公开宣告 | `minor_like_clear` |

### 输入与证明边界

- 第七十三条第三款以判决确定日为起点。调用方提供已核定的起点和最后一个期内时点，两端均计入。自然数表示有先后顺序的时点，同日先后须能区分。漏罪的行为须严格早于判决宣告，发现时仍未判决。期满后才发现的旧罪、宣告与确定之间的行为等返回 `outsideScope`，留待另行判断。期外违规见 `breach_outside_iff`。
- `expired` 表示评估时考验期是否已满。仅在记录完整、没有其他撤销事由时使用清白记录或非严重违规分支。期满不影响对已核实期内新罪的回溯判断。第七十二条第三款规定的附加刑仍须执行。
- 第七十七条第二款涵盖违反法律、行政法规、国务院有关部门关于缓刑的监督管理规定或判决禁止令。严重性由外部依法核定，须考虑[最高人民法院刑诉法解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（2021 年 3 月 1 日施行）第五百四十二、五百四十三条的程序与具体撤销情形。不得将反复违规拆成孤立的轻微事件。模型不处理竞合、撤销程序或其他处罚。
- `crime_consequence` 排除合格犯罪事件仅恢复原判的路径。`combinedPlan` 只在判罪后将两份单罪刑罚交给既有第六十九条模型。`plan_available_iff` 证明对犯罪输入，生成方案恰需时点与未判条件适用且两份输入均通过该模型检查。不能生成方案不改变撤销义务，也不代替法院裁量。

---

## 行政复议普通程序听证（`CnLaw/Semantics/Administrative/Reconsideration/Hearing.lean`）

[《中华人民共和国行政复议法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)（2023 年 9 月 1 日修订，2024 年 1 月 1 日施行，全国法骨架 S036）与[司法部《行政复议普通程序听证办法》](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qsfj/fdzdgknr/zcwj/art/2024/art_7b2a9c45b63049f7bb74262274cc147c.html)（司规〔2024〕1号，2024 年 4 月 3 日印发，第 20 条规定自发布之日起施行）分层核验。仅讨论普通程序，不判断程序选择或案件实体结果，不登记漏洞。

| 依据 | 可执行判定和证明 |
|---|---|
| 法第 50 条第 1、2 款，办法第 2、3 条 | `mandatory_iff` 按重大、疑难、复杂任一成立优先处理，分类由外部依办法列举及兜底情形认定。`discretionary_iff` 按法律的“或者”处理机构认为必要与申请人请求，办法第 3 条第 2 款另述申请后机构认为必要的情形。`noGround_iff` 仅表示本条未给出启动依据。 |
| 法第 50 条第 3 款、第 51 条第 1 款、第 88 条，办法第 4、7 条 | `preparation_iff`、`shortfall`、`major_boundary` 核对一名主持人、至少两名听证员（前两类均为行政复议人员）、一名记录员。凡组织听证，均须提前至少五个工作日书面通知各当事人时间、地点、拟听证事项。重大案件配齐 1/2/1 且提前五个工作日完整通知通过，减为一名听证员或四个工作日均不通过。 |
| 法第 51 条第 2 款，办法第 6、13、15 条 | 对已组织且已通知申请人的听证，`absence_effects` 和 `refusal_preserves_mandate` 区分申请人无正当理由拒不参加时的听证权视为放弃与机构进行缺席听证。原启动义务不变。单纯缺席不推定拒绝。有正当理由不能及时到场时可中止听证，另有未经许可且无正当理由中途退出规则，均不在此判定内。 |
| 法第 51 条第 3 款，办法第 5 条 | `personal_attendance`、`substitution_iff` 核验被申请人负责人应参加，确实不能参加须说明理由并委托相应工作人员参加。办法另要求听证开始前提交授权委托书。 |

工作日提前量由外部核定，排除法定休假日。第 88 条第 1 款补充适用的期间与送达规则、人员身份去重、回避、变更通知及实际笔录制作留给个案审查。

## 职务作品归属与交付后的许可限制

[著作权法](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html)第十一条第三款、第十八条（2020 年修正，2021 年 6 月 1 日起施行）与[实施条例](https://ipr.mofcom.gov.cn/law/detail.shtml?id=1999)第十一、十二条（2013 年修订，3 月 1 日起施行）。条例第十一条所引旧法第十六条依[修改决定第十二项](https://www.ncac.gov.cn/xxfb/ywxx/202011/t20201112_47358.html)改为第十八条。

[EmploymentWork.lean](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/EmploymentWork.lean) 只处理已查明的事实。

- `outside_iff` 限定自然人为履行在法人或非法人组织中的职责而创作。单位主持、代表单位意志创作且由单位承担责任时，单位视为作者，排除在外。
- `split_iff` 证明三类情形任一成立，作者享有署名权，其他著作权归单位。第一类须同时满足工程设计图、产品设计图、地图、示意图、计算机软件等作品类型，主要利用单位为创作专门提供的资金、设备或者资料，且由单位承担责任。第二类为报社、期刊社、通讯社、广播电台、电视台工作人员的职务作品。第三类由法律、行政法规规定或合同约定著作权归单位。奖励由单位酌定。类型中“等”的涵盖范围及其他特别规定的适用由外部核定。
- `ordinary_iff`、`nonordinary` 区分普通职务作品与其余输入。普通作品著作权归作者，单位在业务范围内有优先使用权。模型只审查作者许可第三人的行为，与单位使用方式是否相同须另行查明。
- `restriction_iff`、`sharing_iff`、`no_bar_iff` 分别刻画未经同意的限制、经同意所得报酬按约定比例分配和本项不限制。模型不推定分配比例。`delivery_to_expiry`、`rights_invariant` 核验交付、届满和归属不变。输入为交付后已届满的整月数，0 含交付时，24 表示两年期间已过。末日及截止时点由外部核定，不用自然月编号相减。

## 自动化营销选择与重大决定的拒绝对象

[《中华人民共和国个人信息保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f374e8245320413181742e6d1baf4366.html)（2021 年 8 月 20 日通过，11 月 1 日施行）第 24 条第 2、3 款。模块 `CnLaw.Semantics.AutomatedDecision` 的 `source_locations` 通过位置无关的 `items` 检索核对全国库 `Economic.S064` 中第 24 条第 2、3 款的款位与现行效力。

假定已按第 3、72 条确认本法适用，排除自然人个人或家庭事务，并另行处理政府统计、档案管理的特别规定。是否符合第 73 条第 1 款第 2 项的自动化决策定义、拒绝是否便捷、对个人权益的影响是否重大均由外部认定。每个 `Outreach` 只检查一次活动，独立渠道分别检查。

| 检查 | 规则与证明 |
|---|---|
| 第 2 款 `choice` | 向个人进行自动化信息推送或商业营销，任一触发。同时提供不针对其个人特征的选项、提供便捷拒绝方式，至少一项满足即通过。两项均缺才不通过。未触发单列。见 `met_iff`、`missing_iff`、`outside_iff`。 |
| 第 3 款 `rights` | 通过自动化决策作出重大影响决定，两项权利同时产生。个人可以要求说明，也可以拒绝处理者仅通过自动化决策作决定。混合方式若仍属自动化决策，说明请求权仍在，但该次决定不属于纯自动方式。见 `rights_iff`、`major_decision_modes`。 |
| 两款并行 `assess` | `choice_independent`、`rights_independent` 证明两组事实互不替代。`repair_preserves_rights` 证明缺失时补上任一方式均使选择检查通过，决定侧结果不变。 |

第 1 款的透明度、公平公正和不得实行不合理差别待遇等要求另行审查。[《个人信息保护合规审计管理办法》](https://www.cac.gov.cn/2025-02/14/c_1741233507681519.htm)（2025 年 5 月 1 日施行）附件第九部分第（四）、（五）项分别检查重大决定的拒绝与说明保障、推送营销选择。网络平台服务提供者自动推送还须另查[《网络数据安全管理条例》](https://cqca.miit.gov.cn/zwgk/zcwj/flfg/art/2026/art_9d4083d322864ee4a9640ab21b20edb8.html)（2025 年 1 月 1 日施行）第 42 条的关闭个性化推荐、拒收推送和删除标签等要求。

---

## 多领基本养老金的退回与抵扣

《社会保险经办条例》第 46 条自 2023 年 12 月 1 日起施行。个人多享受社会保险待遇，由经办机构责令退回。难以一次性退回时，条文规定可签订还款协议分期退回，或从后续待遇、个人账户余额中抵扣。语料收录第 46 条全条，定位为第 1 款 `[1]`。同条例第 55 条另行规定骗取社会保险基金支出的责任。上海经办公告明确在相关款项结算时抵扣未退回部分，可作为实务参照。[国务院令第 765 号](https://app.www.gov.cn/govdata/gov/202309/01/506777/article.html) · [国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693) · [锁定语料](../corpus/social_insurance_administration_article_46.md) · [上海经办公告](https://rsj.sh.gov.cn/tsbjhzsgg_17345/20260928/a4cf7a3fc1bf440fafe20f07ed27bef1.html)

| 条款与核验范围 | 模型与定理 |
|---|---|
| 第 46 条第 1 款，锁定条号及款位 | `source_article` |
| 账本绑定债务标识，按整数分逐笔核算同一笔债务。余额与已入账金额之和恒等于核定多领额，两种渠道共用交易标识，每个标识最多入账一次。 | `reconcile`、`reconcile_accounting` |
| 核定债务、完整流水或单笔关键事实缺失则待核。错配债务、重复标识、零金额及超额流水拦截入账。余额为零后拦截任何入账，差一分即超额。 | `missing_facts_pending`、`incomplete_entry_pending`、`post_rejected_iff`、`post_balance_boundary`、`zero_balance_blocks_post` |
| 核定 4,800 元，先退回 1,800 元，余额 3,000 元。再报 3,500 元全额抵扣则拦截，恰抵扣 3,000 元则清零。重复报送首笔交易也拦截。 | `updated_balance_examples` |

经办方提供按发生顺序排列的完整流水，为同一笔资金变动分配统一且稳定的交易标识，并预先核定债务归属、渠道和金额。模型校验账务守恒，抵扣来源的合法性、每期抵扣比例或金额、还款协议效力和骗领认定由模型外核实。余额是账务上限，具体抵扣额还取决于适用规则及已核定的事实。本专题核验现行规则的账务边界。[Lean 模型](../CnLaw/Semantics/Social/Pension/OverpaymentRecovery.lean) · [认领 #462](https://github.com/lean-cn-law/lean-cn-law/issues/462)

## 个人养老金年度缴费扣除与领取单独计税

财政部、税务总局公告 2024 年第 21 号于 2024 年 12 月 12 日成文。第一部分规定税惠政策自 2024 年 1 月 1 日起在全国实施。个人养老金制度自 2024 年 12 月 15 日起全面实施，第六部分另规定 36 个先行城市（地区）自公告发布之日起统一按该公告执行。语料锁定原文“一、”全文，其税惠起算日单独登记。骨架按原序号索引至 `sec_1` 下的 `[1]`。个案的时际适用由调用方先核实。[官方公告](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5237110/content.html) · [财政部文告](https://www.mof.gov.cn/gkml/caizhengwengao/wg2024/wg202412/202503/P020250325406179296724.pdf#page=7) · [人社部发〔2024〕87 号](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5236500/content.html) · [锁定语料](../corpus/personal_pension_tax_notice.md#L9)

| 对应条文 | 输入与结果 | 定理 |
|---|---|---|
| 第一部分缴费环节，第二部分扣除凭证 | 输入经核实的扣除所得类别（综合所得或经营所得），以及本人个人养老金资金账户同一纳税年度有凭证支持的实缴总额。可扣除额为实缴总额与 12,000 元的较小值。任一事实缺失时待核。 | `contribution_pending_iff`、`contribution_at_or_below_limit`、`contribution_at_or_above_limit`、`contribution_boundaries` |
| 第一部分领取环节 | 输入已核准领取的金额，单独计税 3%，对综合所得的计入额为零。未提供经核实的金额时待核。原文另将所缴税款归入工资、薪金所得项目。 | `withdrawal_pending_iff`、`withdrawal_separate`、`withdrawal_zero_and_one_fen` |

工资薪金纳税人当年实缴 8,000 元，可扣除 8,000 元。已核准领取 10,000 元，单独计税 300 元，计入综合所得 0 元。两次核验分别提交各自的事实。任一环节待核时，另一环节仍可独立计算。算例由 `acceptance_example` 核对。缴费及领取金额使用整数分，领取税额保留至百分之一分以精确表达 3%，结算取整、凭证及申报流程、投资环节和领取资格或时间均在本模型范围之外。[模型与定理](../CnLaw/Semantics/Economic/Taxation/PersonalPensionTax.lean) · [认领 #463](https://github.com/lean-cn-law/lean-cn-law/issues/463)

## 劳动保障监察条例第 20 条 · 两年查处期限

国务院令第 423 号于 2004 年 11 月 1 日公布，2004 年 12 月 1 日施行。节录第 20 条两款，逐字比对北京市政府所载国务院令、市场监管总局文本和国家行政法规库，正文指纹以北京市政府页面为准。[语料](../corpus/labor_inspection_regulation_article_20.md) · [市场监管总局](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_88c06f0e9d2e4653b74ebd1409854ecd.html) · [国家行政法规库](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=128)

| 条款 | 建模符号 | 核验 |
|---|---|---|
| 第 2 款 | `startDates` | `oneOff_start`、`continuing_start`、`unresolved_start`。一次性行为取发生日，已认定存在连续或继续状态的行为取终了日。状态或终了日未查明、日期自相矛盾时返回待核。 |
| 第 1 款 | `lastDay`、`assess` | `barred_iff`、`notBarred_on_lastDay`。期限届满且三个渠道均已核实无及时事件时才阻却。行政部门发现、举报、投诉任一渠道的及时事件均可排除阻却，持续期间已有的相关事件也计入。 |

模型以已确认第 20 条适用并采用公历基准末日为前提。末日为两周年对应日，计入当日，无对应日期时取月末。特别的末日规则可能改变结果时，应按适用规则复核。连续或继续状态及三个渠道的事实须由个案查明。届满后仍缺少足以判定阻却的事实返回待核。已知存在及时事件即可排除阻却，已知的逾期事件只有在核实为该渠道首次事件时才足以排除更早事件。第 20 条期限判断与劳动仲裁时效、投诉的其他受理条件及实体处理分别适用。人社部《关于实施〈劳动保障监察条例〉若干规定》（2022 年修订）第 18 条第 1 款第 1 项另设投诉受理的两年条件。例如，行政部门在期限内已经发现违法行为时，第 20 条不阻却查处，但后来才提出的投诉能否受理仍须单独审查。[人社部规章](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020230918620876273277.pdf)

2022 年 1 月发生，2025 年 1 月首次投诉。一次性行为且此前未被发现或举报时受阻却，经认定持续至 2024 年 12 月时不受该期限阻却。[Lean 模块](../CnLaw/Semantics/Social/LaborInspection/Period.lean)

## 北京 2025 年退休人员基本养老金调整第二部分第（三）项

北京市人力资源和社会保障局、北京市财政局[京人社养发〔2025〕6号](https://rsj.beijing.gov.cn/xxgk/2024zcwj/202507/t20250728_4160549.html)为地方行政规范性文件，2025 年 7 月 25 日成文，7 月 28 日发布，自 1 月 1 日起调整，仅核验 2025 年度方案。[《社会保险法》第十八条](../corpus/social_insurance_law.md)确立正常调整机制。[人社部发〔2025〕38号](https://app.www.gov.cn/govdata/gov/202507/10/532540/article.html)第三、五部分规定调整办法，要求各地制定具体方案并按两部备案同意的方案执行。分档金额由北京方案规定。在京中央和国家机关及所属事业单位另按两部方案办理。

[通知正文](../corpus/beijing_pension_adjustment_2025.md)按无条号路径 [2, 3] 定位，含补足续段。适用资格须按第一、四部分事先核定，包括北京职工基本养老保险参保范围、2024 年 12 月 31 日前退休手续及特殊情形。模型只接收调整前月基本养老金（整数分），不叠加第（一）、（二）项或其他增额。

| 规则 | `CnLaw.Semantics.BeijingPensionAdjustment2025` |
|---|---|
| 原额不超过 7,118 元加 18 元，超过则加 3 元 | `beforeTopUp`、`lower_band` |
| 高档增加后不足 7,136 元才补足。原额从 7,118.01 元到 7,132.99 元实际获补 | `adjusted`、`top_up_iff` |
| 原额在 7,118 至 7,133 元之间（含两端）恰得 7,136 元，之后按原额加 3 元。原额加本项后全域单调不减 | `plateau_iff`、`upper_tail`、`adjusted_mono`、`examples` |

## 大龄领金人员的养老保险费分担

[人社部发〔2024〕76号](https://app.www.gov.cn/govdata/gov/202411/06/521356/article.html)（2024 年 10 月 26 日） · [语料](../corpus/older_unemployed_pension_notice.md) · [Lean 模块](../CnLaw/Semantics/Social/Pension/OlderUnemployedPension.lean)

| 依据 | 核验口径 | 定理 |
|---|---|---|
| 第一、五部分 | 正在领金，含期满仍未就业而依法续发。未到法定退休年龄且剩余完整月数小于 12。到龄或出现法定停领事由即停止享受。 | `extension_parity`、`too_early`、`cessation` |
| 第二部分 | 在领金地以个人身份参加企业职工基本养老保险并缴费。基金承担当地灵活就业人员最低缴费标准，个人承担实缴减该标准的非负差额，按分计算。 | `split_iff`、`conserved`、`at_or_above_minimum`、`zero_payment` |
| 文末执行期（骨架定位 6[3]） | 2025 年 1 月 1 日至 2039 年 12 月 31 日，含首尾日。按缴费所属年判断。 | `outside_window` |

`assess` 接收完整的 `Facts`，任何关键事实缺失时传入 `none`。确认未缴费排除。其余条件满足但最低标准为零或正实缴低于最低标准时待核，这是凭证校验假设（`pending_iff`、`excluded_iff`）。未到龄且不足一个整月与已到龄分开。退休时间、领金及停领事实、属地标准由外部核定。模型不推断续发资格或经办审核结果。

## 在华就业外国人的社会保险登记（`CnLaw/Semantics/Social/SocialInsurance/ForeignWorkerRegistration.lean`）

[《在中国境内就业的外国人参加社会保险暂行办法》正文](../corpus/foreign_worker_insurance.md)（第 54 号令修订，2024 年 12 月 23 日起施行）。收录第 1 至 12 条，不含号码编制附件。[人社部原文](https://www.mohrss.gov.cn/xxgk2020/gzk/gz/202112/P020241230654943443262.pdf)

| 条款与核定事实 | 登记规则 | Lean 定理 |
|---|---|---|
| 第 3 条第 1 款、第 4 条第 1 款，境内依法注册或登记的组织依法招用 | 由用人单位办理 | `domestic_hire` |
| 第 3 条第 2 款、第 4 条第 2 款，与境外雇主订立雇用合同后派遣至境内注册或登记的分支机构、代表机构工作 | 由该境内工作单位办理，适用同一期限 | `dispatch`、`representative_office_boundary` |
| 第 4 条第 1、2 款，自办理就业证件之日起 30 日内 | 同日记 0，核定第 30 日仍及时，第 31 日起超期 | `same_day`、`timely_iff`、`late_iff`、`deadline` |
| 第 2、9 条，人员范围及双边、多边协议 | 用工事实或协议效果未核定则待核。核实本项登记豁免后无须比较日期 | `pending_iff`、`exemption` |

`assess` 按第 3 条所列职工基本养老、职工基本医疗、工伤、失业、生育保险中所审的一项登记义务判断。仅对符合第 2 条者填写已核实的用工模式。缔约国国籍或部分险种免缴不足以推定登记豁免。普通规则下，办理就业证件或实际登记日序未核定时待核。日序由外部核定，不推算起算日、节假日顺延或永久居留情形的替代起点。未覆盖第 4 条第 3 款机构通报与查询、缴费分担及法律责任。

## 骗取社会保险基金支出的退回、罚款与服务协议

[《社会保险经办条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)（国务院令第765号，2023年12月1日起施行）第55条 → [SocialInsuranceFundFraud](../CnLaw/Semantics/Social/SocialInsurance/FundFraud.lean)。按第60、61条区分经办机构和签订服务协议并提供服务的机构。输入须已确定主体类别。未认定以欺诈、伪造证明材料或者其他手段骗取基金支出，或金额为零时，模型不计算后果（`no_result_iff`）。对已认定的正额，人社、医保行政部门按职责责令退回并处罚款。以骗取金额为退回本金，按分计算2至5倍罚款，含两端（`fine_iff`、`fine_boundaries`）。

`service_routes`、`suspension_iff` 区分定点医药机构（责令暂停相关责任部门涉及基金使用的社会保险服务6个月至1年，按整月核验，直至经办机构解除协议）、其他社会保险服务机构（经办机构解除协议）和非服务机构（不进入上述两项）。对已认定案件逐人核验，负有责任的领导人员和直接责任人员有执业资格的，由有关主管部门依法吊销（`revocation_iff`）。

[《社会保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)（2018年修正）第87条对服务机构规定解除协议。模型只展示条例分流，不推断定点机构可免除解约，不处理与《医疗保障基金使用监督管理条例》第40条的竞合。第88条骗取待遇、经办条例第46条个人多享受待遇和第59条其他责任另行判断。罚款为通常幅度，未裁断《行政处罚法》第29、32、33条的重复罚款限制、从轻、减轻或不罚。

## 深圳病伤假期工资的两项下限

[《深圳市员工工资支付条例》](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)第四次修正于 2025 年 10 月 30 日通过，12 月 4 日获批，12 月 5 日公布施行。公报网页日期为 2026 年 1 月 26 日。以下只核算该版本第 23 条的下限。

| 条文 | ShenzhenSickPay 的输入与边界 |
|---|---|
| 第 2 条、第 23、24 条 | 由外部核定深圳适用主体和劳动关系，排除公务员、参公人员等。仅处理患病或非因工负伤停工医疗且在国家规定医疗期内的情形。因工负伤另循工伤保险规定。 |
| 第 4、35、36 条 | 同周期输入本人正常工作时间工资 N 和适用的本市最低工资标准 M，单位为分。N 不含加班工资、特殊工作条件补助等。约定基数低于 M 或 M 为零时留待核实。 |
| 第 23 条 | `assess` 的 `none` 表示超出范围或输入待核，并不认定待遇为零。`meets_iff` 证明任意整数分支付额 P 达到计算下限，当且仅当 100P ≥ 60N 且 100P ≥ 80M。`one_fen_short` 证明少一分必违反至少一项。 |

当 3N = 4M 时两项相等。假设 N 为 3000 元、M 为 2500 元，1800 元与 2000 元取高，结果为 2000 元。模型不计算医疗期长度或折日金额。[《广东省工资支付条例》第 24 条](https://hrss.sz.gov.cn/xxgk/zcfgjjd/zcfg/ldgx/content/post_1999223.html)还涉及劳动合同、集体合同约定或国家有关规定及当地最低工资的 80% 下限，实际应付额可能更高。

## 医保基金支付范围外医药服务的同意与例外（`CnLaw/Semantics/Social/MedicalInsurance/FundConsent.lean`）

[《医疗保障基金使用监督管理条例》](https://jdjc.mof.gov.cn/fgzd/202206/t20220614_3817705.htm)（国务院令第735号，2021年5月1日起施行）第15条第2款、第39条第（六）项。[实施细则](https://www.nhsa.gov.cn/art/2026/2/13/art_173_19681.html)（2026年4月1日起施行）第8条要求定点医药机构落实条例第14至16条。

对适用该版本且事实已查明的服务，`requiresConsent` 判断定点医药机构拟提供范围外服务时的同意要求。急诊、抢救或其他经认定的特殊情形均例外。`itemSix_iff` 还要求已实际提供服务且提供时未获参保人员、其近亲属或监护人中任何一方的有效同意。同意效力和支付范围由外部认定，不能仅凭目录标签判断。

普通门诊已提供800元（80,000分）范围外服务，无同意且无特殊情形，命中该项。改为抢救则不命中，金额变化不影响判定。即使适用例外或已获同意，基金支付仍须符合规定范围（`paymentOutsideScope_iff`）。模型不判断其他医疗告知同意义务，也不由命中该项推定拒不改正或罚款。

## 医保代购的双方身份证明

[《医疗保障基金使用监督管理条例》](https://jdjc.mof.gov.cn/fgzd/202206/t20220614_3817705.htm)（国务院令第735号，2021年1月15日公布，2021年5月1日起施行）第十七条第一、二款。模型 `CnLaw.Semantics.MedicalProxyPurchase` 限于该版本适用期间的参保人购药，不处理就医或索取单据的权利。

| 位置 | 核验范围 | 定理 |
|---|---|---|
| 第一款首句、第二款首句 | 分别核实持本人医疗保障凭证、主动出示接受查验和妥善保管。代购材料不代替凭证核验。 | `credentialDuties_iff` |
| 第二款末句 | 已核实因特殊原因需要委托他人代购时，区分双方齐备、仅缺受托人、仅缺委托人和双方均缺。仅有参保人证明时，补交受托女儿证明即齐备。 | `complete_iff`、`missing_iff`、`supply_agent` |
| 第一、二款的适用边界 | 本人购药不查代购材料。购药身份或特殊原因委托需要未获确认时转待核。冒名是外部认定的事实，双方材料不能改变该认定。 | `scope_iff` |

对照[《零售药店医疗保障定点管理暂行办法》](https://www.nhsa.gov.cn/art/2021/1/8/art_173_10988.html)（国家医保局令第3号，2021年2月1日起施行）第二十一条，定点零售药店的特殊代购须出示双方身份证。条例用语为“身份证明”，模型按各方是否已提供适用的证明输入，不把药店的证件形式推广到所有场景。[《医疗保障基金使用监督管理条例实施细则》](https://www.nhsa.gov.cn/art/2026/2/13/art_173_19681.html)（国家医保局令第7号，2026年4月1日起施行）第二十五、二十六条涉及定点医药机构及其工作人员诱导、协助冒名或虚假就医购药，未规定亲属代购免交证明。本项为规则核验，不推断交易整体合法性、基金支付或处罚。

## 事业单位聘用合同的一般期限与试用期

[《事业单位人事管理条例》第12、13条](https://xzfg.moj.gov.cn/front/law/detail?LawID=414)（国务院令第652号，2014年4月25日公布，2014年7月1日起施行） · [原文节录](../corpus/public_institution_personnel.md) · [Lean 模型](../CnLaw/Semantics/Administrative/PublicInstitutionPersonnel/Probation.lean)

`InstitutionProbation.assess` 限于已确认适用本版条例的事业单位聘用合同。初次就业须另行查明，不能只看是否首次进入该单位。期限按约定整月数输入，不折算天数，不对零头取整。零月返回 `none`，表示输入不合模型要求。

| 合同期限 | 就业情况 | 第12、13条给出的结果 |
|---|---|---|
| 1 至 35 个月 | 任一 | 低于第12条的一般期限，需另核具体依据，不判合同无效 |
| 至少 36 个月 | 非初次就业 | 达到一般期限，仅凭第13条不能确定试用期 |
| 至少 36 个月 | 初次就业 | 达到一般期限，第13条确定试用期为 12 个月 |

`probation_iff` 同时核验触发条件和唯一月数，`crossing_iff` 核验初次就业时从 35 到 36 个月的边界。前两行均不推出试用期为零。其他依据的适用需另核，参见[《劳动合同法》第96条](../corpus/labor_contract_law.md#L485)的衔接规定。

## 工程建设领域农民工工资保证金的差异化存储

《保障农民工工资支付条例》第 32 条授权制定具体办法。[《工程建设领域农民工工资保证金规定》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202204/t20220417_2679306.html)（人社部发〔2021〕65号，2021 年 8 月 17 日印发，11 月 1 日起施行）第 12、13 条对应 `CnLaw/Semantics/Social/WagePayment/Guarantee.lean`。以下均为规则核验。

| 已核定的事实 | 第 12 条的相对幅度 | 假设基准 2% |
|---|---|---|
| 第 1 款，存储或提交银行保函后，在保证金管理地区承建工程连续满 2 年无欠薪 | 新增工程应降低至少 50% | 最高 1% |
| 在上一行基础上满 3 年，且按要求落实用工实名制管理和农民工工资专用账户制度 | 新增工程可免存，未免仍应降比 | 可免存，未免最高 1% |
| 第 2 款，存储或提交银行保函前 2 年内在该管理地区承建工程发生工资拖欠 | 应提高至少 50% | 最低 3% |
| 因拖欠农民工工资被纳入严重失信主体名单 | 增幅至少 100% | 最低 4% |

`relief` 与 `increase` 分别审查两款。列名事由单独输入，不从欠薪推定，也不另加前句的地域和期限。两项增幅同时适用时，较强下限已满足较弱下限。跨款竞合、事实认定与具体日期计算留给适用机关。`none` 仅表示该款未触发幅度限制。`meets` 对已通分的正比例交叉相乘，零值不通过，免存单独表示。`sharp_limits` 证明任意正基准下三个临界点及相邻越界值。

- 第 2、5、27、29 条限定输入。施工总承包单位包括直接承包建设单位发包工程的专业承包企业。管理地区按实际管理层级认定。施行后新开工及尚未存储的在建工程适用新规，施行前按原政策办理的保证金或保函继续有效，其日常管理、动用和返还沿用原规定。其他领域工程及工程担保公司保函、工程保证保险的参照适用另核。
- 第 11 条另有原则比例 1% 至 3%、高合同额项目可设存储上限、同区多在建工程下浮不得低于 0.5% 及小额工程可免存等规则。小额条件为合同额低于 300 万元（门槛可按规定调整）且总包签约前一年内承建工程无欠薪。模型不合并这些规则。第 13 条由省级人社部门商同级行业工程建设主管部门确定具体比例及浮动办法，报人社部备案，定期动态调整比例并主动公布。表中数字仅检验相对幅度。

## 社会保险经办中每份证明的依据

[《社会保险经办条例》第31条](../corpus/social_insurance_administration_article_31.md)（国务院令第765号，2023年12月1日起施行）适用于用人单位或个人办理社会保险事务时，社会保险经办机构要求其提供证明材料的场景。依[条例第2、60、61、63条](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=1693)先核实事项、主体和时点。签约服务机构不因签约就成为经办机构。主动提交的材料不进入清单，身份证件排除在本条的依据核验之外。

原文为“应当有法律、法规和国务院决定依据”。参照[《优化营商环境条例》第44条第1款](https://xzfg.moj.gov.cn/front/law/detail?LawID=447)（2020年1月1日起施行）对证明事项使用的“或者”，将“和”理解为列举依据种类。每一项有一类适用依据即可。法规包括行政法规、地方性法规等，规章和窗口内部清单自身均不能替代列举依据。法源性质、效力、地域和对这项要求的具体授权由外部核实。

[模型](../CnLaw/Semantics/Social/SocialInsurance/Proof.lean)按要求记录来源。已有适用依据即通过本项检查。没有合格来源时，核查未完成则待查，已完成才标记缺乏依据。空来源表也按此处理。空申请清单无标记，合并清单保留顺序和重名记录。例见条例第20条第2款，因特殊情况个人申请手工报销时，甲为该款列明的诊断证明，乙假设仅见于窗口清单且已排除其他依据，只标记乙。

有依据仍须另核能否索要。适用《优化营商环境条例》第44条时，还须按第2、3款核查设定的必要性及替代途径，并检查公布的证明事项清单，清单外不得索要。[《国务院关于在线政务服务的若干规定》第7条](https://xzfg.moj.gov.cn/front/law/detail?LawID=445)（2019年4月26日起施行）禁止在线办理时另行索取通过数据共享能够获得的信息。本模型不判断能否重复索取、待遇资格或法律责任。

## 社保欠费的担保与法院执行申请

[《中华人民共和国社会保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html)（2018 年 12 月 29 日修正施行）第 63 条第 2、3 款对应 `CnLaw.Semantics.SocialInsuranceArrears`。模型限于第 1 款责令期限已过的用人单位。按同一时点、同一笔费款以分计，应缴额依第 60 条排除依法减免和缓缴未到期的部分，已缴含已实际划拨入账的金额。

- 第 2 款后句。账户余额严格少于尚应缴费额时，征收机构可以要求担保、签订延期缴费协议。`security_iff` 等价地比较已缴额加余额与应缴额。余额门槛本身不决定是否重复要求担保。
- 第 3 款。`court_iff` 核验未足额且确认未提供担保。该款未另列余额不足。征收机构可以申请人民法院扣押、查封、拍卖价值与应缴费额相当的财产，以拍卖所得抵缴。申请还需另核适用程序，包括[《行政强制法》第 53、54 条](https://www.samr.gov.cn/fgs/zcfg/art/2023/art_3dacc237ebea4f4083529f4b20141266.html)适用时的期限与催告。模型不推断法院准予执行。

`balance_boundary` 核验差一分、相等及超额。缴足后两项均不成立。仍欠费时，余额或担保事实不明只令对应判断返回 `none`。担保效力由外部核实。依[人社部令第 13 号第 21、22 条](https://www.mct.gov.cn/preview/whhlyqyzcxxfw/zhgl/202105/t20210513_924442.html)，应区分不可抗力获批缓缴与担保缓缴，不能仅凭担保推出已签协议或免收滞纳金。人社部令第 20 号已于 2021 年 12 月 22 日由[第 46 号令](https://chinajob.mohrss.gov.cn/h5/c/2022-01-30/340877.shtml)废止。
---

## 《民法典》违约损失赔偿可预见性上限（`CnLaw/Semantics/CivilCommercial/Contracts/UnforeseeableDamagesCap.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 584 条，第 513 行）。本专题为现行规则正面实现核验（21 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 584 条：损失赔偿额以实际损失（含可得利益）为基数、以订约时可预见损失为上限，取低 | `foreseeabilityStandard`, `awardAmountFen`, `foreseeableCappedDamages` | `art584_award_amount_eq_min`, `art584_cap_iff`, `art584_cap_cliff_concrete`, `art584_boundary_identity` |
| 第 584 条：可预见额度未认定（`none`）不推定，综合入口 `none` 当且仅当上限未认定 | `foreseeableCappedDamages`, `damagesAwardFen` | `art584_cap_none_no_award`, `art584_total_award_none_iff_cap_none`, `art584_total_award_none_concrete` |
| 第 584 条：赔偿额恒不越实际损失与可预见额度（守恒/一致性） | `awardAmountFen` | `art584_award_le_actual`, `art584_award_le_foreseeable`, `art584_award_monotone_in_actual`, `art584_award_monotone_in_cap` |
| 第 584 条：“包括合同履行后可以获得的利益”——可得利益计入赔偿基数，未确定不静默填补 | `BreachLoss`, `lossBaseFen` | `art584_lost_profit_included`, `art584_lost_profit_none_base_direct`, `art584_lost_profit_raises_base`, `art584_base_includes_direct` |
| 第 584 条：“预见到或者应当预见到”的可预见性标准之析取 | `foreseeabilityStandard` | `art584_foreseeability_standard_iff`, `art584_foreseeability_standard_concrete` |
| 第 584 条：综合赔偿额恒不越损失基数与可预见额度 | `damagesAwardFen` | `art584_total_award_some_iff`, `art584_total_award_le_base`, `art584_total_award_le_cap`, `art584_total_award_concrete` |

**建模边界：**本模块不建模第 585 条违约金调整（`LiquidatedDamagesAdjustment.lean` 已建模违约金的增加与适当减少，并把经认定的实际损失作为参数输入，其注释仅引用第 584 条为实际损失基础；本模块不重复 585）；不建模第 563–566 条合同解除与解除后果（`Contracts/Termination.lean` 核验，本模块仅处理违约损失赔偿额度的上限，与解除制度不同）；不建模第 591 条减损义务、第 590 条不可抗力免责（同批其他专题）；不建模可预见性标准的个案裁量认定、可得利益的具体计算、违约与损失间因果关系的认定，以及惩罚性赔偿（本条为补偿性赔偿）。金额以分（fen）计量；本模块不计算期间，期间口径与 `CivilTimeLimits.lean` 一致。
---

## 《民法典》责任竞合与受损害方择一请求权（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/VictimChoiceElection.lean`）

语料依据：`corpus/civil_code_general.md`（第一百八十六条，第 735 行；该条位于**总则编**第八章民事责任，紧接第 185 条、第 187 条）。本专题为现行规则正面实现核验（19 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 186 条构成要件：合同关系、违约行为、人身或财产权益受损害、请求权人为受损害方，四项齐备竞合成立 | `ConcurrencyElements`, `concurrencyEstablished` | `art186_concurrency_cliffs_concrete`, `art186_concurrency_iff`, `art186_any_element_missing_bars` |
| 第 186 条法律效果：受损害方择一请求违约责任或侵权责任，两路径必居其一且仅居其一 | `LiabilityPath`, `ElectionOutcome`, `electLiability` | `art186_elected_state_cliffs_concrete`, `art186_election_partition`, `art186_election_mutually_exclusive`, `art186_undecided_open`, `art186_none_not_false`, `art186_no_concurrency_no_path` |
| 第 186 条一择即定：选择通知到达后路径固定，不得二次选择 | `ElectionStatus`, `electionFixedOn`, `finalElectionPath` | `art186_election_effect_on_iff`, `art186_pending_election_open`, `art186_election_arrival_cliffs_concrete`, `art186_no_second_election`, `art186_first_invalid_second_governs`, `art186_post_election_change_blocked_concrete` |
| 第 186 条择一救济：仅所选路径金额成立、两路径不相加，已选路径数守恒 | `RemedyPathAmount`, `remedyAmount` | `art186_remedy_single_path_concrete`, `art186_no_double_recovery`, `art186_total_chosen_le_one`, `art186_chosen_sum_invariant` |

**建模边界：**本模块不建模“违约行为”的事实认定与合同效力审查、“人身权益、财产权益受损害”的因果关系与举证、违约责任与侵权责任各自构成要件的逐一审查（过错、违法性、因果关系等）、选择权行使的除斥期间与选择意思表示的形式要求、选择后以另一责任重复主张时判决既判力与一事不再理的处理，以及个案中人身损害与财产损害项目的具体数额裁量——该等事实与裁量由审理者认定，本模块仅以布尔与 `Option` 参数承载既定结论。侵权路径的赔偿项目与数额由 `PersonalInjuryDamages.lean`（《人身损害赔偿解释》第 12、14、15、17 条）核验；违约路径的违约金与可预见性上限由 `LiquidatedDamagesAdjustment.lean`（第 585 条）与 `Contracts/Deposit.lean`（第 588 条）核验；合同解除后的违约责任由 `Contracts/Termination.lean`（第 563–566 条）核验；本模块不核算任何路径的具体金额，亦不重复上述模块条文。本模块不计算期间，与 `CivilTimeLimits.lean`（第 200–204 条）互补、不重叠。
---

## 《民法典》不可抗力免责（`CnLaw/Semantics/CivilCommercial/Contracts/ForceMajeureExemption.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 590 条，第 535 行）。本专题为现行规则正面实现核验（33 条公开定理，与 `Contracts/Termination.lean`、同批 `damage-mitigation-split` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 590 条第 1 款：根据不可抗力的影响部分或者全部免除责任——全部不能履行全部免除、部分不能履行按影响比例部分免除 | `Impact`, `impactBps`, `validImpact`, `exemptionBps` | `art590_impact_bps_ne_zero`, `art590_exemption_bps_iff`, `art590_exemption_bps_le` |
| 第 590 条第 2 款：当事人迟延履行后发生不可抗力的，不免除其违约责任——禁止援引悬崖 | `delayBefore`, `gatesOk` | `art590_delay_bars_exemption`, `art590_exemption_pos_no_delay`, `art590_delay_two_states_concrete`, `art590_delay_cliff_concrete` |
| 第 590 条第 1 款后段：应当及时通知对方并在合理期限内提供证明——通知日与证明日的 `Option Nat` 承载及布尔门控 | `timelyNotice`, `timelyProof`, `noticeDay`, `noticeDeadline`, `proofDay`, `proofDeadline` | `art590_timely_notice_iff`, `art590_timely_proof_iff`, `art590_no_notice_day_not_timely`, `art590_no_proof_deadline_not_timely`, `art590_notice_proof_gate`, `art590_notice_proof_cliff_concrete` |
| 第 590 条第 1 款但书：法律另有规定的除外 | `specialLawException` | `art590_special_law_bars`, `art590_exemption_bps_zero_iff` |
| 不可抗力发生日的 `Option Nat` 承载 | `forceMajeureDay`, `hasForceMajeure` | `art590_has_force_majeure_day_some_iff`, `art590_no_force_majeure_day_bars` |
| 免责分档判定：无免除 / 部分免除 / 全部免除 | `ExemptionTier`, `exemptionTier` | `art590_tier_full_iff_bps`, `art590_tier_none_iff_bps`, `art590_full_exemption_iff`, `art590_partial_tier_iff`, `art590_no_exemption_iff` |
| 免除比例守恒与金额守恒 | `residualBps`, `exemptAmountFen`, `residualLiabilityFen`, `liabilityFen` | `art590_rate_conserved`, `art590_amount_none_iff`, `art590_residual_none_iff`, `art590_liability_none_not_zero`, `art590_residual_zero_key`, `art590_amount_conserved` |
| 全部免除与剩余为零的等价 | `exemptionTier`, `exemptAmountFen` | `art590_residual_zero_iff_full`, `art590_full_exemption_amount_iff` |
| 具体算例：30% / 70% 分档、迟延前/后两态 | `ForceMajeureInput` | `art590_tiers_concrete`, `art590_partial_amount_concrete`, `art590_delay_two_states_concrete`, `art590_delay_cliff_concrete`, `art590_notice_proof_cliff_concrete` |

**建模边界：**日期以绝对整日在同一时间轴上比较，期间的起算（第 200–201 条）与节假日顺延（第 203 条）属外部核定；不可抗力的构成要件（不能预见、不能避免、不能克服）之事实认定、不可抗力的具体类型、影响比例的事实核定、通知与证明义务违反在个案中的法律后果（本模块以布尔门控简化为免除比例归零）、以及迟延履行与不可抗力之间因果关系的事实认定均属外部范围；本模块不建模第 563–566 条合同解除权（`Contracts/Termination.lean` 核验解除事由、解除权行使期限与解除后果，本模块中不可抗力致不能履行产生的是违约责任免除，与合同解除权不同制度）；不建模第 591 条减损义务（同批 `damage-mitigation-split` 专题核验违约后扩大的损失不得请求赔偿，本模块的通知义务以减轻可能给对方造成的损失为指向，与受害方减损义务不同主体不同制度）。
---

## 《民法典》自愿紧急救助免责（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/GoodSamaritanImmunity.lean`）

语料依据：`corpus/civil_code_general.md`（第一百八十四条，第 731 行，总则编第八章民事责任）。本专题为现行规则正面实现核验（24 条公开定理，与 `LiabilityBoundaries.lean`、同批 `victim-choice-election` 分工互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 184 条：自愿 × 紧急 × 救助行为 × 造成受助人损害四要件齐备——免责适用 | `RescueFacts`, `voluntaryEmergencyRescue`, `immunityApplies` | `art184_rescue_characterization_iff`, `art184_immunity_iff`, `art184_any_element_missing_bars`, `art184_immunity_cliffs_concrete` |
| 第 184 条：重大过失非法定要件、无重大过失例外（与一般侵权根本差异） | `grossNegligence` | `art184_gross_negligence_irrelevant`, `art184_gross_negligence_no_exception`, `art184_gross_negligence_two_states_concrete` |
| 第 184 条：免责适用全部免责——免责比例 10000、剩余比例 0、责任金额 `some 0` | `exemptionBps`, `residualBps`, `rescuerLiabilityFen` | `art184_exemption_full_iff`, `art184_exemption_zero_iff`, `art184_exemption_le_full`, `art184_liability_some_zero_iff`, `art184_liability_zero_iff`, `art184_no_immunity_liability_none`, `art184_residual_zero_iff_full`, `art184_residual_full_iff_no_immunity` |
| 第 184 条：免除金额与损害金额的 `Option Nat` 承载 | `exemptAmountFen`, `damageFen` | `art184_exempt_amount_some_iff`, `art184_exempt_none_iff`, `art184_damage_none_exempt_none`, `art184_damage_none_not_zero`, `art184_damage_none_concrete` |
| 第 184 条：免责比例守恒与金额守恒 | `residualBps`, `exemptAmountFen`, `rescuerLiabilityFen` | `art184_rate_conserved`, `art184_amount_conserved` |
| 具体算例：紧急救助致害 vs 非紧急、重大过失两态、金额悬崖 | `RescueFacts` | `art184_emergency_two_states_concrete`, `art184_gross_negligence_two_states_concrete`, `art184_amount_cliff_concrete` |

**建模边界：**本模块不建模一般侵权责任的过错要件、违法性、因果关系与损害事实认定；不建模同批侵权矩阵（#36–#40 教育机构、医疗、环境、动物致害、高空抛物）与既有 `LiabilityBoundaries.lean`（第 1176、1198、1217 条）的特别规则；不建模第 182 条紧急避险、第 183 条保护他人民事权益致自己受损的补偿、第 186 条责任竞合择一（同批 `victim-choice-election` 专题）与第 185 条英烈保护；不建模“自愿”的反面（法定或约定义务）之具体认定、紧急与否的事实认定、重大过失的事实认定，以及受助人损害金额的核定——本模块仅以布尔与 `Option Nat` 参数承载既定结论。日期以日序号表示；本条不涉及期间，期间口径与 `CivilTimeLimits.lean` 一致。
---

## 《民法典》诉讼时效中止门槛与满六个月宽限（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/PrescriptionSuspensionWindow.lean`）

语料依据：`corpus/civil_code_general.md`（第 194 条，第 757–769 行，第九章 诉讼时效）。本专题为现行规则正面实现核验（15 条公开定理，与 `CivilTimeLimits.lean` 互补），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 194 条第 1 句：障碍须发生于最后六个月内（剩余 ≤ 180 日，含边界） | `Window`, `withinLastSixMonths` | `art194_within_last_six_months_iff`, `art194_threshold_cliffs_concrete` |
| 无障碍 / 障碍先于门槛：中止不成立，届满日不变 | `suspensionTriggered`, `effectiveExpiry` | `art194_no_obstacle_no_suspension`, `art194_obstacle_before_window_no_suspension`, `art194_no_suspension_expiry_unchanged` |
| 第 194 条第 2 句：自原因消除之日起满六个月届满（届满日 = 消除日 + 180 日） | `SuspensionEvent`, `effectiveExpiry` | `art194_expiry_after_clearing`, `art194_grace_cliff_concrete` |
| 宽限长度守恒（届满日 − 消除日 ≡ 180 日） | `sixMonthsDays` | `art194_suspension_window_conserved` |
| 宽限届满日不早于原届满日 | `withinLastSixMonths`, `effectiveExpiry` | `art194_extension_not_earlier` |
| `Option Nat` 原因消除日兜底：未消除时届满日为 `none` | `SuspensionEvent.causeClearedDay` | `art194_not_cleared_expiry_none` |
| 届满日与中止状态一致、状态三态互斥且穷尽 | `SuspensionStatus`, `suspensionStatus`, `suspensionActive` | `art194_effective_expiry_consistency`, `art194_suspension_active_iff`, `art194_status_trichotomy`, `art194_status_mutex`, `art194_status_consistency` |

**建模边界：**本模块仅建模第 194 条的中止门槛（最后六个月内）与满六个月宽限；不建模第 188 条三年普通期间与二十年最长期间、第 189 条分期履行起算、第 190–191 条特殊起算、第 192 条抗辩、第 193 条法院不得主动适用、第 195 条中断、第 196–197 条不适用时效与约定无效、第 198 条仲裁时效、第 199 条除斥期间不适用中止（`CivilTimeLimits.lean` 已建模第 188、192、195(1)、199 条，两者互补）；不建模第 200–204 条末日（节假日顺延）日历规则（已被 `CivilTimeLimits.lean` 参数化为 `Calendar` 输入）；不建模中止障碍的事实认定。六个月按 180 日（每月 30 日）近似。

---

## 《民法典》不适用诉讼时效的四类请求权清单与时效期间约定无效（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/PrescriptionEnumLists.lean`）

语料依据：`corpus/civil_code_general.md`（第 196 条，第 781–789 行；第 197 条，第 791–793 行，全条逐字引用）。**条文编号更正（三处声明之三）**：任务书将约定无效表述为第 195 条第 2 款，经核语料实际位置，约定无效与预先放弃无效规定于**第 197 条**；第 195 条为中断规定，已由 `CivilTimeLimits.lean`（第 195 条第 1 款）建模，本模块不重复。本专题为现行规则正面实现核验（20 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 196 条：四类请求权清单（侵害防止/返还财产/身份给付/其他依法）与八项请求权归类 | `ExemptClaim`, `ExemptCategory`, `categoryOf`, `categorySize` | `art196_category_sizes_conserved` |
| 第 196 条第（一）（三）项：停止侵害、排除妨碍、消除危险与抚养费、赡养费、扶养费一律不适用时效 | `exemptFromLimitation`, `exemptionCase` | `art196_injunction_like_always_exempt`, `art196_support_always_exempt` |
| 第 196 条第（二）项：不动产物权或登记的动产物权返还请求的登记要件四种情形 | `ExemptionCase.isRealPropertyRight`, `ExemptionCase.isRegisteredMovableRight` | `art196_property_return_iff`, `art196_property_return_cliff_concrete`, `art196_unregistered_movable_not_exempt` |
| 第 196 条第（四）项：其他依法请求权的「依法」要件（兜底条款） | `ExemptionCase.statutoryBasis` | `art196_other_statutory_iff`, `art196_other_statutory_no_basis_not_exempt` |
| 第 196 条：不适用诉讼时效的全称充要条件与四类逐个判定算例 | `exemptFromLimitation` | `art196_exemption_iff`, `art196_exemption_decision_concrete` |
| 第 197 条第 1 款：约定延长/缩短的无效与未约定有效；实际期间恒等于法定期间 | `AgreementCase`, `isExtension`, `isShortening`, `periodAgreementValid`, `effectivePeriod`, `agreementCase` | `art197_agreement_iff`, `art197_extension_invalid`, `art197_shortening_invalid`, `art197_extension_shortening_cliff_concrete`, `art197_effective_period_conserved`, `art197_effective_period_invariant`, `art197_agreement_exhaustive` |
| 第 197 条第 2 款：预先放弃时效利益的无效 | `advanceWaiverValid` | `art197_advance_waiver_iff`, `art197_advance_waiver_concrete` |
| 第 196 条与第 197 条衔接：豁免定性不因期间约定而改变 | `PrescriptionCase` | `art196_exempt_independent_of_period_agreement` |

**建模边界：**本模块不建模侵害、妨碍、危险是否存在的个案事实认定，不动产物权与登记的动产物权的登记效力与权利认定，抚养费/赡养费/扶养费的数额与给付期间，第（四）项「依法」所指其他法律规范的具体内容，以及约定无效后的缔约过失或返还后果。本模块不重复 `CivilTimeLimits.lean` 已建模的第 188、192、195(1)、199 条；法定期间长度以 `CivilTimeLimits.lean` 的日历口径（第 201 条次日起算、闭区间）输入，本模块仅就第 197 条约定无效作衔接核验。与同批 `prescription-suspension-window`（第 194 条中止）、`prescription-special-start`（第 190–191 条起算）分工互补。

---

## 《民法典》诉讼时效的两个特殊起算点（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/PrescriptionSpecialStart.lean`）

语料依据：`corpus/civil_code_general.md`（第 188 条、第 190 条、第 191 条、第 201 条第 1 款）。本专题为现行规则正面实现核验（21 条公开定理，与 `CivilTimeLimits.lean`（第 188 条普通起算、第 200–204 条末日规则参数化）互补，与同批 `prescription-suspension-window`（第 194 条）、`prescription-enum-lists`（第 196–197 条）不重叠），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 190 条：起算日 = 法定代理终止之日；行为日不晚于终止日方适用，终止日缺失（`none`）时期间不起算 | `RepresentationClaim`, `representationStart`, `representationDeadline`, `representationDeadlineOf` | `art190_start_some_iff`, `art190_start_none_iff`, `art190_start_cliffs_concrete`, `art190_unstarted_none_iff` |
| 第 190 条：届满日仅由终止日决定，不早于以行为日起算的届满日 | `representationDeadline`, `representationDeadlineOf` | `art190_deadline_determined_by_termination`, `art190_correct_anchor_not_earlier_than_harm` |
| 第 190 条起算时点差异：终止第 50 日与第 100 日（届满第 1145/1195 日），同一请求日第 1150 日存续与否相反 | `representationStatus`, `representationDeadlineOf` | `art190_termination_cliff_concrete`, `art190_harm_anchor_wrong_concrete` |
| 第 191 条：起算日 = 年满十八周岁之日；行为日早于生日方适用，生日当天或之后不适用 | `MinorAssaultClaim`, `minorAssaultStart`, `minorAssaultDeadline`, `minorAssaultDeadlineOf` | `art191_start_iff`, `art191_start_none_iff`, `art191_start_cliffs_concrete`, `art191_inapplicable_none_iff` |
| 第 191 条：届满日仅由生日决定，严格晚于以行为日起算的届满日 | `minorAssaultDeadlineOf` | `art191_deadline_determined_by_birthday`, `art191_correct_anchor_not_earlier_than_harm` |
| 第 191 条起算三态：第 99/100/101 月满十八周岁（第 2970/3000/3030 日），届满第 4065/4095/4125 日 | `minorAssaultStart`, `minorAssaultStatus`, `minorAssaultDeadlineOf` | `art191_birthday_cliff_concrete`, `art191_harm_anchor_wrong_concrete` |
| 期间长度守恒（届满日 − 起算日 ≡ 1095 日）与状态一致性、`Option Nat` 兜底 | `threeYearDays`, `SpecialPeriodStatus`, `representationStatus`, `minorAssaultStatus`, `representationBarred`, `minorAssaultBarred` | `art190_window_length_conserved`, `art191_window_length_conserved`, `art190_status_consistency`, `art191_status_consistency`, `art190_unstarted_not_extinguished` |

**建模边界：**本模块仅建模第 190、191 条的两个特殊起算点与三年期间长度口径（`1095` 日平年整日近似，依第 201 条第 1 款次日起算、闭区间）；第 188 条普通起算、第 192–195 条、第 199 条与第 200–204 条末日规则由 `CivilTimeLimits.lean` 建模，本模块不重复。不建模法定代理终止事由的事实认定、性侵害事实认定与损害赔偿数额、请求权本身的成立与抗辩；三年按 `1095` 日平年整日近似，个案闰年日历核算与节假日顺延属外部核定。

---

## 《民法典》期间末日对应日规则与法定休假日顺延（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/PeriodEndDayAdjust.lean`）

语料依据：`corpus/civil_code_general.md`（第 202 条，第 807 行；第 203 条第 1 款，第 809 行；第 203 条第 2 款，第 811 行；全条逐字引用）。**条号更正（三处声明之三）**：第四批菜单与任务书将本主题标注为民法典 202/204，并把末日顺延规则描述为第 204 条；经逐字核对语料，该规则实际位于第 203 条，第 204 条为转致条款。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 202 条：按照年、月计算期间的，到期月的对应日为期间的最后一日；没有对应日的，月末日为期间的最后一日 | `Date`, `isLeapYear`, `daysInMonth`, `periodEndMonths`, `periodEndYears`, `periodEnd` | `art202_corresponding_day_cliff_concrete`, `art202_leap_day_cliff_concrete`, `art202_corresponding_day_iff`, `art202_no_clamp_when_corresponding_exists`, `art202_clamp_when_no_corresponding_day`, `art202_month_arithmetic`, `art202_years_months_combined` |
| 第 203 条第 1 款：期间的最后一日是法定休假日的，以法定休假日结束的次日为期间的最后一日 | `nextDate`, `isHolidayOf`, `adjustLastDay`, `periodLastDay` | `art203_holiday_shift_cliff_concrete`, `art203_holiday_shift_iff`, `art203_no_holiday_no_shift`, `art202_203_pipeline_cliff_concrete` |
| 第 202 条 + 第 203 条整链一致性（非休假日不调整 / 休假日顺延至结束次日，二者必居其一） | `periodLastDay`, `periodEnd`, `adjustLastDay` | `art202_203_consistency`, `art202_203_pipeline_no_holiday`, `art202_203_pipeline_holiday` |
| 第 203 条第 2 款：期间的最后一日的截止时间为二十四时；有业务时间的，停止业务活动的时间为截止时间（`Option Nat` 分钟） | `deadlineMinute` | `art203_cutoff_none_midnight`, `art203_cutoff_some_business`, `art203_cutoff_within_day` |

**建模边界：**本模块不建模第 200 条期间计量单位（小时）、第 201 条开始的当日不计入与次日起算、第 204 条“法律另有规定或者当事人另有约定的除外”的转致与约定优先（该条属法律适用条款，非日历计算规则）；不建模法定休假日的具体认定（国务院放假通知、调休与补班）与有业务时间的具体业务活动停止时点，二者分别以 `Date → Bool` 判定函数与 `Option Nat` 参数由调用方提供；不建模期间最后一日二十四时的时针比较（`CivilTimeLimits.afterClosing` 已参数化建模）。**互补关系（边界声明）**：`CivilTimeLimits.lean` 将第 200–204 条日历规则参数化为 `Calendar := Nat → Duration → Option Nat` 输入，本模块正是该抽象接口在第 202/203 条上的具体实现；与 `DivorceRegistration.lean`（第 1076–1078 条，以 `coolingHolidayExtension` 参数承载第 203 条顺延）、`LegacyAcceptance.lean`（第 201/203 条，以 `ClosingCalendar` 参数承载第 203 条顺延）分工互补——上述模块将末日调整作为外部参数消费，本模块提供其具体日历实现，条文与参数各司其职、互不重叠。

---

## 《民法典》房屋承租人优先购买权、拍卖五日前通知与侵害赔偿（`CnLaw/Semantics/CivilCommercial/Contracts/FirstPurchaseRightLease.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 726–728 条，第 951–957 行，全条逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 726 条第 1 款：租赁房屋优先购买权资格及按份共有人优先购买权、近亲属出售除外 | `SaleNoticeCase`, `hasPreemptionRight` | `art726_preemption_iff`, `art726_coowner_excludes_preemption`, `art726_close_relative_excludes_preemption`, `art726_non_house_excludes_preemption` |
| 第 726 条第 2 款：十五日答复闭区间（第 201 条第 1 款次日起算）、未通知与未答复缺省分支、有效行使与视为放弃互斥穷尽 | `replyWindowDays`, `withinReplyWindow`, `deemedWaivedBySilence`, `canExercisePreemption` | `art726_no_notice_never_waived`, `art726_no_reply_after_notice_waived`, `art726_reply_window_iff`, `art726_notified_exercise_waiver_partition`, `art726_fifteen_day_window_concrete` |
| 第 727 条：委托拍卖五日前通知、未通知分支及未参加拍卖视为放弃 | `auctionNoticeMinDays`, `AuctionNoticeCase`, `auctionNoticeTimely`, `auctionDeemedWaived` | `art727_no_notice_untimely`, `art727_timely_notice_iff`, `art727_unattended_timely_waived`, `art727_attended_never_waived`, `art727_five_day_auction_concrete` |
| 第 728 条：未通知或其他妨害之赔偿请求权及第三人买卖合同效力不变性 | `InfringementCase`, `canClaimDamages`, `thirdPartySaleEffective` | `art728_damages_iff`, `art728_third_party_sale_validity_invariant`, `art728_infringement_concrete` |

**建模边界：**本模块不建模“合理期限内通知”之合理性裁量、“同等条件”之价格与履行方式综合认定、近亲属范围之身份核定、其他妨害情形之个案事实认定、损害赔偿具体数额核算，以及第 203 条法定休假日顺延之个案日历调整（个案适用的末日调整须另行核定）。与既有 `CnLaw/Semantics/CivilCommercial/Contracts/LeaseTerms.lean`（第 705、707、716–718 条）及 `CnLaw/Semantics/CivilCommercial/Property/CoOwnershipPreemption.lean`（第 305 条按份共有人优先购买权）条文不重叠、分工互补。

---

## 《民法典》承租人欠租催告、合理期限与解除权（`CnLaw/Semantics/CivilCommercial/Contracts/RentArrearsTermination.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 722 条，第 935 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 722 条：租金数额守恒、足额按期支付与未支付（`none`）/迟延支付识别 | `RentArrearsCase`, `arrearsFen`, `hasRentDefault` | `art722_rent_payment_conserved`, `art722_full_timely_payment_no_default`, `art722_unpaid_none_is_default` |
| 第 722 条前段：“无正当理由”要件对催告请求权与解除权的阻却 | `canDemandPayment`, `RentArrearsCase.hasJustCause` | `art722_just_cause_blocks_demand`, `art722_just_cause_blocks_termination`, `art722_termination_implies_demand` |
| 第 722 条后段：催告与正数“合理期限”前置、`none` 缺省分支、补付闭区间及逾期解除互斥穷尽 | `withinGracePeriod`, `curedWithinGrace`, `canTerminateLease` | `art722_no_demand_blocks_termination`, `art722_no_grace_blocks_termination`, `art722_zero_grace_blocks_termination`, `art722_grace_window_iff`, `art722_cured_in_grace_blocks_termination`, `art722_unpaid_after_demand_allows_termination`, `art722_post_demand_partition` |
| 第 722 条具体算例：15 日合理期限两侧、缺省未付、正当理由与未催告对照 | `art722_grace_window_concrete`, `art722_just_cause_and_no_demand_concrete` | `art722_grace_window_concrete`, `art722_just_cause_and_no_demand_concrete` |

**建模边界：**本模块不建模“无正当理由”之实体抗辩事由认定（如同时履行抗辩、减租事由或不可抗力），亦不建模“合理期限”具体日数之个案裁量标准及第 203 条法定休假日顺延之个案日历调整（个案适用的末日调整须另行核定）；上述裁量参数均显式外置。与既有 `CnLaw/Semantics/CivilCommercial/Contracts/LeaseTerms.lean`（第 705、707、716–718 条）及 `CnLaw/Semantics/CivilCommercial/Contracts/Termination.lean`（第 563–566 条合同解除一般规则）条文不重叠、分工互补。

---

## 《民法典》借款合同成立时点与利息三重结构（`CnLaw/Semantics/CivilCommercial/Contracts/LoanInterestStructure.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 679–680 条，第 791–797 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 679 条：自然人之间借款合同自提供借款时成立（含未放款/未合意 `none` 分支与非自然人对照） | `LoanPartyType`, `LoanFormationCase`, `formationDay`, `isFormed` | `art679_natural_unfunded_not_formed`, `art679_natural_formed_at_disbursement`, `art679_natural_no_agreement_not_formed`, `art679_non_natural_formed_at_agreement`, `art679_formation_concrete` |
| 第 680 条第 1 款：禁止高利放贷、外部上限 `none` 缺省分支与利率拆分守恒 | `rateCompliant`, `cappedRateBps`, `excessRateBps` | `art680_cap_none_unknown`, `art680_rate_compliant_iff`, `art680_usury_rejected`, `art680_rate_split_conserved` |
| 第 680 条第 2、3 款：无约定一律无息、约定不明主客体分流、补充协议优先及无息本金守恒 | `InterestStipulation`, `InterestOutcome`, `resolveInterest`, `repaymentUnderOutcome` | `art680_none_agreed_always_zero`, `art680_unclear_natural_zero`, `art680_unclear_non_natural_external`, `art680_supplement_overrides_unclear`, `art680_zero_interest_repayment_conserved`, `art680_interest_structure_concrete` |

**建模边界：**本模块不建模金融机构借款利率监管细则及国家有关规定具体上限之确定、交易方式/交易习惯/市场利率之个案估值核算、补充协议效力审查，以及借款交付方式（现金、转账、票据等）之事实认定。与既有 `CnLaw/Semantics/CivilCommercial/Contracts/PrivateLending.lean`（民间借贷司法解释一年期 LPR 四倍上限、砍头息还原与复利双约束）层次互补、条文不重叠。

---

## 《民法典》委托合同任意解除权与损害赔偿范围（`CnLaw/Semantics/CivilCommercial/Contracts/MandateTermination.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 933 条，第 1569 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 933 条前段：委托人或受托人随时解除权与双方地位对称 | `MandateParty`, `canTerminateAtWill`, `totalDamagesFen` | `art933_both_parties_can_terminate_at_will`, `art933_party_symmetry` |
| 第 933 条中段：不可归责于解除方的事由免除全部赔偿 | `MandateTerminationCase.nonAttributableCause`, `directLossCompensable`, `expectationProfitCompensable` | `art933_non_attributable_exempts_all` |
| 第 933 条后段：无偿委托合同以解除时间不当为要件，仅赔偿直接损失、不赔履行利益 | `MandateKind.gratuitous`, `MandateTerminationCase.improperTiming` | `art933_gratuitous_proper_timing_no_damages`, `art933_gratuitous_improper_timing_direct_only`, `art933_gratuitous_never_pays_expectation`, `art933_gratuitous_timing_concrete` |
| 第 933 条末段：有偿委托合同可归责解除赔偿直接损失与履行利益（不以解除时间不当为要件） | `MandateKind.paid` | `art933_paid_compensates_direct_and_expectation`, `art933_paid_independent_of_improper_timing`, `art933_paid_vs_gratuitous_concrete` |
| 缺失损失分支（`Option Nat` 的 `none` 显式覆盖） | `directLossFen`, `expectationProfitFen` | `art933_none_direct_loss_zero`, `art933_none_expectation_paid_direct_only`, `art933_both_none_zero_damages` |
| 损失分担守恒与有偿无偿比较不变量 | `uncompensatedLossFen`, `totalClaimedLossFen` | `art933_loss_allocation_conserved`, `art933_paid_ge_gratuitous`, `art933_paid_vs_gratuitous_gap` |

**建模边界：**本模块不建模不可归责事由的个案事实认定、无偿委托解除时间是否不当的个案裁量、直接损失与履行利益的举证核算、第 584 条可预见性规则、第 591 条减损规则以及商事委托限制任意解除权的司法裁判路径。本模块与既有 `CnLaw/Semantics/CivilCommercial/Contracts/Termination.lean`（第 562–566 条）分工互补。

---

## 《民法典》业主共同决定解聘物业服务人与退出移交（`CnLaw/Semantics/CivilCommercial/Contracts/CoOwnerTerminatePropertyMgmt.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 946 条，第 1613–1615 行；第 949 条，第 1625–1627 行）及 `corpus/civil_code_general.md`（第 201 条第 1 款，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 946 条第 1 款：法定默认 60 日与合同另有约定优先（`Option Nat`） | `statutoryNoticeDays`, `effectiveNoticeDays` | `art946_default_notice_days_none`, `art946_contractual_notice_days_override` |
| 第 946 条第 1 款、第 201 条第 1 款：法定程序共同决定、书面通知与次日起算充要条件及两侧算例 | `noticePeriodSatisfied`, `canTerminateProperly` | `art946_no_written_notice_fails`, `art946_without_joint_decision_fails`, `art946_termination_iff`, `art946_sixty_day_notice_concrete`, `art946_contractual_override_concrete` |
| 第 946 条第 2 款：解聘后损失赔偿、不可归责于业主免责与损失分担守恒 | `ownerCompensationDueFen`, `providerSelfBorneLossFen` | `art946_non_attributable_exempts_owners`, `art946_attributable_owners_compensate`, `art946_none_provider_loss_zero`, `art946_provider_loss_conserved` |
| 第 949 条第 2 款：违反退出移交义务丧失终止后物业费请求权、触发业主损失赔偿与金额守恒 | `postTerminationFeeAllowedFen`, `forfeitedPostTerminationFeeFen`, `providerBreachDamagesFen` | `art949_breach_bars_post_termination_fee`, `art949_breach_triggers_owner_damages`, `art949_compliant_handover_no_breach_damages`, `art949_post_fee_conserved`, `art946_949_compensation_and_handover_concrete` |

**建模边界：**本模块不重复 `CnLaw/Semantics/CivilCommercial/Property/OwnersVoting.lean` 与 `CnLaw/Semantics/CivilCommercial/Property/OwnersBallots.lean` 对第 278 条业主共同决定参与比例、同意比例与表决票的核验，而是将其结果作为 `statutoryJointDecision` 输入；期间末日遇法定休假日的顺延调整（第 203 条）须另行结合 `CnLaw/Semantics/CivilCommercial/GeneralProvisions/CivilTimeLimits.lean` 核定；不建模不可归责事由与合理退出期限的个案事实认定、第 950 条接管前费率核算以及《物业服务司法解释》（法释〔2020〕17 号）第 3 条预收物业费退还账目清算。

---

## 《民法典》中介合同绕开中介人直接订立合同支付报酬（`CnLaw/Semantics/CivilCommercial/Contracts/BrokerJumpClause.lean`）

语料依据：`corpus/civil_code_contracts.md`（第 965 条，第 1677 行；第 963 条第 1 款，第 1671 行，逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 965 条：四项累积构成要件充要条件与交易机会/媒介服务择一满足 | `BrokerContribution`, `usedBrokerContribution`, `jumpClauseTriggered` | `art965_trigger_iff`, `art965_trading_opportunity_suffices`, `art965_intermediary_service_suffices`, `art965_trigger_exhaustive` |
| 第 965 条：四项要件逐项缺失均不触发且应付报酬为 `none` | `BrokerJumpCase`, `payableRemunerationFen` | `art965_no_accepted_service_not_triggered`, `art965_neither_contribution_not_triggered`, `art965_no_bypass_not_triggered`, `art965_no_direct_contract_not_triggered`, `art965_not_triggered_payable_none`, `art965_elements_concrete` |
| 第 965 条、第 963 条第 1 款：约定报酬优先、无约定时转合理报酬、双缺返 `none` 及分配守恒 | `baseRemunerationFen`, `unpaidClaimedFeeFen` | `art965_agreed_fee_takes_precedence`, `art965_fallback_to_reasonable_fee_when_agreed_none`, `art965_both_fees_none_returns_none`, `art965_remuneration_allocation_conserved`, `art965_fee_resolution_concrete` |

**建模边界：**本模块不建模交易机会是否具独家性或可公开获取的事实认定、多家房产中介提供同一房源时的因果关系判断、借用近亲属或关联主体名义订立合同的实质主体认定、第 963 条第 1 款合理报酬的劳务估价，以及违约金酌减或第 964 条必要费用请求。

---

## 《民法典》隐瞒重大疾病可撤销婚姻与一年除斥期间（`CnLaw/Semantics/CivilCommercial/Family/ConcealedIllnessMarriage.lean`）

语料依据：`corpus/civil_code_family.md`（第 1053 条，第 67–69 行）及 `corpus/civil_code_general.md`（第 201 条第 1 款，第 803 行），全条逐字引用。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1053 条第 1 款：一方患有重大疾病且婚前未如实告知的撤销事由充要条件及排除情形 | `ConcealedIllnessCase`, `hasAnnulmentGround`, `canAnnulMarriage` | `art1053_ground_iff`, `art1053_no_illness_no_ground`, `art1053_disclosed_no_ground` |
| 第 1053 条第 2 款：知道之日或请求之日缺失（`Option Nat` 为 `none`）的未起算与未请求分支 | `isTimelyRequest`, `evaluateAnnulment`, `AnnulmentStatus` | `art1053_knowDay_none_not_started`, `art1053_requestDay_none_not_requested` |
| 第 1053 条第 2 款、第 201 条第 1 款：知道当日不计入、次日起算、第 365 日有效与第 366 日届满消灭（平年整日算术近似 365 日） | `oneYearDays`, `withinOneYearWindow` | `art1053_art201_know_day_excluded`, `art1053_art201_next_day_included`, `art1053_last_day_included`, `art1053_after_expiry_excluded` |
| 期间长度守恒、时点三分互斥穷尽与状态机一致性不变量 | `withinOneYearWindow`, `evaluateAnnulment`, `canAnnulMarriage` | `art1053_window_span_conserved`, `art1053_temporal_partition_conserved`, `art1053_status_valid_iff_can_annul`, `art1053_status_expired_iff` |
| 起算与届满两侧及空值分支具体算例 | `ConcealedIllnessCase`, `evaluateAnnulment`, `canAnnulMarriage` | `art1053_start_and_end_concrete`, `art1053_ground_and_none_concrete` |

**建模边界：**本模块不建模重大疾病的医学范围认定、是否属于应当知道的事实认定、婚前如实告知的举证责任、第 203 条法定节假日顺延与自然年闰年对应日核定（个案适用的末日调整须另行核定），亦不建模第 1052 条胁迫撤销及第 1054 条婚姻被撤销后的财产分割、损害赔偿与子女抚养后果。与 `CivilTimeLimits.lean`（一般第 152、199 条）、`MarriageInvalidity.lean`（第 1047、1051 条无效婚姻）及 `DivorceCoolingOff.lean` / `DivorceRegistration.lean` / `DivorceLitigation.lean`（第 1076–1082 条离婚规则）分工互补。

---

## 《民法典》离婚后子女抚养年龄分期原则（`CnLaw/Semantics/CivilCommercial/Family/CustodyAgePrinciples.lean`）

语料依据：`corpus/civil_code_family.md`（第 1084 条，第 211–215 行，全条三款逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1084 条第 1、2 款：父母子女关系与抚养、教育、保护权义不因离婚或直接抚养方改变而消除 | `CustodyCase`, `CustodyHolder`, `parentChildRelationPersists`, `bothParentsRetainDuties` | `art1084_relation_invariant_under_divorce_and_custodian` |
| 第 1084 条第 3 款：不满两周岁、二至七周岁、已满八周岁三段年龄分期守恒与充要条件 | `infantAgeLimit`, `wishRespectAgeLimit`, `AgeTier`, `classifyAgeTier`, `tierIndicatorSum` | `art1084_age_tier_partition_conserved`, `art1084_under_two_iff`, `art1084_two_to_seven_iff`, `art1084_eight_or_older_iff` |
| 年龄未查明分支（`Option Nat` 为 `none`） | `resolveCustodyRule`, `CustodyRule` | `art1084_age_none_unknown` |
| 第 1084 条第 3 款各要件充要条件、互斥关系与综合适用规则 | `isMotherDirectPrinciple`, `requiresCourtBestInterest`, `mustRespectChildWish`, `resolveCustodyRule` | `art1084_mother_principle_iff`, `art1084_court_best_interest_iff`, `art1084_respect_wish_iff`, `art1084_mother_principle_and_wish_disjoint`, `art1084_resolve_under_two`, `art1084_resolve_two_to_seven_no_agreement`, `art1084_resolve_eight_or_older_no_agreement` |
| 两周岁（1 岁与 2 岁）及八周岁（7 岁与 8 岁）两侧与空值分支具体算例 | `CustodyCase`, `classifyAgeTier`, `resolveCustodyRule` | `art1084_age_one_vs_two_concrete`, `art1084_age_seven_vs_eight_and_none_concrete` |

**建模边界：**本模块不建模母亲存在不宜直接抚养的例外情形（《婚姻家庭编解释（一）》第 44 条等）、双方的具体情况及最有利于未成年子女原则的综合裁量因素、子女真实意愿的查明方式，以及第 1085 条抚养费负担数额与第 1086 条探望权。与 `DivorceRegistration.lean`、`DivorceCoolingOff.lean`、`DivorceLitigation.lean`（第 1076–1082 条离婚程序与离婚请求权）分工互补。

---

## 《婚姻家庭编解释（一）》父母为子女购房出资归属与份额守恒（`CnLaw/Semantics/CivilCommercial/Family/ParentalHomePurchase.lean`）

语料依据：`corpus/civil_code_family_interp1.md`（第 29 条，第 113、115 行），衔接 `corpus/civil_code_family.md`（第 1062 条第 1 款第 4 项、第 1063 条第 3 项，第 97、105、111、117 行，逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 29 条第 1 款：婚前父母出资个人赠与推定、明示赠与双方除外及独立适用 | `ParentalContributionCase`, `classifyContribution`, `personalOf` | `art29_pre_marriage_default_personal`, `art29_pre_marriage_explicit_both_joint`, `art29_pre_marriage_ignores_post_agreement` |
| 第 29 条第 2 款前段：婚后父母出资有明确约定时依照约定处理 | `PostMarriageAgreement`, `classifyContribution` | `art29_post_marriage_clear_agreement_personal`, `art29_post_marriage_clear_agreement_joint`, `art29_post_marriage_clear_agreement_other`, `art29_post_marriage_clear_agreement_overrides_default` |
| 第 29 条第 2 款后段衔接民法典第 1062(1)(4)、1063(3) 条：无约定或约定不明确时原则归共同所有，赠与合同确定只归一方的除外 | `giftContractExclusiveToOne`, `classifyContribution` | `art29_post_marriage_no_or_unclear_agreement_default_joint`, `art29_post_marriage_no_or_unclear_agreement_art1063_3_personal`, `art29_attribution_exhaustive` |
| 出资分额守恒、未查明数额隔离与具体算例 | `allocatedSharesFen`, `contributionFen` | `art29_allocated_shares_conserved`, `art29_contribution_none_returns_none`, `art29_personal_share_full_amount`, `art29_joint_share_even_exact_half`, `art29_pre_marriage_two_states_concrete`, `art29_post_marriage_agreement_and_default_concrete` |

**建模边界：**本模块不建模“明确表示赠与双方”或约定是否明确的个案证据认定、赠与合同效力审查、出资系借贷抑或赠与的性质争议、房屋不动产登记名义与所有权归属纠纷，以及《婚姻家庭编解释（二）》（法释〔2025〕1号）第 8 条离婚分割阶段的自由裁量补偿规则。与既有 `CnLaw/Semantics/CivilCommercial/Family/SpousalProperty.lean`（显式排除父母购房出资等特别情形）分工互补。

---

## 《婚姻家庭编解释（一）》婚前按揭婚后共同还贷补偿与分额守恒（`CnLaw/Semantics/CivilCommercial/Family/MortgageRepayCompensation.lean`）

语料依据：`corpus/civil_code_family_interp1.md`（第 78 条，第 293、295 行），衔接 `corpus/civil_code_family.md`（第 1087 条第 1 款，第 227 行，逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 78 条第 1 款：四项前置要件充要条件、要件缺失不适用与协议优先 | `MortgageCase`, `meetsArt78Prerequisites`, `divorceOutcome` | `art78_prerequisites_iff`, `art78_missing_prerequisite_not_applicable`, `art78_agreement_first` |
| 第 78 条第 2 款：协议不成归登记一方、余贷归其个人债务及三态穷尽 | `DivorcePropertyOutcome`, `divorceOutcome`, `personalDebtOptionFen` | `art78_no_agreement_to_registered_party`, `art78_outcome_exhaustive`, `art78_agreement_or_inapplicable_no_court_comp` |
| 第 78 条第 2 款均等基准补偿公式：守恒、精确二倍界、偶分精确平分与单调性 | `equalCompensationFen`, `registeredRetainedShareFen`, `compensationOptionFen`, `retainedShareOptionFen` | `art78_compensation_retained_conserved`, `art78_compensation_double_bounds`, `art78_compensation_even_exact_double`, `art78_compensation_monotone`, `art78_option_conservation` |
| `Option Nat` 未查明数额隔离与具体算例 | `remainingLoanFen`, `jointRepayFen`, `appreciationFen` | `art78_joint_repay_none_no_comp`, `art78_appreciation_none_no_comp`, `art78_remaining_loan_none_no_debt`, `art78_compensation_and_debt_concrete`, `art78_prerequisites_and_none_concrete` |

**建模边界：**本模块不建模不动产市场评估价与相对应增值率的个案测算方法、银行贷款本息明细对账、婚前首付款资金来源的证据认定，以及《民法典》第 1087 条第 1 款“照顾子女、女方和无过错方权益的原则”在个案中的偏离均等比例裁量。

---

## 《婚姻家庭编解释（一）》子女抚养费比例标准与月收入守恒（`CnLaw/Semantics/CivilCommercial/Family/ChildSupportRatio.lean`）

语料依据：`corpus/civil_code_family_interp1.md`（第 49 条，第 177、179、181、183 行，全条逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 49 条第 2 款：单子女 20%–30% 与多子女不超过 50% 比例充要条件、包含关系及整元精确端点 | `withinSingleChildRange`, `withinMultiChildCap` | `art49_single_child_range_iff`, `art49_multi_child_cap_iff`, `art49_single_child_within_multi_cap`, `art49_single_child_exact_endpoints`, `art49_multi_child_exact_cap`, `art49_single_child_above_30_exceeds`, `art49_multi_child_above_50_exceeds` |
| 50% 上限内月收入分配守恒与给付方自留收入底线 | `retainedIncomeFen` | `art49_income_split_conserved`, `art49_payer_retains_at_least_half` |
| 第 49 条第 3、4 款：无固定收入参照同等比例、特殊情况允许适当调整 | `IncomeBasis`, `evalChildSupport` | `art49_nonfixed_same_ratio_as_fixed`, `art49_special_circumstance_allows_adjustment` |
| 零子女、`Option Nat` 未查明数额隔离与两侧各差 1 分具体算例 | `ChildSupportCase`, `SupportRatioVerdict` | `art49_zero_children_not_applicable`, `art49_income_none_undetermined`, `art49_proposed_none_undetermined`, `art49_single_child_boundaries_concrete`, `art49_multi_child_nonfixed_and_none_concrete` |

**建模边界：**本模块不建模第 49 条第 1 款“子女的实际需要、父母双方的负担能力和当地的实际生活水平”的综合酌定权重、第 49 条第 4 款“有特殊情况”的个案事实认定、当年总收入或同行业平均收入的证据采集与折算方法，以及第 50–53 条的给付方式、财物折抵与给付期限。

---

## 《民法典》离婚损害赔偿五项法定情形与无过错方要件（`CnLaw/Semantics/CivilCommercial/Family/DivorceDamagesList.lean`）

语料依据：`corpus/civil_code_family.md`（第一千零九十一条，第 237–247 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1091 条第（一）至（五）项：五项法定过错情形编号、互斥性与成立/未成立计数守恒 | `FaultGround`, `groundItemNumber`, `allFaultGrounds`, `FaultGroundsProfile`, `establishedGroundCount`, `unestablishedGroundCount`, `hasAnyStatutoryGround` | `art1091_five_grounds_conserved`, `art1091_ground_item_injective`, `art1091_ground_partition_conserved`, `art1091_has_ground_iff_count_pos` |
| 第 1091 条：单项法定情形充分、无情形不成立、导致离婚要件与无过错方专属要件 | `DivorceDamagesCase`, `isNoFaultClaimant`, `canClaimDivorceDamages`, `noFaultProfile`, `singleGroundProfile` | `art1091_no_ground_bars_claim`, `art1091_each_single_ground_sufficient`, `art1091_divorce_causation_required`, `art1091_claimant_fault_bars_claim`, `art1091_claim_right_iff`, `art1091_claim_exhaustive` |
| 第 1091 条：请求损害赔偿数额上限（`Option Nat` 单位：分）及未主张数额不静默归零 | `recoverableClaimCeilingFen` | `art1091_unspecified_amount_preserved_none`, `art1091_barred_claim_yields_none`, `art1091_valid_claim_preserves_amount` |
| 第 1091 条：五项情形、因果关系、无过错方要件与 `none` 数额具体算例 | `canClaimDivorceDamages`, `recoverableClaimCeilingFen` | `art1091_five_grounds_and_none_concrete`, `art1091_causation_and_nofault_concrete` |

**建模边界：**本模块不建模重婚、与他人同居、家庭暴力、虐待或遗弃及“有其他重大过错”的个案事实认定与证据标准，不建模物质损害与精神损害赔偿的具体数额裁量，亦不建模协议离婚后提出损害赔偿的期限及与离婚经济补偿（第 1088 条）、离婚经济帮助（第 1090 条）的竞合关系。与既有 `DivorceRegistration.lean`、`DivorceCoolingOff.lean`、`DivorceLitigation.lean`、`SpousalProperty.lean`、`SpousalJointDebt.lean` 以及同批 `HiddenCommonPropertyPenalty`（第 1092 条）条文不重叠、分工互补。

---

## 《民法典》侵占夫妻共同财产分割惩罚与离婚后再次分割（`CnLaw/Semantics/CivilCommercial/Family/HiddenCommonPropertyPenalty.lean`）

语料依据：`corpus/civil_code_family.md`（第一千零九十二条，第 249 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1092 条前段：六类侵占夫妻共同财产行为清单、互斥性与已实施/未实施计数守恒 | `PropertyMisconduct`, `misconductIndex`, `allPropertyMisconducts`, `MisconductProfile`, `hasPropertyMisconduct`, `misconductCount`, `nonMisconductCount` | `art1092_six_misconducts_conserved`, `art1092_misconduct_index_injective`, `art1092_misconduct_partition_conserved`, `art1092_has_misconduct_iff_count_pos` |
| 第 1092 条前段：离婚分割时少分或者不分、无侵占行为均分基准与夫妻共同财产分值总额守恒 | `PenaltyChoice`, `DivisionAllocation`, `equalBaselineAllocation`, `computeDivision` | `art1092_division_fen_conserved`, `art1092_fault_share_le_half`, `art1092_no_misconduct_equal_baseline`, `art1092_zero_share_gives_all_to_innocent`, `art1092_reduced_share_strictly_less_than_half` |
| 第 1092 条后段：离婚后发现上述行为提起再次分割诉讼的诉权要件与 `Option Nat` 未发现分支 | `PostDivorceCase`, `canSueForRedivision`, `redivisionTargetFen` | `art1092_redivision_none_discovery_bars_suit`, `art1092_redivision_not_after_divorce_bars_suit`, `art1092_redivision_no_misconduct_bars_suit`, `art1092_redivision_iff` |
| 第 1092 条：1,000,000 元共同财产少分/不分算例与第 100 日离婚后再次分割诉权算例 | `computeDivision`, `canSueForRedivision`, `redivisionTargetFen` | `art1092_division_penalty_concrete`, `art1092_post_divorce_redivision_concrete` |

**建模边界：**本模块不建模隐藏、转移、变卖、毁损、挥霍与伪造夫妻共同债务的个案事实认定及“企图侵占”主观要件证明，不建模少分的具体比例裁量，不建模离婚后请求再次分割的三年诉讼时效（见婚姻家庭编解释（一）第 84 条及《民法典》第 188 条），亦不建模第 1087 条一般离婚财产分割综合裁量。与既有 `SpousalProperty.lean`、`SpousalJointDebt.lean`、`DivorceRegistration.lean`、`DivorceCoolingOff.lean`、`DivorceLitigation.lean` 以及同批 `DivorceDamagesList`（第 1091 条）条文不重叠、分工互补。

---

## 《民法典》遗嘱必留份构成要件与份额守恒（`CnLaw/Semantics/CivilCommercial/Succession/ReservedShareHeirs.lean`）

语料依据：`corpus/civil_code_succession.md`（第一千一百四十一条，第 117 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1141 条：法定继承人身份、缺乏劳动能力与没有生活来源三项累积要件及两态穷尽性 | `HeirEligibility`, `isReservedShareBeneficiary` | `art1141_beneficiary_iff`, `art1141_non_heir_excluded`, `art1141_work_capacity_excludes`, `art1141_livelihood_source_excludes`, `art1141_beneficiary_exhaustive` |
| 第 1141 条：法定应保留份额与遗嘱可处分遗产之和恒等于净遗产总额（单位：分） | `WillReserveCase`, `effectiveReservedShareFen`, `disposableEstateFen` | `art1141_estate_fen_conserved`, `art1141_reserved_le_net_estate`, `art1141_non_beneficiary_zero_reserve`, `art1141_beneficiary_within_estate_exact` |
| 第 1141 条：遗嘱实际保留份额（`Option Nat`）合规判定、`none` 与 `some 0` 严格区分及补足差额守恒 | `WillComplianceStatus`, `assessWillCompliance`, `mandatorySupplementFen` | `art1141_non_beneficiary_not_required`, `art1141_omitted_reservation_none_branch`, `art1141_none_distinct_from_some_zero`, `art1141_sufficient_reservation_compliant`, `art1141_insufficient_reservation_supplement_conserved` |
| 第 1141 条：四类资格组合及 300,000 元必要份额两侧具体算例 | `effectiveReservedShareFen`, `disposableEstateFen`, `assessWillCompliance`, `mandatorySupplementFen` | `art1141_dual_condition_concrete`, `art1141_reserve_amount_boundary_concrete` |

**建模边界：**本模块不建模“缺乏劳动能力”与“没有生活来源”的个案事实认定（含年龄、伤残等级、最低生活保障核定），不建模“必要的遗产份额”具体数额的个案裁量标准，亦不建模遗嘱生效时点与立遗嘱时点继承人状况变化及多名必留份受益人之间的内部比例分配。与既有 `Succession/Basic.lean`（第 1125–1128、1142、1155 条）及 `EstateDebts.lean`（第 1153、1159、1161–1163 条）分工互补，并填补 `WillFormalityRequirements.lean`（第 1134–1140 条）明确留作未建模范围的第 1141 条遗嘱必留份缺口。

---

## 《民法典》遗产分割前先行析产顺位与份额守恒（`CnLaw/Semantics/CivilCommercial/Succession/EstatePartitionFirst.lean`）

语料依据：`corpus/civil_code_succession.md`（第一千一百五十三条，第 165–167 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1153 条第 1 款：夫妻共同财产无约定（`none`）法定一半、约定优先、超额无效与整分守恒 | `MaritalJointPartitionCase`, `MaritalSplitResult`, `partitionMaritalJoint` | `art1153_marital_none_default_half`, `art1153_marital_even_exact_half`, `art1153_marital_agreed_valid`, `art1153_marital_agreed_exceeds_none`, `art1153_marital_domain_iff`, `art1153_marital_fen_conserved` |
| 第 1153 条第 2 款：家庭共有财产先分出他人财产、超额无效、全归他人零遗产与整分守恒 | `FamilyCoOwnedPartitionCase`, `FamilySplitResult`, `partitionFamilyCoOwned` | `art1153_family_valid_split`, `art1153_family_exceeds_none`, `art1153_family_domain_iff`, `art1153_family_fen_conserved`, `art1153_family_all_others_zero_estate` |
| 第 1153 条：先析产后继承顺位及个人、夫妻共同、家庭共有三类财产池合并总守恒 | `PrePartitionStage`, `stageOrder`, `CombinedPrePartitionCase`, `PrePartitionSummary`, `computePrePartitionSummary` | `art1153_pre_partition_precedes_distribution`, `art1153_combined_pool_conserved`, `art1153_combined_no_agreement_estate` |
| 第 1153 条：夫妻共同财产约定两侧与三池合并析产具体算例 | `partitionMaritalJoint`, `partitionFamilyCoOwned`, `computePrePartitionSummary` | `art1153_marital_default_vs_agreed_concrete`, `art1153_family_and_combined_concrete` |

**建模边界：**本模块不建模特定财产属于个人财产、夫妻共同财产还是家庭共有财产的权属争议认定，不建模夫妻财产约定（第 1065 条）的书面形式与效力审查，不建模奇数分财产对半分割时 1 分余数的个案归属裁量，亦不建模析产完成后的遗产清偿与继承分配。与既有 `Succession/Basic.lean`（建模析产确定后的被继承人遗产分配）及 `EstateDebts.lean`（以半分为单位侧重第 1153、1159、1161–1163 条税款债务清偿池核算）分工互补。

---

## 《民法典》监护人责任、被监护人财产先行支付与委托监护（`CnLaw/Semantics/CivilCommercial/Tort/GuardianLiabilityStructure.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千一百八十八条、第一千一百八十九条，第 77–81 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1188 条第 1 款：无/限制民事行为能力人致害由监护人担责、尽到监护职责仅得减轻非免责及 `none` 减轻上限保留 | `WardCapacity`, `GuardianTortCase`, `guardianLiable`, `canMitigateGuardianLiability`, `mitigatedLiabilityCapFen` | `art1188_no_harm_no_liability`, `art1188_guardian_liable_iff_harm`, `art1188_guardian_liable_even_if_duty_fulfilled`, `art1188_mitigation_iff_harm_and_duty`, `art1188_mitigated_cap_none_preserved` |
| 第 1188 条第 2 款：本人财产先行支付与不足部分监护人赔偿金额守恒及 `none` 无财产分支 | `wardPaidFen`, `guardianGapFen` | `art1188_payment_conservation`, `art1188_ward_paid_le_damage`, `art1188_ward_none_property_guardian_pays_all`, `art1188_ward_sufficient_property_zero_gap`, `art1188_ward_insufficient_property_guardian_gap` |
| 第 1189 条：委托监护不免除监护人责任及受托人过错担责要件 | `entrusteeLiable` | `art1189_delegation_does_not_exempt_guardian`, `art1189_entrustee_liable_iff`, `art1189_entrustee_no_fault_not_liable` |
| 第 1188、1189 条：100,000 元损害支付顺位、尽职减轻与委托监护两态具体算例 | `wardPaidFen`, `guardianGapFen`, `entrusteeLiable` | `art1188_payment_and_mitigation_concrete`, `art1189_delegation_fault_concrete` |

**建模边界：**本模块不建模监护人是否尽到监护职责或受托人过错程度的个案事实认定，不建模减轻责任的具体比例裁量，亦不建模《民法典侵权责任编解释（一）》第 4–10 条涉及的共同被告列明、被监护人必需生活费与义务教育费用保留及监护人与受托人内部追偿比例。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean`、`PersonalInjuryDamages.lean` 及 `TrafficCompensationOrder.lean` 条文不重叠、分工互补。

---

## 《民法典》用人单位、劳务派遣、个人劳务与承揽侵权责任（`CnLaw/Semantics/CivilCommercial/Tort/EmployerLiabilityMatrix.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千一百九十一条、第一千一百九十二条、第一千一百九十三条，第 87–95 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1191 条第 1 款：用人单位担责、故意或重大过失追偿要件、一般过失不得追偿及 `none` 追偿上限保留 | `FaultLevel`, `isIntentOrGrossNegligence`, `EmployerTortCase`, `employerLiable`, `employerCanRecoverFromStaff`, `employerRecoveryCeilingFen` | `art1191_employer_liable_iff`, `art1191_employer_recovery_iff`, `art1191_slight_fault_bars_recovery`, `art1191_recovery_ceiling_none_preserved` |
| 第 1191 条第 2 款：劳务派遣用工单位担责与派遣单位过错担责 | `usingEntityLiable`, `dispatchAgencyLiable` | `art1191_dispatch_liability_allocation`, `art1191_dispatch_agency_no_fault_exempt` |
| 第 1192 条：个人劳务致害追偿、自身受损按过错分担金额守恒与第三人致害补偿及 `none` 追偿上限 | `PersonalServiceCase`, `serviceRecipientLiableForThirdParty`, `recipientCanRecoverFromProvider`, `providerSelfBurdenFen`, `recipientSelfBurdenFen`, `thirdPartyRecoveryCeilingFen` | `art1192_recipient_liable_and_recovery_iff`, `art1192_self_harm_split_conserved`, `art1192_third_party_dual_claim_and_recovery`, `art1192_third_party_recovery_none_preserved` |
| 第 1193 条：承揽定作人原则免责、定作/指示/选任三类过错计数守恒与单项充分 | `ContractingFaultProfile`, `ContractingTortCase`, `establishedOrderingFaultCount`, `unestablishedOrderingFaultCount`, `orderingPartyLiable` | `art1193_ordering_party_default_exempt`, `art1193_ordering_party_liable_iff`, `art1193_fault_partition_conserved`, `art1193_each_fault_sufficient` |
| 第 1191–1193 条：100,000 元追偿、劳务派遣、自身受损分担与承揽选任过错具体算例 | `employerRecoveryCeilingFen`, `providerSelfBurdenFen`, `orderingPartyLiable` | `art1191_1192_employer_and_service_concrete`, `art1193_contracting_fault_concrete` |

**建模边界：**本模块不建模“执行工作任务”、一般过失与重大过失的个案事实认定，不建模劳务派遣单位与定作人承担“相应的责任”的具体比例裁量，亦不建模第三人致提供劳务一方损害时接受劳务一方补偿数额的裁量。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean`、`PersonalInjuryDamages.lean` 及 `TrafficCompensationOrder.lean` 条文不重叠、分工互补。

---

## 《民法典》网络侵权通知、反通知期限闭环与连带责任（`CnLaw/Semantics/CivilCommercial/Tort/OnlineInfringeNoticeLoop.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千一百九十五条至第一千一百九十七条，第 99–109 行）及 `corpus/civil_code_general.md`（第二百零一条第一款，第 803 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1195 条第 1–3 款、第 1197 条：有效通知要件、及时采取措施免于扩大部分连带、扩大部分与全部损害连带、损害总额守恒、`none` 扩大损害保留及错误通知责任 | `InfringeNotice`, `isValidNotice`, `PlatformLiabilityCase`, `totalDamageFen`, `art1195JointLiabilityOnExpansion`, `art1197FullJointLiability`, `platformJointLiabilityAmountFen`, `rightHolderWrongfulNoticeLiable` | `art1195_valid_notice_iff`, `art1195_timely_measures_exempts_expansion_joint`, `art1195_untimely_measures_expansion_joint_iff`, `art1195_damage_conservation`, `art1195_expanded_none_preserved`, `art1195_wrongful_notice_liable_iff`, `art1197_full_joint_liability_iff` |
| 第 1196 条、第 201 条第 1 款：有效反通知要件、次日起算 15 日期间守恒、`none` 未收到投诉/起诉通知届满终止措施及期内通知阻却终止 | `CounterNotice`, `isValidCounterNotice`, `defaultCounterNoticeWindowDays`, `counterNoticeWindowStartDay`, `counterNoticeWindowEndDay`, `isWithinCounterNoticeWindow`, `counterNoticeWindowLength`, `CounterNoticeLoopCase`, `receivedTimelyComplaintOrSuit`, `mustTerminateMeasures` | `art1196_valid_counter_notice_iff`, `art1196_art201_window_excludes_forward_day`, `art1196_art201_window_start_and_end_in`, `art1196_window_length_conserved`, `art1196_none_complaint_after_window_terminates`, `art1196_timely_complaint_blocks_termination`, `art1196_within_window_not_yet_terminate` |
| 第 1195–1197 条、第 201 条第 1 款：30,000 元 + 20,000 元损害分层与第 100–116 日反通知期间具体算例 | `platformJointLiabilityAmountFen`, `isWithinCounterNoticeWindow`, `mustTerminateMeasures` | `art1195_1197_damage_and_notice_concrete`, `art1196_fifteen_day_window_concrete` |

**建模边界：**本模块不建模“初步证据”“及时”“必要措施”“知道或者应当知道”的个案事实认定，不建模第 203 条末日遇法定休假日顺延（由 `CivilTimeLimits.lean` 参数化 `Calendar` 另行核验，个案适用的末日调整须另行核定），亦不建模第 1195 条第 3 款“法律另有规定的，依照其规定”所涉《电子商务法》恶意错误通知加倍赔偿。第 1196 条第 2 款原文为“合理期限内”，本模块将期限日数参数化并提供实务通行的 15 日默认口径。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean`、`PersonalInjuryDamages.lean` 及 `TrafficCompensationOrder.lean` 条文不重叠、分工互补。

---

## 《民法典》教育机构双轨归责、第三人侵权补充责任与追偿权（`CnLaw/Semantics/CivilCommercial/Tort/SchoolLiabilityDualTrack.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千一百九十九条至第一千二百零一条，第 115–119 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1199 条与第 1200 条：无民事行为能力人过错推定与限制民事行为能力人过错责任双轨分歧及学习、生活期间要件 | `StudentCapacity`, `DutyProofState`, `SchoolInjuryCase`, `evaluateSchoolLiability` | `art1199_no_capacity_proved_fulfilled_exempt`, `art1199_no_capacity_unproved_liable`, `art1199_no_capacity_breached_liable`, `art1200_limited_capacity_breached_liable`, `art1200_limited_capacity_unproved_exempt`, `art1199_art1200_unproved_dual_track_divergence`, `art1199_art1200_outside_period_not_governed` |
| 第 1201 条：机构以外第三人直接侵权责任、教育机构相应补充责任充要条件与追偿权成立条件 | `HarmSource`, `thirdPartyDirectLiable`, `canSchoolRecourseThirdParty`, `schoolRecourseCeilingFen` | `art1201_third_party_always_direct_liable`, `art1201_school_supplementary_iff_breach`, `art1201_recourse_iff_paid_supplementary` |
| 第 1201 条：第三人赔付与机构补充赔付守恒、双重界限、等额追偿与 `Option Nat` 未核定分支 | `ThirdPartySettlement`, `effectiveThirdPartyPaidFen`, `computeSchoolSupplementaryFen`, `computeRemainingLossFen` | `art1201_payment_waterfall_conserved`, `art1201_supplementary_bounded_by_gap_and_cap`, `art1201_recourse_equals_supplementary_paid`, `art1201_unspecified_total_or_cap_none` |
| 第 1199–1201 条：双轨归责与 100,000 元第三人致损补充赔付及追偿具体算例 | `evaluateSchoolLiability`, `computeSchoolSupplementaryFen`, `canSchoolRecourseThirdParty` | `art1199_art1200_dual_track_concrete`, `art1201_third_party_supplementary_recourse_concrete` |

**建模边界：**本模块不建模“学习、生活期间”的具体时空边界、是否“尽到教育、管理职责”的个案事实认定、“相应补充责任”的具体比例裁量以及人身损害各项赔偿费用的核算标准。与既有 `LiabilityBoundaries.lean`（第 1176、1198、1217 条）、`MultipleTortfeasors.lean`（第 1168、1170–1172 条）及 `PersonalInjuryDamages.lean` 条文不重叠、分工互补。

---

## 《民法典》医疗机构过错推定与三类法定免责事由（`CnLaw/Semantics/CivilCommercial/Tort/MedicalThreeImmunities.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千二百二十二条第 175–181 行、第一千二百二十四条第 185–193 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1222 条第（一）至（三）项：过错推定三项法定情形编号、计数守恒与单项充分性 | `PresumedFaultGround`, `PresumedFaultProfile`, `hasPresumedFault`, `presumedFaultCount`, `unpresumedFaultCount` | `art1222_three_grounds_conserved`, `art1222_ground_partition_conserved`, `art1222_each_single_ground_presumes_fault` |
| 第 1224 条第 1 款与第 2 款：三类免责事由计数守恒、第（二）（三）项免责、第（一）项无过错免责与有过错相应赔偿责任及三态穷尽 | `ImmunityGround`, `ImmunityProfile`, `MedicalDamageCase`, `hasEffectiveMedicalFault`, `evaluateMedicalLiability` | `art1224_three_grounds_conserved`, `art1224_ground_partition_conserved`, `art1224_item2_emergency_exempt`, `art1224_item3_medical_level_exempt`, `art1224_item1_no_fault_exempt`, `art1224_item1_with_fault_corresponding_liability`, `art1224_no_immunity_with_fault_full_liability`, `art1224_no_immunity_no_fault_exempt`, `art1224_outcome_exhaustive` |
| 第 1224 条：损害分担守恒与 `Option Nat` 未核定损害分支 | `payableCompensationFen`, `patientBorneLossFen` | `art1224_loss_allocation_conserved`, `art1224_unspecified_loss_preserved_none` |
| 第 1222 条与第 1224 条：200,000 元损害三类免责边界、40% 相应责任与推定过错具体算例 | `evaluateMedicalLiability`, `payableCompensationFen`, `patientBorneLossFen` | `art1222_art1224_immunity_boundaries_concrete`, `art1222_presumed_fault_and_none_concrete` |

**建模边界：**本模块不建模诊疗规范的具体专业标准、病历资料与纠纷关联性的事实认定、紧急抢救合理诊疗义务与当时医疗水平的鉴定标准、以及第 1224 条第 2 款相应赔偿责任的具体比例裁量。与既有 `LiabilityBoundaries.lean`、`PersonalInjuryDamages.lean` 及同批 `SchoolLiabilityDualTrack`、`EnvironmentalThreeImmunities` 条文不重叠、分工互补。

---

## 《民法典》环境污染与生态破坏举证责任倒置及第三人过错追偿权（`CnLaw/Semantics/CivilCommercial/Tort/EnvironmentalThreeImmunities.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千二百三十条第 211 行、第一千二百三十三条第 217 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1230 条：行为人举证责任倒置三类抗辩项编号、计数守恒、举证不能担责、无因果关系/法定免责、仅减责、三态穷尽与损害分担守恒 | `EnvironmentalDefenseProof`, `DefenseProofProfile`, `EnvironmentalDisputeCase`, `evaluateEnvironmentalLiability`, `actorPayableFen`, `unborneLossFen` | `art1230_three_defenses_conserved`, `art1230_defense_partition_conserved`, `art1230_no_proof_full_liability`, `art1230_proved_no_causation_exempt`, `art1230_proved_statutory_exemption_exempt`, `art1230_proved_mitigation_only_mitigated`, `art1230_outcome_exhaustive`, `art1230_loss_allocation_conserved`, `art1230_unspecified_loss_preserved_none` |
| 第 1233 条：因第三人过错污染环境、破坏生态的对外双选请求权、赔付后追偿权、无赔付无追偿、终局责任守恒与 `Option Nat` 未核定分支 | `ClaimTarget`, `ThirdPartyPollutionCase`, `canVictimClaim`, `tortfeasorRecourseCeilingFen`, `victimRemainingClaimFen`, `hasTortfeasorRecourseRight` | `art1233_third_party_fault_both_targets_claimable`, `art1233_tortfeasor_paid_recourse_exists`, `art1233_no_payment_no_recourse`, `art1233_recourse_and_remaining_conserved`, `art1233_unspecified_damage_or_payment_none` |
| 第 1230 条与第 1233 条：500,000 元环境损害举证倒置与第三人过错对外选择及追偿具体算例 | `evaluateEnvironmentalLiability`, `actorPayableFen`, `canVictimClaim`, `tortfeasorRecourseCeilingFen` | `art1230_burden_inversion_concrete`, `art1233_third_party_election_and_recourse_concrete` |

**建模边界：**本模块不建模单行环保法中不承担或减轻责任情形的具体清单、因果关系鉴定与证明标准的个案事实认定、减轻责任比例的裁量幅度，以及多侵权人按份分担（第 1231 条）、惩罚性赔偿（第 1232 条）与生态环境修复责任（第 1234–1235 条）。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean` 及同批 `SchoolLiabilityDualTrack`、`MedicalThreeImmunities` 条文不重叠、分工互补。

---

## 缺陷产品的索赔、追偿和召回费用

[《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)第1202至1206条（2021年1月1日起施行）由 [ProductDefect.lean](../CnLaw/Semantics/CivilCommercial/Tort/ProductDefect.lean) 核验。缺陷、致损因果关系和危险均由外部认定。第1202、1203条的初次索赔对象不依赖缺陷成因。第1205条的预防请求独立判断，危险和损害可同时存在。

- 第1203条第2款及第1204条的 `producer_iff`、`seller_iff`、`third_party_iff` 分别刻画三种追偿方向。生产者造成缺陷与销售者过错致缺陷适用不同条件。实际赔偿后仍未查清成因的，保留复核。仅处理单一成因、一方赔偿，不分摊多因责任，也不判断重复受偿。
- 第1206条的 `expanded_iff` 要求补救迟延或不力且由此扩大损害。`necessary_cost_iff` 单列召回所致的必要支出，区分未召回、金额待核和已核定金额（分）。两项均适用于生产者、销售者，不计算惩罚性赔偿。

## 《民法典》饲养动物致害三层归责体系与严格单调性（`CnLaw/Semantics/CivilCommercial/Tort/AnimalLiabilityLadder.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千二百四十五条至第一千二百四十七条，第 255–259 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1245–1247 条：三层归责类型枚举与序位守恒 | `AnimalTier`, `VictimFault`, `LiabilityEffect`, `tierRank`, `liabilitySeverity`, `allAnimalTiers` | `art1245_to_1247_three_tiers_conserved` |
| 第 1245 条：一般饲养动物致害、举证被侵权人故意或重大过失可不承担或减轻责任 | `evaluateAnimalLiability`, `canExempt`, `canMitigate` | `art1245_general_proven_intent_or_gross_exempt_or_mitigated`, `art1245_general_unproven_or_no_fault_strict` |
| 第 1246 条：违反管理规定未采取安全措施、仅故意可减轻且不得全免、重大过失不可减免 | `evaluateAnimalLiability`, `effectiveReductionFen`, `keeperPayableFen` | `art1246_safety_violation_proven_intent_mitigated_only`, `art1246_safety_violation_gross_negligence_no_relief`, `art1246_mitigated_only_preserves_positive_liability` |
| 第 1247 条：禁止饲养的烈性犬等危险动物无条件全额责任 | `evaluateAnimalLiability`, `effectiveReductionFen`, `keeperPayableFen` | `art1247_prohibited_dangerous_unconditional_strict`, `art1247_prohibited_full_loss_payable` |
| 第 1245–1247 条：三层严格单调性、故意与重大过失分化及举证不能全责 | `evaluateAnimalLiability`, `tierRank`, `liabilitySeverity` | `art1245_to_1247_tier_monotonicity`, `art1245_to_1247_strict_three_tier_separation_on_proven_intent`, `art1245_to_1246_strict_separation_on_proven_gross`, `art1245_to_1247_unproven_collapses_to_strict` |
| 第 1245–1247 条：减免额与实赔额金额守恒（分）及未核定 `Option Nat` 分支 | `AnimalDamageCase`, `effectiveReductionFen`, `keeperPayableFen` | `art1245_to_1247_loss_conservation`, `art1245_to_1247_unspecified_loss_preserved_none` |
| 第 1245–1247 条：100,000 元损失三层故意分化、重大过失对比与 `none` 算例 | `keeperPayableFen` | `art1245_to_1247_three_tiers_intent_concrete`, `art1245_to_1247_gross_and_none_concrete` |

**建模边界：**本模块不建模“违反管理规定”“未对动物采取安全措施”“禁止饲养的烈性犬等危险动物”的地方或行政规范目录与事实认定，不建模“被侵权人故意”与“重大过失”的司法证明标准及减轻比例的具体自由裁量，亦不建模动物园动物致害（第 1248 条）、遗弃或逃逸动物致害（第 1249 条）及第三人过错追偿（第 1250 条）。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean`、`TrafficCompensationOrder.lean` 以及同批 `HighAltitudeThrowingLayers`（第 1254 条）条文不重叠、分工互补。

---

## 《民法典》高空抛物与坠物三层责任分担、追偿权与金额守恒（`CnLaw/Semantics/CivilCommercial/Tort/HighAltitudeThrowingLayers.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千二百五十四条，第 277–281 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1254 条：三层责任类型枚举与使用人免责举证、户数守恒 | `LiabilityLayer`, `layerNumber`, `allLiabilityLayers`, `BuildingUserRecord`, `mustCompensateUser`, `liableUserCount` | `art1254_three_layers_conserved`, `art1254_user_proved_non_involvement_exempt`, `art1254_user_count_partition_conserved` |
| 第 1254 条第 1 款：已查明具体侵权人直接全额担责与未查明情形 | `HighAltitudeCase`, `directTortfeasorShareFen`, `possibleUsersTotalCompFen` | `art1254_identified_tortfeasor_bears_full_loss`, `art1254_unidentified_no_direct_collection` |
| 第 1254 条第 2 款：建筑物管理人安全保障义务履职免责与未履职责任上限 | `managerEffectiveShareFen` | `art1254_manager_fulfilled_duty_no_liability`, `art1254_manager_failed_duty_bounded_by_loss` |
| 第 1254 条第 1–2 款：三层金额精确守恒（分）、有须补偿户时零未填补与分户均摊守恒 | `managerEffectiveShareFen`, `possibleUsersTotalCompFen`, `uncoveredLossFen` | `art1254_unidentified_fen_conserved`, `art1254_unidentified_with_liable_users_zero_uncovered`, `art1254_per_user_division_conserved` |
| 第 1254 条第 1 款：可能加害建筑物使用人补偿后等额追偿权 | `canUsersRecourse`, `recourseAmountFen` | `art1254_recourse_after_compensation_equals_paid`, `art1254_no_recourse_when_initially_identified` |
| 第 1254 条：未核定总损失与管理人份额（`Option Nat`）保留 `none` | `directTortfeasorShareFen`, `managerEffectiveShareFen`, `possibleUsersTotalCompFen`, `uncoveredLossFen` | `art1254_unspecified_loss_preserved_none`, `art1254_unspecified_manager_share_preserved_none` |
| 第 1254 条：100,000 元损失、20 户（2 户免责）与物业 30% 责任具体算例 | `directTortfeasorShareFen`, `managerEffectiveShareFen`, `possibleUsersTotalCompFen`, `uncoveredLossFen`, `recourseAmountFen` | `art1254_identified_vs_unidentified_concrete`, `art1254_manager_safety_and_none_concrete` |

**建模边界：**本模块不建模“可能加害的建筑物使用人”的物理范围划定与“能够证明自己不是侵权人”的个案证明标准，不建模物业服务企业等建筑物管理人“必要的安全保障措施”的行业标准及责任比例裁量，亦不建模公安等机关“依法及时调查”的行政程序期限与第 1253 条建筑物搁置物、悬挂物脱落坠落责任的竞合适用。与既有 `LiabilityBoundaries.lean`、`MultipleTortfeasors.lean`、`TrafficCompensationOrder.lean` 以及同批 `AnimalLiabilityLadder`（第 1245–1247 条）条文不重叠、分工互补。

---

## 《劳动法》延长工作时间法定上限（`CnLaw/Semantics/Social/LaborContract/OvertimeHoursCap.lean`）

语料依据：`corpus/labor_law.md`（第四十一条，第 213 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 41 条：一般每日 1 小时（60 分钟）、特殊原因每日 3 小时（180 分钟）与每月 36 小时（2160 分钟）法定上限精确换算 | `minutesPerHour`, `normalDailyCapMinutes`, `specialDailyCapMinutes`, `monthlyCapMinutes`, `OvertimeReason`, `applicableDailyCapMinutes` | `art41_statutory_caps_exact` |
| 第 41 条：日上限与月上限余量守恒、超限分钟数守恒 | `remainingDailyAllowanceMinutes`, `excessDailyMinutes`, `remainingMonthlyAllowanceMinutes`, `excessMonthlyMinutes` | `art41_daily_allowance_conserved`, `art41_daily_excess_conserved`, `art41_monthly_allowance_conserved`, `art41_monthly_excess_conserved` |
| 第 41 条：协商程序、身体健康保障、三项超限违法、`Option Nat` 未核定分支与合法性全称充要条件 | `OvertimeSchedule`, `OvertimeLegality`, `proceduralPrerequisitesMet`, `healthConditionMet`, `dailyWithinCap`, `monthlyWithinCap`, `assessOvertimeLegality` | `art41_missing_daily_pending`, `art41_missing_monthly_pending`, `art41_consultation_required`, `art41_special_reason_requires_health`, `art41_general_daily_over_one_hour_unlawful`, `art41_special_daily_over_three_hours_unlawful`, `art41_monthly_over_36_hours_unlawful`, `art41_lawful_iff` |
| 第 41 条：1 小时、3 小时、36 小时法定上限两侧及 `none` 分支具体算例 | `assessOvertimeLegality`, `excessDailyMinutes`, `remainingMonthlyAllowanceMinutes`, `excessMonthlyMinutes` | `art41_general_daily_boundary_concrete`, `art41_special_daily_boundary_concrete`, `art41_monthly_and_none_concrete` |

**建模边界：**本模块不建模《劳动法》第 42 条紧急情形下不受第 41 条限制的例外情形，不建模经批准实行的综合计算工时工作制或不定时工作制（第 39 条），不建模违法延长工作时间的行政处罚（第 90 条），亦不建模生产经营需要、特殊原因及保障劳动者身体健康的个案事实认定。与既有 `CnLaw/Semantics/Social/LaborContract/Overtime.lean`（第 44 条加班工资支付标准）条文不重叠、分工互补。

---

## 《民法典》离婚经济帮助构成要件、协议优先与财产守恒（`CnLaw/Semantics/CivilCommercial/Family/DivorceEconomicAid.lean`）

语料依据：`corpus/civil_code_family.md`（第一千零九十条，第 235 行，全条逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1090 条：离婚时一方生活困难且另一方有负担能力的双重前提要件、充要条件与两态穷尽性 | `DivorceEconomicAidCase`, `aidDutyArises` | `art1090_duty_iff`, `art1090_not_divorcing_no_duty`, `art1090_no_hardship_no_duty`, `art1090_no_capacity_no_duty`, `art1090_dual_prerequisites_sufficient`, `art1090_duty_exhaustive` |
| 第 1090 条：具体办法双方协议优先、协议不成由人民法院判决及 `Option Nat` 未确定分支不静默归零 | `AidDeterminationPath`, `determinationPath`, `effectiveAidFen` | `art1090_no_duty_path`, `art1090_agreement_precedence_path`, `art1090_court_fallback_path`, `art1090_no_duty_yields_none`, `art1090_unfixed_judgment_preserved_none`, `art1090_agreement_fixes_amount`, `art1090_court_fixes_amount` |
| 第 1090 条：帮扶数额以义务方可支配财产为限及 `aidFen + remainingDisposableFen = obligorDisposableFen` 守恒 | `aidFen`, `remainingDisposableFen` | `art1090_aid_le_disposable`, `art1090_fen_conserved` |
| 第 1090 条：双重前提、协议优先、法院判决补充与 `none` 分支具体算例 | `aidDutyArises`, `determinationPath`, `effectiveAidFen`, `remainingDisposableFen` | `art1090_prerequisites_concrete`, `art1090_agreement_vs_court_concrete` |

**建模边界：**本模块不建模生活困难的个案认定标准、负担能力的财产与收入评估规则、适当帮助的具体数额裁量及非金钱帮助形式。与同批 `DivorceDamagesList`（第 1091 条过错离婚损害赔偿）分工明确，第 1090 条为无过错离婚经济帮助；同时与既有 `DivorceRegistration.lean`、`DivorceCoolingOff.lean`、`DivorceLitigation.lean`、`SpousalProperty.lean`、`SpousalJointDebt.lean` 及同批 `HiddenCommonPropertyPenalty`（第 1092 条）条文不重叠、分工互补。

---

## 《民法典》继承人以外受扶养人或扶养较多者酌情分得遗产（`CnLaw/Semantics/CivilCommercial/Succession/TestamentaryBequestDiscretion.lean`）

语料依据：`corpus/civil_code_succession.md`（第一千一百三十一条，第 83 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1131 条：继承人以外主体排除要件、依靠被继承人扶养与对被继承人扶养较多两项法定分支及细化归类 | `Art1131EligibilityBranch`, `Art1131EstateShareCase`, `isNonHeir`, `hasStatutorySupportGround`, `isEligibleForArt1131Share`, `classifyEligibility` | `art1131_eligibility_iff`, `art1131_heir_excluded`, `art1131_neither_branch_excluded`, `art1131_dependent_branch_sufficient`, `art1131_supporter_branch_sufficient`, `art1131_eligibility_exhaustive`, `art1131_classify_ineligible_iff` |
| 第 1131 条：酌情分给数额（`Option Nat` 单位：分）、未确定数额保持 `none` 及 `allottedShareFen + remainingEstateFen = netEstateFen` 守恒 | `allottedShareOptFen`, `allottedShareFen`, `remainingEstateFen` | `art1131_ineligible_yields_none`, `art1131_unfixed_allotment_preserved_none`, `art1131_eligible_preserves_within_estate`, `art1131_allotment_capped_by_estate`, `art1131_fen_conserved`, `art1131_ineligible_leaves_estate_intact` |
| 第 1131 条：两项分支、继承人排除、`none` 分支与遗产净额上限具体算例 | `isEligibleForArt1131Share`, `classifyEligibility`, `allottedShareOptFen`, `remainingEstateFen` | `art1131_two_branches_concrete`, `art1131_exclusions_and_none_concrete`, `art1131_cap_concrete` |

**建模边界：**本模块不建模依靠扶养或扶养较多的个案事实认定标准、适当遗产比例裁量及多名请求人并存时的内部顺位与分配。与既有 `Succession/Basic.lean`（第 1125–1128 条法定继承顺位与份额核算引擎）及同批 `ReservedShareHeirs`（第 1141 条法定继承人必留份）分工明确，第 1131 条仅面向继承人以外之人且属酌情分给规则；同时与既有 `EstateDebts.lean`、`LegacyAcceptance.lean`、`WillFormalityRequirements.lean` 及同批 `EstatePartitionFirst` 条文不重叠、分工互补。

---

## 《社会保险法》基本养老金累计缴费满十五年条件与衔接路径（`CnLaw/Semantics/Social/Pension/PensionFifteenYearThreshold.lean`）

语料依据：`corpus/social_insurance_law.md`（第十六条，第 69–71 行，全条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 16 条：15 年精确折合 180 个月、不足十五年差额守恒、补足后恰满 180 个月及已满 180 个月差额归零 | `monthsPerYear`, `minimumContributionYears`, `minimumContributionMonths`, `shortfallMonthsTo15Years`, `excessMonthsOver15Years`, `meetsFifteenYearRequirement`, `totalMonthsAfterMakeup` | `art16_fifteen_years_eq_180_months`, `art16_shortfall_conserved`, `art16_makeup_reaches_180_months`, `art16_met_shortfall_zero` |
| 第 16 条第一款、第二款：参保、达到法定退休年龄、`Option Nat` 未核定月数、按月领取充要条件及不足十五年两条法定衔接路径 | `AlternativePath`, `PensionEntitlementOutcome`, `BasicPensionCase`, `assessArt16Entitlement`, `resolvesToMonthlyBasicPension` | `art16_not_enrolled_bars_entitlement`, `art16_under_retirement_age_defers`, `art16_unspecified_months_pending`, `art16_full_180_months_monthly_pension`, `art16_under_180_months_shortfall_options`, `art16_monthly_pension_iff`, `art16_continue_paying_yields_monthly_pension`, `art16_transfer_to_resident_not_employee_monthly`, `art16_shortfall_paths_exhaustive` |
| 第 16 条：179 个月与 180 个月、未达法定退休年龄、未参保及 `none` 分支具体算例 | `assessArt16Entitlement`, `totalMonthsAfterMakeup`, `resolvesToMonthlyBasicPension`, `shortfallMonthsTo15Years` | `art16_179_vs_180_months_concrete`, `art16_age_enrollment_and_none_concrete` |

**建模边界：**本模块严格依据《社会保险法》（2018 年修正版）第 16 条原文建模；2024 年全国人大常委会关于实施渐进式延迟法定退休年龄的决定（自 2030 年 1 月 1 日起逐步提高最低缴费年限至二十年）属第 16 条原文之外的新增改革规则，本模块不予建模。本模块亦不建模法定退休年龄的具体核定、视同缴费年限认定、基本养老金计发公式及城乡居民养老保险衔接细则。与既有 `CnLaw/Semantics/Social/Pension/` 下 `BenefitLocation.lean`、`EmployeePensionPaymentMonths.lean`、`FlexibleRetirement.lean`、`SystemTransition.lean` 及年金/个人养老金模块条文不重叠、分工互补。

---

## 《民法典》遗产管理人顺位、职责、过错责任与报酬（`CnLaw/Semantics/CivilCommercial/Succession/EstateAdministrator.lean`）

语料依据：`corpus/civil_code_succession.md`（第一千一百四十五条至第一千一百四十九条，第 137–157 行，全条逐字引用）。本专题为现行规则正面实现核验（18 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1145–1146 条：遗产管理人四级法定顺位（遗嘱执行人、继承人推选、继承人共同担任、民政部门或村民委员会）及争议时申请法院指定 | `AdministratorRole`, `rolePriorityRank`, `AdministratorSelectionInput`, `determineStatutoryAdministrator`, `canApplyCourtDesignation` | `art1145_executor_first`, `art1145_heirs_elected_second`, `art1145_joint_heirs_third`, `art1145_public_agency_fourth`, `art1145_roles_exhaustive`, `art1146_dispute_enables_court_application` |
| 第 1147 条：遗产管理人六项法定职责清单编号覆盖与互斥性 | `AdministratorDuty`, `dutyItemNumber`, `allAdministratorDuties` | `art1147_six_duties_conserved`, `art1147_duty_item_injective` |
| 第 1148 条：故意或者重大过失致损承担民事责任，排除一般过失与未致损情形 | `FaultDegree`, `isQualifyingFault`, `AdministratorLiabilityCase`, `isAdministratorLiable` | `art1148_intent_with_harm_liable`, `art1148_gross_negligence_with_harm_liable`, `art1148_ordinary_negligence_not_liable`, `art1148_no_harm_not_liable`, `art1148_liability_iff` |
| 第 1149 条：依法或依约定获得报酬（`Option Nat` 单位：分）、未确定保持 `none` 及遗产总额守恒 | `AdministratorRemunerationCase`, `payableRemunerationOptFen`, `payableRemunerationFen`, `estateAfterRemunerationFen` | `art1149_unspecified_fee_preserved_none`, `art1149_fee_within_estate_preserved`, `art1149_remuneration_fen_conserved` |
| 第 1145–1149 条：四级顺位、争议指定、过错责任与报酬核算具体算例 | `determineStatutoryAdministrator`, `canApplyCourtDesignation`, `isAdministratorLiable`, `payableRemunerationOptFen`, `estateAfterRemunerationFen` | `art1145_art1146_cascade_concrete`, `art1148_art1149_liability_and_fee_concrete` |

**建模边界：**本模块不建模民政部门与村民委员会之间的城乡管辖分工、人民法院指定遗产管理人的裁量标准、故意与重大过失的个案事实认定及报酬费率裁量。与既有 `Succession/Basic.lean`、`EstateDebts.lean`、`LegacyAcceptance.lean`、`WillFormalityRequirements.lean` 及同批 `EstatePartitionFirst`、`ReservedShareHeirs`、`TestamentaryBequestDiscretion` 条文不重叠、分工互补；与既有 `PerformanceDeposit.lean` 亦无重叠（该模块仅在提存通知对象中提及遗产管理人称谓）。

---

## 《民法典》精神损害赔偿双轨构成要件与数额守恒（`CnLaw/Semantics/CivilCommercial/Tort/MoralDamages.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千一百八十三条，第 63–65 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1183 条第 1 款：自然人人身权益路径（一般过失充分、各过错档位均成立）与双轨互斥性 | `VictimType`, `InfringedInterest`, `FaultDegree`, `MoralDamagesTrack`, `eligibleTrack1`, `classifyMoralDamages` | `art1183_tracks_mutually_exclusive`, `art1183_p1_ordinary_negligence_sufficient`, `art1183_p1_any_fault_sufficient` |
| 第 1183 条第 2 款：具有人身意义的特定物路径（须故意或重大过失，一般过失及无过错不成立） | `isIntentOrGrossNegligence`, `eligibleTrack2` | `art1183_p2_intent_or_gross_negligence_eligible`, `art1183_p2_ordinary_negligence_barred` |
| 第 1183 条：法人与非法人组织排除、普通财产排除、严重精神损害要件、全称充要条件与归类一致性 | `isNaturalPerson`, `MoralDamagesCase`, `canClaimMoralDamages` | `art1183_legal_person_barred`, `art1183_ordinary_property_barred`, `art1183_serious_distress_required`, `art1183_claim_right_iff`, `art1183_classify_sound` |
| 第 1183 条：请求数额上限（`Option Nat` 单位：分）、未主张数额保留 `none` 与支持额+差额分守恒 | `recoverableClaimCeilingFen`, `awardedMoralDamagesFen`, `unrecoveredClaimFen`, `awardedOrZeroFen`, `unrecoveredOrZeroFen` | `art1183_unspecified_amount_preserved_none`, `art1183_barred_claim_yields_none`, `art1183_valid_claim_preserves_ceiling`, `art1183_fen_conservation` |
| 第 1183 条：第一款人身权益与第二款特定物两则具体算例 | `classifyMoralDamages`, `canClaimMoralDamages`, `awardedMoralDamagesFen`, `unrecoveredClaimFen` | `art1183_track1_and_legal_person_concrete`, `art1183_track2_fault_boundary_concrete` |

**建模边界：**本模块不建模“严重精神损害”的个案事实认定标准、“具有人身意义的特定物”的司法识别、故意与重大过失及一般过失的证据评价，亦不建模精神损害赔偿具体数额的自由裁量及违约责任项下精神损害赔偿竞合（第 996 条）。与既有 `LiabilityBoundaries.lean`（第 1176、1198、1217 条）及 `PersonalInjuryDamages.lean`（人身损害财产性赔偿计算）条文不重叠、分工互补。

---

## 《民法典》新闻报道与舆论监督名誉权免责抗辩及合理核实义务六项因素（`CnLaw/Semantics/CivilCommercial/PersonalityRights/ReputationNewsDefense.lean`）

语料依据：`corpus/civil_code_personality.md`（第一千零二十五条、第一千零二十六条，第 137–157 行，全条逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1025 条第（一）至（三）项：三项法定除外情形编号、互斥性与触发/未触发计数守恒 | `DisqualifyingException`, `exceptionItemNumber`, `allDisqualifyingExceptions`, `ExceptionProfile`, `item2Triggered`, `triggeredExceptionCount`, `untriggeredExceptionCount` | `art1025_three_exceptions_conserved`, `art1025_exception_item_injective`, `art1025_exception_partition_conserved` |
| 第 1026 条第（一）至（六）项：合理核实义务六项考量因素编号、互斥性、计数守恒与全六项审查充要条件 | `VerificationFactor`, `factorItemNumber`, `allVerificationFactors`, `VerificationFactorsConsidered`, `consideredFactorCount`, `unconsideredFactorCount`, `allSixFactorsConsidered` | `art1026_six_factors_conserved`, `art1026_factor_item_injective`, `art1026_factor_partition_conserved`, `art1026_all_factors_iff_count_six` |
| 第 1025 条：公共利益与新闻报道/舆论监督前提、三项除外逐项排除免责及全称充要条件 | `NewsDefenseCase`, `qualifiesForDefensePremise`, `hasAnyDisqualifyingException`, `isExemptFromCivilLiability` | `art1025_public_interest_required`, `art1025_news_or_supervision_required`, `art1025_item1_fabrication_strips_immunity`, `art1025_item2_unverified_untrue_strips_immunity`, `art1025_item3_insult_strips_immunity`, `art1025_immunity_iff` |
| 第 1025 条：损害赔偿敞口（`Option Nat` 单位：分）、未主张数额保留 `none` 与免责清零敞口 | `exposedClaimCeilingFen` | `art1025_unspecified_damages_preserved_none`, `art1025_immune_bars_damages_exposure` |
| 第 1025、1026 条：免责与三项除外算例、六项因素完整与缺项算例 | `isExemptFromCivilLiability`, `exposedClaimCeilingFen`, `allSixFactorsConsidered`, `consideredFactorCount` | `art1025_art1026_immunity_and_exceptions_concrete`, `art1026_six_factors_concrete` |

**建模边界：**本模块不建模“公共利益”的实体边界、“严重失实”的事实认定、“侮辱性言辞”的语义评价，亦不建模第 1026 条六项考量因素在个案中的综合权衡与举证责任分配，不建模文学艺术作品名誉侵权（第 1027 条）、媒体更正删除义务（第 1028 条）及信用评价异议（第 1029 条）。与既有 `PortraitLicence.lean`（第 1022–1023 条）及 `PersonalNotice.lean` 条文不重叠、分工互补。

---

## 《民法典》逾期承诺与承诺内容变更效力（`CnLaw/Semantics/CivilCommercial/Contracts/AcceptanceLateChangeRules.lean`）

语料依据：`corpus/civil_code_contracts.md`（第四百八十六条至第四百八十九条，第 119–125 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 488 条：实质性变更八项明文要素编号、互斥性与已变更/未变更计数守恒 | `SubstantialChangeItem`, `substantialItemNumber`, `allSubstantialItems`, `SubstantialChangeProfile`, `changedItemCount`, `unchangedItemCount`, `hasSubstantialChange` | `art488_eight_substantial_items_conserved`, `art488_item_number_injective`, `art488_change_partition_conserved`, `art488_has_substantial_iff_count_pos` |
| 第 486–487 条：逾期发出、通常不能及时到达、正常传达迟到及发出日/到达日 `Option Nat` 缺失分支 | `LateAcceptanceInput`, `AcceptanceLegalEffect`, `evalLateAcceptance` | `art486_missing_dispatch_returns_none`, `art486_missing_arrival_returns_none`, `art486_late_dispatch_default_new_offer`, `art486_late_dispatch_cured_by_notice`, `art486_normally_untimely_default_new_offer`, `art487_external_delay_default_effective`, `art487_external_delay_rejected_by_notice` |
| 第 488–489 条：实质性变更为新要约、非实质性变更有效且以承诺为准及反对/禁止变更排除 | `ContentModificationInput`, `ContractTermsSource`, `evalContentModification` | `art488_each_substantial_item_yields_new_offer`, `art489_non_substantial_effective_as_accepted`, `art489_objection_or_prohibition_bars_effectiveness` |
| 第 486–489 条：时效规则与内容变更规则具体算例 | `evalLateAcceptance`, `evalContentModification` | `art486_art487_timing_concrete`, `art488_art489_content_change_concrete` |

**建模边界：**本模块不建模“及时通知”“及时表示反对”“按照通常情形能够及时到达”及“等”字兜底的个案事实认定标准，亦不建模同一日内时分秒先后次序。与既有 `FormationTiming.lean`、`OfferWithdrawalPriority.lean`、`Termination.lean`（第 563–566 条）及 `Payment.lean` 条文不重叠、分工互补。

---

## 《民法典》买卖合同标的物风险负担与交付转移（`CnLaw/Semantics/CivilCommercial/Contracts/RiskTransferDelivery.lean`）

语料依据：`corpus/civil_code_contracts.md`（第六百零四条至第六百零七条，第 581–589 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 604–607 条：损失分摊守恒、风险主体互斥与 `Option Nat` 缺失日期保留分支 | `RiskBearer`, `SaleRiskScenario`, `RiskTransferCase`, `riskTransferDay`, `riskBearer`, `sellerLossFen`, `buyerLossFen` | `risk_loss_conservation`, `risk_bearer_exclusive`, `risk_missing_loss_day_returns_none`, `risk_missing_transfer_day_returns_none` |
| 第 604 条：交付前出卖人承担、交付后买受人承担及法律另有规定或当事人另有约定优先 | `riskBearer` | `art604_before_delivery_seller_bears`, `art604_on_or_after_delivery_buyer_bears`, `art604_special_agreement_overrides` |
| 第 605 条：因买受人原因未按约定期限交付，自违反约定时起由买受人承担 | `riskBearer` | `art605_from_buyer_breach_buyer_bears`, `art605_before_buyer_breach_seller_bears` |
| 第 606 条：出卖在途标的物自合同成立时起由买受人承担及另有约定优先 | `riskBearer` | `art606_in_transit_from_formation_buyer_bears`, `art606_in_transit_special_agreement_overrides` |
| 第 607 条第 1–2 款：按约定交付承运人及未约定地点需运输交付第一承运人后风险转移 | `riskBearer` | `art607_agreed_carrier_handover_buyer_bears`, `art607_first_carrier_handover_buyer_bears`, `art607_before_carrier_handover_seller_bears` |
| 第 604–607 条：100,000 元标的物交付、违约、在途与承运人交付具体算例 | `riskBearer`, `sellerLossFen`, `buyerLossFen` | `art604_art605_delivery_and_breach_concrete`, `art606_art607_transit_and_carrier_concrete` |

**建模边界：**本模块不建模“因买受人的原因”“标的物需要运输”的事实认定、在途标的物出卖人明知毁损未告知的司法解释例外、第 608–610 条未受领或拒收风险规则及同一日内时分秒先后次序。与既有 `InstallmentSaleTermination.lean`（第 634 条）、`RetentionOfTitleSale.lean`（第 641–643 条）、`SaleInspectionPeriod.lean`（第 620–623 条）及同批 `TrialSaleRules`（第 638–640 条）条文不重叠、分工互补。

---

## 《民法典》试用买卖视为购买、使用费与试用期风险（`CnLaw/Semantics/CivilCommercial/Contracts/TrialSaleRules.lean`）

语料依据：`corpus/civil_code_contracts.md`（第六百三十八条至第六百四十条，第 663–669 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 638 条第 2 款：支付部分价款、出卖、出租、设立担保物权四类明文行为编号与计数守恒 | `DeemedPurchaseAct`, `deemedActNumber`, `allDeemedActs`, `DeemedPurchaseConduct`, `establishedConductCount`, `unestablishedConductCount` | `art638_four_conducts_conserved`, `art638_conduct_partition_conserved`, `art638_each_deemed_conduct_triggers_purchase` |
| 第 638 条第 1 款：试用期内购买/拒绝选择权、期满沉默视为购买与 `Option Nat` 评估日缺失分支 | `BuyerExpression`, `TrialPurchaseStatus`, `TrialSaleCase`, `trialEndDay`, `isWithinTrialPeriod`, `evalTrialPurchaseStatus` | `art638_missing_eval_day_returns_none`, `art638_within_trial_express_purchase`, `art638_within_trial_express_refusal`, `art638_within_trial_silence_pending`, `art638_after_expiry_silence_deemed_purchase` |
| 第 639 条：标的物使用费无约定或约定不明确时出卖人无权请求支付及明确约定保留 | `UsageFeeAgreement`, `sellerCanClaimUsageFee`, `claimableUsageFeeFen` | `art639_no_agreement_bars_usage_fee`, `art639_unclear_agreement_bars_usage_fee`, `art639_clear_agreement_preserves_usage_fee` |
| 第 640 条：试用期内毁损灭失风险由出卖人承担、缺失发生日 `none` 分支与损失守恒 | `TrialRiskBearer`, `trialPeriodRiskBearer`, `sellerTrialLossFen`, `buyerTrialLossFen` | `art640_missing_loss_day_returns_none`, `art640_within_trial_risk_on_seller`, `art640_trial_loss_conservation` |
| 第 638–640 条：30 日试用期、2,000 元使用费与 50,000 元标的物风险具体算例 | `evalTrialPurchaseStatus`, `claimableUsageFeeFen`, `trialPeriodRiskBearer` | `art638_expiry_and_conduct_concrete`, `art639_art640_usage_fee_and_risk_concrete` |

**建模边界：**本模块不建模“约定不明确”能否通过合同解释补正、试用期内“等行为”的个案扩张认定、第 637 条未约定试用期限的补缺规则及成立购买后的所有权与风险衔接。与既有 `RetentionOfTitleSale.lean`（第 641–643 条）、`InstallmentSaleTermination.lean`（第 634 条）及同批 `RiskTransferDelivery`（第 604–607 条）条文不重叠、分工互补。

---

## 《女职工劳动保护特别规定》流产产假天数（`CnLaw/Semantics/Social/LaborContract/AbortionLeaveDays.lean`）

语料依据：`corpus/women_workers_protection.md`（第 2 条、第 7 条第 2 款，第 13 行、第 31 行，逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 7 条第 2 款：未满 4 个月（15 天）与满 4 个月（42 天）分档、单调性与取值范围 | `AbortionLeaveTier`, `tierDays`, `classifyAbortionTier`, `entitledDays` | `art7_2_tier_under_four_iff`, `art7_2_under_four_months_fifteen`, `art7_2_four_months_or_more_fortytwo`, `art7_2_three_vs_four_months_exact`, `art7_2_entitled_days_monotone`, `art7_2_entitled_days_two_values`, `art7_2_entitled_days_bounds` |
| 第 2 条、第 7 条第 2 款：适用范围、流产事实与孕月 `Option` 缺失保留及不适用判定 | `AbortionLeaveInput`, `AbortionLeaveOutcome`, `evalAbortionLeave` | `art7_2_missing_scope_returns_none`, `art7_2_missing_abortion_fact_returns_none`, `art7_2_missing_months_returns_none`, `art7_2_out_of_scope_not_applicable`, `art7_2_no_abortion_not_applicable`, `art7_2_confirmed_entitled_exact` |
| 第 7 条第 2 款：已休与剩余产假天数守恒及超休不推断 | `splitTakenRemaining` | `art7_2_taken_remaining_conserved`, `art7_2_over_taken_returns_none` |
| 第 2 条、第 7 条第 2 款：具体算例（两档、缺失、不适用与拆算守恒） | `evalAbortionLeave`, `splitTakenRemaining` | `art7_2_concrete_tiers_and_none`, `art7_2_concrete_split_conservation` |

**建模边界：**本模块不建模第 8 条生育津贴及医疗费用、地方延长产假及流产与孕周医学事实认定。与既有 `MaternityLeave.lean`（第 7 条第 1 款生育产假）条文不重叠、分工互补。

---

## 《工伤保险条例》丧葬补助金与一次性工亡补助金（`CnLaw/Semantics/Social/WorkInjury/DeathLumpSum.lean`）

语料依据：`corpus/work_injury_regulation_articles_39_41.md`（第 39 条第 1 款第（一）（三）项，第 9、11、15 行，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 39 条第 1 款第（一）（三）项：6 倍丧葬补助金、20 倍一次性工亡补助金及合并总额守恒无重算 | `funeralGrantFen`, `oneTimeDeathGrantFen`, `DeathLumpSumResult`, `evalDeathLumpSum` | `art39_funeral_exact`, `art39_one_time_exact`, `art39_combined_total_conserved`, `art39_no_double_counting` |
| 第 39 条第 1 款第（一）（三）项：单调性、线性增量与严格正性 | `funeralGrantFen`, `oneTimeDeathGrantFen` | `art39_funeral_monotone`, `art39_one_time_monotone`, `art39_combined_monotone`, `art39_funeral_linear_increment`, `art39_one_time_linear_increment`, `art39_positive_params_yield_positive_grants` |
| 第 39 条第 1 款：因工死亡认定与年度统计参数 `Option` 缺失保留及非因工死亡不适用 | `DeathLumpSumInput`, `DeathLumpSumOutcome`, `evalDeathLumpSum` | `art39_missing_death_fact_returns_none`, `art39_non_work_death_not_applicable`, `art39_missing_wage_returns_none`, `art39_missing_income_returns_none` |
| 第 39 条第 1 款第（一）（三）项：具体金额算例与负例见证 | `evalDeathLumpSum`, `evalFuneralGrantOnly`, `evalOneTimeDeathGrantOnly` | `art39_concrete_lump_sum_example`, `art39_concrete_negative_none_and_increment` |

**建模边界：**年度统计参数全部外置输入，金额单位为分；本模块不建模第（二）项供养亲属抚恤金、第 39 条第 2 款与第 3 款伤残职工死亡转待遇、第 41 条下落不明预支及因工死亡认定事实。与既有 `SurvivorPension.lean` 条文分项不重叠、分工互补。

---

## 《社会保险法》第 60 条缴费义务与外置上下限参数化基数核定（`CnLaw/Semantics/Social/SocialInsurance/BaseBounds.lean`）

语料依据：`corpus/social_insurance_law.md`（第 60 条，第 291、293 行，逐字引用）；缴费基数 60%/300% 上下限明确标注为经办核定参数外置输入，非第 60 条字面文本。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 60 条第 1–2 款：不可抗力缓缴限制、灵活就业直接缴费路径与用人单位四项义务核定 | `ContributorCategory`, `PaymentChannel`, `statutoryPaymentChannel`, `evalDeferralPermission`, `Art60EmployerDutyInput`, `evalEmployerDuties` | `art60_deferral_prohibited_without_statutory_ground`, `art60_deferral_permitted_with_statutory_ground`, `art60_deferral_none_returns_none`, `art60_flexible_workers_direct_channel`, `art60_missing_any_duty_fact_returns_none`, `art60_full_performance_compliant`, `art60_unpaid_without_ground_noncompliant`, `art60_missing_withholding_or_disclosure_noncompliant` |
| 外置经办参数（60%/300% 一般化）：精确整数交叉相乘基数上下限闭区间守恒、分段精确性与单调性 | `BaseBoundsParams`, `BaseZone`, `floorScaled100`, `ceilingScaled100`, `wageScaled100`, `classifyBaseZone`, `effectiveBaseScaled100`, `evalContributionBase` | `base_invalid_bounds_returns_none`, `base_missing_wage_returns_none`, `base_clamped_within_floor_and_ceiling`, `base_below_floor_lifts_to_floor`, `base_within_bounds_preserves_wage`, `base_above_ceiling_caps_at_ceiling`, `base_monotone_in_wage` |
| 第 60 条与外置 60%/300% 参数具体算例 | `evalContributionBase`, `evalEmployerDuties` | `base_concrete_60_300_boundaries`, `art60_concrete_compliance_and_deferral` |

**建模边界：**本模块明确将 60%/300% 标注为经办核定外置参数输入，不伪造为第 60 条字面；不建模各险种具体费率、省级社平工资取值及不可抗力个案认定。与既有 `Arrears.lean`（第 86 条）及 `Assessment.lean`（第 62 条）条文不重叠、分工互补。

---

## 《道路交通事故损害赔偿解释》第 12、14、15 条财产损失清单与交强险赔付追偿（`CnLaw/Semantics/CivilCommercial/Tort/TrafficPropertyCompulsory.lean`）

语料依据：`corpus/traffic_accident_interp1.md`（第 12、14、15 条，第 49–57、65、67–75 行，逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 12 条：四项财产损失清单编号单射、总额守恒、经营/非经营互斥、维修费单调性与缺失保留 | `PropertyLossCategory`, `categoryNumber`, `allPropertyLossCategories`, `Art12PropertyInput`, `PropertyLossBreakdown`, `evalArt12PropertyLoss` | `art12_four_categories_conserved`, `art12_category_number_injective`, `art12_total_conserved`, `art12_commercial_excludes_substitute`, `art12_noncommercial_excludes_downtime`, `art12_missing_commercial_status_returns_none`, `art12_total_monotone_in_repair` |
| 第 14 条：允许驾驶人致投保人损害交强险限额内赔付、本车上人员除外与缺失保留 | `Art14PolicyholderDamageInput`, `Art14Outcome`, `evalArt14` | `art14_onboard_policyholder_excluded`, `art14_unpermitted_driver_excluded`, `art14_permitted_offboard_capped`, `art14_missing_facts_returns_none` |
| 第 15 条：三类特定违法情形第三人人身损害限额内赔付、追偿权等额封顶与实际赔偿日起算时效 | `Art15Misconduct`, `Art15SpecialAdvanceInput`, `Art15Result`, `Art15Outcome`, `evalArt15` | `art15_no_personal_injury_not_covered`, `art15_missing_injury_or_misconduct_returns_none`, `art15_subrogation_equals_payable_and_capped`, `art15_subrogation_start_day_matches_actual_payout` |
| 第 12、14、15 条：具体算例 | `evalArt12PropertyLoss`, `evalArt14`, `evalArt15` | `art12_art14_concrete_examples`, `art15_concrete_three_misconducts_and_subrogation` |

**建模边界：**金额统一以整数分计量，交强险责任限额为外置参数；本模块不建模伤残等级评定、交警事故责任比例认定、合理停运损失或替代交通费数额裁量及诉讼时效中止中断。与既有 `TrafficCompensationOrder.lean`、`TrafficRecovery.lean`、`TrafficVictimReservation.lean` 条文不重叠、分工互补。

---

## 生态环境侵权惩罚性赔偿构成要件、二倍一般上限与清偿顺位（`CnLaw/Semantics/CivilCommercial/Tort/EcologicalPunitiveDamages.lean`）

语料依据：`corpus/civil_code_tort.md`（第一千二百三十二条，第 215 行）及 `corpus/ecological_punitive_interp.md`（第三条、第四条、第八条至第十一条，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 解释第 3 条第 2 款：前案未提请求诉讼终结后另行起诉不予受理 | `PunitiveElements`, `evaluatePunitive` | `art3_subsequent_suit_inadmissible` |
| 民法典第 1232 条、解释第 4 条：违法、故意、严重后果三项要件齐备性 | `elementsSatisfied`, `evaluatePunitive` | `art4_all_three_elements_required`, `art4_missing_any_element_not_eligible` |
| 解释第 8 条第 1 款、第 11 条：私益与公益双轨计算基数及未核定 `Option Nat` 保留 | `ClaimTrack`, `BaseLoss`, `calcBaseFen` | `art8_private_base_exact`, `art8_private_missing_loss_pending`, `art11_public_interest_base_exact` |
| 解释第 9 条第 1 款、第 2 款：二倍一般上限及行政罚款、刑事罚金不免责但可综合考虑 | `generalCapFen`, `withinGeneralCap`, `adminOrCriminalFineExempts`, `canConsiderPriorFine` | `art9_general_cap_is_double_base`, `art9_fine_never_exempts_punitive`, `art9_fine_recorded_for_consideration` |
| 解释第 10 条第 1 款、第 2 款：财产不足时“其他民事责任 → 惩罚性赔偿 → 行政刑事责任”顺位与金额守恒 | `WaterfallResult`, `allocateExecutionAssets` | `art10_waterfall_asset_conservation`, `art10_other_civil_priority_over_punitive`, `art10_civil_priority_over_admin_criminal`, `art10_waterfall_no_overpayment`, `art10_sufficient_assets_full_satisfaction` |
| 解释第 3–4、8–10 条：二倍上限两侧 1 分分化、罚款不免责及三段清偿顺位具体算例 | `evaluatePunitive`, `allocateExecutionAssets` | `art9_cap_and_fine_concrete`, `art10_waterfall_priority_concrete` |

**建模边界：**本模块不建模生态环境修复费用评估与鉴定事实，不建模解释第 5 条法律、法规与规章的规范检索、第 6 条故意与第 7 条严重后果的综合事实判断、第 9 条二倍一般上限以内的酌定倍数与罚金综合考量幅度，亦不建模第 12 条海洋生态环境侵权另行规定。

---

## 生态环境数人侵权责任分担、总额守恒与内部追偿（`CnLaw/Semantics/CivilCommercial/Tort/EcologicalTortConcurrent.lean`）

语料依据：`corpus/ecological_tort_interp.md`（第五条至第十一条、第二十三条、第二十四条，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 5–7、9–11 条：数人侵权人数前提及分别侵权、物质相互作用、帮助行为责任形态分流 | `ConcurrentPattern`, `AssistanceFault`, `LiabilityRegime`, `classifyRegime` | `single_actor_not_concurrent`, `art5_each_sufficient_joint`, `art6_each_insufficient_proven_proportionate`, `art6_unproven_insufficiency_joint`, `art7_mixed_regime`, `art9_chemical_interaction_joint`, `art10_11_assistance_fault_ladder` |
| 第 7 条第 2 款：混合情形共同损害与独占损害守恒及被侵权人受偿上限 | `art7OverlapExposureFen`, `art7ExclusiveHarmFen`, `art7VictimCappedRecoveryFen` | `art7_overlap_exclusive_conservation`, `art7_recovery_capped_by_total_harm` |
| 第 8 条：先行损害举证减免守恒、未举证不减免及未核定 `Option Nat` 保留 | `art8RemainingLiabilityFen` | `art8_proven_prior_harm_conservation`, `art8_unproven_no_reduction`, `art8_proven_unspecified_prior_preserves_none` |
| 第 23、24 条：按份交叉相乘核验、补偿性连带追偿归位与惩罚性赔偿禁止追偿 | `proportionalShareExact`, `recourseAmountFen` | `art23_punitive_recourse_barred`, `art23_compensatory_recourse_restores_shares` |
| 第 5–11、23–24 条：多场景分流、受偿封顶、先行减免与追偿对比具体算例 | `classifyRegime`, `art7VictimCappedRecoveryFen`, `art8RemainingLiabilityFen`, `recourseAmountFen` | `art5_to_11_regime_and_art7_8_concrete`, `art23_recourse_and_punitive_bar_concrete` |

**建模边界：**与既有 `Tort/MultipleTortfeasors.lean`（《民法典》一般数人侵权第 1168、1170–1172 条）条文正交、分工互补；不建模生态环境修复方案选择、污染物种类浓度排放量鉴定与第 24 条各裁量因素的具体权重。

---

## 《企业破产法》重整/和解减免债务豁免与破产程序终结（`CnLaw/Semantics/CivilCommercial/Bankruptcy/DischargeRemainder.lean`）

语料依据：`corpus/enterprise_bankruptcy_law.md`（第四十三条第四款、第九十四条、第一百零六条、第一百二十条，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 94 条、第 106 条：重整计划与和解协议执行完毕免责、未完毕不免责及双轨对称 | `DebtReliefTrack`, `PlanExecutionStatus`, `DebtReliefCase`, `evaluateDebtDischarge` | `art94_reorg_completed_discharges_reduced`, `art106_compromise_completed_discharges_reduced`, `art94_art106_incomplete_no_discharge`, `art94_art106_track_symmetry` |
| 第 94 条、第 106 条：减免债务守恒、原债务总额守恒及未核定 `Option Nat` 保留 | `DischargeBreakdown`, `evaluateDebtDischarge` | `art94_art106_reduction_conservation`, `art94_art106_total_debt_conservation`, `art94_art106_unspecified_amount_preserves_none` |
| 第 43 条第 4 款、第 120 条第 1、2 款：财产不足破产费用、无财产可供分配、最后分配完结且提交报告提请终结 | `TerminationPetitionInput`, `isInsufficientForExpenses`, `administratorMustPetitionTermination` | `art43_insufficient_for_expenses_triggers_termination`, `art43_exact_expenses_not_insufficient`, `art120_no_distributable_assets_triggers_termination`, `art120_final_distribution_requires_report` |
| 第 43 条第 4 款、第 120 条第 3 款：十五日裁定期间（次日起算闭区间）与终结公告义务 | `courtRulingWithin15Days`, `announcementRequiredOnTermination` | `art43_120_ruling_deadline_excludes_request_day`, `art43_120_ruling_deadline_bounds`, `art43_120_termination_requires_announcement` |
| 第 43、94、106、120 条：减免豁免、费用不足 1 分分化与十五日闭区间具体算例 | `evaluateDebtDischarge`, `administratorMustPetitionTermination`, `courtRulingWithin15Days` | `art94_art106_discharge_concrete`, `art43_120_termination_and_15day_concrete` |

**建模边界：**与既有 `Bankruptcy/Basic.lean`、`Compromise.lean`、`ReorganizationPlan.lean` 及 `SupplementaryFiling.lean` 条文正交、分工互补；不建模未申报债权补充分配（第 56 条）、破产程序终结后二年内追加分配（第 123 条）及保证人和其他连带债务人继续承担清偿责任的例外（第 92 条第 3 款、第 101 条、第 124 条）；个案适用的十五日期间末日休假日顺延须另行核定。

---

## 《企业破产法》破产无效行为与管理人追回权（`CnLaw/Semantics/CivilCommercial/Bankruptcy/VoidActs.lean`）

语料依据：`corpus/enterprise_bankruptcy_law.md`（第三十三条、第三十四条、第一百二十八条，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 33 条：涉及债务人财产要件、逃避债务隐匿转移、虚构或承认不真实债务及无追溯期限限制 | `DebtorPropertyActKind`, `VoidActRecord`, `isVoidAct` | `art33_requires_debtor_property`, `art33_item1_conceal_transfer_evasion_void`, `art33_item1_without_evasion_not_void`, `art33_item2_fabricated_debt_void`, `art33_item2_untrue_debt_void`, `art33_no_lookback_period_limit` |
| 第 34 条：管理人追回权、可追回金额核定、未核定 `Option Nat` 保留及破产财产回填守恒 | `administratorHasRecoveryRight`, `recoverableAmountFen`, `EstateRestoration`, `applyRecovery` | `art34_void_act_triggers_recovery`, `art34_non_void_no_art33_recovery`, `art34_recovery_amount_exact`, `art34_non_void_recovery_zero`, `art34_unspecified_property_preserves_none`, `art34_estate_restoration_conservation` |
| 第 128 条：损害债权人利益时法定代表人和其他直接责任人员赔偿责任 | `responsiblePersonnelLiable` | `art128_responsible_personnel_liability`, `art128_no_harm_no_personal_liability` |
| 第 33、34、128 条：受理日前 1,000 日转移财产追回、财产回填与责任人员赔偿具体算例 | `isVoidAct`, `recoverableAmountFen`, `applyRecovery`, `responsiblePersonnelLiable` | `art33_34_evasion_and_no_lookback_concrete`, `art34_128_restoration_and_liability_concrete` |

**建模边界：**与既有 `Bankruptcy/Basic.lean`（第 31、32 条可撤销行为）条文正交、分工互补；不建模“为逃避债务”主观恶意的举证责任与事实认定、虚构债务的会计审计事实、第 123 条破产程序终结后二年内追加分配及执行回转程序。

---

## 《企业破产法》涉外破产域外效力与承认执行要件（`CnLaw/Semantics/CivilCommercial/Bankruptcy/CrossBorder.lean`）

语料依据：`corpus/enterprise_bankruptcy_law.md`（第五条，第 19–21 行，全条逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 5 条第 1 款：我国破产程序域外效力、未开始/境外财产 `none` 保留与总财产守恒 | `DomesticBankruptcyEstate`, `extraterritorialEffectApplies`, `totalEffectiveEstateFen` | `art5_para1_extraterritorial_iff`, `art5_para1_uncommenced_no_estate`, `art5_para1_unknown_foreign_preserves_none`, `art5_para1_total_estate_conserved` |
| 第 5 条第 2 款：程序前提、国际条约或互惠依据及四项否决事由计数守恒与充要条件 | `ReviewBasis`, `VetoAssessment`, `ForeignRulingCase`, `RecognitionOutcome`, `triggeredVetoCount`, `clearVetoCount`, `evalForeignRuling` | `art5_para2_veto_partition_conserved`, `art5_para2_no_veto_iff_count_zero`, `art5_para2_procedural_missing_unrecognized`, `art5_para2_no_treaty_no_reciprocity_refused`, `art5_para2_treaty_satisfies_basis`, `art5_para2_reciprocity_satisfies_basis`, `art5_para2_each_veto_refuses`, `art5_para2_recognized_iff` |
| 第 5 条第 2 款：涉及境内财产纳入执行与留存守恒及 `none` 保留 | `enforcedDomesticPropertyFen`, `retainedDomesticPropertyFen` | `art5_para2_unknown_domestic_property_preserves_none`, `art5_para2_domestic_property_conserved` |
| 第 5 条：域外效力与外国破产裁判承认执行具体算例 | `totalEffectiveEstateFen`, `evalForeignRuling`, `enforcedDomesticPropertyFen` | `art5_para1_concrete`, `art5_para2_concrete` |

**建模边界：**本模块不建模外国破产程序事实审查细则、互惠关系认定的司法政策演变与具体司法协助文书送达程序。与既有 `Bankruptcy/Basic.lean`、`Procedure.lean`、`ReorganizationPlan.lean`、`Compromise.lean` 等国内破产模块条文不重叠、分工互补。

---

## 《个人所得税法》年度汇算清缴窗口与补退税守恒（`CnLaw/Semantics/Economic/Taxation/ComprehensiveIncomeReconciliation.lean`）

语料依据：`corpus/income_tax_law.md`（第十一条、第十二条，第 143–150 行，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 11、12 条：纳税主体汇算义务区分、综合所得（3 月 1 日至 6 月 30 日）与经营所得（3 月 31 日前）法定窗口及 `none` 保留 | `MonthDay`, `isValidMonthDay`, `IncomeReconciliationType`, `requiresReconciliation`, `inComprehensiveWindow`, `inBusinessWindow` | `art11_nonresident_no_reconciliation`, `art12_business_always_requires_reconciliation`, `art11_comprehensive_window_iff`, `art11_comprehensive_missing_date_none`, `art11_comprehensive_invalid_date_none`, `art12_business_window_iff`, `art12_business_missing_date_none`, `art12_business_window_subsumes_march` |
| 第 11、12 条：多退少补精确守恒、补退互斥、少缴/多缴/等额三态及缺失核定 `none` 保留 | `SettlementInput`, `SettlementDirection`, `supplementFen`, `refundFen`, `evalSettlementAmount` | `reconciliation_tax_balance_conserved`, `reconciliation_supplement_refund_exclusive`, `reconciliation_underpaid_yields_supplement`, `reconciliation_overpaid_yields_refund`, `reconciliation_exact_prepaid_balanced`, `reconciliation_missing_due_or_prepaid_none` |
| 第 11、12 条：平闰年窗口两侧与 12,000 元应纳税额补退具体算例 | `inComprehensiveWindow`, `inBusinessWindow`, `evalSettlementAmount`, `evalFilingTimeliness` | `art11_art12_window_concrete`, `art11_art12_settlement_concrete` |

**建模边界：**年度应纳税额与已预缴税额作为外部核定输入（分），不重复建模七级税率表、年终奖单独计税、专项附加扣除及部门规章汇算豁免标准，亦不建模法定节假日末日顺延调整。与既有 `Economic/Taxation/IncomeTax.lean` 正交互补。

---

## 《个人所得税法》免税清单与减征授权规则（`CnLaw/Semantics/Economic/Taxation/IndividualIncomeTaxExempt.lean`）

语料依据：`corpus/income_tax_law.md`（第四条、第五条，第 57–88 行，逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 4 条：十项免征清单项号守恒、互斥性、第十项备案义务及免征优先全额免税 | `ExemptItem`, `exemptItemNumber`, `allExemptItems`, `requiresNpcStandingCommitteeFiling`, `evalTaxRelief`, `outcomePayableFen` | `art4_ten_exempt_items_conserved`, `art4_exempt_item_number_injective`, `art4_only_tenth_item_requires_npc_filing`, `art4_exempt_overrides_reduction`, `art4_exempt_zero_tax` |
| 第 5 条：省级/国务院分级授权与备案、未核定保留、超期恢复全额纳税、减征守恒与精确整数交叉相乘上界 | `ReductionGround`, `AuthorizingBody`, `FilingBody`, `reductionAuthorization`, `calcReductionFen`, `calcPayableAfterReductionFen`, `evalTaxRelief` | `art5_provincial_grounds_authorization`, `art5_state_council_ground_authorization`, `art5_missing_rate_pending`, `art5_missing_term_pending`, `art5_outside_term_standard_tax`, `art5_invalid_rate_over_10000_pending`, `art5_reduction_conserved`, `art5_reduction_cross_mul_bound`, `art5_zero_rate_no_reduction`, `art5_full_rate_zero_payable` |
| 第 4、5 条：备案分级与 10,000 元原应纳税额免征/减征具体算例 | `requiresNpcStandingCommitteeFiling`, `reductionAuthorization`, `evalTaxRelief` | `art4_art5_exempt_and_filing_concrete`, `art5_reduction_calculation_concrete` |

**建模边界：**本模块不建模具体补贴津贴是否属国家统一规定的事实认定、自然灾害重大损失评估及年终奖优惠衔接。与既有 `Economic/Taxation/IncomeTax.lean` 正交互补。

---

## 《民法典》离婚家务劳动经济补偿要件与资产守恒（`CnLaw/Semantics/CivilCommercial/Family/DivorceEconomicCompensation.lean`）

语料依据：`corpus/civil_code_family.md`（第一千零八十八条，第 231 行，全条逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1088 条：三项明文举示例项计数守恒、补偿请求权充要要件及未请求排除 | `ExtraDutyProfile`, `enumeratedDutyCount`, `untriggeredEnumeratedCount`, `hasHeavierDuty`, `compensationRightArises`, `compensationDutyTriggered` | `art1088_enumerated_duty_partition_conserved`, `art1088_each_duty_establishes_right`, `art1088_right_iff`, `art1088_not_divorcing_no_right`, `art1088_no_extra_duty_no_right`, `art1088_unrequested_no_duty` |
| 第 1088 条：协议优先、协议不成人民法院判决兜底及 `Option Nat` 未决保留 | `CompensationPath`, `DivorceCompensationCase`, `compensationPath`, `determinedCompFen` | `art1088_no_duty_path_and_none`, `art1088_agreement_precedence_path`, `art1088_agreement_fixes_amount`, `art1088_court_fallback_path`, `art1088_unfixed_court_preserves_none`, `art1088_court_fixes_amount` |
| 第 1088 条：支付上限、双方总资产守恒与增减等额对称 | `actualPaidFen`, `claimantAssetsAfterFen`, `obligorAssetsAfterFen` | `art1088_paid_le_obligor_assets`, `art1088_both_parties_assets_conserved`, `art1088_transfer_symmetry` |
| 第 1088 条：要件两态与协议/判决/未决资产守恒具体算例 | `compensationDutyTriggered`, `compensationPath`, `claimantAssetsAfterFen`, `obligorAssetsAfterFen` | `art1088_prerequisites_concrete`, `art1088_agreement_court_conservation_concrete` |

**建模边界：**本模块不建模家务劳动价值裁量细则、负担较多义务的程度认定及分期/实物折抵方式。与第四批 `DivorceEconomicAid.lean`（第 1090 条经济帮助）及 `DivorceDamagesList.lean`（第 1091 条损害赔偿）正交分工。

---

## 《民法典》离婚时夫妻共同财产分割原则与总额守恒（`CnLaw/Semantics/CivilCommercial/Family/DivorcePropertyDivision.lean`）

语料依据：`corpus/civil_code_family.md`（第 1087 条，第 227、229 行，全条逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1087 条第 1 款前段：协议优先处理原则与协议分割总额守恒 | `evalDivorceDivision` | `art1087_agreement_priority_over_care_tilt`, `art1087_agreement_conserved` |
| 第 1087 条第 1 款后段：照顾子女、女方和无过错方权益倾斜、计分上界与方向互斥 | `CareFactors`, `careScore`, `respectsCarePrinciple` | `art1087_care_tilt_favoring_A_requires_more`, `art1087_care_tilt_favoring_B_requires_more`, `art1087_care_score_bounded`, `art1087_care_tilt_antireflexive`, `art1087_single_care_factor_grants_advantage` |
| 共同财产总额分配守恒、总额不守恒拦截与第 1087 条第 2 款家庭土地承包经营权益保护 | `DivisionVerdict`, `evalDivorceDivision` | `art1087_judgment_conserved`, `art1087_any_approved_conserved`, `art1087_mismatch_sum_rejected`, `art1087_land_right_unprotected_rejected` |
| `Option Nat` 未查明数额隔离与 100 万元共同财产 1 分精度具体算例 | `DivorceDivisionCase` | `art1087_total_none_undetermined`, `art1087_agreement_missing_shares_undetermined`, `art1087_judgment_missing_shares_undetermined`, `art1087_agreement_and_conservation_concrete`, `art1087_court_tilt_and_land_right_concrete` |

**建模边界：**本模块与既有 `HiddenCommonPropertyPenalty.lean`（第 1092 条隐藏转移少分不分）及 `SpousalProperty.lean`（第 1062、1063、1065 条财产归属）正交；不建模具体倾斜比例的酌定幅度、离婚财产分割协议可撤销事由（《婚姻家庭编解释（一）》第 70 条）以及土地承包经营权折价补偿的具体评估方法。

---

## 《婚姻家庭编解释（一）》子女请求增加抚养费法定情形与增额守恒（`CnLaw/Semantics/CivilCommercial/Family/CustodySupportModification.lean`）

语料依据：`corpus/civil_code_family_interp1.md`（第 58 条，第 211、213、215、217 行，全条逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 58 条首句：父或母负担能力前提、有效增额要件与支持必要条件 | `evalSupportModification` | `art58_lacks_ability_not_supported`, `art58_non_increase_rejected`, `art58_supported_implies_ability_and_increase` |
| 第 58 条第 1–3 项：三类法定增额情形择一充分性、精确相等不触发与无事由拦截 | `ground1Met`, `ground2Met` | `art58_ground1_sufficient`, `art58_ground2_sufficient`, `art58_ground3_sufficient`, `art58_no_ground_not_supported`, `art58_illness_flag_false_blocks_ground2`, `art58_ground1_exact_equality_insufficient` |
| 增额差额守恒与当地实际生活水平缺口守恒不变量 | `increaseDeltaFen`, `livingShortfallFen` | `art58_increase_delta_conserved`, `art58_living_shortfall_conserved` |
| `Option` 未查明事实隔离与 2,000 元两侧各差 1 分具体算例 | `SupportModCase`, `SupportModVerdict` | `art58_ability_none_undetermined`, `art58_original_none_undetermined`, `art58_requested_none_undetermined`, `art58_ground1_and_ground2_concrete`, `art58_ability_ground3_and_none_concrete` |

**建模边界：**本模块与既有 `ChildSupportRatio.lean`（第 49 条抚养费 20%–30%/50% 比例）正交；不建模父或母负担能力的资产核实、第 58 条第 3 项其他正当理由的个案裁量，以及具体增加幅度的酌定。

---

## 《民法典》与《婚姻家庭编解释（一）》探望权单独起诉、中止恢复与执行边界（`CnLaw/Semantics/CivilCommercial/Family/VisitationRightEnforcement.lean`）

语料依据：`corpus/civil_code_family.md`（第 1086 条，第 221、223、225 行）与 `corpus/civil_code_family_interp1.md`（第 65–68 条，第 233、235、237、239 行，逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 解释（一）第 65 条：生效离婚判决未涉及探望权时单独起诉受理及 `none` 隔离 | `evalStandaloneSuit`, `StandaloneSuitVerdict` | `art65_unaddressed_effective_admissible`, `art65_addressed_not_reopened`, `art65_unknown_addressed_undetermined` |
| 解释（一）第 66、67 条与民法典第 1086 条第 3 款：中止请求权主体、征询双方意见与身心健康不利审查 | `hasSuspensionStanding`, `evalSuspension` | `art67_standing_iff`, `art67_non_statutory_applicant_rejected`, `art66_requires_consultation`, `art1086_harmful_none_undetermined`, `art1086_suspend_when_harmful`, `art1086_keep_active_when_not_harmful` |
| 民法典第 1086 条第 3 款后段与解释（一）第 66 条后段：恢复探望要件与中止-恢复状态闭环 | `evalRestoration`, `nextStateAfterSuspension`, `nextStateAfterRestoration` | `art66_restore_requires_party_request`, `art66_restore_cause_none_undetermined`, `art1086_art66_restore_when_cause_ended`, `art1086_art66_suspend_restore_roundtrip` |
| 解释（一）第 68 条：强制执行对象禁区全称不变量与具体算例 | `enforcementPermitted`, `EnforcementTarget` | `art68_never_enforce_child_or_act`, `art65_art67_art1086_suspension_concrete`, `art66_art68_restoration_and_enforcement_concrete` |

**建模边界：**本模块不建模“不利于子女身心健康”的医学或心理评估标准、子女真实意愿查明程序，以及第 68 条下拘留期限与罚款数额等强制执行措施裁量。

---

## 《民法典》收养年龄差与被收养人同意要件（`CnLaw/Semantics/CivilCommercial/Family/AdoptionAgeGap.lean`）

语料依据：`corpus/civil_code_family.md`（第 1098 条第 5 项、第 1102 条、第 1104 条，第 277、287、299、303 行，逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1098 条第 5 项：收养人年满 30 周岁一般要件及年龄 `none` 隔离 | `evalAdoptionAgeAndConsent` | `art1098_adopter_age_none_undetermined`, `art1098_adoptee_age_none_undetermined`, `art1098_under_30_rejected` |
| 第 1102 条：无配偶者收养异性子女 40 周岁年龄差、守恒关系、蕴含 30 岁要件及有配偶/同性豁免 | `meetsAgeGap40`, `evalAdoptionAgeAndConsent` | `art1102_gap_iff`, `art1102_gap_implies_adopter_ge_40_and_30`, `art1102_gap_conservation`, `art1102_single_opposite_under_40_rejected`, `art1102_married_not_subject_to_40_gap`, `art1102_same_sex_not_subject_to_40_gap` |
| 第 1104 条：收养人与送养人双方自愿及 8 周岁以上被收养人同意要件 | `AdoptionCase`, `AdoptionVerdict` | `art1104_requires_mutual_voluntariness`, `art1104_age8_consent_none_undetermined`, `art1104_age8_consent_false_rejected`, `art1104_age8_consent_true_compliant`, `art1104_under_8_no_consent_needed` |
| 30 岁、40 岁年龄差与 8 岁同意两侧各差 1 岁具体算例 | `evalAdoptionAgeAndConsent` | `art1098_art1102_age_boundaries_concrete`, `art1104_consent_and_none_concrete` |

**建模边界：**本模块不建模收养能力评估（第 1098 条第 1–4 项）、收养三代以内旁系同辈血亲子女例外（第 1099 条）、继父母收养继子女例外（第 1103 条）及民政部门收养登记程序（第 1105 条）。

---

## 《民法典》遗赠扶养协议主体适格、对价联动与遗嘱竞合（`CnLaw/Semantics/CivilCommercial/Succession/BequestSupportAgreement.lean`）

语料依据：`corpus/civil_code_succession.md`（第一千一百五十八条，第 189 行）与 `corpus/civil_code_succession_interp1.md`（第三条、第四十条，第 19 行、第 111 行），逐字引用。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1158 条：继承人以外的组织或个人适格性、依约履行享有受遗赠权及金额 `Option Nat` 缺失保留 | `CounterpartyStatus`, `isEligibleCounterparty`, `AgreementInput`, `AgreementOutcome`, `evalBequestSupport` | `art1158_eligible_iff_not_heir`, `art1158_statutory_heir_invalid`, `art1158_org_and_individual_eligible`, `art1158_performed_missing_legacy_none`, `art1158_performed_entitled_to_legacy` |
| 继承编解释（一）第 40 条：双方无正当理由不履行致解除之受遗赠权丧失、供养费偿还、互斥与守恒 | `PerformanceStatus`, `supportCostReimbursed`, `supportCostUncompensated`, `evalBequestSupport` | `interp40_supporter_breach_forfeits_legacy_no_comp`, `interp40_testator_breach_missing_cost_none`, `interp40_testator_breach_reimburses_paid_cost`, `interp40_support_cost_partition_conserved`, `interp40_reimburse_and_forfeit_mutually_exclusive` |
| 继承编解释（一）第 3 条：协议与遗嘱无抵触分别处理、有抵触按协议处理及遗产份额守恒 | `WillCoordinationEffect`, `evalWillCoordination`, `residualStatutoryShare` | `interp3_no_conflict_separate_execution`, `interp3_conflict_agreement_prevails`, `interp3_missing_agreement_or_will_none`, `interp3_estate_allocation_conserved` |
| 第 1158 条、继承编解释（一）第 3、40 条：具体算例 | `evalBequestSupport`, `evalWillCoordination`, `residualStatutoryShare` | `art1158_interp40_eligibility_and_breach_concrete`, `interp3_will_coordination_concrete` |

**建模边界：**本模块不建模“无正当理由”的个案事实认定、扶养义务履行程度酌情折抵、一般不予补偿之例外酌定及协议意思表示瑕疵，与既有 `Succession/Basic.lean`（第 1123 条）正交互补。

---

## 《公司法》股东请求解散公司之诉（`CnLaw/Semantics/CivilCommercial/Company/DissolutionSuit.lean`）

语料依据：`corpus/company_law.md`（第二百三十一条，第 1245 行，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 231 条：百分之十表决权精确整数交叉相乘校验、单调性、表决权守恒与联合起诉可加性 | `meetsTenPercentVoting`, `remainingVotes`, `jointHeldVotes` | `art231_ten_percent_iff`, `art231_zero_total_votes_false`, `art231_ten_percent_monotone`, `art231_voting_partition_conserved`, `art231_joint_votes_additive` |
| 第 231 条：表决权 `Option Nat` 缺失保留、无效数额排除、不足百分之十及三项实体要件充要联立 | `DissolutionSuitInput`, `DissolutionSuitStanding`, `evalDissolutionSuit` | `art231_missing_total_votes_none`, `art231_missing_held_votes_none`, `art231_invalid_votes_rejected`, `art231_below_ten_percent_barred`, `art231_missing_difficulty_barred`, `art231_missing_major_loss_barred`, `art231_other_means_available_barred`, `art231_all_conditions_met_standing`, `art231_standing_iff_all_four` |
| 第 231 条：整数与非整除比例、实体要件缺一与联合起诉具体算例 | `evalDissolutionSuit`, `meetsTenPercentVoting`, `jointHeldVotes` | `art231_ten_percent_boundary_concrete`, `art231_substantive_and_joint_concrete` |

**建模边界：**本模块不建模“经营管理发生严重困难”“股东利益受到重大损失”“通过其他途径不能解决”的个案事实认定，亦不建模解散后清算程序。

---

## 《公司法》职工董事强制设置与监事会豁免（`CnLaw/Semantics/CivilCommercial/Company/EmployeeRepresentativeDirector.lean`）

语料依据：`corpus/company_law.md`（第六十八条第一款，第 385 行；第一百二十条第一款、第二款，第 669–671 行，逐字引用）。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 68 条第 1 款：三百人以上强制设职工董事、含职工代表监事会豁免及审计委员会不豁免 | `SupervisoryStructure`, `isExemptBySupervisoryBoard`, `EmployeeDirectorRequirement`, `evalEmployeeDirectorRequirement` | `art68_exempt_iff_supervisory_board_with_rep`, `art68_audit_committee_not_exempt`, `art68_missing_employee_count_req_none`, `art68_below_300_optional`, `art68_300_or_more_exempt_optional`, `art68_300_or_more_non_exempt_mandatory`, `art68_mandatory_iff` |
| 第 68 条第 1 款、第 120 条第 2 款：董事会三人下限、合规核验、股份有限公司准用一致与席位守恒 | `CompanyForm`, `BoardEmployeeRepInput`, `BoardComplianceStatus`, `evalBoardCompliance`, `nonEmployeeDirectorCount` | `art68_missing_board_or_emp_compliance_none`, `art68_board_below_three_noncompliant`, `art68_mandatory_zero_emp_director_noncompliant`, `art68_mandatory_with_emp_director_compliant`, `art68_optional_board_at_least_three_compliant`, `art120_joint_stock_same_as_llc`, `art68_board_seat_partition_conserved` |
| 第 68 条第 1 款、第 120 条：299/300 人及 500 人豁免具体算例 | `evalEmployeeDirectorRequirement`, `evalBoardCompliance` | `art68_300_employee_boundary_concrete`, `art68_art120_exemption_and_form_concrete` |

**建模边界：**本模块不建模职工代表大会民主选举程序、第 128 条小规模股份有限公司不设董事会例外，与既有 `Company/BoardRecusal.lean` 正交互补。

---

## 《公司法》清算义务人、清算组职权与债权申报期间（`CnLaw/Semantics/CivilCommercial/Company/LiquidationCommitteeDuties.lean`）

语料依据：`corpus/company_law.md`（第二百三十二条、第二百三十四条、第二百三十五条，第 1247–1275 行，逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 232 条第 1、2 款：应当清算范围、默认由董事组成及 15 日成立期（次日起算闭区间、含 `none` 保留） | `DissolutionCause`, `requiresLiquidation`, `CommitteeCompositionSource`, `determineCommitteeSource`, `isCommitteeTimelyFormed` | `art232_requires_liquidation_iff_not_merger`, `art232_default_committee_is_directors`, `art232_formation_missing_date_none`, `art232_formation_within_15_days_iff`, `art232_formation_start_day_excluded` |
| 第 234 条：清算组（一）至（七）七项法定职权编号、单射互斥与已行使/未行使计数守恒 | `LiquidationPower`, `powerNumber`, `allLiquidationPowers`, `PowerExerciseProfile`, `exercisedPowerCount`, `unexercisedPowerCount` | `art234_seven_powers_conserved`, `art234_power_number_injective`, `art234_power_partition_conserved` |
| 第 235 条：10 日通知、60 日公告、30/45 日债权申报期间、缺失保留与申报期间禁止清偿 | `withinPeriodAfter`, `isNoticeTimely`, `isAnnouncementTimely`, `isNotifiedDeclarationTimely`, `isUnnotifiedDeclarationTimely`, `isPaymentPermitted` | `art235_notice_within_10_days_iff`, `art235_announcement_within_60_days_iff`, `art235_notice_deadline_before_announcement`, `art235_notified_creditor_30_days_iff`, `art235_unnotified_creditor_45_days_iff`, `art235_declaration_missing_date_none`, `art235_no_payment_during_declaration_period` |
| 第 232、235 条：五项法定期间起算日/次日/届满日/届满次日及禁止清偿具体算例 | `isCommitteeTimelyFormed`, `isNoticeTimely`, `isAnnouncementTimely`, `isNotifiedDeclarationTimely`, `isUnnotifiedDeclarationTimely`, `isPaymentPermitted` | `art232_art235_committee_periods_concrete`, `art235_creditor_declaration_and_payment_bar_concrete` |

**建模边界：**本模块不建模清算方案表决、清算义务人赔偿责任裁量及休假日顺延（须结合 `Calendar` 参数另行核定），与既有 `Company/Basic.lean`（第 236–237 条）正交互补。

---

## 《工伤保险条例》伤残津贴比例、支付主体与最低工资补差（`CnLaw/Semantics/Social/WorkInjury/DisabilityAllowanceRates.lean`）

外部官本依据：《工伤保险条例（2010修订）》（中华人民共和国国务院令第586号，2011年1月1日起施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`），第 35 条第 1 款第（二）项、第 36 条第 1 款第（二）项逐字引用。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 35 条第 1 款第（二）项、第 36 条第 1 款第（二）项：一至六级比例递减与支付主体分流 | `DisabilityGrade`, `AllowancePayer`, `allowanceRatePct`, `allowancePayer` | `art35_36_rates_strictly_decreasing`, `art35_grades1to4_fund_pays`, `art36_grades5to6_unable_employer_pays`, `art36_grades5to6_arranged_no_allowance`, `art37_grade7to10_no_allowance`, `art35_retired_stops_allowance` |
| 第 35 条、第 36 条：百分之一分精确算术、最低工资补差守恒、下限保障与单调性 | `rawAllowanceCentiFen`, `isBelowLocalMinWage`, `minWageSupplementCentiFen`, `payableAllowanceCentiFen` | `art35_36_allowance_supplement_conserved`, `art35_36_payable_meets_both_floors`, `art35_36_supplement_positive_iff`, `art35_36_no_supplement_when_at_least_min_wage`, `art35_36_topped_up_to_min_wage_when_below`, `art35_36_payable_monotone_in_wage` |
| `Option Nat` 零静默归零与具体算例 | `AllowanceCase` | `art35_36_missing_wage_returns_none`, `art35_36_missing_min_wage_returns_none`, `art35_36_rates_and_payer_concrete`, `art35_36_min_wage_supplement_concrete` |

**正交与建模边界：**与既有 `WorkInjury/RetirementSupplement.lean`（第 35 条第 3 款退休衔接）、`WorkInjury/DisabilityGrant.lean`（第 37 条一次性补助金）正交；不建模伤残等级鉴定、本人工资上下限核定（第 64 条）及地方最低工资动态调整。

<!-- mapping-shards:start -->

---

## 县乡另行选举一席，什么时候两人都达线却分不出高低？

[《中华人民共和国全国人民代表大会和地方各级人民代表大会选举法》](https://www.jsrd.gov.cn/zt/d_xxrdhjxj/flwj/202610/t20261008_1363205.shtml)于 2020 年 10 月 17 日第七次修正，[10 月 18 日起施行](https://wb.flk.npc.gov.cn/flfg/PDF/806564dfba8d4e23bf132d25a01035fe.pdf)。[计票模块](../CnLaw/Semantics/Constitutional/Election/SingleSeat.lean)使用命名空间 `CnLaw.Semantics.SingleSeatElection`。`source_locations` 核对全国层 `Constitutional.S002` 的款位。

限应选一人、两名候选人、无人另选其他选民。另行选举的适用条件及候选人名单已由外部确认。第 41 条允许另选他人，出现这种选票须另核，不能计入弃权。第 43 条第 1 款的记录已核实。将每张选票归入只选甲、只选乙、未选任何人或两人都选四类，最后一类在本场景作废。

| 条款 | 计票规则与证明 |
|---|---|
| 第 44 条第 1、2 款 | `assess` 先排除总人数为零、投票人数超过总人数的记录。所投票数包括双选票，超过投票人数时整次选举的票数检查不通过。个人得票不计双选票。见 `bad_record_iff`、`excess_iff`。 |
| 第 45 条第 1、4、5 款 | 直接选举先检验参加投票者是否超过全体选民的一半。初次投票以参加投票的选民人数为过半基数。县级以上地方人大另行选举上一级代表时则用全体代表数。见 `low_participation_iff`、`direct_first_iff`、`indirect_further_iff`。会议出席条件另核。 |
| 第 45 条第 4、5 款 | 县乡另行选举时，仅在投票人数、所投票数和有效票数相等时核验三分之一。少收票或有作废票且通过前序检查时，`review_iff` 留待核定分母。`direct_further_iff` 要求严格领先且达到三分之一。`first_implies_further` 比较同一份记录在两个直接选举门槛下的结果。 |
| 第 45 条第 3–5 款、第 46 条第 1 款 | `tie_iff`、`below_iff` 分开达线平票与无人达线。单席下两人不可能同时过半（`no_two_majorities`）。第 3 款关于过半人数超额的前提不能据此成立。结果效力由法定机关确定并宣布。 |

[全国筛查线索](../reports/national_300_semantic_audit/survived_candidates.jsonl) `3c0aba714772` 可在 90 张有效票下回放。甲乙各 30 票、另 30 张未选任何人时，两人都达线。甲乙各 20 票、另 50 张未选任何人时，无人达线。`tie_bounds_neither`、`below_requires_neither` 证明前一类情形未选任何人的票至多占三分之一，后一类必然超过三分之一。`third_boundary` 对任意正整数 k 给出 3k 张票的三种临界分布。

这里只证成两类计票情形。如何继续选举仍须审查地方规则，例如[《江苏省各级人民代表大会选举实施细则》](https://www.jsrd.gov.cn/zt/d_xxrdhjxj/flwj/202610/t20261008_1363166.shtml)（2026 年 5 月 27 日第六次修正）第 54、55 条对另行选举、全体候选人均未过半作了规定。模型不裁断二者的适用顺序，也不认定程序必然陷入死锁。

---

## 国家赔偿法第三十六条第二至第五项的财产救济

[中华人民共和国国家赔偿法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c51fa794e71343f2b1ff9f42502df99a.html)采用 2012 年 10 月 26 日第二次修正、[2013 年 1 月 1 日起施行](https://www.audit.gov.cn/n7/n34/n58/c109673/content.html)的版本。全国库定位为 `cn_02_025#art36`。模块 `CnLaw.Semantics.StateCompensationProperty` 的入口 `decideRelief` 仅在已认定侵犯财产权造成损害时输出结果（`result_iff`、`excluded_iff`）。每次输入一件财产的一条路径，因果关系和应否返还由外部认定。

| 项次 | 输入与结果 | 核验定理 |
|---|---|---|
| 第二项 | 解除相应的查封、扣押或冻结。未造成损坏或灭失时本项仅解除措施，造成时另按第三、四项处理。 | `release_iff`、`release_only`、`release_and_remedy` |
| 第三、四项 | 应返财产损坏且能恢复原状时恢复原状，不能时按损害程度确定相应赔偿金，能否恢复待查时保留判断。灭失则给付相应赔偿金。 | `restore_iff`、`damage_outcomes`、`loss_iff` |
| 第五项 | 拍卖或已排除明显低价的变卖，按所得价款给付。变卖价款明显低于财产价值时转相应赔偿金认定，事实未定时待查。 | `proceeds_iff`、`sale_findings`、`ordinary_prices` |

价款以整数分输入。原额给付路径接受一分及以上，零值退回复核仅为输入保护。明显低价由外部认定，模型不设比例，不计算赔偿金或第七项利息，也不裁断多种处置先后发生时的竞合。

---

## 企业破产法第 123 条：终结后发现财产的追加分配

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html) 2006 年 8 月 27 日通过，2007 年 6 月 1 日施行。第 123 条第 1 款限于依第 43 条第 4 款或第 120 条（无财产可供分配或最后分配完结）终结。对二年内同日发现的一批不重复财产，以分合计依第 31、32、33、36 条应当追回的财产和破产人应当供分配的其他财产。第 117 至 119 条原提存额不计入。归类与估值由外部核定。空清单或合格总额为零超出本货币模型范围。

`qualifies` 单独核验发现条件，不依赖请求或费用。`assess` 选取债权人自发现起至终结满二年当日向人民法院请求的情形。期内发现、期后请求留待复核，未请求与请求早于发现分别返回。按公历日比较，周年无对应日取当月末日，限无需顺延、同日先后已经核定且末日行为未过截止时点的情形。

2022 年 3 月 1 日最后分配完结后依第 120 条终结，2023 年 9 月 1 日（18 个月后）发现其他应供分配财产，债权人当日请求。分配费用为 1,000 元时，财产 999 元依第 123 条第 2 款不再追加，由法院全额上交国库。恰为 1,000 元不满足不足条件。若有 1,200 元，可请求依破产财产分配方案追加。后两例扣费后分别余 0 元、200 元，仅作算术核对，不推定已有方案或法院已裁准。若到 2024 年 3 月 2 日才发现，则不走本条路径。

[Lean](../CnLaw/Semantics/CivilCommercial/Bankruptcy/AdditionalDistribution.lean) · `pool_cons` · `deposit_invariant` · `outside_iff` · `last_day` · `treasury_iff` · `plan_iff` · `exact_fee` · `one_fen_short`

---

## 《民法典》被代理人死亡后的代理行为（`CnLaw/Semantics/CivilCommercial/GeneralProvisions/AgencyAfterDeath.lean`）

依据 `corpus/civil_code_general.md` 总则编第七章第三节。委托代理事实由外部查明，包括应知、继承人承认及行为目的。事件序号表示先后，不按日取整。首次实施指同一事务的实际代理，单纯准备不计。第 174 条第 2 款关于法人、非法人组织终止的参照适用留在模型外。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 173 条第 4 项被代理人死亡一支。非自然人、待评行为不晚于死亡、超出原授权、有其他终止事由或首次实施晚于待评行为均在范围外 | `Facts`, `deathGround`, `inScope` | `outside_iff` |
| 第 174 条第 1 款四项择一与四项全无 | `assess`, `Result` | `effective_iff`, `no_basis_iff` |
| 明知或应知排除第 1 项。仅改变明知事实影响结果的充要条件 | `knows`, `shouldKnow` | `aware_iff`, `knowledge_changes_iff` |
| 前三项排除且明知时，第 4 项严格要求死亡前已经实施并为继承人利益继续代理 | `firstAct`, `death`, `forHeirsBenefit` | `continuation_iff`, `late_start` |

---

## 禁止转让约定能否对抗受让人（`CnLaw/Semantics/CivilCommercial/Contracts/AssignmentRestriction.lean`）

[《中华人民共和国民法典》](https://www.court.gov.cn/zixun/xiangqing/233181.html)第 545 条第 1、2 款（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行，见 `corpus/civil_code_contracts.md`）适用于全部或部分转让。这里将第三人限定为受让人。

`assess` 先检查债权性质或法律是否禁止转让（第 1 款第 1、3 项）。任一成立，即使另有禁转约定，也不能用第 2 款排除该障碍。其余要件未确认齐备时停止判断。没有适用的禁转约定（第 2 项）时，单列为无此限制。

仅剩约定禁转时，`money_cannotInvoke` 证明任何正整数分金额的金钱债权均不得以该约定对抗受让人，即使善意待核。受让人明知约定且已认定非善意，受让 10 万元货款债权（10,000,000 分）仍受保护。换成原本可转让的交货请求权，同一受让人不受第 2 款保护，善意受让人则受保护，善意待核时保留判断。善意由外部核定。`faith_changes_result_iff` 证明只有此类仅受约定限制的非金钱债权才会随善意状态改变结果。

不受保护不等于转让无效。不得对抗受让人也不免除可能的违约责任。第 546 条通知效力另见 `DebtAssignmentNotice`。本专题不登记缺陷。

---

## 视听作品整体归属与单独行权

[《中华人民共和国著作权法》第十七条](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html)（2020 年第三次修正，[修正决定](https://www.ncac.gov.cn/xxfb/ywxx/202011/t20201112_47358.html)自 2021 年 6 月 1 日起施行）。对应全国库 S004 的第十七条及 Norm 条目 `i_30` 至 `i_32`。深度证明见 `CnLaw/Semantics/CivilCommercial/IntellectualProperty/AudiovisualCopyright.lean`。

- 第一、二款。电影作品和电视剧作品的整体著作权由制作者享有。其他视听作品按明确约定确定归属，没有约定或约定不明确时归制作者（`producer_for_film_or_drama`、`other_fallback`）。`nonproducer_iff` 刻画整体归制作者以外主体的充要条件。当事人也可明确约定整体归制作者，因此不能从制作者享有著作权倒推没有约定。仅其他视听作品的约定情况尚未查明时，模型暂不输出权利人（`unresolved_iff`）。
- 第三款。`assess` 每次核验一个内含作品的一项权利。`separate_iff`、`negated_iff`、`pending_iff` 分别刻画单独行权依据成立、不成立和待查的条件。须由该作品作者主张，作品可以单独使用，且作者享有该项权利。任一条件已否定即不能据此款支持该主张，只有在没有任何条件被否定且至少一项待查时，才保留判断。`separate_invariant` 和 `agreement_and_separate` 证明整体归属变化不改变这一判断。

限已确定作品类别和制作者、适用该版本且排除另行转让的情形。剧本、音乐是例示。第十八、十九条涉及的职务或委托创作权属须另查。整体归属输出不处理第一款所列作者的署名权和依与制作者签订的合同获得报酬的权利，也不处理第二款规定的作者署名权和获得报酬的权利。

---

## 《企业破产法》第100、101、106条与和解漏报债权

`CnLaw/Semantics/CivilCommercial/Bankruptcy/BankruptcyComposition.lean` 限单笔尚未受偿、按比例清偿的债权，其他清偿条件另行判断。仅核验规则，不作漏洞定性。

- 第100条第1至3款。`outside_iff` 刻画全部排除条件，包括受理时不具备无财产担保债权、已依法申报或无需申报、未经法院裁定认可，以及第103至105条的无效、终止执行和自行协议。原额或分母为零、清偿比例超过一也不进入模型。`barred_iff` 刻画执行期间的行权限制。
- 第101条。`rights_preserved` 证明两个阶段均保留对保证人和其他连带债务人的两项既有权利范围。输入已考虑民法典担保制度解释第24条等独立抗辩。
- 第100条第3款、第102及106条。`completed_terms`、`split_exact`、`equivalent_terms` 核验原额 A 分、约定清偿比例 n/d 的情形。执行完毕后可依约主张 A × n/d 分，免责 A × (d − n)/d 分，两项之和恰为原额，不取整。清偿比例为零时可主张额为零，仅在 100% 时等于原额。等值比例给出等值请求额。

---

## 破产重大财产处分的方案表决与事前报告

[企业破产法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2007-06-01 施行）第 69 条第 1 款第 3 项及第 2 款涵盖全部库存转让，并确定未设委员会时的报告对象。[最高人民法院企业破产法规定（三）](https://www.court.gov.cn/zixun/xiangqing/148662.html)（2019-03-28 施行，[2020 年修正本](https://fgw.sh.gov.cn/cmsres/5b/5b500ed970d6474bb1a951554f133c34/108aecb88f4a6ebb404fcd10b59d4673.pdf)，[修正决定](https://www.court.gov.cn/fabu/xiangqing/282631.html)自 2021-01-01 施行）第 15 条四款在两版一致。

[Lean 模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/BankruptcyDisposal.lean)的 `evaluate` 仅处理首次债权人会议已召开、管理人负责、无替代生效裁定且已确认适用上述两条的处分，其余返回 `none`。首次会议前的法院许可、表决未通过后的法院裁定和债务人自行管理分别参见第 26、65、111、73 条。表决结果由外部核定。

- 管理人须事先制作财产管理或变价方案并提交债权人会议表决。未通过不得处分。向法院报告不能替代表决。
- `reported_iff` 要求同一次处分至少有一份书面报告，报给已设的委员会，未设时改报法院，且核定报告日序号加 10 不晚于处分日序号。`reroute` 证明切换委员会设置并互换两类收件人后，四项输出均不变。
- `checks_iff` 还要求已确认符合通过的方案。情况未明、一般偏离均不通过，也不自动触发法院停止义务。委员会可要求说明或文件，认为偏离时有权要求纠正，遭拒可请求法院决定。`stop_iff` 单独核验法院认定，即使报告有瑕疵也保留停止义务。管理人应纠正或重新提交会议表决通过后实施。

模型不模拟委员会行权和后续整改，不判断交易效力或认定立法缺陷。

---

## 破产受理后向谁履行

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日施行）[第十七条两款](../corpus/enterprise_bankruptcy_law.md#L103-L105)分别规定履行方向和错误履行的后果。[模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/BankruptcyPerformance.lean)按履行时点核对法院是否已受理。管理人负责受领时，债务人的债务人应向管理人清偿，财产持有人应向管理人交付。第七十三条下经法院批准由债务人自行管理、行使管理人职权等情形另查。

每次核验一笔正额债务（分）或一项特定财产。受理阶段、主体及受领身份须先查明。只有故意违反第一款向债务人履行并因此使债权人受到损失，第二款才保留同一清偿或交付义务。未履行、交给第三人等均不触发该款。故意违反与因果损失由外部认定，任一被否定即不触发，无否定但仍待查时保留未决。模型不计算另行追偿额。

[最高人民法院企业破产法规定（二）](../corpus/bankruptcy_interp2.md#L165-L169)（2020 年修正，2021 年 1 月 1 日起施行）第三十六条第一款涉及出卖人破产、管理人解除所有权保留买卖合同时请求交付标的物。该交付请求本身不能证明故意违反或因果损失。

---

## 管理人取回质物、留置物的金额上限

[《企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年通过，2007 年 6 月 1 日施行）第三十七条第一、二款对应 `CnLaw/Semantics/CivilCommercial/Bankruptcy/BankruptcyRedemption.lean`。仅讨论管理人取回债务人的质物或留置物。法院尚未受理、担保物权无效、被担保债权为零或当时市价未核定时，`assess` 返回 `none`（`outside_iff`）。

金额按分计算。市价低于债权额时，两种方式均以市价为限，增加债权额不改变同一方案的结果（`below_claim`、`increase_invariant`）。市价等于或高于债权额时，第二款的特别限制不触发，模型以全部被担保债权为计算基准（`at_or_above_claim`）。仅复用 `securedRecoveryFen` 的取小运算，不适用变价分配逻辑。

`payment_iff` 核对按正数限额实际清偿的充分情形。`substitute_iff` 核对已提供、金额为正且在限额内、债权人接受用于取回的替代担保。未接受单列，其他金额另核，包括较低清偿额、超额与零额。上限不产生法定最低额。

程序另核。第二十六条涉及首次债权人会议召开前的法院许可。第六十九条第一款第九项、第二款及[破产法解释（二）](https://www.court.gov.cn/zixun/xiangqing/5681.html)第二十五条要求及时报告债权人委员会，未设委员会时报告法院。涉及重大财产处分还须核查[解释（三）](https://www.court.gov.cn/zixun/xiangqing/148662.html)第十五条的方案表决与提前十日书面报告要求（[2020 年修正决定](https://www.court.gov.cn/fabu/xiangqing/282631.html)，2021 年 1 月 1 日施行）。

---

## 分批交付中买受人的解除范围（`CnLaw/Semantics/CivilCommercial/Contracts/BatchDelivery.lean`）

[《民法典》第 633 条第 1 至 3 款](https://www.yunfu.gov.cn/yfwgdlt/attachment/0/23/23458/1408572.pdf#page=126)（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行），语料见 `corpus/civil_code_contracts.md`。限定分批交付买卖中出卖人对指定一批不交付或交付不符合约定，按合同批序从 1 编号。少于两批、批号越界或该批交付符合约定时，本模型返回空列表（`excluded`）。

| 条款 | 买受人可解除的范围 | 证明 |
| --- | --- | --- |
| 第 1 款 | 违约致该批合同目的不能实现，可就该批解除。 | `single_iff` |
| 第 2 款 | 确有后续批次且该违约致之后各批的交付均不能实现合同目的，可及该批及之后各批。无须另证该批自身目的落空。 | `laterLost_iff`、`independent_suffix`、`last_no_suffix`、`surviving_later_blocks` |
| 第 3 款 | 买受人已就该批解除且该批与其他各批相互依存，可及已交付和未交付的全部批次。本模型中仅此路径可回溯此前批次。 | `earlier_iff`、`all_batches` |

共四批，第 2 批违约。仅该批目的落空时可解第 2 批。若第 3、4 批的交付也失去目的，可解第 2 至 4 批。仅有相互依存仍不能回溯已交付的第 1 批。已就第 2 批解除且各批相互依存时，可及第 1 至 4 批（`four_batches`）。

因果关系、目的落空、解除生效和相互依存均由外部认定。`covered` 列出各款可覆盖批次的并集（`mem_covered`），不推导任意拆分行权或自动解除。一般程序及后果见 `ContractTermination`。

---

## 人身保险中部分受益人的份额由谁承接

[《中华人民共和国保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015 年 4 月 24 日第三次修正）第四十条允许指定数人并确定顺序、份额。[保险法司法解释（三）](https://www.court.gov.cn/zixun/xiangqing/16100.html)（法释〔2015〕21号，2015 年 12 月 1 日施行，案件时际范围见第二十六条）第十二条规定部分受益人在保险事故发生前死亡、放弃受益权或者依法丧失受益权时的处理。[2021 年 1 月 1 日施行的修改决定](https://www.court.gov.cn/fabu/xiangqing/282631.html)第十九项修改引言和第九条，保留第十二条。

合同对退出份额的处理有明确约定时从约定。没有约定或约定不明时，`BeneficiaryShares.divide` 按第（一）、（二）项在无顺序的其他合格受益人中分配；按第（三）、（四）项在有顺序时先取同序其他合格者，同序无人才能转给紧接的后一序。两组均为未定份额均分、已定份额按相应比例分配。

输入限于已核实指定有效、退出事实和应付总额的单个分配场景。无顺序时填一组，有顺序时填当前应受领的一组及可选的后一组。已定份额按组内相对正整数权重录入（有理比例可通分），未定时全部留空。每人一个唯一编号。明确约定、重复编号、零或混填权重、当前组无人退出或无人承接均返回 `none`。不推演连续多序落空。被保险人死亡后，未指定、指定不明无法确定或法定情形下无其他受益人须另核第四十二条第一款的遗产规则；同一事件死亡且先后不明须先按第二款推定受益人死亡在先。

输出按分计，共用正分母，不取整，未列者分得零。`original_plus_increment` 证明同序保留原份额再分退出份额等价于按剩余权重分配总额。`conservation` 和 `successor_excluded` 分别证明总额守恒和同序有人时后序不参与。

---

## 纸质汇票与支票的条件、缺载和期限

本组限境内普通纸票。按[《票据法》2004 年 8 月 28 日修正文本](https://www.mofcom.gov.cn/zcfb/zgdwjjmywg/art/2004/art_68539dd87ed147048841034d1c5d208f.html)（全国人大公报 2004 年第 6 号）核对全国库 `CivilCommercial/S009` 的 S、N 两层和固定镜像 `lexifina/china-law@8cfb75cfc5`。N 层的结构化条目不能代替全文，尤其第 33、90 条首款中说明条件或另载日期效力的后句须回读原文。下列司法解释指[最高法《关于审理票据纠纷案件若干问题的规定》2020 年修正本](https://cicc.court.gov.cn/html/1/380/385/12842.html)（2021 年 1 月 1 日起适用修正文本）。

- **#1250 · 第 33、43、48 条**。[BillActs](../CnLaw/Semantics/CivilCommercial/NegotiableInstruments/BillActs.lean) 的 `assessEndorsement` 按不同受让人列出正整数分。全额单人背书所附条件没有汇票效力，部分或分别转让给多人则背书无效（`partial_endorsement`、`split_endorsement`）。空表、零额、超额属于数据异常。附条件承兑视为拒绝，附条件不改变已成立的保证责任（`acceptance_effects`、`guarantee_condition_unchanged`）。先排除司法解释第 46、47 条的质权人再转让、出票人禁转等情形。
- **#1251 · 第 41、42 条**。[BillDates](../CnLaw/Semantics/CivilCommercial/NegotiableInstruments/BillDates.lean) 的 `replyTiming` 自付款人收到提示承兑的汇票起核对三日。回单、正面承兑字样、签章和见票后定期付款汇票的付款日期另核。`acceptanceDate` 保留明载值，只有已承兑且确认缺载才用期限末日（`bill_omission_verified`），不以沉默或缺载推定承兑。第 43 条视为拒绝的情形按拒绝输入。
- **#1252 · 第 45–47 条**。`BillActs.checkGuarantee` 以汇票或粘单上的保证字样、保证人名称住所、签章及主体资格等已核为前提。第 46 条第（三）项确空才依承兑状态取承兑人或出票人，第（四）项确空才取出票日。证据不足逐项待核，明载日期早于出票日只提示复核。`guarantee_date_independent` 和 `explicit_guaranteed_party` 分别证明日期不改变人选、明示人选不受承兑状态影响。司法解释第 59–61 条的主体限制及转贷例外、无效过错责任另核，只有票外保证合同的转民法典处理。
- **#1253 · 第 66、67 条**。[BillRecourse](../CnLaw/Semantics/CivilCommercial/NegotiableInstruments/BillRecourse.lean) 的 `assess` 区分持票人收拒绝证明、前手收通知两个起点，各算三日。同时通知各债务人用持票人起点。书面通知须记明汇票主要事项并说明退票。司法解释第 20 条按发出日判迟延，信函取投寄邮戳日。期内向法定或约定地址邮寄视为发出，后手寄发日不能代替前手收件日（`mail_timing_boundary`）。拒绝证明等追索要件另核。按司法解释第 18 条，第 65 条对前手失权的范围不包括出票人。迟延本身不使持票人失权。只对一名迟延人给其前手或出票人造成的一笔已核损失取损失与票面金额较小值（`late_compensation_cap`）。
- **#1254 · 第 89–91 条**。`BillDates.checkMaturity` 核对见票即付，另载付款日无效（`check_additional_date_irrelevant`）。同地自出票起算十日，异地另核。第 89 条第 1 款出票人保证付款为背景。期限内存款充足且无其他障碍，应当日足额付款。`checkPayment` 只判断法定付款要求或逾期可拒付权限，`checkIssuer` 只判断逾期实际拒付后的出票人责任（`check_issuer_late_refusal_iff`）。司法解释第 56 条也不因跨区出票、背书当然免除责任。

**期间与办理口径**。第 107 条转引民法通则，现行期间计算参照民法典第 201、203、1260 条中适用的规定。连续日序不计起算当日，允许当日即作答或提示。假日、营业截止时点及合法顺延由外部核定。依司法解释第 62 条区分法律与不抵触时可参照的央行规章。对照[人民银行《支付结算办法》银发〔1997〕393 号](https://www.pbc.gov.cn/zhifujiesuansi/128525/128535/128617/3008410/index.html)第 32、35、37、44、81、84、85、126、128、255 条。经委托收款银行或票据交换系统提示的，核实向开户银行提交日。第 126 条对逾期支票规定开户银行不予受理、付款人不予付款，不能将第 91 条的权限输出当作银行办理指令，也不能据此推定实际拒付。另有特别规定、电子票据、不可抗力中止及历史过渡案件另核。

**外部核实事项**。另按[《票据管理实施办法》](https://flk.npc.gov.cn/detail?id=ff8080816f3cbb3c016f40d3cbfc05fe)（国家法律法规数据库，2011 年 1 月 8 日修订）第 12、17、22、23、26–28 条核对保证资格、签章、约定支付密码、保证记载位置、提示日和拒绝证明。依该办法第 23 条，为出票人、付款人或承兑人保证应记于正面，为背书人保证应记于背面或粘单。《支付结算办法》第 35 条亦区分出票人、承兑人与背书人的保证位置。其他地址邮寄不能径用第 66 条第 3 款，是否有效通知另核。票据法第 47 条仅补人名和日期，不能据此认定记载位置合规。商业汇票另对照[《商业汇票承兑、贴现与再贴现管理办法》](https://www.pbc.gov.cn/tiaofasi/144941/144957/4715325/index.html)（中国人民银行、中国银保监会令〔2022〕第 4 号，2023 年 1 月 1 日起施行）第 2–4 条，电子及供应链票据另行处理。

---

## 汇票提示承兑逾期或拒绝证明缺失后还能向谁追索

[《票据法》](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3509878.html)（2004 年 8 月 28 日修正施行）第 40 条、第二章第六节与[最高人民法院关于审理票据纠纷案件若干问题的规定](https://cicc.court.gov.cn/html/1/218/62/84/12842.html)（2020 年修正，2021 年 1 月 1 日施行）。[BillSettlement](../CnLaw/Semantics/CivilCommercial/Bills/RecourseSettlement.lean) 的 `source_locations` 对接全国层 S009。限境内纸质汇票，持票资格、签章先后、时效与抗辩另核，无期后背书或司法解释第 3 条的特殊情形。

- 第 61 条和司法解释第 4、5 条。区分已请求付款而到期拒付与到期前的拒绝承兑、承兑人或付款人死亡或逃匿、被依法宣告破产或因违法被责令终止业务。第 62–64 条与司法解释第 10、70 条的证明资格、期限另核。`matching_substitute` 只认与事由匹配的第 64 条等效文书。错配时保留复核，其他被依法认可且按时提交的替代证明另有入口。
- 第 65、69 条和司法解释第 18 条。先排除持票人为出票人向前手、持票人为背书人向后手追索的两种关系（`position_iff`）。其余仅检查普通持票人或向前手主张的背书人对出票人、前手背书人的追索。到期拒付已查明，且已确认不能出示或未按期提供法定证明时，对前手背书人失权，对出票人仍保留追索（`loss_iff`、`drawer_exception`）。资料待核不推定失权，出票人例外也不免除举证。
- 候选 `c0892530751c`。第 40 条第 1 至 3 款、61 条第 2 款、63、65 条与司法解释第 18 条。见票后定期付款的汇票以出票日起一个月为提示承兑期限，日历与实际迟延另核。见票即付无需提示承兑。到期前付款人逃匿且已及时提供合法替代证明时，仍须分别判断相对人及是否满足第 40 条第 2 款失权条件。`combined_loss_iff` 合并两种失权事由，`drawer_unchanged` 证明二者均不能单独排除对出票人的追索。`flight_with_substitute` 展示对前手背书人的不同结果。无法提示是否构成逾期待复核，保留 `unresolved` 分支。`notBarred` 仅表示未因这两条失权。原 `eligible` 名单未检验提示承兑，使用联合判断时逐一调用 `combinedScreen`。
- 第 68 条第 2、3 款。`eligible_iff` 对仍未获清偿的同一汇票逐人筛选，可向尚未追索的其他人主张。每个候选编号对应一个已核定身份。`order_independent` 和 `additional_targets` 证明任意长度名单调序或分批不改变筛选结果。入选仅表示通过本模型的事由、身份与失权检查，不叠加连带债务，不裁断承兑人、付款人或保证人责任。
- 第 70、71 条各第 1 款和司法解释第 21 条。金额另限到期全额拒付、相对人责任和各项费用已核定。两段利息分别以票款、首次全部清偿额为基数，由外部按法定期间和利率核定。票款 100 分、首段利息 3 分、取证费 4 分、通知费 2 分，首次合计 109 分。全额清偿后，新利息 5 分、新通知费 1 分，再追索 115 分，取证费只计一次（`full_payment_link`、`no_double_count`）。票面金额为零、缺清偿记录或金额不符时不输出再追索额，部分清偿另核。

---

## 离婚后抚养费的免付约定与欠付余额

[《最高人民法院关于适用〈中华人民共和国民法典〉婚姻家庭编的解释（二）》](https://www.court.gov.cn/zixun/xiangqing/452771.html)（法释〔2025〕1号，依第二十三条自2025年2月1日起施行）第十六、十七条对应 `CnLaw.Semantics.ChildSupport`。限于离婚后且该解释适用的案件。协议效力、承诺内容、子女状态、因果关系和费用评价均须先查明。

- 第十六条第一款。以双方受有效免付约定约束为前提。`assess_iff` 刻画未成年或不能独立生活的成年子女请求另一方支付的两条路径。直接抚养方经济状况变化须导致原生活水平显著降低，或子女生活、教育、医疗等必要合理费用确有显著增加。数额由法院综合离婚协议整体约定、子女实际需要、另一方负担能力、当地生活水平等因素确定。
- 第十六条第二款。`referral_iff` 仅在前款但书情形下，针对另一方以直接抚养方无抚养能力为由提出的变更抚养关系请求，指向民法典第一千零八十四条，不推定变更。
- 第十七条第一、二款。`arrears` 按非直接抚养方的离婚协议约定或其他承诺逐笔计算。没有承诺或实付达到到期额时无本条余额。否则，未成年或不能独立生活的成年子女提出请求时应予支持。子女成年且能独立生活后，直接抚养方请求支付同一欠款的，依法予以支持。`further_payment` 证明续付对余额的影响，单位为分。模型只列本条明示支持的路径，不判断其他请求权。

---

## 买卖标的物的孳息（`CnLaw/Semantics/CivilCommercial/Contracts/SaleFruits.lean`）

[《民法典》第 630 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行），见 [合同编语料](../corpus/civil_code_contracts.md)。模型假设已核实孳息性质、批次互不重叠、交付的法律效力以及另约的效力和覆盖范围。顺序键只表达先后，同类孳息按整数单位计量。

| 规则或核验条件 | 模型 | 定理 |
| --- | --- | --- |
| 无另约时，交付前归出卖人，交付后归买受人 | `defaultDecision` | `default_seller_iff`、`default_buyer_iff`、`delivery_order_changes_allocation` |
| 数量及产生时间已知时，适用于该批的无条件另约优先，约定总量不符待核 | `decideBatch` | `agreement_priority`、`inconsistent_agreement_pending` |
| 同刻无法排序、缺交付证据或另约情况不明 | `PendingReason` | `default_coincident`、`missing_delivery`、`unknown_agreement` |
| 适用性待核或排除、批号重复、已知量守恒及未知量单列 | `assess` | `applicability_unknown`、`applicability_excluded`、`duplicate_ids_rejected`、`case_quantity_conserved`、`case_unknown_quantities_preserved`、`positive_case_witness` |

---

## 租赁物毁损、灭失（`CnLaw/Semantics/CivilCommercial/Contracts/LeaseCasualty.lean`）

[《民法典》第 729 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行），见[合同编语料](../corpus/civil_code_contracts.md)。仅在租赁关系和本条适用范围已确认时使用。输入分别记录毁损或灭失、致损事由能否归责于承租人，以及该事件是否导致合同目的不能实现。

| 规则与核验范围 | 模型 | 定理 |
| --- | --- | --- |
| 第一句的减租或不支付租金请求资格，不计算比例 | `rentRequest` | `rent_iff`、`rent_independent_of_purpose` |
| 第二句的解除条件，限不可归责已确认的肯定筛查 | `termination` | `termination_iff`、`purpose_switch`、`partial_and_total_examples` |
| 事件缺证、未发生、目的因果不明或目的仍可实现 | `assess` | `missing_event`、`intact_excludes_both`、`missing_purpose`、`purpose_preserved` |
| 归责缺证、争议或已认定可归责时分别核验两项请求 | `Finding.review` | `unresolved_cause`、`attributable_review` |

第二句未重述第一句的归责限定。对目的已落空但归责缺证、有争议或可归责于承租人的情形，解除问题留待法律复核。`termination_iff` 仅刻画模型肯定输出，不推导法定解除权必须以租金请求权为前提。

---

## 破产债权表异议的仲裁与诉讼

[最高法《企业破产法》规定（三）第八、九条](https://www.court.gov.cn/zixun/xiangqing/148662.html)自 2019 年 3 月 28 日施行。[法释〔2020〕18 号第十三部分及修正全文](https://www.court.gov.cn/fabu/xiangqing/282631.html)自 2021 年 1 月 1 日施行，两条文字未变。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Bankruptcy/ClaimObjection.lean)限于[企业破产法第五十八条](../corpus/enterprise_bankruptcy_law.md)的债权表异议，排除第四十八条职工清单异议及规定（三）第七条管理人对生效法律文书所定债权的处理。

第八条要求说明理由和法律依据。管理人解释或调整后仍不服，或者管理人不予解释或调整，才进入本模型的分流。材料缺失、等待处理或已解决时不输出路径，不据此判断受理。仲裁条款或协议的效力、当事人及争议范围另行核实，不能仅凭债务人与丙的约定推定约束甲乙。适用且在破产申请受理前订立的，向选定机构申请确认债权债务关系。适用性或先后不明时待核，同日也按实际先后判断。

无适用约定或仅受理后订立时，模型按诉讼路径标记债权人会议核查结束后第 1 至 15 日。核查结束日及以前单列，不计算顺延，不推断逾期失权，不将该期限套用于仲裁。第九条第一款按起诉人确定被告。债权人异议本人债权时诉债务人，债务人或其他债权人异议时诉该笔债权人。第二款按同一笔债权和参加申请确定其他共同原告，重复申请只列一次。若被告也申请作为共同原告，模型提示复核，条文本身未给出这一处理步骤。

`joint_example` 中甲乙均异议丙的同一笔债权。甲起诉，乙申请参加，两人共同诉丙。仅异议丙另一笔债权者和未申请者均不加入。第 100 日核查结束，第 115 日在窗口内，第 116 日超出窗口，当事人不变。改为受理前已有适用约定时只返回选定的第 7 号机构。`arbitration_iff`、`court_iff` 和 `court_parties` 核验分流和当事人范围。

---

## 《民法典》第957条：行纪委托物两路提存资格（#1532）

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2020年5月28日通过，2021年1月1日起施行）与 `corpus/civil_code_contracts.md` 第957条两款逐字核对。模型为 [`CommissionDeposit.lean`](../CnLaw/Semantics/CivilCommercial/Contracts/CommissionDeposit.lean)，25条公开定理逐一登记公理审计；仅作现行规则核验，不新增缺陷登记或修法建议。

> 第九百五十七条 行纪人按照约定买入委托物，委托人应当及时受领。经行纪人催告，委托人无正当理由拒绝受领的，行纪人依法可以提存委托物。
>
> 委托物不能卖出或者委托人撤回出卖，经行纪人催告，委托人不取回或者不处分该物的，行纪人依法可以提存委托物。

| 条款与核验问题 | 输入或函数 | 全称证明与非空见证 |
| --- | --- | --- |
| 第一款：依约买入、相关催告后的当前拒领、无正当理由缺一不可 | `PurchaseFacts`, `purchaseFinding`, `assess` | `purchase_eligible_iff`, `purchase_nonconforming`, `purchase_without_demand`, `purchase_no_current_refusal`, `purchase_justified` |
| 第一款：理由缺证不等于无理由；催告证据、事实冲突及法律评价分开 | `Finding`, `qualifyingDemand`, `justifiedRefusal` | `purchase_reason_status`, `purchase_demand_status` |
| 第二款：不能卖出或撤回出卖，任一已证实事由即可，两者也可并存 | `SaleFacts`, `either` | `sale_eligible_iff`, `sale_either_ground_suffices`, `sale_no_ground`, `sale_unsettled_ground` |
| 第二款：无相关催告、已取回、已妥善处分均排除本路径当前资格 | `qualifyingDemand`, `takenBack`, `properlyDisposed` | `sale_without_demand`, `sale_taken_back`, `sale_properly_disposed`, `sale_demand_status`, `sale_handling_status` |
| 两路仅判断可依法提存，不认定已提存、视为交付或债务消灭 | `Qualification`, `Assessment` | `effects_remain_unassessed`, `eligibility_without_effect_findings` |
| 两款三种正向场景都可实际满足 | `purchaseWitness`, `cannotSellWitness`, `withdrawnWitness` | `all_routes_inhabited` |

**第二款的处理方式。** 原文“不取回或者不处分”保持原样引用。这里将取回与妥善处分作为处理同一委托物的替代方式；已完成其中任一方式便不再将该物视为仍待处理。实现要求当前既未取回、也未妥善处分，防止把“已取回但没有另行处分”或“已妥善处分但没有取回”误判为可继续提存，并未要求委托人同时完成两种处理。`properlyDisposed` 指已核定足以解决该物处理义务的处分；单纯口头承诺、无效指示或仍有争议的处分不得直接填为 `confirmed`。该限定对应本议题“已妥处”的验收边界。[江苏法院网王睿冰2013年释义](https://www.jsfy.gov.cn/article/55623.html)对旧《合同法》第420条相同句式的说明可作背景佐证，**不是司法解释或独立有拘束力法源**，本模块不据其增加固定期限。

**证据与认定边界。** `Finding.confirmed/refuted/missing/conflicting/reserved` 分别表示肯定、否定、缺证、同一命题同一时点的证据冲突，以及材料已有但法律评价待核。只有外部核定“理由不成立”才能输入 `justifiedRefusal = refuted`。`qualifyingDemand = confirmed` 要求行纪人对同一物的本次受领或取回/处分已作有效催告，而且当前不履行属于该催告之后应处理而未处理的状态；仅曾发通知、只有催告前拒领、尚未届可评价时点均不满足，先后顺序缺证用 `missing`，适当性待评价用 `reserved`。没有内置统一天数。

`both` 在有已证实否定要件时直接排除本路径；没有确定阻断时，相关未决要件依次保留冲突、缺证、认定待核。`either` 在一个独立事由已经成立时，不因另一事由未知而撤销已充分成立的前提。这是资格判定的关联性规则，输入记录仍须保留；输出不是完整证据台账，也不自动识别原始材料的矛盾。相同输入项的冲突须由输入者明确标记，先拒领后已经妥处则应更新当前事实，不应误记为冲突。第二款的结构没有第一款的“正当理由”字段，不机械增设该要件。

**适用范围。** 行纪关系、该版本适用、同一委托物及同一判断时点由外部核实。`conditionsNotMet` 仅否定所选第957条路径；不排除第570条等其他依据。第955条买卖效力、第570—574条依法提存程序及后果、第557条债务终止另核，不把本条资格等同于这些事项。`Assessment` 的提存成立与债务消灭均为 `none`，含义为“本模块未作认定”，不是认定二者不存在。本条没有金额计算，未人为引入价值、费用或金额门槛。

[合成验收回放](../scripts/judgments/commission_deposit_1532.lean)覆盖40项资格组合及3项后果边界，明确不是裁判案例。三种正向见证以及无催告、正当理由、已取回、已处分、缺证、冲突、评价待核均有覆盖；一般性质由上述非空全称定理保证。

---

## 法源与范围

- 《中华人民共和国民法典》第958、959条，自2021年1月1日起施行。
- [官方全文（天津市通信管理局）](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)
- 仓库语料：`corpus/civil_code_contracts.md`
- 模块：`CnLaw.Semantics.CivilCommercial.Contracts.CommissionSettlement`
- 命名空间：`CnLaw.Semantics.CommissionSettlement`

第958条分为两款，第959条为同一自然段中的两句。

## 事实与判定

`Facts` 仅接受已核实且相互一致的事实。布尔值 `false` 表示事实已核定为否，不表示缺证。事实缺失、矛盾或约定效力不明时，应先补证或审查。

`Completion` 的 `.none`、`.partDone`、`.full` 分别表示未完成、部分完成、全部完成。

- 第958条第一款：行纪人与第三人订立合同后，行纪人直接享有该合同权利、承担该合同义务。不排除委托人依据其他规范享有的权利。
- 第958条第二款：订约、第三人不履行、委托人受损及因果关系均成立时，触发法定赔偿规则。有相关另约时转入约定审查，不直接认定免责。
- 第959条第一句：部分或全部完成委托事务均产生支付相应报酬的义务，不推定报酬金额、比例或付款期限。
- 第959条第二句：已独立核定报酬逾期未支付，且对象为委托物时，进入特别留置规则。有相关另约时转入约定审查。

`compensationAgreement` 与 `lienAgreement` 分别表示赔偿规则与留置规则的相关另约，两者独立。

`Outcome.notTriggered` 表示本模型所对应的规则未触发；`statutoryDefault` 表示法定默认规则触发，在留置分支仅表示特别条件满足；`reviewAgreement` 表示须审查相关约定。

报酬义务与到期事实分别判断，不从完成程度推定逾期，也不从逾期反推完成程度。

## 定理映射

| 法条 | 定理名 | 证明内容与边界 |
| --- | --- | --- |
| 958第一款 | `direct_rights_and_duties_iff` | 直接权利、直接义务分别等价于已订约，不判断具体合同内容。 |
| 958第二款 | `compensation_basis_iff` | 四项赔偿基础事实须同时成立。 |
| 958第二款 | `compensation_default_iff` | 赔偿基础成立且无相关另约，触发法定默认赔偿。 |
| 958第二款 | `compensation_review_iff` | 赔偿基础成立且有相关另约，转入约定审查。 |
| 958第二款 | `compensation_not_triggered_iff` | 赔偿基础不成立时本规则不触发。 |
| 958第二款 | `no_damage_no_compensation` | 无损害不触发本赔偿规则。 |
| 958第二款 | `no_causation_no_compensation` | 无因果关系不触发本赔偿规则。 |
| 959第一句 | `remuneration_duty_iff` | 部分或全部完成触发相应报酬义务，不定金额或期限。 |
| 959第一句 | `no_completion_no_remuneration` | 未完成不触发本句报酬义务。 |
| 959第二句 | `lien_basis_iff` | 报酬逾期、未支付及对象为委托物三条件并存。 |
| 959第二句 | `lien_default_iff` | 三条件成立且无相关另约，特别留置条件满足。 |
| 959第二句 | `lien_review_iff` | 三条件成立且有相关另约，转入约定审查。 |
| 959第二句 | `lien_not_triggered_iff` | 特别条件不齐备时本规则不触发。 |
| 959第二句 | `not_overdue_no_special_lien` | 未逾期不触发特别留置规则。 |
| 959第二句 | `paid_no_special_lien` | 无未付报酬不触发特别留置规则。 |
| 959第二句 | `other_property_no_special_lien` | 非委托物不满足特别留置条件。 |
| 958–959 | `compensation_agreement_independent` | 单独改变赔偿另约不影响直接权义、报酬和留置判定。 |
| 958–959 | `lien_agreement_independent` | 单独改变留置另约不影响直接权义、赔偿和报酬判定。 |
| 958–959 | `positive_witness` | 具体正例验证直接权义、法定赔偿、报酬义务及特别留置条件，避免空真。 |
| 958–959 | `agreement_witness` | 分别及同时设置两种另约，验证各自独立的约定审查结果。 |
| 958–959 | `negative_witness` | 验证未订约、无不履行、无损害、无因果、未完成、全部完成、未逾期、已支付及非委托物的边界。 |

## 排除与边界

不计算报酬金额或赔偿数额，不判断约定效力及具体法律后果，不将特别条件满足等同于完整留置权成立或可实现。

留置权的一般要件（包括合法占有）、限制、实现程序及优先顺位不在本模块内。不触发本模型规则不等于排除其他法律依据。

排除第955条的价格偏离与差额补偿、第957条的提存。

## 验证命令

`lake env lean CnLaw/Semantics/CivilCommercial/Contracts/CommissionSettlement.lean`

---

## 公司解散后存续的条件和清算事由

[公司法](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年 12 月 29 日修订，2024 年 7 月 1 日起施行）第 229、230、232 条 · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Company/CompanyContinuation.lean)

按第 229 条第 1 款，每次核验一个已认定的解散事由。第（一）项包括章程规定的营业期限届满或其他章程解散事由出现，第（二）项为股东会决议解散。仅这两项且尚未向股东分配财产时，才可按第 230 条修改章程或经股东会决议存续（`eligible_iff`）。这两项与第（四）项依法被吊销营业执照、责令关闭或被撤销、第（五）项法院依第 231 条解散，均在第 232 条第 1 款解散时应清算的范围内。第（三）项因合并或分立需要解散不在该列举内（`liquidation_iff`）。

`assess` 先核资格，再核计票。需计票时，记录缺失、赞成超过出席或出席超过总表决权返回 `none`。出席表决权为零时，一致记录判为未达标。两条路径均以核定的表决权为单位。有限责任公司按全体表决权、股份有限公司按出席股东所持表决权计算，正分母下最低赞成数为三分之二向上取整（`minimum_yes`、`one_vote_boundary`）。在具备资格且记录一致、出席表决权为正时，仅股份公司达标当且仅当 `2 × 出席 ≤ 3 × 赞成 < 2 × 全体`（`divergence_iff`）。

限普通股东会表决。召集、章程附加条件及第 146 条可能要求的类别股表决另核。未处理事由竞合、无股东会的特别安排、解散公示、清算组组成与期限、赔偿责任或存续后的程序处理。

---

## 公司强制注销的异议与重启

[公司法第 241 条](https://www.samr.gov.cn/xyjgs/flfg/art/2024/art_d4e84936a8a744f8928ac7aec7594345.html)（2023 年修订，2024 年 7 月 1 日施行）与[强制注销公司登记制度实施办法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2025/art_696b5a2d68c44a058d0ff9c3eac7bc95.html)（市场监管总局令第 105 号，2025 年 10 月 10 日施行）。[Lean 证明](https://github.com/lean-cn-law/lean-cn-law/blob/main/CnLaw/Semantics/CivilCommercial/Company/CompanyDeregistration.lean)

| 条款 | 可执行判断与边界 |
| --- | --- |
| 办法第 2、3、20 条 | 自吊销营业执照、责令关闭或被撤销起满三年未申请注销，登记机关可以启动。法律、行政法规或国务院决定规定注销前须经批准的公司排除在外。拟强制注销时应通过国家企业信用信息公示系统公告并记于公司名下。90 日满足公司法至少 60 日的下限。 |
| 第 4、5 条 | 只处理一件异议，外部核实相关部门、债权人或其他利害关系人的身份，公示系统或书面渠道，以及理由与材料。第 1 至 90 日均可提出。自收到申请起 7 个工作日内形式审查。材料不齐或形式不符且机关认为需要补正时，一次性告知补正材料和期限。待审或待补正均阻断制书。成立应终止程序，不成立应说明理由并书面告知。 |
| 第 6 条 | 终止后公司应及时清算并依法申请注销。`mayStart` 按最新程序历史判断，历史不明不放行。重启只取本办法下的终止日，满三年仍未申请才可再次启动。 |
| 第 7 条 | 按公告届满且无异议或届满且异议不成立进入制书阶段，10 个工作日内制作决定书，参照民事诉讼法送达。因通过登记的住所或经营场所无法联系被列入经营异常名录的，可以通过公示系统公告送达，发出公告经过 30 日视为送达。 |
| 第 9 条、公司法第 241 条第 2 款 | 实际强制注销登记之日公司终止，原公司股东与清算义务人各自已有责任保持不变。 |

分阶段核验，假定前序程序合法。日期键、各起点至评估日的完整日历月数、已过公告日数和工作日数由外部核定。第 7 条没有单列异议不成立的计时公式，本模型按公告届满与不成立认定两者均已具备时核定制书起点。逾期不推定审查结果。公告及决定书内容、材料真伪、名称管理、分公司参照适用与注销后恢复登记另行核实。

---

## 《公司法》第 222、223 条与分立前债务的对外责任 (`CnLaw/Semantics/CivilCommercial/Company/CompanyDivision.lean`)

第 222 条规定财产相应分割、编制资产负债表及财产清单，并要求自分立决议之日起十日内通知债权人、三十日内在报纸上或者国家企业信用信息公示系统公告。模型将财产分割、内部划债、通知、异议和公告列为独立背景事实。`background_independent` 证明固定债务、分立时点和协议后，改变这些事实不改变查询结果。模型不评价程序合规性。

第 223 条的查询逐一覆盖名册中任意公司。事件序号表示实际先后，同日可有先后。债务在分立时或之后发生，返回 `outside`（`outside_iff`）。对分立前债务：

- 未达成协议时，任何内部单独分担安排及通知后沉默均保留连带责任（`no_agreement`、`internal_and_silence`）。
- 有协议时，非书面、达成时已到或已过分立时点、债权人或债务标识不符、清偿安排未改变，恰为仍走默认规则的全部情形（`joint_iff`）。
- 符合条件且指定唯一承担公司时，区分该公司与其余公司（`sole_allocation`、`excluded_iff`）。其他清偿另约返回 `consultTerms`，须查协议内容（`other_terms`）。

输入须先核定名册、余额及协议效力。每次提供一份待判断的原公司协议，或已查明无协议。证据不明、多个协议的冲突、其他责任依据及内部追偿留待另行判断。本专题不作漏洞认定。

---

## 董事、高级管理人员致害时的赔偿与指示人连带责任

[《公司法》2023 年修订本](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)自 2024 年 7 月 1 日施行。[模型](https://github.com/lean-cn-law/lean-cn-law/blob/main/CnLaw/Semantics/CivilCommercial/Company/CompanyDutyLiability.lean)以已认定的身份、因果关系和各条时际适用为前提。高级管理人员、控股股东、实际控制人的身份按第 265 条第 1 至 3 项核实。对施行前的事实，须另核[法释〔2024〕7号](https://www.court.gov.cn/zixun/xiangqing/436481.html)第 4 条第 5 项。当时法律、司法解释未作规定的该类指示责任纠纷适用第 192 条。依第 7 条，施行前已终审后申请再审或法院按审判监督程序决定再审的案件适用当时的法律、司法解释。

| 条文 | 输入与输出 | 全称证明 |
| --- | --- | --- |
| 第 191 条 | 董事或高级管理人员执行职务致他人损害，公司赔偿。行为人有故意或重大过失时也赔偿。 | `company_iff`、`individual_iff` 分别给出充要条件。`company_persists`、`ordinary_to_gross` 核对过错变化。 |
| 第 192 条 | 控股股东或实际控制人指示该董事或高级管理人员实施损害公司或股东利益的行为，返回指示人与行为人的连带责任组合。 | `joint_iff` 核对全部条件与双方身份。`mismatched_direction` 排除对象或行为错配。主体编号统一，同一人不能与自己组成连带责任对。这项输入校验不判断其其他责任。 |

按同一公司、同一行为逐项核对，职务致害与受指示损害利益可并存。`customer_only` 证明仅有客户损失时，任意指示均不足以触发第 192 条。输出仅限两条明文，不裁定其他请求权、追偿或赔偿份额。

---

## 职工董事席位与监事会例外

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年修订，2024 年 7 月 1 日施行）第 68 条第 1 款经第 120 条第 2 款适用于股份有限公司。见 `corpus/company_law.md` 与 `CnLaw/Semantics/CivilCommercial/Company/CompanyEmployeeDirector.lean`。下列判断限适用一般规则、设董事会的有限责任公司和股份有限公司。第 75、128 条不设董事会的情形和第 173 条国有独资公司等特别规则返回 `none`。

- `required_iff` 以已核实的职工人数和监督机构为输入。满 300 人且未同时满足依法设监事会、监事会有本公司职工代表两项条件，才强制设置职工董事。监事会合法性须另按第 76、130 条等核实，包括职工代表比例。仅设一名监事（第 83、133 条）也不满足例外。
- 第 69 条及第 121 条第 1、2 款下，审计委员会可行使监事会职权，职工董事可以加入。仅设该委员会不触发例外。`crossing_iff` 刻画固定安排下增加一人触发义务的唯一边界。`mandatory_mono` 和 `release_iff` 证明已有义务且人数不减时，唯有符合监事会例外才能解除该项要求。
- `assess` 区分可不设、应设而缺、均经民主选举、存在选举瑕疵。已有席位时，无论是否强制，均须由本公司职工通过职工代表大会、职工大会或其他形式民主选举。只评价这两项要求，不判定整体治理合法性或选举效力。

---

## 《公司法》第十四章法律责任（第 250–256、259–261、263 条）：清算虚假记载基数落空、主从/跨条罚则倒挂与民事优先清偿

基于 2023 年修订、2024 年 7 月 1 日起施行的[《中华人民共和国公司法》](../corpus/company_law.md)第十四章（第 1331–1370 行），联动核对 2018 年修正《公司法》第 198、199、200、201、202、204、210、211、212、214 条、2024 年修改《会计法》第 40–41 条、2021 年修订《行政处罚法》第 35 条第 2 款、《行政执法机关移送涉嫌犯罪案件的规定》第 11 条与最高人民法院指导性案例 211 号、国务院令第 746 号《市场主体登记管理条例》第 44–46 条，以及国家市场监督管理总局令第 95 号《公司登记管理实施办法》（2025 年 2 月 10 日施行）第 26 条。违法基数输入统一以整“分”（`Nat`）计量，罚款区间采用百分之一分（`centiFen = 0.01 分 = 10⁻⁴ 元`）精确闭区间表达，第 263 条财产清偿采用整“分”台账（[`LegalLiabilityPenalties.lean`](../CnLaw/Semantics/CivilCommercial/Company/LegalLiabilityPenalties.lean)）。

| 法定条款与配套依据 | 规范主题与边界 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第 251、255、259、260 条第 2 款、第 261 条 | 货币尺度一致性（`1 元 = 100 分`、`1 万元 = 1,000,000 分`）；区分法定必罚（“处以”）与裁量处/并处（“可以处以 / 可以并处”）；第 251 条在 5 万元处连续衔接（注记第 2 句“情节严重的”句内主管人员分句结构）；第 255、259、261 条幅度良定；第 260 条第 2 款以已责令限期登记且逾期未登记为前置要件（待核实返回 `none`） | `FineModality`、`FineBand`、`proportionalFineOnFenHolds`、`art251OrdinaryCompanyBand`、`art251SeriousCompanyBand`、`art251SeriousManagerBand`、`art255NoticeOmissionBand`、`art259MisuseNameBand`、`art261ForeignBranchBand`、`Art260ChangeRegAction`、`evalArt260Para2` | `currency_scale_consistent`、`proportionalFineOnFen_iff_cross_mul_and_nonempty`、`art251_ordinary_serious_boundary_continuous`、`chapter14_fixed_bands_well_formed_and_modality`、`art260_para2_precondition_gate` |
| 《公司法》第 256 条 × 第 254 条 × 2024《会计法》第 41 条（回应 #443 第 18 项） | 清算阶段三类违法行为并列，对责任人员统一处 1 万–10 万元罚款，但公司 5%–10% 罚款基数仅含隐匿财产或未清偿债务前分配财产金额；单纯虚假记载时三种基数口径下公司罚款均归零；单纯清算财产清单（第 234 条第（一）项）虚假记载在财政转致候选解释下亦无公司罚款依据；补丁采用两级容斥去重（消除两表重计及隐匿漏记重计），保证违法基数恒为正且绝不二倍/三倍重计 | `Art256LiquidationFacts`、`Art256BaseReading`、`evalArt256CompanyBaseFen`、`art256CorporateSanctionCandidates`、`evalArt256PatchedCompanyBaseFen` | `art256_invalid_or_clean_returns_none`、`art256_readings_diverge_on_concurrent_acts`、`art256_pure_false_record_collapses_all_readings`、`art256_pure_inventory_false_record_gap_robust`、`art256_patched_positive_conservative_and_deduplicated` |
| 《公司法》第 250 条 × 《市场主体登记管理条例》第 45 条第 1 款 × 总局令第 95 号第 26 条 | 统一校验“取得公司登记”及虚报注册资本分支“适用注册资本实缴登记制”前提；`0 < 3 * uFen < 100,000,000`（不足 33.33... 万元）时公司最高罚款低于同条虚假材料最低罚 5 万元，`0 < uFen < 20,000,000`（不足 20 万元）时低于 2023 修法新增主管人员最低罚 3 万元（例：虚报 10 万元公司最高罚 1.5 万元）；补丁 `[max(5万, 5% u), max(30万, 15% u)]` 双向消解上下限倒挂且在 `≥ 200 万元` 与原法重合；2025-02-10 起申请办理登记阶段中介善意不知情免罚、明知/应知代办协助上限 10 万元与以自己/冒用名义从重分流 | `Art250RegistrationFraud`、`evalArt250CompanyFineHolds`、`evalArt250PatchedBoundsCentiFen`、`Samr95IntermediaryConduct`、`evalSamr95Art26` | `art250_precondition_guard`、`proportional_5_15_nonempty_of_fen`、`art250_overstated_below_false_material_floor_iff`、`art250_company_ceiling_below_manager_floor_iff`、`art250_ten_wan_double_inversion_witness`、`art250_patched_complete_properties`、`samr95_art26_temporal_scienter_and_mode_gate` |
| 《公司法》第 253 条 × 第 252 条（对照 2018 旧法第 199、200 条双版本沿革） | 2018 旧法第 199 条（`[20181026, 20240701)`）字面仅以“虚假出资金额”为基数（单纯未按期交付基数为 0）且第 199、200 条均无主管人员罚则；2023 修法将第 253 条抽逃出资主管人员罚款设为第 252 条的 3 倍（3 万–30 万元 vs 1 万–10 万元），但股东罚款沿用无保底 5%–15%，致不足 33.33... 万元时低于第 252 条一般情形决定罚款起点 5 万元、不足 20 万元时低于同条主管人员最低罚 3 万元；补丁 `[max(5万, 5% w), max(30万, 15% w)]` 消除全部倒挂并在 `≥ 200 万元` 保守重合 | `evalArt199LiteralBaseFen2018`、`evalWithdrawalRegimeAtDate`、`evalArt253ShareholderFineHolds`、`evalArt253PatchedBoundsCentiFen` | `art253_domain_guard`、`art253_manager_fine_three_times_art252`、`company2018_to_2023_edition_evolution`、`art252_discretionary_zero_vs_art253_mandatory_positive`、`art253_withdrawal_ceiling_below_art252_imposed_floor_iff`、`art253_shareholder_ceiling_below_manager_floor_iff`、`art253_patched_complete_properties` |
| 《公司法》第 263 条 × 2021《行政处罚法》第 35 条第 2 款 × 指导性案例 211 号 | `availableAssetsFen` 明确为既往已实际缴纳罚款（不可退回）流出公司账户后清偿时点剩余可执行财产快照；核定未缴不折抵罚金、实缴超核定错账拒绝为 `none`、移送前未处行政罚款不再叠加罚款；对 `crimFine < imposed ∧ paid < imposed` 并列“刑事罚金封顶吸收读法”与“不撤销原决定差额存续读法”并证成一致充要条件；两读法下均严格满足三项守恒与民事赔偿绝对优先，不虚构公法内部受偿顺位 | `SameActPublicLiability`、`AdminCriminalExcessReading`、`Art263LiabilityLedger`、`evalSameActNetPublicDueFen`、`settleArt263Waterfall` | `art263_overpaid_input_rejected`、`art263_excess_readings_agree_iff`、`art263_unpaid_admin_fine_does_not_offset_criminal`、`art263_no_prior_admin_fine_no_double_imposition`、`art263_paid_offset_caps_at_zero`、`art263_waterfall_triple_conservation`、`art263_strict_civil_priority`、`art263_assets_within_civil_leaves_zero_for_public` |

范围说明：本模块仅核验上述条文的行政罚款算术幅度、法定前置事实、跨法罚金折抵净额及民事赔偿优先顺位；《行政处罚法》第 32、33 条从轻、减轻或不予处罚情节、吊销营业执照裁量、中介违法所得没收核定及刑事定罪量刑由外部程序独立认定。

---

## 公司不能利用商业机会时，董事能否经营同类业务？

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023 年 12 月 29 日修订，依第 266 条自 2024 年 7 月 1 日施行）。`CnLaw/Semantics/CivilCommercial/Company/CompanyOpportunity.lean` 仅处理董事、监事、高级管理人员。机会归属、业务是否同类及收入因果关系均须事先查明。

- 第 183 条针对利用职务便利为自己或他人谋取属于公司的商业机会。向董事会或股东会报告并依章程经董事会或股东会决议通过，或公司依法律、行政法规、公司章程中的任一依据不能利用该机会，均可排除本条违反。单纯不愿利用不计入后一项。
- 第 184 条针对自营或为他人经营与任职公司同类的业务。模型按报告和依章程决议通过两项均须具备理解，分事项独立输入。决议效力由外部核实，包括第 185 条的关联董事回避及无关联董事出席不足三人时移交股东会。`violation183_iff`、`violation184_iff` 刻画违反的充要条件，`bar_scope` 证明第 183 条第二项不改变同业经营判定。
- 第 186 条涵盖违反第 181 至 184 条所得的收入。这里只计算后两条涉及的部分。每笔来源已查明的收入以分计，混合来源先拆分，同一笔收入即使同时源于两项违反也只输入一次。`barred_income` 证明第二项例外成立且另有违规同业经营时，仅与该经营有因果联系的收入归公司。`income_positive_iff`、`income_le_receipt`、`zero_income` 和 `one_fen_iff` 核验正值、上限和零分、一分钱边界。

---

## 公司人格否认与财产独立举证

[《中华人民共和国公司法》](https://jiangsu.chinatax.gov.cn/art/2023/12/29/art_23636_979.html)（2023年12月29日修订，第二百六十六条规定自2024年7月1日起施行）第二十三条。模型见 `CnLaw/Semantics/CivilCommercial/Company/CompanyVeil.lean`。以本版适用为前提，不判定时际效力、控制关系或证据是否充分。

- 第一款。每个 `Episode` 固定一名已认定的股东和同一行为。滥用法人独立地位、滥用股东有限责任、逃债、严重损害公司债权人利益须同时成立。`vertical_iff` 另核对债务人名册与所涉公司，不要求控制权。
- 第二款。`horizontal_iff` 要求债务人与被追责的另一家公司不同，且同属一次行为中该股东控制并实际利用的公司。模型限于组内至少一家公司的债权人因该行为受严重损害的场景。按公司记录损害，`harm_is_local` 证明横向连带不能替代第一款对特定公司债权人受损的认定。股东身份是输入，不要求直接持有每一家公司的股份。`reciprocal` 与 `no_stitching` 证明任一方向均成立且不能跨记录拼接。原债务人的清偿义务另计。
- 第三款。`sole_iff` 按完整名册中的唯一身份核对，空表不触发，重复编号不增加人数。仅不能证明财产独立时触发，未决或证明成功均不触发本款。`shareholder_iff` 保留第一、三款任一或同时成立的情形。

---

## 破产受理后的续营借款

[《企业破产法规定（三）》第 2 条第 1 款（2020 年修正）](https://www.court.gov.cn/fabu/xiangqing/282631.html)参照[企业破产法第 42 条第 4 项](../corpus/enterprise_bankruptcy_law.md)。`ContinuationLoan.eligible_iff` 核对主体、用途及借款前的会议决议或首次会议召开前的法院许可。`relative_priority` 区分普通债权与既存特定财产担保。另设抵押适用第 2 款，详见[模型边界](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/topics/civil-commercial/continuation-loan.md)。

---

## 买卖中多交部分的价款和通知（`CnLaw/Semantics/CivilCommercial/Contracts/SaleExcess.lean`）

[《民法典》第 629 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限已核实的同质货物、同一数量单位、多交部分整体接收或拒收。按约定单价计算增量，单位为分。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 交付不足或恰好相等，不进入多交分支 | `assess` | `no_excess_iff` |
| 接收时增量价款与合同数量对应价款之和等于全部交付价款 | `extraPrice` | `accepted_price`、`price_conservation`、`only_acceptance_charges` |
| 拒收须及时通知，选择、价格或通知及时性缺证单列 | `noticeDue` | `refusal_notice_iff`、`unresolved_inputs`、`excess_examples` |

## 检修中断供电和灾害断电（`CnLaw/Semantics/CivilCommercial/Contracts/PowerInterruption.lean`）

[《民法典》第 652、653 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限计划检修已中断供电、自然灾害断电两种情形。按国家有关规定核定事先通知和及时抢修的履行情况。因果关系指未履行相应义务与用电人损失之间的联系。排除欠费停电和赔偿数额裁量。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 检修查事先通知，灾害查及时抢修 | `duty`、`performed` | `maintenance_route`、`disaster_route` |
| 违反义务、正数损失（分）、因果关系均成立才肯定责任 | `assess` | `liability_iff`、`same_loss_switch` |
| 按适用义务分别保留履行、损失和因果证据。各项可同时标记缺证、证据冲突或待核裁量 | `Evidence`、`Report` | `evidence_preserved`、`simultaneous_review` |
| 已履行或损失为零，却同时肯定本项违约致损时，责任基础转为事实矛盾待核，保留原始履行结论 | `screen` | `inconsistent_iff`、`loss_boundaries`、`interruption_examples` |

## 承揽中定作人不协助的救济（`CnLaw/Semantics/CivilCommercial/Contracts/WorkAssistance.lean`）

[《民法典》第 778 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。先判断最初是否需要协助、未协助及其与不能完成的因果关系，再按有效催告后的进展判断解除。外部核定合理期限、履行和届满事实。催告、顺延记录最初资格，不计算顺延天数，也不处理第三人承揽。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 协助义务、催告及顺延的条件 | `assess`、`both` | `duty_tracks_need`、`both_true`、`demand_iff`、`extension_matches_demand` |
| 解除须具备催告基础并在合理期限届满后仍不履行 | `mayTerminate` | `termination_iff`、`mere_delay`、`early_or_cured` |
| 缺证保留未知，催告前与届满后对照 | `Stage`、`Result` | `incomplete_record`、`assistance_examples` |

## 承揽成果分批交付与报酬到期（`CnLaw/Semantics/CivilCommercial/Contracts/WorkDeliveryFee.lean`）

[《民法典》第 782、510 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。输入同一合同截至核算日的到期依据和经核实可用于抵充本次到期报酬的累计付款（分）。专用于未来批次的款项不计入。抵充范围未明时传入 `none`，余额待核。按交付核算时，须先核实完整台账、每批对应的报酬及交付状态，批号唯一不代替实物核查。不涉及留置权。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 约定优先，其次为依第 510 条确定的期限，证据不足不推定已穷尽补充途径 | `Schedule`、`assess` | `agreed_priority`、`resolved_priority`、`unknown_schedule` |
| 仍无法确定时按交付部分计取报酬，缺台账或重号待核 | `deliveredFee` | `fallback_due`、`delivered_append`、`skip_undelivered`、`missing_ledger`、`repeated_id` |
| 到期余额与未抵充金额守恒，已付不明待核 | `settle` | `settlement_conservation`、`positive_balance_iff`、`missing_paid`、`partial_example` |

## 客运迟延与服务等级变化（`CnLaw/Semantics/CivilCommercial/Contracts/PassengerDisruption.lean`）

[《民法典》第 820、821 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限定有效客票，迟延或其他不能正常运输情形、损失因果、归责、擅自降级和减收标准均由外部核实。分别核验请求，不叠加两次退票。排除伤亡、行李损害。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 第 820 条及时告知提醒、必要安置、依请求改乘或退票与损害赔偿分开 | `delay`、`service`、`damages` | `service_independent`、`nonattributable_still_assist`、`damages_iff`、`uncertain_causation` |
| 第 821 条擅自降级按请求退票或减收，升级不得加收。减收金额以分计，须为正且不超过已付票款 | `fare` | `downgrade_refund`、`reduction_iff`、`missing_reduction`、`upgrade_no_surcharge` |

## 委托事务预付与必要垫款（`CnLaw/Semantics/CivilCommercial/Contracts/MandateAdvance.lean`）

[《民法典》第 921 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限已成立委托关系中同一笔事务支出。台账按分记录实际用于该项支出的预付款和受托人独立垫款，二者不得重叠。缺台账或来源无法核实则待核。排除报酬和转委托。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 委托人预付义务与事后偿还分开，不从资金缺口推定垫付 | `assess`、`Ledger` | `prepayment_duty`、`no_gap_inference`、`missing_ledger`、`inconsistent` |
| 仅对实际必要垫款确认本金与利息义务，利率或期间未知不计算利息金额 | `reimbursement`、`interestBasis` | `necessity_pending`、`actual_outlay`、`no_double_count`、`missing_interest_basis` |

## 物业费拒付与催收（`CnLaw/Semantics/CivilCommercial/Contracts/PropertyFeeCollection.lean`）

[《民法典》第 944 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。服务合规须同时满足约定和有关规定。以核定的违约逾期余额（分）及有效催告后的合理期限阶段为输入，不裁判服务质量、诉讼受理或仲裁权限。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 仅以未接受或无需接受服务拒付，其他理由或缺证待核 | `objection` | `sole_ground_iff`、`missing_service` |
| 催告、等待、届满仍未付及付清 | `route` | `unpaid_timeline`、`escalation_iff`、`paid_in_full`、`unknown_arrears` |
| 物业服务人不得停电、停水、停热或停气催费 | `cutoffAllowed` | `cutoff_never_authorized` |

## 行纪交易指定价（`CnLaw/Semantics/CivilCommercial/Contracts/CommissionPrice.lean`）

[《民法典》第 955、510 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。指定价、实际价和补偿额为同一交易的可比金额（分）。特别价格指示及遵守情况由外部核实。补偿不足仅报告尚差金额，不推导交易无效。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 低卖、高买的同意及补差下界 | `assess` | `trade_symmetry`、`consent_suffices`、`payment_threshold`、`buy_payment_threshold`、`one_fen_short` |
| 有利差额按约处理增酬，依第 510 条仍无法确定时利益归委托人 | `Bonus` | `favorable_branches` |
| 特别指示与价差分别报告 | `Report` | `special_instruction`、`pending_instruction`、`instruction_independent_of_price`、`simultaneous_findings_examples` |
| 缺证、证据冲突与待人工判断分列 | `Fact` | `unverified_price`、`adverse_pending_evidence` |
| 价差、剩余补偿额与对委托人的效力 | `PriceResult` | `adverse_calculation`、`shortfall_requires_review`、`at_target`、`price_examples` |

## 中介报酬和费用（`CnLaw/Semantics/CivilCommercial/Contracts/BrokerRemuneration.lean`）

[《民法典》第 963、964、510 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。是否因中介促成合同成立由外部认定。媒介分摊限合同双方，金额单位为分。排除第 965 条跳单。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 促成时委托人付酬，媒介促成时双方均摊，活动费用归中介人 | `allocate`、`assess` | `client_only`、`equal_iff`、`successful_split`、`odd_fee_preserved`、`success_costs` |
| 依第 510 条仍不能确定报酬时根据劳务合理确定，缺证另列 | `FeeBasis` | `unresolved_fee`、`unknown_success` |
| 未促成时无报酬请求，仅按约请求已核实且受约定覆盖的必要支出 | `Expenses` | `failure_bars_fee`、`necessary_expense_iff`、`missing_expense_evidence` |

## 民事合伙损益分配与追偿（`CnLaw/Semantics/CivilCommercial/Contracts/PartnershipRecourse.lean`）

[《民法典》第 972、973 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限已核实成员名册的民事合伙。将追偿人列在首位，其余成员按固定顺序输入。利润和亏损分别选用相应权重，内部债务分担比例须另行确认。

| 核验事项 | 模型 | 定理 |
| --- | --- | --- |
| 约定优先，无约定或不明确时协商，协商不成看实缴，确认比例无法确定才平均分担 | `allocate` | `contract_first`、`consultation_next`、`paid_in_next`、`equal_last` |
| 缺证、人数不符、权重和为零时待核，各份额分子之和等于总额乘共同分母 | `checked`、`parts` | `missing_stops`、`invalid_weights`、`share_conservation` |
| 对外连带与内部追偿分开；本次实付须对应同一笔债务，超债务额待核 | `assessDebt`、`recover` | `external_independent`、`unknown_internal`、`inconsistent_payment`、`within_iff`、`exact_threshold`、`excess_exact` |

分子以分计，分母为正权重和。超额仅核算相对本人份额的差额，不决定对各合伙人的最终执行金额。

---

## 仓储物提取与提存资格（`CnLaw/Semantics/CivilCommercial/Contracts/WarehousePickup.lean`）

[《民法典》第 914–916 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限仓储合同。请求人资格、期限、凭证效力、必要准备时间、催告效力、合理期限及加收金额均由外部核实。按分计费。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 无约定或约定不明确时，存货人、仓单持有人可随时提取，保管人请求提取须给必要准备时间。缺证不视为期限未约定 | `access` | `open_term_parties`、`unknown_timing` |
| 到期凭仓单、入库单等有效凭证提取。提前不减收，逾期提取须加收，增额未核定时待核 | `access`、`fee` | `sufficient_voucher`、`no_early_reduction`、`late_unpriced`、`positive_increment` |
| 期满未取可催告，催告合理期限届满仍未取可提存。费用与提存条件分开 | `nextStep`、`assess` | `deposit_iff`、`picked_ends_notice`、`fee_ignores_notice`、`notice_ignores_fees`、`collection_examples` |

提取时间仅用于实际提取后的收费核验。提存资格不证明已实际提存、提存成立或债务消灭。

## 赠与财产瑕疵责任（`CnLaw/Semantics/CivilCommercial/Contracts/GiftDefect.lean`）

[《民法典》第 662 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限金钱责任，不处理撤销。附义务限度、与出卖人相同的责任折算额、因故意不告知瑕疵或保证无瑕疵造成的可赔损失和重合额均须核实，金额单位为分。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 普通赠与无第一款瑕疵责任，附义务时以该义务为限 | `seller` | `ordinary_no_seller`、`burden_limit`、`unknown_burden` |
| 第二款单独审查损害事由及因果，不受第一款限额改变影响 | `damages`、`assess` | `damages_independent`、`ground_suffices`、`missing_link`、`cause_excluded` |
| 两项正额仅在重合额核实时合计并扣重。重合额缺证或超出任一分项时总额待核 | `combine` | `unknown_overlap`、`invalid_overlap`、`net_conservation`、`full_overlap`、`defect_examples` |

扣重是对已核实金额的算术核对，不预设请求权竞合的裁判方式。

## 民法典第712、713条：租赁维修、自行维修费用与使用影响

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html) · [语料](../corpus/civil_code_contracts.md) · [模型](../CnLaw/Semantics/CivilCommercial/Contracts/LeaseRepair.lean) · [验收例](../scripts/judgments/lease_repair_rule_examples.lean) · [认领正文](https://github.com/lean-cn-law/lean-cn-law/issues/1428)

版本为2020年5月28日通过、2021年1月1日起施行的《民法典》。本项属于规则核验，不登记法律漏洞。调用方须核定同一租赁、同一维修事项及该版本的个案适用；生效日不代替时际适用判断。

| 法条位置 | 已核定事实与结论 | 主要证明 |
|---|---|---|
| 第712条、第713条第二款 | 适用范围、维修必要性、无另约及无承租人过错因果均核定时，进入出租人法定维修义务。另约存在须解释实际条款，不直接认定承租人承担费用。 | `repair_duty_iff`、`other_agreement_controls`、`other_agreement_does_not_identify_payer` |
| 第713条第一款第一句 | 请求时间、合理期限末时点、观察时间及履行记录分别输入。期限合理性由外部核定，不预设统一天数；末时点仍属期限内。 | `within_period`、`cutoff_is_still_in_period`、`first_instant_after_cutoff`、`timely_fulfillment`、`late_fulfillment` |
| 第713条第一款第二句 | 出租人义务成立，在自行维修开始时已过合理期限且仍未履行，实际自行维修及金额已核定的，出租人负担该项费用。800元为80000分。 | `lessor_expense_iff`、`expense_exact`、`acceptance_800_yuan`、`ordinary_family`、`nonempty_reimbursement` |
| 第713条第二款 | 已核定承租人过错导致维修需要时，催告、期限届满、维修记录及费用金额不能恢复该法定维修义务。其他有效约定的责任独立核定。 | `fault_never_creates_default_duty`、`notice_cannot_override_fault` |
| 第713条第一款第三句 | 维修实际导致使用受影响的通常适用情形，单列相应减租或者延长租期；维修费用不充当减租金额。专门调整约定与维修义务约定分开。 | `relief_iff`、`relief_independent_of_notice_and_expense`、`repair_allocation_does_not_set_adjustment_terms`、`expense_independent_of_use_impact` |

金额使用自然数分；外部金额接收整数，负数拒绝，未知为待核，已核定零元和一分钱均保留。`missing_amount_is_not_zero` 在费用负担依据成立时只保留数额待核；`zero_and_one_fen`、`negative_amount_rejected`、`one_fen_sensitivity` 覆盖边界。`ordinary_family` 对任意自然数金额构造真实可满足的正向输入，避免仅以800元单点或不可满足前提作证。

`stageAt` 按同一已核定时间尺度回查自行维修开始时的状态，而不是使用后来观察到的逾期倒推。`premature_repair_not_cured_by_later_delay` 排除提前维修被后来迟延追认；`later_completion_preserves_history` 保留后来履行之前已经形成的历史状态。记录仅知同日而先后未明时，应细化时间或保留履行未知；`completedAt` 表示该时点已经完成的确定事实，不推断同日内的先后。

`missing_reasonable_deadline` 将合理期限证据不足保留为待核；请求或履行未知同样独立处理。无请求、期限内、已履行及未证明自行维修均不产生本模型的费用转移结论。它们不排除紧急维修或其他独立请求权。倒置期限、未来请求、未来履行、未来自行维修、同一维修事项的履行早于请求等矛盾记录均有显式异常分支。

第713条第二款明文免除的是前款维修义务。本模型没有将其扩大为一切使用救济的否定：过错情形的减租/延租进入 `faultInteractionReview`，另约的调整效果亦另核。通常分支只输出“相应减租或者延长租期”的救济方向，不自行选择、计算数额或期限，不凭800元费用推定减租800元，也不自动累计两项救济。实际维修与使用影响的因果关系须核实；影响未知不同于无影响。

## 运输路线偏离与增加运费（`CnLaw/Semantics/CivilCommercial/Contracts/RouteFreight.lean`）

[《民法典》第 812、813 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限单段货运，适用的约定路线或通常路线、是否遵守、可归因于偏离的新增运费均由外部核实。金额为分。排除联运和不可抗力返还。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 路线合规或无增量时本项拒付额为零，路线和履行证据不足待核 | `Route`、`assess` | `compliant_route`、`no_extra`、`missing_route`、`missing_compliance` |
| 偏离时仅可拒付因果增量，正增费缺因果或归因额超过增费待核 | `Bill`、`Assessment` | `causal_split`、`cap_and_conservation`、`missing_causation`、`inconsistent_increment` |

## 托运人交付前变更指令（`CnLaw/Semantics/CivilCommercial/Contracts/ConsignorInstructions.lean`）

[《民法典》第 829 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。以承运人交付收货人为界，固定请求主体为托运人。按分输入完整且不重叠的承运人损失明细，因果关系由外部核实。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 交付前可要求中止、返还、变更到达地或改交其他收货人，交付后退出本条，先后不明待核 | `Instruction`、`assess` | `before_all_instructions`、`permission_iff`、`delivery_cutoff` |
| 指令不以先赔偿为前提，无关损失不计入，缺台账或正金额因果不明时赔偿总额待核 | `compensation` | `missing_ledger`、`causal_addition`、`unrelated_excluded`、`unknown_positive_loss`、`zero_neutral` |

## 普通保管的领取与原物孳息返还（`CnLaw/Semantics/CivilCommercial/Contracts/CustodyCollection.lean`）

[《民法典》第 899、900 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限普通保管，排除仓储、第 901 条替代返还及保管过错。原物身份、孳息及返还数量须核实。特别事由存在时另行复核请求效力。第 896 条下，第三人仅主张权利不免除返还义务，依法采取的保全或执行措施须另核。第 903 条所涉欠费留置及当事人另约也须另核。`returnBoth` 仅列原物与孳息的未返数量，不判断能否立即交付。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 寄存人可随时领取，保管人须区分未约定、约定不明、定期及缺证 | `collection` | `depositor_anytime`、`unbounded_request`、`asymmetry_iff`、`missing_term`、`fixed_exceptions` |
| 届满或提前领取触发返还，分项核算原物与孳息，超量记录待核 | `assess`、`outstanding` | `due_iff`、`incomplete_trigger`、`separate_accounts`、`item_conservation`、`invalid_count` |

## 合作开发申请专利（`CnLaw/Semantics/CivilCommercial/Contracts/JointPatent.lean`）

[《民法典》第 860 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限合作开发完成的发明创造，名册须完整去重。每人一项意思表示，默认放弃路径只处理一人声明放弃。另约按申请和转让分别核实。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 默认共有，一人放弃时其余单独或共同申请，已确认的反对阻止申请 | `file` | `single_waiver`、`objection_blocks`、`three_party_example` |
| 人数不足、个人表态冲突及缺证分流 | `Position` | `bad_roster`、`conflict_separate`、`missing_position` |
| 放弃方免费实施须核实该路径下申请人已获专利；转让共有申请权另查其他合作方同等条件优先受让 | `freeUse`、`priority` | `free_use_iff`、`grant_missing`、`priority_iff` |

## 技术秘密成果使用和转让（`CnLaw/Semantics/CivilCommercial/Contracts/DevelopmentSecret.lean`）

[《民法典》第 861、510 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限委托或合作开发已完成的技术秘密成果。约定及补充确定的内容按行为核实，不计算收益分配。交付前对外转让禁限单独先查，同一技术方案已获专利仅退出默认授权判断。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 仅委托开发的研究开发人向第三人转让受交付时点限制 | `deliveryBar` | `prior_delivery_bar`、`delivery_pending`、`use_independent`、`other_actors` |
| 无交付限制时先看约定及第 510 条补充结果，仍无法确定方核对同方案授权状态 | `assess` | `terms_priority`、`default_iff`、`patent_boundary`、`transfer_example` |

## 技术咨询和服务的新成果与工作费用（`CnLaw/Semantics/CivilCommercial/Contracts/ConsultingOutcome.lean`）

[《民法典》第 885、886 条](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日起施行）。限合同履行中新技术成果及受托人正常开展工作所需费用。由外部核实完成主体、使用的资料和条件及另约效力，费用按分计。

| 规则 | 模型 | 定理 |
| --- | --- | --- |
| 成果另约优先，分别核验受托人利用委托人技术资料和工作条件、委托人利用受托人工作成果 | `ownership` | `terms_priority`、`provider_iff`、`client_iff`、`joint_separate`、`missing_evidence` |
| 正常费用无约定或约定不明确时受托人负担，约定情况未知待核，费用与归属独立 | `costs`、`assess` | `normal_costs`、`normality_boundary`、`cost_terms_independent`、`creator_independent`、`consulting_example` |

---

## 农民专业合作社的盈余返还与零交易分母

[《中华人民共和国农民专业合作社法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_dcc36bd37f5d461d9a6b92618059b212.html)（2017 年 12 月 27 日修订，2018 年 7 月 1 日施行）第 41–44 条，对应全国层 `CivilCommercial.S021` 的 `i_65`–`i_72`。见 `CnLaw/Semantics/CivilCommercial/Cooperative/Surplus.lean`。本专题复核民商法初筛第 58 项（`8c6028280338`）的算术前提。

- 第 41–43 条、第 44 条第 1 款。已核实每名成员恰有一个账户，交易量或交易额选同一口径，整数计量。可分配盈余为当年弥补亏损、提取公积金后的数额。固定该数额和成员账册，改变单独核算的非成员交易不影响返还权重（`nonmember_irrelevant`）。成员交易合计为零当且仅当每户均为零（`trade_sum_zero_iff`）。
- 第 44 条第 2 款。设可分配盈余为 S 分，拟按交易比例返还 R 分，均为非负整数。`minimumReturn_le_iff`、`minimumReturn_bounds` 证明最低整分额为 ⌈3S/5⌉，正盈余至少返还 1 分。剩余部分按各户出资额、公积金份额与平均量化到户的国家财政直接补助及他人捐赠形成的财产份额之和分配。为保留精度，`balanceWeights` 将每户权重同乘成员数 n，得到 n ×（出资额 + 公积金份额）+ 待平均量化财产总额。`balance_sum` 验证总权重。
- `allocate_none_iff` 列出不能计算的全部情形。空账册、返还额超过盈余或低于下限、任一正金额对应零权重合计时返回 `none`。零金额无需比例，逐户记 0/1（`distribute_none_iff`、`zero_surplus`）。部分返还时两组权重和都须为正（`partial_return_iff`）。`pool_exact`、`allocation_exact` 证明两段均逐户保留正分母分数，合计复原各段金额，两段总额恰等于盈余。例：盈余 11 分最少返还 7 分。5 名成员分摊 1 分待量化财产时，每户的 1/5 分权重不会丢失。

`positive_feasible_iff` 证明，在正盈余下，存在可按上述两段比例计算的整分返还方案，当且仅当成员交易合计为正。充分方向取全额按交易比例返还。例如当年可分配盈余 10 万元，成员交易全为零，只有非成员交易，虽能算出 6 万元下限，却无法据此确定各户比例。

对照[《农民专业合作社财务制度》](https://agri.jl.gov.cn/gk/zcfg/fg/202208/t20220801_3331538.html)（财农〔2022〕58 号，2023 年 1 月 1 日施行）第 8、15、34、35 条，账户、平均量化与比例要求相符，第 35 条未明示零交易的替代分母。结论仅限普通合作社、不转为出资、对全部可分配盈余套用第 44 条第 2 款的方案。未判断零交易年度能否适用其他分配办法、章程或决议的效力、第 3 款转为出资的处理及实际支付时的尾差。不能计算只提示需另核口径，不能据此认定立法缺陷。

---

## 增信承诺文件的四种处理路径

[担保制度解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28号）第36条与[民法典](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2020年5月28日通过）第552、686条均自2021年1月1日起施行。对应语料为 `corpus/civil_code_security_interp.md` 和 `corpus/civil_code_contracts.md`。

`CnLaw.Semantics.CreditSupport` 只处理第三人向债权人提供的差额补足、流动性支持等增信文件中的单一承诺。解释后记录保证、加入两种理解是否仍成立。两者都保留限于仅在两者间难辨，两者都排除须经确认。证据待核、复合承诺、效力与公司权限（解释第12条）另审。`unique_route` 证明恰有一款匹配，`title_independent` 证明解释结果固定后改名不改变分流。

| 第36条 | 经解释的意思 | 处理与证明 |
|---|---|---|
| 第1款 | 明确提供担保 | 债权人请求承担保证责任时依保证规则处理（`suretyClaim_iff`） |
| 第2款 | 明确加入或共同负债 | 定为债务加入。第552条仅核验直接向债权人表示路径，须在合理期限内未明确拒绝且限自愿范围。待核时不输出肯定结论（`jointDebtClaim_iff`） |
| 第3款 | 仅两者难辨 | 认定为保证，排除从该承诺直接推出加入（`ambiguity`） |
| 第4款 | 均不符合 | 不支持保证或连带责任请求，保留履约或相应民事责任请求（`residual_iff`、`residual_claims`） |

第1、3款的保证方式由外部结合解释第25条另行查明，再调用 `SuretyshipContract.resolveGuaranteeMode`。模型不判定最终给付，也不处理第三人与债务人约定加入并通知债权人的路径。

---

## 《民法典》第894条：保管物转交第三人的约定与致损因果（#1530）

模型：[`CustodyTransfer.lean`](../CnLaw/Semantics/CivilCommercial/Contracts/CustodyTransfer.lean)，命名空间 `CnLaw.Semantics.CustodyTransfer`，34条公开定理。依据2020年5月28日通过、2021年1月1日起施行的[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)；与 `corpus/civil_code_contracts.md` 第1451、1453行逐字核对：

> 第八百九十四条 保管人不得将保管物转交第三人保管，但是当事人另有约定的除外。
>
> 保管人违反前款规定，将保管物转交第三人保管，造成保管物损失的，应当承担赔偿责任。

保管关系及该版本对个案的适用由外部核定。`Agreement.absent` 是已确认无约定；`permitsThisTransfer` 是有效许可覆盖本次第三人、方式和条件；`doesNotPermitThisTransfer` 是另约不许可本次转交。三者均不同于 `Evidence.unresolved`。`ReviewReason` 分别保留缺证、事实冲突、待法律评价，不替审理者作证据取舍或裁量。

| 条款或核验目的 | 实现 | 全称定理与非空见证 |
|---|---|---|
| 第1款：转交事实及许可范围 | `transferDecision` | `unauthorized_iff`、`no_transfer_decision`、`transfer_decision_independent_of_loss` |
| 第1款：事实和许可未核定 | `Evidence`、`ReviewReason` | `transfer_unresolved`、`agreement_unresolved` |
| 第2款：全部成立要件及同额损失 | `compensation` | `liable_iff`、`causal_loss_payable`、`outside_permission_payable`、`liable_exact_loss` |
| 第2款：擅自转交本身不足以赔偿 | 因果独立输入 `causedLoss` | `unauthorized_without_causation`、`causation_switch`、`unauthorized_alone_insufficient` |
| 第1款但书、未转交分支 | `noArticle894Basis` | `permitted_transfer_no_article894_basis`、`not_transferred_no_article894_basis`、`no_transfer_with_irrelevant_unknowns` |
| 输入审查：显式冲突和跨字段矛盾 | `factsConflict` | `conflict_blocks_amount`、`explicit_conflict_detected`、`impossible_transfer_causation`、`positive_causation_with_zero_loss` |
| 第2款：转交、许可、因果、数额分别待核 | `needsReview` | `unresolved_transfer_amount`、`unresolved_agreement_amount`、`unresolved_causation_amount`、`unresolved_loss_amount` |
| 待核不等于金额0 | `article894Amount?` | `review_amount_none`、`amount_none_iff_review`、`distinct_review_reasons_800` |
| 零损失与无关缺证 | 不强行补足已无需判断的事实 | `zero_loss_boundary`、`zero_loss_never_liable`、`zero_loss_with_unresolved_causation`、`unresolved_transfer_zero_loss` |
| 因果已排除而其他资料待核 | 行为判断仍可待核，本条赔偿依据可以确定否定 | `unresolved_permission_no_causation`、`no_causation_with_missing_loss` |
| 800元及一分钱边界 | `knownFacts`、`demoOutput` | `acceptance_800_fen`、`exact_cent_boundaries` |

**金额和因果口径。** 金额是已核定的保管物损失，以整数分输入，800.00元为80000分；不能由物品价值或未经审核的请求额推定。`causedLoss = known true` 表示本次转交确已造成所列全部正损失。部分因果及赔偿范围、酌减等须外部先行核定，布尔开关不估算比例。`known false` 表示这笔损失与转交的因果已被排除；`unresolved` 表示尚未作出相应认定。肯定致损同时输入未转交或零损失时，返回事实冲突。

**结论的限定。** `noArticle894Basis` 和其金额投影 `some 0` 仅排除第894条第2款依据，保留其他请求权。`none` 仅为待核，所有显式冲突先拦截；非冲突的未知资料按具体分支处理。一般保管过错及第897条的有偿/无偿、故意/重大过失规则、第三人过错、合同成立和时际适用不在本模块内。此为正面规则核验，不新增缺陷登记或修法建议。

---

## 数据电文进入邮箱、确认收讫和意思表示生效是否在同一天？

[电子签名法](https://www.miit.gov.cn/jgsj/zfs/fl/art/2022/art_e3f623f70c23497e88a941170093446a.html)第二章（2019 年 4 月 23 日修正），联核[民法典](https://www.cac.gov.cn/2020-06/01/c_1592561777268319.htm)第 137 条第 2 款（2021 年 1 月 1 日起施行）。[模型](../CnLaw/Semantics/CivilCommercial/ElectronicSignature/DataMessage.lean)限适用这两部法律的普通民事数据电文，排除电子签名法第 3 条第 3 款文书。有效约定、主体归属、技术可靠性和事实由外部核定。同一时区按日序比较，第 0 日有效，日内顺序另核。

- 第 4–6 条。书面形式核对有形表现及随时调取。原件形式与保存均核对有效表现及随时调取。原件另查自最终形成以来的完整性，排除增加背书及法定形式变化本身的影响。保存另查格式相同或准确转换、收发双方及收发时间可识别。缺少接收时间可能满足原件形式却未满足保存要求（`original_without_receipt_time`）。
- 第 7–8 条。`reviewed_iff` 核对未仅因载体拒证及四类因素均已考虑，不认定证据真实。[民事诉讼证据规定](https://www.court.gov.cn/zixun/xiangqing/212721.html)（2020 年 5 月 1 日起施行）第 15、93、94 条的原件提交、真实性综合判断与可确认情形另核。
- 第 9–10 条。发送归属先依约，否则查授权、发件人系统自动发送、按发件人认可的方法验证且相符三条路径（`attribution_iff`）。`required_iff` 分开列出法律、行政法规或约定要求确认的事由，`confirmation_iff` 只查截至某日发件人是否已收到收件人的收讫确认。未收到确认不反推电文未到达。
- 第 11–12 条。发送、接收的时间与地点分别依约优先，无约定时按进入发件人控制外系统定发送日。接收日志记录同一电文首次进入各收件系统的日期，指定时仅取指定系统，没有指定时取全部系统最早日。`arrival_iff`、`arrival_none`、`log_permutation`、`designation_bound` 证明最早日、无匹配、乱序不变及指定结果不早于不指定结果。收发地点各自先取主营业地，仅在确认没有主营业地时回退经常居住地。约定是否存在、主营业地有无等前提未核实时先补证，不以缺证代替不存在。
- 民法典第 137 条第 2 款。非对话意思表示复用 [FormationTiming](../CnLaw/Semantics/CivilCommercial/Contracts/FormationTiming.lean) 的生效日函数，生效约定与接收约定分别输入。无两项约定时，指定系统则两日一致，未指定则按相对人知道或应当知道电文进入其系统的核定日生效。`undesignated_review` 在进入日或核定日缺失、核定日早于进入日时返回 `none` 待核。`receipt_before_effect` 证明核定日晚于进入日时两日严格分离。

例如第 4 日进入甲邮箱、第 9 日进入乙邮箱，无指定时第 4 日接收，第 6 日才知道且此前也不应知道时第 6 日生效。若指定乙邮箱，两日均为第 9 日。发件人第 10 日才收到确认，另记第 10 条的视为收到事实。此处不对不同规范的适用顺位、商品交付或合同成立作结论。

---

## 死亡保险的本人认可与书面双通知

[DeathInsuranceConsent](../CnLaw/Semantics/CivilCommercial/Insurance/DeathInsuranceConsent.lean) · [法源、版本与例外](topics/civil-commercial/death-insurance-consent.md)

| 条款 | 核验内容 | 定理 |
|---|---|---|
| 《保险法》第 33、34 条与解释（三）第 3 条 | 成年人范围、订约时保险利益及金额输入限制，区分欠缺认可与事实未明 | `abstain_iff`、`no_support` |
| 解释（三）第 1 条 | 本人意思及金额、事后口头追认与订约时表示、三项应认定情形 | `personal_iff`、`consent_iff`、`sufficient`、`oral_ratification_and_formation`、`deemed_routes` |
| 解释（三）第 2 条 | 双方书面通知与仅一方收悉的边界 | `termination_iff`、`either_missing` |

---

## 免除债务后还需偿还多少

《民法典》（2021 年 1 月 1 日起施行）第 557 条第 1 款第（四）项和第 575 条。限一名债权人与一名债务人之间的一笔既存金钱债务。调用前确认免除意思和金额范围明确、表示已依法到达。调用者给出对合理期限内是否拒绝的认定。第 575 条使用个案合理期限，模型计算最终余额时无需设定天数。第 520 条第 2 款的连带债务、从权利及第 137 条的到达认定属于另行核查的事项。[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html) · [仓内语料](../corpus/civil_code_contracts.md)

- 已认定期限内拒绝，余额等于原债务（`timely_refusal`）。已认定未在期限内拒绝，余额扣除免除额（`no_timely_refusal`）。认定尚待完成、免除额为零或超出已知债额时，`settle_none_iff` 证明模型须返回待核。
- `balance_conserved` 证明余额与实际免除额之和等于原债额。正额债务全额获免且未被及时拒绝时，余额为零（`full_release_iff`）。免除额为正、比原债额少一分，且已确认债务人未在合理期限内拒绝时，尚余一分（`one_fen_remains`）。[Lean 证明](../CnLaw/Semantics/CivilCommercial/Contracts/DebtWaiver.lean)

---

## 死者人格利益受侵害时，哪些近亲属有权请求？

[《中华人民共和国民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行）第 994 条及第 1045 条第 2 款对应 `CnLaw.Semantics.DeceasedPersonality`。`provisions_pinned` 检查两处语料位置。

调用方须核实在世请求人的身份，并判断死者的姓名、肖像、名誉、荣誉、隐私、遗体等是否受到侵害。侵害成立时，配偶、子女、父母各自有权请求行为人承担民事责任。近亲属以外的人无本条资格。第 1045 条第 3 款的家庭成员范围不限制这里的近亲属。

兄弟姐妹、祖父母、外祖父母、孙子女、外孙子女还须满足死者无配偶、无子女、父母均已死亡。`other_eligible_iff`、`other_excluded_iff`、`other_pending_iff` 证明含侵害事实在内的五项条件全部成立才有资格，任一被否定即排除，其余待核。`filing_irrelevant` 证明前列亲属是否起诉不改变结果。

本项仅核验第 994 条。[精神损害赔偿司法解释](https://www.court.gov.cn/zixun/xiangqing/282621.html)（2020 年修正）第 3 条以近亲属表述精神损害赔偿请求，[人脸识别规定](https://www.court.gov.cn/fabu/xiangqing/315851.html)第 15 条明确援引第 994 条，两处均未另列拒诉递补条件。[英雄烈士保护法](https://tyjr.sz.gov.cn/gkmlpt/content/3/3105/post_3105614.html)第 25 条另规定近亲属起诉与检察机关公益诉讼。模型不判定这些专门请求、法院受理或赔偿结果。

---

## 双破产中的全额申报与累计受偿（`CnLaw/Semantics/CivilCommercial/Bankruptcy/DualBankruptcy.lean`）

[最高人民法院关于适用《中华人民共和国企业破产法》若干问题的规定（三）第五条、第十六条](https://www.court.gov.cn/zixun/xiangqing/148662.html)（法释〔2019〕3号，2019 年 3 月 28 日起施行）。[法释〔2020〕18号第十三项](https://www.court.gov.cn/fabu/xiangqing/282631.html)自 2021 年 1 月 1 日起仅修改该规定第二条。

第五条第一款允许债务人、保证人均被裁定进入破产程序时分别申报。第二款的核算以两案均已全额申报同一债权为前提。`Filing` 每次只接收一项债权，身份和金额由外部核实。`excluded_iff` 刻画 `settle` 返回 `none` 的全部情形，包括任一方未进入程序、缺报、金额不符或输入零债权（模型校验）。范围外不判断申报权。

`full_filings` 保留两案原申报基数，一方受偿不调减另一方债权额。`sources` 和 `next_receipt` 保留付款来源，并将每笔实收取为拟分配额与未受偿余额中的较小值。`amounts` 复用破产分配算法的算术性质。`exact_total`、`capped` 和 `permutation_total` 证明任意有限流水的实收合计等于债权总额与拟分配总额中的较小值。同一组拟分配换序不改变合计。逐笔取上限是计算假设，条文未指定两案的支付次序。

`example_both_orders` 以分计。债权 100，债务人先付 60，保证人一案仍按 100 申报，拟分 50 最多再收 40。保证人先付 50 时，债务人最多再付 50。

`no_recourse_iff` 与 `pending_iff` 仅在流水显示保证人实际正额履责后输出不再享有求偿权，未履责时不作判断。第四条的一般保证提存款在具备分配条件前不进入流水，第四条第三款的管理人求偿规则不套用于此场景。[企业破产法第五十一条第二款](../corpus/enterprise_bankruptcy_law.md)对债权人已全额申报另设将来求偿权申报的例外。本专题不处理其他求偿场景，不作缺陷认定。

---

## 地役权设立、随同转让与受让人保护

[《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)第374、380至383、385条（2021年1月1日起施行）由 [EasementTransfer.lean](../CnLaw/Semantics/CivilCommercial/Property/EasementTransfer.lean) 核验。限合同设立并持续至本次变动的地役权。合同效力、基础权利处分、抵押权实现、转让范围和受让人善意由外部认定。

- `established_iff` 以合同生效为设立条件，未生效却有登记记录时提示复核。`forbidden_iff`、`follows_iff` 区分单独处分禁止与随同转让。第380条有无另约尚待核实或已有另约的，转查合同。第381条所列基础权利抵押时，须到抵押权实现才随同转让。
- 部分转让限无相反约定。`enjoys_iff` 依第382条核对需役地转让部分是否涉及地役权。`bound_iff`、`cannot_oppose_iff` 结合第383、374条判断供役地受让人受约束的范围。涉及范围不明，或已知涉及但未登记且善意待查，保留复核。未涉及时仅表明这两条未提供依据。
- 第385条的 `amend_iff`、`cancel_iff` 以前次已登记为前提，变更或转让后及时办理变更登记，消灭后及时注销。`mortgage_filing` 单独核验抵押权实现引起的转让，不设固定天数。

---

## 紧急自助与立即请求处理（民法典第 1177 条）

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行）[第 1177 条两款](../corpus/civil_code_tort.md#L45-L47)对应 [EmergencySelfHelp](../CnLaw/Semantics/CivilCommercial/Tort/EmergencySelfHelp.lean)。先由外部核定本条适用且受害人已为保护自身权益采取措施。[时间效力规定](https://www.court.gov.cn/shenpan/xiangqing/282051.html)（法释〔2020〕15 号，2021 年 1 月 1 日施行）第 17 条将本条适用于施行前此类自助所引起的民事纠纷。第 5 条排除施行前已经终审、当事人申请再审或者按审判监督程序决定再审的案件。

第一款的行为时许可要求合法权益受到侵害、情况紧迫、不能及时获得国家机关保护、迟延将致难以弥补的损害、措施限于保护自身合法权益的必要范围且合理。扣留侵权人的财物仅为一例。任一条件被否定则许可不成立，其余情形有未明条件则待定。许可成立时，立即请求有关国家机关处理的义务随之适用，迟延或未请求均属未履行，请求情况不明则履行待定。其他路径不判断该义务。紧迫、合理和立即等均由外部认定。

第二款另查实际措施不当、他人损害及因果关系。须就同一事件提供一致的认定，不能仅凭漏报推定措施不当。模型仅核对该款侵权责任要件，第 1178 条所涉其他免责、减责规则及赔偿额另查。

---

## 无人继承又无人受遗赠的遗产归属与酌给诉请

### 法源与版本

- 《中华人民共和国民法典》第1131、1160条，2020年5月28日通过，2021年1月1日起施行。[官方全文](https://ipc.court.gov.cn/zh-cn/news/view-371.html)。
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》第41条，法释〔2020〕23号，2021年1月1日起施行。[官方全文](https://www.court.gov.cn/zixun/xiangqing/282091.html)。
- 仓库语料：`corpus/civil_code_succession.md`、`corpus/civil_code_succession_interp1.md`。
- 条文标识：`civil_code_succession#art1131`、`civil_code_succession#art1160`、`civil_code_succession_interp1#art41`。
- 基线：`811827fa4a6ca236cb2ffbad7a9a015a8066f5e6`。
- 模块：`CnLaw.Semantics.CivilCommercial.Succession.EstateDestination`。
- 定理命名空间：`CnLaw.Semantics.EstateDestination`。

### 规范结构

第1160条以无人继承且无人受遗赠为共同前提。
死者生前不是集体所有制组织成员的，遗产归国家所有并用于公益事业；
死者生前是该类组织成员的，遗产归其所在集体所有制组织所有。

第1131条允许向继承人以外符合两项扶养情形之一的人分给适当遗产。
第41条进一步规定，在第1160条归属场景下，符合第1131条资格的人
提出取得遗产的诉讼请求时，人民法院应当视情况适当分给遗产。

第1131条的一般酌给规则与第41条特定场景中的法院义务不应混同。
适当分给的具体数额仍属于个案判断。

### 外部事实与模型

| 输入或输出 | 含义 |
| --- | --- |
| `Evidence.yes` | 事实已证实 |
| `Evidence.no` | 事实已证否 |
| `Evidence.pending` | 事实尚待核定 |
| `noHeir` | 就所涉遗产依法核定无人继承，而非仅无第一顺序或法定继承人 |
| `noLegatee` | 就所涉遗产依法核定无人受遗赠 |
| `collectiveMember` | 死者生前是否属于集体所有制组织 |
| `nonHeir` | 请求人是否属于继承人以外的人 |
| `reliedOnDecedent` | 请求人是否依靠被继承人扶养 |
| `substantiallySupportedDecedent` | 请求人是否对被继承人扶养较多 |
| `seeksEstateInCourt` | 是否提出取得遗产的诉讼请求 |
| `stateForPublicWelfare` | 国家所有及公益用途规范要求 |
| `memberCollective` | 死者生前所在集体所有制组织所有 |
| `mustAllotAppropriately` | 法院应当视情况适当分给遗产 |

`Evidence.both` 表达三态合取：任一条件被证否即为否，
全部证实才为是，否则待核。
`Evidence.either` 表达三态析取：任一条件证实即为是，
全部证否才为否，否则待核。

`escheatGate` 核定第1160条共同前提；
`destination` 确定法定归属分支；
`eligibility` 与 `claimantEligibility` 核定第1131条资格；
`art41Duty` 独立核定第41条义务是否触发。

### 逐定理映射

#### 第1160条

| Lean 定理 | 前提与结论 |
| --- | --- |
| `art1160_gate_yes_iff` | 双重条件成立，当且仅当无人继承和无人受遗赠均已证实。 |
| `art1160_gate_no_iff` | 双重条件不成立，当且仅当其中至少一项被证否。 |
| `art1160_gate_pending_iff` | 双重条件待核，当且仅当两项均未被证否且至少一项待核。 |
| `art1160_state_iff` | 国家所有并用于公益事业，当且仅当双重条件成立且生前集体成员身份被证否。 |
| `art1160_collective_iff` | 归所在集体所有，当且仅当双重条件成立且生前集体成员身份已证实。 |
| `art1160_not_applicable_iff` | 第1160条归属规则不适用，当且仅当双重条件不成立。 |
| `art1160_destination_pending_iff` | 具体归属待核，当且仅当双重条件待核，或者双重条件成立但成员身份待核。 |

#### 第1131条

| Lean 定理 | 前提与结论 |
| --- | --- |
| `art1131_eligibility_yes_iff` | 资格成立，当且仅当请求人为继承人以外的人且至少一项扶养情形已证实。 |
| `art1131_eligibility_no_iff` | 资格不成立，当且仅当非继承人条件被证否或者两项扶养情形均被证否。 |
| `art1131_eligibility_pending_iff` | 资格待核，当且仅当非继承人条件及扶养择一条件均未被证否且至少一个待核。 |
| `art1131_dependent_sufficient` | 已证实为继承人以外的依靠被继承人扶养者，不论另一项扶养事实如何，资格成立。 |
| `art1131_supporter_sufficient` | 已证实为继承人以外的对被继承人扶养较多者，不论另一项扶养事实如何，资格成立。 |
| `art1131_known_compatibility` | 按旧模型布尔字段作对应转换后，新旧资格结果一致；不证明旧字段足以认定现实中的完整主体资格。 |

#### 继承编解释（一）第41条

| Lean 定理 | 前提与结论 |
| --- | --- |
| `art41_required_iff` | 应当视情况适当分给遗产，当且仅当双重归属条件、1131条资格及取得遗产诉请均已证实。 |
| `art41_not_triggered_iff` | 第41条特定义务未触发，当且仅当上述三项条件至少一项被证否。 |
| `art41_pending_iff` | 第41条义务待核，当且仅当三项条件均未被证否且至少一项待核。 |
| `art41_membership_independent` | 对任意案件及任意替换的成员身份事实，仅改变成员身份不改变第41条义务结果。 |
| `art1131_eligibility_claim_independent` | 对任意请求人及任意替换的诉请事实，仅改变诉请不改变第1131条资格。 |
| `art41_required_implies_escheat_gate` | 第41条应当适当分给义务成立，必然意味着第1160条双重条件成立。 |

#### 边界算例

| Lean 定理 | 核验内容 |
| --- | --- |
| `art1160_dual_gate_examples` | 无人继承与无人受遗赠不可相互替代；一项待核、另一项成立时待核；另一项被证否时不适用。 |
| `art1160_membership_examples` | 双重条件成立时，切换成员身份的否、是、待核，分别产生国家、集体及具体归属待核结果。 |
| `art1131_eligibility_examples` | 两项扶养情形分别成立或同时成立均可满足扶养条件；继承人排除、主体待核、扶养待核和两项均否分别处理。 |
| `art41_destination_examples` | 固定双重条件、资格和诉请均成立，国家归属、集体归属及成员身份待核均触发共同酌给义务。 |
| `art41_claim_examples` | 固定归属条件及第二项扶养资格，切换诉请的有、无、待核分别产生应当适当分给、未触发及待核；无诉请不消灭资格。 |
| `art41_missing_conditions_examples` | 已提出诉请不能替代资格或无人受遗赠条件；相关资格或归属事实缺证时义务待核。 |

### 建模边界

1. 输入针对已依法界定的遗产，不负责调查继承人、确定遗嘱效力、
   核验遗赠接受期限或处理遗赠扶养协议。
2. 国家公益用途属于规范要求，不表示实际使用已经符合要求。
   集体归属指死者生前所在组织，不是任意集体或住所地村集体。
3. 成员身份待核时不默认国家所有。
   在双重条件、资格及诉请均成立时，由于两种法定归属均适用
   第41条，具体成员身份待核不阻断该共同义务。
4. 第41条义务未触发不等于否定第1131条资格、
   其他救济途径或一般诉权；不建模解释（一）第21条的独立诉权。
5. 不认定固定份额、最低比例、具体判决结果、权利实际移转、
   公益用途实际履行或国家与集体最终取得的财产数量。
6. `Basic.lean` 的 `escheatLabel` 及分配引擎保持不变。
   `TestamentaryBequestDiscretion.lean` 继续负责已知布尔事实下
   的资格及金额守恒；本模块扩展缺证语义及第41条义务，
   不重复计算或修改原有金额分配。
7. 本专题属于现行规范的形式化核验，不据此宣称立法瑕疵。

---

## 继承通知、遗产保管与缺席继承人保护

### 法源与版本

- 《中华人民共和国民法典》第1150、1151条，2021年1月1日起施行。
  [官方全文](https://www.court.gov.cn/zixun/xiangqing/233181.html)
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》第30、43条，法释〔2020〕23号，2021年1月1日起施行。
  [官方全文](https://www.court.gov.cn/zixun/xiangqing/282091.html)

语料：
`corpus/civil_code_succession.md`、
`corpus/civil_code_succession_interp1.md`。

模块：
`CnLaw/Semantics/CivilCommercial/Succession/EstateNoticeCustody.lean`。

命名空间：`CnLaw.Semantics.EstateNoticeCustody`。

### 事实前提与建模口径

事实由外部核定，分别表示肯定、否定、待核和矛盾。
矛盾证据优先显露；待核事实仅在其他确定事实足以决定结果时不阻断判断。
名单未确认完整时，不从未列出人员推定其不存在。

第1150条第一句以继承已经开始、继承人知悉被继承人死亡及通知对象资格为前提，产生及时通知义务。通知对象相对于具体通知人核定，包括其他继承人及遗嘱执行人。不规定具体通知期限、方式或履行责任，不单独处理身份重合时的自我通知问题。

第二句对替代通知保留两种解释：

- 集体口径：不存在知情且能够通知的继承人。
- 个体口径：无人知情，或者存在知情但不能通知的继承人。

二者在部分继承人能够通知、部分不能通知时产生分歧。此为待法学复核的解释边界，不宣称存在已证成的立法缺陷。通知能力针对同一待核通知范围，部分可通知的情形可以分范围核验。

替代主体限于被继承人生前所在单位或者住所地的居民委员会、村民委员会，不设三者顺位，不推导全部主体同时负担独立通知义务。

第1151条的保管义务不以继承人或遗产管理人身份为条件；侵吞、争抢禁令适用于任何组织或个人。

解释第30条逐人核定法院是否知道存在该继承人以及是否能够通知。在审理继承案件、分割遗产且知有该继承人而无法通知时，同时触发保留其应继承遗产及确定保管人或者保管单位的义务。

解释第43条要求行为人为继承人，并存在故意隐匿、侵吞或者争抢遗产的行为。分别核对各行为及其故意，禁止跨行为拼接。肯定结果仅表示法院可以酌减。

### 定理映射

| Lean 定理 | 法源与证明内容 |
| --- | --- |
| `notice_target_iff` | 第1150条第一句：两项对象资格无矛盾，且至少一项肯定，当且仅当通知对象资格肯定。 |
| `primary_notice_iff` | 第1150条第一句：继承开始、继承人身份、知悉死亡及通知对象资格均肯定，当且仅当及时通知义务肯定。 |
| `fallback_collective_iff` | 第1150条第二句集体口径：继承开始、知情汇总无矛盾且能够通知的知情继承人存在性为否定，当且仅当替代通知触发。 |
| `fallback_individual_iff` | 第1150条第二句个体口径：继承开始、知情及不能通知的知情继承人汇总均无矛盾，且无人知情已确认或至少一名知情继承人不能通知已确认，当且仅当替代通知触发。 |
| `substitute_route_iff` | 第1150条第二句：替代通知已触发、三项主体资格无矛盾且至少一项肯定，当且仅当该主体属于法定替代路径。 |
| `mixed_notice_readings` | 一名知情继承人能够通知、另一名不能通知时，分别确认对其他继承人、执行人的通知义务；集体口径不触发替代通知，个体口径触发。 |
| `notice_boundaries` | 无人知情、知情但不能通知、通知能力缺证、名单缺证、完整空名单、继承未开始及死亡事实矛盾的边界。 |
| `substitute_boundaries` | 三类合格主体分别可进入替代路径；无资格、资格待核、矛盾及替代条件未触发分别处理。 |
| `custody_duty_iff` | 第1151条前段：存有遗产肯定，当且仅当妥善保管义务肯定。 |
| `custody_breach_iff` | 第1151条前段：存有遗产且未妥善保管均已确认，当且仅当保管义务违反肯定。 |
| `prohibition_violation_iff` | 第1151条后段：侵吞与争抢发生事实无矛盾且至少一项肯定，当且仅当本条禁令的行为违反肯定。 |
| `court_protection_iff` | 解释第30条：审理继承案件、分割遗产、法院知有该继承人及无法通知均已确认，当且仅当保留义务肯定；亦当且仅当确定保管主体义务肯定。 |
| `court_per_heir_boundaries` | 同案四名继承人分别无法通知、能够通知、通知能力待核及矛盾，输出分别独立；另核验审理、分割前提。 |
| `intentional_act_iff` | 解释第43条：同一行为的发生与故意均肯定，当且仅当该故意行为肯定。 |
| `reduction_discretion_iff` | 解释第43条：继承人身份肯定、三类故意行为核验结果无矛盾且至少一类发生与故意均肯定，当且仅当酌减裁量条件肯定。 |
| `custody_boundaries` | 存有遗产缺证、矛盾，妥善保管缺证、已确认未保管以及未存有遗产的边界。 |
| `prohibition_discretion_counterexamples` | 非继承人侵吞仅触发一般禁令；单纯故意隐匿触发酌减条件但不当然违反第1151条后段；故意缺证或矛盾分别保留；不同举动的故意不得拼接；故意争抢同时触发两条路径。 |

内部逻辑引理：

- `both_yes`、`either_yes`、`negate_yes`、`any3_yes`：
  四值合取、析取、否定及三项析取的肯定条件。
- `phase_yes`、`afterDeath_yes`：
  继承开始阶段及知悉死亡的肯定条件。
- `individual_ground_yes`：
  个体解释下替代通知事由的肯定条件。

### 排除事项

不涉及第1145—1149条遗产管理人的选任、职责体系、
责任与报酬；不计算应继承份额、保留数额、具体扣减数额，
不确定具体保管人或单位，不自动减少遗产或认定丧失继承权。

通知能力与实际通知完成情况不同；本模块不评价通知过错、
赔偿责任、诉讼送达程序或具体裁量理由。
故意是针对相应行为的独立事实，不单独证明行为已经发生。

### 多解释内核与待复核分歧

接入 `CnLaw.Kernel.Interpretation`，采用
`CnLaw.Interpretation.Candidate` 和 `DisagreeOn`。

集体口径与个体口径均为未核验的文义解释候选：
状态为 `.unverified`，解释方法为 `.literal`，
依据类型为 `.counterfactualOrDraft`。
两者仅作为对照假设，不代表已经确认的立法解释、
司法解释、指导性案例或实务通说。

共同适用域为继承已经开始，不额外限制名单完整性、
知情人数、通知能力或证据一致性。
候选直接复用 `fallbackNotice`，保留原四值计算。
`holds` 仅表达替代通知触发状态为 `.yes`，
不将待核或矛盾等同于明确否定。

| 新增 Lean 定理 | 证明内容 |
| --- | --- |
| `fallback_same_domain` | 对任意输入，两种候选的适用域完全一致。 |
| `fallback_mixed_opposite` | 两名知情继承人分别能够通知、不能通知时，集体口径明确否定替代通知触发，个体口径明确肯定。 |
| `fallback_candidates_disagree` | 依据内核 `DisagreeOn`，证明双方在共同适用域内存在相反结论的具体见证。 |
| `fallback_candidates_not_current` | 两种未核验候选均不得进入现行可接受规则集。 |

#### 待法学复核的问题

第1150条第二句中，继承人多人知悉死亡而通知能力不同
时，法定替代通知是否仅在不存在能够通知的知情继承人
时触发，抑或任一知情继承人不能通知即可触发？

还需核查替代通知是否针对具体未能通知的对象，
以及其与其他知情继承人的及时通知义务如何并存。

上述定理仅证成候选模型之间的语义分歧，
不认定现行法律冲突、立法缺陷或跨解释稳健结论。

关联[专题看板任务](https://github.com/orgs/lean-cn-law/projects/1/views/1?pane=issue&itemId=339486606)。

---

## 遗产分割方法与再婚配偶处分权

### 规范来源

- 《中华人民共和国民法典》第1156条第1、2款、第1157条，2021年1月1日起施行。[官方文本](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》（法释〔2020〕23号）第42条，2021年1月1日起施行。[官方文本](https://www.court.gov.cn/zixun/xiangqing/282091.html)
- 仓库语料：`corpus/civil_code_succession.md`、`corpus/civil_code_succession_interp1.md`。
- Lean 模块：`CnLaw/Semantics/CivilCommercial/Succession/EstatePartitionMethods.lean`。
- 命名空间：`CnLaw.Semantics.EstatePartitionMethods`。

### 事实前提与证据语义

输入为遗产范围确定后的分割方案、财产类别、处理主体及相关外部事实评价，不重新认定遗产权属。

`Evidence` 区分确认成立、确认不成立、待核及证据冲突。要求合取优先保留冲突，其次为明确不满足，再其次为待核；适用域合取中，任一必要条件已确认不成立即排除该条适用。这是模型的证据汇总约定，不是法定证据采信顺序。

`Option Evidence` 的 `none` 仅表示本条不适用，不表示其他法律依据下的权利不存在。

### 第1156条第1款：遗产分割的一般要求

一般要求同时涉及生产和生活需要、遗产效用保护，不以人民法院介入为前提。

`generalReview` 接受对生产和生活需要的整体评价及遗产效用是否得到保护的评价。模型不设定具体利益权重。

### 第1156条第2款：不宜分割遗产的处理

`methodRoute` 区分折价、补偿、共有及其他方法。不宜分割已经确认时，折价、共有及经确认适当的补偿属于本款列举的候选方法。

候选方法并非必选方案，也不代表整体合法性已经确认。其他方法保持开放待定，不因未列举而禁止或许可。补偿是否适当由外部评价，不计算金额。

### 继承编解释（一）第42条：法院分割特殊财产

`courtScope` 限定于人民法院分割遗产中的房屋、生产资料或特定职业所需要的财产。

类别为外部认定的适用域标签，允许现实类别交叉；确认属于其中任一类别即可。其他类别表示确认不属于三类。

`courtReview` 分别核验是否以有利于发挥使用效益、继承人实际需要为依据，以及是否兼顾各继承人的利益。

非诉分割不直接适用本条特别要求，但仍受第1156条一般要求约束。本条不预设方法优先级，不自动选择财产取得人。

### 第1157条：再婚配偶处分权与禁止干涉

`spouseScope` 分别核验配偶死亡、生存配偶在死亡后再婚、标的属于其已经继承的财产。

`dispositionRight` 输出本条处分权保障，`nonInterferenceDuty` 输出组织或个人不得干涉的规范要求，`interferenceReview` 单独核验干涉事实。

未再婚或标的不属于已经继承的财产，只排除本条对应的保护路径，不反推当事人没有处分权。

### 定理映射

以下定理均位于上述命名空间。

| Lean 定理 | 规范依据与形式化结论 |
|---|---|
| `meet_yes_iff` | 两项要求汇总为确认满足，当且仅当两项均确认满足。 |
| `meet_conflict_iff` | 两项要求汇总为冲突，当且仅当至少一项存在证据冲突。 |
| `scope_meet_yes_iff` | 两项适用条件汇总为成立，当且仅当两项均确认成立。 |
| `all_three_yes_iff` | 三项要求汇总为确认满足，当且仅当三项均确认满足。 |
| `general_review_iff` | 第1156条第1款：一般要求确认满足，当且仅当有利于生产和生活需要且不损害遗产效用均已确认。 |
| `method_named_iff` | 第1156条第2款：属于列举候选方法，当且仅当已确认不宜分割，并采用折价、共有或经确认适当的补偿。 |
| `method_outside_iff` | 不宜分割条件确认不成立，当且仅当退出本款特别方法路径。 |
| `method_open_iff` | 已确认不宜分割且采用其他方法，当且仅当输出开放待定。 |
| `method_evidence_boundaries` | 对任意方法及补偿评价，不宜分割事实待核或冲突时，分别输出待核或冲突。 |
| `compensation_evidence_boundaries` | 已确认不宜分割时，补偿明确不适当、适当性待核或冲突分别输出对应状态。 |
| `named_method_not_general_compliance` | 共有可以是列举候选方法，但效用损害使一般要求不满足；一般要求中的待核和冲突不被静默转换为满足。 |
| `scoped_review_yes_iff` | 有适用域的评价输出确认满足，当且仅当适用域成立且评价结果确认满足。 |
| `special_asset_iff` | 确认属于第42条列举类别，当且仅当标签为房屋、生产资料或特定职业所需要的财产。 |
| `court_scope_iff` | 第42条适用域成立，当且仅当确认由法院分割且属于三类财产之一。 |
| `court_review_iff` | 第42条要求确认满足，当且仅当适用域成立且使用效益依据、实际需要依据、各继承人利益兼顾均确认满足。 |
| `court_nonjudicial` | 确认非由法院分割时，不论财产类别和各项评价如何，第42条特别路径均不适用。 |
| `court_other_asset` | 确认不属于三类财产时，第42条特别路径不适用。 |
| `court_interests_omission` | 第42条适用且前两项满足时，继承人利益兼顾明确缺失、待核或冲突分别产生不满足、待核或冲突。 |
| `court_scope_boundaries` | 法院处理事实待核、类别冲突分别保留相应状态；三类财产在法院处理且全部要求满足时均通过本条评价。 |
| `spouse_scope_iff` | 第1157条适用域成立，当且仅当配偶死亡、死亡后再婚、标的为已继承财产均已确认。 |
| `disposition_right_iff` | 第1157条处分权保障确认成立，当且仅当上述三项适用条件均确认成立。 |
| `noninterference_duty_iff` | 对任意组织或个人，第1157条禁止干涉要求确认成立，当且仅当上述三项适用条件均确认成立。 |
| `interference_prohibited_iff` | 对任意组织或个人，确认存在本条禁止的干涉，当且仅当适用域成立且干涉事实确认成立。 |
| `no_remarriage_outside` | 对任意死亡事实、已继承财产事实及主体，确认未在配偶死亡后再婚时，两项特别保护路径均不适用。 |
| `protected_without_interference` | 三项适用条件成立时，处分权保障与禁止干涉要求成立，不因实际干涉不存在、待核或冲突而消失；干涉评价分别保留对应状态。 |
| `inherited_property_boundaries` | 死亡及再婚确认时，标的非已继承财产、待核或冲突分别导致处分权特别路径不适用、待核或冲突；实际干涉不能替代已继承财产条件，条件全部满足且确认干涉时才输出本条禁止的干涉。 |

### 建模边界

第1156条列举方法的开放性及第42条的司法裁量属于规范保留的评价空间，不直接认定为立法缺陷。

本模块不规定未列举方法的具体合法性，不自动确定分割方案，不设定效用或利益评价权重，不计算估价、补偿金额及继承份额，不认定财产所有权、处分行为效力、干涉责任或救济。

第1153条先行析产由 `EstatePartitionFirst.lean` 负责，本模块不重复建模。

形式化结论仅限所列输入事实与规则输出之间的逻辑关系，不能替代事实认定或个案裁判。

---

## 破产费用优先，破产费用和共益债务各自组内按比例清偿

[企业破产法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年通过，2007 年 6 月 1 日起施行）第 41–43 条。[EstateProRata](../CnLaw/Semantics/CivilCommercial/Bankruptcy/EstateProRata.lean) 复用同目录 `Basic.lean` 中 `liquidate` 的清偿顺序，只取前两组。法院受理后发生、依第 41 条或第 42 条归类且同时待清偿的各笔金额与可用财产均已核定，单位为分。

- 第 43 条第 1、2 款。财产不足先付破产费用，余款再付共益债务（`fees_short`、`common_short`、`both_full`）。空组合法，零额明细退回核对，零财产仍有计算结果（`invalid_iff`、`zero_assets`）。
- 第 3 款。同一组各笔以本组清偿额乘该笔金额为分子、以该组总额为分母，空组以 1 为分母。分子按输入顺序排列。任意长度的有效清单均满足逐笔不超额、组内精确守恒、两组加余额覆盖全部财产（`share_at`、`no_excess`、`shares_conserved`、`plan_conserved`）。逐笔向下取整才得到已有 `proRataAll` 的结果（`floor_agrees`）。模型不确定实际支付时尾差归属。
- 第 4 款。仅当财产不足以清偿破产费用时触发本款管理人提请终结义务。恰好足额即不触发，即便共益债务全未清偿（`petition_iff`、`petition_cutoff`）。申请与法院裁定分开，不模拟法院收件后十五日的裁定与公告程序，也不回溯此前随时清偿的款项。

---

## 保理抗辩、通知及多重保理优先顺序

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
（2020年5月28日通过，2021年1月1日施行）第763–765、768条。
来源：[合同编语料](../corpus/civil_code_contracts.md)。
模型：[FactoringPriority](../CnLaw/Semantics/CivilCommercial/Contracts/FactoringPriority.lean)。

### 事实与适用范围

第763条限债权人与债务人共同虚构应收账款作为转让标的并订立保理合同。
明知由外部核定，不以应知替代明知。

第764条分别核验保理人发出通知、表明身份及附有必要凭证。
第765条分别核验收到通知之后、协商变更或终止、无正当理由及不利影响。
否定特别规则的适用不等于确认其他抗辩成立或合同变更有效。

第768条限同一债权人、同一应收账款、两个保理合同及两个不同保理人
主张权利。登记与通知各自记录；通知按债务人收到时间和通知载明的
保理人归属，不按发送时间或发送人归属。
时间、通知资格及最早到达事实由外部核定。
确认不存在、存在但时间不明、存在且时间已知、有无待核分别表示。
同刻不自动转入下一顺位。

比例分配采用同一适用口径的融资款或服务报酬，
金额为同一货币单位的非负整数。
输出为共享正分母的精确分数，不舍入。

### 定理映射

| 定理 | 前提与结论 |
|---|---|
| `articles_live` | 四条生成法源在默认版本有效。 |
| `both_yes` | 两事实合取为真当且仅当均为真。 |
| `barred_iff` | 第763条抗辩受阻当且仅当共同虚构订约已确认且保理人不明知。 |
| `knowing_exception` | 明知时不适用本条抗辩禁止。 |
| `knowledge_pending` | 共同虚构订约已确认而明知待核时，结论待核。 |
| `notice_compliant_iff` | 保理人发出通知且身份、凭证均满足时且仅此时符合第764条要求。 |
| `notice_deficient_iff` | 已发出通知且身份或凭证至少一项不满足时且仅此时判为欠缺。 |
| `notice_outside` | 确认未由保理人发出该通知时，本条核验范围外。 |
| `change_ineffective_iff` | 第765条相对不生效当且仅当四项法定事实均确认。 |
| `justified_change` | 有正当理由时不触发该条相对不生效规则。 |
| `prior_change` | 非通知到达后发生的变更或终止不触发该规则。 |
| `scope_gate` | 范围确认、不成立、待核分别进入排序、范围外、待核。 |
| `registered_precedes` | 一方确认登记、另一方确认未登记时，登记方优先，与登记时间是否已知无关。 |
| `registration_earlier` | 双方已登记且时间严格有先后时，较早登记方优先，不受通知和权重影响。 |
| `registration_tie` | 登记同刻时保留同刻结果。 |
| `registration_pending` | 任一方有无登记待核时，登记顺序待核。 |
| `registration_undated` | 双方已登记但至少一方登记时间未知时，顺序待核。 |
| `notice_precedes` | 均未登记且仅一方有合格到达通知时，通知载明方优先。 |
| `notice_earlier` | 均未登记且通知到达时间严格有先后时，最早通知载明方优先。 |
| `notice_tie` | 均未登记且通知同刻到达时保留同刻结果。 |
| `notice_pending` | 均未登记但任一方有无合格到达通知待核时，通知顺序待核。 |
| `notice_undated` | 均未登记、双方通知均已到达但至少一方到达时间未知时，顺序待核。 |
| `neither_iff` | 两事件比较结果为均无当且仅当双方均确认无事件。 |
| `ratio_only_absent` | 排序输出比例分配时，双方必均未登记且未通知。 |
| `absent_route` | 双方均未登记且未通知时进入权重分配。 |
| `matching_weights` | 同为融资款或同为服务报酬时进入对应数值分配。 |
| `mixed_weights` | 不同权重口径不直接分配。 |
| `missing_weights` | 任一权重缺证则权重分配待核。 |
| `zero_denominator` | 零分母结果当且仅当两权重之和为零。 |
| `allocation_positive` | 权重和为正时输出精确比例分配。 |
| `conservation` | 对任意非负整数权重和金额，分子之和等于金额乘分母。 |
| `allocation_sound` | 实际数值分配输出等于指定分数，分母为正且金额守恒。 |

### 边界

比例算例：100单位、权重1:2，分别取得100/3与200/3单位，
合计100单位。一方权重为零不妨碍正分母分配。
同刻不推定按比例处理；缺证不视为未登记或未通知。
不自动认定通知欠缺导致转让无效，不裁断基础交易合同整体效力。
不处理担保制度司法解释第66条混合竞合、第766、767条超额回款、
多于两个保理人、分币舍入及其他请求权。

---

## 胎儿继承份额的保留、扣回与归属：民法典第16、1155条及继承编解释（一）第31条

### 法源与模块

- 《中华人民共和国民法典》第16、1155条，自2021年1月1日起施行。[官方全文](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》第31条，法释〔2020〕23号，自2021年1月1日起施行。[官方全文](https://www.court.gov.cn/zixun/xiangqing/282091.html)
- 语料：`corpus/civil_code_general.md` 第47行；`corpus/civil_code_succession.md` 第181行；`corpus/civil_code_succession_interp1.md` 第91—93行。
- 模块：`CnLaw/Semantics/CivilCommercial/Succession/FetalShareDestination.lean`。
- 命名空间：`CnLaw.Semantics.FetalShareDestination`。

### 规范区分

第16条在遗产继承等胎儿利益保护场景中拟制民事权利能力；娩出时为死体的，民事权利能力自始不存在。

第1155条要求遗产分割时保留胎儿继承份额；娩出时为死体的，保留份额按法定继承办理。

解释（一）第31条第1款规定漏留份额的扣回来源为继承人所继承的遗产。第2款区分活产后死亡与娩出时为死体：前者由该孩子的继承人继承，后者由原被继承人的继承人继承。

本模块分别评价分割时的保留义务履行情况、第16条的权利能力效果及后续归属路径。漏留不是归属依据，扣回也不等同于最终分配。

### 事实与输出

适用域为分割时依法应为胎儿保留的继承份额。原继承开始、分割时尚为胎儿、继承资格及应保留份额均由外部核定。

| 输入 | 含义 |
|---|---|
| `ReservationEvidence` | 分割时已保留、漏留、待核或证据冲突。部分漏留时，仅对未保留部分适用扣回规则。 |
| `BirthEvidence.unborn` | 后续核验时已确认尚未出生。 |
| `liveAlive` | 已确认活产且在核验时存活。 |
| `liveThenDead` | 已确认活产后死亡。 |
| `stillborn` | 已确认娩出时为死体。 |
| `liveStatusPending` / `liveStatusConflict` | 活产已确认，但后续存亡待核或证据冲突。 |
| `pending` / `conflict` | 必要出生事实待核或证据冲突。 |

`reservationAssessment` 评价历史保留事实。`recoverFromInheritedEstate` 表示第31条第1款规定的扣回路径，不表示已经扣回，也不判定后续结算中是否仍需实际给付。

`capacityEffect` 仅评价第16条在继承中的拟制及溯及效果。`liveBirthEstablished` 表示活产已经确认，不发生死体导致的自始否定；不表示死后仍有民事权利能力。

`destination` 分别输出出生前继续保障份额、归孩子、归孩子的继承人、按原被继承人的法定继承办理，或者待核、冲突。输出的是规范路径，不是实际财产交付结果。

`CaseFacts` 以同一原被继承人案件内的独立胎儿编号索引记录。不同编号分别核验，不共享出生结论；缺失记录返回 `none`，不等同于任何已登记的证据状态。

### 定理映射

以下全部21条公开定理均位于上述命名空间。

| Lean 定理 | 条件与结论 | 规范依据 |
|---|---|---|
| `reserved_iff` | 保留义务履行的评价成立，当且仅当分割时已保留。 | 1155第一句 |
| `recovery_iff` | 输出从继承人所继承遗产扣回，当且仅当分割时漏留。 | 解释31第1款 |
| `reservation_evidence_iff` | 保留评价为待核或冲突，分别当且仅当对应历史证据待核或冲突。 | 证据边界 |
| `deemed_iff` | 输出继承中的胎儿权利能力拟制，当且仅当确认尚未出生。 | 16第一句 |
| `live_birth_capacity_iff` | 输出活产确认效果，当且仅当属于四种活产已确认状态之一。 | 16 |
| `absent_from_start_iff` | 权利能力自始不存在，当且仅当确认娩出时为死体。 | 16第二句 |
| `capacity_evidence_iff` | 权利能力效果待核或冲突，分别当且仅当必要出生事实待核或冲突。 | 16、证据边界 |
| `hold_iff` | 输出继续保障胎儿份额，当且仅当确认尚未出生。 | 16、1155 |
| `child_iff` | 份额归孩子，当且仅当确认活产且存活。 | 16、1155 |
| `child_heirs_iff` | 份额归孩子的继承人，当且仅当确认活产后死亡。 | 解释31第2款 |
| `original_heirs_iff` | 份额按原被继承人的法定继承办理，当且仅当确认娩出时为死体。 | 1155第二句、解释31第2款 |
| `destination_evidence_iff` | 归属待核当且仅当出生事实或已确认活产后的存亡待核；冲突分支同理。 | 证据边界 |
| `stillbirth_capacity_destination_iff` | 原被继承人法定继承路径成立，当且仅当输出权利能力自始不存在。 | 16、1155、解释31 |
| `reservation_independent` | 固定分割时保留事实，改变任意后续出生证据不改变保留评价。 | 时间与规则区分 |
| `destination_independent` | 固定出生证据，改变任意保留事实不改变归属及权利能力效果。 | 规则独立性 |
| `missing_fetus` | 指定编号不存在记录时，不输出该编号的评价。 | 缺失记录边界 |
| `updated_fetus` | 更新指定编号后，该编号返回新事实的评价。 | 逐项核验 |
| `other_fetus_unchanged` | 更新任意编号，不改变所有其他不同编号的评价。 | 多胎隔离 |
| `omission_boundaries` | 固定漏留，验证未出生、活产存活、活产后死亡、死体四种不同归属及对应权利能力效果；扣回评价保持不变。 | 16、1155、解释31 |
| `evidence_boundaries` | 四组交叉算例验证保留与出生证据的未决状态互不吞并，已确认活产不因后续存亡待核或冲突而被否定。 | 证据边界 |
| `mixed_twins` | 同案两胎分别为已保留且活产后死亡、漏留且娩出时为死体，产生不同评价；修改第一胎不影响第二胎，第三个缺失编号无评价。 | 逐项归属与隔离 |

### 范围边界

- 不修改或重复 `Basic.lean` 的 `fetusSlot`、`fetusReserveShare`、`statutoryDistribute` 等份额算法。既有单胎布尔预留槽不被解释为多胎分配算法。
- 不判断医学上的活产、死体及死亡时间，不设定最低存活时长。
- 不将出生事实待核或冲突推定为死体，不将活产后死亡等同于娩出时为死体。
- 不计算扣回比例、应保留金额、多胎份额、重新分配结果或最终净给付。
- 不确定两组继承人的具体成员、资格、顺序及无人继承时的最终处理。
- 编号唯一性、跨时点事实一致性及证据认定由外部核验。更新算例仅用于检验记录隔离，不表示死亡后可以恢复存活。

本模块验证给定事实下的规则效果及边界，不宣称证成立法瑕疵。

---

## 民法典第740条：融资租赁拒收与独立通知（`CnLaw/Semantics/CivilCommercial/Contracts/FinanceLeaseRefusal.lean`）

法源：2021年1月1日起施行的《中华人民共和国民法典》第740条；[官方文本](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)与[仓库语料](../corpus/civil_code_contracts.md#L987-L993)逐字一致。作用域：已核定的融资租赁关系及相应适用版本。本项仅正面规则核验，无 `SEMANTIC_FAULTS` 或修法建议。

| 原文位置 / 核验目标 | 模型 | 公开定理 |
|---|---|---|
| 第1款前段：出卖人违反向承租人交付标的物的义务 | `sellerDeliveryBreach`, `requireFact`, `refusalRight` | `art740_right_iff`, `art740_breach_gates_both_routes` |
| 第1款第（一）项：标的物严重不符合约定，无附加催告要求 | `seriousNonconformity` | `art740_serious_sufficient`, `art740_serious_examples` |
| 第1款第（二）项：未按约交付＋任一主体催告后合理期限内仍未交付 | `delayGround`, `afterDemand`, `lesseeDemand`, `lessorDemand` | `art740_either_demander_sufficient`, `art740_agreed_delivery_blocks_delay`, `art740_demanders_symmetric`, `art740_lessee_demand_example`, `art740_lessor_demand_example` |
| 各催告与截止点成对；截止点未过；期限内、期限后交付 | `Demand`, `elapsedNonDelivery` | `art740_window_not_expired`, `art740_no_delivery_after_window`, `art740_timely_delivery_blocks_delay`, `art740_late_delivery_preserves_window_failure`, `art740_window_examples` |
| 无催告、缺证、冲突、待评价独立保留 | `Evidence`, `Check` | `art740_no_demand`, `art740_demand_unresolved`, `art740_deadline_unresolved`, `art740_delivery_unresolved`, `art740_window_invalid`, `art740_future_delivery_conflicts`, `art740_evidence_examples` |
| 第2款：实际拒收触发向出租人的及时通知义务 | `NoticeInput`, `noticeDuty`, `noticeCompliance` | `art740_notice_duty_iff`, `art740_notice_satisfied_iff`, `art740_notice_violated_iff`, `art740_no_actual_refusal`, `art740_actual_refusal_unresolved`, `art740_notification_unresolved`, `art740_timeliness_unresolved`, `art740_notification_examples` |
| 尚未通知时，及时通知机会未过、已过及未决分离 | `timelyOpportunityExpired`, `NoticeCompliance.pending` | `art740_no_notice_still_timely`, `art740_no_notice_expired`, `art740_notice_window_unresolved` |
| 通知不创设/消灭拒收资格，资格不反向消灭通知义务 | `assess` 的独立分量 | `art740_refusal_independent_of_notice`, `art740_notice_independent_of_right`, `art740_absent_notice_does_not_remove_right` |
| 逻辑组合完整性与非空见证（模型证明，非新增法条） | `requireFact`, `eitherRoute` | `require_established_iff`, `either_established_iff`, `either_commutes`, `art740_nonempty_witnesses` |

**输入与边界。** `known none` 是已经核实的无催告或截至查询点未交付，`missing` 才是缺证；事实冲突为 `conflict`，尚待外部评价为 `reserved`。前提未成立时不借下游事实补足；汇总支持任一已成立路径，另一分项仍保留未决结果。合理截止点使用包含端点的窗口，不内置日数。当前模型对单次相关交付履行和每主体一项相关催告作核验；复杂多次催告应由调用者分别提交并核对案件一致性，不能跨记录拼接。尚未通知不自动构成违反及时通知义务；须另核定及时通知机会已过。已通知时核对该通知的及时性，尚未通知时核对机会是否已过，两字段不跨分支借用。严重性、催告效力、合理期限、及时性与通知机会、适用版本及后续受领或弃权均由外部认定。无金额字段，不推定解除、停租或损害赔偿。

---

## 明知后短期分购相同食品的计价数量

[《中华人民共和国食品安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html)（2025 年第三次修正，[12 月 1 日起施行](https://wjw.yantai.gov.cn/art/2025/9/18/art_5683_2903928.html)）第148条第2款。限同一购买者向同一生产者就不符合食品安全标准的食品全额请求价款十倍，排除仅有不影响食品安全且不会误导消费者的标签、说明书瑕疵。生产者无需另加经营者的明知要件。假定其他责任要件已具备，不处理损失三倍、退价或恶意制造违法假象。

[《最高人民法院关于审理食品药品惩罚性赔偿纠纷案件适用法律若干问题的解释》](https://www.court.gov.cn/zixun/xiangqing/440841.html)（法释〔2024〕9号）第19条规定自 2024 年 8 月 22 日起施行，适用于施行后尚未终审的民事案件，施行前已终审后再审的除外。第12条下，生产者主张购买者明知仍购买索赔，须举证。只处理每次明知均已认定的情形，无证据证明明知另见第1条。法院可结合保质期、普通消费者通常消费习惯等确定合理量。

- 第13条要求对短期多次购买相同食品、起诉要求分笔计算的请求合计数量。第14条多次起诉可再考虑购买频次，逐诉判断。仅当法院确认同一期间共用额度时，才以逐笔扣减模拟，顺序不决定各案裁判。
- [Lean](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/FoodSplitQuantity.lean) 的 `allocated_total` 证明逐笔计入数之和等于总数与合理量的较小者。`split_invariant` 证明同一实付单价、同一额度下，任意两种有效拆分总数相同，基数及十倍金额均相同。模型以整件、整数分计，要求至少两笔，每笔实付和每笔正计价部分均至少 100 元。该限制避开千元保底分配问题。计入数量为零的笔次在模型中不另计保底。扣减顺序可能影响是否进入模型。例如单价 50 元、额度 3 件，先买 2 件后买 3 件，第二笔只计 1 件，低于门槛。反过来先买 3 件，第二笔计入 0 件，两种顺序的总计价数量仍相同。`none` 表示事实未明或超出范围，不表示驳回。

---

## 货物检验异议与货损赔偿额依据

### 法源与模块

- 官方法源：[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)，2020 年 5 月 28 日通过，2021 年 1 月 1 日施行。
- 对应条文：[第831、833条](../corpus/civil_code_contracts.md)，第510条为补充确定依据。
- 语义模块：[FreightEvidence.lean](../CnLaw/Semantics/CivilCommercial/Contracts/FreightEvidence.lean)。
- 命名空间：`CnLaw.Semantics.FreightEvidence`。
- 生成来源：`CnLaw.Generated.CivilCommercial.CivilCodeContracts.Part004`。
- 相邻专题：[ThroughFreight](mapping/civil-commercial/through-freight.md)，负责第832、834、835条相关问题，本模块不重复判断其责任结论。

### 事实前提

限普通货运合同的提货检验、异议证据效果，以及已经进入赔偿额计算评价的货物毁损、灭失。

期限、约定效力、第510条补充确定结果、合理期限、特别规定适用性及金额均由外部依法核定。

`Finding` 区分四种状态：

- `known`：已核定具体值，包括零值。
- `unavailable`：确认不存在可适用依据或经法定步骤仍不能确定。
- `missing`：事实或依据缺证。
- `conflict`：证据冲突。

缺证不等于不存在，不能直接触发后备规则。

期限采用统一的离散时间坐标，截止时点包含在期限内。`now` 为观察时点；`raisedAt` 为首次合格异议时点；`noneRaised` 为截至观察时点确认未提出异议。

运输单证、异议主体及异议所涉数量、毁损等事项须已核实。

金额统一使用整数分。市场价格路径的输入须依据实际交付或应当交付时货物到达地的市场价格和已核定货损计算，不接受任意时点、任意地点的报价作为替代。

### 第831条第一、二句：检验期限

`inspectionDeadline` 按约定、第510条补充确定、合理期限的顺序选择期限。

| 定理 | 前提及结论 |
| --- | --- |
| `articles_live` | 第831、833条生成条文的现行状态均为真。 |
| `agreed_deadline` | 约定期限已核定时优先适用约定。 |
| `supplementary_deadline` | 原约定不能确定、补充期限已核定时适用补充期限。 |
| `reasonable_deadline` | 前两层均确认不能确定时适用已核定合理期限。 |
| `deadline_missing_blocks` | 约定或当前补充层缺证时不得回退。 |
| `deadline_conflict_blocks` | 约定或当前补充层证据冲突时不得回退。 |

不预设合理期限的具体天数，不判断第510条内部各补充方法的事实适用性。

### 第831条第三句：异议的证据效果

`deliveryEvidence` 独立输出提货范围、期限未届满、及时异议、初步证据或待核状态。

| 定理 | 前提及结论 |
| --- | --- |
| `no_pickup` | 未实际提货时不产生本模块的第831条证据结论。 |
| `timely_objection` | 已观察到的首次合格异议不晚于截止时点时，属于及时异议。 |
| `late_objection` | 首次合格异议晚于截止时点时，产生初步证据。 |
| `silence_before_expiry` | 确认未异议且观察时点不晚于截止时点，尚不产生初步证据。 |
| `silence_after_expiry` | 期限已经届满且确认未异议时，产生初步证据。 |
| `silence_prima_facie_iff` | 在已提货、期限确定且确认未异议的前提下，初步证据成立当且仅当观察时点超过截止时点。 |
| `missing_objection_not_silence` | 异议事实缺证不得认定为未异议。 |
| `future_objection_conflicts` | 异议时间晚于观察时点时，返回冲突。 |

`primaFacie` 仅表示承运人依运输单证记载交付的初步证据，不表示终局事实认定、不可反驳推定、权利消灭或承运人免责。

及时异议也不直接证明货损或赔偿责任成立。

### 第833条第一、二句：赔偿额计算依据

`ordinaryAmount` 选择普通计算依据。

`amountBasis` 在普通计算依据之前核对法律、行政法规的特别计算规定。

| 定理 | 前提及结论 |
| --- | --- |
| `special_method_controls` | 特别计算方法及金额已经核定时优先适用。 |
| `agreed_amount` | 确认无特别计算规定且约定金额已核定时适用约定。 |
| `supplementary_amount` | 无特别计算规定、原约定不能确定且补充金额已核定时适用补充结果。 |
| `destination_market_amount` | 前三层均确认不能适用或确定时，适用已核定的到达地市场价计算金额。 |
| `amount_missing_blocks` | 特别计算、约定或补充层缺证时，不得擅自回退。 |
| `amount_conflict_blocks` | 特别计算、约定或补充层证据冲突时，不得擅自回退。 |

特别规定指适用的法律、行政法规，不将一般行业文件自动认定为特别法依据。

### 第833条第二句：特别赔偿限额

`assessAmount` 分别保留计算依据和特别赔偿限额。

`boundedAmount` 仅对已核定为普通数值上限的限额进行数值调整。

| 定理 | 前提及结论 |
| --- | --- |
| `limit_preserves_basis` | 任意限额状态变化不改变计算依据。 |
| `basis_preserves_limit` | 计算依据选择不丢失限额输入。 |
| `limit_coexists_with_agreement` | 特别限额可与约定计算依据并存。 |
| `limit_coexists_with_market` | 特别限额可与市场价计算依据并存。 |
| `limit_coexists_with_special_method` | 特别限额可与特别计算方法并存。 |
| `bounded_by_limit` | 金额与数值上限均已核定时取二者较小值，且不超过任一数值。 |
| `no_limit_preserves_amount` | 确认无适用特别限额时保留原计算金额。 |
| `missing_limit_blocks_amount` | 特别限额缺证时不输出确定的限额调整金额。 |
| `conflicting_limit_blocks_amount` | 特别限额证据冲突时返回冲突。 |

不直接解释具体特别法的限额计算单位、例外、失权条件及适用范围。须先由外部完成适用性核定。

限额调整后的金额不等于最终应承担的赔偿责任。

### 第831、833条：独立性

| 定理 | 前提及结论 |
| --- | --- |
| `evidence_independent_of_amount` | 任意改变赔偿额依据及限额，不改变固定检验事实下的证据结论。 |
| `amount_independent_of_evidence` | 任意改变提货、期限、观察时点及异议状态，不改变固定金额事实下的计算依据及限额。 |
| `prima_facie_preserves_amount` | 已产生初步证据时，仍完整保留独立的赔偿额评价结果。 |

### 算例与边界

- 约定期限3、补充期限5、合理期限7，选择3。
- 无可确定约定时选择补充期限5；两层均不能确定时选择合理期限7。
- 截止时点5，第4、5时点确认未异议尚不产生初步证据，第6时点产生初步证据。
- 首次异议在第5时点属于及时异议，第6时点属于逾期异议。
- 异议缺证不等于未异议；未来异议记录返回冲突。
- 特别计算金额600元、约定800元、补充900元、市场价1000元，分别验证各层优先级。
- 已核定零额不触发后备路径。
- 约定800元与特别限额500元并存，数值调整结果500元。
- 特别计算金额600元与特别限额700元并存，数值调整结果600元。
- 固定金额事实，切换及时异议和初步证据，赔偿额评价保持一致。

### 排除范围

不判断第832条赔偿责任、免责事由、货损因果关系及最终证明责任；不判断第834条连带责任、第835条运费归属或第842条多式联运区段法律适用。

不处理实际检验行为是否完成、反证是否足以推翻初步证据、诉讼时效、合同条款效力及具体特别法的复杂计算规则。

模型中的金额结果均为条件性计算结果，不构成最终应赔金额认定。

---

## 货物运输的交付变更、提货、留置与提存

### 法源与模型

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
（2020年5月28日通过，2021年1月1日起施行）
[第829、830条](../corpus/civil_code_contracts.md#L1255-L1257)
及[第836、837条](../corpus/civil_code_contracts.md#L1269-L1271)。

模型：[FreightHandover.lean](../CnLaw/Semantics/CivilCommercial/Contracts/FreightHandover.lean)。

命名空间：`CnLaw.Semantics.FreightHandover`。

与[同方式货物联运模型](../CnLaw/Semantics/CivilCommercial/Contracts/ThroughFreight.lean)
分工，本专题不判断运输中货物毁损、灭失责任及运费返还。

### 事实前提

以货运合同关系及对应主体已经核定为基本范围。
各规则分别输入事实，不从一项法律后果反推其他事实。
`Fact.pending` 表示缺证或证据矛盾尚未解决；
否定事实须有相应依据。

金额采用自然数表示人民币分，`none` 表示金额待核，
`some 0` 表示已核定为零。时限及起算条件由外部核定，
不预设统一天数。

### 第829条：交付前的变更请求及赔偿

托运人在承运人向收货人交付货物前，可以提出中止运输、
返还货物、变更到达地、改交其他收货人四种请求。
到达与交付不是同一事实。

赔偿仅包括因该请求造成的承运人损失。
因果关系及金额须经外部核定，无关损失不计入。
请求成立不代表承运人已经执行该请求。

| 定理 | 前提及结论 |
| --- | --- |
| `four_requests` | 四种已提出请求均以请求时尚未交付为时间条件。 |
| `after_delivery` | 请求时已经交付，不满足本条时间条件。 |
| `no_request` | 未提出请求，不触发本项判断。 |
| `request_pending` | 已提出请求且交付状态待核，或者已确认尚未交付且请求事实待核时，请求结论待核。 |
| `compensation_exact` | 交付前有效范围内的请求，赔偿额为核定的请求致损金额，包括零。 |
| `unrelated_loss_irrelevant` | 任意改变无关损失金额，不改变本项赔偿结果。 |
| `compensation_missing` | 请求致损金额未核定时不推定为零。 |
| `compensation_after_delivery` | 已交付后提出的请求不触发本条赔偿路径。 |

### 第830条：通知、提货与逾期费用

货物到达且承运人知道收货人时，承运人负及时通知义务。
收货人的及时提货义务另行判断。

提货时限输入须结合具体收货人身份、有关通知及提货条件
独立核定。通知迟延不自动推出提货迟延。
期限未届满、及时履行、逾期及待核分别表示。
逾期包括迟延提货及期限届满仍未提货。

| 定理 | 前提及结论 |
| --- | --- |
| `notice_overdue_iff` | 通知逾期当且仅当已到达、承运人知道收货人且通知时限已被违反。 |
| `notice_unknown_consignee` | 承运人确实不知道收货人时，不触发本条通知路径。 |
| `notice_knowledge_pending` | 已到达但承运人知情状态待核，通知结论待核。 |
| `pickup_overdue_iff` | 提货逾期当且仅当已到达且依法核定的提货时限已被违反。 |
| `before_arrival` | 尚未到达，不触发本条通知、提货及逾期费用路径。 |
| `late_fee_exact` | 已到达并逾期提货，适用核定的保管费等费用金额。 |
| `late_fee_missing` | 已逾期但费用金额尚未核定，保留待核。 |
| `no_late_fee` | 及时提货或期限未届满，不产生本条逾期费用。 |
| `pickup_pending` | 货物已到达且提货时限事实待核时，逾期费用结论待核。 |
| `arrival_pending` | 到达事实待核，提货及费用结论保留待核。 |

### 第836条：相应运输货物的留置依据

欠费主体限托运人或收货人，费用包括运费、保管费及
依法属于本条的其他费用。输入为到期未支付余额，
不是原始账单金额。

仅核验与欠费相对应的运输货物。
当事人另有约定时转查约定，不直接推定有权或无权留置。

| 定理 | 前提及结论 |
| --- | --- |
| `debtor_yes_iff` | 合格欠费主体恰为托运人或收货人。 |
| `fee_kind_yes_iff` | 合格费用恰为运费、保管费及已核定的其他费用。 |
| `unpaid_yes_iff` | 欠费成立须有已核定的正整数分未付余额。 |
| `debt_gate_yes` | 主体、费用种类、正额欠费及货物对应关系同时成立。 |
| `lien_iff` | 上述条件成立且无另约，恰为本条默认留置依据成立。 |
| `paid_no_lien` | 未付余额为零，不成立本条欠费留置依据。 |
| `unrelated_goods_no_lien` | 非相应运输货物，不成立本条留置依据。 |
| `agreement_controls` | 欠费条件成立时，另约转查约定；约定事实缺证则待核。 |
| `debt_pending` | 欠费及货物对应条件的综合结果待核时，留置依据待核。 |

本节不证明完整留置权成立、优先受偿、留置范围的比例性、
实现程序或变价权，不排除其他法律依据。

### 第837条：特别提存条件

承运人仍持有可供交付的货物。
收货人确实不明，或者收货人无正当理由拒绝受领，
任一条件成立即满足本条特别条件。

收货人身份缺证不同于已核定的收货人不明。
承运人不知道收货人与收货人不明也不自动等同。
逾期提货、拒绝受领及拒收理由分别核定。

| 定理 | 前提及结论 |
| --- | --- |
| `deposit_yes_iff` | 特别条件成立恰为收货人不明或无正当理由拒绝受领。 |
| `deposit_no_iff` | 收货人明确且未拒收或有正当理由拒收，不成立本条特别条件。 |
| `deposit_pending_identity` | 身份待核且未拒收，保留待核。 |
| `deposit_pending_reason` | 收货人明确但拒收事实或理由待核，保留待核。 |
| `delay_not_refusal` | 单纯逾期可产生费用，但不构成无正当理由拒收。 |

### 公共证明及算例

`articles_live`：四条生成法源的生效状态锚定。

`Fact.both_yes`：两个前提均成立时且仅此时合取成立。
`Fact.both_no_left`、`Fact.both_no_right`：
任一必要前提已确定不成立时，合取不成立；
其余未决情况保留待核。

算例包括四种请求、交付前后、800元请求致损与200元
无关损失、零损失与缺证、通知状态、50元逾期费用、
一分钱欠费、清偿、无关货物、另约及两路提存条件。

### 证明边界

不覆盖第831至835条的货物检验、货损责任及计价、
同方式联运责任和不可抗力灭失时的运费规则。
不覆盖完整留置及提存制度，不推定已经完成提存、
货物所有权变动或债务消灭。
各定理为给定事实模型内的条件性结论，
不直接替代个案事实认定或法律适用。

---

## 货运申报、手续文件与包装义务

### 法源与模块

- 《中华人民共和国民法典》第825—827条，第619条及第510条。
- 2020年5月28日通过，2021年1月1日起施行。
- [官方全文（最高人民法院）](https://www.court.gov.cn/zixun/xiangqing/233181.html)
- 语料：`corpus/civil_code_contracts.md`。
- 模块：`CnLaw/Semantics/CivilCommercial/Contracts/FreightPacking.lean`。
- 命名空间：`CnLaw.Semantics.FreightPacking`。

### 事实前提

限普通货运。托运人、承运人身份及适用范围已核定。
`Fact` 区分确认是、否及待核，不将缺证等同于否定。

第825条第一款的申报字段包括收货人姓名、名称或者凭指示的收货人，货物名称、性质、重量、数量、收货地点及其他必要情况。各字段核验准确性与完整性。

第二款分别核验申报不实、重要遗漏及上述行为造成承运人损失的因果事实，不要求两种行为同时成立，不计算赔偿额。

第826条分别核验手续必要性、办理完毕及向承运人提交必要文件。

第827条第一款优先适用明确约定；无约定或约定不明确时转介第619条。依第510条先协议补充，不能达成补充协议时依合同相关条款或者交易习惯确定；仍不能确定时采用通用包装方式，无通用方式时同时满足货物保护、资源节约与生态环境保护要求。

各层标准及符合性由外部核定。某层待核不等于该层不能确定。第827条第二款仅规定承运人可以拒运。

### 定理映射

| Lean 定理 | 前提与结论 |
|---|---|
| `articles_live` | 第825、826、827、619条生成条文的 `live ""` 均为真。 |
| `declaration_fulfilled_iff` | 第825条第一款：申报义务已履行，当且仅当七类必要情况均确认准确完整。 |
| `consignee_violation` | 第825条第一款：收货人信息确认不符合要求，则申报义务违反。 |
| `compensation_iff` | 第825条第二款：赔偿责任成立，当且仅当申报不实或重要遗漏至少一项确认成立，且确认该行为造成承运人损失。 |
| `no_causal_loss` | 第825条第二款：确认不存在上述行为造成的承运人损失，则本款赔偿依据不成立。 |
| `no_reporting_ground` | 第825条第二款：确认既无申报不实又无重要遗漏，则本款赔偿依据不成立，不论因果字段状态。 |
| `causal_loss_pending` | 第825条第二款：申报不实或重要遗漏至少一项确认成立，而致损因果事实待核，则赔偿责任待核。 |
| `documents_not_required` | 第826条：确认无需办理相关手续，则本条文件义务不适用。 |
| `documents_requirement_pending` | 第826条：手续必要性待核，则本条文件义务状态待核。 |
| `documents_fulfilled_iff` | 第826条：文件义务已履行，当且仅当确认需要手续、手续已办理完毕且必要文件已提交承运人。 |
| `documents_violation_iff` | 第826条：文件义务违反，当且仅当确认需要手续，且确认手续未办完或必要文件未提交。 |
| `agreed_priority` | 第827条第一款：包装方式已有明确约定，则采用约定依据，不受后续层状态影响。 |
| `supplemented_iff` | 第827、619、510条：采用补充确定依据，当且仅当无明确约定且依第510条已确定包装方式。 |
| `general_method_iff` | 第827、619条：采用通用方式，当且仅当无明确约定、依第510条仍不能确定且存在通用方式。 |
| `protective_eco_iff` | 第827、619条：采用保护及环保兜底标准，当且仅当无明确约定、依第510条仍不能确定且确认无通用方式。 |
| `basis_pending_iff` | 包装依据待核，当且仅当约定状态待核，或无明确约定且补充确定状态待核，或前两层确认不能确定且通用方式存在性待核。 |
| `agreed_compliance` | 采用约定依据时，包装义务状态由约定符合性确定。 |
| `supplemented_compliance` | 采用补充确定依据时，包装义务状态由补充确定标准的符合性决定。 |
| `general_compliance` | 采用通用方式时，包装义务状态由通用方式符合性确定。 |
| `eco_fulfilled_iff` | 采用兜底标准时，包装义务已履行，当且仅当货物保护、资源节约、生态环境保护三项均确认符合。 |
| `eco_violation_iff` | 采用兜底标准时，包装义务违反，当且仅当上述三项至少一项确认不符合。 |
| `refusal_iff` | 第827条第二款：本款拒运权限成立，当且仅当包装义务确认违反。 |
| `packing_refusal_iff` | 对任意包装依据输入及符合性事实，综合包装结果授予拒运权限，当且仅当适用标准下包装义务违反。 |
| `pending_basis_no_refusal` | 包装依据待核时，包装义务状态及本款拒运权限均待核。 |
| `no_agreement_general_ok` | 无明确约定、依第510条仍不能确定、存在通用方式且包装符合该方式，则包装义务已履行，本款无拒运依据。 |
| `no_agreement_eco_ok` | 无明确约定、依第510条仍不能确定、确认无通用方式且兜底三项均符合，则包装义务已履行，本款无拒运依据。 |

### 边界与算例

`assess` 独立输出申报义务、申报致损赔偿责任、手续文件义务及包装与拒运结果。

算例覆盖申报不实、重要遗漏、无因果损失、缺证、手续未办完、未提交文件、约定及补充标准违反、通用方式合规、兜底三项分别违反及依据待核。

无明确包装约定不自动产生拒运权限。手续文件义务违反不直接触发第827条第二款。可以拒运不等于应当拒运或已经拒运。

不处理第828条危险物品特别规则、其他拒运依据、赔偿额、合同效力及其他违约救济。`noBasis` 仅否定相应条款下的依据。事实待核不代表法院已经认定事实不存在。

---

## 放弃继承的形式、效力与反悔

[《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)第1121条第1款、第1124条第1款和[继承编解释（一）](https://www.court.gov.cn/zixun/xiangqing/282091.html)第32至37条均自2021年1月1日起施行。[HeirRenunciation](../CnLaw/Semantics/CivilCommercial/Succession/HeirRenunciation.lean) 核验继承人一次明确的放弃表示。继承人身份、行为能力、意思真实、适用版本和其他效力前提均须先确认。沉默与受遗赠人的表示另论。

- 第33、34条。书面表示须向遗产管理人或其他继承人作出。诉讼中向法院口头表示的路径要求制作笔录并由本人签名。形式未证实不能推出本人未作表示（`written_iff`、`oral_iff`、`incomplete_form_iff`）。
- 第32、35、37条。在继承开始后，且遗产处理前、分割前两点均已确认时，形式合格且放弃不致不能履行法定义务，效力才追溯至继承开始。若恰因放弃而不能履行法定义务，则放弃无效。分割后表示放弃的对象是所有权，处分效果另核（`effective_iff`、`duty_invalid_iff`、`ownership_iff`）。事件序号相同、处理与分割阶段不明或相关因果事实未核清时，模型不确认有效放弃。
- 第36条。`reconsider` 只分析有效表示后再反悔的情形。遗产处理前，或正在处理且诉讼进行中，是否承认由法院依具体理由决定。处理后且无诉讼进行时不予承认。处理后诉讼仍在进行时，模型保留两句话的适用问题供复核（`reconsideration_iff`、`refusal_iff`、`overlap_pending`），不自动恢复继承权。

---

## 教唆、帮助侵权中的对外赔偿与监护人追偿

[《民法典》第 1169 条第二款](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)自 2021 年 1 月 1 日施行。[最高人民法院侵权责任编解释（一）第 11、12 条](https://www.court.gov.cn/fabu/xiangqing/443891.html)自 2024 年 9 月 27 日施行。假定已按解释第 26 条确定适用。被侵权人合并请求一名教唆人或帮助人与一名监护人承担责任，行为人无民事行为能力或为限制民事行为能力人。

[Instigation.lean](../CnLaw/Semantics/CivilCommercial/Tort/Instigation.lean)以分记账，先记录监护人先付，再记教唆人或帮助人的给付。应受偿损失及监护人未尽职责的责任额由外部核定，不涉及受托人、其他赔付来源或已结清的内部追偿。

| 核验 | 模型与定理 |
|---|---|
| 解释第 11 条。教唆人、帮助人以不知道且不应当知道行为人能力状况为由主张免责或与监护人连带，两种主张均不改变给付计算 | `Plea`、`plea_iff`、`plea_preserves_amounts` |
| 解释第 12 条第一款。教唆人或帮助人负全部责任。监护人的剩余给付上限取尚未受偿额与自身责任未付额之小者，两方追加给付合计不得超过尚未受偿额 | `fits`、`fits_iff`、`full_balance` |
| 解释第 12 条第二款。监护人仅对先付超过自身责任的部分追偿。教唆人或帮助人补足对外余额并清偿追偿额后，两人净负担之和等于损失 | `recourse_amount`、`recourse_iff`、`recourse_one_fen`、`net_conservation` |
| 监护人责任额或对外已付总额超过损失时，`assess` 返回 `none` 供核对。另检验零损失、零责任及多付一分 | `invalid_iff`、`zero_loss`、`zero_share`、`payment_examples` |

---

## 商业保险理赔期限、年龄误报与分期欠费

适用于已核定由 2015 年 4 月 24 日第三次修正的《保险法》调整的普通商业保险。对于解释（二）第十五条，本专题以 2021 年 1 月 1 日起施行的 2020 年修正文本为适用口径。解释第十五条两款与 2013 年原文相同。合同、事故或争议跨版本时，先作个案适用判断。[国家税务总局《保险法》全文](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211796/content.html) · [最高法法释〔2020〕18号，第十八项及修正全文](https://www.court.gov.cn/fabu/xiangqing/282631.html) · [最高法 2013 年原文](https://www.court.gov.cn/zixun/xiangqing/5429.html)

[Lean 模型与算例](../CnLaw/Semantics/CivilCommercial/Insurance/CommercialInsurance.lean) · [全国库对应条款编号 `s_22`、`s_23`、`s_24`、`s_25`、`s_32`、`s_36`](../CnLawNational/S/CivilCommercial/S010/Part001.lean)

| 议题与依据 | 机器核验及边界 |
| --- | --- |
| #1306 · 第22条、第23条第1款、解释（二）第15条 | `Receipt.start` 取收到索赔请求和首批有关证明资料两日中的较晚日。资料不完整时核验及时、一次性、合格的补件通知及到达。保险人主张扣除且扣除日数已核定时，`deductionDays` 核对发出与到达的先后，并以通知到达至依通知补件到达为区间，计入与核定期间重叠的日数。默认复杂件的起点固定，按原起点核定30日加获准扣除日数的截止点。扣5日时，已过35、36日分别对应净30、31日。普通件自收到请求后核对已认定的及时性。有效另约使用核定的约定起点及截止时点。重复通知、到达不明或主张未核定时保留复核。 |
| #1307 · 第23条第1款、第24条 | `claimDuties` 分别输出核定结果通知的证据结论及给付或拒赔分支。属于保险责任时以给付协议达成日核对第10、11日，有有效另约时使用约定截止时点。协议未达成时默认给付期限待定。拒赔以作出核定日起算，核对第3、4日及是否说明理由，以向被保险人或受益人发出通知书的时点为准。发出早于核定（包括同日）时，时序待核。第23条第2款的迟延损失另行查明。 |
| #1308 · 第25条 | `advanceStatus` 从请求和首批有关证明资料均已收到之日起核对第59日、60日截止点及第61日，采用该期届满时数额能否确定以及已有资料可确定额和届满前实付额的证据。此时仍未确定且欠付的部分，届满时列为应付，超过截止列为届满欠付的历史记录。补件齐备日及第23条的扣除均无输入。已先付3万元、最终确定8万元，`finalBalance` 核得差额5万元。最终额以下的差额守恒，超付留待核查。 |
| #1309 · 第32条第2、3款 | `adjustAge` 限真实年龄符合约定且误报导致保费差异的情形。应交1200元、实交900元，保险人可更正并要求补交300元，或在给付时将8万元按比例支付6万元。两条路径互斥。实交1300元应退100元。金额用整数分或精确有理数分表示，分币舍入由个案核定。应交为零时不进入比例分支。若有已核实的多收款，按多收额退还。第1款解除另行适用。 |
| #1310 · 第36条 | `graceStatus` 限约定分期、首期已缴、当期欠费且无排除默认期间的有效另约。分别核对有效催告后的第30、31日及实际约定缴费期届满后的第60、61日。改变缴费日期的有效约定计入实际缴费期。任一路越过截止即触发，催告证据缺失仍可由约定期路径独立触发。`arrearsEffect` 根据已确定的处理路径核对中止或依约减额。期间内发生合同责任范围内的事故，保险金1万元、欠费600元时可选择全额给付或扣至9400元。欠费超过保险金时，扣费路径留待核查。 |

日历按已查明的适用规则提供公历序数日及截止时点。通常依《民法典》第200、201、203、204条按公历、始日不计入、法定休假日顺延以及末日24时或停止业务的时间计算。24时输入为次日零时，到达截止时点仍在期内。模块的示例核定了工作日、跨闰日及2025年清明节顺延。个案的休假日、业务时间、通知与缴费证据、材料关联性、有效约定、保险责任及证据不足引起的争议交由事实认定处理。范围限定于上述五项核验。[《民法典》期间计算](../corpus/civil_code_general.md) · [国务院办公厅2025年放假通知](https://www.gov.cn/zhengce/content/202411/content_6986382.htm)

---

## 保险事故迟延通知的免责范围

[《中华人民共和国保险法》第二十一条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015 年 4 月 24 日第三次修正，限该版本适用的事故）规定，投保人、被保险人或者受益人知道保险事故发生后负及时通知义务。[InsuranceNotice](../CnLaw/Semantics/CivilCommercial/Insurance/InsuranceNotice.lean) 只处理其他给付条件已满足的事故。及时性、过错、多人之间的归责、因果关系和另途知情均须事先查明，待查时不能把未知填作否定。模型不设固定报案时限。

`Notice.late` 包括知情后未通知。`Impact.difficulty` 表示迟延导致事故性质、原因、损失程度等难以确定，参数只计最终因此无法确定的部分，可以为零。按分将索赔额分成已确定、其他原因无法确定和迟延导致无法确定三项，不重复计算。`positive_iff` 和 `qualifying_exact` 证明，只有故意或重大过失迟报、保险人没有通过其他途径及时知道也不应当及时知道事故发生，且第三项为正时，本条免责上限才为正，此时恰等于第三项。`protected_remainder` 保护前两项免受本条扣减，`full_iff` 刻画正额索赔全部落入免责范围的条件。

---

## 合作作品的整体行权与可分割部分

[JointWork.lean](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/JointWork.lean) 对应[《著作权法》](https://www.ncac.gov.cn/xxfb/flfg/flfg_532/202103/t20210309_50530.html)第14条三款（2020年修正，2021年6月1日起施行，全国骨架 `S004.s_14`），并对读[《著作权法实施条例》](https://ipr.mofcom.gov.cn/law/detail.shtml?id=1999)第9条（2013年修订，同年3月1日起施行）。适用现行法律，合作创作事实已查明，且无其他权属变动。

- `coauthor_iff` 要求本人参与创作且另有至少一名合作者。对整体行权，`agreement` 处理协商一致，`cannot_block_iff` 刻画协商不成时的不得阻止规则。正当理由待核与确认无正当理由分开处理。`share_iff` 核对该路径下正数所得（分）应合理分配给全体合作作者，不推算各人份额。
- `text_difference` 对照不可分割作品的僵局条文。条例只列转让，现行法律另列专有许可和出质。该比较不参与行权计算，三种除外均不直接判定行为效力。
- `separate_iff` 独立核验第3款。作品可分割使用、属于本人所创作的部分且不侵犯整体著作权时，本款允许单独行权。是否侵犯整体著作权由外部认定。

---

## 租赁期限、届满返还与优先承租

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
（2020年5月28日通过，2021年1月1日施行）
[第730、733、734条](../corpus/civil_code_contracts.md#L961-L971)
对应[租赁届满模型](../CnLaw/Semantics/CivilCommercial/Contracts/LeaseExpiry.lean)。

### 事实前提与边界

以有效租赁合同为前提。`Fact` 区分确认成立、确认不成立和待核定。缺证不等于否定。

第730条依第510条补充后仍不能确定期限时，认定不定期租赁。任一方可以随时解除，但应提前合理期限通知对方。通知合理性及第510条补充结果由外部核定，不推定合同已经解除。

第733条返还义务结合第734条第1款判断，仅评价原租期届满这一事由。无异议续用成立时，原合同继续有效且期限为不定期，不据原租期届满认定返还到期。适用的约定或依租赁物性质使用后的状态及符合性均须外部核定。

第734条第2款区分房屋承租人的优先承租权资格与具体同等条件主张。后者以存在可比较的再出租机会为前提。同等条件由外部核定，不推定强制出租、自动缔约或形成固定租期。

### 定理映射

| 定理 | 条文及证明内容 |
| --- | --- |
| `articles_live` | 第730、733、734条生成锚点均为有效状态。 |
| `indefinite_iff` | 第730条前段：未约定或约定不明确，且依第510条仍不能确定，当且仅当本条不定期认定成立。 |
| `indefinite_excluded_iff` | 第730条前段：任一必要条件确认不成立，当且仅当该认定路径被排除。 |
| `indefinite_pending_iff` | 第730条前段：无必要条件被否定且至少一项待核，当且仅当认定待核。 |
| `termination_notice_cases` | 第730条后段：已确认不定期时，解除权限与通知义务并存，通知分别为满足、不满足、待核。 |
| `termination_scope` | 第730条后段：不定期状态确认否定时不适用本解除路径；不定期状态未知时路径待核，分别为充要条件。 |
| `termination_satisfied_iff` | 第730条后段：不定期及合理提前通知均确认成立，当且仅当本路径具有解除权限且通知义务满足。 |
| `continuation_iff` | 第734条第1款：确认届满、继续使用且出租人无异议，当且仅当原合同继续有效并转为不定期。 |
| `continuation_excluded_iff` | 第734条第1款：未届满、未续用或出租人有异议任一确认成立，当且仅当法定续用路径不触发。 |
| `continuation_pending_iff` | 第734条第1款：无排除事实且至少一项要件待核，当且仅当续用效果待核。 |
| `return_due_iff` | 第733条第1句结合第734条第1款：确认届满，且确认未续用或出租人有异议，当且仅当本模型判定届满返还到期。 |
| `continued_no_return_due` | 第733条与第734条第1款：原合同不定期续存，当且仅当返还义务处于本模型的续存分支。 |
| `return_not_expired_iff` | 第733条第1句：确认未届满，当且仅当返回未届满状态。 |
| `return_pending_iff` | 第733条第1句及第734条第1款：届满事实待核，或已届满但续用效果待核，当且仅当返还到期待核。 |
| `outstanding_iff` | 第733条第1句：返还到期且确认未返还，当且仅当返还尚未履行。 |
| `return_condition_iff` | 第733条第2句：到期且已返还时，分别以符合或不符合适用状态标准作为对应结果的充要条件。 |
| `condition_bases` | 第733条第2句：约定标准与性质使用后标准均保留各自外部符合性结论。 |
| `continued_return_not_assessed` | 第734条第1款：确认届满续用且无异议时，不因原租期届满评价返还履行。 |
| `returned_unknown_basis` | 第733条第2句：到期且已返还，但适用状态标准待核时，履行评价待核。 |
| `priority_right_iff` | 第734条第2款：确认届满且为房屋租赁，当且仅当本条优先承租权资格成立。 |
| `priority_equal_iff` | 第734条第2款：确认届满、房屋租赁及同等条件，当且仅当具体优先主张的模型要件成立。 |
| `priority_excluded_iff` | 第734条第2款：上述三项任一确认不成立，当且仅当具体优先主张的模型要件不成立。 |
| `priority_pending_iff` | 第734条第2款：无否定要件且至少一项待核，当且仅当具体优先主张待核。 |
| `objection_switch` | 第734条两款：确认房屋租赁届满且续用，保持条件输入不变，切换异议只改变法定续用效果。 |
| `equal_terms_switch` | 第734条两款：确认房屋租赁届满且续用，保持异议输入不变，切换同等条件改变具体优先主张，不改变续用效果及优先权资格。 |

### 算例与排除

算例覆盖第510条补充成功、失败及待核，解除通知不满足，异议和同等条件独立切换，非房屋续用、不续用仍具备优先主张要件，以及返还符合、不符合、未返还和待核。

不重复 `LeaseTerms` 的第705、707、716—718条及
`FirstPurchaseRightLease` 的第726—728条。
排除第732条死亡后的继续租赁、固定通知天数、
其他解除或返还事由、新续租协议、迟延责任及赔偿计算。
优先承租不等于优先购买，亦不替代无异议续用条件。

---

## 租赁物改善、增设与出租人的救济（民法典第 715 条）

依据[《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第 715 条第 1、2 款（2020 年 5 月 28 日通过，依第 1260 条自 2021 年 1 月 1 日起施行）。对应本仓库 [合同编语料](../corpus/civil_code_contracts.md)。

`CnLaw.Semantics.LeaseImprovement`

- `assessLease` 对同一租赁物的改善和增设逐项判断。须先核实租赁关系、行为性质、实际实施情况及出租人同意是否覆盖该行为。有证据证明未实施与实施情况待核分别输出。已实施但同意待核时，保留 `consentPending`。
- `permitted_iff` 和 `restoration_ground_iff` 分别对应两款。经同意可以实施。经查明实施且未获同意，出租人有请求恢复原状的条文依据，也可依法请求赔偿可归责损失。赔偿与恢复原状是备选救济，具体适用和可赔金额仍须核实。损失字段区分未核实、已核实为零和已核实的正额。
- 金额以整数分记录。`expense_irrelevant` 证明承租人的支出单独变化不影响判定。算例中承租人支出 500 元，出租人的损失可以待核、经查明为 120 元或经查明为零。另一项行为的同意状态不会替代本项核查。

房屋装修特别结算、损失认定和具体裁判结果超出本模块范围。算例只核验规则，不作立法缺陷认定。

---

## 企业跨法律关系留置与第三人动产返还（`CnLaw/Semantics/CivilCommercial/Property/LienReturn.lean`）

[《中华人民共和国民法典》](https://www.moj.gov.cn/pub/sfbgw/zwgkztzl/2025nianzhuanti/2025mfdxcy/)（2020 年 5 月 28 日通过）第 447–450 条与[最高人民法院关于适用《中华人民共和国民法典》有关担保制度的解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28 号）第 62 条，均自 2021 年 1 月 1 日起施行。每次输入一笔债权及拟留置的一份动产。除价值相当性外，各项事实须先查明。

| 依据 | `assess` 核对的边界 | 定理 |
|---|---|---|
| 第 447、449 条 | 到期未履行、已经合法占有、无法律或约定禁留。任一条件缺失即停止本专题判断，不裁判其他返还依据 | `excluded` |
| 第 448 条、解释第 62 条第 1 款 | 同一法律关系下，第三人所有不妨碍留置并优先受偿，第三人仅以所有权请求返还不获支持。非企业之间不能跨关系适用例外 | `same_relation_third_party`、`noncommercial_cross_relation` |
| 第 448 条、解释第 62 条第 2、3 款 | 企业跨关系时，债务人可就非持续经营所生债权请求返还，第三人可请求返还自己的动产。两项支持条件可并存。限于本组规则，只有债务人所有且债权发生于持续经营中才通过跨关系审查 | `debtor_return_iff`、`owner_return_iff`、`debtor_owned_cross_relation`、`return_blocks_priority` |
| 第 450 条 | 可分物另查拟留置部分的价值与债务金额是否相当。其他条件满足时，相当性未决则该范围的优先受偿判断未决 | `priority_iff`、`divisible_scope` |

`third_party_switch` 与 `repair_example` 对照本次修理费和另一独立法律关系下的旧债。两项返还输出均假定提出相应请求，支持条件之外不推断其他事由的裁判结果。价值不相当仅排除肯定所选范围，不推断全部留置权消灭。模型不设估价容差，不处理实现期限或竞合顺位。

---

## 有限合伙人的治理参与与逐笔交易责任

[《中华人民共和国合伙企业法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html)（2006 年 8 月 27 日修订，依第 109 条自 2007 年 6 月 1 日起施行）。[Lean 模型](../CnLaw/Semantics/CivilCommercial/Partnership/LimitedPartner.lean)限同一有限合伙企业和同一有限合伙人的已查明事实。

- 第 68 条第 1 款限制执行事务和对外代表。第 2 款八项仅排除执行事务的认定。在企业中的利益受到侵害等条件须逐项查明。第七项中，执行事务合伙人怠于行权时可以督促其行权，起诉分支还须以自己名义、为了本企业利益。`excluded_iff` 未命中时不推定为执行事务。
- 第 76 条第 1 款的 `external_iff` 要求该笔交易的第三人有理由相信该有限合伙人为普通合伙人并与其交易。第 2 款的 `compensation_iff` 要求未经授权、以企业名义与他人交易并因此使企业或其他合伙人受损。两款可同时触发。
- `assess` 返回逐笔的对外责任和内部赔偿标志。同号多条交易记录返回未决。完整记录中无该笔交易时两项均否。每笔交易须单独记录，即使另有列举行为。模型不认定授权效力、身份变更、交易效力或赔偿金额。

---

## 直播间运营者的标明义务与直播平台的赔偿、追偿

[LivestreamDisclosure.lean](../CnLaw/Semantics/CivilCommercial/ConsumerProtection/LivestreamDisclosure.lean) 核验[网络消费纠纷规定（一）](https://www.court.gov.cn/zixun/xiangqing/348031.html)第12至14条（法释〔2022〕8号，2022年3月15日起施行），衔接[消费者权益保护法](https://www.samr.gov.cn/zt/ndzt/2019n/bjspjsqjxcjwljxyjsckpxc/zcfg/art/2023/art_5004b2b0f4154c76acfca499fe9c737a.html)第44条第1款（2013年修正，2014年3月15日起施行）。限直播销售商品，损害及因果、举证结论和信息提供能力由外部认定。

- 第12条的 `operator_iff`、`weigh_iff` 均要求消费者在直播间点击购买并因此受损。运营者须证明已以足供辨别的方式标明自己并非销售者及实际销售者身份。一项确定举证不能即支持销售者责任请求。两项均已证明则综合交易外观、约定、合作模式、交易过程及消费者认知等认定。待核情形由 `proof_pending` 单列。
- 第13条的 `self_operated` 处理平台直播自营销售者责任。第14条的 `compensation_iff` 另核受损及平台不能提供运营者信息。主体识别项按自然人真实姓名或组织真实名称选取，连同地址和有效联系方式逐项核验。任一项已认定不能提供即无法提供完整信息。尚未查明且无确定缺项时保留复核。
- `hosted_recourse_iff` 要求第14条赔偿条件成立且平台已承担该责任，追偿对象为直播间运营者。赔付记录矛盾时核对依据。模型未处理平台更有利承诺、资质审核及其他连带责任。

---

## 《民法典》借款返还期限与不定期借款两路（`CnLaw/Semantics/CivilCommercial/Contracts/LoanRepaymentTerm.lean`）

**法源与版本。** [广东省通信管理局刊载的《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)，2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行。2026 年 12 月 12 日对照官方全文与 `corpus/civil_code_contracts.md` 第 209、783 行。第 675 条为单款，不人为拆为两款。第 510 条提供补充协议、合同相关条款或者交易习惯的前置核定顺序。

> 第六百七十五条 借款人应当按照约定的期限返还借款。对借款期限没有约定或者约定不明确，依据本法第五百一十条的规定仍不能确定的，借款人可以随时返还；贷款人可以催告借款人在合理期限内返还。

| 原文规则或建模边界 | 可执行定义 | 全称证明与验收 |
|---|---|---|
| 按约定期限返还；已查明无约定与约定不明确均进入第 510 条 | `TermEvidence`, `resolveTerm` | `art675_agreement_priority`, `art675_absent_and_unclear`, `art675_fixed_term_controls` |
| 补充协议优先；不能达成补充协议，再查合同相关条款或交易习惯 | `resolve510` | `art510_supplement_priority`, `art510_related_or_usage`, `art510_indefinite_iff` |
| 三层查明仍不能确定，才启用不定期借款两路；缺证和冲突不兜底 | `Finding`, `TermResolution` | `art675_indefinite_iff`, `art675_agreement_missing_conflict`, `art510_missing_conflict`, `art675_unresolved_propagates` |
| 借款人可以随时返还；贷款人可以催告，具体催告状态独立核验 | `borrowerRule`, `lenderRule` | `art675_borrower_anytime_iff`, `art675_two_paths`, `art675_lender_call_iff`, `art675_nonempty_universal_paths` |
| 核定的最后履行日仍计入期限；观察日在其后才是期后 | `dayPhase` | `day_phase_iff`, `day_exact_boundary`, `art675_days_19_20_21` |
| 催告未发生、资料不足、冲突、合理性待核定或拟定终点被否定均保留 | `CallEvidence`, `ReasonableEnd`, `assessCall` | `call_missing_conflict_absent`, `call_unassessed_end` |
| 有效催告已发生且核定终点不早于催告；无固定宽限日数 | `assessCall` | `call_assessed_end`, `call_dated_iff`, `call_future_conflict`, `call_reversed_end_conflict`, `art675_no_fixed_grace_days` |
| 独立本金账目按整数分精确相减；缺证不归零、超配本金不截断 | `PrincipalAccount`, `principalRemaining` | `principal_missing_conflict`, `principal_exact_iff`, `principal_conflict_iff`, `principal_zero_and_one_fen` |

**验收。** 第 10 日有效催告、外部核定第 20 日为最后履行日：第 19/20/21 日分别输出 `beforeLastDay`、`onLastDay`、`afterLastDay`，借款人随时返还路径均成立。全称定理对任意已核定的非逆序终点成立，包括同日终点；模型不判断零整日间隔在个案中是否合理。匿名算例另检原约定第 30 日、补充协议第 25 日、相关条款或交易习惯第 24 日优先于催告第 20 日；任一待用层的缺证或冲突、未来催告和逆序终点均有对照。存在一个实际输入，使两路结论对所有观察日及催告记录成立，避免空真。全部 28 条公开定理逐项登记至公理审计。

**适用边界。** 本专题预先给定适用本版本、已成立生效的借款义务。`known none` 表示该层查明不能确定期限，不是档案中没有日期；相关条款与交易习惯之间的解释取舍由外部核定。各来源描述依次适用的兜底资料，不表示后续变更已明确的原约定。日序号零有效；依第 200–204 条核定最后履行日及期间调整，日内截止另核。第 20 日不直接判逾期未还，第 21 日也只判期后；未还事实须另查。定期分支不否定依其他规则提前还款，亦不计算第 674、676、677、680 条利息或第 678 条展期。本金账目仅核对已分配至本金的归还金额，不处理利息抵充顺序、超付返还或债务消灭。10,000.01 元本金减已归还本金 10,000.00 元为 1 分；零余额、缺证、超配冲突各自保留。合理期限为个案裁量，本专题不新增缺陷登记。

---

## 《民法典》第672条：约定监督权限、资料范围与逐期报送（`CnLaw/Semantics/CivilCommercial/Contracts/LoanUseSupervision.lean`）

法源：`corpus/civil_code_contracts.md`第777行，2021年1月1日起施行；2026年12月12日与[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)逐字核对。语料SHA-256为`364c933616570b699df229b796c8f6aa85d89587c9963d4c97fba6b80aa97363`。第672条仅作正面核验，40条公开定理均纳入实时清单与公理审计。

| 法条及核验目的 | 模型 | 公开定理 |
|---|---|---|
| 第一句：按照约定检查、监督借款使用 | `AccessKey`, `reviewAccess` | `access_allowed_iff`, `access_no_agreement`, `each_agreed_access_permitted`, `inspection_does_not_grant_supervision`, `supervision_does_not_grant_inspection`, `unrelated_use_not_authorized` |
| 第一句：约定与用途关联缺证、冲突或待核 | `Evidence`, `ScopeResult` | `access_unknown_states`, `loan_use_unknown_states` |
| 第二句：有关报表或其他资料的约定范围；类别和标识不混同 | `Material`, `Requirement.includes`, `reviewMaterial` | `material_scope_iff`, `material_unknown_and_absent`, `material_categories_distinct`, `access_and_material_boundaries` |
| 第二句：依约任选或并交；非空要求和额外资料 | `Requirement.metBy` | `alternatives_are_disjunctive`, `joint_requirement_needs_both`, `requirement_not_vacuous`, `agreed_item_with_extras_satisfies`, `alternative_and_joint_examples` |
| 第二句：截至约定时点的累积提供，按时与迟延 | `providedBy`, `classifyPeriod` | `on_time_iff`, `late_iff`, `single_provision_deadline_boundary`, `nonempty_on_time_and_late_witnesses`, `accumulated_delivery_and_later_extras` |
| 第二句：截止前待履行、截止后未提供/内容不全、零时点 | `PeriodResult` | `empty_before_deadline_pending`, `empty_after_deadline_unprovided`, `incomplete_after_deadline`, `deadline_and_zero_boundaries` |
| 第二句：无报送约定与约定、截止日、核验日、提供记录的未决状态 | `PeriodFacts`, `reviewPeriodFacts`, `reviewPeriod` | `no_agreed_report_duty`, `report_agreement_unknown_states`, `provision_unknown_states`, `deadline_unknown_states`, `assessment_time_unknown_states`, `missing_is_not_proven_nonprovision` |
| 第二句：错误资料与未来已提供记录 | `hasFutureProvision`, `classifyPeriod` | `future_provision_is_conflict`, `wrong_content_and_future_provision` |
| 每季约定验收：按时、按时、迟延、缺证四期完整保留 | `Quarterly`, `reviewQuarters`, `quarterRows` | `four_quarter_acceptance`, `fourth_period_keeps_first_three`, `all_quarters_retained` |
| 两句各依约核验，权限与报送不相互推定 | `assess` | `access_independent_of_reporting`, `reporting_independent_of_access` |

**输入与结论边界：**条文未规定统一季度天数。`either`仅在已查明约定可任选时使用；`both`仅承载另行查明的并交约定。`known none`是查明无本项约定，并非缺证；`known []`是查明完整空提供记录，并非尚未取得记录。依约提供完成时间、材料内容与期间对应、合同效力及适用前提由外部核定。缺证、事实冲突与解释/裁量待核独立编码；同一期多种未决事实按冲突、缺证、解释待核顺序返回，原始输入仍完整保留。缺证期不影响其他期。此模型不产生第673条救济，不作立法缺陷认定，无金额计算。


`agreed_completion_basis_examples`分别核验发送即完成、收讫才完成及完成标准待核：第365日截止、365日发送、366日收讫，前两种约定分别输出按时、迟延；标准未定保留待核。此处比较外部核定的约定事实，不设置法定完成方式默认值。

---

## 无因管理的必要费用与受益限额（`CnLaw/Semantics/CivilCommercial/Contracts/ManagementExpenses.lean`）

[《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行），对照 `corpus/civil_code_contracts.md`。仅处理管理他人事务已支出的必要费用，以自然数分计。费用必要性、避免损失目的、真实意思及管理利益均由外部查明。排除管理人损失补偿及多项请求的分配。

| 条款 | `assess` 的边界 | 定理 |
|---|---|---|
| 第 979 条第 1、2 款 | 任一法定或约定义务均超出模型。无此义务且未追认时，避免损失目的与意思要件须同时成立。符合真实意思或该意思违法、违背公序良俗时满足意思要件。全额路径不受受益额限制。 | `duty_excludes`、`full_iff` |
| 第 980 条 | 在上述无义务、未追认范围内，第 979 条要件不满足，另经认定适用第 980 条且有正额管理利益，才取费用和受益的较小值。缺少认定或受益为零时本路径不成立，不能据此否定其他请求权。 | `limited_iff`、`no_basis_iff` |
| 第 980 条金额 | 上限为同时不超过两额的最大值。受益低于费用才会削减，等额不削减，费用为零时上限为零。 | `limited_greatest`、`limited_boundary` |
| 第 984 条 | 无上述义务且事后追认时，自管理开始适用委托合同有关规定。管理人另有意思表示时单列例外，两者均不计算金额。 | `ratification_routes` |

---

## 《民法典》第925条：受托人自己名义订约的直接约束与例外（#1531）

模块：[MandateDirectBinding.lean](../CnLaw/Semantics/CivilCommercial/Contracts/MandateDirectBinding.lean)。依据[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)及[库内第925条](../corpus/civil_code_contracts.md#L1545)，2020年5月28日通过、2021年1月1日起施行。对照条号后的排版空白后，正文及标点逐字一致；条文 UTF-8 SHA-256（含条号，条号后一个空格，无尾换行）为 `1ed5059e81779b3f63c6f29b95ebdc97e52acd545fd2cf4de9f06d8fee768e74`。本专题是规则核验，不登记立法缺陷或修法建议。

> 第九百二十五条 受托人以自己的名义，在委托人的授权范围内与第三人订立的合同，第三人在订立合同时知道受托人与委托人之间的代理关系的，该合同直接约束委托人和第三人；但是，有确切证据证明该合同只约束受托人和第三人的除外。

适用前提是已经核实委托关系及所涉合同的订立。本模型仅回答第925条的约束对象分流，不自行确认合同成立或效力。`Evidence` 的 `established`、`refuted`、`missing`、`conflict`、`requiresAssessment` 分别为命题已确认、已否定、材料缺失、相反事实认定冲突、材料已有但证明力或法律评价待人工处理。缺证、冲突和裁量评价不会相互替代。

| 条文及核验目的 | 输入或函数 | 全称定理及边界证明 |
|---|---|---|
| 自己名义、授权范围内、订约时知道代理关系三个独立要件 | `Case`, `coreReady` | `coreReady_iff`, `direct_binding_requires_all_three` |
| 主规则与确切证据例外的精确条件、互斥 | `evaluate`, `exceptionOutcome` | `direct_binding_iff`, `exclusive_exception_iff`, `direct_and_exception_exclusive` |
| 非自己名义、授权外、订约时不知情及任一要件未确认 | `ownName`, `withinAuthority`, `knowledgeAtConclusion` | `core_unready_no_binding`, `not_own_name_no_binding`, `outside_authority_no_binding`, `not_known_at_conclusion_no_binding`, `unestablished_core_no_binding` |
| 例外缺证、冲突及待评价，不推定成立或不存在 | `exclusiveException`, `unresolved` | `unresolved_exception_no_binding`, `missing_exception_pending`, `conflicting_exception_pending`, `unassessed_exception_pending` |
| 主规则的冲突、已否定、缺证、待评价分流 | `coreHas` | `core_conflict_reported`, `refuted_core_outside`, `missing_core_pending`, `unassessed_core_pending` |
| 事后记录不回填订约时知情；明确事后才知道与只有事后记录分开 | `laterKnowledgeRecorded` | `later_knowledge_irrelevant`, `only_later_known_outside`, `later_record_alone_pending` |
| 所有未决项目完整保留，包括已排除本条时的例外问题 | `review`, `reviewIssues` | `review_issues_exact`, `unresolved_exception_retained`, `mixed_review_preserves_diagnostics` |
| 正常、异常分支均有可构造见证 | `readyCase` | `ready_cases_all_exception_states`, `authority_outside_case`, `other_name_case`, `all_outcomes_inhabited`, `core_review_boundaries` |

### 验收对照

下表未改变的主规则事实均为已确认。前五行仅切换例外状态；所有算例同时保存在 Lean 中并由 `Main.lean` 演示主要分支。

| 变化 | 结果 |
|---|---|
| 例外经核验不成立 | 直接约束委托人与第三人 |
| 确切证据证明合同只约束受托人与第三人 | 进入该例外 |
| 例外材料缺失 | 缺证待核，两个确定结论均不输出 |
| 例外存在事实冲突 | 事实冲突待核 |
| 例外证明力尚待人工评价 | 待人工评价 |
| 授权外，例外取任意状态 | 不由第925条确认约束对象；保留未决例外项目 |
| 非自己名义订约，例外取任意状态 | 不由第925条确认约束对象 |
| 明确事后才知道，即订约时已核定不知情 | 不由第925条确认约束对象 |
| 只有事后知道的材料，订约时仍缺证 | 缺证待核；事后记录不能倒推订约时知道或不知道 |
| 自己名义缺证、授权事实冲突、订约时知情待评价，分别单独切换 | 分别为缺证、事实冲突、待人工评价 |
| 非自己名义已确认；授权待评价且例外缺证 | 主结论为不由第925条确认；诊断同时保留授权待评价及例外缺证 |

**证据与范围边界：**`exclusiveException.established` 专指已认定有确切证据证明合同**只**约束受托人与第三人；自己名义签字、单方主张或一般材料不能自动填入此值。`.refuted` 是完成核验后例外不成立的输入状态，不是“未提供例外证据”，也不创设委托人须反向举证排除一切例外的实体法义务。确切性、授权范围及知情证据的评价均由外部查明。

`evaluate` 先检查主规则要件；齐备时再检查例外；否则以主规则冲突、已否定要件、缺证、待评价的顺序报告一个主结果。这个顺序是工作流，不是法定证据优先规则。`reviewIssues` 独立保留全部四项的未决问题，故一个主结果不代表其他材料已经核清。`laterKnowledgeRecorded=false` 仅表示没有录入事后知情记录，不表示事后不知情。

本模型不推断授权外合同无效、委托人永不受约束或受托人当然独负全部责任，不实现第926条披露、介入、选择，也不实现追认或表见代理。第925条本身无金额计算，故没有虚构金额字段；若将来连接价款上下文，金额仍须用整数分表达，不改变本条要件。

---

## 《民法典》第926条：委托合同中的披露、介入、选择与抗辩

模块：[MandateDisclosure.lean](../CnLaw/Semantics/CivilCommercial/Contracts/MandateDisclosure.lean)。

法源：[最高人民法院知识产权法庭公布的民法典全文](https://ipc.court.gov.cn/zh-cn/news/view-371.html)、[库内第926条](../corpus/civil_code_contracts.md#L1547-L1551)。2020年5月28日通过，2021年1月1日起施行。三款正文与库内语料核对一致。本专题属于规则核验，不认定立法缺陷。

### 法条与事实前提

适用域为已经查明委托关系及所涉合同的订立。

- 第1款：受托人以自己名义订约，第三人订约时不知道代理关系，受托人因第三人的原因对委托人不履行义务，应向委托人披露第三人。委托人因此可以行使受托人对第三人的权利，但存在法定拒绝缔约例外。
- 第2款：受托人因委托人的原因对第三人不履行义务，应向第三人披露委托人。第三人因此可以选择受托人或者委托人作为相对人主张权利，选定后不得变更。
- 第3款：委托人实际介入时，第三人可以援用其对受托人的抗辩；第三人选定委托人时，委托人可以援用其对受托人的抗辩以及受托人对第三人的抗辩。

`Evidence` 的 `established`、`refuted`、`missing`、`conflict`、`requiresAssessment` 分别表示命题已经确认、已经否定、缺证、事实冲突、待人工评价。

`Case` 独立记录自己名义、订约时不知代理关系、两方向不履行及其各自原因、向适格对象实际披露的事实、拒绝缔约例外。

`wouldRefuseIfKnown` 特指第三人订约时若知道该委托人就不会订约，而不是第三人事后不满意。例外缺证不等于例外不成立；本模型不创设反向举证责任。

### 逐定理映射

| 条文及核验目的 | 全称定理及精确结论 |
|---|---|
| 基础合取 | `both_established_iff`：两个命题均已确认，当且仅当合取已确认。 |
| 确定阻却 | `both_refuted_right`：第二个命题已否定时，合取为已否定。 |
| 已确认前提 | `both_established_left`：第一个命题已确认时，合取保留第二个命题的状态。 |
| 反向命题 | `flip_established_iff`：反向命题已确认，当且仅当原命题已否定。 |
| 未决状态 | `flip_preserves_unresolved`：反转保留缺证、冲突、待评价三个状态。 |
| 第1款及第2款解释前提 | `common_scope_iff`：共用前提已确认，当且仅当自己名义和订约时不知代理关系均已确认。 |
| 第1款披露义务 | `duty_to_principal_iff`：向委托人披露第三人的义务已确认，当且仅当自己名义、订约时不知代理、对委托人不履行及第三人原因均已确认。 |
| 第2款披露义务 | `duty_to_third_iff`：向第三人披露委托人的义务已确认，当且仅当共用两项前提、对第三人不履行及委托人原因均已确认。 |
| 第1款介入资格 | `intervention_right_iff`：介入资格已确认，当且仅当向委托人的披露义务、实际披露第三人均已确认且拒绝缔约例外已否定。 |
| 第2款选择资格 | `choice_right_iff`：选择资格已确认，当且仅当向第三人的披露义务和实际披露委托人均已确认。 |
| 适用域边界 | `scope_unconfirmed_no_duties`：共用前提未确认，两个披露义务均不能输出已确认。 |
| 义务与行为分离 | `duties_independent_of_disclosures_and_exception`：任意改变两个实际披露状态及拒绝缔约例外，两个披露义务不变。 |
| 两路径独立 | `intervention_independent_of_second_route`：任意改变对第三人不履行、委托人原因及向第三人披露状态，第一款介入资格不变。 |
| 两路径独立 | `choice_independent_of_first_route`：任意改变对委托人不履行、第三人原因、向委托人披露及拒绝缔约例外，第二款选择资格不变。 |
| 第1款例外 | `refusal_blocks_intervention`：拒绝缔约例外已确认时，介入资格为已否定。 |
| 第1款披露缺证 | `missing_third_disclosure_pending`：披露义务已确认、例外已否定而实际披露第三人缺证时，介入资格缺证。 |
| 第1款例外缺证 | `missing_refusal_evidence_pending`：披露义务及实际披露已确认而例外缺证时，介入资格缺证。 |
| 第2款披露缺证 | `missing_principal_disclosure_pending`：披露义务已确认而实际披露委托人缺证时，选择资格缺证。 |
| 首次选择 | `first_selection_iff`：已核定尚未选定时，对任一候选相对人首次选择成功并保存该相对人，当且仅当选择资格已确认。 |
| 保持原选择 | `same_selection_unchanged`：已有有效选定时，再次选择同一方保持原状态。 |
| 禁止改选 | `change_selection_forbidden`：已有有效选定且拟选择另一方时，拒绝改选并保留原相对人，不因再次输入的资格状态变化而解锁。 |
| 顺序选择 | `first_selection_then_locked`：资格已确认且首次选定成功后，尝试改选另一方仍保存首次选定并报告禁止改选。 |
| 资格否定 | `refuted_choice_unavailable`：尚未选定且选择资格已否定时，不产生首次选定。 |
| 资格未决 | `unresolved_choice_right_pending`：尚未选定且资格缺证、冲突或待评价时，保留尚未选定状态并分别报告原因。 |
| 历史未决 | `unresolved_selection_history_preserved`：既有选定历史缺证、冲突或待评价时，任意资格状态和拟选择对象均不能自动产生新选定。 |
| 实际选定委托人 | `chosen_principal_iff`：选定委托人的核验结果已确认，当且仅当状态为实际有效选定委托人。 |
| 第3款第一句 | `third_defense_iff`：第三人援用其对受托人的抗辩这一来源已确认，当且仅当介入资格与实际介入均已确认。 |
| 尚未介入 | `no_actual_exercise_no_third_defense`：实际介入已否定时，第三人的该抗辩来源为已否定。 |
| 介入缺证 | `missing_actual_exercise_pending`：介入资格已确认而实际介入缺证时，第三人的该抗辩来源缺证。 |
| 第3款第二句 | `principal_defenses_iff`：委托人援用其对受托人的抗辩，以及援用受托人对第三人的抗辩，两种来源分别当且仅当第三人实际有效选定委托人时确认。 |
| 未选定委托人 | `no_principal_selection_no_principal_defenses`：尚未选定或已经有效选定受托人时，委托人的上述两种抗辩来源均为已否定。 |
| 选定缺证 | `missing_selection_defenses_pending`：选定历史缺证时，委托人的两种抗辩来源均缺证。 |
| 抗辩路径独立 | `third_defense_independent_of_selection`：任意改变第二款选择历史，第三人的第一款介入相关抗辩来源不变。 |
| 抗辩路径独立 | `principal_defenses_independent_of_intervention`：保持有效选定历史不变，任意改变案件输入及实际介入状态，委托人的两种抗辩来源不变。 |

### 验收对照

| 场景 | 模型预期 |
|---|---|
| 第一款事实齐备，例外已否定 | 披露义务及介入资格成立，不自动获得第二款选择资格 |
| 拒绝缔约例外成立 | 阻却介入，披露义务保持 |
| 实际披露明确未发生／缺证 | 介入资格分别为已否定／缺证 |
| 对委托人不履行，但第三人原因被否定 | 第一款披露义务不成立 |
| 第三人原因缺证、冲突、待评价 | 分别保留三个状态 |
| 第二款事实齐备，第一款例外缺证 | 第二款选择资格成立 |
| 委托人原因被否定 | 第二款披露义务不成立 |
| 实际披露委托人缺证，义务已确认 | 第二款选择资格缺证 |
| 非自己名义、订约时明确知情 | 对应路径被阻却 |
| 订约时是否不知代理关系缺证，其余路径事实齐备 | 对应资格缺证 |
| 先选受托人再选委托人，或者相反 | 两种改选均禁止，原选定保留 |
| 有介入资格但尚未实际介入 | 不确认第三人的该抗辩来源 |
| 实际介入且资格成立 | 确认第三人对受托人的抗辩来源 |
| 实际有效选定委托人 | 确认委托人的两种抗辩来源 |
| 选定历史缺证 | 不自动首次选择，两种委托人抗辩来源均待核 |

### 解释及模型边界

第二款没有重复第一款的自己名义及订约时不知代理关系要件。本模型将其作为同一未披露代理关系场景的上下文解释前提，不宣称这是第二款独立明文，也不裁判其他解释口径。

第一款拒绝缔约例外在模型中限制介入资格，不免除披露义务、不扩张到第二款。实际披露是核验“因此”路径的保守条件；通过其他途径得知身份能否产生同等法律效果留待法学评价。

`Selection.chosen` 专指外部已核定的首次有效选定，或由确认选择资格后的 `select` 操作产生的状态，不是选择意愿、拟选择对象或未经核验的诉讼请求。已核定的有效选择不会因当前资格证据缺失而自动撤销；历史事实与其他输入的跨时一致性由外部核验。本模型不处理选定行为无效或撤销等问题。

第一款实际介入须与介入资格分别确认。第三款各结果仅确认相应抗辩来源可以援用，不推定具体抗辩存在、成立或能够对抗全部请求，也不排除其他法律依据下的抗辩。

合取采用已否定、冲突、缺证、待评价的计算优先顺序；确定阻却可能使结论为已否定，但不会改变原始输入中的未决状态。该顺序不是法定证据规则。

本模型不实现第925条直接约束、表见代理、追认、合同成立与效力、债权实体认定、赔偿或责任金额，不预设披露形式、期间及选择方式。

---

## 直播打赏与违反忠实义务处分共同财产

[婚姻家庭编解释（二）](https://www.court.gov.cn/zixun/xiangqing/452771.html)（法释〔2025〕1号，2024年11月25日通过，2025年2月1日起施行）第六、七条，衔接[民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html)（2020年5月28日通过，2021年1月1日起施行）第157、1066、1092条。见 `CnLaw/Semantics/CivilCommercial/Family/MaritalPropertyRemedies.lean` 的 `sources_exist`。

- 第六条的网络直播平台打赏须使用共同财产、未经另一方同意、明显超出家庭一般消费水平且严重损害共同财产利益，才进入该条可认定挥霍的范围。模型不预设金额线。
- 第七条第一款涵盖为重婚、与他人同居等违反忠实义务目的，将共同财产赠与他人或以明显不合理的价格处分。支持另一方基于公序良俗的无效主张不要求严重损害。第157条的返还、折价、过错责任及法律另有规定的情形另行处理。
- 第七条第二款沿用前款行为，另须以成立的转移或变卖及严重损害为由，无须先提出无效主张。该款与第六条分别支持另一方在婚内请求分割或在离婚分割时请求对行为方少分或不分。同次审查两阶段互斥，不确定具体份额。

只输入已查明的同一行为和请求，时际适用另核。输出为假仅表示本路径未触发。第1066条第一项其他事由、第二项法定扶养对象重大疾病需要医治而另一方不同意支付相关医疗费、第1092条一般裁量与离婚后发现有关行为再诉分割均独立审查。

---

## 财产保险的比例赔款与独立施救费限额

[保险法](https://fw.scjgj.sh.gov.cn/alc/law/11/1/20240117133006.html)（2015 年 4 月 24 日修正）第 55、57 条及[保险法解释（四）](https://www.court.gov.cn/fabu/xiangqing/282631.html)（2020 年修正，修正决定自 2021 年 1 月 1 日起施行）第 6 条。[MitigationExpense](../CnLaw/Semantics/CivilCommercial/Insurance/MitigationExpense.lean) 限上述版本适用的单一财产保险承保事故，无重复保险、免赔、特别赔付约定或其他抗辩。金额单位为分。

- 第 55 条第 1、2 款。保险价值 v 取合同载明的约定价值，无约定时取事故发生时实际价值。保险金额 s 须为正，且 s 和核定损失 l 均不超过 v。价值待核或数额不合条件时不输出赔付结果（`missing_value`、`invalid_iff`、`accepted_iff`）。第 3 款超额部分无效及退费另行处理。
- 第 55 条第 4 款。不足额保险按 l × s / v 计算赔款，足额时同一算式等于损失额（`underinsured`、`full_cover`）。分数精确保留，不作逐项取整。
- 第 57 条第 2 款。被保险人于事故后为防损减损已支付的必要、合理费用 x，另计 min(s, x)。费用未核时保留损失赔款且合计待核（`expenses_pending`）。两项各自受保险金额限制，合计可超过一倍且至多两倍，全损且合格费用达到限额时取到两倍（`expense_boundary`、`above_one_limit`、`assessed_total_bound`、`both_limits_reached`）。
- 解释（四）第 6 条。已有正额合格费用，保险人仅以措施未见实效抗辩时，法院不予支持，赔付合计不因该抗辩而降低（`defence_iff`、`defence_does_not_reduce`）。费用资格、合理性及损失均由外部审查，不判断第 57 条第 1 款尽力施救义务的履行情况。

---

## 动产与功能担保顺位病理、三阶分离字典序代数（3S-SLPA）与比较法序论

《中华人民共和国民法典》（2021 年 1 月 1 日起施行）第 403、404、409、414、415、416、429、447、456、641、745 条及[《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28号）第 54、56、57、67 条，对应 `corpus/civil_code_property.md`、`corpus/civil_code_contracts.md`、`corpus/civil_code_security_interp.md` 及深度重构模块 `CnLaw/Semantics/CivilCommercial/Property/MovableSecurityPriority.lean`（基于 MIT 开源项目 [`vespertinewater/PRCLaw`](https://github.com/vespertinewater/PRCLaw) [柯晨皓，中山大学] 深度重构，保留完整上游署名与 `NOTICE` 许可声明）。`sources_exist` 通过 `TextPosition.ofPath?` 核验全部 20 处条文款项路径在仓内逐字官本中的存在性。本模块与既有 `MortgagePriority.lean`、`PurchaseMoneyPriority.lean`、`SecurityPriority.lean` 正交互补。

- **第一阶段：物权追及与正常经营活动买受人涤除**（第 403、404 条，解释第 54、56 条）。在 `BuyerAcquisition` 中完整编码第 56 条第 1 款全部五项除外情形（超量购买、生产设备、担保目的、控制关系、应查未查），证明转让后新设担保不溯及在先受让人（`stage1_post_transfer_registrable_does_not_survive`）、合格正常经营买受人涤除已登记抵押权（`stage1_biocb_extinguishes_registered_mortgage`），且五项除外情形任一成立均排除正常经营买受人资格并维持在先已登记抵押权存续（`stage1_spc56_any_exclusion_disqualifies_biocb`、`stage1_spc56_exclusion_preserves_prior_registered_mortgage`）。
- **结构性顺位病理与任意 k-环清算不可能性**（第 403、414、415、416 条）。证明字面第 403 条与客观第 414 条第 1 款第（二）项无非对称并集（`pathology1_art403_art414_contradiction`、`no_asymmetric_union_art403_art414`）；主观善意修正诱发 Condorcet–Gilmore 三方顺位循环（`pathology2_subjective_mortgage_3cycle`）；第 415 条无环闭包必要性定理证明任何忠实扩展第 414、415 条的严格偏序均不得将未登记担保排在已交付质权之前（`art415_acyclic_closure_forbids_unreg_over_pledge`）；字面第 416 条在双 PMSI 竞存时违反非对称性（`pathology4a_dual_pmsi_mutual_priority`）且在 10 日宽限期内与字面第 415 条冲突（`pathology4b_art415_art416_pmsi_pledge_conflict`）；并给出一般性的任意 `k ≥ 1` 顺位环稀缺变价池清算分配不可能性定理（`k_cycle_waterfall_impossibility`、`cycle3_waterfall_impossibility`）。
- **第二阶段与第三阶段：3S-SLPA 分层代数与第 409 条第 1 款顺位让与**。将六类动产与功能担保映射至 `ℕ³` 分层顺位键，证明严格弱序、任意长度无环与全域三分律（`slpa_irrefl`、`slpa_asymm`、`slpa_trans`、`slpa_no_k_cycle`、`slpa_trichotomy`），并逐条证明对第 456、416、414（一）（二）（三）、415 条与解释第 57 条第 3 款的忠实度（`slpa_fidelity_*`、`slpa_resolves_dual_pmsi_timeOrder`）。针对第 409 条第 1 款，证明朴素局部顺位翻转会诱发三方循环（`naive_subordination_flip_induces_3cycle`），而相对份额置换算子 `applyArt409Subordination` 在任意 `n` 债权人列表上严格保证总额守恒、本金封顶、双边优先及全部旁观债权人零不利影响（`art409_carveout_soundness`、`art409_n_creditor_non_adverse`、`art409_n_creditor_soundness`）。
- **比较法公示登记体制序论**。证明跨法域知情对抗与客观公示混同不可能性（`epistemic_objective_mixing_impossibility`）、英美法 Race-Notice 严格弱序二难（`race_notice_dilemma`）及纯粹客观公示竞先模式（Pure-Race）的严格弱序完备性（`pure_race_strict_weak_order`）。本模块所有金额以整数分计，交付前预登记、期间节假日顺延与破产撤销规则留交外部另核。

---

## 多式联运合同的全程义务、单据及赔偿责任

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行）
[第 838—842 条](../corpus/civil_code_contracts.md#L1275-L1283)
对应[多式联运模型](../CnLaw/Semantics/CivilCommercial/Contracts/MultimodalFreight.lean)。

补充官方来源：[工业和信息化部公开全文](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)。

命名空间：`CnLaw.Semantics.MultimodalFreight`。
生成条文模块：`CnLaw.Generated.CivilCommercial.CivilCodeContracts.Part004`。
基线：`332ed8862de76cb34043000ea71645a4da2d3190`。

### 事实前提与适用范围

多式联运合同性质、经营人身份、实际运输方式及区段由外部核定。
不以承运人数量代替运输方式判断。

`Fact.yes`、`Fact.no`、`Fact.pending` 分别表示事实确认、
事实否定和尚待核实。相互矛盾的证据须先行处理，
模型不承担证据真实性或一致性审查。

`Location.undeterminable` 表示经核实仍不能确定货损区段，
不同于调查尚未完成的 `Location.pending`。

托运人损失责任与经营人货损赔偿适用法律分别判断，
二者不是同一项赔偿请求。

### 第838、839条：全程权利义务与内部责任

经营人自行履行或组织履行合同，均对全程享有承运人的权利
并承担承运人的义务。多式联运经营人与参加多式联运的各区段承运人就各区段运输约定的相互责任
不改变经营人的全程义务。

`journey` 保留履行方式、全程权利义务及内部约定情况。
履行方式不表示合同已经履行完毕，约定存在不表示当然有效。

| 定理 | 法源与证明内容 |
| --- | --- |
| `journey_whole` | 第838条：任一履行方式和内部约定状态下，均保留全程承运人权利义务。 |
| `journey_method` | 第838条：保留自行履行或组织履行的输入方式。 |
| `journey_internal_independent` | 第839条：改变内部约定状态，不改变全程权利义务及既定履行方式。 |
| `journey_agreement` | 第839条：允许约定内部责任，并独立记录是否存在约定。 |

### 第840条：签发单据与可转让性

签发义务以经营人实际收到托运人交付的货物为触发条件。
单据类型依据托运人的要求核对。

`requestedKind = none` 表示没有已核定的类型要求，
不推定必须签发某一类型单据，也不免除签发义务。

| 定理 | 法源与证明内容 |
| --- | --- |
| `document_receipt_trigger` | 第840条第一句：未收货时尚未触发本条签发义务；收货缺证时待核。 |
| `document_due` | 第840条第一句：已收货而未签发时义务已触发；签发事实不明时保留待核。 |
| `document_matches` | 第840条第二句：两类单据均可满足对应的托运人要求。 |
| `document_mismatch` | 第840条第二句：实际类型不同于已核定要求时，明确记录不符。 |
| `document_no_request` | 第840条第二句：没有已核定类型要求时，保留实际类型，不认定类型不符或当然合规。 |

### 第841条：托运人过错致损及转单

分别核对托运货物时的过错、因果关系及经营人实际损失。
三个条件均成立时，托运人承担本条赔偿责任。

任一必要条件已否定时，本条责任不成立；
无否定条件但存在缺证时，返回待核。
转让联运单据不改变上述结论。

| 定理 | 法源与证明内容 |
| --- | --- |
| `consignor_owed_iff` | 第841条：本条责任成立当且仅当过错、因果关系及损失均已确认。 |
| `consignor_negative_iff` | 第841条：至少一个必要条件被否定，当且仅当返回本条责任不成立。 |
| `consignor_pending_iff` | 第841条：无已否定条件且至少一个条件缺证，当且仅当返回待核。 |
| `consignor_transfer_independent` | 第841条：任意事实组合下，单据转让与否不改变本条判断。 |
| `transferred_still_liable` | 第841条：三个条件成立时，已经转让单据仍承担赔偿责任。 |

### 第842条：货损区段与法律适用

已经确认发生货物毁损或灭失时：

- 区段已定位：赔偿责任及责任限额适用调整该区段运输方式的有关法律。
- 区段经核实不能确定：依照民法典第十九章承担赔偿责任。
- 区段调查尚未完成：保留待核，不提前选择第十九章路径。

| 定理 | 法源与证明内容 |
| --- | --- |
| `located_damage_loss` | 第842条第一分句：毁损与灭失均保留已定位区段及其运输方式，指向对应法律。 |
| `undeterminable_damage_loss` | 第842条第二分句：毁损或灭失区段确实不能确定时，进入第十九章路径。 |
| `pending_location_damage_loss` | 第842条：定位尚待核实时，不提前认定区段不能确定。 |
| `chapter19_iff` | 第842条第二分句：进入第十九章分流结果，当且仅当货损已经确认且区段不能确定。 |
| `no_harm_or_pending` | 第842条：无货损或货损事实尚未确认时，不进入赔偿法律选择。 |

### 统一入口及组合证明

| 定理 | 法源与证明内容 |
| --- | --- |
| `articles_live` | 第838—842条：生成条文均标记为有效；不代替独立的官方法源核对。 |
| `assess_in_scope` | 第838—842条：多式联运性质已确认时进入统一评价。 |
| `assess_outside_iff` | 第834条与第838—842条范围区分：同方式联运及其他合同不进入本模型。 |
| `assess_scope_pending` | 第838—842条：合同性质未明时保留待核。 |
| `evaluate_internal_independent` | 第839、842条：改变内部约定状态，不改变全程义务及货损法律选择。 |
| `evaluate_transfer_independent` | 第841条：统一评价中的托运人责任不因单据转让改变。 |
| `evaluate_location_preserves_obligations` | 第838、842条：改变货损区段定位状态，不改变经营人的全程权利义务。 |

### 算例与边界

以铁路、海运组成的多式联运为例。经营人组织履行合同，
存在内部责任约定，收货后依要求签发可转让单据，
托运人过错致经营人损失且已经转让单据，
货物毁损已定位于海运区段。

统一入口同时保留：

- 经营人的全程承运人权利义务；
- 单据类型符合已核定要求；
- 托运人承担第841条赔偿责任；
- 海运区段对应的赔偿法律适用路径。

反例覆盖未收货、签发缺证、双向单据类型不符、
无过错、无因果、无损失、责任条件缺证、区段不能确定、
区段尚待调查、无货损及同方式联运。

### 不覆盖事项

不判断具体区段法律下的免责、赔偿数额及责任限额，
不计算内部追偿，不判断内部约定的具体效力，
不认定单据转让的有效性及权利移转结果，
不处理跨区段混合损害及多重原因分摊。

`segmentLaw` 与 `chapter19` 仅为法律适用分流结果，
不表示经营人必然承担最终赔偿责任。

同方式货物联运另见
[ThroughFreight](mapping/civil-commercial/through-freight.md)，
不将第834条的区段连带责任直接移入本专题。

---

## 多人侵权的按份赔偿总额

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行）第 1168、1170–1172 条对应 [MultipleTortfeasors](../CnLaw/Semantics/CivilCommercial/Tort/MultipleTortfeasors.lean)。调用方先排除第 1169 条教唆、帮助等特别情形，核定因果关系和减免后的待分配总额。共同侵权、共同危险中具体侵权人不明、分别侵权且各行为均足以造成全部损害，均走连带责任分支。共同危险中能确定具体侵权人时，仅由具体侵权人承担，模型不推断其内部份额。

第 1172 条下，按行为人固定顺序输入非负整数分子，个数须等于人数，和须等于正的公分母。金额以分计，`assessed_amounts` 将每个分子乘以总额。仅在已认定责任大小难以确定且未传入份额时均分。缺失或错误的已核定份额不会触发均分。`allocation_none_iff` 刻画所有无分配结果的输入，包括不足二人、分支不符及数据无效。`allocation_conserves` 证明每次成功时分母为正、每人一项、金额分子和等于总额乘以分母，覆盖零分和一分。模型保留精确分数，不处理支付尾差或连带责任人之间的追偿。

---

## 入伙、退伙或变更身份后，合伙债务如何承担

[《合伙企业法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_28f19c7b1d204e69a131292d0b793078.html)（2006 年修订，2007 年 6 月 1 日施行）和[最高人民法院关于民事执行中变更、追加当事人若干问题的规定](https://www.court.gov.cn/fabu/xiangqing/282661.html)（2020 年修正，2021 年 1 月 1 日施行）。[PartnerDebt](../CnLaw/Semantics/CivilCommercial/Partnership/DebtExposure.lean) 的 `source_locations` 核对全国层 S012 款位。仅处理普通合伙企业和有限合伙企业的一笔债务，排除特殊的普通合伙、第 76 条的交易责任、注销和多次身份变动。

- 第 2 条第 2、3 款，第 44 条第 2 款，第 53、60、77、81 条。入伙前债务对新普通合伙人适用无限连带责任，对新有限合伙人以认缴出资额为限。退伙改看债务的**原因**是否在退伙前，即使债务随后才发生。前因成立时，普通合伙人仍负无限连带责任，有限合伙人以退伙时取回的财产承担责任（`pre_admission`、`retirement_limit_iff`）。
- 第 83、84 条。转换时看债务是否在原身份期间**发生**。两种方向均可能触发无限连带责任。任内形成原因并发生的债务，原有限合伙人退伙与转为普通合伙人的责任不同（`exit_and_conversion`）。只核一次已生效的身份变动。关系待查与未命中特定条款分列，后者不推导全面免责。责任依据不直接换算为本次应付额。
- 执行规定第 14 条另核**变更或追加被执行人**。限企业为被执行人、申请执行人已提出申请、对象为身份未变的在伙者。普通合伙人分支要求企业不能清偿生效法律文书确定的债务。有限合伙人分支要求企业财产不足清偿该债务且未按期足额缴资。到期应缴 100 分、对应实缴 99 分，追加责任范围以欠缴的 1 分为限。未届期部分不计入，超额实缴记录退回拆分核实（`limited_addition_iff`、`contribution_boundary`）。
- 第 33 条第 1 款、第 38–40 条。企业先以全部财产清偿。限企业不能清偿的到期余额正好是本笔待分担亏损，比例已依法核定，一名合伙人因无限连带责任实际清偿。企业应付 13 分、已付 3 分，分担比例为 1/3，合伙人清偿 3 分未超过份额，4 分才触发追偿。按交叉乘法精确比较，`recourse_cutoff` 与 `after_firm_iff` 证明严格超过的逐分门槛与两次清偿的衔接。欠款为零、金额矛盾、无剩余亏损、责任路径不符或比例无效均不输出追偿判断。未计算其他合伙人的各自应偿额。

---

## 普通客运中的旅客伤亡、随身物品与托运行李（`CnLaw/Semantics/CivilCommercial/Contracts/PassengerLiability.lean`）

[《中华人民共和国民法典》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日起施行）第 823、824 条。按第 11 条限定为无其他法律特别规定优先的普通客运。`sources_live` 核对 `corpus/civil_code_contracts.md` 所生成骨架中四款的有效状态。旅客资格、因果关系、举证结果和过错均由外部认定。

| 条款 | 判断边界 | 定理 |
|---|---|---|
| 第 823 条第 1、2 款 | 按照规定免票、持优待票、经承运人许可搭乘的无票旅客与全票旅客同受保护。运输过程中发生伤亡，除自身健康原因致害或承运人证明旅客故意、重大过失致害外，承运人应赔。一般过失或仅指称故意均不足免责。 | `same_as_full`、`personal_iff`、`exception_iff` |
| 第 824 条第 1 款 | 随身物品在运输过程中毁损、灭失，还须承运人有过错。 | `compensate_iff`、`no_award_iff` |
| 第 824 条第 2 款 | 托运行李毁损、灭失即转货运规则，责任期间和赔偿另核。 | `freight_iff` |

按规定免票的旅客途中受伤并摔坏随身电脑。无人身免责事由且承运人无过错时，承运人须赔偿伤害，电脑损失不能依第 824 条第 1 款获赔（`personal_only_iff`、`laptop_result`）。模型不判断其他请求权或赔偿金额，也不对未列身份作反面推论。

---

## 客运合同成立、补票、客票遗失与退改

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)（2020年5月28日通过，2021年1月1日施行）[第814—816条](../corpus/civil_code_contracts.md#L1209-L1215)，对应[客票模型](../CnLaw/Semantics/CivilCommercial/Contracts/PassengerTicket.lean)，命名空间 `CnLaw.Semantics.PassengerTicket`。

### 事实前提

成立、有效客票、乘坐情形、实名制及遗失等布尔事实已经核定。四类补票事实可以并存。加收须另行核定符合规定；不支付指依法应付票款未支付，不包括拒付违法收费。遗失不自动构成无票乘坐。退改原因、约定截止时点及实际办理时点分别认定。

### 定理映射

| 条文及定理 | 前提与结论 |
|---|---|
| 814—816 `articles_live` | 生成语料中三条均为现行有效。 |
| 814 `formation_default` | 按出具客票成立，当且仅当已出具客票且无另约、无另有交易习惯。 |
| 814 `formation_exception` | 无论是否出具客票，有另约或另有交易习惯即转由例外规则判断。 |
| 814 `formation_no_issue` | 未出具客票且无两类例外，不能依据出具客票规则认定成立。 |
| 815第1款 `ride_compliant` | 符合本句乘坐要求，当且仅当客票有效且时间、班次、座位号均符合。 |
| 815第1款 `ride_deviation` | 客票有效且至少一项乘坐要求不符合，当且仅当存在本句所指偏离。 |
| 815第1款 `ride_outside` | 无有效客票时，不适用有效客票三项核对结论。 |
| 815第1款 `supplement_iff` | 应补交票款，当且仅当存在无票、超程、越级或持不符合减价条件的优惠客票乘坐之一。 |
| 815第1款 `surcharge_iff` | 本模型认定可以加收票款，当且仅当应补票且拟加收符合规定。 |
| 815第1款 `supplement_without_surcharge` | 已认定应补票而拟加收不符合规定时，补票义务仍在，不取得该加收许可。 |
| 815第1款 `refusal_iff` | 本款拒运许可，当且仅当依法应付票款未支付。 |
| 815第2款 `replacement_iff` | 可以请求挂失补办，当且仅当为实名制客运合同且客票遗失。 |
| 815第2款 `loss_charge_iff` | 实名制客运合同旅客遗失客票时，再次收取票款及其他不合理费用均被禁止；模型中仅这两类收费触发本款禁止结论。 |
| 815第2款 `other_charge_undetermined` | 不属于重收票款或其他不合理费用的收费，本款不直接判断其合法性。 |
| 815 `lost_ticket_alone` | 实名遗失、四类补票事实均不存在且应付票款已支付时，可以请求挂失补办，不触发补票、加收或欠付票款拒运许可，不受加收规则输入影响。 |
| 815 `lost_overdistance` | 实名遗失且仅有超程补票事实时，仍可请求挂失补办，应补交票款，依规才可加收，同时禁止重收票款。 |
| 816 `timing_within` | 实际办理时点不晚于约定截止时点，属于期限内办理。 |
| 816 `timing_late` | 实际办理时点晚于约定截止时点，属于逾期办理。 |
| 816 `deadline_boundary` | 恰好截止时点办理为期限内，晚一个时间单位为逾期。 |
| 816 `timing_unknown` | 截止时点未确定则期限待核；截止时点已定而无实际办理时点则未办理，不直接认定逾期办理。 |
| 816 `change_duty_iff` | 约定期限内办理退票或变更手续的本条义务，当且仅当不能按客票记载时间乘坐系旅客自身原因。 |
| 816 `change_late_iff` | 承运人可以不退票款且不再承担运输义务，当且仅当旅客自身原因不能按时乘坐且已逾期办理。 |
| 816 `change_carrier_outside` | 承运人原因不触发本条旅客退改义务或逾期后果，不论办理时点。 |
| 816 `change_timely` | 旅客自身原因不能按时乘坐且期限内办理时，不触发本条逾期后果。 |
| 816 `change_pending` | 原因待核则返回原因待核；已认定自身原因但期限待核或尚未办理时，分别保留对应状态。 |

### 边界

“可以”均表示许可，不表示必须行使；“不得”表示禁止。逾期办理时不再承担运输义务，与可以不退款分开理解。期限内办理不直接推导全额退款。

另约与交易习惯的效力、冲突及具体成立时点另查。补票金额、加收标准及其他收费的合法性另查；补票不等于重复收取已付票款。无实际办理时点不直接套用逾期办理结论，不判断逾期始终未办理的法律后果。期限计算规则由外部核定。

不处理第820条承运人迟延或其他不能正常运输情形，不推定其他拒运依据、赔偿责任或实际退款结果。模型返回否定值仅表示本规则未触发，不表示其他法律依据不存在。

---

## 专利权无效宣告与已执行、已履行事项

[《中华人民共和国专利法》](https://www.cnipa.gov.cn/art/2020/11/23/art_524_171347.html)第四十七条（2020 年修正，[2021 年 6 月 1 日起施行](https://www.cnipa.gov.cn/art/2020/10/18/art_53_153525.html)）。以涉案权利已被宣告无效、相关事实已查明为前提。全国法骨架 `S003.s_47` 的三款位置由 `article47_in_force` 核验。

- 第一款的自始不存在与第二款的非追溯保护可以同时成立。以事件序号严格比较先后。人民法院的专利侵权判决、调解书须在宣告前作出并已执行；专利侵权纠纷处理决定须在宣告前已履行或已强制执行；专利实施许可合同、专利权转让合同须在宣告前已履行。仅签约、仅作出裁判或完成时点等于宣告时点，均不足以通过检查。模型限于完整履行或执行，部分履行另行分析。未通过检查不推出必退。
- 第二款的赔偿须有专利权人恶意及该恶意给他人造成的损失。第三款限于对应的已付专利侵权赔偿金、专利使用费、专利权转让费。对受保护的正额给付，依第二款不返还明显违反公平原则时应全部或者部分返还。两项义务可并存，不计算赔偿额或抵销。零给付无款可退。 [Lean](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/PatentInvalidation.lean) · `court_iff · decision_iff · performed_contract · compensation_iff · refund_range_iff`

---

## 专利的基础期限、期限补偿、开放许可与职务发明奖金

以下五个模块位于 `CnLaw/Semantics/CivilCommercial/IntellectualProperty/`，核验既定事实下的规则。依据[《专利法》2020 年修正文本](https://www.cnipa.gov.cn/art/2020/11/23/art_524_171347.html)（[2021 年 6 月 1 日起施行](https://www.cnipa.gov.cn/art/2020/10/18/art_53_153525.html)）、[《专利法实施细则》2023 年修订文本](https://www.cnipa.gov.cn/art/2023/12/21/art_98_189197.html)（[国务院令第 769 号](https://www.gov.cn/zhengce/content/202312/content_6921633.htm)，2024 年 1 月 20 日起施行）及[国家知识产权局第 559 号公告所附过渡办法](https://www.cnipa.gov.cn/art/2023/12/21/art_74_189199.html)第 1、13、14、17 条。该办法仅处理审查业务过渡，第 510、511 号公告自 2024 年 1 月 20 日起废止。审查口径核对[局令第 78 号](https://www.cnipa.gov.cn/art/2023/12/21/art_99_189202.html)及[局令第 84 号所附《专利审查指南》2025 年修订版](https://www.cnipa.gov.cn/art/2025/11/14/art_99_202568.html)（修改决定自 2026 年 1 月 1 日施行）。历史案件须另核当时适用的指南。

**日历前提。** 外部核定真实公历日期、周年和月限。细则第 5 条、指南第五部分第七章第 2.3 节规定起算当日不计入，按年、月取对应日，无对应日取月末，程序末日依法定休假及调休顺延。起算日不计入天数不排斥触发事件后当日已有效完成的行为。序日相减只求实际间隔，日期顺序检查不能验证外部日历。细则第 6 条末款排除该条前两款对专利法第 42 条所定期限的适用。模型不判定权利恢复。

**两类补偿的费用与决定。** 过渡办法第 13 条允许收费标准发布前提出的请求按指定期限缴费。[第 594 号公告](https://www.cnipa.gov.cn/art/2024/8/6/art_74_194102.html)第一项规定每件请求费 200 元。[缴费通知](https://www.cnipa.gov.cn/art/2024/8/6/art_75_194116.html)第一项对 2024 年 7 月 26 日前提出的请求规定在 2024 年 10 月 26 日前补缴，实际适用末日由外部核定。补缴算例均在该日期之前完成，不裁断该日能否缴费或能否顺延。两模块仅核验缴费效力日不早于请求日的记录，其他入账次序须核对案卷。请求费须足额缴纳。两模块只核算供审查的期间。细则第 84 条要求主管部门审查，给予补偿须登记、公告，不予补偿须通知。过渡办法第 13 条第 3 款涵盖 2024 年 1 月 20 日前已届满而符合条件的专利，从原期限届满起算。获准后补偿期年费每件每年 8000 元，不足一年部分不收取，另依决定和通知核对缴清义务及未缴足后果。模型不据此认定实际延长。

### 三类专利的期限与生效（PatentTerm）

专利法第 28 条以收到申请文件之日为申请日，邮寄以寄出邮戳日为准。第 42 条第 1 款从实际申请日计算发明 20 年、实用新型 10 年、外观设计 15 年。按过渡办法第 1 条，普通国内申请自 2021 年 6 月 1 日起进入本模型；2024 年 1 月 20 日前适用的[原细则第 11 条](https://www.cnipa.gov.cn/art/2015/9/2/art_98_28203.html)与新细则第 12 条均排除以优先权日替代上述起点。指南第五部分第九章第 4.1 节以期满终止日为首个期外日，遇节假日不顺延。

`term_iff`、`unchanged` 证明固定核定日历和申请日、种类后，更换优先权记录或推迟授权公告均不延长基础期限。`previous_law`、`incomplete` 分离旧法、日历缺失和终点异常。第 39、40 条以授权公告日为生效日。`reached_iff`、`before_announcement`、`missing`、`inverted` 分离公告起点、公告前、无证据和日期倒置。公告起点已到不能证明查询日权利仍然存续。特殊申请、补偿、提前终止及无效判断均在本模块以外。

### 发明专利授权延迟的期限补偿（PatentGrantDelay）

《专利法》（2020 年修正，自 2021 年 6 月 1 日起施行）第 42 条第 2 款与《专利法实施细则》（2023 年修订，自 2024 年 1 月 20 日起施行）第 77 至 79 条规定，专利权人须在授权公告之日起三个月内提出请求。补偿区间自核定的四年、三年期限届满日的较晚者开始，止于授权公告日。按《专利审查指南》第五部分第九章第 2.2 节，四年起点通常为申请日，国际申请采用进入中国国家阶段日，分案申请采用分案递交日。三年起点为已提出实质审查请求且应缴实审费已缴足之日与申请公布日的较晚者，相关实审费免缴情形由核定事实反映。第 78 条第 4 款仅排除依第 47 条第 4 款取得发明专利权的同一申请人、同日、同样发明创造双申情形。

第 78、79 条及《指南》第 2.2.1、2.2.2 节分别规定合理延迟和申请人引起的不合理延迟。合理延迟包括符合条件的复审程序、中止、保全及其他合理情形，申请人引起的延迟包括逾期答复、申请延迟审查、援引加入，以及《指南》列明的恢复权利（能证明由专利局造成延迟的除外）和优先权日起 30 个月内进入国家阶段而未要求提前处理等情形。`assessDeductions_days_iff` 与 `assessDeductions_zero_iff` 证明，区间内已核定的两类扣减互不重复时，净值加扣减等于区间天数，扣减等于区间天数时净值为零。证据缺失、两类日期重叠和扣减超过区间分别触发不同复核结果。验收算例覆盖四年届满较晚、三年届满较晚、两者同日、100 日扣减 20 日和 15 日后为 65 日，以及零值、冲突和越界。

第 559 号公告过渡办法第 13 条以 2021 年 6 月 1 日为授权公告的适用起日，自 2024 年 1 月 20 日起适用实施细则第 77 至 79 条及第 84 条审查。此前已届满且符合补偿条件的专利，补偿期自原期限届满日起算，由 `preRulesExpiryStart_iff` 刻画。`assessFee_ordinary_paid_iff` 与 `assessFee_designated_paid_iff` 对应普通三个月缴费期和 2024 年 7 月 26 日前申请的指定补缴期。普通请求的截止日与指定缴费截止日均使用核定日期，案卷应反映实施细则第 5 条的历法和休假日规则，以及缴费通知提出的 2024 年 10 月 26 日期限。`evaluate_compensable_iff` 在适用范围已核定的前提下证明，请求在窗口内、授权公告晚于四年和三年两个届满日、请求费及时足额缴纳且净值为正，才输出相应补偿天数。

模型使用核定日历的序数日以及区间内核定、各类别内部去重的扣减日数。扣减归因、日期核定、代理或代表人资格、补偿期年费以及第 84 条和《指南》第 2.3、2.4 节的补正、决定、登记与公告均由相应程序处理。现行《指南》补充了国际申请和分案申请的起算规则及各类延迟的识别口径。重叠和缺失证据的复核结果反映输入边界，研究结论限于已核定事实下的规则算术。

### 新药相关发明专利期限补偿的请求与上限（PatentMarketingTerm）

- 《专利法》（2020年修正，2021年6月1日起施行）第四十二条第三款规定五年补偿上限和获准上市后十四年总有效期上限。实施细则（2023年修订，2024年1月20日起施行）第八十至八十四条分别规定资格、请求、计算、保护范围和审查结果。模型 `CnLaw.Semantics.PatentMarketingTerm` 以已核定的新药、相关专利及权利要求资格为输入。第八十三条所限保护范围为该新药及其经批准适应症相关技术方案，范围内权利义务沿用补偿前规则。第八十四条的登记、公告或者通知由行政机关依法完成。
- 依据实施细则第五条、第八十一条与《专利审查指南》第五部分第九章第3.1至3.3节，请求应在三个月期限内提出。对应日、月末规则及法定休假日顺延后的截止日期均由上游核定，期限起算按第五条处理。附条件上市以正式批准日启动请求期限，以附条件批准日计算补偿期限（`conditional_dates`）。授权公告须早于上市批准，对附条件上市，指南第 3.1 节第（1）项未在该处明示如何处理两次批准之间的授权。公告日在附条件批准日之前满足先后要求，在该日或以后且早于正式批准日则转复核（`grant_between_approvals`），不早于正式批准日则不满足。模型还核验请求时权利有效、专利权人提出请求及适当代理或代表手续、权利人与上市许可持有人不同时取得书面同意，以及该专利未获过同类补偿。已生效的选定记录由外部核定，同一药品改选另一项专利以及以同一专利改选另一药品分别由 `same_drug_conflict`、`same_patent_conflict` 拦截。
- 实施细则第八十二条与指南第 3.6 节要求从申请至批准上市的间隔天数减去五年，未在该处细化跨闰年时五年的折算锚点。本模型限于按申请日起五个日历年核定扣减天数的情形（`candidate_as_statutory_difference`），不足时取零。其他口径须另行核对。补偿起点采用补偿前专利期满终止日，纳入已核定的授权延迟补偿。两个上限分别使用补偿起点的五周年和上市批准日的十四周年。数字计算采用公历顺序日和精确减法，由输入提供法定日历上的对应日期及周年日。专利期满终止日沿用指南第五部分第九章第4.1节的规则。对正值，`compensation_maximal`、`positive_end_bounded` 证明补偿取同时满足候选值和两项上限的最大天数。基线已达到或超过十四年截止日时，`no_positive_iff` 证明该请求无正补偿。
- 第559号公告第十三条对2021年6月1日起的请求适用过渡安排，2024年1月20日起适用修订细则审查。请求时有效但在后一日期前届满的专利经审查符合条件时，从原期满日计算（`legacy_expiry_start`）。2024年7月26日前请求的补缴按核定的指定期限处理（`deferred_fee_valid`）。普通请求的请求费按指南第3.2节在三个月请求期内缴足，请求费未确认或过期即无法通过核验。补偿期年费属于决定后的缴费环节。依据指南第3.7节，授权延迟补偿请求待决定，或其请求期未满且未明确放弃时，等待该事项明朗后确定期限（`unresolved_adjustment_blocks`）。

### 期限边界与复核（PatentMarketingTerm）

申请日为2010年6月1日、上市批准日为2022年6月1日时，按二十年基础期限且无其他补偿，候选七年为2,557天，上市至原期满尚余八年。五年上限将补偿限定为1,826天，补偿后的期满终止日为2035年6月1日。申请日为2016年6月1日、上市批准日为2024年6月1日时，候选三年为1,096天，原期限尚余十二年。十四年总有效期上限将补偿限定为730天，补偿后的期满终止日为2038年6月1日。第二例的法定三个月对应日是星期日2024年9月1日，按核定的顺延日期2024年9月2日提出请求，可通过期限核验，次日提出则超过期限。若第二例的2024年6月1日为附条件批准日，2024年8月1日为正式批准日，2024年11月1日提出请求仍在期限内，补偿仍为730天。

算例还覆盖原期限已到十四年上限、一药另选专利、一专利另选新药、缺失日期及过渡期届满。全称结论 `eligible_iff` 给出正补偿的完整模型条件，包括日期顺序、期限、资格、请求费和等待事项。模型信赖核定的节假日、期限起止日期、有效状态及资格材料，未重建官方审查或补偿期缴费后的权利状态。这些边界展示两项法定上限分别起作用，属于规则核验。

### 专利开放许可声明、取得与撤回（PatentOpenLicense）

- **适用范围。** 《专利法》（2020 年修正，2021 年 6 月 1 日起施行）第 50、51 条，《专利法实施细则》（2023 年修订，2024 年 1 月 20 日起施行）第 85 至 88 条，以及国家知识产权局第 559 号公告过渡办法第 14 条。对自 2021 年 6 月 1 日起提出的开放许可声明，自 2024 年 1 月 20 日起按修订后的细则审查。两个界日均包含当日，判定依据是声明提出日和审查日。见 `amendedReviewApplies_iff` 和 `review_outsideTransition_iff`。
- **声明审查与公告。** 《专利审查指南》第五部分第十一章第 2 至 5 节细化公告审查。声明须在授权公告后，由专利权人自愿向国家知识产权局书面提出，并写明专利号、权利人、使用费支付方式和标准、许可期限及其他应明确事项。模型核验真实、准确、清楚且无商业性宣传用语的材料，以及经核定的指南所要求的方式、材料和形式，例如签章、共有权人同意或约定的证明、联系方式、承诺及费用计算说明。指南对固定费用及提成使用“一般”标准，具体材料合规性由外部核定。
- **障碍与质押。** 实用新型和外观设计需要专利权评价报告，审查指南同时排除认定其不符合授权条件的评价报告。发明声明没有该报告要求。细则第 86 条所列障碍包括有效期内的独占或排他许可、第 103、104 条中止情形、未按规定缴纳年费、出质未经质权人同意及其他妨碍有效实施的情形。指南另列专利权已经终止或被宣告全部无效。其他条件相同时，模型区分质权人拒绝同意、同意待核与已同意。见 `report_requirements`、`review_eligible_iff`、`review_blocked_iff`、`review_consentUnverified_iff` 和 `no_grant_or_statutory_obstacle_blocks`。
- **个人取得、撤回与备案。** 第 50 条第 2 款、第 51 条第 1 款、细则第 87 条和指南第五部分第十一章第 3.5、4、6、7 节。对于经核定依法公告的声明，特定当事人在可取得许可的期间内书面通知专利权人并按公告方式、标准完成付费义务，模型以两项条件均完成的日期记载取得。提交书面撤回请求本身不改变取得条件。撤回自公告日起生效，公告日前已取得的许可保有其效力。只有公告、或者未完成书面通知与付费之一，均无法证明特定当事人已取得。达成后由专利权人或被许可人凭书面证明办理备案。见 `acquisition_iff`、`acquisition_without_publication`、`acquisition_missing_conditions`、`pending_withdrawal_has_no_effect`、`prior_acquisition_survives_withdrawal`、`acquisition_blocked_at_or_after_withdrawal` 和 `record_filing_iff`。
- **并行许可与年费减缴。** 第 51 条第 2、3 款、细则第 88 条及指南第五部分第十一章第 8 节。开放许可期间，专利权人可就使用费协商后给予普通许可，独占和排他许可被排除。适用减缴政策时，模型核验开放许可实施合同已生效且处于许可期间、备案已准予、年费在备案时尚未到期、撤回后的下个专利年度尚未开始，以及不存在虚假材料或隐瞒事实等手段。见 `parallel_permission_iff`、`fee_reduction_ground_iff` 和 `dishonest_fee_reduction_blocked`。具体减缴金额由相应收费政策确定。
- **边界。** 日期为外部核定的公历序日。许可届满、专利年度及细则第 5 条依法适用时的月末和假日顺延，在输入前核定。取得与撤回按公告生效日比较，授权公告先后可用同日顺序核定。模型限于通常的国内开放许可程序，范围不包括不当公告、依职权终止或撤销及其影响、跨境技术交易、纠纷裁判和基础专利权的整体有效性。历史取得记录本身不能证明特定查询日仍在许可期限内。

另见[全面推进专利开放许可制度实施工作的通知](https://www.cnipa.gov.cn/art/2024/7/16/art_75_193774.html)第二部分。第 594 号公告第二项规定实施期间年费减免 15%，可择最优惠政策，不重复享受。

### 职务发明创造的奖励与报酬（PatentServiceAward）

- **适用范围。** 《专利法》（2020 年修正，2021 年 6 月 1 日起施行）第 15 条、《专利法实施细则》（2023 年修订，2024 年 1 月 20 日起施行）第 5 条、第 92 至 94 条。模型要求确认属于职务发明创造、单位被授予专利权且经核定适用修订细则（`scope_covered_iff`）。国家知识产权局第 559 号公告过渡办法第 17 条将其范围限定为与专利审查业务处理相关条款的过渡适用。奖金规范的跨期适用须另行核定，模型以核定结果为输入。
- **奖励依据及缺省奖金。** 第 92 条允许当事人约定奖励方式和数额，或者由单位在依法制定的规章制度中规定。模型在确认有适用约定或制度时转入个案审查，仅在二者均确认不存在时进入第 93 条第一款的缺省奖金核验，证据不足时待核（`agreement_or_rules_controls_iff`、`statutory_default_iff`、`award_enters_default_iff`、`award_terms_unresolved_iff`）。缺省金额为每项发明专利 4,000 元，每项实用新型或外观设计专利 1,500 元，均以整数分核验。
- **发放期限。** 缺省奖金须在公告授予专利权之日起三个月内发放。模型接收核定的公历序数末日，涵盖第 5 条规定的起算日不计入、对应日或月末日以及法定休假日顺延至其后首个工作日。公告当日的给付可作日级核验，公告前给付另需审查。模型区分日历缺失、末日不晚于公告日、缺少给付记录以及给付日早于公告日（`default_missing_deadline`、`default_inconsistent_deadline`、`default_missing_payment`、`default_pre_announcement`）。
- **从优与实施后报酬。** 第 93 条第二款规定，因所属单位采纳发明人或设计人的建议而完成发明创造的，应当从优发给奖金。采纳与完成之间的因果关系经确认后，模型提示审查从优要求（`preferential_review_required_iff`），并将从优幅度及其与约定、制度的关系留给个案审查。第 15 条以推广应用的范围和经济效益为依据规定实施后的合理报酬。第 94 条在适用的报酬约定与制度均确认不存在时转介《中华人民共和国促进科技成果转化法》（`remuneration_referral_iff`）。奖励和报酬各自核定约定、制度及所涉事实。

### 职务发明创造奖金的金额与期限边界（PatentServiceAward）

`default_assessment_iff` 刻画缺省奖金可核验的全部输入条件，并分别返回金额是否达标与发放是否及时。`exact_minimum_on_last_day`、`one_fen_short_on_last_day` 和 `exact_minimum_one_day_late` 对任意专利类别与有效核定日历证明末日恰达、末日少一分、足额晚一天的不同结果。算例以 2024 年 2 月 19 日为授权公告日，采用顺延到 5 月 20 日的核定末日，并逐一核验三类专利。结论限于单项专利单次现金奖金与日级日期，适用于缺省规则的金额和时间核验。多人分配、分次给付、约定或制度的效力和冲突、从优幅度及实施后报酬的计算仍待个案核定。

---

## 打印遗嘱见证人的逐页签名与身份核验

[《民法典》第 1136、1140 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)与[最高人民法院继承编解释（一）第 24 条](https://www.court.gov.cn/zixun/xiangqing/282091.html)均自 2021 年 1 月 1 日施行。[PrintedWillWitnesses.lean](../CnLaw/Semantics/CivilCommercial/Succession/PrintedWillWitnesses.lean)假定已确定适用上述规则，同一身份编号在各页指向同一人。

| 核验内容 | 模型 | 定理 |
|---|---|---|
| 第 1140 条与解释第 24 条。继承人、受遗赠人的债权人、债务人及共同经营的合伙人均排除，保留其他已认定的利害关系 | `Witness.assessed` | `qualified_iff` |
| 在场名单中身份重复或混入遗嘱人时返回 `none`，需先核清名单。每页重复签名不增加人数，未在场者不计入 | `check` | `check_none_iff`、`identity_boundaries` |
| 第 1136 条。名单无冲突、页集非空、每页均有遗嘱人签名及年月日，且至少两名不同的合格在场者各自签遍每页，恰好对应 `some true` | `check`、`witnessedEveryPage` | `check_iff`、`empty_pages`、`incomplete_page` |
| 新检查通过必能通过原人数检查。反向不成立，甚至任意两页都有两名共同签名者，也可能只有一人签遍三页 | `toCounts`、`twoPages` | `implies_counts`、`same_counts_different_signers`、`pairwise_is_not_global` |

`some false` 表示名单无冲突但必要条件未满足。身份、在场见证、签名真伪及关系事实由外部核定。模型只检查日期要素是否齐全，不判断日期是否合法、其他人员漏签的后果或遗嘱最终效力。

---

## 人身安全保护令代申请与发令

[专题说明](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/topics/civil-commercial/protection-order.md) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Family/ProtectionOrder.lean)

| 依据 | 核验内容 | 定理 |
|---|---|---|
| 反家庭暴力法第 23 条、法释〔2022〕17 号第 1、2 条 | 因年老、残疾、重病等无法申请时的主体、意愿和申请事由，独立于离婚起诉及发令审查 | `accept_iff`、`proxy_boundary`、`divorce_irrelevant`、`review_independent_acceptance` |
| 同法第 27 条、同规定第 3、6 条 | 家庭成员间经常性跟踪造成身体或精神侵害，法院对家暴或现实危险的较大可能性评价与其他发令条件 | `stalking_iff`、`issue_iff`、`danger_boundary`、`illness_stalking_boundary` |

---

## 重整期间谁行使财产管理和营业经营职权？

[《中华人民共和国企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2006 年 8 月 27 日通过，2007 年 6 月 1 日起施行）第 72 至 74 条对应 `corpus/enterprise_bankruptcy_law.md` 和 `CnLaw.Semantics.ReorganizationManagement`。`provisions_live` 核对四处款位。以法院裁定债务人重整之日起至重整程序终止为重整期间，期间外 `allocate` 返回 `none`（`outside_iff`）。

- 第 73 条第 1、2 款。债务人申请且法院批准自行管理的决定仍有效时，债务人在管理人监督下行使上述职权。此前已依法接管财产和营业事务的管理人应向债务人移交两者。未接管时也可自行管理，无此移交义务（`supervised_iff`、`approval_contrast`）。
- 第 74 条。未申请、待批、被拒或自行管理已终止时，按管理人负责管理的情形处理。管理人可聘任债务人的经营管理人员负责营业事务。名单可为空，任意替换名单均不改变职权、监督或移交义务（`administrator_iff`、`appointments_preserve_authority`）。

[《全国法院民商事审判工作会议纪要》第 111 点](https://www.court.gov.cn/zixun/xiangqing/199691.html)仅作实务参照，限定职权范围并区分自行管理终止与重整程序终止。期间、申请状态、接管及人员身份须外部核定。模型不预测审批，不裁断第 28 条聘用必要工作人员的许可问题，也不从第 74 条名单清空推断劳动关系终止。

---

## 重整期间终止重整并宣告破产 (`CnLaw/Semantics/CivilCommercial/Bankruptcy/ReorganizationTermination.lean`)

[《企业破产法》第78条 (2007-06-01)](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html) 按第72条确定重整期间。管理人或利害关系人请求，且具备任一事由，法院应裁定终止重整程序并宣告债务人破产。第（一）项要求经营和财产状况均继续恶化且缺乏挽救可能。第（二）项涵盖债务人欺诈、恶意减少债务人财产或其他显著不利于债权人的行为。第（三）项要求债务人行为致管理人无法履职。后两项即使仍可挽救也适用。仅经营恶化不足。本条未触发不排除第79条第3款、第88条等其他依据。

模型以已认定的事实为输入。仅将缺乏挽救可能改为仍可挽救，恰在期间与请求条件齐备且原先仅第（一）项成立时，才会改变本条裁判义务。

| 建模符号 | 全称定理 |
|---|---|
| `Art78Facts`, `art78Duty` | `art78_trigger_iff`, `art78_missing_prerequisite`, `art78_deterioration_only`, `art78_rescuable`, `art78_debtor_prevents_performance`, `art78_rescue_changes_duty_iff` |

---

## 实际施工人向发包人主张权利的受理日分流

[《建工解释一》第 43 条](../corpus/construction_contract_interp1.md#L161-L165)（法释〔2020〕25 号，2021 年 1 月 1 日起施行）第 2 款与[《建工解释二》第 6 条、第 7 条](../corpus/construction_contract_interp2.md#L25-L27)（法释〔2026〕12 号，2026 年 6 月 30 日起施行）对应 `CnLaw.Semantics.ConstructionActualBuilderClaim`。[《建工解释二》第 23 条第 2 款](../corpus/construction_contract_interp2.md#L83-L85)规定，该解释施行后新受理的一审建设工程施工合同纠纷案件适用该解释。模型限于接受转包或者违法分包的单位或者个人，金额以分计，以下均为规则核验。

| 一审受理日 | 直接请求发包人承担的数额 | 代位权路径的上限 |
|---|---|---|
| 2026 年 6 月 29 日 | 到期债权额与欠付数额中的较小值 | 到期债权额与欠付数额中的较小值 |
| 2026 年 6 月 30 日 | 0 | 到期债权额与欠付数额中的较小值 |

- `art43_conclusion_for_old_case` 与 `interp2_conclusion_for_new_case` 核验两种受理日下各只有一条解释合资格，`regimes_disjoint` 核验两条的适用范围不重叠。
- `direct_cliff_concrete` 核验欠付 100 万元时，到期债权 150 万元和 60 万元两种情况下 6 月 29 日与 6 月 30 日的数额。
- 代位权的上限依据[《民法典》第 535 条第 2 款](../corpus/civil_code_contracts.md#L319-L321)，以债权人的到期债权为限，并以发包人欠付的数额为限。`subrogation_cap_independent_of_acceptance_day` 核验该上限不因受理日变化。
- `zero_claim_zero_recovery` 与 `zero_owed_zero_recovery` 核验到期债权或欠付数额为零时，两条路径的数额都为零。

最高人民法院民一庭负责人就《建工解释二》[答记者问](https://www.court.gov.cn/zixun/xiangqing/504201.html)时说明，《建工解释一》第 43 条与《建工解释二》第 6 条的规定不一致，按第 23 条关于效力的规定，第 43 条不再适用。答记者问不是司法解释，模型以两份解释的条文为依据。模型不处理借用资质的单位或者个人向发包人主张权利、农民工请求先行垫付或者先行清偿、多层转包和多层违法分包、发包人欠付数额的查明，以及代位权的其余成立要件。

限于 2021 年起受理的情形。代位权在分界日前依《建工解释一》第 44 条，分界日起依《建工解释二》第 7 条，均须另核《民法典》第 535 条所列要件。

---

## 公司越权担保的对外效力与赔偿上限

[《担保制度解释》第 7 条、第 8 条、第 9 条、第 17 条](../corpus/civil_code_security_interp.md#L43-L109)（法释〔2020〕28 号，2021 年 1 月 1 日起施行）对应 `CnLaw.Semantics.UltraViresCorporateSurety`。模型限于法定代表人超越权限订立担保合同的情形。金额以分计。第 7 条至第 9 条和第 17 条是现行规则的核验。第 8 条第（三）项的分母有两种读法，属于有待解释填补的问题，两种读法分别建模，不登记为缺陷。

**担保合同对公司是否发生效力**

| 已核实的事实 | 担保合同对公司是否发生效力 | 公司的责任 |
|---|---|---|
| 普通公司，相对人善意 | 发生效力 | 承担担保责任 |
| 普通公司，相对人非善意 | 不发生效力 | 按第 17 条判定，可能为零 |
| 属于第 8 条三项情形之一，上市公司仅限第（一）项 | 发生效力 | 承担担保责任 |
| 上市公司，相对人根据公开披露的决议信息订立合同 | 发生效力 | 承担担保责任 |
| 上市公司，相对人没有根据公开披露的决议信息订立合同 | 不发生效力 | 不承担担保责任，也不承担赔偿责任 |

- `art7_ordinary_good_faith_effective`、`art7_ordinary_bad_faith_ineffective` 核验普通公司的两种结果。`art7_ordinary_bad_faith_cap` 核验非善意时的赔偿上限。
- `art8_exception_makes_contract_effective` 核验第 8 条的例外。`art8_item23_unavailable_to_listed_company` 核验第（二）项、第（三）项对上市公司不适用。
- `art9_disclosure_effective`、`art9_no_disclosure_no_liability` 核验上市公司的两种结果。
- `not_ultra_vires_out_of_scope` 核验法定代表人没有越权时，模型返回 `none`，不默认为零。

**第 17 条的赔偿上限**

| 条件 | 债务人不能清偿部分 | 赔偿上限 |
|---|---|---|
| 主合同有效，债权人与担保人均有过错 | 100,000,000 分 | 50,000,000 分 |
| 同上 | 1 分 | 0 分 |
| 主合同有效，担保人有过错，债权人无过错 | 100,000,000 分 | 100,000,000 分 |
| 主合同有效，债权人有过错，担保人无过错 | 100,000,000 分 | 0 分 |
| 主合同无效导致担保合同无效，担保人有过错 | 300 分 | 100 分 |
| 同上 | 200 分 | 66 分 |
| 主合同无效导致担保合同无效，担保人无过错 | 300 分 | 0 分 |

- `art17_caps_one_million_yuan`、`art17_caps_concrete` 核验表中数额。`art17_half_rounds_down`、`art17_third_rounds_down` 核验上限不是整数分时向下取整。
- `art17_cap_le_unpaid`、`art17_cap_monotone`、`art17_zero_unpaid_zero_cap` 核验上限不超过不能清偿部分、随不能清偿部分不减、不能清偿部分为零时上限为零。
- `art17_invalid_not_above_valid_both_at_fault` 核验主合同无效时的上限不高于主合同有效且双方均有过错时的上限。
- `art17_valid_caps_pairwise_distinct` 核验不能清偿部分不少于 2 分时三种过错组合的上限两两不同。`art17_one_fen_boundary` 核验只有 1 分时，双方均有过错的上限向下取整为零，与债权人单方有过错的上限相同。

**第 8 条第（三）项签字比例的两种读法**

公司为股东甲的债务提供担保。甲持股 50%，乙持股 30%，丙持股 20%。甲不得参加表决。

| 签字同意的股东 | 读法一：分母剔除甲 | 读法二：分母为全部表决权 |
|---|---|---|
| 乙、丙 | 100%，达到三分之二 | 50%，没有达到 |
| 乙 | 60%，没有达到 | 30%，没有达到 |

- 读法一与《公司法》第十五条第三款“出席会议的其他股东所持表决权”的口径一致，读法二取条文的字面。两种读法均为待核假设，分别对应 `readingExcludingCandidate` 和 `readingTotalCandidate`。
- `art8_total_reading_implies_excluding_reading` 核验读法二达到三分之二的，读法一也一定达到。
- `art8_readings_disagree` 核验两种读法在乙、丙都签字时结论不同。`art8_no_conclusion_where_readings_differ` 核验这一情形下不能得出是否达到三分之二的唯一结论。
- `art8_full_signature_conclusion`、`art8_minority_signature_conclusion` 核验两种读法结论相同的情形有唯一结论。
- `art15_majority_does_not_imply_two_thirds`、`art8_excluding_threshold_implies_art15_majority` 核验第十五条第三款的过半数与第八条第（三）项的三分之二是两个不同的门槛。过半数通过不代表达到三分之二，有权股东全部出席、分母为正且同一组人同意时，达到三分之二可推出过半数。

模型不处理相对人是否善意的事实认定、公司内部决议程序的效力、法定代表人越权造成公司损失时对公司的赔偿责任，以及担保合同无效时其余责任的分担。本次没有检索裁判案例，两种读法在实务中的适用情况需要法学读者复核。

第 8 条例外优先。这里只判断越权抗辩，主合同等其他效力事由另核。模型对上市公司控股子公司排除第 8 条第一款第二、三项的处理属于假设，未覆盖第 9 条第三款的其他交易场所公司。两种签字读法均要求有效表决权为正，签字权数不越界。

---

## 侵害知识产权民事纠纷惩罚性赔偿司法解释（`CnLaw/Semantics/CivilCommercial/IntellectualProperty/IpPunitiveDamages.lean`）

语料依据：`corpus/ip_punitive_interp.md`（《最高人民法院关于审理侵害知识产权民事纠纷案件适用惩罚性赔偿的解释》，法释〔2026〕7 号，2026-04-07 版本，2026-05-01 起施行，同时废止法释〔2021〕4 号）。本专题为现行司法解释规则正面核验（40 条公开定理，覆盖第 1–8、11–14 条），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 14 条：2026-05-01 施行日、施行前已生效裁判再审不溯及与缺省裁判日防御拦截 | `effectiveDate`, `TimeEffectStatus`, `evaluateTimeEffect` | `art14_not_in_force_before_effective`, `art14_retrial_missing_prior_date_none`, `art14_pre_effective_final_retrial_excluded_iff`, `art14_non_retrial_applicable`, `art14_cliff_concrete` |
| 第 1、2、5 条：实质请求要件、商业秘密适格与一般不正当竞争排除及法律另有规定但书 | `InfringementSubject`, `subjectEligible`, `SubstantiveElements`, `substantiveGateOk` | `art5_other_unfair_competition_barred`, `art5_other_unfair_competition_special_law_exception`, `art5_trade_secret_eligible`, `art1_art2_art5_substantive_gate_iff` |
| 第 3、4 条：一审辩论终结前增加应准许、二审调解不成不予支持与另诉不予受理四要件（含未释明/不同事实放行边界） | `ProceduralRequest`, `ProceduralDisposition`, `evaluateProcedure` | `art3_first_instance_before_debate_mandatory`, `art3_second_instance_mediation_failed_unsupported`, `art4_separate_suit_barred_iff`, `art4_without_court_clarification_not_barred`, `art4_different_fact_not_barred`, `art3_art4_cliffs_concrete` |
| 第 6、7 条：故意“可以认定”且允许反证推翻 vs 情节严重“应当认定”之规范强度对比 | `IntentEvaluation`, `SeriousnessEvaluation`, `evaluateArt6Intent`, `evaluateArt7Seriousness` | `art6_rebuttal_defeats_presumption`, `art6_may_find_iff`, `art7_shall_find_iff` |
| 第 8 条：主基数优先、已查明零基数不回退许可使用费、许可使用费兜底与**法定赔偿绝对排除** | `PrimaryBaseState`, `DeterminedBase`, `determineBase` | `art8_statutory_damages_invariant`, `art8_statutory_only_returns_none`, `art8_primary_precedes_license`, `art8_zero_ascertained_no_fallback`, `art8_license_fallback_iff`, `art8_determined_base_pos`, `art8_base_hierarchy_concrete` |
| 第 8、11、12 条：非整数正分母有理数倍数、总额 5 倍上限（消解“1+5=6 倍”分歧）、合理开支外置与防放大全称定理 | `RatMultiplier`, `capTotalMultiplierAtFive`, `totalMultiplierFromAdditive`, `ExactFen`, `PunitiveAward`, `computePunitiveAward`, `erroneousFoldedTotal` | `art11_zero_den_rejected`, `art11_sub_unit_multiplier_rejected`, `art12_zero_base_rejected`, `art12_capped_damages_le_five_base`, `art12_capped_damages_ge_one_base`, `art12_grand_total_exceeds_five_base_at_cap_iff`, `art8_art12_expenses_anti_amplification`, `art12_additive_gt_four_capped_to_five`, `art11_indivisible_exact_whole_fen_none`, `art11_non_integer_multiplier_concrete`, `art12_five_cap_and_additive_cliff_concrete` |
| 第 13 条：同一行为行政罚款/刑事罚金**执行完毕**方触发倍数考量门控 | `FineConsideration`, `evaluateArt13Fine` | `art13_fine_consideration_iff`, `art13_unexecuted_fine_not_triggered` |
| 全链条端到端核验与 5 倍上限全局守恒 | `IpPunitiveCase`, `IpPunitiveVerdict`, `evaluateIpPunitiveCase` | `end_to_end_award_respects_five_cap`, `art6_art7_art13_and_pipeline_concrete` |

**建模边界：**金额统一以整数分（`Nat`）与正分母精确有理数（`ExactFen`）表达，不作隐式浮点或取整截断；第 6 条第 1 款、第 7 条第 1 款的综合裁量事实判断、第 9 条营业/销售利润率及同行业平均利润率的具体财务核算、第 10 条证据妨碍与民事诉讼法第 114 条法律责任的个案事实认定，以及单行知识产权法另有特别规定时的具体例外均留作外部输入。

起诉主张与获判条件分开。另诉未受第 4 条阻断时假定其他起诉要件已满足，二审调解成功只退出判赔计算。第 8 条须另核特别规定。一倍下限来自所选单行法假设。

---

## 公司法第54条不能清偿到期债务的认定时点

语料依据：`corpus/company_law.md`（第 54 条），模型见 `CnLaw/Semantics/CivilCommercial/Company/CompanyAcceleratedCapitalTiming.lean`。本专题为“公司不能清偿到期债务”认定时点在两种读法下的门控计算核验（12 条公开定理，含 `timing_readings_disagree`），不新增 `SEMANTIC_FAULTS` 或修法草案。两种读法均无明文，属待核假设，分别建模，待决事项见认领 Issue #1297。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 读法一（严格）：以生效的终结本次执行程序裁定为前提，主张日不早于裁定生效日；裁定生效之前的主张不能成立 | `canClaimStrict`, `rulingEffectiveBy` | `canClaimStrict_iff`, `canClaimStrict_before`, `canClaimStrict_withoutRuling` |
| 读法二（实质）：以公司客观上缺乏清偿能力已经认定为前提，终本裁定只是认定依据之一 | `canClaimSubstantive`, `insolvencyEstablished` | `canClaimSubstantive_of_proven`, `canClaimSubstantive_of_ruling` |
| 两读法的关系：有不晚于主张日生效的终本裁定即推定缺乏清偿能力已经认定，读法一下可以主张的情形读法二下均可主张 | `strict_implies_substantive` | `strict_implies_substantive` |
| 公司有足够财产清偿、仅是拒绝支付（不能清偿不含不愿清偿）的，两种读法下均不能主张 | `solvent_company` | `solvent_company` |
| 验收看例（裁定在先、主张时无裁定、公司有清偿能力） | `example1Gate`, `example2Gate` | `acceptance_example1`, `acceptance_example2_proven`, `acceptance_example2_unproven`, `acceptance_example3` |

**建模边界：**日期按自然整日序数；以核实的生效日为准。执行程序中申请追加未届出资期限股东为被执行人的处理路径、终本裁定之后公司又有财产可供执行的情形、2024 年 7 月 1 日之前法律事实的时间效力，不在本模块建模。认定之后的受偿数额计算见 `CompanyAcceleratedCapital.lean`。

两种读法均为待核假设。缺少认定依据不能反推有清偿能力。

---

## 《担保制度解释》第17条：无效担保赔偿责任上限（`CnLaw/Semantics/CivilCommercial/Property/InvalidSecurityLiability.lean`，第三阶段 v0.3 增量）

本专题对《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》（法释〔2020〕28号）第十七条作正面核验，不新增 `SEMANTIC_FAULTS`。模型只接受五种已依法定性的分支，并以整数“分”计算“债务人不能清偿部分”的赔偿上限：主合同有效、担保合同无效时，双方均有过错不超过二分之一，担保人有过错而债权人无过错为全额，债权人有过错而担保人无过错为零；主合同无效导致担保合同无效时，担保人无过错为零，担保人有过错不超过三分之一。

14 条公开定理见模块并登记于 `CnLaw/AxiomAudit.lean`。`cap_le_unable`、`both_fault_le_half`、`main_invalid_fault_le_third` 等证明上限与取整边界；`third_le_half`、`cap_monotone` 证明分支间关系。算例：不能清偿部分 10,000 分，双方均有过错时上限 5,000 分；主合同无效且担保人有过错时上限 3,333 分。

**适用边界**：本模型只计算第十七条适用条件已经依法确认后的责任上限。债务人订立主合同的行为构成犯罪时，2026 年 9 月 22 日起施行的《最高人民法院关于审理涉及刑事犯罪的民事纠纷案件若干问题的规定》（法释〔2026〕19号）第二十一条对担保合同撤销、过错认定与责任减轻另有规定，第二十四条处理新旧解释冲突；此类案件应先依该规定确定担保合同效力、过错与责任范围，再进入本模型。过错、因果关系、部分不能清偿、反担保、追偿及其他法律后果均由外部认定。

向下取整仅表示以整分计的最大允许金额。

---

## 知识产权惩罚性赔偿的基数、倍数与上限（`CnLaw/Semantics/CivilCommercial/IntellectualProperty/PunitiveDamages.lean`，第三阶段 v0.3 增量）

本专题对法释〔2026〕7号第5、8、11、12、13条作正面核验，不新增 `SEMANTIC_FAULTS`。第8条以实际损失、违法所得或侵权获利为基数，且不含合理开支；第12条惩罚性赔偿总额最高为基数的五倍，合理开支在该总额之外；第11条倍数可在法定区间内确定且可以不是整数；第5条仅排除侵犯商业秘密以外的其他不正当竞争行为，法律另有规定的除外；第13条已执行完毕的罚款或罚金在确定倍数时应予考虑。

31 条公开定理见模块并登记于 `CnLaw/AxiomAudit.lean`。模型以“十分之一倍”的整数表示倍数（50 表示 5.0 倍），以“十分之一分”表示中间量，避免浮点；十分之一倍只是证明表示选择，法律允许 1.25 等非十分之一倍，模型不表示该粒度。

**法源版本**：2025年修订《反不正当竞争法》自2025年10月15日施行，商业秘密惩罚性赔偿依据移至第22条第3款（原第17条）；旧第17条现为调查配合义务。本模块以第22条第3款作为现行外部法定区间来源。故意、情节严重的认定、三种基数的证据、罚款/罚金折抵幅度、合理开支范围及“法律另有规定”的具体情形均由外部认定。

只核可直接确定的三类基数。许可费参照、法定赔偿额排除及特别规定另查。第 13 条限同一行为且已执行完毕。本模块校验给定倍数，5.1 倍返回 none，相邻 IpPunitiveDamages 模块处理候选倍数的封顶。

---

## 生态环境惩罚性赔偿：基数、二倍上限与责任顺位（`CnLaw/Semantics/CivilCommercial/Tort/EcologicalPunitiveDamages.lean`，第三阶段 v0.3 增量）

本专题对经法释〔2026〕16号修正的解释第8、9、10、11条作补充正面核验，不新增 `SEMANTIC_FAULTS`。第8条基数为人身损害与财产损失之和；第9条以二倍为默认上限；第9条第2款明确已受行政罚款或刑事罚金不免除惩罚性赔偿，但可作为综合考量因素；第10条规定民事责任（先惩罚性赔偿以外的民事责任、后惩罚性赔偿）优先于公法责任；第11条规定特殊基数，法院参照第9条时才核对一般二倍上限。

本批新增的 35 条公开定理见模块并登记于 `CnLaw/AxiomAudit.lean`。**责任顺位**：第10条未规定行政罚款与刑事罚金之间的顺位，模型只输出二者合计的公法责任受偿总额，不拆分罚款与罚金各自受偿额；若需要分别数额，必须由外部提供经核实的分配依据，模型不作推定。`allocateArt10_totalFen`、`allocateArt10_no_overpayment`、`allocateArt10_punitive_before_public`、`allocateArt10_public_order_irrelevant` 等证明分配守恒、不超额与顺位边界。

**适用边界**：责任是否成立、基数证据、故意与情节严重、罚款/罚金折抵幅度、公法责任内部分配、执行程序及破产分配均由外部认定；模型只验证已确定数额之间的分配结构。

---

## 公司法第54条多名债权人对多名未届期股东的受偿顺序

语料依据：`corpus/company_law.md`（第 54 条），模型见 `CnLaw/Semantics/CivilCommercial/Company/CompanyAcceleratedCapital.lean`。本专题为现行规则在一种读法下的计算核验（29 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 54 条：公司不能清偿到期债务已经认定时，各债权人按主张先后就各股东剩余的未届期认缴额受偿；未经认定时不给出数额 | `claimRound`, `accelerate`, `art54Recoveries` | `claimRound_total`, `accelerate_total`, `art54Recoveries_iff`, `art54Recoveries_not_unable` |
| 每名债权人的受偿额不超过其到期债权额；各债权人受偿总额等于债权总额与可主张数额总和两者中的较小值 | `claimRound`, `accelerate` | `claimRound_le_need`, `claimRound_meets_need`, `accelerate_le_claim`, `accelerate_total` |
| 每名股东以其未届期认缴额为限：已缴纳数额与剩余可主张数额之和恒等于认缴额，缴纳数额不超过认缴额 | `Holder`, `initHolders` | `claimRound_keeps_books`, `accelerate_keeps_books`, `art54Recoveries_paid_within_cap`, `accelerate_caps` |
| 各股东缴纳的合计等于各债权人受偿的合计；可主张数额用尽后，债权人不再受偿、股东不再缴纳 | `paidSum`, `remainingSum` | `accelerate_paid_sum`, `art54Recoveries_paid_equals_recovered`, `accelerate_exhausted` |
| 先主张者优先，以及验收算例 | `art54Outcome` | `priority_follows_claim_order`, `acceptance`, `acceptance_partial` |

**建模边界：**金额为以分计的整数。“公司不能清偿到期债务”由个案认定，模型只接收该事实是否已经认定，不处理认定时点及其与终结本次执行程序裁定的关系。股东直接向债权人清偿、各股东各自以未届期认缴额为限且互不连带、先主张者优先，这三项读法在条文中没有明文，属于有待解释填补的问题；本模块只实现这一种读法。“先向公司缴纳”“按债权额比例受偿”两种对照读法、单一债权人受偿时在各股东之间的分摊数额、未届期股权转让后的责任衔接、2024 年 7 月 1 日之前法律事实的时间效力，均不在本模块建模。

仅计算给定顺序下的结果，第三人的顺序假设待复核。

---

## 破产抵销

第 40 条第（二）、（三）项分别输入负债、取债时的知情、法定原因和原因日期。任一路已查明禁抵即阻断该普通路径。以第 10 日受理为例，第 9 日收件不能产生该程序的生效日，第 10 日收件须查明当日先后，第 11 日由管理人合法收件且审查无异议则生效于第 11 日。已提出异议并核实未起诉、异议或起诉记录待查，以及经审查无异议各自留有记录。第 43、46 条只评价已查明的异议事由，生效裁判另行输入。经核实的异议末日按适用截止时刻判断，恰在截止仍属期内。时刻未知，或逾期后正当理由待查，保留未决。[解释（二）第 41–46 条](../corpus/bankruptcy_interp2.md) · [《民法典》第 203 条](../corpus/civil_code_general.md)

第 45 条优先受偿特例另核。已有生效裁判时，异议记录缺失不影响裁判输入。

---

## 《民法典》第651条安全供电与致损因果（`CnLaw/Semantics/CivilCommercial/Contracts/SafePowerSupply.lean`）

关联 [#1557](https://github.com/lean-cn-law/lean-cn-law/issues/1557)。法源为 [广东省通信管理局公布的《民法典》全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html) 第651条，2020年5月28日通过、2021年1月1日起施行；2026年12月12日与 `corpus/civil_code_contracts.md` 第707行逐字核对一致。语料 SHA-256：`364c933616570b699df229b796c8f6aa85d89587c9963d4c97fba6b80aa97363`。

> 第六百五十一条 供电人应当按照国家规定的供电质量标准和约定安全供电。供电人未按照国家规定的供电质量标准和约定安全供电，造成用电人损失的，应当承担赔偿责任。

本专题为现行规则核验，30条公开定理全部登记公理审计；不新增 `SEMANTIC_FAULTS` 或修法建议。

| 法条层次或建模边界 | 可执行符号 | 定理映射 |
|---|---|---|
| 国家质量要求与有效约定同时适用；合规、违反、缺证、冲突四态 | `QualityFinding`, `combineQuality` | `quality_compliant_iff`, `quality_violated_iff`, `quality_conflict_iff`, `quality_missing_iff` |
| 无额外约定仍须遵守国家要求；一侧明确违反不被另一侧合规或缺证覆盖 | `AgreementFinding`, `agreementQuality`, `combineQuality` | `no_agreement_preserves_national`, `quality_symmetric`, `established_breach_survives_other_missing`, `independent_requirements_cases` |
| 安全供电义务履行与损害后果分层 | `supplyStatus` | `supply_status_independent_of_damage` |
| 违反、致损因果与已核定正额损失构成责任成立及金额提取的充要条件 | `evalLiability`, `evaluate`, `assessedLossFen` | `assessed_duty_iff`, `evaluate_assessed_duty_iff`, `assessed_loss_projection_iff` |
| 任意正整数分值下仅切换因果；无因果、因果缺证、违反事实缺证分别处理 | `CausationFinding`, `evalLiability` | `causation_switch_all_positive`, `unrelated_not_triggered`, `missing_causation_pending`, `missing_quality_pending` |
| 责任成立后金额仍可能缺证或待裁量，保留不同状态，不填零 | `LossFinding`, `LiabilityOutcome` | `unresolved_loss_preserved`, `missing_loss_duty_iff`, `awaiting_assessment_duty_iff`, `unresolved_amount_not_defaulted`, `evidence_assessment_and_zero_distinct` |
| 明示冲突、合规却称违反致损、零金钱损失却称造成该损失；已知零损失未肯定致损 | `evalLiability` | `explicit_conflict_preserved`, `compliant_causal_claim_conflicts`, `zero_causal_loss_conflicts`, `zero_loss_not_triggered` |
| 固定800元验收与正常、异常边界；四类结论和每一正整数金额均有见证 | `fixedLossCase`, `evaluate` | `fixed_800_causation_cases`, `quality_acceptance_cases`, `zero_one_and_unresolved_cases`, `all_outcomes_inhabited`, `every_positive_amount_inhabited` |

**外部核定与输出含义。** 国家供电质量标准的适用版本、技术阈值及测量事实、合同约定的效力与范围、违反及因果认定均由外部输入。`noAdditionalTerms` 表示已核实没有额外适用约定，与约定缺证不同。任何明示冲突优先复核；无冲突时，明确不成立的要件足以得出本条不触发，即使另一要件缺证，原始输入和供电履行状态仍保留。`linked` 表示违反行为已被认定造成了本次金钱损失，所以金额未决不妨碍责任成立。零金额与肯定造成该项金钱损失同时输入时，属于本模型事实不一致，不评价其他非金钱损害。

**金额和范围。** 金额采用 `Nat` 整数分。`compensationDuty (.assessed 80000)` 表示本条责任已成立且本次损失已核定为800元，**不等于法院最终判赔800元或已经支付**；损失仅部分归因时，应输入经外部核定的相应损失部分。`assessedLossFen` 仅提取该核定损失；`none` 不是零元，须连同责任状态读取。第584条可预见性、第591条减损、第592条过失相抵、其他抗辩和实际履行另行处理。本专题排除第652、653条中断通知、抢修（#1386）。`notTriggered` 仅为第651条局部否定结论，不是全面免责；本模型不作立法缺陷认定。

---

## 民法典保管合同（`CnLaw/Semantics/CivilCommercial/Contracts/Safekeeping.lean`）

[《中华人民共和国民法典》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020年5月28日通过，2021年1月1日起施行），对照 `corpus/civil_code_contracts.md`。以有效保管合同为前提，排除第893条未告知致损等独立事由。

| 条文 | 输入与结论 | 证明 |
|---|---|---|
| 第889条两款、第510条 | `feeFen` 以分计。没有约定或约定不明时，先看补充协议，不能达成再按相关条款或交易习惯确定。用零表示明确无偿，三步穷尽仍不能确定才视为无偿。未核实的资料不能当作穷尽。 | `agreed_priority`、`supplement_priority`、`terms_or_default`、`gratuitous_iff` |
| 第897条 | `liability` 限保管期内因保管不善造成毁损或灭失，缺一则不作判断。无偿且保管人对无故意、无重大过失两项均举证成功才免责。固定事故和举证结果，从法定无偿改为任意正额约定，恰在上述范围内且两项均证明时改变责任。 | `outside_iff`、`exempt_iff`、`liable_iff`、`fee_switch_iff` |
| 第898条 | 货币、有价证券或其他贵重物品应由寄存人声明，保管人验收或者封存。`assess` 仅在应赔且贵重物品未声明时标记可按一般物品赔偿，声明不改变第897条的责任判断。验收、封存履行情况与估价另行认定。 | `item_independent`、`ordinary_option_iff`、`ordinary_negligence_example` |

---

## 《民法典》第627条买卖价款支付地点（`CnLaw/Semantics/CivilCommercial/Contracts/SalePaymentPlace.lean`）

法源为2021年1月1日起施行的《民法典》第627条及其援引的第510条；[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)与 `corpus/civil_code_contracts.md` 第635、209行于2026年12月12日逐字核对一致。对应 [#1556](https://github.com/lean-cn-law/lean-cn-law/issues/1556)，仅作现行规则核验，不新增缺陷或修法建议。

| 条文及核验目的 | 输入与结果 | 公开定理 |
|---|---|---|
| 第627条第一句：明确有效的现行付款地点约定优先 | `Agreement.specified` → `Result.determined .agreement` | `agreed_place_overrides` |
| 约定事实缺证、冲突或待认定时不能视为没有约定 | `Evidence.unresolved` 保留实际阶段与原因 | `agreement_unresolved_blocks` |
| 第510条补充协议，或不能达成补充协议后依相关条款／交易习惯确定 | `Article510.fixed` 保留 `Article510Basis` | `article510_place_overrides`, `article510_unresolved_blocks` |
| 第627条法定补充仅在前两级已核实仍不能确定时进入 | `statutoryReady`；付款条件未决不能当作普通付款 | `statutory_result_iff`, `condition_unresolved_blocks` |
| 普通付款取出卖人营业地；交货／交单付款取对应交付地 | `PaymentCondition`, `selectedPlace`, `conditionBasis` | `selected_place_determines`, `statutory_bases_distinct` |
| 对应地点未决不得回退营业地或挪用另一交付地 | 保留 `conditionStage` 与 `ReviewReason` | `selected_place_unresolved`, `goods_missing_never_falls_back`, `documents_missing_never_fall_back` |
| 缺证、事实冲突、待人工认定各自保留，均不是确定地点 | `missingEvidence`, `factConflict`, `assessmentRequired` | `unresolved_is_not_determined`, `unresolved_reason_injective` |
| 任意地点的优先路径、两类510条依据、三条后备路线、六阶段乘三原因都有可构造见证 | `Place := Nat`，编号0也是有效地点；未知由证据类型表达 | `agreed_route_nonempty`, `article510_routes_nonempty`, `statutory_routes_nonempty`, `unresolved_routes_nonempty` |
| 甲地／乙地／营业地／交货地／交单地与异常分支的18项可执行验收 | `acceptanceCases`, `demo`；主审计程序实际运行并在不符时失败 | `acceptance_cases_correct` |

**事实与法律判断边界：**输入是经外部核实、适用本版本的有效买卖合同事实，地点编号由调用者归一。明确约定已包含效力、变更及先后关系判断；下级候选地点不同不当然构成冲突。`Article510.exhausted`须包含对补充协议、相关条款和交易习惯的完整核实，不能由未调查或仅未达成补充协议推出。`relatedTermsOrUsage`以不能达成补充协议为前提；模型保留综合认定，不自动解释合同或认定习惯。交单仅指交付提取标的物单证。交货与交单同时作为条件且对应地点尚待判断时，条件输入为 `assessmentRequired`；模型不强行择一。

**范围：**只选择支付地点，不判断交付已完成、付款时间、数额、付款行为、债务消灭、违约责任或诉讼管辖。本条没有金额计算，地点编号不是金额。18条公开定理由 `scripts/verify.py` 的原生声明清单动态发现并逐项进行内核公理审计；依最新专题流程，`CnLaw/AxiomAudit.lean` 在合入后统一生成。本模型与第561条抵充、其他买卖合同模型分工。

---

### 《民法典》第 628 条：买卖价款支付时点与实际收取（#1577）

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)与[合同编语料](../corpus/civil_code_contracts.md#L637)逐字核对，适用 2021 年 1 月 1 日起施行的文本（第 1260 条）。第 628 条原文：

> 买受人应当按照约定的时间支付价款。对支付时间没有约定或者约定不明确，依据本法第五百一十条的规定仍不能确定的，买受人应当在收到标的物或者提取标的物单证的同时支付。

模型为 [`SalePaymentTime.lean`](../CnLaw/Semantics/CivilCommercial/Contracts/SalePaymentTime.lean)，命名空间 `CnLaw.Semantics.SalePaymentTime`。仅处理已确认适用本条的一笔价款的付款时点；`Nat` 表示在同一尺度精确排序的时点，19、20、21 不是法定天数，不合并同日内的不同时刻。

`Evidence (Option Nat)` 区分已核定时间 `known (some t)`、已核查仍不能确定 `known none`、缺证 `missing`、材料冲突 `conflict`、待外部裁量或定性 `needsAssessment`。约定层的 `known none` 表示已查明没有约定或约定不明确；第 510 条层的 `known none` 须以[第 510 条](../corpus/civil_code_contracts.md#L209)规定的补充协议，以及不能达成补充协议后的相关条款或交易习惯均已核查为前提。未查证不得填作 `known none`。

| 法定要求或核验边界 | 可执行接口 | 全称证明与非空见证 |
|---|---|---|
| 约定优先；约定已确定时下位事实不改变付款时点 | `resolveTime`, `atTime` | `art628_agreement_priority` |
| 约定不能确定时采用第 510 条已经核定的时间 | `resolveTime` | `art628_article510_priority` |
| 仅在两层均已核查仍不能确定时进入实际收取路径 | `Decision.stage` | `art628_default_requires_both_checks` |
| 高位层缺证、冲突或待评价不得擅自回退 | `Evidence`, `Status` | `art628_agreement_unresolved_stops`, `art628_article510_unresolved_stops` |
| 收到标的物或提取标的物单证任一路径足够 | `receiptStatus`, `eitherReceipt` | `receiptStatus_reached_iff`, `eitherReceipt_reached_iff`, `art628_either_actual_receipt_suffices` |
| 已核实未收取、缺证、冲突及待评价分别报告 | `defaultReceipt` | `eitherReceipt_notReached_iff`, `eitherReceipt_unresolved_states`, `art628_receipt_absence_and_unresolved` |
| 发出信息不替代实际收取 | `goodsDispatched`, `documentsDispatched` | `art628_dispatch_is_not_receipt` |
| 全部已达时点路径的充要条件；等号与其后均已达时点 | `resolveTime` | `art628_reached_iff`, `atTime_reached_iff`, `atTime_notReached_iff`, `art628_exact_boundary`, `art628_reached_persists` |
| 整数分金额原样保留；未知金额不归零 | `assess`, `Assessment.priceFen` | `art628_price_evidence_preserved`, `art628_price_does_not_determine_time`, `art628_zero_one_and_unknown_price` |
| 约定、510 及默认路径均有任意时点与金额的可满足实例 | `receivedGoods` | `art628_nonempty_default`, `art628_nonempty_priority_paths` |

收取记录中的 `known none` 指已核实截至评估时点该途径尚未收取。`known (some t)` 为实际收取时间，可回看早于 t 的时点。任一已确认途径在评估时点前或同时发生即可支持“已达时点”；另一途径未决不否定这项充分证据。如果没有充分收取证据，报告顺序为冲突、待评价、缺证，只有两途径都已核实尚未收取才报告未到达。冲突是输入材料状态，不是立法矛盾。

#### 验收算例与边界

固定价格 800.00 元（80,000 分），由 `art628_acceptance_priority_and_receipt`、`art628_acceptance_unresolved` 核对：

| 输入与评估时点 | 输出 |
|---|---|
| 两层已核查仍不能确定；货物在 20 实际收到；分别在 19 / 20 / 21 评估 | 未到达 / 已到达 / 已到达 |
| 约定 30、第 510 条候选 25、货物在 20 收到；在 20 评估 | 按约定仍未到达 |
| 约定 30，货物在 40 才收到；在 30 评估 | 按约定已到达 |
| 无明确约定、第 510 条核定 25；在 20 / 25 评估 | 按第 510 条未到达 / 已到达 |
| 货物尚未收到，提取标的物单证在 20 实际收到；在 20 评估 | 默认路径已到达 |
| 两途径仅有发出信息，收取均缺证 | 缺证，不认定已到达或未到达 |
| 两途径均已核实尚未收取，即便已经发出 | 默认路径未到达 |
| 货物在 20 收到而单证缺证；在 19 / 20 评估 | 缺证 / 已到达 |
| 约定是否明确或第 510 条结果缺证，即便已收货 | 在相应高位层保留缺证 |
| 必要的约定或收取材料冲突 / 需外部评价 | 事实冲突 / 待评价 |
| 时点已到达但金额缺证 | 时点已到达、金额仍缺证 |

约定效力、收取主体和法律性质、单证是否确属提取标的物单证、争议证据采信与交易习惯均是外部输入。`needsAssessment` 保留需要裁量或定性的事实，不把它认定为规范空白。金额零分、一分、缺证、冲突和待评价均有全称规格；模型不计算应付余额，也不据“已达时点”认定已经支付或违约。第 627 条付款地点、分期给付、履行抗辩、风险转移和利息不在本认领范围。现行规则核验不新增缺陷登记或修法建议。

---

## 保证金账户的优先受偿与余额浮动

[《最高人民法院关于适用〈中华人民共和国民法典〉有关担保制度的解释》](https://www.court.gov.cn/zixun/xiangqing/282721.html)（法释〔2020〕28号，2021 年 1 月 1 日起施行）第七十条对应 `corpus/civil_code_security_interp.md` 和 `CnLaw.Semantics.SecurityDeposit`。`sources_exist` 核对三款位置。假定债权人已主张就账户内款项优先受偿。事实不全时传入 `none`，由 `assess` 返回待核。

- 第一款要求担保债务履行的目的。债务人或第三人设立专门保证金账户，须由债权人实际控制。另一条路径是将自己的资金存入债权人设立的保证金账户，模型不再另加控制条件（`supported_iff`）。仅以款项浮动否认优先权的异议，在符合条件且债权人实际控制时不获支持。未命中该判断不代表异议成立（`fluctuation_iff`）。
- 第二款对银行账户下设立的保证金分户参照适用，计算只取该分户余额（`subaccount_same`）。
- 第三款排除非担保用途或不合前两款的情形，保留依法或依约另行主张权利的空间（`denied_iff`）。

设户、入款、用途和控制事实固定时，各期的第七十条条件匹配结果不变（`every_period`）。此处的 `supported` 不判断债务清偿后权利是否存续。以分为单位，余额与担保范围内未偿额的较小值是模型的单期上限。任一为零，上限即为零。未偿额固定时，上限下降当且仅当新余额低于原余额且低于未偿额（`within_cap_iff`、`cap_drop_iff`）。这是算术约束，条文未给出分配公式。各期上限不能累加，模型不裁定实付额、竞合顺位或控制事实。

---

## 个人独资企业解散后的申报路径与清偿顺位

[《中华人民共和国个人独资企业法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_519614134f3c4afa9d7cd373b5491fdb.html)（1999 年 8 月 30 日通过，2000 年 1 月 1 日施行）第 27、29、31 条，对应全国层 `CivilCommercial.S014` 的 `i_35`、`i_36`、`i_38`、`i_40`。见 `CnLaw/Semantics/CivilCommercial/SoleProprietorship/Liquidation.lean`。前提为企业适用本法且已经解散，程序类型由外部核实。

### 第 27 条与民商法初筛第 48 项（`49423889989a`）

- 投资人自行清算时，清算前十五日内书面通知、无法通知则公告的履行情况须另核。`filing` 只比较向投资人申报的通常期间。收到通知的，自接到通知起计 30 日。确认未收到通知且有有效公告的，自公告起计 60 日。事件日记 0，不计算节假日、末日顺延或当日申报效力。`not_past_iff`、`after_iff`、`windows_differ_iff` 证明从各自起点计相同日序，两种判断仅在第 31 至 60 日不同。超过日数不自动消灭债权。
- 对照[《企业注销指引（2025 年修订）》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/djzcj/art/2025/art_1b0f53c66d4c4daf893f7220a394ac7b.html)（六部门 2025 年第 52 号公告）第三部分第（一）项第 4 点、第（二）项和第（三）项第 2 点第（3）目。指引列出两种清算主体，提及其他经营主体清算组（人）的地位参照公司清算组，同时在投资人自行清算场景重述申报规则。这里保留法院指定清算人的收件人、通知和期间问题供进一步核查。不能由此推断清算人无权通知或收件。
- `no_inferred_recipient` 分开处理三种情形。投资人自行清算但起算依据未明时先查送达。债权人申请法院指定清算人时先核裁定及适用规则。实际参照破产清算时另核其申报程序。模型不对初筛线索作缺陷定性。

### 第 29、31 条与参照破产清算的边界

- `allocate` 以普通清算中可按第 29 条分配的企业净财产、已核实且仍应清偿的各组债务为输入，均为整数分。所欠职工工资和社会保险费用合列第一组，税款第二组，其他债务第三组。`priority_totals`、`no_overpayment`、`lower_tier_iff` 保证前序未足额时后序不得分配，且各组不超付。`conservation` 核对财产余额和第 31 条应由投资人以个人其他财产清偿的缺口。`successive_payments` 证明固定债务下，用追加财产继续清偿余债，与两笔财产合并清偿的各组总额、剩余财产和未偿额一致。例如三组债务 50、20、30 分，财产 71 分时分别清偿 50、20、1 分，缺口 29 分。
- [最高人民法院法释〔2012〕16 号批复](https://www.court.gov.cn/fabu/xiangqing/4733.html)（2012 年 12 月 18 日施行）第一段。不能清偿到期债务，并且资产不足以清偿全部债务或明显缺乏清偿能力时，可以参照破产清算程序（`referral_iff`）。该条件不自动选择程序。法院指定清算人仍走普通清算时与自行清算适用同一三顺位，实际参照破产清算则 `allocate` 返回 `none`（`ordinary_routes_agree`、`allocate_none_iff`）。
- 批复第二段。参照破产程序清算并经法院裁定终结后，`afterClosure` 对单笔债权计算仍可向投资人主张的未偿额。程序不符、未确认终结或已付超出债权额时拒算，足额受偿则为 0（`closure_none_iff`、`closure_amount_iff`）。

不判定第 18 条家庭共有财产范围、第 28 条责任消灭、特殊优先权、同组内分配、破产分配方案或实际可执行金额。

---

## 继父母子女关系解除与生活费请求（`CnLaw/Semantics/CivilCommercial/Family/Stepfamily.lean`）

[最高法婚姻家庭编解释（二）](https://www.court.gov.cn/zixun/xiangqing/452771.html)第十八、十九条，依第二十三条自 2025 年 2 月 1 日起施行。`sources_exist` 核对库内三处条款位置。以下仅核验现行规则。

第十八条要求以共同生活时间长短为基础，综合考虑生活照料、家庭教育职责、抚养费承担等因素。两款共用同一对当事人的抚养教育事实认定 `raised`，不设年限门槛。布尔输入均表示已查明的事实。

- **第十九条第一款**　生父与继母或生母与继父离婚后，当事人主张不再适用民法典关于父母子女关系的规定。曾受抚养教育且无例外时，法院应予支持（`mustSupport_iff`）。依法成立收养关系、继子女仍与继父母共同生活，任一项即阻断该路径（`either_exception_blocks`）。
- **第十九条第二款**　模型将关系是否已解除作为独立事实输入（`support_before_termination`）。继父或继母既缺乏劳动能力又缺乏生活来源，向曾受其抚养教育的成年继子女请求生活费，且无曾虐待、遗弃继子女等除外情形时，`forDiscretion` 将抚养教育情况、负担能力等材料原样交给法院裁量（`discretion_iff`、`no_discretion_iff`）。`none` 仅排除本款支持路径。

例如，离婚后无收养且已分开生活，符合第一款的主张应获支持。关系解除后，上述双缺的继父在其余条件具备时可进入裁量。仅将既往虐待改为属实，结果即变为 `none`（`abuse_boundary`）。模型不判定给付与否或金额。

---

## 民法典第 923 条转委托的两项效果

[条文与适用边界](topics/civil-commercial/submandate.md) · [Lean 模型](../CnLaw/Semantics/CivilCommercial/Contracts/Submandate.lean)

| 第九百二十三条 | `Submandate.evaluate` 的输出 | 全称定理 |
|---|---|---|
| 第三句 | 委托人可直接指示第三人，受托人仅就选任及其对第三人的指示负责 | `direct_iff`、`limited_iff`、`ratification_eq_consent` |
| 第四句前段及追认后的变化 | 对第三人行为负责，获追认后进入第三句 | `thirdPartyActs_iff`、`ratification_transition_iff` |
| 第四句但书 | 排除前段一般归责，未据此推出直接指示权 | `excluded_iff`、`emergency_without_approval` |

---

## 破产中他人财产毁损、灭失后的代偿取回与损失分流

[《企业破产法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html)（2007 年 6 月 1 日施行）第 38 条、第 42 条第 5 项与[最高法破产法规定（二）](https://www.court.gov.cn/fabu/xiangqing/282631.html)（法释〔2013〕22 号，2020 年修正，修正文本自 2021 年 1 月 1 日起施行）第 32 条。见 [SubstituteRecovery.lean](../CnLaw/Semantics/CivilCommercial/Bankruptcy/SubstituteRecovery.lean) 的 `sources` 和 `allocate`。

| 条款 | 核验内容 | 定理 |
|---|---|---|
| 第 38 条与规定第 32 条第 1 款 | 未交付给债务人的保险金、赔偿金、代偿物均可主张取回。已交付的三类中，仅能区分的代偿物走这一分支 | `reclaimable_iff`、`delivery_boundary` |
| 第 42 条第 5 项与规定第 32 条第 2、3 款 | 只扣可取回部分。受理前毁损、灭失所形成的损失债权按普通破产债权处理。发生在受理后，损害由管理人或相关人员执行职务所致且依法核定的赔偿债务与未弥补余额等额，才将该余额列为共益债务。其余余额待核 | `components`、`no_proceeds`、`conserved` |
| 金额边界 | 未获补偿须记零。一项已核定补偿须为正且不超过正损失。超出模型范围返回 `none`。足额取回后余额为零，差一分即保留一分 | `invalid_iff`、`full_recovery`、`last_fen` |

第 32 条第 3 款不足额处原文为“赔偿物”。模型联读第 1、2 款的“赔偿金”，假定赔偿金的不足部分同样分流。适用前提为已受理破产申请，债务人占有他人财产，权利人已依法提出取回主张且无其他特别限制。交付、可区分性、估值与损失额由外部核定。受理前分支以未弥补余额已依法形成等额损失债权为前提，模型不判断赔偿责任是否成立。时点不明、受理后职务因果关系未证实或不成立的余额均保留待核。未计算实际受偿或第 33 条补充赔偿责任。

受理后须分开输入职务致损的认定结果和已核定的赔偿债务。债额待定或与未弥补余额不等时，`debt_requires_review` 证明整个余额留待另核。例如损失 100 分，未获补偿，依法核定的赔偿债务仅 70 分，模型将 100 分留待另核，不自行拆分。

---

## 第719条次承租人代付

[《中华人民共和国民法典》第719条第1、2款](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_20cf1a2e1b854924b5caa744c8045d1f.html)（2020年5月28日通过，2021年1月1日起施行）规定，承租人拖欠租金且转租合同对出租人有法律约束力时，次承租人可以代付。按第717条默认规则，`bindingAt` 复用 `subletTerm` 逐期判断。剩余租期八个月、转租十二个月时，第八个月仍须核实其他约束力要件，第九个月已属排除部分。另有约定时须另行审查，约束力未明时暂不计算。

[模型](../CnLaw/Semantics/CivilCommercial/Contracts/SubtenantPayment.lean)以分为单位，输入代付前已核定的欠租和违约金，只计算归属于这两项且不超过合计额的代付，零代付作为计算起点。充抵和追偿均由次承租人选择行使。次承租人应向承租人付租金6000元，向出租人代付欠租6000元及违约金500元时，可充抵6000元，向承租人追偿500元。足额行使充抵权时，两部分之和等于代付额（`conservation`）。固定欠租、违约金和应付租金，代付越多，可追偿额不会减少（`recourse_monotone`）。本项仅核验该条规则，不判断其他救济。

---

## 继承权与受遗赠权丧失

### 法源与模块

- [《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)第1125条三款，2020年5月28日通过，2021年1月1日施行。
- [《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》](https://www.court.gov.cn/zixun/xiangqing/282091.html)第5至9条，法释〔2020〕23号。
- [《最高人民法院关于适用〈中华人民共和国民法典〉时间效力的若干规定》](https://www.court.gov.cn/zixun/xiangqing/282051.html)第13条，法释〔2020〕15号。
- 仓库语料：[civil_code_succession.md](../corpus/civil_code_succession.md#L31-L45)。
- 生成锚点：`CnLaw.Generated.CivilCodeSuccession.sec_1125`。
- 语义模块：[Disqualification.lean](../CnLaw/Semantics/CivilCommercial/Succession/Disqualification.lean)。
- 定理命名空间：`CnLaw.Semantics.Succession.Disqualification`。

本模块补充既有 [Basic.lean](../CnLaw/Semantics/CivilCommercial/Succession/Basic.lean) 中 `retainsRight` 的单事由、合并布尔模型，不替换既有继承分配引擎。

### 事实前提与规则

现行规则适用及主体身份已经外部确定。分别判断继承权和受遗赠权，不由本模块认定主体资格。

| 输入 | 对应法定事由 |
|---|---|
| `intentionalKilling` | 第一款第一项：故意杀害被继承人 |
| `estateRivalKilling` | 第一款第二项：为争夺遗产而杀害其他继承人 |
| `abandonmentOrSevereAbuse` | 第一款第三项：遗弃被继承人，或者严重虐待被继承人；严重程度要求针对虐待 |
| `seriousWillTampering` | 第一款第四项：伪造、篡改、隐匿或者销毁遗嘱，情节严重 |
| `seriousWillInterference` | 第一款第五项：以欺诈、胁迫迫使或者妨碍被继承人设立、变更或者撤回遗嘱，情节严重 |

各输入表示完整法定事由是否成立，而非仅表示某种原始行为发生。

第三至五项各自具有三个独立例外事实：确有悔改表现、被继承人表示宽恕、被继承人事后在遗嘱中将行为人列为继承人。例外要求悔改与后两者之一同时成立。

同一宽恕表示可以经外部核实覆盖多项行为，但不得自动推定覆盖其他事由。同一项涉及多次行为时，本项例外事实须覆盖相关行为；不细分单次行为。

受遗赠人不适用第二款例外。第一、二项对两种主体均无宽恕例外。

`Fact.yes`、`Fact.no`、`Fact.unknown` 分别表示已确认存在、已确认不存在和待核。相互矛盾且尚未解决的证据也应输入待核。

`loss1125` 返回：

- `yes`：因本条丧失相应权利。
- `no`：不因本条丧失相应权利。
- `unknown`：依据输入尚不能确定是否丧失。

采用三值逻辑：独立充分条件已成立时，不受无关缺证阻断。行为待核但覆盖该行为的例外已经独立确认成立时，可以排除该项丧失；否则不得将待核行为直接认定为不存在。

### 司法解释与时间边界

继承编解释（一）第5条涉及继承人之间关于丧失继承权争议的法院判决确认，本模型不替代裁判。

第6条允许结合虐待持续时间、手段、后果及社会影响等判断严重程度；刑事责任是否追究不是严重虐待导致丧失继承权的必要条件。

第7条明确继承人故意杀害被继承人的既遂和未遂均应确认丧失继承权。本模型对继承人的第一项输入包含两种情形；不另行判定受遗赠人未遂情形的解释适用。

第8条涉及绝对丧失事由下的遗嘱指定与遗嘱效力。本模型仅判断丧失继承权，不输出遗嘱全部或部分无效结论。

第9条规定，第四项所列遗嘱行为侵害既缺乏劳动能力又无生活来源的继承人的利益，并造成其生活困难时，应认定情节严重。这是充分情形，不是穷尽性定义。严重程度由外部核定。

时间效力规定第13条第一款涉及民法典施行前继承人的第四、五项行为争议，适用第1125条第一、二款；第二款涉及施行前受遗赠人的第一款所列行为争议，适用第1125条第一、三款。

本模型以现行规则已经确定适用为前提，不将上述溯及规则扩大到其他情形，不另行计算时间效力。

### 定理映射

| 定理 | 前提与结论 |
|---|---|
| `exception_yes_iff` | 对任意第三至五项记录，例外确定成立，当且仅当悔改确定成立且宽恕或事后遗嘱列名至少一项确定成立。对应第二款。 |
| `exception_no_iff` | 例外确定不成立，当且仅当悔改确定不存在，或者宽恕与事后列名均确定不存在。对应第二款。 |
| `heir_ground_lost_iff` | 继承人的任一相对事由确定导致丧失，当且仅当完整行为事由成立且本项例外确定不成立。对应第一、二款。 |
| `heir_ground_clear_iff` | 继承人的任一相对事由确定不导致丧失，当且仅当行为确定不存在或本项例外确定成立。对应第一、二款。 |
| `heir_ground_pending_iff` | 继承人的任一相对事由，既不满足确定丧失条件，又不满足确定排除条件时，且仅在此时，单项结论待核。 |
| `legatee_ground_unchanged` | 对任意相对事由记录，受遗赠人的单项丧失判断等于该行为事由的事实状态，不受三个例外事实影响。对应第三款。 |
| `loss_yes_iff` | 对任意主体和事实组合，综合丧失结论确定成立，当且仅当两个绝对事由及三个经主体规则处理的相对事由中，至少一项确定导致丧失。 |
| `loss_no_iff` | 对任意主体和事实组合，确定不因本条丧失权利，当且仅当上述五项均确定不导致丧失。 |
| `loss_pending_iff` | 对任意主体和事实组合，无已确定的丧失事由且未能排除全部事由，当且仅当综合结论待核。 |
| `absolute_priority` | 第一或第二项确定成立时，无论主体身份、其他行为或例外事实如何，均确定丧失相应权利。 |
| `heir_loss_iff` | 继承人确定丧失继承权，当且仅当任一绝对事由成立，或第三至五项中至少一项行为成立且该项例外确定不成立。 |
| `legatee_loss_iff` | 受遗赠人确定丧失受遗赠权，当且仅当五项完整法定事由至少一项确定成立。对应第三款。 |

六个私有辅助定理仅证明三值析取、合取和否定的确定分支，不另行提出法律命题。

### 边界算例

- 第三、四项并存，分别通过宽恕和事后遗嘱列名满足例外，不因本条丧失继承权。
- 第三项获宽恕不能替代第四项的悔改；第四项例外不成立时仍丧失继承权。
- 另一相对事由的悔改待核时，不能因一项例外成立便推定全部排除。
- 第一或第二项成立，其他事由缺证或者例外成立均不影响丧失结论。
- 相同的已宽恕事实，继承人与受遗赠人的结论可以不同。
- 第一项或第五项行为待核时，不能直接视为行为不存在。
- 全部行为确定不存在时，无须确认无关例外。
- 悔改不可由宽恕或遗嘱列名替代；两种意思表示可以互为替代路径。
- 第五项独立成立且例外不成立，也足以导致继承权丧失。

### 模型边界

不认定证据真实性、严重程度、悔改真实性、宽恕范围、遗嘱列名的法律效力及具体时间事实。

不判定遗嘱整体或部分效力、继承权争议的程序结果、个案裁量、代位继承、遗产份额、接受或放弃继承及遗赠。

不因本条丧失权利，仅表示排除第1125条的丧失障碍，不等于已经取得遗产。

定理证明的是上述形式化规则的全称性质，不是对具体案件事实或裁判结果的证明。

---

## 转继承与受遗赠权利转移：民法典第1152条、继承编解释（一）第38条

### 法源与模块

- 《中华人民共和国民法典》第1152条，自2021年1月1日起施行。[官方全文](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250312_1958939.html)
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》第38条，法释〔2020〕23号，自2021年1月1日起施行。[最高人民法院官方原文](https://www.court.gov.cn/zixun/xiangqing/282091.html)
- 语料：`corpus/civil_code_succession.md` 第163行；`corpus/civil_code_succession_interp1.md` 第107行。
- 条文锚点：`CnLaw.Generated.CivilCodeSuccession.sec_1152`、`CnLaw.Generated.CivilCodeSuccessionInterp1.sec_38`。
- 模块：`CnLaw/Semantics/CivilCommercial/Succession/Transmission.lean`。
- 命名空间：`CnLaw.Semantics.SuccessionTransmission`。

### 规范区分

第1152条：继承开始后，继承人于遗产分割前死亡，并没有放弃继承的，其应当继承的遗产转给其继承人；遗嘱另有安排的除外。

解释（一）第38条：继承开始后，受遗赠人表示接受遗赠，并于遗产分割前死亡的，其接受遗赠的权利转移给其继承人。

二者具有共同的死亡时间窗口，但行为条件和转移对象不同。继承人的未放弃不能替代受遗赠人的积极接受；接受遗赠的权利转移不直接判定具体遗赠物所有权已经取得。

第1152条的遗嘱例外不机械移植至第38条。遗嘱对受遗赠资格、权利存续等问题的影响须另行核定。

### 事实输入与输出

| 输入 | 含义 |
|---|---|
| `OpeningDeath` | 原继承开始与中间继受人死亡的先后，或者已确认继承尚未开始、继受人仍生存。 |
| `EventOrder` | 前于、同时、后于、已确认事件但顺序未明、必要事实缺证。 |
| `DivisionEvidence` | 死亡时尚未分割、已记录死亡与分割的顺序、分割事实缺证。 |
| `WaiverEvidence` | 截至死亡时已确认未放弃、有效放弃、缺证。 |
| `Arrangement` | 已确认无适用的遗嘱另行安排、存在适用的另行安排、缺证。仅用于第1152条。 |
| `AcceptanceEvidence` | 接受表示记录及其相对继承开始、死亡的先后，或者已确认无有效接受表示、缺证。 |

继承或受遗赠资格、权利存续、表示形式及期限等法律效力要件均由外部核定。模型另行检查事件顺序，不处理未经解决的相互矛盾事实。

`same` 指已经确认同时发生，不表示仅发生在同一天。第1121条死亡顺序推定应在外部完成。

`estateToHeirs` 指中间继承人应继承的遗产转给其继承人；`acceptedLegacyRightToHeirs` 指中间受遗赠人接受遗赠的权利转移给其继承人。

`testamentaryException` 排除第1152条默认转移，不确定最终归属。`notTriggered` 仅排除相应专题规则，不否定其他法律路径。`orderUnclear` 与 `needsEvidence` 分别表示顺序未明与缺证。

合取中，已确认不满足条件优先于未决事实；无已知阻断时，缺证优先于顺序未明。遗嘱例外仅在第1152条其他条件均满足后判断。

### 定理映射

以下定理均位于上述命名空间。

| Lean 定理 | 条件与结论 | 规范依据 |
|---|---|---|
| `strictly_before_iff` | 任意事件顺序，严格在前条件成立当且仅当已确认前于。 | 两条共同时间条件 |
| `both_met_iff` | 任意两个条件，合取满足当且仅当二者均满足。 | 条件合取 |
| `both_not_met_iff` | 合取确定不满足当且仅当至少一项确定不满足。 | 条件阻断 |
| `both_comm` | 交换两个条件不改变合取结果。 | 证据合取 |
| `both_pending_priority` | 缺证与其他条件合取，除确定不满足外仍为缺证；顺序未明与其他条件合取，除确定不满足或缺证外仍为顺序未明。 | 证据边界 |
| `opening_met_iff` | 开始条件满足当且仅当原继承开始严格早于中间继受人死亡。 | 1152、解释38 |
| `division_met_iff` | 分割条件满足当且仅当死亡时尚未分割，或死亡严格早于分割。 | 1152、解释38 |
| `window_met_iff` | 共同时间窗口成立当且仅当上述开始条件与分割条件均成立。 | 1152、解释38 |
| `waiver_met_iff` | 未放弃条件成立当且仅当已确认未放弃继承。 | 1152 |
| `acceptance_met_iff` | 接受条件成立当且仅当存在接受表示记录，且继承开始早于表示、表示早于死亡。 | 解释38 |
| `heir_outcome_transfer_iff` | 其他条件全部满足且无适用的遗嘱另行安排，当且仅当输出应继承遗产转移。 | 1152 |
| `heir_outcome_exception_iff` | 其他条件全部满足且存在适用的遗嘱另行安排，当且仅当输出遗嘱例外。 | 1152 |
| `legacy_outcome_transfer_iff` | 受遗赠路径条件全部满足，当且仅当输出接受遗赠的权利转移。 | 解释38 |
| `heir_transfer_iff` | 原继承开始早于死亡、死亡时未分割或分割晚于死亡、未放弃继承、无适用遗嘱另行安排，四项均成立当且仅当输出应继承遗产转移。 | 1152 |
| `heir_exception_iff` | 前述时间窗口成立、未放弃继承且存在适用遗嘱另行安排，当且仅当输出遗嘱例外。 | 1152 |
| `legacy_transfer_iff` | 共同时间窗口成立，且有效接受表示记录位于继承开始与死亡之间，当且仅当输出接受遗赠的权利转移。 | 解释38 |
| `division_representations_equivalent` | 任意其他输入下，死亡时尚未分割与已确认死亡早于分割，对两条路径分别产生相同结果。 | 1152、解释38 |
| `heir_never_legacy` | 任意继承路径输入均不输出接受遗赠的权利转移。 | 转移对象区分 |
| `legacy_never_heir_outcome` | 任意受遗赠路径输入均不输出应继承遗产转移或第1152条遗嘱例外。 | 规范路径区分 |
| `chronology_boundaries` | 先亡、同时死亡、继承未开始、仍生存、分割早于或同时于死亡均不满足窗口；死亡早于分割及死亡时尚未分割在已确认继承先开始时均满足。 | 1152、解释38 |
| `acceptance_chronology_boundaries` | 固定有效死亡窗口，接受表示早于或同时于继承开始、同时于或晚于死亡均不触发；表示严格位于开始与死亡之间时转移。 | 解释38 |
| `evidence_boundaries` | 具体算例区分顺序未明、缺证与已知阻断；未核遗嘱安排不能默认不存在，已确认放弃或无有效接受表示可阻断相应路径。 | 证据边界 |
| `role_and_exception_boundaries` | 固定有效死亡窗口，分别验证未放弃与无有效接受、已放弃与有效接受的不同路径结果；遗嘱例外仅在继承路径其他条件满足时成立。 | 1152、解释38 |

### 范围边界

- 不重复 `Basic.lean` 的代位继承和死亡顺序推定，也不重复 `LegacyAcceptance.lean` 的接受期限计算。
- 不判断第1124条期限起算、届满、节假日顺延及接受表示效力。
- 不确定中间继受人的继承人范围、资格、继承顺序、具体份额或遗产金额。
- 不判断遗嘱效力、另行安排内容、遗赠物所有权、部分分割效果及死亡后的其他继承路径。
- 输入针对相关遗产，已经完成必要的事实一致性核对；法律事实与证据认定不由枚举模型替代。

上述定理刻画给定事实模型的规则效果及边界，不宣称证明立法瑕疵。

---

## 承租人死亡后按原合同租赁房屋的主体资格（民法典第732条）

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)与[合同编语料](../corpus/civil_code_contracts.md)第732条逐字核对，适用自2021年1月1日起施行的文本：

> 第七百三十二条 承租人在房屋租赁期限内死亡的，与其生前共同居住的人或者共同经营人可以按照原租赁合同租赁该房屋。

[模型及证明](../CnLaw/Semantics/CivilCommercial/Contracts/TenantDeath.lean) · [认领与验收 #1560](https://github.com/lean-cn-law/lean-cn-law/issues/1560)

| 条文或核验目的 | 字段、函数与结果 | 定理 |
|---|---|---|
| 房屋租赁，包括经营用途房屋 | `Facts.housing`；不是仅住宅用途 | `non_housing_refutes`、`permission_requires_statutory_facts` |
| 承租人在原房屋租赁期限内死亡 | `deathDuringTerm` 是外部核定结论；已否定、缺证、冲突分别记录 | `death_outside_term_refutes`、`unresolved_time_blocks_permission` |
| 生前共同居住或共同经营，两条独立路径 | `livedTogetherBeforeDeath`、`operatedTogetherBeforeDeath`、`eitherEvidence` | `co_resident_qualifies`、`co_operator_qualifies`、`eligibility_established_iff` |
| 仅亲属身份不能替代共同关系；非亲属也不被排除 | `kinship` 仅保留为对照信息，不进入资格或本条诊断 | `kinship_irrelevant`、`neither_relationship_refutes` |
| 两路关系均未确认时，不得生成肯定资格 | `refuted` 必须是已核定不满足，不能由没有材料推定 | `unresolved_relationships_block_permission`、`eligibility_refuted_iff` |
| 证据合取、析取的完整四态分支 | `established`、`refuted`、`missing`、`conflicting` | `either_*_iff`、`both_*_iff`（各四条） |
| 资格结果与证据状态逐一对应 | `mayLeaseOnOriginalContract`、`noEligibilityUnder732`、`needsEvidence`、`conflictingEvidence` | `permission_iff`、`no_eligibility_iff`、`needs_evidence_iff`、`conflicting_evidence_iff` |
| 缺证与冲突清单完整保留，时间与关系分列 | `missingFacts`、`conflictingFacts`；每一项对应一个具体事实字段 | `diagnostic_membership_iff`、`time_and_relationship_missing_separately`、`independent_route_retains_conflict` |
| 按原合同租赁，不改原租期、原租金等载荷 | `Terms` 是调用方已确认的原合同；肯定结果原样返回 | `original_contract_preserved`、`contract_projection_preserved` |
| 多名主体逐一核验，不产生优先顺位或唯一承租人 | `assessPeople` 保留输入展示次序，不把次序解释为法律顺位 | `people_assessed_independently`、`multiple_people_no_selection` |
| 正常、否定、缺证、冲突分支都有非空见证 | 同住人、共同经营人、仅亲属、时间缺证、时间冲突；均对任意原合同成立 | `outcome_witnesses` |

**可复现验收：**原合同示例载荷为末日第300日、租金12345分（123.45元），两个数字仅为测试数据。房屋租期内死亡时，已核定的生前共同居住人和共同经营人分别取得按原合同租赁的资格，均无须亲属身份；仅有亲属身份且两种共同关系均已否定的，没有本条资格。死亡已核定在租期外时没有本条资格；死亡与租期关系缺证、关系缺证分别列出相应字段。两种共同关系均缺证的亲属仍待补证，不能被当作“关系均已否定”。时间冲突或没有其他已确认路径的关系冲突列为事实冲突。两种关系都成立仍只生成一个原合同资格；两个人分别满足两路时各自核验，不选出赢家。

**证据路由与裁量边界：**已确认的一条独立关系路径足够，另一条缺证或冲突不额外增加法定条件，但其问题清单仍保留。已否定的必要条件可决定本条资格不成立；其他缺证或冲突仍在清单中。没有决定性肯定或否定时，冲突优先于缺证显示。这是明确公开的诊断策略，不是证据采信规则、举证责任分配或司法裁量标准。原合同的存在、适用状态、期限、死亡事实与关系事实均须外部核定；不从未经认定的日期自行推算“租期内”，也不创设统一同住年限、房东另行同意或亲属顺位。第732条本身不计算金额，示例仅用整数分携带原租金，任意载荷投影均保持不变。

**结论边界：**“可以”只建模主体资格，不证明已经选择承租或实际承租手续已经完成。多人协调、实际行使、续租、原租期届满后其他法律依据均须另查；本条否定结果也不排除其他法律依据。本专题是规则核验，不认定 `legislativeDefect`，也不把事实未明等同于 `interpretiveGap` 或把留待个案认定的事项误报为立法漏洞。

---

## 附义务的遗嘱继承和遗赠

### 法源与版本

- 《中华人民共和国民法典》第1144条第一句、第二句，
  2020年5月28日通过，2021年1月1日起施行。
  [官方文本](https://www.court.gov.cn/zixun/xiangqing/233181.html)
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》
  第29条，法释〔2020〕23号，2021年1月1日起施行。
  [官方文本](https://www.court.gov.cn/zixun/xiangqing/282091.html)
- 仓库语料：`corpus/civil_code_succession.md`、
  `corpus/civil_code_succession_interp1.md`。
- 模块：`CnLaw.Semantics.CivilCommercial.Succession.TestamentaryObligations`。
- 命名空间：`CnLaw.Semantics.Succession.TestamentaryObligations`。

### 规范投影与事实前提

第1144条第一句规定附义务遗嘱继承或遗赠中的履行义务。
第二句规定，无正当理由不履行时，经利害关系人或有关组织
请求，法院可以取消原取得人接受附义务部分遗产的权利。

解释（一）第29条另明示义务能够履行，以受益人或其他继承人
提出请求为条件，并规定取消后由提出请求的继承人或受益人
按遗嘱人的意愿履行义务、接受遗产。

每个 `CaseFacts` 对应同一原取得人、同一遗产部分及相关义务。
遗嘱效力、主体身份、附义务状态、履行情况、可履行性、
正当理由、取消请求及实际裁判均由外部核定。

`Fact` 区分确认、否定、待核、矛盾四种状态。
确定否定阻断合取，确定肯定满足析取；
其他未决情形保留矛盾或待核状态。
该组合方式是证据状态建模约定，而非诉讼证明责任规则。

`claimant p` 将请求与四种独立身份绑定于同一主体标识。
身份可以重叠，不预设某类主体当然具有另一类身份。

`mayCancel1144`、`mayCancel29` 分别投影两条规范的明示条件，
不表示法院必须取消，也不表示权利已经取消。
`actualCancellation` 使用外部裁判事实，并限定于附义务部分。
`continuation29` 同时表示按遗嘱人意愿履行义务和接受遗产
的规范承接路径，不表示已经履行或实际取得遗产。

### 定理映射

下列定理均位于上述命名空间。

| 定理 | 法源及精确结论 |
| --- | --- |
| `meet_yes_iff` | 证据合取确认当且仅当两个输入均确认。 |
| `join_yes_iff` | 证据析取确认当且仅当至少一个输入确认。 |
| `neg_yes_iff` | 证据否定确认当且仅当原输入确定否定。 |
| `meet_no_left` | 合取左项确定否定时，结果确定否定。 |
| `meet_no_right` | 合取右项确定否定时，结果确定否定。 |
| `scope_yes_iff` | 1144条、29条：适用类型确认当且仅当为遗嘱继承或遗赠。 |
| `court_yes_iff` | 实际取消裁判状态确认当且仅当输入为已取消。 |
| `duty_iff` | 1144条第一句：履行义务确认当且仅当属于适用类型且确认附有义务。 |
| `default_iff` | 1144条第二句、29条：共有不履行要件确认当且仅当存在该履行义务、确定未履行且确定无正当理由。 |
| `request1144_iff` | 1144条第二句：同一主体确已请求且具有利害关系人或有关组织身份，当且仅当该条请求要件确认。 |
| `request29_iff` | 29条：同一主体确已请求且具有受益人或其他继承人身份，当且仅当该条请求要件确认。 |
| `may_cancel1144_iff` | 1144条第二句：法院可以取消的文本要件确认，当且仅当共有不履行要件及该条请求要件均确认。 |
| `may_cancel29_iff` | 29条：法院可以取消的文本要件确认，当且仅当共有不履行要件、可履行性及该条请求要件均确认。 |
| `actual_cancellation_iff` | 本专题实际取消确认，当且仅当适用的附义务部分已被法院实际取消接受权利。 |
| `successor_path_iff` | 29条：当前请求人的承接路径确认，当且仅当实际取消及该请求人的29条取消条件均确认。 |
| `continuation_coupled` | 29条：同一请求人的按遗嘱人意愿履行与接受附义务部分遗产，两项输出均等于其承接路径状态。 |
| `code_feasibility_independent` | 单独改变可履行性输入，不改变1144条第二句的文本投影。 |
| `impossible_blocks29` | 确定义务不能履行时，29条取消条件及承接路径均否定。 |
| `justified_blocks` | 确有正当理由时，两条取消条件及29条承接路径均否定。 |
| `performed_blocks` | 确认已经履行时，两条取消条件及29条承接路径均否定。 |
| `no_request_blocks` | 当前主体确定未提出请求时，其两条取消条件及承接路径均否定。 |
| `no_cancellation_before_ruling` | 尚未裁判或法院拒绝取消时，实际取消及29条承接路径均否定。 |
| `unburdened_unaffected` | 确认未附义务时，本专题履行义务、两条取消条件、实际取消及承接路径均否定。 |
| `other_claimants_irrelevant` | 保持当前主体记录及其他案件字段不变，任意替换主体记录函数不改变当前主体的两条取消条件及承接路径。 |
| `both_transfer_kinds` | 封闭见证：遗嘱继承和遗赠均可产生履行义务；遗赠满足两条取消条件；域外类型不产生本专题义务。 |
| `permission_not_cancellation` | 两条取消条件均满足，尚未裁判时仍未实际取消且无承接路径；法院拒绝取消亦未实际取消。 |
| `actual_cancellation_enables_continuation` | 29条条件满足的见证中，实际取消后，同一请求人的履行及接受路径均确认。 |
| `feasibility_projection_difference` | 固定其余输入，义务不能履行时，1144条文本投影确认而29条投影否定。 |
| `organization_only_difference` | 仅有有关组织身份的请求人满足1144条条件，但不满足29条条件；即使实际取消，也不当然取得29条承接路径。 |
| `other_heir_projection_difference` | 独立身份输入中，仅其他继承人身份确认时，1144条投影否定、29条投影及取消后承接路径确认。 |
| `split_claimants_cannot_combine` | 一人具备相关身份但未请求，另一人请求但不具备相关身份，不能拼接满足任一请求规则或承接路径。 |
| `missing_evidence_boundaries` | 正当理由、履行、可履行性或裁判待核的指定见证保留待核；可履行性待核不改变1144条投影。 |
| `conflicting_evidence_boundaries` | 正当理由、可履行性或裁判证据矛盾的指定见证保留矛盾状态。 |
| `request_evidence_boundaries` | 在其他输入如见证所设时，请求待核、29条身份待核或身份矛盾分别保留相应状态。 |
| `actual_ruling_independent_of_permission` | 实际取消记录与正当理由确认可以同时输入；取消条件否定不抹除实际裁判记录。 |
| `attached_part_only` | 同一见证改为未附义务部分后，本专题实际取消及承接路径均否定。 |

### 文本差异与待复核边界

两条规范分别保留其明示主体范围和可履行性要件。
`feasibility_projection_difference`、
`organization_only_difference` 和
`other_heir_projection_difference` 显示同一形式输入上的
文本投影差异，不宣称两条现行规范存在实质冲突。

独立身份输入允许研究不同事实组合，不证明现实法律身份互斥。
不能履行与无正当理由的关系亦由外部法学判断核定，
不得通过预设两者关系消除文本差异。

待法学复核：有关组织请求后的具体遗产处理方式、
两条规范请求主体范围的衔接，以及可履行性在第1144条
适用中的解释关系。

法院裁量不是自动取消机制。多人满足承接条件时，
模型仅分别标记规范路径，不赋予每人全部遗产，
不决定请求竞合、承接顺序或份额。

不处理遗嘱效力认定、义务合法性及事实认定、
第1125条继承权丧失、遗赠扶养协议、遗产实际交付、
物权变动和其他未附义务部分的独立处分依据。

本专题不提出已证成的立法缺陷结论。
待复核事项关联[专题看板](https://github.com/orgs/lean-cn-law/projects/1/views/1?pane=issue&itemId=339511441)。

---

## 第三人代偿后，谁对债务人享有债权？

[《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2021 年 1 月 1 日施行）第 524 条两款与[合同编通则解释](https://www.court.gov.cn/zixun/xiangqing/419382.html)（法释〔2023〕13 号）第 30 条对应 `CnLaw.Semantics.ThirdPartyPayment`。按解释第 69 条，限民法典施行后的法律事实引起、解释施行（2023 年 12 月 5 日）后尚未终审的民事案件，排除施行前已终审后申请或决定再审的案件。时际适用与事实均须先核定。

仅取单笔到期未履行的金钱债务。法院可以认定担保财产受让人等具有合法利益（第 30 条第 1 款第 2 项为受让人例），模型要求已认定。性质、当事人约定或法律任一要求债务人亲自履行，均排除代履行路径。默认移转还要求债权人接受且债务人与第三人没有另约。

`allocate` 按分计算。实付指已受领并计入该债的金额。前提欠缺、零支付或超过欠款时返回 `none`，仅表示不在计算范围（`none_iff`）。`allocation_iff`、`partial_payment` 与 `endpoints` 核验两份债权合计等于原债权，第三人所得等于实付，部分代偿时双方份额均为正，涵盖一分和付清边界。

第 30 条第 2 款的利益保护独立于金额计算。`exercise_iff` 核验拟行使额为正、不超实付且外部认定不损害原债权人利益。通过这两项检查不确定受偿顺位。第 3 款担保人之间的担保权利另行处理。

---

## 同方式货物联运中的区段责任与运费

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)（2020 年 5 月 28 日通过，2021 年 1 月 1 日施行）[第 832、834、835 条](../corpus/civil_code_contracts.md#L1261-L1267)对应[联运模型](../CnLaw/Semantics/CivilCommercial/Contracts/ThroughFreight.lean)。限运输中已经发生的货物毁损或灭失。第 834 条要求至少两个承运人以同一方式联运。按不同主体编号，区段输入指损失所在区段的承运人。单一承运人或不属同方式联运时，入口返回范围外，第 832、835 条能否单独适用另查。

赔偿适用普通货运规则，假设相关承运人的举证结论一致。第 832 条下，承运人证明损失由不可抗力、货物本身的自然性质、合理损耗、托运人过错或收货人过错造成，且足以全部免责时，赔偿名单为空。未证明免责时，签约承运人对全程负责。定位到其他承运人的区段后，两人就同一损失连带负责。区段未明或签约人自己承运该段时，仅列签约人。赔偿额、混合原因和内部追偿另查。

第 835 条单独看不可抗力与灭失的因果事实，模型将其与承运人是否完成免责举证分列。事实须已查明。法律另有规定时转查该法。普通规则下，一笔正额运费全未收时承运人不得请求支付，全已收时托运人可请求返还。零额无款项，部分收取另查。仅毁损或其他原因灭失时，本条不判断运费归属。

---

## 商业秘密属性与侵权行为的举证责任（`CnLaw/Semantics/CivilCommercial/IntellectualProperty/TradeSecretBurdens.lean`）

[《中华人民共和国反不正当竞争法》](https://www.cnipa.gov.cn/art/2026/5/20/art_104_206437.html)第39条、第41条（2025年6月27日修订，2025年10月15日起施行）。对应全国法 `Economic.S016` 的 `s_39`、`i_67`、`i_68`。仅核验本版本适用的侵犯商业秘密民事审判程序。各证据输入表示权利人的相应举证达到门槛，未达门槛不代表事实相反。

`allocate` 复用 `RulePair`。左项要求涉嫌侵权人证明所主张的秘密不属于法定商业秘密，右项要求其证明不存在侵犯商业秘密的行为。两款都要求初步证据合理表明商业秘密被侵犯。

| 条款 | 判断与边界 | 定理 |
|---|---|---|
| 第1、2款 | 超出适用范围或缺共同初证，两项均不触发。共同门槛满足后，属性看初证是否证明已对所主张的秘密采取保密措施，行为看第二款证据。四种组合均有充要条件。 | `outside_or_missing_showing`、`allocation_iff` |
| 第2款第1至3项 | 有获取渠道或机会，且所用信息实质上相同。另两项可独立满足行为证据门槛，包括涉嫌侵权人已披露或使用、存在披露或使用风险，或有其他证据表明其侵犯该秘密。 | `access_test`、`alternative_suffices` |
| 两款并用 | 有共同初证和保密措施证据、无第二款证据时仅触发左项。再证明获取机会及所用信息实质上相同，两项并存。共同初证外仅有使用风险证据时只触发右项。 | `supplement_opportunity`、`independent` |

证据评价留给法院。[最高人民法院商业秘密民事案件规定](https://www.court.gov.cn/zixun/xiangqing/254751.html)第5、6、12、13条涉及保密措施、员工或前员工的获取渠道或机会及实质相同的认定（解释沿用旧法条号）。第14条的自行开发研制、反向工程及先以不正当手段获取后主张反向工程的限制属于实体判断。模型不判定第10条的秘密属性或侵权成立，也不作漏洞定性。

---

## 商标申请与注册的五组期限（#1278–#1282）

核对国家知识产权局公布的[2019 年修正本](https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html)（依[全国人大常委会修改决定](http://www.npc.gov.cn/zgrdw/npc/xinwen/2019-04/23/content_2086193.htm)自 2019-11-01 起施行）和[2026 年修订本](https://www.cnipa.gov.cn/art/2026/6/26/art_95_206942.html)（[主席令第 77 号](https://www.cnipa.gov.cn/art/2026/6/26/art_3685_206934.html)，2027-01-01 起施行，此前仅供对照）。S002 只对应旧本。新第 87 条第 2 款规定“本法施行前已经注册的商标继续有效。”这不足以选定在途案件的程序法。2026-12-12 核对[修法专题](https://www.cnipa.gov.cn/col/col3684/index.html)、[公告](https://www.cnipa.gov.cn/col/col74/index.html)、[通知](https://www.cnipa.gov.cn/col/col75/index.html)及[修订主要内容](https://www.cnipa.gov.cn/art/2026/7/10/art_3686_207146.html)所见材料，未核定五类跨期程序的完整衔接依据。须核实案件涵盖的事件、适用版本和配套规则，证据不足留待核实。

| 2019 → 2026 | 核验范围与 Lean 入口 |
| --- | --- |
| 25、26 → 29、30 | [TrademarkPriority](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkPriority.lean) 的 `evaluate` 分别从外国首次申请、商品展出起算六个月。前者须同一商标、相同商品和协议、共同条约或互认依据之一，后者须在中国政府主办或承认的国际展览会展出商品上首次使用。均须在中国申请时书面声明，自该申请起三个月内交证。条例第 6 条要求外文材料附中文译文，未附视为未提交；孤立迟交记录不足以认定逾期，须核最早合格提交。第 20 条要求首次申请副本经受理机关证明并注明申请日期、申请号。展会名称、商品上使用商标的证据、展出日期等另核，见 `paths_do_not_exchange_documents`。 |
| 33 → 36 | [TrademarkChallenges](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkChallenges.lean) 的 `opposition` 自初步审定公告起由三个月变为二个月。下列相对事由仅限在先权利人、利害关系人，公开事由任何人可提。条例第 24–27 条另核身份证明、证据与受理，补证期不延长异议期。 |
| 34、36 → 37、39、41 | [TrademarkRefusal](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkRefusal.lean) 的 `assessCase` 限驳回申请、不予公告。收到驳回通知起十五日申请复审，机关收到申请起九个月作决定，特殊情况需要延长且获批准可延三个月，`reviewMonths` 另核是否决定延长。旧文为商标评审委员会复审、国务院工商行政管理部门批准，新文为国务院商标管理部门复审、其负责人批准。收到复审决定通知起三十日起诉。新第 41 条的在先权益依赖、中止与恢复另核。排除旧 35、新 38 的异议不予注册。 |
| 39、40 → 43、44 | [TrademarkRenewal](../CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkRenewal.lean) 的 `initialTerm` 自核准注册起算十年，`assess` 区分期满前十二个月、可给予的六个月宽展、手续及核准。条例第 33 条另有申请书、核准证明与公告。旧文“期满未办理续展手续的”与新文“宽展期满未办理续展手续的”分列，模型只在已给宽展、届满仍确认未办时标记注销条件，不推断实际注销。 |
| 44、45 → 50、51 | `TrademarkChallenges.request` 从注册日起核相对事由五年期限，主体仍限上述两类。`late_request` 要求恶意注册及该驰名商标的旧文“所有人”或新文“持有人”身份同时确认，才排除五年限制。绝对事由另行处理。 |

`classify` 按条款位置逐项区分。旧相对事由为 13(2)、13(3)、15、16(1)、30、31、32，新为 20–22、23(1)、24。旧任何人异议事由为 4、10–12、19(4)，新为 15、16(1)、17–19、25。旧 44(1) 另列以欺骗手段或者其他不正当手段取得注册，新 19 第 2 款针对申请行为。单条事由须按列举粒度输入，款号不清待核，不代判构成要件。

[实施条例](https://www.cnipa.gov.cn/art/2014/4/29/art_525_145963.html)（国务院令第 651 号，2014-05-01 起施行）第 9、10、18 条要求区分递交、送达和收到申请文件。第 11 条列举的五类不计入期间只核审查、审理时钟。第 12 条第 1 款一般不计起日，按年月取相应日，无则月末，节假日顺至首个工作日。第 2 款有效期计入起日，取相应日前一日，无相应日取月末，不因办理顺延而延长。续展窗口按下一届起日前推十二个月、缺日取月末，宽展以原届末日为锚，属须核实的计算前提。异议及无效请求的 `calendarFor` 使用从公元元年元旦起编为 1 的公历序号和外部核定末日，法院收件、截止时刻及诉讼期间另核。五项核验均以同日事件的法定先后已核实为前提，例如中国申请与在先事件同日时须确认在先事件先发生。仅涵盖普通国内程序。条例第 45、46、49 条对指定中国的国际注册另设公告次月 1 日、国际注册或后期指定、驳回期限届满或准予注册决定生效等起点。

---

## 商标法（2019 年修正）第五十九条第三款的在先使用 (`CnLaw/Semantics/CivilCommercial/IntellectualProperty/TrademarkPriorUse.lean`)

依据[《中华人民共和国商标法》（2019 年修正）第五十九条第三款](https://www.cnipa.gov.cn/art/2019/7/30/art_95_28179.html)：

> 商标注册人申请商标注册前，他人已经在同一种商品或者类似商品上先于商标注册人使用与注册商标相同或者近似并有一定影响的商标的，注册商标专用权人无权禁止该使用人在原使用范围内继续使用该商标，但可以要求其附加适当区别标识。

[本次修改自 2019 年 11 月 1 日起施行](https://www.cnipa.gov.cn/art/2019/5/9/art_66_28400.html)。仅处理已确定适用该版本的争议。[2026 年修订本第八十七条](https://www.cnipa.gov.cn/art/2026/6/26/art_95_206942.html)规定自 2027 年 1 月 1 日起施行，另行分版。首用日不决定版本。第一、二款的正当使用另论。

### 如何读核验结果

- `effect_iff` 展开全部前提。双方首用日和申请日须已查明，使用经校验的 YYYYMMDD。甲须严格早于另两个日期，相等不能证明在先。日内先后有争议、注册人从未使用或证据不明时不运行本模型。
- 同一种或类似商品、相同或近似商标、申请前已有一定影响，均依事实认定。同一组 `Facts` 仅处理首用时间、申请日、商品与商标关系及影响认定均相同的单元，条件不同须分组核验。原范围以商品、地域等组合编号表示，须逐项认定，同一使用人继续使用同一在先商标是输入前提。`protected_iff` 和 `append_expansion` 证明其他条件成立时保留原范围内的单元，追加范围外单元不改变已有结果。空清单输出为空。
- [国家知识产权局 2021 年 5 月 21 日批复](https://www.cnipa.gov.cn/art/2021/5/25/art_3611_204521.html?xxgkhide=1)提供行政适用口径。`effect` 表示法条的禁止权限制和标识请求权。`meetsReply` 另核对批复的五项要求，已要求附加适当区别标识时还须履行。未履行时应结合 `labelOutstanding` 读结果，不能仅凭 `effect` 认定已满足批复。模型不推断未履行的法律后果、侵权成立或当然可禁，也不登记漏洞。

---

## 信托财产的执行隔离与法定例外（`CnLaw/Semantics/CivilCommercial/Trust/TrustEnforcement.lean`）

《中华人民共和国信托法》（2001 年 4 月 28 日通过并公布，2001 年 10 月 1 日起施行）第十七条，对应全国法 `CivilCommercial.S016` 的 `i_28`、`i_29`。以有效存续信托的一项信托财产和一笔正金额请求为限。事实须先查明，未知不能填作否。信托不在有效存续状态、标的不属该信托或金额为零时，执行与异议均返回 `none`（`none_iff`、`objection_none_iff`）。

`excepted_iff` 和 `barred_iff` 给出第一款两种结果的充要条件。只核对本次执行的依据，任一项成立即排除本条禁止，其他执行条件仍须另审。

1. 债权人对该财产的优先受偿权须在设立信托前已取得，且依法行使该权利。同一时间轴上，时点相等不满足严格先后（`priority_only`）。
2. 债务须因受托人处理该信托事务而产生，且债权人要求清偿该笔债务（`administration_only`）。结合第三十七条两款，因违背管理职责或处理不当而由受托人固有财产承担的对外债务单列为 `maladministration`，不能单凭事务关联适用本项。
3. 税款须由该信托财产本身担负。受托人自己的欠税不满足本项。
4. 其他情形须有适用于该次执行的法律规定，由外部核实。

在无其他依据时，受托人普通个人债务 100 万元（100,000,000 分）受禁止，换成同额该财产本身应担的税款则落入第三项。两者对任意正金额均成立（`ordinary_vs_tax`），仅变更正金额不影响判定（`amount_invariant`）。

第二款以违反第一款且已实施强制执行为前提。委托人、受托人、受益人均可向人民法院提出异议（`objection_iff`、`personal_objections`）。模型只判断本款依据，不预测异议结果，也不排除其他救济。

国家金融监督管理总局原文

`https://www.nfra.gov.cn/cbircweb/download/downloadPdf?docId=879933&itemId=927&zcfg=0`

---

## 《民法典》第912条：入库仓储物变质或损坏的通知

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2020年5月28日通过，2021年1月1日起施行）与[仓内第912条](../corpus/civil_code_contracts.md#L1517)逐字核对：

> 第九百一十二条 保管人发现入库仓储物有变质或者其他损坏的，应当及时通知存货人或者仓单持有人。

[模型](../CnLaw/Semantics/CivilCommercial/Contracts/WarehouseDamageNotice.lean)的命名空间为 `CnLaw.Semantics.WarehouseDamageNotice`。`assess` 分别输出通知义务 `duty`、收件资格及到达事实 `receipt`、及时性 `timing`。25条公开定理由新版扫描器自动发现并纳入隔离生成的全量公理审计，不手工改写全局清单；[34项合成验收回放](../scripts/judgments/warehouse_damage_notice_1583.lean)对应[认领 #1583](https://github.com/lean-cn-law/lean-cn-law/issues/1583)，不是裁判文书或真实个案结论。

| 条文及核验维度 | 输入和输出口径 | 对应定理 |
|---|---|---|
| 保管人发现入库物变质或其他损坏 | `stored` 与 `Discovery` 分开；已发现但时点待核仍为 `required`；两种损坏形态同等触发 | `duty_required_iff`、`discovered_requires_notice`、`damage_kinds_equivalent`、`discovery_time_does_not_change_duty` |
| 未发现、缺证、冲突 | 已核定未发现为 `notTriggered`，发现事实缺证为 `undetermined`，相互矛盾材料为 `conflict`；入库缺证不被损坏事实补足 | `undiscovered_and_unknown_distinct`、`storage_unknown_preserved`、`not_stored_not_triggered`、`duty_conflict_preserved` |
| 存货人或者仓单持有人 | 两种身份择一可满足资格维度；无授权无关第三人不能代替；身份或授权未核保留待核 | `qualified_recipient_iff`、`statutory_recipient_suffices`、`verified_attribution_suffices`、`unrelated_recipient_rejected`、`recipient_uncertainty_preserved` |
| 通知实际到达与尚未通知 | `delivered` 仅用于已核实本次通知到达；仅发出但到达未核为 `unverified`；未通知不自动裁定逾期 | `notification_states_distinct`、`no_notice_does_not_decide_lateness`、`duty_independent_of_notification` |
| 及时通知的时间和评价依据 | 缺发现时间、缺通知时间、两者均缺分别保留；同一事件的通知早于发现标记冲突；不设小时或日数阈值 | `missing_times_preserved`、`timing_conflict_preserved`、`reversed_times_conflict`、`timeliness_uses_external_finding`、`evidence_and_discretion_distinct` |
| 结论必要条件与非空见证 | `timely` 必须有已触发义务和合格到达事实；及时、时点待核及四种义务输出均有类型内见证 | `timely_requires_duty_and_qualified_receipt`、`timely_branch_nonempty`、`unknown_discovery_time_nonempty`、`duty_branches_nonempty` |

**外部事实边界。** 发现者为保管人，通知内容针对同一仓储物、同一变质或损坏事件，通知行为归属于该保管人。主体身份按本次通知时的本案关系核定。`verifiedRepresentative p` 仅表示外部已核实该次代收有效归属于法定主体 `p`，不是本模型推定代理权；缺少该归属依据时必须填 `unverified`。

**时间与裁量。** 时间值是同一外部时间轴上的非负整数位置，可以用已核定的相对位置；不是法定日数，也不强制具体钟点格式。时间 `unknown` 表示缺少足以核对先后及及时性的时间依据。即使夹具给出 `timely` 标签，仍须先补足本次核验的时间证据；这只暂缓及时性核验，不否认已产生的通知义务，也不直接判定违法。时间先后已核定后，事实材料不足 (`evidenceMissing`) 与事实具备但有待裁量 (`discretionPending`) 分开。同一时间位置并不意味着同一瞬间，不能由相等值自行认定及时。

本专题无金额计算，不以过错、损失额、危及其他仓储物或紧急性作为第912条触发条件。未发现仅表示本条的发现要件尚未成立，不评价其他检查或保管义务。第913条催告及紧急处置、第917条及其他条款赔偿均排除。未新增立法缺陷、解释空白或修法建议；及时性属于保留给具体事实评价的裁量。

---

## 仓储验收、凭证与提货权转让

[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
（2020年5月28日通过，2021年1月1日施行）
[第907—911条](../corpus/civil_code_contracts.md#L1491-L1515)
对应[仓储凭证模型](../CnLaw/Semantics/CivilCommercial/Contracts/WarehouseReceipt.lean)。

命名空间：`CnLaw.Semantics.WarehouseReceipt`。

### 事实前提与模型边界

限仓储合同关系及已经查明、相互一致的事实。布尔假值表示
相应事实确定不成立，不代表缺证。事实不明或冲突须另行核定。

第907条分别判断入库验收、验收时发现不符后的通知及验收后
品种、数量、质量不符的赔偿责任。及时性由外部核定，不预设
具体期限。通知对象为存货人。通知履行不当然免除赔偿责任。
赔偿数额、其他抗辩及第912条变质或损坏通知不在本模型内。

第908条允许仓单、入库单及经核定的其他法定凭证，不要求
同时出具所有种类。第909条签名或盖章满足其一即可。

仓单记载按八组核验，每组完整须满足全部适用子项：

| 项次 | 记载内容 |
| --- | --- |
| （一） | 存货人姓名或者名称及住所 |
| （二） | 品种、数量、质量、包装及其件数和标记 |
| （三） | 损耗标准 |
| （四） | 储存场所 |
| （五） | 储存期限 |
| （六） | 仓储费 |
| （七） | 已投保时的保险金额、期间及保险人名称 |
| （八） | 填发人、填发地及填发日期 |

记载缺项与签章要求分别核验，不据缺项自动认定仓单无效。

第910条仅判断仓单的提货凭证属性及法定提货权转让条件。
转让须由存货人或者仓单持有人在仓单上背书，并经保管人
签名或者盖章。填发签章不自动替代转让签章。转让条件具备
不等于转让已经完成，更不等于所有权转移。

第911条检查与取样分别判断，不要求存货人另行持有仓单。
不合格主体指未经授权且不具有法定身份的第三人。

### 定理映射

| 定理 | 前提与结论 |
| --- | --- |
| `articles_live` | 第907—911条生成区条级状态均为现行有效。 |
| `duty_rules` | 对任意触发与履行事实，未触发当且仅当触发事实为假；已履行当且仅当已触发且已履行；违反当且仅当已触发且未履行。 |
| `acceptance_breach_iff` | 第907条第一句：验收义务违反当且仅当仓储物已交付且未按约验收。 |
| `notice_trigger_iff` | 第907条第二句：通知义务触发当且仅当已交付且验收时发现不符。 |
| `notice_breach_iff` | 已交付、验收时发现不符且未及时通知存货人，当且仅当通知义务违反。 |
| `notice_fulfilled_iff` | 已交付、验收时发现不符且已及时通知存货人，当且仅当通知义务已履行。 |
| `compensation_iff` | 第907条第三句：本句赔偿责任成立的模型条件为已完成验收且验收后品种、数量、质量至少一项不符，二者等价。 |
| `voucher_rules` | 第908条：未交付当且仅当凭证义务未触发；已交付且已出具合格凭证当且仅当已履行；已交付且未出具合格凭证当且仅当违反。 |
| `mark_iff` | 第909条及第910条的签章要求：保管人签名或盖章当且仅当签章条件满足。 |
| `required_field_iff` | 第909条：某组记载必需当且仅当该组不是保险事项，或者仓储物已经投保。 |
| `missing_field_iff` | 某组构成法定缺项当且仅当该组必需且记载不完整。 |
| `missing_list_iff` | 某组列入缺项清单当且仅当该组构成法定缺项。 |
| `uninsured_omission` | 未投保时，无论保险事项是否记载，均不列为缺项。 |
| `insured_omission_iff` | 已投保时，保险事项列入缺项清单当且仅当该组记载不完整。 |
| `receipt_evidence_iff` | 第910条第一句：属于本句识别的提货凭证当且仅当凭证为仓单；不排除其他条文规定的凭证。 |
| `transfer_iff` | 第910条第二句：本句提货权转让条件具备当且仅当凭证为仓单、主体为存货人或仓单持有人、已背书且经保管人签名或盖章。 |
| `inspection_iff` | 第911条：保管人应当同意检查当且仅当存货人或仓单持有人提出检查请求，包括同时请求取样。 |
| `sampling_iff` | 第911条：保管人应当同意取样当且仅当存货人或仓单持有人提出取样请求，包括同时请求检查。 |

### 边界算例

源码覆盖未交付、未按约验收、未及时通知、及时通知与赔偿
并存、未完成验收、三类不符及全部符合；三类凭证与未出具；
签名或盖章、保险条件性和普通缺项；两类转让主体、无背书、
无签章、第三人及非仓单；记载缺项与转让条件独立判断；
检查、取样、同时请求及无合格请求。

模型不判定仓单最终效力、实际提货、所有权、第三人权利
冲突或赔偿金额。不满足某条模型条件不意味着其他法定
依据必然不存在。

---

## 遗嘱实质效力、撤回与变更

### 法源与模块

- 《中华人民共和国民法典》第1142条第1、2款、第1143条第1至4款，2021年1月1日起施行。
- 《最高人民法院关于适用〈中华人民共和国民法典〉继承编的解释（一）》（法释〔2020〕23号）第26、28条，2021年1月1日起施行。
- 官方文本：[民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html)、[继承编解释（一）](https://www.court.gov.cn/zixun/xiangqing/282091.html)。
- 语料：`corpus/civil_code_succession.md`、`corpus/civil_code_succession_interp1.md`。
- 模块：`CnLaw.Semantics.CivilCommercial.Succession.WillDisposition`。
- 命名空间：`CnLaw.Semantics.WillDisposition`。

### 事实前提与规则

第1142条第1款规定遗嘱人可以撤回、变更自己所立的遗嘱。
明确撤回与变更分别输入依法认定的有效行使事实，不推定义务，
不因变更自动确认替代内容有效。

第1142条第2款要求遗嘱人在立遗嘱后实施与遗嘱内容相反的
民事法律行为，仅视为撤回相关内容。
每个候选行为分别核对主体、时间、行为性质和内容相反关系。
多个行为可以共同进入同一处分的判断。
未列行为是否存在符合条件的行为，须另行提供证据状态。

第1143条第1款及解释第28条以立遗嘱时的民事行为能力
判断该项整体无效事由。后来恢复完全能力不能补正原缺陷，
后来丧失完全能力也不影响原遗嘱在该要件上的判断。

第1143条第2款记录真实意思欠缺以及受欺诈、胁迫所立遗嘱
的整体无效事由。欺诈、胁迫输入须体现与立遗嘱之间的关系，
不能仅凭存在一般欺诈、胁迫行为即确认无效。

第1143条第3款的伪造对应整体无效；
第4款的篡改仅对应被篡改内容无效。
解释第26条将处分国家、集体或者他人财产的相关部分认定为无效。

每项处分须是可以独立识别的内容。混合权属先由外部识别并拆分，
本模块不计算所有权比例。整体撤回或变更的事实应输入其覆盖的
全部处分内容。

### 逐定理映射

| Lean 定理 | 法律语义及证明结论 |
|---|---|
| `either_yes_iff` | 两个可并存事由中，至少一个肯定，当且仅当汇总肯定。 |
| `either_no_iff` | 两事由均否定，当且仅当汇总否定。 |
| `both_yes_iff` | 两项必要条件均肯定，当且仅当合取肯定。 |
| `both_no_iff` | 至少一项必要条件否定，当且仅当合取否定。 |
| `capacity_invalid_iff` | 第1143条第1款、解释第28条：立遗嘱时无或限制民事行为能力，当且仅当能力无效事由成立。 |
| `capacity_not_triggered_iff` | 立遗嘱时具有完全民事行为能力，当且仅当能力无效事由不触发。 |
| `capacity_pending_iff` | 立遗嘱时能力未知，当且仅当该事由待核。 |
| `later_capacity_independent` | 任意改变事后能力状态，整体无效原因记录不变。 |
| `whole_invalid_iff` | 第1143条第1至3款：能力缺陷、欠缺真实意思、受欺诈、受胁迫或伪造至少一项成立，当且仅当整体无效汇总肯定。 |
| `whole_not_triggered_iff` | 原能力完全且其余四项整体事由均否定，当且仅当整体无效汇总否定。 |
| `foreign_property_iff` | 解释第26条：国家、集体或他人财产，当且仅当权属无效事由成立。 |
| `property_not_triggered_iff` | 确认为本人财产，当且仅当该权属事由不触发。 |
| `property_pending_iff` | 权属未知，当且仅当权属事由待核。 |
| `contrary_withdrawal_iff` | 第1142条第2款：本人、立遗嘱后、民事法律行为、与本项内容相反四要素均肯定，当且仅当该行为触发视为撤回。 |
| `contrary_not_triggered_iff` | 四要素至少一项明确否定，当且仅当该候选行为不触发。 |
| `contrary_empty` | 无已列候选行为时，保留未列行为的证据状态。 |
| `contrary_cons_yes_iff` | 当前行为或其余行为汇总肯定，当且仅当全部行为汇总肯定。 |
| `contrary_cons_no_iff` | 当前行为及其余行为汇总均否定，当且仅当全部行为汇总否定。 |
| `item_invalid_iff` | 第1143条第4款、解释第26条：处分非本人财产或本项被篡改，当且仅当局部无效汇总肯定。 |
| `item_not_triggered_iff` | 本人财产且本项未被篡改，当且仅当局部无效汇总否定。 |
| `withdrawal_iff` | 第1142条第1、2款：明确撤回或视为撤回成立，当且仅当撤回汇总肯定。 |
| `withdrawal_not_triggered_iff` | 明确撤回与视为撤回均否定，当且仅当撤回汇总否定。 |
| `explicit_change_preserved` | 第1142条第1款：明确变更的证据状态原样保留。 |
| `change_independent` | 单独改变明确变更事实，不改变撤回及局部无效汇总。 |
| `combined_invalidity_iff` | 整体无效或本项局部无效成立，当且仅当当前处分无效汇总肯定。 |
| `combined_not_triggered_iff` | 整体无效与本项局部无效均否定，当且仅当当前处分无效汇总否定。 |
| `whole_reasons_independent` | 任意改变局部事实，整体无效原因保持不变。 |
| `item_reasons_independent` | 任意改变整体事实，局部无效、撤回及变更原因保持不变。 |
| `unrelated_items_unchanged` | 任意前后处分序列中替换一项，仅该位置的报告重新计算，前后报告保持不变。 |
| `capacity_changes_examples` | 无或限制能力者后来恢复完全能力，整体无效仍成立；反向能力变化不新增无效事由。 |
| `missing_evidence_examples` | 能力、权属或行为时间缺证保持待核；主体明确否定阻断该候选行为；未列行为待核不阻断已确认的相反行为。 |
| `contrary_negative_examples` | 主体、时间、行为性质及内容相反关系分别明确否定时，均不触发该候选行为的视为撤回。 |
| `three_items_isolated` | 甲同时被篡改并被视为撤回；乙不受甲影响；丙权属待核保持待核。 |
| `forgery_tampering_scope` | 伪造影响整份遗嘱；篡改本项不产生整体无效事由；未受影响处分不触发本模型无效规则。 |
| `coexisting_reasons_preserved` | 全部原因输入肯定的压力算例中，整体和局部原因完整保留，无效与撤回并存。 |
| `established_and_pending_preserved` | 已确认无效不抹去其他待核的欺诈、权属等原因。 |
| `change_is_not_automatic_withdrawal` | 仅明确变更成立时，不自动输出撤回或无效。 |

### 证明与适用边界

`Finding.yes/no/pending` 分别表示肯定、明确否定、待核。
待核包括缺证和尚未解决的事实争议。

肯定的独立事由不被其他待核事由阻断，但全部原始原因均保留。
必要条件之一明确否定时，该候选行为不成立，不代表其他行为
也不成立。

`Report` 分别保留整体及局部原因；无效、撤回、变更不互相覆盖。
压力算例仅检查信息保留，不认定所有输入事实在现实中必然相容。

未触发本模块无效规则不等于遗嘱有效。
撤回或变更的证据不证明遗嘱其他实质、形式要件已具备。

不处理第1142条第3款数份遗嘱排序、遗嘱形式、必留份、
遗嘱继承资格、所有权认定、举证责任及遗产份额分配。
同日遗嘱先后问题由既有 `Succession/Basic.lean` 负责。

本模块为现行条文的有限语义建模，不提出修法方案，
亦不将上述法律效果差异认定为立法瑕疵。

---

## 《民法典》第 777 条：定作人中途变更要求与返工损失归因（#1561）

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第 777 条与[语料第 1107 行](../corpus/civil_code_contracts.md#L1107)逐字核对：

> 第七百七十七条 定作人中途变更承揽工作的要求，造成承揽人损失的，应当赔偿损失。

版本为 2020 年 5 月 28 日通过、2021 年 1 月 1 日起施行的《中华人民共和国民法典》。[模型](../CnLaw/Semantics/CivilCommercial/Contracts/WorkChangeLoss.lean)限于该版本适用的同一承揽关系、同一要求变动及同一返工损失项目；适用版本、合同关系及核定事实须由外部查明。

| 原文要素或核验边界 | 建模符号及含义 | 全称证明与验收锚点 |
|---|---|---|
| 定作人中途变更承揽工作的要求 | `qualifyingChange`：包含主体、要求变动和中途时点的核定结论 | `no_qualifying_change`、`compensation_iff` |
| 造成承揽人损失 | `causation`：同一变动与该返工损失的因果；`reworkLossFen`：同项目核定损失，整数分 | `known_values_iff`、`no_causation`、`assessed_amount`、`amount_bounded_by_loss` |
| 应当赔偿损失 | `resolve`、`compensationFen`：本条本项目责任；正值、核定零及要件不成立分别返回 | `compensation_iff`、`assessed_zero`、`one_fen_exact` |
| 已确认无关的支出不计入本项 | `unrelatedExpenseFen`：只接收已查明与本项无关的支出 | `unrelated_expense_invariant`：任意两笔无关支出不改变完整结果及金额 |
| 缺证、冲突及待评价分别留痕 | `Finding` 的 `missing`、`conflicting`、`awaitingAssessment`；`ReviewFlags` 同时保留多种类别 | 三项 `missing_*`、三项 `conflicting_*`、三项 `assessment_*`、`amount_none_iff`、`review_nonempty` |
| 800 元／200 元、零分／一分及非空前提 | `acceptanceFacts`、`demoOutput` | `acceptance_switches`、`acceptance_boundaries`、`missing_differs_from_zero`、`nonvacuous_witnesses` |

`qualifyingChange = known false` 表示该变动不符合本条条件，例如开工前调整；不等于宣称没有任何变动。因此，固定同一变动的因果结论再切换“是否中途”不会改变因果字段含义。对同一事实的相反材料尚未排除时，输入应为 `conflicting`，不能自行选用 `known true` 或 `known false`。

本模型先要求三项核定输入完整；即使一项已经否定、另一项仍待核，也保留待核结果，不据此作确定的零额裁判。`known 0` 是已核定零损失，`missing` 是缺少金额证据；待事实评价、估值或裁量核定不等于法定减赔比例，程序不自行裁量。80000 分是验收核定额，不是法定定额、赔偿上限或全部合同责任。无关支出归类亦为外部结论，不能用该字段排除仍在争议的损失。

本专题仅作现行规则核验，不新增缺陷或修法建议。第 778 条协助义务、催告及解除，第 782 条报酬到期，第 787 条任意解除以及其他损失项目、一般损害赔偿规则的调整均不在模型内；本项金额为零不否定其他请求权。

---

## 承揽合同中的第三人工作成果（民法典第 772、773 条）

依据[《中华人民共和国民法典》](https://ipc.court.gov.cn/zh-cn/news/view-371.html)（2020 年 5 月 28 日通过，依第 1260 条自 2021 年 1 月 1 日起施行）第 772 条第 1、2 款及第 773 条。仅讨论适用该版本的一般承揽合同。

`CnLaw.Semantics.WorkDelegation`

- 先认定工作性质、是否实际交由第三人完成及有效约定的范围。事实未明时不能把未知同意当作无同意。第 772 条第 1 款原则上要求承揽人以自己的设备、技术和劳力完成主要工作。模型用 `statutory` 表示适用默认安排，`resourcesOnly` 表示仅变更该要求，`authorizesTransfer` 表示另约已授权本项外发。
- 第 2 款的同意包括约定授权或另行同意。若另行同意也改变第 1 款要求，应将该效果一并计入约定。第 773 条原则上允许辅助工作交第三人完成。模型只检查这两条，不判断额外合同限制。
- `rescission_iff` 和 `no_rescission_iff` 证明，任意工作清单中只要有一项主要工作未经同意交给第三人，定作人即可依该款解除。反之，所有外发主要工作均经同意时，该事由不成立，空清单亦然。
- `responsibility_at` 按原位置给出每项第三人成果的责任依据，`liability_count` 证明重复项目也逐项计入。自行完成的工作没有第三人成果记录，不能据此推断承揽人免责。

解除事由成立不代表合同已经解除。这里不判断解除权的行使、赔偿数额、第 787 条的其他解除路径或第 791 条的建设工程分包规则。算例用于检验规则边界，不作漏洞认定。

---

## 《民法典》第780条：承揽成果交付、随附资料与验收（#1582）

**法源和版本。** [广东省通信管理局公布的《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第780条与 [corpus/civil_code_contracts.md](../corpus/civil_code_contracts.md#L1113) 逐字一致，适用自2021年1月1日起施行的文本：“承揽人完成工作的，应当向定作人交付工作成果，并提交必要的技术资料和有关质量证明。定作人应当验收该工作成果。”本项是现行规则核验，不新增立法瑕疵、解释空白或修法建议。

[模型](../CnLaw/Semantics/CivilCommercial/Contracts/WorkDeliveryAcceptance.lean)的命名空间为 `CnLaw.Semantics.WorkDeliveryAcceptance`。`scope` 是外部已核定的时际、承揽合同和本次履行范围；限没有第783条留置/拒绝交付等其他规则阻却本次履行的单项核验。范围未查明或冲突分别保留，不从本模块推定其他抗辩成立或不成立。`Fact.no` 表示已查明否定事实，`missing` 表示缺证，`conflict` 表示证据冲突；技术资料是否必要、质量证明是否有关使用 `Need`，另有 `awaitingAssessment` 保留人工定性。`notRequired` 必须来自已核定的资料范围，不是缺证时的默认值。

| 第780条对应内容 | 模型与结果 | 定理与非空算例 |
|---|---|---|
| 完成工作后承担本条义务 | `activation`；范围、完成、缺证、冲突分别返回 | `activation_iff`、`before_completion`、`unknown_completion`、`scope_boundaries` |
| 交付工作成果 | `resultDelivery` 独立检查实际交付事实 | `delivery_performed_iff`、`delivered_without_quality` |
| 提交必要技术资料 | `technicalNeed` 与 `technicalSubmitted` 分开核验 | `technical_performed_iff`、`unnecessary_document`、`unresolved_need` |
| 提交有关质量证明 | `qualityNeed` 与 `qualitySubmitted` 分开核验 | `quality_performed_iff`、`quality_evidence_distinguished` |
| 缺项不得被其他项目覆盖 | 不将“已交成果”折叠为全部交付完成；原始事实全部保留 | `quality_isolated`、`technical_isolated`、`evidence_preserved`、`required_check`、`performance_boundaries` |
| 定作人应当验收工作成果 | 规范义务 `acceptanceDuty`、已实施验收 `acceptance`、实际机会 `acceptanceOpportunity` 各自保留 | `acceptance_duty_iff`、`acceptance_performed_iff`、`acceptance_independent_of_submissions`、`opportunity_preserved` |
| 验收不免除随附资料义务 | 验收状态不改变三项承揽人履行结果 | `acceptance_does_not_discharge_documents` |
| 前提可满足，正常和异常有具体实例 | `ordinary` 为完整输入；已交成果且已验收仍可缺质量证明 | `nonempty_witnesses`、`delivery_and_documents_examples`、`missing_conflict_assessment_examples`、`completion_and_acceptance_examples` |

**验收例。** 工作完成、两类资料均经认定需要时，成果和技术资料均已交付而质量证明已查明未提交，三个结果为 `(performed, performed, notPerformed)`。即使定作人已经验收，质量证明缺项仍在；若只是质量证明提交事实缺证，第三项改为 `missing qualitySubmission`，有矛盾证据则为 `conflict qualitySubmission`。质量证明的相关性尚待人工核定时为 `awaitingAssessment qualityScope`，即使已有提交记录也不把相关性当作已核定。技术资料相同规则，且不影响其余两项。

**解释边界。** `acceptance` 中的 `performed` 只指已经实施验收，不表示质量合格；`notPerformed` 只指已经查明尚未实施，不自动认定逾期或违约。未交付或未具备验收机会时，规范义务与机会仍分别显示，不推定定作人承担责任。不设固定验收日数，不从验收沉默推定合格，不计算质量责任或报酬。第781条质量救济、第782条报酬到期和 [#1388](https://github.com/lean-cn-law/lean-cn-law/issues/1388) 全部在范围外；本模块没有金额运算或报酬输出，不能用交付、资料齐备、验收作为付款结论。确需连接金额模块时应沿用整数分，缺证不能作零。 [认领 #1582](https://github.com/lean-cn-law/lean-cn-law/issues/1582)

---

## 承揽成果的留置与拒绝交付（民法典第 783 条）

依据[《中华人民共和国民法典》](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第 783 条（2020 年 5 月 28 日通过，依第 1260 条自 2021 年 1 月 1 日起施行）。对应本仓库 [合同编语料](../corpus/civil_code_contracts.md)。

`CnLaw.Semantics.WorkRetention`

- `assess` 先核实一般承揽合同下本项成果是否完成，并区分无影响默认规则的另约、有适用于本成果的另约和约定情况待核。存在另约时转由约定及其效力另行判断。已完成且无另约时，价款证据不足仍输出 `pricePending`。
- 已到期报酬、材料费及其他相关价款和相应实付款均按整数分输入。须先核实各项到期额及付款归属，结算时分项扣减。缺少这一核定账目时不得以零代入。第 782 条付款期限及 [#1388](https://github.com/lean-cn-law/lean-cn-law/issues/1388) 的分批到期计算另核。
- `statutory_ground_iff` 和 `no_unpaid_price_iff` 证明，在已完成、无另约且价款已核定的前提下，任一项到期价款尚欠即命中第 783 条默认规则，各项均付清则无此依据。报酬 2000 元和材料费 500 元均到期时，支付并归入报酬 2000 元还欠 500 元，两项都付清则不触发该规则。

命中默认规则仅给出留置已完成成果或者拒绝交付的条文依据。留置的一般要件和实际行使仍须核对第 447 至 457 条及个案事实，拒绝交付也须结合合同和交付事实另行核验。算例只核验规则，不作立法缺陷认定。

---

## 公路法第74条的罚款上限

[经济法清单第 4 项](https://github.com/lean-cn-law/lean-cn-law/issues/445#issuecomment-7640619502)仅核验[《中华人民共和国公路法》](https://www.bjhr.gov.cn/zt/xzzfxxgs/ztqzfbm/bjhrcsglw/cgwzfyj/202606/t20260630_4739428.html)第九条、第七十四条所涉场景。采用 2017 年 11 月 4 日第五次修正文本，[修改决定](https://kjs.mof.gov.cn/gongzuodongtai/201711/t20171106_2744313.htm)自次日施行。前提是违反法律或者国务院有关规定，擅自在公路上设卡、收费，且已确定适用第七十四条。该条罚款部分原文为“可以处违法所得三倍以下的罚款，没有违法所得的，可以处二万元以下的罚款”。交通主管部门责令停止违法行为、没收违法所得和对相关责任人员的处分另计。

[Lean 模型](../CnLaw/Semantics/Administrative/Highway/HighwayFine.lean)以已查明的违法所得为输入，零表示没有违法所得，金额未明时不能填零。按“以下”含本数，`ceilingFen` 在零点取 2,000,000 分，正值取所得的三倍。`inversion_iff` 和 `above_zero_ceiling_iff` 分别证明低于零点上限当且仅当所得为 1 至 666,666 分，高于它当且仅当所得至少为 666,667 分。`strict_mono_of_pos` 证明正值段严格递增。运行 `lake env lean CnLaw/Semantics/Administrative/Highway/HighwayFine.lean` 复核上述证明及 `boundary_witnesses`，输入 0、1、100、666666、666667 分依次得到上限 2000000、3、300、1999998、2000001 分。

**仍需法学复核。** [《收费公路管理条例》](https://xxgk.mot.gov.cn/2020/jigou/fgs/202006/t20200623_3307999.html)（国务院令第 417 号，2004 年 11 月 1 日施行）第四十九条针对擅设站卡收取车辆通行费或应停收而不停收另定幅度，有所得时没收并处二至五倍罚款，无所得时罚一万至五万元。[《行政处罚法》](https://sdca.miit.gov.cn/zwgk/fgbz/art/2025/art_db14a5b4181a47ba864b3da3ab409336.html)（2021 年 7 月 15 日起施行的修订本）第二十八条第二款涉及所得计算、特别规定及退赔例外。须结合第十一条第二款对行政法规具体规定的限制、第二十九条对同一行为不得重复罚款及符合条件时按较高规定处罚的要求，审查行为是否重合、何种幅度适用。模型不直接选取较高上限，不推断实际罚款、总负担或立法瑕疵。

---

## 行政处罚由哪个机关管辖（`CnLaw/Semantics/Administrative/AdministrativePenalty/AdministrativePenaltyJurisdiction.lean`）

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)第 22–25 条，2021 年 1 月 22 日修订，依第 86 条自 2021 年 7 月 15 日施行。库内原文见 `corpus/administrative_penalty_law/第022条.md` 至 `第025条.md`。

| 条款 | 可执行规则与证明 |
|---|---|
| 第 22、23 条 | `competent` 同时检查地域与职权。通常要求违法行为发生地、县级以上地方人民政府的行政机关且具有相应处罚权。法律、行政法规可分别另定两项，部门规章仅进入地域例外（`ordinary_power_iff`、`department_rule_limit`）。 |
| 第 24 条第 1、2 款 | `transfer_iff` 核对地域、省级决定、基层管理迫切需要的县级政府部门处罚权、能够有效承接的乡镇政府或街道办事处、决定公布和规定范围。未公布时模型不据此确认职权，不判断决定效力。 |
| 第 25 条第 1 款 | 无争议时，`resolve` 先过滤再交给 `ordinary`。`no_authority`、`single_authority`、`duplicate_rejected`、`no_filing` 区分无已确认机关、唯一机关、重复有权标识和竞合但均未立案。`leads_iff`、`first_iff` 证明在至少两个不同且不重复的有权机关中，胜出当且仅当已立案并严格早于其余已立案者。 |
| 第 25 条第 2 款 | `dispute_routes` 区分应当协商、协商解决、协商不成须报请指定、报请后指定和直接指定。后两项均须核实指定者是共同的上一级行政机关。直接指定不以协商失败为前提。 |

`insert_incompetent` 允许在名单任意位置加入无权机关。甲无权第 1 日立案，乙、丙有权分别第 2、3 日立案，归乙（`filing_example`）。若乙、丙同日最早且先后不明，交换顺序也不能选出机关（`tied_earliest`、`tie_example`）。这表示证据精度不足，不自动推定争议或法律漏洞。

输入假定同一违法行为的机关名单完整，按内核 `OrgId` 唯一取事实。立案序号为统一精度的自然数，`none` 仅表示尚未立案。具体职权、特别规定适用及争议程序阶段由外部核定。模型不审查第 24 条第 1 款的定期评估、第 2 款的能力建设与执法程序和第 3 款的组织协调与监督义务，也不决定协商或指定的具体归属。

---

## 《行政处罚法》（2021 年修订）加处罚款每日 3% 与封顶线（`CnLaw/Semantics/Administrative/AdministrativePenalty/LateSurcharge.lean`）

语料依据：`corpus/administrative_penalty_law/第072条.md:5`：“（一）到期不缴纳罚款的，每日按罚款数额的百分之三加处罚款，加处罚款的数额不得超出罚款的数额；”。本专题为现行规则正面核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案；与 `AdministrativePenalty/Limitation.lean`（第 29、36、37 条）分工互补、条文不重叠。金额以分（fen）计，加处罚款以 ×100 缩放表示（`surcharge100` 除以 100 即得 fen）。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 72 条第一款第（一）项：到期不缴纳罚款的，每日按罚款数额的百分之三加处罚款；未触顶时按 `3 × daysOverdue × fineFen`（scaled ×100）计，触顶后按罚款数额封顶 | `LateSurchargeFacts`, `surcharge100`（`= min(3 * daysOverdue * fineFen, 100 * fineFen)`，scaled ×100） | `art72_surcharge100_eq_raw_of_within`, `art72_surcharge100_eq_cap_of_reached`, `art72_surcharge100_le_cap` |
| 第 72 条第一款第（一）项封顶时点：恰于第 34 日触顶（第 34 日 raw 为 102%、cap 为 100%），第 33 日仍未触顶且为 99% | `capReached`（`= decide (100 ≤ 3 * days)`） | `art72_capReached_iff`, `art72_cap_iff_day34`, `art72_within_cap_iff_day33`, `art72_surcharge100_eq_cap_iff`, `art72_day33_eq_99pct`, `art72_day34_eq_cap` |
| 第 72 条第一款第（一）项推论：加处罚款不得超出罚款数额，应缴总额不得超出双倍罚款 | `totalPayable100` | `art72_total100_le_double_fine` |
| 逐日与按罚款数额单调不减、零罚款加处罚款为零，以及具体算例悬崖 | `surcharge100`, `totalPayable100`, `lateSurcharge100` | `art72_surcharge100_mono_day`, `art72_surcharge100_mono_fine`, `art72_zero_fine`, `art72_cliff_concrete` |
| 不适用时（`inScope=false`）`lateSurcharge100` 返回 `none` 不作认定，不静默归零 | `lateSurcharge100`（`Option`） | `art72_lateSurcharge100_none_iff` |

**建模边界：**本模块仅建模第 72 条第一款第（一）项；延期/分期缴纳罚款、第（二）至（四）项措施、申请人民法院强制执行的期间，以及到期未缴、逾期日数与罚款数额的事实认定均属外部范围。`daysOverdue` 为已经计数的逾期日数（输入），本模块不计算到期日或期间起算；缩放 ×100 的分表示避免虚构舍入规则，1 fen 罚款第 33 日 0.99 fen 只以 scaled 99 精确呈现，不涉及进位或舍入规则。加处罚款是否属执行罚、以及其与《行政强制法》第 45 条第 2 款的关系不在本模块核验范围。验收算例：罚款 ¥100.00（10000 fen）时，第 0/1/33/34/100 日 `surcharge100` 分别为 0/30000/990000/1000000/1000000，scaled ÷100 = 0/300/9900/10000/10000 fen。

---

## 《行政处罚法》第 41 条电子技术监控取证

[2021 年 1 月 22 日修订、同年 7 月 15 日施行的《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)第 41 条三款对应 `CnLaw/Semantics/Administrative/AdministrativePenalty/AdministrativePenaltyMonitoring.lean`。限行政机关使用电子技术监控设备收集、固定违法事实的情形。`check` 对同一设备、同一当事人的记录分别报告三款结果。

| 条款 | 核验内容 | 定理 |
|---|---|---|
| 第 1 款 | 实际授权本次使用的依据中须有法律或行政法规。空表或仅有部门规章均不满足。设备须经法制和技术审核，符合标准、设置合理、标志明显，设置地点已向社会公布。 | `device_iff` |
| 第 2 款 | 逐条区分未审、经审不符合要求、经审真实清晰完整准确。只有第三类通过。向任意位置插入前两类记录，保留列表的内容、顺序及重复次数均不变。 | `unreviewed_iff`、`deficient_iff`、`passing_iff`、`excluded_insert` |
| 第 3 款 | 及时告知违法事实，采取信息化手段或其他措施便利查询、陈述和申辩，不得直接或变相限制陈述权、申辩权。 | `safeguards_iff`、`three_records` |

具体授权、设置合理性、质量和告知及时性等由外部认定。模型假定审核如实反映四项质量事实。第 41 条未列明免审例外。模型不从第 1 款或第 3 款的瑕疵单独推导第 2 款的排除后果，也不判断第 46 条的查证属实、非法取证问题或最终处罚效力。

---

## 行政处罚法第二十八条的没收与退赔

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)于 2021 年 1 月 22 日修订，依第八十六条自 2021 年 7 月 15 日施行。[第二十八条两款](../corpus/administrative_penalty_law/第028条.md)对应 `CnLaw/Semantics/Administrative/AdministrativePenalty/AdministrativePenaltyProceeds.lean`。

- 第一款限定行政机关实施行政处罚的场景。`correction_required` 证明责令改正或者限期改正的义务独立于金额结果。
- 第二款以实施违法行为取得的款项为一般口径。法律、行政法规、部门规章另有计算规定时，`special_priority` 转交特别规则。例如[市场监管总局令第 118 号](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2026/art_53dd6551a84e4300babb0a8e6025fbb1.html)（2026 年 3 月 20 日施行）第二、四条涉及市场监管案件中合法必要支出的扣除，本模型不计算该扣除。
- 款项归属、特别规则适用及每笔依法应退赔部分由外部认定。逐笔标记是核算假设，不裁断民事赔偿总额。以分计，无所得用空表表示。`invalid_iff` 排除零额行或退赔标记超过该笔所得的清单。即使两笔各收 1 分，分别标记 2 分和 0 分，合计相等也不能通过。
- `valid_conserves` 证明任意有效清单均有核算结果，没收额加应退赔额等于取得款项总额。`zero_iff_all_due` 将零没收精确对应到逐笔全额应退赔。`regroup` 保证分拆、合并前后均有效且分别保留取得和应退赔两项合计时，结果相同。

---

## 行政处罚的集体讨论与法制审核

[《中华人民共和国行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年修订，2021 年 7 月 15 日施行）第 57 条第二款、第 58 条。模块 `CnLaw/Semantics/Administrative/AdministrativePenalty/AdministrativePenaltyReview.lean` 限于普通程序调查终结后拟给予行政处罚的情形。

| 依据 | 核验条件 | 定理 |
|---|---|---|
| 第 57 条第二款 | 情节复杂或违法行为重大，须由行政机关负责人集体讨论决定 | `collective_iff`、`collective_required` |
| 第 58 条第一款 | ① 涉及重大公共利益；② 直接关系当事人或第三人重大权益且经过听证程序；③ 案件情况疑难复杂且涉及多个法律关系；④ 法律、法规规定的其他应当审核情形。任一项成立即须由从事行政处罚决定法制审核的人员在负责人决定前审核通过 | `review_iff`、`review_required` |
| 第 58 条第二款 | 行政机关中初次从事该项审核的人员须通过国家统一法律职业资格考试取得法律职业资格 | `qualification_violation_iff` |

`hearing_changes_review_iff` 证明，其他事实固定时，经过听证恰在直接关系上述重大权益且第①③④项均不成立时新增审核义务。`third_party_hearing_boundary` 只保留第三人重大权益这一因素，覆盖任意集体讨论事由及三种审核状态。听证权告知或提出申请本身不代表已经过听证。

重大性、复杂性、听证程序是否已经过及其他法律法规的适用由外部认定。`procedures_iff` 只检查两项程序各自满足与否。人员资格另行核验，不推断资格欠缺的效力后果、其他程序是否履行或处罚整体是否合法。

---

## 紧急当场实施行政强制措施后的两项时间要求

[《中华人民共和国行政强制法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c5b6bfc45a5e45ca91b4a1ad2a1d2d93.html)（2011 年 6 月 30 日通过，2012 年 1 月 1 日施行）第十九、二十条对应 `CnLawNational.N.Administrative.S057` 的 `i_33` 至 `i_35`。深度模型为 `CnLaw.Semantics.EmergencyCoercion`。先核实权限、法律依据、情况紧急且需要并已当场实施，排除第三条第二、三款另循规定的措施。适用前提未成立或待核，`check` 不作合规判断。非紧急限制自由另行审查。

第十九条按报告和补办批准手续均须在实施后 24 小时内的口径计算。两项分别以整数秒记录，0 和 86,400 均计入，任一缺办或超过上界均不通过（`deadline_iff`）。按小时连续计时，未将第六十九条的工作日规则折算成小时。补办不预设批准结果。负责人认为不应采取时，须立即解除（`rejection_requires_release`）。

限制人身自由时，另核第十八条适用程序（紧急报批按第十九、二十条处理）和其他法律规定的程序。家属须在当场获告知，或在实施后立即获通知，内容包括实施机关、地点和期限。同一路径应完整告知。持续时间不得超过外部核定的法定期限，目的达到或条件消失任一发生即须立即解除（`family_iff`、`additional_iff`）。

同一组报告和补办记录还须满足返机关后立即办理。固定个案无不当拖延的判断后，两项时间要求能同时满足，当且仅当返机关不晚于第 86,400 秒（`filing_exists_iff`）。这不设定返机关期限，也不评价另有提前报告或多次办理的案件。各处“立即”由个案认定，待核事实用三值逻辑保留。调用前须核清措施类型、时点、通知内容及解除触发事实，缺办与材料不详须区分。

---

## 行政法规历史异文复核清单

- **待核原件**。《中华人民共和国烟草专卖法实施条例》1997 年发布本第六十条（2013 年首次修订前）。[国家行政法规库](https://xzfg.moj.gov.cn/front/law/detail?LawID=1185&Query=)与[北京市政府转载](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/199707/t19970703_780539.html)的下限分别为 50% 和 5%。`CnLaw.AdminVersionRegression.reversed_0` 证明前一种读数与 10% 上限在任意正基数下无法同时满足。以分计，定理中的 `amount` 为罚款额乘 100，`base` 为进货总额。
- **待核原件**。《中华人民共和国船舶登记条例》1994 年发布本第五十条第三项（1995 年 1 月 1 日施行，2014 年修订前）。[国家行政法规库](https://xzfg.moj.gov.cn/front/law/detail?LawID=1329)与[商务部转载](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=38517)的罚款上限相差一万倍。`CnLaw.AdminVersionRegression.all_bands` 覆盖镜像两版上限的差异区间。需同时复核第五十一至五十三条转引的数额。

两项先查同期国务院公报、原令与勘误，再判断属于文本转录问题还是规范本身的问题。

---

## 行政许可的撤销与信赖保护（`CnLaw/Semantics/Administrative/Licensing/LicenseRevocation.lean`）

[《中华人民共和国行政许可法》](https://qhca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_954fae3da24640c396747eb94c697709.html)（2019 年 4 月 23 日修正施行）第六十九条。对应全国库 `S043.s_69` 与 `S043` 的 `i_110` 至 `i_113`。以已经授予许可、相关事实已查明为前提。

| 款次 | 条件与证明 |
|---|---|
| 第一款 | `Ground` 依次表示工作人员滥用职权或玩忽职守、越权、违反法定程序、申请人不具备申请资格或不符合法定条件、其他依法可撤销情形。`first_iff` 要求至少一项成立，由作出许可决定的机关或其上级机关依利害关系人请求或依职权启动。 |
| 第二款 | `obtainedBy` 记录被许可人实际藉以取得许可的欺骗、贿赂等不正当手段。`may_iff` 与 `must_iff` 区分裁量与义务。两款事由并存时，第一款的裁量不能免除第二款义务。模型不推断第二款的管辖机关。 |
| 第三款 | `public_interest_iff` 要求至少一条路径适用，且撤销可能对公共利益造成重大损害。风险由外部认定。`outside_iff` 表明两条路径均不适用时本条不作判断。 |
| 第四款 | `compensation_iff` 要求实际依第一款撤销且被许可人的合法权益因此受损。`benefits_iff` 将不保护限定于实际依第二款撤销后基于许可取得的利益。 |

`Record` 按单一实际撤销依据输入。事由并存时分别检验所报依据，不裁断同时援引两款时的救济竞合。`unsupported_iff` 识别欠缺相应条件或受第三款阻却的撤销记录。`no_trigger_iff` 涵盖未撤销及符合第一款的撤销未造成上述损害。模型不判断未履行撤销义务的责任、其他救济或赔偿金额。

---

## 行政许可依据的规章废止后，能否撤回许可？

[《中华人民共和国行政许可法》](https://qhca.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_954fae3da24640c396747eb94c697709.html)第八条（[2019 年 4 月 23 日修正施行](https://tjj.beijing.gov.cn/zwgkai/lzyj_31357/fl/202002/t20200216_1637807.html)）对应全国库 S043 和 [LicenseWithdrawal](../CnLaw/Semantics/Administrative/Licensing/LicenseWithdrawal.lean)。第一款保护依法取得的许可，禁止行政机关擅自改变已生效的许可。模型限原许可合法且仍有效、事实已查明的情形，排除第六十九条撤销。

第二款允许行政机关为公共利益需要依法变更或撤回许可。还须有下列事由之一，即许可依据的法律、法规、规章修改或废止，或准予许可所依据的客观情况发生重大变化。只登记作为依据的规范变动，空列表表示未发生此类变动。仅有一般情况变化不足以授权（`authority_iff`）。

例如，依据的规章废止，客观情况未变。无公共利益需要时不能据此撤回。有公共利益需要时可以依法撤回，尚未行使权限时不触发补偿。若依法撤回并由此给公民、法人或其他组织造成财产损失，行政机关应依法补偿。依法变更同理，无损失或损失与行为无关时不触发本款补偿（`rule_repeal`、`compensation_iff`）。

公共利益需要、变化程度、其他合法性条件和因果关系由外部核定。模型不判断违法行为的救济，也不处理[最高人民法院《关于审理行政许可案件若干问题的规定》](https://www.court.gov.cn/fabu/xiangqing/2.html)（2010 年 1 月 4 日施行）第十四、十五条涉及的单独主张补偿的先行申请和补偿数额。

---

## 公证出证的十五个工作日怎样计算？材料尚可补充时如何分流？

[《公证法》](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml)第 27–31 条（2017 年修正，2018 年 1 月 1 日起施行，全国库行政法 S047）与[《公证程序规则》](https://sf.yingkou.gov.cn/008/20260703/c4698972-0ca5-44a0-8b60-07bbf0d3077d.html)第 24、25、35、48–51、64 条（司法部令第 145 号修正，[2021 年 1 月 1 日起施行](https://www.gov.cn/gbgl/f9df83cada2e43a8ac09b6da2fe552e1/files/438a0715c99f49e78e09f07ba00391ab.pdf#page=39)）。[Issuance](../CnLaw/Semantics/Administrative/Notarization/Issuance.lean) 只核验已受理的一般办证，排除[提速清单](https://www.moj.gov.cn/pub/sfbgw/zwfw/zwfwbszn/bszngzfw/202604/t20260417_533997.html)、特殊程序及地方更短承诺。

- 第 27–29 条与规则第 24、25 条。按规则需要核实或有疑义，且尚未完成自行或委托核实时，不能进入出证分支（`verification_iff`、`issuance_iff`）。要求补充本身不等于已认定材料不足。其余审查条件，包括身份资格、权利、文书、材料与事项的真实性和合法性及专项条件，须另行核定。尚无肯定结论且未触发其他路径时保留待核（`incomplete_iff`）。
- 第 31 条与规则第 48 条。两条第（一）至（五）、（七）至（九）项已查明事由记入 `otherBars`。第（六）项均列拒绝补充。对于材料不足，规则另要求无法补充。排除其余事由后，仅在已认定不足、仍可补充且未拒绝补充时，两处列举的文字测试不同（`rules_imply_law`、`difference_iff`）。无终止事由时标记 `checkSupplement`，保留第 31 条命中并提示复核第 27 条补充程序与第 48 条的衔接，不据此授权继续拖延（`supplement_iff`）。
- 规则第 49–51 条。不予办理、终止均涉及书面报告、审批和书面通知。因当事人原因导致六个月内不能办结是终止事由之一，因果关系须外核。与第 31 条并存时提示并核，不预设优先级（`refusal_iff`、`termination_iff`、`concurrent_iff`）。这些分支均不套用出证时限。
- 第 30 条与规则第 35 条。从受理到核验时点按工作日逐日输入，起算、日历及各项所需时间由外部核定。不可抗力、补充证明材料、核实有关情况在同一天重叠只扣一次（`ledger_partition`、`excluded_block`）。已计 15 日时再加一个排除日仍在期限内，再加一个普通日即超期。固定审查事实，追加工作日不能消除超期（`fifteen_then_sixteen`、`overdue_persists`）。

全国初筛线索 `6b004423f5a0` 仍待法学复核。`arbitrarily_long_ledger` 仅证明若另有任意多个已核定的核实工作日，净计数仍可为 15。规则第 35 条另要求及时告知，第 64 条对复查中的补充、核实另设六个月限制。模型不把该限制移植到首次出证，也不认定任何具体延误合理或存在立法瑕疵。

---

## 行政协议变更、解除的复议决定（ReconsiderationAgreement）

[《中华人民共和国行政复议法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)（2023 年 9 月 1 日修订，2024 年 1 月 1 日施行）第七十一条第一、二款，对应全国库 S036 的 `i_127`、`i_128`。以下仅处理被申请人的一次变更或解除，行政协议性质和复议审理范围已在外部确认。两类行为适用同一函数 `review`。

| 外部认定 | 结果与定理 |
|---|---|
| 变更或解除违法，无论补偿情况如何 | 第一款决定承担责任，具体责任另选（`liability_iff`） |
| 行为合法，依法应补偿而未给付 | 第二款决定被申请人依法给予合理补偿（`unpaid_iff`） |
| 行为合法，已给付但违反法定给付要求或补偿不合理 | 同一补偿决定。任一项成立即足够，另一项可待查（`paid_iff`、`compensation_iff`） |
| 行为合法，未给付且无给付义务，或已依法合理补偿 | 本事由不触发决定（`noTrigger_iff`、`paid_noTrigger_iff`） |
| 合法性待查，或已认定合法但补偿事由待查 | 模型保留判断（`pending_iff`） |

`Payment.defect` 复用内核 `FactStatus`。给付情况全然不明时保留未知。`payment_matters_iff` 证明只有在已认定合法时，才存在两组补偿事实使结果不同。待查与未触发都不表示驳回请求。

[《中华人民共和国行政复议法实施条例》](https://www.beijing.gov.cn/zhengce/gwywj/202611/t20261117_4949299.html)（国务院令第 836 号修订，2026 年 7 月 1 日施行）第十条列举协议类型。第六十二条第二至五项区分履行、撤销变更或解除行为或确认该行为违法、撤销或解除协议本身，以及补救、赔偿或合理补偿。模型保留第一款继续履行、采取补救措施、赔偿损失等责任的选择空间，不决定具体组合或数额。另有订立、履行争议须分别审查。本项不登记为缺陷。

---

## 行政复议的网上申请、补正和重新审查

[行政复议法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)第 30、31、88 条（2023 年修订，2024 年 1 月 1 日施行）与[行政复议法实施条例](https://www.beijing.gov.cn/zhengce/gwywj/202611/t20261117_4949299.html)第 28、77 条。[Lean 模型](../CnLaw/Semantics/Administrative/Reconsideration/Correction.lean)限 **2026 年 7 月 1 日新条例施行后** 通过机关指定互联网渠道提出的申请，只核一轮补正。法律款位用 `sources_live` 核验，条例另据国务院文本。按法第 88 条和[民事诉讼法第 85 条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5220330/content.html)，起算当日不计，五日、十日均用工作日序号，法定休假、同日顺序、在途、提交及送达日已在外部核定。

| 依据 | 条件与效果 | 定理 |
|---|---|---|
| 条例第 28 条，法第 30 条 | 初次收件取材料到达特定系统之日。符合要求的网上材料不得另索纸本。已能判断的按七项受理条件处理，不受理应说明理由，欠缺管辖还要告知有管辖权的机关。 | `paper_iff`、`ordinary`、`accept_iff`、`must_identify` |
| 法第 31 条第 1 款 | 不齐全或表述不清，且无法判断是否符合受理条件，才触发补正。机关须在收件后五个工作日内书面一次告全。通知日与申请人收到日分列。 | `trigger_iff`、`notice_iff`、`notice_edge`、`notice_defect` |
| 第 31 条第 2 款 | 申请人收到后十个工作日内提交，末日仍可提交。有正当理由不能按期补正的，只有获准后才使用核定的合理新末日。无正当理由且过期仍未补正，视为放弃并记录。 | `bad_extension_iff`、`approved_extension`、`abandonment_iff` |
| 第 31 条第 3 款，第 30 条 | 按期提交后尚在途则等待收件。机关收到补正材料后再核五个工作日。对未明示受理的案件，审查期届满仍未决定不予受理，自期满日起视为受理。 | `reversed_receipt`、`last_day_in_transit`、`receipt_starts_review`、`deemed_iff`、`deemed_none_iff` |

补正进度按观察当日判断，视为受理按观察日结束时判断。受理条件各项与正当理由须外部认定。通知瑕疵、正当理由未明、逾期后实际提交及延期后再次逾期均保留待核，模型不将上述情形直接推成放弃，也不在补正途中推定受理。

---

## 行政复议文书的执行主体与权限

[《行政复议法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)（2023 年 9 月 1 日修订，2024 年 1 月 1 日施行）第 78 条第（一）至（三）项。全国库 S036 已收录结构，专题模块 `ReconsiderationEnforcement` 补充规则核验。文书生效（第 73、75 条）、义务到期未履行和诉讼期限状态由外部核定。第 77 条的被申请人履行制度另行处理。

- `route_iff`、`none_iff`、`final_independent` 限定申请人或第三人。通常须逾期不起诉又不履行；不履行最终裁决的行政复议决定时，无须再查起诉期限和起诉状态。调解书不能标为最终裁决。未触发或文书不属三项时，模型仅排除本条路径。
- `original_iff`、`reviewing_iff` 证明维持归作出行政行为的行政机关，变更、调解归行政复议机关。`power_iff`、`same_power`、`court_switch` 证明只有负责机关对具体义务的权限影响路径。依[《行政强制法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_c5b6bfc45a5e45ca91b4a1ad2a1d2d93.html)（2012 年 1 月 1 日施行）第 13 条，有法定授权才标记直接执行权，确认无权则走法院申请路径，权限未明则待核。

不推断有权时能否另行申请法院，不判断催告、申请期限、受理或准予执行（参见《行政强制法》第 53 至 58 条）。本专题不作漏洞认定。

---

## 行政复议简易程序准入与转换后的审理人数（`CnLaw/Semantics/Administrative/Reconsideration/ReconsiderationSummary.lean`）

[《中华人民共和国行政复议法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_70518816df484be18f6b38fa295750bb.html)（2023 年修订，2024 年 1 月 1 日起施行，第 36、53–55、62、88、90 条）与[《中华人民共和国行政复议法实施条例》](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2026/art_1019de77ca6a4232b2d91930dd3bf12b.html)（国务院令第 836 号，第 39、77 条）联合核验。适用版本日期由外部核定，`check` 在 2026 年 7 月 1 日以前返回 `none`，不推断旧制或跨期案件。以下为已受理案件的一般规则核验。

| 依据 | 条件与结论 | 证明 |
|---|---|---|
| 法第 53 条第 1 款第 1–4 项、第 2 款 | 复议机关认为事实清楚、权利义务关系明确、争议不大，且行政行为当场作出、属警告或通报批评、涉款额不超过 3,000 元、属政府信息公开案件四类至少居一，可选简易程序。模型按第一款全部条件的补集理解第二款，另核当事人各方同意。 | `eligible_iff`、`consent_route` |
| 法第 36、55 条，条例第 39 条 | 可简办仍可选普通程序。简办可一人，也可多人。复议机构认为不宜简办且经该机构负责人批准后可转普通程序。实际转换后至少两名行政复议人员参加，原单人配置至少再增加一人。 | `single_iff`、`ordinary_iff`、`conversion_iff`、`restaff`、`conversion_witness` |
| 法第 54 条、第 62 条第 2 款、第 88 条 | 持续简办可书面审理。复议机构自受理起 3 个工作日内发送申请书副本或申请笔录复印件，被申请人自收到起 5 个工作日内书面答复并提交证据、依据及其他有关材料，复议机关自受理起 30 日内决定。 | `written_iff`、`late_iff`、`decision_cutoff` |

`amount_only_iff` 与 `amount_boundaries` 固定三项判断均成立且仅有金额事由。按“以下”含本数，3,000 元可一人简办，3,000.01 元与 3,001 元在各方未一致同意时均不可，3,001 元在各方同意时可。金额按分输入，明确计为零与无涉款额（`none`）分开，未查明金额不作零处理。

期间输入为依法计入的天数。模型不计算休假日顺延、中止、条例第 40 条提级审理的扣除与重新起算、第 45、46 条现场勘验与鉴定用时的扣除。转普通后不套用简办期限，第 62 条第 1 款普通程序的 60 日、法律另定较短期限及有条件延长规则另行处理。

---

## 政府采购谈判小组与询价小组的席位核验

《政府采购法》2014 年 8 月 31 日修正文本第 38 条第（一）项、第 40 条第（一）项规定两个小组均须至少 3 人、总数为单数，且专家不少于总数的三分之二。全国数值目录中的四条记录以官方正文核对，记录中的 `para: 1` 在这两条对应列举的第（一）项。财政部令第 74 号《政府采购非招标采购方式管理办法》自 2014 年 2 月 1 日起施行。本模型适用于 2014 年 8 月 31 日起上述两个版本共同适用的普通采购。第 74 号令第 3 条限货物才可询价。第 7 条第 2 款将达到公开招标数额标准的货物和服务项目、达到招标规模标准的政府采购工程的下限提高到 5 人。仍需为单数，专家比例仍按第 1 款核验。[《政府采购法》官方文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_47b5807c40c040368eb5f13b489d6c43.html) · [财政部令第 74 号第 3、7、62 条](https://www.mof.gov.cn/gp/xxgkml/tfs/201401/t20140102_2510302.htm) · [全国数值目录四条记录](https://github.com/lean-cn-law/lean-cn-law/blob/026c2bae0bd959319d2929b2f4adc95172841b5c/results/national_300_norms/numeric_penalty_catalog.jsonl#L4037-L4040)

| 条款或输入条件 | 核验与证明 |
|---|---|
| 《政府采购法》第 38 条第（一）项、第 40 条第（一）项及第 74 号令第 7 条第 1、2 款 | `checked_iff` 分别刻画人数下限、总数单数与两倍总人数不超过三倍专家数。`passes_iff` 给出三项均通过的充要条件，`same_numerical_rule` 证明两类小组共用规则。 |
| 三分之二的整数临界 | `expert_ratio_iff` 证明专家人数达到 `(2 × 总人数 + 2) / 3` 的整数商，与原比例的交叉乘积条件等价。`expert_ratio_boundary` 证明正总人数时恰达最少人数即合格、少一人即不足。`minimum_experts_leaves_representative_seat` 证明总数至少 3 人时，按专家最低数配置仍可留出采购人代表席位。 |
| 待核、范围与不一致的计数 | `pending_scope`、`outside_scope` 和 `missing_counts` 分别处理范围待核、范围之外及缺失人数。已核定的两类角色人数应覆盖同一份去重名册，且应有采购人代表，否则由 `invalid_counts_iff` 拦截。`pending_threshold_iff` 证明已确认适用且人数有效时，适用标准待查会给出单独状态。 |

`goods_examples` 对普通货物项目做可复算的席位检验。3 人中有 2 名专家，3 人档三项均通过，5 人档仅人数不足。5 人中 3 名专家不足，改为 4 名通过。6 人中 4 名专家恰达比例，但总人数为偶数。[Lean 模型与算例](../CnLaw/Semantics/Economic/GovernmentProcurement/ProcurementPanel.lean)

采用非招标方式的依据、所需批准和项目标准由外部核定。达到公开招标数额标准的货物或服务项目适用第 74 号令第 3 条第（三）项、第 4 条的批准要求。工程须先核实第 3 条第（四）项的适用范围。自 2015 年 3 月 1 日起，依《政府采购法实施条例》第 7 条区分招标与其他采购方式。此前按当时适用的法律制度在模型外核定。采购人代表及专家身份、采购人担任本单位项目专家或代理机构人员参与所代理项目评审的禁止情形、专家抽取程序、技术复杂且专业性强的竞争性谈判中的法律专家要求均另核。《政府采购法》第 85 条所列紧急采购、合作创新采购等另有适用制度的情形排除在外。结论限于三项席位数字，不判断采购结果或合同效力。此为规则核验，无缺陷登记或修法建议。[政府采购法实施条例第 7、79 条](https://xzfg.moj.gov.cn/front/law/detail?LawID=417) · [第 74 号令第 3、4、7 条](https://www.mof.gov.cn/gp/xxgkml/tfs/201401/t20140102_2510302.htm) · [合作创新采购办法](https://gks.mof.gov.cn/guizhangzhidu/202404/t20240426_3933550.htm)

---

## 《商业银行法》第 73、79 条的罚款幅度（待法学复核）

[《中华人民共和国商业银行法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_35aff5bda2374572b8eb87cafcd1541a.html)（2015 年 8 月 29 日第二次修正，10 月 1 日起施行）。[民商法清单第 1、13 项](https://github.com/lean-cn-law/lean-cn-law/issues/443)中的第 79 条只计一次。两条均规定由国务院银行业监督管理机构责令改正，有违法所得的予以没收。各自的适用前提须先独立核定。

- 第 73 条第 2 款回指第 1 款。按审慎读法，保留商业银行有列举行为且对存款人或其他客户造成财产损害的条件。四项涉及无故拖延或拒付存款本息、违规结算、非法查询或冻结或扣划存款、其他违反本法造成客户损害的行为。回指范围留待复核，迟延履行利息等民事责任另计。
- 第 79 条三项择一。未经批准在名称中使用“银行”字样（参见第 11 条第 2 款）、未经批准购买商业银行股份总额 5% 以上（参见第 28 条），或将单位资金以个人名义开户存储。这里不套用第 73 条的损害条件。

[《行政处罚法》](https://www.miit.gov.cn/zwgk/zcwj/flfg/art/2022/art_76d37c09bd594d67b80ec2aa6fababcc.html)（2021 年修订）第 28、29 条及[《国家金融监督管理总局行政处罚裁量权实施办法》](https://www.hbhr.gov.cn/ztzl/hrqhqzcfwzl/gjj/zcwj/jrfw/202410/t20241023_658023.html)（2024 年 5 月 1 日起施行）第 10–12、21、22、24–26、30 条限定了计算场景。

- 同一行为触犯多项罚款规范时须先处理择高与不得重复罚款。已核定的违法所得须有直接因果关系。没收另核合法必要支出及退赔，决定前已依法退赔的款项一般也从倍数基数排除，但行为性质恶劣、危害后果严重时有例外。基数不明或分档与倍数基数不一致时不使用本模型。
- 办法第 22 条第 1 项按 20 万、35 万元划分银行业 5 万至 50 万元档的裁量阶次。第 30 条第 5 项的“以下”不含本数限于该办法。模型对法律本身的上下限均按含本数读取。上述规定未在这两条的倍数档另设 50 万元保底上限。减轻、不罚及具体裁量另核。

运行 `lean CnLaw/Semantics/Economic/FinancialRegulation/CommercialBankFines.lean` 可复核 `fineRange`（分）。`fixed_range`、`multiple_range` 和 `range_nonempty` 核对两档及非空性。`floor_monotone`、`ceiling_drop_iff` 和 `ceiling_recovery_iff` 刻画下限、全部上限下降数对及恢复点。`boundary_witnesses` 逐一核对零和两处分界前后各一分的上下限。

---

## 两处工资与免办汇算双门槛（`CnLaw/Semantics/Economic/Taxation/AnnualSettlementThreshold.lean`）

- 《个人所得税法》（2018 年修正，`corpus/income_tax_law.md`）第 3、6、11 条及税率表一：只计工资，门槛用综合所得收入而非应纳税所得额。`twoJobs` 复用 `IncomeTax.comprehensiveTaxQuickFen`。2025 年两处均全年任职，甲每月工资 6000 元、专项扣除 1000 元，乙每月工资 4000 元、仅 12 月增发普通工资。无其他扣除、减免或收入。
- [总局公告 2018 年第 61 号第 6 条](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5194838/content.html)：假设适用普通累计预扣法。`zero_cumulative_withholding` 核验每家每月累计计税基数归零，故无需从年末零税额反推此前没有扣款。假设双方均依法申报。乙增发最多 12000 元时仍不超过本单位累计减除费用。年度计税只扣一次基本费用；整元增发下本例税款精确到分。
- [财政部、税务总局公告 2023 年第 32 号](https://www.mof.gov.cn/jrttts/202308/t20230828_3904464.htm)适用 2024–2027 所得年度；[总局令第 57 号](https://fgk.chinatax.gov.cn/zcfgk/c100011/c5238560/content.html)第 3、6、7、9 条区分汇算差额、无需办理、必须办理和扣除。`skip_iff`、`pay_iff` 仅对范围内正差额适用：收入不超过 12 万元或差额不超过 400 元即可免办。未依法预扣、存在独立申报义务、非居民或政策期外均返回范围外，不推断免税。退税申请和更正申报不建模。`one_fen_boundaries` 独立改变输入测试分界，并非同一工资轨迹。
- `cash_none_iff`：`cashAfterSettlement` 返回 `none` 当且仅当评估结果为范围外或已多缴。空值表示模型不计算该情形的现金余额，不表示余额为零。
- `net_change`、`reversal_iff`：固定其他现金流，符合时选择免办。增收 1 至 12000 整元时，相对基线变化为增收额的 90% 减 2280 元。`prepaid_cash_examples` 以足额预缴作对照，不主张改变预扣方式。未将门槛定性为立法漏洞。

---

## 《反垄断法》普通罚款上限（`CnLaw/Semantics/Economic/MarketRegulation/AntimonopolyFines.lean`）

复核经济法清单第 12、13、32、47、52 项。依据[2022 年修正文本](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_f0fae9eb3a684fc39e84d89eabfc2caa.html)（2022-08-01 起施行）。行为定性及上一年度销售额由外部核实。`amountFen` 只接受正数作比例基数，输入分、输出百分之一分，不取整。`noSales` 是已确认没有销售额，不以数值 0 或资料未知代替。`none` 表示本模型无法确定上限，不是免罚（`unresolved_iff`、`resolved_positive`）。

- 第 56 条第 1 款和[《禁止垄断协议规定》第 44 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2025/art_b480022de6d1440482d50319118efb66.html)：已实施的 10% 上限与尚未实施时可处罚的 300 万元上限交于 3000 万元；与已实施但无销售额的 500 万元上限交于 5000 万元（`art56_no_sales_crossing`）。
- 第 57 条及[《禁止滥用市场支配地位行为规定》第 41 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_fd238d3ec1284cb58a2e640255711ff6.html)未列同款无销售额定额档。清单第 32、52 项合并保留为基数问题，不支持直接推断零罚款。对第 56、57 条的正销售额比例档，`whole_fen_exists_iff` 仅检验精确区间是否容纳整分，不规定执法取整。
- 第 58 条与[《经营者集中审查规定》第 66、67、73 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_4c34a8aa4e62449ab38233bdbba172a7.html)：具有或可能具有排除、限制竞争效果的 10% 上限与无此效果的 500 万元上限交于 5000 万元。[裁量权基准（试行）第 5、6 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fldzfes/art/2025/art_0e89a4558a4744adaa2dc357b8621905.html)中，第 5 条重申无排除、限制竞争效果时的 500 万元法定上限并列明最终罚款数额的确定步骤，第 6 条规定初步罚款数额。第 62 条仅取单位，1% 与无销售额或难以计算的 500 万元上限交于 5 亿元；资料未知不触发兜底。

`crossing_order` 证明正销售额全区间次序，`crossing_cent_neighbors` 核验三个交点与前后一分。第 59 条对第 56–58 条的裁量、第 63 条特别加重、减免、没收和恢复措施不在比较内。不同事实分支之间的比较不是对同案处罚的预测。

按上述裁量基准第 11、12 条，`cappedConcentration` 只执行普通封顶步骤。假定两档封顶前的金额相同，`same_input_reversal_iff` 证明：有效果或可能有效果档封顶后严格较低，当且仅当正销售额低于 5000 万元且封顶前金额超过销售额的 10%。例如销售额 1000 万元、两档封顶前均为 150 万元时，结果分别为 100 万元和 150 万元；同为 80 万元则结果相同。第 11 条允许结合具体因素确定金额，并不保证两档输入相同。

---

## 拍卖佣金与分方返还（`CnLaw/Semantics/Economic/MarketRegulation/AuctionCommission.lean`）

[《中华人民共和国拍卖法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html)（2015 年 4 月 24 日第二次修正）。拍卖类别、约定的效力和各方依法应收金额须另行核实。模型限一次拍卖，不处理网络司法拍卖、再拍差价及行政罚款。

| 条文及核验范围 | 模型 | 定理 |
| --- | --- | --- |
| 第 9、56、57 条，普通成交双方确认未约定比例才启用双边默认上限。仅一方有约定时另一方待核。第 9 条物品单核买受人 | `basis`、`sold` | `ordinary_default`、`special_buyer_only`、`unknown_category`、`invalid_zero_price` |
| 第 56、57 条，未成交仅核委托人费用。无约定看实际合理支出，未知事项待核 | `unsold` | `unsold_priority` |
| 第 56、57、66 条，分方比较实收与成交价的 5%，外部核定应收后核算返还 | `minimum20`、`checkSide`、`settle` | `positive_iff`、`exact_at_cap`、`separate_accounts`、`minimum_sound`、`reject_excess_due`、`known_due_conservation` |

成交价和实收以分计。下界以 1/20 分表示，等于实收乘 20 减去成交价，最低为零。下界为零仍须按成交价与佣金比例成反比的原则另核，不能由单次成交反推唯一费率。确切返还只接受已核实的合法应收额，适用法定上限时还需通过上限检查。

---

## 经营所得的五级超额累进税额

[《个人所得税法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_901ca8faba104739bbf54e22483e6079.html)（2018 年修正，2019 年 1 月 1 日起施行）第 3 条第（二）项、第 6 条第一款第（三）项及[税率表二](../corpus/income_tax_law.md)。[BusinessIncome](../CnLaw/Semantics/Economic/Taxation/BusinessIncome.lean)以已核定的非负全年应纳税所得额（分）为输入，不处理成本、费用、损失核定及亏损结转。精确结果按百分之一分表示，不推断减免、预缴或取整。

- `scripts/tax_schedules.py` 从表二逐行重建分段和，交给 Lean 核对 `byBracket`。定理 `tax_eq_byBracket` 证明速算式 `tax` 与之全域相等，速算扣除数由级距和税率推得。
- `one_fen` 与 `thresholds` 检验每一分的边际税额、零值及 3 万、9 万、30 万、50 万元各端点和紧邻的下一分。`increase_bounds`、`tax_bounds`、`net_strict` 证明任意增量的税额在增量的 5% 至 35% 之间，扣除此项税额后的余额严格递增。

---

## 经营者集中达到营业额标准后，何时可以不申报

[《反垄断法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_f0fae9eb3a684fc39e84d89eabfc2caa.html)（2022 年修正，2022 年 8 月 1 日起施行）第 25–27 条和《国务院关于经营者集中申报标准的规定》[2018 年修订本](https://xzfg.moj.gov.cn/front/law/detail?LawID=282)与[2024 年修订本](https://www.samr.gov.cn/fldes/jyzjzsbxbz/art/2024/art_eb4235b9a196486c8df15c7a61d51744.html)（国务院令第 773 号，2024 年 1 月 22 日公布施行）。[ConcentrationFiling](../CnLaw/Semantics/Economic/MarketRegulation/ConcentrationFiling.lean) 的 `source_locations` 核验全国层经济法 S041 条款位置。

- 第 25 条和规定第 2、3 条。仅核验已确认构成集中、尚未实施且未收到个案申报要求的交易。按上一会计年度营业额逐家输入境内及境外金额，单位为分。控制或决定性影响、参与者范围、集团归集与去重、特殊行业计算和持有关系的主体对应由外部核定。金额相同的两行可以代表不同经营者。未核定或少于两家，`screen` 返回待核。
- 第 26 条第 1 款和规定第 3 条。全球合计超过 120 亿元或境内合计超过 40 亿元，且至少两家各自境内超过 8 亿元。三处均为严格超过（`current_iff`、`strict_member`）。两家各 20 亿元且无境外营业额，恰好 40 亿元，旧版达标、新版未达。再增加一分境内营业额，新版也达标。旧版只回测 2018 年 9 月 18 日修订至此次修订前的 100、20、4 亿元三道门槛，未推断历史程序。任意长度名单调序不改变结果，新版达标必然旧版达标（`roster_order`、`current_implies_previous`）。
- 第 27 条两项。对同一持有人的有表决权股份或资产逐家检查，参与者须覆盖其余每一家，未参与者须覆盖每一家。每项至少 50%，等于一半也符合。分母为零、持有量超过总量、比例不足或缺行均不采信该候选（`witness_iff`、`half_inclusive`、`defective_row`）。单一候选失败或情况未知时保留复核，不能据此排除其他持有人。符合条件时可以不申报，未达标调入条件并存时另核（`may_omit_iff`、`candidate_review_iff`）。
- 第 26 条第 1、2 款和规定第 3、4 条。已排除第 27 条且达标，须事先申报，未申报不得实施。未达标但有证据证明具有或可能具有排除、限制竞争效果，执法机构可以要求申报（`prior_iff`、`call_in_iff`）。缺此证据仅表示尚未显示本模型所列触发事由（`no_trigger_iff`）。不处理已发出的申报要求、调查、审查通过与实施许可。

---

## 《出口管制法》第33条最低罚款临界跳变（CnLaw/Semantics/Economic/MarketRegulation/ExportControlFineJump.lean）

原文依据：全国人大法律数据库（flk.npc.gov.cn，2020-10-17公布/2020-12-01施行）与商务部中国出口管制信息网法条页，并以仓内 `CnLawNational/S/Economic/S059.lean` Layer-1 skeleton 为锚点（`lexifina/china-law@8cfb75cfc5`）。《出口管制法》未收入 `corpus/*.md` 90 部语料；本模块依照既有先例 `CnLaw/Semantics/NationalSweepDiscoveries.lean` 从 skeleton 建模全国扫雷法律的做法处理。金额以分计。认领 [Issue #1081](https://github.com/lean-cn-law/lean-cn-law/issues/1081)。

第33条原文：“出口经营者未取得相关管制物项的出口经营资格从事有关管制物项出口的，给予警告，责令停止违法行为，没收违法所得，违法经营额五十万元以上的，并处违法经营额五倍以上十倍以下罚款；没有违法经营额或者违法经营额不足五十万元的，并处五十万元以上五百万元以下罚款。”

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 33 条下分支（没有违法经营额或者违法经营额不足五十万元）：最低罚款 50000000 分（¥50万）、最高罚款 500000000 分（¥500万）；零经营额（没有违法经营额）落此分支，¥50万–¥500万 | `minFineFen`, `maxFineFen`, `fineRangeFen` | `art33_minFine_of_below`, `art33_maxFine_of_below` |
| 第 33 条上分支（违法经营额五十万元以上，含本数）：最低罚款为违法经营额的 5 倍；临界点处最高罚款同为 500000000 分（¥500万） | `minFineFen`, `maxFineFen` | `art33_minFine_of_atOrAbove`, `art33_maxFine_of_atOrAbove` |
| 临界跳变算例：经营额 49999999 分（¥499,999.99，不足50万元）最低罚款 50000000 分（¥50万）；恰达 50000000 分（¥50万，五十万元以上含本数）最低跳至 250000000 分（¥250万，5倍）；再 +1 分跳增 200000000 分（¥200万） | `minFineFen`, `maxFineFen` | `art33_cliff_concrete`, `art33_minFine_jump_at_threshold`, `art33_minFine_below_lt_at_threshold` |
| 一致性/不变量：最高罚款两侧均为 500000000 分（¥500万）不跳变，最低罚款整体单调不减（断崖/不连续，非倒挂） | `minFineFen`, `maxFineFen` | `art33_maxFine_step_bound`, `art33_minFine_mono` |
| 修法补丁：分界线对齐至10万元（10000000分）时 5 倍恰等于50万元下限，单步增量恒≤5分；≥50万元区间补丁与现行一致 | `patchedMinFineFen` | `art33_patchedMinFine_step_bound`, `art33_patched_agrees_atOrAbove_threshold` |
| `Option` 口径：`inScope` 为假时 `fineRangeFen` 返回 `none`，schema 外情形不静默归零 | `fineRangeFen` | `art33_fineRange_none_iff` |

**定性：** `legislativeDefect` 候选（算术断崖），对应全国300部语义扫雷留存项 `e0120b2694c9`（`CONFIRMED_HIGH` 双模型共识），**待法学复核**；本模块不新增 `SEMANTIC_FAULTS`/核心缺陷登记。

**建模边界：** 仅第33条；第34–37条同型条款留后续。出口经营资格与违法经营额的认定属外部事实，分别以 `inScope`、`turnoverFen` 输入给出（`fineRangeFen` 的 `Option` 口径：`false`→`none`）。

---

## 同一条个人信息处理链中，哪一环还缺同意或评估？

[个人信息保护法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f374e8245320413181742e6d1baf4366.html)（2021 年 11 月 1 日起施行），对照[个人信息保护合规审计管理办法](https://www.cac.gov.cn/2025-02/14/c_1741233507681519.htm)（2025 年 5 月 1 日起施行）附件第 5–8 项。[模型](../CnLaw/Semantics/Economic/PersonalInformation/HandlingChain.lean)限境内一般个人信息，不涉及公开、跨境或告知豁免。角色、事实、证据完整性和适用的法律基础由外部核实。每次处理分别归类，同一业务涉及多项行为就逐环核验。

- 第 20 条第 1 款。两个以上处理者共同决定目的和方式时，核对各自权利义务约定（`joint_iff`）。约定不限制个人向其中任何一方行使权利，不在此认定侵权或连带责任。
- 第 21、59 条。委托条款须覆盖目的、期限、方式、种类、保护措施及双方权利义务等。另查监督、按约处理、安全与协助、转委托的处理者同意。合同不生效、无效、被撤销或终止时，返还或删除后仍有留存也不满足（`mandate_iff`、`retained_copy`、`no_authority`）。
- 第 13 条第 2 款、第 22–23 条。合并等承继转移核对接收方名称或姓名、联系方式告知及义务延续。向其他处理者提供还要告知目的、方式和种类，核对在原范围内处理及提供时的单独同意。若接收方拟变更目的或方式，另查重新同意，原先的单独同意不能替代。两次各按其法律基础判断，第 13 条第 1 款第 2–7 项事由已确认时该次免同意，基础未明则待核（`permission_iff`、`succession_iff`、`provision_iff`、`separate_not_renewal`）。不判断新范围的其他义务。
- 第 55 条第 3 项、第 56 条。委托与提供均须事前评估并记录，其他触发事由另行输入。核对合法正当必要性、权益影响及安全风险、保护措施三方面均有评估。已届满的留存窗口按报告与记录各自实际完整保留的周年核验（`assessment_iff`、`short_retention`）。例如两者各三年通过此项，报告两年、记录四年仍有缺项。
- `chain_iff`、`chain_gap_iff`、`chain_review_iff` 对任意非空链证明，已确认的缺项优先，其余情形中任一环待核则全链待核。仅在所查项目全部满足时返回 `met`。[网络数据安全管理条例](https://app.www.gov.cn/govdata/gov/202409/30/520076/article.html)（2025 年 1 月 1 日起施行）第 12、14 条的网络数据义务另核，不能据此推出整体合规。

---

## 经营者集中申报标准的两版对照

《国务院关于经营者集中申报标准的规定》第三条第一款第一、二项。[2018 年修订本](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=282)与[2024 年修订本](https://www.samr.gov.cn/fldes/jyzjzsbxbz/art/2024/art_eb4235b9a196486c8df15c7a61d51744.html)分别按 2018 年 9 月 18 日和 2024 年 1 月 22 日的文本比较。

- `CnLaw.Semantics.MergerNotification` 按已去重、核定的上一会计年度营业额逐人计数。`rejected_iff` 刻画输入缺口，`one_participant_insufficient` 核对共同人数条件，`boundary_iff` 核对两项合计门槛的等号与一分差额。
- `raising_thresholds`、`no_new_trigger` 和 `exits_iff` 分别证明提高门槛的单调性、两版达标集合的包含关系和退出条件。`CnLaw.AdminVersionRegression.v2018_matches` 与 `v2024_matches` 将两组参数接到镜像证书。2024 年版第四条规定的另行申报要求需单独判断。

---

## 新能源乘用车的两期购置税优惠何时触顶

[《车辆购置税法》](https://www.mof.gov.cn/zhengwuxinxi/caizhengxinwen/201901/t20190102_3112026.htm)（2019 年 7 月 1 日起施行）与[财政部、税务总局、工业和信息化部公告 2023 年第 10 号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5207352/content.html)第一至三项。[NevPurchaseRelief](../CnLaw/Semantics/Economic/Taxation/NevPurchaseRelief.lean) 的 `source_locations` 核验全国层经济法 S054 的条款位置。

- 法第 3–7 条、第 9 条第 2 款。限在境内首次购买自用、设驾驶座、人民币计价、未叠加其他优惠的应税新能源汽车。已征税车辆、直接进口自用和明显偏低需核定的价格不在范围内。普通购买按实际支付给销售者的全部价款扣除增值税。公告第二项的换电路径要求符合换电标准、有换电服务保障，车辆与动力电池分别核算并分别开具发票，直接取不含动力电池的机动车销售统一发票所载不含税价。两路计税价格相同时计算一致（`ordinary_spec`、`swap_spec`、`equal_bases`）。
- 公告第一、三项。按有效购置凭证的开具年份区分 2024–2025 年和 2026–2027 年，两期均覆盖首年 1 月 1 日至末年 12 月 31 日（`period_spec`）。外部须核实对应日期的车型技术资格、目录、减免税标识与适用的换电模式标识。目录过渡和撤销参见[2023 年第 32 号公告第二项](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5217984/content.html)与[2025 年第 24 号公告第四项](https://fgk.chinatax.gov.cn/zcfgk/c100013/c5243525/content.html)。模型不推定旧目录资格自动延续。年份越界、未完成核验、座位为零、计税价格非正或换电分票条件不全时，`assess` 留待复核，不据此全额征税（`review_iff`）。
- 公告第一项。车辆按设计、制造和技术特性主要载运乘客及其随身行李或临时物品，且含驾驶员最多 9 座，才适用新能源乘用车限额（`passenger_spec`）。先按 10% 计算税额，前期免征，每辆乘用车免税额至多 3 万元。后期减半，每辆乘用车减税额至多 1.5 万元。其他符合条件的新能源汽车享受相应优惠，不加这两项限额（`nonpassenger`）。
- 价格按分输入，税额的固定分母为 20，单位为 1/20 分，不引入征收舍入规则。两期乘用车优惠都在计税价格 30 万元时恰好触顶（`cap_reached_iff`）。价税合计 45.2 万元、其中增值税 5.2 万元，计税价格 40 万元。符合条件的 9 座乘用车前期应纳 1 万元、后期 2.5 万元。若为符合条件的 10 座车，后期应纳 2 万元。同价同类且两期均符合资格时，优惠额减半，后期增加的税额恰等于后期优惠额（`period_difference`）。固定期间和分类，计税价格每增加一分，应纳税额增量在零至 1/10 分之间，跨过触顶点也成立（`one_fen_step`）。

---

## 《旅游法》包价旅游合同的五组规则

适用《中华人民共和国旅游法》2018 年 10 月 26 日第二次修正本。先按第 111 条第（三）、（四）、（六）项核定合同与主体，并核定个案适用的法律版本。第 35 条本身涵盖旅行社组织、接待旅游者的活动，本专题取包价旅游子域。全国库经济法第 45 号的结构与规范层已有上述条款，本模块补充可执行核验。[市场监管总局全文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html) · [Lean 模型与算例](../CnLaw/Semantics/Economic/Tourism/PackageTourContract.lean)

| 规则与全国库锚点 | Lean 核验与适用边界 |
| --- | --- |
| 第 35 条第 2、3 款 · `cn_05_045#art35` | `assessArrangements` 分别要求针对指定购物场所或另行付费项目的双方协商一致或旅游者要求，且该安排不影响其他旅游者行程。第 1 款或第 2 款的违规及其与本笔请求的关联由外部核定。第 1 款涉及购物的违规可以关联货物退货请求。`shoppingRemedy` 区分办理退货并先行垫付退货货款与退还另行付费项目费用，并按核定截止日和截止时刻判断。`arrangement_exception_iff`、`shopping_last_day`、`shopping_after_last_day` 刻画例外与期限。 |
| 第 63 条第 1–3 款 · `cn_05_045#art63` | `shortfallNotice` 以未达约定人数致不能出团为前提，检查境内至少提前 7 日、出境至少提前 30 日通知。通知规则的结果只反映期限是否满足，解除是否生效另行核定。`shortfallDelegation` 要求取得该旅游者书面同意，组团社对旅游者负责，受委托旅行社对组团社负责。旅游者不同意时可解除。`shortfallRefund` 以确因人数不足解除为前提，全退已收费用。第 63 条与第 65 条共用解除原因分类，从人数不足解除进入全额退款规则（`other_grounds_exclude_deduction`）。`notice_threshold`、`delegation_allowed_iff`、`shortfall_full_refund` 核对三项规则。 |
| 第 64 条 · `cn_05_045#art64` | `transferRefusal` 以已核定的旅游者拟将自身包价旅游合同权利义务转让给第三人为前提，按行程开始前和已核定的正当理由判断不得拒绝的条件。已经发生的有效行前转让若有因果明确的增费，`transferCost` 给出旅游者和第三人承担的总额。`allocation_conserves` 检查拟议金额合计，具体分担比例另行确定。 |
| 第 65、68 条 · `cn_05_045#art65`、`cn_05_045#art68` | `voluntaryRefund` 核验行程结束前已查明确属第 65 条主动解除后应退的余额，扣除已核定为必要且可扣的费用。`voluntary_refund_iff` 给出退款成立条件和金额守恒。`returnAssistance` 核验行中解除后的返程协助，目的地是出发地或旅游者指定的合理地点。`agencyReturnCost` 另按导致解除的原因核验旅行社的费用负担。第 67 条等其他解除事由不进入第 65 条扣费路径。原因未明时返程费用待核，已查明其他原因时本款的旅行社支付规则范围外。 |
| 第 70 条第 1、2 款 · `cn_05_045#art70` | `breachGround` 核验不履行或不符合约定的违约基础，`damageGround` 核验因该类违约造成的人身损害或财产损失的赔偿基础。各自按对应事项核定旅游者自身原因。`additionalClaim` 要求具备履行条件、经旅游者要求仍拒绝履行、拒绝造成严重后果，且针对本项的自身原因排除不成立。`additional_range_iff`、`additional_bounds` 刻画一倍至三倍的含端点请求区间，具体赔偿额由裁判确定。 |

日期输入是同一时区、同一核定公历的连续正序数日。第 35 条以行程结束日为基准，次日计第 1 日。案例假设按《民法典》第 201、203、204 条所示口径核定末日及截止时刻。对于 2025 年 4 月 2 日结束的行程，第 30 日为 5 月 2 日。若个案适用假期顺延，则截止日为 5 月 6 日。截止日的时刻证据缺失或日历资料缺失时待核。行程结束同日的请求一律留待另行核对具体时刻及适用依据。第 63 条先核定境内或出境类别，再按有效通知日期与预定出发日期比较自然日差。类别不明时待核。[《民法典》第 200–204 条](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [国务院办公厅 2025 年节假日通知](https://www.gov.cn/zhengce/content/202411/content_6986382.htm)

最高法《审理旅游纠纷案件适用法律若干问题的规定》按法释〔2020〕17 号修正，自 2021 年 1 月 1 日起施行。第 10 条涉及旅游经营者转让业务，第 11 条涉及旅游者行前合理期间、合同性质及约定、转让效力，还有因转让增费或减费的请求。第 6 条的格式条款审查仍需单独核对。第 12 条涉及退还未实际发生的费用及支付合理费用，必要费用及其证据由外部核定。第 20 条第（一）项的拒绝购物或项目而被增收费用、第 15 条的未完成服务项目合理费用及欺诈赔偿、第 17 条的自行活动提示与救助，以及第 8、18 条所涉自身行为，均有各自要件。此处只核验表中法条给出的具体规则。法条用语的个案认定、适用法及特别规则、其他救济、裁判责任分配和第 67 条的独立专题均另行处理。[最高法修正后全文](https://www.court.gov.cn/fabu/xiangqing/282621.html)

金额用整数分。`pending` 表示必要事实待核，`invalid` 表示模型输入异常，`outside` 表示该项规则范围外，`applies` 承载本项核验结果。必要费用超过已收款时标记异常，另行核定费用请求。第 70 条金额按已核定的正数旅游费用计算，零值交回核定。本专题属于规则核验。

---

## 十八税种注册表、规则效期窗、发票与税收征管程序纯内核建模

《中华人民共和国税收征收管理法》（2015 年 4 月 24 日修正，全国库定位 `cn_05_012` / `CnLawNational.S.Economic.S012`）第 21、25、27、31、32、51、88 条与《中华人民共和国个人所得税法》（2018 年修正，语料 `corpus/income_tax_law.md`）第 2、6、11 条，对应纯内核重构模块 `CnLaw/Semantics/Economic/Taxation/PeerTaxAdministration.lean`（基于 MIT 开源项目 [`hrf666666/china-tax-lean`](https://github.com/hrf666666/china-tax-lean) 深度重构，彻底剥离上游 Mathlib/`ℚ` 依赖，保留完整上游署名与 `NOTICE` 许可声明）。`sources_exist` 核验《个人所得税法》第 2、6、11 条在仓内逐字语料中的存在性；本模块与既有 `IncomeTax.lean`、`ComprehensiveIncomeReconciliation.lean`、`TaxRecovery.lean` 及增值税系列正交互补。

- **十八税种目录与规则效期窗门禁**。准确区分现行 14 部全国人大税法（`.enacted`）与 4 部国务院暂行条例（`.administrative`：消费税、房产税、城镇土地使用税、土地增值税），证明 18 税种无重复、完备覆盖且与注册表一一对齐（`taxKinds_complete_and_nodup`、`every_taxKind_in_allTaxKinds`）。半开效期窗 `[effectiveFrom, effectiveTo)` 强制拦截草案、已废止规则、过期规则及起止倒置窗口进入现行计算（`activeOn_iff`、`ruleUsable_iff`、`draft_and_retired_never_usable`、`expired_window_not_active`、`inverted_window_never_active`）。
- **纯整数半入舍入、含税价拆分与发票状态机**（《税收征收管理法》第 21 条）。以纯自然数公式 `(2 * num + den) / (2 * den)` 实现精确半入取整并防御除零（`roundHalfUpDiv_none_iff`、`roundHalfUpDiv_exact_multiple`、`roundHalfUpDiv_exact_half_rounds_up`）；证明任意含税总额按万分比税率拆分为不含税额与税额后精确守恒（`splitTaxInclusiveFen_conserved`）。发票状态机证明红冲与作废均为终止吸收态、草稿不得绕过开具直接红冲或作废（`invoice_terminal_absorbing`、`invoice_draft_must_issue_first`）。
- **延期缴税上限、申报状态机与滞纳金临界定理**（第 25、27、31、32、51 条）。证明第 31 条第 2 款延期缴纳税款须经省级批准且最长不得超过 3 个月（`payment_extension_valid_iff`、`payment_extension_rejects_over_three_months`）；申报状态机证明税务检查终态不可逆且退税仅能从已缴款态触发（`filing_audited_terminal`、`filing_refund_requires_paid`）。第 32 条按日万分之五滞纳金以精确 `1/10000 分` 计量，证明零边界、单调性、天数可加性（`lateFee_zero_boundaries`、`lateFee_monotone`、`lateFee_additive_days`），并证成满 2,000 日达本金 100%、超 2,000 日突破本金的精确阈值（`lateFee_principal_threshold_2000_days`），客观呈现其与《行政强制法》第 45 条第 2 款上限规则的实务衔接边界。
- **第 88 条双轨税务争议救济与个税专项附加扣除证据门**（征管法第 88 条、个税法第 6、11 条）。严格区分第 88 条第 1 款纳税争议（须先缴税及滞纳金或提供担保、且须行政复议前置不可直接起诉：`art88_tax_dispute_requires_pay_or_guarantee`、`art88_tax_dispute_forbids_direct_litigation`）与第 88 条第 2 款处罚/强制/保全争议（可直接复议或直接起诉：`art88_non_tax_dispute_allows_direct_remedies`、`art88_closed_terminal`）。专项附加扣除证据门对缺失备查资料或存在重复扣除的情形显式返回 `none` 拒绝静默归零（`deduction_gate_none_iff`、`deduction_gate_sum_when_verified`）。

---

## 《个人信息保护法》第五十七条的两类通知

[官方全文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f374e8245320413181742e6d1baf4366.html)（2021 年 8 月 20 日通过，2021 年 11 月 1 日起施行）。[Lean 模型](../CnLaw/Semantics/Economic/PersonalInformation/PiplIncident.lean)以本法适用为前提，对同一处理者、同一事件和一名相关个人核验。事件是否可能发生、补救是否立即、已采取的措施能否有效避免危害及部门判断均由外部认定。模型不设通知时限，也不判断其他规范的报告义务。

- 第一款。泄露、篡改、丢失可并存，任一已发生或可能发生即触发立即补救和通知履行个人信息保护职责的部门（`trigger_iff`、`fixed_duties`）。三者均无时本条不设要求。
- 第一款第一至三项。对发给部门和个人的通知分别核对信息种类、原因、可能危害，处理者采取的补救措施、个人可以采取的减害措施，以及处理者联系方式（`complete_iff`）。模型对选择发出的本条通知也核对内容。
- 第二款。有效防害时可省略个人通知。部门认为可能造成危害时有权要求通知，实际依法要求后不能再省略（`omission_iff`、`order_changes_result_iff`）。比较的是同一响应在两种条件下是否满足要求，不追溯评价先前行为。

---

## 证券公开发行的累计人数与员工持股排除

[证券法](https://jiangsu.chinatax.gov.cn/art/2019/12/28/art_23636_1529.html)（2019 年修订，2020 年 3 月 1 日起施行）第 9 条，对应全国骨架 `cn_03_013#art9`。[PublicOffer](../CnLaw/Semantics/Economic/FinancialRegulation/PublicOffer.lean) 限已核定适用本条和注册制实施范围、阶段的证券发行。以下为规则核验。

- 第 2 款第 2 项。特定对象累计人数取去重后的正整数。确定依法适用员工持股计划排除的人数与待核人数互不重叠，合计超过总人数时退回核对（`inconsistent_iff`）。设总人数为 t、已排除 e 人，另有 u 人待核。若其中最终排除 k 人，计入人数为 t − e − k。对 0 至 u 的所有 k 都超过 200 人时，人数依据成立。都不超过时，该项不成立。两端跨过门槛时待核（`all_above_iff`、`all_at_most_iff`、`review_witnesses`）。累计范围、去重及计划合法性等须另行核实。
- 第 2 款第 1、3 项。向不特定对象发行，或有法律、行政法规规定的其他公开发行依据，均可独立命中。只有对象均特定、人数依据不成立且排除其他依据时，才输出非公开（`unspecified_public`、`other_public`、`nonpublic_iff`）。矛盾数据先核对，待核与矛盾均不输出最终检查结果。
- 第 1、3 款。公开发行须符合法定条件并依法向有权机关报经注册，两项分别提示（`registration_required`、`public_conditions`）。已定为非公开时，广告、公开劝诱、变相公开任一方式均触发禁令（`nonpublic_ban`）。方式本身可能影响对象事实的认定，需在分类前复核。无提示不构成发行许可。

---

## 同期专票进项和存货进项转出联算

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 16、22 条；[税务总局公告 2026 年第 24 号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5254020/content.html)附件 2 主表填写说明第（六）至（八）项和附列资料（二）。仅接入已确认适用 2027 年起正式新表的一般项目；核对期初、销项、专票、转出和主表的纳税人及所属期标签，并复算已填的 0B02、0B04。期初余额使用本期归属标签，而非上期申报键；标签真实性、转出及抵扣资格、期初来源、资料完整性、0B11 减征及 0C01 预缴须外部核实；不扩张底层规则。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatCreditReconciliation.lean) · `accepted_iff`、`mismatched_evidence_refused`

---

## 普通内销货物纳税时点与月季归期联算

[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)第 28 条第 1 款第 1 项、第 30、38 条；[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)第 39、43 条。将已覆盖的全额普通内销货物纳税时点按自 2026 年 1 月 1 日起的民用日序转换为公历日期，传给已核定的完整公历月或季归期规则。保留触发依据，只输出期满后第 15 日未顺延基准，不认定实际期限、逾期或特殊场景。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatTaxPointFiling.lean) · `accepted_iff`、`unknown_period_refused`

---

## 外币不含税销售额折合人民币：增值税法第 18 条

依据自 2026 年 1 月 1 日起施行的[增值税法第 18 条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)和[实施条例第 17 条](https://szs.mof.gov.cn/zhengcefabu/202512/t20251230_3980881.htm)。仅核验已确认适用一般计税的单笔正向普通境内销售，不含税金额限美元、欧元和日元。外部确认销售额发生日（不从开票日或纳税义务日推定）、同一纳税人持续有效且未改变的既有取价方式，以及对应日有效的人民币汇率中间价。取价日是销售额发生当日或当月 1 日。条例规定确定折合率后 12 个月内不得变更；本模型只核验沿用同一方式，不计算锁定期的法定届满日或批准改选。报价统一为每一外币主单位对应的人民币元，不推定节假日补价。折算与销项要求能精确用分表示，销项复用已有价税拆分，不自动舍入、不判定适用税率、不填写申报表。[Lean](../CnLaw/Semantics/Economic/Taxation/VatForeignCurrency.lean)

---

## 不属于应税交易：增值税法第 6 条四类情形

依据[增值税法第 6 条及第 38 条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)，仅核验适用日期已确认且不早于 2026 年 1 月 1 日的一项事实。核验四项：员工为受雇单位或雇主提供取得工资、薪金的服务；收取行政事业性收费或政府性基金；依法被征收或征用而取得补偿；取得存款利息。雇佣关系、支付性质、收费或资金的法定类别、征收征用依据与因果、存款及利息性质均由外部核实，不从名称推定。不拆分混合款项，也不处理未核事实或旧制过渡。不命中不推出应税；本模块不判免税、零税率或进项能否抵扣。[实施条例第 15 条第 1 项](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)的代收销售额排除与代理方自己的服务费不在这里处理。[Lean](../CnLaw/Semantics/Economic/Taxation/VatOutsideTaxable.lean)

---

### 第 3 条：纳税人与交易入口

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 同一主体和交易的事实已核实；普通有偿销售须已核定境内且排除第 6 条情形，进口货物独立进入。不判视同交易、计税方法或税额。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatTaxpayerEntry.lean)

---

### 第 9 条：小规模资格与登记

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 普通境内企业的核实年销售额以 500 万元为界；恰等于仍在限内。区别可登记和已生效，不从资格直接推出免税。年销售额滚动口径及登记程序见[税务总局公告 2026 年第 2 号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5246538/content.html)。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatTaxpayerScale.lean)

---

### 第 15 条：境外单位或个人在境内发生应税交易的扣缴主体和金额

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 境外单位或个人发生已核实的普通境内应税交易，按国务院规定委托境内代理人申报缴税时走代理路径；确认例外不成立才由购买方扣缴，代理事实不明不默认扣缴。购买方金额仅接受已核定的不含税人民币销售额和适用的 6%、9%、13%，正整分，不取整。无金额输出不等于零税额。条例第 35 条第 2 款仅是向自然人出租境内不动产的具体情形，不用于判定一般代理资格。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatCrossBorderWithholding.lean)

---

### 第 19 条：视同应税与非货币销售的市场价

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 同一主体、交易与时点的正整分市场价须已核实；仅支持已确认的视同交易或全非货币销售。没有市场价不填零，混合对价及核定不在范围。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatMarketSalesValue.lean)

---

### 第 17 条：销售对价与代收款项

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 核对同笔交易的完整清单和总额，分别处理已核实的货币及非货币对价、单列增值税及条例所列代收项目。不自行估价或核定。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatSalesConsideration.lean)

---

### 第 10 条第（四）（五）项：出口与跨境零税率

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 普通实际出口、列举的跨境服务和技术转让分别检查法定和适用期政策证据。零税率不等于免税或已获退税。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatStatutoryZeroRate.lean)

---

### 第 20 条：核定权限及方法顺序

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 分开核定权限、机关实际决定和候选方法。前序方法确认不可用才下移；证据缺失不跳级。组成法仅覆盖核实适用的 10% 成本利润率。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatSalesAssessment.lean)

---

### 第 24 条第（三）项：古旧图书与自然人自用旧物

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 向社会收购的古书或旧书，与自然人出售本人用过的物品，是两条独立路径。只核对该免税项目，不判断最终免税。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatUsedGoodsExemption.lean)


### 第 24 条第（八）项：学历教育与勤工俭学

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 分别核对已确认的学校学历教育服务和学生勤工俭学服务。学校、学生身份和服务事实由外部核实，不将培训或普通兼职直接认作本项。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatEducationExemption.lean)

---

### 第 26 条：兼营优惠项目单独核算

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 按同一纳税人、年度、期间和项目核对独立证据。已确认未单独核算只阻断相应项目，缺证或重复不作结论；不判断其他优惠资格或税额。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatPreferenceSeparateAccounting.lean)

---

### 第 27 条：放弃优惠及 36 个月限制

依据[增值税法](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5237365/content.html)及[实施条例](https://fgk.chinatax.gov.cn/zcfgk/c100010/c5246349/content.html)。 适用路径、同一优惠、放弃和起始期间由外部核实；仅在证据已确定的范围检查 36 个月限制。小规模例外不自动恢复优惠。 [Lean](../CnLaw/Semantics/Economic/Taxation/VatPreferenceWaiver.lean)

---

## 中小企业采购款的五项核验

[《保障中小企业款项支付条例》](https://www.mee.gov.cn/zcwj/gwywj/202503/t20250325_1104643.shtml)（国务院令第802号修订）第37条规定自2025年6月1日起施行。全文见 `corpus/sme_payment_regulation.md`。按第2、3条，先用 `CnLaw.SmePayment.classifyScope` 核对货物、工程、服务采购的买方和境内依法设立的中小企业供应商。企业规模以订约时为准，划型、主动告知和新旧法适用由外部核定。以下各项只用于已确认适用本版的境内普通采购。第36条团体组织参照适用、军队采购及其他特别规定另核。

- **第9、10条（#1255）**。`SmePayment.checkPaymentTerms` 以交付为常规起点。机关、事业单位无另约30日，另约至多60日。大型企业无另约60日，另约须按行业规范、交易习惯判断合理性。第9条第3款及第10条第2款的特别规定优先。按第9条第4款，约定进度、定期等结算取双方确认金额日。约定交付后检验或验收合格才付款的，取合格日，核实买方拖延则取约定检验或验收期限届满日。期限是否明确合理、起点竞合及第7条一般要求须另核。模型区分大型企业收款前提和按第三方付款进度比例支付两类禁止约定，机关、事业单位相似条款单列复核。
- **第14、15条（#1256）**。`SmeBalance.assessBalance` 汇总已到期、已核实付款归属的无争议明细。空表合计零，超付不跨项抵扣，争议影响其他履行时停止汇总。`independent_dispute_amount_irrelevant` 覆盖任意位置的独立争议项。法定代表人或主要负责人变更、内部付款流程不能作为拒付或迟延理由。等待竣工验收备案或决算审计，未约定时不得据此迟延，有约定仍核效力和适用。
- **第16条第2款（#1257）**。`SmeFinancing.assess` 限应收账款融资，从中小企业提出确权请求起算30日。合同、应收账款、请求三项标识共同关联确认记录。记录缺失和已证实尚未确认分开，关联不清须标记历史不完整。`assess_perm` 与 `unrelated_records` 分别证明顺序和其他请求记录不改变结论。
- **第17条（#1258）**。`SmeInterest.assess` 对本金不变的已核定迟延期间，按订约时一年期贷款市场报价利率（LPR）核对约定年利率。以有理数基点交叉相乘。仅确认未约定时，以分计的本金乘迟延日数再乘5，结果单位为万分之一分。低于下限不补定利率。证据不全、零本金或零日数均不产生正额计算。
- **第24条、第25条第1、2款（#1259）**。`SmeComplaint.assess` 分别从正式受理、处理部门收到材料起算10个工作日和30日。情况复杂或有其他特殊原因，经部门负责人批准才可适当延长，按批准日数核验，总处理期限至多90日。核对结果形成、书面反馈投诉人、反馈受理部门三项证据，后者不加书面要求。受理资格、合同关系、部门权限、转交程序及督办另核。

付款和确权的日期核验仅覆盖从次日起连续计日、末日计入的情形。参见[《民法典》第201、203、204条](https://www.court.gov.cn/zixun/xiangqing/233181.html)。含起日等其他计期约定另行复核，不输入上述日期函数。日历、顺延和截止时点由外部核定。投诉程序分别输入两套已核定日历，不用转交日推定收件日。反馈早于结果形成，或截至反馈当日仍未形成结果，保留原始证据并报告冲突。第25条第2款的处理末日上限为第90日。核定日历给出更晚末日时交复核，不能直接套用民事期间规则。

[法释〔2024〕11号](https://www.court.gov.cn/zixun/xiangqing/441281.html)自2024年8月27日起施行，第一项援引当时条例第6、8条。其第二项涉及大型企业第三方付款前提条款认定无效后，由法院结合个案确定付款期限和违约责任，并规定利息处理。该分支整体排除，既不套用第17条缺省日息，也不将批复中的计息规则移作普通低利率约定的替代标准。

---

## 招标投标法实施条例中的金额、主体和期限

本组采用司法部[《中华人民共和国招标投标法实施条例》](https://xzfg.moj.gov.cn/mobile/law/detail?LawID=339)（国务院令第 613 号，2012 年 2 月 1 日起施行，2019 年 3 月 2 日第三次修订文本）。本节按经济法中的市场监管规则核验六个问题，仅适用该版本。适用范围已核定，排除特别行业规定和第 83 条所指另有规定的政府采购货物、服务招标。文件均在 `CnLaw/Semantics/Economic/MarketRegulation/` 下。

- **第 26 条第 1 款、第 58 条**（`TenderAmounts.lean`）。招标文件要求交纳时，投标保证金上限取项目估算价的 2%，履约保证金上限取中标合同金额的 10%。按分向下取整，`maximum_iff` 和 `checked_boundary` 证明最大值可交、再加一分超限。估算价 1,000 万元、合同额 800 万元时，两上限分别为 20 万和 80 万元，90 万元履约保证金超限。区分未要求、要求待核和基数待核。未核验有效期、账户或行业绝对限额。
- **第 27、50 条、第 51 条第 5 项**（`TenderAmounts.lean`）。仅对已核定成本和文件载明或依其算法确定的最高限价作严格比较。成本 80 万、限价 100 万时，两端均不触发，分别向外一分即触发。标底及其浮动区间不影响判断（`price_reference_irrelevant`）。未设限价与证据不全分开处理，一项确定命中即足以否决（`rejection_cases`）。禁止设置的最低限价不能代替成本。
- **第 35 条，对照第 31 条、第 57 条第 2 款**（`TenderSecurityReturn.lean`）。同一已提交投标按共同本地午夜起算的秒数比较，每日 86,400 秒。已收款且截止前收到书面撤回通知才启动本项五日退款核验，截止后撤销可退也可不退（`withdrawal_due_iff`、`discretion_iff`）。恰逢截止、行为与时点不符、证据待核及未收款分别处理。收件次日起算须在模型外核定，末日须由核定日历给出并计入合法顺延。末日退还及时，次日逾期（`refund_boundary`）。排除独立不退事由。终止招标和正常签约的退还及利息另依各条处理。
- **第 37 条第 2、3 款**（`TenderConsortia.lean`）。使用完整案卷、稳定标识、每标一条。接受联合体且进行预审时，核对已关联的预审和投标成员集合，排列无关，增减或更换成员使其投标无效。组建时点另核。另查同一项目成员单独参投或参加其他联合体，相关投标均无效（`both_affected`），不波及无关投标。按项目识别，区别于同一标段的单位关联限制。`affected` 只列确认命中者，身份不明等情况另查 `assessment`。
- **第 19、36 条、第 44 条第 2 款**（`TenderOpening.lean`）。限首次招标的同一独立开标单元，分别开标的标段不合计。预审通过不足三人即应重新招标。进入开标检查后，从完整记录中排除未通过预审、迟到或密封不合要求的文件，剔除已撤回记录（`withdrawn_not_counted`），按核定已接收且截止时仍参投的主体去重，联合体计一个主体。四人通过而仅两人参投仍不得开标且应重新招标。恰三人未触发本限制，重复记录不能凑数（`opening_threshold`、`duplicate_record`）。待核记录保留待核。排除评标后的有效投标数和重新招标例外。
- **第 22 条、第 44 条第 3 款、第 54 条第 2 款、第 60 条**（`TenderComplaint.lean`）。资格预审文件、招标文件、开标均须先异议。评标结果的本项前置限依法必须招标项目。未提出或提出不合要求均未满足前置。文件异议的提前量、开标现场提出、公示期内提出等已纳入外部核定的合法性事实。其他事项仅查十日期限，不扣异议答复期。从知道或应知次日起算须在模型外核定。逐日计至投诉日，仅排除已核定可扣的答复日期，区间左闭右开，重复、重叠、拆分均不多扣（`same_coverage`、`duplicate_period`、`split_period`）。先计四日，扣三日，再计六日恰满十日，次日超期。假定主体、管辖、明确请求与证明材料符合要求，无其他顺延。未答复的争议起止留待认定，排除受理后处理期限。

工程建设项目另对照《工程建设项目招标投标活动投诉处理办法》（第 11 号令）第 7 条第 2 款、第 9 条。按[国家发展改革委等九部门 2013 年第 23 号令](https://www.ndrc.gov.cn/xxgk/zcfb/fzggwl/201303/t20130325_960758.html)（2013 年 5 月 1 日起施行）[附件 2 第九部分第 175、182 项](https://www.ndrc.gov.cn/xxgk/zcfb/fzggwl/201303/W020200416459037670824.pdf)，十日内提出书面投诉，依法提出异议的答复期间不计入。须先异议时应附异议证明，是否随附另核。上述两项未单独规定首日计入与否。模型只核验异议前置和期限，不决定受理。

## 政府采购中的金额、同品牌筛选和救济程序

以下模块位于 `CnLaw/Semantics/Economic/MarketRegulation/`，均在适用版本及普通政府采购范围已经核定的前提下检查单项规则。

### 添购与追加

[《中华人民共和国政府采购法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_47b5807c40c040368eb5f13b489d6c43.html)（2003 年 1 月 1 日起施行，2014 年 8 月 31 日修正文本）第 31 条第 3 项、第 49 条对应 `ProcurementAdditions.lean`。排除第 85、86 条等特别情形。

- 单一来源添购仅限货物或服务，因原项目一致性或服务配套要求而须继续向原供应商采购。履行中追加可包括工程，须有实际需要、标的相同、其他条款不变，并与原供应商协商一致（`art31_passed_iff`、`art49_passed_iff`）。
- 同一原合同下按两条路径分别汇总截至核验时点的全部应计流水，以分计。原额 100 万元，6 万加 4 万恰达 10%，再加一分超限。分笔和排序不改变上限判断（`cap_split`、`art31_order_invariant`、`art49_order_invariant`）。仅 5% 也不能弥补换供应商或改变其他条款。原额为零、空流水和零额条目作为模型输入异常处理。未推定两项额度可相加，未判断审批或合同效力。

### 同品牌筛选

[《政府采购货物和服务招标投标管理办法》](https://www.mof.gov.cn/gp/xxgkml/tfs/201707/t20170718_2652766.htm)（财政部令第 87 号，2017 年 10 月 1 日起施行）第 31 条第 1、2 款对应 `ProcurementSameBrand.lean`。限同一合同单一产品货物招标，品牌及资格、符合性审查结果已核定，无政策性报价调整。报价取依第 54、59 条完成必要算术修正并经投标人确认的核定适用金额，未确认导致的无效另核。投标人身份重复时提示核查。

同品牌甲乙均通过两项审查，报价 90、100 元，得分 85、92。最低评标价法下甲参评，乙投标无效。综合评分法下本组按一家计算，乙获推荐资格，甲不列为中标候选人（`losing_bid_effects`）。同价或同分并列时由采购人或其委托的评标委员会依招标文件确定一人，未规定时随机抽取，模型保留待决。输入排序不改变选择，其他品牌不影响本组候选集合（`selection_order_invariant`、`other_brand_unchanged`）。不核算法定总家数、认定多产品核心品牌或确定中标人。

### 质疑答复与财政部门投诉收件

[《政府采购质疑和投诉办法》](https://www.mof.gov.cn/gp/xxgkml/tfs/201801/t20180102_2791702.htm)（财政部令第 94 号，2018 年 3 月 1 日起施行）分两步核验。

- **第 16 条**（`ProcurementChallenge.lean`）。采购人或代理机构认定质疑不成立，或成立但无影响时继续采购。成立且影响或可能影响结果时，文件能依法澄清或修改后继续的，处理后继续，否则修改后重新采购。过程或结果质疑须合格供应商达到法定数量且可依法从合格候选人中另行确定，才应另行确定，否则重新采购。关键事实未定且无法分流时保留待核（`pending_reselection_iff`）。答复实际改变结果另触发书面报告本级财政部门的义务（`reporting_cases`）。
- **第 18 至 21、42 条**（`ProcurementComplaint.lean`）。第 19 条第 2 款第 2 项对文书内容的要求与第 18 条只计一次。第 18 条第 2 项的质疑及答复相关证明材料属于文书内容，单缺此项走补正（`missing_challenge_evidence_only`），不重复计为其他材料缺漏。第 20 条逐项核对已质疑范围和基于质疑答复的例外。单独内容缺漏，收件后五个工作日内一次性书面通知补正事项和合理期限。未按期补正或仍不合规，不予受理。仅欠独立投诉条件时书面告知不予受理并说明理由，仅无管辖权时书面指引向有管辖权部门投诉。两者各为三个工作日。第 21 条第 2、3 项未明示起算日，第 42 条规定如何计期。起算日须另行核定，缺失或早于收件日均不判定是否逾期（`three_day_notice_no_timing_result`）。合格且有管辖权时收件即受理，八个工作日内向被投诉人和其他有关当事人发答复通知及投诉书副本（`routes`、`only_document_defect`）。文书内容以外的材料或副本问题、超范围、重叠瑕疵另核，不推断处理优先级。
- 收件后五个工作日审查单列，不加到通知期限。按核定日历排除起算日、跳过非工作日，调休上班日计入，日历不足待核。第八个工作日发出及时，第九个越界（`timing_boundary`、`complaint_examples`）。在途和期满前交邮规则纳入外部核定的提起投诉时效。模型不判投诉实体结论。

---

## 旅游法第67条的包价旅游结算

[官方原文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_55b4bbc9a30547a9912e7ed61ffa7e20.html)（2013年10月1日起施行，采用2018年10月26日第二次修正版）。全国库定位 `cn_05_045#art67`，深度证明见 `CnLaw/Semantics/Economic/MarketRegulation/TourismRefund.lean`。包价旅游合同、组团社、地接社和履行辅助人的身份按第111条第（三）至（六）项在外部核实。

- 第（一）项及前提。仅当不可抗力或旅行社、履行辅助人已尽合理注意仍不能避免的事件影响行程时适用。不能继续履行，双方均可解除。尚可继续但不能完全履行，旅行社经说明可在合理范围内变更。模型将明确拒绝单列为旅游者可解除的分支，拒绝时不按变更结算。未拒绝不推定已同意。见 `agency_iff`、`tourist_iff`、`change_iff`。
- 第（二）项。实际解除后，组团社按逐笔实付金额扣除其中不可退部分，收款人限地接社或履行辅助人。以分录入不重复的账目。`refund_iff` 证明退款与合格扣项之和等于已收团费。`rejected_iff` 拒绝无权解除、变更、任一可退额超过实付或合格扣项超团费的输入，不裁判超额部分。实际变更另用 `adjustment_balance` 核对旅游者承担的增加额与应退的减少额。
- 第（三）（四）项。危及人身或财产安全时旅行社须采取安全措施，费用双方分担。造成滞留时旅行社须安置，新增食宿由旅游者承担，新增返程由双方分担。`safety_iff` 和 `stranded_iff` 允许两项同时触发，费用为零仍保留义务。按成因分账，分担仅记录总额。排除第65、66条一般必要费用结算和第68条归责返程规则。

---

## 未经许可经营劳务派遣的罚款上限

[《劳动合同法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（2012 年修正，修正决定自 2013 年 7 月 1 日起施行）第 57 条第 2 款规定许可前提。第 92 条第 1 款针对未经许可擅自经营劳务派遣业务，劳动行政部门责令停止违法行为。以下仅列通常罚则的金额，单位为分。

| 已核定违法所得 g | 罚款 | 没收违法所得 |
|---|---|---|
| 0 | 可以不罚，罚款上限 5,000,000 | 无 |
| g > 0 | 并处 g 至 5g，含两端 | g，另列 |

[《劳务派遣行政许可实施办法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201311/t20131119_781260.html)（人社部令第 19 号，2013 年 7 月 1 日起施行）第 6、31 条重申许可要求和两档罚则，未为小额正所得另设固定罚款下限。第 34 条过渡情形须先核定。[《劳务派遣暂行规定》](https://rsj.sh.gov.cn/trlzyhshbzbgz_17256/20240813/t0035_1427021.html)（人社部令第 22 号，2014 年 3 月 1 日起施行）第 20 条转引第 92 条，第 24 条将违规退回指向第 2 款。本模型不计第 2 款逾期不改正的按人罚款。

[`LaborDispatchFine.assess`](../CnLaw/Semantics/Social/LaborContract/LaborDispatchFine.lean) 由调用方核定适用范围、所得和有无依法应退赔款项。按[《行政处罚法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/tzsbs/art/2023/art_3712fbfaaed942b3b6b66f14d5288723.html)（2021 年修订）第 28 条第 2 款、第 32、33 条，所得计算、应退赔款项及从轻、减轻或不予处罚须另行审查。只在已确认适用通常罚则且无应退赔款项时计算。范围未明或适用但所得未知时返回待复核，范围外单列。

`ceiling_lower_iff` 证明罚款上限低于无所得档当且仅当 `0 < g < 1,000,000`。1 分、1 元所得对应上限 5 分、5 元。所得为 9,999.99、10,000、10,000.01 元时，上限依次为 49,999.95、50,000、50,000.05 元（`acceptance`）。[议题 #446 第 8 项](https://github.com/lean-cn-law/lean-cn-law/issues/446) 的上限变化成立，个案处罚轻重和立法定性留待法学复核。

---

## 北京部分公民节日与正常班次、休息日重合

[《北京市工资支付规定》](https://www.beijing.gov.cn/gongkai/zfxxgk/zc/gz/202112/t20211223_2570952.html)（2004 年 1 月 22 日施行，2007 年 11 月 23 日修改）第 2、14、20、44 条。仅核验适用该规定的全日制、标准工时、计时工资劳动者。第 15 至 18 条涉及的计件、综合计算工时、不定时、非全日制情形另行判断。享假资格按人和时段核定，未确认适用时不作结论（`excluded`），不影响其他工资请求权。

- **正常班次**。按[《全国年节及纪念日放假办法》](https://app.www.gov.cn/govdata/gov/202411/12/521605/article.html)（2025 年 1 月 1 日起施行的修订本）第 3 条第（一）项，3 月 8 日妇女放假半天。女职工按单位安排休息或参加半天节日活动，工资按正常劳动支付。照常工作的，正常工资照付，单位可以不因该节日另付加班工资（`normal_shift_iff`）。延时和全体公民法定休假日工作另计。
- **本人休息日**。办法第 6 条规定部分公民节日遇周六、周日不补假。[劳社厅函〔2000〕18 号](https://rsj.beijing.gov.cn/xxgk/2024zcwj/202408/t20240815_3775481.html)说明周末重合时的休息日加班处理。须查明实际排班。单位依法安排休息日工作，应安排同等时间补休（`equal_time_iff`）。不能安排时，按第 14 条第（二）项取小时口径，最低加班工资为核定小时基数 × 分钟数 × 2 / 60（`floor_iff`、`payment_iff`）。30 元/小时工作 4 小时，至少 240 元。

[模型](../CnLaw/Semantics/Social/WagePayment/BeijingPartialHoliday.lean)复用 `LaborOvertime` 的补休分类和倍率。第 44 条基数按劳动合同、集体合同、正常劳动应得工资的顺序及最低工资底线在外部核定，以整数分输入，结果保留分数。零时长、补休待核或现金分支基数为零均不计算（`rest_unresolved_iff`）。仅作[规则核验 #851](https://github.com/lean-cn-law/lean-cn-law/issues/851)。

---

## 北京加班及休假工资的约定顺位与最低保障

[《北京市工资支付规定》](https://www.beijing.gov.cn/gongkai/zfxxgk/zc/gz/202112/t20211223_2570952.html)（第 142 号令，2004 年 1 月 22 日起施行，采用 2007 年 11 月 23 日第 200 号令修改文本）第 44 条第 1 款分三项确定标准。先看劳动合同约定的本人工资标准，未约定才看集体合同对该用途的约定，两者均未约定才用本人正常劳动应得工资（正常劳动见第 41 条）。第 2 款的本市最低工资保障适用于全部顺位。

[BeijingWageBasis](../CnLaw/Semantics/Social/WagePayment/BeijingWageBasis.lean) 在折算前按月比较，单位为分。假设本市月最低标准为 3,000 元，正常劳动应得工资为 5,000 元，劳动合同未约定，集体合同只约定加班基数 2,800 元。加班用途选中集体合同后补至 3,000 元，休假用途因两级均无约定取 5,000 元。假设数值仅演示顺位，不代表实际最低工资或个案裁判。

- `assessment_iff` 和 `purpose_independent` 核对来源、原额、保障后金额及用途之间互不影响。`least_basis` 和 `floor_boundary` 证明结果是同时满足所选标准与下限的最小金额，恰等于下限时不增加。
- 只把确认无约定记为 `none`。最低标准或所选金额为零时停算，待核约定用 `some 0` 阻止递补（`unavailable_iff`）。先按用途核实约定效力和工资构成。[北京劳动争议《解答（一）》第 57 问](https://www.beijing.gov.cn/zhengce/fygfxwj/202405/t20240530_3699652.html)涉及低基数约定、实际变更和奖金等，其第（3）项明确，劳动合同没有明确约定工资数额或约定不明确时，应以实际发放的工资作为加班费计算基数，扣除前月加班费、伙食补助等。模型不裁断该实务口径与集体合同的适用关系，上例的加班基数不能直接用于裁判。
- 以第 2 条范围内全日制标准工时计时工资为限。第 14 条加班给付条件（含休息日不能安排补休）或第 19 条依法享受年休假、探亲假、婚假、丧假等事实已核定。不含第 15 至 18 条特殊情形、第 23 条第 1 款产假及计划生育手术假、未休年休假补偿或其他特殊待遇。不作第 43 条日、小时折算或 [LaborOvertime](../CnLaw/Semantics/Social/LaborContract/Overtime.lean) 的倍率计算。[议题 #909](https://github.com/lean-cn-law/lean-cn-law/issues/909) 仅核验规则。

---

## 女职工劳动保护的按人罚款与固定区间

[女职工劳动保护特别规定](https://xzfg.moj.gov.cn/front/law/detail?LawID=343)（国务院令第 619 号，2012 年 4 月 28 日施行）第 13 条对应 [WomenWorkerPenalty](../CnLaw/Semantics/Social/LaborContract/WomenWorkerPenalty.lean)。每次核验一项已确认的用人单位违法行为，沿用条文所列县级以上人民政府部门名称。模型不判断现行机构分工或多个行为如何并罚。

| 第 13 条引用的规定 | 主管部门与措施 | 罚款计算 |
| --- | --- | --- |
| 第 6 条第 2 款、第 7 条、第 9 条第 1 款 | 人力资源社会保障行政部门责令限期改正 | 每名受侵害女职工 1,000 至 5,000 元 |
| 附录第一、二条 | 安全生产监督管理部门责令限期改正 | 适用同一按人标准 |
| 附录第三、四条 | 安全生产监督管理部门责令限期治理 | 5 万至 30 万元，不乘人数 |

附录第三、四条涉及孕期和哺乳期禁忌劳动。情节严重时还应责令停止有关作业，或者提请有关人民政府按照国务院规定的权限责令关闭。`further` 保留两种途径和情节待查状态。第 6 条第 1、3 款和第 9 条第 2 款单独不在第 13 条列举范围内，其他救济另核。

`band` 以整数分输出闭区间，按人计额时区分人数缺失和人数为零。`sum_iff` 证明逐人相加的总额恰好覆盖人数乘以上下限之间的每一分。证明中的零人只作归纳起点，`amount_iff` 另要求人数为正。该算术结论不决定实际裁量取值。

---

## 具有公开募捐资格的慈善基金会年度开支

[《中华人民共和国慈善法》](https://xxgk.yczf.gov.cn/xzf/ycmzj/fdzdgknr/fgwj_41995/202404/t20240408_1960201.shtml)第 61 条第 1–3 款（[2023 年 12 月 29 日修正，2024 年 9 月 5 日施行](https://www.guide.gov.cn/zwgk/fdzdgknr/flfg/gjfg/content_400007398)）与[《关于慈善组织开展慈善活动年度支出、管理费用和募捐成本的规定》](https://shanxi.chinatax.gov.cn/web/detail/sx-11400-545-1820734)联核。后者为民发〔2026〕12 号，2026 年 3 月 23 日成文，第 20 条规定自发布之日起施行，民发〔2016〕189 号同时废止。

[年度开支模块](../CnLaw/Semantics/Social/Charity/FoundationSpending.lean)的命名空间为 `CnLaw.Semantics.FoundationSpending`。`source_locations` 对应全国层 `Social.S024`。限同一基金会、已核定适用新规定的年度和完整的前三年可比账目。各金额非负，单位均为分。三年内每年捐赠收入均已计入该年实际收入，已确认三年采用相同的时间限定调整口径。收入为零和缺失记录分别处理。

| 条款 | 定义和核验 |
|---|---|
| 规定第 4–7、11、12 条 | `assess` 先查账目。时间限定不得使用的当年收入或捐赠收入超过当年实际收入、实收超过对应委托资助额、已计入的互斥支出超过总支出，以及缺少完整历史记录，均返回 `none`（`unavailable_iff`）。项目、管理及募捐费用须先分类并合理分摊。 |
| 慈善法第 61 条第 1、2 款，规定第 8 条第 1 款、第 11 条 | 上年实际收入减去其中因时间限定当年不能使用的收入，再加当年解除时间限定的净资产。上年总收入与前三年收入平均数任选其一，支出至少达到所选基数的 70%。`minimum_iff`、`zero_minimum_iff` 按分计算最低线。`average_only_iff`、`average_only_requires_drop` 证明仅依靠平均数达标时，前两笔较早年度收入合计必小于上年总收入的两倍。 |
| 规定第 12 条 | 委托资助款物需有凭证并已到达最终受益人。其余合格支出另计。`more_in_transit` 证明只增加在途额不改变结果。`no_shortfall_iff`、`shortfall_exact` 给出无缺口条件及还需增加的合格支出。 |
| 慈善法第 61 条第 1 款，规定第 8 条第 1 款、第 13 条 | `article8` 的比例限制只在年度管理费用达到 20 万元时适用，恰好占当年总支出 10% 不超限。见 `exemption_iff`、`within_limit_iff`、`over_limit_iff`、`one_fen_transition`。低于 20 万元仍单列慈善法的 10% 数值比较，`management_divergence_iff` 刻画第 13 条例外与数值超线同时出现的区间。 |
| 规定第 15 条 | 募捐成本上限取前三年捐赠收入平均数的 3%，等价于三年捐赠收入合计的 1%。`cost_cap_iff`、`zero_cap_iff`、`no_excess_iff` 核验按分下取整及零上限。 |

算例中，前三年按由近及远顺序调整后收入为 105、99、97 分。上年基数要求至少 74 分，平均数基数要求至少 71 分。其他合格支出 40 分，委托 50 分，其中实到 30 分，仍差 1 分。三年捐赠收入合计 295 分，募捐成本上限 2 分。先对平均数取整会丢失精度。

单项捐赠约定按慈善法第 61 条第 3 款及规定第 16 条另核，不能据此放宽年度要求。这里只输出数值和规定内的例外，不判定最终合规、规范冲突、特殊情况下的报告和公开说明义务（含规定第 14 条）或处罚。另须区分[国务院令第 400 号《基金会管理条例》](https://xzfg.moj.gov.cn/front/law/detail?LawID=64)（2004 年 6 月 1 日施行）第 29 条的公益事业支出、工作人员工资福利和行政办公支出口径。[国务院令第 848 号修订文本](https://www.mee.gov.cn/zcwj/gwywj/202611/t20261113_1186584.shtml)自 2027 年 1 月 1 日施行，未提前套用。

---

## 工伤认定、因工外出期间和无关个人活动

[最高人民法院关于审理工伤保险行政案件若干问题的规定](https://www.court.gov.cn/fabu/xiangqing/6775.html)（法释〔2014〕9 号，2014 年 9 月 1 日施行）第 4、5 条对应 [WorkActivity](../CnLaw/Semantics/Social/WorkInjury/WorkActivity.lean)。核验对象是法院应否按相应条款支持社会保险行政部门已经作出的特定认定。

| 行政认定 | 法院应予支持的列举情形 |
| --- | --- |
| 第 4 条第 1、2 项，认定工伤 | 工作时间和工作场所内受伤，用人单位或者社会保险行政部门没有证据证明由非工作原因导致。参加单位组织的活动或受单位指派参加其他单位组织的活动受伤也可单独成立。 |
| 第 4 条第 3、4 项，认定工伤 | 工作时间内，在多个与职责相关的工作场所之间的合理区域来往并因工受伤，或在合理区域内发生其他与履职相关的伤害。 |
| 第 5 条第 1 款，认定因工外出期间 | 受指派或因工作需要在工作场所以外从事与职责相关的活动，受指派外出学习或开会，或因工作需要从事其他外出活动。 |
| 第 5 条第 2 款，不认定工伤 | 在因工外出期间，从事与工作或所指派的外出学习、开会无关的个人活动而受伤。 |

证据情况待查与已查明没有相应证据分开处理。工作关联、合理区域和证据判断由外部核实。`recognition` 与 `denial` 均以已发生伤害为前提。`review` 表示仍有影响结果的事实待查，未命中列举项不能推出相反认定应获支持。

---

## 法律援助申请的经济条件与核查

[《中华人民共和国法律援助法》](https://www.shanghai.gov.cn/zjfcgj/20250919/55e60eb8ae9a44e9b8ed7d9f71392ce5.html)（2021 年 8 月 20 日公布，2022 年 1 月 1 日施行）对应 `CnLaw.Semantics.LegalAidMeans`。`source_items` 通过生成骨架核对第 32、42 条的款位状态和全部九项路径。每次 `evaluate` 仅处理同一申请，调用方须提供完整事实，确认请求与相应人员、行为或案件的关联。

- 第 32 条第（一）至（五）项由 `unrestricted_iff` 刻画。`violence_only` 要求受害及主张相关权益同时成立。
- 第 42 条第（一）至（四）项由 `waived_iff` 刻画。材料须证明匹配的人员类别。`specified_only` 保留无固定生活来源条件及“等”所含的其他特定群体。`worker_only` 要求进城务工人员申请支付劳动报酬或请求工伤事故人身损害赔偿，仅请求确认劳动关系不足。`unsupported_irrelevant`、`append_changes_iff` 核验无证明和补充材料的边界。
- `residual_only` 分开接收法律、法规、规章规定的其他情形与有材料证明的其他人员。`wage_only` 核验欠薪例，`all_combinations` 不依赖兜底项即可实现四种组合，故两项互不蕴含。

依[《办理法律援助案件程序规定》](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qsfj/fdzdgknr/lzyj/zcfg/art/2023/art_0542d7b319b545f780d9f38aa930d870.html)（司法部令第 148 号修订，2023 年 9 月 1 日施行）第 18 条第（三）项，符合第 42 条且所提交材料真实有效的，经审查应认定经济困难。材料真实性、有效性由外部审查。模型不计算该认定、程序规定第 19 条及法律援助法第 43 条的援助决定，也不处理法律第 45 条第 2 款所指的特别规定。

---

## 依申请法律援助的审查、先行援助、指派与异议

[《中华人民共和国法律援助法》](https://www.shanghai.gov.cn/zjfcgj/20250919/55e60eb8ae9a44e9b8ed7d9f71392ce5.html)（2022 年 1 月 1 日施行）第 43、44、49 条与[《办理法律援助案件程序规定》](https://www.bypc.gov.cn/zfxxgk/bmdwxzjd/bmdw/qsfj/fdzdgknr/lzyj/zcfg/art/2023/art_0542d7b319b545f780d9f38aa930d870.html)（司法部令第 148 号修订，2023 年 9 月 1 日施行）对应 `CnLaw.Semantics.AidReview`。`source_paths` 核对仓库法律援助法骨架的七个款位及先行援助三项路径。以下按 2023 年 9 月 1 日起全国一般规定，限属本机构受理范围的依申请代理或辩护案件，排除通知辩护、通知代理、地方缩短期限及特殊群体另有规定的情形。援助条件由外部核定。

- **审查与补正。** 法第 43 条、规定第 13、17、19 条。机构自收到申请起七日内审查决定。材料不齐时一次性告知全部补充内容或要求必要说明。尚待答复与已经认定未按要求补充或说明分开，只有后者视为撤回。条件待核时继续审查，符合则制作给予决定书，不符合则制作载有理由及异议途径、方式的不予决定书（`disposition_iff`）。
- **先行提供。** 法第 44 条、规定第 21 条。收到申请后，确需及时起诉、申请仲裁或行政复议，且距法定时效或期限届满不足七日，方可依第一项先行援助。剩余日数按已核定的期限输入，仍在期内的零与已经届满分列。立即申请财产保全、证据保全、先予执行或其他法律法规规章规定的情形均可独立触发。只有需要及时提出上述请求、期限待核且无其他依据时才返回待核（`early_iff`、`early_pending_iff`、`early_cutoff`）。实际先行提供才触发受援人在机构要求时限内补办手续和补充材料的义务（`permission_not_performance`）。不推定获得许可即已提供。
- **指派与异议。** 法第 43、49 条及规定第 22–24、39 条。自作出给予决定起三日内指派或安排。申请人收到不予决定、受援人收到终止决定，分别自收件起十五日内向设立该机构的司法行政机关提出异议（`same_objection_window`）。该机关自收到异议起五日内复核决定。复核认定符合条件的，应书面责令提供援助并书面告知申请人，不符合的应维持并书面告知理由。终止异议按规定第 39 条第二款衔接办理。仅在实际维持且不服时列出第 49 条第三款行政复议、行政诉讼两种入口（`channel_iff`、`reviewed_channels`）。原决定与复核的条件判断独立输入。具体受理、送达、复议与起诉条件另核。
- **期间。** 规定第 17、44 条。以每个实际事件为独立起点，连续日序自次日起算（`separate_clocks`）。仅审查申请时扣除补充材料、作出说明所需时间和请求异地协作核查时间，重叠日只扣一次（`elapsed_step`、`skip_once_iff`、`no_other_pauses`）。中间节假日照计，取足额后的首个非节假日，含足额当日。日历与扣除日逐日外部核定。`deadline_iff`、`deadline_bounds`、`ordinary_deadline` 证明最早日期、上下界和普通期间；`insufficient_calendar_iff`、`longer_calendar` 说明给定范围内查不到届满日才返回 `none`，扩大查询范围保留已知结果。`within_iff`、`cutoff` 分开起日之前、日历不足、期内和迟延。

例中第 0 日收件。第 2、3 日补材料，第 3、4 日异地协查，合计扣除三日。第 10、11 日为节假日，审查届满日是第 12 日。只查到第 11 日则终点未定。另在第 12 日收到异议，其后无节假日，第 17 日答复在期内，第 18 日迟延。

---

## 全国社会保障基金境内外资产配置比例（`CnLaw/Semantics/Social/SocialInsurance/NssfAllocation.lean`）

[《全国社会保障基金境内投资管理办法》](https://tfs.mof.gov.cn/caizhengbuling/202612/t20261207_4006050.htm)（财政部、人力资源社会保障部令第117号，2026年11月27日签署）第59条规定自2027年1月1日起施行，第12号令同时废止。第22条规定两部门商有关部门报请国务院调整投资范围和比例。仅在核验日已施行且确认原比例仍适用时使用本模型。报请本身不改变比例。

`Book.combine` 将境内外已分类成本（分）合并，每笔只入账一次。同一家银行使用统一标识。`otherI`、`otherII`、`otherIII` 分别扣除另列的存款、资产证券化产品、上市公司优先股。`residual` 仅计入总成本，限于经确认不属前四项的其余成本。`combined_costs` 证明总成本、优先股和同一银行存款分别可加。

| 第17条 | 核验规则 | 声明 |
|---|---|---|
| （一） | 本项合计至少占总成本40%，银行存款至少占总成本10%，每家银行存款至多占全部银行存款25% | `categories_iff` |
| （二）、（三） | 第二项合计至多20%，其中资产证券化产品至多占总成本10%。第三项含上市公司优先股，合计至多40% | `categories_iff` |
| （四） | 直接股权投资与非上市公司优先股合计至多20%，产业投资基金与股权投资基金合计至多10%。两类优先股还须合计不超过总成本5% | `categories_iff`、`separate_limits`、`swap_boundary` |
| （五） | 每个交易日债券正回购资金余额至多为当日资产净值的40%，各日不能相互抵销 | `separate_limits`、`series_iff` |

`assess` 在施行前、原比例未经确认、总成本或净值为零时返回 `none`（`unavailable_iff`）。正分母是模型的输入要求。`passes_iff` 刻画三个检查均通过的条件。`seriesPass` 要求所给序列非空且逐日通过。日期有效性、交易日完整性、币种折算、银行身份和投资资格由外部核定。这里只查第17条比例，不判断第15、16条准入或第18至21条等其他限制，也不认定立法缺陷。

`acceptance` 的假设组合以亿元计。境内四家银行各存5，国债64，上市和非上市公司优先股各3，境外第三项其他资产10。总成本100，分类限制均满足，优先股合计6超限。等成本把1的上市公司优先股换成国债后恰为5%。一般地，在不超持仓的前提下，换出金额至少为优先股成本减去总成本的二十分之一向下取整（以分计，差额最低为零）。此时总成本不变，原已满足的分类限制仍满足。净值80时正回购余额32达上限，多一分即超限。

---

## 全国社保基金境内投资的三个集中度上限

[财政部、人力资源社会保障部令第117号《全国社会保障基金境内投资管理办法》](https://tfs.mof.gov.cn/caizhengbuling/202612/t20261207_4006050.htm)于2026年11月27日签署。依第五十九条，2027年1月1日起施行，第12号令暂行办法同时废止。[Lean 模型](../CnLaw/Semantics/Social/SocialInsurance/NssfConcentration.lean)的 `assess` 接收已校验的 YYYYMMDD 日期。施行前优先返回 `beforeCommencement`，不评价旧法。

### 同一管理人、同一标的

第十九条第一款按成本计算。一次输入覆盖一名受托管理人的全部相关组合，每个组合一项，可含零持仓。标的是仅发行一种同质证券的企业或单一证券投资基金。假定份额可用统一整数单位计量，各份取得成本相同且为整数分。企业证券按同一单位比较持有量和发行量，这是受限算例的口径，不推及多券种、异价买入或市值估算。

设发行量或基金总份额为 S，组合持有量为 x，合计为 H，每份成本为 c，该管理人管理的全国社保基金资产总值为 A（金额均为分）。`checks` 依次返回四项判断。

- 管理人汇总不超过发行规模的 10%，即 10H ≤ S。
- 合计成本不超过所管资产的 10%，即 10Hc ≤ A。
- 每个组合不超过发行规模的 5%，即逐项满足 20x ≤ S。
- 依第二款，投资自己管理的基金须经社保基金会书面认可。其余标的不触发该项要求。

施行后若 S、c、A、H 任一为零（含空列表）或 H 大于 S，返回 `invalidSnapshot`。这是正持仓模型的输入限制。认可事实和组合清单完整性须在外部核实。模型限于本版第十九条，未判断其他条款、行业监管要求、第二十二条所涉后续比例调整或调拨许可。

### 为什么汇总检查不能替代逐组合检查

企业发行 10 亿份，每份成本 100 分，A 为 1250 亿分。两个组合各持 5000 万份，汇总恰为 10%，成本占 8%，各组合恰为 5%。改为 50000001 和 49999999 份，仅接收组合超限。

`transfer` 证明从四项均通过的状态出发，任意其他组合不变、调拨量不超过转出持仓时，结果只取决于接收后是否超过 5%。`two_portfolios` 证明两个组合均达标时汇总必在发行上限内，触顶时两者必等量。三个组合各持 5、5、1 份、发行 100 份时，逐项达标仍合计超限。这体现不同约束的作用，不构成立法瑕疵认定。

`CnLaw.Semantics.NssfConcentration` 中的 `before_iff`、`invalid_iff`、`assessed_iff` 分别刻画三类返回值，`all_checks_iff` 给出四项均通过的充要条件。

---

## 企业职工年休假：当年与下一年的排除事由

《职工带薪年休假条例》（国务院令第514号，2008-01-01 施行）第三、四条与《企业职工带薪年休假实施办法》（人社部令第1号，2008-09-18 施行）第七、八条：`AnnualLeaveExclusion.nextGround` 仅检查第四条第二至五项。累计工龄满 1、10、20 年分别进入病假累计 2、3、4 个月档。以已享受时和年末累计值逐项判断新达标，限资格已核定、档位和工资认定不变的全年标准，不处理折算或部分休假定性。

---

## 深圳工资支付违规的改正、罚款与加付赔偿金

[深圳市员工工资支付条例](https://www.sz.gov.cn/zfgb/2026/gb1402/content/post_12621646.html)（第四次修正决定于 2025 年 10 月 30 日通过，12 月 5 日施行）第 52、53 条对应 [ShenzhenWageSanctions](../CnLaw/Semantics/Social/WagePayment/ShenzhenSanctions.lean)。按第 2、3 条核实适用范围和工资性质后，每次输入一项已查明的用人单位违法行为。主管机关为人力资源主管部门。

| 违法行为 | 初始措施 | 逾期未改时可处罚款 |
| --- | --- | --- |
| 第 52 条，未按规定制作或保存工资支付表，未按规定提供工资清单，或现金发薪未提供工资支付表供员工签收 | 警告并责令限期改正 | 2 万至 5 万元 |
| 第 53 条第 1 款，低于最低工资标准支付，克扣或无故拖欠工资，或以实物等非货币形式支付工资 | 责令限期改正 | 视情节轻重，3 万至 5 万元 |

`checkFine` 以整数分核验拟罚金额，含两端。金额越界时直接排除，在区间内且逾期事实未明时返回 `none`。期限尚未届满和按期改正均未触发这两条的罚款条件。模型不决定是否实际处罚，也不合并多个违法行为。

第 53 条第 2 款还要求依法责令加付赔偿金。`additionalOrder` 只核验前款第 1、2 项的列举范围。适用[劳动合同法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html)（2012 年修正）第 85 条时，限期支付、逾期不支付等要件另核，不能用罚款区间计算赔偿金。

---

## 没收全部财产时的家属份额与偿债顺序（刑法第 59、60 条）

[刑法（2023 年修正，2024 年 3 月 1 日起施行）](https://czt.ln.gov.cn/czt/attachDir/2026/05/2026050715041524122.pdf)第 59 条两款及第 60 条对应 `CriminalConfiscation.allocate`。以分计，权属已厘清。本人在裁判生效时合法所有的现金为 20 万元，家属所有或应有的 10 万元全部排除。为本人及其扶养的家属保留核定的 3 万元后，从 17 万元中先偿符合条件的 5 万元，余 12 万元可没收（`sample_allocation`）。

- 依[法释〔2000〕45 号第 7 条（2000 年 12 月 19 日起施行，国家法律法规数据库镜像）](https://github.com/LawRefBook/Laws/blob/8cb05f0dfd02c442b28e3fa1299014246aa7d3da/司法解释/最高人民法院关于适用财产刑若干问题的规定%282000-12-13%29.md)，对他人所负合法债务须发生在判决生效前。宣判后至生效前仍可满足时间条件，生效时或之后不满足。法释〔2010〕4 号已由[法释〔2015〕2 号目录第 10 项](https://www.court.gov.cn/fabu/xiangqing/13243.html)自 2015 年 1 月 19 日起废止。
- 依[法释〔2014〕13 号第 9、13 条（2014 年 11 月 6 日起施行）](https://www.court.gov.cn/zixun/xiangqing/6880.html)，生活费参照被扶养人住所地政府公布的上年度当地居民最低生活费标准，由外部核定。仅算单笔债务，无其他民事债务、优先受偿权、退赔或罚金等竞合，不处理部分没收及第 64 条追缴。
- `family_isolated` 和 `reclassification` 证明单独增加家属现金不改变没收额，固定总额下改归家属也不会增加没收额。`conserved` 和 `living_exhausts_cash` 证明本人资金守恒，生活费达到或超过本人现金时全额留用。`paid_positive_iff`、`before_effective` 和 `at_or_after_effective` 核验时间、合法性、从该财产偿还的必要性及债权人请求。实付以扣除生活费后的余额和符合条件的债额中较小者为限。本次未付不推断债务消灭。

---

## 罚金分期执行与困难救济

[模型](../CnLaw/Semantics/Criminal/Sentencing/CriminalFine.lean) · [法源和输入边界](topics/criminal/criminal-fine.md)

| 条款 | 核验内容 | 定理 |
|---|---|---|
| 刑法第53条第1款、刑诉法解释第523条第1款 | 逐期到期与强制缴纳，同一执行阶段分别计算 | `due_positive_iff`、`expired_accounting`、`no_acceleration`、`compel_iff`、`no_arrears_iff` |
| 同上 | 强制后余额、主刑结束与多次追缴上限 | `follow_up`、`collect_exact`、`collect_conservation`、`completion_and_application` |
| 刑法第53条第2款、刑诉法解释第524条 | 申请举证、收件后一个月以内裁定、延期和减免的不同效果 | `review_duties`、`timely_iff`、`extension_preserves_debt`、`credit_exact` |

---

## 共同犯罪中主犯的归责范围

[《中华人民共和国刑法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_890f1333b6284c3cbb225c3cd2647c4b.html)第25、26条，参照第97条。采用[修正案（十二）](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5233391/content.html)（2023年12月29日通过，2024年3月1日起施行）后的总则文本，修正案未改动这三条。

[CriminalPrincipalScope.lean](../CnLaw/Semantics/Criminal/GeneralProvisions/CriminalPrincipalScope.lean) 处理同一案件中已认定的事实。人数按人去重。第25条要求二人以上共同故意犯罪。共同过失排除在外，应负刑事责任的各按所犯罪行分别处罚。第26条第2款的集团认定另查三人以上、为共同实施犯罪而组成、组织较为固定三个条件。

第26条第1、3、4款由 `classify` 和 `scope` 实现。组织、领导该犯罪集团进行犯罪活动的首要分子按集团所犯全部罪行处罚。该身份由外部认定，不能仅凭第97条所涉聚众犯罪中的首要分子身份或指挥某一罪行推定。其余在共同犯罪中起主要作用者按参与、组织、指挥的罪行并集处罚。各表均以犯罪事实编号，成员个人另犯之罪不自动进入集团表。`scope_iff` 按成员关系刻画去重结果，`empty_iff` 覆盖空输入及不适用分支。空表只表示本条未列出罪行，不推断无罪或免罚。

---

## 供述本人余罪时的准自首与坦白

`CnLaw.Semantics.OtherOffenceDisclosure` 的 `article_live` 核对[《中华人民共和国刑法》](https://czt.ln.gov.cn/czt/attachDir/2026/05/2026050715041524122.pdf)（2023 年修正，2024 年 3 月 1 日起施行）第六十七条第二、三款的在效款位。`basis` 登记[《最高人民法院关于处理自首和立功具体应用法律若干问题的解释》](https://wb.flk.npc.gov.cn/sfjs/PDF/d8c117cba58444b2b6df1c7aee834017.pdf)（法释〔1998〕8号，1998 年 5 月 9 日起施行）第二、四条。

仅考察被采取刑事强制措施期间向司法机关供述本人另一罪行的犯罪嫌疑人。原罪事实须成立，并排除自动投案等独立自首事由。`outside_iff` 证明任一前提不满足时且仅此时返回 `none`，不评价被告人、已宣判者或[职务犯罪线索所指事实不成立等特殊情形](https://www.court.gov.cn/fabu/xiangqing/379.html)。域内未如实供述由 `untruthful_iff` 单列。

按[法发〔2010〕60号第三部分](https://www.court.gov.cn/fabu/xiangqing/2484.html)，供述前是否掌握须考虑通缉范围、在逃人员信息入库及实际掌握情况。一般按罪名区分罪行种类。即使罪名不同，属选择性罪名或者在法律、事实上密切关联的，应认定为同种罪行。调用 `assess` 前须取得司法认定，不以未知代替未掌握。

| 如实供述的余罪 | 第六十七条的适用 | 证明 |
|---|---|---|
| 未掌握、异种 | 第二款以自首论，不能单凭已采取强制措施排除 | `surrender_iff` |
| 已掌握，无论种类 | 第三款可以从轻，因供述避免特别严重后果发生时可以减轻 | `confession_iff` |
| 未掌握、同种 | 第三款并提示另核解释第四条的酌情从轻及同种罪行较重时一般应当从轻 | `knowledge_switch` |

`prevention_changes_iff` 证明仅在坦白路径上，改变上述因果认定才改变输出。模型不计算刑期，不叠加从宽幅度，也不裁断是否实际从宽。

---

## 《引渡法》第 25、26 条的复核时序（`CnLaw/Semantics/Procedural/Extradition/ExtraditionReview.lean`）

[《中华人民共和国引渡法》](https://zfgb.fujian.gov.cn/7261)（2000 年 12 月 28 日公布施行）对应 [全国法律骨架](../CnLawNational/S/Procedural/S006.lean) `CnLawNational.S.Procedural.S006.s_25`、`s_26`。本节复核 [#449 第 4 项](https://github.com/lean-cn-law/lean-cn-law/issues/449)，不认定立法瑕疵。

- 第 25 条第 1 款（`timelyReport`）：高院作出符合引渡条件或不引渡的裁定后，须向被请求引渡人宣读，并自作出之日起七日内将裁定书连同有关材料报请最高法复核。第 2 款（`timelyOpinion`）仅在本人不服符合引渡条件的裁定时适用，本人及其委托的中国律师可自宣读之日起十日内向最高法提出意见。
- 第 26 条按裁定是否符合本法和引渡条约规定，区分核准与撤销发回或直接变更。模型只看本轮复核完成日，假设不早于报请日。宣读和报请均不早于作出，二者先后不设限。按相对整日比较，假设触发事件后当天可行动。两个首日独立选择计入或不计入，报请末日为作出日加 6 或 7，意见末日为宣读日加 9 或 10（`deadline_boundaries`）。不判定法定计日或节假日顺延。
- 按时报请必早于意见末日（`report_before_opinion_end`）。设第 0 日作出，第 0 或 2 日宣读，宣读后第 1 日报请、第 3 日提出意见。若宣读后第 2 或 13 日完成复核，意见分别在完成之后或之前（`contrasting_schedules`）。仅当第 2 款适用且完成日早于末日，才有严格晚于完成日的期内意见日（`later_opinion_iff`）。末日同日提出和完成，日内先后未知（`same_day`）。

**配套规定检索**　2026 年 12 月 12 日，以“引渡法”“被请求引渡人”“复核”“提出意见”等词限定检索最高人民法院官网（court.gov.cn）和《最高人民法院公报》（gongbao.court.gov.cn）的公开网页，并核对[《最高人民法院关于适用〈中华人民共和国刑事诉讼法〉的解释》](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号）第 491 至 496 条。这些条款涉及司法协助和境外送达。在上述范围内，未查到直接规定最高法是否须等待十日意见期届满、如何处理复核完成后提出的期内意见的条款。仅凭两期限推不出意见权必然落空。提前核准是否合法、实际收件与处理、救济及权利影响仍待法学复核。

---

## 船舶检验和估价的主体资格

[《中华人民共和国海事诉讼特别程序法》第 86 条](https://www.gqb.gov.cn/node2/node3/node5/node9/node110/userobject7ai1383.html)（1999-12-25 公布，2000-07-01 施行）位于第八章第一节，涉及船舶碰撞案件。[全国骨架](../CnLawNational/S/Procedural/S005.lean)定位为 `cn_09_005#art86`，[规范条目 `i_112`](../CnLawNational/N/Procedural/S005/Part001.lean#L120)分别收录两句原文。[最高法适用该法的解释第 60 条](https://njhsfy.gov.cn/zh/service/detail/id/330.html)（法释〔2003〕3号，[2003-02-01 施行](https://www.sdcourt.gov.cn/qdhsfy/spgk/sszn31/sszy4575/774849/index.html)）将本条扩及需要进行船舶检验或者估价的其他海事海商案件，未规定两项资格如何组合。

[Lean 模型](../CnLaw/Semantics/Procedural/Maritime/MaritimeEligibility.lean)以本条适用为前提，固定同一机构或个人、同一事项和时点。A 表示国家授权，P 表示专业资格。首句将“国家授权或者其他具有专业资格”理解为两条途径，满足 A 或 P 即符合主体条件。次句对该主体所作的检验或者估价结论规定海事法院不予采纳的情形。文义假设分别否定两项（非 A 或非 P），对照假设整体否定两条途径（非 A 且非 P）。下表两个排除栏的“否”只表示未触发相应排除条件，不推定法院必须采纳。

| A | P | 满足首句主体条件 | 文义排除 | 对照排除 |
|---|---|---|---|---|
| 无 | 无 | 否 | 是 | 是 |
| 有 | 无 | 是 | 是 | 否 |
| 无 | 有 | 是 | 是 | 否 |
| 有 | 有 | 是 | 否 | 否 |

- `four_cases` 复现四格。`overlap_iff` 证明满足首句且触发文义排除，恰限于已查明仅具其一的两格。两句规范对象不同，不能由此推出同时要求采纳和不予采纳。
- `requirement_spec`、`literal_spec`、`joint_absence_spec` 覆盖全部九种证据状态。未查明记为 `none`。另一项确定具备时，首句满足，文义排除待定，对照不排除。另一项确定欠缺时，首句待定，文义排除，对照待定。两项均待查时三项判断均待定。
- `disagreement_iff` 证明在任意外部给定的可行域内，两种排除读法有分歧当且仅当至少一格单项资格可实现。若授权必含专业资格，只能排去“仅授权”一格。若二者互相蕴含，两种读法结果一致。`both_outside_current_rules` 核对解释内核的状态，文义假设待核，对照为反事实，均不作为已确认口径。

**配套核对（2026-12-12）**。在最高法、海事法院、交通运输部和市场监管总局公开文本中检索船舶检验、估价、国家授权和专业资格，所核条款未直接解决单项资格的结论采纳问题。

- [《船舶检验管理规定》第 7、9 条](https://xxgk.mot.gov.cn/gz/202112/t20211224_3632838.html)（2016-05-01 施行）分别约束机构业务范围和检验人员资质。不能把机构获批和人员持证拼成同一主体的两项资格。
- [《资产评估法》第 3、28 条](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4a57124de6414b9eb2db48bfcdaef0c3.html)（2016-12-01 施行）区分自愿与法定评估，法定评估业务须由评估机构指定至少两名相应专业类别的评估师承办。船舶估价是否属于该情形须另核。
- [最高法《关于民事诉讼证据的若干规定》第 32 条、第 40 条第 1 款第 1 项](https://www.court.gov.cn/zixun/xiangqing/212721.html)（2019 年修正，2020-05-01 施行）涉及鉴定人选定和鉴定人不具备相应资格时申请重新鉴定。须先核实是否适用鉴定规则。

---

## 行政诉讼法第八十六、八十七条的二审程序

[AdminAppealHearing](../CnLaw/Semantics/Procedural/AdministrativeLitigation/AdminAppealHearing.lean) 复用三值事实状态，限于依法受理的行政上诉。[法源和适用边界](topics/procedural/admin-appeal-hearing.md)

| 条款与核验内容 | 函数 | 定理 |
|---|---|---|
| 第八十六条的不开庭许可、任一新增事项阻断与仅新增理由 | `mayOmit` | `mayOmit_iff`、`hearingRequired_iff`、`newMatter_requires_hearing`、`groundsOnly` |
| 第八十六、八十七条的合议、全面审查与两种审理方式 | `check` | `check_iff`、`missingDuty_rejected`、`bothModes_iff`、`unresolved_iff` |

---

## 行政机关负责人出庭资格与跨审级履行

[最高人民法院关于行政机关负责人出庭应诉若干问题的规定](https://www.court.gov.cn/fabu/xiangqing/238121.html)（法释〔2020〕3号，依第十五条自 2020 年 7 月 1 日施行）对应 `CnLaw.Semantics.AdminHeadAppearance`。以下是该版本的规则验证，未作漏洞认定。

- 第二、三条。以被诉机关为参照，正职、副职均可。副职级别及其他负责人须参与分管被诉行为实施工作。受委托组织或下级机关负责人不能替代。`selectionRoutes` 列出共同被告协商、法院确定两条途径，`joint_routes` 证明两者适用相同资格标准。输入限已确定人选并核清实际参庭身份的情形。第一条独立授权组织以自身身份应诉、第六条身份证明补正及第十条工作人员资格另论。
- 第四条。`duty_iff` 覆盖重大公共利益（如食品药品安全、生态环境和资源保护、公共卫生安全）、社会高度关注、可能引发群体性事件等情形，应当通知优先。其余须有出庭需要，且涉及重大人身或财产权益、行政公益诉讼、上级机关规范性文件要求或法院认为需要通知的其他情形之一，才进入 `permission_iff`。开放性判断由外部提供。未触发本条不免除一般义务。实际通知单独输入。
- 第七条。`recognition_iff` 要求本庭无适格者、未通知再次出庭，并在同一义务主体或共同被告组、同案同审级同程序内找到更早的适格参庭记录。各标识须稳定，庭次从零递增。`renewed_notice` 排除再次通知时沿用旧记录，`other_proceedings` 覆盖任意多条外部记录。即使首次到庭出于自愿，法院到第二次开庭才首次通知出庭，也应排除沿用（`first_call_after_voluntary`）。`deputy_then_appeal` 核验一审副职首次到庭、第二次未通知或再次通知、二审首次通知后仅下级负责人到庭。无可计入记录不直接推定违法。
- 第八、九条。`review` 以法院查明的不可抗力、意外事件、不可替代公务、其他正当事由导致不能出庭或理由不成立为输入。法院应审查理由和材料。正当缺席应提交相关材料，机关盖章与主要负责人签字认可任选其一即可满足形式要求（`evidence_iff`）。法院可准许机关的延期申请，也可依职权决定延期（`postponement`）。形式齐全不决定理由成立，延期裁量不计作到庭。

---

## 判令重作后，罚款金额相同是否违反禁令？（`CnLaw/Semantics/Procedural/AdministrativeLitigation/AdministrativeRemaking.lean`）

依据[《中华人民共和国行政诉讼法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)第七十、七十一、九十六条（2017 年修正，7 月 1 日起施行）及[最高人民法院关于适用《中华人民共和国行政诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)第九十条第一至三款（法释〔2018〕1 号，2018 年 2 月 8 日起施行）。限上述版本共同适用、行政机关已重作、相关事实已查明的案件。

`assess` 先核对法院是否判决被告重作。原判以违反法定程序为由撤销被诉行为的，重作不受第七十一条限制。同结果但主要事实或主要理由有改变的，解释第一款明确排除。事实和理由分别评价为同一、其他足以否定同一的差异或主要部分改变。行为是否基本相同另行认定，不能仅看结果。五条 `*_iff` 定理分别刻画未判令重作、程序例外、同结果而主要依据改变、触发救济和其余未触发情形。

在有重作判决且无程序例外时，事实同一、理由同一且行为基本相同，法院应判决撤销或者部分撤销，并依第九十六条处理（`remedy_iff`）。模型不选择撤销范围或具体执行措施。固定上述认定，单改结果相同与否不影响该救济路径（`result_invariant`）。任一主要依据改变即不满足同一性要求（`either_change_excludes`）。其他合法性另审。

例如两次均仅罚款 5,000 元（500,000 分），其他结果要素固定。假定法院已判令重作且无程序例外，仅换文号，事实、理由同一且行为基本相同，触发上述救济。若主要理由确已改变，即使同额也不触发。`renumber_invariant` 与 `fine_pair` 覆盖任意文号和相同金额，不判断罚款数额是否合法。

---

## 仲裁协议的效力与异议分流（`CnLaw/Semantics/Procedural/Arbitration/ArbitrationAgreement.lean`）

[《中华人民共和国仲裁法》](https://legalinfo.moj.gov.cn/pub/sfbzhfx/zt/2025nzt0120/xcgvxxddzcf/202509/t20250915_525094.html)于 2025 年 9 月 12 日修订，依第 96 条自 2026 年 3 月 1 日起施行。限已确认适用本版的境内普通机构仲裁，单一争议。排除第 27 条第 3 款视为存在的情形、涉外及第 82 条特别安排、第 93 条劳动等专门仲裁和第 94 条投资仲裁。`statutory_paths` 复用全国骨架 `Procedural.S004` 核对款项位置。下列事实均须先行查明。

| 条文 | 输入与证明 |
|---|---|
| 第 27 条第 1、2 款 | 合同仲裁条款或争议前后其他书面协议须有双方请求仲裁的意思。`missing_iff` 仅报告明示基础欠缺。 |
| 第 28 条三项 | 按第 3 条外部认定可仲裁性，排除婚姻、收养、监护、扶养、继承及依法应由行政机关处理的行政争议。`invalid28_iff` 还检查任一订约人无或限制民事行为能力、一方胁迫对方订立仲裁协议。并存时先报告本条。 |
| 第 29 条 | 事项、机构分别先解释再补充。`failed_iff` 和 `resolved_iff` 分别刻画补充失败与可确定的全部情形。未约定或不明确时，双方补充明确才算解决。`invalid29_iff` 要求至少一项达不成补充协议，`pending_iff` 保留未决，`passes_iff` 和 `supplement_both` 核验两项均确定且通过前述检查。通过仅指所列条件。 |
| 第 30 条 | `independent` 固定仲裁协议事实，改变主合同成立与否、变更、不生效、终止、被撤销或无效状态不改变检查结果。第 2 款仲裁庭确认合同效力的权限与第 31 条问题分开，未模拟合同裁判。 |
| 第 31 条 | 模型限定每方至多一次且异议与请求同时提出。事件序号严格小于仲裁庭首次开庭序号。`no_request`、`single_request` 区分无请求与单方选择。机构和仲裁庭作决定，法院作裁定。`court_priority_iff` 覆盖双方互换及两种仲裁端，`supplemented_dispute` 联合验证补充后主合同无效的算例。 |

参照[最高法仲裁法解释原公布文本](https://www.court.gov.cn/fabu/xiangqing/1053.html)第 2–6、13 条识别边界。机构名称不准但能确定、依约定规则可确定机构，均按已确定输入。旧法条号不直接套用。`prior_excluded` 将已有判断留给另行审查。`late_pair_iff` 标记至少一方逾期，不推断另一方请求失效。`institution_tribunal` 对机构与仲裁庭之间的竞合保留判断。不处理具体法院管辖、受理顺序或其他效力事由。

---

## 网络司法拍卖成交后悔拍的保证金与竞买限制

[《最高人民法院关于人民法院网络司法拍卖若干问题的规定》](https://www.court.gov.cn/zixun/xiangqing/24391.html)（法释〔2016〕18号，2017 年 1 月 1 日起施行）第二十四条两款对应 [AuctionDefault](../CnLaw/Semantics/Procedural/CivilProcedure/AuctionDefault.lean)。限法院网络司法拍卖，成交后买受人悔拍须经外部确认。未成交、其他竞买人的退还或解冻见第二十三条，撤销另见第三十一条，第三十七条的参照适用情形另行判断。

- 第一款。按第十七条，申请执行人参拍时可能免交或补差，故输入实交额（分），可为零。悔拍后全额不退（`withheld_spec`）。`settle_none_iff`、`settle_some_iff` 区分本条不适用、尚未决定是否重拍、确定不重拍、已启动重拍但结果未定、重拍成交。决定或结果待定时暂不输出完整账目，确定不重拍时差价为零，重拍价不低于原价也无差价（`gap_paid_iff`）。
- `allocate` 按列举顺序支付拍卖费用损失、补低价差额，再冲抵本案被执行人的债务、与拍卖财产相关的被执行人的债务。两类债务分列为先后两项是本模型对“依次”的读法，输入已核定并去重。四项及未分余额守恒（`conservation`），各项不超需求（`bounds`），前项不足则后项和余额均为零（`priority`）。`first_fen` 给出各项及余额开始为正的精确门槛。未分余额不作退款处理，余额归属、差额追偿和同类债权内部分配另行判断。
- 第二款。尚未决定重拍时本条禁令尚未触发，启动重拍时即禁止原买受人竞买，无须等到重拍成交。可回查该场禁令（`barred_iff`）。没有触发此禁令仍须核对第十四条、第三十四条等其他资格限制。

---

## 应诉管辖与异议审查

[《中华人民共和国民事诉讼法》第130条第一、二款](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024-01-01 施行）与[最高人民法院关于适用《中华人民共和国民事诉讼法》的解释第223条第一、二款](https://enipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，2022-04-10 施行）共同限定本项规则核验。解释允许将无异议时的实体答辩、陈述或反诉认定为应诉答辩。修法后，提出反诉本身已是独立路径。

`CnLaw/Semantics/Procedural/CivilProcedure/CivilAppearance.lean` 的 `assess` 在答辩期届满时或以后核对境内普通民事一审同一被告的记录。以依法核定的期间首日为 0，按日偏移，不推算送达、顺延或涉外期限。未撤回的首次异议在末日或之前提出即须审查，成立则裁定移送有管辖权的法院，否则裁定驳回。模型止于审查义务。首次异议逾期另待判断。

无异议时，`deemed_iff` 要求既未违反级别管辖也未违反专属管辖，并有法院认定的实体答辩、陈述或独立的反诉。仅程序活动不计。结果 `deemed true` 表示补足地域管辖，`deemed false` 表示本已有地域管辖。未触发拟制不能推出法院无管辖权。`review_preserved` 和 `paired_boundary` 分别核验追加行为与末日、次日及无异议反诉的对照。

---

## 民事诉讼代理的六项特别权限

[《中华人民共和国民事诉讼法》](https://enipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日起施行）第 62、63 条与[《最高人民法院关于适用〈中华人民共和国民事诉讼法〉的解释》](https://www.court.gov.cn/zixun/xiangqing/353651.html)（2022 年修正，2022 年 4 月 10 日起施行）第 89 条对应 `CnLaw.Semantics.CivilLitigationAuthority`。

限定同一委托人、同一代理人和同一事项，无事后追认。假定委托人签名或盖章、委托事项和权限记载、开庭审理前送交法院等手续已依法处理。第 62 条第 3 款所涉侨居国外的中国公民从国外寄交或托交委托书的证明手续由外部核定。第 89 条第 2 款另允许简易程序中双方同时到庭并径行开庭审理时当场口头委托，由法院记入笔录。该路径不在模型内。

第 62 条第 2 款与第 89 条第 1 款对应 `authorized`。输入为经核定的特别授权清单，分别检查承认、放弃、变更诉讼请求、进行和解、提起反诉和提起上诉。承认诉讼请求与事实自认分开。仅写“全权代理”而无具体授权时清单为空（`blanket_denies_all`）。`newly_authorized_iff` 证明新增权限恰为追加清单中原先没有的项目。`grant_one` 和 `other_unchanged` 覆盖任意单项追加。结论仅限特别授权要件，普通代理权限、程序可用性和行为最终效力另行判断。

第 63 条的变更或解除由外部认定，不能仅凭六项清单推断。`outstanding` 分列当事人书面告知法院和法院通知对方当事人两步（`party_duty_iff`、`court_duty_iff`）。发生变更或解除时，两步都完成才无待办（`complete_iff`）。不据此推定变更或解除的生效时点。

---

## 本诉撤诉许可与反诉存续

`CnLaw.Semantics.CounterclaimWithdrawal` 对照[《中华人民共和国民事诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日起施行）第 148 条第 1 款和[最高人民法院关于适用《中华人民共和国民事诉讼法》的解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，2022 年 4 月 10 日起施行）第 238、239 条。全国库 `CnLawNational.N.Procedural.S003.i_236` 已记录本诉裁定程序。

限适用上述版本的一审普通民事案件，反诉已受理且待审，本诉原告在宣判前申请撤诉。事实由外部核定，特别规则另行处理，包括解释第 288 条规定的公益诉讼辩论终结后不得准许撤诉。任一范围条件不满足时 `review` 返回 `none`（`outside_iff`）。不判断反诉受理条件、按撤诉处理或第 148 条第 2 款的缺席判决。

- `ground_iff`、`no_ground_iff`、`permission_iff` 分别核验当事人有违反法律的行为需要依法处理、原告在法庭辩论终结后申请且被告不同意。两项可并存。待裁定时任一项成立即有第 238 条明示的不准许权限。两项均无也不能推出必须准许。`review_boundaries` 区分等待裁定、缺少明示权限与不作后续推断。
- `action_iff`、`successive_duties`、`objection_sequence` 以实际裁定为输入。未准许时不推断准许后的效果。准许后应继续审理反诉，被告随后在宣判前另请撤回反诉时应予准许。这里仅记录本诉申请时的违法事由，不裁断撤回反诉本身另涉第 238 条时的适用关系。

---

## 诉讼费用的计费基数与负担

[《诉讼费用交纳办法》](https://ipc.court.gov.cn/zh-cn/news/view-399.html)（国务院令第481号，2006年12月19日公布，2007年4月1日起施行）[全文](../corpus/litigation_fee_measures.md)。[CourtFees](../CnLaw/Semantics/Procedural/CivilProcedure/CourtFees.lean) 的 `sources_valid` 核对条款项目位置。以人民币整数分输入，零为已知数值。每分乘以千分率的分子，结果单位为十万分之一元，`yuan` 转为有理数元。未设实收舍入规则。

- 第13条第（一）项、第17条。普通财产案件以请求金额或价额为基数，首档每件50元，后九档仅计各档内部分。`property_tiers` 证明逐段累加等于各档起点累计额加本档增量，`property_mono` 证明全域单调不减。单一上诉人仅按不服一审判决部分的上诉请求数额计费，缺失时待核，不回退到原诉请。
- 第13条第（二）项第1、2目及末款。[CourtFeesPersonal](../CnLaw/Semantics/Procedural/CivilProcedure/CourtFeesPersonal.lean) 校验省级政府规定的每件标准。离婚50至300元，分割财产总额超过20万元的部分加收0.5%。人格权侵权100至500元，损害赔偿超过5万元至10万元的部分加收1%，超过10万元的部分加收0.5%。不涉金额时无加收，金额待核时不推算。基准越界报错，基准待核且加收可算时返回法定闭区间。每个有效结果在区间内，分别取法定上下限即可得到两端值，不推定任何地区实际采用该标准。
- 第10条第（一）项、第14条第（一）项第1、2目、第20条第2款。国内执行有金额或价额时按五档累计，`execution_tiers` 和 `execution_mono` 证明公式及单调性。没有金额或价额时每件50至500元，待核时不报价。申请人不预交，执行后交纳。排除境外裁判与国外仲裁、未参加登记权利人另诉、执行和解及终局负担。
- 第10条第（二）项、第14条第（二）项。单次保全按实际保全额计。不涉及数额或不超过1000元收30元，超出至10万元部分收1%，再超出部分收0.5%。`preservation_cap` 证明未达89.6万元时保留原累计值，从该点起恒为5000元。数额待核时不能套用30元。
- 第10条第（三）项、第13条第（一）项、第14条第（三）项、第36条。`order_triple` 证明支付令申请费乘三还原财产案件标准。`order_cases` 区分已核实的债务人未异议、异议致督促程序终结及证据不足。前两种分别由债务人、申请人负担。后一负担情形下申请人另行起诉，可将申请费列入诉请，能否获偿另判。异议期间未满且暂无记录时用 `unverified`。不处理多项请求部分失效时的分摊。

限已核定适用该版本且应按一般标准计费的事项。第8、9条免交及再审情形、第15、16、18条减半、司法救助、其他减免与外币折算另核。模型不判定个案整体合法性。

---

## 刑事二审何时可以不开庭 (`CnLaw/Semantics/Procedural/CriminalProcedure/CriminalAppealHearing.lean`)

依据[《最高人民法院关于适用〈中华人民共和国刑事诉讼法〉的解释》](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，2021 年 3 月 1 日起施行，第 655 条同时废止法释〔2012〕21号）。以下仅核验该版本三条规则的衔接，不作漏洞认定。

### 先核对案件，再核对发回条件

在同案名单中每名被告人列一次。没有上诉也没有检察院抗诉时，模型返回范围外。输入须已查明，死刑的适用范围、上诉效力及其他法定开庭根据由调用者核实。

- 第 393 条第一款第一项限上诉案件。同一项异议须由被告人、自诉人或二者的法定代理人提出，针对一审认定的事实、证据，且可能影响定罪量刑。不能把不同异议的条件拼在一起。
- 第一款第二至四项涵盖被告人被判死刑的上诉案件、人民检察院抗诉案件和其他应当开庭的案件。第二款的同案情形由 `coDefendantAppeal` 证明，名单顺序不限。
- 第 394 条允许不开庭的两类事由是原判事实不清、证据不足（作为一个整体判断输入）和刑诉法第 238 条规定的程序违法。两类均须经审查认为需要发回。仅在依法可发回且确需发回时将 `needsRemand` 设为真。再次发回的限制等由调用者核实。没有审查结论时不启用例外。未触发第 393 条且例外不成立时，三条规则未决。

### 选择不开庭后还须做什么

`omissionPlan` 仅核验拟不开庭方案。发回例外保留开庭选择。未决案件须另行确认依法不开庭的依据。应开庭或范围外的输入均不生成方案。

第 400 条要求讯问被告人，听取其他当事人、辩护人、诉讼代理人的意见，合议庭全体成员阅卷，必要时提交书面阅卷意见。`allOmissions` 证明每个获准方案均列明前五项义务，必要性判断只影响最后一项。清单不证明义务已履行。

---

## 刑事上诉撤回与一审裁判生效

[最高人民法院关于适用《中华人民共和国刑事诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，第 655 条规定自 2021 年 3 月 1 日起施行，法释〔2012〕21号同时废止）。[CriminalAppealWithdrawal](../CnLaw/Semantics/Procedural/CriminalProcedure/CriminalAppealWithdrawal.lean) 限唯一有效上诉、无抗诉、二审宣告裁判前。第 380 条规定判决十日、裁定五日，自接到文书次日起算。输入已核定的共同届满日和同一日历上的日序号，不处理异日届满、期限调整或第 385 条撤回抗诉。

- 第 383 条第 1 至 3 款。以申请日分流，二审对事实认定、适用法律和量刑的综合结论由外部提供。未确定不等于确有错误。死刑立即执行被告人本人上诉且二审已开庭的特别限制优先，死缓不触发该限制。见 `duty`、`timely_iff`、`grant_iff`、`refusal_iff`、`pending_iff`。
- 第 386 条。`effectiveDay` 要求期内已实际撤回，或期满后申请并经二审裁定准许且裁定书已送达上诉人。仅申请、跨期完成撤回而期内申请、记录倒序或不符上述路径均不推算。死刑及死缓另涉核准（参见第 423、424 条），不输出最终生效日。`none` 仅表示本模型不能确定。见 `withdrawal_iff`、`service_iff`、`missing_evidence`、`invalid_record_iff`、`refusal_blocks`、`never_early`、`last_day`、`judgment_examples`。

---

## 刑事辩护的通知与申请分流（CriminalDefenseNotice）

`CnLaw/Semantics/Procedural/CriminalProcedure/CriminalDefenseNotice.lean` 对同一犯罪嫌疑人或被告人在同一阶段首次判断是否通知。以已核实的事实为输入，年龄按判断时周岁计。以下为自 2022 年 1 月 1 日起所列版本的交集，属于规则核验。

- [刑事诉讼法（2018 年 10 月 26 日第三次修正）](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)第 35 条第 2、3 款、第 278 条、第 293 条与[法律援助法（2022 年 1 月 1 日施行）](https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123065/index.html)第 25 条第 1 款第 1 至 7 项。未有效委托时，办案机关遇任一事由即应通知。分别输入盲、聋、哑与视听言语残疾，分别判断尚未完全丧失辨认或控制自己行为能力的精神病人和不能完全辨认自己行为的成年人。其余包括未成年人、可能判无期或死刑、复核申请、缺席审判和法律法规规定的其他人员。缺席审判由法院核查被告人及近亲属双方的委托。见 `aid_sources`、`duty_iff`、`each_ground`、`absent_iff`、`retained_blocks`。
- [最高法刑诉解释（2021 年 3 月 1 日施行）](https://www.court.gov.cn/fabu/xiangqing/286491.html)第 47、564 条及[两部门死刑复核法律援助规定（试行，2022 年 1 月 1 日施行）](https://www.court.gov.cn/zixun/xiangqing/339361.html)。高院复核死刑独立触发。最高法复核另核归属于被告人本人的有效申请，不将复核本身作为可能判死刑重复输入。无其他事由的成年被告人见 `review_boundary`。死缓期间故意犯罪案件依解释第 47 条第 3 款按相应阶段判断。
- 第 25 条第 2 款仅在其他普通程序审判中给法院通知裁量。见 `permission_iff`、`ordinary_age`、`acceptance`。刑诉法第 35 条第 1 款与法律援助法第 24 条另允许因经济困难或其他原因未委托者本人及近亲属申请。一般申请路径上，提出申请且经认定符合条件才输出指派义务，见 `application_iff`。申请与通知可并存，经济原因不改变通知，见 `notice_independent`。
- `overlapping` 证明多项重合只输出一个通知义务，不推定律师人数上限。`none_iff` 刻画全部空结果，包括已委托，或无强制事由且不在普通程序审判中。解释第 48 条等其他裁量依据、代申请效力认定、期限、律师资历、拒绝及更换均在范围外。
- 年龄示例不叠加地方规定和律师辩护全覆盖试点。[2017 年试点办法](https://www.court.gov.cn/fabu/xiangqing/62912.html)第 2 条第 3 款在其适用范围内要求对其他普通程序一审未委托辩护人的被告人也应通知。适用上述法条基线时须另核时间和地域。

---

## 刑事简易程序的三年分界（`CnLaw/Semantics/Procedural/CriminalProcedure/CriminalSummary.lean`）

依据[《中华人民共和国刑事诉讼法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018 年 10 月 26 日第三次修正）第 214–216、220 条及[最高人民法院关于适用《中华人民共和国刑事诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（2021 年 3 月 1 日起施行）第 359、360、366 条。仅核验两者共同适用期间基层法院管辖的成年自然人公诉案。法院可选择简易程序，检察院建议并非必要条件。

- `admission_iff`、`blocked_iff`、`one_veto` 对应第 214、215 条和解释第 359、360 条。事实清楚、证据充分，无重大社会影响或其他不宜情形。名单须非空，每人均承认罪行、对指控的犯罪事实无异议且经告知后同意简易程序。共同犯罪中一人不认罪或反对程序即阻断全案。逐人排除盲、聋、哑人，尚未完全丧失辨认或控制自己行为能力的精神病人，辩护人作无罪辩护，以及认罪但经审查可能不构成犯罪的情形。
- `duties`、`ordinary_limit`、`fixed_boundary`、`adjacent_witness` 对应第 216、220 条。以外部依法评估的全案最重可能刑罚为输入。有期徒刑限合法整月值，较轻刑罚单列。模型不校验量刑范围。准入后若采用简易程序，两档检察院均应派员出庭。

| 可能刑罚 | 审判组织 | 自受理后审结期限 |
|---|---|---|
| 有期徒刑至多 36 个月或较轻刑罚 | 可独任或合议 | 二十日以内 |
| 有期徒刑 37 个月起 | 必须合议 | 二十日以内，可延长至一个半月 |

`extend` 仅在有延期权时生效，一个半月保留法定单位。解释第 366 条对应的 `reassessment` 证明，在其他条件不变且原由一人独任时，重新评估跨过三年即须转合议庭。第 217 条的当庭确认、审中发现不宜适用后的重新审理（第 221 条、解释第 368 条）及速裁程序均在模型外。本专题仅核验规则，不作漏洞认定。

---

## 辩护律师何时能在会见中核实证据？ (`CnLaw/Semantics/Procedural/CriminalProcedure/DefenseMeeting.lean`)

依据[《中华人民共和国刑事诉讼法》第三十九条第一至五款](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)，采用 2018 年 10 月 26 日第三次修正、[同日施行](https://www.spp.gov.cn/spp/zdgz/201810/t20181026_396789.shtml)的文本。模型复用全国法骨架 `cn_09_001#art39`，只讨论辩护律师会见犯罪嫌疑人、被告人，不处理其他辩护人或通信。

- **核实证据**。在会见中，自案件移送审查起诉当日起可以向犯罪嫌疑人、被告人核实有关证据。此前尚未达到第四款的时间条件，律师仍可了解案情、提供法律咨询。会见不被监听。`evidence_boundary` 采用通常单向流程，不判定退回补充侦查。
- **在押会见**。律师执业证书和律师事务所证明均必需，委托书、法律援助公函至少持有一项。危害国家安全犯罪、恐怖活动犯罪案件，在侦查期间会见在押犯罪嫌疑人另须侦查机关许可。公函不能替代许可。侦查机关事先通知看守所的义务独立于律师材料。
- **安排上限**。`assess` 先报材料不全，再查必要许可。仅对手续齐备的请求输入经外部核定计入第二款上限的整数秒数。模型不处理第一百零五条的适用、起算与节假日换算。普通案件在 48 小时（172800 秒）安排未超上限，再过 1 秒或到 49 小时均超限。未超限不能单独证明已及时安排。模型不判定补件或待许可期间如何计时，也不处理尚未安排的请求。
- **监视居住**。第五款援引第一、三、四款。`needsPermission` 和 `mayVerifyEvidence` 仍分别判断许可与核实证据的条件。`assess` 仅返回第二款不适用，不能据此推断会见无需批准。其他条款下的执行机关审批另论。

这些证明核对规则边界，不作漏洞认定。

各款对应证明

| § | Lean |
|---|---|
| 1–5 | `article39_live` |
| 2 | `complete_iff`, `aid_substitution`, `missing_papers_iff`, `within_iff`, `over_iff`, `ordinary_boundaries` |
| 3 | `permission_iff`, `aid_still_needs_permission`, `missing_permission_iff` |
| 4 | `evidence_boundary` |
| 5 | `surveillance_excluded` |

---

## 电子数据的原件形式与真实性确认（`CnLaw/Semantics/Procedural/CivilProcedure/ElectronicData.lean`）

依据最高人民法院公布的[《最高人民法院关于民事诉讼证据的若干规定》](https://www.court.gov.cn/zixun/xiangqing/212721.html)（法释〔2019〕19号修改决定，2019 年修正，第 100 条规定自 2020 年 5 月 1 日起施行）。本专题直接核对官网文本，未新增库内语料或缺陷登记。

- 第 15 条第 2 款。对当事人提交的电子数据，`original_iff` 穷尽原件、制作者制作的一致副本、直接来源于数据的打印件及直接来源且可显示、识别的其他输出介质。第 1 款视听资料和第 23 条法院调查收集另有规则。
- 第 93 条。`covers_all_factors` 覆盖第 1 款七项，包括系统可靠性、运行异常的影响、防错措施、保存传输提取的完整性及方法、正常往来中形成和存储、经手主体及其他因素。`listed_methods_iff` 列出第 2 款在法院认为必要时可用的鉴定、勘验。综合判断贯穿审查，不对因素打分。
- 第 94 条第 1 款。`ordinary_iff` 对应五项中的任一项，即同一当事人提交或保管的于己不利数据，记录并保存数据的中立第三方平台提供或确认，正常业务中形成，按档案管理方式保管，或依当事人约定方式保存、传输、提取。足以反驳的相反证据排除本款的可确认效力。
- 第 94 条第 2 款。`must_iff`、`may_iff` 和 `review_iff` 划分两款效力。公证机关已公证数据内容时，应当确认优先，除非相反证据足以推翻。反证评价由法院输入。对同一真实性争点，模型假定足以推翻也足以反驳，条文未明定这一蕴含关系。`rebutsOnly` 仅排除普通路径。`review` 表示回到综合判断，不推断数据虚假。

`printout_ladder` 演示无反证且无其他事由时，直接打印件只满足原件形式；增加上述平台确认后可以确认真实性；再加内容公证后应当确认。`form_alone` 与 `confirmation_ladder` 将该区分推广到任意形式。真实性一栏不能补正形式欠缺，也不裁断案件事实。

---

## 电子送达的地址来源与未收悉反证

`CnLaw.Semantics.ElectronicService` 仅处理境内民事诉讼文书。依据[《人民法院在线诉讼规则》](https://www.court.gov.cn/zixun/xiangqing/309551.html)（法释〔2021〕12号，2021 年 8 月 1 日施行）第 29–31 条和[《民事诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日施行）第 90 条。全国库 S003 第 90 条已有规范记录，在线规则直接核对最高法原文。

`permits_iff` 分开核验可认定同意的依据、法院认定及方式能否确认收悉。依据包括明示同意、诉前约定或承诺、在起诉状、上诉状、申请书或答辩状中主动提供接收送达的地址，以及通过回复收悉、参加诉讼等接受已完成的电子送达且未明确反对。最后一项须独立查明，包括查明没有明确反对。第 30 条的电话、平台或线下确认和告知事项由外部核实。确认地址本身不能替代同意认定。

`basis` 对主动提供或确认的地址按系统到达判断。仅能确认属本人时，回复收悉或依内容作出相应诉讼行为直接成立；只有系统已阅反馈或其他足以证明收悉的证据时适用推定。系统错误、地址非本人使用、非本人阅知等情形须能证明未收悉才排除推定。`rebuttal_changes_iff` 固定其他事实证明这一界限。相互矛盾的证据须先由法院评价。`none` 仅表示该路径未获支持。

`day_iff` 将效力依据与特定系统到达日分开，日期缺失时不推算。按[民诉法解释](https://www.court.gov.cn/zixun/xiangqing/353651.html)（2022 年修正，4 月 10 日施行）第 135–136 条，外部按法院系统显示发送成功日核定到达日，受送达人证明日期不一致时采其证明的到达日，并核查送达地址确认书。第 31 条第 4 款按最先完成的有效送达时间确定效力，`earliest` 仅在同一内容各有效渠道日期均已核定时比较到日，不排序日内时刻。全程留痕、制作具有送达回证效力的电子凭证及按请求提供判决书、裁定书、调解书纸本的义务另行核查。

---

## 外国法查明中的提供义务与协助

[最高人民法院关于适用《中华人民共和国涉外民事关系法律适用法》若干问题的解释（二）](https://www.court.gov.cn/zixun/xiangqing/419042.html)（法释〔2023〕12号，2024 年 1 月 1 日起施行）第 1、2、9、10 条对应 `CnLaw.Semantics.ForeignLawAscertainment`。限法院审理涉外民商事案件，适用外国法及选法事实已经确定。第 13 条规定与此前司法解释不一致时以本解释为准。第 12 条港澳法律可参照适用且另有规定从其规定，留在模型外。

第 1 条的 `responsibilities` 首项是法院查明义务，次项在选法时表示当事人提供义务，未选法时表示法院可以请求协助。第 2 条按第一款七项区分途径，不判断同项内渠道是否不同。某次查明无果、内容不明确或不充分，下一步须换途径（`followUp_iff`）。仅请求双方协助而均未交，不能单凭这一点认定不能查明（`party_request_only`）。换途径本身不证明已尽合理努力。

第 9 条第一款由法院考虑办理手续等所需时间定期。申请适当延期并具体说明无法按期提供的理由，法院可视情准许（`mayExtend_iff`）。用同一单位的自然数时点，原截止点加已准延长量仍在期内（`extension_window`）。具体理由与未提供有无正当理由分别核定。第二款的许可须有选法、已过法院所定有效期限、无正当理由未按期提供（`permission_iff`）。缺期限或提供情况待核时，`assess` 对该依据返回 `none`。补查与许可分别核验，不推定相互豁免，也不排除其他认定依据。

第 10 条按实际裁判核验。适用外国法须载明查明过程和内容，认定不能查明须载明理由（`record_requirements`）。

---

## 涉外继承的财产分流、遗嘱方式与效力

[《中华人民共和国涉外民事关系法律适用法》](https://wb.flk.npc.gov.cn/flfg/PDF/28487fc272234eddb41ba40d04d48188.pdf)（2010 年 10 月 28 日通过，2011 年 4 月 1 日施行）第 19、20 条及第四章第 31–35 条对应 `CnLaw.Semantics.ForeignSuccession`。仓库全国骨架为 `CnLawNational.S.CivilCommercial.S022`。[最高法适用该法解释（一）](https://cicc.court.gov.cn/html/1/380/385/12831.html)（2020 年修正，2021 年 1 月 1 日施行）第 10、11 条要求先决问题按其自身性质选法，多项涉外民事关系分别选法。以下限适用上述版本的涉外案件，身份等先决问题已另行处理，争点和财产性质依第 8 条定性。

- 第 19、20 条。立遗嘱与死亡两个时点分别输入。单一国籍取该国法，多重国籍取有经常居所的国籍国法，在所有国籍国均无经常居所才取最密切联系的国籍国法。无国籍或国籍不明转取经常居所地法，经常居所地依法认定不明才转取现在居所地法。待查与认定不明分开，现居所不能证明在某国籍国确有经常居所（`residence_missing`、`multiple_iff`、`fallbacks`）。多重国籍分支所属情形与最密切联系均由外部核定。
- 第 31、34、35 条。法定继承对动产取死亡时经常居所地法，对不动产取不动产所在地法。财产类别或所需连接点缺失时留待核实（`intestacy_iff`、`intestacy_missing`）。遗产管理用相应遗产所在地，无人继承遗产的归属用死亡时所在地，后者仅在无人继承已核定后查询（`situs_rules`、`distinct_situs`）。何时核定第 34 条的所在地交由外部判断。任意长度的争点清单分批计算保持位置和未决项（`batch_split`、`batch_missing_iff`）。
- 第 32、33 条。遗嘱效力的候选为两个时点各自的经常居所地法和国籍国法。只有四项均已核定且指向同一法域时 `uniqueEffect` 才返回该法域，分歧或缺项返回 `none`，保留全部连接点，不设优先级（`effect_iff`、`unique_iff`、`unique_missing_iff`）。遗嘱方式另可依行为地法，行为地本身不增加效力候选（`form_extra_iff`、`act_irrelevant_to_effect`、`place_alone`）。
- `fits` 逐法域输入方式是否符合。任一项符合即在方式上成立，尚无符合项且有未决项时待核，全部核实且均不符合才报告未命中（`established_iff`、`review_iff`、`noMatch_iff`）。在连接点固定且保留已有肯定结论时，新增核验不能推翻方式成立（`positive_persists`）。

例中立遗嘱时经常居所地为 A，死亡时为 B，两个时点均仅有 A 国籍。仅遗嘱行为地 C 的法律认可该方式时，方式成立，效力仍保留 A、B 两地候选。模型只核对连接点和给定的方式符合性，不判断遗嘱实质效力、遗产份额或个案最终选法。第 2、4–6、9、10 条的特别规定、强制适用、公共利益、多法域、排除反致及外国法查明另核，外国法查明另见[解释（二）](https://www.court.gov.cn/fabu/xiangqing/419042.html)（2024 年 1 月 1 日施行）。

---

## 共同诉讼中自认效力的逐人判断与阻断

[《最高人民法院关于民事诉讼证据的若干规定》](https://www.court.gov.cn/zixun/xiangqing/212721.html)（法释〔2019〕19 号，2020 年 5 月 1 日起施行）第 3 至 9 条。模块 `CnLaw.Semantics.JointAdmission` 对同一方按名单顺序每人取一个最终意见。仅处理对方主张、于各人不利的同一事实。依第 8 条排除[民诉法解释（2022 年修正）](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)第 96 条第 1 款所列事实及与已查明事实不符的情形。

第 3 条的于己不利陈述和明确承认均可输入 `acknowledged`。代理人自认须先核查委托书是否明确排除该事项、本人是否在场明确否认（第 5 条）。限制或附条件承认由法院综合判断（第 7 条）。法庭辩论终结前撤销自认，经对方同意或自认出于胁迫、重大误解，法院应准许并作出口头或书面裁定（第 9 条）。上述审查均在输入前完成。被撤销的自认本身不再计入，也不自动转成否认或沉默。无法归入三类意见时不运行模型。

| 条款 | 可执行规则 | 证明 |
|---|---|---|
| 第 3、4 条及第 6 条第 1 款 | `individual`、`ordinary` 逐人判断，说明和询问缺一不可，且须仍未明确表态才拟制承认 | `individual_iff`、`ordinary_at` |
| 第 6 条第 2 款结合第 4 条 | `necessary` 对空名单返回 `none`。任一人否认即阻断，优先于其他人的待定状态。无人否认但尚有沉默者未完成说明询问时待定 | `empty_iff`、`blocked_iff`、`denial_blocks`、`pending_iff` |
| 第 3、4、6 条合用 | 非空名单中人人自认或符合拟制条件才对全体生效。若全员持续沉默，逐人适用第 4 条。单人名单仅检验算法边界，诉讼类型由外部确定 | `effective_iff`、`silence_boundary`、`pair_examples` |

---

## 承租人排除不带租执行的双重顺位

[《最高人民法院关于审理执行异议之诉案件适用法律问题的解释》](https://www.court.gov.cn/zixun/xiangqing/471731.html)（法释〔2025〕10号，依第二十三条自 2025 年 7 月 24 日起施行）第二十条第一款，对应 `CnLaw/Semantics/Procedural/CivilProcedure/LeaseExecution.lean`。

| 已查明事实与时间边界 | 核验定理 |
| --- | --- |
| 案外人请求限于租赁期内，与被执行人签订合法有效书面租赁合同，合法占有使用同一标的，已依约付租。付租不另设查封前付清门槛 | `missing_condition` |
| 一般债权要求签约、占有使用均在查封前。任一与查封同时或更晚，两类条件均不齐备 | `ordinary_iff`、`at_or_after_seizure` |
| 抵押权另要求两事均在抵押权设立前。查封不晚于设立时，两种测试等价 | `mortgage_iff`、`mortgage_implies_ordinary`、`same_when_seized_first` |
| 共同要件齐备时，仅满足一般债权条件当且仅当抵押权设立 ≤ 两事中较晚时点 < 查封 | `ordinary_only_iff`、`converse_fails`、`possession_boundary` |

限案外人已就不带租拍卖、变卖等提起执行异议之诉。时点以保留真实顺序的自然数表示，抵押权设立时间由外部认定。第二十条第二、三款的带租执行异议及后续诉讼、第二十一条虚假诉讼审查另行处理。`qualifies` 返回假仅表示第一款支持条件未齐备，不推定裁判结果或立法缺陷。

---

## 调解协议司法确认的申请与审查

[《中华人民共和国民事诉讼法》](https://enipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日起施行）第 205、206 条与[最高人民法院民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年修正，2022 年 4 月 10 日起施行）第 351–358 条。解释第 351、352 条所引旧法第 201 条对应现第 205 条。以下为 `CnLaw.Semantics.MediationConfirmation` 的规则映射。

- `review_iff` 和 `unmet_blocks` 要求经依法设立的调解组织调解达成协议，双方本人或合格代理人共同申请。输入为连续日序号，同日须已生效。依第 85 条起日不计入三十日。仅计算普通期间，休假日届满、交邮在途及第 86 条顺延另核。条件欠缺单独标记，不能据此扩张第 355 条的列举。
- `invited_iff` 仅认邀请先行调解的法院。`local_courts`、`level_exclusive` 对自行调解按双方各自住所、标的物及各参与调解组织所在地匹配基层法院，应由中院管辖时改用相应中院。地域对应关系和级别由外部核定。共同申请至多个有管辖权的法院时，`first_filing_controls` 使用已核实的最先立案法院，单院申请填 `none`。
- `refusal_iff` 与 `exclusion_both_stages` 覆盖第 355 条两款。排除事由可并存，包括超出法院受理范围、受申请法院无管辖权、请求确认婚姻或亲子或收养等身份关系无效、有效或解除、适用其他特别程序或公示催告或破产程序、涉及物权或知识产权确权。管辖由模型计算，其余由外部认定。
- 第 353、354、356、357 条的申请形式、材料、核实与撤回另核。对已受理并进入裁定阶段的案件，`dismissal_iff`、`review_outcomes`、`enforcement_iff` 结合申请条件与法院审查结论（含第 358 条）区分驳回、确认有效及对方可申请执行。第 206 条驳回后的调解变更、另达协议或起诉不在模型内。

---

## 普通民事执行中的网络司法拍卖

[《最高人民法院关于人民法院网络司法拍卖若干问题的规定》](https://www.court.gov.cn/zixun/xiangqing/24391.html)（法释〔2016〕18号，2016年5月30日通过，2017年1月1日起施行）以[收录全文](../corpus/online_judicial_auction.md)为准。金额以分计，期间和有效出价事实由外部核定。

| 条款 | 可执行核验 | 适用边界 |
|---|---|---|
| 第10条 | [首拍](../CnLaw/Semantics/Procedural/CivilProcedure/OnlineAuctionPrice.lean)核对保留价等于起拍价，最低整分为参照价乘七除十向上取整 | 有评估用评估价。确认未评估且市价适用时用市价，核对征询当事人意见。材料缺失不能替代未评估的认定 |
| 第12条第1款、第26条 | [公告与再拍](../CnLaw/Semantics/Procedural/CivilProcedure/OnlineAuctionPrice.lean)核对法定途径与平台同时公告、分类提前期、流拍后同平台30日内再拍及降幅上限20% | 无人出价须有证据。再流拍可以依法在原平台变卖，保留其他处置可能 |
| 第16条 | [逐人通知](../CnLaw/Semantics/Procedural/CivilProcedure/OnlineAuctionNotice.lean)核对公告发布前三日通知或无法通知时附理由的平台公示满五日 | 书面明确放弃可免通知。只有经通知且确认未参拍的优先购买权人才视为放弃，逐人结论不随名单重排改变 |
| 第17条 | [保证金](../CnLaw/Semantics/Procedural/CivilProcedure/OnlineAuctionDeposit.lean)核对起拍价的5%至20%闭区间及申请执行人应补差额 | 另核实名、参拍前交纳及第18、19条资格确认。身份或申请执行人债权待核不能据以免交 |
| 第23、25条 | [履行](../CnLaw/Semantics/Procedural/CivilProcedure/OnlineAuctionDeposit.lean)分开计算竞价结束后退还或解冻、成交后划转冻结款的24小时及公告余款期限 | 买受人保证金可以充抵。划转由网络服务提供者办理，划转款和买受人余款均须进入法院指定账户 |

参照价或前次起拍价为零时待核。再拍公告早于首次流拍的记录转人工核对时序。替代公示以竞买开始时为保守观察点，届时未满五日只表示尚未证成，后续效力另核。余款只记录核实买受人成交后足额交至指定账户的时点。

[法〔2024〕238号指导意见](https://www.court.gov.cn/fabu/xiangqing/448211.html)（2024年10月29日）第4点限制网络询价的适用。本模型排除特殊复杂财产、刑事涉财执行及无保留价拍卖，包括第5点所列情形。依第7点，二拍流拍后，债权人申请以物抵债或第三人申请以流拍价购买的，法院应当通知被执行人。被执行人主张高于流拍价自行处置的，法院经审查可以允许。第27条及指导意见第9点涉及的合议、报批另核。模型不计算竞价顺延、同价顺位或悔拍后果，不判断整场拍卖效力。

[《最高人民法院关于人民法院确定财产处置参考价若干问题的规定》](https://www.court.gov.cn/fabu/xiangqing/114831.html)（法释〔2018〕15号）自2018年9月1日起施行。第2条规定，人民法院可以采取当事人议价、定向询价、网络询价、委托评估等方式确定财产处置参考价，第30条要求拍卖参照参考价确定起拍价。依第35条第2款，最高人民法院此前公布的司法解释和规范性文件与该规定不一致的，以该规定为准。个案须另核两份规定的衔接。本模型仅计算已核定的第10条评估价或适用市价分支。议价或询价结果能否作为个案的适用市价，须另核其来源、程序和适用口径。仅有参考价记录且适用性待核时，保留待核。现有法源未明确替代公示满五日的统一观察时点，仍采用上述保守口径。

---

## 网络司法拍卖的滚动截止与同价优先权

[《最高人民法院关于人民法院网络司法拍卖若干问题的规定》](https://www.court.gov.cn/zixun/xiangqing/24391.html)（法释〔2016〕18号，2017 年 1 月 1 日起施行）第 20 条第 1、2 款与第 21 条各款对应 `corpus/online_judicial_auction.md` 和 `CnLaw/Semantics/Procedural/CivilProcedure/OnlineJudicialAuction.lean`。这是连续竞价的规则核验。

- `auction` 回放平台服务系统的完整有效报价流。初始竞价期至少 24 小时，起拍价限正整数分。时间采用整数毫秒，开拍时刻计入，当前截止时刻排除。同毫秒依已查明的入系统先后排列。这些是回放约定。恰早五分钟报价，截止不变。此后每次有效报价都从入系统时起再计五分钟（`window`、`deadline_mono`、`losing_match_extends`）。
- 依第 19、27 条，法院确认的优先顺序编码为正数，越大越优先，普通竞买人为零。只有优先购买权人可追平。`outcome` 和 `priority_protected` 证明胜者来自原流，价最高，且任何最高价出价人的顺位都不会高于胜者。`retain` 证明同价同序时先出价人保持领先。
- 资格、代码与顺序的一致性、增价幅度合规性须在输入前核实。回放拒绝低于起拍价、倒序、逾期等不合前提的记录，整个回放返回 `none`。合法设置下无人出价返回 `unsold`（第 26 条）。不处理第 28 条暂缓、中止，第 31 条撤销或第 22 条所有权转移。

---

## 人民调解协议何时生效？记录和分存怎样核验？

[《人民调解法》](https://www.audit.gov.cn/n7/n34/n58/c109685/content.html)（2010 年通过，2011 年 1 月 1 日起施行）第 28–32 条，对应全国库诉讼与非诉讼程序法 S009 和 [Agreement](../CnLaw/Semantics/Procedural/PeopleMediation/Agreement.lean)。限普通民间纠纷经人民调解委员会调解、尚未经司法确认的情形。各方真实自愿达成同一协议的事实和日期、主体及内容的合法性由外部核实。`unverified` 表示达成协议尚未证实。未能求得生效日仅表示证据或输入不足，不能据此宣告协议无效。

- 第 28、30 条。各方认为无需制作协议书并采取口头方式时，自达成协议之日生效。人民调解员负有记录协议内容的义务。`oral_record_independent` 将生效日与记录是否完备分开。若未证实各方同意免作协议书，单有记录不能推出该口头路径的生效日（`oral_not_established`）。
- 第 29 条。每名当事人一行，填同一文本上首次合格的签名、盖章或按指印。名单完整性、无重复及签章真实性外核，少于两人直接拦截。另须人民调解员签名、人民调解委员会盖章。各项动作以达成协议后的日数计，同日为 0。只要有一项缺失，便不能确定协议书生效日（`written_missing_iff`）。材料齐全时，模型取所有必要动作首次齐备之日。任意调换名单顺序或在同一天更换合格方式均不改变日期（`party_order_independent`、`equivalent_marks`）。
- 各方各执一份和委员会留存一份由 `copy_check_iff` 单独检查。第 29 条第一款列举可记载的事项，模型未将其设为签章条件。假设第 7 日达成协议，三方分别在第 7、8、10 日签名、盖章、按指印，调解员第 9 日签名、委员会第 7 日盖章。即便第三方尚未取得副本，形式齐备日仍为第 10 日，分存检查未通过（`copy_independent`）。
- 第 31 条。`dutiesBy` 按核验日提示已生效协议的约定履行及委员会监督、督促义务（`oral_iff`、`written_by_iff`），不判断给付到期或违约。第 32 条单看已证实达成协议后是否发生履行或内容争议，一方即可据该条提起诉讼。该条事由独立于记录、分存及书面形式证据是否齐备（`dispute_iff`），不预测法院受理或裁判结果。

不处理劳动争议等特别程序、在线调解、法院调解或强制执行。第 33 条的司法确认另见[民诉司法确认专题](mapping/procedural/mediation-confirmation.md)，本模块不重复计算申请期间。

---

## 认罪认罚案件的量刑建议审查

[刑事诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_48b3b0c3f954448e996602a71fc6f878.html)（2018年10月26日第三次修正并施行）第201条，[最高人民法院关于适用《中华人民共和国刑事诉讼法》的解释](https://www.court.gov.cn/zixun/xiangqing/286491.html)（法释〔2021〕1号，2021年3月1日起施行）第353、354条。[Lean 模型](../CnLaw/Semantics/Procedural/CriminalProcedure/PleaSentencingReview.lean)限已有量刑建议的一审普通程序认罪认罚案件，排除第353条第2款速裁安排。

- 第201条第1款的五项例外为行为不构罪或不应追究刑责、违背意愿认罪认罚、被告人否认指控的犯罪事实、起诉与审理认定罪名不一致、其他可能影响公正审判的情形。命中任一项即停止本模型的后续推理，不推定禁止调整。事实清楚但罪名不一致时另见解释第352条的听取意见要求。
- 无例外时，法院经审理认为建议明显不当、被告人异议、辩护人异议三者有一，即有第201条第2款与解释第353条第1款的调整授权（`permission_iff`）。三者均无则一般应当采纳指控罪名和量刑建议。原建议与新建议是否明显不当分别由法院依第354条根据审理认定的犯罪事实、认罪认罚具体情况，结合法定刑、类似案件刑罚适用等审查，作为外部输入。
- 在调整分支，未调或调整后仍明显不当，法院应当依法判决（`judgment_iff`）。调整后未达明显不当只排除该句的触发，不能据此推定新建议适当。
- 配套程序另见[五部门关于适用认罪认罚从宽制度的指导意见](https://www.court.gov.cn/zixun/xiangqing/506411.html)（高检发〔2026〕5号，第71点规定自发布之日起施行，取代2019年版）第47至49点。例外情形不予采纳，不采纳须说明理由和依据。建议明显不当或异议有理有据时，法院应告知检察院。接通知后检察院应认真审查，认为法院建议合理应调整，认为不当应说明理由和依据。拟调整须重新听取意见，被告人及其辩护人或者值班律师不同意且没有新事实和证据的，不应调整。法院认为调整后适当的应予采纳。这些后续要求不由模型的初始授权判定。

---

## 复议后行政诉讼的共同被告与举证

[行政诉讼法](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html)第 26 条第 2 款（2017 年修正，2017 年 7 月 1 日施行）与[最高人民法院关于适用行政诉讼法的解释](https://www.court.gov.cn/zixun/xiangqing/80342.html)第 22、133–135 条（2018 年 2 月 8 日施行）。[Lean 模型](../CnLaw/Semantics/Procedural/AdministrativeLitigation/ReconsiderationDefendants.lean)按同一原机关、同一复议机关的一份复议决定逐项归类，处理内容的顺序不影响结果（`order_independent`）。法条款位由 `sources_live` 核验，解释另据最高法院原文。

| 依据 | 条件与效果 | 定理 |
|---|---|---|
| 法第 26 条第 2 款，解释第 22 条 | 主要事实证据或规范依据改变而处理结果不变，按维持处理。改变结果、确认无效、确认违法通常由复议机关单独作被告。仅因违反法定程序确认违法且处理结果不变，适用例外。 | `revisions`、`changed_iff`、`declarations` |
| 解释第 133、134 条 | 驳回申请或请求通常计入维持。因不符受理条件驳回或理由不明则另核。维持并存改变或不予受理内容，两机关仍为共同被告，按原机关确定级别管辖。 | `dismissal_exception`、`mixed_iff`、`joint_iff`、`original_level_iff` |
| 解释第 134 条第 1 款 | 单纯维持时，只诉一方应先告知追加。原告不同意，法院将另一方列为共同被告。 | `advise_first`、`court_adds_iff`、`refusal_after_revision` |
| 解释第 135 条 | 维持时一并审查两行为。原行为由两机关共同负举证责任，可由其中一家实施举证。复议决定由复议机关负责举证。共同被告案中，复议机关在复议程序中依法收集、补充的证据可用作认定二者合法的依据。 | `both_reviewed`、`original_shared`、`review_burden`、`evidence_iff` |

空输入、内容未明、单独不予受理、只有改变与不予受理并存的案件均另核。因不符受理条件驳回与不予受理分开录入。混合决定只推共同被告、级别管辖依据及第 135 条第 3 款的证据使用规则，追加与审查范围留待另核。未推定证据必被采信。

---

## 实现担保物权特别程序中的部分争议

[《中华人民共和国民事诉讼法》](https://ipc.court.gov.cn/zh-cn/news/view-6231.html)（2023 年修正，2024 年 1 月 1 日起施行）第 207、208 条与[最高人民法院民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)（2022 年 4 月 10 日起施行的修正版）第 359–370 条合读。解释第 359 条所引旧第 203 条对应现第 207 条。模型限申请人适格、管辖正确且已依法受理的可分金钱请求。权利质权、专门法院管辖和混合担保实现顺序等前提由外部核定。排除仲裁分流，特别是[担保制度解释](https://www.court.gov.cn/zixun/xiangqing/282721.html)（2021 年 1 月 1 日起施行）第 45 条第 2 款所涉以担保合同仲裁条款主张驳回的情形，其争议部分涉及仲裁告知。

`SecurityRealization.review` 以分接收总额和法院依第 369 条审查后认定的实质性争议额，不能直接把提出异议的金额当作争议额。总额为零或争议额超出总额返回 `none`。依第 370 条第（三）项，全部争议时驳回并告知申请人起诉。存在无争议余额时，假定该余额的实现条件及其他法定要求可统一评价。尚未查明则模型暂不判断，明确不符合则依第 208 条驳回，当事人可以起诉。条件成就时适用第 370 条第（一）、（二）项，无争议应准全额，部分争议仅可就无争议部分准许拍卖、变卖。

`discretionary_iff` 证明可准上限与正争议额之和恰为总额，且上限为正。`partial_ceiling` 排除任何超额，`ceiling_change` 证明固定总额下两次部分争议的上限随争议额增加等额下降。这是可分请求的金额推论，保留法院裁量，不认定漏洞。

---

## 第三人撤销之诉的对象和程序排除

[民事诉讼法](https://enipc.court.gov.cn/zh-cn/news/view-6231.html)第 57–59 条（2023 年修正，[2024 年 1 月 1 日起施行](https://www.court.gov.cn/xinshidai/xiangqing/410562.html)）与[民诉法解释](https://ipc.court.gov.cn/zh-cn/news/view-6228.html)第 290、293–295 条（2022 年修正，4 月 10 日起施行）对应 `CnLaw.Semantics.ThirdPartyRevocation`。全国库 `N.Procedural.S003.Part001` 的 `i_90` 已抽取第 59 条第 3 款。

`prerequisites_iff` 要求第三人认为有独立请求权，或虽无独立请求权但同处理结果有法律上的利害关系。须未被列为生效文书当事人，且无过错或无明显过错。未参诉事由分为不知诉讼、申请未获准、知情但客观不能及其他不可归责事由。向作出生效文书的法院起诉，提供覆盖不可归责未参诉、内容错误、该错误损害本人民事权益三项的证据材料。

`deadline_iff` 从知道或应当知道受损的较早时点算至起诉，满六个月当天仍在期内，再多一天即超期。解释第 127 条规定该期间不适用诉讼时效中止、中断、延长。输入为外部核定的整自然月与余日，起算、月末、休假日及交邮已在外部处理。余日达到 31 日即拒绝，具体月长在外部核定。仅输入时序有效、事实齐备且材料对应同一争议项的记录。

`passes` 每次检查一个争议项。`reasons_never_pass` 排除单争理由。`operative_iff` 与 `mediation_iff` 仅保留判决、裁定主文或调解书处理民事权利义务的结果，排除身份内容及特别、督促、公示催告、破产等非讼程序。对生效裁判另排除第 57 条代表人诉讼未参加登记的权利人、第 58 条公益诉讼中相关行为的受害人。这里按第 295 条第 3、4 项的“生效裁判”限于判决、裁定理解，未据此推断调解书当然可诉。

仅核对所列条件。解释第 301 条第 2 款规定的执行异议被驳回后应走再审的情形在输入范围外。模型不决定第 291 条立案或第 298 条实体处理，不认定立法缺陷。

---

## 全国 300 部现行法律 M3.4 Z3 数值与边界求解的 10 大新证成专题

2026 年 12 月面向全国 300 部现行有效法律（23,258 条/正文单元、37,894 款，锁定 `lexifina/china-law@8cfb75cfc5`，结合 Layer-2 导出的 6,937 条数值/罚则规则与 2,079 组张力候选）运行确定性 Z3 `4.15.4` 数值与边界自动求解引擎，以 **5/5（100.0%）** 基准召回率复现既有数值缺陷并检出 **36 项**高置信问题（含 6 项此前双推理模型扫雷漏检的【Z3 独家】新发现）。对其中的 **10 大全新非重复专题（覆盖 22 处具体条款，零重合于 `NationalSweepDiscoveries.lean` 的 10 项基准）** 建立纯 Lean 4.36.0 模型、反例见证、全称倒挂/无解/冲突区间刻画与单调/无冲突修法补丁证明（共 **38 条**公开定理，全部纳入 `CnLaw/AxiomAudit.lean` 纯内核公理审计）。[Lean 模型](../CnLaw/Findings/NationalZ3Discoveries.lean) · [全网 Z3 求解报告](../reports/national_300_z3_audit.md) · [机读发现表](../results/national_300_z3/z3_findings.json) · [求解引擎](../scripts/national_z3_sweep.py)

| 涉及法律与条款 | 问题类型与核验内容 | Lean 公开定理（`CnLaw.Semantics.NationalZ3Discoveries.*`） |
|---|---|---|
| 【Z3 独家】《地方各级人民代表大会和地方各级人民政府组织法》（2022 修正）第 27 条第 1 款 × 第 29 条第 3 款 | 常务委员会委员差额比例 `[1/10, 1/5]`（第 29 条第 3 款另行选举强制适用且无小名额例外）在应选 `1–4` 名时自然数域严格无解；全称刻画可解当且仅当 `seats ≥ 5`，补齐 1–4 人差额 1 人补丁后恒有解。 | `localOrg_art27_art29_small_seats_unsat`、`localOrg_art27_art29_solvable_iff`、`localOrg_art27_art29_patched_always_solvable` |
| 《中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法》（2021 修正）第 19 条第 2 款 | 军人代表大会换届选举差额比例 `[1/5, 1/2]` 在应选 1 名代表时自然数域严格无解（第 30 条第 2 款仅修补“另行选举”）；对照应选 2 名唯一解 `3`，补齐单名额 2 名候选人补丁后恒有解。 | `plaElection_art19_one_seat_unsat`、`plaElection_art19_two_seats_unique`、`plaElection_art19_patched_always_solvable` |
| 《商业银行法》（2015 修正）第 73 条第 2 款、第 79 条第 1 款 | 违法所得 49,999 元罚款上限 50 万元，刚满 50,000 元按 5 倍上限反腰斩至 25 万元（`[5 万元, 10 万元)` 全区间倒挂）；分界调至 10 万元与低档上限对齐 25 万元两套补丁均全称单调不降。 | `commercialBank_art73_art79_ceiling_inversion_witness`、`commercialBank_art73_art79_inversion_band`、`commercialBank_art73_art79_patchA_monotone`、`commercialBank_art73_art79_patchB_monotone` |
| 《矿产资源法》（2024 修订，2025-07-01 施行）第 67 条第 1 款 | 采矿权人无证开采市场价值 99,999 元罚款上限 50 万元，刚满 100,000 元按 3 倍反降至 30 万元（`[10 万元, 50/3 万元)` 全区间倒挂）；取 `max 50万元 (3v)` 补丁全称单调不降。 | `mineral_art67_ceiling_inversion_witness`、`mineral_art67_inversion_band`、`mineral_art67_patched_monotone` |
| 《野生动物保护法》（2022 修订，2023-05-01 施行）第 55 条第 1 款 | 非法交易服务违法所得 4,999 元上限 10 万元，刚满 5,000 元按 10 倍上限反腰斩至 5 万元（`[5,000 元, 10,000 元)` 全区间倒挂）；分界调至 10,000 元补丁全称单调不降。 | `wildlife_art55_ceiling_inversion_witness`、`wildlife_art55_inversion_band`、`wildlife_art55_patched_monotone` |
| 《公司法》（2023 修订，2024-07-01 施行）第 252 条 | 虚假出资/未按期出资“情节严重”（5%–15%）相对一般情形（5 万–20 万元）在 `< 400/3 万元` 上限倒挂、`< 100 万元` 下限倒挂、`< 100/3 万元` 出现加重档上限低于轻档下限的全区间倒挂；增设一般档保底补丁后全称保序。 | `company_art252_complete_interval_inversion_witness`、`company_art252_inversion_bands`、`company_art252_patched_order_preserving` |
| 《证券法》（2019 修订，2020-03-01 施行）第 181 条第 1 款 | 欺诈发行“已经发行证券”（募资 10%–100%）相对“尚未发行证券”（200 万–2,000 万元）在 `< 2,000 万元` 双倒挂、`< 200 万元` 全区间倒挂（对照同条第 2 款已有 2,000 万元兜底）；对齐第 2 款补齐保底后全称单调保序。 | `securities_art181_complete_interval_inversion_witness`、`securities_art181_inversion_bands`、`securities_art181_patched_monotone` |
| 《反垄断法》（2022 修正）第 56 条第 1 款、第 58 条、第 62 条（兼验第 63 条加重倍数） | 第 58 条有害集中（10% 销售额、无零销售额兜底）在 `[0, 5,000 万元)` 反低于无害集中 500 万元上限（且第 63 条 2–5 倍加重不改变倒挂方向）；第 56 条第 1 款与第 62 条分别在 `(0, 5,000 万)` / `(0, 3,000 万)` / `(0, 5 亿)` 全区间倒挂；统一增设 500 万元兜底后全称单调不降。 | `antimonopoly_art58_harmful_below_harmless_witness`、`antimonopoly_art58_inversion_band_and_art63`、`antimonopoly_art56_zero_and_unimplemented_witness`、`antimonopoly_art62_obstruction_inversion_witness`、`antimonopoly_art62_inversion_band`、`antimonopoly_patched_monotone` |
| 《公司法》（2023 修订）第 265 条第（二）项 & 《公共文化服务保障法》（2016）第 62 条第 1 款 | 前者对 50% 出资/持股同时使用严格“超过”与“低于”致 50% 控股股东定义真空（改为“不超过”后严格互斥完备）；后者在 5,000 元处同时命中“五千元以上”（必处 2–5 倍）与“五千元以下”（可处 1 万元以下）致边界冲突重叠（低档改为“不足五千元”后互斥且上限单调）。 | `company_art265_exact_fifty_percent_gap`、`company_art265_patched_partition`、`publicCulture_art62_boundary_overlap_at_5000`、`publicCulture_art62_patched_disjoint_and_monotone` |
| 《公证法》（2017 修正）第 18×24 条、《立法法》（2023 修正）第 13 条、《行政复议法》（2023 修订）第 20 条 × 四部旧法（含 5 处【Z3 独家】） | 分别证明 65 周岁任职资格与免职边界重叠、授权期限 `1–5` 个月时届满前 6 个月报告无自然数解，以及《烟草专卖法》第 41 条、《进出境动植物检疫法》第 44 条、《注册会计师法》（2014 固定镜像）第 11/13/41 条与《矿山安全法》第 45 条共 6 处 15 日旧法复议期在第 16–60 日与《行政复议法》60 日底线直接冲突；配套补丁全称无冲突。 | `notary_art18_art24_age_65_overlap`、`notary_art18_art24_patched_disjoint_and_exhaustive`、`legislation_art13_short_auth_report_unsat`、`legislation_art13_patched_always_solvable`、`reconsideration_15day_clashes_with_art20`、`reconsideration_patched_consistent` |

---

## 全国 300 部现行法律语义体检（宪法、宪法相关法、民法商法、行政法）纯 Lean 4 形式化证明（Part A）

面向全国 300 部现行法律语义体检报告第 1–4 部门（[`01_constitution.md`](../reports/national_300_semantic_audit/01_constitution.md)、[`02_constitutional_related.md`](../reports/national_300_semantic_audit/02_constitutional_related.md)、[`03_civil_commercial.md`](../reports/national_300_semantic_audit/03_civil_commercial.md)、[`04_administrative.md`](../reports/national_300_semantic_audit/04_administrative.md)，共计 **211 项**待复核候选，含 **67 项**高优先级疑似立法技术瑕疵及民商法尚未证成的 Z3 发现 `5ae7d687730c`），本专题新增 **3 个纯 Lean 4.36.0 证明模块**（共 **189 条**公开定理，零 `sorry`、零自定义公理、仅依赖标准逻辑公理）：新证成 **147 项**候选条目（其中覆盖全部未证高优先级条目 52/52，叠加既有 `NationalSweepDiscoveries.lean` / `NationalZ3Discoveries.lean` 交叉索引的 **15 项**，实现 67/67 高优先级 **100%** 机器证成），其余 **49 项**属开放纹理法学解释/政策裁量问题，如实记为 `doctrinal_review_only` 交由法学专家复核。[宪法与宪法相关法 Lean 模型](../CnLaw/Findings/NationalAudit/Constitutional.lean) · [民法商法 Lean 模型](../CnLaw/Findings/NationalAudit/CivilCommercial.lean) · [行政法 Lean 模型](../CnLaw/Findings/NationalAudit/Administrative.lean) · [机读证明索引](../results/national_300_semantic_audit/proof_index_part_a.json)

| 部门 | 候选总数 | 新证成候选 | 新证公开定理 | 既有交叉索引 | 纯法学复核 | Lean 证明模块 |
|---|---:|---:|---:|---:|---:|---|
| 宪法 | 1 | 1 | —（并入宪法相关法） | 0 | 0 | [`Constitutional.lean`](../CnLaw/Findings/NationalAudit/Constitutional.lean) |
| 宪法相关法 | 44 | 35 | 54（含宪法） | 4 | 5 | [`Constitutional.lean`](../CnLaw/Findings/NationalAudit/Constitutional.lean) |
| 民法商法 | 75 | 51 | 64 | 9 | 15 | [`CivilCommercial.lean`](../CnLaw/Findings/NationalAudit/CivilCommercial.lean) |
| 行政法 | 91 | 60 | 71 | 2 | 29 | [`Administrative.lean`](../CnLaw/Findings/NationalAudit/Administrative.lean) |

### 新证成候选与 Lean 公开定理对照表（共 147 项）

| 部门 | 候选 ID | 优先级 | 涉及法律与条款 | 核验结论摘要 | Lean 公开定理 |
|---|---|---|---|---|---|
| 宪法 | `352165f06786` | 标准 | 《宪法》第80条、第89条 | 证明第89条第(十六)项国务院部分地区紧急状态决定不在第80条国家主席宣布依据范围内，补齐宣布主体后全情形闭合。 | `constitution_art80_art89_partial_emergency_unproclaimed`、`constitution_art80_art89_patched_all_scopes_designated` |
| 宪法相关法 | `f9f590b43edd` | 高优先级 | 《监察法》第56条 | 证明复审逾期未决（无收到决定之日）时第56条复核入口对任意时刻均锁死，增补逾期径行复核补丁后解锁。 | `supervision_art56_overdue_locks_rereview`、`supervision_art56_patched_unblocks_on_timeout` |
| 宪法相关法 | `3d0aa6fc8d9e` | 高优先级 | 《监察法》第69条 | 证明国家监委无上一级监察机关致第69条申诉复查顶层空集，增补本级专门审查补丁后四级均闭合。 | `supervision_art69_national_no_superior_review`、`supervision_apex_patched_total` |
| 宪法相关法 | `26817f14d20f` | 高优先级 | 《缔结条约程序法》第2条、第8条、第9条 | 证明无须批准核准的“其他具有条约性质的文件”落入第2条范围却同时被第8、9条遗漏，补丁后覆盖。 | `treaty_art9_omits_other_treaty_nature_instrument`、`treaty_art9_patched_covers_other_treaty_nature` |
| 宪法相关法 | `5d2652dc1c46` | 高优先级 | 《全国人民代表大会常务委员会议事规则》第50条 | 证明议事规则第50条误将副总理、国务委员列入常委会决定任免公布范围，与宪法第62、67条权限分配冲突。 | `npcscRules_art50_conflicts_with_constitution_art62_art67`、`npcscRules_art50_patched_matches_constitution` |
| 宪法相关法 | `940fa33b7e37` | 高优先级 | 《城市居民委员会组织法》第23条、第24条、第26条、第28条 | 以归纳可达性严格证明全体居委会成员职务终止（0名在任）后第26条补选会议召集陷入永久死锁，街道办代行召集补丁恢复可达性。 | `urbanComm_art26_zero_incumbents_deadlock`、`urbanComm_art26_patched_recovers_from_zero` |
| 宪法相关法 | `b91653c2590a` | 高优先级 | 《监察法》第34条、第35条 | 证明国家监委直接办案时第34、35条“报上一级监察机关批准”从宽建议无适格批准主体，增补顶层自行审批补丁后闭合。 | `supervision_art34_art35_national_leniency_deadlock`、`supervision_apex_patched_total` |
| 宪法相关法 | `e56f3c2d7c7b` | 高优先级 | 《监察法》第54条 | 证明最高检办理监察移送案件时第54条不起诉报批与国家监委提请复议均无上一级检察院，补丁后四级均闭合。 | `supervision_art54_spp_both_channels_empty`、`supervision_art54_patched_total` |
| 宪法相关法 | `abe203794f8d` | 高优先级 | 《监察法》第56条 | 证明国家监委处理决定经复审后，第56条向上一级监察机关申请复核在顶层无受理机关，补丁后四级闭合。 | `supervision_art56_national_rereview_organ_empty`、`supervision_apex_patched_total` |
| 宪法相关法 | `dc529f08f406` | 高优先级 | 《立法法》第108条、第112条 | 证明全国人大常委会批准的自治条例撤销权依第108条专属全国人大，与第112条统一交常委会审议撤销直接冲突。 | `legislation_art112_autonomous_reg_authority_conflict`、`legislation_art112_patched_matches_art108` |
| 宪法相关法 | `474533b7890f` | 高优先级 | 《村民委员会组织法》第50条 | 证明第50条“自公布之日起施行”（2025-10-28）与修订施行日（2026-01-01）在65日过渡窗口内逐日冲突。 | `villagerOrg_art50_date_conflict_window`、`villagerOrg_art50_conflict_witness_day30` |
| 宪法相关法 | `ff5c394ed65d` | 高优先级 | 《立法法》第81条 | 证明第81条4个月期限仅约束“认为不抵触”分支，“认为抵触”作不批准决定对任意月数均无逾期约束，补丁后双分支均有期。 | `legislation_art81_inconsistent_no_deadline`、`legislation_art81_patched_bounds_both_branches` |
| 宪法相关法 | `9a37cbf1e3f2` | 标准 | 《中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法》第18条、第19条、第20条 | 证明军人代表大会选举候选人低于1/5最低差额（如2席2人）时既不落入直接投票也不落入预选分支，增补补提名分支后完备三分。 | `plaElection_art20_under_minimum_unhandled`、`plaElection_art20_witness_2seats_2cands`、`election_diffRatio_patched_exhaustive` |
| 宪法相关法 | `274cc6000831` | 标准 | 《公职人员政务处分法》第57条、第58条、第59条 | 证明事实清楚、适用法律正确但处分不当时第58条第(三)项应当变更与第59条应当维持同时触发，第59条增补“处分适当”后严格互斥。 | `disciplinary_art58_art59_simultaneous_modify_and_uphold`、`disciplinary_art58_art59_patched_disjoint` |
| 宪法相关法 | `46e71bf5dfa6` | 标准 | 《缔结条约程序法》第3条、第7条、第11条、第12条、第19条 | 证明重要多边条约依第11条“加入”归全国人大常委会决定，依第12条“接受”却一律归国务院决定，两者主体冲突。 | `treaty_art12_bypasses_npcsc_for_important_multilateral`、`treaty_art12_patched_matches_art11` |
| 宪法相关法 | `e8c0ab198138` | 标准 | 《集会游行示威法》第8条、第9条、第12条、第27条、第28条 | 证明触及第12条法定不许可且主管机关逾期不通知时，第9条视为许可与第12条禁止及第27条制止要件冲突，增设第12条例外后消除。 | `assembly_art9_art12_art27_prohibited_overdue_clash`、`assembly_art9_patched_respects_art12` |
| 宪法相关法 | `5f62715154e4` | 标准 | 《全国人民代表大会组织法》第36条 | 证明第36条第2、3款同时赋予专门委员会与全国人大常委会顾问任命权，且专门委员会无免职权。 | `npcOrg_art36_dual_appoint_and_removal_asymmetry` |
| 宪法相关法 | `3c0aba714772` | 标准 | 《全国人民代表大会和地方各级人民代表大会选举法》第45条 | 证明直接选举另行选举在均达1/3但票数相等（90票中30对30）及全体不足1/3时均无当选人。 | `election_art45_tie_above_one_third_no_winner`、`election_art45_all_below_one_third_no_winner` |
| 宪法相关法 | `4269737f1665` | 标准 | 《国家赔偿法》第28条、第30条 | 证明赔偿委员会逾期不作决定（无决定日期）时第30条申诉入口对任意时刻均无法开启。 | `stateComp_art28_art30_overdue_blocks_appeal` |
| 宪法相关法 | `84f1e7aeb942` | 标准 | 《地方各级人民代表大会和地方各级人民政府组织法》第27条 | 证明地方组织法第27条仅覆盖提名人数等于或超过差额数，严格遗漏少于法定差额数分支。 | `localOrg_art27_under_required_diff_unhandled` |
| 宪法相关法 | `b1a9a652cb13` | 标准 | 《地方各级人民代表大会和地方各级人民政府组织法》第51条、第55条 | 以归纳可达性证明常委会主任缺位时，第51条主任专属召集权导致第55条推选代理主任会议无法召集。 | `localOrg_art51_art55_chair_vacancy_deadlock` |
| 宪法相关法 | `c4beb5e6e154` | 标准 | 《地方各级人民代表大会和地方各级人民政府组织法》第71条 | 证明乡级既无本级人大常委会亦无第70条厅局委科组成职位，第71条未限县级以上致乡级不可履行，限定非乡级后恒可履行。 | `localOrg_art71_township_unsatisfiable`、`localOrg_art71_patched_always_satisfiable` |
| 宪法相关法 | `9d6b91b2a714` | 标准 | 《城市居民委员会组织法》第19条 | 以100选民5席6候选人票数[84,83,83,83,83,84]（总票500≤5×100）证明过半数候选人数可严格超席位，第19条缺排序规则。 | `urbanComm_art19_over_majority_exceeds_seats` |
| 宪法相关法 | `2bea14772f1d` | 标准 | 《城市居民委员会组织法》第35条、第36条、第38条、第40条、第42条、第43条、第45条、第47条 | 证明第47条扩及乡镇与林区垦区，但第35、38、40、43条审计/投诉/经费主体仅限市辖区与街道办事处。 | `urbanComm_art47_nonurban_organ_gap` |
| 宪法相关法 | `0f594a205803` | 标准 | 《戒严法》第21条、第27条、第31条 | 证明第31条非戒严状态下立即拘留不满足第21、27条戒严执勤人员与戒严期间前提，程序保障脱节。 | `martialLaw_art31_non_martial_detention_lacks_art27_safeguard` |
| 宪法相关法 | `bc6d115eef34` | 标准 | 《立法法》第107条、第108条、第110条、第111条、第112条、第118条 | 证明监察法规依第118条须备案，却同时被第109条30日期限及第108、110–112条审撤条款遗漏。 | `legislation_art118_supervision_reg_review_and_deadline_gap` |
| 宪法相关法 | `788f6ed86d42` | 标准 | 《中国人民解放军选举全国人民代表大会和县级以上地方各级人民代表大会代表的办法》第30条、第31条 | 以10票中各得3票（3×3<10）证明军人直接另行选举全体不足1/3门槛时无当选人且缺后续规则。 | `plaElection_art30_witness_10ballots_3votes_no_winner` |
| 宪法相关法 | `d5407a972567` | 标准 | 《全国人民代表大会和地方各级人民代表大会代表法》第39条 | 证明乡镇人大闭会期间既非会期又无常委会，第39条第4款“立即报告乡镇人大”无常设接收机关。 | `deputy_art39_township_recess_immediate_report_gap` |
| 宪法相关法 | `585d3bbcd547` | 标准 | 《全国人民代表大会和地方各级人民代表大会代表法》第46条 | 证明第46条第2款覆盖“各级人民政府”但统筹主体仅列“本级人大常委会”，乡镇层级无常委会且漏列主席团替代。 | `deputy_art46_township_lacks_standing_committee_coordinator` |
| 宪法相关法 | `cb8d64e5a08e` | 标准 | 《全国人民代表大会和地方各级人民代表大会选举法》第31条、第32条 | 证明选举法第32条间接选举10席仅提11人（5×11<6×10）时既不符合差额又不超上限，属三分遗漏。 | `plaElection_art20_under_minimum_unhandled`、`election_art32_witness_10seats_11cands`、`election_diffRatio_patched_exhaustive` |
| 宪法相关法 | `f8e658801235` | 标准 | 《全国人民代表大会和地方各级人民代表大会选举法》第35条 | 证明选举法第35条第1款禁止全部参加选举公民接受境外资助，第2款后果仅针对候选人，普通选民落空。 | `election_art35_voter_funding_sanction_gap` |
| 宪法相关法 | `4da2c258116a` | 标准 | 《监察法》第33条、第56条 | 证明监察法第33条限制出境覆盖非监察对象“相关人员”，但第56条复审复核仅限“监察对象”，存在主体救济缺口。 | `supervision_art33_art56_related_person_remedy_gap` |
| 宪法相关法 | `0da2e1624f3a` | 标准 | 《立法法》第91条、第95条 | 证明立法法第91条授权央行、审计署与直属机构制定规章，第95条决定程序却仅列部务会议/委员会会议。 | `legislation_art95_omits_non_ministry_meetings` |
| 宪法相关法 | `8fff04a70ce3` | 标准 | 《立法法》第110条、第113条 | 证明立法法第113条反馈义务仅覆盖第110条第2款“审查建议”，漏列第110条第1款国家机关“审查要求”。 | `legislation_art113_omits_art110_para1_request` |
| 宪法相关法 | `bd55854f9038` | 标准 | 《缔结条约程序法》第2条、第5条、第6条、第8条 | 证明第8条要求核准的“其他具有条约性质的文件”被第5、6条签署前决定与代表委派程序遗漏。 | `treaty_art5_art6_omits_other_treaty_nature_requiring_art8` |
| 宪法相关法 | `6a27ed37a8e2` | 标准 | 《领海及毗连区法》第14条 | 证明仅小艇进入毗连区而母船在区外时，第14条首句允许启动紧追但次句不触发第13条事由限制，补丁后闭合。 | `territorialSea_art14_boat_only_bypasses_art13_restriction`、`territorialSea_art14_patched_closes_boat_gap` |
| 民法商法 | `b8a6905e8415` | 高优先级 | 《拍卖法》第64条 | 证明拍卖法第64条委托人参与竞买罚款仅按成交价30%计算，未成交（成交价为0）时罚款上限归零。 | `auction_art64_unsold_fine_collapses_zero` |
| 民法商法 | `e9b92f1eaad2` | 高优先级 | 《海商法》第57条、第58条 | 证明海商法第58条复合损害整体转用第57条件重限额，1件0.5kg运费1000 SDR时总限额反由1000 SDR降至666.67 SDR，并给出精确充要条件与单调补丁。 | `maritime_art58_compound_inversion_witness`、`maritime_art58_inversion_iff`、`maritime_art58_patched_never_below_delay` |
| 民法商法 | `454e82e54474` | 高优先级 | 《证券法》第210条 | 【同时证成 Z3 发现 5ae7d687730c】证明证券法第210条第1款零违法所得最高罚50万元、1元违法所得最高仅罚10元，(0元, 5万元)全区间倒挂，补丁后全区间单调。 | `securities_art210_one_yuan_inversion_witness`、`securities_art210_inversion_band`、`securities_art210_patched_monotone` |
| 民法商法 | `8916b4aad393` | 高优先级 | 《票据法》第107条 | 证明票据法第107条期限计算仍指向2021年1月1日已废止的《民法通则》，构成跨法失效引用。 | `negotiable_art107_and_ruralLand_art32_repealed_refs` |
| 民法商法 | `db18654231f3` | 高优先级 | 《企业破产法》第93条 | 用精确交叉乘法证明企业破产法第93条第3款适用于全体同顺位债权人时，任意清偿比例不等即陷入双向死锁；改为低比例先受偿后恒可推进。 | `bankruptcy_art93_bidirectional_deadlock`、`bankruptcy_art93_witness_20pct_vs_0pct`、`bankruptcy_art93_patched_always_progresses` |
| 民法商法 | `9f722164421b` | 高优先级 | 《公司法》第256条 | 证明公司法第256条将虚假记载列为独立应罚行为，但5%–10%罚款基数仅绑定隐匿或提前分配金额，单纯虚假记载罚款上下限均归零。 | `company_art256_pure_false_record_zero_fine` |
| 民法商法 | `427da2cbf41c` | 高优先级 | 《拍卖法》第63条 | 证明拍卖法第63条拍卖人自卖自拍唯一罚则是没收拍卖所得，未达保留价依第50条流拍时没收额归零。 | `auction_art63_below_reserve_zero_confiscation` |
| 民法商法 | `7530a1da3564` | 高优先级 | 《民法典》第220条 | 证明民法典第220条15日异议登记维持仅认起诉，存在有效仲裁协议排除法院管辖时必然失权；增补申请仲裁分支后保全维持。 | `civilCode_art220_arbitration_clause_deadlock`、`civilCode_art220_patched_preserves_on_arbitration` |
| 民法商法 | `c1a1cdebe6a9` | 高优先级 | 《海商法》第226条 | 证明海商法第226条将“仍不能避免对生态环境造成损害”设为统一免责要件，致纯财产油污损害永不能适用战争等免责事由。 | `maritime_art226_pure_property_damage_never_exempt`、`maritime_art226_patched_exempts_unavoidable_property_loss` |
| 民法商法 | `4ec24114cbd0` | 高优先级 | 《海商法》第226条 | 证明在法定免责事由与正额财产损失下，成功避免生态损害须全额赔偿而未避免生态损害反全额免责，形成严格责任倒挂。 | `maritime_art226_preventing_eco_damage_inverts_liability`、`maritime_art226_patched_exempts_unavoidable_property_loss` |
| 民法商法 | `40e3970903e9` | 高优先级 | 《证券投资基金法》第119条 | 证明证券投资基金法第119条第2款（50万分界）在[50万, 100万)全区间上下限均严格反超更重的第1款（100万分界），补丁后全称保序。 | `fundLaw_art119_600k_double_inversion_witness`、`fundLaw_art119_inversion_band`、`fundLaw_art119_patched_order_preserving` |
| 民法商法 | `ea2f4e9bf090` | 高优先级 | 《农村土地承包法》第32条 | 证明农村土地承包法第32条仍援引2021年1月1日已废止的《继承法》，构成失效引用。 | `negotiable_art107_and_ruralLand_art32_repealed_refs` |
| 民法商法 | `fb163c0d6415` | 高优先级 | 《农村集体经济组织法》第40条、第42条 | 证明农村集体经济组织法第40条允许不量化份额（总份额为0）与第42条强制按量化份额分配断裂。 | `ruralCollective_art40_art42_unquantified_no_denominator` |
| 民法商法 | `ca75a9afa105` | 高优先级 | 《农村集体经济组织法》第60条 | 证明完全民事行为能力成员总数不足10人时第60条“十名以上”前置请求在自然数域严格无解，按 min 10 total 修补后恒可满足。 | `ruralCollective_art60_small_org_unsat`、`ruralCollective_art60_patched_always_satisfiable` |
| 民法商法 | `a4e3eeba51a7` | 高优先级 | 《证券法》第42条 | 证明交易终止致文件永不公开（disclosedAt = none）时，证券法第42条第2款对任意后续时刻均禁止买卖，增设终止后5日终点后解除。 | `securities_art42_undisclosed_permanent_lockup`、`securities_art42_patched_ends_after_termination` |
| 民法商法 | `2a6a3596f15f` | 标准 | 《公司法》第15条、第23条 | 证明一人公司唯一股东依第15条回避后其他股东表决权总数为0，严格过半数（2*yes > 0 且 yes ≤ 0）无自然数解。 | `company_art15_one_person_llc_guarantee_unsat` |
| 民法商法 | `01c74559f48c` | 标准 | 《公司法》第178条 | 证明公司法第178条缓刑禁任期字面锚定“缓刑考验期满之日起未逾二年”，考验期内本身评估为不禁任。 | `company_art178_probation_period_gap` |
| 民法商法 | `23513c342968` | 标准 | 《民法典》第1121条 | 证明数人均无其他继承人时民法典第1121条首句“推定没有其他继承人的人先死亡”破坏严格先序的非对称性。 | `civilCode_art1121_both_no_other_heirs_not_asymmetric` |
| 民法商法 | `c6d904603bf8` | 标准 | 《海商法》第115条、第116条、第118条、第123条 | 证明海商法第123条多人被诉总限额未排除第116条故意情形，50万SDR故意致损被字面压回17.5万SDR。 | `maritime_art123_caps_intentional_loss_below_art116` |
| 民法商法 | `f9e641bd76d4` | 标准 | 《证券法》第24条 | 证明证券法第24条对(已发行, 已上市, 非欺诈)注册瑕疵组合在两款分支中均无覆盖。 | `securities_art24_omits_listed_non_fraudulent_defect` |
| 民法商法 | `479bbfebae89` | 标准 | 《民法典》第262条、第264条、第265条 | 证明民法典第262、264条承认村民小组代表权与公开义务，但第265条决议撤销权清单遗漏村民小组。 | `civilCode_art265_omits_villagers_group` |
| 民法商法 | `edf019f848e9` | 标准 | 《企业破产法》第117条 | 证明对同时附生效与解除条件债权，破产法第117条第2款两互斥分配指令当且仅当两条件同真或同假时同时触发。 | `bankruptcy_art117_dual_condition_conflict_iff` |
| 民法商法 | `89b85b0bb3f4` | 标准 | 《保险法》第37条 | 证明保险法第37条在(已达复效协议, 未补交保费)状态下既不复效又不满足“未达成协议”解除条件。 | `insurance_art37_agreed_unpaid_stuck_state` |
| 民法商法 | `0626dec49189` | 标准 | 《保险法》第37条 | 证明保险法第37条将复效拆为达成协议与补费两要件，而满二年解除权仅系于未达成协议，致已协议未补费状态悬空。 | `insurance_art37_agreed_unpaid_stuck_state` |
| 民法商法 | `09e7fbb90618` | 标准 | 《保险法》第82条 | 证明保险法第82条仍静态援引旧公司法第146条，而2023年公司法第146条已变为类别股表决、原任职禁令移至第178条。 | `insurance_art82_stale_company_art146_ref` |
| 民法商法 | `172b0dcf4a85` | 标准 | 《公司法》第52条 | 证明公司法第52条失权“发出生效”与异议“接到起算”在送达空窗期及未送达时致股权已失而异议期未开启。 | `company_art52_dispatch_receipt_gap`、`company_art52_unreceived_never_opens_objection` |
| 民法商法 | `ef6b4677ad17` | 标准 | 《公司法》第139条、第153条 | 以精确离散人数定理证明：关联董事数r满足3*r>n（如9名董事4名回避、余5≥3人）时，即便全体无关联董事赞成亦无法满足第153条全体2/3票数。 | `company_art139_art153_recusal_blocks_two_thirds`、`company_art139_art153_witness_9directors_4recused` |
| 民法商法 | `ce9a3f595323` | 标准 | 《农村集体经济组织法》第22条、第27条、第29条 | 以归纳可达性证明新设农村集体经济组织在无理事会初始状态下，第22、27、29条形成召集与选举的循环依赖死锁。 | `ruralCollective_art22_bootstrap_deadlock` |
| 民法商法 | `8c6028280338` | 标准 | 《农民专业合作社法》第41条、第44条 | 证明全体成员交易量为0且存在正额非成员交易可分配盈余时，按成员交易量返还额恒为0，严格违反第44条不低于60%下限。 | `coop_art44_zero_member_volume_violates_60pct_floor` |
| 民法商法 | `2668da0ee101` | 标准 | 《合伙企业法》第29条、第30条 | 证明二人普通合伙发生争议（yes+no=2 且双方各≥1）时，第30条过半数规则（2*v>2）致赞成与反对双方均无法通过。 | `partnership_art29_art30_two_partner_dispute_deadlock` |
| 民法商法 | `74dbe717045e` | 标准 | 《招标投标法》第48条、第58条 | 证明招投标法第48条禁止四类违规分包，第58条无效处罚清单仅列主体关键工作与再分包两类，漏列未经同意与无资质两支。 | `bidding_art48_art58_subcontract_sanction_gap` |
| 民法商法 | `9761e68739d0` | 标准 | 《民法典》第49条、第51条 | 证明被宣告死亡人本人再婚而原配偶未再婚且未拒绝时，民法典第49条维持新婚与第51条自动恢复原婚字面并存。 | `civilCode_art49_art51_bigamy_clash` |
| 民法商法 | `8aec866968cd` | 标准 | 《民法典》第768条 | 以精确交叉乘法证明兼有保理融资款与服务报酬时（甲100/20、乙100/0），三种自然比例口径（100/200、20/20、120/220）两两严格不等。 | `civilCode_art768_three_denominators_pairwise_distinct` |
| 民法商法 | `b250192e1269` | 标准 | 《民法典》第1079条、第1081条 | 证明现役军人被宣告失踪且无重大过错、无法表意同意时，民法典第1079条第4款应当准予离婚与第1081条须经同意直接冲突。 | `civilCode_art1079_art1081_missing_military_clash` |
| 民法商法 | `39330c961b8b` | 标准 | 《海商法》第109条、第117条 | 证明自带行李于离船后交还前受损（tDisembark < tDamage ≤ tNotice）时，第117条“离船前或离船时通知”严格早于损害发生。 | `maritime_art117_notice_deadline_before_damage` |
| 民法商法 | `c26304359f8d` | 标准 | 《海商法》第189条、第190条、第192条 | 以精确整数算术证明海商法第190条未设获救价值非负下限时，货值-30致船东分摊45>总报酬30、货方分摊-15<0；截断为非负后分摊恒不超总报酬。 | `maritime_art190_art192_negative_salved_value_distortion`、`maritime_art190_patched_share_bounded` |
| 民法商法 | `e9fd2d7df140` | 标准 | 《海商法》第250条 | 证明双方均知标的订约前已全损时，海商法第250条保险人有权收保费与被保险人有权退保费两句同时满足。 | `maritime_art250_mutual_knowledge_total_loss_clash` |
| 民法商法 | `254894fcce42` | 标准 | 《海商法》第276条、第282条 | 证明不足额保险接受委付时（0<保额<保价），第276条100%权利移转严格大于第282条按比例取得（例：100 vs 60、400 vs 200）。 | `maritime_art276_art282_underinsurance_divergence_witness`、`maritime_art276_art282_strict_divergence_universal` |
| 民法商法 | `c0892530751c` | 标准 | 《票据法》第40条、第61条、第63条 | 证明见票后定期付款汇票因付款人逃匿致不能提示承兑时，第61条赋予追索权与第40条未按期提示失权直接冲突。 | `negotiable_art40_art61_absconded_drawee_clash` |
| 民法商法 | `684da268f1b4` | 标准 | 《证券投资基金法》第81条、第88条 | 证明非公开基金依第88条约定不设托管人时，不满足第81条强制三方清算组组成要件。 | `fundLaw_art81_art88_no_custodian_blocks_liquidation_group` |
| 民法商法 | `eb224ccede3e` | 标准 | 《信托法》第43条、第46条、第50条、第53条 | 证明初始合规信托[0,1]经另一受益人1放弃后依第46条转归受托人0，直接破坏第43条“受托人不得为唯一受益人”不变式。 | `trust_art43_art46_renunciation_violates_invariant` |
| 民法商法 | `7762c6e95365` | 标准 | 《公司法》第42条、第52条 | 证明一人公司唯一股东失权后剩余股东数为0，第52条“其他股东”兜底主体为空且减资注销后不满足第42条至少1名股东要件。 | `company_art52_one_person_llc_no_other_shareholders` |
| 民法商法 | `5da430fce295` | 标准 | 《公司法》第144条、第146条 | 证明第144条第(二)项未排除每股0票类别股时，总表决权恒为0，任何正赞成票（yes>0 且 yes≤0）均无解。 | `company_art144_art146_zero_vote_class_shares_unsat` |
| 民法商法 | `33e333df86a5` | 标准 | 《农村集体经济组织法》第22条、第26条、第28条 | 证明第28条未排除成员代表大会选举理事会，但第22条登记前置要件仅列成员大会选举。 | `ruralCollective_art22_art28_assembly_mismatch` |
| 民法商法 | `317e381f59d2` | 标准 | 《民法典》第85条、第89条、第91条、第94条 | 证明民法典第85、94条分别覆盖营利法人与捐助法人决议撤销权，漏列社会团体法人与事业单位法人。 | `civilCode_art85_art94_omit_association_and_institution` |
| 民法商法 | `1300da42a1e1` | 标准 | 《民法典》第560条 | 证明民法典第560条法定抵充规则仅在至少一项债务到期时触发，两项债务均未到期分支无覆盖。 | `civilCode_art560_all_unmatured_unhandled` |
| 民法商法 | `55a1044253f2` | 标准 | 《民法典》第768条 | 证明两份保理登记时间戳完全相同时，民法典第768条严格先后判断与无登记比例分支均不触发，顺位落入未定态。 | `civilCode_art768_simultaneous_registration_undetermined` |
| 民法商法 | `6ea6be239030` | 标准 | 《海商法》第261条 | 证明保证违约后保险人仅加费不解除（terminationNoticeAt = none）时，海商法第261条第3款除外期间对任意后续事故均无终点。 | `maritime_art261_surcharge_without_termination_unbounded_exclusion` |
| 民法商法 | `f7cb471dd706` | 标准 | 《海商法》第276条、第282条 | 证明不足额保险（保价1000万、保额500万、残骸400万）接受委付时第276条400万与第282条200万严格分歧，且对全部不足额情形普遍成立。 | `maritime_art276_art282_underinsurance_divergence_witness`、`maritime_art276_art282_strict_divergence_universal` |
| 民法商法 | `ab21828de6de` | 标准 | 《电子签名法》第12条 | 证明电子签名法第12条对无主营业地主体统一指向“经常居住地”，但该属性仅自然人具备、法人缺失。 | `eSignature_art12_legal_person_no_habitual_residence` |
| 民法商法 | `218aea2c57c7` | 标准 | 《票据法》第8条 | 证明票据金额仅写大写或仅写数码时既不满足第8条双重记载合规要件，又不触发“二者不一致无效”分支。 | `negotiable_art8_single_format_unhandled` |
| 行政法 | `4aa2037341bc` | 高优先级 | 《公务员法》第107条 | 证明公务员法第107条对接收单位罚款仅按离职个人违法所得1–5倍计算，个人无所得时罚款归零，增设定额下限补丁后恒为正。 | `civilServant_art107_zero_personal_gain_collapses_employer_fine`、`civilServant_art107_patched_positive_floor` |
| 行政法 | `8e4fe227e627` | 高优先级 | 《出境入境管理法》第60条、第61条、第63条 | 证明出境入境管理法第60条以“查清国籍身份之日”起算使60日上限在未查清或延迟查清时被严格突破，改为自拘留起算补丁后受60日硬上限约束。 | `exitEntry_art60_unidentified_defeats_60day_cap`、`exitEntry_art60_delayed_ascertainment_exceeds_60days`、`exitEntry_art60_patched_enforces_absolute_cap` |
| 行政法 | `244d3d66716a` | 高优先级 | 《治安管理处罚法》第27条 | 证明2025年治安管理处罚法第27条“情节较重”仅处拘留未并处罚款（罚款上限0元），对全部违法所得严格低于一般档下限（100万元案由100万–500万降至0）。 | `security_art27_aggravated_fine_inverts_for_all_gains`、`security_art27_one_million_witness`、`security_art27_patched_preserves_monetary_order` |
| 行政法 | `dd4a0191ca6a` | 高优先级 | 《行政复议法》第39条、第41条 | 证明行政复议法第41条第(五)项满60日终止仅列第39条第1、2、4项，漏列第3项“下落不明”致对任意天数均无法终止。 | `recon_art41_omits_item3_missing_for_all_days`、`recon_art41_patched_terminates_all_grounds` |
| 行政法 | `b1f6c33e8fca` | 高优先级 | 《人民警察法》第2条、第18条 | 证明人民警察法第2、18条仍列2013年已废止的劳动教养管理机关人民警察，属失效制度引用。 | `policeLaw_art2_art18_lists_abolished_rtl_branch` |
| 行政法 | `863abda24d76` | 高优先级 | 《核安全法》第27条、第28条 | 证明核安全法第27、28条在设计寿期<5年（如3年）时，届满前5年延期申请截止日严格早于许可证生效日。 | `nuclear_art28_short_design_life_deadline_before_start`、`nuclear_art28_3year_witness` |
| 行政法 | `5b2a714e0a57` | 高优先级 | 《公共文化服务保障法》第62条 | 证明公共文化服务保障法第62条在4,999元至5,001元间，强制罚款下限由0元跃升至10,002元并直接超过低档10,000元上限。 | `publicCulture_art62_floor_cliff_4999_to_5001` |
| 行政法 | `d60755110c4a` | 高优先级 | 《户口登记条例》第4条 | 证明户口登记条例第4条在农村合作社废止后致非合作社农村户字面一律不发户口簿，补丁后全覆盖。 | `hukou_art4_post_cooperative_rural_household_denied_booklet`、`hukou_art4_patched_covers_all_households` |
| 行政法 | `61ef340a68b7` | 高优先级 | 《教育法》第77条 | 证明教育法第77条第4款组织顶替者禁考0年严格轻于第3款串通出借身份者（1–3年）与第2款直接顶替者（2–5年），补丁后恢复轻重顺序。 | `education_art77_organizer_lighter_than_lender`、`education_art77_patched_organizer_at_least_lender` |
| 行政法 | `eca9ced0b90d` | 高优先级 | 《核安全法》第79条、第90条、第93条 | 证明核安全法第93条将营运单位限定为“申请或持有许可证”，致从未申请的无证建造运行者逃逸第79条罚则。 | `nuclear_art93_never_applied_unlicensed_escapes_art79` |
| 行政法 | `0ba52fae25ed` | 高优先级 | 《测绘法》第65条 | 证明测绘法第65条对无测绘资质保管利用单位泄露国家秘密强制并处资质罚不可执行，且罚款0元反低于未登记20万元上限。 | `surveying_art65_unlicensed_leak_unexecutable_and_inverted` |
| 行政法 | `69c52abac8a7` | 高优先级 | 《海警法》第43条 | 证明中国海警局作为最高海警机构无上一级，直接办案时第43条指定居所监视居住报批主体为空。 | `coastGuard_art43_national_apex_approval_empty` |
| 行政法 | `d5bd7d3c5737` | 高优先级 | 《现役军官法》第45条、第47条 | 证明排级军官服役5年（低于第43条8年）且遇编制员额限制（第47条第3项、不在第45条例外内）时同时触发禁退与应退。 | `activeDutyOfficer_art45_art47_direct_deontic_conflict` |
| 行政法 | `77743d706c5e` | 高优先级 | 《现役军官法》第54条 | 证明2000年公布的现役军官法第54条仍写1989年1月1日施行，在1989–1999年形成12年溯及力冲突窗口。 | `activeDutyOfficer_art54_1989_vs_2000_conflict` |
| 行政法 | `691d587c7330` | 高优先级 | 《药品管理法》第117条 | 证明药品管理法第117条第2款中药饮片（尚不影响安全性/有效性）50万上限在零售货值<2.5万元全区间严格高于第1款一般劣药（9000元上限20万），补丁后消除。 | `drug_art117_retail_9000_inversion_witness`、`drug_art117_retail_inversion_band`、`drug_art117_patched_no_retail_inversion` |
| 行政法 | `25d30ddcc197` | 高优先级 | 《行政处罚法》第72条 | 证明分期缴款结束月m<3时，行政处罚法第72条第2款3个月申请期与行政强制法第53条6个月起诉期届满条件交集为空，改为max 6 m起算后恒非空。 | `adminPenalty_art72_enforcement_window_empty`、`adminPenalty_art72_patched_window_always_nonempty` |
| 行政法 | `3a24049225a6` | 高优先级 | 《军事设施保护法》第34条、第57条 | 证明军事设施保护法第34条禁止在边防海防管控设施上搭建民用设施，但第57条罚则仅列拆除、移动。 | `militaryFacilities_art34_art57_build_facility_gap` |
| 行政法 | `6fd77daaf6cb` | 高优先级 | 《律师法》第59条 | 证明律师法第59条无证执业按违法所得1–5倍罚款无定额兜底，零违法所得时上限为0元、1元所得上限仅5元。 | `lawyer_art59_zero_gain_zero_fine` |
| 行政法 | `175a9fddfda9` | 高优先级 | 《文物保护法》第70条、第71条、第90条 | 证明文物保护法第70、71条并列禁止跨业经营与设立关联企业，第90条罚则漏列“设立”行为。 | `culturalRelics_art70_art90_establish_sanction_gap` |
| 行政法 | `c699079bf8c2` | 高优先级 | 《文物保护法》第74条、第93条 | 证明文物保护法第74条要求购买、销售、拍卖均作记录，第93条第(九)项漏列“购买”未记录。 | `culturalRelics_art74_art93_purchase_record_gap` |
| 行政法 | `9fa704318b40` | 高优先级 | 《档案法》第48条 | 证明非公职人员实施档案法第48条第6–10项违法行为时，既不适用第48条处分又不在第49条第1–5项罚款范围内。 | `archives_art48_art49_items6to10_non_official_sanction_gap` |
| 行政法 | `29edd307e42e` | 高优先级 | 《精神卫生法》第44条 | 证明依第30条第2款第(二)项住院患者经第44条第5款评估无需继续住院时，既无第44条第2款要求出院权亦无强制出院后果。 | `mentalHealth_art44_para5_item2_discharge_gap` |
| 行政法 | `0a685fb5f000` | 高优先级 | 《道路交通安全法》第94条 | 证明道路交通安全法第94条第2款虚假检验按所收检验费用5–10倍罚款，免费检验（费用为0）时罚款上下限均归零。 | `traffic_art94_free_inspection_zero_fine` |
| 行政法 | `07df4dd3fec5` | 高优先级 | 《预备役人员法》第37条、第61条 | 证明预备役人员法第37条第2款对单位和个人均设优先运送义务，第61条罚则主体仅限机关团体企事业单位。 | `reserve_art37_art61_individual_transport_sanction_gap` |
| 行政法 | `aecd00f51c54` | 高优先级 | 《食品安全法》第97条 | 证明食品安全法第97条中文标签义务并列预包装食品与食品添加剂，末句“不得进口”仅列预包装食品。 | `foodSafety_art97_food_additive_import_ban_gap` |
| 行政法 | `f3fe33b5bcfd` | 高优先级 | 《食品安全法》第103条、第104条、第128条 | 证明食品安全法第103条报告义务并列事故单位与接收治疗单位，第128条罚则仅限事故单位。 | `foodSafety_art103_art128_hospital_report_sanction_gap` |
| 行政法 | `3633d3080395` | 标准 | 《体育法》第97条、第98条、第99条 | 证明体育法第97条未设“裁决被撤销除外”但书，裁决依第98条撤销后字面仍排斥再仲裁与起诉，补丁后恢复救济入口。 | `sports_art97_art98_vacated_award_still_barred_literally` |
| 行政法 | `fae10209690b` | 标准 | 《预备役人员法》第52条、第53条、第54条 | 证明预备役人员法第53条(¬minMet∨¬maxAgeMet)与第54条(minMet∨maxAgeMet)前提当且仅当minMet≠maxAgeMet时重叠（如满最低年限未达最高年龄）。 | `reserve_art53_art54_premise_overlap_iff` |
| 行政法 | `f35c16872c8b` | 标准 | 《公务员法》第84条、第95条 | 证明公务员法第84条禁止扣减与拖欠工资，第95条第(七)项申诉列举仅含确定与扣减、漏列拖欠。 | `civilServant_art84_art95_salary_delay_appeal_gap` |
| 行政法 | `eca0a7ae4cb5` | 标准 | 《核安全法》第66条、第75条、第77条 | 证明核安全法第66条要求征求意见并以适当形式反馈，第77条第(五)项仅罚未征求，已征求未反馈无罚则。 | `nuclear_art66_art77_no_feedback_unsanctioned` |
| 行政法 | `0b92a912c319` | 标准 | 《中医药法》第28条 | 证明直辖市与省直辖县级行政区不存在“设区的市级人民政府”，致中医药法第28条备案机关字面缺位。 | `tcm_art28_and_firearms_art30_prefecture_city_gap` |
| 行政法 | `97f03b48ff68` | 标准 | 《保守国家秘密法》第20条、第24条 | 证明保守国家秘密法第20条并列保密期限、解密时间与解密条件，第24条自行解密仅覆盖保密期限已满。 | `secrets_art20_art24_date_and_condition_gap` |
| 行政法 | `46b636f05c16` | 标准 | 《公务员法》第95条、第96条 | 证明公务员选择复核且原机关超30日未作决定时，第30日后直接申诉期已过且复核后申诉入口因无决定未开启，双通道均锁死。 | `civilServant_art95_art96_overdue_review_locks_both_appeals` |
| 行政法 | `745727cf2367` | 标准 | 《医师法》第13条、第16条、第17条 | 证明医师法第16条第(二)项禁注期字面锚定“刑罚执行完毕不满二年”，正在服刑期间反而不在字面区间内。 | `physician_art16_during_sentence_gap` |
| 行政法 | `e0970e02d781` | 标准 | 《律师法》第11条、第12条 | 证明律师法第11条部级特殊准入（层级2）与第12条一律由省级撤销（层级1<2）存在行政层级倒置。 | `lawyer_art11_art12_provincial_cannot_revoke_ministry_grant` |
| 行政法 | `4ad788346184` | 标准 | 《律师法》第42条、第51条 | 证明律师法第42条“本人或者其近亲属”（析取）与第51条第(三)项“本人及其近亲属”（合取）在单方冲突情形下出现漏罚。 | `lawyer_art42_art51_or_vs_and_gap` |
| 行政法 | `3f285a6c8e9d` | 标准 | 《枪支管理法》第9条、第10条、第30条 | 证明直辖市与省直辖县级行政区无“设区的市级”建制，致枪支管理法第9、10、30条受理机关字面缺位。 | `tcm_art28_and_firearms_art30_prefecture_city_gap` |
| 行政法 | `b12b2180ca99` | 标准 | 《治安管理处罚法》第104条、第105条、第118条 | 证明治安管理处罚法第118条排除鉴定/听证期间使办案期可达270日，严格超过第105条180日无主扣押物拍卖节点。 | `security_art105_art118_auction_before_case_close`、`security_art105_art118_witness_270_vs_180` |
| 行政法 | `86b81548f8d1` | 标准 | 《测绘法》第65条 | 证明测绘法第65条第2款违法所得2倍罚款在0元归零，且违法所得<10万元全区间上限严格低于第1款未登记20万元上限。 | `surveying_art65_para2_zero_and_inversion_band` |
| 行政法 | `705bc1f4291e` | 标准 | 《行政处罚法》第33条、第57条 | 证明行政处罚法第33条允许裁量处罚或不罚，而第57条第(二)项字面将“依法可以不予处罚”转为不得处罚的强制决定。 | `adminPenalty_art33_art57_discretion_vs_mandate_clash` |
| 行政法 | `08ecbc089e16` | 标准 | 《行政处罚法》第61条 | 证明民事诉讼法公告送达自发出公告起30日视为送达（start+30），对任意起始日均严格无法满足行政处罚法第61条7日送达完成期限。 | `adminPenalty_art61_7day_vs_30day_public_notice_unsat` |
| 行政法 | `ccd3a1757471` | 标准 | 《行政处罚法》第66条、第72条 | 证明分10期缴10,000元罚款首期1,000元逾期时，按总额3%（300元/日）与按未缴额3%（30元/日）存在精确10倍加处分歧。 | `adminPenalty_art72_installment_base_tenfold_divergence` |
| 行政法 | `393593acde2f` | 标准 | 《行政复议法》第19条、第30条 | 证明原行政机关被撤销且无职权承继机关（successor = none）时，第19条被申请人为空、无法满足第30条受理条件。 | `recon_art19_art30_abolished_no_successor_unadmissible` |
| 行政法 | `12a372087964` | 标准 | 《行政复议法》第65条、第67条、第72条 | 证明行政复议法第72条第2款无赔偿请求时的主动返还责令仅列撤销、部分撤销、变更，漏列确认无效。 | `recon_art72_omits_confirm_void_restitution` |
| 行政法 | `d6a92d77ef48` | 标准 | 《行政许可法》第42条、第43条 | 证明下级依第43条合法用满20日初审期限时，若第42条20日决定期仍自下级受理日起算，上级剩余审查时间为0日、任何额外天数均逾期。 | `licensing_art42_art43_zero_remaining_days_for_superior` |
| 行政法 | `3a5474962fa5` | 标准 | 《防震减灾法》第29条 | 证明防震减灾法第29条发布权限矩阵覆盖全国长中期与单省全时段，唯独遗漏跨省短期/临震预报。 | `earthquake_art29_cross_province_short_term_no_publisher` |
| 行政法 | `797cb5428794` | 标准 | 《预备役人员法》第51条、第54条 | 证明未满本衔级最低年限但已达最高年龄（minMet=false, maxAgeMet=true）时，第51条禁止申请退出与第54条后款允许申请退出直接冲突。 | `reserve_art51_art54_max_age_under_min_years_clash` |
| 行政法 | `2ccd01cc0ed7` | 标准 | 《预备役人员法》第53条、第54条 | 证明第53条强制退出前提与第54条禁止退出前提在已满最低年限未达最高年龄（minMet≠maxAgeMet）区间严格重叠。 | `reserve_art53_art54_premise_overlap_iff` |
| 行政法 | `18416ab3b6d0` | 标准 | 《食品安全法》第81条、第82条 | 证明食品安全法第81条覆盖全部婴幼儿配方食品备案，第82条按备案配方生产仅列乳粉与液态乳，漏列其他形态。 | `foodSafety_art81_art82_other_infant_formula_gap` |
| 行政法 | `f9707215fa27` | 标准 | 《人民警察警衔条例》第19条、第22条 | 证明人民警察警衔条例第19、22条列明离退休、调离、辞职退职与开除，遗漏“辞退”情形的警衔去向。 | `policeRank_art19_art22_omits_dismissal` |
| 行政法 | `1799f24893d6` | 标准 | 《反恐怖主义法》第7条、第31条 | 证明反恐怖主义法第7条允许县级不设反恐领导机构，此时第31条报“本级”领导机构备案主体为空。 | `counterTerror_art7_art31_county_office_absent_gap` |
| 行政法 | `1d59a067e0c5` | 标准 | 《基本医疗卫生与健康促进法》第99条 | 证明基本医疗卫生与健康促进法第99条第2款对无证伪造许可证者情节严重仍要求吊销医疗机构执业许可证，但无合法许可证可供吊销。 | `healthLaw_art99_forger_without_license_cannot_revoke` |
| 行政法 | `bac8945dd692` | 标准 | 《律师法》第44条、第51条 | 证明律师法第44条第1款二年禁业仅限曾任法官/检察官，但第51条第(四)项字面处罚一切从法院/检察院离任者（如书记员）。 | `lawyer_art44_art51_sanction_broader_than_prohibition` |
| 行政法 | `3d791888713d` | 标准 | 《海警法》第76条 | 证明中国海警局作为最高海警机构无上一级海警机构，第76条字面向上一级海警机构申请复议在顶层为空。 | `coastGuard_art76_national_reconsideration_empty` |
| 行政法 | `8c2a4f921ed1` | 标准 | 《消防法》第46条、第49条 | 证明消防法第49条前句对火灾与非火灾应急救援均禁止收费，后句政府损耗补偿却仅限扑救外单位火灾。 | `fireLaw_art46_art49_non_fire_rescue_compensation_gap` |
| 行政法 | `ccfc919e5a09` | 标准 | 《监狱法》第31条 | 证明在逃罪犯于收到交付材料30日后才追捕归案时，任何抓获后的送监时间均严格无法满足监狱法第31条收件起1个月送监期限。 | `prison_art31_fugitive_capture_after_30days_unsat` |
| 行政法 | `99b360c24e69` | 标准 | 《精神卫生法》第83条 | 证明精神卫生法第83条监护人定义仍静态援引2021年1月1日已废止的《民法通则》，构成失效旧法引用。 | `mentalHealth_art83_stale_gpcl_guardian_ref` |
| 行政法 | `e1e5408d945b` | 标准 | 《职业教育法》第55条 | 证明职业教育法第55条允许省级仅制定公用经费标准，致民办学校“参照生均经费标准”在本省规范来源落空。 | `vocEd_art55_public_only_standard_leaves_private_reference_empty` |
| 行政法 | `e9757eca06f3` | 标准 | 《行政许可法》第50条 | 证明行政许可法第50条有效期不足30日（如10日）的可延续许可，其届满前30日延续申请截止日严格早于许可取得日。 | `licensing_art50_short_permit_deadline_before_grant` |
| 行政法 | `19898b0ba66b` | 标准 | 《食品安全法》第16条 | 证明国务院卫生行政部门作为最高层级无上级卫生行政部门，食品安全法第16条向上级卫生部门报告义务在顶层为空。 | `foodSafety_art16_state_council_no_superior_health_dept` |

---

## 全国 300 部现行法律语义体检与 Z3 发现：第五至八法律部门纯 Lean 4.36.0 形式化证明

围绕全国 300 部现行法律语义体检留存清单中的**经济法、社会法、生态环境法、刑法、诉讼与非诉讼程序法**共 **182 项**候选（含 **81 项**高优先级疑似立法技术瑕疵），以及 M3.4 Z3 数值与边界求解器在上述部门尚未证成的全部 **8 项**发现，本批次采用纯 Lean 4.36.0（零 Mathlib、零 `sorry`、零 `admit`、零 `native_decide`、零自定义公理，全部仅依赖 `{propext, Classical.choice, Quot.sound}`）完成 **130 项**新候选的数学与逻辑形式化证明（新增 **142 条**公开定理，覆盖 4 个独立部门模块），并将 **13 项**已有仓内证明的候选精确交叉链接至对应既有模块；其余 **39 项**属于开放概念教义解释或跨法配套裁量问题，已如实登记为 `doctrinal_review_only` 交由法学专家复核，绝不构造空洞定理充数。

- **高优先级覆盖率**：**81 / 81（100.0%）**（69 项新证 + 12 项既有证明交叉链接）
- **Z3 遗留发现闭合率**：**8 / 8（100.0%）**（7 项新证 + 1 项交叉链接至 `LaborDispatchFine.lean`）
- **机读索引与审阅清单**：[Part B 证明总索引](../results/national_300_semantic_audit/proof_index_part_b.json) · [经济法清单](../reports/national_300_semantic_audit/05_economic.md) · [社会法清单](../reports/national_300_semantic_audit/06_social.md) · [生态环境法清单](../reports/national_300_semantic_audit/07_ecological_environment.md) · [刑法清单](../reports/national_300_semantic_audit/08_criminal.md) · [程序法清单](../reports/national_300_semantic_audit/09_procedural.md)

### 分部门覆盖总览

| 法律部门 | 清单总数 | 高优先级（已证/总数） | 本批次新证候选 | 既有证明交叉链接 | 仅法学教义复核 | 对应新 Lean 模块与公开定理数 |
|---|---:|---:|---:|---:|---:|---|
| 经济法 | 72 | 42 / 42 | 57 | 5 | 10 | [`Economic.lean`](../CnLaw/Findings/NationalAudit/Economic.lean)（61 条） |
| 社会法 | 29 | 12 / 12 | 19 | 4 | 6 | [`Social.lean`](../CnLaw/Findings/NationalAudit/Social.lean)（22 条） |
| 生态环境法 | 46 | 17 / 17 | 27 | 3 | 16 | [`Ecological.lean`](../CnLaw/Findings/NationalAudit/Ecological.lean)（31 条） |
| 刑法 | 12 | 6 / 6 | 10 | 1 | 1 | [`CriminalProcedural.lean`](../CnLaw/Findings/NationalAudit/CriminalProcedural.lean)（第一部分） |
| 诉讼与非诉讼程序法 | 23 | 4 / 4 | 17 | 0 | 6 | [`CriminalProcedural.lean`](../CnLaw/Findings/NationalAudit/CriminalProcedural.lean)（共 28 条） |
| **合计** | **182** | **81 / 81** | **130** | **13** | **39** | **4 个模块 · 142 条公开定理** |

### 核心新证专题与代表定理索引

| 法律部门与模块 | 代表法律与条款 | 证明结论摘要 | 代表公开定理 |
|---|---|---|---|
| 经济法（`CnLaw.Findings.NationalAudit.Economic.*`） | 《公路法》第 74 条（Z3 `ec46f3daec35`）、《反洗钱法》第 55 条、《出口管制法》第 34/36 条、《船舶吨税法》第 4/9 条、《关税法》第 14 条 | 证成零所得 2 万元 vs 1 元所得 3 元倒挂及 `(0, 20000/3)` 区间；1,000 万元临界点 +150 万元断崖与重叠带；出口管制 +200 万/+20 万断崖；4–23 净吨 30 日执照永久免税套利；配额内暂定税率倒挂及单调修法补丁。 | `highway_art74_inversion_band`、`aml_art55_cliff_and_overlap_witness`、`exportControl_art34_cliff_witness`、`tonnageTax_art4_art9_exemption_arbitrage_band`、`tariff_art14_universal_inversion_and_patch` |
| 经济法（`CnLaw.Findings.NationalAudit.Economic.*`） | 《资源税法》第 3/4/6/16 条、《个人所得税法》第 2/3/12/13 条、《预算法》第 77/82 条、《数据安全法》第 45/48 条、8 处失效旧法援引与 6 处零基数比例罚 | 证成跨从价/从量“从高适用税率”无单价无关全序；SI 量纲指数证明“每秒五十毫帕”`(1,-1,-3) ≠ (1,-1,-1)`；非居民前四项税率真空及 91 日境外经营申报冲突；乡镇无常委会致第 82 条落空；第 45/48 条个人档倒挂；价格/广告/质检/反垄断/商检/种子法零基数坍缩与 8 处失效旧法引用。 | `resourceTax_art4_advalorem_vs_specific_incomparable`、`resourceTax_art16_viscosity_dimension_mismatch`、`pit_art2_art3_nonresident_four_categories_rate_vacuum`、`budget_art82_township_reapproval_empty`、`zero_base_proportional_fine_collapses`、`economic_stale_external_refs_all_inactive` |
| 社会法（`CnLaw.Findings.NationalAudit.Social.*`） | 《安全生产法》第 92 条、《境外非政府组织境内活动管理法》第 31 条、《劳动合同法》第 97 条、《反家庭暴力法》第 30–32 条、《矿山安全法》第 37 条、《慈善法》第 58 条 | 证成 10 万元临界点 +10 万元最低罚断崖；3 月 31 日后出意见致报送无自然数解；按月模型中，第 82 条窗口整体早于施行月当且仅当用工始于 2007 年 1 月或更早，该月入职的满一年节点恰在施行月；送达晚于第 5 日致保护令复议期先于知悉届满；伤亡一般矿山事故调查主体互斥；第 58 条“或者”德摩根冲突与补丁。 | `workSafety_art92_min_fine_cliff_witness`、`ngo_art31_late_opinion_unsat`、`laborContract_art97_legacy_employee_sanction_vacuum`、`laborContract_art97_month_boundary`、`domesticViolence_art30_art31_art32_expired_before_service`、`mineSafety_art37_clashes_with_reg_art19_when_casualties`、`charity_art58_or_de_morgan_conflict_and_patch` |
| 生态环境法（`CnLaw.Findings.NationalAudit.Ecological.*`） | 《草原法》第 66–69 条（Z3 `c1a663a83fa4`/`42d2947c0492`/`4b325d8ddf50`）、《森林法》第 77 条（Z3 `39900e7dd2bd`）、《水土保持法》第 20/23/51 条（Z3 `506df5d98e5d`）、《青藏高原生态保护法》第 56 条、《生态环境法典》第 92/93/1174/1183/1226 条 | 证成全部 5 项生态领域 Z3 零所得倒挂及第 69 条双参数产值倒挂（120 万 vs 2 元）；10 万元临界 +90 万元断崖；25 度临界坡度重叠；碳配额逾期罚款未乘数量之双读法分歧；能源/野保/可再生能源/法典零基数坍缩及海岛/循环经济/法典/野保/土地/森林矩阵缺口。 | `grassland_art66_art67_inversion_witness_and_band`、`grassland_art69_witness_and_universal_band`、`forest_art77_inversion_witness_and_band`、`soilWater_art51_inversion_witness_and_band`、`qinghaiTibet_art56_min_fine_cliff_witness`、`ecoCode_art1226_unit_vs_total_divergence`、`soilWater_art20_art23_overlap_at_25_and_patch` |
| 刑法（`CnLaw.Findings.NationalAudit.CriminalProcedural.*`） | 《刑法》第 37 条之一、第 69 条、第 145–148 条、第 165 条、第 205/206/208 条、《反间谍法》第 62 条、《反有组织犯罪法》第 36/37 条 | 证成有期徒刑吸收拘役在 `6 ≤ im < det ≤ 12` 全区间加罪反减刑（12 月→6 月）；购买伪造发票（5 年）重于伪造出售及增虚开反降为 3 年；第 145–148 条未销售零基数罚金坍缩；缓刑期满职业禁止起算为空；第 165 条以损入罪与按利量刑失配；第 62 条 16 状态真值表唯一漏项。 | `criminal_art69_universal_inversion_and_patch`、`criminal_art208_double_sentencing_inversion`、`criminal_art145_to_148_zero_sales_no_positive_fine`、`criminal_art37_1_probation_start_date_empty`、`criminal_art165_para2_guilty_without_para1_tier`、`counterEspionage_art62_non_confiscable_related_property_gap` |
| 诉讼与非诉讼程序法（`CnLaw.Findings.NationalAudit.CriminalProcedural.*`） | 《海事诉讼特别程序法》第 86/108 条、《引渡法》第 18/25 条（Z3 `241d186f57b0`）、《仲裁法》第 47/51/67/82 条、《刑事诉讼法》第 40/96/156/160/172/175/193/236/268 条、《民事诉讼法》第 37–39/200 条、《农村土地承包经营纠纷调解仲裁法》第 24/25/31/34/35 条 | 证成第 86 条“或/或”德摩根直接抵触；第 25 条 7 日报请与 10 日意见期倒挂（第 8–10 日冲突窗口）；临时仲裁机构盖章不能；5 工作日开庭通知压缩 10 日答辩期；反请求申请人缺席死锁；第 200 条法定代理人候选池空集；自诉律师阅卷权倒挂；第 108 条重复计息或无终点分歧。 | `maritimeProcedure_art86_de_morgan_contradiction_and_patch`、`extradition_art25_premature_approval_witness_and_window`、`arbitration_art67_art82_adhoc_seal_impossible`、`ruralLandArb_art25_art31_hearing_cuts_defense_period`、`civilProc_art200_empty_representative_pool`、`maritimeProcedure_art108_guarantee_double_interest_or_indeterminate` |

> 完整 182 项候选逐条映射（含 13 项既有证明精确声明链接与 39 项 `doctrinal_review_only` 理由）见 [`results/national_300_semantic_audit/proof_index_part_b.json`](../results/national_300_semantic_audit/proof_index_part_b.json)。
<!-- mapping-shards:end -->

---

## 《医疗损害责任司法解释》原因力分担与赔偿规则（`CnLaw/Semantics/CivilCommercial/Tort/MedicalDamageCompensation.lean`）

外部官本依据：《最高人民法院关于审理医疗损害责任纠纷案件适用法律若干问题的解释（2020修正）》（法释〔2020〕17号，2021年1月1日起施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`），第 12、17、21–24 条逐字引用。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 12 条、第 17 条：六档原因力全序与违反告知义务无损害不赔 | `CausationDegree`, `causationRank`, `disclosureDamagesSupported` | `art12_causation_six_tiers_ordered`, `art12_has_causation_iff`, `art17_no_injury_no_damages`, `art17_missing_loss_returns_none` |
| 第 21–22 条：单向追偿互斥、共同致害原因力份额守恒与不合格血液同构 | `PureDefectRecourse`, `JointCausationCase`, `hospitalShareScaled`, `hospitalJointRecourseScaled` | `art21_pure_recourse_direction`, `art22_joint_shares_conserved`, `art22_overpayment_equals_underpayment`, `art22_joint_recourse_mutually_exclusive`, `art22_unqualified_blood_isomorphic` |
| 第 23–24 条：明知缺陷二倍惩罚性赔偿上限、跨地多医院择高标准与具体算例 | `PunitiveClaim`, `supportedPunitiveFen`, `selectCrossRegionStandard` | `art23_punitive_cap_and_total_bound`, `art23_missing_element_no_punitive`, `art23_missing_amount_returns_none`, `art24_single_external_hospital_standard`, `art24_two_external_hospitals_higher_standard`, `art24_no_liable_hospital_returns_none`, `art12_17_23_concrete`, `art21_22_24_concrete` |

**正交与建模边界：**与第四批 `MedicalThreeImmunities.lean`（《民法典》第 1224 条免责）正交；不建模诊疗过错事实鉴定、第 13–15 条鉴定人出庭质证程序及具体损害额评估。

---

## 《食品安全法》价款十倍或损失三倍惩罚性赔偿（`CnLaw/Semantics/CivilCommercial/ConsumerProtection/FoodSafetyTenfold.lean`）

外部官本依据：《中华人民共和国食品安全法（2025修正）》（全国人大常委会2025年9月12日公布，2025年12月1日起施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`），第 148 条第 1–2 款逐字引用。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 148 条第 2 款：生产者无过错责任、经营者明知要件与无害标签瑕疵但书 | `DefendantRole`, `punitiveTriggered` | `art148_producer_strict_liability`, `art148_seller_without_knowledge_no_punitive`, `art148_harmless_label_defect_excluded`, `art148_compliant_food_no_liability`, `art148_harmless_label_keeps_actual_loss` |
| 第 148 条第 2 款：价款十倍/损失三倍、千元保底守恒与择优比较 | `minPunitiveFloorFen`, `rawPunitiveFen`, `floorSupplementFen`, `increasedCompensationFen`, `optimalIncreasedFen` | `art148_floor_at_least_1000_yuan`, `art148_floor_supplement_conserved`, `art148_tenfold_at_least_100_yuan_no_floor_topup`, `art148_tenfold_below_100_yuan_hits_floor`, `art148_threefold_above_floor_no_topup`, `art148_threefold_below_floor_hits_floor`, `art148_optimal_dominates_all_three` |
| 第 148 条第 1–2 款：与实际损失并行守恒、`Option Nat` 非归零及具体算例 | `totalCompensationFen` | `art148_parallel_compensation_conserved`, `art148_missing_base_returns_none`, `art148_tenfold_floor_concrete`, `art148_threefold_and_parallel_concrete` |

**正交与建模边界：**与既有 `ConsumerProtection/Fraud.lean`（《消费者权益保护法》第 55 条退一赔三）正交；不建模标签说明书是否影响食品安全的事实认定与生活消费需要裁量。

---

## 《建设工程质量保证金管理办法》预留上限与返还期限（`CnLaw/Semantics/CivilCommercial/Contracts/ContractorPaymentRetention.lean`）

外部官本依据：《建设工程质量保证金管理办法（2017修订）》（建质〔2017〕138号，2017年7月1日起施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`），第 2 条第 3 款、第 6、7、8、11 条逐字引用。本专题为现行规则正面实现核验（16 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 2 条第 3 款、第 6 条：缺陷责任期 1 年默认与 2 年上限、禁止与履约保证金及其他担保重复预留 | `effectiveDefectMonths`, `retentionPermitted` | `art2_effective_defect_months_le_24`, `art2_unstipulated_defaults_to_12_months`, `art6_pre_completion_performance_bond_forbids_retention`, `art6_alternative_guarantee_forbids_retention`, `art6_post_completion_without_alt_permits_retention` |
| 第 7 条：3% 交叉相乘上限、合规与超额拆解守恒及银行保函同口径 | `withinThreePercentCap`, `legalRetentionCentiFen`, `excessRetentionCentiFen` | `art7_retention_split_conserved`, `art7_within_cap_iff_zero_excess`, `art7_bank_guarantee_same_cap_as_cash` |
| 第 8 条、第 11 条：发包人原因 90 天自动起算、14 天核实与催告 14 天视同认可及具体算例 | `autoEnteredDefectPeriod`, `within14Days`, `deemedApprovedReturn`, `refundDueDay` | `art8_employer_delay_90_day_boundary`, `art8_contractor_fault_or_missing_report_no_auto_entry`, `art11_14_day_period_boundaries`, `art11_no_urge_no_deemed_approval`, `art11_replied_prevents_deemed_approval`, `art11_default_refund_due_14_days`, `art2_6_7_cap_and_no_double_concrete`, `art8_11_periods_concrete` |

**正交与建模边界：**与既有 `ConstructionPricePriority.lean`、`ConstructionTerminationPrice.lean` 正交；不建模工程缺陷成因鉴定、维修费用评估及法定节假日顺延。

---

## 《票据法》票据权利时效与利益返还请求权（`CnLaw/Semantics/CivilCommercial/Bills/BillLimitationPeriods.lean`）

外部官本依据：《中华人民共和国票据法（2004）》（中华人民共和国主席令第 22 号，2004-08-28 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`；第十七条至第十八条正式原文逐字引用）。本专题为现行规则正面实现核验（18 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 17 条：四项五档票据权利时效月数、平年整日近似与递减序关系 | `BillRightCategory`, `limitationMonths`, `limitationDaysApprox`, `allBillRightCategories` | `art17_five_categories_months_and_days`, `art17_limitation_hierarchy` |
| 第 17 条：起算日排除、次日起算、届满当日有效、届满次日消灭及 `Option Nat` 缺失保留 | `BillLimitationInput`, `BillLimitationStatus`, `evalBillLimitation` | `art17_missing_start_returns_none`, `art17_missing_exercise_returns_none`, `art17_start_day_excluded`, `art17_next_day_timely`, `art17_expiry_day_timely`, `art17_after_expiry_extinguished`, `art17_period_partition` |
| 第 18 条：票面金额支付守恒、丧失票据权利衔接利益返还请求权及主体/余额排除 | `RestitutionClaimInput`, `RestitutionOutcome`, `unpaidBillAmountFen`, `evalRestitutionClaim` | `art18_payment_conservation`, `art18_missing_face_returns_none`, `art18_active_bill_right_no_restitution`, `art18_expired_right_triggers_restitution`, `art18_defective_record_triggers_restitution`, `art18_fully_paid_no_restitution`, `art18_non_drawer_acceptor_no_restitution` |
| 第 17–18 条：五档时效与利益返还联动具体算例 | `evalBillLimitation`, `evalBillLifecycle` | `art17_five_categories_concrete`, `art18_restitution_concrete` |

**建模边界：**本模块不建模票据签章形式要件与基础交易关系，亦不建模时效中止、中断与跨月跨年具体公历日数换算。与既有 `LostBillNotice.lean` 及 `CivilTimeLimits.lean` 条文不重叠、分工互补。

---

## 《存款保险条例》偿付限额与 7 个工作日偿付（`CnLaw/Semantics/Economic/Finance/DepositInsuranceCap.lean`）

外部官本依据：《存款保险条例（2015）》（国务院令第 660 号，2015-05-01 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`；第四条、第五条与第十九条逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 4 条：被保险存款范围（人民币与外币）及同业、高管与其他除外情形 | `DepositCategory`, `isInsuredDepositCategory`, `accountInsuredAmountFen` | `art4_rmb_and_fx_insured`, `art4_excluded_categories_not_insured`, `art4_art5_excluded_account_zero_contribution` |
| 第 5 条：50 万元（50,000,000 分）限额合并计算、超额清算守恒、同顺位代位债权与缺失清单保留 | `statutoryMaxCapFen`, `aggregateInsuredBalanceFen`, `computeStatutoryRepayment`, `evalDepositInsuranceClaim` | `art5_payout_and_excess_conserved`, `art5_payout_bounded_by_cap`, `art5_within_cap_full_payout`, `art5_above_cap_capped_and_excess_pos`, `art5_subrogation_equals_payout`, `art5_subrogation_and_excess_conserved`, `art5_missing_accounts_returns_none` |
| 第 19 条：四类偿付触发情形、7 个工作日（自次日起算）期限及 `Option Nat` 缺失分支 | `RepaymentTriggerEvent`, `allRepaymentTriggers`, `evalRepaymentTimeliness` | `art19_four_trigger_events`, `art19_missing_date_returns_none`, `art19_start_workday_excluded`, `art19_day7_timely`, `art19_day8_overdue` |
| 第 4、5、19 条：50 万元差 1 分具体算例与 7 个工作日偿付具体算例 | `computeStatutoryRepayment`, `evalRepaymentTimeliness` | `art4_art5_cap_boundary_concrete`, `art19_seven_workdays_concrete` |

**建模边界：**本模块不建模保费费率与风险处置方案选择，亦不建模外币汇率折算、第 5 条第 4 款社保基金与住房公积金另行偿付办法及投保机构清算实际清偿率。与既有 `Bankruptcy/Deposit.lean` 及 `Insurance/Subrogation.lean` 条文不重叠、分工互补。

---

## 《城市维护建设税法》计税依据、进口不征收与三档税率（`CnLaw/Semantics/Economic/Taxation/UrbanMaintenanceTaxRates.lean`）

外部官本依据：《中华人民共和国城市维护建设税法（2020）》（中华人民共和国主席令第 51 号，2021-09-01 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`；第二条至第五条逐字引用）。教育费附加（3%）与地方教育附加（2%）未纳入本次逐字官本，明示排除于法定主模型之外，仅提供外置附征参数接口。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 4 条：市区 7%、县城或镇 5%、其他地区 1% 三档税率总数与严格递增性 | `TaxpayerLocationTier`, `statutoryRatePct`, `allLocationTiers` | `art4_three_rate_tiers`, `art4_rate_tier_monotonicity` |
| 第 2 条：实际缴纳两税扣除留抵退税守恒、退税超额归零与主税 `Option Nat` 缺失保留 | `domesticTaxBaseFen`, `UmctInput`, `evalUmct` | `art2_missing_main_tax_returns_none`, `art2_tax_base_conservation`, `art2_excess_refund_zeroes_base` |
| 第 3 条：进口货物及境外向境内销售劳务、服务、无形资产不征收城市维护建设税 | `TaxSourceKind`, `isSubjectToUmct`, `evalUmct` | `art3_import_and_crossborder_exempt` |
| 第 5 条：应纳税额精确整数除法守恒、整元交叉相乘、档次与计税依据单调性及档次比例关系 | `computeTaxFen`, `computeTaxRemainderFen` | `art5_division_remainder_conservation`, `art5_exact_cross_multiply_whole_yuan`, `art5_tax_payable_monotonic_in_tier`, `art5_tax_payable_monotonic_in_base`, `art4_art5_tier_ratio_cross_multiply` |
| 外置附征接口与第 2–5 条具体算例 | `evalUmctWithExternalSurcharge`, `evalUmct` | `external_surcharge_none_equals_umct`, `external_surcharge_additive_exact`, `art2_art5_concrete_rates_and_exemption`, `external_surcharge_concrete` |

**建模边界：**本模块不建模增值税与消费税主税计算，亦不建模第 4 条第 2 款省级纳税人所在地具体认定、第 6 条国务院专项减免以及未纳入本次逐字官本的教育费附加与地方教育附加法定规则。与既有 `VatGeneralMainline.lean`、`VatCreditCarryforward.lean` 及 `TaxRecovery.lean` 条文不重叠、分工互补。

---

## 《城镇土地使用税暂行条例》四档税额幅度与起缴时点（`CnLaw/Semantics/Economic/Taxation/UrbanLandUseTaxBrackets.lean`）

外部官本依据：《中华人民共和国城镇土地使用税暂行条例》（国务院令第 709 号，2019-03-02 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`；第三条、第四条、第五条第三款与第九条逐字引用）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 3–4 条：四档每平方米年税额（分）、20 倍上下限比例不变量、严格递增与年税额界限 | `CityBracket`, `minAnnualRateFen`, `maxAnnualRateFen`, `evalAnnualLandUseTaxFen` | `art4_four_brackets_exact_fen`, `art4_max_is_twenty_times_min`, `art4_bracket_strict_monotonicity`, `art3_missing_area_returns_none`, `art3_art4_annual_tax_bounded` |
| 第 5 条第 3 款：经济落后地区降低不超过最低税额 30% 的精确交叉相乘等价性与超限拒绝 | `underdevelopedFloorRateFen`, `reductionWithin30Pct`, `isValidApplicableRate` | `art5_underdeveloped_floor_exact_fen`, `art5_reduction_bound_iff_floor`, `art5_unapproved_cannot_go_below_min`, `art5_exceeding_30pct_reduction_rejected` |
| 第 9 条：新征收耕地满 1 年（12 个月）与非耕地次月（+1 个月）起缴及 `Option Nat` 缺失分支 | `ExpropriatedLandKind`, `startDelayMonths`, `evalNewLandCommencement` | `art9_missing_month_returns_none`, `art9_arable_land_start_month`, `art9_non_arable_land_start_month`, `art9_arable_vs_non_arable_gap` |
| 第 3、4、5、9 条：大城市 105 分/104 分与新征耕地/非耕地起缴具体算例 | `evalAnnualLandUseTaxFen`, `evalNewLandCommencement` | `art4_art5_underdeveloped_concrete`, `art9_new_expropriation_concrete` |

**建模边界：**本模块不建模地方具体土地等级划分，亦不建模第 5 条第 3 款后段经济发达地区报财政部批准提高税额、第 6 条法定免税用地、第 7 条困难减免及第 8 条分期缴纳期限。与既有 `LandAppreciationTail.lean` 条文不重叠、分工互补。

---

## 《房产税暂行条例（2011 修订）》税率、计税依据与免税房产（`CnLaw/Semantics/Economic/Taxation/PropertyTaxRates.lean`）

外部官本依据：《中华人民共和国房产税暂行条例（2011 修订）》（国发〔1986〕90 号发布，国务院令第 588 号修订，2011-01-08 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，第 3–5 条逐字引用）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 5 条：五类法定免税房产编号互斥与免税归零 | `ExemptCategory`, `exemptCategoryNumber`, `allExemptCategories`, `evalPropertyTaxHundredThousandthFen` | `art5_five_exempt_categories_conserved`, `art5_exempt_category_number_injective`, `art5_exempt_property_zero_tax` |
| 第 3 条：10%–30% 减除幅度范围、余值守恒、单调性及缺失/越界返回 `none` | `isValidDeductionPct`, `residualHundredthFen`, `deductedHundredthFen`, `TaxBasis` | `art3_valid_deduction_pct_bounds`, `art3_residual_plus_deducted_conserved`, `art3_residual_monotone_in_deduction`, `art3_missing_original_returns_none`, `art3_invalid_deduction_pct_returns_none`, `art3_missing_rent_returns_none` |
| 第 4 条：从价 1.2% 与从租 12% 精确计算、10 倍关系、0.84%–1.08% 上下界与单调性 | `taxFromResidualTenThousandthFen`, `taxFromRentTenThousandthFen`, `taxFromOriginalHundredThousandthFen` | `art4_rent_rate_is_ten_times_residual_rate`, `art4_from_original_ten_percent_upper_bound`, `art4_from_original_thirty_percent_lower_bound`, `art4_exact_conversion_for_yuan_original`, `art3_art4_taxable_nonneg_monotone` |
| 第 3–5 条：从价、从租、越界与免税具体算例 | `evalPropertyTaxHundredThousandthFen` | `art3_art4_ad_valorem_and_rental_concrete`, `art5_exemption_and_comparison_concrete` |

**建模边界：**减除比例在 10%–30% 区间作为省级外置参数，不建模地方具体减除幅度、无原值时税务机关参考同类房产核定、财政部个案免税批准及第 6 条困难减免审批。

---

## 《土地增值税暂行条例（2011 修订）》四级超率累进税率与普通标准住宅免征（`CnLaw/Semantics/Economic/Taxation/LandAppreciationSuperRate.lean`）

外部官本依据：《中华人民共和国土地增值税暂行条例（2011 修订）》（国务院令第 138 号发布，国务院令第 588 号修订，2011-01-08 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，第 4、7、8 条逐字引用）。与既有 `Taxation/LandAppreciationTail.lean` 正交互补；共 16 条公开定理，不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 4 条：增值额计算与扣除/增值额收入守恒 | `appreciationFen` | `art4_appreciation_zero_when_no_gain`, `art4_revenue_partition_conserved` |
| 第 7 条：四级超率累进逐级分段累加与速算扣除等价性、上界及税后净增值单调不减 | `bracket1DoubleFen`..`bracket4DoubleFen`, `segmentedTaxTwoHundredthFen`, `quickDeductionTaxHundredthFen`, `netAppreciationHundredthFen` | `art7_four_brackets_partition_conserved`, `art7_segmented_eq_quick_deduction`, `art7_segmented_always_even`, `art7_tax_le_sixty_percent_gain`, `art7_tax_monotone_in_gain`, `art7_net_appreciation_monotone_when_taxable` |
| 第 8 条：普通标准住宅 20% 免征、越过 20% 全额计税反向下降及国家建设征收免征 | `TransferCategory`, `LandAppreciationInput`, `evalLandAppreciationTaxHundredthFen`, `evalNetAppreciationHundredthFen` | `art7_missing_or_zero_deduction_returns_none`, `art8_ordinary_residential_exempt_le_20pct`, `art8_state_expropriation_exempt`, `art8_ordinary_residential_above_20pct_full_tax`, `art8_ordinary_residential_nonmonotone_exists` |
| 第 4、7、8 条：四级分段、20% 对比与征收免征具体算例 | `evalLandAppreciationTaxHundredthFen`, `evalNetAppreciationHundredthFen` | `art7_four_brackets_concrete`, `art8_twenty_percent_comparison_concrete`, `art8_expropriation_and_non_ordinary_concrete` |

**建模边界：**与既有 `Taxation/LandAppreciationTail.lean`（清算后普通住宅尾盘按季土增税）正交；不建模第 6 条扣除项目明细归集与第 9 条房地产评估价格核定。

---

## 《印花税法》证券单边征收、计税依据、一证多目与申报期限（`CnLaw/Semantics/Economic/Taxation/StampTaxSchedules.lean`）

外部官本依据：《中华人民共和国印花税法》（中华人民共和国主席令第 89 号，2021-06-10 发布，2022-07-01 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，第 3、5、8–11、16 条逐字引用）。共 16 条公开定理，不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 3、5、8 条：四类计税依据、证券单边征收、合同/书据不含列明增值税与营业账簿合计 | `TaxBaseCategory`, `SecuritiesPartyRole`, `contractOrDeedTaxBase`, `businessBookTaxBase`, `evalSecuritiesStampTax` | `art5_four_categories_conserved`, `art3_securities_transferee_zero_tax`, `art3_securities_transferor_taxed`, `art5_contract_excludes_stated_vat`, `art5_deed_excludes_stated_vat`, `art5_missing_amount_returns_none`, `art5_business_book_base_sum` |
| 第 9–11 条：一证多目分列不超过从高计税、多方分别计税守恒与营业账簿增量计税 | `ScheduleItem`, `separateItemsTax`, `combinedHighestRateTax`, `multipartyTaxSum`, `businessBookIncrementalTax` | `art11_business_book_incremental_zero_if_no_increase`, `art11_business_book_incremental_conserved`, `art9_separate_listing_le_highest_rate`, `art10_multiparty_tax_sum_conserved` |
| 第 16 条：按季/按年/按次 15 日与证券按周 5 日申报解缴期限（次日起算闭区间） | `FilingSchedule`, `filingDeadlineDays`, `isTimelyFiling` | `art16_filing_missing_base_day_returns_none`, `art16_regular_filing_15_days_bounds`, `art16_securities_weekly_5_days_bounds` |
| 第 3、5、8–11、16 条：计税与申报期限具体算例 | `contractOrDeedTaxBase`, `evalSecuritiesStampTax`, `separateItemsTax`, `isTimelyFiling` | `art3_art5_art9_art11_tax_concrete`, `art16_filing_deadlines_concrete` |

**建模边界：**具体税目税率数值由附表确定并外置为十万分率参数，不建模凭证性质归类、第 6–7 条无价格核定、第 12 条免税凭证及节假日顺延。

---

## 研发费用税前加计扣除政策（`CnLaw/Semantics/Economic/Taxation/RdSuperDeduction.lean`）

外部官本依据：财政部、税务总局公告 2023 年第 7 号（2023-03-26 发布，2023-01-01 起执行）、财税〔2015〕119 号、财税〔2018〕64 号（均经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，核心条文逐字引用）。共 18 条公开定理，不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 2023 年第 7 号公告第一条：费用化 100% 加计扣除、资本化 200% 摊销与同额等价 | `RdAccountingTreatment`, `totalPreTaxDeductionFen`, `extraSuperDeductionFen` | `announcement7_expense_super_deduction_100pct`, `announcement7_intangible_amortization_200pct`, `announcement7_equal_base_same_total_deduction` |
| 财税〔2015〕119 号第一条（一）6：其他相关费用 10% 上限（`1/9` 分精确计算）、限内全额计入与超限恰达 10% | `otherExpenseEligibleNinthFen`, `totalEligibleRdNinthFen` | `notice119_other_expense_cap_never_exceeds_10pct`, `notice119_other_expense_within_limit_full_inclusion`, `notice119_other_expense_above_limit_exact_10pct` |
| 财税〔2015〕119 号第二条 1：境内委托研发 80% 计入委托方、受托方归零与杜绝双重加计 | `EntrustmentRole`, `domesticEntrustmentEligibleHundredthFen` | `notice119_domestic_entrustment_80pct_and_trustee_zero`, `notice119_domestic_entrustment_strictly_below_full` |
| 财税〔2018〕64 号第一条、第六条：境外机构 80% 与境内 2/3 双重上限、单调性及境外个人排除 | `OverseasCounterparty`, `overseasEntrustmentEligibleThreeHundredthFen` | `notice64_overseas_institution_within_both_caps`, `notice64_overseas_individual_always_zero`, `notice64_overseas_zero_domestic_blocks_overseas`, `notice64_overseas_monotone_in_actual_and_domestic` |
| 财税〔2015〕119 号第三条 2、第四条、第五条 1：七类负面行业、查账征收、分别核算与 `Option Nat` 缺失保留 | `ExcludedIndustry`, `RdEnterpriseQualification`, `evalExtraSuperDeductionFen` | `negative_list_seven_industries_conserved`, `negative_list_industry_injective`, `notice119_ineligible_enterprise_zero`, `notice119_missing_expense_returns_none` |
| 全套政策具体算例（`decide`） | `totalPreTaxDeductionFen`, `otherExpenseEligibleNinthFen`, `domesticEntrustmentEligibleHundredthFen`, `overseasEntrustmentEligibleThreeHundredthFen`, `evalExtraSuperDeductionFen` | `rd_super_deduction_concrete_2023_and_other_cap`, `rd_entrustment_domestic_and_overseas_concrete` |

**建模边界：**不建模负面清单行业主营业务收入 50% 判定细则、集成电路/工业母机等 120%/220% 专项政策、关联交易定价调整及技术合同登记程序。

---

## 《契税法（2020）》幅度税率、计税依据、法定免税与登记前退税（`CnLaw/Semantics/Economic/Taxation/DeedTaxRateBand.lean`）

外部官本依据：《中华人民共和国契税法（2020）》（中华人民共和国主席令第 52 号，2020-08-11 发布，2021-09-01 施行，经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，第 3–6、12 条逐字引用）。共 16 条公开定理，不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 6 条：六项法定免征契税情形编号互斥与免税归零 | `DeedExemptionCategory`, `exemptionNumber`, `allExemptions`, `evalDeedTaxTenThousandthFen` | `art6_six_exempt_categories_conserved`, `art6_exempt_category_number_injective`, `art6_statutory_exempt_zero_tax` |
| 第 3、5 条：3%–5% 幅度税率检验、越界返回 `none`、上下界与双单调性 | `isValidRateBps`, `computeDeedTaxTenThousandthFen` | `art3_valid_rate_band_iff`, `art3_invalid_rate_returns_none`, `art5_tax_within_three_to_five_percent_band`, `art5_tax_monotone_in_base_and_rate` |
| 第 4 条：成交价格、互换差额对称/等值归零及未核定价格返回 `none` | `DeedBasisInput`, `exchangePriceDiff`, `deedTaxBaseFen` | `art4_sale_base_conserved`, `art4_exchange_diff_symmetric`, `art4_exchange_equal_price_zero_base`, `art4_missing_assessed_price_returns_none` |
| 第 12 条：登记前四类合同失效全额退税与登记后/有效/缺失分支 | `ContractInvalidationGround`, `RefundClaimInput`, `evalPreRegistrationRefundFen` | `art12_four_invalidation_grounds_conserved`, `art12_refund_before_registration_full`, `art12_no_refund_after_registration_or_valid_contract` |
| 第 3–6、12 条：计税与登记前退税具体算例 | `evalDeedTaxTenThousandthFen`, `evalPreRegistrationRefundFen` | `art3_art4_art5_art6_tax_concrete`, `art12_refund_concrete` |

**建模边界：**适用税率在 3%–5% 区间内作为省级外置参数，不建模地方差别税率、价格明显偏低核定与减免审批。

---

## 《中华人民共和国车船税法（2019）》纳税义务、法定免税与按月折算（`CnLaw/Semantics/Economic/Taxation/VehicleVesselTax.lean`）

外部官本依据：《中华人民共和国车船税法（2019）》（中华人民共和国主席令第 29 号，2019-04-23 施行），经聚法现行有效版本核对，暂未收录于仓库 `corpus/`（来源 `batch5_fulltexts/vehicle_vessel_tax_law.txt`）。本专题为现行规则正面核验（19 条公开定理），不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 1–2 条：纳税人范围、车船税额制定机关分流与幅度区间参数化校验 | `TaxAssetKind`, `RateSettingAuthority`, `AnnualTaxBracket`, `isWithinAnnualBracket` | `art2_authority_by_asset_kind`, `art2_bracket_valid_iff`, `art1_outside_scope_zero_tax`, `art2_out_of_bracket_returns_none` |
| 第 3 条：五类法定免税车船项号单射、总数守恒与免税零额 | `StatutoryExemptionCategory`, `exemptionItemNumber`, `allStatutoryExemptions` | `art3_five_exemptions_conserved`, `art3_exemption_number_injective`, `art3_exempt_asset_zero_tax` |
| 第 8 条：取得当月起算、按月折算精确十二分之几守恒、单调性与缺失月份 `none` 保留 | `computeTaxableMonths`, `prorateAnnualTax`, `evalVehicleVesselTax` | `art8_missing_month_returns_none`, `art8_invalid_month_returns_none`, `art8_taxable_months_conserved`, `art8_annual_twelfths_conserved`, `art8_proration_div_mod_identity`, `art8_january_full_annual_tax`, `art8_monthly_divisible_exact_conservation`, `art8_earlier_month_higher_or_equal_tax` |
| 第 6 条及全案具体算例：交强险保险机构代收代缴义务与 48,000 分年额具体算例 | `WithholdingInput`, `evalInsurerWithholding` | `art6_compulsory_insurer_must_withhold`, `art6_vessel_or_exempt_no_withholding`, `art2_art3_art8_tax_concrete`, `art6_withholding_concrete` |

**建模边界：**具体税目税额幅度由附表及省级政府确定并外置为参数，不建模第四条节能与新能源车船减免目录认定及第五条地方定期减免。

---

## 《中华人民共和国民事诉讼法（2023 修正）》第一审判决与裁定上诉期间（`CnLaw/Semantics/Procedural/CivilProcedure/AppealPeriods.lean`）

外部官本依据：《中华人民共和国民事诉讼法（2023 修正）》（中华人民共和国主席令第 11 号，2024-01-01 施行），经聚法现行有效版本核对，暂未收录于仓库 `corpus/`（来源 `batch5_fulltexts/civil_procedure_law.txt`）。本专题为现行规则正面核验（16 条公开定理），不新增 `SEMANTIC_FAULTS`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 171 条：一审判决 15 日、一审裁定 10 日上诉期间与第 11–15 日分流 | `FirstInstanceDocumentKind`, `statutoryAppealDays` | `art171_judgment_days_eq_15`, `art171_ruling_days_eq_10`, `art171_judgment_minus_ruling_eq_5`, `art171_days_11_to_15_judgment_timely_ruling_expired` |
| 第 85 条第 2 款：始日不计入、次日起算、届满当日包含与次日逾期、缺失日期 `none` 保留 | `isWithinAppealPeriod`, `evalAppealTimeliness` | `art85_missing_service_day_returns_none`, `art85_missing_filing_day_returns_none`, `art85_start_day_excluded`, `art85_next_day_included`, `art85_last_day_included`, `art85_day_after_deadline_expired` |
| 第 85 条第 3–4 款：法定休假日顺延、天数守恒与交邮在途时间不计入 | `baseDeadline`, `effectiveDeadline`, `evalAppealTimeliness` | `art85_effective_deadline_ge_base`, `art85_window_length_conserved`, `art85_holiday_extension_cures_base_deadline`, `art85_mailing_excludes_transit_time` |
| 第 171、85 条：综合具体算例 | `evalAppealTimeliness` | `art171_art85_judgment_and_ruling_concrete`, `art85_holiday_and_mailing_concrete` |

**建模边界：**与既有 `CivilProcedure/AppealPanel.lean`（第 41–43 条合议庭组成）正交；不建模涉外 30 日上诉期与送达效力争议。

---

## 《中华人民共和国民事诉讼法（2023 修正）》申请再审期限与审查期（`CnLaw/Semantics/Procedural/CivilProcedure/RetrialApplicationWindow.lean`）

外部官本依据：《中华人民共和国民事诉讼法（2023 修正）》（中华人民共和国主席令第 11 号，2024-01-01 施行），经聚法现行有效版本核对，暂未收录于仓库 `corpus/`（来源 `batch5_fulltexts/civil_procedure_law.txt`）。条号勘误：申请再审六个月期限在 2023 修正版为第 216 条（非第 212 条）。本专题为现行规则正面核验（16 条公开定理）。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 216 条：四类特殊事由项号 `[1,3,12,13]`、双起算点、180 日近似期限与缺失日期 `none` 保留 | `SpecialKnowledgeGround`, `retrialStartDay`, `evalRetrialApplication` | `art216_four_special_grounds_conserved`, `art216_special_ground_number_injective`, `art216_missing_start_day_returns_none`, `art216_missing_application_day_returns_none`, `art216_general_start_day_excluded`, `art216_general_next_day_timely`, `art216_general_deadline_and_after`, `art216_special_ground_uses_knowledge_day` |
| 第 212、213 条：调解书再审要件与解除婚姻关系裁判绝对禁止再审 | `EffectiveInstrumentKind`, `evalRetrialApplication` | `art213_divorce_always_barred`, `art212_mediation_requires_statutory_defect`, `art212_mediation_timely_with_defect` |
| 第 215 条：三个月审查期限（90 日近似）与院长批准延长 | `RetrialReviewInput`, `evalRetrialReviewPeriod` | `art215_missing_review_dates_returns_none`, `art215_review_start_and_deadline`, `art215_president_extension_extends_review` |
| 第 212、213、215、216 条：综合具体算例 | `evalRetrialApplication`, `evalRetrialReviewPeriod` | `art216_art213_art212_window_concrete`, `art215_review_period_concrete` |

**建模边界：**不建模第二百一十一条各项再审事由实体成立与否、第二百一十四条送达与答辩程序及管辖法院层级选择。

---

## 《中华人民共和国仲裁法（2025 修订）》撤销仲裁裁决（`CnLaw/Semantics/Procedural/Arbitration/AwardSetAside.lean`）

外部官本依据：《中华人民共和国仲裁法（2025 修订）》（中华人民共和国主席令第 54 号，2026-03-01 施行），经聚法现行有效版本核对，暂未收录于仓库 `corpus/`（来源 `batch5_fulltexts/arbitration_law.txt`）。重大新法变动：条号调整为第 71–74、77 条，申请撤销期限由六个月缩短为三个月（第 72 条）。本专题为现行规则正面核验（17 条公开定理）。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 71 条：六项法定撤销事由计数守恒、合议庭核实与违背公共利益撤销 | `SetAsideGround`, `VerifiedGroundProfile`, `evalSetAsideMerits` | `art71_six_grounds_conserved`, `art71_ground_number_injective`, `art71_ground_partition_conserved`, `art71_has_ground_iff_count_pos`, `art71_each_ground_triggers_set_aside`, `art71_public_interest_triggers_set_aside`, `art71_no_ground_rejects` |
| 第 72 条：三个月申请撤销期限（90 日近似）、新旧法对比与缺失日期 `none` 保留 | `SetAsideWindowInput`, `evalSetAsideWindow` | `art72_missing_dates_returns_none`, `art72_start_day_excluded`, `art72_next_day_timely`, `art72_deadline_and_after`, `art72_shortened_from_legacy_six_months` |
| 第 73、74、77 条：两个月审理期限、重新仲裁三态与执行程序三态联动 | `evalAdjudicationPeriod`, `evalReArbitrationAction`, `evalEnforcementLinkage` | `art73_adjudication_deadline_rules`, `art74_rearbitration_state_transitions`, `art77_enforcement_state_transitions` |
| 第 71–74、77 条：综合具体算例 | `evalSetAsideWindow`, `evalSetAsideMerits`, `evalAdjudicationPeriod` | `art71_art72_concrete`, `art73_art74_art77_concrete` |

**建模边界：**不建模第七十一条撤销事由事实认定、第七十六条不予执行与第八十三条涉外仲裁裁决撤销。

---

## 《民事诉讼法（2023 修正）》送达方式、送达日期与公告送达期间（`CnLaw/Semantics/Procedural/CivilProcedure/ServiceOfProcessPeriods.lean`）

外部官本依据：《中华人民共和国民事诉讼法（2023 修正）》（中华人民共和国主席令第 11 号，2024-01-01 施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，核对底本 `batch5_fulltexts/civil_procedure_law.txt` 第 88–91、95 条，逐字引用）。本专题为现行规则正面实现核验（18 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 88–91、95 条：五类国内送达方式编号守恒、互斥性与直接送达五类签收主体 | `ServiceMethod`, `serviceMethodNumber`, `allServiceMethods`, `DirectRecipientKind`, `allDirectRecipientKinds` | `art88_95_five_service_methods_conserved`, `art88_95_service_method_number_injective`, `art88_five_direct_recipients_conserved` |
| 第 88、91 条：直接送达回证签收日、邮寄送达回执收件日及 `Option Nat` 缺失保留 | `ServiceInput`, `ServiceStatus`, `evalService` | `art88_direct_service_uses_receipt_sign_day`, `art88_direct_missing_date_returns_none`, `art91_postal_service_uses_receipt_day` |
| 第 89–90 条：留置送达拒收前提与两种方式、电子送达同意/可确认收悉要件及纸质文书义务 | `LeftAtResidenceMode`, `evalService`, `mustProvidePaperCopy` | `art89_left_without_refusal_invalid`, `art89_left_missing_mode_or_date_returns_none`, `art89_left_valid_served_on_record_day`, `art90_electronic_without_consent_invalid`, `art90_electronic_unconfirmable_invalid`, `art90_electronic_valid_served_on_system_arrival_day`, `art90_paper_copy_duty_iff` |
| 第 95 条与具体算例：公告送达前提、30 日期间未满/届满判定与五类方式具体算例 | `publicNoticePeriodDays`, `publicNoticeDeemedDay`, `evalService` | `art95_public_notice_without_precondition_invalid`, `art95_public_notice_before_30_days_pending`, `art95_public_notice_on_or_after_30_days_served`, `art95_public_notice_exact_30_day_gap`, `art88_91_95_service_periods_concrete` |

**建模边界：**不建模送达地址确认书及涉外公告送达 60 日期间（第 283 条）；不建模「受送达人下落不明」「用本节规定的其他方式无法送达」「能够确认其收悉」的个案事实认定及法定休假日末日顺延（个案适用的末日调整须另行核定）。

---

## 《民事诉讼法（2023 修正）》举证期限、延期申请与逾期提供证据程序分支（`CnLaw/Semantics/Procedural/CivilProcedure/EvidenceExchangeDeadline.lean`）

外部官本依据：《中华人民共和国民事诉讼法（2023 修正）》（中华人民共和国主席令第 11 号，2024-01-01 施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，核对底本 `batch5_fulltexts/civil_procedure_law.txt` 第 68 条，逐字引用）。本专题为现行规则正面实现核验（17 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 68 条：逾期说明理由三类状态编号守恒与互斥 | `OverdueExplanationStatus`, `explanationStatusNumber`, `allExplanationStatuses` | `art68_three_explanation_statuses_conserved`, `art68_explanation_status_number_injective` |
| 第 68 条：初始举证期限、期限内延期单调性、逾期申请无效与 `Option Nat` 缺失保留 | `ExtensionRequest`, `effectiveDeadline`, `EvidenceSubmissionInput`, `evalEvidenceSubmission` | `art68_missing_initial_deadline_returns_none`, `art68_missing_submission_day_returns_none`, `art68_missing_extension_request_day_returns_none`, `art68_extension_monotonic`, `art68_late_extension_request_no_effect`, `art68_timely_submission_accepted`, `art68_timely_never_sanctioned` |
| 第 68 条：逾期责令说明理由前置、理由成立免罚、不予采纳与采纳并训诫/罚款互斥分流 | `SanctionChoice`, `EvidenceSubmissionOutcome`, `triggersSanctionBranch`, `outcomeImposesSanction`, `evalEvidenceSubmission` | `art68_overdue_requires_explanation_order`, `art68_overdue_missing_explanation_pending`, `art68_justified_overdue_no_sanction`, `art68_refused_or_unjustified_exclude`, `art68_refused_or_unjustified_accept_with_sanction`, `art68_excluded_never_imposes_sanction` |
| 第 68 条：举证期限延长与逾期处置全分支具体算例 | `effectiveDeadline`, `evalEvidenceSubmission` | `art68_deadline_and_extension_concrete`, `art68_overdue_sanction_branches_concrete` |

**建模边界：**仅建模第 68 条法定程序分支，不建模证据能力与证明力实体审查；不建模「确有困难」「适当延长」「理由成立」「不同情形」及具体训诫/罚款幅度的个案裁量，亦不建模司法解释中举证期限具体天数或失权细则。

---

## 《民事诉讼法（2023 修正）》调解协议司法确认申请期间、管辖路由与裁定救济（`CnLaw/Semantics/Procedural/CivilProcedure/MediationConfirmationProcedure.lean`）

外部官本依据：《中华人民共和国民事诉讼法（2023 修正）》（中华人民共和国主席令第 11 号，2024-01-01 施行；经聚法现行有效版本核对，暂未收录于仓库 `corpus/`，核对底本 `batch5_fulltexts/civil_procedure_law.txt` 第 205–206 条，逐字引用）。本专题为现行规则正面实现核验（18 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 205 条：三类调解来源与管辖法院路由守恒及单射互斥 | `MediationOrigin`, `CompetentCourt`, `allMediationOrigins`, `routeCompetentCourt` | `art205_three_origins_conserved`, `art205_route_competent_court_injective` |
| 第 205 条、第 85 条：三十日申请期间次日起算、首尾四时点与 `Option Nat` 缺失保留 | `confirmationWindowDays`, `confirmationDeadlineDay`, `withinConfirmationWindow`, `evalApplicationAdmissibility` | `art205_window_length_is_30`, `art205_start_day_excluded`, `art205_next_day_included`, `art205_day_30_included`, `art205_day_31_excluded`, `art205_missing_effective_day_returns_none`, `art205_missing_application_day_returns_none` |
| 第 205 条：双方共同申请、管辖校验与四要件齐备受理 | `ConfirmationApplicationInput`, `ApplicationAdmissibility`, `evalApplicationAdmissibility` | `art205_unilateral_application_rejected`, `art205_wrong_court_rejected`, `art205_all_requirements_admissible` |
| 第 206 条与具体算例：裁定有效强制执行、裁定驳回变更/另诉救济及具体算例 | `ReviewRuling`, `PerformanceStatus`, `PostRulingRemedy`, `evalCourtReview`, `evalPostRulingRemedy` | `art206_valid_refused_or_partial_allows_enforcement`, `art206_valid_fully_performed_no_enforcement`, `art206_valid_missing_performance_returns_none`, `art206_dismissed_grants_remediation_or_lawsuit`, `art205_window_and_jurisdiction_concrete`, `art206_ruling_and_remedies_concrete` |

**建模边界：**不建模调解协议实质合法性与自愿性事实审查；不建模「依法设立的调解组织」资质认定、管辖权异议程序、调解协议生效当日即时递交的实务宽限以及法定休假日末日顺延（个案适用的末日调整须另行核定）。
