## 《民法典》第1255至1258条的物件致害责任与举证

货车在公共道路上遗撒砂石，妨碍通行并使骑车人受伤。管理人可以证明尽到相关义务时，遗撒人的责任会随之消失吗？第1256条分别规定了两者的责任。管理人的举证只改变第二项结果。

[《中华人民共和国民法典》](https://www.court.gov.cn/zixun/xiangqing/233181.html)于 2020-05-28 通过，2021-01-01 施行（`cn_03_001`）。[侵权责任编原文](../../../corpus/civil_code_tort.md#L283-L291) · [Lean 模型](../../../CnLaw/Semantics/CivilCommercial/Tort/ObjectHazards.lean) · [覆盖登记](../../../data/semantic_coverage/civil-tort-object-hazards.json) · [English](../../en/mapping/civil-commercial/civil-tort-object-hazards.md)

模块 `CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards` · 命名空间 `CnLaw.Semantics.CivilCommercial.Tort.ObjectHazards`。

| 条款 | 责任主体与条件 | 证明 |
| --- | --- | --- |
| 第一千二百五十五条 | 堆放物倒塌、滚落或滑落任一情形造成他人损害，堆放人不能证明自己没有过错的，承担侵权责任。滚落已致害时，倒塌或滑落是否发生不改变结论。 | `art1255_stack_iff`, `art1255_stack_negated_iff`, `art1255_rolling_suffices` |
| 第一千二百五十六条第一句 | 在公共道路上堆放、倾倒或遗撒的物品妨碍通行并造成他人损害，由行为人承担侵权责任。 | `art1256_actor_iff`, `art1256_actor_negated_iff` |
| 第一千二百五十六条第二句 | 在同一致害事实下，管理人不能证明已尽到清理、防护、警示等义务的，承担相应责任。按个案评价应尽义务及其履行证据。 | `art1256_manager_iff`, `art1256_manager_negated_iff`, `art1256_actor_independent`, `art1256_proof_effect` |
| 第一千二百五十七条 | 林木折断、倾倒或者果实坠落等造成损害，逐一核对被审查人的所有人或管理人身份，以及该人能否证明自己没有过错。 | `art1257_tree_iff`, `art1257_tree_negated_iff`, `art1257_other_cause`, `art1257_personal_proof` |
| 第一千二百五十八条第一款 | 在公共场所或者道路上挖掘、修缮安装地下设施等造成损害，施工人须一并证明已设置明显标志和采取安全措施，才能据此排除本款责任。 | `art1258_work_iff`, `art1258_work_negated_iff`, `art1258_one_proof`, `art1258_other_work` |
| 第一千二百五十八条第二款 | 窨井等地下设施致害，管理人不能证明尽到管理职责的，承担侵权责任。独立审查管理人举证，无须先确定存在施工活动。 | `art1258_facility_iff`, `art1258_facility_negated_iff`, `art1258_other_facility`, `art1258_separate_proofs` |

### 两个只改变举证结果的例子

假定开头事例的致害事实已查明。另一起事故中，道路挖掘作业造成他人损害，施工人已证明设置了明显标志。分别改变管理人的履职举证和施工人的安全措施举证，结果如下。

| 各案所余的举证结果 | 遗撒人责任 | 道路管理人相应责任 | 施工人责任 |
| --- | --- | --- | --- |
| 能够证明 | 成立 | 否定 | 否定 |
| 尚待审查 | 成立 | 待定 | 待定 |
| 审查后未能证明 | 成立 | 成立 | 成立 |

两项施工措施的证据都待查时，责任待定。只要其中一项经审查已确定未能证明，另一项即使待查，也无法满足两项都已证明的要求。若损害还涉及窨井，须另查窨井是否致害及其管理人能否证明尽责。

### 适用范围

所有致害输入均包含与本次损害的因果关系。未落入列举情形时，林木、施工作业及地下设施条款中的“等”仍须个案判断。尚未查明其他情形能否涵盖本案时，保留待定。已满足列举情形时，无须等待其他情形查明。

每一项否定仅排除该条款下的对应责任。模型不评价证据本身，不划分赔偿份额，不推定连带责任，也不处理其他请求权依据。
