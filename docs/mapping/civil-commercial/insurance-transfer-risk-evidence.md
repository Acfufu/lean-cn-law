## 保险法中转让通知、增险免责与解除限制的否定条件

[《中华人民共和国保险法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_4c715a53f3d4402c89f62ae77809f638.html)（2015-04-24 起施行的版本，`cn_03_010`）

模块与命名空间均为 `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence`。

受让人是否通知尚未查明，能否直接排除转让增险免责？仅证明何时免责成立，仍容许把待查的通知一律视为已履行。

分别列出足以排除通知义务、未履行、免责、加费与解除的原始事实。并列核验航程险解除禁令和加费条款，区分货运险例外与收悉后的三十日期限。 以下定理直接调用[原模型](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRisk.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L15) | 转让通知义务 | 转让未发生、货运险或另有通知约定，任一即可排除本款义务。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.notice_duty_negated_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L22) | 未履行通知义务 | 除义务被排除外，被保险人或受让人任一已及时通知也能排除未履行。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.notice_failure_negated_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L30) | 转让增险免责 | 通知义务未履行的判断为否，或显著增险及两段因果中任一被排除，均能否定本项免责。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_defence_negated_iff` |
| [第50条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L39) | 解除禁令 | 保险责任尚未开始，或已排除货运险和运输工具航程险，才可排除本条禁令。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.termination_bar_negated_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L44) | 收悉后的加费 | 转让、显著增险、转让因果、收悉或加费约定被否定，或核定天数超过30日，才排除此项加费。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_increase_negated_iff` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L53) | 收悉后的解除 | 除增险、收悉与期限外，须独立核实解除约定与第50条禁令。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.transfer_termination_negated_iff` |
| [第52条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L65) | 一般增险通知 | 合同不在有效期或危险未显著增加，均可排除本条通知义务。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_notice_negated_iff` |
| [第52条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L70) | 一般增险加费 | 在有效期和显著性之外，仅再核合同是否允许加费。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_increase_negated_iff` |
| [第52条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L75) | 一般增险解除 | 即使允许按约解除，第50条禁令仍可单独阻却解除。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_termination_negated_iff` |
| [第52条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L83) | 一般增险免责 | 有效期、显著增险或出险因果被排除，或已按约及时通知，即可否定本项免责。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.risk_defence_negated_iff` |
| [第50条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L90) | 禁令与加费并存 | 责任已开始的运输工具航程险遇显著增险，有效期及增险均确认后，加费随约定变化，解除始终被阻断。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.voyage_separates_options` |
| [第49条](../../../CnLaw/Semantics/CivilCommercial/Insurance/TransferRiskEvidence.lean#L96) | 受让人是否通知不明 | 转让、增险及两段因果均确认，原被保险人未通知且受让人通知待查时，单改货运险状态可把待核变为排除。 | `CnLaw.Semantics.CivilCommercial.Insurance.TransferRiskEvidence.cargo_exception_resolves_defence` |

按同一财产保险合同及同一增险事件分别核验。通知是否有效、危险变化显著性与事故因果外核。第49条传入已核定起算、顺延和截止时点的天数，无法确定时用 none。第52条不套用该期限。单项免责被排除不直接决定赔付。
