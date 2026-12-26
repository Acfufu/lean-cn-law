## 进口计量器具由谁检查，谁能决定行政处罚？

模块及命名空间 `CnLaw.Semantics.Economic.Metrology.Supervision`（[源码](../../../CnLaw/Semantics/Economic/Metrology/Supervision.lean)）

[《中华人民共和国计量法》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_53e03a5515914e73a65e2f370907271e.html)（cn_05_005，[第五次修正自2018-10-26施行](https://swj.beijing.gov.cn/swdt/tzgg/201912/t20191218_1276859.html)）。修改决定删去第30条原有的工商行政管理部门决定第26条处罚的规定。第34条载明原法自1986-07-01施行。

| 条款 | 适用范围 | 定理 |
| --- | --- | --- |
| 4(1), 4(2) | 全国统一监督与地方本区域监督分开，后者含县级。 | `supervision_iff`, `supervision_excluded` |
| 18(1) | 首句核对机关和活动，次句核对有关单位或个人的拒绝或阻挠。地方一般权限路径另合取第4条第2款。 | `inspection_iff`, `resistance_iff`, `local_resistance_iff`, `import_locality`, `import_without_sale`, `county_boundary`, `residual_activity`, `inspection_excluded`, `resistance_excluded`, `local_resistance_excluded`, `import_and_sale` |
| 19(1) | 首句按需设员，次句仅国务院计量行政部门制定管理办法。 | `staffing_iff`, `staffing_excluded` |
| 29(1) | 监督人员违法失职且严重转引刑法，轻微给予行政处分。未列档与待核分开。 | `responsibility_iff`, `unresolved_misconduct`, `responsibility_remainder` |
| 30(1) | 只识别本法行政处罚的决定机关类别。监督人员的行政处分不走此路径。 | `decision_iff`, `discipline_excluded`, `decision_boundary`, `decision_excluded` |

第18条要求县级以上人民政府计量行政部门依法检查，包括国务院计量行政部门。第30条把本法行政处罚的决定权赋予县级以上**地方**人民政府计量行政部门。仅凭检查职责不能确定个案管辖。

县计量行政部门检查尚未销售的进口器具。仅进口已进入第18条检查范围。若有关进口商拒绝检查，其余合法性条件已确认，`import_locality` 的结果随本区域归属变化。证据冲突时归属待定。明确在区域外只排除一般地方路径，特别授权须另核。

假设进口商没有制造、修理该件不合格器具。`import_and_sale` 表明，无论销售成立、否定还是待核，第18条检查范围均成立，[第24条路径](metrology-production-control.md)则随销售事实分别成立、否定或待核。第2条未明列进口，本对照不裁断全法适用范围。

进口或拒阻本身不能从第30条推出罚款。个案管辖、处罚依据与幅度、犯罪构成及第31条救济另核。

将模块放回仓库后，按 `corpus/national/cn_05_005/source.json` 复核原文。

```sh
python3 -B scripts/normverify_scaffold.py diagnose --law-id cn_05_005 --articles 4 18 19 29 30 --file CnLaw/Semantics/Economic/Metrology/Supervision.lean
```
