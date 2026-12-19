# 按原文位置核对两份 Norm 标注 / Norm annotation agreement

本工具为 [#1589](https://github.com/lean-cn-law/lean-cn-law/issues/1589) 提供离线内容核对。
先给出明确的原文位置清单，再分别提交两份标注。缺少记录表示未标；只有明确填写
`no_rules` 才表示该份提交声称该位置没有规则。工具逐位置列出一致、分歧和未标完，
供人工裁定。

**内容一致不证明法律解释正确、标注人独立、标注穷尽，也不意味着已完成 1,800 条金标准。**
工具不读取预测文件、不指定哪方是真值，不计算预测精度、召回率或 Cohen's kappa。

## 运行

Python 3.10+，仅使用标准库和已合入主干的 `norm_batch.py`、`norm_sources.py`。
在仓库根目录执行：

```sh
python scripts/norm_annotation_agreement.py manifest.json left.json right.json > agreement.json
python -m unittest discover -s scripts/tests -p test_norm_annotation_agreement.py -v
```

三个输入均为一个 UTF-8 JSON 文档，不是逐规则 JSONL。命令仅向标准输出写报告，
不修改输入或仓库文件，不联网、不执行模型，也不重新抽样。
退出码 **0** 表示输入有效且报告已生成，报告可以包含分歧或未标完；**2** 表示
输入、文件读取或本地语料校验失败。不要将退出码 0 当作标注一致或法律正确。

## 输入约定

清单使用以下结构；这里的条款与后面的标注只演示数据格式：

```json
{
  "schema": "cnlaw.norm.annotation-manifest.v1",
  "as_of": "2025-09-01",
  "positions": [
    {
      "corpus": "labor_contract_law",
      "sha256": "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428",
      "article": 4,
      "suffix": 0,
      "path": [1]
    }
  ]
}
```

两份标注分别使用同一结构：

```json
{
  "schema": "cnlaw.norm.annotation.v1",
  "as_of": "2025-09-01",
  "records": [
    {
      "source": {
        "corpus": "labor_contract_law",
        "sha256": "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428",
        "article": 4,
        "suffix": 0,
        "path": [1]
      },
      "status": "unannotated",
      "rules": []
    }
  ]
}
```

| 提交方式 | 含义 | `rules` 要求 | 属于已完成 |
|---|---|---|---|
| 清单位置没有对应记录 | 未标 | 无记录 | 否 |
| `status: "unannotated"` | 显式保留未标状态 | 必须为空数组 | 否 |
| `status: "no_rules"` | 提交者明确声称没有规则 | 必须为空数组 | 是 |
| `status: "rules"` | 已提交一条或多条规则 | 必须为非空数组 | 是 |

`rules` 中每条记录沿用主干 `cnlaw.norm.v1` 格式，必填 `schema`、`model`、`prompt`、
`as_of`、`source`、`refs`、`kind`、`who`、`what`、`quote`。可选字段仍为 `when`、`amt`、
`scope`、`cond`、`exc`、`external_facts`。`model` 和 `prompt` 仅保留提交者填写的来源说明；
它们既不是人工身份凭证，也不能证明两份标注相互独立。
完整规则实例见 [left.json](../../scripts/tests/fixtures/norm_annotation_agreement/left.json)。

### 清单、日期和位置

- 位置身份由 `corpus + sha256 + article + suffix + 完整 path` 组成。
  `suffix` 缺省等于 0；不截短路径，不把父款、子项、增设条或历史版本合并。
- 通常使用 `path: [款号]`。也可明确选择主干位置格式所支持的整条 `[]` 或项、目路径。
  本工具按清单所选粒度逐项核对，不扩展清单或自动归组。
- 一条标注记录和它包含的**每条规则**的 `source` 必须与对应清单位置完全相同。
  不把来源在某项的规则自动挂到其父款；如需改变核对粒度，应由人工明确整理清单和标注。
- 两份文档和所有内嵌规则的 `as_of` 必须与清单一致，日期为规范的 `YYYY-MM-DD`。
- 即使标为未标或无规则，也核对位置、语料 SHA-256 及该日期的登记效力依据。
  规则另外复用主干 `check()`，核对逐字引文、引用位置及其效力。
  规则中的 `refs` 可指向清单以外的有效位置；标注记录的 `source` 不能在清单外。
- 语料支持范围与主干 `CorpusIndex` 相同，读取 `corpus/manifest.json` 和登记的版本事件。
  这不增加对全国 300 部批次镜像的新读取器，也不推定登记之外的效力事实。

## 比较与计数

仅双方都完成的位置进入可比集合。双方显式无规则属于一致；一方无规则、另一方有规则
属于分歧；任一方未标均为未标完，不为该位置输出“仅左/仅右规则”的内容差集。

比较同位置的**规则集合**，外层规则条目顺序无关。内容身份包括 `kind`、`who`、`what`、
`quote`、`when`、`amt`、`scope`、`cond`、`exc`、`external_facts`、完整 `refs`；来源和日期
已严格对齐。`model`、`prompt` 不参与内容相等判断，但原样保留。可选字符串缺省等于
`""`，可选列表缺省等于 `[]`，所有位置的 `suffix` 缺省等于 0。

规则内部列表保持顺序和重复次数；文字保持空白、大小写和原字符。
只改条件或例外就会报分歧，不推断两种写法是否法律等价。

报告的 `summary` 满足：

```text
manifest_positions = agreed_positions + disagreed_positions + incomplete_positions
comparable_positions = agreed_positions + disagreed_positions
incomplete_positions = left_only_unannotated_positions
                     + right_only_unannotated_positions + both_unannotated_positions
```

`agreement_rate` 使用精确整数分子、分母，例如 `{"numerator": 2, "denominator": 5}`。
空清单或没有双方完成的位置时为 `null`，不输出 0%、100% 或其他零分母一致率。
这不是校正偶然一致的统计量，也没有针对总体推断的置信区间。

### 无效输入不会进入统计

重复清单位置、同方重复位置记录、同款重复规则（即使来源标签不同），以及错版、
错日期、清单外来源、引文不符、无效引用、状态与规则数组矛盾等均使**整批无效**。
未知字段、重复 JSON 键、无效 UTF-8、非 JSON 数值及浮点数字也拒绝；本格式没有浮点字段。
输入容器（对象/数组）最多嵌套 32 层，合法 Norm 文档最多需要 8 层。更深的输入在保留坏记录
前受控拒绝，避免生成诊断时耗尽递归栈；保留文件指纹以回查原始输入。
此时 `valid_inputs: false`、`summary: null`、`positions: []`，只输出诊断和输入指纹。
不会先丢掉坏记录再对剩余记录报一致率。清单自身无效时，先修复清单再核对两份标注。

## 回查证据

报告按清单顺序输出。每个有效位置保留规范化完整来源、清单数组序号、原样语料片段、
语料文件及一基行号、双方原始记录和零基数组序号、主干校验所返回的效力依据层级。
未标记录区分 `origin: "missing"` 与 `origin: "submitted"`。
可比位置的 `only_left`、`only_right` 保留规则原文和原始规则序号，只表示内容差集。

`inputs` 记录三个输入文件名与其原始字节 SHA-256。JSON 数组序号和诊断的字段路径
用于回查这些固定字节的提交；不依赖格式化后的物理行数。报告采用 ASCII JSON 转义，
解码后原文不变，这也使包含非法 Unicode 代理项的错误记录能安全保留在诊断中。
没有时间戳或随机值；同一源码、语料和输入路径/字节产生相同报告。

## 可手算的验收样本

```sh
python scripts/norm_annotation_agreement.py \
  scripts/tests/fixtures/norm_annotation_agreement/manifest.json \
  scripts/tests/fixtures/norm_annotation_agreement/left.json \
  scripts/tests/fixtures/norm_annotation_agreement/right.json
```

此夹具使用固定语料中的真实位置和逐字引文，**标注状态及规则解释是合成测试数据**，
不是对相关条文有无规则或正确法律含义的认定。

| 清单序号（零基） | 场景 | 结果 |
|---|---|---|
| 0 | 双方明确无规则 | 一致 |
| 1 | 左方缺记录、右方明确无规则 | 左方未标 |
| 2 | 双方缺记录 | 双方未标 |
| 3 | 同款两条规则反序、来源标签不同 | 一致 |
| 4 | 仅条件不同 | 分歧 |
| 5 | 仅例外不同 | 分歧 |
| 6 | 左方无规则、右方有规则 | 分歧 |
| 7 | 左方无规则、右方显式未标 | 右方未标 |

清单总数 8，可比数 5，一致 2，分歧 3，未标完 3；双方各完成 6 个位置，一致率为精确的
2/5。单元测试另外覆盖重复记录、版本与日期、完整路径、非法输入、零分母和命令行回放。

## 与相邻工作衔接

[#1555](https://github.com/lean-cn-law/lean-cn-law/issues/1555) 负责抽样，本工具只消费明确清单。
可从抽样结果人工转入 `as_of` 与完整位置，给两方保留空标注状态；不得把缺行转换为
`no_rules`。抽样结果与核对清单使用不同格式，转入时须保留完整位置和日期。
[#974](https://github.com/lean-cn-law/lean-cn-law/pull/974) 与
[#1491](https://github.com/lean-cn-law/lean-cn-law/pull/1491) 负责参考标注与预测评测；本工具
不依赖它们，不修改评分器，也不把任一方标注自动提升为参考答案。

## English contract

The sample and the review manifest use different formats. Preserve the full location and date when transferring entries.

Supply one explicit manifest and two annotation JSON documents. A missing record and an
explicit `unannotated` record are incomplete; only `no_rules` is an explicit empty annotation.
`rules` requires a nonempty array of existing `cnlaw.norm.v1` records. All dates and complete
source positions must match the manifest exactly. Source checks also apply to empty annotations.

Only jointly completed positions are compared. Outer rule order is irrelevant; all content
fields, internal list order/multiplicity and exact strings remain significant. Only provenance
(`model`, `prompt`) is excluded, and documented optional defaults are normalized. Duplicate or
invalid input invalidates the entire report's statistics. The rate is an exact numerator and
denominator, or `null` when no position is comparable. Container nesting is limited to 32 levels
(valid Norm documents need at most eight), so malformed records cannot exhaust the diagnostic
encoder's recursion budget; rejected files remain traceable through their input hashes.

Outputs preserve submitted records, array indices, pinned source text/lines and input hashes
for human adjudication. Exit 0 means a valid report, including disagreement or incomplete work;
exit 2 means invalid input or corpus. No prediction files, model execution or sampling changes
are involved. Agreement establishes neither legal correctness nor annotator independence,
exhaustiveness or completion of the planned gold standard.
