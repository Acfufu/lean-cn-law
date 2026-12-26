## 核验契税发生日、登记查验和登记前退税条件

[《中华人民共和国契税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193053/content.html)（2020-08-11 通过，2021-09-01 施行，`cn_05_058`）。模块及命名空间为 `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration`。

| 法条 | 事实、范围与结论 | 定理 |
| --- | --- | --- |
| [第9条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L30) | 合同签订或取得同性质凭证任一路径取当日。两日期冲突时不擅定先后。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.single_basis`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.shared_date`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.conflict_no_priority` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L59) | 申报和缴纳均须在登记手续前完成。任一与登记同时均不满足，缺少时序则待查。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.both_before`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.one_at_entry`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.missing_precision` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L92) | 查验相应完税凭证、减免税凭证或有关信息满足查验要求。拒办另看是否未按规定缴纳。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.checked_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.refusal_iff` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L103) | 查验信息发现少缴时须拒办。已查验减免凭证，合规仍待核时，拒办依据待定。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.information_reveals_shortfall`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.relief_and_unresolved_compliance` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L142) | 登记前合同或同性质凭证不生效、无效、被撤销或解除，有已缴税款即可申请。提出该申请才进入依法办理阶段。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.application_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.processing_iff`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.termination_before_filing` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L160) | 事由发生在登记之后不走本条路径，先后未明待定。没有已缴税款则无本条可退税款。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.registration_boundary`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.no_payment` |

限同一纳税人和同一笔普通土地、房屋权属转移。第9条须先核清适用路径，未核清时两项均留空。`none` 表示不能给出日期结论，日期冲突时暂停判断是取证约定。第10条须核定申报和缴纳实际完成的较晚时刻，使用同一时间标尺。仅知同日、先后未明时留空。第11条原有查验模型只核登记机构，查验结果不能单独证明已按规定缴纳，亦不决定登记的其他条件。

第12条的事由与登记先后、已缴税款、提出申请分别取证。税务机关依法办理与最终退付分开。另见[财政部、税务总局公告2021年第23号](https://fgk.chinatax.gov.cn/zcfgk/c102416/c5202092/content.html)第四、五部分。生效法律文书等特殊发生日、无须再登记的特别期限及裁判后权属回转等退税依据均另核。示例为合成输入。

### 最后一笔到账时间不明，能否判断登记前已足额？

[上海税务公布的契税法全文](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/qs/202008/t454991.html)第10至12条各一款。六个投影分别对应第10条申报缴纳，第11条第一至三句的开证、查验、拒办，第12条申请退税及依法办理两个分句。

假设应缴100分，时刻7申报，时刻8办理登记手续。账齐时，99分在7到账，最后1分在8到账，登记前差1分。若最后1分先后未明，登记前可能已缴99至100分。另一个场景中，若登记前解除合同，实缴仅两笔50分和49分，纳税人可申请退还99分。

| 条文 | 边界 | 定理 |
| --- | --- | --- |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L381) | 每笔时序未明的款项可分别假设早或不早。所有补全都足额才能确认，账齐且全部补全都不足才否定。其余待核。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.payment_extremes`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.payment_open` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L411) | 申报和足额缴纳都及时才通过。一项已经迟延时，另一项待核也不能通过。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.filing_and_payment` |
| [第10条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L540) | 严格早于办理手续才计入。同刻及之后均排除。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.receipt_cutoff` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L434) | 空表合计为零。每笔独立核实的实缴都累加一次，同额也分别计入。退税申请金额沿用此算法。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.credited_rows` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L457) | 办理纳税事宜后税务机关应开证。查验完税凭证、减免税凭证或有关信息分别取证。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.certificate_and_check` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L464) | 查验时账齐但少缴，或其他缴纳条件明确不满足，均须拒办。已足额且其他条件待核，拒办依据待核。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.refusal_by_balance` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L503) | 申请范围恰为齐账的正额实缴合计，须确认登记前及四种事由至少一种。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.claim_exact` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L512) | 零额且缺行时已缴事实待核，齐账为零才排除。已有正额但缺行时仍可判断资格与办理义务，确切金额待核。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.incomplete_receipts`, `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.complete_receipts` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean#L547) | 已缴但时序未明的一笔只增加登记前可能金额，申请退还已缴款时仍计入实缴额。 | `CnLaw.Semantics.Economic.Taxation.DeedTaxRegistration.undated_credit` |

两笔各50分的独立实缴分别在6、7到账，时刻5申报，时刻8办理手续。应缴100分且账齐，申报和缴款均及时。若其他缴纳条件均满足，第11条的拒办依据不成立。另假设同一合同在登记前解除，可申请退还100分。

到账时刻须经核实可作为缴纳时刻。应缴额取已核实的减免后金额。按各场景取证时点统计同一交易的实缴，每笔只计一次。缺行不设金额上限，各笔未知顺序在证据模型内独立补全。模型不授予分期资格，逾期补缴效果另核。申请场景剔除已退部分，依法办理不保证实际退付。

在仓库根目录、依赖已构建时运行以下命令，核对示例与原文映射。

```sh
lake env lean CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_058 --articles 10 11 12 --file CnLaw/Semantics/Economic/Taxation/DeedTaxRegistration.lean
```
