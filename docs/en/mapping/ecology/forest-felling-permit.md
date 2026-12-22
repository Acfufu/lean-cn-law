## Must a felling permit be issued promptly when the annual quota is exactly met?

Module `CnLaw.Semantics.Ecology.ForestLaw.FellingPermit`, namespace `CnLaw.Semantics.Ecology.ForestLaw.FellingPermit`.

The [Forest Law of the People’s Republic of China](https://www.forestry.gov.cn/c/www/gklcfl/300102.jhtml) (`cn_07_002`) was revised on 2019-12-28 and took effect on 2020-07-01. [Part VII of the amendment of 2026-11-06](https://www.sh.msa.gov.cn/hsfg/content.jspx?cid=5FF7C5BF513041BEE0630B4F0AC65B5F) changed only Article 25 and Article 74(3). The three articles below remain unchanged.

Suppose 50 units out of 100 have been used and another 50 are proposed. Technical compliance still leaves Article 60 to check. If the only relevant event was a forest fire last year, prompt issuance is required when preventive and corrective measures were taken. Confirmed inaction bars issuance. Missing evidence leaves both conclusions open. A request for 51 units would exceed the quota and independently bar issuance.

| Provision | Test | Proofs |
| --- | --- | --- |
| Article 58, second sentence | Compare area and stock volume separately with the applicable limits set by the forestry authority at or above provincial level. Equality on both triggers no extra filing. Either excess requires survey and design documents for the felling area. A missing pair leaves the result open unless the other exceeds its limit. | `survey_trigger`, `survey_exclusion` |
| Article 59 | Add quantities for the same year and quota. Even a zero increment leaves an existing excess above the limit. | `quota_boundary`, `quota_missing`, `excess_blocks` |
| Article 60(1)–(4) | Assess the full forest closure criterion externally. Check last year’s felling together with failure to complete required reforestation. A major excessive felling case, forest fire or forestry pest disaster last year requires a separate check of responsive measures. Other legally specified prohibitions remain relevant. | `bar_trigger`, `bar_exclusion`, `fire_at_limit` |
| Articles 59–60 | Test prohibition and the duty of prompt issuance separately. A prohibition prevails. If all bars are ruled out but technical compliance fails, both conclusions are negative. | `prohibition_test`, `timely_test` |

Applications must fall within the licensing requirement. The additional filing duty is separate from review for issuance. Use exact nonnegative integer units within each comparison. Pass `none` for missing or incompatible figures. Conflicting or missing evidence remains unresolved unless independent grounds settle the question. Technical compliance, forest closure and the adequacy of measures require external findings. Exemptions, file completeness, actual issuance and any fixed time for prompt action are outside scope.
