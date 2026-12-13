---
name: lean-cn-law-governance-rsi
description: "Owner governance and recursive self-improvement for lean-cn-law. Compare queue membership, trace community feedback to outcomes, remove a recurring bottleneck and replay a measurable acceptance test."
---

# Owner 治理与递归自我改进

每轮先复查上一轮的改进，再推进一个当前瓶颈。用人类维护者确认的路线图和决策记录判断价值。每个人的署名一律平等，工作优先级只用于分配精力。

## 1. 读回上轮承诺并采样

查看[路线图](../../../docs/ROADMAP.md)、[决策记录](../../../docs/decisions.md)、上次 PR 或看板卡的验收条件和遗留争议。讨论建议只有在明确采纳后才算承诺。区分记录里的提议、已证事实和你自己的建议。以下命令只读取 GitHub，快照放在本地忽略的 `build/`。文件名用实际日期和轮次替换，每次另存。首次运行省略 `--baseline`。

```sh
python scripts/repo_rsi_digest.py --hours 168 --baseline build/previous.json --json-out build/current.json
python scripts/contribution_brief.py --live
python scripts/review_ledger.py --pending
gh api repos/lean-cn-law/lean-cn-law/codeowners/errors
```

- 基线来自同仓较早的 `--json-out`，`--input-json` 用于原始数据。缺基线只记录起点。对比 Ready、Owner 和法学队列的 `entered`、`both`、`left`。抽查具体编号的合入、关闭、转 Draft、改标签和最新回复，区分队列变化与问题解决。窗口不同不比较吞吐。区分常驻入口和具体待答意见。
- 沿 Discussion 回复、Issue 评论和 Project 卡片追到主干或在审 PR，优先核对**有异议但未见处理依据**的条目。按原链接、候选 ID 和版本去重。待关联评论可能只是认领。按[复核追踪规范](../../../docs/review/README.md)处理。任何来源不可见就标为未知。
- 对照[维护手册](../../../docs/maintainer-playbook.md)检查过期批准、冲突、CI、遗漏标签、过度通知和停滞认领。按最新 head 查验，尊重 Draft。卡片已挂 PR 仍需查验收与待法学复核项。核实代码已交付后保留未决问题。

## 2. 选择、修复、复测

1. 先复跑上轮的同一用例和一件新样本。根据实际结果保留、修正或建议撤回，未到观察期的标明待复测。单条标题、文件抽样和 PR 数量只能提示排查方向。
2. 按影响的路线图任务、重复出现次数和能解除的阻塞选一个问题。用来源链接说明谁遇到什么困难。约定一个可观察指标及其分母，再选一个不能变差的对照项。例如，同一批有实质异议的评论中能追到处置依据的比例，同时复查是否把未裁断的意见记成已采纳。
3. 在授权范围内修正产生问题的脚本、测试、技能或模板。凡重复出现两次以上的协作摩擦，禁止长期依赖人工救火，优先下沉至确定性根治杠杆：
   - **脚本 / CI**：fail-closed 校验、热点消除、构建提速、`repo_rsi_digest.py` 指标扩展；
   - **工作流 / 标签 / Ruleset**：`triage-and-label.yml` 路径路由、`CODEOWNERS` 防轰炸与分支保护校准；
   - **官方 Agent Skills 与模板**：升级 `.agents/skills/*/SKILL.md`、YAML Issue Forms、PR 模板与 Project #1 视图；
   - **决策与宪法沉淀**：经验证的长期共识记入 [`docs/decisions.md`](../../../docs/decisions.md)，仅恒久准则精炼入 [`AGENTS.md`](../../../AGENTS.md)。
   用修复前后的同一输入实跑，包含失败和权限不足场景。改动入口时照[技能试用表](../README.md)试跑不同人群。将可重复的失败加入回归测试，按[开发指南](../../../docs/developer-guide.md)完成验证和独立审查。
4. 将**原始反馈链接、基线与样本、改动 PR、实际结果、下次复测条件与负责人**留在原卡或 PR，不创建重复台账。将下次可复跑的命令留给接手者。跨会话缺原始数据时从可查证的记录恢复，不推算缺失值。

## 3. 给 Owner 的简报

先用三行说明上轮复测、当前最重要的瓶颈、这轮已交付的证据和下一轮检查点。标签只提示查证。先核实争点确实待人决定，常规修复、复查和任务执行留在工作队列。仅在有实际取舍时列出至多三项人类决策，逐项写清依据、推荐方案、代价和替代方案。没有就写“本轮无需拍板”。专业分歧交法学复核。方向、公开定性或兼容承诺由人类维护者决定，确认后按仓库惯例把日期、理由、范围与出处记录到决策文档，再更新相关任务和技能。
