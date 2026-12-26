## Can a health check excuse another entrance test? Does missing notice end the care inquiry?

Module `CnLaw.Semantics.Administrative.Preschool.EqualAccess`, namespace `CnLaw.Semantics.Administrative.Preschool.EqualAccess`. [Source](../../../../CnLaw/Semantics/Administrative/Preschool/EqualAccess.lean)

[Preschool Education Law of the PRC](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html) (`cn_04_080`), adopted on 2024-11-08 and effective from 2025-06-01 under Article 85. On 2026-12-26 the seven records for Articles 13–15 were compared with the official text and pinned edition `8cfb75cf`. No later amendment was found. This model addresses that edition only.

| Article | Test | Theorem |
| --- | --- | --- |
| 13 | Both paragraphs. Retrieve each express right and safeguard by evidence status. Life, health, respect, protection and care, and equal access remain distinct from best interests, special protection and priority. The list of rights stays open. | `review_iff` |
| 14 | For each child check developmental characteristics and interests, dignity, listening, understanding, equal treatment, encouragement and guidance in family, social and cultural participation, and promotion of overall development. All must hold. One confirmed failure suffices for a negative finding. Otherwise missing evidence stays pending. | `implementation_iff` |
| 14 | Equal access under Article 13 cannot cure a failure to respect dignity. | `equality_insufficient` |
| 15 | Paragraph 1. A local government measure promoting convenient nearby access for an eligible child matches if either the workplace or residence of a parent or other guardian qualifies. A confirmed absence of the measure or a confirmed mismatch at both locations rules out a match. Other cases remain pending. | `local_link_iff` |
| 15 | Paragraph 2. From age three inclusive until primary entry, any unnecessary health test or other entrance test triggers the ban. A necessary health check exempts only itself. In scope, an unclassified item leaves the result pending if no prohibited test is known. Other cases are negative. | `screening_result` |
| 15 | Paragraph 3. List prompt notice and special care separately by gap status. Special needs may arise for reasons beyond the two examples. | `independent_duties` |
| 15 | A notice gap requires special needs and failure by a parent or other guardian to notify promptly. No needs or timely notice rules it out. Other cases remain pending. | `notice_gap` |
| 15 | A care gap requires special needs and missing special care. No needs or care provided rules it out. Other cases remain pending. Late or missing notice does not cancel this check. | `care_gap` |
| 15 | Listening, understanding and equal treatment under Article 14 may all be confirmed while a care gap remains. | `equal_treatment_with_care_gap` |

### Reproduction and limits

For a three-year-old before primary school, a necessary check and an unknown item leave screening pending. Adding another confirmed entrance test triggers the ban. Age seven alone does not end coverage. Primary entry does. With confirmed needs and no notice, unknown care leaves the care gap pending. Adequate care leaves only the notice gap. With confirmed needs, unknown notice and missing care, only care appears among confirmed gaps. Run the examples at the end of the file with the following commands.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_080 --articles 13 14 15
lake env lean CnLaw/Semantics/Administrative/Preschool/EqualAccess.lean
```

Assume domestic preschool education and verified age and primary entry under Article 2(2). Use one child's full screening list at one kindergarten. Encode missing items or uncertain necessity as `none`. An empty list means confirmed absence. Missing or conflicting evidence stays unresolved per item. Article 13 classifies evidence without extinguishing rights. Article 14 reuses `AdmissionSupport.childVoice` and Article 15 reuses `Kindergarten.prohibited`. Eligibility, necessity, promptness, needs and adequacy of care require external findings. No distance, guaranteed seat or notice period is inferred.

Article 15(2) maps the extracted child reference to the pronoun in the text and checks the admission condition and health exception separately. Both records in paragraph 3 share the needs condition. Only notice carries a timing field. Article 13(2) and Article 14 retain the corpus purpose classification and mandatory wording. For entrance tests see also Article 79(1)(1) in the existing `Operation` projection. Sanctions, fault and Article 17 disability admission disputes remain separate.
