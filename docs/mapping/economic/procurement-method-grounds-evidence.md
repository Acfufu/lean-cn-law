## 政府采购的替代事由与累计添购超限的否定条件

[《中华人民共和国政府采购法》](https://www.sac.gov.cn/xxgk/flfg/art/2015/art_554940d0594a40a6a877dfebf36f9f44.html)（2014-08-31 起施行的版本，`cn_05_032`）

模块与命名空间均为 `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence`。

添购金额刚好达到原合同的一成，但向原供应商续购的必要性还没查明。再增加一分钱，能否连同单一来源的其他路径一起排除？

对邀请招标、竞争性谈判、单一来源及询价分别给出排除事由的充要条件。把同一合同的累计添购结果代入单一来源判断，检验超限对其余路径的影响。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGrounds.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第29条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L14) | 邀请招标 | 须排除特殊性或由此导致的供应范围限制，并排除费用占比过大。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.invitation_excluded` |
| [第29条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L19) | 费用占比待核 | 明确不具有特殊性时，供应商范围如何都不能消除费用分支的不确定性。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.costs_pending` |
| [第30条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L22) | 竞争性谈判 | 三种招标失败均排除后，仍须排除复杂或特殊导致需求不明、时间不足和总额无法预估。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.negotiation_excluded` |
| [第30条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L30) | 技术复杂且规格明确 | 排除其他事由后，技术复杂且规格明确时，能否确定具体要求单独决定结果。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.requirements_decide` |
| [第31条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L35) | 累计添购 | 超限、两种需求均被排除、无需向原供应商续购，任一项均足以排除添购事由。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.addition_excluded` |
| [第31条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L43) | 触顶与超出一分 | 一致性需求成立但续购必要性待核时，恰好触顶仍待核，多一分则排除。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.one_fen_with_missing_evidence` |
| [第31条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L50) | 单一来源整体排除 | 须同时排除唯一来源、紧急情形下无法另购和添购事由。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.sole_excluded` |
| [第31条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L55) | 添购超限后 | 即使累计已超限，也须排除唯一供应商和紧急采购分支，才能否定整体事由。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.after_excess` |
| [第32条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L60) | 询价排除条件 | 货物、规格统一、标准统一、现货充足和价格变化小中至少一项被排除。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.inquiry_excluded` |
| [第32条](../../../CnLaw/Semantics/Economic/GovernmentProcurement/MethodGroundsEvidence.lean#L65) | 现货充足与否待核 | 货物、规格和标准条件满足而现货待核时，价格变化小被排除才会明确否定询价事由。 | `CnLaw.Semantics.Economic.GovernmentProcurement.MethodGroundsEvidence.stock_pending` |

限货物或服务，询价限货物。只检验既有模型中的具体事由。公开招标门槛、审批程序、事实之间的因果关系和交易是否实际发生另核。金额按已查明的整数分计。
