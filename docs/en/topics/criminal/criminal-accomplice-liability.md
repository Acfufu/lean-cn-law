# Accessories, coerced offenders and instigators: boundaries of Criminal Law Arts. 27–29

[中文](../../../topics/criminal/criminal-accomplice-liability.md) · [Lean model](../../../../CnLaw/Semantics/Criminal/GeneralProvisions/AccompliceLiability.lean) · [Mapping](../../mapping/criminal/criminal-accomplice-liability.md)

In a joint crime, the same participant may fall within different statutory sentencing ranges depending on their role, whether they were coerced, whether they instigated another, and whether the instigated person committed the instigated crime. This topic decomposes Criminal Law Articles 27–29 into checkable elements and options, highlighting the difference between accessory and coerced-offender ranges on “lighter punishment” and the coexistence of aggravated punishment for instigating a minor with leniency for unsuccessful instigation.

## Sources and scope

- [Criminal Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) (amended 2023-12-29, effective 2024-03-01, `cn_08_001`), Articles 27–29.
- Article 25 joint crime and Article 26 principals and crime-group leaders are covered by the existing `CnLaw.Semantics.CriminalPrincipalScope`; this topic does not duplicate them.
- Not covered: age of criminal responsibility, capacity of the instigated person, concrete assessment of roles, final classification of an instigator as principal or accessory, inchoate stages of the instigated crime, specific sentencing ranges, and the ordering of aggravating and mitigating factors.

## Boundaries proved by the model

- **Accessory (Article 27)**: a person playing a secondary or auxiliary role in a joint crime is an accessory; for an accessory, lighter punishment, mitigated punishment and exemption are all within the mandatory statutory range, to be chosen among rather than cumulated.
- **Coerced offender (Article 28)**: a person coerced into participating shall receive mitigated punishment or exemption according to the circumstances; Article 28 does not list lighter punishment.
- **Overlap**: where a person is both coerced and plays a secondary or auxiliary role, Article 27 includes lighter punishment while Article 28 excludes it; the model proves the difference between the concurrent ranges without choosing which provision prevails.
- **Instigator (Article 29(1))**: an instigator is punished according to their role in the joint crime; instigating a person under 18 requires heavier punishment (age 17 still under 18; age 18 does not trigger it).
- **Unsuccessful instigation (Article 29(2))**: where the instigated person did not commit the instigated crime, the instigator may receive lighter or mitigated punishment; both are discretionary permissions.
- **Coexistence**: where an instigator instigates a person under 18 who does not commit the instigated crime, mandatory heavier punishment and discretionary lighter/mitigated punishment can both be established; the statute does not state that they cancel each other.

## Examples and boundaries

- A plays only an auxiliary role in a joint crime: accessory status is established, and the statutory range is lighter punishment, mitigated punishment or exemption.
- B is coerced into participating: coerced-offender status applies, with a statutory range of mitigated punishment or exemption; if B also plays a secondary or auxiliary role, Article 27 adds the lighter-punishment option that Article 28 lacks.
- C instigates a 17-year-old: heavier punishment is required; instigating an 18-year-old does not trigger that sentence.
- D instigates another, but the instigated person does not commit the instigated crime: D may receive lighter or mitigated punishment.
- E instigates a 17-year-old who does not commit the instigated crime: mandatory heavier punishment and discretionary lighter/mitigated punishment coexist and require further resolution.

## Questions for legal review

1. **Overlap of accessory and coerced offender**: where a person is coerced into a joint crime and also plays a secondary or auxiliary role, should Article 27 (including lighter punishment) or Article 28 (mitigated punishment or exemption only) apply, or is there a special-relationship rule? The model only proves that the statutory ranges differ on lighter punishment.
2. **Aggravation for instigating a minor versus leniency for unsuccessful instigation**: where a minor is instigated but does not commit the instigated crime, how should mandatory heavier punishment and discretionary lighter/mitigated punishment be ordered or offset? The statute is silent; the model keeps both established.
3. **External elements**: the criteria for “secondary or auxiliary role” (Article 27), “coerced into participating” (Article 28) and “role in the joint crime” (Article 29), as well as the timing of age determination for “under 18”, need review against judicial practice and the existing principal/joint-crime models.

## Scope and verification

- Proofs establish logical consequences of the conditions in Articles 27–29 on given facts; joint-crime status, role, coercion, age, whether the instigated person committed the crime and sentencing discretion are determined externally, and the model does not replace individual adjudication.
- `lake build CnLaw.Semantics.Criminal.GeneralProvisions.AccompliceLiability` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/AccompliceLiability.lean --check-downstream` kills 19/19 sampled and exhaustive mutants (0 survived).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/criminal_law_general.md`; national coverage entries are in [`data/semantic_coverage/criminal-accomplice-liability.json`](../../../../data/semantic_coverage/criminal-accomplice-liability.json).
