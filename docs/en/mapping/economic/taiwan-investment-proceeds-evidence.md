## Exclusions for disposition, investment and remittance by Taiwan compatriots

[Official text in Chinese](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_cc91604ef2b44c45a63e8d79d241046f.html) · version effective 2020-01-01 · `cn_05_018`

Module and namespace are both `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence`.

A transfer can be ruled out while succession remains open. The same distinction matters for the two remittance destinations. Positive cases alone would miss treating an unresolved residual category as excluded or extending a restriction from one destination to the other. The proofs use the [existing model](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/Proceeds.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 5](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L15) | Excluding all four categories defeats both paths. Otherwise only a known failure of the respective legal condition excludes each path. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.disposition_negated_iff` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L22) | After the three named categories fail, failed transfer conditions and satisfied succession conditions leave only succession dependent on the residual assessment. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.residual_controls_succession` |
| [Art. 5](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L27) | A covered asset, satisfied transfer conditions and failed succession conditions exactly characterise a positive transfer and negative succession pair. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.transfer_only_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L40) | All four named forms and the residual must fail to exclude the form. Only a disproved return on investment excludes the second paragraph’s source route. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.investment_negated_iff` |
| [Art. 6](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L46) | With the residual open, the form remains pending exactly when no named form is established, regardless of the return status. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.pending_form_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L52) | Each destination is excluded by failure of its own conditions or failure of every funds category, including the lawful acquisition test for returns. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.remittance_negated_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L58) | Both destinations fail exactly when all funds categories fail or both destination requirements fail. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.remittance_both_excluded_iff` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L65) | Established other lawful income leaves each destination dependent solely on its own requirements, irrespective of return and liquidation evidence. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.other_income_settles_funds` |
| [Art. 10](../../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L70) | For returns with no other category, open acquisition evidence leaves a qualifying reinvestment source, a pending Taiwan route unless independently excluded, and a failed overseas route if its own conditions fail. | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.pending_acquisition_separates_routes` |

Investor status is assumed. Classifications for one asset may overlap. Other lawful interests, additional investment forms, lawful acquisition, liquidation proceeds and destination requirements are assessed externally. These results concern coverage under the cited provisions.
