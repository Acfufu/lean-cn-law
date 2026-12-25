## 海南自由贸易港旅游条例：高风险旅游项目经营安全义务、法律责任路径与施行边界

> 模块 `CnLaw.Semantics.Administrative.HainanFtp.TourismRegulation`，命名空间 `CnLaw.Semantics.Administrative.HainanFtp.TourismRegulation`。

[模型](../../../CnLaw/Semantics/Administrative/HainanFtp/TourismRegulation.lean)按海南省第七届人民代表大会常务委员会第二十次会议 2025 年 9 月 30 日通过、海南省人民代表大会常务委员会公告第 88 号公布、自 2025 年 12 月 1 日起施行的《海南自由贸易港旅游条例》（待补充全国目录键 `hainan_ftp_tourism_2025`，版本 `"2025-12-01"`，第 68 条同时废止《海南省旅游条例》）建模。

金额以人民币整数分（`Nat`）计：1 千元 = `100_000`，5 千元 = `500_000`，1 万元 = `1_000_000`，5 万元 = `5_000_000`。第 54 条九项义务的成立、否定、未决由三值 `FactStatus` 表达，以强 Kleene 合取合成，未决不推定为合规或不合规。

| 条文 | 核心规范与判定边界 | Lean 证明 |
|---|---|---|
| 第 54 条第 1 款首段 | 高风险旅游项目十四类有限枚举：帆船、帆板、潜水、冲浪、水上摩托艇、沙滩车、直升机、滑翔机、热气球、跳伞、滑翔伞、动力伞、牵引伞、探险。原文以“等”收尾，本枚举仅固定十四项明列项目，其他项目是否属高风险须外部核定；`EnumerationMapping` 词条覆盖全部十四个构造子并逐字取自原文。 | `highRiskTourismProjects`、`highRiskTourismProjectsMapping` |
| 第 54 条第 1 款第（一）至（九）项 | 九项经营安全义务有限枚举（`EnumerationMapping` 全覆盖）。九项全成立才判定合规；任一项否定即不合规；无否定但有未决则待定。第（九）项“法律、法规规定的其他要求”为开放兜底，留作外部输入，不自行填充其他法定要求。 | `highRiskOperatingDuties`、`highRiskOperatingDutiesMapping`、`art54OperatingCompliance`、`art54_compliance_three_valued` |
| 第 54 条第 1 款第（四）项 | 具备应急救援设施、设备，为旅游者配备智能定位设备与紧急呼叫设备三项事实须全部成立方合规；任一项否定即否定，未决则待定。 | `art54Item4Compliance`、`art54_item4_all_three_required` |
| 第 54 条第 1 款第（五）项 | 在不影响航行安全的前提下，于设施设备显著位置公示标识号牌、核定载客数量、搜救电话号码；三项公示内容及前置条件、显著位置要求须全部成立，任一项缺失即否定。 | `art54Item5Compliance`、`art54_item5_three_public_contents_all_required` |
| 第 54 条第 1 款第（八）项 | 依法投保相关责任保险，并提示旅游者投保人身意外伤害保险；两项并列义务须均成立。条文仅要求提示旅游者投保意外险，未要求经营者为旅游者投保该险。 | `art54Item8Compliance`、`art54_item8_insurance_and_reminder_both_required` |
| 第 54 条第 2 款 | 市、县、自治县人民政府旅游主管部门定期通过线上线下渠道公布依法取得经营许可或者备案的企业名录并引导旅游者；该义务为政府主管部门义务，与第 1 款经营者九项义务分开建模，不能以政府未公布名录倒推经营者违反第 1 款义务。 | `art54DirectoryPublicationDuty`、`art54_directory_publication_is_government_duty` |
| 第 54 条第 3 款 | 法律、法规未明确规定安全监督管理部门时，由高风险旅游项目所在地县级人民政府确定；已明确规定的转否定；是否已明确规定未决则待定。本款仅确定“由谁确定”，不直接确定具体部门。 | `art54SafetyRegulatorDetermination`、`art54_regulator_determination_boundary` |
| 第 54 条与第七章、第八章罚则 | 经逐条核对原文：第七章第 56—59 条为监督管理与投诉、信用规定，不含罚则；第八章第 60 条针对第 46 条，第 61 条、第 64 条针对第 47 条，第 62 条、第 63 条为吊销后资格限制与严重失信名单，第 65 条针对不文明旅游行为，第 66 条针对拒绝、阻碍监督检查或隐瞒事实，第 67 条为转致与相对集中执法衔接；无任何条文直接引用第 54 条，第 54 条九项义务自身均无独立罚则。候选核查路径包括第 55 条第 2 款、第 66 条、第 67 条第 1 款（不排除具体行为如进入法律、法规明令禁止旅游区域时并存触发第 46、60 条等本条例其他罚则）。最终入口 `art54ViolationConsequence?` 仅在 `(violated = .established, thisRegOtherwisePenalizes = .negated, externalLawPenalizes = .established)` 时返回 `some (.art67Referral, false, false)`，其余全部组合（包括 `thisRegOtherwisePenalizes = .undetermined`）均返回 `none`；中间层 `art67ReferralApplies` 严格区分否定与待核。 | `art54IndependentPenalty?`、`art54_no_independent_penalty`、`art54ConsequenceRoutes`、`art54ConsequenceRoutesMapping`、`art67ReferralApplies`、`art67_referral_established_iff`、`art67_referral_negated_iff`、`art67_referral_undetermined_iff`、`art54ViolationConsequence?`、`art54_final_consequence_iff`、`art54_final_consequence_none_iff`、`art54_obligation_violation_routes_to_art67_without_local_fine` |
| 第 55 条第 2 款 | 违反第 55 条第 1 款在禁止通行、不具备通行条件或者景区未开放区域组织高风险旅游活动，发生旅游意外事故并产生救援费用的，旅游活动组织者与被救助人均承担实际产生的救援费用；属法定费用承担规则而非行政处罚。 | `art55RescueCostLiability`、`art55_rescue_cost_exact`、`art55_rescue_cost_established_iff`、`art55_rescue_cost_negated_iff`、`art55_rescue_cost_undetermined_iff`、`art55_rescue_cost_both_bearers` |
| 第 66 条 | 旅游经营者及其从业人员拒绝、阻碍监督检查或隐瞒相关事实的，责令改正（确认阻碍时保留 `orderRectification = true`）；逾期未改正处 5 千—5 万元（`500_000`—`5_000_000` 分），未核定时罚款状态保持 `undetermined` 且金额栏返回 `none`；情节严重的吊销旅行社业务经营许可证（仅对旅行社主体适用，非旅行社恒为 `negated`，旅行社在情节严重未核定时保持 `undetermined`）；治安管理处罚外部衔接。全称定理约束全部主体与两项事实三态组合。 | `Art66Disposition`、`art66InspectionObstruction?`、`art66_subject_distinction_and_fine_band`、`art66_undetermined_distinct_from_negated`、`art66_all_subjects_exact` |
| 第 65 条 | 旅游者或旅游从业人员存在不文明旅游行为并造成严重社会不良影响的，可以采取劝阻、制止措施、实施不文明旅游行为记录管理，并可以处 1 千—1 万元（`100_000`—`1_000_000` 分）；三要件缺一即不适用，属“可以处”裁量罚。 | `art65UncivilPenalty?`、`art65_fine_band_and_trigger` |
| 第 62 条 | 旅行社被吊销旅行社业务经营许可证的，其法定代表人、主要负责人、控股股东、实际控制人自处罚之日起 5 年内不得从事旅行社经营管理及相关业务；被吊销导游证的导游自处罚之日起 5 年内不得重新申请导游证或从事导游业务。按整年 5 建模，届满日以处罚日加五年并按闰日钳制。 | `art62RevocationTargets`、`art62RevocationTargetsMapping`、`art62BarYears`、`art62DisqualificationEnd?`、`art62_five_whole_years_and_end_dates` |
| 第 68 条 | 2025 年 12 月 1 日起本条例施行，《海南省旅游条例》同时废止；2025-11-30 及以前仅表明本条例尚未施行（不由单个布尔值推定任意早年均适用原条例）；无效公历日 fail-closed 返回 `false`。 | `art68RegimeInForce`、`art68_boundary_nov30_old_dec1_new` |
| 跨法桥接：《立法法》第 84 条第 3 款、地方性法规处罚权限 | 条例作为海南省人大常委会制定的海南自由贸易港法规，具有法律规定授权且仅在海南自由贸易港范围内实施时，符合《立法法》第 84 条第 3 款特殊授权要件；欠缺法律规定授权时不成立。第 65 条罚款、第 66 条罚款及吊销旅行社业务经营许可证（`.revokeOtherPermit`）在补充设定程序完备时经 `checkPenaltyClause .provincialLocalRegulation` 核验不触发越权瑕疵；若设定吊销营业执照，则检出 `prohibitedLocalPenaltyKind`。 | `hainan_ftp_tourism_art84_authorization_bridge`、`art65_art66_penalty_clauses_no_ultra_vires`、`local_regulation_cannot_set_business_license_revocation` |

**模型边界与待法学复核事项**

- **第 54 条无独立罚则及竞合/转致边界（立法技术瑕疵 / 待补解释空白 待复核）**：第 54 条自身未对应设置独立罚则，但违反第 54 条的具体行为可能并存符合第 46、60 条（如在依法禁止旅游区域组织活动）等本条例其他条款，须在 `art67ReferralApplies` 外部核定“本条例其他条文未设处罚”与“有关法律、法规已有处罚规定”两项前提，不得将第 67 条第 1 款视为当然转致或穷尽路径。究竟属立法技术上的罚则空缺、依赖其他法律法规的体系安排，抑或有意留白，留待法学复核定性。
- **第 54 条第 1 款第（九）项兜底与“等”字开放列举（待补解释空白）**：“法律、法规规定的其他要求”的具体规范来源，以及十四项明列之外哪些项目属于“等高风险旅游项目”，原文未封闭界定，模型以外部事实输入处理，不推定其成立。
- **第 54 条第 1 款第（五）项“不影响航行安全”的条件性质（待补解释空白）**：该短语既可读作公示义务的合法施行方式约束，亦可读作公示义务的成立前置条件；模型暂按前置条件与其余要素一并纳入强 Kleene 合取，最终定性留待法学复核。
- **第 54 条第 2 款“定期”与第 66 条“情节严重”、第 65 条“不文明旅游行为”“严重社会不良影响”（待补解释空白）**：条文均未给出量化周期、程度标准或认定口径，模型一律作为外部事实输入，不作司法推定。
- **第 62 条“自处罚之日起五年内”的期间边界（待复核）**：模型以处罚日为起算日按整年加 5（闰日按目标年份当月最后一日钳制），是否包含处罚当日以及届满日当日的最后时刻，条文未明确，留待法学复核。
- **跨法桥接边界**：上述桥接定理仅在现有模型口径内核对所点名的上位法条款（《立法法》第 84 条第 3 款及地方性法规处罚权限规则）与条例第 65、66 条、第 68 条的点对点契合，不构成对条例整体合法性或全部上位法约束的穷尽审查，亦不替代法学复核。
