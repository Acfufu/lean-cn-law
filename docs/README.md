# 文档系统总导航（Documentation Index）

本页为 `lean-cn-law` 文档体系的唯一入口索引，按“长期宪法 → 协作手册 → 动态路线图与状态 → 核心验证报告 → 部门法分片与专题笔记”五层组织，严格隔离长期准则与动态阶段数据。[English Index](en/README.md)

> **零代码 3 分钟参与法学复核**：律师、法官与法学院师生无需编程，直接前往 [**《疑似漏洞复核中心》**](https://lean-cn-law.com/defects/index.html) · [**详细进度仪表盘**](https://lean-cn-law.com/docs/dashboard.html) · [**3 分钟自然语言 + AI 参与指南**](../CONTRIBUTING.md) · [**官方 Agent Skills 套件**](../.agents/skills/README.md) · [**`legal-review` 待复核队列**](https://github.com/lean-cn-law/lean-cn-law/issues?q=is%3Aissue+is%3Aopen+label%3Alegal-review) · [**GitHub Projects 认领看板**](https://github.com/orgs/lean-cn-law/projects/1) · [**GitHub Discussions 讨论区**](https://github.com/lean-cn-law/lean-cn-law/discussions)。

---

## 一、最高宪法与治理决策（长期稳定）

| 文档 | 定位 |
|---|---|
| [`AGENTS.md`](../AGENTS.md) | **仓库最高宪法与红线**：法条忠实度、纯内核零 `sorry`、公理审计、批量 PR 粒度、热点隔离、归档纯度与独立审查原则 |
| [`GOVERNANCE.md`](../GOVERNANCE.md) | **开源治理与合规规范**：角色分工、零冲突专题 PR、Stacked PR 协作、版权与 DMCA 防火墙（`local_refs/` 隔离规则） |
| [`docs/decisions.md`](decisions.md) | **项目决策日志（全体维护者共治）**：平等提炼并记录各位 Maintainer 与负责人确立的架构、三层使命、定性、版本与兼容性决策 |

## 二、贡献者与工程操作手册（长期稳定）

| 文档 | 定位 |
|---|---|
| [`CONTRIBUTING.md`](../CONTRIBUTING.md) | **3 分钟零代码律师/法学生参与指南（Human-in-the-Loop）**、社区协作规范与 Lean 4 / Python PR 核验流程 |
| [`.agents/skills/README.md`](../.agents/skills/README.md) | **官方 Agent Skills 套件与三句话入口**：覆盖统一分流、法学复核、高自治 Lean 4 建模、部门/单法负责人统筹、渐进式独立 PR 审查、RSI 治理与读者意识清晰写作 |
| [`ARCHITECTURE.md`](../ARCHITECTURE.md) | **仓库目录契约与架构不变量（权威入口）**：顶层目录唯一正交职责、大小写规则、跨层边界、运维/工具文档落点与 CI 布局门禁 |
| [`docs/architecture.md`](architecture.md) | 早期四层形式化设计与 `lexifina/lean-us-law` / `china-law` 生态对标说明 |
| [`docs/developer-guide.md`](developer-guide.md) | 环境配置、全量校验流水线、分片构建、离线引用反查与新增法规操作指南 |
| [`docs/runbooks/national-z3-replay.md`](runbooks/national-z3-replay.md) | **运维值守手册（`docs/runbooks/`）**：每周全国 Z3 边界独立重放的运行范围、故障处置与本地复验 |
| [`docs/tooling/`](tooling/) | **离线工程工具契约（`docs/tooling/`）**：模型边界回放、Norm 标注一致率核对与原文盲标抽样说明 |
| [`docs/corpus-and-kernel-internals.md`](corpus-and-kernel-internals.md) | **进阶架构参考**：全国目录对账、固定版本与点号条文、组织/公历/有理数瀑布内核及 `NormVerify` 深度规范 |
| [`docs/maintainer-playbook.md`](maintainer-playbook.md) | 维护者概览手册：扁平平等共治、PR 分流、渐进式独立审查入口、Fork CI 核准、CODEOWNERS 分工、维护者与负责人 RSI 治理（[`scripts/repo_rsi_digest.py`](../scripts/repo_rsi_digest.py)）与发版规范 |
| [`docs/external-identifiers.md`](external-identifiers.md) | 跨法域法条标识（`/cn/...`）与 `lexifina/awesome-formal-law` 互操作字段说明 |

## 三、演进路线图、实时进度与交互式复核中心（动态更新）

| 文档 / 门户页 | 定位 |
|---|---|
| [`docs/ROADMAP.md`](ROADMAP.md) | 三层使命评估框架、四阶段战略演进蓝图、第三阶段四轨纵深里程碑与长期认领入口 |
| [`docs/STATUS.md`](STATUS.md) | **自动同步的实时仪表盘**（由 `scripts/sync_registry.py --sync-status` 生成，勿手改数字） |
| [在线详细进度仪表盘](https://lean-cn-law.com/docs/dashboard.html)（[`site/docs/dashboard.html`](../site/docs/dashboard.html)） | **官方八大法律部门覆盖矩阵**、基础形式化 vs 深度语义建模拆解、跨来源线索去重进展与纯内核公理审计 |
| [在线《疑似漏洞复核中心》](https://lean-cn-law.com/defects/index.html)（[`site/defects/index.html`](../site/defects/index.html)） | **零代码法学复核工作台**（区分“已人工复核确认”与“机器筛出待人工复核”，数据源 [`results/unified_defects_ledger.json`](../results/unified_defects_ledger.json)，由 [`scripts/build_defect_ledger.py`](../scripts/build_defect_ledger.py) 确定性构建） |
| [按问题复核](https://lean-cn-law.com/review.html) · [抽三题试试](https://lean-cn-law.com/pilot.html)（[`docs/review/README.md`](review/README.md)） | **按问题引导的零代码复核试点**：四类日常法学问题抽题试手、完整示范案例（[`docs/review/examples.md`](review/examples.md)）与可复现分流说明 |

## 四、核心研究报告、内部技术报告与跨法复核记录

| 文档 | 定位 |
|---|---|
| [`reports/national_310_static_audit.md`](../reports/national_310_static_audit.md) | **内部技术报告**：全国 300 部现行法律零大模型文本与引用核查（附[九大部门法定义评审包](../reports/expert_review_packets/)） |
| [`reports/national_300_semantic_audit/README.md`](../reports/national_300_semantic_audit/README.md) | **内部技术报告与认领队列**：全国 300 部现行法律双推理模型全量语义对照排查与复筛分部门核查清单（附[393 项法学复核追踪表](../reports/national_300_semantic_audit/review-ledger.md)） |
| [`reports/national_300_norm_coverage.md`](../reports/national_300_norm_coverage.md) | **内部技术报告**：全国 300 部现行法律逐条原文规范库（`Norm` IR）全量编译覆盖报告 |
| [`docs/element-evaluation.md`](element-evaluation.md) | **六字段规范要件盲评基线**：从 Lean 编译库回读 48,546 条规范评测 1,930 款样本与人工独立双标裁定接入指南（附[参考集设计](element-reference.md)与[评测总表](../reports/element_evaluation.md)） |
| [`reports/national_300_z3_audit.md`](../reports/national_300_z3_audit.md) | **内部技术报告**：全国 300 部现行法律全网 Z3 数值与边界求解扫描报告（附 [`NationalZ3Discoveries.lean`](../CnLaw/Findings/NationalZ3Discoveries.lean)） |
| [`reports/peer_ecosystem_integration.md`](../reports/peer_ecosystem_integration.md) | **内部技术报告**：国内中文形式化法学开源生态（MIT / Apache-2.0）兼容深融与纯内核重构记录 |
| [`results/admin_regs/summary.json`](../results/admin_regs/summary.json) | **行政法规文本与引用核查基线**：584 部现行国务院行政法规确定性扫描与线索统计 |
| [`reports/admin_regs_z3_audit.md`](../reports/admin_regs_z3_audit.md) | **行政法规全网数值边界求解报告**：584 部现行国务院行政法规 Z3 数值求解、95 处高置信发现与 62 条 Lean 4 证明（附 [`AdminRegsZ3Discoveries.lean`](../CnLaw/Findings/AdminRegsZ3Discoveries.lean)） |
| [`reports/ji_static_audit.md`](../reports/ji_static_audit.md) | **两高司法解释全网文本与引用核查报告**：727 件目录 / 576 件现行有效司法解释扫描、80 处线索与 71 项 Lean 4 证成（附 [`JudicialInterpAudit.lean`](../CnLaw/Generated/JudicialInterpAudit.lean)） |
| [`docs/guiding-case-calibration.md`](guiding-case-calibration.md) | **最高法指导性案例回放校准指南**：12 件里程碑指导性案例导入 15 个实定法模块回放与 37 条校准定理（附[逐案校准报告](../reports/guiding_case_calibration.md)） |
| [`docs/local-filing-review.md`](local-filing-review.md) | **地方立法备案审查与六省市横向比较指南**：《立法法》越权备案审查契约与六省市婚育假期对照模型（32 条纯内核定理） |
| [`docs/semantic-mutation-testing.md`](semantic-mutation-testing.md) | **Lean 4 语义证明变异测试指南**：零原地改写隔离式语义变异检验引擎与 8 大部门 80.8% 击杀率基准（附[实测报告](../reports/semantic_mutation_benchmark.md)） |
| [`docs/admin-version-regression.md`](admin-version-regression.md) | **行政法规相邻版本数值回归**：1,301 个历史正文版本数值门槛回归、经营者集中双版本 Lean 证明与历史异文核对（附[逐项回归表](../reports/admin_version_regression.md)） |
| [`scripts/repo_rsi_digest.py`](../scripts/repo_rsi_digest.py) | **协作体检与持续改进引擎（RSI）**：PR 流动性、合并热点、高信噪比队列与结构性根治指标采集脚本 |
| [`reports/legislative_predictive_power.md`](../reports/legislative_predictive_power.md) | **内部技术报告**：基于 `lexifina/china-law` 立法史的修法预测力实证回测 |
| [`reports/china_law_upstream_errata.md`](../reports/china_law_upstream_errata.md) | 上游 `lexifina/china-law` 对账与勘误清单 |
| [`docs/findings-for-public.md`](findings-for-public.md) | 现行登记发现与法学三类定性总表（同步渲染至在线站点） |
| [`docs/legal-mapping.md`](legal-mapping.md) | 法条条文 ↔ Lean 4 定理全量双向映射索引（专题增量请写入 [`docs/mapping/`](mapping/README.md) 分片目录） |
| [`docs/amendment-proposals.md`](amendment-proposals.md) | 候选修法补丁与 2026 年《企业破产法》二审稿事前压力测试对照 |
| [`docs/draft-stress.md`](draft-stress.md) | **立法草案事前压力测试引擎（命令行原型）**：新旧草案条文对照、下游引用回查、Z3 分段表断崖求解与 Lean 4 算术重放（附[《劳动合同法》回放](reports/draft-labor.md)与[合成分段表示例](reports/draft-schedule.md)） |
| [`docs/interpretation-crosscheck.md`](interpretation-crosscheck.md) | 配套司法解释与登记发现的双向复核清单 |
| [`docs/judicial-links.md`](judicial-links.md) | **两高司法解释条号联核与跨版本对齐**：727 个两高目录关联 393 项候选（附[24 项优先初读](judicial-triage.md)、[跨版本历史条号说明](edition-links.md)、[联核总表](../reports/judicial_links.md)与[定位变化表](../reports/edition_links.md)） |
| [`docs/rule-pairs.md`](rule-pairs.md) | 跨法条逻辑冲突与 Z3 + Lean 自动反例见证记录 |
| [`docs/audit-log.md`](audit-log.md) | 历次独立交叉审查与收敛归档日志 |

## 五、分片映射目录与部门法专题笔记索引

> **归档规范**：专题 PR 的法条与定理映射统一写入 [`docs/mapping/<dept>/`](mapping/README.md)（及 [`docs/en/mapping/<dept>/`](en/mapping/README.md)）；**所有独立的部门法单题研究笔记统一归档在 `docs/topics/<dept>/`**（及 `docs/en/topics/<dept>/`），保持 `docs/` 根目录整洁清晰。

- **司法解释与商事综合专题（根目录主索引）**：[`civil-judicial-interpretations.md`](civil-judicial-interpretations.md)、[`labor-judicial-interpretations.md`](labor-judicial-interpretations.md)、[`commercial-rules.md`](commercial-rules.md)
- **宪法与立法法（v0.2.0 已归档固定路径）**：[`legislation-law.md`](legislation-law.md)（2023 年《立法法》120 条逐条索引）、[`legislation-foundations.md`](legislation-foundations.md)、[`legislation-npc.md`](legislation-npc.md)、[`legislation-local.md`](legislation-local.md)、[`legislation-review.md`](legislation-review.md)
- **民法商法专题（`docs/topics/civil-commercial/`）**：[`company-audit-committee.md`](topics/civil-commercial/company-audit-committee.md)、[`continuation-loan.md`](topics/civil-commercial/continuation-loan.md)、[`death-insurance-consent.md`](topics/civil-commercial/death-insurance-consent.md)、[`protection-order.md`](topics/civil-commercial/protection-order.md)、[`submandate.md`](topics/civil-commercial/submandate.md)、[`civil-voidable-grounds.md`](topics/civil-commercial/civil-voidable-grounds.md)、[`civil-invalid-consequences.md`](topics/civil-commercial/civil-invalid-consequences.md)、[`civil-conditions-and-terms.md`](topics/civil-commercial/civil-conditions-and-terms.md)
- **经济法与财税专题（`docs/topics/economic/`）**：[`tax-recovery.md`](topics/economic/tax-recovery.md)、[`small-low-profit-cit.md`](topics/economic/small-low-profit-cit.md)、[`domestic-annual-tax-base.md`](topics/economic/domestic-annual-tax-base.md)、[`domestic-annual-final-tax.md`](topics/economic/domestic-annual-final-tax.md)、[`domestic-annual-settlement.md`](topics/economic/domestic-annual-settlement.md)、[`domestic-annual-tax-acceptance.md`](topics/economic/domestic-annual-tax-acceptance.md)、[`domestic-annual-tax-rows.md`](topics/economic/domestic-annual-tax-rows.md)、[`five-year-loss-carryforward.md`](topics/economic/five-year-loss-carryforward.md)、[`nonresident-equity-installments.md`](topics/economic/nonresident-equity-installments.md)、[`advertising-carryforward.md`](topics/economic/advertising-carryforward.md)、[`business-entertainment-adjustment.md`](topics/economic/business-entertainment-adjustment.md)、[`production-machine-depreciation.md`](topics/economic/production-machine-depreciation.md)、[`public-benefit-donation.md`](topics/economic/public-benefit-donation.md)、[`wage-and-welfare-adjustment.md`](topics/economic/wage-and-welfare-adjustment.md)、[`vat-rate-edges.md`](topics/economic/vat-rate-edges.md)、[`vat-domestic-output.md`](topics/economic/vat-domestic-output.md)、[`vat-current-settlement.md`](topics/economic/vat-current-settlement.md)、[`vat-additional-credit.md`](topics/economic/vat-additional-credit.md)、[`vat-credit-transition.md`](topics/economic/vat-credit-transition.md)、[`vat-credit-carryforward.md`](topics/economic/vat-credit-carryforward.md)
- **刑法专题（`docs/topics/criminal/`）**：[`criminal-fine.md`](topics/criminal/criminal-fine.md)、[`criminal-recidivism.md`](topics/criminal/criminal-recidivism.md)、[`criminal-surrender-merit.md`](topics/criminal/criminal-surrender-merit.md)、[`criminal-capacity-leniency.md`](topics/criminal/criminal-capacity-leniency.md)、[`criminal-spatial-jurisdiction.md`](topics/criminal/criminal-spatial-jurisdiction.md)、[`criminal-accomplice-liability.md`](topics/criminal/criminal-accomplice-liability.md)
- **诉讼程序法专题（`docs/topics/procedural/`）**：[`admin-appeal-hearing.md`](topics/procedural/admin-appeal-hearing.md)、[`civil-appeal-panel.md`](topics/procedural/civil-appeal-panel.md)、[`civil-income-execution.md`](topics/procedural/civil-income-execution.md)
- **注册会计师法（2026 年修正）** [`cpa-2026-amendment.md`](topics/economic/cpa-2026-amendment.md)
