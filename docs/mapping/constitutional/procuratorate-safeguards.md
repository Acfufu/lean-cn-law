## 检察院内部人员过问案件，尚未查明违纪，办案人员要不要报告？

要。只要已经确认属于内部人员过问案件情况，办案人员就须全面如实记录并报告。假设记录完整、真实，卷内缺少报告凭证，履行情况仍待核。若另查明没有报告，就能确认履行不齐。两种情形都不能据此认定过问者违法违纪。

[《中华人民共和国人民检察院组织法》第47、48条](https://www.luzhounx.jcy.gov.cn/fzxc/202011/t20201115_3027390.shtml)（`cn_02_004`，2018年10月26日修订，第53条规定自2019年1月1日起施行）。[Lean 模块](../../../CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean)与命名空间均为 `CnLaw.Semantics.Constitutional.Procuratorate.Safeguards`。

| 条款与抽取记录 | 核验内容 | 定理 |
| --- | --- | --- |
| 47 第1款 i_66[0] | 任何单位或个人向检察官提出超出法定职责的要求即命中禁止，无须检察官照办。 | `demand_limits` |
| 47 第2款前句 i_67[0] | 领导干部等干预司法活动、插手具体案件处理，或检察院内部人员过问案件情况，任一路成立即触发。已触发时，记录全面、如实和已经报告三项须全部成立，任一明确缺失即不齐。 | `reporting_scope`、`fulfillment_iff`、`deficiency_iff` |
| 同款前句 | 区分不在范围、范围待核和已触发但履行待核。 | `unresolved_paths`、`pending_report` |
| 47 第2款后句 i_67[1] | 按同一干预、插手或过问事件理解，违法或违纪时由有关机关根据情节轻重追究行为人责任。 | `severity_scope` |
| 48 第1款首句 i_68[0] | 即使没有发生妨碍，仍核查检察院是否采取维护办案安全的必要措施。 | `protection_independent` |
| 48 第1款后句 i_68[1] | 依法行使职权、受妨碍、行为违法（含犯罪）缺一不可。只查明违纪而违法性待核，不能排除违法。已排除违法则本句不触发。 | `obstruction_scope`、`discipline_only` |
| 48 与 47 第2款 | 同一行为满足第48条追责条件时，违法性已核实，第47条追责只剩干预、插手或过问范围需要核查。 | `overlap_reduction` |

以同一行为为单位调用 `review.expected f e`。函数 `f` 按 `Criterion` 逐项给出成立、否定或待核，`e` 给出记录与报告证据。干预等输入包括主体资格，“等”的范围、法定职责、依法行使职权、违法违纪及必要措施均由外部认定。两条追责条件可以同时满足，不据此决定责任种类、轻重、处罚次数或救济途径。

例如，已确认内部人员过问案件、违纪并妨碍检察院依法行使职权。若违法性待核，第47条第2款的追责条件已满足，第48条后句仍待核。若进一步排除违法，只有第48条这一路被排除。模块末例同时展示了另一处区别。记录已查明失实，即使是否报告尚待核实，也能确认未完整履行。

五个投影按固定语料逐句定位。第47条第2款前句的两个抽取条件保留原顺序，计算时按“或者”处理。第48条后句按抽取主体核对行为人，原文引句不补字。在仓库根目录复现初检与例证，正式整条结论另由 NormVerify 检验。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_02_004 --articles 47,48 --file CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean
lake env lean CnLaw/Semantics/Constitutional/Procuratorate/Safeguards.lean
```
