## 审计资料重复索取与责令改正的证据边界

[《中华人民共和国审计法》](https://www.audit.gov.cn/n10018889/n10137162/n10137201/c10191187/content.html)（2022-01-01 起施行的版本，`cn_05_021`）

模块与命名空间均为 `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence`。

审计机关已从政务系统取得资料，但尚不清楚是否够用。单位拒绝再交，这一项足以支持责令改正吗？

把资料范围、重复要求的禁止条件和四类改正事由连起来核对。若资料够用与否待核，仅凭拒绝重复提供不能直接排除改正事由。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Economic/Audit/MaterialRequests.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第34条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L14) | 资料种类 | 排除财会资料后，还须排除业务管理属性或收支联系。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.scope_excluded` |
| [第35条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L20) | 重复提供限制 | 渠道、充分性、重复性有一项被排除，才排除这项禁止。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.bar_excluded` |
| [第34条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L25) | 资料要求 | 超出列明范围或三项禁止条件齐备，分别足以排除要求依据。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.request_excluded` |
| [第34条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L33) | 核实情况 | 明确无需核实或未进行综合分析，才排除本款配合条件。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.cooperation_excluded` |
| [第36条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L37) | 信息系统检查 | 没有进行审计，或安全、可靠、经济三项均排除。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.inspection_excluded` |
| [第47条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L42) | 排除责令改正 | 须同时排除拒绝或拖延分支和其他三类独立事由。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.correction_excluded` |
| [第47条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L51) | 拒绝再交财务资料 | 只有拒绝事实时，充分性从待核变为已证，结论才由待核转为排除。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.refusal_tracks_sufficiency` |
| [第47条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L56) | 另有阻碍线索 | 重复要求已被禁止且资料真实完整时，改正事由只取决于是否另有阻碍。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.bar_preserves_obstruction` |
| [第35条](../../../CnLaw/Semantics/Economic/Audit/MaterialRequestsEvidence.lean#L63) | 重复要求与核实 | 渠道和重复性已证时，资料是否够用决定禁止重复要求，不改变已触发的配合义务。 | `CnLaw.Semantics.Economic.Audit.MaterialRequestsEvidence.separate_verification` |

只核模型列出的资料要求与信息系统检查。拒绝分支限合法要求，违法阻碍及资料不实、不完整须另证。模型中的待核表示证据未齐，不影响依法核实情况的配合义务。
