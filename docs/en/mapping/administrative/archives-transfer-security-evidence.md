## When an archives transfer, safety check or complaint finding can be ruled out

[Official text in Chinese](https://www.saac.gov.cn/daj/falv/202006/79ca4f151fde470c996bec0d50601505.shtml) · version effective 2021-01-01 · `cn_04_011`

Module and namespace are both `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence`.

A missing transfer trigger leaves delivery unresolved. The proofs identify the conditions that rule out each finding and separate backup permission from duty and receipt from handling. The proofs use the [existing model](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurity.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 16](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L15) | Delivery fails only for a covered change with both lawful destinations ruled out. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.delivery_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L22) | Within scope, either absence of digitization or verified safekeeping rules out this lapse. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.originals_gap_negated_iff` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L29) | Within scope, both channels absent or a failed security check defeats compliance. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.transport_negated_iff` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L36) | After receipt, failure to test or a failure of any of the four safeguards defeats compliance. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.reception_negated_iff` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L45) | For archives, lack of electronic form or importance rules out this permission. The duty assessment also needs confirmed applicability of the rules. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.backup_negations` |
| [Art. 39](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L54) | If applicability is unconfirmed, excluding important electronic records leaves the duty unresolved. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.backup_scope_without_rule` |
| [Art. 42](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L60) | For confirmed parties, this power is excluded by a missing legal basis or absence of both listed matters. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.inspection_negated_iff` |
| [Art. 44](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L69) | For a covered unit, damage, leakage and other reportable events must all be excluded. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.incident_negated_iff` |
| [Art. 45](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L76) | For confirmed parties, either no finding or an order already issued rules out this omission. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.order_gap_negated_iff` |
| [Art. 46](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L83) | For either receiving authority, nonreceipt or timely lawful handling rules out the gap. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.handling_gap_negated_iff` |
| [Art. 46](../../../../CnLaw/Semantics/Administrative/Archives/TransferSecurityEvidence.lean#L91) | After receipt by either authority, unverified handling establishes the duty and leaves the omission open. | `CnLaw.Semantics.Administrative.Archives.TransferSecurityEvidence.receipt_before_handling` |

The original scope checks remain in force. The backup duty also depends on Article 27 of the electronic archives rules. Incident reporting under Article 44 and handling a complaint under Article 46 are distinct. Ruling out a lapse does not establish performance.
