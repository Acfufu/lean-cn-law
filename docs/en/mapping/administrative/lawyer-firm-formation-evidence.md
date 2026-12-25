## Law firm formation with incomplete evidence about founders or staffing

[Official text in Chinese](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061) · version effective 2026-09-01 · `cn_04_027`

Module and namespace are both `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence`.

The proofs distinguish missing years from a known shortfall and isolate the effects of partnership size, the least experienced founder and the number of practising lawyers. The threshold proofs use the [existing model](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormation.lean). The two time limits use `LawyerLicensingAndFirms.firmApprovalDeadlines`.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 17](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L17) | A missing required qualification or a confirmed relevant suspension defeats the common conditions. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.common_failure` |
| [Art. 17](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L24) | With all other facts satisfied, an unresolved suspension record leaves eligibility unresolved. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.suspension_is_decisive` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L28) | With both counts known, fewer than three partners or under three years is independently disqualifying. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.known_partnership_failure` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L36) | If partner count is missing, a known shortfall in experience still defeats formation. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_count` |
| [Art. 18](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L43) | When experience is missing, rejection requires too few partners or a failed common condition. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_experience` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L50) | An unknown duration alone does not show that the five-year threshold was missed. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.individual_failure` |
| [Art. 19](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L61) | With three partners and satisfied common conditions, both forms remain unresolved without experience data. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_years_both` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L71) | Any of the three known disqualifiers suffices despite missing evidence about the others. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_failure` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L92) | Nineteen lawyers rules out a branch even with unknown firm age or legal form. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.short_staff_dominates` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L96) | Meeting both numerical minima does not settle an unknown legal form. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.unknown_form` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L317) | The model uses three completed years and twenty practising lawyers. Both inclusive bounds agree with the existing test for every input. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_model_bounds` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L327) | Eligibility remains unresolved exactly when the evidence neither establishes all conditions nor rules out any one of them. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_pending_iff` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L335) | Article 21 allows twenty days from acceptance for examination and ten from receipt for the decision. Each missing duration leaves its own stage unresolved. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_referred_deadlines` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L347) | One stage is overdue and the other unresolved exactly when the known duration exceeds its own limit and the other duration is missing. | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_overdue_pending_iff` |

The original model supplies the relevant discipline window, professional experience and other common conditions. These thresholds do not decide approval.

### Application documents, procedure and branch debts

The projections use the text amended on 28 August 2026, effective 1 September. Article 20 lists five groups of documents and adds the partnership agreement for a partnership. Article 22 refers to the procedure in Article 21. This reference alone does not extend the document list to branches.

Article 21 covers filing, examination, forwarding the opinion and all materials, a decision, and either a licence or written reasons. Under Article 22 the proposed branch location determines the provincial justice authority. The applicant is supplied from context. The partnership bears responsibility for debts of its own branch. Identifying the branch, attributing a debt and establishing actual approval require separate evidence.

Article 20 retains printed item numbers and line breaks. Only the quotation comparison joins the lines. The submission duty and the five document groups are checked separately. Subject projections distinguish the applicant, receiving department, provincial decision maker and partnership responsible for branch debts. The permission in Article 22 is checked separately from eligibility.

Using elapsed days calculated under the applicable rules, if examination took 21 days and the time since receipt is unknown, the first stage is overdue and the second remains unresolved. The reverse holds for missing examination time and an 11-day decision. The shared actions distinguish review from approval. The local models retain the authority, statutory trigger and written form.

The projections use the consolidated text dated 28 August. The existing calculations use the effective date as their key. The proofs compare inputs and outputs without equating those keys. Article 22 in the [Beijing Justice Bureau republication](https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123073/index.html) refers to Article 18. The deadline analysis follows the reference to Article 21 in the Ministry of Commerce text linked above. The discrepancy requires legal review. See the [related models](lawyers-and-notarization-profession.md).
