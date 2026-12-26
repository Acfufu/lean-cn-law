## Can a revised provincial port layout plan be published after thirty days, and who decides a dispute?

Module `CnLaw.Semantics.Economic.Ports.PlanRevision`, namespace `CnLaw.Semantics.Ports.PlanRevision`.

The [Port Law of the People's Republic of China](https://jtyst.fujian.gov.cn/mzwgk/zcfg/fl/201910/t20191018_5070002.htm) took effect on 1 January 2004 under Article 62. The pinned text `cn_05_034` reflects the [third amendment effective on promulgation on 29 December 2018](https://hbj.nea.gov.cn/xxgk/fdzdgknr/hbjgfl/flwj/202311/t20231105_196016.html). Article 8 distinguishes the plan types.

A provincial government prepares a revision based on the national layout plan and sends it to the State Council transport department for comments. Assume the department considers it inconsistent with the national plan and the province disputes any proposed changes. Each row concerns one submission. Count legally determined days from receipt by the department.

| Articles 9(2) and 12 | Silence condition for publication met | Department missed deadline | Refer to State Council |
| --- | --- | --- | --- |
| No comments after 29 full days | No | No | No |
| No comments after 30 full days | Yes | Yes | No |
| First proposal on day 30 | No | No | Yes |
| First proposal on day 31 | Met at expiry | Yes | Yes |
| Proposal made, date unknown | Unresolved | Unresolved | Yes |

The day 31 example preserves both events. The effect of late comments on subsequent publication remains open. No dispute means no referral under this clause. An unresolved objection remains unresolved. Without evidence of the department's assessment, a missed deadline remains unresolved even after thirty days of silence. A proposal on day 30 rules out a missed deadline even if the assessment is unknown. If the province’s objection is also unknown, referral remains unresolved. Use `Record.unknown` when receipt and response records are unreliable.

| Provision and procedure | Theorems |
| --- | --- |
| Article 9(1). The State Council transport department consults relevant State Council departments and military authorities when drafting the national layout plan. Publication and implementation follow State Council approval. | `national_release` |
| Article 9(2). The provincial government organizes drafting based on the national plan, seeks comments and publishes and implements the plan upon expiry without proposed changes. | `provincial_release`, `silence_window`, `opinion_window` |
| Same paragraph. A finding of inconsistency requires proposed changes within thirty days. A provincial objection goes to the State Council for decision. | `deadline_breach`, `dispute_route`, `concurrent_results` |
| Article 10. The port administration consults relevant departments and military authorities when drafting a master plan. | `master_consultation` |
| Article 12. Apply the corresponding original procedures afresh to the revision. | `revision_scope`, `provincial_revision`, `other_revisions`, `missing_dates` |

From the repository root run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_034 --articles 9,10,12` to compare the four paragraphs. With dependencies built, run `lake env lean CnLaw/Semantics/Economic/Ports/PlanRevision.lean`. Supply the revision facts and checkpoint to `revisionTest.expected`. An inapplicable query returns `none`. Inconclusive evidence at an applicable checkpoint yields `some .undetermined`.

The sample files illustrate the procedures. They do not exhaust the possible evidence. Article 12 refers to the original procedures. The label for the revising authority in the extracted record does not designate a new authority.

Consultation requires seeking views. The model does not require consent. Verify actor identity, calendar counting, factual findings, general drafting requirements under Article 7, master plan approvals under Article 11 and implementing rules separately.
