# 海南自由贸易港游艇产业促进条例（2022-07-01）语义映射

> 模块 `CnLaw.Semantics.Administrative.HainanFtp.YachtIndustryPromotion`，命名空间 `CnLaw.Semantics.Administrative.HainanFtp.YachtIndustryPromotion`。

模型：[`CnLaw/Semantics/Administrative/HainanFtp/YachtIndustryPromotion.lean`](../../../CnLaw/Semantics/Administrative/HainanFtp/YachtIndustryPromotion.lean)，法源键 `hainan_ftp_yacht_industry_2022`，版本字样 `2022-07-01`。原文依据《海南自由贸易港游艇产业促进条例》共 56 条；金额统一换算为整数分（1 万元 = 1_000_000 分）。

| 条文 | 核心规范与判定边界 | Lean 证明 |
|---|---|---|
| 第 2 条、第 55 条第 1 项 | 界定游艇须具备游览观光/休闲娱乐/商务用途及机械推进动力装置，排除军事、渔业、体育运动船艇及普通客船、摩托艇、皮划艇、冲锋舟、无机械动力帆船、长度小于 5 米船艇等九类列举船舶及“等船舶”未列明排除情形（四类三态输入）。 | `art2Art55ExclusionList`、`art2Art55ExclusionMapping`、`art2Art55YachtScope`、`art2_any_exclusion_established_negates`、`art2_exclusion_undetermined_stays_pending`、`art2_no_exclusion_power_boundary`、`art2_yacht_scope_established_iff` |
| 第 22 条第 1 款 | 游艇登记资格条件与主体准入边界。 | `art22RegistrationEligibility`、`art22_registration_eligibility_boundary` |
| 第 24 条 | 进口游艇船龄放宽上限 5 年（整年判定，任意自然数 `n` 满足 `n ≤ 5` 为真、超过 5 年为假；仅判定是否满足船龄放宽上限，不代表必获登记；原文未设基准船龄）。 | `art24AgeRelaxation`、`art24_age_relaxation_iff`、`art24_age_boundary` |
| 第 25 条第 2 款 | 租赁游艇操作人员年龄与资格限制（年龄边界 65/66）。 | `art25LeasingOperatorQualification`、`art25_leasing_operator_age_boundary` |
| 第 25 条第 3 款 | 境外游艇驾驶证换证及短期免换证路径边界。 | `art25CertificateReplacement`、`art25ShortTermNoReplacement`、`art25_certificate_route_boundary` |
| 第 26 条 | 游艇乘员定额 29 人上限及超 29 人转按客船管理的界线（边界 29/30）。 | `art26PassengerShipRegimeRequired`、`art26_quota_boundary` |
| 第 27 条 | 游艇实名登记与乘员实名查验合规边界。 | `art27RealNameCompliance`、`art27_real_name_compliance_iff` |
| 第 28 条第 1 款 | 游艇航行规则合规要件与夜航许可边界。 | `art28NavigationRules`、`art28NavigationRulesMapping`、`art28NavigationCompliance`、`art28NightNavigation`、`art28_navigation_compliance_iff`、`art28_night_navigation_boundary` |
| 第 28 条第 2 款 | 禁止游艇进出港情形判定边界。 | `art28EntryExitProhibited`、`art28_entry_exit_prohibited_boundary` |
| 第 31 条第 2 款、第 3 款 | 租赁游艇五项经营义务合规边界及距岸 20 海里“以外”（严格大于 20，边界 20/21）禁航限制。 | `art31LeaseDuties`、`art31LeaseDutiesMapping`、`art31DutyCompliance`、`art31BeyondTwentyNmProhibited`、`art31_five_duties_compliance_iff`、`art31_coastal_distance_boundary` |
| 第 38 条第 2 款 | 游艇登临检查原则与例外触发边界。 | `art38BoardingInspectionPrinciple`、`art38_boarding_inspection_boundary` |
| 第 46 条 | 未持有效证件或违规操作游艇的行政处罚阶梯。 | `art46Penalty`、`art46_penalty_boundary` |
| 第 47 至 50 条 | 第 47–50 条违规经营、超定额、超航区与实名制等行政罚款梯度。 | `art47Penalty`、`art48Penalty`、`art49Penalty`、`art50Penalty`、`art47_penalty_boundary`、`art48_penalty_boundary`、`art49_penalty_boundary`、`art50_penalty_boundary` |
| 第 51 条 | 违法所得低于 1 万元（`1_000_000` 分）处 3 万–10 万元，达 1 万元及以上处违法所得 5 倍–10 倍罚款，并与前档共享 3 万元端点。 | `art51Penalty`、`art51_gain_boundary`、`art51_gain_bands_exact`、`penalty_tiers_share_30000_yuan_endpoints` |
| 第 52 条 | 国家机关及其工作人员滥用职权、玩忽职守、徇私舞弊法律责任，仅适用于公职主体而不含私营经营者。 | `art52Subjects`、`art52SubjectsMapping`、`art52LiabilityScope`、`art52_only_public_subjects`、`art52_private_operators_excluded` |
| 第 53 条、第 56 条 | 法律责任转致触发条件及 2022 年 7 月 1 日施行日期。 | `art53ReferralStatus`、`art56EffectiveDate`、`art53_referral_established_iff`、`art56_effective_date` |
| 跨法桥接 | 衔接《立法法》第 84 条第 3 款海南自贸港法规授权、地方性法规处罚权限（不含吊销营业执照）及规章罚款限额契约。 | `yacht_art84_authorized`、`yacht_penalty_no_ultra_vires`、`yacht_revoke_business_license_defect`、`yacht_rule_fine_cap_defect` |
**模型边界与待法学复核点**
- 第2条与第55条第1项的游艇用途、机械推进动力装置、九类列举排除类别及“等船舶”未列明排除情形均按三态 `FactStatus` 外部事实输入；未列明类型是否落入“等船舶”待外部核定。
- 第24条仅以整年 `Nat` 判定上限 5；原文未规定基准船龄，未设基准船龄比较。
- 第25条第3款“短期”及“依照有关规定”配套适用条件未定义，免换证前仍须先核其他有关规定，留作外部核定。
- 第47至51条共用 `ArticlePenalty` 仅建模罚款、警告、没收、停业整顿与收回标识号牌，未单独建模“责令改正/责令限期改正”指令；第49条因此仅计算罚款，`(true, false)` 与 `(false, false)` 均返回空处罚结构。
- 第46条情节严重档对操作人员仅规定暂扣至吊销适任证书，未另列罚款，模型将操作人员罚款栏置零；是否并处罚款待法学复核。
- 第51条违法所得以分计，`< 1_000_000` 分与 `≥ 1_000_000` 分适用不同罚款结构；`art51_gain_bands_exact` 对任意自然数 `g` 全称锁定 `5*g` 至 `10*g` 倍数区间。
**跨法桥接边界**：《立法法》第84条第3款授权路径、地方性法规处罚权限与规章罚款上限仅用于桥接核验，具体补充程序由立法卷宗核实；`yacht_rule_fine_cap_defect` 中 `ruleFineCapFen := none` 仅演示限额未配置时的缺陷报错，不单独证明实际超出某特定限额。
