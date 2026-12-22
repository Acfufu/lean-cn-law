## 证券交易中的委托、交收与交易所保障

模块 `CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards`，命名空间 `CnLaw.Semantics.CivilCommercial.ExchangeTrading.OrdersAndSafeguards`。

[《中华人民共和国证券法》原文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_725883cb6dda4fdf965a3d14358e279f.html)（`cn_03_013`）于2019-12-28修订公布，2020-03-01施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19检索未见2026-08-28后通过的修废决定。经网页逐款核对，表内引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

| 条款 | 所查事实与结论 | 定理 |
| --- | --- | --- |
| 106 | 投资者须与同一证券公司签约、实名开户并委托该公司。书面、电话、自助终端、网络均未使用时，其他方式是否合格且实际用于委托仍须核定。 | `mandate_channels_complete`、`mandate_unlisted_route` |
| 107(1) | 证券公司为投资者开户即须按规定核对身份信息。是否已经核对不明时，义务确定，漏核待查。 | `opening_check_omission` |
| 107(2) | 证券公司把投资者账户提供给他人使用就命中禁令，无须证明他人已成交。 | `broker_account_supply_test` |
| 107(3) | 另查投资者交易时是否未使用实名开立的账户。已有实名账户不能证明本次用了它。 | `investor_traded_without_real_name` |
| 108 | 证券公司是否依委托、按规则申报并参与场内集中交易，与是否有成交结果据以承担相应清算交收责任分开判断。 | `broker_execution_and_result` |
| 108 | 有交收依据时，证券登记结算机构须按规则与证券公司完成证券和资金两方面的清算交收。即使两项齐备，为客户办理证券登记过户仍可能待办。 | `clearing_legs_outstanding`、`clearing_transfer_outstanding` |
| 114(3) | 对交易所已收存的风险基金，分别查未存入开户银行专门账户和擅用。即使已专户存放，实际使用而权限不明时，擅用仍待核。 | `fund_deposit_and_unauthorized_use` |
| 115(2) | 在所交易未遵守依法制定的适用业务规则，构成所查违规。纪律处分与其他自律管理措施都未采取才认定违规尚未处置，任一路径已采取不消除违规事实。 | `exchange_rule_breach`、`exchange_response_missing` |
| 116 | 交易所负责人或其他从业人员执行交易相关职务，本人或亲属任一方有利害关系即须回避。身份不符或未明时仍查关系，回避义务未定。 | `recusal_unverified_role`、`exchange_recusal_conditions` |

同一订单逐步核对。证据不足或冲突的事实记为未定，其他已知事实可能独立决定结果。主体不符或未明时不对该主体下结论。其他委托方式是否合格、成交结果能否作为交收依据、使用权限、适用规则及亲属范围均由外部核实。

第108条不判断成交效力、暂缓交收或逾期责任。第114条不计算提取比例，第115条不判断规则报批或选择具体措施，第116条不判断是否实际回避。待核事实不作为立法缺陷。
