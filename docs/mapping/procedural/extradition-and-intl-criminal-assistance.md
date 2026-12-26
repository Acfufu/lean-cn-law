## 《中华人民共和国引渡法》与《中华人民共和国国际刑事司法协助法》全法余部条文形式化映射

本专题补齐两部跨国刑事司法协作基础法律的全部未覆盖条文，与仓内既有专题共同实现两部法律逐条实质形式化覆盖：

- [《中华人民共和国引渡法》](https://www.fuxin.gov.cn/content/2020/401131.html)（全国目录 `cn_09_006`，2000-12-28 公布并施行，全法 55 条）：本次新建覆盖余下全部 **40 条**（第 1–6、10–24、27、30、32–35、37、39、41、44–47、49–51、53–55 条），与既有 `Extradition.RequestAssessment`、`Extradition.ExtraditionReview` 及 `Extradition.HandoverAndAuthorization`（15 条）合计 55/55 条。
- [《中华人民共和国国际刑事司法协助法》](https://qspfw.moe.gov.cn/html/sublaws/20181031/14504.html)（全国目录 `cn_09_010`，2018-10-26 通过并公布施行，全法 70 条）：本次新建覆盖余下全部 **58 条**（第 1–3、5–12、17–32、34–43、45–52、55、57–62、65–70 条），与既有 `InternationalCriminalAssistance.IncomingRequests`、`TransferDetention` 及 `StatutoryPeriods.Proceedings`（12 条）合计 70/70 条。

### 模块索引与核心规则边界

命名空间 `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance`。表中按模块区分同名定理。

#### 一、《中华人民共和国引渡法》（`cn_09_006`）

| 模块 | 覆盖条款 | 核心要件、边界与反例证明 | 主要公开定理 |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.ExtraditionGeneralAndFiling` | 第 1–6、10–15 条 | 立法宗旨与涉外适用范围；平等互惠与损害主权/安全/社会公共利益绝对禁限；外交部默认联系机关与条约特别规定优先；三类引渡强制措施（含三态完整刻画）与术语定义；向外交部申请、请求书四要件、分诉讼/执行双轨附送材料（已执行部分刑期须附证明）、正式签署盖章与译本；**第 14 条特定性原则三项例外与三十日离境宽限期双计日候选口径**（按相对整日差 `d = 核查日 - 事件日`，并列计入首日 `30 ≤ d` 与不含首日相对日序 `30 < d` 两项未核验候选，在 `d = 30` 处证出分歧）；无条约互惠承诺触发边界。 | `art1_all_aims_recognized`、`art3_principles_iff`、`art4_liaison_route_iff`、`art5_coercive_measures_iff`、`art5_coercive_measures_negated_iff`、`art5_coercive_measures_tristate_eq`、`art11_request_letter_iff`、`art12_partial_enforcement_requires_certificate`、`art14_specialty_30day_boundary`、`art15_reciprocity_iff`、`art2_scope_iff`、`art6_treaty_qualification_iff`、`art10_submitted_to_mfa_iff`、`art12_prosecution_materials_iff`、`art13_formal_authentication_iff`、`art14_assurances_iff` |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.ExtraditionReviewAndCustody` | 第 16–24、27、30、32–35、37 条 | 外交部形式审查与最高法指定高院审查、最高法复核；多国并发请求优先因素；**第 18 条三十日补正（可延十五日）逾期终止双计日候选口径与强制措施解除衔接空白**（期限起算按相对整日差并列计入首日 `30 ≤ d` / `45 ≤ d` 与不含首日相对日序 `30 < d` / `45 < d` 两项未核验候选，在未延 `d = 30` 与已延 `d = 45` 处分别证出分歧；解除衔接并列严格文义与体系解释两项未核验候选，证出分歧与补丁）；第 20 条三分支路由及正式请求后拘留无固定日上限边界；**第 21 条最高检一个公历月追诉意见通知（采用 `TimePeriod.computePeriodEnd` 精确计算平闰月末截断）**；高院三人合议庭、十日送副本与三十日意见期、财物移交裁定；**第 27 条法院三十日补正逾期后果分歧**；第 30 条紧急引渡拘留与双渠道通报；第 32/35 条引渡逮捕与监视居住分流及人道替代；第 34 条精确二十四小时讯问（`TimePeriod.addHours`）与律师帮助权；第 37 条撤回/放弃立即解除。 | `art16_review_stages_iff`、`art18_termination_boundaries`、`art18_termination_release_gap_and_divergence`、`art21_calendar_month_leap_and_clamp`、`art22_panel_iff`、`art24_ruling_and_property_iff`、`art27_permission_and_overdue_divergence`、`art32_exhaustive_partition`、`art34_24hour_exact_boundary`、`art35_humanitarian_override_iff`、`art37_immediate_release_iff`、`art17_concurrent_requests_iff`、`art18_unrequested_extension_conflict`、`art19_forwarding_iff`、`art20_routing_iff`、`art20_post_request_detention_no_fixed_day_cap`、`art23_deadlines_iff`、`art30_urgent_detention_iff`、`art33_executor_iff` |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.ExtraditionExecutionTransitAndOutbound` | 第 39、41、44–47、49–51、53–55 条 | 依法院裁定移交财物及死亡/逃脱时仍可移交；逃回中国重新引渡豁免重交第二节材料；**第 44 条引渡过境五项三态变量全称刻画**（基础范围否定时不误触发，基础范围成立时非航空、有着陆计划、发生计划外着陆任一成立即须请求，三项豁免条件同时满足方免请求，事实不齐保持未定）；外交部过境审批与公安部执行安排、临时羁押；第 47 条五条省级—中央—外交部一一对应报批链；第 49 条对外文书三层规则与基本原则底线；**第 50 条附条件承诺职权分置（外交部、最高检限制追诉、最高法量刑）及司法刚性约束**；公安接收与转交/共同接收；向请求国索赔路径、费用与 2000-12-28 施行日边界。 | `art39_property_handover_iff`、`art41_reextradition_iff`、`art44_transit_request_complete_iff`、`art44_transit_aviation_and_unscheduled_landing`、`art45_transit_duties_iff`、`art47_outbound_track_matching_iff`、`art49_outbound_docs_complete_iff`、`art50_assurance_authority_complete_iff`、`art51_reception_iff`、`art53_compensation_venue_iff`、`art55_effective_on_date_iff`、`art46_transit_execution_iff`、`art49_special_req_blocked_by_basic_principles`、`art50_disjoint_assurance_competence`、`art54_costs_iff`、`art55_effective_date_boundary` |

#### 二、《中华人民共和国国际刑事司法协助法》（`cn_09_010`）

| 模块 | 覆盖条款 | 核心要件、边界与反例证明 | 主要公开定理 |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.IntlAssistanceGeneralAndOutbound` | 第 1–3、5–12、17–19 条 | 立法宗旨与七类国际刑事司法协助事项；第 3 条不违基本原则前提下的条约/协商办理；第 5 条对外联系机关与无条约外交途径兜底；第 6 条主管机关体系（明确司法部仅在移管被判刑人案件中承担相应主管机关职责）；经费保障与费用承担；第 9–10 条向外请求三步报批链与中文+被请求国官方文字双语要求；**第 11 条附条件承诺四机关分置（新增被请求国明示认可时的对外联系机关路径）**；第 17 条执行保护、第 18 条证据严格用途限定、第 19 条涉及中国公民被追诉时同步通知外交部义务。 | `art2_scope_iff`、`art3_override_iff`、`art5_channel_iff`、`art6_moj_competence_restricted_to_transfer`、`art9_outbound_chain_iff`、`art10_requires_both_chinese_and_foreign_official_text`、`art11_liaison_needs_explicit_acceptance_and_judicial_split`、`art17_execution_iff`、`art18_purpose_limitation_iff`、`art19_mfa_notice_for_prc_citizen_iff`、`art1_aims_recognized`、`art7_funding_iff`、`art8_cost_mode_iff`、`art12_forwarding_iff` |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.IntlAssistanceServiceEvidenceAndWitnesses` | 第 20–32、34–38 条 | 五类司法文书送达与三项载明事项；第 22 条协助送达不代表承认外国文书效力、**出庭传票开庭前三个公历月精确边界**（`TimePeriod.Ymd.subMonthsClamped?` 证成 89–92 日变动跨度，不以 90 日近似）以及对中国公民讯问/被告人出庭传票不负协助义务（严格区分不负义务与禁止）；送达回执及无法送达例外；八类调查取证范围、九项按需载明事项、外方派员到场守法义务与证据归还保证；证人/鉴定人三种方式、六项按需事项、补助与第 36 条安全保障书面保证；第 37 条视频音频作证派员到场与违法及时制止；第 35/38 条移交在押人员协议、主管机关与本人双方同意及外国羁押折抵刑期（含未决在押人员范围边界候选）。 | `art20_outbound_service_iff`、`art22_three_calendar_months_and_citizen_exemption`、`art24_receipt_exception_iff`、`art25_investigation_iff`、`art26_needed_content_iff`、`art29_foreign_presence_iff`、`art35_inbound_detainee_iff`、`art36_requires_written_immunity_assurance`、`art37_video_halt_duty_iff`、`art38_dual_consent_credit_and_pretrial_divergence`、`art21_service_content_iff`、`art23_inbound_service_content_iff`、`art27_return_duty_iff`、`art28_inbound_investigation_iff`、`art30_return_assurance_iff`、`art31_outbound_witness_iff`、`art32_witness_content_iff`、`art34_allowance_iff` |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.IntlAssistancePropertyTransferAndSupplementary` | 第 39–43、45–52、55、57–62、65–70 条 | 查封扣押冻结双向请求、五项按需内容与金融机构信息强制载明、外方特殊要求由人民法院作司法决定、续请与解除冲突检测、五项累积批准条件；**第 45 条利害关系人异议双轨分流**（查控条件异议报主管机关解除 vs 案件处理异议转送请求国）与第 46 条不当查控索赔；没收返还六项按需内容、移交分享会同协商、六项累积批准要件与**第 52 条第（二）项变卖物/转移后财物除外但书**；**第 55 与 62 条移管被判刑人双向国籍资格边界及无国籍被判刑人范围外证明**；第 57–60 条移管内容、意愿核实、会同决定与双主体书面通知；**第 61 与 66 条原判国专属申诉管辖镜像对称**；第 65 条回国执行与第 67–70 条附则。 | `art39_special_req_court_decision_iff`、`art40_financial_institution_details_required`、`art41_followup_conflict_and_triggers`、`art43_five_conditions_iff`、`art45_two_track_objection_iff`、`art51_six_conditions_iff`、`art52_proceeds_exception_and_refusal_iff`、`art55_art62_nationality_symmetry_and_stateless_gap`、`art59_dual_written_notice_iff`、`art61_art66_exclusive_appeal_symmetry`、`art68_authentication_iff`、`art70_effective_date_boundary`、`art42_requires_prc_territory`、`art46_compensation_iff`、`art47_restitution_joint_or_separate_iff`、`art48_content_requires_fi_info`、`art49_sharing_iff`、`art50_delegates_to_art48`、`art57_transfer_content_iff`、`art58_verification_iff`、`art60_execution_iff`、`art62_prc_national_return_transfer_iff`、`art65_execution_iff`、`art66_foreign_judgment_appeal_exclusive_iff`、`art67_intl_org_iff`、`art69_treaty_def_iff` |
| `CnLaw.Semantics.Procedural.ExtraditionAndIntlCriminalAssistance.TransferNotice` | 第58、59条各第1款 | 外国请求派员核实意愿时，主管机关可以安排，仍须核实。外国提出移管请求或主管机关认为需要向外国提出请求，主管机关均须会同相关主管部门决定。同意外国移管请求后，对外联系机关须书面通知请求国和被判刑人。 | `verification_and_permission`、`delegation_only`、`decision_outstanding_iff`、`notice_cases`、`recipient_records`、`both_after_iff`、`approved_procedure_iff`、`state_only`、`same_position` |

#### 同意移管决定前的通知能否计入

[《中华人民共和国国际刑事司法协助法》第58、59条](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=91350)（2018-10-26 公布施行）各有两句。第58条的 `verificationProjection` 与 `delegationProjection` 分别对应主管机关核实义务和安排派员的权限。第59条的 `decisionProjection` 对应主管机关会同相关主管部门作出决定的义务，`recipientsProjection` 对应对外联系机关在同意决定后书面通知请求国和被判刑人的义务。

按同一事项核查。外国提出移管请求时，核查是否已会同决定同意与否。主管机关认为有必要向外国提出请求时，核查是否已会同决定提出与否。须作决定不等于须同意。通知按一次同意外国请求的决定核查。待办栏为否可能表示尚未触发，也可能表示已经履行。

例如，同意决定是第7个事件，请求国在第8个事件获书面通知，本人仅在第6个事件获书面通知，仍需通知本人。若第8个事件同时书面通知两方，则两方均满足。序号表示同一事项中可查明的先后，同序不满足“后”。同日先后不明时保留待核。模型按各方最后一次书面通知核查，未设通知期限，也不据此认定移管效力。

### 建模边界与待法学复核事项

1. **严格区分机器证明与法学定性**：本专题在《引渡法》第 14 条第（一）项三十日离境宽限期计日口径（`d = 30` 分歧）、第 18 条三十日/四十五日补正期计日口径（`d = 30`、`d = 45` 分歧）与终止案件后强制措施解除衔接、第 27 条法院三十日补正逾期后果、《国际刑事司法协助法》第 38 条第 2 款未决在押人员外国羁押折抵以及第 55/62 条无国籍被判刑人边界六处均保留未核验候选解释或显式边界定理，不判定法定计日或节假日顺延，亦不自行定性为立法瑕疵，留待法学复核结合配套实践与双边条约区分立法技术瑕疵、待补解释空白或立法有意留白。
2. **自然月与小时期限精确计算**：凡涉及“一个月”（《引渡法》第 21 条）、“三个月”（《国际刑事司法协助法》第 22 条第 2 款）及“二十四小时”（《引渡法》第 34 条第 1 款）均直接调用 `CnLaw.Kernel.TimePeriod`，杜绝固定天数近似。
3. **组织身份与术语相对性**：凡引及最高人民法院、最高人民检察院、国家监察委员会，均经 `OrganizationReferences` 关联宪法既有 `OrgId`；《引渡法》与《国际刑事司法协助法》各自专有的“引渡条约”“刑事司法协助条约”“对外联系机关”等术语分别限定于所属模块，避免跨法混同。
4. **未重复建模既有成果**：《引渡法》第 7–9、25–26、28–29、31、36、38、40、42–43、48、52 条与《国际刑事司法协助法》第 4、13–16、33、44、53–54、56、63–64 条保持原有模块不变。
5. **三态事实完整刻画**：原列六个模块中凡返回三态结果（成立 / 否定 / 待核）的规则出口，均已配齐肯定充要定理与独立推导的否定充要或完整三态等式定理（如 `art5_coercive_measures_negated_iff`、`art5_coercive_measures_tristate_eq` 及各模块文末 `*_negated_iff` / `*_tristate_iff` 定理），确保待核状态不会被静默误归为明确否定。

### 全部 98 条（含 3 条佐证跨条引用）引文可复现计数口径与仓内 `S006`/`S010` 逐条对照表

- **222 处引文可复现计数口径**：统计 `CnLaw/Semantics/Procedural/ExtraditionAndIntlCriminalAssistance/*.lean` 下列 6 个模块中的内联 `.inEdition` 引文字面量（含 `source`、`supporting` 及候选解释引用）：`ExtraditionExecutionTransitAndOutbound.lean` 19 + `ExtraditionGeneralAndFiling.lean` 27 + `ExtraditionReviewAndCustody.lean` 33 + `IntlAssistanceGeneralAndOutbound.lean` 25 + `IntlAssistancePropertyTransferAndSupplementary.lean` 68 + `IntlAssistanceServiceEvidenceAndWitnesses.lean` 50 = **222 处**（其中《引渡法》`cn_09_006` 79 处、《国际刑事司法协助法》`cn_09_010` 143 处）。
- **仓内 `S006`/`S010` 分层核验汇总**：对照仓内 `CnLawNational/N/Procedural/S006.lean`（`L15–L96`，82 项）与 `S010.lean`（`L15–L126`，112 项），全量程序比对结果为：**143 处**逐字完全一致（含《国际刑事司法协助法》原文标点）、**11 处**逐字子串或分项正文匹配骨架规范、**1 处**多规范衔接标点归一（`ExtraditionExecutionTransitAndOutbound.lean:154` 第 44 条第 2 款 ↔ `S006.lean:80`，零字差）、**3 处**包含骨架逐字核定句（第 14 条第 1 款第 1 项、第 50 条第 1 款及《国际刑事司法协助法》第 22 条第 1 款，骨架省前后句/第二句，完整句锚定固定镜像）、**64 处**独立分项或导语拆条引文（其中 14 处对应骨架 `cond` 列表、47 处分项与 3 处导语锚定固定官方镜像 `lexifina/china-law@8cfb75cfc5`，见 `corpus/catalog/mirror_8cfb75c.json`：`法律/引渡法` `sha256: 81376486e1eeeaa4...`、`法律/国际刑事司法协助法` `sha256: d744780b70c5cec6...`），合计 **222/222（0 错漏）**。

| 条号 | 模型引文行号 | 仓内 `S006`/`S010` 行号与核验分层 |
| --- | --- | --- |
| 《引渡法》第 1 条 | `ExtraditionGeneralAndFiling.lean`: `L54` | `S006.lean:15`（1 处：骨架逐字完全一致） |
| 《引渡法》第 2 条 | `ExtraditionGeneralAndFiling.lean`: `L86` | `S006.lean:16`（1 处：骨架逐字完全一致） |
| 《引渡法》第 3 条 | `ExtraditionGeneralAndFiling.lean`: `L114`/`L117` | `S006.lean:18`、`S006.lean:17`（2 处：骨架逐字完全一致） |
| 《引渡法》第 4 条 | `ExtraditionGeneralAndFiling.lean`: `L149`/`L152` | `S006.lean:19`、`S006.lean:20`（2 处：骨架逐字完全一致） |
| 《引渡法》第 5 条 | `ExtraditionGeneralAndFiling.lean`: `L196` | `S006.lean:21`（1 处：骨架逐字完全一致） |
| 《引渡法》第 6 条 | `ExtraditionGeneralAndFiling.lean`: `L232`/`L235`/`L238`/`L241`/`L264` | `S006.lean:22`（1×分项导语引文（骨架按项拆分，核自固定镜像）；4×分项正文逐字匹配骨架规范） |
| 《引渡法》第 10 条 | `ExtraditionGeneralAndFiling.lean`: `L285` | `S006.lean:27`（1 处：骨架逐字完全一致） |
| 《引渡法》第 11 条 | `ExtraditionGeneralAndFiling.lean`: `L306`/`L309`/`L311`/`L313`/`L315` | `S006.lean:28`（1×骨架逐字完全一致；4×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《引渡法》第 12 条 | `ExtraditionGeneralAndFiling.lean`: `L362`/`L391`/`L395`/`L397` | `S006.lean:29`、`S006.lean:30`（2×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）；2×骨架逐字完全一致） |
| 《引渡法》第 13 条 | `ExtraditionGeneralAndFiling.lean`: `L470` | `S006.lean:31`（1 处：骨架逐字完全一致） |
| 《引渡法》第 14 条 | `ExtraditionGeneralAndFiling.lean`: `L495`/`L537`/`L541` | `S006.lean:32`（1×含骨架核定句+分项/前后句（核自固定镜像）；1×分项导语引文（骨架按项拆分，核自固定镜像）；1×分项正文逐字匹配骨架规范） |
| 《引渡法》第 15 条 | `ExtraditionGeneralAndFiling.lean`: `L729` | `S006.lean:33`（1 处：骨架逐字完全一致） |
| 《引渡法》第 16 条 | `ExtraditionReviewAndCustody.lean`: `L64`/`L87` | `S006.lean:35`、`S006.lean:34`（1×骨架同款多规范逐字一致；1×骨架逐字完全一致） |
| 《引渡法》第 17 条 | `ExtraditionReviewAndCustody.lean`: `L125` | `S006.lean:36`（1 处：骨架逐字完全一致） |
| 《引渡法》第 18 条 | `ExtraditionReviewAndCustody.lean`: `L210`/`L213` | `S006.lean:38`、`S006.lean:37`（1×骨架同款多规范逐字一致；1×骨架逐字完全一致） |
| 《引渡法》第 19 条 | `ExtraditionReviewAndCustody.lean`: `L510` | `S006.lean:39`（1 处：骨架逐字完全一致） |
| 《引渡法》第 20 条 | `ExtraditionReviewAndCustody.lean`: `L548`/`L551`/`L554` | `S006.lean:40`、`S006.lean:41`、`S006.lean:42`（1×骨架逐字完全一致；2×骨架同款多规范逐字一致） |
| 《引渡法》第 21 条 | `ExtraditionReviewAndCustody.lean`: `L605` | `S006.lean:43`（1 处：骨架逐字完全一致） |
| 《引渡法》第 22 条 | `ExtraditionReviewAndCustody.lean`: `L695` | `S006.lean:44`（1 处：骨架逐字完全一致） |
| 《引渡法》第 23 条 | `ExtraditionReviewAndCustody.lean`: `L720` | `S006.lean:45`（1 处：骨架同款多规范逐字一致） |
| 《引渡法》第 24 条 | `ExtraditionReviewAndCustody.lean`: `L763`/`L766`/`L769`/`L800` | `S006.lean:46`、`S006.lean:47`（1×分项导语引文（骨架按项拆分，核自固定镜像）；2×分项正文逐字匹配骨架规范；1×骨架逐字完全一致） |
| 《引渡法》第 27 条 | `ExtraditionReviewAndCustody.lean`: `L906` | `S006.lean:51`（1 处：骨架逐字完全一致） |
| 《引渡法》第 28 条（佐证跨条引用） | `ExtraditionReviewAndCustody.lean`: `L455` | `S006.lean:53`（1 处：骨架逐字完全一致） |
| 《引渡法》第 29 条（佐证跨条引用） | `ExtraditionReviewAndCustody.lean`: `L458` | `S006.lean:56`（1 处：骨架同款多规范逐字一致） |
| 《引渡法》第 30 条 | `ExtraditionReviewAndCustody.lean`: `L941`/`L967`/`L971`/`L973`/`L975`/`L977` | `S006.lean:58`、`S006.lean:57`、`S006.lean:59`（4×骨架逐字子串；1×骨架逐字完全一致；1×骨架同款多规范逐字一致） |
| 《引渡法》第 31 条（佐证跨条引用） | `ExtraditionReviewAndCustody.lean`: `L461` | `S006.lean:61`（1 处：骨架逐字完全一致） |
| 《引渡法》第 32 条 | `ExtraditionReviewAndCustody.lean`: `L1026` | `S006.lean:63`（1 处：骨架同款多规范逐字一致） |
| 《引渡法》第 33 条 | `ExtraditionReviewAndCustody.lean`: `L1100` | `S006.lean:64`（1 处：骨架逐字完全一致） |
| 《引渡法》第 34 条 | `ExtraditionReviewAndCustody.lean`: `L1145`/`L1148` | `S006.lean:65`、`S006.lean:66`（1×骨架逐字完全一致；1×骨架同款多规范逐字一致） |
| 《引渡法》第 35 条 | `ExtraditionReviewAndCustody.lean`: `L1078` | `S006.lean:67`（1 处：骨架逐字完全一致） |
| 《引渡法》第 37 条 | `ExtraditionReviewAndCustody.lean`: `L464`/`L1210` | `S006.lean:69`（2 处：骨架逐字完全一致） |
| 《引渡法》第 39 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L78`/`L81` | `S006.lean:71`、`S006.lean:72`（2 处：骨架逐字完全一致） |
| 《引渡法》第 41 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L115` | `S006.lean:75`（1 处：骨架逐字完全一致） |
| 《引渡法》第 44 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L151`/`L154` | `S006.lean:79`、`S006.lean:80`（1×骨架逐字完全一致；1×多规范衔接标点归一（零字差）） |
| 《引渡法》第 45 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L252`/`L276`/`L279` | `S006.lean:81`、`S006.lean:82`、`S006.lean:83`（2×骨架逐字完全一致；1×骨架同款多规范逐字一致） |
| 《引渡法》第 46 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L304`/`L307` | `S006.lean:84`、`S006.lean:85`（2 处：骨架逐字完全一致） |
| 《引渡法》第 47 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L336` | `S006.lean:86`（1 处：骨架同款多规范逐字一致） |
| 《引渡法》第 49 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L405` | `S006.lean:88`（1 处：骨架逐字完全一致） |
| 《引渡法》第 50 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L454`/`L494` | `S006.lean:89`、`S006.lean:90`（1×含骨架核定句+主体/前后句（核自骨架结构化字段与固定镜像）；1×骨架逐字完全一致） |
| 《引渡法》第 51 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L591`/`L594` | `S006.lean:91`、`S006.lean:92`（1×骨架逐字完全一致；1×骨架同款多规范逐字一致） |
| 《引渡法》第 53 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L636` | `S006.lean:94`（1 处：骨架逐字完全一致） |
| 《引渡法》第 54 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L664` | `S006.lean:95`（1 处：骨架逐字完全一致） |
| 《引渡法》第 55 条 | `ExtraditionExecutionTransitAndOutbound.lean`: `L684` | `S006.lean:96`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 1 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L56` | `S010.lean:15`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 2 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L93` | `S010.lean:16`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 3 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L143`/`L146`/`L149` | `S010.lean:19`、`S010.lean:17`、`S010.lean:18`（3 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 5 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L178`/`L181`/`L184` | `S010.lean:23`、`S010.lean:24`、`S010.lean:25`（3 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 6 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L224`/`L227` | `S010.lean:26`、`S010.lean:27`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 7 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L281` | `S010.lean:28`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 8 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L298` | `S010.lean:29`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 9 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L336` | `S010.lean:30`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 10 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L365`/`L368` | `S010.lean:31`、`S010.lean:32`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 11 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L420`/`L447` | `S010.lean:33`、`S010.lean:34`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 12 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L544`/`L547` | `S010.lean:35`、`S010.lean:36`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 17 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L572`/`L575` | `S010.lean:46`、`S010.lean:47`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 18 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L603` | `S010.lean:48`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 19 条 | `IntlAssistanceGeneralAndOutbound.lean`: `L638`/`L641`/`L644` | `S010.lean:51`、`S010.lean:49`、`S010.lean:50`（1×骨架同款多规范逐字一致；2×骨架逐字完全一致） |
| 《国际刑事司法协助法》第 20 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L50` | `S010.lean:52`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 21 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L103` | `S010.lean:53`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 22 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L179`/`L188`/`L193` | `S010.lean:55`、`S010.lean:54`、`S010.lean:56`（1×骨架同款多规范逐字一致；1×骨架前半句逐字+续句载于骨架结构化字段及固定镜像；1×骨架逐字完全一致） |
| 《国际刑事司法协助法》第 23 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L138` | `S010.lean:57`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 24 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L281` | `S010.lean:58`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 25 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L323`/`L325`/`L326`/`L327`/`L328`/`L329`/`L330`/`L331`/`L332`/`L334` | `S010.lean:59`、`S010.lean:60`（2×骨架逐字完全一致；8×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 26 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L387`/`L389`/`L390`/`L391`/`L392`/`L393`/`L394`/`L395`/`L396`/`L397` | `S010.lean:61`（1×骨架逐字完全一致；9×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 27 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L451` | `S010.lean:62`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 28 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L472`/`L475` | `S010.lean:63`、`S010.lean:64`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 29 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L503` | `S010.lean:65`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 30 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L521` | `S010.lean:66`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 31 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L547` | `S010.lean:67`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 32 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L589`/`L591`/`L592`/`L593`/`L594`/`L595`/`L596` | `S010.lean:68`（1×骨架逐字完全一致；6×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 34 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L643` | `S010.lean:71`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 35 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L669`/`L672` | `S010.lean:72`、`S010.lean:73`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 36 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L716`/`L719`/`L722` | `S010.lean:76`、`S010.lean:74`、`S010.lean:75`（3 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 37 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L770`/`L773` | `S010.lean:78`、`S010.lean:77`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 38 条 | `IntlAssistanceServiceEvidenceAndWitnesses.lean`: `L872`/`L875` | `S010.lean:79`、`S010.lean:80`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 39 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L55`/`L58` | `S010.lean:81`、`S010.lean:82`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 40 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L114`/`L116`/`L117`/`L118`/`L119`/`L120` | `S010.lean:83`（1×骨架逐字完全一致；5×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 41 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L196`/`L199` | `S010.lean:84`、`S010.lean:85`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 42 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L223`/`L226` | `S010.lean:86`、`S010.lean:87`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 43 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L257`/`L259`/`L260`/`L261`/`L262`/`L263`/`L265` | `S010.lean:88`、`S010.lean:89`（2×骨架逐字完全一致；4×分项对应骨架 cond（全文核自固定镜像）；1×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 45 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L310` | `S010.lean:92`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 46 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L342` | `S010.lean:93`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 47 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L370`/`L373`/`L376` | `S010.lean:94`、`S010.lean:95`、`S010.lean:96`（3 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 48 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L433`/`L435`/`L436`/`L437`/`L438`/`L439`/`L440` | `S010.lean:97`（1×骨架逐字完全一致；6×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 49 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L516`/`L519` | `S010.lean:98`、`S010.lean:99`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 50 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L539`/`L542` | `S010.lean:100`、`S010.lean:101`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 51 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L567`/`L569`/`L570`/`L571`/`L572`/`L573`/`L574` | `S010.lean:102`（1×骨架逐字完全一致；6×分项对应骨架 cond（全文核自固定镜像）） |
| 《国际刑事司法协助法》第 52 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L620`/`L623`/`L626`/`L629`/`L632` | `S010.lean:103`（1×骨架逐字完全一致；4×分项对应骨架 cond（全文核自固定镜像）） |
| 《国际刑事司法协助法》第 55 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L692` | `S010.lean:106`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 57 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L749`/`L751`/`L752`/`L753`/`L754`/`L755`/`L756` | `S010.lean:109`（1×骨架逐字完全一致；6×分项独立引文（骨架以导语/概化字段存储，核自固定镜像）） |
| 《国际刑事司法协助法》第 58 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L804` | `S010.lean:110`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 59 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L827` | `S010.lean:111`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 60 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L863` | `S010.lean:112`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 61 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L883`/`L886` | `S010.lean:113`、`S010.lean:114`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 62 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L695` | `S010.lean:115`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 65 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L938` | `S010.lean:121`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 66 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L889`/`L914` | `S010.lean:122`（2 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 67 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L955` | `S010.lean:123`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 68 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L973` | `S010.lean:124`（1 处：骨架同款多规范逐字一致） |
| 《国际刑事司法协助法》第 69 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L1012` | `S010.lean:125`（1 处：骨架逐字完全一致） |
| 《国际刑事司法协助法》第 70 条 | `IntlAssistancePropertyTransferAndSupplementary.lean`: `L1035` | `S010.lean:126`（1 处：骨架逐字完全一致） |
