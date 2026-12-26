## 农业机械化促进法总则、科研标准、社会化服务、法律责任与附则

[《中华人民共和国农业机械化促进法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_9871703936d2418bb4a931fd52d463b6.html)（`cn_05_036`）自 2004-11-01 起施行，本专题严格采用 2018-10-26 修正并施行的现行有效文本（逐字核对固定镜像 `lexifina/china-law@8cfb75cf/法律/农业机械化促进法`）。本专题与既有[选购、推广、作业与质量责任模型](agricultural-mechanization-quality-and-use.md)（第 4、14—16、18、20—21、32 条）及[购机燃油补贴与资金责任模型](agricultural-mechanization-subsidies.md)（第 27—28、34 条）协同，补齐其余全部 24 条（第 1—3、5—13、17、19、22—26、29—31、33、35 条），实现全法 35 条实质规则覆盖。

全部规则以强 Kleene 三值事实状态（`FactStatus`：确立 / 否定 / 未定）建模，并就全部 24 条规则均证成确立与否定的全称双向充要刻画（从而在任意输入与全部输出分量上唯一锁定未定状态，防止 `.undetermined` 折叠为 `.negated`）；免费/无偿金额以精确整数“分”（`Option Nat`）核验；第 35 条施行日期以公历日期 `Ymd` 证成任意合法日期全称刻画及非法日期失败关闭。

### 一、总则与科研开发（模块及命名空间 `CnLaw.Semantics.Economic.AgriculturalMechanization.GeneralAndResearch`）

源码见 [GeneralAndResearch.lean](../../../CnLaw/Semantics/Economic/AgriculturalMechanization/GeneralAndResearch.lean)。

| 条款 | 规则判断与关键边界 | 公开定理 |
| --- | --- | --- |
| 1.1 | 面向农民或农业生产经营组织使用先进适用农机，并服务于促进农业机械化与建设现代农业；主体未核实时结果保持未定。 | `art1_purpose_iff`, `art1_undetermined_beneficiary_preserves_undetermined` |
| 2.1–2 | 第 2 款界定“农业机械”为用于农业生产、产品初加工或相关农事活动的机械或设备（排除非农事深加工设备）；第 1 款“农业机械化”须以符合第 2 款的先进适用农机装备农业、改善条件，并同时提升生产技术水平、经济效益与生态效益。 | `art2_machinery_iff`, `art2_mechanization_iff`, `art2_non_farming_and_ecology_boundary` |
| 3.1 | 仅县级以上人民政府负有纳入国民经济和社会发展计划、三类政策措施、逐步增资、发挥市场机制与四项原则（因地制宜、经济有效、保障安全、保护环境）的法定促进义务；乡级政府不落入本条主体范围。 | `art3_duty_iff`, `art3_township_outside_and_principle_decisive` |
| 5.1 | 科技知识宣教、专业人才培养、信息服务三项能力建设举措及提高机械化水平并列核验。 | `art5_capacity_iff`, `art5_missing_info_service` |
| 6.1–2 | 第 1 款核验中央主管部门与配合部门职责分工及密切配合；第 2 款限定县级以上地方部门且增加“本行政区域”地域边界。 | `art6_coordination_iff`, `art6_local_extraterritorial_rejected` |
| 7.1 | 仅省级以上人民政府及其有关部门承担组织技术攻关、试验、示范以促进基础性/关键性/公益性科研或先进适用农机推广的法定职责，与第 3 条“县级以上”形成层级区分。 | `art7_provincial_org_iff`, `art3_vs_art7_tier_separation` |
| 8.1 | 分别核验科研机构/院校依生产条件与农民需求定向研发，以及科研、教学与生产、推广四环节结合并适应农业生产技术发展。 | `art8_iff`, `art8_missing_promotion_link_only_affects_integration` |
| 9.1 | 核验农业机械生产者采用先进技术/工艺/材料、提质降本与六项目标属性；“价格合理”保留为外部事实输入，不硬编码价格门槛。 | `art9_producer_upgrade_iff`, `art9_price_reasonableness_external_and_decisive` |
| 10.1 | 双轨核验先进农机/关键零配件/技术“引进且利用”，以及引入外资从事农机研究、开发、生产或经营；仅引进未利用不满足首轨要件。 | `art10_openness_iff`, `art10_import_without_utilization_rejected` |

### 二、质量标准、推广服务与扶持保障（模块及命名空间 `CnLaw.Semantics.Economic.AgriculturalMechanization.StandardsAndServices`）

源码见 [StandardsAndServices.lean](../../../CnLaw/Semantics/Economic/AgriculturalMechanization/StandardsAndServices.lean)。

| 条款 | 规则判断与关键边界 | 公开定理 |
| --- | --- | --- |
| 11.1 | 区分一般标准领域（产品/维修/作业质量）与强制执行技术规范触发事由（人身安全、农产品质量安全、环境保护任一即触发），且须依法定程序制定。 | `art11_mandatory_spec_iff`, `art11_env_protection_alone_triggers_mandatory` |
| 12.1–2 | 第 1 款限定市场监督管理部门依法组织质量监督抽查；第 2 款限定国务院农业行政主管部门或省级农机主管部门对在用特定种类农机实施调查，并明确区分“拟调查事项属于四类法定列举范围（适用性、安全性、可靠性、售后服务状况任一维度）”与“四项维度调查内容全部核实开展”两层输出，另独立核验“并公布调查结果”要件（未公布在任一读法下均不确立公布后完整履职）；同时就“投诉情况和实际需要”及“四维度全称合取 vs 专项范围析取”双轴并列登记四组未核验候选解释，全称刻画全部八项输出、双轴精确分歧域、单维度（其余否定或待核）且结果未公布对照算例及三值未定保真。 | `art12_para1_iff`, `art12_para2_iff_and_disagreement_domain`, `art12_para2_undetermined_preserved`, `art12_para2_single_dimension_and_unpublished_boundary`, `art12_readings_disagree_on_need_without_complaints`, `art12_readings_disagree_on_single_dimension`, `art12_survey_candidates_holds_iff`, `art12_non_statutory_authority_fails_both` |
| 13.1–2 | 第 1 款质量负责及零配件供应/培训售后约束生产者与销售者；第 2 款机具本体安全防护装置、警示标志和中文警示说明仅以生产者为直接义务主体，缺少中文警示即不合规。 | `art13_duties_iff`, `art13_seller_asymmetry_and_chinese_warning` |
| 17.1 | 双轨核验县级以上政府因地制宜建立示范基地（授权性规范），以及生产者、经营者等（保留开放尾部）建立示范点引导使用先进适用农机。 | `art17_demo_iff` |
| 19.1–2 | 第 1 款鼓励农民合作使用农机；第 2 款分立核验两句前提：第一句保护坚持家庭承包经营基础上的自愿区域化/标准化种植（仅违背自愿只否定保护，不自动推定侵权），第二句禁令仅在借口区域化/标准化种植且实际侵犯农民土地承包经营权同时成立时触发。 | `art19_iff`, `art19_coerced_standardization_triggers_prohibition`, `art19_nonvoluntary_pretext_infringement_tristate` |
| 22.1 | 第 1 句覆盖各级人民政府（含乡级）扶持服务组织与信息网络建设；第 2 句核验服务组织按需提供示范推广、培训、维修、信息、中介等社会化服务。 | `art22_iff` |
| 23.1 | 国家设立的基层农机技术推广机构须依托试验示范基地，面向农民或农业生产经营组织零收费（`0` 分）提供公益性推广培训等服务；向其收取 `1` 分即违背“无偿”，未知费用保持未定。 | `art23_free_service_iff`, `art23_zero_vs_one_fen_boundary` |
| 24.1 | 核验相适应的仪器设备、技能人员及质量保证。维修不合格触发免费重修义务，此时收取1分重修费即违反免费要求。承接读法下，原维修不合格且该次维修造成人身伤害或财产损失时触发赔偿。 | `art24_repair_iff`, `art24_unqualified_no_harm_and_one_fen_violation` |
| 24.1 | 同项重修已完工且收费为零，免费重修事实即成立。即使返修合格，原质量待查时，法定义务及其履行仍待核。已完工但收费不明时，是否免费待核。明确未完工时，即使收费不明也可排除已免费完工。 | `art24_actual_free_iff`, `art24_pending_original` |
| 24.1 | 逐笔核对同一维修事项、损害发生及因果，再分别汇总人伤和财损。排查未完且无确证时仍待定。异项损害与后续赔付不改变原致损事实。 | `art24_attribution_iff`, `art24_foreign_loss`, `art24_payment_history`, `art24_loss_boundaries` |
| 24.1 | 核对原义务、同项实际完工和零收费，再结合首句另核返修质量。原维修不合格且返修已完工并合格时，收费0分、任意正分、未知分别对应免费履行成立、否定、待定。保留原四项输出。 | `art24_rework_iff`, `art24_original_and_fee`, `art24_work_boundaries` |
| 24.1 | 原维修不合格，已免费重修合格，两种读法结论一致。例如，原维修是否致人受伤待查且已排除财损时，赔偿触发仍待查。若已确认原维修造成财损，即使人伤待查也可触发赔偿。 | `art24_after_rework` |
| 24.1 | 同一不合格维修致任一类损害时，随后免费修好仍可触发原赔偿。仅确认触发，不核算欠款。分号后是否承接质量前提保留两种待复核读法。 | `art24_injury_and_no_loss`, `art24_rework_independent`, `art24_damage_iff`, `art24_concurrent_iff`, `art24_readings_disagree` |
| 25.1 | 生产者、经营者、维修者依法自愿成立行业协会，履行行业自律、会员服务、维权三项职能；非自愿设立不满足要件。 | `art25_assoc_iff`, `art25_involuntary_formation_rejected` |
| 26.1–2 | 第 1 款区分生产者三类新研投入鼓励与农机科研开发/制造税收优惠范围；第 2 款覆盖中央与地方财政预算科技开发资金支持农机工业技术创新。 | `art26_iff` |
| 29.1–2 | 第 1 款覆盖地方各级人民政府（含乡级）加强农村机耕道路等基建与维护；第 2 款限定县级以上地方农机主管部门建立搜集/整理/发布制度，面向农民或农业生产经营组织零收费（`0` 分）提供信息服务（向其收费 `1` 分即违规）。 | `art29_iff`, `art29_tier_asymmetry_and_free_boundary` |

[第24条（2018年修正）](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_9871703936d2418bb4a931fd52d463b6.html)以 `nvArt24P1Mapping` 保留整款和分号。三项义务按 `i_35` 的独立节录核对，首项主体沿用抽取概称，末项只投影明示致损条件。维修者、农机及原事项关联由外部核实。缺少收据不能证明免费。组合条件不成立也不能直接据此认定违约。

### 三、法律责任与附则施行（模块及命名空间 `CnLaw.Semantics.Economic.AgriculturalMechanization.LiabilityAndCommencement`）

源码见 [LiabilityAndCommencement.lean](../../../CnLaw/Semantics/Economic/AgriculturalMechanization/LiabilityAndCommencement.lean)。

| 条款 | 规则判断与关键边界 | 公开定理 |
| --- | --- | --- |
| 30.1 | 完整衔接第 15 条全部三款禁令（含第 15 条第 3 款残次及报废部件拼装），触发转致产品质量法处罚，并分层核验刑事责任转致与三值未定保真。 | `art30_liability_iff`, `art30_scrapped_assembly_alone_triggers`, `art30_undetermined_preserved` |
| 31.1 | 限定农业机械驾驶、操作人员违反国家安全操作规程且违章作业，分层输出责令改正、行政处罚转致与刑事责任转致，并证成违章未定保真。 | `art31_liability_iff`, `art31_non_operator_and_undetermined_crime`, `art31_undetermined_operation_preserved` |
| 33.1 | 核验国务院农业部门或县级以上地方农机部门违法强制或变相强制生产者、销售者进行产品鉴定；处理机关限定为上级主管机关或监察机关（不含第 34 条的“所在单位”），处分对象为两类直接责任人员，并证成违法性未定保真。 | `art33_liability_iff`, `art33_disguised_coercion_and_organ_boundary`, `art33_undetermined_illegality_preserved` |
| 35.1 | 基于精确公历 `Ymd` 同时核验附则原文留存的初始施行日（`2004-11-01`）与 2018 修正生效日（`2018-10-26`），对非法日期失败关闭返回未定。 | `art35_commencement_and_amendment_boundaries`, `art35_amendment_implies_original_and_invalid_fails_closed` |

#### 如何区分违法主体、处理机关与施行日

[农业农村部公布的《中华人民共和国农业机械化促进法》](https://fgs.moa.gov.cn/flfg/202007/t20200716_6348748.htm)第七章和第八章提供了以下对照。逐条原文—规则机器核验（NormVerify）分别检查第 30、31、33、35 条的四条记录，并用责任模型中的两份主体名单再次核对第 31、33 条。

- 第 30、31 条把构成犯罪作为刑事追责的条件。删除该条件后，即使行政处罚部分不变，核验也无法确认整句。第 31 条还要求违反国家规定的安全操作规程并违章作业。只保留操作人员会漏掉驾驶人员。
- 第 33 条区分违法强制鉴定的部门与有权责令限期改正的机关。将上级主管机关或监察机关填入违法主体字段，或把第 34 条的所在单位移入处理机关名单，均无法通过核验。
- 第 35 条的时间字段取自公历模型的原施行日。农业农村部网页用全角数字排印，仓库固定文本使用半角数字。按固定文本逐字核对时，2018 年修正生效日不能替代 2004 年 11 月 1 日。

这些检查比较结构化记录与模型。具体罚则和过渡案件的法律适用仍需另行判断。

### 待法学复核的解释边界说明

- **第 12 条第 2 款启动依据与维度范围双轴解释分歧**：已通过 `art12SurveyCandidates`（`conjunctiveFullFourDim`、`disjunctiveFullFourDim`、`conjunctiveScoped`、`disjunctiveScoped` 四组均标注未核验）并列建模，待法学与实务复核确认：① 无投诉但存在生产实际需要时能否独立启动调查；② 开展在用农机调查时是否须同时覆盖适用性、安全性、可靠性与售后服务状况全部四项维度，抑或可就其中专项维度调查。无论采取何种读法，模型均将“并公布调查结果”独立核验，未公布调查结果不得确立公布后完整履职；本处不宣称为立法技术瑕疵。
- **第 30 条跨法转致衔接**：第 30 条对违反第 15 条全部三款情形均转致产品质量法，与认证认可条例对强制性产品认证违规罚则的竞合适用关系留待法学复核，本模型仅忠实表达本法转致触发条件。
- **第 35 条历史施行日留存**：2018 修正文本第 35 条仍载明 `2004年11月1日`，模型并列保留初始施行日与 2018-10-26 修正生效日两重门槛，不擅自改写原文亦不将 2018 修正内容溯及 2004 年。
