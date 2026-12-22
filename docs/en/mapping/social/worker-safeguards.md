## Worker insurance, refusal of unsafe orders and accident remedies

Module `CnLaw.Semantics.Social.WorkerSafeguards.WorkplaceRights`, namespace `CnLaw.Semantics.WorkerSafeguards.WorkplaceRights`.

The [Work Safety Law of the People’s Republic of China](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml) (`cn_06_016`) is cited by the [amendment promulgated on 2021-06-10 and effective on 2021-09-01](https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/fl_01/202106/t20210616_388646.shtml). Part 2 of the [decision amending fifteen laws, promulgated and effective on 2026-11-06](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html), changed only Article 8(1) of this law. None of the cited provisions changed. On 2026-12-19 the cited passages in the Ministry of Emergency Management text matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/安全生产法`.

| Article | Question and boundary | Proof |
| --- | --- | --- |
| 51(1) | The operator must both participate in work injury insurance and pay the worker’s premiums. Known nonpayment defeats joint compliance even if enrollment is uncertain. | `injury_cover_both` |
| 51(2) | A mandatory liability insurance shortfall requires both designated high-risk status and lack of coverage. If coverage is absent but classification is unknown, the result stays open. | `liability_cover_gap` |
| 52(1) | The employment contract must address labor safety, prevention of occupational hazards and work injury insurance arrangements. Payment cannot cure a missing insurance clause. Complete wording can coexist with nonpayment. | `worker_contract_contents`, `worker_record_and_payment` |
| 54(1) | Workers may refuse either an order that violates rules or one compelling risky work. If one ground is ruled out and the other remains unknown, the right remains unresolved. | `unsafe_order_refusal` |
| 56(1) | A treatment shortfall requires an accident at the operator and failure to take timely measures to treat those concerned. Civil entitlement is immaterial. | `accident_treatment_gap` |
| 56(2) | A worker harmed by the accident may demand compensation under this clause if a civil entitlement remains. Prior insurance payment is no prerequisite. | `residual_accident_claim` |
| 57(1) | The general duty to follow management during work and the specific Article 54 right to refuse can coexist when risky work is compelled. The general duty alone does not establish that this order must be obeyed. | `management_refusal_components`, `on_shift_refusal` |
| 60(2) | A union that discovers a threat to workers’ lives may recommend organized evacuation. The corresponding immediate response duty under this clause arises once it makes that recommendation. The measure to take remains a separate question. | `union_evacuation_stages`, `union_advice_pending` |

Each check concerns the same parties, event and point in time. An inapplicable or uncertain party leaves the result open. Conflicting evidence on a fact is recorded as unknown. Other facts can still settle a conjunction or disjunction. Negative results concern only the condition tested. Risk classification, the nature of an order, timeliness, causation of harm and remaining civil entitlement require external findings.

Coverage is limited to the clauses identified above. It excludes liability waivers or reductions under Article 52(2), criticism, reporting, accusations and retaliation under Article 54, other duties under Article 57 and other union powers under Article 60. It does not decide contract validity, compensation amounts, sanctions or other grounds for intervention.
