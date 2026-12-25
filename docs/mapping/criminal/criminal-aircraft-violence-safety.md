## 《刑法》第一百二十三条：暴力危及飞行安全罪

[《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第一百二十三条：对飞行中的航空器上的人员使用暴力，危及飞行安全，尚未造成严重后果的，处五年以下有期徒刑或者拘役；造成严重后果的，处五年以上有期徒刑。第四十五条有期徒刑期限与第九十九条“以上、以下、以内，包括本数”为有期徒刑月数核验的辅助法源。

模块 `CnLaw.Semantics.Criminal.GeneralProvisions.AircraftViolenceSafetyCrime` · 命名空间 `CnLaw.Semantics.CriminalAircraftViolenceSafety`。与 `HijackingTransportCrimes`（第121、122条）、`DestroyingTransportAndEquipmentCrimes`（第116至119条）分属不同条文，不重复。

| 条款 | 前提、结果与边界 | 证明 |
| --- | --- | --- |
| 第一百二十三条（基础构成要件，危险犯） | 对飞行中的航空器上的人员使用暴力 ∧ 危及飞行安全 → 基础构成要件成立；两要件之一不成立的不成立。是否造成严重后果不在基础构成要件内，而在法定刑分档中单独区分。 | `art123_violence_against_aircraft_elements_iff`, `art123_violence_against_aircraft_elements_negated_iff`, `art123_violence_against_aircraft_elements_edges` |
| 第一百二十三条（两档法定刑） | 基础构成要件成立且尚未造成严重后果 → 五年以下有期徒刑或者拘役；基础构成要件成立且造成严重后果 → 五年以上有期徒刑；两档互斥。 | `art123_penalty_tiers_iff`, `art123_penalty_tiers_negated_iff`, `art123_penalty_tiers_exclusive`, `art123_penalty_tiers_edges` |
| 第123条基本档有期徒刑幅度 | 五年以下有期徒刑为 6 至 60 个月（第45条六个月下限、第99条“以下”包括本数）；拘役不在本模型。 | `art123_basic_fixed_term_bounds_iff`, `art123_basic_fixed_term_bounds_negated_iff`, `art123_basic_fixed_term_bounds_edges` |
| 第123条加重档有期徒刑幅度 | 五年以上有期徒刑为 60 至 180 个月（第45条十五年上限、第99条“以上”包括本数）。 | `art123_aggravated_fixed_term_bounds_iff`, `art123_aggravated_fixed_term_bounds_negated_iff`, `art123_aggravated_fixed_term_bounds_edges` |

**未纳入本模块。** “飞行中”的界定、暴力对象与程度、“危及飞行安全”的判断、“尚未造成严重后果”与“造成严重后果”的界限、故意与过失的区分、与故意杀人、故意伤害、劫持航空器罪（第121条）等罪的竞合、自首立功、数罪并罚、拘役（第42条）等主刑，以及宣告刑在档内的裁量，均由外部规范或事实核定。

**适用说明。** 第123条的两项基础危险犯要件（对飞行中的航空器上的人员使用暴力、危及飞行安全）由基本档与加重档共用，与第121条、第122条劫持交通工具罪的“基础构成要件 + 加重情节分档”结构一致：第121条是抢劫式控制航空器，第123条是对飞行中航空器上的人员施暴危及飞行安全，二者不同罪名、不重复。两档法定刑分量互斥：基础构成要件成立且尚未造成严重后果的只进基本档，基础构成要件成立且造成严重后果的只进加重档，基础构成要件不成立的任何档均不成立。第99条“以上、以下”包括本数，故基本档上界与加重档下界在 60 个月相接，但两档互斥由“严重结果成立/不成立”保证。所有模型均给出 `.established` 与 `.negated` 双充要刻画（#3066），二者合起来穷尽三值。以上不作为立法缺陷定性。

**验证。** `lake build CnLaw.Semantics.Criminal.GeneralProvisions.AircraftViolenceSafetyCrime`；`python scripts/check_semantics_conformance.py --base origin/main`（本模块 0 项架构问题）；`python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/AircraftViolenceSafetyCrime.lean --check-downstream`（生成 24 个有效候选：拦截 24/24，存活 0 个，无效 0 个）。公开定理 `#print axioms` 仅依赖 `propext`、`Classical.choice`、`Quot.sound`。

**法源引文核验。** 本模块全部引文逐字核对自 `corpus/national/cn_08_001/articles/第123条.md`、`第045条.md`、`第099条.md`；全国覆盖登记见 [`data/semantic_coverage/criminal-aircraft-violence-safety.json`](../../../data/semantic_coverage/criminal-aircraft-violence-safety.json)。
