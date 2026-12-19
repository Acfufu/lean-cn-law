# 四类模型的边界回放 / Replaying four model families

在仓库根目录用指定 Lean 工具链运行。定向单测可在构建前运行，完整回放需要已构建的库。
Run at the repository root with the pinned Lean toolchain. Unit tests can run before the build. Replay needs built modules.

```sh
python -m pip install -r scripts/search-requirements.txt
python -m unittest discover -s scripts/tests -p test_model_boundaries.py
lake build
python scripts/search_model_boundaries.py
```

入口只处理内置、已映射的例子，不读取数值目录。JSON 按固定顺序输出。每个搜索域两端均含，中心和左右相邻点都须在域内。
`sat` 表示找到目标边界，`unsat` 仅指该域无此边界。适用前提明确不满足时为 `inapplicable`。材料待核或 Z3 未完成时为 `unknown`，后者附原因。
`lean=verified` 仅复核列出的具体结果（含待核分支）及奖金反转，不证明搜索完备性、外部事实或法律缺陷。无命题时为 `not_run`。回放失败时整批命题保留 `pending`，进程非零退出。

Only fixed, mapped examples run. No catalog ingestion. JSON order is stable. Both neighbours and the center must fit the closed domain.
`sat` finds the requested boundary. `unsat` excludes it only there. Known exclusions are `inapplicable`. Unresolved facts and unfinished queries are `unknown`, with a reason for solver failure.
`lean=verified` covers the concrete results (including review branches) and bonus drops only. It establishes neither exhaustiveness nor facts or legal defects. No claim gives `not_run`. Any replay failure leaves all claims `pending` and exits nonzero.

- 公告 2023 年第 30 号第一条及附表。符合条件的居民个人选择单独计税，至 2027 年底。按原模型以分整除，比较多发一分后的净额。合并计税由入口排除。
  Notice 30 (2023), part I and schedule. Eligible residents choosing separate taxation through 2027. Compare net pay after one extra fen using integer division. The entry point excludes combined taxation.
- 《社会保险经办条例》第55条。外部确认骗取基金支出及主体分类，例取非服务机构。只查罚款闭区间，退回金额另计，不判断具体裁量。
  Social Insurance Handling Regulations, Art. 55. Established fraudulent fund expenditure and confirmed actor (here a non-provider). Check the inclusive fine band independently of restitution and discretion.
- 《劳务派遣暂行规定》第4、25、27条。同单位同时点互斥去重，改变申报派遣人数。已认定派遣计入，真正外包排除。保留原分子、分母，豁免不算达标。
  Interim Provisions on Labor Dispatch, Arts. 4, 25 and 27. Vary declared dispatches in disjoint counts for one hiring entity at a single point in time. Include confirmed dispatches, exclude genuine outsourcing, retain both raw counts. Exemption gives no compliance finding.
- 《行政处罚法》第36条。法律另有规定或发现日不晚于发生日时模型返回 `none`。其余情形中，涉及公民生命健康安全或金融安全且有危害后果时用五年档，否则二年。普通自发生、连续或继续自终了次日起，末日含。730、1825 日是平年近似，不能推算实际历法期限。
  Administrative Penalty Law, Art. 36. The model returns `none` if another law governs or discovery is on or before occurrence. Otherwise it uses five years for cases involving safety of life and health or financial security with harmful consequences, and two years for all other cases. Count after occurrence or the end of continuous conduct through the final day. The model approximates years by 730 or 1825 days in total, without calendar adjustments.

仅覆盖这些样例。罚款区间、比例门槛和时效分档属于规则核验。奖金净额反转沿用已有模型结论。
These examples check ordinary bands, caps and time limits and reproduce the existing bonus inversions. They do not constitute a national scan.
