## 协助执行任务只受财产损失，能否适用《人民武装警察法》第39条？

[《中华人民共和国人民武装警察法》第38、39条](https://nyncj.linzhi.gov.cn/nmj/c104171/202006/51f2e19b85bc4e729b939593de23242d.shtml)（cn_04_053，2020-06-20 修订，第51条规定自 2020-06-21 施行）。

模块 `CnLaw.Semantics.Administrative.ArmedPolice.TaskRelief`，命名空间 `CnLaw.Semantics.ArmedPolice.TaskRelief`。

某法人协助部队执行任务，财产因这次协助受损。即使无人伤亡，第39条第三款的损害条件也已满足。改为人民武装警察本人因履职仅有财产损失，第38条的抚恤优待条件就不成立。两个场景分别核实履职或协助与损害的因果关系。

| 条款与投影 | 判断 | 定理 |
|---|---|---|
| 第38条 `art38p1Projection` | `serviceBenefit` 要求人民武装警察因执行任务牺牲或伤残，适用国家有关军人抚恤优待规定 | `service_criteria`、`service_exclusion`、`service_property_irrelevant` |
| 第39条第一款 `art39p1Projection` | 部队依法执行任务时，公民、法人和其他组织负有必要支持和协助义务 `supportDuty` | `duty_criteria`、`duty_exclusion`、`duty_before_assistance` |
| 第39条第二款 `art39p2Projection` | `protectedConduct` 保护上述主体实际协助执行任务的行为，无须发生损害 | `protection_criteria`、`protection_exclusion`、`pending_duty_with_protected_assistance` |
| 第39条第三款 `art39p3Projection` | `helperRelief` 要求同一主体实际协助，且牺牲、伤残或财产损失至少一项由协助造成 | `helper_criteria`、`helper_exclusion` |
| 第38条、第39条第三款 | 每项损害分别核实是否发生、是否由所查行为造成。任一事实已被否定，才排除该项归因 | `loss_exclusion` |
| 第39条第三款 | 所列主体已协助，无人牺牲，伤残与协助无关，财产损失原因待查，救济要件仍待核 | `unrelated_disability_and_pending_property` |
| 第38条、第39条第三款 | 分别考察武警因执行任务伤残和协助者因协助伤残。即使财产损失原因待查，两人也分别符合相应条款 | `disability_suffices_despite_pending_property` |
| 第38条、第39条第三款 | 仅有财产损失不符合第38条。所列主体已协助时，第39条第三款的判断随财产损失的归因而定，归因待查则结论待定 | `property_boundary` |
| 第39条第三款 | 仅有财产损失，且确定由协助造成，但协助者是否属于所列主体待查，结论仍待定 | `property_only_with_pending_identity` |

第二、三款按明文单独判断，第一款的依法执行任务事实待核时，不直接否定协助保护。违法任务情形下的其他法律限制、个别协助是否必要及实际待遇需另核。第三款保留按国家有关规定给予抚恤优待或者相应补偿，未指定给付种类、能否并用或金额。否定只限于所查款。

### 复验

```sh
python3 -B scripts/normverify_scaffold.py inspect --law-id cn_04_053 --articles 38 39
lake env lean CnLaw/Semantics/Administrative/ArmedPolice/TaskRelief.lean
python3 -B scripts/normverify_fast.py --module CnLaw.Semantics.Administrative.ArmedPolice.TaskRelief --articles 38 39 --require-complete
python3 -B scripts/semantic_coverage.py --law-id cn_04_053
```
