## 《中华人民共和国香港特别行政区基本法》全法宪制规则、中央与特区关系及跨条边界建模

分章命名空间 `CnLaw.Semantics.Constitutional.HongKongBasicLaw`。跨条模块 `CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLawDissolutionFunding`，命名空间 `CnLaw.Semantics.Constitutional.HongKongBasicLaw.DissolutionFunding`。

[《中华人民共和国香港特别行政区基本法》](https://www.npc.gov.cn/zgrdw/npc/lfzt/rlys/2008-08/21/content_1882895.htm)（`cn_02_017`）于 1990 年 4 月 4 日经第七届全国人民代表大会第三次会议通过，自 1997 年 7 月 1 日起施行，正文共 9 章 160 条。仓内核验基准锚定仓库既有规范层 `CnLawNational/N/Constitutional/S017/Part001–002.lean`、骨架层 `CnLawNational/S/Constitutional/S017/Part001–002.lean` 与固定镜像索引 `corpus/catalog/mirror_8cfb75c.json:L4116–L4123`（`path: 法律/香港特别行政区基本法`，`articles: 160`，`sha256: 15c2d4dd8a8f02ccc984a8dcf847e5394d9c42fcbfb770d96ef6af28ff38625b`；逐条全文见 `corpus/national/cn_02_017/articles/`），全部 159 条 / 249 处 `.inEdition` 引文的仓内分层核验回执详见第四节。

本专题在既有行政长官任职资格模型（`CnLaw.Semantics.Constitutional.PublicOffice.Eligibility`，已于 `data/semantic_coverage/public-office.json` 登记第 44 条）的基础上，于独立目录 `CnLaw/Semantics/Constitutional/PublicOffice/` 下按章设立八个实质语义模块与一个纯技术辅助模块 `HkBasicLawCommon.lean`，完成其余全部 159 条条文（第 1 至 43 条、第 45 至 160 条）的形式化建模与覆盖登记（本法在 `data/semantic_coverage/` 中的条号登记覆盖达到 160/160 条）。其中登记覆盖、定理形式前提与法学专家复核状态彼此独立：双候选分歧与争议解释边界均标为待法学复核，不以模型输出替代法学裁断。所有自然月/年期限均复用 `CnLaw.Kernel.TimePeriod` 精确公历运算，表决人数与比例门槛均复用 `CnLaw.VotingThreshold`，金额与百分比比例均采用整数“分”与整数交叉相乘；外部事实判断（含第 53 条第 1 款三司司长代理可履职性）采用三态 `FactStatus` 保护未决事实 `FactStatus.undetermined`，仅路径分流器与数值计数器字段（`Bool`/`Nat`）要求输入已核定的结构分类或精确数值。

### 一、模块结构与条款覆盖总览

| 模块（`CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLaw*`） | 覆盖条款 | 核心建模内容 | 代表公开定理 |
| --- | --- | --- | --- |
| `GeneralAndCentralRelations` | 第 1 至 23 条 | 不可分离地位、高度自治四权授权、行政立法组成、五十年不变精确公历区间（`1997-07-01` 至 `2047-06-30`）、原有法律五类渊源保留与两项例外、中央管理外交防务与驻军不干预及应请求经中央批准并奉军委命令依法协助、特区立法备案与全国人大常委会发回权边界、附件三增减双征询与紧急状态发令、法院对国防外交国家行为无管辖权与两级证明书、中央部门与省区市不干预及拟设机构双批与已在港设立机构独立守法、第 23 条七类自行立法禁止对象 | `art5_fifty_year_exact_boundary`、`art8_retention_blocked_by_contravention_or_amendment`、`art11_art17_return_scope_asymmetry`、`art14_request_alone_without_approval_or_order_not_compliant`、`art18_annex_amendment_requires_dual_consultation_and_scope`、`art19_act_of_state_bars_jurisdiction_and_requires_two_tier_cert`、`art22_existing_office_must_obey_hk_law_independently`、`art23_all_seven_categories_required` |
| `FundamentalRights` | 第 24 至 42 条 | 六类永久性居民（连续通常居住满 7 年、未满 21 周岁边界、第（六）项按对应读法排除前五项）与非永久性居民、第 24 条第 2 款第（三）项出生时父母资格双候选分歧、永久性居民专属选举权、九项表达结社罢工自由、人身自由与绝对禁止酷刑、通讯检查公共安全/刑事追查法定程序唯一例外、持有效证件离境免特别批准（同时覆盖香港居民与在港非居民持证人并衔接第 41 条）、三类国际公约适用与权利限制“依法规定 + 不抵触公约”双闸门、“新界”原居民合法传统权益及境内非居民权利义务 | `art24_par3_timing_divergence`、`art24_cat6_excludes_prior_five_categories`、`art24_seven_year_and_under21_boundaries`、`art26_requires_permanent_resident_status`、`art28_torture_absolutely_violates_art28`、`art30_inspection_requires_statutory_ground_and_procedure`、`art31_art41_non_resident_visitor_departure_protection`、`art39_restriction_requires_both_legality_and_covenant_conformity` |
| `ChiefExecutiveAndExecutive` | 第 43、45 至 65 条 | 行政长官双重负责、当地产生与中央任命、五年任期与连任一次限制、向终审法院首席法官申报财产、十三项法定职权、法案三个月发回与全体议员三分之二再通过后一个月签署或依法按第 50 条解散、同案联立第 49/50 条一任仅限解散一次触发的二次拒签锁死定理、解散期间临时短期拨款上一财年开支上限、三种必须辞职事由、三态三司司长依次代理与六个月补选及 2005 年释法历史适用域/修改后转接、行政会议四类必征询与三类例外及不采纳多数意见记明理由、廉政公署与审计署独立性、主要官员满 15 年居港资格、政府六权、律政司刑事检察独立与对立法会四项负责 | `art46_art53_replacement_term_divergence`、`art46_art53_post_amendment_defers_to_amended_method`、`art49_three_month_and_one_month_calendar_boundaries`、`art49_art50_single_dissolution_cap_forces_signature`、`art51_direct_approval_capped_at_previous_year_level`、`art53_acting_order_and_six_month_boundary`、`art61_fifteen_year_boundary` |
| `Legislature` | 第 66 至 79 条 | 立法会组成及非中国籍/外国居留权议员不超过全体 20% 精确上限（`5 * exempt ≤ total`）、第一届两年与此后四年任期、解散后三个公历月重选、主席互选及 40 周岁与连续居港 20 年资格、主席六权（政府议案优先）、立法会十权与六阶段弹劾程序（四分之一动议→终院首席法官主持独立调查委员会→向立法会提出报告并认定证据足→全体三分之二通过报中央决定）、议员提案三项禁区与涉及政府政策书面同意四因子闸门、全体二分之一法定人数、法案签署公布生效、发言与赴会豁免及七项丧失资格事由 | `art67_twenty_percent_exact_boundary`、`art70_three_month_reelection_boundary`、`art73_impeachment_exact_quarter_and_two_thirds_thresholds`、`art73_impeachment_requires_committee_report_to_legco`、`art74_forbidden_domains_bar_even_with_ce_consent`、`art75_quorum_half_exact_boundary`、`art79_present_vs_total_two_thirds_separation` |
| `JudiciaryDistrictsAndCivilService` | 第 80 至 104 条 | 五类法院架构与因设立终审法院变化例外、终审权及邀请普通法法官、独立审判与司法豁免、陪审原则与无罪推定、独立委员会推荐任命、普通法官（不少于 3 名当地法官）与终院首席法官（不少于 5 名当地法官）免职审议庭非对称门槛、两院首席法官国籍居留资格及终院法官/高院首席法官任免须立法会同意并报常委会备案、留用及退休待遇不低于原标准、非政权性区域组织、公务人员永久性居民通则与两项例外、七项保留主要官员职级与第 61 条累加核对、外籍顾问与必要时区外合格专门技术职务路径分离、剔除外籍特权及第 104 条六类公职宣誓 | `art89_three_vs_five_tribunal_asymmetry`、`art90_non_chief_cfa_judge_exempt_from_p1_but_bound_by_p2`、`art93_below_original_standard_violates_art93`、`art61_art101_principal_official_fifteen_year_asymmetry`、`art101_outside_specialist_requires_necessity_and_qualification`、`art103_forbids_retaining_foreign_privilege`、`art104_oath_requires_lawfulness_and_both_pledges` |
| `EconomyAndFinance` | 第 105 至 123 条 | 征用财产实际价值补偿、财政独立与中央不在港征税、量入为出预算、独立低税制、港元法偿/特区政府发行权/100% 准备金精确底线/发行与准备金制度法定/政府确知与发钞银行权限、无外汇管制、自由港与法定关税例外、单独关税地区、“中国香港”名义、八大行业与环保兼顾、超越 `1997-06-30` 原有土地契约承继、`1985-05-27` 至 `1997-06-30` 批出/续期且不超 `2047-06-30` 契约不补地价及 3% 应课差饷租值精确整数年租（附与第 5 条公历边界对齐定理）、1898 年原有乡村居民父系农村土地租金冻结与成立后无续期权满期契约处理 | `art105_under_value_compensation_violates_art105`、`art106_cpg_tax_in_hksar_prohibited`、`art111_reserve_shortfall_by_one_fen_violates_full_backing`、`art111_statutory_system_and_gov_satisfaction_required`、`art120_boundary_dates`、`art5_art121_2047_calendar_alignment`、`art122_rent_increase_violates_frozen_rent_guarantee` |
| `ShippingAviationAndSocialCulture` | 第 124 至 149 条 | 航运管理、“中国香港”船舶登记、外国军用船只须中央特别许可、民航飞机登记册与外国国家航空器须中央特别许可、内地—香港往返航班中央磋商安排、涉经停内地国际航线协定中央签订、不涉内地定期航班特区经中央具体授权按续改旧约/新订协定/无既有协定临时协议三路径分立谈签与发照发证、教育政策与院校学术自由、宗教不干预与不限制合法宗教活动、专业资格评审与新专业咨询承认、八大领域民间团体资助政策保留、与内地民间/宗教团体“互不隶属、互不干涉、互相尊重”三原则及国际交往冠用“中国香港” | `art126_foreign_warship_requires_cpg_special_permission`、`art129_foreign_state_aircraft_requires_cpg_special_permission`、`art132_mainland_touching_asa_must_be_concluded_by_cpg`、`art133_mainland_route_excluded_from_hksar_asa`、`art133_provisional_excludes_existing_agreement_and_preserves_renewal`、`art141_lawful_religious_activity_cannot_be_restricted`、`art148_requires_all_three_principles` |
| `ExternalAffairsInterpretationAndAmendment` | 第 150 至 160 条 | 特区代表参加中央直接涉港外交谈判、“中国香港”八大领域单独缔约、国家为单位与非国家为单位国际组织参与规则、中国缔结国际协议征询决定适用与既有适用协议延续、特区护照/旅行证件获证资格与返回权文书记载分离及出入境管制权限与实际行使分离、外国在港领事/官方/半官方机构中央批准及三档外交承认分级（未承认国家仅限民间机构）、第 158 条常委会释法权与终审法院三要件强制提请释法及既判力保护、第 159 条全国人大专属修改权/香港提案三重同意门槛/基本法委员会研究并提出意见/既定基本方针政策永恒红线、第 160 条成立时原有法律采用、事后发现抵触可依程序改停权限与实际办理程序合规分离 | `art152_state_level_org_requires_cpg_channel`、`art153_prc_treaty_not_applicable_without_cpg_decision`、`art154_separates_eligibility_endorsement_and_authority_from_exercise`、`art157_unrecognized_state_cannot_set_official_or_semiofficial_mission`、`art158_mandatory_referral_and_res_judicata_guarantees`、`art159_committee_opinion_required_after_study`、`art160_separates_post_discovery_permission_from_unlawful_procedure` |

#### 解散后拨款与重选能否共用一个期限判断？

[第四章第51、68、70条](https://www.basiclaw.gov.hk/sc/basiclaw/chapter4.html)涉及同一次实际选出事件。假设行政长官于2024年11月30日依法解散立法会，拟于2025年2月27日批准临时短期拨款，第68条程序已核实。按模型的公历月末口径，2月26日和28日选出均合期，只有后者满足拟批准在先。改为3月1日选出，拟批准仍在先，重选已逾期。同日须查严格先后。解散是否合法、解散当日的事件顺序、适用期间其余要求和[附件二](https://www.basiclaw.gov.hk/sc/basiclaw/annex2.html)程序另核。

| 条文 | 核验对象与边界 | 定理 |
| --- | --- | --- |
| 第51条第一句 | 拒批触发申请条件，不推定已申请或仍能受理 | `application_trigger_only` |
| 第51条第二句 | 核验解散致不能批准、选出前及上一财年开支标准。旧模型另合取拒批并以可比金额上限表示标准，拒批已证且采用该标准时结果一致 | `funding_states`、`legacy_approval_factors`、`confirmed_refusal_agreement` |
| 第51、70条 | 日期无效、早于解散或缺证时，相应时间判断待核。其他必要条件已否定仍排除对应合取 | `dated_order`、`invalid_chronology`、`missing_election`、`same_day_evidence`、`election_states` |
| 第51、70条 | 固定解散日、拟批准日和程序合规，重选结果与选出前判断仍不能相互推出 | `no_deadline_substitute`、`no_order_substitute` |

跨条模块按[公布文本](https://www.basiclaw.gov.hk/sc/basiclaw/basiclaw.html)及固定全文的版别键 `1990-04-04` 绑定三处引文，另于下文分章统计之外。`requestProjection`、`approvalProjection` 分别对应 `i_84` 两项，第二项没有重述拒批。`electionProjection` 对应 `i_111`，其主体字段只列特区，立法会出现在条件与事项中。投影不裁定拒批是否必要、开支标准的法律含义、逾期效力或整条核验状态。

### 二、已用纯内核证明的七项跨条边界、结构联动与双读法分歧（待法学复核定性）

以下七项纯内核定理均忠实于基本法法定原文并参考相关全国人大常委会法律解释（1999、2005、2011、2016 年释法作为仓外参考背景尚未入库 `corpus/`；1997 年关于第 160 条处理香港原有法律的决定索引见 `corpus/catalog/mirror_8cfb75c.json:L372–L379`，`sha256: a8409a5a0a1afcb5c93556379e96e0b0b1a65e2e8e9f5fbe86188ca47e4cd64c`），不隐蔽冲突，亦不越权替代法学专家作最终定性（立法技术瑕疵、待补解释空白或立法有意制度安排）：

1. **第 24 条第 2 款第（三）项：港外出生中国籍子女之父母资格时点双候选实体分歧与缺证区分**（`art24_par3_timing_divergence`、`art24_par3_exact_disagreement_domain`、`art24_par3_decided_vs_missing_evidence_cases`）
   - 并列建立宽泛字面读法（不限定父母在子女出生时已满足第（一）或（二）项）与 1999 年 6 月 26 日全国人大常委会释法读法（子女出生时父母双方或一方须已符合第（一）或（二）项）两项 `.unverified` 候选解释；两候选 `applies` 均要求对应父母资格事实已核定（`≠ .undetermined`）。在共同适用域（两项父母资格均已核定）内，全称证出两候选给出相反结论当且仅当恰有一方为成立（`.established`）、另一方明确为否定（`.negated`），并在出生时尚未满七年、其后满七年的情形下证出非空真 `Interpretation.DisagreeOn`；当仅出生时资格证明材料缺失（`parentCat1Or2AtChildBirth = .undetermined`）而现时资格已证时，1999 释法候选不适用（不报告实体相反结论），且业务输出 `cat3Npcsc1999Standard` 保留 `.undetermined`，严格区分补证待核与实体否定，且不阻断如连续通常居港满 7 年等其他永久性居民类别（如第（二）项）独立成立；当出生时已符合时两读法同真。
2. **第 46 条与第 53 条第 2 款：行政长官任内缺位补选任期长度双候选分歧与修改后产生办法边界**（`art46_art53_replacement_term_divergence`、`art46_art53_exact_disagreement_domain`、`art46_art53_post_amendment_defers_to_amended_method`）
   - 依 2005 年 4 月 27 日全国人大常委会释法末段区分制度适用域：在 2007 年前未修改产生办法的五年任期选委会历史适用域内，并列建立第 46 条字面完整五年（60 个月）读法与 2005 年释法剩余任期读法两项 `.unverified` 候选解释，证出非空真 `Interpretation.DisagreeOn` 并全称刻画精确分歧域；若 2007 年后产生办法依法修改且未输入新办法月数，单凭旧制剩余任期规则返回 `none` 待核，不主张新制必然给出不同月数。
3. **第 49 条与第 50 条第 2 款：同案联立下“一任仅限解散一次”触发的二次拒签签署锁死及全称联合刻画**（`art49And50JointDisposition`、`art49_art50_single_dissolution_cap_forces_signature`、`art49_art50_joint_cap_and_lawful_contrasts`、`art49_art50_joint_full_tristate_spec`）
   - 将第 50 条完整合法解散资格（含实体事由、协商失败、事前征询行政会议意见及一任一次上限）与第 49 条重议后合规绑定于同一事件记录：`art49_art50_joint_full_tristate_spec` 对任意联合记录全称证出两组投影等于同案原始字段构造的独立输出，且在再通过、未签、援引解散时联合合规精确等于完整第 50 条三态解散资格（含未定）；当本任期内已行使过一次解散立法会权且立法会再以不少于全体议员三分之二多数通过发回原案时，**对任意第 50 条援引状态**（含声称援引解散、未援引及未明），联合合规成立当且仅当行政长官在一个公历月内签署公布，同时保留首次合法解散与按期签署对照。解散重选后仍拒签引发的必须辞职后果由第 52 条第（二）项另行管辖，不据此推广为全部处置。
4. **第 11 条第 2 款与第 17 条第 3 款：特区立法违背自治范围条款与全国人大常委会发回权的作用域不对称**（`art11_art17_return_scope_asymmetry`）
   - 证出仅涉及特区自治范围内条款的抵触立法虽违反第 11 条第 2 款全法不抵触红线，却不触发第 17 条第 3 款全国人大常委会限定于“中央管理事务及中央和香港特区关系条款”的发回权（体现中央备案发回与特区本地司法审查的宪制分工）。
5. **第 61 条与第 101 条第 1 款：主要官员资格之十五年连续通常居住累加核对**（`art61_art101_principal_official_fifteen_year_asymmetry`）
   - 证出无外国居留权的香港永久性居民中国公民若连续通常居住满 10 年（不足 15 年），单独检验第 101 条第 1 款保留职级国籍条件时通过，但检验第 61 条主要官员资格时失败，两条文须叠加适用。
6. **第 79 条第 6、7 项与第 73 条第 9 项：“出席会议议员三分之二”与“全体议员三分之二”表决分母分离**（`art79_present_vs_total_two_thirds_separation`）
   - 证出全体 90 名议员、出席 60 名（满足第 75 条法定人数）、赞成 40 票时，满足第 79 条第 7 项出席议员三分之二谴责除名门槛，但不满足第 73 条第 9 项全体议员三分之二（需 60 票）弹劾通过门槛。
7. **第 5 条与第 121 条：五十年不变周期与 2047 年 6 月 30 日土地契约上限的精确公历对齐**（`art5_art121_2047_calendar_alignment`）
   - 经 `Ymd.addYearsClamped? 50` 精确验证自 `1997-07-01` 起满 50 周年为 `2047-07-01`，故 `2047-06-30` 同时构成第 5 条五十年区间最后一日与第 121 条 3% 地租土地契约最高届满日，次日 `2047-07-01` 同时越出两条款上限。

### 三、版本、公历口径与既有模块隔离说明

- **版本锚点与骨架分款说明**：原有八个分章模块统一使用 `.inEdition ⟨"cn_02_017", "1997-07-01"⟩` 精确绑定施行版别与条号款次，不修改既有 `CnLaw/Semantics/Constitutional/PublicOffice/Eligibility.lean` 或 `data/semantic_coverage/public-office.json`（第 44 条继续由既有模块承接，无重复登记）。其中第 48 条在官方正文中为连续十三项列举（模型按 `paragraph "1"` 整段绑定），而仓库骨架 `CnLawNational/S/Constitutional/S017/Part001.lean` 因原文换行切分将第（四）至（十三）项归于第 2 款，两处对应同一条完整正文。
- **附件与待法学复核边界**：本专题建模范围为《香港特别行政区基本法》正文第 1 至 160 条；附件一（2010 年修正、2021 年修订）、附件二（2010 年修正、2021 年修订）与附件三全国性法律增减决定作为配套变迁规范，在相关条款的适用范围说明中保留衔接指引。另就第 48 条第（十一）项“安全和重大公共利益”系并列合取或择一满足、以及第 121 条（3% 差饷租值地租）与第 122 条（新界旧批约/丁屋原租冻结）交叉适用关系，已标注留交法学专家复核，不以局部输出替代法学裁定。

### 四、全量 159 条 / 249 处引文仓内核验回执表

经脚本对 `CnLaw/Semantics/Constitutional/PublicOffice/` 原有 9 个 `.lean` 模块逐处解析，共检出 `.inEdition ⟨"cn_02_017", "1997-07-01"⟩` 法条引文 **249 处**（覆盖全部 159 条新增条文；第 44 条保留于既有 `PublicOffice.Eligibility`）。对照仓内 `CnLawNational/N/Constitutional/S017/Part001–002.lean` 与固定镜像索引 `corpus/catalog/mirror_8cfb75c.json:L4116–L4123`（`articles: 160`，`sha256: 15c2d4dd8a8f02ccc984a8dcf847e5394d9c42fcbfb770d96ef6af28ff38625b`）的分层核验结果如下（**0 处措辞异文，0 处仓内无依据的纯镜像孤立引文**）：
- 仓内 `S017` 单条/多记录 `Norm.quote` 逐字完全一致：**213 处**（单条 191 处 + 多记录拼接 22 处）；
- 仓内 `S017` 分句/句末标点规范化后逐字一致（零措辞异文）：**6 处**（第 49、84、85、87、93、160 条）；
- 仓内 `S017` 骨架结构字段完整一致或首句/分句逐字子集匹配、完整整段/分项依托固定镜像 `8cfb75cfc5` 与[全国人大官网原文页](https://www.npc.gov.cn/zgrdw/npc/lfzt/rlys/2008-08/21/content_1882895.htm)：**30 处**（其中 8 处完整见于 `S017` 结构字段，22 处为 `S017` `Norm.quote` 逐字截断/首句或分句切分）；
- 仓内 `S017` 无匹配的纯镜像引文：**0 处**。

#### 分文件引文计数（合计 249 处）

| 模块文件 | 条款范围 | `.inEdition` 引文数 |
| --- | --- | --- |
| `HkBasicLawCommon.lean` | 共用辅助 | 0 |
| `HkBasicLawGeneralAndCentralRelations.lean` | 第 1–23 条 | 44 |
| `HkBasicLawFundamentalRights.lean` | 第 24–42 条 | 26 |
| `HkBasicLawChiefExecutiveAndExecutive.lean` | 第 43、45–65 条 | 33 |
| `HkBasicLawLegislature.lean` | 第 66–79 条 | 18 |
| `HkBasicLawJudiciaryDistrictsAndCivilService.lean` | 第 80–104 条 | 32 |
| `HkBasicLawEconomyAndFinance.lean` | 第 105–123 条 | 30 |
| `HkBasicLawShippingAviationAndSocialCulture.lean` | 第 124–149 条 | 40 |
| `HkBasicLawExternalAffairsInterpretationAndAmendment.lean` | 第 150–160 条 | 26 |
| **合计** | **159 条** | **249** |

#### 逐处引文核验回执（249 处）

> 注：下表“Lean 模块与行号”列沿用不带 `HkBasicLaw` 前缀的简写文件名，对应仓内路径为 `CnLaw/Semantics/Constitutional/PublicOffice/HkBasicLaw<简写文件名>`。

| 序号 | 条款与款次 | Lean 模块与行号 | 仓内 `S017` 基准位置 | 核验层级 |
| --- | --- | --- | --- | --- |
| 1 | 第 1 条第 1 款 | `GeneralAndCentralRelations.lean:L52` | `S017/Part001.lean:L8` (`i_0`) | 仓内逐字一致 |
| 2 | 第 2 条第 1 款 | `GeneralAndCentralRelations.lean:L77` | `S017/Part001.lean:L9` (`i_1`) | 仓内逐字一致 |
| 3 | 第 3 条第 1 款 | `GeneralAndCentralRelations.lean:L128` | `S017/Part001.lean:L10` (`i_2`) | 仓内逐字一致 |
| 4 | 第 4 条第 1 款 | `GeneralAndCentralRelations.lean:L161` | `S017/Part001.lean:L11` (`i_3`) | 仓内逐字一致 |
| 5 | 第 5 条第 1 款 | `GeneralAndCentralRelations.lean:L198` | `S017/Part001.lean:L12` (`i_4`) | 仓内逐字一致 |
| 6 | 第 6 条第 1 款 | `GeneralAndCentralRelations.lean:L246` | `S017/Part001.lean:L13` (`i_5`) | 仓内逐字一致 |
| 7 | 第 7 条第 1 款 | `GeneralAndCentralRelations.lean:L274` | `S017/Part001.lean:L14` (`i_6`) | 仓内逐字一致 |
| 8 | 第 8 条第 1 款 | `GeneralAndCentralRelations.lean:L304` | `S017/Part001.lean:L15` (`i_7`) | 仓内逐字一致 |
| 9 | 第 9 条第 1 款 | `GeneralAndCentralRelations.lean:L356` | `S017/Part001.lean:L16` (`i_8`) | 仓内逐字一致 |
| 10 | 第 10 条第 1 款 | `GeneralAndCentralRelations.lean:L387` | `S017/Part001.lean:L17` (`i_9`) | 仓内逐字一致 |
| 11 | 第 10 条第 2 款 | `GeneralAndCentralRelations.lean:L397` | `S017/Part001.lean:L18` (`i_10`) | 仓内逐字一致 |
| 12 | 第 10 条第 3 款 | `GeneralAndCentralRelations.lean:L399` | `S017/Part001.lean:L19` (`i_11`) | 仓内逐字一致 |
| 13 | 第 11 条第 1 款 | `GeneralAndCentralRelations.lean:L427` | `S017/Part001.lean:L20` (`i_12`) | 仓内逐字一致 |
| 14 | 第 11 条第 2 款 | `GeneralAndCentralRelations.lean:L436` | `S017/Part001.lean:L21` (`i_13`) | 仓内逐字一致 |
| 15 | 第 12 条第 1 款 | `GeneralAndCentralRelations.lean:L459` | `S017/Part001.lean:L22` (`i_14`) | 仓内逐字一致 |
| 16 | 第 13 条第 1 款 | `GeneralAndCentralRelations.lean:L489` | `S017/Part001.lean:L23` (`i_15`) | 仓内逐字一致 |
| 17 | 第 13 条第 2 款 | `GeneralAndCentralRelations.lean:L497` | `S017/Part001.lean:L24` (`i_16`) | 仓内逐字一致 |
| 18 | 第 13 条第 3 款 | `GeneralAndCentralRelations.lean:L499` | `S017/Part001.lean:L25` (`i_17`) | 仓内逐字一致 |
| 19 | 第 14 条第 3 款 | `GeneralAndCentralRelations.lean:L533` | `S017/Part001.lean:L26–L30` | 仓内多款拼接逐字一致 |
| 20 | 第 14 条第 1 款 | `GeneralAndCentralRelations.lean:L546` | `S017/Part001.lean:L26` (`i_18`) | 仓内逐字一致 |
| 21 | 第 14 条第 2 款 | `GeneralAndCentralRelations.lean:L548` | `S017/Part001.lean:L27` (`i_19`) | 仓内逐字一致 |
| 22 | 第 14 条第 4 款 | `GeneralAndCentralRelations.lean:L550` | `S017/Part001.lean:L29` (`i_21`) | 仓内逐字一致 |
| 23 | 第 14 条第 5 款 | `GeneralAndCentralRelations.lean:L552` | `S017/Part001.lean:L30` (`i_22`) | 仓内逐字一致 |
| 24 | 第 15 条第 1 款 | `GeneralAndCentralRelations.lean:L616` | `S017/Part001.lean:L31` (`i_23`) | 仓内逐字一致 |
| 25 | 第 16 条第 1 款 | `GeneralAndCentralRelations.lean:L639` | `S017/Part001.lean:L32` (`i_24`) | 仓内逐字一致 |
| 26 | 第 17 条第 3 款 | `GeneralAndCentralRelations.lean:L673` | `S017/Part001.lean:L33–L35` | 仓内多款拼接逐字一致 |
| 27 | 第 17 条第 1 款 | `GeneralAndCentralRelations.lean:L685` | `S017/Part001.lean:L33` (`i_25`) | 仓内逐字一致 |
| 28 | 第 17 条第 2 款 | `GeneralAndCentralRelations.lean:L687` | `S017/Part001.lean:L33–L35` | 仓内多款拼接逐字一致 |
| 29 | 第 18 条第 2 款 | `GeneralAndCentralRelations.lean:L738` | `S017/Part001.lean:L36–L39` | 仓内多款拼接逐字一致 |
| 30 | 第 18 条第 1 款 | `GeneralAndCentralRelations.lean:L751` | `S017/Part001.lean:L36` (`i_28`) | 仓内逐字一致 |
| 31 | 第 18 条第 3 款 | `GeneralAndCentralRelations.lean:L754` | `S017/Part001.lean:L38` (`i_30`) | 仓内逐字一致 |
| 32 | 第 18 条第 4 款 | `GeneralAndCentralRelations.lean:L757` | `S017/Part001.lean:L39` (`i_31`) | 仓内逐字一致 |
| 33 | 第 19 条第 3 款 | `GeneralAndCentralRelations.lean:L796` | `S017/Part001.lean:L40–L42` | 仓内多款拼接逐字一致 |
| 34 | 第 19 条第 1 款 | `GeneralAndCentralRelations.lean:L808` | `S017/Part001.lean:L40` (`i_32`) | 仓内逐字一致 |
| 35 | 第 19 条第 2 款 | `GeneralAndCentralRelations.lean:L810` | `S017/Part001.lean:L41` (`i_33`) | 仓内逐字一致 |
| 36 | 第 20 条第 1 款 | `GeneralAndCentralRelations.lean:L834` | `S017/Part001.lean:L43` (`i_35`) | 仓内逐字一致 |
| 37 | 第 21 条第 1 款 | `GeneralAndCentralRelations.lean:L862` | `S017/Part001.lean:L44` (`i_36`) | 仓内逐字一致 |
| 38 | 第 21 条第 2 款 | `GeneralAndCentralRelations.lean:L871` | `S017/Part001.lean:L45` (`i_37`) | 仓内逐字一致 |
| 39 | 第 22 条第 2 款 | `GeneralAndCentralRelations.lean:L907` | `S017/Part001.lean:L47` (`i_39`) | 仓内逐字一致 |
| 40 | 第 22 条第 1 款 | `GeneralAndCentralRelations.lean:L921` | `S017/Part001.lean:L46` (`i_38`) | 仓内逐字一致 |
| 41 | 第 22 条第 3 款 | `GeneralAndCentralRelations.lean:L924` | `S017/Part001.lean:L48` (`i_40`) | 仓内逐字一致 |
| 42 | 第 22 条第 4 款 | `GeneralAndCentralRelations.lean:L927` | `S017/Part001.lean:L49` (`i_41`) | 仓内逐字一致 |
| 43 | 第 22 条第 5 款 | `GeneralAndCentralRelations.lean:L930` | `S017/Part001.lean:L50` (`i_42`) | 仓内逐字一致 |
| 44 | 第 23 条第 1 款 | `GeneralAndCentralRelations.lean:L1004` | `S017/Part001.lean:L51` (`i_43`) | 仓内逐字一致 |
| 45 | 第 24 条第 2 款 | `FundamentalRights.lean:L70` | `S017/Part001.lean:L53` (`i_45`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 46 | 第 24 条第 1 款 | `FundamentalRights.lean:L94` | `S017/Part001.lean:L52` (`i_44`) | 仓内逐字一致 |
| 47 | 第 24 条第 3 款 | `FundamentalRights.lean:L97` | `S017/Part001.lean:L54` (`i_46`) | 仓内逐字一致 |
| 48 | 第 24 条第 4 款 | `FundamentalRights.lean:L100` | `S017/Part001.lean:L55` (`i_47`) | 仓内逐字一致 |
| 49 | 第 25 条第 1 款 | `FundamentalRights.lean:L210` | `S017/Part001.lean:L56` (`i_48`) | 仓内逐字一致 |
| 50 | 第 26 条第 1 款 | `FundamentalRights.lean:L231` | `S017/Part001.lean:L57` (`i_49`) | 仓内逐字一致 |
| 51 | 第 27 条第 1 款 | `FundamentalRights.lean:L258` | `S017/Part001.lean:L58` (`i_50`) | 仓内逐字一致 |
| 52 | 第 28 条第 2 款 | `FundamentalRights.lean:L315` | `S017/Part001.lean:L60` (`i_52`) | 仓内逐字一致 |
| 53 | 第 28 条第 1 款 | `FundamentalRights.lean:L329` | `S017/Part001.lean:L59` (`i_51`) | 仓内逐字一致 |
| 54 | 第 29 条第 1 款 | `FundamentalRights.lean:L349` | `S017/Part001.lean:L61` | 仓内多款拼接逐字一致 |
| 55 | 第 30 条第 1 款 | `FundamentalRights.lean:L374` | `S017/Part001.lean:L62` (`i_54`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 56 | 第 31 条第 1 款 | `FundamentalRights.lean:L411` | `S017/Part001.lean:L63` | 仓内多款拼接逐字一致 |
| 57 | 第 32 条第 1 款 | `FundamentalRights.lean:L445` | `S017/Part001.lean:L64` (`i_56`) | 仓内逐字一致 |
| 58 | 第 32 条第 2 款 | `FundamentalRights.lean:L454` | `S017/Part001.lean:L65` (`i_57`) | 仓内逐字一致 |
| 59 | 第 33 条第 1 款 | `FundamentalRights.lean:L478` | `S017/Part001.lean:L66` (`i_58`) | 仓内逐字一致 |
| 60 | 第 34 条第 1 款 | `FundamentalRights.lean:L500` | `S017/Part001.lean:L67` (`i_59`) | 仓内逐字一致 |
| 61 | 第 35 条第 1 款 | `FundamentalRights.lean:L525` | `S017/Part001.lean:L68` (`i_60`) | 仓内逐字一致 |
| 62 | 第 35 条第 2 款 | `FundamentalRights.lean:L535` | `S017/Part001.lean:L69` (`i_61`) | 仓内逐字一致 |
| 63 | 第 36 条第 1 款 | `FundamentalRights.lean:L561` | `S017/Part001.lean:L70` | 仓内多款拼接逐字一致 |
| 64 | 第 37 条第 1 款 | `FundamentalRights.lean:L588` | `S017/Part001.lean:L71` (`i_63`) | 仓内逐字一致 |
| 65 | 第 38 条第 1 款 | `FundamentalRights.lean:L612` | `S017/Part001.lean:L72` (`i_64`) | 仓内逐字一致 |
| 66 | 第 39 条第 1 款 | `FundamentalRights.lean:L636` | `S017/Part001.lean:L73` (`i_65`) | 仓内逐字一致 |
| 67 | 第 39 条第 2 款 | `FundamentalRights.lean:L659` | `S017/Part001.lean:L74` (`i_66`) | 仓内逐字一致 |
| 68 | 第 40 条第 1 款 | `FundamentalRights.lean:L691` | `S017/Part001.lean:L75` (`i_67`) | 仓内逐字一致 |
| 69 | 第 41 条第 1 款 | `FundamentalRights.lean:L716` | `S017/Part001.lean:L76` (`i_68`) | 仓内逐字一致 |
| 70 | 第 42 条第 1 款 | `FundamentalRights.lean:L759` | `S017/Part001.lean:L77` (`i_69`) | 仓内逐字一致 |
| 71 | 第 43 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L50` | `S017/Part001.lean:L79` (`i_71`) | 仓内逐字一致 |
| 72 | 第 43 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L58` | `S017/Part001.lean:L78` (`i_70`) | 仓内逐字一致 |
| 73 | 第 45 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L81` | `S017/Part001.lean:L81` (`i_73`) | 仓内逐字一致 |
| 74 | 第 45 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L89` | `S017/Part001.lean:L82` (`i_74`) | 仓内逐字一致 |
| 75 | 第 45 条第 3 款 | `ChiefExecutiveAndExecutive.lean:L92` | `S017/Part001.lean:L83` (`i_75`) | 仓内逐字一致 |
| 76 | 第 46 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L125` | `S017/Part001.lean:L84` (`i_76`) | 仓内逐字一致 |
| 77 | 第 47 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L158` | `S017/Part001.lean:L86` (`i_78`) | 仓内逐字一致 |
| 78 | 第 47 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L166` | `S017/Part001.lean:L85` (`i_77`) | 仓内逐字一致 |
| 79 | 第 48 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L196` | `S017/Part001.lean:L87` (`i_79`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 80 | 第 49 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L284` | `S017/Part001.lean:L89` (`i_81`) | 仓内分句标点规范化一致（零异文） |
| 81 | 第 50 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L333` | `S017/Part001.lean:L90` (`i_82`) | 仓内逐字一致 |
| 82 | 第 50 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L345` | `S017/Part001.lean:L90–L91` | 仓内多款拼接逐字一致 |
| 83 | 第 51 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L511` | `S017/Part001.lean:L92` (`i_84`) | 同款两句拼接逐字一致 |
| 84 | 第 52 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L538` | `S017/Part001.lean:L93` (`i_85`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 85 | 第 53 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L594` | `S017/Part001.lean:L94` (`i_86`) | 仓内逐字一致 |
| 86 | 第 53 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L629` | `S017/Part001.lean:L94–L95` | 仓内多款拼接逐字一致 |
| 87 | 第 54 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L767` | `S017/Part001.lean:L96` (`i_88`) | 仓内逐字一致 |
| 88 | 第 55 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L793` | `S017/Part001.lean:L97–L99` | 仓内多款拼接逐字一致 |
| 89 | 第 55 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L802` | `S017/Part001.lean:L98` (`i_90`) | 仓内逐字一致 |
| 90 | 第 55 条第 3 款 | `ChiefExecutiveAndExecutive.lean:L805` | `S017/Part001.lean:L99` (`i_91`) | 仓内逐字一致 |
| 91 | 第 56 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L836` | `S017/Part001.lean:L101` (`i_93`) | 仓内逐字一致 |
| 92 | 第 56 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L847` | `S017/Part001.lean:L100` (`i_92`) | 仓内逐字一致 |
| 93 | 第 56 条第 3 款 | `ChiefExecutiveAndExecutive.lean:L849` | `S017/Part001.lean:L102` (`i_94`) | 仓内逐字一致 |
| 94 | 第 57 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L874` | `S017/Part001.lean:L103` (`i_95`) | 仓内逐字一致 |
| 95 | 第 58 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L897` | `S017/Part001.lean:L104` (`i_96`) | 仓内逐字一致 |
| 96 | 第 59 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L921` | `S017/Part001.lean:L105` (`i_97`) | 仓内逐字一致 |
| 97 | 第 60 条第 2 款 | `ChiefExecutiveAndExecutive.lean:L944` | `S017/Part001.lean:L107` (`i_99`) | 仓内逐字一致 |
| 98 | 第 60 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L952` | `S017/Part001.lean:L106` (`i_98`) | 仓内逐字一致 |
| 99 | 第 61 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L977` | `S017/Part001.lean:L108` (`i_100`) | 仓内逐字一致 |
| 100 | 第 62 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L1003` | `S017/Part001.lean:L109` (`i_101`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 101 | 第 63 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L1055` | `S017/Part001.lean:L110` (`i_102`) | 仓内逐字一致 |
| 102 | 第 64 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L1080` | `S017/Part001.lean:L111` (`i_103`) | 仓内逐字一致 |
| 103 | 第 65 条第 1 款 | `ChiefExecutiveAndExecutive.lean:L1103` | `S017/Part001.lean:L112` (`i_104`) | 仓内逐字一致 |
| 104 | 第 66 条第 1 款 | `Legislature.lean:L64` | `S017/Part001.lean:L113` (`i_105`) | 仓内逐字一致 |
| 105 | 第 67 条第 1 款 | `Legislature.lean:L89` | `S017/Part001.lean:L114` | 仓内多款拼接逐字一致 |
| 106 | 第 68 条第 1 款 | `Legislature.lean:L116` | `S017/Part001.lean:L115` (`i_107`) | 仓内逐字一致 |
| 107 | 第 68 条第 2 款 | `Legislature.lean:L122` | `S017/Part001.lean:L116` (`i_108`) | 仓内逐字一致 |
| 108 | 第 68 条第 3 款 | `Legislature.lean:L125` | `S017/Part001.lean:L117` (`i_109`) | 仓内逐字一致 |
| 109 | 第 69 条第 1 款 | `Legislature.lean:L143` | `S017/Part001.lean:L118` (`i_110`) | 仓内逐字一致 |
| 110 | 第 70 条第 1 款 | `Legislature.lean:L175` | `S017/Part001.lean:L119` (`i_111`) | 仓内逐字一致 |
| 111 | 第 71 条第 2 款 | `Legislature.lean:L202` | `S017/Part001.lean:L121` (`i_113`) | 仓内逐字一致 |
| 112 | 第 71 条第 1 款 | `Legislature.lean:L211` | `S017/Part001.lean:L120` (`i_112`) | 仓内逐字一致 |
| 113 | 第 72 条第 1 款 | `Legislature.lean:L236` | `S017/Part001.lean:L122` (`i_114`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 114 | 第 73 条第 1 款 | `Legislature.lean:L298` | `S017/Part001.lean:L123` (`i_115`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 115 | 第 74 条第 1 款 | `Legislature.lean:L392` | `S017/Part001.lean:L124` (`i_116`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 116 | 第 75 条第 1 款 | `Legislature.lean:L433` | `S017/Part001.lean:L125` (`i_117`) | 仓内逐字一致 |
| 117 | 第 75 条第 2 款 | `Legislature.lean:L445` | `S017/Part001.lean:L126` (`i_118`) | 仓内逐字一致 |
| 118 | 第 76 条第 1 款 | `Legislature.lean:L465` | `S017/Part001.lean:L127` (`i_119`) | 仓内逐字一致 |
| 119 | 第 77 条第 1 款 | `Legislature.lean:L489` | `S017/Part001.lean:L128` (`i_120`) | 仓内逐字一致 |
| 120 | 第 78 条第 1 款 | `Legislature.lean:L510` | `S017/Part001.lean:L129` (`i_121`) | 仓内逐字一致 |
| 121 | 第 79 条第 1 款 | `Legislature.lean:L537` | `S017/Part001.lean:L130` (`i_122`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 122 | 第 80 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L48` | `S017/Part001.lean:L131` (`i_123`) | 仓内逐字一致 |
| 123 | 第 81 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L71` | `S017/Part001.lean:L132–L133` | 仓内多款拼接逐字一致 |
| 124 | 第 81 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L96` | `S017/Part001.lean:L133` (`i_125`) | 仓内逐字一致 |
| 125 | 第 82 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L129` | `S017/Part001.lean:L134` | 仓内多款拼接逐字一致 |
| 126 | 第 83 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L154` | `S017/Part001.lean:L135` (`i_127`) | 仓内逐字一致 |
| 127 | 第 84 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L174` | `S017/Part002.lean:L8` (`i_128`) | 仓内分句标点规范化一致（零异文） |
| 128 | 第 85 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L201` | `S017/Part002.lean:L9` (`i_129`) | 仓内分句标点规范化一致（零异文） |
| 129 | 第 86 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L222` | `S017/Part002.lean:L10` (`i_130`) | 仓内逐字一致 |
| 130 | 第 87 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L244` | `S017/Part002.lean:L12` (`i_132`) | 仓内分句标点规范化一致（零异文） |
| 131 | 第 87 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L254` | `S017/Part002.lean:L11` (`i_131`) | 仓内逐字一致 |
| 132 | 第 88 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L278` | `S017/Part002.lean:L13` (`i_133`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 133 | 第 89 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L306` | `S017/Part002.lean:L14` (`i_134`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 134 | 第 89 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L318` | `S017/Part002.lean:L15` (`i_135`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 135 | 第 90 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L350` | `S017/Part002.lean:L17` (`i_137`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 136 | 第 90 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L366` | `S017/Part002.lean:L16` (`i_136`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 137 | 第 91 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L392` | `S017/Part002.lean:L18` (`i_138`) | 仓内逐字一致 |
| 138 | 第 92 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L414` | `S017/Part002.lean:L19` (`i_139`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 139 | 第 93 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L442` | `S017/Part002.lean:L20` (`i_140`) | 仓内分句标点规范化一致（零异文） |
| 140 | 第 93 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L454` | `S017/Part002.lean:L21` (`i_141`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 141 | 第 94 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L477` | `S017/Part002.lean:L22` (`i_142`) | 仓内逐字一致 |
| 142 | 第 95 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L501` | `S017/Part002.lean:L23` (`i_143`) | 仓内逐字一致 |
| 143 | 第 96 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L526` | `S017/Part002.lean:L24` (`i_144`) | 仓内逐字一致 |
| 144 | 第 97 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L553` | `S017/Part002.lean:L25` (`i_145`) | 仓内逐字一致 |
| 145 | 第 98 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L574` | `S017/Part002.lean:L26` (`i_146`) | 仓内逐字一致 |
| 146 | 第 99 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L598` | `S017/Part002.lean:L27` (`i_147`) | 仓内逐字一致 |
| 147 | 第 99 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L608` | `S017/Part002.lean:L28` (`i_148`) | 仓内逐字一致 |
| 148 | 第 100 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L629` | `S017/Part002.lean:L29` (`i_149`) | 仓内逐字一致 |
| 149 | 第 101 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L659` | `S017/Part002.lean:L30` (`i_150`) | 仓内逐字一致 |
| 150 | 第 101 条第 2 款 | `JudiciaryDistrictsAndCivilService.lean:L687` | `S017/Part002.lean:L31` (`i_151`) | 仓内逐字一致 |
| 151 | 第 102 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L778` | `S017/Part002.lean:L32` (`i_152`) | 仓内逐字一致 |
| 152 | 第 103 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L804` | `S017/Part002.lean:L33` (`i_153`) | 仓内逐字一致 |
| 153 | 第 104 条第 1 款 | `JudiciaryDistrictsAndCivilService.lean:L831` | `S017/Part002.lean:L34` (`i_154`) | 仓内逐字一致 |
| 154 | 第 105 条第 2 款 | `EconomyAndFinance.lean:L53` | `S017/Part002.lean:L36` (`i_156`) | 仓内逐字一致 |
| 155 | 第 105 条第 1 款 | `EconomyAndFinance.lean:L65` | `S017/Part002.lean:L35` (`i_155`) | 仓内逐字一致 |
| 156 | 第 105 条第 3 款 | `EconomyAndFinance.lean:L68` | `S017/Part002.lean:L37` (`i_157`) | 仓内逐字一致 |
| 157 | 第 106 条第 2 款 | `EconomyAndFinance.lean:L92` | `S017/Part002.lean:L39` (`i_159`) | 仓内逐字一致 |
| 158 | 第 106 条第 1 款 | `EconomyAndFinance.lean:L100` | `S017/Part002.lean:L38` (`i_158`) | 仓内逐字一致 |
| 159 | 第 106 条第 3 款 | `EconomyAndFinance.lean:L102` | `S017/Part002.lean:L40` (`i_160`) | 仓内逐字一致 |
| 160 | 第 107 条第 1 款 | `EconomyAndFinance.lean:L122` | `S017/Part002.lean:L41` (`i_161`) | 仓内逐字一致 |
| 161 | 第 108 条第 2 款 | `EconomyAndFinance.lean:L146` | `S017/Part002.lean:L43` (`i_163`) | 仓内逐字一致 |
| 162 | 第 108 条第 1 款 | `EconomyAndFinance.lean:L154` | `S017/Part002.lean:L42` (`i_162`) | 仓内逐字一致 |
| 163 | 第 109 条第 1 款 | `EconomyAndFinance.lean:L175` | `S017/Part002.lean:L44` (`i_164`) | 仓内逐字一致 |
| 164 | 第 110 条第 2 款 | `EconomyAndFinance.lean:L200` | `S017/Part002.lean:L46` (`i_166`) | 仓内逐字一致 |
| 165 | 第 110 条第 1 款 | `EconomyAndFinance.lean:L210` | `S017/Part002.lean:L45` (`i_165`) | 仓内逐字一致 |
| 166 | 第 111 条第 2 款 | `EconomyAndFinance.lean:L245` | `S017/Part002.lean:L47–L49` | 仓内多款拼接逐字一致 |
| 167 | 第 111 条第 1 款 | `EconomyAndFinance.lean:L259` | `S017/Part002.lean:L47` (`i_167`) | 仓内逐字一致 |
| 168 | 第 111 条第 3 款 | `EconomyAndFinance.lean:L261` | `S017/Part002.lean:L49` (`i_169`) | 仓内逐字一致 |
| 169 | 第 112 条第 1 款 | `EconomyAndFinance.lean:L303` | `S017/Part002.lean:L50` (`i_170`) | 仓内逐字一致 |
| 170 | 第 112 条第 2 款 | `EconomyAndFinance.lean:L311` | `S017/Part002.lean:L51` (`i_171`) | 仓内逐字一致 |
| 171 | 第 113 条第 1 款 | `EconomyAndFinance.lean:L330` | `S017/Part002.lean:L52` (`i_172`) | 仓内逐字一致 |
| 172 | 第 114 条第 1 款 | `EconomyAndFinance.lean:L352` | `S017/Part002.lean:L53` (`i_173`) | 仓内逐字一致 |
| 173 | 第 115 条第 1 款 | `EconomyAndFinance.lean:L376` | `S017/Part002.lean:L54` (`i_174`) | 仓内逐字一致 |
| 174 | 第 116 条第 1 款 | `EconomyAndFinance.lean:L401` | `S017/Part002.lean:L55` (`i_175`) | 仓内逐字一致 |
| 175 | 第 116 条第 2 款 | `EconomyAndFinance.lean:L408` | `S017/Part002.lean:L56` (`i_176`) | 仓内逐字一致 |
| 176 | 第 116 条第 3 款 | `EconomyAndFinance.lean:L411` | `S017/Part002.lean:L57` (`i_177`) | 仓内逐字一致 |
| 177 | 第 117 条第 1 款 | `EconomyAndFinance.lean:L432` | `S017/Part002.lean:L58` (`i_178`) | 仓内逐字一致 |
| 178 | 第 118 条第 1 款 | `EconomyAndFinance.lean:L453` | `S017/Part002.lean:L59` (`i_179`) | 仓内逐字一致 |
| 179 | 第 119 条第 1 款 | `EconomyAndFinance.lean:L482` | `S017/Part002.lean:L60` (`i_180`) | 仓内逐字一致 |
| 180 | 第 120 条第 1 款 | `EconomyAndFinance.lean:L541` | `S017/Part002.lean:L61` (`i_181`) | 仓内逐字一致 |
| 181 | 第 121 条第 1 款 | `EconomyAndFinance.lean:L582` | `S017/Part002.lean:L62` (`i_182`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 182 | 第 122 条第 1 款 | `EconomyAndFinance.lean:L634` | `S017/Part002.lean:L63` (`i_183`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 183 | 第 123 条第 1 款 | `EconomyAndFinance.lean:L670` | `S017/Part002.lean:L64` (`i_184`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 184 | 第 124 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L43` | `S017/Part002.lean:L65` (`i_185`) | 仓内逐字一致 |
| 185 | 第 124 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L50` | `S017/Part002.lean:L66` (`i_186`) | 仓内逐字一致 |
| 186 | 第 125 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L71` | `S017/Part002.lean:L67` (`i_187`) | 仓内逐字一致 |
| 187 | 第 126 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L95` | `S017/Part002.lean:L68` (`i_188`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 188 | 第 127 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L120` | `S017/Part002.lean:L69` (`i_189`) | 仓内逐字一致 |
| 189 | 第 128 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L142` | `S017/Part002.lean:L70` (`i_190`) | 仓内逐字一致 |
| 190 | 第 129 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L165` | `S017/Part002.lean:L72` (`i_192`) | 仓内逐字一致 |
| 191 | 第 129 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L174` | `S017/Part002.lean:L71` (`i_191`) | 仓内逐字一致 |
| 192 | 第 130 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L196` | `S017/Part002.lean:L73` (`i_193`) | 仓内逐字一致 |
| 193 | 第 131 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L220` | `S017/Part002.lean:L74` (`i_194`) | 仓内逐字一致 |
| 194 | 第 132 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L246` | `S017/Part002.lean:L75` (`i_195`) | 仓内逐字一致 |
| 195 | 第 132 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L255` | `S017/Part002.lean:L76` (`i_196`) | 仓内逐字一致 |
| 196 | 第 132 条第 3 款 | `ShippingAviationAndSocialCulture.lean:L258` | `S017/Part002.lean:L77` (`i_197`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 197 | 第 133 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L280` | `S017/Part002.lean:L78` (`i_198`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 198 | 第 133 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L287` | `S017/Part002.lean:L79` (`i_199`) | 仓内逐字一致 |
| 199 | 第 134 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L364` | `S017/Part002.lean:L80` (`i_200`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 200 | 第 135 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L390` | `S017/Part002.lean:L81` (`i_201`) | 仓内逐字一致 |
| 201 | 第 136 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L415` | `S017/Part002.lean:L82` (`i_202`) | 仓内逐字一致 |
| 202 | 第 136 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L424` | `S017/Part002.lean:L83` (`i_203`) | 仓内逐字一致 |
| 203 | 第 137 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L448` | `S017/Part002.lean:L84` (`i_204`) | 仓内逐字一致 |
| 204 | 第 137 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L458` | `S017/Part002.lean:L85` (`i_205`) | 仓内逐字一致 |
| 205 | 第 138 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L479` | `S017/Part002.lean:L86` | 仓内多款拼接逐字一致 |
| 206 | 第 139 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L502` | `S017/Part002.lean:L87` (`i_207`) | 仓内逐字一致 |
| 207 | 第 139 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L510` | `S017/Part002.lean:L88` (`i_208`) | 仓内逐字一致 |
| 208 | 第 140 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L531` | `S017/Part002.lean:L89` (`i_209`) | 仓内逐字一致 |
| 209 | 第 141 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L554` | `S017/Part002.lean:L90` (`i_210`) | 仓内逐字一致 |
| 210 | 第 141 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L565` | `S017/Part002.lean:L91` (`i_211`) | 仓内逐字一致 |
| 211 | 第 141 条第 3 款 | `ShippingAviationAndSocialCulture.lean:L568` | `S017/Part002.lean:L92` (`i_212`) | 仓内逐字一致 |
| 212 | 第 141 条第 4 款 | `ShippingAviationAndSocialCulture.lean:L571` | `S017/Part002.lean:L93` (`i_213`) | 仓内逐字一致 |
| 213 | 第 142 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L596` | `S017/Part002.lean:L94` (`i_214`) | 仓内逐字一致 |
| 214 | 第 142 条第 2 款 | `ShippingAviationAndSocialCulture.lean:L606` | `S017/Part002.lean:L95` (`i_215`) | 仓内逐字一致 |
| 215 | 第 142 条第 3 款 | `ShippingAviationAndSocialCulture.lean:L609` | `S017/Part002.lean:L96` (`i_216`) | 仓内逐字一致 |
| 216 | 第 142 条第 4 款 | `ShippingAviationAndSocialCulture.lean:L612` | `S017/Part002.lean:L97` (`i_217`) | 仓内逐字一致 |
| 217 | 第 143 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L633` | `S017/Part002.lean:L98` | 仓内多款拼接逐字一致 |
| 218 | 第 144 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L654` | `S017/Part002.lean:L99` | 仓内多款拼接逐字一致 |
| 219 | 第 145 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L677` | `S017/Part002.lean:L100` (`i_220`) | 仓内逐字一致 |
| 220 | 第 146 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L701` | `S017/Part002.lean:L101` (`i_221`) | 仓内逐字一致 |
| 221 | 第 147 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L725` | `S017/Part002.lean:L102` (`i_222`) | 仓内逐字一致 |
| 222 | 第 148 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L746` | `S017/Part002.lean:L103` (`i_223`) | 仓内骨架结构字段一致 + 固定镜像 `8cfb75cfc5` |
| 223 | 第 149 条第 1 款 | `ShippingAviationAndSocialCulture.lean:L769` | `S017/Part002.lean:L104` (`i_224`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 224 | 第 150 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L52` | `S017/Part002.lean:L105` (`i_225`) | 仓内逐字一致 |
| 225 | 第 151 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L80` | `S017/Part002.lean:L106` (`i_226`) | 仓内逐字一致 |
| 226 | 第 152 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L131` | `S017/Part002.lean:L107` (`i_227`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 227 | 第 152 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L143` | `S017/Part002.lean:L108` (`i_228`) | 仓内逐字一致 |
| 228 | 第 152 条第 3 款 | `ExternalAffairsInterpretationAndAmendment.lean:L146` | `S017/Part002.lean:L109` (`i_229`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 229 | 第 152 条第 4 款 | `ExternalAffairsInterpretationAndAmendment.lean:L149` | `S017/Part002.lean:L110` (`i_230`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 230 | 第 153 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L172` | `S017/Part002.lean:L111` (`i_231`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 231 | 第 153 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L183` | `S017/Part002.lean:L111–L112` | 仓内多款拼接逐字一致 |
| 232 | 第 154 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L215` | `S017/Part002.lean:L113–L114` | 仓内多款拼接逐字一致 |
| 233 | 第 154 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L228` | `S017/Part002.lean:L114` (`i_234`) | 仓内逐字一致 |
| 234 | 第 155 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L263` | `S017/Part002.lean:L115` (`i_235`) | 仓内逐字一致 |
| 235 | 第 156 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L286` | `S017/Part002.lean:L116` (`i_236`) | 仓内逐字一致 |
| 236 | 第 157 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L310` | `S017/Part002.lean:L118` (`i_238`) | 仓内逐字一致 |
| 237 | 第 157 条第 3 款 | `ExternalAffairsInterpretationAndAmendment.lean:L317` | `S017/Part002.lean:L119` (`i_239`) | 仓内逐字一致 |
| 238 | 第 157 条第 4 款 | `ExternalAffairsInterpretationAndAmendment.lean:L320` | `S017/Part002.lean:L120` (`i_240`) | 仓内逐字一致 |
| 239 | 第 157 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L342` | `S017/Part002.lean:L117` (`i_237`) | 仓内逐字一致 |
| 240 | 第 158 条第 3 款 | `ExternalAffairsInterpretationAndAmendment.lean:L389` | `S017/Part002.lean:L123` (`i_243`) | 仓内骨架截断/首句一致 + 固定镜像 `8cfb75cfc5` |
| 241 | 第 158 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L407` | `S017/Part002.lean:L121` (`i_241`) | 仓内逐字一致 |
| 242 | 第 158 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L409` | `S017/Part002.lean:L122` (`i_242`) | 仓内逐字一致 |
| 243 | 第 158 条第 4 款 | `ExternalAffairsInterpretationAndAmendment.lean:L412` | `S017/Part002.lean:L124` (`i_244`) | 仓内逐字一致 |
| 244 | 第 159 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L438` | `S017/Part002.lean:L125–L128` | 仓内多款拼接逐字一致 |
| 245 | 第 159 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L478` | `S017/Part002.lean:L125` (`i_245`) | 仓内逐字一致 |
| 246 | 第 159 条第 3 款 | `ExternalAffairsInterpretationAndAmendment.lean:L502` | `S017/Part002.lean:L127` (`i_247`) | 仓内逐字一致 |
| 247 | 第 159 条第 4 款 | `ExternalAffairsInterpretationAndAmendment.lean:L505` | `S017/Part002.lean:L128` (`i_248`) | 仓内逐字一致 |
| 248 | 第 160 条第 1 款 | `ExternalAffairsInterpretationAndAmendment.lean:L569` | `S017/Part002.lean:L129` (`i_249`) | 仓内分句标点规范化一致（零异文） |
| 249 | 第 160 条第 2 款 | `ExternalAffairsInterpretationAndAmendment.lean:L582` | `S017/Part002.lean:L130` (`i_250`) | 仓内逐字一致 |

### 五、分章登记定理补表

下表补列第一节代表定理之外的分章登记项。定理名省略共同前缀 `CnLaw.Semantics.Constitutional.HongKongBasicLaw`，首段对应第一节的模块简称。行号指向定理声明，法条引文位置见第四节。

| 条文 | 核验主题 | 声明行号 | 定理 |
| --- | --- | --- | --- |
| 第 1 条 | 不可分离原则 | L61 | `GeneralAndCentralRelations.art1_separation_violates_inalienability` |
| 第 2 条 | 高度自治授权 | L106 | `GeneralAndCentralRelations.art2_autonomy_requires_npc_authorization_and_basic_law` |
| 第 3 条 | 行政立法机关组成 | L138 | `GeneralAndCentralRelations.art3_executive_or_legislature_requires_permanent_residents` |
| 第 4 条 | 权利保护对象 | L171 | `GeneralAndCentralRelations.art4_covers_both_residents_and_other_persons` |
| 第 5 条 | 五十年不变期间 | L224 | `GeneralAndCentralRelations.art5_within_period_forbids_socialist_system` |
| 第 6 条 | 私有财产权保护 | L252 | `GeneralAndCentralRelations.art6_private_property_requires_protection_without_infringement` |
| 第 7 条 | 土地归属与管理 | L284 | `GeneralAndCentralRelations.art7_hk_land_requires_state_ownership_and_hksar_disposal` |
| 第 9 条 | 正式语文 | L363 | `GeneralAndCentralRelations.art9_chinese_or_english_is_official` |
| 第 10 条 | 区旗区徽 | L405 | `GeneralAndCentralRelations.art10_regional_symbols_must_match_spec` |
| 第 11 条 | 特区立法与基本法的一致性 | L442 | `GeneralAndCentralRelations.art11_contravening_hksar_law_invalid` |
| 第 12 条 | 特区法律地位 | L466 | `GeneralAndCentralRelations.art12_three_status_elements_conjunctive` |
| 第 13 条 | 处理对外事务的授权 | L504 | `GeneralAndCentralRelations.art13_external_affairs_require_cpg_authorization` |
| 第 14 条 | 驻军协助请求 | L557 | `GeneralAndCentralRelations.art14_garrison_intervention_requires_hksar_request` |
| 第 15 条 | 中央任命 | L623 | `GeneralAndCentralRelations.art15_requires_cpg_appointment_and_ch4` |
| 第 16 条 | 行政管理权 | L646 | `GeneralAndCentralRelations.art16_administrative_autonomy_iff` |
| 第 17 条 | 法律备案与生效 | L709 | `GeneralAndCentralRelations.art17_filing_does_not_block_entry_into_force` |
| 第 18 条 | 全国性法律在港适用 | L763 | `GeneralAndCentralRelations.art18_non_annex_national_law_blocked_absent_emergency` |
| 第 20 条 | 其他权力的授予 | L841 | `GeneralAndCentralRelations.art20_any_central_grantor_suffices` |
| 第 21 条 | 参与管理国家事务 | L877 | `GeneralAndCentralRelations.art21_requires_hk_resident_chinese_citizen` |
| 第 22 条 | 在港设立机构的同意与批准 | L935 | `GeneralAndCentralRelations.art22_hk_office_requires_both_consent_and_approval` |
| 第 25 条 | 法律面前平等 | L216 | `FundamentalRights.art25_unjustified_differential_treatment_violates_equality` |
| 第 27 条 | 表达、结社等自由 | L294 | `FundamentalRights.art27_unlawful_restriction_violates_freedom` |
| 第 29 条 | 住所搜查 | L356 | `FundamentalRights.art29_arbitrary_home_search_prohibited` |
| 第 31 条 | 持证离境 | L422 | `FundamentalRights.art31_unrestrained_valid_holder_needs_no_special_auth` |
| 第 32 条 | 信仰自由 | L460 | `FundamentalRights.art32_requires_all_three_belief_dimensions` |
| 第 33 条 | 选择职业 | L484 | `FundamentalRights.art33_unjustified_occupation_bar_violates_art33` |
| 第 34 条 | 学术与文化活动 | L507 | `FundamentalRights.art34_protects_academic_and_cultural_activity` |
| 第 35 条 | 司法救济与行政诉讼 | L541 | `FundamentalRights.art35_requires_judicial_access_and_admin_suit_right` |
| 第 36 条 | 社会福利与退休保障 | L571 | `FundamentalRights.art36_protects_resident_welfare_and_labour_retirement` |
| 第 37 条 | 婚姻与生育自由 | L595 | `FundamentalRights.art37_protects_both_marriage_and_voluntary_birth` |
| 第 38 条 | 其他依法享有的权利 | L619 | `FundamentalRights.art38_extends_to_other_hksar_law_rights` |
| 第 40 条 | 新界原居民传统权益 | L699 | `FundamentalRights.art40_protects_lawful_traditional_rights` |
| 第 41 条 | 在港非居民 | L726 | `FundamentalRights.art41_covers_non_residents_in_hk_territory` |
| 第 42 条 | 遵守法律的义务 | L766 | `FundamentalRights.art42_binds_both_residents_and_other_persons` |
| 第 43 条 | 行政长官双重负责 | L64 | `ChiefExecutiveAndExecutive.art43_requires_both_cpg_and_hksar_accountability` |
| 第 45 条 | 中央任命行政长官 | L98 | `ChiefExecutiveAndExecutive.art45_appointment_by_cpg_mandatory` |
| 第 46 条 | 连任限制 | L142 | `ChiefExecutiveAndExecutive.art46_blocks_third_consecutive_term` |
| 第 47 条 | 财产申报对象 | L171 | `ChiefExecutiveAndExecutive.art47_asset_declaration_requires_cfa_chief_justice` |
| 第 48 条 | 决定政府官员等是否作证和提供证据时对安全和重大公共利益的考虑（是否须同时满足待核） | L246 | `ChiefExecutiveAndExecutive.art48_testimony_privilege_requires_security_or_vital_interest` |
| 第 52 条 | 必须辞职的事由 | L578 | `ChiefExecutiveAndExecutive.art52_any_ground_triggers_mandatory_resignation` |
| 第 54 条 | 行政会议的职能 | L774 | `ChiefExecutiveAndExecutive.art54_exco_assists_without_usurping_ce` |
| 第 55 条 | 行政会议成员资格 | L811 | `ChiefExecutiveAndExecutive.art55_foreign_right_of_abode_bars_exco_membership` |
| 第 56 条 | 征询意见与理由记录 | L855 | `ChiefExecutiveAndExecutive.art56_non_exempt_decision_requires_consultation_and_dissent_record` |
| 第 57 条 | 廉政公署独立性与问责 | L881 | `ChiefExecutiveAndExecutive.art57_icac_requires_independence_and_ce_accountability` |
| 第 58 条 | 审计独立性与问责 | L904 | `ChiefExecutiveAndExecutive.art58_audit_requires_independence_and_ce_accountability` |
| 第 59 条 | 政府的地位 | L928 | `ChiefExecutiveAndExecutive.art59_gov_is_executive_authority` |
| 第 60 条 | 政府首长与机构 | L958 | `ChiefExecutiveAndExecutive.art60_requires_ce_head_and_three_departments` |
| 第 62 条 | 政府处理对外事务的授权 | L1039 | `ChiefExecutiveAndExecutive.art62_external_affairs_power_requires_cpg_auth` |
| 第 63 条 | 刑事检察独立 | L1062 | `ChiefExecutiveAndExecutive.art63_prosecution_must_be_independent` |
| 第 64 条 | 征税与立法会批准 | L1089 | `ChiefExecutiveAndExecutive.art64_tax_without_legco_approval_violates_art64` |
| 第 65 条 | 咨询组织制度 | L1110 | `ChiefExecutiveAndExecutive.art65_advisory_system_retained_iff` |
| 第 66 条 | 立法会的地位 | L70 | `Legislature.art66_legco_is_legislature` |
| 第 68 条 | 立法会选举与附件二 | L131 | `Legislature.art68_requires_election_and_annex2` |
| 第 69 条 | 首届与其后任期 | L154 | `Legislature.art69_first_term_two_years_subsequent_four_years` |
| 第 71 条 | 立法会主席年龄与居港年限 | L216 | `Legislature.art71_age40_and_residence20_boundaries` |
| 第 72 条 | 政府议案的议程优先权 | L273 | `Legislature.art72_gov_motion_must_have_agenda_priority` |
| 第 74 条 | 涉及政府政策的提案与书面同意 | L409 | `Legislature.art74_policy_bill_requires_written_ce_consent` |
| 第 76 条 | 法案通过、签署与公布 | L472 | `Legislature.art76_requires_pass_sign_and_promulgate` |
| 第 77 条 | 会议发言豁免 | L496 | `Legislature.art77_immunity_limited_to_meeting_statements` |
| 第 78 条 | 出席会议及途中免受逮捕 | L517 | `Legislature.art78_immunity_covers_attending_or_en_route` |
| 第 79 条 | 缺席与丧失资格 | L613 | `Legislature.art79_absence_consent_or_explanation_blocks_ground2` |
| 第 80 条 | 法院行使审判权 | L55 | `JudiciaryDistrictsAndCivilService.art80_courts_exercise_judicial_power` |
| 第 81 条 | 原有司法制度的保留 | L111 | `JudiciaryDistrictsAndCivilService.art81_unjustified_departure_from_previous_system_barred` |
| 第 82 条 | 受邀法官所属司法管辖区 | L139 | `JudiciaryDistrictsAndCivilService.art82_invited_judge_must_be_from_common_law_jurisdiction` |
| 第 83 条 | 法院组织与职权的法律依据 | L160 | `JudiciaryDistrictsAndCivilService.art83_requires_statutory_basis_for_structure_and_powers` |
| 第 84 条 | 审判适用的法律 | L182 | `JudiciaryDistrictsAndCivilService.art84_requires_art18_law_basis` |
| 第 85 条 | 司法职务豁免 | L209 | `JudiciaryDistrictsAndCivilService.art85_immunity_scoped_to_judicial_functions` |
| 第 86 条 | 陪审制度原则 | L228 | `JudiciaryDistrictsAndCivilService.art86_jury_principle_satisfied_iff` |
| 第 87 条 | 无罪推定 | L260 | `JudiciaryDistrictsAndCivilService.art87_arrested_person_presumed_innocent_until_conviction` |
| 第 88 条 | 法官推荐与任命 | L286 | `JudiciaryDistrictsAndCivilService.art88_appointment_requires_independent_commission_and_ce` |
| 第 91 条 | 其他司法人员制度 | L399 | `JudiciaryDistrictsAndCivilService.art91_maintains_other_judicial_personnel_system` |
| 第 92 条 | 司法人员选用标准 | L422 | `JudiciaryDistrictsAndCivilService.art92_requires_merit_and_common_law_source_if_overseas` |
| 第 94 条 | 律师执业规管 | L485 | `JudiciaryDistrictsAndCivilService.art94_lawyer_regulation_iff` |
| 第 95 条 | 与内地的司法协助 | L509 | `JudiciaryDistrictsAndCivilService.art95_mainland_judicial_assistance_requires_consultation_and_law` |
| 第 96 条 | 与外国的司法协助 | L534 | `JudiciaryDistrictsAndCivilService.art96_foreign_judicial_assistance_requires_cpg_assist_or_auth` |
| 第 97 条 | 区域组织性质 | L561 | `JudiciaryDistrictsAndCivilService.art97_district_org_must_be_non_political_power` |
| 第 98 条 | 区域组织的职权与组成 | L580 | `JudiciaryDistrictsAndCivilService.art98_requires_statutory_powers_and_composition` |
| 第 99 条 | 公务人员对政府负责 | L614 | `JudiciaryDistrictsAndCivilService.art99_exceptions_never_waive_duty_to_government` |
| 第 100 条 | 留用人员薪金 | L638 | `JudiciaryDistrictsAndCivilService.art100_pay_reduction_violates_art100` |
| 第 102 条 | 退休金与居住地 | L788 | `JudiciaryDistrictsAndCivilService.art102_residency_based_pension_denial_barred` |
| 第 107 条 | 预算原则 | L130 | `EconomyAndFinance.art107_budget_principle_conjunction` |
| 第 108 条 | 税收制度 | L159 | `EconomyAndFinance.art108_taxation_system_conjunction` |
| 第 109 条 | 国际金融中心的经济与法律环境 | L183 | `EconomyAndFinance.art109_requires_economic_and_legal_environment` |
| 第 110 条 | 货币金融制度 | L215 | `EconomyAndFinance.art110_monetary_system_conjunction` |
| 第 112 条 | 外汇管制 | L316 | `EconomyAndFinance.art112_fx_control_violates_art112` |
| 第 113 条 | 外汇基金 | L337 | `EconomyAndFinance.art113_exchange_fund_iff` |
| 第 114 条 | 关税与法定例外 | L359 | `EconomyAndFinance.art114_tariff_without_statutory_exception_prohibited` |
| 第 115 条 | 自由贸易与流动 | L384 | `EconomyAndFinance.art115_requires_all_three_element_freedoms` |
| 第 116 条 | 单独关税地区 | L417 | `EconomyAndFinance.art116_separate_customs_conjunction` |
| 第 117 条 | 产地来源证与原产地规则 | L439 | `EconomyAndFinance.art117_certificate_requires_prevailing_rules_of_origin` |
| 第 118 条 | 投资环境 | L461 | `EconomyAndFinance.art118_environment_conjunction` |
| 第 119 条 | 产业政策与环境保护 | L516 | `EconomyAndFinance.art119_sector_policy_requires_environmental_regard` |
| 第 123 条 | 无续期权土地契约届满 | L682 | `EconomyAndFinance.art123_post_1997_non_renewable_lease_under_hksar_autonomy` |
| 第 124 条 | 航运制度 | L56 | `ShippingAviationAndSocialCulture.art124_shipping_system_iff` |
| 第 125 条 | 船舶登记授权与名义 | L79 | `ShippingAviationAndSocialCulture.art125_shipping_register_requires_cpg_auth_and_hk_china_name` |
| 第 127 条 | 私营航运与码头 | L127 | `ShippingAviationAndSocialCulture.art127_protects_private_shipping_and_terminals` |
| 第 128 条 | 航空中心地位 | L149 | `ShippingAviationAndSocialCulture.art128_aviation_centre_iff` |
| 第 130 条 | 民航日常管理 | L204 | `ShippingAviationAndSocialCulture.art130_routine_management_conjunction` |
| 第 131 条 | 航线安排中的协商与航空公司资格 | L228 | `ShippingAviationAndSocialCulture.art131_requires_cpg_consultation_and_eligible_airline` |
| 第 134 条 | 外国航空公司的内地航班 | L375 | `ShippingAviationAndSocialCulture.art134_foreign_airline_mainland_flight_excluded` |
| 第 135 条 | 原有航空公司继续营运 | L397 | `ShippingAviationAndSocialCulture.art135_grandfathered_airlines_may_continue` |
| 第 136 条 | 教育政策 | L430 | `ShippingAviationAndSocialCulture.art136_education_conjunction` |
| 第 137 条 | 宗教学校课程 | L464 | `ShippingAviationAndSocialCulture.art137_religious_school_may_offer_religious_courses` |
| 第 138 条 | 医疗卫生服务 | L487 | `ShippingAviationAndSocialCulture.art138_medical_services_iff` |
| 第 139 条 | 科技政策 | L516 | `ShippingAviationAndSocialCulture.art139_scitech_conjunction` |
| 第 140 条 | 文化保护 | L538 | `ShippingAviationAndSocialCulture.art140_culture_protection_iff` |
| 第 142 条 | 新专业承认与咨询 | L618 | `ShippingAviationAndSocialCulture.art142_new_profession_recognition_requires_consultation` |
| 第 143 条 | 体育政策 | L640 | `ShippingAviationAndSocialCulture.art143_sports_policy_iff` |
| 第 144 条 | 资助与人员延续 | L662 | `ShippingAviationAndSocialCulture.art144_subvention_and_staff_continuity_iff` |
| 第 145 条 | 社会福利政策 | L685 | `ShippingAviationAndSocialCulture.art145_social_welfare_policy_conjunction` |
| 第 146 条 | 志愿服务形式 | L709 | `ShippingAviationAndSocialCulture.art146_lawful_voluntary_service_form_is_autonomous` |
| 第 147 条 | 劳工政策自主权 | L731 | `ShippingAviationAndSocialCulture.art147_labour_autonomy_iff` |
| 第 149 条 | 民间组织国际联系 | L777 | `ShippingAviationAndSocialCulture.art149_intl_ngo_relations_conjunction` |
| 第 150 条 | 参加外交谈判 | L59 | `ExternalAffairsInterpretationAndAmendment.art150_diplomatic_participation_conjunction` |
| 第 151 条 | 对外缔约名义 | L113 | `ExternalAffairsInterpretationAndAmendment.art151_requires_hk_china_name` |
| 第 154 条 | 护照签发资格 | L234 | `ExternalAffairsInterpretationAndAmendment.art154_passport_restricted_to_permanent_id_chinese_citizens` |
| 第 155 条 | 签证协议的协助或授权 | L270 | `ExternalAffairsInterpretationAndAmendment.art155_visa_agreement_requires_cpg_assist_or_auth` |
| 第 156 条 | 境外机构备案 | L294 | `ExternalAffairsInterpretationAndAmendment.art156_overseas_mission_requires_cpg_filing` |
| 第 159 条 | 修法提案与基本方针政策 | L511 | `ExternalAffairsInterpretationAndAmendment.art159_hksar_triple_lock_and_eternity_clause` |
| 第 160 条 | 原有法律的采用与抵触声明 | L588 | `ExternalAffairsInterpretationAndAmendment.art160_npcsc_contravention_declaration_blocks_adoption` |
