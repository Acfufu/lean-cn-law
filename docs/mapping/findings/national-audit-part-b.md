# 法条与 Lean 4 声明映射：全国 300 部现行法律语义体检与 Z3 发现（经济法、社会法、生态环境法、刑法与诉讼程序法）

> 本分片由 `python scripts/sync_registry.py --sync-mapping` 自动汇总至 [`docs/legal-mapping.md`](../../legal-mapping.md)。

## 全国 300 部现行法律语义体检与 Z3 发现：第五至八法律部门纯 Lean 4.36.0 形式化证明

围绕全国 300 部现行法律语义体检留存清单中的**经济法、社会法、生态环境法、刑法、诉讼与非诉讼程序法**共 **182 项**候选（含 **81 项**高优先级疑似立法技术瑕疵），以及 M3.4 Z3 数值与边界求解器在上述部门尚未证成的全部 **8 项**发现，本批次采用纯 Lean 4.36.0（零 Mathlib、零 `sorry`、零 `admit`、零 `native_decide`、零自定义公理，全部仅依赖 `{propext, Classical.choice, Quot.sound}`）完成 **130 项**新候选的数学与逻辑形式化证明（新增 **142 条**公开定理，覆盖 4 个独立部门模块），并将 **13 项**已有仓内证明的候选精确交叉链接至对应既有模块；其余 **39 项**属于开放概念教义解释或跨法配套裁量问题，已如实登记为 `doctrinal_review_only` 交由法学专家复核，绝不构造空洞定理充数。

- **高优先级覆盖率**：**81 / 81（100.0%）**（69 项新证 + 12 项既有证明交叉链接）
- **Z3 遗留发现闭合率**：**8 / 8（100.0%）**（7 项新证 + 1 项交叉链接至 `LaborDispatchFine.lean`）
- **机读索引与审阅清单**：[Part B 证明总索引](../../../results/national_300_semantic_audit/proof_index_part_b.json) · [经济法清单](../../../reports/national_300_semantic_audit/05_economic.md) · [社会法清单](../../../reports/national_300_semantic_audit/06_social.md) · [生态环境法清单](../../../reports/national_300_semantic_audit/07_ecological_environment.md) · [刑法清单](../../../reports/national_300_semantic_audit/08_criminal.md) · [程序法清单](../../../reports/national_300_semantic_audit/09_procedural.md)

### 分部门覆盖总览

| 法律部门 | 清单总数 | 高优先级（已证/总数） | 本批次新证候选 | 既有证明交叉链接 | 仅法学教义复核 | 对应新 Lean 模块与公开定理数 |
|---|---:|---:|---:|---:|---:|---|
| 经济法 | 72 | 42 / 42 | 57 | 5 | 10 | [`Economic.lean`](../../../CnLaw/Findings/NationalAudit/Economic.lean)（61 条） |
| 社会法 | 29 | 12 / 12 | 19 | 4 | 6 | [`Social.lean`](../../../CnLaw/Findings/NationalAudit/Social.lean)（22 条） |
| 生态环境法 | 46 | 17 / 17 | 27 | 3 | 16 | [`Ecological.lean`](../../../CnLaw/Findings/NationalAudit/Ecological.lean)（31 条） |
| 刑法 | 12 | 6 / 6 | 10 | 1 | 1 | [`CriminalProcedural.lean`](../../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean)（第一部分） |
| 诉讼与非诉讼程序法 | 23 | 4 / 4 | 17 | 0 | 6 | [`CriminalProcedural.lean`](../../../CnLaw/Findings/NationalAudit/CriminalProcedural.lean)（共 28 条） |
| **合计** | **182** | **81 / 81** | **130** | **13** | **39** | **4 个模块 · 142 条公开定理** |

### 核心新证专题与代表定理索引

| 法律部门与模块 | 代表法律与条款 | 证明结论摘要 | 代表公开定理 |
|---|---|---|---|
| 经济法（`CnLaw.Findings.NationalAudit.Economic.*`） | 《公路法》第 74 条（Z3 `ec46f3daec35`）、《反洗钱法》第 55 条、《出口管制法》第 34/36 条、《船舶吨税法》第 4/9 条、《关税法》第 14 条 | 证成零所得 2 万元 vs 1 元所得 3 元倒挂及 `(0, 20000/3)` 区间；1,000 万元临界点 +150 万元断崖与重叠带；出口管制 +200 万/+20 万断崖；4–23 净吨 30 日执照永久免税套利；配额内暂定税率倒挂及单调修法补丁。 | `highway_art74_inversion_band`、`aml_art55_cliff_and_overlap_witness`、`exportControl_art34_cliff_witness`、`tonnageTax_art4_art9_exemption_arbitrage_band`、`tariff_art14_universal_inversion_and_patch` |
| 经济法（`CnLaw.Findings.NationalAudit.Economic.*`） | 《资源税法》第 3/4/6/16 条、《个人所得税法》第 2/3/12/13 条、《预算法》第 77/82 条、《数据安全法》第 45/48 条、8 处失效旧法援引与 6 处零基数比例罚 | 证成跨从价/从量“从高适用税率”无单价无关全序；SI 量纲指数证明“每秒五十毫帕”`(1,-1,-3) ≠ (1,-1,-1)`；非居民前四项税率真空及 91 日境外经营申报冲突；乡镇无常委会致第 82 条落空；第 45/48 条个人档倒挂；价格/广告/质检/反垄断/商检/种子法零基数坍缩与 8 处失效旧法引用。 | `resourceTax_art4_advalorem_vs_specific_incomparable`、`resourceTax_art16_viscosity_dimension_mismatch`、`pit_art2_art3_nonresident_four_categories_rate_vacuum`、`budget_art82_township_reapproval_empty`、`zero_base_proportional_fine_collapses`、`economic_stale_external_refs_all_inactive` |
| 社会法（`CnLaw.Findings.NationalAudit.Social.*`） | 《安全生产法》第 92 条、《境外非政府组织境内活动管理法》第 31 条、《劳动合同法》第 97 条、《反家庭暴力法》第 30–32 条、《矿山安全法》第 37 条、《慈善法》第 58 条 | 证成 10 万元临界点 +10 万元最低罚断崖；3 月 31 日后出意见致报送无自然数解；按月模型中，第 82 条窗口整体早于施行月当且仅当用工始于 2007 年 1 月或更早，该月入职的满一年节点恰在施行月；送达晚于第 5 日致保护令复议期先于知悉届满；伤亡一般矿山事故调查主体互斥；第 58 条“或者”德摩根冲突与补丁。 | `workSafety_art92_min_fine_cliff_witness`、`ngo_art31_late_opinion_unsat`、`laborContract_art97_legacy_employee_sanction_vacuum`、`laborContract_art97_month_boundary`、`domesticViolence_art30_art31_art32_expired_before_service`、`mineSafety_art37_clashes_with_reg_art19_when_casualties`、`charity_art58_or_de_morgan_conflict_and_patch` |
| 生态环境法（`CnLaw.Findings.NationalAudit.Ecological.*`） | 《草原法》第 66–69 条（Z3 `c1a663a83fa4`/`42d2947c0492`/`4b325d8ddf50`）、《森林法》第 77 条（Z3 `39900e7dd2bd`）、《水土保持法》第 20/23/51 条（Z3 `506df5d98e5d`）、《青藏高原生态保护法》第 56 条、《生态环境法典》第 92/93/1174/1183/1226 条 | 证成全部 5 项生态领域 Z3 零所得倒挂及第 69 条双参数产值倒挂（120 万 vs 2 元）；10 万元临界 +90 万元断崖；25 度临界坡度重叠；碳配额逾期罚款未乘数量之双读法分歧；能源/野保/可再生能源/法典零基数坍缩及海岛/循环经济/法典/野保/土地/森林矩阵缺口。 | `grassland_art66_art67_inversion_witness_and_band`、`grassland_art69_witness_and_universal_band`、`forest_art77_inversion_witness_and_band`、`soilWater_art51_inversion_witness_and_band`、`qinghaiTibet_art56_min_fine_cliff_witness`、`ecoCode_art1226_unit_vs_total_divergence`、`soilWater_art20_art23_overlap_at_25_and_patch` |
| 刑法（`CnLaw.Findings.NationalAudit.CriminalProcedural.*`） | 《刑法》第 37 条之一、第 69 条、第 145–148 条、第 165 条、第 205/206/208 条、《反间谍法》第 62 条、《反有组织犯罪法》第 36/37 条 | 证成有期徒刑吸收拘役在 `6 ≤ im < det ≤ 12` 全区间加罪反减刑（12 月→6 月）；购买伪造发票（5 年）重于伪造出售及增虚开反降为 3 年；第 145–148 条未销售零基数罚金坍缩；缓刑期满职业禁止起算为空；第 165 条以损入罪与按利量刑失配；第 62 条 16 状态真值表唯一漏项。 | `criminal_art69_universal_inversion_and_patch`、`criminal_art208_double_sentencing_inversion`、`criminal_art145_to_148_zero_sales_no_positive_fine`、`criminal_art37_1_probation_start_date_empty`、`criminal_art165_para2_guilty_without_para1_tier`、`counterEspionage_art62_non_confiscable_related_property_gap` |
| 诉讼与非诉讼程序法（`CnLaw.Findings.NationalAudit.CriminalProcedural.*`） | 《海事诉讼特别程序法》第 86/108 条、《引渡法》第 18/25 条（Z3 `241d186f57b0`）、《仲裁法》第 47/51/67/82 条、《刑事诉讼法》第 40/96/156/160/172/175/193/236/268 条、《民事诉讼法》第 37–39/200 条、《农村土地承包经营纠纷调解仲裁法》第 24/25/31/34/35 条 | 证成第 86 条“或/或”德摩根直接抵触；第 25 条 7 日报请与 10 日意见期倒挂（第 8–10 日冲突窗口）；临时仲裁机构盖章不能；5 工作日开庭通知压缩 10 日答辩期；反请求申请人缺席死锁；第 200 条法定代理人候选池空集；自诉律师阅卷权倒挂；第 108 条重复计息或无终点分歧。 | `maritimeProcedure_art86_de_morgan_contradiction_and_patch`、`extradition_art25_premature_approval_witness_and_window`、`arbitration_art67_art82_adhoc_seal_impossible`、`ruralLandArb_art25_art31_hearing_cuts_defense_period`、`civilProc_art200_empty_representative_pool`、`maritimeProcedure_art108_guarantee_double_interest_or_indeterminate` |

> 完整 182 项候选逐条映射（含 13 项既有证明精确声明链接与 39 项 `doctrinal_review_only` 理由）见 [`results/national_300_semantic_audit/proof_index_part_b.json`](../../../results/national_300_semantic_audit/proof_index_part_b.json)。
