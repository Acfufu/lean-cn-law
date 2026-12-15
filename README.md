<p><img src="site/assets/logo.svg" height="40" alt="LEAN-CHINA-LAW 谕示裁定枢机"></p>

# 中国法律体系形式化建模与立法验证

[**在线阅读门户**](https://lean-cn-law.com/) | [**详细进度仪表盘**](https://lean-cn-law.com/docs/dashboard.html) | [**疑似漏洞复核中心**](https://lean-cn-law.com/defects/index.html) | [**认识 Lean**](https://lean-cn-law.com/docs/about-lean.html) | [**公众报告**](https://lean-cn-law.com/public/index.html) | [**研究报告**](https://lean-cn-law.com/research/index.html) | [**演进路线图**](https://lean-cn-law.com/docs/roadmap.html) | [**English**](README_EN.md)

[![CI](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law/ci.yml?branch=main&label=CI)](https://github.com/lean-cn-law/lean-cn-law/actions/workflows/ci.yml)
[![Pages](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law.github.io/pages.yml?branch=main&label=Pages)](https://lean-cn-law.com/)
[![Lean 4.36.0](https://img.shields.io/badge/Lean-4.36.0-181830.svg)](lean-toolchain)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-1854C0.svg)](LICENSE)
[![Awesome Formal Law: #1 CN](https://img.shields.io/badge/awesome--formal--law-Listed_%231_CN-2e7d32.svg)](https://github.com/lexifina/awesome-formal-law)
[![GitHub Stars](https://img.shields.io/github/stars/lean-cn-law/lean-cn-law?style=flat&color=f59e0b)](https://github.com/lean-cn-law/lean-cn-law/stargazers)

LEAN-CHINA-LAW 是**中国首个面向成文法体系的开源 Lean 4 形式化与机器验证项目**，旨在逐步为现行法律、行政法规与司法解释建立可机检的逻辑与数学模型，在法律适用与修订前发现隐蔽的计算断崖、条文盲区与逻辑冲突，并检验修法草案的完备性。

目前已完成第一期试点（v0.1）与第二阶段（v0.2，《民法典》全 1,260 条及商刑支柱主干），正在推进第三阶段全国 300 部现行法律全量体检与四轨深度精证（并已入选 [`lexifina/awesome-formal-law`](https://github.com/lexifina/awesome-formal-law) 中国区首位）：

<!-- status-summary:start -->
| 公众关切 | 当前进度 | 实时核验明细（每次合并自动同步） |
|---|---|---|
| **全国 300 部法律基础形式化** | `██████████` **100%** | 全部 **300 / 300 部**现行全国性法律完成基础形式化与全网体检（覆盖 **23,256 条**实质条文、**48,546 条**逐字核验规则，完成静态、双模型语义与 Z3 数值全扫），并完成 **584 部**现行国务院行政法规静态体检基线 |
| **逐条深度形式化（Lean 4 语义建模）** | `█░░░░░░░░░` **5.3%**（全国法律） | 覆盖全部 **8 大法律部门**，深度建模 **106 部**法律法规、**4,973 条**法条，完成 **11,126 项**规则逻辑验证（含 **16 / 300 部**全国性法律、**36 件**司法解释、**16 部**行政法规、**38 件**部门规章与地方细则） |
| **法律漏洞发现与人工复核** | `█░░░░░░░░░` **2.9%** | 已人工复核实锤 **16 项** · 机器筛出待人工复核 **534 项**（其中 **333 项**已附 Lean 4 数学证明）——[**详细进度仪表盘**](https://lean-cn-law.com/docs/dashboard.html) · [**疑似漏洞复核中心**](https://lean-cn-law.com/defects/index.html) |
<!-- status-summary:end -->

完整八大法律部门覆盖明细见[详细进度仪表盘](https://lean-cn-law.com/docs/dashboard.html)，逐条浏览并零代码参与复核请前往[疑似漏洞复核中心](https://lean-cn-law.com/defects/index.html)；更多阶段规划与可认领方向见[演进路线图](docs/ROADMAP.md)与[在线阅读门户](https://lean-cn-law.com/)。

---

## 一、什么是 Lean 与法律形式化？为什么这件事至关重要？

- **什么是 Lean 4**：Lean 4 是数学与计算机科学前沿的**交互式定理证明器**（2026 年底，数学家 Levent Alpöge 与 Claude 基于 Lean 4 给出了约 1,700 万行、数日内即获社区机器验真的**黎曼猜想与广义黎曼猜想**完整形式化证明，并进一步推进 **abc 猜想**等数论难题的形式化）。普通软件测试只能检查抽样样例，大语言模型则存在概率幻觉；而 Lean 内核能从底层公理出发，一次性证明一条规则对**无穷多种输入永远成立**，或将藏在极窄临界缝隙（如“月薪多 1 元”）中的反例精准逼出。
- **什么是法律形式化与边界克制**：将官方成文法中的刚性算式、门槛、顺位与引用关系转译为精确的类型与函数，同时恪守法学“开放纹理（Open Texture）”边界——凡“情节严重”“合理期限”等需要法官衡平裁量的条文，显式标记为保留区，绝不让机器越界替代人工裁量。
- **LEAN-CHINA-LAW 的四层零信任架构**：① **权威语料防篡改层**（逐字收录国家法律法规数据库等官方原文 + SHA-256 指纹锁定）→ ② **基础形式化与骨架层**（内核证明全库编号连续与体内交叉引用全部有效，并已完成全国 300 部现行法律的确定性全网体检与规则编译）→ ③ **逐条深度形式化与多解释层**（禁用浮点数，采用整数“分”/“月”与精确分数建模，并在[多解释内核](CnLaw/Kernel/Interpretation.lean)与[规范效力层级内核](CnLaw/Kernel/InterpretiveAuthority.lean)中显式区分竞争法学解释与授权位阶，同时证明逻辑分歧、正面守恒律与修法草案补丁）→ ④ **纯内核公理审计层**（纯 Lean 4.36.0、零外部数学库依赖、零未证占位符与零自定义公理，全库全部公开证明逐条通过标准逻辑公理自动审计）。
- **为什么是今天（大模型 × Lean 4 的历史窗口）**：大语言模型打破了过去三百年手工形式化法典的人力瓶颈，Lean 4 内核则以 100% 确定性消灭大模型幻觉。两者结合，首次让“为中国成文法体系建立立法事前风洞与可信法律 AI 确定性底座”成为可落地的开源基础设施。完整原理与三组交互演示详见 [**《认识 Lean：原理、架构与前景》**](https://lean-cn-law.com/docs/about-lean.html)。

---

## 二、这个项目能做什么？

简单来说，我们把中国现行法律里的硬性规则翻译成计算机能严格推演的逻辑代码，主要做四件事：

- **给法条做“全网体检”与漏洞排查（近期核心产出）**：自动检查条文编号、跨法失效引用与上下位法冲突，并把条件、顺位、表决门槛和税费补偿公式交给数学证明器检查，找出人工很难察觉的程序死锁、规则盲区与“多赚 1 元反亏几十万”的算术断崖。
- **给修法草案做“事前演练”（立法风洞）**：在法律修订或司法解释出台之前，先用数学证明检验修改方案能不能真正堵住漏洞，同时又不会误伤原本没问题的情形。
- **为法律 AI 沉淀零幻觉确定性底座（中期公共基建）**：把机器能算清的硬规则和需要法官结合情理判断的弹性空间分开，让未来的法律 AI 算账不出错、引条不瞎编、要件不遗漏。
- **支撑独立衍生的律师与公众实用生态（第四阶段衍生子仓）**：面向律师与公众的实用工具（如 MCP Server、办案 Skills 等）将在 `lean-cn-law` 组织下的独立衍生仓库（如 `lean-cn-law/legal-mcp`）中调用本仓库内核孵化，确保主仓库始终保持纯粹、中立与学术级验证标准。

### 一个真实案例：无担保债权人全票反对，破产决议却能以“150% 占比”通过？

现行 2006 年《中华人民共和国企业破产法》里有两条单独看都很清楚的规定（见[《企业破产法》第 59 条、第 64 条原文](corpus/enterprise_bankruptcy_law.md#L305)）：

- **第 59 条第 3 款**：对债务人特定财产享有担保权的债权人，只对“通过和解协议”和“通过破产财产的分配方案”两项**没有表决权**——对其余一般事项（如财产变价方案、管理方案等）**照常享有表决权**。
- **第 64 条第 1 款**：债权人会议的决议，由出席会议的有表决权的债权人过半数通过，并且“**其所代表的债权额占无财产担保债权总额的二分之一以上**”。

两条联立起来，立刻暴露出一个典型的**跨条文逻辑口径错位**：**分子里的“有表决权债权人”包含担保债权人，分母却只算“无财产担保债权总额”！**

假设一场破产财产变价方案表决，5 户有权债权人全部出席：3 户担保债权人（各 500 万元，共 1,500 万元）全部投赞成票，2 户无担保债权人（600 万元、400 万元，共 1,000 万元）**全部投反对票**。按两种都有文义依据的读法去算，结论完全相反：

- **读法 A（分子计入全部赞成者）**：赞成人数 3/5 过半，赞成债权额 1,500 万 ÷ 无担保总额 1,000 万 = **150% ≥ 50%**，决议**通过**——不仅无担保债权人无一同意，连“所占比例”都荒谬地超过了 100%；
- **读法 B（为了不超 100%，把分子限缩为仅无担保债权）**：分子变为 0，决议**不通过**——但担保债权人的表决权在金额门槛上凭空归零，只剩“人头”意义。

借助 Lean 4，我们不仅证明了现行法上的逻辑分歧，还对 **2026 年 8 月全国人大常委会公布的《企业破产法（修订草案二次审议稿）》第 81 条**做了“事前压力测试”（[查看现行法证明](CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean#L390) · [查看二审稿验证](CnLaw/Semantics/CivilCommercial/Bankruptcy/Draft20260828.lean#L36)）：

- **严格定位逻辑分歧**：证明上述两种解读在同一场投票上必然推出截然相反的决议结论。
- **验证二审稿补丁有效且零回归**：二审稿第 81 条将分母改回“对该事项有表决权的债权总额”；Lean 4 证明同口径后赞成比例恒不超过 100%，且在没有担保债权人参与表决的普通情形下与现行法完全一致。
- **提前测出草案新边界**：Lean 4 同时标出二审稿的实务边界——若另有一名持有 1,000 万元债权的**缺席**债权人，其是否对该议案享有表决权会直接改变分母（2,500 万 vs 3,500 万）并翻转决议通过与否。

更多经机器验证的案例与修法建议，见[第二期研究报告](https://lean-cn-law.com/research/phase-2.html)。

---

## 三、从入门到深入：在线阅读导览

- **在线阅读门户**：[**https://lean-cn-law.com/**](https://lean-cn-law.com/)（支持中英双语切换及电脑、手机端阅读）
- **零基础入门**：[认识 Lean：什么是 Lean、法律形式化原理与系统架构](https://lean-cn-law.com/docs/about-lean.html)
- **公众报告系列**（面向广泛读者，通俗直观、图文并茂、多举生活算例，[查看全部公众报告](https://lean-cn-law.com/public/index.html)）：
  - [第二期公众报告：《给全国三百部现行法律做一次“数学体检”：跨法错位、定义真空与罚则倒挂》](https://lean-cn-law.com/public/phase-2.html)（[微信公众号/转发原稿](docs/public-report-phase-2.md)）
  - [第一期公众报告：《当数学证明走进成文法：三部民生法律的边界检视》](https://lean-cn-law.com/public/phase-1.html)
- **研究报告系列**（面向法学、立法与司法实务界，完整呈现形式化验证、修法建议草案对照与法条声明映射，[查看全部研究报告](https://lean-cn-law.com/research/index.html)）：
  - [第三期研究报告（持续更新）：《全国 300 部法律全网扫描与部门法深度扩展》](https://lean-cn-law.com/research/phase-3.html)
  - [第二期研究报告（v0.2）：《民法典全编、商事与刑法总则专题及司法解释核验》](https://lean-cn-law.com/research/phase-2.html)（涵盖《民法典》七编及附则、公司资本、破产重整、刑法总则、劳动与民事司法解释，以及可复现的边界搜索）
  - [第一期研究报告：《劳动合同法、个人所得税法与民法典继承编的形式化验证与立法建议》](https://lean-cn-law.com/research/phase-1.html)（含[白皮书原稿](docs/findings-for-public.md)、[修法草案对照表](docs/amendment-proposals.md)、[法条映射索引](docs/legal-mapping.md)）
- **实时进度与互动复核**：
  - [详细进度仪表盘](https://lean-cn-law.com/docs/dashboard.html)（八大法律部门覆盖矩阵、基础形式化 vs 逐条深度形式化拆解、五通道去重漏斗）
  - [疑似漏洞复核中心](https://lean-cn-law.com/defects/index.html)（按双桶复核状态、八大部门、是否附带 Lean 4 证明与关键词即时筛选，一键直达复核）
- **路线图与参与共建**：
  - [演进路线图与优先认领队列](https://lean-cn-law.com/docs/roadmap.html)（[Markdown 原稿](docs/ROADMAP.md)）
  - [多轮独立复核与收敛记录](https://lean-cn-law.com/docs/audit-log.html)（[Markdown 原稿](docs/audit-log.md)）
  - [参与共建与线索提交指南](https://lean-cn-law.com/docs/contributing.html)（[Markdown 原稿](CONTRIBUTING.md)）

---

## 四、参与共建

欢迎法学研究者、立法工作者、实务律师、财税与人力从业者，以及关注法律细节的读者通过以下方式参与：

### 方式一：不会写代码？3 分钟用自然语言参与法学复核（零代码门槛）

**不需要会写代码，没有 GitHub 账号也可以参与。** 打开[按问题复核](https://lean-cn-law.com/review.html)搜索熟悉的法律，点「进入核对」，写下一句“这里漏了一个例外，换成这种情形，结果就变了”，再点「复制给协作者」发给邀请人或[社区邮箱](mailto:hello@lean-cn-law.com)即可；是否公开、如何署名完全由您决定。手头已有法学 AI、MCP 或知识库时，也可让助手先[批量备料](docs/review/README.md)，再由您逐题判断。

- **公开参与法学复核**：打开在线 [**疑似漏洞复核中心**](https://lean-cn-law.com/defects/index.html) 按部门法筛选任意一条候选线索，或前往 [`legal-review` 待复核队列](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Alegal-review) 与[「法学复核表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal_review.yml)，结合实务与司法解释在评论区用自然语言指出误报、已填补情形或有意留白即可。社区法学复核完全平等，不设任何头衔或等级区分。
- **提交法条漏洞或算例冲突线索**：使用[「法律漏洞线索表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=defect_lead.yml)，写下涉及的法条、具体数字例子与修改建议即可（如涉及真实案件，请先匿名脱敏）。
- **提名整部法规或专题赛道**：使用[「法规与专题赛道表单」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=statute_track.yml)提名整部法规或跨省对比专题；认领任务请使用 [GitHub Projects 认领看板](https://github.com/orgs/lean-cn-law/projects/1)，架构与方案讨论请前往 [GitHub Discussions](https://github.com/lean-cn-law/lean-cn-law/discussions)（完整 3 分钟零代码参与指南见 [`CONTRIBUTING.md`](CONTRIBUTING.md)）。

### 方式二：三句话提示词，让 AI 助手带你完成一次贡献

将下方三句话直接发给支持读取仓库的 AI 助手（**Claude Code、Codex、Cursor、Antigravity、OpenCode、WorkBuddy、千问、DeepSeek、豆包**等）。**不懂法律、不会编程也可以原样发送**；如已有明确关注方向，可顺手补一句“我做劳动争议，只想判断一个实务问题”或“我想帮忙跟进社区讨论”：

```text
请读 https://github.com/lean-cn-law/lean-cn-law 最新 main 的 AGENTS.md 和 .agents/skills/lean-cn-law-start/SKILL.md。
结合路线图和社区进展，查重后直接做完并验证一个有价值的专题，只有部分材料也请先交付能核对的结果。
需要我判断时再问，代我公开发布前先确认。
```

仓库内置的[六个官方技能](.agents/skills/README.md)会按您的目标自动分工：能运行代码的助手会查重、按专题实现并完成验证；仅用浏览器也可直接从[抽三题试试](https://lean-cn-law.com/pilot.html)或[按问题复核](https://lean-cn-law.com/review.html)开始，指出一处会改变判断的条件（草稿留在本地，点击题目内的反馈链接即可公开参与）。

### 方式三：加入微信交流群（诚邀法学专业人士与维护者）
当前社区贡献十分活跃，维护团队急需更多**法学研究者、实务律师、立法/司法工作者与开源维护者**共同参与法条复核、PR 评审与第三阶段批量流水线建设。欢迎扫码加入 **Lean CN Law 社区微信群**：

<p>
  <img src="site/assets/wechat-group-qr.png" width="220" alt="Lean CN Law 社区微信群二维码">
</p>

> 微信群二维码 7 天内有效（若已过期，欢迎在 [GitHub Issues](https://github.com/lean-cn-law/lean-cn-law/issues) 留言提醒我们刷新；学术合作、法学复核或公共联系也可直接致信社区官方邮箱 [`hello@lean-cn-law.com`](mailto:hello@lean-cn-law.com)）。

---

## 五、与其他开源项目的关系

### 与美国同类项目 `lexifina/lean-us-law` 的直接对比

- **[`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)** 以大规模自动化浅层结构翻译为主线，将美国联邦法典快速映射为结构化 Lean 骨架，但整体不深入逐条可执行语义建模，也缺少成体系的人工法学复核闭环。
- **本项目（LEAN-CHINA-LAW）** 在此基础上走出一条**广度与深度并重、机器证明与法学复核闭环**的路线：既已完成全国 300 部现行法律 100% 基础形式化、静态体检与 584 部国务院行政法规静态基线，又同步打通了全网 Z3 数值边界求解、数千项纯内核逐条深度形式化语义证明、修法草案事前压力测试（如《企业破产法》2026 年修订草案二审稿），以及面向法学界的零代码在线复核中心与双轨公众/研究报告。

### 中文及大中华区形式化法学开源生态

我们长期关注并尊重中文及大中华区法律形式化与开放法学社区的同行探索（完整生态许可核查与合作记录见 [`reports/peer_ecosystem_integration.md`](reports/peer_ecosystem_integration.md)）：

- **[`lexifina/china-law`](https://github.com/lexifina/china-law)**：高质量归档中国法律法规历史修订版本，本仓库底层批量语料接口与其保持数据兼容。
- **[`vespertinewater/PRCLaw`](https://github.com/vespertinewater/PRCLaw)**（MIT）：纯 Lean 4.36.0 建模《民法典》动产担保顺位病理与三阶分离字典序代数；我们已在严守 MIT 协议与完整归属（见 [`NOTICE`](NOTICE)）的前提下，将其深度重构集成至[动产与功能担保顺位模块](CnLaw/Semantics/CivilCommercial/Property/MovableSecurityPriority.lean)。
- **[`hrf666666/china-tax-lean`](https://github.com/hrf666666/china-tax-lean)**（MIT）：覆盖中国 18 税种与征管流程模型；我们已在剥离外部数学库依赖、按现行税法层级校正并保留完整 MIT 归属（见 [`NOTICE`](NOTICE)）后，深度重构集成至[税种注册与征管双轨模块](CnLaw/Semantics/Economic/Taxation/PeerTaxAdministration.lean)。
- **[`laubeing-droid/legal-math-modeling`](https://github.com/laubeing-droid/legal-math-modeling)**：侧重统一法律数学框架与多法域法理建模。
- **[`ctf714/lean-china-law`](https://github.com/ctf714/lean-china-law)**：纯 Lean 4 分片验证中央级法规互引与过时表述。
- **[`ai-yang/china-law-lean-atlas`](https://github.com/ai-yang/china-law-lean-atlas)**：面向《民法典》与三部税法的交互式规则图谱与跨条文检查。
- **[`OdeenChang/cn-law-lean`](https://github.com/OdeenChang/cn-law-lean)**：面向海量法规语料的跨法失效援引与循环引用静态核查。
- **[`futuremeng/OpenLaw`](https://github.com/futuremeng/OpenLaw)**：Go + SQLite 离线开放法律知识库与规则快照探索。
- **[`yanadsl/tw-law-lean`](https://github.com/yanadsl/tw-law-lean)**：面向中国台湾地区法规体系的静态引用核验工具链。
- **[`Witmanyin/lean-macau-law`](https://github.com/Witmanyin/lean-macau-law)**：面向中国澳门特别行政区法律文本的 Lean 形式化探索。

---

## 六、常见问题（Q&A）

**Q1：像“公序良俗”“情节严重”这类模糊概念，机器怎么判断？平时看着很清楚的词，遇到新案子不也可能变模糊吗？**

我们绝不让机器替法官判断“什么算违背公序良俗”。遇到这类弹性概念时，代码里只留出一个空白接口，现实中到底算不算，完全交给人来认定；但只要法官给出“是”或“否”的结论，后面该怎么走（比如合同无效、财产返还、和其他条款怎么衔接），机器就能严格检查逻辑通不通。

另外，我们也知道再普通的词在极端新案子里都可能产生歧义（比如历史上著名的“番茄算蔬菜还是水果”之争），靠一张词表不可能提前穷举。因此仓库里的模糊词清单只是基础提示，在具体建模时，所有现实定性一律留作外部输入，机器只检查定性之后的推演和计算（详见 [相关讨论 #20](https://github.com/lean-cn-law/lean-cn-law/issues/20)）。

**Q2：怎么保证 Lean 代码忠实于自然语言法条？如果翻译漏了前提，把正常条文误报成漏洞怎么办？**

这是整个项目最难解决的问题。拿黎曼猜想来说，可以把它的命题和形式化陈述放在一起，请人核对两者说的是不是同一件事。面对成千上万条成文法，逐条请人审查 Lean 代码的工作量就很大了。法条还常有隐含前提，需要结合司法解释和立法原意来读。

所以我们采取**漏斗式把关**。先让 AI 交叉检查翻译，再把模型中找到的反例、算术断崖或冲突引用列出来，附上法条、建模前提和可复现的证明。这样，法学研究者、实务律师和开源社区可以把精力放在具体问题上：这个场景在实务中成立吗？是法条确有需要改进的地方，还是我们翻译时漏掉了前提？

比如《民法典》第 1121 条的同时死亡推定，初版模型只看一方有没有其他继承人。读者指出，这句话要把双方放在一起读。这个意见可以直接拿来查代码：补上对另一方的判断，再看原来的“双方都被推定先死”还能不能推出。复核过程见 [#19](https://github.com/lean-cn-law/lean-cn-law/issues/19)，修订稿见 [#25](https://github.com/lean-cn-law/lean-cn-law/pull/25)。再如《公司法》第 52 条、第 66 条失权减资表决分母问题，法学社区指出须结合体系解释，并查明市场监管总局国市监注发〔2026〕5号登记规范（2026 年 5 月 1 日起施行）已明确扣除失权股权、以剩余表决权计三分之二（章程另有规定的从其规定）。我们随即将其移出已确认空白统计，并沉淀为[通用多解释内核](CnLaw/Kernel/Interpretation.lean)，从结构上防止单一字面读法被误报为无条件漏洞（见 [#160](https://github.com/lean-cn-law/lean-cn-law/issues/160)、[#169](https://github.com/lean-cn-law/lean-cn-law/issues/169) 与[决策记录](docs/decisions.md)）。

**Q3：这个项目能用来“自动判案”，或者检查过去的判决书对不对吗？**

不能，我们也不打算做这个。真实判案涉及证据采信、事实认定、情理衡平和法官裁量，远远超出纯规则推演的范围。这个项目只盯着**法律条文本身**——检查法条内部有没有逻辑矛盾、遗漏分支、算错账或过时引用，服务于科学立法和法学研究。不过，在第三阶段的深度复核里，我们会引入指导性案例、人民法院案例库和公开脱敏判决书来**反向校准我们的法条建模**（修正写得太死的误报），并实证核查同一条文边界在实务中是否真的引发了“同案不同判”。

**Q4：这套方法只适合中国这样的大陆法系吗？英美等普通法系行不行？**

只要有成文法，就能用这套方法，区别只是发挥作用的范围不同。法律推理可以分成两步：第一步是“这条规则适用于眼前这个案子吗？”，第二步是“如果适用，能推出什么结论？”。在普通法系里，第一步很依赖过往判例，但第二步依然可以交给机器严格检验，照样能筛查成文法的逻辑和算术漏洞——事实上，我们一开始就是受到美国联邦法律项目 [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) 的直接启发。

**Q5：宪法、法律、行政法规、地方性法规之间的效力高低和冲突，也能检查吗？**

非常适合。中国《立法法》规定的上下位法效力关系，本身就是一套非常清晰的层级规则，特别适合用逻辑代码来表达。我们已经在底层加入了基础的位阶检查，接下来会把《立法法》和更多层级法规纳入进来，做跨法冲突扫描。

**Q6：我既不懂 Lean 也不懂编程（或者我不懂法律），也能参与吗？**

完全可以。懂法律的朋友可以帮我们把关法条理解、挑出误报、提名值得检查的新法规；懂编程或数学的朋友可以写解析脚本和证明；就算两者都不熟，直接复制上面“参与共建”里的那段话发给你的 AI 助手，或阅读 [3 分钟零代码参与指南](CONTRIBUTING.md)，就能轻松迈出第一步。

**Q7：上世纪 80 年代就有人尝试过“法律专家系统”但大多失败了，你们和当年有什么本质区别？**

当年法律专家系统折戟，主要卡在三道硬墙上：靠人工逐条编码耗时数年根本追不上修法、堆砌大量 `if-else` 分支只能覆盖零散个案、以及试图替法官作价值判断。今天我们的路线在这三个维度上完全不同：

- **编译方式不同**：由大语言模型批量完成法条结构化初稿，再通过“条文路径存在 + 原文逐字匹配 + 引用闭合”三道确定性硬门禁自动拦杀幻觉，把过去数年的手工编码压缩到天级甚至小时级。
- **推理工具不同**：我们不用脆弱的逐案 `if-else` 规则表，而是用 Lean 4 定理证明器在全称空间上做数学证明，直接覆盖无穷多种输入并自动逼出深藏在临界缝隙里的反例。
- **边界定位不同**：我们从不试图替代人类法官——凡“情节严重”“合理期限”等需要情理衡平的开放纹理条款，一律显式留作人工输入接口，机器只死磕算式、期限、顺位与引用关系等刚性规则。

**Q8：算税费、查法条冲突，用普通 Python 脚本不就能做吗？为什么非要上 Lean 4？**

普通 Python 脚本本质上只能做“有限样例测试”：哪怕跑完一万组工资、股权或投票数额，依然可能漏掉藏在某个极端临界值里的断崖。Lean 4 是数学定理证明器，能提供普通脚本做不到的三项硬保障：

- **对无穷输入做全称证明**：不仅能找出具体反例，更能严格证明一条修法补丁对**任意**合法工资、工龄、持股比例或表决人数都彻底消除倒挂，也能直接证明纯整数比例下的逻辑无解性（例如《选举法》第 31 条等差额候选人离散比例边界）。
- **编译期静态引用闭合**：全库数千条跨法、跨司法解释的引用关系在编译期即获内核证明，不存在漏跑某个测试分支导致失效引用蒙混过关。
- **在类型系统中锁死规范效力层级**：将具有法律拘束力的全国性法律、行政法规、司法解释与不具拘束力的学理观点在类型层面严格分开，从结构上杜绝下位规则或无权解释静默覆盖上位法。

**Q9：法律实务很大程度上靠人的执行、证据采信与法官裁量，把成文法形式化到底有什么现实价值？**

成文法形式化从不替代法官的自由裁量、律师的庭审博弈或现实执行，它补上的是现代法治与法律科技长期缺失的另一块基石——一个**零幻觉的确定性规则内核**。在日常办案、合规审查和法律 AI 问答中，纯概率生成的大模型经常出现同一问题两次回答自相矛盾、算错补偿或税费、漏掉关键但书要件甚至凭空编造法条的问题。把刚性法律条文沉淀为经数学证明器逐条核验的规则内核后，律师、立法者和法律 AI 在核查请求权基础、诉讼时效、清偿顺位与金额公式时，就能获得“算必无误、引必有据”的可靠支撑。从更长远的研究视野看，围绕证明责任分配、证据规则与事实不确定性的形式化认识论（formal epistemology），也是计算法学值得持续探索的前沿方向。

**Q10：把法律漏洞公开出来，会不会被人拿去钻空子？**

恰恰相反。真正有动机且有资源钻法条空子的逐利者，早就凭借专业信息差在暗处套利；把潜伏在法条临界点里的算术断崖、程序盲区和罚则倒挂透明地公开出来，反而能够打破信息不对称，让普通劳动者、纳税人和中小当事人提前避开不公平的暗坑，同时为立法机关与司法机关提供清晰、可复现的修法证据，推动漏洞在阳光下得到及时修补。这也正是软件安全领域“负责任公开披露（Responsible Disclosure）”与科学立法公开征求意见的通行逻辑。

---

## 七、贡献者、版权协议与免责声明

一次提交、一条评论、一则 Discussion 回复或一张公开看板草稿都算贡献。感谢每位参与者！[贡献者名单](site/assets/contributors.json)按 GitHub 用户名排序，每人展示一次。

<a id="contributors"></a>

<!-- contributors:start -->
<table>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/1152405245hwc-coder">
        <img src="https://avatars.githubusercontent.com/u/279400421?v=4&amp;s=96" width="64" height="64" alt="1152405245hwc-coder" /><br />
        <sub><b>@1152405245hwc-coder</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Acfufu">
        <img src="https://avatars.githubusercontent.com/u/73582072?v=4&amp;s=96" width="64" height="64" alt="Acfufu" /><br />
        <sub><b>@Acfufu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alan-yahya">
        <img src="https://avatars.githubusercontent.com/u/67372285?v=4&amp;s=96" width="64" height="64" alt="alan-yahya" /><br />
        <sub><b>@alan-yahya</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alexfanzong">
        <img src="https://avatars.githubusercontent.com/u/252719942?v=4&amp;s=96" width="64" height="64" alt="alexfanzong" /><br />
        <sub><b>@alexfanzong</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/asecond001">
        <img src="https://avatars.githubusercontent.com/u/45568874?v=4&amp;s=96" width="64" height="64" alt="asecond001" /><br />
        <sub><b>@asecond001</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Athanasy-uni">
        <img src="https://avatars.githubusercontent.com/u/72398914?v=4&amp;s=96" width="64" height="64" alt="Athanasy-uni" /><br />
        <sub><b>@Athanasy-uni</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/baiyu-bit">
        <img src="https://avatars.githubusercontent.com/u/369393859?v=4&amp;s=96" width="64" height="64" alt="baiyu-bit" /><br />
        <sub><b>@baiyu-bit</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Charlie-Wang-03">
        <img src="https://avatars.githubusercontent.com/u/133667618?v=4&amp;s=96" width="64" height="64" alt="Charlie-Wang-03" /><br />
        <sub><b>@Charlie-Wang-03</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/ChenfaZheng">
        <img src="https://avatars.githubusercontent.com/u/80394200?v=4&amp;s=96" width="64" height="64" alt="ChenfaZheng" /><br />
        <sub><b>@ChenfaZheng</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/congwen-dotcom">
        <img src="https://avatars.githubusercontent.com/u/319395646?v=4&amp;s=96" width="64" height="64" alt="congwen-dotcom" /><br />
        <sub><b>@congwen-dotcom</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/crazywoola">
        <img src="https://avatars.githubusercontent.com/u/100913391?v=4&amp;s=96" width="64" height="64" alt="crazywoola" /><br />
        <sub><b>@crazywoola</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/GarrisonDivision">
        <img src="https://avatars.githubusercontent.com/u/143795476?v=4&amp;s=96" width="64" height="64" alt="GarrisonDivision" /><br />
        <sub><b>@GarrisonDivision</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/HDH666">
        <img src="https://avatars.githubusercontent.com/u/64251988?v=4&amp;s=96" width="64" height="64" alt="HDH666" /><br />
        <sub><b>@HDH666</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/jiashenggu">
        <img src="https://avatars.githubusercontent.com/u/32376856?v=4&amp;s=96" width="64" height="64" alt="jiashenggu" /><br />
        <sub><b>@jiashenggu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/King-ty">
        <img src="https://avatars.githubusercontent.com/u/56447783?v=4&amp;s=96" width="64" height="64" alt="King-ty" /><br />
        <sub><b>@King-ty</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/laazy">
        <img src="https://avatars.githubusercontent.com/u/27678339?v=4&amp;s=96" width="64" height="64" alt="laazy" /><br />
        <sub><b>@laazy</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LaugHan">
        <img src="https://avatars.githubusercontent.com/u/41116918?v=4&amp;s=96" width="64" height="64" alt="LaugHan" /><br />
        <sub><b>@LaugHan</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LianghongMo">
        <img src="https://avatars.githubusercontent.com/u/119024240?v=4&amp;s=96" width="64" height="64" alt="LianghongMo" /><br />
        <sub><b>@LianghongMo</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/linbing110">
        <img src="https://avatars.githubusercontent.com/u/202642616?v=4&amp;s=96" width="64" height="64" alt="linbing110" /><br />
        <sub><b>@linbing110</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Luminous50">
        <img src="https://avatars.githubusercontent.com/u/367756206?v=4&amp;s=96" width="64" height="64" alt="Luminous50" /><br />
        <sub><b>@Luminous50</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/maix00">
        <img src="https://avatars.githubusercontent.com/u/59402841?v=4&amp;s=96" width="64" height="64" alt="maix00" /><br />
        <sub><b>@maix00</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/mengmengjiang1999">
        <img src="https://avatars.githubusercontent.com/u/37472162?v=4&amp;s=96" width="64" height="64" alt="mengmengjiang1999" /><br />
        <sub><b>@mengmengjiang1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/messyqokee">
        <img src="https://avatars.githubusercontent.com/u/59786486?v=4&amp;s=96" width="64" height="64" alt="messyqokee" /><br />
        <sub><b>@messyqokee</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Nimm0ny">
        <img src="https://avatars.githubusercontent.com/u/256015767?v=4&amp;s=96" width="64" height="64" alt="Nimm0ny" /><br />
        <sub><b>@Nimm0ny</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Penryn-wu">
        <img src="https://avatars.githubusercontent.com/u/317384188?v=4&amp;s=96" width="64" height="64" alt="Penryn-wu" /><br />
        <sub><b>@Penryn-wu</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/picasso250">
        <img src="https://avatars.githubusercontent.com/u/1884104?v=4&amp;s=96" width="64" height="64" alt="picasso250" /><br />
        <sub><b>@picasso250</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/RichardHuang0001">
        <img src="https://avatars.githubusercontent.com/u/92980576?v=4&amp;s=96" width="64" height="64" alt="RichardHuang0001" /><br />
        <sub><b>@RichardHuang0001</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/ripple-zhu">
        <img src="https://avatars.githubusercontent.com/u/367739163?v=4&amp;s=96" width="64" height="64" alt="ripple-zhu" /><br />
        <sub><b>@ripple-zhu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/SamirXueFCIPS">
        <img src="https://avatars.githubusercontent.com/u/369047295?v=4&amp;s=96" width="64" height="64" alt="SamirXueFCIPS" /><br />
        <sub><b>@SamirXueFCIPS</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/scruple2026">
        <img src="https://avatars.githubusercontent.com/u/281195729?v=4&amp;s=96" width="64" height="64" alt="scruple2026" /><br />
        <sub><b>@scruple2026</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Sierror0908">
        <img src="https://avatars.githubusercontent.com/u/168181687?v=4&amp;s=96" width="64" height="64" alt="Sierror0908" /><br />
        <sub><b>@Sierror0908</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/sunyufeilaw">
        <img src="https://avatars.githubusercontent.com/u/135318101?v=4&amp;s=96" width="64" height="64" alt="sunyufeilaw" /><br />
        <sub><b>@sunyufeilaw</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/SZULIN02">
        <img src="https://avatars.githubusercontent.com/u/360780132?v=4&amp;s=96" width="64" height="64" alt="SZULIN02" /><br />
        <sub><b>@SZULIN02</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/taohuang1998th-droid">
        <img src="https://avatars.githubusercontent.com/u/269095561?v=4&amp;s=96" width="64" height="64" alt="taohuang1998th-droid" /><br />
        <sub><b>@taohuang1998th-droid</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/TingRubato">
        <img src="https://avatars.githubusercontent.com/u/29974463?u=90e21a077d5b1efdfafeeaac39060291cc8ec705&amp;v=4&amp;s=96" width="64" height="64" alt="TingRubato" /><br />
        <sub><b>@TingRubato</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/tongkeliu">
        <img src="https://avatars.githubusercontent.com/u/119164437?v=4&amp;s=96" width="64" height="64" alt="tongkeliu" /><br />
        <sub><b>@tongkeliu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Trut2110">
        <img src="https://avatars.githubusercontent.com/u/178450668?v=4&amp;s=96" width="64" height="64" alt="Trut2110" /><br />
        <sub><b>@Trut2110</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/vexpaer">
        <img src="https://avatars.githubusercontent.com/u/57309907?u=d3853c894a65da5f03e6b0f3231fe89f401f0f98&amp;v=4&amp;s=96" width="64" height="64" alt="vexpaer" /><br />
        <sub><b>@vexpaer</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/w1ndz321">
        <img src="https://avatars.githubusercontent.com/u/106135010?v=4&amp;s=96" width="64" height="64" alt="w1ndz321" /><br />
        <sub><b>@w1ndz321</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/weartem13">
        <img src="https://avatars.githubusercontent.com/u/146886523?v=4&amp;s=96" width="64" height="64" alt="weartem13" /><br />
        <sub><b>@weartem13</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/WenjieChenfromChina">
        <img src="https://avatars.githubusercontent.com/u/159882841?v=4&amp;s=96" width="64" height="64" alt="WenjieChenfromChina" /><br />
        <sub><b>@WenjieChenfromChina</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/xueli142">
        <img src="https://avatars.githubusercontent.com/u/186011366?v=4&amp;s=96" width="64" height="64" alt="xueli142" /><br />
        <sub><b>@xueli142</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/YinkaiYu">
        <img src="https://avatars.githubusercontent.com/u/104674783?v=4&amp;s=96" width="64" height="64" alt="YinkaiYu" /><br />
        <sub><b>@YinkaiYu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/youwei16">
        <img src="https://avatars.githubusercontent.com/u/40784982?v=4&amp;s=96" width="64" height="64" alt="youwei16" /><br />
        <sub><b>@youwei16</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/yuhaodi11-maker">
        <img src="https://avatars.githubusercontent.com/u/297318140?v=4&amp;s=96" width="64" height="64" alt="yuhaodi11-maker" /><br />
        <sub><b>@yuhaodi11-maker</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/zaenzhang">
        <img src="https://avatars.githubusercontent.com/u/23573175?v=4&amp;s=96" width="64" height="64" alt="zaenzhang" /><br />
        <sub><b>@zaenzhang</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Zhen1999">
        <img src="https://avatars.githubusercontent.com/u/64884652?v=4&amp;s=96" width="64" height="64" alt="Zhen1999" /><br />
        <sub><b>@Zhen1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/zhoukirk">
        <img src="https://avatars.githubusercontent.com/u/197412012?v=4&amp;s=96" width="64" height="64" alt="zhoukirk" /><br />
        <sub><b>@zhoukirk</b></sub>
      </a>
    </td>
  </tr>
</table>
<!-- contributors:end -->

- **开源协议**：本项目代码、验证模型与研究文档采用 **Apache License 2.0**（详见 [`LICENSE`](LICENSE)）；`corpus/` 目录内收录的中国法律法规与司法解释原文依据《中华人民共和国著作权法》第五条第（一）项属于公有领域文件（详见 [`NOTICE`](NOTICE)）。
- **免责声明**：本项目全部内容仅用于立法技术研究、法学教育交流与公共讨论，**不构成任何具体案件、劳动争议、遗产分配或税务申报的正式法律意见、律师建议、税务筹划方案或司法裁判依据**。现实个案请结合全部证据材料、最新有效规定与专业律师、税务师意见处理。

## 八、Star History

[![GitHub Star 数量随时间的变化](https://api.star-history.com/svg?repos=lean-cn-law/lean-cn-law&type=Date)](https://www.star-history.com/#lean-cn-law/lean-cn-law&Date)
