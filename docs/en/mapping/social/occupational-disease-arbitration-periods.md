## Occupational Disease Prevention Law Article 49: arbitration award caps and conditional suit-window arithmetic (`CnLaw/Semantics/Social/OccupationalDisease/ProcedurePeriods.lean`)

Module `CnLaw.Semantics.Social.OccupationalDisease.ProcedurePeriods`, namespace `CnLaw.Semantics.OccupationalDiseaseProcedure`.

Corpus basis (`corpus/national/cn_06_015/articles/第049条.md` and `corpus/labor_arbitration_law.md`):

- Occupational Disease Prevention Law (amended 2018-12-29, national skeleton `cn_06_015`) Article 49: where a dispute over the employment relationship, job, post or time on the job arises while confirming occupational history during diagnosis or appraisal, either party may apply for labour arbitration; the commission **shall accept and render an award within thirty days** (paragraph 1, with no extension clause); a worker dissatisfied with the award sues "in accordance with law" (paragraph 3); an employer dissatisfied with the award sues **within fifteen days of the day the diagnosis or appraisal procedure ends** (paragraph 4).
- Labour Dispute Mediation and Arbitration Law (in force 2008-05-01, national skeleton `cn_09_007`) Article 43(1): the tribunal **finishes within forty-five days** of acceptance; where the case is complex, the period may be extended with the chair's approval and written notice by **no more than fifteen days** (giving a cap of `45 + k` days with `k ≤ 15`, sixty days at most); **where no award is made in time, either party may sue on the labour dispute**.
- Article 50 of the same law: a party dissatisfied with an award **other than a final award under Article 47** may sue **within fifteen days of receiving the award**.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Article 49(1): thirty-day upper limit with no extension | `awardMaxOccupational`, `awardOccupationalModel` | — |
| Article 43(1): forty-five-day plain cap and `45 + k` extended cap (`k ≤ 15`, max 60 days) | `awardMaxGeneralPlain`, `awardMaxGeneralExtended`, `awardMaxGeneralWithExtension`, `awardGeneralModel` | — |
| Joint satisfiability: both caps are upper limits, so any award on day `d ≤ 30` satisfies both (including any approved extension `k ≤ 15`) | `awardMaxOccupational`, `awardMaxGeneralPlain`, `awardMaxGeneralWithExtension` | `both_caps_jointly_satisfiable`, `both_caps_jointly_satisfiable_with_extension` |
| Conditional divergence band: assuming both rules apply from the same start day, days 31–45 (or 31–`(45 + k)` for an approved `k`-day extension) exceed Art. 49 while remaining within Art. 43 | `awardMaxOccupational`, `awardMaxGeneralPlain`, `awardMaxGeneralWithExtension` | `award_day_in_divergence_band`, `award_day_in_extended_divergence_band`, `award_cap_boundaries` |
| Overdue-outlet precondition: requires `awardRendered = false` ("no award yet rendered") plus elapsed days exceeding the cap | `outletAtGeneralLimit`, `outletAtOccupationalLimit`, `outletGeneralModel`, `outletOccupationalModel` | `outlet_requires_no_award` |
| When no award is rendered and no extension applies, anchoring at 30 vs. 45 days disagrees on days 31–45 and agrees from day 46 onward | `outletAtGeneralLimit`, `outletAtOccupationalLimit` | `outlet_readings_disagree` |
| Full iff characterization of the employer window `[e, e + 15]` (covering all interior days and closure bounds) | `employerWindowOpen`, `employerWindowModel` | `employer_window_open_iff`, `employer_window_closed_iff` |
| Full iff characterization of the worker window `[s, s + 15]` for non-Article 47 awards (covering all interior days such as `s + 7`) | `workerWindowOpen`, `workerWindowModel` | `worker_window_open_iff`, `worker_window_closed_iff` |
| Conditional disjointness: assuming `e + 15 < s`, day `s` falls outside the employer window and the two intervals do not overlap | `workerWindowOpen`, `employerWindowOpen` | `employer_window_closed_at_service`, `windows_disjoint_at_service` |
| Integer assignment witnesses: `e = 0, s = 16` separates endpoints and interior days; `e = 0, s = 15` overlaps on day 15 | `employerWindowOpen`, `workerWindowOpen` | `window_spacing_witness` |
| Shifting the anchor and filing day together by `k` leaves the window state unchanged | `employerWindowOpen` | `employer_window_shifts` |

**First comparison: joint satisfiability and divergence band.** Assuming both provisions apply from the same acceptance day, Article 49(1)'s thirty days and Article 43(1)'s forty-five days (or `45 + k` days with approved extension `k ≤ 15`, capped at sixty) are both **upper limits**, not lower limits. Consequently, any award rendered on or before day 30 satisfies both limits simultaneously; the provisions do not make joint compliance impossible and do not entail that Article 49 must be amended to 45 days. Rather, the two caps diverge on days 31–45 (or 31–`(45 + k)` where a `k`-day extension is approved — e.g., when `k = 5`, day 51 already exceeds the limit). The overdue litigation outlet explicitly requires that no award has been rendered (`awardRendered = false`); once an award is made, the overdue outlet does not open regardless of elapsed days.

**Second comparison: conditional window arithmetic.** Article 49(4) anchors the employer's fifteen-day suit window at the end of the diagnosis or appraisal procedure, whereas Article 49(3) read with Article 50 (for non-Article 47 awards) anchors the worker's fifteen-day window at receipt of the award. This module establishes only conditional interval arithmetic: **if** `e + 15 < s`, then the two closed intervals are disjoint; if `e = 0, s = 15`, they intersect at day 15. The integer assignments do not claim that `e + 15 < s` occurs in practice or reflects verified case timelines.

**Model boundary and calendar simplification**: days are non-negative integer offsets with the anchor event as day 0 (so the closed interval `[a, a + 15]` contains 16 integer points, distinct from the statutory 15-day duration); Civil Procedure Law Article 85 rules (excluding the start day, holiday rollovers, suspension and interruption) are explicitly excluded. The model does not decide when a procedure ends in practice, which period governs under lex specialis, or whether statutory differences are deliberate; whether "in accordance with law" points to other rules is left to legal review. Neither structure is registered as a legislative defect.

## Overlap and coverage

- `Procedural/LaborArbitration/Period.lean` covers Article 43's own forty-five days, variable approved extension (`k ≤ 15`) and restart rules; it does not compare Article 43 with Article 49's thirty-day cap or compare the two suit-window anchors.
- The modules under `Social/LaborDisputes/` cover parties, venue and payment orders under judicial interpretations and do not touch this article.
- `Social/CareAndAccess/Work.lean` and `Social/OccupationalDisease/{Diagnosis,DiagnosisEvidence,PreventionDiagnosis}.lean` cover Articles 5, 6, 17, 26, 33, 35, 37, 43, 44, 46–48, 52, 55–56, 58–61, 74, 77 and 80–81 of `cn_06_015`; this topic adds Article 49.
- **Comparison with prior screening ledger**: `reports/national_300_semantic_audit/all_screened.jsonl` entry `e6d07e8f2754` previously rejected the unconditional claim that the employer's 15-day suit period can expire before an award is made (noting that before an award exists there is no award to challenge and diagnosis relies on the arbitration outcome). Adopting that boundary, this topic makes no reachability assertion for `e + 15 < s` and restricts itself strictly to conditional interval arithmetic.

## Re-verification

```sh
lake env lean CnLaw/Semantics/Social/OccupationalDisease/ProcedurePeriods.lean
python scripts/semantic_coverage.py --law-id cn_06_015
python scripts/verify_all.py --stage topic --base origin/main
python scripts/check_semantics_conformance.py --base origin/main
```
