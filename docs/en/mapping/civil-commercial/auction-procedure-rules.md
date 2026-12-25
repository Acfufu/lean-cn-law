## Auction Law: auction procedure rules (`CnLaw/Semantics/Economic/MarketRegulation/AuctionProcedureRules.lean`)

Source: `corpus/auction_law.md`, Articles 20, 26, 29, 34, 36, 44–55 (second amendment of 2015-04-24). Re-entrustment, representation, withdrawal, bid binding, the consignment contract, notice and display periods, reserve price, sale by the fall of the hammer, confirmation and record, record retention, and certificate/title transfer are entered as external facts; periods are integer days tested at their boundaries. Sanctions for procedural violations and the commission rules in Articles 56, 57 and 66 are outside this module; commissions are covered by `AuctionCommission`.

| Provision and boundary | Executable definitions | Universal theorems |
|---|---|---|
| Art. 20: no re-entrustment without the principal's consent | `reEntrustViolation` | `reEntrustViolation_iff` |
| Art. 26: the principal may act personally or through an agent | `principalRepresentation` | `principalRepresentation_iff` |
| Art. 29: withdrawal before the auction starts; agreed or reasonable costs | `mayWithdraw`, `withdrawalCharge` | `mayWithdraw_iff`, `withdrawalCharge_agreed`, `withdrawalCharge_no_agreement` |
| Art. 34: a bidder may bid personally or through an agent | `bidderRepresentation` | `bidderRepresentation_iff` |
| Art. 36: bids are irrevocable; a higher bid releases the earlier bid | `bidBinding`, `withdrawalEffective` | `bidBinding_iff`, `outbid_releases`, `withdrawal_never_effective` |
| Art. 44: nine required items of the consignment contract | `ContractFacts`, `contractComplete` | `contractComplete_iff`, `missing_commission_fails` |
| Art. 45: auction notice at least seven days before the auction day | `announcementTimely` | `announcementTimely_iff`, `announcement_edges` |
| Art. 46: five items the notice must state | `AnnouncementFacts`, `announcementRequirement`, `announcementComplete` | `announcementRequirement_iff`, `announcementComplete_iff` |
| Art. 47: notice through newspapers or other news media | `announcementChannel` | `announcementChannel_iff` |
| Art. 48: display before the auction for at least two days | `displayTimely`, `displayRequirement` | `displayTimely_iff`, `displayRequirement_iff`, `display_edges` |
| Art. 49: announce the auction rules and matters for attention before the auction | `rulesAnnouncedOk` | `rulesAnnouncedOk_iff` |
| Art. 50: no-reserve auctions must be announced; a highest bid below the reserve is ineffective and the auction must stop | `noReserveAnnounced`, `bidEffective`, `stopAuction` | `noReserveAnnounced_iff`, `bidEffective_iff`, `bidEffective_with_reserve`, `stopAuction_iff`, `stop_with_reserve`, `no_stop_at_reserve` |
| Art. 51: sale concluded when the highest bid is confirmed by the fall of the hammer or another public declaration of acceptance | `saleConcluded` | `saleConcluded_iff`, `unconfirmed_no_sale` |
| Arts. 52, 53: written confirmation; auction record and signatures | `saleConfirmation`, `recordSigned` | `saleConfirmation_iff`, `recordSigned_sold_iff`, `recordSigned_unsold_iff` |
| Art. 54: complete books, records and other materials kept for at least five years from termination of the consignment contract | `retentionMet`, `recordsRetention` | `retentionMet_iff`, `retention_edges`, `recordsRetention_iff` |
| Art. 55: transfer of certificates and title with the auction certificate and related materials | `transferDocuments` | `transferDocuments_iff` |
