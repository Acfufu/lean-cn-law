## 证券经纪委托、成交报告与记录保存

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesBrokerage.CustomerOrders`，命名空间 `CnLaw.Semantics.SecuritiesBrokerage.CustomerOrders`。

[《中华人民共和国证券法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)（`cn_03_013`）2019-12-28修订公布，2020-03-01施行。所引分句经[证监会公布的全文][pdf]核对，与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

| 条款 | 可核验的判断 | 证明 |
| --- | --- | --- |
| 132(1) | 证券公司办理经纪业务，采用其他委托方式且未作记录才命中本句遗漏。已记录时，即使方式未明也排除此项。 | `broker_record_omission_iff` |
| 132(2), 133(1) | 公司已接受客户买卖委托，即使未成交也须保存委托记录。另列记录是否实际存于公司。成交后才须按规定制单交付客户，成交待核时仅报告义务待核。 | `broker_unfilled_custody`, `broker_order_scope` |
| 133(2) | 确认交易及结果的对账单须记载真实且账实相符。余额一致、记载真实性待核时，合并判断待核。 | `broker_statement_checks` |
| 134(2) | 公司允许他人以公司名义直接参与证券集中交易即命中禁令。只查所允安排，无需证明成交。 | `broker_direct_access_iff` |
| 135 | 公司对客户证券买卖作出收益或赔损承诺，任一即足，另一项待核不影响判断。 | `broker_customer_promise_iff` |
| 136(2) | 从业人员私下接受客户买卖证券委托即命中。仅有私下接触，是否接受待核，结论仍待核。 | `broker_private_order_iff` |
| 132(1), 133(2), 134(2), 135, 136(2) | 各项主体或适用场景未获确认时，相关检查均未定。 | `broker_unverified_capacity` |
| 137(2), 132(2) | 委托记录适用保存下限。“不得少于”包括本数。拟定期限含19、20、21个完整公历年时依次为不足、达标、达标。年数缺失或客户委托场景未确认则未定。 | `broker_retention_years`, `broker_term_unknown` |

主体、业务场景及各项事实由外部核定，同一事实证据矛盾时按未定输入。否定仅排除所查条件。各条分开判断，不从私下受托推定公司已接受委托。未计算起止日期，也不判断报告履行、销毁权限、公司归责或处罚。

[pdf]: https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf
