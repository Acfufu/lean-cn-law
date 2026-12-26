---

## Can a county skip funding evaluations if it elects not to commission an environment assessment?

Module `CnLaw.Semantics.Economic.SMESupport.AssessmentOversight`, namespace `CnLaw.Semantics.Economic.SMESupport.AssessmentOversight`.

[Law of the PRC on Promotion of Small and Medium-sized Enterprises](https://www.stats.gov.cn/gk/tjfg/xgfxfg/202503/t20250306_1958895.html), Articles 58–59, revised 2017-09-01 and effective 2018-01-01 under Article 61. Checked on 2026-12-26 against `cn_05_033` and the [official list as of 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html).

A county that declines to commission an external assessment of the SME development environment must still periodically evaluate how existing special funds are used. If a development fund also exists and only its social evaluation is missing, the combined check fails. If all requirements are met except that timely publication for the special funds remains unverified, the combined result is undetermined.

| Provision | Test | Theorem |
| --- | --- | --- |
| 58(1) | The competent general administration department under the State Council must commission periodic third-party assessment and publish results. Commissioning alone falls short. | `central_complete_iff`, `central_incomplete_iff` |
| 58(2), 59(1) | Local governments at any level may commission based on actual conditions. The funding duty starts at county level inclusive. A lower tier falls outside this clause and an unknown tier remains unresolved. | `local_choice_boundary` |
| 59(1) | Governments at or above county level must periodically organize enterprise and social evaluations and dynamic assessment of fund use, publish results promptly and accept public scrutiny. Check each funding type separately and combine only when both exist. | `fund_complete_iff`, `missing_component`, `both_complete_iff`, `both_incomplete_iff` |
| 59(2), opening | Relevant departments at or above county level supervise both management and use within their remit. Performance stays unassessed until scope is confirmed. | `review_complete_iff`, `review_incomplete_iff` |
| 59(2), enforcement | Investigate and handle withholding, encroachment on funds, diversion, misappropriation, embezzlement and other independently confirmed covered conduct within jurisdiction. Discipline requires a directly responsible supervisor or another directly responsible person. Pending responsibility leaves discipline unresolved even when investigation is required. | `investigate_iff`, `discipline_iff`, `unresolved_direct` |
| 59(2), closing | Criminal liability for covered conduct requires a crime. One department’s lack of jurisdiction does not exclude it. | `criminal_boundary`, `consequences_negated_iff` |

The local input concerns whether commissioning fits actual conditions. It does not record whether the government commissioned an assessment. Even if that input is unresolved, a county remains subject to the funding duty. For applicable duties, a confirmed missing requirement defeats completion even when another is unresolved. With no confirmed omission, incomplete evidence leaves completion unresolved.

Article 59 distinguishes county and higher levels, listed and otherwise covered conduct, and the two directly responsible roles. A confirmed exclusion and a pending finding are separate evidence states for each test. Investigation is ruled out under this clause if the tier is too low, the matter falls outside the department’s remit or the conduct is excluded. Discipline is also ruled out for a person in neither role. The criminal route is excluded if the conduct is outside the clause or no crime is established by a confirmed negative finding.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_033 --articles 58 59` and compile the module to replay its examples. For `consequences.expected`, a county department acting within its remit, confirmed listed conduct, another directly responsible person and no crime trigger investigation and discipline only. A negative result excludes only that route. Timing, remit, classification, direct responsibility and criminal findings are external. No fixed day count, disciplinary measure or sentence is inferred.
