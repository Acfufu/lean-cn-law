## 车辆购置税排量、申报期限与登记先后在缺证时的判断

[《中华人民共和国车辆购置税法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5193038/content.html)（2019-07-01 起施行的版本，`cn_05_054`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence`。

摩托车排量的分母为零，可否直接认定未超过150毫升？购置后申报日期待查，已知第61日才缴税，能否认定超出普通期限？

无效排量本身不能排除超过门槛，已核实的逾期缴税足以排除按期申报缴纳。把排量与期限的肯定条件扩展到全部可选输入，补齐否定条件，分别核实重复征税限制、申报地点及登记前缴税。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFiling.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L14) | 摩托车超过排量门槛 | 境内取得与自用均已确认，且有分母为正、严格超过150毫升的排量。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.motorcycle_established_iff` |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L24) | 排除摩托车主体条件 | 取得或自用已排除，或有效正排量至多150毫升。排量缺证、零分子和零分母都不能单独排除。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.motorcycle_negated_iff` |
| [第1条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L35) | 同一精度的相邻排量 | 任意正分母下，正好150毫升、分子加一、分子无效分别产生排除、确认和待查。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.displacement_three_outcomes` |
| [第3条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L43) | 一次征收 | 本次购置或同车已征事实被排除，才排除本条不再征收的依据。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.repeat_bar_negated_iff` |
| [第11条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L48) | 申报机关候选地 | 确认须登记看登记地，确认无须登记看纳税人所在地。登记要求待查时须同时排除两地。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.filing_office_negated_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L54) | 单项按期 | 须核实经过日数且不超过六十日。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.period_established_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L58) | 单项超期 | 经过日数明确超过六十日才认定超期。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.period_negated_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L62) | 申报和缴纳均按期 | 应分别有证据证明申报和缴纳各自不超过六十日。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.timely_established_iff` |
| [第12条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L67) | 申报或缴纳超期 | 任一行为查实超过六十日即足够，另一项日期缺失不影响。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.timely_negated_iff` |
| [第13条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L72) | 注册登记前缴税 | 缴税与登记确实同时或登记在先才排除，只有同日证据仍待查。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.registration_order_negated_iff` |
| [第13条](../../../CnLaw/Semantics/Economic/Taxation/VehicleAcquisitionFilingEvidence.lean#L77) | 缴税逾期且登记在后 | 第六十日后缴税，即使申报情况不明也超出普通期限，仍可独立满足登记前缴税。 | `CnLaw.Semantics.Economic.Taxation.VehicleAcquisitionFilingEvidence.late_payment_before_registration` |

第1条只核单位或个人在境内取得摩托车并自用，依第2条认定自用。排量以正分数表示，单位毫升。第3条核同一车辆已征记录，减免条件消失另核。第11至13条均先确认相应义务，按购置当日为零核实已经发生的申报、缴税经过日数，不处理未履行、顺延及延期。登记先后独立取证，电子信息核对另核。
