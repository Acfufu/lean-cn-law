---

## Can an agent apply at the testator’s domicile for notarization of a will involving real estate? What if evidence is insufficient or the office has accepted the application?

[《中华人民共和国公证法》](https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123068/index.html) · `cn_04_047` · second amendment 2017-09-01 · [effective from 2018-01-01](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=62924)

Module `CnLaw.Semantics.Administrative.Notarization.ApplicationReview`, namespace `CnLaw.Semantics.Administrative.Notarization.ApplicationReview`

| Article | Decision | Proof |
| --- | --- | --- |
| [25.1–2](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L227) | Any general connecting factor suffices. For real estate, the property location remains available. Mandates, declarations, gifts and wills also admit ordinary venues. Unknown property status preserves only a common result. | `location_alignment` |
| [26](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L234) | Check for other personal appearance requirements beyond wills, survival and adoption. A pending additional ground does not bar a personal filing under this test. | `open_exception` |
| [25–26](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L243) | Separate a mandate as the subject of notarization from using an agent. Venue and representation share the same will fact. | `route_characterization` |
| [25–26](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L253) | At the testator’s domicile, the venue passes. The combined result depends on whether the testator delegates the application. | `will_route` |
| [27.1](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L304) | Only insufficiency triggers the power to request further evidence under this paragraph. Insufficiency also defeats full performance. | `supplement_boundary` |
| [27.1](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L318) | Truthful disclosure and genuine, lawful and sufficient evidence are cumulative. | `applicant_characterization` |
| [27.2](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L323) | Check performance only after confirmed acceptance. Distinguish unconfirmed acceptance from confirmed non-acceptance. | `notice_stages` |
| [27.2](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L334) | Each result identifies exactly one acceptance status, even when performance is uncertain. | `acceptance_recovery` |
| [27.2](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L342) | For accepted applications, the detailed checks agree with the earlier combined fields. | `accepted_alignment` |
| [27.2](../../../../CnLaw/Semantics/Administrative/Notarization/ApplicationReview.lean#L357) | Distinguish pending evidence of acceptance from confirmed non-acceptance. After acceptance, missing either notice of legal significance, notice of possible consequences or recording and filing defeats complete performance. | `accepted_omission` |

A testator applies at their domicile away from the property. The venue passes and delegation fails. If the office has actually accepted an application, insufficient evidence can support a request for more while notice duties still apply. Evidence of acceptance comes from the case record. Check territorial practice limits and authorization separately. See the [existing analysis](notarization-issuance.md) for refusal and issuance deadlines. These checks do not decide acceptance or remedies.

The five paragraphs follow the Beijing Municipal Bureau of Justice text and the pinned corpus. The [Ministry of Justice reproduction](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml) omits 的 between 公证 and 事项 in the first sentence of Article 27. The alignment proofs compare results with Practice and NotaryProcedureAndLiability, whose source keys use the effective date.

Reproduce from the repository root

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_047 --articles 25 26 27
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.Notarization.ApplicationReview
```
