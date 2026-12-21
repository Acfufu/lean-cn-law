## When transfer notice, risk defences and termination fail under the Insurance Law

[Official text in Chinese](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html) · version effective 2015-04-24 · `cn_03_010`

Module and namespace are both `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence`.

Unknown notice by the transferee can leave the transfer defence open. Positive tests alone cannot detect treating that notice as established. The proofs separate the notice duty, breach, defences, premium adjustment and termination for one property policy and risk event. The proofs use the [existing model](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRisk.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L15) | No transfer, cargo cover, or different notice terms defeats the statutory notice duty. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.notice_duty_negated_iff` |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L22) | Either timely notice rules out nonperformance, as does the absence of a duty. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.notice_failure_negated_iff` |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L30) | A defeated notice breach, no material increase or either missing causal link, once established, rules out this defence. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_defence_negated_iff` |
| [Art. 50](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L39) | The bar is ruled out before liability starts or when both policy types are excluded. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.termination_bar_negated_iff` |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L44) | The premium option fails on a negative prerequisite or a verified count over 30 days. An unknown count alone cannot defeat it. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_increase_negated_iff` |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L53) | Termination depends on its own contractual clause and the Article 50 bar as well as the transfer, risk, receipt and day count. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_termination_negated_iff` |
| [Art. 52](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L65) | An inactive policy or no material increase defeats this notice duty. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_notice_negated_iff` |
| [Art. 52](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L70) | The premium test also depends on the premium clause, independently of the termination bar. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_increase_negated_iff` |
| [Art. 52](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L75) | An established Article 50 bar defeats termination even where the contract allows it. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_termination_negated_iff` |
| [Art. 52](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L83) | A negative finding on coverage period, materiality or accident causation, or timely notice, defeats this defence. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_defence_negated_iff` |
| [Art. 50](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L90) | For a voyage policy in force after liability starts, a material increase leaves the premium clause decisive and termination barred. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.voyage_separates_options` |
| [Art. 49](../../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L96) | With both causal links confirmed and the insured silent, unresolved transferee notice leaves the ordinary defence pending. Cargo cover defeats it regardless of special notice terms. | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.cargo_exception_resolves_defence` |

Notice validity, materiality and causation require external findings. Article 49 uses a day count already adjusted for commencement, rollover and cutoff, or none if unresolved. Article 52 has no such clock. Ruling out one defence does not settle indemnity.
