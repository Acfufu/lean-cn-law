## 《民法典》第一百五十八、一百六十条：附条件与附期限民事法律行为的生效、失效

[《中华人民共和国民法典》](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml)（2020-05-28 通过，2021-01-01 施行，`cn_03_001`）第一百五十八条、第一百六十条：附条件、附期限民事法律行为的类型与生效/失效时点。第159条附条件不正当促成/阻止拟制另见既有 `ConditionsFabricated`，本专题不重复。

模块 `CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms` · 命名空间 `CnLaw.Semantics.CivilCommercial.ConditionsAndTerms`。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第一百五十八条 | 依其性质可以附条件的：附生效条件自条件成就时生效，条件未成就不生效；附解除条件自条件成就时失效，条件未成时仍有效。 | `condition_kinds_exact`, `art158_conditional_effect_iff`, `art158_conditional_effect_exact`, `art158_conditional_effect_negated_iff`, `art158_conditional_edges` |
| 第一百六十条 | 依其性质可以附期限的：附生效期限自期限届至时生效，未届至时不生效；附终止期限自期限届满时失效，未届满时仍有效。 | `term_kinds_exact`, `art160_term_effect_iff`, `art160_term_effect_exact`, `art160_term_effect_negated_iff`, `art160_term_edges` |

**未纳入本模块。** “根据其性质不得附条件/期限”的具体认定、条件成就与期限届至/届满的时点判断、条件与期限的区别、第159条不正当促成/阻止条件成就的拟制、行为其他效力要件（行为能力、意思表示、批准等）及个案裁量。

**适用说明。** 本模块把生效条件/解除条件与生效期限/终止期限分别枚举并映射，按“条件成就/期限届至或届满”刻画效力状态；条件成就或期限届至/届满待查时输出保持未定，不折为否定。性质不允许附加与确定失效须区分：性质不允许附加时输出否定只表示不能依第158、160条按该条件/期限产生相应效力，不等于基础民事法律行为确定无效或确定失效；只有解除条件成就、终止期限届满且性质允许时，才输出确定失效。不将附解除条件与合同解除权混同，也不把附期限等同于条件；以上不作为立法缺陷定性。

**验证。** `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean --check-downstream`（全量 8/8 变异拦截，0 存活）；公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/civil_code_general.md`；全国覆盖登记见 [`data/semantic_coverage/civil-conditions-and-terms.json`](../../../data/semantic_coverage/civil-conditions-and-terms.json)。
