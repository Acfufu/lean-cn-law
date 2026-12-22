---

## Foreign tax credits and the order of use

[Enterprise Income Tax Law of the People's Republic of China](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html) (`cn_05_040`, second amendment effective 2018-12-29), Articles 23 and 24. The calculation uses the ordinary method in point 9 of [Cai Shui 2009 No. 125](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5203574/content.html). Check grouping of limits and ownership separately under [Cai Shui 2017 No. 84](https://shanxi.chinatax.gov.cn/zcfg/detail/sx-11400-3815-1697969).

Module `CnLaw.Semantics.Economic.EnterpriseIncomeTax.ForeignCredit`, namespace `CnLaw.Semantics.EnterpriseIncomeTax.ForeignCredit`.

With a ceiling of 100 fen, current direct tax of 60 and an eligible indirect burden of 39, only 1 fen is available for a prior balance of 15 under the same ceiling. A balance from five tax years ago can use that 1 fen. A balance from six tax years ago cannot.

| Provision | Question and result | Theorems |
|---|---|---|
| 23, items 1 and 2 | For confirmed taxable income sourced and arising abroad with qualifying foreign tax paid, a resident proceeds to the ceiling test. A nonresident also needs a Chinese establishment or place of business and an effective connection to the income. If both additional facts hold, residence uncertainty does not change the result. | `direct_yes`, `direct_no`, `direct_pending` |
| 24 | A resident enterprise must receive foreign equity income from a foreign enterprise it directly or indirectly controls. One confirmed form of control suffices even if the other is unknown. Count only the share of actual foreign tax borne by that income. | `indirect_yes`, `indirect_no`, `indirect_pending` |
| 23 with 24 | Direct and indirect amounts share a ceiling. Report current excess and use of prior excess separately. A positive prior credit requires a positive balance, remaining room after current tax and a year within years 1 through 5 following the source year. | `current_and_excess`, `prior_in_window`, `prior_outside`, `prior_positive`, `shared_ceiling`, `last_year_fen` |

Eligibility distinguishes confirmed, negative and unknown facts. Arithmetic takes separately verified nonnegative amounts in fen. An unknown amount cannot be entered as zero. The calculation assumes full use, one prior balance and an externally established tax-year difference, with zero denoting the same year. Sourcing, ownership tiers, attribution, computing the ceiling, priority among multiple balances, simplified methods and treaty benefits are outside scope.
