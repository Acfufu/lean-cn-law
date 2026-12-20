## 《刑法》第十八、十九条：刑事责任能力与特定主体从宽

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第十八条、第十九条：精神病人无刑事责任能力及看管医疗/强制医疗、间歇性精神病人精神正常时的责任、尚未完全丧失辨认控制能力时的责任与从宽、醉酒人的责任，以及又聋又哑的人或者盲人犯罪的可以从宽。

模块 `CnLaw.Semantics.Criminal.GeneralProvisions.CapacityLeniency` · 命名空间 `CnLaw.Semantics.CriminalCapacityLeniency`。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第十八条第一款 | 精神病人行为时不能辨认或者不能控制自己行为，且经法定程序鉴定确认的，不负刑事责任；精神病人身份、不能辨认或不能控制、法定程序确认三项缺一不成立。 | `art18_no_liability_iff`, `art18_no_liability_exact`, `art18_no_liability_undetermined_edges` |
| 第十八条第一款后段 | 不负刑事责任时，应当责令家属或者监护人严加看管和医疗；必要的时候，由政府强制医疗。 | `art18_measures_iff`, `art18_measures_exact` |
| 第十八条第二款 | 间歇性的精神病人在精神正常的时候犯罪，应当负刑事责任；两项须同时成立。 | `art18_intermittent_iff`, `art18_intermittent_edges` |
| 第十八条第三款 | 尚未完全丧失辨认或者控制自己行为能力的精神病人犯罪，应当负刑事责任，可以从轻或者减轻处罚；从宽为许可而非必须。 | `art18_diminished_iff` |
| 第十八条第四款 | 醉酒的人犯罪，应当负刑事责任；醉酒事实成立不因醉酒免除或减轻该款责任。 | `art18_intoxicated_iff`, `art18_intoxicated_edges` |
| 第十九条 | 又聋又哑的人或者盲人犯罪，可以从轻、减轻或者免除处罚；三项均为裁量许可。又聋又哑按同时聋且哑处理，与盲人任一成立即属于该主体范围。 | `art19_eligible_iff`, `art19_eligible_exact`, `art19_leniency_iff`, `art19_leniency_exact`, `art19_blind_undetermined_edges`, `art19_edges` |

**未纳入本模块。** 精神病的医学诊断、行为时辨认控制能力的鉴定、法定程序确认的具体程序、“尚未完全丧失”的程度分级、间歇性状态与精神正常时点、醉酒程度及病理性醉酒与精神病态的关系、强制医疗决定程序、又聋又哑/盲目的具体认定与视力残疾分级，以及个案从宽幅度，均由外部规范、鉴定与事实核定。

**适用说明。** 模型区分“应当负刑事责任”与“可以从轻、减轻或者免除处罚”的裁量许可，不把“可以”写成“应当”；第十八条第一款“不能辨认”与“不能控制”按并列选择关系处理；第十九条“又聋又哑”按并列要件处理，仅聋或仅哑是否属于本条留待外部核对。以上不作为立法缺陷定性。

**验证。** `lake build CnLaw.Semantics.Criminal.GeneralProvisions.CapacityLeniency`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/CapacityLeniency.lean --check-downstream`（全量 14/14 变异拦截，0 存活）；公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/criminal_law_general.md`；全国覆盖登记见 [`data/semantic_coverage/criminal-capacity-leniency.json`](../../../data/semantic_coverage/criminal-capacity-leniency.json)。
