## When appointment procedures, quota management and initial review fail their statutory checks

[Official text in Chinese](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml) · version effective 2019-01-01 · `cn_02_004`

Module and namespace are both `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence`.

Missing records of approval differ from a confirmed failure to report a local chief appointment. The negative tests separate scope from procedural steps. They also separate national and local quota checks and distinguish eligibility from professional review at first appointment. The proofs use the [existing model](../../../../CnLaw/Semantics/Constitutional/Procuratorate/Personnel.lean) directly.

| Article and proof | Test and boundary | Theorem |
| --- | --- | --- |
| [Art. 37](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L14) | Within scope, the chief requires congressional action. Each other post requires a proposal and a standing committee decision. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.national_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L22) | Within local scope, failure at any of four steps from congress to superior approval suffices. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.local_chief_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L29) | The other three local posts use the local proposal and decision independently of the approval record. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.local_nonchief_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L35) | For all four branch posts in scope, a missing statutory step defeats the route once its absence is confirmed. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.branch_negated_iff` |
| [Art. 38](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L41) | After congressional action, unknown superior steps leave an unverified report open. Confirmed non-reporting defeats the chain. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.report_and_approval_gap` |
| [Art. 39](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L48) | Within the proper hierarchy, the ordinary procurator post or confirmed lack of advice excludes this power. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.replacement_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L54) | Apply the scope test separately to consultation and determination nationally and to total control and dynamic management locally. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.quota_negated_iff` |
| [Art. 41](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L63) | Failure of local total control leaves a positive national result intact regardless of dynamic management. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.independent_quota_failures` |
| [Art. 42](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L68) | Either missing qualification defeats eligibility. Only a confirmed first appointment without review fails the second check. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.selection_negated_iff` |
| [Art. 42](../../../../CnLaw/Semantics/Constitutional/Procuratorate/PersonnelEvidence.lean#L74) | With first-appointment status unresolved, no review leaves the check open and completed review satisfies it. Eligibility stays independent. | `CnLaw.Semantics.Constitutional.Procuratorate.PersonnelEvidence.unresolved_first_appointment` |

Each check concerns one post. Jurisdiction, institutional level, sequence, evidence and other statutory qualifications are external. Unconfirmed scope leaves the check unresolved. Article 39 concerns paragraph 2 only. Article 41 gives no quota numbers here. Article 42 covers the first two sentences of paragraph 1. No appointment validity follows.
