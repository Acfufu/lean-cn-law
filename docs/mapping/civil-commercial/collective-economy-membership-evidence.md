## 农村集体成员资格、非成员表决与权益保留的证据边界

[《中华人民共和国农村集体经济组织法》](https://zcggs.moa.gov.cn/tzgg/202407/t20240702_6458184.htm)（2025-05-01 起施行的版本，`cn_03_024`）

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence`。

成员大会票数缺失或异常时，能否排除非成员享有指定权利的提案？成员身份丧失后，哪些事实还会影响既有权益保留？

区分未查清票数、有效票不足四分之三、权利项号不在列三种情况。另对照成员确认、自愿退出、法定丧失和婚姻保护，核实每项否定需要排除哪些事实。 以下定理直接调用[原模型](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/Membership.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第11条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L15) | 居民基础条件 | 现户籍与曾有户籍均排除，或稳定关系、生活保障任一否定，才排除该组条件。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.resident_negated_iff` |
| [第12条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L21) | 两类增员 | 生育触发项独立。排除一般确认路径须同时排除结婚、收养和政策性移民。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.addition_negations` |
| [第15条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L28) | 权益提案未通过的条件 | 人数有效且赞成不足四分之三才按票数否定。缺票、零分母或赞成超过总人数时，仍可因独立条件否定。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.extension_negated_iff` |
| [第15条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L48) | 票数缺失与权利项号 | 其余资格均确认而无计票时，任何项号均不能凭此获准。第七项待核，第八项被排除。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.missing_tally_does_not_extend_scope` |
| [第16条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L58) | 退出与退出后的事项 | 书面申请或组织同意被否定即排除许可。协商和不得要求分割的触发只看实际退出。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.exit_and_consequences` |
| [第17条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L64) | 身份丧失 | 各事由都须排除。公务员一项可由非公务员或属于聘任制排除。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.loss_negated_iff` |
| [第17条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L74) | 可协商保留的两项丧失事由 | 是否另取身份与公务员例外独立。其他丧失事由本身不打开或关闭这项范围。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.special_loss_conditions` |
| [第17条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L85) | 保留既有权益 | 两项事由均排除，或因果、合规、协商、期限及既有权益限制任一不合，即排除本款保留。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.retention_negated_iff` |
| [第18条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L93) | 婚后身份保护 | 婚姻被排除或已取得另一组织身份才否定本款保护。第一款所涉原因另行保留。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.marriage_negated_iff` |
| [第18条](../../../CnLaw/Semantics/CivilCommercial/CollectiveEconomy/MembershipEvidence.lean#L100) | 婚后保护与其他事由 | 已婚且未另取身份时，第二款保护成立，独立的其他丧失事由仍能触发第17条。 | `CnLaw.Semantics.CivilCommercial.CollectiveEconomy.MembershipEvidence.shield_with_independent_loss` |

第15条分母为全体成员大会成员。更严规则另核，表决只涉及第13条第七、九、十项权利。第17条按已经核明的丧失原因、协商与期限审查，单项保护或例外不排除其他独立事由。
