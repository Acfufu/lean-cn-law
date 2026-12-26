## Administrative Litigation Law Articles 81, 83 and 88: start points, calendar deadlines and extension guards

Module `CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialDeadlines`, namespace `CnLaw.Semantics.AdministrativeLitigation.TrialDeadlines`.

[Administrative Litigation Law official text, revised 27 June 2017, in force 1 July 2017](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_ba3b20d736d14aeeb1ace665f0f51a21.html) · Repository corpus: [Article 81](../../../../corpus/national/cn_09_002/articles/第081条.md) · [Article 83](../../../../corpus/national/cn_09_002/articles/第083条.md) · [Article 88](../../../../corpus/national/cn_09_002/articles/第088条.md) · [Lean module](../../../../CnLaw/Semantics/Procedural/AdministrativeLitigation/TrialDeadlines.lean)

- Article 81: a first-instance judgment within **six months** of **case registration**; where special circumstances require more time, the **higher people's court** approves, and for a higher people's court's own first-instance case, the **Supreme People's Court** approves.
- Article 83: summary procedure, a single judge, concluded within **forty-five days** of **case registration**.
- Article 88: an appeal decided within **three months** of **receipt of the appeal petition**, with the same approving authorities as Article 81.

The module uses a mutually exclusive `TrialTrack` enum for ordinary first instance, summary first instance, and appeal, and computes exact Gregorian calendar expiries via `CnLaw.Kernel.TimePeriod` (with no 30-day month approximation). It checks statutory prerequisites and calendar deadlines only; it does not decide whether special circumstances exist, whether approval was actually granted, or holiday/exclusion adjustments routed to the Civil Procedure Law by Article 101.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Articles 81, 83, 88: mutually exclusive tracks, start dates and exact Gregorian deadlines (6 months, 45 days, 3 months) | `TrialTrack`, `startDate`, `statutoryDuration`, `statutoryDeadline?`, `deadlineModel` | `statutory_deadline_equations` |
| Strict calendar ordering from any valid shared start date: 45 days < 3 months < 6 months | `statutoryDeadline?` | `lengths_ordered_calendar` |
| Calendar coincidence between first instance and appeal occurs at 89 or 92 days apart, not a fixed 90 days | `statutoryDeadline?` | `calendar_coincidence_not_fixed_90_days` |
| Moving appeal receipt leaves ordinary and summary first-instance deadlines untouched while advancing appeal expiry | `statutoryDeadline?` | `appeal_start_does_not_move_first` |
| Articles 81 and 88 provide an extension clause; Article 83 does not | `extendable`, `extensionModel` | `summary_not_extendable`, `others_extendable` |
| Summary procedure rejects any positive extension at the calculation entry (`none`), keeping 45 days when zero | `approvedExtendedDeadline?`, `extensionDaysModel` | `summary_has_no_extension` |
| Any positive extension without established superior-court approval is rejected (`none`) | `approvedExtendedDeadline?` | `unapproved_extension_rejected` |
| With approval, ordinary first instance and appeal shift from their own calendar expiries while keeping their own start dates | `approvedExtendedDeadline?` | `approved_extension_eq_and_keeps_start` |
| Assuming superior-court approval is obtained, Articles 81 and 88 state no numeric cap on extension count or total length | `approvedExtendedDeadline?` | `approved_extensions_have_no_statutory_cap` |

**Three structural points**: first, start points are separated — ordinary and summary first instance run from case registration while appeal runs from receipt of the appeal petition (`appeal_start_does_not_move_first`), and `calendar_coincidence_not_fixed_90_days` shows with real calendar dates (10 March vs 10 June 2026 expiring together on 10 September at 92 days apart, and 10 February vs 10 May expiring on 10 August at 89 days apart) that coincidence is governed by calendar months rather than a fixed 90-day offset.
Second, `approvedExtendedDeadline?` cleanly separates statutory extendability, the external court-approval fact (`FactStatus`), and extension-day arithmetic: `unapproved_extension_rejected` proves unapproved positive extensions return `none`, and `approved_extensions_have_no_statutory_cap` establishes only that the statutory text omits a numeric cap when approval is assumed, without claiming courts must grant extensions.
Third, Article 83 carries no extension clause: `summary_has_no_extension` proves `extendable` is false and every positive extension on the summary track returns `none` at the calculation entry (conversion from summary to ordinary procedure under Article 84 is modeled separately in `SummaryTrack.lean`).

**Model boundary**: dates use exact proleptic Gregorian `Ymd` (`none` for invalid dates; month additions clamp to month-end). The module does not decide whether special circumstances exist or whether approval was granted, and does not cover holiday rollovers or period exclusions routed to the Civil Procedure Law by Article 101.

## Overlap and coverage

- The module explicitly imports `CnLaw.Semantics.Procedural.AdministrativeLitigation.SummaryTrack`, building on its Article 83 single-judge and 45-day model to add cross-track calendar comparison and extension guards without duplicating Articles 82 or 84.
- `FilingReview.lean` covers Articles 44, 45 and 49–52 on filing and registration, not trial deadlines.
- Coverage shard `data/semantic_coverage/administrative-litigation-trial-deadlines.json` registers Articles 81 and 88 plus the Article 83 extension-guard comparison theorems, alongside NormVerify projections for Articles 81 and 88 (Article 83's projection remains in `SummaryTrack.lean`).

## Re-verification

```sh
lake build CnLaw.Semantics.Procedural.AdministrativeLitigation.TrialDeadlines
python scripts/semantic_coverage.py --law-id cn_09_002
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
python scripts/theorem_map_build.py --check-topic --base origin/main
```
