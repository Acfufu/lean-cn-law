## 《水法》与《防沙治沙法》全法条文建模、边界核验与责任衔接

本专题补齐两部生态环境领域基础法律尚未覆盖的全部条文，并与既有模型严格隔离、不重复改写既有文件：

- [《中华人民共和国水法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201610/t20161008_365107.shtml)（`cn_07_007`）：采用 2016-07-02 修正施行文本（共 82 条）。既有专题已覆盖第 53、67、71 条，本次新增覆盖其余全部 79 条（第 1–52、54–66、68–70、72–82 条）。水事纠纷模型深化第 56–58 条的既有覆盖。
- [《中华人民共和国防沙治沙法》](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml)（`cn_07_012`）：采用 2018-10-26 修正施行文本（共 47 条）。既有专题已覆盖第 10、15–17、20–22、24–29、34–35、37–44 条，本次新增覆盖其余全部 24 条（第 1–9、11–14、18–19、23、30–33、36、45–47 条），共 2 个模块、52 条公开定理（覆盖分片登记 24 条代表定理）。

所有法条引文均逐字核对自仓库固定官方镜像（`lexifina/china-law@8cfb75cfc5`）。事实条件统一采用 `FactStatus` 三值语义，未查明或存在冲突的事实保留未定，不推定为合规或否定，且各模块中的三态规则均配有完整等式或成立/否定双分支充要刻画定理（`*_eq` / `*_negated_iff` / `*_tristate_iff`）；金额统一以非负整数「分」表示，比例与滞纳金采用整数交叉相乘精确计算（不引入舍入规则）；跨法废止临界日期与留存施行日采用公历 `Ymd` 精确比较，杜绝固定天数近似。

### 一、《中华人民共和国水法》模块与关键边界（79 条）

| 模块 | 覆盖条款 | 核心规则与关键边界 | 代表定理 |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Ecology.WaterLaw.GeneralAndGovernance` | 第 1–13 条 | 领域与地表水/地下水范围；国家所有权与农村集体水塘、自建自管水库使用权（须同时满足修建和管理两项要件）；第 5 条县级以上水利基建与纳入计划全称三态等式（县级以上人民政府已加强建设、是否纳入计划尚未查明时，履行状态未定）；取水许可与农村集体水塘水库但书；流域管理与行政区域管理分级职权 | `art2_scope_iff`, `art3_reservoir_requires_both_built_and_managed`, `art5_infrastructure_duty_eq`, `art7_permit_and_exemption_iff`, `art12_competence_eq` |
| `CnLaw.Semantics.Ecology.WaterLaw.Planning` | 第 14–19 条 | 四类流域/区域规划分类；第 15 条全五类服从顺位及综合规划/涉土专业规划多规协调全称等式；第 17 条全部五条编制审核批准备案路线与未明分支全称等式；第 18 条严格执行与原批准机关修改锁全称等式；第 19 条按重要/跨省江河湖泊（流域机构同意书）、其他江河湖泊（地方水行政部门同意书）、非江河湖泊水工程（如第 79 条地下水源调配工程，保留流域综合规划要求但不适用江河湖泊同意书禁开工门槛，且不据此推定整体开工许可）及选址未明四分支。另分别核对涉及防洪时遵循防洪法的要求，以及涉及其他地区和行业时建设单位事先征求有关地区和部门意见的义务（模型把是否涉及作为一项汇总事实） | `art15_compliance_eq`, `art17_approval_check_eq`, `art18_binding_and_modification_eq`, `art19_project_commencement_eq`, `art19_local_consent_insufficient_on_cross_provincial` |
| `CnLaw.Semantics.Ecology.WaterLaw.Development` | 第 20–31 条 | 城乡居民生活用水优先及干旱半干旱地区生态用水；跨流域调水四要件；缺水地区限制城市规模与高耗水项目；农村集体修建水库审批；第 27 条双分量全称等式涵盖永久拦河闸坝通行设施/获准补救、施工蓄水安排与费用承担，以及建坝后通航的要求（原不通航的河流或人工水道建闸坝后可以通航时，闸坝建设单位须同时修建过船设施或预留其位置）；第 30 条生态流量、水位与自然净化能力调度义务完整三态刻画；违反规划的治理责任。采矿或地下工程疏干排水造成法定损害时，采矿单位或建设单位须补救。补偿另以他人生活、生产遭受损失为条件 | `art21_priority_iff`, `art25_rural_water_spec`, `art27_dam_compliance_eq`, `art30_flow_duty_iff`, `art30_flow_duty_negated_iff`, `art30_flow_duty_tristate_iff`, `art31_liability_spec` |
| `CnLaw.Semantics.Ecology.WaterLaw.Protection` | 第 32–43 条 | 第 32 条三分量全称等式：水功能区划分级审批（对照 2018 年机构改革前后称谓）、第 3 款水域纳污能力核定与限制排污总量意见（独立于日常是否超标）及第 4 款重点污染物排放总量超过控制指标或水质未达水域使用功能要求时的报告与通报；第 34 条排污口规则全称等式及双候选分歧（饮用水水源保护区内禁止设置排污口，在江河、湖泊新建、改建或扩大排污口须经有管辖权的水行政主管部门或流域管理机构同意，且项目环境影响报告书须获批准）；第 38 条涉河建设审查合规与损坏补偿（含「违法工程除外」但书）双分量全称等式；第 40 条围湖造地绝对禁止、退地还湖与围垦河道四步审批例外三分量全称等式；第 42 条明确区分安全保障触发、限期除险触发与地方政府履行状态（水行政部门监督职责与具体期限另标范围）；第 43 条保护范围划定与保护范围内危害活动禁令（含明列的四类及其他危害活动）双分量全称等式（仅影响运行或仅危害安全可否单独触发待法学复核） | `art32_zoning_capacity_and_monitoring_eq`, `art32_agency_name_candidates_disagree`, `art34_outlet_rules_eq`, `art38_river_works_eq`, `art40_reclamation_eq`, `art42_safety_duty_eq`, `art43_protection_rules_eq` |
| `CnLaw.Semantics.Ecology.WaterLaw.AllocationAndConservation` | 第 44–52、54–55 条 | 两级水中长期供求规划；跨省/省内水量分配与旱情预案及边界河流项目批准；年度用水总量控制边界；第 48 条直接取水许可与水资源费义务及合规双分量全称等式、候选分歧与普通独立塘库无分歧对照；超定额累进加价精确边界；第 50 条农业节水防渗与效率提升；淘汰名录经营性使用停止义务；第 52 条城市人民政府四项节水义务域内外全称等式；供水四项定价原则 | `art47_total_and_quota_eq`, `art48_withdrawal_permit_eq`, `art48_art7_exemption_divergence`, `art49_metering_and_surcharge_eq`, `art51_industrial_and_phaseout_eq`, `art52_urban_saving_out_of_scope_eq`, `art52_urban_saving_in_scope_eq`, `art55_water_fee_and_pricing_iff` |
| `CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision` | 第 56–63 条 | 第 56 条跨行政区域水事纠纷裁决的遵照执行义务与交界禁建/现状冻结双分量全称等式；第 57 条单位与个人水事纠纷可调解、可直接民事诉讼（非调解前置）及单方改现状违法三分量全称等式；临时处置措施服从义务；第 60 条四项水政监督检查措施与措施未明返回未定全称等式、配合义务、亮证义务与上级责令改正 | `art56_inter_regional_dispute_eq`, `art57_private_dispute_eq`, `art60_power_authorized_eq`, `art62_credential_duty_iff` |
| `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution` | 第 56–58 条 | 协商、裁决与执行，调解和民诉，现状保护，临时处置权限和服从义务 | `art56_resolution_eq`、`art57_resolution_eq`、`art58_resolution_eq`、`art56_pending_ruling`、`art57_suit_routes_eq`、`art57_pending_authority`、`art58_pending_measure` |
| `CnLaw.Semantics.Ecology.WaterLaw.LiabilityAndSupplementary` | 第 64–66、68–70、72–82 条 | 第 64 条公职渎职刑责与处分分流（严重后果作为共同门槛之适用待法学复核）；第 65 条三款触发与 1 万至 10 万元全区间内外边界全称等式（含第 1 款触发、±1 分边界、补办未准但按期拆除对照与第 2/3 款轻重倒挂）；第 66、68、69、72 条各分量全称等式及第 69 条独立无证前提下吊销许可证错配；第 70 条任意正欠费 `m > 0` 与任意天数 `d` 之分子临界等价、`d ≥ 501` 精确整分滞纳金分歧（含 `m = 500, d = 502` 对照）、部分滞纳 `0 < m ≤ T` 时两罚款区间不交充要条件 `T > 5m` 及 `T = 5m` 共端点证明与双候选分歧；第 73 条单纯字面沉默全称等式；第 75 条跨区限域与域内四类违法触发全称等式；第 78 条国际条约优先与保留条款；第 81 条防洪转致与 2026-08-15 废止切换双分量全称等式及第 82 条原施行日留存全称等式 | `art65_fine_assessment_eq`, `art65_p2_vs_p3_penalty_inversion_under_chained_reading`, `art66_sanction_eq`, `art69_withdrawal_sanction_eq`, `art70_fee_default_sanction_eq`, `art70_general_late_fee_crossing`, `art70_fine_base_interval_and_candidates_spec`, `art72_liability_eq`, `art73_embezzlement_eq`, `art75_sanction_eq`, `art81_referrals_eq`, `art82_effective_date_boundary_eq` |

#### 2016 年修正版的水事纠纷处理

模块 `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution`，命名空间 `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution`。[2026 年修订文本](https://www.court.gov.cn/zixun/xiangqing/516381.html)自 2027 年 3 月 22 日起施行。跨期适用及第 78、80、81 条所涉范围另核。

- 第 56 条要求不同行政区域协商。协商不成即由上一级政府裁决，裁决作出后有关各方须遵照执行。纠纷未决时，各方协议或共同的上一级政府批准有其一，即排除本款相应禁令的违反。分别核对交界线两侧一定范围内修建列举工程和单方改变水的现状。地域限制是否及于具体改水行为未明时，保留未定。
- 第 57 条适用于单位之间、个人之间及单位与个人之间。各方应协商，不愿协商或协商不成时可申请调解，也可直接民诉。县级以上地方政府或其授权部门调解不成，另有起诉依据。授权待核时，即使可直接起诉，后一依据仍可能未定。解决前当事人不得单方改变现状。
- 第 58 条赋予处理纠纷的县级以上政府或其授权部门临时处置权。判断具体相对人是否须服从，还要核对措施是否已采取及其是否属于有关各方或当事人。

八段投影将抽取动作关联到十一项结果。第 56、58 条的权限记录未独立列出义务人，第 57 条的调解失败条件未列机关资格，须另对原句复核。

### 二、《中华人民共和国防沙治沙法》模块与关键边界（24 条）

| 模块 | 覆盖条款 | 核心规则与关键边界 | 代表定理 |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Ecology.DesertificationControl.GovernanceAndPlanning` | 第 1–9、11–14、18–19 条 | 立法目的与第 2 条四项输出全称等式及肯定/否定/未定对照（第 2 款广义标记属外部输入，不反推纯气候情形之法理涵摄）；七项工作原则；第 4 条按国务院（第 1 款计划义务）、沙化区县级以上地方政府（计划、措施与第 3 款人大报告三项义务）、沙化区乡级地方政府（不负计划与报告义务，但负第 2 款采取有效措施义务，措施取 0/?/1 时首项依次为 0/?/1）及层级未明四类主体之双分量全称等式；土地使用人防沙与治沙双层义务；表彰与重奖两档；第 11 条三级规划编制审批与修改锁双分量全称等式；第 12 条应划封禁保护区触发与全国/省级规划专属权限双分量全称等式；第 14 条双线监测报告全称等式；第 18 条任意实际载畜量与上限（含严格小于上限）全称等式与区间定理；流域水资源规划兼顾植被保护用水 | `art2_p1_applicability_eq`, `art2_p3_statutory_narrowing_eq`, `art2_p4_planned_land_scope_eq`, `art4_government_duties_eq`, `art11_planning_and_modification_eq`, `art12_closed_protection_zone_eq`, `art14_local_monitoring_eq`, `art18_carrying_capacity_eq`, `art18_carrying_capacity_range_spec`, `art19_water_vegetation_iff` |
| `CnLaw.Semantics.Ecology.DesertificationControl.MeasuresAndLiability` | 第 23、30–33、36、45–47 条 | 四类植被恢复开放措施；已沙化土地八类沿线周边区域单位治理责任制全称等式；农村集体集中治理自愿前提与补偿全称等式；财政项目预算与七类项目子项目；第 33 条第 3 款投资防沙治沙两阶段税收优惠不对称全称等式（投资阶段强制免征各种税收 vs 取得一定收益后可免征或减征有关税收；**投资者**阶段未明时两项均未定，非投资主体阶段未明仍返回双否）；六大科研优惠领域；第 45 条监督管理人员非罪渎职字面空白全称等式与候选解释分歧（外部处分候选以具体人员身份及外部处分法条依据由外部核定为前提）；第 46 条六部有关法律闭合枚举与 2026-08-15《环境保护法》废止切换全称等式；第 47 条原施行日留存全称等式 | `art23_restoration_iff`, `art30_unit_responsibility_eq`, `art31_collective_centralized_treatment_eq`, `art33_tax_preference_eq`, `art45_oversight_liability_eq`, `art45_non_criminal_gap_and_candidate_disagreement`, `art46_cited_statute_in_force_eq`, `art47_effective_date_boundary_eq` |

### 三、显性证明的规范张力、待复核分歧与跨法线索

全部候选解释（`art32AgencySuccessionCandidate`、`art34OutletAgencyCandidate`、`art48ExemptionCandidate`、`art65P2FineCandidate`、`art70LateFeeCandidate`、`art70FineBaseCandidate`、`art45Candidate`）均按解释内核绑定适用域、依据、实际分量并保持 `.unverified` 状态，仅以纯内核严格证成前提与分歧条件，不预判定为立法缺陷，交由法学复核定性：

1. **《水法》第 65 条第 2 款与第 3 款的「并处」作用域分歧与轻重倒挂**：第 2 款适用于未经同意擅自修建所列工程设施且《防洪法》未作规定的情形。逾期不补办手续或补办未获批准的，责令限期拆除，逾期不拆除的，强行拆除。条文在此后规定并处一万元以上十万元以下罚款。第 3 款对虽经同意但未按要求修建前款所列工程设施的行为直接规定同一幅度的罚款。按链式字面读法，未经同意但按期补办并获准或补办未准后按期拆除者均不触发第 2 款罚款，反轻于获同意但施工偏差者（`art65_fine_assessment_eq`、`art65_p2_vs_p3_penalty_inversion_under_chained_reading`、`art65_p2_candidates_disagree`）。
2. **《水法》第 70 条按日千分之二无封顶滞纳金与《行政强制法》第 45 条第 2 款冲突及部分滞纳计罚悬崖**：
   - **已证算术域与前提限定**：对任意正滞纳额 `m > 0` 与任意滞纳天数 `d`，`art70_general_late_fee_crossing` 证明 `2md ≤ 1000m ↔ d ≤ 500`、`2md = 1000m ↔ d = 500`、`1000m < 2md ↔ d ≥ 501`，并对任意 `d ≥ 501` 与精确整分字面滞纳金 `1000p = 2md`（含 `m = 500, d = 502, p = 502`）证成字面校验与封顶校验分歧（`m = 1, d = 501` 字面值 1.002 分无整分解，模型不引入舍入）。须注意《行政强制法》第 45 条第 1 款先有行政决定及逾期不履行前提、第 2 款上限对应金钱给付义务，而本条滞纳金基数为滞纳部分；上述算术比较以假定二者基数相等为前提，不据此断言现实存在违法收费；且水资源费改税试点已自 2024 年 12 月 1 日全面实施，旧水资源费与水资源税须分开适用。
   - **部分滞纳罚款区间条件**：对任意 `0 < m ≤ T`，`art70_fine_base_interval_and_candidates_spec` 证明按滞纳部分计罚区间 `[m, 5m]` 与按应缴全额计罚区间 `[T, 5T]` 不相交当且仅当 `T > 5m`，且当 `T = 5m` 时两区间恰在端点 `5m = T` 相接（具体债务上限与部分补缴计罚基数留待法学复核）。
3. **《水法》第 69 条第（一）项与吊销许可证作用域错配及第 48 条与第 7 条但书衔接**：
   - 第 69 条「未经批准擅自取水」本身并不在逻辑上推出主体未持有任何其他取水许可证，故模型以 `holdsExistingPermit` 为独立事实输入；在给定无证（`holdsExistingPermit = .negated`）前提下，即便情节严重亦无可执行吊销标的（`art69_withdrawal_sanction_eq`、`art69_unapproved_serious_revocation_mismatch`）。
   - 第 48 条第 1 款未重述第 7 条农村集体水塘水库但书，且须结合《取水许可和水资源费征收管理条例》第 4 条第（一）项理解；`art48_withdrawal_permit_eq` 与 `art48_art7_exemption_divergence` 的分歧见证建立在外部认定农村集体河道拦蓄水库属直接江河取水之假设上（该归类待法学复核），若属普通独立塘库且三类直接自然水源均否，两读法一致返回免证合规而不分歧。
4. **《水法》第 32、34 条机构改革旧称沿用与第 81 条第 2 款、《防沙治沙法》第 46 条跨法废止切换**：
   - 第 32、34 条仍称「环境保护行政主管部门」，模型已建立对应 `Interpretation.Candidate` 证成名称承继开关导致的分歧（`art32_agency_name_candidates_disagree`、`art34_outlet_rules_eq`）；因 2018 年国务院机构改革方案同时整合了水功能区划与入河排污口设置管理职责，名称承继开关本身不独自证明现行部委职权配置。
   - 《水法》第 81 条第 2 款援引《水污染防治法》、《防沙治沙法》第 46 条援引《环境保护法》，二法均自 2026-08-15 起依《生态环境法典》第 1242 条废止（`art81_referrals_eq`、`art46_cited_statute_in_force_eq`）；模型仅核查 2026-08-15 这一次废止切换，不据此确定任意历史日期的有效性或新法典具体承接结果。
5. **非罪字面沉默对照**：《水法》第 73 条与《防沙治沙法》第 45 条均仅规定「构成犯罪的，依法追究刑事责任」。其中《水法》第 73 条模型仅刻画本条字面沉默（`art73_embezzlement_eq`、`art73_non_criminal_literal_silence`），**不主张内置第二种候选解释**，亦不推论外法免责；《防沙治沙法》第 45 条另在给定外部处分法条依据与具体人员身份前提下提供双候选分歧对照（`art45_oversight_liability_eq`、`art45_non_criminal_gap_and_candidate_disagreement`），相关外部处分适用留待法学复核。

### 四、适用边界与既有专题衔接

- 《水法》第 53、67、71 条沿用既有模块 `CnLaw.Semantics.Ecology.Water.Facilities`、`CnLaw.Semantics.Administrative.FixedFines.Ecology` 与 `WaterOutlet`。
- 《防沙治沙法》第 10、15–17、20–22、24–29、34–35、37–44 条沿用既有模块 `CnLaw.Semantics.Ecology.Desertification.{Treatment,Project,Remedies}`（其中第 37、43、44 条私营主体非罪责任衔接已由 `Desertification.Remedies` 证成）。
- 配套行政法规（如《取水许可和水资源费征收管理条例》《河道采砂管理条例》）、水资源费改税试点税法规范及 2026 年修订后文本差异不在本专题现行骨架版别范围内，留待配套专题另行建模。

### 五、按条文补列的登记定理

下表补列前两节概览中未列出的登记定理。各表的定理短名均以表头所示命名空间为准。

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.GeneralAndGovernance.*`） |
| --- | --- | --- |
| 《水法》第 1 条 | 水资源管理的立法目的 | `art1_purpose_iff` |
| 《水法》第 3 条 | 国家所有与农村集体使用权 | `art3_ownership_and_collective_use_iff` |
| 《水法》第 4 条 | 水资源统筹与协调 | `art4_coordination_iff` |
| 《水法》第 5 条 | 水利基础设施建设与计划 | `art5_infrastructure_duty_iff` |
| 《水法》第 6 条 | 合法用水权益与保护义务 | `art6_rights_and_duty_iff` |
| 《水法》第 8 条 | 节水措施与技术推广 | `art8_water_saving_iff` |
| 《水法》第 9 条 | 植被保护与水源涵养 | `art9_ecological_protection_iff` |
| 《水法》第 10 条 | 水利科技研究与推广 | `art10_science_support_iff` |
| 《水法》第 11 条 | 水事工作奖励条件 | `art11_reward_iff` |
| 《水法》第 12 条 | 流域管理与行政区域管理权限 | `art12_competence_spec` |
| 《水法》第 13 条 | 有关部门的职责分工 | `art13_division_iff` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.Planning.*`） |
| --- | --- | --- |
| 《水法》第 14 条 | 流域与区域规划分类 | `art14_classification_spec` |
| 《水法》第 15 条 | 综合规划的协调要求 | `art15_comprehensive_must_coordinate` |
| 《水法》第 15 条 | 区域专业规划的双重服从关系 | `art15_regional_specialized_double_subordination` |
| 《水法》第 16 条 | 水资源调查评价与成果公布 | `art16_survey_and_disclosure_iff` |
| 《水法》第 17 条 | 规划审批路径 | `art17_approval_routes_spec` |
| 《水法》第 18 条 | 修改已批准的规划须遵循规划编制程序并经原批准机关批准 | `art18_modification_lock_iff` |
| 《水法》第 19 条 | 重要江河湖泊工程的流域机构同意书 | `art19_important_river_requires_basin_consent` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.Development.*`） |
| --- | --- | --- |
| 《水法》第 20 条 | 水资源开发利用的利益协调 | `art20_development_iff` |
| 《水法》第 22 条 | 跨流域调水条件 | `art22_transfer_iff` |
| 《水法》第 23 条 | 缺水地区的规模与产业布局 | `art23_layout_iff` |
| 《水法》第 24 条 | 鼓励开发利用的水源 | `art24_encouraged_iff` |
| 《水法》第 26 条 | 水电站建设的生态保护与多用途兼顾 | `art26_hydropower_iff` |
| 《水法》第 27 条 | 获准补救后的施工蓄水安排 | `art27_dam_requires_arrangement_even_with_approved_remedy` |
| 《水法》第 27 条 | 原不通航的河流或人工水道建闸坝后可以通航时，闸坝建设单位须同时修建过船设施或预留其位置 | `art27_navigable_after_dam_iff` |
| 《水法》第 28 条 | 引水、蓄水或排水损害 | `art28_violation_iff` |
| 《水法》第 29 条 | 水工程移民安置 | `art29_resettlement_iff` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.Protection.*`） |
| --- | --- | --- |
| 《水法》第 32 条 | 发现重点污染物排放总量超过控制指标或水质未达水域使用功能要求时，县级以上地方水行政主管部门和流域管理机构须及时报告有关政府采取治理措施，并通报环保行政主管部门 | `art32_monitoring_alert_iff` |
| 《水法》第 33 条 | 饮用水水源保护区划定 | `art33_zone_duty_iff` |
| 《水法》第 34 条 | 排污口禁设与审批 | `art34_outlet_rules_spec` |
| 《水法》第 35 条 | 工程建设占用农业灌溉水源或灌排工程设施，或者对原有灌溉用水、供水水源产生不利影响时，建设单位须补救。补偿另以造成损失为条件 | `art35_remedy_and_compensation_iff` |
| 《水法》第 36 条 | 地下水超采与开采限制 | `art36_groundwater_spec` |
| 《水法》第 37 条 | 妨碍行洪的禁止行为 | `art37_floodway_bans_iff` |
| 《水法》第 38 条 | 工程损坏补偿中的违法工程例外 | `art38_illegal_facility_carveout` |
| 《水法》第 39 条 | 河道采砂许可 | `art39_sand_mining_iff` |
| 《水法》第 40 条 | 围湖造地与围垦河道的区别 | `art40_lake_vs_riverbed_asymmetry` |
| 《水法》第 41 条 | 侵占或毁坏水工程 | `art41_violation_iff` |
| 《水法》第 42 条 | 水工程安全保障与除险 | `art42_safety_iff` |
| 《水法》第 43 条 | 保护范围内的危害行为 | `art43_protection_violation_iff` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.AllocationAndConservation.*`） |
| --- | --- | --- |
| 《水法》第 44 条 | 地方供求规划的上位规划依据 | `art44_local_plan_requires_superior_plan` |
| 《水法》第 45 条 | 边界河流建设项目批准 | `art45_boundary_project_iff` |
| 《水法》第 46 条 | 年度水量分配与调度 | `art46_dispatch_iff` |
| 《水法》第 47 条 | 年度用水总量控制边界 | `art47_total_control_edges` |
| 《水法》第 49 条 | 超定额累进加价起点 | `art49_surcharge_edges` |
| 《水法》第 50 条 | 农业节水与防渗 | `art50_agricultural_saving_iff` |
| 《水法》第 51 条 | 淘汰名录内的生产经营性使用 | `art51_phaseout_violation_iff` |
| 《水法》第 52 条 | 城市政府的节水义务 | `art52_urban_saving_iff` |
| 《水法》第 54 条 | 城乡饮用水条件改善 | `art54_improvement_iff` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision.*`） |
| --- | --- | --- |
| 《水法》第 56 条 | 跨区纠纷未决期间违反禁令的条件 | `art56_freeze_violation_iff` |
| 《水法》第 57 条 | 未经调解直接提起民事诉讼 | `art57_direct_suit_without_mediation` |
| 《水法》第 58 条 | 服从临时处置措施的义务 | `art58_obedience_duty_iff` |
| 《水法》第 59 条 | 发现违法行为后的查处职责 | `art59_supervision_iff` |
| 《水法》第 60 条 | 监督检查措施授权条件 | `art60_power_authorized_iff` |
| 《水法》第 61 条 | 拒绝或阻碍依法检查 | `art61_cooperation_violation_iff` |
| 《水法》第 63 条 | 监督失职或违法时责令限期改正 | `art63_correction_order_iff` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.WaterLaw.LiabilityAndSupplementary.*`） |
| --- | --- | --- |
| 《水法》第 64 条 | 刑事责任与行政处分的区分 | `art64_criminal_vs_disciplinary_iff` |
| 《水法》第 65 条 | 第二款并处罚款的两种解释 | `art65_p2_candidates_disagree` |
| 《水法》第 66 条 | 罚款区间端点 | `art66_fine_boundaries` |
| 《水法》第 68 条 | 淘汰工艺、设备和产品的罚款条件 | `art68_fine_iff` |
| 《水法》第 69 条 | 无证取水情节严重时的吊销对象问题 | `art69_unapproved_serious_revocation_mismatch` |
| 《水法》第 70 条 | 第500日和第501日的滞纳金与本金比较 | `art70_day500_parity_and_day501_exceeds_principal` |
| 《水法》第 70 条 | 部分欠缴时两种罚款区间不相交的算例 | `art70_partial_payment_fine_base_disjoint` |
| 《水法》第 72 条 | 行政罚款区间端点 | `art72_admin_fine_boundaries` |
| 《水法》第 73 条 | 未构成犯罪时本条的字面空白 | `art73_non_criminal_literal_silence` |
| 《水法》第 74 条 | 纠纷中暴力等行为的责任分流 | `art74_violence_iff` |
| 《水法》第 75 条 | 排除非跨行政区域纠纷 | `art75_non_interregional_excluded` |
| 《水法》第 76 条 | 损害公共利益或他人合法权益的民事责任 | `art76_civil_liability_iff` |
| 《水法》第 77 条 | 河道采砂许可处罚的授权规定 | `art77_delegation_iff` |
| 《水法》第 78 条 | 条约优先与声明保留 | `art78_treaty_reservation_spec` |
| 《水法》第 79 条 | 水工程的定义范围 | `art79_water_project_iff` |
| 《水法》第 80 条 | 海水事项的法律转致 | `art80_seawater_referral_eq` |
| 《水法》第 81 条 | 援引水污染防治法的时间边界 | `art81_water_pollution_repeal_boundary` |
| 《水法》第 82 条 | 保留的施行日期与修正日期 | `art82_retained_effective_date_split` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.DesertificationControl.GovernanceAndPlanning.*`） |
| --- | --- | --- |
| 《防沙治沙法》第 1 条 | 防沙治沙立法目的 | `art1_purpose_iff` |
| 《防沙治沙法》第 2 条 | 一般沙化与法定土地沙化的区分 | `art2_general_vs_statutory_desertification_separation` |
| 《防沙治沙法》第 3 条 | 七项原则的共同满足条件 | `art3_all_principles_iff` |
| 《防沙治沙法》第 4 条 | 沙化地区县级以上地方政府报告义务 | `art4_county_report_duty_iff` |
| 《防沙治沙法》第 5 条 | 防沙治沙部门协调与分工 | `art5_coordination_iff` |
| 《防沙治沙法》第 6 条 | 土地使用人的预防与治理义务 | `art6_land_user_duties_iff` |
| 《防沙治沙法》第 7 条 | 科研、推广与国际合作支持 | `art7_support_iff` |
| 《防沙治沙法》第 8 条 | 表彰奖励与重奖条件 | `art8_tiered_rewards_iff` |
| 《防沙治沙法》第 9 条 | 防沙治沙宣传教育 | `art9_education_iff` |
| 《防沙治沙法》第 11 条 | 规划修改审批限制 | `art11_modification_lock_iff` |
| 《防沙治沙法》第 12 条 | 市县规划不得划定封禁保护区 | `art12_municipal_county_cannot_set_closed_zone` |
| 《防沙治沙法》第 13 条 | 防沙治沙规划与土地利用规划衔接 | `art13_alignment_iff` |
| 《防沙治沙法》第 14 条 | 监测结果的双线报告 | `art14_dual_reporting_iff` |
| 《防沙治沙法》第 18 条 | 草原载畜量上限 | `art18_carrying_capacity_edges` |

| 条文 | 核对事项 | 定理（`CnLaw.Semantics.Ecology.DesertificationControl.MeasuresAndLiability.*`） |
| --- | --- | --- |
| 《防沙治沙法》第 30 条 | 单位治理责任的沙化土地前提 | `art30_requires_desertified_land` |
| 《防沙治沙法》第 31 条 | 农村集体集中治理的自愿条件 | `art31_voluntary_prerequisite` |
| 《防沙治沙法》第 32 条 | 财政预算与项目安排 | `art32_budget_iff` |
| 《防沙治沙法》第 33 条 | 投资阶段免征各种税收，取得一定收益后可免征或减征有关税收 | `art33_mandatory_vs_discretionary_tax_split` |
| 《防沙治沙法》第 36 条 | 科研与技术激励 | `art36_research_incentive_iff` |
| 《防沙治沙法》第 46 条 | 援引环境保护法的时间边界 | `art46_environmental_law_repeal_boundary` |
| 《防沙治沙法》第 47 条 | 保留的施行日期与修正日期 | `art47_retained_effective_date_split` |
