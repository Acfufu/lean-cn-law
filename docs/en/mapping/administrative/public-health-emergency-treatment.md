## Does patient transfer authorize emergency drug use?

Module `CnLaw.Semantics.Administrative.PublicHealthEmergency.Treatment`, namespace `CnLaw.Semantics.PublicHealthEmergency.Treatment`.

[Public Health Emergency Response Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_e8dee9361eaa4d83a63f0c603dbf2df1.html) (`cn_04_081`), [promulgated on 2025-09-12](https://www.moe.gov.cn/jyb_xwfb/s6052/moe_838/202509/t20250915_1413490.html), effective 2025-11-01. Apply Article 2 first. Special infectious disease legislation governs where it makes specific provision for major epidemics. The Emergency Response Law fills gaps in both laws. The checks below concern this Act alone.

A patient is transferred promptly as needed to a capable medical institution with necessary protection en route. Each drug authorization may still be established, negated or unresolved.

| Article | Test | Theorem |
| --- | --- | --- |
| 42, both paragraphs | Distinguish an absent trigger, a pending trigger and a duty with its performance status. One known failure defeats a conjunction. All elements must be confirmed for success. Otherwise it remains unresolved. | `review_cases` |
| 42(1) | Check care, protocol optimization and improved diagnostic and treatment capacity at the medical institution. During care, check attention to the strengths of both Chinese and Western medicine and efforts to improve effectiveness. No individual cure is required. | `care_status`, `combined_status` |
| 42(2) | Local governments at county level or above must establish a coordinated rapid transfer system. Response needs trigger timely transfer to a capable institution. Protection applies during actual transfer even if need remains uncertain. Assess timeliness and necessity case by case. | `transport_status`, `underway` |
| 43(1) | Urgent treatment need permits a physician following the uniform national protocol to use a method unspecified in the drug instructions within the applicable scope and period. No exceptionally major event is required here. | `offLabel_status` |
| 43(2) | An exceptionally major event, a treatment-based proposal by the State Council health authority and review organized by the State Council drug regulator with its consent must precede emergency use within its own scope and period. | `consent_order`, `emergency_status` |
| 43(1)–(2) | Even when transfer and protection meet Article 42(2), varying the protocol period and emergency scope yields all nine pairs of authorization statuses in the model. | `transfer_does_not_decide_medication` |

While the patient is still in transit, timely arrival may remain unresolved even with protection in place. If the national protocol period is uncertain and all other paragraph 1 conditions hold, the physician’s authorization remains unresolved. A proposal without regulatory review or consent cannot establish paragraph 2 authorization.

With consent at 5 on an exact common timeline, use at 6 passes the ordering test. Use at 5 or 4 fails. Leave indistinguishable coarse timestamps unknown. Check each scope and period against its own protocol or decision. Missing or conflicting evidence stays unresolved. Permission creates no duty to administer a drug. Failure under one paragraph does not settle legality under other provisions.

Reproduce the six sentence checks from the repository root with `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_081 --articles 42 43 --file CnLaw/Semantics/Administrative/PublicHealthEmergency/Treatment.lean`.
