## 公证法中执行、复查与直接起诉的证据边界

[《中华人民共和国公证法》](https://xzfy.moj.gov.cn/c/2021-01-06/487828.shtml)（2018-01-01 起施行的版本，`cn_04_047`）

模块与命名空间均为 `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence`。

法院应当裁定不予执行，能否据此认定已经作出裁定？若仅验证典型肯定结果，把尚未查实的裁定当成不存在也可能通过。

对照公证证明力、执行申请、裁定义务、送达和复查的否定条件。分别刻画撤销并公告与单纯更正，证明通常直接起诉例外仍取决于实际裁定。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReview.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第36条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L14) | 事实认定根据 | 事项不在范围、未经公证或反证足以推翻公证，任一即可排除本条要求。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.reliance_negated_iff` |
| [第37条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L19) | 申请执行 | 公证、给付、承诺任一欠缺，或不履行及履行不适当均排除，即否定本款申请依据。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.enforcement_negated_iff` |
| [第37条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L26) | 不予执行的裁定义务 | 进入相应审查范围和查明确有错误须同时成立。任一被排除即否定本项义务。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.refusal_duty_bounds` |
| [第37条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L33) | 裁定书送达 | 尚未裁定，或债权人、债务人、公证机构任一确定未获送达，排除完整送达。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.service_negated_iff` |
| [第38条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L38) | 未公证时的效力转致 | 欠缺公证且法律或行政法规有相应规定才触发。已经公证或两类依据均排除时不触发。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.form_referral_bounds` |
| [第39条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L45) | 复查请求 | 当事人和利害关系人资格均被排除、未主张有错或未向出证机构提出时，排除这一请求依据。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.review_request_negated_iff` |
| [第39条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L51) | 撤销并公告 | 基本内容违法或失实任一确认即须撤销并公告，两项均被排除才否定这一路径。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.revocation_bounds` |
| [第39条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L58) | 单纯更正 | 基本内容违法或失实已确认，或已排除其他可更正错误，均排除单纯更正。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.correction_only_negated_iff` |
| [第40条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L64) | 通常直接起诉路径 | 主体和实体争议均须满足。具有强制执行效力且未裁定不予执行时，通常路径被阻断。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.direct_suit_bounds` |
| [第39条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L75) | 两种处理均待核 | 两种结果均待核，恰在基本内容至少一项待核、无一确认有错，且其他错误尚未排除时。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.both_remedies_pending_iff` |
| [第40条](../../../CnLaw/Semantics/Administrative/Notarization/EffectsAndReviewEvidence.lean#L81) | 裁定义务与实际裁定 | 同一当事人主张出证有错并争议实体权利，确有错误可触发裁定义务，通常起诉例外仍只看裁定是否已作出。 | `CnLaw.Semantics.Administrative.Notarization.EffectsAndReviewEvidence.duty_does_not_supply_ruling` |

第40条沿用[最高法涉公证民事案件规定第2、3条](https://www.court.gov.cn/fabu/xiangqing/282651.html)的通常路径。特别执行救济、局部瑕疵、管辖与受理另核。第38条转致未触发不推定一般有效。
