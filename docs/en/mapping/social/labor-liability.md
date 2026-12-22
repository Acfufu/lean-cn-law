## Correction orders, damages and joint and several liability in employment contracts

Module `CnLaw.Semantics.Social.LaborLiability.Compensation`, namespace `CnLaw.Semantics.Social.LaborLiability.Compensation`.

[Labor Contract Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) (`cn_06_018`). The [amendment promulgated on 2012-12-28](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=4261) took effect on 2013-07-01. On 2026-12-19 the quotations from these 6 articles on the market regulator’s website matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/劳动合同法`. A search of the national legislature’s website found no amendment or repeal adopted after 2026-08-28.

Fix the parties, contract and event. Treating conflicting evidence as unresolved is a modeling convention.

| Article | Conditions, consequences and comparisons | Theorems |
| --- | --- | --- |
| 81, 86, 89, 90, 91 | Mismatched or unverified parties leave liability open. See the separate Article 94 row for contracting. | `labor_party_unresolved` |
| 81, 89, 90, 91, 94 | Pair each event with harm attributed to it. If the event is denied but resulting harm affirmed, that claim stays open. An independent ground can still suffice. | `labor_incident_evidence` |
| 81 | Either missing mandatory terms or failure to deliver the text requires a correction order by the labor authority. Employer liability requires harm to the worker from a matching defect. If only non-delivery is established and its consequences are unknown, correction is required and damages remain open. | `labor_text_orders`, `labor_text_damage` |
| 86 | Check each party separately. Invalidity confirmed under Article 26, harm thereby caused to the other party and fault of the party under review must coincide. With the first two established, unknown fault leaves liability open and absence of fault defeats this ground. | `labor_invalidity_fault` |
| 89 | After rescission or termination, unlawful failure to issue a written certificate to the worker requires a correction order by the labor authority. Damages also require resulting harm. An asserted unlawful omission with exit denied leaves both open. With exit unknown and omission affirmed, correction stays open but disproved harm defeats damages. | `labor_certificate_exit`, `labor_certificate_before_exit`, `labor_certificate_unverified`, `labor_certificate_omission` |
| 90 | Match unlawful rescission by the worker and breaches of contractual confidentiality or non-compete duties to their respective losses to the employer. If rescission caused no loss, the alleged confidentiality breach is unresolved despite loss attributed to it, and no loss arose from non-compete issues, liability stays open. | `labor_worker_matching_loss`, `labor_worker_no_splicing` |
| 91 | At hiring, the contract with the other employer must have ended by neither route. Joint and several liability of the hiring employer also requires hiring and resulting loss to that other employer. Confirmed termination suffices to rule out continuation despite uncertain rescission. Denied hiring with loss attributed to it leaves liability open. | `labor_prior_contract`, `labor_recruit_joint`, `labor_recruit_exclusion`, `labor_recruit_conflict` |
| 89, 91 | If the same ending is classified as both rescission and termination, both Article 89 outcomes and Article 91 liability remain open. The separate Article 91 test for neither event still fails. | `labor_exit_conflict` |
| 94 | Verify both the awarding organization and the individual operator. Unlawful hiring by the latter under the contract and resulting worker harm trigger joint and several liability without separate hiring by the organization. A mismatched or unverified role leaves the result open. | `labor_contractor_joint` |

The caller establishes legal validity of duties, unlawful conduct, invalidity, fault and causation. The tests address only the specified grounds. They do not determine actual enforcement, amounts, contribution or general immunity. No legislative defect or competing authoritative interpretation is asserted.
