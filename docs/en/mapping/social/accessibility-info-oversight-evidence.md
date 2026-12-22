## Evidence for accessibility duties, assessment and corrective action

[Statutory text](https://hljca.miit.gov.cn/zwgk/zcwj/flfg/art/2023/art_08620fa0fb4d49db976e2de574f50130.html) (edition effective 2023-09-01, `cn_06_029`)

Module and namespace: `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence`.

The first paragraph of Article 32 links funding and service type to a two-part progress test. The remaining proofs separate technical review, departmental assessment, government reporting and two successive enforcement decisions.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 32](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L15) | Scope is negative exactly when public funding for creation is ruled out or all three service types are excluded. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.scope_excluded_iff` |
| [Art. 32](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L20) | A negative assessment requires confirmed scope and a negative finding on at least one of the two standards. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.progress_failed_iff` |
| [Art. 32](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L29) | If funding remains unknown, the progress assessment is deferred for every service profile. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.progress_awaits_funding` |
| [Art. 51](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L33) | An identified shortfall is necessary and sufficient for a negative result even on an incomplete list. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.floor_failed_iff` |
| [Art. 51](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L37) | With no identified shortfall, an unconfirmed inventory keeps the result open. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.floor_requires_complete_inventory` |
| [Art. 60](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L44) | For a covered local department, failure of any of commissioning, disclosure or public oversight defeats the combined test. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.assessment_failed_iff` |
| [Art. 61](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L50) | Only covered governments receive a negative finding for absence of the disclosure system or regular reports. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.reports_failed_iff` |
| [Art. 66](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L56) | A negative ground requires a confirmed duty and an explicit finding against unlawful failure. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.ground_excluded_iff` |
| [Art. 66](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L62) | A negative basis requires confirmed competence, a confirmed duty and an explicit finding against unlawful failure. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.order_basis_excluded_iff` |
| [Art. 66](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L90) | The criticism stage remains open until the basis for a corrective order is confirmed. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_awaits_basis` |
| [Art. 66](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L98) | A negative criticism finding requires an established order basis, no impossible expiry, and a known failure of a later condition. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_excluded_iff` |
| [Art. 66](../../../../CnLaw/Semantics/Social/AccessibilityOversight/DigitalAccessEvidence.lean#L115) | Once the basis, order and expiry are established, failure to correct determines the full three-way result. | `CnLaw.Semantics.Social.AccessibilityOversight.DigitalAccessEvidence.criticism_tracks_noncorrection` |

Progress is assessed for the relevant stage. A technical test alone cannot establish a violation. Authority, a valid order, expiry and failure to correct require separate evidence. A negative answer concerns only the specified test.
