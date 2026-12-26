## 烟叶税法全法形式化映射（第1至10条）

[《中华人民共和国烟叶税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193027/content.html)（2017-12-27 通过，2018-07-01 施行，`cn_05_050`，权威版别键 `2017-12-27`）。模块 `CnLaw.Semantics.Economic.Taxation.TobaccoLeafTax`，命名空间 `CnLaw.Semantics.TobaccoLeafTax`。

| 条款 | 条件与边界 | 证明 |
| --- | --- | --- |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L133) | 纳税人须同时满足境内、依照烟草专卖法规定收购烟叶、收购者为单位三要件，任一被否定即非纳税人，无被否定而有未定则保持待核；非纳税人不负缴纳义务，纳税人未依法缴纳时违背义务。 | `taxpayer_iff`, `taxpayer_negated_of_any_negated`, `taxpayer_undetermined_propagates`, `taxPaymentCompliance_established_iff`, `taxPaymentCompliance_negated_iff` |
| [第2条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L91) | 烟叶税征税对象为烤烟叶、晾晒烟叶两类，法定枚举恰有两项且覆盖全部类型构造子。 | `leafKinds_count`, `leafKind_mem_leafKinds` |
| [第3条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L244) | 计税依据为纳税人收购烟叶实际支付的价款总额，按分精确汇总且满足空表为零、逐项累加与分批可加性。累计结果等于明细之和。 | `taxBaseTotal_nil`, `taxBaseTotal_cons`, `taxBaseTotal_append`, `taxBaseTotal_eq_sum` |
| [第4条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L302) | 法定税率固定为百分之二十，以有理数交叉相乘精确校验任意正分母税率，分母为零失败关闭返回待核。 | `rateMatchesStatutory_zero_den`, `rateMatchesStatutory_established_iff`, `rateMatchesStatutory_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L366) | 应纳税额为实际支付价款总额乘以百分之二十，以百分之一分为单位精确计分子，不作舍入；零价款税额为零，且随价款单调不减并满足分笔可加性。待核明细的所有取舍方案均吻合时确认给定税额，均不符时排除，其余待核。待核总额为正时，两端税额均待核。 | `taxDue_zero`, `taxDue_twenty_percent`, `taxDue_mono`, `taxDue_additive`, `taxAmountMatch_established_iff`, `taxAmountMatch_negated_iff`, `taxAmountMatch_undetermined_iff`, `taxAmountMatch_endpoints` |
| [第6条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L425) | 烟叶税征收管理须同时满足由税务机关实施、依照本法有关规定、依照税收征收管理法有关规定三要件，任一被否定即不合法。 | `administrationLawful_established_iff`, `administrationLawful_negated_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L484) | 纳税人向烟叶收购地的主管税务机关申报缴纳；收购地或配置机关为空时失败关闭返回空值，条文不保证不同收购地对应不同机关，多个收购地可同属同一主管机关。 | `competentAuthority_of_place`, `competentAuthority_empty_none`, `competentAuthority_none_iff`, `competentAuthority_same_authority_allowed` |
| [第8条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L549) | 纳税义务发生时间为收购烟叶的当日，不提前亦不递延。 | `obligationDay_eq_acquisition` |
| [第9条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L604) | 按月计征，申报日与缴税日均须落在纳税义务发生月终了之日起十五日内（含端点），同月各日共享同一期限，非法公历日期失败关闭返回空值；本条覆盖索引已由既有跨法期限专题统一登记。 | `monthlyFilingTimely_invalid_none`, `monthlyFilingTimely_some_true_iff`, `monthlyFilingTimely_same_month_eq` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L683) | 自 2018-07-01 起本法施行且 2006-04-28 暂行条例同时废止，此前尚未触发本条生效与废止，非法公历日期失败关闭返回空值。 | `lawEffectivePhase_invalid_none`, `lawEffectivePhase_inForce_iff`, `lawEffectivePhase_preCommencement_iff`, `lawEffectivePhase_cutoff_boundary` |

全法 10 条共 11 组规范记录均已逐字核对官方语料并通过逐条原文—规则机器核验。价款总额中价外补贴等配套口径、申报舍入规则、跨地区收购分别申报及法定节假日顺延由配套税法与税收征管规范另核，本专题未主张立法缺陷。

### 待核价款能否解释给定税额

[国家税务总局《中华人民共和国烟叶税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193027/content.html)第3、4、5条各第1款依次确定实际支付价款总额、20%税率和乘法公式。[taxAmountMatch](../../../CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean#L800) 对同一纳税人同一计税范围内的每种事实组合分别计算。已确认计入的明细固定，已排除的明细不输入。待核明细须能各自整笔取舍，不能把互斥选项当成独立明细。按[财税〔2018〕75号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5202430/content.html)，价外补贴统一按烟叶收购价款的10%计算。须先在模型外合并联动的价款和补贴，能以整分表示时再输入。价款归属和申报舍入另核。

例如已确认 1001 分，另有 2 分和 5 分待核。可能的总额只有 1001、1003、1006、1008 分。税额以百分之一分计，20060 对应只计入 2 分，故仍待核。20080 要求另计 3 分，即使处在上下限之间也可排除。若只有 0 分待核，20020 则确定吻合。

枚举规模随待核笔数呈指数增长，适合小组明细复核。

在仓库根目录运行 `lake env lean CnLaw/Semantics/Economic/Taxation/TobaccoLeafTax.lean` 可复现末尾算例和全称证明。运行 `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_050 --articles 3,4,5` 可核对各款原文和字段。
