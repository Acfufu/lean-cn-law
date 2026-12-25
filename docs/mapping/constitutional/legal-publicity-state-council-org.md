## 《法治宣传教育法》与《国务院组织法》条文语义映射

本分片涉及两部法律的 **74 个不同条号**，共登记 84 条法条与定理的对应关系。七个模块定义 100 条显式公开定理。合计其他专题，《国务院组织法》已登记 20/20 条，《法治宣传教育法》已登记 65/65 条。登记按条号统计，同一条可以对应多条定理。模型的事实前提、适用范围和未单独判定的事项见各模块的 `scopeNote` 与 `externalFacts`。

1. **[《中华人民共和国国务院组织法》](http://www.npc.gov.cn/npc/c2/kgfb/202403/t20240312_435950.html)**（2024 年 3 月 11 日第十四届全国人民代表大会第二次会议修订通过并公布施行，全国目录 `cn_02_007`）：[OrganizationAndMeetings.lean](../../../CnLaw/Semantics/Constitutional/StateCouncilOrg/OrganizationAndMeetings.lean)（第 1—10 条）、[MeetingDuties.lean](../../../CnLaw/Semantics/Constitutional/StateCouncilOrg/MeetingDuties.lean)（第 8 条）与 [DepartmentsAndGovernance.lean](../../../CnLaw/Semantics/Constitutional/StateCouncilOrg/DepartmentsAndGovernance.lean)（第 11—20 条，第 14 条与既有 [Organization/Authority.lean](../../../CnLaw/Semantics/Constitutional/Organization/Authority.lean) 部门规章主体映射相衔接）共同覆盖全法 **20/20** 条；第 2—20 条完成逐款规范投影核验，第 1 条已完成全文词项映射，因上游结构化抽取省略“根据宪法，制定本法”并改写主体为“国家”而如实保留部分覆盖（`partial`）待复核。
2. **[《中华人民共和国法治宣传教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_deb49e5cac3a4b24b582f7d8d9ad83d8.html)**（2025 年 9 月 12 日第十四届全国人民代表大会常务委员会第十七次会议通过，2025 年 11 月 1 日起施行，全国目录 `cn_02_054`）：登记第 1—6、8—56 条共 **55 条**（衔接既有 [SupervisionAndLiability.lean](../../../CnLaw/Semantics/Constitutional/LegalPublicity/SupervisionAndLiability.lean) 第 7、57—65 条，实现 **65/65** 条号登记），拆分为 [GeneralPrinciples.lean](../../../CnLaw/Semantics/Constitutional/LegalPublicity/GeneralPrinciples.lean)、[SocialEducation.lean](../../../CnLaw/Semantics/Constitutional/LegalPublicity/SocialEducation.lean)、[OfficialsAndYouth.lean](../../../CnLaw/Semantics/Constitutional/LegalPublicity/OfficialsAndYouth.lean) 与 [SafeguardsAndMedia.lean](../../../CnLaw/Semantics/Constitutional/LegalPublicity/SafeguardsAndMedia.lean)。

七个模块共引用这 74 条条文 143 次，去重后为 121 处引文，按条号与仓库语料核对（忽略排版空白，《法治宣传教育法》第 5 条统领句和六项合并引用另计一次）。法条原文已核对国家官方发布文本与固定官方镜像 `lexifina/china-law@8cfb75cf`。条文覆盖明细见[条文登记分片](../../../data/semantic_coverage/constitutional-legal-publicity-state-council-org.json)。

### 一、《中华人民共和国国务院组织法》（第 1—20 条）

命名空间 `CnLaw.Semantics.Constitutional.StateCouncilOrg`

模块 `CnLaw.Semantics.Constitutional.StateCouncilOrg.OrganizationAndMeetings`、`CnLaw.Semantics.Constitutional.StateCouncilOrg.MeetingDuties`、`CnLaw.Semantics.Constitutional.StateCouncilOrg.DepartmentsAndGovernance`

| 依据 | 核验内容 | 所在模块与代表定理 |
|---|---|---|
| 第 1—3 条 | 立法宗旨与合宪依据；国务院三重宪法定位；坚持党的领导依法行政全面履职与以人民为中心、四型政府（法治/创新/廉洁/服务型政府）建设目标 | `StateCouncilOrg.OrganizationAndMeetings` · `art1_purpose_aligned_established_iff`、`art2_position_iff`、`art3_principles_full_iff` |
| 第 4 条 | 全国人大在会期间向全国人大、闭会期间向全国人大常委会负责并报告工作的会期切换；与常态接受两机关监督的制度对照 | `StateCouncilOrg.OrganizationAndMeetings` · `art4p1_accountable_iff`、`art4_supervision_always_established_vs_reporting_switch` |
| 第 5—6 条 | 2024 版八类组成人员（完整无重名单、其余七类与《宪法》第 86 条七类职务的具体双射配对及中国人民银行行长无像证明）；总理负责制；副总理/国务委员三通道协助要件；宪法和有关法律双源职权 | `StateCouncilOrg.OrganizationAndMeetings` · `art5_pboc_governor_present_in_organic_law_absent_in_const_art86`、`art5p2_leads_state_council_iff`、`art5p3_deputy_assist_iff`、`art6_power_basis_iff` |
| 第 7—8 条 | 全体会议（8 类）与常务会议（4 类）成员区分；总理唯一召集主持权；重大问题必经全体或常务会议讨论决定（总理办公会议与专题会议不得替代）；主要任务分工与讨论决定事项及时公布及依法保密例外（办公会/专题会不触发该款，不据此认定公开制度存在解释空白） | `StateCouncilOrg.OrganizationAndMeetings` · `art7_membership_and_chair_iff`、`art7_major_issue_procedure_iff`、`art8_task_and_publication_iff` |
| 第 8 条 | 四款的任务分工、决定事项公布范围及按需召开的会议类型与判定器逐项一致。 | `StateCouncilOrg.MeetingDuties` · `art8_projected_scopes` |
| 第 9—10 条 | 总理签署三类国务院重大文书；秘书长在总理领导下处理日常工作、副秘书长若干人（≥ 1）协助及办公厅设立领导 | `StateCouncilOrg.OrganizationAndMeetings` · `art9_premier_signing_iff`、`art10_daily_work_and_office_iff`、`art10_deputy_assistance_iff` |
| 第 11 条 | 组成部门设立、撤销或合并须经总理提出、全国人大（闭会期间常委会）决定，并在决定后由全国人大或常委会公布（显式区分已公布、已查明未公布与未查明三态） | `StateCouncilOrg.DepartmentsAndGovernance` · `art11_dept_change_full_iff` |
| 第 12—13 条 | 组成部门精确职数（正职严格 1 人、副职 2—4 人、仅委员会可设委员 5—10 人；总职数非设委员 `3..5`、设委员 `8..15`）及首长负责制与五类副职国务院任免（中国人民银行行长正职直接依据《中国人民银行法》第 10 条）；直属机构与办事机构每机构负责人 2—5 人由国务院任免（不同机构法定配置对照，非制度缺陷） | `StateCouncilOrg.DepartmentsAndGovernance` · `art12p1_staffing_valid_iff`、`art12p1_total_headcount_bounds`、`art12p1_boundary_rejections`、`art12p2_dept_governance_full_iff`、`art12p3_appointment_iff`、`art13_agency_full_iff`、`art12_vs_art13_minimum_leadership_contrast` |
| 第 14 条 | 组成部门工作中的方针、政策、计划和重大行政措施向国务院请示报告并由国务院决定；主管部门根据法律和国务院行政法规、决定、命令在本部门权限范围内发布命令、指示；三类适格机构（组成部门、具行政管理职能的直属机构、法律规定的机构）在本部门权限范围内制定规章 | `StateCouncilOrg.DepartmentsAndGovernance` · `art14_department_powers_full_iff` |
| 第 15—19 条 | 统一领导全国地方各级国家行政机关（行政属性与全国地方属性强三值合取，任一必要条件已否即否定）；科学民主依法决策与执行评估；行政复议/备案审查/执法监督/政府督查四项核心监督与政务公开；组成人员七项纪律规范；组成部门/直属机构/办事机构四项协同职责 | `StateCouncilOrg.DepartmentsAndGovernance` · `art15_unified_leadership_iff`、`art16_decision_full_iff`、`art17_supervision_iff`、`art18_member_conduct_iff`、`art19_coordination_iff` |
| 第 20 条 | 2024 年 3 月 11 日公布即施行之 `CnLaw.TimePeriod.Ymd` 精确公历边界（`2024-03-10` 未施行、`2024-03-11` 施行、非法公历日期 `2024-02-30` 返回 `none`） | `StateCouncilOrg.DepartmentsAndGovernance` · `art20_effective_date_iff`、`art20_effective_date_boundaries` |

**第 8 条。** `CnLaw.Semantics.Constitutional.StateCouncilOrg.MeetingDuties` 的四款投影分别核对两类会议的主要任务、及时公布义务和按需召开的两类会议。`art8_projected_scopes` 把四份清单与判定结果逐项对照。例如，常务会议讨论决定的事项即使超出其明列的主要任务，也要核实是否依法需要保密。保密依据未明时，及时公布义务保留未定。总理办公会议、国务院专题会议不触发本条第 3 款的公布义务。

### 二、《中华人民共和国法治宣传教育法》（第 1—6、8—56 条）

命名空间 `CnLaw.Semantics.Constitutional.LegalPublicity`

四个模块涉及 55 条，定义 67 条公开定理，本分片登记其中 64 条。第 7、57—65 条见[主管体制、监督与责任专题](legal-publicity-supervision-liability.md)。

下表区分两种核对。87 个投影把原文中的主体、事项、条件等与 75 个款级节点中的 81 条结构化记录对照，同一记录可分别核对主体和事项。定理说明给定输入时函数如何判断。原文中单独定位的内容未必是函数的独立输入。抽取标签不能决定法律性质，事实是否成立、政策是否奏效仍需外部证据。

分项判定保留成立、否定、未定三种结果。必要项已明确不满足时，其他项待核也不改变合取的否定结果。没有决定性证据时保留未定。具体主体超出某项规定的适用范围，不等于违法。

#### 总则

模块 `CnLaw.Semantics.Constitutional.LegalPublicity.GeneralPrinciples`，共 16 个投影。

| 依据 | 原文核对与模型边界 | 公开定理 |
|---|---|---|
| 第 1 条 | 逐项核对五个立法目的。宪法依据与制定行为另按原文定位，抽取事项未独立载明宪法依据。 | `art1_purpose_alignment_iff` |
| 第 2—3 条 | 核对党的领导、六项指导思想、贯彻与弘扬要求和目标，以及三项原则、三组结合关系、核心价值观与五方工作机制。目标不另作个案门槛。第 3 条原函数只汇总四组原则与五方机制，不判断践行核心价值观的事实。 | `art2_guiding_compliance_iff`、`art3_framework_full_iff` |
| 第 4—5 条 | 终身教育纳入国民、干部、社会教育体系，无须同一时点纳入。第 5 条按原文拼合引句与六项，合并事项逐项核对，第六项保留开放范围。抽取引句仅含统领句，未逐项引录正文。 | `art4_lifelong_system_iff`、`art5_statutory_content_iff` |
| 第 6 条 | 国家编制全国规划。省、自治区、直辖市依据全国规划并结合当地实际制定区域规划。第二款不向省级以下扩展。 | `art6_planning_full_iff` |
| 第 8 条 | 两款各分主体和事项。第一款五类主体结合职责组织开展，第二款鼓励支持企业、其他组织和个人开展与参与。仅凭后一身份不能触发第 57 条提示，特别职责另核。 | `art8_actor_classification_iff`、`art8p2_encouraged_actor_exempt_from_art57_prompt` |
| 第 9—10 条 | 第 9 条核对国家机关的执法普法责任制，原函数核对具体任务是否属于执法或法定履职范围。第 10 条分查涉外宣传、国际传播和理念主张实践的阐释，以及国家鼓励支持国际交流合作。实际举办活动另需证据。 | `art9_responsibility_system_iff`、`art10_foreign_related_iff` |
| 第 11—12 条 | 开展普法须守宪守法、遵守公共秩序、尊重社会公德。第 62 条的不良社会影响另核。表彰奖励核对单位或个人的显著成绩与国家有关规定，抽取标签不指定具体授予机关。 | `art11_compliance_iff`、`art12_commendation_iff` |

#### 社会法治宣传教育

模块 `CnLaw.Semantics.Constitutional.LegalPublicity.SocialEducation`，共 24 个投影。

| 依据 | 原文核对与模型边界 | 公开定理 |
|---|---|---|
| 第 13 条 | 每年 12 月 4 日为国家宪法日，前后一天均不匹配，非法公历日期无结果。常态化、长效化宣传及目标与当日多种形式的活动分款核对，日期不能证明履职。 | `art13_constitution_day_iff`、`art13_constitution_publicity_conduct_iff` |
| 第 14—16 条 | 国家面向港澳同胞开展宪法与基本法教育，面向全民开展多种形式的国家安全普法。群众性普法核对节日纪念日等时机、法律法规公布施行、融入场景和基本观念，例示保持开放。 | `art14_sar_education_iff`、`art15_national_security_iff`、`art16_mass_publicity_iff` |
| 第 17—19 条 | 制定机关核对立法全过程解读、沟通与公众参与，行政机关核对管理、服务、执法和争议解决。办案普法按职责关联监察机关、人民法院、人民检察院，公开审理须依法。例示方式无须逐项采用。 | `art17_legislative_publicity_iff`、`art18_admin_publicity_iff`、`art19_case_handling_iff` |
| 第 20—23 条 | 民族事务部门核对共同体意识与团结目标，宗教事务部门面向宗教界人士和信教群众引导依法活动。网信、电信、公安等部门面向网络服务提供者和用户。应急管理、卫生健康、公安等部门核对四类突发事件的预防与应对能力目标。 | `art20_ethnic_affairs_iff`、`art21_religious_affairs_iff`、`art22_cyber_publicity_iff`、`art23_emergency_publicity_iff` |
| 第 24 条 | 民政、人力资源社会保障等部门依老年人、残疾人、进城务工人员等群体需求和特点开展普法。同步无障碍交流须有老年或残疾身份且条件具备。务工身份可重叠，单独不足。符合身份而条件待核时保留未定，条件明确不具备时不触发。 | `art24_vulnerable_groups_full_iff` |
| 第 25—27 条 | 各级政府含乡镇。村委会、居委会是政府支持、指导、帮助的对象，村民居民获得维权等引导。新经济新领域按发展需要面向相关组织和人员。第 27 条六类明列群团组织按各自职责普法。 | `art25_all_levels_including_township_iff`、`art26_new_economy_iff`、`art27_mass_org_duty_iff` |
| 第 28—30 条 | 行业协会、商会等面向会员讲解维权与风险防范。企业培训职工并建立、实施管理人员学法用法制度。法律服务机构与工作者在提供服务或调解处理纠纷时结合工作普法。抽取关系不决定制裁，未写“应当”也不足以认定纯属倡议。 | `art28_industry_association_iff`、`art29_enterprise_education_iff`、`art30_legal_service_iff` |
| 第 31 条 | 公共场所经营者、管理者在所经营管理场所针对群众关切开展普法。网络服务提供者面向从业人员和网络用户，金融机构面向工作人员和客户。普通企业身份不足以触发本条，兼具特别身份的另核。 | `art31_operator_duty_full_iff`、`art8_vs_art31_enterprise_special_mandatory_override` |
| 第 32 条 | 国家面向境外投资合作、对外援助企业及出境人员等加强普法、提供涉外法律服务，核对遵守我国和当地法律及防范应对风险的引导。 | `art32_outbound_publicity_iff` |

#### 国家工作人员与青少年

模块 `CnLaw.Semantics.Constitutional.LegalPublicity.OfficialsAndYouth`，共 23 个投影。

| 依据 | 原文核对与模型边界 | 公开定理 |
|---|---|---|
| 第 33—34 条 | 分别核对国家的宪法宣传、国家工作人员学习履职要求和国家宣誓制度。宣誓目的不推成个人任职条件。第 34 条核对带头尊法学法守法用法、依法履职观念与五项能力。 | `art33_constitution_duty_full_iff`、`art34_exemplary_duty_iff` |
| 第 35—36 条 | 录用考试须纳入有关法律知识。录用待核且明确未纳入时结果仍待核。日常学法制度、所在单位依工作性质特点开展多种形式教育及有关部门纳入培训规划计划分别定位。 | `art35_recruitment_exam_iff`、`art36_daily_study_and_training_iff` |
| 第 37—38 条 | 清单制度涉及党内法规和法律法规，核对宪法、履职相关法律法规及动态调整。监督学法用法与按规定纳入年度述职分开。普通工作人员不属领导干部专门范围，不能据此认定不履职。 | `art37_cadre_list_full_iff`、`art38_annual_report_full_iff` |
| 第 39 条 | 国家、社会、学校、家庭协同，结合青少年身心特点和成长需求，核对家庭、校园、社会所需知识，守法、规则、诚信、防范违法犯罪四项意识，以及行为规范、自身权益与他人权益引导。分项结果取全部要素的合取。 | `art39_youth_synergy_iff`、`art39_details_status` |
| 第 40 条 | 教育行政部门分别核对课程与评价、师资、活动协调指导，并汇总三项。各阶段目标、内容、评价要求、实践与案例教学、教材和素养评价均计入。师资须培养和培训，稳定队伍可为专职或兼职。 | `art40_education_dept_full_iff`、`art40_details_status` |
| 第 41 条 | 各级各类学校均须开课与实践、融入教育与日常管理、开展多种形式主题教育、建设校园法治文化。缺主题教育即不能通过。中小学另须聘法治副校长，教师须胜任，并具备专业培养、专门培训两者之一。校外辅导员可聘，许可单列。 | `art41_school_duties_full_iff`、`art41_overall_compliance_iff` |
| 第 42 条 | 审判、检察机关及公安、司法行政等部门和律师协会等社会组织支持学校按计划教学、提供实践资源，并支持教育行政部门和学校开发课程。两处列举均开放。 | `art42_school_support_iff` |
| 第 43 条 | 未成年人的父母或其他监护人身份与各项教育事实共同核对，包括教育意识和能力、适应不同年龄身心特点、自我保护意识和守法习惯。 | `art43_guardian_duty_iff`、`art43_details_status` |
| 第 44 条 | 网络服务提供者身份与依法开展未成年人网络普法、网络保护、文明网络行为习惯引导及健康网络环境共同核对。第 31 条一般受众核验不能替代本条。 | `art44_minor_cyber_protection_iff`、`art44_details_status` |

#### 保障与媒体

模块 `CnLaw.Semantics.Constitutional.LegalPublicity.SafeguardsAndMedia`，共 24 个投影。

| 依据 | 原文核对与模型边界 | 公开定理 |
|---|---|---|
| 第 45—46 条 | 县级以上政府将普法纳入法治建设总体部署、精神文明建设和平安建设。司法行政部门会同有关部门、单位建设队伍并分层分类培训，另核基层人员素养、经验、示范能力以及指导支持普法和带头实践。 | `art45_overall_deployment_iff`、`art46_talent_full_iff` |
| 第 47—48 条 | 司法行政部门推进专家库建设、组建讲师团并组织宣讲。其他部门可按需建库或组团，权限不证明实际需要。志愿服务人选与活动另核，列举开放。国家鼓励支持理论研究、加强传播和文化等人才培养，不据此推导个人义务。 | `art47_expert_pool_full_iff`、`art48_theory_and_talent_iff` |
| 第 49 条 | 第一款核对国家健全制度与引导。抽取事项概括了媒体和网络服务提供者，媒体例示与末尾公益宣传表述依完整引句核对。第二款另核主体，专栏专题、公益广告、法治新闻或其他适格形式均可。 | `art49_media_duty_iff` |
| 第 50 条 | 核对文化和旅游、新闻出版、广播电视、电影、网信五类明列部门，法治文化建设和五类作品的创作生产与宣传推广。原主体类型限明列项，其他部门是否适格需另核。 | `art50_culture_construction_iff` |
| 第 51 条 | 县级以上政府的分项判定核对遗产保护与利用、代表人物事迹和精神宣传、弘扬社会主义法治文化，并分别核对中华优秀传统法律文化的创造性转化与创新性发展。 | `art51_cultural_heritage_iff`、`art51_heritage_fields_iff` |
| 第 52 条 | 县级以上政府依据国土空间规划、结合当地情况规划建设场所，在公共设施和空间中体现法治元素。司法行政部门建立名录并向社会公布，单独核验。 | `art52_cultural_venues_full_iff` |
| 第 53 条 | 先辨明部门、单位有无普法职责。分项核对地区、行业、群体需求，形式方法，典型示范，宪法故事和法治故事，针对性与实效性及力戒形式主义。两类故事分查，典型示范整体取证。 | `art53_targeted_effectiveness_iff`、`art53_publicity_fields_iff` |
| 第 54 条 | 分开核对鼓励创新、支持新平台新技术新产品和无障碍方式，以及内容准确、清楚、避免误导的要求。抽取主体标签仅作定位。 | `art54_innovation_and_accuracy_iff` |
| 第 55 条 | 原政府分支核对县级以上、本级预算和资金管理。扩展判定另核使用效益和保障工作需要。新增两项不影响国家机关、群团组织、事业单位合理安排经费保障开展的判定，也不影响国家鼓励引导社会资金并依法管理的判定。社会资金无须实际到账。 | `art55_funding_iff`、`art55p2_unit_arrangement_independent_of_managed_lawfully`、`art55_funding_with_needs_iff` |
| 第 56 条 | 司法行政部门组织评估规划实施情况，向社会公布结果并接受社会监督。组织评估与公布、监督分别核对。 | `art56_plan_evaluation_full_iff` |

### 三、关键跨条对照与边界说明（供人工法学复核，不作为已证法律漏洞）

1. **《国务院组织法》第 5 条第 1 款与《宪法》第 86 条组成人员清单对照及《中国人民银行法》第 10 条衔接**：2024 年修订的《国务院组织法》第 5 条第 1 款明列 8 类国务院组成人员（含“中国人民银行行长”），而《宪法》第 86 条明列 7 类，未单列中国人民银行行长；`art5_pboc_governor_present_in_organic_law_absent_in_const_art86` 证成两份名单完整无重、其余七类具体双射及行长无像（名单差别本身不证明立法动机或制度冲突）。中国人民银行行长正职提名、决定与任免直接依据《中华人民共和国中国人民银行法》（2003 年修正，2004-02-01 施行）第 10 条；该条将副行长写作“国务院总理任免”，与《国务院组织法》第 12 条第 3 款“国务院任免”及第 9 条总理签署规则存在法条范围与协调解释问题（国务院机关行为与总理负责/签署可并存，单凭机关行为不推出签署事实，亦不据此断定冲突），留交人工法学复核（`needs-legal-review`）。
2. **《国务院组织法》第 8 条第 3 款会议公布范围及第 12 条与第 13 条不同机构职数配置**：第 8 条第 3 款仅针对全体会议与常务会议讨论决定事项，办公会、专题会未触发该款不足以认定公开制度存在解释空白；第 12 条组成部门（1 正 + 2—4 副，合计 ≥ 3）与第 13 条直属机构/办事机构（每机构负责人 2—5 人）比较的是不同机构的法定配置，不构成制度缺陷（`art12_vs_art13_minimum_leadership_contrast`）。
3. **第 8、31、57 条的主体范围**。将企业、其他组织或个人在第 8 条第二款下的一般职责结果单独代入第 57 条，不会触发提示。企业兼具第 31 条所列经营者等身份时，须另核特别职责。依[第 57 条的提示规则](legal-publicity-supervision-liability.md)，还须核实发出提示的是县级以上人民政府司法行政部门、对象是同级负有该职责的部门或单位，且确有未依法履职的事实。不能仅凭企业身份认定同级关系。
4. **政府层级、许可与经费**。乡镇政府在第 25、26 条范围内。第 7 条地方司法行政主管权及第 45、51、52、55 条的政府层级要求另有县级以上限制。第 41 条聘校外辅导员和第 47 条其他部门按需建库或组团均为许可。第 55 条第二款只核单位合理安排经费并保障开展的事实（`unitReasonablyArranged`）。仅改变资金管理事实（`managedLawfully`）不会改变该款结果。违反经费管理规定的责任依第 60 条另核。
