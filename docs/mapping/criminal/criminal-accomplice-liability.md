## 《刑法》第二十七至二十九条：从犯、胁从犯与教唆犯的处罚边界

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第二十七条至第二十九条：从犯的认定与“应当从轻、减轻处罚或者免除处罚”、胁从犯的“应当减轻处罚或者免除处罚”、教唆犯按共同犯罪中的作用处罚、教唆不满十八周岁的人犯罪应当从重，以及被教唆的人没有犯被教唆的罪时可以从轻或者减轻处罚。

模块 `CnLaw.Semantics.Criminal.GeneralProvisions.AccompliceLiability` · 命名空间 `CnLaw.Semantics.CriminalAccompliceLiability` · 与既有 `CnLaw.Semantics.CriminalPrincipalScope`（第二十五、二十六、九十七条）互补，不重复。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第二十七条第一款 | 共同犯罪中起次要或者辅助作用的，是从犯；共同犯罪前提或作用要件任一不成立，即不成立从犯。 | `art27_accessory_iff` |
| 第二十七条第二款 | 从犯成立时，从轻、减轻处罚或者免除处罚三者均在“应当”选择的法定范围内；不是同时适用，由法院在该三项中选择。 | `art27_range_iff`, `art27_range_exact`, `art27_disposition_undetermined_exact`, `art27_range_edges` |
| 第二十七条与第二十八条竞合 | 同时被胁迫参加犯罪并起次要、辅助作用时，第二十七条法定范围包含从轻，第二十八条仅列减轻、免除而不含从轻；两条范围在“从轻”上严格不同。 | `art27_art28_range_comparison` |
| 第二十八条 | 被胁迫参加犯罪的，是胁从犯情形；应当根据犯罪情节在减轻处罚或者免除处罚之间选择，第二十八条未列从轻处罚。 | `art28_coerced_iff`, `art28_disposition_iff`, `art28_disposition_exact`, `art28_disposition_undetermined_exact` |
| 第二十九条第一款 | 教唆他人犯罪的，按照其在共同犯罪中所起的作用处罚；教唆不满十八周岁的人犯罪的，应当从重处罚。被教唆人年满十八周岁不适用从重，十七周岁仍属不满十八周岁。 | `art29_instigator_iff`, `art29_minor_aggravation_iff`, `art29_age_boundary`, `art29_minor_aggravation_undetermined_edges` |
| 第二十九条第二款 | 被教唆的人没有犯被教唆的罪的，对于教唆犯，可以从轻或者减轻处罚；从轻、减轻均为裁量许可，不是必须。 | `art29_no_crime_iff`, `art29_no_crime_exact`, `art29_no_crime_negated_iff` |
| 第二十九条从重与从宽并存 | 教唆不满十八周岁的人犯罪且被教唆人没有犯被教唆的罪时，从重处罚与可以从轻、减轻的许可可以同时成立；法条未规定二者自动抵消。 | `art29_aggravation_and_leniency_coexist` |

**未纳入本模块。** 第二十五条共同犯罪、第二十六条主犯与犯罪集团首要分子的归责范围（既有 `CriminalPrincipalScope` 已单独建模）；刑事责任年龄、被教唆人责任能力、共同犯罪中作用大小的具体认定、教唆犯与主犯/从犯身份的最终归类、被教唆人犯罪未完成形态、具体刑罚幅度与裁量、以及第二十九条从重与从宽情节竞合时的适用顺序，均由外部事实或法学解释核定。

**适用说明。** 本模块只表达第二十七至二十九条的法定条件、选项与竞合差异，不把“可以从轻或者减轻”写成“应当”，也不把第二十八条的“应当减轻处罚或者免除处罚”扩张为包含从轻。教唆犯“按照他在共同犯罪中所起的作用处罚”作为量刑原则保留为外部作用认定，不假定教唆犯固定按主犯或从犯处罚。以上不认定为立法缺陷。

**验证。** `lake build CnLaw.Semantics.Criminal.GeneralProvisions.AccompliceLiability`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/AccompliceLiability.lean --check-downstream`（抽样与全量 19/19 变异均被拦截，0 存活）；公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/criminal_law_general.md`；全国覆盖登记见 [`data/semantic_coverage/criminal-accomplice-liability.json`](../../../data/semantic_coverage/criminal-accomplice-liability.json)。
