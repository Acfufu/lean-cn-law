# 从原文款位抽取独立盲标样本 / Independent source sampling

`norm_blind_sample.py` 为 [#1555](https://github.com/lean-cn-law/lean-cn-law/issues/1555)
提供离线抽样命令。抽样总体来自 `norm_sources.CorpusIndex` 解析的、已通过
`corpus_checksums.read_verified_corpus` 校验的本地原文款位，不读取模型预测、
候选 Norm、覆盖报告或既有标注。仅使用 Python 标准库和仓库已有源码索引。

## 运行

在仓库根目录保存如下计划为 `plan.json`。日期、非负整数种子、语料 ID、
该版完整 SHA-256 和每层非负整数配额必须显式给出；一个语料版本只列一次。
这里的摘要对应仓库内《个人所得税法》和《劳动合同法》的指定原文快照。
采用其他版本时，应核对 `corpus/manifest.json` 后显式更新计划，程序不会自动换版。

```json
{
  "schema": "cnlaw.norm.blind-plan.v1",
  "as_of": "2026-12-12",
  "seed": 1555,
  "strata": [
    {
      "corpus": "income_tax_law",
      "sha256": "09f7537808cedd341e04822c4f26442ae5b85d37462619beff5fe3e61359beb3",
      "quota": 10
    },
    {
      "corpus": "labor_contract_law",
      "sha256": "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428",
      "quota": 12
    }
  ]
}
```

```sh
python3 scripts/norm_blind_sample.py plan.json > blind-sample.json
python3 -m unittest discover -s scripts/tests -p test_norm_blind_sample.py -v
```

`--root /path/to/checkout` 可指定本地语料根目录，也用于受控测试夹具。
命令不会下载原文或调用模型。`CorpusIndex` 会校验整个已注册语料清单；
即使损坏的是计划外语料，索引初始化失败也不会输出抽样结果。
命令的标准输出和标准错误显式使用 UTF-8 与 LF，避免本地终端编码改变原文。
结果只写到标准输出，示例的重定向文件由调用者保存，不写入统计或归档。

| 退出码 | 含义 | 输出 |
| --- | --- | --- |
| `0` | 所有层满足配额（也支持显式零配额） | 标准输出完整 JSON |
| `1` | 至少一层合格款位不足 | 标准输出实际抽取结果、逐层短缺和排除详情 |
| `2` | 计划、版本、校验或源码索引有错误 | 标准错误输出诊断；不输出样本 |

零配额层仍枚举总体、核查效力并报告排除数；不会抽取样本。某层不足时，
抽取该层全部合格款位，记录 `shortfall`，不重复抽取，也不从其他层挪用配额。
`complete` 只表示本次配额满足，不表示完成标注或法律复核。

## 抽样总体与确定性

一层是计划中的一个**语料版本 ID**。抽样单元是该版解析出的一个款位，
唯一键包含 `corpus`、`sha256`、`article`、`suffix`、`path`。
款路径固定为 `[款号]`，项、目保留在整款原文中，不再重复计为抽样单元。
增设条的 `suffix`、同条不同款和无条号正文的 `article=0` 均保留。

算法 `sha256-ranked-paragraphs-v1` 对以下对象作 UTF-8 的规范 JSON 编码
（键排序、无多余空格、不转义非 ASCII 字符），计算 SHA-256，按摘要升序取配额：

```text
{"algorithm": ALGORITHM, "seed": seed, "source": 完整款位对象}
```

摘要相同时以完整款位键排序。最终样本按完整款位排序输出，每层独立处理。
在相同源码、语料与效力证据下，重复运行、反转计划层顺序或索引遍历顺序均产生
逐字一致的结果。改变种子会重新排序；增删其他层不影响既有层的选择。
`eligible_frame_sha256` 是该层全部合格位置按位置排序后规范 JSON 的 SHA-256，
用于复核抽样总体是否相同。种子、配额和语料范围应在看见标注结果前固定，
程序不能证明操作者没有事后挑选计划。

总体仅覆盖显式指定、已收录版本中的**解析款位**。未收录法律、未纳入计划的版本、
解析器未识别为款的标题/附表等不进入总体；不能据此推断全国法律覆盖率。
不按模型是否有预测、关键词、规范类型或候选分数筛选，因此无预测位置也有机会入样。

## 日期、排除与版本证据

日期采用 `YYYY-MM-DD`，窗口包含起始日，不包含终止日。沿用
`CorpusIndex.evidence` 的版本窗口及更具体的条款窗口：

| 情况 | 结果 |
| --- | --- |
| 计划摘要与登记版本不符 | `wrong_snapshot`，拒绝整份计划，不静默使用其他版本 |
| 实际原文缺失、被修改或目录成员不符 | `source_verification_failed`，无样本 |
| 无效力证据 | `unknown_validity`，排除并保留位置 |
| 尚未施行 / 已终止 | `not_yet_effective` / `no_longer_effective`，排除并保留窗口 |
| 款位无法回查 | `missing_path`，排除并保留位置 |
| 整款包含无法定位或不在有效窗口内的后代 | `unavailable_descendant`，排除整款并列出具体后代及原因 |

整款不会删去失效子项后冒充完整原文。未知效力不会当作有效；登记窗口内的
款位仍仅代表库内日期证据通过，不代替过渡规则、个案时际适用或人工法学判断。
缺少记录的后续修法也不会被这个离线工具自动发现。

输出 `strata[].edition` 保留该版本完整清单条目，包括来源地址、名称、日期、
文号及原文摘要等已有证据；不会为缺失字段猜测内容。`input_files` 固定清单和
版本事件文件的 SHA-256，`edition_events` 附与所选版本有关的登记事件。
每个样本保留所匹配窗口的层级、范围、起止日期与终止原因，以及核查过的后代路径。
这些证据应随抽样计划和结果一同保存。

## 原文与计数口径

样本的 `source_file`、`source_file_sha256`、条标题与 `segments` 可回查原文。
每个片段的 `text` 是原文件的精确切片；`start_char`/`end_char` 是 Unicode
字符偏移，零基、左闭右开，**不是 UTF-8 字节偏移**。`start_line`/`end_line`
是一基、包含端点的原文件行号。多段原文分开存放，不拼成原文中不存在的连续引文。
按条目录语料同时保留目录整体摘要和具体原文文件摘要。

每层及总计均列出 `population`、`eligible`、`excluded`、`requested`、`selected`、
`shortfall`，满足 `population = eligible + excluded` 及
`requested = selected + shortfall`。排除列表与原因计数均可逐条复核。

所有样本初始标注均为：

```json
{"status": "unlabelled", "annotator": null, "norms": null, "notes": null}
```

`norms: null` 表示尚未标注，不能当作“人工确认没有规范”；空规范列表应只由
之后的人工作业产生。工具不预填规范类型、主体、行为、条件或例外。
整份结果为 `cnlaw.norm.blind-sample.v1`，**不是**评分器的 `cnlaw.norm.v1` 金标输入。
一款可能包含零条、一条或多条 Norm，`gold_norm_count` 保持 `null`。
抽取 1,800 个款位也不等于完成 1,800 条人工金标准规范。
与 #974 / #1491 的评分、误差分析衔接须待独立标注完成后另行核对，
本工具不修改或导入它们的实现。

## English contract

This offline CLI samples parsed source paragraphs from explicitly pinned corpus editions.
It reuses the repository's verified source index and recorded validity windows, and reads
no model predictions, candidate Norms, coverage reports or existing annotations.
The JSON plan must specify a canonical date, nonnegative integer seed, unique corpus
edition IDs, exact SHA-256 pins and nonnegative integer quotas. The example above is runnable.

Each corpus edition is an independent stratum. A paragraph is identified by its corpus,
digest, article, inserted-article suffix and full paragraph path. Items remain within their
paragraph; unnumbered bodies retain article zero. SHA-256 ranking of the canonical
algorithm/seed/source object produces a deterministic sample without replacement, with
position ordering for ties and output. Reversed inputs and repeated runs produce identical
results under identical code, source and validity evidence. Other strata cannot consume a
stratum's quota. The eligible-frame digest fingerprints the complete eligible position list.

Validity intervals include the start date and exclude the end date. Unknown validity,
inactive paragraphs and unlocatable positions are reported as exclusions. An inactive or
unlocatable descendant excludes its entire paragraph; source text is never trimmed to make
it eligible. A wrong requested snapshot or failed source verification rejects the run.
The source index verifies all registered corpora, including those outside the sampling plan.
Recorded validity does not establish case-specific temporal applicability or discover
unrecorded amendments. The frame covers parsed paragraphs of the selected editions only,
not all national legislation or material the source parser does not index as paragraphs.

The result includes full edition metadata, metadata-file digests, relevant edition events,
matched validity windows, checked descendant paths, exact source segments, source-file
digests and complete source positions. Segment offsets are zero-based Unicode character
offsets with an exclusive end; line numbers are one-based and inclusive. Separate segments
are never concatenated into an invented continuous quotation. Directory corpora retain
both the directory pin and the individual source-file digest.

Both stdout and stderr explicitly use UTF-8 and LF, independent of the local stream encoding.
Exit 0 means every requested quota is met, including explicit zero quotas. Exit 1 returns
the available sample and explicit shortfalls, without replacement or reallocation. Exit 2
reports an input/source error on stderr and emits no samples. Per-stratum and total counts
reconcile population, eligibility, exclusions, requested quotas, selections and shortfalls.

All annotation fields remain blank (`null`, with status `unlabelled`). A null Norm field
means unannotated, not a human finding of no Norms. The output has its own schema and is
not a completed gold input for a scorer. One paragraph may yield zero, one or several Norms;
the gold Norm count remains null. Neither quota completion nor sampling 1,800 paragraphs
claims completion of 1,800 human-labelled gold Norms. Human labelling and any later scoring
integration are separate work. The CLI cannot certify that an operator fixed the sampling
plan before viewing results, so retain the original plan and evidence with the sample.
