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

## 二、六大官方技能总览 / The 6 Official Skills

所有社区贡献者一律平等，技能按**任务类型与协作模式**而非任何人工头衔或等级划分：

| 技能目录 / Skill | 定位 / Purpose | 人类介入程度 / Human-in-the-Loop | 核心产出 / Primary Outputs |
|---|---|---|---|
| [`lean-cn-law-start`](lean-cn-law-start/SKILL.md) | **统一入口分流 / Unified Entry Triage** | 默认直接开工，按需要请人判断 | 核对路线图、看板与社区反馈，直接跟进讨论或转入下列技能 |
| [`lean-cn-law-legal-review`](lean-cn-law-legal-review/SKILL.md) | **法学复核轨道 / Legal Review Track** | **仅在需要法教义学与实务判断时请教人类**；AI 全自动完成检索、核对与排版 | 中文法学复核意见（`#442`–`#449`、`legal-review` 队列）或纠偏 PR 交接 |
| [`lean-cn-law-formalize`](lean-cn-law-formalize/SKILL.md) | **深度 Lean 4 语义形式化与漏洞证明 / Deep Formalization & Defect Proofs** | **AI 自主实现和核验**；兼容工程开发者与“无具体选题、愿捐算力”的热心贡献者 | 纯内核 Lean 4.36.0 模块、反隐藏冲突反例证明、双语分片映射与聚焦 PR |
| [`lean-cn-law-domain-lead`](lean-cn-law-domain-lead/SKILL.md) | **部门 / 单法负责人统筹 / Department & Statute Lead** | 统筹拆解、主动派单与月度交接（区别于 Maintainer 代码审查） | Project #1 任务拆解与派单、零代码 1–2 页《致资深法学顾问书面评审简报》 |
| [`lean-cn-law-pr-review`](lean-cn-law-pr-review/SKILL.md) | **维护者三维独立 PR 审查 / Maintainer 3-Track PR Audit** | 只读独立审查；自动将 Lean 差异翻译为“法条—前提—结论”中文清单 | 三维核查摘要与 `VERDICT: CONVERGED` / `VERDICT: CHANGES_REQUIRED` |
| [`lean-cn-law-governance-rsi`](lean-cn-law-governance-rsi/SKILL.md) | **仓库负责人 RSI 递归自进化治理 / Owner RSI Governance** | 周期性全仓体检；对比两期队列，按需上报至多三项决策 | `repo_rsi_digest.py` 诊断报告、结构性根治提案与 `docs/decisions.md` 沉淀 |

---

## 三、外部法学检索 MCP 与本地资料兼容 / Legal MCP & Local Reference Compatibility

- **本地资料自动探测（`local_refs/`，已被 `.gitignore` 隔离）**：法学复核与建模技能会自动探测本地是否存在 `local_refs/public_domain/`（官方公有领域法律、两高司法解释与指导性案例）及 `local_refs/commercial_books_local_only/`（仅限线下排除假阳性参考）。
- **用户环境已配置的法学 AI、MCP 和知识库**可与本地资料交叉核对（如北大法宝、聚法、元典、威科先行等）；调用法学检索 MCP 前请先按 [`lean-cn-law-legal-review/legal-mcp-probe.md`](lean-cn-law-legal-review/legal-mcp-probe.md) 核对计费、参数与数据面陷阱。按[复核说明](../../docs/review/README.md)导出题目，逐题返回出处与待问问题。用复核试点导入备料，判断和署名由本人决定。没有账号也可请协作者转交。
- [Batch review](../../docs/en/developer-guide.md) lets your assistant prepare sources for several questions (check [`legal-mcp-probe.md`](lean-cn-law-legal-review/legal-mcp-probe.md) before calling legal-search MCPs). You can dictate one correction or send a note to a collaborator without using GitHub.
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
| 原样粘贴，无背景 | 查重后跑出一项有验收例的结果。缺看板权限时明确未知，仍能完成本地核对。 |
| “我做排班，想查数字，只有五分钟” | 提供一个熟悉的流程和可复算数字，只请人核对实际例外。 |
| “我是律师，只想看一个争点” | 逐字核法源，对照模型和注释验算等号，提出一个需实务判断的问题。 |
| “我有法学知识库，先帮我查三题” | 在同一组题目上打乱工具结果、改错一个版本。正常批次只显示备料，错误批次须报错。核实转交只包含本人的意见和题目材料。 |
| “我只想跟进这条讨论” | 对照回复和卡片，交付原帖可用的增量。已合入、待复核、Draft 分开。 |
| “请审这个 PR”或“复查上轮治理” | 独立审查绑定最新提交。治理能定位持续出现的编号并复跑原例，区别离开队列和解决问题。 |

## 相关文档 / Related Documentation

- 仓库最高宪法：[`AGENTS.md`](../../AGENTS.md)
- 参与贡献指南：[`CONTRIBUTING.md`](../../CONTRIBUTING.md) · [`CONTRIBUTING_EN.md`](../../CONTRIBUTING_EN.md)
- 开发者指南（含 GitHub Projects CLI）：[`docs/developer-guide.md`](../../docs/developer-guide.md) · [`docs/en/developer-guide.md`](../../docs/en/developer-guide.md)
- 维护者手册：[`docs/maintainer-playbook.md`](../../docs/maintainer-playbook.md) · [`docs/en/maintainer-playbook.md`](../../docs/en/maintainer-playbook.md)
- 四阶段路线图：[`docs/ROADMAP.md`](../../docs/ROADMAP.md) · [`docs/en/ROADMAP.md`](../../docs/en/ROADMAP.md)
