---

## 公证效力的原文核对

[《中华人民共和国公证法》](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml) · cn_04_047 · 2017-09-01 修正 · [2018-01-01 起施行](https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=63074)

模块 `CnLaw.Semantics.Administrative.Notarization.EffectsProjection` · 命名空间 `CnLaw.Semantics.Administrative.Notarization.EffectsProjection`

| 条文 | 解码后的核对事项及边界 | 定理 |
| --- | --- | --- |
| [36](../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L53) | 民事法律行为、有法律意义的事实和文书经公证时，反证须足以推翻该公证才排除法定采信要求。反证是否充分待查时保留未定。 | `rebuttal_alignment` |
| [37.1](../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L100) | 债权人向有管辖权的法院依法申请执行。公证、给付内容、明载自愿接受强制执行的承诺须兼具。不履行与履行不适当任一成立即可。 | `application_alignment` |
| [37.2](../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L158) | 前款文书进入相应审查且法院确认确有错误时，应裁定不予执行。另核同一范围内实际作出的裁定及裁定书向债权人、债务人和公证机构的送达。 | `court_alignment` |
| [37.1–2](../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L170) | 公证、给付内容和履行不适当均成立时，申请条件随明载承诺的三态变化。在审查范围内，裁定义务随错误认定变化。即使双方均已送达，仍须核对实际裁定及机构送达。 | `execution_boundaries` |
| [38](../../../CnLaw/Semantics/Administrative/Notarization/EffectsProjection.lean#L212) | 仅在适用的法律或行政法规规定未经公证不具有法律效力时，核对是否欠缺公证。此项不成立不能推出事项有效。 | `referral_alignment` |

解码器逐项查找原文词组，按模型顺序组合。第37条第二款前两项核对裁定义务，后四项核对送达是否完成。四项对照定理对任意三态输入比较行为字段解码后的计算和[既有模型](notarization-effects-review.md)。固定全文按修正日定位，旧模型按施行日标记。测试另核实际记录的位置、主体、条件、例外、时点及引文。字段不匹配时停止比较，事实未定仍可参与计算。

第37条第一款未核具体管辖、材料或受理。依[最高人民法院关于公证债权文书执行若干问题的规定](https://www.court.gov.cn/zixun/xiangqing/121151.html)第3条、第5条第4项，缺少执行证书所致的不予受理或驳回申请不能代替第二款的不予执行裁定。送达未核全也不能单独证明违法。
