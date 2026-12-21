# 无效民事法律行为的边界：民法典第154–157条

[English](../../en/topics/civil-commercial/civil-invalid-consequences.md) · [Lean 模型](../../../CnLaw/Semantics/CivilCommercial/GeneralProvisions/InvalidConsequences.lean) · [映射分片](../../mapping/civil-commercial/civil-invalid-consequences.md)

恶意串通损害他人合法权益的民事法律行为无效；无效或者被撤销的行为自始没有法律约束力；部分无效不影响其他部分时其他部分仍然有效；无效后取得财产应当返还、不能返还的折价补偿、有过错方赔偿损失。本专题把《民法典》第154–157条拆成可核对的无效事由与后果要件。

## 法源与范围

- [《中华人民共和国民法典》](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml)（2020-05-28 通过，2021-01-01 施行，`cn_03_001`）第一百五十四至一百五十七条。
- 未纳入：恶意串通及损害事实的认定、部分无效范围与可分性判断、财产能否返还/有无返还必要、过错和损失、各方过错分担与折价补偿数额、法律另有规定的具体内容、第三人保护及其他请求权。

## 模型核到的边界

- **恶意串通（第154条）**：行为人与相对人恶意串通并损害他人合法权益，两项同时成立时无效。
- **自始无约束力（第155条）**：无效或者被撤销的民事法律行为自始没有法律约束力。
- **部分无效（第156条）**：部分无效且不影响其他部分效力的，其他部分仍然有效；影响其他部分时本句不产生其他部分仍有效的结论。
- **无效后果（第157条）**：无效、被撤销或者确定不发生效力后，取得财产应当返还；不能返还或者没有必要返还的折价补偿；有过错的一方且对方由此受到损失的，承担过错赔偿责任；法律另有规定的依照其规定。三个分量分别记录返还、折价补偿与过错赔偿（须同时有过错及由此损失）。

## 算例与边界

- 恶意串通且损害他人合法权益：无效；仅恶意串通但未损害他人合法权益：不成立第154条无效事由。
- 行为被撤销：自始没有法律约束力；未被撤销也非无效：不产生第155条效果。
- 部分无效且不影响其他部分：其他部分仍有效；部分无效影响其他部分：不产生其他部分仍有效的结论。
- 无效后取得财产且能够返还：返还义务成立；不能返还或没有必要返还：折价补偿义务成立；有过错且对方存在由此造成的损失：过错赔偿责任成立，仅有过错或损失有无、因果待核时分别为否定或未定；法律另有规定：一般规则不直接适用。

## 待法学复核的问题

1. 第154条“恶意串通”与损害他人合法权益的认定，及其与第153条公序良俗、第146条虚假表示的关系。
2. 第156条部分无效的范围与“不影响其他部分效力”的可分性判断；第155条自始无约束力与善意第三人保护、溯及规则的衔接。
3. 第157条返还、折价补偿、过错赔偿与各方过错分担的具体规则；“法律另有规定”的优先范围与折价补偿计算标准。

## 范围与验证

- 模型证明的是第154–157条所写要件在给定事实输入下的逻辑后果；恶意串通、损害、部分无效范围、返还必要性、过错与损失、折价数额及特别规定由外部核定，不代替个案裁判。
- `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.InvalidConsequences`：通过。
- `python scripts/check_semantics_conformance.py --base origin/main`：本模块 0 项架构问题。
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/InvalidConsequences.lean --check-downstream`：全量 8/8 变异全部被拦截（0 存活）。
- 公开定理的 `#print axioms` 仅使用 `propext`、`Classical.choice`、`Quot.sound`。
- 全部引文逐字核对自 `corpus/civil_code_general.md`；全国覆盖登记见 [`data/semantic_coverage/civil-invalid-consequences.json`](../../../data/semantic_coverage/civil-invalid-consequences.json)。
