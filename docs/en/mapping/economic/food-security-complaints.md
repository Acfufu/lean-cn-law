## Who faces discipline for a delay in handling a food security report?

The [Food Security Law of the People’s Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_a42c9f9bfd5c4cdb9b7a4823a204f015.html) (`cn_05_065`) was adopted on 2023-12-29 and took effect on 2024-06-01 under Article 74. Entry 65 under economic law in the [NPC list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=22) identifies this edition.

Module and namespace `CnLaw.Semantics.Economic.FoodSecurity.Complaints`. Assess each person separately for the same matter. A route may be established, ruled out or undetermined. Unresolved conflicting evidence counts as undetermined.

| Article | Test and boundary | Theorems |
| --- | --- | --- |
| 64(1) | County level counts. The open list includes development and reform, agriculture and rural affairs, and grain and reserves departments. Improving the credit system alone leaves a gap if producer and operator credit records are missing. | `credit_omission_iff`, `credit_omission_negated_iff` |
| 64(2), first part | Organizations and individuals may exercise oversight. Complaints and reports concern violations of this law and go to relevant government departments at or above county level. | `participation_routes`, `recipient_boundary` |
| 64(2), second part | Receipt of either kind triggers prompt handling under applicable rules, even while the allegation remains unresolved. Timeliness depends on external rules and facts. | `handling_iff`, `handling_negated_iff` |
| 65 | The county threshold applies to departments only. For a local government or qualifying department violating this law through failure to perform duties, abuse of power, neglect or malpractice for personal gain, check each person for responsibility as a leader or direct responsibility. | `discipline_iff`, `discipline_negated_iff`, `government_boundary` |
| 65 with 64(2) | A county department handles a report late. Discipline on the nonperformance route still depends on classification of that delay and personal responsibility. Even with proven abuse and direct responsibility ruled out, unresolved leadership responsibility leaves the result open. | `late_report_case`, `responsibility_pending` |

Suppose a relevant county department receives a report and handles it late but otherwise follows the rules. It misses the timeliness requirement in Article 64(2). Assume a violation of this law is established and the other three grounds are excluded. If the delay constitutes nonperformance, a person found directly responsible must face discipline under the law. For a leader with direct responsibility ruled out, unresolved leadership responsibility leaves the outcome open. If both forms of personal responsibility are ruled out, this route is excluded even if classification of the delay is pending.

The model sets no fixed number of days and leaves the type, severity and administration of discipline open.
