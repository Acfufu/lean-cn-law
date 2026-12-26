# 高影响基建附加核查清单

> **仅当 PR 触及高影响基础设施路径时读取本文件。** 这些路径一旦出错会批量阻塞全社区在途 PR 或削弱全仓门禁，范围同步 [`scripts/repo_rsi_digest.py`](../../../scripts/repo_rsi_digest.py) 的 `is_high_impact_infra_path()`：`ARCHITECTURE.md`、`.github/workflows/`、`scripts/verify*`、`scripts/check_*`、`scripts/verification/`、`scripts/sync_registry.py`、`scripts/audit_high_impact_merges.py`、`scripts/build_norm_verify.py`、`scripts/generation/build_norm_verify.py`、`scripts/norm_verify_registrations.py`、`scripts/onboard_national_source.py`、`scripts/build_defect_ledger.py`、`scripts/defect_findings.py`、`CnLaw/Kernel/`、`CnLawNormVerify/`、`CnLawNormVerify.lean`、`.agents/skills/`，以及仓库目录架构调整。

## 必查六项
引用明示豁免时，把原文链接、事由、覆盖范围与在途影响写在[审查模板](protocol.md)的 `- **高影响基建**` 判定行中。另起 `- **豁免**` 列表项会影响审查解析。


1. **强制非作者独立审查**：合入前必须有至少 1 名**非作者独立审查者**对最新 40 位 HEAD 给出 `VERDICT: CONVERGED`；禁止任何 Maintainer 或 Owner 零审查直接自合（仅 `@YinkaiYu` 在紧急维护或直接统筹场景下享有明示豁免，仍须写明在途 PR 影响）。
   - 合入前核对公开 Review 链接、审查者身份、提交哈希和结论。引用明示豁免时，附原文链接，说明适用事由、覆盖的改动和在途影响。缺少记录时标明待核，不从合入操作推定豁免，也不把豁免记为独立审查通过。
   - 高影响路径已按 `.github/CODEOWNERS` 路由到 GitHub Teams（`@lean-cn-law/kernel-and-ci`、`@lean-cn-law/governance`、`@lean-cn-law/site-and-docs`），并已由 `main-baseline` 规则集强制启用 `require_code_owner_review`（完整规则集现行项见[审查入口第 6 步](SKILL.md#第-6-步核对合入条件并处理或交接)）：高影响 PR 须至少 1 位对应团队成员提交正式 `APPROVE`，该正式批准与上述非作者独立审查结论分别记录、缺一不可（同一名符合条件的团队成员可同时承担；平台豁免通道以规则集实际配置为准）。
2. **在途开放 PR 路径重叠**：排查当前开放 PR 队列中是否有 PR 修改了相同热点、共享内核或核心脚本，明确冲突预期或推荐合入顺序（例如堆叠 PR 须先合父 PR、不删父分支，再让子 PR 变基到 `main`）。
3. **非重叠破坏性影响**：排查本 PR 新增的 CI 门禁、严格校验、数据结构变更、目录迁移或文档快速通道规则，是否会在**文件路径不重叠的情况下**突然导致大批在途社区 PR 失败。
4. **过渡窗口、迁移指引与到期清退**：
   - 若引入新的强制门禁或结构迁移，核查是否提供有界过渡白名单、清晰迁移步骤、负控验证及明确到期日（仓库现有三份有效过渡清单均按 `semantics_paths` 限域至 `2026-12-28` 并排除负控 `1856`、`2074`、`2348`：`scripts/verification/normverify_transition.json`、`scripts/verification/complete_text_transition.json`、`scripts/verification/anti_bypass_transition.json`；原 `2026-12-20` 语义架构过渡清单已按期清退）；
   - 核查新旧过渡清单是否均已登记入 `scripts/repo_rsi_digest.py` 的 `TRANSITION_WINDOW_FILES` 纳入 7 天到期预警追踪，且已过期清单是否按期清退，防止临时豁免永久化。
5. **PR 正文如实披露影响**：确认 PR 正文写明了客观、具体的**在途开放 PR 影响评估**（确无影响须说明原因，不可留空或敷衍）。
6. **根治整类问题、防止规则与脚本臃肿**：核查本 PR 新增的规则、门禁、脚本或 Skill 段落是否从根源解决了整类问题，而非针对某一次偶发情况头痛医头、脚痛医脚地打特例补丁；若与既有脚本、工作流或文档规则重叠，须核查是否同步合并或删除旧内容，防止仓库越改越臃肿（见 [Issue #3468](https://github.com/lean-cn-law/lean-cn-law/issues/3468)）。

## 审查 Skill 或 CI 自改时的防绕过纪律

- 当 PR 修改 `.agents/skills/`、`AGENTS.md` 或 `.github/workflows/ci.yml` 时，**以主干（`origin/main`）的现有规范与测试为基准**，核验本 PR 未削弱既有的安全边界、门禁或解析规则；绝不把待审 PR 自己新增的宽松条款当作免审依据。
