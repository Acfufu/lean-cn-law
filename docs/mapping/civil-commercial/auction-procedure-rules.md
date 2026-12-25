## 《拍卖法》拍卖程序规则（`CnLaw/Semantics/Economic/MarketRegulation/AuctionProcedureRules.lean`）

模块 `CnLaw.Semantics.AuctionProcedureRules`，命名空间 `CnLaw.Semantics.AuctionProcedureRules`。

依据 `corpus/auction_law.md` 第 20、26、29、34、36、44 至 55 条（2015-04-24 第二次修正）。转委托、代理、撤回、应价约束、委托合同、公告与展示期限、保留价、落槌成交、成交确认与笔录、账簿保管、证照变更与产权过户等要件由外部事实核定；期限按整数日输入并判定边界。程序违反的具体制裁、第 56、57、66 条佣金规则不在本模块，佣金由 `AuctionCommission` 覆盖。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 20 条：受托后未经委托人同意不得转委托 | `reEntrustViolation` | `reEntrustViolation_iff` |
| 第 26 条：委托人可自行办理或委托代理人办理 | `principalRepresentation` | `principalRepresentation_iff` |
| 第 29 条：拍卖开始前撤回，按约定费用或合理费用 | `mayWithdraw`, `withdrawalCharge` | `mayWithdraw_iff`, `withdrawalCharge_agreed`, `withdrawalCharge_no_agreement` |
| 第 34 条：竞买人可自行参加或委托代理人参加 | `bidderRepresentation` | `bidderRepresentation_iff` |
| 第 36 条：应价不得撤回；更高应价使原应价丧失约束力 | `bidBinding`, `withdrawalEffective` | `bidBinding_iff`, `outbid_releases`, `withdrawal_never_effective` |
| 第 44 条：委托拍卖合同应载明九项事项 | `ContractFacts`, `contractComplete` | `contractComplete_iff`, `missing_commission_fails` |
| 第 45 条：拍卖日七日前发布公告 | `announcementTimely` | `announcementTimely_iff`, `announcement_edges` |
| 第 46 条：公告应载明五项事项 | `AnnouncementFacts`, `announcementRequirement`, `announcementComplete` | `announcementRequirement_iff`, `announcementComplete_iff` |
| 第 47 条：通过报纸或其他新闻媒介发布 | `announcementChannel` | `announcementChannel_iff` |
| 第 48 条：拍卖前展示标的且展示不少于两日 | `displayTimely`, `displayRequirement` | `displayTimely_iff`, `displayRequirement_iff`, `display_edges` |
| 第 49 条：拍卖前宣布拍卖规则和注意事项 | `rulesAnnouncedOk` | `rulesAnnouncedOk_iff` |
| 第 50 条：无保留价应说明；有保留价而最高应价未达保留价时该应价无效并停止拍卖 | `noReserveAnnounced`, `bidEffective`, `stopAuction` | `noReserveAnnounced_iff`, `bidEffective_iff`, `bidEffective_with_reserve`, `stopAuction_iff`, `stop_with_reserve`, `no_stop_at_reserve` |
| 第 51 条：最高应价经落槌或以其他公开表示买定方式确认后成交 | `saleConcluded` | `saleConcluded_iff`, `unconfirmed_no_sale` |
| 第 52、53 条：成交确认书；笔录及签名 | `saleConfirmation`, `recordSigned` | `saleConfirmation_iff`, `recordSigned_sold_iff`, `recordSigned_unsold_iff` |
| 第 54 条：账簿、笔录等自合同终止之日起保管不少于五年 | `retentionMet`, `recordsRetention` | `retentionMet_iff`, `retention_edges`, `recordsRetention_iff` |
| 第 55 条：持成交证明与材料办理证照变更、产权过户 | `transferDocuments` | `transferDocuments_iff` |
