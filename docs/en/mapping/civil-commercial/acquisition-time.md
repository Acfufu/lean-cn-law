## When to assess good faith and what delivery of certain movables establishes

Module `CnLaw.Semantics.CivilCommercial.Property.AcquisitionTime`, namespace `CnLaw.Semantics.Property.AcquisitionTime`.

Articles 17 and 19 of the [Supreme People’s Court Interpretation I on the Property Book of the Civil Code](https://www.court.gov.cn/zixun/xiangqing/282101.html), Judicial Interpretation No. 24 of 2020, adopted on 25 December 2020 and effective from 1 January 2021. Applicability of [Civil Code](https://www.court.gov.cn/zixun/xiangqing/233181.html) Articles 225–227 and 311 is assessed separately.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 17(1)–(2) | Use completion of registration or delivery. For prior possession use the effective time of the transfer act. For assignment of a restitution claim use the effective time of that agreement. Findings may differ at those times. | `mode_coverage`, `ordinary_paths`, `distinct_delivery_times` |
| 17(3) | Special legislation controls where applicable. An unresolved choice of law, a missing controlling time or an unresolved ordinary path when it governs leaves the time unknown. | `special_precedence`, `missing_iff` |
| Art. 17 findings | Read the external finding at the controlling time alone. Without that time good faith remains unresolved. | `finding_iff` |
| 19 | Delivery of an Article 225 movable to the transferee satisfies Article 311(1)(3). Even with established delivery, a special law’s time for assessing good faith may be unknown. | `publicity_iff`, `delivery_without_time` |
| Sources | Check each paragraph of Article 17 and Article 19. | `provision_locations` |

All timestamps share the same precision and zero is valid. An unresolved special rule conservatively leaves the time unknown. Retained possession by the transferor is outside the two specified methods. Ownership and effects against third parties are left open.
