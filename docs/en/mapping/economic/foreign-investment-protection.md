## Equal participation, remittances and protection of technology and trade secrets

Module `CnLaw.Semantics.Economic.ForeignInvestment.Protection`, namespace `CnLaw.Semantics.ForeignInvestment.Protection`.

[Foreign Investment Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html) (`cn_05_055`), adopted on 2019-03-15 and effective from 2020-01-01. The [Ministry of Commerce database](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=66447) lists it as in force. The cited text matches the fixed mirror `lexifina/china-law@8cfb75cf/法律/外商投资法`.

| Provision | Facts and limits | Proof |
| --- | --- | --- |
| 15(1–2) | Unequal access to lawful participation in drafting and unequal application of state mandatory standards are separate tests. The latter does not require prior participation. | `standard_application_independent`, `standard_voice_independent` |
| 16(1) | A qualified bidder can face a barrier to fair competition even when origin is unknown. Equal treatment of the supply separately tests domestic production of goods or domestic provision of services. | `procurement_domestic_test`, `procurement_competition_test`, `procurement_barrier_without_origin` |
| 16(1) | Without established foreign-invested enterprise status, both procurement and standards assessments remain open. | `unverified_enterprise_treatment` |
| 21(1) | If foreign investor status, a listed fund category or currency class is unconfirmed, both directions remain open. Unlisted funds receive no automatic approval or exclusion. | `remittance_missing_class`, `remittance_investor_scope` |
| 21(1) | Both renminbi and foreign exchange qualify. For domestic contributions, profits, capital gains, asset disposal proceeds, IP royalties and liquidation proceeds, legality is checked separately for each direction. Each direction is also checked separately for compensation and damages, both of which require lawful acquisition. | `remittance_award_outbound`, `remittance_award_directions`, `remittance_ordinary_directions` |
| 22(1–2) | An agency or its staff using administrative means to compel technology transfer triggers the prohibition even without intellectual property infringement. Infringement alone cannot establish administrative means. | `forced_transfer_elements`, `forced_transfer_without_infringement` |
| 23(1) | A duty arises on learning either protected party’s trade secret in the course of official duties. Absent leakage, the other branch requires both provision to another person and its unlawfulness. | `investment_secrecy_duty`, `investment_illegal_supply`, `investment_confidentiality_facts` |
| 23(1) | If the administrative actor cannot be classified, confidentiality and the forced transfer prohibition remain unresolved. | `investment_unknown_actor` |
| 39(1) | Discipline applies when a staff member leaks a trade secret learned on duty or unlawfully provides it to another person. Criminal liability also requires a crime. If the branch is negated but a crime on that very basis is asserted, both findings await review. | `investment_staff_leak`, `investment_staff_crime`, `investment_staff_discipline_facts`, `investment_staff_criminal_facts`, `investment_staff_conflict` |
| 39(1) | This branch does not repeat the ownership categories of Article 23. Unknown ownership leaves discipline triggered for a proven leak or unlawful provision by staff of a secret learned on duty. Agency conduct alone cannot establish individual liability. | `investment_secret_owner_pending`, `investment_supply_owner_pending`, `investment_agency_no_attribution` |

Each test concerns one actor and matter. A negative finding concerns only the stated elements. Eligibility, location, lawfulness, coercion, trade secret status and criminality require outside evidence. Article 39 is limited to the trade secret branch in foreign investment work. These tests do not decide awards, individual offences or the consequences of other misconduct.

See the [existing regime models](foreign-investment-regime.md) for takings, public commitments and complaints under Articles 20, 25 and 26.
