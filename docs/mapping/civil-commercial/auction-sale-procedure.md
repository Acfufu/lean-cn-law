## 《中华人民共和国拍卖法》拍前展示、应价与成交文书

模块 `CnLaw.Semantics.CivilCommercial.Auction.SaleProcedure`，命名空间 `CnLaw.Semantics.Auction.SaleProcedure`。

[市场监管总局全文](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_d43e5c5380444abb9b2e4522e2e6fbcf.html)（`cn_03_011`）第48至53条所引文字与固定镜像 `lexifina/china-law@8cfb75cf/法律/拍卖法` 一致。原法自1997-01-01施行，[第二次修正决定](https://auc.mofcom.gov.cn/auc_new/news/xwfb/2015/4/1431675702452.htm)于2015-04-24公布并施行。2026-12-19核对[全国人大现行有效法律目录](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=8)及后续修法信息，未检出更新版本。

| 条款 | 判断与边界 | 定理 |
| --- | --- | --- |
| 48 | 拍卖人拍前展示1日不足，2、3日达到时长要求。还须提供查看条件及有关资料。日数待核时，任一项明确缺失即不满足，否则待核。 | `auction_display_known`、`auction_display_missing`、`auction_display_margin` |
| 49 | 拍卖师须在拍前宣布规则和注意事项。漏一项即不满足，仅知一项已宣布、另一项待核时仍待核。 | `auction_briefing_both` |
| 50.1、50.2 | 无保留价须拍前说明。有保留价时，最高应价低1分则该应价不生效且拍卖师应停止该标的拍卖。相等或高1分均不触发这两项后果。 | `auction_reserve_routes`、`auction_below_effects`、`auction_reserve_cent` |
| 51 | 最高应价未受第50条阻却，且拍卖师落槌或以其他公开表示买定的方式确认，才在本模型中成交。未达价即使落槌也不成交，记录人仍须签名。 | `auction_sale_conditions`、`auction_sale_negative`、`auction_hammer_short` |
| 52 | 成交后买受人与拍卖人均应签署成交确认书。等于保留价且经其他公开方式确认时，买受人还须签拍卖笔录。 | `auction_certificate_roles`、`auction_public_at_reserve` |
| 53 | 进行拍卖即由拍卖人制作笔录，拍卖师与记录人签名。买受人仅在成交时追加签名。已公开确认但正保留价下应价金额待核，买受人的签名义务待核，拍卖师仍须签名。 | `auction_minutes_roles`、`auction_missing_price` |

逐场逐标的核对。拍前计入日数由外部核实，未展示计0日。展示与宣布分别检查履行，不从程序欠缺直接推导成交无效。第50至52条的应价判断以确有最高应价为场景，金额为非负整数分。有无保留价待核、已设但金额待核、明确未设分开处理。零保留价仅作算术边界，即使应价金额未知也不可能低于0分。无人应价时可直接按未成交查询第53条。

签名按身份查询，只判断本条是否要求该身份签署。成交确认书的签署不作为成交前提。其他公开确认是否成立、错误落槌的责任、代理权限和实际签署另核。未认定立法缺陷，逐条原文与规则的独立对照及法学复核待开展。
