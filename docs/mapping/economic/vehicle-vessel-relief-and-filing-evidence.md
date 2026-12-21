## 车船税减免事由、纳税地点与车辆证明核查的否定条件

[《中华人民共和国车船税法》](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/ccs/202110/t460471.html)（2019-04-23 起施行的版本，`cn_05_044`）

模块与命名空间均为 `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence`。

车辆登记申请已确认，纳税证明未提交，免税证明是否提交仍待查，公安交管部门确定尚未核查。提交义务、证明提交、提交后经核查三项各能判到哪一步？

该情形下三项依次为成立、待查、不成立。分别证明每项何时可以排除，并追溯减免授权事由及纳税地点的各个备选条件，防止一项待查掩盖另一项已经查实的事实。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFiling.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第4条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L14) | 国家层面减免事由 | 节能和新能源均已排除，且因灾困难、其他特殊原因确需减免两组各至少有一项要件被排除。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.national_ground_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L20) | 省级定期减免对象 | 须排除公共交通，并排除农村居民拥有、主要在农村使用、属于列举车型三个要求中的至少一项。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provincial_class_negated_iff` |
| [第5条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L26) | 非列举车型 | 排除摩托车、三轮汽车和低速载货汽车后，无论农村居民身份及使用地如何，只剩公共交通一项决定结果。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.unlisted_tracks_public_transport` |
| [第7条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L30) | 确认纳税地点 | 依法无须登记看所有人或管理人所在地，通常看登记地或扣缴义务人所在地。登记义务待查时须两种路径均匹配。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.location_established_iff` |
| [第7条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L40) | 排除纳税地点 | 已知登记义务时排除相应路径的两处地点即可。义务待查时必须排除全部四处。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.location_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L50) | 提交义务 | 只有车辆登记、定期检验两种申请都被排除，才排除提交义务。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.duty_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L55) | 提交证明成立 | 有一种申请且已提交纳税或免税证明之一，核查结果不影响该项。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provided_established_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L60) | 排除本次申请已提交证明 | 两种申请均无，或纳税、免税证明均未提交。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.provided_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L65) | 排除已提交且经核查 | 除前述两种排除情形外，确认未核查也可单独排除末项。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.checked_negated_iff` |
| [第10条](../../../CnLaw/Semantics/Economic/VehicleVesselTax/ReliefAndFilingEvidence.lean#L70) | 仅剩免税证明待核 | 登记申请已知、未交纳税证明且尚未核查时，提交状态随免税证明变化，首尾两项固定。 | `CnLaw.Semantics.Economic.VehicleVesselTax.ReliefAndFilingEvidence.exemption_changes_submission_only` |

第4、5条只指授权范围，因灾纳税困难须有因果关系，具体减免另核国务院办法、地方决定及期间。第7条对同一候选地比较两种路径，依法无须登记须独立查明。第10条第二款限车辆所有人或管理人的申请，核实向公安交管部门提交的法定证明和核查事实。后两项均以本次申请为前提，不据此认定违规、核查时间顺序或最终办理结果。
