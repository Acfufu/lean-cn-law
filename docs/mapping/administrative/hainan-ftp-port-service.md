## 海南自由贸易港口岸设立验收、“二线口岸”以外区域管理活动与口岸收费公开

> 模块 `CnLaw.Semantics.Administrative.HainanFtp.PortManagementService`，命名空间 `CnLaw.Semantics.Administrative.HainanFtp.PortManagementService`。

[模型](../../../CnLaw/Semantics/Administrative/HainanFtp/PortManagementService.lean)依据《海南自由贸易港口岸管理服务条例（试行）》（2025年7月30日海南省第七届人民代表大会常务委员会第十九次会议通过，2025年7月30日海南省人民代表大会常务委员会公告第83号公布，自2025年12月18日起施行；待全国目录补充登记键 `hainan_ftp_port_service_2025`）建模。该条例第29条同时废止《海南经济特区口岸管理条例》，制定依据为《中华人民共和国海南自由贸易港法》等有关法律、行政法规（第1条）。

模型重点刻画三条主线：第2条口岸封闭二分及第6条至第14条对外开放口岸与“二线口岸”的设立、验收、临时开放、临时启用与退出审批路径差异；第16条第2款“二线口岸”以外区域开展的动植物检疫检测、出岛农产品质量安全检验检测、通行附加费征收与减免等管理活动；第20条口岸收费目录清单在口岸现场与海南国际贸易“单一窗口”公布并实行动态管理。跨法桥接对接《海南自由贸易港法》第13、14条“一线放开、二线管住”、《海关法》第6、28条查验与批准措施以及《立法法》第84条第3款海南自由贸易港法规特殊授权。

| 条文 | 核心规范与判定边界 | Lean 声明与证明 |
|---|---|---|
| 第 2 条第 2 款 | 口岸封闭区分为“对外开放口岸”（经国务院批准直接出入国（关）境）与“二线口岸”（经国务院批准在海南自由贸易港与关境内其他地区之间进出）两类；两词均为原文逐字子串，不含机关名称。 | `portCategoriesMapping`、`portCategoriesBinding` |
| 第 6 条、第 11 条 | 对外开放口岸设立或者扩大开放，以及“二线口岸”设立，均由所在地市、县、自治县人民政府向省人民政府提出建议，省人民政府按照国家关于对外开放口岸准入退出管理的规定（“二线口岸”为参照该规定）报国务院批准；两类口岸最终均为 `stateCouncilApproval`。 | `portApprovalOutcome`、`portApprovalOutcomeModel`、`portApprovalOutcome_establishment_acceptance_uniform` |
| 第 7 条第 1 款、第 12 条第 1 款 | 两类口岸查验基础设施建成后均须经属地口岸查验机构意见、省口岸管理部门预验收并报请国家口岸管理部门正式验收；对外开放口岸预验收由省口岸管理部门会同直属口岸查验机构及省人民政府有关部门和单位进行，“二线口岸”由省口岸管理部门会同直属海关预验收并由直属海事、边检机构协同验收。六项参与组织以布尔字段逐一区分，避免混同两条文的参与主体。 | `facilityAcceptancePanel`、`facilityAcceptancePanelModel`、`secondLinePort_acceptancePanel_differs_from_openPort` |
| 第 7 条第 2 款、第 12 条第 2 款 | 已运行水运对外开放口岸内新建、改（扩）建码头、泊位对外开放，由所在地市县人民政府报省人民政府批准并报国家口岸管理部门备案（`provincialGovernmentApproval`）；已运行“二线口岸”内增设“二线口岸”功能的批准及验收按照国家有关规定执行（`nationalRulesApply`）。 | `portApprovalOutcome_wharfBerthOpen_and_temporaryUse_diverge` |
| 第 8 条、第 9 条、第 13 条 | 非对外开放口岸区域临时开放或者限制性对外开放口岸临时突破限制性条件，一律报国家有关部门批准（`nationalDepartmentApproval`），延长参照适用；已运行水运对外开放口岸尚未正式启用的水域、码头、泊位临时启用，由省口岸管理部门征求直属机构等意见后批准（`provincialPortDeptApproval`），航空口岸尚未启用航站楼参照适用；“二线口岸”及尚未设立“二线口岸”的港口、机场等临时启用按照国家有关规定执行（`nationalRulesApply`）。 | `portApprovalOutcome_wharfBerthOpen_and_temporaryUse_diverge`、`portApprovalOutcome_establishment_acceptance_uniform` |
| 第 10 条、第 14 条 | 对外开放口岸退出、暂时关闭和暂停部分功能按照国家有关规定执行；除不可抗力外，水运对外开放口岸开放范围内部分码头、泊位存在国家规定的退出情形之一的，由所在地市县人民政府征求属地口岸查验机构意见后向省人民政府提出申请，省人民政府参照新建、改（扩）建码头泊位启用程序实施退出管理（`provincialGovernmentApproval`）；“二线口岸”退出管理参照第10条执行。 | `portApprovalOutcome`、`portApprovalOutcomeModel`、`portApprovalOutcome_wharfBerthOpen_and_temporaryUse_diverge` |
| 第 16 条第 2 款 | 省人民政府农业农村、林业、交通运输等部门在“二线口岸”以外区域开展动植物检疫检测、出岛农产品质量安全检验检测、通行附加费征收、绿色通道车辆通行附加费减免等管理活动。模型以 `outsideSecondLinePort` 为真、`insideSecondLinePort` 为假刻画区域要求；因原句以“等管理活动”收尾，四项列名仅作 `OffPortActivity` 辅助分类，不作封闭枚举映射。 | `offPortActivityMandate`、`offPortActivityMandateModel`、`offPortActivity_outsideSecondLinePort_mandated` |
| 第 20 条 | 口岸收费目录清单须在口岸现场和海南国际贸易“单一窗口”两个渠道公布并实行动态管理；“口岸现场”“单一窗口”为原文逐字子串，不含机关名称。合规判定为“口岸现场公布 ∧ 单一窗口公布 ∧ 动态管理”三项合取，缺一不满足。 | `feeListChannelsMapping`、`feeListChannelsBinding`、`feeListDisclosureCompliantModel`、`feeListDisclosureCompliant_iff`、`feeList_disclosure_channels_are_port_and_singleWindow` |
| 枚举映射汇总 | 仅作两处封闭枚举映射：第2条“对外开放口岸”“二线口岸”对应 `PortCategory.openPort`、`PortCategory.secondLinePort`；第20条“口岸现场”“单一窗口”对应 `FeeListChannel.portSite`、`FeeListChannel.singleWindow`。四个词条均为 4—7 个汉字逐字子串，不含机关名称。 | `portCategoriesMapping`、`feeListChannelsMapping` |
| 跨法桥接：第 2、6、11 条 ↔ 《海南自由贸易港法》第 13、14 条 | 对外开放口岸对应境外与海南自贸港之间“一线”自由进出（未入禁限清单为 `freeEntryExitUnderSupervision`，列入清单为 `restrictedByList`）；“二线口岸”对应自贸港与关境内其他地区之间“二线”监管（货物进内地原则上按进口规定办理手续、物品按规定监管、运输工具简化进口管理、内地入港按国内流通规定管理）；两类口岸设立或者扩大开放均须报国务院批准。 | `portBoundaryLink`、`portBoundaryLinkModel`、`openPort_firstLine_secondLine_port_bridge` |
| 跨法桥接：第 4、7、12 条 ↔ 《海关法》第 6、28 条 | “二线口岸”预验收由省口岸管理部门会同直属海关、直属海事与边检协同并报请国家口岸管理部门正式验收；口岸查验机构依法行使的开验、复验、提取货样三种查验措施、收货人、发货人到场义务及直属海关关长批准扣留（含隶属海关关长经授权的情形），构成口岸检查、检验、检疫与监督管理的法定权限基础。 | `secondLinePort_acceptancePanel_and_customs_powers_bridge` |
| 跨法桥接：第 1、29 条 ↔ 《立法法》第 84 条第 3 款 | 海南自由贸易港法规须以法律规定为依据并在海南自由贸易港范围内实施，方满足特殊授权要件；仅具全国人大或全国人大常委会授权决定而欠缺法律规定依据的不成立；第29条同时废止《海南经济特区口岸管理条例》。 | `hainan_ftp_port_service_legislation_art84_bridge` |

**模型边界与待法学复核事项**

- **预验收文献差异的布尔化限度**：第7条第1款与第12条第1款对参与组织分别使用“直属口岸查验机构”“省人民政府有关部门和单位”与“直属海关”“直属海事、边检机构协同验收”等表述，模型按原文列明与否设为布尔字段，不推定未列明主体在实践中的参与或议事规则。
- **“按照国家有关规定执行”转致口径**：第10条第1款、第12条第2款、第13条、第14条多处以国家规定收束，模型保留为 `nationalRulesApply` 等结果类，不将国家口岸准入退出管理、验收标准与临时开放条件解释为条例自身规定；不可抗力除外情形未单独分支。
- **“等管理活动”开放列举**：第16条第2款尾词“等”表明清单非封闭，`OffPortActivity` 仅覆盖明列四项，其他管理活动留待配套规定与学理复核。
- **收费公开的合规判定**：第20条还包含加强合规收费管理、提升透明度、降低进出口环节合规成本及依法查处违规收费等目标与职责，模型仅就两渠道公布与动态管理三项义务作合取判定，不判断具体收费项目是否违规。
- **跨法桥接范围**：三项桥接定理仅在现有模型口径内点对点核对所点名的上位法条文，不构成对条例整体合法性或全部上位法约束的穷尽审查，亦不替代法学复核。
