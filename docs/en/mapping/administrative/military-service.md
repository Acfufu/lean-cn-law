---

## Military Service Law: Registration Year, Conscription Age Window, Exclusions and NCO Resettlement

### 1. Legal authorities and versions

- Law: Military Service Law of the People's Republic of China (revised 2021-08-20).
- Law identifier: `cn_04_006`.
- Scope: Article 5(2)–(3), Article 15(1), Article 20, Article 23, Article 24,
  Article 27(2), Article 54(2)–(6). Article 27(3) provides interpretive context only.
- Effective: 2021-10-01.
- Corpus anchor: `lexifina/china-law@8cfb75cfc5`, path `法律/兵役法/`.
- Source verification date: 2026-12-13. Provisions discussed in section 6 were revisited on 2026-12-14.
- Official source:
  http://www.npc.gov.cn/npc/c2/c30834/202108/t20210820_313076.html

Companion norms (checked verbatim against the same pinned mirror):

| Norm | Version | Provisions checked | Finding |
|---|---|---|---|
| Regulation on Conscription Work | revised 2023, effective 2023-05-01 | Art. 11(1) | Restates the registration class as "male citizens reaching 18 by 31 December of the year"; sets no counting rule for the conscription age ceiling |
| Regulation on the Resettlement of Veterans | effective 2024-09-01 | Arts. 20, 25, 36, 38(1)–(2) | Assigned-employment conditions match the Law. Retirement requires intermediate grade or above. State support eligibility is assessed separately. |
| Veterans Protection Law | effective 2021-01-01 | Arts. 22, 24 | Leaves the conditions of each resettlement mode to "relevant laws and regulations"; adds no NCO retirement condition |

Neither regulation has a repository identifier yet; the module marks them with
`LawIdentity.pending` rather than presenting them as registered sources.

### 2. Module

- Lean file:
  `CnLaw/Semantics/Administrative/MilitaryService/ConscriptionAndNcoResettlement.lean`
- Import path:
  `CnLaw.Semantics.Administrative.MilitaryService.ConscriptionAndNcoResettlement`
- Namespace: `CnLaw.Semantics.MilitaryService`
- Source–reading bindings (all `@[legal_model]`; every substantive judgment is referenced directly by a binding):
  `registrationModel` (Art. 15), `ageEligibilityModel` (Art. 20), `exclusionModel` (Arts. 5, 24),
  `deferralModel` (Art. 23), `monthlyModel` (Art. 54(2)), `assignedModel` (Art. 54(3) and Reg. Art. 25),
  `lawRetireModel` (Art. 54(4)), `regRetireModel` (Reg. Art. 36), `fallbackModel` and `fallbackByGradeModel` (Art. 54(5)–(6)),
  `regFallbackModel` (Reg. Arts. 20, 38).
- `python scripts/build_norm_verify.py --report`: no unbound-model warnings for this module; every binding is
  `PENDING` (no independent Norm comparison snapshot yet; both regulations await registration), and no
  independent semantic comparison is claimed.

### 3. Element mapping

| Legal element | Lean definition or field | Modelled meaning |
|---|---|---|
| Initial registration year (Art. 15(1)) | `mustRegisterIn` | Assuming 31 December counts, male and in birth year plus 18 |
| Education relaxation class (Art. 20(1)) | `Education` | Standard / regular-college graduate / postgraduate; membership determined externally |
| Age ceiling | `Education.cap` | 22 / 24 / 26, the maximum relaxation the Law permits |
| Two readings of "以前" / "放宽至" | `CapReading`, `withinCap` | Inclusive `age ≤ cap`; exclusive `age < cap` |
| Window from age 18 | `adultWindow` | At least 18 and within the applicable ceiling |
| Conscription age requirement (Art. 20) | `ageEligible` | Men within the window; women additionally need military need; age 17 needs military need and consent |
| Barred from service (Art. 5(3)) | `barred` | Deprived of political rights by law |
| Exempt (Art. 5(2)) | `exempt` | Serious physical defect or disability making the person unfit |
| Not conscripted (Art. 24) | `notConscripted` | Currently subject to lawful supervisory investigation, criminal investigation, prosecution or trial on suspicion of a crime, or currently serving a sentence of imprisonment, criminal detention or public surveillance |
| Conscriptable | `conscriptable` | Age requirement met and none of the three grounds applies |
| Deferral available (Art. 23) | `deferralAvailable` | Presupposes conscriptability; sole worker supporting the household; permissive, not mandatory |
| NCO grade | `NcoGrade` | Junior / intermediate or above; the Law's Art. 54 does not distinguish, Regulation Art. 36 does |
| Monthly retirement pay (Art. 54(2)) | `lawMonthly` | "Prescribed years of service", determined externally |
| Assigned employment (Art. 54(3)) | `lawAssigned` | 12 years, or other conditions prescribed by the State |
| Retirement (Art. 54(4)) | `lawRetire` | 30 years, age 55, or other conditions prescribed by the State |
| Self-employment fallback (Art. 54(5)–(6)) | `lawSelfEmployed`, `lawSelfEmployedByGrade` | When (2)–(4) do not apply, the first reading treats disability arising from combat, duty or illness as sufficient for (5). The second also requires an available placement based on the assessed disability grade. |
| Regulation assigned employment (Art. 25(1)) | `regAssigned` | 12 years, or items (2)–(6) |
| Regulation retirement (Art. 36) | `regRetire` | Intermediate-or-above NCO aged 55 or with 30 years, or other retirement conditions |
| Regulation self-employment (Arts. 20(1), 38) | `regSelfEmployed` | No eligibility for monthly pay, assigned employment, retirement or state support. Disability grade and support eligibility are assessed externally. Disability (`disabled`) alone does not establish eligibility (`supportQualified`). |

`educationCapsMapping` pairs the two education categories in Art. 20(1) with the ceilings computed by `Education.cap` (24 and 26). `retirementGradeMapping` covers the intermediate-or-above group in Regulation Art. 36. The default branch, both interpretive choices and the junior comparison group are outside these express lists. `capCandidatesModel` binds both open readings to Art. 20(1).

The annual model assumes that 31 December counts. Article 11 repeats the wording and cannot resolve inclusion. Birth year alone cannot distinguish 30 from 31 December or establish that registration occurred.
Before applying Articles 23 and 24, the caller must verify initial registration and a positive preliminary screening under [Article 21(1)](https://www.gfbzb.gov.cn/zbbm/zcfg/byfg/202108/20210821/2100962138.html). The maximum window assumes one comparison for all three ceilings. Prior call-up in the relevant year and actual extensions require separate checks. Disagreement at a ceiling grants no exemption.

### 4. Public theorems and anonymous regressions

All theorems are in `CnLaw.Semantics.MilitaryService`.

| Theorem or regression | Provision | What is verified |
|---|---|---|
| `mustRegisterIn_iff` | Art. 15(1) | The registration duty holds exactly for men in birth year plus 18 |
| `registration_year_unique` | Art. 15(1) | Each male citizen has a single initial registration year |
| Anonymous `example` | Art. 15(1) | A man born in 2008 registers in 2026, not 2025 or 2027; women bear no duty under this paragraph |
| `withinCap_inclusive` | Art. 20(1) | The inclusive reading is equivalent to `age ≤ cap` |
| `withinCap_exclusive` | Art. 20(1) | The exclusive reading is equivalent to `age < cap` |
| `withinCap_inclusive_iff` | Art. 20(1) | The inclusive reading adds exactly the point "age equals the ceiling" |
| `militaryAdultWindow_iff` | Art. 20(1) | The adult window depends only on age, education and the chosen ceiling comparison |
| `militaryAgeEligible_iff` | Art. 20(1)–(3) | Women in the adult window require military need for women. At 17 either sex requires military need for minors and consent |
| `cap_window_monotone` | Art. 20(1) | Under either reading, standard ⊆ college graduate ⊆ postgraduate |
| `readings_agree_off_cap` | Art. 20 | When the age is not the ceiling, both readings agree on every fact combination |
| `minor_channel_adjacent` | Art. 20(1), (3) | The age-17 channel adjoins the age-18 window without overlap |
| `under_seventeen_ineligible` | Art. 20 | Age 16 or below is outside the window under both readings |
| `over_max_cap_ineligible` | Art. 20(1) | Age 27 or above is outside the window under every reading and education class |
| Anonymous `example` | Art. 20 | Boundary witnesses at 17/18, military need for women at 19, 21/22/23, 24/25, 26/27 and for the female and age-17 conditions |
| Anonymous `example` | Art. 20(1) | At age 20 both candidate readings agree and yield a definite conclusion |
| `no_conclusion_at_cap` | Art. 20(1) | For a standard male aged 22 the two open readings give opposite results, so no definite conclusion |
| `cap_readings_disagree` | Art. 20(1) | The two readings genuinely disagree on the standard male domain |
| `militaryBarred_eq` | Art. 5(3) | The bar depends only on deprivation of political rights by law |
| `militaryExempt_eq` | Art. 5(2) | Exemption depends only on unfitness under this paragraph |
| `militaryNotConscripted_iff` | Art. 24 | This ground applies exactly when the specified proceedings or sentence are ongoing |
| `conscriptable_iff` | Arts. 5, 24 | Full characterisation of conscriptability |
| `each_exclusion_blocks` | Arts. 5, 24 | Each of the four grounds independently blocks conscription |
| `militaryDeferralAvailable_iff` | Art. 23 | For a verified applicant, deferral is available exactly when conscriptable and the sole worker supporting the household |
| `deferral_presupposes_conscriptable` | Art. 23 | Deferral availability implies conscriptability; deferral is not an exclusion |
| Anonymous `example` | Arts. 5, 23, 24 | The bar and exemption are tested separately. A conscriptable man aged 20 who is not the sole worker cannot defer under this article |
| `assigned_equivalent` | Art. 54(3); Reg. Art. 25 | The Law and the Regulation agree on assigned employment for all inputs |
| `regRetire_implies_lawRetire` | Art. 54(4); Reg. Art. 36 | Meeting the Regulation’s retirement test implies meeting the statutory model’s test |
| `retire_agree_intermediate` | Art. 54(4); Reg. Art. 36 | For intermediate-or-above NCOs the two retirement conditions coincide |
| `retire_grade_specialization_iff` | Art. 54(4); Reg. Art. 36 | The grade requirement changes the result exactly for junior NCOs who have no other retirement grounds and meet either threshold (30 years of service or age 55) |
| `law_cap_reaches_retirement` | Arts. 27(2), 54(4) | Every NCO at the general service ceiling meets the Law's retirement condition |
| `reg_junior_cap_not_retirement` | Reg. Art. 36 | A junior NCO at the same ceiling is not retired by years or age under the Regulation |
| `law_conditions_overlap` | Art. 54(3)–(4) | With 30 years both assigned employment and retirement apply; the Law sets no priority |
| Anonymous `example` | Art. 54 | Boundaries at 11/12 and 29/30 years of service and ages 54/55. Monthly pay eligibility alone or disability alone excludes the fallback under the first reading. |
| Anonymous `example` | Art. 54(4); Reg. Arts. 25, 36 | Junior NCO, 30 years, age 48: meets the general retirement condition and qualifies for assigned employment under the Regulation |
| Anonymous `example` | Art. 54(4), (6); Reg. Arts. 20, 36 | Junior NCO, 3 years, age 55: meets the general retirement condition and qualifies for self-employment under the Regulation |
| `selfEmployed_agree_if_retire_agree` | Art. 54(5)–(6) and Reg. Arts. 20, 38 | Monthly pay and assigned employment already agree. The fallbacks agree if retirement decisions agree and `n.disabled = n.supportQualified`. |
| `militaryFallbackByGrade_iff` | Art. 54(5)–(6) | Under the placement reading, fallback applies exactly when (2)–(4) all fail and either disability is absent or no placement is available for the grade |
| `disability_readings_diverge` | Art. 54(5)–(6) | When (2)–(4) do not apply and no placement is available for the assessed disability grade, only the second reading gives a disabled NCO the fallback. |
| Anonymous `example` | Art. 54 and Reg. Arts. 20, 25, 36, 38 | Neither junior NCO qualifies for retirement. Only the grade 7 case reaches the regulatory fallback and separates the two readings of the Law. |
| Anonymous `example` | Law and both regulations | Verify article numbers for each source fragment |

Representative theorem:
`CnLaw.Semantics.MilitaryService.retire_grade_specialization_iff`.

### 5. Boundaries and non-vacuous witnesses

Local fixture `baseApplicant`: aged 20, male, standard education, no exclusion ground.

| Change | Inclusive reading | Exclusive reading |
|---|---|---|
| None (age 20) | Conscriptable | Conscriptable |
| Age 17, military need only or consent only | No | No |
| Age 17, military need and consent | Conscriptable | Conscriptable |
| Age 22 | Conscriptable | No |
| Age 23 | No | No |
| College graduate, age 24 / 25 | Yes / No | No / No |
| Postgraduate, age 26 / 27 | Yes / No | No / No |
| Female, no military need | No | No |
| Female, military need | Conscriptable | Conscriptable |

Local fixture `baseNco`: intermediate-or-above NCO, 10 years of service, aged 36, no other conditions, not disabled.

| Facts | Law Art. 54 | Veterans Resettlement Regulation |
|---|---|---|
| Base (10 years, aged 36) | Self-employment | Self-employment |
| 11 / 12 years | No assignment / assigned employment | Same |
| Intermediate or above, 29 / 30 years | Not retired / retired | Same |
| Intermediate or above, aged 54 / 55 | Not retired / retired | Same |
| Junior, 30 years, aged 48 | Retired | Not retired; 12 years met, assigned employment |
| Junior, 3 years, aged 55 | Retired | Not retired, not assigned; self-employment |
| Junior, 5 years, aged 23, duty-related disability grade 4 | Neither reading applies (6) | Eligible for state support under Art. 38(1), no fallback |
| Junior, 5 years, aged 23, duty-related disability grade 7 | Disability alone excludes (6) under the first reading. The second allows (6) because no placement is available for this grade. | Ineligible for state support, self-employment fallback applies |

Neither case qualifies for monthly pay, assigned employment or retirement. Regulation Art. 25(1)(5) covers only combat-related disability grades 5–8. Art. 36 requires intermediate rank or above.
The grade 7 case independently assumes a finding that no placement is available for that disability grade. Both readings of Art. 54(5) remain open. The difference does not establish a legislative defect.

### 6. Interpretive assumptions and open questions

**Article 20(1) — “二十二周岁以前” (`interpretiveGap`)**

Neither the Law nor Article 11 of the Regulation on Conscription Work specifies whether age 22 is included.
[Civil Code Article 1259](https://fjca.miit.gov.cn/zwgk/zcwj/wjfb/art/2020/art_9f0ef44677164c5eb3a5585bf82a07cb.html) applies only to terms used in civil law (“民法所称”) and omits “以前”.
It serves only as a drafting reference and does not apply directly to the Military Service Law.
The wording must be read in context and in light of the provision’s purpose. Annual conscription orders
are outside the corpus. Both `Interpretation.Candidate` readings remain `admissibleOpen`.
At age 22, a standard male applicant meets the inclusive test and fails the exclusive test
(`no_conclusion_at_cap`). The model applies the same comparison to the relaxed ceilings of 24 and 26.
Away from each ceiling the readings agree (`withinCap_inclusive_iff`, `readings_agree_off_cap`).

**NCO retirement — textual differences and limits of authority**

[Military Service Law, Article 27 (2021 revision)](https://www.gfbzb.gov.cn/zbbm/zcfg/byfg/202108/20210821/2100962138.html), paragraphs 2 and 3 in the original Chinese:

> 军士实行分级服现役制度。军士服现役的期限一般不超过三十年，年龄不超过五十五周岁。
>
> 军士分级服现役的办法和直接从非军事部门招收军士的办法，按照国家和军队有关规定执行。

Article 54(4) sets the general retirement rule for NCOs.
[Article 36 of the Regulation on the Resettlement of Veterans](https://www.mva.gov.cn/gongkai/zfxxgkpt/fdzdgknr/fgzc/202408/t20240815_434288.html)
applies the service and age thresholds to intermediate-grade and higher NCOs.
Treating the grade restriction as authorized implementation is an interpretive assumption. Article 27(3) concerns graded service and alone cannot settle the validity of a retirement restriction. Whether a junior NCO could actually reach either threshold remains unverified.

`retire_grade_specialization_iff` identifies exactly when implementation by grade changes the result.
The NCO must be junior, have no other retirement grounds and meet at least one threshold
(30 years of service or age 55). The two hypothetical witnesses illustrate assigned employment
and self-employment under the Regulation.

Assigned employment and retirement may overlap (`law_conditions_overlap`). The model assigns no priority. Equivalent work tests share an external input for other conditions and cannot verify its completeness.
The two ledgers record the disability disagreement as a conditional lead for review. Eligibility for state support requires a separate finding. Agreement on retirement and equality of the disability and support flags suffice for matching fallbacks. Necessity remains unproved.

### 7. Interpretation and scope limits

1. Ages and service lengths are whole years; an age is reached on the birthday itself.
   The criminal-law convention of counting from the day after the birthday is not imported
   (legal term relativity).
2. "Military need", "consent", "sole worker supporting the household", "unfit for service", "other conditions
   prescribed by the State" and "prescribed years of service" are externally determined inputs;
   the module neither presumes nor denies them.
3. "May be relaxed" in Article 20 is a ceiling of discretion; the actual relaxation follows
   the year's conscription order. The module only decides the maximum window the Law permits.
4. Whether a person may be conscripted after an Article 24 ground ends is not addressed.
5. The module does not cover the Article 17 deadlines for updating registration, Article 53
   conscript resettlement, Article 55 officer resettlement, or the penalties in Articles 57–59.

These readings remain open to review.

### 8. Verification and registration

Semantic coverage registration:
`data/semantic_coverage/military-service.json`.

Articles 5, 15, 20, 23, 24, 27 and 54 are registered, with 15 theorem entries.

Verification: the module compiles under the pinned Lean 4.36.0 with no errors or warnings;
the axioms of all 31 public theorems are limited to `{propext, Classical.choice, Quot.sound}`;
In earlier testing, 13 deliberate mutations (changed threshold values, removed grade restriction, changed comparison,
removed conditions or grounds) were each injected locally, each caused a build failure, and all
were reverted.
