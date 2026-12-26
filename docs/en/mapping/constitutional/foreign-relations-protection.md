## How do overseas measures work together, and when can protection coexist with regulatory authority?

Module `CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction`, namespace `CnLaw.Semantics.Constitutional.ForeignRelations.ProtectionAndJurisdiction`.

The [Foreign Relations Law of the People's Republic of China](https://www.fmprc.gov.cn/web/wjb_673085/zfxxgk_674865/zcfg/fl/202306/t20230628_11105189.shtml) (`cn_02_051`) was adopted on 28 June 2023 and took effect on 1 July 2023 under Article 45. The [model for Articles 37 and 38](../../../../CnLaw/Semantics/Constitutional/ForeignRelations/ProtectionAndJurisdiction.lean) builds on the [existing assessment](foreign-relations-treaties.md) of individual measures and foreign parties. See the [coverage entries](../../../../data/semantic_coverage/foreign-relations-protection.json).

| Provision and record | Question tested | Representative theorems |
|---|---|---|
| Art. 37(1), i_58 | Each objective needs a measure that is both lawful and necessary. Different measures may cover the safety and legitimate interests of Chinese citizens and organizations overseas and protect the state's overseas interests against threats and infringement. | `support_exact`, `covered_iff`, `portfolio_iff` |
| Art. 37(1), i_58 | An open list leaves an unsupported objective unresolved. A gap requires an exhaustive list and the exclusion of every candidate for at least one objective. | `portfolio_pending_iff`, `open_program_pending` |
| Art. 37(2), i_59 | Evidence of a successful intervention alone cannot establish improvements to the protection system, working mechanisms and capacity. | `construction_exact` |
| Art. 38(1), i_60 | Foreign individuals and organizations in China retain protection for lawful interests even when they breach a prohibition. | `rights_exact`, `protection_with_breach` |
| Art. 38(2), i_61 | The state may grant or refuse entry, stay or residence to foreign individuals. For foreign organizations, supervision turns on where the activity occurs. | `jurisdiction_exact` |
| Art. 38(1)–(2), i_60 and i_61 | A foreign organization in China can have lawful rights and interests protected while its activities in China are subject to lawful supervision. An unresolved activity location leaves supervision open. | `protection_and_supervision_iff` |
| Art. 38(3), both parts of i_62 | The duty to observe Chinese law and the prohibitions concerning national security, public interest and public order share a territorial condition. A finding of breach requires that condition and at least one violation. | `breach_iff`, `conduct_exact`, `pending_location` |

For example, the state may grant or refuse entry to a foreign applicant abroad. Article 38(3) does not apply to that applicant while abroad, so the model finds neither breach nor compliance. Authority leaves the individual decision open. The Article 37 coverage test alone cannot establish unlawful state conduct. Territorial links, the nature of the interests, lawfulness and necessity require independent assessment.
