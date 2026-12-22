## 地震监测保护、现场指挥与过渡安置的证据边界

[《中华人民共和国防震减灾法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201606/t20160602_780690.html)（2009-05-01 起施行的版本，`cn_04_033`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence`。

尚未查明能否增建抗干扰设施，是否就要新建监测设施？灾后安置用地已经交还，但不知道是否先复垦，如何区分交还义务与履行情况？

第24、48、51、59至61条分别核查工程避害与补救、临震应急期宣布依据、特别重大灾害现场组织、过渡安置和用地交还。既有模型对工作组另查需要，对交还另查先后次序。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第24条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L15) | 工程避害 | 工程类别已核定，设施或观测环境任一方面确定未能避害，才否定两方面均已避害。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.avoidance_failed_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L22) | 增建抗干扰设施 | 非国家重点工程、危害确实无法避免这一前提被排除、不能增建，任一即可排除增建路径。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.addition_excluded_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L28) | 新建监测设施 | 共同前提有一项被否定或确能增建时排除新建路径，未查清能否增建不能替代不能增建。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.replacement_excluded_iff` |
| [第48条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L34) | 宣布依据 | 主体地域匹配后，未发布预报意见或未依据预报震情才排除本项宣布依据。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.declaration_excluded_iff` |
| [第51条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L40) | 现场指挥机构 | 仅在等级已核实且并非特别重大时，排除本款成立现场机构的条件。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.field_excluded_iff` |
| [第51条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L48) | 工作组 | 等级确属其他三级或确认没有设组需要，均足以排除本款工作组条件。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.group_excluded_iff` |
| [第59条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L56) | 安置前提齐备 | 需要过渡安置与确保安全两项必须分别成立。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.placement_ready_iff` |
| [第59条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L61) | 安置前提欠缺 | 确认无安置需要或确认安全未获保障，均可否定两项前提齐备。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.placement_failed_iff` |
| [第60条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L66) | 选址四条件 | 交通、恢复生产生活两项便利且活动断层和严重次生灾害风险区均排除，选址一项才为是。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.site_ready_iff` |
| [第60条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L73) | 危险区域 | 任一便利条件被否定或任一危险区域被确认，选址即为否，即使其他事实未明。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.site_failed_iff` |
| [第61条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L80) | 交还义务 | 尚未到期或已转为永久性用地，才否定本句交还义务的触发。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.handback_not_due_iff` |
| [第61条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L85) | 复垦后交还 | 未到期、已转永久、未交还原使用者、未先复垦，逐项均能否定触发且履行这一合并判断。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.handback_combined_failed_iff` |
| [第61条](../../../CnLaw/Semantics/Administrative/EarthquakeEmergency/ResponseEvidence.lean#L91) | 交还后追查复垦 | 到期未转永久且已交还时，复垦先后次序决定第二列，第一列仍肯定。 | `CnLaw.Semantics.Administrative.EarthquakeEmergency.ResponseEvidence.return_requires_prior_reclamation` |

工程类别、危害确实无法避免、灾害等级、主体地域和用地期限均须外部核定。只谈各条所列判断。宣布依据成立不代表已经宣布，安置选址合格也不能单独证明整体安全。交还第二列合并适用与履行条件，单凭该列为否不能认定违约或违法。
