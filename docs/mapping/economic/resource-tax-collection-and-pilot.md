## 资源税征收管理、申报期限、水资源税试点与施行废止

[《中华人民共和国资源税法》](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/zys/202005/t453526.html)（2019-08-26 通过，2020-09-01 施行，`cn_05_056`，权威版别键 `2019-08-26`）。模块 `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot`，命名空间 `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot`。

| 法条与证明 | 事实与结论 | 定理 |
| --- | --- | --- |
| [第9条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L61) | 资源税须由税务机关同时依照本法及《税收征收管理法》征收管理；税务机关与自然资源等相关部门须建立工作配合机制并加强征管。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.collectionAuthority_established_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.collectionAuthority_negated_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.interAgencyCooperation_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L127) | 销售应税产品的纳税义务发生时间为收讫销售款或取得索取销售款凭据当日，自用为移送当日；无效公历日期失败关闭返回空值。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.taxObligationDate_some_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.taxObligationDate_invalid_none` |
| [第11条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L158) | 纳税人须向位于应税产品开采地或者生产地的税务机关申报缴纳资源税。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingVenue_established_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingVenue_negated_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L211) | 按月或按季为一般申报周期，仅在不能按固定期限计算缴纳时方可按次申报；申报缴款期限为月/季终了或纳税义务发生之日起十五日内（精确公历日计数，无效或倒置日期保持未决）。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingPeriodMode_fixed_established`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingPeriodMode_perTransaction_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingDeadline_invalid_undetermined`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.filingDeadline_exact_boundaries` |
| [第13条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L293) | 纳税人、税务机关及其工作人员违反本法规定的，转致《税收征收管理法》及有关法律法规追究法律责任。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.legalLiability_eq` |
| [第14条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L352) | 国务院试点征收水资源税与征税停征水资源费双分量独立判定；差别税率须综合当地水资源状况、取用水类型与经济发展情况；试点办法由国务院规定并报全国人大常委会备案；自 2020-09-01 施行起五个自然年内（截止 2025-09-01）须报告试点情况并及时提出修法建议。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.waterTaxPilot_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.waterDifferentialRate_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.waterPilotRules_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.waterPilotReport_boundaries` |
| [第15条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L474) | 中外合作开采陆上、海上石油资源企业一般依法缴纳资源税；2011-11-01 前（不含当日）依法订立的合同在有效期内继续缴纳矿区使用费而不缴资源税，期满后依法缴纳资源税；无效日期失败关闭。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.sinoForeignPetroleum_invalid_date`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.sinoForeignPetroleum_cutoff_boundaries` |
| [第17条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L520) | 自 2020-09-01 起本法施行且 1993-12-25 《中华人民共和国资源税暂行条例》同时废止；2020-08-31 及之前否定，无效公历日期保持双未决。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.commencementAndRepeal_iff`, `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.commencementAndRepeal_boundaries` |

所有日期与自然年期间均复用 `CnLaw.TimePeriod.Ymd` 精确公历运算。第9条第1款上游规范抽取记录省略了“依照本法和《中华人民共和国税收征收管理法》的规定”跨法依据，本模块在可执行规则中完整保留并在逐条核验中将该段作为无投影原文映射单独留存。

### 同一笔税款分日申报和缴纳

按[第10至12条](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/zys/202005/t453526.html)，假设已确认某笔应税销售以2024年10月2日取得索款凭据为触发事件，按季申报。起算日为12月31日。向开采地税务机关于2025年1月14日申报、15日缴款，均在原始期限内。缴款改到16日即超出该窗口，其余条件符合而缴款日期缺失则待查。[税务总局2025年度征期通知第一项](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/swzsgl/202412/t474693.html)也将该年1月的申报纳税期限列至15日。

第10条唯一款（i_18）取收款、取得凭据或应税自用移送日。第11条唯一款（i_19）对两次办理分别核开采地或生产地税务机关。第12条第1款（i_20）只在不能按固定期限计算缴纳时允许按次，第2款（i_21）分别规定固定期末和按次当日起十五日窗口。抽取记录中，第10条另列条件，第12条第1款的按次条件保留在行为字段，第2款另列两个时限。事件取舍与实际周期核定另查，仅适用于本法施行期间的应税事项，调用前须核实。模型沿用起算日到第15日两端均含的比较，早于起算日的记录待查。节假日顺延、延期和责任不在此判断内。

| 条文 | 检验 | 定理 |
| --- | --- | --- |
| [第10条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L938) | 按次取有效的事件当日。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.transaction_anchor_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1089) | 无效事件日对任何方式都不产生起算日。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.invalid_event_no_anchor` |
| [第11条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L981) | 日期缺失时，只有非税务机关或两地均排除才明确不符。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.handling_missing_date_iff` |
| [第11条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1036) | 有效且未倒置时，机关身份、两地之一与不晚于截止日须同时满足。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.handling_on_time_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1078) | 按月取当月最后一日。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.monthly_anchor_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L943) | 季末月份为当月起三个连续月份中唯一的三的倍数，取该月末日。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.quarter_anchor_bounds` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1045) | 2024年2月5日收款，按月、按季、按次的基准日分别为2月29日、3月31日、2月5日。2023年2月29日不是有效日期。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.leap_month_and_quarter` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1002) | 方式许可且申报和缴款各自合格才成立。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.joint_filing_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1011) | 方式或任一次办理查明不符即排除。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.joint_filing_failed_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1020) | 三者均未排除且至少一项未明才待查。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.joint_filing_pending_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1055) | 跨年分别测试申报迟、缴款迟、缴款日缺失和地点错误。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.separate_payment_cutoff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1069) | 按次方式的许可待查时，已超原始期限仍能排除，日期倒置本身不作迟延。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.transaction_permission_pending` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1095) | 有效事件日必有季末起算日，无效日期则没有。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.quarter_anchor_exists_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean#L1108) | 季末有效、截止日可算且申报合格时，缴款机关、属地及日期决定联合结果。缺日、无效日或倒置日只使时间待核。 | `CnLaw.Semantics.Economic.ResourceTax.CollectionAndPilot.quarterly_payment_after_filing` |

在仓库根目录复现逐款检查及叶模块证明

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_056 --articles 10 11 12
lake env lean CnLaw/Semantics/Economic/ResourceTax/CollectionAndPilot.lean
```
