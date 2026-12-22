## Evidence for blocked withdrawals, expulsion and year-end settlement in cooperatives

[Official text in Chinese](https://nyncw.sh.gov.cn/fl/20190621/0009-117708.html) · version effective 2018-07-01 · `cn_03_021`

Module and namespace are both `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence`.

The proofs separate defects in a withdrawal application from statutory bars to processing. Expulsion requires grounds, a vote and an opportunity to speak. The end of the financial year governs termination, with separate findings for five settlement items. The proofs use the [existing model](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExit.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 25](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L15) | A special charter controls its full route. Under ordinary rules, an unknown member type fails timing only when both deadlines were missed. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.application_negated_iff` |
| [Art. 25](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L28) | Under a special charter verify its complete route. Otherwise an unresolved category needs both deadlines met as well as proper written delivery. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.application_established_iff` |
| [Art. 51](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L41) | A failed application, qualifying dissolution or court acceptance of a bankruptcy petition each bars processing. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.processing_negated_iff` |
| [Art. 51](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L48) | Unsettled charter applicability leaves processing open without a bar. Qualifying dissolution still blocks it. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.dissolution_before_notice_resolution` |
| [Art. 26](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L58) | A ground and an affirmative vote by either competent assembly still require an opportunity to speak. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.removal_established_iff` |
| [Art. 26](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L67) | No ground, neither assembly approving, or no opportunity to speak defeats this test. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.removal_negated_iff` |
| [Art. 26](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L76) | Termination is excluded before year end or when both withdrawal and expulsion are excluded. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.year_end_conditions` |
| [Art. 27](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L85) | A later contract or either a charter or agreed exception excludes this continuation rule. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.continuation_negated_iff` |
| [Art. 28](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L92) | Each item needs termination and its own account or pre-termination facts. Other items cannot establish it. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.allocation_confirmations` |
| [Art. 28](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L102) | No termination excludes all five items. With termination unresolved each item needs an independent exclusion. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.allocation_negations` |
| [Art. 28](../../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L112) | Given withdrawal, every item is excluded before year end and tracks its own evidence at year end regardless of expulsion. | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.withdrawal_settlement_transition` |

Ordinary cooperatives only. The original model takes calendar deadlines and charter coverage as external facts. Dissolution refers to Article 48 paragraph one. Procedure does not establish actual departure, expulsion or external debt liability.
