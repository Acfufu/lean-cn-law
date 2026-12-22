## Evidence for fishing licences, operating limits and vessel inspections

[Statutory text](https://www.mee.gov.cn/ywgz/fgbz/fl/202609/t20260908_1165306.shtml) (edition effective 2026-05-01, `cn_07_004`)

Module and namespace: `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence`.

Articles 31–36 cover the vessel and gear quota, issuing authority, foreign waters approval, licensing conditions, local quotas, operating terms, navigation zones and prior inspection. The exception for fishing without a vessel affects only vessel documents.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 31](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L15) | The sequence breach is ruled out if no quota is required or the quota was obtained before applying for inspection. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.early_application_excluded_iff` |
| [Art. 32](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L20) | Failure means confirmed absence of a licence, a county licence for designated grounds or high seas, or a provincial licence for high seas. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_insufficient_iff` |
| [Art. 32](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L31) | A central licence suffices for this test. Provincial licences require exclusion of high seas and county licences also require exclusion of designated grounds. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_sufficient_iff` |
| [Art. 32](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L42) | The breach is ruled out when operations in waters under another country's jurisdiction are excluded or the prescribed approval is confirmed. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.foreign_breach_excluded_iff` |
| [Art. 33](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L47) | No vessel or all three vessel documents satisfy the first limb. Gear, method and other requirements must also pass. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_passed_iff` |
| [Art. 33](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L57) | A missing vessel document defeats eligibility only when vessel use is confirmed. Other failures apply independently. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_failed_iff` |
| [Art. 33](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L67) | The local check fails exactly on an eligibility failure or an incompatible quota, including when documents are unresolved. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.local_check_failed_iff` |
| [Art. 33](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L76) | With unknown vessel use, no nationality certificate and other non-document conditions met, eligibility is pending but an incompatible local quota still defeats issuance checks. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.missing_nationality_pending` |
| [Art. 34](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L83) | A failed compliance result is equivalent to a confirmed violation of at least one term, including any additional licence term. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.terms_failed_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L89) | Both sailing and working outside the approved zone must be excluded to rule out this breach. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.outside_zone_excluded_iff` |
| [Art. 36](../../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L94) | Ruling out a sequence breach requires a covered vessel and a passed inspection before launching or operating. | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.inspection_breach_excluded_iff` |

Apply the licence checks only to operations requiring a licence. Exclude the small recreational or manual catches described in Article 32(6). The caller establishes the grounds, waters, other requirements, quotas and inspection facts. No check alone determines jurisdiction, approval or sanctions.
