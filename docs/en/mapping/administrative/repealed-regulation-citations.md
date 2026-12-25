## Five in-force administrative regulations still cite repealed regulations

The administrative-regulation scanner decides whether a cited regulation is repealed from the
`repealed_on` field of the repeal registry. In the pinned mirror, 80 of 99 repealed regulations have
that field empty, so they are silently skipped. This topic verifies five provisions whose **citing text
is still in force while the cited regulation has been wholly repealed**.

New module `CnLaw.Semantics.Administrative.RepealedReference.CitedRepealedRegulations`,
namespace `CnLaw.Semantics.RepealedRegulationCitations`. Pinned corpus `lexifina/china-law@8cfb75cf`
and official State Council Decree No. 747 text, as-of date 2026-12-12.

| Citing provision (in force, current edition effective date) | Cited repealed regulation (initial effective → repealed) | Repeal basis |
| --- | --- | --- |
| Urban Collective Enterprises Regulation art. 20 (2016-02-06) | Enterprise Legal Person Registration Regulation (1988-07-01 → 2022-03-01) | Market Entity Registration Regulation art. 55 (2022-03-01) |
| WEEE Recovery Regulation art. 22 (2019-03-02) | Company Registration Regulation (1994-07-01 → 2022-03-01) | Market Entity Registration Regulation art. 55 (2022-03-01) |
| Rule-Making Procedure Regulation art. 34 (2018-05-01) | Regulation Filing Regulation (2002-01-01 → 2024-11-01) | Regulation Filing Review Regulation art. 26 (2024-11-01) |
| Financial Institution Revocation Regulation art. 34 (2001-12-15) | Measures for Banning Illegal Financial Institutions and Activities (1998-07-13 → 2021-05-01) | Prevention of Illegal Fundraising Regulation art. 40 (2021-05-01) |
| Medical Malpractice Regulation art. 60(2) (2002-09-01) | Family Planning Technical Services Regulation (2001-10-01 → 2021-09-09) | State Council Decree No. 747 repeal decision (2021-09-09) |

Structure and proofs: each citing provision is modeled as a structured `RepealedCitationRecord`
binding an explicit `RepealedTargetId`, the citing edition's effective date, the target regulation's
initial effective and repeal dates, and verbatim official supporting sources for all four repeal bases.
`targetInForceOn` and `targetRepealedBy` are characterized universally by `target_in_force_iff`,
`target_repealed_iff`, and `target_in_force_and_repealed_disjoint`. `all_five_targets_repealed_by_asOf`
proves all five cited regulations are repealed by the as-of date; `five_distinct_repealed_targets`
deduplicates directly by `targetId` to prove five distinct targets; `all_five_targets_in_force_at_citing_edition`
checks both initial-effective lower bounds and repeal upper bounds at each citing edition's effective date;
and `registration_regulation_not_in_force_before_effective`, `registration_regulation_in_force_before_repeal`,
`registration_regulation_repealed_on_stop_day`, and `verdict_depends_on_date` verify the exact date boundaries.

**Nature of failure**: unlike article renumbering after a statute revision, this failure arises from
whole-instrument repeal, so there is no "point to another article of the same instrument" fix;
resolution requires redirecting to a successor regulation or amending the citing text.

The model checks only two factual questions: whether each cited regulation was in force when the
citing provision's current edition took effect, and whether it has been wholly repealed by the as-of
date. It does not decide which successor regulation applies to a case, and does not classify the defect.

## Duplication and coverage

`results/admin_regs/faults.jsonl` holds 57 `refToInactive` entries but **none of these five**:
`build_repealed_registry` accepts only repeal entries with a non-empty `repealed_on`, while these five
regulations have both `repealed_on` and `repealed_by` empty in
`corpus/catalog/admin_regulations_lock.json` (`reconciliation_reason` is `mirror_repeal_confirmed`).
This is not a one-off: only 19 of 99 repealed administrative regulations carry a repeal date. This topic
addresses whole-instrument repeal in administrative regulations and does not overlap with existing
article-renumbering modules.
