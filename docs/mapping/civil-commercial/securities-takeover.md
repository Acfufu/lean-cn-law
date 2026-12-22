---

## 上市公司收购期满与收购完成分别触发哪些义务

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesTakeover.OfferAndReorganization`，命名空间 `CnLaw.Semantics.SecuritiesTakeover`。

[《中华人民共和国证券法》证监会刊载文本](https://www.csrc.gov.cn/qinghai/c105502/c7422317/7422317/files/%E4%B8%AD%E5%8D%8E%E4%BA%BA%E6%B0%91%E5%85%B1%E5%92%8C%E5%9B%BD%E8%AF%81%E5%88%B8%E6%B3%95%282019%E4%BF%AE%E8%AE%A2%29.pdf)（cn_03_013）于2019-12-28修订通过并公布，2020-03-01施行。2026-12-19核对下列引句，与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。检索全国人大网2026-08-28以后的修改决定，未查到该法新修订。

| 条.款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 67.1 | 要约约定日数须在30至60日之间，含两端。29、61日越界，30、31、59、60日合格。日数未知时待核。 | `takeover_length_range`, `takeover_missing_days`, `takeover_length_edges` |
| 70.1 | 只查卖出。已确认收购人采取要约方式且仍在收购期限内，就不得卖出目标公司股票。即使约定仅29日，长度不合规本身也不能解除已核实期间内的禁令。 | `takeover_saleBan_criteria`, `takeover_short_offer_sale` |
| 72.1 | 协议收购双方可临时委托证券登记结算机构保管协议转让的股票，并将资金存放于指定银行。只委托保管不满足整套安排，单项是否合法另核。 | `takeover_custodyPlan_criteria` |
| 74.1 | 期满且股权分布不符合交易所上市交易要求，交易所须依法终止上市交易。其余仍持股者可按要约同等条件向收购人出售，收购人须相应收购。持股身份未确认时仅判断交易所义务。尚未行权时出售权仍成立，具体收购义务尚未触发。 | `takeover_delisting_trigger`, `takeover_remaining_holder`, `takeover_purchase_request` |
| 74.2 | 收购完成后，被收购公司不再具备股份有限公司条件才须依法变更企业形式。上市条件不能替代公司形式条件。 | `takeover_formChange_criteria` |
| 76.1 | 收购完成后，双方合并并解散被收购公司，收购人须依法更换原有股票。与第74条对照，若期满而收购尚未完成，即使应终止上市交易，变更企业形式和换股义务也尚未由这些条款触发。 | `takeover_replacement_criteria`, `takeover_expiry_before_completion` |
| 77.2 | 上市公司分立或被其他公司合并均须向国务院证券监督管理机构报告并公告。只要分立确定，即使合并未查明也触发两项义务。 | `takeover_reorganizationNotice_criteria`, `takeover_split_suffices` |

各行只判断列出的条件、许可范围或义务触发，不判断实际履行、违法或免责。主体参数未确认适格时，针对该人的判断待核。其余必要条件中有一项明确为否即可否定该组条件。矛盾证据须在输入时标为未核定。日数、是否处于收购期、期满、完成、股权分布与企业资格分别取证，不推算日期。未覆盖第70条买入限制、第76条第2款报告公告或第77条第1款制定办法的权限。
