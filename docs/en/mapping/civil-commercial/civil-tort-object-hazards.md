## Harm caused by objects and the burden of proof under Civil Code Articles 1255–1258

A truck spills gravel on a public road. The gravel obstructs passage and injures a cyclist. If the road manager proves that it fulfilled its duties, does that also release the person who spilled the gravel? Article 1256 addresses the two parties separately. The manager’s proof changes only the second outcome.

The [Civil Code of the PRC](https://www.court.gov.cn/zixun/xiangqing/233181.html) was adopted on 2020-05-28 and took effect on 2021-01-01 (`cn_03_001`). [Chinese text](../../../../corpus/civil_code_tort.md#L283-L291) · [Lean model](../../../../CnLaw/Semantics/CivilCommercial/Tort/ObjectHazards.lean) · [Coverage entries](../../../../data/semantic_coverage/civil-tort-object-hazards.json) · [中文](../../../mapping/civil-commercial/civil-tort-object-hazards.md)

Module `CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards` · namespace `CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards`.

| Provision | Party and conditions | Proofs |
| --- | --- | --- |
| Article 1255 | If stacked objects collapse, roll or slide and cause harm, the person who stacked them bears tort liability unless that person can prove absence of fault. Once rolling caused harm, uncertainty about collapse or sliding makes no difference. | `art1255_stack_iff`, `art1255_stack_negated_iff`, `art1255_rolling_suffices` |
| Article 1256, first sentence | A person who piles, dumps or spills items on a public road bears liability if the items obstruct passage and cause harm. | `art1256_actor_iff`, `art1256_actor_negated_iff` |
| Article 1256, second sentence | Given the same incident, the road manager bears corresponding liability if unable to prove compliance with applicable duties, including clearance, protection and warning. Assess these duties in the circumstances of the case. | `art1256_manager_iff`, `art1256_manager_negated_iff`, `art1256_actor_independent`, `art1256_proof_effect` |
| Article 1257 | For harm caused by a tree breaking or falling, fruit falling or another covered event, assess each person’s status as owner or manager and that person’s proof of absence of fault. | `art1257_tree_iff`, `art1257_tree_negated_iff`, `art1257_other_cause`, `art1257_personal_proof` |
| Article 1258, paragraph 1 | When excavation, repair or installation of underground facilities or other covered work in a public place or on a road causes harm, the contractor must prove both conspicuous signs and safety measures to defeat liability on that ground. | `art1258_work_iff`, `art1258_work_negated_iff`, `art1258_one_proof`, `art1258_other_work` |
| Article 1258, paragraph 2 | When a manhole or another covered underground facility causes harm, its manager bears liability if unable to prove proper performance of management duties. This inquiry does not require a finding of construction work. | `art1258_facility_iff`, `art1258_facility_negated_iff`, `art1258_other_facility`, `art1258_separate_proofs` |

### Two examples in which only the evidence changes

Assume the facts of the gravel incident are established. In a separate case, excavation on a road causes injury and the contractor proves it posted conspicuous signs. Vary the road manager’s proof of compliance in the first case and the contractor’s proof of safety measures in the second.

| Remaining evidence in each case | Person who spilled the gravel | Road manager | Contractor |
| --- | --- | --- | --- |
| Sufficient proof | Liable | Liability negated | Liability negated |
| Awaiting assessment | Liable | Undetermined | Undetermined |
| Proof failed after assessment | Liable | Liable to the corresponding extent | Liable |

If both safeguards await assessment, the contractor’s liability remains undetermined. Once proof of either safeguard fails, proof of both is impossible even if the other is still under review. If the injury also involves a manhole, separately examine whether it caused harm and whether its manager can prove compliance.

### Scope

Each causal input concerns the same injury. Articles 1257 and 1258 leave room for unlisted events, work and facilities. When no listed example applies, leave the other ground undetermined until assessed. A listed cause that is already established suffices even if another possible cause remains unresolved.

A negative result rules out only the specified liability under the provision. The model leaves evidence assessment, shares of compensation, joint and several liability and alternative grounds of recovery open.
