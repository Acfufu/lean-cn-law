## Abuse of dominance and merger review: which conditions change the outcome?

Module `CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview`, namespace `CnLaw.Semantics.Economic.MarketRegulation.AbuseAndConcentrationReview`.

The Anti-Monopoly Law of the People's Republic of China (cn_05_041) was adopted on 2007-08-30, amended on 2022-06-24 and took effect on 2022-08-01, with 70 articles in force.
This topic batches chapter III on abuse of market dominance (articles 22-24) and chapter IV on undertaking concentration (articles 25-38) in the existing canonical directory CnLaw/Semantics/Economic/MarketRegulation.
Article 26 on prior filing is already registered by the sibling ConcentrationFiling module and is therefore not duplicated; article 37 on building a classified review regime is a programmatic provision and has no standalone semantic model.
Share thresholds use exact integer cross-multiplication over positive denominators; review periods count calendar days exactly as written in the statute rather than approximating calendar months or years.
Prohibitions trigger on the established prohibited fact and are never inverted; discretionary 'may' permissions and binding 'shall' duties are modelled separately; unverified facts remain undetermined.

| Article | Conditions and boundaries | Proofs |
| --- | --- | --- |
| 22 | Dominance plus a listed abuse triggers the article 22 bar directly for items (1) and (7) (no justification defense in statute) and requires no justification only for items (2)-(6); paragraph 2 preserves the same split while adding platform/algorithmic means; market dominance is a disjunction of control and entry-barrier capabilities within an externally determined relevant market. | `art22_abuse_bar_iff`, `art22_abuse_bar_negated_iff`, `art22_algorithm_bar_iff`, `art22_algorithm_bar_negated_iff`, `art22_item1_vs_item2_justification_contrast`, `art22_dominance_or_dominant`, `source_provisions_verified`, `art22_dominance_undetermined` |
| 23 | The five core statutory factors must each be taken into account; the sixth catch-all factor is an open enumeration and is not required to be established. | `art23_bases_fail_closed` |
| 24 | One-half, two-thirds and three-quarters presumptions use exact rational thresholds; below one-tenth excludes presumption only within items (2) and (3) without reverse inference, and rebuttal evidence yields an exclusion status rather than a dominance finding. | `art24_single_half_boundary`, `art24_pair_two_thirds_boundary`, `art24_triple_three_quarters_boundary`, `art24_small_share_no_reverse_inference`, `art24_rebuttal_iff`, `art24_small_share_undetermined_when_not_below` |
| 25 | Merger, control by equity or assets, and control or decisive influence by contract are established-dominant alternatives. | `art25_concentration_iff` |
| 27 | Either 50%-or-more voting-share or asset holding route satisfies the discretionary exemption from prior filing. | `art27_half_inclusive_and_exemption`, `art27_undetermined_no_exemption_inference`, `art27_single_controller_unverified_undetermined` |
| 28 | Four named filing materials and four named application-content items are conjunctive gates; the catch-all items are open enumerations. | `art28_materials_fail_closed`, `art28_content_fail_closed` |
| 29 | Deemed-unfiled requires both incomplete materials and an overdue failure to supplement. | `art29_deemed_unfiled_iff` |
| 30 | Thirty-day preliminary review runs from receipt of complete materials; implementation is barred before decision and permitted on either clearance route. | `art30_thirty_day_window`, `art30_pre_decision_bar_iff`, `art30_clearance_iff` |
| 31 | Further review runs 90 days from the decision and, when extended upon written notice by at most 60 days, runs for a combined ceiling of 90 plus the granted extension days (up to 150 days); extension grounds are disjunctive, implementation is barred during review and permitted on overdue non-decision. | `art31_review_window`, `art31_review_window_iff`, `art31_review_window_negated_iff`, `art31_review_period_bar_iff`, `art31_extension_iff`, `art31_clearance_iff` |
| 32 | Suspension grounds are disjunctive, with both the second ground (material new facts that prevent review without verification) and the third ground (further evaluation of restrictive conditions plus the undertaking's suspension request) modeled conjunctively; the review clock resumes once suspension and removal of its cause are both established. | `art32_suspension_third_ground_conjunction`, `art32_suspension_second_ground_requires_impossibility`, `art32_clock_resumption_iff` |
| 33 | Five core merger-review factors are conjunctive considerations; the sixth catch-all factor remains an open enumeration. | `art33_factors_fail_closed` |
| 34 | The binding prohibition duty and the discretionary non-prohibition permission are separate models with distinct trigger conditions. | `art34_duty_iff`, `art34_permission_discretion` |
| 35 | Attaching restrictive conditions presupposes a non-prohibition decision and remains discretionary. | `art35_conditions_fail_closed` |
| 36 | Publication is triggered disjunctively by a prohibition decision or a decision attaching restrictive conditions; timeliness is externally determined. | `art36_publication_iff` |
| 38 | National-security review applies in parallel with concentration review and does not substitute for it. | `art38_security_review_parallel` |

### Scope and non-inferences

- Article 22 item (7) and article 33 item (6) are open enumerations requiring external determination by the enforcement authority.
- Article 24 paragraph 2 never reverse-infers a presumption from a share at or above one tenth; paragraph 3 outputs an exclusion status, not a dominance finding.
- Article 27 'may omit filing' is a discretionary permission distinct from the article 26 filing duty and the article 34 prohibition decision.
- Article 34's binding prohibition duty and proviso permission are separate outputs; proviso satisfaction does not create a duty to clear.
- Article 36 'promptly' and article 38 'relevant state provisions' are externally determined; no day count or agency is invented.
