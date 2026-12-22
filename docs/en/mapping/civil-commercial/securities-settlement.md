## Formation, operations and dissolution of securities depository and clearing institutions

The [Securities Law of the People’s Republic of China](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=69345) (`cn_03_013`) was revised and promulgated on 2019-12-28 and took effect on 2020-03-01. On 2026-12-19 the cited passages in the Ministry of Commerce database, marked in force, matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/证券法`. Searches of NPC and government sites found no amendment adopted after 2026-08-28.

Module `CnLaw.Semantics.CivilCommercial.SecuritiesSettlement.SettlementInstitutions`, namespace `CnLaw.Semantics.SecuritiesSettlement.SettlementInstitutions`.

Each check concerns one matter. The combined formation, document and dissolution checks remain open unless institutional scope and consistency of evidence are confirmed. Venue rules concern trading coverage and the corresponding duties or delegation basis. Qualifications, approvals and performance require external verification. No result determines legal personality, contract validity, completed dissolution or sanctions.

| Provision | Rule and boundary | Theorems |
|---|---|---|
| 145.2 | Even when all formation conditions hold, the State Council’s securities regulator must approve establishment. Unverified approval then leaves the combined result open. | `settlement_formation_verdict` |
| 146.1.1–3 | Own funds must reach RMB 200 million. In fen, 19,999,999,999 falls short while 20,000,000,000 and 20,000,000,001 qualify. Required premises, facilities and further regulatory conditions must all be present. With funds unknown, a confirmed failure elsewhere defeats the test. Otherwise it remains open. | `settlement_capital_test`, `settlement_capital_neighbors`, `settlement_missing_funds` |
| 148.1 | Read alongside Article 150(1), “and” lists venue classes. Trading on an exchange or another national trading venue approved by the State Council independently requires centralized, unified nationwide registration and settlement. | `settlement_venue_union` |
| 148.2 | When neither class applies, registration and settlement may be entrusted to a securities depository and clearing institution or another institution lawfully conducting the business. Uncertain qualification affects only the latter route. Unresolved venue coverage cannot establish permission. | `settlement_outside_routes` |
| 149.1 | First sentence only. The institution must lawfully adopt both the charter and business rules and obtain approval for each from the State Council’s securities regulator. Approval of the charter alone fails if the rules lack approval. | `settlement_document_checks` |
| 150.1 | The same trades trigger full deposit with a securities depository and clearing institution. Even one venue class suffices. Partial deposit leaves a shortfall and Article 148(2) supplies no delegation basis. Full deposit closes the shortfall while the duty remains. | `settlement_custody_alignment`, `settlement_one_market` |
| 156.1 | An application for dissolution requires approval by the State Council’s securities regulator. If approval is unknown, the requirement holds and any shortfall remains open. Denial of an application coupled with confirmed approval leaves both results open. | `settlement_exit_review` |
