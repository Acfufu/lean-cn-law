# Boundaries of invalid juristic acts: Civil Code Arts. 154–157

[中文](../../../topics/civil-commercial/civil-invalid-consequences.md) · [Lean model](../../../../CnLaw/Semantics/CivilCommercial/GeneralProvisions/InvalidConsequences.lean) · [Mapping](../../mapping/civil-commercial/civil-invalid-consequences.md)

A juristic act resulting from malicious collusion harming another's lawful rights is invalid; an invalid or revoked act has no binding force from the outset; partial invalidity leaves unaffected other parts valid; after invalidity, property obtained is returned, value compensation applies where return is impossible or unnecessary, and a party at fault compensates loss. This topic decomposes Articles 154–157 into checkable grounds and consequences.

## Sources and scope

- [Civil Code of the PRC](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml) (adopted 2020-05-28, effective 2021-01-01, `cn_03_001`), Articles 154–157.
- Not covered: findings of malicious collusion and harm, scope and severability of partial invalidity, whether property can or need be returned, fault and loss, apportionment among jointly at-fault parties and value compensation amount, specific special provisions, third-party protection and other claims.

## Boundaries proved by the model

- **Malicious collusion (Article 154)**: malicious collusion between actor and counterparty plus harm to another's lawful rights renders the act invalid; both must hold.
- **No binding force from the outset (Article 155)**: an invalid or revoked juristic act has no binding force from the outset.
- **Partial invalidity (Article 156)**: where part is invalid without affecting other parts, the other parts remain valid; where invalidity affects other parts, this sentence does not establish their validity.
- **Consequences (Article 157)**: after invalidity, revocation or confirmed non-effectiveness, property obtained is returned; where return is impossible or unnecessary, value compensation is due; a party at fault compensates loss caused by the act; special statutory provisions govern. Three components record restitution, value compensation and fault liability (requiring both fault and loss caused by the act).

## Examples and boundaries

- Malicious collusion harming another's lawful rights: invalid; collusion without harm to another's lawful rights: Article 154 invalidity not established.
- Act revoked: no binding force from the outset; neither invalid nor revoked: Article 155 effect not triggered.
- Part invalid without affecting other parts: other parts remain valid; partial invalidity affecting other parts: no conclusion that others remain valid.
- Invalid act + property obtained and returnable: restitution duty; impossible or unnecessary return: value compensation duty; fault plus loss caused by the act: fault-based compensation liability; fault alone or loss/causation undetermined: respectively negated or undetermined; special statutory provision: general rules do not directly apply.

## Questions for legal review

1. Findings of malicious collusion and harm to another's lawful rights, and their relationship with Article 153 public order/good morals and Article 146 sham expression.
2. Scope and severability of partial invalidity under Article 156; interaction of Article 155's no-binding-force-from-outset rule with good-faith third-party protection and retroactivity.
3. Specific rules for restitution, value compensation, fault-based damages and apportionment under Article 157; priority scope of “special statutory provisions” and standards for calculating value compensation.

## Scope and verification

- Proofs establish logical consequences of the elements in Articles 154–157 on given facts; collusion, harm, partial-invalidity scope, return necessity, fault, loss, value compensation and special provisions are determined externally, and the model does not replace individual adjudication.
- `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.InvalidConsequences` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/InvalidConsequences.lean --check-downstream` kills 8/8 exhaustive mutants (0 survived).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/civil_code_general.md`; national coverage entries are in [`data/semantic_coverage/civil-invalid-consequences.json`](../../../../data/semantic_coverage/civil-invalid-consequences.json).
