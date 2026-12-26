## 印花税纳税人两类、应纳税额、多税目与多方分别计算、营业账簿增加部分

《中华人民共和国印花税法》 · cn_05_063 · 2021-06-10 通过（权威版别键 `2021-06-10`），2022-07-01 施行 · 核对 2026-12-26

模块 `CnLaw.Semantics.Economic.StampDuty.TaxpayerAndCalculation` · 命名空间 `CnLaw.Semantics.Economic.StampDuty.TaxpayerAndCalculation`

| 条款 | 条件与边界 | 证明 |
| --- | --- | --- |
| 1 | 在境内书立应税凭证、进行证券交易的单位和个人为纳税人，在境外书立在境内使用的应税凭证的单位和个人亦应缴纳；两类为本条穷尽列举，任一类成立即为纳税人且另一类未定不影响结论，两类均被否定时地位被否定，其余组合保留未定。 | `taxpayerStatus_established_iff`, `taxpayerStatus_negated_iff`, `taxpayerStatus_undetermined_cases` |
| 8（辅引 4） | 应纳税额按照计税依据乘以适用税率计算，税目、税率依照所附《印花税税目税率表》执行；计税依据越大税额不减，计税依据为零时税额为零，负计税依据或者负税率不产生金额、不编码为零。 | `taxAmount_of_nonneg`, `taxAmount_invalid_none`, `taxAmount_monotone_basis`, `taxAmount_zero_basis` |
| 9 | 同一应税凭证载有两个税目事项并分别列明金额的，按照各自适用的税目税率分别计算；未分别列明金额的，按总金额从高适用税率。从高结果恒不低于分别计算结果，两税率相等时两结果相等；是否分别列明未定、金额越界或者税率为负时不产生金额。 | `twoItemAmount_listed`, `twoItemAmount_unlisted`, `twoItemAmount_undetermined_none`, `twoItemAmount_invalid_none`, `twoItemAmount_unlisted_ge_listed`, `twoItemAmount_equal_rates` |
| 10 | 同一应税凭证由两方当事人书立的，按照各自涉及的金额分别计算应纳税额，合计为两方金额之和乘以适用税率；负金额或者负税率不产生金额。 | `twoPartyAmounts_of_nonneg`, `twoPartyAmounts_invalid_none`, `twoPartyAmounts_sum` |
| 11 | 已缴纳印花税的营业账簿，以后年度记载的实收资本（股本）、资本公积合计金额增加的，按照增加部分乘以适用税率计算应纳税额，增加越多税额不减；合计金额未增加时本条不给出结论，不编码为零税额，负金额或者负税率不产生金额。 | `ledgerIncreaseAmount_of_increase`, `ledgerIncreaseAmount_no_increase_none`, `ledgerIncreaseAmount_invalid_none`, `ledgerIncreaseAmount_monotone_current` |

所引原文逐字核对仓库固定语料（`corpus/national/cn_05_063/articles/`，权威版别键 `2021-06-10`）与逐条规范层（`CnLawNational.N.Economic.S063`），全部 5 条（6 项记录）均已完成输入相关类型化投影与 [NormVerify.lean](../../../CnLaw/Generated/Economic/S063/NormVerify.lean) 完整核验。其余条款分别由同目录 `PriceAndVenue`（第 6、7、12–14 条）与 `ScopeAndAdministration`（第 2–5、15–20 条）覆盖，附表各税目具体税率数值不在本专题内，适用税率由外部核定。待法学复核：营业账簿合计金额减少时是否退税或者抵减以后年度，本条未明示。

### 同一凭证从高计税，哪一方的税额会增加？

[《中华人民共和国印花税法》第8至10条](https://shanxi.chinatax.gov.cn/web/detail/sx-11400-545-1751470)各只有一款。[逐方计算](../../../CnLaw/Semantics/Economic/StampDuty/TaxpayerAndCalculation.lean#L447)以第10条为主引，按各方涉及金额分别计算。第9条决定是否从高，第8条给出金额与税率的乘法。三处引文、版别与款号通过模块末尾的等式关联到原文投影。

| 法条 | 可核对的结论 | 定理 |
| --- | --- | --- |
| 第8条第1款 | 分列时逐项相乘后相加，只取所查询一方的金额。 | `joint_listed_amount` |
| 第9条第1款 | 未分列时用该方合计金额乘该凭证各税目中的最高税率。凭证是否分列待核时依次返回分列、从高两个结果，金额相等只返回一次。仅当该方有正金额适用严格低于最高值的税率时，从高才增加税额。 | `joint_unlisted_amount`, `joint_pending_amounts`, `joint_pending_two_iff` |
| 第10条第1款 | 未分列时两方涉及总额相同即税额相同，即使分项构成不同。 | `joint_same_total_unlisted` |

复现时在模块末尾运行两个 `example`。向 `jointTaxChoices.expected` 传入当事人总数减二、凭证分列状态、前两项、其余项和当事人序号（从零起）。三方例的税率依次为十万分之30、50、100，金额用分。甲涉及 10000、0、10000 分，乙涉及 0、0、20000 分。待核时甲有 13 分和 20 分两种结果，乙只有 20 分。丙涉及 0、1、10000 分，差额仅为 0.0005 分。输出一个单位等于十万分之一分。各方共享同一分列事实，不能跨分支拼接各方结果。

此处假定各方适用同一组已核税目，各方各项计税依据可独立核实，零金额也保留该税目。是否分列税目金额与能否查清各方涉及金额是两个问题。金额归属不明、各方适用税目不同、减免和征收舍入须另核。备选金额不代表可自由选择税率。上表两项接口 `twoItemAmount` 仍只返回确定值或空值。

同一应税合同或应税产权转移书据涉及两方以上纳税人，且未列明各自涉及金额时，[财政部、税务总局公告2022年第22号第三条第（一）项](https://szs.mof.gov.cn/zhengcefabu/202206/t20220629_3822856.htm)规定先从凭证所列金额中扣除列明的增值税税款，再按纳税人平均分摊确定计税依据。此处直接输入已核计税依据，不执行该分摊。
