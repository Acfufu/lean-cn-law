## Urban residents’ committees, elections and assembly decisions

[Organic Law of the People’s Republic of China on Urban Residents’ Committees](https://www.zyshgzb.gov.cn/n1/2025/1111/c461251-40601368.html) · cn_02_016 · revised 2025-10-28 · effective 2026-01-01. The excerpts match the fixed mirror and the text published by the Social Work Department of the CPC Central Committee.

Module `CnLaw.Semantics.Constitutional.ResidentsCommittee.Governance` · Namespace `CnLaw.Semantics.ResidentsCommittee.Governance`

| Provision | Inputs and limits | Proofs |
| --- | --- | --- |
| 3.1–2 | The usual range includes 1000 and 3000 households. At 999 or 3001, check actual need and suitability. A size adjustment requires a subdistrict office proposal followed by approval from the government of a city without districts or a municipal district. | `scale_routes`, `scale_missing`, `scale_missing_established_iff`, `approval_route` |
| 14.1–2 | The electorate may consist of eligible residents, one representative per household, or resident representatives. Only the last route calls for a separate check of residents’ views. The 5-year term also sets the end point for replacements. | `opinion_scope`, `remainder_iff` |
| 19.1 | Turnout must exceed 1/2 of the voters or household representatives, or exceed 2/3 of resident representatives, according to the method used. | `turnout_iff`, `turnout_unusable` |
| 20.1–2 | A recall request needs reasons and signatures from at least 1/10 of eligible residents or household representatives, or 1/3 of resident representatives. The vote must follow the original method and its turnout rule. More than 1/2 of those voting must support recall. | `request_iff`, `recall_iff`, `recall_invalid` |
| 24.1–2 | Either assembly may fill a vacancy. Only the route and residual term are checked. At 59 whole months, 1 month remains. At or beyond 60 months the model returns no duration for that term. | `vacancy_route`, `remainder_iff`, `no_remainder` |
| 26.2 | A request from at least 1/10 of residents aged 18 or older or household representatives, or 1/3 of resident representatives, triggers the committee’s duty to convene. Ordinary notice requires at least 10 days. At 9 days, check both special circumstances and short notice. | `petition_iff`, `notice_iff`, `notice_missing`, `notice_missing_established_iff` |
| 27.1 | More than 1/2 of adult residents or household representatives must attend. More than 1/2 of those present must approve. A request from resident representatives does not make their roll a quorum base. An empty roll, excess attendance or more approvals than attendees leaves the result unresolved. With a nonempty eligible roll, zero attendance and zero approvals, quorum fails. | `assembly_iff`, `resident_assembly_invalid`, `resident_assembly_empty_turnout`, `CnLaw.Semantics.ResidentsCommittee.Governance.distinct_bases` |
| 29.1 | The representative assembly needs at least 2/3 of its members present and approval by more than 1/2 of members present. Observers are excluded. | `delegate_iff`, `delegate_assembly_invalid`, `delegate_assembly_empty_turnout`, `two_thirds` |
| 42.1 | When the committee raises funds directly for local public-interest activities or community service projects, participation must be voluntary. A unit based in the community must also benefit from the project. | `collection_iff` |

### What changes the outcome?

With 6 household representatives, 4 attending and 3 in favour, both tests pass. The 3 votes equal half of the roll. Under [Article 26 of the 2025 revision of the Villagers’ Committees Law](https://gdkfq.ezhou.gov.cn/gk/zc/qtzdgkwj/202610/t20261013_786930.html), the ordinary household route requires at least 2/3 attendance. At 5 out of 9, the urban threshold alone is met. The two laws use separate rules.

The model compares exact counts from a single verified roll at a time. It treats 以上 as inclusive and 过半数 and 超过 as strict. A zero roll, excess attendance or more approvals than participants leaves the affected decision unresolved. With a nonempty eligible roll, zero attendance and zero approvals, quorum fails. An unidentified authority or an alleged approval following a proposal known never to have been made cannot establish the adjustment procedure. Missing notice days or household counts leave the ordinary route unresolved, while the alternative can independently succeed.

Reviewers must establish eligibility, jurisdiction, suitability, the notice interval and beneficiary status. A missing or fractional month offset yields no term calculation. The model does not decide seat allocation, substitute convening after all members leave, the full by-election procedure under Articles 18 and 19, government funding or joint charitable fundraising. The difference at exactly 2/3 follows from distinct statutory thresholds. It provides no evidence of a legislative defect.
