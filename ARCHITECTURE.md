# ARCHITECTURE.md — 仓库目录契约与架构不变量

> **English summary**: This document is the single authoritative codemap and layout invariant contract for `lean-cn-law`. It defines top-level directory responsibilities, cross-layer dependency rules, and machine-enforced CI layout checks (`scripts/verification/repo_layout.py`). For timeless principles see [`AGENTS.md`](AGENTS.md); for setup and step-by-step recipes see [`docs/en/developer-guide.md`](docs/en/developer-guide.md); for decision history see [`docs/decisions.md`](docs/decisions.md).
>
> **文档定位（中文单语 · 低漂移架构契约）**：本文件只描述仓库的宏观数据流、顶层目录唯一正交职责、不可违反的架构不变量与可执行门禁入口，不抄录脚本参数或易变的文件明细。仓库最高宪法见 [`AGENTS.md`](AGENTS.md)（根目录极简路由指针见 [`CLAUDE.md`](CLAUDE.md)），开发环境与操作步骤见 [`docs/developer-guide.md`](docs/developer-guide.md)，历史决策理由见 [`docs/decisions.md`](docs/decisions.md)。

---

## 一、系统数据流与四层边界

```text
corpus/ (不可变官方原文 + SHA-256) ──▶ scripts/ (解析、生成、核验与报告工具)
data/   (人工维护结构化输入与登记) ──┘      │
                                           ├──▶ CnLaw/ · CnLawNational/ · CnLawNormVerify/ (Lake Lean 4 库)
                                           │         └──▶ tests/ (非库 Lean 回归测试与测试样本)
                                           ├──▶ results/ (纯机器 JSON / JSONL / CSV + SCHEMA.md)
                                           └──▶ docs/reports/ (机器生成审计报告与复核档案)
                                                      │
docs/ (人类文档：指南、映射、专题、研究、复核、运维、工具) ──┴──▶ site/ (双语静态门户)
```

---

## 二、顶层目录唯一正交契约

根目录执行零例外命名铁律：**仅 [`lakefile.toml`](lakefile.toml) 声明的 3 个 Lake Lean 库（`CnLaw/`、`CnLawNational/`、`CnLawNormVerify/`）使用 PascalCase，其余全部非库顶层目录一律全小写**。

| 顶层目录 | 命名规则 | 唯一职责 | 允许文件形态 | 写入边界 |
|---|---|---|---|---|
| `CnLaw/` | PascalCase（Lake 库） | 核心形式化内核（`Kernel/`）、自动生成骨架（`Generated/`）、深度语义（`Semantics/`）、发现（`Findings/`）、示例（`Examples/`）与公理审计清单 | `.lean` | 手写（`Generated/`、`CnLaw.lean` 与 `AxiomAudit.lean` 严禁手改） |
| `CnLawNational/` | PascalCase（Lake 库） | 全国 300 部法律骨架（`S/`）与规范中间表示（`N/`）独立库 | `.lean` | 脚本生成（严禁手改） |
| `CnLawNormVerify/` | PascalCase（Lake 库） | 独立原文—规则核验层与编译后只读元编程工具 | `.lean` | 手写 + 门禁审计清单生成 |
| `corpus/` | lowercase | 公有领域官方规范性文本原件与 `manifest.json` | 官方原文 + 清单 | 仅由 `scripts/fetch_corpus.py` 锁定更新 |
| `data/` | lowercase | 人工或半自动维护的结构化输入事实与语义覆盖登记分片 | `.json` / `.csv` | 按专题分片提交；不存放自动生成快照 |
| `results/` | lowercase | 脚本生成的纯机器结构化数据与索引（对齐 `lexifina/lean-us-law`） | 仅 `.json` / `.jsonl` / `.csv` + 顶层 `SCHEMA.md` | 仅由脚本生成；禁手改、禁入 `.md` 报告与 `.lean` |
| `docs/` | lowercase | 全仓面向人类阅读的文档、映射、专题、研究、复核、运维与审计报告 | `.md`（按子目录分工） | 人类维护（`docs/reports/`、`legal-mapping.md` 与 `STATUS.md` 自动区由脚本生成） |
| `site/` | lowercase | 面向公众与法学界的双语静态官网（`lean-cn-law.com`） | HTML / CSS / JS / 静态资源 | `scripts/build_site.py` 生成；`v0.1`/`v0.2.0` 归档不可篡改 |
| `scripts/` | lowercase | Python 工程驱动、校验门禁、生成管线与工具单测（`scripts/tests/`） | `.py` / `.sh` / 配置 + 唯一 `README.md` | 工程与内核维护；禁新增 `.lean`、除 `README.md` 外禁 `.md` |
| `tests/` | lowercase | 非 Lake 库的 Lean 回归测试与测试样本（`semantics/`、`judgments/`、`fixtures/`） | `.lean` 及配套测试样本 | 人工编写；全仓仅保留小写 `tests/`（历史大写 `Tests/` 已并入，不得再建） |
| `.github/` | 平台保留 | GitHub 平台识别的自动化工作流与社区健康元数据 | 仅 `CODEOWNERS`、`PULL_REQUEST_TEMPLATE.md`、`ISSUE_TEMPLATE/`、`workflows/`、`actions/` | 治理与 CI 团队维护；禁放业务或运维 `.md` |
| `.agents/` | 平台保留 | 官方 Agent Skills 套件（`.agents/skills/`） | `SKILL.md` 及按需拆分子文档 | 治理团队维护；入口守 160 行预算 |
| `reports/` | 过渡态（已冻结） | 历史审计报告、专家复核包与旧机器 JSON 索引的只读过渡区 | 仅限既有棘轮白名单路径 | **严禁新增文件**；分期拆迁至 `results/` 与 `docs/reports/` 后撤除 |

本地忽略目录（不入 Git）：`.lake/`、`build/`、`__pycache__/`、`.cache/`、`plans/`、`local_refs/`（商业出版物防火墙目录）。

---

## 三、`docs/` 与 `tests/` 内部落点规则

### `docs/` 按读者意图分子目录（不再往根目录堆砌扁平文件）

| 子目录 | 面向意图 | 应放内容 |
|---|---|---|
| `docs/runbooks/` | 运维值守（How-to） | CI 定时任务、自动同步、故障处置与本地复验手册（如 `national-z3-replay.md`） |
| `docs/tooling/` | 工具参考（Reference） | 离线回放、标注一致率、盲标抽样等工程脚本输入输出契约 |
| `docs/review/` | 法学复核流程 | 争点复核、公开初审交接（`cross-review.md`）、证明版本追溯 |
| `docs/reports/` | 审计产出与复核档案 | 新生成的审计 Markdown 报告与专家复核包（逐步承接顶层 `reports/` 存量） |
| `docs/mapping/` | 法条—定理映射 | 按八大法律部门分片维护的双向映射 |
| `docs/topics/` | 专题深析 | 按部门法组织的独立法学与形式化专题笔记 |
| `docs/research/` | 实证研究文稿 | 阶段性学术研究报告与复现说明 |
| `docs/en/` | 英文读者镜像 | 面向外部人类读者的英文指南、映射、专题与状态页 |

`docs/` 与 `docs/en/` 根目录仅保留既有的仓库级核心手册与兼容入口，通过棘轮禁止继续新增扁平 `.md`。`docs/` 根已有同名文件时，允许新增对应的 `docs/en/` 英文译文。

### 为什么测试分在 `tests/` 与 `scripts/tests/` 两处

- `scripts/` 受语义架构增量门禁约束（[`scripts/README.md`](scripts/README.md)），禁止新增或改写 `scripts/**/*.lean`；因此非 Lake 库的 Lean 回归测试与 Lean 测试样本统一放在顶层小写 `tests/`。
- Python 工具链单元测试紧随工具实现，统一由 `scripts/tests/` 供 CI 四分片自动发现（详见 [`scripts/README.md`](scripts/README.md)）。

---

## 四、不可违反的架构不变量（Invariants）

1. **全仓零大小写折叠冲突**：`git ls-tree` 中任意两条路径（含全部中间目录前缀）转小写后必须唯一，杜绝 macOS / Windows 大小写不敏感文件系统上的静默碰撞。
2. **顶层目录白名单与大小写铁律**：新增顶层目录或顶层文件须同步更新本文件与 `scripts/verification/repo_layout.py`；仅 3 个 Lake 库可用 PascalCase，其余顶层目录全小写。
3. **`.github/` 平台命名空间纯净**：只存放 GitHub 平台原生识别的配置文件、模板与工作流；运维手册归 `docs/runbooks/`，从而正确走 `docs_only` 快速 CI 与常规审阅路由。
4. **`scripts/` 无散落文档与无新增 `.lean`**：除 `scripts/README.md` 外，说明文档一律归 `docs/tooling/`、`docs/runbooks/` 或 `docs/review/`。
5. **生产数据与测试样本严格隔离**：正式构建、生成与发布脚本严禁读取 `scripts/tests/` 或 `tests/` 下的测试样本（避免发布与同步工作流因忽略测试目录而静默漏触发）；正式输入清单归 `data/`。
6. **跨层单向导入边界**：`CnLaw/` 与 `CnLawNational/` 严禁 `import CnLawNormVerify`（仅带 `-- @norm-verify-advisory` 标记的 `CnLaw/Generated/**/NormVerify.lean` 桥接模块除外），由 [`scripts/verification/verify_norm_verify_audit.py`](scripts/verification/verify_norm_verify_audit.py) 强制校验。
7. **单一数据源与生成物隔离**：`results/` 只存纯机器结构化数据与 `SCHEMA.md`；`reports/` 已冻结禁止新增文件；自动生成热点与 `v0.1`/`v0.2.0` 历史归档严禁手改（清单见 [`docs/developer-guide.md`](docs/developer-guide.md)）。

---

## 五、可执行门禁与过渡期单向棘轮

本文件的目录契约与不变量由确定性 CI 适应度检查守护，**不只靠人工记忆**：

- **门禁脚本**：[`scripts/verification/repo_layout.py`](scripts/verification/repo_layout.py)（`python3 scripts/verification/repo_layout.py --check` / `--report`）
- **单向棘轮基线**：[`scripts/verification/repo_layout_ratchet.json`](scripts/verification/repo_layout_ratchet.json)（允许刷新已登记的过渡存量，严禁新增越界文件；相对目标分支（`HEAD^1`）棘轮做子集比较、严禁扩大白名单，存量迁走或删除后若仍滞留白名单亦报错，确保历史债务只减不增）
- **回归测试与 CI 接入**：[`scripts/tests/test_repo_layout.py`](scripts/tests/test_repo_layout.py)，同时运行于 `verify` 全量回归与 `docs_only` 快速通道，并断言本文件覆盖全部已声明顶层目录以防文档漂移；该门禁亦接入 `verify_all.py --stage topic`（`verify` 全量回归与 `docs_only` 快速通道均执行）。
- **分期清债路线与历史演进**：见 [`docs/decisions.md`](docs/decisions.md) 与 [Discussion #3149](https://github.com/lean-cn-law/lean-cn-law/discussions/3149)。
