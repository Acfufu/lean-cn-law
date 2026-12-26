## Who provides duty support and which personal benefits can coexist?

Module `CnLaw.Semantics.Administrative.DefenseMobilization.DutySupport`, namespace `CnLaw.Semantics.DefenseMobilization.DutySupport`

[National Defense Mobilization Law of the PRC, Articles 61 and 62](https://www.mod.gov.cn/gfbw/fgwx/16482045.html) (cn_04_055), revised 2026-08-28 and effective 2026-10-01 under [Presidential Order No. 83](https://www.mod.gov.cn/gfbw/qwfb/yw_214049/16481972.html).

A person without an employer suffers an injury caused by duty under Article 61(3). Even when accompaniment remains unresolved, command is settled. The immediate support provider remains open while the conditions for the county subsidy and for pensions and preferential treatment can both be met. Proof of employment changes the period benefit to continued pay, allowances and other benefits. It leaves the injury inquiry intact.

| Provision | Decision and limit | Theorems |
| --- | --- | --- |
| 61(1) | Government at or above county level organizes duty undertaken by organizations and citizens. | `organizer` |
| 61(2) | For specialist teams and citizens engaged in war disaster prevention and relief or assisting public order, local government commands and provides duty and living support. Across regions, relevant local governments at or above county level organize implementation. This implies neither a transfer of command nor exclusive financial liability. | `civil_iff`, `regional_iff` |
| 61(3) | Military authorities command specialist teams and citizens supporting military operations. Their unit provides both forms of support when they accompany it. The local government branch requires established non-accompaniment within this category. | `command_iff`, `support_split`, `pending_provider` |
| 61(2) and (3) | Check all six responsibilities. If the category is unknown but crossing a boundary is ruled out, regional coordination is excluded even if command remains unresolved. | `provision_status` |
| 62(1), first two clauses | During performance, continued employment benefits and the local county subsidy are mutually exclusive. Unknown employment leaves both open. The subsidy uses the militia readiness duty subsidy standard as a reference. | `benefits_iff`, `no_double_payment`, `employer_pending` |
| 62(1) | Check pay, allowances, other benefits, subsidy and casualty relief separately. Unknown employment leaves the causal inquiry independent. | `benefit_status` |
| 62(1), last clause and interaction with 61(3) | The local county government grants pensions and preferential treatment for duty-caused casualties under the applicable regulations including those for military personnel. Current performance at review is unnecessary. | `preferential_iff`, `parallel_rights` |

Evaluate one assignment and its individual participant at a time. Use `none` for an unknown category and `some .outsideBoth` for out-of-scope inputs when both are excluded. This adds no category to Article 57(2). The category tables correspond to Article 61(2) and (3). For a specialist team or citizen known to undertake duty, an unknown category leaves both command routes open. Excluding both categories rules out both routes.

`assessmentModel` binds `assess` to nine clauses. Duty, performance period, employment, geography, accompaniment and causation require external findings. The subsidy record names the participant without an employer. Article 62 identifies the paying authority.

The fixed extraction places the injured or deceased person in the right-holder field. `reliefProjection` retains the extraction label and checks that field for duty causation only. Under the final clause, `reliefDuty` identifies the local government at county level as responsible. In a death case the model does not name the deceased or any particular survivor as recipient. Concurrent triggers leave eligibility, amounts, actual payment and remedies open.

Run the text preflight at repository root. Formal discovery and article verification remain separate.

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_04_055 --articles 61 62 --file CnLaw/Semantics/Administrative/DefenseMobilization/DutySupport.lean
```
