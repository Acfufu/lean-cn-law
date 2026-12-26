## 涉外民事关系法律适用法第一章：一般规定（`CnLaw/Semantics/Procedural/ForeignRelated/GeneralProvisions.lean`）

模块 `CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions`，命名空间 `CnLaw.Semantics.Procedural.ForeignRelated.GeneralProvisions`。

依据 `corpus/foreign_related_civil_law.md` 第 2 至 10 条与第 51 条（2010-10-28 通过，2011-04-01 施行；统一法源标识 `cn_03_022`，版别键 `2010-10-28`）。第 1 条为立法目的，不构造判断。最密切联系、法律是否允许选择、是否存在强制性规定、外国法适用是否损害社会公共利益、外国不同区域及其最密切联系区域、外国法能否查明及该国有无规定、新法与旧法是否不一致，以及第 51 条之外已经核定的原适用结果均由外部核定；本模块只固定选择结构、覆盖关系与新旧法适用接口。

**逐项法源关联。** 第 3 至 10 条与第 51 条均按同法同版登记独立精确引文，每一项实质判断本身即是携带其对应法源与解释说明的 `LegalModel`，全称定理直接约束该模型的 `.expected`：

- 第 2 条：`article2Text`（全文，两款）→ `applicableLaw`。
- 第 3 条：`article3Text` → `expressChoice`；第 4 条：`article4Text` → `mandatoryOverride`；第 5 条：`article5Text` → `publicOrderOverride`。
- 第 6 条：`article6Text` → `multiRegionLaw`；第 7 条：`article7Text` → `limitationLaw`；第 8 条：`article8Text` → `characterizationLaw`；第 9 条：`article9Text` → `excludeRenvoi`。
- 第 10 条：`article10Paragraph1Text`（第一款全文）→ `partyProvisionDuty`，只对应第一款第二句「当事人选择适用外国法律的，应当提供该国法律」，不把第一款第一句的机关查明职权写成当事人义务；`lawAfterAscertainment` 以 `article10Text`（同条全文，两款）为主法源，并以 `article10Paragraph2Text`（第二款）为关联法源。第二款「不能查明外国法律或者该国法律没有规定的，适用中华人民共和国法律」含两个并列情形：查明失败（`ascertained = false`）与已查明但无规定（`ascertained = true ∧ hasProvision = false`）均返回中国法；只有已查明且该国有规定（`ascertained = true ∧ hasProvision = true`）才返回外国法。该二分支不借用第 2 条或第 51 条作依据。
- 第 51 条：`article51Text` → `laterLawOverride`、`laterLawPriority`。第 51 条只规定不一致时适用本法，不判断旧法条文的具体冲突；一致时本条不触发（`laterLawOverride.expected` 返回 `none`），不新选旧法，也不补选本法，只原样保留外部既定结果 `established`。该结果由第 51 条以外的规则核定，不是本条对旧法的授权；旧法的时际适用须另核（例如《民法典》第 1260 条自 2021-01-01 起废止《民法通则》《继承法》），旧法已不可用时 `established` 为 `none`。`laterLawPriority` 仍以同一 `article51Text` 为主法源。

`statuteModel` 只是模块总览索引：主法源列第 2 条，`supporting` 完整列第 3 至 10 条（含第 10 条分款法源）与第 51 条，**不替代任何逐项判断的独立法源绑定**。`lawAfterAscertainment_source_not_article2` 直接核验第 10 条判断的 `reading.source` 等于 `article10Text` 且不等于 `article2Text`；若误将关联换为第 2 条，该定理与 `scripts/tests/test_foreign_related_general_provisions.py`（内嵌 `LEAN_CONTRACT` 回归测试）的来源绑定回归均不可通过。

| 条款与边界 | 可执行模型（均为 `LegalModel`，定理约束 `.expected`） | 全称定理 |
|---|---|---|
| 第 2 条（主法源 `article2Text`）：其他法律特别规定优先，其次本法规定，皆无规定时适用最密切联系法 | `applicableLaw` | `applicableLaw_special`, `applicableLaw_this`, `applicableLaw_closest`, `applicableLaw_gap_iff`, `applicableLaw_some_iff`, `applicableLaw_special_priority` |
| 第 3 条（主法源 `article3Text`）：法律允许且以明示方式作出的选择产生所选择的准据法 | `expressChoice` | `expressChoice_iff`, `expressChoice_no_permission`, `expressChoice_not_express` |
| 第 4 条（主法源 `article4Text`）：强制性规定存在时直接适用中国法，越过当事人选择 | `mandatoryOverride` | `mandatoryOverride_iff`, `mandatory_beats_choice` |
| 第 5 条（主法源 `article5Text`）：适用外国法损害社会公共利益时改适用中国法 | `publicOrderOverride` | `publicOrderOverride_iff`, `publicOrder_beats_foreign` |
| 第 6 条（主法源 `article6Text`）：外国法律区域不同的，适用最密切联系区域法，否则适用该国法 | `multiRegionLaw` | `multiRegionLaw_closest`, `multiRegionLaw_same`, `multiRegionLaw_singleRegion`, `multiRegionLaw_iff` |
| 第 7 条（主法源 `article7Text`）：诉讼时效适用相关涉外民事关系应当适用的法律 | `limitationLaw` | `limitationLaw_eq` |
| 第 8 条（主法源 `article8Text`）：定性适用法院地法律 | `characterizationLaw` | `characterizationLaw_eq` |
| 第 9 条（主法源 `article9Text`）：适用的外国法律不包括该国的法律适用法（不承认反致） | `excludeRenvoi` | `excludeRenvoi_eq`, `excludeRenvoi_body` |
| 第 10 条第一款（主法源 `article10Paragraph1Text`）：当事人选择外国法时负提供义务 | `partyProvisionDuty` | `partyProvisionDuty_iff` |
| 第 10 条（主法源 `article10Text`，第二款为关联法源 `article10Paragraph2Text`）：已查明且该国有规定时适用外国法，查明失败或者该国无规定时适用中国法 | `lawAfterAscertainment` | `lawAfterAscertainment_useForeign`, `lawAfterAscertainment_unascertained`, `lawAfterAscertainment_noProvision`, `lawAfterAscertainment_iff`, `lawAfterAscertainment_source_not_article2` |
| 第 51 条（主法源 `article51Text`）：所列旧法规定与本法不一致时，适用本法；一致时本条不触发，仅保留第 51 条之外已核定的原适用结果 `established`（旧法不可用时为 `none`） | `laterLawOverride`, `laterLawPriority` | `laterLawOverride_inconsistent`, `laterLawOverride_consistent`, `laterLawPriority_inconsistent`, `laterLawPriority_consistent`, `laterLawPriority_iff`, `laterLawPriority_consistent_external_this`, `laterLawPriority_consistent_external_controls`, `laterLawPriority_consistent_old_unavailable`, `laterLawPriority_inconsistent_old_unavailable` |

上表共登记本模块 36 条公开定理（含 1 条法源绑定自检定理）。强制性规定的识别标准、社会公共利益损害、最密切联系、外国不同区域的划分、外国法的查明程序及第 51 条之外原适用结果的核定均留作外部事实与裁量，不由本模块判定。一致时本条不强制返回旧法标签：`laterLawPriority_consistent_external_this` 与 `laterLawPriority_consistent_external_controls` 显示结果随外部既定结果而定，`laterLawPriority_consistent_old_unavailable` 给出旧法不可用时保持 `none` 的对照。

旧法不可用时的对照另见 `reports/outdated_references.json`：《民法通则》《继承法》已列入依《民法典》第 1260 条生成的废止法律清单，本法第 51 条的条文级待复核线索将在合入后由自动扫描（`scripts/scan_outdated_references.py`）同步写入，不据此正面认定旧法可用；模型在 `established = none` 时不补选旧法或本法，并仅把旧法是否仍可用留作外部核定。
