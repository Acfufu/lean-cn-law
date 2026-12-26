## When to clear a crash scene and how to split the remaining loss

Module `CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling`, namespace `CnLaw.Semantics.Administrative.RoadTraffic.AccidentHandling`.

[Road Traffic Safety Law, Chapter V](https://jtgl.beijing.gov.cn/jgj/jgxx/flfg/fl/205308/index.html) (amendment effective 29 April 2021) · [Chinese text](../../../../corpus/road_traffic_safety_law.md#L309-L339) · [Lean models and proofs](../../../../CnLaw/Semantics/Administrative/RoadTraffic/AccidentHandling.lean)

A scrape on a road causes only minor property damage. The basic facts are clear, but the parties dispute the cause. Article 70(3) requires them to clear the scene before negotiating. The permission in Article 70(2) requires agreement on both facts and cause. These checks leave other reporting and scene protection duties open.

Each row specifies the conditions tested. For three-valued outputs the theorems characterize both established and negated results. All other cases remain undetermined. Actors and times are specific to each provision.

| Article | Scope and controls | Theorems |
| --- | --- | --- |
| 70(1)–(3) | A driver must rescue injured people and report promptly after an on-road crash involving casualties. Without casualties and without dispute over facts or cause, check permission to leave immediately; without casualties when not leaving immediately, check the duty to report promptly together with Articles 86 and 87 of the Implementing Regulations (independent of any dispute over facts or cause). Check clearing before negotiation separately for minor property damage alone with clear basic facts. | `driver_rescue_report`, `immediate_exit_conditions`, `report_if_staying`, `clear_first_conditions`, `disputed_cause_control` |
| 71 | Witnesses or other informed persons must report flight. A reward requires an actual, verified truthful report. | `flight_report_trigger`, `reward_requires_verification` |
| 72(1)–(2) | After notification, check immediate dispatch, priority rescue if anyone is injured, and measures to restore traffic. Check failure to safeguard a vehicle actually retained for evidence separately. | `response_breach`, `custody_after_retention` |
| 73 | Check the completed record for basic facts, cause, responsibility and service. This evidence alone does not fix civil compensation shares. | `finding_and_service` |
| 74(2) | After traffic authority mediation, suit is available following failure to agree or nonperformance after the mediation document takes effect. Paragraph 1 separately allows direct suit. | `post_mediation_route` |
| 75 | Check delayed rescue or delay for late payment. Excess rescue expenses, lack of compulsory cover and flight independently trigger grounds for an advance. The amount remains open. | `rescue_without_payment`, `fund_advance_ground` |
| 76(1), item 1 | Apply the available compulsory insurance limit for one covered category. Split the remainder between two motor vehicles by assessed fault weights. Two zero weights yield no ratio. | `insurance_partition`, `shares_defined`, `shares_exact`, `one_fen_residual` |
| 77 | The traffic authority handles a reported accident by reference to relevant provisions when a vehicle was travelling off road. Distinguish no report from unknown receipt. This procedure alone does not establish liability. | `off_road_reference` |

Loss and available cover in Article 76 are in fen. With one fen remaining and weights of one each, both numerators are one and the common denominator is two. Each share is exactly half a fen. The proofs check each share and the total, leaving settlement rounding open. This example excludes pedestrian and non-motor vehicle liability and transfers across coverage categories.

The paragraph and item index in `AccidentIssue` also distinguishes appraisal and signature, direct suit, recourse, and the liability branches for pedestrians and non-motor vehicle drivers. These entries identify questions for review. Only the conditions in the table have the proofs listed here. Matching the text does not certify every extracted rule.
