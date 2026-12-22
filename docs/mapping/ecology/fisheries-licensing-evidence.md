## 捕捞发证、持证作业与船检顺序的否定条件

[《中华人民共和国渔业法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202609/t20260908_1165306.shtml)（2026-05-01 起施行的版本，`cn_07_004`）

模块与命名空间均为 `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence`。

用船情况未查清而缺少船证，是否足以否定许可条件？地方发证时，若与上级限额不符，申请材料仍待查会改变判断吗？

第31至36条区分船网工具指标、发证层级、他国管辖海域批准、许可条件、地方限额、证载要求、核定航区与下水前检验。无船例外只涉及船证。无证和发证情况未查明分别处理。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第31条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L15) | 船网工具指标 | 确认无需指标或申请检验前已取得指标，才排除此项顺序违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.early_application_excluded_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L20) | 发证层级不足 | 确无证、县级证遇规定渔场或公海、省级证遇公海，恰好穷尽层级检查为否的情形。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_insufficient_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L31) | 发证层级足够 | 中央证满足本项，省级证须排除公海，县级证还须排除规定渔场。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_sufficient_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L42) | 他国管辖海域 | 排除在他国管辖海域作业或确认已获法定批准，才排除此项违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.foreign_breach_excluded_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L47) | 许可条件齐备 | 确认不用船或三证齐备，另须渔具、方法和其他条件全部符合。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_passed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L57) | 许可条件欠缺 | 船证欠缺只有确认用船时才足以否定。渔具、方法或其他条件不符均可独立否定。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_failed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L67) | 地方发证限额 | 上级限额不符独立否定地方检查，不依赖用船或材料能否查清。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.local_check_failed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L76) | 用船待查 | 用船待查、国籍证书确认欠缺、其余非船证条件满足时，许可条件待核，限额不符仍否定地方检查。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.missing_nationality_pending` |
| [第34条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L83) | 证载要求 | 含其他证载要求在内，任一项确认违反就否定本项符合性，反之亦然。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.terms_failed_iff` |
| [第35条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L89) | 核定航区 | 航行、作业两方面均确认未越区才排除这项违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.outside_zone_excluded_iff` |
| [第36条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L94) | 下水或作业前检验 | 至少命中一类船舶且事前已经检验合格，才否定检验顺序违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.inspection_breach_excluded_iff` |

捕捞许可检查限于应持证作业，个人娱乐性垂钓或手工采集零星获得水产品的情形须先按第32条第6款排除。其他许可条件、渔场和海域归属、限额与检验事实由外部核实。合格判断只涵盖各项所问条件，不决定具体权限、批准或处罚。
