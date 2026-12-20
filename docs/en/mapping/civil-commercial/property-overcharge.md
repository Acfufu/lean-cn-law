---

## Unlawful Property Service Charges (PropertyOvercharge)

### Normative sources

- Corpus key / pending law identity: `property_service_interp` (not a registered national-library ID).
- Article: 2, both paragraphs.
- Instrument: Interpretation of the Supreme People's Court
  on Several Issues Concerning the Application of Law in
  the Trial of Property Service Disputes.
- Version: 2020 revision, effective January 1, 2021.
- Amending decision: Fa Shi [2020] No. 17.
- Official source:
  https://www.court.gov.cn/zixun/xiangqing/282621.html
- Historical provision: Article 5 of the 2009 interpretation.
  https://www.court.gov.cn/zixun/xiangqing/67.html
- Related provisions: Civil Code Articles 278 and 944.
- Background provisions: Articles 938 and 939.
- Civil Code adopted May 28, 2020,
  effective January 1, 2021.
- Official Civil Code text:
  https://ipc.court.gov.cn/zh-cn/news/view-371.html

English descriptions are explanatory translations.
The authoritative Chinese normative text controls.

### Scope

The model distinguishes unlawful expansion of charging
scope, unauthorized rate increases and duplicate charging.

It separately evaluates a defence against outstanding
unlawful charges and a request for restitution of
unlawful charges already collected.

Ordinary debt collection, rate setting, limitation
periods, arbitration agreements and enforcement
calculations remain outside this module.

### Model and evidence

Lean module:

`CnLaw.Semantics.CivilCommercial.Contracts.PropertyOvercharge`

Namespace:

`CnLaw.Semantics.PropertyOvercharge`

The `Evidence` type distinguishes:

- `yes`: an established affirmative finding.
- `no`: an established negative finding.
- `unknown`: insufficient evidence for either finding.

An unknown finding is not an established negative finding.

Failure to establish one claim does not establish an
opposing claim.

All monetary values are exact natural numbers in
Chinese RMB fen.

`ChargeFacts` concerns one disputed charge component,
rather than the entire property service invoice.

Different service items, billing periods and legitimate
instalments do not automatically constitute duplicate
charging.

### S1: Expanded scope, unauthorized increases,
### duplicate charges and valid adjustments

#### Neutral review question

What factual and legal conditions distinguish valid
charges from prohibited expansion, increases or
duplicate charging under Article 2?

#### Normative correspondence

`breach` independently evaluates violations of the
contract, laws, regulations and departmental rules.

An established violation of any one applicable source
is sufficient to establish the corresponding violation.

`ChargeKind.scopeExpansion` and `ChargeKind.duplicate`
represent distinct disputed charging patterns.

Additional items or multiple payments alone do not
establish an unlawful charge.

`collectiveDecision` receives an independently
established Article 278 collective-decision finding.

For major matters within Article 278(1)(9):

1. Participation must reach two thirds or more in both
   exclusive floor area and owner numbers.
2. Approval must exceed half of both participating
   exclusive floor area and participating owners.
3. Voting qualifications, totals and legal validity
   require independent verification.

The module does not duplicate general voting arithmetic.

`validAdjustment` additionally requires satisfaction
of the other applicable adjustment requirements and
absence of an established independent violation.

#### Single-variable counterexamples

- Changing only the contract-violation finding changes
  the classification of an expanded charge.
- Changing only that finding changes the classification
  of duplicate charging.
- Changing only collective approval distinguishes
  an unauthorized increase from a valid adjustment.
- Collective approval does not cure an independent
  regulatory violation.
- Missing voting evidence does not establish either
  approval or absence of approval.

#### Parallel interpretations and legal review

Strict reading: `AdjustmentReading.strict`.

A substantive adjustment to the property service fee
requires the applicable collective-decision procedure.

Existing-term reading: `AdjustmentReading.existingTerm`.

Implementation of an independently established lawful
and already effective pricing mechanism might not
constitute a new major adjustment decision.

The second reading is a candidate for legal review,
not an established general exception endorsed by the
Supreme People's Court.

A unilateral adjustment clause, a provider's notice,
or actual payment does not independently establish
`existingTermImplementation`.

Neither reading cures an established independent
violation of mandatory requirements.

Review question: how should implementation of an
existing lawful pricing mechanism be distinguished
from a new substantive adjustment, particularly where
the scope or validity of prior authority is disputed?

Classification: candidate `interpretiveGap`,
pending independent legal review.

The divergence is explicitly represented by
`readings_diverge`.

#### Theorems

All names below belong to
`CnLaw.Semantics.PropertyOvercharge`.

- `both_yes_iff`
- `either_yes_iff`
- `breach_iff`
- `expansion_rule`
- `duplicate_rule`
- `increase_rule`
- `strict_no_collective_decision`
- `effective_adjustment_not_illegal`
- `readings_diverge`
- `missing_vote_remains_unknown`

### S2: Outstanding and collected unlawful charges

#### Neutral review question

Where an invoice contains both lawful service fees and
unlawful charges, may the owner resist the outstanding
unlawful component and recover the component already
collected?

#### Normative correspondence

Article 2, paragraph 1:

`defenseSupport` evaluates an unlawful charge,
an outstanding disputed demand and the owner's
illegal-charge defence.

Article 2, paragraph 2:

`refundSupport` evaluates an unlawful charge,
actual collection and a request for restitution.

`refundFen` returns a quantified amount only where
the restitution ground is established and the
collected unlawful amount has independently been
established as a positive integer number of fen.

Entitlement and quantification remain distinct.

Different outstanding and collected components may
coexist in a partly paid invoice.

The same amount must not be counted both as outstanding
and as collected.

Transaction deduplication and allocation between
billing components are external evidence requirements,
not functions implemented by this module.

#### Single-variable counterexamples

- Changing only actual collection changes the
  restitution assessment.
- Changing only the restitution request changes the
  corresponding support assessment.
- Payment of a lawful charge does not establish an
  Article 2 restitution ground.
- An established restitution ground with an unknown
  amount does not produce a quantified result.
- Zero and one fen are tested as exact amount boundaries.

#### Other reasonable interpretations

The procedural treatment of set-off, renewed demands
for previously paid amounts and declaratory claims
depends on the actual relief sought.

This model covers the two core scenarios without
excluding other legally available remedies.

Limitation periods, set-off and independent disputes
about the recoverable amount remain subject to the
corresponding legal rules.

#### Cross-article consistency

Article 278:

A provider's unilateral notice does not establish
a binding substantive fee adjustment in the absence
of the required lawful collective decision.

Article 944:

`nonUseDefenseExcluded` concerns a lawful agreed
charge component, conforming service, and a defence
based solely on non-use or lack of need.

The ordinary payment obligation does not remove the
defence or restitution grounds for an unlawful
charge under Article 2.

`art944_compatible_with_article2` proves that these
rules can coexist for distinct components of an invoice.

#### Theorems

- `article2_remedies_iff`
- `unpaid_only_no_refund`
- `collection_unknown`
- `refund_exact_fen`
- `refund_amount_missing`
- `refund_zero_not_positive_award`
- `art944_non_use_iff`
- `art944_compatible_with_article2`

### Versioned sources and architecture associations (#1864)

- `art2DefenseSource` and `art2RefundSource`: both use
  `.pending "property_service_interp" "最高人民法院关于审理物业服务纠纷案件适用法律若干问题的解释"`,
  edition `2020-12-23` (amending decision Fa Shi [2020] No. 17),
  effective 2021-01-01, Article 2 paragraphs 1 and 2, respectively.
  A corpus key in `corpus/manifest.json` does not establish national-library
  registration. The identity remains pending registration; no new
  interpretation or duplicate coverage identifier is introduced, and the
  original `provisionId` is unchanged.
- `art278MajorSource`, `art278VotingSource`, and `art944PaymentSource`:
  Civil Code `.registered "cn_03_001"`, edition `2020-05-28`, effective 2021-01-01;
  Article 278(1)(9), Article 278(2), and Article 944(1), respectively.
  They are related or companion provisions, not additional coverage
  registrations. Article 278(1)(9) does not expressly mention fee
  adjustments; both readings still require legal review.

The two express lists in Article 2(1) are associated with actual typed
`LegalModel` values and `EnumerationMapping` witnesses:

| Source term | Typed value |
| --- | --- |
| 擅自扩大收费范围 | `ChargeKind.scopeExpansion` |
| 提高收费标准 | `ChargeKind.rateIncrease` |
| 重复收费 | `ChargeKind.duplicate` |
| 物业服务合同约定 | `ViolationBasis.contract` |
| 法律 | `ViolationBasis.law` |
| 法规 | `ViolationBasis.regulation` |
| 部门规章 | `ViolationBasis.departmentalRule` |

The first three are charging actions; the remaining four are normative
violation grounds (non-actions). `chargeKindMapping` and
`violationBasisMapping` cover the respective listed values exactly.
Ordinary charges, unknown evidence and the two interpretation labels
are not express statutory items. `chargingActionBinding` maps abstract
change and charging demand/collection concepts without asserting that
both occurred, changing the local classification, or conferring power.
`basisEvidenceBinding` projects the four original evidence fields;
`listed_bases_reconstruct_breach` connects the complete listed grounds
to the original three-valued test, including negative and unknown evidence.

The `expected` values of `breachBinding`, `adjustmentAuthorityBinding`,
`validAdjustmentBinding`, `illegalChargeBinding`, `defenseBinding`,
`refundBinding`, `refundFenBinding`, and `normalFeeBinding` are the
original executable functions. `remediesStatementBinding` carries the
actual proposition of `article2_remedies_iff`. `rateCandidateBinding`
binds the original candidate function. One substantive
`rateReviewBinding : LegalModel RateReview` now groups the divergence and
status assessments of those same candidates instead of two overlapping
`LegalModel Prop` bindings. `RateReview.disagreement` is the original
proposition of disagreement on the common rate-increase domain;
`RateReview.candidateNotCurrent` is the proposition of exclusion from the
current rule set for each reading. These are independently inspectable
result fields, not type aliases or labels introduced solely to bypass
duplicate detection. `rate_review_disagreement_projection` preserves the
entire original disagreement proposition; `rate_review_status_projection`
proves pointwise equality of the status proposition for every reading;
`rate_review_all_status_projection` recovers the original universally
quantified status proposition. The original `rate_disagreement` and
`rate_candidates_unverified` directly prove the two projected judgments.
The original synthetic existing-term witness still supports the strict
classification and refutes the existing-term classification, while both
candidates remain outside the current rule set. Disagreement does not
establish adoption or exclusion. The original identifiers
`property_service_interp:2`, `property-rate-strict`, and
`property-rate-existing-term` are retained. Association does not constitute
legal adoption. Original theorems, substantive example assertions,
preconditions and legal effects remain unchanged.

### Official case calibration

Supreme People's Court, second batch of typical
property-related dispute cases, Case 1:

Zeng v. a certain operation and management centre,
property service contract dispute.

Published December 4, 2026.

https://www.court.gov.cn/zixun/xiangqing/519391.html

Published facts:

- Original rate: 1800 fen per month per square metre.
- First adjusted rate: 2500 fen per month per square metre.
- Second adjusted rate: 2000 fen per month per square metre.
- Adjustment without a collective decision of the owners.
- Total payments: 1328400 fen.
- Court-confirmed restitution: 157440 fen.

The full verification suite compiles the case facts and refund assertions in
`CnLaw/Examples/PropertyOvercharge.lean`. The standalone replay uses the same inputs.

```bash
lake build CnLaw.Examples.PropertyOvercharge
lake env lean --run tests/judgments/PropertyOvercharge.lean
```

The value of 157440 fen is a published judicial
finding, not an amount reconstructed from the floor
area, months and aggregate payments.

Unpublished voting statistics, billing details and
other adjustment requirements remain unknown.

The facts span January 1, 2021. The replay follows
the published judicial reasoning without creating
a separate retroactivity rule.

Supreme People's Court typical property service
contract dispute cases, published December 8, 2025:

https://www.court.gov.cn/zixun/xiangqing/483521.html

Cases 1 and 2 provide contextual calibration of the
ordinary payment obligation and collection boundaries.

They do not supply a direct restitution amount
for this module.

No direct corresponding sample was identified in the
specified case collections for expanded charging scope,
duplicate charging, valid adjustments, implementation
of existing pricing mechanisms or outstanding unlawful
charge defences.

Those scenarios have synthetic tests only and must
not be marked as verified judicial replays.

`rate_disagreement` witnesses divergent classifications on the same rate-increase domain. By `rate_candidates_unverified`, neither reading enters the current rule set. Both await legal review.
