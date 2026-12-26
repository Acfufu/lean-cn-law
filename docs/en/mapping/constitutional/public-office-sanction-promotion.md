---

## Does a warning freeze pay progression? Is a pay cut enough on removal?

The [PRC Law on Government Sanctions for Public Employees](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ab57f6e13fa04bb0be9401980ae52af5.html) (`cn_02_046`) was adopted on 2020-06-20 and took effect on 2020-07-01 under Article 68. The [NPC list of laws in force, item 46](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=6) lists the 2020 enactment. The sole paragraphs of Articles 19–21 matched the pinned text on 2026-12-26.

Module `CnLaw.Semantics.Constitutional.PublicOffice.SanctionPromotion` · Namespace `CnLaw.Semantics.PublicOffice.SanctionPromotion`

A public hospital manager confirmed to fall under Article 20 has completed five calendar months since a warning. Article 20 bars advancement in professional title. Its separate pay-grade restriction omits warnings. With a demerit at the same point both restrictions apply. If the demerit is confirmed but the elapsed months are unknown, the pay-grade restriction remains unresolved. At six full months the warning falls outside the term test. Actual promotion eligibility requires separate review.

| Provision and projection prefix | Advancement barred during the term | Concurrent reductions on removal | Theorems |
|---|---|---|---|
| 19(1) `art19`, civil servants and persons managed by reference to the Civil Servant Law | Office, rank, service rank and level. Additional restriction on wage steps | Reduce the four items as prescribed together with wages and benefits | `wage_step_iff`, `civil_execution` |
| 20(1) `art20`, persons performing public duties in organizations authorized by laws or regulations or lawfully entrusted by state organs to manage public affairs and managers in specified public institutions | Office, post, staff grade and professional title. Additional restriction on pay grade | Reduce at least one of office, post or staff grade together with remuneration | `institution_execution` |
| 21(1) `art21`, state-owned enterprise managers | Office, post grade and professional title. Additional restriction on pay grade | Reduce office or post grade together with remuneration | `enterprise_execution`, `enterprise_shortfall` |
| 19–21 | With membership and decision confirmed but elapsed months unknown, the four listed sanctions leave the pay restriction unresolved. Warnings and expulsion fall outside it. | Pay progression only | `unknown_months_pay` |
| 19–21 | Office is covered up to the exclusive term limit. Missing dates can leave the result open. | Only removal triggers these reductions. | `office_boundary`, `uncertain_term`, `removal_only` |
| 19–21 | Check each item against the applicable personnel category and sanction. | Whether execution falls short depends on both the duty and the evidence of concurrent reductions. | `promotion_status`, `shortfall_status` |

Each prefix takes the suffixes `CareerProjection`, `PayProjection` and `CutsProjection` in textual order. The last two retain the same personnel scope. Only a demerit, major demerit, demotion or removal triggers the additional restriction. Review implementation at removal independently of term expiry. A pay cut alone fails Article 21 if neither personnel item was reduced. If both personnel reductions and their timing remain unverified, the shortfall remains unresolved. Meeting a minimum alternative does not authorize further reductions.

Each article’s `SubjectMapping` links its full subject phrase to a personnel category. Verify individual membership separately. Following [Article 8 for individual sanctions](public-office-sanction-choices.md), count full calendar months from the decision. The strict upper bounds for warning, demerit, major demerit, demotion and removal are 6, 12, 18, 24 and 24 months. Expulsion has no fixed term here. Use `none` for unknown months and preserve unresolved status, decision and implementation facts. Evaluate competing categories or sanctions separately and retain divergent results. Check each applicable Article 19 reduction under the governing rules. The model leaves amounts, combined terms, release under Article 26, restoration under Article 60 and transition under Article 67 open.

With dependencies built, run these commands at the repository root to inspect the text and check the proofs and examples.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_046 --articles 19 20 21
lake env lean CnLaw/Semantics/Constitutional/PublicOffice/SanctionPromotion.lean
```
