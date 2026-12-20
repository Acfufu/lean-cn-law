---

## 物业服务违规收费（PropertyOvercharge）

### 规范依据

- 语料键／待登记法源键：`property_service_interp`（非全国库已登记标识）。
- 条款：第2条，两款。
- 规范名称：《最高人民法院关于审理物业服务纠纷案件
  适用法律若干问题的解释》。
- 版本：2020年修正，2021年1月1日起施行。
- 修正决定：法释〔2020〕17号。
- 官方来源：
  https://www.court.gov.cn/zixun/xiangqing/282621.html
- 历史版本：法释〔2009〕8号第5条。
  https://www.court.gov.cn/zixun/xiangqing/67.html
- 联动规范：《中华人民共和国民法典》第278、944条。
- 背景规范：第938、939条。
- 民法典于2020年5月28日通过，
  2021年1月1日起施行。
- 民法典官方文本：
  https://ipc.court.gov.cn/zh-cn/news/view-371.html

### 建模目标

识别违反合同或者适用规范的扩大收费范围、
提高收费标准及重复收费，并分别核验未付部分的
违规收费抗辩和已经收取部分的返还请求。

本模块不是普通物业费催缴模型，不确定具体费率、
诉讼时效、仲裁协议效力或者最终执行金额。

### 模型与证据

Lean 模块：

`CnLaw.Semantics.CivilCommercial.Contracts.PropertyOvercharge`

命名空间：

`CnLaw.Semantics.PropertyOvercharge`

`Evidence` 采用三值证据状态：

- `yes`：相关事实或规范评价已经确定。
- `no`：相关事实或规范评价已经否定。
- `unknown`：缺少足以确定该事项的证据。

未知不等于否定。

确定不成立或者尚未证成某项请求，不等于已经证明
相反请求成立。

所有金额均以人民币整数分表示，不使用浮点数。

`ChargeFacts` 对应单个争议收费组成部分，
而非整张物业费账单。

不同期间、不同服务项目以及正常分期付款，不因
存在多次收费行为而当然构成重复收费。

### S1：扩围、擅自提价、重复收费与有效调价

#### 中性复核问题

增加收费项目、提高原有收费标准或者再次收取
同一费用时，哪些事实和法律条件能够区分有效收费
与司法解释第2条所规定的违规收费？

#### 规范映射

`breach` 分别识别合同、法律、法规、部门规章
四种违反依据，任一项成立即可建立违反依据。

扩大收费范围与重复收费分别通过
`ChargeKind.scopeExpansion` 和
`ChargeKind.duplicate` 表示。

仅有新增项目或多次付款事实，不当然成立违规收费。

`collectiveDecision` 接收第278条法定共同决定程序
的外部核验结果。

对于第278条第一款第九项的重大事项：

1. 专有部分面积和业主人数参与比例均不少于三分之二。
2. 参与表决面积与人数的同意比例均须过半。
3. 表决资格、面积、人数及决议效力应依法核实。

本模块不重复实现上述一般表决计算。

`validAdjustment` 还要求满足其他适用调价条件，
并且不存在已经认定的独立规范违反。

#### 单变量反例

- 同一扩围事实，仅改变合同违反认定，结论改变。
- 同一重复收费事实，仅改变合同违反认定，结论改变。
- 同一提价事实，仅改变共同决定状态，
  有效调价与擅自提价的结论改变。
- 共同决定成立但存在法规违反，不能据此认定收费有效。
- 表决材料缺失时，既不直接确认有效，也不直接
  将未提供材料等同于未经表决。

#### 并列解释与待复核事项

严格解释 `AdjustmentReading.strict`：

实质性物业费标准调整须满足业主共同决定程序。

既有条款实施解释 `AdjustmentReading.existingTerm`：

若某次金额变化只是依法成立且已生效的既有计价
机制的实施，可能不构成新的重大调价决定。

后一解释是待法学复核的分类口径，不是已经由
最高人民法院明确认可的普遍例外。

合同中的单方调价条款、通知、业主实际缴费，
均不足以自行建立 `existingTermImplementation`。

当既有条款本身违反强制性规范时，两种解释均
不得将该违反消除。

复核重点：既有计价机制的实施与重新决定物业费
标准应如何区分，尤其是价格调整权是否已经依法
授予，以及原有授权是否具有合法效力。

性质：interpretiveGap 候选，尚未经独立法学确认。

分歧证明：`readings_diverge`。

#### 定理

以下名称均位于
`CnLaw.Semantics.PropertyOvercharge` 命名空间。

- `both_yes_iff`
- `either_yes_iff`
- `breach_iff`
- `expansion_rule`
- `duplicate_rule`
- `increase_rule`
- `strict_no_collective_decision`
- `effective_adjustment_not_illegal`
- `readings_diverge`
- `missing_vote_remains_unknown`

### S2：已付与未付分流

#### 中性复核问题

同一账单同时含有依法应付的物业费和违规收费时，
业主能否分别拒付尚未收取的违规部分，并请求返还
已经收取的违规部分？

#### 规范映射

第2条第1款：

`defenseSupport` 核验违规收费、尚待支付的争议
收费请求以及业主提出违规收费抗辩。

第2条第2款：

`refundSupport` 核验违规收费、实际已经收取及
业主提出返还请求。

`refundFen` 仅在返还依据成立且违规收费金额
已经独立确定为正整数分时返回具体金额。

返还依据成立与具体金额已经证成相互区别。

部分已付、部分未付时，可以分别核验不同金额组成
部分，两种救济并不当然互斥。

不能把同一笔金额既作为未付金额，又作为已经收取
金额重复计入。

本模块不实现跨账单交易去重与金额分配，
上述事实须由外部证据核验。

#### 单变量反例

- 只改变实际收取状态，可以改变返还依据。
- 只改变返还请求状态，可以改变返还支持状态。
- 仅有缴费事实，但不存在违规收费，不支持本条返还。
- 已确定存在应返还的违规收费，但金额未确定时，
  不输出具体金额。
- 零分与一分作为精确金额边界分别测试。

#### 其他合理解释

违规收费抗辩是否还涉及已付款后的抵销、重复催收、
确认债务不存在等请求形态，须结合实际诉讼请求
进一步确定。

本模型针对尚待支付的争议收费及已经收取费用的
返还两个核心场景，不否定其他依法成立的救济。

已经认定的违规收费金额是否还存在返还范围、
时效、抵销等独立争议，应在对应规则中处理。

#### 跨条一致性

第278条：

未经依法共同决定的实质性物业费调整不能仅凭
物业服务人通知而取得约束力。

第944条：

`nonUseDefenseExcluded` 仅核验依法依约应付的
收费组成部分、依法依约提供服务及仅以未使用
或者无需服务提出抗辩的情况。

第944条的正常缴费义务不消除第2条规定的
违规收费抗辩及返还依据。

`art944_compatible_with_article2` 证明两条规则
可以同时作用于同一账单的不同收费组成部分。

#### 定理

- `article2_remedies_iff`
- `unpaid_only_no_refund`
- `collection_unknown`
- `refund_exact_fen`
- `refund_amount_missing`
- `refund_zero_not_positive_award`
- `art944_non_use_iff`
- `art944_compatible_with_article2`

### 版本化法源及架构关联（#1864）

- `art2DefenseSource`、`art2RefundSource`：统一使用
  `.pending "property_service_interp" "最高人民法院关于审理物业服务纠纷案件适用法律若干问题的解释"`，
  版别 `2020-12-23`（修改决定法释〔2020〕17号），2021-01-01 施行，
  第2条第1、2款分别定位。`corpus/manifest.json` 有此语料键不代表全国库已登记；
  当前仅待登记，不新增司法解释或覆盖编号，不改变原 `provisionId`。
- `art278MajorSource`、`art278VotingSource`、`art944PaymentSource`：
  民法典 `.registered "cn_03_001"`，版别 `2020-05-28`，2021-01-01 施行，分别锚定
  第278条第1款第9项、第2款及第944条第1款，作为相关或配套规范，
  不重新登记其覆盖。第278条第1款第9项并未逐字规定物业费调价，
  两种调价解释仍需法学复核。

第2条第1款的两个明列集合分别由实际 `LegalModel` 与
`EnumerationMapping` 绑定：

| 原文词项 | 类型化值 |
| --- | --- |
| 擅自扩大收费范围 | `ChargeKind.scopeExpansion` |
| 提高收费标准 | `ChargeKind.rateIncrease` |
| 重复收费 | `ChargeKind.duplicate` |
| 物业服务合同约定 | `ViolationBasis.contract` |
| 法律 | `ViolationBasis.law` |
| 法规 | `ViolationBasis.regulation` |
| 部门规章 | `ViolationBasis.departmentalRule` |

前3项是收费动作，后4项是违反依据（非动作）。`chargeKindMapping`
与 `violationBasisMapping` 分别精确覆盖所列值；普通收费、未知状态和
两种解释标签不是法定明列项。共享动作适配 `chargingActionBinding`
仅表达抽象改变及收费的请求/收取词义成分，不把两者视为均已发生，
也不改变行为类别或推定权限。`basisEvidenceBinding` 对应原有四个
证据字段，`listed_bases_reconstruct_breach` 将明列依据还原为原有
三值违反判断（包括未知与否定）。

`breachBinding`、`adjustmentAuthorityBinding`、`validAdjustmentBinding`、
`illegalChargeBinding`、`defenseBinding`、`refundBinding`、`refundFenBinding`
和 `normalFeeBinding` 的 `expected` 均为原有可执行函数。
`remediesStatementBinding` 绑定 `article2_remedies_iff` 的实际命题；
`rateCandidateBinding` 绑定原候选函数；同一候选的分歧与状态审查
由一个实质 `rateReviewBinding : LegalModel RateReview` 承载，不再分别
登记共享候选模型的两个 `LegalModel Prop`。
`RateReview.disagreement` 是原共同提价事实域上的分歧命题，
`RateReview.candidateNotCurrent` 是逐解释核验是否未进入现行规则集的命题，
两者为独立可检查的结果字段，而非类型别名或仅用于避开重复检查的标签。
`rate_review_disagreement_projection` 保证原分歧命题完全相同；
`rate_review_status_projection` 对任意解释逐一证明状态命题等于原判断，
`rate_review_all_status_projection` 恢复原全称状态命题。
原 `rate_disagreement`、`rate_candidates_unverified` 分别直接证明两项投影，
并以原既有合法条款实施的合成反例验证严格口径成立、既有条款口径不成立，
且两个候选仍未进入现行规则集。分歧不推定候选被采纳或排除。
保留 `property_service_interp:2`、`property-rate-strict`、
`property-rate-existing-term` 原编号。绑定记录不代表法律解释已采纳。
原定理、匿名例子的实质断言、前提及法律效果不变。

### 官方案例校准

最高人民法院第二批涉物业纠纷典型案例，案例一：

曾某诉某经营管理中心物业服务合同纠纷案。

发布日期：2026年12月4日。

https://www.court.gov.cn/zixun/xiangqing/519391.html

公开事实：

- 原收费标准：1800分/月/平方米。
- 第一期间调整为2500分/月/平方米。
- 第二期间调整为2000分/月/平方米。
- 未经业主共同决定进行调整。
- 已付物业费总额：1328400分。
- 法院确认返还违规收费：157440分。

全量核验会编译 `CnLaw/Examples/PropertyOvercharge.lean` 中的案情与退款断言。
独立回放共用这组输入。

```bash
lake build CnLaw.Examples.PropertyOvercharge
lake env lean --run tests/judgments/PropertyOvercharge.lean
```

157440分是裁判公开确认的金额输入，不是模型从
面积、月份及总缴费额重新推导出的结果。

未公开的投票统计、计费明细及其他调价条件
保留未知状态。

案件事实跨越2021年1月1日，仅复现最高法公开
裁判规则，不独立判断新旧法律的时间效力。

最高人民法院2025年12月8日发布的物业服务合同
纠纷典型案例：

https://www.court.gov.cn/zixun/xiangqing/483521.html

其中案例一、二用于正常缴费义务与催缴边界校准，
不作为本模块直接返还金额的证明。

扩围、重复收费、合法调价、既有计价机制实施、
尚未收取的违规收费抗辩：

未在本次指定官方案例集中获得直接对应样本，
仅提供合成场景测试，不标记为裁判回放通过。

`rate_disagreement` 在同一提价事实域中复现两种分类的分歧。`rate_candidates_unverified` 证明候选均未进入现行规则集，留待法学复核。
