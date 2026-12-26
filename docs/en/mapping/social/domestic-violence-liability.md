## What follows from domestic violence and from breaching a protection order?

Module `CnLaw.Semantics.Social.DomesticViolence.Liability`, namespace `CnLaw.Semantics.Social.DomesticViolence.Liability`.

The [Anti-Domestic Violence Law of the People’s Republic of China](https://xxgk.jcgov.gov.cn/szfgzbm/jcsgaj/fdzdgknr_31177/fgwj_31187/202203/t20220321_1570738.shtml) (`cn_06_023`) was adopted on 27 December 2015 and took effect on 1 March 2016 under Article 38. The [28 August 2026 list of laws in force](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) records adoption in 2015. Both provisions use paragraph 1 of the pinned 2015-12-27 edition.

| Provision | Question | Theorems |
| --- | --- | --- |
| Article 33(1) | Public security and criminal liability each require domestic violence and their respective legal elements. Public security sanctions can apply without an order breach. | `violence_paths`, `any_violence_basis`, `violence_without_breach` |
| Article 34(1), both branches | A criminal breach by the respondent entails criminal accountability. A noncriminal breach requires the court to admonish the respondent even without fresh violence. Both outcomes remain pending if the breach is established but its criminal character is unresolved. | `mandatory_paths`, `crime_excludes_others`, `pending_crime`, `breach_without_new_violence` |
| Article 34(1), second branch | Only a noncriminal breach allows discretionary measures based on gravity. Either measure presupposes a duty to admonish regardless of performance. Unresolved gravity leaves this duty intact. An excessive proposal fails immediately. | `fine_limit`, `detention_limit`, `discretion_requires_admonition`, `pending_fine` |

Replay the examples at the end of the module. Supply `orderBasis.expected` with an established breach, a negated crime, established support based on gravity, the fine in fen, detention in days and the category queried. Check each option separately. At 100000 fen and 16 days only the fine passes. At 100001 fen and 15 days only detention passes. Both ceilings are inclusive. Zero tests the ceiling alone and does not authorize a zero sanction. Assess gravity per proposal. Declining both measures leaves admonition mandatory.

For `violenceBasis.expected`, supply domestic violence, public security violation, criminal character of the violence and the category queried. Each article assesses criminality for its own conduct. [Article 12 of the Supreme People’s Court provisions](https://www.court.gov.cn/fabu/xiangqing/366021.html) addresses criminal breaches and other offences. Offence classification, effects of service, cumulative sanctions and remedies remain outside the model. The Article 34 exception field identifies the noncriminal branch. The extracted summary omits gravity as a separate consideration. The quotation and model retain it.
