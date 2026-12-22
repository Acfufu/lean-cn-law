## When must travel agencies inform tourists, and what must they keep confidential?

Module `CnLaw.Semantics.Economic.Tourism.TravelInformation`, namespace `CnLaw.Semantics.Tourism.TravelInformation`.

The [Tourism Law of the People’s Republic of China](https://zwgk.mct.gov.cn/zfxxgkml/zcfg/fl/202105/t20210526_924763.html) (`cn_05_045`) is used as amended by the [second amendment decision](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html), promulgated and effective on 2018-10-26. On 2026-12-19 the quoted passages in the ministry text matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/旅游法`. Searches of the NPC and government websites found no amendment adopted after 2026-08-28.

Suppose the agency explained a safety precaution at signing. If the same matter arises during performance, the agency must inform the tourist again. Check the two records separately.

| Article | Facts that change the result | Theorem |
| --- | --- | --- |
| 52 | The operator must have learned the tourist’s personal information in the course of business. Failure to meet this test gives no permission to publish other information. | `travel_privacy_scope` |
| 57 | Organizing and arranging tourism activities triggers the agency’s duty to contract with the tourist. Concluding the contract clears the omission while preserving the trigger. | `travel_contract_gap` |
| 59, first sentence | For an itinerary supplied to the tourist, subtract the trip start time from delivery time. Of −1, 0 and +1 in a common unit, only −1 is before the start. Incomparable times remain unresolved. | `travel_sheet_order`, `travel_sheet_ticks`, `travel_sheet_missing` |
| 60(1) | Delegating package sales to another agency and concluding the package contract with the tourist require both agencies’ basic details. Listing only the principal leaves the agent missing. | `travel_sale_dual_record` |
| 60(2)–(3) | Lawful delegation of reception to a local agency and arranging guide services independently require the local agency’s basic details and the guide fee in the package contract. Both may apply. | `travel_host_guide_gaps` |
| 61 | Group participation triggers a reminder to obtain personal accident insurance as prescribed. Taking out insurance cannot substitute for the reminder. | `travel_group_reminder` |
| 62(1), items 1–5 | At package contracting, check unsuitability for participation, safety precautions, lawful liability relief, destination considerations and activities inadvisable under Chinese law among other matters, and further notices required by laws or regulations. | `travel_notice_categories` |
| 62(2) | A listed matter arising during performance triggers fresh notice. With notice at signing but none on recurrence, only the later check finds an omission. | `travel_notice_encounter`, `travel_notice_renewed` |
| 52, 57, 59–62 | An out-of-scope or unverified actor leaves the assessment unresolved. | `travel_actor_unresolved` |

Article 52 concerns tourism operators and the remaining checks concern travel agencies. The caller marks conflicting evidence as unknown. One disproved necessary condition defeats a conjunction. Otherwise incomplete evidence stays unresolved. Except for the timing test in Article 59, outputs distinguish the duty from a triggered but unperformed duty. For Article 62(1), each item covers all applicable content. Verified absence of applicable content counts as satisfied, uncertain scope as unknown. Item 4 stays open and item 5 requires separate legal verification.

The second sentence of Article 59 on incorporation, contract validity and liability are outside these checks. The contract performance study covers Article 58 on terms and explanations. The package tour contract study covers refunds and return travel under Articles 65 and 68.
