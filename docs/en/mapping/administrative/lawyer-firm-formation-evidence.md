## Law firm formation with incomplete evidence about founders or staffing

[Official text in Chinese](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061) · version effective 2026-09-01 · `cn_04_027`

Module and namespace are both `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence`.

The proofs distinguish missing years from a known shortfall and isolate the effects of partnership size, the least experienced founder and the number of practising lawyers. The proofs use the [existing model](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormation.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 17](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L14) | A missing required qualification or a confirmed relevant suspension defeats the common conditions. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.common_failure` |
| [Art. 17](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L21) | With all other facts satisfied, an unresolved suspension record leaves eligibility unresolved. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.suspension_is_decisive` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L25) | With both counts known, fewer than three partners or under three years is independently disqualifying. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.known_partnership_failure` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L33) | If partner count is missing, a known shortfall in experience still defeats formation. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_count` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L40) | When experience is missing, rejection requires too few partners or a failed common condition. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_experience` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L47) | An unknown duration alone does not show that the five-year threshold was missed. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.individual_failure` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L58) | With three partners and satisfied common conditions, both forms remain unresolved without experience data. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_years_both` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L68) | Any of the three known disqualifiers suffices despite missing evidence about the others. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_failure` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L89) | Nineteen lawyers rules out a branch even with unknown firm age or legal form. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.short_staff_dominates` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L93) | Meeting both numerical minima does not settle an unknown legal form. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.unknown_form` |

The original model supplies the relevant discipline window, professional experience and other common conditions. These thresholds do not decide approval.
