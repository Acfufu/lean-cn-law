## When is advance assessment required, and can two retention periods be added together?

Module `CnLaw.Semantics.Economic.PersonalInformation.ImpactAssessment`, namespace `CnLaw.Semantics.PersonalInformation.ImpactAssessment`.

[Personal Information Protection Law of the People's Republic of China, Articles 55 and 56](https://www.cac.gov.cn/2021-08/20/c_1631050028355286.htm), [adopted on 20 August 2021 and effective from 1 November 2021](https://wb.flk.npc.gov.cn/flfg/PDF/f67af9f12e1b4c83a998cf5a876ce0e4.pdf). Establish applicability and handler status first. Check one processing activity that has taken place.

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| 55 lead and items 1–5 | Any ground suffices. They cover sensitive information, automated decisions using personal information, entrusting processing or providing data to another handler or public disclosure, overseas provision, and other activities with a major impact on individual rights and interests. Only the last ground requires that external impact finding. The joint check returns none when all grounds are ruled out. An unresolved ground keeps the trigger open unless another is established. | `required_iff`, `excluded_iff`, `audit_cases` |
| 55 item 3 and 56(1) items 1–3 | Public disclosure alone requires prior assessment and a processing record. Check whether the assessment addressed lawfulness, propriety and necessity of purposes, methods and related matters, impact on rights and security risks, and lawfulness, effectiveness and proportionality of safeguards to risk. Findings may be adverse. A confirmed omission prevails over other unknowns once triggered. | `disclosure_gap`, `complete_iff`, `missing_iff` |
| 56(2) | Count completed continuous years separately. When providing information to another handler, keeping the report for nine years cannot cure destroying the record after two. Two years still running or an unknown duration remains pending. Three years meets the minimum. If both periods have ended and total exactly three completed years, at least one falls short. | `retention_term`, `anniversary`, `early_loss`, `pooled_three` |

Starting points, continuity and underlying facts require external evidence. A pending result leaves the question open. No permission to destroy after three years, authority to transfer abroad or penalty follows. Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_064 --articles 55 56` from the repository root to inspect pinned text and records. See the contrasting `audit` examples at the end of the module.

The compatibility proof in `CnLaw/Examples/PersonalInformationAssessmentAgreement.lean` compares the same settled facts and final durations with the existing handling chain. It does not extend that comparison to pending evidence.
