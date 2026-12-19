## 赡养人拒养时，弟妹是否必须扶养，老年人能否直接起诉？

模块 `CnLaw.Semantics.Social.ElderFamily.SupportAndRelief`，命名空间 `CnLaw.Semantics.Social.ElderFamily.SupportAndRelief`。

[《中华人民共和国老年人权益保障法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_3c63a2ea4deb48c3810cfe7390a591e8.html)（`cn_06_012`）[第三次修正](https://www.caac.gov.cn/XXGK/XXGK/FLFG/201901/t20190110_193990.html)自 2018-12-29 施行。[2026-08-28 现行有效法律目录](https://www.samr.gov.cn/fgs/sjdt/art/2026/art_93a4fbac2ce14ab6baab60b0cd452ef4.html)列明该版。检索此后至 2026-12-18 的修改、废止决定，未发现本法有变。所引官方原文与固定镜像 `lexifina/china-law@8cfb75cf/法律/老年人权益保障法` 一致。

先核实当事人属于本法老年人，每次查同一关系下的一项事实。否定只表示所查条件不成立。同一事实的证据相互冲突时按未决输入。

| 条款 | 事实与边界 | 证明 |
| --- | --- | --- |
| 17(1) | 老年人承包的田地，赡养人亲耕或委托他人耕种均可。收益归属只取决于该地是否为老年人承包的田地，与赡养人身份及履行情况无关。未核林木、牲畜及实际收益交付。 | `cultivation_iff`、`yield_despite_default`、`yield_eq_contracted_land` |
| 18(2) | 分开居住的家庭成员须经常看望或问候。综合联系记录能否达到“经常”由外部核定。分居者即使已经常联系或频率待核，义务仍在。 | `contact_lapse_iff`、`frequency_open`、`contact_duty_eq_apart` |
| 19(1) | 放弃继承权或其他理由下任一拒养事实成立，即触及禁止。仅排除前者而后者未明，结论未决。 | `refusal_iff`、`incomplete_grounds` |
| 19(3) | 赡养人提出要求且劳动超出老年人能力即触及禁止。无须证明已经劳动。身份未核实或不符时，拒养和劳动要求的归责均未决。 | `labor_iff`、`outside_supporter` |
| 21(1–2) | 子女或其他亲属不得干涉婚后生活。再婚等婚变不消除任何赡养人原有的赡养义务。未发生婚变却称据此拒养时，拒养判断未决。 | `kin_interference_iff`、`change_and_refusal`、`inconsistent_change` |
| 23(2) | 年老兄姐曾扶养该弟妹，弟妹成年、有负担能力且该兄姐无赡养人，才满足本款。已有赡养人却拒养，不能仅凭拒养推定无人赡养。 | `sibling_iff`、`supporter_evidence`、`refusal_not_absence` |
| 75(1–2) | 家庭成员间的赡养、扶养、住房、财产或其他经核属于本款的纠纷，可申请调解或直接起诉，无需先行调解。两项资格的判断始终相同。资格未确认时，批评教育义务待核。调解组织正在调解且该成员有过错，才触发批评教育义务。未核调解方式、受理或先予执行。 | `direct_suit_iff`、`mediation_fault`、`no_prior_mediation`、`mediation_eq_direct_suit`、`family_routes_negated_iff`、`family_routes_unresolved`、`education_from_disputes_iff`、`education_without_access`、`education_with_access` |

[赡养协议专题](care-and-access.md)已有放弃继承与再婚的组合算例。[住房与履行专题](elder-support-housing-performance.md)已核赡养人范围、配偶协助、住房、应继承或受赠财产、协议监督及督促履行。本次不登记第 14、15、16、20、22、24 条。
