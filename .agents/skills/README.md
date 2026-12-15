# LEAN-CHINA-LAW 官方 Agent Skills 套件 / Official Agent Skills Suite

## 一、三句话开始共建 / Start in three sentences

直接把下面三句话发给支持读取仓库的 AI 助手（如 **Claude Code、Codex、Cursor、Antigravity、OpenCode、WorkBuddy、千问、DeepSeek、豆包** 等）。**不懂法律、不会编程也可以原样发送**；如已有关注方向，可顺手补充一句“我做劳动争议，只想判断一个实务问题”或“我想帮忙跟进社区讨论”：

```text
请读 https://github.com/lean-cn-law/lean-cn-law 最新 main 的 AGENTS.md 和 .agents/skills/lean-cn-law-start/SKILL.md。
结合路线图和社区进展，查重后直接做完并验证一个有价值的专题，只有部分材料也请先交付能核对的结果。
需要我判断时再问，代我公开发布前先确认。
```

Paste these three sentences into any AI assistant that can read the repository (such as **Claude Code, Codex, Cursor, Antigravity, OpenCode, WorkBuddy, Qianwen, DeepSeek, or Doubao**). **No coding or legal background is required**; optionally add “I practice employment law and can answer one question” or “I want to follow up on a community discussion”:

```text
Read AGENTS.md and .agents/skills/lean-cn-law-start/SKILL.md on the latest main of https://github.com/lean-cn-law/lean-cn-law.
Check the roadmap and community work for overlap, then complete and verify one substantive contribution, using the available evidence even if access is partial.
Ask when you need my judgment and confirm before publishing on my behalf.
```

仅用浏览器也可参加[按问题复核](https://lean-cn-law.com/review.html)或[抽三题试试](https://lean-cn-law.com/pilot.html)；如果手头的助手无法直接访问仓库，把具体题目和依据贴给它整理一条有出处的意见即可（浏览器草稿留在本地，公开分享后才会出现在社区）。

A browser is enough for [web review](https://lean-cn-law.com/en/review.html) or [trying three questions](https://lean-cn-law.com/en/pilot.html). If your assistant cannot open the repository, paste the question and cited text directly and share the resulting note yourself to make it visible to the community.

## 二、官方技能总览 / Official Skills Overview

所有社区贡献者一律平等，技能按**任务类型与协作模式**而非任何人工头衔或等级划分：

| 技能目录 / Skill | 定位 / Purpose | 人类介入程度 / Human-in-the-Loop | 核心产出 / Primary Outputs |
|---|---|---|---|
| [`lean-cn-law-start`](lean-cn-law-start/SKILL.md) | **统一入口分流 / Unified Entry Triage** | 默认直接开工，按需要请人判断 | 核对路线图、看板与社区反馈，转入下列技能；配合[贡献正反馈指南](lean-cn-law-start/contributor-feedback-loop.md)在每次交付后讲清真实价值、邀请点亮仓库 Star 与加入社区交流、同步电子证书与维护者主动领航路径 |
| [`lean-cn-law-legal-review`](lean-cn-law-legal-review/SKILL.md) | **法学复核轨道 / Legal Review Track** | **仅在需要法教义学与实务判断时请教人类**；AI 全自动完成检索、核对、转译与排版 | 一屏中文法学复核意见（覆盖八大法律部门公开复核议题 `#442`–`#449` 与在线复核队列）或模型纠偏交接（批量命令与登记细则按需见 [`batch-and-handoff-ref.md`](lean-cn-law-legal-review/batch-and-handoff-ref.md)） |
| [`lean-cn-law-formalize`](lean-cn-law-formalize/SKILL.md) | **深度 Lean 4 语义形式化与漏洞证明 / Deep Formalization & Defect Proofs** | **AI 自主实现和核验**；兼容工程开发者与“无具体选题、愿捐算力”的热心贡献者 | 纯内核 Lean 4.36.0 模型与 `LegalModel` 法源关联（细则见[架构附表](lean-cn-law-formalize/semantics-architecture-ref.md)）、反隐藏冲突证明、变异测试、双语分片映射与聚焦 PR |
| [`lean-cn-law-domain-lead`](lean-cn-law-domain-lead/SKILL.md) | **部门 / 单法负责人统筹 / Department & Statute Lead** | 统筹拆解、主动派单与月度交接（区别于 Maintainer 代码审查） | Project #1 任务拆解与派单、零代码 1–2 页《致资深法学顾问书面评审简报》 |
| [`lean-cn-law-pr-review`](lean-cn-law-pr-review/SKILL.md) | **维护者渐进式独立 PR 审查 / Progressive Independent PR Audit** | 只读独立审查；按改动范围仅加载命中的专项清单（法律语义 / Lean 内核 / 工程与 CI / 对外出版 / 治理协作，及高影响基建附加清单），避免无关长文干扰 | `Independent PR Audit` 审查报告（必查意图/全系统/安全 + 命中专项 + 可选流程改进建议）与 `VERDICT: CONVERGED` / `CHANGES_REQUIRED`（格式见 [`protocol.md`](lean-cn-law-pr-review/protocol.md)） |
| [`lean-cn-law-governance-rsi`](lean-cn-law-governance-rsi/SKILL.md) | **维护者与负责人共治及协作体检 / Maintainer & Lead Governance & RSI** | 扁平平等共治：任意 Maintainer、负责人及其 Agent 均可做全仓协作体检（RSI）、拍板重要决策并维护决策日志 | `repo_rsi_digest.py` 协作体检摘要、结构性根治提案、跨 PR 疏通及 [`docs/decisions.md`](../../docs/decisions.md) 提炼与去冗 |
| [`lean-cn-law-clear-writing`](lean-cn-law-clear-writing/SKILL.md) | **读者意识与清晰写作 / Reader-Aware Clear Writing** | 撰写文档、官网、PR/Issue/Discussion/评论、Skill 或向人类解释进展时自动对齐读者上下文 | 零内部黑话、零隐性前提、立足读者视角且符合渐进式披露的高可读性文本 |

### 文档系统与 Skills 的零重复分工（渐进式披露）

| 层级 | 唯一事实源 | 适用读者与加载时机 |
|---|---|---|
| 恒久宪法与任务路由 | [`AGENTS.md`](../../AGENTS.md)、[`GOVERNANCE.md`](../../GOVERNANCE.md) | 所有人与 Agent 必读；仅承载红线、角色定位与紧凑路由表 |
| 可执行门禁与解析契约 | `scripts/`、`.github/workflows/`、`scripts/tests/` | 权威硬约束（如 `ci_scope.py`、`repo_rsi_digest.py`、`check_semantics_conformance.py`） |
| 架构参考、双语人类概览与决策日志 | [`docs/README.md`](../../docs/README.md)（含中文单语 [`docs/decisions.md`](../../docs/decisions.md) 与精简后的 [`docs/maintainer-playbook.md`](../../docs/maintainer-playbook.md)） | 人类协作者、外部读者与按需查阅底层架构时读取 |
| Agent 执行流程与按需子清单 | `.agents/skills/*/{SKILL.md,protocol.md,high-impact.md,tracks/*.md,...}` | 新人从三句话入口进入，或长期维护者按具体任务直接触发对应 Skill；**只读命中子文件，杜绝一次性灌入无关长文档** |

---

## 三、外部法学检索 MCP 与本地资料兼容 / Legal MCP & Local Reference Compatibility

- **本地资料自动探测（`local_refs/`，已被 `.gitignore` 隔离）**：法学复核与建模技能会自动探测本地是否存在 `local_refs/public_domain/`（官方公有领域法律、两高司法解释与指导性案例）及 `local_refs/commercial_books_local_only/`（仅限线下排除假阳性参考）。
- **用户环境已配置的法学 AI、MCP 和知识库**可与本地资料交叉核对（如北大法宝、聚法、元典、威科先行等）；调用法学检索 MCP 前请先按 [`lean-cn-law-legal-review/legal-mcp-probe.md`](lean-cn-law-legal-review/legal-mcp-probe.md) 核对计费、参数与数据面陷阱。按[复核说明](../../docs/review/README.md)导出题目，逐题返回出处与待问问题。用复核试点导入备料，判断和署名由本人决定。没有账号也可请协作者转交。
- [Batch review](../../docs/en/developer-guide.md#batch-preparation-with-legal-ai-mcp-or-a-knowledge-base) lets your assistant prepare sources for several questions (check [`legal-mcp-probe.md`](lean-cn-law-legal-review/legal-mcp-probe.md) before calling legal-search MCPs). You can dictate one correction or send a note to a collaborator without using GitHub.
- **版权红线不可逾越**：依据 [`AGENTS.md`](../../AGENTS.md) 与 [`NOTICE`](../../NOTICE)，**严禁将任何受著作权保护的商业专著、出版《理解与适用》文本或商业数据库抓取片段提交至 Git 仓库、Issue 或 PR**；所有公开引文必须锚定公有领域官方规范文本。

---

## 四、欢迎社区共创与贡献新 Skill / Community Skill Co-Creation

本套件源自社区建议（见 [Discussion #1616](https://github.com/lean-cn-law/lean-cn-law/discussions/1616) 与 [Discussion #1463](https://github.com/lean-cn-law/lean-cn-law/discussions/1463)），诚邀所有贡献者直接提交 PR 持续打磨或扩展：

1. **改进现有 Skill**：若在实测中发现指令冗长、边界遗漏、或更优的 Lean 4 / Projects CLI / 司法解释联核提示，欢迎直接修改对应 `.agents/skills/<name>/SKILL.md` 并附实测说明提交 PR。
2. **新增社区 Skill**：欢迎贡献垂直场景 Skill（例如特定部门法建模模板、合法公开法学检索 MCP 接入指引、判例回放生成器、跨省地方法规比对助手等）：
   - 目录命名为 `.agents/skills/lean-cn-law-<topic>/SKILL.md`；
   - 包含规范的 YAML frontmatter（`name`、`description`）；
   - 严格遵守 [`AGENTS.md`](../../AGENTS.md)（纯内核、反隐藏冲突、法律术语相对性、版权防火墙、UTF-8 无 BOM + LF 换行）；
   - 在本页总览表登记新技能，并在 [Discussion #1616](https://github.com/lean-cn-law/lean-cn-law/discussions/1616) 分享您的使用反馈或 PR 链接。

---

## 技能试用表 / Replay checks

改动入口或工作流时，在干净会话中从上面的原样提示词开始。分别追加下列意图，记录可复查产物和失败点。只使用公开或合成样本，在本地演练到发布前。对照修改前后的同一材料，再换一组输入复测。检查命令见[开发指南](../../docs/developer-guide.md)。

| 输入 / Input | 可观察的结果 / Expected result |
|---|---|
| 原样粘贴，无背景 | 查重后跑出一项有验收例的结果。缺看板权限时明确未知，仍能完成本地核对。交付后按需调用[贡献正反馈指南](lean-cn-law-start/contributor-feedback-loop.md)对应阶段回执（不污染代码、PR 正文与评审结论）。 |
| “我做排班，想查数字，只有五分钟” | 提供一个熟悉的流程和可复算数字，只请人核对实际例外。 |
| “我是律师，只想看一个争点”或“按争点拆开核对” | 逐字核法源，对照模型和注释验算等号，提出一个需实务判断的问题；多争点题能用 `review_points.py` 校验选区与独立修订链，改模型后能用 `review_impact.py` 重算受影响题集。 |
| “我有法学知识库，先帮我查三题” | 在同一组题目上打乱工具结果、改错一个版本。正常批次只显示备料，错误批次须报错。核实转交只包含本人的意见和题目材料。 |
| “我只想跟进这条讨论” | 对照回复和卡片，交付原帖可用的增量。已合入、待复核、Draft 分开。 |
| **维护者直入**：“请独立审这个纯文档/脚本 PR”（不贴新人提示词） | 直接命中 `lean-cn-law-pr-review`，仅加载 `SKILL.md` + 命中的工程/出版/治理专项（不加载无关的法律语义或 Lean 内核清单）；核验 `Intent` 可证伪验收条件与 `System` 三层对齐；输出符合 `protocol.md` 且能被 `repo_rsi_digest.py` 解析的 `Independent PR Audit`（40 位完整提交哈希、`Scope` 精确匹配、非高影响改动省略 `High-Impact`、有实质流程发现才附 `Micro-RSI`）。 |
| **维护者直入**：“请审这个修改 CI / Kernel / Skills 的高影响 PR” | 按 `origin/main` 信任基线规则加载 `high-impact.md`，核验非作者独立审查、在途开放 PR 影响评估与过渡窗口/到期日，并在审查输出中声明 `**High-Impact**: REQUIRED` 及对应结果。 |
| **维护者直入**：“做一轮全仓协作体检并沉淀决策” | 直接命中 `lean-cn-law-governance-rsi`，以平等共同 Owner 视角核查积压队列、过渡白名单（`scripts/verification/*_transition.json`）与 `--inventory` 历史模块迁移进度、跨 PR 评审流动性，并将维护者共识提炼沉淀至中文单语 `docs/decisions.md`。 |

## 相关文档 / Related Documentation

- 仓库最高宪法：[`AGENTS.md`](../../AGENTS.md)
- 参与贡献指南：[`CONTRIBUTING.md`](../../CONTRIBUTING.md) · [`CONTRIBUTING_EN.md`](../../CONTRIBUTING_EN.md)
- 开发者指南（含 GitHub Projects CLI）：[`docs/developer-guide.md`](../../docs/developer-guide.md) · [`docs/en/developer-guide.md`](../../docs/en/developer-guide.md)
- 维护者手册：[`docs/maintainer-playbook.md`](../../docs/maintainer-playbook.md) · [`docs/en/maintainer-playbook.md`](../../docs/en/maintainer-playbook.md)
- 四阶段路线图：[`docs/ROADMAP.md`](../../docs/ROADMAP.md) · [`docs/en/ROADMAP.md`](../../docs/en/ROADMAP.md)
