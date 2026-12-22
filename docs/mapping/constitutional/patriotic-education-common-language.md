## 《爱国主义教育法》与《国家通用语言文字法》全法语义补齐映射

本专题在不改动既有模块与既有覆盖分片的前提下，补齐两部宪法相关法尚未登记的全部 53 条语义模型与纯内核定理，使两部法律在条号登记层面均达到 100% 全法覆盖（各条具体已证法律后果与留待外部核定或法学复核的边界详见下表及各模块 `scopeNote`）：

1. **[《中华人民共和国爱国主义教育法》](http://www.npc.gov.cn/npc/c2/c30834/202310/t20231024_432535.html)**（`cn_02_053`，2023-10-24 通过，2024-01-01 施行，共 5 章 40 条）：在既有 `PatrioticEducation.ProhibitionsAndLiability`（第 30、37 至 40 条，5 条）基础上，新增三个模块补齐其余全部 35 条（第 1 至 29、31 至 36 条），条号登记合计 **40/40 条**。
2. **[《中华人民共和国国家通用语言文字法》](http://www.npc.gov.cn/npc/c2/c30834/202512/t20251227_450731.html)**（`cn_02_036`，2025-12-27 修订，2026-01-01 施行，共 5 章 32 条）：在既有 `CommonLanguage.SectorStandards`（第 10 至 14、17、21 条，7 条）与 `CommonLanguage.UsageAndLiability`（第 15、16、18、19、29 至 31 条，7 条）基础上，新增两个模块补齐其余全部 18 条（第 1 至 9、20、22 至 28、32 条），条号登记合计 **32/32 条**。

所引法条原文逐字核对自固定官方镜像 `lexifina/china-law@8cfb75cf`（路径 `法律/爱国主义教育法`、`法律/国家通用语言文字法`），并与全国骨架 `CnLawNational.S.Constitutional.S053`、`S036` 条款数及施行日一致；五模块直接 `.registered` 法源引文共 **95 处**（另含 5 处 `.related …reading.source` 复用）。

### 一、模块结构与条款覆盖总览

| 法律与模块 | 新增覆盖条款 | 核心建模内容 | 代表公开定理 |
| --- | --- | --- | --- |
| `PatrioticEducation.GeneralPrinciples` | `cn_02_053` 第 1 至 10 条 | 立法目的与宪法依据、全体人民普遍覆盖、指导思想与核心统一、党的领导与四维工作格局、四组工作原则、九项主要内容及第（九）项实质精神前提、开展共同体意识教育与“五个认同”、文化传承、理性包容开放边界、公历 10 月 1 日国庆日 fail-closed 核验 | `art1_purpose_requires_constitutional_basis`、`art6_item9_requires_patriotic_spirit`、`art7_five_identifications_iff`、`art9_exclusionary_conduct_fails`、`art10_national_day_calendar_boundary` |
| `PatrioticEducation.DutiesAndActors` | `cn_02_053` 第 11 至 23 条 | 中央主管部门与中央国家机关职责范围、地方分级部门（显式刻画县级边界）与军队武警双依据、十一类群团组织、法治安全国防教育、国家纳入国民教育体系及学校/其他教育机构分化、课堂与校外实践、监护人家庭教育职责（接入既有第 39 条区分失职单位与受处分责任人员）、公职人员教育、企事业单位两层全行为履职、基层政府与自治组织、社会团体（含培育会员责任）、宗教界“鼓励支持”模态分化、港澳台及海外侨胞三款分流 | `admin_tier_county_thresholds`、`art12_county_threshold_and_military_dual_basis`、`art15_school_vs_other_institution`、`art17_guardian_outside_art39_unit_scope`、`art19_two_tier_unit_boundary`、`art22_encouragement_vs_mandatory_duty` |
| `PatrioticEducation.ImplementationAndSupport` | `cn_02_053` 第 24 至 29、31 至 36 条 | 中央和省级统筹创新、县级以上红色资源保护发掘与历史文化遗产保护、爱国主义教育基地与七类公共文化场馆、功勋荣誉褒奖、重要纪念日组织活动与四类纪念仪式、单次节日民俗或庆祝活动、传统媒体与网络信息服务提供者网上活动、依法社会参与/理论研究与人才培养分列/突出贡献表彰、基地全国制度规划（中央专属）与各级政府职责适用/规划建设管理及免费开放履行分离、七类文艺作品与优秀课外读物/青少年动漫音视频、五条行政层级适用资格对照 | `art24_central_provincial_only`、`art25_county_threshold_both_paragraphs`、`art28_county_and_ritual_required`、`art34_central_designation_vs_all_level_free_opening`、`art36_youth_content_iff`、`art12_art24_art25_art34_tier_asymmetry` |
| `CommonLanguage.GeneralPrinciples` | `cn_02_036` 第 1 至 9 条 | 立法目的与宪法依据、普通话和规范汉字法定定义、国家推广普及、公民学习使用权与普遍禁妨碍、党的领导与“五个有利于”、含数智化建设的五项国家职能、县级以上规划预算 vs 各级推广及三类重点地区、突出贡献表彰与“每年9月的第三周”双算法对照、第 9 条第 1 款各民族普遍自由与第 2 款少数民族语言文字使用独立判定 | `art2_definition_iff`、`art4_obstruction_violation_iff`、`art7_county_budget_vs_all_level_promotion`、`art8_publicity_week_disagreeOn_2026`、`art9_minority_language_iff` |
| `CommonLanguage.PinyinSupervisionAndEffective` | `cn_02_036` 第 20、22 至 28、32 条 | 《汉语拼音方案》拼写注音/罗马字母拼写与初等教育教学、国际中文教育、国务院语言文字部门与各部门本系统本行业管理、地方本行政区域管理监督、县级以上市场监管三组对象及与第 15 条字面差异、普通话测试等级标准专属颁布、外国专有名词与科技术语译名审定、社会监督投诉举报（分离指向/实际收件/实体结论并列双读法）与第二章范围及本法无日数上限边界、2026 年 1 月 1 日施行日历边界 | `art20_pinyin_domains_and_elementary_boundary`、`art15_art25_market_regulation_scope_asymmetry`、`art26_exclusive_promulgation_boundary`、`art28_chapter2_scope_and_deadline_gap`、`art32_effective_date_boundary` |

### 二、已用纯内核证明的待法学复核跨条边界与解释分歧

所有边界与分歧均忠实依官方条文建立，不擅自增删法定前提，最终性质（立法技术瑕疵、待补解释空白或立法有意留白）留交法学专家独立复核：

1. **《国家通用语言文字法》第 8 条第 2 款：“每年9月的第三周”条文双算法公历对照**（`art8_publicity_week_disagreeOn_2026`）
   - 本法条文规定“每年9月的第三周为国家通用语言文字推广普及宣传周”，字面未规定周次起算规则。仅据条文文本对照周一至周日自然周含首残周口径（`mondayCalendarWeek`）与月内每 7 日分块口径（`ordinalSevenDayBlock`，15 至 21 日为第 3 周），在 2026 年（9 月 1 日为星期二），两种算法对 `2026-09-14` 与 `2026-09-21` 结论相反。两候选算法均标为 `status := .unverified`；实务中教育部等九部门 2026 年通知已明确当年推普周为 2026 年 9 月 14 日至 20 日（与自然周口径一致），故本对照仅刻画条文字面未定算法，不据此认定当年实务日期未定或已有立法瑕疵。
2. **《国家通用语言文字法》第 15 条 vs 第 25 条：市场监管部门明列三组对象的字面差异**（`art15_art25_market_regulation_scope_asymmetry`）
   - 第 15 条第（四）（五）项将“招牌、广告”与“企业事业组织名称”均纳入基本用语用字义务，而第 25 条字面单列予县级以上市场监督管理部门的对象为三组——“企业名称”、“商品的名称、包装、说明”与“广告”，未单列“事业组织名称”与纯“招牌”。模型按单一对象属性逐类查询：纯招牌仅以招牌属性查询得否定，但若同一招牌同时发布商品广告，以广告属性查询仍落入市场监管；第 25 条未单列的对象须逐案另查兼具属性、地域规则及第 30 条“依据各自职责”依据（如事业单位申请登记时的名称审查见《事业单位登记管理暂行条例实施细则》，部分地方修法前曾由城管部门处理公共场所招牌用字，不笼统泛化为全国一律归口住建部门或单一其他机关）。
3. **《国家通用语言文字法》第 28 条 vs 第 4 条：投诉举报的收件处理前提双读法、第二章字面边界与本法无日数上限**（`art28_chapter2_scope_and_deadline_gap`）
   - 模型显性分离**投诉指向**（是否指向涉嫌违反第二章用语用字问题）、**机关实际收件**（区别于仅寄出尚未送达）与**实体核查结论**（是否确已违反第二章且不合规范标准），并列两项未核验 `Interpretation.Candidate` 交法学复核（`needs-legal-review`）：程序收件读法以“指向第二章 + 机关实际接到”为及时处理义务触发节点，同一已收件事项不因受理核查前实体待查或最终查明不成立而抹除处理义务；实体前提窄读法则将第 1 句实体违法并入第 2 句处理前提。另如实证明两项文本边界：第 1 句字面限于“第二章有关规定”，未直接涵括第一章第 4 条第 1 款妨碍学习使用（另查第 31 条）；本法正文未设固定处理日数上限，转致“按照规定”配套规范（如市场监管总局令第 121 号第 15 条自 2026-04-15 起仅对其有权处理的投诉设七个工作日决定受理与否，不能泛化为全部举报的办结期限）。
4. **《爱国主义教育法》第 17 条 vs 第 39 条：仅以监护人身份的家庭教育职责与失职部门单位责任人员处分轨道分离**（`art17_guardian_outside_art39_unit_scope`）
   - 第 17 条对未成年人父母或其他监护人设明文“应当”职责；第 39 条以“负有爱国主义教育职责的部门、单位不依法履职”为前提，受处分者为其中“负有责任的领导人员和直接责任人员”（模型直接接入既有 `ProhibitionsAndLiability.art39DisciplineDue` 核验失职部门/单位与人员角色）。**仅以自然人监护人身份**未配合学校且不涉失职部门或单位（或非责任人员角色）时，不能仅据第 17 条触发第 39 条处分（《家庭教育促进法》第 48 条的劝诫、指导另有法定条件）；但若同一自然人同时作为失职学校等负有职责单位的直接责任人员或负有责任的领导人员，其自然人监护人身份并不排除针对该单位失职的第 39 条处分。
5. **《爱国主义教育法》第 12、22、24、25、28、34 条：行政层级适用资格对照与第 22 条鼓励支持模态边界**（`admin_tier_county_thresholds`、`art12_art24_art25_art34_tier_asymmetry`、`art22_encouragement_vs_mandatory_duty`）
   - 在各条各自非层级事实成立的前提下，精确刻画中央专属全国制度规划（第 34 条第 1 款，不推出每个具体基地均只能由中央个别认定）、中央和省级（第 24 条）、县级以上地方（第 12 条第 2 款：省、市、县，不含中央与乡级）、县级以上（第 25 条、第 28 条：中央、省、市、县，不含乡级）与各级政府（第 34 条第 2 款，区分职责适用与规划建设管理/免费开放履行）五重层级资格，以及第 22 条宗教界“国家鼓励和支持”不从本条推导强制义务的模态边界（不推及其他宗教法规）。

### 三、计算口径与既有模块隔离说明

- **三态事实逻辑**：全量规则采用 `CnLaw.Organization.FactStatus`，未核定事实（`.undetermined`）不静默折算为否定，亦不丢弃已声明输入参数。
- **公历精确日期与单次活动判断单位**：`cn_02_053` 第 10 条、`cn_02_036` 第 8 条第 2 款与第 32 条均采用 `CnLaw.Kernel.TimePeriod.Ymd`，非法公历日期一律 fail-closed 返回 `.undetermined`；第 29 条以单次节日活动为判断单位，农历节日与秋分节气及第 28 条 2014 年全国人大常委会决定纪念日日期均不作公历硬编码近似。
- **既有模块零改动**：未修改 `PatrioticEducation/ProhibitionsAndLiability.lean`、`CommonLanguage/SectorStandards.lean`、`CommonLanguage/UsageAndLiability.lean` 及既有覆盖分片 `patriotic-education.json`、`common-language.json`、`common-language-sector-standards.json`。
