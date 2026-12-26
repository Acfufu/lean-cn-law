---

## National Park Law · When can moving a boundary marker lead to a fine and when is compensation also due?

Module `CnLaw.Semantics.Ecology.NationalPark.BoundaryMarkers`, namespace `CnLaw.Semantics.NationalPark.BoundaryMarkers`.

[National Park Law of the PRC, National Forestry and Grassland Administration](https://www.forestry.gov.cn/search/642163) (`cn_07_026`, adopted 12 September 2025, effective 1 January 2026 under Art. 63).

| Provision | Test and limits | Theorems |
| --- | --- | --- |
| Art. 17 ¶1 | After establishment the host provincial government must promptly organize and complete demarcation. Park management must promptly place markers as protection and management require. Stones, posts, electronic signs and electronic fences are examples. Uncertainty about a particular need leaves demarcation duties intact. | `duties_spec` |
| Art. 17 ¶2 | For one identified act, check whether the object is a park boundary marker. The model reads “without authorization” as qualifying both removal and relocation. Permission to relocate does not excuse separate obstruction, damage or alteration. | `breach_spec` |
| Art. 54 | Park management orders cessation and remedial measures and may impose a fine of up to 20,000 yuan. Compensation requires loss caused by the violation. Uncertain causation leaves established orders intact. | `response_spec`, `loss_contrast` |
| Art. 54 | Zero means omitting the fine. Positive amounts through 2,000,000 fen inclusive fit the cap. One fen more fails. An unresolved violation defers review, distinct from an inapplicable provision. | `proposal_spec`, `authorization_contrast`, `relocation_limits` |

For a confirmed park boundary marker moved without authorization, fix the first three arguments as in `response.expected .relocation .established .negated`. Under `response_spec`, the last argument records whether the act caused loss. Established, excluded and unresolved causal loss yield the same three respective statuses for compensation. In all three cases the orders apply and the fine remains discretionary. Omitting the fine leaves any compensation duty intact.

`relocation_limits` checks omission, 20,000 yuan and one fen above the cap. In `authorization_contrast`, confirmed authorization puts relocation alone outside Art. 54, while unresolved authorization defers assessment. Each act is assessed separately. Concurrent sanctions, compensation amounts, a day count for promptness and liability under other laws are outside the model.
