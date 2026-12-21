## 变更摘要 / Summary
请站在**未看过你前序聊天的独立审查者视角**简要说明本 PR 的目标、关联来源（[Project #1 看板](https://github.com/orgs/lean-cn-law/projects/1) / Issue / Discussion）及可核验的验收边界，**勿在标题或正文中遗留私聊临时方案代号（如孤立的“方案 A / 方案 1”“刚才说的”）或未附语境的裸 `#编号`**；若本 PR 是完整解决某一开放 Issue 的最终交付，请显式写明 `Closes #<Issue编号>`（阶段性进展或长期跟踪帖请勿写 `Closes`，合入后回原 Issue 留言同步即可）；若触及高影响基建路径（`ARCHITECTURE.md`、`.github/workflows/`、`scripts/verify*`、`scripts/check_*`、`scripts/verification/`、`scripts/sync_registry.py`、`scripts/audit_high_impact_merges.py`、`CnLaw/Kernel/`、`.agents/skills/` 或目录结构调整），请一并写明**对在途开放 PR 的影响评估**与过渡/迁移说明。
Write for a cold reviewer who has **not** seen your private chat: state the goal, linked source (Project #1 / Issue / Discussion), and falsifiable acceptance boundary, and **never leave orphan chat-menu labels (such as "Option A / Plan 1" or "as discussed above") or bare `#number` references without context**. If this PR is the final delivery that fully resolves an open Issue, explicitly include `Closes #<issue>` (for partial progress or ongoing tracker issues, omit `Closes` and post a progress comment after merge). If touching high-impact infrastructure paths (`ARCHITECTURE.md`, `.github/workflows/`, `scripts/verify*`, `scripts/check_*`, `scripts/verification/`, `scripts/sync_registry.py`, `scripts/audit_high_impact_merges.py`, `CnLaw/Kernel/`, `.agents/skills/`, or layout), include an **in-flight PR impact assessment** and transition/migration plan.

<!-- 仅法律专题保留此段，其他 PR 可删除至下一节。For other PRs, remove this block up to PR Category. -->
### 全国法律专题审查导航 / National Statute Review Guide

> [!NOTE]
> **请独立审查。** 导航仅供定位。请先核对官方原文和完整变更，留意遗漏的例外、反例及其他合理解释。
>
> **Review independently.** Check the official text and full diff for exceptions, counterexamples and alternative readings.

<!-- 用中性问题说明场景，注明新增、补登记或修正。Ask a neutral question and identify new models, backfills or corrections. -->
- 核验问题 / Review question:
- 范围、版本与生效日期 / Scope, edition and effective date:
<!-- 单任务填写下行。多任务合批时改用下方索引，每张原卡一行。For one task use this line. For a batch use the index instead, one row per original card. -->
- 看板、登记分片与双语映射 / Project item, evidence shard and bilingual mappings:

**批量任务索引 / Batch task index**

| 任务与原卡 / Task and card | 场景编号 / Scenario IDs | 验收结果及证据 / Results and evidence |
| --- | --- | --- |
| A · 原卡链接 / Card link | A1, A2 | 逐项结果、分片和双语映射 / Results by scenario, shard and both mappings |
| B · 原卡链接 / Card link | B1 | 逐项结果、分片和双语映射 / Results by scenario, shard and both mappings |

<!-- 删除不适用的索引和表格。单场景可用三列，多场景每个场景一行，编号对应原卡。Remove unused sections. Use three columns for a single scenario or one row per scenario in the four-column table. Match IDs to the original cards. -->
| 官方法源 / Official source | 关键边界 / Boundary | Lean 证明 / Proof |
| --- | --- | --- |
| 法规、条款及官方链接 / Article and official link | 哪个事实改变了结果？ / Which fact changes the outcome? | 定理及行链接 / Theorem and line link |

| 官方法源 / Official source | 验证场景 / Scenario | 关键边界 / Boundary | Lean 模型与证明 / Lean model and proof |
| --- | --- | --- | --- |
| 法规、条款及官方链接 / Article and official link | A1 · 场景 / Scenario | 改变哪个事实？ / Which fact changes? | 定理及行链接 / Theorem and line link |
| 法规、条款及官方链接 / Article and official link | A2 · 场景 / Scenario | 改变哪个事实？ / Which fact changes? | 定理及行链接 / Theorem and line link |
| 法规、条款及官方链接 / Article and official link | B1 · 场景 / Scenario | 改变哪个事实？ / Which fact changes? | 定理及行链接 / Theorem and line link |

<!-- 证明链接固定到本次 HEAD 和行号。Pin proofs to the current HEAD and line. -->
**建模前提、反例与未决分歧 / Assumptions, counterexamples and open questions**

<!-- 详细核验记录可折叠，风险与未验事项保持可见。Fold long logs only. Keep risks and unverified claims visible. -->

## PR 类型 / PR Category
<!-- 可多选。请在摘要或上表中给出关键事实的原始链接和验证位置。已有证据无需重复，审查结论留给审查者。
Select all that apply. Link key claims to primary sources and checks in the summary or tables above. Avoid duplicate evidence. Leave verdicts to reviewers. -->

- [ ] 法条语义与语料 · 官方原文、版次和适用条件 / Legal models and corpus · official text, edition and conditions
- [ ] 数学证明与核验 · 目标函数、定理和适用域 / Proofs and verification · function, theorem and domain
- [ ] 法律发现与缺陷 · 可达反例及定性依据 / Legal findings · reachable example and grounds for classification
- [ ] 通用内核与架构 · 接口约束和调用方 / Kernel and architecture · contracts and callers
- [ ] 工程与自动化 · 复现步骤和回归结果 / Engineering and automation · reproduction and regression results
- [ ] 研究报告与文档 · 数据来源、口径和结论范围 / Research and docs · data, definitions and scope
- [ ] 治理与审查流程 · 适用对象、在途影响及过渡 / Governance and review · affected users, open PRs and transition

## 送审状态 / Ready-for-Review Status

> [!IMPORTANT]
> **完成本地自检后请直接以 Ready 提交**，勿顺手挂 `--draft`；如使用草稿模式开发，推送完成后必须运行 `gh pr ready` 或点击 **Ready for review**，否则按 [`AGENTS.md`](https://github.com/lean-cn-law/lean-cn-law/blob/main/AGENTS.md) 第四条第 2 款不会被自动审查或合入。
>
> Open completed PRs directly as Ready instead of passing `--draft`. If you develop in draft mode, run `gh pr ready` or click **Ready for review** after pushing; per `AGENTS.md` Art. 4.2, maintainers will not auto-review or merge Draft PRs.

- [ ] **已确认送审状态**（Ready for review）：完成本地自检后已直接以 Ready 提交，或已将草稿转为 `Ready for review`

## 批量粒度与零冲突热点隔离 / Batch Granularity & Zero-Conflict Isolation
- [ ] **按法/按章合批（Batch Granularity）**：同一部法律、同一章节或同一专题的规则已合并至本专题 PR 或清晰拆分为 Stacked PR 链（非单条微 PR 刷屏；独立缺陷证明或定向修补除外）
- [ ] **专题 PR 零冲突隔离（Topic-PR Isolation）**：新语义模块置于 `CnLaw/Semantics/<Dept>/`，双语映射写入 `docs/mapping/<dept>/` 与 `docs/en/mapping/<dept>/`，独立专题笔记置于 `docs/topics/<dept>/`；**未手改**全仓自动生成热点文件（`CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`results/unified_defects_ledger.json`、`site/assets/defects_ledger.json`、`site/assets/contributors.json`、`docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`、`README*.md` 自动同步区块、`site/{,en/}index.html`、`site/{,en/}docs/dashboard.html`、`site/{,en/}defects/index.html`、`site/{,en/}research/phase-3.html`）
- [ ] **职责分离与归档纯度（Dev vs Public & Frozen Archives）**：若为工程/形式化开发 PR，**未混入**图文公众报告（`site/public/`）；已冻结的第一、二期研究与公众报告归档 HTML 零改动

## 法条忠实度、版权合规与纯内核检查 / Fidelity, Copyright & Pure Kernel
- [ ] **版权与 DMCA 红线 / Public-Domain Corpus Only**：`corpus/` 仅收录依据《中华人民共和国著作权法》第 5 条第（一）项属于公有领域的官方规范文本（见 `NOTICE`）；**未提交**受著作权保护的商业出版专著（如《理解与适用》OCR/摘录）或第三方商业数据库文本（离线参考资料仅保留在本地 `.gitignore` 隔离的 `local_refs/`）
- [ ] **法条原文逐字核对与三类诚实定性**：所有引文逐字核对自 `corpus/` 或权威官方数据源；诚实区分立法瑕疵（`legislativeDefect`）、解释空白（`interpretiveGap`）与有意留白（`constructiveLeave`）
- [ ] **新增发现跨规范核验 / Cross-Norm Check (for new findings)**：已列明核对过的生效司法解释、行政法规、部门规章及登记规范与条款，说明已填补、部分回应或待明确场景（未查到时注明检索来源与日期）
- [ ] **纯内核与零依赖公理审计**：`CnLaw/` 与 `Main.lean` 不包含 `sorry`、`admit`、`native_decide`、自定义 `axiom` 或模块顶层 `set_option maxRecDepth`
- [ ] **UTF-8 无 BOM + LF 换行与本地两阶段核验 / Two-stage local verification**。若修改了站点渲染的文档，已运行 `python scripts/build_site.py --exclude-phase3` 同步页面。已安装 Z3 依赖，提交前运行全量核验，变更进入本地 `HEAD` 后（追加或 amend 提交后重跑）再运行增量语义架构门禁（`<base-ref>` 替换为本地比较基线提交或引用 / replace with the local comparison commit or ref）：
  - `python -m pip install -r scripts/search-requirements.txt`
  - `python scripts/verify_all.py --base "<base-ref>"`（提交前 / before committing）
  - `python scripts/check_semantics_conformance.py --base "<base-ref>"`（变更进入本地 `HEAD` 后、Ready 前，仅检查 `base..HEAD` 已提交改动 / after committing to local `HEAD` and before Ready）

---

## 独立审查入口 / Independent Review

作者准备好送审时，请[确认 PR 已转为 Ready](https://github.com/lean-cn-law/lean-cn-law/blob/main/.agents/skills/lean-cn-law-pr-repair/ready.md)。保留 Draft 时请注明剩余工作和送审条件。

When submitting for review, confirm that the PR is ready on GitHub. If it stays in draft, state what remains and when it can be reviewed.

> 本 PR 转为 `Ready for review` 后，由未参与撰写的独立审查者按 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](https://github.com/lean-cn-law/lean-cn-law/blob/main/.agents/skills/lean-cn-law-pr-review/SKILL.md) 与 [`protocol.md`](https://github.com/lean-cn-law/lean-cn-law/blob/main/.agents/skills/lean-cn-law-pr-review/protocol.md) 在 GitHub PR Review 中提交规范中文标签的「独立 PR 审查」结论（`意图对齐` / `全系统对齐` / `安全底线` + 按差异命中的专项 + 适用时的 `高影响基建`）。作者无需在 PR 正文预填审查结论。
>
> Once marked `Ready for review`, an independent non-author reviewer submits an independent PR review comment using the self-explanatory Chinese labels defined in [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](https://github.com/lean-cn-law/lean-cn-law/blob/main/.agents/skills/lean-cn-law-pr-review/SKILL.md) and [`protocol.md`](https://github.com/lean-cn-law/lean-cn-law/blob/main/.agents/skills/lean-cn-law-pr-review/protocol.md). Authors should not pre-fill audit verdicts in the PR body.
