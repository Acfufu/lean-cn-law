## 环保税按时申报但迟缴，税务机关能否仅据此提请复核？

模块 `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling`，命名空间 `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling`。

[《中华人民共和国环境保护税法》第16至20条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193032/content.html)（cn_05_049）。第29条规定本法自2018-01-01施行。固定文本含2018年第一次修正及[2025-10-28公布施行的第二次修正](https://liaoning.chinatax.gov.cn/art/2025/10/28/art_5869_7712.html)。

假设第10日排放，第20日季末，未发现申报资料异常。第26日首次申报，若依法选了按次，已超期，可以提请复核。若按季，则仍在期内。改成按季第35日申报、第36日缴款，两项没有全部按期完成，但仅迟缴不满足本条提请条件。

| 条款 | 事实与效果 | 定理 |
| --- | --- | --- |
| [第16条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L113) | 排放当日发生义务。排放在季末之前，两日不同，排放日不明不能用季末代替。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.accrual_and_quarter`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.event_anchor_iff` |
| [第17条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L81) | 申报和缴款均对照排放地税务机关。一个去向未知时，另一个已知错误足以排除两者均对。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.venue_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.venue_evidence` |
| [第18条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L119) | 第1款按月计算、按季申缴。不能按固定期限计算缴纳才可按次。该依据否定或待核，所报按次窗口均不能直接使用，另由 regularity 区分否定与待核。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.distinct_modes`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.unresolved_event` |
| [第18条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L151) | 第2款种类、数量均须报。气水另报浓度，税务机关依实际需要要求的其他资料也须报。适用性未知且未报时，该项待核。其他必报项明确缺失仍可认定资料不齐。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.packet_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.concentration_and_request` |
| [第19条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L181) | 第1款向税务机关申报、缴款分别核期。两条路径为备选。起算日为日序零，末日计入，早于起点的孤立记录留待查明。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.timely_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.late_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.quarterly_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.absence_cutoff` |
| [第19条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L145) | 第2款纳税人对真实性、完整性负责。列举资料报齐仍须依法如实且其余内容完整。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.accuracy_iff` |
| [第20条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L216) | 第2款发现异常或未按期申报即可提请。只迟缴不足。按时申报且异常待核时，权限待核。已确认迟报时，即使异常待核也可提请。与 Fiscal 在两项事实均确定时一致。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.permission_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.no_permission_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.pending_permission_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.event_referral_iff`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.fiscal_agreement`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.late_payment_only` |
| [第20条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L255) | 第2款排放日、季末不能混用。查至末日前仍无申报，不能当作已错过期限。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.competing_anchors`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.evidence_edges` |
| [第20条](../../../CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean#L278) | 第1款比对独立进行。第2款实际提请后，生态环境主管部门收资料起十五日内向税务机关出意见。税务机关须据复核资料调整，意见按期不证明已经调整。 | `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.opinion_and_adjustment`, `CnLaw.Semantics.Economic.Taxation.EnvironmentalTaxFiling.separate_duties` |

八款对应十条抽取记录。第19条第1款抽取事项省略两处“向税务机关”，原文映射均保留，机关另按第17条核验。第20条第2款分提请权限、意见和调整三条记录。许可不推定已经提请。主管机关、有效申报、发现异常与期限顺延须另核。本组不推导处罚、救济或复核后税额。

依赖已构建时在仓库根目录复现。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_049 --articles 16 17 18 19 20 --file CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean
lake env lean CnLaw/Semantics/Economic/Taxation/EnvironmentalTaxFiling.lean
```
