## Family support, changes in marital status and the duty to counsel during mediation

[Statutory text](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html) (edition effective 2018-12-29, `cn_06_012`)

Module and namespace: `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence`.

Separate identity, the duty trigger and any failure to perform. An unconfirmed role leaves a scoped question open. A disproved factual condition can decide the question once the role is established.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 17](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L14) | For a confirmed supporter, exclude the relevant land or both methods of cultivation. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.cultivation_negated_iff` |
| [Art. 17](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L20) | If personal cultivation fails, delegation determines performance while entitlement to proceeds remains fixed. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.delegation_changes_only_performance` |
| [Art. 18](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L25) | Deny the separate-residence duty only for a confirmed family member who does not live apart. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.contact_trigger_negated_iff` |
| [Art. 18](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L29) | For a family member, living together or regular contact excludes the lapse under this paragraph. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.contact_lapse_negated_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L34) | Deny refusal only after confirming the supporter and excluding both waiver-based and other refusals. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.refusal_negated_in_scope_iff` |
| [Art. 19](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L42) | Once the supporter is known, no demand or work within capacity excludes this prohibited act. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.excessive_labor_negated_iff` |
| [Art. 21](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L47) | For a confirmed relative, exclude post-marital life as the subject or disprove interference. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.interference_negated_iff` |
| [Art. 21](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L52) | An existing duty with no marital change excludes this change scenario. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.change_application_negated_iff` |
| [Art. 21](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L56) | Both the existing duty and the change must be established before excluding refusal on that ground. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.change_refusal_negated_iff` |
| [Art. 23](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L61) | For a younger sibling, a denial of past support, adulthood, capacity or absence of a supporter suffices. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.sibling_obligation_negated_iff` |
| [Art. 75](../../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L72) | For a covered family dispute, no ongoing mediation or no fault excludes the duty to criticise and educate. | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.education_negated_iff` |

The older person and the relationship under review are fixed. A negative change result does not terminate a support duty. Regular contact, financial capacity and fault require independent findings.
