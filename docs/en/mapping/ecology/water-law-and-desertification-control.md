## Water Law and Desertification Control Law: Complete Article Semantics, Boundary Checks, and Cross-Norm Tensions

This topic completes formal semantic coverage for all previously uncovered articles across two foundational environmental statutes without modifying any existing modules:

- [Water Law of the People's Republic of China](https://www.mee.gov.cn/ywgz/fgbz/fl/201610/t20161008_365107.shtml) (`cn_07_007`): 2016-07-02 amended edition (82 articles total). Existing modules cover Articles 53, 67, and 71; this addition models all remaining 79 articles (Articles 1–52, 54–66, 68–70, and 72–82). The dispute model extends coverage of Articles 56–58.
- [Law of the People's Republic of China on Prevention and Control of Desertification](https://www.mee.gov.cn/ywgz/fgbz/fl/201811/t20181114_673626.shtml) (`cn_07_012`): 2018-10-26 amended edition (47 articles total). Existing modules cover Articles 10, 15–17, 20–22, 24–29, 34–35, and 37–44; this addition models all remaining 24 articles (Articles 1–9, 11–14, 18–19, 23, 30–33, 36, and 45–47) across 2 modules and 52 public theorems (24 representative theorems registered in the coverage shard).

Every statutory quotation is verified verbatim against the pinned official mirror (`lexifina/china-law@8cfb75cfc5`). Factual predicates use three-valued `FactStatus` so missing or conflicting evidence remains undetermined rather than collapsing to compliance or negation, and every tri-state rule across these modules carries either a full equality or companion `*_negated_iff` / `*_tristate_iff` characterization. Monetary amounts use exact non-negative integer fen (`1 RMB = 100 fen`), ratios and surcharges use exact integer cross-multiplication with no assumed rounding rules, and cross-law repeal and retained effective-date boundaries use Gregorian `Ymd` dates from `CnLaw.Kernel.TimePeriod` with zero fixed-day approximations.

### 1. Water Law Modules and Key Boundaries (79 Articles)

| Module | Articles | Core rules and boundaries | Representative theorems |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Ecology.WaterLaw.GeneralAndGovernance` | Arts. 1–13 | Territorial scope and surface/groundwater classification; state ownership vs. rural collective pond and self-built/self-managed reservoir use rights (both construction and management required); Article 5 universal three-state equality for county-and-above water infrastructure and planning inclusion (fulfillment remains `.undetermined` when a government at or above county level has strengthened infrastructure construction but inclusion in the plan is unverified); withdrawal permit and fee system with collective pond/reservoir carve-out; basin and regional dual governance competence | `art2_scope_iff`, `art3_reservoir_requires_both_built_and_managed`, `art5_infrastructure_duty_eq`, `art7_permit_and_exemption_iff`, `art12_competence_eq` |
| `CnLaw.Semantics.Ecology.WaterLaw.Planning` | Arts. 14–19 | Four basin/regional planning categories; Article 15 universal full-component equality across all five category cases (including external coordination for closely land-related specialized plans); Article 17 universal equality across all five approval/filing routes plus unknown route; Article 18 universal equality for strict execution and original-approver modification lock; Article 19 universal full-component equality separating major/interprovincial rivers and lakes (basin-authority planning consent), other rivers and lakes (local water-authority consent), non-river/lake water projects (such as Article 79 groundwater allocation projects, which remain bound by basin comprehensive planning without triggering the river/lake consent commencement bar, and without implying overall construction approval), unknown siting, and two separate duties (follow the Flood Control Law where flood control is involved, and require the project owner to consult the relevant regions and departments in advance when the project involves other regions and sectors, treated in the model as one aggregate fact) | `art15_compliance_eq`, `art17_approval_check_eq`, `art18_binding_and_modification_eq`, `art19_project_commencement_eq`, `art19_local_consent_insufficient_on_cross_provincial` |
| `CnLaw.Semantics.Ecology.WaterLaw.Development` | Arts. 20–31 | Domestic water priority and arid/semi-arid ecological water duty; inter-basin transfer four-part test; water-scarce city/high-use restrictions; rural collective reservoir approval; Article 27 universal dual-component equality for permanent dam passage facilities/approved remedies, construction/impoundment arrangements, builder costs, and the builder’s duty to build vessel passage facilities concurrently or reserve space for them if a previously non-navigable river or artificial waterway becomes navigable after construction of a sluice or dam; Article 30 full tri-state characterization for ecological river flow, water level, and natural purification duties; remedies for planning violations. Where dewatering for mining or underground works causes any listed harm, the mining or construction entity must take remedial measures. Compensation additionally requires loss to others in daily life or production | `art21_priority_iff`, `art25_rural_water_spec`, `art27_dam_compliance_eq`, `art30_flow_duty_iff`, `art30_flow_duty_negated_iff`, `art30_flow_duty_tristate_iff`, `art31_liability_spec` |
| `CnLaw.Semantics.Ecology.WaterLaw.Protection` | Arts. 32–43 | Article 32 universal three-component equality: tiered water functional zoning (with pre-/post-2018 organ title candidates), Paragraph 3 routine assimilative-capacity assessment and total discharge-limit opinion (independent of exceedance alerts), and Paragraph 4 reporting and notification if total discharges of key pollutants exceed the control limit or the water in a functional zone falls short of the quality required for its use; Article 34 universal equality and dual-candidate divergence for the ban on setting up sewage outfalls in drinking-water source protection zones and the separate requirement to obtain both consent from the water authority or river basin management agency with jurisdiction and EIA approval to build, alter or expand an outlet on a river or lake; Article 38 universal dual-component equality for river-project review and facility damage compensation (with illegal-facility carve-out); Article 40 universal three-component equality for absolute lake-reclamation ban, lake restoration, and conditional four-step riverbed-reclamation exception; Article 42 explicit three-component separation of safety-assurance trigger, hazard-elimination trigger, and local-government fulfillment status (water-authority supervision and deadline length scoped separately); Article 43 universal dual-component equality for protection-zone demarcation and the prohibition of hazardous activities within the protection zone, including the four listed types and other hazardous activities (whether single-harm operation impact or safety risk alone suffices remains open for legal review) | `art32_zoning_capacity_and_monitoring_eq`, `art32_agency_name_candidates_disagree`, `art34_outlet_rules_eq`, `art38_river_works_eq`, `art40_reclamation_eq`, `art42_safety_duty_eq`, `art43_protection_rules_eq` |
| `CnLaw.Semantics.Ecology.WaterLaw.AllocationAndConservation` | Arts. 44–52, 54–55 | Two-tier medium/long-term supply-demand plans; interprovincial and local allocation/drought dispatch plans and boundary-river project approval; exact annual total-use cap boundaries; Article 48 universal dual-component equality for direct withdrawal permit/fee obligation and compliance, dual-candidate divergence, and non-divergence contrast for isolated collective ponds; exact excess-quota surcharge cliff; Article 50 agricultural water-saving, seepage control, and efficiency improvement; phase-out catalogue business-use stop duty; Article 52 municipal government four-measure urban water-saving universal equalities; four water-pricing principles | `art47_total_and_quota_eq`, `art48_withdrawal_permit_eq`, `art48_art7_exemption_divergence`, `art49_metering_and_surcharge_eq`, `art51_industrial_and_phaseout_eq`, `art52_urban_saving_out_of_scope_eq`, `art52_urban_saving_in_scope_eq`, `art55_water_fee_and_pricing_iff` |
| `CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision` | Arts. 56–63 | Article 56 universal dual-component equality for inter-regional water dispute binding rulings and boundary-zone moratorium; Article 57 universal three-component equality for unit/individual optional mediation, direct civil litigation without mandatory mediation, and unilateral status-quo violation; obedience to temporary disposal measures; Article 60 universal equality across four enumerated inspection powers and `.undetermined` on `none`, cooperation duty, credential presentation, and superior correction orders | `art56_inter_regional_dispute_eq`, `art57_private_dispute_eq`, `art60_power_authorized_eq`, `art62_credential_duty_iff` |
| `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution` | Arts. 56–58 | Negotiation, ruling and compliance, mediation and civil proceedings, preservation of the status quo, interim powers and obedience | `art56_resolution_eq`, `art57_resolution_eq`, `art58_resolution_eq`, `art56_pending_ruling`, `art57_suit_routes_eq`, `art57_pending_authority`, `art58_pending_measure` |
| `CnLaw.Semantics.Ecology.WaterLaw.LiabilityAndSupplementary` | Arts. 64–66, 68–70, 72–82 | Article 64 official misconduct criminal vs. disciplinary split (whether serious consequences also gate discipline remains pending legal review); Article 65 universal three-paragraph equality and full in/out-of-range fine boundaries (including Paragraph 1 trigger, ±1 fen endpoints, denied-remedy-but-timely-demolished contrast, and Paragraph 2 vs. 3 inversion); Articles 66, 68, 69, and 72 universal full-component equalities plus Article 69 permit-revocation mismatch given independent non-possession of a permit; Article 70 general crossing equivalence for arbitrary `m > 0` and `d`, `d ≥ 501` exact integer-fen divergence (including `m = 500, d = 502`), general partial-payment interval disjointness (`T > 5m`) and shared-endpoint (`T = 5m`) theorem plus dual-candidate divergences; Article 73 universal literal silence; Article 75 universal out-of-scope exclusion and in-scope four-act trigger equality; Article 78 treaty primacy and reservation carve-out; Article 81 universal dual-component equality (flood-control referral and 2026-08-15 repeal transition) and Article 82 universal retained effective-date equality | `art65_fine_assessment_eq`, `art65_p2_vs_p3_penalty_inversion_under_chained_reading`, `art66_sanction_eq`, `art69_withdrawal_sanction_eq`, `art70_fee_default_sanction_eq`, `art70_general_late_fee_crossing`, `art70_fine_base_interval_and_candidates_spec`, `art72_liability_eq`, `art73_embezzlement_eq`, `art75_sanction_eq`, `art81_referrals_eq`, `art82_effective_date_boundary_eq` |

#### Water disputes under the 2016 amendment

Module `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution`, namespace `CnLaw.Semantics.Ecology.WaterLaw.DisputeResolution`. The [2026 revision](https://www.court.gov.cn/zixun/xiangqing/516381.html) takes effect on 22 March 2027. Determine the applicable edition and the scope of Articles 78, 80 and 81 separately.

- Article 56 requires the regions to negotiate. Failed negotiations give the next higher government jurisdiction. The parties concerned must comply once it rules. Pending resolution, agreement by all sides or approval by their common next higher government suffices to exclude the modeled breach. Check the specified works within the boundary zone and unilateral changes to water conditions separately. Where the reach of the geographic restriction is unclear, keep the change in scope undetermined.
- Article 57 covers disputes between units, individuals or both. The parties must negotiate. Unwillingness or failure opens both mediation and direct civil proceedings. A failed mediation also supports suit if conducted by a local government at or above county level or its authorized department. Pending authorization leaves that basis open even if direct suit is available. The parties may not unilaterally change the status quo while the dispute remains unresolved.
- Article 58 empowers a government at or above county level or its authorized department while handling a dispute. The duty to obey further requires that a temporary measure has been taken and that the person is among the parties concerned or the parties to the dispute.

Eight projections link the recorded statements to eleven results. The extracted powers in Articles 56 and 58 do not independently identify the persons bound. The failed-mediation condition omits the mediator's qualification. Check those elements against the quotations separately.

### 2. Desertification Control Law Modules and Key Boundaries (24 Articles)

| Module | Articles | Core rules and boundaries | Representative theorems |
| --- | --- | --- | --- |
| `CnLaw.Semantics.Ecology.DesertificationControl.GovernanceAndPlanning` | Arts. 1–9, 11–14, 18–19 | Statutory purpose and universal equalities across all four Article 2 outputs (note: Article 2(2) `naturalOrHumanProcess` is an external factual input and does not independently resolve purely climatic subsumption); seven statutory principles; Article 4 universal dual-component equality across State Council (Paragraph 1 planning duty), desertified-area county-and-above local governments (planning, measures, and Paragraph 3 congress reporting), desertified-area township local governments (exempt from planning and reporting, but bound by Paragraph 2 effective measures—mapping `.negated`/`.undetermined`/`.established` measures to `.negated`/`.undetermined`/`.established` on output 1), and unknown tier; two-tier land-user prevention vs. treatment duties; tiered awards; Article 11 universal dual-component equality for three-tier planning approval and original-approver modification lock; Article 12 universal dual-component equality for mandatory closed-zone designation trigger and national/provincial exclusive competence; Article 14 universal equality for dual monitoring reports; Article 18 universal equality and range specification for exact grassland carrying capacity ceiling (including strict under-cap compliance such as `9 ≤ 10`); watershed water planning protecting vegetation | `art2_p1_applicability_eq`, `art2_p3_statutory_narrowing_eq`, `art2_p4_planned_land_scope_eq`, `art4_government_duties_eq`, `art11_planning_and_modification_eq`, `art12_closed_protection_zone_eq`, `art14_local_monitoring_eq`, `art18_carrying_capacity_eq`, `art18_carrying_capacity_range_spec`, `art19_water_vegetation_iff` |
| `CnLaw.Semantics.Ecology.DesertificationControl.MeasuresAndLiability` | Arts. 23, 30–33, 36, 45–47 | Four enumerated restoration measures; universal unit responsibility system equalities across eight spatial zones on already-desertified land; universal voluntary prerequisite and compensation equalities for collective centralized treatment; fiscal budgets and seven sub-project sectors; Article 33(3) universal two-stage tax preference asymmetry (mandatory full tax exemption during investment phase vs. discretionary exemption from or reduction of the relevant taxes after the investor earns a certain level of returns; both components remain undetermined when an **investor's** stage is unknown, while a non-investor returns `(.negated, .negated)` even with unknown stage); six research incentive domains; Article 45 universal literal silence equality for oversight officials and candidate divergence (external disciplinary candidate conditioned on specific official identity and external statutory basis); Article 46 universal equality for closed six-statute list and 2026-08-15 Environmental Protection Law repeal transition; Article 47 universal equality for retained effective-date split | `art23_restoration_iff`, `art30_unit_responsibility_eq`, `art31_collective_centralized_treatment_eq`, `art33_tax_preference_eq`, `art45_oversight_liability_eq`, `art45_non_criminal_gap_and_candidate_disagreement`, `art46_cited_statute_in_force_eq`, `art47_effective_date_boundary_eq` |

### 3. Proved Structural Tensions, Open Interpretive Divergences, and Cross-Law Leads

All competing interpretation candidates (`art32AgencySuccessionCandidate`, `art34OutletAgencyCandidate`, `art48ExemptionCandidate`, `art65P2FineCandidate`, `art70LateFeeCandidate`, `art70FineBaseCandidate`, `art45Candidate`) are bound through `CnLaw.Kernel.Interpretation.Candidate` with explicit applicability domains, statutory/doctrinal bases, actual model outputs, and `.unverified` status pending human legal review; the proofs establish exact factual triggers and divergence conditions without pre-classifying legislative defects:

1. **Water Law Article 65(2) vs. Article 65(3) fine-attachment ambiguity and severity inversion**: Article 65(2) applies to construction of the listed works or facilities without consent where the Flood Control Law makes no provision. Failure to complete the remedial formalities on time or denial of remedial approval leads to an order to demolish within a specified period. Failure to demolish by that deadline leads to compulsory demolition. The provision then specifies an additional fine of 10,000–100,000 RMB. Article 65(3) directly imposes the same fine range for construction of the works or facilities listed in paragraph 2 with consent but in breach of the requirements. Under a literal chained reading of Article 65(2), an unauthorized builder who applies on time and obtains remedial approval—or whose remedial application is denied but who demolishes on time—avoids a fine that immediately binds a consented builder with a specification deviation (`art65_fine_assessment_eq`, `art65_p2_vs_p3_penalty_inversion_under_chained_reading`, `art65_p2_candidates_disagree`).
2. **Water Law Article 70 uncapped 0.2%/day late fee vs. Administrative Compulsion Law Article 45(2) principal cap and partial-payment cliff**:
   - **Proved arithmetic domain and legal caveats**: For every positive overdue sum `m > 0` and every day count `d`, `art70_general_late_fee_crossing` proves `2md ≤ 1000m ↔ d ≤ 500`, `2md = 1000m ↔ d = 500`, and `1000m < 2md ↔ d ≥ 501`, and establishes divergence between literal and capped checks for every `d ≥ 501` with an exact integer-fen literal late fee `1000p = 2md` (including `m = 500, d = 502, p = 502`; for `m = 1, d = 501`, the literal 1.002 fen has no integer-fen solution and no rounding is introduced). Administrative Compulsion Law Article 45(1) presupposes a prior administrative decision and overdue non-performance, and Article 45(2) caps against the monetary payment obligation, whereas Water Law Article 70 uses the overdue portion as the surcharge base; the arithmetic comparison assumes those bases coincide and does not assert actual unlawful collection. In addition, the nationwide water-resource fee-to-tax reform took effect on 2024-12-01, so legacy water-resource fees and water-resource taxes must be kept separate.
   - **Partial-payment fine-interval condition**: For arbitrary `0 < m ≤ T`, `art70_fine_base_interval_and_candidates_spec` proves that the overdue-part interval `[m, 5m]` and the full-payable interval `[T, 5T]` are disjoint if and only if `T > 5m`, and meet at the shared endpoint `5m = T` when `T = 5m` (specific obligation ceiling and partial-payment base remain pending legal review).
3. **Water Law Article 69(1) revocation mismatch and Article 48(1) vs. Article 7 carve-out interaction**:
   - Unauthorized withdrawal under Article 69(1) does not by itself logically entail holding no withdrawal permit whatsoever; `holdsExistingPermit` is modeled as an independent factual input, and when `holdsExistingPermit = .negated`, revoking a permit under serious circumstances lacks an executable permit target (`art69_withdrawal_sanction_eq`, `art69_unapproved_serious_revocation_mismatch`).
   - Article 48(1) does not restate Article 7's rural collective pond/reservoir carve-out and must be read alongside Article 4(1) of the Water Withdrawal Permit Regulations. The divergence in `art48_withdrawal_permit_eq` and `art48_art7_exemption_divergence` rests on the external assumption that a collective's river-impounding reservoir counts as direct river withdrawal (pending legal review); for an isolated collective pond/reservoir where all three direct natural sources are `.negated`, both readings agree on `(.negated, .established)` with no divergence.
4. **Institutional-reform agency names (Water Law Articles 32 and 34) and 2026-08-15 cross-law repeals (Water Law Article 81(2) and Desertification Control Law Article 46)**:
   - Articles 32 and 34 retain the pre-2018 environmental protection department title; both modules now bind formal `Interpretation.Candidate` pairs proving same-fact divergence (`art32_agency_name_candidates_disagree`, `art34_outlet_rules_eq`). Because the 2018 State Council Institutional Reform Plan simultaneously consolidated water functional zoning and sewage-outfall administration, the title-succession switch alone does not establish current inter-ministerial competence allocation.
   - Water Law Article 81(2) refers to the Water Pollution Prevention and Control Law and Desertification Control Law Article 46 lists the Environmental Protection Law, both repealed effective 2026-08-15 under Article 1242 of the Ecological Environment Code (`art81_referrals_eq`, `art46_cited_statute_in_force_eq`). The models check only that 2026-08-15 repeal transition and do not determine arbitrary historical validity or new-code succession outcomes.
5. **Non-criminal sanction silence**: Both Water Law Article 73 and Desertification Control Law Article 45 specify only criminal liability where conduct constitutes a crime. Water Law Article 73 models literal statutory silence only (`art73_embezzlement_eq`, `art73_non_criminal_literal_silence`) and **does not claim a built-in second interpretation candidate** or imply exemption under external statutes; Desertification Control Law Article 45 separately provides a dual-candidate divergence conditioned on external official identity and external disciplinary statutory basis (`art45_oversight_liability_eq`, `art45_non_criminal_gap_and_candidate_disagreement`), left pending human legal review.

### 4. Scope and Coordination with Existing Topics

- Water Law Articles 53, 67, and 71 remain covered by existing modules `CnLaw.Semantics.Ecology.Water.Facilities`, `CnLaw.Semantics.Administrative.FixedFines.Ecology`, and `WaterOutlet`.
- Desertification Control Law Articles 10, 15–17, 20–22, 24–29, 34–35, and 37–44 remain covered by existing modules `CnLaw.Semantics.Ecology.Desertification.{Treatment,Project,Remedies}` (including the private-entity non-criminal remedy analyses for Articles 37, 43, and 44 in `Desertification.Remedies`).
- Implementing regulations (such as water-withdrawal permit and river sand-mining regulations), water-resource fee-to-tax pilot tax rules, and post-edition statutory amendments outside the pinned national skeleton editions remain out of scope for separate modeling.

### 5. Additional registered theorems by article

The tables below list registered theorems omitted from the overview. Each table heading gives the namespace for its short names.

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.GeneralAndGovernance.*`) |
| --- | --- | --- |
| Water Law Art. 1 | Statutory aims of water management | `art1_purpose_iff` |
| Water Law Art. 3 | State ownership and rural collective use | `art3_ownership_and_collective_use_iff` |
| Water Law Art. 4 | Coordination of water use and protection | `art4_coordination_iff` |
| Water Law Art. 5 | Water infrastructure and planning | `art5_infrastructure_duty_iff` |
| Water Law Art. 6 | Lawful use and duties to protect water | `art6_rights_and_duty_iff` |
| Water Law Art. 8 | Water conservation and technology promotion | `art8_water_saving_iff` |
| Water Law Art. 9 | Vegetation and watershed protection | `art9_ecological_protection_iff` |
| Water Law Art. 10 | Research and technology transfer | `art10_science_support_iff` |
| Water Law Art. 11 | Recognition of achievements | `art11_reward_iff` |
| Water Law Art. 12 | Basin and territorial authority | `art12_competence_spec` |
| Water Law Art. 13 | Departmental responsibilities | `art13_division_iff` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.Planning.*`) |
| --- | --- | --- |
| Water Law Art. 14 | Basin and regional plan categories | `art14_classification_spec` |
| Water Law Art. 15 | Coordination of comprehensive plans | `art15_comprehensive_must_coordinate` |
| Water Law Art. 15 | Two constraints on regional specialist plans | `art15_regional_specialized_double_subordination` |
| Water Law Art. 16 | Water surveys, assessment and disclosure | `art16_survey_and_disclosure_iff` |
| Water Law Art. 17 | Plan approval procedures | `art17_approval_routes_spec` |
| Water Law Art. 18 | Amendments to approved plans require compliance with the plan preparation procedure and approval by the original approving authority | `art18_modification_lock_iff` |
| Water Law Art. 19 | Basin consent for projects on designated major rivers and lakes | `art19_important_river_requires_basin_consent` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.Development.*`) |
| --- | --- | --- |
| Water Law Art. 20 | Balancing interests in water development | `art20_development_iff` |
| Water Law Art. 22 | Interbasin transfer requirements | `art22_transfer_iff` |
| Water Law Art. 23 | Development limits in water-scarce areas | `art23_layout_iff` |
| Water Law Art. 24 | Water sources promoted for use | `art24_encouraged_iff` |
| Water Law Art. 26 | Ecological protection and competing uses in hydropower construction | `art26_hydropower_iff` |
| Water Law Art. 27 | Construction and impoundment arrangements after remedy approval | `art27_dam_requires_arrangement_even_with_approved_remedy` |
| Water Law Art. 27 | If a previously non-navigable river or artificial waterway becomes navigable after construction of a sluice or dam, the builder must build vessel passage facilities concurrently or reserve space for them | `art27_navigable_after_dam_iff` |
| Water Law Art. 28 | Harm from diversion, impoundment or drainage | `art28_violation_iff` |
| Water Law Art. 29 | Resettlement for water projects | `art29_resettlement_iff` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.Protection.*`) |
| --- | --- | --- |
| Water Law Art. 32 | If either the total discharge limit for key pollutants is exceeded or water quality falls short of the requirements for the designated use, the competent local water authorities at or above county level and basin management agencies must promptly report to the governments concerned for action and notify the environmental protection authorities | `art32_monitoring_alert_iff` |
| Water Law Art. 33 | Designation of drinking water protection zones | `art33_zone_duty_iff` |
| Water Law Art. 34 | Outfall prohibitions and approvals | `art34_outlet_rules_spec` |
| Water Law Art. 35 | The construction entity must take remedial measures if works occupy agricultural irrigation water sources or irrigation and drainage facilities, or adversely affect existing sources of irrigation or supply water. Compensation additionally requires loss | `art35_remedy_and_compensation_iff` |
| Water Law Art. 36 | Groundwater overuse and extraction limits | `art36_groundwater_spec` |
| Water Law Art. 37 | Prohibited floodway obstructions | `art37_floodway_bans_iff` |
| Water Law Art. 38 | Unlawful works exception to compensation for damage | `art38_illegal_facility_carveout` |
| Water Law Art. 39 | River sand extraction permits | `art39_sand_mining_iff` |
| Water Law Art. 40 | Lake and river reclamation rules | `art40_lake_vs_riverbed_asymmetry` |
| Water Law Art. 41 | Encroachment on or damage to waterworks | `art41_violation_iff` |
| Water Law Art. 42 | Waterworks safety and hazard removal | `art42_safety_iff` |
| Water Law Art. 43 | Harmful activities in protected areas | `art43_protection_violation_iff` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.AllocationAndConservation.*`) |
| --- | --- | --- |
| Water Law Art. 44 | Higher-level plans governing local supply and demand plans | `art44_local_plan_requires_superior_plan` |
| Water Law Art. 45 | Approval for boundary river projects | `art45_boundary_project_iff` |
| Water Law Art. 46 | Annual allocation and scheduling | `art46_dispatch_iff` |
| Water Law Art. 47 | Annual consumption limits | `art47_total_control_edges` |
| Water Law Art. 49 | Threshold for progressive surcharges | `art49_surcharge_edges` |
| Water Law Art. 50 | Agricultural conservation and seepage control | `art50_agricultural_saving_iff` |
| Water Law Art. 51 | Business use of items listed for phaseout | `art51_phaseout_violation_iff` |
| Water Law Art. 52 | Municipal water conservation duties | `art52_urban_saving_iff` |
| Water Law Art. 54 | Improving rural and urban drinking water conditions | `art54_improvement_iff` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.DisputesAndSupervision.*`) |
| --- | --- | --- |
| Water Law Art. 56 | Breach of restrictions pending an interregional ruling or settlement | `art56_freeze_violation_iff` |
| Water Law Art. 57 | Direct civil action without mediation | `art57_direct_suit_without_mediation` |
| Water Law Art. 58 | Duty to comply with interim measures | `art58_obedience_duty_iff` |
| Water Law Art. 59 | Duty to investigate detected violations | `art59_supervision_iff` |
| Water Law Art. 60 | Authority to take inspection measures | `art60_power_authorized_iff` |
| Water Law Art. 61 | Refusal or obstruction of lawful inspection | `art61_cooperation_violation_iff` |
| Water Law Art. 63 | Orders to correct unlawful or negligent supervision within a specified time limit | `art63_correction_order_iff` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.WaterLaw.LiabilityAndSupplementary.*`) |
| --- | --- | --- |
| Water Law Art. 64 | Criminal and disciplinary consequences | `art64_criminal_vs_disciplinary_iff` |
| Water Law Art. 65 | Two readings of the additional fine in paragraph 2 | `art65_p2_candidates_disagree` |
| Water Law Art. 66 | Fine range endpoints | `art66_fine_boundaries` |
| Water Law Art. 68 | Fines for processes, equipment and products listed for phaseout | `art68_fine_iff` |
| Water Law Art. 69 | Revocation where a serious violation involves no permit | `art69_unapproved_serious_revocation_mismatch` |
| Water Law Art. 70 | Late charges versus principal on days 500 and 501 | `art70_day500_parity_and_day501_exceeds_principal` |
| Water Law Art. 70 | Example of disjoint fine ranges for partial arrears | `art70_partial_payment_fine_base_disjoint` |
| Water Law Art. 72 | Administrative fine limits | `art72_admin_fine_boundaries` |
| Water Law Art. 73 | Textual silence on conduct below the criminal threshold | `art73_non_criminal_literal_silence` |
| Water Law Art. 74 | Liability for violence and related conduct during disputes | `art74_violence_iff` |
| Water Law Art. 75 | Exclusion of disputes within one administrative area | `art75_non_interregional_excluded` |
| Water Law Art. 76 | Civil liability for harm to public interests or others’ lawful rights | `art76_civil_liability_iff` |
| Water Law Art. 77 | Delegated penalties for sand permit violations | `art77_delegation_iff` |
| Water Law Art. 78 | Treaty priority and reservations | `art78_treaty_reservation_spec` |
| Water Law Art. 79 | Definition of water projects | `art79_water_project_iff` |
| Water Law Art. 80 | Referral for seawater matters | `art80_seawater_referral_eq` |
| Water Law Art. 81 | Temporal limit on the reference to the Water Pollution Prevention and Control Law | `art81_water_pollution_repeal_boundary` |
| Water Law Art. 82 | Retained commencement date and amendment date | `art82_retained_effective_date_split` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.DesertificationControl.GovernanceAndPlanning.*`) |
| --- | --- | --- |
| Desertification Control Law Art. 1 | Statutory aims of desertification control | `art1_purpose_iff` |
| Desertification Control Law Art. 2 | General and statutory desertification | `art2_general_vs_statutory_desertification_separation` |
| Desertification Control Law Art. 3 | Compliance with all seven principles | `art3_all_principles_iff` |
| Desertification Control Law Art. 4 | Reporting by local governments at or above county level in desertified areas | `art4_county_report_duty_iff` |
| Desertification Control Law Art. 5 | Coordination of responsible agencies | `art5_coordination_iff` |
| Desertification Control Law Art. 6 | Land users’ prevention and restoration duties | `art6_land_user_duties_iff` |
| Desertification Control Law Art. 7 | Support for research, outreach and international cooperation | `art7_support_iff` |
| Desertification Control Law Art. 8 | Recognition and enhanced rewards | `art8_tiered_rewards_iff` |
| Desertification Control Law Art. 9 | Public education on desertification | `art9_education_iff` |
| Desertification Control Law Art. 11 | Approval of plan amendments | `art11_modification_lock_iff` |
| Desertification Control Law Art. 12 | Municipal and county plans cannot independently determine the boundaries of closed protection zones | `art12_municipal_county_cannot_set_closed_zone` |
| Desertification Control Law Art. 13 | Alignment with land use plans | `art13_alignment_iff` |
| Desertification Control Law Art. 14 | Two reporting channels for monitoring results | `art14_dual_reporting_iff` |
| Desertification Control Law Art. 18 | Grassland stocking limits | `art18_carrying_capacity_edges` |

| Article | Subject | Theorem (`CnLaw.Semantics.Ecology.DesertificationControl.MeasuresAndLiability.*`) |
| --- | --- | --- |
| Desertification Control Law Art. 30 | Desertified land as a condition for restoration duties | `art30_requires_desertified_land` |
| Desertification Control Law Art. 31 | Voluntary participation in restoration by rural collectives | `art31_voluntary_prerequisite` |
| Desertification Control Law Art. 32 | Budget and project allocations | `art32_budget_iff` |
| Desertification Control Law Art. 33 | Exemption from all taxes during investment and discretionary exemption from or reduction of the relevant taxes after the investor earns a certain level of returns | `art33_mandatory_vs_discretionary_tax_split` |
| Desertification Control Law Art. 36 | Research and technology incentives | `art36_research_incentive_iff` |
| Desertification Control Law Art. 46 | Temporal limit on the reference to the Environmental Protection Law | `art46_environmental_law_repeal_boundary` |
| Desertification Control Law Art. 47 | Retained commencement date and amendment date | `art47_retained_effective_date_split` |
