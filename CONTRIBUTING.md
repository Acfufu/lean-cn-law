# 参与贡献指南（Contributing to LEAN-CHINA-LAW）

欢迎法学研究者、立法工作者、法官、律师、法学院师生、财税与人力从业者、Lean 4 / 软件工程师以及关注公共法学的读者共同参与。项目由社区**平等共建**——用 GitHub 账号留一条评论、回复一则讨论、创建公开任务卡、提交代码或参与评审，都同等计入[贡献者墙](README.md#contributors)（按账号去重并按字母排序，详见[同步范围](docs/maintainer-playbook.md)）。完成有效贡献后，也可致信 [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com) 申领官方电子证书（来信请附上贡献链接或 GitHub 账号，并**写明希望印在证书上的署名**——真实姓名、中英文名或常用网名均可）；如果还没给仓库点过 Star，也欢迎顺手为 [`lean-cn-law/lean-cn-law`](https://github.com/lean-cn-law/lean-cn-law) 点亮一颗 ★ 并加入[社区微信群](https://lean-cn-law.com/wechat/)或 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions) 与大家多多交流。

---

## 一、如何参与法学复核与线索提交

**不需要会写代码，没有 GitHub 账号也可以参与。** 法律形式化最稀缺的是法教义学判断与实务把关：打开[按问题复核](https://lean-cn-law.com/review.html)搜索熟悉的法律，点「进入核对」，写下一句“这里漏了一个例外，换成这种情形，结果就变了”，再点「复制给协作者」发给邀请人或[社区邮箱](mailto:hello@lean-cn-law.com)即可。是否公开、如何署名完全由您决定；如果手头已有法学 AI、MCP 或知识库，也可以让助手先[批量备料](docs/review/README.md)，再由您逐题判断。

也可以直接对助手口述：“我做劳动争议。给我一个场景和相关原文，只问一个值得我判断的点；我口述后，请复述我的意见会怎样改变结论。”协作者可按您确认的范围代为转述，并把公开链接与后续处理结果带回给您（私下交流不会自动出现在 GitHub 贡献者墙）。

可委托自己的 Agent [认领实务案例检索](docs/review/practice.md)，为待核线索寻找真实裁判与反例。检索结果交独立复核。

### 提交法学复核意见

社区法学复核**完全平等，不设任何人工等级或头衔区分**，一律以官方规范依据与法理说理为准。所有去重后的漏洞与线索统一归口于在线 [**《疑似漏洞复核中心》**](https://lean-cn-law.com/defects/index.html)（实时覆盖矩阵见 [**详细进度仪表盘**](https://lean-cn-law.com/docs/dashboard.html)），按复核进度分为两类：

- **复查已有结论**：审阅 [`docs/findings-for-public.md`](docs/findings-for-public.md) 与 [`docs/amendment-proposals.md`](docs/amendment-proposals.md)，对已定性结论作对抗复核，检查是否遗漏新近生效的司法解释、部门规章或指导性案例；
- **核对机器初筛的线索**：直接打开在线 [**《疑似漏洞复核中心》**](https://lean-cn-law.com/defects/index.html) 按八大法律部门与“是否已附 Lean 4 数学证明”一键筛选，或前往长期维护的 [**`legal-review` 队列**](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Alegal-review) 与 [**`needs-legal-review` 队列**](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Aneeds-legal-review)（含 [全国 300 部法律条文语义初筛分册总览](reports/national_300_semantic_audit/README.md) 与 [全国法律数值与边界自动排查报告](reports/national_300_z3_audit.md)）。

下面任意一点都值得单独反馈。
1. **语境与解释核查**：是否已有现行司法解释、行政法规、部门规章、登记规范或指导性案例填补或澄清该情形？
2. **三类性质判断**：这条线索属于真正的**立法技术瑕疵**（如罚则倒挂、数值断崖、程序死锁）、**待补解释空白**（有待司法或行政解释明确），还是立法者有意保留给法官衡平的**立法有意留白**？
3. **修法建议把关**：若已有修法建议草案，是否符合我国立法技术规范、是否存在实务副作用？

如果发现模型漏掉了条件，直接在原帖写下“原来的前提、我补充的依据、结论会怎样变”。附上题目编号或链接，方便后续核对[处理进展](https://lean-cn-law.com/review.html)。

### 使用 AI 助手参与共建

将下方三句话直接发给支持读取仓库的 AI 助手（如 **Claude Code、Codex、Cursor、Antigravity、OpenCode、WorkBuddy、千问、DeepSeek、豆包** 等）即可开工。**不懂法律、不会编程也可以原样发送**；如已有明确方向，可顺手补充一句“我做劳动争议，只想判断一个实务问题”或“我想帮忙跟进社区讨论”：

<!-- copy-line-prompt -->
```text
请读 https://github.com/lean-cn-law/lean-cn-law 最新 main 的 AGENTS.md 和 .agents/skills/lean-cn-law-start/SKILL.md。
结合路线图和社区进展，查重后直接做完并验证一个有价值的专题，只有部分材料也请先交付能核对的结果。
需要我判断时再问，代我公开发布前先确认。
```

仓库内置的[官方 Agent Skills 套件](.agents/skills/README.md)会按您的目标自动分工：能运行代码的助手会查重、按专题实现并完成本地核验；仅用浏览器也可直接从[抽三题试试](https://lean-cn-law.com/pilot.html)或[按问题复核](https://lean-cn-law.com/review.html)入手，指出一处会改变判断的条件（浏览器草稿保存在本地，点题目里的反馈链接即可公开留言）。

如果您关注某条[社区讨论](https://github.com/lean-cn-law/lean-cn-law/discussions)，直接贴上链接即可：助手会核对原帖回复、[看板卡片](https://github.com/orgs/lean-cn-law/projects/1)与关联 PR，补齐缺失证据并整理复现结果或可直接发布的回复草稿，无需先认领整个部门。

### 网页表单快速提交线索

- **提交疑似法条漏洞或算例冲突**：打开 [「法律漏洞线索表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=defect_lead.yml)，写清**条文原文 + 触发算例 + 实务影响 + 修改建议**（真实案例务必脱敏）。
- **对仓库既有结论作对抗复核**：审阅 [`docs/findings-for-public.md`](docs/findings-for-public.md) 与 [`docs/amendment-proposals.md`](docs/amendment-proposals.md)，通过 [「法学复核表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal_review.yml) 指正误报或补充司法解释依据。
- **提名整部法规或专题验证赛道**：通过 [「法规与专题赛道表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=statute_track.yml) 发起整部法规、跨省地方规则对照或司法解释专题。

---

## 二、社区协作规则（适用于所有贡献者）

为了在大规模并行共建下保持零合并冲突、高审查效率与学术合规，所有贡献者统一遵循以下五项长期约定（详见 [`AGENTS.md`](AGENTS.md) 与 [`GOVERNANCE.md`](GOVERNANCE.md)）：

1. **讨论用 Discussions，认领用 Projects（禁止单条认领 Issue）**
   - 架构设计、建模范式探讨与法理辩论统一前往 [**GitHub Discussions**](https://github.com/lean-cn-law/lean-cn-law/discussions)；
   - 任务认领、排期与审查流转统一使用 [**GitHub Projects 认领看板**](https://github.com/orgs/lean-cn-law/projects/1)，**请勿为单个法条开设“认领 Issue”**，避免淹没真正的缺陷线索与法学复核入口；
   - **命令行快速认领与同步（GitHub Projects CLI）**：先确认 `gh auth refresh -h github.com -s project` 权限并用 `gh project item-list 1 --owner lean-cn-law --limit 1000 --format json` 查重，优先复用现有卡片；无对应卡片时通过 `addProjectV2DraftIssue` 创建看板草稿（不开仓库 Issue）并设置 `Track`/`Skill Track`/`Department`/`Status`；提交 PR 后请记得把 PR 链接与最新状态回填进草稿卡标题与正文（将 PR 转为 `Ready for review` 不会自动改变草稿卡类型或填充原生 Linked PR 列）。完整可分步执行的命令清单见[开发指南](docs/developer-guide.md)「GitHub Projects CLI」一节；
   - 实时进度与覆盖指标请查阅自动同步的 [`docs/STATUS.md`](docs/STATUS.md)，长期战略与赛道清单见 [`docs/ROADMAP.md`](docs/ROADMAP.md)。
2. **按法/按章合批 PR（或 Stacked PR）**
   - 同一部法律、同一章节或同一业务专题的多条规则，应当合并为 **1 个聚焦的专题 PR**，或拆分为清晰的 **Stacked PR 链**；
   - 除证成独立法定漏洞或修复定向缺陷外，避免连续提交大量“单条法条”微 PR，降低审查负担与合并排队延迟。
3. **专题 PR 零冲突隔离（严禁手改全局自动生成文件）**
   - 专题 PR 只需提交自身的 `CnLaw/Semantics/<Dept>/...` 模块、双语分片映射（`docs/mapping/<dept>/` 与 `docs/en/mapping/<dept>/`）以及按需放置的专题笔记（`docs/topics/<dept>/` 与 `docs/en/topics/<dept>/`）；
   - **严禁在专题 PR 中手改全局自动生成热点文件**：`CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`results/unified_defects_ledger.json`、`site/assets/defects_ledger.json`、`docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`、`README*.md` 的自动同步区块、`site/{,en/}index.html`、`site/{,en/}docs/dashboard.html`、`site/{,en/}defects/index.html` 与 `site/{,en/}research/phase-3.html`——这些文件由合入 `main` 后的自动化流水线统一刷新。
4. **严格遵守著作权与 DMCA 防火墙**
   - `corpus/` 目录仅允许收录依据《中华人民共和国著作权法》第五条第（一）项属于公有领域的中国官方成文法、行政法规、司法解释及官方公开文本（详见 [`NOTICE`](NOTICE)）；
   - **严禁上传商业出版法学专著、教科书、商业《理解与适用》丛书扫描件/OCR 或第三方商业数据库抓取文本**；线下背景研读资料统一存放于已被 `.gitignore` 隔离的本地 `local_refs/` 目录，提交到 GitHub 的内容仅限原创 Lean 4 模型、原创法学分析与官方公有领域引文。
5. **工程开发 PR 与公众科普报告分离**
   - 常规形式化建模、语料收录与工具链 PR 不得混入图文公众报告（`site/public/`）；历史已冻结的一、二期研究报告与公众报告归档 HTML 严禁改动。

### 按专题推进全国法律建模与证据登记

每部法律只计一次。补充例外、梳理法律间的衔接和纠正已有模型，与首次建模同样重要。欢迎在[社区分工讨论](https://github.com/lean-cn-law/lean-cn-law/discussions/1735)找搭档。

1. **挑一个问题。** 运行 `python scripts/semantic_coverage.py --uncovered --department Economic` 查经济法中尚无专题登记的法律，去掉部门参数可查全国。先在源码、[开放 PR](https://github.com/lean-cn-law/lean-cn-law/pulls) 和 [Project #1](https://github.com/orgs/lean-cn-law/projects/1) 查重。已有成果可以补登记。新工作按章或专题共用一张 `Statute Batch` 卡，写明适用场景、关联条款、分工和验收边界。
2. **一起核对。** 熟悉法律的伙伴可直接在卡片关联的 PR 上说明适用版本、条件、例外，以及改变哪个事实会怎样改变结论。建模者把这些判断写入双语映射，证明可执行规则的全称性质，并用从法源独立推得的[临界结果](https://github.com/lean-cn-law/lean-cn-law/discussions/1739)检验模型。
3. **登记并送审。** 在 `data/semantic_coverage/<topic>.json` 单独提交 JSON 数组。每条用 `law_id`、`article`（字符串）、`module`、`theorem` 指向全国目录条文、完整模块名及该模块的公开定理。运行 `python scripts/semantic_coverage.py` 核查，PR 的 CI 摘要会区分首次登记与已有法律新增条号。审查者逐项核对法律后果和证明。仅收录文本、校验条号或给同一通用结论换名均不计入。合入后把 PR 链接和待复核问题回填到原卡。

---

## 三、Lean 4 / Python 开发与 Pull Request 核验规范

1. **法条忠实度与形式化质量要求**
   - **逐字核对原文**：所有新增或修订条文引用必须以 `corpus/` 与国家官方数据库原文为准，禁止编造或删改。
   - **配套规范检索**：提交新发现时，写明核对过的生效司法解释、行政法规、部门规章及登记规范与对应条款，说明已解决、部分回应或尚未回应的具体场景；未查到适用条款时注明检索来源与日期。
   - **精确算术表达**：金额统一使用整数“分”（`Nat`），比例/继承份额采用正分母有理数，杜绝浮点近似。
   - **防御性校验、三态刻画与全称定理**：对外公开的函数（尤其是返回 `Option` 的规则判定）应拦截非法输入，并为 `none` 分支与零值/临界边界补充全称量化定理（避免空真与遗漏分支）；使用 `FactStatus` 时，若否定和待核影响不同处理，或另有边界证明要求，须在适用域内证明相应区别。若只承诺筛选肯定项，其他状态无需区分且无另证要求，证明肯定充要即可。多分量输出须逐项约束所承诺的性质，也可证明完整返回值等式。详见[形式化建模与证明自查清单](.agents/skills/lean-cn-law-formalize/proof-and-modeling-checklist.md)。
   - **反隐藏冲突铁律（No-Hiding Rule）**：正面形式化建模时若发现边界真空、罚则/算术倒挂、程序死锁、跨法冲突或多重解释分歧，**严禁通过擅自添设原文之外的前置条件绕过冲突**；须忠实建模、显性证明反例或分歧定理（多解释情形使用 `CnLaw/Kernel/Interpretation.lean`），并登记入缺陷复核队列。
   - **法律术语相对性（Legal Term Relativity）**：同一中文法律术语（如善意、占有、亲属、重大损失等）在不同部门法与具体法律中可能具有不同外延；除非制定法明文转致，须按所属法律与条文限定作用域，禁止合并为单一全局共享类型。
   - **纯内核零妥协**：严禁出现 `sorry`、`admit`、`native_decide`、自定义 `axiom` 或模块顶层 `set_option maxRecDepth`。
2. **自动生成与本地核验（全仓保持 UTF-8 无 BOM + LF 换行）**
   - 确保已安装与 [`lean-toolchain`](lean-toolchain) 一致的 Lean `v4.36.0` 与 Python 3.10+。运行 `python -m pip install -r scripts/search-requirements.txt` 安装边界求解器。
   - `CnLaw/Generated/`、`reports/`、`results/` 与自动生成的站点 HTML 页面只通过脚本更新；若修改了由 `build_site.py` 渲染的文档页面（如 `ROADMAP.md`、`CONTRIBUTING.md`、`developer-guide.md`、`maintainer-playbook.md`、`audit-log.md`），请运行 `python scripts/build_site.py --exclude-phase3` 同步对应 HTML。
   - 若 CI 提示生成文件未同步，可从运行摘要下载 `generated-files-patch`，在 PR 分支根目录用 `git apply` 应用并提交。
   - 在专题分支上分**提交前**与**变更进入本地 `HEAD` 后、提请审查（Ready）前**两阶段在仓库根目录运行全量核验与一键作者侧预检（`<base-ref>` 替换为本次 PR 要比较的本地基线提交或引用）：
     ```sh
     # 1) 提交前（或每次更新工作区后）：运行全量本地核验
     python scripts/verify_all.py --base "<base-ref>"
     # 2) 变更进入本地 HEAD 后、提请审查（Ready）前：运行统一作者侧一键预检
     #    （串联映射作用域绑定核查、语义架构门禁、NormVerify 只读校验、静态高频缺陷排查、可读性检查与定向变异测试）
     python scripts/preflight_pr.py --base "<base-ref>"
     # 如需分步单独运行增量架构门禁或映射绑定核查（仅检查 base..HEAD 已提交改动；追加或 amend 提交后须重跑）：
     python scripts/check_semantics_conformance.py --base "<base-ref>"
     python scripts/theorem_map_build.py --check-topic --base "<base-ref>"
     ```
     作者预检默认在每个语义模块的 24 个变异名额中，优先抽取 9 个把待核改成否定的候选，其余名额按算子和定义轮转。任一组不足时由另一组补足。单文件复现使用 `python scripts/semantic_mutation_check.py --file <路径> --author-priority --check-downstream`。对存活变异先找能改变公开输出的输入，排除等价或不可达分支。

     预检还按唯一条款或定理对齐变更涉及的双语映射行，提示明确的状态、条件连接、义务与数量边界差异。`mapping_semantics` 仅供复核。未配对、缺少共同信号或未提示的内容仍需逐条对照原文和模型。

     在 `main` 上执行无基线核验时，改用 `python scripts/verify_all.py --no-base` 与 `python scripts/sync_registry.py --check-semantics-imports`（`check_semantics_conformance.py` 为增量差异门禁，不接受 `--no-base`；全仓盘点请使用 `--inventory`）。
   - 新的判例校准或回归证明应直接置于所属 `CnLaw/Semantics/`、`CnLaw/Examples/` 或 `CnLawNormVerify/` 模块；历史 `scripts/judgments/*.lean` 仅作存量回归保留（支持删除式迁出，CI 增量门禁拒绝在 `scripts/` 下新增或改写 `.lean` 文件，详见 [`scripts/README.md`](scripts/README.md)）。单独复测存量回放可执行 `lake build` 后运行 `lake env lean --run scripts/judgments/<文件名>.lean`。
3. **独立审查与文档索引**
   - PR 就绪后，由一名未参与撰写的独立审查者按 [`.agents/skills/lean-cn-law-pr-review/SKILL.md`](.agents/skills/lean-cn-law-pr-review/SKILL.md) 执行渐进式审查（必查意图对齐、全系统对齐与安全底线，并按 diff 仅加载命中的专项与高影响清单），实质问题解决后给出 `VERDICT: CONVERGED`；外部 Fork PR 由维护者完整审阅差异后核准 CI。
   - 更多文档见：最高准则 [`AGENTS.md`](AGENTS.md) · 开源治理 [`GOVERNANCE.md`](GOVERNANCE.md) · 开发者指南 [`docs/developer-guide.md`](docs/developer-guide.md) · 维护者手册 [`docs/maintainer-playbook.md`](docs/maintainer-playbook.md) · 实时状态 [`docs/STATUS.md`](docs/STATUS.md) · 决策记录 [`docs/decisions.md`](docs/decisions.md) · PR 清单 [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md)。

### 按法律部门构建试点模块

在仓库根目录可单独指定以下 Lake 目标（均复用 `CnLaw.Kernel.Basic`，与 [`lakefile.toml`](lakefile.toml) 保持一致）：

| 命令 | 试点模块 |
|---|---|
| `lake build CnLawSocialLaw` | `CnLaw.Generated.Social.LaborContractLaw`（《劳动合同法》） |
| `lake build CnLawCivilCommercialLaw` | `CnLaw.Generated.CivilCommercial.CivilCodeContracts`（《民法典》合同编） |
| `lake build CnLawCriminalLaw` | `CnLaw.Generated.Criminal.CriminalLawGeneral`（《刑法》总则） |
| `lake build CnLawEconomicLaw` | `CnLaw.Generated.Economic.IncomeTaxLaw`（《个人所得税法》） |

在仓库根目录运行与 CI 相同的独立部门构建隔离检查：

```sh
python scripts/check_department_builds.py
```

提交前完成全量本地核验；变更进入本地 `HEAD` 后、提请审查前完成增量语义架构门禁。

---

## 四、完成贡献之后：点亮 Star、加入社区交流与持续共治

每一次复核、讨论回复或 PR 都是推动这项公益基础设施向前一步的真实力量。完成参与之后，欢迎继续与社区同行：

1. **顺手点亮仓库 Star**（如果还没点过）：若您还没有给 [`lean-cn-law/lean-cn-law`](https://github.com/lean-cn-law/lean-cn-law) 点过 Star，欢迎顺手在仓库页面右上角点亮一颗 ★——每一颗 Star 都能让更多法学研究者、实务律师、立法关注者与开发者看见并加入这项纯公益开源事业。
2. **加入社区多多交流**：欢迎通过实时更新的入口 [`https://lean-cn-law.com/wechat/`](https://lean-cn-law.com/wechat/) 加入 **Lean CN Law 社区微信群**，也欢迎常来 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions) 与各地法律人、学者和开发者切磋法理、分享实务观察与工程想法（项目的方向与规则由所有参与者共同决定，随时欢迎提出建议或不同看法）。
3. **申领电子证书与承担更多角色**：完成有效贡献后，可致信 [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com) 申领官方电子证书（附贡献链接或 GitHub 账号，并写明希望印在证书上的署名）；如愿意持续深耕，欢迎随时借助 [`lean-cn-law-pr-review`](.agents/skills/lean-cn-law-pr-review/SKILL.md) 参与独立 PR 审查成长为 **Maintainer**（维护者主动领航与评审实操见[维护者手册](docs/maintainer-playbook.md)），或在 [社区分工讨论 #1735](https://github.com/lean-cn-law/lean-cn-law/discussions/1735) 举手、致信 [`join@lean-cn-law.com`](mailto:join@lean-cn-law.com) 担任单部法律、部门法、技术或社区负责人。
