## Preschool funding, oversight and public disclosure

Module `CnLaw.Semantics.Administrative.Preschool.FiscalOversight`, namespace `CnLaw.Semantics.Administrative.Preschool.FiscalOversight`. [Source](../../../../CnLaw/Semantics/Administrative/Preschool/FiscalOversight.lean)

The [Preschool Education Law of the People's Republic of China](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html) (`cn_04_080`) was adopted and promulgated on 2024-11-08 and took effect on 2025-06-01. The excerpts match the pinned mirror `lexifina/china-law@8cfb75cf/法律/学前教育法`. On 2026-12-19 we checked the official text and the [list of laws in force as of 2026-08-28](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html). A search for subsequent decisions found no revision or repeal.

Budget entries alone cannot establish that the funding share is reasonable. Publication of an inspection report cannot establish that funding information was updated. Each row tests only the stated requirements together. It leaves compliance with the entire article and liability open.

| Article | Scope and boundary | Proofs |
| --- | --- | --- |
| 60(2) | Governments at all levels must optimize spending structure, increase funding and maintain a reasonable share of fiscal education spending at the same level. An increase cannot cure an unreasonable share. | `preschool_effort_test`, `preschool_raise_alone` |
| 61(1) | Check allocation of fiscal and expenditure responsibilities and inclusion of subsidies in both central and all local budgets. The overall arrangement need not duplicate individual entries. All three checks can pass while the share under Article 60 remains unknown. | `preschool_budget_test`, `preschool_budget_without_ratio` |
| 71(1) | Governments at or above county level and their relevant departments must establish and maintain both budget management and audit oversight systems. The first alone is insufficient. | `preschool_controls_test` |
| 72(1) | Check only periodic public release and updating of government preschool funding information by the county government's education department. The internet is one possible channel. | `preschool_notice_test` |
| 73(1) | For reports by government education inspection bodies at or above county level, check public access and periodicity separately. The model does not identify the publisher. | `preschool_report_test` |
| 74(1) | Check only inclusion of all kindergarten types in assessment and public release of results by the provincial education department. The periodicity test in Article 73 does not carry over. | `preschool_assessment_test` |
| 71–73 | County level is included. Article 72 alone leaves performance above county level undetermined. Below county or with missing level all three checks are undetermined. | `preschool_county_routes`, `preschool_level_missing` |
| 72–74 | Regular publication of inspection reports can coexist with a missed funding update and unknown disclosure of assessment results. | `preschool_disclosures_distinct` |

Use the same period and matter. An incorrect or unverified role leaves performance undetermined. Missing or conflicting evidence makes that fact unknown. Within scope, any confirmed failure defeats the combined test, all requirements confirmed give a pass, and other cases remain undetermined. Reasonableness and periodicity require external findings without a fixed percentage or day count. Transfers, cost sharing mechanisms, other information categories and the formulation of assessment standards are outside these checks.
