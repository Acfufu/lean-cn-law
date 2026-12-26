## Can a professional with strong practical skills supervise graduate students, and what extra duties apply in doctoral training?

Module and namespace `CnLaw.Semantics.Administrative.Degree.Supervision`.

[Academic Degrees Law](https://qspfw.moe.gov.cn/html/sublaws/20240428/21723.html) (cn_04_079), adopted 2024-04-26, effective 2025-01-01 under Art. 45. Checked 2026-12-26 against the [NPC list, entry 79](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15) and pinned text.

For one graduate student, an appointed professional with good conduct and strong practical ability can satisfy the personal requirements even if academic standing is unresolved. A missing adjustment mechanism still defeats the unit’s full compliance. The assessment concerns ordinary graduate training and takes evaluative facts as inputs. It determines neither appointment entitlement nor degree or remedy outcomes.

Each mapping covers a complete paragraph. The decoder restores the subject, duty marker and final punctuation around the extracted action. A mismatched actor fails comparison. An unrecognized rewrite leaves the comparison unresolved.

| Article and paragraph | Test | Theorems |
| --- | --- | --- |
| [31.1](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L54) | The unit must establish safeguards, manage admissions, training, conferral and other applicable stages, disclose information promptly, accept public scrutiny and ensure quality. | `quality_iff` |
| [32.1](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L119) | The appointee must be a teacher, researcher or professional of good conduct with high academic standing or strong practical ability. Selection, assessment, supervision and dynamic adjustment mechanisms are all required. | `appointment_iff`, `practitioner_route`, `unresolved_role` |
| [32.2](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L182) | Supervisors must set an example, foster character, care for students and guide research and practice, observance of academic ethics and standards, and academic or professional development. | `mentoring_iff` |
| [33.1](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L239) | Doctoral units must focus on advanced innovative talent, strengthen programs, training, management and support, and improve degree quality. In combination with Arts. 31 and 32(1), any confirmed failure of a requirement overrides uncertainty. | `doctoralUnit_iff`, `unit_pending`, `missing_support` |
| [33.2](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L287) | Doctoral supervisors also owe diligent training, strict checks at critical stages, continuous enhanced guidance and quality improvement. With general duties met but a check missed, doctoral, non-doctoral and unknown status yield failure, satisfaction and uncertainty respectively. | `doctoralMentor_iff`, `supervision_cases`, `missed_checkpoint` |
| [33.3](../../../../CnLaw/Semantics/Administrative/Degree/Supervision.lean#L330) | Doctoral students must study and practise diligently. A carefully prepared thesis or practical output must itself meet both academic standards and innovation requirements. Evidence split across two works does not suffice. | `doctoralStudent_iff`, `split_work`, `practical_work` |

To reproduce, inspect the six duties and compile the module with its examples.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_079 --articles 31 32 33
lake env lean CnLaw/Semantics/Administrative/Degree/Supervision.lean
```
