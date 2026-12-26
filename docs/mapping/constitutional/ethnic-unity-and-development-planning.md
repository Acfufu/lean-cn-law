## 《民族团结进步促进法》与《国家发展规划法》全法补齐实质语义建模

以下七个模块共用一份定理登记表，模块全名也是各自的 Lean 命名空间。连同下列关联专题，两部法律的全部条号均有登记。

1. **《中华人民共和国民族团结进步促进法》**（全国目录 `cn_02_055`，2026 年 3 月 12 日通过，自 2026 年 7 月 1 日起施行，全法 65 条）：既有分片已覆盖 16 条（[社区服务与教育保障](ethnic-unity-community-services.md)第 22–26、50 条；[法律责任与救济](ethnic-unity-liability.md)第 31、54、57–64 条）。下列 4 个模块覆盖其余全部 **49 条**（含直接基于 `Editions.commencement` 证明第 65 条施行时间边界），全法覆盖达 **65/65 条**：
   - [总则模块 `GeneralPrinciples.lean`](../../../CnLaw/Semantics/Constitutional/EthnicUnity/GeneralPrinciples.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.EthnicUnity.GeneralPrinciples`（第 1–10 条）；
   - [共有精神家园模块 `SpiritualHome.lean`](../../../CnLaw/Semantics/Constitutional/EthnicUnity/SpiritualHome.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.EthnicUnity.SpiritualHome`（第 11–21 条）；
   - [交往交流交融与共同繁荣模块 `ExchangeAndProsperity.lean`](../../../CnLaw/Semantics/Constitutional/EthnicUnity/ExchangeAndProsperity.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.EthnicUnity.ExchangeAndProsperity`（第 27–30、32–40 条）；
   - [保障监督与施行边界模块 `GovernanceAndSafeguards.lean`](../../../CnLaw/Semantics/Constitutional/EthnicUnity/GovernanceAndSafeguards.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.EthnicUnity.GovernanceAndSafeguards`（第 41–49、51–53、55–56、65 条）。
2. **《中华人民共和国国家发展规划法》**（全国目录 `cn_02_056`，2026 年 3 月 12 日通过并公布施行，全法 38 条）：既有分片（[公布后的调整](development-planning.md)）已覆盖第 20–21 条共 2 条。下列 3 个模块覆盖其余全部 **36 条**，全法覆盖达 **38/38 条**：
   - [总则与编制模块 `GeneralAndFormulation.lean`](../../../CnLaw/Semantics/Constitutional/DevelopmentPlanning/GeneralAndFormulation.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.DevelopmentPlanning.GeneralAndFormulation`（第 1–15 条）；
   - [审查批准与实施模块 `ReviewAndImplementation.lean`](../../../CnLaw/Semantics/Constitutional/DevelopmentPlanning/ReviewAndImplementation.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.DevelopmentPlanning.ReviewAndImplementation`（第 16–19、22–28 条）；
   - [监督与附则模块 `SupervisionAndSupplementary.lean`](../../../CnLaw/Semantics/Constitutional/DevelopmentPlanning/SupervisionAndSupplementary.lean)，模块与命名空间 `CnLaw.Semantics.Constitutional.DevelopmentPlanning.SupervisionAndSupplementary`（第 29–38 条）。

[登记分片 `ethnic-unity-and-development-planning.json`](../../../data/semantic_coverage/ethnic-unity-and-development-planning.json) 列出两部法律的公开定理。《国家发展规划法》第16至19条、第22至28条的引文对应仓库固定语料 `lexifina/china-law@8cfb75cf`。

> **覆盖边界与证明说明**：条号登记齐全（`65/65`、`38/38`）不等同于对每款每句全部政策性或裁量性要件均作独立拆分判定。全部事实前提由调用方按外部事实核定并采用 `FactStatus` 三值逻辑（`.established` / `.negated` / `.undetermined`）；本专题对全部三态输出分量均已证成成立与否定双向充要条件或全值等式，从而由三态穷尽性锁定 `.undetermined` 状态不被错误改写。各条文未单独拆分的次级款项或概括性表述均已在对应模块的 `scopeNote` 与 `externalFacts` 中明示边界。

### 一、《中华人民共和国民族团结进步促进法》补齐映射（49 条）

| 条文范围 | 核心规范结构与法定边界 | Lean 公开定理 |
|---|---|---|
| 第 1–4 条 | 宪法依据与四项立法目的；党的全面领导与四项政治道路要素；“四个与共”共同体理念（缺任一项即否定）；“五位一体”统筹格局与五项建设目标。 | `art1_alignment_iff`、`art2_compliance_iff`、`art3_concepts_iff`、`art3_omitting_one_concept_negates`、`art4_building_iff` |
| 第 5–6 条 | 第 5 条区分第 1 款公民法律平等主体边界与第 2 款对任何民族歧视/压迫的普遍绝对禁令（不以受害人公民身份为前提）；第 6 条刻画增进共同性与尊重包容差异性合取平衡义务，以及破坏民族团结与制造民族分裂的析取禁令。 | `art5_p1_citizen_equality_iff`、`art5_prohibition_iff`、`art5_discrimination_violates_regardless_of_citizenship`、`art6_balance_and_prohibition_iff` |
| 第 7–10 条 | 五大文明协调发展；民族区域自治制度与维护国家统一、民族团结；依法治理四支柱与“三个意识”；第 10 条区分第 1 款公民维护国家统一与主权安全发展利益义务与第 2 款不以公民身份为前提的反外部势力干涉和敌对行为条款。 | `art7_civilizations_iff`、`art8_mandate_iff`、`art9_rule_of_law_iff`、`art10_citizen_duty_iff`、`art10_non_citizen_external_act_triggers_p2` |
| 第 11–14 条 | 社会主义核心价值观与“五个认同”；“五史”教育、“五观”引导及公民维护国旗国歌国徽等尊严；三类文化传承转化及各级人民政府对六类具名文化资源（含开放兜底）的发掘、保护、合理利用三项累计职责；公民不得侮辱、贬损、亵渎中华民族形象与历史的三项析取禁令。 | `art11_five_identities_iff`、`art12_education_iff`、`art13_p1p2_culture_iff`、`art13_p3_duties_iff`、`art14_p3_violation_iff` |
| 第 15 条 | 全五款双轨规则：普遍禁止妨碍学习使用国家通用语言文字（第 1 款）、学校基本教育教学用语用字（第 2 款）、国家机关依法需用少数民族语言文字发布文书时的双版本同步提供强制义务（第 3 款，缺国家通用语言文字版本即否定）、四类组织在公共场合同时使用时的位置顺序突出义务（第 4 款）及尊重保障少数民族语言文字学习使用、规范化标准化信息化建设与古籍四项工作（第 5 款）。 | `art15_p1_obstruct_iff`、`art15_p2_school_language_iff`、`art15_p3_bilingual_document_iff`、`art15_p3_missing_common_version_negates`、`art15_p4_public_bilingual_iff`、`art15_p5_minority_language_iff` |
| 第 16–21 条 | 学校四类教育体系融合与国家统编教材使用；史料/话语/理论三大自主体系与人才学术交流；三大教育体系纳入与三类教育资源利用；新闻媒体、出版单位、网络服务提供者宣传义务；未成年人父母或其他监护人“四个热爱”正向引导与不得灌输不利观念的双轨义务；港澳同胞、台湾同胞、海外侨胞三款分群机制。 | `art16_school_compliance_iff`、`art17_research_iff`、`art18_education_systems_iff`、`art19_media_duty_iff`、`art20_guardian_duty_iff`、`art20_instilling_detrimental_negates_compliance`、`art21_group_dispatch_iff` |
| 第 27–30 条 | 青少年跨区域交流支持；志愿者与志愿服务组织鼓励支持；文艺作品、八类公共文化服务单位与文体交流活动支持；第 30 条第 2 款限定县级以上人民政府民族工作部门会同文化和旅游、文物等部门规范展陈讲解内容。 | `art27_youth_exchange_iff`、`art28_volunteer_support_iff`、`art29_cultural_exchange_iff`、`art30_p2_exhibition_norm_iff` |
| 第 32–34 条 | 民族地区高质量发展五维度；第 33 条对县级以上人民政府及其有关部门制定经济社会发展规划政策设定“三个有利于”合取审查标准（乡级政府保持未决）；区域协调、边疆/资源能源/粮食/生态四大安全使命与双循环和“一带一路”融入。 | `art32_high_quality_dev_iff`、`art33_three_conducive_iff`、`art33_below_county_undetermined`、`art34_regional_security_iff` |
| 第 35–40 条 | 国务院有关部门和县级以上地方人民政府五大基础设施互联互通、六类特色优势产业、就业教育医疗公共服务、三类空间布局与生态保护；第 39 条边境地区兴边富民与沿边开放双重主体地域要件（非边境县级政府不落入本条）；第 40 条第 2 款禁止任何组织和个人以民族身份、风俗习惯、宗教信仰等为由干涉婚姻自由。 | `art35_infrastructure_iff`、`art36_specialty_industry_iff`、`art37_public_service_iff`、`art38_spatial_ecology_iff`、`art39_border_development_iff`、`art39_non_border_county_gov_not_in_scope`、`art40_marriage_interference_iff` |
| 第 41–49 条 | 六位一体工作格局及中央与地方统战/民族工作部门分级职责；国家机关本单位内破坏行为及时制止义务；第 43 条各级人大（不以地方层级已单列为前提，均直接返回履职状态）与县级以上人大常委会层级边界；十类群团组织；第 45 条第 2 款社会组织三类规范载体析取融入义务；宗教团体/院校/场所义务；第 47 条基层人民政府指导支持与居委会/村委会“推动”融入公约行为及群众引导职责（另记公约采纳结果，不以居民/村民会议未采纳误判推动失职）；军队国防结合任务；干部培养选拔使用管理四环节与人才基层流动。 | `art41_p2_tier_duties_iff`、`art42_in_unit_stop_iff`、`art43_township_congress_vs_standing_committee`、`art43_body_tier_iff`、`art44_mass_org_duty_iff`、`art45_p2_social_org_iff`、`art46_religious_body_iff`、`art47_grassroots_iff`、`art48_military_tasks_iff`、`art49_cadre_talent_iff` |
| 第 51–53、55 条 | 共建共治共享社会治理机制；重大风险隐患“排查—识别—评估—预警—处置”五环节全链条；禁止以民族身份、风俗习惯、宗教信仰等为由故意引发或激化矛盾并扰乱公共秩序；示范创建与突出贡献表彰奖励。 | `art51_social_governance_iff`、`art52_risk_prevention_iff`、`art53_conflict_provocation_iff`、`art55_award_eligibility_iff` |
| 第 56、65 条 | 第 56 条基于 `TimePeriod.Ymd` 并列建模“每年 9 月的第四周”的公历七日分周口径（9 月 22–28 日）与自然周一至周日计周口径两项 `.unverified` 候选解释，对任意公历日期（有效 9 月内外及非法日期）证齐双口径完整三值返回、在 `2026-09-21` 构成非空 `DisagreeOn` 且非法日期失败关闭；第 65 条直接复用 `Editions.commencement` 与 `Editions.ethnicUnityFamily.textAt` 证成 `2026-07-01` 全称施行时间边界。 | `art56_calendar_readings_disagree`、`art56_invalid_date_fail_closed`、`art56_full_three_valued_iff`、`art65_commencement_temporal_boundary` |

### 二、《中华人民共和国国家发展规划法》补齐映射（36 条）

| 条文范围 | 核心规范结构与法定边界 | Lean 公开定理 |
|---|---|---|
| 第 1–6 条 | 宪法依据与四项立法目的；第 2 条适用范围与五年规划纲要法定定义（远景目标为按需包含项）；六项指导思想治理要素；第 4 条政府五项职能依据与“国家发展规划为统领、国土空间规划为基础、专项/区域规划为支撑”唯一层级定位；第 5 条分开输出第 1 款制定实施共通五项原则与第 2 款制定专属三性、增强指导和约束功能及“四化”水平；实施保障四大机制。 | `art1_purpose_iff`、`art2_scope_five_year_outline_iff`、`art3_guidance_iff`、`art4_plan_hierarchy_unique_lead`、`art5_principles_iff`、`art6_mechanisms_iff` |
| 第 7–15 条 | 国务院组织编制与主管部门会同具体编制双层权责；第 8 条五项法定必备主要内容（缺第（五）项规划实施保障即否定）；三大规律与五对编制方法原则；前期研究前置义务与四维重大问题；四项硬约束因素、政府中长期支出管理与多方案比选；公众参与三类主体公开征集；第 13 条专家咨询论证报告与专家维护国家利益和社会公共利益、客观严谨履职及国家秘密/工作秘密依法保密义务；第 14 条编制手段创新（`innovatesFormulationMeans`）、综合运用现代信息技术（`usesModernIT`）与四类辅助支持机构（含开放兜底）至少一类参与合取核验（存在量词为本模型采用的机构支持口径，不要求各类机构全部必备）；第 15 条草案报请党中央、国务院审议及强制附送论证报告要件。 | `art7_formulation_authority_iff`、`art8_required_contents_iff`、`art8_missing_safeguards_negates`、`art9_laws_and_methods_iff`、`art10_preliminary_research_iff`、`art11_constraints_and_options_iff`、`art12_public_participation_iff`、`art13_expert_secrecy_iff`、`art14_modern_means_iff`、`art14_innovation_and_support_boundary_witness`、`art15_draft_submission_iff`、`art15_missing_arg_report_negates` |
| 第 16–19 条 | 国务院提请全国人大审查批准及强制附送上一规划期总结评估报告；常委会组织提请前专题调查研究；第 18 条会前汇报、财经委初步审查与强制邀请全国人大代表参加（未邀请代表即否定）；第 19 条会议期间三阶段有序审查批准流程（对任意未匹配事件序列按记录完整性分别精确判否或待，绕过主席团审议通过印发直接表决即否定）。 | `art16_npc_submission_iff`、`art17_pre_submission_research_iff`、`art18_preliminary_review_iff`、`art18_without_deputies_negates`、`art19_without_presidium_approval_negates` |
| 第 22–28 条 | 国务院组织实施、实施意见报批与地方部门具体安排三级链条；年度计划与五年规划指标分解衔接、经全国人大批准执行与报告；第 24 条按规划类别区分三类国家级下位规划依据编制与按规定适时调整分支（须调未调为否、须调待证为待、无须调整不受影响），并核验目录清单备案共享与七方面协调一致；十类宏观政策协同发力与取向一致性；地方部门政策方向与重大生产力布局、四类公共政策服从服务；中央财政资金优先投向“三重大”与严格遵守预算法律法规双重合取约束；动态监测评估机制。 | `art22_implementation_chain_iff`、`art23_annual_plan_iff`、`art24_plan_alignment_iff`、`art25_macro_policy_synergy_iff`、`art26_policy_subordination_iff`、`art27_central_fiscal_budget_iff`、`art28_dynamic_monitoring_iff` |
| 第 29–35 条 | 全国人大及其常委会与财经委等两级监督；第 30 条中期评估全四款闭环（审议前财经委联合调研报告、国务院书面处理报告、三项材料向代表通报并向社会公布，缺审议前调研报告即否定）；规划期结束前总结评估并与下期草案一并提交全国人大；主管部门会同承办两类评估；监察机关和审计机关各自职责范围内依法监督；规划实施情况作为履职重要参考；第 35 条国家工作人员规划工作四类违法行为追责边界（非国家工作人员不直接落入本条）。 | `art29_npc_supervision_iff`、`art30_midterm_evaluation_iff`、`art30_missing_pre_research_negates`、`art31_summary_evaluation_iff`、`art32_eval_execution_iff`、`art33_oversight_mandate_iff`、`art34_performance_reference_iff`、`art35_liability_iff`、`art35_non_state_functionary_excluded` |
| 第 36–38 条 | 第 36 条三级地方规划层级边界：省级须向国务院主管部门报送草案衔接并在本级人大批准后报送备案，县级以上地方（含省级与市县级）均须与上级衔接、坚持因地制宜突出地方特色并参照本法程序执行（市县级不触发直报中央备案），乡级不在“县级以上地方”范围；第 37 条“一国两制”下支持港澳特区主动对接国家发展规划；第 38 条“本法自公布之日起施行”精确 `TimePeriod.Ymd` 日期边界（以 2026-03-12 公布日为例，公布前一日未施行、当日施行、缺失公布日或非法日期返回未决）。 | `art36_tier_boundaries`、`art37_sar_alignment_iff`、`art38_commencement_boundary`、`art38_enacted_2026_03_12_boundaries` |

### 待法学复核事项（机器初筛与口径分歧，交人工法学复核定性）

- **《民族团结进步促进法》第 56 条“每年 9 月的第四周”公历计周口径与年度安排证据（`art56_calendar_readings_disagree`、`art56_full_three_valued_iff`）**：条文仅规定月份和周次，未明示周首日或跨年首周归属规则。据国家民委及新华社公开报道，2026 年首届全国民族团结进步宣传周实际日程为 **2026 年 9 月 21 日至 27 日**（与自然周一计周算法在 2026 年吻合，与固定 9 月 22–28 日七日分段相反）。年度安排属于外部事实，不能将两项候选算法视为当年同等可用的日程；同时单一年度实践不足以反推跨年通则（例如 2028 年 9 月 1 日为周五，含 9 月 1 日的周一算法与含当月首个周四算法结论不同）。模型保留两项 `.unverified` 候选供人工法学复核（`needs-legal-review`），不据此认定为已证解释空白或立法瑕疵。
- **《国家发展规划法》第 13 条专家违反保密义务与第 35 条追责主体限定的外部法源衔接（`art13_expert_secrecy_iff`、`art35_non_state_functionary_excluded`）**：第 13 条第 2 款对参与咨询论证的专家课以国家秘密、工作秘密等依法保密义务，而第 35 条限定本法内追责主体为“国家工作人员在国家发展规划工作中”。非国家工作人员违反保密义务时，第 35 条输出否定不代表免责，须按涉密类型及主体身份另行依据外部法源核查（如泄露国家秘密适用《保守国家秘密法》第 5、57、62 条及情节严重时的《刑法》第 398 条；仅泄露工作秘密适用《保守国家秘密法》第 64 条及公职人员情形下的《公职人员政务处分法》第 2、39 条；另订有效咨询保密合同的可依《民法典》第 577 条审违约责任，但法定义务本身不以订约为前提）。现行公开材料既不支持将第 35 条主体限定等同于免责漏洞，亦尚不足以确认立法者有意留白，保留为待人工法学复核问题（`needs-legal-review`）。
- **《国家发展规划法》第 36 条内地省级备案与第 37 条港澳主动对接的宪法制度区分（`art36_tier_boundaries`、`art37_sar_alignment_iff`）**：模型严格保留省级“草案报送衔接 + 批准后报送备案”与港澳特区“一国两制下支持主动对接”的规范区分，不向特别行政区外推行政隶属备案义务。

### 国家发展规划草案在提请前和开会前各要完成哪些程序？

[《中华人民共和国国家发展规划法》第16—18条](https://qspfw.moe.gov.cn/html/sublaws/20260313/23924.html)依主席令第七十二号及本法第38条于2026年3月12日公布施行。以同一份已提请草案为对象，`draftAudit` 分别使用提请和开会两个时点。序位相等表示已确认同时，均不满足“前”。不以同日推定同时。

| 条款 | 核验内容 | 定理 |
| --- | --- | --- |
| 第16条第1、2款 | 党中央、国务院审议后由国务院依法提请全国人大审查和批准。提交时附送的总结评估报告须属紧邻上期，且与草案同批。连续期号可取任意整数，另批补送与隔期报告不能拼成一次正确附送。其他相关材料另核。 | `prior_attachment_iff` |
| 第17条 | 全国人大常委会组织的编制专题调研须在提请前开展。有关专门委员会、常委会工作机构各自须有同时满足提请前与适时性的记录。适时性待核的早期记录与确认适时的晚期记录不能合并。 | `research_before_iff` |
| 第18条第1、2款 | 国务院国家发展规划主管部门就编制基本情况、初步方案等向财经委和有关专门委员会汇报，财经委初审，意见送主管部门。沿用会前完成口径，以三项中最晚的序位与开会序位比较。意见送交是否也须会前完成，留待法学复核。财经委须邀请全国人大代表参加本次初审，另场邀请不能替代，实际出席不作门槛。 | `invitation_iff` |
| 第16—18条 | 全部所查要件成立才通过，任一确定不满足即判否，其余待核。 | `draft_ready_iff`、`draft_failure_iff` |

检索未命中只有在相关记录核尽时才判否。审议或会前程序的完成序位不明时填 `none`。调研只录入已知序位的记录。某类机构还有可能符合条件但先后未明的调研时，将该类的 `researchChecked` 置为 `false`。已有符合条件的记录即可确认该项，任一要件确定缺失仍可判否。主体、事件归属、程序性质和“适时”须人工核实。模型不设两时点间的天数要求，不判定提请效力、补正或责任。

### 会议期间怎样审查，批准后怎样落实规划？

以下按[《国家发展规划法》第19条、第22—28条](https://qspfw.moe.gov.cn/html/sublaws/20260313/23924.html)公布施行版核对。逐款记录须属于同一事项，主体和适用范围由外部证据确认。序位仅表示已查明的先后，缺少时点保留待核，已确认未履行则将对应事实记否。

| 条款 | 核验内容与边界 | 定理 |
| --- | --- | --- |
| 第19条第1—3款 | 全国人大会议期间，各代表团、财经委及有关专门委员会审查。财经委根据代表团和有关专门委员会两方意见审查并向主席团提出报告。主席团审议通过报告后印发会议，并提请全体会议表决批准决议草案。`sessionAudit` 允许财经委两处审查重合，印发和提请各自须在通过之后。 | `session_audit_iff` |
| 第22条第1—3款 | 国务院组织实施。国务院国家发展规划主管部门会同国家有关部门拟订实施意见，按规定程序报经批准后实施。各地区、各部门依据规划及实施意见明确本地区、本领域具体安排和推进措施。批准与实施同序不能满足先后要求。 | `implementation_audit_iff` |
| 第23条第1—3款 | 国务院组织编制年度计划，主管部门会同国家有关部门具体编制。核对规划衔接、目标和任务贯彻、主要指标分解纳入年度体系、年度目标、年度间平衡及依据重大战略任务等合理确定重点。依法提请全国人大审查批准后执行。进入执行情况报告环节，国务院依法报告须覆盖全国人大和常委会。 | `annual_audit_iff` |
| 第24条第1—3款 | 国家统筹编制、加强衔接，健全落实机制，健全和规范目录清单、备案、衔接协调等制度并加强信息共享。核对主要目标、发展方向、总体布局、重大战略任务、重大政策举措、重大工程项目、风险防控等方面。三类国家级规划另核编制依据及按规定适时调整。调整触发待核时保留待核，另有确定缺项仍否。 | `coordination_audit_result` |
| 第25条 | 国家健全规划与宏观政策协调和工作协同机制，结合经济社会形势，围绕规划实施合理确定政策取向。按财政、货币、产业、科技、价格、就业、消费、投资、贸易、土地等领域核对促进协同及增强一致性的措施，不设经济效果门槛。 | `macro_audit_result` |
| 第26条第1、2款 | 分别输出两个条件命题。地区部门制定政策须符合产业发展和结构调整、区域发展和空间格局优化方向。重大生产力布局及自然资源、人口、生态环境、社会等公共政策制定须服从规划并服务实施。两款可同时适用。范围已排除时条件命题成立，不证明履行。范围待核且要求未满足时仍待核。 | `policy_audit_result` |
| 第27条第1、2款 | 分开核对地区部门合理配置公共资源、积极引导社会资源以支持规划所定三类重大事项，以及中央财政资金优先投向三类事项并在管理、使用两方面遵守预算法律法规。优先投向不能抵销违规使用。 | `resources_audit_result` |
| 第28条第1、2款 | 国务院加强动态监测与评估，主管部门会同国家有关部门承担具体工作。比对结果和反馈所用结果的标识，核实以该结果作为加强和改进实施的重要依据。标识不明待核，已确认错配则该对记录不成立。 | `monitoring_audit_result` |

第19条旧接口 `art19Model` 按列举顺序匹配日志，合并通过与印发。若通过后先提请再印发，新接口可通过，旧接口在仅有该顺序且日志穷尽时判否。条文未明示这两项的相互先后，两种口径的适用留待法学复核。这里仅核提请表决，不推定批准结果。第24—26条“等”保留开放范围，确认没有其他适用项时剩余项才可按无遗漏处理，范围未核尽则待核。第28条多条记录应逐对核验，单对错配不能排除其他匹配。
