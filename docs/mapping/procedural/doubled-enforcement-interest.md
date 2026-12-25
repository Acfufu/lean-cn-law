## 加倍支付迟延履行期间的债务利息（《民事诉讼法》第264条、法释〔2014〕8号）

对应语义模块：[`DoubledEnforcementInterest.lean`](../../../CnLaw/Semantics/Procedural/CivilProcedure/DoubledEnforcementInterest.lean)（模块 `CnLaw.Semantics.Procedural.CivilProcedure.DoubledEnforcementInterest`，命名空间 `CnLaw.Semantics.DoubledEnforcementInterest`）。

语料依据：最高法官网[法释〔2014〕8号全文](https://www.court.gov.cn/zixun/xiangqing/6628.html)（2014-08-01 施行），逐字核对第 1、2、3、4、7 条；《民事诉讼法》（2023 年修正，2024-01-01 施行）第 264 条。仓库固定镜像的骨架将该义务登记为 `cn_09_003#art264`，与旧版第 253 条不混用条号。本专题为现行规则正面核验，不主张缺陷，也与 `Contracts/Payment.lean` 互补：后者明确不处理执行中的加倍利息。金额以整分计；加倍部分以放大 40000 倍的整分表示（日万分之一点七五 = 7/40000），一般利息以放大 1000000 倍表示；两者合计时统一到整分 × 1000000，加倍部分须乘换算因子 25，不引入任何舍入规则。

| 法定条款 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 1 条公式：加倍部分 = 除一般债务利息外的金钱债务 × 日万分之一点七五 × 迟延期间；零基数/零期间归零、对基数与日数单调、按基数或期间拆分可加 | `doubledScaled`、`doubledBinding` | `doubledScaled_zero_base`, `doubledScaled_zero_days`, `doubledScaled_mono_base`, `doubledScaled_mono_days`, `doubledScaled_add_days`, `doubledScaled_add_base` |
| 第 1 条「基数不含一般债务利息」：把一般债务利息并入基数会精确抬高结果，差额可复算 | `wrong_base_inflates` | `wrong_base_inflates`, `wrong_base_inflates_strict` |
| 第 1 条两部分结构：一般债务利息按生效文书方法与文书核定计息天数 `generalDays` 单独输入；文书未确定的记零且不要求 `generalDays`；方法或 `generalDays` 待核的记 `none`；合计统一量纲（加倍部分乘 25），一般利息计息基数、计息天数与加倍部分基数、扣除区间分别输入 | `GeneralMethod`, `generalScaled`, `Base`, `baseFen`, `totalScaled`, `scaleFactor` | `general_not_ordered_is_zero`, `general_pending_none`, `base_pending_none`, `total_not_ordered_eq_doubled`, `total_pending_none`, `total_general_days_pending_none`, `total_with_general_scaled` |
| 第 2 条三种起算口径：履行期届满 / 每次分期届满 / 未定期自文书生效；待核时 `none` | `StartRule`, `startAnchor` | `start_period`, `start_installment`, `start_effective`, `start_pending_none` |
| 第 3 条截止与扣除期间：计至履行完毕、划拨提取、拍卖/变卖/以物抵债的成交裁定或者抵债裁定生效、其他方式变价完成之日；仅非因被执行人的申请、对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间不计算加倍部分债务利息；合法区间全称保证非空、扣除越多计息日不增、证据缺失不静默归零 | `Interval`, `grossDays`, `counted`, `countedDays`, `interestScaled`, `intervalBinding` | `counted_eq_some`, `counted_eq_none`, `counted_le_gross`, `counted_antitone`, `counted_days_none_of_start_after_end`, `counted_days_none_of_over_excluded`, `countedDays_eq_some`, `interest_pending_none`, `interest_eq_some`, `interest_eq_some_of_valid` |
| 第 3 条分次履行：按每次履行分段求和，分段与合并一致 | `segmentsScaled` | `segmentsScaled_cons`, `segmentsScaled_append`, `segmentsScaled_split` |
| 第 4 条清偿顺序：财产不足时先清偿金钱债务，再清偿加倍部分；当事人另有约定由外部处理 | `OrderAgreement`, `moneySatisfied`, `doubledSatisfied`, `statutoryAllocate`, `orderBinding` | `statutory_agreed_none`, `statutory_none_some`, `statutory_none_min_explicit`, `statutory_none_total`, `moneySatisfied_le`, `moneySatisfied_le_paid`, `doubledSatisfied_le`, `doubledSatisfied_positive_requires_money_first`, `doubledSatisfied_zero_when_insufficient` |
| 第 7 条时际：以外部核定的施行日为界选择旧规 / 本解释，不硬编码日期 | `Regime`, `regimeAt`, `regimeBinding` | `regime_before`, `regime_from_effective` |

**建模边界**：本模块只核验上述执行场景的加倍部分利息。外币折算（第 5 条）、执行回转（第 6 条）、旧规具体算法均需外部事实，不作数值认定。起算日/截止日（含成交裁定或者抵债裁定生效之日）按半开区间折算为整日数，当日是否计入、节假日顺延均属外部核定；生效文书确定的一般债务利息计息天数与第 3 条第 3 款扣除区间分别输入，仅「非因被执行人的申请，对生效法律文书审查而中止或者暂缓执行的期间及再审中止执行的期间」不计算加倍部分债务利息，上述扣除事由与清偿顺序约定是否成立均属个案事实，本模块不认定。所有引文均为公有领域官方规范文本。

**可复核算例（反空洞锚）**：（1）本金 100000 元 = 10000000 分，迟延 200 日：`doubledScaled = 7 × 10000000 × 200 = 14000000000`，÷40000 = 350000 分 = 3500 元；一般利息按日万分之三（每百万分率 300）计 200 日为 600000000000（÷1000000 = 600000 分 = 6000 元）；合计 `600000000000 + 25 × 14000000000 = 950000000000`，÷1000000 = 950000 分 = 9500 元。（2）期间分离对照：两项基数均为 1000000 分，文书核定一般利息按日万分之三计满 10 日（3000 分），加倍区间 `[0, 10)` 依第 3 条第 3 款分别扣除 0、2、10 日时，合计分别为 4750 分（`some 4750000000`）、4400 分（`some 4400000000`）、3000 分（`some 3000000000`）；未判给一般利息且扣除 2 日时仅计加倍部分 1400 分（`some 1400000000`）。
