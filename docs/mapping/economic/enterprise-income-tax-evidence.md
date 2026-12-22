## 企业所得税的捐赠结转、亏损延长与申报期限

[《中华人民共和国企业所得税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193018/content.html)（2018-12-29 起施行的版本，`cn_05_040`）

模块与命名空间均为 `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence`。

捐赠资格未查明时，第四年还能否使用三年结转规则？企业在年中终止经营的事实不明，可否直接按普通年度期限判断？

区分捐赠不得扣除、未扣额的结转期和实际可用额度。亏损延长按可用年度逐一核对资格。预缴、汇算清缴分别核实适用周期和对应起算点。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第9条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L14) | 新发生额无空间 | 新捐赠可扣额为零当且仅当没有新支出，或既往支出已覆盖当年上限。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.fresh_zero` |
| [第9条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L19) | 部分扣除 | 新发生额获部分扣除要求先前额低于上限且合计严格超过上限。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.partly_used` |
| [第10条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L25) | 禁止扣除与结转资格 | 第九条资格成立才排除本项禁令。只有合格且在以后三年内才进入结转期。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.donation_gate` |
| [第9条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L31) | 排除以后年度结转 | 资格被否、支出当年或超过三年，各自排除本项结转。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.carry_excluded` |
| [第10条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L37) | 资格未明且期限届满 | 超过三年后结转被排除，但不能仅凭过期就认定捐赠属禁止扣除。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.expiry_without_prohibition` |
| [第18条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L43) | 五年后逐年核实 | 第六至十年内，政策起点后适用的五个候选年份中须排除全部可用资格，才否定延长。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.extension_excluded` |
| [第18条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L62) | 只有一个可用年份 | 2013 年亏损在第六至十年使用时，2018 年是唯一可检验的政策年份。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.single_year` |
| [第54条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L68) | 月度预缴超期 | 只有月度实测日数超过十五才明确超期，季度数据不能补缺。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.monthly_failure` |
| [第54条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L72) | 季度预缴超期 | 按季预缴只使用季度终了后的日数，超出十五日才否定按期。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.quarter_failure` |
| [第54条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L76) | 普通年度超期 | 一般期限以年度终了后五个月为上限。未给月份不能判迟。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.annual_failure` |
| [第55条](../../../CnLaw/Semantics/Economic/EnterpriseIncomeTax/AnnualAssessmentEvidence.lean#L80) | 年中终止与普通汇算 | 按已查明的终止状态选择六十日或五个月，未定状态不自动套用其中任何一个。 | `CnLaw.Semantics.Economic.EnterpriseIncomeTax.AnnualAssessmentEvidence.settlement_failure` |

沿用原模型中年度利润、合格捐赠、以前年度未扣额的口径。亏损延长仅指模型列明的高新技术企业等特别政策，资格和年份外部确认。申报只查期限，不判断税款实际缴清、延期或其他例外。
