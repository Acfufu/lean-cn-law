## Mining rights contracts, continued performance and acquisition by registration

Module `CnLaw.Semantics.CivilCommercial.Contracts.MiningRightsTransfer`, namespace `CnLaw.Semantics.MiningRightsTransfer`.

Articles 5–8 of the [Supreme People’s Court interpretation on mineral resource disputes](https://www.court.gov.cn/fabu/xiangqing/487001.html), Judicial Interpretation No. 2 of 2026, adopted on 13 December 2025 and effective from 1 February 2026. Check Article 23 and other temporal rules separately, particularly for facts predating 1 July 2025.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 5 | For a lawfully formed agreement within scope, check the request for effect upon formation against exceptions under state rules, the original grant and the parties’ agreement. | `formation_iff`, `formation_negated_iff` |
| 6 | For effective transfer or contribution contracts, continued performance after breach does not require a separate demand. Termination with liability requires a demand and persistent non-performance through a reasonable period. | `performance_iff`, `before_demand` |
| 7 | After a second transfer and registration to a third party, assess the combined claim for termination, refund and liability separately from invalidity of the later contract. Unresolved collusion affects only the latter. | `resale_iff`, `separate_collusion` |
| 8 | Contractual effect and acquisition by entry in the register are distinct. Where the certificate conflicts with the register, proof that the register is wrong affects reliance on its contents. | `register_iff`, `formation_before_entry` |
| Sources | Check the separate paragraphs governing contracts, claims and registration. | `provision_locations` |

Contract type, duties, registration, reasonable time after demand, collusion and causation require external findings. Failure of the general test implies neither invalidity nor accuracy of a certificate. Partial claims outside the specified combinations are reserved.
