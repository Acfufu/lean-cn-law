# 暴力危及飞行安全：刑法第123条的构成要件与两档法定刑

[English](../../en/topics/criminal/criminal-aircraft-violence-safety.md) · [Lean 模型](../../../CnLaw/Semantics/Criminal/GeneralProvisions/AircraftViolenceSafetyCrime.lean) · [映射分片](../../mapping/criminal/criminal-aircraft-violence-safety.md)

刑法第123条对“对飞行中的航空器上的人员使用暴力，危及飞行安全”的危险犯设两档法定刑：尚未造成严重后果的，处五年以下有期徒刑或者拘役；造成严重后果的，处五年以上有期徒刑。本专题逐条分离构成要件、两档法定刑与有期徒刑幅度，并核对第45条、第99条的月数边界。

## 法源与范围

- [《中华人民共和国刑法》](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)（2023-12-29 修正，2024-03-01 施行，`cn_08_001`）第一百二十三条；辅助法源为第四十五条（有期徒刑期限）与第九十九条（以上、以下、以内包括本数）。
- 与 `HijackingTransportCrimes`（第121、122条）、`DestroyingTransportAndEquipmentCrimes`（第116至119条）分属不同条文，不重复。
- 未纳入：“飞行中”的界定、暴力对象与程度、“危及飞行安全”的判断、“尚未造成严重后果”与“造成严重后果”的界限、故意与过失的区分、与故意杀人、故意伤害、劫持航空器罪等罪的竞合、自首立功、数罪并罚、拘役等主刑，以及宣告刑裁量。

## 模型核到的边界

- **第123条基础构成要件（危险犯）**：对飞行中的航空器上的人员使用暴力 ∧ 危及飞行安全 → 基础构成要件成立；是否造成严重后果不在基础构成要件内捆绑，而在法定刑分档中单独区分。
- **第123条法定刑档**：基础构成要件成立且尚未造成严重后果 → 五年以下有期徒刑或者拘役；基础构成要件成立且造成严重后果 → 五年以上有期徒刑；两档互斥。
- **有期徒刑月数**：基本档 6 至 60 个月（第45条六个月下限、第99条以下包括本数）；加重档 60 至 180 个月（第45条十五年上限、第99条以上包括本数）。拘役不在本模型。

## 算例与边界

- 对飞行中的航空器上的人员使用暴力且危及飞行安全 → 基础构成要件成立；两项中有任一否定 → 否定；其中一项未定而另一项成立 → 未定。
- 基础构成要件成立且无严重后果 → 只进“五年以下”基本档；基础构成要件成立且造成严重后果 → 只进“五年以上”加重档；两档不可同时成立。
- 基础构成要件不成立而存在严重结果 → 两档均不成立。
- 严重后果未定 → 两档均未定。
- 月数边界：基本档 5 个月否定、6 与 60 个月成立、61 个月否定；加重档 59 个月否定、60 与 180 个月成立、181 个月否定。

## 待法学复核的问题

1. **“飞行中”的界定**：是否包括起飞前、降落后滑行等阶段；“航空器上的人员”是否包括机组人员与乘客。
2. **“暴力”与“危及飞行安全”**：暴力的程度与“危及飞行安全”的具体判断（一般斗殴是否足以危及飞行安全）。
3. **第123条与第121条、第114条的竞合**：对航空器上人员施暴并造成严重后果时与劫持航空器罪、以危险方法危害公共安全罪的关系；“造成严重后果”的标准。

## 范围与验证

- 模型证明的是第123条所写条件在给定事实输入下的逻辑后果；要件与严重后果的认定、刑罚裁量由外部核定，不代替个案裁判。
- `lake build CnLaw.Semantics.Criminal.GeneralProvisions.AircraftViolenceSafetyCrime`：通过。
- `python scripts/check_semantics_conformance.py --base origin/main`：本模块 0 项架构问题。
- 每个模型均给出 `.established` 与 `.negated` 双充要刻画（`*_negated_iff`），二者合起来穷尽三值。
- `python scripts/semantic_mutation_check.py --file CnLaw/Semantics/Criminal/GeneralProvisions/AircraftViolenceSafetyCrime.lean --check-downstream`：生成 24 个有效候选，拦截 24/24，存活 0 个，无效 0 个。
- 公开定理的 `#print axioms` 仅使用 `propext`、`Classical.choice`、`Quot.sound`。
- 全部引文逐字核对自 `corpus/national/cn_08_001/articles/第123条.md`、`第045条.md`、`第099条.md`；全国覆盖登记见 [`data/semantic_coverage/criminal-aircraft-violence-safety.json`](../../../data/semantic_coverage/criminal-aircraft-violence-safety.json)。
