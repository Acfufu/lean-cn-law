## 海南自由贸易港免税购物失信惩戒若干规定：严重失信认定、二元惩戒矩阵与跨法衔接

> 模块 `CnLaw.Semantics.Administrative.HainanFtp.DutyFreeDiscredit`，命名空间 `CnLaw.Semantics.Administrative.HainanFtp.DutyFreeDiscredit`。

[模型](../../../CnLaw/Semantics/Administrative/HainanFtp/DutyFreeDiscredit.lean)按海南省第六届人民代表大会常务委员会第三十一次会议 2021 年 12 月 1 日通过、海南省人民代表大会常务委员会公告第 97 号同日公布、自 2022 年 1 月 1 日起施行的《海南自由贸易港免税购物失信惩戒若干规定》正式公布文本建模（待补充全国目录键 `hainan_ftp_duty_free_discredit_2022`）。

“十五日”与“三年”期间均经 `CnLaw.Kernel.TimePeriod` 的 `PeriodSpec` 与 `computePeriodEnd` 计算，起算采用 `StartRule.excludeStartDay`（排除起算当日），三年以 `PeriodSpec.years 3` 建模而不作固定日数折算；公示期未开始、已届满或者结束日无法确定时，惩戒适用函数保持 fail-closed。

| 条文 | 核心规范与判定边界 | Lean 证明 |
|---|---|---|
| 第 1 条、第 3 条 | 第 1 条以《中华人民共和国海南自由贸易港法》《海南自由贸易港社会信用条例》等法律、法规和国家有关规定为上位法依据；第 3 条明列自然人、法人和非法人组织三类规制对象，并列举三项列入严重失信主体名单情形：构成犯罪被处以刑罚或者免予刑事处罚；被处以行政处罚且情节严重或者被处以两次及以上行政处罚；其他依法应当列入情形。任一情形成立即产生列入基础，具体名单认定、告知与公示另依第 5 条办理。 | `art3_listed_iff_grounds`、`art3_listed_iff_raw_facts`、`art3_single_serious_vs_ordinary_boundary`、`art3_criminal_ground_lists`、`art3_repeat_penalty_lists`、`art3_no_ground_not_listed` |
| 第 4 条 | 以行政处罚决定书或者司法裁判文书生效之日为起点设十五日信息推送期间；依期间通例排除生效当日，自次日起算，无效日期返回 `.unknown .invalidDate`。 | `art4_push_deadline_2022`、`art4_invalid_date_fail_closed` |
| 第 5 条第 2 款 | 严重失信主体名单公示期为三年，自公示起算日次日起算，按公历年对应日确定结束日；公示期判断包含起算日与结束日，结束日无法确定时返回 `false`。 | `publicity_period_three_years`、`publicity_boundary_inclusive` |
| 第 6—7 条 | 第 6 条对列入名单的法人和非法人组织在公示期内设九项惩戒，第 7 条对列入名单的自然人在公示期内设六项惩戒（含不得享受免税购物政策）；两类措施分别适用，不合并为同一全局枚举；未列入（即使查询日在公示窗口内）或不在公示期内或查询日无效时，两份惩戒列表均为空且 `sanctionAccess?` 返回 `none`。 | `subject_category_asymmetry`、`sanction_matrix_subject_asymmetry`、`nonPublicity_no_sanctions_fail_closed`、`unlisted_no_sanctions_fail_closed`、`art6_art7_sanction_exits_exact`、`art6_art7_listed_vs_unlisted_in_window`、`art7_dutyFreeBan_iff`、`art7_dutyFreeBan_implies_sanction`、`invalid_day_never_triggers_sanction` |
| 第 8 条 | 第 1 款以存在免税购物严重失信行为信息为前提，许可征信机构依法采集并向金融机构提供查询；第 2 款对列入名单的主体，在遵循风险定价原则时可提高贷款利率、财产保险费率和交易佣金，或者依法限制提供贷款、保险、保荐、承销等服务；条文使用“可以”，不强制采取某一措施。 | `art8_credit_info_authorized_iff`、`art8_riskPricing_permitted_iff` |
| 第 9 条 | 免税购物失信信息的归集、共享、公开、异议处理和信用修复五项工作，统一转致《海南自由贸易港社会信用条例》办理，本规定不另行设定独立程序规则。 | `art9_all_matters_complete`、`art9_referral_uniform` |
| 跨法桥接：第 1 条、《海南自由贸易港法》第 29 条第 3 款、《立法法》第 84 条第 3 款 | 第 1 条锚定《中华人民共和国海南自由贸易港法》：封关简并税制前，离岛旅客购买免税物品并提货离岛适用三税免征规则；封关后转由国务院有关部门会同海南省制定的办法调整。作为海南自由贸易港法规，本规定须以法律规定为依据并仅在海南自由贸易港范围内实施，方满足《立法法》第 84 条第 3 款特殊授权要件；经济特区授权决定与浦东新区授权决定不能替代法律规定授权。 | `hainanFtpRegulation_art84_valid`、`upperLaw_bridge_preClosure_departingTraveler`、`upperLaw_bridge_offshoreDutyFree_and_art84`、`upperLaw_bridge_integrated` |

**模型边界与待法学复核事项**

- **期间计算与日历校准（第 4 条、第 5 条第 2 款 · `assumptions` / 待复核）**：十五日及三年期间均排除起算当日。示范定理以全工作日日历核对纯日数终点，未接入法定节假日官方日历；第 4 条法定节假日顺延、第 5 条按公历年对应日确定期间终点及具体公示网站操作均需另行核定。
- **列入条件与外部事实核定（第 3—5 条 · `externalFacts` / 待补解释空白）**：是否构成犯罪、是否属于情节严重、行政处罚次数、其他法定列入依据、文书生效日期、公示起算日期及名单认定程序均属外部核定事实；本模块不界定“情节严重”，不替代个案裁量与名单告知公示程序，公示期终点无法确定时保持 fail-closed。
- **二元惩戒矩阵的适用边界（第 6—7 条 · `scopeNote` / 待复核）**：第 6 条仅适用于法人和非法人组织，第 7 条仅适用于自然人，组织惩戒措施不得移用于自然人；空列表仅表示本条惩戒不可适用，不表示其他法律后果当然不存在；`sanctionAccess?` 仅控制公开惩戒准入，不涵盖第 8 条征信机构与金融机构的独立规则。
- **第 8 条“可以”与合规审查边界（第 8 条 · `scopeNote` / 待复核）**：风险定价原则由外部金融监管与个案核定，条文“可以”不构成采取特定措施的义务；征信信息采集、查询以及个人信息保护、征信合规审查均未在本模块展开。
- **跨法桥接边界（第 1 条及所点名上位法条款）**：桥接定理仅在现有模型口径内核对第 1 条与《海南自由贸易港法》第 29 条第 3 款、《立法法》第 84 条第 3 款及配套授权事实的点对点契合，不构成对本规定整体合法性或者全部上位法约束的穷尽审查，亦不替代法学复核。
