## 捕捞发证、持证作业与船检顺序的否定条件

[《中华人民共和国渔业法》](https://www.mee.gov.cn/ywgz/fgbz/fl/202609/t20260908_1165306.shtml)（2026-05-01 起施行的版本，`cn_07_004`）

模块与命名空间均为 `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence`。

用船情况未查清而缺少船证，是否足以否定许可条件？地方发证时，若与上级限额不符，申请材料仍待查会改变判断吗？

第31至36条区分船网工具指标、发证层级、他国管辖海域批准、许可条件、地方限额、证载要求、核定航区与下水前检验。无船例外只涉及船证。无证和发证情况未查明分别处理。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第31条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L17) | 船网工具指标 | 确认无需指标或申请检验前已取得指标，才排除此项顺序违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.early_application_excluded_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L22) | 发证层级不足 | 确无证、县级证遇规定渔场或公海、省级证遇公海，恰好穷尽层级检查为否的情形。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_insufficient_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L33) | 发证层级足够 | 中央证满足本项，省级证须排除公海，县级证还须排除规定渔场。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issuer_sufficient_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L44) | 他国管辖海域 | 排除在他国管辖海域作业或确认已获法定批准，才排除此项违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.foreign_breach_excluded_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L49) | 许可条件齐备 | 确认不用船或三证齐备，另须渔具、方法和其他条件全部符合。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_passed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L59) | 许可条件欠缺 | 船证欠缺只有确认用船时才足以否定。渔具、方法或其他条件不符均可独立否定。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.eligibility_failed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L69) | 地方发证限额 | 上级限额不符独立否定地方检查，不依赖用船或材料能否查清。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.local_check_failed_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L78) | 用船待查 | 用船待查、国籍证书确认欠缺、其余非船证条件满足时，许可条件待核，限额不符仍否定地方检查。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.missing_nationality_pending` |
| [第34条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L85) | 证载要求 | 含其他证载要求在内，任一项确认违反就否定本项符合性，反之亦然。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.terms_failed_iff` |
| [第35条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L91) | 核定航区 | 航行、作业两方面均确认未越区才排除这项违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.outside_zone_excluded_iff` |
| [第36条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L96) | 下水或作业前检验 | 至少命中一类船舶且事前已经检验合格，才否定检验顺序违反。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.inspection_breach_excluded_iff` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L284) | 发证部门 | 一般为县级以上，规定渔场为省级以上，公海为国务院主管部门。他国管辖海域批准、条约、协定和有关国家法律另核。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.issue_thresholds` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L295) | 证件禁令 | 第5款与既有第70条模型共用七类行为，含其他形式转让。此处只对照行为范围。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.prohibited_forms` |
| [第32条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L308) | 免申请 | 个人通过娱乐性垂钓或手工采集零星获得水产品，免申请。任一必要条件被排除则排除此例外，其余证据不足的组合待核。地方管理职责仍在。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.exemption_bounds` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L341) | 逐款求值 | 对与两款清单分别排列一致的解码结果，第一款回到三项条件，第二款单独等于指标适应性，合并结果与原地方检查一致。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.decoded_conditions` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L380) | 适用顺序 | 第32条第6款例外待核或成立时分别返回适用待核或免申请。排除例外且其他前提具备时，省级仍查地方限额，国务院部门只核第一款。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.licence_review_cases` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L393) | 地方检查待核 | 取得条件与指标适应性至少一项待核且另一项未被否定。例如无船、方法待核、其余条件符合，指标不符仍否定地方检查。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.local_pending_iff` |
| [第33条](../../../CnLaw/Semantics/Ecology/Fisheries/LicensingEvidence.lean#L401) | 无船时的两种待核 | 例外既未证实也未排除时，是否适用仍待核。排除例外后，渔具、方法、其他条件及地方发证时的限额适应性中，至少一项待核且无一不符，才返回条件待核。船证事实不影响这两种边界。 | `CnLaw.Semantics.Ecology.Fisheries.LicensingEvidence.no_vessel_pending_iff` |

版别键取2025年12月27日修订日，第90条规定自2026年5月1日起施行。第32条第1、6款各按两条记录分别核对主体。第33条第1款保留印刷换行，合行后与一条记录对照。抽取中的申请人标签不决定受理条件。不用船只免船证，渔具、捕捞方法及其他条件仍分别核实。

分层检查以其他适用前提和发证权限已核实为限。渔场和海域归属、是否零星获取、证件、适用标准、限额适应性及检验事实均须外核。各项判断不决定批准或处罚。
