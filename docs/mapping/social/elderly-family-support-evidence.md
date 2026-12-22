## 家庭赡养、婚姻变化与调解中批评教育的证据界限

[《中华人民共和国老年人权益保障法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html)（2018-12-29 起施行的版本，`cn_06_012`）

模块与命名空间均为 `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence`。

家庭成员关系还没有核清，能否认定联系义务不成立？已经查实住房纠纷，能否直接断定须对家庭成员进行批评教育？

分别检验主体资格、义务是否触发、履行是否欠缺。主体未经确认时保留待核，进入适用范围后再判断哪些反证足以排除所查条件。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第17条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L14) | 委托耕种 | 赡养人身份确定后，非承包田地或两种耕种方式皆被排除，才否定本项。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.cultivation_negated_iff` |
| [第17条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L20) | 收益与履行分开 | 承包田地确定、未亲耕时，耕种履行随委托证据变化，收益归属不变。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.delegation_changes_only_performance` |
| [第18条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L25) | 联系义务范围 | 仅在家庭成员身份成立且分开居住被否定时，排除本款联系义务。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.contact_trigger_negated_iff` |
| [第18条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L29) | 经常联系 | 家庭成员未分居或确有经常联系，均排除本款所查的履行欠缺。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.contact_lapse_negated_iff` |
| [第19条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L34) | 拒养理由 | 须已确认赡养人身份，且放弃继承和其他理由下的拒养均被排除。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.refusal_negated_in_scope_iff` |
| [第19条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L42) | 力不能及的劳动 | 对已确认的赡养人，无要求或劳动未超出能力均可排除所查禁止行为。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.excessive_labor_negated_iff` |
| [第21条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L47) | 婚后生活干涉 | 已确认亲属身份时，事项不属婚后生活或干涉被排除，才否定本项。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.interference_negated_iff` |
| [第21条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L52) | 婚姻关系变化 | 已有义务且未发生婚变，排除本款的婚变情形。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.change_application_negated_iff` |
| [第21条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L56) | 因婚变拒养 | 原义务和婚变均须确认，才能根据拒养反证排除这一禁止行为。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.change_refusal_negated_iff` |
| [第23条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L61) | 成年弟妹的扶养 | 弟妹身份确认后，曾受扶养、成年、能力、兄姐无赡养人中任一被否定即排除。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.sibling_obligation_negated_iff` |
| [第75条](../../../CnLaw/Semantics/Social/ElderFamily/SupportAndReliefEvidence.lean#L72) | 调解中的批评教育 | 已确认家庭关系和适格纠纷时，未在调解或没有过错均可否定该义务的触发。 | `CnLaw.Semantics.Social.ElderFamily.SupportAndReliefEvidence.education_negated_iff` |

限已确认的老年人与同一家庭关系。婚姻变化一项为否，只表明没有查实的变化可适用该项规则，不能据此推定赡养义务消灭。经常联系、负担能力和过错均须另核。
