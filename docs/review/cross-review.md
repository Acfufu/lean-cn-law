# 多份公开初审意见交接

`cross_review.py` 接收 [review_exchange 导出的同批问题](README.md)和逐人逐题的公开初审标注。本地生成每题一行的 `results.jsonl` 和保留全部结构化标注的 `replay.json`。以原有 `review_exchange.py import` 生成试点页面可导入的待核备料。

## 用一条真实导出题回放

从仓库根目录在 PowerShell 运行以下命令。每次回放使用新目录。示例中的两份意见只是测试输入，用于触发分歧分支。

```powershell
$demo = 'build/cross-review-demo'
python scripts/review_exchange.py export --focus 劳动合同法 --kind premises --limit 1 -o "$demo/questions.jsonl"
@'
import json
from pathlib import Path
import sys

folder = Path(sys.argv[1])
question = json.loads((folder / "questions.jsonl").read_text(encoding="utf-8"))
common = dict(id=question["id"], key=question["key"], round=1, model="demo",
              prompt_version="example-v1", premises=[], arguments=[], counterexamples=[],
              objections=[], open_questions=[], sources=[])
rows = [
    dict(common, participant="a", role="source", model_snapshot="unknown",
         assessment="yes", reason="Simulated label A for replay."),
    dict(common, participant="b", role="counterexample", assessment="no",
         reason="Simulated label B for replay.", counterexamples=["Simulated counterexample."],
         objections=["Simulated objection."], open_questions=["Simulated open question."]),
]
with (folder / "annotations.jsonl").open("x", encoding="utf-8", newline="\n") as out:
    for row in rows:
        out.write(json.dumps(row, ensure_ascii=False) + "\n")
'@ | python - "$demo"
python scripts/cross_review.py "$demo/questions.jsonl" "$demo/annotations.jsonl" --participant a --participant b --round 1 -o "$demo/handoff"
python scripts/review_exchange.py import "$demo/questions.jsonl" "$demo/handoff/results.jsonl" --tool "交叉审查（自报）" -o "$demo/notes.json"
```

汇总结果为 `unknown`。在 `notes.json` 中可查看两份备料以及反例、异议和待核问题，人工字段应为 `choice=""`、`reason=""` 和 `finished=false`。`--tool` 以示例中的值运行，可复现汇总时执行的单题备料长度校验。

## 标注与汇总

- 输入使用 UTF-8 JSONL，每位匿名参与者对每道题提交一行。用重复的 `--participant` 声明完整名单，至少两位。标识使用小写 ASCII 字母、数字、下划线和连字符，以字母或数字开头。同题每个标识限一份。按名单顺序展示，各题沿用原导出顺序。
- 从原题复制 `id` 和 `key`。每行填写 `participant`、`role`、整数 `round`、`model`、`prompt_version`，并可填写 `model_snapshot`。模型可写提供方及实际模型 ID，快照未知可省略或填 `null`、`"unknown"`。把提示模板版本填入 `prompt_version`，如 `source-v1`。角色填公开的分工，同批 `round` 须与命令一致，默认 1。
- 从题目的 `choices` 选择 `assessment`，在 `reason` 写简明理由。用字符串列表提交可公开的 `premises`（适用前提）、`arguments`（可核对论据）、`counterexamples`（反例）、`objections`（异议）、`open_questions`（待核问题）和 `sources`（公开来源）。无内容填空列表。来源尽量写明规范全称、版本、条款和官方定位。名单缺项、同题重复参与、版本键不符、重复 JSON 字段和格式外字段均会报错。
- 判断不同、有反例、明确异议、未决问题、有意见选择 `unknown` 或缺公开来源时，汇总取 `unknown`。选择相同、均列出来源且没有上述待核事项时，汇总展示共同选择供复核。脚本按结构字段判断，法源效力、真伪、适用性及自由文本里未显式填报的分歧由人工核对。
- 备料将角色、理由和各列表中的换行显示为 `⏎`，让文字留在原归属行内。`replay.json` 保留原始字符串和换行。
- 汇总命令对照导出的问题编号、版本键和选项。原 `review_exchange.py import` 最终对照当前仓库核查完整题包及可用状态。原入口限制为单题备料 10,000 个 UTF-16 单元，整份导入文件最多 5 MB。过长请与提交者核对并缩短公开备料，批次过大可重新导出较小批次。工具不会截断意见。

## 回放与使用边界

保存原始两个输入、对应版本的仓库和 `replay.json`。回放记录包含格式版本、Python 版本、轮次、名单顺序、导入工具标签、两份原始输入和汇总 JSONL 的 SHA-256，以及按原输入顺序保留的标注。以相同参数写入另一个新目录可对比产物。摘要用于检查文件内容是否一致。参与者、角色、模型、快照和提示版本均为自报，摘要不提供签名、身份或独立性证明。

输入限可公开的材料及简明理由。避免私密案情、真实身份或账号、受限内容、完整私有提示和隐藏推理。首批工具只交接已完成的标注，由参与者自行分工，复核者在试点页面逐题决定是否采纳。公开台账沿用现有人工复核流程。

## 交叉复核工作台

[交叉复核工作台](https://lean-cn-law.com/cross-review.html)按批次展示原题和逐人意见。原有的[按问题复核](https://lean-cn-law.com/review.html)与[三题一轮试点](https://lean-cn-law.com/pilot.html)入口仍可用于人工判断和备料导入。

1. 运行 `review_exchange.py export` 导出当前可用题，按上文完成公开标注，再运行 `cross_review.py`。
2. 为该批选一个简短的 ASCII 目录名，限小写字母、数字和分隔各段的连字符，最长 48 字符。将未改动的导出 `questions.jsonl` 和汇总生成的 `replay.json` 放入 `docs/review/cross-review/<批次名>/`。保持 UTF-8 和 LF，摘要按文件原始字节核对。模拟批次名须以 `demo-` 开头，已发布的[三题模拟批次](cross-review/demo-labor/)可用于了解目录结构。
3. 运行 `python scripts/build_review.py --check`。每批两个文件合计最多 1 MB，整份发布索引最多 5 MB。请缩小单批的题量和备料体积，并限制同时发布的批次数。

构建核对完整题包摘要，按记录中的名册、轮次和结构化标注复算汇总摘要。该目录只需这两个交换文件。来源文件的原始标注字节须由贡献者另行保留，回放中的原标注摘要是提交人自报的记录。参与者、角色和模型均为自报。只要批次内有题变更或下架，整批就会标为失效并从可选批次中移出。构建和 `--check` 会列出失效的批次名。需要更新时，按当前题面重新导出并核对意见后回放。

### 阅读和对照意见

浏览原题时，有版本施行日期的题会显示该日期。原题和已有证据链接就在引文下方。判断选项不同的题归入「分歧」，选项相同但存在反例或明确异议的题显示「有待核事项」。

如需白话导读，可在同一批次放置可选的 `prompts.json`。以[三题演示](cross-review/demo-labor/prompts.json)为例，每项用当前题包中唯一的 `key` 对应一句中性的阅读问题。文件为非空 JSON 对象，UTF-8 无 BOM、LF 换行，最多 64,000 字节。每条为单行可打印文本，首尾不留空格，最多 120 个字符。过期、重复或有歧义的键会阻止构建。请在审查时对照原题逐条核实导读是否忠实。

导读只用于问题树和题头，页面仍展示原题的主张与条文摘录。没有导读时以原题标题为题头。导读随站点索引或便携快照交付，不参与模型调用、意见导出、题包及回放摘要。GitHub 两份摘要的核对只涵盖题包和回放。更新导读后要重新构建页面。

左侧问题树按当前批次的法律方向、法律名称、具体问题展开。方向沿用题包的 `dep`，缺失时列为「未分类」。第二级采用标题开头的书名号名称，缺少前缀时列为「其他题目」。配对题仍是同一道题。左上角可以收起或打开问题树，窄屏默认收起。上一题、下一题沿筛选后的树中题目顺序移动。

模型论证默认折叠。打开「并排对照」后，可任选两位不同的参与者逐字段比较。默认显示第一位参与者和首位与其判断不同的参与者，所有判断相同时显示前两位。手机上每个字段会把两份意见上下排列。

### 阅读和汇总判断分布

在题目下方分别查看「模型初审」与「人工复核」。每组单独显示样本数、各选项的份数与占比，点开选项可读到相应的理由和依据，包括少数意见。各项占比独立四舍五入。「分歧」筛选会列出任一组内部选择不同的题目。模型意见按本轮参与者标注计数，同一模型可被多人使用。人工意见按本题本版的整题记录计数。「材料不足」是有效选择，未保存的草稿和针对某份模型意见的批注不进入整题分布。

1. 每位复核者直接填写整题判断和依据，保存并导出评论。援引实务时，请分别注明司法解释、具体裁判或处罚决定的可核对来源，并将个人观察单列。只交接可公开的材料。
2. 汇总者打开同一批次的同一道题，在「人工复核」中选择「导入评论 JSON」，可多选文件。文件只在本机读取。页面按批次、示例标志、轮次、回放格式与摘要、题号、材料标识和语料版本核对，忽略其他题目。每次最多 24 个文件、共 8 MiB，每个文件最多 2 MiB 和 1,000 条评论，每题最多 256 个外部来源。
3. `cross-review-comments/1` 导出文件顶层的 `reviewer_id` 为本页随机生成的来源码。重复导入、本次导出再导入均不增加份数。本页改判后再次保存会替换原判断。外部同码的不同修订不会互相覆盖，有冲突时清除本题导入，只导入选定版本。旧文件缺少来源码时不计入统计。重开页面会换码，同一人可能有多份文件，请在汇总前按来源核对并各选一个版本。
4. 导入不改变「我已评论」、个人草稿、正式台账或采纳状态。清除只移除当前题的外部记录，关闭页面会清空本页数据。「导出评论」仅包含本页自己保存的评论，请另行保留收到的文件。

分布描述本次收集的意见。它不能证明复核人身份、独立性、法律结论正确性或法院的裁判比例。某项意见占多数也不消除反例、证据缺口或解释分歧。

### 回看易错点

在问题树选「易错点」，再选一道题，会展开「易错点与复核记录」。这个筛选保留题面有异议、公开复核有异议或修订或重新复核、模型提出异议或反例或待核问题，以及当前版本整题评论带有问题标签的题目。只要有线索就能进入，不要求两份意见的结论相反。也可在任一题手动展开该栏。

- 题包沿用 `build_review.collect()` 和 `review_exchange.packets()` 的原始字段。上游 `review_ledger` 已核对证明范围勘误，复核事件和来源链接由既有构建过程绑定。本页按题展示异议、说明、算例和已有的公开复核来源。主干证明链接指向当前文件，复现时以题包和证明版本为准。例如[第 97 条的月份边界勘误](https://github.com/lean-cn-law/lean-cn-law/pull/1758)保留了等号情形。
- 逐类归并本轮模型提出的相同文字，保留提出者。人工部分展示本题本版已保存或已导入的带标签整题评论。改判、清除导入会更新显示。可用「前提缺失」「法源有误」「推理偏差」「需补材料」记录问题，将触发条件、反例和公开依据写进理由与建议。
- [复审案例](https://github.com/lean-cn-law/lean-cn-law/issues/1854#issuecomment-7672127671)与[实务反馈](https://github.com/lean-cn-law/lean-cn-law/discussions/1838#discussioncomment-20367700)仅用作复查方法。线索数量不能推算错误率。保存或导入评论不会更改公开复核结论。要留给后续批次，先导出，核对后按原流程交回上游。后续题包只采用原流程已收录的材料，过期版本不自动搬入。

### 打开、刷新和分享

GitHub Pages 工作台打开时先读取同源发布索引。点击「刷新结果」会重新读取索引，再核对选中批次在 GitHub 主干上的 `questions.jsonl` 和 `replay.json`。两份文件的 SHA-256 均匹配，表示 GitHub 文件与该发布快照的版本一致。题目可用状态仍以发布索引为准。索引读取失败时继续用当前可用的索引快照。

使用 `--portable` 可生成内联资源和快照的独立 HTML。目标目录的 `cross-review.html` 默认打开中文，`en/cross-review.html` 默认打开英文。任一个文件均可作为独立 Artifact 使用，并可在文件内切换语言。切换前请保存草稿并导出需保留的评论。便携版打开时直接显示内置快照，点击「刷新结果」才会从公开 GitHub 仓库核对选中批次的两份文件。

```powershell
python scripts/build_review.py --portable build/cross-review-portable
```

便携版默认核对 `lean-cn-law/lean-cn-law@main`，也可用 `--cross-source OWNER/REPO@<40 位提交 SHA>` 指定含该批次的公开提交。首次生成后新增的批次须重新构建才会进入便携包。两种入口遇到文件摘要不匹配或网络故障时，都会提示核验状态并继续显示已有快照。

使用「复制本题链接」分享批次、题号和结果版本。便携版复制的是线上工作台地址，该批次和版本发布后才可在线打开。链接指定的批次失效、题目找不到或结果版本已更换时，页面会提示原因。可选批次仍存在时，可明确打开其当前版本。批次已下架时，回原题核对现行依据。

### 评论与交接

宽屏右侧常驻「我的复核」，可收起。窄屏或收起后，点击右上角「写评论」打开面板。默认评论整道题，直接点选判断、写下理由。页面不会预选结论。

若只想批注一份意见，在意见卡或两两对照中点「评论此意见」。面板会标出对应模型，点「返回整题」即可继续写原来的整题评论。每个批次结果版本、题目和评论对象分别保留编辑内容与已保存评论。评论只存在当前页面的内存中，重新加载或关闭页面会清除它们。

- 点击「保存评论」后，用顶部向下箭头「导出评论」下载已保存评论的 JSON。窄屏需先收起面板。仍在编辑的草稿不会进入导出文件。
- 「复制 GitHub 评论」把当前题目和对象上填写完整的评论转为 Markdown。核对复制内容后，可自行粘贴到对应 GitHub 原帖并发表。模拟批次仅供演示，评论区省略真实原帖入口，请勿把示例评论发到真实复核帖。
