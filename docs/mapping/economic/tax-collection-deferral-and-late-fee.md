## 税收征收管理延期申报与预缴、延期缴纳、滞纳金与擅自减免决定无效

《中华人民共和国税收征收管理法》 · cn_05_012 · 2015-04-24 修正施行 · 核对 2026-12-25

模块 `CnLaw.Semantics.Economic.TaxCollection.DeferralAndLateFee` · 命名空间 `CnLaw.Semantics.Economic.TaxCollection.DeferralAndLateFee`

| 条款 | 条件与边界 | 证明 |
| --- | --- | --- |
| 27.1 | 纳税人或者扣缴义务人身份、不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表、经税务机关核准三要件同时成立时可以延期申报；任一要件被否定即不依本款延期申报；要件未定且可能影响结果时保留未定，要件被否定时即使其余未定也否定。 | `deferredFilingEligibility_established_iff`, `deferredFilingEligibility_negated_iff`, `deferredFilingEligibility_undetermined_cases` |
| 27.2 | 经核准延期办理申报、报送事项的，应当在纳税期内按照上期实际缴纳的税额或者税务机关核定的税额预缴税款。核准成立时按被选定的依据给出预缴金额，只校验被选定金额非负，未被选定的另一金额取值（含负数）不影响结果；核准被否定或未定时不产生金额，不编码为零；被选定金额为负属非法输入，不产生结果；结果金额恒非负且等于两依据之一。核准的延期内还须办理税款结算。 核准成立时两项义务并存，所选金额为负也不改变义务。核准被否定时本款义务列表为空，核准待定时义务仍待定。 | `deferredFilingPrepayment_prior_paid`, `deferredFilingPrepayment_assessed`, `deferredFilingPrepayment_unchosen_irrelevant`, `deferredFilingPrepayment_not_approved_none`, `deferredFilingPrepayment_negative_chosen_none`, `deferredFilingPrepayment_result_nonneg`, `filingObligations_cases`, `filingObligations_prepayment` |
| 31.2 | 纳税人身份、有特殊困难、因该困难不能按期缴纳税款、经省、自治区、直辖市国家税务局、地方税务局批准四要件同时成立，且延期月数大于零、不超过三个月时给出该月数；恰为三个月在上限之内，三个半月超过上限不产生结果，两个半月在上限之内，月数为零或为负不产生结果；任一要件被否定或未定时不产生结果。扣缴义务人不在本款主体范围内。 | `deferredPaymentMonths_some_iff`, `deferredPaymentMonths_result_bounds`, `deferredPaymentMonths_boundary`, `deferredPaymentMonths_unmet_none`, `paymentLimit_agreement` |
| 32 | 下列金额为单笔一般公式的名义值。纳税人未按照规定期限缴纳税款与扣缴义务人未按照规定期限解缴税款是并列触发情形，各有独立输入，任一成立时滞纳金为滞纳税款乘以滞纳天数再乘以万分之五，另一情形未定或被否定不影响结果；两种情形均未成立（均被否定或未定）时不产生金额，不编码为零；滞纳税款为负属非法输入，不产生结果；结果恒非负；滞纳金随滞纳天数单调不减。边界值：滞纳税款20000元滞纳1日为10元、2日为20元，滞纳0日或滞纳税款为零时为零。 | `lateFee_formula`, `lateFee_either_trigger_alone`, `lateFee_no_trigger_none`, `lateFee_negative_amount_none`, `lateFee_result_nonneg`, `lateFee_monotone_days`, `lateFee_boundary_values`, `lateResponse_order`, `lateResponse_amount` |
| 33.2 | 作出减税、免税决定的主体属于地方各级人民政府、各级人民政府主管部门、单位和个人范围，且该决定为违反法律、行政法规规定擅自作出的减税、免税决定时，该决定依本款无效；任一要件被否定只表示不依本款无效，不判断该决定是否因其他规定无效或有效；一要件成立、另一未定时保留未定。该决定依本款无效时，税务机关不得执行并须向上级税务机关报告。适用未定时保留未定，空表只表示本款不触发这两项义务。 | `unauthorizedReliefDecisionVoid_established_iff`, `unauthorizedReliefDecisionVoid_negated_iff`, `unauthorizedReliefDecisionVoid_undetermined_cases`, `reliefFollowUp_cases` |

所引原文逐字核对仓库固定镜像逐条规范层（CnLawNational.N.Economic.S012），全法共94条。既有登记第35、38、39、40、51、52、88条不重证，在审专题涉及的核定、保全、强制执行、检查与罚则条款不在本专题内。资格类判断一律三态（强克莱尼语义），未定只在可能影响结果时传播；金额与延期月数用有理数表示。待法学复核：第27条第2款上期实际缴纳税额与税务机关核定税额二者以何者为预缴依据的选择标准及延期内结算金额；第31条第2款三个月的起算日与到期日历法计算、延期期间滞纳金是否加收；第32条滞纳天数起止日的历法认定。

### 原文与记录的核对范围

[《中华人民共和国税收征收管理法》第27、31至33条及第52条第1款](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html)（2015年修正）。八个投影逐项对应特定记录。第31条第1款区分纳税人缴纳与扣缴义务人解缴，均依法律、行政法规规定或税务机关依法确定的期限。延期申报核准不能单独证明获准延期缴税。投影中的三个月上限与延期月数模型接受的区间相核对。第33条第1款要求纳税人依法办理减税、免税。第2款分两条记录核对决定效力和机关后续义务。以上不表示整条已核验。

第27条第1款分别核对主体和不能按期申报或报送的条件，核准写在许可事项中。第2款的抽取主体承接前款，预缴和结算各有时限。第31条第2款须因该特殊困难而不能按期缴纳，三个月上限另核时点和数量字段。第33条第2款按同款两段引文定位，后段记录以前段所列主体违法擅作减免决定为两项义务的共同前提。

第32条任一路逾期成立即应责令限期缴纳，两路均否定才否定本条触发，其余情形保留未定。模型不判断是否已经发令。事项字段保留两项措施，数量字段另核日率。固定本金以整数分输入，配对同一所属期同一笔税款的滞纳天数，按分精确计算，与有理数公式相符，不作舍入。两路同时成立也只计算一次。未产生金额不能推出免收。

第52条第1款规定因税务机关责任致未缴少缴时不得加收，原因待核不能据此授权收费。天数须另核[《中华人民共和国税收征收管理法实施细则》第42条第2款、第75条](https://www.chinatax.gov.cn/chinatax/n810214/c102374/c102377/c102378/c3575330/content.html)（2016年修正）。延期申请不予批准时条文写期限届满之日，一般规则从届满次日起至实际缴纳或解缴之日止，具体适用留待法学复核。
