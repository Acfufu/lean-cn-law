## 人民调解法中启动受阻、选择权与调解不成后的两项义务

[《中华人民共和国人民调解法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201101/t20110101_781290.html)（2011-01-01 起施行的版本，`cn_09_009`）

模块与命名空间均为 `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence`。

已经终止调解，尚未告知维权途径，调解是否不成仍待查。可以一并排除两项遗漏吗？仅证明何时构成遗漏，无法排除把待查当作义务未触发。

按同一民间纠纷的相应阶段核验，区分启动来源与能否调解、终止与告知。已终止只能排除终止事项未完成。是否因调解阻止当事人依法维权单独核对。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcess.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第18条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L14) | 受理前告知 | 两类机关身份均排除、纠纷不适宜调解或已过受理前阶段，任一可否定本条告知权限。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.referral_negated_iff` |
| [第17条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L20) | 启动来源 | 申请或委员会主动提出可确认来源，须两者都排除才否定来源。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.origin_bounds` |
| [第17条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L27) | 能否开始调解 | 一方明确拒绝、两种来源均无、各方自愿或平等条件不满足，任一即可阻断。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.commencement_negated_iff` |
| [第17条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L35) | 有来源仍受阻 | 能确认来源但不能开始，当且仅当有申请或委员会主动提出，另有明确拒绝、自愿不足或不平等。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.origin_without_permission_iff` |
| [第23条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L44) | 九项选择 | 选择或接受调解员、接受或拒绝调解、要求终止、两种公开性请求、表达与达成协议，任一受剥夺即排除完整保障。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.rights_negated_iff` |
| [第26条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L52) | 终止事项 | 调解不成被排除，或已终止，均可排除终止事项尚未完成。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.pending_end_negated_iff` |
| [第26条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L57) | 告知事项 | 调解不成被排除，或已依法告知，均可排除尚未告知的遗漏。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.pending_advice_negated_iff` |
| [第3条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L62) | 维权受阻 | 是否因调解阻止依法维权，独立保留原始三态，不受终止或告知影响。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.access_status_preserved` |
| [第26条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L66) | 仅告知事项未完成 | 调解不成已确认，已经终止且尚未告知，恰好使前两项分别为否和是。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.advice_only_outstanding_iff` |
| [第26条](../../../CnLaw/Semantics/Procedural/PeopleMediation/VoluntaryProcessEvidence.lean#L73) | 调解是否不成还未确认 | 已终止而未告知时，第一项可排除，第二项沿用调解不成的证据状态，第三项仍独立。 | `CnLaw.Semantics.Procedural.PeopleMediation.VoluntaryProcessEvidence.ended_without_advice` |

第23条核验能否行使选择权，未作选择不等于权利被剥夺。拒绝调解或要求终止不直接填作调解不成。第26条各救济途径的适用条件另核。
