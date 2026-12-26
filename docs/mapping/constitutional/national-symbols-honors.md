## 国家象征、标志与国家最高荣誉四法全法实质建模

本专题补齐宪法相关法项下四部国家象征、标志与最高荣誉法律的全部未建模条款（共新增 61 条，与主分支既有 19 条衔接，实现四部法律全部 80 条全法覆盖）。全部原文逐字核对固定官方语料镜像 `lexifina/china-law@8cfb75cf` 及全国人大公开文本；所有待证事实均采用三态 `FactStatus`（已核定成立、已核定否定、事实未决），日期均采用公历 `Ymd` 精确比较，尺寸与比例均采用精确整数算术（无浮点近似）。

覆盖登记见 [`data/semantic_coverage/national-symbols-honors.json`](../../../data/semantic_coverage/national-symbols-honors.json)。

### 一、《中华人民共和国国家勋章和国家荣誉称号法》（`cn_02_041`，2016-01-01 施行）

既有专题 [`state-honors.md`](state-honors.md) 已覆盖第 13、18 条；本次新增两模块补齐其余全部 19 条（全法 21/21 条）：

- [`EstablishmentAndConferral.lean`](../../../CnLaw/Semantics/Constitutional/StateHonors/EstablishmentAndConferral.lean)（第 1–10 条）
- [`RightsCustodyAndAdministration.lean`](../../../CnLaw/Semantics/Constitutional/StateHonors/RightsCustodyAndAdministration.lean)（第 11–12、14–17、19–21 条）

| 条款 | 核查焦点与关键边界 | 证明 (`CnLaw.Semantics.Constitutional.StateHonors.*`) |
| --- | --- | --- |
| 1–2 | 宪法依据与四项立法目的；国家勋章和国家荣誉称号作为国家最高荣誉的设立、授予适用本法。 | `art1_purpose_iff`、`art2_scope_iff` |
| 3–4 | 共和国勋章须兼具巨大贡献与卓越功勋；友谊勋章严格限定外国人身份（非外国人直接排除）；国家荣誉称号覆盖九类明列领域及开放兜底，冠以“人民”或其他名称均须由全国人大常委会在决定授予时确定具体名称。 | `art3_republic_medal_iff`、`art3_friendship_medal_iff`、`art3_friendship_excludes_non_foreigner`、`art4_honorary_title_iff`、`art4_people_prefix_still_requires_npcsc_determination` |
| 5–8 | 委员长会议须根据各方面建议提出议案，国务院与中央军委可直接向全国人大常委会提出；常规路径由全国人大常委会决定并由国家主席颁授与签发证书；国家主席进行国事活动直接授予通道严格限于“友谊勋章”，不适用于“共和国勋章”或国家荣誉称号。 | `art5_proposal_iff`、`art6_decision_iff`、`art7_regular_conferral_iff`、`art8_direct_conferral_iff`、`art7_vs_art8_direct_channel_restricted_to_friendship` |
| 9–10 | 颁授仪式常规在国庆日或其他重大节日、纪念日举行，必要时可在其他时间举行；国家功勋簿须同时记载获得者及其功绩。 | `art9_ceremony_timing_iff`、`art10_merit_register_iff` |
| 11–12、14、17 | 未被依法撤销的获得者享有尊重、崇高礼遇与国家规定待遇；国家和社会通过多种形式宣传功绩事迹；获得者须按规定佩带并妥善保管、履行四项自律守法义务。 | `art11_privilege_iff`、`art12_publicity_iff`、`art14_care_iff`、`art17_conduct_iff` |
| 15 | 去世后两级保存顺位严格互斥：只要继承人或被指定保存人任一方确认存在即归私人保存并排除国家收存（即便另一方待核）；双方均确认不存在才可由国家收存；无人确认存在且至少一方待核时国家收存才保持未定；禁止出售、出租或用于其他营利性活动的禁令在去世转移保存后依然持续有效。 | `art15_custody_iff_and_exclusive`、`art15_state_custody_pending_if_designee_unknown`、`art15_profit_ban_iff`、`art15_profit_ban_survives_custody_transfer` |
| 16、21 | 2016-01-01 施行边界下，从原始公历日期全称证明缺失或非法日期为未定，有效日期按不早于或严格晚于 2016-01-01 判定（2015-12-31 排除追授，2016-01-02 及以后满足生前要件可追授）；对“本法施行后去世的”是否包含 2016-01-01 当日，并列登记两种待法学复核候选解释（不据此定性为立法缺陷），`art16_disagree_domain_iff` 刻画成立集合（`holds`）精确分歧域，`art16_full_tristate_disagree_domain_iff` 另覆盖完整三值输出分歧域（含首日去世且生前要件待核时的 `.undetermined` vs `.negated`）。 | `art21_commencement_boundaries`、`art21_in_force_iff`、`art16_unambiguous_dates`、`art16_posthumous_date_raw_iff`、`art16_posthumous_iff`、`art16_disagree_domain_iff`、`art16_full_tristate_disagree_domain_iff`、`art16_effective_day_disagreeOn` |
| 19–20 | 具体事项由国家功勋荣誉表彰有关工作机构办理；国务院与中央军委仅在各自职权范围内开展并行功勋荣誉表彰奖励工作。 | `art19_work_office_iff`、`art20_parallel_commendation_iff` |

### 二、《中华人民共和国国徽法》（`cn_02_021`，2020-10-17 第二次修正，2021-01-01 施行）

既有专题 [`national-emblem.md`](national-emblem.md) 已覆盖第 14、16 条；本次新增两模块补齐其余全部 17 条（全法 19/19 条）：

- [`OfficialDisplayAndSeals.lean`](../../../CnLaw/Semantics/Constitutional/NationalEmblem/OfficialDisplayAndSeals.lean)（第 1–8 条；模块 `CnLaw.Semantics.Constitutional.NationalEmblem.OfficialDisplayAndSeals`，命名空间 `CnLaw.Semantics.Constitutional.NationalEmblem.OfficialDisplayAndSeals`）
- [`PermittedUseProhibitionsAndLiability.lean`](../../../CnLaw/Semantics/Constitutional/NationalEmblem/PermittedUseProhibitionsAndLiability.lean)（第 9–13、15、17–19 条；模块 `CnLaw.Semantics.Constitutional.NationalEmblem.PermittedUseProhibitionsAndLiability`，命名空间 `CnLaw.Semantics.Constitutional.NationalEmblem.PermittedUseProhibitionsAndLiability`）

| 条款 | 核查焦点与关键边界 | 证明 (`CnLaw.Semantics.Constitutional.NationalEmblem.*`) |
| --- | --- | --- |
| 1–3 | 立法目的与宪法依据；五星、天安门、谷穗、齿轮四要素及 1950 年图案与制作说明两项依据；一切组织和公民的尊重爱护义务。 | `art1_purpose_iff`、`art2_design_compliance_iff`、`art3_respect_duty_iff` |
| 4–7 | 九类机构在机关正门上方正中悬挂国徽；五类场所（含乡镇人大会场）悬挂国徽；第 6 条印章与第 7 条网站首页使用义务覆盖全部四项法定机构（中央机关及相关机构、县级以上地方各级人大常委会/政府/监委/法院/检察院、专门法院检察院、驻外使领馆等驻外外交代表机构），在**地方政府分支内**严格限定县级以上，证出乡级人民政府须依第 4 条悬挂但不触发第 6、7 条义务的跨条分化；第 7 条首项刻画第 1 款明示显著展示义务触发，次项按第 1、2 款体系解释并入官方标准版本发布判据（不据此断定自行制作版本当然合法）。 | `art4_organ_display_iff`、`art5_venue_display_iff`、`art6_seal_duty_iff`、`art7_website_display_iff`、`art4_vs_art6_art7_township_government_differentiation` |
| 8 | 四类应当印有国徽图案的文书与出版物，突出第（二）项须同时具备“以职务名义”且“对外使用”前提。 | `art8_document_print_iff`、`art8_item2_requires_official_capacity` |
| 9–10 | 主权标志物与中国人民银行法定货币许可；三类证件证照、国家机关与武装力量徽章将国徽图案**作为核心图案**（不含仅作边饰等非核心用途）及公民在庄重场合佩戴国徽徽章许可。 | `art9_permitted_iff`、`art10_permitted_iff` |
| 11–12 | 外事与驻外机构对外使用须经外交部规定并报国务院批准两步程序；法定范围外使用须由全国人大常委会办公厅或国务院办公厅“会同有关主管部门”规定，单方决定不足。 | `art11_two_stage_approval_iff`、`art12_extra_scope_iff`、`art12_unilateral_office_insufficient` |
| 13、15、17 | 四项禁止用途；中小学与新闻媒体各自的双项教育宣传职责；全国/地方统筹、市场监管部门管制作销售、县级政府确定部门管悬挂使用收回的四项监管分工。 | `art13_prohibited_iff`、`art15_education_media_iff`、`art17_supervision_division_iff` |
| 18–19 | 公共场合故意侮辱国徽的刑责与公安机关 15 日以下拘留全称分流及 14/15/16 日边界；精确区分第 19 条保留的原施行日 1991-10-01 与 2020 年修正决定施行日 2021-01-01。 | `art18_route_iff`、`art18_detention_edges`、`art18_detention_limit_iff`、`art19_dual_commencement_boundaries`、`art19_commencement_iff` |

#### 使用国徽图案的规定，如何核实制定和施行程序？

[《中华人民共和国国徽法》第十一、十二条](https://www.hmo.gov.cn/2026/08/21/ARTIcweIaSA4Pt2D4pYwzCkW260821.shtml)各一款，2020-10-17 第二次修正，[修正决定自 2021-01-01 施行](https://www.court.gov.cn/xinshidai/xiangqing/263741.html)。

第十一条的 `art11ImplementationModel` 核查同一办法，涵盖外事活动和国家驻外使馆、领馆以及其他外交代表机构对外使用国徽图案的情形。已发生的批准和施行分别用同一时间轴上的闭区间表示。模型考察两个区间内的全部时点组合。只知同日时，应保留日内先后的可能，不能把日期相同录成时点相同。

第十二条的 `art12JointRecordModel` 针对同一范围外悬挂国徽或使用国徽图案的需要，按制定行为归集证据。多份材料可以共同证明同一行为。甲件规定的办公厅牵头事实与乙件规定的主管部门会同事实不能拼成一次联合制定。

| 条款 | 核查条件与结果 | 证明 (`CnLaw.Semantics.Constitutional.NationalEmblem.PermittedUseProhibitionsAndLiability.*`) |
| --- | --- | --- |
| 11 | 所有可能时点组合均为先批准后施行，顺序才成立。没有一种组合符合则否定。两种结果都有可能、缺少区间或上下界颠倒时，顺序未定。 | `art11_order_all_times`、`art11_order_unresolved` |
| 11 | 适用范围、外交部规定、报国务院批准和施行顺序须全部成立，任一被否定即不满足。其余事实成立时，刻度 5 批准、6 施行符合顺序，两者确定同在 5 则不符合，两者都只知在 [4, 6] 内则未定。 | `art11_implementation_iff`、`art11_timing_examples` |
| 12 | 找到一件适用于该需要、由全国人大常委会办公厅或者国务院办公厅会同有关主管部门作出的规定即可肯定。只有查全且逐件排除，才能否定存在该程序依据。 | `art12_same_record_iff` |
| 12 | 同一需要的候选来源分两批查找，每个制定行为的材料先归在一起。合并后有一批肯定即肯定，两批均否定才否定，其余待核。甲件只证实办公厅牵头、乙件只证实会同，其余要件缺证，即使查全仍待核。 | `art12_merge_searches` |
| 12 | 未找到合格记录时，尚未确认查全或仍有未决候选，结论待核。甲乙两件分别被排除时，清单完整则否定，清单不全则待核。 | `art12_search_pending_iff`、`art12_record_examples` |

适用范围、制定行为同一性、主管部门资格及是否查全由审查者核实。两项核查均不授予个案许可，也不排除第十三条禁用事由。下列命令检查 `art11p1Projection`、`art12p1Projection` 对应的原文记录 `i_17`、`i_18`。算例随模块编译验证。

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_021 --articles 11 12
```

**国徽法逐条原文—规则机器核验（NormVerify）状态**：三个国徽法模块（`Display`、`OfficialDisplayAndSeals`、`PermittedUseProhibitionsAndLiability`）均已统一法源版别键为权威修正日 `2020-10-17`，并通过单法分片 `scripts/norm_verify_registrations/cn_02_021.json` 接入固定官方全文（19 条正式条文及 1950 年附件 1）。全法 19 条全部实现 100% 实质字符逐字映射，28/31 条上游忠实记录通过类型化 `@[norm_projection]` 核验（第 1–3、7、9、11–12、14–15、17–19 条共 12 条达到整条完整覆盖；第 4–5、10、13 条共 4 条全部抽取记录通过核验，因上游引句截断编号子项而诚实保持部分覆盖）。对 3 条存在上游抽取失真的记录（第 6 条 `i_8` 与第 8 条 `i_11` 主体字段在 160 字处发生句中/词中截断并遗漏后项，第 16 条第 2 款 `i_25` 将“应当”误抽为 `.permission`/“可以”），仅保留完整逐字原文映射而不伪造投影，留待上游重抽复核。

### 三、《中华人民共和国国歌法》（`cn_02_042`，2017-10-01 施行）

既有专题 [`national-anthem.md`](national-anthem.md) 已覆盖第 4、6、10 条；本次新增模块补齐其余全部 13 条（全法 16/16 条）：

- [`EtiquetteBroadcastAndLiability.lean`](../../../CnLaw/Semantics/Constitutional/NationalAnthem/EtiquetteBroadcastAndLiability.lean)（第 1–3、5、7–9、11–16 条）

| 条款 | 核查焦点与关键边界 | 证明 (`CnLaw.Semantics.Constitutional.NationalAnthem.*`) |
| --- | --- | --- |
| 1–3、5 | 立法目的与宪法依据；《义勇军进行曲》唯一法定身份；一切公民和组织尊重与维护尊严义务；适宜场合倡导奏唱（区别于第 4 条强制义务）。 | `art1_purpose_iff`、`art2_anthem_identity_cases`、`art3_respect_duty_iff`、`art5_advocated_iff` |
| 7–9 | 奏唱时在场人员肃立、举止庄重与不得有不尊重行为三项并发义务；直接或变相用于商标/商业广告、私人丧事等不适宜场合、公共场所背景音乐等禁区；外交部与中央军委各自专属特别规则制定权。 | `art7_etiquette_iff`、`art8_prohibited_use_iff`、`art9_special_authority_iff` |
| 11–14 | 中小学四项教学职责与新闻媒体双项宣传职责；第 13 条重要法定节日按时点播放全称限定于中央与省级广播电视台（地市/县级台不触发本条强制义务）；第 14 条县级以上政府及其有关部门在各自职责范围内监管。 | `art11_school_education_iff`、`art12_media_publicity_iff`、`art13_broadcast_tier_boundary`、`art13_broadcast_duty_iff`、`art14_supervision_iff` |
| 15–16 | 公共场合故意篡改词谱、歪曲贬损奏唱或其他侮辱行为的公安机关警告或 1–15 日拘留全称三态刻画（14/15/16 日边界）及构成犯罪转致刑责；2017-10-01 施行时间边界。 | `art15_insult_sanction_iff`、`art15_sanction_edges`、`art15_detention_limit_iff`、`art16_commencement_boundaries`、`art16_in_force_iff` |

### 四、《中华人民共和国国旗法》（`cn_02_018`，2020-10-17 第二次修正，2021-01-01 施行）

既有专题 [`national-flag.md`](national-flag.md)（第 6、7、13、14 条）与 [`national-flag-display.md`](national-flag-display.md)（第 5、15–20、23 条）已覆盖 12 条；本次新增模块补齐其余全部 12 条（全法 24/24 条）：

- [`SpecificationsAuthorityAndGovernance.lean`](../../../CnLaw/Semantics/Constitutional/NationalFlag/SpecificationsAuthorityAndGovernance.lean)（第 1–4、8–12、21–22、24 条）

| 条款 | 核查焦点与关键边界 | 证明 (`CnLaw.Semantics.Constitutional.NationalFlag.*`) |
| --- | --- | --- |
| 1–4 | 立法目的与宪法依据；五星红旗及第 2 条第 2 款转致的 1949 年附《国旗制法说明》（一）大星 3/10、小星 1/10 旗高外接圆直径全称三态比例刻画（仓内随末条归档于存储段位 `24/4`）；第 3 条第 1 款转致的附《国旗制法说明》（三）五种法定通用公分尺度（288×192、240×160、192×128、144×96、96×64，仓内存储段位 `24/7`）与严格 `2 * 长 = 3 * 高` 等比判定（缺失或零边为未定，非标准且违背比例明确返回否定），并保留第 2 款旗杆环境适应性独立性；每个公民和组织尊重爱护义务。 | `art1_purpose_iff`、`art2_making_iff`、`art24_star_geometry_boundaries`、`art24_star_geometry_iff`、`art24_all_standard_sizes_exact_three_to_two`、`art3_raw_dimensions_spec`、`art3_flag_size_and_ratio_boundaries`、`art3_flag_size_and_proportion_iff`、`art4_respect_duty_iff` |
| 8–9 | 五类重大/大型活动许可升挂（非强制义务）；公民与组织适宜场合倡导使用，网络使用须同时遵守网络管理规定且不得损害国旗尊严，标准版本发布于中国人大网和中国政府网。 | `art8_permitted_display_iff`、`art9_usage_iff` |
| 10–12 | 外交部规定外交及驻外机构办法；中央军委规定解放军和武警部队办法；第 12 条三类船舶办法严格一一归属国务院交通、公安、应急管理三个主管部门。 | `art10_diplomatic_rule_iff`、`art11_military_rule_iff`、`art12_vessel_authority_bijection` |
| 21–22 | 中小学与新闻媒体职责；国务院办公厅与地方政府统筹、市场监管部门管制作销售（注：固定镜像 `lexifina/china-law@8cfb75cfc5` 第 22 条第 2 款文本作“制附：作”，与政府公开文本“制作”存在文本差异，模型按政府公开文本采用“制作”，不对镜像差异成因作额外推定）、县级政府确定部门管本地升挂使用收回及外交/交通/军委特别管辖监管。 | `art21_education_media_iff`、`art22_supervision_division_iff` |
| 24 | 第 24 条第 1 款（存储段位 `24/1`）精确区分原施行日 1990-10-01 与 2020 年修正决定施行日 2021-01-01；附《国旗制法说明》（一）（三）并非第 24 条第 1 款正文，虽在仓内语料中随末条归档于 `24/4` 与 `24/7`，规范出处与覆盖登记分别归属转致条款第 2 条与第 3 条。 | `art24_dual_commencement_boundaries`、`art24_commencement_iff` |

**待法学复核边界**：《国家勋章和国家荣誉称号法》第 16 条“本法施行后去世的”在施行日当天（2016-01-01）是否包含，模型保留两种未核验候选读法并留待法学专家裁断；四部法律中“必要时”“庄重的场合”“重大”“大型”等开放性标准均作为外部核定事实输入，不由模型擅自划定固定阈值。
