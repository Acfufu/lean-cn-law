## Detecting omissions and improper pooling in budget preparation

Module `CnLaw.Semantics.Economic.Budget.Compilation`, namespace `CnLaw.Semantics.Budget.Compilation`.

[Budget Law of the People’s Republic of China](https://jsca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_bd23a5e439e5447fb88b1d8bb98b9118.html) (`cn_05_019`, second amendment effective 2018-12-29). The passages checked on 2026-12-19 match the pinned mirror `lexifina/china-law@8cfb75cf/法律/预算法`. [Liaoning’s audit authority](https://sjt.ln.gov.cn/sjt/sjzc/flfg/2026092410042787974/index.shtml) reproduces this edition. The [2026-11-06 decision amending fifteen laws](https://legalinfo.moj.gov.cn/zhfxfzzx/fzzxyw/202611/t20261108_541570.html) did not amend this law.

| Provision | Test and limits | Proof |
| --- | --- | --- |
| 4(2) | Check every government receipt and expenditure. Both lists must be certified exhaustive and every item included. One known omission suffices even if the other list is uncertain. | `budget_both_sides`, `budget_known_omission` |
| 5(2) | Check completeness and independence for all four budgets. Check how the government fund, state capital operations and social insurance fund budgets each connect to the general public budget. The first check can pass while the state capital link remains uncertain. | `budget_four_books`, `budget_three_links` |
| 8(1) | Include the department’s own budget and every subordinate unit’s budget. With the former included, an empty roster passes if there are demonstrably no units and remains unresolved without that evidence. | `budget_unit_roster`, `budget_empty_roster` |
| 9(2) | Pooling two distinct fund projects without a breakdown fails the separation test. The project may still meet all three other checks by taking account of revenue and actual spending needs and limiting expenditure according to revenue. | `budget_fund_pooling`, `budget_fund_bases` |
| 10(2) | Even a draft prepared on the balance principle with no deficit listed must provide for a transfer to the general public budget. Unverified provision leaves the result open. Confirmed absence fails. Actual payment is separate. | `budget_capital_requirements` |
| 11(2) | Keep entries separate if either pooling level or insurance scheme differs. For pooled entries in one scheme, a different level establishes improper pooling and an unknown level leaves it unresolved. The joint test requires separation where due and budget balance. | `budget_insurance_dimensions`, `budget_insurance_joint`, `budget_same_project_contrast` |

Each test concerns records of known scope in one year. Missing or conflicting evidence leaves the affected fact unresolved. Lack of certification leaves the extent of a list open. Articles 9 and 11 test one pair at a time. Aggregation that preserves the breakdown is allowed by this test. A complete review requires checking all relevant pairs.

See Articles 3 and 35–39 of the [Implementing Regulations](https://app.www.gov.cn/govdata/gov/202008/20/461993/article.html), effective 2020-10-01 under Article 97. Fund budgets can include prior-year balances and social insurance requires actuarial consideration. The revenue constraint, balance and coordination are externally assessed. The model neither subtracts current expenditure from current own-source revenue to decide compliance nor sets a transfer ratio. Proofs cover only the listed conditions.
