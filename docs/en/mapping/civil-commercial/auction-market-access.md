## Auction Law: market access and subject qualification (`CnLaw/Semantics/Economic/MarketRegulation/AuctionMarketAccess.lean`)

Source: `corpus/auction_law.md`, Articles 2, 3, 10–16, 25, 32, 38 and 67 (second amendment of 2015-04-24). Territorial scope, auction form, licensing and registered capital, qualifications and disqualifications of auctioneers, and party status are entered as external three-valued facts and integers. Under Article 15(1) the junior-college-or-above education requirement and the "auction professional knowledge" requirement are two separate conjuncts: `AuctioneerFacts.professionalKnowledge` is an independent input fact, not folded into education. Where education is established but professional knowledge is negated or undetermined, appointment is negated or not established respectively. Registered capital is an integer in yuan, with the thresholds inclusive.

| Provision and boundary | Executable definitions | Universal theorems |
|---|---|---|
| Art. 2: the Law applies to auction activities conducted by auction enterprises within China | `withinScope` | `withinScope_iff`, `outside_territory_not_in_scope`, `no_auction_enterprise_not_in_scope` |
| Art. 3: public bidding and transfer to the highest bidder, both required | `auctionForm` | `auctionForm_iff`, `secret_bid_not_auction`, `not_to_highest_bidder_not_auction` |
| Art. 10: enterprise legal person established under this Law and the Company Law | `auctioneerStatus` | `auctioneerStatus_iff`, `not_enterprise_legal_person_not_auctioneer` |
| Art. 11: provincial approval together with statutory conditions | `auctionBusinessPermitted` | `permitted_iff`, `unapproved_business_negated`, `conditions_failed_negated` |
| Art. 12: RMB 1,000,000 registered capital (inclusive) and six licensing conditions | `LicenseFacts`, `capitalMet`, `licenseConditions` | `capitalMet_iff`, `licenseConditions_iff`, `under_capital_fails` |
| Art. 13: RMB 10,000,000 for relic auctions and relic-auction professional staff | `relicCapitalMet`, `relicAuctionEligible` | `relicCapitalMet_iff`, `relicAuctionEligible_iff`, `relic_capital_implies_ordinary`, `relic_capital_edges` |
| Art. 14: auctions are presided over by an auctioneer | `auctionPresided` | `auctionPresided_iff` |
| Art. 15(1): education, professional knowledge, two years' experience and good conduct, all conjunctive | `AuctioneerFacts`, `experienceMet`, `appointmentStatus` | `experienceMet_iff`, `appointmentStatus_iff`, `appointment_requires_professional_knowledge`, `missing_professional_knowledge_bars`, `undetermined_professional_knowledge_not_appointed` |
| Art. 15(2): dismissal from public office or revoked certificate less than five years ago (five-year bar), or intentional-crime criminal punishment (lifetime bar), bars appointment | `fiveYearBar`, `statutoryBar` | `dismissal_bars`, `dismissal_five_years_no_bar`, `revoked_under_five_bars`, `revoked_five_years_no_bar`, `intentional_crime_bars`, `barred_cannot_serve` |
| Art. 16: industry association examination and certificate issuance | `certificateIssued` | `certificateIssued_iff`, `failed_exam_no_certificate` |
| Arts. 25, 32, 38: status of principal, bidder and buyer | `participantCategory`, `principalStatus`, `bidderStatus`, `buyerStatus` | `participantCategory_iff`, `principalStatus_iff`, `bidderStatus_iff`, `buyerStatus_iff`, `buyer_is_bidder`, `buyer_not_highest_not_buyer` |
| Art. 67: foreign parties consigning or bidding within China | `foreignParticipationApplies` | `foreignParticipationApplies_iff`, `foreign_subject_in_prc_applies` |
