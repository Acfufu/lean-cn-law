## Who must handle a mining report while the facts are unresolved?

[Mineral Resources Law of the PRC](https://zrzyt.fj.gov.cn/zwgk/zcfg/flfg/202411/t20241111_6564367.htm) · cn_07_005 · revised 2024-11-08, effective 2025-07-01 under Article 80. The text of Articles 56 and 61 matched the pinned corpus on 2026-12-26.

Module `CnLaw.Semantics.Ecology.MineralResources.Reports` · Namespace `CnLaw.Semantics.MineralResources.Reports`

A county natural resources department receives a report of alleged unlawful mining within its remit. It must handle the report and strengthen oversight of the activity. Whether the breach warrants enforcement remains unresolved. A lawful response can still be late.

| Article | Conditions and limits | Proof |
| --- | --- | --- |
| 56(1) | County level is included. Natural resources and other relevant departments exercise oversight within their remit over exploration, extraction, mine restoration and other covered activities. Prompt lawful enforcement depends on a breach and can arise without a report. | `channel_boundary`, `enforcement_partition`, `inspection_before_finding` |
| 56(2) | Higher departments oversee enforcement by relevant subordinate departments. Peer status is insufficient. Direct case responsibility is independent. | `oversight_routes` |
| 61(1), first clause | Any organization or individual may report violations of mineral resources laws or regulations to the listed departments. An unresolved breach leaves the subject matter open and implies no ban on reporting. | `report_routes` |
| 61(1), second clause | Receipt triggers prompt lawful handling even where assignment is unclear. Either proven delay or unlawful handling suffices for failure given receipt. Uncertain receipt then leaves failure unresolved. | `failure_status`, `pending_breach` |

`countyComparison` compares the government level with county level. Use none for missing evidence. Receipt concerns reports under this provision. Misdirection to unrelated bodies is outside scope. Assess timeliness and legality independently. No fixed deadline, case opening, sanction, referral or remedy follows here. Article 60 of the [implementing regulations](https://www.mee.gov.cn/zcwj/gwywj/202605/t20260521_1154890.shtml), effective 2026-06-15, also addresses joint inspections. Inspection methods are outside this model.

In a built checkout run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_07_005 --articles 56 61` to inspect the four records, then `python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Ecology.MineralResources.Reports` to check projections.
