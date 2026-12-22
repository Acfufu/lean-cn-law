## Can a care payment reduce the minimum wage supplement for disability grades I–IV?

Module `CnLaw.Semantics.Social.WorkInjury.SevereBenefits`, namespace `CnLaw.Semantics.WorkInjury.SevereBenefits`.

The [Work Injury Insurance Regulations](https://xzfg.moj.gov.cn/front/law/detail?LawID=610), amended by State Council Order 586 effective 1 January 2011, govern this calculation under Articles 34, 35(1)(1)–(2) and 64(2). It covers insured workers assessed at grades I–IV for work-related disability who retain their employment relationship, leave their posts and remain entitled to the allowance. The work injury insurance fund pays all three benefits.

| Grade | One-time grant in months of personal wage | Monthly allowance as a share of personal wage |
| --- | ---: | ---: |
| I | 27 | 90% |
| II | 25 | 85% |
| III | 23 | 80% |
| IV | 21 | 75% |

`level_coverage` proves that the table covers every input grade and checks each grade against its statutory label.

For both benefits, `wage_bands` takes the average monthly contribution wage over the 12 months before the accident or occupational disease and applies a floor of 60% and a ceiling of 300% of the pooling area's average employee wage. In `monthly_floor` the fund covers any shortfall between the monthly allowance alone and the local minimum wage.

After grading, the work capacity appraisal committee must also confirm the need for care. Complete, substantial and partial dependence yield monthly payments of 50%, 40% and 30% of the **previous year's** average monthly employee wage in the pooling area. Missing or negative confirmation, missing dependency level or a missing or zero prior wage leaves the care amount unavailable. The other amounts remain calculable (`care_unavailable_iff`, `independent_bases`).

In `separate_accounts`, a grade IV worker has a contribution wage of CNY 2,999.99 and an area average of CNY 5,000. The adjusted wage of CNY 3,000 yields a grant of CNY 63,000 and a monthly allowance of CNY 2,250. A separate care payment of 30% of CNY 6,000 from the prior year's figures yields CNY 1,800. Counting it toward a minimum wage of CNY 2,400 would wrongly eliminate the CNY 150 supplement (`care_cannot_offset`).

Wages are in fen and outputs in units of 1/500 fen. `one_fen_boundary` checks one fen either side of CNY 3,200. Rounding, payment start dates, employer care during paid suspension and retirement benefits are outside scope. The figures use the standards in Articles 34 and 35 and exclude subsequent adjustments to the disability allowance and care payment under Article 40.
