# Track W — 对外出版、双语站点与读者体验专项清单

> **仅当 PR 改动面向外部人类读者的文档或网站（`README*`、`site/`、`docs/{,en/}mapping/`、`docs/{,en/}findings*`、`docs/{,en/}amendment*`、`docs/public/` 或双语指南页面）时读取本文件。**

## 逐项核查

1. **双语同步与数值一致**：
   - 面向外部人类读者的文档（`README.md` / `README_EN.md`、`docs/mapping/` / `docs/en/mapping/`、双语研究与门户页）保持中英对称同步；
   - 算例数值在 Lean 代码、`Main.lean`、Markdown 文档与生成 HTML 页面间完全一致；
   - 修改由 `scripts/build_site.py` 渲染的文档页时，已运行 `python scripts/build_site.py --exclude-phase3` 同步对应 HTML 并通过 `build_site.py --check-topic --check-links --base <40位完整SHA>`。
2. **指标口径诚实边界**：
   - 严禁将冻结镜像子集、局部抽样或未经人工复核的机器初筛线索，宣称为“现行全部有效法律已验证总数”或“已确认漏洞”；
   - 严格区分“已人工复核确认”与“机器初筛待复核”两类公开结论，不混写统计口径。
3. **读者意识、反 AI 自造黑话与开发/科普分离**：
   - 站在**首次见到本项目的外部人类读者**（特别是法学研究者与实务人员）视角核验可读性（对照 [`lean-cn-law-clear-writing`](../../lean-cn-law-clear-writing/SKILL.md)）：严禁向人类暴露内部黑话（如“双桶/桶一/桶二”“语义扫雷”“七通道”“Part A/B”“M3.x/T01–T06”）、原始 JSON 卡片、裸英文代码枚举、未解释缩写或裸 PR 编号；
   - 公众报告与官网遵循极简书卷排版（禁用花哨 AIGC 宣传卡片、禁将图题画进 SVG 图内）；常规形式化或工程开发 PR 不混入 `site/public/` 图文公众报告。
4. **GFM 渲染、本地链接与历史归档纯度**：
   - Markdown 中原始 HTML 块（如 `</table>`、`<!-- contributors:end -->`）后必须留空行，否则后续列表会被吞入 HTML；避免在紧贴汉字的 `**...**` 内侧紧邻中文全角标点，以免 GitHub GFM 粗体解析失败露出裸 `**`；
   - 标题层级清晰，本地相对链接与锚点无断裂（注意 `--check-links` 仅校验本地目标文件，外部官方 URL 须人工或抽样核对）；
   - 已发布冻结的第一、二期研究与公众报告归档 HTML 零改动；阶段增量内容置于最新 `<!-- phase:v0.3 -->` 分区下方，影响研究结论的勘误记录入 `docs/audit-log.md`。
