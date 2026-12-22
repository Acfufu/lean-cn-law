# 附条件与附期限：民法典第158、160条的效力边界

[English](../../en/topics/civil-commercial/civil-conditions-and-terms.md) · [Lean 模型](../../../CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean) · [映射分片](../../mapping/civil-commercial/civil-conditions-and-terms.md)

民事法律行为可以附条件或者附期限，但根据其性质不得附条件、期限的除外。附生效条件与附生效期限在条件成就/期限届至时生效，附解除条件与附终止期限在条件成就/期限届满时失效。本专题把《民法典》第158、160条拆成可核对的类型与效力时点。

## 法源与范围

- [《中华人民共和国民法典》](https://www.npc.gov.cn/npc/c30834/202006/75ba6483b8344591abd07917e1d25cc8.shtml)（2020-05-28 通过，2021-01-01 施行，`cn_03_001`）第一百五十八条、第一百六十条。
- 第159条附条件不正当促成/阻止拟制由既有 `ConditionsFabricated` 覆盖，本专题不重复。
- 未纳入：“根据其性质不得附条件/期限”的具体认定、条件成就与期限届至/届满的时点判断、条件与期限的区别、行为其他效力要件及个案裁量。

## 模型核到的边界

- **附条件（第158条）**：依其性质可以附条件的，附生效条件自条件成就时生效，条件未成就不生效；附解除条件自条件成就时失效，条件未成时仍有效。
- **附期限（第160条）**：依其性质可以附期限的，附生效期限自期限届至时生效，未届至时不生效；附终止期限自期限届满时失效，未届满时仍有效。

## 算例与边界

- 附生效条件且条件成就：生效；条件未成就：不生效。
- 附解除条件且条件成就：失效；条件未成就：仍有效。
- 附生效期限且期限届至：生效；未届至：不生效。
- 附终止期限且期限届满：失效；未届满：仍有效。

## 待法学复核的问题

1. “根据其性质不得附条件、期限”的行为范围，以及条件与期限的区分。
2. 第158条附条件效力与第159条不正当促成/阻止条件成就拟制的衔接。
3. 第160条期限届至、届满时点与期间计算规则的衔接。

## 范围与验证

- 模型证明的是第158、160条所写类型与效力时点在给定事实输入下的逻辑后果；性质判断、条件成就、期限届至/届满及行为其他效力要件由外部核定，不代替个案裁判。条件成就或期限届至/届满待查时保持未定；性质不许附加时输出否定只表示不能依该条件/期限产生本条效力，不等于基础行为确定无效或确定失效。
- `lake build CnLaw.Semantics.CivilCommercial.GeneralProvisions.ConditionsAndTerms`：通过。
- `python scripts/check_semantics_conformance.py --base origin/main`：本模块 0 项架构问题。
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/CivilCommercial/GeneralProvisions/ConditionsAndTerms.lean --check-downstream`：全量 8/8 变异全部被拦截（0 存活）。
- 公开定理的 `#print axioms` 仅使用 `propext`、`Classical.choice`、`Quot.sound`。
- 全部引文逐字核对自 `corpus/civil_code_general.md`；全国覆盖登记见 [`data/semantic_coverage/civil-conditions-and-terms.json`](../../../data/semantic_coverage/civil-conditions-and-terms.json)。
