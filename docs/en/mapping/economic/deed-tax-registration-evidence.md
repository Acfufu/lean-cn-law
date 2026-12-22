## Deed tax checks, refusal of registration and applications for refunds

[Official text in Chinese](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html) · version effective 2021-09-01 · `cn_05_058`

Module and namespace are both `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence`.

A verified record can coexist with uncertain compliance. The proofs also distinguish eligibility for a refund application from the duty to handle one. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 9](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L14) | The date remains unset exactly when both dates are missing or the two dates disagree. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_unique_date` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L19) | With both instants known, simultaneous or later completion fails the timing check. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.late_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L23) | Missing either instant leaves the order undetermined. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.order_open` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L28) | All three evidentiary routes must fail to rule out a check. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_checked_evidence` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L33) | Only confirmed compliance rules out this particular refusal ground. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.refusal_excluded` |
| [Art. 11](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L37) | Checking relevant information fixes the first output without settling compliance. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.checked_without_decision` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L42) | An adverse timing or payment fact, or failure of every listed ground, rules out eligibility. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_application_right` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L48) | Non-filing is an independent reason why this processing duty does not arise. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_processing` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L53) | Confirmed pre-registration termination and payment fix eligibility independently of filing. | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.termination_separates_filing` |

Ordinary transfers only. Inconsistent dates do not determine a unique date. Absence of a refusal ground does not compel registration, and processing does not imply payment.
