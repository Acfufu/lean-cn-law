## 证券交易所可以取消交易吗？

模块 `CnLaw.Semantics.Economic.SecuritiesExchange.TradingControls`，命名空间 `CnLaw.Semantics.SecuritiesExchange.TradingControls`。

[《中华人民共和国证券法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202111/t20211124_2544351.html)（`cn_03_013`）于2019-12-28修订公布，2020-03-01施行。[证监会法规库](https://neris.csrc.gov.cn/falvfagui/rdqsHeader/mainbody?body=&navbarId=3&secFutrsLawId=0fc431a2a10b47909beef058f6ac3335)标为现行有效。2026-12-19检索未见2026-08-28后通过的新修订或废止决定。北京市政府全文中所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

同一交易出现异常，交易所可以限制交易，是否也能取消成交？第117条只转引第111条第2款。下表就拟取消交易核对该例外，并区分行情发布、停牌、限制交易和致损免责。

| 条款 | 改变结论的事实 | 定理 |
| --- | --- | --- |
| 109(2) | 已发布即时行情，交易所许可待核时，违反禁令与否待核。查明未经许可才命中。 | `exchange_quote_breach_status` |
| 110(1) | 上市公司滥用停牌且由此损害投资者合法权益，才命中所查禁令。仅申请停牌不足以认定滥用。 | `issuer_suspension_abuse_status` |
| 110(2) | 交易所决定停牌，须核上市交易股票及业务规则依据。公司申请不代替交易所决定。 | `exchange_suspension_power_status` |
| 111(2) | 交易所取消交易须同时核实第111条第1款所指突发事件导致结果重大异常、按结果交收将对正常秩序和市场公平造成重大影响、业务规则允许取消。 | `exchange_cancellation_status` |
| 111(3) | 交易所依第111条采取措施并造成损失，且无重大过错，才确认本款免责。重大过错待核时，在前两项成立下免责待核。 | `exchange_incident_immunity_status` |
| 112(2) | 限制特定账户的投资者交易，须有该账户重大异常交易情况、限制需要及业务规则依据。 | `exchange_account_restriction_status` |
| 113(1) | 重大异常波动和业务规则依据可支持限制交易。该账户无重大异常不排除市场路径，反过来市场无重大异常波动也不排除账户路径。 | `exchange_volatility_restriction_status`、`exchange_restrictions_separate` |
| 113(2) | 第113条另核依该条采取的措施及致损因果。重大过错排除本款免责，两条免责规则都不直接认定赔偿责任。 | `exchange_volatility_immunity_status` |
| 117 | 对依照依法制定的交易规则进行的交易，固定突发事件致结果重大异常且规则允许取消。交收重大影响从否、待核变到是，取消权限依次为否、待核、是，结果变更禁令依次为是、待核、否。 | `exchange_result_protection_status`、`exchange_settlement_impact_controls` |

每次核同一事件。主体或对象不符、记录冲突或对应关系待核时，首个输入应分别填否或待核，结果均待核。其余事实按已证、已否、待核输入。必要条件已否可排除该项依据，缺证本身不作否定。突发事件的开放范围、业务规则适用、影响程度、措施是否依相应条文实际采取、因果与过错均由外部核实。

仅核表列分句。第111条第1款只作事件依据。未计算复牌、暂缓交收、临时停市、报告与公告义务或第117条后句的责任和利益处理。取消权限成立不表示已经取消。未发现足以认定法律缺陷或竞争解释的依据。
