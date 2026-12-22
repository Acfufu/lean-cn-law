## Who can direct the handling of an undeliverable express item?

Module and namespace: `CnLaw.Semantics.Economic.ExpressDelivery.Service`.

The [Interim Regulations on Express Delivery](https://xzfg.moj.gov.cn/front/law/detail?LawID=1834) were revised for the third time on 2026-08-08, effective 2026-08-15. The [Measures for the Administration of the Express Delivery Market](https://xxgk.mot.gov.cn/2020/jigou/fgs/202401/t20240104_3980683.html) took effect on 2024-03-01 under Ministry of Transport Order No. 22 of 2023. Each check concerns one item. Boolean inputs require verified facts. Leave unresolved facts open.

| Provision | Test and boundary | Theorems |
| --- | --- | --- |
| Regulations 26 | Delivery to the agreed address, recipient or designated agent also requires notice of in-person inspection. Omission leaves the recipient's or agent's inspection right intact. | `delivery_iff`, `inspection_iff`, `notice_omitted` |
| Measures 28.3 | Check consent separately for confirming receipt on behalf of the user and for delivery to a terminal facility. An address match and notice alone cannot establish consent to locker delivery. | `unauthorized_iff`, `separate_consent`, `locker_without_consent` |
| Regulations 27.1 | If delivery is impossible, return the item to the sender or follow the sender's instructions. Cross-border items also require customs and inspection and quarantine formalities. | `response_iff`, `instructions_suffice` |
| Regulations 27.2 | Only if return is also impossible, check the period for letters and register other items for handling under the national postal authority's rules. Flag inbound items for customs even where categories overlap. | `routing_iff`, `inbound_overlap`, `return_possible` |
| Regulations 27.2(1) | Check for an unclaimed letter strictly beyond six months from confirmation that return is impossible and for supervision of destruction by the local postal authority. Assume corresponding calendar dates, clamping to month end without holiday adjustment. For 2027-08-31, 2028-02-29 is exactly six months and March 1 is beyond. Invalid or reversed dates yield no determination. | `letter_iff`, `letter_negative_iff`, `invalid_iff`, `leap_edges` |
| Measures 29.1 and 29.2(1)–(2) | Check discontinuation of inquiry services during custody and unauthorized disposal before expiry separately. Verify the applicable period at each event. Six months is no general custody period. | `custody_iff`, `custody_independent` |
| Regulations 20.1, 20.3 and 28.1 | Where multiple operators share a trademark, trade name or waybill, a user harmed in their lawful interests by delay, loss, damage or missing contents may claim against the owner or actual provider. For those events, declared-value items follow the operator's agreed rules with the sender. Others follow civil law. | `basis_cases`, `targets_iff`, `requests_need_event`, `shortage_cases` |

A delivery irregularity alone does not establish harm. Meeting the letter conditions does not authorize unilateral disposal of inbound items. The model leaves validity of agreements, joint liability, double recovery and amounts open. Claims are available to qualifying users beyond the sender.

## Direction and compensation basis

| Provision | Check | Theorems |
| --- | --- | --- |
| Regulation, Article 27 | On a failed delivery with return impossible, complying with the sender's instructions leaves border formalities outstanding for both inbound and outbound items. Only the inbound category triggers the customs handover in paragraph 2. Direction must be established separately. | `direction_checks` |
| Regulation, Article 28 | Both compensation bases can be reached by varying the declared-value status for a delayed item. | `basis_coverage` |
