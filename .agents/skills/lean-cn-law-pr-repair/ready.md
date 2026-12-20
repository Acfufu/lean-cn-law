# 作者怎样确认 PR 已经送审

首次提交、修订后再送审、接续自己的草稿，都以 GitHub 回读的状态为准。

实质性变更在首次直接创建 Ready PR、把 Draft 转为 Ready 或向原 PR 分支推回实质性修订并请求复审前，都要按[提交前复审指引](../../../docs/review/pre-submit-review.md)核对独立复审记录。协作中仍可创建或更新 Draft。

- 记录缺失时暂停送审，请未参与编写的审查者复审。基线、待审提交或实际差异指纹与记录不符时，先核对变化并更新记录。
- 沿用目标分支的[证明义务与阻塞项的完成条件](../lean-cn-law-pr-review/protocol.md#证明义务与阻塞项的完成条件)。确认违反既定要求时，修订后默认做一轮定向复核。复审后仍有分歧时保留证据交由社区判断，范围外的增强建议不阻塞送审。送审前复审不能替代合入前的社区独立审查。

1. **确定交付目标**。作者已授权送审、内容已完成、通过[提交前与提交后核验](../lean-cn-law-formalize/SKILL.md)并满足上述复审要求时，首次送审直接创建 Ready PR。工具默认创建草稿时，在同一轮完成转换。远端 CI 排队和等待社区独立审查都可以在 Ready 状态下继续。
2. **核对原 PR**。已有 PR 就沿用。设 `pr` 为原编号，确认当前账号是作者，目标分支、来源仓库和分支均匹配，`state` 为 `OPEN`，`headRefOid` 等于本轮已核验的完整提交哈希。检查正文、最新评论和状态变化，尊重作者后来明确转回草稿的决定。同一账号下的其他任务也要核实委托。
3. **只转换自己受托送审的草稿**。满足上述条件且 `isDraft=true` 时执行 `gh pr ready "$pr" -R "$repo"`，随即重查。已经 Ready 的只核对。提交变化则重新核验，已关或已合入则停止。

```sh
repo=lean-cn-law/lean-cn-law
gh api user --jq .login
gh pr view "$pr" -R "$repo" --json url,author,state,isDraft,baseRefName,headRepositoryOwner,headRepository,headRefName,headRefOid
```

只有回读确认同一提交仍开放且 `isDraft=false`，才向作者报告「已送审」，附链接、提交哈希和检查状态。合入另按[独立审查流程](../lean-cn-law-pr-review/SKILL.md)办理。

若先前约定由维护者确认，收到可以送审的答复后，按原委托回到第 2 步。作者要求保留、仍在开发、专作负控或存在明确前置依赖时，保留 Draft，写清原因和恢复送审的条件。授权不足或转换失败时，如实说明当前状态和缺口。遇到他人草稿，只依据公开记录核实意图，必要时在原有协作渠道提醒作者，避免重复打扰。
