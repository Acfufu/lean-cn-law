## Evidence ruling out student aid, activities and graduation under the Higher Education Law

[Official text in Chinese](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html) · version effective 2018-12-29 · `cn_04_035`

Module and namespace are both `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence`.

With all common graduation requirements satisfied, failing grades and unverified credits still leave graduation open. Affirmative criteria alone cannot detect premature rejection. These proofs assume confirmed scope and, for certificates, a known issuer type. The proofs use the [existing model](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRights.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 54](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L14) | No hardship or neither type of aid rules out this basis for a request. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.aid_request_negated_iff` |
| [Art. 55](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L19) | All three grounds for inclusion in the award group must fail. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.award_group_negated_iff` |
| [Art. 55](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L24) | One confirmed omission defeats the combined check for the three state provisions. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.aid_provision_negated_iff` |
| [Art. 55](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L29) | Exactly one unresolved receipt fact leaves one reading unresolved and the other settled. The converse also holds. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.one_unresolved_reading_iff` |
| [Art. 56](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L36) | Either a time outside spare hours or interference with studies defeats eligibility. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.participation_negated_iff` |
| [Art. 57](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L41) | An unlawful activity or a failure to comply with school leadership or management defeats compliance regardless of formation site. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.association_activity_negated_iff` |
| [Art. 58](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L46) | Conduct, time or coursework can each defeat graduation. Grades and credits must fail together to do so. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.graduation_negated_iff` |
| [Art. 58](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L52) | Incomplete coursework determines the outcome even without a completion date or conclusive grade evidence. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.coursework_failure_dominates` |
| [Art. 20](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L57) | Failure of any common plan requirement suffices. Missing authorization defeats a research institute only when the absence is confirmed. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.certificate_plan_negated_iff` |
| [Art. 20](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L63) | A school passes while an institute fails exactly when the plan meets all common requirements and the institute lacks authorization. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.issuer_split_iff` |
| [Art. 22](../../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L75) | Both study routes fail, the standard is unmet, or the institution lacks the relevant degree authority. | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.degree_request_negated_iff` |

Article 55(3) retains both readings of aid receipt. Awards, school procedures and actual degree conferral require separate review. The applicable study period is case-specific.
