## When can a foreign investment reporting failure trigger a fine?

Module `CnLaw.Semantics.Economic.ForeignInvestment.Reporting`, namespace `CnLaw.Semantics.ForeignInvestment.Reporting`.

The [Foreign Investment Law](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_b8551debdf8a4ddd91a9cb1bdb80dd9e.html) was adopted on 15 March 2019 and took effect on 1 January 2020. The [NPC catalogue](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=21) lists the 2019 enactment as of 12 March 2026. Each query concerns one party, reporting period and item. Missing or conflicting evidence stays unresolved.

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| Art. 34(1–2) | The state establishes the system. Either a foreign investor or a foreign-invested enterprise reports to the commerce authority through the enterprise registration or enterprise credit disclosure system as appropriate to the report. The requirement must apply and its content and scope must be necessary. The existing sharing rule bars demanding obtainable information again. Even an order cannot support a fine solely for this omission. Independent initial registration is assessed separately. | `duty_iff`, `shared_excludes_fine` |
| Art. 37 | A statutory reporting failure grounds a time-limited correction order. Exposure requires a valid order, passage of the externally determined last day on a common day scale and failure to correct on time. A known exclusion controls. Otherwise missing evidence remains unresolved. | `correction_iff`, `exposure_iff`, `excluded_iff`, `pending_iff`, `unresolved_iff` |
| Art. 37 amounts | The existing fine model tests the inclusive RMB 100,000 to 500,000 range in fen. Zero represents proposed omission. | `fine_iff`, `mapped_bounds` |
| Art. 38 | Competent departments investigate and handle reporting violations or other violations of laws or regulations by that party. Credit system inclusion depends on national criteria. Investigation alone cannot establish unresolved criteria. Fine exposure need not precede inclusion. | `credit_iff`, `credit_excluded_iff`, `credit_before_fine` |

Suppose an enterprise omits a required, necessary item unavailable through sharing. A valid commerce order expires on day 40. That day is still timely. On day 41 with no timely cure, RMB 99,999.99 falls below the range, 100,000 and 500,000 fall inside, and 500,000.01 exceeds it. Uncertain availability through sharing leaves exposure unresolved with all other facts unchanged.

Articles 19 and 25 of the [Reporting Measures](https://tfs.mofcom.gov.cn/bmgz/art/2021/art_f4f97e7b27f44e608d8fed3f8b2e2c63.html) distinguish notice to supplement or correct from an order to correct. Each has a 20-working-day provision. Notice alone cannot replace the order. The applicable tiers are RMB 100,000–300,000 and 300,000–500,000. Procedure and deadlines are checked externally. The model tests the statutory outer range only and leaves tier selection, mitigation, exemptions, remedies and actual entry open.

After integration, reproduce the seven-record check below. Article 37 has separate duty and penalty records, with timing and amount checked on the latter.

`python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_055 --articles 34 37 38 --file CnLaw/Semantics/Economic/ForeignInvestment/Reporting.lean`
