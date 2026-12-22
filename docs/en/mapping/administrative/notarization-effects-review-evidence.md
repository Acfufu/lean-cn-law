## Evidence for enforcement, review and direct actions under the Notarization Law

[Official text in Chinese](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml) · version effective 2018-01-01 · `cn_04_047`

Module and namespace are both `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence`.

A duty to refuse enforcement leaves the actual ruling open. Positive examples alone cannot distinguish an unverified ruling from a verified absence. The proofs also separate revocation and announcement from correction alone. The proofs use the [existing model](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReview.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 36](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L14) | An excluded matter, no notarization or sufficient rebuttal defeats statutory reliance. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.reliance_negated_iff` |
| [Art. 37](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L19) | Failure of any document requirement or exclusion of both forms of default defeats this route. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.enforcement_negated_iff` |
| [Art. 37](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L26) | The duty to refuse requires both the relevant review and a confirmed error. A negative finding on either defeats it. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.refusal_duty_bounds` |
| [Art. 37](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L33) | No ruling or confirmed non-service on any of the three recipients defeats complete service. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.service_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L38) | The referral needs no notarization and an applicable statute or administrative regulation. Notarization or exclusion of both sources defeats it. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.form_referral_bounds` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L45) | Both qualifications fail, no error is alleged, or the request goes to the wrong office. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.review_request_negated_iff` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L51) | Either unlawful or inaccurate essential content calls for revocation and announcement. Both must be excluded to defeat this route. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.revocation_bounds` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L58) | A confirmed essential defect or the absence of another correctable error rules out correction alone. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.correction_only_negated_iff` |
| [Art. 40](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L64) | A qualified claimant and a dispute on the merits are necessary. An enforceable instrument with no refusal ruling bars this ordinary route. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.direct_suit_bounds` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L75) | Both remedies remain open exactly when an essential defect is unresolved, neither is confirmed and another error has not been ruled out. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.both_remedies_pending_iff` |
| [Art. 40](../../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L81) | A confirmed error triggers the refusal duty. For an eligible party disputing an enforceable claim, the ordinary exception still depends on the actual ruling. | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.duty_does_not_supply_ruling` |

Article 40 follows the ordinary route in [Articles 2 and 3 of the SPC provisions](https://www.court.gov.cn/fabu/xiangqing/282651.html). Special enforcement remedies, partial defects, jurisdiction and admission require separate review. Failure of the Article 38 referral does not establish validity.
