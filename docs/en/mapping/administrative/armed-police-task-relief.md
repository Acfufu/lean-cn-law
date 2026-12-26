## Does property loss alone qualify a helper under Article 39 of the People's Armed Police Law?

[People's Armed Police Law of the People's Republic of China, Articles 38 and 39](https://nyncj.linzhi.gov.cn/nmj/c104171/202006/51f2e19b85bc4e729b939593de23242d.shtml) (cn_04_053, revised 2020-06-20, effective 2020-06-21 under Article 51).

Module `CnLaw.Semantics.Administrative.ArmedPolice.TaskRelief`, namespace `CnLaw.Semantics.ArmedPolice.TaskRelief`.

A legal person suffers property loss because it assisted the force in carrying out a task. That loss alone meets the harm requirement in Article 39(3). For an officer suffering only property loss in the line of duty, Article 38 does not apply. Assess causation separately for each role.

| Provision and projection | Test | Theorems |
|---|---|---|
| Art. 38 `art38p1Projection` | `serviceBenefit` requires an officer's death or disability attributable to performing the task. National military pension and preferential treatment rules apply. | `service_criteria`, `service_exclusion`, `service_property_irrelevant` |
| Art. 39(1) `art39p1Projection` | `supportDuty` requires citizens, legal persons and other organizations to give necessary support and assistance when the force lawfully performs a task. | `duty_criteria`, `duty_exclusion`, `duty_before_assistance` |
| Art. 39(2) `art39p2Projection` | `protectedConduct` covers actual assistance by a listed party even without harm. | `protection_criteria`, `protection_exclusion`, `pending_duty_with_protected_assistance` |
| Art. 39(3) `art39p3Projection` | `helperRelief` requires actual assistance by a listed party and at least one resulting death, disability or property loss. | `helper_criteria`, `helper_exclusion` |
| Arts. 38 and 39(3) | Each loss has its own evidence of occurrence and causation. A loss is ruled out for this purpose if either fact is negated. | `loss_exclusion` |
| Art. 39(3) | A listed party assisted. No death occurred. The disability was unrelated to assistance and the cause of the property loss remains unknown. Relief remains undetermined. | `unrelated_disability_and_pending_property` |
| Arts. 38 and 39(3) | In separate cases, the officer’s disability resulted from performing the task and the helper’s from assisting. Each qualifies under the respective provision even while the cause of property loss is unknown. | `disability_suffices_despite_pending_property` |
| Arts. 38 and 39(3) | Property loss alone cannot satisfy Article 38. For a confirmed helper in a listed category, Article 39(3) follows the causal finding on that loss, including an unresolved finding. | `property_boundary` |
| Art. 39(3) | The only harm is property loss caused by assistance. If the helper’s status remains unverified, relief remains undetermined. | `property_only_with_pending_identity` |

Under the express wording of paragraphs 2 and 3, uncertainty about lawfulness in paragraph 1 does not itself defeat protection. Other restrictions in cases of unlawful tasks and the necessity of particular assistance require separate review. National rules govern pensions and preferential treatment or corresponding compensation. Selection, combination and amounts remain open. A negative result concerns only the provision tested.

### Reproduction

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_053 --articles 38 39
lake env lean CnLaw/Semantics/Administrative/ArmedPolice/TaskRelief.lean
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.ArmedPolice.TaskRelief --articles 38 39 --require-complete
python3 -B scripts/semantic_coverage.py --law-id cn_04_053
```
