## 农产品冷链、储运和销售标识的缺项判断

[《中华人民共和国农产品质量安全法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_f5a0c2c6c3724a6aad91645043b012ce.html)（2023-01-01 起施行的版本，`cn_05_038`）

模块与命名空间均为 `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence`。

冷链运输工具有一项确认未检，其他对象仍待查。能否认定这一环节有缺项？售前已包装时，能否据此确认产地和添加剂名称齐备？

第33、35、38、43、44条分别检查冷链、器具、混储混运、售前形式与标识。逐项区分已确认的缺项、尚缺证据和不在核查范围内的情形。器具检查问是否符合要求，混储混运检查问是否发生禁止行为，两列方向相反。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第33条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L15) | 冷链对象 | 仅在主体已核实且明列对象或其他适用要求至少一项确定未履行时，检查结果为否。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.cold_check_failed_iff` |
| [第35条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L23) | 器具合格 | 器具一列为是当且仅当各类均安全且无害，与是否混运无关。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_passed_iff` |
| [第35条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L30) | 器具不合格 | 任一类安全性或无害性确定为否，足以使器具一列为否，反之亦然。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_failed_iff` |
| [第35条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L37) | 排除混放 | 同储与同运都已否定才排除禁混行为，无需先证明器具合格。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.mixing_excluded_iff` |
| [第35条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L42) | 器具待查且已混储 | 器具无已知缺项但有安全性待查时，首列待核。与有毒有害物质同储即使混运未核也使第二列为是。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.gear_pending_with_storage` |
| [第38条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L54) | 售前形式 | 主体与适用要求已核实，且两条适用路径均未完成，才明确否定售前形式。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.presale_failed_iff` |
| [第38条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L64) | 明列六项 | 明列六项中任一项确定缺失，信息齐备一列才为否。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.particulars_failed_iff` |
| [第38条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L70) | 添加剂标名 | 确认没有使用或已按规定标名，即可排除这一遗漏。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.additive_omission_excluded_iff` |
| [第38条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L75) | 产地待查 | 产地未核、其余五项齐备时，使用添加剂却确认未标名的结论仍为是。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.origin_pending_additive_missing` |
| [第43条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L92) | 转基因标识 | 属性已否或已按规定标识，才排除这一专门标识遗漏。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.bio_omission_excluded_iff` |
| [第44条](../../../CnLaw/Semantics/Economic/AgriProductQuality/OriginLabelingEvidence.lean#L97) | 检疫附件 | 确认无需检疫或标志与证明两者齐备，才排除附件遗漏。 | `CnLaw.Semantics.Economic.AgriProductQuality.OriginLabelingEvidence.quarantine_omission_excluded_iff` |

沿用原模型的适用范围。具体产品适用的包装或标识要求、检疫范围和依规标识情况由外部核定。六项信息齐备只回答明列项目。未定可表示主体不在范围内或证据不足，需先核适用范围。各项结果不决定整批放行、实际污染或处罚。
