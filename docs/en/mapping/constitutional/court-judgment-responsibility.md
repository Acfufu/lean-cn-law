## When an assessor signs, who is responsible for facts and law?

Module `CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility`, namespace `CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility`.

The [Ministry of Justice text of the Organic Law of the People’s Courts of the PRC](https://xzfy.moj.gov.cn/c/2021-01-06/487594.shtml) (`cn_02_003`) records revision and promulgation by Presidential Order No. 11 on 26 October 2018. Article 59 sets 1 January 2019 as the effective date. The [list of laws in force on 28 August 2026](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) identifies the 2018 revision. The four paragraphs match the text pinned by `corpus/national/cn_02_003/source.json`.

Article 30(1) allows people’s assessors to sit on a panel with judges. Suppose a duly constituted panel has one judge and two people’s assessors. The court issued the panel’s judgment after the judge and one assessor signed. The check passes if the other assessor also signed before issuance, remains open if the timing is unknown and fails if that signature was missing at issuance. Article 33(1) names the same responsible judge in all three cases.

| Provision | Scope | Theorems |
| --- | --- | --- |
| 32(1) | Check the sole judge or every panel member for signature before issuance. Also check document origin and issuance by the court. A known failure prevails over missing evidence. | `sole_chain`, `panel_chain`, `signed_rosters_chain`, `panel_complete_iff`, `panel_pending_iff`, `missing_assessor` |
| 32(1), 33(1) | An assessor’s signature can decide the procedural result. Article 33(1) names panel judges or the sole judge for both fact finding and application of law. | `assessor_signature_decisive`, `named_judges_iff` |
| 33(2) | Internal supervision is unconditional. Timely investigation and verification and lawful handling according to the violation both depend on the violation. Both remain open when that fact is unresolved. | `supervision_scope` |
| 34(1) | Assessors participate on a panel subject to legal conditions. Unresolved conditions leave that basis open. Other seats fall outside this route. | `participation_scope` |

The two fully signed rosters illustrate panel and sole adjudication. Both still require evidence of origin and court issuance. Across all four paragraphs an unrecognized statement remains unresolved. A wrong actor for a recognized statement fails the comparison.

The trial format, roster and roles must be known. Panel validity, other assessor duties, judgment validity and remedies are outside scope. An incomplete procedural chain alone does not establish unlawful adjudication. Supply that finding separately. Timeliness, measures and actual compliance require independent review.

From the repository root, run `python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_003 --articles 32 33 34 --file CnLaw/Semantics/Constitutional/CourtOrganization/JudgmentResponsibility.lean` for a preview and `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Constitutional.CourtOrganization.JudgmentResponsibility` for verification. See the [model and test cases](../../../../CnLaw/Semantics/Constitutional/CourtOrganization/JudgmentResponsibility.lean).
