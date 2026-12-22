## Enterprise income tax carryovers and filing deadlines

[Statutory text](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html) (edition effective 2018-12-29, `cn_05_040`)

Module and namespace: `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence`.

Separate a prohibition on deductions from expiry of the carryover period and exhaustion of the cap. The proofs also distinguish a failed qualification from missing evidence and an unknown filing cycle from a missed deadline.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 9](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L14) | The new allocation vanishes exactly when no new amount is claimed or the cap is exhausted. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.fresh_zero` |
| [Art. 9](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L19) | A positive but partial allocation requires prior claims below the cap and combined claims above it. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.partly_used` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L25) | Eligibility defeats this prohibition. Carryover also requires a subsequent year within three years. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.donation_gate` |
| [Art. 9](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L31) | Ineligibility, the original year or more than three elapsed years rules out this carryover. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.carry_excluded` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L37) | Expiry excludes carryover without establishing that the donation is prohibited. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.expiry_without_prohibition` |
| [Art. 18](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L43) | Exclusion in years six through ten requires ruling out every eligible qualification year. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.extension_excluded` |
| [Art. 18](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L62) | For a 2013 loss only the 2018 qualification can affect a use in years six to ten. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.single_year` |
| [Art. 54](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L68) | Only an observed monthly delay beyond fifteen days fails the monthly deadline. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.monthly_failure` |
| [Art. 54](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L72) | The quarterly route uses only the days following quarter end. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.quarter_failure` |
| [Art. 54](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L76) | Completion in the sixth or a later month fails the ordinary annual deadline. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.annual_failure` |
| [Art. 55](../../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L80) | The status selects sixty days or five months. Neither applies by default if cessation is unresolved. | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.settlement_failure` |

Profit, qualifying donations and unused amounts are supplied under the existing model. The ten-year route covers only the stated preferential policy. The tests check deadlines, leaving payment, extensions and special exceptions outside scope.
