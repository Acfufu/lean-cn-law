## 耕地保护、村庄撤并与落户条件的否定证据

[《中华人民共和国乡村振兴促进法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=88908)（2021-06-01 起施行的版本，`cn_05_060`）

模块与命名空间均为 `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence`。

只查实村庄撤并程序违法，农民意愿还未查清，禁令是否已经触发？三项明列权利都没有被要求退出，能否据此排除落户附加条件？

第14、38、51、55、61、67条分别检查土地转换、耕地保护目标、建房、村庄撤并、进城落户、投入比例和地块资格。撤并沿用现有模型的解释，首列按意愿或程序任一违反判断，次列用两项同时违反的假设作对照。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第14条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L17) | 农用地转建设用地 | 原地类非农用地或去向非建设用地，即可排除该项转换。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.construction_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L22) | 耕地改作其他农用地 | 来源确非耕地，或林地、园地与其余转入用途全被排除，才排除此项管制。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.conversion_excluded_iff` |
| [第14条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L28) | 耕地总量与质量 | 同口径面积减少或质量确认未提高，任一项即使另一项待核也足以否定双目标。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.preservation_failed_iff` |
| [第38条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L38) | 违法占用耕地建房 | 建房、占用耕地、违法性中任一确定为否，才排除该行为特征。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.housing_excluded_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L43) | 撤并行为 | 确认没有撤并，或意愿与程序两项违反都已排除，才否定行为层面的禁令条件。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_conduct_excluded_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L49) | 任一违反 | 首列肯定要求主体、本地撤并成立，违背意愿与程序违法只需确证一项。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_triggered_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L55) | 两项排除 | 首列为否要求主体、本地撤并成立且两项违反均已排除。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.merger_excluded_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L61) | 假设两项俱违 | 对照列只在主体、本地撤并与两项违反全部确证时肯定。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.both_defects_iff` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L67) | 假设中的单项排除 | 对照列只要在范围内排除一项违反就为否，即使另一项待查。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.both_defects_excluded_iff` |
| [第55条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L73) | 进城落户 | 主体和落户场景已核，明列三权与其余权利都未被要求退出，才排除此项禁令。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.settlement_excluded_iff` |
| [第61条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L80) | 投入比例未提高 | 两期按同一正分母精确计量，比例有效且后期不高于前期才为否。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.investment_not_increased_iff` |
| [第67条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L86) | 地块资格 | 地类不符、三类经营用途全被排除、未依法登记，任一足以否定地块条件。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.parcel_excluded_iff` |
| [第50条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L134) | 城乡统筹 | 各级人民政府的主体证据与十六项履行证据合取，三种结果均与既有模型首列一致。功能空间和设施布局保留开放范围。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.integration_evidence` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L180) | 本地布局 | 县级或乡镇政府在辖区内的八项证据全肯定才肯定，任一明确未履行则否定，其余待核。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.layout_evidence` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L253) | 撤并瑕疵 | 原文两处分别取意愿和程序证据。同一次撤并与任一瑕疵的合取在三态下均与行为判断一致。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.decoded_merger` |
| [第51条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L264) | 逐项删去对照 | 任删一项，恰在撤并和被删项违反均证实、保留项违反被排除或待核时丢失肯定。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.omission_loss` |
| [第52条](../../../CnLaw/Semantics/Economic/RuralRevitalization/LandUseEvidence.lean#L221) | 基础设施 | 县级以上地方政府的主体证据与七项履行证据合取，对应原模型首列。规划、建设、管护均须核对开放列举的公共基础设施及新型基础设施。 | `CnLaw.Semantics.Economic.RuralRevitalization.LandUseEvidence.network_evidence` |

模型限定撤并主体为县级或乡镇政府，落户主体为县级以上地方政府。超出这两项判断的适用范围时保留未定。转用涉及管制不能单独推出占地违法。用途、权利兜底项和两期比例是否同口径需外部核实。地块条件不决定具体交易的效力。

### 没有发生撤并，还要查哪些职责？

[《中华人民共和国乡村振兴促进法》第50至52条](https://chinajob.mohrss.gov.cn/c/2021-05-26/305137.shtml)分别规定城乡统筹、村庄布局和基础设施职责。第50、52条的合取包括主体条件，合取为否不能单独证明政府失职。即使没有撤并，第51条仍须核对布局优化、尊重农民意愿、方便群众生产生活、保持乡村功能和特色、因地制宜安排、依法规划、分类有序建设和严格规范撤并。

例如，已查实撤并村庄且违反法定程序。若只查意愿，在意愿待核时会退回未定，在已排除违背意愿时会误判为否。既有行为判断在两种情形下都肯定。抽取记录中的“任何组织和个人”没有出现在禁令原文中，不能据此认定责任主体。地方程序和农民意愿证据仍须另核。
