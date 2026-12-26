## Anti-Telecom and Online Fraud Law: Exit Bans, Multi-Track Penalties, and Remedies (Arts. 36, 38–44, 46, 48, 50)

Module `CnLaw.Semantics.Criminal.AntiTelecomFraud.AntiTelecomFraud`, namespace `CnLaw.Semantics.AntiTelecomFraud`.

`CnLaw/Semantics/Criminal/AntiTelecomFraud/AntiTelecomFraud.lean` provides a pure Lean 4 verification (24 public theorems, zero `sorry`, zero custom axioms) of the Anti-Telecom and Online Fraud Law of the PRC (`cn_08_004`, enacted 2 September 2022, effective 1 December 2022), covering its effective date, dual-track exit-ban authority and 6–36 month duration gate, three gain-indexed penalty tracks, four entity penalty tracks with dual personal fines and distinct administrative measures, independent civil liability, and administrative remedies. No new legislative defect entries are registered.

| Statutory provision / verification purpose | Model symbols | Theorems |
|---|---|---|
| Art. 50: 1 December 2022 effective date and boundary cliff (`20221130` vs. `20221201`) | `effectiveDate`, `inForceOn` | `art50_in_force_iff`, `art50_effective_cliff_concrete` |
| Art. 36(1)–(2): immigration-authority suspicion ban vs. prefecture-or-higher public-security 6–36 month post-sentence exit ban (county-level bar, unfinished-sentence bar, unknown level preserved as `.undetermined`) | `PublicSecurityLevel`, `ExitBanAuthorityKind`, `art36p1ExitBanEligible`, `exitBanDurationValid`, `art36p2ExitBanAuthorized` | `art36p1_eligible_iff`, `art36p2_duration_valid_iff`, `art36p2_authorized_iff`, `art36p2_below_prefecture_negated`, `art36p2_incomplete_penalty_negated`, `art36_cliffs_concrete` |
| Arts. 38(2), 42, 44: three "1–10× illegal gain + 10× threshold fallback cap" tracks (CNY 10k/100k, 50k/500k, 20k/200k) proving global ceiling monotonicity with zero inversion, minimum-fine step cliff (`0 → T`), and detention threshold split (mandatory 10–15 days under Art. 38(2) vs. up to 15 days only when serious under Arts. 42 & 44) | `GainPenaltyTrack`, `NatRange`, `gainThresholdFen`, `fallbackFineCapFen`, `gainFineRangeFen`, `gainDetentionDays` | `gainPenalty_fallback_eq_ten_threshold`, `gainPenalty_max_monotone`, `gainPenalty_max_continuous_at_threshold`, `gainPenalty_min_step_at_threshold`, `gainPenalty_range_well_formed`, `gainPenalty_detention_non_serious_split`, `art42_art44_detention_iff`, `gainPenalty_cliffs_concrete` |
| Arts. 39, 40, 41, 43: regulated-entity two-tier fine ladder (CNY 50k–500k / CNY 500k–5M seamless at CNY 500k), responsible-person CNY 10k–200k dual fine gated strictly on serious violations, and per-article measure differences (Art. 40 unique new-business halt/scope shrink; Arts. 41 & 43 site/app shutdown; Art. 43 omits license revocation) | `EntityPenaltyArticle`, `EntityViolationSeverity`, `SevereEntityMeasures`, `EntityPenaltySpec`, `entityPenaltySpec` | `entityPenalty_fifty_wan_seam`, `entityPenalty_responsible_person_fine_iff`, `art43_no_license_revocation_vs_arts39_41`, `art40_vs_art41_art43_measures_split` |
| Arts. 46, 48: civil liability independent of criminal/administrative sanctions, and administrative reconsideration/litigation eligibility for penalties and compulsory measures under this Law | `art46CivilLiabilityAttached`, `ChallengedDecisionKind`, `art48AdminRemedyEligible` | `art46_civil_independent_of_public_sanctions`, `art46_civil_liability_iff`, `art48_remedy_eligible_iff`, `art46_art48_concrete` |

**Scope boundaries and companion checks**:
- Monetary amounts use exact integer fen (`Nat`, CNY 1 = 100 fen); Art. 36(2) duration uses whole months (`3 years = 36 months`); authority level, conviction, and sentence completion use three-valued `FactStatus` so missing facts remain `.undetermined`.
- Statutory concurrence between general Art. 38(2) and specific Arts. 42/44 (special-law priority and Administrative Penalty Law Art. 29 higher-fine selection, cf. `reports/national_300_semantic_audit/all_screened.jsonl`) remains external; each article's verbatim statutory sanction is modeled faithfully without conflation.
- Open-textured fact findings ("major suspicion", "minor circumstances", "serious circumstances"), Civil Code tort elements and damages, and Administrative Reconsideration/Litigation Law filing periods remain external inputs.

## Can a provider refuse a business account as abnormal just because it reaches the cap?

Module `CnLaw.Semantics.Criminal.AntiTelecomFraud.AccountOpening`, namespace `CnLaw.Semantics.AntiTelecomFraud.AccountOpening`.

[PRC Anti-Telecom and Online Fraud Law, Arts. 15–17 and 50](https://hunca.miit.gov.cn/zwgk/zcwj/flfg/art/2025/art_df01b37cd979448d8c025ceeb9373920.html) was adopted on 2 September 2022 and took effect on 1 December 2022. See `CnLaw/Semantics/Criminal/AntiTelecomFraud/AccountOpening.lean`. The provider is a banking financial institution or a non-bank payment institution.

Reaching the cap alone does not establish grounds for refusal under Article 16(2). If abnormality is unresolved, so is that authority.

Suppose the applicable limit is three accounts and the customer has two under the same counting rules. One more reaches the cap. Article 16(1) does not bar it. An independently identified abnormal application still allows enhanced checks or refusal. Two more exceed the cap even without an abnormality finding. Three is illustrative. Staying within the cap does not guarantee approval, and extra checks cannot cure excess.

| Provision and projections | Question tested | Theorems |
|---|---|---|
| Art. 15(1) `diligenceProjection` | `diligenceGap` tests opening, settlement services and an ongoing relationship separately. A proven failure to identify the beneficial owner counts during the relationship even without new business. Excluding all three settings or proving all four tasks complete rules out a gap. Unresolved cases remain open. | `art15_gap_iff`, `art15_no_gap_iff` |
| Art. 16(1)–(2) `quantityProjection`, `discretionProjection` | `assess` compares the proposed total with the external cap. An unknown cap affects only that test. Unknown abnormality yields `none`, a negative finding yields `some []`, and a positive finding gives two options. | `art16_bar_iff`, `art16_assessment`, `art16_first_excess`, `art16_choices_iff` |
| Art. 16(3), sentences 1–3, `clearingProjection`, `reportingProjection`, `restrictionProjection` | `institutionalDuty` separates organizing clearing arrangements and customer access to account listings from provider reporting. For information covered by this paragraph, `misuse` catches marketing even alongside fraud prevention. | `art16_lookup_iff`, `art16_misuse_iff`, `art16_use_status`, `art16_mixed_use` |
| Art. 17(1), sentences 1–2, `controlsProjection`, `networkProjection`, and (2) `registryProjection` | `institutionalDuty` distinguishes provider controls, departmental online checks, and registry verification, supervision and assistance with diligence and ownership identification. Either suspected false registration or fraud-related abnormality triggers priority review. Lawful revocation separately triggers prompt sharing. | `art17_priority_iff`, `art17_duty_status`, `art17_sharing_iff`, `art17_controls_before_identification` |

The four roles are checked against the text by `clearingRoleProjection`, `controlsRoleProjection`, `networkRoleProjection` and `registryRoleProjection`. An institution can be queried in more than one role.

Registry risk alone does not establish an abnormal application. The two risk grounds are read disjunctively. Findings and the meaning of promptness remain external. No additional authorization, penalty or remedy follows from the model. Article 32(3) does not list Article 16 among its grounds. Access to account listings supplies no appeal procedure here. The existing `art15PaymentDueDiligence` addresses payment service providers. This module tests specific omissions across all three settings.

From the repository root, inspect the source records and check the module with dependencies built.

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_08_004 --articles 15 16 17
lake env lean CnLaw/Semantics/Criminal/AntiTelecomFraud/AccountOpening.lean
```
