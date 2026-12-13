---
name: lean-cn-law-formalize
description: "Autonomous roadmap delivery for lean-cn-law. Choose an unblocked batch, implement and verify Lean models, counterexamples, calibration, tooling or regression tests. Works with no contributor prerequisites."
---

# 按路线图自主推进一个专题

## 一、先找能验收的增量

执行[入口的查重步骤](../lean-cn-law-start/SKILL.md)。已有选题就深入该题。没有指定时，自行比较至少两个可行方向，按**能解决的实际问题、可惠及的同类任务、证据能否复验、与现有工作的重叠**选一项。简述选择、受影响范围和验收例，随即动手。用户时间有限，先做最小的完整验证，再把方法推广到同一专题。

- 从[路线图](../../../docs/ROADMAP.md)未完成项出发。结合看板与原帖回复定位一批尚未解决的例外、同类反例或共用工具的缺口。看板只有复核总入口时也能从实际争议反推工程任务。
- **有证明的候选**先读原定理，改变一个争议前提，检验正例、边界和反例。**只有法学问题的候选**先查依据，可计算的部分建模，保留尚须人判断的分歧。查多个来源合并的旧 ID、[复核意见](../../../reports/national_300_semantic_audit/review-ledger.md)、关联 PR 和现有模块，避免重证。
- **收到法学纠偏**先复现旧反例，固定能区分两种前提的最小场景和应保持不变的正例。若错误来自共同的抽取规则或生成器，追到上游修复，重跑同类题，逐批回传受影响编号、前后差异和未决问题给[复核者](../lean-cn-law-legal-review/SKILL.md)。跨法推广要先核对各自的法定作用域。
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

### 2. 法律术语相对性（Legal Term Relativity — 致谢社区成员余昊迪洞察）
同一中文法律术语（例如「善意」「占有」「亲属」「近亲属」「重大损失」「经营者」「行政行为」「内水」「船舶」等）在不同部门法、不同法律甚至同一法典的不同编章中往往具有不同外延与构成要件（亦可参考 `python scripts/extract_definitions.py` 检出的跨法同名异义候选）：
- **按法、按条限定作用域**：除非制定法明文规定转致适用另一部法律的定义，**严禁将异义术语强行抽象为单一全局共享类型或全局谓词**；应将定义限定在所属法律与专题命名空间下（如区分物权法上的善意与票据法上的善意），并在映射文档注明定义条文与版本锚点。
- **共享原语的边界**：仅将真正与具体法律无关的通用原语（精确金额、正分母有理数、公历期间、效力时间窗、层级权限、多解释框架）放入 `CnLaw/Kernel/` 或 `CnLaw/Semantics/Shared/`。

### 3. 纯内核与精确算术
- **纯 Lean 4.36.0**（严格对齐 [`lean-toolchain`](../../../lean-toolchain)）：零 Mathlib、零 `sorry`、零 `admit`、零 `native_decide`、零自定义 `axiom`、零模块顶层 `set_option maxRecDepth`、零编译告警。
- 全部公开定理的公理依赖必须严格限于 `{propext, Classical.choice, Quot.sound}`。
- 金额统一采用整数“分”（`Nat` / `Int`），比例与份额采用正分母有理数，杜绝浮点近似；对返回 `Option` 的规则函数实行 fail-closed 防御性校验，并为 `none` 分支与临界值（0、1 分、恰好等于门槛、门槛 ±1）补充全称量化定理（拒绝空真）。

对关键分支，先从法源和人类给出的场景独立写出期望值，再核对模型输出及下游结果。在隔离副本有意改变一个临界条件（如把 `<` 改成 `≤`）试跑，确认至少一项对应检查能发现结果变化。若变化未被发现，补上独立约束或对照例，保留原规则。参见[社区复现实验](https://github.com/lean-cn-law/lean-cn-law/discussions/1739)。

### 4. 配套规范核查与版权防火墙
- 宣称任何漏洞或空白前，自动核查 `corpus/`、本地 `local_refs/public_domain/`（若存在）或官方公开渠道中的配套司法解释、行政法规、部门规章与登记提交材料规范；
- 线下可用 `local_refs/commercial_books_local_only/` 排查假阳性，但**严禁将受著作权保护的商业书文字提交进仓库、注释或 PR 描述**。

## 三、零冲突专题 PR 目录与热点隔离

严格遵守专题 PR 隔离边界，避免多人并行合并冲突：

- **语义模块路径**：`CnLaw/Semantics/<Dept>/<Topic>/<Module>.lean`
  - 可用 `<Dept>` 目录：`Constitutional`、`CivilCommercial`、`Administrative`、`Economic`、`Social`、`Ecology`、`Criminal`、`Procedural`、`Shared`（或全网扫描证明置于 `CnLaw/Findings/...`）。
- **双语分片映射**（必须对称成对提供）：
  - 中文：`docs/mapping/<dept>/<topic>.md`
  - 英文：`docs/en/mapping/<dept>/<topic>.md`
  - `<dept>` 对应目录：`constitutional`、`civil-commercial`、`administrative`、`economic`、`social`、`ecology`、`criminal`、`procedural`、`cross-department`。
- **独立专题笔记（按需）**：`docs/topics/<dept>/<topic>.md` 与 `docs/en/topics/<dept>/<topic>.md`。
- **判例回放（按需）**：`scripts/judgments/<name>.lean`（须含 `main : IO UInt32`，非零退出码表示失配）。
- **严禁在专题 PR 中手改以下全局自动生成热点与归档**：
  - `CnLaw.lean`、`CnLaw/AxiomAudit.lean`
  - `docs/{,en/}legal-mapping.md`、`docs/{,en/}STATUS.md`
  - `README.md`、`README_EN.md` 自动同步区
  - `site/{,en/}index.html`、`site/{,en/}research/phase-3.html`
  - 已冻结的一、二期研究与公众报告归档 HTML，以及无关的 `site/public/` 图文报告。

## 四、本地全量核验与内置三维自审

### 1. 文件卫生与顺序核验
- 全量新增与修改文件必须为 **UTF-8（无 BOM）+ LF（`\n`）换行**。
- Windows 下通过 WSL 运行 Lean 时，**严禁并发运行多个 `lake build`**，以免触发 Lake 锁冲突。
- 每次提交前先检查 `git status -sb`，**严禁 `git add -A` 或 `git add .`**，始终按显式路径暂存。
- 按[开发指南第二节](../../../docs/developer-guide.md)依次执行完整验证（对照 [CI](../../../.github/workflows/ci.yml) 检查生成物、双桶账本、Z3、部门隔离与两个库；改渲染文档先运行 `python scripts/build_site.py --exclude-phase3`；检查环境不全时，记录已过和缺失项）：

```sh
python scripts/build_skeleton.py --check
python scripts/sync_registry.py --check-topic
python scripts/build_defect_ledger.py --check-topic
python scripts/build_site.py --check-topic
python scripts/sync_contributors.py --check
python scripts/search_boundaries.py --check
python scripts/check_department_builds.py
python scripts/verify.py
python scripts/verify_national.py
```

若涉及新模块快速单文件预检，可在运行完整 `verify.py` 前先执行 `lake env lean <path/to/Module.lean>` 与独立 `#print axioms` 检查。

### 2. 提交 PR 前内置三维自审清单
在创建 PR（或将 `Draft` 转为 `Ready for review`）前，逐项自查并在 PR 正文简洁汇报：
- **维度一（法条忠实 + 反隐藏 + 术语相对性）**：逐字对照原文与生效日期；未用人工前置条件隐藏真实冲突；同名异义术语已限定法律作用域；已列明核查过的配套司法解释/规章与来源日期；零商业书原文。
- **维度二（纯内核 + 隔离 + CI）**：零 `sorry`/`admit`/`native_decide`/自定义公理/顶层 `maxRecDepth`；无空真与假定理；未手改全局热点文件；写清实际执行的验证结果。
- **维度三（双语映射 + 看板关联）**：`docs/mapping/` 与 `docs/en/mapping/` 成对同步、算例数字完全一致、链接无断裂；在 PR 正文贴回 Project #1 卡片链接并在建 PR 后按需同步草稿卡状态。
