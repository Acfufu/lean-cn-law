## Who prepares draft final accounts and who approves them after delegated preparation?

Module `CnLaw.Semantics.Economic.Budget.FinalAccounts`, namespace `CnLaw.Semantics.Budget.FinalAccounts`.

The second amendment to the [Budget Law of the People's Republic of China](https://sjt.ln.gov.cn/sjt/sjzc/flfg/2026092410042787974/index.shtml) (`cn_05_019`) took effect on 2018-12-29. On 2026-12-19 the cited paragraphs in the Liaoning audit authority's text and the [Yuli County government reproduction](https://www.yuli.gov.cn/xjylx/c111578/202209/4343f28e8ed24131b802c78dd46f0090.shtml) matched the pinned mirror `lexifina/china-law@8cfb75cf/法律/预算法`. A search for amendments after 2026-08-28 found no later enactment.

Each check concerns one year and one level of government. Evidence must concern the designated body. Uncertain attribution or conflicting evidence leaves that fact unresolved. A conjunction holds when all elements hold, fails when any is disproved and otherwise remains unresolved. Review and approval require separate evidence. Lack of approval alone does not establish a violation.

| Provisions | Question and boundary | Proofs |
| --- | --- | --- |
| 20(2) | Check both review and approval of central final accounts by the Standing Committee of the National People's Congress. | `central_accounts_decision` |
| 21(2,3) | Separate records distinguish the local standing committee at county level and above from the people's congress of a township, ethnic township or town. | `local_accounts_decision`, `township_accounts_decision` |
| 22(1,4) | The national Financial and Economic Affairs Committee conducts preliminary review and gives an opinion. In counties, autonomous counties, cities without districts and municipal districts, the standing committee's relevant working body studies the draft and gives an opinion. Check each standing committee's review and approval separately. | `central_accounts_stages`, `county_accounts_stages` |
| 22(3) | In cities with districts and autonomous prefectures, check preliminary review and opinion by the relevant special committee. If no special committee exists, check study and opinion by the standing committee's relevant working body. Each result combines applicability and completion. Even if both acts by the working body are confirmed, an unknown committee status leaves that route unresolved. | `city_accounts_committee`, `city_accounts_substitute`, `city_accounts_unknown_body` |
| 23(1), 24(1), 25(1,2) | Check preparation by the State Council and detailed preparation by its finance department, or the corresponding local authorities at county level and above. Both roles may concern one process. Approval can remain unresolved even after both roles and review are confirmed. | `central_accounts_drafting`, `local_accounts_drafting`, `accounts_drafted_not_yet_approved` |
| 24(3), 21(3) | Delegation requires provincial-level government consent and a proposed drafter exactly one government level above the township. Check submission to the township congress and its review and approval separately. Permission does not establish actual delegation. Submission does not establish approval. | `township_accounts_permission`, `township_accounts_retained`, `township_accounts_no_transfer` |

The checks exclude invitations to deputies, feedback, circulation, actual chronology and deadlines for issuing final accounts decisions. A failed route alone does not establish dereliction. No competing interpretation or legislative defect was identified within these checks.
