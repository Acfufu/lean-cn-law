## 契税登记查验、拒办与退税申请的独立判断

[《中华人民共和国契税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html)（2021-09-01 起施行的版本，`cn_05_058`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence`。

登记机构已经查验信息，能否据此排除拒办？已有退税事由但还没申请，哪些判断可以先作出？

把时间顺序、查验事实和缴税合规分开，再检验退税申请资格与依法办理申请的先后关系。逐项排除与证据尚缺会得到不同结果。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第9条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L14) | 日期冲突 | 没有凭据日期和两个日期相异，恰好是无法定出单一日期的两类输入。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_unique_date` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L19) | 登记前申报缴纳 | 两时刻齐全且办税完成不早于登记，才判未满足严格先后。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.late_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L23) | 缺少时刻 | 任一时刻未知与时间顺序已明确不合要求严格分开。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.order_open` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L28) | 查验记录 | 三条查验途径都明确排除，才可断言没有查验。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_checked_evidence` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L33) | 拒办依据 | 确认已按规定纳税才排除这一项拒办理由。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.refusal_excluded` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L37) | 查过信息，纳税情况待核 | 无论两类凭证如何，查验已完成而拒办依据仍待核。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.checked_without_decision` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L42) | 退税申请资格 | 登记前条件或已缴事实被排除，或四项事由全被排除，才可否定申请资格。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_application_right` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L48) | 办理申请 | 明确没有申请或申请资格被排除，均可独立排除这一路办理义务。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.no_processing` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistrationEvidence.lean#L53) | 合同已解除 | 登记前和已缴均确认，解除事由成立时，申请资格固定，办理条件随申请事实变化。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistrationEvidence.termination_separates_filing` |

普通权属转移按既有模型取时。两个凭据日期冲突只表示不能据此确定同一个日期。拒办条件被排除不代表准予登记，办理申请不代表退税获准。
