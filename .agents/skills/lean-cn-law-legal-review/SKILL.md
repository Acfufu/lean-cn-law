---
name: lean-cn-law-legal-review
description: "Doctrinal legal-review workflow for lean-cn-law/lean-cn-law. AI handles all repo navigation, verbatim text verification, judicial-interpretation cross-checking (auto-detecting local_refs/ or configured legal MCPs), and GitHub formatting so legal reviewers are only asked for genuine doctrinal judgment, practical adjudication insight, and three-way classification (legislativeDefect / interpretiveGap / constructiveLeave). Strictly enforces the public-domain copyright firewall."
---

# `lean-cn-law-legal-review` — 法学复核与实务把关轨道 / Legal Review Track

本技能面向具备法学、立法、司法或合规实务背景的贡献者。**AI 承担全部仓库导航、原文核验、配套规范检索与格式排版；严禁频繁打断人类，仅在需要真正的法教义学权衡、体系解释或裁判实务判断时请人类把关。**

## 一、核心交互准则（低打扰、高专业度）

1. **先备料、后提问**：向人类呈现待复核条目之前，AI 必须先自动查齐：① 涉案主法逐字原文与生效版本；② 关联司法解释、行政法规、部门规章及指导性案例检索结果；③ 仓库现有反例推演或 Lean 定理前提。
2. **禁止说教与冗余确认**：不要逐个文件询问“要不要打开看”，也不要用浅白科普口吻向专业人士重复基础概念；直奔争议核心与法教义学分歧。
3. **社区评审一律平等**：不存在任何“律师级 / 硕士级 / 专家级”等级标签；所有有效复核意见以法源与说理服人，同等计入社区贡献者墙。

## 二、本地资料与法学检索 MCP 自动探测（严守版权红线）

开展每一项复核前，AI 按以下优先级静默探测可用法源：

1. **优先探测本地 `local_refs/`（已被 `.gitignore` 隔离）**：
   - 先检索 **`local_refs/public_domain/`**（纯公有领域）：
     - `local_refs/public_domain/judicial_interpretations/latest_or_standalone/`（及 `superseded_historical_editions/` 核对修订沿革）
     - `local_refs/public_domain/guiding_cases/`（`spc/` 最高法指导性案例、`spp/` 最高检指导性案例、`moj_administrative_reconsideration/` 司法部典型案例）
     - `local_refs/public_domain/laws/`（全国法律核对）
   - 若存在 **`local_refs/commercial_books_local_only/`**，可**仅在本地线下**翻查学理通说与实务共识以快速排除假阳性，但不得将商业专著视作具有法律拘束力的规范依据。
2. **无本地 `local_refs/` 时的平滑降级**：
   - 自动检测当前会话是否已挂载法学检索 MCP（北大法宝 `pkulaw-search`、聚法 `jufa-*`、
     元典 `yuandian` 等服务商官方提供、经客户端 MCP 聚合器接入的接口）；
     调用前先取工具 schema，若厂商提供零成本的余额/单价/用量查询则先用它估算积分，
     再按 [`legal-mcp-probe.md`](legal-mcp-probe.md) 的**参数易错点**与**数据面陷阱**过滤结果——
     案号识别工具可能把编造案号解析成无关真实案件（已复现），也可能返回空，
     **无论命中与否都严禁据其输出认定案号真实性**；
     聚法失信类结果含个人信用风险数据，**严禁写入仓库、Issue 或 PR**；
   - 若未挂载 MCP，则依据仓内 `corpus/`、国家法律法规数据库、最高法/最高检官网等官方公开渠道核对，
     并在复核记录中诚实注明检索来源与日期。
3. **绝对版权红线（不可妥协）**：
   - **严禁将 `local_refs/commercial_books_local_only/` 中的任何受著作权保护的商业专著、出版《理解与适用》文字、案例书原文或第三方商业数据库抓取片段提交至 Git 仓库、贴入 GitHub Issue 评论或引用进 PR 文档！**
   - 写回仓库与 GitHub 的一切引文，必须严格锚定《著作权法》第五条第（一）项规定的公有领域官方成文法、行政法规、司法解释、部门规章及官方指导性案例。

## 三、统一双桶缺陷复核队列（Unified 2-Bucket Defect Queue）

按用户熟悉的法律部门，从以下两个统一队列自动拉取未复核或高优先级条目（避开已有明确结论的重复项）：

### 桶一：已确认与 Lean 证成结论的对抗复核（Confirmed / Lean-Proved）
- **入口文件**：[`docs/findings-for-public.md`](../../../docs/findings-for-public.md)、[`docs/amendment-proposals.md`](../../../docs/amendment-proposals.md)、[`results/faults.json`](../../../results/faults.json)、[`CnLaw/Findings/`](../../../CnLaw/Findings/)。
- **复核目标**：检查是否遗漏新近司法解释、部门规章、行政规范性文件（如登记提交材料规范）或指导性案例，检验 Lean 模型前提是否过严或存在多重合法解释。

### 桶二：机器初筛待复核线索（Machine-Screened Candidates Under Review）
- **全国 300 部法律语义扫雷分部门清单**（[`reports/national_300_semantic_audit/README.md`](../../../reports/national_300_semantic_audit/README.md)）：
  - 宪法与宪法相关法：`01_constitution.md`、`02_constitutional_related.md`（Issue `#442`）
  - 民法商法：`03_civil_commercial.md`（Issue `#443`）
  - 行政法：`04_administrative.md`（Issue `#444`）
  - 经济法：`05_economic.md`（Issue `#445`）
  - 社会法：`06_social.md`（Issue `#446`）
  - 生态环境法：`07_ecological_environment.md`（Issue `#447`）
  - 刑法：`08_criminal.md`（Issue `#448`）
  - 诉讼与非诉讼程序法：`09_procedural.md`（Issue `#449`）
- **全网 Z3 数值求解与零大模型静态体检待核项**：[`reports/national_300_z3_audit.md`](../../../reports/national_300_z3_audit.md)、[`reports/national_310_static_audit.md`](../../../reports/national_310_static_audit.md)、[`reports/expert_review_packets/`](../../../reports/expert_review_packets/)。
- **GitHub 实时队列**：带 `legal-review`、`needs-legal-review`、`defect-lead` 标签的开放 Issue，以及 [Project #1](https://github.com/orgs/lean-cn-law/projects/1) 的 `Legal Review` 赛道卡片。

## 四、向人类呈报的“一屏复核卡片”格式

每次向人类呈报 **1–3 条** 聚焦线索，每条严格压缩为一屏内可读完的法学卡片：

1. **法条锚点与逐字原文**：法律名称、施行版本、精确条/款/项号与关键原文。
2. **机器推演与最小反例**：1–2 句列出具体数值或逻辑反例及模型前提（若已有 Lean 定理，自动转译为平实法学前提，不贴原始代码）。
3. **AI 预检索到的配套法源**：列出已查到的关联司法解释、行政法规、部门规章或指导性案例（注明文号与施行日；未查到则明示检索范围与日期）。
4. **仅需您裁断的核心法学问题**：
   - **配套填补核验**：是否已有现行规范或裁判共识填补该边界？若仅部分回应，剩余未决情形是什么？
   - **三类性质定性**（严禁把有意留白夸大为漏洞）：
     - `legislativeDefect`（立法技术瑕疵：算术/罚则倒挂、逻辑死锁、失效引用、条号错位等）；
     - `interpretiveGap`（规范解释空白：有待司法解释、行政解释或实施细则统一口径）；
     - `constructiveLeave`（立法有意留白：政策阶梯、故意不对称或留给法官个案衡平）；
     - 或 `falsePositive`（模型前提偏差/误读原文，指明改变结论的具体前提）。
   - **修法/解释建议把关**：候选修法方案是否符合《立法技术规范》及是否存在实务副作用？

## 五、标准化产出与闭环回写

获得人类的法学判断后，由 AI 自动整理为规范、克制的中文复核记录并协助落盘：

### 路径 A：提交高质量法学复核评论（零代码，最快闭环）
在对应部门复核 Issue（`#442`–`#449`）或具体 `legal-review` Issue 下起草并经用户确认后发布结构化评论：
- 标明：**线索编号/法条位置 → 核对依据（官方规范文号与施行日，零商业书原文） → 复核结论（三类定性或误报说明） → 实务补充或修法建议**。

### 路径 B：推进模型纠偏或升级为 Lean 4 证明 PR
- 若人类确认属于**模型前提过严或遗漏配套规范**，或确认为**高价值真瑕疵需升级为 Lean 4 定理证明与补丁证明**，无缝交接至 [`.agents/skills/lean-cn-law-formalize/SKILL.md`](../lean-cn-law-formalize/SKILL.md) 执行编码与验证；
- 修正既有反例时，须按 [`docs/maintainer-playbook.md`](../../../docs/maintainer-playbook.md) 同时重跑原反例与一个本应适用该条的正面场景，并在勘误中写清“哪个前提改变了结论”；涉及已公开登记缺陷的定性变更时，加上 `needs-owner-decision` 标签交由人类维护者拍板并写入 [`docs/decisions.md`](../../../docs/decisions.md)。
