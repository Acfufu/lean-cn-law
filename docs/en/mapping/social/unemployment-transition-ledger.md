## When deemed service changes the ceiling and when a balance error disappears

Module `CnLaw.Semantics.Social.UnemploymentInsurance.TransitionLedger`, namespace `CnLaw.Semantics.UnemploymentTransition`

[Social Insurance Law](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_e81d115419b4463ebb59ec46467fb136.html), Articles 46 and 50 (amended 2018-12-29, `cn_06_020`), [Unemployment Insurance Regulation](https://xzfg.moj.gov.cn/front/law/detail?LawID=517), Articles 16 and 17 (Order 258, effective 1999-01-22), [Benefit Claim and Payment Measures](https://rsj.liaoyuan.gov.cn/xxgk/zcwj/202605/t20260521_737509.html), Articles 14 and 15 (third revision 2024-06-14), and [Implementing Provisions](https://www.mct.gov.cn/preview/whhlyqyzcxxfw/zhgl/202105/t20210513_924442.html), Article 14 (Order 13, effective 2011-07-01).

For the initial claim, combine service recognized under national rules before individual contributions began with contributions after promulgation of the Regulation. The agency resolves overlaps and partial months. Omitting service changes the ceiling exactly when it crosses a threshold of 12, 60 or 120 months. The ceilings are 12, 18 and 24 months respectively, with zero below a year. Local awards need separate verification. See `omission_changes_limit_iff` and `first_record_iff`.

Suppose one deemed month and 59 paid months yield an award of 18 months with three drawn before reemployment. After 59 new contribution months an additional award of 13 exceeds the tier even though the remaining 15 months bring the combined period to the cap. Counting the deemed month twice would conceal the error. Omitting deemed service sends an otherwise accepted history for review exactly when the first award exceeds the ceiling based on actual contributions alone. See `omission_review_iff` and `transition_examples`.

Each row gives contribution months, newly awarded months and months drawn. The Regulation and Measures permit combination. We combine under the Law, cap the total and then deduct months drawn. The result gives the final balance and the smallest distance to 24 after combination before any draw in each row. An empty list preserves the balance and initializes this distance to 24. Excess awards, excess draws and out-of-scope records require review. See `empty_iff`, `step_iff` and `review_iff`.

Given identical later rows accepted for the smaller opening balance and a larger opening balance at most 24, the final difference is the lesser of the initial difference and that minimum distance. Unequal balances converge exactly when the smaller account reaches the cap. Starting at 8 and 11, adding 14, 6 and 4 and drawing 5, 3 and 10 yields successive pairs of 17 and 19, 20 and 21, then 14 and 14. See `surviving_difference`, `equal_balance_iff` and `convergence_examples`.

Ordinary benefits only. Each row assumes involuntary job loss, registration, job seeking, a new award and actual receipt. The period begins on registration. Dates, retained credit after ineligibility, short-term resumption and extensions are outside the calculation. Examples test month arithmetic only.

## Proofs for Article 46 of the Social Insurance Law

| Provision | What the model checks | Theorems |
| --- | --- | --- |
| Article 46 and Article 15(1) of the claim measures | Combine deemed service with contributions for the first award. Check the award and the payments made before re-employment. | `first_record_iff`, `omission_changes_limit_iff`, `omission_review_iff` |
| Article 46 and Article 17 of the regulation | Check each new award, cap the combined balance and then deduct the payments. | `empty_iff`, `step_iff`, `review_iff` |
| Article 46 | For the same sequence of later claims, determine how much of an initial balance difference survives and when the balances coincide. | `surviving_difference`, `equal_balance_iff` |
