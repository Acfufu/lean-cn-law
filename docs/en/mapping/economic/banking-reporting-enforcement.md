## When can a banking supervisor fine an institution for a reporting failure?

Module `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement`, namespace `CnLaw.Semantics.Economic.CentralBankAndBankingSupervision.ReportingEnforcement`.

[Banking Supervision Law of the PRC](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539) (`cn_05_035`, amended 2006-10-31, [effective 2007-01-01](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202612/t20261223_5012445.html)). Assess one reporting item for the same competent supervisor and banking institution. Check jurisdiction first. Under Articles 50 and 51, special laws or administrative regulations for policy banks, financial asset management companies, foreign-funded banks, joint ventures and foreign bank branches established in China take priority. Determine applicability separately for each general rule. Excluding a general route leaves the special rule unresolved.

| Provision | Test and boundary | Theorems |
| --- | --- | --- |
| Article 33, paragraph 1 | For its duties the supervisor may require submission under applicable rules of balance sheets, income statements, other financial accounting statements, statistical returns, management records or CPA audit reports. Uncertain CPA credentials affect only the audit route. | `request_bounds`, `audit_contrast` |
| Article 47, paragraph 1, first part | An actual lawful request or an independent reporting requirement, together with failure to supply required returns, reports or other documents or material, requires the supervisor to order correction. Authority alone does not establish a request. Article 33 does not exhaust the covered materials. | `correction_bounds`, `audit_contrast` |
| Article 47, paragraph 1, second part | A fine requires an actual order and failure to cure by the deadline. Measure the offset from the last permissible instant. Only a strictly positive offset is overdue. With other conditions met, an unknown deadline leaves liability pending. Timely cure excludes the fine. The ordinary range includes CNY 100,000 and 300,000 and excludes one fen beyond either end. | `fine_bounds`, `amount_bounds`, `deadline_contrast`, `penalty_agrees` |

The model tests a proposed amount without selecting one. Late cure does not count as timely. Assess Article 46 false statements or concealment of material facts, mitigation, exemptions and other procedures separately.

Within the scope of Article 33, the model passes the document and CPA checks to the existing reporting power test. When both reporting failure and the outcome of the correction process are determined, the order requirement and fine range agree with the existing two-stage model. An unresolved deadline alone cannot establish that the deadline has passed.
