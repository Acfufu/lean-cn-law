# 反假阴性静态门禁与漏洞入账指引

本指引说明仓库如何从工程结构上平衡**防假阳性**与**防假阴性**（对应社区表态 [Issue #3938](https://github.com/lean-cn-law/lean-cn-law/issues/3938)），防止形式化建模在规避日期近似或审核摩擦时滑向“防御性过度抽象”，并确保已经证成的规则分歧与边界冲突不再被台账扫描器漏记。

---

## 一、两类假阴性与四层根治机制

| 层级 | 对应问题 | 落地脚本与入口 | 作用方式 |
|---|---|---|---|
| **1. 台账扫描补漏** | 统计假阴性：已用 `Interpretation.DisagreeOn` 或普通定理名证成的分歧/倒挂/无解被旧正则漏记 | [`scripts/build_defect_ledger.py`](../../scripts/build_defect_ledger.py) | 修正 `_SEM_SAFE_NAME_RE` 将 `disagree` 误匹配为 `agree` 的缺陷；升级 `scan_deep_semantics_conflicts` 直接识别定理声明头中的正向 `Interpretation.DisagreeOn`（排除否定命题与作者声明非缺陷注释），并补全常见冲突命名识别 |
| **2. 反过度抽象门禁** | 结构性真假阴性：原文含明确数字/期限/罚款档次，模型却将其全盘抽成外部 `FactStatus` 开关或显式跳过罚款档次 | [`scripts/check_anti_false_negative.py`](../../scripts/check_anti_false_negative.py) | 已接入 `verify_all.py --stage checks` 与 `preflight_pr.py`，对新增/修改的 `CnLaw/Semantics/` 声明实行单向增量棘轮检查（不阻断存量旧文件） |
| **3. 建模前线索联动** | 孤岛建模忽略同一法条在台账中已发现的边界冲突或跨法矛盾 | [`scripts/article_dedup_index.py`](../../scripts/article_dedup_index.py)（`--lookup`）与 [`scripts/preflight_pr.py`](../../scripts/preflight_pr.py) | 查重与预检时自动回显 `results/unified_defects_ledger.json` 中对应 `(law_id, article)` 的既有线索 |
| **4. 规范与自查对称** | 误把公历月/年禁近似规则当成“禁止编码一切法条数字” | [`.agents/skills/lean-cn-law-formalize/SKILL.md`](../../.agents/skills/lean-cn-law-formalize/SKILL.md)、[`proof-and-modeling-checklist.md`](../../.agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md) | 明确区分“禁止月/年折算近似天数”与“必须如实建模法条明文数字、公历期间、罚款幅度与跨法衔接” |

---

## 二、`check_anti_false_negative.py` 四条规则明细

| 规则编号 | 级别 | 检查对象 | 触发条件与免检边界 |
|---|---|---|---|
| **AFN-1** (`opaque_threshold_erasure`) | 阻断（增量） | `@[legal_model]` 规则求值函数 | 引用的法条原文含具体日数/月年期限、年龄、金额/罚款、倍数、百分比或表决比例，但该函数签名与实现纯由不透明 `FactStatus`/`Bool` 构成（无 `Nat`/`Int`/`Rat`/`Ymd`/数值档位结构体，且同文件同条文下无兄弟定量模型或下游定量消费者） |
| **AFN-2** (`explicit_threshold_evasion`) | 阻断（增量） | `@[legal_model]` 自身注释与声明体 | 在定量法条上直接写明“不硬编码天数/金额/比例”“不运算罚款档次”“不计算罚款”等防御性逃避表述且未做定量建模 |
| **AFN-3** (`undocumented_domain_narrowing`) | 提示（非阻断） | 定量模块中的正面/单调性公开定理 | 定理前提加入如 `(h : 2 ≤ n)` 或 `(h : 500000 ≤ amount)` 等排除 `0`/`1`/门槛点的收窄条件，且同模块无配套边界、反例或 `DisagreeOn` 探测定理 |
| **AFN-4** (`known_ledger_lead_notice`) | 提示（非阻断） | 改动触及的 `(law_id, article)` | 与 `results/unified_defects_ledger.json` 中非误报线索命中同一法条时，自动提醒作者核实边界是否如实建模 |

> **自动免检（避免误报）**：① 枚举/主体清单（`EnumerationMapping`、`OrganizationReferences`、`List ...`）与常量分类标签；② 返回具名数值档位结构体（如 `Option SanctionBand`）的模型；③ 同文件中已有兄弟定量模型覆盖同一条文，或当前 `FactStatus` 前置条件被同文件定量模型经 `.expected` / `.reading.source` 直接复用；④ 仅出现“第三十条”“2024年”“下列情形之一”等非门槛序数。

---

## 三、常用命令与显式豁免语法

```sh
# 1. 专题分支增量检查（与 CI verify_all.py --stage checks 完全同源）
python scripts/check_anti_false_negative.py --check-topic --base origin/main

# 2. 单文件快速核查
python scripts/check_anti_false_negative.py --files CnLaw/Semantics/Economic/MarketDuties/CpaFirmsLiabilityAndProcedure.lean

# 3. 全仓存量只读体检（永远返回 0，供清理历史债务使用）
python scripts/check_anti_false_negative.py --inventory

# 4. 建模前先查已有模块与既有缺陷线索
python scripts/article_dedup_index.py --lookup cn_05_017 41
```

若某条 `@[legal_model]` 确需在当前文件中仅聚焦非定量行为切面（例如罚款档次由明确指定的另一兄弟模块独立建模），可在该声明正上方紧邻注释行或声明体内写明具体理由：

```lean
-- anti-false-negative-ok: 第62条罚款档次与五千元边界由 PenaltyTiers.lean 独立建模，本声明仅核查免费开放义务触发要件
```

说明：豁免注释必须附带非空具体理由，且将在预检输出中以 `WAIVED` 显式呈递给独立审查者核验。

---

## 四、在途 PR 过渡说明

- 本门禁仅作用于 `base..HEAD` **新增或修改**的声明，对存量旧声明实行单向棘轮，不会因修改无关文件而牵连历史债务；
- 在途 PR 若因既往“不硬编码天数/金额”习惯触发 AFN-1 或 AFN-2，推荐优先将法条明文日数（`Nat`/`Int`）、公历月年（`CnLaw.Kernel.TimePeriod`）、金额分（`Nat`）或罚款档位结构补回模型；若该 PR 确实只拆出非定量切面并由已存在的定量模块衔接，可直接补写 `-- anti-false-negative-ok: <具体理由>` 注明衔接模块后送审。
