# Conditions and terms: effectiveness boundaries under Civil Code Arts. 158 and 160

[中文](../../../topics/civil-commercial/civil-conditions-and-terms.md) · [Lean model](../../../../CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean) · [Mapping](../../mapping/civil-commercial/civil-conditions-and-terms.md)

A juristic act may be subject to a condition or a term unless its nature prohibits it. A suspensive condition or suspensive term takes effect when fulfilled or when the term arrives; a resolutive condition or terminating term causes the act to lapse when fulfilled or when the term expires. This topic decomposes Articles 158 and 160 into checkable kinds and timing rules.

## Sources and scope

- [Civil Code of the PRC](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml) (adopted 2020-05-28, effective 2021-01-01, `cn_03_001`), Articles 158 and 160.
- Article 159 (improper promotion/prevention of a condition) is covered by `ConditionsFabricated`; not duplicated here.
- Not covered: determining that the nature of the act prohibits a condition/term, findings of fulfillment or arrival/expiry, the condition/term distinction, other validity requirements and individual adjudication.

## Boundaries proved by the model

- **Conditions (Article 158)**: where permitted by the act's nature, a suspensive condition takes effect upon fulfillment and not before; a resolutive condition causes lapse upon fulfillment and leaves the act effective before fulfillment.
- **Terms (Article 160)**: where permitted by the act's nature, a suspensive term takes effect when the term arrives and not before; a terminating term causes lapse at expiry and leaves the act effective before expiry.

## Examples and boundaries

- Suspensive condition fulfilled: effective; not fulfilled: not effective.
- Resolutive condition fulfilled: lapses; not fulfilled: remains effective.
- Suspensive term arrived: effective; not arrived: not effective.
- Terminating term expired: lapses; not expired: remains effective.

## Questions for legal review

1. The scope of acts whose nature prohibits conditions or terms, and the distinction between conditions and terms.
2. Interaction between Article 158 conditional effect and Article 159's deemed fulfillment/non-fulfillment.
3. Interaction between Article 160 term arrival/expiry and period-calculation rules.

## Scope and verification

- Proofs establish logical consequences of the kinds and timing rules in Articles 158 and 160 on given facts; nature, fulfillment, arrival/expiry and other validity requirements are determined externally, and the model does not replace individual adjudication. Pending fulfillment/arrival or expiry stays undetermined; a negated output where the nature prohibits attachment only means the Article 158/160 effect cannot be produced through that condition/term, not that the underlying act is definitely invalid or has definitely lapsed.
- `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms` passes.
- `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module.
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean --check-downstream` kills 8/8 exhaustive mutants (0 survived).
- `#print axioms` on its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.
- All quotations were checked verbatim against `corpus/civil_code_general.md`; national coverage entries are in [`data/semantic_coverage/civil-conditions-and-terms.json`](../../../../data/semantic_coverage/civil-conditions-and-terms.json).
