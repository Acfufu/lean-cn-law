## 职业病诊断中的反证、调查期限与用工保护

[《中华人民共和国职业病防治法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/202509/t20250902_4189399.html)（2018-12-29 起施行的版本，`cn_06_015`）

模块与命名空间均为 `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence`。

已有肯定诊断但反证还在核实时，能否说医疗机构漏作了诊断？现场调查组织与资料判定的期间又从哪一步分别判断？

分开核对肯定诊断义务和未履行状态、提请调查和收到申请、保护期和解除终止行为。只证明各项何时成立，仍可能把反证未查清误作已有反证，或把日数缺失误作超期。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Social/OccupationalDisease/Diagnosis.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第44条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L14) | 诊断机构 | 机构不具备资格即否。仅凭地点排除时，须同时排除用人单位所在地、户籍地与经常居住地。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.venue_negated_iff` |
| [第46条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L19) | 应作肯定诊断的条件 | 查明没有反证才触发本款明文条件，查明有反证则排除这一依据。反证待核时不能任选其一。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.diagnosis_ground` |
| [第46条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L24) | 是否漏作肯定诊断 | 有反证或已作肯定诊断均排除本项遗漏。义务依据和是否已履行分别取证。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.omission_negated_iff` |
| [第46条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L29) | 诊断证明书 | 执业医师未参与、缺资格、未签署，或机构未审核、未盖章，任一明确缺项即否。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.certificate_negated_iff` |
| [第47条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L34) | 自行调查与部门组织 | 需要了解情况即可选择自行调查。无需了解或未向部门提出时，排除本项组织义务。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.inquiry_and_organisation` |
| [第47条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L39) | 十日内组织 | 需了解且已提出，组织用时已知且不超十日才成立。前提已否或用时确定超十日才否定。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.organisation_deadline` |
| [第48条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L48) | 提请与收件 | 资料异议、因解散无人提供、因破产无人提供均排除，才否定提请义务。部门收到申请另核。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.referral_and_receipt` |
| [第48条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L54) | 收件后三十日判定 | 收到申请且用时不超三十日才成立。未收到或用时已超过三十日可排除该组合。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.determination_deadline` |
| [第48条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L63) | 两种时限相反 | 在各自义务均已触发时，同样计入十一至三十日，现场调查组织超期而收件后判定仍及时。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.deadlines_diverge` |
| [第55条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L69) | 保护期间 | 排除疑似身份，或同时排除诊断与医学观察两段期间，才否定禁令触发。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.bar_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L74) | 行为是否触及禁令 | 禁令不适用，或解除与终止均未发生，均排除本条下的行为命中。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.prohibited_acts_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Social/OccupationalDisease/DiagnosisEvidence.lean#L80) | 保护已生效，行为未发生 | 疑似病人已在医学观察期，无论诊断期状态如何，若没有解除或终止，禁令成立但行为未触及。 | `CnLaw.Semantics.Social.OccupationalDisease.DiagnosisEvidence.observation_without_action` |

限原模型引用的 2018 年修正文本。反证涉及职业病危害因素与临床表现的必然联系，由专业人员核定。计入日数由外部提供，期限判断同时包含义务已触发这一前提，否定该判断不一概表示逾期。未命中本条解约禁令也不授权解约。
