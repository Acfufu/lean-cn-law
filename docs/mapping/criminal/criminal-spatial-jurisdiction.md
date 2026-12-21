## 《刑法》第六至十一条：空间效力与刑事管辖权边界

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第六条至第十一条，逐条核对属地管辖、船舶航空器、行为或结果一项在境内、我国公民在境外犯罪、外国人在境外对我国国家或公民犯罪、国际条约罪行、经外国审判后追究及外交特权与豁免人员的处理路径。

模块 `CnLaw.Semantics.Criminal.GeneralProvisions.SpatialJurisdiction` · 命名空间 `CnLaw.Semantics.CriminalSpatialJurisdiction`。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第六条第三款 | 犯罪行为或结果有一项发生在领域内，即认为在领域内犯罪；两项皆否定时不成立，任一未定且无其他肯定项时保留未定。 | `art6_territorial_nexus_iff` |
| 第六条第一、二款 | 领域内犯罪（行为或结果一项在境内）或在我国船舶、航空器内犯罪的，除法有特别规定外适用本法；特别规定成立时排除本条的适用。 | `art6_applicability_iff`, `art6_special_exception_blocks`, `art6_edges` |
| 第七条 | 我国公民在领域外犯本法规定之罪的适用本法；法定最高刑为三年以下有期徒刑（含 36 个月）的可以不予追究，但国家工作人员、军人不适用该但书，仍适用本法。 | `art7_applicability_iff`, `art7_may_decline_iff`, `art7_state_official_blocks_decline`, `art7_penalty_boundaries` |
| 第八条 | 外国人在领域外对我国国家或公民犯罪，按本法规定最低刑为三年以上有期徒刑（含 36 个月）且按犯罪地法律应受处罚的，可以适用本法；犯罪地法律不受处罚的除外。 | `art8_may_apply_iff`, `art8_local_law_exception`, `art8_penalty_boundaries` |
| 第九条 | 对于我国缔结或参加的国际条约所规定的罪行，在所承担条约义务范围内行使刑事管辖权的，适用本法；缔约/参加、条约罪行、义务范围三项须同时成立。 | `art9_may_exercise_iff`, `art9_edges` |
| 第十条 | 领域外犯罪依照本法应当负刑事责任的，虽经外国审判仍可依照本法追究；在外国已受刑罚处罚的，可以免除或者减轻处罚。外国审判本身不改变追究与从宽的结论。第十条所涉境外事实（外国审判、在外国已受刑罚）由调用方作为外部事实输入，不在 `ForeignTrialFacts` 内再次校验。 | `art10_pursuit_iff`, `art10_components_exact`, `art10_leniency_exact_and_negated`, `art10_leniency_undetermined_iff`, `art10_foreign_trial_does_not_bar`, `art10_edges` |
| 第十一条 | 享有外交特权和豁免权的外国人刑事责任通过外交途径解决；须外国人身份与外交特权豁免同时成立。 | `art11_diplomatic_route_iff`, `art11_edges` |

**未纳入本模块。** 领域范围（领陆、领水、领空及拟制领土等）、船舶与航空器的国籍和管辖细则、国家工作人员与军人的具体范围、外国国籍与犯罪地法律的具体查明、条约保留与罪行范围、外国判决承认执行与一事不再理、已受外国刑罚的折抵、外交特权豁免的人员范围及具体豁免程度，以及第十条“可以免除或者减轻”的个案裁量，均由外部规范或事实核定。

**适用说明。** 模型分别记录“适用本法”与“可以不予追究/可以适用/可以免除或减轻”的裁量许可，不把“可以”写成“应当”。第六条“法律有特别规定的除外”作为统一排除要件保留为外部事实，不与第十一条外交途径自动合并；第七、八条刑期门槛按刑法第九十九条“以上、以下”含本数处理为 36 个月端点，非自由刑或无法折算为刑期的情形不在该门槛模型中。以上均不作为立法缺陷定性。

**验证。** `lake build CnLaw.Semantics.Criminal.GeneralProvisions.SpatialJurisdiction`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/SpatialJurisdiction.lean --check-downstream`（抽样 24/24 与全量 32/32 变异均被本模块定理或法源条号自检拦截，0 存活）；公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/criminal_law_general.md`；全国覆盖登记见 [`data/semantic_coverage/criminal-spatial-jurisdiction.json`](../../../data/semantic_coverage/criminal-spatial-jurisdiction.json)。
