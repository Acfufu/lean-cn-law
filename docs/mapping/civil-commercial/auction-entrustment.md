## 委托拍卖中谁要说明瑕疵，撤回时费用如何确定？

模块 `CnLaw.Semantics.CivilCommercial.Auction.Entrustment`，命名空间 `CnLaw.Semantics.Auction.Entrustment`。

[《中华人民共和国拍卖法》](https://www.samr.gov.cn/zfjcj/tzgg/art/2023/art_b0cc21115c3545a58f3c27cdea7912b3.html)（`cn_03_011`）于 1996-07-05 通过，1997-01-01 起施行。本专题采用 2015-04-24 公布施行的[第二次修正文本](https://www.hnziyang.gov.cn/jc_zy/63/82/content_15877.html)。模型引文与固定镜像 `lexifina/china-law@8cfb75cf/法律/拍卖法` 一致。2026-12-19 核对[现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)并检索 2026-08-28 以后的修改决定，未发现已通过的新版。[2026-11-06 修改十五部法律的决定](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html)未涉及本法。

| 条款 | 事实变化及结果 | 定理 |
| --- | --- | --- |
| 18.1、18.2 | 拍卖人可要求委托人说明来源和瑕疵。另查拍卖人有无向竞买人遗漏应说明的瑕疵，说明情况不明时遗漏也待核。 | `auction_request_both_matters`、`auction_bidder_omission_cases` |
| 19 | 物品已经由委托人交付拍卖才触发本条保管义务。仅知是物品，交付待核时不能确定。 | `auction_custody_trigger` |
| 20 | 接受委托后未经同意，禁令适用。即使禁令适用，未委托其他拍卖人拍卖也未违反该禁令。已经转委托但同意与否不明时，两项均待核。 | `auction_delegation_bar`、`auction_delegation_breach` |
| 21 | 拍卖人按本人要求为其身份保密。委托人提出要求，买受人是否要求未知，拍卖人对买受人的保密义务仍待核。 | `auction_secrecy_personal` |
| 27、18.2 | 委托人须向拍卖人说明来源和瑕疵，无须等候询问。两项都已说明，拍卖人仍可能向竞买人遗漏瑕疵。 | `auction_principal_disclosure_cases`、`auction_disclosure_directions` |
| 29 前句 | 拟撤回与拍卖开始的事件序号差为 −1 时在许可范围内，0 和 1 均在范围外。先后不明时待核。 | `auction_withdrawal_strict`、`auction_withdrawal_edges` |
| 29 后句 | 构成撤回才触发向拍卖人支付费用的义务。有约定按约定，确无约定才适用为拍卖支出的合理费用。约定未查明时，义务仍成立，两种计费依据均待核。 | `auction_withdrawal_fee_cases`、`auction_withdrawal_basis_known`、`auction_withdrawal_not_payment` |

每次只核同一标的。主体不符或身份待核，相关判断均待核。其余事实区分成立、否定、未定，证据冲突未解决时按未定输入。第 20 条的同意按转委托时点核实，排除本条禁令不能证明合同有效。第 29 条的序号只表示先后。仅有逾时撤回尝试且效力不明时，撤回事实输入未定。费用模型不计算金额，不推定已经支付，也不处理第 57 条的佣金。
