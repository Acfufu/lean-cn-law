## Payment orders for the undisputed portion of trade union funds

Module `CnLaw.Semantics.Social.TradeUnions.UndisputedFunds`, namespace `CnLaw.Semantics.TradeUnions.UndisputedFunds`.

Articles 3–5 of the [Supreme People’s Court interpretation on the Trade Union Law](https://www.court.gov.cn/zixun/xiangqing/282621.html), No. 11 of 2003 as revised by No. 17 of 2020, version dated 29 December 2020 and effective from 1 January 2021. The text cites Article 43. The [2021 amendment](https://www.sdcourt.gov.cn/jningweisfy/385991/385992/8296810/index.html), effective from 1 January 2022, places the payment order rule in Article 44.

| Provision | Scope and boundary | Theorems |
| --- | --- | --- |
| 3 | The competent court for this application is the primary court where the respondent is located. | `jurisdiction_iff` |
| 4 | The court must consult the respondent after acceptance. If the only objection concerns the amount, calculate the undisputed part of that application. The ordered amount plus the disputed part equals the total. | `consultation`, `remainder_iff`, `partial_order_iff` |
| Art. 4 boundaries | No positive amount is returned on this route when consultation is unresolved, a figure is missing, or the disputed sum is zero or at least the total. A remainder of one fen is preserved. | `no_bypass`, `missing_amount`, `invalid_or_empty`, `one_fen_left` |
| 5 | The court must accept a higher union’s application or action for contributions from an enterprise or public institution. It may allow a requesting grassroots union to join as co-applicant or co-plaintiff. | `participation_iff` |
| Sources | Locate each article. | `provision_locations` |

The amount is divisible in fen and the balance outside the objection is undisputed. Missing output does not bar an order. Assess historical cross-references separately. Article 5 is not extended to social organisations.
