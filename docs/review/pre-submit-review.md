# 提交前独立复审检查点

作者在创建 PR、把草稿转为 Ready for review，或向原 PR 分支推回修订并请求复审之前，先完成一次只读的独立复审检查。本页说明检查点的定位与边界、何时暂停送审、复审者要求、审查起点与本地预检命令、独立复审三问、记录格式与调用模板。

## 一、定位与边界

- 本检查点位于送审之前：创建 PR、转 Ready for review、推回原分支请求复审。它只做只读复审，核对本次变更是否违反既定要求，帮助作者在送审前补齐证据与记录。
- 本检查点与合入前的社区独立审查（[`lean-cn-law-pr-review`](../../.agents/skills/lean-cn-law-pr-review/SKILL.md)，产出 `VERDICT: CONVERGED`）分别记账、不互相替代。合入前的社区独立审查仍按该技能与[独立 PR 审查输出格式与机审规则](../../.agents/skills/lean-cn-law-pr-review/protocol.md)执行。
- 判据沿用[证明义务与阻塞项的完成条件](../../.agents/skills/lean-cn-law-pr-review/protocol.md#证明义务与阻塞项的完成条件)。
- 不新增或改动任何 CI Job。本地预检复用 `scripts/verification/repo_layout.py`（`--report --base`）与既有 `scripts/preflight_pr.py`。
- 参与本次编写的人不担任复审者；复审者只读审查，不改动文件。

## 二、何时暂停送审

送审前先检查独立复审记录：

> 先检查独立复审记录。记录缺失、与当前差异不符或仍有未核实项时，暂停送审，按提交前复审指引处理。无法启动独立子 Agent 时，请另一位未参与编写的审查者复核。

出现以下任一情形时，先暂停送审，补齐记录或完成复审后再提交：

- 没有独立复审记录；
- 记录中的实际差异指纹与当前差异不一致（差异已变化，旧结论失效，须重跑）；
- 记录中仍有「未核实」项，或结论为「需修改」。

复核节奏沿用[送审检查](../../.agents/skills/lean-cn-law-pr-repair/ready.md)的既有口径：作者修订后，送审前默认最多进行一轮定向复核；仍有分歧时，保留证据交由社区判断。送审前复审仅在确认变更违反既定要求时阻断送审；只有增强建议时直接放行。

## 三、复审者

- 优先启动未参与本次编写的只读独立子 Agent，按文末的调用模板复核。
- 无法启动独立子 Agent 时，请另一位未参与编写的贡献者按同一模板复核。
- 复审者只读检查，不修改、不暂存、不提交或推送文件；输出固定记录与问题清单（标明阻塞或建议），交作者处理。

## 四、审查起点与本地预检命令

把 `base` 设为本次 PR 的合并基点（目标分支提交或完整 40 位 SHA），`head` 设为待送审的完整 40 位提交 SHA。先列出变更路径、适用规则与待核项，再复用现有脚本做本地预检：

| 用途 | 命令 |
|---|---|
| 查看变更路径 | `git diff --name-status <base>...HEAD` |
| 目录契约 L1–L11、棘轮计数与违规（规则见 [`ARCHITECTURE.md`](../../ARCHITECTURE.md)） | `python3 scripts/verification/repo_layout.py --report --base <base>` |
| 作者侧待核项一键预检 | `python3 scripts/preflight_pr.py --base <base>` |
| 按改动范围补充的定向核验 | `python3 scripts/verify_all.py --stage topic --base <base>`（或 `--stage checks --base <base>` 等阶段） |

- 只改文档或 Agent Skills 时，至少运行目录契约、一键预检与 `--stage topic` 定向核验，并运行受影响的单元测试（如 `python3 -m unittest ...`）；草稿文件可用 `python3 scripts/tests/test_human_readability.py --check-draft <草稿路径>` 预检。
- 修改站点渲染的文档或页面时，补充 `python3 scripts/build_site.py --check-topic --check-links --base <base>`（`--base` 需完整 40 位 SHA）。
- 改动超出文档范围时，按 `python3 scripts/preflight_pr.py --help` 与 `python3 scripts/verification/verify_all.py --help` 选择适用的阶段与选项，并在记录中如实写明实际运行与跳过的项目。

## 五、独立复审三问

逐条回答并附证据；只给出「是/否」不算完成。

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

实际差异指纹按以下命令计算：

```bash
git diff --full-index <base>...<head> | git hash-object --stdin
```

送审前重新计算并比对差异指纹；差异变化后旧结论失效，须重跑。

填写示例（把尖括号中的内容替换为本次实际值）：

```markdown
- 审查者：只读独立子 Agent（未参与本次编写）
- 基线提交：<base 的完整 40 位提交哈希>
- 实际差异指纹：<上面指纹命令的输出>
- 架构检查证据：`python3 scripts/verification/repo_layout.py --report --base <base>` 报 0 违规；`python3 scripts/preflight_pr.py --base <base>` 通过；`python3 scripts/verify_all.py --stage topic --base <base>` 通过
- 结论：通过

提交前独立复审检查点，不替代合入前社区独立审查。
```

记录随送审交付，可贴在 PR 正文自检区或交接消息中，但必须标注「提交前独立复审检查点，不替代合入前社区独立审查」，不得冒充社区审查的 `VERDICT: CONVERGED`。合入前仍按社区独立审查流程办理。

## 七、可直接复制的调用模板

复制下面整段，替换尖括号中的工作树路径、分支、基线提交与待复审提交，发给独立只读子 Agent；无法启动独立子 Agent 时，把同一段发给另一位未参与编写的贡献者：

```text
你是本次变更的独立复审者，未参与本次编写。请只读复核，不得修改、暂存、提交或推送任何文件。
工作树：<工作树路径>；分支：<分支名>；基线提交（base）：<40 位提交哈希>；待复审提交（head）：<40 位提交哈希>。
先运行以下命令并记录实际输出：
- git diff --name-status <base>...HEAD
- python3 scripts/verification/repo_layout.py --report --base <base>
- python3 scripts/preflight_pr.py --base <base>
- 按改动范围补充定向核验，例如 python3 scripts/verify_all.py --stage topic --base <base>
再按以下三问逐条检查，并为每条给出证据：
1. 文件放对了吗？目录职责、命名和大小写是否符合当前阶段的规则？待讨论的目标结构不作为退修依据。修改架构规范本身时，单列规则变化及其依据，不能用同一 PR 放宽后的规则给自己放行。
2. 数据从哪里来，谁在使用？正式构建是否依赖测试样本？生成物能否追溯到上游输入和生成脚本？有没有手改生成文件或冻结归档？
3. 改完路径后，现有流程还能工作吗？沿调用方核对导入、生成器、CI 分流、审计范围和公开链接。对受影响的流程给出可复现的检查结果。
最后输出固定记录（五个字段）和按阻塞、建议分类的问题清单：
- 审查者：
- 基线提交：
- 实际差异指纹：
- 架构检查证据：
- 结论：通过／需修改／未核实
其中实际差异指纹由 git diff --full-index <base>...<head> | git hash-object --stdin 计算。
本记录仅作提交前独立复审检查点，不替代合入前社区独立审查，不要输出 VERDICT: CONVERGED。
```

贡献者复核：无法启动独立子 Agent 时，把上面整段模板原样发给另一位未参与本次编写的贡献者，请其按同一三问与记录格式只读复核并回填同一份记录。
