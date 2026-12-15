# Track K — Lean 4 内核与形式化证明专项清单

> **仅当 PR 改动 `.lean`、`lakefile.toml`、`lean-toolchain` 或 `CnLawNormVerify/` 时读取本文件。**

## 逐项核查

1. **纯 Lean 4.36.0 内核纯净度**：
   - 严格对齐根目录 `lean-toolchain`（纯 Lean 4 `v4.36.0`，零 Mathlib），零 `sorry`、零 `admit`、零 `native_decide`、零自定义 `axiom`、零模块顶层 `set_option maxRecDepth`、零编译告警；
   - 全部公开定理的公理依赖严格限于 `{propext, Classical.choice, Quot.sound}`（由 `CnLaw/AxiomAudit.lean` 与 CI `verify-core` 核验）。
2. **精确算术与非空真完备性**：
   - 金额统一用整数“分”（`Nat` / `Int`），比例与份额用正分母有理数，杜绝浮点；
   - 返回 `Option` 的规则函数须 fail-closed 拦截非法输入，且 `none` 分支与零值、门槛及 ±1 临界点须具非空真的全称量化定理（避免仅靠单点算例充数）。
3. **语义架构门禁与人工判断项**：
   - 变更进入本地 `HEAD` 后须通过 `python scripts/check_semantics_conformance.py --base "<base-sha>"`（注意：该门禁仅检查 `base..HEAD` 已提交改动，不检查未提交工作区，且不接受 `--no-base`）；
   - `CnLaw/Semantics/` 普通模块不得导入 `CnLawNational.*`、`CnLawNormVerify.*` 或 `CnLaw.Generated.*.NormVerify`；新增或修改代码不得使用旧双字段 `ArticleId.mk`（`⟨n, s⟩`）、已弃用的 `ArticleKey` / `ArticleId.numbered` 或 `DatedReference`；
   - 人工核查 `@[legal_auxiliary "理由"]` 未被滥用于逃避实质法律规则绑定，`@[legal_action]` / `@[legal_non_action]` 角色分类及 `Shared.ActionVocabulary` 适配器忠实原文，未登记效力条款与混合条文未强套整法施行；
   - `scripts/**/*.lean` 属于仅允许删除式迁移的历史存量，严禁新增或改写；
   - 若 PR 在仓库有界过渡清单内，核对准确适用范围与有效期：`scripts/verification/semantics_conformance_transition.json`（25 条历史 PR，至 `2026-12-20`，仅降级旧架构诊断）与 `scripts/verification/normverify_transition.json`（107 条在途 PR，按 `semantics_paths` 限域，至 `2026-12-28`）；清单外、路径外或过期 PR 必须严格全过。
4. **NormVerify 对照与 `verify-advisory` 日志审阅**：
   - 必看 PR CI 上 `verify-advisory` 任务的摘要与日志（包含 `build_norm_verify.py` 与 `CnLawNormVerify` 对照结果），明确处理差异和缺证，绝不能因其配置了 `continue-on-error` 使总检呈绿而静默忽略；
   - 若修改了 `@[norm_projection]`、NormVerify 登记、已纳入生成基线的词义映射或其他生成输入，确认已重新生成并通过 `lake build CnLaw.Generated.NormVerify CnLawNormVerify` 与只读校验。
5. **可选强化校验**：关键边界断言可运行 `python scripts/semantic_mutation_check.py --file <Module.lean> --check-downstream` 检查抗变异强度；涉及主干或全仓同步 PR 时核验 `python scripts/sync_registry.py --check-semantics-imports`。
