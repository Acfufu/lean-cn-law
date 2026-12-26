## Firearms Control Law, Articles 4 and 20 · Does periodic inspection entail authority to station inspectors?

Module `CnLaw.Semantics.Administrative.FirearmsControl.Oversight`, theorem namespace `CnLaw.Semantics.FirearmsControl.Oversight`.

The [Firearms Control Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_03a88157bf8a49c19f6b35a2e3ce5c19.html) took effect on 1996-10-01 under Article 50. It was amended on 2009-08-27 and again on 2015-04-24. The [second amendment](https://slhp.ezhou.gov.cn/zwgk/zc/qt/202110/t20211022_434577.html) took effect on publication that day. The model uses the latter edition of `cn_04_030`, covering the sole paragraph of each article.

Public security organs must periodically inspect enterprises that deal in civilian firearms even when they do not manufacture them. Even a positive assessment of necessity gives no basis under Article 20 to station inspectors there. If manufacturing status becomes uncertain, the duty remains and the power is unresolved. If manufacturing is also confirmed, necessity determines whether the discretionary power applies. Testing both inputs together makes no finding on the legality of the business. Article 17(1) prohibits manufacturers from selling the civilian firearms they produce themselves.

| Provision and projection | Test | Theorems |
| --- | --- | --- |
| Art. 4(1), sentences 1 and 3, national and hierarchy | National competence belongs to the State Council public security department. Supervision depends on superiority over the other public security organ. | `authority_roles` |
| Art. 4(1), sentence 2, territorial | The local government public security organ must be at or above county level and the matter must fall within its administrative area. Below county or outside the area fails. An unknown level leaves an otherwise qualifying case open. | `local_limits`, `county_boundary` |
| Art. 20(1), both clauses, periodicDuty and residentPower | Either manufacturing or dealing suffices for periodic inspection. Stationing requires both manufacturing and necessity. | `inspection_limits`, `duty_without_power`, `mixed_business`, `seller_cases` |
| Art. 20 read with Art. 4 | The power implies coverage by the duty. Local competence and hierarchical supervision remain separate questions. | `local_overlap`, `jurisdiction_independent` |

Given applicability of the law under Article 2 and a verified public security organ, pass the agency, enterprise and mandate to `applies.expected`. A negative result concerns only the specified basis. Periodic checks cover manufacture, sale, storage and ledger entries, among other matters. The model leaves individual classification, case assignment, frequency, performance and remedies unresolved. The second clause of Article 20 inherits the actor from the first.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_030 --articles 4 20` to compare the five clauses. Check the proofs in the project environment with `lake env lean CnLaw/Semantics/Administrative/FirearmsControl/Oversight.lean`.
