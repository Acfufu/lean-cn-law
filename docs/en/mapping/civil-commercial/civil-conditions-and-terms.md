## Civil Code Arts. 158 and 160: effectiveness and lapse of juristic acts subject to conditions or terms

The [Civil Code of the PRC](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml) (adopted 2020-05-28, effective 2021-01-01, `cn_03_001`), Articles 158 and 160: types of conditional and term-limited juristic acts and the timing of effectiveness/lapse. Article 159 (improper promotion/prevention of conditions) is covered by the existing `ConditionsFabricated` module and is not duplicated.

Module `CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms` · namespace `CnLaw.Semantics.CivilCommercial.ConditionsAndTerms`.

| Provision | Conditions, consequences and limits | Proofs |
| --- | --- | --- |
| Article 158 | Where the nature of the act permits a condition: a suspensive condition takes effect when fulfilled and not before; a resolutive condition causes the act to lapse when fulfilled and leaves it effective before fulfillment. | `condition_kinds_exact`, `art158_conditional_effect_iff`, `art158_conditional_effect_exact`, `art158_conditional_effect_negated_iff`, `art158_conditional_edges` |
| Article 160 | Where the nature of the act permits a term: a suspensive term takes effect when the term arrives and not before; a terminating term causes the act to lapse when the term expires and leaves it effective before expiry. | `term_kinds_exact`, `art160_term_effect_iff`, `art160_term_effect_exact`, `art160_term_effect_negated_iff`, `art160_term_edges` |

**Outside this module.** Determining that the nature of the act prohibits a condition/term, findings of condition fulfillment or term arrival/expiry, the distinction between conditions and terms, Article 159's deemed fulfillment/non-fulfillment, other validity requirements (capacity, expression of intent, approval, etc.) and individual adjudication.

**Scope note.** The module separately enumerates and maps suspensive/resolutive conditions and suspensive/terminating terms and characterizes effect by fulfillment/arrival or expiry; fulfillment/arrival or expiry remains undetermined rather than being collapsed into negation. It distinguishes a nature that prohibits attachment from definite lapse: a negated output where the nature prohibits attachment only means the Article 158/160 effect cannot be produced through that condition or term; it does not mean the underlying juristic act is definitely invalid or has definitely lapsed. Definite lapse is output only where the nature permits attachment and a resolutive condition is fulfilled or a terminating term expires. It does not conflate a resolutive condition with a contractual right of termination or a term with a condition. None of these are stated as legislative defects.

**Verification.** `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms`; `python scripts/check_semantics_conformance.py --base origin/main` reports 0 structural issues for this module; `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean --check-downstream` kills 8/8 exhaustive mutants (0 survived); `#print axioms` for its public theorems uses only `propext`, `Classical.choice` and `Quot.sound`.

**Citation check.** All quotations were checked verbatim against `corpus/civil_code_general.md`; national coverage entries are in [`data/semantic_coverage/civil-conditions-and-terms.json`](../../../../data/semantic_coverage/civil-conditions-and-terms.json).
