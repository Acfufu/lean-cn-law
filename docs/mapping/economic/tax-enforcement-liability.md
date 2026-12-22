## 征管违法后，哪些责任可以同时触发？

模块 `CnLaw.Semantics.Economic.TaxCollection.EnforcementLiability`，命名空间 `CnLaw.Semantics.TaxCollection.EnforcementLiability`。

[《中华人民共和国税收征收管理法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html) · `cn_05_012` · [2015-04-24 公布施行的修正文本](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html)。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/税收征收管理法` 一致。2026-12-19 核查 2026-08-28 以后的修法进展，查到 [2026-11-06 公布征求意见的修订草案](https://www.chinatax.gov.cn/chinatax/n810219/n810780/c5253346/content.html)，未查到新修订版已通过。

| 条款 | 要件与后果 | 证明 |
| --- | --- | --- |
| 77(2) | 税务人员徇私舞弊，依法应移交司法机关追究刑责而未移交，且情节严重，才触发本款刑责规定。其余条件成立时，未移交但义务未明，结果未定。 | `tax_referral_omission`、`tax_referral_missing_duty` |
| 78 | 对须经税务机关委托才有权征收者，未经依法委托实际征收，触发责令退还财物及行政处分或行政处罚。赔偿取决于是否由此损害他人合法权益，刑责另查。否认征收却肯定该次征收致损，四项均未定。 | `tax_collection_without_mandate`、`tax_collection_conflicting_loss`、`tax_collection_loss_independent` |
| 79 | 税务机关或税务人员查封或扣押纳税人个人或其所扶养家属维持生活必需的住房或用品，即触发责令退还和行政处分。犯罪未定时，这两项仍成立。 | `tax_seizure_remedies`、`tax_seizure_pending_crime` |
| 80 | 税务人员与纳税人或扣缴义务人勾结，还须唆使或协助对方实施本条所列行为。逐一核对第63、65、66条的转引。对方只实施第一种行为，帮助只指向未实施的第二种行为，且无其他参与时，不能拼成要件。 | `tax_collusion_links`、`tax_collusion_no_splicing` |
| 81 | 税务人员利用职务便利，收受或索取纳税人、扣缴义务人财物，或者谋取其他不正当利益。即使未收到财物，索取也能满足行为条件。 | `tax_benefit_branches`、`tax_demand_without_receipt` |
| 82(2) | 税务人员滥用职权且故意刁难纳税人或扣缴义务人，同时触发调离税收工作岗位和行政处分。无需另证税款损失。 | `tax_obstruction_dual_duty` |
| 77–82 | 逐条核对主体。身份不符或未明，该条各项输出均未定。 | `tax_liability_actor_scope` |

第80、81条的行为要件满足后，构成犯罪时进入刑责分支，尚不构成犯罪时进入处分分支。犯罪评价未定时，两项均未定。由此不能排除其他规范下的处分。

每次核对同一事件。移交义务、情节严重、是否须经委托、财物是否属于生活必需、损失因果及犯罪评价均须外部核定。同一事实的证据冲突填未定。否定只说明相应触发条件不满足。模型不选择具体处罚、不确定受处分个人，也不判断命令是否履行。第80条仅使用转引位置，第82条只核第2款。
