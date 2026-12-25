## 《拍卖法》市场准入与主体资格（`CnLaw/Semantics/Economic/MarketRegulation/AuctionMarketAccess.lean`）

模块 `CnLaw.Semantics.AuctionMarketAccess`，命名空间 `CnLaw.Semantics.AuctionMarketAccess`。

依据 `corpus/auction_law.md` 第 2、3、10 至 16、25、32、38、67 条（2015-04-24 第二次修正）。境内适用、拍卖形式、许可与注册资本、拍卖师任职条件及任职禁止、主体身份均由外部三值事实与整数输入。第 15 条第一项的“高等院校专科以上学历”与“拍卖专业知识”是两个并列要件：`AuctioneerFacts.professionalKnowledge` 为独立输入事实，不并入学历；学历具备而专业知识为否定或待定时，任职判断分别为否定或非肯定。注册资本以整数元计，门槛含本数。

| 条款与边界 | 可执行定义 | 全称定理 |
|---|---|---|
| 第 2 条：境内拍卖企业进行的拍卖活动适用本法 | `withinScope` | `withinScope_iff`, `outside_territory_not_in_scope`, `no_auction_enterprise_not_in_scope` |
| 第 3 条：公开竞价并将标的转让给最高应价者，两项同时成立 | `auctionForm` | `auctionForm_iff`, `secret_bid_not_auction`, `not_to_highest_bidder_not_auction` |
| 第 10 条：依本法与公司法设立的企业法人 | `auctioneerStatus` | `auctioneerStatus_iff`, `not_enterprise_legal_person_not_auctioneer` |
| 第 11 条：省级主管部门审核批准与法定条件同时具备 | `auctionBusinessPermitted` | `permitted_iff`, `unapproved_business_negated`, `conditions_failed_negated` |
| 第 12 条：一百万元注册资本（含本数）及六项许可条件 | `LicenseFacts`, `capitalMet`, `licenseConditions` | `capitalMet_iff`, `licenseConditions_iff`, `under_capital_fails` |
| 第 13 条：文物拍卖一千万元注册资本及文物拍卖专业知识人员 | `relicCapitalMet`, `relicAuctionEligible` | `relicCapitalMet_iff`, `relicAuctionEligible_iff`, `relic_capital_implies_ordinary`, `relic_capital_edges` |
| 第 14 条：拍卖活动由拍卖师主持 | `auctionPresided` | `auctionPresided_iff` |
| 第 15 条第 1 款：学历、拍卖专业知识、两年以上从业年限、品行四项并列 | `AuctioneerFacts`, `experienceMet`, `appointmentStatus` | `experienceMet_iff`, `appointmentStatus_iff`, `appointment_requires_professional_knowledge`, `missing_professional_knowledge_bars`, `undetermined_professional_knowledge_not_appointed` |
| 第 15 条第 2 款：被开除公职或吊销证书未满五年（五年禁止）、因故意犯罪受过刑事处罚（无五年期限限制）的任职禁止 | `fiveYearBar`, `statutoryBar` | `dismissal_bars`, `dismissal_five_years_no_bar`, `revoked_under_five_bars`, `revoked_five_years_no_bar`, `intentional_crime_bars`, `barred_cannot_serve` |
| 第 16 条：行业组织考核合格并发放资格证书 | `certificateIssued` | `certificateIssued_iff`, `failed_exam_no_certificate` |
| 第 25、32、38 条：委托人、竞买人、买受人身份 | `participantCategory`, `principalStatus`, `bidderStatus`, `buyerStatus` | `participantCategory_iff`, `principalStatus_iff`, `bidderStatus_iff`, `buyerStatus_iff`, `buyer_is_bidder`, `buyer_not_highest_not_buyer` |
| 第 67 条：外国主体在境内委托拍卖或参加竞买 | `foreignParticipationApplies` | `foreignParticipationApplies_iff`, `foreign_subject_in_prc_applies` |
