## Who holds the bankruptcy claim after an unlawful transfer of another person’s property?

Module `CnLaw.Semantics.CivilCommercial.Bankruptcy.UnlawfulTransfer`, namespace `CnLaw.Semantics.Bankruptcy.UnlawfulTransfer`.

Articles 30 and 31 of the [Supreme People’s Court provisions on the Enterprise Bankruptcy Law (II)](https://www.court.gov.cn/fabu/xiangqing/282631.html), revised on 23 December 2020 with effect from 1 January 2021. Each inquiry concerns one unlawful transfer to a third party of another person’s property in the debtor’s possession.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 30 | Where the third party acquired title in good faith and the original holder cannot recover the asset, a pre-acceptance transfer yields an ordinary claim for the established loss debt. After acceptance, classification as a common-benefit debt also requires loss caused by the administrator or relevant personnel performing their duties. | `owner_routes` |
| 31 | The third party paid the debtor but did not acquire title, and the original holder lawfully recovered the asset. The resulting debt for the consideration is ordinary for a transfer before acceptance and a common-benefit debt for one after acceptance. | `purchaser_routes` |
| Both articles | The two articles cannot both give positive results on the same transfer. Only Article 30 requires the post-acceptance link to performance of duties. If order within a day is unknown, dates of payment and recovery cannot settle it. | `no_double_route`, `after_acceptance`, `order_unresolved` |
| Sources | Check each opening clause and both numbered items. | `provision_locations` |

Temporal applicability, title under Civil Code Article 311, the existence of the relevant debt, recovery and causation are external findings. Acceptance refers to the bankruptcy petition. Unresolved timing remains undetermined. No amount, actual distribution or alternative ground of recovery is inferred.
