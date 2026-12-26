## 《军事设施保护法》区域划定、审批层级、征求意见期限、罚则对照与损失赔偿（第 11、15、18–19、23–24、28、34、36、38、40、55–57、66–67、69–70、72 条）

`CnLaw/Semantics/Administrative/MilitaryFacilities/ProtectionAndApprovals.lean` 基于全国人大官方公布文本《中华人民共和国军事设施保护法》（`cn_04_016`，2021 年 6 月 10 日第十三届全国人民代表大会常务委员会第二十九次会议修订，中华人民共和国主席令第八十七号公布，2021 年 8 月 1 日起施行；[中国人大网官方全文](http://www.npc.gov.cn/npc/c2/c30834/202106/t20210610_311891.html)，与仓库固定镜像 `lexifina/china-law@8cfb75cf` 逐字一致，38 条公开定理，零 `sorry`、零自定义公理），对其施行日期与附则适用范围、禁区/管理区及外围安全控制范围划定权限、陆地/水域禁止活动与军事机关审批及管理单位事前同意、规划建设项目 30 日/90 日征求意见期限与审批门控、设施拆除/迁建/改建/改作民用及军民合用分级审批、作战工程保护与第七章罚则对照进行纯 Lean 4 建模与验证；同时在 `data/semantic_coverage/military-facilities.json` 补登记既有模块 `CnLaw/Findings/NationalAudit/Administrative.lean`（来源 PR #1716）关于第 34 条与第 57 条边防海防管控设施搭建民用设施缺口的公开定理 `militaryFacilities_art34_art57_build_facility_gap`。

模块 `CnLaw.Semantics.Administrative.MilitaryFacilities.ProtectionAndApprovals`，命名空间 `CnLaw.Semantics.Administrative.MilitaryFacilities`。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 72 条仅用于判断施行起点，两项定理均不计入语义覆盖登记。只有合法公历日期且不早于 2021 年 8 月 1 日时才返回 `true`。 | `effectiveDate`, `inForceOn` | `art72_in_force_iff`, `art72_effective_cliff_concrete` |
| 第 69、70 条：武警部队所属军事设施“适用本法”与国防科技工业重要武器装备设施“参照本法有关规定执行”分流 | `SpecialFacilitySubject`, `ApplicationMode`, `applicationModeOf` | `art69_art70_application_mode_split` |
| 第 11、15、19 条：普通禁区和管理区分别建模，两种读法均排除管理区外围授权。临时区域核对联合划定主体、双方各自备案和涉海事前征询，公告另核，以及第 11/19 条关于特别重要陆地/水域军事禁区外围安全控制范围划定主体的文义真空与体系解释分歧（审计线索 `aec6dcd7991b`） | `ZoneDelineationKind`, `DelineationAuthority`, `zoneDelineationAuthorized`, `art15TemporaryZoneValid`, `art19SecurityControlLiteralAuthorized`, `art19SecurityControlSystematicAuthorized` | `art11_art15_delineation_authority_iff`, `art15_maritime_consultation_required`, `art11_art19_specially_important_literal_gap`, `art11_art19_literal_vs_systematic_divergence`, `art15_temporary_filing_status`, `art19_perimeter_authorities_exact` |
| 第 18、23、24 条分别核对审批级别与事前同意。陆地禁区非军建设及地下开发须战区级以上批准，陆地管理区这两项和水域管理区非军建设须军级以上批准。水域禁区非军建设、养殖、捕捞无审批例外。水域管理区禁止养殖，捕捞影响舰船行动时判否，无影响判是，影响未核则待核。划为军事管理区的军民合用港口地方管理水域新建非军事设施，须事先征得军事设施管理单位同意。上级批文不能替代，事后才同意判否，缺证待核。 | `MilitaryApprovalRank`, `ProtectedAreaKind`, `ZoneActivityKind`, `zoneActivityPermitted` | `art18p2_water_restricted_no_approval_exception`, `art18_vs_art23_land_approval_hierarchy`, `art23p2_water_admin_fishing_iff`, `art23p2_aquaculture_strictly_prohibited`, `art24p1_dual_use_port_lower_threshold`, `art18_restricted_construction_status`, `art23_admin_construction_status`, `art23_fishing_status_exact`, `art24_prior_consent_exact`、`zone_activity_permitted_status` |
| 第 36 条第 2、3 款：原方案与审批中变更分别判断是否可能影响保护。原方案无需征求时，变更仍可触发再次征求。任一阶段已知应征而未征优先判否，否则必要事实未明则未决。答复通常为 30 日，需请示上级或勘察、测量、测试时可适当延长，通常不超过 90 日。模型只核对名义期限，具体延长是否适当另核。仅在有延长事由且超过 90 日时，按外部认定的例外理由是否支持实际答复日判定成立、否定或未决（30/31、90/91 日） | `art36ReplyDeadlineDays`, `art36ReplyTimely`, `art36ApprovalGateStatus` | `art36p3_reply_timely_iff`, `art36p3_deadline_monotone`, `art36p2_change_without_reconsult_negated`, `art36p2_approval_gate_iff`, `CnLaw.Semantics.Administrative.MilitaryFacilities.art36_cliffs_concrete`, `art36p2_change_after_initial_exemption`, `art36p3_beyond_usual_limit`, `art36_reply_status_exact`, `art36_consultation_status_exact` |
| 第 38 条第 1 款、第 40 条：拆除/迁建/改作民用报国务院和中央军委（或授权机关）批准 vs 改建由有关军事机关批准；军用机场/港口军民合用报国务院和中央军委批准 vs 军用码头由省级政府/国务院有关部门会同战区级军事机关批准 | `FacilityDispositionAction`, `Art38ApprovalTier`, `art38RequiredApproval`, `DualUseFacilityKind`, `Art40ApprovalTier`, `art40RequiredApproval` | `art38_reconstruct_lower_than_demolish_relocate_convert`, `art40_airport_port_vs_dock_split` |
| 第 28 条第 1、3 款与第 55、56 条分别核验禁止与罚则。采石、采矿、爆破一律停止并没收，修筑建筑物、构筑物、道路及农田水利有影响时警告并限期改正。危害性采伐被禁，第 55 条未列。私开、破坏伪装、阻断通道均被禁且第 56 条列罚。摄录勘测和储物种养须作战工程管理单位师级以上的上级主管军事机关批准，未经批准时第 56 条只列后者。 | `CombatZoneActivity`, `Art55SanctionTier`, `art28p1Prohibits`, `art55SanctionLiteral`, `CombatWorksDirectAct`, `art28p3Prohibits`, `art56PenalizesLiteral` | `art28p1_art55_strict_acts_always_confiscated`, `art28p1_art55_tree_felling_sanction_gap`, `art28p3_strict_acts_no_approval_exception`, `art28p3_art56_survey_record_sanction_gap`, `art28p1_conditional_prohibitions`, `art55_conditional_sanctions`, `art28p3_approval_scope`, `art56_direct_sanctions` |
| 第 34、57 条（补登记既有证明，来源 PR #1716）：第 34 条禁止在边防、海防管控设施上搭建、设置民用设施，第 57 条罚则仅列拆除、移动 | `BorderFacilityAct`, `militaryArt34Prohibits`, `militaryArt57SanctionsLiteral`（见 `CnLaw/Findings/NationalAudit/Administrative.lean`） | CnLaw.Findings.NationalAudit.Administrative.militaryFacilities_art34_art57_build_facility_gap |

**建模边界、配套核查与待法学复核事项**：
- **配套行政法规核查**：截至 2026 年 12 月，国务院、中央军委配套行政法规《中华人民共和国军事设施保护法实施办法》（2001 年 1 月 12 日国务院、中央军委令第 298 号公布施行，司法部行政法规库 `https://xzfg.moj.gov.cn/front/law/detail?LawID=555`）尚未随 2021 年母法全面修订；本模块严格锚定 2021 年修订母法文本。
- **三处文义缺口/分歧待法学复核定性**：
  1. 第 11 条与第 19 条（审计线索 `aec6dcd7991b`）：特别重要的陆地、水域军事禁区外围安全控制范围划定主体在严格文义下形成衔接真空，在体系/举轻以明重读法下归国务院和中央军委一并划定（倾向认定为解释空白）；
  2. 第 28 条第 1 款与第 55 条：危害作战工程安全的“采伐林木”未在第 55 条明列。本项不判断主管部门的其他执法依据，是否可由《森林法》或本法第 60 条第（五）项、第 66 条第 2 款兜底待复核；
  3. 第 28 条第 3 款与第 56 条：未经作战工程管理单位师级以上的上级主管军事机关批准对未划入两区的作战工程进行摄录勘测未列入第 56 条（且第 60 条第（四）项明文仅列军事禁区、军事管理区），是否通过第 60 条第（五）项或第 63 条第（四）项衔接待复核。
- **外部事实与裁量边界**：涉海事职权、项目是否可能影响保护、是否影响军用舰船行动及审批文件真实性采用 `FactStatus` 三值逻辑，缺证保持 `.undetermined`；“特别重要”“通常不得超过九十日”的例外事由及“情节严重”属外部裁量输入。

### 处理机关尚未确定，能否判断赔偿责任（第 66、67 条）

依据[国防部公布的《中华人民共和国军事设施保护法》](https://www.mod.gov.cn/gfbw/fgwx/flfg/4887217.html)，2021 年 6 月 10 日修订，第 72 条规定自 2021 年 8 月 1 日起施行。

模块 `CnLaw.Semantics.Administrative.MilitaryFacilities.HandlingAndCompensation`，命名空间 `CnLaw.Semantics.Administrative.MilitaryFacilities.HandlingAndCompensation`。

某行为违反本法并已造成危害，现有证据足以认定该行为造成设施损失，海警职权尚待查明。按剩余分工理解，`resolve.expected` 依次输出海警处理待核、有关主管部门处理待核、赔偿责任基础成立（`art66_art67_pending_power`）。如果只有危害而确定无损失，第 66 条仍可适用，第 67 条的赔偿要件不成立。

| 条款与抽取记录 | 原文投影及求值 | 核验边界 | 证明定理 |
| --- | --- | --- | --- |
| 第 66 条第 1 款 i_108 | `coastProjection` → `.coast` | 违反本法，破坏或危害至少一项成立，且属海警机构职权范围。 | `art66_coast_iff` |
| 第 66 条第 2 款 i_109 | `departmentProjection` → `.department` | 同一违法破坏或危害门槛，另核“其他”。 | `art66_department_iff`, `art66_allocation`, `art66_exclusion_iff` |
| 第 66 条两款 | `resolve.expected` | 比较“其他”的两种读法，核对独立认定下两项处理依据重叠的条件。 | `art66_other_divergence_iff`, `art66_independent_overlap` |
| 第 67 条第 1 款 i_110 | `compensationProjection` → `.compensation` | 违法、损失及归因均成立才肯定。任一被否定即排除本条依据，其余待核。 | `art67_liability_iff` |
| 第 66、67 条 | `resolve.expected` | 按剩余分工理解，两款处理依据待核时，已查明的违法致损仍可满足赔偿要件。 | `art66_art67_pending_power` |

`.residual` 按上下款分工将“其他”理解为海警职权以外。`.assessed` 接受对“其他”的独立判断，证据不足传入 `.undetermined`。共同门槛成立时，独立判断与职权取反不一致，两个输出才会有别（`art66_other_divergence_iff`）。双重肯定提示复核（`art66_independent_overlap`），无法据此认定并行管辖。模型不确定具体主管部门、处理措施、赔偿金额或救济程序。

复现时运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_016 --articles 66 67`，对照 `corpus/national/cn_04_016/source.json` 下的分条文本。在完成依赖构建的仓库运行 `lake env lean CnLaw/Semantics/Administrative/MilitaryFacilities/HandlingAndCompensation.lean` 可复验定理与正反例。逐款投影均精确比对抽取的主体、条件与行为，按整款还原词序。第 67 条抽取主体是对条件的概括。抽取标签 `.penalty` 仅用于核对记录，不能据此将赔偿认定为行政处罚。
