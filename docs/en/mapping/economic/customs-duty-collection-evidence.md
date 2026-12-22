## Origin findings, interim tariff rates and refund deadlines

[Statutory text](https://www.mof.gov.cn/jrttts/202404/t20240429_3933790.htm) (edition effective 2024-12-01, `cn_05_066`)

Module and namespace: `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence`.

The proofs separate an affirmative finding of unclear origin from an unresolved inquiry. They distinguish an unverified interim rate from an absent one and test the separate clocks for a refund.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 11](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L14) | A special rule controls. Without it a failed candidate requires both failure of the wholly obtained route and failure of the multi-origin route. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.origin_failure` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L23) | All three grounds must fail to exclude this rate. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.mfn_excluded` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L28) | Either a failed scope test or a failed compliance test defeats the corresponding route independently. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.agreement_failures` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L33) | An affirmative finding of unclear origin or a known origin outside the first three paragraphs is necessary and sufficient. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.ordinary_available` |
| [Art. 12](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L38) | Only a known origin within the covered territories rules out ordinary eligibility. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.ordinary_excluded` |
| [Art. 13](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L42) | With unverified interim data only the ordinary route returns a rate. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.interim_unknown` |
| [Art. 13](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L52) | A reduction requires a lower interim rate or, if absent, a lower most-favoured-nation rate. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.treaty_reduction` |
| [Art. 13](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L59) | When the interim rate is higher it replaces the MFN and export rates but leaves preferential and treaty rates unchanged. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.higher_interim` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L66) | Failure of written form or more than three years since payment excludes this application. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.filing_failure` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L72) | Either confirmed delay beyond thirty days from acceptance suffices even when the other date is missing. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.agency_failure` |
| [Art. 51](../../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L81) | Only an established excess beyond three months from receipt defeats this handling deadline. | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.handling_failure` |

Rates have a common positive denominator and zero is a valid rate. The refund model presupposes an eligible taxpayer and overpayment. The inputs count legal periods from the stated triggers, without computing any amount due.
