## Withdrawal from an election committee and voting by proxy

Module `CnLaw.Semantics.Constitutional.ResidentsCommittee.ProxyConflicts`, namespace `CnLaw.Semantics.Constitutional.ResidentsCommittee.ProxyConflicts`.

The [Organic Law of the Urban Residents' Committees](https://sfj.gz.gov.cn/ztlm/fzxc/xfks/content/post_10879159.html) (`cn_02_016`) was revised on 2025-10-28 and took effect on 2026-01-01 under Article 50. The Guangzhou justice bureau text and paragraph locations in Constitutional.S016 were checked on 2026-12-21. This model uses the revised edition in `residentsFamily`.

When a close relative is nominated, an election committee member must withdraw from that committee. If someone later asks the member to vote by proxy, Article 19(4) asks whether the proxy personally is a candidate. The relative's nomination alone does not trigger that prohibition.

| Provision | Rule and boundary | Theorems |
| --- | --- | --- |
| Art. 15(3) | For an election committee member, nomination of the member or a close relative triggers the duty to withdraw. Actual withdrawal is a separate question. | `withdrawal_iff` |
| Art. 18 | Nomination by the community Party organization and joint nomination by at least ten voters are independent routes. Even where the route qualifies, any of four bars suffices. These cover expulsion from the Party, criminal punishment, using criminal gangs for illegal activity, and organizing or taking part in unlawful religious or cult activities. | `nomination_source_iff`, `candidate_bar_iff` |
| Art. 19(4) | A voter away during the election authorizes another community voter in writing. A third principal reaches the cap. A fourth exceeds it. A proxy who is a candidate or an election by residents' delegates rules out proxy voting even when the count is missing. | `proxy_conditions_iff`, `relative_and_proxy_boundary` |
| Art. 19(4) | For an existing proxy arrangement, check both parties against the lists published by the election committee. | `publication_iff` |

Count distinct persons in the same election. Verify kinship, nominations, actual candidate status and voter qualification separately. Missing evidence leaves the conclusion open unless another fact settles it. Positive recommendation criteria, candidate numbers and meetings under Article 18 remain outside scope. Article 14 distinguishes household representatives from residents' delegates. Household representatives' eligibility, local election rules and overall election validity require separate review.
