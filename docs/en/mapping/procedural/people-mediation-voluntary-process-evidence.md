## Barriers to commencement, protected choices and outstanding duties under the People’s Mediation Law

[Official text in Chinese](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201101/t20110101_781290.html) · version effective 2011-01-01 · `cn_09_009`

Module and namespace are both `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence`.

When mediation has ended without advice and failure is unverified, only the termination omission is ruled out. Positive tests alone would permit treating unverified failure as no failure. These results distinguish initiation from permission and keep obstruction separate. The proofs use the [existing model](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcess.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 18](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L14) | Neither organ qualifies, the dispute is unsuitable or the time is no longer before acceptance. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.referral_negated_iff` |
| [Art. 17](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L20) | An application or committee initiative establishes origin. Both must be ruled out to defeat it. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.origin_bounds` |
| [Art. 17](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L27) | An express refusal, neither source, lack of common willingness or unequal footing defeats commencement. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.commencement_negated_iff` |
| [Art. 17](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L35) | A confirmed source coexists with a blocked start exactly when a refusal, lack of willingness or inequality is established. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.origin_without_permission_iff` |
| [Art. 23](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L44) | Denial of any one choice defeats full protection across mediator selection, participation, publicity, expression and settlement. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.rights_negated_iff` |
| [Art. 26](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L52) | Failure ruled out or termination completed excludes outstanding termination. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.pending_end_negated_iff` |
| [Art. 26](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L57) | Failure ruled out or lawful advice given excludes outstanding advice. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.pending_advice_negated_iff` |
| [Art. 3](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L62) | Obstruction retains its own evidence status at every stage, independently of termination or advice. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.access_status_preserved` |
| [Art. 26](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L66) | Only advice is outstanding exactly when failure and termination are confirmed and advice was not given. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.advice_only_outstanding_iff` |
| [Art. 26](../../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L73) | After termination without advice, the advice obligation tracks the evidence of failure while obstruction remains independent. | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.ended_without_advice` |

Article 23 concerns freedom to choose. A choice left unused can still be protected. Refusal or a request to end does not establish failure. Available remedies under Article 26 require separate review.
