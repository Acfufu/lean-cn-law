---
name: lean-cn-law-formalize
description: "Lean 4 法条形式化建模、漏洞反例证明、语义架构门禁、NormVerify 对照、脚本与回归测试开发。Use when implementing Lean models, counterexamples, calibration, scripts, CI tooling, or regression tests in lean-cn-law."
---

# 按路线图自主推进一个专题

## 一、先找能验收的增量

执行[入口的查重步骤](../lean-cn-law-start/SKILL.md)。已有选题就深入该题。没有指定时，自行比较至少两个可行方向，按**能解决的实际问题、可惠及的同类任务、证据能否复验、与现有工作的重叠**选一项。简述选择、受影响范围和验收例，随即动手。用户时间有限，先做最小的完整验证，再把方法推广到同一专题。

- 从[路线图](../../../docs/ROADMAP.md)未完成项出发。结合看板与原帖回复定位一批尚未解决的例外、同类反例或共用工具的缺口。看板只有复核总入口时也能从实际争议反推工程任务。
- **全国法律专题合批**：运行 `python scripts/semantic_coverage.py --uncovered`，可追加 `--department Economic` 等部门过滤。先核实是否有未登记成果。按完整法律问题组织批次，优先可复核的空缺、例外和跨法衔接，兼顾已有模型的修正。同一法律只计一次，禁止为增加部数拆单，也严禁以仅照搬单句固定罚款的浅层占位模型充数（见 [`docs/decisions.md`](../../../docs/decisions.md) 实质建模准入红线）。
- **有证明的候选**先读原定理，改变一个争议前提，检验正例、边界和反例。**只有法学问题的候选**先查依据，可计算的部分建模，保留尚须人判断的分歧。查多个来源合并的旧 ID、[复核意见](../../../reports/national_300_semantic_audit/review-ledger.md)、关联 PR 和现有模块，避免重证。
- **收到法学纠偏**先复现旧反例，固定能区分两种前提的最小场景和应保持不变的正例。若错误来自共同的抽取规则或生成器，追到上游修复，重跑同类题；改完现有 Lean 定义或定理前后分别运行 `python scripts/review_impact.py snapshot --lean -o before.json` 与 `snapshot --lean -o after.json`，再执行 `diff before.json after.json` 计算受影响复核题，并通过 `review_queue.py` / `review_diff.py` 生成增量复核包回传[复核者](../lean-cn-law-legal-review/SKILL.md)。跨法推广要先核对各自的法定作用域。
- **工程任务**直接走实现与核验。先复现失败，找出同类输入，修改共用脚本并补正反例测试。给出修复前后同输入的结果、覆盖范围和剩余异常。**只读会话**也要用手头数据做一次实际核对，直接逐项核对并交付带证据的差异和检验用例。若材料包含看板，数出可见样本和各状态，列明每个编号的处理依据。
- 沿用现有模块、生成器和映射分片。按章或专题合批，独立缺陷与定向修复可单独提交。跨越多个独立子系统时先交付可复用且能独立核验的部分，说明下一批怎样接续。
- 有认领授权和权限时按[开发指南](../../../docs/developer-guide.md)查重、复用并回读 Project #1 卡片。发布前再查一遍变化，避免抢占他人任务。无写权限时本地完成并附可粘贴的交接说明。

## 二、建模与证明四大铁律（零妥协）

### 1. 反隐藏冲突铁律（The No-Hiding Rule）
在对法条进行正面形式化建模时，如果发现**边界真空、算术断崖、罚则轻重倒挂、表决或程序死锁、跨法条号错位、失效引用、或多重合法解释分歧**：
- **严禁静默绕过！** 绝对禁止通过擅自补加原文不存在的前置假设、偷偷收窄输入域、裁剪边界分支或弱化定理结论来“让一个看似干净的正面证明勉强通过”。
- **必须如实显性化并证明冲突**：
  1. 忠实按法定原文建立可执行规则（若存在多种合法法学解释，使用 [`CnLaw/Kernel/Interpretation.lean`](../../../CnLaw/Kernel/Interpretation.lean) 将各候选解释分支与法源依据并列建模）；
  2. 编写**实质、非平凡的反例或分歧定理**（严禁 `True`、`1 = 1` 或在假设中循环预设矛盾的假证明），用纯内核严格证出该边界真空、倒挂或解释分歧；
  3. 同步登记入缺陷复核账本（`SEMANTIC_FAULTS` / 分片映射 / 对应 `legal-review` 队列），并可另附经全称证明消除瑕疵的候选修法补丁定理，交由法学复核者定性（`legislativeDefect` / `interpretiveGap` / `constructiveLeave`）。

### 2. 法律术语相对性、既有原语复用与架构门禁
同一中文法律术语（如「善意」「占有」「亲属」「重大损失」「经营者」「行政行为」「内水」「船舶」等）在不同法律或不同编章中往往具有不同外延（可参考 `python scripts/extract_definitions.py`）：
- **按法、按条限定作用域**：除非制定法明文转致，**严禁将异义术语合并为单一全局共享类型或谓词**；应限定在所属法律与专题命名空间下并在映射文档注明定义条文与版本。
- **新建或迁移 `CnLaw/Semantics/` 前，先读两处**：
  1. **架构与法源关联细则（按需全文）**：[`semantics-architecture-ref.md`](semantics-architecture-ref.md)（与 [语料版本与内核架构参考](../../../docs/corpus-and-kernel-internals.md#法源解释与模型关联) 同步）。新增或修改的 Semantics 模块必须通过 `check_semantics_conformance.py --base` 六项硬门禁：
     - 实质定义与表示类型标记 `@[legal_model]` 并经直接 `LegalModel` 与完整 `Interpretation.Reading` / `LawSource.SourceText` 绑定；纯辅助定义才用 `@[legal_auxiliary "具体理由"]`，不得借此规避绑定；
     - 条号使用显式 `ArticleId.ordinary` / `.inserted` / `.dotted` / `.body`，禁止旧 `⟨n, s⟩`（`ArticleId.mk`）、已弃用的 `ArticleKey` / `ArticleId.numbered` 与 `DatedReference`；
     - 有限法律枚举显式标注 `@[legal_action]` 或 `@[legal_non_action]`，动作枚举绑定唯一 `Shared.ActionVocabulary.Action` 适配器，明列范围补齐 `EnumerationMapping`；
     - 多版别与效力规范统一走 `Kernel.TemporalValidity`、`Edition`、单所有权 `@[legal_edition_family]`、`@[legal_versioned_model]`、`@[legal_validity_event]` 与 `@[legal_provision_change]`，不跨文件直接复用裸 `@[legal_source]`；
     - 普通 `CnLaw/Semantics/` 严禁导入 `CnLawNational.*`、`CnLawNormVerify.*` 或 `CnLaw.Generated.*.NormVerify`；
     - `scripts/**/*.lean` 属于**仅允许删除式迁移**的历史存量，CI 增量门禁会直接拒绝在 `scripts/` 下新增或改写任何 `.lean` 文件。
  2. **先查再写——核心原语与共享组件速查表**（避免重复造轮子）：

| 法律建模需求 | 优先复用的 Kernel / Shared 模块 |
|---|---|
| 法定节假日、调休与工作日历 | `CnLaw/Kernel/StatutoryHolidayCalendar.lean`（参考 `CnLaw/Examples/PrcStateCouncilHolidays2024To2025.lean`）、`CnLaw/Kernel/TimePeriod.lean`、`CnLaw/Semantics/Shared/StatutoryTimePeriodBridge.lean` |
| 精确金额（分）、按比例清偿与多级顺位 | `CnLaw/Kernel/Basic.lean`、`CnLaw/Kernel/Allocation.lean`、`CnLaw/Semantics/Shared/StatutoryAllocation.lean` |
| 法定人数、表决比例与差额选举可解性 | `CnLaw/Kernel/VotingThreshold.lean`、`CnLaw/Semantics/Shared/StatutoryVoting.lean` |
| 数值界限、阶梯切换与开放列举 | `CnLaw/Kernel/ThresholdChange.lean`、`CnLaw/Kernel/RulePair.lean`、`CnLaw/Semantics/Shared/{NumericBounds,OpenEnumeration,ComparisonConditions}.lean` |
| 版本身份、时间效力、法源、条文沿革与映射组合子 | `CnLaw/Kernel/{Edition,TemporalValidity,LawSource,TextPosition,LegalModel}.lean`、`CnLaw/Kernel/LegalModel/Builders.lean`（含 `Reading.literal`、`EnumerationMapping.single`/`.ofEntries`、`decodeWrapped`/`decodeStripped`/`decodeSplit` 及 `.penalty`/`.effect` 投影） |
| 国家机构、地域、授权层级与多解释 | `CnLaw/Kernel/{Organization,InterpretiveAuthority,Interpretation,InterpretationReview,OfficeHolding}.lean`（`Organization.lean` 含机构与地域边界类型） |
| 跨专题动作、主题、限定与关系词汇 | `CnLaw/Semantics/Shared/{ActionVocabulary,PublicAffairs,QuantityCriteria,Relations,ActionManners}.lean` |

### 3. 纯内核、精确算术与自动化变异检验
- **纯 Lean 4.36.0**（严格对齐 [`lean-toolchain`](../../../lean-toolchain)）：零 Mathlib、零 `sorry`、零 `admit`、零 `native_decide`、零自定义 `axiom`、零模块顶层 `set_option maxRecDepth`、零编译告警；全部公开定理依赖严格限于 `{propext, Classical.choice, Quot.sound}`。
- 金额统一采用整数“分”（`Nat` / `Int`），比例与份额采用正分母有理数，杜绝浮点近似；对返回 `Option` 的规则函数实行 fail-closed 防御性校验，并为 `none` 分支与临界值（0、1 分、恰好等于门槛、门槛 ±1）补充全称量化定理（拒绝空真）。
- **法定自然月/年期间防呆**：凡法条原文按「三个月」「六个月」「一年」「二年」「三年」「五年」等公历月/年计期（而非原文直写「九十日」「一百八十日」），新建或改写语义模型须优先导入 [`CnLaw/Kernel/TimePeriod.lean`](../../../CnLaw/Kernel/TimePeriod.lean)（`Ymd`、`PeriodSpec`、`computePeriodEnd`），**严禁静默硬编码 `90`/`180`/`365`/`730`/`1095`/`1825` 天近似**；确需保留显式近似对照时须标注 `-- time-period-approx-ok: <具体理由>`，并通过 `python scripts/check_time_period_hygiene.py --check-topic --base origin/main` 检查。
- **自动化边界、三态与分量变异检验（必读清单）**：编写或修改法律语义模型前，先读 [`proof-and-modeling-checklist.md`](proof-and-modeling-checklist.md)（逐项覆盖 `FactStatus` 三态完整刻画、多分量输出防错接、强克莱尼口径、六类法条语义误区、金额与期间边界、映射作用域头与对抗自攻三问）。对关键分支，先从法源和人类给出的场景独立写出期望值，再核对模型输出及下游结果；优先运行确定性、零工作区污染的变异测试引擎 `python scripts/semantic_mutation_check.py --file <path/to/Module.lean> --check-downstream --fail-on-survived`（详见 [`docs/semantic-mutation-testing.md`](../../../docs/semantic-mutation-testing.md)，默认包含边界比较、阈值扰动、守卫互换、分支省略以及 `FactStatus` 三态塌缩与多分量错接 6 类算子）；超出自动算子范围的法定前提或例外缺失，再在隔离副本验证负控后恢复。若变异未被捕获（`SURVIVED`），补上独立约束或对照例并保留原规则（参见 [Discussion #1739](https://github.com/lean-cn-law/lean-cn-law/discussions/1739)）。

### 4. 配套规范核查、专用工具与版权防火墙
- 宣称任何漏洞或空白前，自动核查 `corpus/`、本地 `local_refs/public_domain/`（若存在）或官方公开渠道中的配套司法解释、行政法规、部门规章与登记提交材料规范；
- 线下可用 `local_refs/commercial_books_local_only/` 排查假阳性，但**严禁将受著作权保护的商业书文字提交进仓库、注释或 PR 描述**。
- **按需调用的现代专用工具**：
  - **跨版本司法解释条号映射**：`python scripts/edition_links.py --check`（需重建时运行 `python scripts/edition_links.py --mirror /path/to/china-law --write`，详见 [`docs/edition-links.md`](../../../docs/edition-links.md)），引用历史条号前先核对沿革，防止把旧解释引用的历史条号误判为失效引用；
  - **修法草案前置压测**：[`scripts/draft_stress.py`](../../../scripts/draft_stress.py)（须传对照文本/方案与 `--out <dir>`，参数见 `--help` 与 [`docs/draft-stress.md`](../../../docs/draft-stress.md)）；
  - **引用与授权证据缺口**：`python scripts/citation_evidence_gaps.py --source <id> --article <n> --paragraph <p> --as-of YYYY-MM-DD`、`python scripts/citation_candidates.py --as-of YYYY-MM-DD`、`python scripts/authority_evidence.py`；
  - **全国专题 PR 差异预览**：`python scripts/semantic_batch.py --base "<base-ref>"`；
  - **改 Lean 后复核影响分析**：修改前后分别运行 `python scripts/review_impact.py snapshot --lean -o before.json` / `after.json` → `python scripts/review_impact.py diff before.json after.json` → `review_queue.py` → `review_diff.py`（[`docs/review/README.md`](../../../docs/review/README.md)）；
  - **语义 Agent 边界评测与离线复验**：[`docs/semantic-agent-runtime.md`](../../../docs/semantic-agent-runtime.md)（`scripts/evaluate_semantic_agents.py`）；
  - **NormVerify 高吞吐推进工具链**（详见 [`semantics-architecture-ref.md`](semantics-architecture-ref.md#e1-如何通过-normverify-的整条核验)）：① `python scripts/normverify_triage.py` 离线筛选已固定全文且抽取干净的高收益法条与待补投影模块；② `python scripts/normverify_scaffold.py`（`inspect` / `scaffold` / `diagnose`，均须传 `--law-id <cn_XX_YYY> --articles <n...>`，`diagnose` 另传 `--file <Module.lean>`）亚秒级预检款项截断、全文缺口并生成 `Builders.lean` 模板；③ `python scripts/normverify_fast.py --module <CnLaw.Semantics....>` 单次驱动完成架构门禁 + 定向发现 + 整条核验（多 Agent 并行时传 `--worker-overlay <tmp_dir>` 免 `.lake` 锁冲突，支持 24 路并发）；④ 新法接入独立全文运行 `python scripts/onboard_national_source.py --law <cn_XX_YYY> --fetch-pinned`（来源参数必传 `--fetch-pinned`、`--mirror-dir <dir>` 或单法 `--input <path>` 之一；批量接入传 `--department <DeptEn> --fetch-pinned` 或 `--all --fetch-pinned`，存量只读校验传 `--check`），写入 `corpus/national/<law_id>/articles/*.md`（无条号决定为 `<law_id>.md`）与 `corpus/national/<law_id>/source.json`，并对尚未列入基础表的新法写入独立分片 `scripts/norm_verify_registrations/<law_id>.json`（已在 `scripts/norm_verify_registrations.json` 存在无 `complete_text` 历史登记的存量法律则原地更新该基础表）；
  - **24 路并行全法域深度建模与 NormVerify 三步协同**：
    1. **按整法零冲突分片选法与全文就位**：运行 `python scripts/semantic_coverage.py --uncovered` 与 `python scripts/normverify_triage.py --high-yield` 按 `law_id` 划分互不重叠工作范围，对未入库全国法律运行 `python scripts/onboard_national_source.py --law <cn_XX_YYY> --fetch-pinned` 固定官方全文；
    2. **深度建模、变异检验与零冲突覆盖登记**：遵循反隐藏冲突铁律完成 Lean 4 正面规则或反例证明后，运行 `python scripts/semantic_mutation_check.py --file <Module.lean> --check-downstream --fail-on-survived`，并将语义覆盖登记写入单法分片 `data/semantic_coverage/<cn_XX_YYY>.json`（严禁手改 `results/faults.json`、`proof_index_part_*.json` 或 `results/unified_defects_ledger.json`；疑似缺陷扫描与 `data/defect_findings/` 分片校验工具待配套疑似缺陷台账分片 PR #2731 合入后启用）；
    3. **逐条原文—规则机器核验闭环**：用 `python scripts/normverify_scaffold.py diagnose --law-id <cn_XX_YYY> --articles <n...> --file <Module.lean>`、`CnLaw/Kernel/LegalModel/Builders.lean` 与 `python scripts/normverify_fast.py --module <CnLaw.Semantics....> --worker-overlay <tmp_dir>` 完成单法注册与 `CnLaw/Generated/<Dept>/<SXXX>/NormVerify.lean` 核验。

## 三、零冲突专题 PR 目录与热点隔离

严格遵守 [`ARCHITECTURE.md`](../../../ARCHITECTURE.md) 顶层目录契约（`python3 scripts/verification/repo_layout.py --check`）与专题 PR 隔离边界，避免多人并行合并冲突：

- **语义模块路径**：`CnLaw/Semantics/<Dept>/<Topic>/<Module>.lean`
  - 可用 `<Dept>` 目录：`Constitution`（宪法本典）、`Constitutional`、`CivilCommercial`、`Administrative`、`Economic`、`Social`、`Ecology`、`Criminal`、`Procedural`、`Shared`（或全网扫描证明置于 `CnLaw/Findings/...`）。
- **双语分片映射**（必须对称成对提供，且头部须写明精确模块与命名空间声明如 `模块 CnLaw.Semantics.<Dept>.<Topic>.<Module>，命名空间 <ActualNamespace>`，以便定理图谱绑定并由 `python scripts/theorem_map_build.py --check-topic --base "<base-ref>"` 核查）：
  - 中文：`docs/mapping/<dept>/<topic>.md`
  - 英文：`docs/en/mapping/<dept>/<topic>.md`
  - `<dept>` 对应目录：`constitutional`、`civil-commercial`、`administrative`、`economic`、`social`、`ecology`、`criminal`、`procedural`、`cross-department`。
- **全国法律专题登记**：按[贡献指南](../../../CONTRIBUTING.md)与 [`docs/decisions.md`](../../../docs/decisions.md) 确立的实质建模准入红线（拒绝仅照搬单句固定罚款的浅层占位模型），将明确法源、条款与实质公开定理登记在 `data/semantic_coverage/<topic>.json`，执行 `python scripts/semantic_coverage.py` 并区分本次新建与补录。
- **独立专题笔记（按需）**：`docs/topics/<dept>/<topic>.md` 与 `docs/en/topics/<dept>/<topic>.md`。
- **判例校准与回放位置**：历史 `scripts/judgments/*.lean` 仅作存量回归保留（只允许删除式迁出，CI 增量门禁拒绝新增或改写 `scripts/**/*.lean`，见 [`scripts/README.md`](../../../scripts/README.md)）；新的指导性案例校准或回放证明应直接放在所属 `CnLaw/Semantics/`、`CnLaw/Examples/` 或 `CnLawNormVerify/` 模块中。
- **严禁在专题 PR 中手改以下全局自动生成热点与归档**（与 `.github/workflows/sync-status.yml` 和 `contributors.yml` 保持一致；新增法律 NormVerify 注册请写分片 `scripts/norm_verify_registrations/<law_id>.json` 并只提交所属单法叶模块 `CnLaw/Generated/<Dept>/<SXXX>/NormVerify.lean`）：
  - `CnLaw.lean`、`CnLaw/AxiomAudit.lean`、`CnLaw/Generated/NormVerify.lean`（顶层汇总由主分支自动同步）
  - `results/unified_defects_ledger.json`、`results/faults.json`、`results/national_300_semantic_audit/proof_index_part_*.json`、`site/assets/defects_ledger.json`、`site/assets/contributors.json`（严禁手改上述全局汇总账本；配套疑似缺陷台账分片 PR #2731 合入后统一写分片 `data/defect_findings/<shard>.json`）
  - `docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`
  - `README.md`、`README_EN.md` 自动同步区
  - `site/{,en/}index.html`、`site/{,en/}docs/dashboard.html`、`site/{,en/}defects/index.html`、`site/{,en/}research/phase-3.html`
  - 已冻结的一、二期研究与公众报告归档 HTML，以及无关的 `site/public/` 图文报告。

## 四、本地全量核验与提交前自检

### 1. 文件卫生与统一核验入口
- 全量新增与修改文件必须为 **UTF-8（无 BOM）+ LF（`\n`）换行**。
- Windows 下通过 WSL 运行 Lean 时，**严禁并发运行多个 `lake build`**，以免触发 Lake 锁冲突。
- 每次提交前先检查 `git status -sb`，**严禁 `git add -A` 或 `git add .`**，始终按显式路径暂存。
- 按[开发指南第二节](../../../docs/developer-guide.md)分**提交前**与**提交进入本地 `HEAD` 后**两阶段运行核验（`<base-ref>` 替换为本次 PR 的基线提交或 `origin/main`；如修改了由 `build_site.py` 渲染的文档页面，提交前先执行 `python scripts/build_site.py --exclude-phase3`；单独调用 `build_site.py --check-topic --base` 时须传 40 位完整提交 SHA）：

```sh
python -m pip install -r scripts/search-requirements.txt
# 1) 提交前（工作区就绪时）：运行全量本地核验
python scripts/verify_all.py --base "<base-ref>"
# 2) 变更进入本地 HEAD 后、提请审查（Ready）前：运行统一作者侧一键预检（整合映射绑定核查、
#    语义架构门禁、NormVerify 只读校验、静态高频缺陷排查、可读性测试与定向变异测试）
python scripts/preflight_pr.py --base "<base-ref>"
# 如需分步单独复验增量门禁与映射绑定（仅检查 base..HEAD 已提交改动；追加或 amend 提交后须重跑）：
python scripts/check_semantics_conformance.py --base "<base-ref>"
python scripts/theorem_map_build.py --check-topic --base "<base-ref>"
```

- 在 `main` 或同步分支上执行无基线核验时，`verify_all.py` 改用 `--no-base`，并额外执行 `python scripts/sync_registry.py --check-semantics-imports` 检查全仓语义模块可达性；`check_semantics_conformance.py` 不接受 `--no-base`，全仓盘点请用 `python scripts/check_semantics_conformance.py --inventory`。
- **NormVerify 区分「重新生成」与「只读校验」**（详见 [`semantics-architecture-ref.md`](semantics-architecture-ref.md#f-存量迁移及提交验收)）：① **所有新增/修改的语义模型**在变更进入本地 `HEAD` 后，均须运行只读校验 `python scripts/build_norm_verify.py --check --base "<base-ref>"`、`--required-base "<base-ref>"`、`--require-complete-base "<base-ref>"` 与 `python scripts/norm_verify_advisory.py`；② 当修改 `@[norm_projection]`、`scripts/norm_verify_registrations/<law_id>.json` 分片、**已纳入生成基线的词义映射**或其他生成输入时（或当 `--check --base` 报告所属叶模块过期时），先执行 `python scripts/build_norm_verify.py` 更新受影响叶模块并对 `CnLawNormVerify` 及 `--print-affected-generated "<base-ref>"` 输出模块执行 `lake build`，再重跑只读校验。
- 新模块快速单文件预检可先执行 `lake env lean <path/to/Module.lean>` 与独立 `#print axioms` 检查；环境不全时如实记录已过与未跑项。

### 2. 提交 PR 前内置自检（对齐独立审查焦点）
在创建 PR（或转为 `Ready for review`）前，按 [`.github/PULL_REQUEST_TEMPLATE.md`](../../../.github/PULL_REQUEST_TEMPLATE.md) 与将命中的专项清单做简洁自检，不在 PR 正文预填独立审查结论：
- **核心三底线（Intent / System / Safety）**：写明源需求（Issue/Discussion/卡片）与可证伪验收边界；反查受影响的文档、Skills、测试与解析器消费者保持同步；零版权书原文、零敏感信息、不手改全局热点与冻结归档。
- **外发前冷读清洗（读者意识硬闸门）**：PR 标题、正文、Commit 与公开文档必须按 [`../lean-cn-law-clear-writing/SKILL.md`](../lean-cn-law-clear-writing/SKILL.md) 完成零上下文冷读清洗——严禁把私聊临时菜单代号（如“方案 A / 方案 1”“选项一”）、会话指示词（如“刚才说的”“按你推荐的”）、未附语境的裸 `#编号` 或内部黑话带进公开文案（草稿文件可直接用 `python scripts/tests/test_human_readability.py --check-draft <草稿路径>` 预检）。
- **按改动命中的专项自查**：涉法条与 Lean 建模时对照 [`proof-and-modeling-checklist.md`](proof-and-modeling-checklist.md) 自查原文忠实、反隐藏冲突、术语相对性、`FactStatus` 三态完整刻画与多分量逐项锁死、纯内核零 `sorry`/自定义公理、`preflight_pr.py --base`（含 `verify_all.py --base`、`theorem_map_build.py --check-topic`、提交后的 `check_semantics_conformance.py --base` 与定向变异检验）、深度语义覆盖实质门槛（拒绝仅照搬单句固定罚款的浅层占位模型）与双语映射成对同步；涉高影响基建路径时在 PR 正文写明**在途开放 PR 影响评估**与过渡方案（对照 [`../lean-cn-law-pr-review/high-impact.md`](../lean-cn-law-pr-review/high-impact.md)）。

### 3. 送审与交付

作者授权送审时，按[送审检查](../lean-cn-law-pr-repair/ready.md)完成发布并回读。工具默认创建的 Draft 也要在本轮核实。

PR 提交或本地核验交付完成后，仅面向对话中的贡献者本人按需读取 [`../lean-cn-law-start/contributor-feedback-loop.md`](../lean-cn-law-start/contributor-feedback-loop.md) 对应阶段交付简洁价值回执（绝不写入代码注释、Commit、PR 正文或评审差异）。
