# Mental state, intoxication and sensory disability: capacity and leniency under Criminal Law Arts. 18–19

[中文](../../../topics/criminal/criminal-capacity-leniency.md) · [Lean model](../../../../CnLaw/Semantics/Criminal/GeneralProvisions/CapacityLeniency.lean) · [Mapping](../../mapping/criminal/criminal-capacity-leniency.md)

Whether an actor is a mentally ill person unable to recognize or control their conduct, an intermittent mentally ill person acting in a lucid period, a person who has not completely lost capacity, an intoxicated person, or a deaf-mute or blind person determines whether criminal liability arises and whether leniency is permitted. This topic models Articles 18–19 paragraph by paragraph and strictly separates “shall bear criminal liability” from discretionary leniency.

## Sources and scope

- [Criminal Law of the PRC](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) (amended 2023-12-29, effective 2024-03-01, `cn_08_001`), Articles 18–19.
- Not covered: psychiatric diagnosis, forensic assessment procedure, degrees of “not completely lost” capacity, intermittent status and lucid timing, degree of intoxication and pathological intoxication, compulsory medical treatment procedure, determination of deaf-muteness or blindness, visual disability grading, and individual sentencing ranges.

## Boundaries proved by the model

- **No criminal liability (Article 18(1))**: a mentally ill person who at the time of the act cannot recognize or control their conduct and is confirmed through statutory procedure bears no criminal liability; all three elements must hold. Where liability is excluded, the family or guardian shall be ordered to keep strict custody and provide medical care; where necessary, the government provides compulsory medical treatment.
- **Intermittent mentally ill person (Article 18(2))**: committing a crime in a normal mental state requires criminal liability; both intermittent illness and normal mental state must hold.
- **Not completely lost capacity (Article 18(3))**: criminal liability is required, and lighter or mitigated punishment is permitted; both liability and leniency depend on mental illness and partial capacity.
- **Intoxicated person (Article 18(4))**: an intoxicated person who commits a crime bears criminal liability; intoxication itself does not exclude or mitigate liability under this paragraph.
- **Deaf-mute or blind person (Article 19)**: lighter punishment, mitigated punishment or exemption is permitted; all three are discretionary permissions. “Deaf-mute” is modelled as both deafness and muteness; either deaf-mute status or blindness suffices.

## Examples and boundaries

- A mentally ill person who cannot recognize or control their conduct but lacks statutory confirmation: Article 18(1) exclusion is not established.
- Inability to recognize is established while inability to control is undetermined, with statutory confirmation established: one confirmed barrier suffices, so the exclusion is established.
- Both inability to recognize and inability to control are undetermined while statutory confirmation is established: the exclusion remains undetermined.
- Exclusion established while “where necessary” is undetermined: the family/guardian custody and medical-care duty is established; government compulsory medical treatment remains undetermined.
- A person who has not completely lost capacity commits a crime: criminal liability is required and discretionary lighter/mitigated punishment is permitted; leniency is not mandatory.
- An intoxicated person commits a crime: criminal liability is required; intoxication alone does not excuse.
- A deaf-mute commits a crime: lighter punishment, mitigated punishment or exemption is permitted; whether deafness alone or muteness alone counts is left for external review; neither deaf-mute nor blind yields no Article 19 permission.

## Questions for legal review

1. **Pathological intoxication versus mental illness**: Article 18(4) makes an intoxicated person liable, but whether pathological intoxication or alcoholic psychosis falls under Article 18(1)/(3) mental illness is left separate in the model and needs review.
2. **Degrees and procedure of capacity**: the boundary between “cannot recognize or control” and “not completely lost capacity”, requirements for statutory confirmation, and the standard for “where necessary” compulsory medical treatment.
3. **Scope of Article 19 and interaction with sentencing**: whether “deaf-mute” requires both deafness and muteness, how visual disability is graded, and how Article 19 leniency interacts with other sentencing factors.

## Scope and verification

- Proofs establish logical consequences of the conditions in Articles 18–19 on given facts; diagnosis, capacity, statutory confirmation, intoxication, medical necessity, sensory disability and sentencing are determined externally, and the model does not replace individual adjudication.
- `lake build CnLaw.Semantics.Criminal.GeneralProvisions.CapacityLeniency` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/CapacityLeniency.lean --check-downstream` kills 14/14 exhaustive mutants (0 survived).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/criminal_law_general.md`; national coverage entries are in [`data/semantic_coverage/criminal-capacity-leniency.json`](../../../../data/semantic_coverage/criminal-capacity-leniency.json).
