## Which heritage activities are duties and which receive state encouragement?

[PRC Intangible Cultural Heritage Law](https://whly.hebei.gov.cn/c/2024-04-08/576803.html), Articles 32–35, adopted 2011-02-25, effective 2011-06-01 under Article 45 (`cn_04_056`).

Module `CnLaw.Semantics.Administrative.IntangibleHeritage.Dissemination`, namespace `CnLaw.Semantics.IntangibleHeritage.Dissemination`.

| Article | Question checked | Theorems |
| --- | --- | --- |
| 32 | People’s governments at or above the county level must account for local circumstances and take effective measures to organize cultural and other relevant departments to publicize and display representative projects. Display alone cannot cure a verified omission of the other departments. | `county_display`, `organization_boundary` |
| 33 | The state encourages heritage-related scientific and technological research, research on protection and preservation methods, heritage documentation, and compilation, publication and similar work on representative projects. An institute may independently owe research duties under Article 35. | `encouragement_only`, `research_roles`, `point_partition` |
| 34(1) | Schools must provide relevant intangible cultural heritage education in accordance with the rules of the State Council’s education authority. | `review_by_item`, `education_boundary` |
| 34(2) | News media must publicize representative projects and spread knowledge of intangible cultural heritage. Check each duty separately. School status alone cannot establish media status. | `media_boundary`, `dual_role`, `evidence_controls` |
| 35 | Check each institution’s remit separately for heritage compilation, research, academic exchange, and publicity and display of representative projects. | `covered_iff`, `funding_boundary`, `research_gap`, `separate_business`, `missing_iff` |

`review_by_item` checks scope and outcome for all 22 items in Articles 32–35. For Article 32, either a confirmed non-government entity or a level below county excludes the duty. Otherwise, unresolved government status or level requires a scope check. For Article 35, either confirmed exclusion of all institutional categories or a task outside the remit excludes the duty. If neither condition rules it out and either remains unresolved, check scope first.

For Article 34(1), even confirmed media status leaves school status to be checked separately. Suppose the record confirms education was provided but the rules were not followed, without contrary evidence. For a confirmed school, the education item is fulfilled and compliance with the rules is missing. If school status is unresolved, both items require a scope check. If ruled out, both fall outside this paragraph.

For Article 34(2), consider a school with uncontested evidence that it performed neither task. If it qualifies as news media, both tasks are missing. If media status is unresolved, both require a scope check. If that status is ruled out, both fall outside this paragraph. For a school that also qualifies as news media, publicizing a project alone does not fulfill the duty to spread heritage knowledge.

`covered` independently includes public cultural institutions such as libraries, cultural centers, museums and science centers, heritage research institutes and heritage protection bodies. The model reads the public funding qualification as applying to both performing groups and venue operators. This reading awaits review. A subsidy alone leaves founding funds unresolved. Preserve uncertainty about classification, funding, modifier scope or open categories unless an independent route establishes coverage.

`review` checks one entity, period and item at a time. Each checklist item occurs exactly once across the five paragraphs. Article 33 supplies the encouragement label. Use the open category only after confirming that the activity qualifies. For duties, distinguish exclusion from unresolved scope. For example, a missing Article 35 work item requires confirmed coverage, a task within the institution’s remit and an explicit record of nonperformance without contrary evidence. Positive evidence alone establishes performance. Conflicting or absent evidence requires review. One event can support several findings. Effectiveness, education rules and business scope require external assessment. No fault or penalty follows automatically.
