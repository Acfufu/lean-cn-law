## 合作社退社受阻、除名程序与年终结算的证据条件

[《中华人民共和国农民专业合作社法》](https://nyncw.sh.gov.cn/fl/20190621/0009-117708.html)（2018-07-01 起施行的版本，`cn_03_021`）

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence`。

退社申请受哪套规则约束还不清楚时，哪些事实足以阻却办理？年度终了与除名程序各自影响哪些结果？

将申请不合要求与法定禁止办理分开。除名核查事由、表决和陈述机会，成员资格终止另看年度终点。五项内部结算各有独立的否定条件。 以下定理直接调用[原模型](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExit.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第25条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L15) | 申请不合要求 | 适用特别规定时核完整章程方案。普通规则下书面、送交和分类期限独立判断，成员类别未明时两期限都错过才因期限否定。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.application_negated_iff` |
| [第25条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L28) | 申请符合要求 | 特别规定适用时整体验证章程方案。普通规则下类别未核时，书面、送交与两种期限都须通过。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.application_established_iff` |
| [第51条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L41) | 无法办理退社 | 申请被否、法定解散、法院已受理破产申请三者任一足够，不能仅凭申请待核否定办理。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.processing_negated_iff` |
| [第51条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L48) | 章程适用尚未核定 | 没有法定阻却时申请待核，发生法定解散即不能办理。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.dissolution_before_notice_resolution` |
| [第26条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L58) | 除名程序的肯定条件 | 至少一项事由和一种有权会议表决通过，还须提供陈述机会。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.removal_established_iff` |
| [第26条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L67) | 除名程序的否定条件 | 事由全无、两会均未通过或未给陈述机会，任一可排除程序符合。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.removal_negated_iff` |
| [第26条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L76) | 会计年度终了 | 未到年终或退社与除名均被排除才能否定这一终止结果。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.year_end_conditions` |
| [第27条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L85) | 既有合同继续履行 | 并非终止前合同，或章程、另行约定中有一种例外成立，即排除本项继续履行要求。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.continuation_negated_iff` |
| [第28条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L92) | 结算项目分别成立 | 每一项目都需要资格已终止、相应账户或终止前财务事实成立，不能凭另一项确认。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.allocation_confirmations` |
| [第28条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L102) | 五项内部结算 | 资格终止被否定则五项均排除。终止未定时，每项只能由自身范围被否而排除。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.allocation_negations` |
| [第28条](../../../CnLaw/Semantics/CivilCommercial/Cooperative/MembershipExitEvidence.lean#L112) | 年终前后的对照 | 已退社时，不论除名状态如何，年终前五项全否，年终时各自按原事实核定。 | `CnLaw.Semantics.CivilCommercial.Cooperative.MembershipExitEvidence.withdrawal_settlement_transition` |

适用于普通农民专业合作社。沿用原模型的会计年度、三个月和六个月期限核定结果及章程适用范围。第51条所指解散限第48条第一款情形。程序判断不代替实际退社、除名或对外债务认定。
