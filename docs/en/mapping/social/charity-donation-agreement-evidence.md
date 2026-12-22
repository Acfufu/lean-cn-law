## Donation claims, refusal and changes of use under the Charity Law

[Official text in Chinese](https://mzt.fj.gov.cn/mgj/flfg/202409/t20240906_6513071.htm) · version effective 2024-09-05 · `cn_06_024`

Module and namespace are both `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence`.

The tests distinguish a duty to sign from a missing signature and a delivery claim from later remedies. Grounds alone rule out a claim only if both the public pledge and qualifying written agreement routes fail. The proofs use the [existing model](../../../../CnLaw/Semantics/Social/Charity/DonationAgreement.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 39](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L15) | Nonacceptance or no request excludes this duty. A signature also rules out the omission. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.signature_conditions` |
| [Art. 40](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L23) | Exclude the setting, the relationship, or both forms of designation. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.designation_conditions` |
| [Art. 41](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L32) | Each timing, impact or reporting pair fails only if both alternatives fail. Public explanation is separately required. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.hardship_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L41) | Rule out the claimant, breach, late nondelivery, or both qualifying routes. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.demand_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L48) | In addition to every bar to delivery, confirmed absence of refusal excludes this remedy. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.refusal_remedy_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L56) | Ineligible subject matter, another debt dispute or impossible service each defeats the payment order route. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.payment_order_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L65) | A public pledge can support delivery while refusal remains open. Another debt dispute still rules out a payment order. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.pending_refusal_with_other_dispute` |
| [Art. 42](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L75) | Either no deviation or no misuse excludes both stages. Absence of refusal independently bars escalation. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.donor_remedy_conditions` |
| [Art. 56](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L84) | Filing concerns the plan and consent concerns the agreement. No corresponding need also defeats the combined finding. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.change_conditions` |
| [Art. 56](../../../../CnLaw/Semantics/Social/Charity/DonationAgreementEvidence.lean#L92) | When both changes are necessary, swapping unverified filing and denied consent swaps the two findings. | `CnLaw.Semantics.Social.Charity.DonationAgreementEvidence.separate_procedures` |

Each assessment concerns one donation. Breach is external, including whether a right to stop performance was exercised. The payment order test retains the original procedural assumptions. Each change-of-use finding requires both the need for a change and the relevant step.
