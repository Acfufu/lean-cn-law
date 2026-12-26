---

## Drug procurement bids · What happens if the bidder loses, and what sets the personal fine?

[Law of the People’s Republic of China on Basic Medical and Health Care and the Promotion of Health](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_284ca04787a946ecbb4161718dfd04f2.html) · cn_04_071 · Adopted 2019-12-28 · Effective 2020-06-01 under Article 110 · [NPC list of laws in force, p. 15](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=15)

Module `CnLaw.Semantics.Administrative.BasicHealthcare.DrugBidding` · Namespace `CnLaw.Semantics.BasicHealthcare.DrugBidding`

Suppose collusion is established while costs remain unknown. Collusion alone suffices under Article 62 for a drug procurement bidder. Losing the bid leaves correction and confiscation of unlawful gains in scope under Article 103. Invalidation and both fines require an award. Reading the final clause independently adds disqualification and publication in serious cases. Extending the award requirement to that clause changes the result for unsuccessful bidders. This narrower hypothesis tests sensitivity. Both readings await legal review.

| Article | Facts and limits | Theorems |
| --- | --- | --- |
| 62(1), 62(2) first sentence | State price monitoring, cost and price surveys, inspections, enforcement and price order are distinct from managing and guiding procurement by category. A survey alone cannot establish a breach. | `procurement_separate` |
| 62(2) second sentence | A quote must be strictly below comparable cost. Equality falls outside this ground. Fraud, collusion, abuse of market dominance or another established prohibited method independently suffices. Unknown costs and unverified other methods remain open. | `price_boundary`, `breach_iff`, `excluded_iff`, `cost_pending` |
| 103(1) opening | Check correction and confiscation, award invalidity and the unit fine, and exclusion with publication separately. Check the proposed authority for both county level or above and responsibility for medical security within government. | `response_status`, `authority_iff`, `authority_rejected` |
| 103(1) final clause | The readings agree for winners and diverge for a confirmed serious breach by a losing bidder. Under the independent reading a whole-month proposal must span 24 to 60 months inclusive and include publication. | `losing_divergence`, `winner_agreement`, `exclusion_status` |
| 103(1) award clause | Check each legal representative, principal, directly responsible supervisor or other responsible person. The unit fine ranges from 5 to 10 per thousand of the award value. A personal fine ranges from 5% to 10% of the unit fine. Both bounds count. | `covered_status`, `unit_bounds`, `personal_bounds` |
| 103(1) award clause | Check award, breach, role and both amounts together. An excessive personal rate defeats the proposal even with an unknown project value. The personal range of 1/4000 to 1/1000 of the project value is only necessary. | `joint_iff`, `joint_rejected`, `missing_project`, `personal_envelope`, `unit_choice_matters` |

For a CNY 100000 award and a CNY 500 unit fine, CNY 25 meets the personal minimum. Raising the unit fine to CNY 1000 raises that minimum to CNY 50. All monetary inputs use fen and comparisons use cross multiplication. The model leaves rounding and discretion open. Roles, other prohibited methods, comparable costs, seriousness and unlawful gains require external findings. Month conversion imposes no mandatory increment. Remedies, concurrent laws and execution lie outside the checks.

Four projections cover three sentences in Article 62 and the single paragraph of Article 103. The two extracted grounds retain their order and operate as alternatives. The first mapped term preserves the breach requirement and the authority through the order to correct. The model checks both separately because the structured fields omit them. If the level or department is unknown and no required fact is negated, the authority check remains open. From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_071 --articles 62,103` and check the examples with `lake env lean CnLaw/Semantics/Administrative/BasicHealthcare/DrugBidding.lean`.
