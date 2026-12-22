## 台湾同胞投资保护法中权益处置、出资与汇款的排除条件

[《中华人民共和国台湾同胞投资保护法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_cc91604ef2b44c45a63e8d79d241046f.html)（2020-01-01 起施行的版本，`cn_05_018`）

模块与命名空间均为 `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence`。

转让条件已排除、继承条件已经满足，但权益仅可能落入兜底项时，两种处置途径能否一起判否？汇回台湾所需条件未满足，是否连带排除汇往境外？

分开核对共同的标的范围和各自的依法办理条件。只验证成立情形，仍可能将兜底项待核当成明确排除，或把一个汇款去向的障碍套到另一去向。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/Proceeds.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第5条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L15) | 转让和继承 | 标的四类全部排除时两项均否。否则每项仅在自身法定条件已否时排除。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.disposition_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L22) | 只有兜底认定待核 | 三类明列权益均排除、转让条件不符而继承条件已满足时，另一合法权益的状态只改变继承结论。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.residual_controls_succession` |
| [第5条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L27) | 一条成立而另一条排除 | 转让成立且继承排除，恰要求标的至少落入一类、转让条件已满足、继承条件明确不符。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.transfer_only_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L40) | 出资形式与再投资 | 形式被排除须四类明列形式与等项均否。第二款再投资路径只看投资收益来源是否已否。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.investment_negated_iff` |
| [第6条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L46) | 等项未决 | 等项未决时，明列形式任一成立即排除形式待核，未确认任何一类时保留待核。收益状态不干扰。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.pending_form_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L52) | 两个汇款去向 | 依法取得的投资收益、其他合法收入、清算后资金均排除，或特定去向所需条件已否，才排除相应汇款路径。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.remittance_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L58) | 两条汇款路径同时排除 | 两个去向均否可能源自同一资金范围障碍，也可能仅因两个去向各自条件均不具备。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.remittance_both_excluded_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L65) | 其他合法收入独立成立 | 确认属于其他合法收入后，即使投资收益或清算归属待核，两个去向仍分别依各自的条件判断。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.other_income_settles_funds` |
| [第10条](../../../CnLaw/Semantics/Economic/CrossStraitInvestment/ProceedsEvidence.lean#L70) | 补查收益取得条件 | 已证实投资收益且排除其他资金类别时，依法取得待核不妨碍确认第六条的收益来源。回台条件未被排除时回台待核，境外条件不符则该项否。 | `CnLaw.Semantics.Economic.CrossStraitInvestment.ProceedsEvidence.pending_acquisition_separates_routes` |

限投资者身份已核定的同一标的。各项分类可以重叠，“其他合法权益”和出资形式中的“等”均需单独认定。依法取得、清算归属及各项手续由外部核定，所证结论只涉及相应法条的适用路径。
