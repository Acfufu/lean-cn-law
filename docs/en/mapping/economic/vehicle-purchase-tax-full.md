---

## Vehicle Purchase Tax Law · Rate, FX Conversion, Exemptions, Refunds and Administration (Whole-Law Completion)

[PRC Vehicle Purchase Tax Law](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193038/content.html) (adopted 29 December 2018, effective 1 July 2019, `cn_05_054`).
Module `CnLaw.Semantics.Economic.Taxation.VehiclePurchaseTaxRateReliefAndAdmin`, namespace `CnLaw.Semantics.Economic.Taxation.VehiclePurchaseTaxRateReliefAndAdmin`.

Building on sibling modules `VehicleAcquisitionFiling` (Arts. 1, 3, 11, 12, 13(1)) and `VehiclePurchaseTaxBase` (Arts. 2, 6, 7) in the canonical directory `CnLaw/Semantics/Economic/Taxation/`, this module completes three-valued (`FactStatus`) executable models, exact rational and Gregorian calendar arithmetic, universal boundary theorems, and clause-level NormVerify projections for Articles 4, 5, 8, 9, 10, 13(2), and 14–19, delivering 19/19 whole-law coverage.

| Provision | Rule scope and key boundaries | Public theorems |
| --- | --- | --- |
| Arts. 4, 5 | Sets the flat 10% tax rate and computes tax payable as tax base times rate in exact tenths of a fen; when chained with Art. 6 `taxBase6`, missing tax-base cases fail closed to `none` instead of silently computing zero tax. | `art4_and_art5_exact_ten_percent`, `art5_from_art6_fail_closed_and_exact` |
| Art. 8 | Converts foreign-currency vehicle prices into RMB using the central parity rate on the filing date as an exact positive rational; zero or non-positive rate numerator/denominator remains undetermined and yields no monetary output. | `art8_fx_conversion_characterization` |
| Art. 9(1) | Enumerates the five statutory exemption categories (diplomatic/international-organization self-use vehicles, PLA and PAP equipment-order vehicles, national fire-rescue vehicles bearing special emergency plates, fixed-equipment non-transport special-operation vehicles, and urban public transit buses/trolleybuses), requiring both category membership and statutory qualifiers. | `art9_para1_exempt_iff` |
| Art. 9(2) | Vests sole authority in the State Council to prescribe tax reductions or additional exemptions based on national economic and social development needs, subject to filing with the NPC Standing Committee; separates authorization from filing compliance. | `art9_para2_full_characterization` |
| Art. 10 | Assigns collection responsibility exclusively to tax authorities and excludes unauthorized organs. | `art10_collection_exclusive_iff` |
| Art. 13(2) | Requires traffic management authorities of public security organs to verify vehicle registration details against tax-paid or tax-exempt electronic data provided by tax authorities before registering; either tax-paid or tax-exempt data suffices, while absence of both bars registration. | `art13_para2_registration_iff`, `art13_para2_exempt_path_and_missing_info_bar` |
| Art. 14 | Triggers recapture tax before transfer or change registration when an exempt or reduced-tax vehicle ceases to qualify; reduces the initially declared tax base by 10% per completed Gregorian calendar year (with Feb 29 leap-day clamping via `Ymd`), reaching zero at 10 full years and failing closed on invalid or reversed dates. | `art14_recapture_characterization`, `art14_annual_reduction_bounds_and_monotone`, `art14_calendar_leap_and_invalid_boundaries` |
| Art. 15 | Permits taxpayers who return a previously taxed vehicle to its manufacturer or seller to apply for a refund; reduces the paid tax by 10% per completed Gregorian calendar year from payment date to refund-application date, reaching zero at 10 full years. | `art15_refund_characterization` |
| Art. 16 | Requires tax, public security, commerce, customs, industry and information technology, and other relevant departments to establish information-sharing/cooperation mechanisms and timely exchange data while preserving the open-ended statutory phrasing. | `art16_cooperation_iff` |
| Art. 17 | Requires collection administration to comply conjunctively with both this Law and the Tax Collection Administration Law. | `art17_dual_statute_administration_iff` |
| Art. 18 | Triggers statutory legal liability under the Tax Collection Administration Law and relevant laws when taxpayers, tax authorities, or their staff violate this Law. | `art18_liability_triggered_iff` |
| Art. 19 | Establishes entry into force on 1 July 2019 and simultaneous repeal of the 22 October 2000 Interim Regulations, proving exact Gregorian calendar boundaries for 30 June 2019, 1 July 2019, and invalid dates. | `art19_in_force_characterization`, `art19_effective_day_boundaries` |

### Whole-law article-level NormVerify verification summary

All 19 articles (21 paragraphs, 26 extracted norm records) are wired under the authoritative adoption edition `2018-12-29` via `scripts/norm_verify_registrations/cn_05_054.json` and generated verification leaf `CnLaw/Generated/Economic/S054/NormVerify.lean`:

- **Full verbatim text mapping and record projection**: 100% of material characters across all 19 articles are mapped; 25 of 26 structured norm records pass independent typed `@[norm_projection]` checks, while 1 upstream record with a modality defect is intentionally left unprojected.
- **Complete status vs. upstream fidelity ceilings**: 15 articles (Arts. 1–5, 7–8, 11, 13–19) reach `complete` status; 4 articles (Arts. 6, 9, 10, 12) remain honestly `partial` at exact upstream `CnLawNational.N.Economic.S054` ceilings—Art. 6 omits the introductory lead-in and item numbers from `S054` quotes, Art. 9(1) truncates printed items `(一)`–`(五)` after the colon, Art. 12 omits Sentence 1 (tax-point timing), and Art. 10 (`i_10[0]`) assigns permissive `.power` modality to mandatory collection duty text (`负责征收`) without a permissive cue, so Art. 10 keeps a 100% verbatim lexical mapping without forging a projection.

### How prior payments affect recapture and refunds

[Vehicle Purchase Tax Law](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193038/content.html), Arts. 4, 5, 14 and 15, and [MOF and STA Announcement No. 71 of 2019](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5194873/content.html), items 7–9, took effect on 1 July 2019. The announcement supplies the credit for prior payments, both zero floors and the recapture dates. The six existing projections verify the statute alone.

| Provision | [Proofs](../../../../CnLaw/Semantics/Economic/Taxation/VehiclePurchaseTaxRateReliefAndAdmin.lean#L1138) | Result |
| --- | --- | --- |
| Arts. 4 and 5 | `recapture_gross_scale`, `recapture_net_exact` | Applying 10% to the adjusted base in tenths of a fen gives hundredths of a fen. Subtract 100 times the payment in fen and floor at zero. |
| Art. 14, both sentences | `recapture_positive_iff`, `unknown_credit_consensus` | After relief ends, count full years y from the initial declaration. For initial base B and payment P in fen, recapture is positive exactly when B × (10 − min(10,y)) exceeds 100P. An unknown payment yields an amount only if every possible payment gives the same result. |
| Art. 15, both sentences | `paid_tax_opposite_effects`, `refund_zero_vs_unverified` | Returning a taxed vehicle to its manufacturer or seller permits an application to the competent tax authority. Each additional fen paid adds (10 − min(10,y)) tenths of a fen to the refund, counting full years from payment to application. After ten years an eligible claim yields zero. An unverified recipient leaves eligibility open. |
| Art. 15, second sentence | `refund_unknown_amount_iff` | All positive whole-fen payments give the same definite refund exactly when taxation and return to the manufacturer or seller are confirmed and the valid interval from payment to application spans at least ten full years. That refund is zero. |

For a base of 10001 fen declared on 1 March 2021 and relief ending on 1 March 2022, a prior payment of 900 fen leaves 9 hundredths of a fen due. Ending relief one day earlier leaves 10010 hundredths. At the anniversary a payment of 901 fen clears the balance. In a separate return case, payment of 901 fen yields 8109 tenths of a fen after one full year. The cases are independent.

Verify completed relief procedures, the transferee on transfer or the owner otherwise, and the date of transfer or other disqualifying event externally. Payment must precede transfer or change registration. Simultaneous payment fails that test and unknown order remains open. Timing does not cancel the balance. Invalid or reversed dates yield no amount. The existing calendar anniversary convention applies. Collection rounding, approval and dispute remedies remain outside scope. Run from the repository root to inspect the text and compile both boundary tests.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_05_054 --articles 4 5 14 15
lake env lean CnLaw/Semantics/Economic/Taxation/VehiclePurchaseTaxRateReliefAndAdmin.lean
```
