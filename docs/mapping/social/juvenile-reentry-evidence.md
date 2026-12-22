## 未成年人心理测评、安置帮教与反歧视的证据边界

[《中华人民共和国预防未成年人犯罪法》](https://tjca.miit.gov.cn/zwgk/zcwj/flfg/art/2021/art_9e4015c0908a45d1ae98d0bc6bc95899.html)（2021-06-01 起施行的版本，`cn_06_013`）

模块与命名空间均为 `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence`。

未成年人未同意心理测评时，自行社会调查权限是否随之消失？歧视事实已经成立，能否直接推定个人处分条件？

分开核验办案机关的两项许可、分别执行与继续教育、接回通知与帮教义务、同等权利与违反禁止。对歧视另查责令改正和个人处分的不同要件。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第51条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L14) | 自行社会调查 | 有权办案时调查许可成立，否则待核，均不由测评同意情况决定。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.survey_scope_exact` |
| [第51条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L19) | 心理测评 | 办案权限已明后，无实际需要或任一方不同意即可排除许可。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.testing_negated_iff` |
| [第53条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L24) | 分别执行 | 三种羁押或服刑情形均排除才否定首项，社区矫正单独取值。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.custody_exclusion_and_community` |
| [第53条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L30) | 分别关押、管理和教育 | 三项措施均已落实或三类适用事实均排除，才能否定缺项。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.custody_gap_negated_iff` |
| [第53条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L37) | 继续义务教育 | 四类情形均排除或义务教育已完成，均可排除本项触发。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.schooling_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L44) | 告知与配合 | 已核矫正关系后，告知缺项由已告知排除，配合缺项由无相关问题或已配合排除。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.support_gaps_negated_iff` |
| [第56条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L51) | 接回对象 | 释放关系已明后，无监护人或无法查明时转通知司法行政部门，协助安置始终保留。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.release_routes_negated_iff` |
| [第56条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L61) | 两地提前通知 | 确认释放关系后，替代事由均排除或任一法定地点已被通知，即排除该缺项。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.pickup_gap_negated_iff` |
| [第57条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L68) | 有效帮教措施 | 主体已明时，两类情形均不适用或措施与协助均落实，才排除缺项。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.local_support_gap_negated_iff` |
| [第58条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L75) | 同等权利范围 | 排除两类对象，或排除明列三领域与其他涵盖事项，才否定本项适用。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.equality_scope_negated_iff` |
| [第58条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L82) | 歧视事实 | 即使同等权利适用，仍可因歧视事实被否定而排除违反。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.discrimination_negated_iff` |
| [第63条](../../../CnLaw/Semantics/Social/JuvenileReentry/ProtectionEvidence.lean#L91) | 责令与处分 | 责令事由只看违反，处分条件须已确认责令与责任身份，才能因没有违反或没有拒不改正而否定。 | `CnLaw.Semantics.Social.JuvenileReentry.ProtectionEvidence.discipline_negated_and_order_ground` |

对同一未成年人逐环节核查。主体、监护事实和其他受保护领域另核。缺项被排除不代表全部措施都已实施。责令改正事由不等于已发出命令。
