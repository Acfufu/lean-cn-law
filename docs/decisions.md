# 项目决策记录

> **文档定位（中文单语 · 面向 AI Agent 与全体维护者）**：本文件主要面向 **AI Agent 与社区维护者/负责人**，统一采用**精炼中文单语**记录，无需中英双写（面向外部人类读者的 `README`、官网与公众/研究报告才保留中英双语）。
> **扁平平等共治**：本项目采用扁平共治，**所有 Maintainer、部门/单法/技术/社区负责人与 GitHub Owner 处于同等决策地位**。本文件平等提炼并沉淀全体维护者与负责人确立的长期约束性决策（绝非单人流水账）；每条写明**日期、主导/共识维护者、精炼决定、核心理由、适用范围与出处链接**，并在后续演进中及时标注取代关系、合并清理冗余条目。尚未拍板的方案留在对应 Issue、PR 或 Discussion 中讨论。

---

## 2026-12-16 · 渐进式独立 PR 审查架构、RSI 解析兼容与文档/Skills 零重复分工

- **主导/共识**：跨模型架构评审与维护共识（Gemini 4 Neon × GPT-6.3 Astra，取代 2026-12-11 固定三轨审查条款）
- **决定**：
  1. **渐进式按需 PR 审查**：废除固定三轨全量核查，升级为 **`Core（Intent / System / Safety）+ 5 个正交按需专项（S 法律语义 / K Lean 内核 / E 工程数据与 CI / W 对外出版与双语 / G 治理与 Agent 协作）+ 独立 High-Impact 附加治理 + 可选 Micro-RSI`**。审查入口（`.agents/skills/lean-cn-law-pr-review/SKILL.md`）保持短小，**只打开本次 diff 实际命中的专项清单**，避免无关长文稀释 Agent 注意力；`Intent` 须核验可证伪验收条件，`System` 强制核查“仓内耦合模块及文档/Skill 同步、关联 Issue/PR/Discussion/Project 社区对象联动、多仓库兼容适配”三层对齐，证据不足时使用 `UNVERIFIED`（阻止收敛且不可被他人 PASS 覆盖）。
  2. **机器解析协议同步升级（兼容历史三轨）**：同步升级 `scripts/repo_rsi_digest.py` 以严格解析 `Independent PR Audit`（`Scope` 严格匹配、`High-Impact` 外层联动 `is_high_impact_infra_path()` 并在文件抓取截断时保留 `High-impact audit unknown` 状态），同时向后兼容历史三轨评论（`Independent 3-Track Audit`）并修复历史格式中额外可见阻塞行被误判收敛的缺陷；移除 `.github/PULL_REQUEST_TEMPLATE.md` 中作者代填的审查结论占位块。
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

## 2026-12-13 · 深度语义覆盖进度条准入红线（方案 A，防范古德哈特定律）

- **主导/共识**：`@YinkaiYu` 结合 [PR #1755](https://github.com/lean-cn-law/lean-cn-law/pull/1755) 社区讨论确认
- **决定**：首页与仪表盘的全国性法律深度语义建模进度条（`data/semantic_coverage/`）**仅统计具备实质多要件或完整条文逻辑的深度 Lean 4 模型**，绝不将单句定额罚款模板或薄壳占位文件计入主进度条；批量单条数值校验（如 `#1771`）作为独立辅助核验子轨归档，待升级为实质建模后再计入主进度条。
- **理由 / 适用范围**：防范为了拉高覆盖百分比而批量刷薄壳模板的古德哈特定律失真，守住项目学术与实务公信力。适用于 `data/semantic_coverage/`、`scripts/semantic_coverage.py` 与专题 PR 审查。
- **出处**：[PR #1752](https://github.com/lean-cn-law/lean-cn-law/pull/1752)、[PR #1755](https://github.com/lean-cn-law/lean-cn-law/pull/1755)、[PR #1771](https://github.com/lean-cn-law/lean-cn-law/pull/1771)

## 2026-12-13 · V2 治理架构：双桶缺陷账本、反隐藏冲突、术语相对性、防轰炸 CODEOWNERS、官方 Skills 与生态集成

- **主导/共识**：社区讨论与维护团队共识（含 `@yuhaodi11-maker`、`#1616`、`#1463`、`#1685` 等）
- **决定**：
  1. **统一双桶缺陷账本**：全仓七通道缺陷产出统一归口为两个公开桶——**已人工复核确认** vs. **机器初筛待复核**；路线图清晰区分“基础形式化与全网体检（第 0–2 层）”与“逐条深度形式化（第 3 层）”，按全国人大官方八大法律部门对齐。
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
