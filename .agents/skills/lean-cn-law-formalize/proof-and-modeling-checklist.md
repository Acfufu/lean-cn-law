# 形式化建模与证明自查清单（作者侧前移指南）

> **何时阅读**：编写或修改任何 `CnLaw/Semantics/`、`CnLaw/Findings/` 语义模型、映射分片或修复审查退回项时阅读本清单。
> 本清单直接对齐独立审查标准（[Track K 数学核验](../lean-cn-law-pr-review/tracks/lean.md#按输出寻找可区分的反模型)、[三态证明何时足够](../lean-cn-law-pr-review/tracks/lean.md#三态证明何时足够)、[Track S 语义忠实度](../lean-cn-law-pr-review/tracks/semantics.md#语义忠实度如何判定)），帮助作者在提 PR 前自行拦截高频退修问题（如与审查轨存在细微表述差异，以主干审查轨原文为准）。

---

## 一、三值逻辑（`FactStatus`）完整刻画与强克莱尼口径

使用 `FactStatus`（`.established` / `.negated` / `.undetermined`）表达事实认定、义务触发、资格或违法判定时，**仅证明肯定分支的充要条件是不够的**。

### 1. 为什么只证 `= .established ↔ P` 会被退修？
若把原规则中所有返回 `.undetermined`（证据未齐、待核查）的输入一律改写为 `.negated`（明确不成立），`f x = .established ↔ P x` 依然恒成立，全部肯定分支定理都会照常编译通过，但调用方再也无法区分“证据不足需补证”与“事实明确为否应驳回”。

### 2. 必须达到的证明强度（二选一）
- **写法一：肯定 + 否定双充要定理**。对适用域内任意输入，同时证明：
  1. `f x = .established ↔ <仅从输入独立写出的肯定判据>`；
  2. `f x = .negated ↔ <仅从输入独立写出的否定判据>`。
  因 `FactStatus` 恰有三个构造子，当肯定与否定均被独立充要刻画后，其余输入必然且仅能落入 `.undetermined`（也可再补一条 `= .undetermined ↔ ¬(...) ∧ ¬(...)` 方便阅读与下游复用）。
- **写法二：完整返回值等式**。对适用域内任意输入，直接证明 `f x = <独立写出的完整目标三值表达式>`，使三个状态的判定逻辑一次性锁死。

对小规模三态组合规则，可直接用 `cases ... <;> decide` 一次性覆盖全部三态组合；对复合规则，优先结合 [`CnLaw/Kernel/Organization.lean`](../../../CnLaw/Kernel/Organization.lean) 中的 `FactStatus` 组合函数与刻画引理做结构化归约。

### 3. 强克莱尼三值语义的文档表述防呆
`FactStatus.and` 与 `FactStatus.or` 采用强克莱尼逻辑（Strong Kleene），不是“任一未定即整体未定”：
- **合取（`and`）**：只要**任一项为 `.negated`**，整体即为 `.negated`（哪怕另一项为 `.undetermined`）；只有全为 `.established` 时整体才为 `.established`；其余情形为 `.undetermined`。
- **析取（`or`）**：只要**任一项为 `.established`**，整体即为 `.established`（哪怕另一项为 `.undetermined`）；只有全为 `.negated` 时整体才为 `.negated`；其余情形为 `.undetermined`。

切勿在注释或双语映射中把 `and`/`or` 写成“只要有任一项未定则整体待核”，以免模型代码与文档说明互相矛盾。

---

## 二、多分量输出（元组、结构体、列表）逐分量锁死

当业务函数返回多分量元组（如 `FactStatus × FactStatus`）、多字段记录或结果清单时：

1. **禁止只锁首分量或用单点算例充数**：不能只证明 `(f x).1 = ...`，也不能把 `f x = (.established, .established)`、`(.negated, .negated)`、`(.undetermined, .undetermined)` 三个全同算例当作覆盖证明——这种证明无法拦截“把第二分量错接成第一分量（分量复制）”或“交换两个分量”。
2. **必须制造分量异值场景并逐分量全称刻画**：
   - 对返回多个独立法律后果的函数，应分别对每个分量给出独立输入条件下的全称刻画（对 `FactStatus` 分量同样需兼顾 `.established` 与 `.negated`），或证明等强的完整结构体/元组等式；
   - 至少验证一个**两分量取值不同**的可达场景（例如触发了核查义务 `.established`，但采纳前提尚未查明 `.undetermined` 或明确不成立 `.negated`），确保各分量没有错接。
3. **禁止用函数自身输出回填前提**：例如定理前提写成 `h : (f x).1 = .established`，再推导 `(f x).2`；一旦错改首分量使前提永远落空，该定理会空真通过。触发条件必须从原始输入独立写出。
4. **合取与析取的每一支都要独立生效**：若规则由多个条件合取或析取组成，逐一检查删除或改写任意一支是否会破坏至少一条定理；若函数含法定金额区间、比例或天数门槛，须有以字面常量锚定的边界定理，禁止仅证单调性或只证上限之比。

---

## 三、法条建模六大高频语义误区（先对照再编码）

动手写 Lean 之前，先从官方原文独立列出“谁在什么条件下、可以/应当/不得做什么、有何例外与后果”，逐项排查以下六类反复出现的语义失真：

1. **混淆“义务或权利是否产生”与“是否已经履行”**：
   - 法条规定“收到申请应当审查，符合条件的予以批准”。审查义务在收到申请时即已触发，不以“符合条件”为前提；已履行完毕也不代表义务从未产生；未触发义务不能直接等同于未履行。不同法律阶段的事实状态须分字段、分输出建模。
2. **把开放列举（“……等”）或并列兜底硬编码为封闭必选合取**：
   - 遇到“具有下列情形之一的：……（四）法律、行政法规规定的其他情形”或“不得采取……等方式”时，优先复用 `CnLaw/Semantics/Shared/OpenEnumeration.lean`，保留法定兜底或开放列举分支，严禁把“之一”写成合取，也不要把例示性列举强收窄为穷尽封闭集。
3. **遗漏主句前置适用条件、因果关系或跨条但书**：
   - 核查同一条的前款、本编总则以及“除本法另有规定外 / 法律另有规定的除外”等跨条转致。切勿漏掉“造成损失”“情节严重”“经批准”“在法定职责范围内”等主体、程序或因果要件。
4. **把互斥身份或互斥法律阶段建成多个独立 `Bool` 字段**：
   - 同一主体的互斥角色（如“未满十四周岁 / 已满十四不满十六 / 已满十六”）或互斥状态（如“正常履约 / 中止 / 终止”）应建为 `inductive` 枚举，避免多个 `Bool` 同时为真或全为假导致不可达脏输入污染反例。
5. **把立法有意留白误标为漏洞，或私自补条件掩盖真实冲突**：
   - 诚实区分 `legislativeDefect`（立法技术瑕疵、算术断崖、死锁）、`interpretiveGap`（待司法或行政解释填补的空白）与 `constructiveLeave`（立法有意留给裁量的弹性空间）。发现真实边界真空或倒挂时遵守反隐藏冲突铁律，显性建模并证出反例，不得暗中收窄输入域绕过。
6. **施行版本、条款式定位与生效时间失准**：
   - 核对 `corpus/` 官方原文的通过日期、公布日期、施行日期与最新修正版次，区分“条、款、项、目”，切勿把某一次修正日期误写为整法首次施行日期，或把仅适用于旧版的司法解释条号误作现行法漏洞。

---

## 四、金额、比例、期间与防御性校验

- **金额与最小货币单位**：一律使用整数分（`Nat` 或 `Int`）并以 `Fen` 结尾命名，禁止浮点，也禁止仅以“元”为整数单位而丢弃 `1` 分边界（如 `1999.99` 元与 `2000.00` 元的区分）。
- **比例与除法零截断**：涉及比例比较（如超过总额 10%、按人数均摊）时，对正分母一律采用**交叉相乘**（`a * d < b * c`）避免 `Nat` 整数除法截断；同时显式处理零分母与空集合输入。
- **公历自然月与年期间**：凡法条原文为“三个月”“一年”“三年”等自然月或自然年，优先导入 [`CnLaw/Kernel/TimePeriod.lean`](../../../CnLaw/Kernel/TimePeriod.lean)，不静默硬编码 `90`/`180`/`365`/`730`/`1095`/`1825` 天近似；同时重点核对“满/以内/以下/以上”与“超过/不满”的 `±1` 日端点含否。
- **失败关闭（Fail-Closed）**：返回 `Option` 的规则函数须拦截负金额、起止日期倒置、非法份数或零分母并返回 `none`，并为 `none` 分支与临界点补充全称定理。

---

## 五、映射分片头部、条文登记与文档一致性

1. **显式声明模块与实际命名空间**：每份中文分片 `docs/mapping/<dept>/<topic>.md` 与英文分片 `docs/en/mapping/<dept>/<topic>.md` 在文首或分节首部必须写明精确绑定头，使定理图谱构建器能够将每一条定理正确关联到 Lean 源码声明：
   - 中文：`模块 CnLaw.Semantics.<Dept>.<Topic>.<Module>，命名空间 <ActualNamespace>`
   - 英文：`Module CnLaw.Semantics.<Dept>.<Topic>.<Module>, namespace <ActualNamespace>`
   - 若文件内 `namespace` 名称与 Lean 文件名不完全一致，务必填写真实 `namespace` 路径；每个列出的定理名必须与 `.lean` 文件中的公开 `theorem` 声明逐字一致。
2. **中英文映射与覆盖分片三处同步**：
   - 新增或改动 `docs/mapping/<dept>/<topic>.md` 时，必须对称更新 `docs/en/mapping/<dept>/<topic>.md`；
   - `data/semantic_coverage/<topic>.json` 中的 `module`、`theorem` 必须真实存在于对应 Lean 文件，且与已有主干分片不重复登记同一部法律的同一条文（除非属于明确的新增补充）；
   - 中文面向读者与法律人的映射正文使用中文法学表述，不裸露 `legislativeDefect` / `interpretiveGap` / `constructiveLeave` / `falsePositive` 等英文代码枚举。
3. **专题核验命令必须带 `--base`**：运行 `python scripts/verify_all.py --stage topic --base origin/main` 时务必传入显式 `--base`（不传 `--base` 会仅检查工作区已改文件或与 CI 增量范围不一致）；该阶段同时包含 `scripts/verification/repo_layout.py --check` 目录布局门禁。

---

## 六、提交 PR 前对抗自攻三问与一键预检

在把 PR 标记为 Ready 之前，请先对自己提出以下三个反模型问题，再执行自动化预检：

1. **三态塌缩自问**：如果我把所有返回 `.undetermined` 的分支统统改成 `.negated`，哪一条定理会立刻编译失败？如果全都能编过，立刻补齐否定充要定理或完整返回值等式。
2. **分量错接与条件删减自问**：如果我交换多分量输出的顺序、把第二个分量复制成第一个分量，或者删掉一条合取条件/改松一个 `<` 为 `≤`，哪一条定理会立刻编译失败？
3. **法条忠实与共同遗漏自问**：抛开我写的 Lean 代码，只看官方条文原文，改变哪一个输入事实（主体身份、例外但书、临界日期 `±1`、1 分金额差）应当改变结果？我的函数和定理是否共同漏掉了这一条？

### 一键作者侧预检命令

变更提交到本地 `HEAD` 后，在仓库根目录执行统一预检入口 [`scripts/preflight_pr.py`](../../../scripts/preflight_pr.py)（将 `origin/main` 替换为本次 PR 的基线提交或引用）：

```sh
# 一键全流程预检（含工作区卫生、静态高频缺陷排查、verify_all、映射绑定核查、
# 覆盖分片、语义架构门禁、NormVerify 只读校验、可读性测试与定向变异测试）
python scripts/preflight_pr.py --base origin/main

# 如同时准备好了 PR 正文草稿，可一并执行零上下文冷读清洗预检
python scripts/preflight_pr.py --base origin/main --pr-body-file pr_body.md

# 开发迭代时跳过完整构建和变异编译
python scripts/preflight_pr.py --base origin/main --fast --skip-mutation
```

预检默认复编直接下游。没有有效样本、样本无效或仍有变异存活时显示警告，运行失败或结果缺失时预检失败。对存活变异要核对可达输入、接口承诺及其他证明。预检和单文件检查均可显式加 `--fail-on-survived`。任一受检模块有存活变异或没有有效样本（零候选或全部无效）时，严格模式返回非零退出码。

针对刚写好的单个语义模块，也可单独运行带扩展算子（含 `FactStatus` 三态塌缩与多分量元组错接变异）的语义证明变异测试与映射绑定检查：

```sh
# 1. 定向变异测试（默认包含全部 6 类算子：4 类核心算子 + 三态塌缩 + 元组分量错接）
python scripts/semantic_mutation_check.py \
  --file CnLaw/Semantics/<Dept>/<Topic>/<Module>.lean \
  --check-downstream --fail-on-survived

# 2. 专题映射分片作用域头与定理绑定增量核查
python scripts/theorem_map_build.py --check-topic --base origin/main
```

详见 [`docs/semantic-mutation-testing.md`](../../../docs/semantic-mutation-testing.md) 与 [形式化与工程主指南](SKILL.md)。
