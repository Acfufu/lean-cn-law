---

## 《中华人民共和国海关法》全法监管、关税期限、查缉边界与法律责任如何衔接？

本专题的模块与命名空间同名。

模块 `CnLaw.Semantics.Administrative.CustomsLaw.GeneralPowers`、`CnLaw.Semantics.Administrative.CustomsLaw.Conveyances`、`CnLaw.Semantics.Administrative.CustomsLaw.GoodsSupervision`、`CnLaw.Semantics.Administrative.CustomsLaw.ArticlesAndTariffs`、`CnLaw.Semantics.Administrative.CustomsLaw.SupervisionAndLiability`、`CnLaw.Semantics.Administrative.CustomsLaw.DetainedProperty`

[《中华人民共和国海关法》](https://www.mfa.gov.cn/web/wjb_673085/zzjg_673183/bjhysws_674671/bhflfg/ldbjglxgfl/202303/P020230313589081879122.pdf)（cn_04_010）于 2021-04-29 [第六次修正并施行](https://www.caac.gov.cn/PHONE/XXGK_17/XXGK/FLFG/202106/t20210602_207794.html)（另见[全国人大常委会公报 2021 年第 4 号](http://www.npc.gov.cn/wxzlhgb/c27214/gb2021/202107/P020230313537542716119.pdf)与[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf)）。本专题仓内基准锚定 `CnLawNational/N/Administrative/S010/Part001–002.lean`、`results/national_300_norms/numeric_penalty_catalog.jsonl`（23 条共 34 行）与固定镜像索引 `corpus/catalog/mirror_8cfb75c.json:L3236–L3243`（`path: 法律/海关法`，`articles: 102`，`sha256: 4f6a52d0ebacbdb734ac8a72105dd1bfa3de8b182a42df574e2daec9bb433f3f`；本版逐条正文见 `corpus/national/cn_04_010/articles/`，全部 96 条 217 处引文的仓内核验分层与 6 项外部配套法源标注详见文末对照表），在保留既有[通关监管模型](../../../CnLaw/Semantics/Administrative/Customs/Clearance.lean)（第 6 条第 1 款第 4 项、第 24 条第 2–3 款、第 27、28 条第 1 款、第 30 条第 1 款、第 31、37 条第 1 款）与[海关事务担保模型](../../../CnLaw/Semantics/Administrative/Customs/Guarantee.lean)（第 66–69 条）原貌的基础上，由原五个模块补齐其余全部 91 条未覆盖条文及上述 5 条未建模款项，实现《海关法》全部 102 条的实质多要件形式化覆盖。

所有模型均以三值事实逻辑保留未核实前提，并已对全部六个模块的三态规则出口补齐否定充要或完整三态刻画定理（含第 59 条暂免纳税 `art59_tempDeferral_negated_iff`、`art59_tempDeferral_tristate_iff` 及各模块中的 `*_negated_iff` / `*_tristate_iff` 定理），避免待核事实被误归为明确否定；公历月/年期间均调用仓库日历内核精确计算，完税价格与保证金比较采用整数人民币分运算。

### 分模块映射与核心边界

| 模块与条款范围 | 覆盖制度、法定要件与关键边界 | 代表性证明定理 |
| --- | --- | --- |
| [总则与查缉权界](../../../CnLaw/Semantics/Administrative/CustomsLaw/GeneralPowers.lean)（第 1–13 条） | 立法宗旨四要件、海关五类核心职能及法律法规依据；海关总署垂直统一领导与不受行政区划限制原则；缉私公安四项刑事侦查职权、刑诉法约束及分支机构移送检察院起诉；其他行政执法部门查获走私案件行政处罚与涉嫌犯罪双轨移送；第 6 条常规查验扣留、单证牵连扣留、金融邮政查询、违抗逃逸连续追缉及监管区外严格保护门槛（绝对排除公民住处、须关长批准、须当事人或见证人在场、扣留须“有证据证明有走私嫌疑”；对所有非矛盾输入独立证明检查与扣留各自的全称三态条件、保留矛盾输入未定，并复验当事人未到时见证人有与无的对照及当事人在场且增强证据成立时的扣留正例）；反干预、设关地进出境与非设关地三要件例外、货物与物品委托代理主体差异、直接与间接代理责任分化、报关备案、暴力抗拒协助及举报奖励与保密。 | `art1_legislativePurpose_iff`, `art3_verticalIndependence_iff`, `art5_seizedSmugglingTransfer_iff`, `art6p2_citizenResidence_absolutely_barred`, `art6p2_contradictory_suspicion_undetermined`, `art6p2_inspectPlace_iff`, `art6p2_detainProperty_iff`, `art6p2_outsideZone_higher_threshold_asymmetry`, `art9_goods_vs_articles_entrustment_asymmetry`, `art10_agency_differentiation`, `art13_confidentiality_independent_of_reward` |
| [进出境运输工具](../../../CnLaw/Semantics/Administrative/CustomsLaw/Conveyances.lean)（第 14–22 条） | 到达驶离申报交验、停留期间未经同意不得驶离、设关地间行驶未办结手续禁止改驶境外；进境申报前与出境办结后按交通主管机关路线行进（无规定时由海关指定）；船舶火车航空器五类动态事先通知；装卸上下监管、交接单据递交与随行人员携带物品申报查验；检查到场开启与走私嫌疑升级开拆搬移；未办手续并缴税前禁转让移作他用；兼营与改营境内运输要件区分；沿海运输船、渔船与海上作业特种船未经同意禁载运换取买卖转让进出境货品；不可抗力被迫非设关地停泊降落或抛掷起卸立即报告附近海关。 | `art14_portMovement_iff`, `art15_route_subsidiarity`, `art16_priorNotice_iff`, `art18_smuggling_escalation_boundary`, `art19_transferBar_requires_both`, `art21_restrictedVesselProhibition_iff`, `art22_forceMajeureReport_iff` |
| [进出境货物监管](../../../CnLaw/Semantics/Administrative/CustomsLaw/GoodsSupervision.lean)（第 23–26、28–30、32–45 条） | 进口、出口及过转通三类货物监管起止区间；限制进出口无许可证件强制不予放行；纸质与电子报关单形式；接受申报后禁改撤及例外；特殊情况免验及其与归类化验、事后稽查的正交边界；缴清税款或提供担保放行；第 30 条第 2–4 款误卸溢卸 3 个月加延期 3 个月公历边界、易损提前处理与放弃货物扣费直缴国库；保税业务与免税店三要件、加工贸易备案/核销/退税及内销补税领证、保税区等特殊监管区域、口岸与转关运输及管道电缆定期申报、过转通限期出境、封志禁启损与司法行政处理责令办结手续、监管仓储灭失损毁双责及不可抗力免责、禁限监管四级规范依据、原产地、归类化验认定、预裁定平等适用与公布、知识产权申报举证以及放行后三年或保税减免税监管期内及其后三年公历稽查期。 | `art23_goodsSupervisionSpan_iff`, `art24p1_restricted_without_license_barred`, `art28p2_exemption_orthogonal_to_classification_and_audit`, `art30p2_extension_clamping_divergence`, `art33_domesticSale_restricted_requires_license`, `art38p3_forceMajeure_exempts_liability`, `art40_unauthorized_rule_rejected`, `art45_ordinary_leapYear_boundary` |
| [进出境物品与关税征管](../../../CnLaw/Semantics/Administrative/CustomsLaw/ArticlesAndTariffs.lean)（第 46–65、70 条） | 个人行李邮寄自用合理数量限额、所有人申报与封志保护、国际邮袋监管路单与开拆事先通知、邮运物品查验放行后投递交付、暂免税物品本人复带与过境物品禁留、放弃超期无人认领及“无法投递又无法退回”邮递物品准用第 30 条、外交特权物品；关税纳税义务人三类主体、进出口完税价格精确整数分构成及出口关税扣除定理、第 56 条六类法定减免税（含放行前受损边界）、第 57 条特定减免税核准并补税移用门槛、第 58 条临时减免税国务院专属决定、第 59 条暂进出及保税保证金/担保暂免纳税（完整三态充要刻画，区分支出担保待核与明确否定）、第 60 条 15 日缴税与超 3 个公历月强制执行及滞纳金同时执行、第 61 条税收保全期满即时转强制与国家赔偿、第 62 条 1 年补征与 3 年追征、第 63 条海关无期限发现退还与纳税人 1 年请求退还、第 64 条纳税争议先缴税与复议前置双门控（对任意原始事实全称三态锁定两项输出并复验已缴且仍不服、未决、未缴与待查边界）、第 65 条进口环节代征税及第 70 条国务院制定担保管理办法。 | `art46_personalArticleLimit_iff`, `art51_postal_returnable_not_disposed`, `art55_import_vs_export_dutiable_value`, `art56_postReleaseDamage_excluded`, `art57_diversion_requires_approval_and_backPayment`, `art59_tempDeferral_negated_iff`, `art59_tempDeferral_tristate_iff`, `art60_threeMonth_anchor_divergence`, `art61_vs_art60_immediate_conversion_asymmetry`, `art62_dual_anchor_divergence`, `art63_post_year_discovery_divergence`, `art64_double_gate_bars_direct_suit`, `art64_double_gate_tri_state_iff` |
| [执法监督、法律责任与附则](../../../CnLaw/Semantics/Administrative/CustomsLaw/SupervisionAndLiability.lean)（第 71–102 条） | 依法履职四准则、第 72 条十项工作人员禁令、考核不合格禁上岗、关长定期交流与分级考核、监察机关/人民检察院/审计机关外部监督分工、上级海关变更撤销权、审单/查验/放行/稽查/调查五岗分离制约、控告检举双机关保密、三项法定回避；第 82–85 条走私正犯、准走私（第 83 条全称三态刻画直接收购与规定水域运销两路析取并保留应税非禁限货物与物品区别）、通谋帮助犯（全称锁定五项输出）与超量自用物品未申报责任；第 86 条十三项监管违规及违法所得没收（含第 16 条五项通知对第 86 条第 2 项三项罚则之穷尽差集证明，以及两设关地间改驶拆开手续办结与海关批准两项事实后与第 14 条第 3 款入口对齐之全称三态证明）；第 87–91 条企业整改撤销注册、未备案报关、非法代理、行贿与知识产权侵权罚则；第 92 条扣留物判决处罚前禁处与但书先行变卖及罚没全部上缴中央国库；第 93 条复议或诉讼阻断逾期抵缴执行；第 94–99 条查验损物赔偿、违法扣留赔偿及内部处分追责；第 100–102 条六项法定术语界定、经济特区国务院另规与 1987-07-01 原施行及旧法废止。 | `art73_failedExam_bars_duty`, `art79_incompatible_posts_require_separation`, `art83p2_dutiable_articles_omission`, `art83_quasiSmuggling_tri_state_iff`, `art84_vs_art82_mandatory_fine_inversion`, `art86p2_direct_penalty_exhaustive`, `art86p7_vs_art14p3_diversion_tri_state_iff`, `art86p7_aligns_with_art14_portMovement`, `art89_art90_entity_vs_individual_ban_asymmetry`, `art92_vs_tax_sale_divergence`, `art93_remedy_blocks_enforcement`, `art100_throughCargo_partition` |

### 经形式化证出的条文不对称、多解释分歧与跨规范复核要点

下列情形均严格忠实于 2021-04-29 版《海关法》原文，在 Lean 4 纯内核中以非平凡定理或分歧命题显性证明，并区分已由配套法律法规回应与仍待法学专家复核定性的边界：

1. **第 82 条第 2 款与第 84 条非刑事罚款严厉度倒挂（待复核立法技术瑕疵或解释协调）**：尚不构成犯罪时，第 82 条第 2 款对实施走私的正犯规定“没收走私货物、物品及违法所得，可以并处罚款”（允许零罚款），而第 84 条对与走私人通谋提供运输、保管等便利的帮助犯却规定“没收违法所得，并处罚款”（强制并处罚款，见 `art84_vs_art82_mandatory_fine_inversion`）。跨规范核查表明，《中华人民共和国海关行政处罚实施条例》第 10 条将通谋提供便利行为按走私共同当事人转依该条例第 9 条处理，而第 9 条统一表述为“可以并处……罚款”，在下位行政法规层面缓和了上位法第 84 条的强制并罚刚性。
2. **第 83 条第 2 项海上准走私“货物”与“物品”范围不对称（待复核条文疏漏）**：第 83 条第 2 项前段针对禁限进出境对象并列写明“货物、物品”，但后段针对依法应当缴纳税款对象仅写“货物”而未写“物品”（对照第 82 条第 1 款第 1 项并列“依法应当缴纳税款的货物、物品”，见 `art83p2_dutiable_articles_omission`）。
3. **第 86 条第 2 项与第 16 条事先通知事项完整差集、第 86 条第 7 项与第 14 条第 3 款改驶范围对照（待复核义务-罚则对应）**：
   - **五项对三项完整差集**：第 16 条要求事先通知到达时间、驶离时间、停留地点、停留期间更换地点及装卸货物物品时间共五项，`art86p2_direct_penalty_exhaustive`（及 `art86p2_all_five_notice_items`）对全部五项穷尽证明：第 86 条第 2 项（及《海关行政处罚实施条例》第 22 条第 8 项）仅直接列入到达时间、停留地点与更换地点三项（肯定），而“驶离时间”与“装卸货物、物品时间”两项未直接列入（否定；此前 `art86p2_vs_art16_prior_notice_omission` 仅列其中三例，现已补齐全部五项穷尽刻画，且不裁断第 86 条第 13 项兜底适用）。
   - **两设关地间改驶的独立事实对照前提**：限定在进出境运输工具正从一设关地驶往另一设关地（`movingBetweenCustomsPorts = .established`）且中途改驶的前提下，模型将“海关手续是否已办结”与“是否经海关批准”拆分为两项独立事实（`art86p7_vs_art14p3_diversion_tri_state_iff`、`art86p7_aligns_with_art14_portMovement`、`art86p7_vs_art14p3_diversion_asymmetry`）：第 14 条第 3 款明文禁令仅针对改驶境外且仅取决于手续是否未办结（与 `Conveyances.portMovementRule` 第四分量在同一事实下完全一致，手续未结而批准待查时仍肯定）；第 86 条第 7 项罚则须同时满足手续未办结且未经海关批准，且扩张覆盖中途擅自改驶境内未设关地点（手续未结且未经批准改驶境内未设关地点时输出否、肯定）。
4. **第 89、90 条企业与报关人员从业禁止不对称（2021 年修法历史遗留，待复核）**：情节严重的非法代理（第 89 条）或向海关工作人员行贿（第 90 条）中，报关企业或收发货人面临“禁止其从事报关活动”，而报关人员个人条款未写明从业禁止（`art89_art90_entity_vs_individual_ban_asymmetry`），系 2021 年第六次修正取消报关人员资格许可制度后遗留的条文梯度差异。
5. **第 92 条第 1 款扣留物禁处与第 60(1)(3)、61(2) 条税收抵缴变卖的双读分歧（解释空白与体系协调）**：第 92 条第 1 款字面泛称“海关依法扣留的货物、物品、运输工具，在人民法院判决或者海关处罚决定作出之前，不得处理”，未明文排除第五章税收保全扣留货物于期满后依法变卖抵缴税款的情形。模型以 `art92_vs_tax_sale_divergence` 并列刻画宽泛字面读法与体系限定读法（限于第八章违法查缉扣留），同时回应第 92 条与第 6 条、第 61 条间的规范张力线索；而第 28 条第 2 款通关免验与第 42 条第 2 款归类化验、第 45 条事后稽查在制度上相互正交，不存在冲突（`art28p2_exemption_orthogonal_to_classification_and_audit`）。
6. **四项精确公历期限起算与月末截断分歧及与《关税法》的跨法对照（待补解释细则或修法衔接）**：
   - **第 30 条第 2 款**：误卸溢卸货物“三个月内 + 批准延期三个月”在 2024-11-30 卸货时，连续两次加 3 个月取月末得 2025-05-28，合并加 6 个月取月末得 2025-05-30，存在 2 日公历端点分歧（`art30p2_extension_clamping_divergence`）。
   - **第 60 条第 1 款与第 61 条第 2 款**：第 60 条第 1 款“超过三个月仍未缴纳”未明示自填发缴款书日起算抑或自 15 日缴税期届满日起算，两口径存在 15 日分歧（`art60_threeMonth_anchor_divergence`）；第 61 条第 2 款在采取税收保全后允许期满次日（第 16 日）即转扣缴或变卖抵缴，属风险触发的制度阶梯而非逻辑冲突（`art61_vs_art60_immediate_conversion_asymmetry`），但第 61 条第 2 款未像第 60 条第 2 款那样明列滞纳金同时强制执行。
   - **第 62 条与第 63 条**：第 62 条“自缴纳税款或者货物、物品放行之日起一年内”在担保放行等放行日早于缴税日的场景下产生双起算点分歧（`art62_dual_anchor_divergence`）；第 63 条海关自行发现多征无时间上限而纳税人请求退还限于 1 年内，超 1 年后经纳税人举证致海关核实多征时存在两读分歧（`art63_post_year_discovery_divergence`）。
   - **2024 年《关税法》跨法演进提示**：2024-12-01 施行的《中华人民共和国关税法》第 51 条已将纳税人申请退还多缴税款期限延长至三年，第 66 条已取消纳税争议“先缴纳税款”前置而仅保留向上一级海关复议前置，第 43、50 条亦重塑了缴税起算与强制执行程序；因 2021 版《海关法》第五章条文尚未同步修正，本专题忠实建模现行《海关法》原文，并在跨法适用衔接上提示法学专家关注新旧特别法适用关系。

### 第 92、93 条如何区分先售、罚没和抵缴？

按[2021 年 4 月 29 日第六次修正本](https://www.caea.gov.cn/n6760401/n6760402/c6827751/content.html)，以同案同一时点的违法调查扣留物为例。货物或物品因危险或不宜久存可以进入审批，运输工具须有所有人申请。三类均可依所有人申请，均须直属海关关长批准或经其授权的隶属海关关长批准。授权待核且无其他批准时，事由成立仍须待核。判决或处罚决定作出后，先售规则不再给出许可，其他处分权另查。

实际先售后分别查海关保存所得和通知所有人的事实。通知可在售前发生，未见记录保留待核，时点合规另查。第 92 条第 2 款只对列明且被没收的财物核统一处理。其处理所得与海关罚款分别核是否全部上缴中央国库。先售保存款不能直接当作处理所得。有所得即触发保存义务，已保存时仍可确认义务曾经触发。若已知售后通知而售前通知待核，通知缺口为否，是否仅在售后通知仍待核。

第 93 条三路共用处罚决定、决定机关、逾期未履行、未复议和未起诉条件。保证金和仍可变价的扣留物分别影响两种抵缴，申请法院执行独立于这两项资产。先售许可成立时，同一时点三路均被排除，仍可能先售后处罚。履行与救济期限、其他执行程序及余款处理另核。若仅有截至核查日的记录，`penaltyRoutesByRecord` 分别核对两项救济窗口。窗口尚未确认关闭时，暂未提出不能证明最终未提出。已知提出任一救济仍排除三路。此项证据筛查不设定法定期间。

同目录下的 `DetainedProperty` 模块直接导入 `SupervisionAndLiability`，沿用其扣留物处分和处罚执行规则。下表新增七项证明，覆盖条数不变。四项原文投影对照 `i_153` 的禁令及许可、`i_154` 的处理程序和 `i_155` 的执行权限。抽取记录把审批接在第二项例外末尾，并将罚款与没收价款合写。上述条件分别由规则证明，整条机器核验另计。

### 全量 96 条引文与仓内核验对照表（217 处引文 / 117 项登记定理）

6 个 `.lean` 模块共通过 `.inEdition ⟨"cn_04_010", "2021-04-29"⟩`（7 处）与 `.atPosition`（210 处）内嵌 **217 处**《中华人民共和国海关法》原文引文（`GeneralPowers.lean` 37 处、`Conveyances.lean` 15 处、`GoodsSupervision.lean` 36 处、`ArticlesAndTariffs.lean` 42 处、`SupervisionAndLiability.lean` 84 处、`DetainedProperty.lean` 3 处），覆盖全部分片 96 条（117 项登记定理）。经脚本逐处对照仓内 `CnLawNational/N/Administrative/S010/Part001–002.lean`、`results/national_300_norms/numeric_penalty_catalog.jsonl`（23 条共 34 行）及固定镜像索引 `corpus/catalog/mirror_8cfb75c.json:L3236–L3243`（`articles: 102`，`sha256: 4f6a52d0ebacbdb734ac8a72105dd1bfa3de8b182a42df574e2daec9bb433f3f`），分层结果如下（**0 处措辞异文**）：
- 仓内 `S010` `Norm.quote` 逐字完全一致：**152 处**（单条 137 处 + 多款拼接 15 处）；
- 仓内 `S010` 分句/句末标点规范化后逐字一致（零措辞异文）：**20 处**；
- 仓内 `S010` 骨架首句/结构字段一致、全文依托固定镜像 `8cfb75cfc5`：**27 处**（第 84 条首句截断 1 处 + 分项内容见于 `S010` 结构字段 26 处）；
- 仓内 `S010` 仅存条首引导句、未收录分项细目（分项细目依托固定镜像 `8cfb75cfc5` 与官方全文）：**18 处**——具体为第 60 条第 1 款第（一）项（`ArticlesAndTariffs.lean:L512`，`Part001.lean:L115`）、第 61 条第 1 款第（一）至（二）项（`ArticlesAndTariffs.lean:L632, L635`，`Part001.lean:L118`），以及 **第 86 条第（一）至（十三）项（`SupervisionAndLiability.lean:L693–L717` 及 `L776, L837` 复引共 15 处，仓内 `S010/Part002.lean:L25` `i_145` 仅存条首引导句）**。

| 条款 | 登记定理（117 项） | 对应源码行号 | 引文款项与源码行号（217 处） | 仓内 `S010` / 罚则目录基准 | 核验层级与官方出处 |
| --- | --- | --- | --- | --- | --- |
| 第 1 条 | `art1_legislativePurpose_iff` | `GeneralPowers.lean:L81` | p1 (`GeneralPowers.lean:L70`) | `S010/Part001.lean:L8` | 仓内逐字一致 |
| 第 2 条 | `art2_customsMandate_iff` | `GeneralPowers.lean:L134` | p1 (`GeneralPowers.lean:L99`) | `S010/Part001.lean:L9` | 仓内逐字一致 |
| 第 3 条 | `art3_verticalSystem_iff`、`art3_verticalIndependence_iff` | `GeneralPowers.lean:L167`、`GeneralPowers.lean:L172` | p2 (`GeneralPowers.lean:L152`)、p1 (`GeneralPowers.lean:L155`)、p3 (`GeneralPowers.lean:L157`) | `S010/Part001.lean:L10–L12` | 仓内逐字一致 |
| 第 4 条 | `art4_antiSmugglingPolice_iff`、`art4_branchTransfer_iff` | `GeneralPowers.lean:L246`、`GeneralPowers.lean:L252` | p1 (`GeneralPowers.lean:L190`)、p2 (`GeneralPowers.lean:L226`)、p3 (`GeneralPowers.lean:L229`)、p4 (`GeneralPowers.lean:L232`) | `S010/Part001.lean:L13–L16` | 仓内逐字一致 |
| 第 5 条 | `art5_seizedSmugglingTransfer_iff` | `GeneralPowers.lean:L283` | p2 (`GeneralPowers.lean:L269`)、p1 (`GeneralPowers.lean:L272`) | `S010/Part001.lean:L17–L18` | 仓内逐字一致 |
| 第 6 条 | `art6_directorApproval_iff`、`art6_routineDetention_requires_violation`、`art6_materialDetention_requires_implication`、`art6p2_citizenResidence_absolutely_barred`、`art6p2_outsideZone_higher_threshold_asymmetry`、`art6p3_financialInquiry_iff`、`art6p3_hotPursuit_and_otherPowers` | `GeneralPowers.lean:L312`、`GeneralPowers.lean:L357`、`GeneralPowers.lean:L362`、`GeneralPowers.lean:L410`、`GeneralPowers.lean:L470`、`GeneralPowers.lean:L531`、`GeneralPowers.lean:L538` | p2 (`L299`)、p3.5 (`L302`)、p1.1 (`L337`)、p1.2 (`L340`)、p1.3 (`L343`)、p2 (`L385`)、p3.5 (`L505`)、p3 (`L508`)、p3.6 (`L511`)、p3.7 (`L514`)、p3.8 (`L517`) | `S010/Part001.lean:L19–L21` | 仓内逐字一致 |
| 第 7 条 | `art7_nonInterference_iff` | `GeneralPowers.lean:L557` | p1 (`GeneralPowers.lean:L548`) | `S010/Part001.lean:L22` | 仓内逐字一致 |
| 第 8 条 | `art8_portEntry_iff` | `GeneralPowers.lean:L583` | p1 (`GeneralPowers.lean:L572`) | `S010/Part001.lean:L23` | 仓内逐字一致 |
| 第 9 条 | `art9_goods_vs_articles_entrustment_asymmetry` | `GeneralPowers.lean:L637` | p1 (`GeneralPowers.lean:L599`)、p2 (`GeneralPowers.lean:L602`) | `S010/Part001.lean:L24–L25` | 仓内逐字一致 |
| 第 10 条 | `art10_agency_differentiation` | `GeneralPowers.lean:L698` | p1 (`GeneralPowers.lean:L649`)、p2 (`GeneralPowers.lean:L652`)、p3 (`GeneralPowers.lean:L679`) | `S010/Part001.lean:L26–L28` | 仓内逐字一致 |
| 第 11 条 | `art11_filing_required_when_declaring` | `GeneralPowers.lean:L727` | p1 (`GeneralPowers.lean:L714`)、p2 (`GeneralPowers.lean:L717`) | `S010/Part001.lean:L29–L30` | 仓内逐字一致 |
| 第 12 条 | `art12_cooperation_and_assist_iff`、`art12_violentResistance_triggers_assist` | `GeneralPowers.lean:L749`、`GeneralPowers.lean:L756` | p1 (`GeneralPowers.lean:L735`)、p2 (`GeneralPowers.lean:L738`) | `S010/Part001.lean:L31–L32` | 仓内逐字一致 |
| 第 13 条 | `art13_confidentiality_independent_of_reward` | `GeneralPowers.lean:L790` | p2 (`GeneralPowers.lean:L771`)、p1 (`GeneralPowers.lean:L774`)、p3 (`GeneralPowers.lean:L777`)、p4 (`GeneralPowers.lean:L780`) | `S010/Part001.lean:L33–L36` | 仓内逐字一致 |
| 第 14 条 | `art14_portMovement_iff` | `Conveyances.lean:L88` | p1 (`Conveyances.lean:L63`)、p2 (`Conveyances.lean:L66`)、p3 (`Conveyances.lean:L69`)、p3 (`SupervisionAndLiability.lean:L840`) | `S010/Part001.lean:L37–L39` | 仓内逐字一致 |
| 第 15 条 | `art15_route_subsidiarity` | `Conveyances.lean:L147` | p1 (`Conveyances.lean:L121`) | `S010/Part001.lean:L40` | 仓内逐字一致 |
| 第 16 条 | `art16_priorNotice_iff` | `Conveyances.lean:L190` | p1 (`Conveyances.lean:L163`)、p1 (`SupervisionAndLiability.lean:L773`) | `S010/Part001.lean:L41` | 仓内逐字一致 |
| 第 17 条 | `art17_loadingAndPersonnel_iff` | `Conveyances.lean:L230` | p1 (`Conveyances.lean:L211`)、p2 (`Conveyances.lean:L214`)、p3 (`Conveyances.lean:L217`) | `S010/Part001.lean:L42–L44` | 仓内逐字一致 |
| 第 18 条 | `art18_smuggling_escalation_boundary` | `Conveyances.lean:L280` | p1 (`Conveyances.lean:L258`)、p2 (`Conveyances.lean:L261`) | `S010/Part001.lean:L45–L46` | 仓内逐字一致 |
| 第 19 条 | `art19_transferBar_requires_both` | `Conveyances.lean:L305` | p1 (`Conveyances.lean:L295`) | `S010/Part001.lean:L47` | 仓内逐字一致 |
| 第 20 条 | `art20_domesticTransport_iff` | `Conveyances.lean:L352` | p1 (`Conveyances.lean:L336`)、p2 (`Conveyances.lean:L339`) | `S010/Part001.lean:L48–L49` | 仓内逐字一致 |
| 第 21 条 | `art21_restrictedVesselProhibition_iff` | `Conveyances.lean:L423` | p1 (`Conveyances.lean:L373`) | `S010/Part001.lean:L50` | 仓内逐字一致 |
| 第 22 条 | `art22_forceMajeureReport_iff` | `Conveyances.lean:L454` | p1 (`Conveyances.lean:L441`) | `S010/Part001.lean:L51` | 仓内逐字一致 |
| 第 23 条 | `art23_goodsSupervisionSpan_iff` | `GoodsSupervision.lean:L119` | p1 (`GoodsSupervision.lean:L79`) | `S010/Part001.lean:L52` | 仓内逐字一致 |
| 第 24 条 | `art24p1_restricted_without_license_barred` | `GoodsSupervision.lean:L157` | p1 (`GoodsSupervision.lean:L147`) | `S010/Part001.lean:L53–L55`；`numeric_penalty_catalog.jsonl:L1940–L1941` | 仓内逐字一致 |
| 第 25 条 | `art25_declarationForm_iff` | `GoodsSupervision.lean:L190` | p1 (`GoodsSupervision.lean:L169`) | `S010/Part001.lean:L56` | 仓内逐字一致 |
| 第 26 条 | `art26_immutability_boundary` | `GoodsSupervision.lean:L207` | p1 (`GoodsSupervision.lean:L198`) | `S010/Part001.lean:L57` | 仓内逐字一致 |
| 第 28 条 | `art28p2_exemption_iff`、`art28p2_exemption_orthogonal_to_classification_and_audit` | `GoodsSupervision.lean:L223`、`GoodsSupervision.lean:L864` | p2 (`GoodsSupervision.lean:L214`) | `S010/Part001.lean:L59–L60` | 仓内逐字一致 |
| 第 29 条 | `art29_release_requires_tax_guarantee_or_special` | `GoodsSupervision.lean:L244` | p1 (`GoodsSupervision.lean:L236`) | `S010/Part001.lean:L61` | 仓内逐字一致 |
| 第 30 条 | `art30p2_extension_clamping_divergence`、`art30p3p4_perishable_and_abandoned_iff` | `GoodsSupervision.lean:L311`、`GoodsSupervision.lean:L343` | p2 (`GoodsSupervision.lean:L260`)、p3 (`GoodsSupervision.lean:L330`)、p4 (`GoodsSupervision.lean:L333`) | `S010/Part001.lean:L62–L65`；`numeric_penalty_catalog.jsonl:L1966–L1969` | 仓内逐字/标点规范化一致（零异文） |
| 第 32 条 | `art32_bondedOperations_iff` | `GoodsSupervision.lean:L379` | p1 (`GoodsSupervision.lean:L364`)、p2 (`GoodsSupervision.lean:L367`) | `S010/Part001.lean:L67–L68` | 仓内逐字一致 |
| 第 33 条 | `art33_domesticSale_restricted_requires_license` | `GoodsSupervision.lean:L441` | p2 (`GoodsSupervision.lean:L393`)、p1 (`GoodsSupervision.lean:L421`)、p3 (`GoodsSupervision.lean:L425`) | `S010/Part001.lean:L69–L71` | 仓内逐字/标点规范化一致（零异文） |
| 第 34 条 | `art34_specialZone_iff` | `GoodsSupervision.lean:L458` | p1 (`GoodsSupervision.lean:L449`) | `S010/Part001.lean:L72` | 仓内逐字一致 |
| 第 35 条 | `art35_transit_clearance_iff` | `GoodsSupervision.lean:L498` | p1 (`GoodsSupervision.lean:L477`)、p2 (`GoodsSupervision.lean:L480`)、p3 (`GoodsSupervision.lean:L483`) | `S010/Part001.lean:L73–L75` | 仓内逐字/标点规范化一致（零异文） |
| 第 36 条 | `art36_transitGoods_iff` | `GoodsSupervision.lean:L525` | p1 (`GoodsSupervision.lean:L511`)、p2 (`GoodsSupervision.lean:L514`) | `S010/Part001.lean:L76–L77` | 仓内逐字一致 |
| 第 37 条 | `art37p2p3_seal_and_disposal_iff` | `GoodsSupervision.lean:L548` | p2 (`GoodsSupervision.lean:L535`)、p3 (`GoodsSupervision.lean:L538`) | `S010/Part001.lean:L78–L80` | 仓内逐字一致 |
| 第 38 条 | `art38p3_forceMajeure_exempts_liability` | `GoodsSupervision.lean:L589` | p3 (`GoodsSupervision.lean:L567`)、p1 (`GoodsSupervision.lean:L570`)、p2 (`GoodsSupervision.lean:L573`) | `S010/Part001.lean:L81–L83`；`numeric_penalty_catalog.jsonl:L1962` | 仓内逐字一致 |
| 第 39 条 | `art39_rulemaking_iff` | `GoodsSupervision.lean:L630` | p1 (`GoodsSupervision.lean:L605`) | `S010/Part001.lean:L84` | 仓内逐字一致 |
| 第 40 条 | `art40_unauthorized_rule_rejected` | `GoodsSupervision.lean:L673` | p1 (`GoodsSupervision.lean:L647`) | `S010/Part001.lean:L85` | 仓内逐字一致 |
| 第 41 条 | `art41_origin_iff` | `GoodsSupervision.lean:L691` | p1 (`GoodsSupervision.lean:L682`) | `S010/Part001.lean:L86` | 仓内逐字一致 |
| 第 42 条 | `art42_labResult_requires_customs_certification` | `GoodsSupervision.lean:L722` | p2 (`GoodsSupervision.lean:L707`)、p1 (`GoodsSupervision.lean:L710`) | `S010/Part001.lean:L87–L88` | 仓内逐字一致 |
| 第 43 条 | `art43_advanceRuling_iff` | `GoodsSupervision.lean:L762` | p1 (`GoodsSupervision.lean:L743`)、p2 (`GoodsSupervision.lean:L746`)、p3 (`GoodsSupervision.lean:L749`) | `S010/Part001.lean:L89–L91` | 仓内逐字一致 |
| 第 44 条 | `art44_ipDeclaration_requires_both` | `GoodsSupervision.lean:L795` | p2 (`GoodsSupervision.lean:L780`)、p1 (`GoodsSupervision.lean:L783`) | `S010/Part001.lean:L92–L93` | 仓内逐字一致 |
| 第 45 条 | `art45_ordinary_leapYear_boundary` | `GoodsSupervision.lean:L851` | p1 (`GoodsSupervision.lean:L808`) | `S010/Part001.lean:L94`；`numeric_penalty_catalog.jsonl:L1963` | 仓内逐字一致 |
| 第 46 条 | `art46_personalArticleLimit_iff` | `ArticlesAndTariffs.lean:L87` | p1 (`ArticlesAndTariffs.lean:L79`) | `S010/Part001.lean:L95` | 仓内逐字一致 |
| 第 47 条 | `art47_articleDeclaration_iff` | `ArticlesAndTariffs.lean:L111` | p1 (`ArticlesAndTariffs.lean:L98`)、p2 (`ArticlesAndTariffs.lean:L101`) | `S010/Part001.lean:L96–L97` | 仓内逐字一致 |
| 第 48 条 | `art48_mailbag_iff` | `ArticlesAndTariffs.lean:L141` | p1 (`ArticlesAndTariffs.lean:L127`)、p2 (`ArticlesAndTariffs.lean:L130`) | `S010/Part001.lean:L98–L99` | 仓内逐字一致 |
| 第 49 条 | `art49_postalDelivery_iff` | `ArticlesAndTariffs.lean:L158` | p1 (`ArticlesAndTariffs.lean:L149`) | `S010/Part001.lean:L100` | 仓内逐字一致 |
| 第 50 条 | `art50_tempArticle_and_transitBar_iff` | `ArticlesAndTariffs.lean:L188` | p1 (`ArticlesAndTariffs.lean:L174`)、p2 (`ArticlesAndTariffs.lean:L177`) | `S010/Part001.lean:L101–L102` | 仓内逐字一致 |
| 第 51 条 | `art51_postal_returnable_not_disposed` | `ArticlesAndTariffs.lean:L224` | p1 (`ArticlesAndTariffs.lean:L211`) | `S010/Part001.lean:L103` | 仓内逐字一致 |
| 第 52 条 | `art52_diplomaticPrivilege_iff` | `ArticlesAndTariffs.lean:L241` | p1 (`ArticlesAndTariffs.lean:L232`) | `S010/Part001.lean:L104` | 仓内逐字一致 |
| 第 53 条 | `art53_tariffLevy_iff` | `ArticlesAndTariffs.lean:L259` | p1 (`ArticlesAndTariffs.lean:L250`) | `S010/Part001.lean:L105` | 仓内逐字一致 |
| 第 54 条 | `art54_taxpayer_iff` | `ArticlesAndTariffs.lean:L297` | p1 (`ArticlesAndTariffs.lean:L274`) | `S010/Part001.lean:L106` | 仓内逐字一致 |
| 第 55 条 | `art55_import_vs_export_dutiable_value` | `ArticlesAndTariffs.lean:L342` | p2 (`ArticlesAndTariffs.lean:L317`)、p1 (`ArticlesAndTariffs.lean:L320`)、p3 (`ArticlesAndTariffs.lean:L323`) | `S010/Part001.lean:L107–L109` | 仓内逐字一致 |
| 第 56 条 | `art56_postReleaseDamage_excluded` | `ArticlesAndTariffs.lean:L409` | p1 (`ArticlesAndTariffs.lean:L364`)、p1.1 (`ArticlesAndTariffs.lean:L367`)、p1.2 (`ArticlesAndTariffs.lean:L369`)、p1.3 (`ArticlesAndTariffs.lean:L371`)、p1.4 (`ArticlesAndTariffs.lean:L373`)、p1.5 (`ArticlesAndTariffs.lean:L375`)、p1.6 (`ArticlesAndTariffs.lean:L377`) | `S010/Part001.lean:L110` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 57 条 | `art57_diversion_requires_approval_and_backPayment` | `ArticlesAndTariffs.lean:L446` | p2 (`ArticlesAndTariffs.lean:L428`)、p1 (`ArticlesAndTariffs.lean:L431`) | `S010/Part001.lean:L111–L112` | 仓内逐字一致 |
| 第 58 条 | `art58_adHocExemption_requires_stateCouncil` | `ArticlesAndTariffs.lean:L465` | p1 (`ArticlesAndTariffs.lean:L456`) | `S010/Part001.lean:L113` | 仓内逐字一致 |
| 第 59 条 | `art59_tempDeferral_iff` | `ArticlesAndTariffs.lean:L490` | p1 (`ArticlesAndTariffs.lean:L480`) | `S010/Part001.lean:L114` | 仓内逐字一致 |
| 第 60 条 | `art60_threeMonth_anchor_divergence` | `ArticlesAndTariffs.lean:L587` | p1 (`ArticlesAndTariffs.lean:L509`)、p1.1 (`ArticlesAndTariffs.lean:L512`)、p1.2 (`ArticlesAndTariffs.lean:L514`)、p1.3 (`ArticlesAndTariffs.lean:L516`)、p2 (`ArticlesAndTariffs.lean:L549`)、p3 (`ArticlesAndTariffs.lean:L552`) | `S010/Part001.lean:L115–L117`；`numeric_penalty_catalog.jsonl:L1957–L1958` | 条首核自仓内 `N`，列举分项依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 61 条 | `art61_vs_art60_immediate_conversion_asymmetry` | `ArticlesAndTariffs.lean:L668` | p1 (`ArticlesAndTariffs.lean:L629`)、p1.1 (`ArticlesAndTariffs.lean:L632`)、p1.2 (`ArticlesAndTariffs.lean:L635`)、p2 (`ArticlesAndTariffs.lean:L638`)、p3 (`ArticlesAndTariffs.lean:L641`)、p2 (`SupervisionAndLiability.lean:L1044`) | `S010/Part001.lean:L118–L120` | 条首核自仓内 `N`，列举分项依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 62 条 | `art62_dual_anchor_divergence` | `ArticlesAndTariffs.lean:L731` | p1 (`ArticlesAndTariffs.lean:L690`) | `S010/Part001.lean:L121`；`numeric_penalty_catalog.jsonl:L1959–L1960` | 仓内逐字/标点规范化一致（零异文） |
| 第 63 条 | `art63_post_year_discovery_divergence` | `ArticlesAndTariffs.lean:L801` | p1 (`ArticlesAndTariffs.lean:L754`) | `S010/Part001.lean:L122`；`numeric_penalty_catalog.jsonl:L1961` | 仓内逐字/标点规范化一致（零异文） |
| 第 64 条 | `art64_double_gate_bars_direct_suit` | `ArticlesAndTariffs.lean:L842` | p1 (`ArticlesAndTariffs.lean:L829`) | `S010/Part001.lean:L123` | 仓内逐字/标点规范化一致（零异文） |
| 第 65 条 | `art65_proxyTax_iff` | `ArticlesAndTariffs.lean:L905` | p1 (`ArticlesAndTariffs.lean:L896`) | `S010/Part001.lean:L124` | 仓内逐字/标点规范化一致（零异文） |
| 第 70 条 | `art70_guaranteeRules_iff` | `ArticlesAndTariffs.lean:L922` | p1 (`ArticlesAndTariffs.lean:L913`) | `S010/Part001.lean:L131` | 仓内逐字/标点规范化一致（零异文） |
| 第 71 条 | `art71_enforcementPrinciple_iff` | `SupervisionAndLiability.lean:L84` | p1 (`SupervisionAndLiability.lean:L73`) | `S010/Part001.lean:L132` | 仓内逐字/标点规范化一致（零异文） |
| 第 72 条 | `art72_staffProhibition_iff` | `SupervisionAndLiability.lean:L172` | p1 (`L107`)、p1.1 (`L110`)、p1.2 (`L112`)、p1.3 (`L114`)、p1.4 (`L116`)、p1.5 (`L118`)、p1.6 (`L120`)、p1.7 (`L122`)、p1.8 (`L124`)、p1.9 (`L126`)、p1.10 (`L128`) | `S010/Part001.lean:L133` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 73 条 | `art73_failedExam_bars_duty` | `SupervisionAndLiability.lean:L206` | p4 (`SupervisionAndLiability.lean:L189`)、p1 (`SupervisionAndLiability.lean:L192`)、p2 (`SupervisionAndLiability.lean:L194`)、p3 (`SupervisionAndLiability.lean:L196`) | `S010/Part001.lean:L134–L135`、`S010/Part002.lean:L8–L9` | 仓内逐字/标点规范化一致（零异文） |
| 第 74 条 | `art74_directorAssessment_hierarchy` | `SupervisionAndLiability.lean:L234` | p2 (`SupervisionAndLiability.lean:L221`)、p1 (`SupervisionAndLiability.lean:L224`) | `S010/Part002.lean:L10–L11` | 仓内逐字/标点规范化一致（零异文） |
| 第 75 条 | `art75_externalOversight_separation` | `SupervisionAndLiability.lean:L254` | p1 (`SupervisionAndLiability.lean:L245`) | `S010/Part002.lean:L12` | 仓内逐字/标点规范化一致（零异文） |
| 第 76 条 | `art76_auditSupervision_iff` | `SupervisionAndLiability.lean:L271` | p1 (`SupervisionAndLiability.lean:L262`) | `S010/Part002.lean:L13` | 仓内逐字/标点规范化一致（零异文） |
| 第 77 条 | `art77_modifyOrRevoke_iff` | `SupervisionAndLiability.lean:L289` | p1 (`SupervisionAndLiability.lean:L280`) | `S010/Part002.lean:L14` | 仓内逐字一致 |
| 第 78 条 | `art78_internalSupervision_iff` | `SupervisionAndLiability.lean:L304` | p1 (`SupervisionAndLiability.lean:L296`) | `S010/Part002.lean:L15` | 仓内逐字一致 |
| 第 79 条 | `art79_incompatible_posts_require_separation` | `SupervisionAndLiability.lean:L343` | p1 (`SupervisionAndLiability.lean:L318`) | `S010/Part002.lean:L16` | 仓内逐字一致 |
| 第 80 条 | `art80_complaint_iff` | `SupervisionAndLiability.lean:L363` | p1 (`SupervisionAndLiability.lean:L352`) | `S010/Part002.lean:L17` | 仓内逐字一致 |
| 第 81 条 | `art81_recusal_iff` | `SupervisionAndLiability.lean:L408` | p1 (`SupervisionAndLiability.lean:L376`)、p1.1 (`SupervisionAndLiability.lean:L379`)、p1.2 (`SupervisionAndLiability.lean:L381`)、p1.3 (`SupervisionAndLiability.lean:L383`) | `S010/Part002.lean:L18` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 82 条 | `art82_smugglingLiability_iff` | `SupervisionAndLiability.lean:L489` | p1 (`SupervisionAndLiability.lean:L426`)、p1.1 (`SupervisionAndLiability.lean:L429`)、p1.2 (`SupervisionAndLiability.lean:L431`)、p1.3 (`SupervisionAndLiability.lean:L433`)、p2 (`SupervisionAndLiability.lean:L470`)、p3 (`SupervisionAndLiability.lean:L473`) | `S010/Part002.lean:L19–L21`；`numeric_penalty_catalog.jsonl:L1964–L1972` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 83 条 | `art83p2_dutiable_articles_omission` | `SupervisionAndLiability.lean:L548` | p1.2 (`SupervisionAndLiability.lean:L503`)、p1 (`SupervisionAndLiability.lean:L526`)、p1.1 (`SupervisionAndLiability.lean:L529`) | `S010/Part002.lean:L22`；`numeric_penalty_catalog.jsonl:L1973` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 84 条 | `art84_vs_art82_mandatory_fine_inversion` | `SupervisionAndLiability.lean:L622` | p1 (`SupervisionAndLiability.lean:L601`) | `S010/Part002.lean:L23`；`numeric_penalty_catalog.jsonl:L1965` | 仓内骨架引导/字段一致，全文依托固定镜像 `8cfb75cfc5` 与官方原文 |
| 第 85 条 | `art85_excessSelfUse_no_confiscation` | `SupervisionAndLiability.lean:L666` | p1 (`SupervisionAndLiability.lean:L656`) | `S010/Part002.lean:L24`；`numeric_penalty_catalog.jsonl:L1947` | 仓内逐字一致 |
| 第 86 条 | `art86_regulatoryViolation_iff`、`art86p2_vs_art16_prior_notice_omission`、`art86p7_vs_art14p3_diversion_asymmetry` | `SupervisionAndLiability.lean:L755`、`SupervisionAndLiability.lean:L805`、`SupervisionAndLiability.lean:L882` | 条首 (`SupervisionAndLiability.lean:L691`)；第（一）至（十三）项 (`L693–L717`)；第（二）/（七）项复引 (`L776, L837`)（共 16 处） | `S010/Part002.lean:L25`；`numeric_penalty_catalog.jsonl:L1948` | 条首与 `S010/Part002.lean:L25` (`i_145`) 逐字一致；**仓内骨架仅存条首引导句、未收录第（一）至（十三）项细目**，15 处分项引文依托固定镜像 `8cfb75cfc5` 与官方全文 |
| 第 87 条 | `art87_enterpriseSanction_iff` | `SupervisionAndLiability.lean:L902` | p1 (`SupervisionAndLiability.lean:L892`) | `S010/Part002.lean:L26`；`numeric_penalty_catalog.jsonl:L1949` | 仓内逐字一致 |
| 第 88 条 | `art88_unfiledBrokerage_iff` | `SupervisionAndLiability.lean:L924` | p1 (`SupervisionAndLiability.lean:L915`) | `S010/Part002.lean:L27`；`numeric_penalty_catalog.jsonl:L1950` | 仓内逐字一致 |
| 第 89 条 | `art89_illegalAgency_enterprise_iff`、`art89_art90_entity_vs_individual_ban_asymmetry` | `SupervisionAndLiability.lean:L976`、`SupervisionAndLiability.lean:L1005` | p1 (`SupervisionAndLiability.lean:L940`)、p2 (`SupervisionAndLiability.lean:L942`)、p1 (`SupervisionAndLiability.lean:L961`)、p2 (`SupervisionAndLiability.lean:L964`) | `S010/Part002.lean:L28–L29`；`numeric_penalty_catalog.jsonl:L1951–L1952` | 仓内逐字一致 |
| 第 90 条 | `art90_bribery_enterprise_iff` | `SupervisionAndLiability.lean:L996` | p1 (`SupervisionAndLiability.lean:L937`)、p2 (`SupervisionAndLiability.lean:L944`) | `S010/Part002.lean:L30–L31`；`numeric_penalty_catalog.jsonl:L1953–L1954` | 仓内逐字一致 |
| 第 91 条 | `art91_ipInfringement_iff` | `SupervisionAndLiability.lean:L1025` | p1 (`SupervisionAndLiability.lean:L1016`) | `S010/Part002.lean:L32`；`numeric_penalty_catalog.jsonl:L1955` | 仓内逐字一致 |
| 第 92 条 | `art92_vs_tax_sale_divergence` | `SupervisionAndLiability.lean:L1097` | p1 (`SupervisionAndLiability.lean:L1041`)、p2 (`SupervisionAndLiability.lean:L1047`) | `S010/Part002.lean:L33–L34` | 仓内逐字一致 |
| 第 92 条 | `art92_saleStage_iff`、`art92_saleRecords_iff`、`art92_followUp_iff`、`art92_confiscationAccounts_iff` | `DetainedProperty.lean:L56`、`DetainedProperty.lean:L87`、`DetainedProperty.lean:L109`、`DetainedProperty.lean:L153` | p1 (`DetainedProperty.lean:L294, L318`)、p2 (`DetainedProperty.lean:L142`) | `S010/Part002.lean:L33–L34` | 先售审批、保存通知与罚没上缴分核 |
| 第 93 条 | `art93_remedy_blocks_enforcement` | `SupervisionAndLiability.lean:L1132` | p1 (`SupervisionAndLiability.lean:L1124`) | `S010/Part002.lean:L35` | 仓内逐字一致 |
| 第 93 条 | `art93_routes_iff`、`art93_recordRoutes_iff`、`art93_sale_excludes_routes` | `DetainedProperty.lean:L186`、`DetainedProperty.lean:L220`、`DetainedProperty.lean:L248` | p1 (`SupervisionAndLiability.lean:L1124`) | `S010/Part002.lean:L35` | 两种抵缴、申请法院执行与救济期限证据 |
| 第 94 条 | `art94_inspectionDamage_iff` | `SupervisionAndLiability.lean:L1150` | p1 (`SupervisionAndLiability.lean:L1142`) | `S010/Part002.lean:L36` | 仓内逐字一致 |
| 第 95 条 | `art95_unlawfulDetention_iff` | `SupervisionAndLiability.lean:L1167` | p1 (`SupervisionAndLiability.lean:L1158`) | `S010/Part002.lean:L37` | 仓内逐字一致 |
| 第 96 条 | `art96_staffAccountability_iff` | `SupervisionAndLiability.lean:L1184` | p1 (`SupervisionAndLiability.lean:L1175`) | `S010/Part002.lean:L38`；`numeric_penalty_catalog.jsonl:L1956` | 仓内逐字一致 |
| 第 97 条 | `art97_fiscalViolation_iff` | `SupervisionAndLiability.lean:L1202` | p1 (`SupervisionAndLiability.lean:L1193`) | `S010/Part002.lean:L39`；`numeric_penalty_catalog.jsonl:L1942–L1944` | 仓内逐字一致 |
| 第 98 条 | `art98_confidentialityBreach_iff` | `SupervisionAndLiability.lean:L1219` | p1 (`SupervisionAndLiability.lean:L1211`) | `S010/Part002.lean:L40`；`numeric_penalty_catalog.jsonl:L1945` | 仓内逐字一致 |
| 第 99 条 | `art99_recusalFailure_iff` | `SupervisionAndLiability.lean:L1233` | p1 (`SupervisionAndLiability.lean:L1225`) | `S010/Part002.lean:L41`；`numeric_penalty_catalog.jsonl:L1946` | 仓内逐字一致 |
| 第 100 条 | `art100_throughCargo_partition` | `SupervisionAndLiability.lean:L1297` | p4 (`SupervisionAndLiability.lean:L1252`)、p2 (`SupervisionAndLiability.lean:L1255`)、p3 (`SupervisionAndLiability.lean:L1258`)、p5 (`SupervisionAndLiability.lean:L1261`)、p6 (`SupervisionAndLiability.lean:L1264`)、p7 (`SupervisionAndLiability.lean:L1267`) | `S010/Part002.lean:L42–L48` | 仓内逐字一致 |
| 第 101 条 | `art101_specialZoneBoundary_iff` | `SupervisionAndLiability.lean:L1317` | p1 (`SupervisionAndLiability.lean:L1308`) | `S010/Part002.lean:L49` | 仓内逐字一致 |
| 第 102 条 | `art102_historicalCommencement_boundary` | `SupervisionAndLiability.lean:L1337` | p1 (`SupervisionAndLiability.lean:L1325`) | `S010/Part002.lean:L50`；`numeric_penalty_catalog.jsonl:L1971` | 仓内逐字一致 |

#### 6 项外部配套法规引用未入库 `corpus/` 披露表

下列 6 处跨规范引用仅用于 `scopeNote` 与映射文档中的法源衔接提示，不改变各定理对 2021 版《海关法》原文的忠实建模，且均尚未以全文 Markdown 收录至 `corpus/`：

| 外部配套规范 | 引用条款 | 本 PR 引用位置 | 仓内语料状态与复核边界 |
| --- | --- | --- | --- |
| 《中华人民共和国关税法》（2024-12-01 施行） | 第 51 条（退税申请期延至 3 年） | `ArticlesAndTariffs.lean:L37, L758` 与映射文档 | 未以全文 Markdown 入库 `corpus/`（仅作跨法演进对照；仓内结构化基准见 `CnLawNational/N/Economic/S066/Part001.lean:L107–L108` 与 `mirror_8cfb75c.json:L2028–L2035`，`sha256: 68f5a1d9dc4dfd622d0c127f21348cacd2694b48a9087f8b71e41e8765f7342a`） |
| 《中华人民共和国关税法》（2024-12-01 施行） | 第 66 条（取消纳税前置、保留复议前置） | `ArticlesAndTariffs.lean:L37, L833` 与映射文档 | 未以全文 Markdown 入库 `corpus/`（仅作跨法演进对照；仓内结构化基准见 `CnLawNational/N/Economic/S066/Part001.lean:L132–L133` 与 `mirror_8cfb75c.json:L2028–L2035`） |
| 《中华人民共和国海关行政处罚实施条例》 | 第 9 条（走私罚款“可以并处”幅度） | `SupervisionAndLiability.lean:L24, L478, L605` 与映射文档 | **仓外未入库行政法规引用**（`corpus/` 与 `CnLawNational/N/` 均未收录，仅作跨规范背景提示，待入库核验与法学复核） |
| 《中华人民共和国海关行政处罚实施条例》 | 第 10 条（通谋便利人转依第 9 条处理） | `SupervisionAndLiability.lean:L24, L605` 与映射文档 | **仓外未入库行政法规引用**（`corpus/` 与 `CnLawNational/N/` 均未收录，待入库核验与法学复核） |
| 《中华人民共和国海关行政处罚实施条例》 | 第 22 条第 8 项（运输工具事先通知三项罚则） | `SupervisionAndLiability.lean:L797` 与映射文档 | **仓外未入库行政法规引用**（`corpus/` 与 `CnLawNational/N/` 均未收录，待入库核验与法学复核） |
| 《中华人民共和国海关行政处罚实施条例》 | 第 26 条（企业暂停从事报关业务配套细则） | `SupervisionAndLiability.lean:L896` 与映射文档 | **仓外未入库行政法规引用**（`corpus/` 与 `CnLawNational/N/` 均未收录，待入库核验与法学复核） |
