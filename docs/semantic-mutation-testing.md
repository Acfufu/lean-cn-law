# Lean 4 法律语义证明变异测试指南（Semantic Proof Mutation Testing）

配套实验[用 Lean 反例修正本地模型提出的定理](semantic-llm-repair.md)支持无需模型的离线复验。

[变异测试引擎](../scripts/semantic_mutation_check.py) · [8 大法律部门实测报告](../reports/semantic_mutation_benchmark.md) · [机器基准数据](../results/semantic_mutation/benchmark.json) · [单元测试](../scripts/tests/test_semantic_mutation_check.py) · [English](en/semantic-mutation-testing.md)

在 [Discussion #1739](https://github.com/lean-cn-law/lean-cn-law/discussions/1739) 中，社区贡献者 `@zaenzhang` 提出了一个直击法律形式化验证核心的问题：**当法律语义模型中的关键条件被错误改写、甚至已经改变最终法律计算结果时，现有的 Lean 4 定理能否及时发现？**

以《劳动合同法》第 19 条试用期上限函数 `maxProbationMonths` 为例：在固定期限劳动合同恰满 3 个月的边界上，仅将 `if m < 3 then 0` 改成 `if m ≤ 3 then 0`，下游《劳动合同法》第 83 条超期试用赔偿就会从 0 元跳变为 8,000 元，而原有模块与下游模块的全部定理仍能编译通过。原因并不神秘——既有定理锁住了 35/36 个月的断崖，却没有锁住 3 个月的起点；下游赔偿定理又直接复用上游函数，导致变化沿依赖链条无声传播。

为了把这一洞察转化为常态化、可复现的质量防线，仓库内置了确定性 **Lean 4 法律语义证明变异测试框架** [`scripts/semantic_mutation_check.py`](../scripts/semantic_mutation_check.py)，并在中国现行法律体系全部 **8 大法律部门**的旗舰模块上完成了真实 Lean 4.36.0 实测。

## 一、核心设计原则：只动模型、不动定理、零污染隔离

1. **严格作用域隔离**：词法掩码器完整屏蔽单行注释（`--`）、嵌套块注释（`/- ... -/`）、文档注释（`/-- ... -/`）以及字符串与字符字面量（同时保留 `x'`、`sv'` 等带撇号标识符），再按顶层声明边界将文件切分为模型定义与证明命题。引擎**只允许修改 `def` / `abbrev` 的定义体**（位于顶层 `:=` 或首条模式匹配 `|` 之后），绝不触碰 `theorem`、`lemma`、`example`、`structure`、`inductive`、类型签名或纯展示 `IO`/`String` 辅助函数。
2. **四类核心算子 + 两类单文件扩展算子**：
   - `comparison_flip`（边界比较符翻转）：互换 `<`↔`≤`、`>`↔`≥`，专门检验法条“以上/以下/不满/超过”的端点含否是否被定理锁死。
   - `threshold_perturb`（法定阈值扰动）：对法定天数、月数、金额门槛施加 `+1`/`-1` 偏移，对比例/税率/加罚系数（如 `80%`、`3%`）施加比例偏移，并对 `gainFen = 0` 等零值守卫测试 `0 → 1`。
   - `guard_branch_swap`（守卫与分支互换）：互换布尔/命题连接词 `&&`↔`||`、`∧`↔`∨`，并对配平的 `if ... then ... else ...` 条件表达式互换真假分支。
   - `option_branch_omit`（返回值与枚举分支省略）：将 `some <expr>` 退化为 `none`、在带兜底分支的或模式（如 `| .stateCouncil | .militaryCommission | ... => true`）中逐个删除单一法定主体或文书类型，或将模式匹配臂塌缩至默认返回值。
   - `fact_status_collapse`（`--file` 默认开启，三值逻辑塌缩与连接词变异）：在 `FactStatus.and`/`FactStatus.or`、`FactStatus.all`/`FactStatus.any` 与 `.undetermined` 返回分支上执行三态塌缩（把 `.undetermined` 塌缩为 `.negated`）、互换合取/析取以及删去单边操作数，专门拦截“只证明 `= .established ↔ ...` 而未刻画否定/待核分支”的弱证明。
   - `tuple_component_corrupt`（`--file` 默认开启，多分量元组错接变异）：对语义函数返回的多分量元组 `(e₁, e₂, ...)` 尝试互换相邻/首尾分量、用首分量覆盖次分量或将次分量塌缩为 `.negated`（自动跳过 `LegalModel` 等法源包装对），专门拦截“只锁首分量或仅用全同算例充数”的弱证明。
   - 为保证历史 8 大法律部门实测基准可逐字节复现，`--benchmark` 与 `--check` 仍严格保持上述 4 类核心算子；`--file` 模式默认启用全部 6 类算子（可通过 `--core-only` 切回 4 类核心算子，并可配合 `--fail-on-survived` 在出现任意 `SURVIVED` 或零有效样本时返回非零退出码）。
3. **零污染临时目录编译与下游 `.olean` 覆盖检验**：引擎从不在仓库内原地修改任何文件。所有变异源码均写入系统临时目录编译；开启 `--check-downstream` 时，引擎仅在临时目录构造只读符号链接镜像覆盖单个变异模块的 `.olean`，再通过 `LEAN_PATH` 隔离复编纳入检查计划的直接下游模块（包括直接导入被变异模块的生成 `NormVerify` 入口，不计聚合根），完全不触动仓库的 `.lake/build`。生成器输入 `scripts/norm_verify_witnesses.lean` 若直接导入被变异模块，仅在 `downstream_unchecked_sources` 中单列，不独立编译。 直接导入目标的 `tests/semantics` 独立回归也会复编。运行前用 `lake build CnLaw` 准备依赖。每个到达该回归的变异都要额外编译整份测试文件。基线缺依赖时中止，不能计为证明检出。
4. **诚实的三分法分类（杜绝虚增击杀率）**：
   - `KILLED`：变异后的模型作为替代法律规则通过自身类型与终止性检查，随后被本模块定理（`local`）或直接下游模块定理（`downstream`）拒绝，并记录精确的拦截定理名。
   - `SURVIVED`：变异后的模型在原模块及全部已检查下游模块中编译通过——发出**弱证明覆盖预警**，提示需要补充独立边界锚定理。
   - `INVALID`：变异导致被改写的 `def` 自身语法错误、类型失配、递归终止失败、编译超时或环境缺包。`INVALID` 一律移出有效分母 `valid_total = KILLED + SURVIVED`，确保击杀率（`KILLED / valid_total`）不被无效编译报错虚高。

## 二、8 大法律部门真实 Lean 4.36.0 实测洞察

在 Lean 4.36.0（提交 `3c7ceb62ab78`）下，引擎对全部 8 大法律部门的 8 个旗舰模块执行确定性分层抽样（每模块上限 24 个变异，从 708 个候选中选取 167 个单点变异并开启直接下游复编），取得如下实测结果（完整明细见[实测基准报告](../reports/semantic_mutation_benchmark.md)）：

- **总体有效击杀率**：**`135 / 167`（`80.8%`）**，`SURVIVED = 32`，**`INVALID = 0`**（167 个变异全部为良构替代法律语义）。
- **鲜明的实证分水岭**：
  - 严格贯彻**「反空洞具体数字锚定理 + 双向充要边界刻画」**写作纪律的 4 个模块全部达到 **100.0% 击杀率（`71 / 71`）**：民法商法 [`Bankruptcy/Basic.lean`](../CnLaw/Semantics/CivilCommercial/Bankruptcy/Basic.lean)（`24/24`）、行政法 [`LateSurcharge.lean`](../CnLaw/Semantics/Administrative/AdministrativePenalty/LateSurcharge.lean)（`11/11`）、刑法 [`SentenceMerge.lean`](../CnLaw/Semantics/Criminal/Sentencing/SentenceMerge.lean)（`21/21`）与程序法 [`AppealPeriods.lean`](../CnLaw/Semantics/Procedural/CivilProcedure/AppealPeriods.lean)（`15/15`）。
  - 其余 4 个模块精确暴露出 **32 处真实弱覆盖预警**：宪法相关法 [`RecordReview.lean`](../CnLaw/Semantics/Constitutional/Legislation/RecordReview.lean)（`17/24`, `70.8%`）、经济法 [`IncomeTax.lean`](../CnLaw/Semantics/Economic/Taxation/IncomeTax.lean)（`13/24`, `54.2%`）、社会法 [`LaborContract/Basic.lean`](../CnLaw/Semantics/Social/LaborContract/Basic.lean)（`19/24`, `79.2%`）与生态环境法 [`Ecological.lean`](../CnLaw/Findings/NationalAudit/Ecological.lean)（`15/24`, `62.5%`）。
- **自动复现与新发现的代表性幸存变异**：
  1. **直接复现 Discussion `#1739` 原例（`social-03`）**：[`LaborContract/Basic.lean#L43`](../CnLaw/Semantics/Social/LaborContract/Basic.lean#L43) `maxProbationMonths` 中 `<` → `≤` 幸存，且 3 个直接下游模块（含 `ProbationOverrun.lean`）全部通过编译。
  2. **新发现的法定主体/情形遗漏（`social-05`、`constitutional-01`、`constitutional-03`）**：删除无固定期限合同 6 个月试用期分支（`.openEnded => 6 → 0`）、删除《立法法》第 110 条备案审查对象中的行政法规（`.admin`）或请求主体中的国务院（`.stateCouncil`），现有证明均未报警。
  3. **新发现的边界与系数弱覆盖（`social-11`、`economic-01..05, 16`、`ecology-05, 09–12`）**：《劳动合同法》第 47 条第 1 款工龄满 6 个月按 1 年计的 `rem ≥ 6 → rem > 6`、个税劳务报酬 80% 折算系数 `80 → 85`、住房租金三档扣除归零、6 万元年减除费用 `6_000_000 → 6_000_001`，以及仅证单调性或零基数坍缩而未配正数锚点的生态罚则系数，均被引擎自动标红。

## 三、在完整防线中的分工：变异测试能做什么、不能做什么

正如 `@zaenzhang` 在 Discussion `#1739` 第三节所指出的，变异测试回答的是**「已有定理是否真正锁住了已有模型中的每个法律条件」**；但如果建模者从一开始就在模型定义和证明命题中**共同遗漏**了某项法定要件（例如共同漏掉《民事诉讼法》第 165 条的“争议不大”前提），单靠变异测试无法凭空变出缺失字段。

因此，在仓库的多层质量体系中，各项工具各司其职、互为补充：

| 验证层级 | 解决的核心问题 | 对应仓库机制 |
|---|---|---|
| **语义变异测试（本文）** | 已有 Lean 定理是否真正约束了模型里的边界、阈值、守卫、主体与枚举分支？ | [`scripts/semantic_mutation_check.py`](../scripts/semantic_mutation_check.py) |
| **反空洞锚定理规范** | 防止下游定理因复用上游函数而“同错同过”，直接用独立法条数值锁死关键中间结论 | 各模块具体边界 `decide` 锚定理 + 双向 `iff` 刻画 |
| **批量 Norm 对照与盲测** | 发现模型与证明命题共同遗漏的法定要件或跨条文口径偏差 | [`NormVerify`](norm-verify-pilot.md)、[五类要件盲评](element-evaluation.md)、[`RulePair`](rule-pairs.md) |
| **独立法学复核** | 校验官方法条原文理解、解释口径分歧与立法留白定性 | [独立三维审查与法学复核](../CONTRIBUTING.md) |

### 从存活变异自动生成反例和补强定理

[反例 Agent](../scripts/semantic_counterexample_agent.py) 以原模型为回归基线，用确定性搜索和 Lean 反馈生成候选定理。在可信检出中运行，无需模型服务。输出供审查，不修改源码、定理或基准。

```sh
lake build CnLaw.Semantics.Social.LaborContract.Basic CnLaw.Semantics.Constitutional.Legislation.RecordReview \
  CnLaw.Semantics.Economic.Taxation.IncomeTax CnLaw.Findings.NationalAudit.Ecological
python scripts/semantic_counterexample_agent.py --case social-03 --case constitutional-03
python scripts/semantic_counterexample_agent.py --jobs 4 > feedback.json
python scripts/semantic_counterexample_agent.py --jobs 4 --emit-lean > Suggestions.lean
lake env lean Suggestions.lean
python scripts/semantic_counterexample_agent.py --extra --list
python scripts/semantic_counterexample_agent.py --extra --jobs 4 > extra.json
```

以 `social-03` 为例，程序枚举固定期限月数，在 3 个月处发现上限由 1 变为 0。尝试证明所有月数都返回 1 时，Lean 给出可能违反命题的区间。程序据此提出下列命题，在原模块证成后，再用 3 个月这个输入在变体上证成同一命题的否定。

```lean
∀ x : Nat, 3 ≤ x → x ≤ 11 → maxProbationMonths (.fixedTerm x) = 1
```

- **搜索**。从可信源码重建变异并核对模块哈希与指纹。[输入定义](../scripts/semantic_agent_domains.py)枚举有限类型、0 至 40 和定义中整数常量的邻域。每次让一个参数或字段变化，其余固定。支持的结构体只覆盖指定组合。程序不读取人工反例或预期输出。
- **验证**。`#eval` 只提名差异。Lean 分别证明原值、变体值与原值不同，再尝试有限类型分支表、区间、整数线性关系或百分比。只解析单变量数值提示，所有候选均重新证明并审计公理。每次 Lean 调用限时 90 秒。只验证当前模块，未对变体重编下游。
- **复核**。先看 JSON 的 `input`、`expected`、`observed` 和 `counterexample`，再对照 `attempts` 中被拒绝的命题、`theorem` 和 `refutation`。仅 `strengthened` 可导出。`--emit-lean` 重新运行、按模块和证明正文去重，并在原模块导入环境中验证整份输出。采纳前须独立对照法源，包括固定条件和适用域。研究性修法模型的回归结果只涉及该方案。
- **边界**。`rejected_input` 仅说明该反例被两版校验器拒绝。`witness_only` 仅有反例，`no_witness` 只说明搜索未找到差异，`existing_rejection` 表示原有证明已拦截。退出码 0 表示搜索正常结束，1 表示存在 `inconclusive`，2 表示参数、预检或导出失败。

对带输入校验器的切片，先在两版上比较整组校验结果，有分歧就停止。合法差异点优先。对选中见证在两版分别证明其有效性或无效性，并在泛化定理及其反驳中保留有效域前提。

基线 `e5283db6` 的 32 个历史存活变异中，30 个生成双向证明，去重后 26 条定理。`economic-14` 的差异输入被拒绝，`social-24` 未找到反例，未据此推断等价。`--extra` 单独检查相同声明中未进入历史基准的编辑。两组共享输入设计，不能据此估算未知模型的检出率。

## 四、快速上手与扩展新算子

要比较本地模型和二分法如何利用已证反例修正阈值，可按[语义 Agent 运行时与留出评测](semantic-agent-runtime.md)离线复验三组轨迹。

在仓库根目录执行以下命令，即可离线核验基准一致性、对任意单个模块跑变异测试，或复现完整 8 部门基准：

```sh
# 1. 离线逐字节核验 benchmark.json 与 8 部门报告一致（无需 Lean 工具链）
python3 scripts/semantic_mutation_check.py --check

# 2. 对任意单个 Lean 语义模块预览确定性变异清单（干跑，不调用 Lean）
python3 scripts/semantic_mutation_check.py \
  --file CnLaw/Semantics/Social/LaborContract/Basic.lean --dry-run

# 3. 对单个模块运行真实 Lean 4.36.0 变异测试（默认启用全部 6 类算子 + 隔离下游复编；
#    追加 --fail-on-survived 可在出现幸存变异时直接报错，追加 --core-only 可仅跑 4 类核心算子）
python3 scripts/semantic_mutation_check.py \
  --file CnLaw/Semantics/Social/LaborContract/Basic.lean \
  --max-mutants-per-module 24 --jobs 4 --check-downstream --fail-on-survived

# 4. 重跑全部 8 大法律部门实测基准并刷新产物
python3 scripts/semantic_mutation_check.py \
  --benchmark --max-mutants-per-module 24 --jobs 4 --check-downstream --write

# 5. 运行完整离线单元测试
python3 -m unittest discover -s scripts/tests -p test_semantic_mutation_check.py -v
```

欢迎社区协作者在 [`scripts/semantic_mutation_check.py`](../scripts/semantic_mutation_check.py) 基础上继续扩展更多法律领域算子（例如 `min`↔`max` 封顶/保底互换、除数/取整方向切换、日期起算点 `±1` 偏移，以及针对幸存变异的自动边界锚定理补全）。

### 作者自审选点

单文件模式下，`--file` 可配合 `--author-priority` 使用，不能同时指定 `--core-only`。扩展算子可把明确结果改为待核、用中性值替换操作数、互换跨行的合取与析取，或互换列表的 all 与 any。默认作者预检在 24 个名额中为待核改否定预留 9 个。任一组不足时由另一组补足。CI 仍按变更范围优先抽样。

### PR 增量抽样

单文件模式指定 `--prefer-base <完整提交 SHA>` 时，优先从与 Git 差异行相交的定义中分层抽样，剩余额度由同模块其他定义补足。纯删除以删除位置的前一行为锚点。只改证明或没有匹配候选时仍按模块抽样，因此结果不代表变更行覆盖率。

Ready PR 的核心核验成功后，`verify` 以试合提交的第一父提交为基线，跳过轻量文档路径。对新增或修改的语义模块按路径取前两个，每个模块按算子和定义分层抽取至多 6 个变异，复编直接下游。抽样步骤限时 90 秒，不影响合入。已构建的检出可运行 `python3 scripts/mutation_advisory.py --base <基线提交>` 复查，比较基线与 HEAD，先确认工作区与 HEAD 一致。

步骤摘要列出耗时、有效样本、模块内与下游检出、存活、无效及未抽取数量。日志保留模块、变异指纹、检查路径和诊断。无有效样本、超时或基线失败均不能证明覆盖充分。存活时按[审查清单](../.agents/skills/lean-cn-law-pr-review/tracks/lean.md)复核承诺和可达输入，并检查未运行的间接下游证明。检出数不能直接换算为误报率。

## 五、存活变异改变了什么

针对 [#1739](https://github.com/lean-cn-law/lean-cn-law/discussions/1739) 的追问，[回放工具](../scripts/semantic_survivor_feedback.py)用[固定观察条件](../scripts/semantic_survivor_cases.py)逐个核对存活变异。只在可信检出中运行。先构建导入依赖，再按需运行。无需模型密钥，不写入原模块或历史基准。

```sh
lake build CnLaw.Semantics.Social.LaborContract.Basic CnLaw.Semantics.Constitutional.Legislation.RecordReview
python scripts/semantic_survivor_feedback.py --list
python scripts/semantic_survivor_feedback.py --case social-03 --case constitutional-03
python scripts/semantic_survivor_feedback.py --jobs 4 > survivor-feedback.json
```

回放先校验基准中的存活集合，再用选中模块的 SHA-256 和原引擎重建的变异指纹定位编辑。原模型须通过固定断言。变体须先通过模块原有证明，再被同一断言拒绝，最后由 Lean 正面证出不同的输出。每次只重编当前模块，不重跑下游或替换八部门基准。数值与主体例子如下。

| 样本 | 对照和结果 |
|---|---|
| `social-03` | 固定期限 2 个月时两版均输出 0。恰满 3 个月时，将 `<` 改成 `≤` 使试用期上限从 1 个月变为 0。 |
| `constitutional-03` | 删除主体枚举的一项后，`requestBody .stateCouncil` 从真变假，`.otherStateOrgan` 仍为假。 |
| `economic-14` | 13 个月输入被两版校验器拒绝。直接调用金额函数得到 480000 分与 520000 分。两版均证明，所有通过 `valid` 的输入满足同一金额公式。 |
| `social-24` | 对任意自然数 `n`，两版双倍工资差额月数均等于 `min (n - 1) 11`。在 1 个月处改变比较符不改变结果。 |
| `property-control` | 单列的合成对照，未计入基准。第 100 日通知，第 159 日把未产生金额的 `none` 改成 `some 0`，第 160 日仍为 `some 1`（分）。 |

**回放快照（Lean 4.36.0，基线 `34657066`）**。历史基准 167 个有效变异中有 32 个存活。这 32 个在模块内全部复现，新增断言检出 31 个输出差异。其中 `changed` 30 个（24 个模型计算、3 个输入校验、3 个研究性修法方案），`outside_valid_only` 1 个。另 1 个 `equivalent` 有全称证明。这些是针对已知变异设计的回归条件，不能外推未知样本检出率，也不代表法律存在缺陷或已获法学复核。

**消费反馈**。JSON 版本 1 的 `cases` 包含基准项和单列对照。按 `source_sha256` 与 `fingerprint` 复核来源，查看 `input`、`expected`、`observed` 和 `control`。用 `assertion` 复查原行为，用 `counterexample` 定位变化。聚合只统计选中的基准项。退出码 0 表示所选案例均有结论，1 表示存在 `inconclusive`（查 `stage`、`diagnostic`），2 表示参数、来源或工具链预检失败。未找到反例、超时或编译失败都不能证明等价。反馈用于定位待补的模型约束，不自动修改定理。
