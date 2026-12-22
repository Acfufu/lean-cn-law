## 文物出境禁令、展览审批层级和复出境查验

[《中华人民共和国文物保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_65ed6618f18940419446ca4e4b23b5bf.html)（2025-03-01 起施行的版本，`cn_04_004`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence`。

一级文物恰占展品总数的20%，应当查哪份批文？一级文物件数不变，只少一件普通展品，结论如何改变？

同时核对120件（套）和20%两项门槛。一级文物为1至120件（套）时，恰占五分之一仍查国务院文物行政部门批文，总数减少一件（套）就改查国务院批文。两条路径都要另核审核登记。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第77条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L14) | 禁令的排除 | 归类不冲突时，三类均不属、依法出展、特殊需要且获国务院批准，任一项足以排除本条禁令。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.embargo_excluded_iff` |
| [第77条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L30) | 仅获特殊需要批文 | 已知国有、排除非国有珍贵文物和依法出展，获批仍须核特殊需要本身。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.special_need_after_approval` |
| [第78条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L36) | 一般出境 | 审核允许、随后发证、指定口岸、海关申报、凭证放行中任一环节确认不符即否定手续齐备。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.ordinary_exit_defect_iff` |
| [第78条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L41) | 申报仍待查 | 其他四环节均符合时，申报证据单独决定该项手续判断。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.declaration_still_required` |
| [第79条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L45) | 无需上报国务院 | 总数为正、一级文物数不超过总数，且件数和占比均未超过门槛。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.department_route_iff` |
| [第79条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L53) | 占比恰为五分之一 | 一级文物为1至120件（套），无一级孤品和易损品，查审核登记与部门批文。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.at_share_limit` |
| [第79条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L59) | 减少一件普通展品 | 同一件数区间内，固定一级文物数，只减少一件（套）普通展品，改查审核登记和国务院批文。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.one_fewer_other_exhibit` |
| [第79条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L65) | 件数单独超限 | 一级文物超过120件（套）时，即使恰占五分之一也查国务院批文。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.count_overrides_equal_share` |
| [第79条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L71) | 禁展品与批文 | 一级文物数为正且清单有效时，一级孤品、一级易损品、审核登记不符或所需批文不符均可否定手续。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.exhibition_defect_iff` |
| [第80条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L93) | 临时进境后复出境 | 原机构、查验无误、随后发证和凭证放行，任一项确认不符即否定手续齐备。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.reexport_defect_iff` |
| [第80条](../../../CnLaw/Semantics/Administrative/CulturalRelics/PermissionsEvidence.lean#L98) | 核对原机构 | 已查验无误、发证并凭证放行，仍须单独核对是否原审核登记机构。 | `CnLaw.Semantics.Administrative.CulturalRelics.PermissionsEvidence.examiner_identity_controls` |

数量标准据[文物保护法实施条例](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_081f41d0e8f04f768377b457f4a323a4.html)（2017-10-07修订）第48条第2款。同批展品须按相同单位计数。第79条这里仅核出境一程的指定条件，不涵盖条例第49条所列此前未在国内正式展出等其他情形。排除第77条禁令不代表海关已经放行。
