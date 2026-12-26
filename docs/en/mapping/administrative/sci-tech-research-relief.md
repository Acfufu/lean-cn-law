## Can a researcher who also leads a unit qualify for both exemptions?

Module `CnLaw.Semantics.Administrative.SciTechProgress.ResearchRelief`, namespace `CnLaw.Semantics.SciTechProgress.ResearchRelief`

[Science and Technology Progress Law published by MOST](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202201/t20220118_179043.html), second revision 2021-12-24, effective 2022-01-01 under Article 117. Both single paragraphs were compared with the pinned cn_04_019 text on 2026-12-26.

Consider a manager of an enterprise established with fiscal funds who cannot complete highly exploratory, high-risk R&D despite diligence. In transferring results, the manager innovates but makes a decision that deviates from plan, exercises reasonable care and seeks no unlawful gain. Sufficient project evidence and failed supervision support only the project exemption. With proper supervision and unresolved project evidence, decision relief applies while project relief remains open. With sufficient proof and proper supervision, both exemptions can apply.

| Paragraph | Test | Theorems |
| --- | --- | --- |
| 68.1 | The first sentence states national policy. The second uses the ResearchResources rule. Unless researcher status on this project is established, the result stays open. Sufficient evidence conflicting with a finding against diligence or inability to finish also takes priority and suspends judgment. Otherwise exploration, risk, diligence, inability and proof must all hold. Any negative defeats relief. | `failure_negative`, `failure_pending` |
| 97.1 | A responsible manager must actively innovate in technology management reform, R&D or transfer of results. An error or deviation suffices for the decision element. Both reasonable care and supervision are required, with no pursuit of unlawful gain. A failed gate prevails. Otherwise any unresolved gate leaves relief pending. | `decision_iff`, `decision_negative`, `decision_pending` |
| 97.1 | Fiscal establishment qualifies research institutions, universities and enterprises on a shared reading, only research institutions on a nearest reading. Project funding alone does not establish this fact. Other units fall outside. Unknown type with fiscal formation ruled out fails the shared test and stays open under the nearest reading. | `formation_boundary`, `unresolved_unit`, `enterprise_split` |
| 97.1 | For the same researcher and manager, hold the other requirements satisfied. Article 68 tracks project evidence and Article 97 tracks supervision. Each result can independently be positive, negative or unresolved. | `separate_relief` |
| 97.1 | An enterprise was established without fiscal funds. Its manager errs during technology management reform and meets all other requirements. The shared reading excludes decision relief and the nearest reading allows it. | `formation_disagreement` |

Neither reading is treated as authoritative. The Article 97 record combines the unit and responsible manager into one subject and omits active innovation from the extracted conditions. The projection preserves the four recorded conditions while the text and executable rule retain innovation. Neither article supplies a remedy procedure, amount or time limit. No other liability is resolved.

Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_019 --articles 68 97` and `lake env lean CnLaw/Semantics/Administrative/SciTechProgress/ResearchRelief.lean` to inspect the records and check the proofs and examples.
