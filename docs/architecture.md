# 技术架构与 `lexifina/lean-us-law` 对标说明

> **文档定位说明**：全仓现行顶层目录契约、命名规则、跨层不变量与 CI 布局门禁已统一维护在根目录 [`ARCHITECTURE.md`](../ARCHITECTURE.md)。本文保留项目早期确立的“全条文自动骨架 + 精装语义 + 修法补丁”四层形式化设计以及与 `lexifina/lean-us-law`、`lexifina/china-law` 的对标说明，供技术背景参考。

本仓库采用**“全条文自动骨架（Skeleton）+ 核心条款精装语义（Showroom）+ 修法补丁验证（Patch）”**的三层递进架构，在工程规范与数据模式上直接对标 [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) 与 [`lexifina/china-law`](https://github.com/lexifina/china-law)。

---

## 一、四层系统架构

```mermaid
flowchart LR
  A["1. 权威语料层 corpus/<br/>国家法律法规数据库原文<br/>(兼容 LawRefBook & china-law)"] --> B["2. 解析与生成层 scripts/<br/>parsers.py + build_skeleton.py<br/>条文结构/款项/引用/开放纹理抽取"]
  B --> C["3. 内核校验层 CnLaw/Kernel + Generated/<Dept>/<br/>NormLevel 位阶 + Loc/Ref O(1) 核验<br/>SkeletonProofs 全量 by decide 证明"]
  B --> D["4. 语义精装与修法验证层 CnLaw/Semantics/<Dept>/<br/>+ CnLaw/Findings/ 与 CnLaw/Examples/<br/>漏洞反例定理 + 修法补丁消除证明"]
  C --> E["5. 实用输出层<br/>results/(对齐 SCHEMA.md) + cnlaw-audit<br/>公众白皮书 + 修法建议草案对照表"]
  D --> E
```

---

## 二、与 Lexifina 生态的精确对标关系

| 维度 | `lexifina/lean-us-law`（美国法 Lean 4） | `lexifina/china-law`（中国法 Git） | 本仓库 `lean-cn-law/lean-cn-law` |
|---|---|---|---|
| **核心定位** | 美国宪法/USC/CFR 全量 Lean 4 建模与缺陷扫描 | 中国法律/行政法规/司法解释历史 Git 文本仓（`vulnerabilities/` 标明“尚未运行”） | **弥补中国法在 Lean 4 形式化与漏洞验证上的空白**，以发现漏洞与辅助修法为导向 |
| **结构原语** | `Status`、`Sec`、`Loc`（带 `idx`）、`Ref.ok_sound` | 按 `法律/<名称>/第XXX条.md` 分目录存储 | 完全对齐 `Sec`、`Loc`（`idx` O(1) 核验）、`Ref.ok_sound`，并新增中国《立法法》`NormLevel` |
| **开放纹理** | `RequiresHumanDetermination`（区分不可形式化裁量） | 无 | `OpenTextureTag` 6 类中国法典型模糊标准自动标定（避免强行二值化） |
| **缺陷分类** | `FaultFamily` 5 类 × `Basis` 3 类、`results/SCHEMA.md` | 尚未运行 | 完全对齐 `5×3` 模式与 `results/` CSV/JSONL/JSON 导出格式，并新增 `LegalTaxonomy` 法学三分类 |
| **语义与修法** | 另设 `lean-tax-models` 搜索税法悬崖 | 无 | 直接内嵌三大高频领域**可执行引擎 + 数学漏洞证明 + 修法补丁消除证明** |

---

## 三、中国成文法特有的解析与证明设计

1. **款（Paragraph）与项（Item）的合规建模**：依据全国人大常委会法工委《立法技术规范（试行）》，`（一）（二）……` 属于“项”，依附于其紧邻的上一“款”而非独立“款”。`scripts/parsers.py` 严格将“项”归并入所属“款”，保证“本法第四十七条第一款/第二款”与“前款”解析准确。
2. **精确货币与有理数代数（无浮点误差、无 Mathlib 依赖）**：
   - 在 `CnLaw/Semantics/Social/LaborContract/Basic.lean` 与 `CnLaw/Semantics/Economic/Taxation/IncomeTax.lean` 中，所有金额统一采用 **分（`1 元 = 100 分`）** 的自然数精确表示，使 3%–45% 税率、80%/56% 折算及 0.5 个月经济补偿均为精确整数除法，交由 Lean 4.36.0 内置 `omega` 与 `decide` 直接完成内核证明；
   - 在 `CnLaw/Semantics/CivilCommercial/Succession/Basic.lean` 中，设计了纯正分母有理数代数 `Frac` 与纯粹结构递归的直系代位权重函数 `distributeLinealWeights`，实现任意深度家庭树的份额守恒全称证明（`statutory_shares_conserved`）与 `simp`/`decide` 可计算归约。
3. **跨库对接准备**：`scripts/parsers.py` 已内置 `parse_china_law_dir`，可直接读取 `lexifina/china-law` 的 `第001条.md` 目录结构，便于 v0.2/v0.3 阶段无痛接入全量《民法典》与其他全国性法律。
