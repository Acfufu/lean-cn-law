## 关税原产地认定、暂定税率与退税时限的证据边界

[《中华人民共和国关税法》](https://www.mof.gov.cn/jrttts/202404/t20240429_3933790.htm)（2024-12-01 起施行的版本，`cn_05_066`）

模块与命名空间均为 `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence`。

没有查到原产地资料，和已经认定原产地不明，对普通税率有何区别？查实日缺失，但通知已超过三十日，能否判断海关按期办结这两项工作？

分开检验原产地候选、税率资格与税率数值。区分暂定税率未核、确认不存在和确有数值。退税申请、查实并通知、办理手续各自保留独立起点。

| 条文 | 场景 | 核验边界 | Lean 定理 |
| --- | --- | --- | --- |
| [第11条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L14) | 否定候选地 | 特别规则优先。无另规且非完全获得时，还须排除多地生产，或已确认多地生产并排除最后实质改变地。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.origin_failure` |
| [第12条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L23) | 最惠国资格 | 三个来源均被否，才排除最惠国资格。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.mfn_excluded` |
| [第12条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L28) | 协定与特惠 | 各自只需排除适用范围或规定条件之一，不能从一种资格直接推出另一种。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.agreement_failures` |
| [第12条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L33) | 普通税率资格 | 已经认定原产地不明，或已知原产地且在前三款地域以外，才确认本项。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.ordinary_available` |
| [第12条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L38) | 排除普通税率 | 只有原产地已知且不在前三款地域以外，才能排除普通税率。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.ordinary_excluded` |
| [第13条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L42) | 暂定税率记录未核 | 未核时普通税率可确定，协定、最惠国、特惠和出口税率均待核。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.interim_unknown` |
| [第13条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L52) | 协定税率严格降低 | 低于协定税率的比较对象在有暂定税率时为暂定税率，确认无暂定时才为最惠国税率。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.treaty_reduction` |
| [第13条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L59) | 暂定税率更高 | 暂定税率严格高于基础数值时，最惠国和出口路径替代原值，特惠与协定路径保留原值。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.higher_interim` |
| [第51条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L66) | 申请未满足 | 非书面或自缴款起超过三年，均排除本项申请条件。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.filing_failure` |
| [第51条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L72) | 查实或通知逾期 | 从受理起任一行为确认超过三十日即不满足，即使另一个日期待核。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.agency_failure` |
| [第51条](../../../CnLaw/Semantics/Economic/CustomsDuty/CollectionEvidence.lean#L81) | 办理手续超期 | 仅自收到通知起的办理用时超过三个月，才排除办理时限条件。 | `CnLaw.Semantics.Economic.CustomsDuty.CollectionEvidence.handling_failure` |

限模型列明的原产地事实与税率类型。税率比较使用共同正分母，零税率是有效数值。退税假定主体及多缴事实已确认，以依法计入的年月日为输入，不推断实际应退金额。
