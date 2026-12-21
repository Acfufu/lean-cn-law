## 《民法典》第一百五十四至一百五十七条：恶意串通无效、自始无约束力、部分无效与返还补偿

[《中华人民共和国民法典》](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml)（2020-05-28 通过，2021-01-01 施行，`cn_03_001`）第一百五十四至一百五十七条：恶意串通损害他人合法权益无效；无效或被撤销自始没有法律约束力；部分无效不影响其他部分效力时其他部分仍有效；无效、被撤销或者确定不发生效力后的返还、折价补偿、过错赔偿及法律另有规定优先。

模块 `CnLaw.Semantics.CivilCommercial.GeneralProvisions.InvalidConsequences` · 命名空间 `CnLaw.Semantics.CivilCommercial.InvalidConsequences`。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第一百五十四条 | 行为人与相对人恶意串通并损害他人合法权益的，民事法律行为无效；两项须同时成立。 | `art154_malicious_collusion_iff`, `art154_malicious_collusion_exact`, `art154_malicious_collusion_negated_iff`, `art154_malicious_collusion_edges` |
| 第一百五十五条 | 无效或者被撤销的民事法律行为自始没有法律约束力；无效或被撤销成立即产生自始无约束力。 | `art155_no_binding_force_iff`, `art155_no_binding_force_exact`, `art155_no_binding_force_negated_iff`, `art155_edges` |
| 第一百五十六条 | 部分无效且不影响其他部分效力的，其他部分仍然有效；部分无效影响其他部分时本句不产生其他部分仍有效结论。 | `art156_partial_invalid_iff`, `art156_partial_invalid_exact`, `art156_partial_invalid_negated_iff`, `art156_edges` |
| 第一百五十七条 | 无效、被撤销或者确定不发生效力后，取得财产应当返还；不能返还或者没有必要返还的折价补偿；有过错的一方且对方由此受到损失的，承担过错赔偿责任；法律另有规定的依照其规定。三个分量分别记录返还、折价补偿与过错赔偿（须有过错及由此损失）。 | `art157_consequences_iff`, `art157_consequences_exact`, `art157_consequences_negated_iff`, `art157_edges`, `art157_loss_edges` |

**未纳入本模块。** 恶意串通、损害他人合法权益的认定；哪些部分无效及是否影响其他部分；财产能否返还、有无返还必要；过错、损失、各方过错分担与折价补偿数额；法律另有规定的具体内容；无效后的第三人保护及其他请求权，均由外部规范或审理者核定。

**适用说明。** 第157条将“法律另有规定”作为一般规则不适用的前提，三个分量分别记录返还、折价补偿与过错赔偿，第三分量明确要求有过错且对方存在由此造成的损失，不能仅凭过错直接认定赔偿责任；第155条“自始没有法律约束力”不自行展开第三人保护或溯及规则；第156条以“不影响其他部分效力”作为其他部分仍有效的前提。以上不作为立法缺陷定性。

**验证。** `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.InvalidConsequences`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/InvalidConsequences.lean --check-downstream`（全量 8/8 变异拦截，0 存活）；公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/civil_code_general.md`；全国覆盖登记见 [`data/semantic_coverage/civil-invalid-consequences.json`](../../../data/semantic_coverage/civil-invalid-consequences.json)。
