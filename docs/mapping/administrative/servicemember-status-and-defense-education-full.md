## 《军人地位和权益保障法》与《国防教育法》全法实质规则补全建模

本专题在行政法项下完整补齐两部国防与军人权益领域全国性法律的全部剩余未建模条款（共新增 87 条实质规则、106 条登记公开定理，零 `sorry`、零自定义公理），与主分支既有模块严格增量衔接，实现两部法律全部 113 条 100% 全法覆盖：

1. **[《中华人民共和国军人地位和权益保障法》](http://www.npc.gov.cn/npc/c2/c30834/202106/t20210610_311890.html)（`cn_04_075`）**：2021 年 6 月 10 日第十三届全国人民代表大会常务委员会第二十九次会议通过，中华人民共和国主席令第八十六号公布，自 2021 年 8 月 1 日起施行。本专题新增 3 个模块补齐第 1、3–31、33、35–37、39–41、43、45–47、49、51、54–56、58–59、63–65、70–71 条共 53 条（衔接主分支既有 18 条深度覆盖，全法 71/71 条完整覆盖）。
2. **[《中华人民共和国国防教育法》](http://www.npc.gov.cn/npc/c2/kgfb/202409/t20240913_439623.html)（`cn_04_038`）**：2024 年 9 月 13 日第十四届全国人民代表大会常务委员会第十一次会议修订通过，自 2024 年 9 月 21 日起施行。本专题新增 2 个模块补齐第 1–11、13–26、28–30、32–35、40、42 条共 34 条（衔接主分支既有 8 条深度覆盖，全法 42/42 条完整覆盖）。

专题覆盖登记分片：[`data/semantic_coverage/servicemember-status-and-defense-education-full.json`](../../../data/semantic_coverage/servicemember-status-and-defense-education-full.json)（共登记 106 条公开定理，覆盖 87 条新增条款；原有 153 处条文与全国人大常委会公报正本及仓库固定镜像 `lexifina/china-law@8cfb75cf` 逐字核对零实质异文）。

### 一、《军人地位和权益保障法》（`cn_04_075`，53 条新增）

#### 1. 总则与军人地位（第 1、3–20 条）

[源码](../../../CnLaw/Semantics/Administrative/ServicememberStatusFull/GeneralAndStatusDuties.lean) · 模块 `CnLaw.Semantics.Administrative.ServicememberStatusFull.GeneralAndStatusDuties`，命名空间 `CnLaw.Semantics.Administrative.ServicememberStatusFull.GeneralAndStatusDuties`。

| 法定条款 | 核心规则与关键边界 | 公开定理 |
|---|---|---|
| 第 1 条 | 依据宪法及四项立法目的（保障地位权益、激励履职、全社会尊崇职业、促进国防和军队现代化）校验举措一致性。 | `art1_purpose_alignment_iff` |
| 第 3 条 | 现役军人对国家主权、安全、发展利益与人民和平劳动四项核心利益肩负神圣职责与崇高使命。 | `art3_sacred_duty_iff` |
| 第 4 条 | 区分七类组织“依法保障军人地位和权益的责任”与全体公民“依法维护军人合法权益的义务”，两轨互斥；并刻画国家社会尊崇优待与相称保障。 | `art4_duties_iff` |
| 第 5 条 | 保障工作须齐备坚持党的领导、服务军队战斗力建设根本目的及三项工作原则共五重要件。 | `art5_principles_iff` |
| 第 6 条 | 中央分工部门、县级以上地方政府、军队团级以上单位政治工作部门（排除团级以下）、三级军地联系协调机构及乡镇街道基层组织五项职能严格分工。 | `art6_competence_iff` |
| 第 7 条 | 中央与地方财政须按事权和支出责任相适应原则将保障所需经费列入预算。 | `art7_budget_inclusion_iff` |
| 第 8 条 | 中央国家有关机关、县级以上地方政府及其有关部门、军队各级机关负双项评比与考核评价义务；乡镇级不触发本条直接义务。 | `art8_evaluation_duty_iff` |
| 第 9 条 | 社会力量依法通过捐赠、志愿服务等方式提供支持受国家鼓励；享受税收优惠须额外满足“符合规定条件”。 | `art9_social_support_iff` |
| 第 10 条 | 每年公历 8 月 1 日为建军节，各级政府和军队单位负组织庆祝纪念义务；无效公历日期保持 `.undetermined`。 | `art10_army_day_iff`、`art10_celebration_duty_iff` |
| 第 11 条 | 对保障工作中做出突出贡献且符合国家规定的单位和个人给予表彰奖励。 | `CnLaw.Semantics.Administrative.ServicememberStatusFull.GeneralAndStatusDuties.art11_commendation_iff` |
| 第 12–15 条 | 现役军人政治忠诚与听党指挥（第 12 条）、常态爱民与遇严重威胁触发积极救助（第 13 条）、实战戒备与战斗精神（第 14 条）、投身现代化建设与依法参加突发事件应急救援（第 15 条）。 | `art12_political_loyalty_iff`、`art13_people_protection_iff`、`art14_combat_readiness_iff`、`art15_modernization_and_rescue_iff` |
| 第 16–18 条 | 未被依法剥夺政治权利的现役军人享有四项政治权利（第 16 条）；官兵政治人格平等与知情、参与、建议、监督四项民主权利（第 17 条）；模范守法与严守军事法规军纪双重义务（第 18 条）。 | `art16_political_right_iff`、`art17_equality_and_democracy_iff`、`art18_compliance_iff` |
| 第 19–20 条 | 区分依法履职受法律保护及社会提供必要协助（第 19 条第 1、3 款）与因执行任务致合法权益受损由国家赔偿或补偿（第 19 条第 2 款）；履职特定权益与特定义务法定原则（第 20 条）。 | `art19_duty_protection_iff`、`art20_statutory_basis_iff` |

#### 2. 荣誉维护与待遇保障（第 21–31、33、35–37、39–41、43 条）

[源码](../../../CnLaw/Semantics/Administrative/ServicememberStatusFull/HonorAndTreatment.lean) · 模块 `CnLaw.Semantics.Administrative.ServicememberStatusFull.HonorAndTreatment`，命名空间 `CnLaw.Semantics.Administrative.ServicememberStatusFull.HonorAndTreatment`。

| 法定条款 | 核心规则与关键边界 | 公开定理 |
|---|---|---|
| 第 21–24 条 | 国家维护与激励军人荣誉（第 21 条）；军队三项主题教育与“四有/四铁”培育（第 22 条）；国家三类职业荣誉感培育措施（第 23 条）；全社会荣誉氛围与学校国防教育课程必修光荣历史与英模事迹（第 24 条）。 | `art21_honor_protection_iff`、`art22_military_honor_education_iff`、`art23_cultivation_measure_iff`、`art24_honor_education_iff` |
| 第 25–26 条 | 勋章、荣誉称号、记功、嘉奖、表彰、纪念章六种功勋荣誉表彰资格（第 25 条）；接受地方、社会组织或国际组织/外国/外军荣誉须经军队单位批准（第 26 条）。 | `art25_honor_award_iff`、`art26_external_honor_iff` |
| 第 27 条 | 第 1 款区分一般表彰礼遇与执行作战任务获表彰“高于平时”原则礼遇；第 2 款“获得功勋荣誉表彰和执行作战任务的军人”载入史志并列保留并列两类主体（析取）与累积双要件（合取）两项 `unverified` 候选解释，将 `art27p2ChronicleModel.expected` 两分量直接锁至两原始公式并与 `art27p2CandidatesModel.expected` 两个 `holds` 槽位逐一绑定等价，全称证出精确分歧域与 `DisagreeOn` 见证。 | `art27p1_treatment_iff`、`art27p2_both_readings_iff`、`art27p2_disagree_domain_iff`、`art27p2_union_vs_intersection_disagreeOn`、`art27p2_exports_direction_and_agreement` |
| 第 28–31 条 | 机关及各类媒体宣传义务（第 28 条）；牺牲军人礼遇、纪念设施与军人公墓安葬三重要件（第 29 条）；第 30 条第 1 款安葬悼念（未列病故军人）与第 2 款慰问邀请（含三类遗属）跨款分化；地方政府挂光荣牌与当地政府有关部门会同军事机关联合送喜报（第 31 条）。 | `art28_publicity_duty_iff`、`art29_memorial_and_cemetery_iff`、`art30_ceremonies_iff`、`art30_burial_vs_condolence_illness_differentiation`、`art31_plaque_and_good_news_iff` |
| 第 33、35–37 条 | 四类法定从优情形（作战、重大非战争行动、艰苦边远、特殊岗位）任一成立即触发从优（第 33 条）；公寓/安置住房与购房优惠双门槛（第 35 条）；免费医疗与地方就医费用军队保障门槛（第 36 条）；法定军人保险保障与商业专属保险非强制鼓励区分（第 37 条）。 | `art33_treatment_iff`、`art35_housing_iff`、`art36_medical_iff`、`art37_insurance_iff` |
| 第 39–41、43 条 | 受教育与专业文化培训支持（第 39 条）；女军人工作休假合理安排与生育健康特别保护（第 40 条）；军人婚姻特别保护与破坏禁止（第 41 条）；公民入伍保留户籍、符合规定条件享服现役地四领域公共权益及国务院中央军委联合制定办法（第 43 条）。 | `art39_education_training_iff`、`art40_female_protection_iff`、`art41_marriage_protection_iff`、`art43_hukou_iff` |

#### 3. 抚恤优待、法律责任与附则（第 45–47、49、51、54–56、58–59、63–65、70–71 条）

[源码](../../../CnLaw/Semantics/Administrative/ServicememberStatusFull/PreferentialCareAndLiability.lean) · 模块 `CnLaw.Semantics.Administrative.ServicememberStatusFull.PreferentialCareAndLiability`，命名空间 `CnLaw.Semantics.Administrative.ServicememberStatusFull.PreferentialCareAndLiability`。

| 法定条款 | 核心规则与关键边界 | 公开定理 |
|---|---|---|
| 第 45–47、49 条 | 四类对象优待抚恤与残疾生活保障分轨（第 45 条）；军人家属凭制发证件享优待及国务院军委部门联合制定办法（第 46 条）；公民普惠待遇与抚恤优待叠加非互斥（第 47 条）；因战/因公/因病致残评残抚恤及符合条件安置（第 49 条）。 | `art45_care_track_iff`、`art46_certificate_iff`、`art47_dual_entitlement_iff`、`art49_disability_iff` |
| 第 51、54–56 条 | 公立/军队医院强制医疗优待 vs 民营医院非强制鼓励及残疾军人特别保障（第 51 条）；配偶自主就业创业及个体经营优惠支持（第 54 条）；第 55 条六款七地义务教育入学、五类子女升学加分资助梯度与病故军人子女缺口分化及第 6 款“具备条件的民办学校”合取要件；光荣院/优抚医院“优先+优惠”与公办养老机构“同等条件优先安排”分化（第 56 条）。 | `art51_medical_preference_iff`、`art54_spouse_self_employment_iff`、`art55_education_iff`、`art55p6_unqualified_or_undetermined_private_school_counterexample`、`art55_child_tier_and_illness_differentiation`、`art56_care_iff` |
| 第 58–59 条 | 自然灾害、意外事故、重大疾病等致严重困难军人家庭救助慰问义务（第 58 条）；第 59 条第 1 款子女入学入托、老年人养老及“等方面”其他困难帮扶强制义务与第 2 款困难军人家庭社会力量援助非强制鼓励分款独立困难认定。 | `art58_relief_duty_iff`、`art59_assistance_iff`、`art59_hardship_boundary_counterexamples` |
| 第 63–65、70–71 条 | 国家机关和军队单位公职人员渎职责令改正与处分（第 63 条）；群团企事业社会组织不履行优待义务责令改正与适用处分边界（第 64 条）；侵害荣誉名誉及荣誉标识七类主管部门依职权处理与造成精神损害独立赔偿请求权（第 65 条）；省/自治区/直辖市制定具体办法授权（排除地市及以下，第 70 条）；2021-08-01 精确公历三态施行边界（第 71 条）。 | `art63_liability_iff`、`art64_liability_iff`、`art65_infringement_iff`、`art70_local_measures_iff`、`art71_in_force_tri_state_iff` |

#### 4. 军人家庭同时遇到多项困难，救助、慰问和必要帮扶如何分别核对（第58、59条）

[源码](../../../CnLaw/Semantics/Administrative/ServicememberStatusFull/FamilyHardship.lean) · 模块 `CnLaw.Semantics.Administrative.ServicememberStatusFull.FamilyHardship`，命名空间 `CnLaw.Semantics.Administrative.ServicememberStatusFull.FamilyHardship`。

[湖南省退役军人事务厅转载的法律](https://tyjrswt.hunan.gov.cn/tyjrswt/c100258/c100263/c102426/202106/t20210611_19482885.html)于2021年6月10日通过，依第71条自2021年8月1日起施行。

| 条款 | 判断边界 | 定理 |
|---|---|---|
| 第58条 | 逐项核实自然灾害、意外事故、重大疾病等事由是否导致基本生活严重困难。甲事件与严重困难无关、乙事件所致困难不严重，不能拼成肯定结论。其他事由已排除时，因果待核则保留待核。 | `emergency_iff`、`causation_boundary`、`separate_incidents` |
| 第59条第1款 | 逐人核对未成年子女入学入托、老年人养老困难，保留其他适格困难。不附加第58条的严重程度门槛。 | `help_iff`、`separate_people` |
| 第59条第2款 | 对所列组织或个人拟提供的援助服务独立核对困难军人家庭身份，仅输出国家鼓励和支持的范围。 | `encouragement_iff` |
| 第58、59条 | 对地方人民政府和军队单位应提供的救助、慰问、必要帮扶分别核对缺项。已救助仍可能欠缺慰问。社会援助受鼓励不自动消除缺项。 | `review_exact`、`concurrent_gaps` |

在原有汇总判断基础上，按同一家庭、同一时点逐项核查。已证养老困难且救助、慰问义务均已触发时，若已救助、明确未慰问、帮扶履行待核，三项缺口依次为否、是、待核。未列情形须另核，空记录不能单独排除。履行归属、军地分担、帮扶形式及金额、是否逾期违法留待个案判断。

### 二、《国防教育法》（`cn_04_038`，34 条新增）

#### 1. 总则与学校国防教育（第 1–11、13–19 条）

[源码](../../../CnLaw/Semantics/Administrative/NationalDefenseEducationFull/GeneralAndSchoolEducation.lean) · 模块 `CnLaw.Semantics.Administrative.NationalDefenseEducationFull.GeneralAndSchoolEducation`，命名空间 `CnLaw.Semantics.Administrative.NationalDefenseEducationFull.GeneralAndSchoolEducation`。

| 法定条款 | 核心规则与关键边界 | 公开定理 |
|---|---|---|
| 第 1–4 条 | 宪法、国防法、教育法三上位法依据与立法宗旨（第 1 条）；爱国主义核心、履行国防义务目的与六大内容维度（第 2 条）；四项指导思想原则（第 3 条）；党的领导与集中统一、分工负责、军地协同领导体制（第 4 条）。 | `art1_measure_aligned_iff`、`art2_program_qualifies_iff`、`art3_guidance_iff`、`art4_leadership_system_iff` |
| 第 5–11 条 | 中央与县级以上地方主管部门指导监督协调、相关部门职责开展与军事机关协同（排除乡镇级，第 5 条）；方针与三结合分类实施（第 6 条）；中国公民权利义务双重属性与七类组织开展义务（第 7 条）；七类专项主管部门与群团组织双轨分工（第 8 条）；解放军武警按中央军委规定开展（第 9 条）；有益于国防教育的社会活动鼓励（第 10 条）；突出贡献表彰奖励（第 11 条）。 | `art5_competence_iff`、`art6_implementation_iff`、`art7_rights_and_duties_iff`、`art8_duty_iff`、`art9_cmc_regulations_iff`、`art10_social_activity_iff`、`CnLaw.Semantics.Administrative.NationalDefenseEducationFull.GeneralAndSchoolEducation.art11_commendation_iff` |
| 第 13–19 条 | 教育部门定期考核与学校教学计划（第 13 条）；小学初中课程融入强制义务与少年军校/校外辅导员许可（第 14 条）；高中专门内容+军训与普通高校独立设课+学科建设分层（第 15 条）；学校国防教育与兵役宣传结合（第 16 条）；学生军训主体限定普通高校与高中阶段（排除小学初中，第 17 条）；全国三方与地方县级以上军训管理体制（第 18 条）；国务院教育行政部门与中央军委机关有关部门共同制定学生军事训练大纲（第 19 条）。 | `art13_duties_iff`、`art14_primary_junior_iff`、`art15_stage_duty_iff`、`art16_conscription_publicity_iff`、`art17_military_training_iff`、`art18_authority_iff`、`art19_syllabus_iff` |

#### 2. 社会国防教育、保障、法律责任与附则（第 20–26、28–30、32–35、40、42 条）

[源码](../../../CnLaw/Semantics/Administrative/NationalDefenseEducationFull/SocialGuaranteesAndLiability.lean) · 模块 `CnLaw.Semantics.Administrative.NationalDefenseEducationFull.SocialGuaranteesAndLiability`，命名空间 `CnLaw.Semantics.Administrative.NationalDefenseEducationFull.SocialGuaranteesAndLiability`。

| 法定条款 | 核心规则与关键边界 | 公开定理 |
|---|---|---|
| 第 20–24 条 | 国家机关、一般工作人员、涉国防工作人员与领导人员四层义务（第 20 条）；干部培训机构设课与根据需要选送负责人赴军事院校（第 21 条）；一般企事业、涉国防任务企事业与社会组织三档义务（第 22 条）；民兵（军事机关/人武部，基干与领导民兵为重点）与预备役人员（所在单位）双轨教育（第 23 条）；居委会村委会强制教育与聘请退役军人许可（第 24 条）。 | `art20_duties_iff`、`art21_cadre_training_iff`、`art22_org_duty_iff`、`art23_reserve_edu_iff`、`art24_community_iff` |
| 第 25–26 条 | 宣传部门创新宣传及中央/省级/设区的市级媒体强制开设国防教育节目或栏目（县级及以下媒体排除，第 25 条）；重大节日广泛开展及每年九月第三个星期六全民国防教育日集中开展（第 26 条）。 | `art25_publicity_iff`、`art26_activities_iff` |
| 第 28–30、32–35 条 | 就特定国防教育经费支出需求判定四条列支渠道：县级以上政府财政预算、机关事业群团（含作为地方国家行政机关的乡镇人民政府）本单位预算经费、企业职工教育经费、学校学生军训按国家规定执行，乡镇政府不触发第 1 款县级以上规划预算轨道但依第 2 款落入本单位预算轨道（第 28 条）；资助财产依法管理及提供使用实物保管归还 vs 捐赠所有权移转分化（第 29 条）；经费资助财产专款专用及侵占挪用克扣禁止（第 30 条）；各级人民政府文物调查登记保护（含乡镇级，第 32 条）；中央主管部门制定统一大纲与依大纲并结合本部门本地区特点编写审核教材（第 33 条）；教员三要件与退役军人同等条件优先（第 34 条）；军队武警协助有组织活动与军营开放合规许可条件（第 35 条）。 | `art28_funding_channel_iff`、`art28_township_gov_unit_budget_regression`、`art29_donation_and_artifact_iff`、`art30_dedicated_fund_iff`、`art32_relic_protection_iff`、`art33_syllabus_and_textbook_iff`、`art33p2_missing_local_characteristics_counterexample`、`art34_instructor_iff`、`art35_military_support_iff` |
| 第 40、42 条 | 负责国防教育的公职人员滥用职权、玩忽职守、徇私舞弊依法给予处分（第 40 条）；2024 年修订版自 2024-09-21 施行三态精确边界，并证出施行当日恰为 2024 年全民国防教育日（第 42 条）。 | `art40_public_official_sanction_iff`、`art42_in_force_tri_state_iff`、`art42_effective_day_is_2024_defense_education_day` |

### 三、语料异文注记、待法学复核事项与模型边界

- **《军人地位和权益保障法》第 24 条第 1 款标点异文**：固定镜像 `lexifina/china-law@8cfb75cf` 的分条文件 `法律/军人地位和权益保障法/第024条.md` 在“牺牲奉献精神”后误录半角逗号 `,`，经核对同镜像所收全国人大常委会公报 2021 年第 5 号正本与全国人大官网全文，正本为全角逗号 `，`，代码严格采用正本原文。
- **《军人地位和权益保障法》第 27 条第 2 款多解释分歧（待法学复核）**：“获得功勋荣誉表彰和执行作战任务的军人”中的“和”字存在并列两类主体（析取）与累积双要件（合取）两种合法读法，模型并列登记为两项 `unverified` 候选解释并全称证出精确分歧域与 `DisagreeOn` 见证，不擅自择一。
- **《军人地位和权益保障法》第 30 条、第 55 条病故军人/子女与第 64 条处分边界（待法学复核）**：第 30 条第 1 款安葬悼念仪式及第 55 条第 3–6 款升学优待未明列病故军人及其子女；第 64 条对企事业及社会组织不履行优待义务仅明文规定“依法给予处分”而未设“不适用处分的人员由有关主管部门依法予以处理”兜底条款。本专题按反隐藏冲突铁律忠实刻画并显性证明差异，具体定性（立法有意留白或待补解释空白）留待法学复核。
- **外部事实与开放概念**：所有“符合规定条件”“具备条件”“等方面”“突出贡献”“严重困难”“同等条件”“根据需要”“有益于国防教育”“结合本部门、本地区的特点”等开放裁量要件均保留为 `FactStatus` 外部输入，缺证一律输出 `.undetermined`，绝不静默塌缩为否定。
- **《国防教育法》第 28 条经费渠道分流与第 35 条第 2 款军营开放许可范围说明**：第 28 条 `art28EvaluateFundingChannel` 仅针对特定国防教育经费支出需求判定法定列支渠道，不否定县级以上人民政府依第 1 款将国防教育纳入国民经济和社会发展规划与年度计划的常态职责，且明确乡镇人民政府虽不触发第 1 款县级以上预算轨道，但作为地方国家行政机关开展本单位国防教育所需经费依第 2 款落入本单位预算经费轨道（`art28_township_gov_unit_budget_regression`）；第 35 条 `barracksPublicOpeningPermitted` 仅核验“经批准”且“按军队有关规定开放”两项合取合规要件，审批已通过但开放方式不合规时返回 `.negated` 不意味着经批准军营的法定开放义务消失。
