## 民法典第1180、1181条的死亡赔偿金与侵权请求权

被侵权人死亡后，朋友付了丧葬费，近亲属没有垫款。谁能向侵权人提出请求？第1181条第一款按身份确定请求人，第二款逐笔核对谁实际支付了费用。两个问题可以有不同答案。

[《中华人民共和国民法典》](https://www.court.gov.cn/zixun/xiangqing/233181.html)于2020年5月28日通过，2021年1月1日施行（`cn_03_001`）。[侵权责任编原文](../../../corpus/civil_code_tort.md#L55-L59) · [Lean 模型](../../../CnLaw/Semantics/CivilCommercial/Tort/DeathCompensationClaims.lean) · [覆盖登记](../../../data/semantic_coverage/civil-tort-death-compensation-claims.json) · [English](../../en/mapping/civil-commercial/civil-tort-death-compensation-claims.md)

模块 `CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims` · 命名空间 `CnLaw.Semantics.CivilCommercial.Tort.DeathCompensationClaims`。

| 条款 | 核对的问题 | 证明 |
| --- | --- | --- |
| 第1180条 | 同一侵权行为造成多人死亡时，可以按相同数额确定死亡赔偿金。若多人死亡已经确认，同一致害原因仍待查，这项许可也待核。是否实际采用及具体金额另行确定。 | `art1180_equal_amount_iff`, `art1180_equal_amount_negated_iff`, `art1180_common_cause` |
| 第1181条第一款第一句 | 被侵权人死亡后，其近亲属有权请求侵权人承担侵权责任。近亲属是否垫付费用不影响这项判断。 | `art1181_relative_iff`, `art1181_relative_negated_iff` |
| 第1181条第一款第二句 | 被侵权人为组织时，分立或合并任一情形成立，还需核对提出请求的组织是否承继所涉权利。两种变动均不能单独证明权利归属。 | `art1181_successor_iff`, `art1181_successor_negated_iff`, `art1181_succession_required` |
| 第1181条第二款 | 被侵权人死亡后，支付其医疗费、丧葬费等合理费用的人可以请求赔偿该费用。侵权人已经支付该笔费用时，适用本款例外。 | `art1181_expense_iff`, `art1181_expense_negated_iff` |
| 第1181条两款对照 | 分别检查近亲属身份和实际付款。对条文未点名的费用保留个案认定，逐笔核对侵权人是否已付。 | `art1181_independent_claims`, `art1181_other_expense`, `art1181_already_paid`, `art1181_payment_status` |

### 同一笔丧葬费，分别核对两种请求

假设被侵权人已死亡，丧葬费合理。表中的“已付”均指侵权人已支付本次请求涉及的这笔费用。

| 请求人 | 侵权人是否已付 | 以近亲属身份请求承担责任 | 以付款人身份请求赔偿该笔费用 |
| --- | --- | --- | --- |
| 未垫款的近亲属 | 否 | 成立 | 否 |
| 垫款的朋友，已确认不属于近亲属 | 否 | 否 | 成立 |
| 垫款的近亲属 | 待核 | 成立 | 待核 |
| 垫款的近亲属 | 是 | 成立 | 否 |

第一款的身份判断成立，不代表同一笔费用可以重复受偿。侵权人已经支付医疗费，也不能据此推断其已支付丧葬费。部分付款对应哪一笔费用、还剩多少，由个案证据确定。

模型分别接收医疗费或丧葬费、其他适用费用的认定结果。两类都明确排除时，第二款的费用条件为否。若前者为否、后者待核且其他条件均满足，费用请求仍待核。每一项否定仅针对表中相应的请求依据。
