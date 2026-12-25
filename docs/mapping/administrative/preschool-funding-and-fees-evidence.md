## 学前教育普惠身份、收费监管与经费缺口的证据边界

[《中华人民共和国学前教育法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2025/art_f87d2d6e02044a51a8298ef377cbe81b.html)（2025-06-01 起施行的版本，`cn_04_080`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence`。

非营利性民办园已申请普惠认定，能否据此直接套用普惠性民办园的指导价规定？公办园经费已有一项标准落实，民办补助标准的执行记录尚缺，能否据此责令改正或处分个人？

区分申请路径、普惠服务义务与指导价依据。再从经费标准的制定和落实追到限期改正与处分，单独核对收费标准权限、成本调查和民办园年度报告。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第23条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L18) | 普惠服务范围 | 公办和普惠性民办两种身份均被排除才否定义务触发，两种都肯定按冲突待核。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.service_excluded_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L24) | 申请人或申请去向不符 | 否定非营利性民办身份或否定向县级政府教育行政部门申请，均可排除该申请路径。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.application_excluded_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L28) | 指导价依据 | 本款指导价依据被否定恰好对应普惠性民办园身份被排除。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.guidance_excluded_iff` |
| [第24条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L34) | 服务义务与指导价分离 | 同一园已触发普惠服务但排除本款指导价，恰好是公办身份已证实且普惠性民办身份被排除。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.public_service_without_private_guidance` |
| [第63条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L40) | 经费标准组合缺口 | 两条公办路径各缺一项，或民办补助的制定、落实任一不符，即足以否定合并履行。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.funding_failed_iff` |
| [第68条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L47) | 收费标准园别 | 第一款园别条件被排除恰好对应已核实为营利性民办园，园别待核不能作否定。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.price_scope_excluded_iff` |
| [第68条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L53) | 收费标准制定权限 | 在所列主体中，设区的市级政府明确未获收费授权时才否定其权限。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.price_authority_excluded_iff` |
| [第68条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L59) | 成本调查条件 | 已核园别下，非营利性民办或公办，或市场调节价、必要性之一被排除，均可否定所查调查事由。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.investigation_ground_excluded_iff` |
| [第68条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L64) | 调查机关与事由 | 只有职责已核实且事由被排除时才否定特定机关据此调查的依据。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.investigator_excluded_iff` |
| [第70条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L73) | 民办园年度义务 | 民办园年度审计或提交经审计报告任一明确欠缺，才否定年度合并履行。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.annual_failed_iff` |
| [第70条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L229) | 共同义务 | 财务和会计制度、经费管理、使用、效益及财务公开均已核实履行。资产管理制度与接受社会监督至少一项待核且均未否定时，合并结果才待核。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.common_finance_pending` |
| [第70条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L243) | 民办身份已确认 | 同一民办园同一年度的依法审计与法定报送两项合并后，与营利及非营利两种判断均一致。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.private_annual_consensus` |
| [第70条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L253) | 旧年度判断的边界 | 公办园不适用民办程序，园别不明则适用性待核。旧接口对两者都保留待核。已分型民办园有一项未履行即否定，两项均履行才肯定，其余待核。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.annual_pending_iff` |
| [第71条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L262) | 两项制度 | 县级及以上人民政府或其有关部门身份已核实时，预算管理和审计监督两项制度的合并结果与既有分级核验一致。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.controls_at_eligible_level` |
| [第71条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L271) | 与第70条对照 | 对同时负有两项制度建设义务和加强公办园审计义务的部门，制度已落实时，合并结果仍取决于加强审计的证据。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.public_audit_after_controls` |
| [第71条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L281) | 禁止行为 | 对同一单位或个人，侵占、挪用经费及向幼儿园非法收取、摊派费用四项均未证实且至少一项待核时，是否存在所禁行为才待核。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.fund_bans_pending_iff` |
| [第75条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L80) | 排除责令改正事由 | 职责归属已核定且标准组合履行成立，才否定第四项所查限期改正依据。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.correction_excluded_iff` |
| [第75条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L85) | 排除个人处分依据 | 职责已核定时，标准组合已履行、情节不严重或个人责任身份不符任一项即可排除本项处分依据。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.discipline_excluded_iff` |
| [第75条](../../../CnLaw/Semantics/Administrative/Preschool/FundingAndFeesEvidence.lean#L90) | 补助落实待核 | 公办生均公用经费标准完整，民办补助已制定但落实待核时，责改待核。若已排除严重情节，个人处分依据仍可否定。 | `CnLaw.Semantics.Administrative.Preschool.FundingAndFeesEvidence.subsidy_pending_without_seriousness` |

只查第63条第二款首句与第75条第一款第四项对应的标准缺口。未查明园别、身份冲突或职责未核时，依原模型保留待核结果。结论不判断具体收费金额、拨付数额或最终处分决定。

### 第70、71条的财务公开与审计证据

本法于2024年11月8日通过，依第85条自2025年6月1日起施行。仅有第69条向家长公示收费的证据，不能认定已按第70条实行财务公开。公办园和民办园均须按有关规定实行财务公开并接受社会监督。县级以上人民政府教育等有关部门负有加强对公办园审计的义务。

民办园每年须依法审计，并向县级人民政府教育行政部门提交经审计的财务会计报告。只有市级收件凭据时，县级报送仍待核。若已确认未向法定县级部门提交，即使审计待核，也可否定两项均已履行。适用年度、具体期限和证据的法律评价另核。原文对照本身不能证明实际履行或认定责任。

第71条第二款中，本模型将“非法”同时用于向幼儿园收取费用和摊派费用。若已确认摊派，但是否非法尚待核实，其余三项均已排除，整体仍待核。这一读法有待法学复核。摊派费用本身也不能证明已经收款。
