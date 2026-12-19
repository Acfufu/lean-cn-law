# 工程与自动化专项清单

> **仅当 PR 改动 Python 脚本、单测、CI/工作流、语料清单、JSON/JSONL 台账或生成器时读取本文件。**

## 一、脚本、测试与生成物隔离

1. **Fail-Closed 与边界回归**：Python 变更具备 fail-closed 输入校验、明确错误退出与正反单元测试——涵盖异常路径、缺失字段与部分抓取/截断状态，绝不把“数据缺失或未抓全”静默当成“通过或为空”。
2. **文件与环境卫生**：全量变更 UTF-8（无 BOM）+ LF（`\n`）换行，无硬编码本地绝对路径、无密钥/令牌泄露、无多余临时文件污染；新增文件与目录落点须符合 [`ARCHITECTURE.md`](../../../../ARCHITECTURE.md) 契约并通过 `python3 scripts/verification/repo_layout.py --check`（正式生产脚本严禁读取 `scripts/tests/` 或 `tests/` 测试样本）。
3. **全局自动生成文件隔离**：常规专题 PR 严禁手改由自动化流水线统一刷新的全局文件（`CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`results/unified_defects_ledger.json`、`site/assets/{defects_ledger,contributors}.json`、`docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`、`README*.md` 自动同步块、`site/{,en/}{index,docs/dashboard,defects/index,research/phase-3}.html`），并通过 `--check-topic --base <40位完整SHA>` 隔离校验。

## 二、CI 与 GitHub Actions 工作流（仅改动 `.github/workflows/` 或 `scripts/verification/` 时必查）

1. **受信任基线与反绕过**：PR 分流（如 `scripts/verification/ci_scope.py`）和延迟豁免（如 `scripts/verification/normverify_deferrals.json`）必须从受信任基线（`HEAD^1`）读取，确保待审 PR 无法通过修改分类器或豁免文件自我放行。
2. **Fork 安全与最小权限**：严禁使用 `pull_request_target` 检出并执行不可信 Fork 代码；确认最小 `permissions`、隔离 `environment` 与凭据边界（如 `publish-community.yml` 的 `permissions: {}`、`environment: generated-sync` 与限定目标官网仓库不变量）。
3. **必需检查与分片完整**：确认 `verify`（含 `verify-core`、4 路并行 `verify-regressions` 分片及 PR 上的 `verify-advisory`）与 `verify-national` 必需检查名保持不变；`docs_only` 快速通道仅跳过 Lean 编译与公理审计步骤，且测试回归断言校验实际执行命令而非易绕过的子串匹配；缓存键确定稳定、步骤顺序正确。

## 三、语料、抽取器与复核事件链（仅改动 `corpus/`、`data/`、`results/`、`docs/review/` JSONL 时必查）

1. **语料指纹与三道防幻觉门禁**：`corpus/manifest.json` 整文件 SHA-256 与公有领域官方来源元数据一致；`Norm` IR 批量抽取保持“路径存在于骨架、原文逐字匹配、引用目标存在于索引”三道 fail-closed 门禁并输出丢弃统计。
2. **复核事件链纯度**：`results/national_300_semantic_audit/review_events.jsonl`、`docs/review/links/*.jsonl` 与 `docs/review/proof-scope.jsonl` 严格区分认领、意见、异议、模型修订与正式处置，不伪造独立复核记录。
3. **并行冲突预检（按需）**：改动共享脚本或公共数据时，可用 `python scripts/preview_merge.py <branch-a> <branch-b>` 只读预演并行 PR 冲突。
