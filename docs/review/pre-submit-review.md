# 提交前独立复审检查点

实质性变更在首次直接创建 Ready PR、把 Draft 转为 Ready 或向原 PR 分支推回实质性修订并请求复审前，作者都要核对独立复审记录。协作中仍可创建或更新 Draft。

## 一、定位与边界

- 作者自检后，由未参与编写的审查者只读复核实际差异，核对本次变更是否违反既定要求，帮助作者在送审前补齐证据与记录。
- 本检查点与合入前的社区独立审查（[`lean-cn-law-pr-review`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md)，产出 `VERDICT: CONVERGED`）分别记账、不互相替代。合入前的社区独立审查仍按该技能与[独立 PR 审查输出格式与机审规则](../../.agents/skills/lean-cn-law-pr-review/protocol.md)执行。
- **一套审查标准，两次独立审查**：作者侧独立复审直接复用目标分支现行的 [`lean-cn-law-pr-review`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md) Skill，不另立审查清单；两次审查可以有不同的职责、执行成本和收敛要求，但判断一个问题是否构成实质性违规的标准与社区审查一致，沿用 [`protocol.md` 的「证明义务与阻塞项的完成条件」](../../.agents/skills/lean-cn-law-pr-review/protocol.md#证明义务与阻塞项的完成条件)。架构合规三问（第五节）作为重点提醒保留。
- 不新增或改动任何 CI Job。本地预检复用 `scripts/verification/repo_layout.py`（`--report --base`）与既有 `scripts/preflight_pr.py`。
- 参与本次编写的人不担任复审者；复审者只读审查，不改动文件。

## 二、强制执行复审，允许保留待社区判断的问题

> 正式送审前先检查独立复审记录。记录缺失时暂停送审；记录与实际差异不一致时先更新复审记录；确认违反既定要求时，修订后做定向复核；仍有判断分歧时，保留证据交由社区判断；范围外的增强建议不阻塞送审。无法启动独立子 Agent 时，请另一位未参与编写的审查者复核。

本检查点强制执行独立复审，但允许复审完成后仍有待社区判断的问题。送审前按下表处置：

| 情况 | 处置 |
|---|---|
| 未执行独立复审 | 暂停送审 |
| 复审记录与实际差异不一致 | 更新复审记录 |
| 确认违反既定要求 | 修订后定向复核 |
| 已完成复审但仍存在判断分歧 | 保留证据，交由社区判断 |
| 范围外的增强建议 | 不阻塞送审 |

- 记录结论为「通过」且与实际差异一致时，可送审。
- 结论为「需修改」时逐条看问题清单：确认违反既定要求的，修订后做一轮定向复核；属于判断分歧或范围外增强建议的，按上表处置，不阻断送审。
- 结论为「未核实」时不自动阻塞送审：在记录中写明未核实的内容、缺失证据与已核范围；作者能补齐证据的可做一轮定向复核，否则按「已完成复审但仍存在判断分歧」保留证据，随送审交由社区判断。不要为了消除「未核实」反复修改。
- 修订后默认进行一轮定向复核；仍有分歧时保留证据交由社区判断，不为凑出问题或凑出通过反复搜索。
- 基线、待审提交或实际差异指纹变化后，不能直接沿用旧记录。核对变化对证据的影响，按需只对变化部分做一轮定向复核并更新记录。

## 三、复审者

- 优先启动未参与本次编写的只读独立子 Agent，按文末的调用模板复核。
- 无法启动独立子 Agent 时，请另一位未参与编写的贡献者按同一模板复核。
- 复审者只读检查，不修改、不暂存、不提交或推送文件；输出固定记录（第六节）与问题清单，交作者处理。
- **成本控制**：先复用作者已完成的预检结果（如 PR 正文或交接消息中的本地核验记录与命令输出），重点核查机器检查未覆盖的判断，只有需要确认具体疑点时才独立复验命令。允许零发现；完成本次核对即可结束，不为凑问题继续搜索。

## 四、审查标准与本地预检

复审者加载目标分支现行的 [`lean-cn-law-pr-review`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md) Skill，按本次实际差异核查核心三底线（意图对齐、全系统对齐、安全底线）与命中的专项清单：[法律语义](../../.agents/skills/lean-cn-law-pr-review/tracks/semantics.md)、[Lean 内核](../../.agents/skills/lean-cn-law-pr-review/tracks/lean.md)、[工程与自动化](../../.agents/skills/lean-cn-law-pr-review/tracks/engineering.md)、[治理与协作](../../.agents/skills/lean-cn-law-pr-review/tracks/governance.md)、[文档与站点](../../.agents/skills/lean-cn-law-pr-review/tracks/publishing.md)；只读本次实际命中的专项，完整入口见 Skill 第 3 步。判断是否构成实质性违规，以 [`protocol.md` 的「证明义务与阻塞项的完成条件」](../../.agents/skills/lean-cn-law-pr-review/protocol.md#证明义务与阻塞项的完成条件)为准。本检查点的记录按第六节填写，不要求输出社区审查的 `VERDICT` 格式。

作者提供目标分支当前提交 `target`、待送审提交 `head` 及两者的合并基点 `base`，都用完整 40 位 SHA。审查标准取自 `target`。变更清单、预检和指纹共用同一对 `base` 与 `head`。预检脚本读取本地 `HEAD` 和工作树，复审者先在指定工作树根目录用 Bash 核对快照，即使复用已有结果也要核对。

```bash
(
  set -euo pipefail
  target='<目标分支提交>'
  base='<合并基点>'
  head='<待送审提交>'
  test "$(git rev-parse --verify HEAD)" = "$head"
  test "$(git merge-base "$target" "$head")" = "$base"
  changes=$(git status --porcelain=v1 --untracked-files=all --ignore-submodules=none)
  test -z "$changes"
  git diff --name-status "$base...$head"
  git diff --full-index "$base...$head" | git hash-object --stdin
)
```

任一命令失败、提交不符或存在暂存、未暂存、未跟踪的改动时，停止取数，请准备方提供匹配的干净快照。复审者不切换分支、不清理工作树。核对成功后，先列出适用规则与待核项。只复用能追溯到相同基线、待审提交和差异的核验结果。

| 用途 | 命令 |
|---|---|
| 查看变更路径 | `git diff --name-status <base>...<head>` |
| 目录契约 L1–L11、棘轮计数与违规（规则见 [`ARCHITECTURE.md`](../../ARCHITECTURE.md)） | `python3 scripts/verification/repo_layout.py --report --base <base>` |
| 作者侧待核项一键预检 | `python3 scripts/preflight_pr.py --base <base>` |
| 按改动范围补充的定向核验 | `python3 scripts/verify_all.py --stage topic --base <base>`（或 `--stage checks --base <base>` 等阶段） |

- 只改文档或 Agent Skills 时，至少运行目录契约、一键预检与 `--stage topic` 定向核验，并运行受影响的单元测试（如 `python3 -m unittest ...`）；草稿文件可用 `python3 scripts/tests/test_human_readability.py --check-draft <草稿路径>` 预检。
- 修改站点渲染的文档或页面时，补充 `python3 scripts/build_site.py --check-topic --check-links --base <base>`（`--base` 需完整 40 位 SHA）。
- 改动超出文档范围时，按 `python3 scripts/preflight_pr.py --help` 与 `python3 scripts/verification/verify_all.py --help` 选择适用的阶段与选项，并在记录中如实写明实际运行与跳过的项目。

## 五、架构合规三问（重点提醒）

架构合规是独立复审的重点提醒，但不是唯一检查范围。逐条回答并附证据；只给出「是/否」不算完成。完整审查范围仍以目标分支的 `lean-cn-law-pr-review` Skill 为准。

1. 文件放对了吗？目录职责、命名和大小写是否符合当前阶段的规则？待讨论的目标结构不作为退修依据。修改架构规范本身时，单列规则变化及其依据，不能用同一 PR 放宽后的规则给自己放行。
    - 证据：`git diff --name-status` 中的每个路径是否符合 [`ARCHITECTURE.md`](../../ARCHITECTURE.md) 的目录职责与命名大小写；`repo_layout.py --report --base` 的违规与棘轮计数；修改架构规范本身时，单列规则变化及其依据，并确认没有用同一 PR 放宽后的规则给自己放行。
2. 数据从哪里来，谁在使用？正式构建是否依赖测试样本？生成物能否追溯到上游输入和生成脚本？有没有手改生成文件或冻结归档？
    - 证据：变更涉及的数据与生成物能否追溯到上游输入和生成脚本；正式构建是否依赖 `scripts/tests/` 等测试样本；`git diff --name-status` 中是否有手改的自动生成产物或冻结归档；相关脚本、生成器、映射与审计消费者是否同步。
3. 改完路径后，现有流程还能工作吗？沿调用方核对导入、生成器、CI 分流、审计范围和公开链接。对受影响的流程给出可复现的检查结果。
    - 证据：沿调用方核对导入、生成器、CI 分流、审计范围和公开链接；对受影响流程给出可复现的命令与结果，例如 `repo_layout.py --report --base`、`preflight_pr.py --base`、`verify_all.py --stage topic --base`、`build_site.py --check-topic --check-links --base` 与相关单元测试的输出。

## 六、记录格式与示例

固定记录包含以下五个字段：

```markdown
- 审查者：
- 基线提交：
- 实际差异指纹：
- 架构检查证据：
- 结论：通过／需修改／未核实
```

在「架构检查证据」中写明待审提交的完整 SHA、核验命令和实际结果。第四节命令成功时，最后一行是实际差异指纹。出具记录前和正式送审前，分别对照当时的目标分支和待送审提交重新核对快照。即使指纹相同，也要比对基线和待审提交。若有变化，按第二节更新记录。

填写示例（把尖括号中的内容替换为本次实际值）：

```markdown
- 审查者：只读独立子 Agent（未参与本次编写）
- 基线提交：<base 的完整 40 位提交哈希>
- 实际差异指纹：<上面指纹命令的输出>
- 架构检查证据：待审提交 <head 的完整 40 位提交哈希>。`python3 scripts/verification/repo_layout.py --report --base <base>` 报 0 违规，`python3 scripts/preflight_pr.py --base <base>` 通过，`python3 scripts/verify_all.py --stage topic --base <base>` 通过。
- 结论：通过

提交前独立复审检查点，不替代合入前社区独立审查。
```

记录随送审交付，可贴在 PR 正文自检区或交接消息中，但必须标注「提交前独立复审检查点，不替代合入前社区独立审查」，不得冒充社区审查的 `VERDICT: CONVERGED`。合入前仍按社区独立审查流程办理。

## 七、可直接复制的调用模板

复制下面整段，替换尖括号中的工作树路径、分支、基线提交与待复审提交，发给独立只读子 Agent；无法启动独立子 Agent 时，把同一段发给另一位未参与编写的贡献者：

```text
你是本次变更的独立复审者，未参与本次编写。请只读复核，不得修改、暂存、提交或推送任何文件。
工作树：<工作树路径>，目标分支：<分支名>，目标分支提交（target）：<40 位提交哈希>，合并基点（base）：<40 位提交哈希>，待复审提交（head）：<40 位提交哈希>。
先在指定工作树根目录按 docs/review/pre-submit-review.md 第四节核对快照。确认 git rev-parse --verify HEAD 等于 head，git merge-base <target> <head> 等于 base，git status --porcelain=v1 --untracked-files=all --ignore-submodules=none 成功且无输出。任一检查失败即停止，请准备方提供正确快照，不切换或清理工作树。
用 git diff --name-status <base>...<head> 列出变更。阅读目标分支现行的审查入口 .agents/skills/lean-cn-law-pr-review/SKILL.md 与 .agents/skills/lean-cn-law-pr-review/protocol.md（可用 git show <target>:<路径> 查看），按其中的核心三底线与本次实际差异命中的专项清单核对。

按目标分支生效的社区审查标准，只读复核实际差异，允许零发现。

证明义务由法定要求、项目规范和实际接口承诺共同确定，审查者不得自行扩大。

存活变异是进一步核查的线索，只有确认其违反既定证明义务且未被其他证明覆盖时，才构成阻塞。

每项阻塞意见必须给出可验证的依据和明确的完成条件，满足条件后应当结束该项审查。

完成本次核对即可结束，不为凑问题继续搜索。作者修订后默认进行一轮定向复核，仍有分歧时保留证据交由社区判断。

仅复用与本次 base、head 和实际差异一致的预检结果，重点核查机器检查未覆盖的判断。需要确认具体疑点时再独立复验以下命令并记录实际输出。
- python3 scripts/verification/repo_layout.py --report --base <base>
- python3 scripts/preflight_pr.py --base <base>
- 按改动范围补充定向核验，例如 python3 scripts/verify_all.py --stage topic --base <base>
架构合规重点提醒（逐条给出证据，只回答「是/否」不算完成）：
1. 文件放对了吗？目录职责、命名和大小写是否符合当前阶段的规则？待讨论的目标结构不作为退修依据。修改架构规范本身时，单列规则变化及其依据，不能用同一 PR 放宽后的规则给自己放行。
2. 数据从哪里来，谁在使用？正式构建是否依赖测试样本？生成物能否追溯到上游输入和生成脚本？有没有手改生成文件或冻结归档？
3. 改完路径后，现有流程还能工作吗？沿调用方核对导入、生成器、CI 分流、审计范围和公开链接。对受影响的流程给出可复现的检查结果。
最后输出固定记录（五个字段）和问题清单：
- 审查者：
- 基线提交：
- 实际差异指纹：
- 架构检查证据：
- 结论：通过／需修改／未核实
问题清单每条标明「违反既定要求」「待社区判断的分歧」或「范围外增强建议」，并给出可验证的依据与明确的完成条件；没有发现时如实写零发现。
在架构检查证据中写明 head 的完整 SHA。出具记录前再次核对快照和指纹，使用第四节的 git diff --full-index <base>...<head> | git hash-object --stdin，任一命令失败或版本变化时停止，不沿用旧记录。
本记录仅作提交前独立复审检查点，不替代合入前社区独立审查，不要输出 VERDICT: CONVERGED。
```

贡献者复核：无法启动独立子 Agent 时，把上面整段模板原样发给另一位未参与本次编写的贡献者，请其按同一审查标准、架构三问与记录格式只读复核并回填同一份记录。
