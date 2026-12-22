## Gaps in evidence for degree-awarding authority, review and withdrawal

[Statutory text](https://jyt.fujian.gov.cn/jyyw/jyt/202404/t20240427_6440527.htm) (edition effective 2025-01-01, `cn_04_079`)

Module and namespace: `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence`.

Nine common prerequisites feed separate institutional routes. The proofs distinguish an excluded ground from missing evidence for expert review, public objections, autonomous additions and the withdrawal of two distinct qualifications.

| Article | Boundary tested | Lean theorem |
| --- | --- | --- |
| [Art. 12](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L15) | A negative common test requires a known failure in at least one of the nine checks, including other legal conditions. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.prerequisites_excluded_iff` |
| [Art. 13](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L23) | Both university routes require the common tests and undergraduate education. Only the graduate route also tests graduate education. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.university_routes_excluded` |
| [Art. 13](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L30) | For research institutions, missing undergraduate provision defeats only the joint reading. Common or graduate-level failures defeat both. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.research_route_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L35) | A negative bachelor route requires a failed provincial approval or subsequent national filing. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.bachelor_procedure_excluded_iff` |
| [Art. 14](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L40) | Master and doctoral routes use distinct reviewing bodies. Both require expert review and onward submission. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.postgraduate_failures` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L47) | Absence of a timely objection or evidence that a review was organized rules out omission even if either period is unknown. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.omission_excluded_iff` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L53) | With a timely objection, uncertainty about omission tracks uncertainty about whether review was organized. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.contested_review_pending_iff` |
| [Art. 15](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L58) | Both time tests are negative exactly when the decision exceeds 90 days and notice falls short of 10 working days, with both counts known. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.both_periods_failed_iff` |
| [Art. 16](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L65) | For a confirmed awarding unit, permission and omission of a required submission have separate negative conditions. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.autonomous_failures` |
| [Art. 34](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L72) | For the original authority and an approved object, absence of the quality failure or of seriousness excludes this withdrawal ground. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.awarding_withdrawal_excluded_iff` |
| [Art. 34](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L80) | For the national committee and an autonomous unit, both training failure and serious management problems must be excluded. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.autonomy_withdrawal_excluded_iff` |
| [Art. 35](../../../../CnLaw/Semantics/Administrative/Degree/AuthorizationEvidence.lean#L88) | Once ownership is confirmed, absence of both needs or a wrong recipient defeats the petition route. | `CnLaw.Semantics.Administrative.Degree.AuthorizationEvidence.point_petition_excluded_iff` |

These tests concern institutions and degree programs. They preserve both readings for research institutions and concurrent rectification. Counted days and working days are supplied externally. No individual degree or final withdrawal decision is inferred.
