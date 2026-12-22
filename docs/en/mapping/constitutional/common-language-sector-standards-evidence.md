## Negative and unresolved findings on language use across sectors

[Statutory text](https://edu.sh.gov.cn/yywz_zcfg_flfg/20260320/109b01d724c64609af1dcae8c8510a68.html) (edition effective 2026-01-01, `cn_02_036`)

Module and namespace: `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence`.

An absent approval record may reflect incomplete evidence. These proofs distinguish a confirmed exception, an excluded trigger and an unresolved finding across public administration, education, publishing, broadcasting, signs, digital media and professional training.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 10](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L15) | Only an established state organ, official use and a special legal provision displace the default in this test. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.default_displaced_iff` |
| [Art. 11](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L20) | The teaching test is negative if both institution types are excluded or instruction is ruled out, independently of textbooks. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.instruction_excluded_iff` |
| [Art. 11](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L26) | The textbook test checks actual use of the material separately from the instructional setting. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.textbook_excluded_iff` |
| [Art. 12](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L32) | The annotation trigger fails if the publication is not in Chinese or foreign language or script is unnecessary. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.annotation_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L36) | Excluding both station types or the need for foreign-language broadcasting rules out the approval trigger. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.approval_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L42) | A missing-approval finding is negative if the requirement is excluded or approval is confirmed. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.missing_approval_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L48) | With the requirement established, an unresolved approval is exactly an unresolved finding of absence. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.missing_approval_pending_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L55) | The joint-use rule is excluded when no covered display type applies or any required use condition fails. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.joint_display_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L64) | Once the rule applies, absence or lack of primacy defeats compliance unless the two findings contradict each other. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.display_failed_iff` |
| [Art. 17](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L72) | Excluding products is necessary. Either all platform categories or both public connections must also be excluded. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.digital_scope_excluded_iff` |
| [Art. 21](../../../../CnLaw/Semantics/Constitutional/CommonLanguage/SectorStandardsEvidence.lean#L80) | Training is excluded when all five roles are ruled out or the relevant grade is met, regardless of the working language. | `CnLaw.Semantics.Constitutional.CommonLanguage.SectorStandardsEvidence.training_excluded_iff` |

Each negative answer refers to a particular combination of facts. It cannot establish overall compliance. The model defers contradictory evidence on whether standard Chinese characters both appear and predominate.
