# `data/defect_findings/` — 疑似规范冲突与反例证明分片登记目录

本目录用于按**单部法律或独立专题**分片登记两类机器核验记录，消除多人或多工作流并行提交时对全局汇总文件的合并冲突：

1. **`findings`**（逐条深度形式化建模中新发现的疑似规范冲突）：在正面建立法条规则模型时，遵循《仓库最高宪法》（[`AGENTS.md`](../../AGENTS.md) 第一条第三款“反隐藏冲突铁律”），将新暴露并经 Lean 4 纯内核证成的算术断崖、罚则轻重倒挂、临界点空白或重叠、程序死锁、跨法冲突或多重合法解释分歧登记为独立分片。
2. **`proof_links`**（为既有待核线索补充 Lean 4 反例或修法补丁证明）：针对全仓既有初筛清单中尚未附带 Lean 4 证明的候选条目，在不改动全局历史索引文件的前提下，直接将新完成的反例定理与候选补丁定理关联到原条目。

> **重要边界（法学定性由人工复核裁断）**：依据 [`AGENTS.md`](../../AGENTS.md) 第一条第二款，Lean 4 形式化证明仅严格确立“在显式模型前提下必然推出某一逻辑后果或具体反例”，**绝不替代法学复核**。本目录中的所有分片记录在合并汇总时均自动进入“机器筛出、待人工复核”（`candidate_to_review`）队列，严禁在分片中自行标记为“已人工复核确认”（`confirmed`）或预设最终法学定性。专题 PR **不得**手动修改全局自动生成的 [`results/unified_defects_ledger.json`](../../results/unified_defects_ledger.json)，合并后由仓库同步流水线统一刷新。

---

## 一、分片文件命名与顶层结构

- 建议按全国性法律编号命名分片：`data/defect_findings/<law_id>.json`（例如 `data/defect_findings/cn_04_026.json`），行政法规或司法解释专题可使用清晰的英文小写短横线或下划线文件名（如 `data/defect_findings/ji_bankruptcy_2002.json`）。
- 文件编码必须为 **UTF-8（无 BOM）** 且使用 **LF（`\n`）** 换行，不允许重复 JSON 键名。
- 每个 `.json` 分片采用 `cnlaw.defect_findings_shard.v1` 结构，包含至少一条 `findings` 或 `proof_links` 记录：

```json
{
  "schema": "cnlaw.defect_findings_shard.v1",
  "findings": [],
  "proof_links": []
}
```

---

## 二、字段规范与防幻觉强校验

所有分片均由 [`scripts/defect_findings.py`](../../scripts/defect_findings.py) 与 [`scripts/build_defect_ledger.py`](../../scripts/build_defect_ledger.py) 执行纯 Python 封闭式（Fail-Closed）校验，任一字段失真即拒绝通过：

### 1. `findings`（新建疑似规范冲突或解释分歧线索）

| 字段 | 必填 | 校验规则与写作要求 |
|---|---|---|
| `id` | 是 | 全局唯一英文小写标识，匹配 `^[a-z0-9][a-z0-9_-]{2,63}$`（如 `cn_05_012_art14_zero_base_cliff`）。 |
| `law_id` | 二选一 | 全国 300 部现行法律填 `cn_XX_YYY`（自动校验 [`reports/national_300_skeleton_index.json`](../../reports/national_300_skeleton_index.json) 并派生法名、部门与引文）；非全国性法律（行政法规、司法解释、部门规章等）省略 `law_id`，改填显式 `law`、`department` 与 `citation_zh`。 |
| `articles` | 是 | 非空条号列表（如 `[14]`、`["17_1"]` 或无条号决定的 `["body"]`）。全国性法律逐项核对 `CnLawNational/S` 现行有效条文骨架，已删去或不存在的条号直接拒收。 |
| `paragraphs` | 否 | 可选非空正整数款号列表（如 `[1]`、`[2]` 或同条跨款关联 `[1, 2]`）。针对单一有条号条文填写后，自动核对目标条文对应款项现行有效且 `quote` 逐字出自所标款项，使同一条不同款命中同类规则时各自保有稳定线索标识与引文定位。 |
| `legacy_ids` | 否 | 一对一单义迁移的旧线索标识列表。当既有单款线索升级为含款号的新标识且未发生跨款拆分时填写，历史公开复核记录（`docs/review/links/*.jsonl`）自动归属至新标识；旧版离线导出草稿在增量导入时会拒绝并提示按最新材料重核。 |
| `split_from_ids` | 否 | 因跨款合并问题拆分为多条独立款项线索而停用的旧标识列表。凡历史公开复核记录或离线导出草稿仍引用已拆分的旧标识，校验与导入均会报错并列出拆分后的各款新标识，须按具体款项重新核对或重新采纳，绝不静默丢弃或跨款错配历史意见。 |
| `topic_class` | 是 | 问题类型键名，须属于 `build_defect_ledger.TOPIC_LABELS`（`arithmetic_or_penalty_inversion`、`threshold_or_boundary_gap`、`deadlock_or_contradiction`、`stale_or_broken_ref`、`stale_agency_name`、`punctuation_error`、`conflicting_definition`、`procedure_or_limitation_clash`、`obligation_or_ambiguity_gap`、`cross_statute_clash`）。 |
| `priority` | 是 | `"high"` 或 `"standard"`。 |
| `title_zh` | 是 | 面向法律人与公众的一句话准确中文标题（禁止混入原始 JSON 或工程内部代号）。 |
| `summary_zh` | 是 | 简明中文法理与规则边界说明，交代清楚涉及哪一条、何种适用前提与分歧焦点。 |
| `counterexample_zh` | 是 | 直观中文反例情景（如“反例情景：当计算基数为 1,000 元时……”；金额换算为元或万元，禁止直接粘贴原始求解器 JSON）。 |
| `quote` | 是 | **逐字法定原文引证**：自动与经校验的 `corpus/` 官方文本或 `CnLawNational/N` 对应法条原文做连续子串核对；改字、缩写、跨条错引或臆造引文一律拒收。多处引文可用换行或 `……` 分隔，每段均须为同一目标条文内的逐字原文。 |
| `lean_file` | 是 | 证明所在模块路径，须真实存在于 `CnLaw/Semantics/` 或 `CnLaw/Findings/` 下。 |
| `lean_theorems` | 是 | 非空公开定理全名列表（如 `["CnLaw.Semantics.Economic.PriceLaw.art14_cliff_witness"]`），逐项核对源码公开 `theorem` 声明（`private theorem` 或不存在的名称直接拒收）。 |
| `patch_theorems` | 否 | 经证明消除该冲突或断崖的候选修法补丁公开定理列表（若填写，同样逐项核对存在于 `lean_file` 中）。 |
| `summary_en` / `target_citation` / `official_url` | 否 | 可选英文摘要、跨法所涉目标法条引文及 `https://` 官方公报链接。 |

### 2. `proof_links`（为既有未证明候选线索挂接 Lean 4 证明）

| 字段 | 必填 | 校验规则与写作要求 |
|---|---|---|
| `target_channel` | 是 | 上游来源标识，限定为 `national_semantic_300`、`national_z3_300`、`national_static_300`、`admin_regs_z3` 或 `ji_static_audit`。 |
| `target_id` | 是 | 上游数据集中真实存在的候选条目 `id`（不存在或跨分片重复绑定同一目标条目均会被拒收）。 |
| `lean_file` | 是 | 真实存在于 `CnLaw/Semantics/` 或 `CnLaw/Findings/` 下的 Lean 模块路径。 |
| `lean_theorems` | 是 | 在 `lean_file` 中经核实存在的非空公开反例或分歧定理全名列表。 |
| `patch_theorems` | 否 | 可选公开修法补丁定理全名列表（逐项核实存在）。 |
| `counterexample_zh` | 否 | 可选直观中文反例情景（与形式化定理见证值保持一致，禁止原始 JSON）。 |

---

## 三、常用命令行工作流

```sh
# 1. 查看当前尚未关联 Lean 4 证明的待核线索（支持按部门、单部法律筛选，或按整部法律切分为 24 路零文件重叠队列）
python scripts/defect_findings.py --unproved
python scripts/defect_findings.py --unproved --department Economic
python scripts/defect_findings.py --unproved --shard 1/24

# 2. 扫描 CnLaw/Semantics/ 中已写出 Interpretation.DisagreeOn 分歧证明但尚未登记入总清单的公开定理
python scripts/defect_findings.py --discover

# 3. 自动预填逐字法定原文，生成单部法律或既有候选线索的分片模板（加 --write 直接写入 data/defect_findings/<name>.json）
python scripts/defect_findings.py --scaffold-shard cn_04_026 --law cn_04_026 --article 9
python scripts/defect_findings.py --scaffold-shard cn_03_002 --from-candidate national_static_300:2049c37dde76

# 4. 提交专题 PR 前运行毫秒级分片封闭校验与总清单隔离一致性检查
python scripts/defect_findings.py --check
python scripts/build_defect_ledger.py --check-topic --base "$(git merge-base HEAD origin/main)"
```
