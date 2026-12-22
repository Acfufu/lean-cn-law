## 证券法上的交易禁令与损失赔偿

模块 `CnLaw.Semantics.CivilCommercial.Securities.TradingControls`，命名空间 `CnLaw.Semantics.Securities.TradingControls`。

[《中华人民共和国证券法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212252/content.html)（cn_03_013）于2019-12-28修订通过并公布，2020-03-01施行。[商务部法规库](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)列为现行有效。2026-12-19检索，未检出2026-08-28后通过的修改或废止决定。所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。

每次核对同一行为，否定仅排除所查路径。证据缺失或冲突时，相应事实按未定输入；只有影响结果时才保留未定。第54、57、59条未确认适格主体时均不下结论。违规依据、因果关系及开放标准由外部核定。不计算罚款或赔偿额。

| 条款 | 判断与边界 | 证明 |
| --- | --- | --- |
| 54(1) | 前五类机构的从业人员及监管部门、行业协会工作人员中，至少一类身份须获确认。因职务便利取得并利用内幕信息以外的未公开信息，且违反规定时，相关交易、明示或暗示他人交易任一即可。只查禁令。 | `securities_staff_scope`、`securities_privileged_paths` |
| 55(1)(4) | 不以成交为目的，频繁或大量申报并撤销。影响或意图影响价格或交易量均可。即使价量未变，已知大量申报且有影响交易量的意图时，仍须核实撤销。频繁、大量由外部核定。 | `securities_withdrawal_test`、`securities_intent_without_effect` |
| 56(1), 56(4) | 编造或传播虚假或误导性信息并扰乱市场。仅传播有误导性但非虚假的信息也可能触发。禁令成立后，赔偿仍取决于该行为是否给投资者造成损失。 | `securities_disruption_test`、`securities_investor_claim`、`securities_misleading_loss` |
| 57(1)(4), 57(2) | 证券公司或其从业人员为牟取佣金，诱使客户进行不必要的证券买卖。将该项视为列明的损害客户利益行为，无须已收佣金。赔偿另查因此造成的客户损失。同一主体同时确认为公司和自然人从业者时，两项均未定。 | `securities_commission_test`、`securities_commission_unverified` |
| 58(1) | 分别核对双方违反规定的依据。借方须使用该账户交易。若借贷及出借方违规依据成立而未交易，末尾限定共用时出借路径不成立，仅限定借用时成立。交易待核时，前者未定，后者仍成立。 | `securities_account_sides`、`securities_loan_without_trade`、`securities_account_disagreement` |
| 59(2) | 确认投资者身份后，对财政资金、银行信贷资金分别核实买卖证券使用的资金与违规依据。任一来源两项都成立即可，不能将一种资金的使用同另一种的违规依据拼接。 | `securities_funding_test` |

### 第58条待法学复核

并列动词支持共用句末的交易限定，紧邻关系支持仅限定借用。[《证券登记结算管理办法》](https://www.gov.cn/zhengce/zhengceku/2022-05/22/5691733/files/6c1f0b32e56c49c6921beb113aac851a.pdf#page=7)（2022-06-20施行文本）第23条沿用同一表述，第25条另管证券公司向他人提供投资者账户的行为。[证监会江西监管局案例](https://www.csrc.gov.cn/jiangxi/c105770/c7452444/content.shtml)中借方实际交易。这些材料未解决仅出借而未交易的场景。证明只区分两种文义假设，不能据此认定有权解释冲突或立法缺陷。
