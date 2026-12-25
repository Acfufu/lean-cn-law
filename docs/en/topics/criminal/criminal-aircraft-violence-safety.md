# Violence endangering flight safety: elements and two penalty tiers under Criminal Law Art. 123

[中文](../../../topics/criminal/criminal-aircraft-violence-safety.md) · [Lean model](../../../../CnLaw/Semantics/Criminal/GeneralProvisions/AircraftViolenceSafetyCrime.lean) · [Mapping](../../mapping/criminal/criminal-aircraft-violence-safety.md)

Article 123 of the Criminal Law defines a danger offence for using violence against a person on board an aircraft in flight, endangering flight safety, with two penalty tiers: without serious consequences — up to five years or criminal detention; with serious consequences — five years or more. This topic separates the elements, the two tiers and the fixed-term month bounds, and checks Articles 45 and 99.

## Sources and scope

- [Criminal Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) (amended 2023-12-29, effective 2024-03-01, `cn_08_001`), Article 123; supporting sources are Article 45 (term of fixed-term imprisonment) and Article 99 (above, below and within include the number itself).
- Distinct from `HijackingTransportCrimes` (Arts. 121–122) and `DestroyingTransportAndEquipmentCrimes` (Arts. 116–119); no duplication.
- Not covered: the meaning of “in flight”; the target and degree of violence; the assessment of “endangering flight safety”; the boundary between “no serious consequences yet” and “serious consequences”; the distinction of intent and negligence; concurrence with intentional homicide, intentional injury or hijacking an aircraft; surrender, meritorious service, combined punishment; criminal detention and other principal punishments; and sentencing discretion.

## Boundaries proved by the model

- **Article 123 base elements (danger offence)**: violence against a person on board an aircraft in flight ∧ endangering flight safety → base elements established; whether serious consequences occurred is handled in the penalty-tier split rather than bundled into the base elements.
- **Article 123 penalty tiers**: base elements established without serious consequences → up to five years or criminal detention; base elements established with serious consequences → five years or more; the tiers are mutually exclusive.
- **Fixed-term month bounds**: basic tier 6 to 60 months (Article 45 six-month floor; Article 99 inclusive); aggravated tier 60 to 180 months (Article 45 fifteen-year cap; Article 99 inclusive). Criminal detention is not modeled here.

## Examples and boundaries

- Violence against a person on board an aircraft in flight and endangering flight safety → base elements established; either negated → negated; either undetermined with the other established → undetermined.
- Base elements established without serious consequences → the “up to five years” basic tier only; base elements established with serious consequences → the “five years or more” aggravated tier only; the two cannot both hold.
- Base elements not established while a serious result exists → no tier applies.
- Serious consequences undetermined → both tiers undetermined.
- Month bounds: basic tier 5 negated, 6 and 60 established, 61 negated; aggravated tier 59 negated, 60 and 180 established, 181 negated.

## Questions for legal review

1. **Meaning of “in flight”**: whether taxiing before take-off or after landing is included; whether “persons on board” includes crew and passengers.
2. **“Violence” and “endangering flight safety”**: the degree of violence and the concrete test for endangering flight safety (whether an ordinary brawl suffices).
3. **Concurrence with Arts. 121 and 114**: violence against persons on board with serious consequences versus hijacking an aircraft or endangering public safety by dangerous means; the standard of “serious consequences”.

## Scope and verification

- Proofs establish logical consequences of the conditions in Article 123 on given facts; element determination, serious-consequence assessment and sentencing discretion are external, and the model does not replace individual adjudication.
- `lake build CnLaw.Semantics.Criminal.GeneralProvisions.AircraftViolenceSafetyCrime` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- Every model has both `.established` and `.negated` characterizations (`*_negated_iff`); together they exhaust the three values.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/AircraftViolenceSafetyCrime.lean --check-downstream` generated 24 valid candidates, killed 24/24 and left 0 survivors (0 invalid).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/national/cn_08_001/articles/第123条.md`, `第045条.md` and `第099条.md`; national coverage entries are in [`data/semantic_coverage/criminal-aircraft-violence-safety.json`](../../../../data/semantic_coverage/criminal-aircraft-violence-safety.json).
