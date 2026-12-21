## Evidence for rural collective membership, votes on nonmember rights and retained interests

[Official text in Chinese](https://zcggs.moa.gov.cn/tzgg/202407/t20240702_6458184.htm) · version effective 2025-05-01 · `cn_03_024`

Module and namespace are both `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence`.

A missing or inconsistent vote count differs from a valid count below three quarters and from an unlisted right. The proofs also distinguish confirmation, exit, loss of membership and protection upon marriage. The proofs use the [existing model](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/Membership.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 11](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L15) | Exclude both registration routes, the stable relationship or the livelihood basis. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.resident_negated_iff` |
| [Art. 12](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L21) | Birth stands alone. The general route requires excluding marriage, adoption and policy relocation to return a negative. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.addition_negations` |
| [Art. 15](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L28) | Only a valid tally below three quarters defeats the vote. Missing or invalid counts leave independent bars intact. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.extension_negated_iff` |
| [Art. 15](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L48) | Without a tally, no proposal is confirmed. Otherwise eligible item 7 remains open. Item 8 is excluded even with incomplete qualifications. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.missing_tally_does_not_extend_scope` |
| [Art. 16](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L58) | Lack of a written request or consent defeats permission. Both downstream findings track actual exit. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.exit_and_consequences` |
| [Art. 17](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L64) | Exclude every ground. Either absence of civil service or appointment under the exception defeats that ground. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.loss_negated_iff` |
| [Art. 17](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L74) | The two grounds eligible for retention turn only on other membership and civil service subject to its exception. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.special_loss_conditions` |
| [Art. 17](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L85) | Both grounds excluded or a failure of causation, compliance, consultation or the bounded interest test defeats retention. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.retention_negated_iff` |
| [Art. 18](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L93) | Absence of marriage or confirmed membership elsewhere excludes this shield. Paragraph one remains separate. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.marriage_negated_iff` |
| [Art. 18](../../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L100) | Marriage without membership elsewhere activates the shield while an independent ground can still trigger Article 17. | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.shield_with_independent_loss` |

Article 15 uses the full assembly membership. Stricter requirements are checked separately. The vote covers only Article 13 items 7, 9 and 10. Retention depends on the actual ground for loss, consultation and duration. Independent grounds remain possible.
