---

## 拍卖应价何时失去约束力，再拍后由谁补差

模块 `CnLaw.Semantics.CivilCommercial.Auction.BidAndResale`，命名空间 `CnLaw.Semantics.Auction.BidAndResale`。

[《中华人民共和国拍卖法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html)（cn_03_011）于2015-04-24第二次修正，[修改决定](https://www.beijing.gov.cn/gate/big5/www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201508/t20150813_781236.html)自公布日起施行。2026-12-19核对市场监管总局正文，所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/拍卖法` 一致。查阅[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)并检索2026-08-28以后的修改决定，未查到更新版本。

| 条款 | 改变结论的事实 | 定理 |
| --- | --- | --- |
| 31 | 约定由委托人移交且已经成交，委托人才负本条向买受人移交的义务。实际履行另核。 | `auction_transfer_trigger` |
| 32 | 公民、法人或其他组织须参加竞购。已确认不属三类与类别未核分开处理。未参加时，即使类别未知也不符合定义。 | `auction_bidder_scope` |
| 36 | 应价时即禁止撤回。逐对比较后续应价，低1分或同价均不触发失效。高1分还须出自另一竞买人，身份未明则待核。 | `auction_offer_effect`, `auction_offer_neighbors` |
| 38 | 竞买人须以最高应价购得标的。即使参加竞购并报出最高价，未购得仍不构成买受人。 | `auction_buyer_scope`, `auction_participant_to_buyer` |
| 39.1 | 买受人应按约付款。未按约付款时有违约责任路径，拍卖人再拍还须征得委托人同意。同意待核时只有再拍路径待核。 | `auction_default_routes` |
| 39.2 | 实际再拍后，原买受人负担首次双方应付佣金。缺少可比价格时补差待核。提供再拍成交价对却否认再拍或再拍未明时，两项均待核。 | `auction_resale_missing`, `auction_resale_unconfirmed`, `auction_resale_duties` |
| 39.2 | 已再拍且两价确定时，补差额加再拍价等于两价较高者。再拍价低1分补1分，同价或高1分补0分。 | `auction_shortfall_exact`, `auction_shortfall_neighbors` |
| 40.2 | 未按约受领且该笔保管费用由此产生，买受人才负担该笔费用。 | `auction_storage_causation` |
| 40.1–2 | 未能按约取得时，买受人可向拍卖人或委托人要求承担违约责任。请求权不以保管费成立为条件，也不决定责任归属。 | `auction_claim_independent` |
| 38 | 联查第39、40条时，先核是否为竞买人并以最高应价购得。任一不成立或未明，个案待核。两项均成立才分别判断付款、再拍、请求和保管费。 | `auction_review_unresolved`, `auction_review_routes` |

表中小数点后表示款次。各项以同一标的和相应角色为对象。主体不明时先核身份，证据冲突的类别按未知输入。除身份定义和联查入口外，表中结论均以角色成立为前提。金额用整数分，未核定的应价不填零。逐对判断不能排除另有更高应价。

第39条分别核对可选路径和实际再拍。仅有同意不能证明已再拍。首次佣金数额另核，不重复第57条的佣金标准。模型不判断救济能否并用、再拍程序瑕疵的后果或最终责任，未据此主张法律缺陷。
