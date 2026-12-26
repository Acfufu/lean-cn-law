## Which ten-day period applies after a crash?

Module `CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure`, namespace `CnLaw.Semantics.Administrative.RoadTraffic.AccidentProcedure`.

[Implementing Regulations for the Road Traffic Safety Law, Chapter V, revised 7 October 2017](https://xzfg.moj.gov.cn/front/law/detail?LawID=75) · [Source text](../../../../corpus/road_traffic_safety_law_impl.md#L549-L587) · [Lean](../../../../CnLaw/Semantics/Administrative/RoadTraffic/AccidentProcedure.lean)

A written request on day 10 after receipt meets the time condition. Mediation itself has a separate start event. For injury, treatment ending or a disability rating can provide that event. The caller supplies elapsed days under the applicable counting rules. A missing date stays unknown.

| Article | Condition checked | Theorems |
| --- | --- | --- |
| 86(1) | For motor–motor or motor–nonmotor road crashes, check absence of injury or death and dispute, all eight entries and joint signatures before clearing. | `signed_exit_iff` |
| 87(1) | For two non-motor vehicles or a non-motor vehicle and pedestrian, check the no-casualty and clarity conditions for clearing before talks. | `clear_before_talks_iff` |
| 88(1) | When a motor vehicle damages facilities, distinguish triggering of the report-and-wait/no-leaving duty and movable-clearance duty from separate breaches of reporting/waiting, leaving the scene, and failing to move clear (preserving the non-movable branch). | `move_without_leaving_iff` · `facility_damage_distinctions` |
| 89(1) | For an officer at the scene, check the conditions for ordering clearance, including a prior record. | `order_clearance_iff` |
| 89(2) | For no casualty, clear facts and a movable motor vehicle, check permission for on-site mediation after a joint request, separately from the written application. | `on_site_mediation_iff` |
| 90(1) | Notify the insurer if the vehicle is insured and rescue requires insurer payment. | `insurer_notice_iff` |
| 90(2) | Check failure to notify the fund manager when an advance is needed, even if the insurer also needs notice. | `notices_can_coexist` |
| 91(1) | Check both causal role and severity of fault without inferring a damages percentage. | `assessment_basis_iff` |
| 92(1) | Flight triggers the full-liability rule. Proven fault of the other party opens discretion to reduce liability. | `reduction_discretion` |
| 92(2) | Intentional scene destruction, fabrication or destruction of evidence is a separate ground for full liability. | `tampering_iff` |
| 93(1) | Select ten days from scene investigation or five from the confirmed expert result. A missing selected date stays unknown. | `finding_clocks` · `finding_endpoints` |
| 94(1) | Check the dispute, unanimity, writing and receipt-based window before any litigation bar. | `written_request_iff` · `missing_receipt` |
| 94(2) | Keep death, injury and property-loss start events independent, including alternative injury dates. | `injury_alternatives` · `mixed_starts` |
| 95(1) | The ten-day mediation period runs from its own start event, independently of receipt of the finding. | `mediation_clock` · `independent_windows` |
| 95(1) | An agreement and a prepared mediation document still require all parties’ signatures for effectiveness. | `settlement_effective_iff` |
| 96(1) | A prior civil filing bars acceptance even if an ordinary written request meets the other conditions. | `litigation_bar_iff` · `ordinary_application_blocked` |
| 96(2) | A civil filing during mediation ends that mediation. | `mediation_ends_iff` |
| 97(1)–(2) | For an off-road vehicle accident reported to traffic police, activate the general reference procedure only when Article 97(2) train and ferry exceptions are negated; train and ferry accidents are excluded for separate national rules. | `off_road_procedure_iff` |

Each row concerns selected conditions within a single accident and procedural stage. Different loss types can have different dates. The model leaves a combined deadline, discretionary reductions, priority between liability rules and civil compensation amounts open. On-site mediation under Article 89 and the ordinary application under Article 94 are separate routes; Article 97(2) train and ferry accidents are excluded from the general reference procedure and governed by separate national rules.
