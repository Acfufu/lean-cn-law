## 律师事务所设立条件中的缺失证据与确定不达标

[《中华人民共和国律师法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=107061)（2026-09-01 起施行的版本，`cn_04_027`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence`。

合伙人数尚未核清，但设立人执业年限已明确不足，是否还要等待人数证据？成立年数待核且只有十九名执业律师的合伙所呢？

分别刻画共同条件、合伙所、个人所和分所门槛的否定条件，区分没有年限材料与材料已经证明年限不足。门槛定理调用[原模型](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormation.lean)，两阶段期限调用 `LawyerLicensingAndFirms.firmApprovalDeadlines`。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第17条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L17) | 共同条件 | 任一正面条件被排除，或确认有人在法定窗口受过停止执业处罚，就可否定共同条件。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.common_failure` |
| [第17条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L24) | 只有处罚记录待核 | 其他条件已满足时，处罚有无与共同条件取相反状态，处罚待核则共同条件待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.suspension_is_decisive` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L28) | 合伙人数及最低年限已知 | 任一数字低于三或共同条件被排除，足以判不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.known_partnership_failure` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L36) | 合伙人数未知 | 已知年限不足仍可排除，年限达标也不能补全缺失的人数。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_count` |
| [第18条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L43) | 合伙年限未知 | 年限缺证时，人数不足或共同条件被排除才会明确不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_partner_experience` |
| [第19条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L50) | 个人所设立年限 | 须已知不满五年或共同条件不满足，缺失年限本身不足以否定。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.individual_failure` |
| [第19条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L61) | 两种形式都缺少年限材料 | 合伙人数刚满三人且共同条件满足，缺年限使两条路径都待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.missing_years_both` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L71) | 分所双门槛 | 主体资格被否、成立不满三年或执业律师不足二十人，各自足以排除。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_failure` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L92) | 年限未明且人数已不足 | 只有十九名执业律师时，即便成立年数缺失，结果也确定不达标。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.short_staff_dominates` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L96) | 年限与人数达标，合伙性质待核 | 主体待核时，即使成立满三年且执业律师达标也仍待核。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.unknown_form` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L317) | 主体与双门槛 | 合伙所自身成立满三年且有至少二十名执业律师。两个下限与原判断对所有输入一致。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_model_bounds` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L327) | 待核的充要条件 | 尚不能确认全部条件，且无已知否定因素。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_pending_iff` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L335) | 第1款转引第21条 | 受理起二十日审查、收件起十日审核决定。各段单独判断，缺证的一段保留未定。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_referred_deadlines` |
| [第22条](../../../CnLaw/Semantics/Administrative/Lawyer/FirmFormationEvidence.lean#L347) | 一段超期，另一段待核 | 一段有日数且超过本段上限，另一段缺日数。两个方向都成立。 | `CnLaw.Semantics.Administrative.Lawyer.FirmFormationEvidence.branch_overdue_pending_iff` |

沿用原模型对设立人、处罚窗口与经验年限的核定。合伙人数不同于分所条件所用的执业律师人数。只核主体与数字门槛，不判断审批结果。

### 申请材料、办理程序与分所债务

投影采用2026年8月28日修正、9月1日起施行的文本。第20条列出五类设立材料，合伙所另交合伙协议。第22条转引第21条程序，仅凭这一转引不能把第20条材料清单套用于分所。

第21条核对申请、审查、报送意见与全部材料、审核决定，以及准予时发证或不准予时书面说明理由。第22条按拟设分所所在地确定省级司法行政审核机关。省略的申请主体依上下文补出。合伙所对其分所债务承担责任，仍须另核分所关系和债务归属。门槛达标不推定获准。

第20条第一款保留印刷项号与换行，仅在对照抽取引文时拼接各行。提交义务和五类材料分别核对。主体投影区分申请人、受理部门、省级决定机关和承担债务的合伙所。第22条首句的许可与主体门槛分别核对。

例如，按适用规则核算各阶段日数后，受理后经过二十一日才审查，省级部门收件后的经过日数未知，第一段超期，第二段待核。反过来，审查日数不明而收件后十一日才决定，第一段待核，第二段超期。共享动作区分审核与批准，具体机关、起算点及书面要求由各条模型保留。

投影使用8月28日的全文版别键，原计算模型使用9月1日的施行日作键。定理比较计算参数和结果，未证明两键相同。[北京市司法局转载本](https://sfj.beijing.gov.cn/sfj/zwgk/2024zcwj/744120751/fl91/744123073/index.html)第22条转引第18条。此处期限分析按上引商务部文本转引第21条，异文留待法学复核。参见[相邻设立模型](lawyers-and-notarization-profession.md)。
