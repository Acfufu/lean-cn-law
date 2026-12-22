## 文物拍卖前，标的、手续和企业条件怎样分别核对？

模块 `CnLaw.Semantics.CivilCommercial.Auction.RelicAuction`，命名空间 `CnLaw.Semantics.Auction.RelicAuction`。

[《中华人民共和国拍卖法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html)（`cn_03_011`）自 1997-01-01 施行。[第二次修正决定](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm)于 2015-04-24 公布施行。[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8)民法商法第 11 项列明该版。2026-12-19 检索未见 2026-08-28 后通过的修改或废止决定。

所引片段经市场监管总局正文核对，与固定镜像 `lexifina/china-law@8cfb75cf/法律/拍卖法` 一致。第12条引导句末尾官网用半角冒号，镜像用全角冒号，模型引至“条件”二字。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 6 | 委托人非所有人，依法有处分权也可满足权源要求。两项均否才不满足。 | `auction_title_routes` |
| 7 | 法律或行政法规任一禁止买卖即不得作为标的。即使权源成立，只有两类禁售均排除才通过两条检查。 | `auction_subject_limits` |
| 8(1) | 法律或国务院规定任一要求转让审批，即触发拍前办理义务。拍卖时才办不算拍前办妥。 | `auction_transfer_timing` |
| 8(2) | 委托拍卖的文物须经拍卖人住所地文物行政管理部门拍前依法鉴定、许可。已办一般审批，仍可能缺许可。 | `auction_relic_omissions`, `auction_approval_no_substitute` |
| 10 | 企业法人须依拍卖法和公司法设立并从事拍卖活动，才符合拍卖人定义。 | `auction_enterprise_identity` |
| 12(1)(1)–(6) | 企业申请许可须满足六项。注册资本至少100万元。名称、组织机构、住所、章程和两类适配人员逐项查，还须核实业务规则、拍卖业发展规定及其他法定条件。 | `auction_application_complete`, `auction_application_shortfall`, `auction_application_fen` |
| 13 | 经营文物拍卖的拍卖企业须有至少1000万元注册资本和专业人员。资本在100万元至不足1000万元之间，即使满足第12条也过不了第13条。 | `auction_relic_requirements`, `auction_relic_scope`, `auction_relic_fen`, `auction_capital_interval` |

每次核对同一物品或财产权利。第8条两款各自返回义务和拍前手续欠缺情况。办理时间、机关与手续合法性一并外核。转让审批与文物手续可以分别取证，模型不认定一份文件能否同时证明两者。

第12、13条的“以上”均含本数。用人民币分检查0、1、门槛及上下各1分。金额缺失或证据冲突无法核定时，该项未定。其他必要条件已明确欠缺时，合取仍不成立。第13条分别输出两项条件的合并结果和适用于该企业的判断。拍卖企业身份或经营文物拍卖未获肯定时，后者未定。第10条身份检查不代替第13条的经营事实核定。

本专题不裁断许可授予、交易效力或责任，也不推定符合其他文物管理规范。反例针对把一般条件当作充分条件的误读，未据此认定法律缺陷。
