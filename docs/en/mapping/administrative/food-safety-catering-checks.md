## Purchasing checks, catering and dispatch of disinfected utensils

Module `CnLaw.Semantics.Administrative.FoodSafety.CateringChecks`, namespace `CnLaw.Semantics.FoodSafety.CateringChecks`.

The [Food Safety Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_6bff4ef87291497fa72949e1fc88efb5.html) (`cn_04_052`) was amended for the third time and promulgated on 2025-09-12. The [amending decision](https://wjw.yantai.gov.cn/art/2025/9/18/art_5683_2903928.html) took effect on 2025-12-01. A search on 2026-12-19 found no further amendment adopted after 2026-08-28. All 8 excerpts match the pinned mirror `lexifina/china-law@8cfb75cf/法律/食品安全法` and the text published by the State Administration for Market Regulation.

| Provision | Facts and limits | Theorems |
| --- | --- | --- |
| 53(1) | A food trader must check the supplier’s licence and either the factory inspection certificate or other proof of conformity. Checking alternative proof leaves the result open if the licence check is unknown. | `food_incoming_documents` |
| 53(3) | A food trading enterprise with unified distribution may centralize checks and records at headquarters. Omitting the licence check still fails paragraph 1. | `food_head_office_no_substitution` |
| 54(1) | Assess regular stock checks separately. Either spoilage or being past shelf life requires prompt removal by the food trader, even if the other fact is unknown. | `food_stock_clearance` |
| 55(1) | Caterers must both set and implement ingredient controls. Even then, purchasing ingredients that fail food safety standards remains prohibited. | `catering_control_and_purchase` |
| 55(2) | Caterers must inspect food and ingredients during processing. Even after a missed check, discovery of a condition referenced in Article 34(6) bars processing or use. A separate result tests whether either act followed while the bar applied. | `catering_discovery_independent` |
| 56(2) | Caterers may not use tableware or drinking utensils if either washing or disinfection was omitted. A separate test identifies outsourcing to an ineligible provider. Selecting a qualified service does not prove disinfection. | `catering_use_prohibition`, `catering_contractor_gap` |
| 57(1) | When a collective dining canteen orders meals from a supplier, check both enterprise status and the requisite food production or operation licence. Assess inspection of the ordered food independently. | `catering_meal_source_and_check` |
| 58(2) | A centralized disinfection service must inspect each batch. A pass must precede dispatch. A simultaneous or later pass, or confirmed absence of a pass, fails the test. Missing order evidence leaves it open. Certificate attachment is checked separately. | `catering_batch_strict_order`, `catering_batch_adjacent`, `catering_batch_missing_order` |
| 56(2), 58(2) | A batch can pass before dispatch yet lack its certificate. At use, if washing alone is confirmed and disinfection is unknown, the use prohibition remains unresolved. | `catering_dispatch_not_use` |
| 53–58 | Each test concerns one actor and activity. An out-of-scope or unverified actor or activity leaves all case results for that test unresolved. | `catering_scope_unresolved` |

Only the listed passages are tested. Article 54 requires going beyond shelf life. Reaching the endpoint alone does not satisfy that condition. Shelf-life status, the referenced discovery, licensing and contractor qualifications require external evidence. Article 58 uses event indices starting at 0. With a pass at 1, dispatch at 0, 1 or 2 respectively fails, fails or satisfies the order test. Equal indices mean confirmed simultaneity. Insufficient time resolution counts as missing evidence.

Absence of a particular prohibition gives no general authorization. The model does not compute retention periods or assess package labels, penalties or compensation. These comparisons identify possible misreadings and establish no statutory defect.
