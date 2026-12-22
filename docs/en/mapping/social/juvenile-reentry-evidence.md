## Evidence for juvenile assessments, reintegration and protection against discrimination

[Statutory text](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_9e4015c0908a45d1ae98d0bc6bc95899.html) (edition effective 2021-06-01, `cn_06_013`)

Module and namespace: `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence`.

Separate the two investigative permissions, custodial and community duties, release arrangements, equal treatment and sanctions for discrimination.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 51](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L14) | The competent authority may conduct the survey. Unconfirmed authority leaves it open regardless of testing consent. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.survey_scope_exact` |
| [Art. 51](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L19) | For a competent authority, absent need or refusal by either person excludes testing permission. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.testing_negated_iff` |
| [Art. 53](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L24) | Exclude all three custody grounds for the first trigger. The community component tracks its own fact. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.custody_exclusion_and_community` |
| [Art. 53](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L30) | Exclude a gap by disproving all custody grounds or confirming housing, management and education separately. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.custody_gap_negated_iff` |
| [Art. 53](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L37) | All four settings must be excluded unless compulsory education is already complete. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.schooling_negated_iff` |
| [Art. 55](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L44) | For a confirmed relationship, notice and help are checked independently. No relevant issue or confirmed assistance excludes a gap in help. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.support_gaps_negated_iff` |
| [Art. 56](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L51) | For a confirmed release, either substitution ground redirects notice without removing the duty to assist. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.release_routes_negated_iff` |
| [Art. 56](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L61) | After confirming release, rule out both substitution grounds or confirm notice to either eligible locality. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.pickup_gap_negated_iff` |
| [Art. 57](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L68) | For a confirmed actor, exclude both settings or confirm both effective measures and assistance. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.local_support_gap_negated_iff` |
| [Art. 58](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L75) | Exclude both protected groups or every field including other covered matters. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.equality_scope_negated_iff` |
| [Art. 58](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L82) | A denial of discrimination excludes the breach without negating equal rights. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.discrimination_negated_iff` |
| [Art. 63](../../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L91) | Correction tracks the breach alone. A negative disciplinary finding requires a confirmed order and role, then a denied breach or refusal. | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.discipline_negated_and_order_ground` |

Each step concerns the same minor. Authority, guardianship and other protected fields require external evidence. Excluding a gap does not prove every measure was taken. Grounds for an order do not establish that one was made.
