## 科研诚信记录、科技伦理审查与违规处理

[《中华人民共和国科学技术进步法》](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/flfg/202201/t20220118_179043.html)（2021-12-24 修订，2022-01-01 施行，`cn_04_019`）。模块 `CnLaw.Semantics.Administrative.SciTechProgress.IntegrityEthics`，命名空间 `CnLaw.Semantics.SciTechProgress.IntegrityEthics`。科技部公布文本所引各款与固定镜像 `lexifina/china-law@8cfb75cf/法律/科学技术进步法` 一致。

| 条款 | 事实与法律效果 | 证明 |
| --- | --- | --- |
| 69.1 | 审批科技人员申请的研发项目，未把诚信记录作为重要依据，才在这一审批场景判为未落实。审批结果另核。 | `integrity_record_approval` |
| 103.2 | 研究开发机构、高校、企业事业单位及另有依据纳入的单位，分查机制和个案。机制按建设事实判断，已审个案也不能推定已有机制。确认应审后才按实际审查情况判断个案，否则个案未定。单位范围未确认时两项均未定。 | `ethics_review_omission`、`ethics_mechanism_alone`、`ethics_mechanism_status`、`ethics_case_review_status` |
| 104.3 | 任何组织或个人发布或传播虚假科研成果，任一行为即可。已传播但成果真伪待核，结论未定。 | `false_result_paths`、`circulation_truth_pending` |
| 105.2 | 财政性资金资助的科技计划项目承担者须按规定及时提交报告。承担关系或资助未确认，履行评价未定。提交报告不证明验收通过。 | `funded_report_compliance`、`funded_report_scope` |
| 107.1 | 对研发和应用活动，危害国家安全、损害社会公共利益、危害人体健康任一成立，两种读法均命中。三者均排除时，诚信与伦理仅违反一项会使两种读法给出相反结论。 | `ethics_common_harms`、`integrity_ethics_split`、`integrity_only_disagreement` |
| 107.2 | 从事科技活动的组织或个人严重违反管理规范，才触发有关部门依本款记入科研诚信严重失信行为数据库。否认违反却确认严重违反时未定。 | `serious_database_iff` |
| 112.1 | 两种读法下，所在单位或主管部门责令改正的条件分别与第107条第1款对应禁令的判断一致，不受资金或所得影响。主管部门终止或撤销还须获得用于科技进步的财政性资金或有违法所得。活动范围未确认时两项均未定。 | `ethics_order_funds`、`ethics_orders_scope`、`ethics_order_divergence`、`ethics_joint_correction`、`ethics_either_correction` |
| 112.2 | 成果虚假且发布或传播任一成立，即触发罚款条件。没收另看违法所得，吊销许可证件另看情节严重。未发布也未传播时只排除此路径。 | `circulation_measures`、`circulation_no_act`、`false_result_fine_status`、`false_result_confiscation_status`、`false_result_revocation_status` |
| 113.1 | 从事科技活动时，违反管理规范即触发主管部门责令限期改正，未违反则不触发，是否违反待核则未定。严重性待核时，第107条第2款入库仍未定。主体不符或未核时两项均未定。 | `correction_before_seriousness`、`management_scope_pending`、`management_correction_status` |

**待法学复核**　第107条第1款与第112条第1款的“违背科研诚信和科技伦理”，是要求同时违反，还是把两项独立事由并列？假设仅违反科研诚信，其他危害均已排除。只有并列读法触发责令改正。若两项财产条件均不具备，两种读法都不触发终止或撤销。两种假设均未获确认，不能据此认定立法缺陷。

[《科技伦理审查办法（试行）》第2、4条](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/gfxwj/gfxwj2023/202310/t20231008_188309.html)可供核实活动范围和单位责任。[《科研失信行为调查处理规则》第36条](https://www.most.gov.cn/xxgk/xinxifenlei/fdzdgknr/fgzc/gfxwj/gfxwj2022/202209/t20220907_182313.html)规定作出入库处理决定后的报送事项。上述条款不足以确定这里的“和”如何解释。模型未计算这些配套程序。

按同一事件核实事实，证据冲突未查清时保留未定。只核表列分句，罚款数额、执行和责任竞合另核。第60条兼职已有专题。本法未见离岗创业的直接授权。
