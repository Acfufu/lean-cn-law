# Independent PR Audit 输出格式与机审规则

> 本文件说明如何写出**人类维护者易读、且能被仓库统计脚本 [`scripts/repo_rsi_digest.py`](../../../scripts/repo_rsi_digest.py) 准确识别**的正式 PR Review。落笔前核对本页即可。

## 一、标准输出模板

```markdown
### Independent PR Audit (`<40-char HEAD SHA>`)

**Scope**: E, G
**High-Impact**: REQUIRED

- **Intent**: PASS — <源需求链接 + 可证伪验收条件 + 独立核验结果>
- **System**: PASS — <仓内耦合模块与文档/Skill同步 + 关联Issue/PR/Discussion/Project及跨仓适配核查>
- **Safety**: PASS — <只读独立边界、隐私/版权/生成物与宪法底线核查>
- **E**: PASS — <1–2 句精炼结论与实测证据>
- **G**: PASS — <1–2 句精炼结论与实测证据>
- **High-Impact**: PASS — <非作者审查、在途 PR 影响与过渡兼容性核查>

**Micro-RSI**
- <可选：仅在发现可沉淀的重复摩擦、文档/Skill 漂移或回归盲区时写 1–3 条，无发现请省略整节>

**VERDICT: CONVERGED**
```

- **未命中高影响路径时**：**直接省略** `**High-Impact**: REQUIRED` 与 `- **High-Impact**: ...` 两行（不要写 `N/A`、`NONE` 或 `OPTIONAL`）。
- **命中 `S` 轨道且改动 Lean 法律语义时**：在 `**Scope**` 与核心三项之间插入中文《法条—前提—结论对照表》（模板见 [`tracks/semantics.md`](tracks/semantics.md)）。
- **存在阻塞项或证据不足时**：将对应项标为 `BLOCK`（末尾改用 `**VERDICT: CHANGES_REQUIRED**`，写明 `path/to/file:line` 与整改动作）或 `UNVERIFIED`（写明缺失的证据）。

## 二、让自动化脚本准确识别的格式红线

`scripts/repo_rsi_digest.py` 会自动扫描 PR Review 统计待审队列，必须满足下列硬规则：

| 字段 | 必须满足的格式 |
|---|---|
| 首行标题 | 必须是 ``### Independent PR Audit (`<40位小写十六进制HEAD SHA>`)``，短哈希无效 |
| `Scope` | 出现且仅出现一次；为 `{S, K, E, W, G}` 的非空、无重复子集，英文逗号分隔 |
| 核心三项 | `Intent`、`System`、`Safety` 各出现且仅出现一次 |
| 专项条目 | 出现集合必须与 `Scope` 声明**完全一致**，每项恰好一次 |
| `High-Impact` | 声明 `**High-Impact**: REQUIRED` 时必须有且仅有一条 `- **High-Impact**: ...`；未声明时不得出现该条目 |
| 允许状态 | 仅限 `PASS`、`BLOCK`、`UNVERIFIED`；`PASS` 后必须跟非空实质说明（不可留空或纯标点） |
| 阻塞与未决语义 | 任何 `BLOCK` 都会将整条审查判为 `CHANGES_REQUIRED`；任何 `UNVERIFIED` 都会阻止 PR 收敛，且**不可**被另一位审查者的 `PASS` 覆盖（须同一审查者后续完整通过才解除） |
| 收敛评论禁用物 | 给出 `VERDICT: CONVERGED` 的正式评论中**严禁出现**围栏代码块、`<pre>`/`<code>`、引用块（`>`）或以 `<` 开头的原始 HTML 行；`PASS` 说明中勿写独立词 `BLOCK` / `FAIL` / `CHANGES_REQUIRED` / `UNVERIFIED`（词内子串如 `BLOCKCHAIN` 不受影响） |
| 结论位置 | 唯一一条 `**VERDICT: CONVERGED**` 或 `**VERDICT: CHANGES_REQUIRED**` 必须位于最后一行可见正文（其后最多允许一行 `<sub>...</sub>` 署名） |

## 三、脚本如何联动高影响路径与合并门禁

1. **防漏报高影响**：脚本会对照 PR 实际改动路径检查是否命中高影响基础设施目录（`is_high_impact_infra_path()`）。命中却遗漏 `High-Impact` 时不判收敛（归入 `High-impact audit required`）；若文件抓取因预算截断不完整且未声明 `High-Impact`，则保留未知态（`High-impact audit unknown`），不会误判收敛。
2. **四项状态独立记账**：GitHub 正式 `APPROVED`、独立审查 `CONVERGED`、CI 必需检查（`verify` / `verify-national`）与未解决异议分开记录，互不替代（脚本同时向后兼容早期 PR 留下的 `Independent 3-Track Audit` 历史评论）。
