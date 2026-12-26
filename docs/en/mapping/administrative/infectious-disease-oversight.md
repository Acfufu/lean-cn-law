## Who records a refusal to sign, and which duties apply while a report remains unverified?

Module `CnLaw.Semantics.Administrative.InfectiousDisease.Oversight`, namespace `CnLaw.Semantics.InfectiousDisease.Oversight`.

[PRC Law on Prevention and Treatment of Infectious Diseases, Articles 96–98 and 115](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2026/art_397cd55d710842979494a429d02fa2be.html) (`cn_04_015`). The second revision of 2025-04-30 took effect on 2025-09-01. The six paragraphs published by the State Administration for Market Regulation match `corpus/national/cn_04_015/articles`. The model covers this edition only.

Two officers from a health or disease control department at county level or above show credentials, complete a document and sign after checking it for accuracy. The party refuses to sign. The officers omit the note. An authority receives a report and investigates promptly but handles it late. Verification remains open. The three entries in `gaps` are the missing party signature, missing note and late handling. The first describes the document. The officers omitted the note. Receipt alone does not establish that a superior has discovered a failure. Confidentiality and protection still apply. The reward trigger remains open.

| Provision and record | Test | Theorems |
| --- | --- | --- |
| 96.1 · i_196 | At least two officers on lawful duty. Check credentials and the written record separately. An unknown count stays open. | `visit_review`, `staff_status`, `visit_gaps` |
| 96.2 · i_197 | Check each signature after verification of accuracy. Refusal independently requires a note. A missing signature does not prove refusal, and a note does not supply a signature. | `signature_gaps` |
| 97.1 · i_198 | Both department types must maintain internal oversight and review staff compliance with statutory powers and procedures. | `oversight_review`, `internal_gaps` |
| 97.2 · i_199 | When a superior department discovers delay within a subordinate’s remit or a failure to perform duties, it must order correction or handle the matter directly. Either suffices. A gap requires both responses to be absent. | `intervention_gap`, `superior_choice` |
| 98.1 · i_200 | Both department types and other relevant departments at county level or above must perform lawful duties and accept public scrutiny. | `report_review`, `scrutiny_gaps` |
| 98.2 · i_201[0] | Any organization or individual may report conduct violating the Act to governments at county level or above, their health or disease control departments and relevant authorities. Check subject matter and channel. | `report_right` |
| 98.2 · i_201[1–2] | Receipt requires timely investigation and handling. Verification as true triggers a reward under applicable rules. Changing verification alone can affect only the reward gap. | `receipt_and_reward`, `verification_locality` |
| 98.2 · i_201[3] | Listed authorities must keep reporter information confidential and protect lawful rights and interests. | `safeguard_gaps` |

The snapshot key uses the revision date `2025-04-30`. Application starts on 2025-09-01. The three review theorems cover every listed check in their respective articles. For example, if the authority received a report but verification is pending, the reward trigger remains pending. A finding that the report is untrue rules out that trigger. Timely investigation and handling remain due in both cases.

`review.expected` distinguishes rights, inapplicability, unresolved triggers and three possible performance states after activation. `gaps.expected` lists only established triggers with confirmed omissions. An empty list cannot establish compliance. Check each actor separately. Joint assessment of one department under 97.1 and 98.1 requires membership in both scopes. Competence, subject matter, timeliness, verification and reward rules require external evidence. The reward sentence names no payer. Its projection preserves the extracted actor without deciding who pays, amounts, deadlines, liability, sanctions, validity or separate remedies.

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_015 --articles 96 97 98` for six paragraphs and nine records. Run `lake env lean CnLaw/Semantics/Administrative/InfectiousDisease/Oversight.lean` to check proofs and examples. Exact decoders account for the semicolon in 96.2 and changed word order in the reporting clause of 98.2. Whole-article verification requires a separate NormVerify run.
