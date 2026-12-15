# 法学复核批量备料、事件登记与模型纠偏操作细则 / Batch Prep, Logging & Model Correction Reference

> 本文件为 [`lean-cn-law-legal-review/SKILL.md`](SKILL.md) 的按需操作细则，**仅当需要运行命令行批量备料、校验多争点修订链、登记公开复核事件或推进 Lean 模型纠偏 PR 时读取**；日常面向法律人的一屏问答无需加载本文件。

## 一、批量备料与多争点校验

1. **批量导出与导入 AI 备料**（详细字段规范见 [按问题复核使用说明](../../../docs/review/README.md)）：
   ```sh
   python scripts/review_exchange.py export --focus <法律或关键词> --limit 3 -o build/questions.jsonl
   python scripts/review_exchange.py import build/questions.jsonl build/results.jsonl --tool "工具名称及日期" -o build/notes.json
   ```
   - 先试 3 题再扩批；按法和时点复用检索结果，保留每题独立编号、例外和证据；优先呈现会推翻原结论的证据与工具间分歧。
   - 共用同一前提的问题只向复核者问一次，但必须逐题核对适用范围，**严禁把复核者对某一题的认可批量套用到其他题目**。
   - 无终端环境时，可直接在在线试点页点击「复制给 AI 备料」逐题处理；商业库与未公开备料不自动写入台账。
2. **单题含多个独立争点时**：用 `python scripts/review_points.py <points.json> <records.jsonl>`（查看争点键用 `--list-keys`）按原题选区分别校验模型记录与人工独立修订链，确保不同争点的复核意见互不串用。
3. **跨版本条号与引用证据核查**：
   ```sh
   python scripts/edition_links.py --check
   python scripts/citation_evidence_gaps.py --source <id> --article <n> --paragraph <p> --as-of YYYY-MM-DD
   python scripts/authority_evidence.py
   ```
   用于排除主法修订后条号重编造成的引用误报。

## 二、公开复核事件登记（维护者 / 协作者）

登记时须附原帖与评论链接、题目编号、官方依据版本、争议前提与结论变化，严格区分“认领、社区意见、异议、作者自查、独立法学复核、模型修订、正式采纳”，未公开草稿、口述转述与 AI 备料不得冒充独立法学复核：

- **全国 300 部法律条文语义初筛事件**：记入 `results/national_300_semantic_audit/review_events.jsonl`；
- **对照样本与专题复核事件**：记入 `docs/review/links/` 下按日期命名的 JSONL 分片文件；
- **证明概括超出定理实际范围的勘误**：记入 `docs/review/proof-scope.jsonl`；
- **内部性质分类键映射**（仅在写入结构化台账或 JSON 时使用，向法律人展示时始终用中文）：
  - 立法技术瑕疵 → `legislativeDefect`
  - 待补解释空白 → `interpretiveGap`
  - 立法有意留白 → `constructiveLeave`
  - 模型前提偏差或误报 → `falsePositive`

## 三、推进模型纠偏或升级为 Lean 4 证明 PR

1. **线索确有依据，需补写或完善形式化证明**：整理已核版本、适用条件、竞争解释、具体反例及尚缺证明，交由[形式化建模技能](../lean-cn-law-formalize/SKILL.md)推进。分别核实“Lean 定理究竟证明了什么”“独立法学意见是否支持该前提”“维护者是否正式采纳”，缺哪项就保留待处理。
2. **确认为误报或前提遗漏**：定位到引文截断、版本混淆、遗漏但书、量词偏差、单位换算或编码错误，用同一输入复现并追查上游共享提取器/生成器，一次性排查所有同类题目，避免只关掉报告里的单行。
3. **修改既有 Lean 定义或定理后的影响面重算**：
   ```sh
   # 修改前运行
   python scripts/review_impact.py snapshot --lean -o build/before.json
   # 修改并编译通过后运行
   python scripts/review_impact.py snapshot --lean -o build/after.json
   # 沿依赖图比对受影响复核题
   python scripts/review_impact.py diff build/before.json build/after.json
   ```
   按需再运行 `scripts/review_queue.py` 与 `scripts/review_diff.py` 输出增量复核题包与前后对照页，列明哪些条目改变、哪些应保持不变。
4. **反例修正与公开定性变更**：修正既有反例时，按 [`docs/maintainer-playbook.md`](../../../docs/maintainer-playbook.md) 同时重跑原反例与一个本应适用该条的正面场景，写清“哪项前提改变了结论”；存在多种合法解释或裁量空间时保留分歧及各自成立条件；涉及已公开确认结论的定性变更时，提请贴上 `needs-owner-decision` 标签（兼容既有自动化脚本名，面向全体 Maintainer 与法学负责人共同拍板），形成共识后提炼记入 [`docs/decisions.md`](../../../docs/decisions.md)。
