## 高等教育法中学生资助、活动与毕业条件的否定证据

[《中华人民共和国高等教育法》](https://www.beijing.gov.cn/zhengce/zhengcefagui/qtwj/201901/t20190117_780649.html)（2018-12-29 起施行的版本，`cn_04_035`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence`。

成绩已知未合格，学分还没有核实，可以直接判定不符合毕业条件吗？只有肯定条件的证明，无法排除把待核学分直接算作不足的实现。

在主体及适用范围已确认、发证机构类别已知的条件下，补齐各项否定条件，并比较两种受助义务读法和两类发证机构。共同毕业条件都满足时，成绩不合格而学分待核仍应保留待核结果。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRights.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第54条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L14) | 补助和减免 | 已排除经济困难，或请求种类两项均不符合时，本款依据才被排除。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.aid_request_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L19) | 奖学金对象 | 品学、规定专业及到规定地区工作三条路径均排除，才能排除所列对象资格。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.award_group_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L24) | 国家设立事项 | 奖学金、勤工助学基金、贷学金中有一项确定未设立，即可判定三项不齐。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.aid_provision_negated_iff` |
| [第55条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L29) | 取得资助的证据不齐 | 恰有一种资助未核时，两种义务读法恰有一方未决。另一方可能肯定，也可能否定。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.one_unresolved_reading_iff` |
| [第56条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L36) | 课余活动 | 不在课余或确定影响学业任务完成，任一即可排除参加条件。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.participation_negated_iff` |
| [第57条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L41) | 团体活动 | 超出法定范围、不服从领导或不服从管理，均可独立否定活动合规。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.association_activity_negated_iff` |
| [第58条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L46) | 毕业条件 | 品德、修业年限、课程任一不符即否定。依成绩和学分排除毕业则须两项均不符。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.graduation_negated_iff` |
| [第58条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L52) | 课程未完与完成日期不明 | 课程确定未完即排除毕业条件，修业期限、成绩与学分如何取值都不改变这一结论。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.coursework_failure_dominates` |
| [第20条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L57) | 学历教育发证 | 科研机构未经批准，或发证方案未考虑年限、成绩或不符国家规定，均可否定。所在高校不查科研机构批准。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.certificate_plan_negated_iff` |
| [第20条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L63) | 同一方案改换发证主体 | 可由所在高校通过而科研机构被否定，当且仅当共同条件齐全且科研机构未经批准。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.issuer_split_iff` |
| [第22条](../../../CnLaw/Semantics/Administrative/HigherEducation/StudentRightsEvidence.lean#L75) | 学位申请 | 两种学习途径均排除、标准未达或所向单位无相应资格，即可否定本款申请依据。 | `CnLaw.Semantics.Administrative.HigherEducation.StudentRightsEvidence.degree_request_negated_iff` |

第55条第3款沿用逐项取得与兼获两种读法，不选择解释。实际批准、奖学金评选、校内程序及学位授予另核。第58条的修业年限依个案确定。
