---

## Estate Partition Methods and Disposition Rights of a Remarried Surviving Spouse

### Legal Sources

- Civil Code of the People's Republic of China, Article 1156, paragraphs 1 and 2, and Article 1157, effective January 1, 2021. [Official text](https://ipc.court.gov.cn/zh-cn/news/view-371.html)
- Supreme People's Court Interpretation (I) on the Application of the Succession Book of the Civil Code, Fa Shi [2020] No. 23, Article 42, effective January 1, 2021. [Official text](https://www.court.gov.cn/zixun/xiangqing/282091.html)
- Repository corpus: `corpus/civil_code_succession.md` and `corpus/civil_code_succession_interp1.md`.
- Lean module: `CnLaw/Semantics/CivilCommercial/Succession/EstatePartitionMethods.lean`.
- Namespace: `CnLaw.Semantics.EstatePartitionMethods`.

### Factual Preconditions and Evidence Semantics

Inputs represent partition proposals after the estate has been identified, property classifications, relevant actors, and externally assessed facts. The model does not redetermine ownership.

`Evidence` distinguishes confirmed affirmation, confirmed negation, pending verification, and conflicting evidence. Aggregation of requirements prioritizes conflicts, then confirmed failures, then pending verification. Aggregation of applicability conditions excludes the provision when any necessary condition is conclusively absent. These are modeling conventions rather than statutory rules of evidentiary priority.

In `Option Evidence`, `none` denotes inapplicability of the modeled provision, not the absence of rights under other legal grounds.

### Article 1156, Paragraph 1: General Partition Requirements

The general requirements concern production and living needs and preservation of the estate's utility. Judicial involvement is not a prerequisite.

`generalReview` receives an overall assessment of production and living needs and an assessment of preservation of utility. No specific weighting of interests is prescribed.

### Article 1156, Paragraph 2: Property Unsuitable for Partition

`methodRoute` distinguishes valuation-based settlement, compensation, co-ownership, and other methods.

Where unsuitability for partition is confirmed, valuation-based settlement, co-ownership, and compensation confirmed to be appropriate qualify as expressly enumerated candidate methods.

Candidate status does not mandate selection or establish overall legality. Unenumerated methods remain unresolved: omission from the enumeration implies neither prohibition nor permission. Appropriateness of compensation is externally assessed; no amount is calculated.

### Succession Interpretation (I), Article 42: Judicial Partition of Special Property

`courtScope` covers partition by a people's court of houses, means of production, or property required for a particular occupation.

Property classifications are externally established applicability labels. The categories may overlap in reality; confirmed membership in any one category suffices. The `other` label denotes confirmed exclusion from all three categories.

`courtReview` separately assesses whether the handling is based on beneficial utilization of the property and the heirs' actual needs, and whether the interests of all heirs are taken into account.

Nonjudicial partition falls outside this specific provision but remains subject to the general requirements of Article 1156. The model establishes no priority among methods and does not automatically select a recipient.

### Article 1157: Disposition Rights and Noninterference

`spouseScope` separately verifies the death of a spouse, remarriage of the surviving spouse after that death, and whether the property has already been inherited by the surviving spouse.

`dispositionRight` represents the specific statutory protection of disposition rights. `nonInterferenceDuty` represents the prohibition against interference by organizations or individuals. `interferenceReview` separately evaluates the factual occurrence of interference.

Absence of remarriage or of the inherited-property condition only excludes this particular protection route. It does not imply the absence of disposition rights.

### Theorem Mapping

All theorems below belong to the namespace identified above.

| Lean theorem | Legal basis and formalized conclusion |
|---|---|
| `meet_yes_iff` | Aggregation of two requirements is affirmatively satisfied if and only if both requirements are affirmatively satisfied. |
| `meet_conflict_iff` | Aggregation of two requirements reports conflicting evidence if and only if at least one requirement has conflicting evidence. |
| `scope_meet_yes_iff` | Aggregation of two applicability conditions is affirmative if and only if both conditions are confirmed. |
| `all_three_yes_iff` | Aggregation of three requirements is affirmatively satisfied if and only if all three are affirmatively satisfied. |
| `general_review_iff` | Article 1156(1): the general requirements are affirmatively satisfied if and only if benefit to production and living needs and preservation of estate utility are both confirmed. |
| `method_named_iff` | Article 1156(2): enumerated candidate status holds if and only if unsuitability for partition is confirmed and the method is valuation-based settlement, co-ownership, or compensation confirmed to be appropriate. |
| `method_outside_iff` | The special-method route is inapplicable if and only if unsuitability for partition is conclusively absent. |
| `method_open_iff` | The method remains openly unresolved if and only if unsuitability for partition is confirmed and the method is unenumerated. |
| `method_evidence_boundaries` | For every method and compensation assessment, pending or conflicting evidence of unsuitability produces the corresponding pending or conflicting result. |
| `compensation_evidence_boundaries` | With unsuitability confirmed, inappropriate compensation, pending appropriateness, and conflicting evidence of appropriateness produce their respective results. |
| `named_method_not_general_compliance` | Co-ownership can qualify as an enumerated candidate while impairment of utility fails the general requirements; pending and conflicting evidence are not silently converted into satisfaction. |
| `scoped_review_yes_iff` | A scoped review returns affirmative satisfaction if and only if both applicability and affirmative satisfaction of the underlying assessment are confirmed. |
| `special_asset_iff` | Confirmed membership in the categories enumerated by Article 42 holds if and only if the label denotes a house, means of production, or property required for a particular occupation. |
| `court_scope_iff` | Article 42 applies if and only if judicial partition is confirmed and the property belongs to one of the three categories. |
| `court_review_iff` | Article 42 requirements are affirmatively satisfied if and only if applicability, the utilization basis, the actual-needs basis, and consideration of all heirs' interests are confirmed. |
| `court_nonjudicial` | Confirmed nonjudicial partition falls outside the special Article 42 route regardless of property classification or the three assessments. |
| `court_other_asset` | Confirmed exclusion from all three categories places the property outside the special Article 42 route. |
| `court_interests_omission` | Where Article 42 applies and the first two requirements are satisfied, confirmed omission, pending verification, or conflicting evidence regarding consideration of all heirs' interests produces failure, pending verification, or conflict, respectively. |
| `court_scope_boundaries` | Pending judicial involvement and conflicting classification retain their respective statuses; each of the three property categories passes the Article 42 review when judicial partition and all requirements are confirmed. |
| `spouse_scope_iff` | Article 1157 applies if and only if the spouse's death, subsequent remarriage, and inherited-property status are all confirmed. |
| `disposition_right_iff` | The specific disposition-right protection under Article 1157 is confirmed if and only if all three applicability conditions are confirmed. |
| `noninterference_duty_iff` | For every organization or individual, the Article 1157 noninterference requirement is confirmed if and only if all three applicability conditions are confirmed. |
| `interference_prohibited_iff` | For every organization or individual, interference prohibited by this article is confirmed if and only if applicability and the interference itself are confirmed. |
| `no_remarriage_outside` | For every death assessment, inherited-property assessment, and actor, confirmed absence of remarriage after the spouse's death excludes both specific protection routes. |
| `protected_without_interference` | When all applicability conditions are confirmed, disposition-right protection and the noninterference requirement remain established even if actual interference is absent, pending, or disputed; the interference review preserves those respective statuses. |
| `inherited_property_boundaries` | With death and subsequent remarriage confirmed, negative, pending, or conflicting inherited-property evidence respectively produces inapplicability, pending verification, or conflict for the disposition-right route. Actual interference cannot substitute for inherited-property status; confirmed interference with all applicability conditions established produces the prohibited-interference result. |

### Modeling Boundaries

The open enumeration in Article 1156 and the judicial discretion preserved by Article 42 are areas of normative evaluation, not automatically classified as legislative defects.

The module does not determine the legality of particular unenumerated methods, automatically select a partition proposal, assign weights to utility or interests, calculate valuations, compensation amounts or inheritance shares, determine ownership or disposition validity, or resolve liability and remedies for interference.

Prior separation of property under Article 1153 is addressed by `EstatePartitionFirst.lean` and is not duplicated here.

The formalized conclusions concern logical relationships between the specified inputs and rule outputs. They do not substitute for factual findings or adjudication of individual cases.
