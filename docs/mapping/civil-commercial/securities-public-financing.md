## 公开发行证券时的保荐、文件报送与再次发债限制

模块 `CnLaw.Semantics.CivilCommercial.SecuritiesIssuance.PublicFinancing`，命名空间 `CnLaw.Semantics.SecuritiesIssuance.PublicFinancing`。

[《中华人民共和国证券法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212252/content.html)（`cn_03_013`）于[2019-12-28修订公布，2020-03-01施行](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345)。本专题引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/证券法` 一致。2026-12-19检索，未见2026-08-28后通过的修订、修改或废止决定。

| 条款 | 核验问题与边界 | 证明 |
| --- | --- | --- |
| 10(1) | 股票和可转债看是否依法承销。其他证券看法律、行政法规是否规定保荐，即使不承销也可能须聘证券公司。种类不明待核。 | `securities_sponsor_routes`, `securities_sponsor_unknown` |
| 11(1)–(3) | 设立股份有限公司公开发行股票，依法聘请才追加发行保荐书，法律、行政法规要求设立报批才追加批准文件。保荐书已报仍可能缺批准文件。 | `securities_formation_files`, `securities_formation_omission` |
| 13(1)–(2) | 公司公开发行新股，依法承销须报机构名称和有关协议。应聘却未聘时，聘请义务仍成立，按实际依法聘请触发的保荐书义务未触发，缺协议仍算缺承销材料。 | `securities_share_files`, `securities_underwriting_without_appointment` |
| 15(1)(2) | 公开发债时，最近三年可分配利润合计与一年利息的3倍相比。足以包含相等，合计少1分不满足，相等或多1分满足。利润或利息缺数待核。 | `securities_interest_exact`, `securities_interest_neighbors`, `securities_interest_missing` |
| 16(1)–(2) | 申请公开发债，向法定机关报齐营业执照、章程、募集办法和适用的其他文件才算基础文件齐全。依法聘请后另查保荐书。 | `securities_bond_filing_components`, `securities_bond_base_complete` |
| 17(1)(1)–(2) | 已公开发行的公司债券或其他债务中，任一违约或延迟支付本息仍在继续，即禁止再次公开发债。违法变更公开发债募集资金用途也单独触发禁令。两项均排除才可否定本条禁令。 | `securities_repeat_bond_barred`, `securities_repeat_bond_clear` |
| 15, 17 | 即使每年可分配利润恰等于一年利息，违法变更用途仍阻止再次公开发债。 | `securities_profit_cannot_cure` |
| 10, 11, 13, 16, 17 | 主体或场景不符、未核或资料矛盾，范围内判断一律待核。第15条同一边界见上列缺数定理。 | `securities_scope_unconfirmed` |

第9条的公开发行分类沿用已有专题的分工，由调用方先核定。对同一发行事项，调用方须核实主体、场景和资料一致性，再分别提供成立、否定或待核的事实。追加文件分别输出义务是否触发、应报而缺件是否成立。已报送不会消除义务的触发依据。第16条第1款第4项只有在确认无其他要求或已全部报齐时才满足。

利润用有符号整数分，利息用非负整数分，不舍入平均数。第17条按事件记录继续状态，已终止记否，空表表示已核实无事件，排查未尽须加待核项。违法变更用途由外部认定，不套用第1项的继续要求。这里只查所列条件，不判定全部文件、发行资格、注册结果或责任，未由这些对照推断立法缺陷。
