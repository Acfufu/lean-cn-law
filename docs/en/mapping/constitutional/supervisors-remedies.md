## When must an erroneous personnel decision be corrected and compensation paid?

Module `CnLaw.Semantics.Constitutional.Supervisors.Remedies`, namespace `CnLaw.Semantics.Supervisors.Remedies`.

[Supervisors Law of the People's Republic of China, Articles 63–65 and 68](https://jjw.bjmtg.gov.cn/jjw/c101692/202603/496ccfc1032c40b58db32f2b5e358717.shtml) (`cn_02_049`) was adopted on 20 August 2021 and took effect on 1 January 2022. The [official list as of 28 August 2026](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) lists the 2021 enactment. A comparison with the pinned corpus on 26 December 2026 found no subsequent amendment or repeal affecting these provisions.

A supervisor raises no objection to a personnel decision later found erroneous. Article 65 still requires prompt correction. If that decision caused both reputational and economic harm, an apology leaves restoration of reputation, elimination of adverse effects and compensation outstanding. If error remains unresolved, proof of both losses alone cannot establish compensation.

Articles 64 and 65 share two exclusions. A decision outside the three categories or concerning someone else fails both tests. An unknown category alone settles neither. A dispute about an annual appraisal under Article 39 does not automatically establish a personnel decision under Article 64. For Article 65, the model reads both harms as consequences of the erroneous decision in the same sentence. An apology alone is a recognized but incomplete remedy. A truncated extraction ending after removal of adverse effects remains undecoded.

| Provision | Question tested | Theorems |
| --- | --- | --- |
| 63(1) | Did a state organ or its staff infringe the supervisor’s rights? The right to complain is independent of acceptance. | `complaint_iff` |
| 63(2) | Once it accepts a complaint, the organ must investigate and handle it lawfully and promptly notify the complainant of the outcome, even while infringement remains unresolved. An outstanding step alone does not establish lateness. | `handling_gap_iff`, `notice_decides`, `complaint_exclusions` |
| 64 | For an objection to a government sanction, disciplinary sanction or personnel decision affecting the supervisor personally, check the prescribed procedure for reconsideration, review or appeal separately. No sequence or acceptance is inferred. | `route_iff`, `objection_vs_error`, `unclassified`, `decision_exclusions` |
| 65(1), first sentence | Error triggers prompt correction. For each harm, check occurrence and causation by that decision. Both remedies may apply. All three reputational measures are required. | `correction_iff`, `redress_gap_iff`, `apology_pending`, `compensation_iff`, `cumulative_remedies`, `damage_exclusions` |
| 65(1), final sentence | Direct responsibility for retaliation entails accountability independently of the first sentence. | `liability_iff`, `uncertain_attribution`, `liability_excluded` |

Check one covered supervisor and decision at a time. Classification, infringement, error, causation, procedure, timeliness, retaliation and attribution require external findings. An unresolved category uses `none`. A confirmed exclusion has its own value. A gap records an established outstanding step at the time checked. In Article 65 the extracted agency label assigns no jurisdiction. The final personnel field identifies the person held accountable. The extracted scenario of retaliation against a supervisor does not narrow the statutory text. No deadline, amount or form of liability is inferred.

From the repository root run `lake env lean CnLaw/Semantics/Constitutional/Supervisors/Remedies.lean` to check the proofs and examples. Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_049 --articles 63 64 65` to inspect seven records across four paragraphs.
