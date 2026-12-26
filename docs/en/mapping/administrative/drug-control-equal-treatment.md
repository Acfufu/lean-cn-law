## Can an authority order correction before loss from discrimination is established?

The [Anti-Drug Law of the People’s Republic of China, Articles 52 and 70](https://xz.spb.gov.cn/xzyzglj/c100065/c100066/202306/18b41a8d9a364a7f95e8ca43b44051d6.shtml) (`cn_04_051`) was adopted and promulgated on 2007-12-29. Article 71 set 2008-06-01 as the effective date. The [NPC list of laws in force](https://www.npc.gov.cn/c2/c30834/202603/P020260316580245162685.pdf#page=14) lists the 2007 enactment. The pinned edition key is 2007-12-29.

Suppose an employee of a relevant organization discriminated in employment against a person covered by the drug rehabilitation provisions. Once those facts are established, Article 70 calls for correction even while loss remains uncertain. If the person suffered no loss or the discrimination did not cause it, the compensation condition fails. Both consequences apply when the discrimination caused loss. The model requires no prior correction order for compensation.

Module `CnLaw/Semantics/Administrative/DrugControl/EqualTreatment.lean`, namespace `CnLaw.Semantics.DrugControl.EqualTreatment`.

| Provision and record | Decision | Proof |
|---|---|---|
| Art. 52 para. 1 sentence 1, `protectionRecord`, `protectionTerms` | `protectedClaim` checks personal status. Admission, employment and access to social security are express fields. Other fields require a separate finding. | `scope_exact` |
| Art. 52 para. 1 sentence 2, `assistanceRecord`, `assistanceTerms` | `assistance` returns the duty and any shortfall for a relevant department, organization or person. A confirmed omission of either necessary guidance or help suffices for a shortfall when the duty applies. A shortfall is ruled out if the duty does not apply or both requirements are met. Remaining cases stay pending. | `assistance_test`, `assistance_negated` |
| Art. 70 para. 1 first part, `remediesRecord`, `remedyTerms` | `correctionGround` checks discrimination by a relevant organization or its staff. `listedOrder` checks whether the authority is listed (education or labor). A failure to help alone does not trigger this article when discrimination is ruled out. | `correction_test`, `named_orders`, `omission_alone` |
| Same paragraph and record, second part | `remedies` returns correction and compensation separately, distinguishing loss from causation. | `compensation_test`, `compensation_pending`, `causation_pending` |

Once correction applies, compensation remains pending exactly when at least one of loss and causation is unresolved and neither has been ruled out. Each record has two checks. One checks the express list and the other checks the clauses in context, including the open scope, the duty to provide both forms of assistance and the loss condition.

From the repository root run `lake env lean CnLaw/Semantics/Administrative/DrugControl/EqualTreatment.lean`. The employment example starts with both loss and causation unresolved. Correction applies and compensation remains pending. It then varies loss and causation. The second varies admission, an unlisted field and social security, checking assistance and actor status. Run `python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_051 --articles 52 70` to inspect the three records across two single-paragraph articles.

Use `undetermined` for unresolved facts. Discrimination, necessity, actor status, loss and causation require external findings. The list of authorities leaves individual jurisdiction and joint action open. Allocation of liability, amounts, enforcement procedure and other legal grounds remain outside this model.
