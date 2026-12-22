## Missing evidence in produce handling and labelling

[Statutory text](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html) (edition effective 2023-01-01, `cn_05_038`)

Module and namespace: `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence`.

Articles 33, 35, 38, 43 and 44 separate failed checks from incomplete evidence. The equipment result tracks compliance. The mixing result tracks whether prohibited conduct occurred.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 33](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L15) | A confirmed operator fails the check if and only if a listed or additional applicable requirement has failed. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.cold_check_failed_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L23) | Equipment passes precisely when every category is both safe and harmless, even if mixing is unresolved. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_passed_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L30) | A confirmed failure of either property for any category is necessary and sufficient for a failed equipment check. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_failed_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L37) | Prohibited mixing is ruled out exactly when both joint storage and joint transport are ruled out. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.mixing_excluded_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L42) | If no safety or harmlessness check has failed, one unresolved safety check leaves equipment pending while storage with toxic or harmful substances establishes prohibited mixing. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_pending_with_storage` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L54) | Failure requires a covered seller, an established requirement and failure of both applicable routes. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.presale_failed_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L64) | The listed particulars fail the completeness check exactly when at least one is known to be missing. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.particulars_failed_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L70) | An omission is excluded exactly by confirmed non-use or proper naming of the additive. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.additive_omission_excluded_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L75) | A pending origin leaves the particulars unresolved even when failure to name an additive is established. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.origin_pending_additive_missing` |
| [Art. 43](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L92) | The omission is excluded precisely by a negative finding on GM status or by compliant labelling. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.bio_omission_excluded_iff` |
| [Art. 44](../../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L97) | The omission is ruled out precisely when quarantine is unnecessary or both attachments are present. | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.quarantine_omission_excluded_iff` |

The caller verifies which packaging, labelling and quarantine rules apply. A pending result may reflect an out-of-scope actor. The six listed particulars do not exhaust all requirements. No result decides release of the lot, actual contamination or sanctions.
