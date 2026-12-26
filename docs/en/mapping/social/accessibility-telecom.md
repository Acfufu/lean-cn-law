## When can human assistance suffice and when can a telecom provider be fined?

Module `CnLaw.Semantics.Social.AccessibilityOversight.TelecomService`, namespace `CnLaw.Semantics.Social.AccessibilityOversight.TelecomService`.

The [PRC Law on Building a Barrier-Free Environment](https://gxca.miit.gov.cn/zwgk/zcwj/flfg/art/2024/art_340a68cb6a8e45ae81c121630dd37346.html) (cn_06_029) was adopted on 2023-06-28 and took effect on 2023-09-01 under Article 72. The [Ministry of Commerce database](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=97038) lists it as in force. Each article below has one paragraph.

An older customer uses a basic telecommunications service. Voice and large-print information falls short, but adequate human assistance satisfies the duty under Article 34. If neither route was provided, the telecommunications authority has grounds to order correction within a time limit. Assume no other violation. Once that order has been issued and its deadline has passed without timely correction, a proposed fine of RMB 10,000 falls within Article 67. If the evidence of human assistance is unresolved, the basis for this amount remains unresolved too.

| Article | Test and limits | Theorems |
| --- | --- | --- |
| 34.1 | A telecom operator providing basic services owes the duty to a person with a disability or an older person. Falling outside both groups does not rule out access under Article 2. | `duty_scope`, `duty_excluded` |
| 34.1 | Assess the necessary voice and large-print information together on the facts. Either adequate route defeats this allegation. A breach requires an applicable duty and failure of both routes. | `breach_iff`, `breach_excluded` |
| 67.1, first clause | Check the telecommunications authority’s competence. An independent failure to lawfully provide accessible information services by the same operator in the same matter may also support an order. No fine follows without an actual order. | `order_iff`, `order_excluded`, `independent_ground` |
| 67.1, second clause | The order must have issued and the deadline must have passed without timely correction. Timely correction defeats the fine even if passage of the deadline remains uncertain. | `fine_iff`, `fine_excluded`, `deadline_cases`, `both_measures` |
| 67.1 with 34.1 | RMB 10,000 to 100,000 inclusive, checked in fen. One fen outside fails. An unresolved basis stays unresolved inside the range. Human assistance can change the outcome. | `admissible_iff`, `amount_pending`, `cent_edges`, `human_alternative` |

The link between the articles assumes that the established failure under Article 34 amounts to unlawful non-provision under Article 67 in the case under review. If that legal assessment is disputed, the example cannot settle it. Supply timing and correction evidence for the same matter. No uniform period is assumed. The model leaves date computation, the effect of late correction, selection of an amount and concurrent application of Article 66 open. From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_06_029 --articles 34 67` to compare pinned text and `lake env lean CnLaw/Semantics/Social/AccessibilityOversight/TelecomService.lean` to check the proofs.
