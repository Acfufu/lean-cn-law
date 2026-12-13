# 维护者手册

本手册面向仓库维护者与 AI 协作代理，规范 PR 分流、独立审查、人类决策沉淀、本地核验与版本发布。仓库最高原则见 [`AGENTS.md`](../AGENTS.md)，开发架构见 [`docs/developer-guide.md`](developer-guide.md)，当前进度见 [`docs/STATUS.md`](STATUS.md)。

## 一、PR 接收与分流规范

1. **Draft PR 边界原则**
   - 严禁擅自合入、关闭或强行接管仍处于 `Draft` 状态的 PR。
   - 若发现规范偏差，应在 PR 评论区一次性给出具体、可执行的修订建议（例如拆分公众报告、消除全局 `maxRecDepth` 等），等待作者将其转为 `Ready for review` 后再启动审查与协同修订。
2. **开发 PR 与公众报告严格分离、保持批量粒度与热点隔离**
   - 面向语料收录、语义建模与技术文档的常规开发 PR（改动 `corpus/`、`CnLaw/`、`scripts/`、`docs/mapping/` 等）**不得顺带撰写或改动图文公众报告**（`site/public/`）。公众科普长文应使用独立 PR 或 Issue 协同打磨，确保技术核验进度不被文字排版阻滞。
   - **按法/按章合批与零冲突隔离**：引导贡献者将同一法律、同一章节或同一专题的规则合批为一个专题 PR 或 Stacked PR（除非系证成独立法定缺陷或定向修补）；任务认领引导至 [GitHub Projects](https://github.com/orgs/lean-cn-law/projects/1) 与 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions)，不新开单条认领 Issue；专题 PR 只写自身模块与 `docs/{,en/}mapping/<dept>/` 分片，不手改全仓自动生成文件，由 `--check-topic` 离线验收并在合入后自动刷新。
3. **历史归档纯度红线**
   - 涉及增量更新时，在 `docs/findings-for-public.md`、`docs/amendment-proposals.md`、`docs/legal-mapping.md`（及对应 `docs/en/` 英文版）中的所有新增内容**必须置于最新分期标记下方**（专题映射优先写入 `docs/{,en/}mapping/<dept>/` 分片）。
   - 合入前须检查已冻结的一、二期研究与公众报告归档 HTML 对 `main` 保持零预期外差异。
4. **堆叠 PR（Stacked PR）安全合并策略**
   - 若开放中的后续 PR（如 PR #B）以先发 PR 的分支（如 PR #A）为 `base`，**先合入 PR #A 时严禁传递 `--delete-branch`**。
   - 合入 PR #A 之前，先将 PR #B 的 base 重新指向 `main`（`gh pr edit <B> --base main`），合入后在 PR #B 上合并最新 `main` 并清理无关历史提交，再推进 PR #B。
5. **外部 Fork PR 的 GitHub Actions 核准**
   - 当贡献者从外部 Fork 推送修改或维护者向可写 Fork 分支追加修订提交时，GitHub Actions 可能显示 `action_required` 待审批状态。
   - **安全铁律**：先完整审阅该 Fork PR 的代码差异（确认无恶意工作流、篡改脚本或越权行为），再通过 `gh api -X POST repos/lean-cn-law/lean-cn-law/actions/runs/<run_id>/approve` 放行执行，严禁盲目审批未读代码。

### 并行 PR 的只读合并预检

在可信的仓库根目录，用已在本地的两个提交号或引用替换示例参数。Git 需支持 `merge-tree --write-tree`、`--name-only` 和 `--no-messages`。

```sh
python scripts/preview_merge.py branch-a branch-b
```

命令打印两个提交号及 Git 报告的冲突路径。退出码 `0` 表示未报告冲突，`1` 表示有冲突，`2` 表示无法预检（如提交不存在或缺少共同历史）。先人工核对源文件和混合文件，特别是 `corpus/manifest.json`、公理审计和双语 README、STATUS 中的手写内容。仅对已确认由脚本整文件生成的常见路径提示重生成与检查命令，其他路径一律人工判断。执行提示前先审查合并后的源文件和脚本。

预检在临时裸仓库中试合，只读取本地对象，不抓取、切换分支、改动索引或工作区，也不运行待审代码。它不加载自定义合并驱动，结果可能与使用专用配置的合并不同。无冲突仍需审查差异并完成全量核验。

---

## 二、单审三维独立对抗审查

为兼顾高并发社区 PR 的迭代速度与零妥协的质量底线，实质性 PR 转为 `Ready for review` 后，统一由**一名未参与撰写的独立只读审查者（可由单个独立子智能体执行 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md) 担任）**对照目标分支审阅完整差异，在一次审查中同步覆盖以下三个维度并给出带文件/条款定位的反馈（未受影响的维度简述原因即可）。涉及 Lean 变更时，审查者须先将变更的定理与前提自动转译为平实中文的《法条—前提—结论对照表》，便于法学背景维护者快速复核。作者按反馈整改后，审查者复核整改与新增差异；实质问题全部解决后在 PR 留下审查提交哈希与 `VERDICT: CONVERGED`。

1. **法定原文忠实度、反隐藏冲突与术语相对性审查（Statutory Fidelity + No-Hiding）**
   - **反隐藏冲突与术语相对性必查**：核查作者是否通过擅自添加法定原文之外的前置条件或弱化定理结论来隐藏真实的边界真空、罚则倒挂或跨法冲突，以及是否存在 `True`、`1 = 1` 等假证明；核查同名中文法律术语（如善意、占有、亲属、重大损失等）是否按具体法律与条款限定作用域，未跨法混淆为同一全局类型。
   - 读者指出反例在实务中显然不成立时，从反例回查对应的 Lean 定义：哪一个条件来自原文，哪一个是建模时补入或省略的？结合相关司法解释、案例及其适用范围核对。修正翻译后，用原反例重跑，并选一个本来就应适用该条的场景，验证修订后的模型仍能得出应有结果。在勘误里写清哪个前提改变了结论。
   - 对照 `corpus/*.md` 逐字原文与生效日期，核查法条引用、时间边界、局部废止条款（如 `Status.repealed`）、表决组类别隔离（例如 `v.secured` 担保债权人与普通债权组隔离）与条文适用前提（如请求前提、例外条件顺序）。
   - 审查新发现时，复查作者列出的配套解释、行政法规、**部门规章、行政规范性文件与登记提交材料规范**（如市场监管总局登记规范等）及实施细则，对照生效版本、适用对象及例外逐项验证结论。已填补的情形改记为规则核验；部分回应的仅保留其余场景；存在多种可接受法学解释（文义、体系、目的等）时，使用 `CnLaw/Kernel/Interpretation.lean` 将各候选分支与法源依据分开建模，严禁仅凭单一字面分支反例宣称无条件法定漏洞。涉及既有发现的公开定性调整，按第三节提交人类维护者决定。
   - 严格区分 `legislativeDefect`（立法技术瑕疵）、`interpretiveGap`（规范解释空白）与 `constructiveLeave`（有意留白/制度阶梯），禁止把故意留白夸大为漏洞。
2. **形式化与工程严谨性审查（Formalization & Engineering）**
   - **数学与逻辑边界**：检查分支是否真无遗漏、不存在空真（vacuous truth）、`Option` 防御性 `none` 分支与零值/边界值是否均有**全称量化定理**覆盖。
   - **内核纯净度**：全库扫描零 `sorry`、零 `admit`、零 `native_decide`、零自定义 `axiom`、零全局 `maxRecDepth` 膨胀（骨架交叉引用采用分块 `allRefsOk_append` + 显式右结合括号合并）；公开定理与 `CnLaw/AxiomAudit.lean` 一一对应。
   - **文件与测试卫生**：新增脚本具备 fail-closed 错误校验与单元测试；全仓库保持 **LF (`\n`) 换行**，`lean-toolchain` 为 UTF-8 无 BOM 编码。
   - **第三阶段批量流水线专项核查**：涉及 `Norm` IR 批量编译器 PR 时，须确认“路径存在于第 1 层骨架、引文与官方原文逐字匹配、引用目标存在于索引”三道 Fail-Closed 门禁生效并输出丢弃统计；涉及案例或公开裁判文书反演校准时，须确认其仅用于纠偏法条建模与佐证实务分歧，不越界对个案判决作自动化打分。
3. **立法技术与双语站点审查（Legislative & Bilingual Site）**
   - 检查中英文文档（`docs/*.md` 与 `docs/en/*.md`）双向一致，工作算例数字在 Lean 代码、`Main.lean`、Markdown 文档与网页正文间完全吻合。
   - 检查标题层级嵌套（如专题下级小节使用 `####`）、内链与锚点无断裂，并在 `docs/audit-log.md`（及英文版）记录影响研究结论的审查与勘误；确认 `python scripts/build_site.py --check` 零误差通过。

---

## 三、人类维护者决策机制与开源生态对标

1. **哪些问题必须请示人类维护者**
   - 凡涉及**项目方向与覆盖范围调整、公开发现的法学定性（如撤销或降级一条已登记漏洞）、稳定数据接口或外部兼容性承诺、正式发版标签或论文投稿计划**的取舍，AI 代理与协作者不得擅自拍板，必须在对应 Issue 或 PR 中向人类维护者提问。
   - 提问须简明高效：用一句话说清待决事项，列出可行选项、推荐方案及其对贡献者或读者的影响；等待答复期间可先推进互不阻塞的工作。
   - **决策沉淀**：人类维护者拍板后，立即将日期、决定内容、核心理由、适用范围与讨论出处写入 [`docs/decisions.md`](decisions.md)，并同步更新受影响的指南。常规工程实现细节按既有决策自主推进即可。
2. **对标 `lexifina/lean-us-law` 与优秀开源实践**
   - 本项目自发起起即对标 [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)，并在语料版本上保持与 [`lexifina/china-law`](https://github.com/lexifina/china-law) 兼容。遇到法条建模、历史版本索引、跨法引用、缺陷数据结构（如 `results/SCHEMA.md`）或大规模 PR 治理难题时，优先调研 `lean-us-law` 及其他优秀开源形式化/计算法学项目的成熟方案。
   - 借鉴外部方案时，在提案中链接对应仓库具体提交下的文件，说明中国法或本库数据的差异，并以小样例验证可行性——同时为后续与 Lexifina 等社区的数据互通和生态对接预留清晰接口。

---

## 四、本地核验、版本发布与状态页维护

1. **禁止并发运行 `lake build`**：在 Windows/WSL 环境下切勿同时启动两个 Lake 构建进程，防止触发 Lake 文件锁冲突；统一顺序运行 `python scripts/verify.py`。
2. **保护本地未追踪工作目录**：每次执行 Git 暂存前先运行 `git status -sb`，**严禁使用 `git add -A` 或 `git add .`**；务必使用显式路径列表 `git add -- <paths...>`，避免误把本地未追踪目录（如 `xhs_promo/`）带入暂存区。
3. **换行符与 GFM 渲染**：
   - Windows 上落盘后运行 LF 规范化并确认已暂存文件 `CRLF 计数 = 0`。
   - GitHub Flavored Markdown（GFM）中原始 HTML 块（如 `<table>...</table>` 及其末尾注释标记 `<!-- contributors:end -->`）后**必须保留至少一行空行**，否则后续的 Markdown 列表（`- **开源协议**：...`）会被吞入 HTML 块而无法正常渲染。
4. **PowerShell 内联 Python 注意事项**：在 PowerShell 中避免使用双引号包裹多行 `python -c "..."`（引号易被吞并）；请统一使用单引号 Here-String 管道 `@' ... '@ | python -`。
5. **标准核验命令顺序**：
   ```sh
   python scripts/build_skeleton.py --check
   python scripts/sync_registry.py --check-topic
   python scripts/build_site.py --check-topic
   python scripts/sync_contributors.py --check
   python scripts/check_department_builds.py
   python scripts/verify.py
   ```
6. **合入后线上巡检**：合入或推送至 `main` 后，必须跟踪确认三条线上工作流全部 `success`：
   - `Verify Lean 4 Formalization & Corpus Sync`（`.github/workflows/ci.yml`）
   - `Sync Contributors Wall`（`.github/workflows/contributors.yml`）
   - `Deploy Online Technical Report to GitHub Pages`（`.github/workflows/pages.yml`）
   - 组织官网从项目仓库的 `site/` 发布；核对生产部署结果请查看[官网发布记录](https://github.com/lean-cn-law/lean-cn-law.github.io/actions/workflows/pages.yml)。

7. **维护项目状态页与语义化发版**：
   - `sync-status.yml`（`Sync Status & Generated Registries`）在每次合入 `main` 及 UTC 每小时第 17 分钟自动运行，也可手动触发。脚本依次运行 `python3 scripts/build_defect_ledger.py`、`python3 scripts/sync_registry.py --all` 与 `python3 scripts/build_site.py`，在严格白名单内（仅限 `CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`results/unified_defects_ledger.json`、`site/assets/defects_ledger.json`、`docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`、`README*.md`、`site/{,en/}index.html`、`site/{,en/}docs/dashboard.html`、`site/{,en/}defects/index.html`、`site/{,en/}research/phase-3.html`，绝不修改任何 Lean 证明源码或已冻结的一二期归档页）受控回写 `main`（带 `[skip ci]` 防循环）；若受保护分支策略拒绝直推，则自动维护单一滚动同步 PR（`bot/sync-status`）并附传补丁构件。当配置 `ORG_PAGES_DISPATCH_TOKEN` 时同步派发组织官网 `Publish community website` 工作流，否则由官网每 30 分钟定时任务自动发布。
   - 在里程碑交付、公开发现勘误或阶段发布时，更新 [`docs/STATUS.md`](STATUS.md)（及英文版 [`docs/en/STATUS.md`](en/STATUS.md)）：锚定已通过核验的 `main` 提交，按该提交的语料清单、骨架统计与公理审计刷新数字，链接在审 Issue/PR，并勾选路线图中已验收的待办。
   - 阶段发版使用 GitHub Milestone 汇集验收项，在已核验提交上打语义化标签（`v0.x.0` 标记新法域/新能力增量，`v0.x.y` 标记勘误修复）；首个正式标签与兼容性承诺由人类维护者拍板。

---

### 按日复核引用的证据缺口

在仓库根目录运行以下命令，检查《劳动合同法实施条例》第 6 条第 1 款中能逐字定位且目标可在至少一版库内原文找到的整条及款级引用。带项、目限定的引用组略过，同一款中独立出现的整条及款级引用仍纳入查询。来源 ID 来自语料清单，`--suffix` 可指定插入条的后缀。

```sh
python scripts/citation_evidence_gaps.py --source labor_contract_law_impl --article 6 --paragraph 1 --as-of 2013-07-01
```

工具以来源版本的生效日作为起点，按库内事件将引用线索比对到查询日。日期窗口包含生效日，止于终止日之前。在这个例子中，改查 `2013-06-30` 时，2007 年版第 82 条仍在库内登记的窗口内，`gaps` 为空。到 `2013-07-01`，修法事件登记了第 57、63、66、92 条的映射。第 82 条虽能在两版定位，仍需补核跨版本对应，结果为 `target_edition_unresolved`，`missing` 为 `provision_mapping`。输出也列出同款的第 47 条引用及其缺口。[来源原文](../corpus/labor_contract_law_impl.md#L23) · [修法事件](../corpus/edition_events.json)

只有旧版保留被引用的条号时，查询仍会检查旧版位置和修法映射。正文标有解析器支持的文号（例如 `（法释〔2020〕26号）`）时，按文号精确匹配语料清单。无法匹配到唯一版本的文号会作为待查线索。

- `target_edition_unresolved` 表示起点版本、起点条文或沿革映射仍需补证。查看 `missing`、`parsed_target`、`editions` 和 `events` 定位缺项与已有证据。沿修法映射找到的原文位置和版本窗口按顺序列在 `trace` 中。涉及其他规范时，`events` 也附上该路径所涉版本的事件。
- `date_evidence_missing` 表示已定位到历史版本及位置，但库内尚无该版终止日期。查看 `endpoint`、`position` 和 `effective_date`。当前版沿用已有的起始日期和明确登记的终止依据，普通条款可以没有局部废止记录。

成功时标准输出为一个 UTF-8 JSON 对象，包含查询日、带 SHA-256 的来源位置和 `gaps` 数组。每条缺口的 `status_zh` 为「待查」，`reason_zh` 给出中文原因，程序可使用 `code` 和 `missing` 判断缺项。非法日期、找不到来源位置和语料校验失败从标准错误报告，退出码为 2。命令离线运行，`--root` 可指向测试语料根目录。空数组只表示本次范围内没有报告证据缺口。版本和条号用于定位复核线索，个案适用与法律效力仍需依据原文和过渡规则判断。

## 五、贡献者墙自动化治理与规模化基建

1. **平等署名**
   - [同步脚本](../scripts/sync_contributors.py)采集主干和全部 PR 提交中能识别的作者、共同作者与提交者，包括未合入 PR。Issue、PR、正式评审、提交评论、会话评论、逐行评论、Discussion 发帖、评论和回复都计入。公开 Project #1 的卡片创建者和草稿作者也计入。仅被指派不代表本人参与。
   - 实时同步使用已登录 GitHub 凭据，看板仅匿名读取公开数据。看板不可用时保留历史署名，下一轮重试。没有直接触发同步的活动可在主干推送或每日运行时收录。离线 `--check` 核对双语 README 与[贡献者数据](../site/assets/contributors.json)是否一致。
   - 站点页脚读取同一名单，过滤机器人和明确排除的账号，按用户名排序，每位展示一次。回归测试用 `python -m unittest discover -s scripts/tests -p test_sync_contributors.py`。
2. **跨会话无缝交接**：
   - 如需关闭已解决的关联 Issue，先核对合入提交与所有承诺条文/定理已全部在 `main` 落地，并在 Issue 中用通俗准确的中文总结贡献者成果后关闭。
   - 站点研究报告与首页的覆盖统计由 `scripts/build_site.py` 中的 `compute_repo_metrics()` 直接从 `reports/skeleton_audit.json` 与 `CnLaw/AxiomAudit.lean` 实时聚合；增补新模块时，只需同步更新相关模块说明与 [`docs/audit-log.md`](audit-log.md)。

---

## 六、角色分工、高信噪比分流、RSI 治理闭环与公众报告审美红线

1. **明确区分部门 / 单法负责人（Domain Lead）与维护者（Maintainer）**
   - **部门 / 单法负责人（Domain Lead）**：负责某一法律部门或重点单行法的专题规划、按章/按专题任务拆解、在 [Project #1](https://github.com/orgs/lean-cn-law/projects/1) 主动派单（配置 `Assignees` / `Department` / `Track` / `Skill Track`）与周期跟进、月度轮换交接，以及使用 [`.agents/skills/lean-cn-law-domain-lead/SKILL.md`](../.agents/skills/lean-cn-law-domain-lead/SKILL.md) 将本部门最具价值的社区初筛成果提炼为 **1–2 页零代码《致资深法学顾问书面评审简报》**。该角色**不要求会写 Lean 4 或拥有仓库合入权限**。
   - **维护者（Maintainer）**：负责对 Ready PR 执行三维独立只读审查（[`.agents/skills/lean-cn-law-pr-review/SKILL.md`](../.agents/skills/lean-cn-law-pr-review/SKILL.md)）、审阅并核准外部 Fork CI、维护 CI 门禁与合入发版。
   - **按专业背景移交审查与 `CODEOWNERS` 反邮件轰炸原则**：[`.github/CODEOWNERS`](../.github/CODEOWNERS) 严禁设置 `*` 通配符或将仓库 Owner 挂到日常语义/文档路径以免造成邮件轰炸；Owner 仅保留在核心宪法与治理路径（`AGENTS.md`、`GOVERNANCE.md`、`LICENSE`、`docs/decisions.md`、`docs/{,en/}ROADMAP.md`、`.github/`），八大法律部门子树仅路由给主动认领的对应部门维护者。涉及实质法学口径分歧、疑难案例裁断或公开定性变更的 PR 与 Issue，仅移交给具备法学专业背景的维护者与领域专家；纯工程基建与条文清晰且通过三维审查的 PR 由工程维护者直接验证并合入。

2. **高信噪比分流纪律（自动打标与稀缺注意力保护）**
   - 依托 `.github/workflows/triage-and-label.yml`（仅用内置 `GITHUB_TOKEN`、遵循 Fork 只读安全边界），自动为新 Issue（解析 YAML 表单部门下拉项）与 PR（按修改路径）贴上 `dept:*` 与专业轨道标签（`track:lean-engineering`、`track:legal-review`、`track:cross-disciplinary`）；
   - 严守三类高信噪比人工标签边界：
     - **`needs-owner-decision`**：**仅**用于需人类 Owner 拍板的战略方向、公开定性调整、架构/接口兼容性或发布取舍，防止日常琐事淹没 Owner 决策队列；
     - **`needs-legal-review`**：精准标记需要法学专业人士介入裁断的口径分歧与待定性候选；
     - **`good-first-review`**：标记边界清晰、适合新加入法学或工程贡献者首次练手的复核条目。

3. **递归自我改进（RSI）周期治理闭环**
   - 依照[治理技能](../.agents/skills/lean-cn-law-governance-rsi/SKILL.md)运行 `python scripts/repo_rsi_digest.py --hours 168 --json-out build/first.json`。下轮同一命令、同一时间窗，输出参数换成 `--baseline build/first.json --json-out build/second.json`。本地按日期分开保存。只有原始输入快照用 `--input-json`。
   - 对新增、两次均在、离开队列的编号查原帖和实际提交。离队也可能是换标签、转 Draft。用 `python scripts/contribution_brief.py --live` 和 `python scripts/review_ledger.py --pending` 追查社区反馈。
   - 修正重复出现的瓶颈，复测上轮用例及新样本，在原卡或 PR 留下结果与下轮检查条件。确需人类决定时最多列三项，拍板后按惯例写入[决策记录](decisions.md)。

4. **公众报告与在线配图审美标准（严格对齐原站点书卷风格）**：
   - **视觉克制**：沿用 `Noto Serif SC` + `Cormorant Garamond` 书卷排版，禁止堆砌 AIGC 式大字宣传卡片；图表严禁把标题画进图片内部（标题置于正文 `<figcaption>`），严禁在图片或正文中塞入大段小字说明书（参考 [`site/figures/labor-severance-cliff.svg`](../site/figures/labor-severance-cliff.svg)）。
   - **读者友好与自信表达**：公众报告面向从未读过仓库代码的外部读者，完整讲清前因后果、不用内部代码黑话、少打牵强比喻；只展示经 Lean 4 证明且法理稳固的硬核成果，自信克制地呈现价值，不堆砌多余的防御性免责套话。

## 法学复核追踪

收到转交意见，先与本人确认可公开的文字和署名方式。把公开链接、处置理由和后续修订回传给本人。私下交流和工具备料留在台账之外，独立意见和正式采纳按[复核规范](review/README.md)核实。疑似误报要追查共享前提，复跑原例和正例，列出受影响编号、应保持不变的对照组及未决异议。

从[追踪表](../reports/national_300_semantic_audit/review-ledger.md)查候选、模型和意见。有 GitHub 访问权限时运行 `python scripts/review_ledger.py --pending`，列出 #442–449 尚未关联的评论。核对部门、条目和候选编号后，在 `results/national_300_semantic_audit/review_events.jsonl` 追加链接信息与意见摘要，保留既往记录。类型可用 `claim`（认领）、`opinion`（意见）、`objection`（异议）、`revision`（模型修订）、`decision`（复核处置）。后两者须关联经审查的 PR，并写明改变的前提和处理结果。认领或证明链接本身不决定法学定性。运行 `python scripts/review_ledger.py` 生成表格，再加 `--check` 校验。

`python scripts/repo_rsi_digest.py --hours 168` 的审查队列区分旧版本批准、合并冲突与状态未知。合入前核实最新提交、审查对话及 CI。自动分流在 CI 请求后以主干代码处理，并定期补查缺少赛道标签的 PR。用 `--triage-item 编号 --dry-run` 预览。
