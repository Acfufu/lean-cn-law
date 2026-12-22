## 律师事务所设立条件中的缺失证据与确定不达标

[《中华人民共和国律师法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061)（2026-09-01 起施行的版本，`cn_04_027`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence`。

合伙人数尚未核清，但设立人执业年限已明确不足，是否还要等待人数证据？成立年数待核且只有十九名执业律师的合伙所呢？

分别刻画共同条件、合伙所、个人所和分所门槛的否定条件，区分没有年限材料与材料已经证明年限不足。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormation.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第17条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L14) | 共同条件 | 任一正面条件被排除，或确认有人在法定窗口受过停止执业处罚，就可否定共同条件。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.common_failure` |
| [第17条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L21) | 只有处罚记录待核 | 其他条件已满足时，处罚有无与共同条件取相反状态，处罚待核则共同条件待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.suspension_is_decisive` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L25) | 合伙人数及最低年限已知 | 任一数字低于三或共同条件被排除，足以判不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.known_partnership_failure` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L33) | 合伙人数未知 | 已知年限不足仍可排除，年限达标也不能补全缺失的人数。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_count` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L40) | 合伙年限未知 | 年限缺证时，人数不足或共同条件被排除才会明确不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_experience` |
| [第19条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L47) | 个人所设立年限 | 须已知不满五年或共同条件不满足，缺失年限本身不足以否定。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.individual_failure` |
| [第19条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L58) | 两种形式都缺少年限材料 | 合伙人数刚满三人且共同条件满足，缺年限使两条路径都待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_years_both` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L68) | 分所双门槛 | 主体资格被否、成立不满三年或执业律师不足二十人，各自足以排除。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_failure` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L89) | 年限未明且人数已不足 | 只有十九名执业律师时，即便成立年数缺失，结果也确定不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.short_staff_dominates` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L93) | 年限与人数达标，合伙性质待核 | 主体待核时，即使成立满三年且执业律师达标也仍待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.unknown_form` |

沿用原模型对设立人、处罚窗口与经验年限的核定。合伙人数不同于分所条件所用的执业律师人数。只核主体与数字门槛，不判断审批结果。
