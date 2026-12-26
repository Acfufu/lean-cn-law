# Can a judge rated basically competent request review or advance a pay step?

A judge who objects to an appraisal result may request review. A rating of basically competent can inform a salary adjustment under Article 42. It falls outside the two annual ratings listed in Article 59(2). Excellent and competent meet that condition. Whether a judge advances depends on the applicable rules.

[Judges Law of the People’s Republic of China and Presidential Order No. 27](https://fgw.sh.gov.cn/cmsres/ba/ba3e00dc12b746e2b976406314cf6e0f/efd8e542836561fe73c3d4b87b57fd82.pdf), pp. 1, 8, 9 and 12. Revised on 23 April 2019 and effective from 1 October 2019. The [official list as of 28 August 2026](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html) identifies the 2019 revision. The pinned text uses `corpus/national/cn_02_026/source.json` at mirror revision `8cfb75cf`.

[Module](../../../../CnLaw/Semantics/Constitutional/JudgeSelection/Appraisal.lean) and namespace `CnLaw.Semantics.Constitutional.JudgeSelection.Appraisal`. The [coverage shard](../../../../data/semantic_coverage/judge-appraisal.json) records each theorem once. The module reuses the ratings and uses of results from [Article 42](judge-selection-recusal.md).

| Provision and record | Test | Theorem |
| --- | --- | --- |
| 38, i_57 | The court establishes a committee to appraise its own judges. Filter the procedural checklist by evidence status. | `checklist_iff` |
| 39(1–2), i_58 and i_59 | Five to nine members inclusive. The court president chairs it. A confirmed wrong chair defeats compliance even with unknown size. | `president_and_size`, `absent_count` |
| 40, i_60 | Comprehensive, objective and fair appraisal combining routine and annual assessments. | `combined_required` |
| 41, i_61 | Check trial performance, ethics, expertise, ability and judicial conduct. Check emphasis on performance separately without assigning weights. | `focus_separate` |
| 43, i_64[0] and [1] | Check writing and personal notification separately. An objection supports review even where written notice is missing. | `review_independent` |
| 59(1), i_88 | Check the periodic increase system separately from individual advancement. | `periodic_and_basic` |
| 59(2), i_89 | Compare each recorded rating with the cited rating. All possible pairs must support the same conclusion. | `salary_distinction`, `candidate_consensus`, `conflicting_record` |

A seven-member committee chaired by the court president meets Article 39. Oral notice to the judge leaves the writing requirement unmet. An objection supports a review request. Matching records of basically competent fail the pay-step rating test. A choice between competent and basically competent remains unresolved. A choice between excellent and competent satisfies the test if each pair agrees internally. Verify identity and year externally. Pass an empty list if the possibilities cannot be exhaustively specified. The model leaves procedural validity, review deadlines, outcomes and pay amounts open.

Run from the repository root with dependencies built. Both Article 43 projections quote the whole paragraph. One checks the duty to notify and the other checks the right to apply and its condition. The tests distinguish a known actor mismatch from an unrecognized statement. Generated verification checks full article coverage separately.

```sh
python3 -B scripts/article_dedup_index.py --lookup cn_02_026
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_02_026 --articles 38 39 40 41 43 59
lake env lean CnLaw/Semantics/Constitutional/JudgeSelection/Appraisal.lean
```
