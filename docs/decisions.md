# 项目决策记录

> **文档定位（中文单语 · 面向 AI Agent 与全体维护者）**：本文件主要面向 **AI Agent 与社区维护者/负责人**，统一采用**精炼中文单语**记录，无需中英双写（面向外部人类读者的 `README`、官网与公众/研究报告才保留中英双语）。
> **扁平平等共治**：本项目采用扁平共治，**所有 Maintainer、部门/单法/技术/社区负责人与 GitHub Owner 处于同等决策地位**。本文件平等提炼并沉淀全体维护者与负责人确立的长期约束性决策（绝非单人流水账）；每条写明**日期、主导/共识维护者、精炼决定、核心理由、适用范围与出处链接**，并在后续演进中及时标注取代关系、合并清理冗余条目。尚未拍板的方案留在对应 Issue、PR 或 Discussion 中讨论。

---

## 2026-12-24 · 治理架构升级第二批平台落地现状：`main-baseline` 规则集完成全面强制配置

- **主导/共识**：落实已采纳的治理架构升级第二批社区共识（[Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739)，承接 2026-12-19 两条 Teams / `CODEOWNERS` 与独立 PR 治理工作流记录）；平台配置于 `2026-12-23T21:45:23Z`（北京时间 2026-12-24 05:45:23）完成全面强制配置（规则集历史版本 `64369942` 启用 `require_code_owner_review` 与 `merge-gate` 必需检查；`SKILL.md` 初次同步见 [PR #3699](https://github.com/lean-cn-law/lean-cn-law/pull/3699)），本条目仅补录客观生效事实，不新增治理规则。
- **已生效平台配置**（GitHub 规则集 `main-baseline`，`id: 29365428`，`enforcement: active`）：
  1. **正式批准与守门团队复核**：强制启用最少 1 次正式批准（`required_approving_review_count = 1`）、`require_code_owner_review = true`（高影响路径须至少 1 位对应 `CODEOWNERS` 团队成员正式 `APPROVE`）与评审线程清零（`required_review_thread_resolution = true`）。
  2. **三项平台必需检查**：强制启用 `verify`、`verify-national` 与 `merge-gate`（贴有 `needs-legal-review`、`needs-decision` / `needs-owner-decision` 或 `do-not-merge` 阻塞标签的 PR 由平台阻止合并）。
  3. **平台豁免通道**：规则集 `bypass_actors`（需规则集写权限读取；2026-12-27 经仓库管理员权限核对）为仓库管理员（`pull_request` 通道）与授权 Integration（`always` 通道）；日常合入核对与完整现行规则集口径统一以 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md) 第 6 步为单一事实源。
- **理由 / 适用范围**：补齐 [Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739) 第二批约定在 GitHub 规则集上的客观切换留痕，并消除审查技能与双语维护者手册中残余的过期表述。适用于 `main` 分支规则集事实口径、`.agents/skills/lean-cn-law-pr-review/`、`.agents/skills/README.md` 与 `docs/{,en/}maintainer-playbook.md`。
- **出处**：[Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739)、[PR #3225](https://github.com/lean-cn-law/lean-cn-law/pull/3225)、[PR #3699](https://github.com/lean-cn-law/lean-cn-law/pull/3699)

## 2026-12-21 · 禁止「自开自认同」：共决与决策记录须有独立第三方附议

- **主导/共识**：仓库负责人提案（[PR #3545](https://github.com/lean-cn-law/lean-cn-law/pull/3545)），由未参与提案与编写的独立第三方审查者在 PR 上签认后作为共决生效
- **决定**：
  1. **在 `AGENTS.md` 第四条第 5 项写入红线**：涉及治理约定、项目方向、公开结论或兼容性承诺的取舍，不得由同一账号（含其授权 Agent）既提出提案又自行认定「已采纳」或「已达成共识」；须在 Issue、Discussion 或对应 PR 上取得未参与提案与编写的独立第三方（其他维护者、负责人或社区审查者）的明确附议并留痕，方可视为共决并写入 `docs/decisions.md` 或据此修改治理文件。
  2. **未获第三方附议不得落账**：未获独立第三方附议的提案只能停留在讨论阶段，不得以「已采纳」名义落账、修改治理文件或据以合入；审查者核对共决记录与「已采纳」声明时须确认附议记录可追溯。
- **理由 / 适用范围**：避免提案方自行认定共识，使共决记录与治理约定具备可核验的独立第三方背书，并堵住同一账号自提自决的路径。适用于 `docs/decisions.md` 各条目与治理文件中的「已采纳 / 已共决」声明；不改变合入前独立审查与平台必需检查。
- **出处**：[`AGENTS.md`](../AGENTS.md)

## 2026-12-21 · 作者送审前独立复审检查点（独立复审记录与社区独立审查分别记账）

- **主导/共识**：`@Acfufu`（[PR #3436](https://github.com/lean-cn-law/lean-cn-law/pull/3436)）提案，衔接 [Discussion #3149 跟进清单第 4 项](https://github.com/lean-cn-law/lean-cn-law/discussions/3149#discussioncomment-20550314)；采纳 `@laazy` 在 [PR #3436 评审意见](https://github.com/lean-cn-law/lean-cn-law/pull/3436#issuecomment-7882304427)中的重设计建议（衔接 [Discussion #3066](https://github.com/lean-cn-law/lean-cn-law/discussions/3066) 回放实验与 [PR #3254](https://github.com/lean-cn-law/lean-cn-law/pull/3254) 确立的共用审查判据）及 `@zaenzhang` 审校对齐；经未参与编写的独立第三方仓库负责人 `@YinkaiYu` 明确附议采纳并在此留存共决记录。
- **决定**：
  1. **在 `AGENTS.md` 第四条写入送审前独立复审检查点**：实质性变更在首次直接创建 Ready PR、把 Draft 转为 Ready 或向原 PR 分支推回实质性修订并请求复审前，作者须先完成[提交前独立复审指引](review/pre-submit-review.md)，确认独立复审记录完整且与当前差异一致；记录缺失时暂停送审，协作中仍可创建或更新 Draft。
  2. **统一审查标准并嵌入五段判据**：指引要求复审者加载目标分支现行的 `lean-cn-law-pr-review` Skill 与 [`protocol.md`](../.agents/skills/lean-cn-law-pr-review/protocol.md)「证明义务与阻塞项的完成条件」；可直接复制的调用模板嵌入五段判据——其中三段取自 [PR #3254](https://github.com/lean-cn-law/lean-cn-law/pull/3254) 确立的 `protocol.md` 判据，另两段取自上述 `@laazy` 评审意见（按目标分支生效的社区审查标准，只读复核实际差异，允许零发现；完成本次核对即可结束，不为凑问题继续搜索，修订后默认进行一轮定向复核，仍有分歧时保留证据交由社区判断）。
  3. **作者侧入口同步且与社区审查分别记账**：`lean-cn-law-formalize` 与 `lean-cn-law-pr-repair` 两条 Skill 写入逐字同一的短指令，`ready.md` 同步同一处置口径；复审记录标注为「提交前独立复审检查点」，不按社区审查输出 `VERDICT: CONVERGED`，与合入前社区独立审查分别记账、不互相替代；不新增或修改 CI Job。
- **理由 / 适用范围**：为降低社区正式评审阶段的返修率，同时控制额外返工成本——强制执行作者侧独立复审，但允许复审完成后仍存在待社区判断的分歧（保留证据交由社区判断），范围外的增强建议不阻塞送审（[Discussion #3066](https://github.com/lean-cn-law/lean-cn-law/discussions/3066) 回放实验结论）。适用于实质性变更送审前的作者侧独立复审；社区合入前独立审查的标准、职责与门禁不变。
- **出处**：[PR #3436](https://github.com/lean-cn-law/lean-cn-law/pull/3436)、[`@laazy` 评审意见](https://github.com/lean-cn-law/lean-cn-law/pull/3436#issuecomment-7882304427)、[PR #3254](https://github.com/lean-cn-law/lean-cn-law/pull/3254)、[Discussion #3149](https://github.com/lean-cn-law/lean-cn-law/discussions/3149)、[Discussion #3066](https://github.com/lean-cn-law/lean-cn-law/discussions/3066)

## 2026-12-19 · 超时静默开放 PR（含未保留草稿）6 小时维护者接力代修与改后独立复审合入机制

- **主导/共识**：`@YinkaiYu` 针对高并发社区节奏确立长期协作机制（严格界定超时门槛为**超过 6 小时**，并明确「审后协修收敛」协同口径），结合 `@zaenzhang` 与 `@Acfufu` 的审查边界校准（明确非终态 CI 不计为失败、锚定实际阻塞时间并豁免作者回复/排期、四渠道扫描保留声明并过滤机器人提醒词）全仓联动宪法、双语协作手册、官方 Agent Skills、PR 模板、协作体检与草稿提醒脚本
- **决定**：
  1. **超过 6 小时超时接力代修（不让贡献卡死在队列中）**：在日均数十至百余份 PR 的高速推进节奏下，许多通过三句话提示词入口进入的社区贡献者在完成一两次提交后不会持续守候评审通知。凡处于修改请求（`CHANGES_REQUESTED` / `VERDICT: CHANGES_REQUIRED`）、**已确认失败的必需 CI**（排除仍在排队或运行中的非终态检查）或合并冲突状态的 Ready PR，若自阻塞实际发生起**超过 6 小时**无作者新提交且无评论回复（且未声明排期），经维护者实时核实阻塞仍存在后，任意维护者及其授权 Agent 均可直接接力修复——即使原始实现较粗糙、存在证明约束缺口或语义偏差，也直接按最新标准彻底改好，避免冷冰冰关闭消耗贡献热情。
  2. **静默草稿同样适用超过 6 小时窗口，四渠道保留声明严格豁免**：对**超过 6 小时**无作者提交或评论、且在**标题、正文、标签与非机器人评论**中均未明确声明保留（如负控测试、开发中勿接管、明确前置依赖）的 `Draft` PR，经维护者核实后可直接接力补齐至当前标准，核验通过后转为 `Ready for review` 送入独立审查；凡明确标注保留或 6 小时内仍有活跃推进的 `Draft` PR 仍须严格尊重，严禁擅自转 Ready、接管或合入。自动巡检队列与草稿提醒仅作为维护者核查候选，不替代动手前的实时核实。
  3. **完整保留原作者署名与外部 Fork 安全底线**：接力代修前须先通读外部 Fork 完整 diff 排查安全与注入风险，在隔离无凭证环境中验证；原分支开启 `Allow edits by maintainers` 时，在原提交之上追加普通提交推回原分支（严禁 `force-push` 覆写原作者历史）并礼貌留言说明修改；关闭维护者编辑权限或原 Fork 已删时，新建续接 PR 并在提交说明中保留 `Co-authored-by:` 原作者署名与原 PR 链接，合入后在原 PR 致谢再关闭。
  4. **审后协修收敛与改完必审的角色分离**：维护者在审查中发现明确且可直接修复的阻塞项时，若获授权或已满足超过 6 小时超时接力条件，亦可在 PR 分支上直接协修以加速收敛；凡参与协修或接力代修写入实质代码、模型、证明或文档的维护者与 Agent，即转为本次变更的共同修改者，不得自行对该 PR 出具 `VERDICT: CONVERGED` 或跳过复审直接合入，须交由未参与本次修改的独立审查者（优先通知原审查者或另派维护者）复核最新 40 位提交收敛后立即执行审合一体合入（高影响基建明示豁免仍以 `high-impact.md` 为准）；挂有 `needs-legal-review`、`needs-owner-decision` 或 `do-not-merge` 时，维护者可先补齐工程与证明底座并整理争点对照表，实质法学定性、重大方向与解除暂停仍留给对应维护者拍板。
- **理由 / 适用范围**：匹配本仓库极快迭代速度，将偶发贡献者与首单新人的有效探索转化为高质量主干成果，同时守住纯内核严标、独立审查与原作者平等署名底线。适用于 `AGENTS.md`、`GOVERNANCE.md`、`docs/{,en/}maintainer-playbook.md`、`CONTRIBUTING*.md`、`.github/PULL_REQUEST_TEMPLATE.md`、`.agents/skills/`、`scripts/repo_rsi_digest.py` 与 `scripts/nudge_stale_drafts.py`。
- **出处**：[维护者 6 小时接力代修机制 PR #3065](https://github.com/lean-cn-law/lean-cn-law/pull/3065)

## 2026-12-19 · 根目录 `ARCHITECTURE.md` 目录契约、CI 布局适应度门禁与分期清债棘轮

- **主导/共识**：仓库架构治理提案 [Discussion #3149](https://github.com/lean-cn-law/lean-cn-law/discussions/3149)（衔接 `@crazywoola` 全仓目录审计与测试分片修复）
- **决定**：
  1. **确立顶层命名铁律与正交产物分工**：根目录仅 `lakefile.toml` 声明的 3 个 Lake Lean 库（`CnLaw/`、`CnLawNational/`、`CnLawNormVerify/`）使用 PascalCase，其余全部非库顶层目录（含统一后的小写 `tests/`）一律全小写；全仓严禁大小写折叠冲突。终局撤除顶层 `reports/`，数据、产物与文档正交收敛为 `corpus/`（不可变原文）、`data/`（手工结构化输入）、`results/`（纯机器 JSON/JSONL/CSV 与 `SCHEMA.md`）、`docs/`（一切人类可读 Markdown，按 `runbooks/`、`tooling/`、`review/`、`reports/`、`mapping/`、`topics/`、`research/`、`en/` 分子目录）与 `site/`（双语静态门户）。
  2. **新增根目录 `ARCHITECTURE.md`（中文单语，< 180 行）与零重复分工**：作为目录契约、跨层导入边界与架构不变量的唯一权威地图，纳入 `.github/CODEOWNERS`（`@lean-cn-law/governance`）、`scripts/verification/ci_scope.py` 文档白名单与高影响基建审查范围；同步精简 `docs/{,en/}developer-guide.md` 中已漂移的目录树指向它，并将 `.github/national-z3-replay.md` 迁至 `docs/runbooks/national-z3-replay.md`、4 份 `scripts/*.md` 迁至 `docs/{review,tooling}/`。
  3. **上线 CI 布局适应度门禁与只减不增单向棘轮**：新增 `scripts/verification/repo_layout.py`、`scripts/verification/repo_layout_ratchet.json` 与 `scripts/tests/test_repo_layout.py`（同时接入全量回归与 `docs_only` 快速通道），零例外拦截大小写冲突、未声明顶层条目、`.github/` 非平台文件、`scripts/` 散落 Markdown 及 `ARCHITECTURE.md` 漏列顶层目录；以路径级单向棘轮冻结 `reports/` 禁新增、`results/` 越界后缀、`data/` 生成快照、`docs/` 历史 `.lean`、`docs/{,en/}` 根目录扁平 Markdown，以及正式生产脚本读取测试样本目录（`scripts/tests/` 或 `tests/`），并相对目标分支 `HEAD^1` 的棘轮做子集比较（L11），同一 PR 新增白名单条目即失败，后续拆为独立小 PR 逐批清零。
- **理由 / 适用范围**：在多 Agent 高并发 PR 节奏下仅靠静态说明文档无法阻止目录漂移与跨平台冲突，必须将目录契约编译为确定性 CI 适应度检查，同时以单向棘轮保护 50+ 个在途 PR 与自动同步工作流不被一次性重构打断。适用于全仓目录结构、`ARCHITECTURE.md`、`scripts/verification/repo_layout.py`、`.github/workflows/ci.yml`、`.github/CODEOWNERS` 与 `.agents/skills/`。
- **出处**：[Discussion #3149](https://github.com/lean-cn-law/lean-cn-law/discussions/3149)

## 2026-12-19 · 治理架构升级第二批：GitHub Teams 分工与 CODEOWNERS 精简

- **主导/共识**：治理架构升级提案 [Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739) 经社区讨论对齐（含 Teams 名单细化）后进入第二批落地
- **决定**：
  1. **建立 16 个 GitHub Teams 承接分工**：`governance`、`maintainers`、`triage-reviewers`、`kernel-and-ci`、`site-and-docs`、`engineering`、`community-ops`、`legal-review` 与 8 个 `dept-*` 部门团队；`.github/CODEOWNERS` 只引用具备仓库 write 权限的守门组（`kernel-and-ci`、`governance`、`site-and-docs`）。
  2. **精简 `.github/CODEOWNERS` 为 Teams 路由**：核心 Lean 内核、校验脚本、工作流与 actions 路由 `@lean-cn-law/kernel-and-ci`；宪法与治理文件、`.github/` 与 `.agents/skills/` 路由 `@lean-cn-law/governance`；双语官网页路由 `@lean-cn-law/site-and-docs`（两张微信群二维码另保留社区负责人）。不再为八大法律部门语义子树、生成骨架、示例、findings、语料、`/docs/` 与 `docs/mapping/` 设置个人 Owner，日常路径改由自动打标与开放审查池承接；继续禁止全局 `*` 通配符。
- **理由 / 适用范围**：减少 CODEOWNERS 对具体个人的依赖与分配不均，高影响路径由可轮换的团队按负载均衡指派。`scripts/tests/test_triage_and_rsi.py` 与 `scripts/tests/test_repo_infra.py` 锁定新路由表，`docs/{,en/}maintainer-playbook.md` 同步更新；规则集拆分与 `require_code_owner_review` 等门禁在第二批后续 PR 另行落地（已于 2026-12-24 生效，见上方 `main-baseline` 规则集落地现状条目）。
- **出处**：[Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739)

## 2026-12-19 · 治理架构升级第二批：独立 PR 治理工作流与法学协作路由同步

- **主导/共识**：治理架构升级提案 [Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739) 第二批落地（[PR #3225](https://github.com/lean-cn-law/lean-cn-law/pull/3225)，`@Acfufu`、`@zaenzhang` 审校对齐），与上一条 GitHub Teams 分工及 `CODEOWNERS` 精简配套
- **决定**：
  1. **独立 PR 治理工作流**：部署 `.github/workflows/pr-governance.yml` 后，该工作流直接响应非草稿 PR 事件，使用内置 `GITHUB_TOKEN` 与受信任 `main` 稀疏检出完成自动标签、跨 PR 撞题预警和 `merge-gate` 提交状态刷新；`triage-and-label.yml` 不再订阅 `Verify` 的 `workflow_run`，保留 Issue 标签、定时对账、草稿提醒与项目归档（工作流改动见 [PR #3203](https://github.com/lean-cn-law/lean-cn-law/pull/3203)）。手动调度默认 `dry_run=true`，仅预览，不写入 GitHub；手动单项触发与 PR 事件共享按 PR 编号的串行分组，避免重复提醒。
  2. **`merge-gate` 与 `do-not-merge` 标签**：工作流部署后，同一提交上任一开放非草稿 PR 带有 `needs-legal-review`、`needs-owner-decision` 或新增的 `do-not-merge` 标签时，该提交的 `merge-gate` 为 `failure`；只有同一提交上所有开放非草稿 PR 均无阻塞标签且标签数据有效时才为 `success`。标签数据缺失或格式异常、当前 PR 文件列表不完整时中止处理，不写入 `success`；`do-not-merge` 用于人工暂停合入，解除前须说明依据并确认阻塞已消除。在规则集将其设为必需检查之前，`merge-gate` 只是状态信号，不阻塞合并（已于 2026-12-24 设为必需检查，见上方条目）。
  3. **三档分级合入与审查 Skill 同步**：审查入口 `.agents/skills/lean-cn-law-pr-review/SKILL.md` 及其治理、高影响专项清单同步记入正式 `APPROVE`、Auto-Merge（Squash）、阻塞标签与三档规则。规则集切换后，常规件最少 1 个正式批准，高影响路径启用 `require_code_owner_review`（至少 1 位对应团队成员批准），贴有阻塞标签的 PR 由 `merge-gate` 必需检查阻止合并；最少批准数对 `@YinkaiYu` 本人豁免，仍走 PR 与全部必需检查。规则集拆分与平台门禁在第二批后续变更另行落地，切换前由维护者按同一口径人工核对（已于 2026-12-24 生效，见上方 `main-baseline` 规则集落地现状条目）。
  4. **法学伙伴协作与 Teams 呼叫**：日常语义路径已移出 `CODEOWNERS`，需要法教义学、建模前提或实务口径判断时，在 PR 评论或关联 Issue 显式 `@` 对应部门团队（`@lean-cn-law/dept-constitutional`、`@lean-cn-law/dept-civil-commercial`、`@lean-cn-law/dept-administrative`、`@lean-cn-law/dept-economic`、`@lean-cn-law/dept-social`、`@lean-cn-law/dept-ecology`、`@lean-cn-law/dept-criminal`、`@lean-cn-law/dept-procedural`），跨部门或归属不确定时呼叫 `@lean-cn-law/legal-review`；受邀团队应及时首次回应，超过约定时间无回应时由审查者或维护者回帖跟进，不默认视为同意。
- **理由 / 适用范围**：部署前，`triage-and-label.yml` 监听 Verify 的 `workflow_run: requested` 事件，在请求运行时触发分流。部署后由 PR 事件直接触发，目标是将响应时间缩短到 10 秒级；阻塞标签在规则集切换后由平台防误合；法学协作从个人 `CODEOWNERS` 邮件改为按需呼叫，并在审查 Skill 中写明响应与跟进责任。`docs/{,en/}maintainer-playbook.md` 同步更新。
- **出处**：[Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739)、[PR #3203](https://github.com/lean-cn-law/lean-cn-law/pull/3203)、[PR #3225](https://github.com/lean-cn-law/lean-cn-law/pull/3225)

## 2026-12-19 · 第三阶段验收清单、路线图四梯队优先分流倡议与判例校准落位统一

- **主导/共识**：维护者与社区协作共识（承接 [开放 PR 积压排查与系统性清淤提案（#2465）](https://github.com/lean-cn-law/lean-cn-law/issues/2465) 中 `@Acfufu`、`@zaenzhang`、`@Sierror0908`、`@YinkaiYu` 等评议，以及 [社区方向与分工讨论（#2345）](https://github.com/lean-cn-law/lean-cn-law/discussions/2345) 与 [PR #2668](https://github.com/lean-cn-law/lean-cn-law/pull/2668) 审查共决）
- **决定**：
  1. **明确第三阶段验收清单与四梯队引导顺序**：在 `docs/{,en/}ROADMAP.md`、`CONTRIBUTING*.md` 与入口/形式化技能中统一第三阶段通往 `v1.0` 的核心里程碑验收标准，并按四梯队引导社区算力与法学力量——① 第一梯队：补齐 300 部现行全国性法律首次实质语义覆盖，并推进分部门法学复核队列（`#442`–`#449`）人工定性与已确认真瑕疵反例/修法补丁闭环；② 第二梯队：两高司法解释深度建模与指导性案例校准、1,800 款规范要件法学专家独立双标、高频部门规章与跨省市地方备案审查、逐条立法史回归；③ 第三梯队：已覆盖全国性法律的多轮深化与跨法衔接；④ 第四梯队：工程门禁与治理基础设施。
  2. **合批与工程锚定统一为倡议口径（只提醒、不限制投稿）**：对齐 `AGENTS.md` 第四条第 2 款与 `#2465` 评议共识，第三梯队「按同法同章、共享前提与可独立审阅规模合批」与「审一交一」互审均作为**倡议与柔性提醒**，不限制正常投稿，也不固定捆绑法律部数；第四梯队工程 PR 建议优先关联具体 Issue、讨论或复现瓶颈并查重，但不作为拒稿硬门槛，仅对影响在途 PR 的高影响强制规则维持有界过渡窗口要求。
  3. **统一送审草稿口径与判例校准落位**：作者送审与草稿转换统一以 [送审检查（#2681）](https://github.com/lean-cn-law/lean-cn-law/pull/2681) 及 `AGENTS.md` 第四条第 2 款为准，尊重作者明确声明保留或 6 小时内活跃推进的草稿（未声明保留且静默超过 6 小时的草稿衔接上文维护者接力机制）；同步修正 `docs/{,en/}ROADMAP.md` 过期指引，明确新指导性案例/裁判校准证明统一落位于所属 `CnLaw/Semantics/`、`CnLaw/Examples/` 或 `CnLawNormVerify/`（存量 `scripts/judgments/` 仅作删除式迁出保留）。
- **理由 / 适用范围**：把社区算力与审查吞吐聚焦到决定第三阶段完成的未决瓶颈与最稀缺的人工法学定性，同时守住平等开放的投稿门槛，并消除路线图文档与增量 CI 门禁之间的过时矛盾。适用于 `docs/{,en/}ROADMAP.md`、`CONTRIBUTING.md`、`CONTRIBUTING_EN.md` 及 `.agents/skills/lean-cn-law-{start,formalize}/SKILL.md`。
- **出处**：[Issue #2465](https://github.com/lean-cn-law/lean-cn-law/issues/2465)、[Discussion #2345](https://github.com/lean-cn-law/lean-cn-law/discussions/2345)、[PR #2668](https://github.com/lean-cn-law/lean-cn-law/pull/2668)、[PR #2681](https://github.com/lean-cn-law/lean-cn-law/pull/2681)

## 2026-12-18 · 四类零冲突分片目录、全量条文四层覆盖矩阵、跨来源复核定性联动与在途 PR 有界过渡保护

- **主导/共识**：社区维护者与并行工程架构共识（针对百余在途 PR 合并热点、全国 300 部法律逐条机器核验扩展与法学复核入账瓶颈的系统治理；按职责分由三个文件零重叠、可独立合入的并行 PR 协同落地）
- **决定**：
  1. **确立四类零冲突分片目录并隔离全局生成热点**：将全国法律逐条原文—规则机器核验（NormVerify）登记、逐条官方语料全文、深度语义建模覆盖登记与新增疑似缺陷线索统一收归按单部法律或专题隔离的四类分片目录——`scripts/norm_verify_registrations/*.json`、`corpus/national/<law_id>/source.json`、`data/semantic_coverage/*.json` 与 `data/defect_findings/*.json`；专题 PR 无需也不得手改 `CnLaw/Generated/NormVerify.lean`、`results/unified_defects_ledger.json` 等全局汇总文件（统一由合入后同步流水线自动重算），并由内核与核验工具姊妹 PR 在 `verify.py` 中对 `CnLawNormVerify` 及各法律独立生成的 `NormVerify.lean` 公开定理执行全量标准公理白名单审计。
  2. **全国 300 部法律 23,258 条现行条文四层覆盖矩阵**（由疑似缺陷分片与法学复核联动 [PR #2731](https://github.com/lean-cn-law/lean-cn-law/pull/2731) 交付）：以 `scripts/article_coverage_matrix.py` 统一盘点每一条现行有效条文在“官方全文入库校验、深度语义建模与规则密度分层、逐条原文—规则机器核验、疑似缺陷证明与人工复核”四个正交维度的真实进展，严格锚定主干已合入证据，拒绝薄壳占位冲量。
  3. **跨全部发现来源的分片法学复核定性联动**（由疑似缺陷分片与法学复核联动 [PR #2731](https://github.com/lean-cn-law/lean-cn-law/pull/2731) 交付）：打通 `docs/review/links/*.jsonl`（配合零代码网页导出与 `scripts/review_ledger.py --ingest-notes`）向 `scripts/build_review.py` 与 `scripts/build_defect_ledger.py` 的统一处置通道；凡经独立人工法学复核并采纳定性的条目，在具备纯内核形式化证明时跨全部发现来源（含 `data/defect_findings/*.json` 分片）自动晋升为已人工复核确认状态（按立法技术瑕疵、待补解释空白与立法有意留白三类定性分别记账，绝不将有意留白或解释空白混同为立法技术瑕疵），确认为模型前提偏差或误报的条目自动结案退场并单独计入已排除误报统计。
  4. **新接入全文法律对在途开放 PR 的有界过渡保护**：以 `scripts/verification/complete_text_transition.json` 为单一事实源，对首批新接入完整条文对照的 13 部非宪法法律，为快照时队列中已开出的 22 个在途社区 PR（15 个待审 Ready PR 与 7 个草稿 PR，其中公司减资回购建模 PR #2573 与核验接入 PR #2616 已率先合入主干；严格按 `semantics_paths` 冻结语义文件范围并排除负控 PR #1856、#2074、#2348 及基础设施自改 PR）设立截至 `2026-12-28` 的有界过渡保护窗口，同步登记入 `scripts/repo_rsi_digest.py` 的 7 天到期预警清单，到期自动恢复全量严格门禁并按期清退，确保社区在途贡献变基零误伤。
- **理由 / 适用范围**：彻底消除多贡献者与多智能体高并发协作下的单文件合并冲突与法学复核入账卡点，在零妥协守护公理审计与条文忠实性的同时保护在途社区贡献。适用于 `CnLawNormVerify/`、`scripts/`、`corpus/national/`、`data/defect_findings/`、`docs/review/links/` 及 CI 核验流水线。
- **出处**：[Issue #2034](https://github.com/lean-cn-law/lean-cn-law/issues/2034)、[Issue #2634](https://github.com/lean-cn-law/lean-cn-law/issues/2634)、[Discussion #2048](https://github.com/lean-cn-law/lean-cn-law/discussions/2048)、[Discussion #2345](https://github.com/lean-cn-law/lean-cn-law/discussions/2345)、[PR #2731](https://github.com/lean-cn-law/lean-cn-law/pull/2731)

## 2026-12-17 · 跨学科社区最宽松平等署名原则（恢复 Issue / Discussion / 评论全渠道纳入贡献者墙）

- **主导/共识**：`@YinkaiYu` 明确长期治理原则（回退 [PR #2358](https://github.com/lean-cn-law/lean-cn-law/pull/2358) 对贡献者墙采集范围的收窄并向 `@maix00` 同步说明）
- **决定**：
  1. **采用跨学科最宽松平等署名标准**：本社区属于法学与形式化验证深度交叉的公益开源共同体，许多仅参与法学复核、条文勘误与法理辨析的学者、律师和实务工作者并不写代码或提 PR，而是仅通过 **Issue、GitHub Discussions 或公开评论**贡献极高价值的专业判断（如此前由 Discussion 提出的“法律术语相对性”洞察）。因此，本社区不沿用常规软件工程仓库“仅认代码与 PR”的署名门槛，坚持以**最宽松的平等署名标准**尊重每一次真实人类公开参与：提交、共同作者、PR（含未合入）、PR 评审与逐行/会话评论、提交评论、**Issue 发起与评论、GitHub Discussions 发帖/评论/嵌套回复**以及公开 Project #1 卡片创建者与草稿作者，一律同等纳入贡献者墙（按用户名字母序展示，仅过滤机器人与明确排除的自动化账号）。
  2. **恢复全渠道采集与历史署名保护**：恢复 `scripts/sync_contributors.py` 对 Issue、评论与 Discussions 的完整采集逻辑及看板临时不可用时的历史署名保留机制，同步恢复 `.github/workflows/contributors.yml`、双语 `CONTRIBUTING*.md`、`docs/{,en/}maintainer-playbook.md`、站点渲染文档及单元测试，并重新同步完整贡献者名单；今后不得单方面按纯软件工程口径收窄自动署名范围。
- **理由 / 适用范围**：确保非代码型法学与跨学科贡献者获得与代码开发者完全平等的公开致谢，避免因套用常规开源工程习惯误删关键法学参与者。适用于 `scripts/sync_contributors.py`、`.github/workflows/contributors.yml`、`CONTRIBUTING*.md`、`docs/{,en/}maintainer-playbook.md`、`site/assets/contributors.json` 及双语 `README*.md`。
- **出处**：回退并取代 [PR #2358](https://github.com/lean-cn-law/lean-cn-law/pull/2358)，详见恢复与原则固化 [PR #2377](https://github.com/lean-cn-law/lean-cn-law/pull/2377)

## 2026-12-16 · 全仓人类可读性、反 AI 自造黑话体检复盘与永久 CI 防退化护栏

- **主导/共识**：仓库深度可读性专项体检与治理共识（余荫铠 `@YinkaiYu` 发起专项要求，经四批 PR 分层落实并由独立审查者逐批收敛）
- **根因复盘**：多 Agent 高频接力协作期间，由于缺乏面向首次外部读者的把关机制，出现四类系统性可读性退化：① **多 Agent 内部方言泄漏**（将“双桶/桶一/桶二”“语义扫雷”“七通道”“Part A/B”“顺位病理”“夹具/落盘/存根”等内部协作简称直接写入官网、法学复核表单与 Skills）；② **机器数据直出人类界面**（在线《疑似漏洞复核中心》95 张行政法规卡片直接展示 `Z3 边界见证：{...}` 原始 JSON，面向法学界表单暴露英文驼峰代码枚举与 `.lean` 路径）；③ **作者/历史会话中心写作**（预设读者知道 `#1999`/`#2001`/`M3.x`/`T01–T06`/`Option A` 等历史代号，或反复把底层专题规范堆砌到开发者指南正文导致新贡献者与 Agent 上下文被稀释）；④ **缺少 CI 级防退化门禁**（此前仅对首页四行进度条有黑话测试，未覆盖台账 JSON、仪表盘、表单、Skills 长度与 CommonMark 粗体渲染）。
- **决定（四层永久根治防线）**：
  1. **展示层全面去黑话与自然语言翻译（底层接口零破坏）**：保持底层 JSON 键名（`confirmed` / `candidate_to_review`）、`needs-owner-decision` 标签与历史解析兼容不变；统一在 `scripts/build_defect_ledger.py` 中将全部 10 类 Z3 求解见证确定性翻译为精确中文反例情景（区分同位阶法律与下位行政法规用语），在 `scripts/build_site.py`、`scripts/sync_registry.py`、`site/`、`docs/`、`.github/ISSUE_TEMPLATE/` 与 `.agents/skills/` 全面清理内部黑话与过时技能计数，并将 `docs/{,en/}developer-guide.md` 底层内核/NormVerify 细则无损抽离至 `docs/{,en/}corpus-and-kernel-internals.md`。非专业口语如“实锤”不列入禁用黑话，仅在正式法学界面优先采用书面表述。
  2. **写作规范与独立审查双保险**：在 `.agents/skills/lean-cn-law-clear-writing/SKILL.md` 固化“读者意识与反 AI 自造黑话红线”，并在 `.agents/skills/lean-cn-law-pr-review/tracks/{governance,publishing,semantics}.md` 将反黑话、零裸 JSON、零裸代码枚举与表单-脚本同步契约列为必查项。
  3. **确定性 CI 防退化测试（同时覆盖全量与纯文档快速 CI）**：新增 [`scripts/tests/test_human_readability.py`](../scripts/tests/test_human_readability.py) 并接入 `.github/workflows/ci.yml`（同时在 `verify-regressions` 全量回归与 `docs_only` 快速通道运行，由 `test_ci_scope.py` 锁定不可误删），持续拦截：① 台账 JSON 中的原始 JSON 字符串与内部黑话；② 官网页面、入口文档与路线图/状态页中的内部黑话与过时硬编码技能数；③ 法学复核表单与法学复核技能第四节中的英文代码枚举；④ `.agents/skills/README.md` 漏登新技能目录；⑤ 入口 `SKILL.md` 超过 160 行渐进式披露预算；⑥ 核心文档与 Skills 中的 CommonMark `**...**` 标点粘连渲染错误。
  4. **表单—分流脚本契约测试**：在 `scripts/tests/test_triage_and_rsi.py` 中直接读取 `.github/ISSUE_TEMPLATE/*.yml` 验证 `repo_rsi_digest.classify_issue()`，防止后续优化表单可读性时静默破坏自动标签分流。
  5. **私聊语境防火墙与发稿前冷读清洗闸门（2026-12-17 补充加固）**：复盘 PR 正文将私聊临时菜单代号（如孤立的“方案 A / 方案 1”）惯性带入公开文本的问题后，在 `.agents/skills/lean-cn-law-clear-writing/SKILL.md` 新增独立「私聊语境防火墙」与「外发前硬闸门」，联动 `lean-cn-law-formalize`、`lean-cn-law-pr-review`（含 `publishing`/`governance` 专项）、`lean-cn-law-start`、`.github/PULL_REQUEST_TEMPLATE.md` 与 `.agents/skills/README.md` 回放表；同步清理本文件历史标题中的孤立代号，并在 `scripts/tests/test_human_readability.py` 扩展中文孤立方案代号/会话指示词拦截、`docs/decisions.md` 标题检查及 `--check-draft` 发稿前确定性预检能力。
- **理由 / 适用范围**：确保项目在高度 AI 协同的节奏下长期保持“人类看得懂、法学界用得上、新 Agent 接得住”，从机制上根治 AI 自造黑话回潮。适用于全仓面向人类与 Agent 的文档、表单、官网生成脚本、`.agents/skills/` 与 `.github/workflows/ci.yml`。
- **出处**：[PR #2295](https://github.com/lean-cn-law/lean-cn-law/pull/2295)、[PR #2296](https://github.com/lean-cn-law/lean-cn-law/pull/2296)、[PR #2297](https://github.com/lean-cn-law/lean-cn-law/pull/2297)、[PR #2298](https://github.com/lean-cn-law/lean-cn-law/pull/2298)

## 2026-12-16 · 渐进式独立 PR 审查架构、RSI 解析兼容与文档/Skills 零重复分工

- **主导/共识**：跨模型架构评审与维护共识（Gemini 4 Neon × GPT-6.3 Astra，取代 2026-12-11 固定三轨审查条款）
- **决定**：
  1. **渐进式按需 PR 审查（2026-12-19 升级为直观中文标签）**：废除固定三轨全量核查，升级为**核心三项（意图对齐 / 全系统对齐 / 安全底线）+ 5 个正交按需专项（法律语义 / Lean 内核 / 工程与自动化 / 文档与站点 / 治理与协作）+ 独立「高影响基建」附加治理 + 可选「流程改进建议」**。审查入口（`.agents/skills/lean-cn-law-pr-review/SKILL.md`）保持短小，**只打开本次 diff 实际命中的专项清单**，避免无关长文稀释 Agent 注意力；`意图对齐` 须核验可证伪验收条件，`全系统对齐` 强制核查“仓内耦合模块及文档/Skill 同步、关联 Issue/PR/Discussion/Project 社区对象联动、多仓库兼容适配”三层对齐，证据不足时标 `未核实`（阻止收敛且不可被他人通过结论覆盖）。为落实读者意识、消除公开 PR 评论中外部读者看不懂的 `S/K/E/W/G` 单字母代号，2026-12-19 将新发审查评论标准模板统一改为纯中文标签，同时保持解析器向后兼容既有英文/单字母历史评论。
  2. **机器解析协议同步升级（兼容历史格式）**：同步升级 `scripts/repo_rsi_digest.py` 以严格解析规范中文标签及既有英文/单字母格式的独立 PR 审查评论（`审查范围`/`Scope` 严格匹配、`高影响基建`/`High-Impact` 外层联动 `is_high_impact_infra_path()` 并在文件抓取截断时保留 `High-impact audit unknown` 状态），同时向后兼容历史三轨评论（`Independent 3-Track Audit`）并修复历史格式中额外可见阻塞行被误判收敛的缺陷；移除 `.github/PULL_REQUEST_TEMPLATE.md` 中作者代填的审查结论占位块。
  3. **文档与 Skills 四层零重复分工（SSOT）与读者意识**：`AGENTS.md`/`GOVERNANCE.md` 只承载恒久准则（含第四条第 4 项“读者意识与上下文工程”）与紧凑任务路由表；代码/测试承载可执行门禁；`docs/` 承载架构参考与人类概览（精简双语 `maintainer-playbook.md` 第二节，不再与 Skill 重复抄写审查清单）；`.agents/skills/` 承载 Agent 执行流程并按需拆分子文档（`contributor-feedback-loop.md` 集中维护正反馈细则，其他技能仅留单行触发指针），同时新增 `lean-cn-law-clear-writing` 技能统一规范面向首次人类读者、GitHub 协作文本、人机对话与首次进仓 Agent 的高可读性写作。
- **理由 / 适用范围**：适应高并发、细分工仓库现状，防止“改文档被迫审法条、改协议漏改解析器”的系统割裂，并严格控制 Agent 上下文负载。适用于 `.agents/skills/`、`scripts/repo_rsi_digest.py`、`.github/PULL_REQUEST_TEMPLATE.md`、`AGENTS.md`、`GOVERNANCE.md` 与 `docs/{,en/}maintainer-playbook.md`。

## 2026-12-16 · 扁平平等共治原则（Maintainer 与负责人即共同 Owner）与内部决策日志单语定位

- **主导/共识**：社区共治共识（[PR #2290](https://github.com/lean-cn-law/lean-cn-law/pull/2290)）
- **决定**：
  1. **扁平平等共治**：正式明确每一位社区 Maintainer 以及部门法、单部法律、技术、社区等各类负责人，与 GitHub Owner 具有同等的项目治理、方向引领与决策权。任何 Maintainer、负责人及其协作 Agent 均可直接运行 `.agents/skills/lean-cn-law-governance-rsi/SKILL.md` 做全仓递归自我改进（RSI）、在专长与同行共识范围内自主拍板重要决策，并将自己与同行维护者的关键决策持续提炼沉淀进本文件（同时清理冗余条目），不再把治理与决策单点集中到某一位 Owner。
  2. **主动跨 PR 审合与社区调度**：将 Maintainer 权限核心定位为“主动审查与合并其他社区贡献者的 Ready PR（而非只审只推自己的 PR）、提出洞见、系统调度社区开发者贡献热情并加快推进路线图”，同步写入 `GOVERNANCE.md`、`docs/{,en/}maintainer-playbook.md`（第零节）与全部官方 Skills；既有的 `needs-owner-decision` 标签为兼容自动化脚本保留名称，实际指代**全体维护者与负责人共享的重大决策队列**。
  3. **内部治理文档中文单语定位**：明确仅面向真实外部人类读者的 `README`、官网门户与公开报告保持中英双语；主要面向 AI Agent 与内部维护协作的决策记录（`docs/decisions.md`）统一用精炼中文单语书写，避免重复翻译造成上下文冗余。
- **理由 / 适用范围**：消除单点 Owner 瓶颈、全面释放全体 Maintainer 与负责人的治理杠杆，并让 `docs/decisions.md` 保持精炼高信噪比，平等反映整个维护者团队的关键决策。适用于全仓治理、`.agents/skills/` 与双语协作手册。

## 2026-12-14 – 2026-12-15 · 争点级法学复核证据链、726 条实务判例反查门户与精简读者导航

- **主导/共识**：`@zaenzhang`、`@laazy`、`@crazywoola`、`@Acfufu`
- **决定**：
  1. **争点级可溯源法学复核链路**：建立按争点校验的复核记录、引文选区与修订链（`scripts/review_points.py`），从 Lean 编译结果自动采集法源—解释—模型绑定并按版本追踪复核题依赖变化，正式衔接 NormVerify 审阅对象与争点证据。
  2. **实务判例反查透明接入双语门户**：将 726 条实务判例反查结果接入官网双语《疑似漏洞复核中心》与统计入口，支持与人工复核状态、部门法、证明类型组合筛选；按问题复核页默认折叠证据，三题试点不预载判定且严格不改动题目指纹、人工结论与 Lean 源码。
  3. **面向普通读者的极简导航与法学 MCP 实测纪律**：精简双语官网导航，从日常问题直达公众/研究报告与复核线索；将商业法学检索 MCP（含威科先行、北大法宝、聚法等）的计费预检、参数陷阱与案号幻觉防护固化为 `.agents/skills/lean-cn-law-legal-review/legal-mcp-probe.md`；在民商法开展按条组织模块与中文注释迁移试点。
- **理由 / 适用范围**：让法学复核颗粒度精确到单个争点与版本、用公开实务判例反查辅助而非替代人工定性，同时降低外部读者与法学专家的使用门槛。适用于 `docs/review/`、`site/`、`scripts/review_*.py` 与 `.agents/skills/lean-cn-law-legal-review/`。
- **出处**：[PR #1995](https://github.com/lean-cn-law/lean-cn-law/pull/1995)、[PR #1918](https://github.com/lean-cn-law/lean-cn-law/pull/1918)、[PR #1924](https://github.com/lean-cn-law/lean-cn-law/pull/1924)、[PR #2148](https://github.com/lean-cn-law/lean-cn-law/pull/2148)、[PR #2106](https://github.com/lean-cn-law/lean-cn-law/pull/2106)、[PR #2175](https://github.com/lean-cn-law/lean-cn-law/pull/2175)、[PR #2067](https://github.com/lean-cn-law/lean-cn-law/pull/2067)、[PR #2251](https://github.com/lean-cn-law/lean-cn-law/pull/2251)

## 2026-12-14 – 2026-12-15 · 语义验证抗变异闭环、离线复验与通用阶梯断崖内核

- **主导/共识**：`@Charlie-Wang-03`、`@Sierror0908`、`@laazy`、`@crazywoola`
- **决定**：
  1. **语义变异回放与离线复验**：对语义证明变异测试中存活的 32 组变异开展系统回放分类（严格区分真实行为差异、域外变化与全称等价），并为语义 Agent 引入断点恢复、留出评测集、逆向定理合成与基于 Lean 反例的离线修复复验。
  2. **通用超额累进税率、阶梯罚则与算术断崖核验内核**：将跨法反复出现的分段累进税率、阶梯罚款与算术断崖判定抽离为可复用的纯内核原语，避免各部门法重复手写脆弱分段公式。
- **理由 / 适用范围**：从单次证明升级为可检验、抗退化的工程验证闭环，并沉淀跨法高复用算术内核。适用于 `CnLaw/Kernel/`、语义验证与变异测试脚本。
- **出处**：[PR #1867](https://github.com/lean-cn-law/lean-cn-law/pull/1867)、[PR #1915](https://github.com/lean-cn-law/lean-cn-law/pull/1915)、[PR #1919](https://github.com/lean-cn-law/lean-cn-law/pull/1919)、[PR #2093](https://github.com/lean-cn-law/lean-cn-law/pull/2093)、[PR #1768](https://github.com/lean-cn-law/lean-cn-law/pull/1768)

## 2026-12-14 · CI 四分片并行回归、纯文档快速核验与贡献者墙批量同步

- **主导/共识**：`@maix00`、`@crazywoola`
- **决定**：
  1. **CI 并行与按需分流**：将回归验证拆分为四路并行分片并保留完整门禁；同一 PR 推送新提交时自动取消旧运行；当且仅当合并结果全部改动命中文档白名单（`scripts/verification/ci_scope.py`）时，跳过 Lean 工具链与编译，仅执行注册表、映射、账本、站点本地链接、Z3、贡献者墙与文档回归检查。
  2. **站点增量构建与贡献者墙定时批处理**：站点构建仅写入实际变化文件，`sync-status.yml` 先 `--tracked-only` 刷新受控文件再做全站本地链接校验；贡献者墙同步改为定时批处理（每小时第 7、37 分钟，移除高频事件触发），消除高频合并下的 GitHub Actions 并发拥堵。
- **理由 / 适用范围**：在日均百余 PR 的高并发节奏下显著压缩 CI 排队与重复算力浪费，同时守住所有确定性门禁。适用于 `.github/workflows/{ci,contributors,sync-status,pages}.yml` 与 `scripts/verification/ci_scope.py`。
- **出处**：[PR #2072](https://github.com/lean-cn-law/lean-cn-law/pull/2072)、[PR #1852](https://github.com/lean-cn-law/lean-cn-law/pull/1852)

## 2026-12-14 · 高影响仓库基建变更的治理对称原则

- **主导/共识**：维护者治理复盘（`@YinkaiYu` 确认并记录于 `docs/maintainer-playbook.md`）
- **决定**：凡修改全仓级 CI 与工作流（`.github/workflows/`）、核心校验门禁脚本（`scripts/verify*`、`scripts/check_*`、`scripts/sync_registry.py`）、仓库目录架构、核心内核（`CnLaw/Kernel/`）或官方 Agent Skills（`.agents/skills/`）的 PR，合入前必须满足两项对称约束：
  1. 至少获得 1 名非作者独立审查者的复核确认（`VERDICT: CONVERGED`），禁止任何维护者或 Owner 零审查直接自合；
  2. 在 PR 说明中明确列出对在途开放 PR 的影响评估，引入破坏性校验或结构迁移时须提供过渡窗口或迁移指引（如 `#2001`）。
  - **紧急维护豁免**：`@YinkaiYu` 在紧急维护或直接统筹维护场景下豁免“等待非作者复核”强制约束，但在变更影响在途 PR 时仍须写明影响说明。
- **理由 / 适用范围**：防止未经复核的全局门禁或结构变动一次性阻塞大批在途社区 PR。适用于全仓所有高影响基建 PR 审查与合入。
- **出处**：[PR #1999](https://github.com/lean-cn-law/lean-cn-law/pull/1999)、[PR #2001](https://github.com/lean-cn-law/lean-cn-law/pull/2001)、[`docs/maintainer-playbook.md`](maintainer-playbook.md)

## 2026-12-13 – 2026-12-14 · 法源—解释—模型统一架构、版本效力绑定与条文身份显式构造门禁

- **主导/共识**：`@maix00`（配合 `#2001` 过渡窗口协同落地）
- **决定**：
  1. **增量语义架构门禁**：所有新增或修改的 `CnLaw/Semantics/` 文件必须显式通过 `@[legal_model]` / `LegalModel` 建立“法源—解释—模型”绑定并纳入 NormVerify 独立对照，未修改的历史存量按迁移债务报告逐步演进，不搞一刀切。
  2. **统一版本、效力与条文身份原语**：统一使用 `Edition.Family`、`LegalModel.Versioned` 与 `LegalModel.validity` 绑定版本与时空效力，统一 `ArticleId`（普通条号、`inserted` 增设号、`dotted` 点号与 `body` 无编号正文）并禁止新增代码使用已弃用的双字段构造与 `ArticleKey`。
- **理由 / 适用范围**：以编译期确定性元数据杜绝“只写注释不绑定法源、同法复制版本函数、静默吞掉条款边界”等形式化漂移。适用于全部新增与修改的 `CnLaw/Semantics/` 模块及 `scripts/check_semantics_conformance.py`。
- **出处**：[PR #1847](https://github.com/lean-cn-law/lean-cn-law/pull/1847)、[PR #1864](https://github.com/lean-cn-law/lean-cn-law/pull/1864)、[PR #2049](https://github.com/lean-cn-law/lean-cn-law/pull/2049)、[PR #2073](https://github.com/lean-cn-law/lean-cn-law/pull/2073)、[PR #2001](https://github.com/lean-cn-law/lean-cn-law/pull/2001)

## 2026-12-13 · 深度语义覆盖进度条准入红线（仅计实质多要件模型，防范古德哈特定律）

- **主导/共识**：`@YinkaiYu` 结合 [PR #1755](https://github.com/lean-cn-law/lean-cn-law/pull/1755) 社区讨论确认
- **决定**：首页与仪表盘的全国性法律深度语义建模进度条（`data/semantic_coverage/`）**仅统计具备实质多要件或完整条文逻辑的深度 Lean 4 模型**，绝不将单句定额罚款模板或薄壳占位文件计入主进度条；批量单条数值校验（如 `#1771`）作为独立辅助核验子轨归档，待升级为实质建模后再计入主进度条。
- **理由 / 适用范围**：防范为了拉高覆盖百分比而批量刷薄壳模板的古德哈特定律失真，守住项目学术与实务公信力。适用于 `data/semantic_coverage/`、`scripts/semantic_coverage.py` 与专题 PR 审查。
- **出处**：[PR #1752](https://github.com/lean-cn-law/lean-cn-law/pull/1752)、[PR #1755](https://github.com/lean-cn-law/lean-cn-law/pull/1755)、[PR #1771](https://github.com/lean-cn-law/lean-cn-law/pull/1771)

## 2026-12-13 · V2 治理架构：双桶缺陷账本、反隐藏冲突、术语相对性、防轰炸 CODEOWNERS、官方 Skills 与生态集成

- **主导/共识**：社区讨论与维护团队共识（含 `@yuhaodi11-maker`、`#1616`、`#1463`、`#1685` 等）
- **决定**：
  1. **统一复核清单（底层曾称“双桶缺陷账本”）**：将全仓多来源自动化排查的缺陷产出统一归口为两个清晰状态——**已人工复核确认** vs. **机器筛出待人工复核**（底层 JSON 保留 `confirmed` / `candidate_to_review` 键名兼容，对外文档与界面统一采用直观中文状态名）；路线图清晰区分“基础形式化与全网体检（第 0–2 层）”与“逐条深度形式化（第 3 层）”，按全国人大官方八大法律部门对齐。
  2. **反隐藏冲突铁律与法律术语相对性**：写入 `AGENTS.md`——严禁通过添加原文之外的前置条件静默隐藏冲突，须忠实建模并证明反例或解释分歧；同名异义中文法律术语（致谢余昊迪洞察）须按具体法律与条款限定作用域，严禁强行共用全局类型。
  3. **`CODEOWNERS` 反轰炸与高信噪比自动分流**：严禁设置全局 `*` 通配符或把单个 Owner 挂到日常语义/文档路径；上线 Fork 安全的 `.github/workflows/triage-and-label.yml` 自动打 `dept:*` / `track:*` 标签。
  4. **六模块官方 Agent Skills 套件与兼容开源生态深融**：发布 `.agents/skills/` 与统一三句话入口；明确区分 Domain Lead（统筹派单、资深顾问零代码简报）与 Maintainer（审查合并与共治）；在严格核验 MIT / Apache-2.0 协议且零复制无协议仓库的前提下，兼容重构国内优秀中文形式化法学模块并保留完整 `NOTICE` 归属。
- **理由 / 适用范围**：建立可扩展、低噪音、学术严谨的多人多智能体协作基础设施。适用于全仓治理、`.agents/skills/`、`.github/CODEOWNERS` 与生态合作。
- **出处**：[Discussion #1616](https://github.com/lean-cn-law/lean-cn-law/discussions/1616)、[Discussion #1463](https://github.com/lean-cn-law/lean-cn-law/discussions/1463)、[Issue #1685](https://github.com/lean-cn-law/lean-cn-law/issues/1685)、[`AGENTS.md`](../AGENTS.md)

## 2026-12-12 · 三层使命评估、独立 `CnLawNational` 库、零冲突专题 PR 与证据版权红线

- **主导/共识**：社区维护团队共识（三层使命框架采纳 `@alexfanzong` 建议）
- **决定**：
  1. **三层使命与主仓/衍生仓分离**：第一层（近期）聚焦法条缺陷排查与修法事前压力测试；第二层（中期）沉淀面向法律 AI 的零幻觉确定性规则内核；第三层（第四阶段）面向律师与公众的实用工具、MCP、合同/诉讼推演与 Skills 统一在 `lean-cn-law` 组织下**独立衍生仓库**孵化，保持主仓纯粹与学术中立。
  2. **证据三层分层、版权防火墙与编码约定**：核心建模严锚官方公有领域规范文本；指导性案例与裁判文书仅作垂直实务校准（不替法官打分）；受版权保护的商业出版专著与商业数据库文本严禁入库（仅限本地 `.gitignore` 隔离的 `local_refs/`）。Lean 标识符统一 ASCII 英文，`Norm` IR 实质规则字段 100% 保留原文中文。
  3. **独立 `CnLawNational` Lake 库与零冲突专题 PR 隔离**：将全国 300 部法律 Layer-1 骨架与 Layer-2 `Norm` IR 置于独立 Lake 库 `CnLawNational` 并由并行 `verify-national` 核验，避免拖慢日常 `CnLaw/` 开发；专题 PR 仅改自身模块与 `docs/{,en/}mapping/<dept>/` 分片，严禁手改全局自动生成热点（由合入后 `sync-status.yml` 统一刷新），认领统一走 Project #1 与 Discussions（禁止单条认领 Issue），按法/按章合批提交。
  4. **按专业背景移交审查与公众报告极简审美**：实质法学口径分歧移交具备法学背景的维护者与领域专家；公众报告与站点遵循极简书卷排版（禁用 AIGC 宣传卡片、禁将图题画进图内、零代码黑话）。
- **理由 / 适用范围**：防止目标漂移、版权风险与高并发合并冲突，支撑大规模社区并行协作。适用于全仓架构、`lakefile.toml`、`GOVERNANCE.md` 与 `CONTRIBUTING*.md`。
- **出处**：[PR #318](https://github.com/lean-cn-law/lean-cn-law/pull/318)、[PR #465](https://github.com/lean-cn-law/lean-cn-law/pull/465)、[PR #487](https://github.com/lean-cn-law/lean-cn-law/pull/487)、[PR #600](https://github.com/lean-cn-law/lean-cn-law/pull/600)、[PR #1503](https://github.com/lean-cn-law/lean-cn-law/pull/1503)、[PR #1520](https://github.com/lean-cn-law/lean-cn-law/pull/1520)

## 2026-12-11 / 2026-12-13 · 社区组织迁移与官方域名 `lean-cn-law.com`

- **主导/共识**：仓库迁移与域名运维确立（2026-12-13 启用自定义域名取代 2026-12-11 默认 `github.io` 入口）
- **决定**：将仓库迁入同名 `lean-cn-law` GitHub 组织共治，并以 [`https://lean-cn-law.com/`](https://lean-cn-law.com/) 作为社区双语官网唯一正式入口（旧 `lean-cn-law.github.io` 与 `www.lean-cn-law.com` 均 301 重定向并强制 HTTPS），已封存的一、二期归档快照保持原貌不变。
- **理由 / 适用范围**：便于社区共享品牌、法学界引用与外部传播。适用于组织官网、DNS 与仓库元数据。

## 2026-12-11 · 奠基机制：单审三维独立审查、多解释内核、四层批量流水线与 v0.2.0 归档冻结

- **主导/共识**：项目启动期核心维护与社区法学复核共识（含 `@Penryn-wu` 等复核建议）
- **决定**：
  1. **单审三维独立审查**（已由 2026-12-16 渐进式独立 PR 审查取代）：项目启动期确立由一名非作者独立只读审查者同步覆盖“法条忠实度 + 形式化工程严谨性 + 立法技术与双语表达”三维，收敛至 `VERDICT: CONVERGED` 后合入。
  2. **法学复核勘误原则与多解释语义内核**：模型反例须注明条文版本、解释与事实前提；若司法解释、行政规范性文件或登记规范（如国市监注发〔2026〕5号）已回应或存在多重合法解释，须使用 `CnLaw/Kernel/Interpretation.lean` 并列建模，并将未证实无条件缺陷的条目（如《公司法》`98879a7ec5f6`、劳动合同续订旧口径、破产普通欠薪 `5a5903d5a125`）移出已确认缺陷统计、保留对照定理并写明勘误出处。
  3. **第三阶段四层批量流水线与分步收录**：第三阶段升级为“语料镜像—确定性骨架—带三道防幻觉门禁的 `Norm` IR 与 Z3 搜索—漏斗式精证与案例校准”四层流水线；部门规章与地方规则允许“先收语料核结构、再补实质语义证明”两步并行推进（首批试点如《受益所有人信息管理办法》及 `#223`/`#230` 线索）。
  4. **历史归档不可篡改（`v0.1` / `v0.2.0` 冻结）**：封存第一、二期公开与研究报告归档 HTML，后续增量统一写入分片目录与 `<!-- phase:v0.3 -->` 分区。
- **理由 / 适用范围**：确立项目的质量底线、学术诚实标准与可复现归档边界。适用于全仓审查流程、内核与历史归档。
- **出处**：[PR #30](https://github.com/lean-cn-law/lean-cn-law/pull/30)、[PR #35](https://github.com/lean-cn-law/lean-cn-law/pull/35)、[PR #139](https://github.com/lean-cn-law/lean-cn-law/pull/139)、[Issue #19](https://github.com/lean-cn-law/lean-cn-law/issues/19)、[Issue #27](https://github.com/lean-cn-law/lean-cn-law/issues/27)、[Issue #160](https://github.com/lean-cn-law/lean-cn-law/issues/160)、[Issue #169](https://github.com/lean-cn-law/lean-cn-law/issues/169)、[Issue #239](https://github.com/lean-cn-law/lean-cn-law/issues/239)
