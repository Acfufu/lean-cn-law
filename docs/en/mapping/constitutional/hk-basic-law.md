## Formalization of the Basic Law of the Hong Kong Special Administrative Region: Constitutional Architecture, Central–HKSAR Relations, and Cross-Article Boundaries

Chapter namespace `CnLaw.Semantics.Constitutional.HongKongBasicLaw`. Module `CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLawDissolutionFunding`, namespace `CnLaw.Semantics.Constitutional.HongKongBasicLaw.DissolutionFunding`.

The [Basic Law of the Hong Kong Special Administrative Region of the People's Republic of China](https://www.npc.gov.cn/zgrdw/npc/lfzt/rlys/2008-08/21/content_1882895.htm) (`cn_02_017`) was adopted by the Third Session of the Seventh National People's Congress on 1990-04-04 and took effect on 1997-07-01, comprising 9 chapters and 160 articles. In-repo verification baselines are anchored to `CnLawNational/N/Constitutional/S017/Part001–002.lean`, skeleton `CnLawNational/S/Constitutional/S017/Part001–002.lean`, and pinned mirror index `corpus/catalog/mirror_8cfb75c.json:L4116–L4123` (`path: 法律/香港特别行政区基本法`, `articles: 160`, `sha256: 15c2d4dd8a8f02ccc984a8dcf847e5394d9c42fcbfb770d96ef6af28ff38625b`; individual articles are in `corpus/national/cn_02_017/articles/`). Section 4 provides the full 159-article / 249-quote verification receipt.

Building alongside the pre-existing Chief Executive eligibility model (`CnLaw.Semantics.Constitutional.PublicOffice.Eligibility`, already registering Article 44 in `data/semantic_coverage/public-office.json`), this topic introduces eight chapter-aligned pure-kernel Lean 4 semantic modules plus a shared technical helper module `HkBasicLawCommon.lean` under `CnLaw/Semantics/Constitutional/PublicOffice/`. Together they formalize and register all 159 previously uncovered articles (Arts. 1–43 and 45–160), bringing `cn_02_017` to 160/160 article-number registration coverage in `data/semantic_coverage/`. Registration coverage, formal theorem premises, and doctrinal legal review status are tracked separately: dual-reading candidates and interpretive boundary questions remain pending legal-expert review rather than being adjudicated by model output. All statutory calendar-month and calendar-year periods use exact Gregorian calendar arithmetic from `CnLaw.Kernel.TimePeriod`, voting quorums and supermajorities reuse `CnLaw.VotingThreshold`, monetary and percentage constraints use exact integer arithmetic (in fen or exact cross-multiplication), and external factual predicates (including Art. 53(1) acting-CE availability across the three Secretaries) use three-valued `FactStatus` so unverified facts stay `FactStatus.undetermined`, while deterministic structural path-routing selectors and counters (`Bool`/`Nat`) take pre-verified routing or numeric inputs.

### 1. Module Architecture and Article Coverage

| Module (`CnLaw.Semantics.Constitutional.PublicOffice.HkBasicLaw*`) | Articles | Key Modeled Rules | Representative Public Theorems |
| --- | --- | --- | --- |
| `GeneralAndCentralRelations` | Arts. 1–23 | Inalienable PRC status, four enumerated high-autonomy powers, executive/legislature composition, 50-year exact Gregorian span (`1997-07-01` to `2047-06-30`), five categories of preserved previous laws and two exceptions, CPG foreign affairs and defence vs. Garrison non-interference and lawful assistance requiring HKSAR request + CPG approval + CMC order, legislative filing vs. NPCSC return-power scope, Annex III dual consultation and war/emergency orders, act-of-state judicial bar and two-tier CPG–CE binding certificates, central-department/provincial non-interference with dual-approval setup and independent existing-office law compliance, and Art. 23 seven-category self-legislation duty | `art5_fifty_year_exact_boundary`, `art8_retention_blocked_by_contravention_or_amendment`, `art11_art17_return_scope_asymmetry`, `art14_request_alone_without_approval_or_order_not_compliant`, `art18_annex_amendment_requires_dual_consultation_and_scope`, `art19_act_of_state_bars_jurisdiction_and_requires_two_tier_cert`, `art22_existing_office_must_obey_hk_law_independently`, `art23_all_seven_categories_required` |
| `FundamentalRights` | Arts. 24–42 | Six permanent resident categories (7-year continuous ordinary residence, under-21 boundaries, and reading-aligned residual exclusion of categories (1)–(5) from category (6)) and non-permanent residents, Art. 24(2)(3) parent-status timing dual-candidate divergence, permanent-resident-only voting rights, nine enumerated civic/labour freedoms, personal freedom and absolute torture ban, communication privacy sole public-security/criminal-investigation legal-procedure exception, freedom to leave without special authorization covering both Hong Kong residents and non-resident valid travel document holders in Hong Kong (linked with Art. 41) subject to lawful restraint, three international covenants and two-prong legality + covenant-conformity restriction gate, New Territories indigenous rights, and non-resident rights/duties | `art24_par3_timing_divergence`, `art24_cat6_excludes_prior_five_categories`, `art24_seven_year_and_under21_boundaries`, `art26_requires_permanent_resident_status`, `art28_torture_absolutely_violates_art28`, `art30_inspection_requires_statutory_ground_and_procedure`, `art31_art41_non_resident_visitor_departure_protection`, `art39_restriction_requires_both_legality_and_covenant_conformity` |
| `ChiefExecutiveAndExecutive` | Arts. 43, 45–65 | Dual accountability to CPG and HKSAR, local selection + CPG appointment, 5-year term and single re-election cap, asset declaration to CFA Chief Justice, 13 enumerated CE powers, 3-calendar-month bill return and 1-calendar-month post-2/3-repass signature/lawful-Art.-50 rule, unified same-event Art. 49/50 joint disposition proving the once-per-term dissolution cap forces signature for arbitrary invocation status, provisional short-term appropriations capped at previous fiscal year expenditure, 3 mandatory resignation grounds, tri-state acting CE succession order and 6-calendar-month vacancy replacement with 2005 NPCSC historical domain and post-amendment deferral, ExCo mandatory consultation vs. 3 exemptions and dissent recording, ICAC/Audit independence, 15-year principal official residence threshold, 6 Government powers, DoJ prosecution independence, and 4 LegCo accountability duties | `art46_art53_replacement_term_divergence`, `art46_art53_post_amendment_defers_to_amended_method`, `art49_three_month_and_one_month_calendar_boundaries`, `art49_art50_single_dissolution_cap_forces_signature`, `art51_direct_approval_capped_at_previous_year_level`, `art53_acting_order_and_six_month_boundary`, `art61_fifteen_year_boundary` |
| `Legislature` | Arts. 66–79 | LegCo composition and exact 20% cap (`5 * exempt ≤ total`) for non-Chinese/foreign-abode permanent residents, 2-year first term vs. 4-year subsequent terms, 3-calendar-month post-dissolution re-election, LegCo President election and age-40/20-year residence qualifications, 6 President powers (government-bill agenda priority), 10 LegCo powers including 6-stage impeachment (1/4 total motion -> CFA Chief Justice independent inquiry -> committee report submitted to LegCo with sufficient evidence -> 2/3 total approval -> CPG decision), 4-factor private member's bill gate (3 prohibited domains + CE written consent for government policy), 1/2 total quorum, CE signature/promulgation effectiveness gate, speech/arrest immunities, and 7 disqualification grounds | `art67_twenty_percent_exact_boundary`, `art70_three_month_reelection_boundary`, `art73_impeachment_exact_quarter_and_two_thirds_thresholds`, `art73_impeachment_requires_committee_report_to_legco`, `art74_forbidden_domains_bar_even_with_ce_consent`, `art75_quorum_half_exact_boundary`, `art79_present_vs_total_two_thirds_separation` |
| `JudiciaryDistrictsAndCivilService` | Arts. 80–104 | Five court tiers and CFA-establishment change exception, CFA final adjudication and common-law overseas judges, independent trial and judicial immunity, jury trial principle and presumption of innocence, independent recommendation commission, asymmetric judge removal tribunals (≥ 3 local judges for ordinary judges vs. ≥ 5 local judges for CFA Chief Justice), chief judge nationality/abode rule vs. CFA-judge/High-Court-Chief-Judge LegCo endorsement and NPCSC filing, non-regression pay/pension protection in exact integer fen, non-political-power district organizations, public servant permanent-residency rule and two exceptions, seven reserved principal official ranks paired cumulatively with Art. 61, separation of foreign advisers from outside specialized/technical recruits requiring necessity and qualification, elimination of foreign privileges, and Art. 104 six-office mandatory oath | `art89_three_vs_five_tribunal_asymmetry`, `art90_non_chief_cfa_judge_exempt_from_p1_but_bound_by_p2`, `art93_below_original_standard_violates_art93`, `art61_art101_principal_official_fifteen_year_asymmetry`, `art101_outside_specialist_requires_necessity_and_qualification`, `art103_forbids_retaining_foreign_privilege`, `art104_oath_requires_lawfulness_and_both_pledges` |
| `EconomyAndFinance` | Arts. 105–123 | Expropriation real-value compensation, fiscal independence and CPG tax prohibition, balanced budget principle, independent low-tax system, HKD legal tender / HKSAR issuance authority / 100% reserve floor / statutory issuance-and-reserve system / government satisfaction and bank statutory-authority authorization, no FX control, free port and statutory tariff exception, separate customs territory ("Hong Kong, China"), 8 economic sectors with environmental regard, pre-1997-07-01 lease recognition, exact `1985-05-27`–`1997-06-30` / `2047-06-30` lease window with zero premium and exact 3% rateable-value rent (`100 * rent = 3 * rateableValue`) aligned with Art. 5, 1898 male-line rural-land frozen rent, and post-1997 non-renewable lease autonomy | `art105_under_value_compensation_violates_art105`, `art106_cpg_tax_in_hksar_prohibited`, `art111_reserve_shortfall_by_one_fen_violates_full_backing`, `art111_statutory_system_and_gov_satisfaction_required`, `art120_boundary_dates`, `art5_art121_2047_calendar_alignment`, `art122_rent_increase_violates_frozen_rent_guarantee` |
| `ShippingAviationAndSocialCulture` | Arts. 124–149 | Shipping management, "Hong Kong, China" shipping register, CPG special permission for foreign warships, civil aviation register and CPG special permission for foreign state aircraft, Mainland–HK air service consultation, CPG conclusion of Mainland-touching international ASAs, CPG-specifically-authorized HKSAR ASAs split across all three statutory paths (renewal/amendment, new agreements, and provisional arrangements strictly excluding counterparties with existing ASAs) and licensing for non-Mainland routes, education/academic autonomy, non-interference in religious affairs and lawful religious activities, professional qualification continuity and new-profession consultation, 8-sector NGO subvention continuity, three Mainland-counterpart NGO principles (non-subordination, non-interference, mutual respect), and "Hong Kong, China" international NGO relations | `art126_foreign_warship_requires_cpg_special_permission`, `art129_foreign_state_aircraft_requires_cpg_special_permission`, `art132_mainland_touching_asa_must_be_concluded_by_cpg`, `art133_mainland_route_excluded_from_hksar_asa`, `art133_provisional_excludes_existing_agreement_and_preserves_renewal`, `art141_lawful_religious_activity_cannot_be_restricted`, `art148_requires_all_three_principles` |
| `ExternalAffairsInterpretationAndAmendment` | Arts. 150–160 | HKSAR representatives in PRC diplomatic delegations, 8-field autonomous agreements under "Hong Kong, China", state-level vs. non-state-level international organizations, PRC treaty consultation vs. previously applied treaties, HKSAR passport/travel-document eligibility separated from right-of-return endorsement and immigration-control authority separated from case-level exercise, CPG approval of foreign missions and 3-tier diplomatic recognition hierarchy (unrecognized states restricted strictly to non-governmental institutions), Art. 158 NPCSC interpretation authority with 3-condition mandatory CFA referral and res judicata protection, Art. 159 NPC exclusive amendment authority / HKSAR triple-lock proposal threshold / Basic Law Committee study AND opinion submission / established-basic-policies eternity clause, and Art. 160 handover law adoption separating post-discovery permissible handling from actual procedural compliance | `art152_state_level_org_requires_cpg_channel`, `art153_prc_treaty_not_applicable_without_cpg_decision`, `art154_separates_eligibility_endorsement_and_authority_from_exercise`, `art157_unrecognized_state_cannot_set_official_or_semiofficial_mission`, `art158_mandatory_referral_and_res_judicata_guarantees`, `art159_committee_opinion_required_after_study`, `art160_separates_post_discovery_permission_from_unlawful_procedure` |

#### Can one timing test resolve both funding and re-election?

[Articles 51, 68 and 70](https://www.basiclaw.gov.hk/sc/basiclaw/chapter4.html) concern the same actual election. Assume lawful dissolution by the Chief Executive on 30 November 2024, proposed short-term funding approval on 27 February 2025 and confirmed Article 68 compliance. Under the month-end convention, elections on 26 and 28 February are both timely. Only the latter follows the proposed approval. An election on 1 March still follows it but misses the deadline. Same-day events require evidence of strict order. Verify lawful dissolution, sequence on the dissolution date, other period requirements and the applicable [Annex II](https://www.basiclaw.gov.hk/sc/basiclaw/annex2.html) procedure separately.

| Article | Scope and limits | Theorems |
| --- | --- | --- |
| 51, first sentence | Budget refusal triggers the application condition. Filing and availability of a receiving council remain separate questions. | `application_trigger_only` |
| 51, second sentence | Check inability caused by dissolution, approval before election and the previous fiscal year's expenditure standard. The existing model also requires refusal and uses a comparable spending cap. The results agree given confirmed refusal and that convention. | `funding_states`, `legacy_approval_factors`, `confirmed_refusal_agreement` |
| 51 and 70 | Missing, invalid or pre-dissolution dates leave the affected timing test open. An independently disproved requirement defeats its conjunction. | `dated_order`, `invalid_chronology`, `missing_election`, `same_day_evidence`, `election_states` |
| 51 and 70 | Even with both initial dates fixed and procedural compliance confirmed, neither result determines the other. | `no_deadline_substitute`, `no_order_substitute` |

The three quotations in this extension use the pinned edition key `1990-04-04` from the [promulgated text](https://www.basiclaw.gov.hk/sc/basiclaw/basiclaw.html) and are separate from the chapter counts below. `requestProjection` and `approvalProjection` address the two records in `i_84`. The second does not repeat budget refusal. For `electionProjection`, the actor field of `i_111` names only the Region. The Council appears in the condition and action. The projections leave open the need for refusal, the legal meaning of the spending standard, the effects of delay and whole-article verification.

### 2. Seven Pure-Kernel Cross-Article Boundaries and Dual-Reading Proofs (Pending Doctrinal Review)

All seven proofs track the statutory text and reference the relevant NPCSC interpretations (the 1999, 2005, 2011, and 2016 NPCSC interpretations are external references not yet onboarded in `corpus/`; the 1997 Decision on Art. 160 is indexed at `corpus/catalog/mirror_8cfb75c.json:L372–L379`, `sha256: a8409a5a0a1afcb5c93556379e96e0b0b1a65e2e8e9f5fbe86188ca47e4cd64c`) without hiding conflicts or pre-empting final doctrinal classification (legislative technical defect, interpretive gap, or deliberate institutional design):

1. **Art. 24(2)(3): Parent-Status Timing Substantive Divergence and Missing-Evidence Distinction for Chinese-Citizen Children Born Outside Hong Kong** (`art24_par3_timing_divergence`, `art24_par3_exact_disagreement_domain`, `art24_par3_decided_vs_missing_evidence_cases`)
   - Models both the broad literal reading (parent acquires category (1) or (2) status at any time) and the 1999-06-26 NPCSC interpretation reading (at least one parent must already satisfy (1) or (2) at the child's birth) as `.unverified` `Interpretation.Candidate` records; each candidate's `applies` guard requires its corresponding parent-qualification fact to be decided (`≠ .undetermined`). Over their common domain (both parent-qualification facts decided), `art24_par3_exact_disagreement_domain` universally proves that the two candidates yield opposite conclusions if and only if one is `.established` and the other is explicitly `.negated` (matching the three-valued business outputs), with `art24_par3_timing_divergence` witnessing non-vacuous `Interpretation.DisagreeOn` when the parent attained qualification only after birth; when birth-time qualification evidence is missing (`parentCat1Or2AtChildBirth = .undetermined`) while current qualification is established, the 1999 NPCSC candidate does not apply (so no opposite substantive conclusion is reported) and the business output `cat3Npcsc1999Standard` stays `.undetermined` without blocking independent qualification such as 7-year continuous ordinary residence under category (2); when birth-time qualification is established, both readings hold.
2. **Art. 46 vs. Art. 53(2): Replacement Chief Executive Term-Length Divergence and Post-Amendment Institutional Boundary** (`art46_art53_replacement_term_divergence`, `art46_art53_exact_disagreement_domain`, `art46_art53_post_amendment_defers_to_amended_method`)
   - Tracks the final paragraph of the 2005-04-27 NPCSC interpretation by scoping the dual-candidate comparison (`literal full-5-year (60-month)` vs. `2005 NPCSC remainder-term`) to the pre-2007 unamended five-year Election Committee regime, proving non-vacuous `Interpretation.DisagreeOn` and its exact disagreement domain; once the selection method is amended post-2007 without an explicit amended-method term input, the old remainder rule returns `none` (pending review) without asserting that the amended method necessarily prescribes a different month count.
3. **Art. 49 vs. Art. 50(2): Same-Event Joint Disposition, Full Universal Binding, and Single-Dissolution-Per-Term Signature Lock** (`art49And50JointDisposition`, `art49_art50_single_dissolution_cap_forces_signature`, `art49_art50_joint_cap_and_lawful_contrasts`, `art49_art50_joint_full_tristate_spec`)
   - Wires Art. 50's full dissolution legality (substantive grounds, failed consultation, prior Executive Council consultation, and once-per-term cap) directly into Art. 49 on a single shared event record: `art49_art50_joint_full_tristate_spec` universally proves both projections match the standalone outputs from raw fields and that for any repassed, unsigned, invoked-dissolution case, joint compliance equals the complete three-valued Art. 50 qualification (including `.undetermined`). Once the Chief Executive has exhausted the once-per-term LegCo dissolution cap and LegCo re-passes a returned bill by a 2/3 majority of all members, **for arbitrary Art. 50 invocation status** (claimed, unclaimed, or undetermined), joint post-repass compliance holds if and only if the Chief Executive signs and promulgates the bill within one calendar month, while preserving first lawful dissolution and timely-signature contrasts. Mandatory resignation if a newly elected LegCo after dissolution again re-passes the disputed bill by 2/3 and the CE still refuses to sign is governed separately by Art. 52(2).
4. **Art. 11(2) vs. Art. 17(3): Scope Asymmetry Between General Non-Contravention and NPCSC Return Power** (`art11_art17_return_scope_asymmetry`)
   - Proves that a local law contravening a Basic Law provision solely within HKSAR autonomy violates Art. 11(2) yet falls outside Art. 17(3)'s NPCSC return power (which is textually restricted to Central-managed affairs and Central–HKSAR relations), reflecting constitutional division of review responsibilities.
5. **Art. 61 vs. Art. 101(1): Cumulative 15-Year Residence Requirement for Principal Officials** (`art61_art101_principal_official_fifteen_year_asymmetry`)
   - Proves that a Chinese citizen HK permanent resident without foreign right of abode who has 10 years (< 15) continuous ordinary residence satisfies Art. 101(1)'s standalone reserved-post nationality bar yet fails Art. 61's 15-year threshold, confirming both gates apply conjunctively.
6. **Art. 79(6)–(7) vs. Art. 73(9): Present-Member vs. Total-Member Two-Thirds Denominator Separation** (`art79_present_vs_total_two_thirds_separation`)
   - Proves that with 90 total members, 60 present (satisfying Art. 75's 45-member quorum), and 40 affirmative votes, the tally satisfies Art. 79(7)'s 2/3-of-present censure removal threshold (`40/60 = 2/3`) while failing Art. 73(9)'s 2/3-of-all-members impeachment threshold (`40/90 < 2/3`, requiring 60).
7. **Art. 5 vs. Art. 121: Exact Calendar Alignment of the 50-Year Horizon and the `2047-06-30` Lease Cap** (`art5_art121_2047_calendar_alignment`)
   - Verifies via `Ymd.addYearsClamped? 50` from `1997-07-01` -> `2047-07-01` that `2047-06-30` is simultaneously the exact final day of Art. 5's 50-year period and the maximum lease expiry date under Art. 121, while `2047-07-01` falls outside both boundaries.

### 3. Edition Binding and Isolation Notes

- **Edition Anchor and Skeleton Paragraph Alignment**: The original eight chapter modules bind `.inEdition ⟨"cn_02_017", "1997-07-01"⟩` with explicit `ArticleId.ordinary` numbers and verbatim quotations. Pre-existing `CnLaw/Semantics/Constitutional/PublicOffice/Eligibility.lean` and `data/semantic_coverage/public-office.json` (Article 44) remain untouched without duplicate shard entries. For Article 48, official text presents all 13 items in one continuous paragraph (bound here as `paragraph "1"`), whereas the auto-generated skeleton `CnLawNational/S/Constitutional/S017/Part001.lean` places items (4)–(13) under `paragraph "2"` due to source newline segmentation; both correspond to the same complete 13-item statutory text.
- **Annexes and Pending Doctrinal Review Notes**: This topic covers Articles 1–160 of the main statutory text; Annexes I and II (as amended in 2010 and revised in 2021) and Annex III addition/deletion decisions are noted in the relevant `scopeNote` boundaries as companion instruments. Doctrinal questions concerning whether Art. 48(11) ("security and vital public interests") is conjunctive or disjunctive and how Art. 121 (3% rateable-value rent) interacts with Art. 122 (frozen rent for eligible New Territories rural/small-house leases) are flagged for legal-expert review rather than adjudicated by isolated model outputs.

### 4. Full 159-Article / 249-Quote In-Repo Verification Concordance Receipt

Programmatic extraction across the original 9 `.lean` files under `CnLaw/Semantics/Constitutional/PublicOffice/` confirms exactly **249** `.inEdition ⟨"cn_02_017", "1997-07-01"⟩` quotations spanning all 159 newly formalized articles (Art. 44 remains in existing `PublicOffice.Eligibility`). Cross-checked against in-repo `CnLawNational/N/Constitutional/S017/Part001–002.lean` and pinned mirror `corpus/catalog/mirror_8cfb75c.json:L4116–L4123` (`articles: 160`, `sha256: 15c2d4dd8a8f02ccc984a8dcf847e5394d9c42fcbfb770d96ef6af28ff38625b`), the tiered audit shows **0 textual wording mismatches and 0 mirror-only quotes**:
- Verbatim exact against `S017` `Norm.quote`: **213** (191 single `Norm.quote` + 22 multi-clause joined);
- Punctuation / split-clause normalized verbatim exact (zero wording diff): **6** (Arts. 49, 84, 85, 87, 93, 160);
- Skeleton structured-field exact or verbatim lead/clause subset in `S017`, full paragraph/enumeration anchored to pinned mirror `8cfb75cfc5` and the [NPC official page](https://www.npc.gov.cn/zgrdw/npc/lfzt/rlys/2008-08/21/content_1882895.htm): **30** (8 matched in `S017` structured fields + 22 verbatim lead/clause subsets in `S017` `Norm.quote`);
- Mirror-only with no in-repo `S017` match: **0**.

#### Per-File Quotation Breakdown (Total: 249)

| Module File | Article Scope | `.inEdition` Quotes |
| --- | --- | --- |
| `HkBasicLawCommon.lean` | Shared helpers | 0 |
| `HkBasicLawGeneralAndCentralRelations.lean` | Arts. 1–23 | 44 |
| `HkBasicLawFundamentalRights.lean` | Arts. 24–42 | 26 |
| `HkBasicLawChiefExecutiveAndExecutive.lean` | Arts. 43, 45–65 | 33 |
| `HkBasicLawLegislature.lean` | Arts. 66–79 | 18 |
| `HkBasicLawJudiciaryDistrictsAndCivilService.lean` | Arts. 80–104 | 32 |
| `HkBasicLawEconomyAndFinance.lean` | Arts. 105–123 | 30 |
| `HkBasicLawShippingAviationAndSocialCulture.lean` | Arts. 124–149 | 40 |
| `HkBasicLawExternalAffairsInterpretationAndAmendment.lean` | Arts. 150–160 | 26 |
| **Total** | **159 articles** | **249** |

#### Per-Quote Verification Receipt (249 Quotes)

> Note: The "Lean Module & Line" column below uses abbreviated filenames without the `HkBasicLaw` prefix, corresponding to `CnLaw/Semantics/Constitutional/PublicOffice/HkBasicLaw<ShortName>`.

| # | Article & Paragraph | Lean Module & Line | In-Repo `S017` Baseline | Verification Tier |
| --- | --- | --- | --- | --- |
| 1 | Art. 1 p1 | `GeneralAndCentralRelations.lean:L52` | `S017/Part001.lean:L8` (`i_0`) | Verbatim exact (in-repo N) |
| 2 | Art. 2 p1 | `GeneralAndCentralRelations.lean:L77` | `S017/Part001.lean:L9` (`i_1`) | Verbatim exact (in-repo N) |
| 3 | Art. 3 p1 | `GeneralAndCentralRelations.lean:L128` | `S017/Part001.lean:L10` (`i_2`) | Verbatim exact (in-repo N) |
| 4 | Art. 4 p1 | `GeneralAndCentralRelations.lean:L161` | `S017/Part001.lean:L11` (`i_3`) | Verbatim exact (in-repo N) |
| 5 | Art. 5 p1 | `GeneralAndCentralRelations.lean:L198` | `S017/Part001.lean:L12` (`i_4`) | Verbatim exact (in-repo N) |
| 6 | Art. 6 p1 | `GeneralAndCentralRelations.lean:L246` | `S017/Part001.lean:L13` (`i_5`) | Verbatim exact (in-repo N) |
| 7 | Art. 7 p1 | `GeneralAndCentralRelations.lean:L274` | `S017/Part001.lean:L14` (`i_6`) | Verbatim exact (in-repo N) |
| 8 | Art. 8 p1 | `GeneralAndCentralRelations.lean:L304` | `S017/Part001.lean:L15` (`i_7`) | Verbatim exact (in-repo N) |
| 9 | Art. 9 p1 | `GeneralAndCentralRelations.lean:L356` | `S017/Part001.lean:L16` (`i_8`) | Verbatim exact (in-repo N) |
| 10 | Art. 10 p1 | `GeneralAndCentralRelations.lean:L387` | `S017/Part001.lean:L17` (`i_9`) | Verbatim exact (in-repo N) |
| 11 | Art. 10 p2 | `GeneralAndCentralRelations.lean:L397` | `S017/Part001.lean:L18` (`i_10`) | Verbatim exact (in-repo N) |
| 12 | Art. 10 p3 | `GeneralAndCentralRelations.lean:L399` | `S017/Part001.lean:L19` (`i_11`) | Verbatim exact (in-repo N) |
| 13 | Art. 11 p1 | `GeneralAndCentralRelations.lean:L427` | `S017/Part001.lean:L20` (`i_12`) | Verbatim exact (in-repo N) |
| 14 | Art. 11 p2 | `GeneralAndCentralRelations.lean:L436` | `S017/Part001.lean:L21` (`i_13`) | Verbatim exact (in-repo N) |
| 15 | Art. 12 p1 | `GeneralAndCentralRelations.lean:L459` | `S017/Part001.lean:L22` (`i_14`) | Verbatim exact (in-repo N) |
| 16 | Art. 13 p1 | `GeneralAndCentralRelations.lean:L489` | `S017/Part001.lean:L23` (`i_15`) | Verbatim exact (in-repo N) |
| 17 | Art. 13 p2 | `GeneralAndCentralRelations.lean:L497` | `S017/Part001.lean:L24` (`i_16`) | Verbatim exact (in-repo N) |
| 18 | Art. 13 p3 | `GeneralAndCentralRelations.lean:L499` | `S017/Part001.lean:L25` (`i_17`) | Verbatim exact (in-repo N) |
| 19 | Art. 14 p3 | `GeneralAndCentralRelations.lean:L533` | `S017/Part001.lean:L26–L30` | Verbatim joined (in-repo N) |
| 20 | Art. 14 p1 | `GeneralAndCentralRelations.lean:L546` | `S017/Part001.lean:L26` (`i_18`) | Verbatim exact (in-repo N) |
| 21 | Art. 14 p2 | `GeneralAndCentralRelations.lean:L548` | `S017/Part001.lean:L27` (`i_19`) | Verbatim exact (in-repo N) |
| 22 | Art. 14 p4 | `GeneralAndCentralRelations.lean:L550` | `S017/Part001.lean:L29` (`i_21`) | Verbatim exact (in-repo N) |
| 23 | Art. 14 p5 | `GeneralAndCentralRelations.lean:L552` | `S017/Part001.lean:L30` (`i_22`) | Verbatim exact (in-repo N) |
| 24 | Art. 15 p1 | `GeneralAndCentralRelations.lean:L616` | `S017/Part001.lean:L31` (`i_23`) | Verbatim exact (in-repo N) |
| 25 | Art. 16 p1 | `GeneralAndCentralRelations.lean:L639` | `S017/Part001.lean:L32` (`i_24`) | Verbatim exact (in-repo N) |
| 26 | Art. 17 p3 | `GeneralAndCentralRelations.lean:L673` | `S017/Part001.lean:L33–L35` | Verbatim joined (in-repo N) |
| 27 | Art. 17 p1 | `GeneralAndCentralRelations.lean:L685` | `S017/Part001.lean:L33` (`i_25`) | Verbatim exact (in-repo N) |
| 28 | Art. 17 p2 | `GeneralAndCentralRelations.lean:L687` | `S017/Part001.lean:L33–L35` | Verbatim joined (in-repo N) |
| 29 | Art. 18 p2 | `GeneralAndCentralRelations.lean:L738` | `S017/Part001.lean:L36–L39` | Verbatim joined (in-repo N) |
| 30 | Art. 18 p1 | `GeneralAndCentralRelations.lean:L751` | `S017/Part001.lean:L36` (`i_28`) | Verbatim exact (in-repo N) |
| 31 | Art. 18 p3 | `GeneralAndCentralRelations.lean:L754` | `S017/Part001.lean:L38` (`i_30`) | Verbatim exact (in-repo N) |
| 32 | Art. 18 p4 | `GeneralAndCentralRelations.lean:L757` | `S017/Part001.lean:L39` (`i_31`) | Verbatim exact (in-repo N) |
| 33 | Art. 19 p3 | `GeneralAndCentralRelations.lean:L796` | `S017/Part001.lean:L40–L42` | Verbatim joined (in-repo N) |
| 34 | Art. 19 p1 | `GeneralAndCentralRelations.lean:L808` | `S017/Part001.lean:L40` (`i_32`) | Verbatim exact (in-repo N) |
| 35 | Art. 19 p2 | `GeneralAndCentralRelations.lean:L810` | `S017/Part001.lean:L41` (`i_33`) | Verbatim exact (in-repo N) |
| 36 | Art. 20 p1 | `GeneralAndCentralRelations.lean:L834` | `S017/Part001.lean:L43` (`i_35`) | Verbatim exact (in-repo N) |
| 37 | Art. 21 p1 | `GeneralAndCentralRelations.lean:L862` | `S017/Part001.lean:L44` (`i_36`) | Verbatim exact (in-repo N) |
| 38 | Art. 21 p2 | `GeneralAndCentralRelations.lean:L871` | `S017/Part001.lean:L45` (`i_37`) | Verbatim exact (in-repo N) |
| 39 | Art. 22 p2 | `GeneralAndCentralRelations.lean:L907` | `S017/Part001.lean:L47` (`i_39`) | Verbatim exact (in-repo N) |
| 40 | Art. 22 p1 | `GeneralAndCentralRelations.lean:L921` | `S017/Part001.lean:L46` (`i_38`) | Verbatim exact (in-repo N) |
| 41 | Art. 22 p3 | `GeneralAndCentralRelations.lean:L924` | `S017/Part001.lean:L48` (`i_40`) | Verbatim exact (in-repo N) |
| 42 | Art. 22 p4 | `GeneralAndCentralRelations.lean:L927` | `S017/Part001.lean:L49` (`i_41`) | Verbatim exact (in-repo N) |
| 43 | Art. 22 p5 | `GeneralAndCentralRelations.lean:L930` | `S017/Part001.lean:L50` (`i_42`) | Verbatim exact (in-repo N) |
| 44 | Art. 23 p1 | `GeneralAndCentralRelations.lean:L1004` | `S017/Part001.lean:L51` (`i_43`) | Verbatim exact (in-repo N) |
| 45 | Art. 24 p2 | `FundamentalRights.lean:L70` | `S017/Part001.lean:L53` (`i_45`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 46 | Art. 24 p1 | `FundamentalRights.lean:L94` | `S017/Part001.lean:L52` (`i_44`) | Verbatim exact (in-repo N) |
| 47 | Art. 24 p3 | `FundamentalRights.lean:L97` | `S017/Part001.lean:L54` (`i_46`) | Verbatim exact (in-repo N) |
| 48 | Art. 24 p4 | `FundamentalRights.lean:L100` | `S017/Part001.lean:L55` (`i_47`) | Verbatim exact (in-repo N) |
| 49 | Art. 25 p1 | `FundamentalRights.lean:L210` | `S017/Part001.lean:L56` (`i_48`) | Verbatim exact (in-repo N) |
| 50 | Art. 26 p1 | `FundamentalRights.lean:L231` | `S017/Part001.lean:L57` (`i_49`) | Verbatim exact (in-repo N) |
| 51 | Art. 27 p1 | `FundamentalRights.lean:L258` | `S017/Part001.lean:L58` (`i_50`) | Verbatim exact (in-repo N) |
| 52 | Art. 28 p2 | `FundamentalRights.lean:L315` | `S017/Part001.lean:L60` (`i_52`) | Verbatim exact (in-repo N) |
| 53 | Art. 28 p1 | `FundamentalRights.lean:L329` | `S017/Part001.lean:L59` (`i_51`) | Verbatim exact (in-repo N) |
| 54 | Art. 29 p1 | `FundamentalRights.lean:L349` | `S017/Part001.lean:L61` | Verbatim joined (in-repo N) |
| 55 | Art. 30 p1 | `FundamentalRights.lean:L374` | `S017/Part001.lean:L62` (`i_54`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 56 | Art. 31 p1 | `FundamentalRights.lean:L411` | `S017/Part001.lean:L63` | Verbatim joined (in-repo N) |
| 57 | Art. 32 p1 | `FundamentalRights.lean:L445` | `S017/Part001.lean:L64` (`i_56`) | Verbatim exact (in-repo N) |
| 58 | Art. 32 p2 | `FundamentalRights.lean:L454` | `S017/Part001.lean:L65` (`i_57`) | Verbatim exact (in-repo N) |
| 59 | Art. 33 p1 | `FundamentalRights.lean:L478` | `S017/Part001.lean:L66` (`i_58`) | Verbatim exact (in-repo N) |
| 60 | Art. 34 p1 | `FundamentalRights.lean:L500` | `S017/Part001.lean:L67` (`i_59`) | Verbatim exact (in-repo N) |
| 61 | Art. 35 p1 | `FundamentalRights.lean:L525` | `S017/Part001.lean:L68` (`i_60`) | Verbatim exact (in-repo N) |
| 62 | Art. 35 p2 | `FundamentalRights.lean:L535` | `S017/Part001.lean:L69` (`i_61`) | Verbatim exact (in-repo N) |
| 63 | Art. 36 p1 | `FundamentalRights.lean:L561` | `S017/Part001.lean:L70` | Verbatim joined (in-repo N) |
| 64 | Art. 37 p1 | `FundamentalRights.lean:L588` | `S017/Part001.lean:L71` (`i_63`) | Verbatim exact (in-repo N) |
| 65 | Art. 38 p1 | `FundamentalRights.lean:L612` | `S017/Part001.lean:L72` (`i_64`) | Verbatim exact (in-repo N) |
| 66 | Art. 39 p1 | `FundamentalRights.lean:L636` | `S017/Part001.lean:L73` (`i_65`) | Verbatim exact (in-repo N) |
| 67 | Art. 39 p2 | `FundamentalRights.lean:L659` | `S017/Part001.lean:L74` (`i_66`) | Verbatim exact (in-repo N) |
| 68 | Art. 40 p1 | `FundamentalRights.lean:L691` | `S017/Part001.lean:L75` (`i_67`) | Verbatim exact (in-repo N) |
| 69 | Art. 41 p1 | `FundamentalRights.lean:L716` | `S017/Part001.lean:L76` (`i_68`) | Verbatim exact (in-repo N) |
| 70 | Art. 42 p1 | `FundamentalRights.lean:L759` | `S017/Part001.lean:L77` (`i_69`) | Verbatim exact (in-repo N) |
| 71 | Art. 43 p2 | `ChiefExecutiveAndExecutive.lean:L50` | `S017/Part001.lean:L79` (`i_71`) | Verbatim exact (in-repo N) |
| 72 | Art. 43 p1 | `ChiefExecutiveAndExecutive.lean:L58` | `S017/Part001.lean:L78` (`i_70`) | Verbatim exact (in-repo N) |
| 73 | Art. 45 p1 | `ChiefExecutiveAndExecutive.lean:L81` | `S017/Part001.lean:L81` (`i_73`) | Verbatim exact (in-repo N) |
| 74 | Art. 45 p2 | `ChiefExecutiveAndExecutive.lean:L89` | `S017/Part001.lean:L82` (`i_74`) | Verbatim exact (in-repo N) |
| 75 | Art. 45 p3 | `ChiefExecutiveAndExecutive.lean:L92` | `S017/Part001.lean:L83` (`i_75`) | Verbatim exact (in-repo N) |
| 76 | Art. 46 p1 | `ChiefExecutiveAndExecutive.lean:L125` | `S017/Part001.lean:L84` (`i_76`) | Verbatim exact (in-repo N) |
| 77 | Art. 47 p2 | `ChiefExecutiveAndExecutive.lean:L158` | `S017/Part001.lean:L86` (`i_78`) | Verbatim exact (in-repo N) |
| 78 | Art. 47 p1 | `ChiefExecutiveAndExecutive.lean:L166` | `S017/Part001.lean:L85` (`i_77`) | Verbatim exact (in-repo N) |
| 79 | Art. 48 p1 | `ChiefExecutiveAndExecutive.lean:L196` | `S017/Part001.lean:L87` (`i_79`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 80 | Art. 49 p1 | `ChiefExecutiveAndExecutive.lean:L284` | `S017/Part001.lean:L89` (`i_81`) | Punctuation/split-normalized exact (0 wording diff) |
| 81 | Art. 50 p1 | `ChiefExecutiveAndExecutive.lean:L333` | `S017/Part001.lean:L90` (`i_82`) | Verbatim exact (in-repo N) |
| 82 | Art. 50 p2 | `ChiefExecutiveAndExecutive.lean:L345` | `S017/Part001.lean:L90–L91` | Verbatim joined (in-repo N) |
| 83 | Art. 51 p1 | `ChiefExecutiveAndExecutive.lean:L511` | `S017/Part001.lean:L92` (`i_84`) | Two sentences in one paragraph, joined verbatim |
| 84 | Art. 52 p1 | `ChiefExecutiveAndExecutive.lean:L538` | `S017/Part001.lean:L93` (`i_85`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 85 | Art. 53 p1 | `ChiefExecutiveAndExecutive.lean:L594` | `S017/Part001.lean:L94` (`i_86`) | Verbatim exact (in-repo N) |
| 86 | Art. 53 p2 | `ChiefExecutiveAndExecutive.lean:L629` | `S017/Part001.lean:L94–L95` | Verbatim joined (in-repo N) |
| 87 | Art. 54 p1 | `ChiefExecutiveAndExecutive.lean:L767` | `S017/Part001.lean:L96` (`i_88`) | Verbatim exact (in-repo N) |
| 88 | Art. 55 p1 | `ChiefExecutiveAndExecutive.lean:L793` | `S017/Part001.lean:L97–L99` | Verbatim joined (in-repo N) |
| 89 | Art. 55 p2 | `ChiefExecutiveAndExecutive.lean:L802` | `S017/Part001.lean:L98` (`i_90`) | Verbatim exact (in-repo N) |
| 90 | Art. 55 p3 | `ChiefExecutiveAndExecutive.lean:L805` | `S017/Part001.lean:L99` (`i_91`) | Verbatim exact (in-repo N) |
| 91 | Art. 56 p2 | `ChiefExecutiveAndExecutive.lean:L836` | `S017/Part001.lean:L101` (`i_93`) | Verbatim exact (in-repo N) |
| 92 | Art. 56 p1 | `ChiefExecutiveAndExecutive.lean:L847` | `S017/Part001.lean:L100` (`i_92`) | Verbatim exact (in-repo N) |
| 93 | Art. 56 p3 | `ChiefExecutiveAndExecutive.lean:L849` | `S017/Part001.lean:L102` (`i_94`) | Verbatim exact (in-repo N) |
| 94 | Art. 57 p1 | `ChiefExecutiveAndExecutive.lean:L874` | `S017/Part001.lean:L103` (`i_95`) | Verbatim exact (in-repo N) |
| 95 | Art. 58 p1 | `ChiefExecutiveAndExecutive.lean:L897` | `S017/Part001.lean:L104` (`i_96`) | Verbatim exact (in-repo N) |
| 96 | Art. 59 p1 | `ChiefExecutiveAndExecutive.lean:L921` | `S017/Part001.lean:L105` (`i_97`) | Verbatim exact (in-repo N) |
| 97 | Art. 60 p2 | `ChiefExecutiveAndExecutive.lean:L944` | `S017/Part001.lean:L107` (`i_99`) | Verbatim exact (in-repo N) |
| 98 | Art. 60 p1 | `ChiefExecutiveAndExecutive.lean:L952` | `S017/Part001.lean:L106` (`i_98`) | Verbatim exact (in-repo N) |
| 99 | Art. 61 p1 | `ChiefExecutiveAndExecutive.lean:L977` | `S017/Part001.lean:L108` (`i_100`) | Verbatim exact (in-repo N) |
| 100 | Art. 62 p1 | `ChiefExecutiveAndExecutive.lean:L1003` | `S017/Part001.lean:L109` (`i_101`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 101 | Art. 63 p1 | `ChiefExecutiveAndExecutive.lean:L1055` | `S017/Part001.lean:L110` (`i_102`) | Verbatim exact (in-repo N) |
| 102 | Art. 64 p1 | `ChiefExecutiveAndExecutive.lean:L1080` | `S017/Part001.lean:L111` (`i_103`) | Verbatim exact (in-repo N) |
| 103 | Art. 65 p1 | `ChiefExecutiveAndExecutive.lean:L1103` | `S017/Part001.lean:L112` (`i_104`) | Verbatim exact (in-repo N) |
| 104 | Art. 66 p1 | `Legislature.lean:L64` | `S017/Part001.lean:L113` (`i_105`) | Verbatim exact (in-repo N) |
| 105 | Art. 67 p1 | `Legislature.lean:L89` | `S017/Part001.lean:L114` | Verbatim joined (in-repo N) |
| 106 | Art. 68 p1 | `Legislature.lean:L116` | `S017/Part001.lean:L115` (`i_107`) | Verbatim exact (in-repo N) |
| 107 | Art. 68 p2 | `Legislature.lean:L122` | `S017/Part001.lean:L116` (`i_108`) | Verbatim exact (in-repo N) |
| 108 | Art. 68 p3 | `Legislature.lean:L125` | `S017/Part001.lean:L117` (`i_109`) | Verbatim exact (in-repo N) |
| 109 | Art. 69 p1 | `Legislature.lean:L143` | `S017/Part001.lean:L118` (`i_110`) | Verbatim exact (in-repo N) |
| 110 | Art. 70 p1 | `Legislature.lean:L175` | `S017/Part001.lean:L119` (`i_111`) | Verbatim exact (in-repo N) |
| 111 | Art. 71 p2 | `Legislature.lean:L202` | `S017/Part001.lean:L121` (`i_113`) | Verbatim exact (in-repo N) |
| 112 | Art. 71 p1 | `Legislature.lean:L211` | `S017/Part001.lean:L120` (`i_112`) | Verbatim exact (in-repo N) |
| 113 | Art. 72 p1 | `Legislature.lean:L236` | `S017/Part001.lean:L122` (`i_114`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 114 | Art. 73 p1 | `Legislature.lean:L298` | `S017/Part001.lean:L123` (`i_115`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 115 | Art. 74 p1 | `Legislature.lean:L392` | `S017/Part001.lean:L124` (`i_116`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 116 | Art. 75 p1 | `Legislature.lean:L433` | `S017/Part001.lean:L125` (`i_117`) | Verbatim exact (in-repo N) |
| 117 | Art. 75 p2 | `Legislature.lean:L445` | `S017/Part001.lean:L126` (`i_118`) | Verbatim exact (in-repo N) |
| 118 | Art. 76 p1 | `Legislature.lean:L465` | `S017/Part001.lean:L127` (`i_119`) | Verbatim exact (in-repo N) |
| 119 | Art. 77 p1 | `Legislature.lean:L489` | `S017/Part001.lean:L128` (`i_120`) | Verbatim exact (in-repo N) |
| 120 | Art. 78 p1 | `Legislature.lean:L510` | `S017/Part001.lean:L129` (`i_121`) | Verbatim exact (in-repo N) |
| 121 | Art. 79 p1 | `Legislature.lean:L537` | `S017/Part001.lean:L130` (`i_122`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 122 | Art. 80 p1 | `JudiciaryDistrictsAndCivilService.lean:L48` | `S017/Part001.lean:L131` (`i_123`) | Verbatim exact (in-repo N) |
| 123 | Art. 81 p1 | `JudiciaryDistrictsAndCivilService.lean:L71` | `S017/Part001.lean:L132–L133` | Verbatim joined (in-repo N) |
| 124 | Art. 81 p2 | `JudiciaryDistrictsAndCivilService.lean:L96` | `S017/Part001.lean:L133` (`i_125`) | Verbatim exact (in-repo N) |
| 125 | Art. 82 p1 | `JudiciaryDistrictsAndCivilService.lean:L129` | `S017/Part001.lean:L134` | Verbatim joined (in-repo N) |
| 126 | Art. 83 p1 | `JudiciaryDistrictsAndCivilService.lean:L154` | `S017/Part001.lean:L135` (`i_127`) | Verbatim exact (in-repo N) |
| 127 | Art. 84 p1 | `JudiciaryDistrictsAndCivilService.lean:L174` | `S017/Part002.lean:L8` (`i_128`) | Punctuation/split-normalized exact (0 wording diff) |
| 128 | Art. 85 p1 | `JudiciaryDistrictsAndCivilService.lean:L201` | `S017/Part002.lean:L9` (`i_129`) | Punctuation/split-normalized exact (0 wording diff) |
| 129 | Art. 86 p1 | `JudiciaryDistrictsAndCivilService.lean:L222` | `S017/Part002.lean:L10` (`i_130`) | Verbatim exact (in-repo N) |
| 130 | Art. 87 p2 | `JudiciaryDistrictsAndCivilService.lean:L244` | `S017/Part002.lean:L12` (`i_132`) | Punctuation/split-normalized exact (0 wording diff) |
| 131 | Art. 87 p1 | `JudiciaryDistrictsAndCivilService.lean:L254` | `S017/Part002.lean:L11` (`i_131`) | Verbatim exact (in-repo N) |
| 132 | Art. 88 p1 | `JudiciaryDistrictsAndCivilService.lean:L278` | `S017/Part002.lean:L13` (`i_133`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 133 | Art. 89 p1 | `JudiciaryDistrictsAndCivilService.lean:L306` | `S017/Part002.lean:L14` (`i_134`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 134 | Art. 89 p2 | `JudiciaryDistrictsAndCivilService.lean:L318` | `S017/Part002.lean:L15` (`i_135`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 135 | Art. 90 p2 | `JudiciaryDistrictsAndCivilService.lean:L350` | `S017/Part002.lean:L17` (`i_137`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 136 | Art. 90 p1 | `JudiciaryDistrictsAndCivilService.lean:L366` | `S017/Part002.lean:L16` (`i_136`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 137 | Art. 91 p1 | `JudiciaryDistrictsAndCivilService.lean:L392` | `S017/Part002.lean:L18` (`i_138`) | Verbatim exact (in-repo N) |
| 138 | Art. 92 p1 | `JudiciaryDistrictsAndCivilService.lean:L414` | `S017/Part002.lean:L19` (`i_139`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 139 | Art. 93 p1 | `JudiciaryDistrictsAndCivilService.lean:L442` | `S017/Part002.lean:L20` (`i_140`) | Punctuation/split-normalized exact (0 wording diff) |
| 140 | Art. 93 p2 | `JudiciaryDistrictsAndCivilService.lean:L454` | `S017/Part002.lean:L21` (`i_141`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 141 | Art. 94 p1 | `JudiciaryDistrictsAndCivilService.lean:L477` | `S017/Part002.lean:L22` (`i_142`) | Verbatim exact (in-repo N) |
| 142 | Art. 95 p1 | `JudiciaryDistrictsAndCivilService.lean:L501` | `S017/Part002.lean:L23` (`i_143`) | Verbatim exact (in-repo N) |
| 143 | Art. 96 p1 | `JudiciaryDistrictsAndCivilService.lean:L526` | `S017/Part002.lean:L24` (`i_144`) | Verbatim exact (in-repo N) |
| 144 | Art. 97 p1 | `JudiciaryDistrictsAndCivilService.lean:L553` | `S017/Part002.lean:L25` (`i_145`) | Verbatim exact (in-repo N) |
| 145 | Art. 98 p1 | `JudiciaryDistrictsAndCivilService.lean:L574` | `S017/Part002.lean:L26` (`i_146`) | Verbatim exact (in-repo N) |
| 146 | Art. 99 p1 | `JudiciaryDistrictsAndCivilService.lean:L598` | `S017/Part002.lean:L27` (`i_147`) | Verbatim exact (in-repo N) |
| 147 | Art. 99 p2 | `JudiciaryDistrictsAndCivilService.lean:L608` | `S017/Part002.lean:L28` (`i_148`) | Verbatim exact (in-repo N) |
| 148 | Art. 100 p1 | `JudiciaryDistrictsAndCivilService.lean:L629` | `S017/Part002.lean:L29` (`i_149`) | Verbatim exact (in-repo N) |
| 149 | Art. 101 p1 | `JudiciaryDistrictsAndCivilService.lean:L659` | `S017/Part002.lean:L30` (`i_150`) | Verbatim exact (in-repo N) |
| 150 | Art. 101 p2 | `JudiciaryDistrictsAndCivilService.lean:L687` | `S017/Part002.lean:L31` (`i_151`) | Verbatim exact (in-repo N) |
| 151 | Art. 102 p1 | `JudiciaryDistrictsAndCivilService.lean:L778` | `S017/Part002.lean:L32` (`i_152`) | Verbatim exact (in-repo N) |
| 152 | Art. 103 p1 | `JudiciaryDistrictsAndCivilService.lean:L804` | `S017/Part002.lean:L33` (`i_153`) | Verbatim exact (in-repo N) |
| 153 | Art. 104 p1 | `JudiciaryDistrictsAndCivilService.lean:L831` | `S017/Part002.lean:L34` (`i_154`) | Verbatim exact (in-repo N) |
| 154 | Art. 105 p2 | `EconomyAndFinance.lean:L53` | `S017/Part002.lean:L36` (`i_156`) | Verbatim exact (in-repo N) |
| 155 | Art. 105 p1 | `EconomyAndFinance.lean:L65` | `S017/Part002.lean:L35` (`i_155`) | Verbatim exact (in-repo N) |
| 156 | Art. 105 p3 | `EconomyAndFinance.lean:L68` | `S017/Part002.lean:L37` (`i_157`) | Verbatim exact (in-repo N) |
| 157 | Art. 106 p2 | `EconomyAndFinance.lean:L92` | `S017/Part002.lean:L39` (`i_159`) | Verbatim exact (in-repo N) |
| 158 | Art. 106 p1 | `EconomyAndFinance.lean:L100` | `S017/Part002.lean:L38` (`i_158`) | Verbatim exact (in-repo N) |
| 159 | Art. 106 p3 | `EconomyAndFinance.lean:L102` | `S017/Part002.lean:L40` (`i_160`) | Verbatim exact (in-repo N) |
| 160 | Art. 107 p1 | `EconomyAndFinance.lean:L122` | `S017/Part002.lean:L41` (`i_161`) | Verbatim exact (in-repo N) |
| 161 | Art. 108 p2 | `EconomyAndFinance.lean:L146` | `S017/Part002.lean:L43` (`i_163`) | Verbatim exact (in-repo N) |
| 162 | Art. 108 p1 | `EconomyAndFinance.lean:L154` | `S017/Part002.lean:L42` (`i_162`) | Verbatim exact (in-repo N) |
| 163 | Art. 109 p1 | `EconomyAndFinance.lean:L175` | `S017/Part002.lean:L44` (`i_164`) | Verbatim exact (in-repo N) |
| 164 | Art. 110 p2 | `EconomyAndFinance.lean:L200` | `S017/Part002.lean:L46` (`i_166`) | Verbatim exact (in-repo N) |
| 165 | Art. 110 p1 | `EconomyAndFinance.lean:L210` | `S017/Part002.lean:L45` (`i_165`) | Verbatim exact (in-repo N) |
| 166 | Art. 111 p2 | `EconomyAndFinance.lean:L245` | `S017/Part002.lean:L47–L49` | Verbatim joined (in-repo N) |
| 167 | Art. 111 p1 | `EconomyAndFinance.lean:L259` | `S017/Part002.lean:L47` (`i_167`) | Verbatim exact (in-repo N) |
| 168 | Art. 111 p3 | `EconomyAndFinance.lean:L261` | `S017/Part002.lean:L49` (`i_169`) | Verbatim exact (in-repo N) |
| 169 | Art. 112 p1 | `EconomyAndFinance.lean:L303` | `S017/Part002.lean:L50` (`i_170`) | Verbatim exact (in-repo N) |
| 170 | Art. 112 p2 | `EconomyAndFinance.lean:L311` | `S017/Part002.lean:L51` (`i_171`) | Verbatim exact (in-repo N) |
| 171 | Art. 113 p1 | `EconomyAndFinance.lean:L330` | `S017/Part002.lean:L52` (`i_172`) | Verbatim exact (in-repo N) |
| 172 | Art. 114 p1 | `EconomyAndFinance.lean:L352` | `S017/Part002.lean:L53` (`i_173`) | Verbatim exact (in-repo N) |
| 173 | Art. 115 p1 | `EconomyAndFinance.lean:L376` | `S017/Part002.lean:L54` (`i_174`) | Verbatim exact (in-repo N) |
| 174 | Art. 116 p1 | `EconomyAndFinance.lean:L401` | `S017/Part002.lean:L55` (`i_175`) | Verbatim exact (in-repo N) |
| 175 | Art. 116 p2 | `EconomyAndFinance.lean:L408` | `S017/Part002.lean:L56` (`i_176`) | Verbatim exact (in-repo N) |
| 176 | Art. 116 p3 | `EconomyAndFinance.lean:L411` | `S017/Part002.lean:L57` (`i_177`) | Verbatim exact (in-repo N) |
| 177 | Art. 117 p1 | `EconomyAndFinance.lean:L432` | `S017/Part002.lean:L58` (`i_178`) | Verbatim exact (in-repo N) |
| 178 | Art. 118 p1 | `EconomyAndFinance.lean:L453` | `S017/Part002.lean:L59` (`i_179`) | Verbatim exact (in-repo N) |
| 179 | Art. 119 p1 | `EconomyAndFinance.lean:L482` | `S017/Part002.lean:L60` (`i_180`) | Verbatim exact (in-repo N) |
| 180 | Art. 120 p1 | `EconomyAndFinance.lean:L541` | `S017/Part002.lean:L61` (`i_181`) | Verbatim exact (in-repo N) |
| 181 | Art. 121 p1 | `EconomyAndFinance.lean:L582` | `S017/Part002.lean:L62` (`i_182`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 182 | Art. 122 p1 | `EconomyAndFinance.lean:L634` | `S017/Part002.lean:L63` (`i_183`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 183 | Art. 123 p1 | `EconomyAndFinance.lean:L670` | `S017/Part002.lean:L64` (`i_184`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 184 | Art. 124 p1 | `ShippingAviationAndSocialCulture.lean:L43` | `S017/Part002.lean:L65` (`i_185`) | Verbatim exact (in-repo N) |
| 185 | Art. 124 p2 | `ShippingAviationAndSocialCulture.lean:L50` | `S017/Part002.lean:L66` (`i_186`) | Verbatim exact (in-repo N) |
| 186 | Art. 125 p1 | `ShippingAviationAndSocialCulture.lean:L71` | `S017/Part002.lean:L67` (`i_187`) | Verbatim exact (in-repo N) |
| 187 | Art. 126 p1 | `ShippingAviationAndSocialCulture.lean:L95` | `S017/Part002.lean:L68` (`i_188`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 188 | Art. 127 p1 | `ShippingAviationAndSocialCulture.lean:L120` | `S017/Part002.lean:L69` (`i_189`) | Verbatim exact (in-repo N) |
| 189 | Art. 128 p1 | `ShippingAviationAndSocialCulture.lean:L142` | `S017/Part002.lean:L70` (`i_190`) | Verbatim exact (in-repo N) |
| 190 | Art. 129 p2 | `ShippingAviationAndSocialCulture.lean:L165` | `S017/Part002.lean:L72` (`i_192`) | Verbatim exact (in-repo N) |
| 191 | Art. 129 p1 | `ShippingAviationAndSocialCulture.lean:L174` | `S017/Part002.lean:L71` (`i_191`) | Verbatim exact (in-repo N) |
| 192 | Art. 130 p1 | `ShippingAviationAndSocialCulture.lean:L196` | `S017/Part002.lean:L73` (`i_193`) | Verbatim exact (in-repo N) |
| 193 | Art. 131 p1 | `ShippingAviationAndSocialCulture.lean:L220` | `S017/Part002.lean:L74` (`i_194`) | Verbatim exact (in-repo N) |
| 194 | Art. 132 p1 | `ShippingAviationAndSocialCulture.lean:L246` | `S017/Part002.lean:L75` (`i_195`) | Verbatim exact (in-repo N) |
| 195 | Art. 132 p2 | `ShippingAviationAndSocialCulture.lean:L255` | `S017/Part002.lean:L76` (`i_196`) | Verbatim exact (in-repo N) |
| 196 | Art. 132 p3 | `ShippingAviationAndSocialCulture.lean:L258` | `S017/Part002.lean:L77` (`i_197`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 197 | Art. 133 p1 | `ShippingAviationAndSocialCulture.lean:L280` | `S017/Part002.lean:L78` (`i_198`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 198 | Art. 133 p2 | `ShippingAviationAndSocialCulture.lean:L287` | `S017/Part002.lean:L79` (`i_199`) | Verbatim exact (in-repo N) |
| 199 | Art. 134 p1 | `ShippingAviationAndSocialCulture.lean:L364` | `S017/Part002.lean:L80` (`i_200`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 200 | Art. 135 p1 | `ShippingAviationAndSocialCulture.lean:L390` | `S017/Part002.lean:L81` (`i_201`) | Verbatim exact (in-repo N) |
| 201 | Art. 136 p1 | `ShippingAviationAndSocialCulture.lean:L415` | `S017/Part002.lean:L82` (`i_202`) | Verbatim exact (in-repo N) |
| 202 | Art. 136 p2 | `ShippingAviationAndSocialCulture.lean:L424` | `S017/Part002.lean:L83` (`i_203`) | Verbatim exact (in-repo N) |
| 203 | Art. 137 p1 | `ShippingAviationAndSocialCulture.lean:L448` | `S017/Part002.lean:L84` (`i_204`) | Verbatim exact (in-repo N) |
| 204 | Art. 137 p2 | `ShippingAviationAndSocialCulture.lean:L458` | `S017/Part002.lean:L85` (`i_205`) | Verbatim exact (in-repo N) |
| 205 | Art. 138 p1 | `ShippingAviationAndSocialCulture.lean:L479` | `S017/Part002.lean:L86` | Verbatim joined (in-repo N) |
| 206 | Art. 139 p1 | `ShippingAviationAndSocialCulture.lean:L502` | `S017/Part002.lean:L87` (`i_207`) | Verbatim exact (in-repo N) |
| 207 | Art. 139 p2 | `ShippingAviationAndSocialCulture.lean:L510` | `S017/Part002.lean:L88` (`i_208`) | Verbatim exact (in-repo N) |
| 208 | Art. 140 p1 | `ShippingAviationAndSocialCulture.lean:L531` | `S017/Part002.lean:L89` (`i_209`) | Verbatim exact (in-repo N) |
| 209 | Art. 141 p1 | `ShippingAviationAndSocialCulture.lean:L554` | `S017/Part002.lean:L90` (`i_210`) | Verbatim exact (in-repo N) |
| 210 | Art. 141 p2 | `ShippingAviationAndSocialCulture.lean:L565` | `S017/Part002.lean:L91` (`i_211`) | Verbatim exact (in-repo N) |
| 211 | Art. 141 p3 | `ShippingAviationAndSocialCulture.lean:L568` | `S017/Part002.lean:L92` (`i_212`) | Verbatim exact (in-repo N) |
| 212 | Art. 141 p4 | `ShippingAviationAndSocialCulture.lean:L571` | `S017/Part002.lean:L93` (`i_213`) | Verbatim exact (in-repo N) |
| 213 | Art. 142 p1 | `ShippingAviationAndSocialCulture.lean:L596` | `S017/Part002.lean:L94` (`i_214`) | Verbatim exact (in-repo N) |
| 214 | Art. 142 p2 | `ShippingAviationAndSocialCulture.lean:L606` | `S017/Part002.lean:L95` (`i_215`) | Verbatim exact (in-repo N) |
| 215 | Art. 142 p3 | `ShippingAviationAndSocialCulture.lean:L609` | `S017/Part002.lean:L96` (`i_216`) | Verbatim exact (in-repo N) |
| 216 | Art. 142 p4 | `ShippingAviationAndSocialCulture.lean:L612` | `S017/Part002.lean:L97` (`i_217`) | Verbatim exact (in-repo N) |
| 217 | Art. 143 p1 | `ShippingAviationAndSocialCulture.lean:L633` | `S017/Part002.lean:L98` | Verbatim joined (in-repo N) |
| 218 | Art. 144 p1 | `ShippingAviationAndSocialCulture.lean:L654` | `S017/Part002.lean:L99` | Verbatim joined (in-repo N) |
| 219 | Art. 145 p1 | `ShippingAviationAndSocialCulture.lean:L677` | `S017/Part002.lean:L100` (`i_220`) | Verbatim exact (in-repo N) |
| 220 | Art. 146 p1 | `ShippingAviationAndSocialCulture.lean:L701` | `S017/Part002.lean:L101` (`i_221`) | Verbatim exact (in-repo N) |
| 221 | Art. 147 p1 | `ShippingAviationAndSocialCulture.lean:L725` | `S017/Part002.lean:L102` (`i_222`) | Verbatim exact (in-repo N) |
| 222 | Art. 148 p1 | `ShippingAviationAndSocialCulture.lean:L746` | `S017/Part002.lean:L103` (`i_223`) | Skeleton structured-field match + mirror `8cfb75cfc5` |
| 223 | Art. 149 p1 | `ShippingAviationAndSocialCulture.lean:L769` | `S017/Part002.lean:L104` (`i_224`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 224 | Art. 150 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L52` | `S017/Part002.lean:L105` (`i_225`) | Verbatim exact (in-repo N) |
| 225 | Art. 151 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L80` | `S017/Part002.lean:L106` (`i_226`) | Verbatim exact (in-repo N) |
| 226 | Art. 152 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L131` | `S017/Part002.lean:L107` (`i_227`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 227 | Art. 152 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L143` | `S017/Part002.lean:L108` (`i_228`) | Verbatim exact (in-repo N) |
| 228 | Art. 152 p3 | `ExternalAffairsInterpretationAndAmendment.lean:L146` | `S017/Part002.lean:L109` (`i_229`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 229 | Art. 152 p4 | `ExternalAffairsInterpretationAndAmendment.lean:L149` | `S017/Part002.lean:L110` (`i_230`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 230 | Art. 153 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L172` | `S017/Part002.lean:L111` (`i_231`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 231 | Art. 153 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L183` | `S017/Part002.lean:L111–L112` | Verbatim joined (in-repo N) |
| 232 | Art. 154 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L215` | `S017/Part002.lean:L113–L114` | Verbatim joined (in-repo N) |
| 233 | Art. 154 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L228` | `S017/Part002.lean:L114` (`i_234`) | Verbatim exact (in-repo N) |
| 234 | Art. 155 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L263` | `S017/Part002.lean:L115` (`i_235`) | Verbatim exact (in-repo N) |
| 235 | Art. 156 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L286` | `S017/Part002.lean:L116` (`i_236`) | Verbatim exact (in-repo N) |
| 236 | Art. 157 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L310` | `S017/Part002.lean:L118` (`i_238`) | Verbatim exact (in-repo N) |
| 237 | Art. 157 p3 | `ExternalAffairsInterpretationAndAmendment.lean:L317` | `S017/Part002.lean:L119` (`i_239`) | Verbatim exact (in-repo N) |
| 238 | Art. 157 p4 | `ExternalAffairsInterpretationAndAmendment.lean:L320` | `S017/Part002.lean:L120` (`i_240`) | Verbatim exact (in-repo N) |
| 239 | Art. 157 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L342` | `S017/Part002.lean:L117` (`i_237`) | Verbatim exact (in-repo N) |
| 240 | Art. 158 p3 | `ExternalAffairsInterpretationAndAmendment.lean:L389` | `S017/Part002.lean:L123` (`i_243`) | Skeleton lead/truncated subset + mirror `8cfb75cfc5` |
| 241 | Art. 158 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L407` | `S017/Part002.lean:L121` (`i_241`) | Verbatim exact (in-repo N) |
| 242 | Art. 158 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L409` | `S017/Part002.lean:L122` (`i_242`) | Verbatim exact (in-repo N) |
| 243 | Art. 158 p4 | `ExternalAffairsInterpretationAndAmendment.lean:L412` | `S017/Part002.lean:L124` (`i_244`) | Verbatim exact (in-repo N) |
| 244 | Art. 159 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L438` | `S017/Part002.lean:L125–L128` | Verbatim joined (in-repo N) |
| 245 | Art. 159 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L478` | `S017/Part002.lean:L125` (`i_245`) | Verbatim exact (in-repo N) |
| 246 | Art. 159 p3 | `ExternalAffairsInterpretationAndAmendment.lean:L502` | `S017/Part002.lean:L127` (`i_247`) | Verbatim exact (in-repo N) |
| 247 | Art. 159 p4 | `ExternalAffairsInterpretationAndAmendment.lean:L505` | `S017/Part002.lean:L128` (`i_248`) | Verbatim exact (in-repo N) |
| 248 | Art. 160 p1 | `ExternalAffairsInterpretationAndAmendment.lean:L569` | `S017/Part002.lean:L129` (`i_249`) | Punctuation/split-normalized exact (0 wording diff) |
| 249 | Art. 160 p2 | `ExternalAffairsInterpretationAndAmendment.lean:L582` | `S017/Part002.lean:L130` (`i_250`) | Verbatim exact (in-repo N) |

### 5. Additional registered theorems by article

The table complements the examples in Section 1. Names are relative to `CnLaw.Semantics.Constitutional.HongKongBasicLaw`. The first component identifies the chapter module in Section 1. Line numbers point to theorem declarations. Section 4 lists the statutory quotations separately.

| Article | Topic | Declaration line | Theorem |
| --- | --- | --- | --- |
| Art. 1 | Inalienability | L61 | `GeneralAndCentralRelations.art1_separation_violates_inalienability` |
| Art. 2 | Authorization of autonomy | L106 | `GeneralAndCentralRelations.art2_autonomy_requires_npc_authorization_and_basic_law` |
| Art. 3 | Composition of executive and legislature | L138 | `GeneralAndCentralRelations.art3_executive_or_legislature_requires_permanent_residents` |
| Art. 4 | Persons protected | L171 | `GeneralAndCentralRelations.art4_covers_both_residents_and_other_persons` |
| Art. 5 | Fifty-year period | L224 | `GeneralAndCentralRelations.art5_within_period_forbids_socialist_system` |
| Art. 6 | Private property | L252 | `GeneralAndCentralRelations.art6_private_property_requires_protection_without_infringement` |
| Art. 7 | Land ownership and management | L284 | `GeneralAndCentralRelations.art7_hk_land_requires_state_ownership_and_hksar_disposal` |
| Art. 9 | Official languages | L363 | `GeneralAndCentralRelations.art9_chinese_or_english_is_official` |
| Art. 10 | Regional flag and emblem | L405 | `GeneralAndCentralRelations.art10_regional_symbols_must_match_spec` |
| Art. 11 | Consistency of local laws with the Basic Law | L442 | `GeneralAndCentralRelations.art11_contravening_hksar_law_invalid` |
| Art. 12 | Status of the Region | L466 | `GeneralAndCentralRelations.art12_three_status_elements_conjunctive` |
| Art. 13 | Authority to conduct external affairs | L504 | `GeneralAndCentralRelations.art13_external_affairs_require_cpg_authorization` |
| Art. 14 | Requests for garrison assistance | L557 | `GeneralAndCentralRelations.art14_garrison_intervention_requires_hksar_request` |
| Art. 15 | Appointments by the Central People's Government | L623 | `GeneralAndCentralRelations.art15_requires_cpg_appointment_and_ch4` |
| Art. 16 | Executive power | L646 | `GeneralAndCentralRelations.art16_administrative_autonomy_iff` |
| Art. 17 | Reporting laws for the record and entry into force | L709 | `GeneralAndCentralRelations.art17_filing_does_not_block_entry_into_force` |
| Art. 18 | Application of national laws | L763 | `GeneralAndCentralRelations.art18_non_annex_national_law_blocked_absent_emergency` |
| Art. 20 | Grants of additional powers | L841 | `GeneralAndCentralRelations.art20_any_central_grantor_suffices` |
| Art. 21 | Participation in state affairs | L877 | `GeneralAndCentralRelations.art21_requires_hk_resident_chinese_citizen` |
| Art. 22 | Consent and approval for offices in Hong Kong | L935 | `GeneralAndCentralRelations.art22_hk_office_requires_both_consent_and_approval` |
| Art. 25 | Equality before the law | L216 | `FundamentalRights.art25_unjustified_differential_treatment_violates_equality` |
| Art. 27 | Freedom of expression and association | L294 | `FundamentalRights.art27_unlawful_restriction_violates_freedom` |
| Art. 29 | Searches of homes | L356 | `FundamentalRights.art29_arbitrary_home_search_prohibited` |
| Art. 31 | Departure with valid documents | L422 | `FundamentalRights.art31_unrestrained_valid_holder_needs_no_special_auth` |
| Art. 32 | Freedom of conscience and religion | L460 | `FundamentalRights.art32_requires_all_three_belief_dimensions` |
| Art. 33 | Freedom of occupation | L484 | `FundamentalRights.art33_unjustified_occupation_bar_violates_art33` |
| Art. 34 | Academic and cultural activities | L507 | `FundamentalRights.art34_protects_academic_and_cultural_activity` |
| Art. 35 | Access to justice and administrative litigation | L541 | `FundamentalRights.art35_requires_judicial_access_and_admin_suit_right` |
| Art. 36 | Welfare and retirement benefits | L571 | `FundamentalRights.art36_protects_resident_welfare_and_labour_retirement` |
| Art. 37 | Freedom of marriage and the right to raise a family freely | L595 | `FundamentalRights.art37_protects_both_marriage_and_voluntary_birth` |
| Art. 38 | Other rights under local law | L619 | `FundamentalRights.art38_extends_to_other_hksar_law_rights` |
| Art. 40 | Traditional rights of indigenous New Territories inhabitants | L699 | `FundamentalRights.art40_protects_lawful_traditional_rights` |
| Art. 41 | Non-residents in Hong Kong | L726 | `FundamentalRights.art41_covers_non_residents_in_hk_territory` |
| Art. 42 | Duty to observe the law | L766 | `FundamentalRights.art42_binds_both_residents_and_other_persons` |
| Art. 43 | Dual accountability of the Chief Executive | L64 | `ChiefExecutiveAndExecutive.art43_requires_both_cpg_and_hksar_accountability` |
| Art. 45 | Appointment of the Chief Executive | L98 | `ChiefExecutiveAndExecutive.art45_appointment_by_cpg_mandatory` |
| Art. 46 | Consecutive term limit | L142 | `ChiefExecutiveAndExecutive.art46_blocks_third_consecutive_term` |
| Art. 47 | Recipient of asset declarations | L171 | `ChiefExecutiveAndExecutive.art47_asset_declaration_requires_cfa_chief_justice` |
| Art. 48 | Security and vital public interests in decisions on testimony and evidence (whether both are required remains under review) | L246 | `ChiefExecutiveAndExecutive.art48_testimony_privilege_requires_security_or_vital_interest` |
| Art. 52 | Grounds for mandatory resignation | L578 | `ChiefExecutiveAndExecutive.art52_any_ground_triggers_mandatory_resignation` |
| Art. 54 | Role of the Executive Council | L774 | `ChiefExecutiveAndExecutive.art54_exco_assists_without_usurping_ce` |
| Art. 55 | Executive Council membership | L811 | `ChiefExecutiveAndExecutive.art55_foreign_right_of_abode_bars_exco_membership` |
| Art. 56 | Consultation and recording reasons | L855 | `ChiefExecutiveAndExecutive.art56_non_exempt_decision_requires_consultation_and_dissent_record` |
| Art. 57 | ICAC independence and accountability | L881 | `ChiefExecutiveAndExecutive.art57_icac_requires_independence_and_ce_accountability` |
| Art. 58 | Audit independence and accountability | L904 | `ChiefExecutiveAndExecutive.art58_audit_requires_independence_and_ce_accountability` |
| Art. 59 | Status of the Government | L928 | `ChiefExecutiveAndExecutive.art59_gov_is_executive_authority` |
| Art. 60 | Head and structure of government | L958 | `ChiefExecutiveAndExecutive.art60_requires_ce_head_and_three_departments` |
| Art. 62 | Government authority over external affairs | L1039 | `ChiefExecutiveAndExecutive.art62_external_affairs_power_requires_cpg_auth` |
| Art. 63 | Independent criminal prosecutions | L1062 | `ChiefExecutiveAndExecutive.art63_prosecution_must_be_independent` |
| Art. 64 | Legislative approval of taxation | L1089 | `ChiefExecutiveAndExecutive.art64_tax_without_legco_approval_violates_art64` |
| Art. 65 | Advisory bodies | L1110 | `ChiefExecutiveAndExecutive.art65_advisory_system_retained_iff` |
| Art. 66 | Status of the Legislative Council | L70 | `Legislature.art66_legco_is_legislature` |
| Art. 68 | Election of the Legislative Council and Annex II | L131 | `Legislature.art68_requires_election_and_annex2` |
| Art. 69 | First and subsequent terms | L154 | `Legislature.art69_first_term_two_years_subsequent_four_years` |
| Art. 71 | President’s age and residence requirements | L216 | `Legislature.art71_age40_and_residence20_boundaries` |
| Art. 72 | Agenda priority for government bills | L273 | `Legislature.art72_gov_motion_must_have_agenda_priority` |
| Art. 74 | Written consent for bills involving government policy | L409 | `Legislature.art74_policy_bill_requires_written_ce_consent` |
| Art. 76 | Passage, signature and promulgation | L472 | `Legislature.art76_requires_pass_sign_and_promulgate` |
| Art. 77 | Immunity for statements at meetings | L496 | `Legislature.art77_immunity_limited_to_meeting_statements` |
| Art. 78 | Protection from arrest at or on the way to meetings | L517 | `Legislature.art78_immunity_covers_attending_or_en_route` |
| Art. 79 | Absence and disqualification | L613 | `Legislature.art79_absence_consent_or_explanation_blocks_ground2` |
| Art. 80 | Exercise of judicial power | L55 | `JudiciaryDistrictsAndCivilService.art80_courts_exercise_judicial_power` |
| Art. 81 | Continuity of the judicial system | L111 | `JudiciaryDistrictsAndCivilService.art81_unjustified_departure_from_previous_system_barred` |
| Art. 82 | Jurisdictions of invited judges | L139 | `JudiciaryDistrictsAndCivilService.art82_invited_judge_must_be_from_common_law_jurisdiction` |
| Art. 83 | Statutory basis of court structure and powers | L160 | `JudiciaryDistrictsAndCivilService.art83_requires_statutory_basis_for_structure_and_powers` |
| Art. 84 | Governing law in adjudication | L182 | `JudiciaryDistrictsAndCivilService.art84_requires_art18_law_basis` |
| Art. 85 | Judicial immunity | L209 | `JudiciaryDistrictsAndCivilService.art85_immunity_scoped_to_judicial_functions` |
| Art. 86 | Jury trial principle | L228 | `JudiciaryDistrictsAndCivilService.art86_jury_principle_satisfied_iff` |
| Art. 87 | Presumption of innocence | L260 | `JudiciaryDistrictsAndCivilService.art87_arrested_person_presumed_innocent_until_conviction` |
| Art. 88 | Recommendation and appointment of judges | L286 | `JudiciaryDistrictsAndCivilService.art88_appointment_requires_independent_commission_and_ce` |
| Art. 91 | Other judicial officers | L399 | `JudiciaryDistrictsAndCivilService.art91_maintains_other_judicial_personnel_system` |
| Art. 92 | Selection of judicial officers | L422 | `JudiciaryDistrictsAndCivilService.art92_requires_merit_and_common_law_source_if_overseas` |
| Art. 94 | Regulation of legal practice | L485 | `JudiciaryDistrictsAndCivilService.art94_lawyer_regulation_iff` |
| Art. 95 | Judicial assistance with the mainland | L509 | `JudiciaryDistrictsAndCivilService.art95_mainland_judicial_assistance_requires_consultation_and_law` |
| Art. 96 | Judicial assistance with foreign states | L534 | `JudiciaryDistrictsAndCivilService.art96_foreign_judicial_assistance_requires_cpg_assist_or_auth` |
| Art. 97 | Nature of district organizations | L561 | `JudiciaryDistrictsAndCivilService.art97_district_org_must_be_non_political_power` |
| Art. 98 | Powers and composition of district organizations | L580 | `JudiciaryDistrictsAndCivilService.art98_requires_statutory_powers_and_composition` |
| Art. 99 | Public servants’ accountability to government | L614 | `JudiciaryDistrictsAndCivilService.art99_exceptions_never_waive_duty_to_government` |
| Art. 100 | Pay of retained personnel | L638 | `JudiciaryDistrictsAndCivilService.art100_pay_reduction_violates_art100` |
| Art. 102 | Pensions and residence | L788 | `JudiciaryDistrictsAndCivilService.art102_residency_based_pension_denial_barred` |
| Art. 107 | Budget principles | L130 | `EconomyAndFinance.art107_budget_principle_conjunction` |
| Art. 108 | Tax system | L159 | `EconomyAndFinance.art108_taxation_system_conjunction` |
| Art. 109 | Economic and legal environment for a financial centre | L183 | `EconomyAndFinance.art109_requires_economic_and_legal_environment` |
| Art. 110 | Monetary and financial systems | L215 | `EconomyAndFinance.art110_monetary_system_conjunction` |
| Art. 112 | Exchange controls | L316 | `EconomyAndFinance.art112_fx_control_violates_art112` |
| Art. 113 | Exchange Fund | L337 | `EconomyAndFinance.art113_exchange_fund_iff` |
| Art. 114 | Tariffs and statutory exceptions | L359 | `EconomyAndFinance.art114_tariff_without_statutory_exception_prohibited` |
| Art. 115 | Free trade and movement | L384 | `EconomyAndFinance.art115_requires_all_three_element_freedoms` |
| Art. 116 | Separate customs territory | L417 | `EconomyAndFinance.art116_separate_customs_conjunction` |
| Art. 117 | Certificates and rules of origin | L439 | `EconomyAndFinance.art117_certificate_requires_prevailing_rules_of_origin` |
| Art. 118 | Investment environment | L461 | `EconomyAndFinance.art118_environment_conjunction` |
| Art. 119 | Sector policies and environmental protection | L516 | `EconomyAndFinance.art119_sector_policy_requires_environmental_regard` |
| Art. 123 | Expiry of leases without renewal rights | L682 | `EconomyAndFinance.art123_post_1997_non_renewable_lease_under_hksar_autonomy` |
| Art. 124 | Shipping system | L56 | `ShippingAviationAndSocialCulture.art124_shipping_system_iff` |
| Art. 125 | Authorization and name for ship registration | L79 | `ShippingAviationAndSocialCulture.art125_shipping_register_requires_cpg_auth_and_hk_china_name` |
| Art. 127 | Private shipping and terminals | L127 | `ShippingAviationAndSocialCulture.art127_protects_private_shipping_and_terminals` |
| Art. 128 | Aviation hub status | L149 | `ShippingAviationAndSocialCulture.art128_aviation_centre_iff` |
| Art. 130 | Routine civil aviation management | L204 | `ShippingAviationAndSocialCulture.art130_routine_management_conjunction` |
| Art. 131 | Consultation and airline eligibility for routes | L228 | `ShippingAviationAndSocialCulture.art131_requires_cpg_consultation_and_eligible_airline` |
| Art. 134 | Mainland flights by foreign airlines | L375 | `ShippingAviationAndSocialCulture.art134_foreign_airline_mainland_flight_excluded` |
| Art. 135 | Continued operation by existing airlines | L397 | `ShippingAviationAndSocialCulture.art135_grandfathered_airlines_may_continue` |
| Art. 136 | Education policy | L430 | `ShippingAviationAndSocialCulture.art136_education_conjunction` |
| Art. 137 | Religious instruction in religious schools | L464 | `ShippingAviationAndSocialCulture.art137_religious_school_may_offer_religious_courses` |
| Art. 138 | Medical and health services | L487 | `ShippingAviationAndSocialCulture.art138_medical_services_iff` |
| Art. 139 | Science and technology policy | L516 | `ShippingAviationAndSocialCulture.art139_scitech_conjunction` |
| Art. 140 | Cultural protection | L538 | `ShippingAviationAndSocialCulture.art140_culture_protection_iff` |
| Art. 142 | Consultation on recognition of new professions | L618 | `ShippingAviationAndSocialCulture.art142_new_profession_recognition_requires_consultation` |
| Art. 143 | Sports policy | L640 | `ShippingAviationAndSocialCulture.art143_sports_policy_iff` |
| Art. 144 | Continuity of subsidies and staffing | L662 | `ShippingAviationAndSocialCulture.art144_subvention_and_staff_continuity_iff` |
| Art. 145 | Social welfare policy | L685 | `ShippingAviationAndSocialCulture.art145_social_welfare_policy_conjunction` |
| Art. 146 | Forms of voluntary service | L709 | `ShippingAviationAndSocialCulture.art146_lawful_voluntary_service_form_is_autonomous` |
| Art. 147 | Autonomy in labour policy | L731 | `ShippingAviationAndSocialCulture.art147_labour_autonomy_iff` |
| Art. 149 | International contacts of non-governmental organizations | L777 | `ShippingAviationAndSocialCulture.art149_intl_ngo_relations_conjunction` |
| Art. 150 | Participation in diplomatic negotiations | L59 | `ExternalAffairsInterpretationAndAmendment.art150_diplomatic_participation_conjunction` |
| Art. 151 | Name used for external agreements | L113 | `ExternalAffairsInterpretationAndAmendment.art151_requires_hk_china_name` |
| Art. 154 | Passport eligibility | L234 | `ExternalAffairsInterpretationAndAmendment.art154_passport_restricted_to_permanent_id_chinese_citizens` |
| Art. 155 | Assistance or authorization for visa agreements | L270 | `ExternalAffairsInterpretationAndAmendment.art155_visa_agreement_requires_cpg_assist_or_auth` |
| Art. 156 | Reporting overseas offices for the record | L294 | `ExternalAffairsInterpretationAndAmendment.art156_overseas_mission_requires_cpg_filing` |
| Art. 159 | Amendment proposals and basic policies | L511 | `ExternalAffairsInterpretationAndAmendment.art159_hksar_triple_lock_and_eternity_clause` |
| Art. 160 | Adoption of previous laws and declarations of contravention | L588 | `ExternalAffairsInterpretationAndAmendment.art160_npcsc_contravention_declaration_blocks_adoption` |
