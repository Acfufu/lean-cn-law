## Can a five-member committee assess a procurator on annual performance alone?

Module `CnLaw.Semantics.Constitutional.ProcuratorDiscipline.Appraisal`, namespace `CnLaw.Semantics.ProcuratorDiscipline.Appraisal`.

The [Supreme People's Procuratorate text of the Procurators Law](https://www.spp.gov.cn/spp/gyssshmhsh/201904/t20190423_440081.shtml) (`cn_02_027`) was revised on 2019-04-23 and took effect on 2019-10-01 under Article 70. Article 39 supplies the setting of a committee assessing procurators of its own procuratorate. The paragraphs below follow `corpus/national/cn_02_027/articles`.

Even with five members and the local chief procurator as chair, an annual assessment confined to performance misses two requirements. It omits the combination with regular assessments and leaves four subjects unexamined. Performance has priority. These provisions prescribe no numerical weight.

| Provision | Test and result | Theorems |
| --- | --- | --- |
| 40(1) and (2) | Count distinct members on the complete roster. Five through nine qualify, including even counts. The local chief procurator must chair. A known wrong chair fails even with unknown size. A qualifying size leaves an unknown chair unresolved. | `committee_iff`, `committee_rejected_iff`, `chair_pending`, `unknown_size` |
| 41 | Check comprehensiveness, objectivity, fairness and the combination of regular and annual assessment. Two sets of records alone do not prove integration. Confirmed failure to combine them defeats the joint test. | `process_iff`, `no_combination` |
| 42, sentences 1 and 2 | Check performance, ethics, professional expertise, work ability and work style, plus emphasis on performance. Other subjects are possible. `outstanding.expected` lists unconfirmed requirements. A gap is unresolved until checking is exhaustive, when an omission fails the test. | `content_iff`, `evidence_gap` |
| 40–42 with 44 | Even if all checks pass, a verified procurator who objects to an existing result may request review. Written notice is checked separately. | `appraisal_iff`, `appraisal_rejected_iff`, `objection_even_if_complete` |

The joint test fails if the roster or chair is confirmed noncompliant, any Article 41 requirement is confirmed unmet, or exhaustive checks show an omission under Article 42. Otherwise it remains unresolved until every requirement is confirmed. For example, take five members, the correct chair and all four Article 41 checks satisfied. If the file shows only performance and its priority, the result is unresolved while checks continue and negative if the list is complete.

Verify identity, consistency and evaluative findings externally for one assessment. Leave conflicting facts unresolved. Record only confirmed items. The list cannot separately represent an adverse finding from a partial inquiry. Duplicates cannot fill gaps. The model decides neither grade, validity nor review outcome. See the existing [results and review model](procurator-discipline.md) for Articles 43 and 44.

From the repository root, check paragraph coverage and then run the proofs and examples.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_027 --articles 40 41 42 --file CnLaw/Semantics/Constitutional/ProcuratorDiscipline/Appraisal.lean
lake env lean CnLaw/Semantics/Constitutional/ProcuratorDiscipline/Appraisal.lean
```
