## Preparing a draft budget and reviewing it in the people's congress

Module `CnLaw.Semantics.Economic.Budget.DraftReview`, namespace `CnLaw.Semantics.Budget.DraftReview`.

The second amendment to the [Budget Law of the People's Republic of China](https://sjj.beijing.gov.cn/zwxx/zcwj/xflfg/202611/t20261103_4930559.html) (`cn_05_019`) took effect on 2018-12-29. On 2026-12-19 we checked the passages below against the Beijing Municipal Audit Bureau text. They match the pinned mirror `lexifina/china-law@8cfb75cf/法律/预算法`.

A general public budget entry classified to section level on both axes has both classifications but lacks one level of functional detail. A congress may discover this during a complete review of the two questions below. The checks distinguish preparation, submission and review without deciding approval.

| Provision | Test and boundary | Theorem |
| --- | --- | --- |
| 32(2) | A government decision or administrative measure within statutory authority triggers the duties if it increases or decreases either revenue or spending. An unconfirmed actor or authority leaves the trigger unresolved. Separately check proposal before approval and provision in the draft. Simultaneous proposal fails the first test. | `draft_measure_trigger`, `draft_measure_steps` |
| 36(2) | For each government revenue entry of a government, department or unit, a shortfall of 1 fen counts as understatement. Equality, an excess of 1 fen or a required amount of 0 fen rules it out. Confirmed omission means 0 booked, missing evidence leaves the result open. Concealment and the legality of excess entries are outside this test. | `draft_shortfall_exact`, `draft_shortfall_edges`, `draft_shortfall_missing` |
| 32(4), 37(1) | Functional levels are category, section and item. Economic levels are category and section. Expenditure preparation requires both classifications. One confirmed absence defeats the test. One present and one unknown leaves it open. | `draft_both_axes` |
| 38(1) | Check two transfers independently. A general transfer must follow both the State Council's basic standards and its calculation method. A special transfer must be broken down by both region and project. A confirmed failure defeats the corresponding test. | `draft_general_transfer`, `draft_special_transfer` |
| 46(1), sentence 2 | Own-level general public budget expenditure submitted for review requires functional detail to item level. Basic expenditure also requires economic detail to section level. With a functional item but only an economic category, unknown basic status leaves the result open. Non-basic expenditure can meet this sentence while missing a classification. | `draft_detail_sufficient_iff`, `draft_detail_failure_iff`, `draft_axes_vs_depth` |
| 48(1.5) | Separate the congress's review of completeness and compliance with Article 46 from the detail of a sampled entry. Review of both questions can uncover a missing functional classification. | `draft_review_coverage`, `draft_review_finds_omission` |

Use the same year and government level within each check. The caller marks affected facts unknown for an incorrect actor, uncertain attribution or conflicting records. Identity, amounts and event order require external verification. One entry cannot establish compliance of the entire draft. Other Article 48 questions remain outside scope.
