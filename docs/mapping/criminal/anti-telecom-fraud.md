## 《反电信网络诈骗法》涉诈出境限制、多档罚则与责任救济核验（第 36、38–44、46、48、50 条）

模块 `CnLaw.Semantics.Criminal.AntiTelecomFraud.AntiTelecomFraud`，命名空间 `CnLaw.Semantics.AntiTelecomFraud`。

`CnLaw/Semantics/Criminal/AntiTelecomFraud/AntiTelecomFraud.lean` 基于全国性法律目录已锁定文本《中华人民共和国反电信网络诈骗法》（`cn_08_004`，2022 年 9 月 2 日通过，2022 年 12 月 1 日起施行，24 条公开定理，零 `sorry`、零自定义公理）对其施行日、涉诈不准出境双轨权限与期限、三组违法所得倍数与兜底罚则、四类机构双罚阶梯及民行刑责任并行与行政救济进行正面核验，不新增立法缺陷条目。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 50 条：2022 年 12 月 1 日起施行及临界日期分界（2022-11-30 未施行、2022-12-01 施行） | `effectiveDate`, `inForceOn` | `art50_in_force_iff`, `art50_effective_cliff_concrete` |
| 第 36 条第 1、2 款：移民管理机构重大嫌疑不准出境 vs 设区的市级以上公安机关对涉诈刑事处罚人员自处罚完毕之日起 6–36 个月不准出境（县级否决、未处罚完毕否决、未知层级保留 `.undetermined`） | `PublicSecurityLevel`, `ExitBanAuthorityKind`, `art36p1ExitBanEligible`, `exitBanDurationValid`, `art36p2ExitBanAuthorized` | `art36p1_eligible_iff`, `art36p2_duration_valid_iff`, `art36p2_authorized_iff`, `art36p2_below_prefecture_negated`, `art36p2_incomplete_penalty_negated`, `art36_cliffs_concrete` |
| 第 38 条第 2 款、第 42 条、第 44 条：三组“违法所得 1–10 倍 + 10 倍门槛定额兜底”（1 万/10 万、5 万/50 万、2 万/20 万）上限全区间单调无倒挂、临界点下限阶跃（0 → T）及拘留门槛分流（第 38(2) 条强制 10–15 日 vs 第 42、44 条仅情节严重并处 15 日以下） | `GainPenaltyTrack`, `NatRange`, `gainThresholdFen`, `fallbackFineCapFen`, `gainFineRangeFen`, `gainDetentionDays` | `gainPenalty_fallback_eq_ten_threshold`, `gainPenalty_max_monotone`, `gainPenalty_max_continuous_at_threshold`, `gainPenalty_min_step_at_threshold`, `gainPenalty_range_well_formed`, `gainPenalty_detention_non_serious_split`, `art42_art44_detention_iff`, `gainPenalty_cliffs_concrete` |
| 第 39、40、41、43 条：电信、金融支付、互联网与监测义务主体两档罚则（5–50 万 / 50–500 万于 50 万元无缝衔接）、情节严重触发直接责任人 1–20 万双罚及各条专属处置权限差异（第 40 条独有停止新增/缩减业务，第 41、43 条独有关闭网站/应用，第 43 条原文未授吊销证照权限） | `EntityPenaltyArticle`, `EntityViolationSeverity`, `SevereEntityMeasures`, `EntityPenaltySpec`, `entityPenaltySpec` | `entityPenalty_fifty_wan_seam`, `entityPenalty_responsible_person_fine_iff`, `art43_no_license_revocation_vs_arts39_41`, `art40_vs_art41_art43_measures_split` |
| 第 46 条、第 48 条：民行刑责任并行（已受刑事或行政处罚不免除民事赔偿）与行政处罚/行政强制措施复议诉讼双路径 | `art46CivilLiabilityAttached`, `ChallengedDecisionKind`, `art48AdminRemedyEligible` | `art46_civil_independent_of_public_sanctions`, `art46_civil_liability_iff`, `art48_remedy_eligible_iff`, `art46_art48_concrete` |

**建模边界与配套核查**：
- 金额统一以整数“分”（`Nat`，1 元 = 100 分）计量，期限以整月（三年 = 36 个月）计量；第 36 条机关层级、刑事处罚、处罚完毕等事实采用 `FactStatus` 三值逻辑，缺证不静默推定。
- 第 38 条第 2 款与第 42、44 条发生竞合时的特别法优先或《行政处罚法》第 29 条罚款择高选择（参见仓内 `reports/national_300_semantic_audit/all_screened.jsonl` 相关法学讨论）由外部法教义判断处理，本模块分别忠实建模各条法定后果。
- “重大涉电信网络诈骗活动嫌疑”“情节较轻”“情节严重”的个案事实认定，以及民事侵权构成与赔偿额计算（《民法典》）、行政复议与行政诉讼受案期限（《行政复议法》《行政诉讼法》）属外部范围。

## 企业申请开户，刚好达到上限就可以按异常拒办吗？

模块 `CnLaw.Semantics.Criminal.AntiTelecomFraud.AccountOpening`，命名空间 `CnLaw.Semantics.AntiTelecomFraud.AccountOpening`。

[《中华人民共和国反电信网络诈骗法》第15–17条、第50条](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2025/art_df01b37cd979448d8c025ceeb9373920.html)（2022年9月2日通过，2022年12月1日施行）。模型在 `CnLaw/Semantics/Criminal/AntiTelecomFraud/AccountOpening.lean`。以下按银行业金融机构、非银行支付机构及有关部门的法定身份分别判断。

仅凭达限，不能依据第16条第2款认定异常并拒办。异常证据待查时，拒办权限仍待定。

假设外部规则按同一口径限 3 户，已有 2 户。新增 1 户恰好达限，第16条第1款的数量禁止未触发。若经识别存在异常，机构仍有权加强核查或者拒绝开户。新增 2 户则超限，即使没有识别出异常，数量禁止仍成立。3 只是算例。未超限不保证开户，核查也不消除超限。

| 条款及原文投影 | 可复核的判断 | 定理 |
|---|---|---|
| 第15条第1款 `diligenceProjection` | `diligenceGap` 分开查开户、支付结算与关系存续。即使当天没有办理新业务，关系存续时已证未识别受益所有人仍构成缺项。三种场景均已排除或四项均已履行，缺项判断为否。其余未决情形保留待定。 | `art15_gap_iff`、`art15_no_gap_iff` |
| 第16条第1、2款 `quantityProjection`、`discretionProjection` | `assess` 以现有量加申请量比较上限。未知上限只影响数量判断。异常待查返回 `none`，已否定返回 `some []`，已确认给出两种可选措施。 | `art16_bar_iff`、`art16_assessment`、`art16_first_excess`、`art16_choices_iff` |
| 第16条第3款三句 `clearingProjection`、`reportingProjection`、`restrictionProjection` | `institutionalDuty` 区分组织清算机构建设机制、提供名下查询渠道和金融机构报送信息。对本款相关信息，`misuse` 检查每项用途，反诈兼营销仍命中禁止他用。 | `art16_lookup_iff`、`art16_misuse_iff`、`art16_use_status`、`art16_mixed_use` |
| 第17条第1款两句 `controlsProjection`、`networkProjection`，第2款 `registryProjection` | `institutionalDuty` 区分机构防控、有关部门联网核查和登记机关核验监督、协助尽调及受益所有人识别。可能虚假登记或涉诈异常触发重点检查。依法撤销另触发及时共享。 | `art17_priority_iff`、`art17_duty_status`、`art17_sharing_iff`、`art17_controls_before_identification` |

四类履职身份分别由 `clearingRoleProjection`、`controlsRoleProjection`、`networkRoleProjection`、`registryRoleProjection` 对照原文。同一机构可以按不同身份分别查询。

登记风险不能自动补足异常开户认定。重点检查按两个风险线索任一成立处理，具体认定及“及时”留给外部。仅判断所列职责和权限，未推定其他授权、处罚或救济。第32条第3款列明的处置依据未列第16条，名下查询渠道不能直接当作拒办申诉机制。既有 `art15PaymentDueDiligence` 处理支付结算主体，本专题核验三类场景下的具体缺项。

在仓库根目录复现原文与抽取对照，再检查叶模块（需已构建依赖）。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_08_004 --articles 15 16 17
lake env lean CnLaw/Semantics/Criminal/AntiTelecomFraud/AccountOpening.lean
```
