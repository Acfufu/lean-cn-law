## Can a railway enterprise implement a charge without announcing it?

No. Article 25 lets the enterprise set certain rates and incidental charges. Article 26 bars implementation of any listed price, fee item or standard that remains unannounced. If publication is uncertain, the bar remains unresolved.

Module `CnLaw.Semantics.Economic.Railway.Pricing`, namespace `CnLaw.Semantics.Economic.Railway.Pricing`.

The [Railway Law of the PRC](https://www.nra.gov.cn/xxgk/gkml/ztjg/gfzd/fl/202111/t20211111_261214.shtml) (`cn_05_009`) took effect on 1 May 1991 under Article 74. It was first amended on 27 August 2009. The [second amendment](https://source.nra.gov.cn/jglz/apjc/zcfg/202106/t20210624_198499.shtml) replaced Article 25 and took effect upon promulgation on 24 April 2015. Articles 25 and 26 were checked against the pinned text on 26 December 2026. The [consultation draft](https://source.nra.gov.cn/xxgk/gkml/ztjg/zqyj/202611/t20261123_352405.shtml) is excluded.

| Provision | Test | Theorems |
| --- | --- | --- |
| 25(1), sentence 1 | Competitive passenger, freight and baggage rates follow market pricing. Both government modes are excluded. | `competition_priority` |
| 25(1), sentence 2 | For noncompetitive rates, check authority and scope for the proposed government-guided or government-fixed mode against central and local catalogues. Either failure rules it out. If both pass but competition remains uncertain, the result stays open. | `catalogue_boundary` |
| 25(1), sentence 3 | Enterprises set parcel rates and the items and standards for passenger and freight incidentals. The statutory bases remain distinct even when the same enterprise acts. | `basis_by_charge` |
| 26(1), first clause | Passenger fares, freight, parcel and baggage prices, and incidental items and standards must be announced. Announcing a freight fee item alone leaves its standard uncovered. | `notice_required`, `separate_fee_notices` |
| 26(1), second clause | An unannounced charge cannot be implemented. Uncertain publication leaves the bar unresolved. | `bar_status`, `unpublished_blocks` |
| 25(1) and 26(1) | An enterprise-set parcel rate with an announced price passes both checks. The same basis fails for baggage. | `joint_status`, `parcel_and_baggage` |

Article 26 does not expressly name the announcing party. The extracted record identifies the railway enterprise. The government label in the Article 25 record does not give the government power to set market prices.

Each query tests one charge and one proposed basis. Competition, catalogue authority and scope, and publication for each object require external evidence. Announcing a rate alone does not establish publication of the price. Either failure defeats the combined test. Both checks must pass for success. Remaining cases stay open. Price amounts, publication formalities, other implementation conditions and sanctions are outside scope.
