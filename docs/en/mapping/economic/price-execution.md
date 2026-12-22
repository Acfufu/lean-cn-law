## Price Law, Articles 3 and 12 — What still binds a seller after a ceiling is lifted?

Module CnLaw.Semantics.Economic.Price.PriceExecution, namespace CnLaw.Semantics.PriceExecution

[Formal model](../../../../CnLaw/Semantics/Economic/Price/PriceExecution.lean) · [Price Law of the PRC, published by SAMR](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/jls/art/2023/art_3da9131ab041449d9af2af886ee33766.html) (adopted 29 December 1997, effective 1 May 1998, `cn_05_030`)

Suppose the guidance band is 90–110 fen per unit, a ceiling sets a maximum of 100 and a freeze requires exactly 101. A quote of 100 meets the ceiling but misses the frozen price. Lifting only the ceiling leaves that discrepancy. Lifting only the freeze makes the quote consistent with both remaining requirements. All amounts are hypothetical.

| Question | Theorems |
|---|---|
| Article 3(4)–(5). Use inclusive bounds derived from the benchmark and permitted variation in the instrument. Equal bounds represent a single government-set price. | `within_band_iff`, `fixed_price_iff` |
| Articles 12 and 20. For central departments, provincial departments and city or county governments, both listed authority and the remaining conditions for lawful application must be established. A negative finding on either rules out that route. Otherwise, if either remains open, so does the result. | `listed_basis_established_iff`, `listed_basis_negated_iff`, `listed_basis_undetermined_iff` |
| Articles 12 and 20. Under the existing city or county government route, confirming a departure requires provincial authorization, catalogue coverage, other conditions for lawful application and an out-of-range quote. | `city_county_basis_iff`, `city_departure_iff`, `departure_iff` |
| Article 12. One confirmed discrepancy suffices. The result remains open exactly when a quote misses a requirement of uncertain applicability and no discrepancy is confirmed. | `non_execution_iff`, `clear_iff`, `pending_iff`, `uncertain_freeze` |
| Article 12 read with Articles 30–32. Check the remaining amounts after lifting the freeze, the ceiling or both. | `cap_after_thaw`, `freeze_after_cap_lifted`, `both_lifted` |
| With all three in force, a quote exists exactly when the frozen price falls within the band and meets the ceiling. After thawing, the lower bound must be at most both the upper bound and the ceiling. | `feasible_with_freeze`, `incompatible_orders`, `feasible_after_thaw` |

Only a maximum price under Article 30 and an exact freeze under Article 31 are tested here. Verify lawful adoption, territorial and product scope, supersession and actual withdrawal independently. Article 32 requires prompt withdrawal once the relevant circumstances cease and gives no fixed day count. A duty to withdraw alone does not establish withdrawal. A ceiling below a concurrently binding frozen price makes every quote miss a requirement. This conditional result establishes no statutory defect, right to disregard an order or liability. Filing and reporting duties are outside the amount check.
