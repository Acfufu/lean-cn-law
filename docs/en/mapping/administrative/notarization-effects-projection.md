---

## Checking the effects of notarization against the statutory text

[Notarization Law of the PRC](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml) · cn_04_047 · amended 2017-09-01 · [effective 2018-01-01](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=63074)

Module `CnLaw.Semantics.Administrative.Notarization.EffectsProjection` · namespace `CnLaw.Semantics.Administrative.Notarization.EffectsProjection`

| Article | Decoded conditions and limits | Theorem |
| --- | --- | --- |
| [36](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L53) | For notarized civil juristic acts, legally significant facts and documents, only sufficient contrary evidence displaces the statutory requirement to rely on the notarization. Unresolved sufficiency leaves the result open. | `rebuttal_alignment` |
| [37.1](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L100) | A creditor may apply to a competent court under the law. The instrument must be notarized, provide for performance and record voluntary submission to compulsory enforcement. Either nonperformance or improper performance suffices for default. | `application_alignment` |
| [37.2](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L158) | A court reviewing an instrument within the preceding paragraph must refuse enforcement upon confirming error. Separately check that the corresponding ruling was issued and served on the creditor, debtor and notarial institution. | `court_alignment` |
| [37.1–2](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L170) | When a notarized instrument provides for performance and improper performance is established, eligibility tracks the recorded undertaking. Within review, the duty tracks confirmed error. Once both parties have been served, completion still requires issuance and service on the institution. | `execution_boundaries` |
| [38](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L212) | Check for missing notarization only where an applicable statute or administrative regulation prescribes ineffectiveness on that ground. Failure of this test does not establish validity. | `referral_alignment` |

The decoder looks up each statutory phrase and assembles the checks in model order. Article 37(2) uses the first two checks for the duty to rule and the last four for completion of service. For all three-valued inputs the four alignment theorems compare computations after decoding the statement field with the [existing models](notarization-effects-review.md). The fixed text uses the amendment date and the earlier models use the effective date. Tests separately check record location, actor, conditions, exceptions, timing and quotation. A field mismatch stops comparison. An unresolved fact remains available for evaluation.

Article 37(1) leaves specific jurisdiction, filing materials and acceptance to separate checks. Under Articles 3 and 5(4) of the [Supreme People's Court provisions on enforcement of notarized debt instruments](https://www.court.gov.cn/zixun/xiangqing/121151.html), refusal to accept or dismissal for a missing enforcement certificate cannot substitute for a ruling refusing enforcement under Article 37(2). Incomplete evidence of service alone cannot establish a violation.
