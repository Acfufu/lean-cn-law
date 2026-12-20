---

## Film Industry Promotion Law · Chapter V penalty bands

The [PRC Film Industry Promotion Law](http://www.npc.gov.cn/npc/c2/c12435/201905/t20190521_274572.html)
(`cn_04_062`) was adopted on 2016-11-07 by the 24th session of the Standing Committee of the
12th National People's Congress and took effect on 2017-03-01 under Article 60. It has not been
amended. The [new module](../../../../CnLaw/Semantics/Administrative/FilmIndustry/Penalties.lean)
uses `CnLaw.Semantics.FilmIndustry`. Illegal gains and fines are integer fen, and both endpoints
of every range are included. Each query checks the ordinary fine amount of one provision, given
illegal gains and the proposed fine.

| Provision | Test and limits | Theorems |
|---|---|---|
| Band selection | The multiplier band applies at or above the threshold and the flat band below it. | `CnLaw.Semantics.FilmIndustry.admissible_iff` |
| Flat fines | An optional band with a zero floor requires only the ceiling check. A mandatory band requires both bounds. | `CnLaw.Semantics.FilmIndustry.flatAllows_of_floor_zero_of_optional`, `CnLaw.Semantics.FilmIndustry.flatAllows_mandatory` |
| Threshold | When the multiplier floor at the threshold equals the flat ceiling and both ranges are valid, that amount meets both tests. With a positive threshold and minimum multiplier it is the only common amount. | `CnLaw.Semantics.FilmIndustry.overlap_at_threshold`, `CnLaw.Semantics.FilmIndustry.overlap_unique` |
| Art. 47 | Gains of at least CNY 50,000: a fine of 5 to 10 times the gains. No gains or less than CNY 50,000: a discretionary fine of up to CNY 250,000. At the threshold, 5 times equals the flat ceiling exactly. | `art47_tier_iff`, `film_art47_expected_iff` |
| Art. 48 | The two listed cases (unlawful transfer of licences; obtaining them by deception or bribery) carry the same 5–10 times / CNY 250,000 ceiling band as Art. 47. | `film_art48_expected_iff` |
| Art. 49 | Gains of at least CNY 50,000: a fine of 10 to 20 times the gains. Less than CNY 50,000 or no gains: a discretionary fine of up to CNY 500,000. At the threshold, 10 times equals the flat ceiling. | `art49_tier_iff`, `film_art49_expected_iff` |
| Art. 50 | Gains of at least CNY 50,000: a fine of 3 to 5 times the gains. Less than CNY 50,000 or no gains: a discretionary fine of up to CNY 150,000. At the threshold, 3 times equals the flat ceiling. | `art50_tier_iff`, `film_art50_expected_iff` |
| Art. 51(1) | A fine of CNY 50,000 to 500,000; gains of at least CNY 500,000: a fine of 1 to 5 times the gains. The flat fine is mandatory, so zero is never permitted. | `art51_tier_iff` |
| Art. 51(1), threshold | At gains of exactly CNY 500,000, both clauses literally allow CNY 500,000: the flat ceiling coincides with the multiplier floor, and their intersection is that single amount. | `art51_overlap_at_threshold`, `art51_overlap_unique` |
| Art. 51(1), readings | The flat clause has no "less than CNY 500,000" qualifier. `art51Model` binds the replacement and cumulative readings to Article 51(1). They disagree at gains of CNY 1,000,000 and a proposed fine of CNY 1,000,000; above CNY 500,000 gains, the cumulative reading admits no fine at all. | `art51_model_readings`, `cumulative_imp_admissible`, `art51_readings_diverge`, `art51_cumulative_unsatisfiable` |
| Art. 51(2), warning | Screening an advertisement after the announced start and before the end calls for a warning and an order to correct, regardless of seriousness. | `ad_warning_iff`, `film_ad_warning_expected` |
| Art. 51(2), fine | A fine additionally requires serious circumstances; seriousness cannot cure a missing advertisement violation. If none of the four facts is negated and any is unknown, the fine remains undetermined. | `ad_fine_iff`, `ad_fine_requires_warning`, `film_ad_fine_expected` |
| Art. 51(2), backfill | Existing fixed-band proof: when serious, the fine is CNY 10,000 to 50,000, and zero counts as a required but omitted fine. | `admissible_iff`, `edges1` in `CnLaw.Semantics.FixedFine.CinemaAds` of the [existing proofs](../../../../CnLaw/Semantics/Administrative/FixedFines/Administrative.lean) from [#1771](https://github.com/lean-cn-law/lean-cn-law/pull/1771) |
| Art. 52 | Unauthorised organisation of a foreign film festival by an entity, and unauthorised organisation or submission by an individual, both carry the 5–10 times / CNY 250,000 ceiling band; serious cases add five-year bans whose objects differ between the two paragraphs. Paragraph 1 is the primary source and paragraph 2 is a related provision. | `film_art52_expected_iff` |
| Art. 49(3) with Art. 52(2) | An individual submitting an unlicensed film to a festival may fall under both. The multiplier ranges meet only at 10 times; below CNY 50,000, the Art. 52 flat range is wholly contained in the Art. 49 range. | `art49_art52_multiplier_touch`, `art49_art52_flat_nested` |

The four fine bands and the advertising conditions have anonymous Lean `example` checks. Under the cumulative reading, a single amount must meet both applicable ranges. The model does not add two fines.

**Boundary examples**　Art. 47: at gains of CNY 50,000, both CNY 250,000 (5 times) and CNY 500,000
(10 times) are allowed but CNY 249,999.99 is not; below CNY 50,000, amounts from zero (no
additional fine) through CNY 250,000 are allowed. Art. 51(1): below CNY 500,000 gains, the flat
fine runs from CNY 50,000 to 500,000 and zero is not allowed; at gains of CNY 1,000,000, the replacement
reading allows CNY 1,000,000 to 5,000,000. The cumulative reading allows no single fine. Art. 51(2): with the advertisement violation established but
seriousness undetermined, the warning is established and the fine remains undetermined.

**Review limits**　This topic checks only ordinary fine amounts. It does not cover suppression,
confiscation of films and gains, licence revocation, cancellation of approvals or certificates,
suspension of business, five-year disqualification, aggravated punishment, or procedure. Articles
47, 48 and 52 share one band; Article 52 also distinguishes entities from individuals and has its
own five-year bans, none of which is decided here. The two readings of Article 51(1) merely present
a textual disagreement. Neither is claimed to be authoritative, and no set-off between the two fines
is decided; legal review must classify the question as `interpretiveGap`, `legislativeDefect` or
`constructiveLeave`. The quoted provisions were compared word by word with the official text and
the repository mirror, with no variants found.

The [public screening review topic](film-screening-review.md) covers Articles 17–19.
This topic covers only the penalties in Articles 47–52, so the two topics share no articles.
It also registers the two existing fixed-band fine theorems for Article 51(2) listed above.
