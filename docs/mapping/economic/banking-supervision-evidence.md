## 银行监管审批、整改解除与人身财产措施的适用边界

[《中华人民共和国银行业监督管理法》](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=12539)（2007-01-01 起施行的版本，`cn_05_035`）

模块与命名空间均为 `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence`。

尚无验收日期，能否以整改报告日计算解除措施是否超期？出境损失条件不成立时，司法财产限制的申请条件是否也随之排除？

在监管适用范围已核实的前提下，区分设立与变更、审批与备案、书面形式与时限。分别刻画解除、接管及两种限制措施的否定条件，检验风险和逾期两条路径。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第17条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L14) | 排除股东审查路径 | 须先排除设立，再排除变更或确认两个比例均不足。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.review_excluded` |
| [第18条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L24) | 审批备案分流 | 仅已指定的程序缺失才被否定，另一程序履行不能替代。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.procedure_failure` |
| [第22条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L31) | 三档决定时限 | 按事项选六个月、三个月或三十日，只有对应档的实测用时超限才否定按时。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.late_decision` |
| [第22条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L38) | 书面与说明理由 | 非书面即不满足，已知不批准且未说明理由也足以排除。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.form_failure` |
| [第37条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L43) | 风险读法分歧 | 已违规、批准且未逾期时，风险一成一否恰使累积读法否定而择一读法成立。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.risk_split` |
| [第37条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L49) | 逾期未改独立触发 | 已违规、批准且逾期未改时，两种读法均无需继续确认风险。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.overdue_suffices` |
| [第37条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L54) | 解除义务不成立 | 未采取措施、未完成验收或未符合审慎要求均可否定本项解除义务。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.release_excluded` |
| [第37条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L59) | 三日解除超期 | 措施、验收完毕与合规均成立，且自验收完毕超过三日，才能明确否定按期解除。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.late_release` |
| [第38条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L69) | 信用危机路径 | 现实和可能危机均被排除，或严重影响条件被排除，才否定共同介入条件。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.takeover_excluded` |
| [第40条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L74) | 共同门槛 | 期间、责任身份或批准被否才排除申请司法财产限制，出境损失不参与。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.property_excluded` |
| [第40条](../../../CnLaw/Semantics/Economic/BankingSupervision/InterventionEvidence.lean#L79) | 出境损失额外门槛 | 共同条件成立而重大损失被否，恰使出境条件被排除但财产申请条件成立。 | `CnLaw.Semantics.Economic.BankingSupervision.InterventionEvidence.exit_only_failure` |

只判断各项条件，不推导实际接管、出境限制或司法裁定。比例比较、报告与验收事实、审批权限和日期换算均由外部确认。第三十七条并列风险分别保留累积与择一读法。
