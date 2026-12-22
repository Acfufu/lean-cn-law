## 医师执业范围、考核委托与暂停执业的证据边界

[《中华人民共和国医师法》](https://wjw.beijing.gov.cn/zwgk_20040/zcwj2022/flfg/202304/t20230407_2992842.html)（2022-03-01 起施行的版本，`cn_04_076`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence`。

专业培训未完成时，是否可以直接否定特别资质通道？考核未通过、暂停月数合规，是否足以确认命令已经落实了培训要求？

从培训、文书和执业保障逐项核对否定依据。定期考核分别检查权限、受托身份与报备，再区分责令义务、三至六个月整月方案和期满复考结果。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第14条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L15) | 一般通道要件 | 确认医师身份后，培训或考核合格任一为否即排除一般要件。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.ordinary_expansion_evidence` |
| [第14条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L22) | 特别资质保留 | 须明确不适用特别资质规定，才会把普通要件的否定传给直接适用判断。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.direct_route_negated_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L27) | 病历销毁 | 在适用范围内，须排除隐匿、伪造、篡改，并排除销毁事实或擅自性质。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.records_negated_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L35) | 医学证明 | 确认出具后，虚假、范围无关和类别不符须全被排除。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.certificate_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L41) | 住院医师培训 | 制度、带教激励、待遇、过程管理或结业考核任一明确缺失，整体要求即不满足。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.residency_safeguards_negated_iff` |
| [第40条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L48) | 继续医学教育 | 机构身份确定后，人力调配、依规或依计划保障任一被否定即可排除整体履行。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.education_guarantee_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L54) | 考核权限与受托身份 | 否定考核权限须排除直接和受托两条路径，身份矛盾时受托项也待核。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.assessor_routes_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L61) | 报备范围 | 符合受托类别、委托明确且未同时确认为直接主管部门时才核报备。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.delegated_route_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L66) | 结果报备 | 已确认受托路径后，未报或接收方不符均可否定报备履行。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.filing_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L76) | 简化程序 | 医师身份确定后，执业经历不够长或存在不良行为记录均排除本项许可。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.simplified_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L81) | 责令义务 | 主体及适用情形已核时，是否须责令只随考核不合格事实变化。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.corrective_duty_exact` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L86) | 整月方案与培训 | 已触发责令义务时，缺暂停、少于三个月、超过六个月或缺培训均否定落实。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.corrective_terms_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L105) | 期满与复考 | 合法整月方案在有效对应日到期。期前不评结果，期满后继续执业条件才随复考结果变化。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.retest_after_calendar_months` |
| [第49条](../../../CnLaw/Semantics/Administrative/Physicians/AssessmentTrainingEvidence.lean#L113) | 执业保护 | 确认医师后须排除两类阻碍干扰，并排除相关手段或同时排除尊严和安全侵害。 | `CnLaw.Semantics.Administrative.Physicians.AssessmentTrainingEvidence.interference_negated_iff` |

一般通道的判定不处理特别资质。身份矛盾待核，较长执业经历不另设年数。暂停期沿用核定起点按公历加月，无对应日取月末，期满对应日纳入复考阶段。未考或结果未出须填待核。
