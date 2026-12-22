## 证券交易场所、实名委托与交易所自律处置

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.VenueAndOrders`，命名空间 `CnLaw.Semantics.SecuritiesTrading.VenueAndOrders`。

[《中华人民共和国证券法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（`cn_03_013`）于2019-12-28修订公布，2020-03-01施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)列为现行有效。2026-12-19核对所引款文，与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索未见2026-08-28后通过的修废决定。[证监会网站所载修法动向](https://www.csrc.gov.cn/xiamen/c105636/c7671104/content.shtml)仍属规划研究。

| 条款 | 要件与结论 | 定理 |
| --- | --- | --- |
| 97.1 | 交易所具备本条分层主体资格。其他全国性场所另须国务院批准，批准未核则待定。无法归入任一类时也待定。只核主体，不判断分层因素或要求必须分层。 | `tier_approval_scope`, `tier_unclassified` |
| 98.1 | 先核区域性股权市场是否按国务院规定设立，再查证券是否属非公开发行。发行和转让分开核对。即使发行时已提供场所和设施，转让时只提供场所，转让环节仍不齐备。 | `regional_service_pair` |
| 106.1 | 投资者向同一证券公司委托买卖，签订证券交易委托协议和实名开户缺一不可。仅核这两项手续，委托方式另查。 | `order_formalities_both` |
| 107.1 | 证券公司为投资者开户即负核对身份信息的义务。核对情况不明时，是否漏核仍待查。 | `broker_review_omission` |
| 107.3 | 手续齐全仍可能使用另一非实名账户交易。单独核对实际用账，不推断出借。 | `trading_account_independence` |
| 108.1 | 对证券公司已提交的场内集中交易申报，分别查投资者委托和交易规则。合规申报未必成交，申报违规也不抹去成交事实。只记录清算交收的成交基础。 | `floor_order_requirements`, `broker_fill_separate` |
| 115.2 | 在交易所交易且业务规则依法制定，遵守义务即确定。是否违反未明时，自律处置依据待核。若申报所涉正是该规则，有委托仍不能抵消违规。 | `exchange_rule_trigger`, `exchange_breach_pending`, `floor_breach_link` |
| 115.2 | 违反已核实后，纪律处分或其他自律管理措施任一查实即可确认交易所有处置记录。两者均否才确认无此记录，不判断可否并用。 | `exchange_response_alternatives` |

场景按同一笔业务、相应主体分别取证。主体不符或证据矛盾时，相应判断留待核实。并列必要条件中一项明确为否即可否定组合，另一项未知仍保留其未知状态。第98条服务范围之外不推定禁止。第107条第2款、登记结算机构的履行和第115条第1款的报批程序均未建模。上述判断不决定交易效力、赔偿或具体处分。
