## 公益事业捐赠法工程建设、竣工通报与受赠公开

[《中华人民共和国公益事业捐赠法》](https://pjzx.mof.gov.cn/zhengceguiding/201212/t20121225_720768.htm)（1999-06-28通过，1999-09-01施行，`cn_06_014`）。模块与命名空间均为 `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure`。

第13条限捐赠财产兴建的公益事业工程项目。约定内容、审批手续、施工组织与质量分项举证。竣工后按观察时点查通报缺项，不另设天数，不推定协议无效或违法迟延。

对同一受赠人，第19条只核两项制度，第20条分别核同年度政府报告内容与必要审计权限、海关对减免关税捐赠物品的依法监管以及县级以上人民政府侨务部门对华侨境内捐赠财产使用与管理的参与监督，第22条另核社会公开范围。各接收人实际取得的信息分别举证，事实待核时保留待定。审计必要性外核，不推断实际执行。

| 法条与证明 | 适用事实与结论 | 定理 |
| --- | --- | --- |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L52) | 签约和资金、建设、管理、使用约定五项同时成立。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.contract_iff` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L59) | 办理审批手续、满足两种施工组织方式之一及工程质量达标须兼备。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.execution_iff` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L66) | 虽已签约，缺少使用约定即有缺项。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.missing_use_terms` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L72) | 双方共同组织施工可满足组织条件，仍须核手续和质量。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.joint_organization` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L78) | 只有捐赠人组织施工，不满足任一路径。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.donor_alone` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L103) | 竣工后向捐赠人通报，建设、资金使用、质量验收缺一即有缺口。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.notice_gap_iff` |
| [第13条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L111) | 缺验收情况时，缺口是否成立取决于是否竣工。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.missing_acceptance` |
| [第19条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L125) | 财务会计制度与受赠财产使用制度必须分别建立健全。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.governance_iff` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L145) | 向政府有关部门报告同年度使用和管理情况才覆盖两项。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.annual_report_iff` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L150) | 报告不全不当然触发审计，完整报告也不排除有必要的审计。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.audit_independence` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L212) | 海关监管范围限定于减免关税的捐赠物品，并须由海关依法实施。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.customs_supervision_iff` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L250) | 县级以上人民政府侨务部门可参与对华侨向境内捐赠财产使用或管理的监督。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.overseas_affairs_supervision_iff` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L264) | 侨务部门参与监督严格以县级以上为界，低于县级排除，层级不明保持未定。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.overseas_affairs_county_boundary` |
| [第22条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L167) | 接受、使用、管理三方面均须向社会公开。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.disclosure_iff` |
| [第22条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L172) | 竣工通报和年度报告齐备，公开使用与管理情况后仍须查是否公开受赠情况。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.separate_audiences` |
| [第22条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L178) | 三项全公开仍可能缺年度使用报告及向捐赠人的资金通报。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.publication_alone` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L516) | 每个应报年度均须报告使用和管理情况，另核三项公开与两类监督。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.supervision_check_iff` |
| [第22条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L527) | 任一年度有确定缺项、公开不全或拒绝任一渠道监督，其他渠道履行不能补足。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.supervision_gap_iff` |
| [第20条](../../../CnLaw/Semantics/Social/PublicWelfareDonation/ProjectDisclosure.lean#L538) | 仅查首年可通过，纳入漏报管理情况的年度即不通过，后一年度齐备也不能补足。 | `CnLaw.Semantics.Social.PublicWelfareDonation.ProjectDisclosure.reporting_window_boundary` |

第20条第1款与第22条合查时，`supervisionCheck` 输入外部核定的首个应报年度和连续追加年度数，首尾均计入，追加零年只查首年。报告按所涉年度核对。模型不判断事后补报的效力。向政府报告、向社会公开后，还须分别核实接受政府监督和社会监督的情况。没有确定缺项但仍有事实待核时，结论待定。年度范围不为社会公开设定期限。审计裁量和第20条第2、3款的监管职权仍单独判断。
