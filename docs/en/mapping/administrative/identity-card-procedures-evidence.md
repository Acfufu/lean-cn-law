## Resident identity cards: issue deadlines, inspection grounds and disclosure liability

[Statutory text](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/203777/index.html) (edition effective 2012-01-01, `cn_04_042`)

Module and namespace: `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence`.

The tests distinguish an unknown extension from an insufficient one and from a reported extension above the cap. Separate checks cover the location, statutory grounds and authority to inspect. For staff disclosures, the criminal, non-criminal and civil routes are tested independently.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 12](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L14) | Lack of urgency or confirmation that no application is pending defeats the temporary card test. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.temporary_ineligible_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L18) | A day beyond 90 always fails. After day 60, an ineligible region, improper extension or insufficient extension within the cap also defeats timeliness. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.late_with_length_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L30) | An unknown extension cannot rescue a negative finding on region or propriety after day 60, or a date beyond day 90. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.late_without_length_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L41) | A length over the cap has the same effect as an unknown length on the timeliness test alone. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.excessive_extension_unusable` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L45) | All five transport locations must be excluded and the event or designation test must fail to exclude the venue. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.venue_excluded_iff` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L51) | Excluding all grounds requires excluding the separate statutory route plus either lack of need or failure of every listed situation. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.grounds_excluded_iff` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L58) | For a confirmed officer, a failure of duty, prior identification or statutory grounds defeats permission. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.inspection_excluded_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L63) | For covered staff, both acquisition routes must fail to exclude the source. Non-card data or no leak independently defeats the test. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.breach_excluded_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L70) | For covered staff, a negated breach or a finding of no crime excludes the criminal route. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.criminal_route_excluded_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L76) | For covered staff, a negated breach or a confirmed crime excludes the non-criminal route. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.noncriminal_route_excluded_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L82) | For covered staff, either no breach or no resulting harm excludes this civil route. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.civil_route_excluded_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/IdentityCard/ProceduresEvidence.lean#L88) | Once the breach is confirmed, unresolved criminal status leaves both sanction routes pending while civil liability tracks harm. | `CnLaw.Semantics.Administrative.IdentityCard.ProceduresEvidence.harm_independent_of_classification` |

An extension above 30 days is not truncated. Article 15 concerns inspection under paragraph 1 and confers no seizure authority here. Article 19 covers staff only. Criminal classification and causation are inputs. No fine or compensation is calculated.
