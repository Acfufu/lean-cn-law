## 证券交易方式、从业限制与投资者保护

[《中华人民共和国证券法》](https://www.csrc.gov.cn/jiangxi/c105769/c7463999/7463999/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf)（`cn_03_013`）于 2019-12-28 修订公布，2020-03-01 施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?navbarId=1&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)列为现行有效。2026-12-19 核对所引文字，与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards`，命名空间 `CnLaw.Semantics.CivilCommercial.SecuritiesTrading.ExchangeSafeguards`。

| 条款 | 判断及边界 | 定理 |
| --- | --- | --- |
| 38 | 交易所上市交易须公开且集中，或采用国务院证券监督管理机构批准的其他方式。只集中而不公开，又无其他方式批准依据，不能满足要求。 | `exchange_method_routes` |
| 39 | 纸面形式本身有依据。其他形式查国务院证券监督管理机构的规定。交易方式获批不能代替形式依据。 | `security_form_routes` |
| 40(3) | 证券公司实施股权激励或员工持股计划，任一已证即可。对该公司从业人员，分别核持有、卖出本公司权益证券是否符合监管规定。前者成立时后者仍可待核。 | `employee_equity_permission`、`employee_sale_independent` |
| 41(2) | 证券交易场所、证券公司、证券登记结算机构、证券服务机构及其工作人员不得泄露所知悉的商业秘密。知悉秘密与实际泄露分别取证。 | `trading_secret_disclosure` |
| 42(1) | 为证券发行出具审计报告、法律意见书等文件的证券服务机构和人员，在承销期及期满后 6 个月内不得买卖该证券。是否属其他相关文件另核。主体已核且明确是另一证券时，日期缺失也不命中本款。 | `issue_bar_scope`、`issue_dates_missing` |
| 42(1) | 期间含首尾日。按期满日加 6 个自然月，无对应日取月末，不作假日顺延。2024-08-31 期满，2025-02-27、2025-02-28 在期内，2025-03-01 在期外。日期缺失、不存在或首尾倒置，期间待核。 | `issue_window_invalid`、`issue_six_month_interval`、`issue_terminal_days` |
| 43 | 收费项目、收费标准、管理办法均须公开。任缺一项即公开不完整。即使全部公开，收费合理性待核时，合并结论仍待核。 | `trading_fee_publicity`、`trading_fee_combined` |

每次只核同一主体的一项事实记录。第 38、39 条的“其他”指所查方式或形式本身属于有依据的另一类。两类同时肯定，或第 41 条把同一主体同时记为机构和工作人员，均退回核实。适用身份未确认时不作个案结论。已知足以决定结果的事实不因其他证据缺失而失效。

第 40 条第 3 款按“本公司”同时限定两类证券处理，只核持有和卖出。第 42 条的月末及假日处理是计算约定。第 2 款文件不公开的情形已有专题审计，不在本次证明内。未命中单项禁令不能推出交易合法。
