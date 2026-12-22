# 工具目录 / Tooling layout

本目录仅负责工程驱动与数据处理，不是法律语义库。新的法源、解释、术语及法律模型归入对应 Semantics，普通模型不导入核验或工程工具。

## 作者自审与独立复审

- `preflight_pr.py` 调用 `mapping_semantics.py` 扫描从共同祖先起变动的映射及本地修改。`mapping_quantities.py` 提取数量，`mapping_quantity_context.py` 核对单位、对象和档位。
- `semantic_crosscheck.py` 读取提交快照，按需调用 `semantic_codex_adapter.py`。`semantic_pairing.py` 对齐问题，`semantic_cases.py` 比较同一输入下的候选答案，`semantic_witness.py` 计算区分见证。默认预检不调用模型。参见[贡献指南](../CONTRIBUTING.md)和[变异测试指南](../docs/semantic-mutation-testing.md)。

## 工具分工

| 目录 | 本次已归位的实现 |
| --- | --- |
| `generation/` | NormVerify 生成器、静态站点文件输出与 Pages 发布目录检查 |
| `verification/` | 架构门禁、全量及全国库核验驱动 |
| `reporting/` | 全国 Norm 位置缺口与张力证据查询 |
| `tests/` | 工具回归测试与数据夹具 |

本目录仅保留当前 `README.md`，其余工程工具契约与运维手册统一维护在 [`docs/`](../docs/README.md)：
- 运维值守手册：[`docs/runbooks/national-z3-replay.md`](../docs/runbooks/national-z3-replay.md)
- 离线工具契约：[`docs/tooling/model-boundaries.md`](../docs/tooling/model-boundaries.md)、[`docs/tooling/norm-annotation-agreement.md`](../docs/tooling/norm-annotation-agreement.md)、[`docs/tooling/norm-blind-sample.md`](../docs/tooling/norm-blind-sample.md)
- 公开初审交接流程：[`docs/review/cross-review.md`](../docs/review/cross-review.md)

根目录对应同名 Python 文件是薄兼容入口，原调用命令和外部集成暂不改变。不再并行维护两份实现。其余历史 Python 工具按职责逐步迁移；不要因批量重命名扰动无关专题。

通用 Lean 元编程和编译后读数工具已放进 `CnLawNormVerify/` 下的显式工具模块，Python 编译并调用正式模块。历史 `norm_verify_witnesses.lean` 与判断回放 `judgments/` 属于既有审核证据，继续保留真实回归并分批迁出；新或改写的 scripts Lean 文件由增量门禁拒绝。不得把法律判断改名为工程辅助函数以绕过审阅。

### Lean 工具模块一览

- `CnLawNormVerify/Conformance.lean`：架构、法源、解释、明列覆盖及定理命题依赖的增量核验。
- `Discovery.lean`：编译模型属性及绑定元数据发现。
- `Inventory.lean`：显式公开定理、声明位置和公理审计清单读取。
- `NationalNormPositions.lean`：编译后全国条文、款位置及抽取记录覆盖查询。
- `NationalTensionEvidence.lean`：读取张力候选对应的实际抽取规则并保留来源位置，不判定法律冲突。

这些模块不被普通 `CnLawNormVerify.lean` 根入口导入；具体需要时才显式构建。

### Verify 耗时与缓存统计

用已登录的 GitHub CLI 只读查询上游已结束的 Verify 运行。示例中的三个编号来自 #2465，日志过期后仍可使用作业时间。快照写到新文件，离线回放不访问 GitHub。

```bash
python scripts/reporting/ci_run_timing.py --runs 49933665891 49930482209 49931716150 --logs --save runs.json
python scripts/reporting/ci_run_timing.py --offline runs.json
```

- 每个编号只取一次，排除重跑和其他工作流。报告按事件和运行结论分别统计，便于按变更范围和时段分批比较。取消运行保留实际可见时间，缺时间或时间倒置记为破折号。百分位用最近秩，样本少时 P95 可能就是最大值。
- Elapsed 为运行创建至最后更新。Wait 为作业创建至启动。Pre-verify gap 为当前流水线 scope、核心、回归分片及 advisory 中最后一个未跳过的作业结束至汇总启动的间隔，全国库独立计算。Job sum 累加并行作业执行秒数，不能用作端到端耗时或账单。耗时前十按作业及步骤名称累计。
- 取消且 runner ID 为 0、没有任何步骤的作业单独计数，不把排队时间加进执行量。缺少这一计数的旧取消快照需重新采集。成功运行若没有任何可统计作业，在线统计与离线回放均报错，须重新核对快照。实际起止时间相同的作业仍计为 0 秒。Observed job seconds 只累计有效时间，请同时查看未知时长数量。取消前的实际执行量可用于估算资源成本，不能全部视作可避免的浪费。
- 默认不读日志。可选 `--logs` 仅为含已知缓存步骤的作业读取日志。按主键一致、恢复其他键、明确未命中和证据不足分别统计 exact、partial、miss、unknown。恢复率分母排除未知。快照只含运行、作业和步骤元数据及缓存分类，不保存原始日志或键值。仅用于观察，不影响合入、审查或缓存复用。

### CI 回归并行

本地 `python scripts/verify_all.py --no-base`（专题使用 `--base`）仍执行完整验证。
CI 将 `scripts/tests` 的 unittest 发现结果按测试标识确定性分成由 CI matrix 决定的互斥分片，每片独立 checkout、顺序运行，禁止共享可写 Lake 目录。无需手工维护测试名单；导入失败、重复标识、空分片、测试失败均返回非零。各分片输出慢测试耗时。

`verify-core` 保留正式模型构建、全量公理审计、生成一致性和架构门禁，存量盘点和独立 NormVerify 在独立 PR advisory 任务中按原有方式报告，实际报告失败仍为建议性诊断。原有必需检查 `verify` 等待核心、全部回归分片及 PR advisory 任务；核心/回归或 advisory 基础设施失败不算成功，非 PR 事件按预期跳过 advisory。`verify-national` 与同步机器人的状态语义保持不变。
