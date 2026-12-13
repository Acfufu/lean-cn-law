# LEAN-CHINA-LAW 官方 Agent Skills 套件 / Official Agent Skills Suite

本目录托管 **`lean-cn-law/lean-cn-law`** 官方模块化 Agent Skills，遵循通用 Agent Skills 规范（`SKILL.md` + 标准 YAML frontmatter），可直接用于 **Claude Code、Codex、Cursor、Antigravity、OpenCode、WorkBuddy、千问（Qianwen）** 等支持本地仓库与技能读取的 AI 协作工具。

This directory hosts the official modular Agent Skills for **`lean-cn-law/lean-cn-law`**. Each skill uses standard `SKILL.md` YAML frontmatter so contributors can run the same high-rigor workflows across **Claude Code, Codex, Cursor, Antigravity, OpenCode, WorkBuddy, Qianwen**, and compatible agents.

---

## 一、三句话立即开工 / 3-Sentence Universal Prompt

将下方三句话直接粘贴到任意 AI 编程或办公助手即可开始共建——AI 会自动拉取最新 `main`、通过 1–2 个简短问题匹配您的专业背景与参与偏好，并无缝切换至对应官方子技能：

### 中文提示词

```text
请先拉取 https://github.com/lean-cn-law/lean-cn-law 的最新 main，阅读 AGENTS.md 与 .agents/skills/lean-cn-law-start/SKILL.md，并严格按其中的统一分流技能协助我参与共建。请先通过 1–2 个简短问题了解我的专业背景与偏好的参与方式（法学复核、高自治 Lean 4 形式化/漏洞证明、部门或单法统筹、PR 审查等），再自动路由至对应的官方子技能开展工作。我想重点关注的领域或问题是：（可填写，也可留空由你直接推荐最高价值任务）
```

### English Prompt

```text
Please pull the latest `main` branch of https://github.com/lean-cn-law/lean-cn-law, read `AGENTS.md` and `.agents/skills/lean-cn-law-start/SKILL.md`, and guide me through the official triage skill. Ask 1–2 concise questions to match my background and preferred involvement (doctrinal legal review, high-autonomy Lean 4 formalization & defect proofs, department/statute lead coordination, or PR audit), then route directly into the matching specialized skill under `.agents/skills/`. The area or question I want to focus on is: (optional — leave blank to receive the highest-leverage recommendation)
```

---

## 二、六大官方技能总览 / The 6 Official Skills

所有社区贡献者一律平等，技能按**任务类型与协作模式**而非任何人工头衔或等级划分：

| 技能目录 / Skill | 定位 / Purpose | 人类介入程度 / Human-in-the-Loop | 核心产出 / Primary Outputs |
|---|---|---|---|
| [`lean-cn-law-start`](lean-cn-law-start/SKILL.md) | **统一入口分流 / Unified Entry Triage** | 1–2 个简短问题（按背景自适应语域） | 精准路由至下方 5 条专属工作流 |
| [`lean-cn-law-legal-review`](lean-cn-law-legal-review/SKILL.md) | **法学复核轨道 / Legal Review Track** | **仅在需要法教义学与实务判断时请教人类**；AI 全自动完成检索、核对与排版 | 中文法学复核意见（`#442`–`#449`、`legal-review` 队列）或纠偏 PR 交接 |
| [`lean-cn-law-formalize`](lean-cn-law-formalize/SKILL.md) | **深度 Lean 4 语义形式化与漏洞证明 / Deep Formalization & Defect Proofs** | **高自治（AI 承担约 95% 重体力工作）**；兼容工程开发者与“无具体选题、愿捐算力”的热心贡献者 | 纯内核 Lean 4.36.0 模块、反隐藏冲突反例证明、双语分片映射与聚焦 PR |
| [`lean-cn-law-domain-lead`](lean-cn-law-domain-lead/SKILL.md) | **部门 / 单法负责人统筹 / Department & Statute Lead** | 统筹拆解、主动派单与月度交接（区别于 Maintainer 代码审查） | Project #1 任务拆解与派单、零代码 1–2 页《致资深法学顾问书面评审简报》 |
| [`lean-cn-law-pr-review`](lean-cn-law-pr-review/SKILL.md) | **维护者三维独立 PR 审查 / Maintainer 3-Track PR Audit** | 只读独立审查；自动将 Lean 差异翻译为“法条—前提—结论”中文清单 | 三维核查摘要与 `VERDICT: CONVERGED` / `VERDICT: CHANGES_REQUIRED` |
| [`lean-cn-law-governance-rsi`](lean-cn-law-governance-rsi/SKILL.md) | **仓库负责人 RSI 递归自进化治理 / Owner RSI Governance** | 周期性全仓体检；仅向人类 Owner 呈报 2–3 项最高杠杆战略决策 | `repo_rsi_digest.py` 诊断报告、结构性根治提案与 `docs/decisions.md` 沉淀 |

---

## 三、外部法学检索 MCP 与本地资料兼容 / Legal MCP & Local Reference Compatibility

- **本地资料自动探测（`local_refs/`，已被 `.gitignore` 隔离）**：法学复核与建模技能会自动探测本地是否存在 `local_refs/public_domain/`（官方公有领域法律、两高司法解释与指导性案例）及 `local_refs/commercial_books_local_only/`（仅限线下排除假阳性参考）。
- **用户环境已配置的法学检索 MCP 无缝衔接**：若本地无 `local_refs/`，技能会自动调用用户环境已配置的法学检索 MCP（如北大法宝、聚法、元典等）或国家法律法规数据库、最高法/最高检官网公开文本；调用前按技能内附实测笔记核对计费与数据面陷阱。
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

## 相关文档 / Related Documentation

- 仓库最高宪法：[`AGENTS.md`](../../AGENTS.md)
- 参与贡献指南：[`CONTRIBUTING.md`](../../CONTRIBUTING.md) · [`CONTRIBUTING_EN.md`](../../CONTRIBUTING_EN.md)
- 开发者指南（含 GitHub Projects CLI）：[`docs/developer-guide.md`](../../docs/developer-guide.md) · [`docs/en/developer-guide.md`](../../docs/en/developer-guide.md)
- 维护者手册：[`docs/maintainer-playbook.md`](../../docs/maintainer-playbook.md) · [`docs/en/maintainer-playbook.md`](../../docs/en/maintainer-playbook.md)
- 四阶段路线图：[`docs/ROADMAP.md`](../../docs/ROADMAP.md) · [`docs/en/ROADMAP.md`](../../docs/en/ROADMAP.md)
