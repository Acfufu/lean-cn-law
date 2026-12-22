---

## Budget oversight and execution reports

[Budget Law of the People’s Republic of China](https://www.jgj.sh.gov.cn/xxgk/zcwj/jfgl/20240531/1f7e63cae8304eed846521f9501ff67b.html) · cn_05_019 · Second amendment effective 2018-12-29 · Checked 2026-12-19

Module `CnLaw.Semantics.Economic.Budget.Oversight` · Namespace `CnLaw.Semantics.Budget.Oversight`

Quotations match the fixed mirror `lexifina/china-law@8cfb75cf/法律/预算法`. An ineligible or unverified actor leaves the relevant result open. A negative concerns only the tested condition.

| Article | Test and boundary | Theorems |
| --- | --- | --- |
| 83(2)–(3) | Local congresses at or above county level and their standing committees oversee budgets and final accounts at their own and lower levels. Conflicting level labels for one object leave the result open. Township, ethnic township and town congresses check their own level only. | `budget_local_reach` `budget_town_reach` |
| 84 | For congresses at all levels and standing committees at or above county level, either a major matter or a specific question suffices for investigation. In an ongoing investigation the relevant government, department, unit or individual must both report truthfully and supply necessary materials. | `budget_investigation_grounds` `budget_investigation_cooperation` |
| 85 | Once the meeting body, deputy or committee member, budget or final accounts issue and government or finance department addressed are verified, a procedurally valid inquiry or interpellation during the meeting triggers a timely reply. Actual timeliness is outside the test. | `budget_reply_trigger` `budget_reply_negative` |
| 86 | The State Council and local governments at or above county level report budget execution to their own standing committee. Months 6 through 9 qualify inclusively, 5 and 10 fail. Missing months and values outside 1 through 12 leave timing open. A confirmed wrong recipient still fails. | `budget_window_partition` `budget_annual_route` `budget_annual_missing` `budget_annual_edges` |
| 87 | A subordinate government must report periodically to the immediately superior government. Skipping that level or failing periodicity defeats this test. Frequency is assessed externally. | `budget_regular_reporting` |
| 88 | Finance departments report to their own government and separately to the next higher finance department. A local report solely to the former passes the first check and fails the second. At central level the first result stands and the second remains open. | `budget_finance_recipients` `budget_finance_top` |

Articles 74 and 75 of the [Implementing Regulations](https://app.www.gov.cn/govdata/gov/202008/20/461993/article.html) distinguish monthly reporting to the same level from periodic local submissions up one level. Evidence may differ. Articles 87 and 88 test reporting only. The month test in Article 86 stays separate.
