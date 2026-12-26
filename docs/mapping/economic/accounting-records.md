## 会计法核算链条、内部监督与责任梯度（`CnLaw/Semantics/Economic/MarketDuties/AccountingRecords.lean`）

[形式化模型](../../../CnLaw/Semantics/Economic/MarketDuties/AccountingRecords.lean)（模块 `CnLaw.Semantics.Economic.MarketDuties.AccountingRecords`，命名空间 `CnLaw.Semantics.MarketDuties.AccountingRecords`）。

本专题依据《中华人民共和国会计法》（2024 年 6 月 28 日修正，2024 年 7 月 1 日施行，`cn_05_004`）第 11、12、14、15、20、21、22、25、35、36、38、40、41、42 条，对会计核算链条、内部监督列举结构、从业禁业与罚款档位进行形式化核验（`data/semantic_coverage/accounting-records.json` 登记其中 13 条新增覆盖条款；第 36 条已由 `MarketDuties/Organizations.lean` 登记，本分片不重复登记）。全部 44 条公开定理由 Lean 4.36.0 内核编译，公理依赖严格限定于 Lean 标准逻辑公理集合 `{propext, Classical.choice, Quot.sound}`（无跳步占位、无自定义公理）。罚款金额统一采用精确整数「分」（1 元 = 100 分）建模，并显式标明裁量性（「可以」）与是否明列法定固定下限。

| 条文 | 核验内容与边界 | 核心定理 |
|---|---|---|
| 第 11 条 | 会计年度固定为公历 1 月 1 日至 12 月 31 日，条文未设行业另行规定例外 | `fiscal_year_iff`、`fiscal_year_has_no_sector_override` |
| 第 12 条 | 外币记账须以人民币以外的货币为主且只能选定其中一种；编报的财务会计报告应当折算为人民币，未折算为人民币即违反第 2 款且与记账本位币选择无关 | `only_one_functional_currency`、`single_foreign_requires_dominant`、`reporting_currency_iff`、`reporting_currency_negated_non_rmb`、`reporting_currency_independent_of_book_currency` |
| 第 14 条第 5 款、第 15 条第 1 款、第 20 条第 1 款 | 显式区分原始凭证与记账凭证：记账凭证、会计账簿登记与财务会计报告三个下游环节均须依据经过审核的法定上游输入 | `event_starts_the_chain`、`accounting_voucher_needs_audited_original`、`report_needs_audited_ledger`、`every_downstream_stage_needs_audit` |
| 第 14 条第 4 款 | 原始凭证各项内容均不得涂改；金额错误只能由出具单位重开；非金额错误可重开或更正并加盖出具单位印章 | `alteration_always_barred`、`amount_error_must_be_reissued`、`other_error_may_be_corrected`、`voucher_correction_iff` |
| 第 21 条 | 法定签署岗位基数为三项，设置总会计师的单位增至四项；是否设置总会计师待核时返回 `none`，不静默按三项处理 | `base_signers_are_three`、`chief_accountant_signers_are_four`、`undetermined_chief_accountant_is_none`、`chief_accountant_adds_exactly_one` |
| 第 22 条 | 中文始终必需；同时使用民族文字须在民族自治地方，同时使用一种外国文字须属境内涉外法定主体，单独使用民族文字或外国文字均违反本条 | `minority_alone_is_not_enough`、`foreign_alone_is_not_enough`、`minority_coscript_requires_autonomous_region`、`foreign_coscript_requires_foreign_entity`、`chinese_is_always_required` |
| 第 25 条 | 单位须建立健全内部会计监督制度并纳入本单位内部控制制度；第（五）项「国务院财政部门规定的其他要求」属开放列举 | `internal_control_list_is_open` |
| 第 35 条第 2 款 | 出纳不得兼任稽核、会计档案保管及收入、支出、费用、债权债务账目登记；六项为封闭列举，清单外岗位不因本款而被禁止 | `cashier_ban_covers_every_listed_post`、`cashier_unlisted_post_not_barred_by_art35p2` |
| 第 36 条 | 担任会计机构负责人的附加资格条件为析取关系：会计师以上专业技术职务资格或者三年以上会计工作经历（满足其一即可） | `qualification_is_a_disjunction` |
| 第 38 条、第 40 条第 3 款、第 41 条 | 会计职务相关违法被依法追究刑事责任的终身禁业；未追责且触发第 40 条第 3 款或第 41 条会计人员禁业条件的五年禁业；刑事追责待核时保持 `pending`，不静默降级 | `disbarment_lifetime_iff`、`disbarment_five_years_iff`、`disbarment_none_iff`、`disbarment_undetermined_criminal_pending`、`criminal_conviction_bars_permanently`、`serious_violation_bars_five_years`、`art41_accounting_bars_five_years`、`lifetime_does_not_collapse_to_five_years` |
| 第 40、41、42 条 | 2024 年修正后全部定额档均为「可以」裁量罚款；第 40 条一般档无固定下限，单位 20 万元上限与第 41 条定额下限精确相接；第 41 条以违法所得 20 万元（`20000000` 分）为界切换定额与 1–10 倍档；第 40/41/42 条各自一般与严重档首尾相接 | `all_bands_are_discretionary`、`art40_general_bands_have_no_fixed_floor`、`art40_unit_cap_meets_art41_fixed_floor`、`art41_unit_threshold_neighbors`、`art41_multiple_exceeds_fixed_cap`、`art40_serious_person_overlaps_art41_general_person`、`art41_and_art42_share_the_same_floor`、`art40_art41_art42_tiers_contiguous` |

**规范边界与 2024 年罚款结构说明**：

- **第 40 条与第 41 条单位档在 20 万元处精确相接。** 2024 年修正后，第 40 条一般档对单位可以并处 20 万元以下罚款（无固定下限，`0..20000000` 分）、对责任人员 5 万元以下（`0..5000000` 分）；情节严重的单位 20–100 万元（`20000000..100000000` 分）、责任人员 5–50 万元（`5000000..50000000` 分）。第 40 条一般档单位上限与第 41 条单位定额下限均为 20 万元（`art40_unit_cap_meets_art41_fixed_floor`），不存在旧版时期的十五万元空档。
- **第 41 条 20 万元临界点与全称倍数突破。** 第 41 条单位罚款在违法所得 199999.99 元（`19999999` 分）适用 20–200 万元定额档，在 200000.00 元（`20000000` 分）切换至 1–10 倍档且上下限仍为 20–200 万元连续衔接，在 200000.01 元（`20000001` 分）起 10 倍上限即达 2000000.10 元（`art41_unit_threshold_neighbors`）。全称定理 `art41_multiple_exceeds_fixed_cap` 证明只要违法所得严格超过 20 万元，10 倍上限必然高于 200 万元定额上限。
- **区间交叠与跨条相接。** 第 40 条情节严重责任人员档（5–50 万元）与第 41 条一般责任人员档（10–50 万元）在 10–50 万元区间交叠（`art40_serious_person_overlaps_art41_general_person`），两条款触发事实独立，区间交叠不表示同一行为可并罚。第 41 条定额下限与第 42 条违法行为人（涵盖单位与个人）一般档下限同为 20 万元（`art41_and_art42_share_the_same_floor`），第 40、41、42 条各自一般档与严重档均首尾相接（`art40_art41_art42_tiers_contiguous`）。
- **建模边界。** 第 25 条第（五）项具体内容、第 40 条第 1 款十项行为的事实认定、各条的责令限期改正、警告、通报批评、没收违法所得、公职人员处分与刑事追责均留作外部核定；第 14 条第 2 款「及时送交」、第 27 条「立即报告」等无量化天数的表述不擅自填充天数。
- **版本与语料。** 全部法源定位统一使用 `family` 的 `2024-07-01` 版别键，全部引文逐字核对自 `corpus/national/cn_05_004/articles/`（固定镜像 `lexifina/china-law@8cfb75cf` 的 2024 年修正《会计法》）。
