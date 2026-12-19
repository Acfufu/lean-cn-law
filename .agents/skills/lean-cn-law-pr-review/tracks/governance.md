# 治理与协作专项清单

> **仅当 PR 改动 `AGENTS.md`、`ARCHITECTURE.md`、`GOVERNANCE.md`、`docs/decisions.md`、`docs/{,en/}maintainer-playbook.md`、`CONTRIBUTING*`、`.agents/skills/`、`.github/PULL_REQUEST_TEMPLATE.md` 或 `.github/CODEOWNERS` 时读取本文件。**

## 逐项核查

1. **读者意识、私聊语境隔离、反 AI 自造黑话与上下文工程（Context Engineering，对照 [`lean-cn-law-clear-writing`](../../lean-cn-law-clear-writing/SKILL.md)）**：
   - 确认新增或修改的文档、决策标题、表单、PR 审查模板与 Skill 是站在**首次接触本仓库的读者（尤其是非编程法学协作者）或 Agent 视角**书写的：不预设历史会话记忆，严禁混入私聊临时菜单代号（如孤立的“方案 A / 方案 1”“Option A”）、会话指示词（“刚才”“按你推荐”）、未解释的 AI 内部黑话或单字母审查代号（如“双桶/桶一/桶二”“语义扫雷”“T01–T06”“Part A/B”或裸 `S/K/E/W/G`）、临时版本号、大段不换行流水账或裸 PR 编号；
   - 入口文件保持短小聚焦，细则按需拆分，确保 Agent 只加载与当前任务直接相关的上下文，不被无关长文稀释注意力。
2. **单一事实源（零重复）**：
   - 同一套执行步骤、审查清单或回执规范只在唯一权威位置维护，其他入口仅作简短概览与跳转链接，杜绝 `docs/` 与 `.agents/skills/` 互相抄写导致日后口径漂移。
3. **扁平平等共治与语言边界**：
   - 每一位 Maintainer 及部门/单法/技术/社区负责人均与 GitHub Owner 处于同等共治地位，不把日常治理、RSI 巡检或方向决策单点推给某一位特定 Owner；公开文档与技能中不使用将单一成员设为最高决策者的个人等级化头衔（直接写具体 GitHub 账号或姓名），也不把历史兼容标签 `needs-owner-decision` 误写为单人审批队列；
   - 区分“社区独立审查约定”与“GitHub 平台分支规则必需检查”：当前平台强制 `verify`、`verify-national` 与评审线程清零，不自动要求 `APPROVED` 计数；[Discussion #2739](https://github.com/lean-cn-law/lean-cn-law/discussions/2739) 第二批规划的三档分级规则集（常规件最少 1 个 `Approve`、高影响路径 `require_code_owner_review` 与 `merge-gate` 必需检查）尚未启用，切换后同步更新本清单；
   - 面向外部人类读者的 `README`、官网门户、贡献指南与公开/研究报告保持中英双语；面向 AI Agent 与内部维护协作的文档（如 `docs/decisions.md`、PR 审查细则）保持精炼中文单语。
4. **命令真实性、链接完整与平台同步**：
   - 文档中所有 `python scripts/...` 示例命令与参数须和对应脚本真实 `argparse` 参数一致，可直接执行或清晰标出占位参数；
   - 全部 `.agents/skills/**/*.md` 与 `.github/PULL_REQUEST_TEMPLATE.md` 的相对路径、本仓 `blob/main/` 链接、标题锚点与 UTF-8/LF 卫生通过 `python -m unittest scripts/tests/test_contribution_brief.py scripts/tests/test_repo_infra.py`；
   - 改动审查协议或入口工作流时，核对新增必填证据是否已在输出模板中给出填写位置或就近提示，确认 `scripts/repo_rsi_digest.py` 解析契约与 `.agents/skills/README.md` 回放用例同步更新；改动 `docs/decisions.md` 时不篡改 `docs/audit-log.md` 或冻结历史归档；改动 `.github/CODEOWNERS` 时确认无全局 `*` 通配符且通过 `test_triage_and_rsi.py`；改动 `pr-governance.yml` 或标签与 `merge-gate` 语义时同步核对 `docs/{,en/}maintainer-playbook.md` 与审查入口的阻塞标签说明。
