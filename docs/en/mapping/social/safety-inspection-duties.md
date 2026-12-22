## Safety inspections, withdrawal of approvals and refusal to sign

Module `CnLaw.Semantics.Social.SafetyInspection.FieldDuties`, namespace `CnLaw.Semantics.SafetyInspection.FieldDuties`.

[Work Safety Law of the People’s Republic of China](https://www.mem.gov.cn/fw/flfgbz/fg/202107/t20210716_416558.shtml) (`cn_06_016`). The [amendments adopted on 2021-06-10 took effect on 2021-09-01](https://www.mem.gov.cn/hd/gzly/lyhf/202110/t20211013_399934.shtml). The [decision of 2026-11-06](https://www.hengqin.gov.cn/lab/flfg/fl/content/post_3959294.html) took effect on publication and changed only Article 8(1) of this law, leaving the provisions below intact. On 2026-12-19 the quoted passages on the Ministry of Emergency Management site matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/安全生产法`.

| Provision | Rule and boundary | Proof |
| --- | --- | --- |
| 62(2) | The emergency management department must draw up an annual inspection plan by category and level and inspect accordingly. Even during an off-plan check, finding a hazard triggers prompt handling. | `annual_hazard_independence` |
| 63(1) | If a unit lacks the required approval or successful acceptance inspection and acts without authorization, the approving department must immediately stop the activity upon discovery or receipt of a report. Even with the activity established, a report leaves the duty unresolved if the missing clearance remains unverified. A finding that conflicts with disproof of either factual prerequisite leaves the duty unresolved. | `suppression_notice_routes`, `suppression_report_unverified`, `suppression_conflicting_discovery` |
| 63(1) | For a lawfully approved unit, discovery by the approving department that safety conditions are no longer met requires revocation. Prior approval alone cannot settle that duty when discovery is uncertain. | `approval_loss_trigger` |
| 66(1) | When inspectors lawfully perform their duties, the business must cooperate. Either refusal or obstruction breaches the prohibition. Absence of both does not establish active cooperation. | `lawful_cooperation_test` |
| 67(2) | Inspectors on assignment must present valid enforcement credentials. Possession without presentation fails this test. Presentation alone cannot establish lawful performance under Article 66. | `credential_display_test`, `credentials_alone_insufficient` |
| 68(1) | If the inspected unit’s head refuses to sign, inspectors must record the refusal and report it to the competent safety regulator. Recording alone is insufficient. A missing signature alone does not prove refusal. | `signature_refusal_test` |
| 69(1) | Regulators generally inspect jointly. Where separate inspections are genuinely necessary, the duty to exchange information applies and performance is assessed. If necessity is uncertain, all three results remain open. Separate visits alone do not prove necessity. | `separate_inspections_routes` |
| 66–68 | If lawful performance, an assignment or refusal to sign is disproved or uncertain, the corresponding duty retains that status and breach or performance remains unassessed. | `inspection_conditional_assessment` |
| 62–63, 66–69 | Each rule checks its own parties and relationship. An inapplicable or unverified party leaves all outputs of that rule unresolved. | `inspection_subject_unconfirmed` |

Each call concerns one matter at one stage. Unverified or conflicting evidence is supplied as uncertain. Failure of a condition settles only that test. Applicable clearance and lawfulness are assessed externally. These tests do not decide sanctions, investigation after a report, actual timeliness, confidentiality, ordinary signature procedures or referrals. Article 65 inspection powers are covered [separately](workplace-safety-duties.md).
