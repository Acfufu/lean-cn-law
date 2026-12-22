## Evidence for seismic monitoring, field command and temporary resettlement

[Statutory text](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201606/t20160602_780690.html) (edition effective 2009-05-01, `cn_04_033`)

Module and namespace: `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence`.

Articles 24, 48, 51 and 59–61 cover project safeguards, the basis for declaring an emergency period, field command, temporary resettlement and the return of land. A working group requires a separate finding of need. Reclamation must precede return where the duty applies.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 24](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L15) | A known project category and failure to avoid harm to either protected interest defeat the combined check. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.avoidance_failed_iff` |
| [Art. 24](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L22) | The additional interference protection route is excluded if the national key project or unavoidable harm condition fails, or installation is infeasible. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.addition_excluded_iff` |
| [Art. 24](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L28) | The replacement route is excluded if a common prerequisite fails or additional protection is feasible. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.replacement_excluded_iff` |
| [Art. 48](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L34) | Within jurisdiction the basis fails exactly if no forecast opinion was released or the declaration disregards the forecast. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.declaration_excluded_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L40) | A known grade below the highest level excludes the field command requirement in this paragraph. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.field_excluded_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L48) | A lower grade or a confirmed lack of need excludes the working group requirement. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.group_excluded_iff` |
| [Art. 59](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L56) | The joint prerequisite requires both a need for temporary resettlement and confirmed safety. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.placement_ready_iff` |
| [Art. 59](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L61) | A finding of no need or a failed safety check defeats the joint prerequisite. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.placement_failed_iff` |
| [Art. 60](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L66) | Siting passes only with convenient access, support for recovery and exclusion of both hazard types. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.site_ready_iff` |
| [Art. 60](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L73) | Failure of either convenience condition or confirmation of either hazard rules out the site despite missing evidence elsewhere. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.site_failed_iff` |
| [Art. 61](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L80) | Non-expiry or conversion to permanent use excludes the return duty in this sentence. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.handback_not_due_iff` |
| [Art. 61](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L85) | The combined result fails on non-expiry, permanent use, failure to return land to its original user or lack of prior reclamation. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.handback_combined_failed_iff` |
| [Art. 61](../../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L91) | After expiry and return without conversion, only the second result changes with evidence of prior reclamation. | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.return_requires_prior_reclamation` |

Project category, unavoidable harm, disaster grade, jurisdiction and expiry require external findings. The tests do not establish an actual declaration or overall site safety. The second land result combines applicability and performance. A negative answer alone cannot establish a breach.
