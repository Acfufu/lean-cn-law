## 湿地修复方案审批与后期管理的证据边界

[《中华人民共和国湿地保护法》](https://www.forestry.gov.cn/c/www/gkbmgz/300024.jhtml)（2022-06-01 起施行的版本，`cn_07_020`）

模块与命名空间均为 `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence`。

已确认修复方案获批，某一部门的征求意见时间却查不到。什么时候应保留待核，什么时候其他已知事实足以排除手续齐备？

核对重要湿地分级与方案编制、红树林修复、批准前征求意见及完成后的各项要求。仅证明何时满足程序，无法区分尚未查明先后顺序和已经查明征求过晚。 以下定理直接调用[原模型](../../../CnLaw/Semantics/Ecology/WetlandRestoration/Plan.lean)。

| 法条与证明 | 情形 | 判断依据 | 定理 |
| --- | --- | --- | --- |
| [第14条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L14) | 分级 | 两级重要湿地身份都排除，才排除重要属性。任一级确认，就排除一般属性。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.grade_exclusions` |
| [第34条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L22) | 列入重要名录与国家级优先 | 前一义务随红树林身份而定。后一义务还可因不符合国家重要湿地标准而排除。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.listing_and_national_exclusion` |
| [第40条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L27) | 两类红树林修复 | 排除红树林身份可排除本条两项要求。其余情形中，四类区位均排除才否定优先修复，严重退化已否才排除抢救性修复。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.restoration_exclusions` |
| [第40条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L34) | 优先修复与抢救性修复异值 | 海洋灾害高风险区红树林，严重退化待核，不论其他区位如何，优先修复已触发，抢救性修复待核。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.priority_with_rescue_pending` |
| [第42条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L40) | 编制义务与遗漏 | 任一级确认触发编制义务，两级均排除才否定义务。方案已编制可以独立排除遗漏。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.plan_outcomes` |
| [第42条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L49) | 先后顺序 | 明确未征求，或两个序位都已知且征求不早于批准，才判本项不符。缺少序位本身不足以否定。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.consultation_negated_iff` |
| [第42条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L55) | 完整报批手续 | 报送或批准主体不符、其他有关部门的要求不满足、或任一明列领域漏征或迟征，任一即可排除手续齐备。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.review_negated_iff` |
| [第43条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L64) | 按批准方案实施 | 方案未获批准或实施不符，均排除按批准方案修复。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.implementation_negated_iff` |
| [第43条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L69) | 完成后的三项判断 | 未完成则三项组合均否。其余情况下，验收主体、合格、公开，管理和监测，以及评估需要分别决定各项能否被排除。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.aftercare_exclusions` |
| [第43条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L78) | 管理监测齐备 | 管理监测组合成立须已完成修复、加强管理且有动态监测，不要求先确定评估需要。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.oversight_iff` |
| [第43条](../../../CnLaw/Semantics/Ecology/WetlandRestoration/PlanEvidence.lean#L83) | 三项结果可分别取值 | 已完成且管理监测齐备但未公开时，验收公开为否、管理监测为是，评估义务仍随需要而定。 | `CnLaw.Semantics.Ecology.WetlandRestoration.PlanEvidence.oversight_without_publication` |

限已核定为湿地的同一对象。审批核查针对已有批准记录的项目，两个序位相同表示确证同时发生。手续欠缺不直接推定批准无效。修复完成后，验收公开、管理监测和后期评估需要分别取证。
